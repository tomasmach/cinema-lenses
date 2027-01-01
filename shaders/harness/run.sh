#!/bin/bash
# run.sh [--direct] SCRIPT ARGS: a script of this folder with the libraries it needs. First shaders/build.sh harness, for comparisons also shaders/baseline.sh v1.8.0.
# --direct: the driver compiles the shaders as in the game, for honest milliseconds.
cd "$(dirname "$0")" || exit 1; W=0.33.0; [ "$1" = --direct ] && { shift; W=0.24.0; export DIRECT=1; }
exec nice uv run -q --no-project --with wgpu==$W --with numpy==2.5.5 --with pillow==13.0.0 --with scipy==1.18.1 python "$@" 2> >(grep -v "Unknown decoration" >&2)
