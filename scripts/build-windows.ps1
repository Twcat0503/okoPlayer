# Builds the Windows app with the patched Bern build tool.
#
# Bern's WinUI 3 runtime resolves some theme colors against the system theme
# instead of the window's. The fixes are in patches/*.patch; everything this
# script makes stays under target/.
#
#   powershell -ExecutionPolicy Bypass -File scripts\build-windows.ps1
#
# With -Package it makes the installer and the portable zip in target\bern\dist.

param([switch]$Package)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'target\bern-src'
$tool = Join-Path $root 'target\bern-cli'

function Invoke-Native {
    param([string]$File, [string[]]$Arguments)
    & $File @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$File failed with exit code $LASTEXITCODE" }
}

$manifest = Get-Content (Join-Path $root 'Cargo.toml') -Raw
if ($manifest -notmatch 'bern = \{ git = "([^"]+)", rev = "([0-9a-f]{40})"') { throw 'Bern is not pinned in Cargo.toml' }
$url = $Matches[1]
$rev = $Matches[2]

if (-not (Test-Path (Join-Path $source '.git'))) {
    Invoke-Native git @('init', '--quiet', $source)
    Invoke-Native git @('-C', $source, 'config', 'core.autocrlf', 'false')
    Invoke-Native git @('-C', $source, 'remote', 'add', 'origin', $url)
}

$changed = & git -C $source status --porcelain
$head = & git -C $source rev-parse --verify --quiet HEAD
if ($head -ne $rev) {
    if ($changed) { throw "$source has changes; remove the folder to fetch Bern again" }
    Invoke-Native git @('-C', $source, 'fetch', '--quiet', '--depth', '1', 'origin', $rev)
    Invoke-Native git @('-C', $source, 'checkout', '--quiet', '--detach', $rev)
}

foreach ($patch in Get-ChildItem (Join-Path $root 'patches') -Filter *.patch) {
    # A patch that comes off cleanly is already applied.
    & git -C $source apply --quiet --reverse --check $patch.FullName
    if ($LASTEXITCODE -ne 0) { Invoke-Native git @('-C', $source, 'apply', $patch.FullName) }
}

$rustFlags = $env:CARGO_ENCODED_RUSTFLAGS
$linkFlags = $env:_LINK_
Push-Location $root
try {
    Invoke-Native cargo @('build', '--release', '--locked', '--manifest-path', (Join-Path $source 'Cargo.toml'), '-p', 'bern-cli', '--target-dir', $tool)
    # Panic messages and debug records name source files by their full path,
    # which would put the builder's user name into the programs.
    $cargoHome = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { Join-Path $env:USERPROFILE '.cargo' }
    $env:CARGO_ENCODED_RUSTFLAGS = @("--remap-path-prefix=$cargoHome=cargo", "--remap-path-prefix=$root=okoPlayer") -join [char]0x1f
    $env:_LINK_ = '/PDBALTPATH:%_PDB%'
    $command = if ($Package) { @('package', '--target', 'windows') } else { @('build', '--target', 'windows', '--release') }
    Invoke-Native (Join-Path $tool 'release\bern.exe') $command
} finally {
    $env:CARGO_ENCODED_RUSTFLAGS = $rustFlags
    $env:_LINK_ = $linkFlags
    Pop-Location
}
