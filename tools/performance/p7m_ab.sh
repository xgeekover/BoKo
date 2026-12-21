#!/bin/bash
# BoKo P7-M 같은 시각 전후 A/B — 두 벤치 빌드(전 = 기준선 · 후 = 지금)의 run_bench.sh를 한 묶음 안에서 번갈아 부른다
# (PERFORMANCE_PLAN §3.2 "회귀 비교는 같은 시각 A/B로" · §3.1 MC-4 설정 번갈아 · PHASE7_PLAN 단계 2 P7-M 할 일 1).
# run_matrix.sh 계획에는 "빌드 둘을 번갈아"가 없어 이 작은 스크립트를 둔다 — 실행 한 번은 각 빌드 폴더의 run_bench.sh 그대로
# (MC-1 · MC-2 기다림 · conditions.json · rss.csv(footprint_kib) · 결과 JSON은 run_bench.sh가 쓴다).
#
# 순서(반복 r마다 설정마다 전 → 후, 짝수 반복은 후 → 전 — 시간 흐름 · 열이 한쪽에만 쌓이지 않게):
#   ① 여유 측정(vsync 끔 — --measurement headroom) · 전체 화면 · low · 품질 기본 배율 × --reps-headroom(기본 5):
#      BENCH-01 퍼즐 A 실행 중 카드 열림(puzzleA_run) · 카드 닫힘(puzzleA_run_closed — BUG-0090 · P7-O1) ·
#      BENCH-02 실제 월드 허브 robo_factory(hub_robo_factory — 바람방울 반짝 · P7-O3) · BENCH-04 메뉴(menu)
#   ② BENCH-05 P6 부분 ui · status(실사용 · 창 --p6-window 기본 1280x720 · 워밍업 1 s + 창 5 s — BUG-0089 모달 열기 · P7-O2) × --reps-p6(기본 3)
#   ③ BENCH-08 냉(새 사용자 폴더 home_cold_r<r>) → 온(같은 폴더 바로 다음) · 전체 화면 · 워밍업 1 s + 창 5 s × --reps-boot(기본 5)
#      — 냉 · 온 짝은 같은 빌드끼리 붙여 돈다(온 = 바로 앞 냉의 셰이더 캐시를 쓰는 다음 실행 — §1.2)
#   ④ (P7-M 2차 — 고르면만: --only에 transition · 계획 순서는 ① 다음 ② 앞 — ②가 1차처럼 데워진 사용자 폴더에서 돌게) BENCH-05 네 월드 전환 한 바퀴(transition_<world> — run_matrix.sh --plan p7 ⑤와 같은 인수:
#      실사용 · 전체 화면 · low · --modules real · 워밍업 3 s + 창 10 s · 외부 시간 제한 600 s) × --reps-transition(기본 5). 태그는 `fs`(짧게 —
#      보관본 경로가 저장소 최장 255자를 넘지 않게, D-145 · D-147). 기본 묶음(--only 없음)은 ①②③ 그대로(1차 72번과 같은 계획).
#   실행 사이 --pause-s(기본 10 s) 쉼(MC-4). 결과 폴더 = <out>/before_<commit7>/runs/… · <out>/after_<commit7>/runs/…(빌드마다 따로 — 요약 도구가
#   빌드를 섞지 않게, MC-6). 사용자 폴더 = <out>/<쪽>/home · home_cold_r<r>(MC-7 — 빌드끼리 공유하지 않음).
#
# 사용: tools/performance/p7m_ab.sh --before <벤치 빌드 폴더> --after <벤치 빌드 폴더> --out <결과 폴더>
#         [--device-id M4-DEV] [--device-class ref_dev] [--reps-headroom 5] [--reps-p6 3] [--reps-boot 5] [--p6-window 1280x720]
#         [--reps-transition 5] [--pause-s 10] [--mc-wait 300] [--only headroom|p6|boot|transition[,…]](그 묶음만 — 쉼표로 여럿) [--dry-run](실행 목록만)
#   · 빌드 폴더 = BoKo_bench · BoKo_bench.pck · override.cfg · build_info.json · run_bench.sh가 든 폴더(build_windows_bench.sh --step macos-local).
#   · 이어 돌리기: 같은 --out으로 다시 부르면 결과 JSON이 이미 있는 실행(run_id 꼬리)을 건너뛴다(SKIPPED · TIMEOUT은 다시 돈다).
# 요약: python3 -I tools/performance/p7m_ab_table.py <결과 폴더> --out <폴더>
# 절대 경로 · 사용자 이름은 표준 출력에 내지 않는다(빌드 폴더는 이름 마지막 조각만). bash 3.2(macOS 기본)에서 돈다.
set -u
BEFORE=""; AFTER=""; OUT=""; DEVICE_ID="M4-DEV"; DEVICE_CLASS="ref_dev"; REPS_H=5; REPS_P6=3; REPS_BOOT=5; P6_WINDOW="1280x720"
PAUSE_S=10; MC_WAIT=300; ONLY=""; DRY=0; REPS_T=5
PUZZLE_SCENE="res://tests/performance/bench/bench_puzzle.tscn"
while [ $# -gt 0 ]; do
  case "$1" in
    --before) BEFORE="$2"; shift 2 ;;
    --after) AFTER="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --device-id) DEVICE_ID="$2"; shift 2 ;;
    --device-class) DEVICE_CLASS="$2"; shift 2 ;;
    --reps-headroom) REPS_H="$2"; shift 2 ;;
    --reps-p6) REPS_P6="$2"; shift 2 ;;
    --reps-boot) REPS_BOOT="$2"; shift 2 ;;
    --reps-transition) REPS_T="$2"; shift 2 ;;
    --p6-window) P6_WINDOW="$2"; shift 2 ;;
    --pause-s) PAUSE_S="$2"; shift 2 ;;
    --mc-wait) MC_WAIT="$2"; shift 2 ;;
    --only) ONLY="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    *) echo "usage: p7m_ab.sh --before DIR --after DIR --out DIR [--reps-headroom 5] [--reps-p6 3] [--reps-boot 5] [--reps-transition 5] [--only headroom|p6|boot|transition[,...]] [--dry-run]" >&2; exit 2 ;;
  esac
done
for d in "$BEFORE" "$AFTER"; do
  [ -n "$d" ] && [ -x "$d/BoKo_bench" ] && [ -x "$d/run_bench.sh" ] && [ -f "$d/build_info.json" ] || { echo "[p7m_ab] --before/--after must be bench build folders" >&2; exit 2; }
done
[ -n "$OUT" ] || { echo "[p7m_ab] --out is required" >&2; exit 2; }
for g0 in $(echo "$ONLY" | tr ',' ' '); do
  case "$g0" in headroom|p6|boot|transition) ;; *) echo "[p7m_ab] --only must list headroom, p6, boot or transition (comma separated)" >&2; exit 2 ;; esac
done
# 묶음을 도나: --only가 없으면 headroom · p6 · boot(1차와 같은 72번 — transition은 고를 때만), 있으면 그 목록
want() { if [ -z "$ONLY" ]; then [ "$1" != transition ]; else case ",$ONLY," in *",$1,"*) return 0 ;; *) return 1 ;; esac; fi; }
WORLDS_T="adventure_island robo_factory mystery_forest space_adventure"
commit7() { sed -n 's/.*"git_commit": *"\([0-9a-f]\{7\}\)[0-9a-f]*".*/\1/p' "$1/build_info.json" | head -n 1; }
C_BEFORE="$(commit7 "$BEFORE")"; C_AFTER="$(commit7 "$AFTER")"
[ -n "$C_BEFORE" ] && [ -n "$C_AFTER" ] || { echo "[p7m_ab] build_info.json has no git_commit" >&2; exit 2; }
mkdir -p "$OUT" && OUT="$(cd "$OUT" && pwd)"
S_BEFORE="$OUT/before_$C_BEFORE"; S_AFTER="$OUT/after_$C_AFTER"
mkdir -p "$S_BEFORE/runs" "$S_AFTER/runs"

# 계획 줄: 묶음|쪽(before|after)|bench|kind|rep|measurement|window|tag|home|warmup|window_s
PLAN=()
side_order() { if [ $(( $1 % 2 )) -eq 1 ]; then echo "before after"; else echo "after before"; fi; }
if want headroom; then
  r=1
  while [ $r -le "$REPS_H" ]; do
    for cfg in "BENCH-01|puzzleA_run" "BENCH-01|puzzleA_run_closed" "BENCH-02|hub_robo_factory" "BENCH-04|menu"; do
      for sd in $(side_order $r); do PLAN+=("headroom|$sd|$cfg|$r|headroom|fs|fs-low|home||"); done
    done
    r=$((r + 1))
  done
fi
if want transition; then
  r=1
  while [ $r -le "$REPS_T" ]; do
    for wid in $WORLDS_T; do
      for sd in $(side_order $r); do PLAN+=("transition|$sd|BENCH-05|transition_$wid|$r|real_use|fs|fs|home|3|10"); done
    done
    r=$((r + 1))
  done
fi
if want p6; then
  r=1; wtag="${P6_WINDOW%%x*}-low"
  while [ $r -le "$REPS_P6" ]; do
    for part in ui status; do
      for sd in $(side_order $r); do PLAN+=("p6|$sd|BENCH-05|p6_$part|$r|real_use|$P6_WINDOW|$wtag|home|1|5"); done
    done
    r=$((r + 1))
  done
fi
if want boot; then
  r=1
  while [ $r -le "$REPS_BOOT" ]; do
    for sd in $(side_order $r); do
      PLAN+=("boot|$sd|BENCH-08|boot_real|$r|real_use|fs|fs-low-cold|home_cold_r$r|1|5")
      PLAN+=("boot|$sd|BENCH-08|boot_real|$r|real_use|fs|fs-low-warm1|home_cold_r$r|1|5")
    done
    r=$((r + 1))
  done
fi
N=${#PLAN[@]}

row_tail() { local g s b k rp m w t h wu ws; IFS='|' read -r g s b k rp m w t h wu ws <<EOF
$1
EOF
  echo "$b$k-r$rp-$m-$t"; }
done_already() {  # $1 = 세션 · $2 = run_id 꼬리
  local d
  for d in "$1"/runs/*/*Z-"$2"; do
    [ -d "$d" ] || continue
    [ -f "$d/$(basename "$d").json" ] && return 0
  done
  return 1
}

{
  printf '{\n "format": "boko.p7m_ab_plan",\n "schema_version": 1,\n "script": "tools/performance/p7m_ab.sh",\n'
  printf ' "before": {"build": "%s", "commit7": "%s", "session": "before_%s"},\n' "$(basename "$BEFORE")" "$C_BEFORE" "$C_BEFORE"
  printf ' "after": {"build": "%s", "commit7": "%s", "session": "after_%s"},\n' "$(basename "$AFTER")" "$C_AFTER" "$C_AFTER"
  printf ' "device_id": "%s",\n "device_class": "%s",\n "reps": {"headroom": %s, "p6": %s, "boot": %s, "transition": %s},\n "groups": "%s",\n "p6_window": "%s",\n "pause_s": %s,\n' \
    "$DEVICE_ID" "$DEVICE_CLASS" "$REPS_H" "$REPS_P6" "$REPS_BOOT" "$REPS_T" "${ONLY:-headroom,p6,boot}" "$P6_WINDOW" "$PAUSE_S"
  printf ' "order": "per rep r, per config: before then after on odd r, after then before on even r; boot cold+warm pairs per build",\n "runs": ['
  i=0
  for line in "${PLAN[@]}"; do
    IFS='|' read -r g s b k rp m w t h wu ws <<EOF
$line
EOF
    [ $i -gt 0 ] && printf ', '
    printf '"%s/%s"' "$s" "$(row_tail "$line")"
    i=$((i + 1))
  done
  printf ']\n}\n'
} > "$OUT/ab_plan.json"

if [ "$DRY" = "1" ]; then
  i=0
  for line in "${PLAN[@]}"; do
    i=$((i + 1)); IFS='|' read -r g s b k rp m w t h wu ws <<EOF
$line
EOF
    printf '%s\t%s\t%s\t%s\thome=%s\n' "$i" "$g" "$s" "$(row_tail "$line")" "$h"
  done
  echo "[p7m_ab] planned $N (dry run) · before=$C_BEFORE after=$C_AFTER"
  exit 0
fi

echo "[p7m_ab] start $(date -u +%Y-%m-%dT%H:%M:%SZ) planned $N · before=$C_BEFORE after=$C_AFTER" | tee -a "$OUT/ab.log"
i=0; ran=0; skipped_done=0
for line in "${PLAN[@]}"; do
  i=$((i + 1))
  IFS='|' read -r g s b k rp m w t h wu ws <<EOF
$line
EOF
  if [ "$s" = before ]; then BUILD="$BEFORE"; SESS="$S_BEFORE"; else BUILD="$AFTER"; SESS="$S_AFTER"; fi
  tail="$(row_tail "$line")"
  if done_already "$SESS" "$tail"; then skipped_done=$((skipped_done + 1)); continue; fi
  [ $ran -gt 0 ] && [ "$PAUSE_S" != "0" ] && sleep "$PAUSE_S"
  wargs="--windowed --resolution $w"; [ "$w" = fs ] && wargs="--fullscreen"
  args=(--exe "$BUILD/BoKo_bench" --bench "$b" --rep "$rp" --measurement "$m" --quality low --window-args "$wargs"
        --out "$SESS/runs" --home "$SESS/$h" --device-id "$DEVICE_ID" --device-class "$DEVICE_CLASS" --tag "$t" --mc-wait "$MC_WAIT")
  case "$k" in
    puzzleA_run) args+=(--scene "$PUZZLE_SCENE" --layout A --puzzle-mode run) ;;
    puzzleA_run_closed) args+=(--scene "$PUZZLE_SCENE" --layout A --puzzle-mode run --card closed) ;;
    hub_*) args+=(--world "${k#hub_}") ;;
    p6_*) args+=(--p6 "${k#p6_}" --timeout 600) ;;
    transition_*) args+=(--world "${k#transition_}" --modules real --timeout 600) ;;
    boot_real) args+=(--modules real) ;;
  esac
  [ -n "$wu" ] && args+=(--warmup-s "$wu")
  [ -n "$ws" ] && args+=(--window-s "$ws")
  echo "[p7m_ab] $i/$N $g $s $tail $(date -u +%H:%M:%SZ)" | tee -a "$OUT/ab.log"
  "$BUILD/run_bench.sh" "${args[@]}" 2>&1 | grep -v '^\[run_bench\] session' | sed "s#$OUT#<out>#g" | tee -a "$OUT/ab.log"
  ran=$((ran + 1))
done
for sd in "$S_BEFORE" "$S_AFTER"; do cat "$sd"/runs/*/summary.txt > "$sd/summary.txt" 2>/dev/null; done
echo "[p7m_ab] end $(date -u +%Y-%m-%dT%H:%M:%SZ) planned $N · ran $ran · already done $skipped_done" | tee -a "$OUT/ab.log"
