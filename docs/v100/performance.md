# Performance and cadence

## The short version

1. Cap the real frame rate below what the CPU can hold. On this host, 20 real is the
   usable cap.
2. Generate 3x with the layer's own MVFG. 20 x 3 = 60 shown.
3. Run the panel at 60 Hz for 1:1 presentation, or at 120 Hz for 2:2 presentation.
4. If the 1% low is still poor, reduce CPU work: `draw_scale`, then crowd/traffic density,
   then background processes. Do not raise the refresh rate to chase a CPU limit.
5. Keep VSync and no-tearing on. Do not enable a second frame generator.

## Refresh-rate math

| Real rate | Generation | Shown rate | 60 Hz | 120 Hz |
|---:|---:|---:|---|---|
| 20 | 3x | 60 | 1:1, clean | 2:2, clean |
| 20 | 4x | 80 | VSync pulls to 60, uneven | 3:2, uneven |
| 30 | 4x | 120 | 2:1, not clean with VSync | 1:1, clean if the CPU can hold 30 real |

The host cannot hold 30 real, so 30 x 4 is not a practical target here. 20 x 4 is also not
recommended: 80 shown does not divide evenly into 60 or 120.

A 20 fps cap uses a 50 ms frame slot. If a frame takes 55 ms, it misses its slot and is
presented about 100 ms later. That is why the average can be close to 60 while the 1% low
is around 10. The fix is to shorten the worst CPU frame, not to increase the present rate.

## Settings that matter

| Setting | Value | Why |
|---|---|---|
| `frame_rate` | `20` | Caps the real rate at a level the CPU can sustain. |
| `frame_generation` | `3x` | 20 x 3 = 60 shown. |
| `frame_generator` | `mvfg` | Uses the layer's own generator; no external injection. |
| `upscaler` | `fsr` | Keeps GPU cost low on the V100. |
| `upscaler_mode` | `quality` | Good balance; lower modes may look soft. |
| `draw_scale` | `30%`, then `20%` if needed | Directly reduces CPU draw submission. |
| `crowd_density` | `25%` | Lower only if the 1% low is still poor. |
| `traffic_density` | `25%` | Lower only if the 1% low is still poor. |
| `LARP_VSYNC` | `1` | Prevents tearing. |
| `LARP_NO_TEARING` | `1` | Keeps presentation clean. |

`draw_scale` 20% can make distant objects pop in. Revert to 30% if that is worse than the
stutter you were trying to fix.

## Where the values live

There are three settings locations and one command-line profile. They can disagree:

1. `<package-dir>\Run-Pascal.cmd` sets `LARP_*` environment variables. These override the
   game's `settings.ini` for that launch.
2. `<game-root>\settings.ini` is the game's own settings file.
3. `%LOCALAPPDATA%\larp\data\<profile-id>\settings.ini` is the runtime settings file.
4. `%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini` is the GUI launcher's picture
   profile. It is not on the USB drive and is not read by `Run-Pascal.cmd`.

Pick one launch path and keep the values consistent. For tuning, `Run-Pascal.cmd` is the
most reproducible: it uses the package's own folder and does not depend on the GUI profile.

Relevant `Run-Pascal.cmd` values on the test bench:

```bat
set "LARP_UPSCALER=fsr"
set "LARP_UPSCALER_SCALE=0.7"
set "LARP_FRAME_GENERATOR=mvfg"
set "LARP_FRAME_GENERATION=3x"
set "LARP_FRAME_RATE=20"
set "LARP_VSYNC=1"
set "LARP_NO_TEARING=1"
set "LARP_SUBRENDER_WORKERS=6"
set "LARP_IN_WORLD_PIPELINE_WORKERS=2"
set "LARP_KEPT_MIPS_MB=4096"
```

## External frame generation and upscaler checks

If you use OptiScaler or another external layer, make sure it is not generating frames on
top of MVFG. Double generation causes ghosting and uneven cadence.

Check these values in `OptiScaler.ini`:

```ini
[FrameGen]
Enabled = false

[CAS]
Enabled = false

[Sharpness]
OverrideSharpness = false
```

Also check:

- `Fsr4Preset = auto`
- `LogToFile = false`
- `OverrideVsync = true`
- `Fsr4ForceEnableInt8 = 1`

Keep `Fsr4ForceEnableInt8 = 1` on this card. Do not enable external FG just because the
overlay says it is available; the layer's MVFG is already doing the work.

## How to measure

1. Use the same route and the same time of day. Warm the shader cache first.
2. Play for 2-3 minutes, then press the performance HUD key (F9 in this package).
3. Record:
   - real fps
   - shown fps
   - 1% low
   - real frame time
   - GPU ms
   - draws/frame
4. Change one thing at a time. Revert if the new result is worse.

## Tuning order

1. Cap at 20 real, 3x, 60 Hz. Confirm real is 20 and shown is near 60.
2. If real is below 20, lower `draw_scale` from 30% to 20%.
3. If real is 20 but the 1% low is still around 10, lower crowd/traffic density from 25%
   to 20%.
4. If it is still poor, close background apps and add Defender exclusions for the package
   and cache folders.
5. If it is still poor after that, the remaining levers are hardware: memory speed (mixed
   3200/2400 modules run at 2400 here) and CPU. More refresh rate will not help.

## What to expect

- 20 x 3 at 60 Hz: clean cadence when every slot is hit. A shown rate of 58 means two
  slots were missed; the 1% low tells you how bad the misses were.
- 20 x 3 at 120 Hz: each shown frame is presented twice. This can look smoother than 60 Hz
  for camera motion, but it does not shorten CPU spikes.
- 30 x 4 at 120 Hz: only useful if the host can hold 30 real. This host cannot.
