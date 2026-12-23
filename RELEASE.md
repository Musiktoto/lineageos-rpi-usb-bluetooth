# v1.1.0 release preparation

Status: candidate; not cleared for distribution.

## Confirmed

- Magisk module `usb_bluetooth` v1.1.0 (versionCode 110) was found installed on the maintainer's Raspberry Pi 4 on 2026-12-19.
- Its module metadata, kernel-release file and service script match the repository Git blobs exactly.
- The three kernel driver binaries and two Realtek firmware files match the SHA-256 values in `build.sh`.
- A local installation ZIP was reconstructed from the device backup, with the original `customize.sh` restored from the repository. All ten file entries were validated. The reconstructed ZIP is not a distributed release.

- Boot verification on 2026-12-19: the installed v1.1.0 service logged kernel `6.18.62-g6a08ef0fe6e1-v8`, successful Android Bluetooth disable/enable and `USB Bluetooth ON via hci1`.
- The live sysfs Bluetooth listing contained only `hci1`, attached to USB interface `1-1.4:1.0`. SELinux was `Permissive`. The active USB ID was confirmed as `37ad:0600` (TP-Link UB600 / RTL8761BU). The maintainer confirmed that the Bluetooth remote control now responds immediately after startup, with no need to enter pairing mode again.

Target: LineageOS 24 / Android 17, arm64, kernel `6.18.62-g6a08ef0fe6e1-v8`.

## Kernel source revision

The maintainer confirmed the original WSL kernel checkout has a clean working tree at [raspberry-vanilla/android_kernel_brcm_rpi, commit 6a08ef0fe6e13a095a6f8af335c94d19331232f2](https://github.com/raspberry-vanilla/android_kernel_brcm_rpi/commit/6a08ef0fe6e13a095a6f8af335c94d19331232f2). The commit is accessible on GitHub and matches the kernel release suffix. The original build configuration has been recovered and is recorded in [kernel-source/BUILD-PROVENANCE.md](kernel-source/BUILD-PROVENANCE.md). The SHA-256 checksums of the three original WSL build outputs were confirmed identical to the recovered module's drivers on 2026-12-19. The complete corresponding source package still needs preparation.

## Distribution checklist

- [x] Recover installed module files and verify release inputs.
- [x] Record successful boot log, USB-only HCI mapping and SELinux mode on the maintainer's device.
- [x] Confirm active adapter USB ID: TP-Link UB600 (`37ad:0600`).
- [x] Confirm remote-control operation and automatic reconnection after startup with the TP-Link UB600 (maintainer-reported).
- [ ] Complete the remaining hardware tests in [BUILD.md](BUILD.md), including the Kinivo and rollback scenarios.
- [x] Confirm exact upstream kernel commit, original clean working tree, build configuration and SHA-256 correspondence of all three original build outputs with the installed module.
- [ ] Prepare the complete corresponding source package and applicable license notices before binary distribution.
- [x] Confirm exact provenance of Realtek firmware and include its redistribution notices.
- [ ] Exclude Broadcom firmware unless redistribution rights are independently established. Design and test a local firmware provisioning step before distributing a variant for Kinivo BTD-400.
- [ ] Build and validate the distribution ZIP and publish its own SHA-256 checksum.
- [ ] Create the private release with final assets and notes.

## Third-party components

- Linux kernel: [kernel licensing documentation](https://www.kernel.org/doc/html/latest/process/license-rules.html). The upstream source commit and original configuration have been identified; any build-time input changes and the complete corresponding source package still need to be verified.
- Realtek RTL8761BU firmware: [linux-firmware WHENCE](https://kernel.googlesource.com/pub/scm/linux/kernel/git/firmware/linux-firmware/+/edf9a2b4e1fb70ca7d6f04a0a0a3d95ebb64a3d7/WHENCE) identifies these filenames; [Realtek firmware license](https://kernel.googlesource.com/pub/scm/linux/kernel/git/firmware/linux-firmware.git/+/6d5c4e499d32e5324950dbecbe70cca8f0bc2c93/LICENCE.rtlwifi_firmware.txt) permits unmodified binary redistribution with conditions. Verify the exact recovered files' origin.
- Broadcom BCM20702A1: the recovered file's MD5 is `3bdef9e78561f521efb303220982bdeb`, matching the [device list](https://github.com/winterheart/broadcom-bt-firmware/blob/master/DEVICES.md). Its [published license](https://github.com/winterheart/broadcom-bt-firmware/blob/master/LICENSE.broadcom_bcm20702) restricts copying and redistribution. Do not bundle this file for other users without appropriate permission.

The module remains private. Manual Magisk installation via an authenticated GitHub download is the intended access-controlled distribution method.

## v1.1.1 public-release candidate

The existing tested 1.1.0 backup remains unchanged. This candidate omits Broadcom firmware, verifies required firmware before switching Bluetooth, and preserves a matching local Kinivo firmware on update. The candidate must pass a hardware test before publication. Source archive `kernel-source-v1.1.0.tar.gz` was recovered on 2026-12-19 (264,650,016 bytes, SHA-256 `8b42f0b8f5c35fa7c4b1e7e55f0e19c3c56dca20ce6b2dbb2a70c0b1b050e015`); the archive contains the upstream kernel source including the three driver source files and GPL license. Attach it alongside the candidate's final binaries. The recovered Realtek firmware binary matches linux-firmware's original Realtek update [commit 1de22a3924](https://kernel.googlesource.com/pub/scm/linux/kernel/git/firmware/linux-firmware/+/1de22a3924/) (firmware version 0xDFC6_D922; SHA-256 `1d7a9597349ad89344fa16c1913d3e39e9a12e966e417ca16871bc79bbe59edb`). The recovered Realtek configuration matches the upstream linux-firmware snapshot at `edf9a2b4e1fb70ca7d6f04a0a0a3d95ebb64a3d7` (SHA-256 `6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f`). The original license notice was retrieved from the same upstream revision and is included in [licenses/LICENCE.rtlwifi_firmware.txt](licenses/LICENCE.rtlwifi_firmware.txt) and the release candidate ZIP.


### v1.1.1 maintainer hardware test (2026-12-23)

- Magisk installation and reboot succeeded (maintainer-reported). Installed metadata: `version=1.1.1`, `versionCode=111`, module ID `usb_bluetooth`.
- Boot log confirmed kernel `6.18.62-g6a08ef0fe6e1-v8`, successful Android Bluetooth disable/enable, an HCI controller at USB device path `1-1.4`, and `USB Bluetooth ON via hci1`.
- This confirms successful startup of the v1.1.1 candidate with the maintainer's TP-Link UB600 setup. The Kinivo-specific missing/locally-provisioned firmware paths and rollback scenarios have not yet been validated on hardware for this candidate.
- The log's initial 1970 timestamp is not used as the test date; the displayed version and subsequent actions establish the recorded boot result.

The local candidate ZIP was checked for the expected driver/firmware contents and both license notices, with Broadcom firmware excluded. Its SHA-256 is `a3cfe8ea7f3584cb25f8bb73b296d976114fae7283deaa5944134c075bbcb9f2`. Before publication, confirm the upload uses this file and attach the corresponding kernel source archive.
