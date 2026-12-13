#!/usr/bin/env python3
"""AUTO-P4-01 분석기(자동 대리 점검 — MAN-P4-01 객관 몫, Queen D-052·D-073). 표준 라이브러리만, `python3 -I`.

  python3 -I tools/development/auto_playcheck/analyze_p4_flow.py <실행 폴더> [--exit <종료 코드>]

실행 폴더 = p4_main.gd `--out`(events.jsonl · meta.json · shots/) + 런처가 남긴 stdout.log(표준 출력·오류를 함께) · launch.json(exit).
검출기(p4_flow.gd 머리 주석과 같은 번호):
  ① crash      — stdout.log 마지막 `AUTO_P4_01 RESULT:` 줄이 없거나 종료 코드가 0·1이 아님
  ② log_error  — `[BoKo ERROR]` 줄(BokoLog ERROR — ConsoleLogSink 꼴) + `SCRIPT ERROR` 줄(엔진 스크립트 오류)
  ③ stuck      — events.jsonl `finding` detector=stuck(행동 뒤 기대가 상한 안에 오지 않음 · 전환이 끝나지 않음)
  ④ not_found  — finding detector=not_found(없음·숨음·꺼짐·넓이 없음·화면 밖·가림)
  ⑤ blank      — finding detector=blank(그린 그림이 거의 한 색). 그림을 하나도 얻지 못한 실행(headless·그리지 못하는 창) = "판정 안 함"
  ⑥ mismatch   — finding detector=mismatch(값·목적지 — 들어간 스테이지 · 보상 화면에 그려진 별·코인·XP·끈기가 기대와 다름. P4-FT, Queen D-086 RB-13
                 · P5-D: 블록 자리 칩 값 · 월드맵 카드 별·진행 · 끝 화면 별·끝낸 섬)
  ⑦ ux         — finding detector=ux(P5-D — 대본 `ux` 걸음에서 맨 위 화면을 ui_check.gd로 잼: UX-A01 크기 · 넘겨 볼 수 없게 가려진 누를 것 · UX-A02 간격)
판정: 일곱 검출기 모두 0 · 대본 걸음 끝까지 · (그림 판정이 있으면) 화면마다 그림 → PASS. 고장 시험(meta.fault)이면 그 고장의 검출기가
걸렸는지(`fault_caught`)를 함께 적는다 — 고장을 넣었는데 PASS면 검출기 판별력 없음.
출력: <실행 폴더>/summary.json · summary.md, 표준 출력 마지막 줄 `AUTO_P4_01_VERDICT RESULT: PASS|FAIL <검출기=수 …> fault=<f> caught=<yes|no|->`.
(P5-RF) 창 밖 손길 — 판정에 넣지 않는 기록: `external_input`(점검 노드가 먹은 대본 밖 입력 — 사람·다른 창) · `focus`(앱·창 포커스 잃음·되찾음).
  결과(finding)가 난 걸음에 이 둘이 있으면 summary `env_suspect_steps`·summary.md에 "환경 간섭 의심"으로 적는다(창 실행 all_worlds 1/2 실패 —
  포커스가 나갔다 들어오며 들어온 입력이 보상 모달을 닫음, 메모 PHASE5_NOTES_RF).
"""
import json
import os
import re
import sys

DETECTORS = ("crash", "log_error", "stuck", "not_found", "blank", "mismatch", "ux")
FAULT_DETECTOR = {"crash": "crash", "log_error": "log_error", "stuck": "stuck", "not_found": "not_found", "covered": "not_found",
                  "blank": "blank", "wrong_value": "mismatch"}   # p4_flow.gd FAULT_DETECTOR와 같은 표
RESULT_RE = re.compile(r"^AUTO_P4_01 RESULT: (DONE|FAILED)\b(.*)$", re.M)


def read_text(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def read_json(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return None


def read_events(path):
    out = []
    for line in read_text(path).splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            out.append(json.loads(line))
        except ValueError:
            out.append({"type": "unparsable"})
    return out


def analyze(run_dir, exit_code=None):
    stdout = read_text(os.path.join(run_dir, "stdout.log"))
    events = read_events(os.path.join(run_dir, "events.jsonl"))
    meta = read_json(os.path.join(run_dir, "meta.json")) or {}
    launch = read_json(os.path.join(run_dir, "launch.json")) or {}
    if exit_code is None:
        exit_code = launch.get("exit")
    result = RESULT_RE.findall(stdout)
    crashed = (not result) or (exit_code is not None and int(exit_code) not in (0, 1))
    boko_err = [l for l in stdout.splitlines() if "[BoKo ERROR]" in l]
    script_err = [l for l in stdout.splitlines() if "SCRIPT ERROR" in l]
    findings = [e for e in events if e.get("type") == "finding"]
    by = {d: [f for f in findings if f.get("detector") == d] for d in ("stuck", "not_found", "blank", "mismatch", "ux")}
    shots = [e for e in events if e.get("type") == "shot"]
    judged = [s for s in shots if s.get("judged")]
    faults = [e for e in events if e.get("type") == "fault"]
    marks = [e for e in events if e.get("type") == "mark"]
    release = next((e for e in events if e.get("type") == "release_worlds"), None)
    notices = [e for e in events if e.get("type") == "notice"]
    external = [e for e in events if e.get("type") == "external_input"]
    focus = [e for e in events if e.get("type") == "focus"]
    touched = {e.get("step") for e in external + focus}
    env_suspect = sorted({f.get("step") for f in findings if f.get("step") in touched})
    fault = meta.get("fault") or (faults[0].get("fault") if faults else "") or ""
    counts = {"crash": 1 if crashed else 0, "log_error": len(boko_err) + len(script_err), "stuck": len(by["stuck"]),
              "not_found": len(by["not_found"]), "blank": len(by["blank"]), "mismatch": len(by["mismatch"]), "ux": len(by["ux"])}
    steps_total = meta.get("steps_total")
    steps_done = meta.get("steps_done")
    complete = (not crashed) and steps_total is not None and steps_done == steps_total
    picture = "판정 안 함(그림 없음 — headless 또는 창이 그리지 못함)" if not judged else "판정 %d장" % len(judged)
    passed = all(v == 0 for v in counts.values()) and complete
    caught = None
    if fault:
        caught = counts.get(FAULT_DETECTOR.get(fault, ""), 0) > 0
    summary = {"format": "boko.auto_p4_01_summary", "run": os.path.basename(os.path.normpath(run_dir)), "plan": meta.get("plan"),
               "exit": exit_code, "result_line": (result[-1][0] if result else None), "counts": counts,
               "steps": {"done": steps_done, "total": steps_total, "complete": complete},
               "screens": sorted({s.get("screen") for s in shots if s.get("screen")}), "picture": picture,
               "ux_judged": meta.get("ux_judged"), "ux_controls": meta.get("ux_controls"),
               "marks": [{"step": m.get("step"), "mark": m.get("mark")} for m in marks],
               "release_worlds": ({k: release.get(k) for k in ("listed", "found", "unlisted", "missing")} if release else None),
               "notices": {w: len([n for n in notices if n.get("what") == w]) for w in ("badge", "level_banner", "achievement_toast")},
               "external_inputs": meta.get("external_inputs", len([e for e in external if e.get("kind") != "mouse_motion"])),
               "external_moves": meta.get("external_moves", len([e for e in external if e.get("kind") == "mouse_motion"])),
               "focus_changes": len(focus),
               "outside_events": [{k: e.get(k) for k in ("type", "step", "what", "kind", "key", "button", "pressed", "screen") if k in e}
                                  for e in (external + focus)[:40]],
               "env_suspect_steps": env_suspect,
               "pictures": [{"screen": s.get("screen"), "file": s.get("file"), "lum_range": s.get("lum_range")} for s in judged],
               "findings": findings, "boko_error_lines": boko_err[:20], "script_error_lines": script_err[:20],
               "fault": fault or None, "fault_caught": caught, "verdict": "PASS" if passed else "FAIL",
               "human_pending": "MAN-P4-01 사람 몫(작성자 아닌 사람 · 기준 해답을 보지 않고 · 헷갈린 곳 · 재미) — 사람 확인 대기(D-073)"}
    with open(os.path.join(run_dir, "summary.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, ensure_ascii=False, indent=1)
    lines = ["# AUTO-P4-01 실행 요약 — %s" % summary["run"], "",
             "| 검출기 | 수 | 근거 |", "|---|---|---|",
             "| ① 크래시 | %d | 결과 줄 %s · 종료 코드 %s |" % (counts["crash"], summary["result_line"] or "없음", exit_code),
             "| ② BokoLog ERROR | %d | `[BoKo ERROR]` %d · `SCRIPT ERROR` %d |" % (counts["log_error"], len(boko_err), len(script_err)),
             "| ③ 전환 막힘 | %d | %s |" % (counts["stuck"], "; ".join("%s → %s" % (f.get("step"), f.get("want")) for f in by["stuck"]) or "—"),
             "| ④ 누를 것 못 찾음 | %d | %s |" % (counts["not_found"], "; ".join("%s %s(%s)" % (f.get("step"), f.get("target"), f.get("reason"))
                                                                         for f in by["not_found"]) or "—"),
             "| ⑤ 빈 그림 | %d | %s |" % (counts["blank"], picture),
             "| ⑥ 값·목적지 | %d | %s |" % (counts["mismatch"], "; ".join("%s %s want=%s got=%s%s" % (f.get("step"), f.get("check"), f.get("want"),
                                                                          f.get("got"), (" (맨 위 %s)" % f["screen"]) if f.get("screen") else "")
                                                                for f in by["mismatch"]) or "—"),
             "| ⑦ 화면 규칙 | %d | 잰 상태 %s · 누를 것 %s%s |" % (counts["ux"], summary["ux_judged"], summary["ux_controls"],
                                                       "".join(" · %s" % f.get("problem") for f in by["ux"][:5])), "",
             "- 걸음: %s / %s · 화면: %s" % (steps_done, steps_total, ", ".join(summary["screens"]) or "—"),
             "- 대본 표시(mark — 판정 아님): %d%s" % (len(marks), "".join("\n  - `%s` %s" % (m.get("step"), m.get("mark")) for m in marks[:20])),
             "- (P6-D) 월드 열거(데이터) vs 출시 월드 표: %s" % (("데이터 %s · 표에 없는 월드(경고) %s · 없는 출시 월드(경고) %s" % (
                 ",".join(release.get("found") or []), ",".join(release.get("unlisted") or []) or "0", ",".join(release.get("missing") or []) or "0"))
                 if release else "표 없음(런처 밖 실행)"),
             "- (P6-D) 그려진 알림: 보상 배지 %d · 레벨 업 배너 %d · 업적 토스트 %d" % (summary["notices"]["badge"], summary["notices"]["level_banner"],
                                                                     summary["notices"]["achievement_toast"]),
             "- 창 밖 손길(판정 아님 — 대본 밖 입력은 점검 노드가 막음): 입력 %s · 마우스 움직임 %s · 포커스 변화 %d%s%s" % (
                 summary["external_inputs"], summary["external_moves"], len(focus),
                 "".join("\n  - `%s` %s %s" % (e.get("step"), e.get("type"), e.get("what") or e.get("kind") or "") for e in (external + focus)[:10]),
                 ("\n  - **결과가 난 걸음에 포커스 변화·대본 밖 입력 — 환경 간섭 의심**: %s" % ", ".join("`%s`" % x for x in env_suspect))
                 if env_suspect else ""),
             "- 판정: **%s**%s" % (summary["verdict"], (" · 고장 `%s` → %s" % (fault, "잡힘" if caught else "**못 잡음**")) if fault else ""),
             "- %s" % summary["human_pending"], ""]
    with open(os.path.join(run_dir, "summary.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    return summary


def main(argv):
    if len(argv) < 2:
        print("usage: analyze_p4_flow.py <run dir> [--exit <code>]", file=sys.stderr)
        return 2
    exit_code = None
    if "--exit" in argv:
        exit_code = int(argv[argv.index("--exit") + 1])
    s = analyze(argv[1], exit_code)
    print("AUTO_P4_01_VERDICT RESULT: %s %s fault=%s caught=%s" % (
        s["verdict"], " ".join("%s=%d" % (d, s["counts"][d]) for d in DETECTORS), s["fault"] or "none",
        "-" if s["fault_caught"] is None else ("yes" if s["fault_caught"] else "no")))
    return 0 if s["verdict"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
