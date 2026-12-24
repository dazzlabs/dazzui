//! DazzUI for [GPUI](https://gpui.rs): the design system's tokens, themes
//! and components, drawn to the geometry `@dazzlabs/dazzui` draws.
//!
//! `@dazzlabs/dazzui` is the standard. Every name, prop and length here is
//! read off the React source; where the two disagree, React wins.

mod assets;
pub mod components;
pub mod foundation;
mod generated;
pub mod glyphs;
pub mod native;
#[cfg(any(target_os = "linux", target_os = "macos", target_os = "windows"))]
mod platform_fonts;
pub mod theme;
pub mod tokens;

pub use assets::Assets;
/// The dates the kit's calendar components take and give back.
pub use chrono;
pub use components::*;
pub use foundation::motion::{Motion, MotionPreference};
pub use foundation::{
    Length, Profile, Size, State, StyledExt, Tint, Variant, baseline, content_area,
};
pub use generated::{
    DEFAULT_THEME, DEFAULT_THEME_FAMILY, DEFAULT_THEME_VARIANT, DRAWN_THEME_FAMILIES,
    THEME_FAMILIES, THEME_GROUPS, THEME_META, THEME_VARIANTS, THEMES, ThemeTokens,
};
pub use theme::{
    ActiveTheme, Appearance, AppearanceMode, Theme, ThemeFamilyMeta, ThemeGroup, ThemeGroupInfo,
    ThemeMeta, ThemeVariant, resolve_appearance, resolve_theme_name, themed, themed_variant,
};
pub use tokens::prelude::*;

/// Installs what the kit needs app-wide: the theme, Lime Light until one
/// is set, the keyboard watch that decides when focus is shown, and the keys
/// a text field edits with.
pub fn init(cx: &mut gpui::App) {
    if !cx.has_global::<Theme>() {
        Theme::set("lime-light", cx);
    }
    foundation::focus::init(cx);
    foundation::motion::Motion::init(cx);
    foundation::text_input::init(cx);
}
