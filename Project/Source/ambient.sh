#!/bin/zsh
set -eu
src="${0:A:h}"
dest=$(mktemp -d)
echo "3.9 legacy tracks: $dest"
tmp=$(mktemp -d)
cd "$tmp"
clang++ -std=c++17 -O3 "$src/ambient.cpp" -o ambient
names=(orbit aurora islands meadow coast harbor platform)
if [[ ${1:-} == panorama ]]; then
  names=(frost caravan spire valley lagoon ruins halo citadel)
  ./ambient panorama
else
  ./ambient
fi
for name in $names; do
  ffmpeg -loglevel error -y -f s16le -ar 32000 -ac 2 -i "$name.raw" -c:a alac "$dest/$name.m4a"
  rm "$name.raw"
done
rm ambient
cd "$src"
rmdir "$tmp"
