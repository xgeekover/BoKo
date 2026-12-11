# Changelog

이 프로젝트의 주요 변경을 기록한다. 형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/)를 따르고, Core 버전은 [Semantic Versioning](https://semver.org/lang/ko/)을 따른다(Phase 1 시작 시 `0.1.0`, BRIEF D-022).

## [Unreleased]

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
