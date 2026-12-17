# Apple Silicon

ARM64 is not just a build flag. Apple Silicon needs model-specific boot setup through Asahi tooling, m1n1, U-Boot, firmware provisioning and compatible kernel/Mesa packages. An ordinary Debian ARM64 ISO is not a standalone native Mac installer.

Roadmap: evaluate current [Debian Bananas](https://wiki.debian.org/Teams/Bananas) and [Asahi Linux](https://asahilinux.org/) support; implement separate installation adapter only after a maintained upstream path is confirmed; validate per SoC and model; keep unsupported devices out of release matrix. No ARM image is advertised as bootable today.

