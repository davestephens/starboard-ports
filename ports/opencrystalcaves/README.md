# OpenCrystalCaves port

A PortMaster port of [OpenCrystalCaves](https://github.com/OpenCrystalCaves/OpenCrystalCaves),
an open source remake of Apogee's Crystal Caves. It is a native SDL2 game and needs no runtime.
`opencrystalcaves/` is laid out as a port in
[PortMaster-New](https://github.com/PortsMaster/PortMaster-New).

```
opencrystalcaves/           the port
  OpenCrystalCaves.sh       launcher
  port.json, gameinfo.xml, README.md, screenshot.jpg, cover.jpg
  opencrystalcaves/
    opencrystalcaves.ini    gptokeyb2 controls
    licenses/               one LICENSE.<component>.txt per component
    opencrystalcaves.aarch64, media/  built by build.sh (not tracked)
compat/format               stands in for C++20's <format>
build.sh                    builds the game, writes dist/opencrystalcaves.zip and dist/source/
Dockerfile                  arm64 bookworm build image (glibc 2.36; the binary needs 2.34)
starboard-test.sh           copies the built port to a device running Starboard and launches it
```

## Build

```bash
./build.sh
```

It downloads the game and its six submodules at pinned commits and checks their SHA-256s.
googletest is only there because the game's CMake asks for it.

- **Version.** The commit is from 22 December 2026, 54 commits after 0.7.0. Upstream
  no longer lists several of 0.7.0's known bugs, such as getting stuck in the finale and not
  falling in the reverse gravity level. Move to the
  next release when there is one.
- **`std::format`.** The game needs it and bookworm's GCC 12 lacks it, so `compat/format` maps it
  to fmt. The build force-includes it, because one source file uses `std::format` without
  including `<format>`. Drop it when the build image has GCC 13.

The source is not patched. The binary links SDL2, SDL2_mixer and libstdc++ from the system, and
Starboard's rootfs has them all.

## Game data

`media/CC1/` is the shareware episode, as upstream ships it. The game looks for data in its own
folder first, so a player's retail files go beside the binary.

## Display

The game always opens a 960x690 window, which Starboard scales to the screen. It has no
fullscreen mode, so other firmwares would show it at that size.

## Test on Starboard

```bash
./starboard-test.sh [adb-serial]
```

The script copies the port into `Starboard/ports.local/opencrystalcaves` and launches it, so it
needs a Starboard build that knows the sideloaded `local` source.

The screenshot and cover are from the game running in Starboard's rootfs, scaled to 640x480 with
the frame counter removed.
