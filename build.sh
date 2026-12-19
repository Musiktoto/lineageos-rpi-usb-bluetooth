#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Copyright (c) 2026 Musiktoto
set -euo pipefail

src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
inputs=${1:?Usage: bash build.sh input-directory destination-directory}
destination=${2:?Usage: bash build.sh input-directory destination-directory}
archive=usb_bluetooth-v1.1.1.zip
kernel=$(cat "$src/module/kernel-release")

for tool in zip unzip modinfo sha256sum; do
    command -v "$tool" >/dev/null || { echo "Werkzeug fehlt: $tool" >&2; exit 1; }
done
mkdir -p -- "$destination"
destination=$(cd -- "$destination" && pwd)
stage=$(mktemp -d)
pending=
trap 'rm -rf -- "$stage"; if [[ -n $pending ]]; then rm -f -- "$pending"; fi' EXIT
package=$stage/module

verify() {
    printf '%s  %s\n' "$1" "$2" | sha256sum --strict -c -
}

mkdir -p "$package"/{drivers,firmware/rtl_bt,licenses}
# Attach the original Realtek license from the verified upstream firmware revision.
install -m 0644 "$src/licenses/LICENCE.rtlwifi_firmware.txt" "$package/licenses/LICENCE.rtlwifi_firmware.txt"
install -m 0644 "$src/LICENSE" "$package/licenses/GPL-2.0.txt"
for file in module.prop kernel-release customize.sh service.sh; do
    install -m 0644 "$src/module/$file" "$package/$file"
done
chmod 0755 "$package/service.sh"
bash -n "$package/service.sh"
bash -n "$package/customize.sh"

while read -r hash file; do
    install -m 0644 "$inputs/$file" "$package/$file"
    verify "$hash" "$package/$file"
done <<'SUMS'
6c28a3f07c6a30ed208c4b64862a23f02b7d93543ea980edd24df16bab45095f firmware/rtl_bt/rtl8761bu_config.bin
1d7a9597349ad89344fa16c1913d3e39e9a12e966e417ca16871bc79bbe59edb firmware/rtl_bt/rtl8761bu_fw.bin
SUMS

while read -r hash file; do
    install -m 0644 "$inputs/$file" "$package/drivers/$file"
    verify "$hash" "$package/drivers/$file"
    read -r release _ < <(modinfo -F vermagic "$package/drivers/$file")
    [[ $release = "$kernel" ]] || { echo "Falsches vermagic: $file ($release)" >&2; exit 1; }
done <<'SUMS'
55464190037ef5720e4da26c05246505b8cd98934a017f9360b49a86cd27ca42 btintel.ko
9863fcbde35a8f4abf649078a3325f17c479e73a4660ee1e8a30eb21af584ddd btrtl.ko
550c450426a655ac807016c7341550bd7fcbb457f895cb707eeb220d28bd9943 btusb.ko
SUMS

# Never bundle Broadcom firmware. Users may provision a verified file locally.

(cd "$package" && zip -q -X -r "$stage/$archive" .)
unzip -t "$stage/$archive"
pending=$(mktemp "$destination/.$archive.XXXXXX")
cp -- "$stage/$archive" "$pending"
ln -T -- "$pending" "$destination/$archive"
(cd "$destination" && sha256sum "$archive")
