# Background load and Defender exclusions

## Why background load matters

A 4C/8T CPU has little headroom. Browser processes, container runtimes, remote-desktop
services, cloud sync and game launchers all compete for the same cores and memory. On this
host, a browser alone can be dozens of processes and several GB of RAM.

The goal is not to strip Windows down. It is to stop the programs you are not using for the
next hour, and to be able to restore them afterwards.

## A selectable background booster

The companion package used for these notes has a small PowerShell booster with a checklist:

- It lists common candidates: browser, container runtime, remote desktop, VPN, FTP server,
  PDF service, cloud sync, game launchers, chat, recording software, monitoring tools and
  AI agents.
- You tick what you want to stop. It remembers the selection in a profile file.
- It stops processes and, where relevant, services.
- It writes a state file so services can be restored later.
- It never restarts programs for you. Reopen them yourself when you are done.

This is safer than a fixed "kill everything" script, but it still needs judgement:

- **Remote desktop:** if you are connected through it, do not stop that service or you
  will disconnect yourself.
- **Containers:** stopping Docker/WSL stops running containers.
- **Virtual machines:** stopping VMware can force a VM off and lose unsaved work.
- **Fan/monitoring tools:** some control cooling. Do not stop one unless you know the
  fans are managed elsewhere.
- **Chat and recording:** you will not receive messages, and a recording will stop.
- **AI agents:** stopping one ends the current session.

If the booster is not available, use Task Manager and Services manually, and write down
what you stopped so you can restore it.

## Defender exclusions

Windows Defender real-time protection is worth keeping on. The problem is that it scans
newly written shader and cache files while the layer is working. Excluding only the package
and cache folders reduces those scans without turning protection off for the rest of the
machine.

Use an elevated PowerShell window. Replace the placeholders with your own paths:

```powershell
Add-MpPreference -ExclusionPath '<game-root>'
Add-MpPreference -ExclusionPath '<cache-dir>'
```

Verify:

```powershell
Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
```

Remove later:

```powershell
Remove-MpPreference -ExclusionPath '<game-root>'
Remove-MpPreference -ExclusionPath '<cache-dir>'
```

The helper script in this folder does the same thing and checks for duplicates:

```powershell
.\scripts\Add-DefenderExclusions.ps1 -Path '<game-root>','<cache-dir>'
.\scripts\Add-DefenderExclusions.ps1 -Path '<game-root>','<cache-dir>' -Remove
```

Rules:

- Exclude only the game/package folder and the cache folder. Do not exclude a whole drive.
- Keep real-time protection, cloud protection and tamper protection on.
- Adding an exclusion is a security trade-off. Remove it if you stop using the folder.
- The script needs administrator rights. It will refuse to run otherwise.

## Recommended pre-play sequence

1. Close the game and the launcher.
2. Run the background booster and tick the programs you do not need. Untick anything you
   are using to control the machine remotely.
3. Apply.
4. Add or verify the Defender exclusions once; they persist.
5. Launch with `Run-Pascal.cmd` and play the same route for 2-3 minutes.
6. Press the performance HUD key and record the result.
7. After playing, restore the services you stopped and reopen the programs you need.
