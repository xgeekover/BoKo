# Phase 1 수정 라운드 목록 (Queen, 2026-11-29)

> 단계 3(반박 검토) 결과와 함께 **한 번에** 처리한다. 출처: P1-F 정본 동기화 `PHASE1_DOCSYNC.md` §1.1 (나) Q-1~Q-11 → Queen 결정 D-046, BRIEF D-044 정리 대상. 처리하면 줄 끝에 커밋 해시를 적는다.

## 코드 수정 (원문·정본 의미를 지키는 쪽으로)

| # | 출처 | 할 일 | 이유 |
|---|---|---|---|
| F-01 | Q-4 N-B14 | 손상본 보관을 PRIMARY 하나가 아니라 **읽지 못한 파일 전부**(TEMP·BACKUP 포함)로 — DATA_MODEL §12.5 "읽지 못한 파일은 보관" 그대로 + 테스트 | 정본보다 좁은 구현 = 조용한 축소(침묵 ≠ 축소) |
| F-02 | Q-3 N-B09′ | 충돌을 알아챈 그 호출에서 충돌 사본 쓰기도 실패하면 **그 호출에서 바로** `save_failed`(보호자 안내)를 보낸다 + 테스트 | 아이 창의 진행이 어디에도 안 남았는데 알림이 다음 쓰기까지 늦어진다 |
| F-03 | Q-9 N-D14 | 전이 T10: 다음 스테이지를 못 열 때 `check_open`의 코드를 그대로 돌려주고 T7처럼 `world_unavailable`도 확인 + 테스트 | 모든 실패를 `stage_locked`로 바꾸면 원인 안내가 틀린다 |
| F-04 | Q-10 N-D25 | `ModuleSourcePort.get_root() -> String` 추가(ARCHITECTURE §5.10 + ResModuleSource·InMemoryModuleSource), 모듈 보고 `sources[].root`를 추정 대신 그 값으로 | 보고서가 추정값을 쓰지 않게 — 작은 포트 추가(계약 변경은 정본 먼저) |
| F-05 | Q-6 N-C13′ | ko `core.ui.toast.save_failed`를 24자 이하로("저장이 잘 안 됐어요. 어른께 알려 주세요.") — P1-E 병합 뒤 카탈로그에서 | WF-14 상한 |
| F-06 | D-044 정리 | ProgressSnapshot(P1-D 임시 다리) → ProgressView(P1-B)로 통합(빠진 읽기 `stage_attempts`·`tutorial_done`은 ProgressView에 더함) | 저장 스키마를 두 곳이 따로 읽으면 어긋난다 |
| F-07 | D-044 정리 | JsonCatalogLoader 어휘 검사 → domain `StrictJsonScanner` 하나로 | 같은 함정 검사를 두 벌 두지 않는다 |

## 정본 표기 (코드 그대로 두고 문서에 적기)

| # | 출처 | 할 일 |
|---|---|---|
| F-11 | Q-1 N-08 | ADR-0026: `debug_overlay` F3은 모든 빌드에 **배정**, 반응은 InputManager가 디버그·벤치 빌드에서만(정정 줄 — 결정 본문 불변) |
| F-12 | Q-2 N-B03 | ARCHITECTURE §5.4 주석: 보관본 개수 규칙(DATA_MODEL §12.1)은 포트 구현이 지킨다 |
| F-13 | Q-5 N-C08 | ARCHITECTURE §8: `EngineErrorCapture.suppress_own` 동안 다른 스레드 엔진 오류도 세지 않는 한계 — P3(스레드 실행 증가) 때 다시 판단 |
| F-14 | Q-6 | UI_UX_SPEC·WF-14: 토스트 "≤ 2줄"(en 52자 상한 유지) |
| F-15 | Q-7 N-D10 | MODULE_SYSTEM: 런타임 모듈 보고는 P1 즉시 쓰기, "1초 1회 묶음"은 P4 |
| F-16 | Q-8 N-D13 | ARCHITECTURE 전이표: 이번 실행 진입 실패(`world_unavailable`)는 GameManager가 WorldManager로 확인(T7·T10) — StageManager 의존 추가는 P4 재검토(U-AR 항목) |
| F-17 | Q-11 N-D29 | ARCHITECTURE U-AR: domain 하위 폴더 순환 `stage` ↔ `module` — P3에 결정 |
| F-18 | Q-3·Q-4 | F-01·F-02 반영 뒤 ARCHITECTURE §5.14.7·DATA_MODEL §12.5 문구를 코드와 다시 맞춘다 |
