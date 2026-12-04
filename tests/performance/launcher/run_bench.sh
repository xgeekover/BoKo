#!/bin/bash
# BoKo 벤치 실행기 — macOS·Linux (PERFORMANCE_PLAN §2.3 T-4 run_bench.sh, §3 측정 규칙, §7 BENCH). Windows는 run_bench.ps1.
# 여러 설정을 번갈아 도는 측정 행렬(계약 반복 수 — §3.2·PT-06)은 같은 폴더의 run_matrix.sh가 이 스크립트를 실행마다 부른다.
# 실행 1회마다 폴더 하나: <run_id>.json(PerfSampler) · conditions.json · rss.csv · cpu.csv · gpu_util.csv · stdout.log
#   (+ 세션 폴더에 device.json · summary.txt · 실행 파일 옆에 있으면 build_info.json 사본)
#   rss = `ps -o rss=`(KiB) · cpu = `ps -o time=` 누적 CPU 시간 차분(F4-E4) · gpu = macOS `ioreg … IOAccelerator` "Device Utilization %"(시스템 전체 —
#   F4-E5), Linux /sys/class/drm/card*/device/gpu_busy_percent(장치 전체 = scope system, 없으면 빈 칸 = 미측정). 컴퓨터 이름·사용자 이름은 적지 않는다.
#
# 측정 조건(§3.1 — Phase 2 수정 라운드 E-7·B-10·N-D13): 실행마다 시작 전에
#   MC-1 다른 Godot·BoKo **실행 파일** 수 = `ps -A -o comm=`의 실행 파일 이름(경로 마지막 조각)이 godot*·boko*(대소문자 무시)인 프로세스
#        (명령줄은 보지 않는다 — 옛 `pgrep -fil 'godot|boko'`는 저장소 경로 …/Boko/…가 든 작업 셸까지 셌다, N-D13).
#   MC-2 1분 load average ≤ --load-max(기본 1.0).
#   둘 다 맞을 때까지 --mc-poll(10 s)마다 다시 보며 최대 --mc-wait(기본 300 s = 5분) 기다린다. 그래도
#   MC-1이 안 맞으면 **측정을 시작하지 않는다**(skipped.json `result: SKIPPED`, 요약 줄 SKIPPED — §3.1 "측정 시작 안 함"),
#   MC-2만 안 맞으면 측정하되 conditions.json `load_control_failed: true`("부하 통제 실패" — 판정 무효, summarize_bench.py가 센다).
#
# 빌드 출처(MC-6 — B-08): 벤치 빌드는 실행 파일 옆 build_info.json(build_windows_bench.sh가 쓴다 — 커밋·dirty·파일별 SHA-256)을 벤치
#   실행기가 직접 읽어 결과 `build`에 싣는다(이 스크립트는 그 파일을 세션 폴더에 복사만). 에디터 바이너리(--project)면 이 스크립트가
#   그 저장소의 git에서 커밋·dirty를 읽어 넘긴다. --commit·--dirty를 주면 그 값이 이긴다(출처 "args"). 아무것도 없으면 결과에 "unknown"(false로 적지 않음).
#
# 사용:
#   tests/performance/launcher/run_bench.sh --exe <실행 파일> [--project <저장소>(에디터 바이너리일 때만)] [--plan quick|full]
#       [--bench BENCH-02 --rep 1 --measurement real_use] [--quality low] [--out <폴더>] [--device-id REF-DEV] [--device-class ref_dev]
#       [--window-args "--windowed --resolution 1920x1080"] [--timeout 120] [--warmup-s 3] [--window-s 30](기본 = 실행기 기본 3 s + 30 s)
#       [--scene res://…(BENCH-02 실제 장면 — 예: res://tests/performance/bench/bench_hub.tscn = 조립된 시험 허브, P2-D)] [--render-scale 0.5~1.0]
#       [--tag <해상도-품질[-cold|-warm1]>] [--home <폴더>] [--commit <hash> --dirty true|false]
#       [--mc-wait 300] [--mc-poll 10] [--load-max 1.0] [--pause-s 10](--plan 실행 사이 쉼 — MC-4, 시험은 0)
#   tests/performance/launcher/run_bench.sh --check-conditions     # 지금 조건 한 번(JSON) — 기다리지 않음, --exe 필요 없음
#   · 시험 전용 주입: --process-list-file <파일>(ps 대신 이 파일의 실행 파일 이름 줄) · --load-override <값>(load average 대신)
#   · 에디터 바이너리 + --project = 참고값(판정에 쓰지 않음 — §2.2). 판정용 = 벤치 빌드(실행 파일 + 같은 이름 .pck + override.cfg —
#     build_windows_bench.sh가 만든다. 공식 릴리스 템플릿은 --main-pack·--path·명령줄 씬 경로를 거부한다).
#   · --plan full = (BENCH-00 · BENCH-02 허브(실제 장면) · BENCH-01 · BENCH-02 대리 번갈아) × 5 + BENCH-02 허브 여유 측정 3회(§3.2·PT-06 ①),
#     quick = BENCH-00·BENCH-02 허브·BENCH-01 각 1회(반복 수 미달 — 요약이 표시). 실행 사이 10 s 쉼(MC-4). 허브 = HUB_SCENE(아래 — P2-D).
#     품질·창·배율 스윕·냉/온까지 도는 측정 행렬 = run_matrix.sh.
#   · --home <폴더> = 측정 전용 사용자 폴더(MC-7 — 셰이더 캐시·user://가 진짜 BoKo 폴더를 건드리지 않게, 냉시작 = 새 폴더 — §1.2).
#     주지 않으면 실행 파일이 보통 사용자 폴더(~/Library/Application Support/BoKo 등)에 셰이더 캐시를 쓴다.
# bash 3.2(macOS 기본)에서 돈다 — 연관 배열·빈 배열 "${a[@]}"(set -u)를 쓰지 않는다.
set -u
EXE=""; PROJECT=""; ISO_HOME=""; PLAN=""; BENCH="BENCH-02"; REP=1; MEAS="real_use"; QUALITY="low"; OUT=""; DEVICE_ID="REF-DEV"
DEVICE_CLASS="ref_dev"; WINDOW_S=""; WARMUP_S=""; WINDOW_ARGS="--windowed --resolution 1920x1080"; TIMEOUT=120; COMMIT=""; DIRTY=""
SCENE=""; RENDER_SCALE=""; TAG=""; MC_WAIT=300; MC_POLL=10; LOAD_MAX="1.0"; CHECK_ONLY=0; PS_LIST_FILE=""; LOAD_OVERRIDE=""; PAUSE_S=10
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
    --mc-wait) MC_WAIT="$2"; shift 2 ;;
    --mc-poll) MC_POLL="$2"; shift 2 ;;
    --load-max) LOAD_MAX="$2"; shift 2 ;;
    --pause-s) PAUSE_S="$2"; shift 2 ;;
    --check-conditions) CHECK_ONLY=1; shift ;;
    --process-list-file) PS_LIST_FILE="$2"; shift 2 ;;
    --load-override) LOAD_OVERRIDE="$2"; shift 2 ;;
    *) echo "usage: run_bench.sh --exe BIN [--project DIR] [--plan quick|full] [--bench ID --rep N --measurement M] ... | --check-conditions" >&2
       exit 2 ;;
  esac
done
OS_NAME="$(uname -s)"

json_str() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
utc_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }

# --- 측정 조건 ------------------------------------------------------------------------------------------------
# MC-1: 다른 Godot·BoKo 실행 파일 수(실행 파일 이름 = 경로 마지막 조각이 godot*·boko* — 대소문자 무시, N-D13)
count_godot() {
  local list
  if [ -n "$PS_LIST_FILE" ]; then list="$(cat "$PS_LIST_FILE" 2>/dev/null)"; else list="$(ps -A -o comm= 2>/dev/null)"; fi
  printf '%s\n' "$list" | awk '{ sub(/^[ \t]+/, ""); n = split($0, a, "/"); b = tolower(a[n]); if (b ~ /^(godot|boko)/) c++ } END { print c + 0 }'
}

# MC-2: 1분 load average(Linux /proc/loadavg 첫 값). 못 읽으면 -1(= 조건 모름 → 통과로 치지 않음)
current_load() {
  local v
  if [ -n "$LOAD_OVERRIDE" ]; then v="$LOAD_OVERRIDE"
  elif [ "$OS_NAME" = "Darwin" ]; then v="$(sysctl -n vm.loadavg 2>/dev/null | awk '{print $2}')"
  else v="$(cut -d' ' -f1 /proc/loadavg 2>/dev/null)"; fi
  echo "${v:--1}"
}

load_ok() { awk -v l="$1" -v m="$LOAD_MAX" 'BEGIN { exit !(l + 0 >= 0 && l + 0 <= m + 0) }'; }

power_state() {
  if [ "$OS_NAME" = "Darwin" ]; then pmset -g batt 2>/dev/null | head -n 1 | sed "s/.*'\(.*\)'.*/\1/"; else echo "unknown"; fi
}

# 조건이 맞을 때까지(최대 MC_WAIT 초) 기다린다 → MC_OTHERS · MC_LOAD · MC_WAITED (E-7)
wait_for_conditions() {
  local start now
  start=$(date +%s)
  while :; do
    MC_OTHERS="$(count_godot)"; MC_LOAD="$(current_load)"
    if [ "$MC_OTHERS" -eq 0 ] && load_ok "$MC_LOAD"; then break; fi
    now=$(date +%s)
    [ $((now - start)) -ge "$MC_WAIT" ] && break
    sleep "$MC_POLL"
  done
  MC_WAITED=$(( $(date +%s) - start ))
}

conditions_json() {  # MC_OTHERS · MC_LOAD · MC_WAITED를 쓴다
  local mc1 lok
  mc1=false; [ "$MC_OTHERS" -eq 0 ] && mc1=true
  lok=false; load_ok "$MC_LOAD" && lok=true
  printf '{\n "load_avg_1m_before": %s,\n "load_max": %s,\n "load_ok": %s,\n "load_control_failed": %s,\n' \
    "$MC_LOAD" "$LOAD_MAX" "$lok" "$([ "$lok" = true ] && echo false || echo true)"
  printf ' "other_godot_processes": %s,\n "process_count_method": "executable_name",\n "mc1_ok": %s,\n' "$MC_OTHERS" "$mc1"
  printf ' "mc_waited_s": %s,\n "mc_wait_limit_s": %s,\n "power": "%s",\n "logical_cpus": %s,\n "recorded_at_utc": "%s"\n}\n' \
    "$MC_WAITED" "$MC_WAIT" "$(json_str "$(power_state)")" "$(logical_cpus)" "$(utc_now)"
}

logical_cpus() { if [ "$OS_NAME" = "Darwin" ]; then sysctl -n hw.ncpu; else nproc 2>/dev/null || echo 0; fi; }

if [ "$CHECK_ONLY" = "1" ]; then
  MC_OTHERS="$(count_godot)"; MC_LOAD="$(current_load)"; MC_WAITED=0
  conditions_json
  exit 0
fi

[ -n "$EXE" ] && [ -x "$EXE" ] || { echo "[run_bench] --exe is required (executable)" >&2; exit 2; }
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${OUT:-$PWD/bench_results}"
SESSION="$OUT/$STAMP"
mkdir -p "$SESSION"
EXE_DIR="$(cd "$(dirname "$EXE")" && pwd)"

# --- 빌드 출처(B-08) — 인수 > (에디터 바이너리면) 저장소 git > 벤치 빌드 build_info.json(실행기가 직접 읽음) ---------------
BUILD_SOURCE="none"
if [ -n "$COMMIT" ] || [ -n "$DIRTY" ]; then
  BUILD_SOURCE="args"
elif [ -n "$PROJECT" ] && git -C "$PROJECT" rev-parse --short=7 HEAD >/dev/null 2>&1; then
  COMMIT="$(git -C "$PROJECT" rev-parse --short=7 HEAD)"
  DIRTY=false; [ -n "$(git -C "$PROJECT" status --porcelain --untracked-files=no 2>/dev/null)" ] && DIRTY=true
  BUILD_SOURCE="git"
elif [ -f "$EXE_DIR/build_info.json" ]; then
  BUILD_SOURCE="build_info.json"
fi
[ -f "$EXE_DIR/build_info.json" ] && cp "$EXE_DIR/build_info.json" "$SESSION/build_info.json"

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
  printf ' "build_source": "%s",\n "note": "computer name and user name are intentionally not recorded",\n "recorded_at_utc": "%s"\n}\n' \
    "$BUILD_SOURCE" "$(utc_now)"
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
  wait_for_conditions
  conditions_json > "$dir/conditions.json"
  if [ "$MC_OTHERS" -ne 0 ]; then   # MC-1: 측정 시작 안 함(§3.1)
    printf '{ "result": "SKIPPED", "reason": "MC-1 other Godot/BoKo executables running", "other_godot_processes": %s, "waited_s": %s }\n' \
      "$MC_OTHERS" "$MC_WAITED" > "$dir/skipped.json"
    echo "$bench$kind	$rep	$meas	SKIPPED	mc1=fail(others=$MC_OTHERS waited=${MC_WAITED}s)	no run" | tee -a "$SESSION/summary.txt"
    return
  fi
  local mc2="ok"
  load_ok "$MC_LOAD" || mc2="LOAD_CONTROL_FAILED(load=$MC_LOAD waited=${MC_WAITED}s)"
  local args=()
  [ -n "$PROJECT" ] && args+=(--path "$PROJECT")
  # shellcheck disable=SC2206
  local wargs=($WINDOW_ARGS)
  [ ${#wargs[@]} -gt 0 ] && args+=("${wargs[@]}")
  # 에디터 바이너리(--project)만 씬 경로를 받는다. 벤치 빌드(릴리스 템플릿)는 옆의 override.cfg가 시작 씬을 정한다
  [ -n "$PROJECT" ] && args+=(res://tests/performance/bench/bench_runner.tscn)
  args+=(-- "--bench=$bench" "--rep=$rep" "--quality=$QUALITY"
         "--measurement=$meas" "--bench-out=$dir" "--run-id=$run_id" "--device-id=$DEVICE_ID" "--device-class=$DEVICE_CLASS")
  [ -n "$COMMIT" ] && args+=("--build-commit=$COMMIT")
  [ -n "$DIRTY" ] && args+=("--build-dirty=$DIRTY")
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
    local now t rss c pct
    now=$(perl -MTime::HiRes=time -e 'printf "%.3f", time')
    t=$(awk -v a="$now" -v b="$t0" 'BEGIN { printf "%.2f", a - b }')
    rss="$(ps -o rss= -p "$pid" 2>/dev/null | tr -d ' ')"
    c="$(cpu_seconds "$pid")"
    if [ -n "$rss" ] && [ -n "$c" ]; then
      pct=$(awk -v c="$c" -v pc="$prev_c" -v t="$t" -v pt="$prev_t" 'BEGIN { if (t > pt) printf "%.1f", (c - pc) / (t - pt) * 100; else print "0.0" }')
      echo "$t,$rss" >> "$dir/rss.csv"; echo "$t,$c,$pct" >> "$dir/cpu.csv"
      prev_c="$c"; prev_t="$t"
    fi
    echo "$t,$(gpu_util),system" >> "$dir/gpu_util.csv"   # macOS ioreg·Linux gpu_busy_percent = 장치 전체 값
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
  echo "$bench$kind	$rep	$meas	exit=$code	timeout=$timed_out	mc2=$mc2	${line:-no result line}" | tee -a "$SESSION/summary.txt"
}

device_json > "$SESSION/device.json"
if [ -z "$PLAN" ]; then
  one_run "$BENCH" "$REP" "$MEAS"
else
  steps=()
  if [ "$PLAN" = "quick" ]; then
    steps+=("BENCH-00 1 real_use -" "BENCH-02 1 real_use $HUB_SCENE" "BENCH-01 1 real_use -")
  else
    for r in 1 2 3 4 5; do steps+=("BENCH-00 $r real_use -" "BENCH-02 $r real_use $HUB_SCENE" "BENCH-01 $r real_use -" "BENCH-02 $r real_use -"); done
    for r in 1 2 3; do steps+=("BENCH-02 $r headroom $HUB_SCENE"); done
  fi
  n=0
  for s in "${steps[@]}"; do
    n=$((n + 1))
    # shellcheck disable=SC2086
    one_run $s
    [ $n -lt ${#steps[@]} ] && [ "$PAUSE_S" != "0" ] && sleep "$PAUSE_S"
  done
fi
echo "[run_bench] session = $SESSION"
