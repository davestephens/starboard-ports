#!/bin/bash
# Builds OpenTitus 0.9.2 for aarch64 against an SDL3 that runs on the device's own SDL2, fills
# opentitus/opentitus/ with the binary and library, and zips the port into dist/. dist/source/
# gets the tarballs and patches they were built from.
# On an x86 host, Docker needs arm64 emulation (docker run --privileged --rm tonistiigi/binfmt --install arm64).
set -euo pipefail

here="$(cd -- "$(dirname "$0")" && pwd)"
port="$here/opentitus"
game="$port/opentitus"
work="$here/build"
image=opentitus-build:bookworm

sdl_commit=6057d79baf8321bf190479a699655f06cc2a962f
sdl_tarball=sdl3-sdl2-backend-$sdl_commit.tar.gz
zig_wheel=ziglang-0.16.0-py3-none-manylinux_2_17_aarch64.manylinux2014_aarch64.musllinux_1_1_aarch64.whl

fetch() {
    local name=$1 url=$2 sha256=$3
    if [ ! -f "$work/$name" ]; then
        curl -sSfL -o "$work/$name.tmp" "$url"
        mv "$work/$name.tmp" "$work/$name"
    fi
    echo "$sha256  $work/$name" | sha256sum -c --quiet
}

mkdir -p "$work"
fetch opentitus-0.9.2.tar.gz \
    https://github.com/peterix/OpenTitus/archive/refs/tags/v0.9.2.tar.gz \
    8fb6ab4e26156dad564de005d69177316ebf98869df6a37d53dacab2a4c00566
fetch "$sdl_tarball" \
    "https://github.com/bmdhacks/SDL/archive/$sdl_commit.tar.gz" \
    0b5fdcb0c1142ba8197ba7ca59fe0371489c4e6e97c82826acce55bf86c974dc
# The Zig project publishes its compiler on PyPI too; a wheel is a zip file.
fetch "$zig_wheel" \
    "https://files.pythonhosted.org/packages/7e/ed/d6663a5e52c504944d578b9e0bfcb7857f292803bcd09ebe0d10fe2b293d/$zig_wheel" \
    e27d409812b11e0fb89ed0200cf2e55b6464d43f9461553104e4a4f9a94a1fd5

docker build -q --platform linux/arm64 -t "$image" "$here" >/dev/null
docker run --rm --platform linux/arm64 --user "$(id -u):$(id -g)" \
    -e SDL_TARBALL="$sdl_tarball" -e SDL_SRC="SDL-$sdl_commit" -e ZIG_WHEEL="$zig_wheel" \
    -e HOME=/tmp -e ZIG_GLOBAL_CACHE_DIR=/work/zig-cache \
    -v "$work:/work" -v "$game/patches:/patches:ro" -w /work "$image" bash -c '
        set -e
        # SDL3 and the compiler are set up once; delete build/deps to redo them.
        if [ ! -f deps/done ]; then
            rm -rf deps "$SDL_SRC"
            mkdir deps
            unzip -q "$ZIG_WHEEL" "ziglang/*" -d deps
            chmod +x deps/ziglang/zig
            tar -xzf "$SDL_TARBALL"
            patch -d "$SDL_SRC" -p1 --quiet < /patches/sdl3-sdl2-backend-keep-sdl2-loaded.patch
            # Video, audio and joysticks all go through SDL2. SDL_GPU is off because the game
            # draws with SDL_Renderer, and its GLES backend would need SPIRV-Cross.
            cmake -S "$SDL_SRC" -B "$SDL_SRC/build" -DCMAKE_BUILD_TYPE=Release \
                -DCMAKE_INSTALL_PREFIX=/work/deps -DCMAKE_INSTALL_LIBDIR=lib \
                -DSDL_SDL2_BACKEND=ON -DSDL_UNIX_CONSOLE_BUILD=ON -DSDL_TEST_LIBRARY=OFF \
                -DSDL_GPU=OFF -DSDL_RENDER_GPU=OFF -DSDL_VULKAN=OFF \
                -DSDL_X11=OFF -DSDL_WAYLAND=OFF -DSDL_KMSDRM=OFF \
                -DSDL_OFFSCREEN=OFF -DSDL_DUMMYVIDEO=OFF \
                -DSDL_PIPEWIRE=OFF -DSDL_PULSEAUDIO=OFF -DSDL_ALSA=OFF -DSDL_SNDIO=OFF \
                -DSDL_OSS=OFF -DSDL_JACK=OFF -DSDL_DUMMYAUDIO=OFF -DSDL_DISKAUDIO=OFF > sdl3.log
            cmake --build "$SDL_SRC/build" -j"$(nproc)" >> sdl3.log 2>&1 \
                || { tail -40 sdl3.log; exit 1; }
            cmake --install "$SDL_SRC/build" --strip >> sdl3.log
            touch deps/done
        fi
        rm -rf OpenTitus-0.9.2 install
        tar -xzf opentitus-0.9.2.tar.gz
        cd OpenTitus-0.9.2
        patch -p1 --quiet < /patches/opentitus-0.9.2-system-sdl3.patch
        # Upstream releases are built with --release=small too.
        /work/deps/ziglang/zig build --release=small -Dtarget=aarch64-linux-gnu.2.36 \
            -Dcpu=baseline -Dversion=0.9.2 --search-prefix /work/deps --prefix /work/install'

rm -rf "$game/libs.aarch64"
mkdir -p "$game/libs.aarch64" "$game/TITUS" "$game/MOKTAR"
cp "$work/install/opentitus" "$game/opentitus.aarch64"
cp "$work/deps/lib/libSDL3.so.0" "$game/libs.aarch64/"

# A PortMaster release zip carries the metadata inside the game folder. The game files a
# developer has put in TITUS or MOKTAR to test with must never be in it.
stage="$work/zip"
rm -rf "$stage" "$here/dist"
mkdir -p "$stage/opentitus" "$here/dist/source"
cp "$port/OpenTitus.sh" "$stage/"
cp -r "$game/opentitus.aarch64" "$game/libs.aarch64" "$game/licenses" "$game/patches" "$stage/opentitus/"
for name in TITUS MOKTAR; do
    mkdir "$stage/opentitus/$name"
    cp "$work/install/$name/README.txt" "$stage/opentitus/$name/"
done
cp "$port/port.json" "$port/gameinfo.xml" "$port/README.md" "$port/screenshot.jpg" "$port/cover.jpg" \
    "$stage/opentitus/"
python3 "$here/../../tools/zip_port.py" "$here/dist/opentitus.zip" "$stage"

cp "$work/opentitus-0.9.2.tar.gz" "$work/$sdl_tarball" "$game"/patches/*.patch "$here/dist/source/"
echo "Built $game/opentitus.aarch64 and $here/dist/opentitus.zip"
