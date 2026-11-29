### 4.1 `adventure_island.s01` 첫 걸음 / First Steps — 튜토리얼

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m01` · 루미 |
| 미션 이야기 | 깃발 앞에서 루미가 손을 흔든다. "보코, 여기까지 와 볼래?" |
| 가르치는 개념 | 순서대로 실행 · 앞으로 가기 |
| 새 블록 | `move_forward` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록 카드(ko 초안) | "'앞으로 가기' — 누를 때마다 한 칸씩!" |
| 보드 | 3×3, 카메라 `iso_default` |
| 시작 | [1, 2], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `reach` [1, 0] |
| par | 블록 **2** · 명령 **2** → ★★★ 블록 ≤ 2 ∧ 명령 ≤ 2 / ★★ 블록 ≤ 4 / ★ 성공 |
| 성공 말풍선 | "와, 네가 시킨 대로 갔어!" |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012
z=0  _G_
z=1  _c_
z=2  _^_
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 깃발까지 몇 칸일까? 손가락으로 세어 봐! | 칸 [[1, 0]] 빛내기 |
| 2 | '앞으로 가기' 블록 하나 = 한 칸이야. | 블록 `move_forward` 빛내기 |
| 3 | 첫 블록은 이거야(흐린 블록 1개). 몇 개 더 필요할까? | 기준 해답 앞 1블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) | 성공 ★3 · 블록 2 · 명령 2 | 성공 ★3 · 블록 2 · 명령 2 | ✅ |
| `extra_block` | 앞으로(1) → 앞으로(1) → 앞으로(1) | 성공 ★2 · 블록 3 · 명령 2 | 성공 ★2 · 블록 3 · 명령 2 | ✅ |
| `fail_short` | 앞으로(1) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 1 · 명령 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(2, 2)** (`steps` 1~1 (input_limits)) → par와 일치.

튜토리얼 단계(`tutorial`, 문장은 §8 처음 10분과 같은 톤):

| step_id | `text_key` | 문장(ko 초안) | 강조(`highlight.ui` — 값은 UI_UX_SPEC §5.12) | 다음으로(`advance_on`) |
|---|---|---|---|---|
| `t1` | `adventure_island.tutorial.s01.1` | 보코한테 할 일을 알려 줘! 이 블록을 눌러 봐. | `palette_block:move_forward`  | `block_added` |
| `t2` | `adventure_island.tutorial.s01.2` | 한 번 더! 깃발까지 두 칸이야. | `palette_block:move_forward` 칸 [[1, 0]] | `block_added` |
| `t3` | `adventure_island.tutorial.s01.3` | 준비 끝! [실행]을 눌러 봐. | `run_button`  | `run_started` |
| `t4` | `adventure_island.tutorial.s01.4` | 보코가 네 말대로 움직여! | —  | `stage_succeeded` |

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s01.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s01",
  "mission_id": "adventure_island.m01",
  "kind": "tutorial",
  "title_key": "adventure_island.stage.s01.title",
  "briefing_key": "adventure_island.stage.s01.briefing",
  "success_key": "adventure_island.stage.s01.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [3, 3], "tiles": ["_G_", "_._", "_._"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [1, 1]}],
  "actor": {"start": {"cell": [1, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_goals_met", "list": [{"type": "reach", "cell": [1, 0]}]},
  "palette": {"blocks": ["move_forward"], "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}},
  "starter_program": null,
  "par": {"blocks": 2, "commands": 2},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s01.hint.1", "highlight_cells": [[1, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s01.hint.2", "highlight_blocks": ["move_forward"]},
    {"level": 3, "text_key": "adventure_island.stage.s01.hint.3", "reveal_solution_prefix": 1}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 2, "commands_executed": 2},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 3,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "튜토리얼 그대로"
    },
    {
      "solution_id": "extra_block",
      "expect": {"success": true, "stars": 2, "blocks_used": 3, "commands_executed": 2},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "신나서 세 번 누름 — on_goals_met: 깃발에 닿는 순간 성공(세 번째 블록은 실행 안 함, R2-012)"
    },
    {
      "solution_id": "fail_short",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}}]
      },
      "note": "한 칸 모자람 — 목표 미달(reach) 설명 테스트"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": [
    {
      "step_id": "t1",
      "text_key": "adventure_island.tutorial.s01.1",
      "highlight": {"ui": "palette_block:move_forward", "cells": []},
      "advance_on": "block_added"
    },
    {
      "step_id": "t2",
      "text_key": "adventure_island.tutorial.s01.2",
      "highlight": {"ui": "palette_block:move_forward", "cells": [[1, 0]]},
      "advance_on": "block_added"
    },
    {
      "step_id": "t3",
      "text_key": "adventure_island.tutorial.s01.3",
      "highlight": {"ui": "run_button", "cells": []},
      "advance_on": "run_started"
    },
    {
      "step_id": "t4",
      "text_key": "adventure_island.tutorial.s01.4",
      "highlight": {"ui": null, "cells": []},
      "advance_on": "stage_succeeded"
    }
  ]
}
```
</details>

### 4.2 `adventure_island.s02` 빙글 돌아서 / Turn Around — 튜토리얼

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m01` · 루미 |
| 미션 이야기 | 길이 꺾였다. "깃발은 저기 오른쪽이야!" |
| 가르치는 개념 | 방향 전환(오른쪽) |
| 새 블록 | `turn_right`, `turn_left`(팔레트 등장) |
| 학습 목표 · level | `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록이 2개인 이유(QD-7) | `turn_left`·`turn_right`는 한 쌍 — 하나만 있으면 '어느 쪽으로 돌까?'를 고르는 이 스테이지의 학습(발밑 화살표·회전 궤적)이 사라진다. 꼭 필요한 블록은 `turn_right` 하나(`turn_left`는 s03에서 처음 꼭 필요) |
| 새 블록 카드(ko 초안) | "'돌기' — 제자리에서 몸만 빙글! 발밑 화살표를 봐." |
| 보드 | 3×3, 카메라 `iso_default` |
| 시작 | [0, 2], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `reach` [2, 0] |
| par | 블록 **5** · 명령 **5** → ★★★ 블록 ≤ 5 ∧ 명령 ≤ 5 / ★★ 블록 ≤ 7 / ★ 성공 |
| 성공 말풍선 | "빙글! 이제 어디든 갈 수 있겠다." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012
z=0  .cG
z=1  .__
z=2  ^__
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [1, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 길 끝에서 보코는 어느 쪽을 봐야 깃발이 보일까? | 칸 [[0, 0]] 빛내기 |
| 2 | '오른쪽으로 돌기'는 제자리에서 몸만 돌아. 발밑 화살표를 봐! | 블록 `turn_right` 빛내기 |
| 3 | 앞 두 블록은 그대로(흐린 블록 2개). 그다음은? | 기준 해답 앞 2블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) → 오른쪽 → 앞으로(1) → 앞으로(1) | 성공 ★3 · 블록 5 · 명령 5 | 성공 ★3 · 블록 5 · 명령 5 | ✅ |
| `fail_wrong_turn` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) | 실패 `fell_void` | 실패 `fell_void` (블록 4 · 명령 4) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(5, 5)** (`steps` 1~1 (input_limits)) → par와 일치.

튜토리얼 단계(`tutorial`, 문장은 §8 처음 10분과 같은 톤):

| step_id | `text_key` | 문장(ko 초안) | 강조(`highlight.ui` — 값은 UI_UX_SPEC §5.12) | 다음으로(`advance_on`) |
|---|---|---|---|---|
| `t1` | `adventure_island.tutorial.s02.1` | 블록이 벌써 있네! [실행]을 눌러 볼까? | `run_button` 칸 [[0, 0]] | `run_finished` |
| `t2` | `adventure_island.tutorial.s02.2` | 깃발은 오른쪽! 이 블록을 끌어다 붙여 봐. | `palette_block:turn_right`  | `block_added` |
| `t3` | `adventure_island.tutorial.s02.3` | 앞으로 두 칸 더 붙이고 [실행]! | `palette_block:move_forward` 칸 [[2, 0]] | `run_started` |
| `t4` | `adventure_island.tutorial.s02.4` | 빙글 돌아서 깃발까지! | —  | `stage_succeeded` |

시작 프로그램(`starter_program`): 앞으로(1) → 앞으로(1) (잠금 없음 — 아이가 고칠 수 있다)

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s02.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s02",
  "mission_id": "adventure_island.m01",
  "kind": "tutorial",
  "title_key": "adventure_island.stage.s02.title",
  "briefing_key": "adventure_island.stage.s02.briefing",
  "success_key": "adventure_island.stage.s02.success",
  "learning": {
    "objectives": ["adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [3, 3], "tiles": ["..G", ".__", ".__"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [1, 0]}],
  "actor": {"start": {"cell": [0, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_goals_met", "list": [{"type": "reach", "cell": [2, 0]}]},
  "palette": {
    "blocks": ["move_forward", "turn_left", "turn_right"],
    "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}
  },
  "starter_program": {
    "format": "boko.program",
    "schema_version": 1,
    "next_node_seq": 3,
    "variables": [],
    "functions": [],
    "main": [
      {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
      {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}
    ]
  },
  "par": {"blocks": 5, "commands": 5},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s02.hint.1", "highlight_cells": [[0, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s02.hint.2", "highlight_blocks": ["turn_right"]},
    {"level": 3, "text_key": "adventure_island.stage.s02.hint.3", "reveal_solution_prefix": 2}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 5, "commands_executed": 5},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_wrong_turn",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "왼쪽/오른쪽 혼동 — 회전 궤적·발밑 화살표 설명 테스트"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": [
    {
      "step_id": "t1",
      "text_key": "adventure_island.tutorial.s02.1",
      "highlight": {"ui": "run_button", "cells": [[0, 0]]},
      "advance_on": "run_finished"
    },
    {
      "step_id": "t2",
      "text_key": "adventure_island.tutorial.s02.2",
      "highlight": {"ui": "palette_block:turn_right", "cells": []},
      "advance_on": "block_added"
    },
    {
      "step_id": "t3",
      "text_key": "adventure_island.tutorial.s02.3",
      "highlight": {"ui": "palette_block:move_forward", "cells": [[2, 0]]},
      "advance_on": "run_started"
    },
    {
      "step_id": "t4",
      "text_key": "adventure_island.tutorial.s02.4",
      "highlight": {"ui": null, "cells": []},
      "advance_on": "stage_succeeded"
    }
  ]
}
```
</details>

### 4.3 `adventure_island.s03` 보물을 찾아라 / Find the Treasure — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 루미의 지도에 X 표시! "보석을 찾아 와 줘." — 원문 예시 미션 「보물을 찾아라」 |
| 가르치는 개념 | 상호작용(줍기) · 왼쪽으로 돌기 |
| 새 블록 | `interact` |
| 학습 목표 · level | `obj_interact`, `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right`, `interact` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록 카드(ko 초안) | "보석은 손으로 꺼내야 해! 보석 위에서 '손'." |
| 보드 | 4×3, 카메라 `iso_default` |
| 시작 | [3, 2], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem |
| par | 블록 **6** · 명령 **6** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 6 / ★★ 블록 ≤ 8 / ★ 성공 |
| 성공 말풍선 | "반짝! 첫 보물이야." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123
z=0  _*..
z=1  ___c
z=2  ___^
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [1, 0] | — |
| `coin_1` | `coin` | [3, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 보석이 있는 칸에 서야 주울 수 있어. | 칸 [[1, 0]] 빛내기 |
| 2 | 보석 위에서 '손(상호작용)' 블록! | 블록 `interact` 빛내기 |
| 3 | 앞 세 블록(흐린 블록). 보석까지 남은 길과 줍기는? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) → 앞으로(1) → 상호작용 | 성공 ★3 · 블록 6 · 명령 6 | 성공 ★3 · 블록 6 · 명령 6 | ✅ |
| `fail_forgot_pickup` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) → 앞으로(1) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 5 · 명령 5) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(6, 6)** (`steps` 1~1 (input_limits)) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s03.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s03",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s03.title",
  "briefing_key": "adventure_island.stage.s03.briefing",
  "success_key": "adventure_island.stage.s03.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [4, 3], "tiles": ["_...", "___.", "___."]},
  "entities": [{"id": "gem_1", "type": "gem", "cell": [1, 0]}, {"id": "coin_1", "type": "coin", "cell": [3, 1]}],
  "actor": {"start": {"cell": [3, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}]
  },
  "palette": {
    "blocks": ["move_forward", "turn_left", "turn_right", "interact"],
    "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}
  },
  "starter_program": null,
  "par": {"blocks": 6, "commands": 6},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s03.hint.1", "highlight_cells": [[1, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s03.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s03.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 6, "commands_executed": 6},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n6", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_forgot_pickup",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "보석 위에 섰지만 줍지 않음"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.4 `adventure_island.s04` 한 번에 쭉! / All the Way — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 길고 곧은 징검다리 길. "블록 숫자를 바꾸면 한 번에 여러 칸 갈 수 있어!" |
| 가르치는 개념 | 블록 줄이기 — `steps` 숫자 바꾸기(최적화의 첫걸음) |
| 새 블록 | `move_forward`의 `steps` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right`, `interact` |
| 새 블록 카드(ko 초안) | "숫자를 바꾸면 한 블록으로 여러 칸!" |
| 보드 | 6×5, 카메라 `iso_default` |
| 시작 | [0, 4], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [5, 0] |
| par | 블록 **3** · 명령 **10** → ★★★ 블록 ≤ 3 ∧ 명령 ≤ 10 / ★★ 블록 ≤ 5 / ★ 성공 |
| 성공 말풍선 | "블록 3개로 열 걸음! 똑똑한 길잡이네." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  ...c.G
z=1  ._____
z=2  c_____
z=3  ._____
z=4  ^_____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [0, 2] | — |
| `coin_2` | `coin` | [3, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 곧은 길이 두 개야. 각각 몇 칸일까? | 칸 [[0, 0]] 빛내기 |
| 2 | '앞으로 가기'의 숫자를 눌러 바꿔 봐. | 블록 `move_forward` 빛내기 |
| 3 | 첫 블록(흐린 블록 1개). 숫자를 잘 봐! | 기준 해답 앞 1블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(4) → 오른쪽 → 앞으로(5) | 성공 ★3 · 블록 3 · 명령 10 | 성공 ★3 · 블록 3 · 명령 10 | ✅ |
| `one_by_one` | 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) → 오른쪽 → 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) | 성공 ★1 · 블록 10 · 명령 10 | 성공 ★1 · 블록 10 · 명령 10 | ✅ |
| `fail_too_far` | 앞으로(5) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 5) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(3, 10)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s04.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s04",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s04.title",
  "briefing_key": "adventure_island.stage.s04.briefing",
  "success_key": "adventure_island.stage.s04.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [6, 5], "tiles": [".....G", "._____", "._____", "._____", "._____"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [0, 2]}, {"id": "coin_2", "type": "coin", "cell": [3, 0]}],
  "actor": {"start": {"cell": [0, 4], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [5, 0]}]},
  "palette": {"blocks": ["move_forward", "turn_left", "turn_right", "interact"]},
  "starter_program": null,
  "par": {"blocks": 3, "commands": 10},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s04.hint.1", "highlight_cells": [[0, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s04.hint.2", "highlight_blocks": ["move_forward"]},
    {"level": 3, "text_key": "adventure_island.stage.s04.hint.3", "reveal_solution_prefix": 1}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 3, "commands_executed": 10},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 5}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "one_by_one",
      "expect": {"success": true, "stars": 1, "blocks_used": 10, "commands_executed": 10},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 11,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "turn_right"},
          {"node_id": "n6", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "steps를 안 쓰면 1별 — 숫자 바꾸기 동기"
    },
    {
      "solution_id": "fail_too_far",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 5}}]
      },
      "note": "칸 수 세기 실수"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.5 `adventure_island.s05` 뒷걸음 동굴 / Backstep Cave — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 바위 틈 막다른 끝에 보석이 있다. "보석만 쏙 꺼내고 뒷걸음으로 나와!" |
| 가르치는 개념 | 뒤로 가기(돌아서지 않고 나오기) |
| 새 블록 | `move_backward` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `interact` |
| 새 블록 카드(ko 초안) | "'뒤로 가기' — 보는 방향은 그대로, 뒷걸음!" |
| 보드 | 6×3, 카메라 `iso_default` |
| 시작 | [0, 2], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [5, 2] |
| par | 블록 **7** · 명령 **12** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 12 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "뒷걸음 성공! 게처럼 나왔어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  __#*#_
z=1  __#.#_
z=2  >c...G
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [3, 0] | — |
| `coin_1` | `coin` | [1, 2] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 보석을 주운 뒤, 꼭 몸을 돌려야 할까? | 칸 [[3, 0]] 빛내기 |
| 2 | '뒤로 가기'는 보는 방향은 그대로 두고 뒤로 걸어. | 블록 `move_backward` 빛내기 |
| 3 | 보석을 줍기까지(흐린 블록 3개). 나오는 길은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 뒤로(2) → 오른쪽 → 앞으로(2) | 성공 ★3 · 블록 7 · 명령 12 | 성공 ★3 · 블록 7 · 명령 12 | ✅ |
| `turn_around` | 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 오른쪽 → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(2) | 성공 ★2 · 블록 9 · 명령 14 | 성공 ★2 · 블록 9 · 명령 14 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 12)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s05.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s05",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s05.title",
  "briefing_key": "adventure_island.stage.s05.briefing",
  "success_key": "adventure_island.stage.s05.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [6, 3], "tiles": ["__#.#_", "__#.#_", ".....G"]},
  "entities": [{"id": "gem_1", "type": "gem", "cell": [3, 0]}, {"id": "coin_1", "type": "coin", "cell": [1, 2]}],
  "actor": {"start": {"cell": [0, 2], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 2]}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 12},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s05.hint.1", "highlight_cells": [[3, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s05.hint.2", "highlight_blocks": ["move_backward"]},
    {"level": 3, "text_key": "adventure_island.stage.s05.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 12},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_left"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "move_backward", "params": {"steps": 2}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 9, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_left"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "turn_right"},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n8", "block_id": "turn_left"},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "뒤로 돌아 나오면 2별"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.6 `adventure_island.s06` 폴짝 언덕 / Hop Hill — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 바우: "언덕 꼭대기 보석을 가져다줘. 튼튼!" |
| 가르치는 개념 | 점프(높이 한 칸 오르내리기) |
| 새 블록 | `jump` |
| 학습 목표 · level | `obj_jump`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 새 블록 카드(ko 초안) | "'점프' — 앞 칸으로 폴짝, 한 칸 높이까지!" |
| 보드 | 7×3 (높이 있음), 카메라 `iso_low` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [6, 1] |
| par | 블록 **7** · 명령 **7** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 7 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "폴짝폴짝! 언덕도 문제없어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456    높이
z=0  _______    0000000
z=1  >c..*.G    0012210
z=2  _______    0000000
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [4, 1] | — |
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 높은 칸에는 걸어서 못 올라가. 보코가 '콩' 부딪힌 곳을 봐. | 칸 [[2, 1], [3, 1]] 빛내기 |
| 2 | '점프'는 앞 칸으로 한 칸 위·아래로 이동해. | 블록 `jump` 빛내기 |
| 3 | 언덕을 오르기까지(흐린 블록 3개). 내려가는 길은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 점프 → 점프 → 앞으로(1) → 상호작용 → 점프 → 점프 | 성공 ★3 · 블록 7 · 명령 7 | 성공 ★3 · 블록 7 · 명령 7 | ✅ |
| `fail_walk_into_hill` | 앞으로(6) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 1 · 명령 2, 경고 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 7)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s06.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s06",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s06.title",
  "briefing_key": "adventure_island.stage.s06.briefing",
  "success_key": "adventure_island.stage.s06.success",
  "learning": {
    "objectives": ["adventure_island.obj_jump", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {
    "size": [7, 3],
    "tiles": ["_______", "......G", "_______"],
    "heights": ["0000000", "0012210", "0000000"]
  },
  "entities": [{"id": "gem_1", "type": "gem", "cell": [4, 1]}, {"id": "coin_1", "type": "coin", "cell": [1, 1]}],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [6, 1]}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 7},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s06.hint.1", "highlight_cells": [[2, 1], [3, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s06.hint.2", "highlight_blocks": ["jump"]},
    {"level": 3, "text_key": "adventure_island.stage.s06.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 7},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "jump"},
          {"node_id": "n3", "block_id": "jump"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "jump"},
          {"node_id": "n7", "block_id": "jump"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_walk_into_hill",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "높이가 다른 칸으로 걸어가면 '콩'(경고) — 언덕 밑에서 멈춤"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_low", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.7 `adventure_island.s07` 다리를 건너라 / Cross the Bridge — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 바우: "다리 스위치를 꾹 밟아야 다리가 펼쳐져!" — 원문 예시 미션 「다리를 건너라」 |
| 가르치는 개념 | 순서가 중요해(스위치 먼저) · 상호작용(스위치) |
| 새 블록 | (새 블록 없음) `interact`의 두 번째 쓰임 |
| 학습 목표 · level | `obj_interact`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 7×3, 카메라 `iso_default` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 1] |
| par | 블록 **7** · 명령 **11** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 11 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "다리가 이어졌다! 바우가 엄지척." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  _______
z=1  >..==cG
z=2  __s____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `sw_1` | `switch` | [2, 2] | links=["br_1", "br_2"] |
| `br_1` | `bridge` | [3, 1] | state=retracted, orientation="EW" |
| `br_2` | `bridge` | [4, 1] | state=retracted, orientation="EW" |
| `coin_1` | `coin` | [5, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 다리는 언제 펼쳐질까? 스위치는 어디 있지? | 칸 [[2, 2]] 빛내기 |
| 2 | 스위치 위에 서서 '손' 블록. 그다음 다리로! | 블록 `interact` 빛내기 |
| 3 | 스위치까지(흐린 블록 3개). 그다음 순서는? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 오른쪽 → 앞으로(1) → 상호작용 → 뒤로(1) → 왼쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 11 | 성공 ★3 · 블록 7 · 명령 11 | ✅ |
| `fail_no_switch` | 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 3) | ✅ |
| `turn_around` | 앞으로(2) → 오른쪽 → 앞으로(1) → 상호작용 → 왼쪽 → 왼쪽 → 앞으로(1) → 오른쪽 → 앞으로(4) | 성공 ★2 · 블록 9 · 명령 13 | 성공 ★2 · 블록 9 · 명령 13 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 11)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s07.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s07",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s07.title",
  "briefing_key": "adventure_island.stage.s07.briefing",
  "success_key": "adventure_island.stage.s07.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 3], "tiles": ["_______", "...__.G", "__.____"]},
  "entities": [
    {"id": "sw_1", "type": "switch", "cell": [2, 2], "params": {"links": ["br_1", "br_2"]}},
    {
      "id": "br_1",
      "type": "bridge",
      "cell": [3, 1],
      "state": "retracted",
      "params": {"orientation": "EW"}
    },
    {
      "id": "br_2",
      "type": "bridge",
      "cell": [4, 1],
      "state": "retracted",
      "params": {"orientation": "EW"}
    },
    {"id": "coin_1", "type": "coin", "cell": [5, 1]}
  ],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 1]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 11},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s07.hint.1", "highlight_cells": [[2, 2]]},
    {"level": 2, "text_key": "adventure_island.stage.s07.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s07.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 11},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "move_backward", "params": {"steps": 1}},
          {"node_id": "n6", "block_id": "turn_left"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_no_switch",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "다리를 펼치지 않고 건넘"
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 9, "commands_executed": 13},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "turn_left"},
          {"node_id": "n6", "block_id": "turn_left"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n8", "block_id": "turn_right"},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.8 `adventure_island.s08` 바위를 피해서 / Around the Rocks — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 공사장 바위와 연못 사이로 깃발까지. — 원문 예시 미션 「장애물을 피해 목적지에 도착하라」 |
| 가르치는 개념 | 간단한 경로 찾기 |
| 새 블록 | — |
| 학습 목표 · level | `obj_pathfinding`, `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 7×6, 카메라 `iso_default` |
| 시작 | [0, 5], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 0] |
| par | 블록 **7** · 명령 **14** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 14 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "바위도 연못도 척척 피했어!" |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  ~~..c.G
z=1  ~~.#o.#
z=2  ..c~...
z=3  .o.~.o.
z=4  ...#...
z=5  ^.o....
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `rock_1` | `obstacle` | [4, 1] | variant="rock" |
| `rock_2` | `obstacle` | [1, 3] | variant="rock" |
| `rock_3` | `obstacle` | [5, 3] | variant="crate" |
| `rock_4` | `obstacle` | [2, 5] | variant="crate" |
| `coin_1` | `coin` | [2, 2] | — |
| `coin_2` | `coin` | [4, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 깃발까지 가는 길을 손가락으로 먼저 따라가 봐. | 칸 [[2, 4], [2, 0]] 빛내기 |
| 2 | 길이 꺾이는 곳마다 돌기 블록이 하나 필요해. | 블록 `turn_right`, `turn_left` 빛내기 |
| 3 | 처음 세 블록(흐린 블록). 다음에 꺾을 곳은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(4) → 오른쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 14 | 성공 ★3 · 블록 7 · 명령 14 | ✅ |
| `fail_pond` | 앞으로(4) | 실패 `fell_water` | 실패 `fell_water` (블록 1 · 명령 4) | ✅ |
| `long_way` | 앞으로(3) → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(2) → 오른쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 14 | 성공 ★3 · 블록 7 · 명령 14 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 14)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s08.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s08",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s08.title",
  "briefing_key": "adventure_island.stage.s08.briefing",
  "success_key": "adventure_island.stage.s08.success",
  "learning": {
    "objectives": ["adventure_island.obj_pathfinding", "adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 6], "tiles": ["~~....G", "~~.#..#", "...~...", "...~...", "...#...", "......."]},
  "entities": [
    {"id": "rock_1", "type": "obstacle", "cell": [4, 1], "params": {"variant": "rock"}},
    {"id": "rock_2", "type": "obstacle", "cell": [1, 3], "params": {"variant": "rock"}},
    {"id": "rock_3", "type": "obstacle", "cell": [5, 3], "params": {"variant": "crate"}},
    {"id": "rock_4", "type": "obstacle", "cell": [2, 5], "params": {"variant": "crate"}},
    {"id": "coin_1", "type": "coin", "cell": [2, 2]},
    {"id": "coin_2", "type": "coin", "cell": [4, 0]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 0]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 14},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s08.hint.1", "highlight_cells": [[2, 4], [2, 0]]},
    {
      "level": 2,
      "text_key": "adventure_island.stage.s08.hint.2",
      "highlight_blocks": ["turn_right", "turn_left"]
    },
    {"level": 3, "text_key": "adventure_island.stage.s08.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_pond",
      "expect": {"success": false, "failure_code": "fell_water"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 4}}]
      },
      "note": "왼쪽 연못으로 곧장"
    },
    {
      "solution_id": "long_way",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": "다른 길도 같은 par — 창의적 해답"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.9 `adventure_island.s09` 할머니께 빵 배달 / Bread for Grandma — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m04` · 솔 할머니 |
| 미션 이야기 | 솔 할머니: "빵 바구니를 내게 가져다주겠니?" — 원문 예시 미션 「NPC에게 아이템을 전달하라」 |
| 가르치는 개념 | 상호작용(전달) · 들고 가기 |
| 새 블록 | (새 블록 없음) `interact`의 세 번째 쓰임 |
| 학습 목표 · level | `obj_interact`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 5×4, 카메라 `iso_default` |
| 시작 | [0, 3], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `deliver` package → `npc_sol` |
| par | 블록 **6** · 명령 **8** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 8 / ★★ 블록 ≤ 8 / ★ 성공 |
| 성공 말풍선 | "고맙구나, 우리 보코! 따끈따끈하네." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     01234
z=0  __N__
z=1  pc.__
z=2  .____
z=3  ^____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `pkg_1` | `package` | [0, 1] | — |
| `npc_sol` | `npc` | [2, 0] | npc_id="adventure_island.npc_sol", accepts=["package"], line_key="adventure_island.npc.npc_sol.board_line" |
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 할머니께 드리려면 먼저 무엇을 들고 있어야 할까? | 칸 [[0, 1], [2, 1]] 빛내기 |
| 2 | 할머니를 마주 보고 '손' 블록! | 블록 `interact` 빛내기 |
| 3 | 바구니를 줍기까지(흐린 블록 3개). | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 상호작용 → 오른쪽 → 앞으로(2) → 왼쪽 → 상호작용 | 성공 ★3 · 블록 6 · 명령 8 | 성공 ★3 · 블록 6 · 명령 8 | ✅ |
| `fail_empty_hands` | 앞으로(2) → 오른쪽 → 앞으로(2) → 왼쪽 → 상호작용 | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 5 · 명령 7) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(6, 8)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s09.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s09",
  "mission_id": "adventure_island.m04",
  "kind": "normal",
  "title_key": "adventure_island.stage.s09.title",
  "briefing_key": "adventure_island.stage.s09.briefing",
  "success_key": "adventure_island.stage.s09.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [5, 4], "tiles": ["__.__", "...__", ".____", ".____"]},
  "entities": [
    {"id": "pkg_1", "type": "package", "cell": [0, 1]},
    {
      "id": "npc_sol",
      "type": "npc",
      "cell": [2, 0],
      "params": {
        "npc_id": "adventure_island.npc_sol",
        "accepts": ["package"],
        "line_key": "adventure_island.npc.npc_sol.board_line"
      }
    },
    {"id": "coin_1", "type": "coin", "cell": [1, 1]}
  ],
  "actor": {"start": {"cell": [0, 3], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "deliver", "item": "package", "to_entity_id": "npc_sol"}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 6, "commands": 8},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s09.hint.1", "highlight_cells": [[0, 1], [2, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s09.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s09.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 6, "commands_executed": 8},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n5", "block_id": "turn_left"},
          {"node_id": "n6", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_empty_hands",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "interact"}
        ]
      },
      "note": "소포를 줍지 않고 말만 검 — NPC가 '소포는 어디 있니?'"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.10 `adventure_island.s10` 숨쉬는 구름 발판 / Breathing Clouds — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m04` · 솔 할머니 |
| 미션 이야기 | 탱글이가 남긴 구름 발판이 숨 쉬듯 나왔다 사라진다(넷을 세는 동안 둘만 있음). "구름이 나올 때를 기다려 건너렴." |
| 가르치는 개념 | 기다리기(때 맞추기) |
| 새 블록 | `wait` — 구름 발판 `timed_platform`(D-031) |
| 학습 목표 · level | `obj_wait`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait` |
| 새 블록 카드(ko 초안) | "'기다리기' — 한 박자 쉬기. 구름이 나올 때까지!" |
| 보드 | 7×3, 카메라 `iso_default` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 1] |
| par | 블록 **4** · 명령 **8** → ★★★ 블록 ≤ 4 ∧ 명령 ≤ 8 / ★★ 블록 ≤ 6 / ★ 성공 |
| 성공 말풍선 | "구름 타이밍 완벽해! 바람길이 반짝이기 시작했어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  _______
z=1  >.C..CG
z=2  _______
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `cloud_1` | `timed_platform` | [2, 1] | period=4, solid_ticks=2, phase=1 |
| `cloud_2` | `timed_platform` | [5, 1] | period=4, solid_ticks=2, phase=1 |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 구름 옆 박자 구슬을 봐. 구름은 몇 박자 동안 있을까? | 칸 [[2, 1], [5, 1]] 빛내기 |
| 2 | '기다리기'는 한 박자 쉬는 블록이야. 구름 위에서 기다리면 안 돼! | 블록 `wait` 빛내기 |
| 3 | 처음 두 블록(흐린 블록). 두 번째 구름 앞에서는? | 기준 해답 앞 2블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 기다리기 → 앞으로(3) → 기다리기 → 앞으로(3) | 성공 ★3 · 블록 4 · 명령 8 | 성공 ★3 · 블록 4 · 명령 8 | ✅ |
| `fail_rush` | 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 2) | ✅ |
| `fail_second_cloud` | 기다리기 → 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 2 · 명령 6) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(4, 8)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s10.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s10",
  "mission_id": "adventure_island.m04",
  "kind": "normal",
  "title_key": "adventure_island.stage.s10.title",
  "briefing_key": "adventure_island.stage.s10.briefing",
  "success_key": "adventure_island.stage.s10.success",
  "learning": {
    "objectives": ["adventure_island.obj_wait", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 3], "tiles": ["_______", ".._.._G", "_______"]},
  "entities": [
    {
      "id": "cloud_1",
      "type": "timed_platform",
      "cell": [2, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}
    },
    {
      "id": "cloud_2",
      "type": "timed_platform",
      "cell": [5, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}
    }
  ],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 1]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait"]},
  "starter_program": null,
  "par": {"blocks": 4, "commands": 8},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s10.hint.1", "highlight_cells": [[2, 1], [5, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s10.hint.2", "highlight_blocks": ["wait"]},
    {"level": 3, "text_key": "adventure_island.stage.s10.hint.3", "reveal_solution_prefix": 2}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 4, "commands_executed": 8},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "wait"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "wait"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 3}}
        ]
      },
      "note": "구름이 나오기 한 박자 전에 기다리고, 구름이 있는 두 박자 안에 건너기(구름 위에서 기다리지 않음)"
    },
    {
      "solution_id": "fail_rush",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "첫 구름이 나오기 전에 건넘"
    },
    {
      "solution_id": "fail_second_cloud",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 3,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "wait"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 6}}
        ]
      },
      "note": "첫 구름은 맞췄지만 두 번째 구름 앞에서 기다리지 않음"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.11 `adventure_island.s11` 섬 한 바퀴 / Around the Island — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m05` · 루미 |
| 미션 이야기 | 루미: "떠나기 전에 섬 한 바퀴! 할머니 도시락을 나한테 가져다줄래?" 가는 길에 언덕 보석도 챙기자. — **다음 섬 해금에 필요 없는 종합 스테이지**(W2 해금 = s10, GAME_DESIGN §7.1). 첫 두 블록(도시락 줍기)은 시작 프로그램으로 놓여 있다(잠금 없음) |
| 가르치는 개념 | 종합 응용(줍기·점프·스위치·전달) — 선택 종합 |
| 새 블록 | — |
| 학습 목표 · level | `obj_jump`, `obj_interact`, `obj_pathfinding`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait`, `interact` |
| 보드 | 7×6 (높이 있음), 카메라 `iso_low` |
| 시작 | [0, 5], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `deliver` package → `npc_lumi` ∧ `collect_all` gem |
| par | 블록 **12** · 명령 **14** → ★★★ 블록 ≤ 12 ∧ 명령 ≤ 14 / ★★ 블록 ≤ 14 / ★ 성공 |
| 성공 말풍선 | "섬 한 바퀴 완주! 이제 어떤 길도 찾겠어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456    높이
z=0  ____N__    0000000
z=1  ____c__    0000000
z=2  ____=__    0000000
z=3  p.*.s__    0121000
z=4  c______    0000000
z=5  ^______    0000000
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `pkg_1` | `package` | [0, 3] | — |
| `gem_1` | `gem` | [2, 3] | — |
| `sw_1` | `switch` | [4, 3] | links=["br_1"] |
| `br_1` | `bridge` | [4, 2] | state=retracted, orientation="NS" |
| `npc_lumi` | `npc` | [4, 0] | npc_id="adventure_island.npc_lumi", accepts=["package"], line_key="adventure_island.npc.npc_lumi.board_line" |
| `coin_1` | `coin` | [0, 4] | — |
| `coin_2` | `coin` | [4, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 할 일이 세 가지: 도시락, 보석, 다리. 어떤 순서가 좋을까? | 칸 [[4, 3]] 빛내기 |
| 2 | 다리 스위치는 언덕 반대편 끝에 있어. | 블록 `jump`, `interact` 빛내기 |
| 3 | 언덕 꼭대기까지(흐린 블록 5개). | 기준 해답 앞 5블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 상호작용 → 오른쪽 → 점프 → 점프 → 상호작용 → 점프 → 점프 → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 | 성공 ★3 · 블록 12 · 명령 14 | 성공 ★3 · 블록 12 · 명령 14 | ✅ |
| `fail_no_switch` | 앞으로(2) → 상호작용 → 오른쪽 → 점프 → 점프 → 상호작용 → 점프 → 점프 → 왼쪽 → 앞으로(2) → 상호작용 | 실패 `fell_void` | 실패 `fell_void` (블록 11 · 명령 11) | ✅ |
| `fail_walk_hill` | 앞으로(2) → 상호작용 → 오른쪽 → 앞으로(4) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 4 · 명령 5, 경고 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(12, 14)** (`steps` 1~9) → par와 일치.

시작 프로그램(`starter_program`): 앞으로(2) → 상호작용 (잠금 없음 — 아이가 고칠 수 있다)

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s11.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s11",
  "mission_id": "adventure_island.m05",
  "kind": "normal",
  "title_key": "adventure_island.stage.s11.title",
  "briefing_key": "adventure_island.stage.s11.briefing",
  "success_key": "adventure_island.stage.s11.success",
  "learning": {
    "objectives": [
      "adventure_island.obj_jump",
      "adventure_island.obj_interact",
      "adventure_island.obj_pathfinding",
      "adventure_island.obj_sequence"
    ],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {
    "size": [7, 6],
    "tiles": ["____.__", "____.__", "_______", ".....__", ".______", ".______"],
    "heights": ["0000000", "0000000", "0000000", "0121000", "0000000", "0000000"]
  },
  "entities": [
    {"id": "pkg_1", "type": "package", "cell": [0, 3]},
    {"id": "gem_1", "type": "gem", "cell": [2, 3]},
    {"id": "sw_1", "type": "switch", "cell": [4, 3], "params": {"links": ["br_1"]}},
    {
      "id": "br_1",
      "type": "bridge",
      "cell": [4, 2],
      "state": "retracted",
      "params": {"orientation": "NS"}
    },
    {
      "id": "npc_lumi",
      "type": "npc",
      "cell": [4, 0],
      "params": {
        "npc_id": "adventure_island.npc_lumi",
        "accepts": ["package"],
        "line_key": "adventure_island.npc.npc_lumi.board_line"
      }
    },
    {"id": "coin_1", "type": "coin", "cell": [0, 4]},
    {"id": "coin_2", "type": "coin", "cell": [4, 1]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_goals_met",
    "list": [
      {"type": "deliver", "item": "package", "to_entity_id": "npc_lumi"},
      {"type": "collect_all", "entity_type": "gem"}
    ]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"]},
  "starter_program": {
    "format": "boko.program",
    "schema_version": 1,
    "next_node_seq": 3,
    "variables": [],
    "functions": [],
    "main": [
      {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
      {"node_id": "n2", "block_id": "interact"}
    ]
  },
  "par": {"blocks": 12, "commands": 14},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s11.hint.1", "highlight_cells": [[4, 3]]},
    {
      "level": 2,
      "text_key": "adventure_island.stage.s11.hint.2",
      "highlight_blocks": ["jump", "interact"]
    },
    {"level": 3, "text_key": "adventure_island.stage.s11.hint.3", "reveal_solution_prefix": 5}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 12, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 13,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "jump"},
          {"node_id": "n5", "block_id": "jump"},
          {"node_id": "n6", "block_id": "interact"},
          {"node_id": "n7", "block_id": "jump"},
          {"node_id": "n8", "block_id": "jump"},
          {"node_id": "n9", "block_id": "interact"},
          {"node_id": "n10", "block_id": "turn_left"},
          {"node_id": "n11", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n12", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_no_switch",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 12,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "jump"},
          {"node_id": "n5", "block_id": "jump"},
          {"node_id": "n6", "block_id": "interact"},
          {"node_id": "n7", "block_id": "jump"},
          {"node_id": "n8", "block_id": "jump"},
          {"node_id": "n9", "block_id": "turn_left"},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n11", "block_id": "interact"}
        ]
      },
      "note": "스위치를 안 켜고 다리 자리로"
    },
    {
      "solution_id": "fail_walk_hill",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": "언덕을 걸어서 오르려 함 — 콩 경고 4번"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_low", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.12 `adventure_island.s12` 보물섬 대모험 / Treasure Island Quest — **도전(L5)**

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m05` · 루미 |
| 미션 이야기 | 루미의 마지막 지도: "보석 3개, 블록은 15개까지만! 할 수 있겠어?" |
| 가르치는 개념 | 최적화된 명령 작성(L5) · 경로 순서 정하기 |
| 새 블록 | —(도전) |
| 학습 목표 · level | `obj_challenge`, `obj_pathfinding` · L5 · concepts ['sequencing', 'problem_solving'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait`, `interact` · **max_blocks 15** |
| 보드 | 6×6, 카메라 `iso_default` |
| 시작 | [0, 5], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [5, 0] |
| par | 블록 **13** · 명령 **23** → ★★★ 블록 ≤ 13 ∧ 명령 ≤ 23 / ★★ 블록 ≤ 15 / ★ 성공 |
| 성공 말풍선 | "보물섬 정복! 루미가 너를 '길잡이 대장'이라고 불러." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  ...o..
z=1  .#.*~.
z=2  ....o*
z=3  .~~c#c
z=4  .....*
z=5  ^.....
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [3, 1] | — |
| `gem_2` | `gem` | [5, 2] | — |
| `gem_3` | `gem` | [5, 4] | — |
| `rock_1` | `obstacle` | [3, 0] | variant="rock" |
| `rock_2` | `obstacle` | [4, 2] | variant="rock" |
| `coin_1` | `coin` | [3, 3] | — |
| `coin_2` | `coin` | [5, 3] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 어느 보석부터 주우면 덜 돌아갈까? 가장 먼 것부터는 어때? | 칸 [[3, 1]] 빛내기 |
| 2 | 막다른 곳에서는 '뒤로 가기'가 돌아서기보다 짧아. | 블록 `move_backward` 빛내기 |
| 3 | 처음 네 블록(흐린 블록). | 기준 해답 앞 4블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(4) → 상호작용 → 뒤로(3) → 오른쪽 → 앞으로(2) → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 → 앞으로(2) | 성공 ★3 · 블록 13 · 명령 23 | 성공 ★3 · 블록 13 · 명령 23 | ✅ |
| `turn_around` | 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(4) → 상호작용 → 오른쪽 → 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 → 앞으로(2) | 성공 ★2 · 블록 15 · 명령 25 | 성공 ★2 · 블록 15 · 명령 25 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(13, 23)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s12.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s12",
  "mission_id": "adventure_island.m05",
  "kind": "challenge",
  "title_key": "adventure_island.stage.s12.title",
  "briefing_key": "adventure_island.stage.s12.briefing",
  "success_key": "adventure_island.stage.s12.success",
  "learning": {
    "objectives": ["adventure_island.obj_challenge", "adventure_island.obj_pathfinding"],
    "concepts": ["sequencing", "problem_solving"],
    "level": 5
  },
  "board": {"size": [6, 6], "tiles": ["......", ".#..~.", "......", ".~~.#.", "......", "......"]},
  "entities": [
    {"id": "gem_1", "type": "gem", "cell": [3, 1]},
    {"id": "gem_2", "type": "gem", "cell": [5, 2]},
    {"id": "gem_3", "type": "gem", "cell": [5, 4]},
    {"id": "rock_1", "type": "obstacle", "cell": [3, 0], "params": {"variant": "rock"}},
    {"id": "rock_2", "type": "obstacle", "cell": [4, 2], "params": {"variant": "rock"}},
    {"id": "coin_1", "type": "coin", "cell": [3, 3]},
    {"id": "coin_2", "type": "coin", "cell": [5, 3]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 0]}]
  },
  "palette": {
    "blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"],
    "max_blocks": 15
  },
  "starter_program": null,
  "par": {"blocks": 13, "commands": 23},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s12.hint.1", "highlight_cells": [[3, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s12.hint.2", "highlight_blocks": ["move_backward"]},
    {"level": 3, "text_key": "adventure_island.stage.s12.hint.3", "reveal_solution_prefix": 4}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 13, "commands_executed": 23},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "turn_right"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "move_backward", "params": {"steps": 3}},
          {"node_id": "n7", "block_id": "turn_right"},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n9", "block_id": "interact"},
          {"node_id": "n10", "block_id": "turn_left"},
          {"node_id": "n11", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n12", "block_id": "interact"},
          {"node_id": "n13", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "가장 먼 보석부터 — 가운데 길로 올라갔다 뒷걸음"
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 15, "commands_executed": 25},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 16,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "turn_right"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "turn_right"},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n9", "block_id": "turn_left"},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n11", "block_id": "interact"},
          {"node_id": "n12", "block_id": "turn_left"},
          {"node_id": "n13", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n14", "block_id": "interact"},
          {"node_id": "n15", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "뒷걸음 대신 돌아서면 2별(max_blocks 딱 맞음)"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 69},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null,
  "rewards": {"first_clear": {"coins": 30, "xp": 50, "items": []}, "per_new_star": {"coins": 10, "xp": 10}}
}
```
</details>
