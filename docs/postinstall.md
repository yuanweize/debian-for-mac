# Post-installation

These steps apply to Debian 13 on Intel T2 Macs. Review [upstream Debian instructions](https://wiki.t2linux.org/distributions/debian/installation/) first. Keep an Ethernet adapter and a known-good kernel available. Avoid mixing Ubuntu and Debian repositories.

## Driver verification

```bash
uname -r
lspci -nnk
lsusb -t
nmcli device status
libinput list-devices
wpctl status
systemctl --failed
```

For graphics and storage diagnostics, install `vainfo`, `intel-media-va-driver`, `v4l-utils`, `libinput-tools`, `smartmontools` and `lm-sensors` from Debian. Check `vainfo --display drm --device /dev/dri/renderD128` and `sudo smartctl -H /dev/nvme0` (adjust device names to your machine).

## Wi-Fi

Extract the firmware privately from your own macOS system before partitioning. Follow the [upstream Wi-Fi guide](https://wiki.t2linux.org/guides/wifi-bluetooth/). Connect via NetworkManager's desktop interface or `nmcli --ask device wifi connect "YOUR_SSID"`. Do not paste passwords into issue reports or shell history. Keep Ethernet until wireless association and connectivity have been verified.

## Optional charging limit

On a supported T2 kernel, the supplied helper checks and writes the Apple SMC interface:

```bash
./scripts/charge-limit.sh
sudo ./scripts/charge-limit.sh 80
```

This changes the hardware limit only if the interface exists and readback matches. It does not force discharge, persist across reboots automatically, or change KDE settings. Use 100 to restore the normal limit. A systemd unit may be configured locally if persistence is needed; verify after reboot.

## Validation

Test audio at low volume and confirm microphone, camera, Wi-Fi association, Bluetooth pairing, lid behavior and reboot in person. Do not enable unattended suspend until recovery has been tested. Keep password authentication available if experimenting with Touch ID. Do not use the project as the sole recovery path for a T2 Mac.
