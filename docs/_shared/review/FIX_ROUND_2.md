# Phase 0 수정 라운드 2 — 독립 아키텍처 검토(ARCH_REVIEW) 대응 (Queen, 2026-11-29)

입력: `docs/_shared/review/ARCH_REVIEW.md`(R3: CRITICAL 0 · MAJOR 6 · MINOR 15). 게이트 기준: CRITICAL 0이고 MAJOR는 수정 또는 사용자 수용(QD-6).
각 수정자는 **자기 담당 파일만** 고친다. 발견 상세(근거·실측·수정 제안)는 ARCH_REVIEW의 해당 절을 읽는다.

## Queen 결정 (두 수정자가 같은 설계를 쓰도록 미리 정함)
- **QD-11 (AR3-003 일시정지 소유권)**: 트리 일시정지(`get_tree().paused`)는 **GameManager가 소유**한다(퍼즐 화면이 아님). `App`·`Main` 셸·`SceneManager`·`UIManager` 오버레이(일시정지 메뉴·대화 상자)는 `PROCESS_MODE_ALWAYS`, 월드·퍼즐 콘텐츠는 `PROCESS_MODE_PAUSABLE`. 일시정지 메뉴에서 떠나기(섬으로/월드맵/메인 메뉴): 오버레이 닫기 → `ExecutionController.stop()`·`close()` → **일시정지 해제** → `SceneManager.request()` 순서(전이표 T14 고정). 표현 감시(8 s)는 **일시정지 시간을 세지 않는다**(`pause(reason)`가 감시를 멈추고 `resume`이 다시 건다).
- **QD-12 (AR3-004 성공 저장 시점)**: 목표 달성으로 ENDING에 들어가는 순간 `StageResult`·보상을 **먼저 확정·저장(save_now)**하고 그다음 결과 연출을 보여 준다. ENDING 중 나가기·앱 종료·크래시에도 성공이 남는다. 보상 지급은 시도 ID 기준 **멱등**(같은 성공을 두 번 주지 않음). 앱 종료 요청(`NOTIFICATION_WM_CLOSE_REQUEST`)은 `flush` 후 종료.
- **QD-13 (AR3-005 두 인스턴스)**: **단일 인스턴스 잠금** — `user://` 잠금 파일(PlatformPort 배타 생성, PID·시각 기록, 오래된 잠금 판정 규칙). 두 번째 실행은 아이에게 짧은 안내("보코가 이미 켜져 있어!")를 보이고 종료. 추가로 SaveManager는 불러올 때의 저장 파일 지문(크기·수정 시각·해시)을 기억하고, 쓰기 직전 달라졌으면 **덮어쓰지 않고** 충돌 사본으로 저장 + 보호자 공간에 알림.
- **QD-14 (AR3-001 씬은 "실행 가능한 데이터 금지")**: D-030을 강화 — 모듈 `.tscn`은 스크립트뿐 아니라 **실행 가능한 데이터도 금지**: AnimationPlayer·AnimationLibrary의 method 트랙(`call` 트랙), AnimationTree `advance_expression`·Expression 속성, `[connection]` 절(신호 연결), 씬 루트 밖을 가리키는 NodePath(`/root/…`·루트 위로 올라가는 `../`), 허용 목록 밖 노드 타입. builtin·external 모두 텍스트 검사(MODULE_SYSTEM §3.6.2)로 거부. 허용 노드·속성 목록을 정본에 둔다. BRIEF D-030은 Queen이 갱신한다.
- **QD-15 (AR3-002 계층 검사 구멍)**: layer_check는 ① `preload`/`load`/`ResourceLoader.*`의 **상대 경로를 절대 경로로 풀어** 판정 ② `uid://` 참조는 `.uid` 대응으로 풀어 판정(풀 수 없으면 core에서 금지) ③ domain·application의 Godot 전역 접근은 **허용 목록 방식**(금지 목록 열거 아님 — `Engine`·`OS`·`DisplayServer`·`ProjectSettings` 등은 platform/infrastructure만) ④ `"/root/"` 문자열·`get_node("/root…")`·`get_tree().root` 사용을 presentation/app 밖에서 금지(R-3 보강). `App → CompositionRoot` 호출은 명시적 예외 규칙으로(AR3-007).
- **AR3-006**은 사용자 결정 — Queen이 PRD·OPEN_DECISIONS(OD-33)에 올린다. 수정자는 ARCHITECTURE §1.2·ADR-0006·MODULE_SYSTEM §10.2에 "Core 무수정 = 기존 규칙 어휘(메커닉·블록·목표·훅·tile_style) 안의 월드, 새 규칙 = Core MINOR 릴리스(OD-33 확인 대기)" 경계를 **명시**만 한다.

## 수정자 배정
| 수정자 | 담당 파일 | 처리 항목 |
|---|---|---|
| G1 | `docs/architecture/ARCHITECTURE.md`, `docs/architecture/DATA_MODEL.md`, `docs/module-system/MODULE_SYSTEM.md`, ADR-0003·0004·0006·0007·0011·0024·0025·0026·0027·0028 | AR3-001(QD-14)·002(QD-15)·003(QD-11 아키텍처 몫: §5.14.2 T14·GM-7·§7.1 process_mode)·004(QD-12 아키텍처 몫: §5.14.5 ST-1·ST-2, SaveManager)·005(QD-13)·006(경계 명시)·007·010·011·012·013·014·015·016·018·019·020(아키텍처 몫: `state_key` 계약)·021(ADR-0028 몫) |
| G2 | `docs/coding-system/CODING_ENGINE.md`, `docs/quality/TEST_PLAN.md`, `docs/quality/PERFORMANCE_PLAN.md`, ADR-0002·0012·0013·0014·0021·0022·0023 | AR3-003(QD-11 실행 제어 몫: CE §6.8 pause·감시)·004(QD-12 CE §6.2 ENDING)·008·009·017·020(엔진·테스트 몫: `state_key` 완전성 검사)·021(ADR-0002·TEST_PLAN 몫), **AR3-001~005 각각의 회귀 테스트 케이스**(새 ID, TEST_PLAN — R3 실측 재현 포함) |
