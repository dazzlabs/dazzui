//! Toolkit adapters over the shared [`dazzui_tokens`] value types.
//!
//! `dazzui-tokens` owns the generated `ThemeTokens` tables and pure-Rust value
//! types (`Color`, `Ramp`, `Paint`, `Face`, `TypeStyle`, `Shadow`). This module
//! supplies the Native Shell conversions.

use nsh_core::{
    BoxShadow,
    color::{Hsla, rgba},
    element::FontWeight,
    geometry::px,
};

pub use dazzui_tokens::{
    Color, Face, Paint, Ramp, SHADES, Shadow, ThemeEntry, ThemeTokens, TintIndex, TypeStyle,
};

pub trait ColorExt {
    fn hsla(self) -> Hsla;
    /// The colour with its alpha multiplied by `alpha`.
    fn alpha(self, alpha: f32) -> Hsla;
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
    fn family(self) -> &'static str;
}

impl FaceExt for Face {
    #[inline]
    fn family(self) -> &'static str {
        match self {
            Face::Text | Face::Display => "system-ui",
            // Blink's macOS ui-monospace resolves to Menlo. NSH's generic
            // monospace instead chooses the system monospaced design.
            Face::Mono => {
                if cfg!(target_os = "macos") {
                    "Menlo"
                } else {
                    "ui-monospace, Menlo, monospace"
                }
            }
        }
    }
}

pub trait TypeStyleExt {
    fn font_weight(self) -> FontWeight;
}

impl TypeStyleExt for TypeStyle {
    #[inline]
    fn font_weight(self) -> FontWeight {
        FontWeight(self.weight)
    }
}

pub trait ShadowExt {
    fn box_shadow(self) -> BoxShadow;
}

impl ShadowExt for Shadow {
    #[inline]
    fn box_shadow(self) -> BoxShadow {
        BoxShadow {
            color: self.color.hsla().into(),
            offset_x: px(self.x),
            offset_y: px(self.y),
            blur: px(self.blur),
            spread: px(self.spread),
            inset: false,
        }
    }
}

/// A shadow token's layers, as Native Shell draws them.
pub fn shadows(layers: &[Shadow]) -> Vec<BoxShadow> {
    layers.iter().map(|layer| layer.box_shadow()).collect()
}

pub mod prelude {
    pub use super::{ColorExt, FaceExt, PaintExt, ShadowExt, TypeStyleExt};
}
