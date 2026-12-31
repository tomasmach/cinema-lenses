#!/bin/bash
# baseline.sh TAG: builds the shaders of a released version into the shared data, for comparisons in the harness
set -e; T=${1:?tag}; R=$(git -C "$(dirname "$0")" rev-parse --show-toplevel); O=${CINEMA_LENSES_DATA:-$HOME/.local/share/cinema-lenses}/baseline/$T
X=$(mktemp -d); trap 'rm -rf "$X"' EXIT; git -C "$R" archive "$T" shaders toolchain tools | tar x -C "$X"; "$X/shaders/build.sh" harness; rm -rf "$O"; mkdir -p "$O"; cp -r "$X"/shaders/{*.py,*.json,lens_core.hlsli,lens_pack.lua,out} "$O/"; echo "$O"
