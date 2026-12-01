# Installation

## Before you start

- Back up your working EFI and your data.
- Keep a bootable OpenCore USB. Do not rely on the internal ESP alone.
- Do **not** reset NVRAM on a ThinkPad unless you have a known-good recovery
  path. The included `ResetNvramEntry.efi` is a tool, not a required step.
- This EFI is sanitized. It will not have working iServices until you generate
  your own SMBIOS.

## 1. Generate SMBIOS

Use GenSMBIOS for **MacBookPro16,2** and write these fields into
`EFI/OC/config.plist` under `PlatformInfo > Generic`:

- `SystemSerialNumber`
- `MLB`
- `SystemUUID`
- `ROM`

Keep `SystemProductName = MacBookPro16,2` and the existing CPUID emulation
(`Kernel > Emulate > Cpuid1Data = 0x000706E5`). The CPUID spoof is required for
the MacBookPro16,2 power-management profile and integrated graphics.

Do not use another person's serial or a generated value from an unknown source.

## 2. BIOS

Use UEFI boot. The exact ThinkPad BIOS menu names vary, but the relevant
settings are:

- Secure Boot: disabled.
- Fast Boot: disabled.
- CSM/Legacy boot: disabled.
- CFG Lock: unlock it in BIOS if available; `AppleXcpmCfgLock` is enabled for
  boards where the lock cannot be disabled.
- VT-d/IOMMU: keep the setting that matches your OpenCore quirks and test USB
  and Thunderbolt after changes.
- Thunderbolt security: this EFI does not implement Thunderbolt tunnelling;
  USB-C DisplayPort operation is untested.

## 3. Copy the EFI

Copy the entire `EFI` directory to the EFI system partition, preserving the
`BOOT` and `OC` structure. Keep a backup of the previous EFI.

The included drivers are:

- `OpenRuntime.efi`
- `HfsPlus.efi`
- `OpenCanopy.efi`
- `apfs_aligned.efi`
- `ResetNvramEntry.efi`

## 4. Boot arguments

The config uses:

```text
-allow3d -disablegfxfirmware -igfxdvmt -btleadv -vi2c-force-polling -tgldmic -reynolap
```

- `-allow3d` enables Metal acceleration. Removing it is a diagnostic software
  fallback, not a fix.
- `-disablegfxfirmware` selects the WhateverXe/TGL recovery path.
- `-igfxdvmt` reserves DVMT memory for the iGPU.
- `-btleadv` and `-vi2c-force-polling` are for Bluetooth/I2C on this platform.
- `-tgldmic` is for the internal microphone path.
- `-reynolap` clears the ThinkPad CQL/Lap Mode state at boot.

Do not add `-reynostp`; the EC thermal protection must stay enabled.

## 5. Kexts

The EFI loads, in order:

- Lilu, VirtualSMC and SMC plugins.
- VoodooI2C/VoodooI2CHID and VoodooPS2.
- USBPorts/USBToolBox, XHCI-unsupported.
- WhateverXe.
- ReYogaSMC 2.2.1.
- ForbiddenItlwm, IntelBluetoothFirmware, BlueToolFixup, BTLEAdvFixup.
- AppleALC, SimpleHDA, TGLDmic.
- AMFIPass, BrightnessKeys, ECEnabler, NVMeFix, RestrictEvents.

CPUFriend and CPUFriendDataProvider are **not used** and are not included.
ReYogaSMC handles the ThinkPad EC/thermal profile instead.

## 6. WhateverXe

`EFI/OC/Kexts/WhateverXe.kext` is the 0.8.6 release with the TGL recovery
patches described in [whateverxe-recovery.md](whateverxe-recovery.md). If you
replace it with an unpatched upstream build, the BCS/event-machine recovery
paths are unbounded and the original WindowServer hang can return.

The patch file is in `patches/whateverxe-tgl-recovery.patch`.

## 7. First boot

Boot in verbose mode if needed, but the shipped config has
`Misc > Debug > Target = 0`. After reaching the desktop:

1. Verify acceleration in System Information / `system_profiler`.
2. Check that `WhateverXe`, `ReYogaSMC`, and `ForbiddenItlwm` are loaded.
3. Continue with [post-install.md](post-install.md).

If the accelerator is not admitted, the machine may fall back to software
rendering. Do not mistake that for a successful install; inspect
`TGLAcceleratorAdmissionReady` and the WhateverXe logs/properties.
