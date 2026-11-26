# VIctory on an RTX 5070 Ti

A setup guide for running VIctory, a compatibility layer that runs an Xbox Series
title natively on Windows from files the user supplies, on an NVIDIA GeForce
RTX 5070 Ti (16 GB).

**This repository contains no game files, code or assets.** You need your own
copy of the game. It is not affiliated with or endorsed by the game's developer
or publisher.

## Run the codec_d Windows build

Download and extract the Windows x64 ZIP from the
[private releases](https://github.com/codec-d/cool_fox/releases/latest). Open
PowerShell in the extracted folder and point the launcher at your own complete
Xbox dump.

```powershell
$env:VICTORY_GAME_DIR = 'D:\Games\MyDump'
.\Play-VIctory.cmd pareto-residency
```

The launcher selects Series S and the RTX-tested residency settings. It builds
its shader cache locally under `%LOCALAPPDATA%\VIctory\cache-pareto`. Set
`VICTORY_CACHE_DIR` to reuse an existing cache outside the checkout.

Requirements: Windows x64, an AVX2 CPU, and a Direct3D 12 GPU with shader model
6.6 and mesh shader support. The RTX 5070 Ti meets the GPU requirement.

To build from this checkout, install the pinned Rust toolchain and the MSVC C++
build tools with a Windows SDK, then run
`cargo build --release --locked -p victory`. The same launcher finds
`target\release\victory.exe`.

## Settings used on this machine

Early runs showed contour banding (flat rings in gradients). It went away with
the three speed shortcuts turned off. The launcher sets them like this, and
every one can be overridden from PowerShell before launch:

| Variable | Shipped | Used here | Notes |
|---|---|---|---|
| `VICTORY_THIN` | 1 | 0 | Not documented in the README. |
| `VICTORY_LEVELS_ON_DEMAND` | 1 | 0 | Not documented in the README. |
| `VICTORY_TEXTURE_NO_WAIT` | 1 | 0 | Not documented in the README. |
| `VICTORY_CACHE_DIR` | `cache-pareto` | `cache-quality` | Separate cache, so banded entries are never reused. |

Which of the three flags fixed the banding is not yet known. Turning all three
off also seems to cost frame rate. To find out, set one back to `1` at a time
with a fresh cache folder for each test, and note the lowest fps and where the
rings return.

```powershell
$env:VICTORY_GAME_DIR = 'D:\Games\MyDump'
$env:VICTORY_CACHE_DIR = "$env:LOCALAPPDATA\VIctory\cache-test"
$env:VICTORY_THIN = '0'
$env:VICTORY_LEVELS_ON_DEMAND = '1'
$env:VICTORY_TEXTURE_NO_WAIT = '1'
.\Play-VIctory.cmd pareto-residency
```

Variables set in PowerShell last only in that window.

## NVIDIA settings worth checking

These are general tips and have not been measured with this build.

- Update to a current Game Ready or Studio driver. Mesh shader and SM 6.6
  paths are driver-sensitive, and a new driver means a slow first run while
  pipelines rebuild.
- NVIDIA Control Panel > Manage 3D settings > Power management mode: Prefer
  maximum performance.
- NVIDIA Control Panel > Shader Cache Size: raise it, or set it to unlimited.
- Windows Settings > System > Display > Graphics: set the runner to High
  performance. Turn off HDR and Auto HDR when testing colors.
- Close overlays (Steam, Discord, GeForce overlay, Afterburner/RTSS, recorders)
  while testing. They hook the swapchain and take VRAM.
- The card has 16 GB of VRAM. Heavy scenes with lots of textures may push it,
  so close other GPU-heavy programs.
- The first run after a new driver or a new build stutters while pipelines are
  made. Keep one persistent cache folder and do not delete it between runs.

## Where it stands (2026-11-26)

Reported from one machine: Windows, RTX 5070 Ti, codec_d build. These are
observations, not benchmarks.

| Scene | Frame time | FPS | Draws/frame |
|---|---|---|---|
| Prison bunk room, cold cache | 240 ms | 4 | 5517 |
| Prison hallway, cache warming | 48.5 ms | 21 | 4548 |
| Close-up cutscene | 33.3 ms | 30 (likely a cap) | 1657 |
| Some scenes with the quality flags off | not measured | dips to about 6 | not measured |

Known issues seen on this machine:

- Contour banding, washed color, purple speckle and black holes with bright
  halos appeared with the shipped speed flags. Banding was fixed by the
  quality settings above. The other artifacts have not been retested one by one.
- Pale blue rectangles and blocky white patches still appear in some frames,
  for example in the sky and on clothing. This looks like tiles or texture
  blocks that have not loaded or decoded properly.
- Random dips to about 6 fps. It is not yet known whether they are cache
  warm-up, texture waiting, or VRAM pressure.

## Reference: results on an AMD card

The upstream AMD fork's author measured on a Radeon RX 7900 XTX (24 GB) with an
Intel i9-12900K and 64 GB of RAM at 1440p, in November 2026. They are included
for scale only. They do not predict RTX 5070 Ti performance.

| Scene | Frame time |
|---|---|
| Menus, videos, loading screens | 30 fps |
| Prologue, indoors | 50-75 ms (13-20 fps) |
| First mission with the boat | 46-53 ms (19-22 fps) |
| Street chase, many cars and people | 100-165 ms (6-10 fps) |
| Outdoors on foot, the camp | 60-90 ms |
|
