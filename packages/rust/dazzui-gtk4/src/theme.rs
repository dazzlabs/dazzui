use gtk::{gdk, prelude::*};
use std::{cell::RefCell, fmt};
include!("generated/themes.rs");
pub const TOKENS_CSS: &str = include_str!("generated/tokens.css");
pub const COMPONENTS_CSS: &str = include_str!("components.css");
thread_local! { static DISPLAYS: RefCell<Vec<gtk::glib::WeakRef<gtk::gdk::Display>>> = const { RefCell::new(Vec::new()) }; }

/// Install the embedded sheets once per display, on the GTK main thread.
pub fn init(display: &gdk::Display) {
    static ICONS: std::sync::Once = std::sync::Once::new();
    ICONS.call_once(|| {
        gtk::gio::resources_register_include!("icons.gresource")
            .expect("The embedded Fluent icons are valid resources");
    });
    DISPLAYS.with(|displays| {
        let mut displays = displays.borrow_mut();
        displays.retain(|d| d.upgrade().is_some());
        if displays
            .iter()
            .any(|d| d.upgrade().as_ref() == Some(display))
        {
            return;
        }
        for css in [TOKENS_CSS, COMPONENTS_CSS] {
            let provider = gtk::CssProvider::new();
            provider.load_from_string(css);
            gtk::style_context_add_provider_for_display(
                display,
                &provider,
                gtk::STYLE_PROVIDER_PRIORITY_APPLICATION,
            );
        }
        gtk::IconTheme::for_display(display).add_resource_path("/dev/dazzlabs/dazzui/icons");
        displays.push(display.downgrade());
    });
}
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash)]
pub enum ThemeVariant {
    #[default]
    Tinted,
    Minimal,
}
impl ThemeVariant {
    pub fn parse(name: &str) -> Option<Self> {
        match name {
            "tinted" => Some(Self::Tinted),
            "minimal" => Some(Self::Minimal),
            _ => None,
        }
    }
    pub fn name(self) -> &'static str {
        match self {
            Self::Tinted => "tinted",
            Self::Minimal => "minimal",
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Theme(&'static str, ThemeVariant);
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ThemeError(pub String);
impl fmt::Display for ThemeError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "Unknown DazzUI theme: {}", self.0)
    }
}
impl std::error::Error for ThemeError {}
impl Default for Theme {
    fn default() -> Self {
        Self("lime-light", ThemeVariant::Tinted)
    }
}
impl Theme {
    pub fn new(name: &str) -> Result<Self, ThemeError> {
        THEMES
            .iter()
            .find(|&&n| n == name)
            .map(|&n| Self(n, ThemeVariant::Tinted))
            .ok_or_else(|| ThemeError(name.into()))
    }
    pub fn with_variant(self, variant: ThemeVariant) -> Self {
        Self(self.0, variant)
    }
    pub fn name(self) -> &'static str {
        self.0
    }
    pub fn variant(self) -> ThemeVariant {
        self.1
    }
    pub fn is_dark(self) -> bool {
        self.0.ends_with("-dark")
    }
    /// A resolved ds length in logical pixels, for native layout properties
    /// that cannot read GTK CSS variables (for example FlowBox's row spacing).
    pub fn dimension(self, name: &str) -> Option<f64> {
        lookup_dimension(self.0, name)
    }
    /// Resolved ds timing for native event controllers and hover timers.
    pub fn duration(self, name: &str) -> Option<std::time::Duration> {
        lookup_duration_ms(self.0, name).map(std::time::Duration::from_millis)
    }
    /// A resolved ds colour for native text attributes that cannot read CSS.
    pub fn color(self, name: &str) -> Option<gdk::RGBA> {
        let rgba = if self.1 == ThemeVariant::Minimal {
            lookup_minimal_color(self.is_dark(), name).or_else(|| lookup_color(self.0, name))
        } else {
            lookup_color(self.0, name)
        };
        rgba.map(|[r, g, b, a]| gdk::RGBA::new(r, g, b, a))
    }
    /// A resolved unitless ds value for native layout proportions.
    pub fn number(self, name: &str) -> Option<f64> {
        lookup_number(self.0, name)
    }
    /// Resolved cubic-bezier easing parameters for native motion controllers.
    pub fn easing(self) -> [f64; 4] {
        lookup_easing(self.0)
    }
    /// Apply a complete palette and metrics to this subtree. Nested themes
    /// reset all tokens, and changing a theme retains the controls' state.
    pub fn apply(self, scope: &impl IsA<gtk::Widget>) {
        const THEME_DATA_KEY: &str = "dazzui-theme";
        init(&scope.display());
        let previous = unsafe { scope.data::<Theme>(THEME_DATA_KEY).map(|p| *p.as_ref()) };
        if previous == Some(self) && scope.has_css_class("dz-scope") {
            return;
        }
        if let Some(prev) = previous {
            scope.remove_css_class(&format!("dz-theme-{}", prev.0));
        } else if scope.has_css_class("dz-scope") {
            for class in scope.css_classes() {
                if class.starts_with("dz-theme-") {
                    scope.remove_css_class(&class);
                }
            }
        }
        unsafe {
            scope.set_data(THEME_DATA_KEY, self);
        }
        scope.remove_css_class("dz-theme-variant-minimal-light");
        scope.remove_css_class("dz-theme-variant-minimal-dark");
        scope.add_css_class("dz-scope");
        scope.add_css_class(&format!("dz-theme-{}", self.0));
        if self.1 == ThemeVariant::Minimal {
            scope.add_css_class(if self.is_dark() {
                "dz-theme-variant-minimal-dark"
            } else {
                "dz-theme-variant-minimal-light"
            });
        }
    }
    pub fn of(widget: &impl IsA<gtk::Widget>) -> Option<Self> {
        const THEME_DATA_KEY: &str = "dazzui-theme";
        let mut current = Some(widget.as_ref().clone());
        while let Some(w) = current {
            if let Some(theme) = unsafe { w.data::<Theme>(THEME_DATA_KEY) } {
                return Some(unsafe { *theme.as_ref() });
            }
            if w.has_css_class("dz-scope") {
                for class in w.css_classes() {
                    if let Some(name) = class.strip_prefix("dz-theme-")
                        && let Ok(theme) = Self::new(name)
                    {
                        let variant = if w.has_css_class("dz-theme-variant-minimal-light")
                            || w.has_css_class("dz-theme-variant-minimal-dark")
                        {
                            ThemeVariant::Minimal
                        } else {
                            ThemeVariant::Tinted
                        };
                        return Some(theme.with_variant(variant));
                    }
                }
            }
            current = w.parent();
        }
        None
    }
}
