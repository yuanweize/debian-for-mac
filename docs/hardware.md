# Hardware compatibility

## Physical validation

The following observations were collected on a MacBookAir8,2 (2019), Debian 13.8 KDE installed using official Debian media, then upgraded to upstream T2 LTS 6.18.68-1. This is **installed-system validation**, not a test of the custom ISO.

| Component | Driver | Evidence / status |
| --- | --- | --- |
| NVMe / EFI | nvme | Native boot and reboot passed; SMART has no media errors |
| CPU | intel_pstate | Driver active; Intel microcode installed |
| GPU | i915 / Intel iHD | VA-API DRM initialization passed; H.264, HEVC, VP8, VP9 decode profiles exposed |
| Keyboard | hid_apple | Input device detected |
| Trackpad | hid_magicmouse / libinput | Pointer, gestures, two-finger scroll and clickfinger capabilities detected |
| Keyboard and display backlight | Apple HID / ACPI | Control interfaces present; physical brightness change untested |
| BCM4355 Wi-Fi | brcmfmac | Owner firmware loaded, AP scan passed; association pending |
| Bluetooth | Broadcom HCI | Discovery starts; firmware and baud-rate warnings remain, pairing unverified |
| Audio | t2bce_audio / PipeWire | Speakers, headphones, microphone enumerated; playback and capture untested |
| FaceTime HD camera | uvcvideo | V4L2 1280x720 interface present; capture untested |
| Fan and sensors | applesmc / t2fanrd | Fan increased under workload and returned to minimum afterward |
| Battery | ACPI / Apple SMC | Full status, zero charging current; SMC limit write/read at 80% passed |
| Thunderbolt | thunderbolt | Controller bound; external device operation untested |
| Touch ID | Secure Enclave | Not tested; experimental upstream solution has macOS dependencies |
| Suspend / lid / AC-loss recovery | ACPI / T2 | Not validated; do not assume reliable resume |

For other T2 Macs, pre-T2 Intel Macs and Apple Silicon, physical validation is pending. See the [upstream support matrix](https://wiki.t2linux.org/state/). Do not publish serial numbers, network credentials, extracted Apple firmware, or private logs.

## Battery charge limits

KDE may report charge thresholds unsupported even when the T2-specific applesmc interface is present. See [T2 post-installation notes](https://wiki.t2linux.org/guides/postinstall/). Only change a limit when the interface exists and the hardware accepts it:

```bash
find -L /sys/bus/acpi/drivers/applesmc -maxdepth 3 -name battery_charge_limit -print
```

The optional helper in [post-installation](postinstall.md) supports reading and setting this value. This does not actively discharge a battery above the selected limit. No generic charge-limit setting is forced by the live image.

## Known limitations

ACPI BIOS warnings, Broadcom Bluetooth patch warnings, and Wi-Fi P2P interface errors may appear. Do not mask errors or substitute random firmware to make logs look clean. Verify the affected function and consult upstream before modifying a working system. Touch ID requires special handling; do not rely on it for the only means of authentication.
