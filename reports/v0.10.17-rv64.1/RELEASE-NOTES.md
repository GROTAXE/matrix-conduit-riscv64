# Release Notes

## v0.10.17-rv64.1

Independent Matrix Conduit RISC-V64 Technical Preview.

Upstream: Matrix Conduit v0.10.17.

## Highlights

- Native RV64GC GNU/Linux executable compiled on Orange Pi RV2.
- LP64D ABI and ELF64 PIE.
- Compiler-level build-path privacy normalization.
- Six successful compatibility smoke checks.
- Fourteen functional checks and one integrity check.
- Verified server restart and RocksDB persistence.
- TAR.GZ and Debian package formats.
- SPDX 2.3 dependency inventory.
- Third-party license materials and source-availability information.

## Executable Identity

SHA256:

    46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d

## Release Assets

- matrix-conduit-0.10.17-linux-riscv64.tar.gz
- matrix-conduit-riscv64_0.10.17-1_riscv64.deb
- SBOM.spdx.json
- SHA256SUMS

Download availability is determined by the actual GitHub release assets.

## Security Notice

This release is a Technical Preview for isolated evaluation
with non-sensitive data.

Known upstream dependency security findings remain unresolved.

The embedded Zstandard 1.5.6 version is within the affected
range of CVE-2026-124851. Application-level exploitability
has not been established.

No remediation of this advisory is claimed.

Do not use the release in production, on untrusted networks
or for processing untrusted data.

Federation, public TLS, E2EE, SQLite and production database
migration were outside the functional validation scope.

See the repository SECURITY.md and Security Report.

## OCI

An OCI image was built and locally validated.

The prebuilt image is not distributed in this release.

The public Dockerfile and container documentation remain
available for independent technical evaluation.

## Reproducibility

The upstream source commit, dependency lockfile and Rust
toolchain are pinned.

Bit-for-bit reproducibility has not been established.

The generalized build script passed planning and syntax
checks. Its final full-build mode has not been separately
executed end to end.

## Attribution

Independent build and distribution engineering by GROTAXE.

Original Matrix Conduit authorship remains with its
upstream contributors.
