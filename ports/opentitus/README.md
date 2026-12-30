# OpenTitus port

A PortMaster port of [OpenTitus](https://github.com/peterix/OpenTitus) 0.9.2, a rewrite of the
engine behind Titus the Fox and Moktar. It is native and needs no runtime, but players supply
the original DOS game's files. `opentitus/` is laid out as `ports/opentitus/` in
[PortMaster-New](https://github.com/PortsMaster/PortMaster-New).

```
opentitus/                  the port
  OpenTitus.sh              launcher
  port.json, gameinfo.xml, README.md, screenshot.jpg, cover.jpg
  opentitus/
    licenses/               one LICENSE.<component>.txt per component
    patches/                the changes build.sh makes to OpenTitus and SDL3
    opentitus.aarch64, libs.aarch64/  built by build.sh (not tracked)
    TITUS/, MOKTAR/         where the game's files go (not tracked, never zipped)
build.sh                    builds the game, writes dist/opentitus.zip and dist/source/
Dockerfile                  arm64 bookworm build image
starboard-test.sh           copies the built port to a device running Starboard and launches it
```

## Build

```bash
./build.sh
```

It downloads three files and checks their SHA-256s:

- OpenTitus 0.9.2
- [bmdhacks' SDL3](https://github.com/bmdhacks/SDL/tree/sdl2-backend), at a pinned commit
- the Zig 0.16.0 compiler, as the wheel the Zig project publishes on PyPI

SDL3 and the compiler are set up once in `build/deps`. Delete that folder to redo them.

## Why SDL3 is bundled

OpenTitus is an SDL3 game, and links its own SDL3 into the binary. Starboard hooks SDL2 calls,
so it would see neither the picture nor the controls. bmdhacks' SDL3 passes video and gamepads
to the device's SDL2, and Starboard supports it (`docs/loading.md` in the app's repository).

- `opentitus-0.9.2-system-sdl3.patch` makes the build link a shared SDL3 in place of its own.
- `sdl3-sdl2-backend-keep-sdl2-loaded.patch` stops SDL3 unloading SDL2 while it is in use. It
  comes from PortMaster's Before We Were Dead port.

The game plays its audio through miniaudio, which opens ALSA itself.

## Game files

The game opens its `.SQZ` files by upper case names, so the launcher renames lower case ones.
`FOX.COM` (or `MOKTAR.EXE`) holds the AdLib music, and the game finds it in any case.

`screenshot.jpg` and `cover.jpg` are the title screen from OpenTitus's own repository.

## Test on Starboard

```bash
./starboard-test.sh [adb-serial]
```

The script copies the port into `Starboard/ports.local/opentitus` and launches it, so it needs
a Starboard build that knows the sideloaded `local` source. Put the game's files in
`opentitus/opentitus/TITUS` first. Without them the game only shows how to add them.
