# 월드 모듈 예제 — `sky_garden`(정상) + 잘못된 예 3개

| 항목 | 내용 |
|---|---|
| 목적 | 모듈 작성자·향후 BoKo Creator SDK 사용자가 그대로 복사해 시작할 수 있는 **정상 예제 모듈 하나**와, 검증기가 무엇을 왜 거부하는지 보여 주는 **잘못된 예 3개** |
| 스키마 정본 | `docs/architecture/DATA_MODEL.md` **v0.3** §3(로케일)·§5(프로그램)·§7(스테이지)·§8(월드)·§9(manifest), 표현 값 목록 `presets.json`(§7.12) |
| 규칙·오류 코드 | `docs/module-system/MODULE_SYSTEM.md` §2(디렉터리)·§3.4(코드 표) |
| 대조 결과 | `MODULE_SYSTEM.md` §13.3 (스크립트 대조 + Godot 4.7.2 실측, 수정 라운드 1에서 DATA_MODEL v0.3 기준 재대조 RC-1~3 — 예제 파일 변경 없이 PASS) |
| 라이선스 | 예제 데이터·문장·썸네일은 BoKo 팀이 만든 것이며 `CC0-1.0`(manifest `license`). 썸네일은 스크립트로 만든 단색 그라데이션 그림 |

> `docs/`에는 `.gdignore`가 있어 Godot가 이 폴더를 가져오지 않는다. 엔진에서 쓰려면 `modules/`로 복사한다(MODULE_SYSTEM §10.1). 모듈 테스트용 사본은 `tests/fixtures/modules/rehearsal/sky_garden/`이며 이 폴더와 바이트 단위로 같아야 한다(MT-163).

## 1. `sky_garden/` — 가상의 5번째 월드 "하늘 정원"

```text
sky_garden/
├── manifest.json          # boko.manifest — module_id, 버전, 썸네일, 허브 씬, stage_list(2), ko/en
├── world.json             # boko.world — map.order 5, 잠금: adventure_island 완료, NPC 포피, 미션 1, 학습 목표 1
├── stages/s01.json        # "씨앗 줍기": 5×3 보드, 보석 1개(씨앗), 목표 = 도착 + 모두 줍기, par 3블록
├── stages/s02.json        # "소포 배달": 소포를 주워 NPC 포피에게 전달, par 4블록
├── scenes/hub.tscn        # 허브 씬: Node3D + 바닥 + Marker3D 3개(PlayerSpawn·NpcPoppy·MissionBoard). 스크립트 없음
├── assets/ui/thumbnail.png  # 512×288
└── locales/ko.json, en.json # 키 24개씩, 두 로케일 키 집합 동일
```

- 쓰는 메커닉: 타일 `ground`·`water`·`goal`, 엔티티 `gem`·`package`·`npc`(BRIEF §5). 쓰는 블록: `move_forward`·`turn_left`·`turn_right`·`interact`(BRIEF §4, L1).
- 스테이지마다 기준 해답 2개: 3별 해답(`par`)과 **실패를 기대하는** 해답(`forgot_seed`·`bump_npc`, `expect.failure_code = goals_not_met`) — 실패 원인 설명도 자동 테스트하기 위해서다(DATA_MODEL §7.9).
- 잠금 해제가 다른 월드(`adventure_island`)를 가리키지만 `dependencies`는 비어 있다 — 진행 조건은 의존성이 아니다(DATA_MODEL §8.4). 이 모듈만 따로 검증하면 `REF_UNLOCK_TARGET_MISSING` **경고**가 하나 나오는 것이 정상이다.
- 기준 해답의 실행 결과(성공·별·블록 수·명령 수)는 R1 검토 스크립트의 **독립 L1 시뮬레이터**(Python — 게임 엔진이 아님, `docs/_shared/review/r1/check_schema.py`)로 4개 모두 기대대로임을 확인했다. **게임 엔진으로는 아직 실행하지 않았다** — Phase 3 실행 엔진(`HeadlessRunner`)이 생긴 뒤 `validate_modules.gd --profile full`로 확인한다.
- 쓰는 표현 값: `presentation.camera_preset: iso_default`(`board_camera`), 허브 `follow_default`(`hub_camera`), `theme.tile_style: grass`, `map.map_anchor: null`(자동 배치) — 모두 `presets.json` 목록 안(DATA_MODEL §7.12). 구름 발판(`timed_platform`)·튜토리얼은 쓰지 않는다.

## 2. 잘못된 예 — `sky_garden`에서 해당 파일만 바꾼 것(덮어쓰기)

각 폴더의 파일을 `sky_garden/`의 같은 경로에 덮어쓴 모듈이라고 보고 검사한다.

### `invalid/01_manifest_lexical/manifest.json` — Godot는 통과시키는 manifest

| 무엇이 틀렸나 | 왜 문제인가 | 기대 코드 | 단계 |
|---|---|---|---|
| `"module_version"` 키가 두 번(`0.1.0`, 뒤에 `0.2.0`) | Godot `JSON`은 오류 없이 **뒤 값 `0.2.0`을 조용히 쓴다**(실측). 작성자는 0.1.0이라 믿는다 | `JSON_DUPLICATE_KEY` | B*(디버그·external 부팅) · CI |
| `stage_list` 끝 쉼표 `"…s02",]` | Godot는 받아 주지만 다른 JSON 도구·SDK가 거부(R-2) | `JSON_TRAILING_COMMA` | B* · CI |
| `"minimum_core_version": "0.1"` | SemVer는 `MAJOR.MINOR.PATCH` 세 마디(DATA_MODEL §1.3) | `VERSION_BAD_SEMVER` | B |
| `entry_scene` 없음 | 원문 §7 manifest 필수 11필드 중 하나 | `MANIFEST_MISSING_FIELD`(`$.entry_scene`) | B |

### `invalid/02_stage_rules/stages/s01.json` — 규칙에 안 맞는 스테이지

| 무엇이 틀렸나 | 왜 문제인가 | 기대 코드 | 단계 |
|---|---|---|---|
| 엔티티 `"type": "lava"` | 메커닉은 Core만 정의한다(D-008, BRIEF §5에 `lava` 없음) | `STAGE_UNKNOWN_MECHANIC` | B |
| 보석이 `[7, 1]` — 보드는 5×3 | 보드 밖 칸 | `STAGE_CELL_OUT_OF_BOARD` (+ 연쇄: 보드에 보석이 없어 `collect_all` 목표가 성립 안 함 → `STAGE_GOAL_INVALID`) | B |
| `"par": { "blocks": 2.5 }` | `par.blocks`는 정수(DATA_MODEL §1.3·§7.7) | `STAGE_NOT_INTEGER` | B |
| 팔레트에 `teleport` | BRIEF §4 블록 목록에 없음 | `STAGE_PALETTE_INVALID` | B |
| 힌트 레벨 1, 3 (2가 없음) | 1부터 빈틈없이(§7.8) | `STAGE_HINTS_INVALID` | B |
| 기준 해답이 `stars: 2`만 기대 | 3별 기대 해답이 최소 1개 있어야 3별이 가능함을 증명한다(§7.9) | `STAGE_NO_THREE_STAR_SOLUTION` | B |
| 해답 `swim`은 북쪽 물로 걸어 들어가는데 `success: true`를 기대 | 실제로는 `fell_water` 실패 | `STAGE_SOLUTION_FAILED` | CI(FULL) — R1 독립 시뮬레이터로는 `fell_water` 확인, **게임 엔진 실측은 아직**(Phase 3) |

### `invalid/03_locale_and_hooks/` — 월드·번역 참조 오류 (`world.json`, `locales/en.json`)

| 무엇이 틀렸나 | 왜 문제인가 | 기대 코드 | 단계 |
|---|---|---|---|
| `"world_id": "skygarden"` | `world_id` = `module_id`(DATA_MODEL §8) | `WORLD_ID_MISMATCH` | B |
| `hub.intro_cutscene: "garden_intro"`인데 manifest `scripts`가 비어 있음 | 선언되지 않은 Optional Script를 가리킴(S-7) | `REF_UNKNOWN_SCRIPT_ID` | B |
| `en.json`에 `core.ui.run` 키 | 모듈이 Core 문구를 덮으려 함 | `LOC_FOREIGN_KEY` | B |
| `en.json`에 `sky_garden.stage.s02.hint.3` 없음 | 영어 화면에 키 문자열이 그대로 보인다(A1 실측) | `LOC_MISSING_KEY`, `LOC_KEY_SET_MISMATCH` | B |
| `"You found {0} seed!"` | 숫자 자리표시자 금지(DATA_MODEL §3.1) | `LOC_BAD_PLACEHOLDER` | B |
| 설명에 `https://example.com/sky` | 게임 안 외부 링크 금지(D-023, R-8) — builtin은 경고, external은 오류 | `LOC_URL_IN_TEXT` | B*(external) · CI |

## 3. 검증하는 법

- 지금(Phase 0): 스크래치 대조 스크립트 `check_examples.py`(DATA_MODEL 필드 표를 직접 읽어 필수 필드·타입을 대조하고, ID·어휘·참조·로케일 규칙을 검사) + Godot 4.7.2에서 씬 로드·JSON 파싱 실측. 결과는 MODULE_SYSTEM §13.3.
- Phase 1 이후(검증 CLI가 생기면): 
  ```bash
  godot --headless --path . --script res://tools/module_validator/validate_modules.gd -- \
        --source raw --module res://docs/module-system/examples/sky_garden
  ```
  (`--source raw` = FileAccess 기반 읽기 — 가져오기 되지 않은 `docs/` 트리용. MODULE_SYSTEM §9.2)
