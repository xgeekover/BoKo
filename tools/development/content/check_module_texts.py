#!/usr/bin/env python3
"""모듈 문장 점검(P4-C 작성 보조 — 게이트 판정 도구가 아니다).

모듈 폴더 하나의 locales/*.json을 읽어
  ① 로케일끼리 키 집합이 같고 값이 비지 않았는지
  ② manifest·world.json·stages/*.json이 부르는 키가 모두 있는지, 아무도 부르지 않는 키는 허용 꼴
     (`stage.<local>.new_block` — DATA_MODEL §3.2 선택 키, `cutscene.<script_id>.<n>` — 훅 대체 자막)뿐인지
  ③ 글자 수 상한(UI_UX_SPEC §1.3 범주를 모듈 키 접두로 옮긴 아래 RULES — 정본은 §1.3 표)과
     UX-R13(아이에게 하는 말: ko 한 문장 ≤ 30자, 한 말풍선 ≤ 2문장)
을 본다. 자리표시자 `{x}`는 2자로 센다(§1.3 세는 법). 정식 판정은 UX-A07·A11(P4부터 모듈 문장도 — Queen D-074 E-9)과
모듈 검증 G9(MT-130~137)가 한다. 이 도구의 RULES는 `tools/development/text_limits.json`에 모듈 범주가 생기면 그것으로 바꾼다.

실행: python3 -I tools/development/content/check_module_texts.py <모듈 폴더>
출력: 위반마다 `TEXT_VIOLATION <locale> <key> <내용>`, 끝 줄 `MODULE_TEXTS RESULT: PASS|FAIL keys=<n> violations=<m>` → 종료 0 | 1.
"""
import glob
import json
import os
import re
import sys

# (키 꼬리 정규식 — 네임스페이스 뒤, 범주, ko 상한, en 상한, 아이에게 하는 말인가)
RULES = [
    (r"^world\.name$", "title", 12, 28, False),
    (r"^world\.(description|tagline)$", "summary", 30, 64, True),
    (r"^(stage|mission)\.[a-z0-9_]+\.title$", "title", 12, 28, False),
    (r"^stage\.[a-z0-9_]+\.briefing$", "briefing", 30, 64, True),
    (r"^stage\.[a-z0-9_]+\.goal\.[a-z0-9_]+$", "goal_label", 30, 64, True),   # (P5-I0) 목표 칩 label_key — text_limits goal_label
    (r"^stage\.[a-z0-9_]+\.hint\.[0-9]+$", "hint", 50, 110, True),
    (r"^stage\.[a-z0-9_]+\.(success|new_block)$", "bubble", 40, 90, True),
    (r"^tutorial\.[a-z0-9_]+\.[0-9]+$", "bubble", 40, 90, True),
    (r"^mission\.[a-z0-9_]+\.(intro|outro)\.[0-9]+$", "bubble", 40, 90, True),
    (r"^npc\.[a-z0-9_]+\.(idle\.[0-9]+|board_line)$", "bubble", 40, 90, True),
    (r"^cutscene\.[a-z0-9_]+\.[0-9]+$", "bubble", 40, 90, True),
    (r"^(npc|cos)\.[a-z0-9_]+\.name$", "name", 8, 18, False),
    (r"^ach\.[a-z0-9_]+\.name$", "title", 12, 28, False),
    (r"^(ach|cos)\.[a-z0-9_]+\.desc$", "summary", 30, 64, True),
    (r"^obj\.[a-z0-9_]+\.(title|desc)$", "summary", 30, 64, True),
]
OPTIONAL = [r"^stage\.[a-z0-9_]+\.new_block$", r"^cutscene\.[a-z0-9_]+\.[0-9]+$"]
SENTENCE_KO_MAX = 30
SENTENCES_MAX = 2
PLACEHOLDER = re.compile(r"\{[a-z_]+\}")


def length(text):
    return len(PLACEHOLDER.sub("xx", text))


def sentences(text):
    parts = re.split(r"(?<=[.?!])\s+", text.strip())
    return [p for p in parts if p]


def collect_refs(root, module_id):
    refs = set()

    def walk(v):
        if isinstance(v, dict):
            for k, x in v.items():
                if isinstance(x, str) and (k.endswith("_key") or k in ("display_name", "description")):
                    refs.add(x)
                elif isinstance(x, list) and k.endswith("_keys"):
                    refs.update(s for s in x if isinstance(s, str))
                else:
                    walk(x)
        elif isinstance(v, list):
            for x in v:
                walk(x)

    with open(os.path.join(root, "manifest.json"), encoding="utf-8") as f:
        man = json.load(f)
    refs.add(man["display_name"])
    refs.add(man["description"])
    with open(os.path.join(root, man.get("world_file", "world.json")), encoding="utf-8") as f:
        walk(json.load(f))
    for p in sorted(glob.glob(os.path.join(root, "stages", "*.json"))):
        with open(p, encoding="utf-8") as f:
            walk(json.load(f))
    return {r for r in refs if r.startswith(module_id + ".")}, man


def main(argv):
    if not argv:
        print(__doc__)
        return 2
    root = argv[0].rstrip("/")
    module_id = os.path.basename(root)
    refs, man = collect_refs(root, module_id)
    cats = {}
    viol = []
    for loc in man["supported_locales"]:
        with open(os.path.join(root, "locales", loc + ".json"), encoding="utf-8") as f:
            cats[loc] = json.load(f)["messages"]
    locs = sorted(cats)
    base = set(cats[locs[0]])
    for loc in locs[1:]:
        for k in sorted(base ^ set(cats[loc])):
            viol.append((loc, k, "key set differs between locales"))
    for k in sorted(refs - base):
        viol.append(("*", k, "referenced but missing"))
    for k in sorted(base - refs):
        tail = k[len(module_id) + 1:]
        if not any(re.match(p, tail) for p in OPTIONAL):
            viol.append(("*", k, "not referenced and not an optional key form"))
    for loc in locs:
        for k, v in sorted(cats[loc].items()):
            tail = k[len(module_id) + 1:] if k.startswith(module_id + ".") else None
            if tail is None:
                viol.append((loc, k, "foreign namespace"))
                continue
            if not isinstance(v, str) or not v.strip():
                viol.append((loc, k, "empty value"))
                continue
            rule = next((r for r in RULES if re.match(r[0], tail)), None)
            if rule is None:
                viol.append((loc, k, "no length category"))
                continue
            _, cat, ko_max, en_max, talk = rule
            cap = ko_max if loc == "ko" else en_max
            if length(v) > cap:
                viol.append((loc, k, "%s %d > %d" % (cat, length(v), cap)))
            if talk:
                ss = sentences(v)
                if len(ss) > SENTENCES_MAX:
                    viol.append((loc, k, "%d sentences > %d" % (len(ss), SENTENCES_MAX)))
                if loc == "ko":
                    for s in ss:
                        if length(s) > SENTENCE_KO_MAX:
                            viol.append((loc, k, "sentence %d > %d: %s" % (length(s), SENTENCE_KO_MAX, s)))
    for loc, k, msg in viol:
        print("TEXT_VIOLATION %s %s %s" % (loc, k, msg))
    print("MODULE_TEXTS RESULT: %s keys=%d violations=%d" % ("PASS" if not viol else "FAIL", len(base), len(viol)))
    return 0 if not viol else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
