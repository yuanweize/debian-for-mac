<div align="center">

# Debian for Mac

**Native Debian on Intel Mac hardware.**

A community build kit for Debian 13 Live, upstream T2 drivers and a familiar desktop.

[![Checks](https://github.com/yuanweize/debian-for-mac/actions/workflows/check.yml/badge.svg)](https://github.com/yuanweize/debian-for-mac/actions/workflows/check.yml)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[Installation](docs/install.md) · [Hardware compatibility](docs/hardware.md) · [Builds](https://github.com/yuanweize/debian-for-mac/actions) · [Report an issue](https://github.com/yuanweize/debian-for-mac/issues)

</div>

## Why Debian for Mac?

Keep the Debian ecosystem, package management and desktop of your choice while making Apple-specific hardware less of an installation obstacle. The project combines Debian Live with upstream T2 Linux packages; it does not fork Debian or the Linux kernel.

| Target | Architecture | Status |
| --- | --- | --- |
| Intel Macs with T2 | amd64 | Build recipe; installed-system validation on MacBookAir8,2 |
| Intel Macs without T2 | amd64 | Build recipe; physical validation pending |
| Apple Silicon | arm64 | [Separate research track](docs/apple-silicon.md), not supported by these images |

> **Current readiness:** Debian 13.8 installed from official media with the T2 LTS kernel has booted successfully on a 2019 MacBook Air. The custom ISO is still a build candidate and has not passed physical installation testing. Preserve macOS and a recovery path until your own hardware is validated.

## Get started

### Install Debian on a Mac

Start with the [installation guide](docs/install.md). For T2 machines, prepare your own wireless firmware and an Ethernet adapter before touching partitions. Use the existing official Debian Live image if you need a tested base distribution today; apply the upstream T2 installation steps afterward.

### Build a live image

On a disposable Debian 13 amd64 VM with at least 25 GiB free:

```bash
git clone https://github.com/yuanweize/debian-for-mac.git
cd debian-for-mac
sudo apt update
sudo apt install live-build debootstrap xorriso squashfs-tools grub-efi-amd64-bin curl gnupg python3 dosfstools mtools ca-certificates
sudo ./scripts/build.sh t2 kde lts
```

| Target | Desktop | Kernel |
| --- | --- | --- |
| `t2` | `kde`, `gnome`, `xfce`, `minimal` | `lts` (recommended), `mainline` |
| `intel` | `kde`, `gnome`, `xfce`, `minimal` | Debian stock kernel |

Use `./scripts/build.sh --plan t2 kde lts` to preview without root. Minimal is a live/rescue environment, not a graphical installer.

Outputs include an ISO, SHA256 checksum and package manifest. Builds use signed upstream repositories; exact bit-for-bit reproducibility is not yet guaranteed. CI candidates are available through [Actions](https://github.com/yuanweize/debian-for-mac/actions) when a build succeeds. [Releases](https://github.com/yuanweize/debian-for-mac/releases) are reserved for validated images.

## Hardware: what actually works?

The [hardware matrix](docs/hardware.md) distinguishes detected devices, functional tests, and untested features. On the MacBookAir8,2, the installed T2 LTS kernel has demonstrated:

- Native NVMe boot, working Ethernet and Wi-Fi scanning.
- Internal keyboard and multi-touch trackpad detection.
- Intel graphics and VA-API acceleration.
- T2 audio and FaceTime camera enumeration.
- Dynamic fan control and Apple SMC charge-limit control.

Wi-Fi association, real audio playback, camera capture, sleep/resume and Touch ID still require separate validation. A detected device is not a guarantee of functionality.

## Firmware and updates

Use only firmware extracted from your own Mac; it is not redistributed in public images. The [T2 Wi-Fi and Bluetooth guide](https://wiki.t2linux.org/guides/wifi-bluetooth/) explains extraction. T2 packages remain upstream-maintained and are not covered by Debian's kernel security guarantees. A stock Debian fallback kernel is recommended.

## Project

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Apple Silicon roadmap](docs/apple-silicon.md)

Build scripts are MIT-licensed. Bundled components retain their original licenses; binary distribution requires license and corresponding-source compliance review.

Independent community project, not affiliated with Apple, Debian, T2 Linux or Asahi. Built on [Debian Live](https://live-team.pages.debian.net/live-manual/html/live-manual.en.html), [T2 Linux](https://wiki.t2linux.org/) and [upstream T2 packages](https://github.com/AdityaGarg8/t2-ubuntu-repo).
