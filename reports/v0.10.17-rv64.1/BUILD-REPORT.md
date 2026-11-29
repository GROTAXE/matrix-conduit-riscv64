# Native Build Report

Release: v0.10.17-rv64.1
Upstream: v0.10.17
Final build: 003

## Source identity

Upstream commit:

d6e667a25ba40ed708b2de24ef3980609506d80a

Cargo.lock SHA256:

e6ce79f21822e7f7d5b544f7ad406e55a5eb368e3be8311b1e7524c9496e7d59

The upstream source and Cargo.lock remained unchanged.

## Reference environment

| Property | Value |
|---|---|
| Board | Orange Pi RV2 |
| Memory | 8 GB |
| CPU | 8-core RISC-V |
| Observed operating frequency | 1.6 GHz |
| OS | Ubuntu 24.04.5 LTS |
| Kernel | 6.6.63-ky |
| Rust | 1.85.0 |
| Cargo | 1.85.0 |
| LLVM | 19.1.7 |
| GCC | 13.3.0 |
| Target | riscv64gc-unknown-linux-gnu |
| Cargo jobs | 4 |

## Release Build

| Property | Result |
|---|---|
| Build identifier | 003 |
| Build date | 2026-11-28 |
| Cargo duration | 186m 43s |
| Cargo jobs | 4 |
| Compilation | PASS |
| Known private-marker validation | 7/7 PASS |
| Compatibility validation | 6/6 PASS |
| Functional and integrity validation | 15/15 PASS |

## Build Privacy and Path Normalization

The release build incorporates compiler-level path normalization for Rust and native C/C++ code, including the canonical Rust sysroot.

The procedure was refined through binary analysis and controlled diagnostic experiments.

See [Native Build Specification](../../docs/BUILDING.md) and [Project History](../../docs/PROJECT-HISTORY.md).

Private-marker validation does not constitute an exhaustive secret-scanning audit.

## Accepted executable

Size: 55,167,736 bytes.

SHA256:

46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d

ELF Build ID:

73e91e79ffb4ca77e03580db6c912691586f28c9

The executable is dynamically linked, position-independent
and uses the LP64D ABI.

Full RELRO and a non-executable stack were observed.

All seven known private-marker checks passed.

Bit-for-bit reproducibility has not been established.
