#!/bin/bash
# 스튜디오 걷기(STUDIO.md 완료 기준 S-1 · S-3 · S-5): 진짜 게임을 같은 저장 폴더로 두 번 켠다 — st_make(만들고 · 풀고 · 이름 짓고 · 잘못 눌렀다 되돌림) → 창 닫기 →
# st_again(그대로 있는가 · 다시 풀기 · 복사 · 지우고 되돌리기 · 섬 진행이 같은가 · 「이어하기」).
# 사용: tools/development/auto_playcheck/run_studio_walk.sh [--headless] [--size 1280x720] [--out <폴더>]
# 끝줄: `STUDIO_WALK RESULT: PASS|FAIL make=<코드> again=<코드> files=<스튜디오 파일 수> out=<폴더>`. 종료 코드 0 = 둘 다 통과. 창 실행은 화면 잠금이 풀려 있어야 한다.
# 저장 폴더(<out>/home)는 증거로 남긴다(지우지 않는다 — build/는 git 무시).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
OUT=""; PASS_ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --headless) PASS_ARGS+=(--headless); shift ;;
    --size) PASS_ARGS+=(--size "$2"); shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    *) echo "usage: run_studio_walk.sh [--headless] [--size WxH] [--out DIR]" >&2; exit 2 ;;
  esac
done
OUT="${OUT:-$REPO/build/evidence/STUDIO/walk/$(date -u +%Y%m%dT%H%M%SZ)-$(git -C "$REPO" rev-parse --short=7 HEAD 2>/dev/null || echo unknown)}"
mkdir -p "$OUT/home"
"$HERE/run_p4_flow.sh" --plan st_make --home "$OUT/home" --out "$OUT/make" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}; A=$?
"$HERE/run_p4_flow.sh" --plan st_again --home "$OUT/home" --out "$OUT/again" ${PASS_ARGS[@]+"${PASS_ARGS[@]}"}; B=$?
N="$(find "$OUT/home" -path '*/studio/st_*.json' | grep -c -v '/trash/')"
R=FAIL; [ $A = 0 ] && [ $B = 0 ] && [ "$N" = 2 ] && R=PASS
echo "STUDIO_WALK RESULT: $R make=$A again=$B files=$N out=$OUT"
[ $R = PASS ]
