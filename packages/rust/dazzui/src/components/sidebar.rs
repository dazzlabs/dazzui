//! The sidebar, after shadcn's: one column and the parts it is built from.
//!
//! [`SidebarProvider`] is the window row: it holds whether the collapsible
//! column is open and hands that to every part inside it, the way React's
//! context does — through [`provide`], so a [`SidebarTrigger`] anywhere in
//! the row toggles it and a [`Sidebar`] reads it. The column itself provides
//! whether it has collapsed to its icons, which is what the rows, labels and
//! counts inside it change for.

use crate::tokens::prelude::*;
use std::cell::Cell;
use std::rc::Rc;
use std::time::Duration;

use gpui::{
    AnyElement, App, AppContext, ClickEvent, Component, CursorStyle, DragMoveEvent, ElementId,
    Empty, FocusHandle, Hsla, InteractiveElement, IntoElement, KeyDownEvent, MouseButton,
    ParentElement, RenderOnce, SharedString, StatefulInteractiveElement, Styled, Window, div,
    prelude::FluentBuilder, px,
};

use crate::components::collapsible::{OnOpenChange, kept_focus, part_id};
use crate::components::icon::{Icon, icon_slot};
use crate::components::popup::Side;
use crate::components::tooltip::{Tooltip, TooltipProvider};
use crate::foundation::press::ButtonPress;
use crate::foundation::{
    Size, StyledExt, Tint, Variant, focus_visible, pointer_down, provide, ring, scoped,
};
use crate::glyphs;
use crate::theme::ActiveTheme;
use crate::tokens::shadows;

mod actions;
mod input;
mod rail;
pub use actions::{SidebarGroupAction, SidebarMenuAction};
pub use input::SidebarInput;
use rail::RailColumn;
pub use rail::SidebarRail;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarSide {
    #[default]
    Left,
    Right,
}

impl SidebarSide {
    pub fn parse(name: &str) -> Option<SidebarSide> {
        match name {
            "left" => Some(SidebarSide::Left),
            "right" => Some(SidebarSide::Right),
            _ => None,
        }
    }
}

/// `sidebar` runs the window's height with a hairline on its inner edge;
/// `floating` is a card set in from the edge; `inset` is the ground the
/// content sits raised on.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarVariant {
    #[default]
    Sidebar,
    Floating,
    Inset,
}

impl SidebarVariant {
    pub fn parse(name: &str) -> Option<SidebarVariant> {
        match name {
            "sidebar" => Some(SidebarVariant::Sidebar),
            "floating" => Some(SidebarVariant::Floating),
            "inset" => Some(SidebarVariant::Inset),
            _ => None,
        }
    }
}

/// How the column leaves: `offcanvas` goes entirely, `icon` narrows to a
/// column of glyphs, `none` stays.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarCollapsible {
    #[default]
    Offcanvas,
    Icon,
    None,
}

impl SidebarCollapsible {
    pub fn parse(name: &str) -> Option<SidebarCollapsible> {
        match name {
            "offcanvas" => Some(SidebarCollapsible::Offcanvas),
            "icon" => Some(SidebarCollapsible::Icon),
            "none" => Some(SidebarCollapsible::None),
            _ => None,
        }
    }
}

/// How tightly the column packs its rows.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarDensity {
    #[default]
    Default,
    /// The 32px workspace column: 8px gutters, 32px rows and a 32px icon rail.
    Comfortable,
}

impl SidebarDensity {
    pub fn parse(name: &str) -> Option<SidebarDensity> {
        match name {
            "default" => Some(SidebarDensity::Default),
            "comfortable" => Some(SidebarDensity::Comfortable),
            _ => None,
        }
    }
}

/// What a provider hands the parts inside it — React's `useSidebar()`.
#[derive(Clone)]
pub struct SidebarContext {
    pub open: bool,
    set_open: OnOpenChange,
    /// Whether any preceding inset sidebar is collapsed. The provider also
    /// reads this after layout to paint the ground beneath all its children.
    inset: Rc<Cell<Option<bool>>>,
    chrome_inset: Rc<Cell<Option<bool>>>,
}

impl SidebarContext {
    /// The context in force where this is read, if inside a provider.
    pub fn current(cx: &App) -> Option<SidebarContext> {
        scoped::<SidebarContext>(cx)
    }

    pub fn set_open(&self, open: bool, window: &mut Window, cx: &mut App) {
        (self.set_open)(open, window, cx);
    }

    pub fn toggle(&self, window: &mut Window, cx: &mut App) {
        (self.set_open)(!self.open, window, cx);
    }
}

/// Whether the column a part is drawn in has collapsed to its icons.
#[derive(Clone, Copy)]
struct IconColumn(bool);

#[derive(Clone, Copy)]
struct FixedColumn(bool);

#[derive(Clone, Copy)]
struct ContentEdge {
    first: bool,
    last: bool,
}

fn icon_column(cx: &App) -> bool {
    scoped::<IconColumn>(cx).is_some_and(|column| column.0)
}

fn sidebar_density(cx: &App) -> SidebarDensity {
    scoped::<SidebarDensity>(cx).unwrap_or(SidebarDensity::Default)
}

#[derive(Clone, Copy)]
struct IconRail {
    trailing: bool,
    content_width: f32,
}

fn trailing_rail(cx: &App) -> bool {
    scoped::<IconRail>(cx).is_some_and(|rail| rail.trailing)
}

// The window ------------------------------------------------------------------

/// The window row. It holds whether the sidebar is open, binds ⌘B to it
/// throughout its window, and is the flex row every column and the inset sit
/// in.
#[derive(IntoElement)]
pub struct SidebarProvider {
    id: ElementId,
    open: Option<bool>,
    default_open: bool,
    on_open_change: Option<OnOpenChange>,
    children: Vec<AnyElement>,
}

struct SidebarShortcut {
    open: bool,
    set_open: OnOpenChange,
    _subscription: gpui::Subscription,
}

impl SidebarProvider {
    pub fn new(id: impl Into<ElementId>) -> Self {
        SidebarProvider {
            id: id.into(),
            open: None,
            default_open: true,
            on_open_change: None,
            children: Vec::new(),
        }
    }

    /// Controlled: whether the collapsible sidebar inside is open.
    pub fn open(mut self, open: bool) -> Self {
        self.open = Some(open);
        self
    }

    pub fn default_open(mut self, open: bool) -> Self {
        self.default_open = open;
        self
    }

    pub fn on_open_change(
        mut self,
        handler: impl Fn(bool, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_open_change = Some(Rc::new(handler));
        self
    }
}

impl ParentElement for SidebarProvider {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarProvider {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let default_open = self.default_open;
        let own = window.use_keyed_state(part_id(&self.id, "open"), cx, move |_, _| default_open);
        let open = self.open.unwrap_or(*own.read(cx));
        let kept = self.open.is_none();
        let on_change = self.on_open_change.clone();
        let set_open: OnOpenChange = Rc::new(move |next, window, cx| {
            if kept {
                own.update(cx, |open, cx| {
                    *open = next;
                    cx.notify();
                });
            }
            if let Some(on_change) = &on_change {
                on_change(next, window, cx);
            }
            window.refresh();
        });
        let context = SidebarContext {
            open,
            set_open: set_open.clone(),
            inset: Rc::new(Cell::new(None)),
            chrome_inset: Rc::new(Cell::new(None)),
        };
        let shortcut = window.use_keyed_state(part_id(&self.id, "shortcut"), cx, |window, cx| {
            let window_id = window.window_handle().window_id();
            let subscription =
                cx.observe_keystrokes(move |shortcut: &mut SidebarShortcut, event, window, cx| {
                    let stroke = &event.keystroke;
                    if event.action.is_none()
                        && window.window_handle().window_id() == window_id
                        && stroke.key == "b"
                        && stroke
                            .key_char
                            .as_deref()
                            .map_or(!stroke.modifiers.shift, |character| character == "b")
                        && (stroke.modifiers.platform || stroke.modifiers.control)
                    {
                        window.prevent_default();
                        (shortcut.set_open)(!shortcut.open, window, cx);
                    }
                });
            SidebarShortcut {
                open,
                set_open: set_open.clone(),
                _subscription: subscription,
            }
        });
        shortcut.update(cx, |shortcut, _| {
            shortcut.open = open;
            shortcut.set_open = set_open;
        });
        let inset = context.inset.clone();
        let ground = cx.theme().color_surface_column.hsla();

        let tooltip_id = part_id(&self.id, "tooltips");
        TooltipProvider::new(
            tooltip_id,
            provide(
                context,
                div()
                    .id(self.id)
                    .flex()
                    .flex_1()
                    .w_full()
                    .min_w_0()
                    .min_h_0()
                    .map_paint_style(move |style, _, _| {
                        if inset.get().is_some() {
                            style.background = Some(ground.into());
                        }
                    })
                    .children(self.children),
            ),
        )
        .delay(Duration::ZERO)
    }
}

// The column ------------------------------------------------------------------

/// How far past `min_width` a pointer drag travels before collapsing the column.
const SIDEBAR_COLLAPSE_THRESHOLD: f32 = 64.0;

type OnWidthChange = Rc<dyn Fn(f32, &mut Window, &mut App)>;
type OnCollapse = Rc<dyn Fn(&mut Window, &mut App)>;

#[derive(Clone)]
struct SidebarDrag {
    key: ElementId,
    start_width: f32,
}

struct SidebarDragGhost;
impl gpui::Render for SidebarDragGhost {
    fn render(&mut self, _: &mut Window, _: &mut gpui::Context<Self>) -> impl IntoElement {
        Empty
    }
}

struct SidebarResizeState {
    width: Option<f32>,
    dragging: bool,
}

#[derive(IntoElement)]
pub struct Sidebar {
    id: Option<ElementId>,
    side: SidebarSide,
    variant: SidebarVariant,
    collapsible: SidebarCollapsible,
    collapsed: Option<bool>,
    width: Option<f32>,
    density: SidebarDensity,
    resizable: bool,
    default_width: Option<f32>,
    min_width: f32,
    max_width: f32,
    on_width_change: Option<OnWidthChange>,
    on_collapse: Option<OnCollapse>,
    collapse_threshold: f32,
    children: Vec<AnyElement>,
}

impl Sidebar {
    pub fn new() -> Self {
        Sidebar {
            id: None,
            side: SidebarSide::Left,
            variant: SidebarVariant::Sidebar,
            collapsible: SidebarCollapsible::Offcanvas,
            collapsed: None,
            width: None,
            density: SidebarDensity::Default,
            resizable: false,
            default_width: None,
            min_width: 180.0,
            max_width: 400.0,
            on_width_change: None,
            on_collapse: None,
            collapse_threshold: SIDEBAR_COLLAPSE_THRESHOLD,
            children: Vec::new(),
        }
    }

    /// Optional stable identity for stateful resizable sidebars.
    pub fn id(mut self, id: impl Into<ElementId>) -> Self {
        self.id = Some(id.into());
        self
    }

    /// The open column's width, over the frame's — React's
    /// `--sidebar-width`, which an app sets to let a person resize it.
    pub fn width(mut self, width: f32) -> Self {
        self.width = Some(width);
        self
    }

    pub fn side(mut self, side: SidebarSide) -> Self {
        self.side = side;
        self
    }

    pub fn variant(mut self, variant: SidebarVariant) -> Self {
        self.variant = variant;
        self
    }

    pub fn collapsible(mut self, collapsible: SidebarCollapsible) -> Self {
        self.collapsible = collapsible;
        self
    }

    /// Override the provider for a column controlled independently, such as
    /// the trailing inspector. A fixed column still cannot collapse.
    pub fn collapsed(mut self, collapsed: bool) -> Self {
        self.collapsed = Some(collapsed);
        self
    }

    /// Row and gutter density: [`SidebarDensity::Comfortable`] is the 32px
    /// workspace column with 8px gutters and a 32px icon rail.
    pub fn density(mut self, density: SidebarDensity) -> Self {
        self.density = density;
        self
    }

    /// Enables pointer and keyboard resizing along the column's inner edge.
    pub fn resizable(mut self, resizable: bool) -> Self {
        self.resizable = resizable;
        self
    }

    /// Initial pixel width (and double-click reset target) when `resizable` is set.
    pub fn default_width(mut self, width: f32) -> Self {
        self.default_width = Some(width);
        self
    }

    /// Narrowest width in px when `resizable` is set. Defaults to `180.0`.
    pub fn min_width(mut self, width: f32) -> Self {
        self.min_width = width;
        self
    }

    /// Widest width in px when `resizable` is set. Defaults to `400.0`.
    pub fn max_width(mut self, width: f32) -> Self {
        self.max_width = width;
        self
    }

    /// Called with the new width in px while resizing.
    pub fn on_width_change(
        mut self,
        handler: impl Fn(f32, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_width_change = Some(Rc::new(handler));
        self
    }

    /// Called when a drag past `min_width` collapses the column. Defaults to closing the provider.
    pub fn on_collapse(mut self, handler: impl Fn(&mut Window, &mut App) + 'static) -> Self {
        self.on_collapse = Some(Rc::new(handler));
        self
    }

    /// Pixels past `min_width` a drag must pass to collapse; set `0.0` to disable drag-to-collapse.
    pub fn collapse_threshold(mut self, threshold: f32) -> Self {
        self.collapse_threshold = threshold;
        self
    }

    /// Accepted for React's shape; GPUI 0.2 has no accessibility tree.
    pub fn resize_label(self, _label: impl Into<SharedString>) -> Self {
        self
    }
}

impl Default for Sidebar {
    fn default() -> Self {
        Sidebar::new()
    }
}

impl ParentElement for Sidebar {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for Sidebar {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let context = SidebarContext::current(cx);
        let open = self
            .collapsed
            .map(|collapsed| !collapsed)
            .unwrap_or_else(|| context.as_ref().is_none_or(|context| context.open));
        let left = self.side == SidebarSide::Left;
        let rule = px(t.stroke_hairline);
        let border = t.color_border.hsla();
        let collapsed = !open && self.collapsible != SidebarCollapsible::None;
        let density = self.density;
        if let Some(context) = &context {
            if left && collapsed {
                context
                    .chrome_inset
                    .set(Some(self.collapsible == SidebarCollapsible::Icon));
            }
        }
        if self.variant == SidebarVariant::Inset {
            if let Some(context) = &context {
                context
                    .inset
                    .set(Some(context.inset.get().unwrap_or(false) || collapsed));
            }
        }

        let resize_id = self.id.clone().unwrap_or_else(|| {
            if left {
                ElementId::Name("dz-sidebar-left".into())
            } else {
                ElementId::Name("dz-sidebar-right".into())
            }
        });
        let resize_state = self.resizable.then(|| {
            let default_width = self.default_width;
            window.use_keyed_state(part_id(&resize_id, "resize"), cx, move |_, _| {
                SidebarResizeState {
                    width: default_width,
                    dragging: false,
                }
            })
        });
        let own_width = resize_state.as_ref().and_then(|state| state.read(cx).width);
        let dragging = resize_state
            .as_ref()
            .is_some_and(|state| state.read(cx).dragging);
        let min_width = self.min_width;
        let max_width = self.max_width;
        let collapse_threshold = self.collapse_threshold;
        let controlled_width = self.width;
        let default_width = self.default_width;
        let on_width_change = self.on_width_change.clone();
        let on_collapse = self.on_collapse.clone();
        let collapsible = self.collapsible;

        let make_resizer =
            |current_width: f32, window: &mut Window, cx: &mut App| -> Option<AnyElement> {
                let resize_state = resize_state.as_ref()?.clone();
                let focus = kept_focus(part_id(&resize_id, "resizer-focus"), window, cx);
                let lit = dragging || focus_visible(&focus, window, cx);
                let accent = t
                    .control_color_filled_surface_normal
                    .resolve(Tint::Primary.ramp(t));
                let hairline = t.stroke_hairline;
                let group = format!("dz-sidebar-resizer-{}", if left { "left" } else { "right" });
                let grip = div()
                    .h_full()
                    .w(px(if lit { hairline * 2.0 } else { hairline }))
                    .bg(if lit {
                        accent
                    } else {
                        gpui::transparent_black()
                    })
                    .group_hover(group.clone(), move |style| {
                        style.bg(accent).w(px(hairline * 2.0))
                    });
                let commit_width: Rc<dyn Fn(f32, &mut Window, &mut App)> = {
                    let resize_state = resize_state.clone();
                    let on_width_change = on_width_change.clone();
                    Rc::new(move |next, window, cx| {
                        let clamped = next.clamp(min_width, max_width).round();
                        if controlled_width.is_none() {
                            resize_state.update(cx, |state, cx| {
                                state.width = Some(clamped);
                                cx.notify();
                            });
                        }
                        if let Some(handler) = &on_width_change {
                            handler(clamped, window, cx);
                        }
                        window.refresh();
                    })
                };
                let drag_key = resize_id.clone();
                let handle = div()
                    .id(part_id(&resize_id, "resizer"))
                    .group(group)
                    .absolute()
                    .top_0()
                    .bottom_0()
                    .map(|this| {
                        if left {
                            this.right(px(-t.spacing_2 / 2.0))
                        } else {
                            this.left(px(-t.spacing_2 / 2.0))
                        }
                    })
                    .flex()
                    .items_center()
                    .justify_center()
                    .w(px(t.spacing_2))
                    .cursor(CursorStyle::ResizeLeftRight)
                    .track_focus(&focus.clone().tab_stop(true))
                    .on_mouse_down(MouseButton::Left, |_, window, cx| pointer_down(window, cx))
                    .when(focus_visible(&focus, window, cx), |this| {
                        this.shadow(vec![gpui::BoxShadow {
                            color: crate::foundation::ring_color(t),
                            offset: gpui::point(px(0.), px(0.)),
                            blur_radius: px(0.),
                            spread_radius: px(t.focus_width + t.focus_offset - t.spacing_px),
                        }])
                    })
                    .on_drag(
                        SidebarDrag {
                            key: drag_key.clone(),
                            start_width: current_width,
                        },
                        {
                            let resize_state = resize_state.clone();
                            let drag_key = drag_key.clone();
                            move |_, position, _, cx| {
                                resize_state.update(cx, |state, _| state.dragging = true);
                                let _ = (drag_key.clone(), position);
                                cx.new(|_| SidebarDragGhost)
                            }
                        },
                    )
                    .on_drag_move::<SidebarDrag>({
                        let commit_width = commit_width.clone();
                        let resize_state = resize_state.clone();
                        let context = context.clone();
                        let on_collapse = on_collapse.clone();
                        move |event: &DragMoveEvent<SidebarDrag>, window, cx| {
                            let (key, start_width) = {
                                let drag = event.drag(cx);
                                (drag.key.clone(), drag.start_width)
                            };
                            if key != drag_key {
                                return;
                            }
                            let pos = f32::from(event.event.position.x);
                            let raw = if left {
                                pos - f32::from(event.bounds.left()) + current_width
                            } else {
                                f32::from(event.bounds.right()) - pos + current_width
                            };
                            if collapsible != SidebarCollapsible::None
                                && collapse_threshold > 0.0
                                && raw < min_width - collapse_threshold
                            {
                                resize_state.update(cx, |state, _| state.dragging = false);
                                commit_width(start_width, window, cx);
                                if let Some(on_collapse) = &on_collapse {
                                    on_collapse(window, cx);
                                } else if let Some(context) = &context {
                                    context.set_open(false, window, cx);
                                }
                                return;
                            }
                            commit_width(raw, window, cx);
                        }
                    })
                    .on_click({
                        let commit_width = commit_width.clone();
                        let resize_state = resize_state.clone();
                        move |event, window, cx| {
                            resize_state.update(cx, |state, _| state.dragging = false);
                            if event.click_count() == 2 {
                                if let Some(reset) = default_width {
                                    commit_width(reset, window, cx);
                                } else if controlled_width.is_none() {
                                    resize_state.update(cx, |state, cx| {
                                        state.width = None;
                                        cx.notify();
                                    });
                                    window.refresh();
                                }
                            }
                        }
                    })
                    .on_key_down(move |event: &KeyDownEvent, window, cx| {
                        let stroke = &event.keystroke;
                        let step = if stroke.modifiers.shift {
                            t.splitter_key_coarse_step
                        } else {
                            t.splitter_key_step
                        };
                        let (shrink, grow) = if left {
                            ("left", "right")
                        } else {
                            ("right", "left")
                        };
                        let next = match stroke.key.as_str() {
                            key if key == shrink => current_width - step,
                            key if key == grow => current_width + step,
                            "home" => min_width,
                            "end" => max_width,
                            _ => return,
                        };
                        commit_width(next, window, cx);
                        cx.stop_propagation();
                    })
                    .child(grip);
                Some(handle.into_any_element())
            };

        // The column that cannot collapse is the one nearer the content, and
        // takes the frame's width for where it stands.
        if self.collapsible == SidebarCollapsible::None {
            let (default_col_width, surface) = if left {
                (
                    t.frame_rail_width,
                    t.color_surface_column.mix(t.color_surface, 0.5),
                )
            } else {
                (t.frame_aside_width, t.color_surface_column.hsla())
            };
            let width = self.width.or(own_width).unwrap_or(default_col_width);
            let resizer = make_resizer(width, window, cx);
            return provide(
                density,
                provide(
                    RailColumn {
                        side: self.side,
                        collapsed: false,
                    },
                    provide(
                        IconColumn(false),
                        div()
                            .relative()
                            .flex()
                            .flex_col()
                            .flex_none()
                            .h_full()
                            .w(px(width))
                            .bg(surface)
                            .border_color(border)
                            .map(|this| {
                                if left {
                                    this.border_r(rule)
                                } else {
                                    this.border_l(rule)
                                }
                            })
                            .children(
                                self.children
                                    .into_iter()
                                    .map(|child| provide(FixedColumn(true), child)),
                            )
                            .children(resizer),
                    ),
                ),
            )
            .into_any_element();
        }

        if collapsed && self.collapsible == SidebarCollapsible::Offcanvas {
            return div().flex_none().w(px(0.)).into_any_element();
        }
        let icon = collapsed && self.collapsible == SidebarCollapsible::Icon;
        let full = self.width.or(own_width).unwrap_or(if left {
            t.frame_sidebar_width
        } else {
            t.frame_aside_width
        });
        let inset_by = !matches!(self.variant, SidebarVariant::Sidebar);
        let width = match (icon, inset_by) {
            (false, _) => full,
            (true, false) => t.frame_sidebar_icon_width,
            (true, true) => t.frame_sidebar_icon_width + t.spacing_4,
        };
        let resizer = (!collapsed)
            .then(|| make_resizer(width, window, cx))
            .flatten();

        let rail = IconRail {
            trailing: !left && self.collapsible == SidebarCollapsible::Icon,
            content_width: full
                - if inset_by { t.spacing_4 } else { 0. }
                - match self.variant {
                    SidebarVariant::Sidebar => t.stroke_hairline,
                    SidebarVariant::Floating => t.stroke_hairline * 2.,
                    SidebarVariant::Inset => 0.,
                },
        };
        let inner = div()
            .flex()
            .flex_col()
            .size_full()
            .bg(t.color_surface_column.hsla())
            .when(icon, |this| this.overflow_hidden())
            .when(self.variant == SidebarVariant::Floating, |this| {
                this.border(rule)
                    .border_color(border)
                    .rounded(px(t.radius_large))
                    .shadow(shadows(t.shadow_sm))
            })
            .children(
                self.children
                    .into_iter()
                    .map(|child| provide(rail, provide(FixedColumn(false), child))),
            );

        let container_width = width
            + if icon && inset_by {
                2. * t.stroke_hairline
            } else {
                0.
            };
        let container = div()
            .relative()
            .flex()
            .flex_none()
            .h_full()
            .w(px(container_width))
            .when(inset_by, |this| this.p(px(t.spacing_2)))
            .when(self.variant == SidebarVariant::Sidebar, |this| {
                this.border_color(border).map(|this| {
                    if left {
                        this.border_r(rule)
                    } else {
                        this.border_l(rule)
                    }
                })
            })
            .child(inner)
            .children(resizer);
        provide(
            density,
            provide(
                RailColumn {
                    side: self.side,
                    collapsed,
                },
                provide(
                    IconColumn(icon),
                    div()
                        .flex()
                        .flex_none()
                        .h_full()
                        .w(px(width))
                        .when(!left, |this| this.justify_end())
                        .child(container),
                ),
            ),
        )
        .into_any_element()
    }
}

/// The content beside the sidebar. Beside an `inset` column it is the raised
/// sheet, set in by the column's own step.
#[derive(IntoElement, Default)]
pub struct SidebarInset {
    children: Vec<AnyElement>,
}

impl SidebarInset {
    pub fn new() -> Self {
        SidebarInset::default()
    }
}

impl ParentElement for SidebarInset {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarInset {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let inset = SidebarContext::current(cx).and_then(|context| context.inset.get());
        let main = div()
            .relative()
            .flex()
            .flex_1()
            .flex_col()
            .min_w_0()
            .min_h_0();
        match inset {
            Some(collapsed) => {
                let step = t.spacing_2;
                let lead = if collapsed { step } else { 0.0 };
                main.m(px(step))
                    .ml(px(lead))
                    .rounded(px(t.radius_large))
                    .shadow(shadows(t.shadow_sm))
                    .bg(t.color_surface.hsla())
                    .children(self.children)
            }
            _ => main.bg(t.color_surface.hsla()).children(self.children),
        }
    }
}

// Header, content, footer -------------------------------------------------------

fn edge_strip(cx: &App) -> gpui::Div {
    let t = cx.theme();
    div()
        .flex()
        .flex_col()
        .flex_none()
        .gap(px(t.spacing_2))
        .py(px(t.spacing_2))
        .px(px(t.sidebar_padding_inline))
}

/// The strip above the rows, held at the titlebar's height so it lines up
/// with the toolbar in the pane beside it.
#[derive(IntoElement, Default)]
pub struct SidebarHeader {
    children: Vec<AnyElement>,
}

impl SidebarHeader {
    pub fn new() -> Self {
        SidebarHeader::default()
    }
}

impl ParentElement for SidebarHeader {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarHeader {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        edge_strip(cx)
            .justify_center()
            .min_h(px(t.frame_titlebar_size))
            .when(icon_column(cx), |this| {
                this.bg(t.color_surface_chrome.hsla())
            })
            .children(self.children)
    }
}

/// Pinned to the foot, whatever the content above it does.
#[derive(IntoElement, Default)]
pub struct SidebarFooter {
    children: Vec<AnyElement>,
}

impl SidebarFooter {
    pub fn new() -> Self {
        SidebarFooter::default()
    }
}

impl ParentElement for SidebarFooter {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarFooter {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        edge_strip(cx).children(self.children)
    }
}

/// The part that scrolls, so the header and the footer stay put.
#[derive(IntoElement, Default)]
pub struct SidebarContent {
    children: Vec<AnyElement>,
    scroll_handle: Option<gpui::ScrollHandle>,
}

impl SidebarContent {
    pub fn new() -> Self {
        SidebarContent::default()
    }

    /// Track or control this column's own scroll position.
    pub fn scroll_handle(mut self, handle: gpui::ScrollHandle) -> Self {
        self.scroll_handle = Some(handle);
        self
    }
}

impl ParentElement for SidebarContent {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarContent {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let fixed = scoped::<FixedColumn>(cx).is_some_and(|column| column.0);
        let count = self.children.len();
        div()
            .id("dz-sidebar-content")
            .when_some(self.scroll_handle, |this, handle| {
                this.track_scroll(&handle)
            })
            .flex()
            .flex_col()
            .flex_1()
            .min_h_0()
            .py(px(if fixed { t.spacing_2_5 } else { t.spacing_2 }))
            .overflow_y_scroll()
            .children(self.children.into_iter().enumerate().map(|(index, child)| {
                provide(
                    ContentEdge {
                        first: fixed && index == 0,
                        last: fixed && index + 1 == count,
                    },
                    child,
                )
            }))
    }
}

/// A hairline between runs, set in to the rows' edge.
#[derive(IntoElement, Default)]
pub struct SidebarSeparator;

impl SidebarSeparator {
    pub fn new() -> Self {
        SidebarSeparator
    }
}

impl RenderOnce for SidebarSeparator {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        div()
            .flex_none()
            .h(px(t.stroke_hairline))
            .mx(px(t.sidebar_padding_inline))
            .bg(t.color_border.hsla())
    }
}

// Groups ----------------------------------------------------------------------------

/// A run of rows, and the label that names it.
#[derive(IntoElement, Default)]
pub struct SidebarGroup {
    children: Vec<AnyElement>,
}

impl SidebarGroup {
    pub fn new() -> Self {
        SidebarGroup::default()
    }
}

impl ParentElement for SidebarGroup {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarGroup {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let edge = scoped::<ContentEdge>(cx);
        div()
            .relative()
            .flex()
            .flex_col()
            .w_full()
            .min_w_0()
            .py(px(t.spacing_1_5))
            .when(edge.is_some_and(|edge| edge.first), |this| this.pt_0())
            .when(edge.is_some_and(|edge| edge.last), |this| this.pb_0())
            .px(px(t.sidebar_padding_inline))
            .children(self.children.into_iter().map(|child| {
                provide(
                    ContentEdge {
                        first: false,
                        last: false,
                    },
                    child,
                )
            }))
    }
}

/// A group's heading: a faint `SectionLabel` on the rows' own inset. Gone
/// once only the glyphs show.
///
/// Its line reserves `sidebar.group-label-height` — a step of the control
/// scale, the height of the button a heading can carry — so the label and
/// that button share a centre. A heading with an [`action`](Self::action)
/// is a row of two columns: the label taking what is left, wrapping before
/// it reaches the button, and the button a column of its own.
#[derive(IntoElement, Default)]
pub struct SidebarGroupLabel {
    children: Vec<AnyElement>,
    action: Option<AnyElement>,
}

impl SidebarGroupLabel {
    pub fn new() -> Self {
        SidebarGroupLabel::default()
    }

    /// The button on the heading's trailing edge — a [`SidebarGroupAction`].
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.action = Some(action.into_any_element());
        self
    }
}

impl ParentElement for SidebarGroupLabel {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarGroupLabel {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let compact = icon_column(cx);
        let width = scoped::<IconRail>(cx).map(|r| r.content_width - 2. * t.sidebar_padding_inline);
        let label = div()
            .flex()
            .flex_none()
            .items_center()
            .min_h(px(t.sidebar_group_label_height))
            .py(px(t.spacing_1))
            .px(px(t.sidebar_item_padding_inline))
            .type_style(t.label_tiny)
            .text_color(t.color_content_faint.hsla())
            // A column, so the text is handed the label's width and wraps
            // in it: a row's text item never shrinks below its full advance.
            .child(
                div()
                    .flex()
                    .flex_col()
                    .flex_1()
                    .min_w_0()
                    .children(self.children),
            );
        let heading = if let Some(action) = self.action {
            div()
                .flex()
                .flex_none()
                .items_center()
                .child(label.flex_1().min_w_0())
                .child(div().flex().flex_none().ml(px(t.spacing_1)).child(action))
        } else {
            label
        };
        // Keep even a wrapped heading at its expanded height.
        heading
            .when(compact, |this| {
                this.invisible().when_some(width, |this, w| this.w(px(w)))
            })
            .into_any_element()
    }
}

#[derive(IntoElement, Default)]
pub struct SidebarGroupContent {
    children: Vec<AnyElement>,
}

impl SidebarGroupContent {
    pub fn new() -> Self {
        SidebarGroupContent::default()
    }
}

impl ParentElement for SidebarGroupContent {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarGroupContent {
    fn render(self, _: &mut Window, _: &mut App) -> impl IntoElement {
        div().w_full().children(self.children)
    }
}

// Menus -----------------------------------------------------------------------------

#[derive(IntoElement, Default)]
pub struct SidebarMenu {
    children: Vec<AnyElement>,
}

impl SidebarMenu {
    pub fn new() -> Self {
        SidebarMenu::default()
    }
}

impl ParentElement for SidebarMenu {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarMenu {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        div()
            .flex()
            .flex_col()
            .gap(px(t.frame_nav_gap))
            .w_full()
            .min_w_0()
            .children(self.children)
    }
}

/// What a row tells the count beside it: which recipe it marks itself with,
/// and whether it is the current page. The count is the row's sibling, so
/// it is written into the item as the row lays out and read as the count
/// lays out after it.
#[derive(Clone, Copy)]
struct RowMark {
    variant: Variant,
    tint: Tint,
    active: bool,
}

#[derive(Clone)]
struct ItemSlot {
    mark: Rc<Cell<Option<RowMark>>>,
    has_badge: bool,
    has_hover_action: bool,
    action_popup_open: Rc<Cell<bool>>,
    focus: Option<FocusHandle>,
    hovered: Option<Rc<Cell<bool>>>,
    parent: Option<Rc<ItemSlot>>,
}

impl ItemSlot {
    fn revealed(&self, window: &Window, cx: &App) -> bool {
        self.hovered.as_ref().is_some_and(|hovered| hovered.get())
            || self
                .focus
                .as_ref()
                .is_some_and(|focus| focus.contains_focused(window, cx))
            || self
                .parent
                .as_ref()
                .is_some_and(|parent| parent.revealed(window, cx))
    }
}

const ITEM_GROUP: &str = "dz-sidebar-menu-item";

/// One entry of a menu: a row, and anything on its trailing edge.
#[derive(IntoElement, Default)]
pub struct SidebarMenuItem {
    id: Option<ElementId>,
    badge: Option<AnyElement>,
    action: Option<AnyElement>,
    children: Vec<AnyElement>,
}

impl SidebarMenuItem {
    pub fn new() -> Self {
        SidebarMenuItem::default()
    }

    /// Stable identity for an item with custom child views. Ordinary items
    /// derive it from their row or action button's identity.
    pub fn id(mut self, id: impl Into<ElementId>) -> Self {
        self.id = Some(id.into());
        self
    }

    /// A button on the trailing edge, reserving space in the row's label.
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.action = Some(crate::foundation::precise_text(action.into_any_element()));
        self
    }

    /// A count on the row's trailing edge. The row keeps its label clear of
    /// it, and the count takes the row's ink when the row is selected. The
    /// item places it; a [`SidebarMenuBadge`] draws only the count's box.
    pub fn badge(mut self, badge: impl IntoElement) -> Self {
        self.badge = Some(badge.into_any_element());
        self
    }
}

impl ParentElement for SidebarMenuItem {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarMenuItem {
    fn render(mut self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let trailing = self.action.is_some() || self.children.iter_mut().any(has_action);
        let has_hover_action = self.action.as_mut().is_some_and(has_hover_action_el)
            || self.children.iter_mut().any(has_hover_action_el);
        let identity = self
            .id
            .or_else(|| self.children.iter_mut().find_map(item_identity))
            .or_else(|| self.action.as_mut().and_then(item_identity));
        let state = identity.as_ref().map(|id| {
            let state = window.use_keyed_state(part_id(&id, "item-focus"), cx, |window, cx| {
                let focus = cx.focus_handle();
                let enter = window.on_focus_in(&focus, cx, refresh_item);
                let exit =
                    window.on_focus_out(&focus, cx, |_, window, cx| refresh_item(window, cx));
                (focus, Rc::new(Cell::new(false)), enter, exit)
            });
            (state.read(cx).0.clone(), state.read(cx).1.clone())
        });
        let focus = state.as_ref().map(|state| state.0.clone());
        let hovered = state.map(|state| state.1);
        let slot = ItemSlot {
            mark: Rc::new(Cell::new(None)),
            has_badge: self.badge.is_some() || trailing,
            has_hover_action,
            action_popup_open: Rc::new(Cell::new(false)),
            focus: focus.clone(),
            hovered: hovered.clone(),
            parent: scoped::<ItemSlot>(cx).map(Rc::new),
        };
        let item = div()
            .relative()
            .group(ITEM_GROUP)
            .when_some(focus, |item, focus| item.track_focus(&focus))
            .children(self.children)
            .children(self.action)
            .children(self.badge.map(|badge| {
                div()
                    .absolute()
                    .top_0()
                    .bottom_0()
                    .map(|this| {
                        if trailing_rail(cx) {
                            this.left(px(t.spacing_1))
                        } else {
                            this.right(px(t.spacing_1))
                        }
                    })
                    .flex()
                    .items_center()
                    .child(badge)
            }));
        let item = match identity {
            Some(id) => item
                .id(part_id(&id, "item"))
                .when_some(hovered, |item, hovered| {
                    item.on_hover(move |next, window, cx| {
                        if hovered.replace(*next) != *next {
                            refresh_item(window, cx);
                        }
                    })
                })
                .into_any_element(),
            None => item.into_any_element(),
        };
        provide(slot, item)
    }
}

fn refresh_item(window: &mut Window, cx: &mut App) {
    window
        .spawn(cx, async move |cx| {
            let _ = cx.update(|window, _| window.refresh());
        })
        .detach();
}

fn item_identity(element: &mut AnyElement) -> Option<ElementId> {
    if element.downcast_mut::<AnyElement>().is_some() {
        return item_identity(element.downcast_mut::<AnyElement>().unwrap());
    }
    if element.transparent_child_mut().is_some() {
        return item_identity(element.transparent_child_mut().unwrap());
    }
    if let Some(row) = element.downcast_mut::<Component<SidebarMenuButton>>() {
        return row.component_mut().map(|row| row.id.clone());
    }
    element
        .downcast_mut::<Component<SidebarMenuAction>>()?
        .component_mut()
        .map(|action| action.identity())
}

fn has_action(element: &mut AnyElement) -> bool {
    if element.downcast_mut::<AnyElement>().is_some() {
        return has_action(element.downcast_mut::<AnyElement>().unwrap());
    }
    if element.transparent_child_mut().is_some() {
        return has_action(element.transparent_child_mut().unwrap());
    }
    element
        .downcast_mut::<Component<SidebarMenuAction>>()
        .is_some()
}

fn has_hover_action_el(element: &mut AnyElement) -> bool {
    if element.downcast_mut::<AnyElement>().is_some() {
        return has_hover_action_el(element.downcast_mut::<AnyElement>().unwrap());
    }
    if element.transparent_child_mut().is_some() {
        return has_hover_action_el(element.transparent_child_mut().unwrap());
    }
    element
        .downcast_mut::<Component<SidebarMenuAction>>()
        .and_then(|action| action.component_mut())
        .is_some_and(|action| action.is_show_on_hover())
}

/// `medium` in a sidebar, `small` in a narrower second column, `large` for
/// a two-line row.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarMenuButtonSize {
    Small,
    #[default]
    Medium,
    Large,
}

impl SidebarMenuButtonSize {
    pub fn parse(name: &str) -> Option<SidebarMenuButtonSize> {
        match name {
            "small" => Some(SidebarMenuButtonSize::Small),
            "medium" => Some(SidebarMenuButtonSize::Medium),
            "large" => Some(SidebarMenuButtonSize::Large),
            _ => None,
        }
    }
}

type OnClick = Rc<dyn Fn(&ClickEvent, &mut Window, &mut App)>;

/// One row of the column. The variant decides how the row marks itself as
/// the current page — `filled` by default — and its hover follows from that.
#[derive(IntoElement)]
pub struct SidebarMenuButton {
    id: ElementId,
    active: bool,
    icon: Option<AnyElement>,
    size: SidebarMenuButtonSize,
    variant: Variant,
    tint: Tint,
    disabled: bool,
    tooltip: Option<AnyElement>,
    on_click: Option<OnClick>,
    children: Vec<AnyElement>,
}

impl SidebarMenuButton {
    pub fn new(id: impl Into<ElementId>) -> Self {
        SidebarMenuButton {
            id: id.into(),
            active: false,
            icon: None,
            size: SidebarMenuButtonSize::Medium,
            variant: Variant::Filled,
            tint: Tint::Primary,
            disabled: false,
            tooltip: None,
            on_click: None,
            children: Vec::new(),
        }
    }

    /// Marks this row as the page or pane currently shown.
    pub fn active(mut self, active: bool) -> Self {
        self.active = active;
        self
    }

    /// Leading glyph. It follows the row's colour.
    pub fn icon(mut self, icon: impl IntoElement) -> Self {
        self.icon = Some(icon.into_any_element());
        self
    }

    pub fn size(mut self, size: SidebarMenuButtonSize) -> Self {
        self.size = size;
        self
    }

    pub fn variant(mut self, variant: Variant) -> Self {
        self.variant = variant;
        self
    }

    pub fn tint(mut self, tint: Tint) -> Self {
        self.tint = tint;
        self
    }

    pub fn disabled(mut self, disabled: bool) -> Self {
        self.disabled = disabled;
        self
    }

    /// The reminder shown to the right while the provider is collapsed.
    pub fn tooltip(mut self, label: impl IntoElement) -> Self {
        self.tooltip = Some(crate::foundation::text_child(label));
        self
    }

    pub fn on_click(
        mut self,
        handler: impl Fn(&ClickEvent, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_click = Some(Rc::new(handler));
        self
    }
}

impl ParentElement for SidebarMenuButton {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

/// A row's resting, hovered and selected colours: (surface, content, ring).
struct RowColors {
    rest: (Option<Hsla>, Hsla, Option<Hsla>),
    hover: Option<(Option<Hsla>, Hsla, Option<Hsla>)>,
}

fn row_colors(variant: Variant, tint: Tint, active: bool, cx: &App) -> RowColors {
    let t = cx.theme();
    let ramp = tint.ramp(t);
    let nav = t.color_content_nav.hsla();
    let ink = t.color_content.hsla();
    let grey_hover = Some((
        Some(t.control_color_recessed_surface_normal.resolve(ramp)),
        ink,
        None,
    ));
    match variant {
        Variant::Filled if active => RowColors {
            rest: (
                Some(t.control_color_filled_surface_normal.resolve(ramp)),
                t.control_color_filled_content_normal.resolve(ramp),
                None,
            ),
            hover: None,
        },
        Variant::Filled => RowColors {
            rest: (None, nav, None),
            hover: Some((
                Some(t.control_color_plain_surface_hovered.resolve(ramp)),
                ink,
                None,
            )),
        },
        Variant::Tinted if active => RowColors {
            rest: (
                Some(t.control_color_tinted_surface_normal.resolve(ramp)),
                t.control_color_tinted_content_normal.resolve(ramp),
                None,
            ),
            hover: None,
        },
        Variant::Outlined if active => RowColors {
            rest: (
                None,
                t.control_color_outlined_content_normal.resolve(ramp),
                Some(t.control_color_outlined_border_normal.resolve(ramp)),
            ),
            hover: None,
        },
        Variant::Recessed if active => RowColors {
            rest: (
                Some(t.control_color_recessed_surface_hovered.resolve(ramp)),
                t.control_color_recessed_content_normal.resolve(ramp),
                None,
            ),
            hover: None,
        },
        Variant::Tinted | Variant::Outlined | Variant::Recessed => RowColors {
            rest: (None, nav, None),
            hover: grey_hover,
        },
        Variant::Normal if active => RowColors {
            rest: (
                Some(t.control_color_normal_surface_hovered.resolve(ramp)),
                t.control_color_normal_content_normal.resolve(ramp),
                Some(t.control_color_normal_border_normal.resolve(ramp)),
            ),
            hover: None,
        },
        Variant::Normal => {
            let surface = Some(t.control_color_normal_surface_normal.resolve(ramp));
            RowColors {
                rest: (surface, nav, Some(t.color_border.hsla())),
                hover: Some((
                    surface,
                    nav,
                    Some(t.control_color_outlined_border_hovered.resolve(ramp)),
                )),
            }
        }
        Variant::Plain => RowColors {
            rest: (
                None,
                t.control_color_plain_content_normal.resolve(ramp),
                None,
            ),
            hover: Some((
                Some(t.control_color_plain_surface_hovered.resolve(ramp)),
                t.control_color_plain_content_hovered.resolve(ramp),
                None,
            )),
        },
    }
}

fn hairline_ring(color: Hsla, width: f32) -> gpui::BoxShadow {
    gpui::BoxShadow {
        color,
        offset: gpui::point(px(0.), px(0.)),
        blur_radius: px(0.),
        spread_radius: px(width),
    }
}

impl RenderOnce for SidebarMenuButton {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let icon_mode = icon_column(cx);
        let slot = scoped::<ItemSlot>(cx);
        if let Some(slot) = &slot {
            slot.mark.set(Some(RowMark {
                variant: self.variant,
                tint: self.tint,
                active: self.active,
            }));
        }
        let has_badge = slot.is_some_and(|slot| slot.has_badge);
        let focus = kept_focus(part_id(&self.id, "focus"), window, cx);
        let press = ButtonPress::new(&self.id, &focus, self.disabled, window, cx);
        let visible = !self.disabled && focus_visible(&focus, window, cx);
        let hairline = t.stroke_hairline;

        let mut row = div()
            .id(self.id.clone())
            .flex()
            .items_center()
            .w_full()
            .gap(px(t.spacing_1_5))
            .rounded(px(t.radius_small))
            .type_style(t.label_medium.with_weight(500))
            .line_height(px(t.label_medium.size));

        let comfortable = sidebar_density(cx) == SidebarDensity::Comfortable;
        let comfortable_item = t.icon_medium + t.spacing_2 * 2.0;
        let gutter = t.sidebar_item_padding_inline;
        row = match self.size {
            SidebarMenuButtonSize::Medium if comfortable => {
                row.min_h(px(comfortable_item)).py(px(0.)).px(px(gutter))
            }
            SidebarMenuButtonSize::Medium => row.py(px(t.spacing_2)).px(px(gutter)),
            SidebarMenuButtonSize::Small => row.py(px(t.menu_item_padding)).px(px(gutter)),
            SidebarMenuButtonSize::Large => row
                .min_h(px(t.spacing_12))
                .py(px(t.spacing_2))
                .px(px(gutter))
                .rounded(px(t.radius_large)),
        };
        if trailing_rail(cx) {
            row = row.flex_row_reverse();
            if has_badge && !icon_mode {
                row = row.pl(px(t.spacing_8));
            }
        } else if has_badge && !icon_mode {
            row = row.pr(px(t.spacing_8));
        }
        if icon_mode {
            row = row.gap(px(0.)).overflow_hidden();
            if self.icon.is_none() {
                row = row.child(div().h(px(t.label_medium.size)));
            }
        }
        if self.variant == Variant::Plain {
            row = row.font_weight(t.label_medium.font_weight());
        }

        let mut shadow = Vec::new();
        if self.disabled {
            row = row
                .text_color(
                    t.control_color_normal_content_disabled
                        .resolve(self.tint.ramp(t)),
                )
                .cursor_not_allowed();
        } else {
            let colors = row_colors(self.variant, self.tint, self.active, cx);
            let (surface, content, ring_color) = colors.rest;
            row = row
                .text_color(content)
                .when_some(surface, |this, surface| this.bg(surface))
                .cursor_pointer();
            if let Some(ring_color) = ring_color {
                shadow.push(hairline_ring(ring_color, hairline));
            }
            if let Some((surface, content, ring_color)) = colors.hover {
                let mut hover_shadow = Vec::new();
                if let Some(ring_color) = ring_color {
                    hover_shadow.push(hairline_ring(ring_color, hairline));
                }
                if visible {
                    hover_shadow.push(ring(t));
                }
                row = row.hover(move |style| {
                    let style = style.text_color(content);
                    let style = match surface {
                        Some(surface) => style.bg(surface),
                        None => style,
                    };
                    if hover_shadow.is_empty() {
                        style
                    } else {
                        style.shadow(hover_shadow.clone())
                    }
                });
            }
            row = row
                .track_focus(&focus.clone().tab_stop(true))
                .on_mouse_down(MouseButton::Left, |_, window, cx| pointer_down(window, cx));
        }
        if visible {
            shadow.push(ring(t));
        }
        if !shadow.is_empty() {
            row = row.shadow(shadow);
        }

        let label = div()
            .min_w_0()
            .overflow_hidden()
            .whitespace_nowrap()
            .text_ellipsis()
            .children(self.children);

        let row = row
            .when_some(self.icon, |this, icon| {
                // Boxed to the row's line so the taller glyph overflows rather
                // than stretching the row.
                this.child(icon_slot(
                    t.icon_medium,
                    div()
                        .flex()
                        .flex_none()
                        .items_center()
                        .justify_center()
                        .w(px(t.icon_medium))
                        .h(px(t.label_medium.size))
                        .child(icon),
                ))
            })
            .when(!icon_mode, |this| {
                this.child(crate::foundation::text_child(label))
            });
        let on_click = self.on_click.map(|handler| {
            Box::new(
                move |event: &ClickEvent, window: &mut Window, cx: &mut App| {
                    handler(event, window, cx)
                },
            ) as crate::foundation::press::OnClick
        });
        match self.tooltip {
            Some(label) => Tooltip::new(part_id(&self.id, "tooltip"), label)
                .side(Side::Right)
                .delay(std::time::Duration::ZERO)
                .disabled(SidebarContext::current(cx).is_none_or(|context| context.open))
                .bind_button(row, &focus, press, on_click, window, cx),
            None => press.bind(row, on_click).into_any_element(),
        }
    }
}

/// A count on a row's trailing edge, in the row's own colour.
#[derive(IntoElement, Default)]
pub struct SidebarMenuBadge {
    children: Vec<AnyElement>,
}

impl SidebarMenuBadge {
    pub fn new() -> Self {
        SidebarMenuBadge::default()
    }
}

impl ParentElement for SidebarMenuBadge {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for SidebarMenuBadge {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        if icon_column(cx) {
            return div().into_any_element();
        }
        let slot = scoped::<ItemSlot>(cx);
        let mark = slot.as_ref().and_then(|slot| slot.mark.get());
        let swap_on_hover = slot.as_ref().is_some_and(|slot| slot.has_hover_action);
        let swapped = swap_on_hover
            && slot
                .as_ref()
                .is_some_and(|slot| slot.revealed(window, cx) || slot.action_popup_open.get());
        let selected_ink = mark.filter(|mark| mark.active).map(|mark| {
            let ramp = mark.tint.ramp(t);
            match mark.variant {
                Variant::Filled => t.control_color_filled_content_normal.resolve(ramp),
                Variant::Tinted => t.control_color_tinted_content_normal.resolve(ramp),
                Variant::Outlined => t.control_color_outlined_content_normal.resolve(ramp),
                _ => t.color_content.hsla(),
            }
        });
        let ink = t.color_content.hsla();
        div()
            .flex()
            .items_center()
            .justify_center()
            .h(px(t.spacing_5))
            .min_w(px(t.spacing_5))
            .px(px(t.spacing_1))
            .rounded(px(t.radius_small))
            .font_family(t.caption_small.face.family())
            .text_size(px(t.caption_small.size))
            .font_weight(t.label_medium.font_weight())
            .tabular_nums()
            .when(swapped, |this| this.opacity(0.))
            .when(swap_on_hover, |this| {
                this.group_hover(ITEM_GROUP, |style| style.opacity(0.))
            })
            .map(|this| match selected_ink {
                Some(color) => this.text_color(color),
                None => this
                    .text_color(t.color_content_nav.hsla())
                    .group_hover(ITEM_GROUP, move |style| style.text_color(ink)),
            })
            .children(self.children)
            .into_any_element()
    }
}

/// The toolbar button that opens and closes the sidebar: a medium plain
/// `IconButton`, a panel glyph by default.
#[derive(IntoElement)]
pub struct SidebarTrigger {
    id: ElementId,
    icon: Option<AnyElement>,
    on_click: Option<OnClick>,
}

impl SidebarTrigger {
    pub fn new(id: impl Into<ElementId>) -> Self {
        SidebarTrigger {
            id: id.into(),
            icon: None,
            on_click: None,
        }
    }

    /// The glyph; a panel by default.
    pub fn icon(mut self, icon: impl IntoElement) -> Self {
        self.icon = Some(icon.into_any_element());
        self
    }

    /// Heard before the sidebar toggles.
    pub fn on_click(
        mut self,
        handler: impl Fn(&ClickEvent, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_click = Some(Rc::new(handler));
        self
    }
}

impl RenderOnce for SidebarTrigger {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let profile = Size::Medium.profile(t);
        let context = SidebarContext::current(cx);
        let focus = kept_focus(part_id(&self.id, "focus"), window, cx);
        let visible = focus_visible(&focus, window, cx);
        let wash = t.color_surface_subtle.hsla();
        let ink = t.color_content.hsla();
        let on_click = self.on_click;
        icon_slot(
            profile.icon_size,
            div()
                .id(self.id)
                .flex()
                .flex_none()
                .items_center()
                .justify_center()
                .size(px(profile.size))
                .rounded(px(profile.radius))
                .border(px(t.spacing_px))
                .border_color(gpui::transparent_black())
                .text_color(t.color_content_subtle.hsla())
                .cursor_pointer()
                .hover(move |style| style.bg(wash).text_color(ink))
                .track_focus(&focus.clone().tab_stop(true))
                .on_mouse_down(MouseButton::Left, |_, window, cx| pointer_down(window, cx))
                .when(visible, |this| this.shadow(vec![ring(t)]))
                .on_click(move |event, window, cx| {
                    if let Some(on_click) = &on_click {
                        on_click(event, window, cx);
                    }
                    if let Some(context) = &context {
                        context.toggle(window, cx);
                    }
                })
                .child(self.icon.unwrap_or_else(|| {
                    Icon::new(glyphs::PANEL_LEFT_20_REGULAR).into_any_element()
                })),
        )
    }
}

/// The nested rows under a menu entry, set in beneath its glyph and joined
/// by a hairline. Hidden when its sidebar shows only icons.
#[derive(IntoElement, Default)]
pub struct SidebarMenuSub {
    children: Vec<AnyElement>,
}

impl SidebarMenuSub {
    pub fn new() -> Self {
        Self::default()
    }
}
impl ParentElement for SidebarMenuSub {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}
impl RenderOnce for SidebarMenuSub {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        div()
            .when(icon_column(cx), |this| this.invisible())
            .flex()
            .flex_col()
            .min_w_0()
            .gap(px(t.frame_nav_gap))
            .mx(px(t.spacing_3_5))
            .py(px(t.spacing_0_5))
            .pl(px(t.sidebar_item_padding_inline))
            .border_l(px(t.stroke_hairline))
            .border_color(t.color_border.hsla())
            .children(self.children)
            .into_any_element()
    }
}

/// One nested entry. Its row state belongs to this entry, so it cannot
/// recolour a badge on the parent entry.
#[derive(IntoElement, Default)]
pub struct SidebarMenuSubItem {
    children: Vec<AnyElement>,
}
impl SidebarMenuSubItem {
    pub fn new() -> Self {
        Self::default()
    }
}
impl ParentElement for SidebarMenuSubItem {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}
impl RenderOnce for SidebarMenuSubItem {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        provide(
            ItemSlot {
                mark: Rc::new(Cell::new(None)),
                has_badge: false,
                has_hover_action: false,
                action_popup_open: Rc::new(Cell::new(false)),
                focus: None,
                hovered: None,
                parent: scoped::<ItemSlot>(cx).map(Rc::new),
            },
            div().relative().children(self.children),
        )
    }
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum SidebarMenuSubButtonSize {
    Small,
    #[default]
    Medium,
}
impl SidebarMenuSubButtonSize {
    pub fn parse(value: &str) -> Option<Self> {
        match value {
            "small" => Some(Self::Small),
            "medium" => Some(Self::Medium),
            _ => None,
        }
    }
}

/// A nested row uses the same recipes and native keyboard behavior as a
/// top-level row, at the medium size by default.
#[derive(IntoElement)]
pub struct SidebarMenuSubButton {
    button: SidebarMenuButton,
}
impl SidebarMenuSubButton {
    pub fn new(id: impl Into<ElementId>) -> Self {
        Self {
            button: SidebarMenuButton::new(id).size(SidebarMenuButtonSize::Medium),
        }
    }
    pub fn size(mut self, size: SidebarMenuSubButtonSize) -> Self {
        self.button = self.button.size(match size {
            SidebarMenuSubButtonSize::Small => SidebarMenuButtonSize::Small,
            SidebarMenuSubButtonSize::Medium => SidebarMenuButtonSize::Medium,
        });
        self
    }
    pub fn active(mut self, active: bool) -> Self {
        self.button = self.button.active(active);
        self
    }
    pub fn icon(mut self, icon: impl IntoElement) -> Self {
        self.button = self.button.icon(icon);
        self
    }
    pub fn variant(mut self, variant: Variant) -> Self {
        self.button = self.button.variant(variant);
        self
    }
    pub fn tint(mut self, tint: Tint) -> Self {
        self.button = self.button.tint(tint);
        self
    }
    pub fn disabled(mut self, disabled: bool) -> Self {
        self.button = self.button.disabled(disabled);
        self
    }
    pub fn on_click(
        mut self,
        handler: impl Fn(&ClickEvent, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.button = self.button.on_click(handler);
        self
    }
}
impl ParentElement for SidebarMenuSubButton {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.button.extend(elements);
    }
}
impl RenderOnce for SidebarMenuSubButton {
    fn render(self, _: &mut Window, _: &mut App) -> impl IntoElement {
        self.button
    }
}

/// The collapsed leading rail's titlebar clearance, read by WindowMain.
pub(crate) fn window_chrome_inset(cx: &App) -> Option<bool> {
    SidebarContext::current(cx).and_then(|context| context.chrome_inset.get())
}
