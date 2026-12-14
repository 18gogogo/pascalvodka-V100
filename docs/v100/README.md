# V100 + low-CPU host: community tuning notes

Community notes for running the layer on an NVIDIA Tesla V100 with a low-core-count CPU.
These are **not** official benchmarks and not a support promise. The fork targets GTX 10
cards; V100 is a different architecture. The notes are published because the CPU-side
limits are useful to anyone whose host is draw-submission bound.

No game files, saves, caches, logs, screenshots, account names, machine names or absolute
user paths are included. Replace every `<...>` placeholder with your own path.

## Test bench

| Part | Detail |
|---|---|
| CPU | AMD Ryzen 3 5400U, 4C/8T, 2.6 GHz |
| RAM | 48 GB DDR4 (32 GB 3200 + 16 GB 2400; runs at 2400) |
| GPU | NVIDIA Tesla V100-PCIE-32GB (compute card, no display output) |
| Output | AMD Radeon integrated GPU, 2560x1600 panel |
| OS | Windows 11 x64 |
| Storage | USB SSD for the package and cache |

The V100 has no display connector. The desktop is driven by the integrated GPU. Keep the
monitor cable on the iGPU and set the Windows GPU preference for `vodka.exe` to high
performance; otherwise the layer may run on the wrong adapter.

## Results (same route, warm cache)

| Profile | Real fps | Shown fps | 1% low | Real frame time | Draws/frame |
|---|---:|---:|---:|---:|---:|
| 30 real, 4x, 120 Hz | 18 | 63 | 13 | 56.3 ms | 3,893 |
| 20 real, 3x, 60 Hz, draw scale 30% | 20 | 58 | 10 | 50.4 ms | 3,822 |
| 20 real, 3x, 60 Hz, draw scale 20% | pending | pending | pending | pending | pending |

The CPU is the limit: the GPU has headroom, but the host cannot submit enough draws per
frame to hold a higher real rate. A 20 fps cap gives a 50 ms slot; one frame that takes
55 ms is pushed to the next slot (~100 ms), which is why the 1% low can read 10 even when
the average is close to 60.

## What worked

- Cap the real rate at 20 and generate 3x: 20 x 3 = 60 shown. At 60 Hz this is 1:1; at
  120 Hz it is 2:2. Both are even cadences.
- Keep VSync on and no-tearing on; do not stack a second frame generator.
- Use the layer's own MVFG generator; turn off any external frame generation.
- Reduce `draw_scale` before raising the refresh rate; the 1% low is CPU-side.
- Stop background CPU/RAM consumers before playing; keep Defender real-time protection
  on but exclude only the package and cache folders.
- Keep the shader cache; it is rebuildable but expensive. Keep the mesh `.dxil` cache.
- Prefer the command-line launcher for reproducible settings; the GUI profile lives in
  `%APPDATA%` and does not travel with the USB drive.

## What did not help

- 30 real, 4x on a 120 Hz panel: real 18, shown 63, 1% low 13; the cadence was uneven.
- 20 real, 4x = 80: at 60 Hz VSync pulls it back to 60; at 120 Hz it is a 3:2 cadence.
- Changing only the refresh rate: it changes cadence, not CPU spike length.
- Deleting the mesh `.dxil` cache: it removes geometry; do not do it.

## Read next

- [Performance and cadence](performance.md)
- [Background load and Defender exclusions](background-and-defender.md)
- [Portable USB drive](portable-usb.md)
- [Rollback](rollback.md)
- [Novice checklist](novice-checklist.md)
