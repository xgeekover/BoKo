#!/bin/bash
# SCN-06 되풀이(TEST_PLAN §6.2 171 행 v0.7.29 꼴 — REQ-PROC-171 "전체 흐름 반복", 단계 1 P7-L). CI 단계가 아니다(게이트 C6 · PR이 SCN-06을 한 번씩 돈다).
#   · **같은 커밋**: 시작 때 HEAD를 적고, 추적 파일이 바뀌어 있으면 멈춘다(--allow-dirty면 돌되 dirty=true로 적는다). 끝날 때 HEAD가 바뀌었으면 FAIL.
#   · **새 프로세스 N번**(기본 3 — 한 프로세스 안 N바퀴가 아니다): 실행마다 tools/ci/run_tests.sh로 SCN-06 suite 하나만 새 Godot 프로세스에서 돈다.
#   · **시험 저장 루트 매번 새로**: 실행마다 빈 격리 HOME(BOKO_GODOT_HOME — tools/ci/g)을 새로 만든다 → user://(시험 루트 user://test/scn_06/ ·
#     잠금 · 셰이더 캐시)를 앞 실행에서 넘겨받지 않는다. 가져오기(--import)는 처음 한 번 따로 한 HOME에서(세지 않음 — .godot은 저장소 쪽).
#   · 실행마다 적는 것: 커밋 · 시작 시각(UTC) · 소요 s · 종료 코드 · 결과 XML 경로(저장소 기준 상대) · XML SHA-256 · testcase · failures · errors · skipped.
# 출력: <out>/scn06_repeat.json(format boko.scn06_repeat) · <out>/scn06_repeat.md · 실행마다 <out>/run<i>/(stdout.log · GdUnit 보고서),
#   표준 출력 마지막 줄 `SCN06_REPEAT RESULT: PASS|FAIL runs=<n> passed=<k> commit=<c7> dirty=<bool> run_id=<id>`.
#   기록(사람이 읽는 표)은 이 출력을 docs/release/perf/ 측정 기록에 옮긴다(P7-M). 절대 경로 · 사용자 경로는 쓰지 않는다(저장소 기준 상대 경로만).
# 종료 코드: 0 = PASS(모든 실행 종료 0 ∧ XML 있음 ∧ failures + errors = 0 ∧ testcase ≥ 1) · 1 = FAIL · 2 = 사용법 오류.
# 사용: tools/performance/run_scn06_repeat.sh [--runs 3] [--out <저장소 안 폴더>] [--timeout <s — 실행 하나의 외부 시간 제한>] [--allow-dirty] [--dry-run]
#   --out 기본 = build/perf/scn06/<run_id>(저장소 안이어야 한다 — GdUnit 보고서 자리를 res:// 경로로 넘긴다).
#   --timeout 기본 2600 s(SCN-06 시험 인수 timeout 2,200,000 ms + 가져오기 · 부팅 여유 — P6 실측 411 ~ 427 s).
#   --dry-run = 실행하지 않고 계획(명령 · 폴더)만 적는다(도구 점검용).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
SUITE="res://tests/scenario/test_full_game_playthrough.gd"
RUNS=3
OUT=""
TIMEOUT=2600
ALLOW_DIRTY=0
DRY=0
usage() { echo "usage: run_scn06_repeat.sh [--runs N] [--out DIR] [--timeout S] [--allow-dirty] [--dry-run]" >&2; exit 2; }
while [ $# -gt 0 ]; do
  case "$1" in
    --runs) [ $# -ge 2 ] || usage; RUNS="$2"; shift 2 ;;
    --out) [ $# -ge 2 ] || usage; OUT="$2"; shift 2 ;;
    --timeout) [ $# -ge 2 ] || usage; TIMEOUT="$2"; shift 2 ;;
    --allow-dirty) ALLOW_DIRTY=1; shift ;;
    --dry-run) DRY=1; shift ;;
    *) usage ;;
  esac
done
case "$RUNS" in ''|*[!0-9]*|0) echo "[scn06] --runs must be a whole number >= 1" >&2; exit 2 ;; esac
case "$TIMEOUT" in ''|*[!0-9]*|0) echo "[scn06] --timeout must be a whole number of seconds >= 1" >&2; exit 2 ;; esac

utc_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
now_s() { perl -MTime::HiRes=time -e 'printf "%.3f", time'; }
sha256_of() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }

COMMIT_FULL="$(git -C "$REPO" rev-parse HEAD 2>/dev/null)" || { echo "[scn06] not a git checkout" >&2; exit 2; }
COMMIT="${COMMIT_FULL:0:7}"
DIRTY=false
[ -n "$(git -C "$REPO" status --porcelain --untracked-files=no 2>/dev/null)" ] && DIRTY=true
if [ "$DIRTY" = "true" ] && [ "$ALLOW_DIRTY" = "0" ]; then
  echo "[scn06] tracked files are modified — commit first (same-commit rule) or pass --allow-dirty (recorded as dirty=true)" >&2
  exit 2
fi
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
RUN_ID="$STAMP-scn06x$RUNS-$COMMIT"
[ -z "$OUT" ] && OUT="build/perf/scn06/$RUN_ID"
case "$OUT" in /*) OUT_ABS="$OUT" ;; *) OUT_ABS="$REPO/$OUT" ;; esac
mkdir -p "$OUT_ABS" || { echo "[scn06] cannot create --out" >&2; exit 2; }
OUT_ABS="$(cd "$OUT_ABS" && pwd)"
case "$OUT_ABS/" in "$REPO"/*) ;; *) echo "[scn06] --out must be inside the repository (GdUnit report dir is passed as res://)" >&2; exit 2 ;; esac
OUT_REL="${OUT_ABS#"$REPO"/}"
echo "[scn06] run_id=$RUN_ID commit=$COMMIT dirty=$DIRTY runs=$RUNS timeout=${TIMEOUT}s out=$OUT_REL"

if [ "$DRY" = "1" ]; then
  for i in $(seq 1 "$RUNS"); do
    echo "[scn06] plan run $i: fresh HOME $OUT_REL/home_r$i · tools/ci/run_tests.sh --report-dir res://$OUT_REL/run$i --timeout $TIMEOUT --add $SUITE"
  done
  echo "SCN06_REPEAT RESULT: DRY_RUN runs=$RUNS passed=0 commit=$COMMIT dirty=$DIRTY run_id=$RUN_ID"
  exit 0
fi

# 가져오기 한 번(세지 않음 — 저장소 .godot 캐시. 실행마다의 HOME과 따로)
IMPORT_HOME="$OUT_ABS/home_import"
rm -rf "$IMPORT_HOME"; mkdir -p "$IMPORT_HOME"
BOKO_GODOT_HOME="$IMPORT_HOME" "$REPO/tools/ci/to" 900 "$REPO/tools/ci/g" --headless --path "$REPO" --import > "$OUT_ABS/import.log" 2>&1
echo "[scn06] import exit=$?"

ROWS="$OUT_ABS/runs.tsv"
: > "$ROWS"
for i in $(seq 1 "$RUNS"); do
  RUN_DIR="$OUT_ABS/run$i"
  HOME_DIR="$OUT_ABS/home_r$i"
  rm -rf "$RUN_DIR" "$HOME_DIR"
  mkdir -p "$RUN_DIR" "$HOME_DIR"
  started="$(utc_now)"; t0="$(now_s)"
  BOKO_GODOT_HOME="$HOME_DIR" "$REPO/tools/ci/run_tests.sh" --report-dir "res://$OUT_REL/run$i" --timeout "$TIMEOUT" --add "$SUITE" \
    > "$RUN_DIR/stdout.log" 2>&1
  code=$?
  t1="$(now_s)"
  dur="$(awk -v a="$t1" -v b="$t0" 'BEGIN { printf "%.1f", a - b }')"
  xml="$(find "$RUN_DIR" -name results.xml -type f 2>/dev/null | sort | tail -n 1)"
  sha="-"; xml_rel="-"
  if [ -n "$xml" ]; then sha="$(sha256_of "$xml")"; xml_rel="${xml#"$REPO"/}"; fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$i" "$started" "$dur" "$code" "$xml_rel" "$sha" >> "$ROWS"
  echo "[scn06] run $i: exit=$code duration_s=$dur xml_sha256=$sha"
  rm -rf "$HOME_DIR"                                      # 시험 루트는 다음 실행이 넘겨받지 않는다(지워도 기록은 남음)
done
HEAD_AFTER="$(git -C "$REPO" rev-parse HEAD 2>/dev/null)"

python3 -I - "$REPO" "$OUT_ABS" "$OUT_REL" "$RUN_ID" "$COMMIT" "$COMMIT_FULL" "$DIRTY" "$HEAD_AFTER" "$SUITE" "$TIMEOUT" <<'PY'
import json, os, sys
import xml.etree.ElementTree as ET
repo, out_abs, out_rel, run_id, commit, commit_full, dirty, head_after, suite, timeout = sys.argv[1:11]
runs = []
with open(os.path.join(out_abs, "runs.tsv"), encoding="utf-8") as f:
    for line in f:
        i, started, dur, code, xml_rel, sha = line.rstrip("\n").split("\t")
        row = {"run": int(i), "started_at_utc": started, "duration_s": float(dur), "exit_code": int(code),
               "xml": None if xml_rel == "-" else xml_rel, "xml_sha256": None if sha == "-" else sha,
               "tests": None, "failures": None, "errors": None, "skipped": None, "fresh_home": True}
        if row["xml"]:
            try:
                root = ET.parse(os.path.join(repo, xml_rel)).getroot()
                suites = [root] if root.tag == "testsuite" else list(root.iter("testsuite"))
                cases = list(root.iter("testcase"))
                row["tests"] = len(cases)
                row["failures"] = sum(int(s.get("failures", 0)) for s in suites)
                row["errors"] = sum(int(s.get("errors", 0)) for s in suites)
                row["skipped"] = sum(int(s.get("skipped", 0)) for s in suites)
            except (OSError, ET.ParseError, ValueError):
                pass
        row["pass"] = (row["exit_code"] == 0 and row["xml"] is not None and (row["tests"] or 0) >= 1
                       and (row["failures"] or 0) == 0 and (row["errors"] or 0) == 0)
        runs.append(row)
same_commit = head_after == commit_full
passed = sum(1 for r in runs if r["pass"])
result = "PASS" if (runs and passed == len(runs) and same_commit) else "FAIL"
doc = {"format": "boko.scn06_repeat", "run_id": run_id, "commit": commit, "commit_full": commit_full, "dirty": dirty == "true",
       "same_commit_at_end": same_commit, "suite": suite, "timeout_s": int(timeout), "runs": runs, "passed": passed, "result": result,
       "note": "TEST_PLAN §6.2 171 행(v0.7.29): 같은 커밋 · 새 프로세스 · 실행마다 새 격리 HOME(시험 루트 user://test/scn_06/ 새로) — 경로는 저장소 기준 상대"}
with open(os.path.join(out_abs, "scn06_repeat.json"), "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, indent=1)
md = ["# SCN-06 되풀이 기록 — %s" % run_id, "",
      "- 커밋 `%s` · dirty %s · 끝날 때 같은 커밋 %s · suite `%s` · 실행 하나의 외부 시간 제한 %s s" % (commit, doc["dirty"], same_commit, suite, timeout),
      "- 결과: **%s** (%d/%d)" % (result, passed, len(runs)), "",
      "| 실행 | 시작(UTC) | 소요 s | 종료 코드 | testcase | failures | errors | skipped | 결과 XML | SHA-256 |",
      "|---|---|---|---|---|---|---|---|---|---|"]
for r in runs:
    md.append("| %d | %s | %.1f | %d | %s | %s | %s | %s | `%s` | `%s` |" % (r["run"], r["started_at_utc"], r["duration_s"], r["exit_code"],
              r["tests"], r["failures"], r["errors"], r["skipped"], r["xml"], r["xml_sha256"]))
with open(os.path.join(out_abs, "scn06_repeat.md"), "w", encoding="utf-8") as f:
    f.write("\n".join(md) + "\n")
print("SCN06_REPEAT RESULT: %s runs=%d passed=%d commit=%s dirty=%s run_id=%s" % (result, len(runs), passed, commit, dirty, run_id))
sys.exit(0 if result == "PASS" else 1)
PY
