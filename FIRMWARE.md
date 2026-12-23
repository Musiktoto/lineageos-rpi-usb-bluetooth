# Optional Broadcom firmware for Kinivo BTD-400

This guide describes optional local firmware provisioning for the v1.1.1 pre-release. It is intended for experienced testers with an independent recovery input or root ADB. Kinivo-specific behavior has not yet been revalidated on hardware with v1.1.1.

The TP-Link UB600 uses Realtek firmware and does not require the Broadcom file. For Kinivo BTD-400 (USB ID `0a5c:21e8`), the user must obtain the appropriate Broadcom firmware independently from a source they are authorized to use. It is not included in the proposed shared ZIP due to redistribution restrictions.

## Prepare a Kinivo-compatible installation ZIP

Keep the original downloaded module ZIP as a backup. Obtain this exact firmware file:

- Filename: `BCM20702A1-0a5c-21e8.hcd`
- Size of the version previously used in the maintainer's test: 35,934 bytes
- SHA-256: `521d4297ffb1f055e600abeb3ce7a2062956ec158af38cc361da68d6136b1e4f`

The [device identification list](https://github.com/winterheart/broadcom-bt-firmware/blob/master/DEVICES.md) records the relevant file. Consult its [license](https://github.com/winterheart/broadcom-bt-firmware/blob/master/LICENSE.broadcom_bcm20702) and the manufacturer's distribution terms. Do not share the resulting personalized ZIP with others unless permitted.

### Windows (PowerShell and 7-Zip)

1. Download the v1.1.1 pre-release ZIP and verify its original checksum.
2. Place the independently obtained firmware file in your Downloads folder.
3. Verify its checksum in PowerShell:

   ```powershell
   Get-FileHash "$env:USERPROFILE\Downloads\BCM20702A1-0a5c-21e8.hcd" -Algorithm SHA256
   ```

4. If the hash does not match the value above, stop; this guide is for the verified firmware version only.
5. Copy the approved module ZIP to a new filename (for example, ending in `-kinivo.zip`). Open that copy in 7-Zip.
6. In the archive, open `firmware`. Create the subfolder `brcm` if it is missing. Add the firmware file to that folder so the final path is exactly:

   ```text
   firmware/brcm/BCM20702A1-0a5c-21e8.hcd
   ```

7. Do not change any other files. Ensure `module.prop`, `customize.sh` and `service.sh` remain at the root of the ZIP.
8. Test the archive in 7-Zip. Its checksum will differ from the original release ZIP because the local firmware file was added.
9. Follow the [installation and recovery instructions](README.md) to install your personalized ZIP through Magisk and reboot with the Kinivo adapter connected.

v1.1.1 verifies the firmware checksum before switching controllers and attempts to preserve a verified local copy on Magisk updates. If the file is absent or invalid, the module leaves the internal Bluetooth controller unchanged. This behavior remains unverified on hardware with v1.1.1; do not rely on it for a production installation.
