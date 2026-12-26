# BoKo 문서 색인

> BoKo – Coding Adventure · Phase 0(분석·상세 설계) 산출물. 모든 문서는 한국어 본문 + 영어 식별자.
> 이 폴더에는 `.gdignore`가 있어 Godot가 가져오지 않는다(게임 빌드에 포함되지 않음).

## 처음 읽는 순서
1. [`_shared/ORIGINAL_SPEC.md`](_shared/ORIGINAL_SPEC.md) — 요구사항 원문(정본, 수정 금지)
2. [`phase-reports/PHASE0_REPORT.md`](phase-reports/PHASE0_REPORT.md) — Phase 0 결과 보고(요약·결정·리스크·승인 요청)
3. [`_shared/OPEN_DECISIONS.md`](_shared/OPEN_DECISIONS.md) — 사용자 결정이 필요한 항목 통합 목록
4. [`PRD.md`](PRD.md) — 요구사항 ID(REQ-…) 체계와 수용 기준
5. [`architecture/ARCHITECTURE.md`](architecture/ARCHITECTURE.md) → [`architecture/DATA_MODEL.md`](architecture/DATA_MODEL.md)

## 원문 §13 Phase 0 산출물 대응
| 원문 산출물 | 문서 | 비고 |
|---|---|---|
| PRD.md | [`PRD.md`](PRD.md) | REQ 474+ · 추적 매트릭스 · 열거 항목 대조 |
| ARCHITECTURE.md | [`architecture/ARCHITECTURE.md`](architecture/ARCHITECTURE.md) | 계층·의존 규칙·컴포넌트 매핑·포트·흐름·디렉터리 확정 |
| GAME_DESIGN.md | [`game-design/GAME_DESIGN.md`](game-design/GAME_DESIGN.md) + [`game-design/worlds/`](game-design/worlds/) | 세계관·보코·4개 월드·스테이지 44·진행/보상 · W1 완전 명세 |
| CODING_ENGINE.md | [`coding-system/CODING_ENGINE.md`](coding-system/CODING_ENGINE.md) + [`coding-system/blocks.catalog.json`](coding-system/blocks.catalog.json) | 블록 30개·VM·상태 기계·시뮬레이션 규칙·단위 테스트 계획 |
| MODULE_SYSTEM.md | [`module-system/MODULE_SYSTEM.md`](module-system/MODULE_SYSTEM.md) + [`module-system/examples/`](module-system/examples/) | 검증 코드 150·모듈 테스트 147·새 월드 추가 절차 |
| UI_UX_SPEC.md | [`game-design/UI_UX_SPEC.md`](game-design/UI_UX_SPEC.md) + [`game-design/wireframes/`](game-design/wireframes/) | 화면 흐름·와이어프레임 WF-01~14·퍼즐 화면 배치 |
| PERFORMANCE_PLAN.md | [`quality/PERFORMANCE_PLAN.md`](quality/PERFORMANCE_PLAN.md) | 기준 기기 정의안·지표·예산·벤치 |
| DATA_MODEL.md | [`architecture/DATA_MODEL.md`](architecture/DATA_MODEL.md) | 스키마 정본 |
| ADR 문서 | [`adr/`](adr/) | ADR-0001 ~ ADR-0033 |
| (테스트 전략, 원문 Phase 0 게이트) | [`quality/TEST_PLAN.md`](quality/TEST_PLAN.md) | 원문 §14 23항목 매핑·CI·Phase 0~8 게이트 판정표 |
| (Godot 기술 검증) | [`architecture/TECH_SPIKE_REPORT.md`](architecture/TECH_SPIKE_REPORT.md) + [`architecture/spike/`](architecture/spike/) | Godot 4.7.2 실측 |
| (스튜디오 A단계 기획) | [`game-design/STUDIO.md`](game-design/STUDIO.md) + [`game-design/studio/`](game-design/studio/) | 아이가 스테이지를 만드는 화면 · 사용자 승인 2026-12-23 |
| (그림 다듬기) | [`game-design/ART_POLISH.md`](game-design/ART_POLISH.md) | 부족했던 것 · 방향 · 바탕 · 한도 (Core 0.5.0) |
| (설치 안내 · 릴리스 노트) | [`release/INSTALL_ko.md`](release/INSTALL_ko.md) · [`release/INSTALL_en.md`](release/INSTALL_en.md) · [`release/0.5.1/RELEASE_NOTES.md`](release/0.5.1/RELEASE_NOTES.md) · [`release/0.5.0/RELEASE_NOTES.md`](release/0.5.0/RELEASE_NOTES.md) · [`release/0.4.0/RELEASE_NOTES.md`](release/0.4.0/RELEASE_NOTES.md) · [`release/0.3.5/RELEASE_NOTES.md`](release/0.3.5/RELEASE_NOTES.md) | 원문 Phase 8 — 보호자용 |

## 작업 기록 (Queen)
- [`_shared/BRIEF.md`](_shared/BRIEF.md) — Queen 결정 D-001~, 용어집, 블록·메커닉 기준 목록, 실측 함정
- [`_shared/PHASE0_LOG.md`](_shared/PHASE0_LOG.md) — 진행 기록
- [`_shared/INTEGRATION_PLAN.md`](_shared/INTEGRATION_PLAN.md), `_shared/INTEGRATION_LOG_*.md` — 변경 제안 통합 기록
- [`reference/moodboard/`](reference/moodboard/) — 참고 이미지(내부 전용, 배포 금지)

## ADR 목록
| 번호 | 주제 |
|---|---|
| 0001 | 엔진 Godot 4.7.2 · Compatibility 렌더러 |
| 0002 | 테스트 프레임워크(GdUnit4) · CI 통과 판정 |
| 0003 | 계층 아키텍처 · 의존성 규칙 자동 검사 |
| 0004 | 시뮬레이션 우선 보드 + 3D 표현 분리 |
| 0005 | 프로그램 AST(JSON) + 스택 VM |
| 0006 | 콘텐츠 모듈 · 신뢰 수준 · 메커닉 레지스트리 · Script Hook |
| 0007 | 저장 형식 · 원자적 쓰기 · 마이그레이션 |
| 0008 | 런타임 번역 로딩 |
| 0009 | Autoload 최소화 · Composition Root · EventBus |
| 0010 | 절차적 로우폴리 에셋 · CharacterRig |
| 0011 | 디렉터리 구조 확정 |
| 0012 | 보드 시뮬레이션 의미 규칙 |
| 0013 | 실행 한도 · 시간 제어 |
| 0014 | 편집 연산 모델(명령 패턴·실행 취소) |
| 0015 | 모듈 검증 프로필 · 엄격 JSON |
| 0016 | 모듈 의존성 · 버전 해석 |
| 0017 | 모듈 번역 도메인 · 월드 단독 실행 |
| 0018 | 별점 · 보상 경제 |
| 0019 | 학습 곡선 · 도전 스테이지 배치 |
| 0020 | 퍼즐 화면 레이아웃 · 3D 뷰 배치 |
| 0021 | CI 파이프라인 · "있어야 할 테스트" 게이트 |
| 0022 | 성능 측정 방법론 · 기준 기기 |
| 0023 | 품질 게이트 판정 값 · 판정 불가 게이트 |
| 0024 | 씬 · 리소스 수명 |
| 0025 | 플랫폼(OS) 종속 코드 격리 |
| 0026 | 입력 체계(액션 · 컨텍스트) |
| 0027 | 배포 패키지 형식 |
| 0028 | 오류 처리 · 로깅 |
| 0029 | 스튜디오 스테이지 — 월드 모듈이 아닌 별도 길 |
| 0030 | 함께 쓰는 빛과 하늘 · 미리 칠한 명암 · 자동 화질 |
