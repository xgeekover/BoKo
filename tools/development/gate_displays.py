#!/usr/bin/env python3
"""모니터 여럿을 선언한 창 게이트(run_windowed_gate.sh --displays N — Queen D-204)의 끝 확인: 창이 정말 **주 모니터**에서 돌았는가.

둘째 모니터가 있으면 창이 어느 쪽에 있느냐로 줄인 크기 · 건너뜀이 달라진다(Q-I2-3). 그래서 시험이 스스로 남긴 두 줄로 본다:
  W1 `UX_A03_WINDOWS {… "fullscreen": "ok <W>x<H>" …}` = 전체 화면이 된 모니터의 크기 → 주 모니터와 같아야 한다
  W2 `[w2] screen=<W>x<H>` = 화면 순회가 창을 놓을 수 있던 모니터의 쓸 수 있는 영역 → 너비가 같고 높이는 주 모니터를 넘지 않아야 한다
없는 줄은 통과가 아니다(BUG-0141).
실행: python3 -I tools/development/gate_displays.py <run_dir> <주 모니터 W> <H>
마지막 줄: `WINDOWED_GATE DISPLAYS windows_on_main=yes|no fullscreen=<WxH|?> w2_screen=<WxH|?>` — 종료 0 = yes · 1 = no · 2 = 사용법
"""
import os
import re
import sys


def read(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def main(argv):
    if len(argv) != 4 or not (argv[2].isdigit() and argv[3].isdigit()):
        print("usage: gate_displays.py <run_dir> <W> <H>", file=sys.stderr)
        return 2
    want = (int(argv[2]), int(argv[3]))
    w1 = re.findall(r'^UX_A03_WINDOWS .*"fullscreen": "ok (\d+)x(\d+)"', read(os.path.join(argv[1], "logs", "W1_gdunit_wnd.log")), re.M)
    w2 = re.findall(r"^\[w2\] screen=(\d+)x(\d+)", read(os.path.join(argv[1], "logs", "W2_ui_w2.log")), re.M)
    full = [(int(a), int(b)) for a, b in w1]
    tour = [(int(a), int(b)) for a, b in w2]
    ok = bool(full) and bool(tour) and all(f == want for f in full) and all(t[0] == want[0] and 0 < t[1] <= want[1] for t in tour)
    show = lambda rows: ",".join("%dx%d" % r for r in rows) or "?"
    print("WINDOWED_GATE DISPLAYS windows_on_main=%s fullscreen=%s w2_screen=%s" % ("yes" if ok else "no", show(full), show(tour)))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
