# Native Build Specification

## Source Identity

- Upstream: v0.10.17.
- Commit: d6e667a25ba40ed708b2de24ef3980609506d80a.
- Cargo.lock SHA256: e6ce79f21822e7f7d5b544f7ad406e55a5eb368e3be8311b1e7524c9496e7d59.
- Rust and Cargo: 1.85.0.
- GCC/G++: 13.3.0.
- LLVM: 19.1.7.
- Target: riscv64gc-unknown-linux-gnu.

## Source Verification

From the pinned upstream checkout:

```sh
test "$(git rev-parse HEAD)" = \
    d6e667a25ba40ed708b2de24ef3980609506d80a

test -z "$(git status --porcelain)"

printf '%s  Cargo.lock\n' \
    e6ce79f21822e7f7d5b544f7ad406e55a5eb368e3be8311b1e7524c9496e7d59 |
    sha256sum -c -
```

## Compiler Path Normalization

Set BUILD_ROOT to the dedicated build workspace before using this reference example.

```bash
BUILD_ROOT="$(realpath "${BUILD_ROOT:?Set BUILD_ROOT first}")"

SYSROOT="$(realpath "$(rustup run 1.85.0 rustc --print sysroot)")"

RUST_COMMIT="$(rustup run 1.85.0 rustc -vV |
    awk '/^commit-hash:/ {print $2}')"

export RUSTFLAGS="--remap-path-prefix=$HOME=/build/home"
RUSTFLAGS+=" --remap-path-prefix=$BUILD_ROOT=/build/conduit"
RUSTFLAGS+=" --remap-path-prefix=$SYSROOT=/build/rust-toolchain"
RUSTFLAGS+=" --remap-path-prefix=$SYSROOT/lib/rustlib/src/rust=/rustc/$RUST_COMMIT"

export CFLAGS="-ffile-prefix-map=$HOME=/build/home"
CFLAGS+=" -ffile-prefix-map=$BUILD_ROOT=/build/conduit"

export CXXFLAGS="$CFLAGS"
```

Reference Rust compiler commit:

    4d91de4e48198da2e33413efdcd9cd2cc0c46688

Use simple build paths without whitespace or equals signs.

Logical and physical filesystem paths must both be considered.

Rust mappings are ordered from general to specific.
The last matching Rust path mapping takes precedence.

The reference release workspace did not overlap the home
directory. The generalized order accommodates workspaces
located within the home directory.

The generalized build script may use additional workspace mappings.

## Native Compilation

Dependencies were fetched before offline compilation.

With the verified source, dedicated Cargo cache and target directory:

```sh
rustup run 1.85.0 cargo build \
    --release \
    --locked \
    --offline \
    --target riscv64gc-unknown-linux-gnu \
    --jobs 4
```

Cargo offline mode is not a complete network sandbox.

## Reference Resource Policy

| Setting | Value |
|---|---|
| Cargo jobs | 4 |
| CPUQuota | 600% |
| MemoryHigh | 3584 MiB |
| MemoryMax | 4608 MiB |
| MemorySwapMax | 1536 MiB |
| Nice | 5 |

The reference builds used systemd scopes and cgroups.

CPUQuota is a processor-time quota, not CPU affinity.

Resource policies are not automatically enforced by the standalone Cargo command.

The generalized build script passed syntax and planning checks. Its complete final revision has not been independently re-executed.

## Release Acceptance

New builds require independent privacy, compatibility, functional, security and integrity checks.

Pinned inputs do not establish bit-for-bit reproducibility.

See [Build Report](../reports/v0.10.17-rv64.1/BUILD-REPORT.md).
