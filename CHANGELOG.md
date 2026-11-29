# Changelog

이 프로젝트의 주요 변경을 기록한다. 형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/)를 따르고, Core 버전은 [Semantic Versioning](https://semver.org/lang/ko/)을 따른다(Phase 1 시작 시 `0.1.0`, BRIEF D-022).

## [Unreleased]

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
