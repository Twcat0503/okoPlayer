//! Installing a newer version on macOS, which is not done yet: the dialog only
//! links to GitHub there.

use std::path::Path;

/// A verified download made ready to be installed.
pub struct Prepared;

/// Whether this copy of the app can install a newer one itself.
pub fn can_install() -> bool {
    false
}

/// Make the verified download at `file` ready. May take seconds.
pub fn prepare(_file: &Path, _version: &str) -> Result<Prepared, String> {
    Err("not supported".into())
}

/// Start what installs `prepared` once the app has ended.
pub fn restart(_prepared: &Prepared) -> Result<(), String> {
    Err("not supported".into())
}
