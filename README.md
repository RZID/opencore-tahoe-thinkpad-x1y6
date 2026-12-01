# OpenCore Tahoe — ThinkPad X1 Yoga Gen 6

Sanitized OpenCore EFI for a **Lenovo ThinkPad X1 Yoga Gen 6 (2021)** running
**macOS Tahoe 26.7.3 (25G342)**.

> This is a personal EFI snapshot, not a universal installer. All SMBIOS
> identifiers are blank/zeroed. Generate your own SMBIOS with GenSMBIOS before
> signing in to iCloud, iMessage, the App Store, or any Apple service. No
> warranty is provided; keep a working OpenCore USB before changing anything.

## Hardware

| Component | Details |
| --- | --- |
| Laptop | Lenovo ThinkPad X1 Yoga Gen 6 (2021) |
| CPU | Intel Core i7-1165G7, 4 cores / 8 threads, Tiger Lake |
| GPU | Intel Iris Xe Graphics, 96 EU |
| Memory | 32 GB LPDDR4X-4267 |
| Internal display | 14-inch, 2880 × 1800 |
| Wi-Fi / Bluetooth | Intel AX201 (Wi-Fi 6 / Bluetooth 5) |
| Storage | NVMe SSD (capacity intentionally omitted) |
| macOS | 26.7.3 Tahoe, build 25G342 |
| OpenCore | EFI included; validate with the OpenCore release you use |

Unique identifiers are intentionally removed: SMBIOS serial/MLB/UUID/ROM,
MAC addresses, SSIDs, IP addresses, hostnames, and user paths are not part of
this repository.

## Status

**Working on this build**

- Boot to macOS Tahoe 26.7.3.
- CPU power management (XCPM) with the ThinkPad Performance thermal profile.
- CQL/Lap Mode CPU throttle fix.
- Intel Iris Xe Metal 2 / QE/CI acceleration and the internal 2880 × 1800 panel.
- Wi-Fi via ForbiddenItlwm, with an automatic reconnect helper for the
  post-wake case.
- WhateverXe TGL recovery patches (bounded GPU event-machine recovery loops).
- Battery/charging and keyboard.

**Known limitations**

- Fingerprint reader is not supported by macOS.
- Shutdown can stall when Docker Desktop, Electron apps, iTerm, or OpenCode are
  still running. This is a macOS/launchd shutdown wait, not a kernel panic.
  Use `scripts/reboot-clean.command` and quit heavy apps first.
- The CPU is a 15 W-class part; 28 W-class Geekbench multi-core numbers are not
  expected on this chassis.

**Untested in this repository**

- Audio input/microphone, camera, touchscreen/pen, external display/HDMI,
  Thunderbolt, SD card, AirDrop/Continuity, long-run sleep/wake, and
  hibernation.

See [STATUS.md](STATUS.md) for the full table.

## Included fixes

- **WhateverXe TGL recovery patch** (`patches/whateverxe-tgl-recovery.patch`):
  - Halt-failure fallthrough in `resetGraphicsEngine` now reaches GDRST.
  - GDRST polling is bounded.
  - `IGScheduler5::checkForProgress` and the halt/resume polls are bounded so
    a hung GPU cannot hold WindowServer for 100–2500 seconds.
- **ReYogaSMC 2.2.1**, with CPUFriend removed/disabled.
- Boot argument **`-reynolap`** to clear ThinkPad CQL/Lap Mode at boot.
- Post-install LaunchAgents:
  - `org.b00t0x.reyoga-performance` re-applies `SmartFanMode=3`.
  - `org.b00t0x.wifi-reconnect` reconnects Wi-Fi after wake.
- Optional clean-reboot script for the launchd shutdown stall.

## Quick start

1. Read [docs/install.md](docs/install.md).
2. Generate a **MacBookPro16,2** SMBIOS with GenSMBIOS and fill
   `PlatformInfo > Generic` in `EFI/OC/config.plist`.
3. Copy `EFI` to the EFI system partition and boot.
4. Read [docs/post-install.md](docs/post-install.md) and run
   `./scripts/install-post-install.sh`.
5. Run `./scripts/check-status.command` and test sleep/wake.

## Documentation

- [docs/hardware.md](docs/hardware.md)
- [docs/install.md](docs/install.md)
- [docs/post-install.md](docs/post-install.md)
- [docs/troubleshooting.md](docs/troubleshooting.md)
- [docs/validation.md](docs/validation.md)
- [docs/whateverxe-recovery.md](docs/whateverxe-recovery.md)
- [STATUS.md](STATUS.md)
- [THIRD_PARTY.md](THIRD_PARTY.md)

## Credits

This EFI is built on the work of the OpenCore, Lilu, VirtualSMC, WhateverXe,
ForbiddenItlwm, ReYogaSMC, VoodooI2C, AppleALC, SimpleHDA, USBToolBox, and
related projects. See [THIRD_PARTY.md](THIRD_PARTY.md) for links. Bundled
kexts retain their upstream licenses.

## License

Original documentation and scripts in this repository are released under the
MIT license. Bundled third-party binaries are not relicensed; see
[THIRD_PARTY.md](THIRD_PARTY.md).
