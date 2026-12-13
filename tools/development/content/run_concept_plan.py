#!/usr/bin/env python3
"""개념 필수성 확인 목록 실행(P5-C5). concept_plan.json의 줄마다 concept_search.py를 돌리고 요약 표를 쓴다.

쓰임: python3 -I tools/development/content/run_concept_plan.py [--plan tools/development/content/concept_plan.json]
        [--only <id 앞부분,…>] [--jobs 2] [--out build/scratch/concept] [--root modules] [--scale 1.0]
  --scale = 시간 상한 배수(빠른 확인 0.1 등). 줄은 priority(1 먼저) 차례로 돈다. 결과: <out>/<id>.json · <id>.log · summary.md · summary.json
  줄마다 `CONCEPT_PLAN <id> <RESULT> …`, 끝 줄 `CONCEPT_PLAN_SUMMARY checks=<n> found=<f> none=<k> incomplete=<i> errors=<e>`.
  찾음(FOUND)이 하나라도 있으면 종료 1, 아니면 0(INCOMPLETE는 실패가 아니다 — 범위를 그대로 적는다).
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))


def run_one(c, d, a):
    out_json = os.path.join(a.out, c["id"] + ".json")
    log = os.path.join(a.out, c["id"] + ".log")
    mod, sid = c["stage"].split("/")
    stage = os.path.join(a.root, mod, "stages", sid + ".json")
    cmd = [sys.executable, "-I", os.path.join(HERE, "concept_search.py"), "--stage", stage, "--mode", c.get("mode", "full"),
           "--json", out_json, "--time-s", str(c.get("time_s", d["time_s"]) * a.scale),
           "--top-time-s", str(c.get("top_time_s", d["top_time_s"]) * a.scale),
           "--func-time-s", str(c.get("func_time_s", d["func_time_s"]) * a.scale),
           "--max-mb", str(c.get("max_mb", d["max_mb"]))]
    if c.get("without"):
        cmd += ["--without", ",".join(c["without"])]
    if c.get("no_nest"):
        cmd.append("--no-nest")
    if c.get("max_states"):
        cmd += ["--max-states", str(c["max_states"])]       # (P6-C) 상태 공간이 기본 상한 60,000보다 큰 스테이지(W4 s12 = 74,112)
    if c.get("functions", d["functions"]):
        cmd += ["--functions", str(c.get("functions", d["functions"]))]
    if c.get("limit"):
        cmd += ["--limit", str(c["limit"])]
    budget = (c.get("time_s", d["time_s"]) + c.get("top_time_s", d["top_time_s"]) + c.get("func_time_s", d["func_time_s"])) * a.scale
    t0 = time.time()
    try:
        with open(log, "w", encoding="utf-8") as f:
            rc = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, timeout=budget * 1.5 + 600, cwd=ROOT).returncode
    except subprocess.TimeoutExpired:
        rc = -9
    res = {"id": c["id"], "stage": c["stage"], "claim": c["claim"], "mode": c.get("mode", "full"), "rc": rc,
           "wall_s": round(time.time() - t0, 1), "budget_s": round(budget, 1)}
    try:
        res.update(json.load(open(out_json, encoding="utf-8")))
    except (OSError, ValueError):
        res["result"] = "ERROR"
    line = "CONCEPT_PLAN %s %s stage=%s claim=%s mode=%s size_done=%s top=%s/%s found_blocks=%s unsearched=%s functions=%s time_s=%s" % (
        c["id"], res.get("result"), c["stage"], c["claim"], res["mode"], res.get("size_done", "-"), res.get("top_stmt_max", "-"),
        res.get("top_done", "-"), res.get("found_blocks", "-"), ",".join(res.get("unsearched", []) or []) or "-",
        res.get("functions", "-"), res.get("time_s", res["wall_s"]))
    print(line, flush=True)
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--plan", default=os.path.join(HERE, "concept_plan.json"))
    ap.add_argument("--only", default="")
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--out", default=os.path.join(ROOT, "build", "scratch", "concept"))
    ap.add_argument("--root", default=os.path.join(ROOT, "modules"))
    ap.add_argument("--scale", type=float, default=1.0)
    a = ap.parse_args()
    plan = json.load(open(a.plan, encoding="utf-8"))
    d = plan["defaults"]
    checks = plan["checks"]
    if a.only:
        pre = [x for x in a.only.split(",") if x]
        checks = [c for c in checks if any(c["id"].startswith(p) for p in pre)]
    checks = sorted(checks, key=lambda c: c.get("priority", d.get("priority", 3)))   # 우선순위 차례(같으면 목록 차례)
    os.makedirs(a.out, exist_ok=True)
    with ThreadPoolExecutor(max_workers=max(1, a.jobs)) as ex:
        results = list(ex.map(lambda c: run_one(c, d, a), checks))
    cnt = {"FOUND": 0, "NONE": 0, "INCOMPLETE": 0}
    errors = 0
    rows = ["| id | 스테이지 | 개념 | 문법 | 결과 | 전수 끝난 크기 | 맨 위 문장 ≤ / 끝남 | 찾은 블록 | 탐색 밖 블록 | 함수 가족 | 시간(s) |",
            "|---|---|---|---|---|---|---|---|---|---|---|"]
    for r in results:
        k = r.get("result", "ERROR")
        if k in cnt:
            cnt[k] += 1
        else:
            errors += 1
        rows.append("| %s | %s | %s | %s%s | %s | %s | %s / %s | %s | %s | %s | %s |" % (
            r["id"], r["stage"], r["claim"], r["mode"], " no-nest" if r.get("no_nest") else "", k, r.get("size_done", "-"),
            r.get("top_stmt_max", "-"), r.get("top_done", "-"), r.get("found_blocks") or "-",
            ",".join(r.get("unsearched", []) or []) or "-", r.get("functions", "-"), r.get("time_s", r.get("wall_s"))))
    with open(os.path.join(a.out, "summary.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(rows) + "\n")
    with open(os.path.join(a.out, "summary.json"), "w", encoding="utf-8") as f:
        json.dump(results, f, ensure_ascii=False, indent=1)
    print("CONCEPT_PLAN_SUMMARY checks=%d found=%d none=%d incomplete=%d errors=%d" % (
        len(results), cnt["FOUND"], cnt["NONE"], cnt["INCOMPLETE"], errors))
    return 1 if cnt["FOUND"] else 0


if __name__ == "__main__":
    sys.exit(main())
