## Notes

Thanks to the [OpenCrystalCaves](https://github.com/OpenCrystalCaves/OpenCrystalCaves) team for the game, and to Apogee Software for the original Crystal Caves.

This is a build of the development version from 22 December 2026, which fixes many bugs in the last release, 0.7.0. It comes with the shareware episode, Troubles with Twibbles. Progress is saved each time you finish a cave, in `conf/`; choose Continue Game to pick it up.

If you own the full game ([Steam](https://store.steampowered.com/app/358260/Crystal_Caves/), [GOG](https://www.gog.com/game/crystal_caves)), copy the files whose names start with `CC2` into `opencrystalcaves/`, keeping their names in capitals. The menu then offers Choose Episode. Episode 2 is unfinished in OpenCrystalCaves and episode 3 can't be played yet.

## Controls

| Button | Action |
|--|--|
| D-Pad / Left Stick | Move, menu navigation |
| A | Jump, select |
| B / X | Shoot, use, select |
| Y | Switch between the new and original look |
| Start | Menu / back |
| Select | Pause |

The in-game instructions name the keyboard keys: Z is A, and X is B.

## Compile

OpenCrystalCaves needs CMake, SDL2, SDL2_mixer and a compiler with C++20's `std::format`, such as GCC 13:

```bash
git clone --recursive https://github.com/OpenCrystalCaves/OpenCrystalCaves
cd OpenCrystalCaves
git checkout 518827b583deded3ee737ee136aa4ae572c50a1f
git submodule update --init
cmake -S occ -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --target occ
strip build/build/occ
cp build/build/occ opencrystalcaves.aarch64
```

The port itself is built with GCC 12, using fmt in place of `std::format`.
