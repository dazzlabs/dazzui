//! Toolkit adapters over the shared [`dazzui_tokens`] value types.
//!
//! `dazzui-tokens` owns the generated `ThemeTokens` tables and pure-Rust value
//! types (`Color`, `Ramp`, `Paint`, `Face`, `TypeStyle`, `Shadow`). This module
//! supplies the GPUI conversions.

use gpui::{BoxShadow, FontWeight, Hsla, point, px, rgba};

pub use dazzui_tokens::{
    Color, Face, Paint, Ramp, SHADES, Shadow, ThemeEntry, ThemeTokens, TintIndex, TypeStyle,
};

pub trait ColorExt {
    fn hsla(self) -> Hsla;
    /// The colour with its alpha multiplied by `alpha`.
    fn alpha(self, alpha: f32) -> Hsla;
    /// CSS `color-mix(in srgb, self weight, other)`, including alpha.
    fn mix(self, other: Color, weight: f32) -> Hsla;
}

impl ColorExt for Color {
    #[inline]
    fn hsla(self) -> Hsla {
        rgba(self.0).into()
    }

    #[inline]
    fn alpha(self, alpha: f32) -> Hsla {
        let mut color = self.hsla();
        color.a *= alpha;
        color
    }

    fn mix(self, other: Color, weight: f32) -> Hsla {
        let a = gpui::Rgba::from(self.hsla());
        let b = gpui::Rgba::from(other.hsla());
        let weight = weight.clamp(0., 1.);
        let alpha = a.a * weight + b.a * (1. - weight);
        if alpha == 0. {
            return gpui::transparent_black();
        }
        let channel = |a_channel, b_channel| {
            (a_channel * a.a * weight + b_channel * b.a * (1. - weight)) / alpha
        };
        gpui::Rgba {
            r: channel(a.r, b.r),
            g: channel(a.g, b.g),
            b: channel(a.b, b.b),
            a: alpha,
        }
        .into()
    }
}

pub trait PaintExt {
    /// The finished colour, against the ramp the control is tinted with.
    fn resolve(self, ramp: &Ramp) -> Hsla;
}

impl PaintExt for Paint {
    #[inline]
    fn resolve(self, ramp: &Ramp) -> Hsla {
        self.seed(ramp).alpha(self.opacity())
    }
}

pub trait FaceExt {
    #[cfg(any(target_os = "linux", target_os = "macos", target_os = "windows"))]
    fn families(self) -> &'static [&'static str];
    /// The family GPUI resolves. `.SystemUIFont` is GPUI's name for the
    /// platform's UI face, which is what `-apple-system` asks for on the web.
    fn family(self) -> &'static str;
}

impl FaceExt for Face {
    #[cfg(any(target_os = "linux", target_os = "macos", target_os = "windows"))]
    fn families(self) -> &'static [&'static str] {
        match self {
            Face::Text => crate::generated::FONT_UI,
            Face::Display => crate::generated::FONT_DISPLAY,
            Face::Mono => crate::generated::FONT_CODE,
        }
    }

    fn family(self) -> &'static str {
        #[cfg(target_os = "macos")]
        if self == Face::Mono {
            return mac_code_family();
        }
        #[cfg(any(target_os = "linux", target_os = "windows"))]
        return crate::platform_fonts::family(self == Face::Mono);
        #[cfg(not(any(target_os = "linux", target_os = "windows")))]
        match self {
            Face::Text | Face::Display => ".SystemUIFont",
            Face::Mono => MONO_FAMILY,
        }
    }
}

#[cfg(target_os = "macos")]
const MONO_FAMILY: &str = "Menlo";

#[cfg(target_os = "macos")]
fn mac_code_family() -> &'static str {
    static FAMILY: std::sync::OnceLock<&'static str> = std::sync::OnceLock::new();
    FAMILY.get_or_init(|| {
        crate::generated::FONT_CODE
            .iter()
            .copied()
            .find(|name| {
                core_text::font::new_from_name(name, 12.)
                    .is_ok_and(|font| font.family_name() == *name)
            })
            .unwrap_or(MONO_FAMILY)
    })
}
#[cfg(not(any(target_os = "macos", target_os = "windows", target_os = "linux")))]
const MONO_FAMILY: &str = "monospace";

pub trait TypeStyleExt {
    fn font_weight(self) -> FontWeight;
}

impl TypeStyleExt for TypeStyle {
    #[inline]
    fn font_weight(self) -> FontWeight {
        FontWeight(self.weight as f32)
    }
}

pub trait ShadowExt {
    fn box_shadow(self) -> BoxShadow;
}

impl ShadowExt for Shadow {
    #[inline]
    fn box_shadow(self) -> BoxShadow {
        BoxShadow {
            color: self.color.hsla(),
            offset: point(px(self.x), px(self.y)),
            // CSS stores the blur length; GPUI's shader consumes Gaussian
            // sigma directly. CSS sigma is half that length.
            blur_radius: px(self.blur / 2.),
            spread_radius: px(self.spread),
        }
    }
}

/// A shadow token's layers, as GPUI draws them.
pub fn shadows(layers: &[Shadow]) -> Vec<BoxShadow> {
    layers.iter().map(|layer| layer.box_shadow()).collect()
}

pub mod prelude {
    pub use super::{ColorExt, FaceExt, PaintExt, ShadowExt, TypeStyleExt};
}
