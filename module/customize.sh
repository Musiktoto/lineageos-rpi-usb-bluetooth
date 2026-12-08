#!/system/bin/sh
[ "$BOOTMODE" = true ] || abort "Use the Magisk app in Android."
[ "$ARCH" = arm64 ] || abort "This build requires arm64."
SUPPORTED_KERNEL=$(cat "$MODPATH/kernel-release") || abort "Missing kernel release."
[ "$(uname -r)" = "$SUPPORTED_KERNEL" ] || abort "Required kernel: $SUPPORTED_KERNEL"
set_perm "$MODPATH/service.sh" 0 0 0755
ui_print "Drivers will be loaded at the next boot."
