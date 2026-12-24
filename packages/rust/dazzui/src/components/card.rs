//! The filled or bordered box the panels in a layout are built from.

use crate::tokens::prelude::*;
use gpui::{
    AnyElement, App, InteractiveElement, IntoElement, ParentElement, RenderOnce, Styled, Window,
    div, prelude::FluentBuilder, px,
};

use crate::foundation::{Size, StyledExt, Tint, provide, scoped};
use crate::theme::ActiveTheme;

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum CardPadding {
    #[default]
    Default,
    /// Flush content such as tables or edge-to-edge media.
    None,
}

impl CardPadding {
    pub fn parse(name: &str) -> Option<CardPadding> {
        Some(match name {
            "default" => CardPadding::Default,
            "none" => CardPadding::None,
            _ => return None,
        })
    }
}

#[derive(Clone, Copy)]
struct CardFlush(bool);

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum CardVariant {
    #[default]
    Raised,
    /// The workaday card: one step off the paper, with the hairline.
    Sunken,
    Outlined,
    /// The tint's surface wash, edged with its matching wash.
    Tinted,
}

impl CardVariant {
    pub fn parse(name: &str) -> Option<CardVariant> {
        Some(match name {
            "raised" => CardVariant::Raised,
            "sunken" => CardVariant::Sunken,
            "outlined" => CardVariant::Outlined,
            "tinted" => CardVariant::Tinted,
            _ => return None,
        })
    }
}

/// A column with a corner, a fill and a hairline. The corner is the
/// container step at every size: a card grows with what it holds.
#[derive(IntoElement)]
pub struct Card {
    size: Size,
    variant: CardVariant,
    tint: Tint,
    padding: CardPadding,
    interactive: bool,
    children: Vec<AnyElement>,
}

impl Card {
    pub fn new() -> Self {
        Card {
            size: Size::Medium,
            variant: CardVariant::Raised,
            tint: Tint::Primary,
            padding: CardPadding::Default,
            interactive: false,
            children: Vec::new(),
        }
    }

    pub fn size(mut self, size: Size) -> Self {
        self.size = size;
        self
    }

    pub fn variant(mut self, variant: CardVariant) -> Self {
        self.variant = variant;
        self
    }

    /// Which ramp `tinted` resolves against; ignored by the other variants.
    pub fn tint(mut self, tint: Tint) -> Self {
        self.tint = tint;
        self
    }

    /// Set to [`CardPadding::None`] for flush content such as tables or edge-to-edge media.
    pub fn padding(mut self, padding: CardPadding) -> Self {
        self.padding = padding;
        self
    }

    /// Highlights the border under the pointer for selectable or clickable cards.
    pub fn interactive(mut self, interactive: bool) -> Self {
        self.interactive = interactive;
        self
    }
}

impl Default for Card {
    fn default() -> Self {
        Card::new()
    }
}

impl ParentElement for Card {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for Card {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let flush = self.padding == CardPadding::None;
        let (padding_block, padding_inline, gap) = if flush {
            (0., 0., 0.)
        } else {
            match self.size {
                Size::Small => (t.spacing_3, t.spacing_3, t.spacing_2),
                // A hair more inline than block, which keeps a one-line row
                // inside optically centred.
                Size::Medium => (t.spacing_3, t.spacing_3_5, t.spacing_3),
                Size::Large => (t.spacing_4, t.spacing_4, t.spacing_4),
            }
        };
        let border = t.color_border.hsla();
        let hover_border = t.color_border_strong.hsla();
        let (surface, edge) = match self.variant {
            CardVariant::Raised => (t.color_surface.hsla(), border),
            CardVariant::Sunken => (t.color_surface_muted.hsla(), border),
            CardVariant::Outlined => (gpui::transparent_black(), border),
            CardVariant::Tinted => {
                let tint = self.tint.ramp(t).shade(600);
                (tint.alpha(t.wash_surface), tint.alpha(t.wash_edge))
            }
        };
        provide(
            CardFlush(flush),
            div()
                .flex()
                .flex_col()
                .border(px(t.stroke_hairline))
                .border_color(edge)
                .bg(surface)
                .py(px(padding_block))
                .px(px(padding_inline))
                .gap(px(gap))
                .rounded(px(t.radius_large))
                .when(self.interactive, |this| {
                    this.hover(move |style| style.border_color(hover_border))
                })
                .children(self.children),
        )
    }
}

/// Optional heading band for a [`Card`], with title, description, and trailing actions.
#[derive(IntoElement, Default)]
pub struct CardHeader {
    title: Option<AnyElement>,
    description: Option<AnyElement>,
    actions: Option<AnyElement>,
    children: Vec<AnyElement>,
}

impl CardHeader {
    pub fn new() -> Self {
        CardHeader::default()
    }

    pub fn title(mut self, title: impl IntoElement) -> Self {
        self.title = Some(crate::foundation::text_child(title));
        self
    }

    pub fn description(mut self, description: impl IntoElement) -> Self {
        self.description = Some(crate::foundation::text_child(description));
        self
    }

    /// Trailing actions aligned to the header's opposite edge.
    pub fn actions(mut self, actions: impl IntoElement) -> Self {
        self.actions = Some(actions.into_any_element());
        self
    }
}

impl ParentElement for CardHeader {
    fn extend(&mut self, elements: impl IntoIterator<Item = AnyElement>) {
        self.children
            .extend(elements.into_iter().map(crate::foundation::precise_text));
    }
}

impl RenderOnce for CardHeader {
    fn render(self, _: &mut Window, cx: &mut App) -> impl IntoElement {
        let t = cx.theme();
        let flush = scoped::<CardFlush>(cx).is_some_and(|flush| flush.0);
        let has_heading = self.title.is_some() || self.description.is_some();
        div()
            .flex()
            .items_start()
            .justify_between()
            .gap(px(t.spacing_3))
            .when(flush, |this| {
                this.py(px(t.spacing_3))
                    .px(px(t.spacing_3_5))
                    .border_b(px(t.stroke_hairline))
                    .border_color(t.color_border.hsla())
            })
            .when(has_heading, |this| {
                this.child(
                    div()
                        .flex()
                        .flex_1()
                        .flex_col()
                        .gap(px(t.spacing_0_5))
                        .min_w_0()
                        .when_some(self.title, |heading, title| {
                            heading.child(
                                div()
                                    .text_color(t.color_content.hsla())
                                    .type_style(t.title_small)
                                    .child(title),
                            )
                        })
                        .when_some(self.description, |heading, description| {
                            heading.child(
                                div()
                                    .text_color(t.color_content_subtle.hsla())
                                    .type_style(t.caption_small)
                                    .child(description),
                            )
                        }),
                )
            })
            .children(self.children)
            .when_some(self.actions, |this, actions| {
                this.child(
                    div()
                        .flex()
                        .flex_none()
                        .items_center()
                        .gap(px(t.spacing_2))
                        .child(actions),
                )
            })
    }
}
