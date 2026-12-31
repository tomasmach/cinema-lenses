#!/bin/bash
# install.sh [CASE...]: installs mod/out/CinemaLenses-<version>.zip into small copies of the game folder, once with INSTALL.bat in wine and once by hand with the steps of
# way B in CinemaLenses-NAVOD.txt. Both have to end the same, and after the removal the folder has to be as before. Older versions come from releases/ with their own installer.
cd "$(dirname "$0")/.." || exit 1; ROOT=$PWD; DATA=${CINEMA_LENSES_DATA:-$HOME/.local/share/cinema-lenses}; export WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" DISPLAY= ROOT DATA
NEW=$ROOT/mod/out/CinemaLenses-$(grep -oP "VERSION='\K[^']+" tools/buildgame.py).zip; T=$(mktemp -d /tmp/clinstall.XXXXXX) && [ -d "$T" ] && [ -f "$NEW" ] || exit 1; export NEW T
trap 'rm -rf "$T"' EXIT
WINEPREFIX=$T/prefix wineboot -i >/dev/null 2>&1; WINEPREFIX=$T/prefix wineserver -w

one(){ # CASE: options are the words of its name
  local c=$1 H="$T/$1/hand" B="$T/$1/bat" P="$T/$1/prefix" G S n; [[ $c == *spaces* ]] && B="$T/$1/Hry (x86) & moje/KCD 2"; export WINEPREFIX=$P
  mkdir -p "$T/$c"; cp -a --reflink=auto "$T/prefix" "$P"; local SB="$P/drive_c/users/$USER/Saved Games/kingdomcome2" SH="$T/$c/saved/kingdomcome2"
  for G in "$H" "$B"; do mkdir -p "$G"/{Bin,Data,Engine,Mods}; cp "$DATA/orig/Data/pak.cfg" "$G/Data/"; chmod u+w "$G/Data/pak.cfg"; echo x > "$G/Engine/ShadersBin.pak"
    [[ $c == *unix* ]] && { tr -d '\r' < "$DATA/orig/Data/pak.cfg" | head -c -1 > "$G/Data/pak.cfg"; }
    [[ $c == *order* ]] && printf 'other_mod' > "$G/Mods/mod_order.txt"; [[ $c == *rain* && $c != *later* ]] && rain "$G"; [[ $c == *readonly* ]] && chmod a-w "$G/Data/pak.cfg" "$G/Mods/mod_order.txt"; done
  for S in "$SB" "$SH"; do mkdir -p "$S/saves/playline0" "$S/profiles" "$S/shaders/cache/d3d12"; echo s > "$S/saves/playline0/a.whs"; echo y > "$S/shaders/cache/d3d12/lookupdata.bin"; done
  cp -a "$H" "$T/$c/before"
  n=$(grep -oP 'from\K[0-9.]+' <<<"$c") && for G in "$H" "$B"; do unzip -qo "$DATA/releases/CinemaLenses-$n.zip" -d "$G"; bat "$G" INSTALL >/dev/null; mkdir -p "$SB/shaders/cache/d3d12"; echo y > "$SB/shaders/cache/d3d12/lookupdata.bin"; done
  by_hand "$c" "$H" "$SH" "$n"; unzip -qo "$NEW" -d "$B"; bat "$B" INSTALL | grep -q 'installed. Start' || { echo "$c: INSTALL.bat has failed"; return 1; }
  if [[ $c == *later* ]]; then same "$c first" "$H" "$B" "$SH" "$SB" || return 1; for G in "$H" "$B"; do rain "$G"; done; rain_by_hand "$H" "$SH"; bat "$B" INSTALL >/dev/null; same "$c rain added" "$H" "$B" "$SH" "$SB" || return 1
    for S in "$SB" "$SH"; do mkdir -p "$S/shaders/cache/d3d12"; echo y > "$S/shaders/cache/d3d12/lookupdata.bin"; done
    for G in "$H" "$B"; do rm "$G/Engine/RainLightingFix.pak"; sed -i '/RainLightingFix/d' "$G/Data/pak.cfg"; done; rm "$H/Engine/IPL_ShadersBin-part1.pak"; rm -r "$SH/shaders/cache"; bat "$B" INSTALL >/dev/null; fi
  same "$c" "$H" "$B" "$SH" "$SB" || return 1
  files "$B" > "$T/$c/1"; bat "$B" INSTALL >/dev/null; files "$B" | cmp -s - "$T/$c/1" || { echo "$c: the second INSTALL.bat changes something"; return 1; }
  [ -d "$SB/shaders/cache" ] && { echo "$c: the shader cache is still there"; return 1; }; local state="parts $(cd "$B/Engine" && echo IPL_*)"
  rm -rf "$H/Mods/cinema_lenses" "$H"/Engine/IPL_ShadersBin-part[01].pak "$H"/CinemaLenses-*; [ -f "$H/Mods/mod_order.txt" ] && { chmod u+w "$H/Mods/mod_order.txt"; sed -i '/^cinema_lenses\r\?$/d' "$H/Mods/mod_order.txt"; }
  bat "$B" UNINSTALL | grep -q removed || { echo "$c: UNINSTALL.bat has failed"; return 1; }; rm -f "$B"/CinemaLenses-*
  for G in "$H" "$B"; do left "$T/$c/before" "$G" > "$T/$c/left" || { echo "$c: after the removal from ${G##*/}"; cat "$T/$c/left"; return 1; }; done
  [ "$(cat "$SB/saves/playline0/a.whs")" = s ] && echo "$c ok, $state"; }
rain(){ cp "$DATA/mods/RainLightingFix.pak" "$1/Engine/"; sed -i 's/^\(engine\\shadersbin.pak\)\(\r\?\)$/\1\2\nengine\\RainLightingFix.pak\2/' "$1/Data/pak.cfg"; }
bat(){ (cd "$1" && echo | timeout 60 wine cmd /c "CinemaLenses-$2.bat" 2>/dev/null | tr -d '\r'); }
rain_by_hand(){ unzip -qoj "$NEW" 'CinemaLenses-RainLightingFix/*' -d "$1/Engine"; rm -rf "$2/shaders/cache"; }
by_hand(){ # the steps of the manual in its order
  unzip -qo "$NEW" 'Mods/*' 'Engine/*' -d "$2"
  [ -f "$2/Mods/mod_order.txt" ] && ! grep -q cinema_lenses "$2/Mods/mod_order.txt" && { chmod u+w "$2/Mods/mod_order.txt"; printf '\r\ncinema_lenses\r\n' >> "$2/Mods/mod_order.txt"; }
  rm -rf "$3/shaders/cache"; [ -f "$2/Engine/RainLightingFix.pak" ] && rain_by_hand "$2" "$3"
  [ -n "$4" ] && { chmod u+w "$2/Data/pak.cfg"; rm -f "$2"/Engine/cinema_lenses_{shaders,rain}.pak "$2/Data/pak.cfg.before_cinema_lenses" "$2"/CinemaLenses-*; sed -i '/^engine.cinema_lenses_\(shaders\|rain\).pak\r\?$/d' "$2/Data/pak.cfg"; }; true; }
files(){ # the two text files without line ends and blank lines, the installer may unify them
  (cd "$1" && find . -type f ! -name 'CinemaLenses-*' ! -path './CinemaLenses-*' ! -name pak.cfg ! -name mod_order.txt -print0 | sort -z | xargs -0 sha1sum; for f in Data/pak.cfg Mods/mod_order.txt; do [ -f "$f" ] && { echo "$f"; tr -d '\r' < "$f" | sed '/^$/d'; }; done; true); }
same(){ diff <(files "$2") <(files "$3") > "$2.diff" && diff <(cd "$4" && find . | sort) <(cd "$5" && find . | sort) >> "$2.diff" || { echo "$1: by hand (<) and INSTALL.bat (>) differ"; cat "$2.diff"; return 1; }; }
left(){ # blank lines do not count: version 1.3 has added one to pak.cfg and the installer one to mod_order.txt
  diff <(cd "$1" && find . -type f | sort) <(cd "$2" && find . -type f | sort) && diff -B --strip-trailing-cr <(cat "$1/Data/pak.cfg"; echo) <(cat "$2/Data/pak.cfg"; echo) && { [ ! -f "$1/Mods/mod_order.txt" ] || diff -B --strip-trailing-cr <(cat "$1/Mods/mod_order.txt"; echo) "$2/Mods/mod_order.txt"; }; }
export -f one rain bat rain_by_hand by_hand files same left

[ $# -gt 0 ] || set -- clean order order-readonly clean-spaces clean-unix from1.8.0 from1.7.0-order from1.6.3 from1.3.0 from1.8.0-unix rain rain-from1.8.0 rain-from1.7.0-order rain-later rain-later-from1.8.0-spaces
printf '%s\n' "$@" | xargs -P6 -I{} bash -c 'one {} || echo "{} FAILED"; WINEPREFIX=$T/{}/prefix wineserver -k; true' | tee "$T/all"
echo "$# cases, failed: $(grep -c FAILED "$T/all")"; [ "$(grep -c ' ok, ' "$T/all")" = $# ]
