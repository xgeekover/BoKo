"""W1 문서 조립: w1_head.md + 요약표(out/w1_summary.md) + w1_summary_notes.md + 스테이지 상세(out/w1_stages.md)
+ w1_tail.md(@@RESULTS@@ / @@PAR@@ / @@COUNTS@@ 를 out/ 표로 치환) -> ../adventure_island.md

순서: python3 verify.py && python3 gen_w1.py && python3 gen_w1_tables.py && python3 build_w1_doc.py
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def rd(name):
    return open(os.path.join(HERE, name), encoding="utf-8").read()


V = json.load(open(os.path.join(HERE, "out/verify.json")))
rows = V["rows"]
succ = sum(1 for r in rows if r["expect"]["success"])
counts = dict(solutions=len(rows), success=succ, failure=len(rows) - succ,
              match=sum(1 for r in rows if r["match"]), checks=len(V["checks"]),
              failed=sum(1 for c in V["checks"] if not c[2]))
head = rd("w1_head.md").rstrip("\n") + "\n\n"
summary = rd("out/w1_summary.md").rstrip("\n") + "\n\n" + rd("w1_summary_notes.md").rstrip("\n") + "\n\n"
stages = rd("out/w1_stages.md").rstrip("\n") + "\n"
tail = rd("w1_tail.md")
tail = tail.replace("@@RESULTS@@", rd("out/w1_results.md").rstrip("\n"))
tail = tail.replace("@@PAR@@", rd("out/w1_par.md").rstrip("\n"))
for k, v in counts.items():
    tail = tail.replace("@@%s@@" % k.upper(), str(v))
doc = head + summary + stages + "\n" + tail
open(os.path.join(HERE, "..", "adventure_island.md"), "w", encoding="utf-8").write(doc)
print("adventure_island.md", len(doc.splitlines()), "lines", counts)
