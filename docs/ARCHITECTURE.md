# Engineering Architecture

## Design

The project separates upstream application development
from independent native release engineering.

No application source modifications were made for
the current release candidate.

## Pipeline

    Pinned upstream source
             |
    Locked dependency resolution
             |
    Native RISC-V compilation
             |
    ELF and ABI verification
             |
    Privacy acceptance
             |
    Frozen executable
             |
    Compatibility and functional regression
             |
    SBOM and license inventory
             |
    TAR.GZ / DEB / OCI packaging
             |
    Security and compliance review
             |
    Manual release approval

## Build environment

The reference build environment uses Ubuntu 24.04,
Rust 1.85.0 and GCC 13.3.0 on physical RISC-V hardware.

Cargo dependencies are resolved using the pinned lockfile.

Compilation uses Cargo locked and offline modes.

Resource-controlled builds use systemd scopes and cgroups.

Cargo offline mode is not a complete network sandbox.

## Artifact strategy

A single accepted executable is used across all
distribution formats.

SHA256 identifies the exact executable.

Packaging must not silently replace or modify
the accepted executable.

## Testing strategy

Test environments are isolated from existing
application data and services.

Compatibility testing uses native GNU/Linux userspaces
and selected QEMU CPU configurations.

Functional testing uses temporary Matrix accounts,
rooms and RocksDB storage.

## Release boundaries

Technical acceptance, security review, source compliance
and public release approval are separate gates.

A technically functional artifact may remain
ineligible for public distribution.
