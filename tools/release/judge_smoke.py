#!/usr/bin/env python3
"""릴리스 스모크 한 번의 로그 판정(TEST_PLAN 6.2절 REQ-PROC-182 ⓐ — P8-P). smoke_release.sh가 부른다. 표준 라이브러리만, 실행 = python3 -I.

보는 것(하나라도 어긋나면 FAIL): 종료 코드 0 · 엔진 판 줄 · 조립 줄(release 프로필 · 잠금 얻음 · 부팅 오류 0) · 모듈 줄(적재 = 기대 수 · 격리 0 · 꺼짐 0) ·
부팅 끝 줄 정확히 1 · 모듈 보고서의 모듈이 모두 loaded · 표준 출력과 게임 로그의 **오류 줄 0**(허용 목록 없음). --probe면 하네스 줄(엔진 안에서 본 상태 ·
정상 종료), --windowed면 실제 그림 장치 줄. 로그 파일이 없으면 통과가 아니다.

사용: python3 -I tools/release/judge_smoke.py --label <이름> --exit <코드> --stdout <파일> --log <boko.log> --report <module_report.json> --modules <n>
        [--probe] [--windowed]
마지막 줄: `SMOKE_RUN <이름> PASS|FAIL loaded=<n> quarantined=<n> errors=<n> warnings=<n> reasons=<…|->`. 종료 0 · 1 · 2.
"""
import json
import re
import sys

ENGINE = "Godot Engine v4.7.2.stable.official"
ERROR_LINE = re.compile(r"ERROR|CRITICAL|Parse Error|Program crashed|handle_crash|\bSIG(SEGV|ABRT|BUS|ILL)\b")
WARN_LINE = re.compile(r"\bWARN(ING)?\b")
ANSI = re.compile(r"\x1b\[[0-9;]*m")


def data_of(lines, mark):
    """게임 로그에서 mark가 든 줄들의 data JSON 목록(못 읽으면 None)."""
    out = []
    for line in lines:
        if mark in line:
            at = line.find("{", line.find(mark))
            try:
                out.append(json.loads(line[at:]) if at >= 0 else None)
            except ValueError:
                out.append(None)
    return out


def judge(o):
    reasons, texts = [], {}
    for key in ("stdout", "log"):
        try:
            with open(o[key], encoding="utf-8", errors="replace") as h:
                texts[key] = ANSI.sub("", h.read()).splitlines()
        except OSError:
            texts[key] = []
        if not texts[key]:
            reasons.append(key + "_missing")
    if o["exit"] != "0":
        reasons.append("exit_" + o["exit"])
    if not any(line.startswith(ENGINE) for line in texts["stdout"]):
        reasons.append("engine_line")
    built = data_of(texts["log"], " boot services assembled ")
    if len(built) != 1 or not built[0] or built[0].get("profile") != "release" or built[0].get("boot_errors") != 0 or built[0].get("lock") != "acquired":
        reasons.append("assembled_line")
    want = int(o["modules"])
    found = data_of(texts["log"], " module modules discovered ")
    loaded, quarantined = -1, -1
    if len(found) == 1 and found[0]:
        loaded, quarantined = found[0].get("loaded", -1), found[0].get("quarantined", -1)
        if found[0].get("disabled_dependency") != 0:
            reasons.append("disabled_dependency")
    else:
        reasons.append("modules_line")
    if loaded != want or want < 1:
        reasons.append("loaded_%s_of_%d" % (loaded, want))
    if quarantined != 0:
        reasons.append("quarantined_%s" % quarantined)
    if len(data_of(texts["log"], " boot boot finished ")) != 1:
        reasons.append("boot_finished_line")
    try:
        with open(o["report"], encoding="utf-8") as h:
            modules = json.load(h).get("modules") or []
        if len({m.get("module_id") for m in modules}) != want or any(m.get("status") != "loaded" for m in modules):
            reasons.append("module_report")
    except (OSError, ValueError, AttributeError):
        reasons.append("module_report_missing")
    errors = sum(1 for key in texts for line in texts[key] if ERROR_LINE.search(line))
    warnings = sum(1 for line in texts["log"] if WARN_LINE.search(line))
    if errors:
        reasons.append("error_lines")
    if o.get("probe"):
        rows = [line for line in texts["stdout"] if line.startswith("RELEASE_SMOKE_PROBE ")]
        if rows != ["RELEASE_SMOKE_PROBE outcome=started state=MAIN_MENU debug=false active=%d total=%d" % (want, want)]:
            reasons.append("probe_line")
        if not data_of(texts["log"], " boot window close requested "):
            reasons.append("close_line")
    if o.get("windowed") and not any(re.match(r"OpenGL API \d", line) for line in texts["stdout"]):
        reasons.append("no_real_renderer")
    return reasons, loaded, quarantined, errors, warnings


def main(argv):
    o, args = {}, argv[1:]
    while args:
        a = args.pop(0)
        if a in ("--probe", "--windowed"):
            o[a[2:]] = True
        elif a in ("--label", "--exit", "--stdout", "--log", "--report", "--modules") and args:
            o[a[2:]] = args.pop(0)
        else:
            break
    if args or not {"label", "exit", "stdout", "log", "report", "modules"} <= set(o) or not o["modules"].isdigit():
        print("usage: judge_smoke.py --label L --exit N --stdout F --log F --report F --modules N [--probe] [--windowed]", file=sys.stderr)
        return 2
    reasons, loaded, quarantined, errors, warnings = judge(o)
    print("SMOKE_RUN %s %s loaded=%s quarantined=%s errors=%d warnings=%d reasons=%s" % (
        o["label"], "FAIL" if reasons else "PASS", loaded, quarantined, errors, warnings, ",".join(reasons) or "-"))
    return 1 if reasons else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
