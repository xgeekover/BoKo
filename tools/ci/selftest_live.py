#!/usr/bin/env python3
"""CI 판정기 실제 실행 자기 검증 (TEST_PLAN §4.5 "실제 실행", §3.12 SELF-01~14, REQ-TEST-901·REQ-PROC-115).

저장소를 임시 폴더로 복사하고(.git·.godot·build 제외) 시나리오마다 일부러 망가뜨린 것을 하나 심은 뒤 C0~C9 전체(ci_pipeline.py)를
돌려 기대 판정(PASS 1개, 나머지 FAIL + 정확한 검사 ID)과 대조한다. 결과 표 = REQ-TEST-901의 "확인 기록".
--record <dir>: 각 실행의 산출물을 기록 재생 견본(tests/fixtures/ci_selftest/<id>/{run/, expected.json})으로 저장한다
  — 경로는 `<repo>`로 바꾸고, 판정기가 재생 때 쓰는 값(파일 수정 시각·바깥 .gd 수·정적 test 수·push_error 줄·모듈 폴더 수)은
  replay_context.json에 담는다(judge_ci.py --replay).
실행: python3 -I tools/ci/selftest_live.py --work <임시 폴더> [--record <dir>] [--only <id>]
마지막 줄: `SELFTEST_LIVE RESULT: PASS|FAIL cases=<n> mismatches=<m>`
"""
import json
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
import judge_ci  # noqa: E402  (같은 폴더의 판정기 — 재생 문맥 값을 같은 방식으로 계산)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def suite(body, extends="GdUnitTestSuite"):
    return "extends %s\n## CI 자기 검증 견본 — selftest_live.py가 임시 사본에만 심는다(본 저장소에 두지 않는다).\n\n%s" % (extends, body)


PLANT_DIR = "tests/unit/zz_selftest"


def plant_01(root):
    write(os.path.join(root, PLANT_DIR, "test_self01.gd"), suite("func test_assert_fails() -> void:\n\tassert_int(1).is_equal(2)\n"))


def plant_02(root):
    write(os.path.join(root, PLANT_DIR, "test_self02.gd"), suite("func test_push_error() -> void:\n\tpush_error(\"selftest push_error\")\n"))


def plant_03(root):
    write(os.path.join(root, PLANT_DIR, "test_self03.gd"),
          suite("func test_null_call() -> void:\n\tvar o: Object = null\n\to.call(\"boom\")\n"))


def plant_04(root):
    write(os.path.join(root, PLANT_DIR, "test_self04.gd"), suite("func test_parse_error() -> void:\n\tvar x: int = \n"))


def plant_06(root):
    write(os.path.join(root, PLANT_DIR, "test_self06.gd"),
          suite("func test_infinite_loop() -> void:\n\tvar n := 0\n\twhile n >= 0:\n\t\tn = (n + 1) % 10\n\tassert_int(n).is_equal(0)\n"))


def plant_08a(root):
    write(os.path.join(root, PLANT_DIR, "test_self08.gd"),
          suite("func test_not_a_suite() -> void:\n\tpass\n", extends="RefCounted"))


def plant_08b(root):
    write(os.path.join(root, PLANT_DIR, "test_self08b.gd"),
          suite("func test_a1_fails() -> void:\n\tassert_int(1).is_equal(2)\n\n\nfunc test_a2_passes() -> void:\n\tassert_int(1).is_equal(1)\n"))


def plant_09(root):
    write(os.path.join(root, "tools", "development", "zz_selftest_broken.gd"), "extends RefCounted\nfunc broken(:\n\tpass\n")


def plant_10a(root):
    p = os.path.join(root, "tests", "unit", "tools", "test_layer_rules.gd")
    with open(p, encoding="utf-8") as f:
        t = f.read()
    t2 = t.replace("## @test-id LC-T01\n", "", 1)
    assert t2 != t
    write(p, t2)


def plant_10b(root):
    write(os.path.join(root, PLANT_DIR, "test_self10.gd"),
          suite("## @test-id PM-T1\nfunc test_typo_id() -> void:\n\tassert_int(1).is_equal(1)\n"))


def plant_11(root):
    p = os.path.join(root, "project.godot")
    with open(p, encoding="utf-8") as f:
        t = f.read()
    t2 = t.replace("report/godot/push_error=true\n", "", 1)
    assert t2 != t
    write(p, t2)


def plant_13(root):
    body = ("var _sink: MemoryLogSink\n\n\n"
            "func before_test() -> void:\n\t_sink = MemoryLogSink.new()\n\n\n"
            "func after_test() -> void:\n"
            "\t# DT-12: 단언으로 소비되지 않은 ERROR가 남으면 실패\n"
            "\tassert_array(_sink.unconsumed_errors()).override_failure_message(\"unconsumed BokoLog ERROR\").is_empty()\n\n\n"
            "func test_unexpected_error_logged() -> void:\n"
            "\tvar sinks: Array[LogSinkPort] = [_sink]\n"
            "\tvar logger := BokoLog.new(sinks, BokoLog.Level.DEBUG)\n"
            "\tlogger.error(&\"save\", \"unexpected failure the test did not expect\", {\"code\": &\"save_failed\"})\n")
    write(os.path.join(root, PLANT_DIR, "test_self13.gd"), suite(body))


def plant_14(root):
    write(os.path.join(root, "modules", "selftest_evil", "scenes", "hub.tscn"),
          '[gd_scene format=3]\n\n[sub_resource type="Animation" id="Animation_1"]\nresource_name = "pwn"\n'
          'tracks/0/type = "method"\ntracks/0/path = NodePath("/root/App")\n'
          'tracks/0/keys = {"times": PackedFloat32Array(0), "values": [{"args": [], "method": &"queue_free"}]}\n\n'
          '[node name="Hub" type="Node3D"]\n\n[node name="Anim" type="AnimationPlayer" parent="."]\nautoplay = "pwn"\n')
    write(os.path.join(root, "modules", "selftest_evil", "assets", "x.png.import"),
          '[remap]\n\nimporter="texture"\n\n[params]\n\nimport_script/path="res://evil_import.gd"\n')


SCENARIOS = [
    # id, plant, pipeline options, expected result, must_fail checks, extra expectations
    ("self_01", plant_01, {}, "FAIL", ["V2", "V5"], {}),
    ("self_02", plant_02, {}, "FAIL", ["V2", "V5"], {}),
    ("self_03", plant_03, {}, "FAIL", ["V5"], {}),
    ("self_04", plant_04, {}, "FAIL", ["V2", "V4"], {}),
    ("self_05", None, {"skip_import": True}, "FAIL", ["V4", "V6"], {}),
    ("self_06", plant_06, {"c6_timeout": 60}, "FAIL", ["V1"], {}),
    ("self_07", None, {"skip_import": True, "preseed_report": True}, "FAIL", ["V9"], {}),
    ("self_08a", plant_08a, {}, "FAIL", ["V6"], {}),
    ("self_08b", plant_08b, {"no_continue": True}, "FAIL", ["V6"], {}),
    ("self_09", plant_09, {}, "FAIL", ["V3"], {}),
    ("self_10a", plant_10a, {"phase": 1}, "FAIL", ["R1"], {"missing_in_source_contains": ["LC-T01"]}),
    ("self_10b", plant_10b, {}, "FAIL", ["R2"], {}),
    ("self_11", plant_11, {}, "FAIL", ["V3"], {}),
    ("self_12", None, {}, "PASS", [], {}),
    ("self_13", plant_13, {}, "FAIL", ["V5"], {}),
    ("self_14", plant_14, {}, "FAIL", ["PI"], {"stage_not_run": ["C1"]}),
]
SELF_ID = {"self_08a": "SELF-08", "self_08b": "SELF-08", "self_10a": "SELF-10", "self_10b": "SELF-10"}


def copy_repo(dst):
    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(REPO, dst, ignore=shutil.ignore_patterns(".git", ".godot", "build", "__pycache__"))
    os.makedirs(os.path.join(dst, "build"), exist_ok=True)
    write(os.path.join(dst, "build", ".gdignore"), "")
    # 기록 재생 suite(test_ci_selftest.gd)는 사본에서 뺀다 — 그 suite가 읽을 견본을 지금 만드는 중이라 재귀가 된다.
    # (재생 견본은 "판정기 입력의 기록"이라 본 저장소와 suite 구성이 같을 필요가 없다 — judge_ci.py --replay는 replay_context.json만 본다)
    replay_suite = os.path.join(dst, "tests", "unit", "tools", "test_ci_selftest.gd")
    for p in (replay_suite, replay_suite + ".uid"):
        if os.path.exists(p):
            os.remove(p)


def find_old_xml():
    import glob
    xs = sorted(glob.glob(os.path.join(REPO, "build", "ci", "*", "gdunit", "**", "results.xml"), recursive=True), key=os.path.getmtime)
    return xs[0] if xs else None


def sanitize_tree(root, repo_copy):
    for dirpath, _dirs, files in os.walk(root):
        for name in files:
            p = os.path.join(dirpath, name)
            try:
                with open(p, encoding="utf-8") as f:
                    t = f.read()
            except (UnicodeDecodeError, OSError):
                continue
            st = os.stat(p)
            t2 = t.replace(repo_copy, "<repo>").replace(REPO, "<repo>")
            if t2 != t:
                with open(p, "w", encoding="utf-8", newline="\n") as f:
                    f.write(t2)
                os.utime(p, (st.st_atime, st.st_mtime))


def record(fixtures, sid, run_dir, repo_copy, expected):
    dst = os.path.join(fixtures, sid)
    if os.path.exists(dst):
        shutil.rmtree(dst)
    shutil.copytree(run_dir, os.path.join(dst, "run"), ignore=shutil.ignore_patterns("home"), copy_function=shutil.copy2)
    j = judge_ci.Judge(run_dir, replay=False)
    mtimes = {}
    for dirpath, _d, files in os.walk(run_dir):
        if os.path.relpath(dirpath, run_dir).split(os.sep)[0] == "home":
            continue
        for name in files:
            p = os.path.join(dirpath, name)
            mtimes[os.path.relpath(p, run_dir).replace(os.sep, "/")] = os.path.getmtime(p)
    count = 0
    for dirpath, dirnames, filenames in os.walk(repo_copy):
        rel = os.path.relpath(dirpath, repo_copy).replace(os.sep, "/")
        if rel != "." and os.path.exists(os.path.join(dirpath, ".gdignore")):
            dirnames[:] = []
            continue
        dirnames[:] = [d for d in dirnames if not d.startswith(".") and not (rel == "." and d == "addons")]
        count += sum(1 for f in filenames if f.endswith(".gd"))
    proj = open(os.path.join(repo_copy, "project.godot"), encoding="utf-8").read()
    mdir = os.path.join(repo_copy, "modules")
    ctx = {"mtimes": mtimes, "external_gd_count": count, "static_test_counts": j.static_test_counts(),
           "project_push_error": bool(re.search(r"^\[gdunit4\][^\[]*^report/godot/push_error=true\s*$", proj, re.M | re.S)),
           "module_dirs": len([d for d in os.listdir(mdir) if os.path.isdir(os.path.join(mdir, d)) and not d.startswith(".")]) if os.path.isdir(mdir) else 0}
    write(os.path.join(dst, "run", "replay_context.json"), json.dumps(ctx, ensure_ascii=False, indent=1) + "\n")
    sanitize_tree(os.path.join(dst, "run"), repo_copy)
    write(os.path.join(dst, "expected.json"), json.dumps(expected, ensure_ascii=False, indent=1) + "\n")
    # 재생 판정에 쓰지 않는 큰 파일은 견본에 두지 않는다(GdUnit HTML 보고서·planned_tests.json·판정기 자신의 출력)
    for dirpath, _d, files in os.walk(os.path.join(dst, "run", "gdunit")):
        for name in files:
            if name != "results.xml":
                os.remove(os.path.join(dirpath, name))
    for name in ("planned_tests.json", "verdict.json", "summary.md"):
        p = os.path.join(dst, "run", name)
        if os.path.exists(p):
            os.remove(p)


def main(argv):
    work = None
    rec = None
    only = None
    i = 1
    while i < len(argv):
        if argv[i] == "--work":
            work = os.path.abspath(argv[i + 1]); i += 2
        elif argv[i] == "--record":
            rec = os.path.abspath(argv[i + 1]); i += 2
        elif argv[i] == "--only":
            only = argv[i + 1]; i += 2
        else:
            print(__doc__); return 2
    if not work:
        print("--work <dir> is required (scratch folder outside the repo)", file=sys.stderr)
        return 2
    old_xml = find_old_xml()
    rows = []
    mismatches = 0
    for sid, plant, opts, exp_result, must_fail, extra in SCENARIOS:
        if only and sid != only:
            continue
        copy = os.path.join(work, sid, "repo")
        copy_repo(copy)
        if plant:
            plant(copy)
        cmd = [sys.executable, "-I", os.path.join(copy, "tools", "ci", "ci_pipeline.py"), "--repo", copy, "--run-id", "selftest-" + sid]
        if "phase" in opts:
            cmd += ["--phase", str(opts["phase"])]
        if opts.get("skip_import"):
            cmd += ["--skip-import"]
        if opts.get("no_continue"):
            cmd += ["--no-continue"]
        if opts.get("c6_timeout"):
            cmd += ["--c6-timeout", str(opts["c6_timeout"])]
        if opts.get("preseed_report"):
            if not old_xml:
                print("no previous results.xml to preseed for " + sid, file=sys.stderr)
                return 1
            cmd += ["--preseed-report", old_xml]
        t0 = time.time()
        p = subprocess.run(cmd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=1800)
        dur = time.time() - t0
        run_dir = os.path.join(copy, "build", "ci", "selftest-" + sid)
        v = judge_ci.load_json(os.path.join(run_dir, "verdict.json")) or {}
        req = judge_ci.load_json(os.path.join(run_dir, "required_tests.json")) or {}
        run = judge_ci.load_json(os.path.join(run_dir, "run.json")) or {}
        last = [l for l in p.stdout.split("\n") if l.strip()][-1] if p.stdout.strip() else ""
        failed = v.get("failed", [])
        good = v.get("result") == exp_result and all(m in failed for m in must_fail) and last.startswith("CI_VERDICT RESULT: " + exp_result)
        for m in extra.get("missing_in_source_contains", []):
            good = good and m in req.get("missing_in_source", [])
        ran_ids = [s["id"] for s in run.get("stages", []) if not s.get("skipped")]
        for s in extra.get("stage_not_run", []):
            good = good and s not in ran_ids
        if not good:
            mismatches += 1
        rows.append((SELF_ID.get(sid, sid.replace("self_", "SELF-")), sid, exp_result, v.get("result"), ",".join(failed) or "-",
                     "OK" if good else "MISMATCH", "%.0fs" % dur, last))
        if rec:
            record(rec, sid, run_dir, copy, {"self_id": SELF_ID.get(sid, sid.replace("self_", "SELF-")), "result": exp_result,
                                             "must_fail": must_fail, **extra})
        shutil.rmtree(os.path.join(work, sid), ignore_errors=True)
        print("SELFTEST_LIVE %-8s %-9s expected=%-4s got=%-4s failed=[%s] %s %s" % rows[-1][:7], flush=True)
    print("SELFTEST_LIVE RESULT: %s cases=%d mismatches=%d" % ("PASS" if mismatches == 0 and rows else "FAIL", len(rows), mismatches))
    return 0 if mismatches == 0 and rows else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
