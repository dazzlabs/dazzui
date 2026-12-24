//! The sheet a modal form or a confirmation is built in: a scrim over the
//! whole window, the sheet centred on it, and the header, body and footer as
//! separate parts so a sheet can leave one out.
//!
//! Escape and a press on the scrim close it (unless it is not `dismissible`);
//! focus moves into the sheet when it opens and back to where it was when it
//! closes. Tab and Shift-Tab stay inside the sheet.

use crate::tokens::prelude::*;
use std::rc::Rc;

use gpui::{
    AnchoredPositionMode, AnyElement, App, Div, ElementId, Entity, FocusHandle, InteractiveElement,
    IntoElement, KeyDownEvent, ParentElement, RenderOnce, Stateful, StatefulInteractiveElement,
    Styled, Window, anchored, div, point, prelude::FluentBuilder, px,
};

use crate::components::collapsible::{OnOpenChange, part_id};
use crate::foundation::motion::{Motion, Presence};
use crate::foundation::press::ButtonPress;
use crate::foundation::{Length, StyledExt, Tint, provide, scoped};
use crate::theme::ActiveTheme;
use crate::tokens::{Face, shadows};

/// `danger` is what a destructive confirmation wears.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum DialogTone {
    #[default]
    Default,
    Danger,
}

impl DialogTone {
    pub fn parse(name: &str) -> Option<DialogTone> {
        match name {
            "default" => Some(DialogTone::Default),
            "danger" => Some(DialogTone::Danger),
            _ => None,
        }
    }
}

/// What the parts inside an open sheet use to shut it — a `DialogClose`, a
/// `DrawerClose`, or a host's own control.
#[derive(Clone)]
pub struct DialogHandle {
    set_open: OnOpenChange,
}

impl DialogHandle {
    pub fn close(&self, window: &mut Window, cx: &mut App) {
        (self.set_open)(false, window, cx);
    }

    /// The handle of the sheet being drawn, for a part inside it.
    pub fn current(cx: &App) -> Option<DialogHandle> {
        scoped::<DialogHandle>(cx)
    }
}

pub(crate) struct ModalState {
    open: bool,
    was_mounted: bool,
    restore: Option<FocusHandle>,
    focus: FocusHandle,
    scope: Rc<crate::foundation::focus::ModalScope>,
    presence: Presence,
}

/// The open state of a modal — controlled or kept — and the setter every
/// press that opens or shuts it goes through.
pub(crate) struct Modal {
    pub open: bool,
    pub mounted: bool,
    pub amount: f32,
    pub set_open: OnOpenChange,
    pub focus: FocusHandle,
    scope: Rc<crate::foundation::focus::ModalScope>,
}

pub(crate) fn modal(
    id: &ElementId,
    controlled: Option<bool>,
    default_open: bool,
    on_open_change: Option<OnOpenChange>,
    focus_first: bool,
    window: &mut Window,
    cx: &mut App,
) -> Modal {
    let frame = Motion::frame(cx);
    let initially_open = controlled.unwrap_or(default_open);
    let state: Entity<ModalState> =
        window.use_keyed_state(part_id(id, "modal"), cx, move |window, cx| {
            let focus = cx.focus_handle();
            ModalState {
                open: default_open,
                was_mounted: false,
                restore: None,
                scope: crate::foundation::focus::ModalScope::new(focus.clone(), window),
                focus,
                presence: Presence::new(initially_open, frame.elapsed),
            }
        });
    let open = controlled.unwrap_or(state.read(cx).open);
    let t = cx.theme();
    let presence = state.update(cx, |state, _| {
        state
            .presence
            .sample(open, frame, t.motion_duration, t.motion_easing)
    });
    if presence.animating {
        window.request_animation_frame();
    }
    let scope = state.read(cx).scope.clone();
    scope.set_open(presence.mounted, cx);

    // Focus goes into the sheet as it opens, and back where it came from as
    // its exit finishes.
    let (was_mounted, focus) = {
        let state = state.read(cx);
        (state.was_mounted, state.focus.clone())
    };
    if presence.mounted != was_mounted {
        let mounted = presence.mounted;
        let restore = if mounted { window.focused(cx) } else { None };
        let back = state.update(cx, |state, _| {
            state.was_mounted = mounted;
            if mounted {
                state.restore = restore;
                None
            } else {
                state.restore.take()
            }
        });
        let into = focus.clone();
        window.defer(cx, move |window, cx| {
            if mounted {
                window.focus(&into);
                if focus_first {
                    crate::foundation::focus::cycle_in(&into, false, window, cx);
                }
            } else if let Some(back) = back {
                window.focus(&back);
            }
        });
    }

    let kept = controlled.is_none();
    let set_open: OnOpenChange = Rc::new(move |next, window, cx| {
        if next == if kept { state.read(cx).open } else { open } {
            return;
        }
        if kept {
            state.update(cx, |state, cx| {
                state.open = next;
                cx.notify();
            });
        }
        if let Some(on_open_change) = &on_open_change {
            on_open_change(next, window, cx);
        }
        window.refresh();
    });
    Modal {
        open,
        mounted: presence.mounted,
        amount: presence.amount,
        set_open,
        focus,
        scope,
    }
}

/// A trigger, drawn in place and wired to open the sheet.
pub(crate) fn trigger(
    id: ElementId,
    trigger: AnyElement,
    set_open: OnOpenChange,
    window: &mut Window,
    cx: &mut App,
) -> AnyElement {
    let focus = crate::components::checkbox::kit::focus_handle(&id, window, cx);
    let press = ButtonPress::new(&id, &focus, false, window, cx);
    press
        .bind(
            div()
                .id(id)
                .track_focus(&focus)
                .flex()
                .flex_none()
                .child(trigger),
            Some(Box::new(move |_, window, cx| set_open(true, window, cx))),
        )
        .into_any_element()
}

/// The layer a modal is drawn on: over everything, covering the window, the
/// scrim behind whatever `sheet` positions on it. The layer sets the text
/// style afresh, since a deferred element inherits none.
pub(crate) fn modal_layer(
    id: &ElementId,
    modal: &Modal,
    dismissible: bool,
    sheet: impl IntoElement,
    window: &mut Window,
    cx: &mut App,
) -> AnyElement {
    let t = cx.theme();
    let viewport = window.viewport_size();
    let scrim = t.dialog_scrim.resolve(Tint::Neutral.ramp(t));
    let handle = DialogHandle {
        set_open: modal.set_open.clone(),
    };
    let dismiss = modal.set_open.clone();
    let escape = modal.set_open.clone();
    let open = modal.open;

    let layer = div()
        .id(part_id(id, "layer"))
        .relative()
        .w(viewport.width)
        .h(viewport.height)
        .type_style(t.body_medium)
        .text_color(t.color_content.hsla())
        .on_key_down(move |event: &KeyDownEvent, window, cx| {
            let stroke = &event.keystroke;
            if stroke.key == "tab"
                && !stroke.modifiers.control
                && !stroke.modifiers.alt
                && !stroke.modifiers.platform
            {
                crate::foundation::focus::keyboard_down(window, cx);
                crate::foundation::focus::tab(stroke.modifiers.shift, window, cx);
                window.prevent_default();
                cx.stop_propagation();
            } else if dismissible && stroke.key == "escape" {
                if open {
                    escape(false, window, cx);
                }
                cx.stop_propagation();
            }
        })
        .child(
            div()
                .id(part_id(id, "scrim"))
                .absolute()
                .inset_0()
                .bg(crate::foundation::fade(scrim, modal.amount))
                .occlude()
                .when(dismissible && open, |this| {
                    this.on_click(move |_, window, cx| dismiss(false, window, cx))
                }),
        )
        .child(provide(handle, sheet));

    crate::foundation::portal::portal(
        anchored()
            .position_mode(AnchoredPositionMode::Window)
            .position(point(px(0.), px(0.)))
            .child(provide(modal.scope.clone(), layer)),
        1,
    )
    .into_any_element()
}

/// A modal sheet: a scrim, the sheet centred on it, focus moved in.
#[derive(IntoElement)]
pub struct Dialog {
    id: ElementId,
    open: Option<bool>,
    default_open: bool,
    on_open_change: Option<OnOpenChange>,
    width: Option<Length>,
    tone: DialogTone,
    dismissible: bool,
    contained: bool,
    trigger: Option<AnyElement>,
    children: Vec<AnyElement>,
    wrap: Option<Box<dyn FnOnce(AnyElement) -> AnyElement>>,
}

impl Dialog {
    pub fn new(id: impl Into<ElementId>) -> Self {
        Dialog {
            id: id.into(),
            open: None,
            default_open: false,
            on_open_change: None,
            width: None,
            tone: DialogTone::Default,
            dismissible: true,
            contained: false,
            trigger: None,
            children: Vec::new(),
            wrap: None,
        }
    }

    /// Controlled: whether the sheet is up. Pair with `on_open_change`.
    pub fn open(mut self, open: bool) -> Self {
        self.open = Some(open);
        self
    }

    pub fn default_open(mut self, open: bool) -> Self {
        self.default_open = open;
        self
    }

    /// Wrap the painted sheet, for decoration or native bounds collection.
    pub fn wrap_with(mut self, wrap: impl FnOnce(AnyElement) -> AnyElement + 'static) -> Self {
        self.wrap = Some(Box::new(wrap));
        self
    }

    pub fn on_open_change(
        mut self,
        handler: impl Fn(bool, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_open_change = Some(Rc::new(handler));
        self
    }

    /// Overrides `dialog.width`.
    pub fn width(mut self, width: Length) -> Self {
        self.width = Some(width);
        self
    }

    pub fn tone(mut self, tone: DialogTone) -> Self {
        self.tone = tone;
        self
    }

    /// `false` makes it an alert: neither Escape nor the scrim closes it.
    pub fn dismissible(mut self, dismissible: bool) -> Self {
        self.dismissible = dismissible;
        self
    }

    /// Confines the scrim and viewport to the nearest positioned container
    /// instead of covering the whole window.
    pub fn contained(mut self, contained: bool) -> Self {
        self.contained = contained;
        self
    }

    /// Drawn in place and wired to open the sheet — a `Button`, usually.
    pub fn trigger(mut self, trigger: impl IntoElement) -> Self {
        self.trigger = Some(trigger.into_any_element());
        self
    }
}

impl ParentElement for Dialog {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for Dialog {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let modal = modal(
            &self.id,
            self.open,
            self.default_open,
            self.on_open_change.clone(),
            true,
            window,
            cx,
        );
        let trigger_el = self.trigger.map(|el| {
            trigger(
                part_id(&self.id, "trigger"),
                el,
                modal.set_open.clone(),
                window,
                cx,
            )
        });

        let sheet = modal.mounted.then(|| {
            let t = cx.theme();
            let border = match self.tone {
                DialogTone::Default => t.color_border_strong.hsla(),
                DialogTone::Danger => t
                    .color_danger
                    .shade(600)
                    .alpha(t.dialog_danger_border_alpha),
            };
            let width = self
                .width
                .map(Length::definite)
                .unwrap_or(px(t.dialog_width).into());
            let sheet = div()
                .id(part_id(&self.id, "sheet"))
                .debug_selector(|| "dz-dialog".into())
                .track_focus(&modal.focus)
                .opacity(modal.amount)
                .flex()
                .flex_col()
                .overflow_hidden()
                .w(width)
                .max_w_full()
                .max_h_full()
                .bg(t.color_surface_overlay.hsla())
                .border(px(t.stroke_hairline))
                .border_color(border)
                .rounded(px(t.frame_window_radius))
                .shadow(shadows(t.shadow_lg))
                .occlude()
                .children(self.children);
            let sheet = match self.wrap {
                Some(wrap) => wrap(sheet.into_any_element()),
                None => sheet.into_any_element(),
            };
            let sheet = crate::foundation::transform::scaled(
                sheet,
                t.dialog_transition_scale + (1. - t.dialog_transition_scale) * modal.amount,
            );
            let centred = div()
                .absolute()
                .inset_0()
                .flex()
                .items_center()
                .justify_center()
                .p(px(t.spacing_6))
                .child(sheet);
            if self.contained {
                let scrim = t.dialog_scrim.resolve(Tint::Neutral.ramp(t));
                let handle = DialogHandle {
                    set_open: modal.set_open.clone(),
                };
                let dismiss = modal.set_open.clone();
                let escape = modal.set_open.clone();
                let open = modal.open;
                let dismissible = self.dismissible;
                provide(
                    modal.scope.clone(),
                    div()
                        .id(part_id(&self.id, "layer"))
                        .absolute()
                        .inset_0()
                        .type_style(t.body_medium)
                        .text_color(t.color_content.hsla())
                        .on_key_down(move |event: &KeyDownEvent, window, cx| {
                            let stroke = &event.keystroke;
                            if stroke.key == "tab"
                                && !stroke.modifiers.control
                                && !stroke.modifiers.alt
                                && !stroke.modifiers.platform
                            {
                                crate::foundation::focus::keyboard_down(window, cx);
                                crate::foundation::focus::tab(stroke.modifiers.shift, window, cx);
                                window.prevent_default();
                                cx.stop_propagation();
                            } else if dismissible && stroke.key == "escape" {
                                if open {
                                    escape(false, window, cx);
                                }
                                cx.stop_propagation();
                            }
                        })
                        .child(
                            div()
                                .id(part_id(&self.id, "scrim"))
                                .absolute()
                                .inset_0()
                                .bg(crate::foundation::fade(scrim, modal.amount))
                                .occlude()
                                .when(dismissible && open, |this| {
                                    this.on_click(move |_, window, cx| dismiss(false, window, cx))
                                }),
                        )
                        .child(provide(handle, centred)),
                )
                .into_any_element()
            } else {
                modal_layer(&self.id, &modal, self.dismissible, centred, window, cx)
            }
        });

        div().children(trigger_el).children(sheet)
    }
}

/// The sheet's head row: a title, an optional subtitle, and optional leading
/// and trailing slots.
#[derive(IntoElement)]
pub struct DialogHeader {
    title: AnyElement,
    subtitle: Option<AnyElement>,
    leading: Option<AnyElement>,
    trailing: Option<AnyElement>,
    mono_subtitle: bool,
    children: Vec<AnyElement>,
}

impl DialogHeader {
    pub fn new(title: impl IntoElement) -> Self {
        DialogHeader {
            title: crate::foundation::text_child(title),
            subtitle: None,
            leading: None,
            trailing: None,
            mono_subtitle: false,
            children: Vec::new(),
        }
    }

    pub fn subtitle(mut self, subtitle: impl IntoElement) -> Self {
        self.subtitle = Some(crate::foundation::text_child(subtitle));
        self
    }

    /// Leading visual — a thumbnail, icon, or avatar aligned beside the title and subtitle.
    pub fn leading(mut self, leading: impl IntoElement) -> Self {
        self.leading = Some(leading.into_any_element());
        self
    }

    /// Trailing control — a close button or action aligned to the trailing edge.
    pub fn trailing(mut self, trailing: impl IntoElement) -> Self {
        self.trailing = Some(trailing.into_any_element());
        self
    }

    /// Set the subtitle in the monospace code face — for an address, ID, or path.
    pub fn mono_subtitle(mut self, mono: bool) -> Self {
        self.mono_subtitle = mono;
        self
    }
}

impl ParentElement for DialogHeader {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

/// The header drawing a dialog and a drawer share.
pub(crate) fn sheet_header(
    title: Option<AnyElement>,
    subtitle: Option<AnyElement>,
    children: Vec<AnyElement>,
    cx: &App,
) -> Div {
    let t = cx.theme();
    div()
        .flex()
        .flex_col()
        .justify_center()
        .flex_none()
        .gap(px(t.spacing_1))
        .min_h(px(t.spacing_11))
        .py(px(t.spacing_3))
        .px(px(t.spacing_5))
        .border_b(px(t.stroke_hairline))
        .border_color(t.color_border.hsla())
        .when_some(title, |this, title| {
            this.child(
                div()
                    .font_family(crate::tokens::Face::Display.family())
                    .font_weight(t.label_medium.with_weight(700).font_weight())
                    .text_size(px(t.title_small.size))
                    .line_height(px(t.title_small.size))
                    .child(crate::foundation::text_child(title)),
            )
        })
        .when_some(subtitle, |this, subtitle| {
            this.child(
                div()
                    .text_color(t.color_content_subtle.hsla())
                    .type_style(t.caption_small)
                    .child(crate::foundation::text_child(subtitle)),
            )
        })
        .children(children)
}

/// The body drawing a dialog and a drawer share: the only part that may
/// shrink, and the one that scrolls.
pub(crate) fn sheet_body(id: ElementId, children: Vec<AnyElement>, cx: &App) -> Stateful<Div> {
    let t = cx.theme();
    div()
        .id(id)
        .flex()
        .flex_col()
        .gap(px(t.spacing_4))
        .min_h_0()
        .overflow_y_scroll()
        .py(px(t.spacing_4 + t.spacing_0_5))
        .px(px(t.spacing_5))
        .children(children)
}

pub(crate) fn sheet_footer(children: Vec<AnyElement>, cx: &App) -> Div {
    let t = cx.theme();
    div()
        .flex()
        .items_center()
        .flex_none()
        .gap(px(t.spacing_2))
        .py(px(t.spacing_3))
        .px(px(t.spacing_5))
        .bg(t.color_surface_chrome.hsla())
        .border_t(px(t.stroke_hairline))
        .border_color(t.color_border.hsla())
        .children(children)
}

impl RenderOnce for DialogHeader {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        if self.leading.is_none() && self.trailing.is_none() && !self.mono_subtitle {
            return sheet_header(Some(self.title), self.subtitle, self.children, cx);
        }
        let t = cx.theme();
        let subtitle_style = if self.mono_subtitle {
            t.caption_small.in_face(Face::Mono)
        } else {
            t.caption_small
        };
        let has_slots = self.leading.is_some() || self.trailing.is_some();
        let text_col = div()
            .flex()
            .flex_1()
            .flex_col()
            .justify_center()
            .gap(px(t.spacing_1))
            .min_w_0()
            .child(
                div()
                    .when(has_slots, |this| {
                        this.min_w_0()
                            .overflow_hidden()
                            .whitespace_nowrap()
                            .text_ellipsis()
                    })
                    .font_family(crate::tokens::Face::Display.family())
                    .font_weight(t.label_medium.with_weight(700).font_weight())
                    .text_size(px(t.title_small.size))
                    .line_height(px(t.title_small.size))
                    .child(crate::foundation::text_child(self.title)),
            )
            .when_some(self.subtitle, |this, subtitle| {
                this.child(
                    div()
                        .when(has_slots, |this| {
                            this.min_w_0()
                                .overflow_hidden()
                                .whitespace_nowrap()
                                .text_ellipsis()
                        })
                        .text_color(t.color_content_subtle.hsla())
                        .type_style(subtitle_style)
                        .child(crate::foundation::text_child(subtitle)),
                )
            });

        div()
            .flex()
            .flex_col()
            .justify_center()
            .flex_none()
            .gap(px(t.spacing_1))
            .min_h(px(t.spacing_11))
            .py(px(t.spacing_3))
            .px(px(t.spacing_5))
            .border_b(px(t.stroke_hairline))
            .border_color(t.color_border.hsla())
            .child(
                div()
                    .flex()
                    .items_center()
                    .gap(px(t.spacing_3_5))
                    .when_some(self.leading, |this, leading| {
                        this.child(div().flex().flex_none().items_center().child(leading))
                    })
                    .child(text_col)
                    .when_some(self.trailing, |this, trailing| {
                        this.child(div().flex().flex_none().items_center().child(trailing))
                    }),
            )
            .children(self.children)
    }
}

#[derive(IntoElement, Default)]
pub struct DialogBody {
    children: Vec<AnyElement>,
}

impl DialogBody {
    pub fn new() -> Self {
        DialogBody::default()
    }
}

impl ParentElement for DialogBody {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for DialogBody {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        sheet_body("dz-dialog-body".into(), self.children, cx)
    }
}

#[derive(IntoElement, Default)]
pub struct DialogFooter {
    children: Vec<AnyElement>,
}

impl DialogFooter {
    pub fn new() -> Self {
        DialogFooter::default()
    }
}

impl ParentElement for DialogFooter {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for DialogFooter {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        // The actions sit at the trailing edge, the confirming one last. A
        // drawer's footer is one node of its own and keeps the shared start.
        sheet_footer(self.children, cx).justify_end()
    }
}

/// Wraps a control so pressing it closes the sheet it sits in. It reads the
/// sheet from where it is drawn, so it works in a dialog and a drawer alike.
#[derive(IntoElement)]
pub struct DialogClose {
    id: ElementId,
    child: AnyElement,
}

impl DialogClose {
    pub fn new(id: impl Into<ElementId>, child: impl IntoElement) -> Self {
        DialogClose {
            id: id.into(),
            child: child.into_any_element(),
        }
    }
}

impl RenderOnce for DialogClose {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let handle = DialogHandle::current(cx);
        let focus = crate::components::checkbox::kit::focus_handle(&self.id, window, cx);
        let press = ButtonPress::new(&self.id, &focus, false, window, cx);
        let on_click: Option<crate::foundation::press::OnClick> = handle.map(|handle| {
            Box::new(
                move |_: &gpui::ClickEvent, window: &mut Window, cx: &mut App| {
                    handle.close(window, cx)
                },
            ) as _
        });
        press.bind(
            div()
                .id(self.id)
                .track_focus(&focus)
                .flex()
                .flex_none()
                .child(self.child),
            on_click,
        )
    }
}
