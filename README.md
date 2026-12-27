# hermit-doom

A clean, modular DOOM implementation written in pure [Hermit](https://github.com/penberg/hermit) (zero custom C shims).

<video src=".github/assets/demo.mp4" controls autoplay loop muted width="640"></video>

*(Direct link: [demo.mp4](.github/assets/demo.mp4))*

## Features

- **100% safe engine core:** `import unsafe` is strictly quarantined to the thin X11 and POSIX clock platform adapters (`src/platform/x11.hm`, `src/platform/clock.hm`).
- **Linear ownership everywhere:** `Wad`, `Textures`, `Level`, `Framebuffer`, `Renderer`, `GameState`, and `X11Display` are `Linear` resources released deterministically on every path.
- **Effect-driven host I/O:** Uses `std.fs.Fs`, `std.process.Process`, and custom `Video`, `Input`, and `Clock` effects so the exact same engine runs interactively on X11 or headlessly in tests and screenshot renders.
- **DOOM Engine:**
  - IWAD loader (`doom1.wad`, Episode 1 `E1M1`–`E1M9`), `PLAYPAL`, `COLORMAP`, `PNAMES`/`TEXTURE1` composite wall textures, animated flats, and `patch_t` sprites.
  - 320×200 software renderer (3× integer-scaled to 960×600 in X11): iterative front-to-back BSP traversal, perspective-correct walls/flats/parallax sky, masked midtextures, depth-buffered sprites, status bar (`STBAR` + `STARMS`), and vector automap.
  - 35 Hz simulation: movement with momentum & wall sliding, step-up, doors/keycards, lifts/floor lowers, level exits, pickups, weapons (Fist, Pistol, Shotgun, Chaingun), barrels, and monster AI (Zombieman, Shotgun Guy, Imp, Demon).

## Module Layout

- `src/math/` — `fixed.hm` (16.16 fixed-point math), `trig.hm` (BAM trig tables & PRNG)
- `src/wad/` — `wad.hm` (WAD archive & zero-copy `Slice<u8, R>` lumps), `textures.hm` (palettes, colormaps, composite textures, flats, sprites)
- `src/level/` — `level.hm` (map geometry & BSP spatial queries)
- `src/render/` — `framebuffer.hm` (320×200 canvas, patch blitter, PPM writer), `renderer.hm` (BSP software renderer, HUD, automap)
- `src/game/` — `actors.hm` (things & weapons), `physics.hm` (collision, LOS, hitscan), `game.hm` (35 Hz simulation)
- `src/platform/` — `platform.hm` (`Video`/`Input`/`Clock` effects), `x11.hm` (X11 backend), `clock.hm` (POSIX monotonic clock), `headless.hm` (test/screenshot handlers)
- `src/main.hm` — CLI entry point
- `src/test_main.hm` — Unit & headless integration test suite

## Building & Running

Requires `hc` in `PATH`, X11 development libraries (`pkg-config x11`), and `doom1.wad` in the repository root.

```bash
make build       # Compile ./hermit-doom
make run         # Launch E1M1 in a 960x600 X11 window
make test        # Build and run unit + E1M1..E1M9 headless tests
make screenshot  # Render E1M1 headlessly to e1m1.ppm
make video       # Record scripted E1M1 demo video to .github/assets/demo.mp4
make gif         # Record scripted E1M1 demo GIF to .github/assets/demo.gif
```

CLI options:
- `--iwad <path>` — path to IWAD (default: `doom1.wad`)
- `--map E1M1` / `-warp 1` — starting Episode 1 map (`E1M1`–`E1M9`)
- `--title` — start on `TITLEPIC`
- `--headless --frames <N> --screenshot <path.ppm>` — headless render & PPM dump
- `--demo --frames <N> --record-rgb <path.rgb>` — scripted E1M1 demo raw RGB24 capture

## Controls

| Key | Action |
|---|---|
| `W`/`S` or `Up`/`Down` | Move forward / backward |
| `A`/`D` | Strafe left / right |
| `Left`/`Right` | Turn left / right |
| `Shift` | Run |
| `Ctrl` or `F` | Fire weapon |
| `E`, `Space`, or `Enter` | Use (open doors / flip switches / respawn) |
| `1`–`4` | Select Fist / Pistol / Shotgun / Chaingun |
| `Tab` | Toggle automap |
| `Esc` or `Q` | Quit |

## Installing `DOOM1.WAD`

To run the game, you need a DOOM IWAD data file. The easiest legal way to get started is the official **DOOM v1.9 Shareware** WAD (`DOOM1.WAD`, containing Episode 1: *Knee-Deep in the Dead*), which id Software released as freely distributable shareware.

```bash
curl -fsSL -o doom19s.zip https://ftp.fu-berlin.de/pc/games/idgames/idstuff/doom/doom19s.zip
unzip -p doom19s.zip DOOMS_19.1 DOOMS_19.2 > dooms19.zip
unzip -o -L dooms19.zip DOOM1.WAD
rm doom19s.zip dooms19.zip
```

Expected SHA-256 for `doom1.wad` (Shareware v1.9, `4,196,020` bytes):
`1d7d43be501e67d927e415e0b8f3e29c3bf33075e859721816f652a526cac771`

> **Note:** `doom1.wad` is copyrighted by id Software / ZeniMax Media (freely distributable as shareware, not open source) and should not be committed to this repository. For a fully open-source IWAD alternative, see [Freedoom](https://freedoom.github.io/).

## License

`hermit-doom` is licensed under the **GNU General Public License, Version 2** (see [LICENSE](LICENSE) and [licenses/doom-license.md](licenses/doom-license.md)), matching id Software's GPL v2 release of the original DOOM source code.
