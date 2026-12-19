#!/system/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2026 Musiktoto
MODDIR=${0%/*}
exec > /data/adb/usb_bluetooth.log 2>&1
date
echo "USB Bluetooth 1.1.1: $(uname -r)"
[ "$(uname -r)" = "$(cat "$MODDIR/kernel-release")" ] || {
    echo "Kernel mismatch; skipping"
    exit 1
}

UART=/sys/bus/serial/drivers/hci_uart_bcm
INTERNAL=serial0-0
FW=/sys/module/firmware_class/parameters/path
HCI=/sys/class/bluetooth
USB=/sys/bus/usb/devices
owned=
restore_fw=0
restore_uart=0

wait_for() {
    local remaining=$1
    shift
    while [ "$remaining" -gt 0 ]; do
        "$@" && return 0
        remaining=$((remaining - 1))
        [ "$remaining" -eq 0 ] || sleep 2
    done
    return 1
}

boot_ready() {
    [ "$(timeout -k 1 2 /system/bin/getprop sys.boot_completed)" = 1 ]
}

bt_state() {
    local dump
    dump=$(timeout -k 1 4 /system/bin/dumpsys -t 3 bluetooth_manager) || return 1
    printf '%s\n' "$dump" | awk '/^[[:space:]]*State:[[:space:]]/ { print $2; exit }'
}

bt_is() {
    [ "$(bt_state)" = "$1" ]
}

bt_request() {
    timeout -k 1 5 /system/bin/svc bluetooth "$1"
}

usb_id() {
    [ -r "$1/idVendor" ] && [ -r "$1/idProduct" ] || return 1
    case "$(cat "$1/idVendor"):$(cat "$1/idProduct")" in
        0a5c:21e8|37ad:0600) return 0 ;;
    esac
    return 1
}

find_usb() {
    local device
    TARGET=
    for device in "$USB"/*; do
        usb_id "$device" || continue
        [ -z "$TARGET" ] || return 1
        TARGET=$(readlink -f "$device") || return 1
    done
    [ -n "$TARGET" ]
}

find_hci() {
    local entry path interface
    USB_HCI=
    for entry in "$HCI"/hci[0-9]*; do
        [ -e "$entry" ] || continue
        path=$(readlink -f "$entry") || continue
        case "$path" in
            "$TARGET"/*/bluetooth/hci[0-9]*)
                interface=${path%/bluetooth/*}
                [ "$(readlink -f "$interface/driver")" = /sys/bus/usb/drivers/btusb ] ||
                    continue
                [ -z "$USB_HCI" ] || return 1
                USB_HCI=$entry
                ;;
        esac
    done
    [ -n "$USB_HCI" ] && usb_id "$TARGET"
}

usb_only() {
    local entry
    find_hci || return 1
    for entry in "$HCI"/hci[0-9]*; do
        [ -e "$entry" ] || continue
        [ "$entry" = "$USB_HCI" ] || return 1
    done
}

set_node() {
    timeout -k 1 6 /system/bin/sh -c 'printf "%s" "$1" > "$2"' sh "$1" "$2"
}

clear_fw() {
    timeout -k 1 6 /system/bin/sh -c 'printf "\000" > "$1"' sh "$FW"
}

load_driver() {
    [ -d "/sys/module/$1" ] && return 0
    timeout -k 1 10 insmod "$MODDIR/drivers/$1.ko"
    local status=$?
    [ ! -d "/sys/module/$1" ] || owned="$1 $owned"
    return "$status"
}

rollback() {
    trap - EXIT
    trap '' HUP INT TERM
    echo "Rollback: restoring internal Bluetooth"
    if ! bt_is OFF && ! { bt_request disable && wait_for 8 bt_is OFF; }; then
        echo "Rollback stopped: Bluetooth did not confirm OFF; use ADB and review this log"
        bt_request enable || echo "Rollback: Bluetooth enable request failed"
        return 1
    fi
    for driver in $owned; do
        if [ -d "/sys/module/$driver" ]; then
            timeout -k 1 8 rmmod "$driver" || echo "Rollback: cannot remove $driver"
        fi
    done
    if [ "$restore_fw" = 1 ]; then
        if [ -n "$previous_fw" ]; then
            set_node "$previous_fw" "$FW" || echo "Rollback: firmware path restore failed"
        else
            clear_fw || echo "Rollback: firmware path reset failed"
        fi
    fi
    if [ "$restore_uart" = 1 ] && [ ! -e "$UART/$INTERNAL" ]; then
        set_node "$INTERNAL" "$UART/bind" || echo "Rollback: UART bind failed"
    fi
    [ -e "$UART/$INTERNAL" ] || echo "Rollback: internal UART is not bound"
    if bt_request enable && wait_for 12 bt_is ON && [ -e "$UART/$INTERNAL" ] &&
        [ ! -d /sys/module/btusb ]; then
        echo "Rollback: internal UART bound, Android Bluetooth ON"
    else
        echo "Rollback incomplete; use ADB and review this log"
    fi
}

stop() {
    echo "$*"
    exit 1
}

wait_for 60 boot_ready || stop "Boot completion timeout"
if [ -d /sys/module/btusb ]; then
    echo "btusb already present; preserving the existing adapter"
    exit 0
fi
if ! wait_for 6 find_usb; then
    echo "No unique supported USB adapter; leaving internal Bluetooth active"
    exit 0
fi
# Verify the firmware needed by the selected adapter before touching Android Bluetooth.
# Broadcom firmware is intentionally not bundled in distributed packages.
firmware_matches() {
    local actual
    [ -s "$1" ] && actual=$(sha256sum "$1") || return 1
    [ "${actual%% *}" = "$2" ]
}

case "$(cat "$TARGET/idVendor"):$(cat "$TARGET/idProduct")" in
    0a5c:21e8)
        firmware_matches "$MODDIR/firmware/brcm/BCM20702A1-0a5c-21e8.hcd" \
            521d4297ffb1f055e600abeb3ce7a2062956ec158af38cc361da68d6136b1e4f ||
            stop "Kinivo firmware missing or checksum mismatch; leaving internal Bluetooth unchanged"
        ;;
    37ad:0600)
        firmware_matches "$MODDIR/firmware/rtl_bt/rtl8761bu_fw.bin" \
            1d7a9597349ad89344fa16c1913d3e39e9a12e966e417ca16871bc79bbe59edb &&
        firmware_matches "$MODDIR/firmware/rtl_bt/rtl8761bu_config.bin" \
            6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f ||
            stop "Realtek firmware missing or checksum mismatch; leaving internal Bluetooth unchanged"
        ;;
    *) stop "USB adapter changed; leaving internal Bluetooth unchanged" ;;
esac
[ -e "$UART/$INTERNAL" ] || stop "Expected internal UART binding missing"
case "$(timeout -k 1 4 /system/bin/settings get global bluetooth_on)" in
    0|2) echo "Bluetooth disabled by Android settings; leaving it disabled"; exit 0 ;;
    1) ;;
    *) stop "Android Bluetooth setting unavailable" ;;
esac
wait_for 10 bt_is ON || stop "Android Bluetooth did not reach ON; leaving it alone"
previous_fw=$(cat "$FW") || stop "Cannot read firmware path"

trap rollback EXIT
trap 'exit 1' HUP INT TERM
bt_request disable && wait_for 10 bt_is OFF || stop "Bluetooth did not reach OFF"
restore_fw=1
set_node "$MODDIR/firmware" "$FW" || stop "Cannot set firmware path"
for driver in btintel btrtl btusb; do
    load_driver "$driver" || stop "Driver load failed: $driver"
done
wait_for 10 find_hci || stop "USB HCI probe timed out"
echo "Found ${USB_HCI##*/} at $TARGET"
restore_uart=1
set_node "$INTERNAL" "$UART/unbind" || stop "Could not unbind the internal UART"
[ ! -e "$UART/$INTERNAL" ] && wait_for 5 usb_only || stop "USB is not the sole HCI"
bt_request enable && wait_for 12 bt_is ON || stop "USB Bluetooth did not reach ON"
for sample in 1 2 3; do
    sleep 2
    usb_only && bt_is ON || stop "USB Bluetooth became unavailable"
done
trap - EXIT HUP INT TERM
echo "USB Bluetooth ON via ${USB_HCI##*/}"
