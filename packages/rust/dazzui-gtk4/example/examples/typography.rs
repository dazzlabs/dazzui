//! Read Pango's own runs and snapshot the styled GTK labels at 2x.
use dazzui_gtk4::{Theme, gtk, prelude::*};
use dazzui_gtk4_example::conformance::{screenshot, settle};
use gtk::pango;
use serde_json::{Value, json};
use std::{fs, path::PathBuf};

fn main() {
    let out = PathBuf::from(std::env::args().nth(1).expect("output directory"));
    let spec: Value = serde_json::from_slice(&fs::read(out.join("suite.json")).unwrap()).unwrap();
    gtk::init().unwrap();
    let window = gtk::Window::builder().decorated(false).build();
    let stage = gtk::Fixed::new();
    stage.set_size_request(576, spec["height"].as_i64().unwrap() as i32);
    Theme::new("cobalt-light").unwrap().apply(&stage);
    let mut labels = vec![];
    for column in 0..2 {
        for row in spec["rows"].as_array().unwrap() {
            let label = dazzui_gtk4::label(row["text"].as_str().unwrap(), "body-medium");
            let attrs = pango::AttrList::new();
            if column == 1 {
                attrs.insert(pango::AttrString::new_family("Arial"));
            }
            if row["tabular"] == true {
                // Use the same GTK styling as a real numeric badge.
                label.add_css_class("dz-pill-tab-count");
            }
            label.set_attributes(Some(&attrs));
            label.set_width_request(row["width"].as_i64().unwrap() as i32);
            label.set_xalign(0.);
            label.set_max_width_chars(1);
            if row["limit"] == 1 {
                label.set_ellipsize(pango::EllipsizeMode::End);
            } else {
                label.set_wrap(true);
            }
            stage.put(
                &label,
                8. + column as f64 * 288.,
                row["top"].as_f64().unwrap(),
            );
            labels.push((format!("{}-{}", column, row["id"].as_str().unwrap()), label));
        }
    }
    window.set_child(Some(&stage));
    window.present();
    for _ in 0..20 {
        settle();
        if stage.width() > 0 {
            break;
        }
    }
    settle();
    let mut readings = serde_json::Map::new();
    for (key, label) in labels {
        let layout = label.layout();
        let families = layout
            .lines_readonly()
            .iter()
            .flat_map(|l| l.runs())
            .map(|r| r.item().analysis().font().describe().to_string())
            .collect::<Vec<_>>();
        readings.insert(
            key,
            json!({
                "families": families,
                "baseline": layout.baseline() as f64 / pango::SCALE as f64,
                "lines": layout.line_count(),
                "width": layout.pixel_size().0,
            }),
        );
    }
    fs::write(out.join("gtk4.json"), Value::Object(readings).to_string()).unwrap();
    screenshot(
        stage.upcast_ref(),
        stage.upcast_ref(),
        &window,
        &out.join("gtk4.png"),
        2.,
    )
    .unwrap();
    window.close();
}
