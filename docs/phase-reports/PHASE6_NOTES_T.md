# Phase 6 메모 — P6-T 단계 1a (시험 준비·도구: 저장 견본 · 바람방울 견본 모듈 · kill_harness "플레이 중" 모드 · 창 게이트 모니터 사전 검사 · "없음 단언" 표) · 단계 3 (게이트 시험 SCN-06 · IT-SL-07 · IT-SL-08 — 11절~) (작업자 메모, 정본 아님)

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
| 4. `kill_harness.sh` "플레이 중" 모드 | 완료 | 5절 — `mid` checks 40 failed 0 · `ending` 그대로 PASS 12 |
| 5. `run_windowed_gate.sh` 모니터 사전 검사 · W1 한도 문구 | 완료 | 6절 — 분기 7개 + 이 기계 실제 READY |
| 6. C-3 "없음 단언" 표 | 완료 | 7절 |
| 7. 마지막 CI | 완료 | 10절 — `nngr` 예상한 FAIL 3(R1·R3·PR1) · required failed 0 · testcase 1,670 실패 0 |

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

## 5. `kill_harness.sh` "플레이 중" 모드 (IT-SL-08 입력 — `ending` 모드 그대로)

- 새 모드 `hub` · `draft` · `run` · `mid`(= 세 갈래 차례로). 인수 `--seed <저장 JSON>`(기본 `tests/fixtures/saves/v1/p6_optional_fields.json`). 폴더 = `<home>/<지점>/{killed,control,finish}` · 로그 `<out>/<지점>/{a,b,c,f}.log` + `snapshot.json`(A가 남긴 파일).
- **죽이는 지점은 로그 줄로 정한다**(시간 추정 아님):

| 지점 | A 실행 | 죽이는 때 | "마지막 확정 상태" 판정(`<지점>.a_committed_point`) |
|---|---|---|---|
| `hub` | `--start=hub` | 허브 디바운스 저장 줄(`saved` reason `debounce` — 들어온 뒤 30 s) + 0.5 s | 이번 실행이 썼다(`updated_at` > 시작 저장) · `last_location` = W1 허브(stage_id 없음) |
| `draft` | `--start=stage:adventure_island.s11`(시작 저장의 s11 초안이 열림) | 퍼즐 화면 디바운스 저장 줄 + 0.5 s | 이번 실행이 썼다 · `last_location.stage_id` = s11 · 초안 = 시작 저장 초안 |
| `run` | 같은 퍼즐 + `--dev-solve` | 실행 단추 줄(`boot` "dev solve") + 1.0 s(실측 s11 실행 6.4 s) | 실행 시작 뒤 저장 줄 0 · 파일 = 시작 저장 그대로 · s11 미완료 |

- 지점마다 판정 13~14개: `a_reached_point` · `a_killed_mid_play`(종료·화면 바뀜·성공 줄 없음) · `a_save_intact`(온전한 boko.save JSON) · `a_committed_point` · `p6_keys_kept`(바람방울 목록 · 합계 · `play_time_sec` 줄지 않음) · B(같은 HOME, 잠금이 오래될 때까지 `--stale-wait` 뒤 `--save-probe --auto-quit=2`) `b_exit` · `b_loaded`(status loaded — 복구·새로 만듦 아님) · `b_rewrote_loaded_state` · `no_corruption`(corrupt 보관 0 · tmp 0) · `b_no_error` · `b_kept_committed`(스테이지·미션·월드·초안·last_location·바람방울 합계 = A가 남긴 파일) · 대조 C(A가 남긴 바이트를 새 HOME에서 같은 다시 실행) `c_control_relaunch` · `relaunch_same_as_clean`(B 뒤 문서 = C 뒤 문서, `updated_at`·업적 시각·`play_time_sec` 제외) · run만 대조 F(새 HOME · 같은 시작 저장 · `--dev-solve=quit`) `f_run_would_finish`(= 죽인 것이 끝까지 가면 성공을 쓰는 실제 실행이었다).
- **실행 결과(실측)**: `kill_harness.sh mid --home build/scratch/T/kh_run/home --out build/scratch/T/kh_run/out` → `KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0`(140 s). `ending` 다시 한 번 → `PASS mode=ending checks=12 failed=0`(바뀐 것은 인수 해석 줄뿐).
- **판별력 확인**: 복사본에서 run의 죽이는 때를 9 s로(성공 저장 뒤) → `run.a_killed_mid_play FAIL` · `run.a_committed_point FAIL`(초안이 기준 해답 · last_location s11) → `RESULT: FAIL checks=14 failed=2`. 복사본은 지움.
- 미리 확인한 사실(probe): 시작 저장으로 `--start=stage:adventure_island.s11`이 열린다(미션 `{}`여도 — 개발 시작 경로) · 열 때 쓰기 없음(`dirty last_location`뿐, 디바운스 30 s 뒤 첫 쓰기) · 다시 실행(시작 인수 없음)은 메인 메뉴라 진행 칸을 바꾸지 않는다.
- **한계(정직하게)**: ① `draft` 초안 내용은 시작 저장이 준 것 — 이번 실행 안에서 "편집만 하고 실행하지 않는" 개발 인수가 없다(`--dev-solve`는 넣고 바로 실행). 퍼즐 화면이 그 초안을 다시 확정 저장했는지(디바운스 저장 줄 + `last_location.stage_id` + 초안 동일)까지 본다 → 변경 요청 CR-T-1. ② 실행 중 지점은 "실행 단추 1 s 뒤"(실측 6.4 s 실행) — 아주 느린 기계에서 1 s 안에 성공하면 `a_killed_mid_play`가 FAIL로 알린다(조용히 통과하지 않음). ③ 이 하네스는 CI에 들어 있지 않다(IT-SL-08 시험 함수 = 단계 3 T가 이 스크립트를 부른다 — IT-SL-10 `ending`과 같은 꼴).

## 6. `run_windowed_gate.sh` 주 모니터 사전 검사 · W1 한도 문구

- 순서: 화면 잠금(종료 3) → **주 모니터(종료 5)** → 깨끗한 트리(종료 4) → (새 `--preflight`면 여기서 `RESULT: READY` 종료 0) → 실행.
- 주 모니터 = `system_profiler -json SPDisplaysDataType`에서 `spdisplays_main = spdisplays_yes`인 것. 크기 = 논리 크기(`_spdisplays_resolution` = 시스템 설정 "UI Looks like", 없으면 화소 `_spdisplays_pixels`). 2560×1440 미만 → `WINDOWED_GATE RESULT: WAITING reason=display_too_small main=<W>x<H> need=2560x1440` 종료 5 · 못 읽음/주 모니터 0·2개 → `WAITING reason=display_unknown` 종료 5 · macOS 밖 → 건너뜀(P8).
- 논리 크기로 재는 까닭(N-T-04): 통과가 확인된 것은 배율 1 모니터 2560×1440뿐(D-108 2회차). Retina(배율 2)에서 화소 기준으로 W2가 통과하는지는 확인 안 됨 → 보수적으로 막는다(틀려도 2시간을 버리지 않는 쪽).
- 시험(실측, 가짜 프로필 `BOKO_DISPLAY_PROFILE_JSON` — 검사 자체 시험용 환경 변수): 주 1920×1080 → `display_too_small` 5 · Retina 1512×982 → `display_too_small` 5 · 주 2560×1440(보조 1920×1080) → `READY` 0 · 세로 1440×2560 → `display_too_small` 5 · 화소만 3840×2160 → `READY` 0 · 주 없음 → `display_unknown detail=main_displays=0` 5 · JSON 아님 → `display_unknown detail=unreadable_profile` 5. **이 기계 실제**: `WINDOWED_GATE CHECK display=2560x1440>=2560x1440(source=system_profiler)` → `READY`(종료 0) · 더러운 트리에서 `--allow-dirty` 없이 → `WAITING reason=dirty_tree` 4.
- W1 한도 문구: 머리 주석 2900 → 3000, 요약 줄은 숫자를 들고 있지 않고 `tools/ci/ci_pipeline.py` `TIMEOUTS["W1"]`을 읽어 적는다(다시 어긋나지 않게) — 요약 부분만 따로 돌려 `(W1 한도 3000 s — …)` 확인. 게이트 자체(~2시간)는 돌리지 않았다(단계 7 Queen 몫).

## 7. C-3 "없음 단언" 표 (바꾸는 것은 그 기능 작업자 — 나는 안 건드림)

HEAD(`2103862` 위) 줄 번호를 다시 확인했다. 조사 C-3 줄 번호 그대로 맞음. 같은 단언이 더 있는 곳을 덧붙였다.

| # | 파일:줄(지금) | 지금 단언 | 뒤집는 P6 일 · 바꿀 작업자(브리프 §3 소유) | 메모 |
|---|---|---|---|---|
| 1 | `tests/integration/ui/test_menu_p4.gd:158` | 메인 메뉴에 `Parent`(보호자 공간) 노드 없음 | 보호자 공간 화면 · 메인 메뉴 입구 — P6-PC | 보호자 입구 노드 이름이 `Parent`가 아니면 이 단언은 계속 통과 — 이름을 정할 때 같이 고칠 것 |
| 2 | `tests/integration/ui/test_reward_screen.gd:73`(단언 84·85) · 같은 파일 294~302(R30 대조) | 정의 없는 Core 꾸미기 `core.cos_level5_hat` 카드 안 그림 · `undrawn_rewards` = 그 id | Core 꾸미기 카탈로그(`cosmetics.json`) — P6-PR · 보상 화면 — P6-CS | **주의**: `core.cos_level5_hat`은 계획 id가 아니다(xp_levels Lv 5 보상 = `core.cos_acc_flag`). 카탈로그가 들어와도 이 단언은 "정의 없는 id는 안 그림" 대조로 계속 통과할 수 있다 → "카탈로그 id는 그려짐"은 새 단언이 필요(옛 저장 견본 `p6_old_level_reward_items.json`의 `core.cos_acc_flag`·`core.cos_acc_lantern`을 쓸 수 있음) |
| 3 | `tests/integration/ui/test_settings_p4.gd:2`(설명) · 단언 33 `contains_exactly([sound, display, language, accessibility, gameplay, info])` | 설정 탭 6 | 보호자 탭 · 쉬어 가기 등 설정 — P6-AX(설정 화면) · P6-PC | 탭이 늘면 33이 실패한다(정상 — 기대를 바꿀 일) |
| 4 | `tests/integration/explore/test_fh_hub.gd:222`(func 223 · 단언 236~239) | 먼 NPC 클릭 → 말 걸지 않음 + "가까이 가서 눌러 봐" 토스트(`core.ui.toast.hub_go_closer`) | 클릭 이동(OD-11) — P6-EX | 클릭 이동이 생기면 "걸어가서 말 걺"으로 기대가 바뀜 |
| 5 | `tests/unit/tools/test_uxh_check.gd:10`(설명) · 256 · 268 · 285 · 300 · 841 · 950 | H13 고대비 조합 = `NOT_JUDGED`(테마 서명이 고대비 끔·켬 같음) | 고대비 테마 — P6-AX · 대리 점검 — P6-D | 고대비가 테마에 닿으면 서명이 달라져 자동으로 판정 대상이 된다(256의 "같은 서명" 전제가 깨짐 → 그 시험의 기대 수정) |
| 6 | `tests/unit/tools/test_uxh_check.gd:670` | H05 업적 행 = HUMAN("업적 토스트는 P6") | 업적 토스트 — P6-CS · 판정 자동화 — P6-D | 토스트가 생기면 자동 몫으로 |

## 8. 정본과 다르게 한 곳 · 내가 정한 것 (N-T)

| # | 무엇 | 왜 |
|---|---|---|
| N-T-01 | 견본 확인 시험을 **새 폴더 `tests/unit/support/`**에 둠 | 소유 경로(`tests/support/**`)는 CI가 시험 폴더로 돌지 않는다(`run_tests.sh` 기본 = unit·integration·module·scenario·performance). Queen 지시문의 예시 자리 그대로 — 다른 작업자 소유와 겹치지 않음 |
| N-T-02 | 견본 모듈 `minimum_core_version` = **0.2.0**(정본 "바람방울 쓰는 모듈 = 0.3.0"보다 낮게) | 0.3.0이면 지금 Core 0.2.2가 `VERSION_CORE_TOO_OLD`로 거부 → I0가 버전을 올리기 전(1b P6-EX IT-SL-14)에는 못 쓴다. 0.3.0 규칙(MODULE_SYSTEM §10.3 "Phase 6" 줄)은 출시 모듈 몫이고 이 견본은 `modules/` 밖 시험 입력. 0.3.0 뒤에도 0.2.0 ≤ 0.3.0이라 그대로 읽힌다 |
| N-T-03 | `p6_optional_fields.json`의 `core_version` = "0.3.0", 바람방울 id = 가정 값(`adventure_island.bell_01` 등) | R-5 장면("0.2.x가 0.3.0 저장을 연다")을 그대로. 저장은 등록 안 된 id도 보존(§12.3)하므로 실제 id(P6-C)와 달라도 된다 |
| N-T-04 | 모니터 검사는 **논리 크기**(UI Looks like)로 잰다 · `--preflight` 옵션 · 시험용 환경 변수 `BOKO_DISPLAY_PROFILE_JSON` | 6절. `--preflight`는 2시간 실행 전 조건만 보는 길(브리프에 없는 덧붙임 — 기본 동작은 그대로). 환경 변수는 검사 자체 시험용 |
| N-T-05 | kill_harness 새 모드의 시작 저장 = `p6_optional_fields.json`(새 견본) | "플레이 중" 강제 종료에서 P6 선택 키가 지워지지 않는지(R-5)까지 같이 본다 · s11 초안이 들어 있어 draft 지점이 그 초안을 연다 |

## 변경 요청 (CR-T)

| # | 무엇 | 왜 | 제안 |
|---|---|---|---|
| CR-T-1 | 개발 인수 `--dev-edit`(퍼즐 화면이 열리면 기준 해답 블록 몇 개를 편집 연산으로 넣기만 하고 **실행하지 않음**) — `presentation/app/app.gd`(1a 소유자 없음 → I0 또는 Queen 지정) | IT-SL-08 draft 지점이 "이번 실행 안에서 편집한 초안"이 디바운스 저장되고 강제 종료 뒤 그대로 남는지를 보려면 필요. 지금은 시작 저장의 초안을 다시 확정 저장하는 것까지만 | `--dev-solve` 길(`_dev_solve`)에서 실행 단추 누르기만 빼는 갈래. 그러면 kill_harness `draft`가 `dirty draft` 줄 → 디바운스 저장 → SIGKILL로 바뀐다(단계 3 T가 하네스 수정) |
| CR-T-2 | C-3 #2 보상 화면 시험에 "카탈로그 id는 그려짐" 단언 추가(P6-CS/PR) | 지금 단언 id `core.cos_level5_hat`은 카탈로그에 없을 id라 카탈로그가 들어와도 안 뒤집힌다 — 새 동작을 아무도 안 잡을 수 있음 | `core.cos_acc_flag`(Lv 5 보상) 카드가 그려지는지 — 옛 저장 견본을 쓰면 "옛 저장의 레벨 보상이 카탈로그와 함께 나타남"(브리프 3.1 견본 목적)까지 한 번에 |

## Queen 결정 요청 (Q-T)

| # | 무엇 | 제안 |
|---|---|---|
| Q-T-1 | 견본 모듈 `minimum_core_version` 0.2.0(N-T-02)을 그대로 둘까? 0.3.0 뒤 "바람방울 쓰는 모듈 = 0.3.0" 규칙을 시험 견본에도 걸면 I0 전(1b)에는 못 쓴다 | 그대로(시험 입력, `modules/` 밖). 0.3.0 태그 뒤 단계 3에서 0.3.0으로 올릴지 다시 봄 |
| Q-T-2 | `run_windowed_gate.sh`가 Retina(배율 2) 주 모니터를 막는 것(N-T-04) | 그대로(확인된 조건만 통과). Retina에서 W2가 통과함을 한 번 확인하면 화소 기준으로 넓힌다 |

## 9. 실행한 명령과 결과 (모두 이 worktree, `BOKO_GODOT_HOME=build/scratch/T/ghome`)

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import` | 종료 0(썸네일 `.import` · 시험 `.uid` 생성) |
| 견본 생성 `build/scratch/T/gen/canon.gd`(SaveData.from_dict → to_dict → JSON.stringify) | `OK … issues=0` 두 파일 |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/T/gd1 --timeout 600 --add res://tests/unit/support` | `5 test cases | 0 errors | 0 failures` |
| 같은 명령, 견본 셋 일부러 깨뜨림(되돌림) | `5 test cases | 0 errors | 5 failures` → 되돌린 뒤 0 |
| 제품 FULL 검증 목록(scratch `full_list.gd`) | `status=loaded errors=false solved=[sample_bells.s01]` · 경고 `WORLD_UNKNOWN_FIELD $.hub.collectibles` 하나 |
| `tests/integration/save/kill_harness.sh mid …` | `PASS mode=mid checks=40 failed=0`(140 s) |
| `kill_harness.sh ending …`(회귀) | `PASS mode=ending checks=12 failed=0` |
| kill_harness 복사본(run 죽이는 때 9 s) | `FAIL mode=run checks=14 failed=2`(기대한 실패) |
| `run_windowed_gate.sh --allow-dirty --preflight --phase 6`(가짜 프로필 7 + 실제) | 6절 표 그대로 · 실제 `READY` |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `checks=192 passed=192 findings=0` |
| `python3 docs/_shared/review/r2/run_all.py` | 종료 0(다시 쓴 `req_coverage.json`은 되돌림 — Queen 소유) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/T/planned.json` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass`(합계 그대로) |

Mock(대역): `InMemorySaveStorage` · `FakeClock` · `MemoryLogSink`(견본 확인 시험 ①②의 저장 길 — 제품 `FileSaveStorage` 쓰기는 kill_harness가 실제 프로세스로 본다). 나머지는 모두 제품 코드.

## 10. 마지막 CI

- 깨끗한 커밋 트리 `e78b41a`에서 `tools/ci/run_ci.sh --phase 6` 한 번 → run `20261213T013755Z-e78b41a-nngr`, 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3`(R1 · R3 · PR1 — 모두 브리프 §2가 예상한 것). C6 2,344 s.
- ① `required_tests.json`: `REQUIRED_TESTS RESULT: FAIL phase=6 required=663 missing=9 failed=0` — missing = 다른 작업자 새 ID(ES-T15 · IT-LO-09 · IT-SL-13 · IT-SL-14 · RW-T19 · RW-T20) + 단계 3 ID(IT-SL-07 · IT-SL-08 · SCN-06) · not_executed 9 = 창 모드 ID(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09) · **failed 0**. PR1 `not_run`.
- ② 그 밖 판정 모두 pass: V1~V12 · CU1(merges=4) · PI · L1 · T1(brand·i18n·scene_perf·asset) · M1~M7(M3 경고 1 = 기존 `space_adventure` s01 `STAGE_PALETTE_INCONSISTENT` — 내 것 아님) · S1(44/44) · R2 · R4 `planned_total=664` · R5 · G1(`dirty=False`).
- ③ testcase **1,670**(= 기존 1,665 + 내 5) · `0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`. 새 견본 2개도 SD-T11(`test_all_fixture_versions_migrate`)이 자동으로 주워 통과.
- 이 절은 CI 뒤에 적어 커밋했다(문서만 — 시험 대상 코드·견본은 CI 커밋 `e78b41a` 그대로).

---

# 단계 3 — 게이트 시험 SCN-06 · IT-SL-07 · IT-SL-08 · Q-T-1 (2026-12-13)

> 지시: Queen → P6-T(단계 3). 읽은 것: `PHASE6_STEP3_BRIEF.md` §1·§2·§4 · `PHASE4_STEP2_BRIEF.md` §2·§3(P4 → P6) · TEST_PLAN SCN-06 · IT-SL-07 · IT-SL-08 행 ·
> `PHASE6_SURVEY_TESTS.md`(B절 161·162 · E-4 · 리허설 다섯째 월드 주의) · SCN-04 · SCN-07 몸통 · `PHASE6_NOTES_I0.md`.
> 기준 커밋 `ed7cd3f`(`git merge-base --is-ancestor ed7cd3f HEAD` 참). 콘텐츠(바람방울 32 · W4 s12 다시 만들기 · 0.3.0)가 main에 들어오기 전에는 **버리는 가지**
> (git 무시 폴더의 따로 worktree, `p6-c-w1`~`w4`를 합침 — 이 가지에 병합하지 않고 push하지 않음)에 시험 파일을 복사해 돌렸다. "콘텐츠 병합 끝"(main `0288771`) 뒤 `git merge main` → 19절. 병합한 main의 `modules/` · `core/` · `presentation/`은 버리는 가지와 바이트까지 같았다(`git diff --stat` 0).

## 11. 반영표

| 브리프 §2 | 한 것 | 파일 |
|---|---|---|
| 1 SCN-06 | 새 게임 → 출시 월드 전부(44스테이지)를 한 저장으로 → 보상 · 업적(알림 + 저장) · 상점 구매 · 장착 → 허브 · 퍼즐 보코 리그 = 기준 → 실제 파일 → 다시 조립 → 7항목 + P6 선택 키 + 문서 전체 동일 | `tests/scenario/test_full_game_playthrough.gd` · 보조 `tests/scenario/full_game_support.gd` |
| 2 IT-SL-07 | 원문 §11.1 7항목을 게임 흐름으로 하나씩(표 7행) → 끝내기(메인 메뉴 「끝내기」 또는 창 닫기) → 다시 조립 → 각각 복원 · 바람방울은 걸어서 | `tests/integration/save/test_seven_items_persist.gd` · 시작 견본 `tests/fixtures/saves/v1/p6_w1_m01_m04_by_flow.json` |
| 3 IT-SL-08 | `kill_harness.sh mid`를 하위 프로세스로(IT-SL-10 꼴) — 세 지점(hub · draft(`--dev-edit` — 이번 실행 안의 편집) · run) | `tests/integration/save/test_kill_mid_session.gd` · `kill_harness.sh`(판정 고침 — 13절) |
| 4 Q-T-1 | 바람방울을 쓰는 견본 = `p6_bells/sample_bells` 하나 → `minimum_core_version` 0.3.0. 다른 견본 모듈 17개(0.1.0)는 `hub.collectibles`가 없어(grep) 그대로 — 0.3.0 규칙은 "바람방울을 쓰는 모듈"에만 걸리고, 0.1.0 ≤ 0.3.0이라 그대로 읽힌다(올릴 까닭 없이 MT 시험 입력만 바뀜). `minimum_core_version`이 없는 7개는 풀이 가능성 도구 자기 시험용 최소 manifest(`solvability/selftest` — 모듈 로더가 읽지 않음) | `tests/fixtures/modules/p6_bells/sample_bells/manifest.json` |
| 5 시간 | 16절 | — |

## 12. 시험 (ID → 파일 → 무엇을 모는가)

| ID | 파일 · 함수 | 무엇을 모는가 · 무엇을 판정하는가 |
|---|---|---|
| SCN-06 | `tests/scenario/test_full_game_playthrough.gd` `test_full_game_autoplay` | 빈 시험 루트(`user://test/scn_06/`, 실제 `FileSaveStorage`)에서 첫 실행(ko) → W1 허브 → 일시정지 「설정」 게임 탭 실행 속도 최대 → 출시 월드(`release_worlds`, `world.json` map.order 차례)마다 월드맵 「들어가기」 → **걸어서 바람방울 하나** → `world.json` 미션 차례로 NPC 앞 → 미션 패널 「시작!」 → 스테이지마다 ★3 기준 해답(편집 연산) 「실행」 → 보상 화면(그린 별 · 코인 글 · 배지 카드 = 그 평가의 `RewardGrant` 업적) → 「다음 단계」 · 「새 섬으로」 · 「섬으로」 → 월드 완료 흐름(컷신 ⏭ · W4 끝 화면). 첫 월드 뒤 HUD 👕 → 보코 상태에서 칸마다 가장 싼 상점 꾸미기 「사기」 + 월드 완료 보상 꾸미기 입기 → 미리 보기 · 허브 · 다음 퍼즐 보코 리그 = 기준 리그(`LoadoutResolver`). 끝: 진행(44 ★3 · 미션 · 월드 · 바람방울 월드마다 1 · `play_time_sec` > 0) · 지갑(보상 합 + 바람방울 + 평가 밖 업적 − 산 값) · XP · 가진 꾸미기 · **업적: 저장 = 단 것(`achievement_unlocked` 한 번씩) = 알린 것(배지 카드 한 번 또는 토스트 — 둘 중 하나) = 카탈로그 조건을 최종 진행으로 센 기대 집합** → 월드맵 ← → 메인 메뉴 「끝내기」 → 확인 → 다시 조립 → 7항목 + P6 선택 키 + 문서 전체 = 끝낼 때 파일 → 허브 · 퍼즐 보코 리그 = 기준. 막힘 0 · BokoLog ERROR 0 |
| IT-SL-07 | `tests/integration/save/test_seven_items_persist.gd` `test_each_of_seven_items_persists` | 시작 견본(아래)을 실제 파일로 둔 루트에서 **표 7행**: 설정(메인 메뉴 「설정」 실행 속도 · 단계 번호 → 「끝내기」 확인) · 진행 중 미션(월드맵 「스테이지」 → 다음 미션 첫 타일 → 「시작!」 → 창 닫기) · 완료 스테이지(그 스테이지 ★3) · 경험치(이미 깬 스테이지 다시 하기 — XP만) · 완료 월드(남은 스테이지 → 「섬으로」 또는 「새 섬으로」) · 획득 보상(「한 단계」 · 「멈춤」으로 `core.ach_step_5` → 「섬으로」 → **걸어서** 바람방울 → 👕 상점 「사기」 — 코인 · 꾸미기 · 업적 · 바람방울 네 갈래 모두) · 캐릭터 설정(월드맵 👕 → 가진 꾸미기 입기). 행마다: 그 항목이 바뀜 · **바뀐 때 이미 파일에 있음** · 게임 길로 끝내기(`quit_calls == [0]`) · 다시 조립 → 모든 항목 = 끝낼 때 · 문서 전체 = 끝낼 때 파일. 끝에 허브 보코 리그 = 기준 |
| IT-SL-08 | `tests/integration/save/test_kill_mid_session.gd` `test_kill_mid_session_recovers` | `/bin/bash kill_harness.sh mid --home … --out …`(`SubprocessRunner`, 480 s 상한 — IT-SL-10 꼴) → `RESULT: PASS mode=mid` 한 줄 · 종료 0 · FAIL 줄 0 · 세 지점(hub · draft · run) × 핵심 판정 13개 PASS · `run.f_run_would_finish` PASS |

- 시작 견본 `tests/fixtures/saves/v1/p6_w1_m01_m04_by_flow.json`(새 파일): **제품이 쓴 파일 그대로** — 새 게임 → 실제 셸 흐름으로 W1 m01~m04(s01~s10 ★3) → 「새 섬으로」 → W1 → 창 닫기(생성 스크립트는 git 무시 폴더). 손으로 쓴 진행이 아니라 미션 기록 · 업적 5 · 통계가 서로 맞는다(VR-2 — 시작 견본, 바꾸는 것은 행의 게임 흐름). SD-T11이 `v*/`를 열거해 이 파일도 이전 시험에 줍는다(3 testcase 통과).
- 공용 보조 `tests/scenario/full_game_support.gd`(preload — 두 시험이 같이 씀): 카메라 기준 이동 액션 세기(ExploreDriver 조향 셈) · 가장 가까운 주울 수 있는 바람방울로 걷기(1.2 s마다 0.25 m 못 가면 옆걸음 0.8 s · 점프 의도 — 막힘 14번 상한) · 보코 상태 칸 → 타일 → 확인 「사기」 · 기준 리그 모습 · 7항목 투영 · 창 닫기 · 메인 메뉴 「끝내기」. `tests/support/**`(내 소유 아님)는 고치지 않았다.
- **월드 열거**: 두 시험 모두 `TestModuleRoots.release_worlds()`(SCN-06은 그 안에서 map.order 차례) — 표에 없는 월드(리허설 다섯째)는 놀지 않고 `SCN_06 WARNING` 줄만. IT-SL-07은 W1(시작 견본의 월드)만 쓰며, 완료 월드 행은 완료가 다른 섬을 열면(데이터) 「새 섬으로」도 받는다.

## 13. `kill_harness.sh` 판정 고침 (IT-SL-08 — 단계 1a 하네스)

- 증상: 기준 커밋에서 `kill_harness.sh mid` = `FAIL checks=40 failed=1`(`run.a_committed_point`). 원인: Core 0.3.0이 **불러온 직후 업적 검사**(P6-I0 CR-PR-3 — 시작 저장의 진행이 이미 조건을 채운 업적, `save` INFO `achievements unlocked {"ids":[…],"trigger":"load"}` → `save_now` reason `achievement`)를 부팅 때 커밋한다. 그래서 실행 직전 파일 ≠ 시작 저장 — 1a 판정("파일 = 시작 저장 그대로")이 제품의 맞는 동작을 실패로 셌다(판정 원칙: 제품이 맞으면 시험 준비를 고친다).
- 고침: `point` 명령이 A 로그의 load 업적 id 목록과 업적 카탈로그를 더 받는다. **run** = 그 커밋만 걷어 냄(업적 기록 · 보상 코인 · XP · 시작 저장에 없던 보상 꾸미기 · `updated_at`) → 나머지 = 시작 저장 그대로 · s11 미완료 · load id ⊆ 파일 업적. **hub** = 위 커밋 때문에 "이번 실행이 썼다"(`updated_at`)만으로는 허브 저장을 증명하지 못하므로 `last_location` ≠ 시작 저장 위치를 더함. draft는 그대로(I0 `--dev-edit` — 이번 실행 편집 블록 수 = 초안 맨 위 블록 수).
- 고친 뒤: 남은 스냅숏으로 판정만 다시 — hub · draft · run 종료 0, run에서 load id를 빼면 종료 1(기대). 실제 실행 `PASS mode=mid checks=40 failed=0`.

## 14. 판별력 (일부러 깨뜨림 — 버리는 가지의 제품 파일 · 돌린 뒤 `git checkout`으로 되돌림 · 커밋 안 함)

| 시험 | 깨뜨린 것 | 결과 | 첫 실패 |
|---|---|---|---|
| IT-SL-07 | 미션 수락 `save_now` → `mark_dirty`(`MissionService`) | 1 failure | "missions not on disk right after the change" |
| IT-SL-07 | `SaveData.from_dict`가 XP를 0으로 읽음 | 8 failures | "row settings: whole document differs" |
| IT-SL-07 | 바람방울 줍기가 월드 기록에 안 남김(`pick_collectible`) | 1 failure | 획득 보상 행 막힘 |
| IT-SL-07 | 끝내기 T16이 flush를 건너뜀(`request_quit`) | 2 failures | "row worlds_completed: p6 not restored" |
| IT-SL-08 | 디바운스 저장 끔(`mark_dirty` 바로 return) | 29 failures | hub · draft 지점의 `a_reached_point` FAIL(`RESULT: FAIL checks=16 failed=2`) |
| IT-SL-08 | 저장 쓰기가 `stats.play_time_sec`을 버림(`to_dict`) | 7 failures | hub · draft 지점의 `p6_keys_kept` · run 지점의 `a_committed_point` FAIL(`checks=40 failed=4`) |
| SCN-06 | 업적 토스트를 띄우지 않음(`UIManager` 업적 알림 → `pass`) | 1 failure | "core.ach_first_run saved but never notified"(실행 시작 업적 — 보상 화면 배지가 없는 것) |
| SCN-06 | 보상 화면 배지가 있는 업적도 토스트로 또 알림(배지 거름 끔) | 20 failures | "adventure_island.ach_world_complete notified twice (badge 1 · toast 2)" 외 배지 업적 19개 |
| SCN-06 | 허브 보코가 갈아입음을 바로 입지 않음(`world_hub_controller` progress_changed(cosmetic) → `pass`) | 1 failure | "hub rig after shopping" |
| SCN-06 | 불러올 때 장착을 버림(`SaveData.from_dict` equipped → 빈 사전) | 3 failures | "character not restored" · "whole document differs after reassembly" |

## 15. 결함

### Core 결함 (고치지 않음 — 새 BUG 번호는 Queen)

| # | 무엇 · 재현 | 원인 | 제안 |
|---|---|---|---|
| D-T3-1 | 퍼즐에서 「한 단계」 · 「멈춤」을 몇 번 → 곧바로 일시정지 「섬으로」 → `SCRIPT ERROR: Trying to cast a freed object`(`presentation/audio/audio_manager.gd` 1044, IT-SL-07 개발 중 한 번 4줄). 플레이어에게 보이는 영향은 없다(사라진 보드의 소리는 어차피 안 냄)지만 디버그 로그 · 시험 실행이 SCRIPT ERROR로 실패한다 | `_advance_cues`가 `item2["presenter"] as Object`로 **먼저 캐스트**하고 `_on_board_cue_due`가 그 뒤에 `is_instance_valid`를 본다 — 보드 소리 큐가 남은 채 퍼즐 장면이 해제되면 캐스트가 오류 | 캐스트 전에 `is_instance_valid`(Variant 그대로 넘기거나 `due`를 모을 때 해제된 presenter를 거름). 퍼즐 장면 해제 때 그 presenter의 큐를 비우는 것도 같은 효과. **우회**: IT-SL-07 획득 보상 행이 실행 뒤 2 s(`CUE_SETTLE_MS`) 기다린 뒤 나간다 — 고쳐지면 뺀다 |
| D-T3-2 | 스테이지 선택에서 **이미 끝낸 미션의 타일**을 누르면 그 NPC의 **지금 제안**(다음 미션) 패널이 열리고 「시작!」이 그 미션을 수락한다. 재현(확인함): W1 m01~m04 완료 저장 → 월드맵 「스테이지」 → s01 타일 → 패널 `mission_id` = m05(state available) · `stage_id` = s01 → 「시작!」 → 퍼즐 s01이 열리고 m05 = accepted(`save_now` mission_accept) | `stage_select_screen.gd` `_on_tile_pressed`가 `missions.get_offer(m.npc_id)`(NPC의 지금 제안)를 넘김 — WF-05 표 "스테이지 타일" 행은 "`mission_panel`(**그 스테이지** offer)". 화면 머리 주석은 지금 동작을 적고 있어 정본과 갈린다 | 타일의 미션(`mission_for_stage`)과 NPC 제안 미션이 다르면 그 미션의 다시 하기 제안(완료 미션 — 수락 없이 `enter_stage`)으로 패널을 연다. 아이에게는 "끝낸 스테이지를 다시 하려 했는데 다음 부탁을 받아 버림"(미션 상태 · 저장이 바뀜). IT-SL-07 경험치 행은 이 때문에 "NPC 제안 = 그 미션"인 깬 스테이지만 고른다(시험은 정본 뜻을 약하게 하지 않으려고 이 길을 피했다 — 결함은 여기 적음) |

### 태그 뒤 Core 변경

- 없음. 이 단계 T는 `core/` · `presentation/` · `localization/` · `assets/` · `addons/` · `project.godot` · `modules/**`를 고치지 않았다(`git diff ed7cd3f HEAD`의 내 커밋 = `tests/**` · 이 메모뿐 — 나머지는 `git merge main`으로 들어온 콘텐츠). 변이는 버리는 가지에서만 하고 되돌렸다.

### 콘텐츠 결함

- 없음. 4월드(버리는 가지 = 병합한 main과 `modules/` 같음)에서 SCN-06이 44스테이지 ★3 · 월드마다 바람방울 하나를 걸어서 주움(W1 bell_07 2.6 s · W2 bell_01 2.6 s · W3 bell_03 3.5 s · W4 bell_07 5.1 s — 막힘 0). 바람방울 32개 전부의 닿음 판정은 이 시험 몫이 아니다(P6-D 전체 한 바퀴 · P6-C 놓을 자리 점검).

## 16. 시간 (실측 — 단계 4 M이 CI 한도를 정할 때)

| 시험 | 실측 | `timeout` 인수 | 비고 |
|---|---|---|---|
| SCN-06 | **411 s**(버리는 가지 · 4월드 · 다른 작업자 Godot 여럿과 함께 돈 기계) — W1 79.7 s · W2 100.2 s · W3 89.6 s · W4 122.9 s + 첫 실행 · 바람방울 · 상점 · 토스트 비우기 · 끝내기 · 다시 조립 | 1,500,000 ms(약 3.6배) | 실행 속도 최대(N-T-06)라 SCN-07 같은 월드(W2 184 · W3 141 · W4 232 s)보다 짧다. 조사 E-4 추정 약 2,400 s보다 훨씬 짧아 한도를 낮췄다 |
| IT-SL-07 | **23.3 s** | 240,000 ms | 7행 · 다시 조립 7번 |
| IT-SL-08 | **139.8 s** · 140.0 s(두 번 — 이 worktree · 버리는 가지) | 540,000 ms(하위 프로세스 상한 480 s) | 하위 Godot 프로세스 10개(세 지점 × A · B · C + run F) |
| 합 | **약 574 s(≈ 9.6분)** | | 끝 CI(19절) C6 안 실측: SCN-06 410.6 · IT-SL-07 23.1 · IT-SL-08 139.5 = **573.2 s** · 리허설 쪽 410.6 · 23.2 · 140.0 |
| C6 전체 | 단계 1 `nngr` 2,344 s(1,670 testcase) → 끝 CI 2,760 s(1,846 testcase) | | +416 s(다른 작업자 P6 시험 포함) — 조사 E-4 추정 2,850~3,100 s 안쪽 |

## 17. 정본과 다르게 한 곳 · 내가 정한 것 (단계 3 N-T) · 결정 요청

| # | 무엇 | 왜 |
|---|---|---|
| N-T-06 | SCN-06이 처음에 **설정 화면으로 실행 속도를 최대**로 올리고, 컷신은 화면의 ⏭로 건너뜀 | 44스테이지 실행 시간을 줄인다(P7 3회). 설정도 7항목의 하나라 게임 흐름으로 바꾸고 다시 조립 뒤 같음을 본다. 컷신 ⏭는 SCN-04 · SCN-07과 같은 제품 단추. 기본 속도의 실행 연출은 SCN-04 · SCN-07이 그대로 본다 |
| N-T-07 | IT-SL-07 시작 견본을 **제품 흐름으로 만든 파일**로(새 견본 `p6_w1_m01_m04_by_flow.json`) | 7행이 모두 "바꿀 거리"를 가지려면 W1 중간 진행이 필요 — 손으로 쓰면 미션 · 업적 · 통계가 어긋나기 쉽다(VR-2 뜻). 생성 스크립트는 git 무시 폴더(다시 만들 때 같은 흐름) |
| N-T-08 | 두 시험의 공용 보조를 `tests/scenario/full_game_support.gd`(내 소유 폴더)에 | `tests/support/**`는 내 소유가 아니다. preload라 `class_name` 없음 — 전역 이름을 늘리지 않음 |
| N-T-09 | IT-SL-07 획득 보상 행이 실행 뒤 2 s 기다린 뒤 퍼즐을 나감 | D-T3-1 우회(고쳐지면 뺌) |
| N-T-10 | SCN-06 업적 "알림" = 보상 화면 배지 카드 **또는** 업적 토스트(둘 다면 실패 · 배지 카드 두 번이면 실패) · 토스트 노드 수는 세지 않음 | 보상 모달이 떠 있는 업적 토스트를 거둬 닫힌 뒤 처음부터 다시 띄운다(P6-CS `_hold_achievement_toast` — 설계). 실측: `core.ach_first_run` 토스트 노드 2(첫 성공 보상 화면이 거둠) · 배지 20 · 토스트 1 = 저장 21 |
| N-T-11 | IT-SL-08 하네스 판정 고침(13절) | 제품(CR-PR-3 불러온 직후 업적 커밋)이 맞다 — 1a 판정이 그 커밋을 몰랐다 |
| N-T-12 | 월드맵에서 섬을 고를 때 그 섬 이름표가 지금 쪽에 없으면 화면의 ‹ › 단추로 쪽을 넘기고, **이미 골라진 섬의 이름표는 누르지 않는다**(보조 `show_tag` · `select_on_map` · `enter_world` — 두 시험 모두. 골라진 이름표를 또 누르면 「들어가기」와 같다 — 제품 `_on_tag_pressed`) | 리허설 흉내(다섯째 월드 `sky_garden` — W1 완료로 열림)에서 SCN-06이 다시 조립 뒤 "world map tag adventure_island: no button"으로 실패했다. 월드맵은 **새로 열린 섬을 먼저 고른 채** 열리고(`_default_selection` — 설계) Compact 한 쪽은 4섬이라 W1 이름표가 다른 쪽에 있었다. 제품이 맞으므로 시험 길을 고침(`ScenarioDriver`는 내 소유가 아니라 보조에) — 이것을 고치지 않았으면 PR1 diffs가 생겼다 |

| # | Queen 결정 요청 | 제안 |
|---|---|---|
| Q-T-3 | D-T3-1(오디오 큐 해제된 presenter 캐스트) 고칠 주인 · 묶음 | 0.3.1 PATCH(한 줄 — 캐스트 전 `is_instance_valid`). 고쳐지면 IT-SL-07의 2 s 우회를 뺀다(T) |
| Q-T-4 | D-T3-2(스테이지 선택 타일이 NPC 지금 제안을 엶) — 결함으로 볼지(WF-05 "그 스테이지 offer"), 정본을 지금 동작으로 고칠지 | 결함으로(아이의 의도 = 그 스테이지 다시 하기). 고치면 IT-SL-07 경험치 행의 "NPC 제안 = 그 미션" 고르기를 풀 수 있다 |
| Q-T-5 | N-T-06(SCN-06 실행 속도 최대 · 컷신 ⏭) 승인 | 그대로 — 기본 속도는 SCN-04 · SCN-07이 본다 |
| Q-T-6 | SCN-06 `timeout` 1,500 s(실측 411 s의 약 3.6배 — 조사 E-4 2,400 s보다 낮음) | 그대로. 단계 4 M이 C6 한도를 정할 때 이 표를 쓴다 |

## 18. 실행한 명령과 결과 (단계 3 — `BOKO_GODOT_HOME`은 git 무시 폴더의 격리 홈)

| 어디 | 명령 | 결과 |
|---|---|---|
| 이 worktree(기준 `ed7cd3f`) | `tests/integration/save/kill_harness.sh mid …`(고치기 전) | `RESULT: FAIL mode=mid checks=40 failed=1`(`run.a_committed_point` — 13절) |
| 이 worktree | `tools/ci/run_tests.sh --report-dir res://build/scratch/T/… --add res://tests/integration/save/test_kill_mid_session.gd` | `1 test cases | 0 errors | 0 failures` · `KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0 · 140002 ms` |
| 이 worktree | 같은 명령 `--add res://tests/unit/support --add …/test_hub_bells.gd --add …/test_character_status_screen.gd`(Q-T-1 뒤) | `21 test cases | 0 errors | 0 failures` |
| 이 worktree | 같은 명령 `--add res://tests/unit/domain/save/test_save_migrator.gd`(새 견본) | `3 test cases | 0 errors | 0 failures` |
| 버리는 가지(`p6-c-w1`~`w4` 병합) | `… --add res://tests/scenario/test_full_game_playthrough.gd` | `1 test cases | 0 errors | 0 failures` · `SCN_06 RESULT: worlds=4 stages=44 bells=[adventure_island.bell_07, robo_factory.bell_01, mystery_forest.bell_03, space_adventure.bell_07] bought=[core.cos_hat_straw, core.cos_outfit_scarf, core.cos_color_lavender] achievements=21 (badges 20 · toasts 1) coins=2387 xp=2920 stuck=0 ms=410940` |
| 버리는 가지 | `… --add res://tests/integration/save/test_seven_items_persist.gd` | `1 test cases | 0 errors | 0 failures` · `IT_SL_07 RESULT: rows=7 … 23341 ms` |
| 버리는 가지 | `… --add res://tests/integration/save/test_kill_mid_session.gd` | `1 test cases | 0 errors | 0 failures` · `PASS mode=mid checks=40 failed=0 · 139840 ms` |
| 버리는 가지 + 다섯째 월드(`docs/module-system/examples/sky_garden` → `modules/sky_garden` · `--import` — 리허설 흉내, 돌린 뒤 지움) | SCN-06 · IT-SL-07 | 첫 번째: SCN-06 실패 "press world map tag adventure_island: no button"(다시 조립 뒤 월드맵이 새 섬 `sky_garden`이 있는 둘째 쪽으로 열림 — N-T-12) → 보조 고침 → 두 번째: SCN-06 실패(쪽 넘김 뒤 골라진 W1 이름표를 또 눌러 「들어가기」가 됨) → `select_on_map` → 세 번째: IT-SL-07 `1 test cases | 0 errors | 0 failures`(23.4 s) · SCN-06 `1 test cases | 0 errors | 0 failures`(`SCN_06 WARNING: world sky_garden is not in release_worlds — not played` · `world map: page Prev → 0 for adventure_island` 두 번 · 결과 줄 = 다섯째 월드 없을 때와 같음 — 바람방울 · 산 것 · 업적 21 · 코인 2387 · XP 2920 · 410.6 s) → 네 번째: 다섯째 월드를 빼고 SCN-06 다시(고친 보조로) — `0 failures` · 결과 줄 같음 · 410 s |
| 버리는 가지 | 변이 14절(스크립트는 git 무시 폴더 — 고치기 · 시험 · `git checkout`) | 표대로 모두 실패 · 끝난 뒤 `git status` = 제품 파일 바뀜 0 |
| 버리는 가지 | 스테이지 선택 패널 탐침(버린 시험 — D-T3-2) | `PANEL shown for s01: mission=adventure_island.m05 state=available` → 「시작!」 → `puzzle=adventure_island.s01 m05=accepted` |
| 이 worktree | `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `checks=192 passed=192 findings=0` |
| 이 worktree | `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/T/planned.json` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |

Mock(대역): `FakePlatform`(끝내기 요청 기록) · `MemoryLogSink`(BokoLog ERROR 0 판정). 저장소 · 시계 · 셸 · 모듈 · 평가 사슬은 모두 제품 그대로(`FileSaveStorage` · `SystemClock`). IT-SL-08은 실제 Godot 하위 프로세스.

## 19. 마지막 CI (콘텐츠 병합 뒤)

- 깨끗한 커밋 트리 `2267c06`(main `0288771` 병합 — 콘텐츠 W1 `8a8e03a` · W2 `9d2c0f9` · W3 `9bbc9c9` · W4 `fb9f0ff` · 문서·도구 `5da9608`)에서 **한 번에** `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 6 --rehearsal`(BOKO_GODOT_HOME = git 무시 폴더) → run **`20261213T143520Z-2267c06-2ea0`**(약 93분), 마지막 줄 **`CI_VERDICT RESULT: FAIL failed_checks=1`** = **R3뿐**(`not_executed=9 failed=0` — 창 모드 ID ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09, 브리프 §4가 허용한 것). 바깥 상한을 브리프의 7200 대신 10800으로 — `--rehearsal`이 C6를 한 번 더 돌아 7200에 가깝기 때문(실제 C6 2,760 s + PR 2,791 s).
- **C6** exit 0 · 2,760.2 s · **`1846 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`**. 이 안의 새 시험: SCN-06 410.6 s · IT-SL-07 23.1 s · IT-SL-08 139.5 s(합 573.2 s) · `SCN_06 RESULT` · `IT_SL_07 RESULT` · `IT_SL_08 RESULT: … PASS mode=mid checks=40 failed=0` 모두 위 실측과 같음.
- **PR1** `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0`(testcases 1846 → 1846 · new 0 · R4_tests 2,781.1 s). 다섯째 월드 쪽에서 SCN-06 410.6 s(`SCN_06 WARNING: world sky_garden is not in release_worlds — not played` · `world map: page Prev → 0 for adventure_island` 두 번 — N-T-12 길) · IT-SL-07 23.2 s · IT-SL-08 140.0 s — 결과 같음.
- **R1** `required=663 missing=0`(C8 `required_tests.json` failed 0) — IT-SL-07 · IT-SL-08 · SCN-06이 들어와 단계 1의 missing 9가 0이 됨(다른 작업자 새 ID 6도 이미 들어옴).
- **CU1** `CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0` · **M3** `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 … errors=0 warnings=1 stages_solved=44`(경고 1 = W4 s01 `STAGE_PALETTE_INCONSISTENT` — Q-C-3 · D-117로 남김) · **S1** 44/44 · V1~V12 · PI · L1 · T1 · M1~M7 · R2 · R4 `planned_total=664` · R5 · G1(`commit=2267c06e0b05 dirty=False phase=6`) 모두 pass.
- **C6 증가**: 단계 1 `nngr`(`e78b41a`) 2,344 s · 1,670 testcase → 이번 2,760 s · 1,846 testcase(+416 s · +176 — 다른 작업자 P6 시험 포함). 내 새 시험 셋 = C6 안에서 573 s. 한도(`ci_pipeline.py`): C6 9,900 s의 28 % · PR 11,000 s의 25 %.
- CI 뒤(이 메모를 넣은 트리): `python3 docs/_shared/review/r1/run_all.py` 종료 0 · `checks=192 passed=192 findings=0` · `python3 docs/_shared/review/r2/run_all.py` 종료 0(다시 쓴 `req_coverage.json` · `text_length.json`은 되돌림 — 내 것 아님) · `extract_planned_tests.py` → `PLANNED_TESTS RESULT: PASS total=664 r4=pass`. 버리는 가지 worktree와 가지(`p6-t-dev`)는 지웠다(병합 · push 안 함).
- 이 절은 CI 뒤에 적어 커밋했다(문서만 — 시험 대상 코드는 CI 커밋 `2267c06` 그대로).
