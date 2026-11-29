#!/usr/bin/env python3
"""게이트 증거 고정 (TEST_PLAN §4.3 "게이트 증거로 남길 때"·§4.4-4·§5.3 끝 — 수정 라운드 B-11).

`build/ci/<run_id>/`(git 무시)의 요약 산출물만 저장소 안 커밋 가능한 위치 `docs/phase-reports/evidence/P<N>/<run_id>/`로 복사한다:
  run.json · verdict.json · summary.md · required_tests.json · planned_tests.json(다음 게이트의 "사라진 계획 ID" 비교 원본 — §5.3)
  + evidence.json(복사한 파일과 복사하지 않은 큰 산출물(results.xml·로그)의 SHA-256, 원본 verdict.json SHA-256 = 보고서에 적는 값).
- 게이트 실행(`--phase` ≥ 1)만 받는다. verdict.json이 없거나 대상 폴더가 이미 있으면 거부(증거는 덮어쓰지 않는다).
- 판정이 PASS가 아니거나 G1(깨끗한 커밋)이 pass가 아니면 거부 — `--allow-fail`이면 그대로 남기되 evidence.json에 결과를 적는다.
- 공개 저장소: 복사본의 로컬 절대 경로(저장소 경로 → `<repo>`, 홈 폴더 → `<home>`)를 지운다. 원본 SHA-256은 evidence.json에 따로 남는다.
실행: python3 -I tools/ci/save_gate_evidence.py <run_dir> [--dest-root <dir>] [--allow-fail]
마지막 줄: `GATE_EVIDENCE RESULT: SAVED|REFUSED <dest | reason>` (종료 0 = 저장)
"""
import hashlib
import json
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
COPY = ["run.json", "verdict.json", "summary.md", "required_tests.json", "planned_tests.json"]
HASH_ONLY_GLOBS = ["gdunit/report_1/results.xml", "gdunit_wnd/report_1/results.xml", "module_report.json", "solvability.json"]


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def load_json(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def refuse(reason):
    print("GATE_EVIDENCE RESULT: REFUSED " + reason)
    return 1


def scrub(text, repo_paths):
    for p in sorted(repo_paths, key=len, reverse=True):
        if p:
            text = text.replace(p, "<repo>")
    home = os.path.expanduser("~")
    if home and home != "/":
        text = text.replace(home, "<home>")
    return text


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    run_dir = os.path.abspath(argv[1])
    dest_root = os.path.join(REPO, "docs", "phase-reports", "evidence")
    allow_fail = False
    i = 2
    while i < len(argv):
        if argv[i] == "--dest-root":
            dest_root = os.path.abspath(argv[i + 1]); i += 2
        elif argv[i] == "--allow-fail":
            allow_fail = True; i += 1
        else:
            print("unknown arg " + argv[i], file=sys.stderr)
            return 2
    run = load_json(os.path.join(run_dir, "run.json"))
    verdict = load_json(os.path.join(run_dir, "verdict.json"))
    if run is None or verdict is None:
        return refuse("no run.json/verdict.json in %s" % os.path.basename(run_dir))
    phase = int(run.get("phase", 0))
    if phase < 1:
        return refuse("not a gate run (--phase %d) — gate evidence needs --phase N ≥ 1" % phase)
    g1 = [c for c in verdict.get("checks", []) if c.get("id") == "G1"]
    clean = bool(g1) and g1[0].get("status") == "pass"
    if (verdict.get("result") != "PASS" or not clean) and not allow_fail:
        return refuse("verdict=%s G1=%s (use --allow-fail to keep a failed gate record)" % (verdict.get("result"), g1[0].get("status") if g1 else "missing"))
    run_id = str(run.get("run_id") or os.path.basename(run_dir))
    dest = os.path.join(dest_root, "P%d" % phase, run_id)
    if os.path.exists(dest):
        return refuse("already exists: P%d/%s (evidence is never overwritten)" % (phase, run_id))
    missing = [n for n in COPY if not os.path.isfile(os.path.join(run_dir, n))]
    if missing:
        return refuse("missing artifacts: " + ",".join(missing))
    os.makedirs(dest)
    repo_paths = {str(run.get("repo") or ""), REPO, os.path.dirname(os.path.dirname(run_dir))}
    files = {}
    for n in COPY:
        src = os.path.join(run_dir, n)
        with open(src, encoding="utf-8") as f:
            text = f.read()
        with open(os.path.join(dest, n), "w", encoding="utf-8", newline="\n") as f:
            f.write(scrub(text, repo_paths))
        files[n] = {"sha256_original": sha256(src), "sha256_copy": sha256(os.path.join(dest, n))}
    not_copied = {}
    for rel in HASH_ONLY_GLOBS:
        p = os.path.join(run_dir, rel)
        if os.path.isfile(p):
            not_copied[rel] = sha256(p)
    for name in sorted(os.listdir(os.path.join(run_dir, "logs"))) if os.path.isdir(os.path.join(run_dir, "logs")) else []:
        not_copied["logs/" + name] = sha256(os.path.join(run_dir, "logs", name))
    ev = {"format": "boko.gate_evidence", "run_id": run_id, "phase": phase, "commit": run.get("commit"), "dirty": run.get("dirty"),
          "windowed": bool(run.get("windowed")), "result": verdict.get("result"), "failed": verdict.get("failed", []),
          "warnings": verdict.get("warnings", []), "verdict_sha256": files["verdict.json"]["sha256_original"],
          "files": files, "not_copied_sha256": not_copied,
          "note": "복사본은 로컬 절대 경로를 <repo>/<home>로 바꿨다 — 원본 해시는 sha256_original(build/ci/<run_id>/와 대조)"}
    with open(os.path.join(dest, "evidence.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(ev, f, ensure_ascii=False, indent=1)
        f.write("\n")
    rel = os.path.relpath(dest, REPO).replace(os.sep, "/") if dest.startswith(REPO + os.sep) else dest
    print("verdict.json SHA-256 %s" % ev["verdict_sha256"])
    print("GATE_EVIDENCE RESULT: SAVED %s" % rel)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
