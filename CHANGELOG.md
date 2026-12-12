# Changelog

이 프로젝트의 주요 변경을 기록한다. 형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/)를 따르고, Core 버전은 [Semantic Versioning](https://semver.org/lang/ko/)을 따른다(Phase 1 시작 시 `0.1.0`, BRIEF D-022).

## [Unreleased]

(Core 0.2.0 동결 뒤 변경 — 동결 규칙 MODULE_SYSTEM §10.3: `core/ presentation/ localization/ assets/ addons/ project.godot` 변경은 Core PATCH로 보고)

## [0.2.1] — 2026-12-12 (Core PATCH — Phase 5 단계 3 자동 대리 점검·4월드 원형 시험이 찾은 **기존 결함** 여섯 + 병합 CI가 찾은 하나(CD-7), BRIEF D-101·D-102)

새 기능이 아니라 정본에 이미 있는 동작을 맞춘다. 일곱(CD-6·CD-7 = Queen 추가) 모두 0.1.0~0.2.0에 있던 Core 결함이고 CD-1~CD-6은 **새 월드(W2~W4)가 그 기능을 처음 실제로 써서** 드러났다(CD-6은 4월드 원형 시험 UX-A08이 찾음 — P5-I CD-I-1) —
월드 데이터는 고치지 않았다(콘텐츠 결함 0). 모듈 `minimum_core_version` 0.2.0은 그대로 받아들인다(같은 MAJOR). 저장·모듈 `schema_version` 그대로.

### Fixed
- **미리 만든 변수(CD-1 — 기존 결함 · 새 월드가 처음 씀: W4 s05·s06·s08·s09)**: 스테이지를 열 때 팔레트 `preset_variables`가 프로그램에 선언되지 않아 변수 띠에 「변수 만들기」뿐 · 변수 타일 꺼짐 → GUI로 ★3을 못 냈다. 빈 프로그램 = `ProgramModel.empty(preset_variables)`, 초안·시작 프로그램에 같은 id 선언이 없으면 프리셋 선언을 더함(아이 블록·같은 id 선언은 그대로 — 옛 초안 호환)
- **숫자 칩 자리에 식 넣기 — 탭·키보드 길(CD-2 — 기존 결함 · 새 월드가 처음 씀: W4 s05·s06·s07·s09·s12)**: 칩 자리(`accepts_expression` 입력)에 변수·계산을 넣는 길이 끌기뿐이었다(UX-H09 "키보드만으로 블록 편집 전부" · 탭만으로 만들기 위반). 칩을 고르면(누름 · 키보드 Enter = 첫 칩, 말풍선 안 Tab = 같은 문장의 다음 칩) 삽입 커서가 그 입력 자리 — 그때 팔레트 값 블록 누름(Enter) = 그 자리에(끌기와 같은 편집 연산) · 말풍선 안내 한 줄 · 말풍선이 열린 채 팔레트 누름이 그대로 타일로 · 힌트 3단계 유령의 식도 같은 길
- **튜토리얼 코치 구멍과 팔레트 넘김(CD-3 — 기존 결함 · 새 월드가 처음 씀: W2 s01 t3)**: 넘김 밖 타일을 가리키는 코치 구멍이 팔레트 밖(제어 바 💡 위)에 뚫려 「건너뛰기」밖에 못 했다. 대상 타일을 보이게 넘김(막 만든 타일은 배치 뒤 다시) · 구멍 = 보이는 사각형(넘김 영역에 가려졌으면 그 넘김 칸 — ▲▼·휠이 어둠에 막히지 않음)
- **「변수 만들기」 단추 크기(CD-4 — 기존 결함 · 새 월드가 처음 씀: W4 변수 스테이지)**: 197×54 < 64(UX-A01) → 높이 64
- **끝 화면 넘침(CD-5 — 0.2.0 새 화면의 결함 · 창 모드 UX-A03)**: 긴 언어(xx)·큰 글자에서 숫자 두 칸이 한 줄로 늘어 카드가 1411 px로 화면 밖 → 흐름 줄(넘치면 다음 줄) + 넘치는 줄만 줄바꿈(언어·글자 크기가 바뀌면 다시). 같은 조건에서 찾은 보상 화면 제목 줄(레벨이 오를 때)도 흐름 줄
- **미션 패널 다시 보기 보상 줄(CD-6 — 기존 결함 · 새 월드가 처음 씀: 목표 칩이 여럿·긴 W2 s06 · W3 s03·s05·s07·s09·s10 · W4 s11, UX-A08)**: Compact·긴 언어·큰 글자에서 보상 줄이 카드 아래로 밀려 넘겨야만 보였다 → 넘기는 몸통 = 머리·할 일, 보상·배우는 것은 늘 보임(차례 그대로)
- **끝 화면 연출 끝내기(CD-7 — 0.2.0 새 화면의 결함 · 병합 뒤 main CI `8439da9`에서 시험 하나가 가끔 실패)**: `finish_animation`이 화면 Tween만 멈추고 별마다 따로 도는 튀어 오름(`UiMotion.pop_in`)은 두어, 연출이 "끝났다"(`is_animating` 거짓) 뒤에도 마지막 별 크기가 한 박자 더 움직였다(부하가 크면 1 너머). 별 Tween도 함께 멈춤 — 결정적 시험 `test_finish_mid_pop_stays_settled`(고친 줄을 되돌리면 실패)

### Changed — 정본
- UI_UX_SPEC v0.4.15(§5.2 삽입 커서 · §5.5 칩 말풍선 · §5.6 · §5.11 키 · §5.12 코치 구멍 · §2.4 끝 화면 글 폭 · WF-07 미션 패널 넘김) · CODING_ENGINE v0.4.8(§3.3 입력 경로 한 줄) · DATA_MODEL v0.7.14(§7.6 프리셋 규칙 줄) — 반영표 `docs/phase-reports/PHASE5_NOTES_F1.md`

## [0.2.0] — 2026-12-12 (Core 0.2.0 — Phase 5 동결 판: 새 월드 셋은 이 Core 위에 **데이터만** 더한다, BRIEF D-094)

W2~W4 모듈의 `minimum_core_version` = 0.2.0. 저장·모듈 파일의 `schema_version`은 모두 그대로(선택 필드만 더함 — DATA_MODEL M-1).

### Added — Core 0.2.0 (Phase 5 단계 0~1.5, 2026-12-11 ~ 2026-12-12)
- **새 Core 자산 키 38**(GAME_DESIGN §9.8): 공장 소품 9 · 숲 소품 8 · 별항구 소품 9 · NPC 액세서리 6 · 월드 모자 3 · 효과 3 — 절차 생성기 `LowPolyFactory`·`LowPolyForest`·`LowPolySpace` · 꾸미기 부품 · 효과(반딧불·비눗방울·별가루) · 허브 배치기 충돌 표(trimesh·원기둥)
- **새 선택 데이터 필드**(DATA_MODEL v0.7.11~0.7.12): 허브 `state_props[].hidden_when`(숨기기) · 월드 `completion.finale`(이야기의 마지막 월드) · 스테이지 `solve_together {npc_id}`(함께 풀기) · `presentation.fog_radius` 그리기 · **`presentation.fog_reveal`**(안개 안에서도 그리는 엔티티 — 덫) · 메모리 필드 `RewardGrant.world_completed`
- **월드 완료 흐름 · 끝 화면**: 보상 화면 「이야기」 한 줄 → 허브 미션 대사 → 완료 컷신(trigger `world_complete` · 건너뛰기 · 대체 카드) → (마지막 월드) 끝 화면 `ending` → 월드맵 · 월드맵 🎬 고르기 칸(처음 이야기 · 끝 이야기) · GameManager GM-8·T6c
- **힌트 2·3단계 · 함께 풀기**: 2단계 팔레트 빛남 · 3단계 유령 블록 "따라 넣기" 띠(누름 = 탭 추가와 같은 Insert 1회) · 3번 실패(저장 시도 기록) → NPC가 「같이 풀기」를 권함(힌트를 차례로 — 정답 공개 없음) · 🤝 칩
- **안개**: 표현 기준 칸에서 맨해튼 거리 밖 타일 = 안개 색조 + 결 무늬, 엔티티·깃발 숨김(안개 보드에만 Core 셰이더 하나 — PERFORMANCE_PLAN 예외 D-098) · `fog_reveal` 엔티티는 보임
- **보드 표시**: 스위치 → 받는 엔티티 **연결 표시**(점선 + 화살촉 — UI_UX_SPEC §6.17) · 장치·컨베이어 켜짐/꺼짐 = **모양**(솟은 등 + 빛 고리 / 납작한 단추 — 색만으로 구분하지 않음)
- **실패 원인 문장**: 이번 실행에서 스위치가 접은 다리에 빠짐 = `core.fail.fell_water.bridge_folded`·`fell_void.bridge_folded` · "그대로 둬" 목표를 바꿔 버림 = `core.fail.goals_not_met.entity_state.keep`
- **문장**: 목표 칩 `label_key` 범주(`<module>.stage.<id>.goal.<name>` 30/64 — 상단 칩 툴팁·미션 패널) · Core 변수 이름 `core.var.fuel` · Core 등장인물 이름 `core.npc.tangly.name` · 끝 화면·함께 풀기·따라 넣기 문장 ko·en
- **모듈 검증기 · 스키마 내보내기**: 새 필드 검증(새 코드 없음 — 157 그대로) · 4모듈 해금 사슬 세트 검사(`REF_UNLOCK_TARGET_MISSING` 갈래) · `presentation` 모르는 키 경고 · JSON Schema 내보내기 `--export-schema` + 저장소 사본(MT-165)
- **G-1·G-1′·G-3 도구**: `check_core_untouched.sh`(모듈 추가·수정 PR = Core 변경 0 판정, 병합 목록 파일) · `plug_rehearsal.py`(예제 월드를 넣고 전·후 비교) · CI CU·PR 단계 · 판정 CU1·PR1 · 견본 `sample_w2` 분리 · 콘텐츠 도구 일반화(스케치 → 스테이지 · 경계 있는 풀이 탐색 · 월드 아이콘)

### Fixed — 단계 1.5 통합 수정(P5-I0)
- 퍼즐 화면이 보드 안개 칸을 보드 위 칸 표시에 잇지 않던 것(구름 박자 구슬이 안개 속에서 보임 — CR-P1)
- 꾸미기 색이 반투명 표면(우주 헬멧 유리)까지 칠하던 것 → 불투명 표면만(CR-WB1)
- 장치 켜짐이 색·밝기로만 다르던 것(W1 장치 포함 — P5에서 고친 기존 결함, CR-C4-7)
- "꺼 둔 채로" 목표의 실패 설명이 반대 뜻이던 것 · 덫 다리에 빠진 실패가 "다리를 펼 방법이 있을까?"라고 하던 것(CR-C4-8 · CR-C3-6)
- `presentation` 안 알 수 없는 키가 경고 없이 지나가던 것(DATA_MODEL R-5와 맞춤)
- 콘텐츠 규칙 CT-T05가 숫자 칩(`value_number`)을 새 블록으로 세던 것(GAME_DESIGN §5.1 원칙 1 — CR-C4-2)
- 공장 생성기의 판·막대 도우미 중복 제거(CR-WB2)

### Changed — 정본
- ARCHITECTURE v0.9.16 · DATA_MODEL v0.7.12 · MODULE_SYSTEM v0.7.13 · UI_UX_SPEC v0.4.14 · GAME_DESIGN v0.4.7 · TEST_PLAN v0.7.19 · PERFORMANCE_PLAN v0.5.5(BRIEF D-094~D-098 — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`·`PHASE5_NOTES_I0.md`)

## [0.1.0] — Phase 0~4 (Core 0.1.0 — 태그 없음)

### Added — Phase 4 (First Playable World — Adventure Island, 2026-12-08 ~ 2026-12-11 — 게이트 PASS, 2026-12-11 승인)
- 모험섬 모듈 `modules/adventure_island`(스테이지 12 · ko·en 문장 · 허브(소품 28 · NPC 3 · 허브 변화 6) · 오프닝 컷신 훅 · 아이콘) — 기준 해답 30개를 제품 엔진으로 다시 대조(30/30)
- 진행·평가 사슬: StarRater(OD-19) · RewardCalculator(규칙 1~10 · 끈기 보너스 XP +5) · UnlockEvaluator · ProgressionService · MissionService · StageOutcomeService(같은 시도 두 번 = 한 번, 확정·저장이 연출보다 먼저)
- 화면: 월드맵(3D 섬 · 카드 상태 5종) · 스테이지 선택 · 첫 실행(별명 선택) · 미션 패널 · 보상 화면 · 탐험 HUD · 대화 상자(E·클릭 말하기) · 컷신 오버레이 · 튜토리얼 코치 마크 · 새 블록 카드 · 설정 6탭 · 일시정지 전체 · 편집기 소리
- 모듈 검증기 FULL(G0·G7·G9·G10 · F1~F4 · 기준 해답 실행 검사)·명령줄 도구 · 모듈 스크립트 보안(허용 문법 검사 S-4 · 씬 텍스트 검사 · 로드 전 검사 · `.remap`·숨김·링크 파일 거부) · 스크립트 훅 3종(HookHost · 파사드 · 시간·오류 계측)
- 흐름: 첫 실행 → 오프닝 → 허브 → NPC → 미션 → 퍼즐 → 보상 → 허브 변화 · 이어하기 · 허브·월드맵 전환(월드 범위 로드·해제 · 입구 검사) · 개발용 월드 런처
- 시험·도구: SCN-04(W1 처음부터 끝까지 — headless + 실제 입력 창) · 자동 대리 점검 AUTO-P4-01·AUTO-UXH · W2 화면 순회·기준 그림 후보 · 판정기 V12(로그 PENDING = FAIL) · 창 시험 그리기 지킴이 · PT-01 첫 판정 · 전환 측정 — `docs/phase-reports/PHASE4_REPORT.md`

### Changed — Phase 4
- ARCHITECTURE v0.9.14 · DATA_MODEL v0.7.10 · MODULE_SYSTEM v0.7.9 · UI_UX_SPEC v0.4.12 · GAME_DESIGN v0.4.5 · TEST_PLAN v0.7.16 · PERFORMANCE_PLAN v0.5.4 정본 동기화(BRIEF D-071~D-091) · C6 타임아웃 5,000 s · W1 2,900 s

### Added — Phase 3 (Coding Engine, 2026-12-07 ~ 2026-12-08 — 게이트 PASS, 2026-12-08 승인)
- 블록 30종 데이터(`core/data/blocks/blocks.json`) · BlockDefinition · BlockRegistry(등록 규칙 14 · 놓을 자리 질의 · 팔레트 만들기) · 독자 블록 아이콘 30 · ko·en 블록 문구
- ProgramModel(편집 연산 14종 · 되돌리기 100칸 · 초안 자동 저장·복구 · 실행 중 읽기 전용) · ProgramValidator(검증 코드 34개)
- ProgramInterpreter(명시적 스택 VM — 재귀·await 0, 반복 3종·조건·함수·변수, 실행 한도 · 끝나지 않는 반복 감지 · 한 프레임 VM 시간 상한) · CommandDispatcher · 보드 시뮬레이션(메커닉 18종) · ExecutionController(실행·한 단계·멈춤·처음 자리로·다시 실행) · ExecutionDebugger
- BlockEditor 화면(끌기·탭·키보드만 편집 · 매개변수 팝오버 · 「모두 지우기」) · 퍼즐 화면(3D 보드 + 편집기 나란히, Regular/Compact) · 실패 패널·힌트 카드 · 실행 시각화(발자국 · 박자 구슬 · 한 단계 꼬리표 · 변수 띠) · 해 보기·기록하기(OD-15)
- 측정: 퍼즐 화면 방식 비교 PT-AB · VM 비용 · 창 프레임 회귀 기록(M4 참고값) · Windows 측정 zip 만드는 법 `docs/release/perf/WINDOWS_BENCH_HOWTO.md`
- 반박 검토 R-α·R-β, 측정 결함 M1, 수정 라운드(단계 6 · 게이트 전 P3-J2) — `docs/phase-reports/PHASE3_REPORT.md`

### Changed — Phase 3
- CODING_ENGINE v0.4.6 · ARCHITECTURE v0.9.10 · DATA_MODEL v0.7.6 · MODULE_SYSTEM v0.7.3 · UI_UX_SPEC v0.4.7 · PERFORMANCE_PLAN v0.5.3 · GAME_DESIGN v0.4.3 · TEST_PLAN v0.7.9 정본 동기화(BRIEF D-056~D-070) · C6 타임아웃 2400 s · P3 창 시험 2파일이 GdUnit이 최소화한 창을 되살림(D-069)

### Added — Phase 2 (3D Character Adventure, 2026-11-30 ~ 2026-12-06 — 게이트 PASS, 2026-12-07 승인)
- 보코 절차 로우폴리 캐릭터(599 삼각형)·NPC 리그, 리그 계약 `CharacterRig`(교체 가능), RigFactory
- 탐험: PlayerController(걷기·달리기·회전·점프·상호작용·경사 46°·구름 퐁 낙하 복귀·끼임 감시), 3인칭 카메라(지형 안 금지·좁은 곳 높이각 올림·몸 전체 화면 안·한 틱 회전 상한·투샷), 입력 컨텍스트, 시험 허브(울타리 = 못 넘는 경계)
- CC0 효과음 13개(Kenney 4팩, `assets/THIRD_PARTY.md`) · 효과음 표(음량·시작 위치)
- 성능: 디버그 오버레이·PerfSampler·품질 프리셋·장면 성능/자산 예산 검사(CI C4)·BENCH 장면·실행기·요약기·Windows 측정 빌드, M4 측정 기록 `docs/release/perf/P2_M4_2026-12-05.md`
- 자동 대리 점검 도구 `tools/development/auto_playcheck/`(창 모드 봇·검출기 19종·고장 시험·소리 분석 — 사용자 결정 D-052)
- 반박 검토 2건(결함 16건)·자동 점검 결함 6건 반영 — `docs/phase-reports/PHASE2_REPORT.md`

### Changed — Phase 2
- GAME_DESIGN v0.4.2 · TEST_PLAN v0.7.6 · ARCHITECTURE v0.9.4 · UI_UX_SPEC v0.4.2 등 정본 동기화(BRIEF D-050~D-053) · C6 타임아웃 2100 s

### Added — Phase 1 (Core Foundation, 2026-11-29 — 게이트 PASS, 2026-11-29 승인)
- Core 매니저: GameManager(전이표 T1~T18) · SceneManager · WorldManager·StageManager(골격) · ResourceManager · SaveManager(원자적 저장·복구·지문 충돌 방지·실행 잠금) · SettingsService · LocalizationManager(ko·en 실행 중 전환) · EventManager · BokoLog
- 셸·화면: App·Main·CompositionRoot, 메인 메뉴·설정(소리·언어)·일시정지·안내·부팅 오류, 디버그 시험 씬, 글꼴 Jua + Pretendard(OFL 1.1)
- 모듈·월드 정보 검증(manifest·world 수준), 엄격 JSON 검사
- CI 창 모드 단계 W1, 게이트 증거 저장, 판정기 자기 검증 37 시나리오, 깨끗한 커밋에서만 게이트 PASS(G1)
- 반박 검토 2건(결함 26건) 반영 — `docs/phase-reports/PHASE1_REPORT.md`
- Godot 4.7.2 프로젝트 뼈대(`project.godot` 고정값·InputMap·내보내기 프리셋), GdUnit4 6.2.3 동봉, 서드파티 대장 `assets/THIRD_PARTY.md`
- 공통 도메인 타입(Result·BokoError·SemVer·Ids·Dir·GridMath·CoreInfo·AssetKeyTable), application 포트, Phase 3·4 타입 스텁과 단계 간 시그니처 골격
- 로컬 CI(`tools/ci/run_ci.sh` C0~C10): 가져오기 전 검사, 스크립트 검사, 계층 검사 R-1~R-19, 엔진 밖 판정 V1~V11, "있어야 할 테스트" 게이트 R1~R5, 판정기 자기 검증 SELF-01~14

### Changed — Phase 1
- ADR-0001~0028 Accepted(2026-11-29 Phase 0 승인). ARCHITECTURE v0.8 · TEST_PLAN v0.6 · DATA_MODEL v0.7.1 정본 정정(BRIEF D-041~D-043)

### Added — Phase 0 (분석·상세 설계, 2026-11-28 ~ 2026-11-29)
- 요구사항 원문 정본 `docs/_shared/ORIGINAL_SPEC.md`, Queen 결정·용어집 `docs/_shared/BRIEF.md`
- PRD(REQ 498개, 원문 대비 변경 표 CHG-01~19), ARCHITECTURE, DATA_MODEL, CODING_ENGINE(블록 30종 카탈로그), MODULE_SYSTEM(검증 코드 157개, 예제 모듈), GAME_DESIGN(4개 월드 · 스테이지 44개 · W1 완전 명세), UI_UX_SPEC(와이어프레임 WF-01~14), TEST_PLAN(계획 ID 656개), PERFORMANCE_PLAN
- ADR-0001 ~ ADR-0028 (작성 시 Proposed — 2026-11-29 Phase 0 승인으로 Accepted)
- Godot 4.7.2 기술 스파이크 보고서와 재현 스크립트 `docs/architecture/spike/`
- 반증 검토 기록 `docs/_shared/review/`(R1 계약 · R2 원문 반영 · 독립 아키텍처 검토와 재검증) 및 재실행 가능한 검사 스크립트
- 사용자 결정 목록 `docs/_shared/OPEN_DECISIONS.md`(OD-01~33)
- Phase 0 결과 보고 `docs/phase-reports/PHASE0_REPORT.md`
