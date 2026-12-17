# Installation

1. Confirm model identifier with `sysctl -n hw.model` in macOS. Consult [T2 hardware support](https://wiki.t2linux.org/state/).
2. Keep a macOS backup and recovery path. For T2 use [pre-installation](https://wiki.t2linux.org/guides/preinstall/) to permit external boot and adjust startup security. Retain macOS if possible.
3. Extract the owner's own firmware before changing partitions: [upstream guide](https://wiki.t2linux.org/guides/wifi-bluetooth/). Method 2 provides firmware.tar. Save privately, separately from the USB ISO.
4. Verify the ISO, write to the removable USB using Rufus DD mode or Etcher. Hold Option at boot and choose EFI Boot.
5. Boot live and test keyboard, trackpad, screen, storage and network. Keep wired Ethernet and external keyboard/mouse available. Use Calamares only after verifying partitions and bootloader settings.
6. Import firmware using the upstream guide; verify networking. Retain an older known-good kernel. Do not mix Ubuntu and Debian APT sources.
7. Validate installed system independently: kernel, bootloader, APT, audio, thermal behavior, shutdown/reboot, and desktop login.

Do not erase macOS if the live environment or the installer is unverified. On an ordinary Debian ISO, follow the [T2 Debian install guide](https://wiki.t2linux.org/distributions/debian/installation/).


See [post-installation and hardware verification](postinstall.md) for diagnostic commands, battery limits and known limitations.
