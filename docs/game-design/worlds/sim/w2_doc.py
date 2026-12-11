"""월드 파일 `robo_factory.md` 생성(P5-C2 — 월드 전용 파일). 손으로 쓴 부분 = `w2_head.md`(1~3절)·`w2_tail.md`(6절),
4·5절 = 원본 `w2_stages.py` + 모듈 스테이지·로캘 + 결과 파일(`out/w2_baseline.json` · `out/w2_engine.json` · `out/w2_search.json`).

    PYTHONDONTWRITEBYTECODE=1 python3 w2_doc.py           # ../robo_factory.md 다시 쓰기
    PYTHONDONTWRITEBYTECODE=1 python3 w2_doc.py --check   # 지금 파일과 같은지(다르면 종료 1)

`out/w2_engine.json` = 제품 엔진 실행 결과 사본(`run_reference_solutions.gd --stages res://modules/robo_factory/stages/ --out …`).
"""
import json
import os
import sys

from w2_search import from_dsl, text
from w2_stages import MOD, STAGES

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
MODDIR = os.path.join(REPO, "modules", MOD)
DOC = os.path.join(HERE, "..", "%s.md" % MOD)

# 문서 전용 서술(데이터 아님) — 스테이지마다 개념·이야기·설계 메모
META = {
    "s01": dict(concept="N번 반복 도입", new="`repeat_times`",
                story="장치 네 대가 나란히 잠들어 있다. 오토: \"하나-둘! 똑같은 일을 네 번!\" — 블록 칸은 6개뿐이라 하나씩 쓰면 모자란다",
                note="코치 마크 6단계: 반복 블록을 넣으면 삽입 커서가 몸통 안으로 들어가 다음 블록이 '감싸 넣어진다'(UI_UX_SPEC §5.3 커서 규칙). 숫자 칩(기본 2)을 4로 바꾸게 한다. 끝 칸(x=5)이 땅이라 한 번 넘쳐도 떨어지지 않는다(`one_more` — 첫 반복 판의 너그러움, 정확히 세기는 s03이 맡는다)"),
    "s02": dict(concept="반복 안에 블록 여러 개", new="—",
                story="계단처럼 꺾인 점검 통로를 따라 오토에게. \"오른쪽-왼쪽, 오른쪽-왼쪽!\"",
                note="탐색이 같은 비용의 다른 풀이 `반복 3번{앞으로; 왼쪽; 뒤로; 오른쪽}`도 찾았다(블록 5 · 명령 12 — 뒷걸음 계단, ★★★)"),
    "s03": dict(concept="반복 횟수 정확히 세기", new="—",
                story="두 칸마다 장치가 있고 줄 끝은 낭떠러지. 한 번 더 반복하면 떨어진다!",
                note="원문 (b) 반복 횟수. 실패 예시 둘(넘침 = `fell_void` · 모자람 = `goals_not_met`). 한 칸씩 8번(`one_step_loop`)도 성공하지만 빈 칸 손짓 4번만큼 명령이 늘어 ★★"),
    "s04": dict(concept="반복으로 여러 장치 활성화(응용)", new="—",
                story="원문 예시 「반복 명령으로 여러 장치를 활성화하라」 — 기계 상자 둘레 통로의 네 변 가운데마다 램프. 도·레·미: \"켜 줘, 켜 줘, 켜 줘!\"",
                note="모퉁이에서도 손짓하는 중첩 꼴(`corner_loop`)은 블록이 같고(5) 명령이 늘어 ★★"),
    "s05": dict(concept="반복 앞뒤에 다른 블록(응용)", new="—",
                story="원문 예시 「로봇 생산 라인을 작동시켜라」 — 줄의 첫 기계 = 출하 다리 스위치, 그다음 조립 로봇 다섯. 북쪽을 보고 서 있으니 먼저 돌고, 마지막엔 돌아서 다리를 건너 출하장으로",
                note="v0.3 재설계(R-W2-1): v0.2(9×3 `>sddddd→G`)는 빈 칸 손짓이 경고뿐이라 `반복 7번{앞으로; 손}` 3블록이 스위치·로봇·컨베이어를 한 반복에 삼켜 '앞 · 반복 · 뒤'가 사라졌다(첫날 관찰). 이제 앞(돌기)·뒤(돌아서 다리)는 방향이 달라 반복에 흡수되지 않고, 스위치를 지나치면 다리가 없어 떨어진다(`fail_skip_switch`)"),
    "s06": dict(concept="중첩 반복 도입", new="(중첩)",
                story="선반 세 줄(기둥 사이가 빈칸)에 상자 장치가 셋씩. 오토: \"한 줄 하는 법을 반복하고, 그걸 또 반복!\"",
                note="v0.3 재설계(R-W2-2): v0.2(4×4 장치 덩어리)는 경계 있는 탐색이 **7블록 나선 풀이**(`앞으로; 반복 4번{앞으로; 반복 3번{왼쪽; 뒤로; 손}}`)와 **중첩 없는 10블록 풀이**를 찾았다 — par가 틀리고 중첩이 꼭 필요하지 않았다. 이제 줄 사이가 빈칸이라 아래 통로로만 오갈 수 있고, 중첩 없이 블록 ≤ 10 풀이 없음(5.3절). 바깥 반복의 마지막 바퀴도 옆으로 비켜 서므로 아래 통로를 두 칸 더 둔다. `move_backward`(W1) 복습"),
    "s07": dict(concept="중첩 반복 연습", new="—",
                story="충전기 네 줄, 줄마다 두 대. 도·레·미를 차례로 충전해 주자",
                note="v0.3 재설계(R-W2-2와 같은 까닭 — v0.2 5×3 덩어리는 6블록 풀이). 바깥 반복 하나만 쓴 풀이(9블록 — `outer_only`)는 `max_blocks` 10 안에 들어와 ★★(연습 스테이지 — QD-7 여유). 중첩이 꼭 필요한 곳은 s06"),
    "s08": dict(concept="`계속 반복` 도입 — 목표를 이루면 멈춘다", new="`repeat_forever`",
                story="장치가 계단을 따라 여섯 대, 마지막 계단 아래는 낭떠러지. 도: \"끝까지, 끝까지!\" — 세지 않아도 되고, 넘쳐 떨어질 걱정도 없는 반복",
                note="v0.3 재설계(R-W2-3, Q-W2-01 해소 · Q-P5-10 s09 par 간격): v0.2(12×3 한 줄)는 `반복 11번`과 블록 수가 같아 `계속 반복`의 쓸모가 없었다. 계단 몸체(앞으로·손·오른쪽·앞으로·왼쪽)는 마지막 장치 뒤에 '내려가기'가 남아 `N번 반복`은 마지막 바퀴에 떨어진다(`fail_times_overrun`) — `계속 반복`은 마지막 손에서 멈춘다(블록 6). `N번 반복`으로는 첫 장치를 따로 떼어야 해 블록 8(`times_rotated` — ★★, 탐색 최소). par 6 → s09(par 7)와 1.17배(§5.5 규칙 ①)"),
    "s09": dict(concept="제한된 블록으로 정상화(최적화)", new="—",
                story="원문 예시 「제한된 블록으로 공장을 정상화하라」 — 위아래 두 줄 라인(4+4대)을 블록 9개 안에",
                note="**W3 해금 스테이지**(GAME_DESIGN §7.1). v0.3: 팔레트에 `계속 반복`이 있어 par = 계속{반복 4번{…}; U자 돌기}(7 · 20) — v0.2 par(N번 반복 2번, 7 · 24)는 사전식 최소가 아니었다(첫날 관찰) → 그 풀이는 ★★. 중첩 없이(반복 둘) 9블록도 ★★ — '제한된 블록'의 뜻은 별로 남는다"),
    "s10": dict(concept="L5 최적화된 명령 작성 — 계속 반복 + 중첩", new="—",
                story="공장 전체 네 줄(5대씩)을 블록 14개 안에. 줄 끝마다 아래로 실어 가는 컨베이어. \"`N번 반복` 두 번으로 감싸면 마지막에 떨어진다? 그럼…\"",
                note="v0.3: 내려가는 자리 셋에 컨베이어(켜짐, 남쪽)를 둔다 — 공장섬의 컨베이어를 퍼즐에서 처음 쓰는 곳(한 칸만 걸으면 한 칸 더 실어 줌, `앞으로(2)`면 실려 간 뒤 한 칸 더 가 떨어짐 — `fail_two_steps`). `N번 반복 2번`으로 감싸면 마지막 줄 뒤 내려가기가 섬 밖(`fail_repeat_twice`). 뒷걸음 줄 풀이(`backward_rows`)도 같은 비용"),
}
KO_BLOCK = {"move_forward": "앞으로 가기", "move_backward": "뒤로 가기", "turn_left": "왼쪽으로 돌기", "turn_right": "오른쪽으로 돌기",
            "jump": "점프", "interact": "손(상호작용)", "repeat_times": "N번 반복", "repeat_forever": "계속 반복"}
GOAL_KO = {"activate_all": "장치 모두 켜기(`activate_all device`)", "reach": "도착(`reach`)"}
NPC_KO = {"m01": "오토", "m02": "도(도·레·미)", "m03": "오토", "m04": "도(도·레·미)", "m05": "오토"}
ARROW = {"N": "^", "E": ">", "S": "v", "W": "<"}
CONV = {"N": "↑", "E": "→", "S": "↓", "W": "←"}


def load(p):
    return json.load(open(p, encoding="utf-8"))


def board_text(d):
    w, dd = d["board"]["size"]
    ents = {tuple(e["cell"]): e for e in d["entities"]}
    sx, sz = d["actor"]["start"]["cell"]
    lines = ["     " + "".join(str(x % 10) for x in range(w))]
    for z in range(dd):
        row = ""
        for x in range(w):
            ch = d["board"]["tiles"][z][x]
            e = ents.get((x, z))
            if e:
                ch = {"device": "d", "switch": "s", "coin": "c", "bridge": "="}.get(e["type"], ch)
                if e["type"] == "conveyor":
                    ch = CONV[e["params"]["dir"]]
            if (x, z) == (sx, sz):
                ch = ARROW[d["actor"]["start"]["facing"]]
            row += ch
        lines.append("z=%-2d %s" % (z, row))
    return "\n".join(lines)


def ent_rows(d):
    out = ["| id | type | cell | 상태 · params |", "|---|---|---|---|"]
    for e in d["entities"]:
        extra = []
        if "state" in e:
            extra.append("state `%s`" % e["state"])
        for k, v in e.get("params", {}).items():
            extra.append("%s `%s`" % (k, json.dumps(v, ensure_ascii=False)))
        out.append("| `%s` | `%s` | %s | %s |" % (e["id"], e["type"], e["cell"], " · ".join(extra) or "—"))
    return "\n".join(out)


def res_txt(r):
    if r is None:
        return "—"
    if r["success"]:
        return "성공 · 블록 %d · 명령 %d" % (r["blocks"], r["commands"])
    return "실패 `%s` (블록 %d · 명령 %d)" % (r["failure"], r["blocks"], r["commands"])


def exp_txt(e):
    if e["success"]:
        return "성공 ★%d · 블록 %d · 명령 %d" % (e["stars"], e["blocks_used"], e["commands_executed"])
    return "실패 `%s`" % e["failure_code"]


def same(b, e):
    return (b is not None and e is not None and b["success"] == e["success"] and b["failure"] == e["failure"]
            and b["blocks"] == e["blocks"] and b["commands"] == e["commands"])


def search_line(sr, d):
    if not sr:
        return "탐색 결과 없음"
    parts = []
    l1 = sr.get("l1_only", {})
    parts.append("순서 블록만(반복 없음): 블록 ≤ %d %s" % (l1.get("budget"), "풀이 **없음** ✅" if l1.get("found") is None else "풀이 있음 ⚠ %s" % l1.get("found")))
    ex = sr.get("exhaustive", {})
    if ex:
        f = ex.get("found")
        parts.append("전수(블록 ≤ %d): %s — %s" % (ex["budget"], "없음" if f is None else "최소 %d / %d `%s`" % (f[0], f[1], f[2]),
                                                    ex.get("verdict", "")))
    mb = d["palette"]["max_blocks"]

    def concept(x, label):
        f = x.get("found")
        if f is not None:
            return "최소 %d / %d `%s`" % (f[0], f[1], f[2])
        if x.get("timed_out"):
            return "시간 한도 — 판정 못 함"
        if x["budget"] >= mb:
            return "풀이 **없음** ✅(%s 필수)" % label
        return "풀이 없음 — 단 `max_blocks` %d까지는 시험 범위 밖(필수라고 주장하지 않음)" % mb
    nn = sr.get("no_nesting")
    if nn:
        parts.append("중첩 없이: 블록 ≤ %d %s" % (nn["budget"], concept(nn, "중첩")))
    nf = sr.get("no_forever")
    if nf:
        parts.append("`계속 반복` 없이: 블록 ≤ %d %s" % (nf["budget"], concept(nf, "계속 반복")))
    return " · ".join(parts)


def stage_section(i, st, d, ko, en, base, eng, sr):
    loc = st["loc"]
    m = META[loc]
    k = "%s.stage.%s" % (MOD, loc)
    par = d["par"]
    out = ["### 4.%d `%s.%s` %s / %s — %s\n" % (i, MOD, loc, ko[k + ".title"], en[k + ".title"],
                                               "**도전(L5)**" if d["kind"] == "challenge" else "일반")]
    rows = [
        ("미션 · 제공자", "`%s` · %s" % (d["mission_id"], NPC_KO[st["mission"]])),
        ("미션 이야기", m["story"]),
        ("가르치는 개념", m["concept"]),
        ("새 블록", m["new"]),
        ("학습 목표 · level", "%s · L%d · concepts %s" % (", ".join("`%s`" % o.split(".")[1] for o in d["learning"]["objectives"]),
                                                       d["learning"]["level"], d["learning"]["concepts"])),
        ("허용 팔레트", ", ".join("`%s`" % b for b in d["palette"]["blocks"])),
        ("`max_blocks`", "%d (par %d + %d%s)" % (d["palette"]["max_blocks"], par["blocks"], d["palette"]["max_blocks"] - par["blocks"],
                                                 " — 도전" if d["kind"] == "challenge" else "")),
        ("보드 · 카메라", "%d×%d · `%s` · 높이 모두 0" % (d["board"]["size"][0], d["board"]["size"][1], d["presentation"]["camera_preset"])),
        ("시작", "%s, `%s`" % (d["actor"]["start"]["cell"], d["actor"]["start"]["facing"])),
        ("목표 (`%s`)" % d["goals"]["evaluate"], " ∧ ".join(GOAL_KO[g["type"]] + (" %s" % g["cell"] if g["type"] == "reach" else "")
                                                         + (" — 칩 \"%s\" / \"%s\"" % (ko[g["label_key"]], en[g["label_key"]])
                                                            if g.get("label_key") else "")
                                                         for g in d["goals"]["list"])),
        ("par", "블록 **%d** · 명령 **%d** → ★★★ 블록 ≤ %d ∧ 명령 ≤ %d / ★★ 블록 ≤ %d / ★ 성공" % (
            par["blocks"], par["commands"], par["blocks"], par["commands"], par["blocks"] + 2)),
        ("실행 한도", "`max_commands` %d (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고)" % d["execution_limits"]["max_commands"]),
        ("브리핑 / 성공 말풍선", "\"%s\" / \"%s\"" % (ko[k + ".briefing"], ko[k + ".success"])),
    ]
    if (k + ".new_block") in ko:
        rows.append(("새 블록 카드", "\"%s\"" % ko[k + ".new_block"]))
    if d.get("rewards"):
        rows.append(("보상", "도전 — 첫 성공 코인 30 · XP 50, 새 별당 10 · 10"))
    out.append("| 항목 | 값 |\n|---|---|")
    out += ["| %s | %s |" % r for r in rows]
    out.append("\n보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):\n")
    out.append("```text\n" + board_text(d) + "\n```\n")
    out.append(ent_rows(d) + "\n")
    out.append("힌트 3단계:\n\n| 단계 | 문장(ko) | 함께 보여 주는 것 |\n|---|---|---|")
    for h in d["hints"]:
        show = []
        if h.get("highlight_cells"):
            show.append("칸 %s 빛내기" % h["highlight_cells"])
        if h.get("highlight_blocks"):
            show.append("블록 %s 빛내기" % ", ".join("`%s`" % b for b in h["highlight_blocks"]))
        if h.get("reveal_solution_prefix"):
            show.append("기준 해답 앞 %d블록을 흐린 블록으로(≤ ⌊par/2⌋ = %d)" % (h["reveal_solution_prefix"], par["blocks"] // 2))
        out.append("| %d | %s | %s |" % (h["level"], ko[h["text_key"]], " · ".join(show)))
    if d.get("tutorial"):
        out.append("\n코치 마크(`tutorial`): " + " → ".join("\"%s\"(%s · %s)" % (ko[t["text_key"]], t["highlight"]["ui"] or "강조 없음", t["advance_on"])
                                                         for t in d["tutorial"]))
    out.append("\n기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:\n")
    out.append("| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |\n|---|---|---|---|---|---|---|")
    for (sid, seq, note), sol in zip(st["solutions"], d["reference_solutions"]):
        b, e = base.get((loc, sid)), eng.get((loc, sid))
        out.append("| `%s` | %s | %s | %s | %s | %s | %s |" % (sid, text(from_dsl(seq)), exp_txt(sol["expect"]), res_txt(b), res_txt(e),
                                                            "✅" if same(b, e) else "❌", note))
    out.append("\n탐색(5.3절 범위): " + search_line(sr, d) + "\n")
    out.append("- **설계 메모**: " + m["note"] + "\n")
    out.append("<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/%s.json</code>)</summary>\n" % loc)
    out.append("```json\n" + json.dumps(d, ensure_ascii=False, indent=2) + "\n```\n</details>\n")
    return "\n".join(out)


def build():
    ko = load(os.path.join(MODDIR, "locales", "ko.json"))["messages"]
    en = load(os.path.join(MODDIR, "locales", "en.json"))["messages"]
    base = {(r["stage"], r["solution"]): r for r in load(os.path.join(HERE, "out", "w2_baseline.json"))}
    eng = {(r["stage"], r["solution"]): r for r in load(os.path.join(HERE, "out", "w2_engine.json"))}
    srch = load(os.path.join(HERE, "out", "w2_search.json"))
    stages = [(st, load(os.path.join(MODDIR, "stages", "%s.json" % st["loc"]))) for st in STAGES]
    out = [open(os.path.join(HERE, "w2_head.md"), encoding="utf-8").read().rstrip("\n"), ""]
    out.append("## 4. 스테이지 상세 (완전 명세)\n")
    out.append("### 4.0 요약\n")
    out.append("| stage_id | 제목 (ko / en) | 종류 | 미션 | 개념 · 새 블록 | 보드 | 목표 | par 블록/명령 | `max_blocks` | 도전 |")
    out.append("|---|---|---|---|---|---|---|---|---|---|")
    for i, (st, d) in enumerate(stages, 1):
        k = "%s.stage.%s" % (MOD, st["loc"])
        out.append("| `%s` | %s / %s | %s | `%s` | %s · %s | %d×%d | %s | %d / %d | %d | %s |" % (
            st["loc"], ko[k + ".title"], en[k + ".title"], d["kind"], st["mission"], META[st["loc"]]["concept"], META[st["loc"]]["new"],
            d["board"]["size"][0], d["board"]["size"][1], " ∧ ".join(g["type"] for g in d["goals"]["list"]),
            d["par"]["blocks"], d["par"]["commands"], d["palette"]["max_blocks"], "★ 도전" if d["kind"] == "challenge" else ""))
    coins = sum(1 for _, d in stages for e in d["entities"] if e["type"] == "coin")
    devices = sum(1 for _, d in stages for e in d["entities"] if e["type"] == "device")
    out.append("\n시작 방향 섞임(N · E). 별 기준: 모든 스테이지 `two_star_block_slack = 2`, `par.commands` 사용(GAME_DESIGN §7.2). 실행 한도: `max_commands = max(50, 3 × par.commands)`. "
               "보상: 일반은 Core 기본, s10은 도전 보상(30·50, 새 별당 10·10). 장치 %d대 · 코인 %d개(모두 par 경로 위 — `w2_build.py` 점검) · 보석 0. "
               "모든 스테이지 `goals.evaluate = on_program_end`(\"멈추는 것까지가 프로그램\" — CE EC-G4; `계속 반복` 안에서는 명령마다 목표 확인 — CE §5.10).\n" % (devices, coins))
    for i, (st, d) in enumerate(stages, 1):
        out.append(stage_section(i, st, d, ko, en, base, eng, srch.get(st["loc"])))
    out.append(section5(stages, base, eng, srch))
    out.append(open(os.path.join(HERE, "w2_tail.md"), encoding="utf-8").read().rstrip("\n") + "\n")
    return "\n".join(out)


def section5(stages, base, eng, srch):
    n = len(base)
    match = sum(1 for key in base if same(base[key], eng.get(key)))
    out = ["## 5. 검증 결과 (Phase 5 — 제품 엔진 대조 + 경계 있는 탐색)\n", "### 5.1 방법\n"]
    out.append("- **원본 → 모듈**: `PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --write`(스테이지 JSON 10 · 기준선 `out/w2_baseline.json` · 원본 규칙 점검 — 보드 짧은 변 ≥ 3 · 긴 변 ≤ 12(CT-T01, Q-P5-10) · `max_blocks ≥ par + 2`(도전 제외, QD-7) · 첫 해답 ★3 · 힌트 블록 ⊆ 팔레트 · 흐린 블록 ≤ ⌊par/2⌋ · 코인 = par 경로 위 · 해답 프로그램 검증) — `W2_BUILD RESULT: PASS`. `--check`는 모듈 파일 = 원본인지 본다.")
    out.append("- **제품 엔진 대조**: `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages res://modules/robo_factory/stages/ --out <파일>` → 결과 사본 `out/w2_engine.json` → `python3 w2_build.py --compare <파일>`(성공 · 실패 코드 · 블록 · 명령 · 경고 수 · 성공 때 끝 칸).")
    out.append("- **경계 있는 탐색**: `python3 w2_search.py`(결과 `out/w2_search.json`) — 먼저 자기 점검(빠른 해석기 = 기준선 `boko_sim.Runner` — 모든 기준 해답 + 스테이지마다 무작위 프로그램 300~1,500개, 어긋남 0), 그다음 ① 순서 블록만 ② 전수 ③ 중첩 없이 ④ `계속 반복` 없이.")
    out.append("- 모듈 검증·문장: `tools/ci/check_modules.sh --all --profile full`(실제 S-4 스캐너·훅 probe·씬 검사·F3 풀이 가능성·해금 사슬 세트 검사) · `python3 -I tools/development/content/check_module_texts.py modules/robo_factory`(키 129 · 글자 수 · 문장 수) — 결과는 작업 메모 `PHASE5_NOTES_C2.md`(목표 칩 4키 = `PHASE5_NOTES_CQ.md`).\n")
    out.append("### 5.2 결과 — 기준 해답 %d개, 제품 엔진과 기준선 %d/%d 일치\n" % (n, match, n))
    succ = sum(1 for r in base.values() if r["success"])
    out.append("성공 %d(그중 ★★★ %d) · 실패 예시 %d. 실패 코드는 `fell_void`(넘침·다리 없음·컨베이어 뒤 한 칸 더)와 `goals_not_met`(모자람) 두 가지. 스테이지별 표는 4절 각 스테이지.\n" % (
        succ, sum(1 for r in base.values() if r["success"] and r["stars"] == 3), n - succ))
    out.append("### 5.3 par 최적성 · 개념 필수성 (REQ-WORLD-016 — 시험한 범위만)\n")
    out.append("**탐색 범위**(모든 줄 공통): 블록 = 팔레트 블록(점프 제외 — 높이 0 보드에서 '앞으로(1)'과 결과·명령이 같다) · 걸음 1~(보드 긴 변 − 1) · `N번 반복` 횟수 2~20 · 중첩 깊이 제한 없음 · 명령 ≤ 스테이지 `max_commands`. "
               "**정규형**(빼도 최소가 바뀌지 않는 꼴): 같은 쪽 걸음 두 블록 잇기 · 앞뒤 걸음 잇기(컨베이어 없는 보드) · 돌기 상쇄·오른쪽 두 번(= 왼쪽 두 번)·세 번 돌기 · 손 두 번 잇기 · 돌기 다음 손(W2엔 앞 칸 상호작용 대상이 없어 손과 돌기 순서가 무관) · 반복 1번·0번 · 몸체가 블록 하나뿐인 반복 · 몸체가 반복 하나뿐인 반복(횟수 곱 > 20이면 다른 프로그램이지만 이 탐색은 뺐다) · 맨 바깥에서 아무것도 바꾸지 않는 손 · 첫 바퀴에 상태가 그대로인 반복. 맨 바깥 같은 상태에 (블록, 명령)이 더 나쁘게 오면 자른다(이어지는 동작은 상태로만 정해짐).\n")
    out.append("| 스테이지 | par | `max_blocks` | ① 순서 블록만 (≤ `max_blocks`) | ② 전수 (≤ par 블록, s10은 ≤ 8) | ③ 중첩 없이 (≤ `max_blocks`) | ④ `계속 반복` 없이 (≤ `max_blocks`, s10은 ≤ 8) |")
    out.append("|---|---|---|---|---|---|---|")
    for st, d in stages:
        sr = srch.get(st["loc"], {})
        l1 = sr.get("l1_only", {})
        ex = sr.get("exhaustive", {})
        nn = sr.get("no_nesting")
        nf = sr.get("no_forever")

        def cell(x, ok_text):
            if x is None:
                return "—"
            if x.get("found") is None:
                if x.get("timed_out"):
                    return "시간 한도(%s s) — 판정 못 함" % x.get("sec")
                if x.get("budget", 0) < d["palette"]["max_blocks"]:
                    return "≤ %d 없음 · %d까지는 시험 밖" % (x["budget"], d["palette"]["max_blocks"])
                return ok_text
            f = x["found"]
            return "%d / %d" % (f[0], f[1])
        exs = "—"
        if ex:
            exs = "%s (%s)" % (ex.get("verdict", ""), "%d / %d" % tuple(ex["found"][:2]) if ex.get("found") else "없음")
            if ex.get("budget", 0) < d["par"]["blocks"] and not ex.get("found"):
                exs += " — par %d 최소는 시험 밖" % d["par"]["blocks"]
        out.append("| %s | %d / %d | %d | %s | %s | %s | %s |" % (
            st["loc"], d["par"]["blocks"], d["par"]["commands"], d["palette"]["max_blocks"], cell(l1, "없음 ✅"), exs,
            cell(nn, "없음 ✅ 중첩 필수") if nn else "—", cell(nf, "없음 ✅ 계속 반복 필수") if nf else "—"))
    out.append("\n- **읽는 법**: ① \"없음\" = 반복 없이는 `max_blocks` 안에 못 푼다(모든 스테이지 — 반복 개념 필수). ② \"par 최소 증명\" = 블록 ≤ par인 모든 정규형 프로그램 중 사전식 최소가 par와 같다(par보다 블록이 적거나 같은 블록에 명령이 적은 풀이 없음). ③·④에 숫자가 있으면 그 개념 없이도 `max_blocks` 안에 풀린다 — 그 스테이지에서는 그 개념이 ★★★의 길이지 필수는 아니다(s07 바깥 반복만 9 · s08 `N번 반복`만 8 · s09 반복 둘 9 · `N번 반복` 중첩 7/24). **중첩 필수 = s06**(시험 범위 안). **s10의 `계속 반복`은 블록 ≤ 8까지만 시험했다**(파이썬 전수 탐색 시간 — 블록 8에 221 s, 한 블록마다 약 10배): 그 범위에 `계속 반복` 없는 풀이도, 아예 블록 ≤ 8인 풀이도 없다 — `max_blocks` 14까지 '계속 반복 필수'와 par 13 최소는 **증명하지 않았다**. 설계 근거(마지막 줄 뒤 내려가기가 섬 밖이라 `N번 반복`으로 감싸면 떨어짐 — `fail_repeat_twice`, 한 번 펼친 꼴은 21블록)와 함께 반례 찾기는 R-α 몫. 반복 개념 필수(REQ-WORLD-016 · GAME_DESIGN §5.1-4 기준 ①)는 10 스테이지 모두 완전 탐색으로 확인.")
    out.append("- 한계: 정규형 밖의 \"같은 결과·블록 더 많은\" 꼴은 최소를 바꾸지 못하므로 빼도 된다는 것이 근거다. 걸음·횟수 범위 밖(걸음 > 긴 변 − 1은 떨어지거나 같은 자리에 더 많은 명령 · 횟수 > 20은 블록 입력 상한 밖)은 원래 쓸 수 없다. **시간 한도에 걸린 칸은 \"판정 못 함\"**이고 \"없음\"으로 세지 않는다.\n")
    out.append("### 5.4 난이도 곡선 검사 (GAME_DESIGN §5.5 규칙 ①~④)\n")
    pars = {st["loc"]: d["par"]["blocks"] for st, d in stages}
    out.append("| 규칙 | 결과 |\n|---|---|")
    out.append("| ① 다음 섬 해금 스테이지 par ≤ 앞 스테이지 par × 1.5 | s09 %d ≤ s08 %d × 1.5 = %.1f ✅ (v0.2: 7 / 3 = 2.33배 ✗ — Q-P5-10, s08 재설계로 해소) |" % (
        pars["s09"], pars["s08"], pars["s08"] * 1.5))
    lows = [st["loc"] for st, d in stages if d["kind"] != "challenge" and d["palette"]["max_blocks"] < d["par"]["blocks"] + 2]
    out.append("| ② 도전 아닌 스테이지 `max_blocks ≥ par + 2` | %s (모두 par + 2, 도전 s10은 par + 1) |" % ("✅" if not lows else "✗ " + ", ".join(lows)))
    out.append("| ③ 새 블록 ≤ 2(2개면 사유) | ✅ s01 `repeat_times` 1 · s08 `repeat_forever` 1 · 나머지 0(`wait`는 빠짐 — 1절) |")
    out.append("| ④ 개념 도입 스테이지 par ≤ 앞 월드 도전 par × 2/3 | s01 %d ≤ W1 s12 13 × 2/3 ≈ 8.7 ✅ |\n" % pars["s01"])
    out.append("par 흐름(블록): " + " → ".join("%s %d" % (st["loc"], d["par"]["blocks"]) for st, d in stages) + ".\n")
    return "\n".join(out)


if __name__ == "__main__":
    doc = build()
    if "--check" in sys.argv:
        cur = open(DOC, encoding="utf-8").read()
        print("W2_DOC RESULT: %s" % ("PASS" if cur == doc else "FAIL (다시 만들기: python3 w2_doc.py)"))
        sys.exit(0 if cur == doc else 1)
    with open(DOC, "w", encoding="utf-8") as f:
        f.write(doc)
    print("W2_DOC written %d bytes" % len(doc.encode("utf-8")))
