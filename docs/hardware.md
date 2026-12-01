# Hardware

| Component | Details |
| --- | --- |
| Laptop | Lenovo ThinkPad X1 Yoga Gen 6 (2021) |
| CPU | Intel Core i7-1165G7 (Tiger Lake-UP3), 4C/8T, 2.8 GHz base, up to 4.7 GHz |
| GPU | Intel Iris Xe Graphics, 96 EU |
| Memory | 32 GB LPDDR4X-4267 |
| Internal display | 14-inch, 2880 × 1800, internal eDP |
| Wi-Fi | Intel AX201, Wi-Fi 6 |
| Bluetooth | Intel AX201 Bluetooth 5 |
| Audio | Intel SST / Realtek ALC287-class codec (platform dependent) |
| Storage | NVMe SSD (capacity omitted) |
| macOS | Tahoe 26.7.3 (25G342) |
| SMBIOS used by this EFI | MacBookPro16,2 |
| CPUID spoof | `0x000706E5` (Ice Lake, to match the MacBookPro16,2 profile) |

## Privacy

The repository intentionally does not contain:

- SMBIOS serial number, MLB, SystemUUID, or ROM.
- MAC addresses, Wi-Fi SSIDs, IP addresses, or hostnames.
- Machine serial numbers, disk serial numbers, or account names.
- Personal file paths.

The EFI `config.plist` has blank/zero SMBIOS fields. Generate your own values
with GenSMBIOS before using Apple services.

## Power and thermal

The X1 Yoga Gen 6 is a 15 W-class laptop. The included EFI selects the
firmware **Performance** DYTC profile through ReYogaSMC. The embedded
controller (EC) still owns thermal protection, including Skin Temperature
Protection (STP). Do not add `-reynostp`; it disables a safety mechanism.

If the machine runs hot, use the Balanced profile:

```sh
./tools/set_thermal 2
```

or disable the `org.b00t0x.reyoga-performance` LaunchAgent.

## BIOS

Use UEFI boot, disable Secure Boot and Fast Boot, and keep the firmware
settings required by your OpenCore configuration. The EFI includes
`AppleXcpmCfgLock` and `AppleXcpmExtraMsrs` for the Tiger Lake CPU. Do not
change the SMBIOS/CPUID emulation unless you understand the matching power
management data.
