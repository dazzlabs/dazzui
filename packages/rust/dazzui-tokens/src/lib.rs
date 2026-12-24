//! Shared pure-Rust token value types and generated theme tables.
//!
//! Both `dazzui` (GPUI) and `dazzui-nsh` (Native Shell) depend on this crate
//! and provide thin toolkit adapters for converting [`Color`], [`Paint`],
//! [`Face`], [`TypeStyle`], and [`Shadow`] into toolkit-native types.

/// An sRGB colour as `0xrrggbbaa`.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Color(pub u32);

impl Color {
    pub const TRANSPARENT: Color = Color(0);
}

/// The eleven steps a ramp holds, as the CSS names them.
pub const SHADES: [u16; 11] = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950];

/// Tint index matching the generated paint table order in `ds/scripts/tints.mjs`.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
#[repr(u8)]
pub enum TintIndex {
    #[default]
    Primary = 0,
    Neutral = 1,
    Info = 2,
    Success = 3,
    Warning = 4,
    Danger = 5,
}

/// A role ladder: `color.primary.50` … `color.primary.950`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Ramp(pub [Color; 11], pub TintIndex);

impl Ramp {
    /// The step a recipe names. A shade the ladder does not have is a
    /// generator bug, not a value to guess at.
    #[inline]
    pub const fn shade(&self, shade: u16) -> Color {
        let index = match shade {
            50 => 0,
            100 => 1,
            200 => 2,
            300 => 3,
            400 => 4,
            500 => 5,
            600 => 6,
            700 => 7,
            800 => 8,
            900 => 9,
            950 => 10,
            _ => panic!("no shade on a ramp"),
        };
        self.0[index]
    }
}

/// A recipe cell: a shade off whichever ramp the control is tinted with, or
/// a colour of its own — each at an alpha.
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Paint {
    Shade(u16, f32),
    Color(Color, f32),
    /// Indexed by the ramp's generated tint index. Alpha stays independent.
    Tinted(&'static [Color; 6], f32),
}

impl Paint {
    /// The seed before any state opacity or spinner track treatment.
    #[inline]
    pub const fn seed(self, ramp: &Ramp) -> Color {
        match self {
            Paint::Shade(shade, _) => ramp.shade(shade),
            Paint::Color(color, _) => color,
            Paint::Tinted(colors, _) => colors[ramp.1 as usize],
        }
    }

    /// The alpha alone — a press dims by it.
    #[inline]
    pub const fn opacity(self) -> f32 {
        match self {
            Paint::Shade(_, alpha) | Paint::Color(_, alpha) | Paint::Tinted(_, alpha) => alpha,
        }
    }
}

/// Which of the design's faces a style is set in.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum Face {
    /// The UI face: SF Pro Text in the design, the platform's own here.
    Text,
    /// The display cut, for headings and strong labels.
    Display,
    /// `base.font.code`.
    Mono,
}

/// A typography token: `labelMedium`, `control.small.content`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct TypeStyle {
    pub face: Face,
    pub size: f32,
    pub line_height: f32,
    pub weight: u16,
}

impl TypeStyle {
    #[inline]
    pub const fn with_weight(self, weight: u16) -> Self {
        Self { weight, ..self }
    }

    /// The same style set in another face — code set at a label's size.
    #[inline]
    pub const fn in_face(self, face: Face) -> TypeStyle {
        TypeStyle { face, ..self }
    }
}

/// One layer of an `effect.shadow` token.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Shadow {
    pub color: Color,
    pub x: f32,
    pub y: f32,
    pub blur: f32,
    pub spread: f32,
}

/// A theme by the name React selects it with.
#[derive(Debug)]
pub struct ThemeEntry {
    pub name: &'static str,
    pub dark: bool,
    pub tokens: &'static ThemeTokens,
    pub minimal: &'static ThemeTokens,
}

mod generated {
    include!("generated/theme_tokens.rs");
}

pub use generated::*;

impl ThemeTokens {
    /// A spacing step by its CSS name: `"3"` is `--spacing-3`, `"0-5"` is
    /// `--spacing-0-5`.
    pub fn spacing(&self, step: &str) -> Option<f32> {
        Some(match step {
            "0" => self.spacing_0,
            "0-5" => self.spacing_0_5,
            "px" => self.spacing_px,
            "1" => self.spacing_1,
            "1-5" => self.spacing_1_5,
            "2" => self.spacing_2,
            "2-5" => self.spacing_2_5,
            "3" => self.spacing_3,
            "3-5" => self.spacing_3_5,
            "4" => self.spacing_4,
            "5" => self.spacing_5,
            "6" => self.spacing_6,
            "7" => self.spacing_7,
            "8" => self.spacing_8,
            "9" => self.spacing_9,
            "10" => self.spacing_10,
            "11" => self.spacing_11,
            "12" => self.spacing_12,
            "14" => self.spacing_14,
            "16" => self.spacing_16,
            "20" => self.spacing_20,
            _ => return None,
        })
    }
}
