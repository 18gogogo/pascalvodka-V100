# Rollback

## Back up before changing anything

Close the game and the launcher. Copy these files somewhere outside the package:

- `<package-dir>\Run-Pascal.cmd`
- `<game-root>\settings.ini`
- `%LOCALAPPDATA%\larp\data\<profile-id>\settings.ini`
- `%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini`
- `OptiScaler.ini` if you use it

Give the backup folder a date and a short label, for example `backup-YYYYMMDD-profile`.
Do not put the backup inside a public repository.

## Restore `draw_scale` to 30%

The value can appear in three files. Change all three, or copy the matching backups back.
Close the game first; it may rewrite its settings on exit.

1. `<game-root>\settings.ini`
2. `%LOCALAPPDATA%\larp\data\<profile-id>\settings.ini`
3. `%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini`

Find:

```ini
draw_scale = 20%
```

Change to:

```ini
draw_scale = 30%
```

Verify with Notepad or:

```powershell
Select-String -Path '<file>' -Pattern '^draw_scale'
```

If you only change one file, the GUI and the command-line launch can disagree. Change all
three, or standardise on one launch path.

## Restore the refresh rate

Close the game, then run one of:

```bat
Toggle-RefreshRate.cmd -Target 60
Toggle-RefreshRate.cmd -Target 120
```

The helper reads the current mode, applies the requested mode and verifies it. A short
black screen is normal. If the request fails, check that the monitor and cable support the
mode; the helper reports the Windows result code.

## Remove Defender exclusions

In an elevated PowerShell window:

```powershell
Remove-MpPreference -ExclusionPath '<game-root>'
Remove-MpPreference -ExclusionPath '<cache-dir>'
Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
```

The last command should no longer list the removed paths.

## Restore external upscaler/frame-generation settings

If you changed `OptiScaler.ini` and want the previous behaviour back, restore your backup.
The settings used for the tuned profile were:

```ini
[FrameGen]
Enabled = false

[CAS]
Enabled = false

[Sharpness]
OverrideSharpness = false
```

Plus `Fsr4Preset = auto`, `LogToFile = false`, `OverrideVsync = true` and
`Fsr4ForceEnableInt8 = 1`.

Do not enable external frame generation while the layer's MVFG is active. Pick one.

## If the game does not start after a change

1. Close the game and launcher.
2. Check that `<package-dir>\game-path.txt` points at the folder that contains the title's
   executable.
3. Check the GUI launcher config:
   `%APPDATA%\app.skuza.vodka\launcher-config.json`.
4. Run the package's path-fix script from the package folder after the final drive letter
   is set.
5. Check that the cache folder exists and is writable.
6. If you deleted mesh `.dxil` files, restore them from your backup. Do not delete the
   remaining ones to "fix" a problem.
7. Restore `Run-Pascal.cmd` and the settings files from the backup, then try again.

## Last-resort rollback

If the tuned profile is worse than the previous one, restore the whole backup set:

- `Run-Pascal.cmd`
- the game settings file
- the local runtime settings file
- the GUI picture profile
- `OptiScaler.ini`

Then set the refresh rate back to the value that matched the old profile. Change one thing
at a time when you re-test.
