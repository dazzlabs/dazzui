//! Direct layout manager for OptionCard body measurement and allocation,
//! avoiding per-card display-wide CssProvider restyles.
use crate::{Theme, prelude::*};
use gtk::{glib, subclass::prelude::*};
fn children(w: &gtk::Widget) -> Vec<gtk::Widget> {
    let mut result = vec![];
    let mut child = w.first_child();
    while let Some(node) = child {
        child = node.next_sibling();
        if node.get_visible() {
            result.push(node);
        }
    }
    result
}
fn body_height(w: &gtk::Widget, width: i32) -> f64 {
    let Some(column) = w.downcast_ref::<gtk::CheckButton>().and_then(|c| c.child()) else {
        return 0.;
    };
    let width = if width >= 0 {
        width.max(column.measure(gtk::Orientation::Horizontal, -1).0)
    } else {
        column.measure(gtk::Orientation::Horizontal, -1).1
    };
    let labels = children(&column);
    if !labels.iter().all(|child| child.is::<gtk::Label>()) {
        return f64::from(column.measure(gtk::Orientation::Vertical, width).1);
    }
    let mut height = 0.;
    for child in &labels {
        let label = child.downcast_ref::<gtk::Label>().unwrap();
        if label.text().is_empty() {
            continue;
        }
        let layout = label.layout().copy();
        layout.set_width(if label.wraps() {
            width * gtk::pango::SCALE
        } else {
            -1
        });
        height += super::text_box::line_height(label) * f64::from(layout.line_count());
    }
    height
        + Theme::of(w)
            .unwrap_or_default()
            .dimension("spacing-1-5")
            .unwrap()
            * labels.len().saturating_sub(1) as f64
}
mod imp {
    use super::*;
    #[derive(Default)]
    pub struct Layout {}
    #[glib::object_subclass]
    impl ObjectSubclass for Layout {
        const NAME: &'static str = "DazzOptionCardLayout";
        type Type = super::Layout;
        type ParentType = gtk::LayoutManager;
    }
    impl ObjectImpl for Layout {}
    impl LayoutManagerImpl for Layout {
        fn request_mode(&self, _: &gtk::Widget) -> gtk::SizeRequestMode {
            gtk::SizeRequestMode::HeightForWidth
        }
        fn measure(
            &self,
            w: &gtk::Widget,
            o: gtk::Orientation,
            for_size: i32,
        ) -> (i32, i32, i32, i32) {
            if o == gtk::Orientation::Vertical {
                let desired = body_height(w, for_size).round().max(0.) as i32;
                return (desired, desired, -1, -1);
            }
            let (mut min, mut nat) = (0., 0.);
            for child in children(w) {
                let (a, b, _, _) = child.measure(o, -1);
                let delta = super::super::check_layout::correction(&child);
                min += f64::from(a) + delta;
                nat += f64::from(b) + delta;
            }
            (
                min.round().max(0.) as i32,
                nat.round().max(min.round()).max(0.) as i32,
                -1,
                -1,
            )
        }
        fn allocate(&self, w: &gtk::Widget, width: i32, allocated_height: i32, _: i32) {
            let column = w.downcast_ref::<gtk::CheckButton>().unwrap().child();
            for child in children(w) {
                if Some(&child) == column.as_ref() {
                    let width = width.max(child.measure(gtk::Orientation::Horizontal, -1).0);
                    let height = child.measure(gtk::Orientation::Vertical, width).1;
                    child.allocate(
                        width,
                        height,
                        -1,
                        Some(
                            gtk::gsk::Transform::new().translate(&gtk::graphene::Point::new(
                                0.,
                                (allocated_height - height) as f32 / 2.,
                            )),
                        ),
                    );
                } else {
                    child.allocate(0, 0, -1, None);
                }
            }
        }
    }
}
glib::wrapper! {pub struct Layout(ObjectSubclass<imp::Layout>) @extends gtk::LayoutManager;}
pub(super) fn install(card: &gtk::CheckButton) {
    card.set_layout_manager(Some(glib::Object::new::<Layout>()));
}
