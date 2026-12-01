# Validation

These results are from one ThinkPad X1 Yoga Gen 6 and are provided as context,
not as a guarantee. The benchmark ran while other desktop apps were active, so
the absolute numbers are conservative.

## CPU

Geekbench 6.5.0 (CPU, `taskpolicy -a`, AC power):

| State | Single-core | Multi-core |
| --- | ---: | ---: |
| Before CQL/thermal fix | 656 | 3607 |
| After CQL/thermal fix + Performance profile | **1568** | **4317** |

Reference ranges:

- i7-1165G7 at 28 W: roughly 1800–2000 single / 5000–6200 multi.
- 15 W-class ThinkPad: roughly 1500–1700 single / 4000–5000 multi.

The machine is a 15 W-class convertible. The remaining gap to the 28 W
reference is expected; the abnormal CQL/Lap Mode throttle is gone.

Quick CPU throughput check (OpenSSL, app QoS):

| Test | Before | After |
| --- | ---: | ---: |
| AES-256-CBC | ~0.3–0.5 GB/s | **~1.28 GB/s** |
| SHA-256 | ~30–60 MB/s | ~50–120 MB/s |

## Thermal

After the multi-core benchmark:

- `pmset -g therm`: `CPU_Speed_Limit = 100`.
- `machdep.xcpm.cpu_thermal_level = 0`.
- No thermal/throttle/overheat entries in the unified log for the window.
- DYTC `STP = No` (protection available, not triggered).
- ReYogaSMC reports `PerfMode = Performance`, `CQL = No`, `lapmode = No`.

This does not replace a long thermal soak. Do not disable STP.

## GPU / WhateverXe

- `TGLAcceleratorAdmissionReady = Yes`.
- `TGLRecoverySinglePassReady = Yes`.
- `TGLResetDomainPollReady = Yes`.
- `TGLProgressBailoutReady = Yes`.
- `.gpuRestart` reports remained at 43 in the validation session; no new
  WindowServer watchdog report after the fix2 boot.
- One boot was not enough to prove the boot-hang path is eliminated. Repeat
  reboot and sleep/wake cycles and keep any new `.ips`/`.spin` reports.

## Wi-Fi

- ForbiddenItlwm 0.7.0, firmware reported by the driver.
- Manual `networksetup -setairportpower en0 off/on` reconnected successfully.
- `org.b00t0x.wifi-reconnect` is installed with a 30-second interval.
- Long-run sleep/wake validation is still recommended.

## Reproduce the CPU result

```sh
cd ~/Projects/opencore-tahoe-x1y6
/usr/bin/caffeinate -dimsu /usr/sbin/taskpolicy -a \
  "/path/to/Geekbench 6.app/Contents/Resources/geekbench6" --cpu
```

Use AC power, close heavy apps, and keep the machine on a hard surface. Compare
only Geekbench 6 results with other Geekbench 6 results; the current Geekbench
Browser default is Geekbench 7 and is not directly comparable.

## Reproduce the status

```sh
./scripts/check-status.command
```

For the GPU properties:

```sh
ioreg -l -w0 | grep TGL
ls /Library/Logs/DiagnosticReports/*.gpuRestart | wc -l
```
