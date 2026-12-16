//! The settings column: `Preferences`, its groups and sections, and the rows
//! a label on one edge and a control on the other are drawn in.
//!
//! The spacing is the design: the six `preferences.*-gap` steps, read between
//! runs of text, decide every distance here.

use std::rc::Rc;

use gpui::{
    AnyElement, App, ClickEvent, Component, ElementId, InteractiveElement, IntoElement,
    MouseButton, ParentElement, RenderOnce, SharedString, StatefulInteractiveElement, Styled,
    Window, div, prelude::FluentBuilder, px,
};

use crate::components::collapsible::{kept_focus, part_id};
use crate::components::divider::{Divider, DividerOrientation, DividerTone};
use crate::components::icon::Icon;
use crate::foundation::{StyledExt, Tint, focus_visible, pointer_down, provide, ring, scoped};
use crate::glyphs;
use crate::theme::ActiveTheme;

mod swatches;
pub use swatches::{PreferenceThemeOption, PreferenceThemeSwatches};

fn is_preference_divider(element: &mut AnyElement) -> bool {
    if element.downcast_mut::<AnyElement>().is_some() {
        return is_preference_divider(element.downcast_mut::<AnyElement>().unwrap());
    }
    if element.transparent_child_mut().is_some() {
        return is_preference_divider(element.transparent_child_mut().unwrap());
    }
    element
        .downcast_mut::<Component<PreferenceDivider>>()
        .is_some()
        || element.downcast_mut::<Component<Divider>>().is_some()
}

/// Lay out a column of preference blocks, halving the spacing on both sides of
/// any horizontal divider so a rule sits in the middle of the existing gap.
fn spaced_preference_column(mut children: Vec<AnyElement>, gap: f32) -> gpui::Div {
    let divider_flags: Vec<bool> = children.iter_mut().map(is_preference_divider).collect();
    if !divider_flags.iter().any(|&flag| flag) {
        return div().flex().flex_col().gap(px(gap)).children(children);
    }
    let mut column = div().flex().flex_col();
    for (index, child) in children.into_iter().enumerate() {
        if index == 0 {
            column = column.child(child);
        } else {
            let space = if divider_flags[index] || divider_flags[index - 1] {
                gap / 2.0
            } else {
                gap
            };
            column = column.child(div().mt(px(space)).child(child));
        }
    }
    column
}

/// The column the groups run down, at the design's width and never wider
/// than its pane.
#[derive(IntoElement, Default)]
pub struct Preferences {
    children: Vec<AnyElement>,
}

impl Preferences {
    pub fn new() -> Self {
        Preferences::default()
    }
}

impl ParentElement for Preferences {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for Preferences {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        spaced_preference_column(self.children, t.preferences_group_gap)
            .w(px(t.preferences_width))
            .max_w_full()
    }
}

/// A heading's control, in a zero-height slot it overhangs on both sides, so
/// a heading with a button stands no taller than one without.
fn heading_action(action: AnyElement) -> impl IntoElement {
    div().flex().items_center().h(px(0.)).child(action)
}

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum PreferenceSectionVariant {
    #[default]
    Plain,
    /// Joins rows on one surface with inset separators.
    Grouped,
}

impl PreferenceSectionVariant {
    pub fn parse(name: &str) -> Option<Self> {
        Some(match name {
            "plain" => Self::Plain,
            "grouped" => Self::Grouped,
            _ => return None,
        })
    }
}

/// A labelled run of preference rows.
#[derive(IntoElement, Default)]
pub struct PreferenceSection {
    label: Option<AnyElement>,
    action: Option<AnyElement>,
    footer: Option<AnyElement>,
    variant: PreferenceSectionVariant,
    children: Vec<AnyElement>,
}

impl PreferenceSection {
    pub fn new() -> Self {
        PreferenceSection::default()
    }

    /// The heading over the rows. Omit for an unlabelled run.
    pub fn label(mut self, label: impl IntoElement) -> Self {
        self.label = Some(crate::foundation::text_child(label));
        self
    }

    /// A control on the heading line, pushed to the trailing edge.
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.action = Some(action.into_any_element());
        self
    }

    /// A muted note under the rows.
    pub fn footer(mut self, footer: impl IntoElement) -> Self {
        self.footer = Some(crate::foundation::text_child(footer));
        self
    }

    /// [`PreferenceSectionVariant::Grouped`] joins the rows on one surface.
    pub fn variant(mut self, variant: PreferenceSectionVariant) -> Self {
        self.variant = variant;
        self
    }
}

impl ParentElement for PreferenceSection {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for PreferenceSection {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let grouped = self.variant == PreferenceSectionVariant::Grouped;
        let inset = t.preferences_grouped_inset + t.preferences_grouped_edge_width;
        let heading = (self.label.is_some() || self.action.is_some()).then(|| {
            div()
                .flex()
                .items_center()
                .justify_between()
                .gap(px(t.spacing_4))
                .mb(px(t.preferences_heading_gap))
                .when(grouped, |this| this.px(px(inset)))
                .child(
                    div()
                        .type_style(if grouped {
                            t.title_small
                        } else {
                            t.label_tiny
                        })
                        .text_color(if grouped {
                            t.color_content.hsla()
                        } else {
                            t.color_content_subtle.hsla()
                        })
                        .children(self.label),
                )
                .children(self.action.map(heading_action))
        });
        let mut rows = div().flex().flex_col();
        if grouped {
            rows = rows
                .overflow_hidden()
                .border(px(t.preferences_grouped_edge_width))
                .border_color(t.color_border.hsla())
                .rounded(px(t.radius_large))
                .bg(t.color_surface_grouped.hsla());
            for (index, child) in self.children.into_iter().enumerate() {
                if index > 0 {
                    rows = rows.child(
                        div()
                            .mx(px(t.preferences_grouped_inset))
                            .h(px(t.stroke_hairline))
                            .bg(t.color_border.hsla()),
                    );
                }
                rows = rows.child(child);
            }
        } else {
            rows = rows.gap(px(t.preferences_row_gap)).children(self.children);
        }
        div()
            .flex()
            .flex_col()
            .children(heading)
            .child(provide(self.variant, rows))
            .when_some(self.footer, |this, footer| {
                this.child(
                    div()
                        .when(grouped, |this| {
                            this.px(px(inset))
                                .mt(px(t.preferences_grouped_padding))
                                .text_color(t.color_content_muted.hsla())
                                .type_style(t.body_small)
                        })
                        .when(!grouped, |this| {
                            this.mt(px(t.preferences_footer_gap))
                                .text_color(t.color_content_subtle.hsla())
                                .type_style(t.caption_small)
                                .line_height(px(
                                    t.caption_small.size * t.preferences_description_leading
                                ))
                        })
                        .child(footer),
                )
            })
    }
}

/// A hairline rule separating preference sections or groups.
#[derive(IntoElement, Default)]
pub struct PreferenceDivider {
    orientation: DividerOrientation,
    tone: DividerTone,
}

impl PreferenceDivider {
    pub fn new() -> Self {
        Self::default()
    }

    pub fn orientation(mut self, orientation: DividerOrientation) -> Self {
        self.orientation = orientation;
        self
    }

    pub fn tone(mut self, tone: DividerTone) -> Self {
        self.tone = tone;
        self
    }
}

impl RenderOnce for PreferenceDivider {
    fn render(self, _: &mut Window, _: &mut App) -> impl IntoElement {
        Divider::new().orientation(self.orientation).tone(self.tone)
    }
}

/// The way back out of a pushed preference sub-page.
#[derive(IntoElement)]
pub struct PreferenceBackButton {
    id: ElementId,
    label: AnyElement,
    on_click: Option<OnOpen>,
}

impl PreferenceBackButton {
    pub fn new(id: impl Into<ElementId>, label: impl IntoElement) -> Self {
        Self {
            id: id.into(),
            label: crate::foundation::text_child(label),
            on_click: None,
        }
    }

    pub fn on_click(
        mut self,
        handler: impl Fn(&ClickEvent, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_click = Some(Rc::new(handler));
        self
    }
}

impl RenderOnce for PreferenceBackButton {
    fn render(self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let focus = kept_focus(part_id(&self.id, "focus"), window, cx);
        let visible = focus_visible(&focus, window, cx);
        let hover_ink = t.color_content.hsla();
        let mut button = div()
            .id(self.id)
            .flex()
            .flex_none()
            .items_center()
            .gap(px(t.spacing_1))
            .rounded(px(t.radius_small))
            .text_color(t.color_content_nav.hsla())
            .type_style(t.label_medium)
            .cursor_pointer()
            .hover(move |style| style.text_color(hover_ink))
            .track_focus(&focus.clone().tab_stop(true))
            .on_mouse_down(MouseButton::Left, |_, window, cx| pointer_down(window, cx))
            .when(visible, |this| this.shadow(vec![ring(t)]))
            .child(Icon::new(glyphs::CHEVRON_LEFT_16_REGULAR).size(t.icon_small))
            .child(self.label);
        button.style().align_self = Some(gpui::AlignItems::FlexStart);
        if let Some(on_click) = self.on_click {
            button = button.on_click(move |event, window, cx| on_click(event, window, cx));
        }
        button
    }
}

/// A titled run of sections, for a page whose sections come in bunches.
#[derive(IntoElement)]
pub struct PreferenceGroup {
    title: AnyElement,
    description: Option<AnyElement>,
    action: Option<AnyElement>,
    children: Vec<AnyElement>,
}

impl PreferenceGroup {
    pub fn new(title: impl IntoElement) -> Self {
        PreferenceGroup {
            title: crate::foundation::text_child(title),
            description: None,
            action: None,
            children: Vec::new(),
        }
    }

    /// The line under the title, for what the group is for.
    pub fn description(mut self, description: impl IntoElement) -> Self {
        self.description = Some(crate::foundation::text_child(description));
        self
    }

    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.action = Some(action.into_any_element());
        self
    }
}

impl ParentElement for PreferenceGroup {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for PreferenceGroup {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        div()
            .flex()
            .flex_col()
            .child(
                div()
                    .flex()
                    .items_center()
                    .justify_between()
                    .gap(px(t.spacing_4))
                    .mb(px(t.preferences_title_gap))
                    .child(
                        div()
                            .flex()
                            .flex_col()
                            .gap(px(t.spacing_0_5))
                            .child(
                                div()
                                    .text_color(t.color_content.hsla())
                                    .type_style(t.title_medium)
                                    .child(crate::foundation::text_child(self.title)),
                            )
                            .when_some(self.description, |this, description| {
                                this.child(
                                    div()
                                        .text_color(t.color_content_subtle.hsla())
                                        .type_style(t.caption_small)
                                        .line_height(px(t.caption_small.size
                                            * t.preferences_description_leading))
                                        .child(crate::foundation::text_child(description)),
                                )
                            }),
                    )
                    .children(self.action.map(heading_action)),
            )
            .child(spaced_preference_column(
                self.children,
                t.preferences_section_gap,
            ))
    }
}

type OnOpen = Rc<dyn Fn(&ClickEvent, &mut Window, &mut App)>;

/// Vertical alignment of a [`PreferenceRow`]'s columns.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum PreferenceRowAlign {
    #[default]
    Center,
    Top,
}

impl PreferenceRowAlign {
    pub fn parse(name: &str) -> Option<Self> {
        Some(match name {
            "center" => Self::Center,
            "top" => Self::Top,
            _ => return None,
        })
    }
}

/// One preference row: title and optional subtitle left, control right. With
/// `on_open` or `href` the row opens something — it becomes pressable, grows
/// the hover wash that says so, and trails a chevron.
#[derive(IntoElement)]
pub struct PreferenceRow {
    id: ElementId,
    title: AnyElement,
    subtitle: Option<AnyElement>,
    icon: Option<AnyElement>,
    align: PreferenceRowAlign,
    href: Option<SharedString>,
    on_open: Option<OnOpen>,
    tint: Tint,
    children: Vec<AnyElement>,
}

impl PreferenceRow {
    pub fn new(id: impl Into<ElementId>, title: impl IntoElement) -> Self {
        PreferenceRow {
            id: id.into(),
            title: crate::foundation::text_child(title),
            subtitle: None,
            icon: None,
            align: PreferenceRowAlign::Center,
            href: None,
            on_open: None,
            tint: Tint::Neutral,
            children: Vec::new(),
        }
    }

    /// The second line, for what the title cannot say in three words.
    pub fn subtitle(mut self, subtitle: impl IntoElement) -> Self {
        self.subtitle = Some(crate::foundation::text_child(subtitle));
        self
    }

    /// A glyph or avatar before the title.
    pub fn icon(mut self, icon: impl IntoElement) -> Self {
        self.icon = Some(icon.into_any_element());
        self
    }

    /// Vertical alignment of the leading, text, and trailing columns.
    pub fn align(mut self, align: PreferenceRowAlign) -> Self {
        self.align = align;
        self
    }

    /// Renders the row as an interactive link with a trailing disclosure chevron.
    pub fn href(mut self, href: impl Into<SharedString>) -> Self {
        self.href = Some(href.into());
        self
    }

    pub fn on_open(
        mut self,
        handler: impl Fn(&ClickEvent, &mut Window, &mut App) + 'static,
    ) -> Self {
        self.on_open = Some(Rc::new(handler));
        self
    }

    /// Which ramp an interactive row's hover wash comes off.
    pub fn tint(mut self, tint: Tint) -> Self {
        self.tint = tint;
        self
    }
}

impl ParentElement for PreferenceRow {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for PreferenceRow {
    fn render(mut self, window: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let grouped =
            scoped::<PreferenceSectionVariant>(cx) == Some(PreferenceSectionVariant::Grouped);
        let (padding, control_padding, minimum) = if grouped {
            (
                t.preferences_grouped_padding,
                t.preferences_grouped_control_padding,
                t.preferences_grouped_min_height,
            )
        } else {
            (
                t.preferences_row_padding,
                t.preferences_row_control_padding,
                t.preferences_row_min_height,
            )
        };
        let top_aligned = self.align == PreferenceRowAlign::Top;
        let interactive = self.on_open.is_some() || self.href.is_some();
        let wraps = self.children.iter_mut().any(swatches::is_swatches);
        let trailing = (!self.children.is_empty() || interactive).then(|| {
            div()
                .flex()
                .when(!wraps, |trailing| trailing.flex_none())
                .when(wraps, |trailing| trailing.flex_1().min_w_0())
                .items_center()
                .py(px(control_padding))
                .when(top_aligned, |this| this.pt(px(padding)))
                .gap(px(t.spacing_2_5))
                .ml_auto()
                .children(self.children)
                .when(interactive, |this| this.child("›"))
        });

        let row = div()
            .id(self.id.clone())
            .flex()
            .map(|this| {
                if top_aligned {
                    this.items_start()
                } else {
                    this.items_center()
                }
            })
            .gap(px(t.spacing_2_5))
            .min_h(px(minimum))
            .when(grouped, |this| this.px(px(t.preferences_grouped_inset)))
            .when_some(self.icon, |this, icon| {
                this.child(crate::components::icon::icon_slot(
                    t.icon_medium,
                    div()
                        .flex()
                        .flex_none()
                        .items_center()
                        .when(top_aligned, |this| this.pt(px(padding)))
                        .child(icon),
                ))
            })
            .child(
                div()
                    .flex()
                    .flex_col()
                    .gap(px(if grouped { t.spacing_0_5 } else { t.spacing_1 }))
                    .min_w_0()
                    .when(wraps, |text| text.flex_none())
                    .py(px(padding))
                    .child(
                        div()
                            .overflow_hidden()
                            .whitespace_nowrap()
                            .text_ellipsis()
                            .text_color(t.color_content.hsla())
                            .type_style(if grouped {
                                t.body_medium
                            } else {
                                t.label_medium.with_weight(500)
                            })
                            .child(crate::foundation::text_child(self.title)),
                    )
                    .when_some(self.subtitle, |this, subtitle| {
                        this.child(
                            div()
                                .when(grouped, |this| {
                                    this.text_color(t.color_content_muted.hsla())
                                        .type_style(t.body_small)
                                })
                                .when(!grouped, |this| {
                                    this.overflow_hidden()
                                        .whitespace_nowrap()
                                        .text_ellipsis()
                                        .text_color(t.color_content_subtle.hsla())
                                        .type_style(t.caption_small)
                                })
                                .child(crate::foundation::text_child(subtitle)),
                        )
                    }),
            )
            .children(trailing);

        if !interactive {
            return row.w_full();
        }
        let focus = kept_focus(part_id(&self.id, "focus"), window, cx);
        let wash = t
            .control_color_plain_surface_hovered
            .resolve(self.tint.ramp(t));
        let on_open = self.on_open;
        let href = self.href;
        let row = if grouped {
            row.w_full()
        } else {
            // Pulled out and pushed back in, so the wash is wider than
            // the text while the text keeps the inert rows' left edge.
            row.mx(px(-t.spacing_2))
                .px(px(t.spacing_2))
                .rounded(px(t.control_container_radius))
        };
        row.cursor_pointer()
            .hover(move |style| style.bg(wash))
            .track_focus(&focus.clone().tab_stop(true))
            .on_mouse_down(MouseButton::Left, |_, window, cx| pointer_down(window, cx))
            .when(focus_visible(&focus, window, cx), |this| {
                this.shadow(vec![ring(t)])
            })
            .on_click(move |event, window, cx| {
                if let Some(on_open) = &on_open {
                    on_open(event, window, cx);
                } else if let Some(href) = &href
                    && href.contains("://")
                {
                    cx.open_url(href);
                }
            })
    }
}
