#!/bin/bash
# C4 가칭 폐기 검사 (REQ-BRAND-002, ARCHITECTURE §12.1, TEST_PLAN PS-T12). 옛 가칭(대소문자 무시)이 저장소 산출물에 0건이어야 한다.
# 허용(줄 단위): ① docs/_shared/ORIGINAL_SPEC.md(원문 정본) ② docs/**/*.md에서 같은 줄에 "REQ-BRAND-002" 또는 "가칭"이 있는 줄.
# 코드·데이터·빌드 파일에는 허용 없음. 검사 제외 경로: .git/, .godot/, .claude/(git 무시 — 작업자 worktree가 저장소 안에 생김), build/, 자기 검증 견본 tests/fixtures/brand_check/(기본 실행).
# 표식: 마지막 줄 `BRAND_CHECK RESULT: PASS|FAIL hits=<n>`. 위반 줄마다 `BRAND_HIT <path>:<line>`.
# 사용: tools/ci/check_brand.sh [--root <dir>]   (--root를 주면 그 폴더만 검사 — PS-T12 견본 실행)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
SELFTEST=0
while [ $# -gt 0 ]; do
  case "$1" in
    --root) ROOT="$(cd "$2" && pwd)"; SELFTEST=1; shift 2 ;;
    *) echo "usage: check_brand.sh [--root <dir>]" >&2; exit 2 ;;
  esac
done
WORD="gen""esis"   # 이 파일 자신이 걸리지 않게 나눠 적는다
HITS=0
cd "$ROOT" || exit 2
while IFS= read -r LINE; do
  FILE="${LINE%%:*}"; REST="${LINE#*:}"; NUM="${REST%%:*}"; TEXT="${REST#*:}"
  FILE="${FILE#./}"
  if [ "$FILE" = "docs/_shared/ORIGINAL_SPEC.md" ]; then continue; fi
  case "$FILE" in
    docs/*.md|docs/*/*.md|docs/*/*/*.md|docs/*/*/*/*.md|docs/*/*/*/*/*.md)
      if printf '%s' "$TEXT" | grep -q -e 'REQ-BRAND-002' -e '가칭'; then continue; fi ;;
  esac
  echo "BRAND_HIT $FILE:$NUM"
  HITS=$((HITS + 1))
done < <(if [ "$SELFTEST" -eq 1 ]; then grep -rIin --exclude=.gdignore "$WORD" . ; else
         grep -rIin --exclude-dir=.git --exclude-dir=.godot --exclude-dir=.claude --exclude-dir=build --exclude=.gdignore "$WORD" . | grep -v '^./tests/fixtures/brand_check/'; fi)
if [ "$HITS" -eq 0 ]; then echo "BRAND_CHECK RESULT: PASS hits=0"; exit 0; fi
echo "BRAND_CHECK RESULT: FAIL hits=$HITS"
exit 1
