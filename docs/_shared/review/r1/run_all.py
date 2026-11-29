#!/usr/bin/env python3
"""R1 — contract & data consistency regression gate.

    python3 docs/_shared/review/r1/run_all.py            # all checks
    python3 docs/_shared/review/r1/run_all.py ids schema # only some modules
    python3 docs/_shared/review/r1/run_all.py -v         # also print PASS lines

Last line: "R1 ALL PASS" when there are 0 findings (KNOWN_ISSUES exclusions don't count),
otherwise "R1 FAIL: N findings (CRITICAL c / MAJOR m / MINOR n)". Exit code 0 / 1.
Read-only: never writes into the repository.
"""
from __future__ import annotations

import importlib
import sys
import traceback
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

from common import Ctx, SEVERITIES  # noqa: E402

MODULES = ["ids", "schema", "numbers", "api", "refs", "lockeys", "misc"]


def main(argv):
    verbose = "-v" in argv
    pick = [a for a in argv if not a.startswith("-")] or MODULES
    ctx = Ctx(verbose=verbose)
    crashed = []
    for name in pick:
        print(f"== check_{name}")
        before = len(ctx.findings)
        try:
            mod = importlib.import_module(f"check_{name}")
            mod.run(ctx)
        except Exception as e:  # a crashing checker is itself a finding (gate must not silently pass)
            traceback.print_exc()
            crashed.append(name)
            ctx.check(f"check_{name} crashed", False, code=f"R1-CRASH-{name}", severity="MAJOR",
                      message=f"checker crashed: {e!r}")
        print(f"   -> {len(ctx.findings) - before} finding(s)")
    by = {s: sum(1 for f in ctx.findings if f.severity == s) for s in SEVERITIES}
    print()
    print(f"checks={ctx.checks} passed={ctx.passed} findings={len(ctx.findings)} "
          f"(CRITICAL {by['CRITICAL']} / MAJOR {by['MAJOR']} / MINOR {by['MINOR']}) "
          f"known-excluded={len(ctx.excluded)}")
    if not ctx.findings:
        print("R1 ALL PASS")
        return 0
    print(f"R1 FAIL: {len(ctx.findings)} findings (CRITICAL {by['CRITICAL']} / MAJOR {by['MAJOR']} / MINOR {by['MINOR']})")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
