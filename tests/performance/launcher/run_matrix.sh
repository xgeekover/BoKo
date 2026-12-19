#!/bin/bash
# BoKo 측정 행렬 — macOS·Linux (PERFORMANCE_PLAN §3 측정 규칙 · §1.2 냉/온 · PT-06 ①② · §10.2 "명령" 칸 — Phase 2 수정 라운드 B-09).
# 측정 순서·반복 수·기다림을 저장소 안 이 한 파일이 정한다(첫 M4 측정은 git 밖 스크래치 오케스트레이터였다 — 기록만으로 다시 돌릴 수 없었다).
# 실행마다 같은 폴더의 run_bench.sh를 한 번 부른다(조건 MC-1·MC-2 기다림·건너뜀·"부하 통제 실패" 표시는 run_bench.sh — E-7).
#
# 순서(설정을 번갈아 — MC-4, 실행 사이 --pause-s 쉼):
#   ① 냉/온시작 × --reps-coldwarm(기본 5 — §1.2 "각각 따로 5회"): 냉 = 새 측정 전용 사용자 폴더(셰이더 캐시 없음) → 온 = 같은 폴더 바로 다음.
#      BENCH-02 허브(실제 장면), 첫 창, low. 태그 <창>-low-cold / <창>-low-warm1.
#   ② 실사용 측정(vsync 켬 — 판정용) × --reps-real(기본 5 — §3.2): 창마다 BENCH-00 low → 품질마다 (BENCH-02 허브 · BENCH-01 대리 · BENCH-02 대리).
#   ③ 여유 측정(vsync 끔) × --reps-headroom(기본 3 — PT-06 ①): 창마다 허브 품질 3(**배율 1.0을 명시** — low 품질 기본 배율은 0.75라
#      명시하지 않으면 스윕의 1.0 기준점이 0.75가 된다) → BENCH-01 low → BENCH-02 대리 low(품질 기본 배율),
#      같은 반복 안에 배율 스윕 × --reps-sweep(기본 3 — PT-06 ②): 허브 첫 창 low 배율 --sweep-scales(기본 0.75 0.5; 1.0은 ③의 허브 값).
#   기본값 = 계약 그대로 146회(약 2시간 + 조건 기다림). 줄이면(--reps-*) summarize_bench.py가 "반복 수 미달"로 드러낸다.
# --plan p3(P3-M — PERFORMANCE_PLAN §7.1 BENCH-01·09, §8 PT-AB): 퍼즐 실제 장면(bench_puzzle.tscn — 제품 셸·퍼즐 화면·견본 모듈 perf_worst)만:
#   반복 r마다 창마다 품질(--qualities, p3 기본 "low medium")마다 ① BENCH-01 실제(방식 A·실행 중) 실사용 ② BENCH-09 A/B 번갈아
#   (실행 중·편집만) × (여유 측정 — Δ 판정 값 · 실사용) — 반복 수 = --reps-ab(기본 5, PT-AB "5회씩"), BENCH-01 여유 측정은 --reps-headroom(3).
#   창 기본 "1920x1080 1366x768"(PT-AB 절차). 4K·UI 배율 1.5 행은 화면이 그만큼 큰 기기에서만(--windows에 3840x2160 — 화면보다 큰 창은 줄어든다).
#   기본값 = 4 + 4 × 5 × 2 × 2 × 2 × 2 … 실행 수는 --dry-run이 센다. 방식 B는 비교용 Mock(bench_puzzle.gd 머리 주석).
# --plan p4(P4-I2 — §7.1 BENCH-05 W1 축약 · §8 PT-01 "각 5회, 실행마다 새 프로세스"): BENCH-05 × --reps-real(기본 5), 첫 창 · low,
#   실행 이름 조각 `transition`, 외부 시간 제한 기본 600 s(§7.1 바퀴당 — --timeout을 주면 그 값). 판정 = python3 -I tools/performance/judge_perf.py pt01 <세션>
#   (summarize_bench.py는 BENCH-05 실행을 세지 않는다 — 전환 값은 결과 transitions[]).
# --plan p5(P5-M — §7.1 BENCH-03·05·08 · §8 PT-01 ①②③·PT-02·PT-04 · §10.1 P5 행): 반복 r(--reps-real, 기본 5)마다 창마다(--p5-windows, 기본
#   "1920x1080 headless" — headless = --headless, PT-01 "창 + headless") ① BENCH-05 네 월드 + 리허설 견본 한 바퀴씩(`transition_<world>` — 대상
#   월드 첫 진입 · 가장 큰·작은 보드 · 퍼즐에서 돌아옴 · 지도 순서 다음 월드로 교차 진입, sky_garden = 모듈 묶음 rehearsal, 워밍업 3 s + 창 10 s,
#   외부 시간 제한 600 s) → (첫 창만) ② BENCH-08 discover·부팅 4개 vs 5개 모듈 번갈아(`boot_real` · `boot_rehearsal`, 1 s + 5 s) →
#   ③ r ≤ --reps-map(기본 3)이면 BENCH-03 섬 8개 월드맵(`worldmap`, 3 s + 30 s)을 --map-windows(기본 "1280x720 1920x1080" — 1280×720 = Compact
#   4개/쪽(0.2.0 월드맵), 1920×1080 = Regular 6개/쪽)마다. --warmup-s·--window-s를 주면 모든 실행에 그 값. 품질 low(--qualities 첫 값).
#   요약·판정 = python3 -I tools/performance/p5_tables.py <세션> <출력 폴더>(PT-01 = judge_perf.py pt01을 묶음(실제 4 · 리허설) × 창마다,
#   BENCH-03 프레임 = summarize_bench.py).
# --plan p6(P6-M — PHASE6_STEP4_BRIEF 1~3 · REQ-UI-016 · ADR-0024 · OD-10): 반복 r(--reps-real, 기본 5)마다 ① BENCH-05 `p6_ui`(UI-016 틀 기록 —
#   화면 전환 · 모달 4개 · 보코 동작 · 알림)를 --p6-windows(기본 "1280x720 1920x1080" — Compact · Regular)마다 ② `p6_status`(보코 상태 열고 닫기
#   10번 × 월드맵·허브)를 같은 창마다 ③ `p6_music`(곡 바꾸기 · 네 월드 흐름 두 바퀴)을 첫 창이 아닌 마지막 창(Regular) 하나에서. 워밍업 1 s + 창 5 s
#   (대본이 측정 — 창은 허브·월드맵 체류), 외부 시간 제한 600 s, 품질 low. 요약 = python3 -I tools/performance/p6_tables.py <세션> <출력 폴더>.
# --plan smoke|p7|soak|compat(P7-K — PERFORMANCE_PLAN v0.6.0 §2.4 · §7.1 · §7.3, Windows run_bench.ps1 -Plan과 같은 이름 · 같은 실행 목록):
#   창 = --p7-window(기본 fs = 기기 기본 해상도 전체 화면 — 태그 첫 조각 fs, 요약 표 "기본") · 품질 low(③ ④만 medium) · 허브 = 실제 월드 허브
#   --hub-world(기본 robo_factory — BENCH-02 `hub_<world>`, Q-S-11) · 메뉴 = BENCH-04 `menu`.
#   smoke(8번): BENCH-00 · 01(퍼즐 A 실행 중 — 카드 열림 · 이어서 카드 닫힘 `puzzleA_run_closed`, Queen 결정 D-134 Q-K-5) · 02 · 03 · 04 · 05(한 월드 한 바퀴 —
#     지도 첫 월드) · 08(온 — 공용 사용자 폴더, 맨 끝) 각 1회, 워밍업 1 s + 창 5 s.
#   p7(140번 = 112 + 퍼즐 카드 닫힘 28 — 반복 r = 1..5마다 설정을 번갈아, MC-4): ① BENCH-01 · 02 · 03 · 04 실사용(r ≤ 5) · 여유(r ≤ 3, 품질 기본 배율 = low 0.75)
#     ② BENCH-01 · 02 여유 배율 스윕 --p7-sweep(기본 "1.0 0.5" — 0.75 점 = ① 여유) r ≤ 3, 태그 끝 s<배율> ③ BENCH-01 · 02 medium 여유 r ≤ 3
#     ④ BENCH-09 방식 A · B 번갈아(실행 중 · 여유 — PT-AB Δ 판정 값) × low · medium r ≤ 5 ⑤ BENCH-05 네 월드 한 바퀴씩 r ≤ 5(3 s + 10 s)
#     ⑥ BENCH-08 냉(새 사용자 폴더 home_cold_r<r>) → 온(같은 폴더 바로 다음) r ≤ 5(1 s + 5 s) ⑦ BENCH-05 P6 `ui` · `status` r ≤ 3(창 --p7-p6-window,
#     기본 1280x720 — 1 s + 5 s) ⑧ BENCH-01 · 02 실사용 r ≤ 3(창 --p7-small-window, 기본 1280x720 — §9 P 열 참고).
#     **퍼즐 카드(Queen 결정 P7-O1 Q-O1-1 · D-134 Q-K-4)**: ① BENCH-01(PT-04) · ④ BENCH-09(PT-AB) 줄은 --p7-cards(기본 "open closed")마다 한 줄씩 — 같은 반복
#     안에서 open 바로 뒤 closed(종류 조각 `puzzleA_run_closed` — 측정 전에 새 블록 카드를 「알았어!」로 닫은 화면). ② 스윕 · ③ medium · ⑧ 작은 창은 open만.
#     기본 = 112 + 28 = 140번(--p7-cards open이면 옛 112번, closed면 ① ④가 closed인 112번).
#   soak(1번): BENCH-06 `soak`(P7-L 장면 bench_soak.tscn — PHASE7_NOTES_L 0절 진입 꼴): 실행기 인수 --soak-s=<--soak-s, 기본 7200 초>
#     (+ --soak-laps=<n> — 주면만, 장면 기본 20바퀴), 외부 시간 제한 = soak_s + 600 s. --soak-pass stages = PT-02 44스테이지 메모리 패스(soak 바퀴와
#     다른 실행 1회 — 종류 조각 `soak_stages`, 실행기 인수 --soak-pass=stages, 시간 제한 3600 + 600 s).
#   compat(14번): --drivers(기본 "opengl3_angle opengl3")를 번갈아 r ≤ 3마다 BENCH-01 · 02 실사용, 끝에 BENCH-08 온 1번씩(태그 끝 angle | gl3 — 엔진 인수
#     --rendering-driver). 요약 도구는 결과 device.rendering_driver(실제 경로)로 설정을 가른다.
#   결과 폴더 = --out(기본 build/perf/<결과 이름>) — 결과 이름 `<YYYY-MM-DD>_<device_id>_P7_<plan>_<commit7>`(§7.3 — 날짜 = 이 컴퓨터의 오늘,
#   commit7 = --project 저장소 git 또는 실행 파일 옆 build_info.json, 없으면 unknown. 같은 날 같은 계획이 이미 있으면 끝에 -2 · -3).
#   그 안: plan.json(계획 이름 · 실행 목록 runs[] · 반복 수) · summary.txt(실행마다 한 줄) · rd_result.txt · conditions_session.txt · runs/<stamp>/….
#   끝 줄 **RD_RESULT**(세션은 이 줄만 읽는다 — 절대 경로 없음): `RD_RESULT: plan=<p> name=<결과 이름> runs=<계획 수> completed=<n> failed=<n>
#   skipped=<n> timeout=<n> missing=<n> load_failed=<n> driver=<실제 드라이버들> gpu_timer=yes|no|mixed|none rss=ok|empty:<n>
#   footprint=ok|empty:<n>(v0.6.1 — rss.csv footprint_kib 열이 모두 빈 실행 수) drawn=ok|short:<n> errors=<ERROR 줄 수> home=isolated|shared|mixed|none
#   userdir=<게임 사용자 폴더 이름들> card=ok|wrong:<n>|none zip=- check=ok|<까닭,…>` — userdir = 실행기 끝 줄 userdir=(벤치 빌드 override.cfg
#   custom_user_dir_name = BoKo_bench — D-134 Q-K-1), card = 퍼즐 실행의 카드 상태가 설정과 다른 수(끝 줄 card=<요청>:<측정 직전 open|shut>).
#   check 까닭 = failed · skipped · missing · driver(compat 밖에서 opengl3가 아님) · rss · footprint · drawn · home · userdir(BoKo_bench가 아님) · card. --redraw-counters(모든 실행에 진단 계수기 — 판정 표에서 빠진다) · --screenshots(실행마다 게임 창 그림 screen.png).
# 출력: <세션>/plan.json(이 계획 — summarize가 읽는다) · conditions_session.txt(세션 시작·이어 쓰기 때 조건 — 부하·Godot 수만) ·
#   runs/<stamp>/<run_id>/…(run_bench.sh) · home/(실사용·여유 공용 사용자 폴더) · home_cold_rN/(냉시작마다 새 폴더).
#   요약: python3 -I tools/development/summarize_bench.py <세션> <출력 폴더>
#
# 사용: tests/performance/launcher/run_matrix.sh --exe <벤치 빌드 실행 파일> [--project <저장소>(에디터 바이너리 — 참고값)]
#         [--out <세션 폴더>(기본 build/perf/<UTC>_<device_id>)] [--resume <세션 폴더>(이미 결과가 있는 실행은 건너뜀 — 중간에 멈춘 세션 이어 쓰기)]
#         [--device-id M4-DEV] [--device-class ref_dev] [--windows "1920x1080 1280x720"] [--qualities "low medium high"]
#         [--reps-real 5] [--reps-headroom 3] [--reps-sweep 3] [--reps-coldwarm 5] [--sweep-scales "0.75 0.5"]
#         [--plan p2|p3|p4|p5|p6](기본 p2 = 위 ①②③) [--p5-windows "1920x1080 headless"] [--p6-windows "1280x720 1920x1080"] [--map-windows "1280x720 1920x1080"] [--reps-map 3](p5) [--reps-ab 5] [--ab-modes "run edit"] [--ab-measurements "headroom real_use"](p3 — 줄이면
#         기록에 "설정 축소"로 적는다. 예: M4 참고 측정은 vsync 상한(약 40 FPS) 때문에 실사용 A/B가 의미 없어 --ab-measurements headroom)
#         [--pause-s 10] [--mc-wait 300] [--mc-poll 10] [--cpu-max-pct 15] [--cpu-sample-s 10] [--load-max 1.0] [--timeout 120]
#         [--warmup-s 3] [--window-s 30] [--dry-run](실행 목록만 출력)
#         · P7(smoke|p7|soak|compat): [--p7-window fs] [--p7-small-window 1280x720] [--p7-p6-window 1280x720] [--p7-sweep "1.0 0.5"] [--p7-cards "open closed"]
#           [--hub-world robo_factory] [--soak-s 7200] [--soak-laps N] [--soak-pass laps|stages] [--drivers "opengl3_angle opengl3"] [--redraw-counters] [--screenshots]
#         · 시험 전용(run_bench.sh로 넘김): [--process-list-file F] [--cpu-override X] [--load-override X] [--mc2-metric cpu|load]
# MC-2(Q-M1): macOS = 측정 전 10 s 평균 CPU 사용률 ≤ --cpu-max-pct, Linux = 1분 load ≤ --load-max — 판정은 run_bench.sh(머리 주석).
# 경로(P2-M N-M-02): --out·--resume은 절대 경로로 바꿔 쓴다(상대 경로면 실행마다 넘기는 HOME·XDG_*_HOME이 상대가 되어 냉시작 격리가
#   작업 폴더에 기댄다). --resume 폴더가 없으면 새로 만들지 않고 멈춘다(오타로 빈 세션이 생기지 않게).
# bash 3.2(macOS 기본)에서 돈다 — 연관 배열·빈 배열 "${a[@]}"(set -u)를 쓰지 않는다.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
RUN_BENCH="$HERE/run_bench.sh"
HUB_SCENE="res://tests/performance/bench/bench_hub.tscn"
PUZZLE_SCENE="res://tests/performance/bench/bench_puzzle.tscn"
P5_WORLDS="adventure_island robo_factory mystery_forest space_adventure"; P5_REHEARSAL="sky_garden"
P5_WINDOWS="1920x1080 headless"; MAP_WINDOWS="1280x720 1920x1080"; REPS_MAP=3; P6_WINDOWS="1280x720 1920x1080"
P7_WINDOW="fs"; P7_SMALL="1280x720"; P7_P6W="1280x720"; P7_SWEEP="1.0 0.5"; P7_CARDS="open closed"; HUB_WORLD="robo_factory"; SOAK_S=7200; SOAK_LAPS=""; SOAK_PASS="laps"
DRIVERS="opengl3_angle opengl3"; REDRAW=0; SHOTS=0; RESULT_NAME=""
MPLAN="p2"; REPS_AB=5; WINDOWS_SET=0; QUALITIES_SET=0; AB_MODES="run edit"; AB_MEAS="headroom real_use"
EXE=""; PROJECT=""; OUT=""; RESUME=""; DEVICE_ID="REF-DEV"; DEVICE_CLASS="ref_dev"; WINDOWS="1920x1080 1280x720"; QUALITIES="low medium high"
REPS_REAL=5; REPS_HEAD=3; REPS_SWEEP=3; REPS_CW=5; SWEEP_SCALES="0.75 0.5"; PAUSE_S=10; MC_WAIT=300; MC_POLL=10; LOAD_MAX="1.0"
TIMEOUT=120; WARMUP_S=""; WINDOW_S=""; DRY=0; PS_LIST_FILE=""; LOAD_OVERRIDE=""; TIMEOUT_SET=0
CPU_MAX_PCT="15"; CPU_SAMPLE_S=10; CPU_OVERRIDE=""; MC2_METRIC=""
while [ $# -gt 0 ]; do
  case "$1" in
    --exe) EXE="$2"; shift 2 ;;
    --project) PROJECT="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --resume) RESUME="$2"; shift 2 ;;
    --device-id) DEVICE_ID="$2"; shift 2 ;;
    --device-class) DEVICE_CLASS="$2"; shift 2 ;;
    --windows) WINDOWS="$2"; WINDOWS_SET=1; shift 2 ;;
    --qualities) QUALITIES="$2"; QUALITIES_SET=1; shift 2 ;;
    --plan) MPLAN="$2"; shift 2 ;;
    --reps-ab) REPS_AB="$2"; shift 2 ;;
    --p5-windows) P5_WINDOWS="$2"; shift 2 ;;
    --p6-windows) P6_WINDOWS="$2"; shift 2 ;;
    --map-windows) MAP_WINDOWS="$2"; shift 2 ;;
    --reps-map) REPS_MAP="$2"; shift 2 ;;
    --ab-modes) AB_MODES="$2"; shift 2 ;;
    --ab-measurements) AB_MEAS="$2"; shift 2 ;;
    --reps-real) REPS_REAL="$2"; shift 2 ;;
    --reps-headroom) REPS_HEAD="$2"; shift 2 ;;
    --reps-sweep) REPS_SWEEP="$2"; shift 2 ;;
    --reps-coldwarm) REPS_CW="$2"; shift 2 ;;
    --sweep-scales) SWEEP_SCALES="$2"; shift 2 ;;
    --pause-s) PAUSE_S="$2"; shift 2 ;;
    --mc-wait) MC_WAIT="$2"; shift 2 ;;
    --mc-poll) MC_POLL="$2"; shift 2 ;;
    --load-max) LOAD_MAX="$2"; shift 2 ;;
    --cpu-max-pct) CPU_MAX_PCT="$2"; shift 2 ;;
    --cpu-sample-s) CPU_SAMPLE_S="$2"; shift 2 ;;
    --timeout) TIMEOUT="$2"; TIMEOUT_SET=1; shift 2 ;;
    --warmup-s) WARMUP_S="$2"; shift 2 ;;
    --window-s) WINDOW_S="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --p7-window) P7_WINDOW="$2"; shift 2 ;;
    --p7-small-window) P7_SMALL="$2"; shift 2 ;;
    --p7-p6-window) P7_P6W="$2"; shift 2 ;;
    --p7-sweep) P7_SWEEP="$2"; shift 2 ;;
    --p7-cards) P7_CARDS="$2"; shift 2 ;;
    --hub-world) HUB_WORLD="$2"; shift 2 ;;
    --soak-s) SOAK_S="$2"; shift 2 ;;
    --soak-laps) SOAK_LAPS="$2"; shift 2 ;;
    --soak-pass) SOAK_PASS="$2"; shift 2 ;;
    --drivers) DRIVERS="$2"; shift 2 ;;
    --redraw-counters) REDRAW=1; shift ;;
    --screenshots) SHOTS=1; shift ;;
    --process-list-file) PS_LIST_FILE="$2"; shift 2 ;;
    --load-override) LOAD_OVERRIDE="$2"; shift 2 ;;
    --cpu-override) CPU_OVERRIDE="$2"; shift 2 ;;
    --mc2-metric) MC2_METRIC="$2"; shift 2 ;;
    *) echo "usage: run_matrix.sh --exe BIN [--project DIR] [--out DIR | --resume DIR] [--reps-real 5 ...] [--dry-run]" >&2; exit 2 ;;
  esac
done

# --- 계획(한 줄 = bench|kind|rep|meas|quality|window|tag|scale|home|driver|warmup|window_s — 뒤 셋은 P7, 비면 종류로 정함) ---------------------
# kind: hub = 허브 실제 장면 · puzzle<A|B>_<run|edit> = 퍼즐 실제 장면(방식·구간) · - = 대리/빈 장면 ·
#   (p5) transition_<world> = BENCH-05 한 바퀴 · boot_<real|rehearsal> = BENCH-08 · worldmap = BENCH-03. 창 headless = --headless ·
#   (p6) p6_<ui|status|music> = BENCH-05 P6 확장 · (P7) hub_<world> = 실제 월드 허브 · menu = BENCH-04 · soak = BENCH-06. 창 fs = --fullscreen
case "$MPLAN" in p2|p3|p4|p5|p6|smoke|p7|soak|compat) ;;
  *) echo "[run_matrix] --plan must be p2, p3, p4, p5, p6, smoke, p7, soak or compat" >&2; exit 2 ;; esac
case "$SOAK_S" in ''|*[!0-9]*|0) echo "[run_matrix] --soak-s must be a whole number of seconds >= 1" >&2; exit 2 ;; esac
case "$SOAK_LAPS" in '') ;; *[!0-9]*|0) echo "[run_matrix] --soak-laps must be a whole number >= 1" >&2; exit 2 ;; esac
case "$SOAK_PASS" in laps|stages) ;; *) echo "[run_matrix] --soak-pass must be laps or stages" >&2; exit 2 ;; esac
[ -n "$(echo $P7_CARDS)" ] || { echo "[run_matrix] --p7-cards must name open and/or closed" >&2; exit 2; }
for c0 in $P7_CARDS; do case "$c0" in open|closed) ;; *) echo "[run_matrix] --p7-cards must name open and/or closed" >&2; exit 2 ;; esac; done
IS_P7=0; case "$MPLAN" in smoke|p7|soak|compat) IS_P7=1 ;; esac
if [ "$MPLAN" = "p4" ] && [ "$TIMEOUT_SET" = "0" ]; then TIMEOUT=600; fi
if [ "$MPLAN" = "p3" ]; then
  [ "$WINDOWS_SET" = "1" ] || WINDOWS="1920x1080 1366x768"
  [ "$QUALITIES_SET" = "1" ] || QUALITIES="low medium"
fi
PLAN=()
first_window="${WINDOWS%% *}"
res_of() { echo "${1%%x*}"; }
add() { PLAN+=("$1|$2|$3|$4|$5|$6|$7|$8|$9|${10:-}|${11:-}|${12:-}"); }
drv_tag() { case "$1" in opengl3_angle) echo angle ;; opengl3) echo gl3 ;; *) echo "$1" ;; esac; }
# P7 한 줄: bench kind rep meas quality window [태그 꼬리] [배율] [home] [driver] [warmup] [window_s] — 태그 = <창 첫 조각>-<품질>[-꼬리]
p7() { add "$1" "$2" "$3" "$4" "$5" "$6" "$(res_of "$6")-$5${7:+-$7}" "${8:-}" "${9:-home}" "${10:-}" "${11:-}" "${12:-}"; }
# 퍼즐 줄(① BENCH-01 · ④ BENCH-09 — D-134 Q-K-4)을 --p7-cards마다: open = 옛 종류 조각, closed = 끝에 _closed(같은 인수 — 종류만 다름)
p7pz() { local c0 k0; for c0 in $P7_CARDS; do k0="$2"; [ "$c0" = "closed" ] && k0="${2}_closed"; p7 "$1" "$k0" "${@:3}"; done; }
if [ "$MPLAN" = "smoke" ]; then
  W="$P7_WINDOW"; first_w="${P5_WORLDS%% *}"
  p7 BENCH-00 - 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-01 puzzleA_run 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-01 puzzleA_run_closed 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-02 "hub_$HUB_WORLD" 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-03 worldmap 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-04 menu 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-05 "transition_$first_w" 1 real_use low "$W" "" "" home "" 1 5
  p7 BENCH-08 boot_real 1 real_use low "$W" "" "" home "" 1 5
  WINDOWS="$W"; QUALITIES="low"; SWEEP_SCALES=""; REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "p7" ]; then
  W="$P7_WINDOW"
  r=1
  while [ $r -le 5 ]; do
    for bk in "BENCH-01 puzzleA_run" "BENCH-02 hub_$HUB_WORLD" "BENCH-03 worldmap" "BENCH-04 menu"; do
      bb="${bk%% *}"; kk="${bk#* }"
      if [ "$bb" = "BENCH-01" ]; then
        p7pz "$bb" "$kk" $r real_use low "$W"
        [ $r -le 3 ] && p7pz "$bb" "$kk" $r headroom low "$W"
      else
        p7 "$bb" "$kk" $r real_use low "$W"
        [ $r -le 3 ] && p7 "$bb" "$kk" $r headroom low "$W"
      fi
    done
    if [ $r -le 3 ]; then
      for sc in $P7_SWEEP; do
        p7 BENCH-01 puzzleA_run $r headroom low "$W" "s$sc" "$sc"
        p7 BENCH-02 "hub_$HUB_WORLD" $r headroom low "$W" "s$sc" "$sc"
      done
      p7 BENCH-01 puzzleA_run $r headroom medium "$W"
      p7 BENCH-02 "hub_$HUB_WORLD" $r headroom medium "$W"
    fi
    for q in low medium; do
      p7pz BENCH-09 puzzleA_run $r headroom "$q" "$W"
      p7pz BENCH-09 puzzleB_run $r headroom "$q" "$W"
    done
    for wid in $P5_WORLDS; do p7 BENCH-05 "transition_$wid" $r real_use low "$W"; done
    p7 BENCH-08 boot_real $r real_use low "$W" cold "" "home_cold_r$r"
    p7 BENCH-08 boot_real $r real_use low "$W" warm1 "" "home_cold_r$r"
    if [ $r -le 3 ]; then
      p7 BENCH-05 p6_ui $r real_use low "$P7_P6W"
      p7 BENCH-05 p6_status $r real_use low "$P7_P6W"
      p7 BENCH-01 puzzleA_run $r real_use low "$P7_SMALL"
      p7 BENCH-02 "hub_$HUB_WORLD" $r real_use low "$P7_SMALL"
    fi
    r=$((r + 1))
  done
  WINDOWS="$W $P7_SMALL $P7_P6W"; QUALITIES="low medium"; SWEEP_SCALES="$P7_SWEEP"; REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "soak" ]; then
  if [ "$SOAK_PASS" = "stages" ]; then
    [ "$TIMEOUT_SET" = "1" ] || TIMEOUT=4200                     # 스테이지 패스 상한 3600 s(+ 부팅 여유 — 장면 bench_ready_max_s) + 600
    p7 BENCH-06 soak_stages 1 real_use low "$P7_WINDOW"
  else
    [ "$TIMEOUT_SET" = "1" ] || TIMEOUT=$((SOAK_S + 600))
    p7 BENCH-06 soak 1 real_use low "$P7_WINDOW"
  fi
  WINDOWS="$P7_WINDOW"; QUALITIES="low"; SWEEP_SCALES=""; REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "compat" ]; then
  W="$P7_WINDOW"
  r=1
  while [ $r -le 3 ]; do
    for d in $DRIVERS; do
      p7 BENCH-01 puzzleA_run $r real_use low "$W" "$(drv_tag "$d")" "" home "$d"
      p7 BENCH-02 "hub_$HUB_WORLD" $r real_use low "$W" "$(drv_tag "$d")" "" home "$d"
    done
    r=$((r + 1))
  done
  for d in $DRIVERS; do p7 BENCH-08 boot_real 1 real_use low "$W" "$(drv_tag "$d")" "" home "$d" 1 5; done
  WINDOWS="$W"; QUALITIES="low"; SWEEP_SCALES=""; REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "p3" ]; then
  max_p=$REPS_AB; [ "$REPS_REAL" -gt "$max_p" ] && max_p=$REPS_REAL; [ "$REPS_HEAD" -gt "$max_p" ] && max_p=$REPS_HEAD
  r=1
  while [ $r -le "$max_p" ]; do
    for w in $WINDOWS; do
      for q in $QUALITIES; do
        [ $r -le "$REPS_REAL" ] && add BENCH-01 puzzleA_run $r real_use "$q" "$w" "$(res_of "$w")-$q" "" home
        [ $r -le "$REPS_HEAD" ] && add BENCH-01 puzzleA_run $r headroom "$q" "$w" "$(res_of "$w")-$q" "" home
        if [ $r -le "$REPS_AB" ]; then
          for pm in $AB_MODES; do
            for meas in $AB_MEAS; do
              add BENCH-09 "puzzleA_$pm" $r "$meas" "$q" "$w" "$(res_of "$w")-$q" "" home
              add BENCH-09 "puzzleB_$pm" $r "$meas" "$q" "$w" "$(res_of "$w")-$q" "" home
            done
          done
        fi
      done
    done
    r=$((r + 1))
  done
  REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "p4" ]; then
  r=1
  while [ $r -le "$REPS_REAL" ]; do
    add BENCH-05 transition $r real_use low "$first_window" "$(res_of "$first_window")-low" "" home
    r=$((r + 1))
  done
  REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "p5" ]; then
  [ "$QUALITIES_SET" = "1" ] || QUALITIES="low"
  q5="${QUALITIES%% *}"
  [ "$WINDOWS_SET" = "1" ] && P5_WINDOWS="$WINDOWS"
  WINDOWS="$P5_WINDOWS"
  p5_first="${P5_WINDOWS%% *}"
  r=1
  while [ $r -le "$REPS_REAL" ]; do
    for w in $P5_WINDOWS; do
      for wid in $P5_WORLDS $P5_REHEARSAL; do add BENCH-05 "transition_$wid" $r real_use "$q5" "$w" "$(res_of "$w")-$q5" "" home; done
    done
    add BENCH-08 boot_real $r real_use "$q5" "$p5_first" "$(res_of "$p5_first")-$q5" "" home
    add BENCH-08 boot_rehearsal $r real_use "$q5" "$p5_first" "$(res_of "$p5_first")-$q5" "" home
    if [ $r -le "$REPS_MAP" ]; then
      for w in $MAP_WINDOWS; do add BENCH-03 worldmap $r real_use "$q5" "$w" "$(res_of "$w")-$q5" "" home; done
    fi
    r=$((r + 1))
  done
  REPS_CW=0; REPS_REAL_P2=0
elif [ "$MPLAN" = "p6" ]; then
  [ "$QUALITIES_SET" = "1" ] || QUALITIES="low"
  q6="${QUALITIES%% *}"
  [ "$WINDOWS_SET" = "1" ] && P6_WINDOWS="$WINDOWS"
  WINDOWS="$P6_WINDOWS"
  p6_last="${P6_WINDOWS##* }"
  r=1
  while [ $r -le "$REPS_REAL" ]; do
    for w in $P6_WINDOWS; do add BENCH-05 p6_ui $r real_use "$q6" "$w" "$(res_of "$w")-$q6" "" home; done
    for w in $P6_WINDOWS; do add BENCH-05 p6_status $r real_use "$q6" "$w" "$(res_of "$w")-$q6" "" home; done
    add BENCH-05 p6_music $r real_use "$q6" "$p6_last" "$(res_of "$p6_last")-$q6" "" home
    r=$((r + 1))
  done
  REPS_CW=0; REPS_REAL_P2=0
else
  REPS_REAL_P2=$REPS_REAL
fi
r=1
while [ $r -le "$REPS_CW" ]; do
  add BENCH-02 hub $r real_use low "$first_window" "$(res_of "$first_window")-low-cold" "" "home_cold_r$r"
  add BENCH-02 hub $r real_use low "$first_window" "$(res_of "$first_window")-low-warm1" "" "home_cold_r$r"
  r=$((r + 1))
done
r=1
while [ $r -le "$REPS_REAL_P2" ]; do
  for w in $WINDOWS; do
    add BENCH-00 - $r real_use low "$w" "$(res_of "$w")-low" "" home
    for q in $QUALITIES; do
      add BENCH-02 hub $r real_use "$q" "$w" "$(res_of "$w")-$q" "" home
      add BENCH-01 - $r real_use "$q" "$w" "$(res_of "$w")-$q" "" home
      add BENCH-02 - $r real_use "$q" "$w" "$(res_of "$w")-$q" "" home
    done
  done
  r=$((r + 1))
done
max_h=$REPS_HEAD; [ "$REPS_SWEEP" -gt "$max_h" ] && max_h=$REPS_SWEEP
if [ "$MPLAN" = "p3" ] || [ "$MPLAN" = "p4" ] || [ "$MPLAN" = "p5" ] || [ "$MPLAN" = "p6" ] || [ "$IS_P7" = "1" ]; then max_h=0; fi
r=1
while [ $r -le "$max_h" ]; do
  if [ $r -le "$REPS_HEAD" ]; then
    for w in $WINDOWS; do
      for q in $QUALITIES; do add BENCH-02 hub $r headroom "$q" "$w" "$(res_of "$w")-$q" "1.0" home; done
      add BENCH-01 - $r headroom low "$w" "$(res_of "$w")-low" "" home
      add BENCH-02 - $r headroom low "$w" "$(res_of "$w")-low" "" home
    done
  fi
  if [ $r -le "$REPS_SWEEP" ]; then
    for s in $SWEEP_SCALES; do add BENCH-02 hub $r headroom low "$first_window" "$(res_of "$first_window")-low-s$s" "$s" home; done
  fi
  r=$((r + 1))
done
N=${#PLAN[@]}

json_list() { local out="" x; for x in $1; do out="$out${out:+, }\"$x\""; done; echo "[$out]"; }
# 계획 줄 → 실행 이름 꼬리 <bench><kind>-r<rep>-<meas>-<tag>(실행 폴더 이름의 <stamp>- 뒤 — done_already · RD_RESULT가 이것으로 찾는다)
row_tail() {
  local b k rp m q w t s h d wu ws
  IFS='|' read -r b k rp m q w t s h d wu ws <<EOF
$1
EOF
  [ "$REDRAW" = "1" ] && t="$t-redraw"
  echo "$b$([ "$k" != - ] && echo "$k")-r$rp-$m-$t"
}
# 결과 이름의 commit7(§7.3): --project 저장소 git → 실행 파일 옆 build_info.json git_commit → unknown
commit7() {
  local c=""
  if [ -n "$PROJECT" ] && git -C "$PROJECT" rev-parse --short=7 HEAD >/dev/null 2>&1; then c="$(git -C "$PROJECT" rev-parse --short=7 HEAD)"
  elif [ -n "$EXE" ] && [ -f "$(dirname "$EXE")/build_info.json" ]; then
    c="$(sed -n 's/.*"git_commit"[^"]*"\([0-9a-fA-F]\{7\}\)[^"]*".*/\1/p' "$(dirname "$EXE")/build_info.json" | head -n 1)"
  fi
  echo "${c:-unknown}"
}
plan_tails_json() { local out="" line; for line in "${PLAN[@]}"; do out="$out${out:+, }\"$(row_tail "$line")\""; done; echo "$out"; }
mc2_metric_name() {  # run_bench.sh와 같은 규칙(macOS = CPU 사용률, 그 밖 = load) — plan.json 기록용
  local m="$MC2_METRIC"
  if [ -z "$m" ]; then if [ "$(uname -s)" = "Darwin" ]; then m="cpu"; else m="load"; fi; fi
  if [ "$m" = "cpu" ]; then echo "cpu_pct_10s"; else echo "load_1m"; fi
}
plan_json() {
  printf '{\n "format": "boko.bench_plan",\n "schema_version": 1,\n "launcher": "tests/performance/launcher/run_matrix.sh",\n'
  printf ' "plan": "%s",\n' "$MPLAN"
  if [ "$MPLAN" = "p3" ]; then
    printf ' "reps": {"real_use": %s, "headroom": %s, "pt_ab": %s},\n' "$REPS_REAL" "$REPS_HEAD" "$REPS_AB"
    printf ' "ab_modes": %s,\n "ab_measurements": %s,\n' "$(json_list "$AB_MODES")" "$(json_list "$AB_MEAS")"
    printf ' "contract": {"real_use": 5, "headroom": 3, "pt_ab": 5},\n'
  elif [ "$MPLAN" = "p4" ]; then
    printf ' "reps": {"real_use": %s},\n "bench": "BENCH-05",\n' "$REPS_REAL"
    printf ' "contract": {"real_use": 5},\n'
  elif [ "$MPLAN" = "p5" ]; then
    printf ' "reps": {"real_use": %s, "map": %s},\n "benches": ["BENCH-05", "BENCH-08", "BENCH-03"],\n' "$REPS_REAL" "$REPS_MAP"
    printf ' "p5_worlds": %s,\n "p5_rehearsal": "%s",\n "p5_windows": %s,\n "map_windows": %s,\n' "$(json_list "$P5_WORLDS")" "$P5_REHEARSAL" \
      "$(json_list "$P5_WINDOWS")" "$(json_list "$MAP_WINDOWS")"
    printf ' "p5_warmup_window_s": {"BENCH-05": [%s, %s], "BENCH-08": [%s, %s], "BENCH-03": [%s, %s]},\n' "${WARMUP_S:-3}" "${WINDOW_S:-10}" \
      "${WARMUP_S:-1}" "${WINDOW_S:-5}" "${WARMUP_S:-3}" "${WINDOW_S:-30}"
    printf ' "timeouts_s": {"BENCH-05": %s, "BENCH-08": %s, "BENCH-03": %s},\n' "$([ "$TIMEOUT_SET" = "1" ] && echo "$TIMEOUT" || echo 600)" "$TIMEOUT" "$TIMEOUT"
    printf ' "contract": {"real_use": 5, "map": 3},\n'
  elif [ "$IS_P7" = "1" ]; then
    printf ' "result_name": "%s",\n "hub_world": "%s",\n "p7_window": "%s",\n' "$RESULT_NAME" "$HUB_WORLD" "$P7_WINDOW"
    case "$MPLAN" in
      smoke) printf ' "reps": {"each": 1},\n "contract": {"each": 1, "note": "smoke is not for judgement"},\n "puzzle_cards": ["open", "closed"],\n' ;;
      p7) printf ' "reps": {"real_use": 5, "headroom": 3, "sweep": 3, "medium_headroom": 3, "pt_ab": 5, "worlds": 5, "cold": 5, "warm1": 5, "p6": 3, "small_window": 3},\n'
          printf ' "contract": {"real_use": 5, "headroom": 3, "sweep": 3, "cold": 5, "warm1": 5, "pt_ab": 5},\n'
          printf ' "sweep_note": "render scale %s = this sweep, 0.75 = step 1 headroom (low default)",\n "p7_small_window": "%s",\n "p7_p6_window": "%s",\n' \
            "$P7_SWEEP" "$P7_SMALL" "$P7_P6W"
          printf ' "puzzle_cards": %s,\n "card_note": "BENCH-01 real_use/headroom and BENCH-09 rows run once per card state (sweep, medium and small window rows: open only); closed = new block card closed with its OK button before measuring",\n' \
            "$(json_list "$P7_CARDS")" ;;
      soak) printf ' "reps": {"soak": 1},\n "soak_s": %s,\n "soak_laps": %s,\n "soak_pass": "%s",\n "contract": {"soak": 1, "min_laps": 20},\n' \
              "$SOAK_S" "${SOAK_LAPS:-null}" "$SOAK_PASS" ;;
      compat) printf ' "reps": {"real_use": 3, "boot_warm": 1},\n "drivers": %s,\n "contract": {"real_use": 3},\n' "$(json_list "$DRIVERS")" ;;
    esac
    printf ' "redraw_counters": %s,\n "screenshots": %s,\n' "$([ "$REDRAW" = "1" ] && echo true || echo false)" "$([ "$SHOTS" = "1" ] && echo true || echo false)"
    printf ' "runs": [%s],\n' "$(plan_tails_json)"
  elif [ "$MPLAN" = "p6" ]; then
    printf ' "reps": {"real_use": %s},\n "bench": "BENCH-05",\n "p6_parts": ["ui", "status", "music"],\n "p6_windows": %s,\n' "$REPS_REAL" \
      "$(json_list "$P6_WINDOWS")"
    printf ' "p6_warmup_window_s": [%s, %s],\n "timeouts_s": {"BENCH-05": %s},\n' "${WARMUP_S:-1}" "${WINDOW_S:-5}" \
      "$([ "$TIMEOUT_SET" = "1" ] && echo "$TIMEOUT" || echo 600)"
    printf ' "contract": {"real_use": 5},\n'
  else
    printf ' "reps": {"real_use": %s, "headroom": %s, "sweep": %s, "cold": %s, "warm1": %s},\n' "$REPS_REAL" "$REPS_HEAD" "$REPS_SWEEP" "$REPS_CW" "$REPS_CW"
    printf ' "contract": {"real_use": 5, "headroom": 3, "sweep": 3, "cold": 5, "warm1": 5},\n'
  fi
  printf ' "windows": %s,\n "qualities": %s,\n "sweep_scales": %s,\n "runs_planned": %s,\n' "$(json_list "$WINDOWS")" "$(json_list "$QUALITIES")" \
    "$(json_list "$SWEEP_SCALES")" "$N"
  printf ' "mc": {"wait_s": %s, "poll_s": %s, "mc2_metric": "%s", "cpu_max_pct": %s, "cpu_sample_s": %s, "load_max": %s},\n' "$MC_WAIT" "$MC_POLL" \
    "$(mc2_metric_name)" "$CPU_MAX_PCT" "$CPU_SAMPLE_S" "$LOAD_MAX"
  printf ' "pause_s": %s,\n "timeout_s": %s,\n' "$PAUSE_S" "$TIMEOUT"
  printf ' "exe_name": "%s",\n "device_id": "%s",\n "device_class": "%s",\n "started_at_utc": "%s"\n}\n' "$(basename "${EXE:-none}")" "$DEVICE_ID" \
    "$DEVICE_CLASS" "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}

if [ "$DRY" = "1" ]; then
  i=0
  for line in "${PLAN[@]}"; do
    i=$((i + 1))
    IFS='|' read -r b k rp m q w t s h d wu ws <<EOF
$line
EOF
    echo "$i	$b$([ "$k" != - ] && echo "$k")	r$rp	$m	$q	$w	$t	scale=${s:-quality}	home=$h${d:+	driver=$d}"
  done
  plan_json
  exit 0
fi

[ -n "$EXE" ] && [ -x "$EXE" ] || { echo "[run_matrix] --exe is required (executable)" >&2; exit 2; }
if [ -n "$RESUME" ]; then
  [ -d "$RESUME" ] || { echo "[run_matrix] --resume folder does not exist: $RESUME" >&2; exit 2; }
  SESSION="$(cd "$RESUME" && pwd)"
else
  if [ "$IS_P7" = "1" ] && [ -z "$OUT" ]; then
    base_name="$(date +%Y-%m-%d)_${DEVICE_ID}_P7_${MPLAN}_$(commit7)"
    RESULT_NAME="$base_name"; n=2
    while [ -e "$PWD/build/perf/$RESULT_NAME" ]; do RESULT_NAME="$base_name-$n"; n=$((n + 1)); done
    SESSION="$PWD/build/perf/$RESULT_NAME"
  else
    SESSION="${OUT:-$PWD/build/perf/$(date -u +%Y%m%dT%H%M%SZ)_$DEVICE_ID}"
  fi
  mkdir -p "$SESSION" || { echo "[run_matrix] cannot create --out folder: $SESSION" >&2; exit 2; }
  SESSION="$(cd "$SESSION" && pwd)"
fi
RESULT_NAME="$(basename "$SESSION")"
mkdir -p "$SESSION/runs"
[ -f "$SESSION/plan.json" ] || plan_json > "$SESSION/plan.json"
pass_test=()
[ -n "$PS_LIST_FILE" ] && pass_test+=(--process-list-file "$PS_LIST_FILE")
[ -n "$LOAD_OVERRIDE" ] && pass_test+=(--load-override "$LOAD_OVERRIDE")
[ -n "$CPU_OVERRIDE" ] && pass_test+=(--cpu-override "$CPU_OVERRIDE")
[ -n "$MC2_METRIC" ] && pass_test+=(--mc2-metric "$MC2_METRIC")
mc2_args=(--load-max "$LOAD_MAX" --cpu-max-pct "$CPU_MAX_PCT" --cpu-sample-s "$CPU_SAMPLE_S")
session_conditions() {  # $1 = 표제 — 공개 저장소: 프로세스 이름은 적지 않는다(부하·Godot 수만). macOS는 CPU 표본 시간만큼 걸린다
  local c
  c="$("$RUN_BENCH" --check-conditions "${mc2_args[@]}" ${pass_test[@]+"${pass_test[@]}"})"
  {
    echo "== $(date -u +%Y-%m-%dT%H:%M:%SZ) $1"
    echo "load_metric=$(printf '%s\n' "$c" | sed -n 's/.*"mc2_metric": "\([^"]*\)".*/\1/p')"
    printf '%s\n' "$c" | sed -n 's/.*"cpu_load_pct_10s_before": \([^,]*\),.*/load_cpu_pct_10s=\1/p'
    printf '%s\n' "$c" | sed -n 's/.*"load_avg_1m_before": \([^,]*\),.*/load_avg_1m=\1/p'
    printf '%s\n' "$c" | sed -n 's/.*"load_avg_1m_record": \([^,]*\),.*/load_avg_1m_record=\1/p'
    echo "godot_processes=$(printf '%s\n' "$c" | sed -n 's/.*"other_godot_processes": \([^,]*\),.*/\1/p')"
  } >> "$SESSION/conditions_session.txt"
}
session_conditions "$([ -n "$RESUME" ] && echo resumed || echo start)"

done_already() {  # $1 = run_id 꼬리(<bench><kind>-r<rep>-<meas>-<tag>) — 결과 파일이 있는 실행(SKIPPED·TIMEOUT은 다시 돈다)
  local d
  for d in "$SESSION"/runs/*/*Z-"$1"; do
    [ -d "$d" ] || continue
    [ -f "$d/$(basename "$d").json" ] && return 0
  done
  return 1
}

# 끝 요약 줄 RD_RESULT(P7 — 머리 주석). 계획 줄마다 가장 새 실행 폴더 하나를 본다(--resume으로 다시 돈 것 포함). 결과 JSON을 풀지 않고
# 실행기 끝 줄(BOKO_BENCH RESULT … gpu_timer= drawn= driver= userdir= [card=]) · 런처 파일(skipped.json · timeout.json · rss.csv · conditions.json · run_env.json)만 읽는다
rd_result() {
  local line tail d last c=0 f=0 sk=0 to=0 mi=0 lf=0 rss_empty=0 fp_empty=0 short=0 errs=0 gt_yes=0 gt_no=0 iso=0 shared=0 drivers="" res st fr dr drv e
  local udirs="" ud cs card_n=0 card_bad=0
  for line in "${PLAN[@]}"; do
    tail="$(row_tail "$line")"; last=""
    for d in "$SESSION"/runs/*/*Z-"$tail"; do [ -d "$d" ] && last="$d"; done
    if [ -z "$last" ]; then mi=$((mi + 1)); continue; fi
    if [ -f "$last/skipped.json" ]; then sk=$((sk + 1)); continue; fi
    res="$(grep '^BOKO_BENCH RESULT:' "$last/stdout.log" 2>/dev/null | tail -n 1)"
    st="$(printf '%s' "$res" | sed -n 's/^BOKO_BENCH RESULT: \([A-Z_]*\).*/\1/p')"
    if [ -f "$last/timeout.json" ]; then to=$((to + 1)); f=$((f + 1))
    elif [ "$st" = "COMPLETED" ]; then c=$((c + 1))
    else f=$((f + 1)); fi
    e="$(grep -c -E '^(ERROR|SCRIPT ERROR)' "$last/stdout.log" 2>/dev/null)"; errs=$((errs + ${e:-0}))
    [ "$(awk -F, 'NR > 1 && $2 != "" { n++ } END { print n + 0 }' "$last/rss.csv" 2>/dev/null)" -gt 0 ] || rss_empty=$((rss_empty + 1))
    [ "$(awk -F, 'NR > 1 && $3 != "" { n++ } END { print n + 0 }' "$last/rss.csv" 2>/dev/null)" -gt 0 ] || fp_empty=$((fp_empty + 1))
    if grep -q '"home_isolated": true' "$last/run_env.json" 2>/dev/null; then iso=$((iso + 1)); else shared=$((shared + 1)); fi
    [ "$st" = "COMPLETED" ] || continue
    grep -q '"load_control_failed": true' "$last/conditions.json" 2>/dev/null && lf=$((lf + 1))
    case "$res" in *gpu_timer=supported*) gt_yes=$((gt_yes + 1)) ;; *) gt_no=$((gt_no + 1)) ;; esac
    fr="$(printf '%s' "$res" | sed -n 's/.* frames=\([0-9]*\).*/\1/p')"; dr="$(printf '%s' "$res" | sed -n 's/.* drawn=\([0-9]*\).*/\1/p')"
    [ -n "$fr" ] && [ -n "$dr" ] && [ $((dr * 10)) -lt $((fr * 9)) ] && short=$((short + 1))
    drv="$(printf '%s' "$res" | sed -n 's/.* driver=\([A-Za-z0-9_]*\).*/\1/p')"
    case ",$drivers," in *",${drv:-unknown},"*) ;; *) drivers="${drivers:+$drivers,}${drv:-unknown}" ;; esac
    # 게임 사용자 폴더 이름(D-134 Q-K-1 — 벤치 빌드 override.cfg = BoKo_bench) · 퍼즐 카드(끝 줄 card=<요청>:<측정 직전 open|shut>)
    ud="$(printf '%s' "$res" | sed -n 's/.* userdir=\([^ ]*\).*/\1/p')"
    case ",$udirs," in *",${ud:-unknown},"*) ;; *) udirs="${udirs:+$udirs,}${ud:-unknown}" ;; esac
    cs="$(printf '%s' "$res" | sed -n 's/.* card=\([a-z]*:[a-z]*\).*/\1/p')"
    if [ -n "$cs" ]; then
      card_n=$((card_n + 1))
      case "$cs" in open:open|closed:shut) ;; *) card_bad=$((card_bad + 1)) ;; esac
    fi
  done
  local gt="none" home="none" rss="ok" fpst="ok" drawn="ok" check="" card="none"
  [ $card_n -gt 0 ] && card="ok"
  [ $card_bad -gt 0 ] && card="wrong:$card_bad"
  [ $gt_yes -gt 0 ] && [ $gt_no -eq 0 ] && gt="yes"
  [ $gt_no -gt 0 ] && [ $gt_yes -eq 0 ] && gt="no"
  [ $gt_yes -gt 0 ] && [ $gt_no -gt 0 ] && gt="mixed"
  [ $iso -gt 0 ] && home="isolated"
  [ $shared -gt 0 ] && home="shared"
  [ $iso -gt 0 ] && [ $shared -gt 0 ] && home="mixed"
  [ $rss_empty -gt 0 ] && rss="empty:$rss_empty"
  [ $fp_empty -gt 0 ] && fpst="empty:$fp_empty"
  [ $short -gt 0 ] && drawn="short:$short"
  [ $f -gt 0 ] && check="failed"
  [ $sk -gt 0 ] && check="${check:+$check,}skipped"
  [ $mi -gt 0 ] && check="${check:+$check,}missing"
  [ "$MPLAN" != "compat" ] && [ -n "$drivers" ] && [ "$drivers" != "opengl3" ] && check="${check:+$check,}driver"
  [ $rss_empty -gt 0 ] && check="${check:+$check,}rss"
  [ $fp_empty -gt 0 ] && check="${check:+$check,}footprint"
  [ $short -gt 0 ] && check="${check:+$check,}drawn"
  { [ "$home" = "shared" ] || [ "$home" = "mixed" ]; } && check="${check:+$check,}home"
  [ -n "$udirs" ] && [ "$udirs" != "BoKo_bench" ] && check="${check:+$check,}userdir"
  [ $card_bad -gt 0 ] && check="${check:+$check,}card"
  echo "RD_RESULT: plan=$MPLAN name=$RESULT_NAME runs=$N completed=$c failed=$f skipped=$sk timeout=$to missing=$mi load_failed=$lf driver=${drivers:-none} gpu_timer=$gt rss=$rss footprint=$fpst drawn=$drawn errors=$errs home=$home userdir=${udirs:-none} card=$card zip=- check=${check:-ok}"
}

i=0; ran=0; skipped_done=0
for line in "${PLAN[@]}"; do
  i=$((i + 1))
  IFS='|' read -r b k rp m q w t s h d wu ws <<EOF
$line
EOF
  kind=""; scene="-"; layout=""; pmode=""; world=""; modules=""; p6part=""; warm="$WARMUP_S"; win="$WINDOW_S"; tmo="$TIMEOUT"; bargs=""
  [ "$k" = hub ] && kind="hub" && scene="$HUB_SCENE"
  [ "$k" = transition ] && kind="transition"
  card=""
  case "$k" in puzzle*) kind="$k"; scene="$PUZZLE_SCENE"; layout="${k:6:1}"; pmode="${k#*_}"; pmode="${pmode%%_*}"
                        case "$k" in *_closed) card="closed" ;; esac ;; esac
  case "$k" in
    transition_*) kind="$k"; world="${k#transition_}"; modules="real"; [ "$world" = "$P5_REHEARSAL" ] && modules="rehearsal"
                  warm="${WARMUP_S:-3}"; win="${WINDOW_S:-10}"; [ "$TIMEOUT_SET" = "0" ] && tmo=600 ;;
    boot_*) kind="$k"; modules="${k#boot_}"; warm="${WARMUP_S:-1}"; win="${WINDOW_S:-5}" ;;
    worldmap) kind="$k"; modules="map" ;;
    p6_*) kind="$k"; p6part="${k#p6_}"; warm="${WARMUP_S:-1}"; win="${WINDOW_S:-5}"; [ "$TIMEOUT_SET" = "0" ] && tmo=600 ;;
    hub_*) kind="$k"; world="${k#hub_}" ;;
    menu) kind="$k" ;;
    soak) kind="$k"; bargs="--soak-s=$SOAK_S${SOAK_LAPS:+ --soak-laps=$SOAK_LAPS}" ;;     # PHASE7_NOTES_L 0절 — 장면이 사용자 인수를 읽는다
    soak_stages) kind="$k"; bargs="--soak-pass=stages" ;;                                 # PT-02 44스테이지 메모리 패스(N-L07)
  esac
  [ -n "$wu" ] && warm="$wu"
  [ -n "$ws" ] && win="$ws"
  wargs="--windowed --resolution $w"
  [ "$w" = "headless" ] && wargs="--headless"
  [ "$w" = "fs" ] && wargs="--fullscreen"
  if done_already "$(row_tail "$line")"; then skipped_done=$((skipped_done + 1)); continue; fi
  [ $ran -gt 0 ] && [ "$PAUSE_S" != "0" ] && sleep "$PAUSE_S"
  echo "[run_matrix] $i/$N $b$kind r$rp $m $t scale=${s:-quality}"
  args=(--exe "$EXE" --bench "$b" --rep "$rp" --measurement "$m" --quality "$q" --window-args "$wargs"
        --out "$SESSION/runs" --home "$SESSION/$h" --device-id "$DEVICE_ID" --device-class "$DEVICE_CLASS" --tag "$t"
        --mc-wait "$MC_WAIT" --mc-poll "$MC_POLL" "${mc2_args[@]}" --timeout "$tmo")
  [ -n "$PROJECT" ] && args+=(--project "$PROJECT")
  [ "$scene" != "-" ] && args+=(--scene "$scene")
  [ -n "$s" ] && args+=(--render-scale "$s")
  [ -n "$layout" ] && args+=(--layout "$layout" --puzzle-mode "$pmode")
  [ -n "$card" ] && args+=(--card "$card")
  [ -n "$world" ] && args+=(--world "$world")
  [ -n "$modules" ] && args+=(--modules "$modules")
  [ -n "$p6part" ] && args+=(--p6 "$p6part")
  [ -n "$warm" ] && args+=(--warmup-s "$warm")
  [ -n "$win" ] && args+=(--window-s "$win")
  [ -n "$d" ] && args+=(--rendering-driver "$d")
  [ -n "$bargs" ] && args+=(--bench-args "$bargs")
  [ "$REDRAW" = "1" ] && args+=(--redraw-counters)
  [ "$SHOTS" = "1" ] && args+=(--screenshot)
  "$RUN_BENCH" "${args[@]}" ${pass_test[@]+"${pass_test[@]}"} | grep -v '^\[run_bench\] session' | tee -a "$SESSION/matrix.log"
  ran=$((ran + 1))
done
session_conditions "end"
if [ "$IS_P7" = "1" ]; then
  cat "$SESSION"/runs/*/summary.txt > "$SESSION/summary.txt" 2>/dev/null
  rd_result | tee "$SESSION/rd_result.txt"
fi
echo "[run_matrix] planned $N · ran $ran · already done $skipped_done"
echo "[run_matrix] session = $SESSION"
echo "[run_matrix] summarize: python3 -I tools/development/summarize_bench.py \"$SESSION\" <output folder>"
