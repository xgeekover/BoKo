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
이름표만 먼저(D-206 — 시험을 돌리지 않고 몇 초): python3 -I tools/ci/check_required_tests.py --tags --phase N
  R1(빠진 ID) · R2(중복 · 고아 · 자리) · R4(계획 목록) · 고친 결함에 이름표가 있는지를 원본 글로만 본다. 게이트가 세 시간 뒤에 여기서 떨어지지 않게
  run_windowed_gate.sh가 시작할 때 부른다. 마지막 줄 `TEST_TAGS RESULT: PASS|FAIL …`. 시험을 돌린 증거가 아니다 — 판정은 그대로 위의 것.
E 게이트 최소판(§5.6 v0.7.29 — P7-T, CI 단계 아님 · Phase 보고서를 쓸 때): 기록 파일 · 필수 칸이 **있는지만** 본다(값 · 판정은 사람).
  python3 -I tools/ci/check_required_tests.py --evidence --phase 7 [--repo <root>] [--out <file.json>]
  → 줄 `EVIDENCE_ITEM …` · `EVIDENCE_ROW …` · 마지막 줄 `REQUIRED_EVIDENCE RESULT: COMPLETE|INCOMPLETE|NO_SPEC …`(종료 0 = COMPLETE만). 명세 = 아래 EVIDENCE_SPEC.
  json 항목은 `format` + (있으면) `keys`의 점 경로 칸이 허용 값 가운데 하나인지 본다 — PT02 `overall.verdict`(P7-T2 — Queen D-157 Q-P-3 · D-144 ④:
  게이트 값 칸이 없거나 값이 MET · NOT_MET · UNDECIDABLE · NO_DATA 밖이면 INCOMPLETE, missing_fields = ["overall.verdict"]).
E 게이트 Phase 8(§5.6 v0.7.35 — P8-T, `--evidence --phase 8`): 같은 줄 꼴에 셋을 더한다 — **커밋 대조**(기록의 커밋 = 마지막 완전한 GATE-RUN의 `commit` 앞부분 ·
  RELEASE-NOTES · PHASE-REPORT는 그 run_id. P7 SCN06-3RUN도 같은 규칙 — D-163 ⑤), **판정 불가 기록**(`UNDECIDABLE_<항목 id>_<날짜>.md` — 명세의 `undecidable` 항목만,
  실제 기록이 먼저), JSON · SHA256SUMS · 제목 줄 꼴 검사. 항목 줄 끝 ` basis=record|undecidable`(P8 PRESENT만) · JSON `items[].basis` · `counts.undecidable`.
  (Queen 결정 — 명세의 구멍 넷을 막음) ① 결과가 `판정 불가`인 실제 기록은 세지 않는다(`result_undecidable`) · 결과는 실제 결말이어야 하고 항목 줄에 ` outcome=PASS|PROBLEM|FAIL`로
  보인다 ② 게이트 커밋은 PASS · dirty=false · 그 Phase · 창 게이트 run만 정한다 ③ 기록의 커밋은 그 기록의 커밋 칸(JSON `commit` 키)에서만 읽는다
  ④ 릴리스 노트의 SHA-256은 모두 그 패키지의 manifest 값과 같고 셋 다 있어야 한다 ⑤ 릴리스 노트 · Phase 보고서의 게이트 run_id는 그것을 이름으로 적은 칸의 첫 run_id만
  읽는다(회차 기록에 나온 run_id는 세지 않는다 — P7 보고서도) ⑥ manifest도 outcome을 보이고(내보내기 종료 · 로그 오류 · PCK 대조 · 모듈 FULL) `repack_same_hash` 값은 줄에 적기만 한다.
  판정 불가 기록은 "있음"일 뿐 **통과가 아니다**(ADR-0023) — COMPLETE도 마찬가지다.
"""
import glob
import json
import os
import re
import subprocess
import sys
import tempfile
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


def load_dict(path):
    """JSON 객체 → dict(못 읽거나 객체가 아니면 빈 dict — 칸이 모두 빠짐으로 나온다)"""
    doc = load_json(path, None)
    return doc if isinstance(doc, dict) else {}


# ---------------------------------------------------------------------------------------------------------------------
# E 게이트 최소판 `--evidence` (TEST_PLAN §5.6 v0.7.29 — Queen D-127 Q-PA7-6, 구현 P7-T). **있는지만** 본다: 기록 파일이 있는가 ·
# 필수 칸(실행자 · 일시 · 빌드(커밋) · 결과 · 성능 보고서는 + 기기 등급 · 원자료 SHA-256 · 판정 4값 열)이 값과 함께 있는가.
# 값이 맞는지 · 판정이 옳은지는 보지 않는다(사람 · judge_perf.py 몫). 파일 없음 = NOT_RUN(미실행) · 칸 빠짐 = INCOMPLETE(증거 불완전) —
# 둘 다 통과로 세지 않는다. 지금 명세는 Phase 7 · 8만(앞 Phase의 MAN-* · UX-H 기록 대조는 이 최소판 밖 — NO_SPEC).
# 칸 찾기(줄 단위): 표 줄이면 첫 칸에 이름이 있을 때 값 = 나머지 칸, 다른 칸 안이면 값 = 이름 뒤 그 칸의 첫 마디(`,` `;` `·`까지).
#   표가 아니면 값 = 이름 뒤 그 줄 나머지(`이름: 값` · JSON `"commit": "…"` 꼴). 값에서 `<…>` 자리 표시 · `…`를 지운 뒤 칸마다 정한 꼴을 찾는다.
# 표식 줄: `EVIDENCE_ITEM <id> PRESENT|INCOMPLETE|NOT_RUN files=<n> missing=<칸,…|-> path=<첫 파일|->` ·
#   `EVIDENCE_ROW <REQ> <상태> items=<id:상태,…>` · 마지막 줄 `REQUIRED_EVIDENCE RESULT: COMPLETE|INCOMPLETE|NO_SPEC phase=<N> items=<n>
#   present=<p> incomplete=<i> not_run=<m>`. JSON(`--out` 또는 <run_dir>/required_evidence.json) format = `boko.required_evidence`.
# ---------------------------------------------------------------------------------------------------------------------
EV_ORDER = {"PRESENT": 0, "INCOMPLETE": 1, "NOT_RUN": 2}
EV_KO = {"PRESENT": "있음", "INCOMPLETE": "증거 불완전", "NOT_RUN": "미실행"}
EV_PLACEHOLDER = re.compile(r"<[^<>\n]*>|…|\.\.\.")
EV_HEX_COMMIT = r"(?<![0-9A-Za-z])(?=[0-9a-f]*[a-f])[0-9a-f]{7,40}(?![0-9A-Za-z])"
EV_RESULT_WORDS = (r"달성|미달|판정 불가|미측정|측정 완료|참고|통과|실패|REFERENCE_ONLY|UNDECIDABLE|NOT_MET|NO_DATA|\bMET\b|"
                   r"\bCOMPLETED?\b|\bINCOMPLETE\b|\bPASS(ED)?\b|\bFAIL(ED)?\b|\bSKIPPED\b|\bTIMEOUT\b|(종료 코드|exit(_code)?)\W{0,3}\d+")
EV_VERDICT_WORDS = ("달성", "미달", "판정 불가", "미측정", "참고", "측정 완료", "MET", "NOT_MET", "UNDECIDABLE", "REFERENCE_ONLY", "NO_DATA")
# 고를 값을 나열한 서식 줄(PERFORMANCE_PLAN §10.2 견본의 "달성 / 미달 / 판정 불가 / 미측정" · "측정 완료 + 달성/미달")은 결과 · 판정 칸으로 세지 않는다
EV_OPTION_LIST = re.compile(r"(달성|미달|판정 불가|미측정|PASS|FAIL)\s*/\s*(달성|미달|판정 불가|미측정|PASS|FAIL)")
EV_FIELDS = {   # 칸 이름 → (이름 꼴, 값 꼴, 설명). 이름은 대소문자 무시
    "executor": (r"실행자|측정자|executor|operator|measured_by|run_by", r"[0-9A-Za-z가-힣]", "실행자(측정자)"),
    "datetime": (r"일시|날짜|측정일|\bdate\b|start_utc|started", r"\d{4}-\d{2}-\d{2}", "일시(YYYY-MM-DD)"),
    # (Queen D-162) `commit_full`도 이름으로 받는다 — 7자 짧은 해시가 숫자뿐이면(`0918939`) EV_HEX_COMMIT(글자 하나 이상)에 안 걸려
    # 전체 해시(40자 — 숫자뿐일 일은 사실상 없음)를 같은 줄 · 칸에 적거나 `commit_full`로 남긴 기록을 찾는다
    "build": (r"커밋|\bcommit(?:_full)?\b", EV_HEX_COMMIT, "빌드(커밋) — `커밋`(commit) 뒤 해시 7자 이상(숫자뿐인 짧은 해시는 전체 해시도)"),
    "result": (r"결과|판정|게이트 실행|\bresult\b|\bverdict\b|\bexit(_code)?\b|종료 코드", EV_RESULT_WORDS, "결과(달성 · 미달 · PASS · 종료 코드 등)"),
    "device_class": (r"기기|등급|\bclass\b|\bdevice\b", r"RD-LOW|RD-NORMAL|RD-FLOOR|ref_dev|approx|근사|기준 기기 아님|\bM4\b|\blow\b|\bnormal\b",
                     "기기 등급(RD-LOW · M4 · 근사 등 — PERFORMANCE_PLAN §4.1)"),
    "raw_sha256": (r"원자료|data/", r"(?<![0-9a-f])[0-9a-f]{64}(?![0-9a-f])",
                   "원자료 SHA-256(64자리 — `원자료` 줄 또는 data/ 경로가 든 줄, PERFORMANCE_PLAN §10.2 원자료 행)"),
    "gate_run": (r"", r"\b\d{8}T\d{6}Z-[0-9a-f]{7}-[a-z0-9]{4}\b", "게이트 run_id"),
}
# (P8-T — §5.6 v0.7.35) 대조 · P8 꼴 검사가 쓰는 꼴. 대조에서는 숫자뿐인 짧은 해시도 낱말로 센다(EV_HEX_COMMIT은 칸이 있는지 볼 때만 — 규칙 그대로)
EV_RUN_ID = re.compile(EV_FIELDS["gate_run"][1])
EV_COMMIT_WORD = re.compile(r"(?<![0-9A-Za-z.\-])[0-9A-Fa-f]{7,40}(?![0-9A-Za-z\-])")   # 앞의 `.` · `-` = 엔진 판(4.7.2.….ed1daf0bf) · run_id 조각은 커밋이 아니다
EV_SHA256 = re.compile(r"(?<![0-9A-Za-z])[0-9A-Fa-f]{64}(?![0-9A-Za-z])")
EV_TABLE_SEP = re.compile(r"^\|[\s:|-]*-[\s:|-]*\|?$")
EV_FORM_OPTIONS = re.compile(r"통과\s*/\s*문제")   # §7.1 양식의 결과 칸 머리 "결과(통과 / 문제[심각도] / 해당 없음)" — 고를 값 나열이라 결과가 아니다
# 기록의 커밋 칸(첫 칸 이름이 정확히 이것) — `빌드` 줄은 §7.1 양식의 `커밋 <hash> · Core …` 꼴이라 `커밋` 뒤 첫 마디만
EV_COMMIT_LABEL = r"(?:커밋|commit|commit_full)(?:\s*\([^)]*\))?|빌드\s*\(커밋\)"
EV_RESULT_LABEL = r"결과|result"
EV_GATE_RUN_LABEL = r"(?:Phase\s*\d+\s*)?게이트\s*(?:실행|run(?:[_ ]id)?)(?:\s*\([^)]*\))?|gate_run"   # "게이트 1회차" · "게이트 증거"는 그 칸이 아니다
# 기록의 결말(P8). 0건은 먼저 지운다(`failures=0` · `실패 0건`), "통과로 세지 않음"은 결말이 아니라 단서. 나머지는 가장 나쁜 낱말이 이긴다
EV_NO_OUTCOME = re.compile(r"(?:FAIL(?:ED|URES?)?|실패|판정\s*불가)\s*[:=]?\s*(?:0\s*(?:건|개|번)?(?![0-9./])|없음)|통과로\s*(?:세지|치지|보지)\s*않\S*", re.I)
EV_OUTCOMES = (
    ("UNDECIDABLE", re.compile(r"판정\s*불가|UNDECIDABLE", re.I)),
    ("FAIL", re.compile(r"불통과|미통과|불합격|실패|미달|(?:통과|PASS)(?:가|는)?\s*(?:하지|못|아님|아니)|(?<![A-Za-z_])(?:FAIL(?:ED|URE)?|TIMEOUT|NOT_MET)(?![A-Za-z_])"
                        r"|failures?\W{0,3}[1-9]|(?:종료\s*코드|exit(?:_code)?)\W{0,3}0*[1-9]", re.I)),
    ("PROBLEM", re.compile(r"문제(?!\s*(?:없|0))|단계에서\s*멈춤", re.I)),
    ("PASS", re.compile(r"통과|성공|달성|문제\s*(?:없|0)|끝까지 혼자 함|(?<![A-Za-z_])(?:PASS(?:ED)?|MET)(?![A-Za-z_])|(?:종료\s*코드|exit(?:_code)?)\W{0,3}0(?![0-9])", re.I)),
    ("NA", re.compile(r"해당 없음")),
)
EV_OUTCOME_ORDER = ("NA", "PASS", "PROBLEM", "FAIL")
EV_OS_WORDS = {"windows": r"windows|윈도", "linux": r"linux|리눅스", "macos": r"(?<![A-Za-z])mac(?:os)?(?![A-Za-z])|(?<![가-힣])맥(?!락)"}
EV_OSES = ("windows", "linux", "macos")
EV_P8_FIELDS = {   # P8에서만 나오는 빠진 칸 이름(--out JSON `fields`)
    "gate_commit": "게이트 커밋을 정할 GATE-RUN(PASS · dirty=false · 그 Phase · 창 · commit 40자)이 없어 대조할 수 없음",
    "verdict_fail": "게이트 run의 결과가 FAIL — 게이트 커밋을 정하지 못함", "dirty": "게이트 run의 작업 트리가 깨끗하지 않음(dirty=false가 아님)",
    "phase": "게이트 run의 phase가 다름", "commit_40": "게이트 run의 commit이 40자가 아님",
    "result_undecidable": "실제 기록의 결과가 `판정 불가` — 실제 기록으로 세지 않음(쓸 수 있는 항목이면 UNDECIDABLE_ 파일로)",
    "commit_match": "칸은 다 있으나 기록의 커밋 칸이 게이트 커밋과 다름",
    "run_id_match": "칸은 다 있으나 게이트 run_id 칸의 run_id가 게이트 커밋을 정한 run_id와 다름",
    "item": "판정 불가 기록의 `항목`", "item_match": "판정 불가 기록의 `항목`이 파일 이름의 항목 id와 다름", "decision": "판정 불가 기록의 `결정 ID`(D- + 세 자리)",
    "version": "판(semver) = 판 폴더 이름", "known_issues": "`알려진 문제`가 든 제목 줄", "sha256": "세 패키지의 SHA-256(64자)이 다 있지 않음",
    "lines": "SHA256SUMS 꼴 — `<64자 16진>` + 빈칸 둘 + 이름, 정확히 3줄", "manifest_match": "이름 · 해시가 같은 폴더 release_manifest.json packages.*와 다름(릴리스 노트는 해시와 같은 줄에 어느 패키지인지 하나만 적는다)",
    "contents": "비어 있지 않음(제목 줄 말고 글이 있음)", "heading_macos": "macOS만 든 제목 줄", "heading_windows": "Windows만 든 제목 줄",
    "heading_linux": "Linux만 든 제목 줄",
}
EV_SCN06 = r"(?i)scn-?06"
EV_P7_DATE_DEVICE = r"^\d{4}-\d{2}-\d{2}_[A-Za-z0-9][A-Za-z0-9_-]*?_P7"
EV_P8_DIR = "docs/phase-reports/evidence/P8"
EV_DATE = r"\d{4}-\d{2}-\d{2}(?:_[2-9])?"   # _2 = 같은 날 내보낸 두 번째 판의 기록(package_release.py free_name — D-210)
EV_VERSION_DIR = r"^docs/release/(\d+\.\d+\.\d+)/"


def ev_p8_record(item_id, stem, what, undecidable):
    """P8 실행 · 대리 점검 · 수동 기록 항목(§7.1 칸 넷 · 커밋 대조). undecidable = 판정 불가 기록으로 채울 수 있음(§5.6 표의 "됨")"""
    return {"id": item_id, "what": "%s — %s/%s_<YYYY-MM-DD>.md%s" % (what, EV_P8_DIR, stem, " · 판정 불가 기록 됨" if undecidable else ""),
            "kind": "text", "root": EV_P8_DIR, "recursive": False, "name_re": r"^%s_%s\.md$" % (re.escape(stem), EV_DATE),
            "fields": ["executor", "datetime", "build"], "form": True, "outcome": True, "match": "commit", "undecidable": undecidable}


EVIDENCE_SPEC = {
    7: {
        "source": "TEST_PLAN §5.6 v0.7.31 — Phase 7 최소판(있는지만) · 행 = §6.2 171~174 · P7 목표 행 · SCN06-3RUN 커밋 대조 v0.7.35",
        "items": [
            {"id": "PERF-REPORT", "what": "성능 측정 보고서 docs/release/perf/<YYYY-MM-DD>_<device_id>_P7*.md (PERFORMANCE_PLAN §10.2)",
             "kind": "text", "root": "docs/release/perf", "recursive": False, "name_re": EV_P7_DATE_DEVICE + r"(?![0-9])[^/]*\.md$",
             "exclude_re": EV_SCN06,
             "fields": ["executor", "datetime", "build", "result", "device_class", "raw_sha256", "verdict_column"]},
            {"id": "PERF-DATA", "what": "원자료 보관본 docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/ (PERFORMANCE_PLAN §7.3 — 비어 있지 않음)",
             "kind": "dir", "root": "docs/release/perf/data", "name_re": EV_P7_DATE_DEVICE + r"$"},
            # P7-J2(D-139 — PT-02 게이트 값 = pt02.json overall · 표준 출력 PT02_OVERALL): 다른 PT 항목과 같은 꼴(있는지 · format)
            # + (P7-T2 — D-157 Q-P-3 · D-144 ④) 게이트 값 칸 overall.verdict 필수(값 = judge_perf.py pt02가 쓰는 넷 — 자료 없으면 NO_DATA)
            {"id": "PT02", "what": "판정 출력 judge_perf.py pt02 — pt02.json(게이트 값 overall.verdict 필수 — D-139 · D-157, 경로에 _P7, PERFORMANCE_PLAN §8)", "kind": "json",
             "root": "docs/release/perf", "recursive": True, "name_re": r"^pt02\.json$", "path_re": r"_P7", "format": "boko.pt02_verdict",
             "keys": {"overall.verdict": ["MET", "NOT_MET", "UNDECIDABLE", "NO_DATA"]}},
            {"id": "PT03", "what": "판정 출력 judge_perf.py pt03 — pt03.json (경로에 _P7, PERFORMANCE_PLAN §8)", "kind": "json",
             "root": "docs/release/perf", "recursive": True, "name_re": r"^pt03\.json$", "path_re": r"_P7", "format": "boko.pt03_verdict"},
            {"id": "PT04", "what": "판정 출력 judge_perf.py pt04 — pt04.json", "kind": "json",
             "root": "docs/release/perf", "recursive": True, "name_re": r"^pt04\.json$", "path_re": r"_P7", "format": "boko.pt04_verdict"},
            {"id": "PT05", "what": "판정 출력 judge_perf.py pt05 — pt05.json", "kind": "json",
             "root": "docs/release/perf", "recursive": True, "name_re": r"^pt05\.json$", "path_re": r"_P7", "format": "boko.pt05_verdict"},
            {"id": "PT06", "what": "판정 출력 judge_perf.py pt06 — pt06.json", "kind": "json",
             "root": "docs/release/perf", "recursive": True, "name_re": r"^pt06\.json$", "path_re": r"_P7", "format": "boko.pt06_verdict"},
            {"id": "SCN06-3RUN", "what": "SCN-06 3회 기록 — docs/release/perf/ 아래 이름에 SCN-06(scn06)이 든 .md · .json (TEST_PLAN §6.2 171 행)",
             "kind": "text", "root": "docs/release/perf", "recursive": True, "name_re": EV_SCN06 + r".*\.(md|json)$",
             "fields": ["executor", "datetime", "build", "result"], "match": "commit"},   # (P8-T — D-163 ⑤ · §5.6 v0.7.35) 게이트 커밋과 같은 기록이 하나 이상
            {"id": "GATE-RUN", "what": "게이트 실행 증거 docs/phase-reports/evidence/P7/<run_id>/ run.json · verdict.json (save_gate_evidence.py)",
             "kind": "gate", "root": "docs/phase-reports/evidence/P7"},
            {"id": "PHASE-REPORT", "what": "Phase 7 결과 보고서 docs/phase-reports/PHASE7_REPORT.md (게이트 run_id · 결과)",
             "kind": "text", "root": "docs/phase-reports", "recursive": False, "name_re": r"^PHASE7_REPORT\.md$",
             "fields": ["result"], "match": "run_id"},   # 게이트 run_id = 그 칸의 것(P8과 같은 규칙)
        ],
        "rows": [
            ("REQ-PROC-171", ["PT05", "SCN06-3RUN", "PERF-REPORT", "PERF-DATA"]),
            ("REQ-PROC-172", ["PT04", "PT06", "PERF-REPORT", "PERF-DATA"]),
            ("REQ-PROC-173", ["PT05", "PT02", "PERF-REPORT", "PERF-DATA", "GATE-RUN"]),
            ("REQ-PROC-174", ["PERF-REPORT", "PERF-DATA", "PT03", "PT04", "PT06"]),
            ("REQ-PERF-017", ["PT06", "PERF-REPORT"]),
            ("REQ-TEST-026", ["GATE-RUN"]),
            ("REQ-TEST-027", ["PERF-REPORT", "PERF-DATA", "PT03", "PT04"]),
            ("REQ-PLAT-007", ["PERF-REPORT"]),
            ("PHASE7_REPORT", ["PHASE-REPORT"]),
        ],
    },
    8: {
        "source": "TEST_PLAN §5.6 v0.7.35 — Phase 8 최소판(있는지만 · 커밋 대조 · 판정 불가 기록) · 행 = §6.2 181~184",
        "basis": True,   # 항목 줄 끝 basis= · JSON items[].basis · counts.undecidable · gate(P7 출력에는 없다)
        "undecidable_root": EV_P8_DIR,
        "items": [
            {"id": "RELEASE-MANIFEST", "what": "포장 manifest docs/release/<core_version>/release_manifest.json (boko.release_manifest)", "kind": "manifest",
             "root": "docs/release", "recursive": True, "name_re": r"^release_manifest\.json$", "path_re": EV_VERSION_DIR + r"release_manifest\.json$",
             "outcome": True, "match": "commit"},
            {"id": "SHA256SUMS", "what": "체크섬 docs/release/<core_version>/BoKo-<core_version>-SHA256SUMS.txt (3줄 · 이름 · 해시 = 같은 폴더 manifest packages.*)",
             "kind": "sums", "root": "docs/release", "recursive": True, "name_re": r"-SHA256SUMS\.txt$",
             "path_re": EV_VERSION_DIR + r"BoKo-\1-SHA256SUMS\.txt$", "match": "manifest"},
            {"id": "PCK-CHECK", "what": "PCK 대조 %s/PCK-CHECK_<YYYY-MM-DD>.json (boko.release_pck_check)" % EV_P8_DIR, "kind": "pck_check",
             "root": EV_P8_DIR, "recursive": False, "name_re": r"^PCK-CHECK_%s\.json$" % EV_DATE, "outcome": True, "match": "commit"},
            {"id": "GATE-RUN", "what": "게이트 실행 증거 %s/<run_id>/ run.json · verdict.json (save_gate_evidence.py)" % EV_P8_DIR,
             "kind": "gate", "root": EV_P8_DIR, "name_re": r"^" + EV_FIELDS["gate_run"][1] + r"$"},
            ev_p8_record("SMOKE-MACOS", "SMOKE_macos", "릴리스 스모크(맥에서 실제로 돈다)", False),
            ev_p8_record("SMOKE-WINDOWS", "SMOKE_windows", "릴리스 스모크 Windows(D-165 ①)", True),
            ev_p8_record("SMOKE-LINUX", "SMOKE_linux", "릴리스 스모크 Linux(D-165 ②)", True),
            ev_p8_record("AUTO-P8-01-MACOS", "AUTO-P8-01_macos", "자동 대리 점검(D-052)", False),
            ev_p8_record("AUTO-P8-02-MACOS", "AUTO-P8-02_macos", "자동 대리 점검(D-052)", False),
            ev_p8_record("MAN-P8-01-MACOS", "MAN-P8-01_macos", "실행 체크리스트(D-167 U-P8-4)", True),
            ev_p8_record("MAN-P8-01-WINDOWS", "MAN-P8-01_windows", "실행 체크리스트(D-165 ①)", True),
            ev_p8_record("MAN-P8-01-LINUX", "MAN-P8-01_linux", "실행 체크리스트(D-165 ②)", True),
            ev_p8_record("MAN-P8-02-MACOS", "MAN-P8-02_macos", "핵심 흐름 체크리스트(D-167 U-P8-4)", True),
            ev_p8_record("MAN-P8-02-WINDOWS", "MAN-P8-02_windows", "핵심 흐름 체크리스트(D-165 ①)", True),
            ev_p8_record("MAN-P8-02-LINUX", "MAN-P8-02_linux", "핵심 흐름 체크리스트(D-165 ②)", True),
            ev_p8_record("MAN-P8-03", "MAN-P8-03", "설치 가이드 리허설(D-165 ③)", True),
            {"id": "RELEASE-NOTES", "what": "릴리스 노트 docs/release/<core_version>/RELEASE_NOTES.md (판 · 알려진 문제 제목 · 게이트 run_id · SHA-256)", "kind": "notes",
             "root": "docs/release", "recursive": True, "name_re": r"^RELEASE_NOTES\.md$", "path_re": EV_VERSION_DIR + r"RELEASE_NOTES\.md$", "match": "run_id"},
            {"id": "INSTALL-KO", "what": "설치 가이드 docs/release/INSTALL_ko.md (macOS · Windows · Linux 제목 줄 각각)", "kind": "install",
             "root": "docs/release", "recursive": False, "name_re": r"^INSTALL_ko\.md$"},
            {"id": "INSTALL-EN", "what": "설치 가이드 docs/release/INSTALL_en.md (macOS · Windows · Linux 제목 줄 각각)", "kind": "install",
             "root": "docs/release", "recursive": False, "name_re": r"^INSTALL_en\.md$"},
            {"id": "PHASE-REPORT", "what": "Phase 8 결과 보고서 docs/phase-reports/PHASE8_REPORT.md (게이트 run_id · 결과)",
             "kind": "text", "root": "docs/phase-reports", "recursive": False, "name_re": r"^PHASE8_REPORT\.md$",
             "fields": ["result"], "match": "run_id"},
        ],
        "rows": [
            ("REQ-PROC-181", ["RELEASE-MANIFEST", "SHA256SUMS", "PCK-CHECK", "GATE-RUN"]),
            ("REQ-PROC-182", ["SMOKE-MACOS", "SMOKE-WINDOWS", "SMOKE-LINUX", "AUTO-P8-01-MACOS", "MAN-P8-01-MACOS", "MAN-P8-01-WINDOWS", "MAN-P8-01-LINUX"]),
            ("REQ-PROC-183", ["AUTO-P8-02-MACOS", "MAN-P8-02-MACOS", "MAN-P8-02-WINDOWS", "MAN-P8-02-LINUX"]),
            ("REQ-PROC-184", ["MAN-P8-03", "RELEASE-NOTES", "INSTALL-KO", "INSTALL-EN"]),
            ("PHASE8_REPORT", ["PHASE-REPORT"]),
        ],
    },
}


def ev_field_value_spans(line, label_re):
    """줄에서 칸 이름이 나온 곳마다 값 후보 문자열(위 머리 주석의 규칙)"""
    out = []
    if not label_re:
        return [line]
    stripped = line.strip()
    if stripped.startswith("|"):
        cells = stripped.strip("|").split("|")
        for ci, cell in enumerate(cells):
            m = re.search(label_re, cell, re.I)
            if not m:
                continue
            if ci == 0:
                out.append("|".join(cells[1:]))
            else:
                out.append(re.split(r"[,;·]", cell[m.end():], maxsplit=1)[0])
        return out
    for m in re.finditer(label_re, line, re.I):
        out.append(line[m.end():])
    return out


def ev_has_verdict_column(lines):
    """판정 4값 열: 표 머리 칸이 `판정`으로 시작하고, 그 표의 몸 줄 하나 이상에서 그 칸 값이 4값 낱말로 시작"""
    for i in range(len(lines) - 1):
        head, sep = lines[i].strip(), lines[i + 1].strip()
        if not (head.startswith("|") and re.match(r"^\|[\s:|-]+\|?$", sep) and "-" in sep):
            continue
        cells = [c.strip().strip("*` ") for c in head.strip("|").split("|")]
        cols = [k for k, c in enumerate(cells) if c.startswith("판정")]
        if not cols:
            continue
        for row in lines[i + 2:]:
            row = row.strip()
            if not row.startswith("|"):
                break
            if EV_OPTION_LIST.search(row):
                continue
            rc = [c.strip().strip("*` ") for c in row.strip("|").split("|")]
            for k in cols:
                if k < len(rc) and rc[k].startswith(EV_VERDICT_WORDS):
                    return True
    return False


def ev_lines(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read().split("\n")
    except OSError:
        return None


def ev_text_fields(path, fields):
    """→ 빠진 칸 목록"""
    lines = ev_lines(path)
    if lines is None:
        return list(fields)
    missing = []
    for name in fields:
        if name == "verdict_column":
            if not ev_has_verdict_column(lines):
                missing.append(name)
            continue
        label_re, value_re, _ = EV_FIELDS[name]
        found = False
        for line in lines:
            if line.lstrip().startswith("#") or (name == "result" and EV_OPTION_LIST.search(line)):
                continue   # 제목 줄은 칸이 아니다 · 고를 값 나열(서식)은 결과가 아니다
            for span in ev_field_value_spans(line, label_re):
                if re.search(value_re, EV_PLACEHOLDER.sub("", span), re.I if name not in ("raw_sha256", "build", "gate_run") else 0):
                    found = True
                    break
            if found:
                break
        if not found:
            missing.append(name)
    return missing


def ev_find(repo, item):
    """→ 맞는 파일 · 폴더의 저장소 기준 상대 경로 목록(정렬)"""
    root = os.path.join(repo, item["root"])
    if not os.path.isdir(root):
        return []
    found = []
    if item["kind"] in ("dir", "gate"):
        for name in sorted(os.listdir(root)):
            full = os.path.join(root, name)
            if os.path.isdir(full) and ("name_re" not in item or re.search(item["name_re"], name)):
                found.append(os.path.relpath(full, repo).replace(os.sep, "/"))
        return found
    walker = os.walk(root) if item.get("recursive") else [(root, [], os.listdir(root))]
    for dirpath, dirnames, filenames in walker:
        dirnames[:] = sorted(d for d in dirnames if not d.startswith("."))
        for name in sorted(filenames):
            rel = os.path.relpath(os.path.join(dirpath, name), repo).replace(os.sep, "/")
            if not os.path.isfile(os.path.join(dirpath, name)) or not re.search(item["name_re"], name):
                continue
            if item.get("exclude_re") and re.search(item["exclude_re"], name):
                continue
            if item.get("path_re") and not re.search(item["path_re"], rel):
                continue
            found.append(rel)
    return sorted(found)


def ev_gate_missing(full, phase):
    """게이트 증거 폴더의 빠진 칸 — run.json(start_utc · commit · windowed) · verdict.json(result). 칸이 다 있으면 게이트 커밋을 정할 수 있는 run인지
    (결과 PASS · dirty=false · 그 Phase · 커밋 40자)를 보고 어긋난 까닭을 돌려준다 — 실패한 run만 있으면 GATE-RUN은 `verdict_fail`이다"""
    run = load_dict(os.path.join(full, "run.json"))
    verdict = load_dict(os.path.join(full, "verdict.json"))
    checks = [("datetime", bool(re.match(r"\d{4}-\d{2}-\d{2}", str(run.get("start_utc", ""))))),
              ("build", bool(re.search(EV_HEX_COMMIT, str(run.get("commit", ""))))),
              ("result", verdict.get("result") in ("PASS", "FAIL")), ("windowed", run.get("windowed") is True)]
    if all(ok for _, ok in checks):
        checks = [("verdict_fail", verdict["result"] == "PASS"), ("dirty", run.get("dirty") is False), ("phase", run.get("phase") == phase),
                  ("commit_40", bool(re.fullmatch(r"[0-9A-Fa-f]{40}", str(run["commit"]))))]
    return [name for name, ok in checks if not ok]


def ev_gate(repo, spec, phase):
    """게이트 커밋(§5.6 커밋 대조) = 그 Phase의 PASS · 깨끗한 트리 · 창 게이트 run 가운데 run_id 순서(UTC 시각으로 시작 — 사전순 = 시간순) 마지막 것의
    run.json commit(40자). → {"run_id", "commit"} | None(그런 run이 없음 — 대조할 수 없음)"""
    last = None
    for item in spec["items"]:
        if item["kind"] == "gate":
            for rel in ev_find(repo, item):
                if EV_RUN_ID.fullmatch(os.path.basename(rel)) and not ev_gate_missing(os.path.join(repo, rel), phase):
                    last = rel
    return last and {"run_id": os.path.basename(last), "commit": load_dict(os.path.join(repo, last, "run.json"))["commit"].lower()}


def ev_record_values(lines, label_re):
    """이름이 **정확히** label_re인 칸의 값들(표 첫 칸 · `이름: 값` 줄). 표 머리 줄은 뺀다 — 결과 · 커밋 · 항목 · 결정 ID는 비고 · 사유 글 속 낱말로 채워지면 안 된다"""
    out = []
    for i, line in enumerate(lines):
        text = line.strip()
        if text.startswith("|"):
            cells = [c.strip().strip("*` ") for c in text.strip("|").split("|")]
            if not re.fullmatch(label_re, cells[0], re.I) or (i + 1 < len(lines) and EV_TABLE_SEP.match(lines[i + 1].strip())):
                continue
            value = " | ".join(cells[1:])
        else:
            m = re.match(r"^(?:>\s*)*(?:[-*]\s+)?[*`]*(?:%s)[*`]*\s*[:：]\s*(.*)$" % label_re, text, re.I)
            if not m:
                continue
            value = m.group(1)
        out.append(EV_PLACEHOLDER.sub("", value).strip("*` "))
    return [v for v in out if v]


def ev_outcome(value):
    """결과 글 하나 → UNDECIDABLE | FAIL | PROBLEM | PASS | NA | None(결말 낱말이 없거나 고를 값을 나열한 서식)"""
    if EV_OPTION_LIST.search(value) or EV_FORM_OPTIONS.search(value):
        return None
    value = EV_NO_OUTCOME.sub(" ", value)
    return next((name for name, pattern in EV_OUTCOMES if pattern.search(value)), None)


def ev_record_outcome(lines):
    """P8 기록의 결말 → UNDECIDABLE | FAIL | PROBLEM | PASS | None(없음). 결과 줄이 있으면 그것이 기록의 결과이고 결과 열은 더 나쁜 것만 보탠다.
    결과 줄이 없으면(§7.1 양식) 결과 열이 기록의 결과다 — 한 칸이라도 비었거나 결말이 아니면 없음(§7.1 "결과 칸을 비우면 미실행")"""
    column = []
    for i in range(len(lines) - 1):
        head = lines[i].strip()
        if not (head.startswith("|") and EV_TABLE_SEP.match(lines[i + 1].strip())):
            continue
        cols = [k for k, c in enumerate(head.strip("|").split("|")) if k and c.strip().strip("*` ").startswith("결과")]
        for row in lines[i + 2:]:
            if not cols or not row.strip().startswith("|"):
                break
            cells = [EV_PLACEHOLDER.sub("", c) for c in row.strip().strip("|").split("|")]
            column += [ev_outcome(cells[k] if k < len(cells) else "") for k in cols]
    main = [ev_outcome(v) for v in ev_record_values(lines, EV_RESULT_LABEL)] or column
    if "UNDECIDABLE" in main:
        return "UNDECIDABLE"
    if None in main or not set(main) - {"NA"}:
        return None
    column = ["PROBLEM" if o == "UNDECIDABLE" else o for o in column if o]
    return max(main + column, key=EV_OUTCOME_ORDER.index)


def ev_record_commits(path):
    """그 기록의 커밋 낱말(소문자): JSON은 맨 위 `commit` · `commit_full` 키, 그 밖은 **그 기록의 커밋 칸**(커밋 · commit · commit_full · 빌드(커밋) 줄,
    또는 `빌드` 줄의 `커밋` 뒤 첫 마디)에서만 — 비고 · 사유가 다른 커밋을 말해도 그 기록의 커밋이 아니다"""
    if path.endswith(".json"):
        values = [load_dict(path).get(k) for k in ("commit", "commit_full")]
        return [v.lower() for v in values if isinstance(v, str) and EV_COMMIT_WORD.fullmatch(v)]
    lines = ev_lines(path) or []
    values = ev_record_values(lines, EV_COMMIT_LABEL)
    values += [re.split(r"[,;·]", m.group(1), maxsplit=1)[0] for m in (re.search(r"(?:커밋|commit)(.*)", v, re.I) for v in ev_record_values(lines, "빌드")) if m]
    return [w.lower() for v in values for w in EV_COMMIT_WORD.findall(v)]


def ev_gate_runs(lines):
    """문서가 말하는 게이트 run_id: 그것을 이름으로 적은 칸(게이트 실행 · 게이트 run_id · gate_run)마다 **첫** run_id — 같은 칸 뒤쪽이나 다른 줄의 회차 기록은 세지 않는다"""
    found = [EV_RUN_ID.search(v) for v in ev_record_values(lines, EV_GATE_RUN_LABEL)]
    return [m.group(0) for m in found if m]


def ev_match(match, full, missing, gate):
    """대조가 있는 항목의 파일 하나 → 빠진 칸 목록(대조까지). 칸이 다 있을 때만 대조 결과(commit_match · run_id_match)를 더한다"""
    if gate is None:
        return missing + ["gate_commit"]
    if missing:
        return missing
    if match == "run_id":
        return [] if set(ev_gate_runs(ev_lines(full) or [])) == {gate["run_id"]} else ["run_id_match"]
    if match == "manifest":   # 체크섬 목록은 커밋 칸이 없다 — 이름 · 해시를 맞춘 같은 폴더 manifest의 커밋으로 본다(지난 판 폴더의 짝이 "있음"이 되지 않게)
        full = os.path.join(os.path.dirname(full), "release_manifest.json")
    commits = ev_record_commits(full)   # 짧은 꼴과 전체를 함께 적은 기록은 둘 다 맞아야 한다
    return [] if commits and all(gate["commit"].startswith(c) for c in commits) else ["commit_match"]


def ev_is_int(v):
    return isinstance(v, int) and not isinstance(v, bool)


def ev_is_text(v):
    return isinstance(v, str) and bool(v.strip())


def ev_manifest_missing(full):
    """RELEASE-MANIFEST 꼴(§5.6 표) — 값의 좋고 나쁨은 보지 않는다. 예외 = 표가 값을 적은 `git_dirty` = false"""
    doc = load_dict(full)
    packages = doc.get("packages") if isinstance(doc.get("packages"), dict) else {}
    checks = [
        ("format", doc.get("format") == "boko.release_manifest"),
        ("commit", isinstance(doc.get("commit"), str) and bool(re.fullmatch(r"[0-9A-Fa-f]{40}", doc["commit"]))),
        ("git_dirty", doc.get("git_dirty") is False),
        ("core_version", doc.get("core_version") == os.path.basename(os.path.dirname(full))),
        ("module_full", isinstance(doc.get("module_full"), str) and bool(re.search(r"MODULE_VALIDATOR RESULT: (PASS|FAIL)\b", doc["module_full"]))),
    ]
    for name in EV_OSES:
        p = packages.get(name) if isinstance(packages.get(name), dict) else {}
        checks += [("packages.%s.%s" % (name, key), ok) for key, ok in (
            ("preset", ev_is_text(p.get("preset"))), ("export_exit", ev_is_int(p.get("export_exit"))), ("log_errors", ev_is_int(p.get("log_errors"))),
            ("file", ev_is_text(p.get("file"))), ("name", ev_is_text(p.get("name"))), ("size", ev_is_int(p.get("size")) and p["size"] > 0),
            ("sha256", isinstance(p.get("sha256"), str) and bool(EV_SHA256.fullmatch(p["sha256"]))),
            ("pck_check", bool(p.get("pck_check"))), ("repack_same_hash", isinstance(p.get("repack_same_hash"), bool)))]
    return [key for key, ok in checks if not ok]


def ev_manifest_hashes(full):
    """같은 폴더 release_manifest.json의 {OS: (이름, SHA-256 소문자)}"""
    packages = load_dict(os.path.join(os.path.dirname(full), "release_manifest.json")).get("packages")
    packages = packages if isinstance(packages, dict) else {}
    return {name: (str(packages[name].get("name")), str(packages[name].get("sha256")).lower()) for name in EV_OSES if isinstance(packages.get(name), dict)}


def ev_sums_missing(full):
    """SHA256SUMS 꼴 — 정확히 3줄 `<64자 16진>` + 빈칸 둘 + 이름, 이름 · 해시 = 같은 폴더 manifest packages.*"""
    lines = ev_lines(full) or []
    if lines and lines[-1] == "":
        lines = lines[:-1]
    rows = [re.fullmatch(r"([0-9A-Fa-f]{64})  (\S(?:.*\S)?)", line) for line in lines]
    if len(rows) != 3 or not all(rows):
        return ["lines"]
    want = sorted(ev_manifest_hashes(full).values())
    return [] if sorted((m.group(2), m.group(1).lower()) for m in rows) == want and len({n for n, _ in want}) == 3 else ["manifest_match"]


def ev_pck_check_missing(full):
    """PCK-CHECK 꼴 — 키가 있는지만(mismatch · forbidden은 수든 빈 목록이든 됨). 결과는 실제 결말이어야 한다"""
    doc = load_dict(full)
    outcome = ev_file_outcome(full)
    checks = [("format", doc.get("format") == "boko.release_pck_check"),
              ("commit", isinstance(doc.get("commit"), str) and bool(EV_COMMIT_WORD.fullmatch(doc["commit"]))),
              ("result", outcome is not None), ("result_undecidable", outcome != "UNDECIDABLE")]
    checks += [(key, doc.get(key) is not None) for key in ("compared", "mismatch", "forbidden")]
    checks.append(("same_across_os", isinstance(doc.get("same_across_os"), bool)))
    return [key for key, ok in checks if not ok]


def ev_headings(lines):
    """제목 줄(`#` — 코드 울타리 안의 `#` 줄은 제목이 아니다)"""
    out, fenced = [], False
    for line in lines:
        if line.lstrip().startswith("```"):
            fenced = not fenced
        elif not fenced and re.match(r"^\s{0,3}#{1,6}\s", line):
            out.append(line)
    return out


def ev_notes_missing(full):
    """RELEASE-NOTES 칸 — 판 = 판 폴더 이름 · "알려진 문제" 제목 줄 · 게이트 run_id · SHA-256은 **모두** 그 패키지의 manifest 값과 같고 셋 다 있음"""
    lines = ev_lines(full) or []
    body = [EV_PLACEHOLDER.sub("", line) for line in lines if not line.lstrip().startswith("#")]
    version = re.compile(r"(?<![0-9.])%s(?![0-9]|\.[0-9])" % re.escape(os.path.basename(os.path.dirname(full))))
    label = r"(?<![가-힣])판(?![가-힣])|버전|\bversion\b|\bcore_version\b"
    checks = [("version", any(version.search(span) for line in body for span in ev_field_value_spans(line, label))),
              ("known_issues", any("알려진 문제" in h for h in ev_headings(lines))),
              ("gate_run", bool(ev_gate_runs(lines)))]
    want, found, wrong = ev_manifest_hashes(full), set(), False
    for line in lines:   # 해시마다 어느 패키지 것인지 = 같은 줄에서 바로 앞(없으면 뒤 — `<해시>  <이름>` 꼴)에 나온 파일 이름 · OS 말 하나
        hashes, start = list(EV_SHA256.finditer(line)), 0
        for m in hashes:
            names = ev_oses_in(line[start:m.start()]) or (ev_oses_in(line[m.end():]) if len(hashes) == 1 else [])
            start = m.end()
            if len(names) == 1 and want.get(names[0], ("", ""))[1] == m.group(0).lower():
                found.add(names[0])
            else:
                wrong = True
    checks += [("manifest_match", not wrong), ("sha256", wrong or found == set(EV_OSES))]
    return [key for key, ok in checks if not ok]


def ev_oses_in(text):
    return [name for name in EV_OSES if re.search(EV_OS_WORDS[name], text, re.I)]


def ev_install_missing(full):
    """INSTALL-* — 글이 있고, macOS · Windows · Linux 제목 줄이 **각각** 있다(그 OS 이름만 든 제목 줄 — 셋을 나열한 문서 제목 하나로 셋을 채우지 못하게)"""
    lines = ev_lines(full) or []
    heads = [{name for name in EV_OSES if name in h.lower()} for h in ev_headings(lines)]
    missing = [] if any(line.strip() and not line.lstrip().startswith("#") for line in lines) else ["contents"]
    return missing + ["heading_" + name for name in EV_OSES if {name} not in heads]


def ev_manifest_outcome(full):
    """manifest의 결말 — 모듈 FULL이 PASS 줄이고, 세 패키지 모두 내보내기 종료 0 · 로그 오류 0 · PCK 대조 통과면 PASS, 하나라도 아니면 FAIL.
    `repack_same_hash`는 세지 않는다(.dmg는 다시 묶으면 해시가 다를 수 있다 — 값만 항목 줄에 적는다)"""
    doc = load_dict(full)
    packages = doc.get("packages") if isinstance(doc.get("packages"), dict) else {}
    ok = bool(re.search(r"MODULE_VALIDATOR RESULT: PASS\b", str(doc.get("module_full"))))
    for name in EV_OSES:
        p = packages.get(name) if isinstance(packages.get(name), dict) else {}
        check = p.get("pck_check").get("result") if isinstance(p.get("pck_check"), dict) else p.get("pck_check")
        ok = ok and p.get("export_exit") == 0 and p.get("log_errors") == 0 and (check is True or (isinstance(check, str) and ev_outcome(check) == "PASS"))
    return "PASS" if ok else "FAIL"


def ev_manifest_repack(full):
    """항목 줄에 적을 `repack_same_hash` 값 — `windows:true,linux:true,macos:false`(없으면 `?`)"""
    packages = load_dict(full).get("packages")
    packages = packages if isinstance(packages, dict) else {}
    values = [packages[name].get("repack_same_hash") if isinstance(packages.get(name), dict) else None for name in EV_OSES]
    return ",".join("%s:%s" % (name, str(v).lower() if isinstance(v, bool) else "?") for name, v in zip(EV_OSES, values))


def ev_file_outcome(full):
    """기록 파일의 결말 — PCK 대조 JSON은 `result` 키, 그 밖은 결과 칸 · 결과 열"""
    if full.endswith(".json"):
        value = load_dict(full).get("result")
        return ev_outcome(value) if isinstance(value, str) else None
    return ev_record_outcome(ev_lines(full) or [])


def ev_form_missing(full, fields):
    """P8 실행 · 대리 점검 · 수동 기록(§7.1)의 빠진 칸 — 빌드(커밋) = 그 기록의 커밋 칸, 결과 = 실제 결말"""
    missing = ev_text_fields(full, fields)
    if "build" not in missing and not ev_record_commits(full):
        missing.append("build")
    outcome = ev_file_outcome(full)
    if outcome in (None, "UNDECIDABLE"):
        missing.append("result" if outcome is None else "result_undecidable")
    return missing


def ev_undecidable_missing(full, item_id):
    """판정 불가 기록(§7.1)의 빠진 칸 — 항목 = 항목 id · 결과가 모두 `판정 불가`로 시작 · 결정 ID · 커밋 · 일시 · 실행자"""
    lines = ev_lines(full) or []
    ids, results = ev_record_values(lines, "항목"), ev_record_values(lines, "결과")
    missing = [] if ids and all(v == item_id for v in ids) else ["item_match" if ids else "item"]
    if not results or not all(v.startswith("판정 불가") for v in results):
        missing.append("result")
    if not any(re.search(r"(?<![0-9A-Za-z-])D-\d{3}(?!\d)", v) for v in ev_record_values(lines, "결정 ID")):
        missing.append("decision")
    missing += ev_text_fields(full, ["build", "datetime", "executor"])
    return missing if "build" in missing or ev_record_commits(full) else missing + ["build"]


EV_SHAPE = {"manifest": ev_manifest_missing, "sums": ev_sums_missing, "pck_check": ev_pck_check_missing, "notes": ev_notes_missing, "install": ev_install_missing}


def ev_check_item(repo, item, phase, gate=None, undecidable_root=None):
    paths = ev_find(repo, item)
    per_file = []
    for rel in paths:
        full = os.path.join(repo, rel)
        if item["kind"] == "text":
            missing = (ev_form_missing if item.get("form") else ev_text_fields)(full, item["fields"])
            if item.get("match") == "run_id" and not ev_gate_runs(ev_lines(full) or []):
                missing.append("gate_run")
        elif item["kind"] == "json":
            doc = load_json(full, None)
            missing = [] if isinstance(doc, dict) and doc.get("format") == item["format"] else ["format"]
            for dotted, allowed in sorted((item.get("keys") or {}).items()):   # (P7-T2 — D-157 Q-P-3) 점 경로 칸 · 허용 값
                cur = doc
                for part in dotted.split("."):
                    cur = cur.get(part) if isinstance(cur, dict) else None
                if cur not in allowed:
                    missing.append(dotted)
        elif item["kind"] == "dir":
            missing = [] if any(not n.startswith(".") for n in os.listdir(full)) else ["contents"]
        elif item["kind"] == "gate":
            missing = ev_gate_missing(full, phase)
        else:
            missing = EV_SHAPE[item["kind"]](full)
        if item.get("match"):
            missing = ev_match(item["match"], full, missing, gate)
        per_file.append({"path": rel, "missing": missing})
        if item.get("outcome"):
            per_file[-1]["outcome"] = (ev_manifest_outcome if item["kind"] == "manifest" else ev_file_outcome)(full)
        if item["kind"] == "manifest":
            per_file[-1]["repack_same_hash"] = ev_manifest_repack(full)
    # 게이트 증거 · 대조가 있는 항목은 하나라도 칸이 다 있으면 됨(앞선 실패 실행 증거 · 지난 커밋의 기록이 남아 있을 수 있다)
    any_ok = item["kind"] == "gate" or bool(item.get("match"))
    basis, outcome = None, None
    if per_file and (any if any_ok else all)(not f["missing"] for f in per_file):
        basis = "record"
        if item.get("outcome"):   # 게이트 커밋의 기록이 여럿이면 가장 나쁜 결말 — FAIL 기록이 다음 PASS 기록에 가려지지 않게. 있음 ≠ 통과
            outcome = max((f["outcome"] for f in per_file if not f["missing"]), key=EV_OUTCOME_ORDER.index)
    elif item.get("undecidable") and undecidable_root:   # 실제 기록(칸 완전 · 대조 맞음)이 없을 때만 판정 불가 기록을 본다
        found = ev_find(repo, {"kind": "text", "root": undecidable_root, "recursive": False,
                               "name_re": r"^UNDECIDABLE_%s_%s\.md$" % (re.escape(item["id"]), EV_DATE)})
        extra = [{"path": rel, "missing": ev_match("commit", os.path.join(repo, rel), ev_undecidable_missing(os.path.join(repo, rel), item["id"]), gate)}
                 for rel in found]
        per_file += extra
        if any(not f["missing"] for f in extra):
            basis = "undecidable"
    status = "PRESENT" if basis else ("INCOMPLETE" if per_file else "NOT_RUN")
    missing_all = sorted({m for f in per_file for m in f["missing"]}) if status == "INCOMPLETE" else []
    return {"id": item["id"], "what": item["what"], "status": status, "status_ko": EV_KO[status], "files": per_file,
            "missing_fields": missing_all, "basis": basis, "outcome": outcome}


def evidence_main(repo, phase, out_path):
    spec = EVIDENCE_SPEC.get(phase)
    if spec is None:
        doc = {"format": "boko.required_evidence", "version": 1, "phase": phase, "result": "NO_SPEC",
               "note": "최소판 명세는 Phase 7 · 8만 — TEST_PLAN §5.6 v0.7.35"}
        line = "REQUIRED_EVIDENCE RESULT: NO_SPEC phase=%d items=0 present=0 incomplete=0 not_run=0" % phase
    else:
        gate = ev_gate(repo, spec, phase)
        items = [ev_check_item(repo, it, phase, gate, spec.get("undecidable_root")) for it in spec["items"]]
        for it in items:
            if not spec.get("basis"):
                del it["basis"], it["outcome"]   # P7 출력 꼴 그대로(§5.6 v0.7.35 — basis · outcome은 P8만)
            elif it["basis"]:     # path= · files[0] = "있음"의 근거가 된 파일(지난 커밋의 기록 · 앞선 게이트 run이 먼저 보이지 않게)
                it["files"].sort(key=lambda f: (bool(f["missing"]), it["id"] == "GATE-RUN" and os.path.basename(f["path"]) != (gate or {}).get("run_id"),
                                                f.get("outcome") != it["outcome"]))
        by = {it["id"]: it for it in items}
        rows = []
        for req, ids in spec["rows"]:
            worst = max((by[i]["status"] for i in ids), key=lambda s: EV_ORDER[s])
            rows.append({"row": req, "status": worst, "status_ko": EV_KO[worst], "items": [{"id": i, "status": by[i]["status"]} for i in ids]})
        counts = {s: sum(1 for it in items if it["status"] == s) for s in EV_ORDER}
        result = "COMPLETE" if counts["PRESENT"] == len(items) else "INCOMPLETE"
        for it in items:
            repack = it["files"][0].get("repack_same_hash") if it["files"] else None
            print("EVIDENCE_ITEM %s %s files=%d missing=%s path=%s (%s)%s%s%s" % (
                it["id"], it["status"], len(it["files"]), ",".join(it["missing_fields"]) or "-",
                it["files"][0]["path"] if it["files"] else "-", it["status_ko"], " basis=" + it["basis"] if it.get("basis") else "",
                " outcome=" + it["outcome"] if it.get("outcome") else "", " repack_same_hash=" + repack if repack else ""))
        for r in rows:
            print("EVIDENCE_ROW %s %s items=%s (%s)" % (r["row"], r["status"], ",".join("%s:%s" % (x["id"], x["status"]) for x in r["items"]),
                                                       r["status_ko"]))
        doc = {"format": "boko.required_evidence", "version": 1, "phase": phase, "spec": spec["source"],
               "note": "있는지만 본다 — 값 · 판정은 사람과 판정 스크립트 몫. NOT_RUN(미실행) · INCOMPLETE(증거 불완전)은 통과로 세지 않는다",
               "fields": {k: v[2] for k, v in EV_FIELDS.items()}, "items": items, "rows": rows,
               "counts": {"items": len(items), "present": counts["PRESENT"], "incomplete": counts["INCOMPLETE"], "not_run": counts["NOT_RUN"]},
               "result": result}
        if spec.get("basis"):
            doc["fields"].update(EV_P8_FIELDS)
            doc["gate"] = gate
            doc["counts"]["undecidable"] = sum(1 for it in items if it["basis"] == "undecidable")   # "있음"에 든 판정 불가 몫 — 통과가 아니다
        line = "REQUIRED_EVIDENCE RESULT: %s phase=%d items=%d present=%d incomplete=%d not_run=%d" % (
            result, phase, len(items), counts["PRESENT"], counts["INCOMPLETE"], counts["NOT_RUN"])
    if out_path:
        os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
        with open(out_path, "w", encoding="utf-8", newline="\n") as f:
            json.dump(doc, f, ensure_ascii=False, indent=1)
            f.write("\n")
    print(line)
    return 0 if doc["result"] == "COMPLETE" else 1


def read_tags(repo, phase, planned_doc):
    """원본 글만 보고 아는 것(R1 · R2): 계획 · 채택 · 이름표 · 중복 · 고아 · 자리 · 빠짐. 게이트 판정과 `--tags`가 같은 것을 쓴다"""
    planned = {p["id"]: p for p in planned_doc["ids"]}
    decisions = load_json(os.path.join(repo, "tests", "plan_decisions.json"), {}).get("decisions", {})
    waivers = load_json(os.path.join(repo, "tests", "waivers.json"), {}).get("waivers", [])
    waived = {w["id"]: w for w in waivers if isinstance(w, dict) and w.get("approved_by") and int(w.get("expires_phase", 0)) >= phase}
    tags, placement = scan_sources(repo)

    def adopted(p):
        if not p["conditional"]:
            return True
        key = p["id"] if p["id"] in decisions else p["id"].split("-")[0]
        return decisions.get(key) == "adopted"

    required = sorted(pid for pid, p in planned.items() if p["phase"] <= phase and adopted(p))
    by_id = {}
    for t in tags:
        by_id.setdefault(t["id"], []).append(t)
    return {
        "planned": planned, "required": required, "by_id": by_id, "waived": waived, "placement": placement,
        "pending": sorted(pid for pid, p in planned.items() if p["conditional"] and not adopted(p)),
        "duplicates": sorted(pid for pid, ts in by_id.items() if len(ts) > 1),
        # 계획에 없는 ID — 계획 ID 꼴(TYPO_RE)이면 오타, 아니면 알 수 없는 표기: 둘 다 R2 실패(ID-5)
        "typo": sorted(pid for pid in by_id if pid not in planned and not pid.startswith("BUG-") and pid != "TP-SOLVE"),
        "missing": [pid for pid in required if pid not in by_id and pid not in waived],
    }


def fixed_bugs(repo):
    """상태가 수정됨 · 검증됨 · 닫힘인 결함 ID(R5 — 회귀 시험이 있어야 한다)"""
    defects = os.path.join(repo, "docs", "quality", "defects")
    out = []
    if os.path.isdir(defects):
        for name in sorted(os.listdir(defects)):
            m = re.match(r"^(BUG-\d{4})\.md$", name)
            if not m:
                continue
            with open(os.path.join(defects, name), encoding="utf-8") as f:
                if re.search(r"상태[^\n]*(수정됨|검증됨|닫힘)", f.read()):
                    out.append(m.group(1))
    return out


def tags_main(repo, phase):
    """`--tags`: 시험을 돌리기 전에 이름표 규칙만(D-206)"""
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "planned_tests.json")
        subprocess.run([sys.executable, "-I", os.path.join(os.path.dirname(os.path.abspath(__file__)), "extract_planned_tests.py"),
                        "--repo", repo, "--out", out], stdout=subprocess.DEVNULL, check=False)
        planned_doc = load_json(out, None)
    if planned_doc is None:
        print("TEST_TAGS RESULT: FAIL phase=%d reason=no_planned_tests_json" % phase)
        return 1
    st = read_tags(repo, phase, planned_doc)
    bad = {"missing_in_source": st["missing"], "duplicate_ids": st["duplicates"], "orphan_or_typo_ids": st["typo"],
           "tag_placement_problems": st["placement"], "fixed_bugs_without_tag": [b for b in fixed_bugs(repo) if b not in st["by_id"]]}
    if not planned_doc.get("r4_pass"):
        bad["planned_list"] = ["r4_pass=false"]
    for k, v in bad.items():
        if v:
            print("%s: %s" % (k, ", ".join(v[:40])))
    n = sum(len(v) for v in bad.values())
    print("TEST_TAGS RESULT: %s phase=%d required=%d tagged=%d problems=%d" % ("FAIL" if n else "PASS", phase, len(st["required"]), len(st["by_id"]), n))
    return 1 if n else 0


def main(argv):
    usage = ("usage: check_required_tests.py <run_dir> [--phase N] [--repo <dir>]\n"
             "       check_required_tests.py --evidence --phase N [--repo <dir>] [--out <file.json>] [<run_dir>]\n"
             "       check_required_tests.py --tags --phase N [--repo <dir>]")
    repo = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
    phase = 0
    evidence = False
    tags_only = False
    out_path = None
    positional = []
    i = 1
    try:
        while i < len(argv):
            if argv[i] == "--phase":
                phase = int(argv[i + 1]); i += 2
            elif argv[i] == "--repo":
                repo = os.path.abspath(argv[i + 1]); i += 2
            elif argv[i] == "--evidence":
                evidence = True; i += 1
            elif argv[i] == "--tags":
                tags_only = True; i += 1
            elif argv[i] == "--out":
                out_path = os.path.abspath(argv[i + 1]); i += 2
            elif argv[i].startswith("--"):
                print("unknown arg " + argv[i], file=sys.stderr); return 2
            else:
                positional.append(argv[i]); i += 1
    except (IndexError, ValueError):
        print(usage, file=sys.stderr)
        return 2
    if tags_only:
        if evidence or positional or out_path is not None:
            print(usage, file=sys.stderr)
            return 2
        return tags_main(repo, phase)
    if evidence:
        if len(positional) > 1:
            print(usage, file=sys.stderr)
            return 2
        if out_path is None and positional:
            out_path = os.path.join(os.path.abspath(positional[0]), "required_evidence.json")
        return evidence_main(repo, phase, out_path)
    if len(positional) != 1 or out_path is not None:
        print(usage, file=sys.stderr)
        return 2
    run_dir = os.path.abspath(positional[0])
    planned_doc = load_json(os.path.join(run_dir, "planned_tests.json"), None)
    if planned_doc is None:
        print("REQUIRED_TESTS RESULT: FAIL phase=%d reason=no_planned_tests_json" % phase)
        return 1
    st = read_tags(repo, phase, planned_doc)
    planned, required, pending, by_id, waived = st["planned"], st["required"], st["pending"], st["by_id"], st["waived"]
    duplicates, typo, placement, missing = st["duplicates"], st["typo"], st["placement"], st["missing"]
    xml_headless = read_xml_cases(run_dir, "gdunit")
    xml_windowed = read_xml_cases(run_dir, "gdunit_wnd")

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
    for bid in fixed_bugs(repo):
        ts = by_id.get(bid, [])
        ok = bool(ts) and all((xml_windowed if windowed(bid, {}, t) else xml_headless).get((t["classname"], t["func"])) == "passed" for t in ts)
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
