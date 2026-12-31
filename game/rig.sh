#!/bin/bash
# The test game: a copy of the game in the shared data, drawn into nothing (gamescope headless), with its own saves. Never the game of the user.
#   rig.sh install ZIP... [--rain] [--clean]   unmodified game, then each zip with its own installer, as a player updates. --rain: beside RainLightingFix,
#                                              --clean: without the test channel, so only keys and pictures work, --copy: only extract the zips, as in the manual
#   rig.sh take PURPOSE                        takes the game for this checkout, starts Steam and the game in Czech and loads the last save
#                                              GAME_ARGS="-lua_storedebug 1" before it gives errors of the scripts their lines
#   rig.sh run SCENE [ARGS]                    game/scenes/SCENE.py in the running game, pictures into game/out/raw
#   rig.sh free                                stops the game for real, puts its profile back, stops the Steam and the sound sink it has started
#   rig.sh status
#   rig.sh unlock                             ends a take whose checkout is gone, only when no test game runs
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(dirname "$HERE"); DATA=${CINEMA_LENSES_DATA:-$HOME/.local/share/cinema-lenses}; RUN=$DATA/run; G=$DATA/game; LOCK=$RUN/GAME_IN_USE.txt
STEAM=$HOME/.local/share/Steam; SAVED="$DATA/compat/pfx/drive_c/users/steamuser/Saved Games/kingdomcome2"; export CINEMA_LENSES_DATA=$DATA
running(){ systemctl --user is-active -q kcd2test; }
others(){ pgrep -f 'KingdomCome\.exe|SteamLaunch AppId' >/dev/null; }
steam_unit(){ systemctl --user show -p InvocationID --value steam-for-kcd2 2>/dev/null; }
mine(){ [ -f "$LOCK" ] && [ "$(sed -n 2p "$LOCK")" = "$ROOT" ]; }
back(){ # ends everything take has started and gives the game back
  stop || { echo "STILL RUNNING"; return 1; }; rm -f "$RUN/env"
  [ -d "$RUN/profile_before" ] && { rm -rf "$SAVED/profiles"; mv "$RUN/profile_before" "$SAVED/profiles"; }
  [ -d "$RUN/saves_before" ] && { rm -rf "$SAVED/saves"; mv "$RUN/saves_before" "$SAVED/saves"; }
  if [ -s "$RUN/own_steam" ] && [ "$(cat "$RUN/own_steam")" = "$(steam_unit)" ] && systemctl --user is-active -q steam-for-kcd2; then
    if others; then echo "Steam stays on, a game was started from it"; else timeout 40 steam -shutdown >/dev/null 2>&1; for _ in $(seq 20); do systemctl --user is-active -q steam-for-kcd2 || break; sleep 1; done; systemctl --user stop steam-for-kcd2 2>/dev/null; fi; fi
  pactl list short modules | awk '/sink_name=kcd_null/{print $1}' | while read -r m; do pactl unload-module "$m"; done; rm -f "$RUN/own_steam" "$LOCK"; echo "stopped and free"; }
stop(){ for _ in 1 2 3 4 5; do running || return 0; systemctl --user stop kcd2test; sleep 1; done; ! running; }
crashed(){ find "$DATA/compat/pfx/drive_c/users/steamuser/AppData/Local/Temp" -name '*.dmp' -newer "$RUN/started" 2>/dev/null | grep -q .; }
until_log(){ # PATTERN SECONDS
  for _ in $(seq "$2"); do grep -qaE "$1" "$G/kcd.log" && return 0; crashed && { echo CRASH; tail -3 "$G/kcd.log"; return 1; }; running || { echo "the game has ended"; tail -5 "$RUN/launch.log"; return 1; }; sleep 1; done; echo "timeout: $1"; tail -3 "$G/kcd.log"; return 1; }
case $1 in
install) shift; running && { echo "the game runs, never copy files over it"; exit 1; }; [ -f "$LOCK" ] && ! mine && { cat "$LOCK"; exit 1; }
  Z=(); for a in "$@"; do case $a in --rain) RAIN=1;; --clean) CLEAN=1;; --copy) COPY=1;; *) Z+=("$(realpath "$a")") || exit 1; [ -f "$a" ] || { echo "no $a"; exit 1; };; esac; done
  rm -f "$G"/Engine/{photomode_shaders,cinema_lenses_shaders,cinema_lenses_rain,RainLightingFix,IPL_ShadersBin-part0,IPL_ShadersBin-part1}.pak "$G"/Data/pak.cfg.before_cinema_lenses; rm -rf "$G"/CinemaLenses-* "$G"/Mods/*; chmod u+w "$G/Data/pak.cfg"; cat "$DATA/orig/Data/pak.cfg" > "$G/Data/pak.cfg"
  [ -n "$RAIN" ] && { cp "$DATA/mods/RainLightingFix.pak" "$G/Engine/"; sed -i 's/^engine\\shadersbin.pak\r\?$/&\nengine\\RainLightingFix.pak/' "$G/Data/pak.cfg"; }
  T=$(mktemp -d /tmp/kcdpfx.XXXX) && [ -d "$T" ] || exit 1; export WINEPREFIX=$T WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" DISPLAY=
  for z in "${Z[@]}"; do unzip -qo "$z" -d "$G"; [ -n "$COPY" ] && { [ -z "$RAIN" ] || cp "$G"/CinemaLenses-RainLightingFix/*.pak "$G/Engine/" || bad=1; continue; }; said=$(cd "$G" && echo | timeout 50 wine cmd /c CinemaLenses-INSTALL.bat 2>/dev/null | tr -d '\r' | grep -i cinema); echo "$said"; grep -q 'installed. Start' <<<"$said" || { echo "the installer of $z has failed"; bad=1; }; done; wineserver -k; rm -rf "$T"
  rm -rf "$SAVED/shaders/cache"; [ -n "$CLEAN" ] || python3 "$HERE/lib/channel.py"; grep -niE "shadersbin|rain|lens" "$G/Data/pak.cfg"; ls "$G/Mods"; (cd "$G" && ls Engine/{IPL_,cinema_,Rain}*.pak 2>/dev/null); [ -z "$bad" ];;
take) others && ! running && { echo "a game of the owner runs, not now"; exit 1; }; [ "$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo)" -ge "${NEED_GB:-12}" ] || { echo "less than ${NEED_GB:-12} GB of memory free, the owner would feel it: ask first"; exit 1; }
  running && ! mine && { echo "a game runs"; cat "$LOCK"; exit 1; }; mkdir -p "$RUN" "$HERE"/out/{raw,sheets,log}
  mine || (set -C; printf '%s %s\n%s\n' "$(date +'%d.%m. %H:%M')" "${2:?purpose}" "$ROOT" > "$LOCK") 2>/dev/null || { echo "taken:"; cat "$LOCK"; exit 1; }
  trap '[ -n "$ready" ] || { echo "not started, giving the game back"; back; }' EXIT; stop || exit 1; rm -f "$RUN/env"
  for d in profile:profiles saves:saves; do [ -d "$RUN/${d%%:*}_before" ] || cp -a "$SAVED/${d##*:}" "$RUN/${d%%:*}_before"; done
  python3 -I - "$SAVED/profiles/default/attributes.xml" <<'Q'
import sys,re
p=sys.argv[1]; s=open(p,encoding='utf8',newline='').read(); s=re.sub(r'\s*<Attr name="g_language"[^>]*/>','',s); open(p,'w',encoding='utf8',newline='').write(re.sub(r'(<Attributes[^>]*>)',r'\1\n\t<Attr name="g_language" value="czech" />',s,count=1))
Q
  pgrep -x steam >/dev/null || { systemd-run --user --quiet --collect --unit=steam-for-kcd2 /usr/bin/steam -silent; steam_unit > "$RUN/own_steam"; for _ in $(seq 60); do pgrep -f steamwebhelper >/dev/null && break; sleep 1; done; sleep 15; }
  pactl list short modules | grep -q sink_name=kcd_null || pactl load-module module-null-sink sink_name=kcd_null >/dev/null
  : > "$G/kcd.log"; : > "$RUN/launch.log"; touch "$RUN/started"; systemctl --user reset-failed kcd2test 2>/dev/null; B=$G/Bin/Win64MasterMasterSteamPGO; W=${GW:-3440}; H=${GH:-1440}
  systemd-run --user --quiet --collect --unit=kcd2test --working-directory="$B" --property=StandardOutput=append:"$RUN/launch.log" --property=StandardError=append:"$RUN/launch.log" --setenv=PATH="$PATH" --setenv=PULSE_SINK=kcd_null --setenv=WINEDEBUG=-all \
    --setenv=STEAM_COMPAT_DATA_PATH="$DATA/compat" --setenv=STEAM_COMPAT_CLIENT_INSTALL_PATH="$STEAM" --setenv=STEAM_COMPAT_APP_ID=1771300 --setenv=SteamAppId=1771300 --setenv=SteamGameId=1771300 --setenv=STEAM_COMPAT_INSTALL_PATH="$G" --setenv=STEAM_COMPAT_MOUNTS="$DATA" \
    gamescope --backend headless -W "$W" -H "$H" -w "$W" -h "$H" -r "${GR:-60}" -- "$STEAM/steamapps/common/SteamLinuxRuntime_4/_v2-entry-point" --verb=waitforexitandrun -- "$STEAM/steamapps/common/Proton - Experimental/proton" waitforexitandrun "$B/KingdomCome.exe" $GAME_ARGS
  sleep 2; until_log 'Sequence Music Engine runs' 180 || exit 1
  printf 'KD=%s GWD=%s\n' "$(grep -aoP 'Starting Xwayland on \K:\d+' "$RUN/launch.log" | tail -1)" "$(grep -aoP "wayland display '\K[^']+" "$RUN/launch.log" | tail -1)" > "$RUN/env"; echo "menu $(date +%T)"; sleep 6
  "$0" key e 0.3; until_log 'Loading (last )?saved game' 30 || exit 1
  if [ -d "$G/Mods/zz_check" ]; then until_log '\[Scout\].* ready' 200; else until_log 'CVarOverrides/' 200 && sleep 25; fi && { ready=1; echo "in the game $(date +%T)"; };;
run) mine && running && [ -s "$RUN/env" ] || { echo "take the game first"; exit 1; }; set -o pipefail; s=$2; shift 2; cd "$HERE" || exit 1; PYTHONPATH=$HERE/lib uv run -q --no-project --with python-xlib --with pillow --with numpy python -u "scenes/$s.py" "$@" 2>&1 | tee -a "out/log/$s.log";;
key) running && [ -s "$RUN/env" ] || { echo "no test game runs"; exit 1; }; PYTHONPATH=$HERE/lib exec uv run -q --no-project --with python-xlib python -c "from sc import key; key('$2',${3:-.1})";;
free) mine || { echo "not taken by this checkout"; cat "$LOCK" 2>/dev/null; exit 1; }; back;;
unlock) running && { echo "a test game runs"; cat "$LOCK"; exit 1; }; back;;
status) running && echo "the game runs" || echo "the game stands"; cat "$LOCK" 2>/dev/null || echo "free"; ls "$G/Mods";;
*) sed -n 2,10p "$0";;
esac
