#!/bin/bash
# G-1 · G-1′ "Core 코드 변경 불필요" 변경 범위 판정(MODULE_SYSTEM §10.3 — REQ-MOD-013 · REQ-PROC-154, P5-T).
#   G-1  (기본 · mode=add)    모듈 **추가** PR: `git diff --name-only --no-renames <base>...<head>`(세 점 = 갈라진 점 기준, 이름 바꾸기 = 삭제 + 추가)의
#        **모든** 경로가 `^modules/[a-z][a-z0-9_]{2,31}/`이고, 등장하는 모듈 폴더가 모두 <base>에 **없던** 것이며 <head>에 그 manifest.json이 있다.
#   G-1′ (--modify · mode=modify) 기존 모듈 **수정** PR: 모든 경로가 `^modules/<id>/`이고 그 <id>가 모두 <base>에 **있던** 모듈이며 <head>에도
#        manifest.json이 남아 있다(모듈 삭제 = FAIL · 새 모듈 추가 = FAIL — 그것은 G-1 PR).
#   둘 다: 바뀐 파일 0개 = FAIL(공허 통과 금지). Core 경계 = 이 정의(E-11): 정규식 밖은 전부 위반 — core/ presentation/ localization/ assets/
#   tools/ tests/ addons/ project.godot docs/ README.md CHANGELOG.md .gitignore export_presets.cfg modules/.gitkeep …
#   콘텐츠 병합 커밋 M(no-ff)마다 base = M^1 · head = M^2 → `--merge M`이 같은 뜻(E-7).
# 사용: tools/ci/check_core_untouched.sh [--modify] [--repo DIR] <base> <head>
#       tools/ci/check_core_untouched.sh [--modify] [--repo DIR] --merge <M>
#       tools/ci/check_core_untouched.sh [--repo DIR] --list tools/ci/check_core_untouched.json   (게이트 — CI CU 단계, `--phase ≥ 5`)
# 출력: 위반마다 `CORE_UNTOUCHED_VIOLATION <경로> <이유>`, 끝 줄(표식 하나)
#   `CORE_UNTOUCHED RESULT: PASS|FAIL mode=add changed=<n> violations=<v> modules_added=<ids|->`
#   `CORE_UNTOUCHED RESULT: PASS|FAIL mode=modify changed=<n> violations=<v> modules_modified=<ids|->`
#   --list: 목록의 병합마다 위 표식 한 줄씩 + 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS|FAIL merges=<n> pass=<p> fail=<f> required=<ids|-> uncovered=<ids|->`
#     (required = since 커밋 뒤 HEAD에 새로 생긴 modules/ 폴더, uncovered = 그중 PASS인 add 병합에 없는 것. 병합 0개 = FAIL — 공허 통과 금지)
# 종료 코드(보조 신호): 0 PASS · 1 FAIL · 2 사용법 오류. 외부 시간 제한은 호출자가 tools/ci/to로(ADR-0002 V1).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
MODE="add"
MERGE=""
LIST=""
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --modify) MODE="modify"; shift ;;
    --repo) REPO="$2"; shift 2 ;;
    --merge) MERGE="$2"; shift 2 ;;
    --list) LIST="$2"; shift 2 ;;
    -h|--help) sed -n '2,16p' "$0"; exit 2 ;;
    --*) echo "CORE_UNTOUCHED_ERROR usage: unknown option $1" >&2; exit 2 ;;
    *) ARGS+=("$1"); shift ;;
  esac
done
LIST_KEY="modules_added"
[ "$MODE" = "modify" ] && LIST_KEY="modules_modified"

if [ -n "$LIST" ]; then
  # ---------------- 목록 모드(게이트): 선언된 콘텐츠 병합마다 이 도구를 다시 부른다
  if ! PARSED="$(python3 -I -c 'import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
print("SINCE " + str(d.get("since") or "-"))
for m in d.get("merges", []):
    print("M %s %s" % ("modify" if m.get("mode") == "modify" else "add", m.get("merge") or "-"))' "$LIST" 2>&1)"; then
    echo "CORE_UNTOUCHED_VIOLATION - unreadable_list:$LIST"
    echo "CORE_UNTOUCHED_LIST RESULT: FAIL merges=0 pass=0 fail=0 required=- uncovered=list_unreadable"
    exit 1
  fi
  SINCE="$(printf '%s\n' "$PARSED" | sed -n 's/^SINCE //p')"
  N=0; P=0; F=0; COVERED=""
  while read -r tag mmode sha; do
    [ "$tag" = "M" ] || continue
    N=$((N + 1))
    if [ "$mmode" = "modify" ]; then OUT="$(/bin/bash "$0" --modify --repo "$REPO" --merge "$sha")"; else OUT="$(/bin/bash "$0" --repo "$REPO" --merge "$sha")"; fi
    echo "CORE_UNTOUCHED_MERGE $sha mode=$mmode"
    printf '%s\n' "$OUT"
    MARK="$(printf '%s\n' "$OUT" | grep '^CORE_UNTOUCHED RESULT:' | tail -1)"
    case "$MARK" in
      "CORE_UNTOUCHED RESULT: PASS "*)
        P=$((P + 1))
        if [ "$mmode" = "add" ]; then
          ids="$(printf '%s\n' "$MARK" | sed -n 's/.* modules_added=\([^ ]*\).*/\1/p' | tr ',' ' ')"
          COVERED="$COVERED $ids"
        fi ;;
      *) F=$((F + 1)) ;;
    esac
  done < <(printf '%s\n' "$PARSED")
  REQUIRED=""
  UNCOVERED=""
  if [ "$SINCE" != "-" ] && git -C "$REPO" rev-parse --verify --quiet "$SINCE^{commit}" > /dev/null; then
    for d in $(git -C "$REPO" ls-tree -d --name-only HEAD modules/ | sed 's#^modules/##' | sort); do
      git -C "$REPO" cat-file -e "$SINCE:modules/$d" 2>/dev/null && continue
      REQUIRED="${REQUIRED:+$REQUIRED,}$d"
      case " $COVERED " in *" $d "*) ;; *) UNCOVERED="${UNCOVERED:+$UNCOVERED,}$d" ;; esac
    done
  else
    UNCOVERED="since_unresolved"
  fi
  RES="PASS"
  { [ $N -ge 1 ] && [ $F -eq 0 ] && [ -z "$UNCOVERED" ]; } || RES="FAIL"
  echo "CORE_UNTOUCHED_LIST RESULT: $RES merges=$N pass=$P fail=$F required=${REQUIRED:--} uncovered=${UNCOVERED:--}"
  [ "$RES" = "PASS" ] && exit 0 || exit 1
fi

fail_marker() {   # $1 = 이유(git 오류 등) — 표식 줄은 언제나 하나
  echo "CORE_UNTOUCHED_VIOLATION - $1"
  echo "CORE_UNTOUCHED RESULT: FAIL mode=$MODE changed=0 violations=1 $LIST_KEY=-"
  exit 1
}

if [ -n "$MERGE" ]; then
  [ ${#ARGS[@]} -eq 0 ] || { echo "CORE_UNTOUCHED_ERROR usage: --merge takes no <base> <head>" >&2; exit 2; }
  BASE="$(git -C "$REPO" rev-parse --verify --quiet "$MERGE^1")" || fail_marker "merge_first_parent_missing:$MERGE"
  HEAD_C="$(git -C "$REPO" rev-parse --verify --quiet "$MERGE^2")" || fail_marker "not_a_merge_commit:$MERGE"
else
  [ ${#ARGS[@]} -eq 2 ] || { echo "CORE_UNTOUCHED_ERROR usage: check_core_untouched.sh [--modify] [--repo DIR] <base> <head> | --merge <M>" >&2; exit 2; }
  BASE="$(git -C "$REPO" rev-parse --verify --quiet "${ARGS[0]}^{commit}")" || fail_marker "bad_base:${ARGS[0]}"
  HEAD_C="$(git -C "$REPO" rev-parse --verify --quiet "${ARGS[1]}^{commit}")" || fail_marker "bad_head:${ARGS[1]}"
fi
git -C "$REPO" merge-base "$BASE" "$HEAD_C" >/dev/null 2>&1 || fail_marker "no_merge_base"

echo "CORE_UNTOUCHED base=$BASE head=$HEAD_C mode=$MODE"
CHANGED=0
VIOL=0
IDS=""
RE='^modules/([a-z][a-z0-9_]{2,31})/'
while IFS= read -r -d '' path; do
  CHANGED=$((CHANGED + 1))
  if [[ "$path" =~ $RE ]]; then
    id="${BASH_REMATCH[1]}"
    case " $IDS " in *" $id "*) ;; *) IDS="$IDS $id" ;; esac
  else
    echo "CORE_UNTOUCHED_VIOLATION $path outside_module_folder"
    VIOL=$((VIOL + 1))
  fi
done < <(git -C "$REPO" diff --name-only --no-renames -z "$BASE...$HEAD_C")

SORTED=""
for id in $(printf '%s\n' $IDS | sort); do
  in_base=0
  in_head=0
  git -C "$REPO" cat-file -e "$BASE:modules/$id" 2>/dev/null && in_base=1
  git -C "$REPO" cat-file -e "$HEAD_C:modules/$id/manifest.json" 2>/dev/null && in_head=1
  if [ "$MODE" = "add" ]; then
    if [ $in_base -eq 1 ]; then
      echo "CORE_UNTOUCHED_VIOLATION modules/$id/ existing_module_touched(use --modify for a module fix PR)"
      VIOL=$((VIOL + 1))
    elif [ $in_head -eq 0 ]; then
      echo "CORE_UNTOUCHED_VIOLATION modules/$id/ new_module_without_manifest"
      VIOL=$((VIOL + 1))
    fi
  else
    if [ $in_base -eq 0 ]; then
      echo "CORE_UNTOUCHED_VIOLATION modules/$id/ new_module_added(use G-1 add mode)"
      VIOL=$((VIOL + 1))
    elif [ $in_head -eq 0 ]; then
      echo "CORE_UNTOUCHED_VIOLATION modules/$id/ module_deleted_or_manifest_removed"
      VIOL=$((VIOL + 1))
    fi
  fi
  SORTED="${SORTED:+$SORTED,}$id"
done
if [ $CHANGED -eq 0 ]; then
  echo "CORE_UNTOUCHED_VIOLATION - empty_diff(vacuous pass forbidden)"
  VIOL=$((VIOL + 1))
fi
RESULT="PASS"
[ $VIOL -eq 0 ] || RESULT="FAIL"
echo "CORE_UNTOUCHED RESULT: $RESULT mode=$MODE changed=$CHANGED violations=$VIOL $LIST_KEY=${SORTED:--}"
[ "$RESULT" = "PASS" ] && exit 0 || exit 1
