# Phase 5 메모 — P5-S 단계 0 (계약 고정: Core 0.2.0 자산 키 이름 · 새 선택 필드 · 월드 완료·힌트·함께 풀기 계약 · G-1′·동결 · 정본 정정) (작업자 메모, 정본 아님)

> 지시: Queen → P5-S(2026-12-11). 읽은 것: `PHASE5_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~9 · 부록 C), `docs/_shared/BRIEF.md` D-092~D-095,
> `PHASE5_SURVEY_STRUCTURE.md`(B절 · C.3 · C.5) · `PHASE5_SURVEY_TESTS.md`(A·C·D·E절) · `PHASE4_NOTES_S.md`(형식) · `PHASE4_STEP2_BRIEF.md` 2·3절,
> 고친 정본의 해당 절(MODULE_SYSTEM 3·5.5·8.3·9·10·12.3·13 · DATA_MODEL 1.6·7.2·7.8·7.12·8.2·8.2.2·8.3·11.1 · ARCHITECTURE 5.12·5.14.2·7.2·13 · UI_UX_SPEC 2·6.8~6.12·WF-03·WF-09 ·
> GAME_DESIGN 3.6·4.2.1·7.1·7.6·9 · TEST_PLAN 2.2·2.4·3.0·3.15·5.7·6.2) · 월드 파일 셋(자산 키 이름을 정할 때) · 관련 코드(WorldDefinition · StageDefinition · RewardGrant · GameManager · HubProps · ProceduralAssetLibrary · `budgets.json` · `extract_planned_tests.py` · R1 검사기).
> 기준 커밋 `d16639f`(`git merge-base --is-ancestor d16639f HEAD` 참). **단계 0만 하고 멈춘다** — 단계 1은 Queen이 diff를 본 뒤.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `d16639f`, 작업 트리 깨끗, 기준선 추출 `total=656 r4=pass` · R1·R2 종료 0 |
| A. 정본 계약(목록 1~9) | 완료 | 커밋 `b662bf4` — 아래 2절 |
| B. 코드 스텁(목록 2·3) | 완료 | 커밋 `f7a447e` — 아래 4절 |
| 검증 | 완료 | 추출 `total=657 r4=pass` · R1·R2 종료 0 · CI `20261211T133928Z-582f8cd-x06h` = 시험 실패 0, 실패 판정은 R3(창 모드 9)뿐 — 7.1절 |

## 2. 정본 정정 반영표 (PLAN 단계 0 목록 ↔ 고친 곳)

판 올림: GAME_DESIGN 0.4.5 → **0.4.6** · DATA_MODEL 0.7.10 → **0.7.11** · UI_UX_SPEC 0.4.12 → **0.4.13**(WF-03·WF-09 이력 줄) · ARCHITECTURE 0.9.14 → **0.9.15** · MODULE_SYSTEM 0.7.9 → **0.7.10** · TEST_PLAN 0.7.16 → **0.7.17**. 각 문서 제목·"작성" 칸·변경 이력 줄("Phase 5 착수 계약 … 반영 P5-S(Queen 배정)").

| 목록 | 문서 · 절 | 바꾼 것 |
|---|---|---|
| 1 자산 키 | GAME_DESIGN **9.8절(새)** · DATA_MODEL 1.6절 끝 줄 | Core 0.2.0 새 자산 키 **38** 표(이름 · 생성기 묶음·작업자 · 모양 번호 · 크기 인수 · 예산 범주(생성기 분류 · `budgets.json` 행) · `collide` 권장·충돌 모양 · 쓰는 곳·모양 지시) + 규칙 문단(이름 계약 · 범용 키 재사용 · 색 · 꼴 · 움직이는 허브 변화 · 숨기기 = `hidden_when` · 독자 IP · 표에 없는 것). DATA_MODEL 1.6절 = "0.2.0 추가분은 GAME_DESIGN 9.8절, 키 = 생성기와 같은 커밋" |
| 2 선택 필드 | DATA_MODEL 8.2.2절 StateProp · 8.2절 `completion` 행 · 7.2절 표 + 7.8절 **SolveTogether(새)** · 7.12절 · 11.1절 RewardGrant | `hidden_when`(보임 = visible_when 충족 ∧ ¬hidden_when 충족, 둘 중 하나 필수 — 둘 다 없으면 옛 코드 자리 그대로) · `completion.finale`(이야기의 마지막 월드 — 끝 화면, Q-S1) · 스테이지 `solve_together: {npc_id}`(함께 풀기 — 실패 횟수 = 시도 기록, 3 = Core 상수) · `fog_radius` 소비 계약(BoardPresenter — 타일 흐림·엔티티 숨김, Q-S4) · RewardGrant `world_completed`(메모리 필드 — Q-S2). 모든 `schema_version` 불변 |
| 2 검증 코드 | MODULE_SYSTEM 3.4절 **"P5 새 선택 필드가 내는 코드" 표(새)** · `REF_UNKNOWN_ID`·`REF_UNLOCK_TARGET_MISSING` 행 보충 | **새 코드 없음** — 157·M6·MT-164 불변(코드 수 표 갱신 불필요) |
| 3 엔딩 흐름 | UI_UX_SPEC 2.1절 #20 행·**#21 `ending`(새)** · 2.2절 흐름도 · 2.4절 **"월드 완료 흐름 · 엔딩"(새 표)** · 오프닝 표 다시 보기 행 · 6.12절 한 줄 · WF-09 행·출력 · WF-03 🎬 고르기 칸 · ARCHITECTURE 5.14.2절 코드 블록 2개 · 전이표 **T6c(새)** + T8·T10·T11 보충 · 규칙 **GM-8(새)** · 7.2절 EndingScreen | 처음 완료 1회(`world_completed` + `completion.cutscene`·`finale` 중 하나) → 보상 화면 「다음으로」·「섬으로」 = 흐름, 「다시 하기」 = 미룸 → 허브: 미션 대사 → 완료 컷신(trigger `world_complete`) → finale면 끝 화면 → 월드맵(T5). 건너뛰기·대체 카드 = 오프닝 규칙, 다시 보기 = T6c(허브에 머묾) |
| 4 힌트·함께 풀기 | UI_UX_SPEC 6.10절 보충(새 항목 셋) · ARCHITECTURE 7.2절 P5 블록 | 2단계 팔레트 빛남 · 3단계 유령 블록("따라 넣기" 띠, 차례인 유령 하나 → 삽입 커서에 탭 추가와 같은 Insert 1회) · 표시 = 지금 단계만(Q-S12) · 실패 횟수 = 시도 기록(Q-S5) · 함께 풀기(3번 → NPC 권유 → 아이가 고르면 다음 단계 열기, 이후 💡 = 🤝 다음 힌트, 정답 공개 없음) |
| 2 안개 | UI_UX_SPEC **6.16절(새)** · DATA_MODEL 7.12절 | 표현 기준 칸 · 타일 흐림 + 엔티티·깃발 숨김 · 힌트·실패 표시는 안개 위 · 움직임 줄이기 · 실행 전에도 |
| 5 G-1·G-1′·G-3 | MODULE_SYSTEM 10.3절 다시 씀 · 8.3절 표 | G-1 = `M^1 M^2`·빈 diff FAIL·Core 경계 = G-1 정의(E-7·E-11) · **G-1′(새)** `--modify`(기존 모듈만 — 삭제·추가 FAIL) · 표식 줄에 `mode=` 칸(Q-S6) · G-3 = 게이트 리허설 단계 · 복사 원본 = docs 예제(E-5 — Q-S7) · "하나의 범위로 판정하지 않음" |
| 6 동결 | MODULE_SYSTEM 10.3절 **동결 규칙 1~5(새)** · ARCHITECTURE 13절 P5 행 | Core 0.2.0 내용을 이름으로 → 0.2.0·동결 표지 → 데이터만 · 동결 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot` = Core PATCH 보고 · `tests/ tools/ docs/` = 허용·전부 나열 · W2~W4 `minimum_core_version` = 0.2.0 |
| 7 견본 ID | TEST_PLAN 5.7절 **"견본 ID 분리"(새)** | 제안 module_id **`sample_w2`**(Q-S8) · "실제 모듈이 있으면 견본 루트를 뺀다"(대신하는 실제 id 표 한 곳) · 고정 단언 → 열거 · 정리 PR |
| 8 콘텐츠 표 | TEST_PLAN 3.15절 CT-T01 행 · **"다음 월드 행 정책"(새)** · GAME_DESIGN 4.2.1절 W2~W4 행 | CT-T01 = 가로·세로 각 3~12(짧은 변 3 이상 — 표 값 `board_min [3,3]`·`board_max [12,12]`, 시험 코드 불변) · 행 = 병합 뒤 시험 PR(임시 표로 로컬 확인 → 병합 → 시험 PR → 마지막 `release_worlds` 4) · 병합 뒤 고침 = G-1′ |
| 9 MT-165 · 합계 | MODULE_SYSTEM 12.3절 M **MT-165(새)** · 개수 줄 · 9.2절 `--export-schema` · 13.1절 · 14.1절 U-MS-08 · TEST_PLAN 0.2·2.2 X11·2.4(머리·결정·M 행·합계)·3.0·5절 문구·6.2절 152·153·154 | 163 → **164케이스** · 계획 ID 656 → **657** · `--phase 5` 필수 652 → **653**(P5 8 — `MT_P5 = range(160,172)`가 MT-165를 P5로 뽑음 — 추출기 고칠 것 없음) |
| 9 E 정정 | MODULE_SYSTEM 8.3·12.3절 · TEST_PLAN 2.2·2.4·6.2절 | **E-1** MT-007 허용 차이 = 뺀 모듈을 가리키는 해금 대상 없음 경고뿐 · **E-4** MT-163 `--trust builtin` · **E-6** MT-170 = 비교기 시험(작은 입력 쌍 다섯 갈래) · **E-11** Core 경계 = G-1 정의(ARCHITECTURE 13절 P5 행) · **E-12** OD-33 = 승인(D-039) + P5 적용(D-094) — MODULE_SYSTEM 10.2절 상자·부록 A, ARCHITECTURE 1.2절 O 행·13절·부록 · **E-16** MT-165 · **E-18** X11 = MT-160~165·170·171(M = P5, 8개) · (덤 — Q-S7) **E-3** MT-002 리허설 중복 루트 빼기 · **E-5** 사본 바이트 동일 = 예제 목록 기준 · MT-171 G-1′ 갈래(새 ID 아님) |

손대지 않은 것(지시대로 또는 다른 작업자 몫): `core/data/assets/asset_keys.json`(키 = 생성기와 같은 커밋 — WA·WB) · `tests/module/content_rules.json`(행 = 병합 뒤 시험 PR) · `tools/ci/**`(판정기 G-1·G-3 행·CI 단계 = P5-T — TEST_PLAN 4.2절 판정 행도 그때) · `tools/development/run_windowed_gate.sh`의 `--phase 4` 고정(P5-T) · 월드 파일 셋(C2~C4 짝 PR) · PLAN·BRIEF(Queen 소유) · E-2(시험 준비 PR 순서 — PLAN에 이미) · E-8·E-9·E-10·E-13·E-14·E-15·E-17·E-19·E-20(작업 분해·보고서·도구 — 정본 문구는 위에서 필요한 만큼만).

- 계획 ID 전후 비교(`planned_before.json` ↔ 마지막): 더한 것 **MT-165 하나**(Phase 5 · headless · 이름 칸 없음), 지운 것 0, 기존 ID의 Phase·모드·이름·조건부 차이 0. Phase별 P1 118 · P2 9 · P3 301 · P4 217 · **P5 8** · P6 3 · P8 1.

## 3. 자산 키 표 위치와 근거

- **위치 = GAME_DESIGN 9.8절**(아트 디렉션 아래). 근거: DATA_MODEL 1.6절이 "초기 키 목록(값)은 GAME_DESIGN과 UI_UX_SPEC이 채운다"고 이미 정했다(DATA_MODEL은 형식, 값은 GAME_DESIGN) — P4의 NPC 리그·액세서리·꾸미기 키도 같은 길(DM-GD-11). 예산·충돌·색 규칙이 9.5절(예산)·9.3절(색)·9.6절(실루엣) 바로 옆이라 아트 작업자가 한 곳에서 본다. DATA_MODEL 1.6절에는 가리키는 줄만.
- 수량 **38**(D-094 "약 40"): 상징 소품 26(공장 9 · 숲 8 · 우주 9 — Q-P5-5 "월드당 6~10") · NPC 액세서리 6(Q-P5-8) · 월드 모자 3(Q-P5-15) · 효과 3(반딧불·비눗방울·별가루 — "필요하면 core.fx"). 범용 키(나무·바위·섬·다리·구름·울타리·집·광장·연못·정거장·리본·게시판 …)는 새 키 없이 월드 팔레트로.
- 이름은 module_id를 품지 않는다(`factory_`·`forest_`·`space_` — R-8 계층 검사가 `robo_factory` 같은 문자열을 Core에서 막는다). NPC 리그는 P4 키 그대로(`npc_cylinder`·`npc_sphere`·`npc_basic`·`npc_turtle`·`npc_cone`·`npc_box`·`tangly`) — 새 리그 0(버섯 쌍둥이 = `npc_basic` + 버섯 갓 액세서리).
- 예산 행은 `tests/performance/budgets.json`의 **기존 행만** 쓴다(`hub_building` · `hub_rock` · `hub_tree` · `cosmetic_item`) — PERFORMANCE_PLAN 5.2절 표와 두 표 일치 시험(Q-1)을 바꾸지 않게.

## 4. 새 계약 시그니처

### 4.1 코드 스텁 (커밋 `f7a447e` — 본문 = 원본 읽기·보관만, 구현은 괄호 안 작업자)

| 파일 | 더한 것 |
|---|---|
| `core/domain/module/world_definition.gd` | `var completion_finale: bool = false`(파싱 = `completion.finale` bool 읽기, 틀리면 `WORLD_WRONG_TYPE`) · `_parse_hub` state_props: `hidden_when` 꼴 검사(선택·null 허용, UnlockSpec 공통 검사) + `hidden_when`이 있으면 `visible_when` 생략 가능(없으면 옛 "필수" 그대로) — 대상 참조 검사(REF_*)는 P5-V, 허브 평가는 P5-E1 |
| `core/domain/stage/stage_definition.gd` | `KNOWN_KEYS`에 `solve_together` · `solve_together_npc() -> StringName`(없음·꼴이 다름 = `&""`) · `fog_radius() -> int`(없음·null = 0) — 꼴 검사(STAGE_* · `ID_BAD_NSID` · `REF_UNKNOWN_ID`)는 P5-V |
| `core/domain/progression/reward_grant.gd` | `var world_completed: StringName = &""` + `to_dict()` 키 `world_completed`(빈 값 = null). 채우기 = RewardCalculator 규칙 5(P5-E1 — Q-S2) |
| `core/application/game/game_manager.gd` | `replay_world_complete(world_id: StringName) -> Result`(T6c — 스텁 = `not_implemented`) · `get_pending_world_complete() -> StringName`(GM-8 — 스텁 = `&""`). `ALLOWED_FLOWS`·전이 동작은 그대로(관문·흐름 = P5-E1) |

### 4.2 정본에만 적은 이름 (구현 작업자가 만든다 — 바꾸면 ARCHITECTURE 7.2절 P5 블록·GM-8을 함께)

- **GameManager 흐름**(ARCHITECTURE 5.14.2 GM-8): 대기 값 정함 T8 · 유지 T9·T14·T15 · 씀 T10·T11(HUB·WORLD_MAP) · 버림 T11(MAIN_MENU)·T12·T16·T18·T7. 허브 Route 인수 `world_complete = {script_id: StringName, then: &"ending" | &"world_map"}` · 다시 보기 인수 `play_cutscene` + `cutscene_trigger: &"world_complete"`. 실패 코드 `no_complete_cutscene` · `not_completed`.
- **WorldHubController**(P5-E1): args `world_complete`·`cutscene_trigger` · 신호 `world_complete_finished(world_id: StringName, then: StringName)` → 탐험 HUD가 끝 화면 또는 `open_world_map`(T5). WorldHubController는 ARCHITECTURE 코드 블록에 선언하지 않았다(선언하면 옛 메모들의 다른 메서드 인용이 R1 API-USE에 걸린다 — 산문으로만).
- **ARCHITECTURE 7.2절 P5 블록**: `PaletteView.set_hint_glow(block_ids)` · BlockEditor 신호 `ghost_placed(index)` + `show_ghosts(ghosts: Array[Dictionary])`(`{block_id, params, depth}`)·`clear_ghosts()`·`ghost_strip()` · BoardOverlay 신호 `together_accepted()`·`together_declined()` + `show_together_offer(npc_name_key, body_color)`·`set_hint_presenter(npc_name_key, body_color)` · BoardPresenter `set_fog_radius(radius)` · `EndingScreen extends Control`(`presentation/menus/ending/ending_screen.gd`, 신호 `closed()`, `setup(services, args)` — args `{world_id}`, 화면 ID `ending`).
- **데이터 이름**: `hub.state_props[].hidden_when` · `completion.finale` · `solve_together.npc_id` · `RewardGrant.world_completed` · 자산 키 38(GAME_DESIGN 9.8절) · 견본 `sample_w2`(제안).
- **문장 키(제안 — 문장·범주 확정 = 구현 작업자, `text_limits.json` 범주에 드는 꼴로 골랐다)**: `core.ui.banner.reward_world_story` · `core.ui.ending.title` · `core.ui.banner.ending_line` · `core.ui.ending.to_map` · `core.ui.map.story_intro` · `core.ui.map.story_complete` · `core.ui.banner.together_offer` · `core.ui.together.accept` · `core.ui.together.decline` · `core.ui.together.next_hint` · `core.ui.banner.together_last`.

## 5. 계약 변경 요청 (정본이 비었거나 계획과 어긋난 곳)

| # | 대상 | 무엇이 비었나·어긋났나 | 한 것 / 제안 |
|---|---|---|---|
| CR-S1 | "마지막 월드면 끝 화면"(PLAN 목록 3) | Core가 어느 월드가 마지막인지 알 길이 없다 — module_id(R-8)·`map.order` 최대(다섯째 모듈을 꽂으면 W4 동작이 바뀜 — G-3 정신 위반)·"모든 월드 완료"(이야기 끝과 다름) 모두 부적합 | 월드 선택 필드 **`completion.finale: bool`** 하나를 DATA_MODEL 8.2절에 넣고 W4만 true(GAME_DESIGN 7.1절 엔딩 행). 계획 목록 2에 없던 필드 — **Q-S1** |
| CR-S2 | 월드 완료 흐름의 입력(PLAN 목록 3) | GameManager가 "이번 결과가 그 월드를 처음 완료했나"를 알 값이 없다(보상 내역 `world` > 0은 보상이 0인 월드에서 틀림) | RewardGrant 메모리 필드 **`world_completed`**(규칙 5와 같은 조건). 채울 곳 RewardCalculator — 단계 1 소유 표(PLAN C.3)에 `core/domain/progression/**`가 없다 — **Q-S2** |
| CR-S3 | 자산 키 등록(소유 표 C.3 "asset_keys.json = WA, WB·P·E는 요청") | "키 = 생성기와 같은 커밋"(시험이 대조)과 "WB 키는 WA가 등록"이 동시에 지켜지지 않는다(두 사람 · 두 커밋) | WB 몫 키 줄(+ `budgets.json` 생성기 행)을 WB 생성기 커밋에 WB가 넣도록 위임 — 또는 WA·WB를 같은 가지로 묶기 — **Q-S3** |
| CR-S4 | 판정기·CI(P5-T 몫) | TEST_PLAN 4.2절에 G-1·G-1′·G-3 판정 행 없음, `run_windowed_gate.sh`가 `--phase 4` 고정(조사 D-1) | 손대지 않음 — G-1 표식에 `mode=` 칸을 더한 꼴(MODULE_SYSTEM 10.3절)로 P5-T가 판정 행·자기 시험 견본·`DUE_PHASE`를 넣기 |
| CR-S5 | `tests/support/**`(P5-T 몫) | 견본 ID 분리 규칙의 "대신하는 실제 id 표 한 곳" 자리 | `tests/support/p4_world_fixture.gd` 안 상수 하나(제안 — 이름·자리는 P5-T) |
| CR-S7 | 계획 ID 합계를 글자로 단언하는 시험(N-S16) | `test_ci_selftest.gd`가 `total=656`을 박아 두어 계획 ID가 늘 때마다 깨진다 | 이번엔 657로만 고침(시험 뜻 불변). 다음부터는 TEST_PLAN 3.0절 합계 문장을 읽어 대조하게 바꿀지 — P5-T(도구 시험 소유)에게 |
| CR-S6 | 모듈 검증기(P5-V 몫) | 단계 0 스텁은 `hidden_when`·`finale` 꼴만 본다 | P5-V: `module_validator.gd`의 잠금 참조 두 곳(`visible_when` 옆 — 모듈 안 대상 `REF_UNKNOWN_ID`, 세트 대상 `REF_UNLOCK_TARGET_MISSING`)에 `hidden_when` · StageRules에 `solve_together` 꼴 · `npc_id` ∈ 이 모듈 `npcs[]` · `--export-schema` + MT-165 · 스키마에 새 선택 필드 넷 |

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-S 형식)

- **N-S01** 함께 풀기 필드 = 스테이지 **최상위 `solve_together`**(조사 제안 "presentation 안 assist")가 아니다: 표현 전용 필드 묶음(presentation — 카메라·배경·음악·안개)과 성격이 달라(힌트 흐름·NPC 참조) 최상위에 두고, 정의는 힌트 바로 아래(DATA_MODEL 7.8절). 인수는 `npc_id` 하나 — "3번"은 Core 상수(OD-26 문구 그대로, 데이터 필드 `after_failures`를 만들지 않았다 — 표면을 늘리지 않게).
- **N-S02** 실패 횟수 = **저장 시도 기록**(`progress.stages[id].attempts`, 첫 성공 전까지) — PLAN "실패 횟수 = 시도 기록" 글자 그대로. 세션 안 실패 수(AttemptInfo)나 §6.8 "같은 실패 반복"과 다른 수다(앱을 다시 켜도 이어진다). 첫 성공 뒤에는 권하지 않는다. → Q-S5.
- **N-S03** `hidden_when` 파싱을 단계 0에 **넣었다**(꼴 검사 + "있으면 visible_when 생략 가능" — 3줄): 콘텐츠 작업자(C2·C3)가 단계 1에 자기 가지에서 숨기기 소품을 써도 부팅 검증이 옛 "visible_when 필수"로 막지 않게. 대상 참조 검사·허브 평가는 그대로 V·E1. 둘 다 없을 때의 코드·자리(`WORLD_MISSING_FIELD` `…visible_when`)는 옛 것과 같다(기존 시험 불변 — 아래 7절).
- **N-S04** 월드 완료 흐름에서 「다시 하기」 = **미룸**(그 세션에서 다음에 떠날 때 이어짐), 메인 메뉴·끝내기·다른 스테이지 열기 = 버림(다시 보기로 볼 수 있음). 보상 화면 단추 수·주 행동 규칙은 그대로 두고 한 줄만 더했다(새 단추 0 — UX-A07·버튼 배치를 건드리지 않게). → Q-S11.
- **N-S05** 흐름 순서 = 미션 완료 대사(T10 `outro_mission`) → 완료 컷신 → (finale) 끝 화면 → 월드맵. 끝 화면 = 허브 위 모달(O) — 컷신이 허브에서만 돌기 때문(GM-6: 퍼즐·결과에서 훅 없음). 화면이 흐름을 부르는 것은 탐험 HUD의 `open_world_map`뿐(R-19 허용 — 게이트 정거장과 같은 길).
- **N-S06** 다시 보기 = 월드맵 🎬 한 단추 + **고르기 칸**(처음 이야기 · 마지막 이야기) — 섬 카드 단추를 하나 더 두면 Compact 카드 폭(1040)에 안 들어간다(P4-FH 배치). 완료 컷신 다시 보기는 허브에 머문다(끝 화면·월드맵 이동 없음 — 오프닝 다시 보기와 같게). → Q-S10.
- **N-S07** 힌트 보조 표시 = **지금 연 단계의 필드만**(앞 단계 표시는 지움 — 1단계 칸 고리의 지금 동작과 같음), 수명 = 힌트 카드가 열린 동안. 유령 블록 = 아이 블록과 섞지 않는 "따라 넣기" 띠, 차례인 유령 하나만 눌림, 넣는 자리 = 삽입 커서(탭 추가와 완전히 같은 연산 — 해답 파라미터 값만 다름). → Q-S12.
- **N-S08** 안개 = 타일은 흐림(보드 모양은 보임), **엔티티·깃발은 그리지 않음**(DATA_MODEL "흐리게"를 W4 스케치 "3칸 앞까지만 보임"과 조건문 필요성에 맞춰 좁힘) · 힌트·실패 표시는 안개 위. → Q-S4.
- **N-S09** G-1 표식 줄에 `mode=add|modify` 칸을 더했다(옛 꼴 `CORE_UNTOUCHED RESULT: PASS|FAIL changed=… violations=… modules_added=…` — 도구가 아직 없어 바꿔도 깨지는 것 0). G-1′은 같은 도구의 `--modify`. MT-171 기대에 G-1′ 갈래 넷 + 빈 diff를 더했다(조사 D-6 권장 — 새 ID 아님). → Q-S6.
- **N-S10** E-3(MT-002 리허설 중복)·E-5(사본 바이트 동일 = 예제 목록 기준, G-3 복사 원본 = docs 예제)는 단계 0 목록 9의 E 목록에 없지만 부록 C에 채택돼 있고, 내가 다시 쓴 G-3·MT-163 문구와 같은 자리라 함께 넣었다(넣지 않으면 G-3 정본이 채택 결정과 어긋난다). → Q-S7.
- **N-S11** 자산 키 `forest_fog_bank` = 불투명 + `collide` 권장 true(걷히기 전 그 구역을 막음 — 숨기면 충돌도 함께 꺼짐, 배치기 `set_subtree_enabled`). 반투명은 모자 `hat_bubble` 하나만(GAME_DESIGN 7.6절 α 0.35 그대로 — 공유 정점 색 재질 밖 재질 하나, 비용은 성능 예산 시험이 잰다).
- **N-S12** 여러 몸 NPC(도·레·미 · 포리·소리)는 NPC 항목을 나누는 것까지만 정했고 항목 이름(`npc_*`)은 콘텐츠 작업자 몫으로 남겼다(Q-P5-8).
- **N-S13** `content_rules.json` W2~W4 행 값(보드·높이·스테이지 수·`goals_met_stages: []` 등)을 TEST_PLAN 3.15절 정책에 적었다 — 값 원천 그대로, 시험 코드 변경 0(CT-T01은 가로·세로를 따로 비교하므로 `[3,3]`~`[12,12]`가 곧 "짧은 변 3 이상").
- **N-S14** 계획 ID 합계 문장에 `--phase 5` 필수 653(P1~P5 합)을 함께 적었다(TEST_PLAN 3.0절) — PLAN 5줄의 653과 같은 값.
- **N-S15** 3단계 유령의 세는 단위: DATA_MODEL 7.8절 `reveal_solution_prefix`는 "앞 n개 문장"이라고만 적혀 있었다 — 검증 상한이 `⌊par.blocks/2⌋`(블록 수 단위)이므로 **블록 수 집계(5.6절)와 같은 단위, `main` 전위 순서 앞 n개**(감싸는 블록 1 + 안쪽은 다음 차례, 숫자 칩 제외)로 한 줄 보충했다(W1 데이터는 모두 평평한 순서라 결과 불변). UI_UX_SPEC 6.10절 옛 줄("맨 앞에 … 그 자리에")에는 "자리·누름·단위는 아래 계약이 정본" 한 줄.
- **N-S16** 소유 밖 시험 한 줄: `tests/unit/tools/test_ci_selftest.gd`의 `test_planned_test_names_are_the_first_backtick_pair`가 추출기 출력에 **`total=656`을 글자로 단언**한다 — 계획 ID를 하나 더하는 계약(목록 9 "추출 total = 657")과 같이 바뀌어야 하는 값이라 첫 CI에서 이 시험 하나가 실패했다(7.1절). 단언 값과 머리 주석을 657로만 고쳤다(P4-S 단계 0이 생성자 인수 시험을 같은 커밋에 맞춘 것과 같은 성격 — 시험 뜻 불변). `tests/fixtures/ci_selftest/*/run/required_tests.json`의 `planned_total: 656`은 판정기 자기 시험의 **얼린 재생 견본**이라 고치지 않았다(그 시험은 통과). → CR-S7.

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor d16639f HEAD` | 종료 0(시작 HEAD = `d16639f`) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p5s/planned_before.json`(고치기 전) | `R4 ALL declared=656 extracted=656 ok` · `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/p5s/r1_before.log 2>&1; echo $?`(고치기 전) · `r2/run_all.py` | 종료 0(`R1 ALL PASS` checks=192) · 종료 0 |
| 추출(MODULE_SYSTEM만 고친 중간) | `R4 MS declared=164 extracted=164 ok` · `R4 ALL declared=656 extracted=657 MISMATCH` → TEST_PLAN 3.0절 합계를 고쳐 해소 |
| R1(중간 1회) | 종료 1 — REF-LINK: UI_UX_SPEC 함께 풀기 줄에서 대괄호 단추 이름 바로 뒤에 괄호 키를 붙인 꼴을 마크다운 링크로 읽음 → 「」 꼴로 고쳐 해소 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 600 tools/ci/g --headless --path . --import` | 종료 0 |
| `… tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=591 errors=0` |
| `BOKO_GODOT_HOME=<scratch> tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=675` |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/p5s/gd_quick --timeout 900 --add <고친 클래스의 시험 7곳>`(world_definition · stage_definition · application/game · progression · module_validator · domain/progression) | `Overall Summary: 84 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` |
| 스크래치 probe(`build/scratch/p5s/probe.gd` — 커밋 안 함) | hidden_when만 = 문제 0 · 둘 다 없음 = `WORLD_MISSING_FIELD@$.hub.state_props[0].visible_when` · hidden_when 꼴 틀림 = `WORLD_WRONG_TYPE@…hidden_when`(필수 오류 겹치지 않음) · `finale: true` = true · `finale: 1` = `WORLD_WRONG_TYPE@$.completion.finale` · `solve_together_npc` = `zz_world.npc_nova` / 없음 `""` · `fog_radius` 3 / 없음 0 · `to_dict().world_completed` = null |
| `git diff --cached`의 더한 줄에서 `/Users/`·`/Volumes/`·`/private/` | 일치 0(커밋마다) |

### 7.1 CI 실행

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/run_ci.sh --phase 4`(커밋 `bd6cd24`, 깨끗한 트리) | run `20261211T132054Z-bd6cd24-yd0y` — `CI_VERDICT RESULT: FAIL failed_checks=3` = **V2**(C6 exit 100) · **V5**(failure 1) · R3(`not_executed=9 failed=0` — 창 모드 9, 예상). 실패 testcase 1 = `test_ci_selftest::test_planned_test_names_are_the_first_backtick_pair`(`total=656` 글자 단언 — N-S16). 그 밖: V6 `xml=1467 static=1467` · V11 orphans 0 · V12 `C6=0` · R1 `required=645 missing=0` · R2 pass · **R4 `planned_total=657`** · M1~M7·S1 PASS(`checks=157 stages_solved=12`) · L1·T1·PI·G1 PASS |
| 시험 고친 뒤 `run_tests.sh --add res://tests/unit/tools/test_ci_selftest.gd` | `22 test cases | 0 errors | 0 failures` |
| R1·R2(고친 뒤) | 종료 0 · 0 |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `582f8cd`, 깨끗한 트리)** | run **`20261211T133928Z-582f8cd-x06h`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 ID, `--windowed` 없이 예상). C6 `1467 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(987.7 s) · V1~V12 PASS(V6 `xml=1467 static=1467` · V11 orphans 0 · V12 `C6=0`) · **R1 `required=645 missing=0`**(실행·통과 636 + 창 모드 미실행 9 · failed 0) · R2 pass · **R4 `planned_total=657`** · R5 pass · M1~M7·S1 PASS(`checks=157 stages_solved=12`) · L1 `violations=0 files=675` · T1·PI PASS · G1 `dirty=False` |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p5s/planned_final.json` | `PLANNED_TESTS RESULT: PASS total=657 r4=pass` |
| (참고) `check_required_tests.py <scratch — planned_tests.json만> --phase 5 --repo .` | `REQUIRED_TESTS RESULT: FAIL phase=5 required=653 missing=5 failed=0` — `missing_in_source: MT-163, MT-164, MT-165, MT-170, MT-171`(단계 1 P5-T·P5-V 몫 — 예상) |

## 8. Queen 결정 요청

- **Q-S1**(CR-S1) `completion.finale` 신설 승인 — 대안 (b) "등록 월드가 모두 완료됐을 때 끝 화면"(이야기 끝과 어긋남) (c) `map.order` 최대 월드(다섯째 모듈이 W4 동작을 바꿈)는 권하지 않는다.
- **Q-S2**(CR-S2) RewardGrant `world_completed` 신설 승인 + RewardCalculator 규칙 5에서 채우는 일을 P5-E1 범위에(그 파일 소유를 C.3에 한 줄).
- **Q-S3**(CR-S3) WB 몫 자산 키 줄·예산 생성기 행을 WB 생성기 커밋에 WB가 넣도록 `asset_keys.json`·`budgets.json` 소유를 그 줄만 위임할지(권장), 아니면 WA·WB를 같은 가지로.
- **Q-S4**(N-S08) 안개 = 엔티티·깃발 숨김(내 안) vs 흐리게만(DATA_MODEL 옛 문구). 아트 리뷰·IP와 무관, 퍼즐 뜻(조건문 필요성)이 달라진다.
- **Q-S5**(N-S02) 함께 풀기 기준 수 = 저장 시도 기록(앱을 다시 켜도 이어짐) 확인. 세션 안 실패로 하려면 DATA_MODEL 7.8절·UI_UX_SPEC 6.10절 한 줄.
- **Q-S6**(N-S09) G-1 표식 줄 `mode=` 칸 · G-1′ `--modify` · MT-171 갈래 확장 승인.
- **Q-S7**(N-S10) E-3·E-5를 단계 0에서 정본에 넣은 것 수용 여부.
- **Q-S8** 견본 module_id 제안 `sample_w2` 승인(P5-T가 확정·바꿀 수 있게 적어 둠).
- **Q-S9**(N-S03) `hidden_when` 파싱을 단계 0 스텁에 넣은 것(꼴 검사·visible_when 생략) 수용 — 아니면 되돌리고 V가 단계 1에.
- **Q-S10**(N-S06) 월드맵 🎬 고르기 칸(처음 이야기 · 마지막 이야기) 안 승인.
- **Q-S11**(N-S04) 「다시 하기」 = 미룸 · 메인 메뉴·끝내기 = 버림 규칙 승인.
- **Q-S12**(N-S07) 힌트 보조 표시 = 지금 단계만(쌓지 않음) 확인.
