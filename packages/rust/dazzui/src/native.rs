//! Native desktop capabilities backed by `nativeapi` when the `native`
//! (`native-menus`) feature is enabled.
//!
//! When the feature is off or the host platform has no native backend, every
//! query returns `None` / `false` and every action is a no-op so callers can
//! write one code path without sprinkling `#[cfg(feature = "native-menus")]`.

use gpui::{Bounds, Pixels, Point, Window};

/// Whether this build has `nativeapi` compiled in.
pub fn is_available() -> bool {
    cfg!(feature = "native-menus")
}

/// Whether the host platform can present native OS popup menus through
/// `nativeapi`.
pub fn native_menus_supported() -> bool {
    #[cfg(feature = "native-menus")]
    {
        nativeapi::menu::Menu::is_backend_supported(nativeapi::menu::MenuBackend::Native)
    }
    #[cfg(not(feature = "native-menus"))]
    {
        false
    }
}

/// Global cursor position in screen coordinates, when available.
pub fn cursor_position() -> Option<Point<Pixels>> {
    #[cfg(all(
        feature = "native-menus",
        any(target_os = "macos", target_os = "windows")
    ))]
    {
        let pos = nativeapi::display_manager::DisplayManager::get_cursor_position();
        Some(gpui::point(gpui::px(pos.x as f32), gpui::px(pos.y as f32)))
    }
    #[cfg(not(all(
        feature = "native-menus",
        any(target_os = "macos", target_os = "windows")
    )))]
    {
        None
    }
}

/// A native OS window handle resolved from a live GPUI [`Window`].
pub struct NativeWindow {
    #[cfg(all(
        feature = "native-menus",
        any(target_os = "macos", target_os = "windows")
    ))]
    inner: nativeapi::window::Window,
}

impl NativeWindow {
    /// Wraps the OS window behind `window` (an `NSWindow` on macOS, an `HWND`
    /// on Windows). Returns `None` when the `native-menus` feature is off or
    /// the platform window handle cannot be resolved.
    #[allow(unused_variables)]
    pub fn from_window(window: &Window) -> Option<Self> {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        {
            let ptr = window_ptr(window);
            if ptr == 0 {
                return None;
            }
            // SAFETY: `ptr` is the live OS window resolved from `&Window`.
            let inner = unsafe {
                nativeapi::window::Window::with_native_window(ptr as *mut std::ffi::c_void)
            }?;
            Some(Self { inner })
        }
        #[cfg(not(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        )))]
        {
            None
        }
    }

    pub fn minimize(&self) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        self.inner.minimize();
    }

    pub fn maximize(&self) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        self.inner.maximize();
    }

    pub fn unmaximize(&self) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        self.inner.unmaximize();
    }

    pub fn is_maximized(&self) -> bool {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        {
            self.inner.is_maximized()
        }
        #[cfg(not(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        )))]
        {
            false
        }
    }

    pub fn toggle_maximize(&self) {
        if self.is_maximized() {
            self.unmaximize();
        } else {
            self.maximize();
        }
    }

    pub fn close(&self) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        let _ = self.inner.close();
    }

    pub fn focus(&self) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        self.inner.focus();
    }

    pub fn is_focused(&self) -> bool {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        {
            self.inner.is_focused()
        }
        #[cfg(not(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        )))]
        {
            false
        }
    }

    #[allow(unused_variables)]
    pub fn set_always_on_top(&self, always_on_top: bool) {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        self.inner.set_always_on_top(always_on_top);
    }

    pub fn content_bounds(&self) -> Option<Bounds<Pixels>> {
        #[cfg(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        ))]
        {
            let rect = self.inner.content_bounds();
            Some(Bounds {
                origin: gpui::point(gpui::px(rect.x as f32), gpui::px(rect.y as f32)),
                size: gpui::size(gpui::px(rect.width as f32), gpui::px(rect.height as f32)),
            })
        }
        #[cfg(not(all(
            feature = "native-menus",
            any(target_os = "macos", target_os = "windows")
        )))]
        {
            None
        }
    }
}

#[cfg(all(
    feature = "native-menus",
    any(target_os = "macos", target_os = "windows")
))]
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
}
