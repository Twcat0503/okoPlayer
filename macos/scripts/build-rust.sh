#!/bin/sh
# Build the vendored Rust engine static library for Xcode's active SDK,
# architecture(s), and configuration. Edit freely.
set -eu

export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

if ! command -v cargo >/dev/null 2>&1; then
    echo "error: cargo not found in PATH ($PATH); install Rust from https://rustup.rs" >&2
    exit 1
fi

PLATFORM="${PLATFORM_NAME:-macosx}"
ARCHS_LIST="${ARCHS:-$(uname -m)}"
CONFIG="${CONFIGURATION:-Debug}"
MANIFEST="$SRCROOT/rust/glue/Cargo.toml"
TARGET_DIR="$SRCROOT/rust/target"
OUT_LIB="${BUILT_PRODUCTS_DIR:?}/libbern_app.a"
OUT_RESP="${BUILT_PRODUCTS_DIR:?}/bern_native_libs.resp"

export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-14.0}"

PROFILE="debug"
CARGO_PROFILE_ARGS=""
if [ "$CONFIG" = "Release" ]; then
    PROFILE="release"
    CARGO_PROFILE_ARGS="--release"
    # Panic messages name their source files; keep the builder's folders out of
    # the app. The separator is the one cargo asks for, so paths may hold spaces.
    SEP="$(printf '\037')"
    CARGO_ENCODED_RUSTFLAGS="--remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=/cargo"
    CARGO_ENCODED_RUSTFLAGS="$CARGO_ENCODED_RUSTFLAGS$SEP--remap-path-prefix=${RUSTUP_HOME:-$HOME/.rustup}=/rustup"
    for repo in "$(cd "$SRCROOT/.." && pwd)" "$(cd "$SRCROOT/.." && pwd -P)"; do
        CARGO_ENCODED_RUSTFLAGS="$CARGO_ENCODED_RUSTFLAGS$SEP--remap-path-prefix=$repo=/okoPlayer"
    done
    export CARGO_ENCODED_RUSTFLAGS
fi

rust_target_for() {
    arch="$1"
    case "$PLATFORM:$arch" in
        macosx:arm64) echo "aarch64-apple-darwin" ;;
        macosx:x86_64) echo "x86_64-apple-darwin" ;;
        iphoneos:arm64) echo "aarch64-apple-ios" ;;
        iphonesimulator:arm64) echo "aarch64-apple-ios-sim" ;;
        iphonesimulator:x86_64) echo "x86_64-apple-ios" ;;
        appletvos:arm64) echo "aarch64-apple-tvos" ;;
        appletvsimulator:arm64) echo "aarch64-apple-tvos-sim" ;;
        appletvsimulator:x86_64) echo "x86_64-apple-tvos" ;;
        watchos:arm64|watchos:arm64_32) echo "aarch64-apple-watchos" ;;
        watchsimulator:arm64) echo "aarch64-apple-watchos-sim" ;;
        watchsimulator:x86_64) echo "x86_64-apple-watchos" ;;
        *)
            echo "error: unsupported Xcode platform/arch combination: $PLATFORM/$arch" >&2
            exit 1
            ;;
    esac
}

LIBS=""
FIRST_RESP=""
cd "$SRCROOT/rust/glue"
for arch in $ARCHS_LIST; do
    RUST_TARGET="$(rust_target_for "$arch")"
    RESP_FILE="$TARGET_DIR/$RUST_TARGET/$PROFILE/libbern_app.native-libs"
    mkdir -p "$(dirname "$RESP_FILE")"
    # shellcheck disable=SC2086
    cargo rustc \
        --manifest-path "$MANIFEST" \
        --lib \
        --target "$RUST_TARGET" \
        --target-dir "$TARGET_DIR" \
        $CARGO_PROFILE_ARGS \
        -- --print "native-static-libs=$RESP_FILE"
    LIBS="$LIBS $TARGET_DIR/$RUST_TARGET/$PROFILE/libbern_app.a"
    if [ -z "$FIRST_RESP" ]; then
        FIRST_RESP="$RESP_FILE"
    fi
done

set -- $LIBS
if [ "$#" -eq 1 ]; then
    cp "$1" "$OUT_LIB"
else
    lipo -create "$@" -output "$OUT_LIB"
fi

if [ -n "$FIRST_RESP" ] && [ -f "$FIRST_RESP" ]; then
    cp "$FIRST_RESP" "$OUT_RESP"
else
    : > "$OUT_RESP"
fi
