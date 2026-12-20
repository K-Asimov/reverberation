#!/bin/zsh
set -eu
src="${0:A:h}"
dest="$src/../Backgrounds"
tmp=$(mktemp -d)
cd "$tmp"
clang++ -std=c++17 -O3 "$src/score.cpp" -o score
./score
ffmpeg -loglevel error -y -f s16le -ar 32000 -ac 2 -i surf.raw -c:a alac "$dest/surf.m4a"
rm keys.raw surf.raw score
cd "$src"
rmdir "$tmp"
