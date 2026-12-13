# Phase 6 메모 — P6-T 단계 1a (시험 준비·도구: 저장 견본 · 바람방울 견본 모듈 · kill_harness "플레이 중" 모드 · 창 게이트 모니터 사전 검사 · "없음 단언" 표) (작업자 메모, 정본 아님)

> 지시: Queen → P6-T(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` §1·§2·§3.1 · `PHASE4_STEP2_BRIEF.md` §2·§3(P4 → P6) · `PHASE6_NOTES_S.md`(7.4 · 8절) ·
> `PHASE6_SURVEY_TESTS.md`(C-2 · C-3 · E-4 · E-5 · Q-PA-7 · Q-PA-9) · `PHASE6_PLAN.md` 부록 A · DATA_MODEL v0.7.15 §8.2.2 HubCollectible · §11 Core 카탈로그 꼴 · §12.3 "P6 새 선택 필드" ·
> MODULE_SYSTEM v0.7.18 3.4.11절 끝 표 · 12.3절 MT-046·048·054·055·153 · TEST_PLAN v0.7.23 IT-SL-08 · IT-SL-14 · SCN-06.
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 계획 ID 배정 없음(IT-SL-07 · 08 · SCN-06은 단계 3).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `2103862`, 깨끗한 트리. `--import` 종료 0. 기존 `kill_harness.sh ending` 한 번 = `RESULT: PASS mode=ending checks=12 failed=0`(26 s) |
| 1. 저장 견본 2 | 완료 | 2절 |
| 2. 바람방울 견본 모듈 | 완료 | 3절 |
| 3. 견본 확인 시험(제품 코드로 읽기) | 완료 | 4절 — 5 testcase 통과, 일부러 깨뜨린 4경우 모두 잡음 |
| 4. `kill_harness.sh` "플레이 중" 모드 | 대기 | 5절 |
| 5. `run_windowed_gate.sh` 모니터 사전 검사 · W1 한도 문구 | 대기 | 6절 |
| 6. C-3 "없음 단언" 표 | 대기 | 7절 |
| 7. 마지막 CI | 대기 | 9절 |

## 2. 저장 견본 (`tests/fixtures/saves/v1/`)

두 파일 모두 **제품 직렬화로 만들었다**: 입력 사전 → `SaveData.from_dict` → `to_dict` → `JSON.stringify(d, "  ")`(= `SaveManager._write_primary`가 디스크에 쓰는 꼴 — 키 정렬 · 두 칸 들여쓰기 · 끝 줄바꿈 없음).
만든 스크립트는 `build/scratch/T/gen/`(git 무시)에 두었다 — 손으로 고치지 않는다(바이트 왕복 시험이 잡는다).

| 파일 | 무엇 | 근거 |
|---|---|---|
| `p6_optional_fields.json` | **0.3.0 빌드가 쓴 v1 저장**(`core_version` 0.3.0, `schema_version` 1). 바탕 = `p4_w1_through_s10.json`(W1 s01~s10 ★3) + 새 선택 키 셋: `progress.worlds.adventure_island.hub_collectibles` 2개 · `progress.worlds.robo_factory.hub_collectibles` 1개 · `stats.hub_collectibles_total` 3(= 두 목록 길이 합) · `stats.play_time_sec` 3600. 지갑 315(300 + 바람방울 3 × 5). 그 밖: `stats.runs_total` 12 · s11 초안(기준 해답 앞 3블록 — kill_harness "플레이 중" 모드의 시작 저장) · `last_location` W1 `NpcLumi` | DATA_MODEL §12.3 "P6 새 선택 필드" · `PHASE6_NOTES_S.md` 7.4 꼴 · R-5 "왕복 바이트 보존 시험"(M-6) |
| `p6_old_level_reward_items.json` | **0.2.x 빌드가 쓴 옛 저장** — 꾸미기는 레벨 보상 id만(`core.cos_acc_flag` Lv 5 · `core.cos_acc_lantern` Lv 10, 정의 없이 지급 기록 — Queen D-076 Q-S7). `xp_total` 760(Lv 10). 장착 0 | 꾸미기 id는 손으로 고르지 않고 `core/data/progression/xp_levels.json`에서 `xp_required ≤ 760`인 레벨의 `reward.items`를 모아 넣었다(시험이 같은 규칙으로 다시 셈) |

- 바람방울 id(`adventure_island.bell_01` 등)는 가정 값이다 — 실제 id는 P6-C가 정한다. 저장은 등록되지 않은 id도 보존하므로(DATA_MODEL §12.3 보존 규칙) 견본으로는 충분하다.
- 두 파일은 SD-T11(`test_all_fixture_versions_migrate`)이 `v*/` 아래를 열거해 자동으로 줍는다.

## 3. 바람방울 견본 모듈 (`tests/fixtures/modules/p6_bells/sample_bells/` — `modules/` 밖)

- 바탕 = 리허설 견본 `rehearsal/sky_garden`(MT-002에서 FULL 통과하는 꼴) — id만 `sample_bells`로, 스테이지 1개(s01 — 기준 해답 2), NPC 1(`NpcRin`), 미션 1, 로캘 ko·en, 썸네일 512×288(같은 그림 복사 + 새 `.import`).
- `world.json` `hub.collectibles` 8개(콘텐츠 규칙 GAME_DESIGN §7.9 — 검증 상한 16 안), 모두 `coins` 5(§7.4):

| id | `marker`(허브 씬 루트에서 본 경로) | 비고 |
|---|---|---|
| `sample_bells.bell_01`~`04` | `Bell01`~`Bell04` | 최상위 마커(W2 `Bell01` 꼴) |
| `sample_bells.bell_05` · `06` | `WindBellSpots/B1` · `WindBellSpots/B2` | 묶음 아래(W3 꼴) |
| `sample_bells.bell_07` | `WindBellSpots/B3` | `visible_when` = `stage_completed sample_bells.s01`(W3 안개 · W1 m03 섬 꼴) |
| `sample_bells.bell_08` | `Grove/Spots/B1` | 3마디 경로 · 같은 이름 `B1`이 다른 경로(MT-048 "문제 0" 경우) |

- 허브 씬 `scenes/hub.tscn`: 스크립트 없음 · 허용 노드만(`Node3D`·`Marker3D`·`StaticBody3D`·`CollisionShape3D`·`MeshInstance3D`) · 16×16 m 충돌 바닥(걸어서 줍는 시험용 — 바람방울은 바닥 위 0.6 m, 모두 걸어서 닿는 자리) · `PlayerSpawn` · `NpcRin` · `MissionBoard` · `RecoveryPoints/Landing` · `FallLimit`.
- 해금 = `{"mode":"all","requires":[]}`(처음부터 열림 — IT-SL-14가 바로 들어간다) · 지도 순서 6(리허설 sky_garden 5 다음).
- `TestModuleRoots`에 `P6_BELLS_ROOT` · `SAMPLE_BELLS` 상수(`tests/support/test_module_roots.gd`) — 실제 모듈과 id가 겹치지 않아 `filter()`가 빼지 않는다.
- MT 바람방울 경우(P6-PR)는 이 견본을 `ModuleFixturePatcher.load_base`로 메모리에 올려 패치하면 된다(MT-046 `WindBellSpots/B9` 없는 경로 · MT-054 접두 `robo_factory.` · MT-055 같은 id/마커 · `coins -1` · 17개 · 소문자 마디 · MT-153 다른 모듈 스테이지 `visible_when`). 마커 노드 타입 잘못(MT-048)은 이 씬에 넣지 않았다 — 허용 노드는 `AnimationPlayer` 말고 모두 Node3D 계열이고, 일반 `Node`는 `SECURITY_SCENE_FORBIDDEN_TYPE`이 먼저 걸리므로 패치 쪽이 고를 일.

## 4. 견본 확인 시험 — `tests/unit/support/test_p6_fixtures.gd`(새 폴더, 계획 ID 없음 · 5 testcase)

| 시험 | 제품 코드로 본 것 |
|---|---|
| `test_p6_optional_fields_fixture_is_read_and_kept` | `SaveData.from_dict` ok · 경고 0 · `validate()` 0 · v1 · 새 키 값 · `hub_collectibles_total` = 월드 목록 길이 합 · **바이트 왕복**(`JSON.stringify(to_dict(), "  ")` == 파일 바이트) · `SaveManager`(+`InMemorySaveStorage`·`FakeClock`) `load_or_create` = `loaded`(마이그레이션 0 · 오류 0 · 읽기 전용 아님) → `save_now` → 쓴 문서 == 견본(`updated_at`·`core_version` 제외) · `ProgressView` 질의 |
| `test_old_level_reward_items_fixture_matches_xp_levels` | 같은 읽기 + `XpTable.level_for(760)` = 10 → Lv 1~10 `reward.items` = 견본 꾸미기 목록(순서까지) · 장착 0 · 새 키 없음 · 없는 선택 필드 = 기본값 0 |
| `test_bell_sample_module_validates_full_with_product_validator` | MT-002와 같은 조립(`GodotModuleProbe` F1·F2 · `StageSolutionChecker` F3 · Core 카탈로그 · `FileAssetStats`) → `loaded` · 오류 0 · 풀린 스테이지 = `stage_list` · 허용 경고 = `WORLD_UNKNOWN_FIELD $.hub.collectibles` 하나(아래) · 제품 프로브 `SceneInspection.node_paths`에 8개 마커 경로가 모두 있고 타입이 Node3D 계열 |
| `test_bell_sample_module_collectibles_follow_the_contract` | 원소 꼴(DATA_MODEL §8.2.2 — 지금 제품 검증기가 안 보므로 시험이 정본 규칙으로 셈): 키 4종만 · 접두 = module_id · id·마커 유일 · 경로 정규식(1~4마디) · `coins` 정수 0~100 · `visible_when` 대상 = 자기 stage_list · 같은 이름 `B1` 둘 · 깊이 1·2·3 |
| `test_bell_sample_module_boots_next_to_real_modules` | `TestModuleRoots.filter([res://modules, P6_BELLS_ROOT])` → `ModuleService` BOOT → 견본 `loaded` · 출시 4월드 `loaded` · 월드 수 = 열거 · 지도 순서 맨 뒤 = `sample_bells` |

- **지금 제품 FULL 결과(실측)**: `status=loaded errors=false solved=[sample_bells.s01] issues=["warning WORLD_UNKNOWN_FIELD $.hub.collectibles unknown field \"collectibles\" ignored"]` — Core 0.2.2는 이 필드를 모른다(MODULE_SYSTEM 3.4.11절 끝 표 마지막 줄 R-5 그대로). P6-PR가 읽기·검증을 넣으면 이 경고가 사라지고 시험은 그대로 통과해야 한다(허용 = "이 경고 하나 또는 없음"). PR 뒤에 바람방울 오류가 생기면 이 시험이 잡는다.
- **판별력 확인**(일부러 깨뜨림 → 되돌림): 마커 경로 `Grove/Spots/B9` → FULL 시험 "marker path … not in hub scene" + 꼴 시험(같은 이름 B1 1개) 실패 · `p6_optional_fields.json` 끝에 줄바꿈 1바이트 → "product serialization differs" · 옛 저장 `core.cos_acc_lantern` → `core.cos_acc_kite` → 레벨 보상 대조 실패. 실행 결과 `5 test cases | 0 errors | 5 failures`(바닥 부팅 시험만 통과 — 그 시험은 이 변형과 무관), 되돌린 뒤 `5 | 0 | 0`.
- 실행: `tools/ci/run_tests.sh --report-dir res://build/scratch/T/gd1 --timeout 600 --add res://tests/unit/support` → `5 test cases | 0 errors | 0 failures`(0.26 s).

## 8. 정본과 다르게 한 곳 · 내가 정한 것 (N-T)

| # | 무엇 | 왜 |
|---|---|---|
| N-T-01 | 견본 확인 시험을 **새 폴더 `tests/unit/support/`**에 둠 | 소유 경로(`tests/support/**`)는 CI가 시험 폴더로 돌지 않는다(`run_tests.sh` 기본 = unit·integration·module·scenario·performance). Queen 지시문의 예시 자리 그대로 — 다른 작업자 소유와 겹치지 않음 |
| N-T-02 | 견본 모듈 `minimum_core_version` = **0.2.0**(정본 "바람방울 쓰는 모듈 = 0.3.0"보다 낮게) | 0.3.0이면 지금 Core 0.2.2가 `VERSION_CORE_TOO_OLD`로 거부 → I0가 버전을 올리기 전(1b P6-EX IT-SL-14)에는 못 쓴다. 0.3.0 규칙(MODULE_SYSTEM §10.3 "Phase 6" 줄)은 출시 모듈 몫이고 이 견본은 `modules/` 밖 시험 입력. 0.3.0 뒤에도 0.2.0 ≤ 0.3.0이라 그대로 읽힌다 |
| N-T-03 | `p6_optional_fields.json`의 `core_version` = "0.3.0", 바람방울 id = 가정 값(`adventure_island.bell_01` 등) | R-5 장면("0.2.x가 0.3.0 저장을 연다")을 그대로. 저장은 등록 안 된 id도 보존(§12.3)하므로 실제 id(P6-C)와 달라도 된다 |
