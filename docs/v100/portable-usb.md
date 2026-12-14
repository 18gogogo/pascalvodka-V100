# Portable USB drive

## Capacity

The package plus cache is large. On this host, the folder was about 220 GiB after
trimming; a 256 GB drive formatted NTFS is about 238 GiB, which leaves roughly 17 GiB
free with the cache included. Copying without the cache leaves about 24 GiB free, but the
first launch rebuilds the cache (about 7 GiB) and the free space returns to roughly 17 GiB.

Treat 20 GB free as a practical minimum. A 512 GB drive is the long-term recommendation.
If the old drive stays connected, point the cache at the old drive instead of filling the
new one.

## What to keep

- Keep the game/package files.
- Keep `vodka-cache` if you have room; it saves a 10-30 minute rebuild.
- Keep the mesh `.dxil` files and their `.meta` companions. Do not delete them; they are
  not a disposable cache.
- Do not copy saves, logs, screenshots or personal files into a public repository.

## Copying

Close the game and the launcher first. Then copy the folder. This example excludes the
cache to save space; remove the `/XD` part if you want to copy it too:

```bat
robocopy "<old-root>" "<new-root>" /E /COPY:DAT /DCOPY:DAT /R:1 /W:1 /XD "<old-root>\vodka-cache" /NFL /NDL /NJH /NJS /NP
```

After the copy:

1. Verify the file count and total size on both sides.
2. Change the new drive's letter only after the copy is complete.
3. Run the package's path-fix script from the **new** copy, after the final letter is set.
4. Launch once and let the cache rebuild if you excluded it.
5. Keep the old drive unchanged until the new one has been tested.

## Drive letters and paths

- The command-line launcher follows its own folder. If the new drive is the same letter
  and the folder structure is identical, it should work without edits.
- The GUI launcher stores absolute paths in
  `%APPDATA%\app.skuza.vodka\launcher-config.json`. Run the path-fix script after the drive
  letter is final so those paths point at the new copy.
- The path-fix script also updates `game-path.txt`, the Windows GPU preference and desktop
  or Start-menu shortcuts that still point at an old drive.
- If you change the drive letter later, run the path-fix script again. Running it before
  the final letter leaves the GUI pointing at a stale path.

## GUI profile versus command-line profile

The GUI's picture profile is stored in
`%APPDATA%\app.skuza.vodka\data\<profile-id>\settings.ini`. It is on the Windows system
drive, not on the USB drive, so it does not travel with the copy. On a new machine, either:

- set the GUI profile again (20 real, 3x, MVFG, FSR quality, draw scale 30% or 20%), or
- use `Run-Pascal.cmd`, which sets the values through environment variables and follows
  the package folder.

Using one path consistently avoids a situation where the GUI says one thing and the
command line does another.

## Display refresh rate

60 Hz and 120 Hz are Windows and monitor settings, not files on the USB drive. Set them on
each machine. The refresh-rate helper in this folder can switch between the two:

```bat
Toggle-RefreshRate.cmd -Target 60
Toggle-RefreshRate.cmd -Target 120
```

Close the game before switching. The helper refuses to change the mode while a known
launcher process is running.

## First launch on the new drive

The first launch can take 10-30 minutes while pipelines rebuild. This is normal. If the
cache was copied, the first launch should be much shorter. If something looks wrong, run
the package's install check before changing settings.
