#!/bin/bash
# Repeat the Compatibility renderer benchmark (windowed, each run auto-quits).
# Usage: SPIKE_DIR=<dir holding render project copy> OUT_DIR=<results dir> GODOT_SPIKE_HOME=... tools/bench_reps.sh
# Run from bash (zsh does not word-split "$cfg").
set -u
TOOLS="$(cd "$(dirname "$0")" && pwd)"
cd "$SPIKE_DIR"
mkdir -p "$OUT_DIR"
for rep in 1 2 3; do
for cfg in "opengl3 off nodes" "opengl3 on nodes" "opengl3_angle off nodes" "opengl3_angle on nodes" "opengl3 on multimesh" "opengl3_angle on multimesh"; do
  set -- $cfg; L=${1}_shadow_${2}_${3}_r$rep
  "$TOOLS/to" 20 "$TOOLS/g" --path . --rendering-driver "$1" --disable-vsync --windowed --resolution 1280x720 \
    -- --shadows="$2" --tile_mode="$3" --label="$L" --out="$OUT_DIR/$L" > "$OUT_DIR/$L.log" 2>&1 < /dev/null
  echo -n "$L=$? "
done; echo; done
