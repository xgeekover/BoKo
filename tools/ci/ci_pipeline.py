#!/usr/bin/env python3
"""BoKo CI 파이프라인 C0~C10 (TEST_PLAN §4.1, ADR-0021 결정 1). 진입점은 tools/ci/run_ci.sh(이 파일을 부른다).

순서: C0 환경 → C0b 가져오기 전 텍스트 검사(FAIL이면 중단) → C1 `.godot/` 삭제 후 --import(실패면 중단) → C2 스크립트 전수 로드
      → C3 계층 검사 → C4 정적 도구·계획 ID 추출·저장소 경로 길이(C4_paths — P7-T2, 경고만) → C5 모듈 CLI → C6 GdUnit4(-c) → C7 풀이 가능성
      → C8 있어야 할 테스트 → C9 판정 → C10 요약.
C0·C0b·C1 실패만 중단, 나머지는 끝까지 돌고 C9에서 한 번에 판정한다. 모든 Godot 호출은 tools/ci/to(외부 시간 제한) 안에서, `< /dev/null`,
격리 HOME(<run_dir>/home — TEST_PLAN DT-5)으로. 산출물 = build/ci/<run_id>/ (새 폴더여야 한다 — V9 ①).
마지막 줄: `CI_VERDICT RESULT: PASS|FAIL failed_checks=<n>`.

옵션: --phase N(기본 0 — "있어야 할 테스트" 요구 집합·도구 도입 Phase 기준) · --run-id ID · --repo DIR ·
      --windowed(창 모드 작업 W1 — C6 뒤 tests/ui를 실제 창 GdUnit4로, XML = <run_dir>/gdunit_wnd/, 판정 = judge_ci.py W1 ·
      R3의 창 모드 ID. W3 성능 스모크는 아직 없다 — P1-E는 W1만, PHASE1_NOTES_E N-E17) ·
      --w2(**선택** — W2 화면 순회·기준 그림, P4-D E-7: C6·W1 뒤 tools/development/ui_w2.sh를 <run_dir>/w2/에, 판정 = judge_ci.py W2 —
      앱이 끝까지 돌고 찍어야 할 그림을 다 찍으면 통과, 그림 차이·기준 없음은 "사람 확인 요청" 경고(실패 아님). 주지 않으면 W2 단계·검사 없음) ·
      --rehearsal(P5-T — G-3 플러그 리허설 단계 PR: C6 뒤 tools/ci/plug_rehearsal.py run이 임시 작업 트리에 예제 sky_garden을 넣고
      import → 모듈 CLI → GdUnit(headless)을 다시 돌려 이 실행의 module_report.json·gdunit XML과 비교, 판정 = judge_ci.py PR1. 게이트 실행용 —
      --phase ≥ 5면 PR1이 필수) ·
      `--phase ≥ 5`면 CU 단계(G-1·G-1′ — tools/ci/check_core_untouched.sh --list tools/ci/check_core_untouched.json, 판정 CU1)를 자동으로 돈다 ·
      자기 검증 전용(selftest_live만 쓴다 — run.json에 기록됨): --skip-import · --c6-timeout S · --no-continue · --preseed-report XML
"""
import datetime
import json
import os
import platform
import random
import shutil
import string
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
# 단계 시간 상한(초 — TEST_PLAN §4.1 "실측 × 5"). P6-M(2026-12-18 — 3표본 headless `--phase 6 --rehearsal`, testcase 1,880: run 20261218T111417Z-faac11c-zwle(P6-I1) ·
# 20261218T180657Z-050105e-x1cj · 20261218T195008Z-ef726d2-4hn4 — PHASE6_NOTES_M 7절. 창 표본은 단계 끝 창 게이트 20261218T230319Z-ce2c44d-8ljd 하나 — Queen D-122):
# P8-T(2026-12-22 — D-163 ② · D-166 결정 4 · D-168 Q-S8-1, TEST_PLAN §4.1 "P8 첫 CI 변경" 표): Phase 7 게이트 run 20261221T122439Z-0918939-hvvs × 5를 넘었거나 여유가 없던 한도를 함께 고침 —
# C6 = 17000(PR 안쪽 `tests`와 같은 값 — 같은 시험을 두 번 돈다. 실측 최대 3,063.9 s(run 20261221T234111Z-554a041-gjc3, 부하 중) × 5 = 15,320 — 그런데 Core 0.3.5(D-170 — P8-G · P8-E · P8-H)가
#   지금 시험을 더하고 있어 16,000이면 곧 다시 끝에 걸린다 → Queen이 17,000으로 정함(실측 3,400 s까지 규칙 안). 이전 15000 = P6-M 2,995.8 s × 5, D-122 · 9900 = P5-M 1,974.7 s × 5 — run_tests.sh 기본값도 17000)
# W1 = 6000(D-163 ② — hvvs 1,164.1 s × 5 = 5,821 → 6,000. 이전 3500 = D-124 · D-126 yarq 684.4 s × 5)
# CU = G-1·G-1′ 목록(git만 — 병합마다 수 초) · PR = G-3 리허설 18100 = 안쪽 한도 합이 실측 × 5(3,046.8 × 5 = 15,234)보다 크다: git worktree 120 + pre_import 60 + import 300 +
# modules 300 + tests(= C6) 17,000 + git status 120 + cleanup 120 = 18,020 → 18,100(이전 16100 = 같은 셈, D-122) · W2 = 1500 그대로(P5-M 160.4 s · P6 창 게이트 200.0 s — 최대 × 5 = 1,000 < 1,500)
# D-182(2026-12-22 — Phase 8 게이트 1회차 20261222T101534Z-b1e893e-zybq, 시험 2,189 실측 × 5가 옛 한도를 넘음): C6 3,888.7 s · PR 안쪽 tests 4,021.2 s × 5 = 20,106 → 21,000 ·
# W1 1,362.0 s × 5 = 6,810 → 7,500 · PR = 안쪽 한도 합 120 × 3 + 60 + 300 + 300 + 21,000 = 22,020 → 22,100(TEST_PLAN §4.1 표). 위 줄들의 값은 그때 값(이력)
TIMEOUTS = {"C0": 30, "C0b": 60, "C1": 300, "C2": 120, "C3": 120, "C4": 120, "C5": 300, "C6": 21000, "C7": 60, "C8": 60, "C9": 60,
            "W1": 7500, "W2": 1500, "CU": 300, "PR": 22100}
GATE_PHASE_G1 = 5   # 이 Phase부터 CU 단계를 언제나 돈다(judge_ci.py DUE_PHASE["CORE_UNTOUCHED"]와 같은 값)
ENGINE_VERSION = "4.7.2.stable.official.ed1daf0bf"
GDUNIT_VERSION = "6.2.3"


def utc_iso(t):
    return datetime.datetime.fromtimestamp(t, datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


class Pipeline:
    def __init__(self, args):
        self.repo = os.path.abspath(args.get("repo") or os.path.join(HERE, "..", ".."))
        self.phase = int(args.get("phase", 0))
        self.opts = args
        commit = self._git(["rev-parse", "--short=7", "HEAD"]) or "nogit"
        rid = args.get("run_id") or "%s-%s-%s" % (datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ"),
                                                  commit, "".join(random.choice(string.ascii_lowercase + string.digits) for _ in range(4)))
        self.run_id = rid
        self.run_dir = os.path.join(self.repo, "build", "ci", rid)
        self.preexisted = os.path.exists(self.run_dir)
        self.stages = []
        self.aborted_after = None
        self.home = os.path.join(self.run_dir, "home")
        self.godot = shutil.which("godot") or "/opt/homebrew/bin/godot"
        self.env = dict(os.environ)

    def _git(self, a):
        try:
            return subprocess.run(["git", "-C", self.repo] + a, capture_output=True, text=True, timeout=30).stdout.strip()
        except (OSError, subprocess.SubprocessError):
            return ""

    def stage(self, sid, name, cmd, timeout, env=None, log_name=None, cwd=None):
        log_rel = "logs/%s.log" % sid if sid.startswith("C4_") else "logs/%s_%s.log" % (sid, log_name or name)
        log_abs = os.path.join(self.run_dir, log_rel)
        start = time.time()
        full = ["/usr/bin/perl", os.path.join(HERE, "to"), str(timeout)] + cmd
        with open(log_abs, "w", encoding="utf-8") as lf:
            try:
                p = subprocess.run(full, stdin=subprocess.DEVNULL, stdout=lf, stderr=subprocess.STDOUT, cwd=cwd or self.repo,
                                   env=env or self.env, timeout=timeout + 30)
                code = p.returncode
            except subprocess.TimeoutExpired:
                code = 124
        end = time.time()
        rec = {"id": sid, "name": name, "cmd": cmd, "exit": code, "start_epoch": start, "end_epoch": end,
               "duration_ms": int((end - start) * 1000), "timeout_s": timeout, "log": log_rel, "skipped": False}
        self.stages.append(rec)
        print("[ci] %-13s exit=%-4s %6d ms  %s" % (sid, code, rec["duration_ms"], log_rel), flush=True)
        return rec

    def skip(self, sid, name, reason):
        rec = {"id": sid, "name": name, "cmd": [], "exit": None, "start_epoch": time.time(), "end_epoch": time.time(),
               "duration_ms": 0, "timeout_s": 0, "log": "", "skipped": True, "skip_reason": reason}
        self.stages.append(rec)
        print("[ci] %-13s skipped (%s)" % (sid, reason), flush=True)

    def godot_cmd(self, *a):
        return [os.path.join(HERE, "g")] + list(a)

    def run(self):
        self.start = time.time()
        if self.preexisted:
            print("[ci] FATAL run dir already exists: " + self.run_dir, flush=True)
        os.makedirs(os.path.join(self.run_dir, "logs"), exist_ok=True)
        os.makedirs(os.path.join(self.run_dir, "gdunit"), exist_ok=True)
        os.makedirs(self.home, exist_ok=True)
        self.env["BOKO_GODOT_HOME"] = self.home
        self.env["BOKO_CI_PHASE"] = str(self.phase)
        self.env["GODOT_BIN"] = self.godot
        self.versions = {}
        # ---------------- C0 환경 확인
        c0 = self.c0_env()
        if c0["exit"] != 0 or self.preexisted:
            self.aborted_after = "C0"
            return self.finish()
        # ---------------- C0b 가져오기 전 텍스트 검사
        c0b = self.stage("C0b", "pre_import", [sys.executable, "-I", os.path.join(HERE, "pre_import_check.py"), "--root", self.repo], TIMEOUTS["C0b"])
        if c0b["exit"] != 0:
            self.aborted_after = "C0b"
            return self.finish()
        # ---------------- C1 깨끗한 import
        if self.opts.get("skip_import"):
            shutil.rmtree(os.path.join(self.repo, ".godot"), ignore_errors=True)
            self.skip("C1", "import", "selftest --skip-import (SELF-05/07)")
        else:
            shutil.rmtree(os.path.join(self.repo, ".godot"), ignore_errors=True)
            c1 = self.stage("C1", "import", self.godot_cmd("--headless", "--path", self.repo, "--import"), TIMEOUTS["C1"])
            if c1["exit"] != 0:
                self.aborted_after = "C1"
                return self.finish()
        # ---------------- C2 스크립트 전수 로드
        self.stage("C2", "check_scripts", self.godot_cmd("--headless", "--path", self.repo, "--script", "res://tools/ci/check_scripts.gd"), TIMEOUTS["C2"])
        # ---------------- C3 계층 검사
        self.stage("C3", "layers", ["/bin/bash", os.path.join(HERE, "check_layers.sh"), "--timeout", str(TIMEOUTS["C3"] - 5)], TIMEOUTS["C3"])
        # ---------------- C4 정적 도구 · 계획 ID
        self.stage("C4_brand", "brand", ["/bin/bash", os.path.join(HERE, "check_brand.sh")], TIMEOUTS["C4"])
        for sid, name, script in [("C4_i18n", "i18n_check", "res://tools/development/i18n_check.gd"),
                                  ("C4_scene_perf", "scene_perf_check", "res://tools/development/scene_perf_check.gd"),
                                  ("C4_asset", "asset_check", "res://tools/development/asset_check.gd")]:
            if os.path.exists(os.path.join(self.repo, script[len("res://"):])):
                self.stage(sid, name, self.godot_cmd("--headless", "--path", self.repo, "--script", script), TIMEOUTS["C4"])
            else:
                self.skip(sid, name, "tool_not_present")
        self.stage("C4_extract", "extract_planned", [sys.executable, "-I", os.path.join(HERE, "extract_planned_tests.py"), "--repo", self.repo,
                                                     "--out", os.path.join(self.run_dir, "planned_tests.json")], TIMEOUTS["C4"])
        # (P7-T2 — D-145 · D-155) 추적 파일 경로 최대 길이 ≤ 230자 — 경고 검사(넘어도 종료 0 · WARN 표식, 판정 PL1 = warn)
        self.stage("C4_paths", "path_length", [sys.executable, "-I", os.path.join(HERE, "check_path_length.py"), "--repo", self.repo], TIMEOUTS["C4"])
        # ---------------- CU G-1·G-1′ 변경 범위(--phase ≥ 5 — 선언된 콘텐츠 병합 목록, MODULE_SYSTEM §10.3)
        if self.phase >= GATE_PHASE_G1:
            self.stage("CU", "core_untouched", ["/bin/bash", os.path.join(HERE, "check_core_untouched.sh"), "--repo", self.repo, "--list",
                                                os.path.join(HERE, "check_core_untouched.json")], TIMEOUTS["CU"])
        # ---------------- C5 모듈 검증 CLI
        self.stage("C5", "modules", ["/bin/bash", os.path.join(HERE, "check_modules.sh"), "--all", "--profile", "full",
                                     "--out", os.path.join(self.run_dir, "module_report.json")], TIMEOUTS["C5"])
        # ---------------- C6 GdUnit4 (headless, 언제나 -c)
        c6_timeout = int(self.opts.get("c6_timeout") or TIMEOUTS["C6"])
        report_dir = "res://build/ci/%s/gdunit" % self.run_id
        pre = self.opts.get("preseed_report")
        if pre:
            os.makedirs(os.path.join(self.run_dir, "gdunit", "report_1"), exist_ok=True)
            shutil.copy2(pre, os.path.join(self.run_dir, "gdunit", "report_1", "results.xml"))
        if self.opts.get("no_continue"):
            cmd = self.godot_cmd("--headless", "--path", self.repo, "-s", "res://addons/gdUnit4/bin/GdUnitCmdTool.gd", "--ignoreHeadlessMode",
                                 "-a", "res://tests/unit", "-a", "res://tests/integration", "-a", "res://tests/module", "-a", "res://tests/scenario", "-a", "res://tests/performance",
                                 "-rd", report_dir)
        else:
            cmd = ["/bin/bash", os.path.join(HERE, "run_tests.sh"), "--report-dir", report_dir, "--timeout", str(c6_timeout - 5)]
        self.stage("C6", "gdunit", cmd, c6_timeout)
        # ---------------- PR G-3 플러그 리허설(--rehearsal — 이 실행의 C5 보고서·C6 XML이 "전", MODULE_SYSTEM §10.3)
        if self.opts.get("rehearsal"):
            self.stage("PR", "plug_rehearsal", [sys.executable, "-I", os.path.join(HERE, "plug_rehearsal.py"), "run", "--before", self.run_dir,
                                                "--repo", self.repo, "--phase", str(self.phase)], TIMEOUTS["PR"])
        # ---------------- W1 창 모드 GdUnit4(--windowed — TEST_PLAN §4.1 W1 행: tests/ui, 실제 창 1920×1080, 별도 gdunit_wnd/)
        if self.opts.get("windowed"):
            os.makedirs(os.path.join(self.run_dir, "gdunit_wnd"), exist_ok=True)
            self.stage("W1", "gdunit_wnd", ["/bin/bash", os.path.join(HERE, "run_tests.sh"), "--windowed", "--report-dir",
                                            "res://build/ci/%s/gdunit_wnd" % self.run_id, "--timeout", str(TIMEOUTS["W1"] - 5)], TIMEOUTS["W1"])
        # ---------------- W2 화면 순회·기준 그림(--w2 선택 — P4-D E-7. 해상도 4 × 실제 앱 창 실행 → <run_dir>/w2/, 판정 W2)
        if self.opts.get("w2"):
            os.makedirs(os.path.join(self.run_dir, "w2"), exist_ok=True)
            self.stage("W2", "ui_w2", ["/bin/bash", os.path.join(self.repo, "tools", "development", "ui_w2.sh"), "--out",
                                       os.path.join(self.run_dir, "w2"), "--timeout", "300"], TIMEOUTS["W2"])
        # ---------------- C7 · C8
        self.stage("C7", "solvability", [sys.executable, "-I", os.path.join(HERE, "check_solvability.py"), self.run_dir, "--repo", self.repo], TIMEOUTS["C7"])
        self.stage("C8", "required_tests", [sys.executable, "-I", os.path.join(HERE, "check_required_tests.py"), self.run_dir,
                                            "--phase", str(self.phase), "--repo", self.repo], TIMEOUTS["C8"])
        return self.finish()

    def c0_env(self):
        log_rel = "logs/C0_env.log"
        start = time.time()
        problems = []
        out = []
        try:
            v = subprocess.run(["/usr/bin/perl", os.path.join(HERE, "to"), "30", self.godot, "--version"], capture_output=True, text=True,
                               stdin=subprocess.DEVNULL, timeout=60, env=dict(self.env, HOME=self.home)).stdout.strip().split("\n")[-1].strip()
        except (OSError, subprocess.SubprocessError):
            v = ""
        self.versions["godot"] = v
        out.append("godot --version = " + v)
        if v != ENGINE_VERSION:
            problems.append("engine version %r != %s" % (v, ENGINE_VERSION))
        cfg = ""
        try:
            with open(os.path.join(self.repo, "addons", "gdUnit4", "plugin.cfg"), encoding="utf-8") as f:
                cfg = f.read()
        except OSError:
            pass
        gv = "6.2.3" if 'version="%s"' % GDUNIT_VERSION in cfg else "?"
        self.versions["gdunit4"] = gv
        out.append("gdunit4 plugin.cfg version = " + gv)
        if gv != GDUNIT_VERSION:
            problems.append("gdunit4 version != " + GDUNIT_VERSION)
        self.versions["python"] = platform.python_version()
        out.append("python = " + self.versions["python"])
        if sys.version_info < (3, 10):
            problems.append("python < 3.10")
        self.commit = self._git(["rev-parse", "HEAD"]) or "nogit"
        self.dirty = bool(self._git(["status", "--porcelain"]))
        out.append("commit = %s dirty=%s" % (self.commit, self.dirty))
        if self.phase >= 1 and (self.dirty or self.commit == "nogit"):
            # C-5(Queen D-048): 게이트 실행은 커밋된 깨끗한 트리에서만 PASS — 판정 G1(judge_ci.py)이 fail로 한다. 일반 실행(--phase 0)은 경고만.
            out.append("WARNING gate run (--phase %d) on an uncommitted/dirty tree — G1 will fail (commit first)" % self.phase)
            print("[ci] WARNING --phase %d on an uncommitted/dirty tree: verdict G1 will FAIL (C-5 — commit first)" % self.phase, flush=True)
        out.append("run_dir new = %s" % (not self.preexisted))
        if self.preexisted:
            problems.append("run dir already existed")
        out.append("phase = %d" % self.phase)
        for p in problems:
            out.append("PROBLEM " + p)
        with open(os.path.join(self.run_dir, log_rel), "w", encoding="utf-8") as f:
            f.write("\n".join(out) + "\n")
        end = time.time()
        rec = {"id": "C0", "name": "env", "cmd": ["(internal)"], "exit": 1 if problems else 0, "start_epoch": start, "end_epoch": end,
               "duration_ms": int((end - start) * 1000), "timeout_s": TIMEOUTS["C0"], "log": log_rel, "skipped": False}
        self.stages.append(rec)
        print("[ci] %-13s exit=%-4s %6d ms  %s" % ("C0", rec["exit"], rec["duration_ms"], log_rel), flush=True)
        return rec

    def finish(self):
        self.end = time.time()
        run = {"format": "boko.ci_run", "run_id": self.run_id, "repo": self.repo, "phase": self.phase,
               "start_utc": utc_iso(self.start), "end_utc": utc_iso(self.end), "start_epoch": self.start, "end_epoch": self.end,
               "run_dir_preexisted": self.preexisted, "host": {"system": platform.system(), "release": platform.release(),
                                                                "machine": platform.machine()},
               "commit": getattr(self, "commit", "nogit"), "dirty": getattr(self, "dirty", None), "versions": self.versions,
               "aborted_after": self.aborted_after, "windowed": bool(self.opts.get("windowed")), "w2": bool(self.opts.get("w2")),
               "rehearsal": bool(self.opts.get("rehearsal")), "selftest_options": {k: v for k, v in self.opts.items() if k in
                                                                        ("skip_import", "c6_timeout", "no_continue", "preseed_report") and v},
               "stages": self.stages}
        with open(os.path.join(self.run_dir, "run.json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump(run, f, ensure_ascii=False, indent=1)
            f.write("\n")
        if self.aborted_after:
            print("[ci] aborted after %s — later stages not run (TEST_PLAN §4.1)" % self.aborted_after, flush=True)
        # C9 · C10
        p = subprocess.run(["/usr/bin/perl", os.path.join(HERE, "to"), str(TIMEOUTS["C9"]), sys.executable, "-I",
                            os.path.join(HERE, "judge_ci.py"), self.run_dir], stdin=subprocess.DEVNULL, capture_output=True, text=True)
        text = p.stdout
        with open(os.path.join(self.run_dir, "logs", "C9_judge.log"), "w", encoding="utf-8") as f:
            f.write(text + p.stderr)
        lines = [l for l in text.split("\n") if l.strip()]
        for l in lines[:-1]:
            print("[judge] " + l)
        print("[ci] run_dir = build/ci/%s  (verdict.json · summary.md)" % self.run_id)
        if lines and lines[-1].startswith("CI_VERDICT RESULT:"):
            print(lines[-1], flush=True)
            return 0 if lines[-1].startswith("CI_VERDICT RESULT: PASS") else 1
        print("CI_VERDICT RESULT: FAIL failed_checks=1", flush=True)
        return 1


def parse_args(argv):
    a = {}
    i = 1
    while i < len(argv):
        k = argv[i]
        if k == "--phase":
            a["phase"] = int(argv[i + 1]); i += 2
        elif k == "--run-id":
            a["run_id"] = argv[i + 1]; i += 2
        elif k == "--repo":
            a["repo"] = argv[i + 1]; i += 2
        elif k == "--skip-import":
            a["skip_import"] = True; i += 1
        elif k == "--no-continue":
            a["no_continue"] = True; i += 1
        elif k == "--c6-timeout":
            a["c6_timeout"] = int(argv[i + 1]); i += 2
        elif k == "--preseed-report":
            a["preseed_report"] = os.path.abspath(argv[i + 1]); i += 2
        elif k == "--windowed":
            a["windowed"] = True; i += 1
        elif k == "--w2":
            a["w2"] = True; i += 1
        elif k == "--rehearsal":
            a["rehearsal"] = True; i += 1
        else:
            print("usage: run_ci.sh [--phase N] [--windowed] [--w2] [--rehearsal] [--run-id ID]", file=sys.stderr)
            sys.exit(2)
    return a


if __name__ == "__main__":
    sys.exit(Pipeline(parse_args(sys.argv)).run())
