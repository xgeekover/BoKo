"""W2 로보 공장섬 스테이지 원본(P5-C2, Phase 5 완전 명세 — 월드 전용 파일).

이 파일 하나가 W2 스테이지 데이터의 원본이다: `w2_build.py`가 여기서 모듈 스테이지 JSON
(`modules/robo_factory/stages/sXX.json`, DATA_MODEL §7)을 만들고, Python 기준선·개념 필수성 탐색(`w2_search.py`)과
월드 파일 4·5절을 같은 값으로 만든다. 문장은 모듈 로캘(`modules/robo_factory/locales/*.json`)이 원본이다.

보드 글자(이 파일 전용): `.` ground · `_` void · `#` wall · `G` goal · `d` 장치(device, ground 위) · `s` 스위치 ·
`c` 코인 · `=` 다리(bridge, void 위 — retracted) · `^ > v <` 컨베이어(ground 위, dir N/E/S/W, 켜짐).
해답 DSL = `build2.py`(fwd·back·left·right·interact·repeat·forever).
목표 튜플 셋째 칸(있을 때만) = 목표 칩 이름 → `label_key` `robo_factory.stage.<loc>.goal.<이름>`(DATA_MODEL §7.5 — 기본 요약 대신,
문장은 모듈 로캘 · 글자 수 범주 `goal_label` — P5-CQ CQ-1).
"""

MOD = "robo_factory"

# 앞 월드(W1) 블록 + W2 블록. `wait`는 W2 팔레트에서 뺀다 — 구름 발판(박자)이 없어 쓸 곳이 없다(GAME_DESIGN §5.1 원칙 3 표시).
P_TIMES = ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact", "repeat_times"]
P_FOREVER = P_TIMES + ["repeat_forever"]

ROW = lambda n, mv="fwd": ("repeat", n, [(mv,), ("interact",)])  # noqa: E731 — 한 줄 깨우기(장치 n대)

STAGES = [
    dict(loc="s01", kind="normal", mission="m01", objectives=["obj_repeat"], level=2,
         board=["______",
                ".dddd.",
                "______"], start=(0, 1), facing="E",
         goals=[("activate_all", "device")], palette=P_TIMES, max_blocks=6, camera="iso_default",
         new_block="repeat_times",
         tutorial=[("palette_block:repeat_times", [], "block_added"),
                   ("palette_block:move_forward", [], "block_added"),
                   ("palette_block:interact", [], "block_added"),
                   ("program_area", [], "tap"),
                   ("run_button", [], "run_started"),
                   (None, [], "stage_succeeded")],
         hints=[dict(cells=[[1, 1], [2, 1], [3, 1], [4, 1]]), dict(blocks=["repeat_times"]), dict(reveal=1)],
         solutions=[
             ("par", [ROW(4)], "장치 앞으로 한 칸 + 손, 네 번"),
             ("one_more", [ROW(5)], "한 번 더 돌아도 끝 칸이 땅이라 괜찮다 — 명령이 늘어 ★★"),
             ("fail_count_short", [ROW(3)], "세 번이면 마지막 장치가 남는다"),
         ]),
    dict(loc="s02", kind="normal", mission="m01", objectives=["obj_repeat"], level=2,
         board=["_____",
                "__.G_",
                "_.c__",
                "..___",
                ".____"], start=(0, 4), facing="N",
         goals=[("reach", [3, 1])], palette=P_TIMES, max_blocks=8, camera="iso_default",
         hints=[dict(cells=[[0, 3], [1, 3]]), dict(blocks=["repeat_times", "turn_right", "turn_left"]), dict(reveal=2)],
         solutions=[
             ("par", [("repeat", 3, [("fwd",), ("right",), ("fwd",), ("left",)])], "한 계단 = 앞으로·오른쪽·앞으로·왼쪽"),
             ("fail_wrong_turn", [("repeat", 3, [("fwd",), ("left",), ("fwd",), ("right",)])], "처음 도는 쪽이 반대"),
         ]),
    dict(loc="s03", kind="normal", mission="m01", objectives=["obj_count", "obj_repeat"], level=2,
         board=["_________",
                ".cd.d.d.d",
                "_________"], start=(0, 1), facing="E",
         goals=[("activate_all", "device")], palette=P_TIMES, max_blocks=6, camera="iso_default",
         hints=[dict(cells=[[2, 1], [4, 1], [6, 1], [8, 1]]), dict(blocks=["repeat_times"]), dict(reveal=1)],
         solutions=[
             ("par", [("repeat", 4, [("fwd", 2), ("interact",)])], "두 칸 + 손, 장치 수만큼 네 번"),
             ("fail_count_over", [("repeat", 5, [("fwd", 2), ("interact",)])], "한 번 넘치면 줄 끝에서 떨어진다"),
             ("fail_count_under", [("repeat", 3, [("fwd", 2), ("interact",)])], "세 번이면 마지막 장치가 남는다"),
             ("one_step_loop", [("repeat", 8, [("fwd",), ("interact",)])], "한 칸씩 여덟 번 — 빈 칸 손짓이 늘어 ★★"),
         ]),
    dict(loc="s04", kind="normal", mission="m02", objectives=["obj_repeat"], level=2,
         board=["..d..",
                ".###.",
                "d###d",
                "c###.",
                "..d.."], start=(0, 4), facing="N",
         goals=[("activate_all", "device", "lamps")], palette=P_TIMES, max_blocks=8, camera="iso_default",
         hints=[dict(cells=[[0, 2], [2, 0], [4, 2], [2, 4]]), dict(blocks=["repeat_times", "turn_right"]), dict(reveal=2)],
         solutions=[
             ("par", [("repeat", 4, [("fwd", 2), ("interact",), ("fwd", 2), ("right",)])], "한 변 = 두 칸·손·두 칸·돌기"),
             ("corner_loop", [("repeat", 4, [("repeat", 2, [("fwd", 2), ("interact",)]), ("right",)])], "모퉁이에서도 손짓 — 블록은 같고 명령이 늘어 ★★"),
             ("fail_turn_left", [("repeat", 4, [("fwd", 2), ("interact",), ("fwd", 2), ("left",)])], "왼쪽으로 돌면 섬 밖"),
         ]),
    dict(loc="s05", kind="normal", mission="m02", objectives=["obj_repeat", "obj_count"], level=2,
         board=["______G",
                "______=",
                ".sddddd"], start=(0, 2), facing="N",
         links={"sw_1": ["br_1"]},
         goals=[("activate_all", "device", "robots"), ("reach", [6, 0])], palette=P_TIMES, max_blocks=8, camera="iso_default",
         hints=[dict(cells=[[1, 2]]), dict(blocks=["turn_right", "repeat_times"]), dict(reveal=2)],
         solutions=[
             ("par", [("right",), ROW(6), ("left",), ("fwd", 2)], "돌기 → 스위치와 로봇 다섯(여섯 번) → 돌아서 다리 건너기"),
             ("fail_skip_switch", [("right",), ("fwd",), ROW(5), ("left",), ("fwd", 2)], "스위치를 지나치면 다리가 없다"),
             ("fail_count_over", [("right",), ROW(7), ("left",), ("fwd", 2)], "일곱 번이면 줄 끝에서 떨어진다"),
         ]),
    dict(loc="s06", kind="normal", mission="m03", objectives=["obj_nested"], level=2,
         board=["d_d_d__",
                "d_d_d__",
                "d_d_d__",
                "......."], start=(0, 3), facing="N",
         goals=[("activate_all", "device", "shelves")], palette=P_TIMES, max_blocks=10, camera="iso_default",
         new_block="nested",
         hints=[dict(cells=[[0, 2], [0, 1], [0, 0]]), dict(blocks=["repeat_times", "move_backward"]), dict(reveal=3)],
         solutions=[
             ("par", [("repeat", 3, [ROW(3), ("back", 3), ("right",), ("fwd", 2), ("left",)])], "한 줄 반복을 또 반복 — 뒷걸음으로 내려와 옆 줄로"),
             ("fail_no_return", [("repeat", 3, [ROW(3), ("right",), ("fwd", 2), ("left",)])], "내려오지 않으면 선반 사이 틈으로 떨어진다"),
             ("fail_inner_count", [("repeat", 3, [ROW(4), ("back", 3), ("right",), ("fwd", 2), ("left",)])], "안쪽 횟수가 넘치면 선반 끝에서 떨어진다"),
         ]),
    dict(loc="s07", kind="normal", mission="m03", objectives=["obj_nested"], level=2,
         board=["d_d_d_d__",
                "d_d_d_d__",
                "........."], start=(0, 2), facing="N",
         goals=[("activate_all", "device", "chargers")], palette=P_TIMES, max_blocks=10, camera="iso_default",
         hints=[dict(cells=[[0, 1], [0, 0]]), dict(blocks=["repeat_times", "move_backward"]), dict(reveal=2)],
         solutions=[
             ("par", [("repeat", 4, [ROW(2), ("back", 2), ("right",), ("fwd", 2), ("left",)])], "s06과 같은 꼴 — 안쪽 2번, 바깥 4번"),
             ("outer_only", [("repeat", 4, [("fwd",), ("interact",), ("fwd",), ("interact",), ("back", 2), ("right",),
                                            ("fwd", 2), ("left",)])], "바깥 반복 하나 — 블록 9, ★★"),
             ("fail_counts_swapped", [("repeat", 2, [ROW(4), ("back", 2), ("right",), ("fwd", 2), ("left",)])], "횟수를 바꿔 넣으면 충전기 줄 끝에서 떨어진다"),
         ]),
    dict(loc="s08", kind="normal", mission="m04", objectives=["obj_forever"], level=2,
         board=[".d_____",
                "_.d____",
                "__.d___",
                "___cd__",
                "____.d_",
                "_____.d"], start=(0, 0), facing="E",
         goals=[("activate_all", "device")], palette=P_FOREVER, max_blocks=8, camera="iso_default",
         new_block="repeat_forever",
         hints=[dict(cells=[[1, 0], [1, 1], [2, 1]]), dict(blocks=["repeat_forever"]), dict(reveal=3)],
         solutions=[
             ("par", [("forever", [("fwd",), ("interact",), ("right",), ("fwd",), ("left",)])],
              "계속 반복 — 마지막 장치를 켜는 순간 멈춘다"),
             ("times_rotated", [("fwd",), ("interact",), ("repeat", 5, [("right",), ("fwd",), ("left",), ("fwd",), ("interact",)])],
              "N번 반복으로도 되지만 첫 장치를 따로 — 블록 8, ★★"),
             ("fail_times_overrun", [("repeat", 6, [("fwd",), ("interact",), ("right",), ("fwd",), ("left",)])],
              "여섯 번째 반복의 나머지가 계단 아래로 — N번 반복은 끝까지 돈다"),
         ]),
    dict(loc="s09", kind="normal", mission="m04", objectives=["obj_optimize", "obj_nested"], level=2,
         board=[".dddd",
                ".___.",
                "dddd."], start=(0, 0), facing="E",
         goals=[("activate_all", "device")], palette=P_FOREVER, max_blocks=9, camera="iso_default",
         hints=[dict(cells=[[1, 0], [2, 0], [3, 0], [4, 0]]), dict(blocks=["repeat_forever", "repeat_times"]), dict(reveal=3)],
         solutions=[
             ("par", [("forever", [ROW(4), ("right",), ("fwd", 2), ("right",)])], "한 줄 + U자 돌기를 계속 — 마지막 장치에서 멈춤"),
             ("nested_times", [("repeat", 2, [ROW(4), ("right",), ("fwd", 2), ("right",)])], "N번 반복 2번 — 블록 7, 마지막 돌기만큼 명령이 늘어 ★★"),
             ("two_loops", [ROW(4), ("right",), ("fwd", 2), ("right",), ROW(4)], "중첩 없이 반복 둘 — 블록 9, ★★"),
             ("fail_no_uturn", [("forever", [ROW(4), ("right",), ("fwd", 2)])], "한 번만 돌면 아래 줄 끝에서 떨어진다"),
         ]),
    dict(loc="s10", kind="challenge", mission="m05", objectives=["obj_challenge", "obj_forever", "obj_optimize"], level=5,
         board=[".ddddd",
                "_____v",
                "ddddd.",
                "v_____",
                ".ddddd",
                "_____v",
                "ddddd."], start=(0, 0), facing="E",
         goals=[("activate_all", "device")], palette=P_FOREVER, max_blocks=14, camera="iso_default",
         hints=[dict(cells=[[5, 1], [0, 3], [5, 5]]), dict(blocks=["repeat_forever"]), dict(reveal=4)],
         solutions=[
             ("par", [("forever", [ROW(5), ("right",), ("fwd",), ("right",), ROW(5), ("left",), ("fwd",), ("left",)])],
              "두 줄 왕복을 계속 — 컨베이어가 한 칸 더 실어 준다"),
             ("backward_rows", [("forever", [ROW(5), ("right",), ("fwd",), ("left",), ROW(5, "back"), ("right",), ("fwd",), ("left",)])],
              "뒷걸음 줄 — 내려가는 길이 늘 같다(블록·명령 같음)"),
             ("fail_repeat_twice", [("repeat", 2, [ROW(5), ("right",), ("fwd",), ("right",), ROW(5), ("left",), ("fwd",), ("left",)])],
              "N번 반복 2번 — 마지막 줄 뒤 내려가기가 섬 밖"),
             ("fail_two_steps", [("forever", [ROW(5), ("right",), ("fwd", 2), ("right",), ROW(5), ("left",), ("fwd", 2), ("left",)])],
              "컨베이어가 실어 준 뒤 한 칸 더 — 떨어진다"),
         ]),
]

# 스테이지 안 코인은 par 경로 위에만(GAME_DESIGN §7.5) — w2_build.py가 검사한다.
