//! The theme an app is drawn in, and the way a subtree wears another.
//!
//! React selects a theme with `data-theme` on any element, and every
//! component below it reads the variables that attribute binds. GPUI has no
//! cascade, but it has the next best thing: a component's `render` runs while
//! its parent lays out. So the theme is a global holding a stack — the app's
//! theme at the bottom, and a [`Themed`] element pushes its own for exactly as
//! long as its child lays out — and a component reads the top of it with
//! [`ActiveTheme::theme`].

use gpui::{
    AnyElement, App, Bounds, Element, ElementId, GlobalElementId, InspectorElementId, IntoElement,
    LayoutId, Pixels, Window, WindowAppearance,
};

use crate::generated::{
    BRIGHT_LIGHT, DEFAULT_THEME, DEFAULT_THEME_FAMILY, THEME_FAMILIES, THEME_GROUPS, THEME_META,
    THEMES, ThemeTokens,
};
use crate::tokens::ThemeEntry;

/// Concrete light or dark appearance.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum Appearance {
    #[default]
    Light,
    Dark,
}

impl Appearance {
    pub fn parse(name: &str) -> Option<Self> {
        match name {
            "light" => Some(Self::Light),
            "dark" => Some(Self::Dark),
            _ => None,
        }
    }

    pub fn from_window(appearance: WindowAppearance) -> Self {
        match appearance {
            WindowAppearance::Dark | WindowAppearance::VibrantDark => Self::Dark,
            WindowAppearance::Light | WindowAppearance::VibrantLight => Self::Light,
        }
    }

    pub fn is_dark(self) -> bool {
        self == Self::Dark
    }
}

/// User-facing appearance preference: fixed light, fixed dark, or following the OS.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum AppearanceMode {
    Light,
    Dark,
    #[default]
    System,
}

impl AppearanceMode {
    pub fn parse(name: &str) -> Option<Self> {
        match name {
            "light" => Some(Self::Light),
            "dark" => Some(Self::Dark),
            "system" => Some(Self::System),
            _ => None,
        }
    }

    /// Resolves this mode into a concrete [`Appearance`].
    pub fn resolve(self, system_dark: bool) -> Appearance {
        match self {
            Self::Light => Appearance::Light,
            Self::Dark => Appearance::Dark,
            Self::System => {
                if system_dark {
                    Appearance::Dark
                } else {
                    Appearance::Light
                }
            }
        }
    }

    /// Resolves this mode against a GPUI window's current OS appearance.
    pub fn resolve_for_window(self, window: &Window) -> Appearance {
        self.resolve(Appearance::from_window(window.appearance()).is_dark())
    }
}

/// Canonical grouping of theme families.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum ThemeGroup {
    Drawn,
    Desktops,
    Applications,
    Omarchy,
}

impl ThemeGroup {
    pub fn id(self) -> &'static str {
        match self {
            Self::Drawn => "drawn",
            Self::Desktops => "desktops",
            Self::Applications => "applications",
            Self::Omarchy => "omarchy",
        }
    }

    pub fn title(self) -> &'static str {
        match self {
            Self::Drawn => "DazzUI",
            Self::Desktops => "Desktops",
            Self::Applications => "Applications",
            Self::Omarchy => "Omarchy",
        }
    }
}

/// Metadata for a light/dark theme family pair.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ThemeFamilyMeta {
    pub family: &'static str,
    pub title: &'static str,
    pub group: ThemeGroup,
    pub light: &'static str,
    pub dark: &'static str,
}

impl ThemeFamilyMeta {
    pub fn theme_name(&self, appearance: Appearance) -> &'static str {
        match appearance {
            Appearance::Light => self.light,
            Appearance::Dark => self.dark,
        }
    }
}

/// Metadata for a single concrete theme.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ThemeMeta {
    pub name: &'static str,
    pub family: &'static str,
    pub appearance: Appearance,
    pub group: ThemeGroup,
    pub title: &'static str,
    pub family_title: &'static str,
    pub is_default: bool,
}

/// A named group of theme families.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ThemeGroupInfo {
    pub id: ThemeGroup,
    pub title: &'static str,
    pub families: &'static [&'static str],
}

/// Resolves a `(family, appearance)` pair to its canonical theme name.
pub fn resolve_theme_name(family: &str, appearance: Appearance) -> &'static str {
    Theme::family_meta(family)
        .map(|meta| meta.theme_name(appearance))
        .unwrap_or(match appearance {
            Appearance::Light => DEFAULT_THEME,
            Appearance::Dark => "bright-dark",
        })
}

/// Resolves an [`AppearanceMode`] into a concrete [`Appearance`].
pub fn resolve_appearance(mode: AppearanceMode, system_dark: bool) -> Appearance {
    mode.resolve(system_dark)
}

/// The theme global: the app's theme and any subtree's pushed over it.
pub struct Theme {
    base: &'static ThemeEntry,
    stack: Vec<&'static ThemeEntry>,
}

impl gpui::Global for Theme {}

impl Theme {
    /// Every theme, by the name React selects it with.
    pub fn all() -> &'static [ThemeEntry] {
        THEMES
    }

    /// Every theme family in canonical catalog order.
    pub fn families() -> &'static [ThemeFamilyMeta] {
        THEME_FAMILIES
    }

    /// Every theme group in canonical catalog order.
    pub fn groups() -> &'static [ThemeGroupInfo] {
        THEME_GROUPS
    }

    /// Metadata for every concrete theme.
    pub fn all_meta() -> &'static [ThemeMeta] {
        THEME_META
    }

    /// Looks up a family by its canonical ID (e.g. `"bright"`, `"studio"`).
    pub fn family_meta(family: &str) -> Option<&'static ThemeFamilyMeta> {
        THEME_FAMILIES.iter().find(|entry| entry.family == family)
    }

    /// Looks up metadata for a concrete theme by its `data-theme` name.
    pub fn meta(name: &str) -> Option<&'static ThemeMeta> {
        THEME_META.iter().find(|entry| entry.name == name)
    }

    /// A theme by its `data-theme` name. Bright Light is `bright-light`,
    /// though React writes no attribute for it.
    pub fn named(name: &str) -> Option<&'static ThemeEntry> {
        THEMES.iter().find(|entry| entry.name == name)
    }

    /// Resolves a family and concrete appearance to a [`ThemeEntry`].
    pub fn for_family(family: &str, appearance: Appearance) -> &'static ThemeEntry {
        let name = resolve_theme_name(family, appearance);
        Theme::named(name).unwrap_or(&THEMES[0])
    }

    /// Resolves a family and [`AppearanceMode`] against the given window's OS appearance.
    pub fn for_window(family: &str, mode: AppearanceMode, window: &Window) -> &'static ThemeEntry {
        Theme::for_family(family, mode.resolve_for_window(window))
    }

    /// Sets the app's theme from a family and concrete appearance.
    pub fn set_family_with_appearance(family: &str, appearance: Appearance, cx: &mut App) {
        Theme::set_entry(Theme::for_family(family, appearance), cx);
    }

    /// Sets the app's theme from a family and [`AppearanceMode`], resolving
    /// [`AppearanceMode::System`] against `window.appearance()`.
    pub fn set_family(family: &str, mode: AppearanceMode, window: &Window, cx: &mut App) {
        Theme::set_entry(Theme::for_window(family, mode, window), cx);
    }

    /// Default family name (`"bright"`).
    pub fn default_family() -> &'static str {
        DEFAULT_THEME_FAMILY
    }

    /// Sets the app's theme, by name. An unknown name is Bright Light, as a
    /// `data-theme` no block matches is on the web.
    pub fn set(name: &str, cx: &mut App) {
        let entry = Theme::named(name).unwrap_or(&THEMES[0]);
        Theme::set_entry(entry, cx);
    }

    pub fn set_entry(entry: &'static ThemeEntry, cx: &mut App) {
        if cx.has_global::<Theme>() {
            cx.global_mut::<Theme>().base = entry;
        } else {
            cx.set_global(Theme {
                base: entry,
                stack: Vec::new(),
            });
        }
        cx.refresh_windows();
    }

    /// The theme in force where this is read.
    pub fn entry(cx: &App) -> &'static ThemeEntry {
        match cx.try_global::<Theme>() {
            Some(theme) => theme.stack.last().copied().unwrap_or(theme.base),
            None => &THEMES[0],
        }
    }
}

/// Reads the theme in force: `cx.theme().color_surface`.
pub trait ActiveTheme {
    fn theme(&self) -> &'static ThemeTokens;
    /// Whether the theme in force is a dark one.
    fn is_dark(&self) -> bool;
}

impl ActiveTheme for App {
    fn theme(&self) -> &'static ThemeTokens {
        if self.has_global::<Theme>() {
            Theme::entry(self).tokens
        } else {
            &BRIGHT_LIGHT
        }
    }

    fn is_dark(&self) -> bool {
        Theme::entry(self).dark
    }
}

/// A subtree drawn in a theme of its own — React's `data-theme` on an
/// element rather than on the root.
pub fn themed(entry: &'static ThemeEntry, child: impl IntoElement) -> Themed {
    Themed {
        entry,
        child: child.into_any_element(),
    }
}

pub struct Themed {
    entry: &'static ThemeEntry,
    child: AnyElement,
}

impl Themed {
    fn with<R>(entry: &'static ThemeEntry, cx: &mut App, f: impl FnOnce(&mut App) -> R) -> R {
        if !cx.has_global::<Theme>() {
            Theme::set_entry(&THEMES[0], cx);
        }
        cx.global_mut::<Theme>().stack.push(entry);
        let result = f(cx);
        cx.global_mut::<Theme>().stack.pop();
        result
    }
}

impl IntoElement for Themed {
    type Element = Self;

    fn into_element(self) -> Self::Element {
        self
    }
}

impl Element for Themed {
    type RequestLayoutState = ();
    type PrepaintState = ();

    fn id(&self) -> Option<ElementId> {
        None
    }

    fn source_location(&self) -> Option<&'static std::panic::Location<'static>> {
        None
    }

    fn request_layout(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        window: &mut Window,
        cx: &mut App,
    ) -> (LayoutId, ()) {
        let entry = self.entry;
        let child = &mut self.child;
        let layout = Themed::with(entry, cx, |cx| child.request_layout(window, cx));
        (layout, ())
    }

    fn prepaint(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        _: Bounds<Pixels>,
        _: &mut (),
        window: &mut Window,
        cx: &mut App,
    ) {
        let entry = self.entry;
        let child = &mut self.child;
        Themed::with(entry, cx, |cx| child.prepaint(window, cx));
    }

    fn paint(
        &mut self,
        _: Option<&GlobalElementId>,
        _: Option<&InspectorElementId>,
        _: Bounds<Pixels>,
        _: &mut (),
        _: &mut (),
        window: &mut Window,
        cx: &mut App,
    ) {
        let entry = self.entry;
        let child = &mut self.child;
        Themed::with(entry, cx, |cx| child.paint(window, cx));
    }
}
