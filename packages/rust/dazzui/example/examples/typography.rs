//! Capture the same DazzUI label renderer and Metal scene as the gallery.
use dazzui::{
    Theme,
    foundation::{style::StyledExt, text_child},
};
use gpui::{prelude::*, *};
use serde_json::{Value, json};
use std::{fs, path::PathBuf, time::Duration};

struct Sheet(Value);

impl Render for Sheet {
    fn render(&mut self, window: &mut Window, _: &mut Context<Self>) -> impl IntoElement {
        let tokens = Theme::named("cobalt-light").unwrap().tokens;
        let face = tokens.body_medium;
        let mut sheet = div().size_full().bg(white()).text_color(black());
        let mut runs = serde_json::Map::new();
        for column in 0..2 {
            for row in self.0["rows"].as_array().unwrap() {
                let text = row["text"].as_str().unwrap();
                let mut label = div()
                    .absolute()
                    .left(px(8. + column as f32 * 288.))
                    .top(px(row["top"].as_f64().unwrap() as f32))
                    .w(px(row["width"].as_f64().unwrap() as f32))
                    .type_style(face);
                if column == 1 {
                    label = label.font_family("Arial");
                }
                if row["tabular"] == true {
                    label = label.tabular_nums();
                }
                if row["limit"] == 1 {
                    label = label.truncate();
                }
                let mut style = TextStyle::default();
                style.refine(label.text_style().as_ref().unwrap());
                let fonts = dazzui::foundation::text_runs(text, &style, px(face.size), window);
                runs.insert(
                    format!("{}-{}", column, row["id"].as_str().unwrap()),
                    json!(
                        fonts
                            .iter()
                            .map(|r| r.font.family.as_ref())
                            .collect::<Vec<_>>()
                    ),
                );
                sheet = sheet.child(label.child(text_child(SharedString::from(text.to_owned()))));
            }
        }
        self.0["fonts"] = Value::Object(runs);
        sheet
    }
}

fn main() {
    let out = PathBuf::from(std::env::args().nth(1).expect("output directory"));
    let spec: Value = serde_json::from_slice(&fs::read(out.join("suite.json")).unwrap()).unwrap();
    Application::new().run(move |cx| {
        let height = spec["height"].as_f64().unwrap() as f32;
        let win = cx
            .open_window(
                WindowOptions {
                    window_bounds: Some(WindowBounds::Windowed(Bounds::new(
                        point(px(20.), px(20.)),
                        size(px(576.), px(height)),
                    ))),
                    titlebar: None,
                    focus: false,
                    kind: WindowKind::PopUp,
                    ..Default::default()
                },
                |_, cx| cx.new(|_| Sheet(spec)),
            )
            .unwrap();
        cx.spawn(async move |cx| {
            cx.background_executor()
                .timer(Duration::from_millis(350))
                .await;
            let (picture, fonts) = win
                .update(cx, |sheet, window, _| {
                    (window.capture_scene(), sheet.0["fonts"].clone())
                })
                .unwrap();
            picture.unwrap().save(out.join("gpui.png")).unwrap();
            fs::write(out.join("gpui.json"), fonts.to_string()).unwrap();
            cx.update(|cx| cx.quit()).unwrap();
        })
        .detach();
    });
}
