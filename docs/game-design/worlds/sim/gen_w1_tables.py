import json
from w1_stages import STAGES
from gen_w1 import N
V=json.load(open("out/verify.json"))
out=[]
# 4.0 summary
out.append("| # | stage_id | 제목 (ko / en) | 종류 | 미션 | 개념 · 새 블록 | 보드 | 목표 | par 블록/명령 | 도전 |")
out.append("|---|---|---|---|---|---|---|---|---|---|")
def g(goal):
    t=goal["type"]
    return {"reach":"도착","collect_all":"보석 모두","deliver":"전달"}[t]
for i,st in enumerate(STAGES,1):
    loc=st["stage_id"].split(".")[1]; n=N[loc]
    out.append("| %d | `%s` | %s / %s | %s | `%s` | %s · %s | %d×%d | %s | %d / %d | %s |"%(
        i, loc, n["ko"], n["en"], st["kind"], st["mission_id"].split(".")[1], n["concept"], n["new"],
        st["board"]["size"][0], st["board"]["size"][1], " + ".join(g(x) for x in st["goals"]["list"]),
        st["par"]["blocks"], st["par"]["commands"], "★ 도전" if st["kind"]=="challenge" else ""))
open("out/w1_summary.md","w").write("\n".join(out))
# 5.2 results
rows=V["rows"]
res=["| stage | solution_id | 기대 | 결과 | 블록 | 명령 | 별 | 경고 | 일치 |","|---|---|---|---|---|---|---|---|---|"]
for r in rows:
    e=r["expect"]
    exp=("성공 ★%d"%e["stars"]) if e["success"] else ("실패 `%s`"%e["failure_code"])
    got=("성공" if r["success"] else "실패 `%s`"%r["failure"])
    res.append("| %s | `%s` | %s | %s | %d | %d | %s | %d | %s |"%(r["stage"],r["solution"],exp,got,r["blocks"],r["commands"],("★%d"%r["stars"]) if r["success"] else "—",r["warnings"],"✅" if r["match"] else "❌"))
open("out/w1_results.md","w").write("\n".join(res))
# par table
pt=["| stage | par (블록, 명령) | 탐색 최적 | `steps` 범위 | 일치 |","|---|---|---|---|---|"]
for st in STAGES:
    loc=st["stage_id"].split(".")[1]
    r=[x for x in rows if x["stage"]==loc and x["solution"]=="par"][0]
    pt.append("| %s | (%d, %d) | (%d, %d) | %s | %s |"%(loc,st["par"]["blocks"],st["par"]["commands"],r["opt"][0],r["opt"][1],r["steps_cap"],"✅" if tuple(r["opt"])==(st["par"]["blocks"],st["par"]["commands"]) else "❌"))
open("out/w1_par.md","w").write("\n".join(pt))
succ=sum(1 for r in rows if r["expect"]["success"]); fail=len(rows)-succ
ok=sum(1 for r in rows if r["match"])
print("rows",len(rows),"succ",succ,"fail",fail,"match",ok,"checks",len(V["checks"]),"failed",sum(1 for c in V["checks"] if not c[2]))
gems=sum(1 for st in STAGES for e in st["entities"] if e["type"]=="gem")
coins=sum(1 for st in STAGES for e in st["entities"] if e["type"]=="coin")
print("gems",gems,"coins",coins)
