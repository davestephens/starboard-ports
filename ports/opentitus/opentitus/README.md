## Notes

Thanks to Eirik Stople, Petr Mrázek and the [OpenTitus](https://github.com/peterix/OpenTitus) team for the engine, to [bmdhacks](https://github.com/bmdhacks/SDL/tree/sdl2-backend) for the SDL3 that runs on SDL2, and to Titus for the original games.

You need the files of the original DOS game. Titus the Fox is sold on [Steam](https://store.steampowered.com/app/711230/Titus_the_Fox/), [GOG](https://www.gog.com/en/game/titus_the_fox_to_marrakech_and_back) and [Epic Games](https://store.epicgames.com/sv/p/titus-the-fox-150ecc).

- **Titus the Fox:** copy its files into `opentitus/TITUS`. They include `LEVEL0.SQZ`, `SPREXP.SQZ` and `FOX.COM`.
- **Moktar:** copy its files into `opentitus/MOKTAR`. They include `LEVEL0.SQZ`, `SPRITES.SQZ` and `MOKTAR.EXE`.

With both, the game asks which to play. For the Amiga music and sounds, copy the Amiga version's files into an `AMIGA` folder inside `TITUS` or `MOKTAR`, and pick them in the options.

Settings and progress are saved in the `opentitus` folder.

## Controls

| Button | Action |
|--|--|
| D-Pad / Left Stick | Move, climb ladders |
| D-Pad Up / A | Jump |
| D-Pad Down / L1 / L2 | Crouch |
| X / R1 / R2 | Pick up and throw |
| Left Stick Up + X | Throw upwards |
| Select | Status |
| Start | Menu |
| A / B | Choose / go back in menus |

## Compile

On Debian bookworm, with `gcc`, `cmake`, `make`, `patch` and [Zig 0.16.0](https://ziglang.org/download/#release-0.16.0):

```bash
git clone https://github.com/bmdhacks/SDL.git -b sdl2-backend
git -C SDL checkout 6057d79baf8321bf190479a699655f06cc2a962f
patch -d SDL -p1 < patches/sdl3-sdl2-backend-keep-sdl2-loaded.patch
cmake -S SDL -B SDL/build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$PWD/deps -DCMAKE_INSTALL_LIBDIR=lib \
    -DSDL_SDL2_BACKEND=ON -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_TEST_LIBRARY=OFF \
    -DSDL_GPU=OFF -DSDL_RENDER_GPU=OFF -DSDL_VULKAN=OFF \
    -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF -DSDL_OFFSCREEN=OFF -DSDL_DUMMYVIDEO=OFF \
    -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=OFF -DSDL_SNDIO=OFF \
    -DSDL_OSS=OFF -DSDL_JACK=OFF -DSDL_DUMMYAUDIO=OFF -DSDL_DISKAUDIO=OFF
cmake --build SDL/build && cmake --install SDL/build --strip

git clone https://github.com/peterix/OpenTitus.git -b v0.9.2
patch -d OpenTitus -p1 < patches/opentitus-0.9.2-system-sdl3.patch
(cd OpenTitus && zig build --release=small -Dtarget=aarch64-linux-gnu.2.36 -Dcpu=baseline \
    -Dversion=0.9.2 --search-prefix ../deps)
mkdir -p libs.aarch64
cp OpenTitus/zig-out/opentitus opentitus.aarch64
cp deps/lib/libSDL3.so.0 libs.aarch64/
```
