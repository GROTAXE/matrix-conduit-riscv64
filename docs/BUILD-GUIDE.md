# Native Build Guide

Read [System Requirements](SYSTEM-REQUIREMENTS.md) and [Native Build Specification](BUILDING.md).

Native compilation requires a compatible Rust toolchain, Git, C/C++ build tools, Clang/libclang, CMake, pkg-config and standard build utilities.

The reference Rust version is 1.85.0.

Inspect the build script and check available memory and storage.

From the repository root:

```sh
bash -n scripts/build-native.sh
bash scripts/build-native.sh --plan
```

Planning mode does not start compilation.

To explicitly start the native build:

```sh
bash scripts/build-native.sh --build
```

Use a dedicated workspace, separate from application data.

The reference compilation used four Cargo jobs and external systemd resource controls.

After compilation, inspect the resulting executable with file, readelf and sha256sum, and verify its version.

Do not distribute locally produced artifacts without independent acceptance checks.

The updated public script has passed syntax and planning checks, but its complete final build mode has not been separately exercised.
