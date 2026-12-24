//! Lengths named the way the web names them.

/// A CSS length as the stories write one: `"20rem"`, `"240px"`, or a
/// fraction of the container, `"100%"`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Length {
    Px(f32),
    Fraction(f32),
}

impl Length {
    pub fn parse(text: &str) -> Option<Length> {
        let text = text.trim();
        if let Some(rem) = text.strip_suffix("rem") {
            return rem.parse::<f32>().ok().map(|n| Length::Px(n * 16.0));
        }
        if let Some(px) = text.strip_suffix("px") {
            return px.parse::<f32>().ok().map(Length::Px);
        }
        if let Some(percent) = text.strip_suffix('%') {
            return percent
                .parse::<f32>()
                .ok()
                .map(|n| Length::Fraction(n / 100.0));
        }
        text.parse::<f32>().ok().map(Length::Px)
    }

    pub fn definite(self) -> gpui::DefiniteLength {
        match self {
            Length::Px(px) => gpui::px(px).into(),
            Length::Fraction(fraction) => gpui::relative(fraction),
        }
    }
}
