//! The ground: what is behind is blurred, and the blur fades out towards the
//! edge. A window of its own that takes no clicks, larger than what stands on
//! it, so that only the picture inside it changes size.

use super::paint::Palette;
use std::cell::RefCell;
use windows::Foundation::{IPropertyValue, PropertyValue};
use windows::Graphics::Effects::{
    IGraphicsEffect, IGraphicsEffect_Impl, IGraphicsEffectSource, IGraphicsEffectSource_Impl,
};
use windows::System::{DispatcherQueue, DispatcherQueueController};
use windows::UI::Color;
use windows::UI::Composition::Desktop::DesktopWindowTarget;
use windows::UI::Composition::{
    CompositionBrush, CompositionColorGradientStopCollection, CompositionEffectSourceParameter, CompositionMaskBrush,
    CompositionStretch, Compositor, ContainerVisual, SpriteVisual,
};
use windows::Win32::Foundation::{COLORREF, E_BOUNDS, E_NOTIMPL, HWND, RECT};
use windows::Win32::Graphics::Direct2D::Common::D2D1_COMPOSITE_MODE_SOURCE_OVER;
use windows::Win32::Graphics::Direct2D::{
    CLSID_D2D1Composite, CLSID_D2D1Exposure, CLSID_D2D1GaussianBlur, CLSID_D2D1Saturation,
};
use windows::Win32::Graphics::Dwm::{DWMWA_USE_HOSTBACKDROPBRUSH, DwmSetWindowAttribute};
use windows::Win32::System::WinRT::Composition::ICompositorDesktopInterop;
use windows::Win32::System::WinRT::Graphics::Direct2D::{
    GRAPHICS_EFFECT_PROPERTY_MAPPING, IGraphicsEffectD2D1Interop, IGraphicsEffectD2D1Interop_Impl,
};
use windows::Win32::System::WinRT::{
    CreateDispatcherQueueController, DQTAT_COM_NONE, DQTYPE_THREAD_CURRENT, DispatcherQueueOptions,
};
use windows::Win32::UI::WindowsAndMessaging::{
    LWA_ALPHA, SW_HIDE, SW_SHOWNOACTIVATE, SWP_NOACTIVATE, SWP_NOOWNERZORDER, SWP_NOZORDER,
    SetLayeredWindowAttributes, SetWindowPos, ShowWindow,
};
use windows::core::{BOOL, GUID, HSTRING, Interface, PCWSTR, Result, h, implement};
use windows_numerics::{Vector2, Vector3};

/// How far the mist reaches past what stands on it, in points.
pub const EDGE: f32 = 40.0;
/// Nothing shows this close to its own edge, and all of it this far in.
const CLEAR: f32 = 6.0;
const SOLID: f32 = 54.0;
const BLUR: f32 = 26.0;
/// Stops between two colours of the cover.
const GLOW_STEPS: usize = 6;
/// The most light a colour of the cover may give, of white's.
const GLOW_LIGHT: f32 = 0.05;

/// A Direct2D effect the compositor can run: Windows ships the interface only.
#[implement(IGraphicsEffect, IGraphicsEffectSource, IGraphicsEffectD2D1Interop)]
struct Effect {
    id: GUID,
    properties: Vec<IPropertyValue>,
    sources: Vec<IGraphicsEffectSource>,
}

// SAFETY: nothing changes after creation, and the sources are other effects
// or parameters, which the compositor may use from any thread.
unsafe impl Send for Effect {}
// SAFETY: as above.
unsafe impl Sync for Effect {}

impl IGraphicsEffectSource_Impl for Effect_Impl {}

impl IGraphicsEffect_Impl for Effect_Impl {
    fn Name(&self) -> Result<HSTRING> {
        Ok(HSTRING::new())
    }
    fn SetName(&self, _: &HSTRING) -> Result<()> {
        Ok(())
    }
}

impl IGraphicsEffectD2D1Interop_Impl for Effect_Impl {
    fn GetEffectId(&self) -> Result<GUID> {
        Ok(self.id)
    }
    fn GetNamedPropertyMapping(&self, _: &PCWSTR, _: *mut u32, _: *mut GRAPHICS_EFFECT_PROPERTY_MAPPING) -> Result<()> {
        Err(E_NOTIMPL.into())
    }
    fn GetPropertyCount(&self) -> Result<u32> {
        Ok(self.properties.len() as u32)
    }
    fn GetProperty(&self, index: u32) -> Result<IPropertyValue> {
        self.properties.get(index as usize).cloned().ok_or_else(|| E_BOUNDS.into())
    }
    fn GetSource(&self, index: u32) -> Result<IGraphicsEffectSource> {
        self.sources.get(index as usize).cloned().ok_or_else(|| E_BOUNDS.into())
    }
    fn GetSourceCount(&self) -> Result<u32> {
        Ok(self.sources.len() as u32)
    }
}

fn effect(id: GUID, properties: Vec<IPropertyValue>, sources: Vec<IGraphicsEffectSource>) -> Result<IGraphicsEffect> {
    Ok(Effect { id, properties, sources }.into())
}

fn single(value: f32) -> Result<IPropertyValue> {
    PropertyValue::CreateSingle(value)?.cast()
}

fn number(value: u32) -> Result<IPropertyValue> {
    PropertyValue::CreateUInt32(value)?.cast()
}

/// What the mist is made of.
#[derive(Clone, Debug, PartialEq)]
pub struct Matter {
    /// Red, green, blue and how much of it covers the blur, 255 for all.
    pub tint: [u8; 4],
    pub saturation: f32,
    /// In stops: -1 halves the light.
    pub exposure: f32,
    /// The system asked for no transparency.
    pub opaque: bool,
    pub glow: Vec<[u8; 3]>,
    pub scale: f32,
}

/// No brighter than the lines can be read on.
fn dimmed(color: [u8; 3]) -> [u8; 3] {
    let [r, g, b] = color.map(|part| (f32::from(part) / 255.0).powf(2.2));
    let light = 0.2126 * r + 0.7152 * g + 0.0722 * b;
    let keep = (GLOW_LIGHT / light.max(GLOW_LIGHT)).powf(1.0 / 2.2);
    color.map(|part| (f32::from(part) * keep) as u8)
}

impl Matter {
    pub fn new(palette: &Palette, density: f64, opaque: bool, glow: &[[u8; 3]], scale: f32) -> Self {
        let [r, g, b] = if opaque { palette.solid } else { palette.tint };
        let thick = (density.clamp(0.0, 100.0) / crate::DENSITY) as f32;
        let cover = if opaque { 255 } else { (f32::from(palette.cover) * thick).min(244.0) as u8 };
        Self {
            tint: [r, g, b, cover],
            saturation: 1.0 + (palette.saturation - 1.0) * thick.min(1.0),
            exposure: palette.exposure * thick.min(1.0),
            opaque,
            glow: if opaque { Vec::new() } else { glow.iter().copied().map(dimmed).collect() },
            scale,
        }
    }
}

pub struct Mist {
    pub hwnd: HWND,
    compositor: Compositor,
    target: DesktopWindowTarget,
    root: ContainerVisual,
    matter: Option<Matter>,
    /// Everything that is masked by the soft edge, the ground first.
    layers: Vec<(SpriteVisual, CompositionMaskBrush)>,
    size: Vector2,
    shown: bool,
}

thread_local! {
    /// The compositor needs a queue on its thread, and it may serve others.
    static QUEUE: RefCell<Option<DispatcherQueueController>> = const { RefCell::new(None) };
}

fn need_queue() -> Result<()> {
    if DispatcherQueue::GetForCurrentThread().is_ok() {
        return Ok(());
    }
    let options = DispatcherQueueOptions {
        dwSize: size_of::<DispatcherQueueOptions>() as u32,
        threadType: DQTYPE_THREAD_CURRENT,
        apartmentType: DQTAT_COM_NONE,
    };
    // SAFETY: this thread has a message loop and no queue yet.
    let queue = unsafe { CreateDispatcherQueueController(options)? };
    QUEUE.with(|kept| *kept.borrow_mut() = Some(queue));
    Ok(())
}

impl Drop for Mist {
    fn drop(&mut self) {
        let _ = self.target.Close();
    }
}

impl Mist {
    /// Make a mist of `hwnd`, a layered window that lets clicks through.
    pub fn new(hwnd: HWND) -> Result<Self> {
        need_queue()?;
        let compositor = Compositor::new()?;
        let on = BOOL::from(true);
        // SAFETY: a window of this thread; `on` lives through the call.
        let target = unsafe {
            SetLayeredWindowAttributes(hwnd, COLORREF(0), 255, LWA_ALPHA)?;
            DwmSetWindowAttribute(hwnd, DWMWA_USE_HOSTBACKDROPBRUSH, (&raw const on).cast(), size_of::<BOOL>() as u32)?;
            compositor.cast::<ICompositorDesktopInterop>()?.CreateDesktopWindowTarget(hwnd, false)?
        };
        let root = compositor.CreateContainerVisual()?;
        target.SetRoot(&root)?;
        Ok(Self {
            hwnd,
            compositor,
            target,
            root,
            matter: None,
            layers: Vec::new(),
            size: Vector2::default(),
            shown: false,
        })
    }

    /// The blur, tinted: flat, so that one mask fades both.
    fn ground(&self, matter: &Matter) -> Result<CompositionBrush> {
        let c = &self.compositor;
        let [r, g, b, a] = matter.tint;
        let tint = c.CreateColorBrushWithColor(Color { A: a, R: r, G: g, B: b })?;
        if matter.opaque {
            return tint.cast();
        }
        let behind = CompositionEffectSourceParameter::Create(h!("backdrop"))?.cast()?;
        let above = CompositionEffectSourceParameter::Create(h!("tint"))?.cast()?;
        // Balanced, and a hard border so that the edges do not darken.
        let blur = vec![single(BLUR * matter.scale)?, number(1)?, number(1)?];
        let blur = effect(CLSID_D2D1GaussianBlur, blur, vec![behind])?;
        let vivid = effect(CLSID_D2D1Saturation, vec![single(matter.saturation)?], vec![blur.cast()?])?;
        let lit = effect(CLSID_D2D1Exposure, vec![single(matter.exposure)?], vec![vivid.cast()?])?;
        let over = vec![number(D2D1_COMPOSITE_MODE_SOURCE_OVER.0 as u32)?];
        let all = effect(CLSID_D2D1Composite, over, vec![lit.cast()?, above])?;
        let brush = c.CreateEffectFactory(&all)?.CreateBrush()?;
        brush.SetSourceParameter(h!("backdrop"), &c.CreateHostBackdropBrush()?)?;
        brush.SetSourceParameter(h!("tint"), &tint)?;
        brush.cast()
    }

    /// The cover's light in the mist.
    fn glow(&self, colors: &[[u8; 3]]) -> Result<CompositionBrush> {
        let c = &self.compositor;
        let brush = c.CreateLinearGradientBrush()?;
        brush.SetStartPoint(Vector2 { X: 0.0, Y: 0.35 })?;
        brush.SetEndPoint(Vector2 { X: 1.0, Y: 0.65 })?;
        let stops = brush.ColorStops()?;
        // Straight from one colour to the next shows as stripes.
        let steps = (colors.len() - 1) * GLOW_STEPS;
        for step in 0..=steps {
            let (index, t) = ((step / GLOW_STEPS).min(colors.len() - 2), step as f32 / GLOW_STEPS as f32);
            let t = t - index as f32;
            let t = t * t * (3.0 - 2.0 * t);
            let part = |i: usize| (f32::from(colors[index][i]) * (1.0 - t) + f32::from(colors[index + 1][i]) * t) as u8;
            let color = Color { A: 150, R: part(0), G: part(1), B: part(2) };
            stops.Append(&c.CreateColorGradientStopWithOffsetAndColor(step as f32 / steps as f32, color)?)?;
        }
        brush.cast()
    }

    /// White from `SOLID` in, clear at `CLEAR`, for a mist of `size`.
    fn feather(&self, size: Vector2, scale: f32) -> Result<CompositionBrush> {
        let c = &self.compositor;
        let (clear, solid) = (CLEAR * scale, SOLID * scale);
        let fade = solid - clear;
        let stops = |list: CompositionColorGradientStopCollection| -> Result<()> {
            for step in 0..=8 {
                let t = step as f32 / 8.0;
                let alpha = 1.0 - t * t * (3.0 - 2.0 * t);
                let color = Color { A: (alpha * 255.0).round() as u8, R: 255, G: 255, B: 255 };
                list.Append(&c.CreateColorGradientStopWithOffsetAndColor(t, color)?)?;
            }
            Ok(())
        };
        let all = c.CreateContainerVisual()?;
        let add = |x: f32, y: f32, w: f32, h: f32, brush: CompositionBrush| -> Result<()> {
            let part = c.CreateSpriteVisual()?;
            part.SetOffset(Vector3 { X: x, Y: y, Z: 0.0 })?;
            part.SetSize(Vector2 { X: w, Y: h })?;
            part.SetBrush(&brush)?;
            all.Children()?.InsertAtTop(&part)
        };
        let corner = |x: f32, y: f32| -> Result<CompositionBrush> {
            let brush = c.CreateRadialGradientBrush()?;
            brush.SetEllipseCenter(Vector2 { X: x, Y: y })?;
            brush.SetEllipseRadius(Vector2 { X: 1.0, Y: 1.0 })?;
            stops(brush.ColorStops()?)?;
            brush.cast()
        };
        let side = |from: (f32, f32), to: (f32, f32)| -> Result<CompositionBrush> {
            let brush = c.CreateLinearGradientBrush()?;
            brush.SetStartPoint(Vector2 { X: from.0, Y: from.1 })?;
            brush.SetEndPoint(Vector2 { X: to.0, Y: to.1 })?;
            stops(brush.ColorStops()?)?;
            brush.cast()
        };
        let (right, bottom) = (size.X - solid, size.Y - solid);
        let (w, h) = ((right - solid).max(0.0), (bottom - solid).max(0.0));
        add(clear, clear, fade, fade, corner(1.0, 1.0)?)?;
        add(right, clear, fade, fade, corner(0.0, 1.0)?)?;
        add(clear, bottom, fade, fade, corner(1.0, 0.0)?)?;
        add(right, bottom, fade, fade, corner(0.0, 0.0)?)?;
        add(solid, clear, w, fade, side((0.0, 1.0), (0.0, 0.0))?)?;
        add(solid, bottom, w, fade, side((0.0, 0.0), (0.0, 1.0))?)?;
        add(clear, solid, fade, h, side((1.0, 0.0), (0.0, 0.0))?)?;
        add(right, solid, fade, h, side((0.0, 0.0), (1.0, 0.0))?)?;
        let white = Color { A: 255, R: 255, G: 255, B: 255 };
        add(solid, solid, w, h, c.CreateColorBrushWithColor(white)?.cast()?)?;

        // At its real size: a mask that is stretched loses its soft edge.
        let surface = c.CreateVisualSurface()?;
        surface.SetSourceVisual(&all)?;
        surface.SetSourceSize(size)?;
        let brush = c.CreateSurfaceBrushWithSurface(&surface)?;
        brush.SetStretch(CompositionStretch::Fill)?;
        brush.cast()
    }

    pub fn make_of(&mut self, matter: Matter) -> Result<()> {
        if self.matter.as_ref() == Some(&matter) {
            return Ok(());
        }
        let mut brushes = vec![self.ground(&matter)?];
        if matter.glow.len() > 1 {
            brushes.push(self.glow(&matter.glow)?);
        }
        let children = self.root.Children()?;
        children.RemoveAll()?;
        self.layers.clear();
        for source in brushes {
            let mask = self.compositor.CreateMaskBrush()?;
            mask.SetSource(&source)?;
            let sprite = self.compositor.CreateSpriteVisual()?;
            sprite.SetBrush(&mask)?;
            children.InsertAtTop(&sprite)?;
            self.layers.push((sprite, mask));
        }
        self.matter = Some(matter);
        self.size = Vector2::default();
        Ok(())
    }

    /// Where the mist is in its window, edge included, and how much of it
    /// shows.
    pub fn lay(&mut self, x: f32, y: f32, w: f32, h: f32, opacity: f32) -> Result<()> {
        let Some(scale) = self.matter.as_ref().map(|matter| matter.scale) else { return Ok(()) };
        let size = Vector2 { X: w.round(), Y: h.round() };
        if size != self.size {
            let feather = self.feather(size, scale)?;
            for (sprite, mask) in &self.layers {
                mask.SetMask(&feather)?;
                sprite.SetSize(size)?;
            }
            self.size = size;
        }
        for (sprite, _) in &self.layers {
            sprite.SetOffset(Vector3 { X: x.round(), Y: y.round(), Z: 0.0 })?;
            sprite.SetOpacity(opacity)?;
        }
        Ok(())
    }

    /// Put the window at `rect`.
    pub fn place(&self, rect: RECT) {
        let flags = SWP_NOACTIVATE | SWP_NOZORDER | SWP_NOOWNERZORDER;
        // SAFETY: a window of this thread.
        let _ = unsafe {
            SetWindowPos(self.hwnd, None, rect.left, rect.top, rect.right - rect.left, rect.bottom - rect.top, flags)
        };
    }

    pub fn show(&mut self, shown: bool) {
        if self.shown != shown {
            self.shown = shown;
            // SAFETY: a window of this thread.
            let _ = unsafe { ShowWindow(self.hwnd, if shown { SW_SHOWNOACTIVATE } else { SW_HIDE }) };
        }
    }
}
