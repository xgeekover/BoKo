#!/usr/bin/env python3
"""C7 풀이 가능성 대조 (TEST_PLAN §4.1 C7·§4.2 S1, REQ-TEST-902, D-021).

S1: 등록 모듈 `stage_list` 길이 합 = 모듈 CLI 표식 `stages_solved` = C6 로그의 `SOLVE_CASE <stage_id> PASS` 스테이지 수.
  (Queen D-074 E-6 — P4-M: 셋째 수는 testcase 수가 아니라 `tests/module/test_reference_solutions.gd`가 스테이지마다 남기는 표식 줄을 센다.
  GdUnit 매개변수 시험은 testcase 이름이 `func:i (…)`라 V6·R3과 부딪히므로 판정기 V6·R3은 바꾸지 않고 이 줄로 셈한다.)
  셈 규칙: 같은 stage_id에 PASS 줄이 있고 FAIL 줄이 없을 때만 1(중복 줄은 하나로). 줄 앞뒤 공백·ANSI 색 코드는 지운다.
읽는 것: <repo>/modules/*/manifest.json(stage_list), <run_dir>/logs/C5_modules.log(표식 줄), <run_dir>/logs/C6_*.log(SOLVE_CASE 줄).
모듈 CLI가 아직 없어(C5 표식 `ERROR reason=validator_not_implemented`) 세 수 중 하나를 알 수 없으면 status = not_applicable —
  판정(해당 없음 허용 여부)은 judge_ci.py가 --phase와 함께 한다(Phase 4부터 CLI 필수 — PHASE1_NOTES N-15).
출력: <run_dir>/solvability.json · 마지막 줄 `SOLVABILITY RESULT: PASS|FAIL|NOT_APPLICABLE stages=<a> cli=<b> tests=<c>`.
자기 시험: `check_solvability.py --selftest <dir>` — <dir>/<case>/(run_dir 겸 repo)마다 expected.json과 결과(status·stages·cli·tests)를 대조,
  마지막 줄 `SOLVABILITY SELFTEST RESULT: PASS|FAIL cases=<n> failed=<f>`(tests/unit/tools/test_module_cli.gd가 돌린다).
"""
import glob
import json
import os
import re
import sys

MARKER_RE = re.compile(r"^MODULE_VALIDATOR RESULT: (\S+)(.*)$")
SOLVE_RE = re.compile(r"^SOLVE_CASE (\S+) (PASS|FAIL)$")
ANSI_RE = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")


def count_stages(repo):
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
    return stages, modules


def read_cli(run_dir):
    cli = None
    cli_state = "missing"
    log = os.path.join(run_dir, "logs", "C5_modules.log")
    if os.path.isfile(log):
        with open(log, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = MARKER_RE.match(ANSI_RE.sub("", line).strip())
                if m:
                    cli_state = m.group(1)
                    sm = re.search(r"\bstages_solved=(\d+)", m.group(2))
                    cli = int(sm.group(1)) if sm else None
    return cli, cli_state


def count_solve_cases(run_dir):
    passed = set()
    failed = set()
    for path in sorted(glob.glob(os.path.join(run_dir, "logs", "C6_*.log"))):
        with open(path, encoding="utf-8", errors="replace") as f:
            for line in f:
                m = SOLVE_RE.match(ANSI_RE.sub("", line).strip())
                if not m:
                    continue
                (passed if m.group(2) == "PASS" else failed).add(m.group(1))
    return len(passed - failed), sorted(failed)


def evaluate(run_dir, repo):
    stages, modules = count_stages(repo)
    cli, cli_state = read_cli(run_dir)
    tests, failed_cases = count_solve_cases(run_dir)
    if cli_state == "ERROR" or cli is None:
        status = "not_applicable"
    else:
        status = "pass" if stages == cli == tests else "fail"
    return {"stage_list_total": stages, "modules": modules, "cli_marker": cli_state, "cli_stages_solved": cli,
            "reference_solution_cases_passed": tests, "solve_case_failed": failed_cases, "status": status}


def selftest(root):
    cases = sorted(d for d in os.listdir(root) if os.path.isdir(os.path.join(root, d)) and not d.startswith("."))
    bad = 0
    for case in cases:
        cdir = os.path.join(root, case)
        with open(os.path.join(cdir, "expected.json"), encoding="utf-8") as f:
            exp = json.load(f)
        doc = evaluate(cdir, cdir)
        got = {"status": doc["status"], "stages": doc["stage_list_total"], "cli": doc["cli_stages_solved"],
               "tests": doc["reference_solution_cases_passed"]}
        ok = all(got[k] == exp[k] for k in exp)
        if not ok:
            bad += 1
        print("SELFTEST %s %s expected=%s got=%s" % (case, "PASS" if ok else "FAIL", json.dumps(exp, sort_keys=True),
                                                     json.dumps(got, sort_keys=True)))
    print("SOLVABILITY SELFTEST RESULT: %s cases=%d failed=%d" % ("PASS" if bad == 0 and cases else "FAIL", len(cases), bad))
    return 0 if bad == 0 and cases else 1


def main(argv):
    if len(argv) >= 3 and argv[1] == "--selftest":
        return selftest(os.path.abspath(argv[2]))
    if len(argv) < 2:
        print("usage: check_solvability.py <run_dir> [--repo <dir>] | --selftest <dir>", file=sys.stderr)
        return 2
    run_dir = os.path.abspath(argv[1])
    repo = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    if len(argv) >= 4 and argv[2] == "--repo":
        repo = os.path.abspath(argv[3])
    doc = evaluate(run_dir, repo)
    with open(os.path.join(run_dir, "solvability.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print("SOLVABILITY RESULT: %s stages=%d cli=%s tests=%d" % (doc["status"].upper(), doc["stage_list_total"],
                                                              doc["cli_stages_solved"], doc["reference_solution_cases_passed"]))
    return 0 if doc["status"] != "fail" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
