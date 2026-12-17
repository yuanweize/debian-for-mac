#!/usr/bin/env bash
set -Eeuo pipefail
cd "$1"
base=https://adityagarg8.github.io/t2-ubuntu-repo
release=https://github.com/AdityaGarg8/t2-ubuntu-repo/releases/download/trixie
expected=9F9873A566A73E27CFF0294FE2E496114ACDBFD4
mkdir -p config/archives config/includes.chroot/etc/apt/keyrings \
  config/includes.chroot/etc/apt/sources.list.d config/includes.chroot/etc/apt/preferences.d \
  config/includes.chroot/etc/modules-load.d config/includes.chroot/etc/default/grub.d \
  config/includes.chroot/etc/initramfs-tools/conf.d config/hooks/live
curl --proto '=https' --tlsv1.2 -fsSL --retry 3 "$base/KEY.gpg" -o config/archives/t2.key.chroot
fingerprint=$(gpg --batch --show-keys --with-colons config/archives/t2.key.chroot | awk -F: '$1=="fpr" && !seen++ {print $10}')
[[ "$fingerprint" == "$expected" ]] || { echo "Unexpected T2 signing key"; exit 1; }
printf 'deb %s ./\ndeb %s ./\n' "$base" "$release" > config/archives/t2.list.chroot
for origin in adityagarg8.github.io github.com; do
  cat >> config/archives/t2.pref.chroot <<PREF
Package: linux-t2 linux-t2-lts linux-image-*-t2-* linux-headers-*-t2-* apple-t2-audio-config t2fanrd apple-firmware-script
Pin: origin "$origin"
Pin-Priority: 600

Package: *
Pin: origin "$origin"
Pin-Priority: -1

PREF
done
gpg --batch --yes --dearmor -o config/includes.chroot/etc/apt/keyrings/t2linux.gpg config/archives/t2.key.chroot
chmod 0644 config/includes.chroot/etc/apt/keyrings/t2linux.gpg
printf 'deb [signed-by=/etc/apt/keyrings/t2linux.gpg] %s ./\ndeb [signed-by=/etc/apt/keyrings/t2linux.gpg] %s ./\n' "$base" "$release" > config/includes.chroot/etc/apt/sources.list.d/t2linux.list
cp config/archives/t2.pref.chroot config/includes.chroot/etc/apt/preferences.d/t2linux
printf '%s\n' t2bce_vhci > config/includes.chroot/etc/modules-load.d/t2.conf
cat > config/hooks/live/0900-t2-initramfs.hook.chroot <<'HOOK'
#!/bin/sh
set -eu
for m in t2bce_dma t2bce_core t2bce_vhci; do
  grep -qxF "$m" /etc/initramfs-tools/modules || printf '%s\n' "$m" >> /etc/initramfs-tools/modules
done
update-initramfs -u -k all
HOOK
chmod 0755 config/hooks/live/0900-t2-initramfs.hook.chroot
cat > config/includes.chroot/etc/default/grub.d/90-t2linux.cfg <<'GRUB'
GRUB_CMDLINE_LINUX="$GRUB_CMDLINE_LINUX intel_iommu=on iommu=pt pm_async=off"
GRUB
printf '%s\n' apple-t2-audio-config t2fanrd apple-firmware-script >> config/package-lists/base.list.chroot

