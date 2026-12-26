//! What assistive technology hears of the controls. The windows are drawn by
//! hand and never take the keyboard, so nothing would tell of them otherwise.
//! They are told of even while they do not show.

#![allow(non_upper_case_globals, reason = "the names of the system's constants")]

use crate::ID;
use std::sync::{Arc, Mutex};
use windows::Win32::Foundation::{E_INVALIDARG, HWND, LPARAM, LRESULT, RECT, WPARAM};
use windows::Win32::System::Com::SAFEARRAY;
use windows::Win32::System::Ole::{SafeArrayCreateVector, SafeArrayPutElement};
use windows::Win32::System::Variant::{VARIANT, VT_I4};
use windows::Win32::UI::Accessibility::{
    IInvokeProvider, IInvokeProvider_Impl, IRawElementProviderFragment, IRawElementProviderFragment_Impl,
    IRawElementProviderFragmentRoot, IRawElementProviderFragmentRoot_Impl, IRawElementProviderSimple,
    IRawElementProviderSimple_Impl, IToggleProvider, IToggleProvider_Impl, NavigateDirection,
    NavigateDirection_FirstChild, NavigateDirection_LastChild, NavigateDirection_NextSibling,
    NavigateDirection_Parent, NavigateDirection_PreviousSibling, ProviderOptions, ProviderOptions_ServerSideProvider,
    ToggleState, ToggleState_Off, ToggleState_On, UIA_AutomationIdPropertyId, UIA_ButtonControlTypeId,
    UIA_ControlTypePropertyId, UIA_InvokePatternId, UIA_IsControlElementPropertyId, UIA_IsKeyboardFocusablePropertyId,
    UIA_IsOffscreenPropertyId, UIA_NamePropertyId, UIA_PATTERN_ID, UIA_PROPERTY_ID,
    UIA_TogglePatternId, UIA_ToolBarControlTypeId, UiaAppendRuntimeId, UiaHostProviderFromHwnd, UiaRect,
    UiaReturnRawElementProvider, UiaRootObjectId,
};
use windows::core::{Error, IUnknown, IUnknownImpl, Interface, Result, implement};

pub struct Seen {
    pub id: &'static str,
    pub name: String,
    pub on: Option<bool>,
    pub rect: RECT,
    pub hidden: bool,
}

#[derive(Default)]
pub struct All {
    title: String,
    buttons: Vec<Seen>,
}

pub type Shared = Arc<Mutex<All>>;

pub fn tell(shared: &Shared, title: String, buttons: Vec<Seen>) {
    *shared.lock().unwrap_or_else(|e| e.into_inner()) = All { title, buttons };
}

fn read<T>(shared: &Shared, look: impl FnOnce(&All) -> T) -> T {
    look(&shared.lock().unwrap_or_else(|e| e.into_inner()))
}

/// Nothing, which is no failure.
fn none<T>() -> Result<T> {
    Err(Error::empty())
}

/// The lines' window, with the controls in it.
#[implement(IRawElementProviderSimple, IRawElementProviderFragment, IRawElementProviderFragmentRoot)]
struct Root {
    hwnd: HWND,
    shared: Shared,
}

#[implement(IRawElementProviderSimple, IRawElementProviderFragment, IInvokeProvider, IToggleProvider)]
struct Button {
    hwnd: HWND,
    shared: Shared,
    index: usize,
}

impl Root {
    fn button(&self, index: usize) -> Result<IRawElementProviderFragment> {
        if index < read(&self.shared, |all| all.buttons.len()) {
            Ok(Button { hwnd: self.hwnd, shared: self.shared.clone(), index }.into())
        } else {
            none()
        }
    }
}

impl IRawElementProviderSimple_Impl for Root_Impl {
    fn ProviderOptions(&self) -> Result<ProviderOptions> {
        Ok(ProviderOptions_ServerSideProvider)
    }
    fn GetPatternProvider(&self, _: UIA_PATTERN_ID) -> Result<IUnknown> {
        none()
    }
    fn GetPropertyValue(&self, id: UIA_PROPERTY_ID) -> Result<VARIANT> {
        Ok(match id {
            UIA_ControlTypePropertyId => VARIANT::from(UIA_ToolBarControlTypeId.0),
            UIA_NamePropertyId => VARIANT::from(read(&self.shared, |all| all.title.clone()).as_str()),
            _ => VARIANT::default(),
        })
    }
    fn HostRawElementProvider(&self) -> Result<IRawElementProviderSimple> {
        // SAFETY: only wraps the window.
        unsafe { UiaHostProviderFromHwnd(self.hwnd) }
    }
}

impl IRawElementProviderFragment_Impl for Root_Impl {
    fn Navigate(&self, direction: NavigateDirection) -> Result<IRawElementProviderFragment> {
        match direction {
            NavigateDirection_FirstChild => self.button(0),
            NavigateDirection_LastChild => self.button(read(&self.shared, |all| all.buttons.len()).wrapping_sub(1)),
            _ => none(),
        }
    }
    fn GetRuntimeId(&self) -> Result<*mut SAFEARRAY> {
        none()
    }
    fn BoundingRectangle(&self) -> Result<UiaRect> {
        // The window tells its own.
        Ok(UiaRect::default())
    }
    fn GetEmbeddedFragmentRoots(&self) -> Result<*mut SAFEARRAY> {
        none()
    }
    fn SetFocus(&self) -> Result<()> {
        Ok(())
    }
    fn FragmentRoot(&self) -> Result<IRawElementProviderFragmentRoot> {
        Ok(self.to_interface())
    }
}

impl IRawElementProviderFragmentRoot_Impl for Root_Impl {
    fn ElementProviderFromPoint(&self, x: f64, y: f64) -> Result<IRawElementProviderFragment> {
        let at = read(&self.shared, |all| {
            all.buttons.iter().position(|button| {
                let RECT { left, top, right, bottom } = button.rect;
                !button.hidden
                    && x >= f64::from(left)
                    && x < f64::from(right)
                    && y >= f64::from(top)
                    && y < f64::from(bottom)
            })
        });
        at.map_or_else(none, |index| self.button(index))
    }
    fn GetFocus(&self) -> Result<IRawElementProviderFragment> {
        none()
    }
}

impl Button {
    /// The button as it is now, if it is still there.
    fn seen<T>(&self, look: impl FnOnce(&Seen) -> T) -> Result<T> {
        read(&self.shared, |all| all.buttons.get(self.index).map(look)).ok_or_else(|| E_INVALIDARG.into())
    }

    fn root(&self) -> Root {
        Root { hwnd: self.hwnd, shared: self.shared.clone() }
    }

    fn press(&self) -> Result<()> {
        bern::overlay::press(ID, self.seen(|button| button.id)?);
        Ok(())
    }
}

impl IRawElementProviderSimple_Impl for Button_Impl {
    fn ProviderOptions(&self) -> Result<ProviderOptions> {
        Ok(ProviderOptions_ServerSideProvider)
    }
    fn GetPatternProvider(&self, id: UIA_PATTERN_ID) -> Result<IUnknown> {
        let toggles = self.seen(|button| button.on.is_some())?;
        match id {
            UIA_TogglePatternId if toggles => self.to_interface::<IToggleProvider>().cast(),
            UIA_InvokePatternId if !toggles => self.to_interface::<IInvokeProvider>().cast(),
            _ => none(),
        }
    }
    fn GetPropertyValue(&self, id: UIA_PROPERTY_ID) -> Result<VARIANT> {
        self.seen(|button| match id {
            UIA_ControlTypePropertyId => VARIANT::from(UIA_ButtonControlTypeId.0),
            UIA_NamePropertyId => VARIANT::from(button.name.as_str()),
            UIA_AutomationIdPropertyId => VARIANT::from(button.id),
            UIA_IsControlElementPropertyId => VARIANT::from(true),
            UIA_IsKeyboardFocusablePropertyId => VARIANT::from(false),
            UIA_IsOffscreenPropertyId => VARIANT::from(button.hidden),
            _ => VARIANT::default(),
        })
    }
    fn HostRawElementProvider(&self) -> Result<IRawElementProviderSimple> {
        none()
    }
}

impl IRawElementProviderFragment_Impl for Button_Impl {
    fn Navigate(&self, direction: NavigateDirection) -> Result<IRawElementProviderFragment> {
        match direction {
            NavigateDirection_Parent => Ok(self.root().into()),
            NavigateDirection_NextSibling => self.root().button(self.index + 1),
            NavigateDirection_PreviousSibling => self.root().button(self.index.wrapping_sub(1)),
            _ => none(),
        }
    }
    fn GetRuntimeId(&self) -> Result<*mut SAFEARRAY> {
        let ids = [UiaAppendRuntimeId as i32, self.index as i32];
        // SAFETY: a new array of two numbers, which the caller frees.
        unsafe {
            let array = SafeArrayCreateVector(VT_I4, 0, 2);
            for (at, id) in (0_i32..).zip(&ids) {
                SafeArrayPutElement(array, &at, (&raw const *id).cast())?;
            }
            Ok(array)
        }
    }
    fn BoundingRectangle(&self) -> Result<UiaRect> {
        self.seen(|button| UiaRect {
            left: f64::from(button.rect.left),
            top: f64::from(button.rect.top),
            width: f64::from(button.rect.right - button.rect.left),
            height: f64::from(button.rect.bottom - button.rect.top),
        })
    }
    fn GetEmbeddedFragmentRoots(&self) -> Result<*mut SAFEARRAY> {
        none()
    }
    fn SetFocus(&self) -> Result<()> {
        Ok(())
    }
    fn FragmentRoot(&self) -> Result<IRawElementProviderFragmentRoot> {
        Ok(self.root().into())
    }
}

impl IInvokeProvider_Impl for Button_Impl {
    fn Invoke(&self) -> Result<()> {
        self.press()
    }
}

impl IToggleProvider_Impl for Button_Impl {
    fn Toggle(&self) -> Result<()> {
        self.press()
    }
    fn ToggleState(&self) -> Result<ToggleState> {
        Ok(if self.seen(|button| button.on)? == Some(true) { ToggleState_On } else { ToggleState_Off })
    }
}

/// Answer `WM_GETOBJECT`, if it asks for this.
pub fn answer(hwnd: HWND, wparam: WPARAM, lparam: LPARAM, shared: Shared) -> Option<LRESULT> {
    if lparam.0 as i32 != UiaRootObjectId {
        return None;
    }
    let root: IRawElementProviderSimple = Root { hwnd, shared }.into();
    // SAFETY: answers the message this thread is handling.
    Some(unsafe { UiaReturnRawElementProvider(hwnd, wparam, lparam, &root) })
}
