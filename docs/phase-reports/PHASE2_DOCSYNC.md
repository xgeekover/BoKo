# Phase 2 정본 동기화 결과 (P2-H — 2026-12-05)

> P2-H(Queen 배정)가 Phase 2 작업 메모 6개(`PHASE2_NOTES_A.md`·`_B`·`_C`·`_D`·`_FX1`·`_FX2`)의 "정본과 다르게 한 곳"·"정본 변경 요청"과 `PHASE2_PLAN.md` "단계 1 진행 기록"의 Queen 결정, 그리고 R1 지적 3건을 **병합된 코드와 대조**해 분류한 표다. 코드·테스트·도구는 고치지 않았다. Godot·`run_ci.sh`는 돌리지 않았다(같은 Mac에서 성능 측정 중 — Python 문서 검사 R1·R2·sim만).
> 분류(Phase 1과 같다 — `PHASE1_STEP2_BRIEF.md` §3): **(가) 반영** = 구현이 계약에 더한 것(보조 메서드·선택 인수·이름 규칙·실측 세부)·문서 내부 모순·표기 정정·Queen이 이미 정한 결정의 기록 — 정본에 반영, 기존 의미를 줄이지 않음 · **(나) Queen 판단** = 의미 변경·축소 의심, 도구·코드 변경이 필요한 것, 지시와 정본이 부딪히는 것 — 고치지 않고 선택지를 적음 · **(다) 기록만** = 진행 기록·실측 메모·이미 처리된 것·뒤 Phase로 정해진 것.
> 기준 커밋 `56f8472`(FX2-1·FX2-2 병합 + Q-FX2-3 반영 뒤). "확인한 코드" 열은 이 커밋의 파일:줄이다. 작업 브랜치 `p2-h-docsync`.

## 1. 요약

(마지막에 채운다)

### 1.1 (나) Queen 판단 목록 — 선택지와 추천

(마지막에 채운다)

## 2. 검사 전후

(마지막에 채운다)

## 3. 항목 표

### 3.1 P2-A (`PHASE2_NOTES_A.md` N-A01~19)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-A03 | (가) | `presentation/characters/procedural_rig.gd:613-630`(`_seq_turn` — 부품만 기울이고 루트 회전 없음), `presentation/explore/player_controller.gd:304`·`:390`(제자리 회전 0.25 s는 PlayerController가) | ARCHITECTURE §9.1 "계약 해석" · §9.2 그림 | turn은 방향을 바꾸지 않는다 — 실제 90° 회전은 리그 밖(같은 길이로 트윈), params `direction`. §9.1 "제자리 애니메이션만"의 적용(의미 불변) |
| N-A04 | (가) | `procedural_rig.gd:632-641`(`height_delta`가 있을 때만 호 0.4 + 0.25 × 오르는 단) | ARCHITECTURE §9.1 "계약 해석" | 퍼즐(`height_delta` 있음) = 리그가 호를 더함, 탐험(없음) = 제자리 동작만 |
| N-A05 | (가) | `procedural_rig.gd:11-14`(`DURATIONS` fail 1.2)·`:707` | ARCHITECTURE §9.1 "계약 해석" | `get_state_duration`에 params가 없어 fail = 1.2 s(GAME_DESIGN §3.3 0.9~1.4 s 안), 받는 `kind` 목록 |
| N-A06 | (가) | `procedural_rig.gd:9`·`:501-519`(끊긴 한 번 재생 → `call_deferred` 알림)·`:552-562`(끝 → `_apply_loop_pose` 후 `state_finished`)·`:116-121`(`play_state(loop)` = 걸음 위상 0) | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | 끊긴 한 번 재생도 다음 프레임 `state_finished`, 반복 상태는 안 보냄, 걸음 위상 되돌리기 — Q-B3과 한 글머리 |
| N-A08 | (가) | `procedural_rig.gd:18`(`SLOT_DEFAULT_ATTACH`), `presentation/procedural/procedural_asset_library.gd:23`(`DEFAULT_ATTACH`) | ARCHITECTURE §9.1 "계약 해석" | 꾸미기 loadout 해석 순서(socket → 생성기 기본 → 칸 기본)·전체 교체·`kind: scene`은 P4 |
| N-A09 | (가) | `presentation/characters/rig_factory.gd:32`·`:37`·`:46`·`:61`·`:80` | ARCHITECTURE §9.2 RigFactory 글머리 | `from_assets`·`from_key_table`·`register_builder`·`create`(모르는 키 = 대체 리그 + 경고)·`loadout_from_appearance` |
| N-A16 | (가) | `tests/unit/presentation/characters/test_rig_factory.gd`(`test_consumer_code_does_not_name_rig_implementations`) | ARCHITECTURE §9.1 "계약 해석" 마지막 글머리 | 구현 보조 메서드는 시험·미리보기 전용, 소비 코드는 계약만 — 경계 시험이 지킨다 |
| N-A17 | (가) | `procedural_rig.gd:24`(`BLOB_SHADOW_GROUP`), `presentation/app/perf/quality_presets.gd:29`·`:152` | ARCHITECTURE §9.1 "계약 해석" · PERFORMANCE_PLAN §5.4 SH-4 | 계약 메서드를 더하지 않고 그룹 `boko_blob_shadow`로 — 질문("메서드를 더할지")의 답은 구현이 이미 정함 |

### 3.2 P2-B (`PHASE2_NOTES_B.md` N-B01~10 · Q-B1~B6)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-B01 | (가) | `presentation/explore/player_controller.gd:14-20`(신호 7)·`:111-247`(공개 메서드)·`:66`(`script_timer`) | ARCHITECTURE §5.15 PlayerController 블록 "v0.9.4 보조" | 계약 신호 3개·메서드 그대로 + 보조(신호 `unstuck`, `set_rig`·`set_input`·`set_camera`·`set_spawn`·`set_recovery_points`·`set_fall_limit`, 읽기 질의) |
| N-B02 | (가) | `player_controller.gd:247`(`recovery_target`)·`:458`·`:485` | ARCHITECTURE §5.15 PlayerController "낙하 복귀 규칙" | GAME_DESIGN "마지막 안전 지점" ↔ TEST_PLAN SCN-02 "정해진 복귀 지점"(정본 안 두 문장)을 함께: 0.25 s 서 있던 마지막 위치에 **가장 가까운 정해진 복귀 지점**. 문서 내부 불일치 해소 — 아이가 겪는 결과는 같거나 낫다(가장자리 앞에서 다시 떨어지지 않음) |
| N-B05 | (가) | `presentation/input/input_manager.gd:42`·`:88-171` | ARCHITECTURE §5.15 InputManager 블록 "v0.9.4 보조" | `is_locked`·`is_explore_active`·`get_camera_zoom`·`accepts`·`trigger`·`process_event`·`debug_reactions`(ADR-0026 범위 안) |
| N-B06 | (가) | `presentation/camera/camera_controller.gd:62-318` | ARCHITECTURE §5.15 CameraController 블록 "v0.9.4 보조" | `get_view_yaw`·`hold`·`snap`·`is_target_on_screen` 등 + 추적 규칙 4가지(가림 당기기 — A-01·A-03·A-02·N-B09가 정한 최종 동작) |
| N-B07 | (가) | `presentation/explore/world_hub_controller.gd:13-16`·`:80`, `presentation/app/scene_manager.gd:83-91` | ARCHITECTURE §5.14.3 표 TEST_SCENE·HUB 행(N-D01과 함께) | 허브는 `args["input"]`(셸 InputManager) — Q-B1이 P2-D에서 구현됨 |
| N-B08 | (가) | `world_hub_controller.gd:26-35`(마커 이름·메타 상수) | ARCHITECTURE §7.2 그림 아래 "P2 구현" 문단 | 마커 규약 `PlayerSpawn`·`RecoveryPoints/*`·`FallLimit`·`NpcAnchors/*`(메타 `rig`·`appearance`), 시험 허브 = Core 시험 콘텐츠(D-030 대상 아님) |
| N-B10 | (가) | `player_controller.gd:555-556`(`state_finished` → 혼합 값 다시 보냄), `presentation/explore/npc_view.gd:163` | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | Q-B3 결정과 함께 — 리그 복귀 + 소비 코드 재전송 둘 다 안전 |
| Q-B1 | (가) | `scene_manager.gd:73-91`·`:238`, `presentation/app/app.gd:211` | ARCHITECTURE §5.14.3 블록·표 | P2-D가 구현(= N-D01 행) |
| Q-B2 | (가) | `project.godot:178-183`(`[layer_names]`), `tests/unit/presentation/audio/test_audio_manager.gd:76-81` | ARCHITECTURE §12.1 표 새 행 | 3D 물리 층 이름 World·Player·NPC·Interact = `PlayerTuning.LAYER_*`(편집기 표시용) |

### 3.3 P2-C (`PHASE2_NOTES_C.md` N-C01~18)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-C04·N-C05 | (가) | `presentation/app/debug/perf_overlay.gd:14`(`ALLOWED_PROFILES` = debug·dev_scene·bench)·`:32-37`, `app.gd:216-239` | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | 오버레이 = 디버그·벤치 프로필, F3 한 곳 = InputManager(N-D15가 최종). PERFORMANCE_PLAN §1.3 문장은 아래 PP 행 |

### 3.4 P2-D (`PHASE2_NOTES_D.md` N-D01~17 · 정본 변경 요청 1~9)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-D01 · 요청 1 | (가) | `scene_manager.gd:73-91`(`set_audio`·`set_perf_sampler`·`content_args`)·`:238` | ARCHITECTURE §5.14.3 코드 블록 "v0.9.4 보조" · 표 TEST_SCENE·HUB args 열 | args = route.args + `input`·`audio`·`perf_sampler`(오버레이 있을 때만). R1 API-USE(`SceneManager.set_audio()`·`content_args()`)가 이것으로 해소 |
| N-D02 · 요청 2 | (가) | `presentation/app/composition/composition_root.gd:24`·`:87-115`·`:170-190`(없음 `core_data_missing`·읽기 `core_data_unreadable`·해석 `core_data_invalid`) | ARCHITECTURE §4.2 asset_keys 문장 · §6.1 "P1 구현 범위" ② | P1의 "없으면 검증기 null + INFO"는 파일이 생긴 P2에 맞지 않는다 → 없음·실패 = `boot_errors`. 경로 = `core/data/assets/asset_keys.json`. 규칙을 엄격히 하는 쪽(축소 아님) |
| N-D03 · 요청 3 | (가) | `composition_root.gd:31-35`(`build_profile`), `app.gd:191-195`(`_make_config`) | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" · §4.2 `build_profile` | `bench` 기능 태그 → bench · 디버그 → debug · 그 밖 release. OS 질의는 PlatformPort만(계층 규칙) |
| N-D04 · 요청 3 | (가) | `app.gd:221-234` | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | 디버그·벤치 프로필이면 오버레이 → DebugRoot, 표본기 → SceneManager |
| N-D05 · 요청 4 | (가) | `player_controller.gd:18-19` | ARCHITECTURE §5.15 PlayerController "v0.9.4 보조" | `jumped()`·`landed(fall_speed)`(공중 ≥ 0.12 s) — 계약 신호 3개 그대로 |
| N-D07 · 요청 4 | (가) | `presentation/audio/audio_manager.gd:3-12`·`:184-189`(`_ensure_buses`)·`:209`(Main 아래 node_added) | ARCHITECTURE §5.15 AudioManager 머리 주석·보조 | 버스 실행 중 생성, 풀 8, 모든 BaseButton → tap(화면은 AudioManager를 모른다), 시험 보조 6개 |
| N-D11 · 요청 4 | (가) | `player_controller.gd:66`(`script_timer`), `world_hub_controller.gd:156-157`·`:292-293` | ARCHITECTURE §5.15 PlayerController `script_timer` · (PERFORMANCE_PLAN §1.2는 아래 PP 행) | 플레이어 물리 처리 µs → `PerfSampler.add_script_usec(&"player")` |
| N-D14 | (가) 결정 기록 | `world_hub_controller.gd:305-317`(허브마다 `RigFactory.from_assets` — 새 라이브러리) | ARCHITECTURE §15 새 **U-AR-26** | Queen Q-D7(앱 전체 캐시 = P7)을 정본 미결정 표에. ADR-0010 "캐시로 한 번만"과 다른 현재 상태를 숨기지 않는다 |
| N-D15 | (가) | `app.gd:216-238`(`handle_toggle_input = false`·`action_triggered` → `toggle`·`debug_reactions = overlay != null`) | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | F3 = 셸 InputManager 한 곳(실측 — 오버레이가 직접 읽으면 F3가 닿지 않음) |
| 요청 4(WorldHubController) | (가) | `world_hub_controller.gd:8-20`(머리 주석 — args·메타·데우기) | ARCHITECTURE §7.2 "P2 구현" 문단 | args `audio`·`rig_factory`·`player_rig_key`·`perf_sampler`, NPC 마커 메타 `rig`·`appearance` |

### 3.5 FX2-1 (`PHASE2_NOTES_FX1.md` 정본 변경 요청 1~4 · N-FX1-01~10)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-FX1-01 · N-FX1-02 | (가) | `camera_controller.gd`(`_cast_arm` 하한 없음·높이각 단계)·`presentation/camera/camera_tuning.gd:36-52` | ARCHITECTURE §5.15 CameraController "탐험 추적 규칙" ①② | 카메라는 충돌 지형 안에 절대 들어가지 않는다(D-051 E-1) — 당김 + 높이각 올리기, 머리 점 기울이기 |
| N-FX1-04 | (가) | `player_controller.gd:286-289`·`:397`(`_steep_normal_at`), `player_tuning.gd:33-35` | ARCHITECTURE §5.15 PlayerController "46°보다 가파른 면" | 다리 광선 + 발밑·발끝 법선 검사로 46° 실제 동작(D-051 E-3) |
| N-FX1-05 | (가) | `npc_view.gd:91-94`(`_fit_body`) | ARCHITECTURE §7.2 "P2 구현" 문단 끝 | NPC 충돌 원기둥 = 리그 보이는 메시에서(구체 클래스 모름) |
| N-FX1-10 | (가) | `world_hub_controller.gd:17-19`·`:37-39`(`WARMUP_*`)·`:174-178` | ARCHITECTURE §7.2 "P2 구현" 문단 | 허브 진입·그림자 상태 변경 때 셰이더 미리 데우기(N-D16 원인 = 재질 변형 첫 컴파일) |

### 3.6 FX2-2 (`PHASE2_NOTES_FX2.md` 정본 변경 요청 R-1~R-5 · N-FX2-01~05 · Q-FX2-1~3)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| R-1 · N-FX2-02 | (가) | `app.gd:55-76`(`boot(main, services = null, profile = &"")`, 셸 프로필 기본 test)·`:221-224` | ARCHITECTURE §4.1 "App 공개 보조" 첫 항목 · "셸 프로필과 디버그 도구" | 셋째 인수 `profile`(테스트 조립 때만), release·test = 오버레이 없음·디버그 키 반응 끔(Queen E-6) |

### 3.7 `PHASE2_PLAN.md` 단계 1 진행 기록의 Queen 결정

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| Q-B3 | (가) 결정 기록 | `procedural_rig.gd:552-562`·`:133-141`(`_loop_state` = 마지막 `set_locomotion`), `player_controller.gd:555-556` | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | 한 번 재생이 끝나면 리그는 마지막 `set_locomotion`의 반복 상태로 + `state_finished`. 소비 코드의 재전송도 안전 |
| Q-D7 | (가) 결정 기록 | (N-D14 행) | ARCHITECTURE §15 U-AR-26 | 앱 전체 절차 메시 캐시 = P7 |

### 3.8 R1 지적 3건 (작업 시작 때 `python3 docs/_shared/review/r1/run_all.py -v`)

| 지적 | 분류 | 확인한 것 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| API-USE(MAJOR) `PHASE2_NOTES_D.md:28`·`:55` — `SceneManager.set_audio()`·`content_args()` | (가) | `scene_manager.gd:73`·`:83` — 코드에 실제로 있다(메모가 옳다) | ARCHITECTURE §5.14.3 코드 블록 | 실제 시그니처를 정본에 옮김(`set_perf_sampler` 함께) → 해소 |
