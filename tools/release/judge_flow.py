#!/usr/bin/env python3
"""릴리스 흐름 점검의 판정(AUTO-P8-01 · AUTO-P8-02 — BUG-0141). run_release_flow.sh가 부른다. 표준 라이브러리만, 실행 = python3 -I.

원칙: **없는 증거는 깨끗한 증거가 아니다.** 판정 줄이 비었거나, 로그가 없거나, 해시가 비었거나, 소켓을 한 번도 제대로 세지 못했으면 떨어진다.
보는 것
  AUTO-P8-01: spctl 거부 + 그 앞에 서명이 온전함(깨진 서명도 "거부"라서) · 다시 켜짐 · 두 번째 실행 막힘 · 게임 사본 해시가 앞뒤로 같음(64자리) ·
              게임 로그에 이름이나 바깥 경로 0 · 표준 출력과 게임 로그의 오류 줄 0(스모크와 같은 규칙 + 끝날 때 객체가 남았다는 줄)
  AUTO-P8-02: 세 실행의 종료 코드 0 · 판정 줄마다 `RESULT: PASS` · 옮긴 폴더의 첫 실행 · 끝낸 스테이지 수 · 소켓 표본(그 프로세스를 정말 본 것만) ≥ 20 · 열린 인터넷 소켓 0
second.stdout.log는 보지 않는다 — 막히는 것이 맞는 실행이라 오류 줄이 나올 수 있다.

사용: python3 -I tools/release/judge_flow.py --flow <묶음>/flow --facts <facts.json>
마지막 줄: `FLOW_JUDGE p1=PASS|FAIL p2=PASS|FAIL errors=<n> leaks=<n> logs=<n> reasons=<…|->`. 종료 0(둘 다 PASS) · 1 · 2(사용법).
"""
import importlib.util
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RUNS = ("plan", "resume", "move")
MIN_SAMPLES = 20
OUTSIDE = ("/Users/", "/Volumes/", "/private/")      # 게임 로그는 이런 경로를 <home> · <volume>으로 바꿔 적는다(BokoLog) — 그대로 나오면 샌 것이다


EXIT_OBJECTS = re.compile(r"(\d+) ObjectDB instances? (?:was|were) leaked at exit")
EXIT_RESOURCES = re.compile(r"(\d+) resources? still in use at exit")


def smoke_error_line():
    spec = importlib.util.spec_from_file_location("boko_judge_smoke", os.path.join(HERE, "judge_smoke.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.ERROR_LINE, mod.ANSI


def lines_of(path):
    """읽은 줄들. 없거나 빈 파일이면 None."""
    try:
        with open(path, encoding="utf-8", errors="replace") as h:
            lines = h.read().splitlines()
    except OSError:
        return None
    return lines if any(line.strip() for line in lines) else None


def judge(flow, f):
    """→ (p1 까닭, p2 까닭, 오류 수, 알려진 결함 줄 수, 샌 줄 수, 읽은 게임 로그 수)"""
    one, two = [], []
    error_line, ansi = smoke_error_line()
    names = [str(n) for n in f.get("names") or [] if len(str(n)) >= 3]
    if not f.get("canary") or f["canary"] not in names:
        one.append("canary_missing")                 # 심어 둔 이름이 없으면 이 검사는 아무것도 보지 못한다
    errors = leaks = logs = 0
    for run in RUNS:
        texts = [os.path.join(flow, run, "stdout.log")]
        if run == "move":
            texts.append(os.path.join(flow, run, "first_open.stdout.log"))
        folder = os.path.join(flow, run)
        game_logs = sorted(n for n in (os.listdir(folder) if os.path.isdir(folder) else []) if re.fullmatch(r"boko(\.\d+)?\.log", n))
        if "boko.log" not in game_logs:
            one.append("game_log_missing:" + run)
        for path in texts + [os.path.join(folder, n) for n in game_logs]:
            lines, name = lines_of(path), os.path.relpath(path, flow)
            if lines is None:
                one.append("log_missing_or_empty:" + name)
                continue
            clean = [ansi.sub("", line) for line in lines]
            bad = [line for line in clean if error_line.search(line) or EXIT_OBJECTS.search(line) or EXIT_RESOURCES.search(line)]
            errors += len(bad)
            if bad:
                one.append("error_lines:%s:%d" % (name, len(bad)))
            if os.path.basename(path).startswith("boko"):
                logs += 1
                out = [line for line in lines if any(n.lower() in line.lower() for n in names) or any(p in line for p in OUTSIDE)]
                leaks += len(out)
                if out:
                    one.append("name_or_path_in_log:%s:%d" % (name, len(out)))
    exits = f.get("exits") or {}
    for run in RUNS:
        if exits.get(run) != 0:
            (two if run != "resume" else one).append("exit:%s:%s" % (run, exits.get(run)))
        if "RESULT: PASS" not in str((f.get("verdicts") or {}).get(run) or ""):
            two.append("verdict:" + run)
    if exits.get("resume") != 0:
        two.append("exit:resume:%s" % exits.get("resume"))
    before, after = str(f.get("hash_before") or ""), str(f.get("hash_after") or "")
    if not re.fullmatch(r"[0-9a-f]{64}", before) or before != after:
        one.append("game_copy_hash")
    if f.get("signature") != 0:
        one.append("signature_broken")
    if "rejected" not in str(f.get("spctl") or ""):
        one.append("gatekeeper_did_not_reject")
    if f.get("second") != "held":
        one.append("second_instance:%s" % f.get("second"))
    if f.get("first") != "started":
        two.append("first_open:%s" % f.get("first"))
    if not isinstance(f.get("stages"), int) or not isinstance(f.get("need"), int) or f["need"] < 1 or f["stages"] < f["need"]:
        two.append("stages:%s/%s" % (f.get("stages"), f.get("need")))
    if not isinstance(f.get("samples"), int) or f["samples"] < MIN_SAMPLES:
        two.append("socket_samples:%s" % f.get("samples"))
    if f.get("sockets") != 0:
        two.append("sockets:%s" % f.get("sockets"))
    return one, two, errors, leaks, logs


def main(argv):
    opts = dict(zip(argv[::2], argv[1::2]))
    if len(argv) != 4 or set(opts) != {"--flow", "--facts"}:
        print(__doc__, file=sys.stderr)
        return 2
    try:
        with open(opts["--facts"], encoding="utf-8") as h:
            facts = json.load(h)
        one, two, errors, leaks, logs = judge(opts["--flow"], facts)
    except (OSError, ValueError, TypeError, AttributeError) as e:
        one, two, errors, leaks, logs = ["facts:%s" % type(e).__name__], ["facts"], 0, 0, 0
    print("FLOW_JUDGE p1=%s p2=%s errors=%d leaks=%d logs=%d reasons=%s" % (
        "FAIL" if one else "PASS", "FAIL" if two else "PASS", errors, leaks, logs, ",".join(one + two).replace(" ", "_") or "-"))
    return 1 if one or two else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
