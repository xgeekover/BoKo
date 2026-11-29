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
| F-08 | Queen 스크린샷 확인 | 1280×720 메인 메뉴에서 3D 섬 배경이 한국어 슬로건 줄과 겹친다(`build/evidence/P1/1280x720/main_menu_ko.png`) — 배경을 글자 없는 영역에 두거나 크기 조정, 겹침을 잡는 검사 추가 검토 | 읽기 어려움(아이 대상) |
| F-09 | Q-E5 | 글꼴 시스템 대체 끔을 코드 대신 글꼴 `.import` 설정으로(Godot 표준 위치) — 테마 쪽 중복 설정 제거 | 한 곳에서만 정한다 |
| F-10 | Q-E6 | `@test-id IT-LO-08`을 실제 화면 검사(P1-E)로 옮기고, 와이어프레임 상자 대체 검사(P1-C)는 태그 없는 보조 검사로 — IT-LO-08 완전 통과 판정은 실제 화면 기준 | 계획 ID = 실제 기대값을 재는 시험 |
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
| F-19 | Q-E3 | P1-E 계약 더하기(`CompositionRoot.build()` 선택 인수 quit handler·test overrides, 개발자 인수 읽기, `App.boot(test_services)`·`App.shutdown()`, 디버그 인수 `--auto-quit=`·`--ui-tour --out=`, asset_keys.json 없을 때 Core 자산 키 검사 건너뜀, P1 월드맵·허브·퍼즐 경로 = `screen_unavailable`)를 ARCHITECTURE §4.1·§4.2·§6.1에 적는다 |
| F-18 | Q-3·Q-4 | F-01·F-02 반영 뒤 ARCHITECTURE §5.14.7·DATA_MODEL §12.5 문구를 코드와 다시 맞춘다 |

## Queen 결정만 (수정 없음)

- Q-E1 승인·반영: T14에 시험 씬(디버그) 일시정지 허용(ARCHITECTURE v0.9.2), ES-T12 테스트 정식 위치로.
- Q-E2 변형 실행 5건(IT-SL-01·02·03, IT-LO-03·06) 수용 — Phase 1 보고서 "변형 실행" 표에 적고 원형은 P3·P4에 다시(D-045).
- Q-E4 디버그 전용 인수 2개 승인(`--ui-tour`는 TEST_PLAN W2가 정한 인수, `--auto-quit`는 디버그 빌드만).
- Q-E7 수용: P1에는 진행 기록을 만드는 공개 경로가 없어 "이어하기"가 P4 전에는 보이지 않는다 — 변형 실행 표에 함께 적는다.
- FX-1 병합(007ab30): Q-FX1-1 수용 — 정상본 앞의 TEMP·BACKUP이 열리지 않아도 저장 안 하는 실행(C-2보다 넓지만 안전한 쪽). Q-FX1-2 수용 — 실행 중 PRIMARY가 열리지 않게 되면 SM-5(쓰기 실패·다시 시도).
- **F-20**(Q-FX1-3, 수정 라운드 병합 뒤 Queen): 메인 메뉴 안내 문구를 원인별로(`is_read_only()` 새 버전 / `has_conflict()` 충돌 / `is_save_unavailable()` 열 수 없음) — 지금은 충돌에서도 "업데이트해 주세요".
- FX-2 병합(0628461): Q-FX2-1 — 날 제어 문자는 `JSON_PARSE_ERROR` 유지(표준 JSON 해석 오류와 같은 뜻, 코드 표·M6 합계 불변). Q-FX2-2 — 파일당 어휘 문제 개수 상한은 보고 형태를 바꾸므로 **P4(모듈 FULL 검증·CLI)에서 결정**(정본 U 항목으로). Q-FX2-3 — 포트 계약 테스트 PORTS 표에 `get_root` 추가(Queen).
- FX-3 병합(78cf860): Q-FX3-1 — IT-LO-08 창 모드 표기는 정본(TEST_PLAN 이름 칸 "(창 모드)")을 고친 뒤 `extract_planned_tests.py`의 `MODE_EXCEPTIONS` 항목을 지운다(문서 반영 작업자 → Queen). Q-FX3-2 — 게이트 증거에 `planned_tests.json`도 복사(다음 게이트의 사라진 ID 비교에 필요) 수용. Q-FX3-3 — G1은 "커밋 없음"도 fail(C-5 제목 "커밋된 깨끗한 트리에서만 PASS") 수용. B-06 나머지(EngineErrorCapture가 오류를 옮기는 동안 다른 스레드 엔진 오류는 파일에 안 남음) — R-16 허용 목록 변경이 필요해 **P3에서 F-13과 함께 결정**. FX-3이 FX-1 소유 `test_save_load_flow.gd`의 IT-SL-02 함수(B-12)를 고친 것 — 배정 지적에 필요한 최소 수정이고 병합 충돌 없음, 수용.
- **F-20 처리(Queen)**: 메인 메뉴 안내를 원인별로(`MainMenuScreen.save_state_notice_key` — 충돌 먼저, 열 수 없음, 새 버전) + 회귀 테스트 `tests/unit/presentation/menus/test_main_menu_notice.gd`.
