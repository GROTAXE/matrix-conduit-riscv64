#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

UPSTREAM="https://gitlab.com/famedly/conduit.git"
VERSION="$(cat "$ROOT/UPSTREAM_VERSION")"
COMMIT="$(cat "$ROOT/UPSTREAM_COMMIT")"
LOCK_HASH="$(cat "$ROOT/UPSTREAM_LOCK_SHA256")"
RUST="$(cat "$ROOT/RUST_VERSION")"

TARGET="riscv64gc-unknown-linux-gnu"
JOBS="${JOBS:-4}"

MODE="${1:---plan}"
WORK="${2:-$HOME/conduit-riscv64-build/$VERSION}"

case "$MODE" in
    --plan|--build) ;;
    *)
        echo "Usage: $0 [--plan|--build] [workspace]"
        exit 1
        ;;
esac

[[ "$WORK" = /* ]] || {
    echo "ERROR: Workspace must be an absolute path"
    exit 1
}

[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || {
    echo "ERROR: Invalid JOBS value"
    exit 1
}

SOURCE="$WORK/source"
BIN="$WORK/target/$TARGET/release/conduit"

echo "========== BUILD PLAN =========="
echo "Mode: $MODE"
echo "Version: $VERSION"
echo "Commit: $COMMIT"
echo "Cargo.lock SHA256: $LOCK_HASH"
echo "Rust: $RUST"
echo "Target: $TARGET"
echo "Jobs: $JOBS"
echo "Workspace: $WORK"
echo "Artifact: $BIN"

echo "========== HOST VALIDATION =========="

test "$(uname -m)" = riscv64 || {
    echo "ERROR: Native riscv64 host required"
    exit 1
}

for TOOL in git rustup gcc g++ make \
    cmake pkg-config sha256sum readelf file
do
    command -v "$TOOL" >/dev/null || {
        echo "ERROR: Missing tool: $TOOL"
        exit 1
    }
    echo "$TOOL: AVAILABLE"
done

rustup run "$RUST" rustc -vV
rustup run "$RUST" cargo --version
gcc --version | sed -n '1p'
getconf GNU_LIBC_VERSION

if [[ "$MODE" = "--plan" ]]; then
    echo "RESULT: PLAN VALIDATION PASSED"
    echo "No compilation performed."
    exit 0
fi

echo "========== WORKSPACE PREPARATION =========="

mkdir -p "$WORK"/{cargo-home,target,tmp,logs}

export RUSTUP_HOME="${RUSTUP_HOME:-$HOME/.rustup}"
export CARGO_HOME="$WORK/cargo-home"
export CARGO_TARGET_DIR="$WORK/target"
export TMPDIR="$WORK/tmp"

unset RUSTFLAGS CARGO_ENCODED_RUSTFLAGS
unset RUSTC_WRAPPER RUSTC_WORKSPACE_WRAPPER

# Normalize build paths and Rust standard-library locations.
# The toolchain may be installed through symbolic links.

SYSROOT="$(realpath "$(rustup run "$RUST" rustc --print sysroot)")"

RUST_COMMIT="$(
    rustup run "$RUST" rustc -vV |
    awk '/^commit-hash:/ {print $2}'
)"

WORK_REAL="$(realpath "$WORK")"
HOME_REAL="$(realpath "$HOME")"
REPO_REAL="$(realpath "$ROOT")"

for PATH_VALUE in "$WORK_REAL" "$HOME_REAL" "$REPO_REAL" "$SYSROOT"; do
    if [[ "$PATH_VALUE" =~ [[:space:]] || "$PATH_VALUE" == *"="* ]]; then
        echo "ERROR: Unsupported character in build path"
        exit 1
    fi
done

export RUSTFLAGS="--remap-path-prefix=$HOME_REAL=/build/home --remap-path-prefix=$REPO_REAL=/build/repository --remap-path-prefix=$WORK_REAL=/build/conduit --remap-path-prefix=$SYSROOT=/build/rust-toolchain --remap-path-prefix=$SYSROOT/lib/rustlib/src/rust=/rustc/$RUST_COMMIT"

export CFLAGS="-ffile-prefix-map=$HOME_REAL=/build/home -ffile-prefix-map=$REPO_REAL=/build/repository -ffile-prefix-map=$WORK_REAL=/build/conduit"

export CXXFLAGS="$CFLAGS"

echo "Path normalization: ENABLED"


if [[ ! -e "$SOURCE" ]]; then
    git clone --depth 1 --branch "$VERSION" \
        "$UPSTREAM" "$SOURCE"
fi

cd "$SOURCE"

echo "========== SOURCE INTEGRITY =========="

test "$(git rev-parse HEAD)" = "$COMMIT"
test -z "$(git status --porcelain)"

printf '%s  Cargo.lock\n' "$LOCK_HASH" |
    sha256sum -c -

echo "========== DEPENDENCY FETCH =========="

rustup run "$RUST" cargo fetch \
    --locked \
    --target "$TARGET"

echo "========== RELEASE COMPILATION =========="

STAMP="$(date +%Y%m%d-%H%M%S)"

{
    time nice -n 5 rustup run "$RUST" cargo build \
        --release \
        --locked \
        --offline \
        --target "$TARGET" \
        --jobs "$JOBS"
} 2>&1 | tee "$WORK/logs/build-$STAMP.log"

echo "========== ARTIFACT VALIDATION =========="

test -x "$BIN"

file "$BIN"
sha256sum "$BIN"
"$BIN" --version

readelf -h "$BIN"
readelf -A "$BIN"
readelf -d "$BIN"

printf '%s  Cargo.lock\n' "$LOCK_HASH" |
    sha256sum -c -

test -z "$(git status --porcelain)"

echo "RESULT: BUILD COMPLETE"
