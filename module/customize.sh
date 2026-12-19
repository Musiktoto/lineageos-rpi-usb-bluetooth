#!/system/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2026 Musiktoto
[ "$BOOTMODE" = true ] || abort "Use the Magisk app in Android."
[ "$ARCH" = arm64 ] || abort "This build requires arm64."
SUPPORTED_KERNEL=$(cat "$MODPATH/kernel-release") || abort "Missing kernel release."
[ "$(uname -r)" = "$SUPPORTED_KERNEL" ] || abort "Required kernel: $SUPPORTED_KERNEL"
# Preserve only a verified user-provided Kinivo firmware from the installed module.
# Never download or redistribute Broadcom firmware as part of this installer.
brcm_rel=firmware/brcm/BCM20702A1-0a5c-21e8.hcd
brcm_hash=521d4297ffb1f055e600abeb3ce7a2062956ec158af38cc361da68d6136b1e4f
brcm_old="/data/adb/modules/usb_bluetooth/$brcm_rel"
brcm_new="$MODPATH/$brcm_rel"
brcm_verify() {
    [ -s "$1" ] && brcm_sum=$(sha256sum "$1") &&
        [ "${brcm_sum%% *}" = "$brcm_hash" ]
}
if [ -e "$brcm_new" ]; then
    brcm_verify "$brcm_new" || abort "Unexpected Kinivo firmware checksum."
elif brcm_verify "$brcm_old"; then
    mkdir -p "$MODPATH/firmware/brcm" || abort "Cannot create firmware directory."
    cp "$brcm_old" "$brcm_new" || abort "Cannot preserve local Kinivo firmware."
    brcm_verify "$brcm_new" || abort "Cannot verify copied Kinivo firmware."
    ui_print "Preserved verified local Kinivo firmware."
else
    ui_print "Kinivo firmware is optional and not bundled."
fi
[ ! -f "$brcm_new" ] || set_perm "$brcm_new" 0 0 0644
set_perm "$MODPATH/service.sh" 0 0 0755
ui_print "Drivers will be loaded at the next boot."
