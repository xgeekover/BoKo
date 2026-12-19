#!/usr/bin/env python3
"""C8 "있어야 할 테스트" 대조 (TEST_PLAN §5, ADR-0021 결정 4·5). 계획 ID ↔ 소스 태그(`## @test-id`) ↔ 이번 실행 XML.

R1 존재   — 이번 Phase까지 요구되는 계획 ID(phase ≤ N, 조건부면 채택된 것만)가 tests/** 소스에 태그로 있다.
R2 유일·정합 — 한 ID가 두 함수에 없음 · 태그된 ID는 계획에 있거나 허용 접두(BUG-·TP-SOLVE) · 태그는 `func test_` 바로 위 주석 블록에.
             계획 ID처럼 생긴 오타(`^[A-Z]{2,6}(-[A-Z]{2})?-T?\\d{2,3}$`, 계획에 없음)는 실패(ID-5).
R3 실행·통과 — 태그된 ID의 함수가 이번 XML에 <testcase name=… classname=…>로 있고 failure·error·skipped가 없다.
             (창 모드 ID는 W1 XML에서 — headless 실행만 했으면 "창 모드 미실행"으로 R3 실패. 요구되는 ID에만 적용)
             (P7-T — TEST_PLAN §5.6 v0.7.29: 파일이 tests/ui/ 아래인 BUG-* 태그도 W1 XML `gdunit_wnd`에서 찾는다. 없으면 `BUG-NNNN(windowed)`)
R4 추출 개수 — planned_tests.json의 r4_pass(문서 합계 = 추출 수).
R5 동적 케이스 — TP-SOLVE 케이스 수 = C7 S1의 스테이지 수(모듈 CLI가 없는 Phase 4 전에는 해당 없음), `수정됨` 이상 BUG-*는 R1·R3
             (tests/ui/ 태그는 gdunit_wnd에서 — r5_detail.bugs[].source = "gdunit_wnd").
면제: tests/waivers.json(승인자 = 사용자). 면제된 ID는 통과로 세지 않고 따로 보인다. 채택 상태: tests/plan_decisions.json.
사라진 계획 ID(§5.3 끝 — 수정 라운드 B-11): 가장 최근 게이트 증거 `docs/phase-reports/evidence/P<N>/<run_id>/planned_tests.json`
  (Phase 번호가 가장 큰 것, 같으면 run_id가 가장 늦은 것 — tools/ci/save_gate_evidence.py가 남긴다)의 ID 중 이번 계획 목록에 없는 것을
  `removed_since_last_gate`에 적고 `WARN removed_since_last_gate …` 줄로 보고한다(경고 — 판정은 바꾸지 않는다. 계획 축소는 문서 변경 이력으로만).
--phase 0(기본) = 요구 집합 없음(R1 공집합) — 매 작업 단위 실행용. Phase 게이트는 --phase N(PHASE1_NOTES N-14).
출력: <run_dir>/required_tests.json(§5.4 꼴) · 마지막 줄 `REQUIRED_TESTS RESULT: PASS|FAIL phase=<N> required=<r> missing=<m> failed=<f>`.
실행: python3 -I tools/ci/check_required_tests.py <run_dir> --phase N [--repo <root>]
"""
import glob
import json
import os
import re
import sys
import xml.etree.ElementTree as ET

TYPO_RE = re.compile(r"^[A-Z]{2,6}(-[A-Z]{2})?-T?\d{2,3}$")
TAG_RE = re.compile(r"^\s*##\s*@test-id\s+(.+?)\s*$")
FUNC_RE = re.compile(r"^func\s+(test_\w+)\s*\(")
TEST_ROOTS = ["tests/unit", "tests/integration", "tests/module", "tests/scenario", "tests/ui", "tests/performance"]
WINDOWED_BUG_ROOT = "tests/ui/"   # 이 아래 파일의 BUG-* 태그는 R3 · R5를 gdunit_wnd(W1 XML)에서 찾는다(TEST_PLAN §5.6 v0.7.29 — judge_ci.py WINDOWED_SUITE_ROOTS와 같은 폴더)


def expand(token):
    """`A..B` 범위(같은 접두어·숫자 연속, TEST_PLAN §5.1 ID-2) → ID 목록"""
    token = token.strip()
    if ".." not in token:
        return [token]
    a, b = token.split("..", 1)
    ma = re.match(r"^(.*?)(\d+)$", a.strip())
    mb = re.match(r"^(.*?)(\d+)$", b.strip())
    if ma and mb and (mb.group(1) in ("", ma.group(1))):
        width = len(ma.group(2))
        return ["%s%0*d" % (ma.group(1), width, k) for k in range(int(ma.group(2)), int(mb.group(2)) + 1)]
    return [token]


def scan_sources(repo):
    """→ tags: list of {id, file, line, func, classname}, problems: list of str (R2 placement)"""
    tags = []
    problems = []
    for root in TEST_ROOTS:
        base = os.path.join(repo, root)
        if not os.path.isdir(base):
            continue
        for dirpath, dirnames, filenames in os.walk(base):
            if os.path.exists(os.path.join(dirpath, ".gdignore")):
                dirnames[:] = []
                continue
            dirnames[:] = sorted(d for d in dirnames if not d.startswith("."))
            for name in sorted(filenames):
                if not name.endswith(".gd"):
                    continue
                full = os.path.join(dirpath, name)
                rel = os.path.relpath(full, repo).replace(os.sep, "/")
                with open(full, encoding="utf-8", errors="replace") as f:
                    lines = f.read().split("\n")
                pending = []   # (line, ids)
                for i, line in enumerate(lines, start=1):
                    tm = TAG_RE.match(line)
                    if tm:
                        ids = []
                        for tok in tm.group(1).split(","):
                            ids.extend(expand(tok))
                        pending.append((i, ids))
                        continue
                    if line.strip().startswith("##") and pending:
                        continue   # 같은 주석 블록 안 다른 설명 줄
                    fm = FUNC_RE.match(line)
                    if fm and pending:
                        for (ln, ids) in pending:
                            for id_ in ids:
                                tags.append({"id": id_, "file": rel, "line": ln, "func": fm.group(1),
                                             "classname": os.path.splitext(rel)[0]})
                        pending = []
                        continue
                    if pending:
                        for (ln, ids) in pending:
                            problems.append("%s:%d tag %s is not directly above func test_" % (rel, ln, ",".join(ids)))
                        pending = []
                for (ln, ids) in pending:
                    problems.append("%s:%d tag %s is not directly above func test_" % (rel, ln, ",".join(ids)))
    return tags, problems


def read_xml_cases(run_dir, sub):
    """→ {("<package>/<suite>", testcase name): status} status ∈ passed|failed|skipped (GdUnit4 XML: package = 폴더, suite = 파일 줄기)"""
    out = {}
    for path in glob.glob(os.path.join(run_dir, sub, "**", "results.xml"), recursive=True):
        try:
            tree = ET.parse(path)
        except ET.ParseError:
            continue
        for suite in tree.iter("testsuite"):
            suite_key = (suite.get("package", "").strip("/") + "/" + suite.get("name", "")).lstrip("/")
            for tc in suite.iter("testcase"):
                status = "passed"
                if tc.find("failure") is not None or tc.find("error") is not None:
                    status = "failed"
                elif tc.find("skipped") is not None:
                    status = "skipped"
                out[(suite_key, tc.get("name", ""))] = status
    return out


def last_gate_planned(repo):
    """→ (상대 경로 | None, 그 증거의 계획 ID 집합). 증거 폴더 이름: P<N>/<run_id>/ (run_id는 UTC 시각으로 시작 — 사전순 = 시간순)."""
    root = os.path.join(repo, "docs", "phase-reports", "evidence")
    best = None
    if os.path.isdir(root):
        for pdir in os.listdir(root):
            m = re.match(r"^P(\d+)$", pdir)
            if not m or not os.path.isdir(os.path.join(root, pdir)):
                continue
            for rid in os.listdir(os.path.join(root, pdir)):
                f = os.path.join(root, pdir, rid, "planned_tests.json")
                if os.path.isfile(f):
                    key = (int(m.group(1)), rid)
                    if best is None or key > best[0]:
                        best = (key, f)
    if best is None:
        return None, set()
    doc = load_json(best[1], None)
    ids = {p.get("id") for p in (doc or {}).get("ids", []) if isinstance(p, dict) and p.get("id")}
    return os.path.relpath(best[1], repo).replace(os.sep, "/"), ids


def load_json(path, default):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def main(argv):
    if len(argv) < 2:
        print("usage: check_required_tests.py <run_dir> [--phase N] [--repo <dir>]", file=sys.stderr)
        return 2
    run_dir = os.path.abspath(argv[1])
    repo = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    phase = 0
    i = 2
    while i < len(argv):
        if argv[i] == "--phase":
            phase = int(argv[i + 1]); i += 2
        elif argv[i] == "--repo":
            repo = os.path.abspath(argv[i + 1]); i += 2
        else:
            print("unknown arg " + argv[i], file=sys.stderr); return 2
    planned_doc = load_json(os.path.join(run_dir, "planned_tests.json"), None)
    if planned_doc is None:
        print("REQUIRED_TESTS RESULT: FAIL phase=%d reason=no_planned_tests_json" % phase)
        return 1
    planned = {p["id"]: p for p in planned_doc["ids"]}
    decisions = load_json(os.path.join(repo, "tests", "plan_decisions.json"), {}).get("decisions", {})
    waivers = load_json(os.path.join(repo, "tests", "waivers.json"), {}).get("waivers", [])
    waived = {w["id"]: w for w in waivers if isinstance(w, dict) and w.get("approved_by") and int(w.get("expires_phase", 0)) >= phase}
    tags, placement = scan_sources(repo)
    xml_headless = read_xml_cases(run_dir, "gdunit")
    xml_windowed = read_xml_cases(run_dir, "gdunit_wnd")

    def adopted(p):
        if not p["conditional"]:
            return True
        key = p["id"] if p["id"] in decisions else p["id"].split("-")[0]
        return decisions.get(key) == "adopted"

    required = sorted(pid for pid, p in planned.items() if p["phase"] <= phase and adopted(p))
    pending = sorted(pid for pid, p in planned.items() if p["conditional"] and not adopted(p))
    by_id = {}
    for t in tags:
        by_id.setdefault(t["id"], []).append(t)
    duplicates = sorted(pid for pid, ts in by_id.items() if len(ts) > 1)
    orphan = sorted(pid for pid in by_id if pid not in planned and not pid.startswith("BUG-") and pid != "TP-SOLVE")
    typo = orphan   # 계획에 없는 ID — 계획 ID 꼴(TYPO_RE)이면 오타, 아니면 알 수 없는 표기: 둘 다 R2 실패(ID-5)
    missing = [pid for pid in required if pid not in by_id and pid not in waived]
    def windowed(pid, p, t):
        """창 모드 결과(gdunit_wnd)에서 찾을 태그인가: 계획 ID는 계획의 mode, 결함 회귀 BUG-*는 파일 자리(tests/ui/ — TEST_PLAN §5.6 v0.7.29)"""
        if p:
            return p.get("mode") == "windowed"
        return pid.startswith("BUG-") and t["file"].startswith(WINDOWED_BUG_ROOT)

    not_executed, failed, executed_passed = [], [], []
    for pid, ts in sorted(by_id.items()):
        p = planned.get(pid, {})
        for t in ts:
            key = (t["classname"], t["func"])
            wnd = windowed(pid, p, t)
            src = xml_windowed if wnd else xml_headless
            status = src.get(key)
            if status is None:
                if pid in required or not p:
                    not_executed.append(pid + "(windowed)" if wnd else pid)
            elif status != "passed":
                failed.append(pid)
            elif pid in required:
                executed_passed.append(pid)
    # R5 — TP-SOLVE = S1 스테이지 수(C7), BUG-* 회귀
    solv = load_json(os.path.join(run_dir, "solvability.json"), {})
    r5 = {"tp_solve": "not_applicable" if solv.get("status") == "not_applicable" else "checked", "bugs": []}
    r5_pass = True
    if solv.get("status") not in (None, "not_applicable"):
        solve_tags = len(by_id.get("TP-SOLVE", []))
        stages = solv.get("stage_list_total", 0)
        if stages > 0 and solve_tags == 0:
            r5_pass = False
        r5["tp_solve_tagged_functions"] = solve_tags
    defects = os.path.join(repo, "docs", "quality", "defects")
    if os.path.isdir(defects):
        for name in sorted(os.listdir(defects)):
            m = re.match(r"^(BUG-\d{4})\.md$", name)
            if not m:
                continue
            with open(os.path.join(defects, name), encoding="utf-8") as f:
                body = f.read()
            if re.search(r"상태[^\n]*(수정됨|검증됨|닫힘)", body):
                bid = m.group(1)
                ts = by_id.get(bid, [])
                ok = bool(ts) and all((xml_windowed if windowed(bid, {}, t) else xml_headless).get((t["classname"], t["func"])) == "passed"
                                      for t in ts)
                entry = {"id": bid, "ok": ok}
                if any(windowed(bid, {}, t) for t in ts):
                    entry["source"] = "gdunit_wnd"   # 창 BUG 태그(tests/ui/) — W1 XML에서 찾음. headless만 돈 실행이면 ok=false(R3 not_executed와 같은 까닭)
                r5["bugs"].append(entry)
                r5_pass = r5_pass and ok
    gate_path, gate_ids = last_gate_planned(repo)
    removed = sorted(gate_ids - set(planned))
    r1 = not missing
    r2 = not duplicates and not typo and not placement
    r3 = not failed and not [x for x in not_executed]
    r4 = bool(planned_doc.get("r4_pass"))
    result = "PASS" if (r1 and r2 and r3 and r4 and r5_pass) else "FAIL"
    doc = {
        "phase": phase, "planned_total": len(planned), "required": len(required), "conditional_pending": pending,
        "found_in_source": len([pid for pid in required if pid in by_id]), "executed_passed": len(set(executed_passed)),
        "tagged_total": len(by_id),
        "missing_in_source": missing, "not_executed": sorted(set(not_executed)), "failed": sorted(set(failed)),
        "orphan_or_typo_ids": typo, "duplicate_ids": duplicates, "tag_placement_problems": placement,
        "waived": [waived[w] for w in sorted(waived)], "removed_since_last_gate": removed, "last_gate_evidence": gate_path,
        "r1": r1, "r2": r2, "r3": r3, "r4": r4, "r5": r5_pass, "r5_detail": r5, "result": result,
    }
    with open(os.path.join(run_dir, "required_tests.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
        f.write("\n")
    for k in ("r1", "r2", "r3", "r4", "r5"):
        print("%s %s" % (k.upper(), "PASS" if doc[k] else "FAIL"))
    if missing:
        print("missing_in_source: " + ", ".join(missing[:40]) + (" …" if len(missing) > 40 else ""))
    for k in ("not_executed", "failed", "orphan_or_typo_ids", "duplicate_ids", "tag_placement_problems"):
        if doc[k]:
            print("%s: %s" % (k, ", ".join(doc[k][:40])))
    bad_bugs = [b["id"] + ("(windowed)" if b.get("source") == "gdunit_wnd" else "") for b in r5["bugs"] if not b["ok"]]
    if bad_bugs:
        print("r5_bugs_not_passed: " + ", ".join(bad_bugs[:40]))
    if removed:
        print("WARN removed_since_last_gate (vs %s): %s" % (gate_path, ", ".join(removed[:40]) + (" …" if len(removed) > 40 else "")))
    print("REQUIRED_TESTS RESULT: %s phase=%d required=%d missing=%d failed=%d" % (result, phase, len(required), len(missing), len(doc["failed"])))
    return 0 if result == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
