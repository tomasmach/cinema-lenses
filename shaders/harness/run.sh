#!/bin/bash
# run.sh SCRIPT ARGS: a script of this folder with the libraries it needs. First shaders/build.sh harness, for comparisons also shaders/baseline.sh v1.8.0.
cd "$(dirname "$0")" && exec nice uv run -q --no-project --with wgpu==0.33.0 --with numpy==2.5.5 --with pillow==13.0.0 --with scipy==1.18.1 python "$@" 2> >(grep -v "Unknown decoration" >&2)
