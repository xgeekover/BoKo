#!/usr/bin/env python3
"""C9 종합 판정 · C10 보고서 (TEST_PLAN §4.2·§4.3·§4.4, ADR-0002 V1~V7, ADR-0021 V8~V11·PI·L1·T1·M1~M7·S1·R1~R5, Queen D-086 V12).

하나라도 fail이면 FAIL. 판정은 엔진 밖(표준 라이브러리만)에서 산출물(run.json·logs·XML·JSON)로 한다.
"해당 없음(not_applicable)"은 정본에 처리가 없는 '아직 만들어지지 않은 도구' 경우에만, 그 도구의 도입 Phase(DUE_PHASE) 전에만 허용한다
  — `--phase` ≥ 도입 Phase면 같은 상황이 fail이다(PHASE1_NOTES N-15). 해당 없음은 verdict.json·summary.md에 따로 보인다.
출력: <run_dir>/verdict.json · summary.md · 마지막 줄 `CI_VERDICT RESULT: PASS|FAIL failed_checks=<n>`.
자기 검증(--selftest): tests/fixtures/ci_selftest/<id>/{run/, expected.json}을 기록 재생(replay)으로 판정해 기대와 대조
  → 마지막 줄 `CI_SELFTEST RESULT: PASS|FAIL cases=<n> mismatches=<m>` (TEST_PLAN §4.5, SELF-01~14).
  expected.json `kind: "c8_live"` 견본(`c8_*` — 수정 라운드 B-01)은 재생이 아니라 **매번 실행**이다: 견본 소스 트리 `repo/`와 실행 폴더
  `run/`(계획 목록·XML)의 임시 사본에 **지금의** check_required_tests.py(C8)를 돌려 required_tests.json을 새로 만들고, 그 결과를
  이 판정기의 R1~R5로 판정해 기대와 대조한다(얼린 결과 파일을 다시 읽지 않는다 — C8이 늘 참을 내게 망가지면 여기서 잡힌다).
  `kind: "evidence_live"` 견본(`ev_*` — P7-T, TEST_PLAN §5.6 v0.7.29 E 게이트 최소판)도 매번 실행이다: 견본 저장소 `repo/`에
  지금의 `check_required_tests.py --evidence`를 돌려 마지막 줄 · 종료 코드 · required_evidence.json의 항목 · 행 상태 · 빠진 칸을 기대와 대조한다.
  (P8-T — §5.6 v0.7.35) `ev_p8_*`는 다른 견본에 겹치는 견본(`base` · `remove`)이고 `basis` · `undecidable`(판정 불가 기록으로 채운 항목)도 대조한다.
CU1 · PR1(P5-T — MODULE_SYSTEM §10.3 G-1·G-1′·G-3, REQ-PROC-154): `--phase` ≥ 5(DUE_PHASE)면 CU 단계(check_core_untouched.sh --list — 선언된 콘텐츠
  병합마다 G-1/G-1′ 표식) · PR 단계(plug_rehearsal.py run — `--rehearsal`)가 있어야 하고 PASS여야 한다. 그 전 Phase에서 단계 기록도 요청도
  없으면 검사를 만들지 않는다(기존 판정 불변 — test_ci_selftest.gd).
PL1(P7-T2 — Queen D-145 · D-155, ARCHITECTURE §10.2 "저장소 경로 길이"): C4_paths 단계(check_path_length.py — 추적 파일 경로 최대 길이 ≤ 230자)의
  마지막 줄 `PATH_LENGTH RESULT:` 하나 — PASS면 pass, WARN(넘는 경로 있음 — Windows 260자 한도, 짧은 clone 폴더 전제)이면 **warn**(경고 — failed에 세지
  않음, verdict.json `warnings`), 표식이 없거나 FAIL이면 fail(검사 도구가 망가짐). 단계 기록이 없으면(옛 실행 · 자기 검증 견본) 검사를 만들지 않는다.
G1(수정 라운드 C-5, Queen D-048 — B-08): `--phase` ≥ 1 게이트 실행은 커밋된 깨끗한 트리(run.json commit ≠ nogit, dirty = false)에서만 pass,
  일반 실행(--phase 0)은 dirty여도 경고(warn — 실패로 세지 않음)만. 경고는 verdict.json `warnings`·summary.md에 따로 보인다.
실행: python3 -I tools/ci/judge_ci.py <run_dir> [--replay]   /   python3 -I tools/ci/judge_ci.py --selftest [<fixtures_dir>] [--only <id>]
"""
import datetime
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

ENGINE_VERSION = "4.7.2.stable.official.ed1daf0bf"
GDUNIT_VERSION = "6.2.3"
# 아직 없는 도구의 도입 Phase(이 Phase 전에는 '도구 없음'을 해당 없음으로, 이후에는 fail로). 정본: ARCHITECTURE §13·TEST_PLAN §2·PERFORMANCE_PLAN §5
DUE_PHASE = {"MODULE_CLI": 4, "I18N_CHECK": 1, "SCENE_PERF_CHECK": 2, "ASSET_CHECK": 2,
             "CORE_UNTOUCHED": 5, "PLUG_REHEARSAL": 5}   # P5-T: G-1·G-1′(CU1) · G-3(PR1) — MODULE_SYSTEM §10.3
ANSI_RE = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
FORBIDDEN_LOG = ["Parse Error:", "Failed to load script", "SCRIPT ERROR"]
TEST_SUITE_ROOTS = ["tests/unit", "tests/integration", "tests/module", "tests/scenario", "tests/performance"]   # performance = Phase 2 Q-FX2-3
WINDOWED_SUITE_ROOTS = ["tests/ui"]   # W1(--windowed — TEST_PLAN §4.1 W1 행). 판정 W1 = V 규칙을 gdunit_wnd/에 같은 방식으로
MODULE_CODE_COUNT = 157   # MODULE_SYSTEM §9.5 M6 — 코드 표 개수
# V12(Queen D-086 — 반박 검토 RA-04): 시험이 "아직 없는 남의 몫이라 건너뜀"을 알리는 PENDING 표식 줄(`IT_MR_SCREEN PENDING …` ·
# `MT_TABLE … PENDING(…)` · `… PENDING_NOW_MATCHES` · `LK_T07 PENDING …` 꼴). 대문자 낱말 PENDING이 글자·숫자 뒤가 아닌 자리에서 시작하면 표식이다
# (요약 줄의 소문자 `pending=0`·엔진 문장 "pending callbacks"는 표식이 아니다). 게이트 조건 "PENDING 0"(D-078·D-079)을 기계로 본다.
PENDING_MARK_RE = re.compile(r"(?<![A-Za-z0-9])PENDING")


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return None


def load_json(path):
    t = read(path)
    if t is None:
        return None
    try:
        return json.loads(t)
    except ValueError:
        return None


def nonempty_lines(text):
    return [ANSI_RE.sub("", l).rstrip() for l in (text or "").split("\n") if ANSI_RE.sub("", l).strip()]


class Judge:
    def __init__(self, run_dir, replay=False):
        self.run_dir = os.path.abspath(run_dir)
        self.replay = replay
        self.run = load_json(os.path.join(self.run_dir, "run.json")) or {}
        self.ctx = load_json(os.path.join(self.run_dir, "replay_context.json")) if replay else None
        self.repo = self.run.get("repo", "")
        self.phase = int(self.run.get("phase", 0))
        self.checks = []
        self.warnings = []
        self.stages = {s["id"]: s for s in self.run.get("stages", []) if isinstance(s, dict) and "id" in s}

    # ------------------------------------------------------------------ helpers
    def add(self, cid, status, value="", expected="", evidence="", reason=""):
        self.checks.append({"id": cid, "status": status, "value": value, "expected": expected,
                            "evidence": evidence, "reason": reason})

    def ok(self, cid, cond, value="", expected="", evidence="", reason=""):
        self.add(cid, "pass" if cond else "fail", value, expected, evidence, reason)

    def log(self, stage_id):
        st = self.stages.get(stage_id)
        if not st or not st.get("log"):
            return None
        return read(os.path.join(self.run_dir, st["log"]))

    def ran(self, stage_id):
        st = self.stages.get(stage_id)
        return bool(st) and not st.get("skipped") and st.get("exit") is not None

    def xml_paths(self, sub="gdunit"):
        return sorted(glob.glob(os.path.join(self.run_dir, sub, "**", "results.xml"), recursive=True))

    def mtime(self, path):
        if self.replay and self.ctx is not None:
            rel = os.path.relpath(path, self.run_dir).replace(os.sep, "/")
            return self.ctx.get("mtimes", {}).get(rel)
        try:
            return os.path.getmtime(path)
        except OSError:
            return None

    # ------------------------------------------------------------------ checks
    def check_v1(self):
        bad = [s["id"] for s in self.stages.values() if s.get("exit") in (124, 137)]
        self.ok("V1", not bad and bool(self.stages), ",".join(bad) or "none", "no timeout(124/137)", "run.json stages")

    def check_v2(self):
        need = [sid for sid in self.stages if re.match(r"^C(0|0b|1|2|3|4_\w+|6)$", sid)]
        bad = []
        for sid in ["C0", "C0b", "C1", "C2", "C3", "C6"]:
            if not self.ran(sid):
                bad.append(sid + ":not_run")
        for sid in need:
            st = self.stages[sid]
            if st.get("skipped"):
                continue
            if st.get("exit") != 0:
                bad.append("%s:%s" % (sid, st.get("exit")))
        self.ok("V2", not bad, ",".join(bad) or "all 0", "C0~C4·C6 exit 0", "run.json stages")

    def check_v3(self):
        text = self.log("C2") or ""
        m = [l for l in nonempty_lines(text) if l.startswith("CHECK files=")]
        good = False
        n = None
        if len(m) == 1:
            mm = re.match(r"^CHECK files=(\d+) errors=(\d+)$", m[0])
            if mm:
                n = int(mm.group(1))
                good = n >= 1 and int(mm.group(2)) == 0
        if self.replay and self.ctx is not None:
            push_error = bool(self.ctx.get("project_push_error"))
        else:
            proj = read(os.path.join(self.repo, "project.godot")) or ""
            push_error = bool(re.search(r"^\[gdunit4\][^\[]*^report/godot/push_error=true\s*$", proj, re.M | re.S))
        self.ok("V3", good and push_error, "%s push_error=%s" % (m[0] if m else "no CHECK line", push_error),
                "CHECK files=N≥1 errors=0 · [gdunit4] report/godot/push_error=true", self.stages.get("C2", {}).get("log", ""))
        return n

    def check_v4(self):
        xs = self.xml_paths()
        self.ok("V4", len(xs) == 1, str(len(xs)), "exactly 1 results.xml", "gdunit/")
        return xs

    def parse_xml(self, xs):
        suites = {}
        failures = 0
        skipped = 0
        skipped_elems = 0
        testcases = 0
        timestamps = []
        parse_ok = True
        for p in xs:
            try:
                tree = ET.parse(p)
            except ET.ParseError:
                parse_ok = False
                continue
            for suite in tree.iter("testsuite"):
                key = (suite.get("package", "").strip("/") + "/" + suite.get("name", "")).lstrip("/")
                cases = list(suite.iter("testcase"))
                suites[key] = suites.get(key, 0) + len(cases)
                testcases += len(cases)
                try:
                    skipped += int(suite.get("skipped", "0") or 0)
                except ValueError:
                    pass
                if suite.get("timestamp"):
                    timestamps.append(suite.get("timestamp"))
            failures += sum(1 for _ in tree.iter("failure")) + sum(1 for _ in tree.iter("error"))
            skipped_elems += sum(1 for _ in tree.iter("skipped"))
        return {"suites": suites, "failures": failures, "skipped": skipped, "skipped_elems": skipped_elems,
                "testcases": testcases, "timestamps": timestamps, "parse_ok": parse_ok}

    def static_test_counts(self, roots=None):
        if self.replay and self.ctx is not None:
            return self.ctx.get("static_test_counts" if roots is None else "static_test_counts_wnd", {})
        out = {}
        for root in (roots or TEST_SUITE_ROOTS):
            base = os.path.join(self.repo, root)
            for dirpath, dirnames, filenames in os.walk(base):
                if os.path.exists(os.path.join(dirpath, ".gdignore")):
                    dirnames[:] = []
                    continue
                dirnames[:] = [d for d in dirnames if not d.startswith(".")]
                for name in filenames:
                    if not name.endswith(".gd"):
                        continue
                    full = os.path.join(dirpath, name)
                    text = read(full) or ""
                    if not (name.startswith("test_") or "extends GdUnitTestSuite" in text):
                        continue
                    n = len(re.findall(r"^func test_\w*\s*\(", text, re.M))
                    if n:
                        rel = os.path.relpath(full, self.repo).replace(os.sep, "/")
                        out[rel[:-3]] = n
        return out

    def check_v5_v6_v8(self, xr):
        self.ok("V5", xr["parse_ok"] and xr["failures"] == 0 and bool(xr["suites"]), str(xr["failures"]),
                "<failure>+<error> elements = 0", "results.xml")
        static = self.static_test_counts()
        diffs = []
        for f, n in sorted(static.items()):
            if xr["suites"].get(f, 0) != n:
                diffs.append("%s:%s/%d" % (f, xr["suites"].get(f, 0), n))
        for f in sorted(xr["suites"]):
            if f not in static:
                diffs.append("%s:xml_only" % f)
        total_static = sum(static.values())
        self.ok("V6", not diffs and total_static == xr["testcases"] and total_static > 0,
                "xml=%d static=%d %s" % (xr["testcases"], total_static, " ".join(diffs[:8])),
                "per suite <testcase> = func test_", "results.xml · tests/**")
        waivers = (load_json(os.path.join(self.repo, "tests", "waivers.json")) or {}).get("waivers", []) if not self.replay else []
        self.ok("V8", xr["skipped"] == 0 and xr["skipped_elems"] == 0, "skipped=%d elems=%d waivers=%d" % (
            xr["skipped"], xr["skipped_elems"], len(waivers)), "0 (waivers only)", "results.xml")

    def check_v7(self):
        allowed = []
        if not self.replay:
            allowed = [a.get("pattern", "") for a in (load_json(os.path.join(self.repo, "tests", "expected_log_errors.json")) or {}).get("allowed", [])]
        hits = []
        for sid in [s for s in self.stages if re.match(r"^C(2|3|4_\w+|5|6)$", s)]:
            for line in nonempty_lines(self.log(sid)):
                for bad in FORBIDDEN_LOG:
                    if bad in line and not any(a and a in line for a in allowed):
                        hits.append("%s: %s" % (sid, line[:120]))
        self.ok("V7", not hits, "%d hits %s" % (len(hits), hits[:3]), "no Parse Error/Failed to load script/SCRIPT ERROR", "logs/C2~C6")

    def check_v9(self, xr):
        start = self.run.get("start_epoch")
        end = self.run.get("end_epoch")
        problems = []
        if self.run.get("run_dir_preexisted") is not False:
            problems.append("run_dir_preexisted")
        if start is None or end is None:
            problems.append("no start/end")
        else:
            arts = []
            for pat in ["logs/*", "gdunit/**/*", "gdunit_wnd/**/*", "planned_tests.json", "required_tests.json", "solvability.json", "module_report.json"]:
                arts += [p for p in glob.glob(os.path.join(self.run_dir, pat), recursive=True) if os.path.isfile(p)]
            arts = [p for p in arts if not os.path.basename(p).startswith("C9_")]   # 판정기 자신의 로그(판정 뒤에 쓰임)
            for p in arts:
                mt = self.mtime(p)
                if mt is None or mt < start - 2 or mt > end + 2:
                    problems.append("mtime:" + os.path.relpath(p, self.run_dir))
            for ts in xr["timestamps"]:
                try:
                    t = datetime.datetime.strptime(ts[:19], "%Y-%m-%dT%H:%M:%S").replace(tzinfo=datetime.timezone.utc).timestamp()
                except ValueError:
                    problems.append("bad timestamp " + ts)
                    continue
                if t < start - 120 or t > end + 2:
                    problems.append("xml timestamp " + ts)
            rep = os.path.join(self.run_dir, "module_report.json")
            if os.path.exists(rep):
                rj = load_json(rep) or {}
                c5 = self.stages.get("C5", {})
                if "validator" not in rj or (self.mtime(rep) or 0) < c5.get("start_epoch", end) - 1:
                    problems.append("module_report stale/no validator")
        self.ok("V9", not problems, ", ".join(problems[:6]) or "fresh", "new dir · mtimes ∈ [start,end] · XML UTC ∈ [start−2min,end]", "run.json")

    def check_v10(self, n):
        if self.replay and self.ctx is not None:
            count = self.ctx.get("external_gd_count")
        else:
            count = 0
            for dirpath, dirnames, filenames in os.walk(self.repo):
                rel = os.path.relpath(dirpath, self.repo).replace(os.sep, "/")
                if rel != "." and os.path.exists(os.path.join(dirpath, ".gdignore")):
                    dirnames[:] = []
                    continue
                dirnames[:] = [d for d in dirnames if not d.startswith(".") and not (rel == "." and d == "addons")]
                count += sum(1 for f in filenames if f.endswith(".gd"))
        self.ok("V10", n is not None and n == count, "C2=%s outside=%s" % (n, count), "equal", "logs/C2 · repo walk")

    def check_v11(self, xr):
        lines = [l for l in nonempty_lines(self.log("C6")) if "Overall Summary:" in l]
        good = False
        val = "summary lines=%d" % len(lines)
        if len(lines) == 1:
            tc = re.search(r"(\d+) test cases", lines[0])
            orph = re.search(r"(\d+) orphans", lines[0])
            if tc and orph:
                good = int(tc.group(1)) == xr["testcases"] and int(orph.group(1)) == 0
                val = "summary=%s xml=%d orphans=%s" % (tc.group(1), xr["testcases"], orph.group(1))
        self.ok("V11", good, val, "1 summary · count = XML · orphans 0", "logs/C6")

    def check_v12(self):
        """V12(Queen D-086 — RA-04): C6 로그(창 모드 W1을 돌렸으면 그 로그도)에 PENDING 표식 줄이 하나라도 있으면 fail.
        "PENDING이면 건너뛰고 통과" 갈래가 남아 화면·검증기 회귀가 녹색으로 지나가는 것을 막는다 — 전에는 게이트 전 수작업 grep만 있었다.
        C6 로그가 없으면(C6이 돌지 않음) 이 검사는 볼 것이 없다 — 그 실행은 V2·V11이 fail로 판정한다."""
        parts = []
        hits = []
        seen = False
        for sid in ["C6", "W1"]:
            text = self.log(sid)
            if text is None:
                continue
            seen = True
            lines = [l for l in nonempty_lines(text) if PENDING_MARK_RE.search(l)]
            parts.append("%s=%d" % (sid, len(lines)))
            hits += ["%s: %s" % (sid, l[:140]) for l in lines]
        value = " ".join(parts) if seen else "no C6 log (V2·V11 judge)"
        if hits:
            value += " " + " | ".join(hits[:3])
        self.ok("V12", not hits, value, "0 PENDING marker lines in the C6 (and W1) log", "logs/C6 · logs/W1")

    def check_w1(self):
        """W1 창 모드 GdUnit4(--windowed일 때만 — 기록에 W1 단계가 없는 실행은 이 검사를 만들지 않는다: 판정·SELF 결과 불변).
        V 규칙을 gdunit_wnd/에 같은 방식으로: 시간 제한 안·종료 0(V1·V2) · results.xml 정확히 1개(V4) · <failure>/<error> 0(V5) ·
        suite별 testcase = tests/ui 정적 func test_ 수(V6) · skipped 0(V8) · 로그 금지 줄 0(V7) · Overall Summary 1줄·수 일치·orphans 0(V11)."""
        if "W1" not in self.stages and not self.run.get("windowed"):
            return
        bad = []
        st = self.stages.get("W1")
        if not self.ran("W1"):
            bad.append("W1:not_run")
        elif st.get("exit") in (124, 137):
            bad.append("V1:timeout")
        elif st.get("exit") != 0:
            bad.append("V2:exit=%s" % st.get("exit"))
        xs = self.xml_paths("gdunit_wnd")
        if len(xs) != 1:
            bad.append("V4:results.xml=%d" % len(xs))
        xr = self.parse_xml(xs)
        if not xr["parse_ok"] or xr["failures"] != 0 or not xr["suites"]:
            bad.append("V5:failures=%d" % xr["failures"])
        static = self.static_test_counts(WINDOWED_SUITE_ROOTS)
        diffs = ["%s:%s/%d" % (f, xr["suites"].get(f, 0), n) for f, n in sorted(static.items()) if xr["suites"].get(f, 0) != n]
        diffs += ["%s:xml_only" % f for f in sorted(xr["suites"]) if f not in static]
        if diffs or sum(static.values()) != xr["testcases"] or not static:
            bad.append("V6:" + " ".join(diffs[:6]))
        if xr["skipped"] or xr["skipped_elems"]:
            bad.append("V8:skipped=%d" % (xr["skipped"] + xr["skipped_elems"]))
        lines = nonempty_lines(self.log("W1"))
        hits = [l for l in lines for b in FORBIDDEN_LOG if b in l]
        if hits:
            bad.append("V7:%d" % len(hits))
        summ = [l for l in lines if "Overall Summary:" in l]
        tc = re.search(r"(\d+) test cases", summ[0]) if len(summ) == 1 else None
        orph = re.search(r"(\d+) orphans", summ[0]) if len(summ) == 1 else None
        if not (tc and orph and int(tc.group(1)) == xr["testcases"] and int(orph.group(1)) == 0):
            bad.append("V11:summary=%s" % (summ[0][:80] if summ else "none"))
        self.ok("W1", not bad, "testcases=%d %s" % (xr["testcases"], ",".join(bad) or "all V rules pass"),
                "W1 windowed GdUnit4: V1·V2·V4~V8·V11 on gdunit_wnd/", "gdunit_wnd/ · logs/W1")

    def check_w2(self):
        """W2 화면 순회·기준 그림(--w2 선택 — P4-D E-7. 기록에 W2 단계도 w2 요청도 없는 실행은 이 검사를 만들지 않는다: 판정·SELF 결과 불변).
        통과 = W2 단계가 시간 안·종료 0 · 로그 마지막 `W2_RESULT: PASS` 줄(앱이 끝까지 돌고 찍어야 할 그림을 다 찍음 · 창 크기 맞음).
        그림 차이(review)·기준 없음(candidates)은 **사람 확인 요청 경고**(UI_UX_SPEC §11.2 — 자동 실패 아님).
        (P7-T2 — Queen D-160) `W2_RESULT: PASS_WITH_SKIPS … skipped=<해상도,…>` = 쓸 수 있는 화면에 안 들어가 창 관리자가 줄인 해상도를 건너뜀(창 조건 —
        ui_baseline.gd · 줄 `W2_SKIP <해상도> got=… reason=…`): 단계 종료 0이면 **warn**(통과로 세지 않음 · 실패도 아님) + 경고 줄 하나."""
        if "W2" not in self.stages and not self.run.get("w2"):
            return
        bad = []
        st = self.stages.get("W2")
        if not self.ran("W2"):
            bad.append("W2:not_run")
        elif st.get("exit") in (124, 137):
            bad.append("V1:timeout")
        res = [l for l in nonempty_lines(self.log("W2")) if l.startswith("W2_RESULT:")]
        m = re.match(r"^W2_RESULT: (PASS_WITH_SKIPS|PASS|FAIL) shots=(\d+) expected=(\d+) review=(\d+) candidates=(\d+)", res[-1]) if res else None
        if not m:
            bad.append("no W2_RESULT line")
        elif m.group(1) == "FAIL" or (st or {}).get("exit") != 0:
            bad.append(res[-1][:160])
        if m and m.group(1) != "FAIL" and (int(m.group(4)) or int(m.group(5))):
            self.warnings.append("W2 사람 확인 요청 — 그림 차이 %s · 기준 없음(후보) %s (w2/w2_report.md — 자동 실패 아님)" % (m.group(4), m.group(5)))
        exp = "W2 tour finished · every expected picture taken (diffs = human review, not fail; sizes the monitor cannot hold = skipped, warn)"
        if not bad and m and m.group(1) == "PASS_WITH_SKIPS":
            sk = re.search(r" skipped=(\S+)", res[-1])
            sizes = sk.group(1) if sk else "?"
            self.add("W2", "warn", res[-1][:160], exp, "w2/w2_report.json · logs/W2", "sizes skipped (window condition): %s" % sizes)
            self.warnings.append("W2 건너뜀(창 조건 — 통과 아님, D-160) — 해상도 %s는 쓸 수 있는 화면에 안 들어가 창이 줄어 재지 않음(logs/W2 W2_SKIP 줄 · w2/w2_report.md)" % sizes)
            return
        self.ok("W2", not bad, ",".join(bad) or res[-1][:160], exp, "w2/w2_report.json · logs/W2")

    def check_cu(self):
        """CU1 — G-1·G-1′ 변경 범위(MODULE_SYSTEM §10.3, P5-T). CU 단계 = `check_core_untouched.sh --list tools/ci/check_core_untouched.json`:
        선언된 콘텐츠 병합마다 `CORE_UNTOUCHED RESULT:` 한 줄 + 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS|FAIL merges= pass= fail= required= uncovered=`.
        통과 = 단계가 시간 안·종료 0 · 요약 줄 PASS · merges ≥ 1(공허 통과 금지) · 병합 표식 수 = merges이고 모두 PASS · uncovered 없음
        (since 이후 새로 생긴 modules/ 폴더가 모두 PASS인 추가 병합에 들어 있다). phase < 5이고 단계 기록이 없으면 검사를 만들지 않는다."""
        st = self.stages.get("CU")
        if st is None and self.phase < DUE_PHASE["CORE_UNTOUCHED"]:
            return
        bad = []
        if not self.ran("CU"):
            bad.append("CU:not_run")
        elif st.get("exit") in (124, 137):
            bad.append("V1:timeout")
        ls = nonempty_lines(self.log("CU"))
        marks = [l for l in ls if l.startswith("CORE_UNTOUCHED RESULT:")]
        summ = [l for l in ls if l.startswith("CORE_UNTOUCHED_LIST RESULT:")]
        m = re.match(r"^CORE_UNTOUCHED_LIST RESULT: (PASS|FAIL) merges=(\d+) pass=(\d+) fail=(\d+) required=(\S+) uncovered=(\S+)", summ[-1]) \
            if len(summ) == 1 else None
        if self.ran("CU"):
            if not m:
                bad.append("no single CORE_UNTOUCHED_LIST line")
            else:
                merges = int(m.group(2))
                if m.group(1) != "PASS":
                    bad.append(summ[0][:160])
                if merges < 1:
                    bad.append("merges=0 (no content merge declared — vacuous pass forbidden)")
                if len(marks) != merges or int(m.group(3)) != merges:
                    bad.append("markers=%d pass=%s merges=%d" % (len(marks), m.group(3), merges))
                if any(not x.startswith("CORE_UNTOUCHED RESULT: PASS ") for x in marks):
                    bad.append("a merge is not PASS")
                if m.group(6) != "-":
                    bad.append("uncovered=" + m.group(6))
            if (st or {}).get("exit") != 0:
                bad.append("exit=%s" % (st or {}).get("exit"))
        self.ok("CU1", not bad, ",".join(bad) or summ[-1][:160], "G-1/G-1′ PASS for every declared content merge (≥1) · new modules covered",
                "logs/CU_core_untouched.log")

    def check_pr(self):
        """PR1 — G-3 플러그 리허설(MODULE_SYSTEM §10.3, P5-T). PR 단계 = `plug_rehearsal.py run`(`--rehearsal`). 통과 = 단계가 시간 안·종료 0 ·
        `PLUG_REHEARSAL RESULT:` 표식 정확히 1개(마지막 줄) PASS · worlds_after = worlds_before + 1 · diffs=0.
        phase < 5이고 단계 기록도 `--rehearsal` 요청도 없으면 검사를 만들지 않는다(요청했는데 단계가 없으면 fail — W1과 같은 방식)."""
        st = self.stages.get("PR")
        if st is None and self.phase < DUE_PHASE["PLUG_REHEARSAL"] and not self.run.get("rehearsal"):
            return
        bad = []
        if not self.ran("PR"):
            bad.append("PR:not_run")
        elif st.get("exit") in (124, 137):
            bad.append("V1:timeout")
        ls = nonempty_lines(self.log("PR"))
        marks = [l for l in ls if l.startswith("PLUG_REHEARSAL RESULT:")]
        m = re.match(r"^PLUG_REHEARSAL RESULT: (PASS|FAIL) worlds_before=(\d+) worlds_after=(\d+) diffs=(\d+)$", marks[0]) if len(marks) == 1 else None
        if self.ran("PR"):
            if not m or ls[-1] != marks[0]:
                bad.append("no single PLUG_REHEARSAL RESULT last line")
            elif m.group(1) != "PASS" or int(m.group(3)) != int(m.group(2)) + 1 or int(m.group(4)) != 0:
                bad.append(marks[0][:160])
            if (st or {}).get("exit") != 0:
                bad.append("exit=%s" % (st or {}).get("exit"))
        self.ok("PR1", not bad, ",".join(bad) or (marks[0][:160] if marks else ""), "PLUG_REHEARSAL RESULT: PASS (worlds +1, diffs 0) ×1",
                "logs/PR_plug_rehearsal.log")

    def check_pi(self):
        text = self.log("C0b")
        ls = nonempty_lines(text)
        markers = [l for l in ls if l.startswith("PRE_IMPORT_CHECK RESULT:")]
        good = len(markers) == 1 and markers[0].startswith("PRE_IMPORT_CHECK RESULT: PASS violations=0")
        c0b = self.stages.get("C0b", {})
        c1 = self.stages.get("C1", {})
        order = bool(c0b) and bool(c1) and c1.get("start_epoch", 0) >= c0b.get("end_epoch", float("inf")) - 0.001
        self.ok("PI", good and order, (markers[0] if markers else "no marker") + " order=%s" % order,
                "PRE_IMPORT_CHECK RESULT: PASS violations=0 ×1 · C1 after C0b", "logs/C0b")

    def check_l1(self):
        ls = nonempty_lines(self.log("C3"))
        markers = [l for l in ls if l.startswith("LAYER_CHECK RESULT:")]
        good = len(markers) == 1 and bool(ls) and ls[-1] == markers[0] and markers[0].startswith("LAYER_CHECK RESULT: PASS violations=0")
        self.ok("L1", good, markers[0] if markers else "no marker", "LAYER_CHECK RESULT: PASS violations=0 (last line, ×1)", "logs/C3")

    def check_t1(self):
        parts = []
        failed = False
        na = []
        for tool, sid in [("BRAND_CHECK", "C4_brand"), ("I18N_CHECK", "C4_i18n"), ("SCENE_PERF_CHECK", "C4_scene_perf"), ("ASSET_CHECK", "C4_asset")]:
            st = self.stages.get(sid)
            if st and st.get("skipped") and st.get("skip_reason") == "tool_not_present":
                if self.phase < DUE_PHASE.get(tool, 0):
                    na.append(tool)
                    parts.append("%s:n/a(due P%d)" % (tool, DUE_PHASE[tool]))
                    continue
                failed = True
                parts.append("%s:missing(due P%d)" % (tool, DUE_PHASE.get(tool, 0)))
                continue
            ls = nonempty_lines(self.log(sid))
            markers = [l for l in ls if l.startswith(tool + " RESULT:")]
            good = len(markers) == 1 and markers[0].startswith(tool + " RESULT: PASS")
            failed = failed or not good
            parts.append("%s:%s" % (tool, "PASS" if good else (markers[0] if markers else "no marker")))
        gd = self.stages.get("C4_gdlint")
        parts.append("gdlint:%s" % ("not_enabled" if not gd else gd.get("exit")))
        self.add("T1", "fail" if failed else "pass", "; ".join(parts), "C4 tool markers PASS", "logs/C4_*",
                 "n/a: " + ",".join(na) if na else "")

    def check_m(self):
        text = self.log("C5")
        ls = nonempty_lines(text)
        markers = [l for l in ls if l.startswith("MODULE_VALIDATOR RESULT:")]
        marker = markers[-1] if markers else ""
        modules_dir = (self.ctx or {}).get("module_dirs") if self.replay else None
        if modules_dir is None:
            mdir = os.path.join(self.repo, "modules")
            modules_dir = len([d for d in os.listdir(mdir) if os.path.isdir(os.path.join(mdir, d)) and not d.startswith(".")]) if os.path.isdir(mdir) else 0
        if "ERROR reason=validator_not_implemented" in marker:
            if modules_dir == 0 and self.phase < DUE_PHASE["MODULE_CLI"]:
                for k in range(1, 8):
                    self.add("M%d" % k, "not_applicable", marker, "module CLI (due P%d)" % DUE_PHASE["MODULE_CLI"], "logs/C5",
                             "module validator CLI not implemented yet and 0 modules (phase %d < %d)" % (self.phase, DUE_PHASE["MODULE_CLI"]))
                return "not_applicable"
            for k in range(1, 8):
                self.add("M%d" % k, "fail", marker, "module CLI present", "logs/C5", "validator missing with modules=%d or phase ≥ %d" % (modules_dir, DUE_PHASE["MODULE_CLI"]))
            return "fail"
        c5 = self.stages.get("C5", {})
        self.ok("M1", c5.get("exit") not in (124, 137, None), str(c5.get("exit")), "within timeout", "run.json")
        self.ok("M2", c5.get("exit") == 0, str(c5.get("exit")), "exit 0", "run.json")
        self.ok("M3", len(markers) == 1 and bool(ls) and ls[-1] == marker and marker.startswith("MODULE_VALIDATOR RESULT: PASS"), marker or "no marker", "PASS ×1 last line", "logs/C5")
        rep = load_json(os.path.join(self.run_dir, "module_report.json"))
        fresh = rep is not None and rep.get("format") == "boko.module_report"
        self.ok("M4", fresh, "report=%s" % ("ok" if fresh else "missing/invalid"), "this run's boko.module_report", "module_report.json")
        mods = len(rep.get("modules", [])) if rep else -1
        err_m = re.search(r"\berrors=(\d+)", marker)
        self.ok("M5", rep is not None and mods == modules_dir and err_m is not None and int(err_m.group(1)) == 0,
                "report modules=%s dirs=%s errors=%s" % (mods, modules_dir, err_m.group(1) if err_m else "?"), "equal · errors 0", "module_report.json")
        chk = re.search(r"\bchecks=(\d+)", marker)
        solv = load_json(os.path.join(self.run_dir, "solvability.json")) or {}
        ss = re.search(r"\bstages_solved=(\d+)", marker)
        self.ok("M6", chk is not None and int(chk.group(1)) >= MODULE_CODE_COUNT and ss is not None and int(ss.group(1)) == solv.get("stage_list_total", -1),
                marker, "checks ≥ %d · stages_solved = stage_list total" % MODULE_CODE_COUNT, "logs/C5")
        bad = [l for l in ls if any(b in l for b in FORBIDDEN_LOG)]
        self.ok("M7", not bad, "%d" % len(bad), "no load errors", "logs/C5")
        return "checked"

    def check_s1(self, m_state):
        solv = load_json(os.path.join(self.run_dir, "solvability.json"))
        if solv is None:
            self.add("S1", "fail", "no solvability.json", "C7 ran", "solvability.json")
        elif solv.get("status") == "not_applicable":
            if m_state == "not_applicable":
                self.add("S1", "not_applicable", json.dumps(solv, ensure_ascii=False), "stages = CLI = tests", "solvability.json",
                         "module CLI not implemented yet (due P%d), stage_list total=%s" % (DUE_PHASE["MODULE_CLI"], solv.get("stage_list_total")))
            else:
                self.add("S1", "fail", json.dumps(solv, ensure_ascii=False), "stages = CLI = tests", "solvability.json")
        else:
            self.ok("S1", solv.get("status") == "pass", json.dumps(solv, ensure_ascii=False), "stages = CLI = tests", "solvability.json")

    def check_g1(self):
        """G1 게이트 증거 = 커밋(C-5 — B-08). --phase ≥ 1이면 commit이 있고 dirty가 거짓이어야 pass(아니면 fail),
        --phase 0(매 작업 단위 실행)은 dirty여도 warn(경고 — failed에 세지 않음)."""
        dirty = self.run.get("dirty")
        commit = str(self.run.get("commit") or "nogit")
        val = "commit=%s dirty=%s phase=%d" % (commit[:12], dirty, self.phase)
        exp = "phase ≥ 1: committed clean tree (commit ≠ nogit, dirty=false) · phase 0: warning only"
        clean = dirty is False and commit != "nogit"
        if self.phase >= 1:
            self.ok("G1", clean, val, exp, "run.json", "" if clean else "gate run (--phase %d) on an uncommitted/dirty tree — evidence must match a commit" % self.phase)
        elif dirty is not False:
            self.add("G1", "warn", val, exp, "run.json", "dirty working tree (ordinary run — warning only)")
            self.warnings.append("G1 dirty working tree (phase 0 — warning only; a --phase N gate run would fail)")
        else:
            self.add("G1", "pass", val, exp, "run.json")

    def check_pl(self):
        """PL1 — 저장소 경로 길이(P7-T2, D-145): C4_paths 단계가 있으면 마지막 줄 표식 하나로 pass | warn(넘는 경로) | fail(표식 없음 · FAIL · 단계 종료 ≠ 0)."""
        st = self.stages.get("C4_paths")
        if st is None:
            return
        ls = nonempty_lines(self.log("C4_paths"))
        marks = [l for l in ls if l.startswith("PATH_LENGTH RESULT:")]
        m = re.match(r"^PATH_LENGTH RESULT: (PASS|WARN) max=(\d+) limit=(\d+) over=(\d+) files=(\d+) clone_root_budget=(-?\d+)", marks[0]) \
            if len(marks) == 1 and ls and ls[-1] == marks[0] else None
        exp = "PATH_LENGTH RESULT: PASS (tracked path max ≤ limit) — WARN = warning only (Windows MAX_PATH 260, D-145)"
        val = marks[0][:160] if marks else "no marker"
        if st.get("skipped") or st.get("exit") != 0 or not m:
            self.add("PL1", "fail", val, exp, "logs/C4_paths.log", "path length tool did not finish with one PASS|WARN marker (exit=%s)" % st.get("exit"))
        elif m.group(1) == "WARN":
            self.add("PL1", "warn", val, exp, "logs/C4_paths.log", "tracked paths longer than %s chars: %s" % (m.group(3), m.group(4)))
            self.warnings.append("PL1 tracked path max %s > %s chars (%s files) — Windows clone needs a folder ≤ %s chars or core.longpaths (D-145)" % (
                m.group(2), m.group(3), m.group(4), m.group(6)))
        else:
            self.add("PL1", "pass", val, exp, "logs/C4_paths.log")

    def check_r(self):
        req = load_json(os.path.join(self.run_dir, "required_tests.json"))
        for k in ("r1", "r2", "r3", "r4", "r5"):
            if req is None:
                self.add(k.upper(), "fail", "no required_tests.json", "C8 ran", "required_tests.json")
                continue
            detail = {
                "r1": "required=%s missing=%s" % (req.get("required"), len(req.get("missing_in_source", []))),
                "r2": "dup=%s orphan=%s placement=%s" % (len(req.get("duplicate_ids", [])), len(req.get("orphan_or_typo_ids", [])), len(req.get("tag_placement_problems", []))),
                "r3": "not_executed=%s failed=%s" % (len(req.get("not_executed", [])), len(req.get("failed", []))),
                "r4": "planned_total=%s" % req.get("planned_total"),
                "r5": json.dumps(req.get("r5_detail", {}), ensure_ascii=False),
            }[k]
            self.ok(k.upper(), bool(req.get(k)), detail, "TEST_PLAN §5.3", "required_tests.json")
        removed = (req or {}).get("removed_since_last_gate") or []
        if removed:
            self.warnings.append("removed_since_last_gate=%d (%s) vs %s — TEST_PLAN §5.3" % (
                len(removed), ",".join(removed[:20]), (req or {}).get("last_gate_evidence")))

    # ------------------------------------------------------------------ run
    def judge(self):
        self.check_v1()
        self.check_v2()
        n = self.check_v3()
        xs = self.check_v4()
        xr = self.parse_xml(xs)
        self.check_v5_v6_v8(xr)
        self.check_v7()
        self.check_v9(xr)
        self.check_v10(n)
        self.check_v11(xr)
        self.check_v12()
        self.check_w1()
        self.check_w2()
        self.check_cu()
        self.check_pr()
        self.check_pi()
        self.check_l1()
        self.check_t1()
        self.check_pl()
        m_state = self.check_m()
        self.check_s1(m_state)
        self.check_r()
        self.check_g1()
        failed = [c["id"] for c in self.checks if c["status"] == "fail"]
        na = [c["id"] for c in self.checks if c["status"] == "not_applicable"]
        result = "PASS" if not failed else "FAIL"
        return {"format": "boko.ci_verdict", "run_id": self.run.get("run_id"), "phase": self.phase, "result": result,
                "failed_checks": len(failed), "failed": failed, "not_applicable": na, "warnings": self.warnings, "checks": self.checks,
                "testcases": xr["testcases"], "replay": self.replay}


def write_summary(run_dir, run, verdict):
    lines = ["# CI 요약 — %s" % verdict.get("run_id"), "",
             "- 판정: **%s** (failed_checks=%d) · Phase 기준 `--phase %s`" % (verdict["result"], verdict["failed_checks"], verdict["phase"]),
             "- 시작·끝(UTC): %s → %s · 커밋 `%s`%s" % (run.get("start_utc"), run.get("end_utc"), run.get("commit"), " (dirty)" if run.get("dirty") else ""),
             "- 엔진 `%s` · GdUnit4 `%s` · Python `%s`" % (run.get("versions", {}).get("godot"), run.get("versions", {}).get("gdunit4"), run.get("versions", {}).get("python")),
             "- GdUnit4 testcase: %s" % verdict.get("testcases"),
             "- 해당 없음(아직 없는 도구 — 도입 Phase 전): %s" % (", ".join(verdict["not_applicable"]) or "없음"),
             "- 경고(실패로 세지 않음): %s" % ("; ".join(verdict.get("warnings", [])) or "없음"), "",
             "| 검사 | 판정 | 값 | 기대 | 근거 |", "|---|---|---|---|---|"]
    for c in verdict["checks"]:
        val = str(c["value"]).replace("|", "\\|")[:160]
        lines.append("| %s | %s | %s | %s | %s |" % (c["id"], c["status"], val, str(c["expected"]).replace("|", "\\|"), c["evidence"]))
    lines += ["", "| 단계 | 종료 코드 | ms | 제한 s | 로그 |", "|---|---|---|---|---|"]
    for s in run.get("stages", []):
        lines.append("| %s | %s | %s | %s | %s |" % (s.get("id"), "skipped(%s)" % s.get("skip_reason") if s.get("skipped") else s.get("exit"),
                                                    s.get("duration_ms"), s.get("timeout_s"), s.get("log", "")))
    with open(os.path.join(run_dir, "summary.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def judge_dir(run_dir, replay, write=True):
    j = Judge(run_dir, replay)
    v = j.judge()
    if write:
        with open(os.path.join(run_dir, "verdict.json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump(v, f, ensure_ascii=False, indent=1)
            f.write("\n")
        write_summary(run_dir, j.run, v)
    return v


HERE = os.path.dirname(os.path.abspath(__file__))
CHECK_REQUIRED = os.path.join(HERE, "check_required_tests.py")


def selftest_c8_live(case_dir, exp):
    """C8 살아 있는 자기 검증(B-01): 견본 run/의 임시 사본에서 얼린 required_tests.json을 지우고 **지금의** check_required_tests.py를
    견본 소스 트리 repo/에 돌린 뒤, 새 결과를 이 판정기의 check_r(R1~R5)로 판정해 expected.json과 대조한다.
    → (good, got_result, failed_ids, note)"""
    tmp = tempfile.mkdtemp(prefix="boko_c8_selftest_")
    try:
        run_copy = os.path.join(tmp, "run")
        shutil.copytree(os.path.join(case_dir, "run"), run_copy)
        stale = os.path.join(run_copy, "required_tests.json")
        if os.path.exists(stale):
            os.remove(stale)
        try:
            p = subprocess.run([sys.executable, "-I", CHECK_REQUIRED, run_copy, "--phase", str(int(exp.get("phase", 0))),
                                "--repo", os.path.join(case_dir, "repo")], stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
            out = p.stdout
        except (OSError, subprocess.SubprocessError) as e:
            return False, "ERROR", [], "c8 did not run: %s" % e
        req = load_json(os.path.join(run_copy, "required_tests.json"))
        if req is None:
            return False, "ERROR", [], "c8 wrote no required_tests.json"
        j = Judge(run_copy, replay=True)
        j.check_r()
        status = {c["id"]: c["status"] for c in j.checks}
        failed = [cid for cid, st in sorted(status.items()) if st == "fail"]
        got = "PASS" if not failed else "FAIL"
        problems = []
        for cid, want in sorted((exp.get("checks") or {}).items()):
            if status.get(cid) != want:
                problems.append("%s=%s(want %s)" % (cid, status.get(cid), want))
        for field, ids in sorted((exp.get("contains") or {}).items()):
            lacking = [x for x in ids if x not in (req.get(field) or [])]
            if lacking:
                problems.append("%s lacks %s" % (field, lacking))
        for field in exp.get("empty", []):
            if req.get(field):
                problems.append("%s not empty %s" % (field, req.get(field)[:5]))
        last = [l for l in out.split("\n") if l.strip()]
        line_ok = bool(last) and last[-1].startswith("REQUIRED_TESTS RESULT: %s " % exp.get("result")) and req.get("result") == exp.get("result")
        if not line_ok:
            problems.append("result line %r / json %r" % (last[-1] if last else "", req.get("result")))
        good = got == exp.get("result") and not problems
        return good, got, failed, ";".join(problems)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def selftest_evidence_live(case_dir, exp):
    """E 게이트 최소판 살아 있는 자기 검증(P7-T): 견본 repo/에 **지금의** check_required_tests.py --evidence를 돌려
    결과 줄 · 종료 코드 · JSON(result · items[].status · items[].missing_fields · rows[].status)을 expected.json과 대조한다.
    (P8-T) `base` = 다른 견본의 repo/를 먼저 깔고 `remove`(상대 경로)를 지운 뒤 이 견본의 repo/를 덮는다 — 이 견본 폴더에는 **다른 것만** 있다.
    `basis`(항목 → record | undecidable) = JSON items[].basis · 항목 줄 끝 ` basis=…` · `undecidable` = counts.undecidable. `outcome`(항목 → PASS | PROBLEM | FAIL)도 같다. `line_has`(항목 → 글) = 그 항목 줄에 있어야 할 글. `basis`가 없는 견본(P7)은
    출력에 basis · outcome이 전혀 없어야 한다(P7 출력 꼴 유지).
    → (good, got_result, not_present_ids, note)"""
    tmp = tempfile.mkdtemp(prefix="boko_evidence_selftest_")
    try:
        out_json = os.path.join(tmp, "required_evidence.json")
        repo = os.path.join(case_dir, "repo")
        if exp.get("base"):
            merged = os.path.join(tmp, "repo")
            shutil.copytree(os.path.join(os.path.dirname(case_dir), exp["base"], "repo"), merged)
            for rel in exp.get("remove", []):
                os.remove(os.path.join(merged, rel))   # 없는 파일을 지우라는 견본은 잘못된 견본 — 조용히 넘기지 않는다
            if os.path.isdir(repo):
                shutil.copytree(repo, merged, dirs_exist_ok=True)
            repo = merged
        try:
            p = subprocess.run([sys.executable, "-I", CHECK_REQUIRED, "--evidence", "--phase", str(int(exp.get("phase", 0))),
                                "--repo", repo, "--out", out_json],
                               stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
        except (OSError, subprocess.SubprocessError) as e:
            return False, "ERROR", [], "evidence did not run: %s" % e
        doc = load_json(out_json)
        if doc is None:
            return False, "ERROR", [], "evidence wrote no json (exit %s) %s" % (p.returncode, p.stderr.strip()[-200:])
        got = doc.get("result")
        want = exp.get("result")
        problems = []
        last = [l for l in p.stdout.split("\n") if l.strip()]
        if not (last and last[-1].startswith("REQUIRED_EVIDENCE RESULT: %s phase=" % want)):
            problems.append("result line %r" % (last[-1] if last else ""))
        if p.returncode != (0 if want == "COMPLETE" else 1):
            problems.append("exit %s" % p.returncode)
        items = {it.get("id"): it for it in doc.get("items", [])}
        for iid, st in sorted((exp.get("items") or {}).items()):
            if (items.get(iid) or {}).get("status") != st:
                problems.append("%s=%s(want %s)" % (iid, (items.get(iid) or {}).get("status"), st))
        for iid, fields in sorted((exp.get("missing") or {}).items()):
            have = (items.get(iid) or {}).get("missing_fields") or []
            if sorted(have) != sorted(fields):
                problems.append("%s missing %s(want %s)" % (iid, have, fields))
        if "basis" in exp:
            for key in ("basis", "outcome"):
                tails = {l.split()[1]: re.search(r"\) .*\b%s=(\w+)" % key, l) for l in last if l.startswith("EVIDENCE_ITEM ")}
                printed = {iid: m.group(1) for iid, m in tails.items() if m}
                have = {iid: it.get(key) for iid, it in items.items() if it.get(key)}
                if have != exp.get(key) or printed != exp.get(key):
                    problems.append("%s json %s / printed %s (want %s)" % (key, have, printed, exp.get(key)))
            if (doc.get("counts") or {}).get("undecidable") != exp.get("undecidable"):
                problems.append("undecidable %s(want %s)" % ((doc.get("counts") or {}).get("undecidable"), exp.get("undecidable")))
            for iid, text in sorted((exp.get("line_has") or {}).items()):
                if not any(l.startswith("EVIDENCE_ITEM %s " % iid) and text in l for l in last):
                    problems.append("%s line lacks %r" % (iid, text))
        elif "basis" in p.stdout or "outcome" in p.stdout or "undecidable" in doc.get("counts", {}) or any("basis" in it for it in items.values()):
            problems.append("basis in an output without basis")
        rows = {r.get("row"): r.get("status") for r in doc.get("rows", [])}
        for row, st in sorted((exp.get("rows") or {}).items()):
            if rows.get(row) != st:
                problems.append("row %s=%s(want %s)" % (row, rows.get(row), st))
        not_present = [iid for iid, it in sorted(items.items()) if it.get("status") != "PRESENT"]
        good = got == want and not problems
        return good, got, not_present, ";".join(problems)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def selftest(fixtures, only=None):
    cases = sorted(d for d in os.listdir(fixtures) if os.path.isdir(os.path.join(fixtures, d)))
    mismatches = 0
    rows = []
    for c in cases:
        if only and c != only:
            continue
        exp = load_json(os.path.join(fixtures, c, "expected.json")) or {}
        if exp.get("kind") == "c8_live":
            good, got, failed, note = selftest_c8_live(os.path.join(fixtures, c), exp)
            if not good:
                mismatches += 1
            rows.append((c, exp.get("result"), got, ",".join(failed) or "-", "OK live-c8" if good else "MISMATCH live-c8 " + note))
            continue
        if exp.get("kind") == "evidence_live":
            good, got, failed, note = selftest_evidence_live(os.path.join(fixtures, c), exp)
            if not good:
                mismatches += 1
            rows.append((c, exp.get("result"), got, ",".join(failed) or "-", "OK live-evidence" if good else "MISMATCH live-evidence " + note))
            continue
        v = judge_dir(os.path.join(fixtures, c, "run"), True, write=False)
        must = exp.get("must_fail", [])
        missing = [m for m in must if m not in v["failed"]]
        extra_ok = all(v["failed"].count(x) for x in must)
        req = load_json(os.path.join(fixtures, c, "run", "required_tests.json")) or {}
        contains_missing = [m for m in exp.get("missing_in_source_contains", []) if m not in req.get("missing_in_source", [])]
        run = load_json(os.path.join(fixtures, c, "run", "run.json")) or {}
        ran = [s.get("id") for s in run.get("stages", []) if not s.get("skipped")]
        ran_forbidden = [s for s in exp.get("stage_not_run", []) if s in ran]
        status = {ch["id"]: ch["status"] for ch in v["checks"]}
        warn_missing = [w for w in exp.get("must_warn", []) if status.get(w) != "warn"]
        good = (v["result"] == exp.get("result") and not missing and extra_ok and not contains_missing and not ran_forbidden
                and not warn_missing)
        if not good:
            mismatches += 1
        rows.append((c, exp.get("result"), v["result"], ",".join(v["failed"]) or "-", "OK" if good else "MISMATCH missing=%s ran=%s warn=%s" % (
            missing + contains_missing, ran_forbidden, warn_missing)))
    for r in rows:
        print("SELFTEST %-10s expected=%-4s got=%-4s failed=[%s] %s" % r)
    print("CI_SELFTEST RESULT: %s cases=%d mismatches=%d" % ("PASS" if mismatches == 0 and rows else "FAIL", len(rows), mismatches))
    return 0 if mismatches == 0 and rows else 1


def main(argv):
    if len(argv) >= 2 and argv[1] == "--selftest":
        here = os.path.dirname(os.path.abspath(__file__))
        fixtures = os.path.abspath(os.path.join(here, "..", "..", "tests", "fixtures", "ci_selftest"))
        only = None
        rest = argv[2:]
        if rest and not rest[0].startswith("--"):
            fixtures = os.path.abspath(rest[0]); rest = rest[1:]
        if len(rest) >= 2 and rest[0] == "--only":
            only = rest[1]
        return selftest(fixtures, only)
    if len(argv) < 2:
        print(__doc__)
        return 2
    replay = "--replay" in argv
    v = judge_dir(argv[1], replay)
    for c in v["checks"]:
        print("%-4s %-14s %s" % (c["id"], c["status"], str(c["value"])[:150]))
    for w in v.get("warnings", []):
        print("WARN " + w)
    print("CI_VERDICT RESULT: %s failed_checks=%d" % (v["result"], v["failed_checks"]))
    return 0 if v["result"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
