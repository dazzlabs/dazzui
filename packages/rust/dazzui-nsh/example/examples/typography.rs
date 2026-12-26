//! Mount real NSH text views and capture their own backing store on macOS.
#[cfg(target_os = "macos")]
mod mac {
    use dazzui_nsh::{prelude::*, styles::typography};
    use nsh_platform_macos::{
        App, AppOptions, AppView, Root,
        objc2::{MainThreadMarker, MainThreadOnly},
        objc2_app_kit::*,
        objc2_foundation::*,
    };
    use serde_json::Value;
    use std::{fs, path::PathBuf, sync::OnceLock};
    static SPEC: OnceLock<Value> = OnceLock::new();

    #[component]
    fn Sheet() -> impl IntoElement {
        let face = Theme::new("cobalt-light").tokens().body_medium;
        let mut sheet = view().size_full().bg(rgb(0xffffff)).text_color(rgb(0));
        for column in 0..2 {
            for row in SPEC.get().unwrap()["rows"].as_array().unwrap() {
                let tabular = row["tabular"] == true;
                let truncated = row["limit"] == 1;
                let label = text(row["text"].as_str().unwrap().to_owned())
                    .absolute()
                    .left(px(8. + column as f32 * 288.))
                    .top(px(row["top"].as_f64().unwrap() as f32))
                    .w(px(row["width"].as_f64().unwrap() as f32))
                    .style_with(move |s| {
                        typography(s, face)
                            .style_when(column == 1, |s| s.font_family("Arial"))
                            .style_when(tabular, |s| s.tabular_nums())
                            .style_when(truncated, |s| s.truncate())
                    });
                sheet = sheet.child(label);
            }
        }
        sheet
    }
    pub fn run() {
        let out = PathBuf::from(std::env::args().nth(1).expect("output directory"));
        let spec = SPEC.get_or_init(|| {
            serde_json::from_slice(&fs::read(out.join("suite.json")).unwrap()).unwrap()
        });
        let mtm = MainThreadMarker::new().unwrap();
        let app = NSApplication::sharedApplication(mtm);
        app.finishLaunching();
        let height = spec["height"].as_f64().unwrap();
        let frame = NSRect::new(NSPoint::new(0., 0.), NSSize::new(576., height));
        // SAFETY: AppKit owns the backing store. All work runs on the main thread.
        let window = unsafe {
            NSWindow::initWithContentRect_styleMask_backing_defer(
                NSWindow::alloc(mtm),
                frame,
                NSWindowStyleMask::Borderless,
                NSBackingStoreType::Buffered,
                false,
            )
        };
        let host = AppView::new(
            mtm,
            AppOptions {
                size: (576, height as i32),
                ..Default::default()
            },
        );
        let view = host.view();
        window.setContentView(Some(&view));
        host.load(App::Rust(Root::of::<Sheet>()));
        window.orderFront(None);
        NSRunLoop::currentRunLoop().runUntilDate(&NSDate::dateWithTimeIntervalSinceNow(0.55));
        let bounds = view.bounds();
        let rep = view.bitmapImageRepForCachingDisplayInRect(bounds).unwrap();
        view.cacheDisplayInRect_toBitmapImageRep(bounds, &rep);
        // SAFETY: an empty property dictionary is valid for PNG.
        let bytes = unsafe {
            rep.representationUsingType_properties(NSBitmapImageFileType::PNG, &NSDictionary::new())
        }
        .unwrap();
        fs::write(out.join("nsh.png"), bytes.to_vec()).unwrap();
        host.stop();
    }
}
fn main() {
    #[cfg(target_os = "macos")]
    mac::run();
    #[cfg(not(target_os = "macos"))]
    panic!("The NSH capture requires AppKit")
}
