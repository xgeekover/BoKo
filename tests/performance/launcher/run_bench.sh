#!/bin/bash
# BoKo 벤치 실행기 — macOS·Linux (PERFORMANCE_PLAN §2.3 T-4 run_bench.sh, §3 측정 규칙, §7 BENCH). Windows는 run_bench.ps1.
# 실행 1회마다 폴더 하나: <run_id>.json(PerfSampler) · conditions.json · device.json(세션 폴더) · rss.csv · cpu.csv · gpu_util.csv · stdout.log
#   rss = `ps -o rss=`(KiB) · cpu = `ps -o time=` 누적 CPU 시간 차분(F4-E4) · gpu = macOS `ioreg … IOAccelerator` "Device Utilization %"(시스템 전체 —
#   F4-E5), Linux는 /sys/class/drm/card*/device/gpu_busy_percent(없으면 빈 칸 = 미측정). 컴퓨터 이름·사용자 이름은 적지 않는다.
#
# 사용:
#   tests/performance/launcher/run_bench.sh --exe <실행 파일> [--project <저장소>(에디터 바이너리일 때만)] [--plan quick|full]
#       [--bench BENCH-02 --rep 1 --measurement real_use] [--quality low] [--out <폴더>] [--device-id REF-DEV] [--device-class ref_dev]
#       [--window-args "--windowed --resolution 1920x1080"] [--timeout 120] [--warmup-s 3] [--window-s 30](기본 = 실행기 기본 3 s + 30 s)
#       [--scene res://…(BENCH-02 실제 장면 — 예: res://tests/performance/bench/bench_hub.tscn = 조립된 시험 허브, P2-D)] [--render-scale 0.5~1.0]
#   · 에디터 바이너리 + --project = 참고값(판정에 쓰지 않음 — §2.2). 판정용 = 벤치 빌드(실행 파일 + 같은 이름 .pck + override.cfg —
#     build_windows_bench.sh가 만든다. 공식 릴리스 템플릿은 --main-pack·--path·명령줄 씬 경로를 거부한다).
#   · --plan full = BENCH-00 1회 + (BENCH-02 허브(실제 장면)·BENCH-01·BENCH-02 대리 번갈아) × 5 + BENCH-02 허브 여유 측정 3회,
#     quick = BENCH-00·BENCH-02 허브·BENCH-01 각 1회. 실행 사이 10 s 쉼(MC-4). 허브 = HUB_SCENE(아래 — P2-D).
#   · --home <폴더> = 측정 전용 사용자 폴더(MC-7 — 셰이더 캐시·user://가 진짜 BoKo 폴더를 건드리지 않게, 냉시작 = 새 폴더 — §1.2).
#     주지 않으면 실행 파일이 보통 사용자 폴더(~/Library/Application Support/BoKo 등)에 셰이더 캐시를 쓴다.
set -u
EXE=""; PROJECT=""; ISO_HOME=""; PLAN=""; BENCH="BENCH-02"; REP=1; MEAS="real_use"; QUALITY="low"; OUT=""; DEVICE_ID="REF-DEV"
DEVICE_CLASS="ref_dev"; WINDOW_S=""; WARMUP_S=""; WINDOW_ARGS="--windowed --resolution 1920x1080"; TIMEOUT=120; COMMIT=""; DIRTY="false"
SCENE=""; RENDER_SCALE=""; TAG=""
HUB_SCENE="res://tests/performance/bench/bench_hub.tscn"
while [ $# -gt 0 ]; do
  case "$1" in
    --exe) EXE="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    --home) ISO_HOME="$2"; shift 2 ;;
    --plan) PLAN="$2"; shift 2 ;;
    --bench) BENCH="$2"; shift 2 ;;
    --rep) REP="$2"; shift 2 ;;
    --measurement) MEAS="$2"; shift 2 ;;
    --quality) QUALITY="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --device-id) DEVICE_ID="$2"; shift 2 ;;
    --device-class) DEVICE_CLASS="$2"; shift 2 ;;
    --window-args) WINDOW_ARGS="$2"; shift 2 ;;
    --timeout) TIMEOUT="$2"; shift 2 ;;
    --window-s) WINDOW_S="$2"; shift 2 ;;
    --warmup-s) WARMUP_S="$2"; shift 2 ;;
    --commit) COMMIT="$2"; shift 2 ;;
    --dirty) DIRTY="$2"; shift 2 ;;
    --scene) SCENE="$2"; shift 2 ;;
    --render-scale) RENDER_SCALE="$2"; shift 2 ;;
    --tag) TAG="$2"; shift 2 ;;
    *) echo "usage: run_bench.sh --exe BIN [--project DIR] [--plan quick|full] [--bench ID --rep N --measurement M] ..." >&2
       exit 2 ;;
  esac
done
[ -n "$EXE" ] && [ -x "$EXE" ] || { echo "[run_bench] --exe is required (executable)" >&2; exit 2; }
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${OUT:-$PWD/bench_results}"
SESSION="$OUT/$STAMP"
mkdir -p "$SESSION"
OS_NAME="$(uname -s)"

json_str() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

device_json() {
  local cpu threads ram os
  if [ "$OS_NAME" = "Darwin" ]; then
    cpu="$(sysctl -n machdep.cpu.brand_string 2>/dev/null)"; threads="$(sysctl -n hw.ncpu)"
    ram=$(( $(sysctl -n hw.memsize) / 1048576 )); os="macOS $(sw_vers -productVersion) ($(sw_vers -buildVersion))"
  else
    cpu="$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2- | sed 's/^ //')"; threads="$(nproc)"
    ram=$(( $(grep MemTotal /proc/meminfo | awk '{print $2}') / 1024 )); os="$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Linux}")"
  fi
  printf '{\n "device_id": "%s",\n "class": "%s",\n "cpu": "%s",\n "threads": %s,\n "ram_mib": %s,\n "os": "%s",\n "arch": "%s",\n' \
    "$(json_str "$DEVICE_ID")" "$(json_str "$DEVICE_CLASS")" "$(json_str "$cpu")" "$threads" "$ram" "$(json_str "$os")" "$(uname -m)"
  printf ' "note": "computer name and user name are intentionally not recorded",\n "recorded_at_utc": "%s"\n}\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}

conditions_json() {
  local load others power
  if [ "$OS_NAME" = "Darwin" ]; then
    load="$(sysctl -n vm.loadavg | awk '{print $2}')"
    power="$(pmset -g batt 2>/dev/null | head -n 1 | sed "s/.*'\(.*\)'.*/\1/")"
  else
    load="$(cut -d' ' -f1 /proc/loadavg)"; power="unknown"
  fi
  others="$(pgrep -fil 'godot|boko' 2>/dev/null | grep -v run_bench | wc -l | tr -d ' ')"
  printf '{\n "load_avg_1m_before": %s,\n "load_ok": %s,\n "other_godot_processes": %s,\n "power": "%s",\n "recorded_at_utc": "%s"\n}\n' \
    "$load" "$(awk -v l="$load" 'BEGIN { print (l <= 1.0) ? "true" : "false" }')" "$others" "$(json_str "$power")" \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}

gpu_util() {
  if [ "$OS_NAME" = "Darwin" ]; then
    ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | grep -o '"Device Utilization %"=[0-9]*' | head -n 1 | cut -d= -f2
  else
    cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -n 1
  fi
}

cpu_seconds() {  # ps time= → 초 ([[dd-]hh:]mm:ss[.cc])
  ps -o time= -p "$1" 2>/dev/null | awk '{ n = split($1, a, /[-:]/); s = 0; for (i = 1; i <= n; i++) s = s * 60 + a[i]; if (index($1, "-") > 0) s += 0; print s }'
}

one_run() {  # $1 bench $2 rep $3 measurement [$4 scene — "-" = 대리 장면]
  local bench="$1" rep="$2" meas="$3" scene="${4:-$SCENE}"
  [ "$scene" = "-" ] && scene=""
  local kind=""
  [ -n "$scene" ] && kind="hub"
  local run_id="$STAMP-$bench$kind-r$rep-$meas${TAG:+-$TAG}"
  local dir="$SESSION/$run_id"
  mkdir -p "$dir"
  conditions_json > "$dir/conditions.json"
  local args=()
  [ -n "$PROJECT" ] && args+=(--path "$PROJECT")
  # shellcheck disable=SC2206
  local wargs=($WINDOW_ARGS)
  args+=("${wargs[@]}")
  # 에디터 바이너리(--project)만 씬 경로를 받는다. 벤치 빌드(릴리스 템플릿)는 옆의 override.cfg가 시작 씬을 정한다
  [ -n "$PROJECT" ] && args+=(res://tests/performance/bench/bench_runner.tscn)
  args+=(-- "--bench=$bench" "--rep=$rep" "--quality=$QUALITY"
         "--measurement=$meas" "--bench-out=$dir" "--run-id=$run_id" "--device-id=$DEVICE_ID" "--device-class=$DEVICE_CLASS"
         "--build-commit=$COMMIT" "--build-dirty=$DIRTY")
  [ -n "$scene" ] && args+=("--scene=$scene")
  [ -n "$RENDER_SCALE" ] && args+=("--render-scale=$RENDER_SCALE")
  [ -n "$WINDOW_S" ] && args+=("--window=$WINDOW_S")
  [ -n "$WARMUP_S" ] && args+=("--warmup=$WARMUP_S")
  if [ -n "$ISO_HOME" ]; then
    mkdir -p "$ISO_HOME/.local/share" "$ISO_HOME/.config"
    env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config" "$EXE" "${args[@]}" \
      < /dev/null > "$dir/stdout.log" 2>&1 &
  else
    "$EXE" "${args[@]}" < /dev/null > "$dir/stdout.log" 2>&1 &
  fi
  local pid=$!
  echo "t_s,rss_kib" > "$dir/rss.csv"; echo "t_s,proc_cpu_time_s,proc_cpu_pct" > "$dir/cpu.csv"; echo "t_s,gpu_util_pct,scope" > "$dir/gpu_util.csv"
  local t0 prev_c=0 prev_t=0 timed_out=0
  t0=$(perl -MTime::HiRes=time -e 'printf "%.3f", time')
  while kill -0 "$pid" 2>/dev/null; do
    local now t rss c pct scope
    now=$(perl -MTime::HiRes=time -e 'printf "%.3f", time')
    t=$(awk -v a="$now" -v b="$t0" 'BEGIN { printf "%.2f", a - b }')
    rss="$(ps -o rss= -p "$pid" 2>/dev/null | tr -d ' ')"
    c="$(cpu_seconds "$pid")"
    if [ -n "$rss" ] && [ -n "$c" ]; then
      pct=$(awk -v c="$c" -v pc="$prev_c" -v t="$t" -v pt="$prev_t" 'BEGIN { if (t > pt) printf "%.1f", (c - pc) / (t - pt) * 100; else print "0.0" }')
      echo "$t,$rss" >> "$dir/rss.csv"; echo "$t,$c,$pct" >> "$dir/cpu.csv"
      prev_c="$c"; prev_t="$t"
    fi
    scope="process"; [ "$OS_NAME" = "Darwin" ] && scope="system"
    echo "$t,$(gpu_util),$scope" >> "$dir/gpu_util.csv"
    if awk -v t="$t" -v lim="$TIMEOUT" 'BEGIN { exit !(t > lim) }'; then
      timed_out=1; kill -9 "$pid" 2>/dev/null; break
    fi
    sleep 1
  done
  wait "$pid" 2>/dev/null
  local code=$?
  [ $timed_out -eq 1 ] && printf '{ "result": "TIMEOUT", "timeout_s": %s }\n' "$TIMEOUT" > "$dir/timeout.json"
  local line
  line="$(grep '^BOKO_BENCH RESULT:' "$dir/stdout.log" | tail -n 1)"
  echo "$bench$kind	$rep	$meas	exit=$code	timeout=$timed_out	${line:-no result line}" | tee -a "$SESSION/summary.txt"
}

device_json > "$SESSION/device.json"
if [ -z "$PLAN" ]; then
  one_run "$BENCH" "$REP" "$MEAS"
else
  steps=("BENCH-00 1 real_use -")
  if [ "$PLAN" = "quick" ]; then
    steps+=("BENCH-02 1 real_use $HUB_SCENE" "BENCH-01 1 real_use -")
  else
    for r in 1 2 3 4 5; do steps+=("BENCH-02 $r real_use $HUB_SCENE" "BENCH-01 $r real_use -" "BENCH-02 $r real_use -"); done
    for r in 1 2 3; do steps+=("BENCH-02 $r headroom $HUB_SCENE"); done
  fi
  n=0
  for s in "${steps[@]}"; do
    n=$((n + 1))
    # shellcheck disable=SC2086
    one_run $s
    [ $n -lt ${#steps[@]} ] && sleep 10
  done
fi
echo "[run_bench] session = $SESSION"
