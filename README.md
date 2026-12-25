# SkyLanternsScreenSaver

A screen saver for Windows, written in Rust: paper lanterns released over a lake, floating up and reflected in the water. Monitors
placed one above another show one sky, so the lanterns climb from one screen into the next.

<p align="center">
  <a href="https://github.com/CodeGator/SkyLanternsScreenSaver/actions/workflows/check.yml?query=branch%3Amain"><img alt="Check status" src="https://img.shields.io/github/actions/workflow/status/CodeGator/SkyLanternsScreenSaver/check.yml?branch=main&style=flat-square&label=check&labelColor=16222c&logo=github&logoColor=white"></a>
  <a href="https://github.com/CodeGator/SkyLanternsScreenSaver/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/CodeGator/SkyLanternsScreenSaver?style=flat-square&label=release&labelColor=16222c&color=fad21e"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-fad21e?style=flat-square&labelColor=16222c"></a>
  <br>
  <img alt="Runs on Windows x64" src="https://img.shields.io/badge/runs%20on-Windows%20x64-fad21e?style=flat-square&labelColor=16222c">
  <img alt="Written in Rust" src="https://img.shields.io/badge/written%20in-Rust-fad21e?style=flat-square&labelColor=16222c&logo=rust&logoColor=white">
</p>

<p align="center">
  <a href="https://github.com/CodeGator/SkyLanternsScreenSaver/releases/latest"><img alt="Download SkyLanternsScreenSaver for Windows" height="40" src="https://img.shields.io/badge/Download%20for%20Windows-16222c?style=for-the-badge"></a>
</p>

![Paper lanterns over a lake](docs/images/skylanterns.png)

## Install

Download the `.msi` from the
[latest release](https://github.com/CodeGator/SkyLanternsScreenSaver/releases/latest) and run it,
then choose **SkyLanternsScreenSaver** in Windows' screen saver settings. The
installer is not code-signed, so Windows may warn before running it.

## Build

```powershell
cargo build --release
Copy-Item target\release\SkyLanternsScreenSaver.exe target\release\SkyLanternsScreenSaver.scr
```

Copy `SkyLanternsScreenSaver.scr` somewhere permanent, then right click it and choose
**Install**. Windows runs the file from where it is.

To build the installer (`.msi`), run `tools\build-installer.ps1`. It needs the WiX Toolset v5.
The installer is not code-signed, so Windows may warn before running it.

## Switches

| Switch | Does |
| --- | --- |
| `/s` | Run full screen on every monitor |
| `/p <handle>` | Draw in the preview box |
| `/c` or none | Show the settings |
| `/x` or `/w` | Remove the Run key entry that older versions added |

## Where things are

| Path | Holds |
| --- | --- |
| `src/model.rs` | What moves from one frame to the next |
| `src/scene.rs`, `src/skylanterns.wgsl` | Drawing |
| `src/gpu.rs` | The graphics device |
| `src/saver.rs` | Windows, timer and input |
| `src/solo.rs` | Keeps CodeGator screen savers from running on top of one another |
| `src/startup.rs` | Clears up after the hot corner of older versions |
| `src/host.rs` | Whether the computer is on its battery |
| `src/settings.rs` | The Settings dialog |
| `src/options.rs` | Settings stored in the registry |
| `src/about.rs` | The About window |
| `src/picture.rs` | Saves a picture at each setting: `cargo test --release -- --ignored` |
| `assets/` | The About icon |

## Settings

| Setting | Does |
| --- | --- |
| Quality | Low, Medium or High. Choose a lower one if it stutters or the computer runs hot |
| Lanterns | Few, some or many |
| Breeze | Still, light or brisk |
| Activity | From 1, calm, to 5, lively |
| Go Dark After | 15 minutes, 30 minutes, 1 hour, or never, to protect the display |
| Dim and slow down on battery | Dimmer, and half as much work, while unplugged |

<img alt="The Settings window" src="docs/images/settings.png" width="304">

## Battery

With **Dim and slow down on battery**, the screen saver is dimmer, coarser and draws half as often
while the computer is unplugged.

## License

MIT; see [LICENSE](LICENSE).

Copyright (c) 2026 CodeGator
