#!/bin/bash
# build.sh game|harness: generates the packing code and compiles the shaders. game: out_game, with the compiler of the game, for a release. harness: out, with the
# native compiler, for the offline pictures.
cd "$(dirname "$0")" || exit 1; case "$1" in game) O=out_game; F="--compiler wine --all-flags";; harness) O=out; F="--compiler linux";; *) sed -n 2,3p "$0"; exit 1;; esac
python3 gen.py >/dev/null || exit 1; mkdir -p $O; rm -f $O/sources.txt
L=$(nice python3 ../toolchain/build.py --src engine --shaders depthoffield@DownscaleDofPS,depthoffield@TileMinCoCPS,depthoffield@DofPS,depthoffield@CompositeDofPS,posteffectsgame@UberGamePostProcessPS --out "$PWD/$O" $F --keep-hlsl 2>&1)
echo "$L" | grep -q "^wrote" || { echo "$L" | grep -v "^ok\|note:" | head -40; exit 1; }
cp lens_pack.lua $O/ && python3 ../tools/sources.py > $O/sources.txt && echo "built shaders/$O"
