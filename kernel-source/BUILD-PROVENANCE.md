# Kernel build provenance (v1.1.0)

The original WSL checkout was inspected on 2026-12-19.

- Upstream: https://github.com/raspberry-vanilla/android_kernel_brcm_rpi
- Exact commit: [6a08ef0fe6e13a095a6f8af335c94d19331232f2](https://github.com/raspberry-vanilla/android_kernel_brcm_rpi/commit/6a08ef0fe6e13a095a6f8af335c94d19331232f2)
- Git working tree: clean, as reported by `git status --short`.
- Kernel release: `6.18.62-g6a08ef0fe6e1-v8`.
- Recovered original build configuration: [kernel-v1.1.0.config](kernel-v1.1.0.config).
- SHA-256 of the configuration: `d30c0ae7ef4894dc290149792e83617e8db221275738cd5f0424bf7227d86a16`.
- Architecture: arm64.
- Compiler: Android Clang 22.0.2 (r596125, build 15682573), LLVM commit `de03d430485c884861198b25459851f429cbdbad`; Rust compiler 1.91.1.

The configuration enables the USB Bluetooth driver, Intel and Realtek helper modules, and Broadcom/Realtek support. It also enables module symbol versions and GENDWARFKSYMS. Do not use a generic Raspberry Pi Linux kernel configuration or change the device's running kernel to install these modules.

## Historical build commands

These are the build invocations recovered from the original build workflow. Exact toolchain paths still need documentation. On 2026-12-19, SHA-256 checksums of all three original WSL build outputs were confirmed byte-for-byte identical to the drivers recovered from the installed module.

```bash
BASE="$HOME/lineage24-bluetooth"
NEW="$BASE/build-v1.1.0"
cd "$BASE/kernel"
# The Android LLVM/Rust toolchains and kernel build tools must be on PATH.
# LIBCLANG_PATH must point to the matching clang-r596125 library directory.
make O="$NEW" ARCH=arm64 LLVM=1 LOCALVERSION= olddefconfig
make -j1 O="$NEW" ARCH=arm64 LLVM=1 LOCALVERSION= KBUILD_GENDWARFKSYMS_STABLE=1 Image modules
```

Expected output files: `drivers/bluetooth/btusb.ko`, `drivers/bluetooth/btintel.ko` and `drivers/bluetooth/btrtl.ko` below the build output directory. Their expected SHA-256 checksums are recorded in [build.sh](../build.sh) at the repository root.

Verified WSL build output SHA-256 checksums:

| File | SHA-256 |
| --- | --- |
| `btusb.ko` | `550c450426a655ac807016c7341550bd7fcbb457f895cb707eeb220d28bd9943` |
| `btintel.ko` | `55464190037ef5720e4da26c05246505b8cd98934a017f9360b49a86cd27ca42` |
| `btrtl.ko` | `9863fcbde35a8f4abf649078a3325f17c479e73a4660ee1e8a30eb21af584ddd` |

The config references the kernel's module-signing key path; do not copy private signing keys to GitHub. Module binaries and firmware must not be distributed until the applicable licensing requirements and complete corresponding source package are satisfied.
