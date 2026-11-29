# Compatibility Validation Report

Release: v0.10.17-rv64.1
Binary: Build 003

## ELF characteristics

- ELF64 little-endian.
- RISC-V machine type.
- Position-independent executable.
- RVC and double-float ABI.
- LP64D.
- Stack alignment: 16 bytes.
- Dynamic GNU/Linux runtime.

Declared ISA attributes:

rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zifencei2p0_zmmul1p0

## Regression results

| ID | Environment | Result |
|---|---|---|
| CP-01 | Ubuntu 24.04.5 native | PASS |
| CP-02 | Debian 13.7 container | PASS |
| CP-03 | Debian Forky/Sid container | PASS |
| CP-04 | QEMU rv64 | PASS |
| CP-05 | QEMU rv64 without V/Zba/Zbb/Zbc/Zbs | PASS |
| CP-06 | QEMU sifive-u54 | PASS |

Six of six listed smoke checks passed.

Container userspace validation included executable
identity, dynamic library resolution and version execution.

QEMU checks exercised version execution.

The binary was not functionally tested on separate
physical RISC-V CPU implementations.

See ../../COMPATIBILITY.md for runtime requirements.
