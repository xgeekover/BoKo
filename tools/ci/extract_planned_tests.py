#!/usr/bin/env python3
"""C4 계획 테스트 ID 추출 (TEST_PLAN §5.2, ADR-0021 결정 4). 문서가 정본이다 — 표의 첫 열에서 ID를 뽑는다.

원천(§5.2): CODING_ENGINE §13 · MODULE_SYSTEM §12.3(`MT-011~021` 범위 포함) · UI_UX_SPEC §11.2 · TEST_PLAN §3.1~§3.15.
각 ID 속성: 출처(문서·절·줄), 적용 Phase, conditional(채택 전 기능), 실행 모드(headless | windowed).
  적용 Phase = 그 표에 Phase 열이 있으면 그 칸의 첫 `P<n>`, 없으면 TEST_PLAN §2 매핑 표의 스위트 Phase(구현 Phase — 아래 PHASE_BY_PREFIX,
  §2 표의 예외 줄은 PHASE_EXCEPTIONS). 이 대응표는 §2 표를 옮긴 것이다(PHASE1_NOTES N-16).
R4 추출 자기 검증: 문서가 스스로 적은 합계(CE "합계 N개", MS "= N케이스", TEST_PLAN §3.0 합계·UX-A 수·전체 합)와 추출 개수가 같아야 한다.
출력: --out <planned_tests.json>. 표준 출력 마지막 줄 `PLANNED_TESTS RESULT: PASS|FAIL total=<n> r4=<pass|fail>`.
실행: python3 -I tools/ci/extract_planned_tests.py --repo <root> --out <file>
"""
import json
import os
import re
import sys

SOURCES = [
    # (key, path, section start regex, section end regex, id regex)
    ("CE", "docs/coding-system/CODING_ENGINE.md", r"^## 13\.", r"^## 14\.", r"^(REG|PM|PV|VM|CD|SIM|EC|DBG|INST)-T\d+$"),
    ("MS", "docs/module-system/MODULE_SYSTEM.md", r"^### 12\.3", r"^## 13\.", r"^MT-\d{3}(~\d{3})?$"),
    ("UX", "docs/game-design/UI_UX_SPEC.md", r"^### 11\.2", r"^### 11\.3", r"^UX-A\d{2}$"),
    ("TP", "docs/quality/TEST_PLAN.md", r"^### 3\.1 ", r"^### 3\.16",
     r"^((SC|ST|RW|SD|LK|ES|PS|L10N|LG|LC|PB|CT)-T\d{2}|IT-(CE|SM|MR|SL|LO)-\d{2}|SELF-\d{2}|SCN-\d{2})$"),
]

# TEST_PLAN §2.1·§2.2·§2.4 스위트 Phase(구현 Phase)
PHASE_BY_PREFIX = {
    "REG": 3, "PM": 3, "PV": 3, "VM": 3, "CD": 3, "SIM": 3, "EC": 3, "DBG": 3, "INST": 3,
    "UX-A": 3, "SC": 3, "ST": 4, "RW": 4, "SD": 1, "IT-CE": 3, "IT-SM": 4, "IT-MR": 4, "IT-SL": 1, "IT-LO": 1,
    "LK": 1, "ES": 3, "PS": 1, "L10N": 1, "LG": 1, "LC": 1, "SELF": 1, "PB": 2, "SCN": 2, "CT": 4,
}
# MODULE_SYSTEM 그룹별(§2.4 표): M = P5, 나머지 P4, MT-067 = P1(SemVer)
MT_P5 = set(range(160, 172))
PHASE_EXCEPTIONS = {
    "SD-T24": 8,                       # 실제 Windows rename — P8
    "IT-SL-07": 6, "IT-SL-08": 6,      # REQ-PROC-162
    "IT-SL-09": 4, "IT-SL-10": 4,      # ENDING 중 종료
    "IT-LO-02": 4,                     # 모듈 화면
    "MT-067": 1,                       # SemVer 단위(P1)
}
CONDITIONAL = {"INST-T01": "D-018 즉시 실행 채택 시", "INST-T02": "D-018 즉시 실행 채택 시", "RW-T08": "끈기 보너스 채택 시"}
# 실행 모드 예외(문서 이름 칸에 `(창 모드)` 표기가 아직 없는 Queen 결정) — 정본에 표기가 들어오면 지운다(그때 redundant 경고가 뜬다)
MODE_EXCEPTIONS: dict = {}           # 비어 있음 — IT-LO-08은 TEST_PLAN v0.7.1이 이름 칸에 "(창 모드)"를 적어 예외가 필요 없어졌다(P1-H H-2)
WINDOWED_HINT = re.compile(r"창 모드|\(창\)|windowed", re.I)


def prefix_of(id_):
    m = re.match(r"^(IT-[A-Z]{2}|UX-A|[A-Z0-9]+?)-?T?\d+$", id_)
    if id_.startswith("UX-A"):
        return "UX-A"
    if id_.startswith("IT-"):
        return id_[:5]
    if id_.startswith("SELF-"):
        return "SELF"
    if id_.startswith("SCN-"):
        return "SCN"
    return id_.split("-")[0] if m else id_.split("-")[0]


def default_phase(id_):
    if id_ in PHASE_EXCEPTIONS:
        return PHASE_EXCEPTIONS[id_]
    if id_.startswith("MT-"):
        return 5 if int(id_[3:]) in MT_P5 else 4
    return PHASE_BY_PREFIX.get(prefix_of(id_), 9)


def split_row(line):
    return [c.strip() for c in line.strip().strip("|").split("|")]


def extract(repo):
    planned = []
    counts = {}
    for key, rel, start, end, id_pat in SOURCES:
        path = os.path.join(repo, rel)
        with open(path, encoding="utf-8") as f:
            lines = f.read().split("\n")
        on = False
        header = None
        last_header = None
        section = ""
        n = 0
        for i, line in enumerate(lines, start=1):
            if re.match(start, line):
                on = True
            elif on and re.match(end, line):
                on = False
            if not on:
                continue
            if line.startswith("#"):
                section = line.lstrip("#").strip()
                header = None
                continue
            if not line.startswith("|"):
                header = None if line.strip() == "" else header
                continue
            cells = split_row(line)
            first_cell = cells[0].replace("**", "").replace("`", "")
            if header is None and not re.match(id_pat, first_cell):
                header = cells
                continue
            if header is None:
                header = last_header   # 빈 줄로 끊긴 같은 표의 이어지는 행(머리 없음 — 예: TEST_PLAN §3.11 LC-T18~)
            if set("".join(cells)) <= set("-: "):
                continue
            first = cells[0].replace("**", "").replace("`", "")
            if not re.match(id_pat, first):
                continue
            last_header = header
            phase_cell = ""
            if header and "Phase" in header:
                idx = header.index("Phase")
                phase_cell = cells[idx] if idx < len(cells) else ""
            ids = [first]
            m = re.match(r"^MT-(\d{3})~(\d{3})$", first)
            if m:
                ids = ["MT-%03d" % k for k in range(int(m.group(1)), int(m.group(2)) + 1)]
            name_cell = cells[1] if len(cells) > 1 else ""
            # 이름 칸의 `(P4)`·`(창 모드)` 표기(TEST_PLAN §3.7·§3.9)는 그 ID의 Phase·모드다
            name_phase = re.search(r"\(P(\d)\)", name_cell)
            if key == "UX":
                windowed = bool(WINDOWED_HINT.search(line))
            else:
                windowed = "(창 모드)" in name_cell
            for id_ in ids:
                pm = re.search(r"P(\d)", phase_cell)
                phase = int(pm.group(1)) if pm else (int(name_phase.group(1)) if name_phase else default_phase(id_))
                if id_ in PHASE_EXCEPTIONS:
                    phase = PHASE_EXCEPTIONS[id_]
                mode = "windowed" if windowed else "headless"
                if id_ in MODE_EXCEPTIONS:
                    if MODE_EXCEPTIONS[id_] == mode:
                        print("WARN mode exception for %s is redundant (document already says %s) — remove it from MODE_EXCEPTIONS" % (id_, mode))
                    mode = MODE_EXCEPTIONS[id_]
                planned.append({
                    "id": id_, "source": rel, "section": section, "line": i, "phase": phase,
                    "conditional": CONDITIONAL.get(id_, ""),
                    "mode": mode,
                    "name": test_name(name_cell),
                })
                n += 1
        counts[key] = n
    return planned, counts


def test_name(name_cell):
    """이름 칸의 첫 백틱 쌍 안 `test_…` 이름만(S-OBS — Queen D-065 Q17 (a)): 뒤에 붙은 `(P3)`·`(창 모드)`·`(**조건부** …)` 표기는 이름이 아니다.
    v0.7.8까지는 앞뒤 백틱만 떼어 꼬리가 이름에 붙었다(예: SCN-03 "test_block_editor_drag_and_tap` (P3) (창 모드)"). 백틱으로 시작하지 않는 칸 = ""."""
    m = re.match(r"^`(test_[^`]*)`", name_cell)
    return m.group(1) if m else ""


def declared_totals(repo):
    def read(rel):
        with open(os.path.join(repo, rel), encoding="utf-8") as f:
            return f.read()
    out = {}
    ce = re.search(r"\*\*합계 (\d+)개\*\*", read("docs/coding-system/CODING_ENGINE.md"))
    out["CE"] = int(ce.group(1)) if ce else None
    ms = re.search(r"= \*\*(\d+)케이스\*\*", read("docs/module-system/MODULE_SYSTEM.md"))
    out["MS"] = int(ms.group(1)) if ms else None
    tp_text = read("docs/quality/TEST_PLAN.md")
    s30 = tp_text.find("### 3.0 ")
    s31 = tp_text.find("### 3.1 ", s30)
    tp = re.search(r"^\| \*\*합계\*\* \| \| \*\*(\d+)\*\* \|", tp_text[s30:s31], re.M) if s30 >= 0 else None
    out["TP"] = int(tp.group(1)) if tp else None
    ux = re.search(r"UI_UX_SPEC UX-A (\d+) \+ 이 문서 \d+ = \*\*(\d+)\*\*", tp_text)
    out["UX"] = int(ux.group(1)) if ux else None
    out["ALL"] = int(ux.group(2)) if ux else None
    return out


def main(argv):
    repo = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    out_path = ""
    i = 1
    while i < len(argv):
        if argv[i] == "--repo":
            repo = os.path.abspath(argv[i + 1]); i += 2
        elif argv[i] == "--out":
            out_path = argv[i + 1]; i += 2
        else:
            print("usage: extract_planned_tests.py [--repo <dir>] --out <file>", file=sys.stderr)
            return 2
    planned, counts = extract(repo)
    declared = declared_totals(repo)
    r4 = {}
    ok = True
    for key in ("CE", "MS", "UX", "TP"):
        good = declared.get(key) is not None and declared[key] == counts.get(key)
        r4[key] = {"declared": declared.get(key), "extracted": counts.get(key), "pass": good}
        ok = ok and good
    total = len(planned)
    r4["ALL"] = {"declared": declared.get("ALL"), "extracted": total, "pass": declared.get("ALL") == total}
    ok = ok and r4["ALL"]["pass"]
    dup = sorted({p["id"] for p in planned if sum(1 for q in planned if q["id"] == p["id"]) > 1})
    if dup:
        ok = False
    doc = {"format": "boko.planned_tests", "total": total, "counts": counts, "declared": declared, "r4": r4,
           "r4_pass": ok, "duplicate_planned_ids": dup, "ids": planned}
    if out_path:
        with open(out_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(doc, f, ensure_ascii=False, indent=1)
            f.write("\n")
    for key, v in r4.items():
        print("R4 %-3s declared=%s extracted=%s %s" % (key, v["declared"], v["extracted"], "ok" if v["pass"] else "MISMATCH"))
    print("PLANNED_TESTS RESULT: %s total=%d r4=%s" % ("PASS" if ok else "FAIL", total, "pass" if ok else "fail"))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
