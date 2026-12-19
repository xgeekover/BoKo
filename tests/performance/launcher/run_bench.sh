#!/bin/bash
# BoKo 벤치 실행기 — macOS·Linux (PERFORMANCE_PLAN §2.3 T-4 run_bench.sh, §3 측정 규칙, §7 BENCH). Windows는 run_bench.ps1.
# 여러 설정을 번갈아 도는 측정 행렬(계약 반복 수 — §3.2·PT-06)은 같은 폴더의 run_matrix.sh가 이 스크립트를 실행마다 부른다.
# 실행 1회마다 폴더 하나: <run_id>.json(PerfSampler) · conditions.json · rss.csv · cpu.csv · gpu_util.csv · stdout.log
#   (+ 세션 폴더에 device.json · summary.txt · 실행 파일 옆에 있으면 build_info.json 사본)
#   rss = `ps -o rss=`(KiB) · cpu = `ps -o time=` 누적 CPU 시간 차분(F4-E4) · gpu = macOS `ioreg … IOAccelerator` "Device Utilization %"(시스템 전체 —
#   F4-E5), Linux /sys/class/drm/card*/device/gpu_busy_percent(장치 전체 = scope system, 없으면 빈 칸 = 미측정). 컴퓨터 이름·사용자 이름은 적지 않는다.
#   rss.csv 셋째 열 footprint_kib(PERFORMANCE_PLAN v0.6.1 — Queen D-131, BUG-0094: 프로세스가 혼자 쥔 메모리, 압축 · 스왑 몫 포함 — macOS RSS는 그 몫을
#   빼서 누수 추세를 가린다) = macOS `footprint -f bytes -p <pid>`의 phys_footprint · Linux /proc/<pid>/status RssAnon + VmSwap. 기본 1 s마다
#   (--footprint-every-s N이면 N s마다 — 그 사이 줄은 빈 칸; 정본은 macOS 15 s까지 허용. M4 실측 한 번 0.02 s · 대상 멈춤 안 보임 —
#   15 s면 30 s 창에 2~3점, 짧은 smoke 실행은 시작 순간 한 점뿐이라 최대가 틀어져 1 s로 둠). 못 읽으면 빈 칸(측정은 계속 · 다음 표본에서 다시).
#
# 측정 조건(§3.1 — Phase 2 수정 라운드 E-7·B-10·N-D13 · PERFORMANCE_PLAN v0.5.1 Queen Q-M1): 실행마다 시작 전에
#   MC-1 다른 Godot·BoKo **실행 파일** 수 = `ps -A -o comm=`의 실행 파일 이름(경로 마지막 조각)이 godot*·boko*(대소문자 무시)인 프로세스
#        (명령줄은 보지 않는다 — 옛 `pgrep -fil 'godot|boko'`는 저장소 경로 …/Boko/…가 든 작업 셸까지 셌다, N-D13).
#   MC-2 시스템 부하 — **macOS: 측정 전 10 s 평균 시스템 CPU 사용률 ≤ --cpu-max-pct(기본 15 %)**(Q-M1 — Windows run_bench.ps1과 같은 기준.
#        `iostat -n 0 -C -w 10 -c 2`의 둘째 줄 = 그 10 s 동안의 us·sy·id → 사용률 = 100 − id. 1분 load average는 공유 Mac에서 CPU가 거의 놀 때도
#        1을 넘었다 — P2-M N-M-01) · Linux: 1분 load average ≤ --load-max(기본 1.0). 값을 못 읽으면 −1(통과로 치지 않음).
#   둘 다 맞을 때까지 --mc-poll(10 s)마다 다시 보며 최대 --mc-wait(기본 300 s = 5분) 기다린다(CPU 사용률은 매번 10 s를 새로 잰다 — 잰 시간도
#   그 10 s에 든다). 그래도 MC-1이 안 맞으면 **측정을 시작하지 않는다**(skipped.json `result: SKIPPED`, 요약 줄 SKIPPED — §3.1 "측정 시작 안 함"),
#   MC-2만 안 맞으면 측정하되 conditions.json `load_control_failed: true`("부하 통제 실패" — 판정 무효, summarize_bench.py가 센다).
#   conditions.json MC-2 칸: `mc2_metric`(cpu_pct_10s | load_1m) · macOS `cpu_load_pct_10s_before`·`load_max_pct`·`cpu_sample_s`(+ 기록만
#   `load_avg_1m_record` — 판정 안 함) · Linux `load_avg_1m_before`·`load_max`. 요약 도구는 `cpu_load_pct_10s_before` ≤ 15를 읽는다.
# 경로(P2-M N-M-02): --out·--home은 절대 경로로 바꿔 쓴다 — 상대 HOME·XDG_*_HOME이면 Godot macOS가 상대 XDG를 무시하고 상대 HOME 아래로
#   떨어져 냉시작 격리가 프로세스 작업 폴더에 기대게 된다.
#
# 빌드 출처(MC-6 — B-08): 벤치 빌드는 실행 파일 옆 build_info.json(build_windows_bench.sh가 쓴다 — 커밋·dirty·파일별 SHA-256)을 벤치
#   실행기가 직접 읽어 결과 `build`에 싣는다(이 스크립트는 그 파일을 세션 폴더에 복사만). 에디터 바이너리(--project)면 이 스크립트가
#   그 저장소의 git에서 커밋·dirty를 읽어 넘긴다. --commit·--dirty를 주면 그 값이 이긴다(출처 "args"). 아무것도 없으면 결과에 "unknown"(false로 적지 않음).
#
# 사용:
#   tests/performance/launcher/run_bench.sh --exe <실행 파일> [--project <저장소>(에디터 바이너리일 때만)] [--plan quick|full|p4|p5]
#       [--bench BENCH-02(BENCH-00|01|02|03|04|05|06|08|09) --rep 1 --measurement real_use] [--world <module_id>(BENCH-05 P5)] [--modules real|rehearsal|map] [--p6 ui|status|music(BENCH-05 P6)] [--quality low] [--out <폴더>] [--device-id REF-DEV] [--device-class ref_dev]
#       [--window-args "--windowed --resolution 1920x1080"] [--timeout 120] [--warmup-s 3] [--window-s 30](기본 = 실행기 기본 3 s + 30 s)
#       [--scene res://…(BENCH-02 실제 장면 — 예: res://tests/performance/bench/bench_hub.tscn = 조립된 시험 허브, P2-D)] [--render-scale 0.5~1.0]
#       [--tag <해상도-품질[-cold|-warm1]>] [--home <폴더>] [--commit <hash> --dirty true|false]
#       [--layout A|B] [--puzzle-mode run|edit](퍼즐 실제 장면 — BENCH-01 --scene=…/bench_puzzle.tscn · BENCH-09 A/B, P3-M)
#       [--card open|closed](퍼즐 새 블록 카드 — 기본 open = 옛 값과 같은 카드 열린 화면, closed = 측정 전에 「알았어!」로 닫음 · 종류 조각 끝 _closed, P7-K Q-O1-1)
#       [--mc-wait 300] [--mc-poll 10] [--cpu-max-pct 15] [--cpu-sample-s 10] [--load-max 1.0] [--pause-s 10](--plan 실행 사이 쉼 — MC-4, 시험은 0)
#   tests/performance/launcher/run_bench.sh --check-conditions     # 지금 조건 한 번(JSON) — 기다리지 않음(macOS는 CPU 10 s 표본), --exe 필요 없음
#   · 시험 전용 주입: --process-list-file <파일>(ps 대신 이 파일의 실행 파일 이름 줄) · --cpu-override <%>(CPU 사용률 대신) ·
#     --load-override <값>(load average 대신) · --mc2-metric cpu|load(MC-2 지표를 OS 대신 이것으로 — Linux 경로를 macOS에서 시험)
#   · 에디터 바이너리 + --project = 참고값(판정에 쓰지 않음 — §2.2). 판정용 = 벤치 빌드(실행 파일 + 같은 이름 .pck + override.cfg —
#     build_windows_bench.sh가 만든다. 공식 릴리스 템플릿은 --main-pack·--path·명령줄 씬 경로를 거부한다).
#   · --plan p4(P4-I2 — §7.1 BENCH-05 W1 축약 · §8 PT-01 "각 5회, 실행마다 새 프로세스") = BENCH-05 × 5(실행 이름 조각 `transition`,
#     외부 시간 제한 기본 600 s — §7.1 바퀴당 600 s, --timeout을 주면 그 값). 결과 transitions[] → python3 -I tools/performance/judge_perf.py pt01 <세션>
#   · --plan p5(P5-M — §7.1 BENCH-03·05·08 · §8 PT-01·PT-02·PT-04 · §10.1 P5 행) = 반복 r(1~5)마다 ① BENCH-05 네 월드 + 리허설 견본 한 바퀴씩
#     (--world adventure_island · robo_factory · mystery_forest · space_adventure · sky_garden(--modules rehearsal) — 실행 이름 조각
#     `transition_<world>`, 워밍업 3 s + 창 10 s, 외부 시간 제한 600 s) ② BENCH-08 discover·부팅 4개 vs 5개 모듈(`boot_real` · `boot_rehearsal`,
#     1 s + 5 s) ③ r ≤ 3이면 BENCH-03 섬 8개 월드맵(`worldmap`, 3 s + 30 s). 창은 --window-args 하나(headless 행·월드맵 Compact 창까지 도는
#     행렬 = run_matrix.sh --plan p5). 판정 = python3 -I tools/performance/p5_tables.py <세션> <출력>(PT-01은 judge_perf.py pt01을 묶음마다 부른다)
#   · --p6 ui|status|music(P6-M — PHASE6_STEP4_BRIEF 1~3) = BENCH-05 P6 확장(bench_p6.tscn — 실행 이름 조각 `p6_<part>`, 외부 시간 제한 600 s).
#     5회 × 창 두 크기 행렬 = run_matrix.sh --plan p6. 요약 = python3 -I tools/performance/p6_tables.py <세션> <출력>
#   · --plan full = (BENCH-00 · BENCH-02 허브(실제 장면) · BENCH-01 · BENCH-02 대리 번갈아) × 5 + BENCH-02 허브 여유 측정 3회(§3.2·PT-06 ①),
#     quick = BENCH-00·BENCH-02 허브·BENCH-01 각 1회(반복 수 미달 — 요약이 표시). 실행 사이 10 s 쉼(MC-4). 허브 = HUB_SCENE(아래 — P2-D).
#     품질·창·배율 스윕·냉/온까지 도는 측정 행렬 = run_matrix.sh(P3 퍼즐·PT-AB 행렬 = run_matrix.sh --plan p3).
#   · 실행 이름의 종류 조각(P3-M): 허브 장면 = `hub`, 퍼즐 실제 장면(BENCH-01 --scene=PUZZLE_SCENE · BENCH-09) = `puzzle<A|B>_<run|edit>`
#     (예: `…-BENCH-09puzzleB_run-r3-headroom-1920-low`) — summarize_bench.py가 이것으로 장면·방식·구간을 가른다. --card closed면 끝에 `_closed`
#     (`puzzleA_run_closed` — P7, 카드를 닫은 퍼즐 화면 · 옛 이름 = 카드 열린 화면).
#   · --home <폴더> = 측정 전용 사용자 폴더(MC-7 — 셰이더 캐시·user://가 진짜 BoKo 폴더를 건드리지 않게, 냉시작 = 새 폴더 — §1.2).
#     주지 않으면 실행 파일이 보통 사용자 폴더(벤치 빌드 = ~/Library/Application Support/BoKo_bench — override.cfg custom_user_dir_name, D-134 ·
#     에디터 실행 = …/BoKo)에 셰이더 캐시를 쓴다.
#   · P7(P7-K — PERFORMANCE_PLAN v0.6.0 §2.4 · §7.1 · §7.2): 종류 조각 `menu`(BENCH-04 메인 메뉴 — bench_menu.tscn) · `hub_<world>`(BENCH-02
#     --world <module_id> = 실제 월드 허브 — bench_hub.gd 월드 모드. --scene 허브 = 옛 시험 허브 `hub`, A/B 기준만) · `soak`(BENCH-06 — bench_soak.tscn,
#     외부 시간 제한 기본 7800 s = 2 h 10 m) · `soak_stages`(BENCH-06 + --bench-args에 --soak-pass=stages — 44스테이지 메모리 패스, 시간 제한 기본 4200 s). 더한 인수: [--rendering-driver opengl3|opengl3_angle](엔진 인수 — compat 계획) ·
#     [--redraw-counters](실행기 진단 전용 계수기 — 태그 끝에 `redraw`가 붙고 summarize_bench.py가 판정 표에서 뺀다) · [--screenshot](측정 뒤 게임 창
#     그림 한 장 → 실행 폴더 screen.png) · [--bench-args "--키=값 …"](실행기에 그대로 — 예: BENCH-06 `--soak-s=<초> --soak-laps=<n>` · `--soak-pass=stages`, PHASE7_NOTES_L 0절).
#     실행 폴더에 run_env.json(사용자 폴더 이름(경로 아님) · 격리 여부 · 창 · 드라이버 인수 · 계수기)을 더 쓴다. 측정 계획 smoke · p7 · soak · compat와
#     끝 요약 줄 RD_RESULT는 run_matrix.sh(이 스크립트는 실행 한 번 · 옛 계획).
# bash 3.2(macOS 기본)에서 돈다 — 연관 배열·빈 배열 "${a[@]}"(set -u)를 쓰지 않는다.
set -u
EXE=""; PROJECT=""; ISO_HOME=""; PLAN=""; BENCH="BENCH-02"; REP=1; MEAS="real_use"; QUALITY="low"; OUT=""; DEVICE_ID="REF-DEV"
DEVICE_CLASS="ref_dev"; WINDOW_S=""; WARMUP_S=""; WINDOW_ARGS="--windowed --resolution 1920x1080"; TIMEOUT=120; COMMIT=""; DIRTY=""
TIMEOUT_SET=0; TRANSITION_TIMEOUT=600; WORLD=""; MODULES=""; P6=""
P5_WORLDS="adventure_island robo_factory mystery_forest space_adventure"; P5_REHEARSAL="sky_garden"
SCENE=""; RENDER_SCALE=""; TAG=""; MC_WAIT=300; MC_POLL=10; LOAD_MAX="1.0"; CHECK_ONLY=0; PS_LIST_FILE=""; LOAD_OVERRIDE=""; PAUSE_S=10
LAYOUT=""; PMODE=""; CARD=""; DRIVER=""; REDRAW=0; SHOT=0; BENCH_ARGS=""; SOAK_TIMEOUT=7800; FP_EVERY_S=""
CPU_MAX_PCT="15"; CPU_SAMPLE_S=10; CPU_OVERRIDE=""; MC2_METRIC=""
HUB_SCENE="res://tests/performance/bench/bench_hub.tscn"
PUZZLE_SCENE="res://tests/performance/bench/bench_puzzle.tscn"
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
    --timeout) TIMEOUT="$2"; TIMEOUT_SET=1; shift 2 ;;
    --window-s) WINDOW_S="$2"; shift 2 ;;
    --warmup-s) WARMUP_S="$2"; shift 2 ;;
    --commit) COMMIT="$2"; shift 2 ;;
    --dirty) DIRTY="$2"; shift 2 ;;
    --scene) SCENE="$2"; shift 2 ;;
    --world) WORLD="$2"; shift 2 ;;
    --modules) MODULES="$2"; shift 2 ;;
    --p6) P6="$2"; shift 2 ;;
    --render-scale) RENDER_SCALE="$2"; shift 2 ;;
    --tag) TAG="$2"; shift 2 ;;
    --layout) LAYOUT="$2"; shift 2 ;;
    --puzzle-mode) PMODE="$2"; shift 2 ;;
    --card) CARD="$2"; shift 2 ;;
    --rendering-driver) DRIVER="$2"; shift 2 ;;
    --redraw-counters) REDRAW=1; shift ;;
    --screenshot) SHOT=1; shift ;;
    --bench-args) BENCH_ARGS="$2"; shift 2 ;;
    --footprint-every-s) FP_EVERY_S="$2"; shift 2 ;;
    --mc-wait) MC_WAIT="$2"; shift 2 ;;
    --mc-poll) MC_POLL="$2"; shift 2 ;;
    --load-max) LOAD_MAX="$2"; shift 2 ;;
    --cpu-max-pct) CPU_MAX_PCT="$2"; shift 2 ;;
    --cpu-sample-s) CPU_SAMPLE_S="$2"; shift 2 ;;
    --pause-s) PAUSE_S="$2"; shift 2 ;;
    --check-conditions) CHECK_ONLY=1; shift ;;
    --process-list-file) PS_LIST_FILE="$2"; shift 2 ;;
    --load-override) LOAD_OVERRIDE="$2"; shift 2 ;;
    --cpu-override) CPU_OVERRIDE="$2"; shift 2 ;;
    --mc2-metric) MC2_METRIC="$2"; shift 2 ;;
    *) echo "usage: run_bench.sh --exe BIN [--project DIR] [--plan quick|full|p4|p5] [--bench ID --rep N --measurement M] ... | --check-conditions" >&2
       exit 2 ;;
  esac
done
OS_NAME="$(uname -s)"
# MC-2 지표(Q-M1): macOS = 10 s 평균 CPU 사용률, 그 밖(Linux) = 1분 load average. --mc2-metric은 시험 전용 덮어쓰기
if [ -z "$MC2_METRIC" ]; then
  if [ "$OS_NAME" = "Darwin" ]; then MC2_METRIC="cpu"; else MC2_METRIC="load"; fi
fi
case "$MC2_METRIC" in cpu|load) ;; *) echo "[run_bench] --mc2-metric must be cpu or load" >&2; exit 2 ;; esac
case "$CPU_SAMPLE_S" in ''|*[!0-9]*|0) echo "[run_bench] --cpu-sample-s must be a whole number of seconds >= 1" >&2; exit 2 ;; esac
case "$CARD" in ''|open|closed) ;; *) echo "[run_bench] --card must be open or closed" >&2; exit 2 ;; esac
case "$DRIVER" in ''|opengl3|opengl3_angle|opengl3_es) ;; *) echo "[run_bench] --rendering-driver must be opengl3, opengl3_angle or opengl3_es" >&2; exit 2 ;; esac
[ "$REDRAW" = "1" ] && case "$TAG" in *redraw) ;; *) TAG="${TAG:+$TAG-}redraw" ;; esac

json_str() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }
utc_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
abs_dir() { mkdir -p "$1" && (cd "$1" && pwd); }   # N-M-02: 폴더를 만들고 절대 경로로

# --- 측정 조건 ------------------------------------------------------------------------------------------------
# MC-1: 다른 Godot·BoKo 실행 파일 수(실행 파일 이름 = 경로 마지막 조각이 godot*·boko* — 대소문자 무시, N-D13)
count_godot() {
  local list
  if [ -n "$PS_LIST_FILE" ]; then list="$(cat "$PS_LIST_FILE" 2>/dev/null)"; else list="$(ps -A -o comm= 2>/dev/null)"; fi
  printf '%s\n' "$list" | awk '{ sub(/^[ \t]+/, ""); n = split($0, a, "/"); b = tolower(a[n]); if (b ~ /^(godot|boko)/) c++ } END { print c + 0 }'
}

# MC-2(Linux·기록): 1분 load average(macOS sysctl vm.loadavg · Linux /proc/loadavg 첫 값). 못 읽으면 -1(= 조건 모름 → 통과로 치지 않음)
current_load() {
  local v
  if [ -n "$LOAD_OVERRIDE" ]; then v="$LOAD_OVERRIDE"
  elif [ "$OS_NAME" = "Darwin" ]; then v="$(sysctl -n vm.loadavg 2>/dev/null | awk '{print $2}')"
  else v="$(cut -d' ' -f1 /proc/loadavg 2>/dev/null)"; fi
  echo "${v:--1}"
}

# MC-2(macOS — Q-M1): 지금부터 CPU_SAMPLE_S초 동안의 평균 시스템 CPU 사용률(%) = 100 − iostat 둘째 줄 id(첫 줄은 부팅 뒤 평균이라 버린다).
# 못 읽으면 -1. 이 함수는 CPU_SAMPLE_S초 걸린다(주입 값이면 바로).
current_cpu_pct() {
  local v=""
  if [ -n "$CPU_OVERRIDE" ]; then v="$CPU_OVERRIDE"
  elif [ "$OS_NAME" = "Darwin" ]; then
    v="$(iostat -n 0 -C -w "$CPU_SAMPLE_S" -c 2 2>/dev/null | tail -n 1 | awk '$3 ~ /^[0-9]+$/ { print 100 - $3 }')"
  fi
  case "$v" in ''|*[!0-9.]*) v="-1" ;; esac
  echo "$v"
}

# 지금 MC-2 값(지표에 따라 CPU % 또는 load)과 기준
mc2_value() { if [ "$MC2_METRIC" = "cpu" ]; then current_cpu_pct; else current_load; fi; }
mc2_limit() { if [ "$MC2_METRIC" = "cpu" ]; then echo "$CPU_MAX_PCT"; else echo "$LOAD_MAX"; fi; }
load_ok() { awk -v l="$1" -v m="$(mc2_limit)" 'BEGIN { exit !(l + 0 >= 0 && l + 0 <= m + 0) }'; }

power_state() {
  if [ "$OS_NAME" = "Darwin" ]; then pmset -g batt 2>/dev/null | head -n 1 | sed "s/.*'\(.*\)'.*/\1/"; else echo "unknown"; fi
}

# 조건이 맞을 때까지(최대 MC_WAIT 초) 기다린다 → MC_OTHERS · MC_LOAD(MC-2 값) · MC_WAITED (E-7). 한 번 보는 데 걸린 시간
# (CPU 표본 10 s)은 다음 확인까지의 쉼에서 뺀다 — "10 s마다 다시 보며"(§3.1)가 CPU 지표에서도 10 s 주기가 되게.
wait_for_conditions() {
  local start now t0 rest
  start=$(date +%s)
  while :; do
    t0=$(date +%s)
    MC_OTHERS="$(count_godot)"; MC_LOAD="$(mc2_value)"
    if [ "$MC_OTHERS" -eq 0 ] && load_ok "$MC_LOAD"; then break; fi
    now=$(date +%s)
    [ $((now - start)) -ge "$MC_WAIT" ] && break
    rest=$(( MC_POLL - (now - t0) ))
    [ "$rest" -gt 0 ] && sleep "$rest"
  done
  MC_WAITED=$(( $(date +%s) - start ))
}

conditions_json() {  # MC_OTHERS · MC_LOAD(MC-2 값) · MC_WAITED를 쓴다
  local mc1 lok
  mc1=false; [ "$MC_OTHERS" -eq 0 ] && mc1=true
  lok=false; load_ok "$MC_LOAD" && lok=true
  if [ "$MC2_METRIC" = "cpu" ]; then
    printf '{\n "mc2_metric": "cpu_pct_10s",\n "cpu_load_pct_10s_before": %s,\n "load_max_pct": %s,\n "cpu_sample_s": %s,\n "load_avg_1m_record": %s,\n' \
      "$MC_LOAD" "$CPU_MAX_PCT" "$CPU_SAMPLE_S" "$(current_load)"
  else
    printf '{\n "mc2_metric": "load_1m",\n "load_avg_1m_before": %s,\n "load_max": %s,\n' "$MC_LOAD" "$LOAD_MAX"
  fi
  printf ' "load_ok": %s,\n "load_control_failed": %s,\n' "$lok" "$([ "$lok" = true ] && echo false || echo true)"
  printf ' "other_godot_processes": %s,\n "process_count_method": "executable_name",\n "mc1_ok": %s,\n' "$MC_OTHERS" "$mc1"
  printf ' "mc_waited_s": %s,\n "mc_wait_limit_s": %s,\n "power": "%s",\n "logical_cpus": %s,\n "recorded_at_utc": "%s"\n}\n' \
    "$MC_WAITED" "$MC_WAIT" "$(json_str "$(power_state)")" "$(logical_cpus)" "$(utc_now)"
}

logical_cpus() { if [ "$OS_NAME" = "Darwin" ]; then sysctl -n hw.ncpu; else nproc 2>/dev/null || echo 0; fi; }

if [ "$CHECK_ONLY" = "1" ]; then
  MC_OTHERS="$(count_godot)"; MC_LOAD="$(mc2_value)"; MC_WAITED=0
  conditions_json
  exit 0
fi

[ -n "$EXE" ] && [ -x "$EXE" ] || { echo "[run_bench] --exe is required (executable)" >&2; exit 2; }
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$(abs_dir "${OUT:-$PWD/bench_results}")" || { echo "[run_bench] cannot create --out" >&2; exit 2; }
[ -n "$ISO_HOME" ] && { ISO_HOME="$(abs_dir "$ISO_HOME")" || { echo "[run_bench] cannot create --home" >&2; exit 2; }; }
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
  printf ' "build_source": "%s",\n "model_recorded": false,\n "note": "computer name, user name and device model are intentionally not recorded",\n "recorded_at_utc": "%s"\n}\n' \
    "$BUILD_SOURCE" "$(utc_now)"
}

gpu_util() {
  if [ "$OS_NAME" = "Darwin" ]; then
    ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | grep -o '"Device Utilization %"=[0-9]*' | head -n 1 | cut -d= -f2
  else
    cat /sys/class/drm/card*/device/gpu_busy_percent 2>/dev/null | head -n 1
  fi
}

# footprint_kib(머리 주석 — v0.6.1): macOS phys_footprint(바이트 → KiB) · Linux RssAnon + VmSwap(kB). 못 읽으면 빈 출력
footprint_kib() {
  if [ "$OS_NAME" = "Darwin" ]; then
    footprint -f bytes -p "$1" 2>/dev/null | sed -n 's/.*Footprint: \([0-9][0-9]*\) B.*/\1/p' | head -n 1 | awk '{ printf "%d", $1 / 1024 }'
  elif [ -r "/proc/$1/status" ]; then
    awk '/^RssAnon:/ { a = $2; f = 1 } /^VmSwap:/ { s = $2 } END { if (f) printf "%d", a + s }' "/proc/$1/status" 2>/dev/null
  fi
}

cpu_seconds() {  # ps time= → 초 ([[dd-]hh:]mm:ss[.cc])
  ps -o time= -p "$1" 2>/dev/null | awk '{ n = split($1, a, /[-:]/); s = 0; for (i = 1; i <= n; i++) s = s * 60 + a[i]; if (index($1, "-") > 0) s += 0; print s }'
}

one_run() {  # $1 bench $2 rep $3 measurement [$4 scene — "-" = 대리 장면] [$5 world — "-" = 없음] [$6 modules — "-" = 없음] [$7 warmup $8 window]
  local bench="$1" rep="$2" meas="$3" scene="${4:-$SCENE}" world="${5:-$WORLD}" modules="${6:-$MODULES}" warm="${7:-$WARMUP_S}" win="${8:-$WINDOW_S}"
  [ "$scene" = "-" ] && scene=""
  [ "$world" = "-" ] && world=""
  [ "$modules" = "-" ] && modules=""
  local kind=""
  [ -n "$scene" ] && kind="hub"
  if [ "$bench" = "BENCH-09" ] || [ "$scene" = "$PUZZLE_SCENE" ]; then kind="puzzle${LAYOUT:-A}_${PMODE:-run}"; [ "$CARD" = "closed" ] && kind="${kind}_closed"; fi
  [ "$bench" = "BENCH-05" ] && kind="transition"   # W1 축약 전환 대본(늘 bench_transition.tscn — --scene 무시)
  [ "$bench" = "BENCH-05" ] && [ -n "$world" ] && kind="transition_$world"   # P5 한 바퀴(bench_worlds.tscn)
  [ "$bench" = "BENCH-08" ] && kind="boot_${modules:-real}"                   # P5 discover·부팅(bench_boot.tscn)
  [ "$bench" = "BENCH-03" ] && kind="worldmap"                                # P5 섬 8개 월드맵(bench_worldmap.tscn)
  [ "$bench" = "BENCH-05" ] && [ -n "$P6" ] && kind="p6_$P6"                   # P6 UI-016 · 보코 상태 · 음악(bench_p6.tscn)
  [ "$bench" = "BENCH-02" ] && [ -n "$world" ] && kind="hub_$world"             # P7 실제 월드 허브(bench_hub.gd 월드 모드)
  [ "$bench" = "BENCH-04" ] && kind="menu"                                      # P7 메인 메뉴(bench_menu.tscn)
  [ "$bench" = "BENCH-06" ] && kind="soak"                                      # P7 장시간(bench_soak.tscn — P7-L)
  case " $BENCH_ARGS " in *" --soak-pass=stages "*) [ "$bench" = "BENCH-06" ] && kind="soak_stages" ;; esac   # PT-02 44스테이지 메모리 패스(N-L07)
  local tmo="$TIMEOUT"
  [ "$bench" = "BENCH-05" ] && [ "$TIMEOUT_SET" = "0" ] && tmo="$TRANSITION_TIMEOUT"
  [ "$bench" = "BENCH-06" ] && [ "$TIMEOUT_SET" = "0" ] && tmo="$SOAK_TIMEOUT"
  [ "$kind" = "soak_stages" ] && [ "$TIMEOUT_SET" = "0" ] && tmo=4200           # 스테이지 패스 상한 3600 s + 600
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
  if [ "$MC2_METRIC" = "cpu" ]; then
    load_ok "$MC_LOAD" || mc2="LOAD_CONTROL_FAILED(cpu=${MC_LOAD}% waited=${MC_WAITED}s)"
  else
    load_ok "$MC_LOAD" || mc2="LOAD_CONTROL_FAILED(load=$MC_LOAD waited=${MC_WAITED}s)"
  fi
  local args=()
  [ -n "$PROJECT" ] && args+=(--path "$PROJECT")
  # shellcheck disable=SC2206
  local wargs=($WINDOW_ARGS)
  [ ${#wargs[@]} -gt 0 ] && args+=("${wargs[@]}")
  [ -n "$DRIVER" ] && args+=(--rendering-driver "$DRIVER")
  # 에디터 바이너리(--project)만 씬 경로를 받는다. 벤치 빌드(릴리스 템플릿)는 옆의 override.cfg가 시작 씬을 정한다
  [ -n "$PROJECT" ] && args+=(res://tests/performance/bench/bench_runner.tscn)
  args+=(-- "--bench=$bench" "--rep=$rep" "--quality=$QUALITY"
         "--measurement=$meas" "--bench-out=$dir" "--run-id=$run_id" "--device-id=$DEVICE_ID" "--device-class=$DEVICE_CLASS")
  [ -n "$COMMIT" ] && args+=("--build-commit=$COMMIT")
  [ -n "$DIRTY" ] && args+=("--build-dirty=$DIRTY")
  [ -n "$scene" ] && args+=("--scene=$scene")
  [ -n "$LAYOUT" ] && args+=("--layout=$LAYOUT")
  [ -n "$PMODE" ] && args+=("--puzzle-mode=$PMODE")
  [ -n "$CARD" ] && args+=("--card=$CARD")
  [ -n "$RENDER_SCALE" ] && args+=("--render-scale=$RENDER_SCALE")
  [ -n "$world" ] && args+=("--world=$world")
  [ -n "$modules" ] && args+=("--modules=$modules")
  [ -n "$P6" ] && [ "$bench" = "BENCH-05" ] && args+=("--p6=$P6")
  [ -n "$win" ] && args+=("--window=$win")
  [ -n "$warm" ] && args+=("--warmup=$warm")
  [ "$REDRAW" = "1" ] && args+=("--redraw-counters")
  [ "$SHOT" = "1" ] && args+=("--screenshot=$dir/screen.png")
  # shellcheck disable=SC2206
  local bargs=($BENCH_ARGS)
  [ ${#bargs[@]} -gt 0 ] && args+=("${bargs[@]}")
  if [ -n "$ISO_HOME" ]; then
    mkdir -p "$ISO_HOME/.local/share" "$ISO_HOME/.config"
    env HOME="$ISO_HOME" XDG_DATA_HOME="$ISO_HOME/.local/share" XDG_CONFIG_HOME="$ISO_HOME/.config" "$EXE" "${args[@]}" \
      < /dev/null > "$dir/stdout.log" 2>&1 &
  else
    "$EXE" "${args[@]}" < /dev/null > "$dir/stdout.log" 2>&1 &
  fi
  local pid=$!
  echo "t_s,rss_kib,footprint_kib" > "$dir/rss.csv"; echo "t_s,proc_cpu_time_s,proc_cpu_pct" > "$dir/cpu.csv"; echo "t_s,gpu_util_pct,scope" > "$dir/gpu_util.csv"
  local t0 prev_c=0 prev_t=0 timed_out=0 fp_last=-999 fp_every="$FP_EVERY_S"
  [ -n "$fp_every" ] || fp_every=1
  t0=$(perl -MTime::HiRes=time -e 'printf "%.3f", time')
  while kill -0 "$pid" 2>/dev/null; do
    local now t rss c pct
    now=$(perl -MTime::HiRes=time -e 'printf "%.3f", time')
    t=$(awk -v a="$now" -v b="$t0" 'BEGIN { printf "%.2f", a - b }')
    rss="$(ps -o rss= -p "$pid" 2>/dev/null | tr -d ' ')"
    c="$(cpu_seconds "$pid")"
    if [ -n "$rss" ] && [ -n "$c" ]; then
      pct=$(awk -v c="$c" -v pc="$prev_c" -v t="$t" -v pt="$prev_t" 'BEGIN { if (t > pt) printf "%.1f", (c - pc) / (t - pt) * 100; else print "0.0" }')
      local fp=""
      if awk -v t="$t" -v l="$fp_last" -v e="$fp_every" 'BEGIN { exit !(t - l >= e) }'; then fp="$(footprint_kib "$pid")"; [ -n "$fp" ] && fp_last="$t"; fi   # 못 읽으면 다음 표본에서 다시
      echo "$t,$rss,$fp" >> "$dir/rss.csv"; echo "$t,$c,$pct" >> "$dir/cpu.csv"
      prev_c="$c"; prev_t="$t"
    fi
    echo "$t,$(gpu_util),system" >> "$dir/gpu_util.csv"   # macOS ioreg·Linux gpu_busy_percent = 장치 전체 값
    if awk -v t="$t" -v lim="$tmo" 'BEGIN { exit !(t > lim) }'; then
      timed_out=1; kill -9 "$pid" 2>/dev/null; break
    fi
    sleep 1
  done
  wait "$pid" 2>/dev/null
  local code=$?
  run_env_json "$dir" > "$dir/run_env.json"
  [ $timed_out -eq 1 ] && printf '{ "result": "TIMEOUT", "timeout_s": %s }\n' "$tmo" > "$dir/timeout.json"
  local line
  line="$(grep '^BOKO_BENCH RESULT:' "$dir/stdout.log" | tail -n 1)"
  echo "$bench$kind	$rep	$meas	exit=$code	timeout=$timed_out	mc2=$mc2	${line:-no result line}" | tee -a "$SESSION/summary.txt"
}

# 실행 환경(P7-K): 사용자 폴더 이름(경로 아님 — 공개 저장소) · 격리 확인(그 폴더 안에 BoKo 사용자 폴더가 생겼나 — macOS ~/Library/Application Support,
# Linux XDG_DATA_HOME) · 창 인수 · 드라이버 인수 · 계수기 · 스크린샷
run_env_json() {
  local iso=false hname="" shot=false ud
  if [ -n "$ISO_HOME" ]; then
    hname="$(basename "$ISO_HOME")"
    # 게임 사용자 폴더가 격리 HOME 아래 생겼나 — 벤치 빌드 = BoKo_bench(override.cfg custom_user_dir_name — D-134 Q-K-1), 에디터 실행 = BoKo
    for ud in "Library/Application Support/BoKo_bench" "Library/Application Support/BoKo" ".local/share/BoKo_bench" ".local/share/BoKo" \
              ".local/share/godot/app_userdata/BoKo"; do
      [ -d "$ISO_HOME/$ud" ] && iso=true
    done
  fi
  [ -f "$1/screen.png" ] && shot=true
  printf '{\n "home": "%s",\n "home_isolated": %s,\n "window_args": "%s",\n "rendering_driver_arg": "%s",\n "redraw_counters": %s,\n "screenshot": %s\n}\n' \
    "$(json_str "$hname")" "$iso" "$(json_str "$WINDOW_ARGS")" "$(json_str "$DRIVER")" "$([ "$REDRAW" = "1" ] && echo true || echo false)" "$shot"
}

device_json > "$SESSION/device.json"
if [ -z "$PLAN" ]; then
  one_run "$BENCH" "$REP" "$MEAS"
else
  steps=()
  if [ "$PLAN" = "quick" ]; then
    steps+=("BENCH-00 1 real_use -" "BENCH-02 1 real_use $HUB_SCENE" "BENCH-01 1 real_use -")
  elif [ "$PLAN" = "p4" ]; then
    for r in 1 2 3 4 5; do steps+=("BENCH-05 $r real_use -"); done
  elif [ "$PLAN" = "p5" ]; then
    # 한 줄 = bench rep meas scene world modules warmup window(머리 주석 --plan p5 — --warmup-s·--window-s를 주면 그 값)
    for r in 1 2 3 4 5; do
      for w in $P5_WORLDS; do steps+=("BENCH-05 $r real_use - $w real ${WARMUP_S:-3} ${WINDOW_S:-10}"); done
      steps+=("BENCH-05 $r real_use - $P5_REHEARSAL rehearsal ${WARMUP_S:-3} ${WINDOW_S:-10}")
      steps+=("BENCH-08 $r real_use - - real ${WARMUP_S:-1} ${WINDOW_S:-5}" "BENCH-08 $r real_use - - rehearsal ${WARMUP_S:-1} ${WINDOW_S:-5}")
      [ $r -le 3 ] && steps+=("BENCH-03 $r real_use - - map ${WARMUP_S:-3} ${WINDOW_S:-30}")
    done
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
