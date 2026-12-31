#!/bin/bash
# run.sh rules|random [SEEDS] [JOBS]: the offline tests on the present build (tools/release_game.py). rules: every named test in Czech and English, SDR and HDR.
# random: any keys in any order, SEEDS runs (120). Both can run at the same time.
cd "$(dirname "$0")/.." || exit 1; K=${1:-rules}; N=${2:-120}; J=${3:-2}; S=mod/out/cinema_lenses.lua; L=test/generated/$K; rm -rf "$L"; mkdir -p "$L"
luac5.1 -p $S || exit 1; [ test/Czech.lua -nt $S ] || python3 test/texts.py | cut -c1-200
case $K in
rules) python3 tools/locals.py $S; echo "flow lua5.1 test/flow.lua $S"; echo "probe lua5.1 test/probe.lua $S"; echo "package python3 test/package.py"; echo "languages python3 test/languages.py"
  for l in Czech English; do for h in sdr hdr; do for t in hands keep keyt rows photo grade together macro repairs gamepad; do echo "$t-$l-$h lua5.1 test/$t.lua test $l $h x"; done; done; done;;
random) n=$((J*2)); q=$((N/n)); for ((i=0;i<n;i++)); do echo "random$i lua5.1 test/random.lua test $([ $((i%2)) = 0 ] && echo Czech || echo English) $([ $((i/2%2)) = 0 ] && echo sdr || echo hdr) $((i*q+1))-$((i*q+q))"; done;;
esac | tee >(grep "^locals" >&2) | grep -v "^locals" > "$L/list"
export L; xargs -P"$J" -d '\n' -I{} bash -c 'set -- {}; n=$1; shift; timeout 560 nice "$@" > "$L/$n.txt" 2>&1; echo "$n exit $? $(grep -v "does not answer" "$L/$n.txt" | tail -1 | cut -c1-170)"' < "$L/list" | sort | tee "$L/all"
f=$(grep -vc ' exit 0 ' "$L/all"); echo "$(wc -l < "$L/all") runs, failed: $f"; [ "$f" = 0 ]
