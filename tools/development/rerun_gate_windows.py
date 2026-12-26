#!/usr/bin/env python3
"""게이트의 **창 단계만**(W1 · W2) 다시 돌린다 — 도는 동안 모니터 구성이 바뀌어 창 결과를 증거로 쓰지 못할 때(run_windowed_gate.sh 종료 7 — Queen D-204 · D-210).

창 없는 단계는 모니터와 무관하므로 앞 실행의 결과를 그대로 쓴다. 앞 실행은 고치지 않고 `<run_id>-windows<n>`이라는 **사본**에
W1 · W2를 ci_pipeline.py와 같은 명령 · 같은 시간 한도로 새로 돌린 뒤 C7 · C8 · 판정(judge_ci.py)을 다시 한다. 사본의 run.json에 `window_rerun_of`가 남는다.
불합격을 통과로 바꾸는 길이 되지 않게: 앞 실행의 판정이 PASS가 아니거나, 커밋이 다르거나, 트리가 깨끗하지 않으면 돌리지 않는다(종료 4).

실행: caffeinate -dimsu python3 -I tools/development/rerun_gate_windows.py <run_id> --monitor <W>x<H> [--displays <1-4>]
  모니터는 run_windowed_gate.sh와 같은 뜻으로 선언하고, 앞뒤로 같은 확인(--preflight)과 gate_displays.py를 거친다.
마지막 줄: `WINDOW_RERUN RESULT: PASS|FAIL run_id=… of=… displays=as_declared|changed` — 종료 0 = PASS이고 모니터가 선언대로 · 1 = 아님 · 2 = 사용법 · 4 = 돌릴 수 없는 실행 · 5 = 준비 안 됨
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
CI = os.path.join(REPO, "tools", "ci")
OLD_LOGS = ("home", "gdunit_wnd", "w2", "verdict.json", "summary.md", "W1_*", "W2_*", "C7_*", "C8_*", "C9_*")


def git(*args):
    return subprocess.run(["git", "-C", REPO] + list(args), capture_output=True, text=True).stdout.strip()


def load(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def utc(epoch):
    return time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(epoch))


def ready(monitor, displays, phase):
    cmd = ["/bin/bash", os.path.join(HERE, "run_windowed_gate.sh"), "--phase", phase, "--monitor", monitor, "--displays", displays, "--preflight"]
    p = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True, errors="replace")
    print((p.stdout.strip().split("\n") or [""])[-1], flush=True)
    return p.returncode == 0


def main(argv):
    opts = {"--monitor": "", "--displays": "1"}
    ids = []
    i = 1
    while i < len(argv):
        if argv[i] in opts and i + 1 < len(argv):
            opts[argv[i]] = argv[i + 1]
            i += 2
        else:
            ids.append(argv[i])
            i += 1
    if len(ids) != 1 or not re.fullmatch(r"[0-9A-Za-z-]+", ids[0]) or not re.fullmatch(r"\d+x\d+", opts["--monitor"]) or opts["--displays"] not in ("1", "2", "3", "4"):
        print("usage: rerun_gate_windows.py <run_id> --monitor <W>x<H> [--displays <1-4>]", file=sys.stderr)
        return 2
    old = ids[0]
    src = os.path.join(REPO, "build", "ci", old)
    run, verdict = load(os.path.join(src, "run.json")), load(os.path.join(src, "verdict.json"))
    why = ""
    if verdict.get("result") != "PASS":
        why = "verdict=%s (only a run that passed can have its windows measured again)" % verdict.get("result", "missing")
    elif not (run.get("windowed") and run.get("w2")):
        why = "not a windowed gate run"
    elif run.get("commit") != git("rev-parse", "HEAD") or run.get("dirty") or git("status", "--porcelain"):
        why = "the run and the working tree are not the same clean commit"
    if why:
        print("WINDOW_RERUN RESULT: REFUSED of=%s reason=%s" % (old, why))
        return 4
    phase = str(run["phase"])
    if not ready(opts["--monitor"], opts["--displays"], phase):
        return 5
    n = 2
    while os.path.exists("%s-windows%d" % (src, n)):
        n += 1
    new = "%s-windows%d" % (old, n)
    dst = os.path.join(REPO, "build", "ci", new)
    shutil.copytree(src, dst, ignore=shutil.ignore_patterns(*OLD_LOGS), symlinks=True)
    for d in ("home", "gdunit_wnd", "w2"):
        os.makedirs(os.path.join(dst, d))
    sys.dont_write_bytecode = True
    sys.path.insert(0, CI)
    from ci_pipeline import TIMEOUTS
    env = dict(os.environ, BOKO_GODOT_HOME=os.path.join(dst, "home"), BOKO_CI_PHASE=phase, GODOT_BIN=os.environ.get("GODOT_BIN") or shutil.which("godot") or "/opt/homebrew/bin/godot")
    py = [sys.executable, "-I"]
    again = {}
    for sid, name, cmd in [
        ("W1", "gdunit_wnd", ["/bin/bash", os.path.join(CI, "run_tests.sh"), "--windowed", "--report-dir", "res://build/ci/%s/gdunit_wnd" % new, "--timeout", str(TIMEOUTS["W1"] - 5)]),
        ("W2", "ui_w2", ["/bin/bash", os.path.join(HERE, "ui_w2.sh"), "--out", os.path.join(dst, "w2"), "--timeout", "300"]),
        ("C7", "solvability", py + [os.path.join(CI, "check_solvability.py"), dst, "--repo", REPO]),
        ("C8", "required_tests", py + [os.path.join(CI, "check_required_tests.py"), dst, "--phase", phase, "--repo", REPO]),
    ]:
        log = "logs/%s_%s.log" % (sid, name)
        start = time.time()
        with open(os.path.join(dst, log), "w", encoding="utf-8") as f:
            code = subprocess.run(["/usr/bin/perl", os.path.join(CI, "to"), str(TIMEOUTS[sid])] + cmd, stdin=subprocess.DEVNULL, stdout=f, stderr=subprocess.STDOUT, cwd=REPO, env=env).returncode
        end = time.time()
        again[sid] = {"id": sid, "name": name, "cmd": cmd, "exit": code, "start_epoch": start, "end_epoch": end, "duration_ms": int((end - start) * 1000),
                      "timeout_s": TIMEOUTS[sid], "log": log, "skipped": False}
        print("[windows] %s exit=%s %d ms" % (sid, code, again[sid]["duration_ms"]), flush=True)
    run["stages"] = [again.get(s["id"], s) for s in run["stages"]]
    run.update(run_id=new, window_rerun_of=old, window_rerun_start_utc=utc(again["W1"]["start_epoch"]), end_epoch=time.time(), end_utc=utc(time.time()),
               dirty=git("status", "--porcelain") != "")
    with open(os.path.join(dst, "run.json"), "w", encoding="utf-8") as f:
        json.dump(run, f, ensure_ascii=False, indent=1)
    subprocess.run(py + [os.path.join(CI, "judge_ci.py"), dst], stdin=subprocess.DEVNULL)
    same = ready(opts["--monitor"], opts["--displays"], phase)
    w, h = opts["--monitor"].split("x")
    same = subprocess.run(py + [os.path.join(HERE, "gate_displays.py"), dst, w, h]).returncode == 0 and same
    result = load(os.path.join(dst, "verdict.json")).get("result", "FAIL")
    print("WINDOW_RERUN RESULT: %s run_id=%s of=%s displays=%s" % (result, new, old, "as_declared" if same else "changed"), flush=True)
    return 0 if result == "PASS" and same else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
