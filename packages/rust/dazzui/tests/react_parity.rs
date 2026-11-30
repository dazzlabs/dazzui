//! Integration tests verifying React parity additions and nativeapi features.

use std::cell::RefCell;
use std::rc::Rc;
use std::time::Duration;

use dazzui::{
    Accordion, AccordionItem, Appearance, AppearanceMode, Button, Card, CardHeader, CardPadding,
    Checkbox, Collapsible, DEFAULT_THEME, DEFAULT_THEME_FAMILY, DRAWN_THEME_FAMILIES, Dialog,
    DialogBody, DialogHeader, EmptyState, Menu, MenuItem, MenuPresentation, NativeMenuBackend,
    NativeMenuEntry, NativeMenuEvent, NativeMenuRequest, PreferenceBackButton, PreferenceDivider,
    PreferenceGroup, PreferenceRow, PreferenceRowAlign, PreferenceSection,
    PreferenceSectionVariant, Preferences, SearchField, Sidebar, SidebarCollapsible,
    SidebarContent, SidebarDensity, SidebarGroup, SidebarHeader, SidebarInset, SidebarMenu,
    SidebarMenuAction, SidebarMenuBadge, SidebarMenuButton, SidebarMenuItem, SidebarProvider,
    Table, TableCell, TableHead, TableRow, TextField, Theme, ThemeGroup, Tree, TreeNode,
    TreeVariant, native, provide_menu_presentation, resolve_appearance, resolve_theme_name,
    set_debug_native_menu_backend,
};
use gpui::{
    Context, IntoElement, Modifiers, ParentElement, Pixels, Point, Render, Styled, TestAppContext,
    VisualTestContext, Window, div, point, px, rgba, size,
};

#[test]
fn theme_catalog_and_two_axis_resolution_match_react() {
    assert_eq!(DEFAULT_THEME_FAMILY, "bright");
    assert_eq!(DEFAULT_THEME, "bright-light");
    assert_eq!(
        DRAWN_THEME_FAMILIES,
        &["bright", "studio", "frost", "graphite", "ember", "nocturne"]
    );
    assert!(Theme::families().len() >= 6);
    assert!(Theme::groups().iter().any(|g| g.id == ThemeGroup::Drawn));

    let studio = Theme::family_meta("studio").expect("studio family exists");
    assert_eq!(studio.light, "studio-light");
    assert_eq!(studio.dark, "studio-dark");
    assert_eq!(
        resolve_theme_name("studio", Appearance::Dark),
        "studio-dark"
    );
    assert_eq!(
        resolve_theme_name("unknown-family", Appearance::Light),
        "bright-light"
    );
    assert_eq!(
        resolve_appearance(AppearanceMode::System, true),
        Appearance::Dark
    );
    assert_eq!(
        resolve_appearance(AppearanceMode::System, false),
        Appearance::Light
    );
    assert_eq!(
        resolve_appearance(AppearanceMode::Light, true),
        Appearance::Light
    );
    assert_eq!(
        resolve_appearance(AppearanceMode::Dark, false),
        Appearance::Dark
    );

    let meta = Theme::meta("bright-light").expect("bright-light meta");
    assert!(meta.is_default);
    assert_eq!(meta.family, "bright");
    assert_eq!(meta.appearance, Appearance::Light);
}

#[derive(Default)]
struct RecordingBackend {
    entries: RefCell<Vec<NativeMenuEntry>>,
}

impl NativeMenuBackend for RecordingBackend {
    fn supported(&self) -> bool {
        true
    }

    fn present(&self, request: &NativeMenuRequest, queue: &dazzui::EventQueue) -> bool {
        *self.entries.borrow_mut() = request.entries.clone();
        // Trigger index 2 (the row after the separator) and dismiss.
        queue.push(NativeMenuEvent::Clicked(2));
        queue.push(NativeMenuEvent::Dismissed);
        true
    }

    fn close(&self) {}

    fn pointer_position(&self, _: &NativeMenuRequest) -> Option<Point<Pixels>> {
        None
    }
}

struct NativeMenuHost {
    log: Rc<RefCell<Vec<&'static str>>>,
}

impl Render for NativeMenuHost {
    fn render(&mut self, _: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
        let log_a = self.log.clone();
        let log_b = self.log.clone();
        provide_menu_presentation(
            MenuPresentation::Native,
            div().p(px(16.)).child(
                Menu::new("sep-menu")
                    .trigger(|press, _, _, _| {
                        Button::new("sep-trigger")
                            .on_click(move |_, window, cx| press(window, cx))
                            .child("Actions")
                            .into_any_element()
                    })
                    .items([
                        MenuItem::new("First")
                            .checked(true)
                            .radio(true)
                            .tooltip("First action")
                            .on_select(move |_, _| log_a.borrow_mut().push("first")),
                        MenuItem::separator(),
                        MenuItem::new("Second")
                            .mixed(true)
                            .on_select(move |_, _| log_b.borrow_mut().push("second")),
                    ]),
            ),
        )
    }
}

#[gpui::test]
fn native_menu_preserves_separators_radio_mixed_and_tooltips(cx: &mut TestAppContext) {
    cx.update(dazzui::init);
    let backend = Rc::new(RecordingBackend::default());
    set_debug_native_menu_backend(Some(backend.clone()));

    let log = Rc::new(RefCell::new(Vec::new()));
    let log_for_view = log.clone();
    let window = cx.add_window(|_, _| NativeMenuHost { log: log_for_view });
    let mut cx = VisualTestContext::from_window(window.into(), cx);
    cx.run_until_parked();
    cx.simulate_click(point(px(30.), px(28.)), Modifiers::default());
    cx.run_until_parked();
    cx.background_executor
        .advance_clock(Duration::from_millis(80));
    cx.run_until_parked();

    let entries = backend.entries.borrow();
    assert_eq!(entries.len(), 3);
    assert_eq!(entries[0].label, "First");
    assert!(entries[0].radio);
    assert_eq!(entries[0].checked, Some(true));
    assert_eq!(entries[0].tooltip.as_deref(), Some("First action"));
    assert!(entries[1].separator);
    assert_eq!(entries[2].label, "Second");
    assert!(entries[2].mixed);
    assert_eq!(*log.borrow(), vec!["second"]);

    set_debug_native_menu_backend(None);
}

struct ParityShowcase;

impl Render for ParityShowcase {
    fn render(&mut self, _: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
        div()
            .flex()
            .flex_col()
            .size_full()
            .gap(px(12.))
            .child(
                SidebarProvider::new("parity-sidebar-provider").child(
                    Sidebar::new()
                        .id("parity-sidebar")
                        .density(SidebarDensity::Comfortable)
                        .collapsible(SidebarCollapsible::Icon)
                        .resizable(true)
                        .default_width(240.)
                        .min_width(180.)
                        .max_width(360.)
                        .child(SidebarHeader::new().child("Workspace"))
                        .child(
                            SidebarContent::new().child(
                                SidebarGroup::new().child(
                                    SidebarMenu::new().child(
                                        SidebarMenuItem::new()
                                            .child(
                                                SidebarMenuButton::new("sb-item")
                                                    .active(true)
                                                    .child("Inbox"),
                                            )
                                            .action(
                                                SidebarMenuAction::new("sb-act", "More")
                                                    .show_on_hover(true),
                                            )
                                            .badge(SidebarMenuBadge::new().child("4")),
                                    ),
                                ),
                            ),
                        ),
                )
                .child(
                    SidebarInset::new()
                        .child(
                            Tree::new(
                                "parity-tree",
                                [TreeNode::new("src", "src").children([TreeNode::new(
                                    "main",
                                    "main.rs",
                                )])],
                            )
                            .variant(TreeVariant::Sidebar)
                            .default_expanded(vec!["src".into()]),
                        )
                        .child(
                            Card::new()
                                .padding(CardPadding::None)
                                .interactive(true)
                                .child(
                                    CardHeader::new()
                                        .title("Connections")
                                        .description("Active database endpoints")
                                        .actions(Button::new("add-conn").child("Add")),
                                )
                                .child(
                                    Table::new()
                                        .bordered(true)
                                        .child(
                                            TableHead::new()
                                                .child(TableCell::new().head(true).child("Name")),
                                        )
                                        .child(
                                            TableRow::new()
                                                .child(TableCell::new().child("Primary")),
                                        ),
                                ),
                        )
                        .child(
                            Checkbox::new("custom-cb")
                                .checked(true)
                                .color(rgba(0x2f6df6ff))
                                .child("Calendar colour"),
                        )
                        .child(
                            TextField::new("adorned-tf")
                                .leading("https://")
                                .trailing(".dev")
                                .full_width(false)
                                .placeholder("domain"),
                        )
                        .child(SearchField::new("shortcut-sf", "").shortcut("⌘K"))
                        .child(
                            Accordion::new("parity-acc").item(
                                AccordionItem::new("one", "A long heading that wraps by default")
                                    .truncate(true)
                                    .child("Body"),
                            ),
                        )
                        .child(
                            Collapsible::new("parity-col", "Collapsible title")
                                .truncate(false)
                                .child("Details"),
                        )
                        .child(
                            EmptyState::new("No items yet")
                                .icon("∅")
                                .description("Create your first item to get started.")
                                .action(Button::new("create-btn").child("Create")),
                        )
                        .child(
                            Preferences::new()
                                .child(PreferenceBackButton::new("pref-back", "General"))
                                .child(PreferenceDivider::new())
                                .child(
                                    PreferenceGroup::new("Workspace")
                                        .child(
                                            PreferenceSection::new()
                                                .label("Appearance")
                                                .variant(PreferenceSectionVariant::Card)
                                                .child(
                                                    PreferenceRow::new("pref-row", "Docs")
                                                        .align(PreferenceRowAlign::Top)
                                                        .href("https://example.com"),
                                                ),
                                        )
                                        .child(PreferenceDivider::new())
                                        .child(
                                            PreferenceSection::new()
                                                .child(PreferenceRow::new("pref-row-2", "Theme")),
                                        ),
                                ),
                        )
                        .child(
                            Dialog::new("contained-dlg")
                                .contained(true)
                                .default_open(true)
                                .child(
                                    DialogHeader::new("Device")
                                        .leading("★")
                                        .trailing("×")
                                        .subtitle("192.168.1.10")
                                        .mono_subtitle(true),
                                )
                                .child(DialogBody::new().child("Connected")),
                        ),
                ),
            )
    }
}

#[gpui::test]
fn react_parity_components_render_and_layout_cleanly(cx: &mut TestAppContext) {
    cx.update(dazzui::init);
    let window = cx.add_window(|_, _| ParityShowcase);
    let mut cx = VisualTestContext::from_window(window.into(), cx);
    cx.simulate_resize(size(px(1024.), px(900.)));
    cx.run_until_parked();
    cx.refresh().unwrap();
    cx.run_until_parked();

    assert_eq!(native::is_available(), cfg!(feature = "native-menus"));
}
