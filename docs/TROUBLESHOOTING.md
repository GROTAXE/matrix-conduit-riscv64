# Troubleshooting

## Executable Format Error

Check the host architecture with uname -m and inspect the executable with file and readelf.

The release targets 64-bit RISC-V GNU/Linux.

## Missing Runtime Symbols

Check the glibc and libstdc++ versions.

Use a compatible distribution-provided runtime.

Do not replace system glibc manually.

## Build Memory or Storage Exhaustion

Review free memory, disk space and cgroup memory events.

Reduce Cargo parallelism where necessary.

## Private Build Paths

Inspect executable strings locally.

Allocated ELF read-only data may contain absolute source paths.

Resolve the canonical Rust sysroot and review the compiler mappings in [Native Build Specification](BUILDING.md).

Do not publish unfiltered diagnostic output.

## Missing Debian Documentation

Minimal Debian images may exclude documentation during package installation.

See [Installation](INSTALLATION.md).

## Container Permission Errors

The OCI image runs as UID/GID 65534.

Check mounted configuration readability and database directory ownership.

Do not enable privileged execution as a workaround.

## Database or Port Conflicts

Use isolated test data and a separate network namespace.

Do not point a test instance at an existing production database.

Sanitize credentials and infrastructure details before reporting issues.
