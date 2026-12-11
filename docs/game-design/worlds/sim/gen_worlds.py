"""W2~W4 월드 파일 생성: 서술(손으로 쓴 값) + 스케치 점검 결과(sketches.py 실행)."""
import json
import sys

from boko_sim import Runner, Sim, stars
from build2 import build2
from sketches import S, L1, shortcut_check
from boko_sim import validate_program
from search import optimal
import search

KO = {"move_forward": "앞으로", "move_backward": "뒤로", "turn_left": "왼쪽", "turn_right": "오른쪽", "jump": "점프",
      "wait": "기다리기", "interact": "손"}
SENS = {"sense_blocked": "막혔나?", "sense_item": "아이템?", "sense_goal": "목표?"}


def ptxt(prog):
    def ex(n):
        b = n["block_id"]
        if b in SENS:
            return SENS[b]
        if b == "value_number":
            return str(n["params"]["value"])
        if b == "value_variable":
            return n["params"]["variable_id"]
        ops = {"op_add": "+", "op_subtract": "−", "op_multiply": "×", "compare_less": "<", "compare_equal": "=",
               "compare_greater": ">", "logic_and": "그리고", "logic_or": "또는"}
        if b in ops:
            return "(%s %s %s)" % (ex(n["left"]), ops[b], ex(n["right"]))
        if b == "logic_not":
            return "아니다 " + ex(n["operand"])
        return b

    def lit(v):
        return ex(v) if isinstance(v, dict) else str(v)

    def st(n):
        b = n["block_id"]
        p = n.get("params", {})
        if b in ("move_forward", "move_backward"):
            return "%s(%s)" % (KO[b], lit(p.get("steps", 1)))
        if b in KO:
            return KO[b]
        if b == "repeat_times":
            return "반복 %s번{ %s }" % (lit(p["count"]), "; ".join(st(x) for x in n["body"]))
        if b == "repeat_forever":
            return "계속{ %s }" % "; ".join(st(x) for x in n["body"])
        if b == "repeat_until":
            return "%s 될 때까지{ %s }" % (ex(n["condition"]), "; ".join(st(x) for x in n["body"]))
        if b == "if":
            return "만약 %s { %s }" % (ex(n["condition"]), "; ".join(st(x) for x in n["then"]))
        if b == "if_else":
            return "만약 %s { %s } 아니면 { %s }" % (ex(n["condition"]), "; ".join(st(x) for x in n["then"]),
                                                 "; ".join(st(x) for x in n["else"]))
        if b == "function_call":
            return "부르기 " + p["function_id"]
        if b == "variable_set":
            return "%s ← %s" % (p["variable_id"], ex(n["value"]))
        if b == "variable_change":
            return "%s += %s" % (p["variable_id"], ex(n["value"]))
        return b
    out = []
    for f in prog["functions"]:
        out.append("함수 %s = { %s }" % (f["params"]["function_id"], "; ".join(st(x) for x in f["body"])))
    out.append(" → ".join(st(n) for n in prog["main"]))
    return " / ".join(out)


G_E = {"gem": "*", "coin": "c", "obstacle": "o", "switch": "s", "bridge": "=", "npc": "N", "package": "p", "key": "k",
       "door": "D", "device": "d", "fuel_cell": "f", "timed_platform": "C"}
CONV = {"N": "↑", "E": "→", "S": "↓", "W": "←"}
ARROW = {"N": "^", "E": ">", "S": "v", "W": "<"}


def board(st):
    s = Sim(st)
    hs = st["board"].get("heights")
    lines = []
    for z in range(s.d):
        row = ""
        for x in range(s.w):
            e = s.entity_at((x, z))
            ch = {"ground": ".", "void": "_", "water": "~", "wall": "#", "goal": "G"}[s.tiles[z][x]]
            if e:
                ch = CONV[e["params"]["dir"]] if e["type"] == "conveyor" else G_E[e["type"]]
            if (x, z) == s.cell:
                ch = ARROW[s.facing]
            row += ch
        lines.append(row + (("   h " + hs[z]) if hs else ""))
    return "\n".join(lines)


def run_checks(mod):
    res = {}
    for m, loc, st, seq, kw in S:
        if m != mod:
            continue
        prog = build2(seq, **kw)
        r = Runner(st, prog).run()
        mb = st["palette"].get("max_blocks")
        l1 = json.loads(json.dumps(st))
        l1["palette"]["blocks"] = [b for b in st["palette"]["blocks"] if b in L1]
        c, _ = optimal(l1, max_steps=9, max_blocks=mb, limit_states=400000)
        hits, tried = shortcut_check(mod, st)
        res[loc] = dict(st=st, prog=prog, r=r, mb=mb, l1=c, limited=search.LAST_LIMITED, hits=hits, tried=tried,
                        valid=not validate_program(st, prog))
    return res


def world_doc(meta, stages, checks, extra_tail):
    out = [meta["head"]]
    out.append("\n## 4. 스테이지 목록 (개요 + 보드 스케치)\n")
    out.append("> W2~W4는 Phase 0에서 **개요 + 스케치** 수준이다. par는 의도 해답의 (블록, 명령) — **추정**이며 Phase 5에서 W1과 같은 방식(완전 명세 + 기준 해답 + par 최적성 탐색)으로 확정한다. \"점검\" 열은 저장소 시뮬레이터(`docs/game-design/worlds/sim/sketches.py`, CODING_ENGINE §8 규칙 — v0.3: 감지 `tick + 1`·프로그램 검증 포함)로 본 결과다(Phase 0 임시): ① 의도 해답이 목표를 이루고 프로그램 검증(팔레트·`max_blocks`·`block_limits`)을 통과하는지 ② **순서 블록(L1)만으로는 `max_blocks` 안에 풀 수 없는지** ③ **앞 월드 전략**(앞 월드 블록만 쓰는 흔한 풀이 — 벽 따라가기·`계속{앞으로; 손}` 등, `sketches.py` `SHORTCUTS`)으로 `max_blocks` 안에 풀리지 않는지. ②·③을 통과해도 **모든 우회 풀이가 없다는 증명은 아니다**(시험한 전략만) — 개념 필수성(REQ-WORLD-016)의 최종 확인은 Phase 5. `max_blocks`는 도전이 아닌 스테이지에서 **의도 해답 + 2 이상**(QD-7 — ★★ 여유와 같게)이고, 못 지킨 곳은 메모에 사유를 적었다. \"미점검\" 행은 보드·해답이 글 스케치뿐이라 **Phase 5 검증 예정**이다(R2-023).\n")
    out.append("| stage_id | 제목 (ko / en) | 미션 | 가르치는 개념 | 새 블록 | 보드 | 목표 | par 추정 (블록/명령) | `max_blocks` | 점검 | 도전 |")
    out.append("|---|---|---|---|---|---|---|---|---|---|---|")
    for s in stages:
        c = checks.get(s["loc"])
        if c:
            ok = c["r"]["success"]
            l1 = "L1만으로 불가 ✅" if c["l1"] is None and not c["limited"] else ("L1만으로 가능 ⚠" if c["l1"] else "탐색 한도")
            sc = ("앞 월드 전략 %d개 안 통함 ✅" % c["tried"]) if c["tried"] and not c["hits"] else (
                ("⚠ 앞 월드 전략으로 풀림: %s" % ", ".join(c["hits"])) if c["hits"] else "앞 월드 전략 해당 없음")
            chk = ("의도 해답 성공 ✅ · " if ok and c["valid"] else "의도 해답 실패/검증 오류 ❌ · ") + l1 + " · " + sc
            par = "%d / %d" % (c["r"]["blocks_used"], c["r"]["commands_executed"])
            size = "%d×%d" % tuple(c["st"]["board"]["size"])
            mb = str(c["mb"])
        else:
            chk = "미점검(스케치만) — Phase 5 검증 예정"
            par = s.get("par", "—")
            size = s.get("size", "—")
            mb = s.get("max_blocks", "—")
        out.append("| `%s` | %s / %s | `%s` | %s | %s | %s | %s | %s | %s | %s | %s |" % (
            s["loc"], s["ko"], s["en"], s["mission"], s["concept"], s["new"], size, s["goal"], par, mb, chk,
            "★ 도전" if s.get("challenge") else ""))
    out.append("")
    for i, s in enumerate(stages, 1):
        c = checks.get(s["loc"])
        out.append("### 4.%d `%s.%s` %s / %s%s\n" % (i, meta["mod"], s["loc"], s["ko"], s["en"], " — **도전(L5)**" if s.get("challenge") else ""))
        out.append("- **미션 이야기**: " + s["story"])
        out.append("- **개념**: %s · **새 블록**: %s" % (s["concept"], s["new"]))
        out.append("- **허용 팔레트**: " + s["palette"])
        if c:
            out.append("- **보드 스케치** (%d×%d, `^>v<` 시작, `*` 보석/열매/별 조각, `d` 장치, `k` 열쇠, `D` 문, `s` 스위치, `→↑←↓` 컨베이어, `N` NPC, `p` 소포, `f` 연료 전지):\n" % tuple(c["st"]["board"]["size"]))
            out.append("```text\n" + board(c["st"]) + "\n```")
            out.append("- **의도 해답**: " + ptxt(c["prog"]) + "  → 블록 %d · 명령 %d (`value_number`는 세지 않음)" % (c["r"]["blocks_used"], c["r"]["commands_executed"]))
        else:
            out.append("- **보드 스케치**:\n\n```text\n" + s["sketch"] + "\n```")
            out.append("- **의도 해답(초안)**: " + s["solution"])
        out.append("- **목표**: " + s["goal"] + ("" if not s.get("goal_note") else " — " + s["goal_note"]))
        out.append("- **힌트 3단계 아이디어**: ① %s ② %s ③ %s" % tuple(s["hints"]))
        if s.get("note"):
            out.append("- **설계 메모**: " + s["note"])
        out.append("")
    out.append(extra_tail)
    return "\n".join(out)


# P5(2026-12-11): 월드 파일은 월드마다 완전 명세로 바뀌어 이 공유 생성기가 쓰지 않는다 — 덮어쓰기 금지 표(P5-C2 CR-C2-1).
OWN_GENERATOR = {
    "robo_factory": "sim/w2_* 전용 생성기(P5-C2)",
    "mystery_forest": "v0.3 완전 명세 — P5-C3 짝 문서(CR-C3-3)",
    "space_adventure": "손으로 — 원본 modules/space_adventure/** + w4_verify.py(P5-C4)",
}


if __name__ == "__main__":
    # W2~W4가 모두 표에 있어 이 생성기는 이제 월드 파일을 쓰지 않는다(공유 함수 board·ptxt·run_checks만 남음 — W1은 gen_w1.py 계열).
    want = set(sys.argv[1:])
    from world_texts import WORLDS
    for meta, stages, tail in WORLDS:
        if meta["mod"] in OWN_GENERATOR:
            print("skip %s — %s" % (meta["mod"], OWN_GENERATOR[meta["mod"]]))
            continue
        if meta["mod"] not in want:
            print("skip %s — 인수로 주지 않음" % meta["mod"])
            continue
        checks = run_checks(meta["mod"])
        doc = world_doc(meta, stages, checks, tail)
        open(__import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "..", "%s.md" % meta["mod"]), "w").write(doc)
        print(meta["mod"], len(doc), {k: (v["r"]["success"], v["l1"]) for k, v in checks.items()})
