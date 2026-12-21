#!/bin/bash
# SCN-06 되풀이(TEST_PLAN §6.2 171 행 v0.7.29 꼴 — REQ-PROC-171 "전체 흐름 반복", 단계 1 P7-L). CI 단계가 아니다(게이트 C6 · PR이 SCN-06을 한 번씩 돈다).
#   · **같은 커밋**: 시작 때 HEAD를 적고, 추적 파일이 바뀌어 있으면 멈춘다(--allow-dirty면 돌되 dirty=true로 적는다). 끝날 때 HEAD가 바뀌었으면 FAIL.
#   · **새 프로세스 N번**(기본 3 — 한 프로세스 안 N바퀴가 아니다): 실행마다 tools/ci/run_tests.sh로 SCN-06 suite 하나만 새 Godot 프로세스에서 돈다.
#   · **시험 저장 루트 매번 새로**: 실행마다 빈 격리 HOME(BOKO_GODOT_HOME — tools/ci/g)을 새로 만든다 → user://(시험 루트 user://test/scn_06/ ·
#     잠금 · 셰이더 캐시)를 앞 실행에서 넘겨받지 않는다. 가져오기(--import)는 처음 한 번 따로 한 HOME에서(세지 않음 — .godot은 저장소 쪽).
#   · 실행마다 적는 것: 커밋 · 시작 시각(UTC) · 소요 s · 종료 코드 · 결과 XML(원자료 사본 경로) · XML SHA-256 · testcase · failures · errors · skipped.
# 출력(이름 규칙 = P7-T C-T-3 — `check_required_tests.py --evidence --phase 7` 항목 SCN06-3RUN이 이 이름 · 칸으로 찾는다):
#   ① **기록** <record-dir>/<YYYY-MM-DD>_<device_id>_P7_scn06.md · .json(같은 이름이 있으면 끝에 _<HHMMSSZ>) — 칸 실행자 · 일시 · 커밋 · 결과 + 실행 표.
#      <record-dir> 기본 = docs/release/perf(PERFORMANCE_PLAN §7.3 · TEST_PLAN §6.2 171 행 "docs/release/perf/에 기록"). 날짜 = 시작 UTC 날짜.
#   ② **원자료 사본** <record-dir>/data/<YYYY-MM-DD>_<device_id>_P7/scn06_<run_id>/run<i>_results.xml(SHA-256은 이 사본과 같다).
#   ③ 작업 폴더 <out>(기본 build/perf/scn06/<run_id> — 저장소 안, GdUnit 보고서 자리를 res://로 넘긴다): meta.json · runs.tsv · run<i>/(stdout.log ·
#      GdUnit 보고서) · scn06_repeat.json(format boko.scn06_repeat) · scn06_repeat.md.
#   표준 출력 마지막 줄 `SCN06_REPEAT RESULT: PASS|FAIL runs=<n> passed=<k> commit=<c7> dirty=<bool> run_id=<id>`.
#   기록 · 사본 경로는 저장소 기준 상대(저장소 밖 --record-dir이면 그 폴더 기준 상대) — 절대 경로 · 사용자 경로는 쓰지 않는다.
# 종료 코드: 0 = PASS(모든 실행 종료 0 ∧ XML 있음 ∧ failures + errors = 0 ∧ testcase ≥ 1 ∧ 끝까지 같은 커밋) · 1 = FAIL · 2 = 사용법 오류.
# 사용: tools/performance/run_scn06_repeat.sh [--runs 3] [--out <저장소 안 폴더>] [--timeout <s>] [--device-id M4-DEV] [--executor <누가>]
#                                            [--record-dir docs/release/perf] [--allow-dirty] [--dry-run] [--from-out <작업 폴더>]
#   --timeout 기본 2600 s(실행 하나의 외부 시간 제한 — SCN-06 시험 인수 timeout 2,200,000 ms + 가져오기 · 부팅 여유, P6 · P7 실측 411 ~ 427 s).
#   --device-id 기본 M4-DEV(SCN-06은 GdUnit이 있는 macOS만 — TEST_PLAN 171 행) · --executor 기본 "run_scn06_repeat.sh"(측정 작업자가 P7-M 등으로 적는다).
#   --dry-run = 실행하지 않고 계획(명령 · 폴더 · 기록 이름)만 적는다. --from-out = 이미 돈 작업 폴더(meta.json · runs.tsv)로 기록만 다시 쓴다(실행 안 함).
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$HERE/../.." && pwd)"
SUITE="res://tests/scenario/test_full_game_playthrough.gd"
RUNS=3
OUT=""
TIMEOUT=2600
ALLOW_DIRTY=0
DRY=0
DEVICE="M4-DEV"
EXECUTOR="run_scn06_repeat.sh"
RECORD_DIR="docs/release/perf"
FROM_OUT=""
usage() {
  echo "usage: run_scn06_repeat.sh [--runs N] [--out DIR] [--timeout S] [--device-id ID] [--executor WHO] [--record-dir DIR] [--allow-dirty] [--dry-run] [--from-out DIR]" >&2
  exit 2
}
while [ $# -gt 0 ]; do
  case "$1" in
    --runs) [ $# -ge 2 ] || usage; RUNS="$2"; shift 2 ;;
    --out) [ $# -ge 2 ] || usage; OUT="$2"; shift 2 ;;
    --timeout) [ $# -ge 2 ] || usage; TIMEOUT="$2"; shift 2 ;;
    --device-id) [ $# -ge 2 ] || usage; DEVICE="$2"; shift 2 ;;
    --executor) [ $# -ge 2 ] || usage; EXECUTOR="$2"; shift 2 ;;
    --record-dir) [ $# -ge 2 ] || usage; RECORD_DIR="$2"; shift 2 ;;
    --from-out) [ $# -ge 2 ] || usage; FROM_OUT="$2"; shift 2 ;;
    --allow-dirty) ALLOW_DIRTY=1; shift ;;
    --dry-run) DRY=1; shift ;;
    *) usage ;;
  esac
done
case "$RUNS" in ''|*[!0-9]*|0) echo "[scn06] --runs must be a whole number >= 1" >&2; exit 2 ;; esac
case "$TIMEOUT" in ''|*[!0-9]*|0) echo "[scn06] --timeout must be a whole number of seconds >= 1" >&2; exit 2 ;; esac
case "$DEVICE" in ''|*[!A-Za-z0-9_-]*|[!A-Za-z0-9]*) echo "[scn06] --device-id: letters, digits, - and _ only (e.g. M4-DEV)" >&2; exit 2 ;; esac
[ -n "$EXECUTOR" ] || { echo "[scn06] --executor must not be empty" >&2; exit 2; }
case "$RECORD_DIR" in /*) RECORD_ABS="$RECORD_DIR" ;; *) RECORD_ABS="$REPO/$RECORD_DIR" ;; esac

utc_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
now_s() { perl -MTime::HiRes=time -e 'printf "%.3f", time'; }
sha256_of() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1; else sha256sum "$1" | cut -d' ' -f1; fi; }

if [ -n "$FROM_OUT" ]; then
  case "$FROM_OUT" in /*) OUT_ABS="$FROM_OUT" ;; *) OUT_ABS="$REPO/$FROM_OUT" ;; esac
  if [ ! -f "$OUT_ABS/meta.json" ] || [ ! -f "$OUT_ABS/runs.tsv" ]; then
    echo "[scn06] --from-out needs meta.json and runs.tsv in that folder" >&2; exit 2
  fi
else
  COMMIT_FULL="$(git -C "$REPO" rev-parse HEAD 2>/dev/null)" || { echo "[scn06] not a git checkout" >&2; exit 2; }
  COMMIT="${COMMIT_FULL:0:7}"
  DIRTY=false
  [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no 2>/dev/null)" ] && DIRTY=true
  if [ "$DIRTY" = "true" ] && [ "$ALLOW_DIRTY" = "0" ]; then
    echo "[scn06] tracked files are modified — commit first (same-commit rule) or pass --allow-dirty (recorded as dirty=true)" >&2
    exit 2
  fi
  STARTED="$(utc_now)"
  STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
  RUN_ID="$STAMP-scn06x$RUNS-$COMMIT"
  [ -z "$OUT" ] && OUT="build/perf/scn06/$RUN_ID"
  case "$OUT" in /*) OUT_ABS="$OUT" ;; *) OUT_ABS="$REPO/$OUT" ;; esac
  mkdir -p "$OUT_ABS" || { echo "[scn06] cannot create --out" >&2; exit 2; }
  OUT_ABS="$(cd "$OUT_ABS" && pwd)"
  case "$OUT_ABS/" in "$REPO"/*) ;; *) echo "[scn06] --out must be inside the repository (GdUnit report dir is passed as res://)" >&2; exit 2 ;; esac
  OUT_REL="${OUT_ABS#"$REPO"/}"
  DAY="${STARTED:0:10}"
  echo "[scn06] run_id=$RUN_ID commit=$COMMIT dirty=$DIRTY runs=$RUNS timeout=${TIMEOUT}s out=$OUT_REL"
  echo "[scn06] record: ${RECORD_DIR%/}/${DAY}_${DEVICE}_P7_scn06.md (.json) · data: ${RECORD_DIR%/}/data/${DAY}_${DEVICE}_P7/scn06_${RUN_ID}/"
  if [ "$DRY" = "1" ]; then
    for i in $(seq 1 "$RUNS"); do
      echo "[scn06] plan run $i: fresh HOME $OUT_REL/home_r$i · tools/ci/run_tests.sh --report-dir res://$OUT_REL/run$i --timeout $TIMEOUT --add $SUITE"
    done
    rmdir "$OUT_ABS" 2>/dev/null
    echo "SCN06_REPEAT RESULT: DRY_RUN runs=$RUNS passed=0 commit=$COMMIT dirty=$DIRTY run_id=$RUN_ID"
    exit 0
  fi
  printf '{"format": "boko.scn06_meta", "run_id": "%s", "commit": "%s", "commit_full": "%s", "dirty": %s, "started_at_utc": "%s", "suite": "%s", "timeout_s": %s, "runs_planned": %s}\n' \
    "$RUN_ID" "$COMMIT" "$COMMIT_FULL" "$DIRTY" "$STARTED" "$SUITE" "$TIMEOUT" "$RUNS" > "$OUT_ABS/meta.json"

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
    if [ -n "$xml" ]; then sha="$(sha256_of "$xml")"; xml_rel="${xml#"$OUT_ABS"/}"; fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$i" "$started" "$dur" "$code" "$xml_rel" "$sha" >> "$ROWS"
    echo "[scn06] run $i: exit=$code duration_s=$dur xml_sha256=$sha"
    rm -rf "$HOME_DIR"                                      # 시험 루트는 다음 실행이 넘겨받지 않는다(지워도 기록은 남음)
  done
  git -C "$REPO" rev-parse HEAD > "$OUT_ABS/head_after.txt" 2>/dev/null
fi

python3 -I - "$REPO" "$OUT_ABS" "$RECORD_ABS" "$DEVICE" "$EXECUTOR" <<'PY'
import hashlib, json, os, shutil, sys
import xml.etree.ElementTree as ET
repo, out_abs, record_abs, device, executor = sys.argv[1:6]


def rel(p, base_list):
    """저장소(또는 기록 폴더) 기준 상대 경로 — 절대 경로를 기록에 남기지 않는다"""
    p = os.path.abspath(p)
    for b in base_list:
        b = os.path.abspath(b)
        if p == b or p.startswith(b + os.sep):
            return os.path.relpath(p, b).replace(os.sep, "/")
    return os.path.basename(p)


with open(os.path.join(out_abs, "meta.json"), encoding="utf-8") as f:
    meta = json.load(f)
head_after = ""
if os.path.exists(os.path.join(out_abs, "head_after.txt")):
    head_after = open(os.path.join(out_abs, "head_after.txt"), encoding="utf-8").read().strip()
day = str(meta["started_at_utc"])[:10]
run_id = meta["run_id"]
data_dir = os.path.join(record_abs, "data", "%s_%s_P7" % (day, device), "scn06_%s" % run_id)
bases = [repo, record_abs] if not (os.path.abspath(record_abs) + os.sep).startswith(os.path.abspath(repo) + os.sep) else [repo]
runs = []
with open(os.path.join(out_abs, "runs.tsv"), encoding="utf-8") as f:
    for line in f:
        if not line.strip():
            continue
        i, started, dur, code, xml_rel, sha = line.rstrip("\n").split("\t")
        row = {"run": int(i), "started_at_utc": started, "duration_s": float(dur), "exit_code": int(code), "xml": None, "xml_sha256": None,
               "tests": None, "failures": None, "errors": None, "skipped": None, "fresh_home": True}
        if xml_rel != "-":
            src = xml_rel if os.path.isabs(xml_rel) else os.path.join(out_abs, xml_rel)
            if not os.path.isfile(src) and os.path.isfile(os.path.join(repo, xml_rel)):
                src = os.path.join(repo, xml_rel)              # 옛 runs.tsv(저장소 기준 경로)
            if os.path.isfile(src):
                os.makedirs(data_dir, exist_ok=True)
                dst = os.path.join(data_dir, "run%s_results.xml" % i)
                shutil.copyfile(src, dst)
                row["xml"] = rel(dst, bases)
                row["xml_sha256"] = hashlib.sha256(open(dst, "rb").read()).hexdigest()
                if sha not in ("-", row["xml_sha256"]):
                    row["xml_sha256_note"] = "copy differs from the run's hash %s" % sha
                try:
                    root = ET.parse(dst).getroot()
                    suites = [root] if root.tag == "testsuite" else list(root.iter("testsuite"))
                    row["tests"] = len(list(root.iter("testcase")))
                    row["failures"] = sum(int(s.get("failures", 0)) for s in suites)
                    row["errors"] = sum(int(s.get("errors", 0)) for s in suites)
                    row["skipped"] = sum(int(s.get("skipped", 0)) for s in suites)
                except (OSError, ET.ParseError, ValueError):
                    pass
        row["pass"] = (row["exit_code"] == 0 and row["xml"] is not None and (row["tests"] or 0) >= 1
                       and (row["failures"] or 0) == 0 and (row["errors"] or 0) == 0)
        runs.append(row)
same_commit = (head_after or meta["commit_full"]) == meta["commit_full"]
passed = sum(1 for r in runs if r["pass"])
result = "PASS" if (runs and passed == len(runs) and same_commit) else "FAIL"
doc = {"format": "boko.scn06_repeat", "run_id": run_id, "executor": executor, "date": day, "device_id": device, "commit": meta["commit"],
       "commit_full": meta["commit_full"], "dirty": bool(meta["dirty"]), "same_commit_at_end": same_commit, "suite": meta["suite"],
       "timeout_s": int(meta["timeout_s"]), "started_at_utc": meta["started_at_utc"], "runs": runs, "passed": passed, "result": result,
       "data_dir": rel(data_dir, bases),
       "note": "TEST_PLAN §6.2 171 행(v0.7.29): 같은 커밋 · 새 프로세스 · 실행마다 새 격리 HOME(시험 루트 user://test/scn_06/ 새로) — 경로는 저장소 기준 상대"}
md = ["# SCN-06 %d회 기록 — %s" % (len(runs), run_id), "",
      "| 항목 | 값 |", "|---|---|",
      "| 실행자 | %s |" % executor,
      "| 일시 | %s (시작 %s) |" % (day, meta["started_at_utc"]),
      "| 커밋 | `%s` (전체 `%s` · dirty %s · 끝날 때 같은 커밋 %s) |" % (meta["commit"], meta["commit_full"], str(bool(meta["dirty"])).lower(),
                                                                str(same_commit).lower()),
      "| 결과 | **%s** (%d/%d — 종료 코드 · failures · errors) |" % (result, passed, len(runs)),
      "| 기기 | %s |" % device,
      "| suite | `%s` · 실행 하나의 외부 시간 제한 %s s · 실행마다 새 격리 HOME |" % (meta["suite"], meta["timeout_s"]),
      "| 원자료(XML 사본) | `%s/` |" % rel(data_dir, bases), "",
      "| 실행 | 시작(UTC) | 소요 s | 종료 코드 | testcase | failures | errors | skipped | 결과 XML | SHA-256 |",
      "|---|---|---|---|---|---|---|---|---|---|"]
for r in runs:
    md.append("| %d | %s | %.1f | %d | %s | %s | %s | %s | `%s` | `%s` |" % (r["run"], r["started_at_utc"], r["duration_s"], r["exit_code"],
              r["tests"], r["failures"], r["errors"], r["skipped"], r["xml"], r["xml_sha256"]))
text_md = "\n".join(md) + "\n"
for name, body in (("scn06_repeat.json", json.dumps(doc, ensure_ascii=False, indent=1)), ("scn06_repeat.md", text_md)):
    with open(os.path.join(out_abs, name), "w", encoding="utf-8") as f:
        f.write(body)
os.makedirs(record_abs, exist_ok=True)
base = "%s_%s_P7_scn06" % (day, device)
if os.path.exists(os.path.join(record_abs, base + ".md")) or os.path.exists(os.path.join(record_abs, base + ".json")):
    prev = {}
    try:
        prev = json.load(open(os.path.join(record_abs, base + ".json"), encoding="utf-8"))
    except (OSError, ValueError):
        pass
    if prev.get("run_id") != run_id:
        base += "_" + run_id.split("-")[0].split("T")[1]       # 같은 날 · 같은 기기의 다른 실행 = 시각 붙임
with open(os.path.join(record_abs, base + ".json"), "w", encoding="utf-8") as f:
    json.dump(doc, f, ensure_ascii=False, indent=1)
with open(os.path.join(record_abs, base + ".md"), "w", encoding="utf-8") as f:
    f.write(text_md)
print("[scn06] record %s.md · .json · data %s/" % (rel(os.path.join(record_abs, base), bases), rel(data_dir, bases)))
print("SCN06_REPEAT RESULT: %s runs=%d passed=%d commit=%s dirty=%s run_id=%s" % (result, len(runs), passed, meta["commit"],
      str(bool(meta["dirty"])).lower(), run_id))
sys.exit(0 if result == "PASS" else 1)
PY
