#!/usr/bin/env python3
"""C7 풀이 가능성 대조 (TEST_PLAN §4.1 C7·§4.2 S1, REQ-TEST-902, D-021).

S1: 등록 모듈 `stage_list` 길이 합 = 모듈 CLI 표식 `stages_solved` = `test_reference_solutions` suite의 통과 testcase 수.
읽는 것: modules/*/manifest.json(stage_list), <run_dir>/logs/C5_modules.log(표식 줄), <run_dir>/gdunit/**/results.xml.
모듈 CLI가 아직 없어(C5 표식 `ERROR reason=validator_not_implemented`) 세 수 중 하나를 알 수 없으면 status = not_applicable —
  판정(해당 없음 허용 여부)은 judge_ci.py가 --phase와 함께 한다(Phase 4부터 CLI 필수 — PHASE1_NOTES N-15).
출력: <run_dir>/solvability.json · 마지막 줄 `SOLVABILITY RESULT: PASS|FAIL|NOT_APPLICABLE stages=<a> cli=<b> tests=<c>`.
"""
import glob
import json
import os
import re
import sys
import xml.etree.ElementTree as ET

MARKER_RE = re.compile(r"^MODULE_VALIDATOR RESULT: (\S+)(.*)$")


def main(argv):
    if len(argv) < 2:
        print("usage: check_solvability.py <run_dir> [--repo <dir>]", file=sys.stderr)
        return 2
    run_dir = os.path.abspath(argv[1])
    repo = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    if len(argv) >= 4 and argv[2] == "--repo":
        repo = os.path.abspath(argv[3])
    stages = 0
    modules = 0
    mdir = os.path.join(repo, "modules")
    if os.path.isdir(mdir):
        for name in sorted(os.listdir(mdir)):
            man = os.path.join(mdir, name, "manifest.json")
            if name.startswith(".") or not os.path.isdir(os.path.join(mdir, name)):
                continue
            modules += 1
            try:
                with open(man, encoding="utf-8") as f:
                    sl = json.load(f).get("stage_list", [])
                stages += len(sl) if isinstance(sl, list) else 0
            except (OSError, ValueError):
                pass
    cli = None
    cli_state = "missing"
    log = os.path.join(run_dir, "logs", "C5_modules.log")
    if os.path.isfile(log):
        with open(log, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = MARKER_RE.match(line.strip())
                if m:
                    cli_state = m.group(1)
                    sm = re.search(r"\bstages_solved=(\d+)", m.group(2))
                    cli = int(sm.group(1)) if sm else None
    tests = 0
    for path in glob.glob(os.path.join(run_dir, "gdunit", "**", "results.xml"), recursive=True):
        try:
            tree = ET.parse(path)
        except ET.ParseError:
            continue
        for suite in tree.iter("testsuite"):
            if suite.get("name") != "test_reference_solutions":
                continue
            for tc in suite.iter("testcase"):
                if tc.find("failure") is None and tc.find("error") is None and tc.find("skipped") is None:
                    tests += 1
    if cli_state == "ERROR" or cli is None:
        status = "not_applicable"
    else:
        status = "pass" if stages == cli == tests else "fail"
    doc = {"stage_list_total": stages, "modules": modules, "cli_marker": cli_state, "cli_stages_solved": cli,
           "reference_solution_cases_passed": tests, "status": status}
    with open(os.path.join(run_dir, "solvability.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print("SOLVABILITY RESULT: %s stages=%d cli=%s tests=%d" % (status.upper(), stages, cli, tests))
    return 0 if status != "fail" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
