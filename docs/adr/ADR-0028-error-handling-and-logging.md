# ADR-0028: 오류 처리와 로깅 — 반환값으로 알리기 · 4분류 · 개인정보 없는 로컬 로그

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-29
- **작성**: A2 아키텍트(수정 라운드 1, 수정자 F6 — Queen QD-4: ARCHITECTURE 구조 결정 중 ADR이 없던 것)
- **근거 자료**: `ARCHITECTURE.md` §5.1(BokoError·Result)·§5.10(BokoLog — 옛 이름 `Logger`, 2026-11-29 개정 참고)·§5.14.0(오류 규칙)·§8, BRIEF D-009·D-011·D-023·D-026·D-035, `TECH_SPIKE_REPORT.md` §2(headless가 오류에도 exit 0·멈춤), ADR-0002(판정)

## 맥락

- 원문 §16-9 「오류가 발생하면 원인을 분석하고 수정한 후 재검증한다」, §7 「잘못된 모듈은 격리」, §8 실패 압박 완화, §16-13 개인정보 수집 금지, §16-11·12 외부 서비스·온라인 의존 금지.
- GDScript에는 예외(try/catch)가 없다. `push_error`는 흐름을 멈추지 않고, headless 실행은 스크립트 오류에도 exit 0으로 끝나거나 멈출 수 있다(A1 실측) — "오류가 났는지"를 엔진에 맡기면 놓친다.
- 아이에게 보이는 "실패"(보코가 구멍에 빠짐)는 오류가 아니라 정상 게임 흐름이다. 콘텐츠 오류·환경 오류·코드 버그와 섞이면 안 된다.
- 이 결정은 v0.3까지 ARCHITECTURE §8에만 있었고 ADR이 없었다.

## 결정

1. **실패는 반환값으로**: 값이 있는 요청은 `Result`(`ok`·`value`·`error: BokoError`·`warnings`), 파일 I/O 한 번은 Godot `Error`, 여러 단계는 전용 결과 객체(`SaveLoadResult` 등). `BokoError` = `code`(StringName, 문서에 적힌 값만) + 개발자용 영어 `message` + 아이·보호자용 `user_message_key`(로컬라이즈 키) + `args` + `cause`. **`push_error`·`assert`로 흐름을 바꾸지 않는다**(`push_error`는 BokoLog ERROR 싱크 안에서 기록 목적으로만).
2. **4분류와 처리**(ARCHITECTURE §8 표가 정본): ① 아이 프로그램 오류(빈 슬롯·낙하·무한 반복) = **정상 흐름** — ValidationIssue/FailureInfo → 블록·칸 표시 + 설명 키, 비종료 경고(D-032)는 실행 계속, 표시 색 = 종료 실패 주황·경고 노랑(빨강 없음, D-035) ② 콘텐츠 오류 = 모듈 격리·보고, 게임 계속(D-009), 런타임 훅 고장은 그 훅만 끔 ③ 환경 오류(저장 실패·디스크 가득) = 재시도·백업 복구·메모리 진행 유지·보호자용 해요체 안내 ④ 프로그래밍 버그 = 디버그 `assert` + 오류 로그 / 릴리스 = 오류 로그 + 안전한 화면(월드맵, Core 데이터 손상이면 `boot_error`)으로, 실행 엔진 안이면 그 실행만 `internal_error`.
3. **허용되지 않은 호출**(상태 기계 밖)은 아무것도 바꾸지 않고 `failure(&"bad_transition")` + WARN(ARCHITECTURE §5.14.0).
4. **로깅**: `BokoLog`(application — 2026-11-29 V1 개정으로 `Logger`에서 이름 변경) → 싱크 `ConsoleLogSink`(디버그) · `FileLogSink`(`user://logs/boko.log`, 1 MiB × 3 회전) · 테스트 `MemoryLogSink`. 범주 = `boot`·`module`·`save`·`exec`·`scene`·`i18n`·`perf`·`hook`. 수준 DEBUG/INFO/WARN/ERROR.
5. **개인정보·외부 전송 없음**: 로그·보고서·결과 객체에 닉네임·OS 절대 경로·사용자 이름을 쓰지 않는다(D-011). 로그는 기기 밖으로 나가지 않는다 — 원격 크래시 리포트·텔레메트리 SDK 0(D-023, REQ-SAFE-902).
6. **도구·테스트 판정은 엔진 밖에서**: headless 도구는 마지막 표식 줄(`… RESULT: PASS|FAIL …`) + 외부 시간 제한으로 판정하고, 테스트는 Logger 오류 수를 판정에 넣는다(ADR-0002 V1~V7). 훅 실행 전후 오류 수 비교로 런타임 오류를 잡는다(ADR-0006 S-9).

## 근거

- 반환값은 GDScript에서 유일하게 확실한 오류 전달 수단이고, 테스트가 "어떤 코드로 실패했는가"를 비교할 수 있다.
- 4분류로 나누면 아이 실패(정상)·콘텐츠 격리·환경 복구·버그 보고가 서로 다른 화면·문장으로 간다 — 아이가 개발 오류 문장을 볼 일이 없다.
- 로컬 로그만 두면 개인정보 위험과 네트워크 의존이 없다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| `push_error`·`assert`로 오류 알림 | 흐름이 멈추지 않고 headless에서 exit 0 — 놓친다. 릴리스에서 `assert`는 사라진다 |
| 오류 코드 없이 문장만 | 테스트·번역·분류가 불가능 |
| 원격 크래시 리포트(Sentry 등) | 외부 서비스·개인정보·네트워크 — D-023 위반 |
| 아이 프로그램 실패도 "오류"로 처리 | 실패 압박 완화(D-026)·학습 흐름과 어긋난다 |

## 결과

- 장점: 오류 경로를 테스트로 고정, 아이·보호자·개발자 문장이 분리, 개인정보 0.
- 단점: 모든 호출자가 `Result`를 확인해야 한다(리뷰 체크리스트 항목). 코드 상수(`code`) 목록 관리 비용.
- 후속 작업: Phase 1 — `BokoError`·`Result`·`BokoLog`·`EngineErrorCapture`·싱크 3종, 로그 개인정보 검사(닉네임·절대 경로 패턴 0 — TEST_PLAN 케이스 요청), `boot_error` 화면 경로(GameManager T2).

## 관련 REQ·문서

- REQ-SAFE-001·901·902·905, REQ-EXEC-016·017, REQ-MOD-022·046, REQ-SAVE-902, REQ-PROC-164(오류·예외 상황 검증)
- ARCHITECTURE §5.1·§5.10·§5.14.0·§8, ADR-0002, ADR-0006, ADR-0009, DATA_MODEL §10.6·§13

## 개정 이력

- 개정(2026-11-29, 수정 라운드 2 — 결정 유지·보충, ARCH_REVIEW AR3-021): 결정 1·4의 "`push_error`는 BokoLog ERROR 싱크에서만"과 ADR-0002 결정 1의 GdUnit4 `report/godot/push_error=true`(push_error = 테스트 실패)가 부딪혀, 저장 실패·모듈 격리 같은 **정상적인 오류 경로**를 시험하는 통합 테스트가 실제 싱크(`ConsoleLogSink`)로 조립되면 실패했다. 결정: **테스트 중에는 BokoLog ERROR 싱크가 `push_error` 대신 기록 전용 경로를 쓴다** — `AppConfig.profile = &"test"`의 조립(`TestServices.build()`)은 `MemoryLogSink`만 붙이고, 테스트는 의도된 오류를 `MemoryLogSink` 기록(수준·범주·코드)으로 **단언**한다. 의도하지 않은 엔진 오류(스크립트 오류, `push_error`를 직접 부른 코드)는 계속 GdUnit4가 실패로 잡는다. 그 밖 프로필(release·debug·dev_scene·bench)은 그대로 `ConsoleLogSink`(ERROR → `push_error`) + `FileLogSink`. `FileLogSink`는 첫 기록 때 파일을 열고, 단일 인스턴스 잠금이 `held`면 만들지 않는다(ADR-0025 개정). 정본 ARCHITECTURE v0.5 §4.2·§8. 테스트 쪽(ADR-0002·TEST_PLAN §1.3)은 수정자 G2가 같은 기본안으로 맞춘다.
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·이름 변경, ARCH_REVIEW §7 AR3-205): 결정 4의 BoKo 로거 클래스 이름을 **`Logger` → `BokoLog`**(`core/application/common/boko_log.gd`)로 바꾼다. Godot 4.5+에는 네이티브 클래스 `Logger`(`OS.add_logger()`가 받는 기반 클래스)가 있어 `class_name Logger`는 `Parse Error: Class "Logger" hides a native class.`로 로드되지 않는다(V1-E6, G4 재확인 ARCHITECTURE G-17 — Godot 4.7.2). 엔진 오류 포착기는 네이티브 `Logger`를 상속한 **`EngineErrorCapture`**(`core/infrastructure/logging/`)로 이름을 정했다 — 두 이름 모두 엔진 클래스와 겹치지 않음을 확인했다. 결정 6·ADR-0006 S-9의 "Logger 오류 수"는 이 포착기가 센 엔진 오류 수(`BokoLog.engine_error_count()`)이고, BoKo 자신의 `ConsoleLogSink` `push_error`는 세지 않는다(같은 오류가 되돌아와 세어지면 검증기 격리 로그가 `CORE_VALIDATOR_FAULT`로 오판된다 — ARCHITECTURE v0.7 §5.10). 엔진 클래스 이름과 같은 `class_name`은 계층 검사 R-10 위반(ADR-0003 개정). 이 ADR 본문의 `Logger`(BoKo 클래스 뜻)는 `BokoLog`로 고쳤다.
