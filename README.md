# Matrix Conduit RISC-V Port by GROTAXE

Independent native RISC-V build and distribution engineering for the Matrix Conduit homeserver.

![Architecture](https://img.shields.io/badge/architecture-riscv64-blue)
![Upstream](https://img.shields.io/badge/upstream-v0.10.17-blue)
![ABI](https://img.shields.io/badge/ABI-LP64D-blue)
![Status](https://img.shields.io/badge/status-technical_preview-orange)

## Overview

Originally established in October 2025, the project focuses on native RISC-V build and distribution engineering for Matrix Conduit.

It provides a documented approach to native compilation, binary validation, packaging and maintenance on 64-bit RISC-V GNU/Linux systems.

The upstream application source and Cargo.lock remain unchanged.

This is an independent distribution project, not a rewritten Matrix implementation or an official upstream release.

## Availability

Distribution version: **v0.10.17-rv64.1**.

| Format | Technical status | Publication status |
|---|---|---|
| TAR.GZ | Validated | Technical Preview; see release assets |
| DEB | Validated | Technical Preview; see release assets |
| OCI | Locally validated | Distribution deferred |
| SPDX SBOM | Schema validated | Technical Preview; see release assets |

Release assets and their availability are listed in [GitHub Releases](https://github.com/GROTAXE/matrix-conduit-riscv64/releases).

## Requirements

- Compatible 64-bit RISC-V processor.
- RV64GC target and LP64D ABI.
- GNU/Linux with a compatible glibc runtime.
- Required symbols: GLIBC_2.38, GLIBCXX_3.4.30 and CXXABI_1.3.11.

Ubuntu 24.04 and Debian 13 are validated reference environments.

Standard Ubuntu 22.04 and Debian 12 userspaces do not provide the required glibc symbol version.

Native MUSL execution is outside the scope of this artifact.

See [Compatibility](COMPATIBILITY.md) and [System Requirements](docs/SYSTEM-REQUIREMENTS.md).

## Quick Start

These instructions apply to the native Technical Preview release assets.

Use an isolated evaluation environment with non-sensitive data.

### Verify downloads

Download the desired native package and SHA256SUMS
from the same GitHub release into one directory.

The consolidated manifest covers all published assets
except the manifest itself.

Confirm that the selected package is reported as OK.
Do not proceed after a verification failure.

```sh
sha256sum -c --ignore-missing SHA256SUMS
```

### TAR.GZ

Run from the directory containing the downloaded archive.

```sh
mkdir -p "$HOME/conduit-preview"

tar -xzf matrix-conduit-0.10.17-linux-riscv64.tar.gz \
    -C "$HOME/conduit-preview" && \
cd "$HOME/conduit-preview/matrix-conduit-0.10.17-linux-riscv64" && \
printf '%s  %s\n' '46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d' ./bin/conduit | sha256sum -c - && \
./bin/conduit --version
```

### Debian package

Use a compatible disposable Debian or Ubuntu environment.
Check for an existing Conduit installation first.

```sh
dpkg-deb -I matrix-conduit-riscv64_0.10.17-1_riscv64.deb
command -v conduit || true
dpkg-query -S /usr/bin/conduit 2>/dev/null || true
```

Do not proceed if an existing installation would be affected.

```sh
sudo apt install ./matrix-conduit-riscv64_0.10.17-1_riscv64.deb
/usr/bin/conduit --version
```

Expected version:

    conduit 0.10.17

Package installation does not automatically configure
or start a homeserver.

See [Installation Guide](docs/INSTALLATION.md).

## Release Identity

| Property | Value |
|---|---|
| Upstream | v0.10.17 |
| Distribution version | v0.10.17-rv64.1 |
| Build date | 2026-11-28 |
| Target | riscv64gc-unknown-linux-gnu |
| ABI | LP64D |
| Binary format | ELF64 PIE |
| Binary size | 55,167,736 bytes |
| Release channel | Technical Preview |

### Executable SHA256

    46b142791c2ba9ce400ae3a0a525cdbc7df4e825f7aaa234c3d213f05175b65d

### ELF Build ID

    73e91e79ffb4ca77e03580db6c912691586f28c9

All validated distribution candidates contain the same executable.

## Native RISC-V Engineering

Reference platform:

- Orange Pi RV2 with Ky X1 SoC.
- Eight RISC-V CPU cores.
- 8 GB RAM.
- Observed operating frequency: 1.6 GHz.
- Ubuntu 24.04.5 LTS.

The executable was compiled natively on physical RISC-V hardware.

Final Cargo compilation time: **3h 06m 43s**.

Build-path privacy required three native compilation iterations.
Residual absolute paths were traced to the canonical Rust sysroot
resolving through symbolic links to a different physical location.

The correction was verified through a controlled diagnostic
experiment before the final release build.

See [Root Cause Analysis](docs/PROJECT-HISTORY.md#root-cause-analysis).

## Engineering Results

- Six successful compatibility smoke checks.
- Fourteen functional checks and one integrity check.
- Authentication, room operations and message exchange verified.
- Server restart and RocksDB persistence verified.
- Seven known private-marker checks passed.
- Three locally validated distribution formats.
- License materials collected for 356 Cargo packages.
- Schema-validated SPDX 2.3 dependency inventory.
- Native build and packaging automation.

Bit-for-bit reproducibility has not been established.

## Compatibility and Limitations

Successful version-execution tests were completed with RVV and selected Zb extensions disabled.

The executable does not declare RVV in its ELF ISA attributes.

These tests do not establish full functional compatibility with every RV64GC processor.

The following were outside the functional validation scope:

- Matrix federation and public TLS operation.
- End-to-end encryption between Matrix clients.
- SQLite backend functionality.
- Production database migration.
- Load and scalability testing.
- Persistent OCI volume operation.

Do not expose this candidate to public federation or untrusted networks.

## Security

Assessment baseline: November 2026.

Known upstream dependency security findings remain unresolved.

The executable includes Zstandard 1.5.6, a version within
the affected range of CVE-2026-124851.

Application-level exploitability has not been established.
No security fix for this advisory is claimed.

Use isolated environments with non-sensitive data.
Do not expose the server to untrusted clients or compressed input.

Successful functional testing does not establish production security readiness.

See [Security Policy](SECURITY.md) and [Security Report](reports/v0.10.17-rv64.1/SECURITY-REPORT.md).

## Documentation

### Getting started

- [System requirements](docs/SYSTEM-REQUIREMENTS.md)
- [Native build guide](docs/BUILD-GUIDE.md)
- [Native build specification](docs/BUILDING.md)
- [Installation](docs/INSTALLATION.md)
- [Container guide](docs/CONTAINER-GUIDE.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Upgrade and rollback](docs/UPGRADE-ROLLBACK.md)
- [Example configuration](config/conduit.example.toml)

### Engineering documentation

- [Project history](docs/PROJECT-HISTORY.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Compatibility](COMPATIBILITY.md)
- [Build report](reports/v0.10.17-rv64.1/BUILD-REPORT.md)
- [Benchmark](reports/v0.10.17-rv64.1/BENCHMARK.md)
- [Compatibility report](reports/v0.10.17-rv64.1/COMPATIBILITY-REPORT.md)
- [Test report](reports/v0.10.17-rv64.1/TEST-REPORT.md)
- [Release notes](reports/v0.10.17-rv64.1/RELEASE-NOTES.md)

### Project information

- [Roadmap](ROADMAP.md)
- [Changelog](CHANGELOG.md)
- [Contributing](CONTRIBUTING.md)

## Repository Structure

    docs/          Technical documentation
    reports/       Release engineering reports
    scripts/       Build, packaging and monitoring automation
    tests/         Functional validation
    config/        Isolated evaluation configuration
    packaging/     Distribution definitions
    .github/       Upstream monitoring workflow

## License

Original GROTAXE scripts, documentation and packaging contributions are licensed under the Apache License, Version 2.0.

See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Upstream Matrix Conduit and third-party components retain their applicable licenses and copyright notices.

## Upstream Attribution

Matrix Conduit is developed by its upstream contributors.

Upstream repository: https://gitlab.com/famedly/conduit

This independent build and distribution initiative is maintained by GROTAXE.

No affiliation with or endorsement by upstream is implied.
