#!/bin/bash
# G-1 · G-1′ "Core 코드 변경 불필요" 변경 범위 판정(MODULE_SYSTEM §10.3 — REQ-MOD-013 · REQ-PROC-154, P5-T · P5-I2 RA-04).
#   G-1  (기본 · mode=add)    모듈 **추가** PR: `git diff --name-only --no-renames <base>...<head>`(세 점 = 갈라진 점 기준, 이름 바꾸기 = 삭제 + 추가)의
#        **모든** 경로가 `^modules/[a-z][a-z0-9_]{2,31}/`이고, 등장하는 모듈 폴더가 모두 <base>에 **없던** 것이며 <head>에 그 manifest.json이 있다.
#   G-1′ (--modify · mode=modify) 기존 모듈 **수정** PR: 모든 경로가 `^modules/<id>/`이고 그 <id>가 모두 <base>에 **있던** 모듈이며 <head>에도
#        manifest.json이 남아 있다(모듈 삭제 = FAIL · 새 모듈 추가 = FAIL — 그것은 G-1 PR).
#   둘 다: 바뀐 파일 0개 = FAIL(공허 통과 금지). Core 경계 = 이 정의(E-11): 정규식 밖은 전부 위반 — core/ presentation/ localization/ assets/
#   tools/ tests/ addons/ project.godot docs/ README.md CHANGELOG.md .gitignore export_presets.cfg modules/.gitkeep …
#   콘텐츠 병합 커밋 M(no-ff)마다 base = M^1 · head = M^2 → `--merge M`이 같은 뜻(E-7). **`--merge`는 두 점 `M^1..M`(= git diff M^1 M —
#   main이 실제로 받은 변화)도 같은 규칙으로 본다**(P5-I2 RA-04 evil merge — 충돌 풀이·`--no-commit` 뒤 손 편집으로 병합 커밋 자체가 바꾼 파일).
#   판정 경로 = 세 점 ∪ 두 점, manifest는 M^2와 M 둘 다에. 두 점에만 있는 경로의 위반은 이유 끝에 `(merge_commit_only)`.
# 사용: tools/ci/check_core_untouched.sh [--modify] [--repo DIR] <base> <head>
#       tools/ci/check_core_untouched.sh [--modify] [--repo DIR] --merge <M>
#       tools/ci/check_core_untouched.sh [--repo DIR] --list tools/ci/check_core_untouched.json   (게이트 — CI CU 단계, `--phase ≥ 5`)
# 출력: 위반마다 `CORE_UNTOUCHED_VIOLATION <경로> <이유>`, 끝 줄(표식 하나)
#   `CORE_UNTOUCHED RESULT: PASS|FAIL mode=add changed=<n> violations=<v> modules_added=<ids|->`
#   `CORE_UNTOUCHED RESULT: PASS|FAIL mode=modify changed=<n> violations=<v> modules_modified=<ids|->`
#   (`--merge`면 그 앞에 정보 줄 `CORE_UNTOUCHED_RANGES three_dot=<n> two_dot=<n> two_dot_only=<n>`)
#   --list: 목록의 병합마다 위 표식 한 줄씩 + 끝 줄
#     `CORE_UNTOUCHED_LIST RESULT: PASS|FAIL merges=<n> pass=<p> fail=<f> required=<ids|-> uncovered=<ids|-> undeclared=<shas|->`
#     required = since 커밋 뒤 HEAD에 새로 생긴 modules/ 폴더, uncovered = 그중 PASS인 add 병합에 없는 것. 병합 0개 = FAIL — 공허 통과 금지.
#     undeclared(P5-I2 RA-04) = since 뒤 HEAD의 first-parent 커밋 C 중 `modules/`를 바꾼(C^1..C) 것이 선언된 병합이 아닌 것 — G-1′ 없이 기존
#       모듈을 일반 커밋으로 고친 꼴. 예외 하나: 다른 가지를 받아 오는 병합(동기화 — 작업자 가지가 main을 병합)은 그 `modules/` 나무가 받아 온
#       부모와 같고 그 부모 쪽 first-parent 줄도 같은 규칙을 지킬 때만 통과(carried) — 병합 커밋이 `modules/`를 따로 고치면 위반. 하나라도 = FAIL.
#       정보 줄 `CORE_UNTOUCHED_FIRST_PARENT since=<sha> commits=<n> touching_modules=<k> declared=<d> carried=<c> undeclared=<u>`.
# 종료 코드(보조 신호): 0 PASS · 1 FAIL · 2 사용법 오류. 외부 시간 제한은 호출자가 tools/ci/to로(ADR-0002 V1).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
MODE="add"
MERGE=""
MERGE_C=""
LIST=""
ARGS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --modify) MODE="modify"; shift ;;
    --repo) REPO="$2"; shift 2 ;;
    --merge) MERGE="$2"; shift 2 ;;
    --list) LIST="$2"; shift 2 ;;
    -h|--help) sed -n '2,28p' "$0"; exit 2 ;;
    --*) echo "CORE_UNTOUCHED_ERROR usage: unknown option $1" >&2; exit 2 ;;
    *) ARGS+=("$1"); shift ;;
  esac
done
LIST_KEY="modules_added"
[ "$MODE" = "modify" ] && LIST_KEY="modules_modified"

# first-parent 감사(목록 모드, RA-04) — argv: repo since(전체 sha) declared_sha… · 출력: 위반 줄 · 정보 줄 · 끝 줄
# `CORE_UNTOUCHED_FIRST_PARENT_UNDECLARED <짧은 sha …>`(없으면 빈 칸). git 오류 = 종료 ≠ 0(호출자가 FAIL로).
FIRST_PARENT_PY='import subprocess, sys
repo, since, declared = sys.argv[1], sys.argv[2], set(sys.argv[3:])
def git(*a):
    r = subprocess.run(["git", "-C", repo] + list(a), capture_output=True, text=True)
    if r.returncode != 0:
        raise SystemExit("git %s: %s" % (" ".join(a), r.stderr.strip()))
    return r.stdout
def touched(parent, c):
    return [l for l in git("diff", "--name-only", "--no-renames", parent, c, "--", "modules/").splitlines() if l]
memo = {}
stats = {"commits": 0, "touching": 0, "declared": 0, "carried": 0}
def audit(tip, top):
    if tip in memo:
        return memo[tip]
    memo[tip] = []
    bad = []
    for c in git("rev-list", "--first-parent", since + ".." + tip).split():
        parents = git("rev-list", "--parents", "-n", "1", c).split()[1:]
        if top:
            stats["commits"] += 1
        if not parents:
            continue
        paths = touched(parents[0], c)
        if not paths:
            continue
        if top:
            stats["touching"] += 1
        if c in declared:
            if top:
                stats["declared"] += 1
            continue
        carried = False
        same_side = False
        for p in parents[1:]:
            same = subprocess.run(["git", "-C", repo, "diff", "--quiet", p, c, "--", "modules/"]).returncode == 0
            same_side = same_side or same
            if same and not audit(p, False):
                carried = True
                break
        if carried:
            if top:
                stats["carried"] += 1
            continue
        if len(parents) == 1:
            why = "direct_commit"
        elif same_side:
            why = "merge_brings_undeclared_change"
        else:
            why = "merge_edits_modules"
        bad.append((c, why, len(paths), paths[0]))
    memo[tip] = bad
    return bad
bad = audit(git("rev-parse", "HEAD").strip(), True)
for c, why, n, first in bad:
    print("CORE_UNTOUCHED_VIOLATION %s undeclared_modules_change(%s paths=%d first=%s)(not a declared G-1/G-1-prime merge)" %(c[:12], why, n, first))
print("CORE_UNTOUCHED_FIRST_PARENT since=%s commits=%d touching_modules=%d declared=%d carried=%d undeclared=%d" % (
    since[:12], stats["commits"], stats["touching"], stats["declared"], stats["carried"], len(bad)))
print("CORE_UNTOUCHED_FIRST_PARENT_UNDECLARED " + " ".join(c[:12] for c, _w, _n, _f in bad))'

if [ -n "$LIST" ]; then
  # ---------------- 목록 모드(게이트): 선언된 콘텐츠 병합마다 이 도구를 다시 부른다
  if ! PARSED="$(python3 -I -c 'import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
print("SINCE " + str(d.get("since") or "-"))
for m in d.get("merges", []):
    print("M %s %s" % ("modify" if m.get("mode") == "modify" else "add", m.get("merge") or "-"))' "$LIST" 2>&1)"; then
    echo "CORE_UNTOUCHED_VIOLATION - unreadable_list:$LIST"
    echo "CORE_UNTOUCHED_LIST RESULT: FAIL merges=0 pass=0 fail=0 required=- uncovered=list_unreadable undeclared=-"
    exit 1
  fi
  SINCE="$(printf '%s\n' "$PARSED" | sed -n 's/^SINCE //p')"
  N=0; P=0; F=0; COVERED=""; DECL=()
  while read -r tag mmode sha; do
    [ "$tag" = "M" ] || continue
    N=$((N + 1))
    full="$(git -C "$REPO" rev-parse --verify --quiet "$sha^{commit}")" && DECL+=("$full")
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
  UNDECLARED=""
  if [ "$SINCE" != "-" ] && SINCE_C="$(git -C "$REPO" rev-parse --verify --quiet "$SINCE^{commit}")"; then
    for d in $(git -C "$REPO" ls-tree -d --name-only HEAD modules/ | sed 's#^modules/##' | sort); do
      git -C "$REPO" cat-file -e "$SINCE:modules/$d" 2>/dev/null && continue
      REQUIRED="${REQUIRED:+$REQUIRED,}$d"
      case " $COVERED " in *" $d "*) ;; *) UNCOVERED="${UNCOVERED:+$UNCOVERED,}$d" ;; esac
    done
    # since 뒤 first-parent 줄에서 modules/를 바꾼 커밋 = 선언된 병합뿐인가(RA-04)
    if AUDIT="$(python3 -I -c "$FIRST_PARENT_PY" "$REPO" "$SINCE_C" ${DECL[@]+"${DECL[@]}"} 2>&1)"; then
      printf '%s\n' "$AUDIT" | grep -v '^CORE_UNTOUCHED_FIRST_PARENT_UNDECLARED'
      UNDECLARED="$(printf '%s\n' "$AUDIT" | sed -n 's/^CORE_UNTOUCHED_FIRST_PARENT_UNDECLARED *//p' | sed 's/ *$//' | tr ' ' ',')"
    else
      printf '%s\n' "$AUDIT" | sed 's/^/CORE_UNTOUCHED_FIRST_PARENT_ERROR /'
      echo "CORE_UNTOUCHED_VIOLATION - first_parent_audit_error"
      UNDECLARED="audit_error"
    fi
  else
    UNCOVERED="since_unresolved"
  fi
  RES="PASS"
  { [ $N -ge 1 ] && [ $F -eq 0 ] && [ -z "$UNCOVERED" ] && [ -z "$UNDECLARED" ]; } || RES="FAIL"
  echo "CORE_UNTOUCHED_LIST RESULT: $RES merges=$N pass=$P fail=$F required=${REQUIRED:--} uncovered=${UNCOVERED:--} undeclared=${UNDECLARED:--}"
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
  MERGE_C="$(git -C "$REPO" rev-parse --verify --quiet "$MERGE^{commit}")" || fail_marker "bad_merge:$MERGE"
else
  [ ${#ARGS[@]} -eq 2 ] || { echo "CORE_UNTOUCHED_ERROR usage: check_core_untouched.sh [--modify] [--repo DIR] <base> <head> | --merge <M>" >&2; exit 2; }
  BASE="$(git -C "$REPO" rev-parse --verify --quiet "${ARGS[0]}^{commit}")" || fail_marker "bad_base:${ARGS[0]}"
  HEAD_C="$(git -C "$REPO" rev-parse --verify --quiet "${ARGS[1]}^{commit}")" || fail_marker "bad_head:${ARGS[1]}"
fi
git -C "$REPO" merge-base "$BASE" "$HEAD_C" >/dev/null 2>&1 || fail_marker "no_merge_base"

echo "CORE_UNTOUCHED base=$BASE head=$HEAD_C mode=$MODE${MERGE_C:+ merge=$MERGE_C}"
# 판정 경로 = 세 점(base...head) ∪ (--merge면) 두 점(M^1..M). 한 줄 = "<출처>\t<경로>" — 3 = 세 점(두 점에도 있을 수 있음) · 2 = 두 점에만.
# 첫 줄 "RANGES <세 점 수> <두 점 수> <두 점에만 수>". 경로는 -z로 받아 줄바꿈·탭이 든 이름은 그대로 위반(정규식 밖)으로 남긴다.
PATHS_TAB="$(python3 -I -c 'import subprocess, sys
repo, base, head, merge = sys.argv[1:5]
def names(rng):
    r = subprocess.run(["git", "-C", repo, "diff", "--name-only", "--no-renames", "-z"] + rng, capture_output=True)
    if r.returncode != 0:
        raise SystemExit("git diff failed: %s" % r.stderr.decode("utf-8", "replace").strip())
    return [p for p in r.stdout.decode("utf-8", "surrogateescape").split("\0") if p]
three = names([base + "..." + head])
two = names([base, merge]) if merge != "-" else []
seen = set(three)
only = [p for p in two if p not in seen]
print("RANGES %d %d %d" % (len(three), len(two), len(only)))
for src, ps in (("3", three), ("2", only)):
    for p in ps:
        print(src + "\t" + p.replace("\n", "\\n").replace("\t", "\\t"))' "$REPO" "$BASE" "$HEAD_C" "${MERGE_C:--}" 2>&1)" || fail_marker "git_diff_failed"
if [ -n "$MERGE_C" ]; then
  echo "CORE_UNTOUCHED_RANGES $(printf '%s\n' "$PATHS_TAB" | sed -n 's/^RANGES \([0-9]*\) \([0-9]*\) \([0-9]*\)$/three_dot=\1 two_dot=\2 two_dot_only=\3/p')"
fi
CHANGED=0
VIOL=0
IDS=""
RE='^modules/([a-z][a-z0-9_]{2,31})/'
while IFS=$'\t' read -r src path; do
  case "$src" in 2|3) ;; *) continue ;; esac
  CHANGED=$((CHANGED + 1))
  note=""
  [ "$src" = "2" ] && note="(merge_commit_only)"
  if [[ "$path" =~ $RE ]]; then
    id="${BASH_REMATCH[1]}"
    case " $IDS " in *" $id "*) ;; *) IDS="$IDS $id" ;; esac
  else
    echo "CORE_UNTOUCHED_VIOLATION $path outside_module_folder$note"
    VIOL=$((VIOL + 1))
  fi
done < <(printf '%s\n' "$PATHS_TAB")

SORTED=""
for id in $(printf '%s\n' $IDS | sort); do
  in_base=0
  in_head=0
  git -C "$REPO" cat-file -e "$BASE:modules/$id" 2>/dev/null && in_base=1
  git -C "$REPO" cat-file -e "$HEAD_C:modules/$id/manifest.json" 2>/dev/null && in_head=1
  # --merge: 병합 결과 M에도 manifest가 있어야 한다(병합 커밋이 지운 꼴 — 두 점)
  if [ -n "$MERGE_C" ] && [ $in_head -eq 1 ]; then git -C "$REPO" cat-file -e "$MERGE_C:modules/$id/manifest.json" 2>/dev/null || in_head=0; fi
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
