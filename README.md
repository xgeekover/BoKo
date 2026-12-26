# BoKo – Coding Adventure (보코)

> **CODE · PLAY · EXPLORE** — 코딩으로 만들고, 모험으로 배우는 세상!

8~12세 어린이가 블록을 조립해 캐릭터 보코를 움직이며 코딩의 핵심 원리(순차 · 반복 · 조건 · 함수 · 변수)를 익히는 3D 어드벤처 게임.

## 현재 상태

| 항목 | 상태 |
|---|---|
| Phase 0 — 분석·상세 설계 | **완료 · 2026-11-29 승인** ([결과 보고](docs/phase-reports/PHASE0_REPORT.md)) |
| Phase 1 — Core Foundation | **완료 · 2026-11-29 승인** ([결과 보고](docs/phase-reports/PHASE1_REPORT.md)) — 게이트 `CI_VERDICT RESULT: PASS`(테스트 424 + 창 4) |
| Phase 2 — 3D Character Adventure | **게이트 PASS · 2026-12-07 승인** ([결과 보고](docs/phase-reports/PHASE2_REPORT.md)) — 창 모드 게이트 PASS(테스트 587 + 창 모드 10, run `20261206T061719Z-dd9728e-v974`), 자동 대리 점검 통과 · 사람 확인 대기 항목은 나중에 |
| Phase 3 — Coding Engine | **게이트 PASS · 2026-12-08 승인** ([결과 보고](docs/phase-reports/PHASE3_REPORT.md)) — 창 모드 게이트 PASS(필수 계획 테스트 428/428 · 테스트 1,064 + 창 모드 14, run `20261208T000521Z-7bd5c34-l6fe`), 사람 확인 대기 항목은 나중에(보고서 §9) |
| Phase 4 — First Playable World (Adventure Island) | **게이트 PASS · 2026-12-11 승인** ([결과 보고](docs/phase-reports/PHASE4_REPORT.md)) — 창 모드 게이트 PASS(필수 계획 테스트 645/645 · 테스트 1,467 + 창 모드 15, run `20261211T094528Z-6de6498-cm6w`), 모험섬 12 스테이지 처음부터 끝까지 · 사람 확인 대기 항목은 나중에(보고서 §9) |
| Phase 5 — World Module Expansion | **게이트 PASS · 2026-12-13 승인** ([결과 보고](docs/phase-reports/PHASE5_REPORT.md)) — 창 모드 게이트 PASS(필수 계획 테스트 654/654 · 테스트 1,665 + 창 모드 15, run `20261212T220128Z-4e99025-fzva` — 2회차, 1회차는 W2만 모니터 크기로 실패), 네 월드 44 스테이지(로보 공장섬 · 신비의 숲섬 · 별항구 추가) · 5번째 예제 월드를 Core 변경 없이 꽂는 리허설 PASS · Core 0.2.0 → 0.2.2 · 사람 확인 대기 항목은 나중에(보고서 §9) |
| Phase 6 — Game Progression & Polish | **게이트 PASS · 2026-12-19 승인** ([결과 보고](docs/phase-reports/PHASE6_REPORT.md)) — 창 모드 게이트 PASS(필수 계획 테스트 663/663 · 테스트 1,883 + 창 모드 15, run `20261219T064745Z-f4182ea-yarq` — 앞 창 게이트 `8ljd`는 설정 정보 탭 넘침 BUG-0091로 실패 → Core 0.3.2로 고친 뒤 다시), 보상 · 업적 25 · 꾸미기 23 · 바람방울 32 · 효과음 31 · 음악 6 · 배움 노트 · 보호자 공간 · 쉬어 가기 · 읽어 주기 · 고대비 · Core 0.2.2 → 0.3.0 → 0.3.2 · 사람 확인 대기 항목은 나중에(보고서 §9) |
| Phase 7 — Optimization & QA | **게이트 PASS · 2026-12-22 승인** ([결과 보고](docs/phase-reports/PHASE7_REPORT.md)) — 저사양 목표 미달 · 판정 불가 행이 있는 채로 이름 지정 승인(보고서 11절) · Core 0.3.2 → 0.3.4 |
| Phase 8 — Multi-platform Build & Release | **게이트 PASS · 2026-12-23 승인** ([결과 보고](docs/phase-reports/PHASE8_REPORT.md)) — 창 모드 게이트 PASS(필수 계획 테스트 665/665 · 테스트 2,191 + 창 모드 16, run `20261222T133422Z-a5651f6-4crr` — 2회차, 1회차는 다섯째 섬 꽂기 검사로 실패), 세 OS 출시 파일 · 설치 안내 · 릴리스 노트 · Core 0.3.4 → 0.3.5. Windows · Linux 실행과 사람 확인은 판정 불가(보고서 8절) |
| 스튜디오 A단계 — 아이가 스테이지 만들기 | **게이트 PASS · 2026-12-24 승인** ([결과 보고](docs/phase-reports/STUDIO_A_REPORT.md)) — 창 모드 게이트 PASS(테스트 2,343 + 창 모드 16, run `20261223T154851Z-97e56ad-4osh` — 2회차, 1회차는 긴 언어의 글 넘침으로 실패), 놓을 것 17종 · 목표 4종 · 50개까지 · Core 0.3.5 → 0.4.0. 아이가 써 보는 확인과 Windows · Linux 실행은 대기(보고서 5절) |
| 그림 다듬기 — 게임 전체의 그림과 화면 | **게이트 PASS · 2026-12-26 병합과 공개 승인** ([결과 보고](docs/phase-reports/ART_POLISH_REPORT.md)) — 창 모드 게이트 PASS(테스트 2,472 + 창 모드 16, run `20261225T223609Z-03efd3a-1lin` — 2회차, 1회차는 섬 모듈 변경의 신고 빠짐으로 멈춤), 섬 · 보코와 친구들 · 퍼즐 판 · 메뉴를 다시 그림 · 화질 자동 · Core 0.4.0 → 0.5.0. 사람이 보는 확인과 Windows · Linux 실행 · 느린 컴퓨터 측정은 대기(보고서 5절) |
| 섬에서 스페이스 고침 — 사용자가 찾은 결함 | **게이트 PASS · 2026-12-26 공개 승인** ([결함 기록](docs/quality/defects/BUG-0152.md)) — 창 모드 게이트 PASS(테스트 2,476 + 창 모드 16, run `20261226T084058Z-9f53080-uor8` — 3회차, 1회차는 옛 시험 하나 · 2회차는 시험 이름표 중복으로 멈춤 · 창 단계는 모니터가 빠져 다시 잼), Core 0.5.0 → 0.5.1. 사람이 보는 확인 · Windows에서 끝까지 · Linux 실행은 대기 |

## 설치

보호자용 설치 안내: [한국어](docs/release/INSTALL_ko.md) · [English](docs/release/INSTALL_en.md) · [릴리스 노트 0.5.1](docs/release/0.5.1/RELEASE_NOTES.md)([0.5.0](docs/release/0.5.0/RELEASE_NOTES.md) · [0.4.0](docs/release/0.4.0/RELEASE_NOTES.md) · [0.3.5](docs/release/0.3.5/RELEASE_NOTES.md)).
게임 파일: [GitHub Releases](https://github.com/xgeekover/BoKo/releases)에 **시험판(Pre-release)**으로 있다(맥 · Windows · Linux). **Windows는 Windows 10 컴퓨터 한 대에서 켜지는 것까지만 확인했고(끝까지는 아직), Linux에서는 켜 보지 않았다.** 서명이 없어 처음 켤 때 보안 경고가 나온다 — 설치 안내대로 연다.

## 기술 스택

- Godot Engine **4.7.2-stable** (고정) · GDScript(정적 타입) · Compatibility 렌더러
- 대상: Windows · Linux · macOS, 저사양 PC, 오프라인, 한국어·영어
- 테스트: GdUnit4 6.2.3 + 엔진 밖 판정(ADR-0002·0021)

## 문서

- [문서 색인](docs/README.md) — Phase 0 산출물 전체
- [요구사항 원문](docs/_shared/ORIGINAL_SPEC.md) · [PRD](docs/PRD.md) · [아키텍처](docs/architecture/ARCHITECTURE.md) · [데이터 모델](docs/architecture/DATA_MODEL.md)
- [코딩 엔진](docs/coding-system/CODING_ENGINE.md) · [모듈 시스템](docs/module-system/MODULE_SYSTEM.md) · [게임 디자인](docs/game-design/GAME_DESIGN.md) · [UI/UX](docs/game-design/UI_UX_SPEC.md)
- [테스트 계획](docs/quality/TEST_PLAN.md) · [성능 계획](docs/quality/PERFORMANCE_PLAN.md) · [ADR](docs/adr/)
- [사용자 결정이 필요한 항목](docs/_shared/OPEN_DECISIONS.md)

## 자동 테스트 (Phase 1~)

```bash
tools/ci/run_ci.sh              # 매 작업 — 마지막 줄 CI_VERDICT RESULT: PASS 여야 한다
tools/ci/run_ci.sh --phase 1    # Phase 게이트(그 Phase 요구 테스트 ID 전부)
```

## 설계 문서 검사 (Phase 0)

```bash
python3 docs/_shared/review/r1/run_all.py        # 문서 간 계약·데이터 일관성 → R1 ALL PASS
python3 docs/_shared/review/r2/run_all.py        # 원문 요구 반영·문구 길이·ADR 형식
(cd docs/game-design/worlds/sim && python3 verify.py)   # W1 기준 해답 임시 검증 → ALL OK
```

## 라이선스·자산

BoKo는 독자 IP다. © 2026 BoKo · 모든 권리 보유. 소스 코드를 볼 수 있더라도 다시 쓰거나 나누려면 허락이 필요하다. 서드파티 자산은 `assets/THIRD_PARTY.md`(Phase 1부터)에 기록한다. `docs/reference/moodboard/`의 참고 이미지는 내부 분위기 참고용이며 배포하지 않는다.
