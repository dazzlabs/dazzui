//! The `native-menus` backends, one per desktop platform, behind the
//! parent module's `PlatformBackend` and `window_ptr`.
//!
//! macOS and Windows call nativeapi directly: AppKit pops up inside its own
//! tracking loop, `TrackPopupMenu` inside its own modal pump, and both
//! position the menu against the window's content bounds. Linux has no GTK
//! in a gpui app, so a pump thread owns the default GLib context — the one
//! thing a GTK menu cannot live without — and every menu operation is sent
//! to it; nativeapi's own calls marshal onto the context they need. Linux
//! also positions from the pointer, since a Wayland compositor declines to
//! give out global window coordinates.

use gpui::Window;
use nativeapi::image::Image;
use nativeapi::menu::{ListenerId, Menu, MenuEvent, MenuItem, MenuItemState, MenuItemType};

use crate::components::native_menu::{EventQueue, NativeMenuEntry, NativeMenuEvent};

#[cfg(target_os = "linux")]
pub(crate) use linux::PlatformBackend;
#[cfg(any(target_os = "macos", target_os = "windows"))]
pub(crate) use windowed::PlatformBackend;
#[cfg(not(any(target_os = "macos", target_os = "linux", target_os = "windows")))]
pub(crate) type PlatformBackend = crate::components::native_menu::UnsupportedBackend;

/// The platform window behind gpui's, resolved while `&Window` is in hand —
/// the NSWindow on macOS, the HWND on Windows, nothing on Linux, which
/// positions from the pointer.
#[allow(unused_variables)]
pub(crate) fn window_ptr(window: &Window) -> usize {
    #[cfg(target_os = "macos")]
    {
        use objc::{msg_send, runtime::Object, sel, sel_impl};
        use raw_window_handle::{HasWindowHandle, RawWindowHandle};
        let Some(handle) = HasWindowHandle::window_handle(window).ok() else {
            return 0;
        };
        let RawWindowHandle::AppKit(appkit) = handle.as_raw() else {
            return 0;
        };
        let view = appkit.ns_view.as_ptr() as *mut Object;
        if view.is_null() {
            return 0;
        }
        unsafe {
            let ns_window: *mut Object = msg_send![view, window];
            ns_window as usize
        }
    }
    #[cfg(target_os = "windows")]
    {
        use raw_window_handle::{HasWindowHandle, RawWindowHandle};
        let Some(handle) = HasWindowHandle::window_handle(window).ok() else {
            return 0;
        };
        match handle.as_raw() {
            RawWindowHandle::Win32(win32) => win32.hwnd.get() as usize,
            _ => 0,
        }
    }
    #[cfg(not(any(target_os = "macos", target_os = "windows")))]
    {
        0
    }
}

/// One row as the OS will wear it: the label with the hint appended for
/// display — never an accelerator registered with the OS — the state the
/// row's checkbox column shows, and its icon, a base64 PNG. A row holding
/// `children` presents as a submenu; the nesting is the OS's own.
pub(crate) struct Row {
    label: String,
    enabled: bool,
    checked: Option<bool>,
    radio: bool,
    mixed: bool,
    separator: bool,
    tooltip: Option<String>,
    icon: Option<String>,
    children: Vec<Row>,
}

pub(crate) fn rows_of(entries: &[NativeMenuEntry]) -> Vec<Row> {
    fn rows(entries: &[NativeMenuEntry]) -> Vec<Row> {
        entries
            .iter()
            .map(|entry| {
                let mut label = entry.label.clone();
                if let Some(hint) = &entry.hint {
                    label.push('\t');
                    label.push_str(hint);
                }
                Row {
                    label,
                    enabled: entry.enabled && !entry.heading && !entry.separator,
                    checked: entry.checked,
                    radio: entry.radio,
                    mixed: entry.mixed,
                    separator: entry.separator,
                    tooltip: entry.tooltip.clone(),
                    icon: entry.icon_image.clone(),
                    children: rows(&entry.children),
                }
            })
            .collect()
    }
    rows(entries)
}

/// The menu those rows become. Headings present disabled; separators present
/// as native rules; a row with a check state presents as a checkbox or radio
/// item even when unchecked, so the column stays aligned. A row with `children`
/// presents as a submenu. Click indices run depth-first — headings and
/// separators taking their slots like any other row — so the walk here and the
/// dispatch walk in `present_native_menu` read one order. `None` when the OS
/// refused to build it.
pub(crate) fn build_menu(rows: &[Row], events: &EventQueue) -> Option<LiveMenu> {
    fn build(
        rows: &[Row],
        events: &EventQueue,
        index: &mut usize,
    ) -> Option<(Menu, Vec<MenuItem>, Vec<Menu>)> {
        let menu = Menu::new()?;
        let mut items = Vec::new();
        let mut submenus = Vec::new();
        for row in rows {
            if row.separator {
                let item = MenuItem::with_label_and_type("", MenuItemType::Separator)?;
                *index += 1;
                menu.add_item(Some(&item));
                items.push(item);
                continue;
            }
            let item_type = if row.checked.is_some() || row.mixed {
                if row.radio {
                    MenuItemType::Radio
                } else {
                    MenuItemType::Checkbox
                }
            } else if !row.children.is_empty() {
                MenuItemType::Submenu
            } else {
                MenuItemType::Normal
            };
            let item = MenuItem::with_label_and_type(&row.label, item_type)?;
            item.set_enabled(row.enabled);
            if row.mixed {
                item.set_state(MenuItemState::Mixed);
            } else if let Some(checked) = row.checked {
                item.set_state(if checked {
                    MenuItemState::Checked
                } else {
                    MenuItemState::Unchecked
                });
            }
            if let Some(tooltip) = &row.tooltip {
                item.set_tooltip(Some(tooltip));
            }
            // Nativeapi emits the choice on the item. The menu itself reports
            // when tracking ends.
            let queue = events.clone();
            let index_at = *index;
            item.add_listener(move |event| {
                if matches!(event, MenuEvent::ItemClicked { .. }) {
                    queue.push(NativeMenuEvent::Clicked(index_at));
                }
            });
            *index += 1;
            if !row.children.is_empty() {
                let (submenu, children, nested) = build(&row.children, events, index)?;
                item.set_submenu(Some(&submenu));
                // The item holds the submenu on the native side; the handle
                // stays collected so the Rust wrapper cannot drop it out
                // from under a menu that is still out.
                submenus.push(submenu);
                submenus.extend(nested);
                items.extend(children);
            }
            menu.add_item(Some(&item));
            // After the item joins the menu: the Win32 backend applies an
            // icon only to an item that already has its parent menu. The
            // item keeps the image; the handle here can go.
            if let Some(icon) = row.icon.as_deref().and_then(Image::from_base64) {
                item.set_icon(Some(&icon));
            }
            items.push(item);
        }
        Some((menu, items, submenus))
    }
    let mut index = 0usize;
    let (menu, items, submenus) = build(rows, events, &mut index)?;
    // Only the root reports the end of tracking; a submenu closing is part
    // of the same session.
    let events = events.clone();
    let listener = menu.add_listener(move |event| {
        if matches!(event, MenuEvent::Closed { .. }) {
            events.push(NativeMenuEvent::Dismissed);
        }
    });
    Some(LiveMenu {
        menu,
        _items: items,
        _submenus: submenus,
        listener,
    })
}

/// The menu while it is out; dropping it unregisters the listener and asks
/// the OS to stop tracking — the teardown a replaced or dismissed session
/// runs.
pub(crate) struct LiveMenu {
    menu: Menu,
    _items: Vec<MenuItem>,
    _submenus: Vec<Menu>,
    listener: ListenerId,
}

impl Drop for LiveMenu {
    fn drop(&mut self) {
        let _ = self.menu.remove_listener(self.listener);
        // Win32 tracking is synchronous, and its backend can explicitly
        // cancel a popup that is still being tracked.
        #[cfg(not(target_os = "windows"))]
        let _ = self.menu.close();
    }
}

/// macOS and Windows: nativeapi called in place. The menu positions against
/// the window's content bounds — window coordinates are content
/// coordinates.
#[cfg(any(target_os = "macos", target_os = "windows"))]
mod windowed {
    use std::cell::RefCell;
    use std::rc::Rc;

    use gpui::{Pixels, Point, point, px};
    use nativeapi::display_manager::DisplayManager;
    use nativeapi::geometry::Point as NativePoint;
    use nativeapi::menu::{Menu, MenuBackend};
    use nativeapi::placement::Placement;
    use nativeapi::positioning_strategy::PositioningStrategy;
    use nativeapi::window::Window as NativeWindow;

    use super::{LiveMenu, build_menu, rows_of};
    use crate::components::native_menu::{EventQueue, NativeMenuBackend, NativeMenuRequest};

    pub struct PlatformBackend {
        live: RefCell<Option<Rc<LiveMenu>>>,
    }

    impl Default for PlatformBackend {
        fn default() -> Self {
            PlatformBackend {
                live: RefCell::new(None),
            }
        }
    }

    fn native_window(ptr: usize) -> Option<NativeWindow> {
        if ptr == 0 {
            return None;
        }
        // SAFETY: the pointer is the platform window `window_ptr` resolved
        // from a live gpui window, alive while the request is.
        unsafe { NativeWindow::with_native_window(ptr as *mut std::ffi::c_void) }
    }

    #[cfg(target_os = "windows")]
    fn restore_menu_focus(window: &NativeWindow) {
        use windows::Win32::UI::WindowsAndMessaging::{
            GetForegroundWindow, GetWindowThreadProcessId, IsWindowVisible,
        };

        // Nativeapi tracks the popup on a hidden HWND. Give the keyboard
        // back to the owner if that host is still in front when tracking
        // ends. Clicking into a different window should keep it in front.
        let mut pid = 0;
        let host_is_foreground = unsafe {
            let foreground = GetForegroundWindow();
            !foreground.0.is_null()
                && GetWindowThreadProcessId(foreground, Some(&mut pid)) != 0
                && pid == std::process::id()
                && !IsWindowVisible(foreground).as_bool()
        };
        if host_is_foreground && window.is_visible() && !window.is_focused() {
            window.focus();
        }
    }

    impl NativeMenuBackend for PlatformBackend {
        fn supported(&self) -> bool {
            Menu::is_backend_supported(MenuBackend::Native)
        }

        fn present(&self, request: &NativeMenuRequest, events: &EventQueue) -> bool {
            self.close();
            let Some(window) = native_window(request.window_ptr) else {
                return false;
            };
            let Some(live) = build_menu(&rows_of(&request.entries), events) else {
                return false;
            };
            let anchor = request.anchor;
            let x = if request.align_end {
                anchor.right()
            } else {
                anchor.left()
            };
            let offset = NativePoint {
                x: x.to_f64(),
                y: anchor.bottom().to_f64(),
            };
            // Anchored to the content bounds rather than the window object:
            // that is what the window form resolves to, the rect form has kept
            // its signature across nativeapi revisions, and a GPUI window is
            // not the GTK widget the window form looks for on Linux.
            let bounds = window.content_bounds();
            let Some(strategy) =
                PositioningStrategy::relative_with_rect_and_offset(&bounds, &offset)
            else {
                return false;
            };
            let placement = if request.align_end {
                Placement::BottomEnd
            } else {
                Placement::BottomStart
            };
            let live = Rc::new(live);
            #[cfg(target_os = "windows")]
            {
                // Keep a handle to the popup while Win32 tracks it. A nested
                // GPUI update may close it while Open is still on the stack.
                *self.live.borrow_mut() = Some(live.clone());
                let presented = live.menu.open(&strategy, placement);
                if !self
                    .live
                    .borrow()
                    .as_ref()
                    .is_some_and(|menu| Rc::ptr_eq(menu, &live))
                {
                    return false;
                }
                if presented {
                    restore_menu_focus(&window);
                } else {
                    self.live.borrow_mut().take();
                }
                presented
            }
            #[cfg(target_os = "macos")]
            {
                let presented = live.menu.open(&strategy, placement);
                if presented {
                    *self.live.borrow_mut() = Some(live);
                }
                presented
            }
        }

        fn close(&self) {
            let live = self.live.borrow_mut().take();
            #[cfg(target_os = "windows")]
            if let Some(live) = &live {
                let _ = live.menu.close();
            }
            drop(live);
        }

        fn pointer_position(&self, request: &NativeMenuRequest) -> Option<Point<Pixels>> {
            let window = native_window(request.window_ptr)?;
            let bounds = window.content_bounds();
            let cursor = DisplayManager::get_cursor_position();
            Some(point(
                px((cursor.x - bounds.x) as f32),
                px((cursor.y - bounds.y) as f32),
            ))
        }
    }
}

/// Linux: a pump thread owns the default GLib context — the thing GTK menus
/// need iterating that a gpui app never iterates — and every menu operation
/// is a command to it. Its events arrive on that thread, straight into the
/// queue.
#[cfg(target_os = "linux")]
mod linux {
    use std::ffi::{c_char, c_int};
    use std::sync::OnceLock;
    use std::sync::atomic::{AtomicBool, Ordering};
    use std::sync::mpsc::{Receiver, Sender, channel};
    use std::time::Duration;

    use gpui::Point;
    use nativeapi::menu::{Menu, MenuBackend};
    use nativeapi::placement::Placement;
    use nativeapi::positioning_strategy::PositioningStrategy;

    use super::{LiveMenu, build_menu, rows_of};
    use crate::components::native_menu::{EventQueue, NativeMenuBackend, NativeMenuRequest};

    type gboolean = i32;

    #[repr(C)]
    struct GMainContext {
        _opaque: [u8; 0],
    }

    unsafe extern "C" {
        fn gtk_init_check(argc: *mut c_int, argv: *mut *mut *mut c_char) -> gboolean;
        fn g_main_context_default() -> *mut GMainContext;
        fn g_main_context_acquire(context: *mut GMainContext) -> gboolean;
        fn g_main_context_iteration(context: *mut GMainContext, may_block: gboolean) -> gboolean;
    }

    /// What the pump thread is asked to do. Rows are plain data — the row
    /// actions stay on the main thread, in the session.
    enum Command {
        Present {
            rows: Vec<super::Row>,
            align_end: bool,
            events: EventQueue,
        },
        Close,
    }

    pub struct PlatformBackend {
        pump: OnceLock<Sender<Command>>,
        starting: AtomicBool,
        ready: AtomicBool,
    }

    impl Default for PlatformBackend {
        fn default() -> Self {
            PlatformBackend {
                pump: OnceLock::new(),
                starting: AtomicBool::new(false),
                ready: AtomicBool::new(false),
            }
        }
    }

    impl PlatformBackend {
        /// The pump, started if it can be. GTK has to initialize before any
        /// of it runs and the initialization opens the display connection:
        /// once, on the calling thread.
        fn pump(&self) -> Option<&Sender<Command>> {
            if !self.ready.load(Ordering::Relaxed)
                && self
                    .starting
                    .compare_exchange(false, true, Ordering::Relaxed, Ordering::Relaxed)
                    .is_ok()
            {
                // SAFETY: plain C entry points; the gtk+-3 the bindings link
                // defines them.
                let started =
                    unsafe { gtk_init_check(std::ptr::null_mut(), std::ptr::null_mut()) } != 0;
                if started {
                    let (sender, receiver) = channel();
                    let _ = self.pump.set(sender);
                    spawn_pump(receiver);
                    self.ready.store(true, Ordering::Relaxed);
                }
            }
            if self.ready.load(Ordering::Relaxed) {
                self.pump.get()
            } else {
                None
            }
        }
    }

    fn spawn_pump(receiver: Receiver<Command>) {
        std::thread::spawn(move || {
            // SAFETY: same three entry points, run by the thread that owns
            // the context from here on.
            unsafe {
                let context = g_main_context_default();
                if g_main_context_acquire(context) == 0 {
                    return;
                }
                let mut live: Option<LiveMenu> = None;
                loop {
                    while let Ok(command) = receiver.try_recv() {
                        match command {
                            Command::Close => live = None,
                            Command::Present {
                                rows,
                                align_end,
                                events,
                            } => {
                                live = None;
                                live = present(rows, align_end, events);
                            }
                        }
                    }
                    // GTK menus move and choose on the GLib sources. A gpui
                    // app never runs this context, so this thread is what
                    // iterates it.
                    g_main_context_iteration(context, 0);
                    std::thread::sleep(Duration::from_millis(4));
                }
            }
        });
    }

    /// Builds and pops up the menu, on the pump thread — the context owner.
    /// Positioned at the pointer: on Wayland no global window coordinates
    /// exist to anchor against, and a click-opened menu's pointer is on its
    /// trigger anyway.
    fn present(rows: Vec<super::Row>, align_end: bool, events: EventQueue) -> Option<LiveMenu> {
        let live = build_menu(&rows, &events)?;
        let strategy = PositioningStrategy::cursor_position()?;
        let placement = if align_end {
            Placement::BottomEnd
        } else {
            Placement::BottomStart
        };
        live.menu.open(&strategy, placement).then_some(live)
    }

    impl NativeMenuBackend for PlatformBackend {
        fn supported(&self) -> bool {
            self.pump().is_some() && Menu::is_backend_supported(MenuBackend::Native)
        }

        fn present(&self, request: &NativeMenuRequest, events: &EventQueue) -> bool {
            let Some(sender) = self.pump() else {
                return false;
            };
            sender
                .send(Command::Present {
                    rows: rows_of(&request.entries),
                    align_end: request.align_end,
                    events: events.clone(),
                })
                .is_ok()
        }

        fn close(&self) {
            if let Some(sender) = self.pump.get() {
                let _ = sender.send(Command::Close);
            }
        }

        fn pointer_position(&self, _: &NativeMenuRequest) -> Option<Point> {
            // No nativeapi window wraps a gpui one on Linux, and the content
            // bounds the conversion needs do not exist on Wayland.
            None
        }
    }
}
