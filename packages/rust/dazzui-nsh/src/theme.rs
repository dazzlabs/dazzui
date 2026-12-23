use crate::{
    generated::{THEMES, ThemeTokens},
    tokens::ThemeEntry,
};
use nsh_core::prelude::*;

/// Orthogonal theme variant carried alongside every theme family and appearance.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Hash, PropEnum)]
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

/// A scope-local, reactive theme. Changing it updates styles without remounting
/// inputs or losing their editing, selection and focus state.
#[derive(Clone, Copy, PartialEq)]
pub struct Theme(Signal<usize>, Signal<ThemeVariant>);

impl Theme {
    pub fn new(name: &str) -> Self {
        Self::with_variant(name, ThemeVariant::Tinted)
    }

    pub fn with_variant(name: &str, variant: ThemeVariant) -> Self {
        Self(signal(Self::index(name).unwrap_or(0)), signal(variant))
    }

    fn index(name: &str) -> Option<usize> {
        THEMES.iter().position(|entry| entry.name == name)
    }

    pub fn all() -> &'static [ThemeEntry] {
        THEMES
    }

    /// Returns false and leaves the theme unchanged for an unknown name.
    pub fn set(self, name: &str) -> bool {
        let Some(index) = Self::index(name) else {
            return false;
        };
        self.0.set(index);
        true
    }

    pub fn set_variant(self, variant: ThemeVariant) {
        self.1.set(variant);
    }

    pub fn variant(self) -> ThemeVariant {
        self.1.get()
    }

    pub fn entry(self) -> &'static ThemeEntry {
        &THEMES[self.0.get()]
    }
    pub fn tokens(self) -> &'static ThemeTokens {
        match self.variant() {
            ThemeVariant::Tinted => self.entry().tokens,
            ThemeVariant::Minimal => self.entry().minimal,
        }
    }
    pub fn name(self) -> &'static str {
        self.entry().name
    }

    /// Call inside an NSH component or owner. Without a scope, Lime Light is
    /// installed locally, rather than a process-wide global shared by windows.
    pub fn current() -> Self {
        use_context::<Self>().unwrap_or_else(|| {
            let theme = Self::new("lime-light");
            provide_context(theme);
            theme
        })
    }
}

#[derive(Clone, PartialEq, Props)]
pub struct ThemeScopeProps {
    pub name: Prop<SharedString>,
    #[prop(default)]
    pub variant: Prop<ThemeVariant>,
    pub children: Prop<Children>,
}

/// A subtree wearing a named theme; its name and variant may be signals.
#[component]
pub fn ThemeScope(props: ThemeScopeProps) -> impl IntoElement {
    let theme = Theme::with_variant(&props.name.get(), props.variant.get());
    provide_context(theme);
    effect(move || {
        theme.set(&props.name.get());
        theme.set_variant(props.variant.get());
    });
    view().child(props.children)
}
