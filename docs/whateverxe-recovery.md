# WhateverXe TGL recovery patch

The included `WhateverXe.kext` is version 0.8.6 with two recovery fixes for the
Tiger Lake BCS/Blit event-machine hang. The source patch is
[../patches/whateverxe-tgl-recovery.patch](../patches/whateverxe-tgl-recovery.patch).

## Background

The original failure produced a WindowServer userspace watchdog timeout:

- `Display ... not ready`
- `GPU Busy`
- `IGAccelEventMachine` stuck in `eventTimeout`
- `IGScheduler5::checkForProgress` / `resumeCommandStreamer` spins

The kernel did not panic. WindowServer was killed by its watchdog after the GPU
recovery path failed to make progress.

## Fix 1 — halt-failure fallthrough

In `IGHardwareRingBuffer::resetGraphicsEngine`, the donor treats an
unacknowledged ring halt as "nothing to do": it releases forcewake, clears the
engine flag, returns true, and skips GDRST/`processGPUReset`/`endReset`.
The patch keeps the halt test and the successful branch unchanged, but routes
the two failure fallthrough blocks at `0x4367e` and `0x436e1` to the real
GDRST branch at `0x43716`.

The GDRST poll is also replaced by a bounded bridge so bits above bit 7 are
preserved and the poll cannot wait forever.

## Fix 2 — bounded scheduler recovery

The event-timeout path has very long native polls:

| Function | Native limit | Patched limit |
| --- | ---: | ---: |
| `IGScheduler5::checkForProgress` | 25000 × 100 ms (2500 s) | 10 × 100 ms (1 s) |
| `IGScheduler5::haltCommandStreamer` | 10001 × 10 ms (100 s) | 10 × 10 ms (0.1 s) |
| `IGScheduler5::resumeCommandStreamer` | 10001 × 10 ms (100 s) | 10 × 10 ms (0.1 s) |

The byte patches are:

- `0x3803b`: `41 81 fe a8 61 00 00` → `41 81 fe 0a 00 00 00`
- `0x569d0`: `bb 11 27 00 00` → `bb 0a 00 00 00`
- `0x56a86`: `bb 11 27 00 00` → `bb 0a 00 00 00`

The driver qualifies the original bytes and verifies every write. If any
qualification fails, `recoveryOK` becomes false and the accelerator is not
admitted; the system falls back to software rendering instead of running a
half-patched GPU. The readiness property is `TGLProgressBailoutReady`.

## Build

Use the WhateverXe 0.8.6 source tree:

```sh
cd WhateverXe
git apply /path/to/whateverxe-tgl-recovery.patch
python3 tools/build.py --release --output build/fix2
```

The resulting `build/fix2/WhateverXe.kext` is the kext in `EFI/OC/Kexts`.
The release build must pass the repository's stack-budget and CPU tests.

## Limits

Bounding the recovery loops prevents a multi-minute hang; it does not prove
that every GPU workload is bug-free. If a new hang appears, collect the
WindowServer `.ips`/`.spin` report and the `TGLResetPollLive` records. Do not
add blind delays or force GDRST on unrelated engines.
