# System Requirements

## Runtime

- 64-bit RISC-V GNU/Linux.
- Compatible RV64GC processor.
- LP64D ABI.
- GLIBC_2.38.
- GLIBCXX_3.4.30.
- CXXABI_1.3.11.

The reference platform is Orange Pi RV2 with 8 GB RAM and Ubuntu 24.04.5 LTS.

See [Compatibility](../COMPATIBILITY.md).

## Build Resources

The reference build used four Cargo jobs on an SSD-backed workspace.

Recommended starting resources:

- 8 GB RAM.
- At least 10 GiB of available workspace storage.
- Reliable cooling and power supply.

These are planning recommendations, not validated minimum requirements.

## Runtime Resources

An isolated smoke test succeeded under a 1 GiB memory limit with two CPUs and a 512 MiB temporary filesystem.

This does not establish production sizing requirements.

Do not replace system glibc manually to force binary compatibility.
