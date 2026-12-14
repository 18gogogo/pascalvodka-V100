# Novice checklist

This is the short, click-by-click version. It assumes the package is already installed and
the game has been launched at least once. Replace every `<...>` placeholder with your own
path or profile id.

## Before you start

1. Close the game and the launcher. Check Task Manager if you are not sure.
2. Make a backup folder and copy these files into it:
   - `Run-Pascal.cmd`
   - `<game-root>\settings.ini`
   - `%LOCALAPPDATA%\larp\data\<profile-id>\settings.ini`
   - `%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini`
3. Write down the current refresh rate from Windows Settings > System > Display >
   Advanced display.

## A. Restore `draw_scale` to 30%

Use this if 20% looks worse than the stutter you were trying to fix.

1. Open File Explorer and go to your backup folder.
2. Copy `settings.game.ini` to `<game-root>\settings.ini`. Confirm overwrite.
3. Copy `settings.data.ini` to
   `%LOCALAPPDATA%\larp\data\<profile-id>\settings.ini`. Confirm overwrite.
4. Copy `gui-picture-settings.30.ini` to
   `%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini`. Confirm overwrite.
5. Open each file with Notepad and find the line `draw_scale`. It should read
   `draw_scale = 30%`.
6. If you do not have the backup files, edit the line in all three files from `20%` to
   `30%`. Do this while the game is closed.
7. Launch and test. If you want to go back to 20%, edit the same three lines again.

## B. Try 120 Hz and compare

Use this only as a comparison. It changes cadence, not CPU spike length.

1. Close the game and launcher.
2. Open the package folder.
3. Double-click `Toggle-RefreshRate.cmd` to toggle, or open Command Prompt in that folder
   and run:

   ```bat
   Toggle-RefreshRate.cmd -Target 120
   ```

4. The screen may go black for a few seconds. Wait.
5. Verify in Windows Settings > System > Display > Advanced display that the refresh rate
   is 120 Hz.
6. Launch with `Run-Pascal.cmd`. Play the same route for 2-3 minutes.
7. Press the performance HUD key (F9 in this package) and record:
   - real fps
   - shown fps
   - 1% low
   - GPU ms
8. Compare with the 60 Hz result. If 120 Hz is worse, switch back:

   ```bat
   Toggle-RefreshRate.cmd -Target 60
   ```

At 20 real and 3x, 120 Hz shows each frame twice (2:2). That can look smoother for camera
motion, but the 1% low is still a CPU number. Do not expect it to improve.

## C. Stop background programs and add Defender exclusions

1. Before playing, run the background booster, or close the programs you do not need from
   Task Manager.
2. If you use remote desktop to control the machine, do **not** stop that service.
3. If you use containers, expect them to stop. Save your work first.
4. Add Defender exclusions once, from an elevated PowerShell window:

   ```powershell
   Add-MpPreference -ExclusionPath '<game-root>'
   Add-MpPreference -ExclusionPath '<cache-dir>'
   ```

   Or use the helper:

   ```powershell
   .\scripts\Add-DefenderExclusions.ps1 -Path '<game-root>','<cache-dir>'
   ```

5. When Windows asks for permission, click Yes.
6. Verify:

   ```powershell
   Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
   ```

7. Keep Defender real-time protection on. Exclude only the game/package and cache folders.
8. Launch with `Run-Pascal.cmd` and test the same route.

## D. Record the result

Write down one row per test:

| Date | Refresh | Draw scale | Real | Shown | 1% low | GPU ms | Notes |
|---|---:|---:|---:|---:|---:|---:|---|
| | 60 | 30% | | | | | |
| | 60 | 20% | | | | | |
| | 120 | 30% | | | | | |

Change one variable at a time. If a change makes the experience worse, use the rollback
steps and go back to the last good row.

## Safety rules

- Do not delete mesh `.dxil` files or their `.meta` companions.
- Do not exclude a whole drive in Defender.
- Do not stack two frame generators.
- Do not change the refresh rate while the game is running.
- Keep the old USB drive until the new one has been tested.
