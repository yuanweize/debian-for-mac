# Debian for Mac

**Native Debian. Apple hardware. One build command.**

An independent open-source build kit using Debian Live and upstream T2 Linux packages. Not an official Debian, Apple, T2 Linux or Asahi project.

> **Status: experimental source builder.** No ISO or Mac model is certified yet. Never erase macOS based on an untested image.

| Target | Architecture | Status |
| --- | --- | --- |
| Intel T2 | amd64 | Experimental build recipe |
| Intel pre-T2 | amd64 | Experimental build recipe |
| Apple Silicon | arm64 | Research; separate Asahi boot integration |

## Quick start

Use a disposable Debian 13 amd64 VM with at least 25 GiB free disk space.

```sh
git clone https://github.com/yuanweize/debian-for-mac.git
cd debian-for-mac
./scripts/build.sh --help
sudo apt install live-build debootstrap xorriso squashfs-tools grub-efi-amd64-bin curl gnupg python3 dosfstools mtools
sudo ./scripts/build.sh t2 kde lts
```

Choose `t2` or `intel`, `kde`, `gnome`, `xfce` or `minimal`, and `lts` or `mainline` for T2. Use `--plan` to preview a selection without root. Minimal is a live/rescue profile, not a graphical installer.

Outputs: ISO, SHA256 and package manifest. Builds use current signed repositories and are not yet bit-for-bit reproducible. T2 kernels are precompiled by upstream, not locally forked or compiled.

## Downloads

Prebuilt images will be published in [Releases](https://github.com/yuanweize/debian-for-mac/releases) only after build, UEFI boot, installation and physical Mac testing. GitHub limits individual release assets to less than 2 GiB. Our release helper splits and verifies larger images.

```sh
python3 scripts/release.py join PATH_TO_MANIFEST.json
```

Download the manifest and all its parts first. Write the verified ISO with Rufus DD mode or Etcher. See [installation](docs/install.md) and [hardware support](docs/hardware.md).

## Firmware and updates

Apple firmware extracted from a user's Mac is private input, never a public release asset. Use the upstream extraction guide before erasing macOS. Debian and T2 updates remain upstream-managed via APT; no new distro or kernel fork. T2 support is third-party and not guaranteed by Debian's security team.

## Contributing

See [CONTRIBUTING](CONTRIBUTING.md), [security](SECURITY.md), and [Apple Silicon roadmap](docs/apple-silicon.md). Build scripts are MIT-licensed. Bundled components retain their own licenses. Binary redistribution requires corresponding-source and license compliance review.

Upstream: [Debian Live](https://live-team.pages.debian.net/live-manual/html/live-manual.en.html) · [T2 Linux](https://wiki.t2linux.org/) · [T2 kernels](https://github.com/t2linux/T2-Debian-and-Ubuntu-Kernel) · [T2 APT repository](https://github.com/AdityaGarg8/t2-ubuntu-repo) · [Debian Bananas](https://wiki.debian.org/Teams/Bananas) · [Asahi Linux](https://asahilinux.org/).

