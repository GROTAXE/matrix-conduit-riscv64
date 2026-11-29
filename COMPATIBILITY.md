# Compatibility

## Binary target

- Architecture: 64-bit RISC-V.
- Target: riscv64gc-unknown-linux-gnu.
- ABI: LP64D.
- Executable format: ELF64 little-endian PIE.
- Dynamic GNU/Linux runtime.

## Validated environments

| Environment | Result | Validation scope |
|---|---|---|
| Ubuntu 24.04.5 LTS | PASS | Native execution |
| Debian 13.7 Trixie | PASS | Container userspace |
| Debian Forky/Sid | PASS | Container userspace |
| QEMU rv64 | PASS | Version execution |
| QEMU rv64 without V and selected Zb extensions | PASS | Version execution |
| QEMU sifive-u54 | PASS | Version execution |

The physical reference platform is Orange Pi RV2 with 8 GB RAM.

## Runtime requirements

Required symbol versions:

- GLIBC_2.38
- GLIBCXX_3.4.30
- CXXABI_1.3.11

Required shared objects:

- libstdc++.so.6
- libgcc_s.so.1
- libm.so.6
- libc.so.6
- ld-linux-riscv64-lp64d.so.1

## Limitations

Other physical RISC-V boards have not been independently tested.

Container tests share the host kernel and physical CPU.

QEMU version checks do not exercise all executable code paths.

The ELF ABI note is not a validated minimum kernel requirement.

Standard Debian 12 and Ubuntu 22.04 userspaces do not
provide the required glibc symbol version.

Direct execution on MUSL-based systems is not supported
by this GNU-linked artifact.

RV32, ARM and x86 targets are outside the release scope.
