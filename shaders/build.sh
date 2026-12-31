#!/bin/bash
# build.sh [linux|wine] [OUT]: generates the packing code and compiles this folder's shaders. linux + harness/build/out for the harness, wine for the game
cd "$(dirname "$0")"; N=$(basename "$PWD"); P=$(cd .. && pwd); python3 gen.py >/dev/null || exit 1
cd "$P/toolchain"; L=$(python3 build.py --src "$P/$N/engine" --shaders depthoffield@DownscaleDofPS,depthoffield@TileMinCoCPS,depthoffield@DofPS,depthoffield@CompositeDofPS,posteffectsgame@UberGamePostProcessPS --game ../run/orig_game --out "$P/$N/${2:-harness/build/out}" --compiler ${1:-linux} $([ "$1" = wine ] && echo --all-flags) --keep-hlsl 2>&1); echo "$L" | grep -q "^wrote" || { echo "$L" | grep -v "^ok\|note:" | head -40; exit 1; }; echo built
