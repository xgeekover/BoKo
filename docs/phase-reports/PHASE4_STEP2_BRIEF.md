# Phase 4 단계 2 작업자 브리프 (Queen, 2026-12-08)

> 단계 2 작업자(P4-A · M · T · K · C · W · D)가 **작업 전에 끝까지** 읽는다. 계획 정본 = `PHASE4_PLAN.md`(작업 분해 · 공유 파일 소유자 · 부록 A 배정 · 부록 C Queen 결정), 결정 기록 = `docs/_shared/BRIEF.md` D-071~(특히 D-074·D-075). 이 브리프와 PLAN이 어긋나면 **이 브리프가 이긴다**(단계 2 시작 때 Queen이 고친 소유·순서).

## 1. 순서 — 두 묶음

| 묶음 | 작업자 | 언제 | 왜 |
|---|---|---|---|
| **2b(먼저)** | **C** W1 콘텐츠 · **W** 허브 아트 · **D** 도구 | 지금(P4-S 단계 1과 동시) | 척추(단계 1)의 값 객체·대역에 기대지 않는다 |
| **2a** | **A** 진행·평가 사슬 · **M** 검증기 FULL·CLI · **T** 모듈 오류 표 시험 · **K** 모듈 보안 | P4-S 단계 1 병합 뒤 | RewardTable·XpTable·ModuleScriptRules·대역(`module_fixture_patcher` 등)이 필요 |

- 병합 순서(Queen): S(단계 1) → D · W(준비되는 대로) → A · K · T → **M(CLI) → C**(Q-P4-15 — `modules/adventure_island`가 main에 들어가는 순간 M1~M7·S1이 필수가 된다). M은 단계 3까지 이어서 일할 수 있다.

## 2. 공통 규칙

- **작업 공간**: 자기 git worktree에서만. 시작 전에 `git merge-base --is-ancestor <지시문의 기준 커밋> HEAD`가 참인지 확인, 아니면 `git merge --ff-only main`, 그래도 안 되면 멈추고 보고. 메인 체크아웃·다른 worktree를 읽거나 쓰지 않는다. 임시 파일 = `build/scratch/<작업자>/`(git 무시).
- **공통 작업 규칙** = `PHASE1_WAVE1_BRIEF.md` §2~§5(Phase 1 문구는 P4로 읽는다). 메모 = `docs/phase-reports/PHASE4_NOTES_<작업자 글자>.md`를 단계마다 바로 갱신(사용량 한도로 언제 끊길지 모른다): 진행 표 · 정본과 다르게 한 곳(N-<글자>nn) · 실제로 돌린 명령과 결과 · 변경 요청 · Queen 결정 요청.
- **커밋**: `git -c user.name=xgeekover -c user.email=94261459+xgeekover@users.noreply.github.com commit …`, 한국어 메시지, 끝 두 줄:

```
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_01FTy6gCCdn2jfmcxm3sE7dm
```

  push 금지. 중간 커밋 자주. 커밋 전 더한 줄에 로컬 절대 경로(`/Users/`·`/Volumes/`·`/private/`)·컴퓨터 이름 0(공개 저장소). 새 `.gd`는 `.uid`를 함께 커밋.
- **소유**: §4의 자기 소유 경로 + 그 안 새 파일만 고친다. 소유 밖을 고쳐야 일이 되면 그 부분만 멈추고 메모에 **"변경 요청: 무엇·왜·제안"**, 나머지는 계속. 정본을 몰래 바꾸거나 우회하지 않는다.
- **계획 ID 시험**: 함수 바로 위 `## @test-id <ID>`(표 구동이면 범위 태그 `MT-010..MT-037`), `extends GdUnitTestSuite`. 이름 칸이 있는 ID는 함수 이름 = 계획 표 이름. 배정은 PLAN 부록 A — 남의 ID를 쓰지 않는다.
- **변형**(PLAN 부록 B-2): 원형 입력이 아직 없는 ID는 견본으로 돌리고 함수 머리 주석에 `P4 변형 — 원형은 P5`, 메모 "변형 실행" 표에 적는다. 꾸며서 통과시키지 않는다.
- **원문 §16**: 실행하지 않은 시험을 통과라고 쓰지 않는다 · Mock과 실물을 구분해 보고 · 임시 구현을 완료로 보고하지 않는다(스텁은 "스텁"이라 적는다).
- **알려진 함정**:
  - R-8: `adventure_island` 문자열(그리고 모든 module_id)을 `core/**`·`presentation/**`에 쓰지 않는다 — W1 전용 배치·연출은 모듈 데이터·모듈 스크립트·tools·tests에만.
  - 모듈 씬은 스크립트·`groups=`·실행 가능한 데이터 금지(D-030 · MODULE_SYSTEM §3.6.2a). `load()`만 해도 GDScript 정적 초기화가 돈다(BRIEF §8 B2) — 모듈 스크립트는 텍스트 검사가 먼저.
  - 하드코딩 문장 금지(C4 i18n) — 새 키는 ko·en 함께. 정적 타입 경고 = 오류, 안 읽는 변수·전역 함수 이름 변수 금지.
  - GdUnit 창 시험: 도구가 창을 최소화한다(D-069) — 그리는 창 시험은 `before_test`에서 창 모드로 되살리고 앞으로. 화면이 잠겨 있으면 창 시험이 그리지 못한다(그건 "창 실행 대기", 실패로 고치지 않는다).
  - 부하가 높으면(여러 작업자가 CI를 동시에 돌림) 벽시계 시험이 거짓 실패할 수 있다 — 같은 시험만 다시 돌려 재현되는지 보고 메모에 적는다.
  - 문서 검사: `python3 docs/_shared/review/r1/run_all.py > build/scratch/<X>/r1.log 2>&1; echo $?`(`| tail` 금지 — 종료 코드가 가려진다). R1 ID-MSCODE-USAGE는 문서의 `UPPER_SNAKE` 낱말을 모듈 코드로 읽는다(상수 이름 대신 풀어 쓴다) · REF-SEC는 같은 줄의 `W1`·`TP` 같은 글자를 문서 이름으로 읽어 뒤 §번호를 그 문서에서 찾는다(필요하면 "n절") · API-USE는 `Class.method(` 꼴을 정본 선언과 대조한다. R2 실행이 `docs/_shared/review/r2/out/req_coverage.json`을 다시 쓰면 커밋하지 말고 되돌린다(Queen 소유).
  - zsh: `git show "$B:tests/x"`의 `:t`는 변수 수식어 → `"${B}:tests/x"`.

## 3. 검증 · 보고 (공통)

- **CI 한 번이면 된다**: `tools/ci/run_ci.sh --phase 4` → `build/ci/<run_id>/`. 판정은 **FAIL이 정상**(다른 작업자 ID가 `missing_in_source`, 창 모드 9개가 `not_executed`, 모듈 CLI가 없어 M1~M7·S1 fail). 확인할 것:
  1. `required_tests.json`: `failed` = **0**, 자기 배정 ID가 `missing_in_source`·`not_executed`에 없다(실행·통과).
  2. 그 밖 검사(V3 스크립트 · V6 testcase 수 · V11 · L1 계층 · T1 브랜드·i18n·씬 성능·에셋 · PI · G1 깨끗한 트리)는 PASS. 실패하면 고친다(계층 검사 예외 추가는 Queen만).
  3. 기존 시험(P1~P3 testcase)이 하나도 깨지지 않는다.
- 문서를 고쳤으면 R1·R2 종료 0. 계획 ID 수 불변: `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/<X>/planned.json` 마지막 줄 `total=656 r4=pass`.
- **끝낼 때 보고**(40줄 이하): 1. 만든·바꾼 것 2. 실제 실행 결과(run_id · 마지막 줄 · testcase 수 · 자기 ID 상태 · failed 수) 3. Mock 사용 목록 4. 정본과 다르게 한 곳 5. 못 한 것·전제 없음 6. 변경 요청·Queen 결정 요청 7. 마지막 커밋 해시·브랜치.

## 4. 작업자별 범위 · 소유

### 4.1 P4-C W1 콘텐츠 (2b — 계획 ID 8: CT-T01~T08)

- **목표**: `modules/adventure_island`를 정본(`docs/game-design/worlds/adventure_island.md` 2·3·4절 · DATA_MODEL §7~§9 · MODULE_SYSTEM §2)대로 데이터로 만든다 — manifest · world.json · 스테이지 12 · 로캘 ko·en · 2D 아이콘 4(썸네일 512×288 · 월드 아이콘 · 업적 · 꾸미기 — 자체 제작, 예: Godot headless 스크립트로 그린 단순 그림) · **허브 자리 씬**(`scenes/hub.tscn` — 스크립트 없는 Node3D + 정본 마커 이름만: PlayerSpawn · NpcLumi · NpcBau · NpcSol · MissionBoard · WindRoadGate · 상태 소품 마커 · `RecoveryPoints` · `FallLimit`, 모양은 단계 3 P4-H가 채운다).
- **첫날 — 기준 해답 30개 제품 엔진 재대조**: 제품 `HeadlessRunner`로 스테이지마다 기준 해답(성공 18 · 실패 예시 12)을 돌려 Phase 0 Python 기준선(`docs/game-design/worlds/sim/out/verify.json`)과 성공 여부 · 실패 코드 · blocks_used · commands_executed를 대조한 표를 메모에 남긴다(별은 StarRater가 P4-A라 아직 대조하지 않음). 스크립트는 `tools/development/content/**`(새 — 너의 소유). **어긋나면 고치기 전에 Queen에게 보고**(엔진 결함인지 콘텐츠인지 Queen이 가른다 — 정본 = CODING_ENGINE §8).
- s12 도착 칸 ground → goal 타일(깃발이 그려지게), 결과 불변 확인.
- 문장: ko 빈칸(학습 목표 설명 · NPC 잡담 · 보드 NPC 대사 · 태그라인 · 업적·꾸미기 이름 등 약 30) + en 약 120 새로. 말풍선 ≤ 40자 · ≤ 2문장 · 문장 ≤ 30자(UI_UX_SPEC UX-R13), 해요체·다정한 반말 권유형 톤(P3 문구와 같게), 이름은 OD-08 승인본. 모듈 키 꼴 = DATA_MODEL §3.2(새 블록 카드 맥락 문장 = `adventure_island.stage.<local>.new_block` — Q-P4-17, 있으면 우선).
- world.json: `theme.music`·`ambience` = null(Q-P4-11) · `hub.props`는 비워 둔다(P4-W가 배치 제안을 메모로 내고, 단계 3에 P4-H가 넣는다) · 꾸미기·업적 정의(`cos_hat_leaf`·`ach_world_complete`)는 정본 그대로.
- **CT-T01~T08**: `tests/module/test_content_rules.gd` + `tests/module/content_rules.json`(W1 행만 — E-5). CT-T04 `intro_stages`는 W1 표의 종류·새 블록 열로 정하고 GAME_DESIGN에 근거 한 줄. CT-T07 = 견본 W2(아래) 해금 조건, CT-T08의 "출시 4개 월드" 부분 = P4 변형(원형 P5).
- **견본 W2**: `tests/fixtures/modules/p4_w2/robo_factory/`(world.json 해금 = GAME_DESIGN §7.1 그대로 `stage_completed adventure_island.s10`, 스테이지 1~2, 로캘 최소) — 단계 3 P4-G·단계 4 P4-I도 쓴다(부록 B-2).
- **주의**: ① `res://modules`에 실제 모듈이 생기면 부팅이 그것을 찾는다 — **기존 P1~P3 시험이 깨지는지 먼저 확인**하고, 깨지면 남의 시험을 고치지 말고 바로 Queen에게 보고(원인·목록). ② 네 가지의 CI는 모듈 CLI가 없어 M1~M7·S1이 fail — 정상. ③ **main 병합은 P4-M CLI 병합 뒤**(Queen이 한다).
- **소유**: `modules/adventure_island/**` · `tests/module/{test_content_rules.gd,content_rules.json}` · `tests/fixtures/modules/p4_w2/**` · `tools/development/content/**`(새) · `docs/game-design/worlds/adventure_island.md` · `docs/game-design/GAME_DESIGN.md`(W1 관련 줄만) · `docs/game-design/worlds/sim/**`(재실행 시).

### 4.2 P4-W 허브 아트 · 절차 에셋 (2b — 계획 ID 0)

- **허브 배치기(Q-P4-3)**: `presentation/explore/hub_props.gd`(새) — `WorldDefinition.hub_props`(DATA_MODEL §8.2.2 `props: [{marker, asset, variant, collide}]`, P4-S가 정의·보관)를 읽어 허브 씬의 마커에 Core 에셋 키의 절차 메시·MultiMesh·충돌(`collide`)·품질 밀도 그룹을 붙인다. 모르는 키·없는 마커는 경고 후 건너뜀. 시험은 시험 안에서 만든 WorldDefinition·씬으로(ID 없음).
- **새 생성기**(`presentation/procedural/**` · 키 = `core/data/assets/asset_keys.json`): 지도탑(+ 꼭대기 지도) · 모험 게시판 · 바람길 정거장 + 바람 리본 · 보코 동상(금색) · 끊긴 다리/고친 다리 · (필요하면) 분수·징검돌 · **`core.fx.*` 최소 키**(반짝임 · 연기 · 바람 · 흩어지는 블록 — 허브 훅·컷신 파사드가 받는 효과, ARCHITECTURE §5.12.2). 섬 바닥은 우선 Core 에셋 키(크기 인수)로 — 안 되면 메모에 굽기 도구 제안.
- **보드 위 NPC 겉모습**: `presentation/puzzle/entity_view.gd`가 고정 키 대신 world.json NPC `appearance`(몸 색 · 액세서리)를 반영(값은 StageSession/세션이 주는 정의에서 — 필요한 입력 경로가 없으면 변경 요청).
- **예산**: 새 소품은 `tests/performance/budgets.json`·`tools/development/asset_check.gd` 메시 예산 안(GAME_DESIGN §9.5, 두 표 일치 시험 Q-1). 생성기 시험(삼각형 수·결정성 — ID 없음).
- **W1 허브 배치 제안**: 정본 마커 표(`adventure_island.md` 3절 · GAME_DESIGN §4.1.1 약 48×48 m · 높이 0~3 m)로 `props` 목록 초안을 메모에 JSON 그대로 적는다 — 단계 3 P4-H가 world.json·허브 씬에 넣는다. 시험용 미리보기 씬이 필요하면 `presentation/explore/dev/**`(새, 디버그 프로필 한정)에.
- **소유**: `presentation/procedural/**` · `presentation/characters/**`(계약 `character_rig.gd` 제외) · `presentation/explore/hub_props.gd`·`presentation/explore/dev/**`(새) · `presentation/puzzle/entity_view.gd` · `core/data/assets/asset_keys.json` · `tests/performance/budgets.json` · `tools/development/asset_check.gd` · `presentation/app/perf/quality_presets.gd` · `tests/unit/presentation/{procedural,explore_props}/**` · `tests/unit/tools/test_asset_check.gd`.

### 4.3 P4-D 도구 · 착수 묶음 (2b — 계획 ID 0)

- **P3에서 넘어온 도구 일(PLAN 부록 C E-14)**: ① 글자 수 대조 시험 지우기(CR-J2-1 — `tests/unit/tools/test_text_limits.gd`의 대조 부분 → `tests/integration/ui/test_puzzle_translation_keys.gd`의 사본 상수, 이 순서) ② `tools/development/ui_check.gd` — 자르는 조상이 스크롤이 아닌데 다 가려진 누를 것 = 실패(쪽 넘김 영역은 예외 표), 변이 J01(en ↷ 밀림) 재현 견본, 소비자 `tests/integration/ui/test_screen_hit_areas.gd`·`tests/ui/test_puzzle_layout_windowed.gd` 맞춤, UI_UX_SPEC §11.2 UX-A01·A03 문구 ③ `tools/development/summarize_bench.py` 실행별 "10 ms 넘는 프레임 수·%" 칸 + 시험 ④ **창 시험이 그릴 수 없으면 바로 실패**: 공용 도우미 `tests/support/window_draw_guard.gd`(새 파일 하나만 — tests/support의 다른 파일은 P4-S 소유) — suite 시작에서 창을 되살린 뒤 몇 프레임 안에 `DisplayServer.window_can_draw()`가 거짓이면 "창 실행 대기"로 즉시 실패, `frame_post_draw` 기다림에 시간 상한. `tests/ui/*.gd` 7개에 적용.
- **AUTO-P4-01 틀**(D-052 — MAN-P4-01 객관 몫): 창 모드 GUI 봇 — 실제 입력 경로(`Viewport.push_input` 마우스·키, SCN-03 방식)로 메뉴 → 월드맵 → 허브 → NPC → 미션 → 퍼즐(팔레트에서 블록 끌기·탭) → 실행 → 보상 → 다음. `tools/development/auto_playcheck/**` 재사용. 지금 있는 화면(메뉴·퍼즐)으로 단위를 만들고 검출기(크래시 · BokoLog ERROR · 전환 막힘 · 누를 것 못 찾음 · 화면별 그림)마다 **일부러 넣은 고장 시험**. 실제 W1 실행은 단계 4 P4-I.
- **AUTO-UXH**(UX-H 객관 몫 검출기 — UI_UX_SPEC §11.1): H02 뒤로·일시정지·설정 사각형 자리 일관 · H05 피드백 행마다 시각 노드 변화 · H07 회색조 휘도 차(UX-A05 확장) · H10 화면 문자열·노드에 URL·결제·광고 0 · H13 움직임 줄이기·고대비·큰 글자 조합 — 검출기마다 고장 시험. 사람 몫(H03·H04·H12)은 만들지 않는다.
- **W2 화면 순회·기준 그림(E-7)**: `presentation/app/debug/ui_tour.gd` 확장 + 캡처·비교 스크립트 — 대표 화면 6(메인 · 월드맵 · 퍼즐 준비 · 퍼즐 실패 · 보상 · 설정) × 해상도 4 × 언어 2 = 48장, 결정적(고정 난수 · `reduce_motion` · 애니메이션 0 · 카메라 고정). 처음 실행 = 기준 그림 생성(사람 확인 대기), 이후 차이 = "사람 확인 요청"(자동 실패 아님). 지금 없는 화면(월드맵·보상)은 생기면 자동으로 들어가게. 실행 단계를 `run_ci.sh`에 붙일지는 **선택 플래그**로(`tools/ci/ci_pipeline.py`·`judge_ci.py` 최소 변경 + `tests/unit/tools/test_ci_selftest.gd` 자기 시험 — 기존 판정 불변).
- **`tools/performance/judge_perf.py`**(PT-01 첫 판정 — PERFORMANCE_PLAN T-5, 게이트 아님) + 시험. BENCH-05 W1 축약 장면 측정은 단계 4 P4-I.
- **(여유 시)** E-15 `check_required_tests.py --evidence`.
- **소유**: `tools/development/**`(`asset_check.gd`·`content/**` 제외) · `tools/performance/**` · `tests/performance/**`(`budgets.json` 제외) · `tests/unit/tools/**`(`test_asset_check.gd`·`test_module_cli.gd`·`test_pre_import_check.gd` 제외) · `tests/support/window_draw_guard.gd`(새) · `tests/ui/*.gd`(위 ④ · ② 소비자 몫만) · `tests/integration/ui/{test_puzzle_translation_keys,test_screen_hit_areas}.gd` · `presentation/app/debug/ui_tour.gd` · `tools/ci/{ci_pipeline.py,judge_ci.py}`(W2 선택 단계만) · `docs/game-design/UI_UX_SPEC.md`(§11 줄만).

### 4.4 P4-A 진행 · 평가 사슬 (2a — 계획 ID 39: ST-T01~10 · RW-T01~18 · IT-SM-01~11)

- PLAN 작업 분해 "2 P4-A" 행 + ARCHITECTURE §5.14.10(ProgressionService·MissionService·StageOutcomeService 공개 API — P4-S가 선언)·§6.5 · DATA_MODEL §8.3·§8.4·§11·§12 · GAME_DESIGN §7. 끈기 보너스 = 규칙 9(D-073, RW-T08 필수). 평가 사슬 = StageOutcomeService(StageManager가 만든다 — 생성자·`stage_evaluated` 불변), 보상 입력 = ProgressionService `reward_input`(D-075 CR-S1). 멱등(ST-5) · 저장 원자성 · 확정·저장이 연출보다 먼저(QD-12). W2가 입력인 RW-T16·IT-SM-08 = 견본 `p4_w2/robo_factory`(P4-C가 만든다 — 아직 없으면 시험 안 견본 또는 C 병합 뒤, 메모에 적기).
- **소유**: `core/domain/progression/**`(값 객체 읽기는 P4-S가 끝낸 것 — 고칠 때 메모) · `core/domain/stage/star_rater.gd` · `core/domain/save/progress_view.gd` · `core/application/{progression,world}/**` · `core/application/stage/**` · `core/application/game/**` · `presentation/app/composition/composition_root.gd` · `tests/support/**`(기존 대역 — `window_draw_guard.gd` 제외) · `tests/unit/{stage,progression}/**` · `tests/integration/stage/**` · `tests/integration/app/**`.

### 4.5 P4-M 검증기 FULL · CLI (2a — 계획 ID 46, 임계 경로)

- PLAN "2 P4-M" 행 + MODULE_SYSTEM §3·§5·§9·§12 · TEST_PLAN §4.1 C5·C7. ModuleValidator G0·G7·G9·FULL F1·F2·F4, `StageSolutionChecker`(F3 — 제품 HeadlessRunner, 2회 결정성), `validate_set`, WorldRegistry P4 질의(`get_cosmetic`·`get_achievement`), `CoreCatalogIndex` 필드·질의(MODULE_SYSTEM §5.2에 적기 — D-075 CR-S3), CLI `tools/module_validator/**`(표식 줄 §9.3 · `checks ≥ 157`), **E-6 SOLVE_CASE 셈**(`test_reference_solutions.gd`가 스테이지마다 `SOLVE_CASE <stage_id> PASS|FAIL` 한 줄, `check_solvability.py`가 C6 로그에서 셈 + 자기 시험 견본, TEST_PLAN §4.2 S1·§2.2 X2·MODULE_SYSTEM §3.7 문구 같은 커밋), MT-160~162 앞당겨 구현(E-10), U-MS-19(파일당 200 + 생략 경고). G10 보안 연결은 P4-K의 스캐너 시그니처로(본문은 K).
- **소유**: `core/application/module/**` · `core/domain/module/**`(보안 스캐너 2파일 제외) · `core/domain/common/core_catalog_index.gd` · `tools/module_validator/**` · `tools/ci/{check_modules.sh,check_solvability.py}` · `tests/module/**`(T·K·C 몫 파일 제외) · `tests/integration/module/test_module_discovery.gd` · `tests/fixtures/modules/**`(아래 T·K·C 하위 디렉터리 제외 — `base/`·`valid*/`·`solvability/`·`progression/` 등) · `tests/unit/tools/test_module_cli.gd` · MODULE_SYSTEM·TEST_PLAN 해당 줄.

### 4.6 P4-T 모듈 오류 표 시험 (2a — 계획 ID 61: MT-010~037 · 040~045 · 047~048 · 050~057 · 060~066 · 070~079)

- MODULE_SYSTEM §12.3 A~F군 표를 그대로 시험으로 — 견본 트리는 §12.2 규약(`base` 원본 + `module_fixture_patcher` 패치 표). 제품 검증기가 기대 코드를 내지 않으면 **검증기를 고치지 말고** P4-M에게 가는 변경 요청으로 메모에(기대 코드 · 견본 · 지금 결과). M 병합 전이면 그 행은 "검증기 대기"로 표시하고 계속.
- **소유**: `tests/module/test_{manifest_errors,missing_resources,duplicate_ids,version_mismatch,dependency_errors}.gd` · `tests/fixtures/modules/{deps,dup_module,resources_missing,version_cases,manifest_cases}/**`(새 하위 디렉터리 — 이름은 MODULE_SYSTEM §12.2를 따르되 M과 겹치면 Queen에게).

### 4.7 P4-K 모듈 보안 · 로드 검사 (2a — 계획 ID 41)

- PLAN "2 P4-K" 행 + ARCHITECTURE §5.12.3 · MODULE_SYSTEM §3.6·§6 · D-008 ①~⑤. `ScriptSourceScanner`(S-4 문법 부분집합 · H-3) · `SceneTextScanner` · `GodotModuleProbe`(SceneState 재귀 깊이 8 · `hook_bases` 상속 사슬 · `can_instantiate`) · U-MS-20(builtin 경고 · external 거부) · `module_script_rules.json`의 `scene_rules`를 `pre_import_check.py` 내장 기본값과 같은 값으로 채우고 둘이 같은지 시험(D-075 N-S11) · 통과·거부 견본 쌍. **텍스트 검사가 로드보다 먼저** — 거부된 스크립트는 한 번도 `load()`되지 않음을 시험으로 보인다.
- **소유**: `core/domain/module/schema/{script_source_scanner,scene_text_scanner}.gd` · `core/infrastructure/module/**` · `core/data/modules/module_script_rules.json` · `tools/ci/pre_import_check.py` · `tests/module/{test_security,test_json_strict}.gd` · `tests/integration/module/test_scene_security_flow.gd` · `tests/unit/tools/test_pre_import_check.gd` · `tests/fixtures/modules_text/**` · `tests/fixtures/modules/{hooks_bad,scenes_bad,scenes_exec,scenes_uid,uid_victim,scenes_glb,external_root,valid_hooks}/**`.
