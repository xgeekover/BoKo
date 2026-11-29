import sys, time
from w1_stages import STAGES
from search import optimal
from boko_sim import Runner, stars
only = sys.argv[1:] 
for st in STAGES:
    loc = st["stage_id"].split(".")[1]
    if only and loc not in only: continue
    ms = 9  # steps 범위는 search.py가 palette.input_limits로 좁힌다
    t=time.time()
    cost, prog = optimal(st, max_steps=ms, max_blocks=16)
    print(loc, "optimal(steps<=%d)"%ms, cost, prog, "%.1fs"%(time.time()-t))
    if ms == 1:
        cost9, prog9 = optimal(st, max_steps=9, max_blocks=16)
        print("   unconstrained:", cost9, prog9)
    for s in st["reference_solutions"]:
        r = Runner(st, s["program"]).run()
        print("   ", s["solution_id"], r["success"], r["failure_code"], "blocks",r["blocks_used"],"cmds",r["commands_executed"],"stars",stars(st,r), "expect", s["expect"])
