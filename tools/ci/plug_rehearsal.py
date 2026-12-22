#!/usr/bin/env python3
"""G-3 플러그 리허설(MODULE_SYSTEM §10.3 G-3 · REQ-PROC-154, P5-T). 표준 라이브러리만.

두 명령:
  run      게이트 실행의 리허설 단계(ci_pipeline.py `--rehearsal` · `--phase ≥ 5`): 같은 게이트 실행 폴더의 모듈 보고서·GdUnit XML을 "전"으로,
           임시 작업 트리(`git worktree add --detach`, 커밋된 HEAD)에 `docs/module-system/examples/sky_garden/`(가져오기 부속 파일이 없는
           원본 — E-5)을 `modules/sky_garden/`로 복사 → 가져오기 전 텍스트 검사 → `--import` → `check_modules.sh --all --profile full` →
           GdUnit(headless — C6와 같은 폴더·같은 run_tests.sh) → `git status --porcelain` → compare → 작업 트리 지움.
  compare  비교기(MT-170이 작은 입력 쌍으로 시험한다 — E-6): ① 월드 수(보고서 status=loaded 모듈 수) = 전 + 1이고 늘어난 것이 리허설 모듈
           ② 전 보고서의 모든 모듈 항목이 후와 같다(`load_order` 제외) ③ 전 XML의 모든 testcase(classname · name)가 후에 있고 결과
           (pass · failure · error · skipped)가 같다(새 케이스는 셈만) ④ 작업 트리 상태 줄이 모두 `modules/<id>/` 아래(+ 무시 파일은 안 보임)이고
           그 아래 줄이 하나 이상. 전 입력이 비면(모듈 0 · testcase 0) 공허 통과 금지 = FAIL.
출력: 차이마다 `PLUG_REHEARSAL_DIFF <종류> <내용>` · `PLUG_REHEARSAL_SUMMARY …` · 끝 줄(표식 하나)
  `PLUG_REHEARSAL RESULT: PASS|FAIL worlds_before=<a> worlds_after=<b> diffs=<n>` → 종료 0 | 1(사용법 2).

실행: python3 -I tools/ci/plug_rehearsal.py run --before <게이트 run_dir> [--repo DIR] [--example DIR] [--module-id sky_garden] [--phase N]
                                                 [--out DIR] [--keep]
      python3 -I tools/ci/plug_rehearsal.py compare --before-report A.json --after-report B.json --before-xml X [--before-xml …]
                                                 --after-xml Y [--after-xml …] --status STATUS.txt --module-id sky_garden
"""
import glob
import json
import os
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))
MARK = "PLUG_REHEARSAL RESULT:"
# 단계 시간 상한(초 — 안쪽 단계 한도와 같다: C0b 60 · C1 300 · C5 300 · C6 21000 — D-182, 안쪽 시험 실측 4,021.2 s(zybq) × 5 = 20,106. 이전 17000 — P8-T · Queen: 안쪽 시험 실측 최대 3,035.3 s(jk34 · hvvs 3,030.4) × 5 = 15,177이지만 Core 0.3.5(D-170)가
# 시험을 더하는 중이라 여유를 둠. ci_pipeline.py TIMEOUTS["C6"]와 같은 값.
# 이전 C6 15000 — D-122 · 9900 — D-106 · 5000). 안쪽 한도 합이 바뀌면 ci_pipeline.py TIMEOUTS["PR"]도 같은 커밋에서(tests/unit/tools/test_ci_tools_p8.gd가 대조)
TIMEOUTS = {"pre_import": 60, "import": 300, "modules": 300, "tests": 21000, "git": 120}


# ------------------------------------------------------------------------------------------------ 비교기
def load_report(path):
    with open(path, encoding="utf-8") as f:
        doc = json.load(f)
    mods = doc.get("modules", []) if isinstance(doc, dict) else []
    return {str(m.get("module_id")): m for m in mods if isinstance(m, dict)}


def xml_files(paths):
    out = []
    for p in paths:
        if os.path.isdir(p):
            out += sorted(glob.glob(os.path.join(p, "**", "results.xml"), recursive=True))
        else:
            out.append(p)
    return out


def load_cases(paths):
    cases = {}
    for x in xml_files(paths):
        for tc in ET.parse(x).iter("testcase"):
            kids = {c.tag for c in tc}
            st = "error" if "error" in kids else "failure" if "failure" in kids else "skipped" if "skipped" in kids else "pass"
            cases[(tc.get("classname") or "", tc.get("name") or "")] = st
    return cases


def status_paths(text):
    out = []
    for line in (text or "").splitlines():
        if not line.strip():
            continue
        p = line[3:] if len(line) > 3 else line
        if " -> " in p:
            out += p.split(" -> ")
        else:
            out.append(p)
    return [p.strip().strip('"') for p in out]


def compare(before_report, after_report, before_xml, after_xml, status_text, module_id):
    diffs = []
    b = load_report(before_report)
    a = load_report(after_report)
    loaded_b = sorted(k for k, m in b.items() if m.get("status") == "loaded")
    loaded_a = sorted(k for k, m in a.items() if m.get("status") == "loaded")
    if not b:
        diffs.append(("empty_before", "before report has no modules"))
    # ① 월드 수 = 전 + 1, 늘어난 것 = 리허설 모듈(loaded)
    if len(loaded_a) != len(loaded_b) + 1:
        diffs.append(("worlds", "after %d != before %d + 1" % (len(loaded_a), len(loaded_b))))
    if module_id in b:
        diffs.append(("worlds", "%s already in before report" % module_id))
    if module_id not in loaded_a:
        diffs.append(("worlds", "%s not loaded after (status %s)" % (module_id, (a.get(module_id) or {}).get("status"))))
    # ② 기존 모듈 보고 항목(load_order 제외)
    for mid in sorted(b):
        if mid not in a:
            diffs.append(("report", "%s missing after" % mid))
            continue
        bb = {k: v for k, v in b[mid].items() if k != "load_order"}
        aa = {k: v for k, v in a[mid].items() if k != "load_order"}
        for k in sorted(set(bb) | set(aa)):
            if bb.get(k) != aa.get(k):
                diffs.append(("report", "%s.%s %s -> %s" % (mid, k, json.dumps(bb.get(k), ensure_ascii=False)[:120],
                                                            json.dumps(aa.get(k), ensure_ascii=False)[:120])))
    # ③ 기존 testcase 결과
    cb = load_cases(before_xml)
    ca = load_cases(after_xml)
    if not cb:
        diffs.append(("empty_before", "before XML has no testcase"))
    for key in sorted(cb):
        if key not in ca:
            diffs.append(("testcase", "%s :: %s %s -> missing" % (key[0], key[1], cb[key])))
        elif ca[key] != cb[key]:
            diffs.append(("testcase", "%s :: %s %s -> %s" % (key[0], key[1], cb[key], ca[key])))
    new_cases = len(set(ca) - set(cb))
    # ④ 작업 트리 상태
    prefix = "modules/%s/" % module_id
    paths = status_paths(status_text)
    inside = [p for p in paths if p.startswith(prefix) or p == prefix.rstrip("/")]
    for p in paths:
        if p not in inside:
            diffs.append(("worktree", p))
    if not inside:
        diffs.append(("worktree", "no change under %s (copy missing?)" % prefix))
    summary = {"worlds_before": len(loaded_b), "worlds_after": len(loaded_a), "modules_compared": len(b),
               "testcases_before": len(cb), "testcases_after": len(ca), "new_cases": new_cases, "status_lines": len(paths)}
    return diffs, summary


def emit(diffs, summary):
    for kind, detail in diffs:
        print("PLUG_REHEARSAL_DIFF %s %s" % (kind, detail))
    print("PLUG_REHEARSAL_SUMMARY " + " ".join("%s=%s" % (k, v) for k, v in summary.items()))
    ok = not diffs
    print("%s %s worlds_before=%d worlds_after=%d diffs=%d" % (MARK, "PASS" if ok else "FAIL", summary["worlds_before"],
                                                              summary["worlds_after"], len(diffs)), flush=True)
    return 0 if ok else 1


def cmd_compare(opts):
    need = ["before_report", "after_report", "status", "module_id"]
    if any(not opts.get(k) for k in need) or not opts.get("before_xml") or not opts.get("after_xml"):
        print("usage: compare --before-report A --after-report B --before-xml X --after-xml Y --status S --module-id ID", file=sys.stderr)
        return 2
    try:
        with open(opts["status"], encoding="utf-8") as f:
            status = f.read()
        diffs, summary = compare(opts["before_report"], opts["after_report"], opts["before_xml"], opts["after_xml"], status,
                                 opts["module_id"])
    except (OSError, ValueError, ET.ParseError) as e:
        print("PLUG_REHEARSAL_DIFF input %s" % e)
        print("%s FAIL worlds_before=0 worlds_after=0 diffs=1" % MARK)
        return 1
    return emit(diffs, summary)


# ------------------------------------------------------------------------------------------------ 실제 리허설
def sh(cmd, log, timeout, env=None, cwd=None):
    """외부 시간 제한(tools/ci/to) 안에서 한 단계 → 종료 코드. 표준 출력·오류는 log 파일에."""
    full = ["/usr/bin/perl", os.path.join(HERE, "to"), str(timeout)] + cmd
    start = time.time()
    with open(log, "w", encoding="utf-8") as lf:
        lf.write("$ %s\n" % " ".join(cmd))
        lf.flush()
        try:
            p = subprocess.run(full, stdin=subprocess.DEVNULL, stdout=lf, stderr=subprocess.STDOUT, env=env, cwd=cwd, timeout=timeout + 30)
            code = p.returncode
        except subprocess.TimeoutExpired:
            code = 124
    print("[rehearsal] %-13s exit=%-4s %7.1f s  rehearsal/%s" % (os.path.basename(log).split(".")[0], code, time.time() - start,
                                                              os.path.basename(log)), flush=True)
    return code


def setup_fail(msg):
    return ("setup", msg)


def rehearse(repo, example, module_id, out, wt, env, before_report, before_xml):
    """작업 트리 단계 R1~R4 → ("diffs", diffs, summary) | ("setup", 이유). 표식은 부르는 쪽이 정리(작업 트리 지움) **뒤에** 찍는다."""
    dst = os.path.join(wt, "modules", module_id)
    if os.path.exists(dst):
        return setup_fail("modules/%s already exists in HEAD" % module_id)
    shutil.copytree(example, dst, copy_function=shutil.copyfile)   # 메타데이터(수정 시각) 없이 — 이번 실행의 파일
    os.makedirs(os.path.join(wt, "build", "rehearsal", "gdunit"), exist_ok=True)
    after_report = os.path.join(out, "after_module_report.json")
    steps = [
        ("R1_pre_import", [sys.executable, "-I", os.path.join(wt, "tools", "ci", "pre_import_check.py"), "--root", wt], TIMEOUTS["pre_import"]),
        ("R2_import", [os.path.join(wt, "tools", "ci", "g"), "--headless", "--path", wt, "--import"], TIMEOUTS["import"]),
        ("R3_modules", ["/bin/bash", os.path.join(wt, "tools", "ci", "check_modules.sh"), "--all", "--profile", "full", "--out", after_report],
         TIMEOUTS["modules"]),
        ("R4_tests", ["/bin/bash", os.path.join(wt, "tools", "ci", "run_tests.sh"), "--report-dir", "res://build/rehearsal/gdunit",
                      "--timeout", str(TIMEOUTS["tests"] - 5)], TIMEOUTS["tests"]),
    ]
    for name, cmd, to in steps:
        c = sh(cmd, os.path.join(out, name + ".log"), to, env=env, cwd=wt)
        if name in ("R1_pre_import", "R2_import") and c != 0:
            return setup_fail("%s exit %s" % (name, c))
    # 후 XML을 실행 폴더로(작업 트리는 지운다) — 이름 그대로(report_<n>/results.xml)
    after_xml_dir = os.path.join(out, "gdunit")
    src_root = os.path.join(wt, "build", "rehearsal", "gdunit")
    for x in xml_files([src_root]):
        dst_x = os.path.join(after_xml_dir, os.path.relpath(x, src_root))
        os.makedirs(os.path.dirname(dst_x), exist_ok=True)
        shutil.copyfile(x, dst_x)
    st = subprocess.run(["git", "-C", wt, "status", "--porcelain", "--untracked-files=all"], capture_output=True, text=True, timeout=120)
    with open(os.path.join(out, "status.txt"), "w", encoding="utf-8") as f:
        f.write(st.stdout)
    if not os.path.exists(after_report):
        return setup_fail("after module report missing (R3_modules)")
    if not xml_files([after_xml_dir]):
        return setup_fail("after GdUnit XML missing (R4_tests)")
    diffs, summary = compare(before_report, after_report, [before_xml], [after_xml_dir], st.stdout, module_id)
    return ("diffs", diffs, summary)


def cmd_run(opts):
    before = os.path.abspath(opts.get("before") or "")
    if not before or not os.path.isdir(before):
        print("usage: run --before <gate run_dir>", file=sys.stderr)
        return 2
    repo = os.path.abspath(opts.get("repo") or os.path.join(HERE, "..", ".."))
    example = os.path.abspath(opts.get("example") or os.path.join(repo, "docs", "module-system", "examples", "sky_garden"))
    module_id = opts.get("module_id") or os.path.basename(example.rstrip("/"))
    out = os.path.abspath(opts.get("out") or os.path.join(before, "rehearsal"))
    phase = str(opts.get("phase") or "0")
    os.makedirs(out, exist_ok=True)
    wt = os.path.join(out, "wt")
    home = os.path.join(out, "home")
    os.makedirs(home, exist_ok=True)
    before_report = os.path.join(before, "module_report.json")
    before_xml = os.path.join(before, "gdunit")
    problems = []
    if not os.path.exists(before_report):
        problems.append("before module_report.json missing")
    if not xml_files([before_xml]):
        problems.append("before gdunit XML missing")
    if problems:
        for p in problems:
            print("PLUG_REHEARSAL_DIFF input %s" % p)
        print("%s FAIL worlds_before=0 worlds_after=0 diffs=%d" % (MARK, len(problems)))
        return 1
    env = dict(os.environ)
    env["BOKO_GODOT_HOME"] = home
    env["BOKO_CI_PHASE"] = phase
    env["GODOT_BIN"] = env.get("GODOT_BIN") or shutil.which("godot") or "/opt/homebrew/bin/godot"
    code = sh(["git", "-C", repo, "worktree", "add", "--detach", wt, "HEAD"], os.path.join(out, "R0_worktree.log"), TIMEOUTS["git"])
    result = setup_fail("git worktree add failed (exit %s)" % code)
    try:
        if code == 0:
            result = rehearse(repo, example, module_id, out, wt, env, before_report, before_xml)
    except (OSError, ValueError, ET.ParseError, subprocess.SubprocessError) as e:
        result = setup_fail("exception %s" % e)
    finally:
        if not opts.get("keep") and code == 0:
            # 자기 작업 트리만 지운다(prune은 하지 않는다 — 다른 작업 트리 기록을 건드리지 않는다)
            sh(["git", "-C", repo, "worktree", "remove", "--force", wt], os.path.join(out, "R9_cleanup.log"), TIMEOUTS["git"])
        if not opts.get("keep"):
            shutil.rmtree(home, ignore_errors=True)
    # 표식은 맨 끝(정리 뒤) — 판정기 PR1은 "표식 = 마지막 줄"을 본다
    if result[0] == "setup":
        print("PLUG_REHEARSAL_DIFF setup %s" % result[1])
        print("%s FAIL worlds_before=0 worlds_after=0 diffs=1" % MARK, flush=True)
        return 1
    return emit(result[1], result[2])


def parse(argv):
    opts = {"before_xml": [], "after_xml": []}
    i = 0
    while i < len(argv):
        k = argv[i]
        if k == "--keep":
            opts["keep"] = True
            i += 1
            continue
        if not k.startswith("--") or i + 1 >= len(argv):
            raise ValueError(k)
        name = k[2:].replace("-", "_")
        if name in ("before_xml", "after_xml"):
            opts[name].append(argv[i + 1])
        else:
            opts[name] = argv[i + 1]
        i += 2
    return opts


def main(argv):
    if len(argv) < 2 or argv[1] not in ("run", "compare"):
        print(__doc__)
        return 2
    try:
        opts = parse(argv[2:])
    except ValueError as e:
        print("usage error near %s" % e, file=sys.stderr)
        return 2
    return cmd_run(opts) if argv[1] == "run" else cmd_compare(opts)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
