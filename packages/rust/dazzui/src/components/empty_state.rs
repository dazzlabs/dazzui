//! What a pane shows before it has content.

use crate::tokens::prelude::*;
use gpui::{
    AnyElement, App, IntoElement, ParentElement, RenderOnce, Styled, Window, div,
    prelude::FluentBuilder, px,
};

use crate::components::icon::icon_slot;
use crate::foundation::StyledExt;
use crate::theme::ActiveTheme;

/// One muted line and at most one action, with optional icon and supporting
/// description.
#[derive(IntoElement)]
pub struct EmptyState {
    icon: Option<AnyElement>,
    title: AnyElement,
    description: Option<AnyElement>,
    action: Option<AnyElement>,
}

impl EmptyState {
    pub fn new(title: impl IntoElement) -> Self {
        EmptyState {
            icon: None,
            title: crate::foundation::text_child(title),
            description: None,
            action: None,
        }
    }

    /// Optional leading icon rendered above the title.
    pub fn icon(mut self, icon: impl IntoElement) -> Self {
        self.icon = Some(icon.into_any_element());
        self
    }

    /// Optional supporting copy beneath the title.
    pub fn description(mut self, description: impl IntoElement) -> Self {
        self.description = Some(crate::foundation::text_child(description));
        self
    }

    /// The way out of the empty state — usually one button.
    pub fn action(mut self, action: impl IntoElement) -> Self {
        self.action = Some(action.into_any_element());
        self
    }
}

impl RenderOnce for EmptyState {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let has_description = self.description.is_some();
        div()
            .flex()
            .flex_col()
            .flex_1()
            .items_center()
            .justify_center()
            .gap(px(t.spacing_3))
            .py(px(t.spacing_14))
            .px(px(t.spacing_8))
            .when_some(self.icon, |this, icon| {
                this.child(icon_slot(
                    t.icon_large,
                    div()
                        .flex()
                        .items_center()
                        .justify_center()
                        .text_color(t.color_content_faint.hsla())
                        .child(icon),
                ))
            })
            .child(
                div()
                    .text_center()
                    .type_style(t.body_medium)
                    .text_color(if has_description {
                        t.color_content.hsla()
                    } else {
                        t.color_content_subtle.hsla()
                    })
                    .child(crate::foundation::text_child(self.title)),
            )
            .when_some(self.description, |this, description| {
                this.child(
                    div()
                        .max_w(px(t.dialog_width))
                        .text_center()
                        .type_style(t.body_small)
                        .text_color(t.color_content_subtle.hsla())
                        .child(crate::foundation::text_child(description)),
                )
            })
            .when_some(self.action, |this, action| {
                this.child(
                    div()
                        .flex()
                        .items_center()
                        .gap(px(t.spacing_2))
                        .child(action),
                )
            })
    }
}
