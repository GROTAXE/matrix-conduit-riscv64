# Project History

## October 2025 - Proof of Concept

On October 9, 2025, an experimental native compilation of Matrix Conduit was performed on an Orange Pi RV2.

The executable identified itself as Conduit 0.11.0-alpha.

The associated historical source checkout was identified as upstream branch next, commit:

    29aca1748844aa00161bc20553d091bd748bd46b

Git describe: v0.10.4-42-g29aca174.

The exact original compilation command and complete commit-to-binary provenance could not be established.

## November 2026 - Release Engineering

The project evolved into an independent RISC-V build and distribution initiative based on upstream v0.10.17.

Three native release compilations were completed without modifications to the upstream application source or Cargo.lock.

### Build 001 - Initial Validation

The first compilation established a functional RV64GC executable.

Compatibility and functional tests passed.

A privacy audit identified absolute local build paths embedded in allocated ELF read-only data.

### Build 002 - Initial Path Normalization

Rust --remap-path-prefix and C/C++ -ffile-prefix-map were introduced.

Project-specific paths were normalized, but residual private paths remained.

### Root Cause Analysis

The remaining strings were associated with Rust standard-library source locations.

Symbolic-link resolution caused the physical Rust toolchain location to differ from its logical home-directory path.

The original mapping did not cover the canonical Rust sysroot.

The affected strings were found in allocated ELF read-only data rather than ordinary debug metadata.

Removing debug symbols was therefore insufficient to address the observed exposure.

### Controlled Diagnostic Experiment

A minimal Rust program using standard-library data structures was compiled with two normalization configurations.

| Configuration | Hostname matches | Storage-path matches | Sysroot matches |
|---|---:|---:|---:|
| Initial mapping | 7 | 7 | 7 |
| Corrected canonical mapping | 0 | 0 | 0 |

The corrected configuration explicitly normalized the physical Rust sysroot and standard-library source paths.

The program output remained identical between the two diagnostic builds.

The experiment verified the proposed correction before another complete application compilation.

No installed toolchain or filesystem links required modification.

### Build 003 - Final Release Candidate

The application was rebuilt using the verified normalization configuration.

All seven defined private-marker checks passed.

Compatibility and functional regression tests were repeated successfully.

The final executable was frozen and identified by SHA256.

Builds 001 and 002 are not distributed.

See [Native Build Specification](BUILDING.md).

## Distribution Engineering

The validated executable was packaged in TAR.GZ, DEB and OCI formats.

Build automation, dependency inventories, an SPDX SBOM, third-party license materials and security assessment records were prepared.

Technical acceptance and public distribution approval are separate stages.
