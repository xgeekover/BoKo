"""verify.json + w1_stages.py -> W1 스테이지 상세 마크다운 조각(out/w1_stages.md).

v0.3(수정 라운드 1, F2): input_limits 행, on_goals_met 설명, 새 블록 2개 사유, 새 블록 카드, 튜토리얼 문장(ko) 열,
s10·s11 이야기·성공 말풍선(W2 해금 = s10 — GAME_DESIGN §7.1), s11 → 미션 m05(루미).
"""
import json

from boko_sim import Sim, to_text, to_ids
from w1_stages import STAGES, NEW_BLOCKS_REASON

V = json.load(open("out/verify.json"))

N = {  # 스테이지 서술 (ko/en 제목, 미션 이야기, 개념, 새 블록, 힌트 문장, 성공 말)
    "s01": dict(ko="첫 걸음", en="First Steps", npc="루미",
                story="깃발 앞에서 루미가 손을 흔든다. \"보코, 여기까지 와 볼래?\"",
                concept="순서대로 실행 · 앞으로 가기", new="`move_forward`",
                card="'앞으로 가기' — 누를 때마다 한 칸씩!",
                tut=["보코한테 할 일을 알려 줘! 이 블록을 눌러 봐.", "한 번 더! 깃발까지 두 칸이야.", "준비 끝! [실행]을 눌러 봐.", "보코가 네 말대로 움직여!"],
                hints=["깃발까지 몇 칸일까? 손가락으로 세어 봐!", "'앞으로 가기' 블록 하나 = 한 칸이야.", "첫 블록은 이거야(흐린 블록 1개). 몇 개 더 필요할까?"],
                success="와, 네가 시킨 대로 갔어!"),
    "s02": dict(ko="빙글 돌아서", en="Turn Around", npc="루미",
                story="길이 꺾였다. \"깃발은 저기 오른쪽이야!\"",
                concept="방향 전환(오른쪽)", new="`turn_right`, `turn_left`(팔레트 등장)",
                card="'돌기' — 제자리에서 몸만 빙글! 발밑 화살표를 봐.",
                tut=["블록이 벌써 있네! [실행]을 눌러 볼까?", "깃발은 오른쪽! 이 블록을 끌어다 붙여 봐.", "앞으로 두 칸 더 붙이고 [실행]!", "빙글 돌아서 깃발까지!"],
                hints=["길 끝에서 보코는 어느 쪽을 봐야 깃발이 보일까?", "'오른쪽으로 돌기'는 제자리에서 몸만 돌아. 발밑 화살표를 봐!", "앞 두 블록은 그대로(흐린 블록 2개). 그다음은?"],
                success="빙글! 이제 어디든 갈 수 있겠다."),
    "s03": dict(ko="보물을 찾아라", en="Find the Treasure", npc="루미",
                story="루미의 지도에 X 표시! \"보석을 찾아 와 줘.\" — 원문 예시 미션 「보물을 찾아라」",
                concept="상호작용(줍기) · 왼쪽으로 돌기", new="`interact`",
                card="보석은 손으로 꺼내야 해! 보석 위에서 '손'.",
                hints=["보석이 있는 칸에 서야 주울 수 있어.", "보석 위에서 '손(상호작용)' 블록!", "앞 세 블록(흐린 블록). 보석까지 남은 길과 줍기는?"],
                success="반짝! 첫 보물이야."),
    "s04": dict(ko="한 번에 쭉!", en="All the Way", npc="루미",
                story="길고 곧은 징검다리 길. \"블록 숫자를 바꾸면 한 번에 여러 칸 갈 수 있어!\"",
                concept="블록 줄이기 — `steps` 숫자 바꾸기(최적화의 첫걸음)", new="`move_forward`의 `steps`",
                card="숫자를 바꾸면 한 블록으로 여러 칸!",
                hints=["곧은 길이 두 개야. 각각 몇 칸일까?", "'앞으로 가기'의 숫자를 눌러 바꿔 봐.", "첫 블록(흐린 블록 1개). 숫자를 잘 봐!"],
                success="블록 3개로 열 걸음! 똑똑한 길잡이네."),
    "s05": dict(ko="뒷걸음 동굴", en="Backstep Cave", npc="루미",
                story="바위 틈 막다른 끝에 보석이 있다. \"보석만 쏙 꺼내고 뒷걸음으로 나와!\"",
                concept="뒤로 가기(돌아서지 않고 나오기)", new="`move_backward`",
                card="'뒤로 가기' — 보는 방향은 그대로, 뒷걸음!",
                hints=["보석을 주운 뒤, 꼭 몸을 돌려야 할까?", "'뒤로 가기'는 보는 방향은 그대로 두고 뒤로 걸어.", "보석을 줍기까지(흐린 블록 3개). 나오는 길은?"],
                success="뒷걸음 성공! 게처럼 나왔어."),
    "s06": dict(ko="폴짝 언덕", en="Hop Hill", npc="바우",
                story="바우: \"언덕 꼭대기 보석을 가져다줘. 튼튼!\"",
                concept="점프(높이 한 칸 오르내리기)", new="`jump`",
                card="'점프' — 앞 칸으로 폴짝, 한 칸 높이까지!",
                hints=["높은 칸에는 걸어서 못 올라가. 보코가 '콩' 부딪힌 곳을 봐.", "'점프'는 앞 칸으로 한 칸 위·아래로 이동해.", "언덕을 오르기까지(흐린 블록 3개). 내려가는 길은?"],
                success="폴짝폴짝! 언덕도 문제없어."),
    "s07": dict(ko="다리를 건너라", en="Cross the Bridge", npc="바우",
                story="바우: \"다리 스위치를 꾹 밟아야 다리가 펼쳐져!\" — 원문 예시 미션 「다리를 건너라」",
                concept="순서가 중요해(스위치 먼저) · 상호작용(스위치)", new="(새 블록 없음) `interact`의 두 번째 쓰임",
                hints=["다리는 언제 펼쳐질까? 스위치는 어디 있지?", "스위치 위에 서서 '손' 블록. 그다음 다리로!", "스위치까지(흐린 블록 3개). 그다음 순서는?"],
                success="다리가 이어졌다! 바우가 엄지척."),
    "s08": dict(ko="바위를 피해서", en="Around the Rocks", npc="바우",
                story="공사장 바위와 연못 사이로 깃발까지. — 원문 예시 미션 「장애물을 피해 목적지에 도착하라」",
                concept="간단한 경로 찾기", new="—",
                hints=["깃발까지 가는 길을 손가락으로 먼저 따라가 봐.", "길이 꺾이는 곳마다 돌기 블록이 하나 필요해.", "처음 세 블록(흐린 블록). 다음에 꺾을 곳은?"],
                success="바위도 연못도 척척 피했어!"),
    "s09": dict(ko="할머니께 빵 배달", en="Bread for Grandma", npc="솔 할머니",
                story="솔 할머니: \"빵 바구니를 내게 가져다주겠니?\" — 원문 예시 미션 「NPC에게 아이템을 전달하라」",
                concept="상호작용(전달) · 들고 가기", new="(새 블록 없음) `interact`의 세 번째 쓰임",
                hints=["할머니께 드리려면 먼저 무엇을 들고 있어야 할까?", "할머니를 마주 보고 '손' 블록!", "바구니를 줍기까지(흐린 블록 3개)."],
                success="고맙구나, 우리 보코! 따끈따끈하네."),
    "s10": dict(ko="숨쉬는 구름 발판", en="Breathing Clouds", npc="솔 할머니",
                story="탱글이가 남긴 구름 발판이 숨 쉬듯 나왔다 사라진다(넷을 세는 동안 둘만 있음). \"구름이 나올 때를 기다려 건너렴.\"",
                concept="기다리기(때 맞추기)", new="`wait` — 구름 발판 `timed_platform`(D-031)",
                card="'기다리기' — 한 박자 쉬기. 구름이 나올 때까지!",
                hints=["구름 옆 박자 구슬을 봐. 구름은 몇 박자 동안 있을까?", "'기다리기'는 한 박자 쉬는 블록이야. 구름 위에서 기다리면 안 돼!", "처음 두 블록(흐린 블록). 두 번째 구름 앞에서는?"],
                success="구름 타이밍 완벽해! 바람길이 반짝이기 시작했어."),
    "s11": dict(ko="섬 한 바퀴", en="Around the Island", npc="루미",
                story="루미: \"떠나기 전에 섬 한 바퀴! 할머니 도시락을 나한테 가져다줄래?\" 가는 길에 언덕 보석도 챙기자. — **다음 섬 해금에 필요 없는 종합 스테이지**(W2 해금 = s10, GAME_DESIGN §7.1). 첫 두 블록(도시락 줍기)은 시작 프로그램으로 놓여 있다(잠금 없음)",
                concept="종합 응용(줍기·점프·스위치·전달) — 선택 종합", new="—",
                hints=["할 일이 세 가지: 도시락, 보석, 다리. 어떤 순서가 좋을까?", "다리 스위치는 언덕 반대편 끝에 있어.", "언덕 꼭대기까지(흐린 블록 5개)."],
                success="섬 한 바퀴 완주! 이제 어떤 길도 찾겠어."),
    "s12": dict(ko="보물섬 대모험", en="Treasure Island Quest", npc="루미",
                story="루미의 마지막 지도: \"보석 3개, 블록은 15개까지만! 할 수 있겠어?\"",
                concept="최적화된 명령 작성(L5) · 경로 순서 정하기", new="—(도전)",
                hints=["어느 보석부터 주우면 덜 돌아갈까? 가장 먼 것부터는 어때?", "막다른 곳에서는 '뒤로 가기'가 돌아서기보다 짧아.", "처음 네 블록(흐린 블록)."],
                success="보물섬 정복! 루미가 너를 '길잡이 대장'이라고 불러."),
}

GLYPH_T = {"ground": ".", "void": "_", "water": "~", "wall": "#", "goal": "G"}
GLYPH_E = {"gem": "*", "coin": "c", "obstacle": "o", "switch": "s", "bridge": "=", "npc": "N",
           "package": "p", "key": "k", "door": "D", "device": "d", "timed_platform": "C"}
ARROW = {"N": "^", "E": ">", "S": "v", "W": "<"}


def overlay(st):
    s = Sim(st)
    lines = []
    hs = st["board"].get("heights")
    lines.append("     " + "".join(str(x) for x in range(s.w)) + ("    높이" if hs else ""))
    for z in range(s.d):
        row = ""
        for x in range(s.w):
            c = (x, z)
            e = s.entity_at(c)
            ch = GLYPH_T[s.tiles[z][x]]
            if e:
                ch = GLYPH_E[e["type"]]
            if c == s.cell:
                ch = ARROW[s.facing]
            row += ch
        lines.append("z=%d  %s%s" % (z, row, ("    " + hs[z]) if hs else ""))
    return "\n".join(lines)


def ent_table(st):
    if not st["entities"]:
        return "(없음)"
    out = ["| id | type | cell | 상태·params |", "|---|---|---|---|"]
    for e in st["entities"]:
        extra = []
        if "state" in e:
            extra.append("state=" + e["state"])
        for k, v in e.get("params", {}).items():
            extra.append("%s=%s" % (k, json.dumps(v, ensure_ascii=False)))
        out.append("| `%s` | `%s` | %s | %s |" % (e["id"], e["type"], e["cell"], ", ".join(extra) or "—"))
    return "\n".join(out)


def goal_text(g):
    t = g["type"]
    if t == "reach":
        return "`reach` %s" % g["cell"]
    if t == "collect_all":
        return "`collect_all` %s" % g["entity_type"]
    if t == "deliver":
        return "`deliver` %s → `%s`" % (g["item"], g["to_entity_id"])
    return t


def fmt(v, ind=0, width=100):
    one = json.dumps(v, ensure_ascii=False)
    if len(one) <= width or not isinstance(v, (dict, list)):
        return one
    pad = " " * (ind + 2)
    if isinstance(v, list):
        return "[\n" + ",\n".join(pad + fmt(x, ind + 2, width) for x in v) + "\n" + " " * ind + "]"
    return "{\n" + ",\n".join(pad + json.dumps(k) + ": " + fmt(x, ind + 2, width) for k, x in v.items()) + "\n" + " " * ind + "}"


def compact_json(st):
    return fmt(st)


rows_by = {}
for r in V["rows"]:
    rows_by.setdefault(r["stage"], []).append(r)

parts = []
for i, st in enumerate(STAGES, 1):
    loc = st["stage_id"].split(".")[1]
    n = N[loc]
    pal = ", ".join("`%s`" % b for b in st["palette"]["blocks"])
    if st["palette"].get("max_blocks"):
        pal += " · **max_blocks %d**" % st["palette"]["max_blocks"]
    kind = {"tutorial": "튜토리얼", "normal": "일반", "challenge": "**도전(L5)**"}[st["kind"]]
    par = st["par"]
    parts.append("### 4.%d `%s` %s / %s — %s\n" % (i, st["stage_id"], n["ko"], n["en"], kind))
    parts.append("| 항목 | 값 |\n|---|---|")
    parts.append("| 미션 · 제공자 | `%s` · %s |" % (st["mission_id"], n["npc"]))
    parts.append("| 미션 이야기 | %s |" % n["story"])
    parts.append("| 가르치는 개념 | %s |" % n["concept"])
    parts.append("| 새 블록 | %s |" % n["new"])
    parts.append("| 학습 목표 · level | %s · L%d · concepts %s |" % (", ".join("`%s`" % o.split(".")[1] for o in st["learning"]["objectives"]), st["learning"]["level"], st["learning"]["concepts"]))
    parts.append("| 허용 팔레트 | %s |" % pal)
    il = st["palette"].get("input_limits")
    if il:
        parts.append("| 입력 제한 | `palette.input_limits` %s — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |" % ", ".join(
            "`%s` %d~%d" % (k, v["min"], v["max"]) for k, v in il.items()))
    if loc in NEW_BLOCKS_REASON:
        parts.append("| 새 블록이 2개인 이유(QD-7) | %s |" % NEW_BLOCKS_REASON[loc])
    if n.get("card"):
        parts.append("| 새 블록 카드(ko 초안) | \"%s\" |" % n["card"])
    parts.append("| 보드 | %d×%d%s, 카메라 `%s` |" % (st["board"]["size"][0], st["board"]["size"][1], " (높이 있음)" if st["board"].get("heights") else "", st["presentation"]["camera_preset"]))
    parts.append("| 시작 | %s, `%s` |" % (st["actor"]["start"]["cell"], st["actor"]["start"]["facing"]))
    ev = st["goals"]["evaluate"]
    evtxt = "`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음" if ev == "on_goals_met" else "`on_program_end` — 프로그램이 끝났을 때 판정"
    parts.append("| 목표 (%s) | %s |" % (evtxt, " ∧ ".join(goal_text(g) for g in st["goals"]["list"])))
    parts.append("| par | 블록 **%d** · 명령 **%d** → ★★★ 블록 ≤ %d ∧ 명령 ≤ %d / ★★ 블록 ≤ %d / ★ 성공 |" % (par["blocks"], par["commands"], par["blocks"], par["commands"], par["blocks"] + 2))
    parts.append("| 성공 말풍선 | \"%s\" |" % n["success"])
    parts.append("")
    parts.append("보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):\n")
    parts.append("```text\n" + overlay(st) + "\n```\n")
    parts.append("오브젝트:\n\n" + ent_table(st) + "\n")
    parts.append("힌트 3단계:\n")
    parts.append("| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |\n|---|---|---|")
    for h, txt in zip(st["hints"], n["hints"]):
        show = []
        if h.get("highlight_cells"):
            show.append("칸 %s 빛내기" % h["highlight_cells"])
        if h.get("highlight_blocks"):
            show.append("블록 %s 빛내기" % ", ".join("`%s`" % b for b in h["highlight_blocks"]))
        if h.get("reveal_solution_prefix"):
            show.append("기준 해답 앞 %d블록을 흐린 블록으로" % h["reveal_solution_prefix"])
        parts.append("| %d | %s | %s |" % (h["level"], txt, "; ".join(show) or "—"))
    parts.append("")
    parts.append("기준 해답(`reference_solutions`) — 시뮬레이터 결과:\n")
    parts.append("| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |\n|---|---|---|---|---|")
    for sol in st["reference_solutions"]:
        r = [x for x in rows_by[loc] if x["solution"] == sol["solution_id"]][0]
        e = sol["expect"]
        if e["success"]:
            exp = "성공 ★%d · 블록 %d · 명령 %d" % (e["stars"], e["blocks_used"], e["commands_executed"])
            got = "성공 ★%d · 블록 %d · 명령 %d" % (r["stars"], r["blocks"], r["commands"])
        else:
            exp = "실패 `%s`" % e["failure_code"]
            got = "실패 `%s` (블록 %d · 명령 %d%s)" % (r["failure"], r["blocks"], r["commands"], ", 경고 %d" % r["warnings"] if r["warnings"] else "")
        parts.append("| `%s` | %s | %s | %s | %s |" % (sol["solution_id"], to_text(sol["program"]), exp, got, "✅" if r["match"] else "❌"))
    pr = [x for x in rows_by[loc] if x["solution"] == "par"][0]
    parts.append("\npar 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **%s** (`steps` %s) → par와 %s.\n" % (
        tuple(pr["opt"]), pr["steps_cap"], "일치" if tuple(pr["opt"]) == (par["blocks"], par["commands"]) else "불일치"))
    if st.get("tutorial"):
        parts.append("튜토리얼 단계(`tutorial`, 문장은 §8 처음 10분과 같은 톤):\n")
        parts.append("| step_id | `text_key` | 문장(ko 초안) | 강조(`highlight.ui` — 값은 UI_UX_SPEC §5.12) | 다음으로(`advance_on`) |\n|---|---|---|---|---|")
        for t, txt in zip(st["tutorial"], n.get("tut", [""] * len(st["tutorial"]))):
            parts.append("| `%s` | `%s` | %s | %s %s | `%s` |" % (t["step_id"], t["text_key"], txt, ("`%s`" % t["highlight"]["ui"]) if t["highlight"]["ui"] else "—", ("칸 %s" % t["highlight"]["cells"]) if t["highlight"]["cells"] else "", t["advance_on"]))
        parts.append("")
    if st.get("starter_program"):
        parts.append("시작 프로그램(`starter_program`): %s (잠금 없음 — 아이가 고칠 수 있다)\n" % to_text(st["starter_program"]))
    parts.append("<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/%s.json</code> 초안)</summary>\n\n```json\n%s\n```\n</details>\n" % (loc, compact_json(st)))

open("out/w1_stages.md", "w").write("\n".join(parts))
print("written", len("\n".join(parts)))
