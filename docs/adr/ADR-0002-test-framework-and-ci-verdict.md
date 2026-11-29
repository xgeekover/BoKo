# ADR-0002: 테스트 프레임워크 GdUnit4 6.2.3 + "종료 코드만 믿지 않는" CI 통과 판정

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A1 기술 스파이크
- **근거 자료**: `docs/architecture/TECH_SPIKE_REPORT.md` §2·§3·§5·§9, `docs/architecture/spike/exit_codes/`, `spike/frameworks/`, `spike/ci/check_scripts.gd`

## 맥락

- 원문 §14: Unit·Integration·Module·Performance 테스트 작성, 가능한 것은 자동화, **실행하지 않고 통과했다고 보고 금지**. 원문 §13: 테스트 실패 시 다음 Phase 진행 금지.
- BRIEF D-010: 테스트 프레임워크·exit code 처리 방식은 스파이크 결과로 이 ADR에서 확정.
- 스파이크 실측(Godot 4.7.2, headless):
  - 진입 스크립트 파싱 오류, `push_error`, 호출된 함수의 런타임 오류, `--check-only` 의 파싱 오류 → **모두 exit 0**.
  - 진입 함수 안 런타임 오류·`assert(false)`, `--scene` 으로 연 씬의 스크립트 파싱 오류 → **프로세스가 끝나지 않음**(외부 타임아웃 필요).
  - `-d` 로컬 디버거 + stdin 없음 → `debug>` 프롬프트 뒤 크래시(exit 134).
  - 종료 코드가 믿을 만한 것은 스크립트가 직접 `quit(n)` 을 부른 경우뿐.
  - Godot 4.5+ `Logger`(`OS.add_logger`)로 push_error·push_warning·런타임 오류·`load()` 파싱 오류를 모두 가로챌 수 있음(실측 7건 포착).
  - `--import` 전에는 `class_name` 이 해석되지 않아 테스트 러너 자체가 로드되지 않음 → **GUT·GdUnit4 모두 exit 0으로 "아무것도 안 하고" 끝남**.
- 프레임워크 비교(실측, import 후):

| 시나리오 | GUT 9.7.1 | GdUnit4 6.2.3 (+`report/godot/push_error=true`) |
|---|---|---|
| 통과 | exit 0, XML | exit 0, XML |
| assert 실패 | exit 1 ✅ | exit 100 ✅ |
| 테스트 안 push_error | exit 1 ✅ | exit 100 ✅ (설정 없으면 exit 0 ❌) |
| 테스트 안 런타임 오류 | exit 1 ✅ | exit 100 ✅ (XML에는 `<error>`, 루트 `failures="0"`) |
| 테스트 파일 파싱 오류 | **exit 0, 그 파일을 조용히 건너뜀** ❌ | exit 105 ✅, XML 없음 |
| import 전 | exit 0 ❌ | exit 0 ❌ |
| 라이선스 / 크기 | MIT / 3.2 MB | MIT / 1.8 MB(import 후 `.uid` 포함 2.7 MB) |

## 결정

### 1. 테스트 프레임워크

- **GdUnit4 v6.2.3** (<https://github.com/godot-gdunit-labs/gdUnit4>, 태그 `v6.2.3`, MIT)를 `res://addons/gdUnit4/` 에 **저장소에 포함(vendoring)** 하고 버전을 고정한다. import 때 생기는 `.uid` 파일도 함께 커밋한다. `assets/THIRD_PARTY.md`(D-013) 대장에 기록한다.
- `project.godot` 에 반드시 넣는다:
  ```ini
  [gdunit4]
  report/godot/push_error=true
  ```
- 테스트 위치는 원문 §12의 `tests/unit|integration|module|performance/`. 테스트 파일은 `extends GdUnitTestSuite`, 함수 이름 `test_*`.

### 2. CI 실행 순서 (모든 단계에 외부 타임아웃)

```text
0) godot --version 이 "4.7.2.stable" 로 시작하는지 확인                         (ADR-0001)
1) godot --headless --path . --import                                         # 매번. .godot/ 캐시 재사용 금지(또는 재사용해도 이 단계는 항상 실행)
2) godot --headless --path . --script res://tools/ci/check_scripts.gd         # 모든 .gd 를 로드, Logger 오류 0건이어야 exit 0
3) godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd \
       --ignoreHeadlessMode -a res://tests -rd <빈 보고서 폴더>               # 표준 출력·오류를 로그 파일로 저장
4) 판정 스크립트(엔진 밖, shell/python)                                         # 아래 3절
```

- `-d`(로컬 디버거)·`--check-only` 를 CI 판정에 쓰지 않는다.
- `check_scripts.gd` 는 스파이크 사본(`docs/architecture/spike/ci/check_scripts.gd`)을 Phase 1에서 `tools/ci/` 로 옮겨 다듬는다.

### 3. 통과 판정 — 아래를 **모두** 만족해야 "통과"

| # | 검사 | 잡는 함정 |
|---|---|---|
| V1 | 각 단계가 타임아웃 안에 끝남(타임아웃 = 실패) | 진입 함수 런타임 오류·assert로 인한 무한 대기 |
| V2 | 단계 0·1·2·3의 종료 코드 = 0 | 일반 실패(100), 스크립트 오류(105), headless 거부(103) |
| V3 | 2단계 출력에 `CHECK files=N errors=0`, N ≥ 1 | 파싱 오류·경고=오류가 exit 0으로 묻히는 것, 러너가 아예 안 돈 것 |
| V4 | 보고서 폴더에 이번 실행이 만든 `results.xml` 이 **정확히 하나** 있음 | import 전 실행·러너 로드 실패(exit 0 + XML 없음) |
| V5 | XML 안 `<failure` 와 `<error` 요소 수 = 0 (루트 `failures` 속성만 보지 않는다) | GdUnit4는 런타임 오류를 `<error>` 로 쓰고 루트 `failures="0"` 으로 남김 |
| V6 | XML `testcase` 수 ≥ 저장소의 `func test_` 정의 수(정적 grep) | 테스트 파일이 조용히 빠지는 경우 |
| V7 | 3단계 로그에 `Parse Error:` · `Failed to load script` 가 없음 | 프레임워크가 못 본 로드 실패 |

- 의도적으로 오류를 내는 테스트(예: 검증기가 `push_error` 하는지 확인)는 GdUnit4의 오류 검증 단언으로 감싸 V7에 걸리지 않게 한다(정확한 API는 Phase 1에서 확인 — 미실측).
- 판정 결과(각 V 항목 통과 여부·테스트 수·소요 시간)를 Phase 보고서에 그대로 붙인다(원문 §14 "실제 실행 결과").

## 근거

- 스파이크가 만든 4가지 오류 시나리오(assert 실패·push_error·런타임 오류·테스트 파일 파싱 오류)를 설정 한 줄로 **모두 맞게 판정한 것은 GdUnit4뿐**이었다. GUT는 깨진 테스트 파일을 건너뛰고 "All tests passed!"·exit 0을 냈다.
- 두 프레임워크 모두 import 전에 exit 0으로 끝나는 등 **프레임워크만으로는 판정을 믿을 수 없다** → 엔진 밖 판정(V1~V7)이 필요하다. 이 판정은 프레임워크를 바꿔도 대부분 그대로 쓸 수 있다.
- GdUnit4는 MIT, 4.7·4.7.1을 공식 호환 표에 올렸고 4.7.2에서 실측 동작했다. 종료 코드가 의미별로 나뉘어(100/101/103/104/105) CI 로그 해석이 쉽다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| GUT 9.7.1 (`godot_4_7` 브랜치) | 4.7 전용 브랜치·push_error 기본 감지는 장점. 그러나 **파싱 오류가 있는 테스트 파일을 조용히 건너뛰고 exit 0** — 판정 신뢰성에서 뒤짐. V2~V7 판정과 함께라면 쓸 수 있으므로 **차선책**으로 남긴다 |
| 자체 최소 테스트 러너(Logger 기반) | 단언·목(mock)·씬 러너·보고서를 다시 만들어야 함. 유지 비용 |
| 두 프레임워크 병행 | 테스트 작성 규칙이 둘로 갈림. 이득 없음 |
| 종료 코드만으로 판정 | 실측으로 반증됨(위 맥락) |
| `--check-only` 로 문법 검사 | 파싱 오류에도 exit 0(실측) |
| 다른 프레임워크 | 이번 스파이크에서 조사하지 않음 |

## 결과

**좋은 점**
- "실패했는데 통과로 보고"되는 경로(무한 대기, exit 0 오류, 빠진 테스트 파일, import 누락)를 판정 단계에서 막는다.
- 판정 규칙이 엔진 밖에 있어 프레임워크 교체·버전 업에도 유지된다.

**나쁜 점·위험**
- GdUnit4 README 호환 표에 4.7.2가 명시되어 있지 않다(4.7·4.7.1만). 실측으로는 동작.
- headless에서는 GdUnit4가 InputEvent를 전달하지 못한다고 스스로 경고한다 → UI 입력 시뮬레이션 테스트는 창 모드(또는 가상 디스플레이) CI 작업으로 분리 필요(미실측).
- `report/godot/push_error=true` 를 빼먹으면 push_error가 통과로 처리된다 → V3 단계에서 `project.godot` 에 이 값이 있는지도 검사하길 권고.
- vendored 애드온은 저장소 크기 약 2.7 MB를 차지한다.

**후속 작업 (Phase 1)**
- `addons/gdUnit4` v6.2.3 추가 + `.uid` 커밋 + `assets/THIRD_PARTY.md` 기록.
- `tools/ci/check_scripts.gd`, 판정 스크립트(V1~V7), 로컬 실행 스크립트(`tools/development/run_tests.sh` 등) 작성.
- 첫 단위 테스트(ProgramModel 등)로 V1~V7이 실제로 실패를 잡는지 **의도적 실패 테스트로 자체 검증**(TEST_PLAN, B4).
- Godot 4.8 이전 시 GdUnit4 v7(master: 4.7·4.7.1·4.8.dev 호환) 재평가.

## 관련 REQ·문서

- 원문 §13(품질 게이트), §14(테스트), §16(실행하지 않고 통과 보고 금지)
- BRIEF D-005, D-010, D-021
- `docs/architecture/TECH_SPIKE_REPORT.md` §2, §3, §5, §9
- `docs/quality/TEST_PLAN.md`(B4 작성 예정)
- REQ ID: PRD 확정 후 테스트·품질 영역 ID를 연결(미정)

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): §2 3단계 GdUnit4 명령에 **`-c`(continue)를 반드시 붙인다** — B5 실측(TEST_PLAN B5-T1, BRIEF §8): 기본 fail-fast는 실패한 suite의 나머지 테스트를 실행하지 않는데 XML은 `skipped="0"`·루트 `tests` 속성을 그대로 둔다. 명령: `godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -c -a res://tests -rd <빈 보고서 폴더>`.
- 개정(2026-11-28): V6을 "**suite 파일마다** `<testcase>` **요소** 수 = 그 파일의 `func test_` 정의 수(전체 합도 같음), `tests` 속성은 쓰지 않는다"로 강화. 확장 판정 V8~V11·L1·T1·M1~M7·S1·R1~R5는 ADR-0021이 정본(이 ADR의 V1~V7은 그대로 유효).
- 개정(2026-11-28): "TEST_PLAN(B4 작성 예정)"·"TEST_PLAN, B4" → 품질 작업자는 **B5**(BRIEF §6), `docs/quality/TEST_PLAN.md` 작성 완료.
- 개정(2026-11-29, 수정 라운드 2 — **결정 유지, 로그 싱크와 `push_error=true`의 충돌 해소** · R3 AR3-021): 결정 1의 `report/godot/push_error=true`는 그대로 둔다(테스트 안 `push_error`·런타임 오류를 실패로 잡는 근거 — SELF-02·03). 그런데 ARCHITECTURE §8·ADR-0028은 `push_error`를 BokoLog ERROR 싱크에서 부르므로, 저장 실패·모듈 격리 같은 **정상 오류 경로**를 시험하는 통합 테스트가 실제 싱크로 조립되면 의도된 `logger.error()`가 테스트를 실패시킨다. 기본안(ADR-0028과 같음): **테스트 프로필(`AppConfig.profile = test`)에서는 BokoLog ERROR 싱크가 `push_error` 대신 기록 전용 경로(`MemoryLogSink`, 파일 검사 케이스는 `FileLogSink`)를 쓴다.** 의도된 오류는 테스트가 그 기록(수준·범주·코드)으로 단언하고, `after_test`에서 **단언으로 소비되지 않은 ERROR가 남으면 실패**한다 — 싱크를 바꿔서 예상 밖 오류를 놓치는 일이 없다(TEST_PLAN §1.3 DT-12, 판정기 자기 검증 SELF-13). 결정 3 "의도적 오류는 오류 검증 단언으로 감싼다"는 코드가 **직접** `push_error`를 부르는 경로에만 남는다(`assert_error(…).is_push_error(…)` — B5-T6 소스 확인, 실행은 Phase 1).
- 개정(2026-11-29, 좁은 재검증 V1 대응 — 결정 유지·표기만, ARCH_REVIEW §7 AR3-205): BoKo 로거 클래스 이름이 `Logger` → **`BokoLog`**로 바뀌었다(Godot 4.5+ 네이티브 `Logger`와 겹쳐 `class_name Logger`는 파싱 오류 — ADR-0028 개정). 위 개정 줄의 "Logger ERROR 싱크"(BoKo 클래스 뜻 2곳)를 `BokoLog`로 고쳤다. 결정·근거의 `Logger`(`OS.add_logger`가 받는 네이티브 클래스 — 실측 7건 포착·`check_scripts.gd`·자체 러너 후보)는 네이티브 뜻이라 그대로다.
