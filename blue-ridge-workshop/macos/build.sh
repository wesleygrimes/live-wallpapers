#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
src="$root/src"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/blue-ridge-workshop.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
cd "$scratch"
mkdir frames renders preview

scenes=(before dawn early day high noon afternoon gold sunset after twilight night)
for scene in "${scenes[@]}"; do
    ln -s "$root/../artwork/$scene.png" "$scene.png"
done

cpp=(xcrun clang++ -std=c++17 -O3 -fblocks)
swift=(xcrun swiftc -O)
png_flags=$(pkg-config --cflags --libs libpng)
read -r -a png_args <<< "$png_flags"
"${cpp[@]}" -ffast-math "$src/align.cpp" "${png_args[@]}" -o align
"${cpp[@]}" -ffast-math "$src/compose.cpp" -o compose
"${swift[@]}" "$src/pack.swift" -o pack
"${swift[@]}" "$src/validate.swift" -o validate
"${cpp[@]}" -fobjc-arc -Wno-deprecated-declarations "$src/preview.mm" \
    -framework Foundation -framework CoreVideo -framework CoreMedia -framework AVFoundation -o movie

./align "${scenes[@]}"
./compose
./pack
./validate
./movie blue-ridge-workshop.mp4

mkdir -p "$root/build"
mv blue-ridge-workshop-solar.heic blue-ridge-workshop-clock.heic blue-ridge-workshop.mp4 "$root/build/"
printf 'Saved both wallpapers and the preview in %s/build/\n' "$root"
