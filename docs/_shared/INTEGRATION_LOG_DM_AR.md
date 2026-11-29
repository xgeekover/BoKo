# Phase 0 Stage B 제안 통합 기록 — DATA_MODEL · ARCHITECTURE (작업자 I1)

| 항목 | 내용 |
|---|---|
| 목적 | Stage B 작성자 5명(B1 CODING_ENGINE, B2 MODULE_SYSTEM, B3 GAME_DESIGN, B4 UI_UX_SPEC, B5 TEST_PLAN·PERFORMANCE_PLAN)이 정본 `docs/architecture/DATA_MODEL.md`·`ARCHITECTURE.md`에 남긴 **변경 제안 전부**를 한 번에 처리하고, 처리 결과(수용·기각·보류 + 사유 + 반영 위치)를 남긴다 |
| 근거 | `docs/_shared/INTEGRATION_PLAN.md` 수용 원칙 1~5, `docs/_shared/BRIEF.md` D-001~D-038·§8 |
| 작성 | I1 정본 통합 편집자 · 2026-11-28 (원 작성자 A2는 작업 종료) |
| 고친 파일 | `docs/architecture/DATA_MODEL.md`(v0.3), `docs/architecture/ARCHITECTURE.md`(v0.3), `docs/adr/ADR-0002`~`ADR-0011`(개정 줄 추가), 이 문서. **그 밖의 문서는 고치지 않았다** — 거꾸로 맞춰야 할 문구는 §5 "역방향 정합 목록" |
| 표기 | `DM §x` = DATA_MODEL 절, `AR §x` = ARCHITECTURE 절. 결정: **수용** / **수용(변형)** = 뜻은 받되 형식을 BRIEF·다른 제안과 맞게 바꿈 / **기각** / **보류**(Queen·사용자 결정 필요) |

## 0. 요약

- 제안 **80건**(CODING_ENGINE 19 · MODULE_SYSTEM 22 · UI_UX_SPEC 16 · GAME_DESIGN 13 · TEST_PLAN 5 · PERFORMANCE_PLAN 5).
- 결정: **수용 77**(그중 수용(변형) 4) · **기각 0** · **보류 3**. 대상별: DATA_MODEL 수용 47·보류 3 / ARCHITECTURE 수용 29(DM-GD-09는 DM·AR 둘 다 — DM으로 셈) / ADR-0002 수용 1.
- 같은 내용을 여러 문서가 낸 묶음 7개(§1 "묶음" 열): **TP**(구름 발판 `timed_platform` — MS DMP-13 · GD DM-GD-01 · UX DM-UX-13 · CE AMP-3) · **RG**(끈기 보너스 표시 — DM-UX-10 · DM-GD-04) · **HF**(힌트의 실패 코드 연결 — CE DMP-9 · DM-GD-12) · **PR**(표현 값 목록 — DM-UX-12 · MS AP-3) · **ED**(편집기 → 실행 엔진 참조 금지 — CE AMP-9 · AP-TP-4) · **RM**(ResourceManager 계측 — AP-TP-5 · AP-PP-4) · **BX**(벤치 내보내기 — AP-PP-5 · PERFORMANCE_PLAN U-PP-12).
- 대상이 DM·AR·ADR-0002~0011이 아니어서 처리하지 않은 것 3건(§3): AP-TP-6(`.gitignore`, Queen), AP-PP-3(CODING_ENGINE), MSP-PP-1(MODULE_SYSTEM).
- 통합 중 찾은 정본 자체의 모순 1건을 함께 고쳤다(§2.3 INT-1: `HeadlessRunner` 계층).
- 통합 중 올린 미결정 U-DM-17(구름 발판 감지 시점)은 Queen이 곧바로 결정해(BRIEF D-031 갱신 — `sense_blocked` = `tick + 1` 기준) DM §6.3 TP-5·§10.2·§15·§16 BP-DM-8에 반영했다. 같은 때 갱신된 D-036(UI 배율 하한 1.0)으로 DM-UX-05를 수용(변형)으로 바꿨다.

## 1. 제안 전체 표

### 1.1 CODING_ENGINE §14.3·§14.4 (B1) — 19건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 1 | CE DMP-1 | DM | InputParam `type`에 `text`(+`max_length`) | 수용 | `function_define.label`이 문자열인데 타입이 없어 §5.3 규칙과 충돌. `blocks.catalog.json`이 이미 사용 | DM §4.4 | |
| 2 | CE DMP-2 | DM | SenseResult `reason`에 `goals_met` | 수용 | REQ-BLOCK-017(목표 충족 시 참) | DM §10.2 | |
| 3 | CE DMP-3 | DM | 이벤트 `out_of_fuel{cell,needed,have}`, `item_used{item,inventory}` | 수용 | 연료 부족·열쇠 소비를 표현할 이벤트 없음 | DM §10.3 | |
| 4 | CE DMP-4 | DM | `actor_fell.by_command`, `interacted_nothing.entity_id·reason` | 수용(변형) | 그대로 받고, D-031의 "구름이 사라져 떨어짐"을 위해 `by_command` 값에 `vanish` 추가 | DM §10.3 | TP |
| 5 | CE DMP-5 | DM | FailureInfo 코드 `endless_loop`·`internal_error` + 메시지 변형 키 규칙 | 수용 | CE §5.9·§10.3 확정. 변형 키에 `core.fail.fell_void.vanish`(D-031) 추가 | DM §10.6, §3.2 | |
| 6 | CE DMP-6 | DM | TraceEntry 선택 필드 11개 | 수용 | 실행 순서 표시·"왜" 설명(CE §9.2). 선택 필드라 호환 | DM §10.8 | |
| 7 | CE DMP-7 | DM | 한도 기본 `max_steps` 10000·`max_run_ms` 240000(1배속 환산)·`frame_step_budget` 최소 10 | 수용 | CE §7.1 실측·근거, U-DM-13 해소 | DM §7.11 | |
| 8 | CE DMP-8 | DM | (즉시 실행 채택 시) RunReport `started_by=instant`, `exploration` | **보류** | D-018 "즉시 실행"은 사용자 확인 대상(PRD Q-08·CE U-CE-02). 채택되면 선택 값·필드 추가라 `schema_version` 불변(M-1) → 지금 넣지 않아도 비용 없음 | DM §15 U-DM-20 | |
| 9 | CE DMP-9 | DM | (Could) Hint `for_failure_codes` | 수용 | DM-GD-12와 같은 제안. 이름은 CE 쪽(`for_failure_codes`)으로 통일 | DM §7.8 | HF |
| 10 | CE DMP-10 | DM | §5.5에 "의미 규칙 정본 = CE §4.3" 연결 | 수용 | 검증 코드 정본 위치 명시. 표도 CE §4.2와 맞춤 | DM §5.5 | |
| 11 | CE AMP-1 | AR | `can_place(block_id, parent_block_id, slot)` + `can_place_in_input` | 수용 | 슬롯 이름이 블록마다 겹침 | AR §3.2, §5.11 | |
| 12 | CE AMP-2 | AR | StepResult 추가 필드 8개, 인터프리터 조회 4개 | 수용 | 보이는 단계·강조·디버거·forever 목표 확인 | AR §5.11 | |
| 13 | CE AMP-3 | AR | (선택) `ProgramWorldPort.state_key()` | 수용(변형) | **필수 메서드로 격상**: D-031로 열쇠에 `tick mod L`(L = 그 보드 구름 발판 주기의 최소공배수)이 들어가는데, L은 보드만 안다 → VM이 스냅숏만으로 열쇠를 만들 수 없다 | AR §5.2, DM §6.3 | TP |
| 14 | CE AMP-4 | AR | ExecutionController `FINISHED` → `ENDING`·`SUCCEEDED`·`FAILED`, `CLOSED` 추가 | 수용 | 화면이 보고서를 열지 않고 연출·버튼을 정함. UI_UX_SPEC도 이 상태로 씀 | AR §5.11, §6.3, §6.4 | |
| 15 | CE AMP-5 | AR | `prepare(…, options: RunOptions = null)` | 수용 | `goals.evaluate` 전달(EC-G5) | AR §5.11 | |
| 16 | CE AMP-6 | AR | `pause(reason)`, `resume(reason)` | 수용 | 메뉴·포커스·아이 일시정지가 서로 덮지 않게 | AR §5.11, §6.4, §6.6 | |
| 17 | CE AMP-7 | AR | `close()`, `get_last_report()`, `is_editing_locked()`, `run_started` 신호 | 수용 | 장면 전환 정리·편집 잠금·`runs_total` | AR §5.11, §6.4, §6.6 | |
| 18 | CE AMP-8 | AR | CommandDispatcher가 `present_outcome`·`cancel`·`sync_to`·`set_speed` 전달 + `outcome_presented` | 수용 | 컨트롤러가 표현 포트를 직접 들지 않음 | AR §5.11, §6.3, §6.4 | |
| 19 | CE AMP-9 | AR | `presentation/editor/**` → 인터프리터·디스패처·시뮬레이션·월드 포트 참조 금지 규칙 | 수용 | REQ-BLOCK-040 자동 검사 | AR §2.4 R-14 | ED |

### 1.2 MODULE_SYSTEM §14.2·§14.3 (B2) — 22건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 20 | MS DMP-1 | DM | 보고 코드 계열 `JSON_`·`FILE_`·`HOOK_`·`CORE_` 추가, 개별 코드 정본 = MS §3.4 | 수용 | 기존 10계열에 안 맞음. 공통 스키마 코드 `<F>_*`도 함께 적음 | DM §13 | |
| 21 | MS DMP-2 | DM | 보고 필드 `issues[].phase`·`details`, `modules[].issues_truncated`·`load_order`, 머리 `profile`·`mode`·`sources[]`, CLI `validator` 머리 | 수용 | 런타임 문제 구분·결정적 정렬·CI 판정. 선택 필드라 버전 유지 | DM §13 | |
| 22 | MS DMP-3 | DM | 한도: 모듈 파일 4,096개, JSON 중첩 깊이 64 | 수용 | 자원 고갈·스택 방지 | DM §1.5 | |
| 23 | MS DMP-4 | DM | `asset_keys.json` 항목 `module_scene_dependency: bool` | 수용 | REQ-MOD-002 Core 공용 자원 허용 목록. 겸해서 `boko.asset_keys` 형식을 처음으로 정의(이전에는 정규식뿐) | DM §1.6 | |
| 24 | MS DMP-5 | DM | S-5·S-6 검사 시점 = CI(FULL) + 훅 첫 생성 시, 부팅은 스크립트를 로드하지 않음, 런타임 실패 = 그 훅만 끔 | 수용 | BRIEF §8 B2 실측("`load()`만 해도 `_static_init` 실행"), AR §5.12.4와 일치 | DM §9.5 | |
| 25 | MS DMP-6 | DM | §13 예시 `LOC_MISSING_KEY` 심각도 warning → error | 수용 | §3.1 규칙(ko·en 누락 = 오류)과 충돌. 예시를 `ja` 경고 + ko 오류로 고침 | DM §13 | |
| 26 | MS DMP-7 | DM | ko·en 누락 오류를 신뢰 수준과 무관하게 | 수용 | PRD REQ-MOD-035(구분 없음). 원문 축소 방지 | DM §3.1, §9.2 | |
| 27 | MS DMP-8 | DM | U-DM-09 세부(부팅 미등록일 때만 간주, 런타임 `unavailable` 제외, 저장 기록 우선) | 수용 | MS §5.5, GAME_DESIGN §6(기본안 동의) | DM §8.4 | |
| 28 | MS DMP-9 | DM | §1.1에 `boko.module_script_rules`(`core/data/modules/module_script_rules.json`) | 수용 | `tools/**`는 내보내기에서 빠짐 → 부팅·런타임·CI가 같은 파일을 읽으려면 Core 데이터 | DM §1.1 | |
| 29 | MS DMP-10 | DM | §9.4 금지 파일 목록 보강(셰이더·`.gdc`·`.pck`·`.zip`·실행 파일, 이름 규칙) | 수용(변형) | **D-033: 허용·금지 목록 정본은 MS §2.1, 다시 적지 않는다** → DM §9.4는 요지(셰이더·폰트·네이티브 코드 금지)와 인용만 두고 목록 복제는 하지 않음 | DM §9.4 | |
| 30 | MS DMP-11 | DM | (선택) `progress.worlds[id].module_version_seen` | 수용 | 콘텐츠 마이그레이션 대비. 선택 필드 | DM §12.3 | |
| 31 | MS DMP-12 | DM | R-7 보충: 기본값이 `null`인 선택 필드는 null 허용 | 수용 | 대조 스크립트가 찾은 모호성(MS §13.3) | DM §1.2 R-7 | |
| 32 | MS DMP-13 | DM | §6.4·`mechanics.json`에 `timed_platform` 행(파라미터 범위·`allowed_tiles`·상태·감지·`since_core`) | 수용 | D-031이 BRIEF에만 있었음. 범위 확정: `period` 2~8, `solid_ticks` 1~`period`−1, `phase` 0~`period`−1(MS 추정 규칙보다 좁힘 — 늘 있거나 늘 없는 퇴화 발판 금지) | DM §6.2 CycleSpec, §6.3, §6.4, §7.4 | TP |
| 33 | MS AP-1 | AR | 허용 식별자 목록을 `core/data/modules/module_script_rules.json`로 + `hook_bases` | 수용 | `tools/**` 내보내기 제외 | AR §5.12.3, §10.1 | |
| 34 | MS AP-2 | AR | `core/application/module/**`·`core/infrastructure/module/**`에서 `Expression`·`str_to_var`·`bytes_to_var_with_objects`·`JSON.to_native(…, true)` 금지 | 수용 | 데이터 안 코드 문자열 비실행(REQ-MOD-043) | AR §2.3, §2.4 R-15 | |
| 35 | MS AP-3 | AR | `camera_preset`·`tile_style`·emote 목록을 Core 데이터 파일로 | 수용 | 검증기가 문서가 아니라 데이터로 검사. DM-UX-12와 합쳐 `core/data/presentation/presets.json`(`boko.presets`) | AR §10.1, §12, DM §1.1, §7.12 | PR |
| 36 | MS AP-4 | AR | 새 포트 `ModuleProbePort` + `godot_module_probe.gd`, `SceneInspection`에 노드 경로·타입 | 수용 | tools는 presentation을, application은 ResourceLoader를 못 씀. 훅 기반 확인은 `hook_bases` **경로 문자열**로 비교 → infrastructure가 presentation 클래스를 참조하지 않는다 | AR §5.5, §5.13, §3.3 | |
| 37 | MS AP-5 | AR | HookHost 파사드 사용량 상한(H-5)·훅 호출 시간 측정(H-6) | 수용 | 샌드박스 부재 보완 | AR §5.12 | |
| 38 | MS AP-6 | AR | `AppConfig`에 `module_filter`·`include_filter_dependencies`·`start_route`·`dev_save`·`dev_unlock_all`(디버그만) | 수용 | 월드 단독 실행(REQ-MOD-015) | AR §4.2 | |
| 39 | MS AP-7 | AR | 새 클래스 목록 반영 | 수용 | MS §5 | AR §3.3 | |
| 40 | MS AP-8 | AR | U-AR-05를 실측 해결로, §11.2 방어선 2 "추정" → "실측" | 수용 | BRIEF §8 B2 실측 | AR §15, §11.2 | |
| 41 | MS AP-9 | AR | CI에 `check_core_untouched.sh`·Phase 5+ 리허설 작업 | 수용 | Phase 5 게이트 자동 판정 | AR §10.1, §13 | |

### 1.3 UI_UX_SPEC §12.2·§12.4 · ADR-0020 (B4) — 16건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 42 | DM-UX-01 | DM | Settings `display.ui_scale_auto: bool = true` | 수용 | D-036 | DM §12.4 | |
| 43 | DM-UX-02 | DM | `accessibility.color_patterns` | 수용 | 색각 보조(REQ-UI-801) | DM §12.4 | |
| 44 | DM-UX-03 | DM | `accessibility.read_aloud` | 수용 | REQ-UI-809(Could). 값 자리만 — 기능 채택은 사용자(Q-20) | DM §12.4 | |
| 45 | DM-UX-04 | DM | SaveData `ui_state{seen_blocks, seen_tips, tutorial_done}` | 수용 | 프로필마다 달라야 하므로 save. 선택 필드 | DM §12.3 | |
| 46 | DM-UX-05 | DM | `display.ui_scale` 설명(범위 유지, 화면 선택지 0.85·1.0·1.25·1.5) | 수용(변형) | **D-036 갱신(UI 배율 하한 1.0)**에 맞춰 범위를 0.75~1.5 → **1.0~1.5**, 선택지 1.0·1.25·1.5(+자동)로 줄이고, 수동 배율 = `max(자동, 수동)`으로 정해 지원 해상도에서 실제 64 px 이상을 보장 | DM §12.4, AR §3.1 | |
| 47 | DM-UX-06 | DM | `accessibility.sticky_drag` | 수용 | 손 정밀도(Could) | DM §12.4 | |
| 48 | DM-UX-07 | DM | `gameplay.allow_camera_rotate=false`, `show_trail=true` | 수용 | GAME_DESIGN "돌려 보기 기본 끔" | DM §12.4 | |
| 49 | DM-UX-08 | DM | 새 묶음 `parental.break_reminder_min` | 수용 | REQ-SAFE-803(Could) | DM §12.4 | |
| 50 | DM-UX-09 | DM | "진행 처음부터" 때 `slot_1.reset-<unix>.json` 보관(최근 1개) | 수용 | 되돌릴 수 없는 유일한 동작의 안전망 | DM §12.1, §12.5 | |
| 51 | DM-UX-10 | DM | RewardGrant `xp_breakdown`(또는 `persistence_bonus`) | 수용 | 보상 화면 "끈기 +5". DM-GD-04와 합쳐 `xp_breakdown`·`coins_breakdown` | DM §11.1 | RG |
| 52 | DM-UX-11 | DM | 키 영역 예약 접두 추가(`core.brand.*`·`core.unlock.*`·`core.parent.*`·`core.editor.*`·`core.debug.*`…) + `core.sfx.*`는 오디오 키 | 수용 | 키 충돌 방지. 자산 키 접두(`core.sfx`·`core.fx`·`core.mesh`·`core.rig`·`core.visual`)를 번역 키에서 예약 제외 | DM §3.2 | |
| 53 | DM-UX-12 | DM | `camera_preset`·`highlight.ui`·`map_anchor`·`emote` 값 목록을 DM에 링크 | 수용 | MS AP-3과 합쳐 값의 런타임 정본 = `presets.json`, 값 정의 = UI_UX_SPEC | DM §1.1, §7.12, §8.2, §8.2.2 | PR |
| 54 | DM-UX-13 | DM | 구름 발판 상태 변화 이벤트 + `BoardSnapshot.tick` | 수용 | `entity_state_changed{cause: tick}`(파생 상태 `solid`/`gone`), `SenseResult.tick` | DM §10.2, §10.3, §10.5 | TP |
| 55 | UX-AR-1 | AR | (BP-UX-4·ADR-0020 후속 2, D-037) 퍼즐 3D = CodingEditorScreen의 SubViewport, 퍼즐 중 `ContentRoot` 비움 | 수용 | D-037 | AR §7.1, §7.2, §6.2, §15 U-AR-02 | |
| 56 | UX-AR-2 | AR | (ADR-0020 후속 2, D-036) UIManager 책임에 UI 배율 자동·레이아웃 모드 통지 | 수용 | D-036 | AR §3.1 | |
| 57 | UX-AR-3 | AR | (UI_UX §6.15·§12.4 ④) 구름 발판 판정 순수 함수를 화면이 재사용 | 수용 | 규칙 중복 방지. `TimedPlatformRule`(domain 정적 함수)을 presentation이 읽기로 호출(AR §2.3 허용 범위) | AR §5.2, DM §6.3 | TP |

### 1.4 GAME_DESIGN §12.3 (B3) — 13건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 58 | DM-GD-01 | DM | `timed_platform` 보완: `allowed_tiles: [void]`, 서 있는 동안 사라지면 `fell_void`(다음 명령 시작 때), 상태 변화 이벤트 | 수용 | D-031 "틱이 넘어가는 시점" = SIM-G1 "명령 시작 때 `tick += 1`"이므로 두 표현은 같은 순간. 정확한 순서를 DM §6.3 TP-3에 고정 | DM §6.3, §6.4, §10.3, §10.6 | TP |
| 59 | DM-GD-02 | DM | `StageProgress.coins_collected` — 스테이지 코인을 엔티티당 1회 지갑에 | 수용 | U-CE-07 결정(GAME_DESIGN §7.4). 계산 입력으로 `StageResult.coins_collected` 추가 | DM §10.9, §11.1, §12.3 | |
| 60 | DM-GD-03 | DM | 허브 수집품(바람방울) `HubSpec.collectibles`·`WorldProgress.hub_collectibles`·업적 조건·통계 | **보류** | 기능 채택이 사용자 질문 Q-GD-09("넣을까요?")에 걸려 있다. 선택 필드 추가라 승인 뒤 넣어도 `schema_version` 불변 | DM §15 U-DM-18 | |
| 61 | DM-GD-04 | DM | `rewards.json` `persistence_bonus{xp:5}` + RewardGrant 구분 | 수용 | U-DM-08 결정. 계산은 이전 기록(`attempts ≥ 1 ∧ 미완료`)만으로 가능 | DM §11, §11.1 | RG |
| 62 | DM-GD-05 | DM | `HubSpec.state_props[{node, visible_when}]` | 수용 | 허브 변화를 스크립트 없이 데이터로(D-030) | DM §8.2.2 | |
| 63 | DM-GD-06 | DM | `StagePresentation.fog_radius`(표현 전용) | 수용 | W3 안개. 시뮬레이션·감지와 무관함을 명시 | DM §7.12 | |
| 64 | DM-GD-07 | DM | `xp_levels.json` `levels[].reward`·`title_key` | 수용 | 레벨 업 보상·칭호 | DM §11, §11.1 | |
| 65 | DM-GD-08 | DM | (v1.1 후보) `StageDefinition.variants` — 여러 보드에서 모두 성공 | **보류** | 제안자 스스로 v1 범위 밖으로 표기. 평가·UI·검증 전체에 영향 → 사용자·Queen 결정 | DM §15 U-DM-19 | |
| 66 | DM-GD-09 | DM·AR | 꾸미기 `visual.socket`(+`face`) + CharacterRig 소켓 `face` | 수용 | 얼굴 장식 자리 | DM §11.2, AR §9.1 | |
| 67 | DM-GD-10 | DM | `Palette.input_limits{"<block_id>.<input>": {min,max}}` | 수용 | 튜토리얼 숫자 칩 단순화. `x_input_limits` 대체 | DM §7.6 | |
| 68 | DM-GD-11 | DM | asset_keys 항목 추가(NPC 리그 5종·탱글이·액세서리·꾸미기 메시·`core.visual.timed_platform`) | 수용 | 값은 GAME_DESIGN, 형식은 DM §1.6. `core.visual.timed_platform`은 §6.4 행에 씀 | DM §1.6, §6.4 | |
| 69 | DM-GD-12 | DM | `Hint.for_failures`(선택) | 수용 | CE DMP-9와 같은 것. 이름 `for_failure_codes` | DM §7.8 | HF |
| 70 | DM-GD-13 | DM | `StageProgress.process_stamps` | 수용 | 탐험 일지 도장. 입력으로 `StageResult.fixed_after_failure` 추가(CE §12.2 지표) | DM §10.9, §12.3 | |

### 1.5 TEST_PLAN §9.3 (B5) — 5건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 71 | AP-TP-1 | AR | `tests/`에 `scenario/`·`ui/`·`fixtures/ci_selftest/`(`.gdignore`)·`fixtures/i18n_check/`(`.gdignore`), `docs/quality/`에 `defects/`·`playtest/`·`checklists/` | 수용 | TEST_PLAN §1·§3·§7·§8 | AR §10.1, §10.2 | |
| 72 | AP-TP-2 | AR | `AppConfig.random_seed` | 수용 | presentation 난수 단일 출처(결정성 DT-4) | AR §4.2 | |
| 73 | AP-TP-3 | ADR-0002 | GdUnit4 명령에 `-c`, V6 = suite별 `<testcase>` 요소 수 | 수용 | BRIEF §8 B5 실측(fail-fast) | ADR-0002 개정 줄, AR §2.4 | |
| 74 | AP-TP-4 | AR | CE AMP-9 채택 시 LC 견본 1쌍(LC-T16) | 수용 | AMP-9와 같은 것 | AR §2.4 | ED |
| 75 | AP-TP-5 | AR | ResourceManager `list_scope()`·로드 횟수 카운터 | 수용 | AP-PP-4와 같은 것 | AR §5.9, §7.3 | RM |

### 1.6 PERFORMANCE_PLAN §12.3 (B5) — 5건

| # | ID | 대상 | 요지 | 결정 | 사유 | 반영 위치 | 묶음 |
|---|---|---|---|---|---|---|---|
| 76 | AP-PP-1 | AR | `presentation/app/debug/`(PerfSampler·성능 오버레이, `DebugRoot` 자식) | 수용 | 계측 코드 자리 | AR §7.1, §10.1 | |
| 77 | AP-PP-2 | AR | `--perf-marks`는 릴리스에서도 허용, `--bench=`·`--bench-out=`은 `bench` 기능 태그 빌드만 | 수용 | 릴리스 부팅 시간 측정 | AR §8 | |
| 78 | AP-PP-4 | AR | ResourceManager 범위별 로드 카운터·`list_scope()`(디버그·벤치) | 수용 | "재로드 0"·"이전 월드 참조 0" 판정 | AR §5.9, §7.3 | RM |
| 79 | AP-PP-5 | AR | 내보내기 프리셋 `bench_windows`·`bench_linux`·`bench_macos` | 수용 | U-PP-12(`tests/performance/` 포함·`bench` 태그)도 함께 | AR §10.2 | BX |
| 80 | AP-PP-6 | DM | `display.quality` 값의 뜻 = PERFORMANCE_PLAN §6 링크 | 수용 | 정본 위치 | DM §12.4 | |

### 1.7 보류 3건 — Queen이 결정할 것

| ID | 무엇을 정해야 하나 | 통합자 의견 |
|---|---|---|
| CE DMP-8 | D-018 "즉시 실행" 채택 여부(사용자 Q-08). 채택 시 `RunReport.started_by` 값 `instant` + `exploration: bool` 추가 | 채택되면 그대로 수용(선택 값 추가, 버전 불변). 미채택이면 기각 |
| DM-GD-03 | 허브 수집품 "바람방울" 채택 여부(사용자 Q-GD-09) | 채택되면 `HubSpec.collectibles`·`WorldProgress.hub_collectibles`·업적 조건 `hub_collectibles_total`·`stats.hub_collectibles_total`를 GAME_DESIGN 제안 그대로 수용 |
| DM-GD-08 | 보드 변형(`variants`) — v1 범위에 넣을지 | v1.1 이후 별도 ADR 권장(평가·UI·검증·별점 모두 바뀜) |

## 2. 제안이 아닌 정합 작업

### 2.1 다른 문서가 이미 정한 DM·AR 미결정 — 해소 반영 (제안 수에 넣지 않음)

| 미결정 | 결정한 곳 | 반영 |
|---|---|---|
| U-DM-01 `sense_blocked` 범위 | CE §8.3 K-1 | DM §6.3, §15 해소 |
| U-DM-02 부딪힘 = 경고 | CE §8.4 SIM-M6, D-032 | DM §6.3, §15 해소 |
| U-DM-03 코인 자동 수집 + 지갑 엔티티당 1회 | CE §8.6, GAME_DESIGN §7.4·§12.1 | DM §6.4, §11.1, §15 해소 |
| U-DM-04 보드 크기 | GAME_DESIGN §12.1, D-038 | DM §1.5(스키마 16×16, 콘텐츠 W1 ≤ 8×8·그 밖 ≤ 12×12), §15 해소 |
| U-DM-07 정수 범위 | CE §5.8 K-10 | §15 해소 |
| U-DM-08 실패·힌트 영향 | GAME_DESIGN §12.1, D-026·D-038 | DM §11.1, §15 해소 |
| U-DM-09 없는 모듈 잠금 조건 | MS §5.5, GAME_DESIGN 동의 | DM §8.4(MS DMP-8), §15 해소 |
| U-DM-10 중복 키 검사 시점 | MS §3.5.4, D-034 | DM §1.2 R-6, §15 해소 |
| U-DM-12 `goals.evaluate` 기본 | CE EC-G4, GAME_DESIGN | DM §7.5, §15 해소 |
| U-DM-13 실행 한도 값 | CE §7.1 | DM §7.11(CE DMP-7), §15 해소 |
| U-DM-14 `repeat_forever` 목표 확인 시점 | CE §5.10 | DM §7.5, §15 해소 |
| U-DM-16 / U-AR-12 번역 도메인 | MS §7.3, D-034 | DM §3, AR §5.7, §15 해소 |
| U-AR-02 퍼즐 3D 배치 | ADR-0020, D-037 | AR §7, §15 해소 |
| U-AR-05 씬 로드 시 코드 실행 | MS E-1~E-3, BRIEF §8 | AR §11.2, §15 해소 |

### 2.2 BRIEF Stage B 결정과 정본 문구 정합

| BRIEF | 정본에서 어긋났던 곳 | 반영 |
|---|---|---|
| D-029 유일한 Autoload `App` | AR §16 BP-AR-4가 "제안"으로 남음 | AR §16 "채택됨", 머리 표 |
| D-030 builtin 씬도 스크립트 금지, unlock·순서는 world.json | DM §16 BP-DM-2·3, AR §16 BP-AR-2가 "제안"으로 남음. AR §1.1 그림 "modules = 스크립트 없음" | DM §16·AR §16 "채택됨", AR §1.1 |
| D-031 `tick`·`timed_platform` | DM·AR에 없음 | DM §6(CycleSpec·TP-1~TP-8·행), §7.4, §10.2·10.3·10.5·10.6, AR §5.2·§13 |
| D-032 경고/실패 구분 | DM §10.6에 `endless_loop` 없음 | DM §10.6 |
| D-033 모듈 파일 허용·금지 정본 = MS §2.1, 셰이더·폰트 금지 | DM §9.4가 따로 목록을 가짐, 셰이더·폰트 언급 없음 | DM §9.4, AR §11.2 |
| D-034 어휘 검사 단계, 번역 = 메인 도메인 | DM R-6 "부팅 검증 + CLI 항상" | DM §1.2 R-6, §3, AR §6.1, §5.7 |
| D-035 문구 톤 | DM §3.3 예시 힌트 해요체, AR §8·§14 예시 | DM §3.2·§3.3 예시, AR §8·§14 예시를 반말로 |
| D-036 UI 배율 자동 | Settings에 자동 없음, AR §3.1 UIManager | DM §12.4, AR §3.1 |
| D-037 퍼즐 3D = SubViewport | AR §7.2 "미결정 U-AR-02" | AR §6.2, §7.1, §7.2 |
| D-031 갱신(Queen, U-DM-17 결정) | 통합 초안의 "감지 = 현재 틱" | DM §6.3 TP-5(`sense_blocked` = `tick + 1`, `sense_item`·`sense_goal` = 현재), §10.2 `SenseResult.tick` = 기준 틱, §15 U-DM-17 해소, §16 BP-DM-8 채택됨 |
| D-036 갱신(UI 배율 하한 1.0, 64 px = 1080p 기준 논리 px) | DM §12.4 `ui_scale` 0.75~1.5·선택지 0.85 | DM §12.4 범위 1.0~1.5·선택지 1.0·1.25·1.5, 수동 = `max(자동, 수동)`, AR §3.1 |
| D-012 갱신(키 예시 `.stage.s01`) | DM §16 BP-DM-1 | "채택됨" 확인 |
| D-038 콘텐츠 기본안(보드·별점) | DM §1.5, §7.7 | DM §1.5 콘텐츠 상한, §7.7 기본 공식이 D-038과 같음을 명시 |
| §8 B2(load = 코드 실행) | DM §9.5 S-5·S-6 "부팅(로드 후)" | DM §9.5 |
| §8 B4(SubViewportContainer 함정) | AR §7.2 ① 방식 | AR §7.2 |
| §8 B5(GdUnit4 `-c`) | ADR-0002 §2 명령 | ADR-0002 개정 줄, AR §2.4 CI 순서 |

### 2.3 통합 중 찾은 정본 모순 (INT)

| # | 내용 | 처리 |
|---|---|---|
| INT-1 | AR §3.2는 `HeadlessRunner`를 **domain**에 두었는데, CE §6.7·MS §3.7은 HeadlessRunner가 `ExecutionController.tick()`(application)을 `InstantPresenter`·가짜 시계로 돌린다고 정했다. domain은 application을 참조할 수 없다(AR §2.3) | `HeadlessRunner`를 `core/application/coding/headless_runner.gd`로 옮기고, 같이 쓰는 `InstantPresenter`(CommandPresenterPort 구현, Node 없음)와 `VirtualClock`(ClockPort 구현, OS 시간 없음)을 **제품 코드**(application/coding)로 둠 — CLI 검증기·StageSolutionChecker가 `tests/support/`를 쓸 수 없기 때문. 시그니처는 MS §3.7 요청대로 `run(stage, program, limits) -> RunReport`. AR §3.2·§4.5·§10.1, DM §14, ADR-0004·0011 개정 |
| INT-2 | DM §1.1이 `boko.asset_keys`의 정의 절을 §1.6이라 했으나 §1.6에는 키 정규식만 있었다 | DM §1.6에 형식 표 추가(MS DMP-4와 함께) |
| INT-3 | DM·AR 곳곳에 "B4 품질"(TEST_PLAN·PERFORMANCE_PLAN 작성자)이라 적혀 있었다. BRIEF §6은 품질 = B5, UI/UX = B4 | DM 머리, AR 머리·§1.2·§7.3의 작성자 표기를 B5로 |

## 3. 대상 밖 제안 (이 작업자가 처리하지 않음)

| ID | 대상 | 넘길 곳 |
|---|---|---|
| AP-TP-6 | `.gitignore`(`build/` 무시, `docs/phase-reports/evidence/` 커밋) | Queen |
| AP-PP-3 | CODING_ENGINE §6.7 `tick()` 시간 상한 2.0 ms 병행 | B1 / Queen |
| MSP-PP-1 | MODULE_SYSTEM §3.10 메시·텍스처 경고 코드 | B2 / Queen |

## 4. ADR 정합

| ADR | 추가한 개정 줄 요지 |
|---|---|
| ADR-0002 | GdUnit4 명령에 `-c` 필수, V6 = suite별 `<testcase>` 요소 수(BRIEF §8 B5, ADR-0021), TEST_PLAN 작성자 B5 |
| ADR-0003 | 계층 검사 규칙 R-14(편집기 → 실행 엔진 참조 금지)·R-15(모듈 처리 코드의 코드 문자열 실행 API 금지), 허용 식별자 목록 위치 `core/data/modules/` |
| ADR-0004 | D-031: `tick`이 판정에 쓰임(구름 발판), `state_key()` 필수, HeadlessRunner는 application(INT-1) |
| ADR-0005 | 실행 상태 `ENDING`·`SUCCEEDED`·`FAILED`·`CLOSED`, 한도 값 CE §7.1, `endless_loop` 조기 감지, StepResult 필드 |
| ADR-0006 | D-008 개정·D-030·`load()` 시 코드 실행(S-5·S-6은 CI + 첫 생성, 런타임 실패는 훅만 끔), D-033(셰이더·폰트 금지, 목록 정본 MS §2.1), D-034, 메커닉 17 → 18종, 규칙 파일 `core/data/modules/`, `ModuleProbePort` |
| ADR-0007 | 보호자 "진행 처음부터" 보관 파일 `slot_1.reset-<unix>.json`, 선택 필드 추가는 버전 불변 |
| ADR-0008 | U-AR-12 해소(메인 도메인 + 출처별 Translation, D-034), ko·en 필수는 신뢰 수준 무관, 문구 톤 D-035 |
| ADR-0009 | D-029 채택, ExecutionController `run_started`는 EventManager 이벤트가 아님, `AppConfig` 필드 |
| ADR-0010 | 소켓 `face`, 퍼즐 3D가 `own_world_3d` SubViewport(D-037), `core.visual.timed_platform` |
| ADR-0011 | 새 경로(`core/data/modules`·`core/data/presentation`·`presentation/app/debug`·`tests/scenario`·`tests/ui`·`tests/fixtures/ci_selftest`·`tests/fixtures/i18n_check`), 벤치 내보내기 프리셋, HeadlessRunner 위치 |

## 5. 역방향 정합 목록 (제안을 낸 문서 쪽 — Queen이 처리)

§6 끝의 Queen 보고에 같은 목록을 요약했다. 상세:

| 문서 | 절 | 바꿀 내용 |
|---|---|---|
| CODING_ENGINE | §14.3 DMP-1~7·9·10, §14.4 AMP-1~9 | "반영됨(DATA_MODEL v0.3 §… / ARCHITECTURE v0.3 §…)" 표시. DMP-8은 "보류(Q-08)" |
| CODING_ENGINE | §5.9 열쇠 표 | "`tick` 제외(v1에는 시간 메커닉이 없다)" → "`tick mod L`(L = 구름 발판 주기의 최소공배수, 없으면 1) 포함 — `ProgramWorldPort.state_key()`(AR §5.2, DM §6.3 TP-7)". 증명 요지 문장도 tick 포함으로 |
| CODING_ENGINE | §8.2 SIM-G1 | "v1에서 `tick`은 어떤 판정에도 쓰지 않는다" 삭제 → 구름 발판 판정(DM §6.3 TP-1~TP-6) |
| CODING_ENGINE | §8.4 `wait` | "v1에는 시간에 따라 바뀌는 메커닉이 없으므로 tick만 오른다" → 구름 발판 상태가 바뀔 수 있음(REQ-BLOCK-009 검증을 구름 발판으로) |
| CODING_ENGINE | §8.3·§8.4·§8.6·§8.8 | 구름 발판 줄 추가: `sense_blocked` = **다음 이동이 판정될 틱(`tick + 1`) 기준**으로 앞 칸의 발판이 `gone`이면 `void`(entity_id = 발판, BRIEF D-031 갱신·DM §6.3 TP-5), `sense_item`·`sense_goal`은 현재 상태, 들어가기·점프 착지 = 새 틱 기준, 서 있는 동안 사라짐 = 명령 시작 때 `actor_fell{by_command: vanish}` → `fell_void`(DM §6.3 TP-3), 상태 변화 이벤트 `entity_state_changed{cause: tick}` |
| CODING_ENGINE | §10.3 | 변형 키 `core.fail.fell_void.vanish`("구름이 사라져서 보코가 떨어졌어") 줄 추가, §9.3 `core.debug.sense.blocked.void`에 틱 인수(`{tick}`) |
| CODING_ENGINE | §3·§4.2 | 팔레트 `input_limits`(DM §7.6) — 편집기 칩 숨김·검증 `param_out_of_range` 범위에 반영 |
| CODING_ENGINE | §14.2 U-CE-11 | "v1 없음" → "D-031로 해소(`timed_platform`)" |
| CODING_ENGINE | §14.1·§0 등 "`HeadlessRunner`(AR §3.2)" | 위치가 application(`core/application/coding/headless_runner.gd`)이고 `InstantPresenter`·`VirtualClock`이 제품 코드임을 반영(INT-1) |
| MODULE_SYSTEM | §14.2 DMP-1~13, §14.3 AP-1~9 | "반영됨(…)" 표시. DMP-10은 "D-033에 따라 DM은 MS §2.1 인용" |
| MODULE_SYSTEM | §3.4.6 `STAGE_BAD_ENTITY_PARAM`·§3.9 | 추정 범위 → 확정 범위: `period` 2~8, `solid_ticks` 1~`period`−1, `phase` 0~`period`−1(DM §6.4). `timed_platform`에 `state`를 주면 `STAGE_BAD_ENTITY_STATE`(파생 상태, DM §7.4). "DATA_MODEL §6.4 표에는 아직 이 행이 없다" 문장 삭제 |
| MODULE_SYSTEM | §12.3 MT-146 | 범위 확정 반영(현재 견본 `solid_ticks: 0`·`phase: -1`은 확정 범위로도 오류 — 그대로 유효), "늘 있음"(`solid_ticks = period`) 견본 1개 추가 권장 |
| MODULE_SYSTEM | §3.6.1 끝 "DATA_MODEL과의 차이 정리" | 차이 해소됨(DM §9.5 v0.3) |
| MODULE_SYSTEM | §3.8 끝 `LOC_MISSING_KEY` 예시 문장 | 해소됨(DM §13 v0.3) |
| MODULE_SYSTEM | §3.7 "HeadlessRunner 공개 시그니처는 CODING_ENGINE에 아직 없다" | AR §3.2 v0.3에 `run(stage, program, limits) -> RunReport`로 정함 |
| MODULE_SYSTEM | §3.6.3·§3.4.6 `camera_preset`·emote·`map_anchor`·`highlight.ui` 검사 | 값 출처 = `core/data/presentation/presets.json`(DM §1.1·§7.12) |
| MODULE_SYSTEM | §14.5 REQ-MOD-035 메모 | DM이 PRD를 따르도록 바뀜(DM §3.1·§9.2) — PRD 쪽 조치 불필요 |
| UI_UX_SPEC | §12.2 DM-UX-01~13, §12.3 BP-UX-4 | "반영됨(DATA_MODEL v0.3 §… / ARCHITECTURE v0.3 §7)" 표시 |
| UI_UX_SPEC | §6.15 표 "감지와 같은 기준" 줄 | "`sense_blocked`는 현재 틱 기준" → **다음 틱(`tick + 1`) 기준**(BRIEF D-031 갱신). 조건 설명 말풍선도 "앞으로 가면 구름이 없어서 '예'" 쪽으로(`SenseResult.tick` = 기준 틱) |
| UI_UX_SPEC | §4.2 3항·§8 글자 크기·UI 배율 줄·§12.2 DM-UX-05 | 수동 UI 배율 0.85 선택지 삭제 — D-036 하한 1.0, DM §12.4 범위 1.0~1.5·선택지 1.0·1.25·1.5(+자동), 수동 = `max(자동, 수동)`. "수동 4단계" → 3단계 |
| UI_UX_SPEC | §6.15 "자료" 문단 | 이벤트 이름 확정: `entity_state_changed{entity_type: timed_platform, from_state, to_state ∈ {solid, gone}, cause: tick}`, `BoardSnapshot.tick`, `SenseResult.tick`, 순수 함수 `TimedPlatformRule.is_solid(params, tick)`(DM §6.3 TP-8) |
| UI_UX_SPEC | §4.6 "씬 구조 영향 — A2 문서 수정 필요" | AR §7.1·§7.2 v0.3에 반영됨 |
| GAME_DESIGN | §12.3 DM-GD-01·02·04~07·09~13 | "반영됨" 표시. DM-GD-03·08은 "보류(Q-GD-09 / v1.1)" |
| GAME_DESIGN | DM-GD-01·BP-GD-01, W1 `adventure_island.md` §5.3 R14·Q-W1-01 | "미확정" → 엄격 해석 확정(DM §6.3 TP-3, D-031). 시뮬레이터의 반복 열쇠 `tick % (period의 곱)` → 최소공배수로 바꾸면 정본과 같다(곱도 L의 배수라 결과는 같음 — 고칠 필요는 없음) |
| GAME_DESIGN | §7.4 보상 표 "제안 DM-GD-04"·"DM-GD-02 제안" | 확정(DM §11.1 규칙 8·9) |
| TEST_PLAN | §9.3 AP-TP-1~5 | "반영됨(ARCHITECTURE v0.3 §…, ADR-0002 개정)" |
| TEST_PLAN | IT-CE-12 등 | 이벤트 이름 `entity_state_changed{cause: tick}` 확정 |
| TEST_PLAN | §2.x LC 표 | AR §2.4 R-14(편집기 → 실행 엔진)·R-15(모듈 처리 코드의 `Expression`·`str_to_var` 등) 견본 쌍을 LC-T16(·LC-T17)로 등록(AP-TP-4 채택) |
| TEST_PLAN | 구름 발판 감지 | `sense_blocked`가 `tick + 1` 기준인지 확인하는 단위 케이스(감지 "아니요" 뒤 `move_forward`가 늘 성공) 추가 권장 |
| PERFORMANCE_PLAN | §12.3 AP-PP-1·2·4·5·6, §12.1 U-PP-12 | "반영됨(ARCHITECTURE v0.3 §… / DATA_MODEL v0.3 §12.4)" |
| PERFORMANCE_PLAN | §2.2 벤치 빌드 | 내보내기 프리셋 이름 AR §10.2 v0.3과 같음 확인 |

## 6. 자기 점검 결과

스크립트: `<scratchpad>/I1/check_integration.py`(Python 3.14, 표준 라이브러리만, 저장소 밖 스크래치) — 실행 `python3 -I check_integration.py <프로젝트 루트>`. 2026-11-28 최종본(v0.3 반영 + Queen 결정 U-DM-17·D-036 반영 뒤)에 대한 실제 출력:

```text
[참조] docs/architecture/DATA_MODEL.md: § 참조 418개 (대상별 {'DM': 233, 'PRD': 1, 'BR': 16, 'MS': 26, 'TS': 4, 'AR': 18, 'UX': 20, 'OS': 53, 'GD': 6, 'CE': 40, 'PP': 1}) — 못 찾음 0
[참조] docs/architecture/ARCHITECTURE.md: § 참조 253개 (대상별 {'AR': 114, 'PRD': 2, 'BR': 15, 'DM': 36, 'OS': 46, 'TS': 4, 'MS': 15, 'UX': 4, 'CE': 14, 'PP': 3}) — 못 찾음 1
    L1725 → BR §5.12 :: | 2026-11-28 | 0.2 | BRIEF 개정 반영: D-008 개정(§5.12 Script Hook·파사드·정적 검사·로드 순서, 계층 `module_scripts`/`module_hook
[블록] BRIEF §4 30개 · DM §4.5 표 30개 · DM §5.3 params 표 30개 · blocks.catalog.json 30개
    BRIEF vs DM §4.5: 일치
    BRIEF vs DM §5.3: 일치
    BRIEF vs catalog: 일치
[메커닉] BRIEF §5 타일 5 + 오브젝트 13 = 18 · DM §6.4 표 타일 5 + 오브젝트 13 = 18
    타일: 일치
    오브젝트: 일치
    DM §6.1 예시 JSON에 timed_platform 정의: 있음
[실패 코드] CE §10.3 종료 12 · §10.4 경고 4 / DM §10.6 종료 12 · 경고 4
    종료: 일치
    경고: 일치
    CE §7.2 한도 코드 ['call_depth_limit', 'command_limit', 'endless_loop', 'step_limit', 'time_limit'] ⊆ DM 종료 코드: True
[이벤트] CE §8 16개 · DM §10.3 16개: 일치
[감지 reason] CE §8.3 14개 · DM §10.2 14개: 일치
[검증 코드] CE §4.2 22 + §4.3 12 = 34 · DM §5.5 표 22 + 의미 목록 12
    구조: 일치
    의미: 일치
[실행 상태] CE §6.1 10개 · AR §5.11 enum 10개: 일치
[한도 기본값] CE §7.1 {'max_steps': 10000, 'max_commands': 300, 'max_call_depth': 16, 'max_run_ms': 240000, 'frame_step_budget': 200} / DM §7.11 {'max_steps': 10000, 'max_commands': 300, 'max_call_depth': 16, 'max_run_ms': 240000, 'frame_step_budget': 200}: 일치
[구름 발판] W1 스테이지 JSON의 timed_platform 2개 — DM §6.4 범위 밖 0개
```

**판독**

| 검사 | 결과 | 비고 |
|---|---|---|
| DM 안의 `§` 참조 418개 → 실제 절 | **못 찾음 0** | 대상 문서는 참조 바로 앞(40자 안, 같은 표 칸)의 문서 이름으로 판정, 없으면 자기 문서. 판정 대상: DM·AR·CE·MS·UX·GD·TP·PP·PRD·BRIEF·원문·TECH_SPIKE_REPORT 머리 번호. 원문 `§4.1-B`·`§16-15` 같은 표기는 앞 마디로 확인 |
| AR 안의 `§` 참조 253개 → 실제 절 | **못 찾음 1 = 오탐** | §17 변경 이력 0.2 줄(A2 원문 "BRIEF 개정 반영: D-008 개정(§5.12 …")의 `§5.12`는 AR 자신의 §5.12(있음)를 가리킨다 — 바로 앞에 "BRIEF" 낱말이 있어 검사기가 BRIEF로 판정. 이력 문장은 고치지 않았다 |
| 점검 중 고친 실제 모호 참조 | 9곳 | AR §3.3 표의 `(§9)`·`(§8)`·`(§7)`·`(§8.3)`×2·`(§7.10, §8)`·`(§8.5)` → `DM §…`(원래 DATA_MODEL 절을 가리켰으나 접두가 없어 AR 자신으로 읽혔다 — §8.3·§8.5·§7.10은 AR에 없는 절), AR §5.12 표·§15 U-AR-12의 자기 참조를 "이 문서 §…"로 |
| ADR-0002~0011 안의 DM·AR·CE·MS `§` 참조 110개 | 못 찾음 0 | 별도 한 줄 검사 |
| BRIEF §4 블록 30 ↔ DM §4.5 표 ↔ DM §5.3 params 표 ↔ `blocks.catalog.json` | **모두 일치(30)** | |
| BRIEF §5 메커닉 18(타일 5 + 오브젝트 13) ↔ DM §6.4 표 | **일치(18)**, DM §6.1 예시에 `timed_platform` 정의 있음 | |
| CE §10.3·§10.4 실패 코드 ↔ DM §10.6 | **종료 12·경고 4 일치**, CE §7.2 한도 코드 ⊆ DM 종료 코드 | `endless_loop`·`internal_error` 포함 |
| CE §8 이벤트 이름 ↔ DM §10.3 | **16개 일치** | `out_of_fuel`·`item_used` 포함 |
| CE §8.3 SenseResult reason ↔ DM §10.2 | **14개 일치** | `goals_met` 포함 |
| CE §4.2·§4.3 검증 코드 ↔ DM §5.5 | **구조 22·의미 12 일치(34)** | |
| CE §6.1 실행 상태 ↔ AR §5.11 enum | **10개 일치** | ENDING·SUCCEEDED·FAILED·CLOSED |
| CE §7.1 한도 기본값 ↔ DM §7.11 | **일치**(10000·300·16·240000·200) | |
| W1 스테이지의 `timed_platform` 파라미터 ↔ DM §6.4 범위 | 2개 모두 범위 안 | `period 4 · solid_ticks 2 · phase 1` |

한계: 같은 번호의 절이 자기 문서에도 있으면 "다른 문서를 가리켰는데 접두가 빠진" 참조는 잡지 못한다(위 AR §3.3의 `(§7)`·`(§8)`·`(§9)`는 사람이 표 머리를 보고 찾았다). CE 쪽 문장이 D-031 이전 내용("tick은 판정에 안 씀")인 것은 이름 집합 검사로는 드러나지 않는다 — §5 역방향 목록에 적었다.
