"""W2 로보 공장섬 스테이지 JSON 생성 + Python 기준선(P5-C2 — 월드 전용 파일).

    PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py            # 점검만(기준선 out/w2_baseline.json)
    PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --write    # + modules/robo_factory/stages/*.json 다시 쓰기
    PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --check    # 모듈 파일 = 원본(w2_stages.py)인지 대조(다르면 종료 1)

원본 = `w2_stages.py`. 해답 실행 = Phase 0 Python 시뮬레이터 `boko_sim.Runner`(CODING_ENGINE §8 규칙 — 제품 엔진 대조는
`tools/development/content/run_reference_solutions.gd`). 마지막 줄 `W2_BUILD RESULT: PASS|FAIL …`.
"""
import json
import os
import sys

from boko_sim import Runner, stars, validate_program
from build2 import build2
from w2_stages import MOD, STAGES

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
STAGE_DIR = os.path.join(REPO, "modules", MOD, "stages")
TILE = {".": ".", "_": "_", "#": "#", "G": "G", "d": ".", "s": ".", "c": ".", "=": "_",
        "^": ".", ">": ".", "v": ".", "<": "."}
ENT = {"d": "dev", "s": "sw", "c": "coin", "=": "br", "^": "conv", ">": "conv", "v": "conv", "<": "conv"}
CONV_DIR = {"^": "N", ">": "E", "v": "S", "<": "W"}
KIND = {"dev": "device", "sw": "switch", "coin": "coin", "br": "bridge", "conv": "conveyor"}
NEW_BLOCK_KEY = {"repeat_times", "repeat_forever", "nested"}


def entities(st):
    out, cnt = [], {}
    for z, row in enumerate(st["board"]):
        for x, ch in enumerate(row):
            if ch not in ENT:
                continue
            pre = ENT[ch]
            cnt[pre] = cnt.get(pre, 0) + 1
            eid = "%s_%d" % (pre, cnt[pre])
            e = {"id": eid, "type": KIND[pre], "cell": [x, z]}
            if pre == "conv":
                e["params"] = {"dir": CONV_DIR[ch]}
            elif pre == "br":
                e["state"] = "retracted"
                e["params"] = {"orientation": "NS" if st["board"][z - 1:z] and st["board"][z - 1][x] != "_" else "EW"}
            out.append(e)
    for sw, targets in st.get("links", {}).items():
        for e in out:
            if e["id"] == sw:
                e["params"] = {"links": targets}
        for e in out:
            if e["id"] in targets and e["type"] == "conveyor":
                e["state"] = "off"
    return out


def goals(st):
    """원본 튜플 → 목표. 셋째 칸(있을 때만) = 목표 칩 `label_key`(`<MOD>.stage.<loc>.goal.<이름>` — DATA_MODEL §7.5)."""
    out = []
    for g in st["goals"]:
        if g[0] == "activate_all":
            d = {"type": "activate_all", "entity_type": g[1], "state": "on"}
        elif g[0] == "reach":
            d = {"type": "reach", "cell": list(g[1])}
        else:
            raise ValueError(g)
        if len(g) > 2:
            d["label_key"] = "%s.stage.%s.goal.%s" % (MOD, st["loc"], g[2])
        out.append(d)
    return out


def sim_stage(st, par=None):
    """boko_sim이 읽는 꼴(제품 JSON과 같은 필드)."""
    d = {"stage_id": "%s.%s" % (MOD, st["loc"]), "kind": st["kind"],
         "board": {"size": [len(st["board"][0]), len(st["board"])], "tiles": ["".join(TILE[c] for c in r) for r in st["board"]]},
         "entities": entities(st),
         "actor": {"start": {"cell": list(st["start"]), "facing": st["facing"]}, "inventory": {}, "resources": {}},
         "goals": {"mode": "all", "evaluate": st.get("evaluate", "on_program_end"), "list": goals(st)},
         "palette": {"blocks": list(st["palette"]), "max_blocks": st["max_blocks"]},
         "par": par or {"blocks": 1, "commands": None}, "stars": {"two_star_block_slack": 2}}
    return d


def run(st_sim, seq, max_commands):
    prog = build2(seq)
    r = Runner(st_sim, prog, max_commands=max_commands).run()
    return prog, r


def stage_json(st):
    """모듈 스테이지 파일(DATA_MODEL §7) 하나. par = par 해답 실행값, max_commands = max(50, 3 × par.commands)."""
    loc = st["loc"]
    k = "%s.stage.%s" % (MOD, loc)
    base = sim_stage(st)
    _, rp = run(base, st["solutions"][0][1], 1000)
    par = {"blocks": rp["blocks_used"], "commands": rp["commands_executed"]}
    max_cmd = max(50, 3 * par["commands"])
    sim = sim_stage(st, par)
    sols = []
    for sid, seq, note in st["solutions"]:
        prog, r = run(sim, seq, max_cmd)
        exp = {"success": r["success"]}
        if r["success"]:
            exp.update({"stars": stars(sim, r), "blocks_used": r["blocks_used"], "commands_executed": r["commands_executed"]})
        else:
            exp["failure_code"] = r["failure_code"]
        sols.append({"solution_id": sid, "expect": exp, "program": prog, "note": note})
    hints = []
    for i, h in enumerate(st["hints"], 1):
        hd = {"level": i, "text_key": "%s.hint.%d" % (k, i)}
        if "cells" in h:
            hd["highlight_cells"] = h["cells"]
        if "blocks" in h:
            hd["highlight_blocks"] = h["blocks"]
        if "reveal" in h:
            hd["reveal_solution_prefix"] = h["reveal"]
        hints.append(hd)
    d = {
        "format": "boko.stage",
        "schema_version": 1,
        "stage_id": "%s.%s" % (MOD, loc),
        "mission_id": "%s.%s" % (MOD, st["mission"]),
        "kind": st["kind"],
        "title_key": k + ".title",
        "briefing_key": k + ".briefing",
        "success_key": k + ".success",
        "learning": {"objectives": ["%s.%s" % (MOD, o) for o in st["objectives"]],
                     "concepts": ["loops", "problem_solving"] if st["kind"] == "challenge" else ["loops"],
                     "level": st["level"]},
        "board": sim["board"],
        "entities": sim["entities"],
        "actor": sim["actor"],
        "goals": sim["goals"],
        "palette": {"blocks": list(st["palette"]), "max_blocks": st["max_blocks"]},
        "starter_program": None,
        "par": par,
        "stars": {"two_star_block_slack": 2},
        "hints": hints,
        "reference_solutions": sols,
        "unlock": None,
        "execution_limits": {"max_commands": max_cmd},
        "presentation": {"camera_preset": st["camera"], "backdrop_scene": None, "music": None},
        "tutorial": None,
    }
    if st["kind"] == "challenge":
        d["rewards"] = {"first_clear": {"coins": 30, "xp": 50, "items": []}, "per_new_star": {"coins": 10, "xp": 10}}
    if st.get("tutorial"):
        d["tutorial"] = [{"step_id": "t%d" % i, "text_key": "%s.tutorial.%s.%d" % (MOD, loc, i),
                          "highlight": {"ui": ui, "cells": cells}, "advance_on": adv}
                         for i, (ui, cells, adv) in enumerate(st["tutorial"], 1)]
    return d, sim


def lint(st, d, sim):
    """원본 규칙 점검(GAME_DESIGN §5.1·§7.5 · DATA_MODEL §7.8 · CT-T01) — 문제 목록."""
    bad = []
    loc = st["loc"]
    w, dd = d["board"]["size"]
    if not (min(w, dd) >= 3 and max(w, dd) <= 12):
        bad.append("%s board %dx%d (짧은 변 ≥ 3 · 긴 변 ≤ 12)" % (loc, w, dd))
    par = d["par"]
    if st["kind"] != "challenge" and st["max_blocks"] < par["blocks"] + 2:
        bad.append("%s max_blocks %d < par %d + 2 (QD-7)" % (loc, st["max_blocks"], par["blocks"]))
    if st["max_blocks"] < par["blocks"]:
        bad.append("%s max_blocks < par" % loc)
    first = d["reference_solutions"][0]["expect"]
    if not (first["success"] and first.get("stars") == 3):
        bad.append("%s 첫 해답이 ★3 성공이 아님" % loc)
    for h in d["hints"]:
        for b in h.get("highlight_blocks", []):
            if b not in d["palette"]["blocks"]:
                bad.append("%s hint block %s 팔레트 밖" % (loc, b))
        for c in h.get("highlight_cells", []):
            if not (0 <= c[0] < w and 0 <= c[1] < dd):
                bad.append("%s hint cell %s 보드 밖" % (loc, c))
        if h.get("reveal_solution_prefix", 0) > par["blocks"] // 2:
            bad.append("%s reveal %d > floor(par/2)" % (loc, h["reveal_solution_prefix"]))
    for sol in d["reference_solutions"]:
        if validate_program(sim, sol["program"]):
            bad.append("%s %s 프로그램 검증 오류 %s" % (loc, sol["solution_id"], validate_program(sim, sol["program"])))
    # 코인은 par 경로 위에만(GAME_DESIGN §7.5): par 해답 실행에서 모은 코인 = 보드의 코인 전부
    _, rp = run(sim, st["solutions"][0][1], d["execution_limits"]["max_commands"])
    coins = sorted(e["id"] for e in d["entities"] if e["type"] == "coin")
    if sorted(rp["coins"]) != coins:
        bad.append("%s 코인이 par 경로 밖: %s / %s" % (loc, coins, rp["coins"]))
    return bad


def compare(engine_path):
    """제품 엔진 결과(run_reference_solutions.gd --out) ↔ 이 기준선(out/w2_baseline.json) 대조 표. 다르면 종료 1."""
    base = {(r["stage"], r["solution"]): r for r in json.load(open(os.path.join(HERE, "out", "w2_baseline.json"), encoding="utf-8"))}
    eng = {(r["stage"], r["solution"]): r for r in json.load(open(engine_path, encoding="utf-8"))}
    bad = 0
    print("| 스테이지 | 해답 | 기준선 Python (성공·실패 코드·블록·명령·끝 칸·경고) | 제품 엔진 (성공·실패 코드·블록·명령·끝 칸·경고 · ended_by) | 일치 |")
    print("|---|---|---|---|---|")
    for key in sorted(set(base) | set(eng)):
        b, e = base.get(key), eng.get(key)
        if b is None or e is None:
            bad += 1
            print("| %s | `%s` | %s | %s | ❌ 없음 |" % (key[0], key[1], "—" if b is None else "있음", "—" if e is None else "있음"))
            continue
        same = (b["success"] == e["success"] and b["failure"] == e["failure"] and b["blocks"] == e["blocks"]
                and b["commands"] == e["commands"] and b["warnings"] == e["warnings"]
                and (not b["success"] or b["final"] == e.get("final")))
        bad += 0 if same else 1
        fmt = lambda r: "%s · %s · %d · %d · %s · %d" % ("성공" if r["success"] else "실패", r["failure"] or "—", r["blocks"],  # noqa: E731
                                                     r["commands"], r.get("final"), r["warnings"])
        print("| %s | `%s` | %s | %s · %s | %s |" % (key[0], key[1], fmt(b), fmt(e), e.get("ended_by"), "✅" if same else "❌"))
    print("W2_COMPARE rows=%d mismatch=%d" % (len(set(base) | set(eng)), bad))
    return 0 if bad == 0 else 1


def main(argv):
    if "--compare" in argv:
        return compare(argv[argv.index("--compare") + 1])
    write = "--write" in argv
    check = "--check" in argv
    rows, problems = [], []
    for st in STAGES:
        d, sim = stage_json(st)
        problems += lint(st, d, sim)
        for sol in d["reference_solutions"]:
            r = Runner(sim, sol["program"], max_commands=d["execution_limits"]["max_commands"]).run()
            rows.append({"stage": st["loc"], "solution": sol["solution_id"], "success": r["success"],
                         "failure": r["failure_code"], "blocks": r["blocks_used"], "commands": r["commands_executed"],
                         "final": list(r["final_cell"]), "warnings": len(r["warnings"]),
                         "stars": stars(sim, r) if r["success"] else 0})
        text = json.dumps(d, ensure_ascii=False, indent=2) + "\n"
        path = os.path.join(STAGE_DIR, "%s.json" % st["loc"])
        if write:
            os.makedirs(STAGE_DIR, exist_ok=True)
            with open(path, "w", encoding="utf-8") as f:
                f.write(text)
        elif check:
            cur = open(path, encoding="utf-8").read() if os.path.exists(path) else None
            if cur != text:
                problems.append("%s 모듈 파일이 원본과 다름(w2_build.py --write)" % st["loc"])
    os.makedirs(os.path.join(HERE, "out"), exist_ok=True)
    with open(os.path.join(HERE, "out", "w2_baseline.json"), "w", encoding="utf-8") as f:
        json.dump(rows, f, ensure_ascii=False, indent=1)
        f.write("\n")
    for r in rows:
        print("%-4s %-20s ok=%-5s fail=%-14s blocks=%-2d cmds=%-3d stars=%d final=%s warn=%d" % (
            r["stage"], r["solution"], r["success"], r["failure"], r["blocks"], r["commands"], r["stars"], r["final"], r["warnings"]))
    for p in problems:
        print("PROBLEM", p)
    print("W2_BUILD RESULT: %s stages=%d solutions=%d problems=%d" % ("PASS" if not problems else "FAIL", len(STAGES), len(rows), len(problems)))
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
