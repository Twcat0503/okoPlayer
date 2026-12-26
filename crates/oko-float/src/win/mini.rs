//! The three sizes of the mini window. Bern moves it and tells when an edge
//! is dragged; it only ever rests in one of the three.

use crate::MiniSize;
use windows::Win32::Foundation::RECT;
use windows::Win32::UI::WindowsAndMessaging::{HTBOTTOM, HTLEFT, HTRIGHT, HTTOP};

/// In pixels, on a screen of this scale.
pub fn pixels(size: MiniSize, scale: f32) -> (i32, i32) {
    let (w, h) = size.points();
    ((w * scale).round() as i32, (h * scale).round() as i32)
}

/// Which of the sizes a window of `rect` has, or is nearest to.
fn size_of(rect: &RECT, scale: f32) -> MiniSize {
    by_height((rect.bottom - rect.top) as f32 / scale)
}

fn by_height(points: f32) -> MiniSize {
    match points {
        ..108.0 => MiniSize::Small,
        ..288.0 => MiniSize::Medium,
        _ => MiniSize::Large,
    }
}

/// The large one is narrower than the medium one, so it depends on `was`
/// which of them a width means.
fn by_width(points: f32, was: MiniSize) -> MiniSize {
    match (was, points) {
        (MiniSize::Large, ..272.0) => MiniSize::Small,
        (MiniSize::Large, ..304.0) => MiniSize::Large,
        (_, ..288.0) => MiniSize::Small,
        _ => MiniSize::Medium,
    }
}

/// The size an edge that was dragged by `(x, y)` pixels since the window was
/// at `start` asks for, and where the window is with it: the other edges stay.
pub fn dragged(start: &RECT, edge: u32, (x, y): (i32, i32), scale: f32) -> (MiniSize, RECT) {
    let was = size_of(start, scale);
    let (w, h) = (start.right - start.left, start.bottom - start.top);
    let size = match edge {
        HTLEFT => by_width((w - x) as f32 / scale, was),
        HTRIGHT => by_width((w + x) as f32 / scale, was),
        HTTOP => by_height((h - y) as f32 / scale),
        HTBOTTOM => by_height((h + y) as f32 / scale),
        _ => was,
    };
    let (w, h) = pixels(size, scale);
    let left = if edge == HTLEFT { start.right - w } else { start.left };
    let top = if edge == HTTOP { start.bottom - h } else { start.top };
    (size, RECT { left, top, right: left + w, bottom: top + h })
}

/// Where a window at `rect` is with another size: the corner nearest to one
/// of the screen's stays.
pub fn resized(rect: &RECT, (w, h): (i32, i32), work: &RECT) -> RECT {
    let far = |from: i32, to: i32, low: i32, high: i32| from - low > high - to;
    let left = if far(rect.left, rect.right, work.left, work.right) { rect.right - w } else { rect.left };
    let top = if far(rect.top, rect.bottom, work.top, work.bottom) { rect.bottom - h } else { rect.top };
    whole(&RECT { left, top, right: left + w, bottom: top + h }, work)
}

/// `rect` moved so that all of it is on the screen.
pub fn whole(rect: &RECT, work: &RECT) -> RECT {
    let (w, h) = (rect.right - rect.left, rect.bottom - rect.top);
    let left = rect.left.min(work.right - w).max(work.left);
    let top = rect.top.min(work.bottom - h).max(work.top);
    RECT { left, top, right: left + w, bottom: top + h }
}

#[cfg(test)]
mod tests {
    use super::*;

    const WORK: RECT = RECT { left: 0, top: 0, right: 1920, bottom: 1032 };

    fn at(left: i32, top: i32, size: MiniSize) -> RECT {
        let (w, h) = pixels(size, 1.0);
        RECT { left, top, right: left + w, bottom: top + h }
    }

    #[test]
    fn an_edge_goes_from_one_size_to_the_next_and_the_others_stay() {
        let medium = at(1000, 500, MiniSize::Medium);
        assert_eq!(dragged(&medium, HTRIGHT, (-20, 0), 1.0), (MiniSize::Medium, medium));
        assert_eq!(dragged(&medium, HTLEFT, (60, 0), 1.0), (MiniSize::Small, at(1064, 500, MiniSize::Small)));
        assert_eq!(dragged(&medium, HTBOTTOM, (0, 200), 1.0), (MiniSize::Large, at(1000, 500, MiniSize::Large)));
        assert_eq!(dragged(&medium, HTTOP, (0, 60), 1.0), (MiniSize::Small, at(1000, 572, MiniSize::Small)));
        let large = at(1000, 100, MiniSize::Large);
        assert_eq!(dragged(&large, HTRIGHT, (10, 0), 1.0).0, MiniSize::Large);
        assert_eq!(dragged(&large, HTRIGHT, (20, 0), 1.0).0, MiniSize::Medium);
        assert_eq!(dragged(&large, HTRIGHT, (-20, 0), 1.0).0, MiniSize::Small);
        assert_eq!(dragged(&large, HTTOP, (0, 400), 1.0), (MiniSize::Small, at(1000, 460, MiniSize::Small)));
    }

    #[test]
    fn another_size_keeps_to_its_corner_and_stays_on_the_screen() {
        let corner = at(1584, 872, MiniSize::Medium);
        let large = resized(&corner, pixels(MiniSize::Large, 1.0), &WORK);
        assert_eq!((large.right, large.bottom), (corner.right, corner.bottom));
        let top = at(16, 16, MiniSize::Medium);
        let small = resized(&top, pixels(MiniSize::Small, 1.0), &WORK);
        assert_eq!((small.left, small.top), (16, 16));
        let low = at(300, 1000, MiniSize::Small);
        assert_eq!(whole(&low, &WORK).bottom, WORK.bottom);
    }
}
