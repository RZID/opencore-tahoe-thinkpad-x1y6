# Post-install

These steps reproduce the current state of the EFI. Run them as your normal
user. Do not use `sudo` for the LaunchAgent installation.

## 1. Confirm the EFI and SMBIOS

- `EFI/OC/config.plist` must have your own `SystemSerialNumber`, `MLB`,
  `SystemUUID`, and `ROM`.
- `SystemProductName` should remain `MacBookPro16,2`.
- The boot arguments should include `-allow3d -disablegfxfirmware -igfxdvmt
  -btleadv -vi2c-force-polling -tgldmic -reynolap`.

## 2. Install the helper scripts

```sh
cd ~/Projects/opencore-tahoe-x1y6
./scripts/install-post-install.sh
```

The script:

- Compiles `scripts/set_thermal.c` into `tools/set_thermal`.
- Installs `org.b00t0x.reyoga-performance` with
  `RunAtLoad` + `StartInterval = 300`.
- Installs `org.b00t0x.wifi-reconnect` with `RunAtLoad` +
  `StartInterval = 30`.
- Applies the Performance profile immediately.

If your Wi-Fi interface is not `en0`, edit `scripts/wifi-reconnect.sh` and
reinstall the agent.

## 3. Verify the CPU profile

```sh
ioreg -r -c ThinkVPC -l -w0 | grep '"DYTC"'
```

Expected values:

```text
PerfMode      = Performance
FuncMode      = Desk
CQL           = No
lapmode       = No
SmartFanMode  = 3
```

Use Balanced if you prefer lower surface temperature/fan noise:

```sh
./tools/set_thermal 2
```

To stop the automatic Performance re-apply, unload/remove
`~/Library/LaunchAgents/org.b00t0x.reyoga-performance.plist`.

## 4. Verify whatever is loaded

```sh
kmutil showloaded | grep -E 'WhateverXe|ReYogaSMC|ForbiddenItlwm'
sysctl machdep.xcpm.mode machdep.xcpm.vectors_loaded_count
```

Expected: WhateverXe 0.8.6, ReYogaSMC 2.2.1, ForbiddenItlwm 0.7.0,
XCPM mode 1, one frequency vector loaded. CPUFriend should not appear.

## 5. Verify the GPU recovery patch

```sh
./scripts/check-status.command
```

Expected:

- `TGLAcceleratorAdmissionReady: Yes`
- `TGLRecoverySinglePassReady: Yes`
- `TGLResetDomainPollReady: Yes`
- `TGLProgressBailoutReady: Yes`
- `.gpuRestart` count unchanged unless a real kernel GPU restart occurred.

The patch bounds the scheduler recovery loops. It is not a promise that every
GPU workload is bug-free.

## 6. Wi-Fi after sleep

The `wifi-reconnect` agent checks `en0` every 30 seconds. If the interface has
no IPv4 address, it toggles Wi-Fi off/on. The network must already be in the
preferred-network list.

Manual test without sleeping:

```sh
networksetup -setairportpower en0 off
sleep 2
networksetup -setairportpower en0 on
```

The connection should return within a few seconds. If it does not, the driver
or the preferred-network state needs attention.

## 7. Sleep/wake test

1. Sleep the machine.
2. Wake it.
3. Wait up to 30 seconds for Wi-Fi.
4. Run `./scripts/check-status.command`.
5. Check for new `.gpuRestart` reports and any WindowServer watchdog report.

The GPU fix2 patch and the Wi-Fi agent are intended to handle this path.

## 8. Shutdown / reboot

The launchd shutdown wait is usually caused by user apps, not by WhateverXe.
Quit Docker Desktop, VMs, Chrome, and other heavy apps first. Then:

```sh
./scripts/reboot-clean.command
```

It closes iTerm/OpenCode and the user login shells, then reboots. It prompts
for an administrator password. Save your work before running it.

## 9. Spotlight and background load

Large build and benchmark directories are excluded from indexing with
`.metadata_never_index` in this repository's `WhateverXe/build`, `tools/gb6`,
and `tools/reyoga-2.2.1` (when those directories exist on your machine).
Add the same empty file to any other large build/VM/Docker data directory if
Spotlight causes sustained CPU load.

## 10. Thermal policy

- Do not add `-reynostp`.
- Do not raise PL1/PL2 manually.
- Keep the vents clear and use a hard surface.
- The Performance profile is a firmware profile, not an overclock.
- If the machine is hot or the fan is intrusive, use Balanced.

## 11. Do not reset NVRAM

Keep the OpenCore boot entry. Do not use the NVRAM reset entry unless you have
a known-good OpenCore USB and a recovery plan.
