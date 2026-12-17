#!/usr/bin/env bash
set -Eeuo pipefail
usage() {
  echo "Usage: scripts/build.sh [--plan] [t2|intel] [kde|gnome|xfce|minimal] [lts|mainline] [output-directory]"
  echo "Builds require a disposable Debian 13 amd64 host, root and live-build."
}
plan=false
if [[ ${1:-} == --help ]]; then usage; exit 0; fi
if [[ ${1:-} == --plan ]]; then plan=true; shift; fi
[[ $# -le 4 ]] || { usage; exit 2; }
target=${1:-t2}
desktop=${2:-kde}
kernel=${3:-lts}
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
out=${4:-"$root/out"}
case "$target" in t2|intel) ;; *) usage; exit 2;; esac
case "$desktop" in kde|gnome|xfce|minimal) ;; *) usage; exit 2;; esac
case "$kernel" in lts|mainline) ;; *) usage; exit 2;; esac
flavour=amd64
stub=linux-image
args="boot=live components"
secure=auto
if [[ "$target" == t2 ]]; then
  stub=linux
  flavour=t2-lts
  [[ "$kernel" == lts ]] || flavour=t2
  args="$args intel_iommu=on iommu=pt pm_async=off"
  secure=disable
else
  kernel=debian
fi
printf 'suite=trixie arch=amd64 target=%s desktop=%s kernel=%s package=%s-%s\n' "$target" "$desktop" "$kernel" "$stub" "$flavour"
if $plan; then exit 0; fi
[[ $EUID -eq 0 ]] || { echo "Root required"; exit 1; }
# shellcheck disable=SC1091
source /etc/os-release
[[ "$ID" == debian && "$VERSION_CODENAME" == trixie && "$(dpkg --print-architecture)" == amd64 ]] || { echo "Debian 13 amd64 host required"; exit 1; }
for cmd in lb curl gpg xorriso sha256sum python3; do command -v "$cmd" >/dev/null || { echo "Missing $cmd"; exit 1; }; done
mkdir -p "$out"
out=$(realpath "$out")
avail=$(df -Pk "$out" | awk 'NR==2 {print $4}')
(( avail >= 25*1024*1024 )) || { echo "At least 25 GiB free required"; exit 1; }
name="debian-13-$target-$desktop-$kernel-amd64"
[[ ! -e "$out/$name.iso" ]] || { echo "Output already exists"; exit 1; }
work=$(mktemp -d "$out/.build.XXXXXXXX")
cleanup() {
  rc=$?
  trap - EXIT
  if [[ -d "$work/config" ]]; then (cd "$work" && lb clean --all) || { echo "Cleanup failed; inspect $work"; exit 1; }; fi
  if [[ $rc -eq 0 ]]; then rm -rf -- "$work"; else echo "Build failed; see $work and build log"; fi
  exit "$rc"
}
trap cleanup EXIT
cd "$work"
lb config --mode debian --distribution trixie --architectures amd64 \
  --binary-images iso-hybrid --bootloaders grub-efi --uefi-secure-boot "$secure" \
  --debootstrap-options "--include=ca-certificates" \
  --archive-areas "main contrib non-free-firmware" --debian-installer none \
  --linux-packages "$stub" --linux-flavours "$flavour" \
  --bootappend-live "$args" --iso-volume "Debian for Mac" --checksums sha256
mkdir -p config/package-lists
cp "$root/profiles/base.list" config/package-lists/base.list.chroot
cp "$root/profiles/$desktop.list" config/package-lists/desktop.list.chroot
if [[ "$desktop" != minimal ]]; then
  cat "$root/profiles/installer.list" >> config/package-lists/desktop.list.chroot
fi
if [[ "$target" == t2 ]]; then "$root/scripts/configure-t2.sh" "$work"; fi
lb build 2>&1 | tee "$out/$name.log"
mapfile -t images < <(find . -maxdepth 1 -type f -name '*.iso' -print)
[[ ${#images[@]} -eq 1 ]] || { echo "Expected exactly one ISO"; exit 1; }
image=${images[0]}
xorriso -indev "$image" -report_el_torito plain > "$out/$name.boot.txt" 2>&1
grep -qi UEFI "$out/$name.boot.txt" || { echo "UEFI boot entry missing"; exit 1; }
if [[ "$target" == t2 ]]; then
  xorriso -indev "$image" -find /live -name '*t2*' -exec lsdl -- > "$out/$name.kernel.txt" 2>&1
  grep -qi 'vmlinuz.*t2' "$out/$name.kernel.txt" || { echo "T2 kernel not found in ISO"; exit 1; }
fi
mapfile -t manifests < <(find . -maxdepth 1 -type f -name '*.packages' -print)
[[ ${#manifests[@]} -eq 1 ]] || { echo "Expected package manifest"; exit 1; }
cp "${manifests[0]}" "$out/$name.packages"
mv -- "$image" "$out/$name.iso"
(cd "$out" && sha256sum "$name.iso" > "$name.iso.sha256")
echo "Built $out/$name.iso; structural checks only, not hardware-certified."

