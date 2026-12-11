#!/usr/bin/env python3
"""스케치 → 스테이지 JSON(P5-T 콘텐츠 도구 — 콘텐츠 작업자 C2·C3·C4 공용, 게이트 판정 도구가 아니다).

월드 파일(docs/game-design/worlds/<id>.md 4절)의 **보드 스케치 글자 격자**와 의도 해답(DSL)을 적은 스케치 JSON 하나에서
DATA_MODEL 7절 형식의 `modules/<id>/stages/<local>.json`을 만든다. 판정 규칙은 다시 만들지 않는다 — 만든 파일의 확인은
제품 엔진 도구(run_reference_solutions.gd · search_programs.gd)와 모듈 검증 CLI(check_modules.sh --module)가 한다.

실행: python3 -I tools/development/content/sketch_to_stage.py <sketch.json> --out <stages 폴더> [--only s01,s02] [--check]
  --check = 파일을 쓰지 않고 만들 결과만 점검(같은 결과가 이미 있으면 "same", 다르면 "differs").
  끝 줄: `SKETCH_TO_STAGE RESULT: PASS|FAIL stages=<n> written=<w> problems=<p>` → 종료 0 | 1(사용법 오류 2).

스케치 JSON = {"module_id": "<id>", "stages": [<스테이지 스케치>, ...]}. 스테이지 스케치 키(굵게 = 필수):
  **local_id**("s01") · mission("m01" — 앞에 모듈 id를 붙인다) · kind(normal·tutorial·challenge, 기본 normal)
  **objectives**(["obj_repeat"] — 앞에 모듈 id) · **concepts**(["loops"]) · **level**(1~5)
  **board**(글자 행 — 아래 글자표) · heights(숫자 행, 같은 모양) · start({"cell":[x,z],"facing":"E"} — 글자 ^>v<가 없을 때)
  entity_overrides({"<만든 id>": {"state": …, "params": {…}}} — 글자로 만든 엔티티에 덮어씀) · entities_extra(엔티티 그대로 덧붙임)
  inventory · resources · resource_rules · **goals**(DATA_MODEL 7.5 목록 그대로) · evaluate(기본 on_program_end)
  **palette**(블록 id 목록) · max_blocks · block_limits · input_limits · preset_variables · max_functions · max_variables
  starter_program({"main": DSL, "functions": [[fid, DSL]], "variables": [...], "locked": true}) · par({"blocks","commands"} — 없으면
  solution_id "par" 해답의 expect에서) · stars(기본 {"two_star_block_slack": 2}) · **hints**(1~3개 — text_key는 자동)
  **solutions**([{"id","main": DSL,"functions": [[fid, DSL]],"variables": ["v1"],"expect": {…},"note": ""}]) · success(false면 success_key 없음)
  그대로 옮기는 선택 필드: presentation · execution_limits · rewards · unlock · tutorial · solve_together(npc_id에 "."가 없으면 모듈 id를 붙임)
글자표(월드 파일 보드 스케치 범례와 같다): `.` 땅 · `_` 빈칸(떨어짐) · `~` 물 · `#` 벽 · `G` 도착 타일 · `^ > v <` 보코 시작(땅, 북·동·남·서) ·
  `*` 보석 · `c` 코인 · `k` 열쇠 · `p` 소포 · `f` 연료 전지 · `d` 장치 · `s` 스위치 · `D` 문 · `N` NPC · `o` 장애물 ·
  `→ ↑ ← ↓` 컨베이어(방향 = params.dir) · `=` 다리(빈칸 위, 접힘) · `t` 구름 발판(빈칸 위)
  엔티티 id = `<type>_<n>`(행 = z 오름차순, 칸 = x 오름차순으로 센 순번 — 덮어쓰기·links가 이 이름을 쓴다).
DSL(docs/game-design/worlds/sim/build2.py와 같은 꼴 — JSON 배열): ["fwd", 2] · ["back"] · ["left"] · ["right"] · ["jump"] · ["wait"] ·
  ["interact"] · ["repeat", 4, [...]] · ["forever", [...]] · ["until", 조건, [...]] · ["if", 조건, [...]] · ["ifelse", 조건, [...], [...]] ·
  ["call", "f1"] · ["set", "v1", 식] · ["change", "v1", 식] / 조건·식 = 정수 · ["var","v1"] · ["blocked"] · ["item"] · ["goal"] ·
  ["add"|"sub"|"mul"|"lt"|"eq"|"gt"|"and"|"or", a, b] · ["not", e]. 숫자 칸(steps·count)에 식을 넣어도 된다.
"""
import json
import os
import sys

TILE = {".": "ground", "_": "void", "~": "water", "#": "wall", "G": "goal"}
START = {"^": "N", ">": "E", "v": "S", "<": "W"}
ENTITY = {"*": "gem", "c": "coin", "k": "key", "p": "package", "f": "fuel_cell", "d": "device", "s": "switch", "D": "door",
          "N": "npc", "o": "obstacle", "→": "conveyor", "↑": "conveyor", "←": "conveyor", "↓": "conveyor",
          "=": "bridge", "t": "timed_platform"}
CONVEYOR_DIR = {"→": "E", "↑": "N", "←": "W", "↓": "S"}
ON_VOID = {"=", "t"}
TILE_CHAR = {"ground": ".", "void": "_", "water": "~", "wall": "#", "goal": "G"}
PASS_THROUGH = ("presentation", "execution_limits", "rewards", "unlock", "tutorial", "resource_rules")
BIN = {"add": "op_add", "sub": "op_subtract", "mul": "op_multiply", "lt": "compare_less", "eq": "compare_equal",
       "gt": "compare_greater", "and": "logic_and", "or": "logic_or"}
SIMPLE = {"left": "turn_left", "right": "turn_right", "jump": "jump", "wait": "wait", "interact": "interact"}


class SketchError(Exception):
    pass


class ProgramBuilder:
    """build2 꼴 DSL → boko.program(DATA_MODEL 5절). node_id = n1부터 앞순서(함수 정의 먼저, 그다음 main)."""

    def __init__(self):
        self.seq = 0

    def nid(self):
        self.seq += 1
        return "n%d" % self.seq

    def expr(self, e):
        if isinstance(e, bool) or not isinstance(e, (int, list)):
            raise SketchError("bad expression %r" % (e,))
        if isinstance(e, int):
            return {"node_id": self.nid(), "block_id": "value_number", "params": {"value": e}}
        if not e:
            raise SketchError("empty expression")
        op = e[0]
        if op == "var":
            return {"node_id": self.nid(), "block_id": "value_variable", "params": {"variable_id": e[1]}}
        if op in ("blocked", "item", "goal"):
            return {"node_id": self.nid(), "block_id": "sense_" + op}
        if op in BIN:
            n = {"node_id": self.nid(), "block_id": BIN[op]}
            n["left"] = self.expr(e[1])
            n["right"] = self.expr(e[2])
            return n
        if op == "not":
            n = {"node_id": self.nid(), "block_id": "logic_not"}
            n["operand"] = self.expr(e[1])
            return n
        raise SketchError("unknown expression op %r" % (op,))

    def lit_or_expr(self, v):
        return v if isinstance(v, int) and not isinstance(v, bool) else self.expr(v)

    def stmt(self, item):
        if not isinstance(item, list) or not item:
            raise SketchError("bad statement %r" % (item,))
        op = item[0]
        if op in SIMPLE:
            return {"node_id": self.nid(), "block_id": SIMPLE[op]}
        if op in ("fwd", "back"):
            n = {"node_id": self.nid(), "block_id": "move_forward" if op == "fwd" else "move_backward"}
            n["params"] = {"steps": self.lit_or_expr(item[1]) if len(item) > 1 else 1}
            return n
        if op == "repeat":
            n = {"node_id": self.nid(), "block_id": "repeat_times"}
            n["params"] = {"count": self.lit_or_expr(item[1])}
            n["body"] = self.stmts(item[2])
            return n
        if op == "forever":
            n = {"node_id": self.nid(), "block_id": "repeat_forever"}
            n["body"] = self.stmts(item[1])
            return n
        if op in ("until", "if"):
            n = {"node_id": self.nid(), "block_id": "repeat_until" if op == "until" else "if"}
            n["condition"] = self.expr(item[1])
            n["body" if op == "until" else "then"] = self.stmts(item[2])
            return n
        if op == "ifelse":
            n = {"node_id": self.nid(), "block_id": "if_else"}
            n["condition"] = self.expr(item[1])
            n["then"] = self.stmts(item[2])
            n["else"] = self.stmts(item[3])
            return n
        if op == "call":
            return {"node_id": self.nid(), "block_id": "function_call", "params": {"function_id": item[1]}}
        if op in ("set", "change"):
            n = {"node_id": self.nid(), "block_id": "variable_set" if op == "set" else "variable_change",
                 "params": {"variable_id": item[1]}}
            n["value"] = self.expr(item[2])
            return n
        raise SketchError("unknown statement op %r" % (op,))

    def stmts(self, seq):
        if not isinstance(seq, list):
            raise SketchError("statement list expected, got %r" % (seq,))
        return [self.stmt(x) for x in seq]

    def program(self, main, functions=None, variables=None, locked=False):
        funcs = []
        for entry in functions or []:
            fid, body = entry[0], entry[1]
            fd = {"node_id": self.nid(), "block_id": "function_define", "params": {"function_id": fid}}
            if len(entry) > 2 and isinstance(entry[2], dict):
                fd["params"].update(entry[2])
            fd["body"] = self.stmts(body)
            if locked:
                fd["locked"] = True
            funcs.append(fd)
        main_nodes = self.stmts(main)
        if locked:
            for n in main_nodes:
                n["locked"] = True
        decls = []
        for v in variables or []:
            decls.append(v if isinstance(v, dict) else {"variable_id": v, "initial": 0})
        return {"format": "boko.program", "schema_version": 1, "next_node_seq": self.seq + 1, "variables": decls,
                "functions": funcs, "main": main_nodes}


def ns(module_id, local):
    return local if "." in local else "%s.%s" % (module_id, local)


def board_and_entities(module_id, sk):
    rows = sk.get("board")
    if not isinstance(rows, list) or not rows or not all(isinstance(r, str) for r in rows):
        raise SketchError("board must be a non-empty list of strings")
    width = len(rows[0])
    if any(len(r) != width for r in rows):
        raise SketchError("board rows differ in length")
    tiles, ents, counts, start = [], [], {}, None
    for z, row in enumerate(rows):
        out = ""
        for x, ch in enumerate(row):
            if ch in TILE:
                out += ch
            elif ch in START:
                if start is not None:
                    raise SketchError("two start glyphs (%s and %s)" % (start["cell"], [x, z]))
                start = {"cell": [x, z], "facing": START[ch]}
                out += "."
            elif ch in ENTITY:
                etype = ENTITY[ch]
                counts[etype] = counts.get(etype, 0) + 1
                ent = {"id": "%s_%d" % (etype, counts[etype]), "type": etype, "cell": [x, z]}
                if ch in CONVEYOR_DIR:
                    ent["params"] = {"dir": CONVEYOR_DIR[ch]}
                ents.append(ent)
                out += "_" if ch in ON_VOID else "."
            else:
                raise SketchError("unknown glyph %r at [%d, %d]" % (ch, x, z))
        tiles.append(out)
    if "start" in sk:
        start = sk["start"]
    if start is None:
        raise SketchError("no start (glyph ^>v< or \"start\")")
    overrides = sk.get("entity_overrides", {})
    by_id = {e["id"]: e for e in ents}
    for eid, ov in sorted(overrides.items()):
        if eid not in by_id:
            raise SketchError("entity_overrides: no entity %r (made: %s)" % (eid, sorted(by_id)))
        for k, v in ov.items():
            if k == "params":
                by_id[eid].setdefault("params", {}).update(v)
            else:
                by_id[eid][k] = v
    for e in ents:
        p = e.get("params", {})
        if e["type"] == "npc" and isinstance(p.get("npc_id"), str) and p["npc_id"]:
            p["npc_id"] = ns(module_id, p["npc_id"])
    ents += sk.get("entities_extra", [])
    board = {"size": [width, len(rows)], "tiles": tiles}
    if "heights" in sk and sk["heights"] is not None:
        h = sk["heights"]
        if len(h) != len(rows) or any(len(r) != width or not r.isdigit() for r in h):
            raise SketchError("heights must match the board shape (digits only)")
        board["heights"] = h
    return board, ents, start


def build_stage(module_id, sk):
    local = sk.get("local_id")
    if not isinstance(local, str) or not local:
        raise SketchError("local_id missing")
    sid = "%s.%s" % (module_id, local)
    key = "%s.stage.%s" % (module_id, local)
    board, ents, start = board_and_entities(module_id, sk)
    st = {"format": "boko.stage", "schema_version": 1, "stage_id": sid}
    if sk.get("mission"):
        st["mission_id"] = ns(module_id, sk["mission"])
    st["kind"] = sk.get("kind", "normal")
    st["title_key"] = key + ".title"
    st["briefing_key"] = key + ".briefing"
    if sk.get("success", True):
        st["success_key"] = key + ".success"
    for f in ("objectives", "concepts", "level"):
        if f not in sk:
            raise SketchError("%s missing" % f)
    st["learning"] = {"objectives": [ns(module_id, o) for o in sk["objectives"]], "concepts": sk["concepts"], "level": sk["level"]}
    st["board"] = board
    st["entities"] = ents
    st["actor"] = {"start": start, "inventory": sk.get("inventory", {}), "resources": sk.get("resources", {})}
    if "goals" not in sk or not sk["goals"]:
        raise SketchError("goals missing")
    st["goals"] = {"mode": sk.get("goal_mode", "all"), "evaluate": sk.get("evaluate", "on_program_end"), "list": sk["goals"]}
    if "palette" not in sk:
        raise SketchError("palette missing")
    pal = {"blocks": sk["palette"]}
    for f in ("max_blocks", "block_limits", "input_limits", "max_functions", "max_variables", "preset_variables"):
        if sk.get(f) is not None:
            pal[f] = sk[f]
    st["palette"] = pal
    sp = sk.get("starter_program")
    if sp:
        st["starter_program"] = ProgramBuilder().program(sp.get("main", []), sp.get("functions"), sp.get("variables"),
                                                         bool(sp.get("locked", True)))
    else:
        st["starter_program"] = None
    sols = sk.get("solutions")
    if not isinstance(sols, list) or not sols:
        raise SketchError("solutions missing")
    refs = []
    for s in sols:
        if "id" not in s or "main" not in s or "expect" not in s:
            raise SketchError("solution needs id · main · expect")
        prog = ProgramBuilder().program(s["main"], s.get("functions"), s.get("variables"), False)
        refs.append({"solution_id": s["id"], "expect": s["expect"], "program": prog, "note": s.get("note", "")})
    par = sk.get("par")
    if par is None:
        par_sol = next((s for s in sols if s["id"] == "par"), None)
        if par_sol is None or "blocks_used" not in par_sol["expect"]:
            raise SketchError("par missing and no 'par' solution with expect.blocks_used")
        par = {"blocks": par_sol["expect"]["blocks_used"], "commands": par_sol["expect"].get("commands_executed")}
    st["par"] = par
    st["stars"] = sk.get("stars", {"two_star_block_slack": 2})
    hints = sk.get("hints")
    if not isinstance(hints, list) or not 1 <= len(hints) <= 3:
        raise SketchError("hints must have 1..3 entries")
    out_hints = []
    for h in hints:
        hh = {"level": h["level"], "text_key": "%s.hint.%d" % (key, h["level"])}
        for k, v in h.items():
            if k not in ("level", "text_key"):
                hh[k] = v
        out_hints.append(hh)
    st["hints"] = out_hints
    st["reference_solutions"] = refs
    for f in PASS_THROUGH:
        if f in sk:
            st[f] = sk[f]
    if "solve_together" in sk:
        stv = dict(sk["solve_together"]) if isinstance(sk["solve_together"], dict) else sk["solve_together"]
        if isinstance(stv, dict) and isinstance(stv.get("npc_id"), str):
            stv["npc_id"] = ns(module_id, stv["npc_id"])
        st["solve_together"] = stv
    return local, st


def render(st):
    return json.dumps(st, ensure_ascii=False, indent=2) + "\n"


def main(argv):
    if not argv or argv[0].startswith("--"):
        print(__doc__)
        return 2
    sketch_path = argv[0]
    out_dir = None
    only = None
    check = "--check" in argv
    if "--out" in argv:
        out_dir = argv[argv.index("--out") + 1]
    if "--only" in argv:
        only = set(argv[argv.index("--only") + 1].split(","))
    if out_dir is None:
        print("usage: --out <stages folder> is required")
        return 2
    with open(sketch_path, encoding="utf-8") as f:
        doc = json.load(f)
    module_id = doc.get("module_id")
    if not isinstance(module_id, str) or not module_id:
        print("SKETCH_PROBLEM module_id missing")
        print("SKETCH_TO_STAGE RESULT: FAIL stages=0 written=0 problems=1")
        return 1
    problems = 0
    written = 0
    seen = 0
    for sk in doc.get("stages", []):
        if only and sk.get("local_id") not in only:
            continue
        seen += 1
        try:
            local, st = build_stage(module_id, sk)
        except (SketchError, KeyError, IndexError, TypeError) as e:
            problems += 1
            print("SKETCH_PROBLEM %s %s" % (sk.get("local_id"), e))
            continue
        text = render(st)
        path = os.path.join(out_dir, local + ".json")
        if check:
            old = open(path, encoding="utf-8").read() if os.path.exists(path) else None
            print("SKETCH_STAGE %s %s" % (local, "same" if old == text else ("differs" if old is not None else "new")))
            continue
        os.makedirs(out_dir, exist_ok=True)
        with open(path, "w", encoding="utf-8", newline="\n") as f:
            f.write(text)
        written += 1
        print("SKETCH_STAGE %s written %s board=%dx%d entities=%d solutions=%d" % (
            local, path, st["board"]["size"][0], st["board"]["size"][1], len(st["entities"]), len(st["reference_solutions"])))
    ok = problems == 0 and seen > 0
    print("SKETCH_TO_STAGE RESULT: %s stages=%d written=%d problems=%d" % ("PASS" if ok else "FAIL", seen, written, problems))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
