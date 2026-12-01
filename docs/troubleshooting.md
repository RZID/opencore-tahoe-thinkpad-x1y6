# Troubleshooting

## WindowServer watchdog / boot or wake hang

Symptoms:

- The screen freezes at boot or after wake.
- `/Library/Logs/DiagnosticReports/WindowServer-*.ips` contains
  `WATCHDOG`, `Display ... not ready`, and `GPU Busy`.
- `WindowServer_*.userspace_watchdog_timeout.spin` shows
  `IGAccelEventMachine`, `IOSurface`, and `AppleIntelTGLGraphics` frames.

This is a GPU/display recovery hang, not a kernel panic. The included
WhateverXe patch bounds the recovery loops:

- `IGScheduler5::checkForProgress`: 25000 × 100 ms → 10 × 100 ms.
- `IGScheduler5::haltCommandStreamer` and `resumeCommandStreamer`:
  10001 × 10 ms → 10 × 10 ms.

Verify `TGLProgressBailoutReady = Yes`. If the hang still occurs, collect the
`.ips`/`.spin` report and open an issue with the exact frames; do not apply
blind changes.

If the machine is unresponsive, force power. The next boot should be normal.

## CPU stuck at a low clock / low Geekbench score

Check the ThinkPad thermal state:

```sh
ioreg -r -c ThinkVPC -l -w0 | grep '"DYTC"'
```

If `CQL = Yes` or `lapmode = Yes`, the firmware is applying the lap-mode
throttle. The EFI uses `-reynolap` to clear it at boot. ReYogaSMC 2.2.1 is
required; older YogaSMC versions do not have the fix.

If `PerfMode = Balance`, set Performance:

```sh
./tools/set_thermal 3
```

The LaunchAgent re-applies it every 5 minutes. If `PerfMode = Quiet`, the EC
will intentionally run slower; select Performance or Balanced.

Do not use `-reynostp` to hide a thermal problem. Check the vents and use a
hard surface.

## Wi-Fi does not return after wake

Run the manual toggle:

```sh
networksetup -setairportpower en0 off
sleep 2
networksetup -setairportpower en0 on
```

If that reconnects, the LaunchAgent is the right fix. Check:

```sh
launchctl print gui/$(id -u)/org.b00t0x.wifi-reconnect
tail -20 tools/wifi-reconnect.log
ifconfig en0
```

If `en0` is not your Wi-Fi interface, edit `scripts/wifi-reconnect.sh` and
reinstall the agent. If the network is not in the preferred-network list, join
it once manually in System Settings.

## Shutdown stall

A `.shutdownStall` report is not a panic. The spindump usually shows `launchd`
waiting for an application, a login shell, Docker, or an Electron helper.
Common blockers in this setup were iTerm/OpenCode shells and Docker Desktop.

Mitigation:

1. Quit Docker, VMs, Chrome, and other heavy apps.
2. Run `./scripts/reboot-clean.command`.
3. If the machine still stalls, wait ~30 seconds; if it remains stuck, force
   power.

The clean-reboot script closes iTerm/OpenCode/login shells. It deliberately
does not kill Docker/VM/Chrome automatically; save your work and quit them
first.

## No graphics acceleration

Check:

```sh
./scripts/check-status.command
```

If `TGLAcceleratorAdmissionReady` is `No`, inspect the WhateverXe admission
properties and the boot arguments. `-allow3d` must be present and
`-disablegfxfirmware` selects the patched recovery path. If a patch
qualification fails, the driver refuses to admit the accelerator rather than
running a half-patched GPU; the system may fall back to software rendering.

## iServices / App Store / iMessage

Generate a unique SMBIOS for `MacBookPro16,2`. Do not reuse the placeholders
or another machine's values. Sign in only after the SMBIOS is set.

## NVRAM

Do not reset NVRAM as a troubleshooting step on this ThinkPad. Keep a
known-good OpenCore USB and a backup of the EFI. The config includes
`ResetNvramEntry.efi` for recovery, not for routine use.
