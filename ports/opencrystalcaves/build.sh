#!/bin/bash
# Builds OpenCrystalCaves for aarch64 from a pinned upstream commit, fills
# opencrystalcaves/opencrystalcaves/ with the binary and game data, and zips the port into
# dist/. dist/source/ gets the tarballs the binary was built from.
# On an x86 host, Docker needs arm64 emulation (docker run --privileged --rm tonistiigi/binfmt --install arm64).
set -euo pipefail

here="$(cd -- "$(dirname "$0")" && pwd)"
work="$here/build"
image=opencrystalcaves-build:bookworm

# <path in the source tree> <GitHub repo> <commit> <sha256>. The first is the game; the rest
# are its submodules, which GitHub's source archives leave out.
sources=(
    ". OpenCrystalCaves/OpenCrystalCaves 518827b583deded3ee737ee136aa4ae572c50a1f 468ecbda6da14b6da3f6aa5bdfd002201348a87b2063c992544d8e5c83b0e4d6"
    "occ/external/AHEasing warrenm/AHEasing 82d85f7183e207bf4405d427a723a8a85406ddf4 171c1ed51dd3cb4b09be3eb214c1810576f80b7a90d73ead039a8a466b114997"
    "occ/external/cfgpath cxong/cfgpath 87847170edf9253263e820dc97e4600ece296db6 0c521b928e11fef33fba79e913a4a245d0c8dd8cbd7dd466e9314700d1a11205"
    "occ/external/find_steam_game cxong/find_steam_game 57ef0db17dfa2cc9e3a7e6f349acbb773f238278 95b1e6bd10d4c5042585905724dde103397fe494fa8bb468db870f9ab9e9b05a"
    "occ/external/googletest google/googletest 77f6bd3e75a2e7d3c67a024893417de42f58c418 3b6da18824abdebc3b6be8175c8d6228217da3fa84cf82fc273f7e3fc9c54824"
    "occ/external/simpleini brofield/simpleini 18fd1db7fcfee664c174719f062b2598772c8be6 a9ca745a63237ff2976de2cae3001d2318b23065d223be0cdc2334ae0983dae2"
    "occ/external/unlzexe cxong/unlzexe 5382a1174793728a0d427a5c9a6bbdacd40b19d5 8520861e5a89a99a9dfb37a4b312053b17fbf85f5944a09a779903046cfa9155"
)

rm -rf "$here/dist" "$work/src" "$work/out"
mkdir -p "$work/src" "$here/dist/source"
for source in "${sources[@]}"; do
    read -r path repo commit sha256 <<< "$source"
    tarball="${repo#*/}-$commit.tar.gz"
    if [ ! -f "$work/$tarball" ]; then
        curl -sSfL -o "$work/$tarball.tmp" "https://github.com/$repo/archive/$commit.tar.gz"
        mv "$work/$tarball.tmp" "$work/$tarball"
    fi
    echo "$sha256  $work/$tarball" | sha256sum -c --quiet
    mkdir -p "$work/src/$path"
    tar -xzf "$work/$tarball" -C "$work/src/$path" --strip-components=1
    cp "$work/$tarball" "$here/dist/source/"
done

docker build -q --platform linux/arm64 -t "$image" "$here" >/dev/null
# compat/format is also force-included: player_state.cc uses std::format without <format>.
docker run --rm --platform linux/arm64 --user "$(id -u):$(id -g)" \
    -v "$work:/work" -v "$here/compat:/compat:ro" -w /work "$image" bash -c '
        set -e
        cmake -S src/occ -B out -G Ninja -DCMAKE_BUILD_TYPE=Release \
            -DCMAKE_CXX_FLAGS="-I/compat -include /compat/format -DFMT_HEADER_ONLY" > build.log
        cmake --build out --target occ >> build.log 2>&1 || { tail -40 build.log; exit 1; }
        strip out/build/occ'

port="$here/opencrystalcaves"
game="$port/opencrystalcaves"
rm -rf "$here/opencrystalcaves/opencrystalcaves/media"
cp "$work/out/build/occ" "$game/opencrystalcaves.aarch64"
cp -r "$work/src/media" "$game/media"

# A PortMaster release zip carries the metadata inside the game folder.
stage="$work/zip"
rm -rf "$stage"
mkdir -p "$stage"
cp "$port/OpenCrystalCaves.sh" "$stage/"
cp -r "$game" "$stage/opencrystalcaves"
rm -rf "$stage/opencrystalcaves/conf" "$stage/opencrystalcaves/log.txt"
cp "$port/port.json" "$port/gameinfo.xml" "$port/README.md" "$port/screenshot.jpg" "$port/cover.jpg" \
    "$stage/opencrystalcaves/"
python3 "$here/../../tools/zip_port.py" "$here/dist/opencrystalcaves.zip" "$stage"
echo "Built $game/opencrystalcaves.aarch64 and $here/dist/opencrystalcaves.zip"
