# USB Bluetooth for LineageOS on Raspberry Pi 4

A Magisk module that switches from the Raspberry Pi 4's onboard Bluetooth controller to a supported external USB Bluetooth dongle during boot.

**Current version:** 1.1.1 (versionCode 111) — pre-release (not production-ready); successfully installed and boot-tested with TP-Link UB600 on the maintainer's device.

## Compatibility

| Component | Target |
| --- | --- |
| Device | Raspberry Pi 4 |
| OS | KonstaKANG LineageOS 24 / Android 17 (TV) |
| Architecture | arm64 |
| Kernel | `6.18.62-g6a08ef0fe6e1-v8` |
| Installation | Magisk app (root required) |

| USB dongle | USB ID | Chipset |
| --- | --- | --- |
| Kinivo BTD-400 | `0a5c:21e8` | Broadcom BCM20702A1 (user-supplied firmware required) |
| TP-Link UB600 | `37ad:0600` | Realtek RTL8761BU |

The UB600 was successfully initialized with the matching kernel drivers and firmware. The maintainer installed and boot-tested v1.1.1 on 2026-12-23; the log confirmed `USB Bluetooth ON via hci1`. Kinivo with user-provided firmware and fallback paths have not yet been revalidated on hardware for v1.1.1. Other devices, chipsets and kernel releases are not supported by this build; USB IDs may vary between hardware revisions.

## What the module does

- Checks the running kernel and identifies a single supported USB adapter.
- Loads matching Bluetooth kernel modules and firmware once Android has booted.
- Attempts to switch Android Bluetooth from the onboard UART controller to the USB adapter.
- Attempts to restore onboard Bluetooth if the switch fails.
- Leaves Bluetooth alone if disabled in Android or no unique supported dongle is present.

This is not a full LineageOS system OTA or recovery-flashable ROM. It is a Magisk module. Hot-plug switching after boot is not implemented.

## Installation (pre-release for testing)

For Kinivo users, follow [FIRMWARE.md](FIRMWARE.md) before installation. Broadcom firmware is never bundled. The TP-Link UB600 does not require the optional file.

1. Verify the supported kernel with `adb shell uname -r` and make sure root ADB or an independent USB keyboard is available for recovery.
2. Back up the current installation. Download the actual module ZIP from [Releases](https://github.com/Musiktoto/lineageos-rpi-usb-bluetooth/releases), not GitHub's automatically generated source archive.
3. Verify its SHA-256 checksum against the release's published checksum.
4. Insert exactly one supported USB dongle and enable Bluetooth in Android.
5. In Magisk, choose **Modules → Install from storage**, select the module ZIP, check the installation output and reboot.
6. Verify Bluetooth is ON and test pairing and reconnection. The boot log is stored at `/data/adb/usb_bluetooth.log`.

If the module causes problems, disable it in Magisk and reboot. For root-ADB recovery instructions, troubleshooting and the complete hardware-test plan, see [BUILD.md](BUILD.md). SELinux Enforcing compatibility is not yet verified.

## Magisk module updates

The `update.json` on `main` points to the exact v1.1.1 release ZIP. Once the pre-release is published and the repository is public, the update metadata and ZIP can be retrieved without authentication. Magisk may offer this pre-release through its update checker; installing it is a choice for testers, not a production-ready upgrade. End-to-end OTA retrieval has not yet been tested. The installer is designed to preserve a verified user-provided Kinivo firmware, but this path has not yet been hardware-tested with v1.1.1. Never embed GitHub access tokens in the module or update metadata.

## Building and release status

See [BUILD.md](BUILD.md) for the local build procedure, checksums, test plan and rollback. See [CHANGELOG.md](CHANGELOG.md) for changes and [RELEASE.md](RELEASE.md) for the release preparation status and third-party licensing checklist.

The v1.1.1 pre-release is for testing on the exact listed kernel; the TP-Link UB600 boot test passed. The release includes the validated installation ZIP, SHA-256 checksums and corresponding upstream kernel source archive. The exact build configuration and known build commands are in [kernel-source/BUILD-PROVENANCE.md](kernel-source/BUILD-PROVENANCE.md). Complete the remaining hardware tests in BUILD.md, including Kinivo, fallback and SELinux Enforcing, before considering a production-ready release.

This project is independent of LineageOS, KonstaKANG and Magisk.

## License

Project scripts are licensed under [GPL-2.0-only](LICENSE). Kernel drivers retain their original upstream license notices and corresponding source. Firmware is separately licensed; see [RELEASE.md](RELEASE.md) and [FIRMWARE.md](FIRMWARE.md).
