//! The window of a twig, which runs from one card to another.

use super::paint::{Painter, Palette};
use super::{mist_proc, put, window};
use windows::Win32::Foundation::{HWND, RECT};
use windows::Win32::UI::WindowsAndMessaging::{SW_HIDE, SW_SHOWNOACTIVATE, ShowWindow, WS_EX_TRANSPARENT};
use windows::core::{Result, w};

pub struct TwigWindow {
    hwnd: HWND,
    /// What it shows: from where to where, and in what.
    grown: Option<(RECT, RECT, Palette)>,
}

impl TwigWindow {
    pub fn new(owner: Option<HWND>) -> Result<Self> {
        Ok(Self { hwnd: window(w!("OkoTwig"), mist_proc, WS_EX_TRANSPARENT, owner)?, grown: None })
    }

    /// Lay the twig between two cards, or take it away.
    pub fn grow(&mut self, painter: &Painter, next: Option<(RECT, RECT, Palette)>, scale: f32) {
        if next == self.grown {
            return;
        }
        let laid = next.as_ref().and_then(|(from, to, palette)| {
            painter
                .twig(from, to, palette, scale)
                .inspect_err(|error| bern::logs::warn!("floating: drawing the twig failed: {error}"))
                .ok()?
        });
        if let Some((sheet, at)) = &laid {
            put(self.hwnd, sheet, *at, 1.0);
        }
        // SAFETY: a window of this thread.
        let _ = unsafe { ShowWindow(self.hwnd, if laid.is_some() { SW_SHOWNOACTIVATE } else { SW_HIDE }) };
        self.grown = next;
    }
}
