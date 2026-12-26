# BoKo TEST_PLAN — 테스트 전략 · CI 판정 · 품질 게이트 판정표 (v0.7.43, 모니터가 도중에 바뀐 게이트는 창 단계만 다시 잼(D-210). 앞 판 v0.7.42, 게이트가 시작할 때 시험 이름표를 먼저 봄(D-206) · 새 버전 목록 서명(ADR-0033); v0.7.41, 창 게이트에 모니터 여럿 선언(D-204); v0.7.40 AUTO-P8-01 ⑤ 오류 줄 — D-184; v0.7.39 AUTO-P8-02 = 네 섬 끝까지 — D-183; v0.7.38 시간 한도 다시 정함 · 출시 섬만 세는 규칙 — D-182; v0.7.37 P8 증거 검사 구멍 막음 · 시간 한도 확정 — D-171~D-173; v0.7.35 Phase 8 단계 0 — 릴리스 게이트 행 181~184 판정 · E 게이트 P8 최소판 · 판정 불가 기록 · 커밋 대조 · SD-T24 macOS 몫 · P8 첫 CI 변경 시간 한도 규칙 · MAN-P8 · 대리 점검 기록 이름)

| 항목 | 내용 |
|---|---|
| 목적 | 원문 §14 테스트 23항목과 §13 Phase 0~8 품질 게이트를 **실행 가능한 테스트 스위트·명령·판정 규칙·증거 형식**으로 확정한다. 원문 「실행하지 않은 테스트를 통과했다고 보고하지 않는다」(§16-7)·「Phase별 품질 게이트를 통과하기 전 다음 Phase로 이동하지 않는다」(§16-10)의 **판정 기준 문서**다 |
| 범위 | 테스트 피라미드·실행 모드·결정성 규칙, 원문 §14 전 항목 → 스위트 매핑, 다른 문서에 케이스가 없는 스위트의 케이스 목록, CI 파이프라인(로컬 스크립트), "있어야 할 테스트" 게이트, Phase 0~8 게이트 판정표, 수동 테스트·플레이테스트, 결함·회귀 관리. 성능 측정 방법론은 `PERFORMANCE_PLAN.md` |
| 작성 | B5 품질(QA) 설계자 · 2026-11-28 · 상태 **Proposed** · v0.4 수정 라운드 2-보충(G3, 2026-11-29 — R3 재검증 `ARCH_REVIEW.md` §6 AR3-101~104) · v0.5 좁은 재검증 대응(G4, 2026-11-29 — `ARCH_REVIEW.md` §7 V1 AR3-201~205) · v0.6 Phase 1 구현 중 정정(Queen) · v0.7 Phase 1 정본 동기화(P1-F(Queen 배정), 2026-11-29 — `docs/phase-reports/PHASE1_DOCSYNC.md`) · v0.7.1 Phase 1 수정 라운드 정본 반영(P1-H(Queen 배정), 2026-11-29 — 계획 ID·케이스 수 불변, `PHASE1_DOCSYNC.md` §4) · v0.7.2 Queen(Phase 2 단계 0) · v0.7.3 Phase 2 정본 동기화(P2-H(Queen 배정), 2026-12-05 — 계획 ID·케이스 수·판정 규칙 불변, `docs/phase-reports/PHASE2_DOCSYNC.md`) · v0.7.7 Phase 3 착수 계약(P3-S(Queen 배정), 2026-12-07 — Queen D-056 C-1·C-2·C-5·C-9·C-11·C-13·C-14·C-15, 계획 ID·케이스 수 불변) · v0.7.10 Phase 4 착수 계약(P4-S(Queen 배정), 2026-12-08 — Queen D-074 E-1·E-5·E-13·부록 B-2, 계획 ID·케이스 수 불변) · **v0.7.13 Phase 4 단계 6 정본 동기화**(P4-FD(Queen 배정), 2026-12-09 — Queen D-086: C6 타임아웃 실측 × 5 · 전체 시간 문장 · 판정기 `PENDING` 검사 · 견본 자리 기록, 계획 ID·케이스 수 불변, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`) · **v0.7.14 Phase 4 단계 6 마지막 정본 문구**(P4-FD(Queen 배정), 2026-12-09 — Queen D-088: 판정 **V12** · C0b 새 위반 3종 · AUTO-P4-01 검출기 ⑥, 계획 ID·케이스 수 불변) · **v0.7.17 Phase 5 착수 계약**(P5-S(Queen 배정), 2026-12-11 — Queen D-095 단계 0: 새 계획 ID **MT-165**(JSON Schema 내보내기) → 계획 ID 전체 656 → **657** · X11 표기 · G-1′·동결 · 견본 ID 분리 규칙 · `content_rules.json` 다음 월드 행 정책 · CT-T01 = 짧은 변 3 이상, 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`) · **v0.7.18**(2026-12-12, P5-T 단계 1a — §4.1 CU·PR 단계 · §4.2 CU1·PR1 · §4.5 견본 7, 계획 ID·합계 657 불변) · **v0.7.19**(2026-12-12, P5-I0 단계 1.5 — Queen D-098: §3.15 CT-T05 "새 블록" = 블록 수에 안 세는 숫자 칩 제외(GAME_DESIGN §5.1 원칙 1 그대로), 계획 ID·합계 657 불변) · **v0.7.20**(2026-12-12, P5-I 단계 3 — §3.15 CT-T07·T08 원형(W2~W4 행 · 견본 대체 루트 없음) · §5.7 Phase 4 변형 표의 원형 재실행 기록 · **새 계획 ID SCN-07**(W2~W4 처음부터 끝까지 — Queen Q-I-1) → 이 문서 241 → 242 · 전체 657 → **658** · `--phase 5` 필수 653 → **654**) · **v0.7.23**(2026-12-13, P6-S(Queen 배정) Phase 6 단계 0 — P6 기능 계획 ID 6개 RW-T19·T20 · IT-SL-13·14 · IT-LO-09 · ES-T15 → 이 문서 242 → **248** · 전체 658 → **664** · `--phase 5` 필수 654 그대로 · §8.4 결함 기록부 처음 만듦) · **v0.7.24**(2026-12-13, P6-ID(Queen 배정) Phase 6 단계 1.5 정본 동기화 — Queen D-114 Q-T-2: §4.1 창 모드 게이트 실행 조건(주 모니터 논리 크기 ≥ 2560×1440 · 배율 2 Retina 막음) · `--preflight` — 계획 ID 수 664 그대로, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · **v0.7.25**(2026-12-14, P6-ID2(Queen 배정) Phase 6 단계 6 정본 동기화 2 — Queen D-116 · D-119: IT-SL-13 제품 리그 · 시작 코인(CR-I0-11) · RW-T19 ④ 셈 범위 = 내놓는 네 섬(CR-I0-14) — 계획 ID 수 664 그대로, 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`) · **v0.7.26**(2026-12-18, P6-I1(Queen 배정) Phase 6 단계 6 통합 정본 줄 — Queen D-120: SD-T08 `stats.<키>` = 선택 키 · PS-T08 구현 = C4 대장 몫 · 모듈 대장 · PB-T02 표식 줄 · REQ-PROC-903 — 계획 ID 수 664 그대로) · **v0.7.27**(2026-12-19, Queen D-122 — Phase 6 단계 4 CI 시간 한도: C6 15000 · PR 16100 · SCN-06 2,200 · W1 3400 s — 계획 ID 수 664 그대로) · **v0.7.28**(2026-12-19, Queen D-124 · D-126 — Phase 7 착수: W1 3400 → 3500 s(창 게이트 둘째 표본) — 계획 ID 수 664 그대로) · **v0.7.29**(2026-12-19, P7-S(Queen 배정) Phase 7 단계 0 — Queen D-127 Q-PA7-3 · D-128: 새 계획 ID **LK-T11**(긴 반복 뒤 누수 정확 판정) → 이 문서 248 → **249** · 전체 664 → **665** · SCN-06 3회 꼴 · PT-05 CI 밖 · E 게이트 최소판 · REQ-TEST-026 계약 · 기준 기기 한 대(D-128) 판정 불가 행, 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`) · **v0.7.30 Phase 7 단계 1 정본 줄**(Queen, 2026-12-19 — P7-T C-T-1 · C-T-2 · P7-L 변경 요청 6 · Queen D-135 — 계획 ID · 합계 불변) · v0.7.31(P7-J2(Queen 배정), 2026-12-20 — D-139 · D-143: §5.6 E 게이트 P7 항목 `PT02` — 계획 ID · 합계 665 불변) · v0.7.32(P7-P(Queen 배정), 2026-12-21 — D-155: §6.2 · §6.3 · §6.4의 RD-LOW 2차 세션 · Windows soak · `compat` 약속에 "D-149/D-154로 하지 않음 — 영향" 표시 — 계획 ID · 합계 665 불변) · v0.7.33(P7-P, 2026-12-21 — Queen D-157 · 사용자 D-158: T2 변경 요청 — 게이트 모니터 단일 1920×1080 · `C4_paths` · PL1 · §5.6 PT02 `overall.verdict`) · v0.7.34(P7-T2(Queen 배정), 2026-12-21 — Queen D-160: §4.1 W2 행 · 창 게이트 줄 — 쓸 수 있는 화면에 안 들어가 창이 줄어든 W2 해상도 = 건너뜀(창 조건) · `PASS_WITH_SKIPS` · 판정 W2 warn — 계획 ID · 합계 665 불변) · **v0.7.35**(2026-12-22, P8-S(Queen 배정) Phase 8 단계 0 — Queen D-166 · 사용자 D-165 · D-167: §6.2 REQ-PROC-181~184 판정 기준 · §6.3 P8 판정 불가 행 · §6.4 P8 행 · §5.6 E 게이트 P8 최소판(판정 불가 기록 · 커밋 대조 — P7 SCN06-3RUN 포함, D-163 ⑤) · §3.3 SD-T24 문구(지금 OS 시험 + OS 표식 줄) · §4.1 P8 첫 CI 변경 시간 한도 규칙 · §7.1 판정 불가 기록 양식 · §7.2 MAN-P8 · AUTO-P8 · 스모크 기록 이름 — 계획 ID · 합계 665 불변, 반영표 `docs/phase-reports/PHASE8_NOTES_S.md`) |
| 관련 문서 | `docs/_shared/BRIEF.md`(D-001·D-005·D-010·D-021·D-028·D-031·D-032·D-034·D-037, §8 함정), `docs/_shared/ORIGINAL_SPEC.md` §13·§14·§16, `docs/PRD.md` §4.16 TEST·§4.17 PROC·§7·§8.2, `docs/architecture/ARCHITECTURE.md` §2.4·§4.5·§6·§7·§10, `docs/architecture/DATA_MODEL.md` §7.5·§7.7·§11·§12, `docs/architecture/TECH_SPIKE_REPORT.md`, `docs/coding-system/CODING_ENGINE.md` §13(단위 테스트 241), `docs/module-system/MODULE_SYSTEM.md` §9·§10.3·§12(모듈 테스트 162), `docs/_shared/review/ARCH_REVIEW.md`(R3 독립 검토 — 회귀 §3.17), `docs/_shared/review/FIX_ROUND_2.md`(QD-11~15), `docs/game-design/GAME_DESIGN.md` §7, `docs/game-design/UI_UX_SPEC.md` §11, ADR-0002, **ADR-0021**(CI·"있어야 할 테스트" 게이트), **ADR-0022**(성능 측정), **ADR-0023**(게이트 판정 값·판정 불가 처리), `docs/quality/PERFORMANCE_PLAN.md` |
| 관련 REQ ID (PRD §0.2) | **주 담당**: REQ-TEST 전부(원문 §14 23항목·자동화·디렉터리·해상도·저사양 + 901·902), REQ-PROC의 진행 규칙(원문 §13 머리·§15·§16·§18)·P0~P8 게이트 판정 방법·901~904, REQ-PLAT-902 — **개별 ID는 부록 A**(넓은 범위 표기는 인용으로 치지 않으므로 여기 다시 적지 않는다) / 공동: REQ-MOD-911(MS), REQ-PROC-124·172~174(PP), REQ-PERF-009·017(PP — CPU/GPU 모니터링 게이트 연결), REQ-UI-020·021·022, REQ-PLAY-016~020, REQ-SAFE-001·802. 개별 목록은 **부록 A REQ 추적표** |

> **이 문서의 약속.** 여기 적힌 테스트는 **계획**이다 — Phase 0에서는 게임 코드도 테스트 코드도 없다(REQ-PROC-030). 어떤 테스트도 "통과"로 적지 않았다. B5가 직접 실행한 것은 §0.1의 확인 실험뿐이다.

---

## 0. 이 문서를 쓰기 위해 확인한 사실

### 0.1 B5 실측 (Godot 4.7.2.stable.official.ed1daf0bf, macOS · Apple M4, 2026-11-28, 격리 HOME·외부 타임아웃)

| # | 확인 | 결과 | 반영 |
|---|---|---|---|
| B5-T1 | **GdUnit4 6.2.3 기본 동작은 fail-fast**: 실패 suite 1개(`test_a1_fails` → `test_a2_passes`) + 통과 suite 1개를 `-c` 없이 실행(`<scratchpad>/B5/p_gd/`) | 종료 코드 100. XML 루트 `tests="4"`, 실패 suite `tests="2"`인데 **`<testcase>` 요소는 3개** — 실패 뒤 `test_a2_passes`가 **실행되지 않았고** `skipped="0"`으로 남음. `-c`(continue)를 주면 `<testcase>` 4개 | CI는 **반드시 `-c`** 로 실행. testcase 수는 **`tests` 속성이 아니라 `<testcase>` 요소를 센다**(V6 강화, §4.4) |
| B5-T2 | GdUnit4 XML 구조(같은 실행) | `<testsuite … timestamp="2026-11-28T04:43:55" …>` — **UTC** 시각(한국 시각 13:43에 실행). 루트에 `skipped`·`flaky` 속성. suite 실행 순서는 파일 이름 순이 아니었다(`test_b_pass`가 먼저) | 신선도 검사에 `timestamp` 사용(V9), 테스트는 순서에 기대지 않는다 |
| B5-T3 | GdUnit4 로그 요약 줄 | `Overall Summary: 3 test cases | 0 errors | 1 failures | 0 flaky | 0 skipped | 0 orphans |` (ANSI 색 코드 포함) | **고아 노드(orphans) 0** 을 판정에 넣는다(V11) |
| B5-T4 | GdUnit4 소스(`addons/gdUnit4/src/core/GdUnitSettings.gd`, A1 스크래치 사본) | `test/flaky_check_enable` 기본 **false**, `flaky_max_retries` 3 | 재시도는 실패를 숨긴다 → **꺼진 채로 고정**(PS-T03에 포함) |
| B5-T5 | GdUnit4 CLI 옵션(`GdUnitTestCIRunner.gd`) | `-a`(추가), `-i <suite|suite:test>`(제외), `-c`(계속), `-conf`, `-rd`, `-rc`(보고서 개수), `--ignoreHeadlessMode` | 창 모드 전용 suite 제외는 `-i` 또는 폴더별 `-a` |
| B5-T6 | GdUnit4 API 존재(소스) | `assert_error(Callable).is_push_error(…)`·`is_runtime_error(…)`, 씬 러너 `simulate_frames(frames, delta_milli)`·`set_time_factor()`, `await_millis()` | 의도적 오류 단언(ADR-0002의 "미확인" 해소 — 소스 확인, **실행은 Phase 1**), 씬 테스트의 프레임 진행 |
| B5-E1~E7 | 성능 측정 관련(headless 렌더 모니터 0, `OBJECT_ORPHAN_NODE_COUNT` 등 존재, `ResourceLoader.has_cached`, 시작 시간 엔진 시계 vs 바깥 시계·냉/온) | PERFORMANCE_PLAN §0.1 | 누수 테스트(§3.9)·창 모드 분리(§1.2) |

### 0.2 다른 문서에서 가져온 사실

- headless 종료 코드 함정(파싱 오류·`push_error`·호출 함수 런타임 오류 = exit 0, 진입 함수 런타임 오류·`assert(false)`·`--scene` 파싱 오류 = **끝나지 않음**), `--import` 전 `class_name` 미해석, `-d` 금지 — TECH_SPIKE_REPORT §2·§3, ADR-0002.
- 판정 V1~V7(타임아웃·종료 코드·`CHECK files=N errors=0`·새 `results.xml` 1개·`<failure>`/`<error>` 0·testcase 수 ≥ `func test_` 수·로그 금지 문자열) — ADR-0002 §3.
- GdUnit4 테스트 파일 파싱 오류 = exit 105·XML 없음, `report/godot/push_error=true` 필요 — TECH_SPIKE §5.2.
- 계층 검사 `layer_check.gd` R-1~R-19(v0.5 — 수정 라운드 2, QD-11·QD-15: R-1 상대 경로·`uid://` 풀기, R-3 `/root` 접근 보강, R-4 domain·application 허용 목록, R-16 `OS.`·`DisplayServer.` 접두 전부, **R-18 트리 일시정지 쓰기는 Main 하나**, **R-19 presentation 흐름·저장 쓰기 호출 금지**, App → CompositionRoot 예외 1건 / v0.3: R-14 편집기 → 실행 엔진 참조 금지, R-15 모듈 처리 코드의 `Expression`·`str_to_var` 등 금지 / v0.4: R-16 OS 질의는 platform 폴더 안에서만·presentation `change_scene_to_*` 금지, R-17 대역 접두 클래스는 `tests/support/`에만 / **v0.7(좁은 재검증 V1)**: R-10 `hides-native`(엔진 클래스 이름과 같은 `class_name` — 네이티브 `Logger` 때문에 BoKo 로거 = `BokoLog`), 알고리즘 4 판정 재료 = 엔진 출력 `get_dependencies()`·`path` 칸 `uid://` 풀기·접두 밖 대상 기본 거부(`target-unknown`), 알고리즘 2 Core 자산 복사 uid 겹침), 표식 줄 `LAYER_CHECK RESULT:`, 120 s 제한 — ARCHITECTURE §2.4.
- `InstantPresenter`·`VirtualClock`은 **제품 코드**(application, `core/application/coding/`) — HeadlessRunner·모듈 검증 CLI·StageSolutionChecker가 쓴다. `RawDirModuleSource`는 tools 전용 제품 도구(`tools/module_validator/`) — ARCHITECTURE v0.3 §3.2·§3.3·§4.5·§10.1. Mock(테스트 전용 구현)과의 구분은 §1.4.
- 모듈 검증 CLI 표식 줄 `MODULE_VALIDATOR RESULT:`·판정 M1~M7·외부 타임아웃 300 s — MODULE_SYSTEM §9.
- CODING_ENGINE §13 단위 테스트 **241개**(REG 14·PM 26·PV 40·VM 45·CD 11·SIM 54·EC 39·DBG 10·INST 2 — 수정 라운드 1에 v0.1의 216에서 VM-T42~T44·SIM-T43~T51·EC-T33·T34·DBG-T10 15개 추가: 전역 틱·구름 발판·`tick + 1` 감지·`vanish` 낙하·`tick mod L` 열쇠 / 수정 라운드 2에 VM-T45·CD-T11·SIM-T52~T54·EC-T35~T39 10개 추가: R3 회귀 — 열쇠 완전성·완료 `(g, seq)`·일시정지 중 감시·ENDING 결과 확정·명목 시간), MODULE_SYSTEM §12.3 모듈 테스트 **164케이스**(A 9·B 28·C 9·D 8·E 8·F 10·G 20·G′ 16·H 10·I 11·J 8·K 10·L 9·M 8 — 수정 라운드 2에 G′ MT-180~190: 씬의 실행 가능한 데이터·CI 사전 검사·S-4 문법, R3-E1 재현 = MT-180 / 수정 라운드 2-보충에 G′ MT-191~194: `ext_resource` uid 우선·재귀 검사·가져온 모델·모듈 폴더 복사, R3-E5 재현 = MT-191 / 좁은 재검증 V1에 G′ MT-195: `ext_resource` 글자 변형 — 판정 재료 = 엔진 출력, V1-E1 재현 / Phase 5 착수 계약(v0.7.17)에 M MT-165: JSON Schema 내보내기 — OD-27 (c)), UI_UX_SPEC §11 자동 검사 UX-A01~A11·휴리스틱 UX-H01~H14.
- 스테이지 수 v1 기본안 44(W1 12·W2 10·W3 10·W4 12) — GAME_DESIGN §6.

---

## 1. 테스트 전략 총괄

### 1.1 테스트 피라미드

```text
                 ┌──────────────┐  L5 수동 · 시연 · 플레이테스트 (체크리스트 MAN-*, UX-H*, 어린이 세션 — 동의 시)
                 │   수동        │     Phase 게이트마다, 사람 1~3명
               ┌─┴──────────────┴─┐  L4 시나리오 / E2E (SCN-*, 스테이지 풀이 가능성 44, 자동 플레이 W1 처음~끝)
               │  시나리오·E2E      │     headless(HeadlessRunner) + 창 모드(GUI 대본)
            ┌──┴──────────────────┴──┐  L3 씬 통합 (IT-CE·IT-LO·LK·ES, UX-A*) — 실제 씬 트리
            │   씬 통합                │     headless 가능 부분 + 창 모드(입력·스크린샷)
         ┌──┴────────────────────────┴──┐  L2 application 통합 (IT-SM·IT-MR·IT-SL, MT 대부분, EC) — 서비스 + 가짜 포트
         │   application 통합             │     headless
     ┌───┴──────────────────────────────┴───┐  L1 domain 단위 (REG·PM·PV·VM·CD·SIM·DBG·SC·ST·RW·SD 일부, MT 단위)
     │   domain 단위 — 가장 많고 가장 빠름        │     headless, Node 없음, 수 ms
 ┌───┴──────────────────────────────────────┴───┐  L0 정적 검사 (check_scripts, layer_check, i18n_check,
 │   정적 검사 — 코드를 실행하지 않고 규칙 확인        │     scene_perf_check, asset_check, PS-T*, gdlint)
 └──────────────────────────────────────────────┘
```

| 층 | 무엇을 | 위치 | 실행 모드 | 빈도 | 계획 개수(이 문서 기준) |
|---|---|---|---|---|---|
| L0 정적 | 스크립트 전수 로드, 계층·금지 식별자, 하드코딩 문장, 후처리·그림자·폴리곤·텍스처, 프로젝트 설정 | `tools/ci/`, `tools/development/`, `tests/unit/tools/` | headless | 매 실행 | 도구 7(+ `check_brand.sh` · `pre_import_check.py`) + PS 15 + LC 29 + PB 10 |
| L1 domain 단위 | 순수 규칙(프로그램 모델·검증·VM·보드·평가·별점·보상·저장 모델·마이그레이션·스키마·semver) | `tests/unit/<core 구조>` | headless | 매 실행 | CE 239(+INST 2) + SC 18 + ST 10 + RW 18 + SD 11 + MT 단위 일부 |
| L2 application 통합 | 서비스 + 가짜 포트(`tests/support/`) 또는 제품 대체 구현(`InstantPresenter`·`VirtualClock` — §1.4), 모듈 검증기를 고정 견본으로 | `tests/unit/application/…`, `tests/integration/`, `tests/module/` | headless | 매 실행 | SD 16(application 10 + 실제 파일 6) + IT-SM 11 + IT-MR 5 + IT-SL 12 + MT 대부분 + CT 8 + LG 2 |
| L3 씬 통합 | 실제 씬 트리: 리그 동기화, 언어 전환 화면 갱신, 전환 누수, 실행 중 상태 변경, UI 기하 검사 | `tests/integration/`, `tests/ui/` | **headless 가능 부분은 headless**, 입력 흉내·스크린샷·렌더는 **창 모드** | 매 실행(headless) / Phase 게이트·UI 변경 시(창) | IT-CE 15 + IT-LO 8 + LK 10 + ES 14 + UX-A 11 |
| L4 시나리오 | 모든 스테이지 기준 해답(44), W1 처음부터 끝까지 자동 플레이, GUI 대본 | `tests/module/test_reference_solutions.gd`, `tests/scenario/` | headless + 창 | 매 실행(headless) / 게이트(창) | SOLVE 44 + SCN 6 |
| L5 수동 | 시연·자유 이동 10분·전체 흐름·플랫폼 체크리스트·휴리스틱·플레이테스트 | `docs/quality/checklists/`(양식), 기록은 `docs/phase-reports/evidence/` | 사람 | Phase 게이트 | MAN 체크리스트 §7 |
| (성능) | PT-01~06·PT-AB, BENCH-00~10 | `tests/performance/` | 창 모드·기준 기기 | P2·P3·P7·P8 | PERFORMANCE_PLAN §7·§8 (PT-06 = CPU/GPU 사용량 — PERFORMANCE_PLAN §1.3) |

- `tests/scenario/`와 `tests/ui/`는 원문 §12의 4개 폴더(REQ-TEST-025)에 **더하는** 폴더다(UI_UX_SPEC §11.2가 `tests/ui/`를 제안). ARCHITECTURE v0.3 §10.1 트리에 **반영됨**(AP-TP-1).
- 비율 원칙: 새 규칙은 **가장 낮은 층**에서 먼저 검증한다(예: 별점 경계는 L1 ST, 보상 화면 표시는 L3). 위층 테스트는 "연결"만 확인하고 아래층 케이스를 반복하지 않는다.

### 1.2 headless와 창 모드 — 무엇을 어디서 돌리나

| 판단 기준 | headless(`--headless`, 표시 드라이버 dummy) | 창 모드(실제 디스플레이) |
|---|---|---|
| 렌더링 | **그리지 않는다** — 렌더 모니터 0, 비디오 어댑터 이름 빈 문자열(B5-E1) | 그린다 |
| 입력 | GdUnit4가 headless에서 InputEvent 전달을 못 한다고 스스로 경고(ADR-0002 위험 항목) | 씬 러너 입력 흉내 가능(Phase 1 확인) |
| 쓰는 곳 | L0·L1·L2 전부, L3 중 트리·노드 수·시그널·트윈 진행(시간은 `simulate_frames`)·Control 사각형 계산(UI_UX U-UX-12 — Phase 1 확인), L4 HeadlessRunner | 입력 흉내(드래그·탭), 스크린샷 비교(UX-A03 그림·기준 그림 48장), 입력 지연(UX-A09), 성능(PT·BENCH), GUI 대본 시나리오 |
| 실행 장소 | 개발 머신 CI 스크립트(매 실행) | 개발 머신 macOS 창 모드 작업 `tools/ci/run_windowed.sh`(Phase 게이트·UI 변경 시), 기준 기기(성능), 각 OS 기기(P8) |

### 1.3 결정성 규칙 (같은 입력 → 같은 결과, 순서·시각과 무관)

| # | 규칙 | 근거 |
|---|---|---|
| DT-1 | domain은 시계·난수·파일·`Engine`을 쓰지 않는다 — 계층 검사가 강제 | ARCHITECTURE §2.3, CODING_ENGINE DET-1 |
| DT-2 | 시간이 필요한 application·씬 테스트는 **`FakeClock`**(`ClockPort` 대역, `advance(ms)`)으로. 테스트 안에서 `Time.*`·실제 타이머(`create_timer`)로 기다리지 않는다. 씬 테스트의 프레임 진행은 GdUnit4 씬 러너 `simulate_frames(n, delta_ms)`(B5-T6, Phase 1에 실제 동작 확인) | ARCHITECTURE §4.5 |
| DT-3 | 표현 대기는 `InstantPresenter`(동기 완료 — **제품 코드**, `core/application/coding/`, §1.4) 또는 `RecordingPresenter`(수동 완료 — **테스트 전용**, §1.4 (나)). 시간 진행은 `FakeClock`(대역) 또는 `VirtualClock`(제품 — HeadlessRunner 경로). 실제 표현을 쓰는 씬 테스트(IT-CE)는 실행 속도 3.0 + 프레임 시뮬레이션 | CODING_ENGINE §13.0, ARCHITECTURE §4.5 |
| DT-4 | presentation의 난수(입자·대기 동작 변형)는 **`AppConfig.random_seed`** 로 시드한 `RandomNumberGenerator` 하나에서만 뽑는다. 테스트·벤치·스크린샷은 고정 시드(`20261128`) | ARCHITECTURE v0.3 §4.2 `random_seed`(AP-TP-2 반영됨) |
| DT-5 | 저장·설정·로그는 테스트 전용 루트(`AppConfig.save_root = "user://test/<suite>/"`)에, 테스트 전후 비움. CI는 격리 HOME(스파이크 `tools/g` 방식)으로 돌려 **진짜 사용자 저장을 절대 건드리지 않는다** | ARCHITECTURE §4.2 AppConfig |
| DT-6 | 로케일: 테스트 시작 시 `ko`로 고정, 언어 테스트가 바꾼 뒤 되돌림. TranslationServer에 등록한 테스트 카탈로그는 `after_test`에서 제거 | ARCHITECTURE §5.7 |
| DT-7 | `static var` 금지(core — R-13)·테스트 대역에도 금지. 각 테스트는 새 인스턴스 | TECH_SPIKE §8.1 |
| DT-8 | 테스트는 실행 순서에 기대지 않는다 — GdUnit4는 suite 순서를 파일 이름 순으로 보장하지 않았다(B5-T2) | B5-T2 |
| DT-9 | 결정성 자체를 시험한다: VM-T38·SIM-T40(100회 동일), MT-119(풀이 비결정 감지), SC-T16·RW-T17(평가·보상 순수) | CODING_ENGINE §13 |
| DT-10 | 스크린샷: `reduce_motion=true`, 애니메이션 시간 0, 카메라 고정, 보코 idle 정지 프레임(UI_UX_SPEC §11.2) | UI_UX_SPEC |
| DT-11 | **재시도 없음**: GdUnit4 `flaky_check_enable=false`(B5-T4). 가끔 실패하는 테스트는 결함으로 기록(§8.4) | 원문 §16-7 |
| DT-12 | **테스트 프로필의 로그 싱크 = 기록 전용**(수정 라운드 2 — R3 AR3-021, ADR-0002 개정·ADR-0028과 같은 기본안): `AppConfig.profile = test`로 조립한 서비스(`TestServices`·통합·시나리오 테스트)의 BokoLog(ARCHITECTURE v0.7 §5.10 — 옛 이름 `Logger`, AR3-205)는 **`push_error`를 부르는 싱크(`ConsoleLogSink`의 ERROR 경로)를 쓰지 않고** 기록 전용 `MemoryLogSink`(+ 파일 검사가 필요한 케이스만 `FileLogSink` — 파일에만 씀, LG-T01)로 ERROR를 받는다. 이유: GdUnit4 `report/godot/push_error=true`(PS-T03·V3 — 끄지 않는다)는 `push_error`를 테스트 실패로 본다 → 저장 실패·모듈 격리 같은 **정상 오류 경로** 테스트가 실제 싱크로 조립되면 의도된 `logger.error()`가 테스트를 깨뜨린다. 대신 ① 의도된 오류는 테스트가 `MemoryLogSink` 기록(수준·범주·코드)으로 **단언**해 "소비"한다(예: SD-T17 `save` ERROR 1건) ② `after_test`에서 **소비되지 않은 ERROR가 남으면 실패**(예상 밖 오류를 놓치지 않음 — SELF-13이 확인) ③ Godot 자체 오류(런타임 오류·코드가 직접 부른 `push_error`)는 지금처럼 GdUnit4가 실패로 잡는다(SELF-02·03) ④ 일부러 `push_error`를 내는 경로를 시험할 때만 `assert_error(…).is_push_error(…)`로 감싼다(B5-T6) ⑤ **실측(v0.7.3 — Phase 2 P2-A N-A07·P2-C N-C17)**: 이 설정에서는 `push_warning`도 "Godot Runtime Error"로 테스트를 실패시키고, 엔진이 찍는 `ERROR:` 줄(예: `JSON.parse_string` 실패·깨진 PNG 디코드)도 테스트 오류로 센다 → 제품 코드의 경고는 주입된 `BokoLog`로만 하고(리그·팩토리·검사기), 실패가 정상 경로인 해석은 오류 줄을 남기지 않는 API(`JSON.new().parse()`·머리 확인 뒤 디코드)를 쓴다 | ADR-0002 개정(2026-11-29), ADR-0028, ARCHITECTURE §4.2·§8 |

### 1.4 테스트 대역(Mock) · 제품 대체 구현 · 실제 구분 (원문 §16-6, REQ-PROC-026)

테스트가 쓰는 "실물이 아닌 구현"은 **두 범주**로 나눈다(수정 라운드 1, Queen QD-1 — ARCHITECTURE v0.3 §3.2·§4.5가 정본). 두 범주를 섞으면 계층 검사(R-2·R-10)와 보고 규칙이 서로 모순된다(R2-003).

| 범주 | 무엇 | 어디 | 누가 쓰나 | Mock인가 |
|---|---|---|---|---|
| **(가) 제품 대체 구현** | `InstantPresenter`(`CommandPresenterPort` — `present()` 안에서 바로 완료 신호) · `VirtualClock`(`ClockPort` — OS 시간 없이 `advance(16)`) | `core/application/coding/instant_presenter.gd`·`virtual_clock.gd` (application) | HeadlessRunner(제품) → 모듈 검증 CLI·StageSolutionChecker·기준 해답 검증(D-021), 그리고 테스트 | **아니다** — 제품의 headless 실행 경로다. 테스트가 그대로 써도 "대역 통과"가 아니라 "headless 제품 경로 통과" |
| (가) 제품 도구 | `RawDirModuleSource`(원본 모듈 트리 나열) | `tools/module_validator/` (tools) | 모듈 검증 CLI(제품 도구) — 테스트는 CLI를 하위 프로세스로 돌리거나(MT-160~164) 직접 참조한다(`tests` 계층은 모든 계층 참조 허용). **v0.7.13 기록(Queen D-076 Q-S8)**: 시험 도우미 `tests/support/raw_dir_module_source.gd`(class_name 없음 — 같은 이름 두 번 금지 R-10, preload)는 v0.7.14(Queen D-087·D-088 — P4-FT)부터 이 도구를 상속한 **몸통 0줄 래퍼**다(하나로 합침). 나열은 숨김·옆 파일을 포함한 원시 나열(`ResModuleSource.raw_collect` — RA-09 시험 공백이 다시 생기지 않게, P4-FS CR-FS2) | 아니다 |
| **(나) 테스트 대역** | `FakeClock`, `InMemorySaveStorage`, `InMemoryModuleSource`, `ModuleFixturePatcher`, `FakeModuleProbe`, `FakeTranslation`, `FakePlatform`, `FakeAssetLoader`, `RecordingPresenter`, `ScriptedWorld`, `ProgramBuilder`, `BoardFixtures`, `MemoryLogSink`, `TestServices` + 이 문서가 더하는 **`RecordingRig`**(CharacterRig 대역 — `play_state` 호출 기록, IT-CE. v0.7.8 Queen D-057 CR-16: `RecordingRig extends FakeRig`. P3 대역 API 정본 = CODING_ENGINE v0.4.1 §13.0), **`ScenarioDriver`**(GUI 대본·자동 플레이, L4), **`FakePerfSource`**(성능 모니터 값 고정 — PB-T08, 제안) | **`tests/support/`에만** (ARCHITECTURE §4.5·CODING_ENGINE §13.0·MODULE_SYSTEM §12.2) | 테스트만 | **그렇다** — 보고서에 대역 이름을 함께 쓴다 |

- **같은 `class_name`을 두 번 정의하지 않는다**: (가)의 클래스를 테스트 폴더에 사본·같은 이름으로 다시 만들지 않는다(예: 테스트 폴더의 `instant_presenter.gd`에 `class_name InstantPresenter` 금지). 테스트에 "즉시 완료 + 기록"이 필요하면 다른 이름의 테스트 전용 구현(`RecordingPresenter` 또는 새 `Fake*`)을 쓴다. 중복은 계층 검사 **R-10**(`class_name` 중복)이 실패로 잡고, 그 견본이 LC-T10이다(§3.11).
- **대역 이름 규칙**(ARCHITECTURE v0.4 §4.5 한 줄 규칙): (나)의 대역은 `Fake*`·`InMemory*`·`Recording*`·`Scripted*` 접두어 — 이 접두의 `class_name`이 `tests/support/` 밖에 있으면 계층 검사 **R-17** 위반(LC-T19). 조립 도우미 `TestServices`·`ProgramBuilder`·`BoardFixtures`·`ModuleFixturePatcher`·`ScenarioDriver`도 `tests/support/`에만 둔다(R-17 대상은 아니지만 R-2로 제품 코드가 참조할 수 없다). `Instant*`·`Virtual*`·`Raw*`는 제품 이름이므로 **대역 접두어로 쓰지 않는다**. 게임 코드(`core/`·`presentation/`)가 (나)를 참조하면 계층 검사 위반 — 판정은 이름이 아니라 **정의 위치**로 한다(R-2: `tests` 계층 클래스는 어떤 계층의 `allow`에도 없음, ARCHITECTURE §2.4). 반대로 application의 HeadlessRunner가 (가)를 참조하는 것은 같은 계층이라 정상이다.
- **보고 규칙**: 보고서의 "통과"는 언제나 **어떤 구현으로** 통과했는지와 함께 쓴다.
  - 대역 통과: "IT-SM-04 통과 — InMemorySaveStorage(대역)".
  - headless 제품 경로 통과: "SOLVE:adventure_island.s03 통과 — HeadlessRunner(InstantPresenter·VirtualClock, 제품 코드)". 기준 해답 검증(TP-SOLVE·MT-120·C5 F3)은 **실제 판정 경로의 통과**이며 대역 통과가 아니다 — 같은 ExecutionController·VM·CommandDispatcher·BoardSimulation을 쓰기 때문이다(ARCHITECTURE §3.2).
  - 창 모드 실제 표현 통과: "IT-CE-01 통과 — PuzzleStage·BoardPresenterAdapter·ProceduralBokoRig(실물)". 3D 표현이 시뮬레이션과 맞는지는 headless 제품 경로 통과로 대신하지 않는다(IT-CE·SCN이 따로 맡는다).
  - 실제 파일 I/O 검증은 SD-T21~T24·IT-SL가 따로 맡는다.

---

## 2. 원문 §14 전 항목 → 테스트 스위트 매핑

### 2.1 원문 §14 23항목 (Unit 7 · Integration 5 · Module 6 · Performance 5)

"Phase" = 구현 Phase / 게이트 Phase(PRD §8.3 배정). 계획 ID를 **재정의하지 않고** 출처 문서의 ID 범위를 인용한다.

| # | 원문 항목 | REQ | 스위트 파일 | 위치 | 케이스 ID | 개수 | 출처 | 모드 | Phase |
|---|---|---|---|---|---|---|---|---|---|
| U1 | Program Model | TEST-001 | `test_program_model.gd` | `tests/unit/coding/` | PM-T01~T26 | 26 | CODING_ENGINE §13.2 | headless | P3 / P3 |
| U2 | Program Validator | TEST-002 | `test_program_validator.gd` | `tests/unit/coding/` | PV-T01~T40 | 40 | CE §13.3 | headless | P3 / P3 |
| U3 | Interpreter | TEST-003 | `test_program_interpreter.gd` · `test_execution_controller.gd` · `test_execution_debugger.gd` | `tests/unit/coding/` | VM-T01~T45 · EC-T01~T39 · DBG-T01~T10 | 94 | CE §13.4·§13.7·§13.8 | headless | P3 / P3 |
| U4 | Command Dispatcher | TEST-004 | `test_command_dispatcher.gd` · `test_board_simulation.gd` | `tests/unit/coding/` · `tests/unit/board/` | CD-T01~T11 · SIM-T01~T54(구름 발판·틱: SIM-T43~T51 — `tick + 1` 감지 SIM-T47, 감지 ↔ 다음 이동 일치 SIM-T48 / 무한 반복 열쇠 완전성: SIM-T52~T54) | 65 | CE §13.5·§13.6 | headless | P3 / P3 |
| U5 | Stage Completion | TEST-005 | `test_stage_evaluator.gd` | `tests/unit/stage/` | **SC-T01~T18** | 18 | **이 문서 §3.1** (목표 상태 자체는 SIM-T37) | headless | P3 / P4 |
| U6 | Reward Calculation | TEST-006 | `test_star_rater.gd` · `test_reward_calculator.gd` | `tests/unit/stage/` · `tests/unit/progression/` | **ST-T01~T10 · RW-T01~T20** | 30 | **이 문서 §3.2** | headless | P4 / P4 |
| U7 | Save Data | TEST-007 | `test_save_data.gd` · `test_save_migrator.gd` · `test_save_manager.gd` · `test_file_save_storage.gd` | `tests/unit/save/` · `tests/unit/application/save/` · `tests/integration/save/` | **SD-T01~T29** | 29 | **이 문서 §3.3** | headless | P1 / P1 (SD-T24는 P8 Windows) |
| I1 | Coding Engine과 Character Controller 연동 | TEST-008 | `test_engine_rig_sync.gd` | `tests/integration/coding/` | **IT-CE-01~15** | 15 | **이 문서 §3.4** | headless(씬 트리·트윈, 렌더 없음) | P3 / P4 |
| I2 | Stage와 Mission 연동 | TEST-009 | `test_stage_mission_flow.gd` | `tests/integration/stage/` | **IT-SM-01~11** | 11 | **이 문서 §3.5** | headless | P4 / P4 |
| I3 | Module Registry 연동 | TEST-010 | `test_module_registry_flow.gd` | `tests/integration/module/` | **IT-MR-01~05** + 인용 MT-005·006·008·046·080·150·155·156 | 5 (+8) | **이 문서 §3.6** + MODULE_SYSTEM §12.1·§12.3 | headless | P4 / P4 |
| I4 | Save/Load 연동 | TEST-011 | `test_save_load_flow.gd` | `tests/integration/save/` | **IT-SL-01~12** | 12 | **이 문서 §3.7** | headless(+IT-SL-04 창) | P1 / P1 (07·08은 P6 — REQ-PROC-162, 09·10은 P4 — ENDING 중 종료, 11·12는 P1 — 단일 인스턴스) |
| I5 | Localization 연동 | TEST-012 | `test_localization_flow.gd` | `tests/integration/localization/` | **IT-LO-01~08** | 8 | **이 문서 §3.8** | headless(+IT-LO-06 창) | P1 / P1 (02는 P4 모듈 화면) |
| M1 | 정상 모듈 로딩 | TEST-013 | `test_module_loading.gd` | `tests/module/` | MT-001~009 (A) | 9 | MODULE_SYSTEM §12.3 A | headless | P4 / P4·P5 |
| M2 | 잘못된 Manifest | TEST-014 | `test_manifest_errors.gd`(패치 표 `manifest_cases.json`) | `tests/module/` | MT-010~037 (B, MT-011~021 = 11필드 누락) | 28 | MS §12.3 B | headless | P4 / P5 |
| M3 | 누락된 리소스 | TEST-015 | `test_missing_resources.gd` | `tests/module/` | MT-040~048 (C) | 9 | MS §12.3 C | headless | P4 / P5 |
| M4 | 중복 ID | TEST-016 | `test_duplicate_ids.gd` | `tests/module/` | MT-050~057 (D) | 8 | MS §12.3 D | headless | P4 / P5 |
| M5 | 버전 불일치 | TEST-017 | `test_version_mismatch.gd` · `tests/unit/domain/module/test_semver.gd`(MT-067) | `tests/module/` | MT-060~067 (E) | 8 | MS §12.3 E | headless | P1(SemVer)·P4 / P5 |
| M6 | 의존성 오류 | TEST-018 | `test_dependency_errors.gd` · `tests/unit/domain/module/test_dependency_resolver.gd` | `tests/module/` | MT-070~079 (F) | 10 | MS §12.3 F | headless | P4 / P5 |
| P1 | 월드 로딩 | TEST-019 | 벤치 BENCH-05 + 판정 `judge_perf.py` | `tests/performance/bench/` | PT-01 | 절차 1 | PERFORMANCE_PLAN §8 | 창 모드·기준 기기 | P4(첫 측정) / P7 |
| P2 | 스테이지 전환 | TEST-020 | BENCH-05·06 | 〃 | PT-02 | 절차 1 | PP §8 | 〃 | P4 / P7 |
| P3 | 메모리 사용량 | TEST-021 | BENCH-01~06 + OS 샘플러 | 〃 | PT-03 | 절차 1 | PP §8 | 〃 | P2 / P7 |
| P4 | 프레임 레이트 | TEST-022 | BENCH-01~04 | 〃 | PT-04 | 절차 1 | PP §8 | 〃 | P2 / P7 |
| P5 | 장시간 실행 | TEST-023 | BENCH-06 | 〃 | PT-05 | 절차 1 | PP §8 | 〃 | P7 / P7 |

**결과: 23항목 모두 스위트·위치·케이스 출처가 있다(누락 0).** Unit 7 = 298케이스(CE 225 + 이 문서 73 — 아래 보조 REG 14 제외), Integration 5 = 51(+ MT 인용 8), Module 6 = 72(MS A~F), Performance 5 = 절차 5(PT-01~05 — 원문 §14 밖 설계 측정 PT-06 CPU/GPU·PT-AB 퍼즐 3D 배치는 §2.2 X14·§6.2).

- 보조: **BlockRegistry REG-T01~T14**(14, CE §13.1 — 원문 P3 목표 「블록 데이터 모델」, Program Model·Validator가 쓰는 레지스트리)는 U1·U2와 같은 Phase로 돈다. **즉시 실행 INST-T01·T02**(2, 조건부 — D-018 사용자 확인 전 "보류", §5.2).

### 2.2 원문 4종 밖의 추가 스위트

| # | 스위트 | 근거 REQ | 파일·도구 | 케이스 | 개수 | 모드 | Phase |
|---|---|---|---|---|---|---|---|
| X1 | 계층 검사기 자기 검증 | REQ-ARCH-002~004·008, REQ-BLOCK-040, PROC-103 | `tests/unit/tools/test_layer_rules.gd` + C3 `check_layers.sh` | **LC-T01~T32**(§3.11 — R-1~R-19, LC-T20~T27 = v0.5 R-1 경로 풀기·R-3·R-4 허용 목록·App 예외·R-16 접두·R-18·R-19, LC-T28·T29 = v0.6 `ext_resource` uid 우선·`uid-duplicate`·R-7 실제 대상, LC-T30 = v0.7 R-10 `hides-native`, LC-T31 = v0.7 알고리즘 4 엔진 출력·`target-unknown`, LC-T32 = Core 자산 복사 uid 겹침) | 32 | headless | P1 |
| X2 | **모든 스테이지 풀이 가능성** | REQ-TEST-902, WORLD-903, D-021 | `tests/module/test_reference_solutions.gd`(WorldRegistry 열거 → 스테이지 1개 = 표식 줄 `SOLVE_CASE <stage_id> PASS\|FAIL` 1개, 시험 함수는 하나 — v0.7.12 Queen D-074 E-6) + C5 F3 + C7 대조 | MT-110~120(MS I) + 동적 `SOLVE_CASE <stage_id>` 줄 | 11 + **44**(v1 기본안 스테이지 수, 자동 증가) | headless | P4(W1) / P5(전체) |
| X3 | 로컬라이즈 키 완전성 | REQ-L10N-001~003·901·902, EXEC-016 | `tests/unit/localization/test_core_catalogs.gd` · `tools/development/i18n_check.gd` | **L10N-T01~T04**(§3.10) + MT-130~137(MS J) + DBG-T06 + UX-A07·A11 | 4 (+인용 11) | headless | P1(Core) / P4·P5(모듈) |
| X4 | 저장 마이그레이션(영구 회귀) | REQ-SAVE-009~011, DATA_MODEL M-6 | `test_save_migrator.gd` + `tests/fixtures/saves/v<N>/*.json` | SD-T09~T13·T16 | (SD에 포함) | headless | P1 · 상시 |
| X5 | 씬 전환 누수 | REQ-PROC-112·173, ARCH-013·024, PERF-005~008 | `tests/integration/scene/test_scene_transition_leaks.gd` | **LK-T01~T10**(§3.9) | 10 | headless | P1~P4 |
| X6 | 실행 안전 처리 | REQ-EXEC-022, PROC-135·164 | `tests/integration/coding/test_execution_safety.gd` | **ES-T01~T15**(§3.9 — ES-T10~T14 = R3 회귀 AR3-003·004 · ES-T15 = P6 쉬어 가기, 파일 `tests/integration/ui/test_break_reminder.gd`) + EC-T14·T15·T26·T27·T35~T37, CD-T04~T06·T11 | 14 | headless(+ES-T05 창) | P3 / P6 |
| X7 | 프로젝트 설정·정적 규칙 | PLAT-004~006·010·901, SAFE-901, PROC-903, TEST-025 | `tests/unit/tools/test_project_settings.gd` + C4 `check_brand.sh` | **PS-T01~T15**(§3.10 — T12 가칭 폐기 REQ-BRAND-002, T13 제품 이름·HiDPI, T14 InputMap = ADR-0026, T15 엔진 파일 로그 끔 — AR3-104) + **LG-T01·T02**(로그 개인정보 — ADR-0028) | 15 + 2 | headless | P1 |
| X8 | CI 판정기 자기 검증 | REQ-TEST-901, PROC-115 | `tests/fixtures/ci_selftest/` + `judge_ci.py --selftest` + `tools/ci/selftest_live.sh` | **SELF-01~14**(§3.12) | 14 | Python + 실제 실행 | P1 |
| X9 | 성능 정적 예산 · CPU/GPU 계측 형식 | REQ-PLAT-008, PERF-002~004·007·009 | 계획 `tests/unit/presentation/test_perf_budgets.gd` + `scene_perf_check.gd`·`asset_check.gd` — **실제 위치(v0.7.3)는 §3.13 머리** | **PB-T01~T10**(§3.13 — T08·T09 = CPU/GPU 지표가 결과 파일·성능 오버레이에 있는지, T10 = 퍼즐 SubViewport 픽셀 상한·갱신 정책 — AR3-017) | 10 | headless | P2(T05·T10은 P3) |
| X10 | UI 자동 검사 | REQ-UI-012·013·015·020·021·801·802·803·903, TEST-026 | v0.7.7(Queen D-056 C-2): headless `tests/integration/ui/`(C6) · 창 모드 UX-A03·A09만 `tests/ui/`(W1) + `tools/development/ui_check.gd` | **UX-A01~A11**(UI_UX_SPEC §11.2 — 인용, 재정의 안 함. 이름 = 그 표의 "이름" 열) | 11 | headless(사각형·글자 수) + 창(그림·입력 지연). UX-A03 조합(C-11): P3·P4 = P4 부분집합(종횡비마다 해상도 2 + 1280×720) × 배율 3 × 언어 3 × 글자 크기 2, 전체 행렬은 P7 | P3 / P4 |
| X11 | 모듈 보안·JSON 엄격성·스테이지 구조·격리·CLI | REQ-MOD-012·036~048·901~905 | `tests/module/test_security.gd`·`test_json_strict.gd`·`test_stage_structure.gd`·`test_isolation_report.gd`·`tests/unit/tools/test_module_cli.gd` | MT-080~099(G) · MT-180~195(G′ — 씬의 실행 가능한 데이터·CI 사전 검사·S-4 문법·uid 우선·재귀·가져온 모델·글자 변형) · MT-100~109(H) · MT-140~149(K) · MT-150~158(L) · MT-160~165·170·171(M — 계획 ID는 8개, Phase = P5: v0.7.17 Queen D-095 E-18 표기 정리 — 범위 "160~171"은 칸이 12라 개수를 잘못 읽게 했다) | 20·16·10·10·9·8 = 73 | headless | G′·H·K·L = P4 / M = P5 |
| X12 | 시나리오(E2E) | REQ-PROC-121·122·131·141·143·161 | `tests/scenario/` + `ScenarioDriver` | **SCN-01~06**(§3.14) | 6 | headless + 창 | P2~P6 |
| X13 | 결함 회귀 | REQ-PROC-029 | 결함마다 | `BUG-NNNN`(§8) | 결함 수 | — | 상시 |
| X14 | **CPU/GPU 사용량 모니터링·프로파일**(원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」, §13 P7 「CPU/GPU 프로파일링」) | REQ-PERF-009·017, PROC-172·174 | 개발용 성능 오버레이(디버그 빌드) + PerfSampler·OS 샘플러(벤치 빌드) + `judge_perf.py` | PB-T08·T09(형식, 자동) + **PT-06**(측정 — PERFORMANCE_PLAN §1.3·§8) | 2 + 절차 1 | headless(PB) + 창 모드·기준 기기(PT-06) | P2(첫 측정·오버레이) / P7(프로파일) |
| X15 | **모듈별 콘텐츠 규칙**(W1 보드 ≤ 8×8 등 — Core 검증기는 R-8 때문에 `module_id`별 규칙을 검사할 수 없음) | REQ-WORLD-016·902·904·905, PROG-002·003·904·905 | `tests/module/test_content_rules.gd` + 표 `tests/module/content_rules.json` | **CT-T01~T08**(§3.15) | 8 | headless | P4(W1) / P5(전체) |

### 2.3 REQ-TEST 전체 — 방법·도구·자동화·Phase (REQ-PROC-015·105 수용 기준)

| REQ | 방법 | 도구 | 자동화 | Phase | 위치 |
|---|---|---|---|---|---|
| TEST-001~007 | domain·application 단위 | GdUnit4 6.2.3 headless + 대역 | 자동 | P1·P3·P4 | §2.1 U1~U7 |
| TEST-008~012 | 통합(서비스·씬 트리) | GdUnit4 headless(+창 2건) | 자동 | P1·P3·P4·P6 | §2.1 I1~I5 |
| TEST-013~018 | 모듈 검증기 + 고정 견본 | GdUnit4 + `check_modules.sh` | 자동 | P4·P5 | §2.1 M1~M6, §3.6 |
| TEST-019~023 | 성능 측정 | 벤치 빌드·`run_bench`·`judge_perf.py` | 측정 자동, 기기 위 시작은 수동 | P2·P4·P7 | PERFORMANCE_PLAN §7·§8 |
| TEST-024 | 명령 한 줄 headless 실행 + 결과 파일·로그 판정 | `tools/ci/run_ci.sh` C0~C10 | 자동. **자동화하지 않는 것**: §7.5 표 | P1 | §4 |
| TEST-025 | 디렉터리 `tests/unit|integration|module|performance/` | PS-T11 | 자동 | P1 | §3.10 |
| TEST-026 | 해상도·비율 | UX-A03·A08·A10 + 기준 그림 비교 | 자동(창 모드 W2) + 그림 차이는 사람 확인 | P4(일부) / P7(전체) | PERFORMANCE_PLAN §9, UI_UX_SPEC §4.5·§11.2 |
| TEST-027 | 저사양 환경 | PT-01~05 on RD-LOW | 측정 자동 | P7 | PERFORMANCE_PLAN §4·§8 — **기기 없으면 판정 불가**(§6.3) |
| TEST-901 | 프레임워크 확정 + 일부러 실패시킨 테스트가 실패로 판정되는 기록 | ADR-0002 + SELF-01~14 | 자동 | P0(ADR) / P1(기록) | §4.5, §3.12 |
| TEST-902 | 모든 스테이지 기준 해답 자동 검증 | X2 + C7 S1 | 자동 | P4 / P5 | §2.2 X2 |

### 2.4 모듈 테스트 — MODULE_SYSTEM §12의 164케이스 채택·우선순위·자동화 (MODULE_SYSTEM §12 "채택·우선순위·자동화 여부는 TEST_PLAN이 확정")

**결정: 164케이스 전부 채택한다**(축소 없음 — 원문 §18. v0.7.17: MT-165 신설 — Queen D-095 E-16, 사용자 결정 OD-27 (c)가 시험 없이 빠지지 않게). ID·픽스처·기대값은 MODULE_SYSTEM §12.2·§12.3이 정본이며 여기서 다시 쓰지 않는다. 판정 방식(코드·파일·`json_path` 부분 집합 비교, `exact`, 상태는 항상 정확 비교)도 MODULE_SYSTEM §12.1 그대로.

| 그룹 | ID | 개수 | 원문 §14 | 우선 | 자동화 · 모드 | 구현 / 게이트 Phase | 연결 게이트 |
|---|---|---|---|---|---|---|---|
| A 정상 모듈 로딩 | MT-001~009 | 9 | 「정상 모듈 로딩」 | Must | 자동 · headless (MT-008 허브 진입은 씬 통합 — headless) | P4(base·W1·훅) / P5(MT-002·006·007 — 실제 4개 모듈 필요) | PROC-151·153 |
| B 잘못된 Manifest | MT-010~037 | 28 | 「잘못된 Manifest」 | Must | 자동 · headless, 패치 표 `manifest_cases.json` 하나의 표 구동 함수(`@test-id MT-010..MT-037`) | P4 / P5 | PROC-152 |
| C 누락된 리소스 | MT-040~048 | 9 | 「누락된 리소스」 | Must | 자동 · headless (MT-046의 진입 시 부분은 IT-MR suite에서) | P4 / P5 | PROC-152 |
| D 중복 ID | MT-050~057 | 8 | 「중복 ID」 | Must | 자동 · headless (MT-056·057은 `modules_text/` 텍스트 견본) | P4 / P5 | PROC-152 |
| E 버전 불일치 | MT-060~067 | 8 | 「버전 불일치」 | Must | 자동 · headless (MT-067은 domain 단위 `test_semver.gd`) | P1(SemVer) · P4 / P5 | PROC-152 |
| F 의존성 오류 | MT-070~079 | 10 | 「의존성 오류」 | Must | 자동 · headless (MT-079 위상 순서는 2회 실행 비교) | P4 / P5 | PROC-152 |
| G 보안 | MT-080~099 | 20 | (원문 §7 보안 4원칙) | Must | 자동 · headless. **MT-087·088·089는 "부작용 표지 미발생"(`Engine.has_meta` false)을 정확 비교** — 스크립트가 로드되면 안 되는 검사이므로 실패 시 보안 결함(심각도 상, §8) | P4(훅 기반) / P5 | PROC-152 |
| G′ 씬의 실행 가능한 데이터 · CI 사전 검사 · S-4 문법 · uid 우선·재귀 (MODULE_SYSTEM v0.4, Queen QD-14 — R3 AR3-001·010·011 / v0.5 — R3 재검증 AR3-101·102 / v0.6 — 좁은 재검증 V1 AR3-201) | MT-180~195 | 16 | (원문 §7 보안 — "콘텐츠 데이터와 실행 가능한 코드 구분") | Must | 자동 · headless. **MT-180은 R3-E1 원본 재현**(스크립트 없는 씬의 method 트랙·`advance_expression` — v0.3 검사기로는 문제 0), MT-181 external, MT-182~186 연결·경로·타입·속성·허용 목록 오탐 0, MT-187 바이너리 패리티, MT-188 월드 진입 재확인, MT-189 CI 사전 검사(C0b), MT-190 S-4 문법 견본 쌍, **MT-191은 R3-E5 원본 재현**(`ext_resource` uid 위장 — v0.4 검사기로는 문제 0), MT-192 F·R 재귀, MT-193 가져온 `.glb`(리그 통과·카메라/방향광 거부), MT-194 모듈 폴더 복사(하위 프로세스 `--import` — `test_module_cli.gd`). **"부작용 표지 미발생"은 정확 비교** — 실패 시 보안 결함(심각도 상, §8) | P4 / P5 | PROC-152 |
| H JSON 엄격성 | MT-100~109 | 10 | (BRIEF §8 함정, D-034 — REQ-MOD-911: CI·external·디버그 부팅은 항상 어휘 검사, 릴리스 builtin 부팅만 생략 → 출시 PCK 모듈 바이트의 FULL PASS는 P8 REQ-PROC-181 증거) | Must | 자동 · headless. **MT-109 퍼즈는 고정 시드**(DT-4 — 무작위 바이트 200개를 시드 `20261128`로 생성)로 재현 가능하게 | P4 / P5 | PROC-152 |
| I 풀이 가능성 | MT-110~120 | 11 | (D-021, REQ-TEST-902) | Must | 자동 · headless. MT-120 = `test_reference_solutions.gd`가 스테이지마다 표식 줄 `SOLVE_CASE <stage_id> PASS|FAIL`(X2 — v0.7.12 E-6) + C7 S1 대조 | P3(HeadlessRunner) · P4 / P5 | PROC-141·142 |
| J 로컬라이즈 완전성 | MT-130~137 | 8 | (원문 §11.2) | Must | 자동 · headless | P4 / P5 | PROC-114(Core)·152 |
| K 메커닉·스테이지 구조 | MT-140~149 | 10 | — | Must(MT-146은 `timed_platform` 범위 A2 확정 후 견본 갱신) | 자동 · headless, 패치 표 `stage_cases.json` | P4 / P5 | PROC-152 |
| L 격리·보고·저장 | MT-150~158 | 9 | (원문 §7 격리) | Must | 자동 · headless(MT-150 "메인 메뉴까지"·MT-156 "월드맵 복귀"는 IT-MR suite의 씬 흐름) | P4 / P5 | PROC-151·154·164 |
| M CLI·리허설 | MT-160~165 · MT-170 · MT-171 | 8 | (원문 §7 7단계, Phase 5 "Core 변경 불필요") | Must | 자동. MT-160~165는 `tests/unit/tools/test_module_cli.gd`(CLI를 하위 프로세스로 — 외부 타임아웃. MT-165 = `--export-schema` 결정성·저장소 사본 = 재생성·모듈과 예제 구조 통과·draft 2020-12 머리 — v0.7.17), MT-170 = 리허설 **비교기** 시험(작은 입력 쌍 — 실제 G-3 리허설은 게이트 실행의 리허설 단계, 그 표식 줄을 C9가 판정 — v0.7.17 E-6), MT-171 = `check_core_untouched.sh` 견본 커밋(G-1 4갈래 + G-1′ 4갈래 — MODULE_SYSTEM §12.3 · **v0.7.21 P5-I2 RA-04 — 같은 함수, 새 ID 아님**: `--merge`의 두 점 `M^1..M` — 깨끗한 병합 PASS / 병합 커밋 안 core 편집 FAIL(`merge_commit_only`) / 병합 커밋이 새 모듈 manifest 지움 FAIL / G-1′ 병합 커밋 안 docs 편집 FAIL · `--list` first-parent — 선언된 add·modify 병합과 작업자 동기화 병합 PASS / 같은 모듈 고침을 일반 커밋으로 FAIL / 동기화 병합이 modules/를 따로 고침 FAIL / 선언 안 된 커밋을 실어 온 동기화 병합 FAIL, 요약 줄 끝 `undeclared=`) | P5 / P5 | **PROC-154** |
| **합계** | | **164** | 원문 6항목 = A~F **72** | | | | |

- **모듈 테스트가 실제 모듈을 열거하는 규칙**: MT-002·MT-006·MT-007·MT-120·MT-150은 `res://modules`를 **열거**한다(월드 목록 하드코딩 금지 — MODULE_SYSTEM §10.2 전제 "테스트가 모듈·스테이지를 열거해 자동 포함"). 그래서 5번째 월드를 추가하면 테스트 코드 수정 없이 케이스가 늘어난다(REQ-PROC-154 G-2).
- **"Core 무수정" 자동 판정**(Phase 5 게이트 REQ-PROC-154)은 MODULE_SYSTEM §10.3 **G-1~G-3**을 그대로 쓴다: G-1 `CORE_UNTOUCHED RESULT: PASS`(콘텐츠 **추가** 병합 M마다 `M^1 M^2` — v0.7.17), **G-1′**(v0.7.17 새 — 병합된 모듈을 고치는 PR마다 `--modify`, 보고서에 사유와 나열), G-2 그 커밋에서 이 문서 §4 CI 전체 PASS, G-3 `PLUG_REHEARSAL RESULT: PASS`(Phase 5 게이트와 매 릴리스 후보 — 게이트 실행의 리허설 단계). 표식 줄은 C9 판정 항목에 추가된다(§4.2 M 항목과 같은 방식 — 표식 1개·외부 타임아웃, 판정 행·CI 단계는 P5 시험 준비 작업자). **동결 규칙**(Core 0.2.0 → 동결 → 데이터만 · 동결 뒤 Core 변경 = Core PATCH 보고 · `tests/ tools/ docs/` = 허용하되 전부 나열)의 정본은 MODULE_SYSTEM §10.3.
- 모듈 CLI 판정 M1~M7(MODULE_SYSTEM §9.5)은 C5 단계의 판정이며 C9가 함께 모은다(§4.2).

---

## 3. 다른 문서에 케이스가 없는 스위트의 케이스 목록

표의 "이름"이 테스트 함수 이름이고, 함수 위에 `## @test-id <ID>`를 단다(§5.1). 대역 이름은 §1.4. "보드" 표기는 CODING_ENGINE §13.0과 같다. 기대값의 수치는 DATA_MODEL·GAME_DESIGN이 정한 현재 값이며, 그 값이 바뀌면 이 표와 테스트를 함께 고친다(값 원천을 테스트가 직접 읽는 케이스는 표시).

### 3.0 이 문서가 새로 만든 케이스 수

| 접두어 | 스위트 | 개수 | 절 |
|---|---|---|---|
| SC | Stage Completion | 18 | §3.1 |
| ST · RW | Star rating · Reward Calculation | 10 · 20 | §3.2 |
| SD | Save Data | 29 | §3.3 |
| IT-CE · IT-SM · IT-MR · IT-SL · IT-LO | 통합 5종 | 15 · 11 · 5 · 14 · 9 | §3.4~§3.8 |
| LK · ES | 씬 전환 누수 · 실행 안전 | 11 · 15 | §3.9 |
| PS · L10N · LG | 프로젝트 설정 · 로컬라이즈 · 로그 개인정보 | 15 · 4 · 2 | §3.10 |
| LC | 계층 검사기 | 32 | §3.11 |
| SELF | CI 판정기 | 14 | §3.12 |
| PB | 성능 정적 예산 · CPU/GPU 계측 형식 | 10 | §3.13 |
| SCN | 시나리오 | 7 | §3.14 |
| CT | 모듈별 콘텐츠 규칙 | 8 | §3.15 |
| **합계** | | **249** | (수정 라운드 1: 186 + IT-CE-13 + LC-T16~T19 + PB-T08·T09 + CT-T01~T08 + PS-T12~T14 + LG-T01·T02 = 206 / 수정 라운드 2 — R3 회귀 §3.17: + SD-T25~T27 + IT-CE-14·15 + IT-SM-11 + IT-MR-05 + IT-SL-09~12 + ES-T10~T14 + LC-T20~T27 + SELF-13·14 + PB-T10 + SD-T27 = **+27** → 233 / 수정 라운드 2-보충 — R3 재검증 §3.17: + LC-T28·T29 + SD-T28 + PS-T15 = **+4** → 237 / 좁은 재검증 V1 — ARCH_REVIEW §7 AR3-201~205: + LC-T30~T32 + SD-T29 = **+4** → 241 / Phase 5 단계 3(v0.7.20 — Queen Q-I-1): + SCN-07 = **+1** → 242 / Phase 6 착수 계약(v0.7.23 — Queen D-111 단계 0 목록 12): + RW-T19·T20 + IT-SL-13·14 + IT-LO-09 + ES-T15 = **+6** → 248 / Phase 7 착수 계약(v0.7.29 — Queen D-127 Q-PA7-3 · 단계 0 목록 2): + LK-T11 = **+1** → 249) |

계획 ID 전체(§5.2 추출 기준): CODING_ENGINE 241 + MODULE_SYSTEM 164 + UI_UX_SPEC UX-A 11 + 이 문서 249 = **665** (+ 동적 `SOLVE:<stage_id>` 44, 조건부 INST 2 포함). (v0.1: 216 + 147 + 11 + 186 = 560 — 수정 라운드 1에 CE +15, 이 문서 +20 → 595 / 수정 라운드 2에 CE +10, MS +11, 이 문서 +27 → 643 / 수정 라운드 2-보충에 MS +4, 이 문서 +4 → 651 / 좁은 재검증 V1(AR3-201~205)에 MS +1, 이 문서 +4 → 656 / Phase 5 착수 계약(v0.7.17 — Queen D-095 E-16)에 MS +1(MT-165) → 657 / Phase 5 단계 3(v0.7.20 — Queen Q-I-1)에 이 문서 +1(SCN-07) → 658 / Phase 6 착수 계약(v0.7.23 — Queen D-111)에 이 문서 +6(P6 기능 — 아래) → 664 / Phase 7 착수 계약(v0.7.29 — Queen D-127 Q-PA7-3)에 이 문서 +1(LK-T11 — P7) → 665. `--phase 5` 필수 = P1 118 + P2 9 + P3 301 + P4 217 + P5 9 = 654(새 6개는 P6이라 그대로). `--phase 6` 필수 = 654 + P6 9(IT-SL-07·08 · SCN-06 + 새 6) = **663**(조건부 INST 2 · RW-T08 포함 — 위 654와 같은 셈법, 추출 실측). `--phase 7` 필수 = 663 + P7 1(LK-T11) = **664**(P8 SD-T24 1개만 남음 — 추출 실측 v0.7.29))

**P6 기능 계획 ID**(v0.7.23 — Queen D-111 단계 0 목록 12 · 조사 Q-PA-3 — 기능마다 작게, REQ마다 하나 이상): 꾸미기 사기·입기 = RW-T20 · 탐험·퍼즐 둘 다 보임 = IT-SL-13 · 업적 판정·알림·두 번 안 줌 = RW-T19 · 바람방울 줍기 → 저장 → 업적 = IT-SL-14 · 읽어 주기(시험 대역 포트 · 음성 없으면 버튼 숨김) = IT-LO-09 · 쉬어 가기(퍼즐 실행 중 미룸) = ES-T15. 이름 칸 `(P6)` = 적용 Phase(추출기가 읽음). 맡을 작업자 = `docs/phase-reports/PHASE6_NOTES_S.md` ID → 작업자 표. 모듈 검증 쪽(`hub.collectibles`)은 MODULE_SYSTEM §12.3 기존 MT 행에 경우를 덧붙였다(새 MT ID 없음 — 추출기 MT 번호 규칙)

### 3.1 Stage Completion — SC (`StageEvaluator`, REQ-TEST-005 「GAME_DESIGN의 모든 목표 유형별 성공·실패 판정」)

입력은 `RunReport`(DATA_MODEL §10.8) 고정 견본 + `StageDefinition` + `AttemptFacts`(v0.7.7 — domain 값 객체, `StageEvaluator.evaluate(stage, report, attempt)` — ARCHITECTURE v0.9.5 §5.14.5, Queen D-056 C-5). 성공 규칙 = `failure == null ∧ ended_by ∈ {finished, goals_met} ∧ goal_status 모두 충족`(CODING_ENGINE §12.1). 목표 7종 = DATA_MODEL §7.5.

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| SC-T01 | `test_reach_success_and_fail` | `reach{cell:null}`, 끝 칸 = goal 타일 / 아님 | success true / false, `failure_code = goals_not_met` |
| SC-T02 | `test_reach_specific_cell` | `reach{cell:(3,2)}`, 끝 칸 (3,2) / 다른 goal 타일 | true / false |
| SC-T03 | `test_collect_all` | `collect_all gem`, 보석 3개 중 3 / 2 수집 | true / false(`current 2, required 3`) |
| SC-T04 | `test_collect_count_boundary` | `collect_count gem 2`, 수집 1 / 2 / 3 | false / true / true |
| SC-T05 | `test_deliver` | `deliver package → npc_pip`, npc `served` / 아님 | true / false |
| SC-T06 | `test_activate_all_default_state_on` | `activate_all device`(state 생략), 장치 2개 모두 on / 하나 off | true / false |
| SC-T07 | `test_entity_state` | `entity_state door_1 open`, open / closed | true / false |
| SC-T08 | `test_resource_at_least_boundary` | `resource_at_least fuel 3`, 끝 연료 2 / 3 | false / true |
| SC-T09 | `test_multiple_goals_all_and_order` | `reach` + `collect_all gem`, 하나만 충족 | false, `goal_status` 순서 = 정의 순서, 미충족 인덱스 정확 |
| SC-T10 | `test_terminal_failure_overrides_goals` | 보석 다 모은 뒤 `fell_void`로 끝(goal_status 충족) | false, `failure_code = fell_void` |
| SC-T11 | `test_stopped_report_yields_no_result` | `ended_by = stopped` | 결과 없음 = `null`(v0.7.7 Queen D-056 C-5 확정 — `NO_RESULT` 값은 두지 않는다) — 평가·보상 대상 아님(CE §12.3) |
| SC-T12 | `test_goals_met_early_end_is_success` | `ended_by = goals_met`(on_goals_met·forever) | true |
| SC-T13 | `test_warnings_do_not_fail` | 성공 + 경고 `blocked`×2·`too_high`(D-032) | true, 경고는 결과에 그대로 |
| SC-T14 | `test_limit_failures_are_failures` | `step_limit`·`command_limit`·`time_limit`·`call_depth_limit`·`endless_loop` 각각 | 모두 false, code 보존 |
| SC-T15 | `test_failure_zero_stars_and_fields_copied` | 실패 보고서 + attempts 4·힌트 2·mode step | stars 0, `blocks_used/commands_executed/steps_executed` 복사, `attempt_index 5`, `hints_used_max_level 2`, `step_mode_used true` |
| SC-T16 | `test_evaluate_deterministic_and_pure` | 같은 입력 2회 | 두 `to_dict()` 동일, 입력 객체 변화 없음 |
| SC-T17 | `test_every_goal_type_has_success_and_fail_row` | `StageEvaluator.KNOWN_GOAL_TYPES`(코드의 목표 종류 목록) | 각 종류에 이 suite의 성공 행·실패 행이 1개 이상 — 새 목표 종류가 생기면 이 테스트가 먼저 깨진다 |
| SC-T18 | `test_overshoot_program_end_vs_goals_met` | `reach`를 지나치는 `move(5)`: `evaluate=on_program_end` / `on_goals_met`(EC-T18·T19의 보고서) | false(`goals_not_met`) / true |

### 3.2 Reward Calculation — ST(`StarRater`) · RW(`RewardCalculator`) (REQ-TEST-006 「별점(평가 5기준·par)·코인·XP 계산 케이스와 경계값」)

별 공식 = DATA_MODEL §7.7, 값 = GAME_DESIGN §7.2(`two_star_block_slack = 2`, `two_star_command_slack = null`). 보상 규칙 = DATA_MODEL §11.1, 수치 = GAME_DESIGN §7.4(일반 first_clear 10코인/20XP, per_new_star 5/5, 도전 30/50·10/10, replay 0/2, 미션 20/30, 월드 100/150, 레벨 `xp_required(L) = 8L(L−1)` 최대 Lv 20).

| ID | 이름 | 입력(par.blocks = 4, par.commands = 9 기준) | 기대 |
|---|---|---|---|
| ST-T01 | `test_failure_zero_stars` | success false | 0 |
| ST-T02 | `test_success_at_least_one_star` | 성공, blocks 20 | 1 (D-026 "성공하면 최소 1") |
| ST-T03 | `test_three_star_exact_par` | blocks 4, commands 9 / blocks 5, commands 9 | 3 / 2 |
| ST-T04 | `test_three_star_needs_commands` | blocks 4, commands 10 | 2 (2별은 명령 수를 안 봄) |
| ST-T05 | `test_two_star_block_slack_boundary` | blocks 6 / 7 | 2 / 1 |
| ST-T06 | `test_par_commands_null` | par.commands null, blocks 4, commands 99 | 3 |
| ST-T07 | `test_two_star_command_slack_set` | slack 0, blocks 5, commands 10 | 1 |
| ST-T08 | `test_process_metrics_never_reduce_stars` | 같은 blocks·commands에 힌트 3·Step 사용·시도 10회 | 별 수 같음(D-026, DATA_MODEL §7.7) |
| ST-T09 | `test_blocks_used_includes_locked_start_blocks` | 잠긴 시작 `repeat_until`(1) + 자식 3, `value_number` 2개 | blocks_used 4(`value_number` 안 셈, CE EV-1·BD-3) |
| ST-T10 | `test_star_rules_defaults` | StarRules 없음 | slack 2·null로 계산 |
| RW-T01 | `test_failure_grants_nothing_never_negative` | 실패 | 모든 수치 0, 음수 필드 없음, 입력 지갑·XP 그대로 |
| RW-T02 | `test_first_clear_normal_two_stars` | 일반, 첫 성공 2별 | coins 10 + 5×2 = **20**, xp 20 + 5×2 = **30**, `first_clear true`, `new_stars 2` |
| RW-T03 | `test_first_clear_three_stars` | 일반, 첫 성공 3별 | coins 25, xp **35**(GAME_DESIGN "첫 성공 35 XP → Lv 2") |
| RW-T04 | `test_first_clear_challenge` | `kind: challenge`, 첫 성공 3별 | coins 30 + 10×3 = 60, xp 50 + 10×3 = 80 |
| RW-T05 | `test_replay_with_new_stars` | 이전 best 1 → 이번 3 | per_new_star × 2 = coins 10 / xp 10, `first_clear false`, `new_stars 2` |
| RW-T06 | `test_replay_without_new_stars` | 이전 3 → 이번 3 | replay: coins **0**, xp **2** |
| RW-T07 | `test_replay_fewer_stars_keeps_best` | 이전 3 → 이번 1 | replay 보상, `new_stars 0`, 진행 적용 후 `best_stars` 3 유지 |
| RW-T08 | `test_persistence_bonus_once` (조건부 → **채택** — 끈기 보너스 D-073, `tests/plan_decisions.json` adopted) | 첫 성공 전 실패 ≥ 1 / 두 번째 성공 | xp +5 한 번 / 없음 |
| RW-T09 | `test_mission_complete_bonus_once` | 미션 마지막 스테이지 첫 성공 / 다시 성공 | +20 코인 +30 XP / 없음 |
| RW-T10 | `test_world_complete_bonus_once` | 도전 포함 모든 스테이지 첫 충족 / 그 뒤 | +100 +150 + 월드 꾸미기 1 / 없음 |
| RW-T11 | `test_achievement_reward_added` | 업적 새로 충족(보상 있는 것) | `achievements`에 ID, 보상 합산 |
| RW-T12 | `test_owned_cosmetic_not_regranted` | 이미 가진 꾸미기가 보상 | `items`에 없음, 코인 환산 없음 |
| RW-T13 | `test_level_boundaries` | XP 0→35 / 정확히 16 / 3040 / 3100 | Lv 1→2 / Lv 2 / Lv 20 / Lv 20(최대 유지) |
| RW-T14 | `test_stage_coins_once_per_entity` | 성공 실행에서 코인 2개 지나감 / 같은 스테이지 재성공 / 실패 실행 | +2 / +0 / +0 |
| RW-T15 | `test_stage_rewards_override_core_defaults` | 스테이지 `rewards.first_clear {coins:15}` | 15 사용 |
| RW-T16 | `test_unlocked_lists` | `robo_factory`의 `world.json` 해금 조건을 처음 충족시키는 W1 스테이지 성공(조건은 데이터에서 읽음 — GAME_DESIGN §7.1, QD-7로 s11 하나에 묶지 않음) / 그 성공 스테이지의 다음 스테이지 | `unlocked.worlds`에 `robo_factory`, `unlocked.stages`에 다음 스테이지 |
| RW-T17 | `test_calculate_is_pure` | 같은 입력 2회 | 동일 결과, 입력 불변 |
| RW-T18 | `test_values_match_rewards_json` | 실제 `core/data/progression/rewards.json`·`xp_levels.json` | GAME_DESIGN §7.4·§7.3 표와 같음(데이터 표류 감지 — 값 원천을 직접 읽음) |
| RW-T19 | `test_achievement_awarded_once_and_notified` (P6) | 실제 Core 카탈로그 `core/data/progression/achievements.json`(DATA_MODEL "Core 카탈로그 꼴") + 저장 대역: ① 업적 조건을 처음 채우는 스테이지 성공 ② 같은 조건을 다시 채움(재성공 · `evaluate_achievements(&"load")` · `&"run_started"`) ③ 읽기 전용 저장에서 처음 채움 ④ 업적 목표 수 | ① 기록 1 + 보상 1회 + `EventManager.achievement_unlocked` 1회 ② 기록·보상·알림 0(저장 기록이 열쇠 — DATA_MODEL §11.1 규칙 11) ③ 기록·보상·알림 0(v0.7.25 — Queen D-119 BUG-0082, Core 0.3.1: ①의 알림은 **그 스테이지 보상 화면 배지**여야 한다 — 다음 실행 토스트로 밀리면 실패, 개수 ≥ 2 업적도 같음) ④ `core.ach_gems_all` = 모든 builtin 월드 보석 수 · `core.ach_three_stars_all` = 스테이지 수(지금 44·44 — 콘텐츠가 바뀌면 다시 셈, 데이터에서 읽음). **셈 범위(v0.7.25 — Queen D-116 CR-I0-14)** = 내놓는 네 섬만 — G-3 끼우기 리허설이 예제 월드를 하나 더 꽂아도 이 셈은 그대로(네 섬이 모두 실렸는지도 단언). 업적이 세는 범위(설치된 모든 월드 — DATA_MODEL §11.3, Queen D-119 RA-08)와 다르다: 이 단언은 문턱 숫자가 출시 콘텐츠와 맞는지를 본다 (REQ-PROG-010) |
| RW-T20 | `test_cosmetic_buy_equip_rules` (P6) | `ProgressionService.buy_cosmetic`·`equip_cosmetic`·`unequip_slot`·`get_loadout`(ARCHITECTURE §5.14.10): 코인 충분 / 모자람 / 이미 가짐 / 파는 물건 아님(기본·보상) / 잠김 / 안 가진 것 입기 / 입기 · 벗기 / 읽기 전용 저장 | 결과 코드가 정본 표와 같음(`not_enough_coins` · `already_owned` · `not_for_sale` · `cosmetic_locked` · `not_owned` · `save_read_only`), 성공 때만 코인이 한 번 줄고 `save_now` 1회(PS-7), 실패는 저장 0. 벗긴 슬롯 = 기본 Core 꾸미기. 게임 코인 밖의 값(가격 화폐·결제) 0 (REQ-PROG-008, REQ-SAFE-904) |

### 3.3 Save Data — SD (REQ-TEST-007 「저장 7항목 직렬화 왕복, 버전·마이그레이션·손상 처리」, DATA_MODEL §12)

| ID | 이름 | 층 | 입력 | 기대 |
|---|---|---|---|---|
| SD-T01 | `test_new_save_has_required_defaults` | domain | 새 SaveData | §12.3 필수 필드 전부 기본값, `format boko.save`, `schema_version 1` |
| SD-T02 | `test_round_trip_seven_items` | domain | DATA_MODEL §12.2 예시 | `from_dict → to_dict` 동일, 원문 §11.1 7항목(설정은 SD-T03) 각각의 필드가 값 그대로 |
| SD-T03 | `test_settings_round_trip` | domain | DATA_MODEL §12.4 예시 | 동일 |
| SD-T04 | `test_unknown_keys_preserved` | domain | 최상위·중첩 모르는 키 | 다시 쓴 결과에 그대로(R-5·M-7) |
| SD-T05 | `test_missing_module_entries_preserved` | domain | 설치되지 않은 모듈의 진행·초안·꾸미기 | 보존(DATA_MODEL §12.3 보존 규칙 — 모듈 수준 MT-152와 짝) |
| SD-T06 | `test_validation_rejects_bad_values` | domain | coins −1·10,000,000, best_stars 4, 닉네임 13자, `cosmetics_owned` 중복, 장착품 미보유 | 필드별 검증 오류 |
| SD-T07 | `test_no_personal_data_fields` | domain | 스키마 필드 목록 | 허용 목록 밖(실명·나이·연락처·위치 등) 0(REQ-SAFE-905·001) |
| SD-T08 | `test_integers_from_json_floats` | domain | JSON 숫자(float, DATA_MODEL F-1) | int 필드가 int로, `1.5`는 오류. **v0.7.26(Queen D-120, BUG-0085)**: 단 `stats.<키>`는 선택 키 — 그 키만 버리고 경고 `save_optional_repaired` 1(field = 그 경로, 예 `stats.runs_total = 0.5`), 값을 정수로 받지 않는다는 판별은 그대로(DATA_MODEL §12.3 관대한 읽기) |
| SD-T09 | `test_migration_v1_identity` | domain | v1 파일 | 현재 버전(v1) 그대로, 사슬 존재 |
| SD-T10 | `test_migration_chain_order_and_purity` | domain | 테스트 전용 v1→v2→v3 단계 함수 | 순서대로 적용, 입력 불변, 시각은 인수로(M-2·M-3) |
| SD-T11 | `test_all_fixture_versions_migrate` | domain | `tests/fixtures/saves/v*/**/*.json` 전부(**파일을 열거 — 새 견본 자동 포함**) | 모두 현재 버전으로 바뀌고 검증 통과(M-6 영구) |
| SD-T12 | `test_future_version_read_only` | application | `schema_version 99` | 읽기 전용 모드, 쓰기 0, 안내 이벤트(M-5) |
| SD-T13 | `test_settings_corrupt_uses_defaults_slot_untouched` | application | 설정 파일 손상 | 기본값 시작, 슬롯 읽기·쓰기 영향 0(M-8) |
| SD-T14 | `test_recovery_order_primary_tmp_bak_new` | application | `InMemorySaveStorage`: 본 파일 손상 → tmp 정상 / tmp도 손상 → bak / 모두 손상 | tmp 사용 / bak 사용 / 새 저장 + 알림(DATA_MODEL §12.5) |
| SD-T15 | `test_corrupt_file_preserved` | application | 손상 본 파일, `FakeClock` 시각 t | `slot_1.corrupt-<t>.json`으로 보관, 삭제 0 |
| SD-T16 | `test_premigrate_backup_before_write` | application | 마이그레이션이 필요한 파일 | 쓰기 전 `slot_1.v1.premigrate.bak` 생성(M-4) |
| SD-T17 | `test_write_failure_keeps_memory_progress` | application | `fail_next_write` | `save_failed` 이벤트 1, 메모리 진행 유지, 다음 저장 성공 |
| SD-T18 | `test_save_points_and_debounce` | application | 스테이지 성공 / 실행 횟수 변경(`FakeClock` 29 s → 30 s) | 즉시 쓰기 / 29 s 쓰기 0 → 30 s 1회(ARCHITECTURE §6.5) |
| SD-T19 | `test_size_and_draft_limits` | application | 4 MiB 초과 / 초안 201개 | 거부 / 가장 오래된 초안부터 버려 200(DATA_MODEL §1.5·§12.3) |
| SD-T20 | `test_draft_has_program_only` | application | 실행 중 저장 | 초안에 프로그램만, 실행 상태 없음(PRD I-32) |
| SD-T21 | `test_atomic_write_sequence` | integration(실제 파일) | 테스트 루트에 두 번 저장 | 본 = 새 내용, bak = 이전, tmp 없음, 다시 읽어 확인(ADR-0007) |
| SD-T22 | `test_interrupted_write_recoverable` | integration | 각 단계 사이에서 중단 흉내(테스트 훅: tmp만 씀 / 본→bak 이동 직후) | 다음 불러오기가 가장 새로운 정상본을 찾음 |
| SD-T23 | `test_save_root_isolated` | integration | `AppConfig.save_root = user://test/sd/` | 진짜 `user://saves/`에 파일 생성 0(DT-5 감시) |
| SD-T24 | `test_platform_rename_semantics` | integration(실제 파일 · **OS별** — 시험을 돌린 OS 몫만 판정) | 그 OS에서 SD-T21·T22 반복. **v0.7.35(Queen D-166 결정 1 — 면제하지 않음, 구현 = 단계 1 P8-T)**: headless 시험 파일 `tests/integration/save/test_platform_rename_semantics.gd`가 **시험을 돌린 호스트 OS**에서 SD-T21(테스트 루트에 두 번 저장 → 본 · bak · tmp 상태) · SD-T22(중단 흉내 두 자리 → 다음 불러오기) 순서를 되풀이하고, 로그에 **OS 표식 줄** 하나 `SD_T24_HOST os=<엔진이 준 OS 이름> result=PASS`(실패면 `result=FAIL`)를 남긴다(어느 OS 몫이 실행됐는지 증거 — 판정은 R3 그대로) | 통과 = **그 OS 몫만**: macOS 몫 = 맥 CI `--phase 8` R3 통과 · **Windows · Linux 몫 = 판정 불가**(D-165 ① Windows 미룸 · ② Linux 연기 — D-040, 그 OS에서 이 시험을 돌린 기록이 없는 동안). R3 통과를 Windows · Linux 몫 통과로 읽지 않는다 — 보고서 · 릴리스 노트에 "SD-T24 = macOS 몫 통과 · Windows · Linux 판정 불가"로 적는다(ARCHITECTURE U-AR-03, §6.3) |
| SD-T25 | `test_write_conflict_saves_copy_not_overwrite` | integration(실제 파일) | **R3 AR3-005 재현**(2층 — 지문 대조): 불러온 뒤 테스트가 디스크의 `slot_1.json`을 다른 진행으로 바꿔 씀(두 번째 인스턴스 흉내 — 크기·수정 시각·해시 지문이 달라짐) → `save_now` → 한 번 더 `save_now` | 디스크의 바뀐 `slot_1.json` 바이트 그대로(덮어쓰기 0), `slot_1.conflict-<unix>.json` 생성(내용 = 이 실행의 메모리 진행, 이후 저장은 같은 사본 갱신·최근 3개만), `conflict_detected(name)` 1회(경로 아닌 이름), `is_read_only() == true`·`has_conflict() == true`, 보호자 안내 이벤트(`save_failed`) 1, 메모리 진행 유지(ARCHITECTURE §5.14.7 SM-7·SM-8, DATA_MODEL §12.1 — QD-13) |
| SD-T26 | `test_single_instance_lock_rules` | application(`FakePlatform`) | 1층 잠금 결과 주입(ARCHITECTURE §5.8 LK-1~7): `acquired` / `held` / `acquired_stale` / `unavailable` / 실행 중 `refresh_instance_lock() == false` | `acquired`: 정상 부팅 / **`held`: 저장·설정 파일 읽기·쓰기 0, `FileLogSink` 미생성, `report_boot_failure(already_running)` → BOOT_ERROR(`core.ui.notice.already_running`) → 종료**(LK-5) / `acquired_stale`: WARN 1 + 정상 / `unavailable`: WARN 1 + 잠금 없이 진행(LK-6) / 잠금 잃음: WARN 1, 게임 계속(LK-7). 정상 종료(T16) 때 `release_instance_lock()` 1회 |
| SD-T27 | `test_atomic_write_retries_and_failure_states` | integration(실제 파일 + 실패 주입 훅) | ADR-0007 결정 2의 삭제·rename 단계(3·4·5)를 각각 ① 2번 실패 후 성공 ② 4번 연속 실패(최종 실패)로 만듦(Windows 백신·색인기의 일시적 공유 위반 흉내 — R3 AR3-012) | ① 50 ms 간격 재시도로 정상 저장(본 = 새 내용, tmp 없음) ② 단계별로 남는 파일·다음 불러오기 결과가 ARCHITECTURE §5.4 표와 같음 — 5단계 실패 = PRIMARY 없음·TEMP 새 정상본 → 다음 불러오기가 TEMP를 읽어 **손실 0**, 다음 쓰기는 4단계 건너뜀. 실제 Windows 동작은 SD-T24(P8 기기) |
| SD-T28 | `test_unloaded_or_empty_fingerprint_never_overwrites` | application(`InMemorySaveStorage`) + integration(실제 파일) | **R3 AR3-103 재현**(읽지 않은 상태·빈 지문의 쓰기 — v0.5 포트는 `expected_fingerprint = ""`가 "대조 생략"이라 2층 방어가 바로 그 상황에서 꺼졌다): ① `load_or_create()` 전의 SaveManager에 `mark_dirty`·`put_draft`·`set_last_location`·`save_now`·`flush`·`reset_progress` ② 포트 직접: 기존 `slot_1.json`이 있을 때 `write_text_atomic(&"slot_1", t, "")` / 없을 때 같은 호출 / `FP_ABSENT`로 있는 파일에 / `FP_UNCHECKED`를 `&"slot_1"`·`&"settings"`에 ③ 파일 없이 `load_or_create()`(`created_new`, 지문 = `FP_ABSENT`) 뒤 테스트가 디스크에 `slot_1.json`을 만들어 둠(다른 인스턴스 흉내) → `save_now` ④ 잠금 `held`(SD-T26 경로) → T16 | ① `is_loaded() == false`, `save_now`·`reset_progress` == `ERR_UNAVAILABLE`, `flush` == `OK`, 저장소 쓰기 호출 0, WARN `not_loaded` 1회 ② 있는 파일 + `""` → `ERR_FILE_ALREADY_IN_USE`·바이트 불변 / 없으면 만듦 / `FP_ABSENT` + 있는 파일 → `ERR_FILE_ALREADY_IN_USE` / `FP_UNCHECKED` + `slot_1` → `ERR_INVALID_PARAMETER`·쓰기 0, + `settings` → `OK` ③ 덮어쓰기 0, `slot_1.conflict-<unix>.json` 생성, `has_conflict() == true`(SM-8) ④ 저장·설정 바이트 0(ARCHITECTURE v0.6 §5.4·§5.14.7 SM-10) |
| SD-T29 | `test_migration_and_recovery_writes_keep_fingerprint` | application(`InMemorySaveStorage` — §5.4 지문 의미 그대로: 크기·수정 시각·해시, `""` = `FP_ABSENT`, `FP_UNREADABLE` 언제나 불일치) + integration(실제 파일) | **ARCH_REVIEW §7 AR3-202 재현**(v0.6 글자대로 구현하면 지문을 `load_or_create()` 끝에만 기억해, 그 안의 마이그레이션 쓰기가 빈 지문 = "없을 때만 만들기"로 불림): ① 옛 `schema_version` 견본 `slot_1.json`(SD-T16과 같은 테스트 전용 단계 함수 v1→v2 — SD-T10) → `load_or_create()` ② 이어서 진행을 바꿔 `save_now(&"test")` → 새 SaveManager(같은 저장소, 다시 실행 흉내)로 `load_or_create()` → `save_now` ③ `recovered_tmp`·`recovered_backup`·`created_after_corrupt` 각각(SD-T14 견본) 뒤 첫 `save_now` ④ 음성 대조: ①의 마이그레이션 쓰기 뒤 테스트가 디스크의 `slot_1.json`을 바꿔 둠(다른 인스턴스 흉내) → `save_now` ⑤ 포트 직접: `write_text_atomic(&"slot_1", t, FP_UNREADABLE)`(파일 있음·없음) | ① `migrated_from` = 옛 버전, PRIMARY = **현재 버전**(마이그레이션 쓰기 성공), `slot_1.v<old>.premigrate.bak` 있음(M-4), `has_conflict() == false`·`is_read_only() == false`, `slot_1.conflict-*` 0 ② `save_now == OK`, PRIMARY = 새 진행(바이트 확인), 충돌 사본 0, `conflict_detected` 0 / 다시 실행: `status == loaded`·`migrated_from == 0`·`save_now == OK` ③ 모두 `OK`·충돌 사본 0(불러오기 안에서 PRIMARY를 썼든 안 썼든) ④ `ERR_FILE_ALREADY_IN_USE` → SM-8 충돌 사본·디스크 바이트 불변(지문 대조가 꺼지지 않았음) ⑤ 둘 다 `ERR_FILE_ALREADY_IN_USE`·쓰기 0(ARCHITECTURE v0.7 §5.4·§5.14.7 SM-7 ①~④·SM-10, ADR-0007 개정) |

### 3.4 IT-CE — Coding Engine ↔ Character Controller 연동 (REQ-TEST-008 「실행 → 3D 캐릭터 최종 위치·방향 == 시뮬레이션 결과, 애니메이션 완료 대기」)

실제 `PuzzleStage` 씬(BoardPresenter + ActorView + `ProceduralBokoRig`) + ExecutionController + BoardSimulation. headless(그리지 않아도 노드 변환·트윈은 진행 — 프레임은 씬 러너 `simulate_frames`, 속도 3.0). 칸 = 1 m(D-025). **(v0.7.9 — Queen D-061 CR-G3, P3-G N-G10)** 프레임 진행 = 씬 러너 `simulate_frames` **또는 같은 Tween·tick 경로를 결정적으로**: `FakeClock` 앞당김 → BoardPresenter의 Tween `custom_step`(속도 배율 적용) → `controller.tick` 순서(그동안 PuzzleStage 프레임 처리는 불리지 않는다 — tick은 한 곳). 실제 트리 프레임(`queue_free` 등)을 기다리는 케이스만 실제 프레임.

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| IT-CE-01 | `test_final_transform_matches_simulation` | W1 스테이지마다 3별 기준 해답(매개변수 — 스테이지 열거) | 끝난 뒤 ActorView 칸(위치 ÷ 1 m, 반올림)·방향(yaw → N/E/S/W) == `final_snapshot` |
| IT-CE-02 | `test_vm_waits_for_each_presentation` | 실제 표현, 명령 5개 프로그램 | 표현 중 VM 단계 증가 0, `present()`마다 `presentation_completed` 정확히 1회 |
| IT-CE-03 | `test_event_to_rig_state_mapping` | `RecordingRig`로 바꾼 리그, 이동·회전·점프·줍기·떨어짐·성공 | `play_state` 호출 = ARCHITECTURE §9.1 표(walk·turn·jump·interact·fail·success) 순서대로 |
| IT-CE-04 | `test_bump_returns_to_cell` | 벽 앞 `move_forward` | `walk{bump:true}` 재생, 끝 위치 = 원래 칸 중심(오차 ≤ 1 mm) |
| IT-CE-05 | `test_jump_heights` | 높이 `010` jump·jump | 끝 y = h × 칸 높이 단위(ARCHITECTURE BoardView 규약) |
| IT-CE-06 | `test_conveyor_chain_presented_in_order` | 컨베이어 2칸 연속 | 한 명령의 이벤트 3개가 순서대로 표현, 최종 칸 일치 |
| IT-CE-07 | `test_stop_mid_tween_syncs` | 걷는 도중 Stop | ActorView가 시뮬레이션 칸으로 즉시 맞춤(`sync_to`), 이후 트윈 콜백 0 |
| IT-CE-08 | `test_reset_restores_initial_transform` | 실행 뒤 Reset | 위치·방향 = 초기 |
| IT-CE-09 | `test_speed_change_same_result` | 1.0 / 3.0 / 실행 중 0.5→2.0 | 최종 변환·이벤트열 동일(D-005 — 표현 속도는 결과를 안 바꿈) |
| IT-CE-10 | `test_scene_freed_mid_run_clean` | 실행 중 PuzzleStage `queue_free` | `is_alive() == false`, BokoLog ERROR 0, 컨트롤러 정상 종료(CLOSED), 고아 0 |
| IT-CE-11 | `test_rig_swap_same_transforms` | `ProceduralBokoRig` ↔ 테스트 리그 | 같은 최종 변환(리그 교체가 결과를 안 바꿈 — REQ-CHAR-010) |
| IT-CE-12 | `test_timed_platform_visual_matches_tick` | `timed_platform`(D-031) 스테이지, wait 포함 | 명령마다 발판 보임/숨김 = 시뮬레이션 tick 상태 — 상태 변화 이벤트 `entity_state_changed{entity_type: timed_platform, from_state, to_state ∈ {solid, gone}, cause: tick}`(DATA_MODEL §6.3 TP-8·§10, 이름 확정)마다 EntityView가 1회 갱신, 끝난 뒤 발판 노드 상태 = `final_snapshot` |
| IT-CE-13 | `test_cloud_sense_next_tick_matches_move` | 구름 발판 앞에서 `repeat_until(not sense_blocked) { wait }` → `move_forward`, 발판 `phase` 0~`period`−1 전부(매개변수) + 보코가 선 발판이 사라지는 보드 | ① 감지 "아니요"(`SenseResult.tick` = 현재 tick + 1, D-031) 직후 `move_forward`는 **언제나** `actor_moved` — `fell_void` 0(감지와 다음 이동 결과 일치) ② 선 채로 발판이 `gone`이 되면 `actor_fell{by_command: vanish}` → 리그 `fail` 재생·`fell_void` 종료(DATA_MODEL §6.3 TP-3) ③ 3D 표현 순서 = 이벤트 순서. 단위 수준 의미는 CODING_ENGINE §13의 구름 발판 케이스가 정본 — 감지 기준 틱 SIM-T47, 감지 ↔ 다음 이동 일치 SIM-T48, 선 채로 사라짐 SIM-T46·EC-T34, 끝난 뒤 틱 없음 EC-T33, 무한 반복 열쇠 VM-T43·T44·SIM-T51, 감지 설명 DBG-T10(§2.1 U3·U4가 인용) — 이 케이스는 실제 씬 연결만 본다 |
| IT-CE-14 | `test_presentation_completes_within_nominal` | 실제 `BoardPresenterAdapter`·속도 1.0, 이벤트 종류마다 명령 1개: 이동·점프·회전·기다리기·상호작용(줍기·스위치·NPC·할 것 없음)·막힘·높이 막힘·컨베이어 1·2·3칸·떨어짐·연료 소진(매개변수) | `present()` → `presentation_completed`까지 진행한 프레임 시간 합 ≤ CODING_ENGINE LIM-T6 표(단위 명령 600 ms · 떨어짐·연료 소진 1500 ms · 컨베이어 칸마다 +500 ms). 장식(별·먼지)은 완료 뒤에 남아도 됨. **R3 AR3-009 보증의 화면 쪽 전제** — 애니메이션 길이를 늘리면 이 케이스가 먼저 실패한다 |
| IT-CE-15 | `test_headless_time_bounds_screen_time` | W1 스테이지마다 3별 기준 해답(스테이지 열거): 실제 표현으로 속도 1.0·3.0, 프레임 33 ms(30 FPS)로 진행하며 컨트롤러 1배속 환산 누적을 기록 vs 같은 해답의 HeadlessRunner 누적 | 모든 해답·두 속도에서 **화면 누적 ≤ headless 누적**(CE LIM-T8), 이벤트열·최종 스냅숏 동일. 그래서 `SOLVE:<stage_id>` 통과 ⇒ 게임에서 `time_limit` 없음(AR3-009) |

### 3.5 IT-SM — Stage ↔ Mission 연동 (REQ-TEST-009 「미션 수락 → 스테이지 진입 → 성공 → 미션 완료·다음 미션 열림」)

`TestServices`(InMemorySaveStorage·InMemoryModuleSource — 기준 견본 또는 실제 `adventure_island`) + `HeadlessRunner` 결과를 StageManager에 넣음. **견본 자리(v0.7.13 — Queen D-078 Q-T1·CR-T2 단계 6 정리, 지금 트리 그대로 기록)**: 기준 견본은 **하나** — `tests/fixtures/modules/manifest_cases/sky_garden_min`(MODULE_SYSTEM §12.2의 `base/sky_garden_min` 자리 — `base/`는 만들지 않았고 P4-M 표 시험도 이것을 읽는다, P4-M N-M12) · 오류 표 구동기 = `tests/fixtures/modules/manifest_cases/module_case_table.gd`(class_name 없음 — 표 시험 5개가 preload, `delete`·`text_replace` 보충 연산 포함 — P4-T N-T04·N-T05). `tests/support/`로 옮기는 것은 선택(옮기면 preload 한 줄씩). P4 W1 대역 = `tests/support/p4_world_fixture.gd`, 견본 W2 = `tests/fixtures/modules/p4_w2/robo_factory`(§5.7 변형).

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| IT-SM-01 | `test_accept_mission_saves_state` | NPC 미션 수락 | 미션 `accepted`, `current_stage_id` = 첫 스테이지, 저장 쓰기 1 |
| IT-SM-02 | `test_enter_stage_from_mission` | 수락 뒤 `enter_stage` | StageSession 생성, 초안 있으면 복원 |
| IT-SM-03 | `test_success_advances_mission` | 미션 k번째 스테이지 성공 | `current_stage_id` = 다음, 미션 진행 중 |
| IT-SM-04 | `test_last_stage_completes_mission` | 마지막 스테이지 첫 성공 | 미션 `completed`, 미션 보상 1회, 다음 미션 열림 |
| IT-SM-05 | `test_failure_changes_nothing_but_attempts` | 실패 | 미션·지갑·XP·별 그대로, `attempts +1`(D-026) |
| IT-SM-06 | `test_stop_is_not_an_attempt` | 실행 중 Stop | StageResult 없음, 보상 0, `attempts` 그대로, `runs_total +1`(CE §12.3, U-CE-08) |
| IT-SM-07 | `test_replay_completed_mission_no_regression` | 완료한 미션의 스테이지 다시 성공 | 미션 상태 `completed` 유지 |
| IT-SM-08 | `test_world_unlock_follows_data` | `robo_factory` 해금 조건(데이터)을 충족하는 진행(도전 스테이지 s12 미완) / 충족 직전 진행 | 열림 / 닫힘(GAME_DESIGN §7.1, 도전 스테이지 불필요 — 조건 형식은 QD-7에 따라 GAME_DESIGN이 정함) |
| IT-SM-09 | `test_exit_stage_saves_draft_and_stops` | 실행 중 스테이지 나가기 | 초안 저장, 실행 세대 +1, 늦은 완료 무시 |
| IT-SM-10 | `test_mission_progress_survives_rebuild` | 저장 → 같은 저장소로 서비스 다시 조립 | 미션 상태·현재 스테이지 복원 |
| IT-SM-11 | `test_reward_idempotent_per_attempt` | ① 성공 보고서 하나를 StageManager에 두 번 전달(테스트가 같은 `run_concluded(report)`를 다시 냄 — ARCHITECTURE §5.14.5 ST-5) ② 성공 저장 직후(결과 연출 전) 서비스 폐기 → 같은 저장소로 다시 조립 → 같은 스테이지 재진입 | ① 별·코인·XP·미션 진행 **1회만**(시도 ID 멱등 — QD-12) ② 다시 지급 0, 성공 기록 1개. **R3 AR3-004 회귀**(CODING_ENGINE EC-END3) |

### 3.6 IT-MR — Module Registry 연동 (REQ-TEST-010 「모듈 스캔 → 검증 → 등록 → 월드 선택 표시 → 로드」)

MODULE_SYSTEM이 정한 통합 케이스(MT-005 번역 등록·MT-006 단독 부팅·MT-008·MT-080 훅·MT-046/MT-156 진입 실패 복귀·MT-150 격리 후 메뉴까지·MT-155 빈 모듈 폴더)는 **같은 suite에서 그 ID로 돈다**(재정의하지 않음). 이 문서는 흐름 연결만 더한다.

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| IT-MR-01 | `test_boot_to_world_map_cards` | 실제 `res://modules`(Phase 5부터 4개, 리허설 루트면 +1) | WorldMap 화면 카드 수 = 등록 수, 순서 = `map.order` → `module_id`(MS §5.3) |
| IT-MR-02 | `test_enter_world_loads_hub_then_releases` | W1 진입 → 허브 마커 확인 → W2 진입 | W1 허브 인스턴스화·마커 부착 / W2 진입 뒤 W1 `entry_scene` 경로 `ResourceLoader.has_cached` = false(B5-E6), ResourceManager `world:adventure_island` 범위 비어 있음 |
| IT-MR-03 | `test_world_round_trips_stable` | W1↔W2 왕복 10회(headless) | 검사점 `node_count` 동일, 고아 0, `static_mem` 증가 ≤ 8 MiB(PERFORMANCE_PLAN §1.1) |
| IT-MR-04 | `test_registry_frozen_after_boot` | 부팅 뒤 `register()` 시도·조회 | 등록 거부, 화면은 읽기 전용 조회만 |
| IT-MR-05 | `test_r3_scriptless_scene_never_executes_on_real_tree` | **R3-E1 원본**(`ARCH_REVIEW.md` — AnimationPlayer `autoplay` + `method` 트랙, AnimationTree `advance_expression`; 견본 = MODULE_SYSTEM MT-180의 `exec_method_track.tscn`)을 엔트리 씬으로 가진 고정 견본 모듈 루트 + **실제 `/root`에 표지 노드**(`BokoFixtureVictim`)를 둔 채 디버그 프로필로 부팅 → 메인 메뉴 → 월드맵 → (견본 모듈 카드가 없음을 확인) | 그 모듈 `quarantined`·월드맵 카드 0, 보고서 코드 집합 = MT-180 기대 코드 집합, 표지 노드 메타 0(`has_meta` false — 씬 밖 메서드 호출 0), 그 씬 경로 `ResourceLoader.has_cached` false(로드 0), BokoLog ERROR = 격리 기록만. MT-180(검사기 단위)·MT-188(월드 진입 재확인)을 **실제 씬 트리·실제 파일**로 잇는 흐름 케이스(QD-14). **견본(v0.7.13 — Queen D-084 Q-G3 기록)**: `tests/fixtures/modules/p4_exec/exec_world`(견본 W2를 이름만 바꾼 깨끗한 모듈 + 엔트리 씬 = `scenes_exec/exec_world/scenes/hub.tscn` 텍스트 그대로 + NPC 마커 — P4-G N-G09). MT-188의 `scenes_exec/exec_world`와 따로 둔다: 이 케이스는 "보고서 코드 집합 = MT-180 기대 집합"을 보므로 스테이지·로캘 오류가 섞이지 않는 모듈이 필요하다(P4-K N-K14가 보안 견본 10개의 manifest·world·stages·locales를 이 견본 사본으로 맞춰, 지금은 둘 다 부팅에서 보안 코드만 남는다 — 합치기는 선택) |

### 3.7 IT-SL — Save/Load 연동 (REQ-TEST-011 「플레이 진행 → 저장 → 재실행 → 불러오기 후 화면·진행 상태가 같다」)

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| IT-SL-01 | `test_progress_round_trip_through_rebuild` | W1 s01~s03를 기준 해답으로 진행(실제 `FileSaveStorage`, 테스트 루트) → 서비스 폐기 → 같은 루트로 다시 조립 | 별·코인·XP·미션·초안·업적·통계 동일 |
| IT-SL-02 | `test_screen_state_restored_on_continue` | `last_location {adventure_island, NpcLumi}`(W1 NPC 마커 — `adventure_island.md` §2.2·§3, v0.7.10 정정), 설정 `locale en`·`ui_scale 1.25` | "이어 하기" → 그 허브·그 마커, 언어·배율 적용 |
| IT-SL-03 | `test_draft_restored_on_stage_enter` | 초안이 있는 스테이지 진입 | 프로그램 `to_dict()` = 저장된 초안 |
| IT-SL-04 | `test_quit_request_saves_synchronously` (창 모드) | `NOTIFICATION_WM_CLOSE_REQUEST` | 종료 전 저장 파일 갱신(수정 시각) |
| IT-SL-05 | `test_corrupt_primary_recovered_end_to_end` | 디스크의 `slot_1.json` 깨뜨림 | 부팅 → bak 사용, 보호자용 토스트 이벤트, 손상본 보관 |
| IT-SL-06 | `test_settings_corrupt_progress_intact` | `settings.json` 깨뜨림 | 설정 기본값, 진행 그대로 |
| IT-SL-07 | `test_each_of_seven_items_persists` (P6) | 원문 §11.1 7항목을 게임 흐름으로 하나씩 바꿈(표 구동 7행) | 다시 조립 뒤 각각 복원(REQ-PROC-162) |
| IT-SL-08 | `test_kill_mid_session_recovers` (P6) | 바깥 하네스가 플레이 중 프로세스를 강제 종료(`tests/integration/save/kill_harness.sh`) → 다시 실행 | 마지막으로 확정된 상태로 시작, 손상 0 |
| IT-SL-09 | `test_quit_during_ending_then_relaunch` (P4) | 스테이지 성공 → **결과 연출(ENDING) 중** `GameManager.request_quit()`(창 모드 변형은 `NOTIFICATION_WM_CLOSE_REQUEST`) → 같은 저장 루트로 다시 조립 | 그 스테이지 성공·별·코인·XP·미션 진행이 **있음**, 보상 1회, 저장 손상 0(QD-12 — 확정·저장이 연출보다 먼저, `flush` 후 종료). **R3 AR3-004 재현**(v0.3 설계로는 성공이 기록되지 않음) |
| IT-SL-10 | `test_kill_during_ending_then_relaunch` (P4) | 바깥 하네스(`kill_harness.sh` — IT-SL-08과 같은 것)가 성공 저장 로그 줄(`save` 범주 INFO, 사유 `stage_success`) 직후·결과 연출 중에 프로세스를 SIGKILL → 다시 실행 | 성공 기록 있음, 손상 0(원자적 저장 — ADR-0007), 보상 중복 0 |
| IT-SL-11 | `test_second_instance_refused` (P1) | **R3 AR3-005 재현**(아이콘 두 번 누르기): 바깥 하네스(`tests/integration/save/instance_harness.sh`, 외부 타임아웃)가 테스트 저장 루트로 인스턴스 A를 부팅해 메인 메뉴에 둔 채 B를 실행 | B: BOOT_ERROR "보코가 이미 켜져 있어!"(`core.ui.notice.already_running`) 표식 줄 뒤 스스로 종료, B가 BoKo 파일 — `slot_1.json`·`.tmp`·`.bak`·`settings.json`·`logs/boko.log`·`boko.lock/owner.json` — 에 쓴 바이트 0(크기·수정 시각 불변 — LK-5), **`user://logs/`에 새 파일·이름 바뀐 파일 0**(엔진 파일 로그는 프로젝트 설정으로 꺼져 있다 — ARCHITECTURE §12.1·PS-T15. v0.3 기대값 "로그 파일에 쓴 바이트 0"은 엔진 `godot.log`를 다루지 않아 거짓 실패였다: 켜 두면 B가 시작하며 A의 열린 `godot.log`를 `godot<시각>.log`로 돌린다 — ARCHITECTURE G-16, R3 AR3-104). 그 밖 `user://` 변화(창 모드 엔진 캐시 등 — ARCHITECTURE U-AR-22)는 판정하지 않고 하네스가 목록으로 기록한다, `user://boko.lock/owner.json`의 `token`은 A의 것 그대로, A는 이후 저장·종료 정상(QD-13). 실물 잠금 동작(디렉터리 배타 생성 G-12)은 macOS P1, **Windows·Linux는 P8 그 OS 기기**(없으면 판정 불가 — SD-T24와 같음) |
| IT-SL-12 | `test_stale_lock_reclaimed_end_to_end` (P1) | 실제 파일: ① `boko.lock/owner.json`의 `refreshed_unix`를 40 s 전으로 심고 부팅 ② 디렉터리만 있고 `owner.json` 없음 ③ A를 강제 종료(IT-SL-08 하네스) → 35 s 뒤 다시 부팅 ④ `refreshed_unix`를 2분 **뒤**(시계 되돌림)로 심고 부팅 | ①~④ 모두 잠금 회수(`acquired_stale`, WARN 1) → 정상 부팅·저장(아이가 "켜지지 않는 게임"을 겪지 않음, LK-3·LK-4). 대조: `refreshed_unix` 5 s 전 → `held`(거부). PID는 판정에 쓰지 않음(LK-3 — G-11) |
| IT-SL-13 | `test_equipped_cosmetic_shown_in_explore_and_puzzle` (P6) | 실제 `FileSaveStorage`(시험 루트): 상점에서 모자를 사서 입고 몸 색을 고름 → 허브(탐험) 진입 → 퍼즐 진입 → 서비스 폐기 → 같은 루트로 다시 조립 → 허브 · 퍼즐 | 허브 보코와 퍼즐 보코의 리그에 같은 꾸미기 노드·색(`get_loadout()` 슬롯마다 — `presentation/characters/loadout_resolver.gd`), 다시 조립 뒤에도 같음(저장 `character.equipped`). **v0.7.25(Queen D-116 CR-I0-11)**: 허브 · 퍼즐이 리그를 만들 때 장착을 입히므로 이 시험은 **제품 리그를 그대로** 잰다(시험이 입히기를 대신 부르던 단계 1b 꼴은 없앰). 견본 저장의 시작 코인 = 견본 코인 + 부팅 때 새로 풀린 업적의 보상 코인(불러온 직후 업적 평가 — ARCHITECTURE §5.14.10 PS-5) — 산 뒤 값은 그 시작에서 센다 (REQ-PROG-008, REQ-SAVE-007) |
| IT-SL-14 | `test_bell_pickup_saved_and_counted` (P6) | `hub.collectibles`가 있는 월드(G-1′ 뒤 release 월드, 그 전에는 시험 전용 표본 모듈 — `modules/` 밖): 방울 하나 줍기 → 다시 조립 → 같은 방울 다시 줍기 → 나머지 줍기 → 네 월드 32개째 | 첫 줍기 = 코인 +5 · `progress.worlds[id].hub_collectibles`·`stats.hub_collectibles_total` +1이 저장됨(`save_now(&"collectible_picked")`), 다시 줍기 = 0, 그 월드 마지막 방울 = 보너스 +30 한 번(꾸미기 없음), 32개째 = `core.ach_bells_all` 1회 + 알림 1회. 읽기 전용 저장 = 줍지 않음 (REQ-PROG-009, REQ-PROG-010) |

### 3.8 IT-LO — Localization 연동 (REQ-TEST-012 「언어 전환 시 열린 화면·모듈 텍스트 갱신, 키 누락 0」)

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| IT-LO-01 | `test_switch_updates_open_screen` | 메인 메뉴 열린 채 ko → en | 모든 Label·Button 문장이 바뀜, 키 모양 문자열(`^[a-z0-9_]+(\.[a-z0-9_]+)+$`)이 보이는 글자 0 |
| IT-LO-02 | `test_switch_updates_module_texts` (P4) | 허브·미션 패널 열린 채 전환 | 모듈 문장(`adventure_island.*`) 갱신 |
| IT-LO-03 | `test_switch_during_run_no_effect` | 실행 중 전환 | 명령열·결과 동일(ARCHITECTURE §6.6), 말풍선 문장만 갱신 |
| IT-LO-04 | `test_locale_persisted_and_applied_on_boot` | en 선택 → 다시 조립 | en으로 시작 |
| IT-LO-05 | `test_fallback_order` | ko에만 있는 키를 en에서 / 둘 다 없는 키 | ko 문장(대체 순서 현재 → en → ko → 키 — ARCHITECTURE §5.7) / 키 그대로 + 경고 로그 |
| IT-LO-06 | `test_ui_tour_no_raw_keys` (창 모드) | 화면 19종 순회 ko·en | 보이는 글자에 키 모양 0 |
| IT-LO-07 | `test_core_catalog_completeness` | `localization/ko`·`en` | 키 집합 같음, 자리표시자 같음(L10N-T01·T02의 통합판 — 실제 등록 뒤 `tr()`로) |
| IT-LO-08 | `test_pseudo_locale_xx_no_overflow` (창 모드) | 의사 로캘 `xx`(문장 1.4배·악센트) | UX-A03 기하 검사 실패 0 |
| IT-LO-09 | `test_read_aloud_fake_port` (P6) | 시험 대역 `tests/support/fake_speech_port.gd`(ARCHITECTURE §5.8.1): ko 음성 있음 / 음성 0 / `AppServices.speech = null` · 미션 패널 「🔊」 누름 · ko → en 전환 뒤 누름 · 화면 닫기 · 창 포커스 잃음 | 음성 있음 = `speak(화면의 번역 문장, 로케일, 음량)` 1회, en 전환 뒤 en 문장 · 닫기·포커스 잃음 = `stop()` · 음성 0·null = 버튼 숨김(`visible` false, 자리 비움) · 시험 동안 네트워크 노드(HTTPRequest 등) 0 (REQ-UI-809) |

- **IT-LO-08 판정 상태(v0.7.1 — 수정 라운드 F-10, Queen D-046 Q-E6)**: 계획 ID = **실제 화면 기하 검사**(`tests/ui/test_shell_windowed.gd`, W1 창 모드 — Phase 1 화면 13 상태 × 1920×1080·1280×720, 의사 로케일 `xx`). 와이어프레임 상자 대체 배치는 ID 없는 보조 검사(`test_pseudo_locale_wireframe_boxes_no_overflow`, `tests/integration/localization/test_localization_flow.gd`). P1 판정 기준은 넘침·버튼 겹침·버튼 64 px — UX-A03의 나머지(글자 수 상한 UX-A07·줄 수·기준 그림)와 화면 19종은 그 화면이 생기는 Phase에 같은 순회로 더한다. 이름 칸의 "(창 모드)"가 실행 모드 표기다(§5.2 — R3은 W1 XML에서 찾는다). 아래 v0.7 문단은 단계 1 기록:
- **IT-LO-08 판정 상태(v0.7, D-044 D44-4)**: Phase 1 단계 1은 화면이 없어 실제 TranslationServer `xx` + 동봉 글꼴로 **와이어프레임 크기 상자**(WF-02 버튼·WF-11 탭·카드·WF-14 확인 상자·토스트·로딩·WF-10 일시정지 — UI_UX_SPEC §7.4 크기 토큰)에 넣어 잰 **대체 배치**로 통과했다 = **부분 통과**. 화면 기하 검사를 대신하지 않는다 — Phase 1 화면(메인 메뉴·설정·시험 씬·일시정지·안내 상자·토스트)을 실제 테마로 같은 경로(`register_pseudo_locale()` + `set_locale("xx")`)에서 재는 검사를 더해야 완전 통과. 제품명·핵심 메시지처럼 모든 로케일에서 같은 고정 문자열은 늘리지 않은 원문 길이로 잰다(UI_UX_SPEC §9.3 L-5 허용 목록).

### 3.9 LK — 씬 전환 누수 · ES — 실행 안전 처리

**LK** (`tests/integration/scene/test_scene_transition_leaks.gd`, headless. 지표 정의는 PERFORMANCE_PLAN §1.2 — B5-E2 모니터. **v0.7 Phase 1 실제 위치**: LK-T08·T09 = `tests/unit/infrastructure/resource/test_resource_manager.gd`(ResourceManager 단위 검사), LK-T10 = `tests/unit/application/event/test_event_manager.gd` — 판정 R1~R3은 파일 위치를 보지 않는다)

| ID | 이름 | 입력 | 기대 | Phase |
|---|---|---|---|---|
| LK-T01 | `test_menu_scene_menu_no_residual_nodes` | 부팅 → 메인 메뉴 → 시험 씬 → 메인 메뉴 | 이전 씬 인스턴스 `is_instance_valid` false, `node_count` = 처음 메뉴 값, `orphan_nodes` 0 (REQ-PROC-112) | P1 |
| LK-T02 | `test_hub_puzzle_hub_cycles` | 허브 → 퍼즐 → 허브 10회 | 2회차 이후 검사점 `node_count`·`object_count` 동일. **측정 전 예열(v0.7.13 기록 — P4-I1 묶음 D, 기준·허용 오차 불변)**: 앞 시험이 남긴 트리 타이머(퍼즐 성공 배너 → 보상 지연 1.2 s)가 측정 창 안에서 울려 `object_count`가 정확히 1 줄던 것 → 측정 전 배너 시간 + 0.3 s 기다림. 제품 쪽 근본 고침(지연을 화면에 묶기 — ARCHITECTURE §7.4 SC-5, P4-I1 CR-I1-1)이 들어가면 예열을 지운다. v0.7.14: 고침 들어감(P4-FP — 보상 지연 = 화면 자식 Timer, D-088) · 예열 지우기 = P4-FT 후속(CR-FP4) | P4 |
| LK-T03 | `test_event_bus_connections_restored` | 화면 열고 닫기 | EventManager 모든 시그널 `get_connections().size()` 합 = 전 (REQ-ARCH-024) | P1 |
| LK-T04 | `test_world_switch_releases_scope` | A → B | A 전용 경로 `has_cached` false 전부(PERF-008) | P4 |
| LK-T05 | `test_ui_stack_push_pop` | 화면마다 push/pop 20회 | `node_count`·연결 수 복귀 | P1 |
| LK-T06 | `test_tweens_die_with_nodes` | 퍼즐 실행 중 씬 해제 | `get_tree().get_processed_tweens()`에 해제된 노드의 트윈 0, 오류 0(ARCHITECTURE §6.4) | P3 |
| LK-T07 | `test_hidden_and_offscreen_not_processing` | 가려진 UI 화면, 화면 밖 NPC | `can_process()` false(PERF-007, PERFORMANCE_PLAN OFF-1·2) | P4 |
| LK-T08 | `test_resource_manager_cache_hit` | 같은 경로 두 번 요청 | 같은 인스턴스, 실제 로드 1회(REQ-PERF-005) | P1 |
| LK-T09 | `test_release_scope_drops_refs` | `release_scope` | 범위 비움, 경로 `has_cached` false | P1 |
| LK-T10 | `test_lambda_subscription_probe` | 람다로 연결한 객체 해제 | **실측 시험**(ARCHITECTURE U-AR-11): 연결이 남는지 기록 → 남으면 계층 검사에 람다 구독 금지 규칙 추가 근거. **v0.7 실측 결과(4.7.2)**: 메서드 Callable·Node 안 `self` 람다 = 0, `self`를 안 쓰는 Node 안 람다·바깥 람다·RefCounted 안 `self` 람다 = **1(남음)** → ARCHITECTURE §4.4 규칙 확인(D-044 D44-6, 정적 규칙 채택은 Queen) | P1 |
| LK-T11 | `test_long_transition_cycles_return_to_baseline` | **긴 반복**(v0.7.29 — Queen D-127 Q-PA7-3, PERFORMANCE_PLAN §8 PT-05 L-1~L-3 · L-6의 headless 정확 판정 몫). 파일 `tests/integration/scene/test_long_cycle_leaks.gd`(새 — 단계 1 P7-L이 쓴다, 스텁 없음). 셸 = 시험 지원 P4Shell(실제 모듈 · 실제 SceneManager 전환), 모듈 = 실제 `res://modules` 출시 네 월드(sky_garden 견본 제외), 저장 = 네 월드가 열린 상태(기존 견본 저장 또는 공개 API로 만든 진행 — 내부 필드를 꾸미지 않는다, VR-2). **1바퀴** = 월드맵 → 월드 k 허브 → 첫 스테이지 진입 → 허브로 나옴 → 월드맵을 지도 순서 네 월드로(허브 ↔ 퍼즐 + 월드 전환), **N = 8바퀴**. 검사점 = 바퀴 끝 월드맵 대기(전환 끝 + 정착 프레임 뒤) | 1~2바퀴 = 예열(판정 안 함 — L-1만 셈), 기준 = **3번째 바퀴 끝** 검사점. **L-1** 모든 검사점 `orphan_nodes` = 0 · **L-2** 3~8바퀴 검사점 `node_count` = 기준 · **L-3** `EventManager.connection_count()` = 기준 · **L-6** `resource_count` = 기준 — 모두 **정확 일치**(허용 오차 0, headless라 렌더 · 드라이버 몫 없음). 회차 안에서는 단언하지 않고 값을 모아 끝에 한 번에 단언한다(LK-T02 꼴 — 실패 메시지에 바퀴별 값 표). 시간 한도: 처음 `timeout` = 600000 ms(추정 실행 ≤ 120 s — 첫 실측 뒤 §4.1 실측 × 5 규칙으로 고친다 — 문서 · 시험 인수를 같은 커밋에서). **v0.7.30 — 실측 87.0 ~ 87.9 s(P7-L · CI `huy9`) × 5 = 440 s < 600000 ms라 그대로 둔다.** 저장 준비(P7-L N-L06): 픽스처 `p4_w1_through_s10.json`(W1 s10까지) + **제품 흐름**(공개 API · ★3 기준 해답)으로 W1 나머지 · W2 · W3를 다음 월드가 열릴 때까지 깬다(VR-2 — 저장 문서를 손으로 고치지 않음). 첫 진입 컷신 · 안내는 `progression.mark_world_entered` · `P4Shell.mark_stage_guides_seen`으로 건넌다. 바퀴 = 월드맵 → 허브 → 첫 스테이지 → 허브 → 월드맵(출시 네 월드) 8바퀴, 기준 = 3바퀴 끝. L-4 · L-5(메모리 기울기 · 끝 − 기준)는 여기서 보지 않는다(실제 기기 2 h 측정 PT-05 몫) | P7 |

**ES** (`tests/integration/coding/test_execution_safety.gd` — REQ-EXEC-022 상황 목록, ARCHITECTURE §6.6, UI_UX_SPEC §6.13)

| ID | 이름 | 입력 | 기대 |
|---|---|---|---|
| ES-T01 | `test_pause_menu_during_run` | 실행 중 일시정지 메뉴 → 닫기 | VM 정지·트윈 정지(`paused`), 이어서 같은 결과 |
| ES-T02 | `test_focus_loss_auto_pause` | 포커스 잃음(설정 켬) | PAUSED, 복귀 시 사용자 재개 필요 여부 = 설계대로 |
| ES-T03 | `test_exit_to_hub_during_run` | 실행 중 "월드로 돌아가기" | stop → 초안 저장 → 씬 해제, BokoLog ERROR 0 |
| ES-T04 | `test_quit_request_during_run` | 실행 중 앱 종료 요청 | stop → 저장 → 종료, 손상 0 |
| ES-T05 | `test_window_resize_during_run` (창 모드) | 실행 중 창 크기 3번 변경 | SubViewport 크기 갱신(100 ms 디바운스 — ADR-0020), 실행 결과 동일 |
| ES-T06 | `test_button_mashing_fuzz` | 고정 시드 200회 무작위 Run·Step·Stop·Reset·Restart·Pause | 허용 안 된 전이는 무시+로그, 오류 0, 끝 상태 일관(보드 = 시뮬레이션) |
| ES-T07 | `test_edit_locked_while_running` | 실행 중 블록 끌기 | 거부 + "멈추고 고쳐 볼까?" 키 이벤트, 프로그램 불변 |
| ES-T08 | `test_speed_change_during_run` | 0.5 → 3.0 | 다음 표현부터 반영, 결과 동일 |
| ES-T09 | `test_endless_program_keeps_ui_responsive` | 명령 없는 `repeat_forever` | 실행 중 프레임당 VM 단계 ≤ `frame_step_budget`, 입력 처리 지연 1프레임 이내, `step_limit`로 끝남, 크래시 0(REQ-PROC-135) |
| ES-T10 | `test_pause_menu_leave_completes_transition` | **R3 AR3-003 재현**: 퍼즐 실행 중(걷기 표현 도중 포함) Esc → 일시정지 메뉴 → "섬으로" / "월드맵" / "메인 메뉴"(매개변수 3) + 허브 일시정지 → "메인 메뉴"(P4) | ① `SceneManager.transition_finished` 도착(외부 타임아웃 안 — 로딩 화면 영구 정지 0) ② 끝난 뒤 `get_tree().paused == false` ③ 호출 순서 기록 = 오버레이 닫힘 → `stop()` → `close()` → 트리 일시정지 해제 → `SceneManager.request()`(T14 순서, QD-11) ④ 컨트롤러 CLOSED·stop 보고서 1개 ⑤ 퍼즐 화면 노드 잔존 0·고아 0·BokoLog ERROR 0 |
| ES-T11 | `test_long_pause_during_presentation_no_timeout` | 걷기 표현 도중 일시정지 메뉴를 10 s 열어 둠(씬 러너 프레임 진행 + `FakeClock`) → 닫기 | `presentation_timeout` 로그 0, `sync_to` 0(보코 순간 이동 없음), 같은 명령열·최종 스냅숏, 시간 한도 누적에 10 s 없음, 닫은 뒤 PAUSED{menu}에 갇히지 않음(CE EC-W2·§6.2 WAITING `resume`) — AR3-003 수정 제안 ④ 그대로 |
| ES-T12 | `test_shell_keeps_processing_while_tree_paused` (P1) | 시험 씬(`GameManager.open_test_scene()`)에서 일시정지(T14) → 트리 정지 상태에서 노드별 `can_process()` 확인 → "메인 메뉴" | ARCHITECTURE §7.1 `process_mode` 표 그대로 — `App`·`Main`·`SceneManager`·`UIRoot`·`OverlayRoot`·`InputManager`·`AudioManager`·`DebugRoot`는 `can_process()` true, `ContentRoot`·`PuzzleStage`는 false(QD-11), 메인 메뉴 전환 완료(스레드 로딩 결과 폴링이 멈추지 않음), `paused == false`로 끝남. 트리 일시정지를 켜고 끈 주체 = GameManager 쪽 한 곳뿐(퍼즐·시험 화면의 `get_tree().paused` 쓰기 0 — **바깥 관찰**(v0.7.1 수정 라운드 B-07): 매 프레임 `get_tree().paused` = GameManager PAUSED 겹침, 트리 일시정지가 실제로 바뀐 순간(PAUSABLE 탐침 노드의 `NOTIFICATION_PAUSED`/`UNPAUSED`)마다 Main 적용 기록과 짝 — 별칭으로 쓴 트리 일시정지도 잡는다. 관찰자 판별력은 ID 없는 보조 `test_pause_watch_catches_a_second_tree_pause_writer`) |
| ES-T13 | `test_success_saved_before_outcome_presentation` (P4) | 목표 도달 → ENDING 진입 직후(결과 연출 첫 프레임) 저장소·진행 확인 | `save_now(&"stage_success")` 쓰기 1회가 **연출 완료 전에** 끝나 있음, 저장 파일에 별·코인·XP·미션 진행 반영, `stage_evaluated` 1회 — CE EC-END1(`run_concluded` → 평가·저장 → 연출) |
| ES-T14 | `test_leave_during_ending_keeps_success` (P4) | 성공 연출 중 ① Esc → 일시정지 메뉴 → "섬으로" ② 뒤로 버튼 ③ Stop·Reset·Restart 연타(고정 시드 20회) | 같은 저장 루트로 다시 조립한 서비스에서 그 스테이지 성공 기록·별·보상 **1회**, 초안 보존, 결과 화면 상태 일관(EC-END2) — **R3 AR3-004 재현**(v0.3 설계: ENDING의 `close()`가 보고서 없이 CLOSED) |
| ES-T15 | `test_break_reminder_deferred_during_run` (P6) | 파일 `tests/integration/ui/test_break_reminder.gd` · `FakeClock` · `parental.break_reminder_min = 20`: ① 퍼즐 편집 중 20분 ② 퍼즐 실행 중 20분이 지나고 실행이 끝남 ③ 다른 모달(보상)이 떠 있는 동안 ④ 간격 0 ⑤ 메인 메뉴에 머문 시간 | ① `break_reminder` 모달 1회(`{minutes: 20}`) ② 실행이 끝날 때까지 안 뜨고 끝난 뒤 1회 · 실행 결과·명령열 그대로 ③ 모달이 닫힌 뒤 1회 ④ 안 뜸 ⑤ 세지 않음 · 「계속하기」 = 닫고 시계 다시 시작, 강제 종료 0. **v0.7.25(Queen D-119 BUG-0076, Core 0.3.1)**: ③의 "다른 모달"에 UIManager 스택 밖 겹창(새 블록 카드 · 코치 말풍선 · 허브 대화 · 미션 패널 · 컷신)도 든다 — 각 겹창이 열린 동안 안 뜨고 닫힌 뒤 1회(변이: 기다림을 끄면 실패해야 함) (REQ-SAFE-803, UI_UX_SPEC §2.1 "P6 새 화면 4") |

### 3.10 PS — 프로젝트 설정·정적 규칙 · L10N — Core 카탈로그

**PS** (`tests/unit/tools/test_project_settings.gd` — `ProjectSettings`·`export_presets.cfg`·파일 목록을 읽음, headless, P1)

**설정 값 판정 규칙**(v0.5, ARCH_REVIEW §7 AR3-204): 실행 중 설정 **값**은 `ProjectSettings.get_setting_with_override(name)`으로 판정한다 — `get_setting()`은 기능 덮어쓰기(`<name>.pc`·`<name>.windows` 같은 기능 태그 키)를 반영하지 않아, 덮어쓰기 키가 빠진 고장 설정에서도 기대값을 돌려준다(V1-E5: `.pc` 키를 뺀 설정에서 `get_setting("debug/file_logging/enable_file_logging") == false`인데 `get_setting_with_override(…) == true`이고 엔진은 실제로 `godot.log`를 썼다). 값을 읽는 PS-T02·T03·T04·T09·T10·T13·T15 모두 이 규칙을 따른다. 덮어쓰기 키 자체가 있는지·없는지는 `project.godot` 텍스트로 본다(PS-T02 "덮어쓰기 0", PS-T15 "두 키 모두").

| ID | 이름 | 기대 | REQ |
|---|---|---|---|
| PS-T01 | `test_engine_version_pinned` | `Engine.get_version_info()` = 4.7.2 stable, 해시 `ed1daf0bf`(CI C0와 이중 확인) | PLAT-004·901 |
| PS-T02 | `test_renderer_compatibility_everywhere` | `rendering/renderer/rendering_method`·`.mobile` = `gl_compatibility`, 플랫폼 기능 태그 덮어쓰기(`rendering_method.<feature>`) 0 | PLAT-006 |
| PS-T03 | `test_gdunit_reporting_strict` | `gdunit4/report/godot/push_error = true`, `gdunit4/settings/test/flaky_check_enable = false`(B5-T4 — GdUnit4 6.2.3 실제 키, v0.6 정정) | TEST-901 |
| PS-T04 | `test_typed_warnings_as_errors` | `debug/gdscript/warnings/untyped_declaration = 2`, `unused_variable = 2`(+ Phase 1 확정 목록), `directory_rules`에 `res://addons: 0` | PLAT-901, D-001 |
| PS-T05 | `test_core_version_matches_project` | `CoreInfo.CORE_VERSION` = `application/config/version` | ARCHITECTURE §12 |
| PS-T06 | `test_only_app_autoload` | `[autoload]`에 `App` 하나 | D-029 |
| PS-T07 | `test_export_filters` | 프리셋 `include_filter`가 모듈·로케일·Core 데이터 JSON 경로를 좁혀 포함, `exclude_filter`에 `tests/*`(벤치 프리셋은 `tests/performance/*` 포함 — PERFORMANCE_PLAN §2.2), `tools/*`, 테스트 애드온 | ARCHITECTURE §10.2 |
| PS-T08 | `test_third_party_ledger_complete` | **v0.7.7(Queen D-056 C-13 — Q-2)**: `addons/**`와 `assets/**`의 모든 파일(`.import`·`.uid`·`.gitkeep` 제외)이 `assets/THIRD_PARTY.md` 표 행 **또는** 같은 파일의 "자체 제작" 목록(경로 접두어 허용 — 예: 블록 아이콘 `assets/ui/icons/blocks/`)에 있다. 기존 오디오 대장 시험(ID 없는 `tests/unit/presentation/procedural/test_core_sfx_keys.gd::test_every_third_party_audio_file_is_in_the_ledger`)은 그대로 둔다. (v0.7.3 구현 범위 기록: 그때는 `addons/`·`assets/fonts/`만 봤다 — P2-A N-A12). **v0.7.25(Queen D-119 BUG-0087, Core 0.3.1)**: 모듈 폴더(`modules/**`)의 배포 자산도 대장과 맞춰 본다 — 대장에 없는 배포 자산 = 실패. **v0.7.26(Queen D-120 — P6-F3 R-F3-2 · Q-F3-1)**: 구현 = CI C4 자산 검사의 대장 몫(`tools/development/asset_check_ledger.gd` — 위반 `ASSET_NOT_IN_LEDGER` · `LEDGER_ROW_DANGLING` · `LICENSE_NOT_EXPORTED`, 회귀 BUG-0087 · BUG-0084)이고 이 행의 시험 함수(`addons/` · `assets/`)는 그대로. 모듈 자산은 Core 대장 **또는** 그 모듈 대장 `modules/<id>/third_party.md`(선택 — MODULE_SYSTEM §2.1)에 있으면 통과 | PROC-903, D-013 |
| PS-T09 | `test_custom_user_dir` | `application/config/use_custom_user_dir = true`, 이름 `BoKo` | ARCHITECTURE §11.1 |
| PS-T10 | `test_import_etc2_astc_enabled` | `rendering/textures/vram_compression/import_etc2_astc = true` | ADR-0001 |
| PS-T11 | `test_test_directories_exist` | `tests/unit`·`integration`·`module`·`performance` 있음, 각 폴더에 suite ≥ 1(해당 Phase부터) | TEST-025 |
| PS-T12 | `test_no_provisional_project_name` | REQ-BRAND-002 가칭 폐기: 저장소 산출물(코드·데이터·씬·리소스·`project.godot`·`export_presets.cfg`·빌드 메타데이터·`docs/`)에서 옛 가칭 `genesis`(대소문자 무시) 0건. 허용은 **줄 단위**: ① `docs/_shared/ORIGINAL_SPEC.md`(원문 정본, 수정 금지) ② `docs/**/*.md`에서 같은 줄에 `REQ-BRAND-002` 또는 "가칭"(폐기 안내) 표시가 있는 줄. 코드·데이터·빌드 파일에는 허용 없음. 검사 도구 `tools/ci/check_brand.sh`(C4, 표식 줄 `BRAND_CHECK RESULT: PASS|FAIL hits=<n>` — ARCHITECTURE §12.1)를 고정 견본 `tests/fixtures/brand_check/`(`.gdignore` — 위반 줄·허용 줄·대소문자 섞인 줄)에 돌려 기대 목록과 같고, 실제 저장소 위반 0 | BRAND-002 |
| PS-T13 | `test_product_name_and_hidpi` | `application/config/name` = `BoKo – Coding Adventure`(= Core 카탈로그 `core.brand.product_name`의 값), `config/features`에 `"4.7"`, `display/window/dpi/allow_hidpi = true`(ARCHITECTURE §12.1, ADR-0025 결정 7) | BRAND-001, PLAT-004 |
| PS-T14 | `test_input_map_matches_adr` | `[input]` 액션 집합 = ADR-0026 결정 4 표(기대값 표 `tests/unit/tools/expected_input_actions.json` — ADR 표를 옮긴 것, 표가 바뀌면 함께 고침)와 같음, 액션마다 키 또는 마우스 이벤트 ≥ 1, **게임패드 이벤트(`InputEventJoypadButton`·`InputEventJoypadMotion`) 0** — Godot 기본 `ui_*` 액션 포함(ADR-0026 결정 7, OD-12) | UI-901, D-016 |
| PS-T15 | `test_engine_file_logging_off` | `project.godot` 텍스트에 `debug/file_logging/enable_file_logging=false` **와** `debug/file_logging/enable_file_logging.pc=false`가 둘 다 있고, 실행 중 **`ProjectSettings.get_setting_with_override("debug/file_logging/enable_file_logging") == false`**(기능 덮어쓰기 `.pc`를 적용한 실제 값 — v0.5 정정, ARCH_REVIEW §7 AR3-204: v0.4의 `get_setting()`은 덮어쓰기를 반영하지 않아 `.pc` 키가 빠진 고장 설정에서도 `false`였다, V1-E5), 그리고 격리 HOME의 하위 프로세스로 한 번 실행한 뒤 `user://logs/godot.log` **없음**(G-16과 같은 판정). 둘째 키가 빠진 견본 설정(`tests/fixtures/project_settings/file_logging_pc_missing.godot`)으로 임시 프로젝트를 만들어 같은 판정을 돌리면 → `get_setting_with_override == true`·`godot.log` 생김 → 이 검사가 실패 메시지를 낸다(데스크톱은 기본값 `true`가 이겨 계속 쓴다 — ARCHITECTURE G-16, R3 AR3-104) | PROC-113(LK-5) |

**L10N** (`tests/unit/localization/test_core_catalogs.gd` + `tools/development/i18n_check.gd` 자기 검증, P1)

| ID | 이름 | 기대 | REQ |
|---|---|---|---|
| L10N-T01 | `test_core_key_sets_equal` | `localization/ko/*.json` 키 집합 = `en` 키 집합 | L10N-001·002 |
| L10N-T02 | `test_core_placeholders_match` | 같은 키의 `{이름}` 자리표시자 집합이 ko·en 같음 | L10N-901 |
| L10N-T03 | `test_referenced_keys_exist` | 씬(`.tscn`)의 Control `text`·코드의 `tr("…")` 리터럴·`core.*` 데이터 키가 카탈로그에 있음 | L10N-002 |
| L10N-T04 | `test_hardcoded_text_detector` | `i18n_check.gd`를 고정 견본(`tests/fixtures/i18n_check/` — 하드코딩 문장 있는 씬·스크립트 / 없는 것)에 돌림 → 기대 위반 목록과 일치, 실제 프로젝트 위반 0 | L10N-003 |

(실패·검증 코드마다 문구가 있는지는 CODING_ENGINE DBG-T06, 글자 수 상한은 UX-A07, 폰트 글자 범위는 UX-A11, 모듈 로케일은 MT-130~137 — 인용. **v0.7**: UX-A11(P3)의 선행 구현 `tests/unit/localization/test_font_coverage.gd`(4케이스 — Pretendard ⊇ ko·en·xx 카탈로그 전체 글자, Jua ⊇ 한글 음절·ASCII, `FontVariation(Jua → Pretendard)` ⊇ 전체)가 P1부터 매 실행 돈다. 태그는 다른 담당·Phase의 ID라 달지 않았다 — UX-A11 담당이 P3에 이 파일에 달거나 옮긴다(P1-C N-C09).)

**LG** — 로그·보고서에 개인정보 없음 (`tests/integration/logging/test_log_privacy.gd`, ADR-0028 결정 5, P1. **v0.7 Phase 1 실제 위치**: LG-T02 = `tests/unit/infrastructure/logging/test_log_privacy_scanner.gd`, 검사기 = `tools/development/privacy_scan.gd`(class_name 없음 — LG-T01이 preload로 쓴다), 합성 견본 = `tests/unit/infrastructure/logging/fixtures/privacy_sample.log`)

| ID | 이름 | 기대 | REQ |
|---|---|---|---|
| LG-T01 | `test_logs_and_reports_have_no_personal_data` | `TestServices`(닉네임 `"테스트보코닉"`, 테스트 저장 루트) + 실제 `FileLogSink`로 부팅 → 저장 → 저장 실패 주입(`fail_next_write`) → 모듈 격리(깨진 견본 모듈) → `boot_error` 경로를 거친 뒤, 만들어진 로그 파일·`module_report.json`·`RunReport`/`BokoError`의 `to_dict()`·perf 표식 줄을 검사: ① 닉네임 문자열 0 ② OS 절대 경로 0(`/Users/`·`/home/`·`C:\Users\`·`ProjectSettings.globalize_path("user://")` 결과 — 경로는 `user://`·`res://` 형태로만) ③ OS 사용자 이름 0(테스트가 환경 변수에서 읽어 비교 — tests 계층이라 R-16 예외) | SAFE-001·905·902 |
| LG-T02 | `test_privacy_scanner_selftest` | LG-T01의 검사기를 고정 견본 로그(닉네임·절대 경로 3종·사용자 이름이 섞인 줄 + 깨끗한 줄)에 돌려 심은 줄을 모두 찾고 깨끗한 줄은 통과 — 검사기가 아무것도 안 잡는 거짓 통과 방지 | SAFE-001 |

### 3.11 LC — 계층 검사기 자기 검증 (`tests/unit/tools/test_layer_rules.gd`, ARCHITECTURE §2.4 "검사기 자체 검증", P1)

고정 견본 `tests/fixtures/layer_check/`(`.gdignore`)에 규칙마다 **위반 예 1개 + 통과 예 1개**를 두고 `layer_check.gd --root res://tests/fixtures/layer_check/<규칙>/`로 돌려 `LAYER_VIOLATION` 줄 목록을 기대값과 비교한다.

| ID | 규칙 | 위반 예 → 기대 |
|---|---|---|
| LC-T01 | R-1 `res://` 경로 리터럴 | domain 파일이 `preload("res://presentation/…")` → 위반 1 |
| LC-T02 | R-2 클래스 이름 참조 | application 파일이 `FileSaveStorage.new()`(infrastructure) → 위반 1 |
| LC-T03 | R-3 Autoload 이름 | domain에서 `App.` → 위반 1 / presentation에서는 통과 |
| LC-T04 | R-4 금지 식별자 | domain `Time.get_ticks_msec()`, `randi()`, `print()` → 위반 3 |
| LC-T05 | R-5 Node 상속 | infrastructure `extends Node` → 위반 1 |
| LC-T06 | R-6 `@tool` | core 파일 `@tool` → 위반 1 |
| LC-T07 | R-7 모듈 씬의 스크립트 참조 | 모듈 `.tscn`의 `[ext_resource type="Script"]` → 위반 1 |
| LC-T08 | R-8 `module_id` 문자열 | presentation에 `"adventure_island"` → 위반 1 / tests에서는 통과 |
| LC-T09 | R-9 모듈 `.gd` 위치·선언, `.cs`·`.gdextension` | `modules/x/assets/a.gd`, 선언 안 된 `scripts/b.gd`, `c.cs` → 위반 3 |
| LC-T10 | R-10 `class_name` 중복 | 같은 이름 2파일 → 위반 1. 견본은 §1.4의 위험 그대로: 제품 `core/application/coding/instant_presenter.gd`와 테스트 폴더 사본이 둘 다 `class_name InstantPresenter` → 위반 1 / 테스트 쪽 이름을 `RecordingPresenter`로 바꾼 견본은 통과 |
| LC-T11 | R-11 문자열 조립 `load` | core `load("res://" + x)` → 위반 1 / 예외 등록 파일은 통과 |
| LC-T12 | R-12 네트워크·외부 실행 | `HTTPRequest`, `OS.shell_open`, `OS.execute` → 위반 3(REQ-SAFE-901·801) |
| LC-T13 | R-13 `static var` | core `static var n := 0` → 위반 1 / `static func`·`const`는 통과 |
| LC-T14 | 표식 줄·감싸기 판정 | 검사기를 일부러 멈추게 한 견본(진입 함수 런타임 오류) → `check_layers.sh`가 시간 초과·표식 없음으로 **FAIL** |
| LC-T15 | 예외 등록 규칙 | `exceptions`에 `approved_by` 없는 항목 → 검사기 오류(예외 무효) |
| LC-T16 | R-14 편집기 → 실행 엔진 참조 금지(`forbidden_by_path` `res://presentation/editor/`, REQ-BLOCK-040, CODING_ENGINE AMP-9) + **(v0.7.9 — ARCHITECTURE v0.9.9 §2.4 R-14 ②, Queen D-065 C6-7)** 편집기·HUD의 월드 포트 받기 금지(`forbidden_calls_from` `res://presentation/editor/`·`res://presentation/hud/` `get_world`, `rule` R-14 — 이름 기준) | ① `presentation/editor/x.gd`가 `ProgramInterpreter` 생성·`BoardSimulation` 타입 표기·`CommandDispatcher` 참조·`ProgramWorldPort` 경로 → 위반 4 / 같은 파일이 `ExecutionController`만 부르면 통과 / `presentation/puzzle/`(편집기 밖)의 같은 참조는 이 규칙으로는 통과 ② 같은 ID 안의 견본 한 쌍(`lc_t16_world`): `presentation/editor/`의 `_session.get_world()` 호출·괄호 없는 참조 `_session.get_world`·이름 문자열 `call(&"get_world")`, `presentation/hud/`의 `session.get_world().evaluate_goals()` → 위반 4 / 디버거·세션 질의(`get_goal_status()`·`cloud_params()`·`get_step_info()`)와 비슷한 다른 이름(`get_world_3d()`·`get_world_environment`·변수 `world_size`) → 통과 / `presentation/puzzle/`(PuzzleStage — 3D 보드를 세션 월드에서 만든다)의 `get_world()` → 통과 |
| LC-T17 | R-15 모듈 처리 코드의 코드 문자열 실행 API 금지(`res://core/application/module/`·`res://core/infrastructure/module/`, MODULE_SYSTEM AP-2) | `Expression.new()`, `str_to_var(s)`, `bytes_to_var_with_objects(b)`, `JSON.to_native(v, true)` → 위반 4 / `JSON.to_native(v)`(둘째 인수 없음)·`JSON.to_native(v, false)`는 통과 / 경로 밖(`core/application/coding/`)의 같은 호출은 R-15로는 위반 아님(다른 금지는 ARCHITECTURE §2.3 표) |

| LC-T18 | R-16 OS 질의·분기 식별자는 `core/infrastructure/platform/**` 안에서만 + presentation 장면 직접 교체 금지(ARCHITECTURE v0.4 §2.3 표·§2.4, ADR-0024·0025) | `presentation/x.gd`의 `OS.get_name()`·`OS.has_feature("windows")`, `core/application/y.gd`의 `OS.get_locale()`, `presentation/z.gd`의 `get_tree().change_scene_to_file(…)`·`reload_current_scene()` → 위반 5 / `core/infrastructure/platform/`의 같은 OS 질의, presentation의 `OS.is_debug_build()`, `tests/`의 OS 질의는 통과 |
| LC-T19 | R-17 Mock 접두(`Fake`·`Recording`·`Scripted`·`InMemory`) `class_name`은 `tests/support/` 안에만(ARCHITECTURE v0.4 §4.5, QD-1) | `core/application/fake_clock.gd`의 `class_name FakeClock`, `presentation/recording_rig.gd`의 `class_name RecordingRig` → 위반 2 / 같은 클래스가 `tests/support/`에 있으면 통과 / `core/application/coding/`의 `class_name InstantPresenter`·`VirtualClock`(제품 대체 구현)은 통과 |
| LC-T20 | **R-1 v0.5 — 상대 경로를 풀어 판정**(QD-15 ①, ARCHITECTURE §2.4 알고리즘 3) | **R3-E3 원본**: `core/domain/sneaky.gd`의 `const Infra = preload("../infrastructure/secret_io.gd")`(class_name 없음 — v0.4 검사기로는 통과하던 견본) → 위반 1 / `extends "../infrastructure/y.gd"` → 위반 1 / `res://` 밖으로 나가는 `"../../../x.gd"` → 위반 1 / 같은 계층 안 `preload("./rules/x.gd")` → **R-1** 통과(이 행은 R-1만 판정 — domain 파일의 `preload`는 §2.3 허용 목록 때문에 R-4 위반이 따로 1줄 나오며, 기대 목록에 함께 적는다. v0.6 정정) |
| LC-T21 | **R-1 v0.5 — `uid://`를 uid 표로 풀어 판정**(QD-15 ②) | **R3-E3 원본**: domain의 `load("uid://qnuryrwd2ku7")`(견본 `.uid` 파일 = infrastructure 스크립트) → 위반 1 / 대응이 없는 `uid://` 리터럴을 core·presentation에서 → 위반 2(풀 수 없으면 금지) / presentation이 같은 계층 스크립트를 `uid://`로 → 통과 |
| LC-T22 | **R-4 v0.5 — domain·application 전역은 허용 목록**(QD-15 ③, `allowed_globals`) | application의 `Engine.get_main_loop()`, `ClassDB.instantiate("Node")`, `ProjectSettings.get_setting("x")`, `RenderingServer.get_video_adapter_name()`, `WorkerThreadPool.add_task(f)` → 위반 5(v0.4 금지 목록에 없던 것) / `allowed_globals`만 쓴 domain·application 파일 → 통과 / 같은 코드가 infrastructure·presentation에 있으면 R-4로는 통과(다른 규칙 R-3·R-16 판정은 따로) |
| LC-T23 | **R-3 v0.5 보강 — 씬 트리 루트 접근은 `presentation/app/**` 안에서만**(QD-15 ④) | `presentation/hub/x.gd`의 `get_node("/root/App")`·문자열 `"/root/Main"`·`get_tree().root`·`get_tree().get_root()`·`Engine.get_main_loop()`, core의 `"/root/App"`, 모듈 밖 `.tscn`의 `NodePath("/root/App")` → 위반 7 / `presentation/app/`의 같은 코드 → 통과 / tests → 통과 |
| LC-T24 | **R-2 예외 = App → CompositionRoot 1건**(AR3-007, 규칙 파일 `exceptions`) | `presentation/app/app.gd`의 `CompositionRoot.build()`·`dev_services()` → 통과 / 다른 presentation 파일의 같은 호출 → 위반 1 / 견본 규칙 파일에서 그 예외의 `approved_by`를 지우면 → 검사기 오류(LC-T15 규칙, 예외 무효 → 첫 줄도 위반) |
| LC-T25 | **R-16 v0.5 — `OS.`·`DisplayServer.` 접두 전부 + `ProjectSettings.globalize_path`는 platform 폴더 안에서만** | `presentation/x.gd`의 `OS.get_version()`·`DisplayServer.screen_get_size()`·`ProjectSettings.globalize_path("user://")`, `core/application/y.gd`의 `OS.get_processor_name()`(v0.4 열거 밖이던 것) → 위반 4 / 허용 목록 — presentation `OS.is_debug_build()`, `core/infrastructure/log/`의 `OS.add_logger()`, tools 진입 스크립트 `OS.get_cmdline_user_args()` — 와 `core/infrastructure/platform/`·tests → 통과 |
| LC-T26 | **R-18 — 트리 일시정지 쓰기는 `presentation/app/main.gd` 하나**(QD-11, AR3-003의 정적 회귀) | `presentation/puzzle/puzzle_stage.gd`의 `get_tree().paused = true`(v0.4 설계의 위치 그대로), `presentation/hub/hub.gd`의 `get_tree().set_pause(true)` → 위반 2 / `presentation/app/main.gd`의 같은 줄 → 통과 / `get_tree().paused`를 **읽기만** 하는 줄 → 통과. + 수정 라운드 C-4 우회 견본(계획 표 밖 회귀 `lc_r18_bypass` 위반 8 — 별칭 `t.paused =`·`set(&"paused")`·`set_deferred("paused")`·`call(&"set_pause")`·`Callable(tree, "set_pause")`·`tree["paused"] =`·`self.get_tree().paused =` 등, `test_layer_rules.gd` `test_r18_aliased_tree_and_named_pause_writes`, ID 없음) |
| LC-T27 | **R-19 — presentation의 흐름·저장 쓰기 호출 금지**(AR3-014, app·composition·보호자 공간 예외) | `presentation/puzzle/x.gd`의 `services.stage_manager.open_stage(…)`·`close_stage()`, `presentation/hub/y.gd`의 `services.save.save_now(…)`·`put_draft(…)` → 위반 4 / `presentation/menus/guardian/`의 `reset_progress()` → 통과 / `presentation/app/`의 같은 호출 → 통과. + 수정 라운드 C-4 우회 견본(계획 표 밖 회귀 `lc_r19_bypass` 위반 6 — `call(&"save_now")`·`callv("put_draft")`·`Callable(…, "put_draft")`·저장한 참조 `.put_draft`·`.flush.call()`·`&"open_stage"`, `test_layer_rules.gd` `test_r19_named_calls_and_stored_method_refs`, ID 없음) |
| LC-T28 | **알고리즘 4 v0.6 — `.tscn`/`.tres` `ext_resource`는 uid를 먼저 푼 대상으로**(R3 재검증 AR3-101, ARCHITECTURE v0.6 §2.4 — R-1) | **R3-E4 재현**: `presentation/screen.tscn`의 `[ext_resource type="Script" uid="<core/infrastructure/secret.gd의 uid>" path="res://presentation/ok.gd"]`(v0.5 검사기로는 통과하던 견본) → 위반 2(`uid-mismatch` + presentation → infrastructure) / 같은 씬의 uid를 `ok.gd`의 것으로 → 통과 / uid 없이 path만 → 통과(path로 판정) / 등록되지 않은 uid(`uid://dnotexist0abc`)를 presentation `.tscn`에 → 위반 1(`uid-unresolved`) / 같은 어긋난 견본이 `tests/` 계층 경로에 있으면 → 통과(4번의 tests 제외) |
| LC-T29 | **R-7 v0.6 — 모듈 씬의 실제 대상 + 알고리즘 2 `uid-duplicate`**(AR3-101, R3-E5·ARCHITECTURE G-15) | **R3-E5 재현**: `modules/m/scenes/hub.tscn`의 `[ext_resource type="PackedScene" uid="<presentation/core_screen.tscn의 uid>" path="res://modules/m/scenes/prop.tscn"]` → 위반 2(`uid-mismatch` + R-7 모듈 밖 실제 대상) / uid가 자기 `prop.tscn`의 것 → 통과 / **모듈 폴더 복사 견본**(`modules/w`·`modules/w2`의 씬 머리 uid가 같음) → 위반 2(두 파일 각각 `uid-duplicate`) / `w2`의 uid를 지운 견본 → 통과 |
| LC-T30 | **R-10 v0.7 — 엔진 클래스 이름과 같은 `class_name` 금지(`hides-native`)**(좁은 재검증 V1 AR3-205, ARCHITECTURE v0.7 §2.4 R-10·§5.10) | **V1-E6 재현**: `core/application/common/logger.gd`의 `class_name Logger`(v0.6 설계 그대로 — Godot 4.5+ 네이티브 `Logger`와 같은 이름) → 위반 1(`hides-native`) / `presentation/x.gd`의 `class_name Timer` → 위반 1 / `core/application/common/boko_log.gd`의 `class_name BokoLog`, `core/infrastructure/logging/engine_error_capture.gd`의 `class_name EngineErrorCapture extends Logger`(네이티브를 **상속**만 함) → 통과 / 엔진 이름 목록은 검사기가 `ClassDB.class_exists()`로 얻는다(견본·규칙 파일에 이름을 적지 않음) |
| LC-T31 | **알고리즘 4 v0.7 — 판정 재료 = 엔진 출력 · `uid://` 한 조각 · 상대 path · 글자 변형 · 접두 밖 대상 기본 거부(`target-unknown`)**(좁은 재검증 V1 AR3-201, ARCHITECTURE v0.7 §2.4 알고리즘 4 — R-1) | **V1-E1 재현**(presentation `.tscn` → `core/infrastructure/secret.gd`, v0.6 규칙 문장대로면 통과하던 꼴): ① `path="uid://<secret의 uid>"`(uid 칸 없음 — #3) ② 상대 `path="../core/infrastructure/secret.gd"`(#4) ③ 공백 `uid = "<secret>" path = "res://presentation/ok.gd"`(#5) ④ 여러 줄 태그(uid = secret, path = ok.gd — #6) ⑤ uid 칸 2개(앞 = ok.gd, 뒤 = secret — #7) ⑥ path 칸 2개(uid 없음, 앞 = ok.gd, 뒤 = secret — #8) ⑦ 대상이 어느 `layers`·`asset_prefixes`에도 없음(`res://misc/x.gd`) / 대조: `res://assets/tree.tscn`·`res://core/data/x.json` 참조(`asset_prefixes`), ②~⑥ 꼴이 같은 계층 `presentation/ok.gd`를 가리킴 — 견본마다 (가) gdignore 루트(텍스트 흉내) (나) 임시 프로젝트에 복사해 `--import` 뒤(엔진 출력 `get_dependencies()` — 하위 프로세스·외부 타임아웃, MT-194와 같은 방식) 두 경로로 → ①·② 위반 1(presentation → infrastructure) ③·④·⑤ 위반 2(`uid-mismatch` + presentation → infrastructure — ⑤는 **뒤** uid로 판정) ⑥ 위반 1(뒤 path) ⑦ 위반 1(`target-unknown`) — 합계 10 / 대조 0 / **(가)와 (나)의 위반 목록이 같음**(텍스트 흉내 = 엔진 판정) |
| LC-T32 | **알고리즘 2·4 — Core 자산을 모듈로 복사해 머리 uid가 겹침**(좁은 재검증 V1 AR3-203, ARCHITECTURE v0.7 §2.4 · MODULE_SYSTEM §10.1 1-b) | **V1-E4 재현**: `res://assets/tree.tscn`(머리 uid U)을 `modules/m/scenes/tree.tscn`으로 복사(머리 uid U 그대로), Core `presentation/main.tscn`에 `[ext_resource type="PackedScene" uid="U" path="res://assets/tree.tscn"]` — (가) gdignore 루트(파일 표) (나) 임시 프로젝트 `--import` 뒤(엔진 표 — 하위 프로세스·외부 타임아웃) / 대조: 모듈 사본의 uid를 `strip_module_uids.py`로 끊은 견본 → (가)·(나) 모두 `uid-duplicate` 2(두 파일 각각) / (나) 엔진 표가 U를 모듈 파일로 풀면(V1-E4 관측 — `res://modules/`가 `res://assets/`보다 뒤에 스캔) + `presentation/main.tscn`의 `uid-mismatch` + presentation → modules 위반 = 4 / 대조 0. 모듈 검증기(B ①·F·R)는 이 경우를 볼 수 없다(모듈 자신의 의존은 깨끗 — V1-E4) — **이 케이스가 유일한 방어선**임을 고정 |

(LC-T16·T17 = ARCHITECTURE v0.3 §2.4 "R-14·R-15 견본 쌍 — 등록은 TEST_PLAN"의 등록, AP-TP-4 채택·반영. LC-T18·T19 = v0.4 R-16·R-17 견본 — Queen 추가 지시. **LC-T20~T27 = 수정 라운드 2**(Queen QD-11·QD-15, R3 AR3-002·003·007·014 — ARCHITECTURE v0.5 §2.4가 "이 셋과 R-16 접두·R-18·R-19·App 예외의 위반/통과 쌍"을 등록 요청): R3-E3 실측 견본(상대 경로 `preload`·`uid://` — `.uid` 파일 포함)은 `tests/fixtures/layer_check/r3/`에 그대로 둔다. **LC-T28·T29 = 수정 라운드 2-보충**(R3 재검증 AR3-101 — ARCHITECTURE v0.6 §2.4 알고리즘 2·4): R3-E4·E5 실측 견본(`.uid` 파일·씬 머리 uid 포함)과 G3 복사 견본은 `tests/fixtures/layer_check/r3_uid/`에 둔다 — `.gdignore` 폴더라 엔진 uid 표가 모르므로 검사기는 파일 표만으로 판정한다(ARCHITECTURE §2.4 알고리즘 2). **LC-T30~T32 = 좁은 재검증 V1**(ARCH_REVIEW §7 AR3-205·AR3-201·AR3-203 — ARCHITECTURE v0.7 §2.4 R-10 `hides-native`·알고리즘 4 엔진 출력 기준·알고리즘 2·4 Core 자산 복사). LC-T31·T32의 (나) 경로는 본 프로젝트에 틀린 견본을 가져오지 않도록 임시 프로젝트에서만 `--import` 한다.)

### 3.12 SELF — CI 판정기 자기 검증 (§4.5 — REQ-TEST-901 "일부러 실패시킨 테스트가 실패로 판정되는 기록", REQ-PROC-115)

기록 재생 견본: `tests/fixtures/ci_selftest/<id>/`(`.gdignore`). 실제 실행: `tools/ci/selftest_live.sh <id>`(임시 사본에 시나리오 파일을 심음).

| ID | 심는 것 | 기대 판정 | 잡는 검사 |
|---|---|---|---|
| SELF-01 | `assert_int(1).is_equal(2)` 테스트 | FAIL | V2(100)·V5 |
| SELF-02 | 테스트 안 `push_error` | FAIL | V2·V5(`push_error=true` 전제 — V3 확인) |
| SELF-03 | 테스트 안 null 메서드 호출 | FAIL | V5(`<error>` 요소 — 루트 `failures="0"`이어도) |
| SELF-04 | 테스트 파일 파싱 오류 | FAIL | V2(105)·V4(XML 없음)·V7 |
| SELF-05 | C1(`--import`) 건너뛰고 C6 실행 | FAIL | V4·V6(러너가 exit 0으로 아무것도 안 함 — TECH_SPIKE §5) |
| SELF-06 | 무한 루프 테스트 | FAIL | V1(타임아웃) |
| SELF-07 | 이전 실행의 `results.xml`을 보고서 폴더에 미리 복사 + 러너 로드 실패 | FAIL | V4·V9(신선도) |
| SELF-08 | `extends GdUnitTestSuite`가 아닌 테스트 파일 / `-c` 없이 실패 suite(B5-T1 재현) | FAIL | V6(suite별 testcase 수) |
| SELF-09 | 테스트가 아닌 깨진 `.gd` 하나 | FAIL | V3·V10 |
| SELF-10 | 계획 ID(예: PV-T27) 태그를 지운 소스 / 오타 ID `PM-T1` | FAIL | R1 / R2 |
| SELF-11 | `project.godot`에서 `report/godot/push_error` 줄 삭제 | FAIL | V3·PS-T03 |
| SELF-12 | 아무것도 망가뜨리지 않음(대조군) | **PASS** | 전부 |
| SELF-13 | 테스트 프로필(`AppConfig.profile = test`)에서 테스트가 **기대하지 않은** `logger.error()`를 남김(기록 전용 싱크라 `push_error` 없음 — DT-12) | FAIL | V5(`after_test` 단언 "소비되지 않은 ERROR 0" 실패 → `<failure>`) — 싱크를 바꿔도 예상 밖 오류를 놓치지 않음(AR3-021) |
| SELF-14 | 모듈 폴더에 R3-E1 씬(method 트랙)·`import_script` 가진 `.import`를 심음 | FAIL | **PI**(C0b `PRE_IMPORT_CHECK RESULT: FAIL`) — 그리고 C1 `--import` 실행 기록 0(가져오기 전 중단, AR3-010·MODULE_SYSTEM MT-189) |

- (v0.7, P1-A 구현) 한 칸에 두 경우가 적힌 SELF-08·10은 견본을 둘로 나눠 각각 기록한다(`self_08a`·`self_08b`, `self_10a`·`self_10b`). SELF-10의 태그 삭제는 **그 Phase에 요구되는 ID**여야 R1이 잡는다 — P1 기록은 LC-T01(`--phase 1`)을 쓴다(표의 예 PV-T27은 P3 ID). "잡는 검사" 열은 겨냥한 검사이고, 실제 판정에는 연쇄로 함께 FAIL인 검사가 더 있을 수 있다. 자기 검증 전용 파이프라인 옵션(`--skip-import`·`--preseed-report`·`--c6-timeout`·`--no-continue`)은 `run.json` `selftest_options`에 남는다.

### 3.13 PB — 성능 정적 예산 (`tests/unit/presentation/test_perf_budgets.gd` + 도구 — PERFORMANCE_PLAN §5)

> **실제 위치(v0.7.3 — Phase 2, P2-A N-A01·P2-C)**: PB-T01 `tests/unit/presentation/procedural/test_procedural_mesh_budgets.gd`(값 `tests/performance/budgets.json`) · PB-T02 `tests/unit/tools/test_asset_check.gd` · PB-T03 `tests/unit/tools/test_scene_perf_check.gd` · PB-T04·T06 `tests/unit/presentation/perf/test_quality_presets.gd` · PB-T08 `tests/unit/presentation/perf/test_perf_sampler.gd` · PB-T09 `tests/unit/presentation/perf/test_perf_overlay.gd`. 판정(R1~R3)은 파일 위치를 보지 않는다. 덧붙은 판별 세부: PB-T04는 `.gd`의 세터(`set_shadow(true)`)도 잡는다(수정 라운드 B-07) · PB-T06은 엔진에 그림자 아틀라스 크기를 읽는 함수가 없어 `apply()` 본문이 표 값을 `RenderingServer.directional_shadow_atlas_set_size`에 넘기는지 **소스 구조로** 확인한다(B-05 — Queen Q-FX2-1: 주입 지점은 두지 않음) · PB-T08 글의 `cpu_process_ms`·`cpu_physics_ms` = PERFORMANCE_PLAN §7.2의 `cpu_process_ms_1s`·`cpu_physics_ms_1s`(P2-C N-C02) · PB-T09는 행 목록에 더해 **실제 셸(main.tscn + `App.boot`)을 release·test 프로필로 조립해** 오버레이 없음·디버그 키 반응 끔·허브 args에 표본기 없음, bench 프로필은 있음을 확인한다(B-04·Queen E-6). 실물 `GodotPerfSource` 대조는 ID 없는 `test_godot_perf_source.gd`(headless)·`tests/ui/test_perf_windowed.gd`(W1 — 벤치 실행기가 실제 창으로 한 번 돈다, B-06).

| ID | 이름 | 기대 | REQ | Phase |
|---|---|---|---|---|
| PB-T01 | `test_procedural_mesh_triangle_budgets` | 절차 생성기(보코·NPC·타일·엔티티·소품·섬) 출력 삼각형 수 ≤ PERFORMANCE_PLAN §5.2 표(`tests/performance/budgets.json`에서 읽음) | PLAT-008 | P2 |
| PB-T02 | `test_texture_sizes_within_budget` | `asset_check.gd`: Core·모듈 텍스처 크기·밉맵·압축 설정이 TX-1~3 안. 끝 표식 줄 꼬리(v0.7.26 — P6-F3 R-F3-2 · Q-F3-1): `ledger_assets=` · `licenses=` · `module_ledgers=`(대장 대조 몫 — PS-T08) | PERF-002 | P2 |
| PB-T03 | `test_no_forbidden_post_processing` | `scene_perf_check.gd`: Environment·CameraAttributes·노드 종류가 §5.5 금지 목록 위반 0(Core·모듈 씬, 고정 견본으로 검출기 자기 검증 포함) | PERF-004 | P2 |
| PB-T04 | `test_shadow_policy` | 그림자 켠 광원 ≤ 1(Directional만), Omni·Spot 그림자 0, 씬 기본값은 `low` 정책 | PERF-003 | P2 |
| PB-T05 | `test_board_uses_multimesh` | 16×16 보드를 BoardView로 만들면 타일 `MeshInstance3D` 0, `MultiMeshInstance3D` 수 ≤ (타일 모양 × 재질) 조합 수 | PERF-006, MM-2 | P3 |
| PB-T06 | `test_quality_presets_apply` | `low`·`medium`·`high` 적용 시 빛·뷰포트·Environment·MultiMesh 값이 PERFORMANCE_PLAN §6 표와 같음 | PERF-003·007 | P2 |
| PB-T07 | `test_vm_step_cost_recorded` | BENCH-07 프로그램 묶음을 headless로 돌려 `vm_us_per_step` 기록. **판정 아님**. v0.7.7(Queen D-056 C-14): **C6 안에서는 프로그램마다 100회**(기록 전용), 1,000회는 측정 실행(PERFORMANCE_PLAN BENCH-07). 직전 값은 `build/perf/`에 두고 같은 기기의 직전 값보다 50 % 넘게 느려지면 경고. **v0.7.9(VM-P5 — Queen D-064, P3-K)**: BENCH-07 **방법 v2** = tick 루프만(조립·prepare·검증 비용은 `setup_usec_per_run`으로 따로 — HeadlessRunner와 같은 조립, 한도 사본 `frame_time_cap_ms` 0) + 묶음에 **최악 보드 forever**(`forever_worst_board` — BENCH-01 최악 견본 16×16·엔티티 128, 반복 상한 10). 이 시험은 묶음 5개 실행·`method = tick_loop`·상한 0·짧은 maze = 실행마다 tick 1번·조립 포함 raw > 루프만 값·최악 보드 = 단계 한도까지를 함께 본다. **직전 값 비교는 같은 방법끼리만** — v1 기록과는 비교하지 않고 이력을 새로 시작한다(줄로 알림) | EXEC-020 | P3 |
| PB-T08 | `test_perf_result_has_cpu_gpu_fields` | PerfSampler를 고정 모니터 값(테스트 대역 `FakePerfSource` — `Performance`·`RenderingServer` 읽기를 감싼 presentation 내부 인터페이스의 대역)으로 3 s 돌려 쓴 `boko.perf_result` JSON에 PERFORMANCE_PLAN §1.3·§7.2의 CPU/GPU 필드(`cpu_process_ms`·`cpu_physics_ms`·`cpu_script_ms`·`cpu_render_ms`·`gpu_render_ms`, 머리 `gpu_timer_supported`)가 **모두 있고**, GPU 값이 전 프레임 0이면 `gpu_timer_supported = false`·요약 칸 "미지원"(0으로 적지 않음) | PERF-009 | P2 |
| PB-T09 | `test_perf_overlay_lists_cpu_gpu` | 디버그 빌드 성능 오버레이(`presentation/app/debug/`)를 headless로 만들어 행 목록 확인: FPS·프레임 ms·**CPU(프로세스·물리·스크립트·렌더 ms)**·**GPU(렌더 ms 또는 "GPU 타이머 미지원")**·draw call·메모리·노드 수·VM 단계/프레임. 릴리스 프로필(`AppConfig.profile = release`)에서는 오버레이가 만들어지지 않음 | PERF-009 | P2 |
| PB-T10 | `test_puzzle_subviewport_pixel_cap_and_update_policy` | 퍼즐 화면을 headless로 만들어(렌더 없이 크기·모드만) 창 3840×2160·UI 배율 1.5·품질 `low`/`medium`/`high` → SubViewport `size`의 `w × h` ≤ PERFORMANCE_PLAN §5.10 SV-1 상한(1.0·2.1·3.7 MP)이고 가로세로 비율 = BoardFrame 사각형(UI_UX_SPEC 표의 "BoardView" — C-8) 비율(±1 px), 1280×720에서는 상한에 안 걸림(`render_scale` 그대로). 상태별 `render_target_update_mode`: 실행 중 ALWAYS / IDLE 편집 중 `low`·`medium` 30 Hz(두 프레임에 한 번 ONCE)·**`high` 매 프레임(ALWAYS)**(v0.7.7 Queen D-056 C-9 — PERFORMANCE_PLAN §6 표·SV-2) / 보상 모달 아래·트리 일시정지 중 DISABLED(SV-2). **움직임 줄이기 분기(v0.7.9 — PERFORMANCE_PLAN v0.5.2 §5.10 SV-2 ②, R-β B11·R14, P3-N CR-N3)**: 켜면 편집 중 = 상태가 바뀔 때 ONCE 한 번 — 프레임이 흘러도 30 Hz 교대·매 프레임으로 가지 않고(엔진이 DISABLED로 돌린 뒤 그대로), **크기·퍼즐 3D 씬·카메라 변화**(`request_redraw`)가 있으면 다시 ONCE · 시작 소개 중(`set_live` — SV-2 ①)은 편집이어도 ALWAYS · 실행 중 ALWAYS | PERF-001·007, UI-906 (수정 라운드 2 — R3 AR3-017) | P3 |

### 3.14 SCN — 시나리오(E2E) (`tests/scenario/`, `ScenarioDriver`)

> **실제 위치(v0.7.3 — Phase 2)**: SCN-01·SCN-02는 창 모드라 `tests/ui/test_explore_scenarios.gd`(W1 — 시험 허브 단독, 리그 = FakeRig, 보조 `tests/unit/presentation/explore/explore_driver.gd`)에 있다. 판정은 위치를 보지 않는다. SCN-02의 "정해진 복귀 지점" = 허브 `RecoveryPoints/*` 중 마지막 안전 위치에 가장 가까운 곳(ARCHITECTURE §5.15·GAME_DESIGN §4.1.2).

| ID | 이름 | 모드 | 내용 | 게이트 |
|---|---|---|---|---|
| SCN-01 | `test_explore_movement_script` (창 모드) | 창 | 입력 흉내로 걷기 3 s·달리기 3 s·제자리 회전·점프·NPC 상호작용 → 위치 변화·리그 상태(`walk`/`run`/`jump`/`interact`)·상호작용 신호 | REQ-PROC-121 |
| SCN-02 | `test_collision_and_fall_recovery` (창 모드) | 창(물리) | 벽에 5 s 밀기 → 통과 0 / 섬 가장자리에서 떨어짐 → 정해진 복귀 지점, 끼임 감시(1 s 동안 입력 중 이동 0이면 실패) | REQ-PROC-122 |
| SCN-03 | `test_block_editor_drag_and_tap` (P3) (창 모드) | 창 | 팔레트 → 프로그램 끌어 놓기, 탭 추가(삽입 커서), 삭제, 허용 안 된 자리 놓기 → 원위치(UI_UX §5.3) | REQ-PROC-131 |
| SCN-04 | `test_w1_full_autoplay` (P4) | headless + 창 1회 | 새 저장 → W1 12개 스테이지를 3별 기준 해답으로 순서대로 → 월드 완료·W2 열림, 막힘·BokoLog ERROR 0. **v0.7.13 기록(P4-I2 — Queen D-086 병합)**: 모든 진행 = 화면 단추 `pressed`(보이고 켜진 것만)·입력 의도·편집 연산(서비스 지름길 없음), 허브 걷기 대신 NPC 앵커 앞에 세우기(제품이 미션 끝에 쓰는 같은 계산 — 실제 걷기·마우스는 ID 없는 창 짝 시험 `tests/ui/test_w1_playthrough_windowed.gd`, E-4). 시계 = 제품 `SystemClock`(HookHost 예약·컷신 60 s 상한이 ClockPort 시간을 써서 멈춘 FakeClock이면 오프닝이 끝나지 않는다 — 판정은 결과·차례만 보므로 결정성 규칙 §1.3과 부딪히지 않는다) | REQ-PROC-141 |
| SCN-05 | `test_learning_objectives_coverage` (P4) | headless | W1 학습 주제 5개마다 학습 목표 스테이지 ≥ 1, 완료 기록으로 달성 계산(P5부터 원문 월드 주제 19개 전부 — PRD §7.1) | REQ-PROC-143 |
| SCN-06 | `test_full_game_autoplay` (P6) | headless | 새 게임 → 4개 월드 44스테이지 → 보상·업적·꾸미기 구매·장착 → 저장 → 다시 조립 → 상태 동일. **v0.7.25(Queen D-119 BUG-0082, Core 0.3.1)**: 업적은 알린 **자리**까지 본다 — 스테이지가 연 배지는 그 스테이지 보상 화면에("배지 또는 토스트"가 아님), 스테이지 밖 합은 아무 업적이나 받지 않게 | REQ-PROC-161 |
| SCN-07 | `test_w2_w4_full_autoplay` (P5) | headless | **v0.7.20 새 ID(Queen Q-I-1 — P5-I 단계 3)**: W2~W4 월드마다 처음부터 끝까지(SCN-04 꼴 — 화면 단추 `pressed`·입력 의도·편집 연산, 기준 해답은 함수·변수까지 편집 연산으로): 그 섬이 막 열린 저장(입력 견본 `p4_w1_through_s10.json` + 해금 사슬의 앞 스테이지 기록 — 데이터에서 셈) → 메인 메뉴 「🗺 월드맵」 → 그 섬 카드 open → 허브 첫 진입 → world.json 미션 차례대로 모든 스테이지 ★3 → 다음 월드 문지기 스테이지 = 「새 섬으로」 → 월드맵(연 섬 카드 open·새 섬) → 마지막 스테이지 = 월드 완료 흐름(UI_UX_SPEC §2.4 — 완료 컷신 훅 끝까지 · finale이면 끝 화면 → 월드맵) → 월드 완료·완료 보상(world.json) · 허브 변화(state_props visible_when·hidden_when을 시험이 따로 평가) · **그린 값**(월드맵 이름표 별·✓·위 띠 별·코인·🎬 · **시작 때 골라진 카드 별 = 시작 저장에서 센 번 별 / 3 × stage_list(v0.7.21 P5-I2 RB-03 — W2 시작 = 그 섬 0 / 30 · W3·W4 시작 = 아직 안 들어간 앞 새 섬 W2 일부 진행. 끝 카드만으로는 번 별 = 최대 별이라 "번 별 대신 최대" 꼴을 못 가름)** · 보상 별·코인 글·이야기 한 줄 · 끝 화면 제목·별·섬 수) · 막힘·BokoLog ERROR 0. 한 월드가 막혀도 다음 월드를 돈다(월드마다 셸 새로). 창 모드 짝 없음(창 GUI 대본 = 자동 대리 점검 P5-D) | REQ-PROC-151, REQ-PROG-002·003 |


### 3.15 CT — 모듈별 콘텐츠 규칙 (`tests/module/test_content_rules.gd`, 수정 라운드 1 — Queen 지시)

**왜 따로 두나**: Core 검증기(ModuleValidator·CLI)는 스키마 한도(보드 ≤ 16×16 등 — DATA_MODEL §1.5)만 본다. "W1 보드 ≤ 8×8"처럼 **월드마다 다른 콘텐츠 규칙**은 Core 코드가 `module_id`를 알아야 해서 계층 규칙 **R-8**(core·presentation 안 `module_id` 문자열 금지)에 걸리므로 Core에 넣을 수 없다. tests 계층은 R-8 예외(LC-T08)이므로 여기서 검사한다. 규칙 값은 테스트 코드에 박지 않고 표 `tests/module/content_rules.json`(module_id → 규칙 값, 값 원천 = GAME_DESIGN §4.2.1·§5.1·§6·§7.1과 Queen QD-7)에서 읽고, 모듈은 `res://modules`를 **열거**한다(표에 없는 새 모듈은 "규칙 없음" 경고 1줄 — 실패 아님, 5번째 월드 추가 시 테스트 코드 무수정). 값이 바뀌면 GAME_DESIGN과 이 표를 함께 고친다. 문구 글자 수 규칙은 UX-A07(UI_UX_SPEC §11.2)이 맡으므로 여기서 반복하지 않는다.

| ID | 이름 | 규칙(값 원천) | 기대 | REQ |
|---|---|---|---|---|
| CT-T01 | `test_board_size_per_world` | 보드 가로·세로: `adventure_island` 3×3 ~ **8×8**, 그 밖 월드 가로·세로 각 **3 ~ 12**(= 짧은 변 3 이상 · 긴 변 12 이하 — v0.7.17 Queen D-095 Q-P5-10: 3줄 복도형 보드(12×3 등)·4×4를 살린다, 옛 값 5×5 ~ 12×12)(GAME_DESIGN §4.2.1, BRIEF D-038). 표 값 = `board_min: [3, 3]`·`board_max: [12, 12]`(시험 코드 불변 — 가로·세로 각각 비교) | 모든 스테이지가 범위 안, 위반마다 `stage_id`·크기를 실패 메시지에 | REQ-WORLD-905 |
| CT-T02 | `test_height_range_per_world` | 칸 높이 `h`: W1 0~2, W2~W4 0~4(GAME_DESIGN §4.2.1) | 범위 밖 칸 0 | REQ-WORLD-905 |
| CT-T03 | `test_stage_count_per_world` | `stage_list` 길이: W1 12 · W2 10 · W3 10 · W4 12(OD-18 결정 D-072 — 44개) | 표와 같음, 합 = C7 S1 스테이지 수 | REQ-WORLD-902·904 |
| CT-T04 | `test_intro_stage_has_block_slack` | 개념 도입·연습 스테이지는 `palette.max_blocks ≥ par.blocks + 2`(Queen QD-7 — ★★ 여유와 같게, 개념 강제는 `block_limits`로). 도입·연습 스테이지 목록은 표의 `intro_stages`(v0.7.10 — Queen D-074 E-5: 월드 파일 스테이지 요약 표의 "종류"·"개념 · 새 블록" 열로 정한다 — W1 목록은 콘텐츠 작업자가 정하고 근거 한 줄을 GAME_DESIGN에 둔다. 스테이지 JSON에 역할 필드가 생기면 그것을 읽음) | 위반 0, `max_blocks` 없음은 통과 | REQ-WORLD-016, REQ-PROG-905 |
| CT-T05 | `test_new_blocks_per_stage` | 한 스테이지에 처음 나오는 팔레트 블록(그 월드·앞 월드의 앞 스테이지 팔레트에 없던 것)은 **1개**, 불가피하면 2개 + 표 `two_new_blocks_reason[stage_id]`에 사유(QD-7, GAME_DESIGN §5.1 원칙 1). 블록 수에 안 세는 숫자 칩(Core 블록 표 `counts_as_block = false` — `value_number`)은 새 블록으로 세지 않는다(§5.1 원칙 1 끝 문장 — v0.7.19 Queen D-098 CR-C4-2, 시험은 Core 표에서 읽는다) | 3개 이상 0, 2개인데 사유 없음 0 | REQ-WORLD-016 |
| CT-T06 | `test_first_stages_end_on_goals_met` | W1 s01·s02는 `goals.evaluate = on_goals_met`(목표 달성 즉시 성공 — QD-7, R2-012) | 둘 다 `on_goals_met` | REQ-PROG-904 |
| CT-T07 | `test_next_world_unlock_matches_table` | 다음 월드 해금 조건이 **표 `unlock_rule`과 같고**(GAME_DESIGN §7.1이 정한 것 — W2 = W1 s10 단일 해금, QD-7 문지기 급경사 완화는 s10 위치로) **도전 스테이지(`kind: challenge`)를 참조하지 않는다**(D-019). v0.7.10(Queen D-074 E-5): 이름·규칙 문구를 GAME_DESIGN §7.1과 맞춤(옛 이름 `…_not_single_gate` — "특정 스테이지 하나에 묶이지 않는다"는 s10 단일 해금과 어긋났다). P4 = 견본 `robo_factory` 해금 조건(§5.7 변형 — 공허 통과 금지) · **P5 = 원형**(v0.7.20 — 실제 W1~W4 world.json, 다음 월드는 `res://modules`에서만 찾는다: 견본 대체 루트 삭제 · 표 행끼리 사슬 일치) | `world.json` `unlock` = 표, 도전 스테이지 참조 0 | REQ-PROG-002·003, REQ-WORLD-901 |
| CT-T08 | `test_content_rules_table_covers_modules` | `content_rules.json`의 module_id 집합 ⊆ 열거한 모듈, 출시 4개 월드는 모두 표에 있음 | 표와 모듈 목록 일치(새 모듈은 경고) | REQ-MOD-901 |

**다음 월드 행 정책**(v0.7.17 — Queen D-095 Q-P5-12 · E-9, 표 `tests/module/content_rules.json`):

- 표에 있는데 모듈이 없으면 CT-T08이, 그 월드의 `next_world`가 가리키는 모듈이 없으면 CT-T07이 실패한다 → **행은 모듈 병합 뒤에** 넣는다. 순서: ① 콘텐츠 작업자가 자기 가지에서 그 월드 행을 **임시 표**로 CT-T01~T07을 로컬 확인하고 행 JSON과 결과를 작업 메모에 남긴다 ② 콘텐츠 병합(G-1 — `tests/`를 건드리지 않는다) ③ **병합 직후 시험 PR**(시험 쪽 작업자 — Core 쪽 PR이라 G-1 대상 아님)이 그 월드 행과 앞 월드 행의 `next_world`(다음 월드가 이미 병합됐을 때만)를 넣는다 ④ 마지막 월드 병합 뒤 `release_worlds` = 출시 4개 월드.
- 반복·조건·함수 월드 행 값: `board_min: [3, 3]`·`board_max: [12, 12]`(CT-T01) · `height_min: 0`·`height_max: 4`(CT-T02) · `stage_count` 10·10·12(CT-T03 — OD-18) · `intro_stages`(월드 파일 스테이지 표의 "종류"·"개념 · 새 블록" 열 — CT-T04) · `two_new_blocks_reason`(새 블록 2개 스테이지마다 사유 — CT-T05) · `goals_met_stages: []`(CT-T06은 모험섬 첫 두 스테이지 규칙 — 다른 월드는 빈 목록) · `unlock_rule`(GAME_DESIGN §7.1) · `next_world`(다음 월드가 있으면).
- 병합 뒤 CT 위반이 드러나 모듈을 고치면 = **기존 모듈 수정 PR**(G-1′ — MODULE_SYSTEM §10.3, 보고서에 나열). 표 값을 느슨하게 바꿔 맞추지 않는다(값이 바뀌면 GAME_DESIGN·월드 파일과 함께 — 위 머리 문단).
- CT-T07·CT-T08의 P4 변형(견본 대체 루트·`release_worlds` 하나)은 ③·④가 끝나면 원형이 된다(§5.7 견본 ID 분리).


### 3.16 Phase 1 케이스가 부르는 공개 API (ARCHITECTURE v0.4 §5.14 — 계약 우선, REQ-PROC-019)

Phase 1 단위·통합 케이스는 아래 **§5.14 시그니처만** 부른다(내부 필드·비공개 메서드 금지 — 계약이 바뀌면 이 표와 케이스를 함께 고친다). 표의 첫 열은 API이며 계획 테스트 ID가 아니다.

| API (ARCHITECTURE §5.14) | 부르는 케이스 |
|---|---|
| `SaveManager.load_or_create()` → `SaveLoadResult` · `is_read_only()` · 신호 `read_only_changed` | SD-T12(미래 버전 읽기 전용), SD-T14·T15(복구 순서·손상본 보관), IT-SL-05 |
| `SaveManager.save_now(reason)` · `mark_dirty(reason)` · `poll()` + `FakeClock` | SD-T18(성공 즉시 쓰기 / 30 s 디바운스) |
| `SaveManager.flush()` · `GameManager.request_quit()` | IT-SL-04(종료 요청 동기 저장), ES-T04 |
| 신호 `SaveManager.write_failed` → `EventManager.save_failed` | SD-T17(쓰기 실패 — 메모리 진행 유지) |
| `SaveManager.put_draft(stage_id, program)` · `get_draft(stage_id)` | SD-T19·T20, IT-SL-03, IT-SM-09 |
| `SaveManager.set_last_location(…)` · `GameManager.continue_game()` | IT-SL-02(이어 하기 → 그 허브·그 마커) |
| `SettingsService.load_or_default()` · `set_locale(locale)` · `apply_all()` | SD-T13·IT-SL-06(설정 손상 → 기본값, 진행 무영향), IT-LO-04 |
| `LocalizationManager.set_locale()` · `get_locale()` · `resolve_initial_locale()` · 신호 `locale_changed` | IT-LO-01·03·04·05 |
| `LocalizationManager.missing_keys(keys, locale)` · `has_key()` | L10N-T03, IT-LO-07 |
| `LocalizationManager.register_module_catalogs(record)` · `unregister_source(source_id)` | IT-LO-02(P4), MT-005 |
| `SceneManager.request(route)` · `get_current_content()` · 신호 `transition_finished` · `GameManager.open_test_scene()`(test 프로필) | LK-T01(메뉴 → 시험 씬 → 메뉴), LK-T05 |
| `EventManager.connection_count()` | LK-T03(구독 수 복귀), LK-T11(긴 반복 뒤 복귀 — P7), PT-05 L-3 |
| `ResourceManager`(`AssetLoaderPort`) `list_scope(scope)` · `get_load_counts()` · `release_scope(scope)` | LK-T08·T09·T04, IT-MR-02, PT-01 |
| `GameManager.enter_world()` · `enter_stage()` · `leave_stage()` · 신호 `state_changed` | IT-SM-01·02·09(P4), IT-MR-02 |
| `StageManager.open_stage()` · `get_session()` · `close_stage()` · 신호 `stage_evaluated` | IT-SM-02~07(P4) |
| (수정 라운드 2) `GameManager.set_overlay(PAUSED, on/off)` · 신호 `overlay_changed` · 흐름 호출(T5·T11·T12·T16) → `SceneManager.request()` | ES-T10·T12(T14 순서 — QD-11) |
| (수정 라운드 2) `StageSession.run_concluded` → StageManager 평가(ST-1 — 보상 시도 ID 멱등 ST-5·`save_now`) · `GameManager.request_quit()` · `SaveManager.flush()` | ES-T13·T14, IT-SL-09·10, IT-SM-11(QD-12) |
| (수정 라운드 2) `PlatformPort.acquire_instance_lock()`·`refresh_instance_lock()`·`release_instance_lock()`(§5.8 LK-1~7) · `SaveManager` 신호 `conflict_detected` · `is_read_only()` · `has_conflict()`(SM-7·SM-8) · `GameManager.report_boot_failure()` | SD-T25·T26, IT-SL-11·12(QD-13) |

### 3.17 R3 독립 아키텍처 검토 회귀 — 발견 ↔ 테스트 (수정 라운드 2, Queen `FIX_ROUND_2.md`)

`docs/_shared/review/ARCH_REVIEW.md`의 MAJOR(AR3-001~005)와 실행 엔진 MINOR(AR3-008·009·020)가 **다시 생기면 CI가 빨개지도록** 붙인 케이스다. **수정 라운드 2-보충**(v0.4): R3 재검증(ARCH_REVIEW §6)의 새 MAJOR AR3-101과 MINOR AR3-102~104 행을 더했다(R3-E4·E5 실측 재현 포함). **좁은 재검증 V1**(v0.5): ARCH_REVIEW §7의 MINOR AR3-201~205 행을 더했다(V1-E1·E3~E6 실측 재현 포함). R3가 실측한 재현(R3-E1~E3 — 스크래치 원본)을 고정 견본으로 옮긴 케이스는 "재현"으로 표시했다. 표의 첫 열은 발견 ID이며 **계획 테스트 ID가 아니다**(추출 대상 아님 — §5.2). 새 케이스는 모두 기존 스위트 안의 새 번호이고 기존 ID·내용은 바꾸지 않았다.

| 발견 (심각도) | 무엇이 다시 생기면 안 되나 | 막는 테스트 (새 ID · 출처) | Phase / 연결 게이트 |
|---|---|---|---|
| AR3-001 (MAJOR) | 스크립트 없는 모듈 씬이 method 트랙·Expression·`[connection]`·씬 밖 NodePath로 코드를 실행(D-030 개정, QD-14) | **재현** MT-180(R3-E1 원본 — 검사기) · MT-181~188(external·연결·경로·타입·속성·오탐 0·바이너리 패리티·월드 진입 재확인) — MODULE_SYSTEM §12.3 G′ 인용 / **재현** IT-MR-05(같은 견본을 실제 `/root`·실제 파일로 부팅 — 표지 노드 메타 0) / SELF-14(가져오기 전 사전 검사 C0b가 `--import`보다 먼저 — AR3-010, MT-189) | P4 / P5 — REQ-PROC-104·145·152 |
| AR3-002 (MAJOR) | 계층 검사가 상대 경로 `preload`·`uid://`·Godot 전역·`/root` 문자열로 우회됨(QD-15) | **재현** LC-T20(R3-E3 상대 경로) · **재현** LC-T21(R3-E3 `uid://`) · LC-T22(R-4 전역 허용 목록) · LC-T23(R-3 `/root` 접근) · LC-T24(AR3-007 App 예외) · LC-T25(R-16 접두) · LC-T27(R-19 — AR3-014) | P1 — REQ-PROC-103·115 |
| AR3-003 (MAJOR) | 일시정지 메뉴에서 "섬으로/월드맵/메인 메뉴" → 로딩 화면 영구 정지 · 긴 일시정지 뒤 거짓 `presentation_timeout` · 표현 중 메뉴 열고 닫으면 PAUSED{menu}에 갇힘 | **재현** ES-T10(전환 완료·`paused == false`·T14 호출 순서) · ES-T11(10 s 일시정지 → 시간 초과 0) · ES-T12(트리 정지 중 셸 노드 처리·주체 한 곳, P1) · LC-T26(R-18 — 트리 일시정지 쓰기는 Main 하나, 정적) · CE EC-T36(감시·시간 누적이 일시정지 동안 0, `resume`이 다시 검) | P1(ES-T12) · P3(ES-T10·T11·EC-T36) / REQ-PROC-112·134·164 |
| AR3-004 (MAJOR) | ENDING(결과 연출) 중 나가기·앱 종료·크래시 → 이미 이룬 성공이 저장 안 됨 · 보상 두 번 | CE EC-T37(ENDING 진입 = `run_concluded` → 연출, 떠나는 5가지 길 모두 확정 1회·화면 알림 1회) · ES-T13(연출 전에 `save_now` 끝남) · **재현** ES-T14(연출 중 나가기 → 다시 조립하면 성공 있음) · **재현** IT-SL-09(**ENDING 중 종료 후 재실행 시 성공 기록 있음**) · IT-SL-10(ENDING 중 강제 종료) · IT-SM-11(시도 ID 멱등) | P3(EC-T37) · P4 / REQ-PROC-134·145·162·164 |
| AR3-005 (MAJOR) | 게임 두 개가 서로의 저장을 덮어씀 | **재현** IT-SL-11(**두 번째 인스턴스 거부** — 저장 바이트 0) · IT-SL-12(오래된 잠금 회수) · SD-T26(잠금 규칙) · **재현** SD-T25(**쓰기 충돌 → 덮어쓰지 않고 충돌 사본**) | P1 — REQ-PROC-113 |
| AR3-101 (MAJOR — R3 재검증) | `.tscn`/`.tres` `ext_resource`의 uid가 path보다 우선해, path만 보는 계층 검사·모듈 의존 검사를 피해 Core 스크립트·Core 씬을 끌어옴(R3-E4·E5 — 모듈 데이터로 Core 스크립트가 돎) · 모듈 폴더 복사로 겹친 uid가 한쪽 모듈의 참조를 다른 쪽 파일로 돌림(MODULE_SYSTEM E-15 — v0.6 정정: "서로"가 아니라 한쪽) | **재현** LC-T28(R3-E4 — presentation 씬 uid → infrastructure 스크립트) · **재현** LC-T29(R3-E5 — 모듈 씬 uid → Core 씬 + 복사로 겹친 uid) · **재현** MT-191(R3-E5 — `SECURITY_SCENE_UID_MISMATCH`, 로드 0·표지 0) · MT-192(F·R 재귀 — 하위 씬 위반을 인스턴스화 전에) · **재현** MT-194(폴더 복사 → uid 끊기 단계로 해소) — MODULE_SYSTEM §12.3 G′ 인용 | P1(LC) · P4 / P5 — REQ-PROC-103·152 |
| AR3-102 (MINOR — R3 재검증) | 가져온 `.glb` 속(리그·카메라·빛·이름 접미사 노드)이 어느 검사에도 걸리지 않거나, 반대로 리그 있는 모델이 모두 거부됨 | MT-193(리그 통과 · 카메라·방향광은 F·R 재귀에서 거부, B·B*는 속을 못 봄) · MT-186(허용 노드 18종 오탐 0) | P4 / P5 — REQ-PROC-152 |
| AR3-103 (MINOR — R3 재검증) | 읽지 않은 상태(잠금 `held`·부팅 실패)나 빈 지문으로 PRIMARY 쓰기가 불려 대조 없이 기본 SaveData로 덮음 | **재현** SD-T28(NOT_LOADED 쓰기 0·`flush` no-op, 빈 지문 = 만들기만 → 있는 파일이면 충돌 사본, `FP_UNCHECKED`는 설정만) · SD-T26(held 경로) | P1 — REQ-PROC-113 |
| AR3-104 (MINOR — R3 재검증) | 엔진 파일 로그가 두 번째 인스턴스에서 첫 인스턴스의 `godot.log`를 돌리고 줄이 섞임(ARCHITECTURE G-16 실측) · IT-SL-11의 "로그 바이트 0" 거짓 실패 | PS-T15(엔진 파일 로그 끔 — `.pc` 키 포함) · IT-SL-11 기대값 정정(BoKo 파일·`logs/` 바이트 0, 엔진 캐시 변화는 기록만 — U-AR-22) | P1 — REQ-PROC-113 |
| AR3-201 (MINOR — 좁은 재검증 V1) | 손으로 쓴 `ext_resource` 글자 변형(`path` 칸의 `uid://`·상대 path·공백·여러 줄·같은 칸 2개)이나 어느 계층에도 없는 대상으로 presentation 씬이 infrastructure 스크립트를 붙여도 계층 검사 통과(V1-E1 #3~#8 — Godot는 실제로 붙임) | **재현** LC-T31(엔진 출력 기준·텍스트 흉내 일치·`target-unknown`) · **재현** MT-195(모듈 쪽 같은 변형 — 실제 대상 기준 거부, 오탐 0) — MODULE_SYSTEM §12.3 G′ 인용 | P1(LC) · P4 / P5 — REQ-PROC-103·152 |
| AR3-202 (MINOR — 좁은 재검증 V1) | 스키마를 올린 첫 업데이트 뒤 `load_or_create()` 안의 마이그레이션 쓰기가 빈 지문(= 없을 때만 만들기)으로 불려 충돌 모드 → 모든 실행의 아이 진행이 충돌 사본에만 가고 PRIMARY는 옛 버전 | **재현** SD-T29(마이그레이션·복구 쓰기 뒤 일반 저장이 PRIMARY에, 다시 실행해도 충돌 0, 다른 인스턴스 쓰기는 여전히 충돌) · SD-T16(premigrate 보관) · SD-T28(빈 지문 안전장치) | P1 — REQ-PROC-113 |
| AR3-203 (MINOR — 좁은 재검증 V1) | 모듈 폴더 복사 회귀(MT-194)가 실측과 다른 기대값("둘 다")으로 언제나 실패하거나, Core 자산을 모듈로 복사해 Core 씬이 모듈 파일을 인스턴스하는데 아무 검사도 못 봄(V1-E3·E4) | MT-194 기대값 정정(**정확히 한쪽** `UID_MISMATCH`, `uid-duplicate` = 겹친 파일 × 2) — MODULE_SYSTEM §12.3 인용 · **재현** LC-T32(Core 자산 복사 → `uid-duplicate` + Core 씬 `uid-mismatch`·presentation → modules) | P1(LC) · P4 / P5 — REQ-PROC-103·152 |
| AR3-204 (MINOR — 좁은 재검증 V1) | 설정 회귀 테스트가 `get_setting()`으로 판정해 기능 덮어쓰기(`.pc`)가 빠진 고장 설정에서도 통과(V1-E5) — 엔진 파일 로그가 다시 켜져도 모름 | PS-T15 판정 정정(`get_setting_with_override()` + 실행 뒤 `godot.log` 없음, 고장 견본으로 실패 확인) · §3.10 PS 설정 값 판정 규칙(PS-T02·T03·T04·T09·T10·T13) | P1 — REQ-PROC-113 |
| AR3-205 (MINOR — 좁은 재검증 V1) | BoKo 클래스 `class_name`이 Godot 네이티브 클래스 이름(4.5+ `Logger` 등)과 같아 `Parse Error: … hides a native class`로 로드 실패 — 그 클래스를 받는 모든 스크립트가 깨짐 | **재현** LC-T30(R-10 `hides-native` — `class_name Logger` 위반, `BokoLog`·`EngineErrorCapture` 통과) · C2 스크립트 전수 로드(V3 — 파싱 오류 0) | P1 — REQ-PROC-103·111 |
| AR3-008 (MINOR) | 같은 세대 안의 늦은·중복 완료가 다음 명령의 완료로 받아들여짐 | CE CD-T11(디스패처) · CE EC-T35(컨트롤러 이중 방어) | P3 — REQ-PROC-134·136 |
| AR3-009 (MINOR) | headless 기준 해답은 통과인데 게임에서 `time_limit` | CE EC-T38(명목 시간·경계) · CE EC-T39(시간원 하나) · IT-CE-14(표현이 명목 표 안) · IT-CE-15(화면 누적 ≤ headless 누적) | P3 / REQ-PROC-135·145 |
| AR3-020 (MINOR) | 보드에 새 상태 필드를 더하고 `state_key()`에 빠뜨려 정상 프로그램을 "끝없는 반복"으로 끊음 | CE SIM-T52(열쇠 = 스냅숏 정규 직렬화) · CE **SIM-T53(분류 안 된 새 필드 → 실패)** · CE SIM-T54(중간 restore = 끊지 않은 실행) · CE VM-T45(VM 프레임 필드 분류) | P3 — REQ-PROC-136 |
| AR3-021 (MINOR) | 정상 오류 경로 테스트가 BokoLog → `push_error`로 깨지거나, 싱크를 바꾼 뒤 예상 밖 오류를 놓침 | DT-12(규칙) · SELF-13 | P1 — REQ-PROC-115 |
| AR3-012 (MINOR) | 일시적 공유 위반으로 삭제·rename이 실패하면 다음 저장까지 PRIMARY가 없거나 진행을 잃음 | SD-T27(재시도·최종 실패 상태 = ARCHITECTURE §5.4 표) · SD-T24(실제 Windows, P8) | P1 — REQ-PROC-113 |
| AR3-017 (MINOR) | 4K·고배율에서 퍼즐 SubViewport가 상한 없이 커지거나, 편집·모달 아래에서도 매 프레임 다시 그림 | PB-T10(상한·갱신 정책) + 측정 PT-AB 4K 행·BENCH-10(한글 폰트) — PERFORMANCE_PLAN §5.10 | P1(BENCH-10) · P3 — REQ-UI-906 보고 |

---

## 4. CI 파이프라인 (로컬 스크립트 기준 — ADR-0021)

외부 CI 서비스는 **선택**이다(BRIEF §7-9, D-023 — 사용자 승인 시만, PERFORMANCE_PLAN U-PP-09). 정본은 저장소의 스크립트이고, 개발 머신에서 **명령 한 줄**로 돈다(REQ-TEST-024).

```bash
tools/ci/run_ci.sh                 # headless 파이프라인 C0~C10 (매 작업 단위·커밋 전) — 기본 = --phase 0(요구 집합이 비어 R1은 공집합, R2~R5는 언제나 판정)
tools/ci/run_ci.sh --phase 3       # + 그 Phase의 "있어야 할 테스트" 기준(§5)으로 R 판정
tools/ci/run_ci.sh --windowed      # + 창 모드 작업 W1~W3 (Phase 게이트·UI 변경 시, macOS 개발 머신)
tools/ci/run_ci.ps1 [-Phase N]     # Windows 기기용 같은 단계(P8) — v0.7.35: 지금 만들지 않음(D-165 ① Windows 차례에 다시 묻는다 · 그때까지 Windows 스모크는 smoke_release.ps1 초안만)
```

### 4.1 단계·명령·외부 타임아웃

모든 Godot 호출은 **외부 타임아웃** 안에서(macOS·Linux: 스파이크 perl 래퍼 `spike/tools/to`를 `tools/ci/to`로 옮김 — 시간 초과 시 SIGKILL·종료 코드 124 / Windows: `Start-Process -PassThru` + `WaitForExit(ms)` + `Kill()` → 124), `< /dev/null`, `-d`·`--check-only` 금지(ADR-0002). 표준 출력·오류는 단계별 로그 파일로.

| 단계 | 하는 일 | 명령(요지) | 타임아웃 | 판정 신호 | 실패 시 |
|---|---|---|---|---|---|
| **C0** 환경 확인 | 엔진·도구 버전, 실행 폴더 생성, 시작 시각·커밋 기록 | `godot --version` = **`4.7.2.stable.official.ed1daf0bf`**(정확히 — ADR-0001), `addons/gdUnit4/plugin.cfg`의 `version="6.2.3"`, `python3 --version` ≥ 3.10, `git rev-parse HEAD`·`git status --porcelain`(dirty 여부), `build/ci/<run_id>/`가 **없던 폴더**인지 | 30 s | 문자열 일치 | **중단**(이후 단계 무의미) |
| **C0b** 가져오기 전 텍스트 검사 (수정 라운드 2 — R3 AR3-010, MODULE_SYSTEM §9 정본) | **엔진을 띄우기 전에** `modules/**`의 `.import`(`import_script/path`·`nodes/root_script`)·`.gd` 위치(R-9)·`@tool`·`static`·씬 텍스트 금지 규칙(MODULE_SYSTEM §3.6.2 — method 트랙·Expression·`[connection]`·씬 밖 NodePath·허용 밖 타입)을 본다 — `--import`·에디터가 그 코드를 먼저 실행하지 않게. 규칙 데이터 `core/data/modules/module_script_rules.json` `scene_rules`가 아직 없으면(P4 데이터) MODULE_SYSTEM §3.6.2a 표의 같은 값을 내장 기본값으로 쓰고 출력 첫 줄에 그 사실을 적는다(v0.7). **v0.7.14(Queen D-086 RA-01·RA-09 · D-088 CR-FS3 — 정본 MODULE_SYSTEM §9.5 v0.7.7)**: 모듈 원본 트리의 새 위반 `REMAP_FILE`(옆 `.remap` 파일 — 대소문자 무관) · `HIDDEN_FILE`(이름이 `.`으로 시작하는 파일·폴더) · `SYMLINK`(링크 파일·폴더 — 이름과 무관, 따라 들어가지 않음). 예외는 `modules/.gitkeep`(모듈 루트 자리 표시)과 **정확히 `.DS_Store`인 파일** 하나(Queen Q-FS1 — 조용히 건너뜀, 대소문자 변형·`._*`·그 이름의 폴더는 위반 — 같은 상수 `ModuleRemapRules.IGNORED_OS_FILE`를 시험이 대조) | `python3 -I tools/ci/pre_import_check.py` | 60 s | `PRE_IMPORT_CHECK RESULT: PASS violations=0 files=<m>`(PI) | **중단**(C1 `--import`를 하지 않는다 — 이후 단계 미실행, 판정 FAIL) |
| **C1** 깨끗한 import | `.godot/` 삭제 후 전역 클래스 캐시·리소스 가져오기 — **매번** | `rm -rf .godot && godot --headless --path . --import` | 300 s | V1·V2 | **중단** |
| **C2** 스크립트 전수 로드 | 모든 `.gd`(애드온·gdignore 폴더 제외)를 Logger와 함께 로드. 실행 중인 `check_scripts.gd` 자신은 다시 로드하지 않고 `files=N`에만 센다(4.7.2에서 자기 재로드 = `Internal script error! Opcode: 31` 뒤 멈춤 — P1-A 실측, v0.7) | `godot --headless --path . --script res://tools/ci/check_scripts.gd` | 120 s | `CHECK files=N errors=0`(V3·V10) | 계속(증거 수집) |
| **C3** 계층 검사 | R-1~R-19(ARCHITECTURE v0.5 §2.4) | `tools/ci/check_layers.sh` (내부: `--script res://tools/development/layer_check.gd -- --rules res://tools/development/layer_rules.json`) | 120 s | `LAYER_CHECK RESULT: PASS violations=0 files=<m>`(L1) | 계속 |
| **C4** 정적 도구 | 하드코딩 문장(L10N-003), 후처리·그림자·노드 종류, 자산 폴리곤·텍스처, 스타일, **계획 테스트 ID 추출** | `--script res://tools/development/i18n_check.gd`, `…/scene_perf_check.gd`, `…/asset_check.gd` 각각 표식 줄 `<TOOL> RESULT: PASS|FAIL …`, `tools/ci/check_brand.sh`(가칭 폐기 — PS-T12, 표식 `BRAND_CHECK RESULT:`), `gdlint`·`gdformat --check`(gdtoolkit **4.5.0** 고정, venv — Phase 1에 `gdlintrc` 합의 뒤 게이트로. **v0.7.7 D-047 재결정(Queen D-056)**: 켜지 않음 유지 — gdtoolkit 4.5.0이 이미 쓰는 문법(`@abstract`·형 붙은 반복 변수)을 못 읽어 거짓 실패가 날 수 있고, 정확성은 정적 타입 경고 = 오류·계층 검사·반박 검토가 맡는다. P7에 경고 전용으로 다시 본다), `python3 -I tools/ci/extract_planned_tests.py` · (v0.7.33 — P7-T2 · D-145 · D-157) **`C4_paths`** 저장소 경로 길이 `python3 -I tools/ci/check_path_length.py --repo <저장소>`(추적 파일 경로 최대 길이 ≤ 230자 — 경고 검사: PASS · WARN 모두 종료 0, 마지막 줄 `PATH_LENGTH RESULT: PASS\|WARN\|FAIL max= limit= over= files= clone_root_budget= source=git\|walk longest=`) | 도구당 120 s | T1, R(정적 부분), PL1 | 계속 |
| **C5** 모듈 검증 CLI | 출시 모듈 전체 FULL(기준 해답 실행 포함) | `tools/ci/check_modules.sh --all --profile full --out build/ci/<run_id>/module_report.json` | 300 s(MODULE_SYSTEM M1) | M1~M7 | 계속 |
| **C6** GdUnit4 (headless) | 단위·통합·모듈·시나리오 | `godot --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode **-c** -a res://tests/unit -a res://tests/integration -a res://tests/module -a res://tests/scenario -a res://tests/performance <-i 창 모드 전용 suite…> -rd res://build/ci/<run_id>/gdunit`(v0.7.3 — `tests/performance` 추가: Queen Q-FX2-3, 벤치 실행기 연기 시험 `test_bench_runner_smoke.gd`가 매 CI에. v0.7.6 — 자동 대리 점검 분석기의 파이썬 시험 `tests/unit/tools/test_auto_playcheck*.py`(v0.7.9 — 지금 24개, `MIN_TESTS` 24)를 `tests/unit/tools/test_auto_playcheck_python_suite.gd`가 하위 프로세스로 돌린다 — 실패하거나 24개 아래로 줄면 실패, Queen D-053·수정 라운드 2 F-8 · P3 착수 묶음 Q-FX3-2 · D-058 D-REQ5) | **21000 s**(v0.7.38 — D-182: Phase 8 게이트 1회차 `20261222T101534Z-b1e893e-zybq` 실측 C6 3,888.7 s · PR 안쪽 4,021.2 s(testcase 2,189) × 5 = 20,106. 이전 17000 s = v0.7.36 — P8-T · Queen: 실측 최대 3,063.9 s(run `20261221T234111Z-554a041-gjc3`, testcase 1,979, 부하 중) × 5 = 15,320 — Core 0.3.5(단계 1.5)의 작업자 셋이 시험을 더하는 중이라 16,000이면 곧 다시 끝에 걸려 17,000으로 정함. 도구 세 곳 같은 커밋. 이전 15000 s = P6-M 2026-12-18 — headless 3표본 2,800.5 · 2,791.7 · 2,995.8 s(run `20261218T111417Z-faac11c-zwle` · `20261218T180657Z-050105e-x1cj` · `20261218T195008Z-ef726d2-4hn4`, testcase 1,880 — `PHASE6_NOTES_M.md` 7절) → 최대 × 5 = 14,979 s → 15,000 s(`tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]` 같은 커밋 · `tools/ci/run_tests.sh` 기본값 · `tools/ci/plug_rehearsal.py` 안쪽 `tests` 한도는 소유자에게 같은 값 요청). 이전 9900 s = P5-M 2026-12-12 — 조용한 기계 3표본 1,942.6 · 1,974.7 · 1,971.3 s(run `20261212T091933Z-d20efe9-533u` · `20261212T135529Z-6e20977-95dz` · `20261212T151502Z-3a34ad9-twz8`, testcase 1,650 ~ 1,656 — `PHASE5_NOTES_M.md` 7절) → 최대 × 5 = 9,874 s → 9,900 s(Queen D-106). 이전 5000 s = v0.7.13 — Queen D-086: P4-I2 실측 981.4 · 975.2 · 972.1 s(커밋 `239d2c1`, testcase 1,400, 부하 평균 4~10 — `PHASE4_NOTES_I2.md` §5.3) → 최대 × 5 = 4,907 s → 5,000 s. `tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`·`tools/ci/run_tests.sh` 기본값은 P4-FT가 같은 값으로 — Queen이 같은 날 병합. 이전 2400 s = v0.7.9 Phase 3 단계 4 실측 476.2 s × 5, 2100 s = v0.7.6 실측 409 s × 5, 1500 s = v0.7.4 실측 약 250 s) | V2(종료 0)·V4~V9·V11 | 계속 |
| **C7** 풀이 가능성 대조 | 스테이지 수 = CLI가 푼 수 = C6 로그 `SOLVE_CASE … PASS` 스테이지 수(v0.7.12 — E-6) | `python3 -I tools/ci/check_solvability.py <run_dir>` | 60 s | S1 | 계속 |
| **C8** "있어야 할 테스트" | 계획 ID ↔ 소스 태그 ↔ XML 실행 결과 | `python3 -I tools/ci/check_required_tests.py <run_dir> --phase N` | 60 s | R1~R5(§5) | 계속 |
| **C9** 종합 판정 | V1~V11·PI·L1·T1·M1~M7·S1·R1~R5·G1(v0.7.1 — §4.2, C-5)·PL1(v0.7.33 — 경고) | `python3 -I tools/ci/judge_ci.py <run_dir>` → `verdict.json` · 마지막 줄 `CI_VERDICT RESULT: PASS|FAIL failed_checks=<n>` | 60 s | 전부 PASS여야 PASS | — |
| **C10** 보고서 | 사람용 요약(Phase 보고서에 그대로 붙임) | `judge_ci.py`가 `summary.md` 생성 | — | — | — |
| W1 창 모드 GdUnit | `tests/ui/`·이름이 `*_wnd.gd`인 suite(입력 흉내·렌더 필요 — v0.7.3 P2: SCN-01·02·셸 창 4·탐험 화면 색 2·성능 창 2(실물 `GodotPerfSource` 렌더 시간 + **벤치 실행기 실제 창 1회** — B-06), 합 10) | 위 C6 명령에서 `--headless`·`--ignoreHeadlessMode` 빼고 창 모드 `--windowed --resolution 1920x1080`, `-a res://tests/ui …` | **7500 s**(v0.7.38 — D-182: 게이트 1회차 `20261222T101534Z-b1e893e-zybq` 1,362.0 s × 5 = 6,810. 이전 6000 s = v0.7.36 — D-163 ②: 게이트 run `20261221T122439Z-0918939-hvvs` 1,164.1 s × 5 = 5,821 → 6,000. 이전 3500 s = v0.7.28 — Queen D-124 · D-126: 창 게이트 표본 2개 — run `20261218T230319Z-ce2c44d-8ljd` 665.1 s · Phase 6 게이트 run `20261219T064745Z-f4182ea-yarq` 684.4 s(15 testcase) → 최대 × 5 = 3,422 → 3,500 — 표본이 더 모이면 다시 정한다. 그 앞 3400 s = v0.7.27 Queen D-122: `8ljd` 665.1 s × 5 = 3,326 → 3,400(표본 1개). 이전 3000 s = P5-M 2026-12-12 — 풀린 화면 3표본 580.3 · 555.6 · 555.5 s(위 C6과 같은 세 run, 15 testcase) → 최대 × 5 = 2,902 → 3,000. 그 앞 2900 s = v0.7.16 — Queen D-091: 풀린 화면 P4 창 suite 실측 554 · **560.2(게이트 run `20261211T094528Z-6de6498-cm6w`)** · 556 s(15 testcase) — 최대 × 5 = 2,801 → 2,900. 앞 한도 1200 s는 P3 실측 171 s 기준, 2800 s는 첫 표본 554 s 기준) | V 규칙 동일(별도 `gdunit_wnd/`) | — |
| W2 화면 순회·기준 그림 | UI_UX_SPEC §11.2 `ui_tour` 48장 비교 + 해상도 매트릭스 일부 | `godot --path . --windowed --resolution WxH -- --ui-tour --out build/ci/<run_id>/screens/` | 해상도당 180 s | 기하 검사 실패 0, 그림 차이는 "사람 확인 요청"(자동 실패 아님 — UI_UX §11.2). **건너뜀(창 조건)**(v0.7.34 — P7-T2 · Queen D-160): 그 해상도 창이 모니터의 쓸 수 있는 영역(macOS NSScreen visibleFrame — 메뉴 막대 · Dock 뺌, `ui_w2.sh --screen`으로 줄 수 있음)에 안 들어가고(가로 > W 또는 세로 > H − 제목 막대 40 — UX-A03과 같은 규칙) 찍힌 그림이 목표보다 작으면(창 관리자가 줄임 — 예전 크기 불일치) 그 해상도는 실패가 아니라 건너뜀: 줄 `W2_SKIP <W>x<H> got=… reason=…` · 결과 `W2_RESULT: PASS_WITH_SKIPS … skipped=…` · 판정 W2 = **warn**(통과로 세지 않음 · 실패도 아님 · `warnings` 한 줄). 들어가는 해상도(1920×1080 모니터에서는 1280×720)는 예전 그대로 판정 — 크기 다름 · 앱 실패 · 그림 빠짐 = FAIL. 모든 해상도를 건너뛰면 FAIL. 화면을 못 읽으면(macOS 밖) 건너뜀 없음 | — |
| W3 성능 스모크 | BENCH-01·02 10 s(M4, **판정 아님** — 회귀 감지: 직전 M4 기록 대비 `fps_avg` 20 % 넘게 나빠지면 경고) | PERFORMANCE_PLAN §7 | 120 s | 경고만 | — |
| **CU** G-1·G-1′ 변경 범위(v0.7.18 — P5-T, MODULE_SYSTEM §10.3) | `--phase ≥ 5`면 언제나: 콘텐츠 병합 목록 `tools/ci/check_core_untouched.json`(Queen이 병합마다 한 줄)의 병합마다 `check_core_untouched.sh [--modify] --merge M`(= `M^1 M^2`)을 다시 돌리고, `since` 뒤 새로 생긴 `modules/` 폴더가 모두 PASS인 add 병합에 들어 있는지 본다 | `tools/ci/check_core_untouched.sh --list tools/ci/check_core_untouched.json` → `logs/CU_core_untouched.log` | 300 s | 병합마다 `CORE_UNTOUCHED RESULT:` + 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS\|FAIL merges= pass= fail= required= uncovered=`(CU1) | 계속 |
| **PR** G-3 플러그 리허설(v0.7.18 — P5-T, MODULE_SYSTEM §10.3) | `--rehearsal`(게이트 — `--phase ≥ 5`면 필수): C6 뒤, 커밋된 HEAD의 임시 작업 트리(`git worktree add --detach`)에 `docs/module-system/examples/sky_garden/`을 `modules/sky_garden/`로 복사 → C0b 같은 검사 → `--import` → `check_modules.sh --all --profile full` → `run_tests.sh`(headless) → `git status --porcelain` → 이 실행의 `module_report.json`·`gdunit/` XML과 비교(① 월드 +1 ② 기존 보고 항목 같음 ③ 기존 testcase 결과 같음 ④ 상태 줄 = 리허설 폴더뿐) → 그 작업 트리만 지움 | `python3 -I tools/ci/plug_rehearsal.py run --before <run_dir> --repo <repo> --phase N` → `logs/PR_plug_rehearsal.log` · `<run_dir>/rehearsal/` | **22100 s**(v0.7.38 — D-182: 안쪽 한도 합 120 + 60 + 300 + 300 + 21,000 + 120 + 120 = 22,020. 이전 18100 s = v0.7.36 — P8-T · Queen: **안쪽 한도 합** worktree 120 + pre_import 60 + import 300 + modules 300 + tests(= C6) 17,000 + status 120 + cleanup 120 = 18,020 → 18,100. 이전 16100 s = P6-M 2026-12-18 — 3표본 2,835.5 · 2,881.7 · 2,811.2 s(위 C6과 같은 세 run) × 5 = 14,409보다 **안쪽 한도 합**이 크다: worktree 120 + pre_import 60 + import 300 + modules 300 + tests(= C6) 15,000 + status 120 + cleanup 120 = 16,020 → 16,100. 이전 11000 s = P5-M 2026-12-12 — 3표본 1,970.9 · 2,006.7 · 2,003.2 s × 5 = 10,034보다 안쪽 한도 합 10,920 → 11,000. 이전 6000 s = 안쪽 단계 한도 합 — 첫 실측 1,192 s(run `20261211T144320Z-0049bf6-9jjp`) × 5 ≈ 5,961 s) | 마지막 줄 `PLUG_REHEARSAL RESULT: PASS\|FAIL worlds_before= worlds_after= diffs=`(PR1) | 계속 |

- **순서**: ARCHITECTURE §2.4·MODULE_SYSTEM §9.5가 정한 순서(**가져오기 전 텍스트 검사(C0b) → `--import`** → 계층 검사 → **모듈 CLI → GdUnit4**)를 따른다. C0b만은 실패하면 **중단**한다(가져오기 자체가 코드를 실행할 수 있으므로 "끝까지 돌고 C9에서 판정"의 예외 — 수정 라운드 2). Queen 지시문의 나열("GdUnit4 → 모듈 검증 CLI")과 순서가 다르지만, C2 이후 단계는 앞 단계가 실패해도 **끝까지 모두 돌고** 판정은 C9에서 한 번에 하므로 결과는 같다. 모듈 CLI를 먼저 두면 콘텐츠 오류를 몇 초 만에 본다.
- **"스테이지 풀이 가능성"** 은 실행 단계가 둘(C5 CLI의 F3, C6의 `test_reference_solutions.gd`)이고 C7이 둘을 대조한다.
- **전체 시간 = 실측 합 기준**(v0.7.13 — Queen D-086: 옛 "전체 상한 45분"(2,700 s)은 C6 한도 5,000 s 하나만으로 넘어 지웠다). 따로 고정한 전체 상한은 없다 — 단계마다 타임아웃(실측 × 5)이 상한이고, 그 합이 전체 상한이다. 게이트 보고서에는 그 실행의 **실측 합**(`run.json` `end_epoch − start_epoch`)과 단계별 소요(`stages[].duration_ms`)를 적는다. 기록: P3 게이트 `20261208T000521Z-7bd5c34-l6fe` = 664.8 s(C6 474.9 · W1 170.9 · 나머지 단계 합 약 19 s) · P4-I2 C6 = 972.1~981.4 s(전체 합은 P4 게이트 실행에서 기록). 단계 소요 시간이 3회 연속 타임아웃의 50 %를 넘으면 타임아웃을 늘리기 전에 원인부터 본다(타임아웃을 늘리는 것은 `docs/quality/TEST_PLAN.md` 변경 이력에 남기는 변경).
- **v0.7.7(Queen D-056 C-15)**: P3의 C6·W1 타임아웃은 P3 단계 6에서 P3-H 실측 × 5로 다시 정한다 — 문서·`tools/ci/ci_pipeline.py`·`run_tests.sh`를 같은 커밋에서(아래 규칙 그대로).
- 타임아웃 값은 **추정 상한**이다(현재 테스트 코드 0줄). Phase 1에 첫 실측 소요 시간을 기록하고 "실측 × 5, 최소 표의 값"으로 다시 정한다. **v0.7.3 실측 기록(C6)**: Phase 1 끝 약 132 s → Phase 2 Q-FX2-3 뒤 **약 250 s**(FX2-1 허브 물리 시험 + `tests/performance`, `PHASE2_PLAN.md` 진행 기록) — 규칙대로면 250 × 5 = 1,250 s > 표의 900 s. 표·도구(`tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`·`run_tests.sh` 기본값)는 **아직 900 s**(소요 28 % — "50 % 넘으면 원인부터" 경고선 아래). 값을 바꿀지는 도구 변경과 함께 Queen 결정(`docs/phase-reports/PHASE2_DOCSYNC.md` (나)) — 표만 바꾸면 문서 ≠ 도구가 된다.
- **아직 없는 도구(v0.6, Queen D-041)**: 도구마다 도입 Phase를 둔다 — 모듈 검증 CLI(C5·M1~M7·S1) **P4**, `i18n_check`(C4) **P1**, `scene_perf_check`·`asset_check`(C4) **P2**(`judge_ci.py` `DUE_PHASE`). 도입 Phase **전**에 도구가 없으면 그 판정은 `not_applicable`로 따로 표시한다(PASS로 세지 않고 `verdict.json`·`summary.md`·Phase 보고서에 이름을 적는다). M1~M7·S1은 여기에 `modules/` 아래 모듈 0개를 더 요구한다(모듈이 하나라도 있으면 CLI 없음 = FAIL). 도입 Phase **이상**에서 같은 상황은 FAIL. 근거: 원문 §13 P1 게이트는 「자동 테스트 통과」이고 모듈 CLI는 ARCHITECTURE §13 P4~P5 산출물이다 — P1 게이트(REQ-PROC-115)의 `CI_VERDICT RESULT: PASS`는 이 규칙 아래의 PASS다.
- **창 모드 게이트 한 번 실행**(v0.7.24 — P6-T N-T-04, Queen D-114 Q-T-2 · 단계 1.5 브리프 5절 11): 게이트 증거용 창 실행(W1~W3 포함 약 2시간)은 `tools/development/run_windowed_gate.sh --phase N`이 돌린다. 실행 전 확인 차례 = **⓪ 다른 Godot · BoKo 실행 파일 · CI 프로세스 0**(트리 확인 바로 뒤에 **시험 이름표**도 — v0.7.42 · D-206: `check_required_tests.py --tags`가 원본 글만 보고 1초 안에 빠짐 · 중복 · 고아 · 자리 · 고친 결함의 회귀 시험을 센다. 어긋나면 `WAITING reason=test_tags` 종료 8. 돌린 증거가 아니며 끝의 판정 R1 ~ R5는 그대로)(v0.7.30 — P7-T C-T-2: 있으면 결과 줄 `WAITING reason=other_godot`, 프로세스 목록을 못 읽으면 `others_unknown` — 둘 다 종료 6. 다른 실행과 겹친 창 실행의 시간 · 그리기 값이 오염되는 것을 막는다 · 시험용 `BOKO_PS_SNAPSHOT_JSON`) ① 화면 잠금(잠겨 있으면 종료 3) ② **모니터**(macOS — v0.7.33 · P7-T2 · D-157 · D-158: 켜진 모니터가 **하나**이고 주 모니터의 **논리 크기**(시스템 설정 "UI Looks like" — 없으면 화소)가 선언한 게이트 모니터 크기와 **정확히 같아야** 한다(선언하지 않으면 기본 2560×1440 — 선언 선택지는 P7-T2가 `run_windowed_gate.sh`에 더함). 아니면 결과 줄 `WINDOWED_GATE RESULT: WAITING reason=monitor main=<W>x<H> displays=<n> need=single <W>x<H> source=…`, 못 읽으면 `display_unknown` — 둘 다 종료 5(실패가 아니라 "창 실행 대기"). 게이트 실행 뒤 같은 값을 다시 읽어 바뀌었으면 `WINDOWED_GATE WARNING monitor_changed before=… after=…` 한 줄(종료 코드 그대로 — Queen이 본다). 까닭: 작은 주 모니터에서는 W2의 큰 창이 줄어 끝에서 크기 불일치 하나로 실행 전체를 버리고(D-108), 더 큰 모니터 · 둘째 모니터는 옛 조건(v0.7.24 — 2560×1440 **이상** · `display_too_small`)을 지나 실행 중 모니터가 빠지기도 했다(P7-I2). **게이트 모니터 = 단일 1920×1080(사용자 D-158 — 기본 2560×1440)** · UX-A03의 3840×1080 · 1600×1200 · 1280×1024 창은 건너뜀(창 조건 — 이유 기록 · 통과로 세지 않음) · 그 크기는 headless UX-A08이 덮는다(게이트 요약 · PHASE7_REPORT에 적음). W2도 같다(v0.7.34 — Queen D-160): 1920×1080 · 2560×1080 · 1920×1200은 창이 줄어 건너뜀(위 W2 행) · 1280×720만 판정 — 게이트 요약 `WINDOWED_GATE W2 status=PASS_WITH_SKIPS …` + 해상도마다 `WINDOWED_GATE W2_SKIP <W>x<H> got=… reason=…` · 마지막 줄 `w2=`. 게이트 명령 = `run_windowed_gate.sh --phase 7 --monitor 1920x1080`. **모니터 둘을 켜 둔 컴퓨터(Queen D-204)**: `--displays 2`로 **미리 선언**하면 주 모니터 크기(기본 2560×1440)는 똑같이 요구하고, 끝난 뒤 ⓐ 모니터 구성이 그대로인지 ⓑ 창이 모두 주 모니터에 있었는지(`tools/development/gate_displays.py` — W1 전체 화면 크기 · W2 화면 크기)를 본다. 하나라도 어긋나면 PASS여도 종료 7. 선언하지 않으면 전과 같다(하나만). **종료 7 뒤(v0.7.43 — Queen D-210)**: 창 결과만 버리고, 같은 커밋에서 `tools/development/rerun_gate_windows.py <run_id> --monitor <W>x<H> [--displays N]`로 W1 · W2만 다시 돌린다(창 없는 단계는 모니터와 무관하므로 그대로). 앞 실행은 고치지 않고 `<run_id>-windows<n>` 사본에서 C7 · C8 · 판정까지 다시 하며, 앞뒤로 모니터가 선언대로인지 본다. **판정이 PASS가 아닌 실행 · 다른 커밋 · 더러운 트리는 거절한다**(종료 4 — 불합격을 통과로 바꾸는 길이 아니다). macOS 밖은 건너뜀(P8)) ③ 커밋된 깨끗한 트리(G1 — 아니면 종료 4). `--preflight`는 이 네 확인(⓪ ~ ③ — v0.7.30)만 하고 실행하지 않은 채 종료 0으로 끝난다(2시간 실행 전에 조건만 보는 길). 시험용 환경 변수 `BOKO_DISPLAY_PROFILE_JSON`(가짜 모니터 정보 파일 — 검사 자체 시험용, 게이트 실행에 쓰지 않음).
- **Phase 8 게이트 명령**(v0.7.35 — Queen D-166 결정 15): `run_windowed_gate.sh --phase 8 --monitor 1920x1080` — Phase 7과 같은 단일 1920×1080(D-158 꼴). UX-A03 · W2의 건너뛴 크기는 통과로 세지 않는다(위 W2 행 · 창 게이트 줄 그대로). 포장 · PCK 대조 · 릴리스 스모크는 CI 단계가 아니다 — 같은 게이트 커밋에서 CI 밖 도구로 돈다(§6.2 REQ-PROC-181 ⑧).
- **Phase 8 첫 CI 변경의 시간 한도**(v0.7.35 — Queen D-163 ② · D-166 결정 4): 규칙은 그대로 **한도 ≥ 최근 실측 × 5**(위 "전체 시간" 줄 · 단계 표 — 문서와 도구는 같은 커밋). Phase 7 게이트 run `20261221T122439Z-0918939-hvvs`(D-162) 실측으로 이 규칙을 넘었거나 여유가 없는 한도를 **P8의 첫 CI 변경 커밋 하나에서 함께** 고친다(조사 `docs/phase-reports/PHASE8_SURVEY_TESTS.md` G-2 표):

| 한도 | 곳 | 지금 | hvvs 실측 | × 5 | P8 첫 CI 변경 |
|---|---|---|---|---|---|
| W1 단계 | `tools/ci/ci_pipeline.py` `TIMEOUTS["W1"]` · 위 W1 행 | 3,500 s | 1,164.1 s | 5,820.5 s | **6,000 s**(D-163 ② — 정해짐) |
| UX-A03 시험 | `tests/ui/test_puzzle_layout_windowed.gd` 시험 한도 | 3,000 s | 644.6 s | 3,223 s | **3,300 s**(D-163 ② — 정해짐) |
| PR 안쪽 `tests` | `tools/ci/plug_rehearsal.py` 안쪽 한도(= C6 값) | 15,000 s | 3,030.4 s | 15,152 s | **17,000 s**(최대 실측 3,035.3 s × 5 = 15,177 + 0.3.5 시험 몫) · PR 단계 **18,100 s**(안쪽 한도 합 18,020) |
| C6 단계 · `run_tests.sh` 기본 | `ci_pipeline.py` `TIMEOUTS["C6"]` · `tools/ci/run_tests.sh` | 15,000 s | 2,999.2 s | 14,996 s | **17,000 s**(P8-T CI 3,063.9 s × 5 = 15,320 + 0.3.5 시험 몫) |
| SCN-07 `test_w2_w4_full_autoplay` | `tests/scenario/test_w2_w4_playthrough.gd` 시험 한도 | 1,800 s | 556.4 s | 2,782 s | **2,900 s**(최대 실측 557.8 s × 5 = 2,789) |
| IT-SL-08 `test_kill_mid_session_recovers` | `tests/integration/save/test_kill_mid_session.gd` 시험 한도 · 하네스(하위 프로세스) 한도 | 540 s · 480 s | 139.8 s | 699 s | **810 s · 750 s**(최대 실측 140.8 s × 5 = 704 — 하네스 한도가 먼저 걸려 둘을 함께) |

  - **다시 정함**(v0.7.38 — D-182, Phase 8 게이트 1회차 `20261222T101534Z-b1e893e-zybq` 실측 × 5가 위 표의 값을 넘음 — 시험 1,969 → 2,189): W1 1,362.0 s → **7,500 s** · UX-A03 826.4 s → **4,500 s** · C6 = `run_tests.sh` = PR 안쪽 4,021.2 s → **21,000 s** · PR 단계 **22,100 s** · 한도를 적지 않아 기본 300 s에 걸리던 긴 시험 둘(`test_what_is_missing_shakes_and_where_it_is_glints` 125.2 s → 700 s · `test_pseudo_locale_xx_no_overflow` 111.1 s → 600 s). SCN-07 557.1 s · IT-SL-08 147.0 s는 표의 값 그대로 규칙 안이다
  - **출시 섬만 센다**(v0.7.38 — D-182): 섬 · 스테이지의 **개수**나 실측 상한을 보는 시험은 `tests/support/shipped_worlds.gd`의 목록으로 센다. 규칙 검사는 끼운 섬에도 그대로 한다. PR 리허설은 창 게이트까지 미루지 않는다 — 시험을 많이 더한 뒤에는 headless CI를 `--rehearsal`로 한 번 돌린다
  - 규칙 안이라 그대로 두는 한도(hvvs 실측): SCN-06 2,200 s(410.4) · UX-A08 1,600 s(301.5) · LK-T11 600 s(86.4) · W1 대본 1,500 s(174.3) · BUG-0064 80칸 1,800 s(128.1) · W2 1,500 s(199.9) — 같은 조사 표.
  - **값 정하기**(v0.7.36 — 정해짐): 표의 마지막 칸이 도구의 값이다. 실측은 P8 새 시험을 더한 트리 · 다른 작업자가 같이 도는 동안의 값과 P7 게이트 무렵 다섯 run의 최대다. C6 · PR 안쪽 · PR 단계는 Core 0.3.5(단계 1.5)가 더할 시험 몫까지 Queen이 정했다. 한도끼리의 관계(C6 = `run_tests.sh` = PR 안쪽 · PR ≥ 안쪽 합 · hvvs × 5 이상)는 `tests/unit/tools/test_ci_tools_p8.gd`가 본다. 50 % 경고선 · "늘리기 전에 원인부터"는 그대로.

### 4.2 판정 규칙 전체 (C9 — 하나라도 어긋나면 FAIL)

| # | 검사 | 잡는 함정 | 출처 |
|---|---|---|---|
| V1 | 모든 단계가 타임아웃 안에 끝남(124·137 = 실패) | 무한 대기(진입 함수 런타임 오류·assert) | ADR-0002 |
| V2 | C0~C4의 Godot·도구 종료 코드 0(C0b 포함, C4는 실제로 돈 도구만), C6 GdUnit4 종료 코드 0(100 실패·101 경고·103 headless 거부·104 버전·105 스크립트 오류) | 일반 실패 | ADR-0002 |
| V3 | C2 출력에 `CHECK files=N errors=0`, N ≥ 1 · `project.godot`에 `[gdunit4] report/godot/push_error=true` | exit 0 파싱 오류, push_error가 통과로 처리됨 | ADR-0002(위험 항목 권고 반영) |
| V4 | `build/ci/<run_id>/gdunit/` 아래 `results.xml`이 **정확히 1개** | import 전 실행·러너 로드 실패(exit 0 + XML 없음) | ADR-0002 |
| V5 | XML의 `<failure`·`<error` **요소 수** = 0 | 루트 `failures="0"`인 런타임 오류 | ADR-0002 |
| V6 | **suite 파일마다** `<testcase>` 요소 수 = 그 파일의 `func test_` 정의 수(정적), 전체 합도 같음. `tests` 속성은 쓰지 않는다. 정적 계수 대상 = `tests/{unit,integration,module,scenario,performance}`의 `test_*.gd`(또는 `GdUnitTestSuite` 상속) 파일(v0.7.3 — `performance` 추가: Queen Q-FX2-3, `judge_ci.py` `TEST_SUITE_ROOTS`. 창 모드 `tests/ui`는 W1이 같은 방식으로 따로) | 조용히 빠진 테스트 파일, **fail-fast로 실행 안 된 테스트(B5-T1)** | ADR-0002 강화 |
| V7 | C2~C6 로그에 `Parse Error:`·`Failed to load script`·`SCRIPT ERROR` 없음 — 단 의도적 오류 테스트가 남기는 줄은 `tests/expected_log_errors.json`(테스트 ID·패턴)에 등록된 것만 허용(Phase 1에 `assert_error` 감싼 오류가 로그에 찍히는지 확인 후 필요하면 사용) | 프레임워크가 못 본 로드 실패 | ADR-0002 + MODULE_SYSTEM M7 |
| V8 | 건너뛴 테스트 0: XML `skipped` 합 = 0, `<skipped` 요소 0 — 예외는 `tests/waivers.json` 승인 목록(§5.5)만 | "있는데 안 돈" 테스트 | 신규 |
| V9 | **신선도**: ① 실행 폴더가 C0 전에 없었다 ② 모든 산출물(판정 뒤에 쓰이는 판정기 자신의 로그 `logs/C9_*` 제외)의 수정 시각 ∈ [시작, 끝] ③ XML 모든 `testsuite@timestamp`(UTC, B5-T2) ∈ [시작 − 2분, 끝] ④ `module_report.json` 머리 `validator`가 있고 수정 시각이 C5 시작 뒤 | 옛 결과를 읽음 | 신규(ADR-0002 V4 확장, MS M4) |
| V10 | C2의 `files=N`이 바깥에서 센 `.gd` 수(애드온·숨김 폴더·`.gdignore` 폴더 제외, `check_scripts.gd` 자신 포함)와 **같다** | 검사기가 일부만 로드 | 신규 |
| V11 | GdUnit4 로그의 `Overall Summary` 줄이 정확히 1개, 그 `test cases` 수 = XML `<testcase>` 수, **`orphans` = 0**(ANSI 색 코드 제거 후 파싱, B5-T3) | 고아 노드 누수, 로그와 XML 불일치 | 신규 |
| V12 | (v0.7.14 — Queen D-086 RA-04 · D-088 CR-FT-2) C6 로그와, 창 모드를 돌렸으면 W1 로그에 **대문자 낱말 `PENDING`**(앞이 글자·숫자가 아님 — 소문자 `pending=0`은 아님)이 든 줄이 **0** — 모든 Phase에서 하나라도 있으면 FAIL. 출력 = `verdict.json`·`summary.md`의 V12 행(값 `C6=<n> W1=<n>` + 처음 표식 줄 3) | "아직 단언하지 않은 몫"을 보고 줄로만 남긴 채 통과(D-078·D-084 "PENDING 0이 게이트 조건"을 사람이 로그로 읽던 것) | 신규(P4-FT) |
| PI | C0b 표식 `PRE_IMPORT_CHECK RESULT: PASS violations=0` 정확히 1개 + C1이 C0b **뒤에** 시작(`run.json` 단계 시각) | 가져오기 때 도는 코드(`import_script`·`@tool`)·실행 가능한 씬 데이터가 검사보다 먼저 실행됨(AR3-010) | MODULE_SYSTEM §9 · 수정 라운드 2 |
| L1 | `LAYER_CHECK RESULT: PASS violations=0` 표식 줄이 정확히 1개(마지막 줄) | 계층 위반, 검사기 미실행 | ARCHITECTURE §2.4 |
| T1 | C4 도구 표식 줄 PASS(`I18N_CHECK`·`SCENE_PERF_CHECK`·`ASSET_CHECK`·`BRAND_CHECK`), gdlint·gdformat 종료 0(게이트로 켠 뒤 — v0.7.7 D-047 재결정: 켜지 않음 유지, P7에 경고 전용 재검토) | 하드코딩 문장·금지 후처리·예산 초과(예산은 P7 전까지 경고 — PERFORMANCE_PLAN §5.8) | 신규 |
| M1~M7 | MODULE_SYSTEM §9.5 그대로 | 모듈 검증 거짓 통과 | MODULE_SYSTEM |
| S1 | 등록 모듈 `stage_list` 길이 합 = CLI 표식 `stages_solved` = C6 로그의 `SOLVE_CASE <stage_id> PASS` 스테이지 수(같은 id에 FAIL 줄이 없을 때만, 중복 줄은 하나 — v0.7.12 Queen D-074 E-6: 매개변수 testcase 이름 `func:i (…)`가 V6·R3과 부딪혀 testcase 대신 표식 줄을 센다. V6·R3 판정은 그대로, 자기 시험 `check_solvability.py --selftest`) | 새 스테이지가 테스트에서 빠짐(REQ-TEST-902) | 신규 |
| R1~R5 | §5 "있어야 할 테스트" | 녹색인데 계획한 테스트가 없음 | 신규(ADR-0021) |
| G1 | `--phase N`(N ≥ 1) **게이트 실행은 커밋된 깨끗한 트리에서만 pass**: `run.json`의 `commit` ≠ `nogit`이고 `dirty` = false. 일반 실행(`--phase 0`)은 dirty여도 **경고**(`warn` — failed에 세지 않음, `verdict.json` `warnings`·`summary.md` "경고" 줄) | 커밋과 다른 트리의 PASS가 게이트 증거로 남음(검토 B-08) — "커밋 없음"도 fail(Queen Q-FX3-3: C-5 제목 "커밋된 깨끗한 트리에서만 PASS") | Queen D-048 C-5(v0.7.1) |
| CU1 | (v0.7.18 — P5-T) `--phase ≥ 5`(판정기 도입 Phase 5): CU 단계가 시간 안·종료 0 · 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS` 정확히 1개 · **merges ≥ 1**(공허 통과 금지) · 병합 표식 수 = merges이고 모두 `CORE_UNTOUCHED RESULT: PASS` · `uncovered=-`. phase < 5이고 단계 기록이 없으면 검사를 만들지 않는다(기존 판정 불변) | 콘텐츠 병합이 Core·시험·문서·기존 모듈을 건드림 · 병합을 목록에 안 올려 G-1을 건너뜀 · 목록이 빈 채 통과(REQ-PROC-154 G-1) | MODULE_SYSTEM §10.3 |
| PR1 | (v0.7.18 — P5-T) `--phase ≥ 5`(판정기 도입 Phase 5) 또는 `--rehearsal` 요청(run.json `rehearsal`): PR 단계가 시간 안·종료 0 · `PLUG_REHEARSAL RESULT:` 표식 정확히 1개 = 마지막 줄, PASS · `worlds_after = worlds_before + 1` · `diffs=0`. 요청도 단계 기록도 없고 phase < 5면 검사를 만들지 않는다 | 5번째 월드를 넣으면 기존 시험·보고가 바뀜(REQ-PROC-154 G-3) · 리허설을 안 돌린 게이트 | MODULE_SYSTEM §10.3 |
| PL1 | (v0.7.33 — P7-T2 · Queen D-145 · D-157) `C4_paths` 단계가 있으면 마지막 줄 `PATH_LENGTH RESULT:` 하나: `PASS` → pass · `WARN`(추적 파일 경로가 230자를 넘음) → **warn**(경고 — failed에 세지 않음, `verdict.json` `warnings` 한 줄) · 표식 없음 · `FAIL`(목록을 못 읽음 · 파일 0) · 단계 종료 ≠ 0 → fail. 단계 기록이 없으면(옛 실행 · 자기 검증 견본) 검사를 만들지 않는다. **등급 = 경고 그대로(D-157 Q-T2-2)** — v1.1에서 결과 파일 이름을 줄인 뒤(실행 폴더 안 결과 JSON이 실행 폴더 이름을 되풀이하지 않게 — `PHASE7_NOTES_T2.md` 2.3절 B) fail로 올린다. 보관본 폴더 이름은 바꾸지 않는다(Q-T2-1 — 보고서 인용 · 매니페스트). 새 보관은 `p7m_archive.py`가 230자 넘는 경로를 미리 막는다 | Windows `MAX_PATH` 260(경로 259자) — `core.longpaths` 없이 clone하면 긴 경로를 checkout하지 못해 일부 파일이 없는 작업 트리(RD-LOW 1차 세션 2-1) | ARCHITECTURE §10.2 · D-145 |

- **`PENDING` 표식 검사 = V12(v0.7.13 — Queen D-086 RA-04 · v0.7.14 D-088 CR-FT-2 이름 — 위 표 V12 행)**: C6 로그(창 모드를 돌렸으면 W1 로그도)에 낱말 `PENDING`이 든 표식 줄(예: 모듈 오류 표의 검증기 대기 줄 · 화면 대기 줄 — "아직 단언하지 않은 몫"을 숨기지 않고 보이던 줄)이 **하나라도 있으면 FAIL**이다. "PENDING 0이 게이트 조건"(D-078·D-084)을 사람이 로그를 읽는 대신 판정기가 본다 — 검사 = `judge_ci.py` **V12**(P4-FT — 자기 시험 견본 `self_v12_pass`·`self_v12_fail`·`self_v12_w1_fail`, `test_ci_selftest.gd`), 시험 쪽 `PENDING` 갈래는 지웠다(늘 단언 — D-088).

> **PASS의 뜻**: 위 모든 줄이 PASS일 때만 "자동 테스트 통과"라고 쓴다. 그때도 보고서에는 **run_id·명령·일시·`verdict.json`의 SHA-256**을 함께 쓴다(REQ-PROC-027 "실행 명령·일시·로그 경로").

### 4.3 산출물 (`build/ci/<run_id>/` — git 제외, `build/`는 `.gdignore`)

`run_id` = `YYYYMMDDTHHMMSSZ-<커밋 7자리|nogit>-<무작위 4자>` (UTC).

| 파일 | 내용 |
|---|---|
| `run.json` | run_id, 시작·끝 UTC, 호스트(기기 이름·OS), 커밋·dirty, Godot·GdUnit4·Python·gdtoolkit 버전, 단계별 {명령, 종료 코드, 소요 ms, 타임아웃, 로그 경로} |
| `logs/C0_env.log` … `logs/C6_gdunit.log` | 단계별 표준 출력+오류 원문 |
| `gdunit/report_1/results.xml` (+ HTML) | GdUnit4 JUnit XML |
| `module_report.json` | `boko.module_report` + validator 머리(MODULE_SYSTEM §9.3) |
| `planned_tests.json` | C4가 문서에서 추출한 계획 테스트 ID 목록(§5.2) |
| `required_tests.json` | C8 결과(§5.4) |
| `verdict.json` | 검사마다 {id, pass, 값, 기대, 근거 파일} + 종합 PASS/FAIL |
| `summary.md` | 사람용 요약: 판정 표, 실패 목록, 테스트 수(층별·Phase별), 소요 시간 |

**게이트 증거로 남길 때**(Phase 보고서 작성자 = Queen — v0.7.1 수정 라운드 B-11): `python3 -I tools/ci/save_gate_evidence.py <run_dir>`가 `run.json`·`verdict.json`·`summary.md`·`required_tests.json`·`planned_tests.json`(§5.3 다음 게이트의 비교 원본 — Queen Q-FX3-2)을 `docs/phase-reports/evidence/P<N>/<run_id>/`로 복사하고(공개 저장소라 로컬 절대 경로 → `<repo>`·`<home>`, 원본 SHA-256은 따로), `results.xml`·로그 같은 큰 산출물은 `evidence.json`에 SHA-256만 적는다. 받는 실행 = `--phase ≥ 1`·PASS·G1 pass만(그 밖은 `--allow-fail`이면 결과를 적어 실패 기록으로), 대상 폴더가 이미 있으면 거부(증거는 덮어쓰지 않는다). 마지막 줄 `GATE_EVIDENCE RESULT: SAVED|REFUSED …`. 보고서 본문에 `verdict.json` SHA-256을 적는다.

### 4.4 "이번 실행의 결과인가" 확인법

1. **새 폴더 하나**: C0가 `build/ci/<run_id>/`를 만들 때 이미 있으면 즉시 실패. GdUnit4 `-rd`는 그 안의 빈 `gdunit/`을 가리킨다 → C6 뒤 `results.xml`이 정확히 1개(V4).
2. **시각 창**: `run.json`의 시작·끝 사이에 모든 산출물 수정 시각과 XML `testsuite@timestamp`(UTC)가 들어가야 한다(V9).
3. **수 맞추기**: 로그 `Overall Summary` 수 = XML testcase 수 = 정적 `func test_` 수(V6·V11), CLI 표식 `modules=`·`stages_solved=` = 보고서 내용(M5·M6·S1).
4. **증거 고정**: 보고서가 인용하는 것은 `run_id`와 `verdict.json` SHA-256. 나중에 같은 run_id 폴더 내용을 바꾸면 해시가 달라진다.
5. **사람이 쓴 "통과"는 무효**: Phase 보고서의 자동 테스트 판정 칸은 `summary.md`를 그대로 붙인 것이어야 한다(손으로 고친 숫자 금지 — REQ-PROC-027).

### 4.5 CI 판정기 자체 검증 (REQ-TEST-901 「일부러 실패시킨 테스트가 '실패'로 판정되는 것을 확인한 기록」, REQ-PROC-115)

판정기가 실패를 정말 잡는지 **일부러 망가뜨린 입력**으로 확인한다(§3.12 SELF-01~14). 두 가지 방식:

- **기록 재생(빠름, 매 실행 C9 전)**: `tests/fixtures/ci_selftest/<시나리오>/`에 미리 만들어 둔 산출물(로그·XML·종료 코드·`run.json` 조각)을 `judge_ci.py --selftest`로 판정 → 시나리오마다 기대 판정(PASS 1개, 나머지 FAIL + 정확한 검사 ID)과 일치해야 한다. `.gdignore` 폴더(엔진이 가져오지 않음). **(v0.7.1 수정 라운드 B-01·B-02·C-5)** C8 견본(`c8_*`, expected `kind: c8_live`)은 재생이 아니라 **매번 지금의** `check_required_tests.py`를 견본 소스 트리(`repo/`)·XML에 돌려 R1~R5를 판정한다(태그 삭제·오타·중복·태그 위치·XML 없음·실패·오류·건너뜀·미실행·창 모드 ID headless만·W1 실패·사라진 ID 경고) — 얼린 `required_tests.json`을 다시 읽으면 C8이 고장 나도 녹색이었다. 그 밖에 W1 견본 4개(`self_w1_pass`·`_fail`·`_missing`·`_notrun`)·G1 견본 4개(`self_g1_dirty_gate`·`_nocommit_gate`·`_dirty_plain`·`_clean_gate`)·(v0.7.18 — P5-T) CU1·PR1 견본 7개(`self_p5_gate_pass`·`self_cu_fail`·`_empty`·`_uncovered`·`self_pr_fail`·`_notrun`·`self_p5_missing` — 기존 견본 판정 불변을 같은 시험이 보인다) — 계획 표 밖(`self_id: null`, SELF ID 없음).
- **실제 실행(느림, Phase 게이트마다)**: `tools/ci/selftest_live.sh`가 저장소를 임시 폴더로 복사(`git worktree` 또는 `cp`)하고 시나리오별 테스트 파일을 하나 심은 뒤 C0~C9 전체를 돌려 기대 판정을 확인. 결과 표를 Phase 보고서에 붙인다 — 이것이 REQ-TEST-901의 "확인 기록"이다.

---

## 5. "있어야 할 테스트가 있는가" 게이트 (C8 — ADR-0021)

녹색 결과는 "**있는** 테스트가 통과했다"일 뿐이다. 계획 문서가 약속한 테스트(CODING_ENGINE §13의 241개, MODULE_SYSTEM §12.3의 164개, 이 문서 §3의 케이스, UI_UX_SPEC §11.2 UX-A01~A11)가 **실제 소스에 있고, 이번 실행에서 돌았고, 통과했는지**를 기계적으로 대조한다.

### 5.1 테스트 ID 표기 규칙 (테스트 코드 작성자가 지킨다)

| # | 규칙 | 예 |
|---|---|---|
| ID-1 | 계획된 테스트 함수 바로 위에 **문서 주석 한 줄** `## @test-id <ID>[, <ID>…]` 을 둔다. 함수 이름은 계획 문서의 "이름" 열 그대로(CODING_ENGINE §13.0 "함수 이름 = 아래 이름") | `## @test-id PM-T01`<br>`func test_spec_example_round_trip() -> void:` |
| ID-2 | 표 구동(table-driven) 테스트가 여러 계획 ID를 한 함수로 다루면 쉼표로 모두 적거나 범위 `A..B`(같은 접두어·숫자 연속)를 쓴다. 그 함수의 실패 메시지에는 **실패한 케이스의 ID를 반드시 넣는다** | `## @test-id MT-011..MT-021` (manifest 11필드 누락 — `manifest_cases.json`) |
| ID-3 | 스테이지마다 1케이스인 열거 테스트는 동적 ID `SOLVE:<stage_id>`를 실패 메시지에, 표식 줄 `SOLVE_CASE <stage_id> PASS\|FAIL`을 로그에 쓰고(v0.7.12 E-6 — C7이 센다), 함수에는 계획 ID(MT-120 등)를 단다 | `## @test-id MT-120, TP-SOLVE` |
| ID-4 | 한 계획 ID는 **정확히 한 함수**에만 달린다(중복 = R2 실패). 결함 회귀 테스트는 결함 ID를 단다(`## @test-id BUG-0007`, §8) | |
| ID-5 | 계획에 없는 추가 테스트는 ID 없이 써도 된다(세기만 함). 다만 계획 ID처럼 보이는 문자열(`^[A-Z]{2,6}(-[A-Z]{2})?-T?\d{2,3}$`)이 계획에 없으면 **오타로 보고 실패**(R2) | |
| ID-6 | 계획 ID 접두어 표: `REG PM PV VM CD SIM EC DBG INST`(CODING_ENGINE) · `MT`(MODULE_SYSTEM) · `UX-A`(UI_UX_SPEC) · `SC ST RW SD IT-CE IT-SM IT-MR IT-SL IT-LO LK ES L10N PS LG LC SELF PB SCN CT`(이 문서 §3) · `BUG`(결함) · `PT`(성능 — GdUnit 테스트가 아니므로 R 게이트 밖, §5.6 증거 게이트) | |

### 5.2 계획 ID 원천과 추출 (`tools/ci/extract_planned_tests.py`, C4)

- 원천 = **문서가 정본**: `docs/coding-system/CODING_ENGINE.md` §13 표의 첫 열(`| REG-T01 |` 꼴), `docs/module-system/MODULE_SYSTEM.md` §12.3 표 첫 열(`MT-011~021` 같은 범위 표기 포함), `docs/game-design/UI_UX_SPEC.md` §11.2 첫 열, 이 문서 §3 표 첫 열. `docs/`는 `.gdignore`지만 Python은 읽을 수 있다.
- 각 ID에 붙이는 속성: 출처 문서·절, **적용 Phase**(이 문서 §2 매핑 표의 스위트 Phase — v0.7 구현 순서: ① 그 표의 Phase 열 ② 이름 칸의 `(P<n>)` 표기 ③ §2 스위트 표의 Phase(추출기 상수로 옮김, 예외 줄은 `PHASE_EXCEPTIONS`)), `conditional`(채택 전 기능 — 예: INST-T01·T02 "즉시 실행 채택 시", RW-T08 "끈기 보너스 채택 시"), 실행 모드(headless / 창 — 이름 칸 `(창 모드)` 표기, UX-A는 그 줄 전체).
- **추출 자기 검증(R4)**: 문서가 스스로 적은 합계와 추출 개수가 같아야 한다 — CODING_ENGINE "합계 241개", MODULE_SYSTEM "164케이스", 이 문서 §3.0 합계 표. 다르면 추출기 오류 또는 문서 불일치 → 실패(문서를 고치는 사람이 합계를 갱신하게 만든다).
- 채택 결정 상태는 `tests/plan_decisions.json`(예: `{"INST": "pending", "RW-T08": "adopted"}`)에 둔다. `pending`인 조건부 ID는 요구하지 않고 "보류"로 보고.

### 5.3 대조 규칙

| # | 규칙 | 실패 예 |
|---|---|---|
| **R1 존재** | 이번 Phase까지 요구되는(적용 Phase ≤ N, 조건부 아님 또는 채택됨) 모든 계획 ID가 `tests/**` 소스의 `@test-id` 태그로 있다 | PV-T27이 계획에 있는데 태그 없음 |
| **R2 유일·정합** | 한 ID가 두 함수에 달리지 않음 · 태그된 ID는 모두 계획에 있거나 `BUG-`/추가 허용 접두어 · 태그가 `func test_` 정의 바로 위에 있음 | `PM-T1`(오타), 같은 ID 두 곳 |
| **R3 실행·통과** | 그 ID가 달린 함수가 이번 실행 XML에 `<testcase name="<함수>" classname="<suite>">`로 **있고**, `<failure>`·`<error>`·`<skipped>`가 없다(창 모드 ID는 W1 XML에서) | 태그는 있는데 suite가 `-i`로 빠져 실행 안 됨 |
| **R4 추출 개수** | §5.2 — 문서 합계 = 추출 개수 | 표 행이 깨져 ID 3개가 추출 안 됨 |
| **R5 동적 케이스** | `TP-SOLVE`: 스테이지 수만큼 케이스(= C7 S1) · 결함 회귀: 상태가 `수정됨` 이상인 모든 `BUG-*`가 R1·R3을 만족 | 새 스테이지가 매개변수 목록에 안 들어감 |

- R 게이트는 **Phase 1부터** 돈다. P1에서 요구되는 ID는 §2 표에서 Phase = P1인 스위트(SD·IT-SL 일부·IT-LO·LK 일부·PS·LC·SELF·L10N)다. Phase가 지날수록 요구 집합이 커지고 줄지 않는다(이미 요구된 ID가 빠지면 실패).
- 계획 문서가 바뀌어 ID가 **없어지면**: 그 ID를 요구 목록에서 빼는 것은 문서 변경(변경 이력·사유)으로만 가능하다. 직전 Phase 게이트 때의 목록(`docs/phase-reports/evidence/P<N>/<run_id>/planned_tests.json`)과 비교해 **사라진 ID를 경고로 보고**한다(조용한 축소 방지 — 원문 §18). v0.7.1(수정 라운드 B-11): 비교는 C8(`check_required_tests.py`)이 증거 폴더에서 (Phase, run_id)가 가장 큰 `planned_tests.json`과 하고, `required_tests.json`의 `removed_since_last_gate`·`last_gate_evidence`에 적고 `WARN removed_since_last_gate …` 줄·판정기 경고로 보고한다(판정은 바꾸지 않는다 — 계획 축소는 문서 변경 이력으로만).

### 5.4 출력 `required_tests.json`

```json
{
  "phase": 3,
  "planned_total": 412, "required": 268, "conditional_pending": ["INST-T01", "INST-T02"],
  "found_in_source": 268, "executed_passed": 266,
  "missing_in_source": [], "not_executed": ["EC-T27"], "failed": ["VM-T30"],
  "orphan_or_typo_ids": [], "duplicate_ids": [],
  "waived": [ { "id": "UX-A09", "reason": "창 모드 입력 지연 측정 도구 미완", "approved_by": "user 2027-01-10", "expires_phase": 4 } ],
  "removed_since_last_gate": [],
  "result": "FAIL"
}
```

(수치는 형식 설명용 예시 — 실제 값 아님.)

### 5.5 면제(waiver) — 언제, 누가

- `tests/waivers.json` 항목 = `{id, reason, approved_by, approved_at, expires_phase}`. **승인자는 사용자**(원문 §18 「변경이 필요하면 … 승인받는다」 — 테스트를 빼는 것은 요구 축소다). B5·작업자는 제안만 한다.
- 면제된 테스트는 **통과로 세지 않는다**. `summary.md`와 Phase 보고서에 "면제 n개(목록)"로 따로 보인다. `expires_phase`가 지나면 자동으로 다시 요구된다.
- V8(건너뛴 테스트 0)의 예외도 같은 목록만 쓴다.

### 5.6 테스트가 아닌 "있어야 할 증거" (E 게이트 — Phase 보고서 작성 시 확인, `check_required_tests.py --evidence`)

GdUnit4로 돌지 않는 판정 근거도 같은 방식으로 대조한다: 게이트 판정표(§6)가 요구하는 **수동 체크리스트 기록**(MAN-*), **성능 측정 보고서**(PERFORMANCE_PLAN §10.2 — PT-01~06·PT-AB·BENCH, **CPU/GPU 사용량 표 포함**), **휴리스틱 점검 기록**(UX-H01~H14), **어린이 플레이테스트 기록**(없으면 그 항목은 "판정 불가"로 적은 줄과, 진행했다면 그 항목 이름을 적은 사용자 승인 기록 — §7.4), **아키텍처 독립 검토 기록**(`docs/_shared/review/ARCH_REVIEW.md` — P0, §6.2 REQ-PROC-102)이 `docs/phase-reports/evidence/P<N>/`·`docs/release/perf/`·`docs/_shared/review/`에 있는지, 각 기록에 실행자·일시·빌드(커밋)·결과가 있는지. 없으면 그 게이트는 "미실행"(통과 아님).

**v0.7.29 — Phase 7 최소판 계약(Queen D-127 Q-PA7-6 · 단계 0 목록 2, 구현 = 단계 1 P7-T)**: P7 게이트 행(§6.2 171~174 · PERF-017 · TEST-026 · TEST-027 · PLAT-007)은 거의 모두 증거형이라, `check_required_tests.py --evidence`를 처음으로 만든다. 최소판은 **있는지만** 본다(값 · 판정은 보지 않는다 — 판정은 사람과 판정 스크립트 몫):

- **파일**: 그 Phase 행이 요구하는 기록 파일 — 성능 보고서 `docs/release/perf/<YYYY-MM-DD>_<device_id>_P7*.md`, 원자료 폴더 `docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/`(PERFORMANCE_PLAN §7.3), 판정 출력(`judge_perf.py` pt03~pt06 — PERFORMANCE_PLAN §8), SCN-06 3회 기록(§6.2 171 행), 수동 체크리스트 기록.
- **필수 칸**: 실행자 · 일시 · 빌드(커밋) · 결과. 성능 보고서는 여기에 기기 등급(RD-LOW · M4 등과 "근사" 표시 — PERFORMANCE_PLAN §4.1) · 원자료 SHA-256 · 판정 4값 열을 더한다.
- **결과**: 파일이 없으면 그 행 "미실행", 칸이 빠지면 "증거 불완전" — 둘 다 통과로 세지 않는다. 출력 표식 줄 이름과 JSON 칸은 P7-T가 정하고 이 절에 옮겨 적는다(자기 검증 시험 `tests/unit/tools/test_ci_selftest.gd`에 견본 경우 1 이상 — 새 계획 ID 아님, 합계 불변).
- **표식 줄 · JSON 칸(v0.7.30 — P7-T가 정한 것, C-T-1 · 구현 `tools/ci/check_required_tests.py --evidence`)**:

| 무엇 | 꼴 |
|---|---|
| 항목 줄 | `EVIDENCE_ITEM <id> PRESENT\|INCOMPLETE\|NOT_RUN files=<n> missing=<칸,…\|-> path=<첫 파일\|->` |
| 행 줄 | `EVIDENCE_ROW <REQ> <가장 나쁜 항목 상태> items=<id:상태,…>` |
| 마지막 줄 | `REQUIRED_EVIDENCE RESULT: COMPLETE\|INCOMPLETE\|NO_SPEC phase=<N> items=<n> present=<p> incomplete=<i> not_run=<m>` — 종료 0 = COMPLETE만 · 1 = 그 밖 · 2 = 사용법 |
| JSON | `format: boko.required_evidence` · `version` 1 · `phase` · `spec` · `fields` · `items[]`(`id` · `what` · `status` · `status_ko` · `files[]`(`path` · `missing`) · `missing_fields`) · `rows[]`(`row` · `status` · `items[]`) · `counts` · `result` |
| 상태 | `NOT_RUN` = 파일 없음("미실행") · `INCOMPLETE` = 칸 빠짐("증거 불완전") — 둘 다 통과로 세지 않는다 · `PRESENT` = 있음(통과가 아니다 — 판정은 사람) |
| 명세 없는 Phase | `NO_SPEC`(종료 1) — 최소판 명세는 P7만 |

- **P7 항목(`EVIDENCE_SPEC[7]`)**: `PERF-REPORT`(`docs/release/perf/<YYYY-MM-DD>_<device_id>_P7*.md` 바로 아래 — 이름에 SCN-06 든 것 빼고 모두 · 칸 실행자 · 일시 · 빌드(커밋) · 결과 · 기기 등급 · 원자료 SHA-256 · 판정 4값 열) · `PERF-DATA`(`docs/release/perf/data/<YYYY-MM-DD>_<device_id>_P7/` 비어 있지 않음) · `PT02`(v0.7.31 — D-139: PT-02 게이트 값 = `pt02.json` `overall`. v0.7.33 — D-157 Q-P-3: 칸 = `format` + **`overall.verdict`**(값이 없으면 "증거 불완전" — 검사 구현 P7-T2)) · `PT03` · `PT04` · `PT05` · `PT06`(`docs/release/perf/` 아래 `pt0N.json`, 경로에 `_P7` · `format` = `boko.pt0N_verdict`) · `SCN06-3RUN`(`docs/release/perf/` 아래 이름에 `SCN-06` · `scn06`이 든 `.md` · `.json` · 칸 실행자 · 일시 · 빌드(커밋) · 결과) · `GATE-RUN`(`docs/phase-reports/evidence/P7/<run_id>/` — `run.json` `start_utc` · `commit` · `windowed: true` + `verdict.json` `result`) · `PHASE-REPORT`(Phase 7 보고서 `PHASE7_REPORT.md`(새 — docs/phase-reports 아래, 게이트 때 만든다) — 게이트 run_id · 결과). 행 = §6.2 171 · 172 · 173 · 174 · PERF-017 · TEST-026 · TEST-027 · PLAT-007 · `PHASE7_REPORT` — 행 상태 = 그 행 항목 중 가장 나쁜 것(v0.7.31 — 173 행(메모리 누수 확인)에 `PT02`).
- **칸 찾기 규칙(줄 단위)**: 제목 줄은 보지 않는다. 표 줄이면 칸 이름이 첫 칸일 때 값 = 나머지 칸, 다른 칸 안이면 값 = 이름 뒤 그 칸의 첫 마디(`,` `;` `·`까지). 표가 아니면 값 = 이름 뒤 그 줄 나머지. `<…>` 자리 표시 · `…`는 지우고 본다. 칸 이름 · 값 꼴 표 정본 = `docs/phase-reports/PHASE7_NOTES_T.md` 3절(실행자 · 일시(`YYYY-MM-DD`) · 커밋(16진 7~40자) · 결과 · 기기 등급 · SHA-256(64자 — 앞뒤를 줄인 꼴은 세지 않음, PERFORMANCE_PLAN 10.2절 v0.6.2)).
- **견본**(자기 검증 — 새 계획 ID 아님): `tests/fixtures/ci_selftest/` 아래 `ev_p7_complete`(v0.7.31 — `pt02.json` 견본 더함) · `ev_p7_partial` · `c8_windowed_bug` · `c8_windowed_bug_headless_only`, 시험 `tests/unit/tools/test_ci_tools_p7.gd`.
- **창 시험 BUG 태그(v0.7.30 — P7-T)**: `tests/ui/` 아래 파일의 `## @test-id BUG-NNNN`은 R3 · R5가 창 결과(`gdunit_wnd`)에서 찾는다. headless만 돈 병합 CI에서는 그 BUG가 `수정됨`이면 R3 `not_executed: BUG-NNNN(windowed)` · R5 `r5_bugs_not_passed: BUG-NNNN(windowed)`이 **예상된 실패**다(P7-T C-T-5 · Q-T-1 엄격 — 실행 안 한 회귀를 통과로 보이지 않는다). 창 게이트에서만 통과로 확인한다.

**창 시험의 BUG 태그(v0.7.29 — Queen D-127 Q-PA7-4, 구현 = 단계 1 P7-T)**: 파일이 `tests/ui/` 아래인 함수에 단 `## @test-id BUG-*` 태그는 R3(실행됨) · R5(통과)를 **창 모드 결과 `gdunit_wnd`**(W1 XML)에서 찾는다. 지금 도구는 계획에 없는 ID(BUG-* 포함)를 headless 결과(`gdunit/`)에서만 찾아, 창 시험으로 둔 BUG 회귀는 늘 "실행 안 됨"이 된다(조사 `docs/phase-reports/PHASE7_SURVEY_TESTS.md` — 선례 0). 그 밖의 BUG 태그(headless suite)는 지금처럼 `gdunit/`에서 찾는다. 같은 자기 검증 시험에 견본 경우 1을 함께 더한다(새 계획 ID 아님 — 합계 불변).

**v0.7.35 — Phase 8 최소판 계약(Queen D-166 결정 5 · D-163 ⑤, 구현 = 단계 1 P8-T)**: P8 게이트 행(§6.2 181~184)도 모두 증거형이다. 위 P7 최소판의 표식 줄 · JSON · 칸 찾기 규칙을 그대로 쓰고 세 가지를 더한다 — **판정 불가 기록**, **커밋 대조**, JSON · 체크섬 목록 꼴 검사. 여전히 **있는지만** 본다: `COMPLETE`는 "증거가 다 있다"일 뿐 게이트 통과가 아니다(판정은 사람과 Phase 보고서 — 행 값은 §6.2).

- **기록 자리**(정본 — 다른 이름을 쓰려면 이 절을 먼저 고친다):
  - **판 폴더** `docs/release/<core_version>/`(지금 `0.3.5` — D-167 U-P8-1 · D-176): manifest `release_manifest.json` · 체크섬 `BoKo-<core_version>-SHA256SUMS.txt`(ADR-0027 결정 3) · 릴리스 노트 `RELEASE_NOTES.md`.
  - **설치 가이드**: `docs/release/` 바로 아래 `INSTALL_ko.md` · `INSTALL_en.md`(ADR-0027 결정 5 — 판마다 고쳐 쓴다).
  - **실행 · 대리 점검 · 판정 불가 · PCK 대조 기록**: `docs/phase-reports/evidence/P8/` 바로 아래. 게이트 run 폴더는 그 아래 `<run_id>/`.
  - 패키지 자체는 커밋하지 않는다(`build/release/` — D-166 결정 8). 기록 안 경로는 저장소 기준 상대 경로만.
- **P8 항목(`EVIDENCE_SPEC[8]`)** — "판정 불가 기록"이 "됨"인 항목만 아래 판정 불가 기록으로 채울 수 있다:

| 항목 id | 파일(이름 꼴) | 꼴 · 필수 칸 | 판정 불가 기록 | 대조 | 행 |
|---|---|---|---|---|---|
| `RELEASE-MANIFEST` | 판 폴더 `release_manifest.json` | JSON `format: boko.release_manifest` · `commit`(40자) · `git_dirty` = false · `core_version` · `module_full`(FULL 결과 줄 그대로) · `packages.windows` · `packages.linux` · `packages.macos` 각각 `preset` · `export_exit` · `log_errors` · `file` · `name` · `size` · `sha256`(64자) · `pck_check`(대조 결과 요약) · `repack_same_hash` | 안 됨 | 커밋 | 181 |
| `SHA256SUMS` | 판 폴더 `BoKo-<core_version>-SHA256SUMS.txt` | 줄마다 `<64자 16진>` + 빈칸 둘 + 패키지 이름, 정확히 3줄 · 이름과 해시 = 같은 폴더 manifest `packages.*` | 안 됨 | manifest와 · 그 manifest의 커밋 | 181 |
| `PCK-CHECK` | `PCK-CHECK_<YYYY-MM-DD>.json` | JSON `format: boko.release_pck_check` · `commit` · `result` · `compared` · `mismatch` · `forbidden` · `same_across_os` | 안 됨 | 커밋 | 181 |
| `GATE-RUN` | `<run_id>/` | P7과 같음(`run.json` `start_utc` · `commit` · `windowed: true` + `verdict.json` `result`) + **게이트 커밋을 정할 수 있는 run**(v0.7.36 — 아래 "게이트 커밋") | 안 됨 | (기준) | 181 |
| `SMOKE-MACOS` | `SMOKE_macos_<YYYY-MM-DD>.md` | 실행자 · 일시 · 빌드(커밋) · 결과 | 안 됨(맥은 실제로 돈다) | 커밋 | 182 |
| `SMOKE-WINDOWS` · `SMOKE-LINUX` | `SMOKE_windows_<YYYY-MM-DD>.md` · `SMOKE_linux_<YYYY-MM-DD>.md` | 같음 | **됨**(D-165 ① ②) | 커밋 | 182 |
| `AUTO-P8-01-MACOS` | `AUTO-P8-01_macos_<YYYY-MM-DD>.md` | §7.1 양식(실행자 · 일시 · 빌드(커밋) · 결과) | 안 됨 | 커밋 | 182 |
| `AUTO-P8-02-MACOS` | `AUTO-P8-02_macos_<YYYY-MM-DD>.md` | 같음 | 안 됨 | 커밋 | 183 |
| `MAN-P8-01-MACOS` · `MAN-P8-01-WINDOWS` · `MAN-P8-01-LINUX` | `MAN-P8-01_<os>_<YYYY-MM-DD>.md`(`<os>` = `macos` · `windows` · `linux`) | §7.1 양식 | **됨**(D-165 ① ② · D-167 U-P8-4) | 커밋 | 182 |
| `MAN-P8-02-MACOS` · `MAN-P8-02-WINDOWS` · `MAN-P8-02-LINUX` | `MAN-P8-02_<os>_<YYYY-MM-DD>.md` | 같음 | **됨**(같음) | 커밋 | 183 |
| `MAN-P8-03` | `MAN-P8-03_<YYYY-MM-DD>.md` | 같음 | **됨**(D-165 ③) | 커밋 | 184 |
| `RELEASE-NOTES` | 판 폴더 `RELEASE_NOTES.md` | 판(semver — 판 폴더 이름과 같음) · "알려진 문제"가 든 제목 줄 · 게이트 run_id 칸 · 세 패키지의 SHA-256(64자) — **모두 같은 폴더 manifest의 그 패키지 값과 같음**(v0.7.36 — 아래 "릴리스 노트의 해시") | 안 됨 | run_id · manifest와 | 184 |
| `INSTALL-KO` · `INSTALL-EN` | `docs/release/` 아래 `INSTALL_ko.md` · `INSTALL_en.md` | 비어 있지 않음 + macOS · Windows · Linux가 든 제목 줄 각각 | 안 됨 | 아님 | 184 |
| `PHASE-REPORT` | Phase 8 보고서 `PHASE8_REPORT.md`(새 — phase-reports 아래, 게이트 때 만든다) | 게이트 run_id · 결과 | 안 됨 | run_id | `PHASE8_REPORT` |

- **행**: §6.2 `REQ-PROC-181` · `REQ-PROC-182` · `REQ-PROC-183` · `REQ-PROC-184` · `PHASE8_REPORT` — 행 상태 = 그 행 항목 중 가장 나쁜 것(P7과 같음).
- **커밋 대조(P8 전부 · P7 `SCN06-3RUN` — D-163 ⑤)**:
  - **게이트 커밋**(v0.7.36 — P8 · P7 같음) = `GATE-RUN` 폴더 가운데 칸이 다 있고 **결과 PASS · `dirty: false` · `phase` = 그 Phase(P8은 8, P7은 7) · 창 실행 · 커밋 40자**인 run 중 run_id 순서로 **마지막** 것의 `run.json` `commit`. 칸은 다 있으나 이 조건에 안 맞는 run은 게이트 커밋을 정하지 못한다 — 그런 run뿐이면 `GATE-RUN`은 `INCOMPLETE`이고 까닭을 적는다(`verdict_fail` · `dirty` · `phase` · `commit_40`). 게이트 커밋이 없으면 대조가 필요한 항목은 파일이 있어도 `INCOMPLETE`(빠진 칸 `gate_commit`), 파일이 없으면 `NOT_RUN` 그대로.
  - **기록의 커밋**(v0.7.36) = **그 기록 자신의 커밋 칸**에서만 읽는다: `.md`는 첫 칸 이름이 `커밋` · `commit` · `commit_full` · `빌드(커밋)`인 줄, 또는 `빌드` 줄의 `커밋` 뒤 첫 마디(7.1절 양식). JSON은 맨 위 `commit` · `commit_full` 키. 비고 · 사유 · 안내 줄이 다른 커밋을 말해도 세지 않는다. 그 칸의 16진 7~40자 낱말이 **모두** 게이트 커밋의 앞부분과 같으면(대소문자 무시) **대조 맞음** — 짧은 꼴과 전체를 함께 적어도 된다. 대조에서는 숫자만으로 된 짧은 꼴도 낱말로 세지만, 칸이 있는지는 위 칸 찾기 규칙 그대로라 기록은 **40자 전체 커밋**을 적는다. 커밋 칸이 없으면 빠진 칸 `build`.
  - **run_id 대조**(v0.7.36 — P8 `RELEASE-NOTES` · `PHASE-REPORT`, P7 `PHASE-REPORT`): 게이트 run_id는 **그것을 이름으로 적은 칸**에서만 읽는다 — 표 첫 칸이나 `이름: 값` 줄의 이름이 `게이트 실행` · `Phase N 게이트 실행` · `게이트 run_id` · `gate_run`. 값은 그 칸의 첫 run_id이고, 그런 칸이 여럿이면 모두 게이트 커밋을 정한 run_id와 같아야 한다(다르면 `run_id_match`, 칸이 없으면 `gate_run`). "게이트 1회차" 같은 회차 기록 · 본문 · 같은 칸 뒤쪽에 나온 run_id는 세지 않는다.
  - **항목 상태**(대조가 있는 항목): 칸이 다 있고 대조가 맞는 파일이 **하나 이상** → `PRESENT`. 파일은 있으나 그런 파일이 없음 → `INCOMPLETE`(칸이 다 있는데 커밋만 다르면 빠진 칸 `commit_match`). 파일 없음 → `NOT_RUN`. 지난 커밋의 기록이 함께 있어도 탈이 아니다(P7 SCN-06 첫 기록 `100e797`처럼).
  - **P7 `SCN06-3RUN`**도 같은 규칙으로 바꾼다 — 지금 저장소는 게이트 run `20261221T122439Z-0918939-hvvs`의 커밋을 적은 `_142844Z` 기록(md · json `commit_full`)이 있어 `COMPLETE` 그대로여야 한다(바꾼 뒤 `--evidence --phase 7` 다시 돌려 확인).
- **같은 날 두 번째 판**(v0.7.43 — Queen D-210): 앞 판의 기록을 덮어쓰지 않는다. 날짜 뒤에 `_2`(`_3` …)를 붙인다 — `SMOKE_macos_<YYYY-MM-DD>_2.md`. `package_release.sh --install-records`가 스스로 그렇게 하고, 어느 판의 기록인지는 이름이 아니라 커밋 칸으로 가린다.
- **판정 불가 기록**(꼴 = §7.1 "판정 불가 기록" — 파일 `docs/phase-reports/evidence/P<N>/UNDECIDABLE_<항목 id>_<YYYY-MM-DD>.md`):
  - **실제 기록의 결말**(v0.7.36 — P8의 `SMOKE-*` · `AUTO-P8-*` · `MAN-P8-*` · `PCK-CHECK`): 결과는 실제 결말이어야 한다(PASS · FAIL · 통과 · 실패 · 문제 n건 · 끝까지 혼자 함 · n번 단계에서 멈춤 등). 결과 줄이 없는 7.1절 양식은 결과 열을 보고, 한 칸이라도 비면 `result` 빠짐(미실행)이다. 결과가 `판정 불가`인 파일은 실제 기록으로 세지 않는다 — 빠진 칸 `result_undecidable`. "됨" 항목은 아래 판정 불가 기록 파일로만 채우고, "안 됨" 항목은 `INCOMPLETE`다. 결과 칸에는 결말만 적는다(다른 몫의 판정 불가는 비고에).
  - **항목 줄의 결말**: 실제 기록으로 채운 위 항목은 줄 끝에 ` outcome=PASS|PROBLEM|FAIL`이 붙는다(JSON `items[].outcome`). `PROBLEM` = 문제가 적힌 체크리스트. 실패한 기록도 증거로는 "있음"이라 `COMPLETE`가 될 수 있다 — **있음은 통과가 아니다**. 게이트 커밋의 기록이 여럿이면 가장 나쁜 결말을 보인다. `RELEASE-MANIFEST`도 결말을 보인다: `module_full`이 PASS 줄이 아니거나 어느 패키지든 `export_exit`가 0이 아님 · `log_errors`가 0이 아님 · `pck_check`가 통과가 아니면 `outcome=FAIL`. `repack_same_hash`는 결말에 넣지 않고 같은 줄에 값만 적는다(` repack_same_hash=windows:true,linux:true,macos:false`).
  - "됨"인 항목에서 실제 기록(칸 완전 · 실제 결말 · 대조 맞음)이 없을 때만 본다. 판정 불가 기록이 칸 완전(항목 · 결과 · 결정 ID · 커밋 · 일시 · 실행자) · 항목 id 같음 · 결과가 `판정 불가`로 시작 · 커밋 대조 맞음이면 → `PRESENT`이고 항목 줄 끝에 ` basis=undecidable`(실제 기록이면 ` basis=record`, P8 항목만). 실제 기록과 판정 불가 기록이 같이 있으면 실제 기록이 이긴다.
  - "안 됨"인 항목의 판정 불가 기록은 세지 않는다(그 항목은 실제 기록이 없으면 `NOT_RUN` · 칸이 빠지면 `INCOMPLETE`).
  - **판정 불가 기록은 통과가 아니다** — "있음"으로만 센다(P7 원칙 · ADR-0023). 마지막 줄 꼴은 그대로 두고(`present`에 들어감) JSON에 `counts.undecidable`(판정 불가 기록으로 채운 항목 수) · `items[].basis`를 더한다. Phase 보고서는 이 수를 "판정 불가" 몫으로 옮겨 적는다.
- **명세 없는 Phase**: `NO_SPEC`(종료 1) — 최소판 명세는 P7 · P8.
- **릴리스 노트의 해시**(v0.7.36): 노트에 나오는 64자 16진은 **모두** 어느 패키지 것인지 같은 줄에 하나만 적혀 있어야 하고(파일 이름 또는 맥 · Windows · Linux), 같은 폴더 manifest의 그 패키지 `sha256`과 같아야 한다. 다르거나 어느 것인지 모르면 `manifest_match`, 셋 가운데 없는 것이 있으면 `sha256`.
- **빠진 칸 이름**(v0.7.36 — 위에 없는 것): `run_id_match` · `item` · `item_match` · `decision` · `version` · `known_issues` · `lines` · `contents` · `heading_macos` · `heading_windows` · `heading_linux`, manifest는 점 경로(`packages.windows.sha256`). `--phase 8` JSON에는 `gate`(`run_id` · `commit`)도 있다.
- **견본**(자기 검증 — 새 계획 ID 아님, 합계 불변): `tests/fixtures/ci_selftest/` 아래 `ev_p8_complete`(다 있음) · `ev_p8_partial`(일부 빠짐) · `ev_p8_undecidable`(판정 불가 기록 아홉으로 채움) · `ev_p8_other_commit`(커밋 다름) · `ev_p8_undecidable_not_allowed`("안 됨" 항목의 판정 불가 기록) · `ev_p8_no_gate`(게이트 run 없음) · `ev_p7_scn06_old_commit`(지난 커밋 기록만). v0.7.36 규칙마다 하나: `ev_p8_record_undecidable`(결과가 판정 불가인 실제 기록) · `ev_p8_failed_record`(FAIL 기록 — COMPLETE + `outcome=FAIL`) · `ev_p8_gate_failed`(FAIL 게이트 run뿐) · `ev_p8_commit_in_remark`(게이트 커밋을 비고에만 적음) · `ev_p8_notes_wrong_hash`(노트 해시 한 자 다름) · `ev_p8_run_id_in_history`(게이트 run_id가 회차 기록에만 · 칸 둘이 서로 다름) · `ev_p8_manifest_failed`(내보내기 실패 manifest — COMPLETE + `outcome=FAIL`). 시험 `tests/unit/tools/test_ci_tools_p8.gd` — 규칙 하나만 뺀 검사기 사본을 견본이 잡는지도 매번 본다.


### 5.7 뒤 Phase 산출물을 전제로 하는 계획 ID — 변형 실행 (v0.7, Queen D-045)

계획 표의 어떤 ID는 그 ID의 Phase보다 **뒤 Phase 산출물**을 입력으로 적었다(예: IT-SL-01 "W1 s01~s03를 기준 해답으로 진행" — W1 콘텐츠는 P4, 코딩 엔진은 P3). 이런 ID를 그 Phase에서 빼거나 꾸며 통과시키지 않도록 다음 규칙을 둔다.

| # | 규칙 |
|---|---|
| VR-1 | 앞 Phase에서는 **같은 공개 계약 경로**를 테스트 견본 모듈(`tests/fixtures/modules/`)로 실행하는 **변형**으로 시험한다. 함수 이름·`## @test-id` 태그는 계획 표 그대로(R1~R3 판정 그대로), 파일 머리에 주석 `P1 변형 — 원형은 P<n>`(원래 전제가 생기는 Phase)을 단다 |
| VR-2 | 변형은 **공개 API만** 쓴다 — 저장 파일·`SaveData`를 직접 꾸미거나 서비스 내부를 우회하면 변형이 아니라 꾸밈이다(원문 §16-5·§16-7). |
| VR-3 | 변형 내용(무엇을 견본으로 바꿨나)을 작업 메모와 Phase 보고서 **"변형 실행" 표**(ID · 원형 입력 · 변형 입력 · 원형 재실행 Phase)에 적는다. 보고 표기는 "통과(변형 — 원형 P<n>)"이고 원형 통과로 세지 않는다 |
| VR-4 | 원래 전제가 생기는 Phase에서 **원형으로 다시 실행**한다 — 그 Phase 게이트(§6.2)의 요구 ID에 포함하고, 같은 함수 본문을 원형 입력으로 바꾸며 머리 주석을 지운다. 그 Phase 보고서는 "변형 실행" 표의 행마다 원형 실행 결과(run_id)를 적는다(E 게이트 §5.6과 같은 방식 — 없으면 그 게이트는 미실행) |
| VR-5 | 공개 계약으로도 변형이 불가능하면 **"전제 없음"**으로 보고한다(무엇이 필요한지 적음). 그 ID는 R1 missing으로 남고 Queen이 처리한다 — 꾸며서 채우지 않는다 |

**변형 실행 기록(Phase 1)** — Phase 1 단계 2(P1-E)가 확정해 Phase 1 보고서 "변형 실행" 표로 옮긴다. 이 문서에는 원형 재실행 Phase만 남긴다. **v0.7.1: Queen Q-E2가 아래 5건을 P1 변형으로 수용했다**(`PHASE1_FIX_LIST.md` 끝 — 변형 내용의 정본은 Phase 1 보고서 "변형 실행" 표).

| ID | 원형 입력 | 원형 재실행 Phase | 상태 |
|---|---|---|---|
| IT-SL-01 | W1 s01~s03 기준 해답으로 진행(코딩 엔진 + W1 콘텐츠) | P4 | P1 변형 실행(Q-E2) — 견본 모듈 흐름·초안·설정 → 다시 조립 → 저장·설정 문서 전체 동일. 별·코인·XP·미션·업적·통계를 **바꾸는** 공개 경로가 P1에 없어 기본값끼리만 같음 |
| IT-SL-02 | `last_location {adventure_island, NpcLumi}` + "이어 하기" → 그 허브·그 마커 | P4 | P1 변형 실행(Q-E2) — 견본 `last_location`·설정 en·`ui_scale` 1.25 → 실제 셸로 다시 조립 → en 적용·`last_location` 복원·**배율: 창 1920×1080(자동 1.0)으로 부팅해 배율 = 1.25(상수)**(v0.7.1 수정 라운드 B-12 — headless 창은 엔진이 1280×720으로 되돌리므로 `UIManager.window_size_override`로. 1280×720이면 자동이 이미 1.5라 저장 값이 적용되든 말든 같아 구별하지 못했다). 「이어하기」·T3 → 허브는 P4(P1에는 진행 기록을 만드는 공개 경로가 없다 — Queen Q-E7) |
| IT-SL-03 | 초안이 있는 스테이지 진입(퍼즐 화면) | P3·P4 | P1 변형 실행(Q-E2) — 견본 스테이지 초안 → 다시 조립 → T7 → 세션 프로그램 `to_dict()` = 초안. 퍼즐 화면 표시는 원형에서 |
| IT-LO-03 | 실행 중 언어 전환(코딩 엔진 실행) | P3 | P1 변형 실행(Q-E2) — "실행 중" = 시험 씬이 프레임마다 도는 중 + 열린 StageSession. 명령열·실행 결과는 원형에서 |
| IT-LO-06 | 화면 19종 순회 ko·en(창 모드) | P3·P4·P6 | P1 변형 실행(Q-E2) — Phase 1에 있는 화면·상태 13가지 × ko·en, 실제 창. 나머지 화면은 그 화면이 생기는 Phase마다 |


**변형 실행 기록(Phase 4 — 원형 P5, v0.7.10 Queen D-074 부록 B-2)** — 실제 모듈 4개·W2가 입력인 P4 ID는 `PHASE_EXCEPTIONS`로 P5에 옮기지 않고(그것은 P4 요구 축소) P4에 **변형**으로 실행한다. 요구 축소가 아니다. 견본은 `tests/fixtures/modules/p4_*/`, 공개 API만(VR-2), 파일 머리 주석 `P4 변형 — 원형은 P5`. P5에서 원형으로 다시 실행한다(VR-4). MT-120("케이스 수 = 전체 스테이지 수" 열거)은 P4에서 W1 12로 같은 단언이 성립하므로 변형 표시가 없다.

| ID | 원형 입력 | P4 변형 입력 | 원형 재실행 Phase |
|---|---|---|---|
| MT-002 · MT-006 · MT-007 · MT-150 | 실제 모듈 4개(`module_filter` 4번 · 하나씩 뺀 4구성) | 실제 W1 + `tests/fixtures/modules/valid/*`를 더한 루트, 같은 공개 경로 | P5 |
| RW-T16 · IT-SM-08 | `robo_factory` world.json 해금 조건 | 견본 `tests/fixtures/modules/p4_*/robo_factory`(world.json 해금 = GAME_DESIGN §7.1 그대로, 스테이지 1~2) | P5 |
| IT-MR-02 · IT-MR-03 · LK-T04 | W1 ↔ W2 진입·왕복 | 실제 W1 ↔ 견본 robo_factory | P5 |
| SCN-04 | 새 저장 → W1 12 → 월드 완료 · W2 열림 | W1 12 스테이지 = 원형, "W2 열림"만 견본 robo_factory 카드 상태로 | P5 |
| CT-T07 · CT-T08 | W2~W4 world.json · 출시 4개 월드 모두 표에 | CT-T07 = 견본 robo_factory 해금 조건(공허 통과 금지), CT-T08 "4개 월드 모두 표에" 부분 = 변형(W1 행만) | P5 |

**P5 원형 재실행**(v0.7.20 — Phase 5 단계 3 P5-I, VR-4 · PHASE5_PLAN 부록 B): 위 표의 행은 모두 **같은 함수 본문을 원형 입력으로 바꿨다**(머리 주석 `P4 변형` 삭제 — 입력 = 실제 `res://modules` 출시 4개 열거 · 실제 W2 `robo_factory`, 고정 목록 대신 표 `content_rules.json` `release_worlds`). MT-007만 P4 변형 입력(기준 견본 + valid 둘 + engine_lab — 서로 가리키는 해금 조건이 없는 모듈)을 **허용 차이 없는 엄격 판정**의 계획 ID 없는 보조로 함께 남긴다(원형은 해금 사슬 때문에 `REF_UNLOCK_TARGET_MISSING` 경고 허용 — MODULE_SYSTEM §12.3 E-1). 숨은 P5 몫(UX-A10 전 월드 · UX-A08 4월드 · IT-MR-01 카드 4 · SCN-05 원문 주제 19)도 같은 단계에 원형으로. 행마다 무엇을 바꿨나·실행 결과는 `docs/phase-reports/PHASE5_NOTES_I.md`(P5 보고서 "변형 실행" 표의 원형 칸 원본). 견본 `p4_w2/sample_w2`는 이제 어느 원형 시험의 입력도 아니다 — 지울지는 Queen 결정(같은 메모 "견본 정리" 표).

**견본 ID 분리**(v0.7.17 — Phase 5, Queen D-095 Q-P5-11 · E-2): P4 견본 `tests/fixtures/modules/p4_w2/robo_factory/`는 실제 로보 공장섬 모듈과 `module_id`가 같아, 한 부팅에 둘이 실리면 builtin끼리 겹쳐 **둘 다 격리**된다(`ID_DUPLICATE_MODULE` — MODULE_SYSTEM §3.4.3). 그래서 **첫 콘텐츠 PR 전에** 시험 준비 PR(P5-T — 콘텐츠 PR이 `tests/`를 고치면 G-1 FAIL)이 다음을 한다.

1. 견본 `module_id`를 겹치지 않는 이름으로 바꾼다 — **제안 `sample_w2`**(P5-T가 다른 견본·예약어와 겹치지 않음을 확인해 확정, 바꾸면 이 줄을 고친다): 폴더 `p4_w2/sample_w2/` · manifest `module_id` · `world_id` · NsId 접두 `sample_w2.` · 로케일 `namespace`·키 · 복사 uid 끊기(MODULE_SYSTEM §10.1 1-b `strip_module_uids.py`). 해금 조건은 그대로(`stage_completed adventure_island.s10`).
2. **"실제 모듈이 있으면 견본 루트를 뺀다"**: 견본 루트마다 그것이 대신하는 실제 `module_id`(`sample_w2` → `robo_factory`)를 시험 도우미 **한 곳의 표**에 두고, 그 id가 `res://modules`에 있으면 그 견본 루트를 싣지 않는다(CT-T07의 "실제 모듈이 있으면 열거가 먼저"와 같은 규칙). 견본 경로를 상수로 쓰는 곳(허브 입구 경로·누수 시험의 경로 접두 등)은 레지스트리의 `entry_scene`에서 읽게 하고, 월드 하나·이름 고정 단언(IT-MR-01·MT-150·SCN-05·UX-A10 등)은 열거로 바꾼다 — 표에 없는 월드 = 경고(실패 아님 — G-3 ③이 다섯째 월드를 견디게).
3. 실제 로보 공장섬이 병합되면 위 표의 P4 변형 행들은 원형 입력으로 바뀐다(VR-4 재실행 = P5 단계 3 원형 재실행 표). 로보 공장섬 병합 뒤 정리 PR이 `p4_w2` 견본과 `P4 변형` 머리 주석을 지운다(VR-4 "머리 주석을 지운다").

---

## 6. Phase 0~8 품질 게이트 판정표 (원문 §13 · PRD §8.2 `REQ-PROC-1PN` — ADR-0023)

### 6.1 판정 값과 일반 규칙

| 값 | 뜻 | 통과로 치나 |
|---|---|---|
| **통과** | 판정 방법을 실제로 실행했고 통과 기준을 모두 만족, 증거 경로가 있다 | ✔ |
| **불통과** | 실행했고 기준을 못 넘음 | ✘ |
| **판정 불가** | 실행할 수 없음(기준 기기·OS 기기 없음 — D-028, 근사 환경만, 측정 불안정) | **✘ — 통과가 아니다** |
| **미실행** | 실행하지 않음 / 증거 없음 | ✘ |

- **G-RULE-1**(REQ-PROC-003): Phase N의 **모든** 게이트가 "통과"이고 사용자 확인 기록이 있어야 Phase N+1의 첫 작업을 시작한다.
- **G-RULE-2**(REQ-PROC-004): 게이트 판정 시점의 CI 실행(§4) `CI_VERDICT RESULT: PASS` — v0.7.1(Queen D-048 C-5): 그 실행은 `--phase N`으로 **커밋된 깨끗한 트리**에서 돈 것이어야 한다(§4.2 G1). 하나라도 실패한 테스트가 있으면 다른 게이트가 모두 통과여도 Phase 불통과.
- **G-RULE-3 판정 불가 처리**: "판정 불가" 게이트가 있으면 Phase는 **통과가 아니다**. 그래도 진행이 필요하면 ① 판정 불가 사유·영향 REQ·대체로 한 것(근사 결과)·해소 계획(언제 어떤 기기로)을 보고서에 적고 ② **사용자가 그 게이트를 이름으로 지정해 "판정 불가 상태로 진행"을 명시 승인**해야 한다(원문 §18 변경 승인, REQ-PROC-037). 승인된 항목은 다음 Phase 보고서마다 "미해결 게이트"로 다시 나오고, 릴리스 문서(REQ-PROC-040)의 알려진 문제에 남는다. 승인 없이는 진행 금지.
- **G-RULE-4 증거**: 증거는 `docs/phase-reports/P<N>_report.md`(Queen 작성)와 `docs/phase-reports/evidence/P<N>/`(CI 산출물 사본·체크리스트 기록·스크린샷·영상 경로), 성능은 `docs/release/perf/`, 릴리스는 `docs/release/`. 판정 칸에는 증거 경로와 run_id를 같이 쓴다.
- **G-RULE-5 재판정**: 불통과 게이트를 고친 뒤에는 그 게이트만이 아니라 CI 전체(§4)를 다시 돌려 새 run_id로 판정한다(원문 §16-9 "수정한 후 재검증").
- **G-RULE-6 침묵은 승인이 아니다**(수정 라운드 1, Queen QD-3 — R2-007): 사용자가 답하지 않은 결정(OPEN_DECISIONS의 미응답 OD 등)은 **원문을 줄이는 쪽으로 기본값을 두지 않는다**. 답이 없어서 판정 방법을 실행할 수 없는 항목(예: 어린이 플레이테스트 — OD-23)은 "판정 불가"로 남고, G-RULE-3의 이름 지정 승인 없이는 다음 Phase로 가지 않는다. 대체로 한 일(성인 대리 점검 등)은 보고서에 적되 그 항목의 판정 칸을 채우지 않는다.
- **G-RULE-7 게이트 항목 단위**: 한 게이트 행에 기준이 여럿(①②③…)이면 **기준마다** 4값으로 판정하고, 게이트 행의 값은 그중 가장 나쁜 값(불통과 > 미실행 > 판정 불가 > 통과 — 할 수 있는데 안 한 기준이 판정 불가 승인 뒤에 숨지 않게)이다. G-RULE-3 승인도 기준 단위로 받는다(예: "REQ-PROC-144 ③ 어린이 확인 — 판정 불가 상태로 진행 승인").

### 6.2 판정표

판정 방법: **자동**(CI·스크립트), **측정**(PERFORMANCE_PLAN 절차), **수동**(체크리스트 MAN-*·시연 기록), **리뷰**(작성자 아닌 사람의 검토 기록). "실기기" 열: ✘ = 개발 머신만으로 판정 가능 / ⚠ = 기기가 없으면 일부 판정 불가 / ⛔ = 기기 없이는 판정 불가.

| ID | 원문 게이트 | 방법 | 통과 기준 | 증거 | 실기기 |
|---|---|---|---|---|---|
| **P0** | | | | | |
| REQ-PROC-101 | 핵심 요구사항 누락 없음 | 자동 + 리뷰 | ① PRD 부록 A(원문 절 추적)·부록 C(열거 대조) 누락 0 ② 다른 Phase 0 문서가 인용한 REQ ID가 모두 PRD 부록 B에 있음(R1 `check_refs.py` REQ 대조 — REQ-PROC-902) ③ **모든 Must REQ가 담당 문서에 ID로 개별 인용**됨 — 각 설계 문서 끝 "REQ 추적표" 부록(REQ ID · 다루는 절, Queen QD-5)과 PRD 담당 열을 `req_coverage.py`로 대조해 `owner-exact`가 아닌 행 0(넓은 범위 인용(예: `REQ-PERF-001~019`)만으로는 인용으로 치지 않는다 — R2-011) ④ 작성자 아닌 검토자의 내용 판정에서 "없음" 0, "부분"은 보강됐거나 사용자가 그 REQ를 지정해 수용 ⑤ 원문 대비 변경(PRD §6.2 변경 표) 중 "필요"·"확인 권장" 행마다 사용자 답 또는 "판정 불가(미응답)" 표시 — 무응답을 승인으로 치지 않는다(G-RULE-6) | `python3 docs/_shared/review/r2/run_all.py` 출력(`r2/out/req_coverage.json`) + `python3 docs/_shared/review/r1/run_all.py` 마지막 줄 + R2 보고서 내용 판정 표 + P0 보고서의 변경 표 응답 | ✘ |
| REQ-PROC-102 | 아키텍처 검토 완료 | 리뷰(**독립**) | **정의(Queen QD-6, R2-016)** — ① 검토자 = ARCHITECTURE·DATA_MODEL·ADR을 쓰거나 고친 적이 **없는** 독립 검토자(A2·I1·수정 라운드 수정자 제외) ② 대상 = ARCHITECTURE·DATA_MODEL·모든 ADR ③ **체크리스트 9항목**: 계층 · 의존 방향 · SOLID · 테스트 가능성 · 확장성(새 월드에 Core 무수정) · 성능 · 보안 · 플랫폼(OS) 격리 · 리스크 — 항목마다 판단·근거(문서·절)·지적 ④ 지적마다 심각도(CRITICAL·MAJOR·MINOR)와 조치(수정됨 — 재확인 근거 / 사용자 수용 — 사용자가 그 지적을 지정한 기록 / 보류 — 사유)·남은 문제 ⑤ 모든 ADR이 BRIEF 최신 D-번호·ARCHITECTURE/DATA_MODEL 정본과 모순 없음을 검토 항목에 포함(옛 기준 "모든 ADR Proposed 이상"은 ADR 파일만 있으면 참이라 **폐기**) / **통과 = CRITICAL 0 ∧ MAJOR 전부 "수정됨" 또는 "사용자 수용"**. "수정됨"의 재확인 근거에는 그 발견의 **회귀 테스트 계획**을 포함한다(R3 MAJOR AR3-001~005 → §3.17 표 — 수정 라운드 2). R1(계약 일관성)·R2(요구 반영) 보고서는 보조 증거이며 이 검토를 대신하지 않는다. 기록이 없으면 미실행 | **`docs/_shared/review/ARCH_REVIEW.md`**(수정 라운드 뒤 Queen이 실행) + R1·R2 스크립트 재실행 출력 | ✘ |
| REQ-PROC-103 | 의존성 방향 명확 | 리뷰(독립) + 문서 대조 | ① ARCHITECTURE §2 계층 표·의존 그림·금지 의존 표·금지 API ② `layer_check.gd` 설계 **R-1~R-19**(규칙 파일·알고리즘·표식 줄·한계 — v0.5 QD-15) ③ 이 문서 LC-T01~T32 계획(규칙마다 위반·통과 견본 — LC-T20~T27 = ARCHITECTURE v0.5 R-1·R-3·R-4·R-16·R-18·R-19·App 예외, R3-E3 실측 견본 포함 / LC-T28·T29 = v0.6 `ext_resource` uid 우선·`uid-duplicate`·R-7, R3-E4·E5 재현 / LC-T30~T32 = v0.7 R-10 `hides-native`·알고리즘 4 엔진 출력·기본 거부·Core 자산 복사, V1-E6·E1·E4 재현) ④ 테스트 대역과 제품 대체 구현의 구분이 ARCHITECTURE §4.5와 이 문서 §1.4에서 같음(R2-003) ⑤ ARCH_REVIEW "계층"·"의존 방향" 항목의 CRITICAL 0 ∧ MAJOR 수정 또는 사용자 수용 | ARCHITECTURE §2·§4.5, 이 문서 §1.4·§3.11, ARCH_REVIEW | ✘ |
| REQ-PROC-104 | 모듈 확장 전략 확정 | 리뷰(독립) | ① MODULE_SYSTEM: manifest 11필드, 검증 7항목 오류 코드, 등록 7단계, 보안 4원칙, 예시 모듈(PRD 수용 기준) ② ARCH_REVIEW "확장성(Core 무수정)"·"보안" 항목 CRITICAL 0 ∧ MAJOR 수정 또는 사용자 수용 ③ "확정"이 걸린 사용자 결정(R2 기준 OD-14·OD-25·OD-27 — 모듈 관련 변경·훅 종류)에 답이 있음. 답이 없으면 그 기준은 **판정 불가**(G-RULE-6) — 기본안을 확정으로 읽지 않는다 | MODULE_SYSTEM, ARCH_REVIEW, OPEN_DECISIONS 응답 | ✘ |
| REQ-PROC-105 | 테스트 전략 수립 | 리뷰(독립) | ① 이 문서 §2.3에 TEST-001~027·901·902 각각의 방법·도구·자동화 여부·Phase ② 판정 방식(ADR-0002·0021·0023) ③ 이 문서·PERFORMANCE_PLAN 작성자(B5)·수정자 아닌 검토자의 검토 기록과 지적 조치(R2 게이트 ⑤ 단서 R2-001·003·007 → 수정 라운드 1) ④ 계획 ID 합계가 출처 문서와 같음(§3.0·§5.2 R4, R1 계획 ID 수 대조) | 이 문서, R2 보고서, R1 출력 | ✘ |
| (P0 진행 조건) REQ-PROC-031 | 원문 §18 STEP 1 환경 조사 | 리뷰 | BRIEF §1에 작업 디렉터리·Git·기존 파일·Godot 버전·개발 환경 5항목 결과와 실측 출처 | BRIEF §1 | ✘ |
| (P0 진행 조건) REQ-PROC-032 | 원문 §18 STEP 2 설계 작업 | 자동(파일 목록) | 원문 §13 P0 산출물 9종 + TEST_PLAN + ADR 파일이 모두 있음(REQ-PROC-005~015) | `docs/` 목록 | ✘ |
| (P0 진행 조건) REQ-PROC-033 | 원문 §18 STEP 3 결과 보고 | 리뷰 | Phase 0 보고서에 8항목(전체 구조·핵심 기술 결정·주요 아키텍처·구현 순서·예상 리스크·미결정 사항·품질 게이트 기준·Phase 1 착수 가능 여부) + 위 P0 게이트 5행의 4값 판정·증거 경로 | Phase 0 보고서 `docs/phase-reports/P<N>_report.md`(N = 0, Queen) | ✘ |
| (P0 진행 조건) REQ-PROC-034 | 원문 §18 STEP 4 사용자 승인 대기 | 리뷰 | 사용자 승인 기록이 있고 Phase 1 작업 기록(첫 커밋·작업 로그)은 그 뒤에만 있음. 판정 불가 기준이 남아 있으면 그 기준 이름을 적은 승인(G-RULE-3) 포함 | P0 보고서·승인 기록 | ✘ |
| **P1** | | | | | |
| REQ-PROC-111 | 프로젝트 실행 성공 | 자동 + 수동 | C0~C9 PASS(특히 V3 스크립트 오류 0) + 창 모드로 실행해 메인 메뉴까지 BokoLog ERROR 0 + 메인 화면 스크린샷 (MAN-P1-01) | `evidence/P1/<run_id>/`, 스크린샷 | ✘(macOS) — Windows·Linux 실행은 P8 |
| REQ-PROC-112 | 기본 씬 전환 성공 | 자동 | LK-T01(부팅 → 메인 메뉴 → 시험 씬 → 메인 메뉴, 이전 씬 노드 잔존 0·고아 0) + LK-T03(구독 수 복귀) + ES-T12(트리 일시정지 중 셸 노드 처리 → 일시정지 메뉴에서 메인 메뉴로 전환 완료 — R3 AR3-003, QD-11) 통과 | CI | ✘ |
| REQ-PROC-113 | 저장 및 불러오기 성공 | 자동 | SD-T01~T23·T25~T29 + IT-SL-01~06·11·12 + PS-T15 통과(마이그레이션·손상 복구 포함, SAVE-009~011·902 / **단일 인스턴스·쓰기 충돌 사본 — R3 AR3-005, QD-13**). 뒤 Phase 산출물이 전제인 ID(예: IT-SL-01 — W1·코딩 엔진)는 §5.7 변형 실행(D-045) — 원형은 그 Phase에 다시 | CI | ⚠ SD-T24(Windows rename 의미)는 P8 기기 |
| REQ-PROC-114 | 다국어 전환 성공 | 자동 | IT-LO-01~08 + L10N-T01~T04 통과(ko·en 키 누락 0, 하드코딩 검사 0건). IT-LO-08 = 실제 화면 기하 검사(창 모드 W1 — v0.7.1 F-10, 대체 배치는 ID 없는 보조 — §3.8), IT-LO-03 같은 뒤 Phase 전제 ID는 §5.7(D-045) | CI | ✘ |
| REQ-PROC-115 | 자동 테스트 통과 | 자동 | `CI_VERDICT RESULT: PASS`(R 게이트 포함) + **판정기 실제 실행 자기 검증 SELF-01~14 결과 표**(§4.5) | CI + selftest 표 | ✘ |
| **P2** | | | | | |
| REQ-PROC-121 | 캐릭터 이동 정상 | 수동 + 자동 | MAN-P2-01 걷기·달리기·회전·점프·상호작용 시연 영상/스크린샷 기록 + 이동 자동 입력 테스트(SCN-01, 창 모드 W1) 통과 | 영상 경로, W1 XML | ✘ |
| REQ-PROC-122 | 충돌 및 물리 정상 | 수동 + 자동 | MAN-P2-02 10분 자유 이동 끼임 0·벽 통과 0·낙하 복귀 확인 기록 + SCN-02(벽 밀기·낙하 복귀 대본) | 체크리스트, W1 XML | ✘ |
| REQ-PROC-123 | 카메라 정상 | 수동 + 자동 | MAN-P2-03(화면 이탈 0, 벽에 가릴 때 처리) + **UX-A10**(모든 스테이지 × 해상도에서 보드 8꼭짓점이 BoardFrame 안, 칸 크기 = UI_UX_SPEC §11.2 UX-A10 실측 기준(v0.7.9 — Queen D-060·D-062, P3-N CR-N2: ≤ 8×8 가운데 칸 Regular ≥ 40·Compact ≥ 32, 큰 보드 = 보고 줄) — P3 이후 퍼즐 카메라) 스크린샷 | 체크리스트 | ✘ |
| REQ-PROC-124 | 성능 측정 완료 | 측정 **〔보고형 — §6.4〕** | 기본 환경 씬(시험 허브) FPS·메모리·**CPU/GPU 사용량**(PERFORMANCE_PLAN §1.3 지표 — GPU 타이머가 안 되면 그 실측 사실과 대체 지표) 측정 기록이 PERFORMANCE_PLAN §10.2 형식으로 빠짐없이 있음(**게이트는 "측정 완료" — 달성 여부 아님**). 기준 기기 없이 M4 기록만이면 기록 완전성으로 이 게이트는 통과하되 "기준 기기 측정 없음"을 명시하고, 기록 안의 FPS 달성 행은 "판정 불가"(PERF-010·011 "미확인"). 보고형으로 읽는 것 자체는 해석이므로 PRD CHG-15로 사용자 확인(OD-07과 함께) | `docs/release/perf/` | ✘ |
| (P2 목표) REQ-PERF-009 | 원문 §10 핵심 목표 「CPU/GPU 사용량 모니터링」 | 자동 + 측정 | ① PB-T08(결과 파일에 CPU/GPU 필드)·PB-T09(디버그 빌드 성능 오버레이에 CPU·GPU 행) 통과 ② 첫 측정 보고서(위 PROC-124와 같은 기록)에 CPU 시간(프로세스·물리·스크립트·렌더)·GPU 시간·OS 프로세스 CPU %가 값으로 있음 ③ GPU 시간을 그 기기·렌더러에서 잴 수 없으면 "미지원" 실측 기록 + 대체 지표(OS GPU 사용률·해상도 스윕 — PERFORMANCE_PLAN §1.3) + 원문 대비 변경으로 사용자 확인 요청(PERFORMANCE_PLAN U-PP-13) — 조용히 빼지 않는다 | CI(PB) + `docs/release/perf/` | ✘(macOS 값) · ⚠ Windows·Linux GPU 타이머 동작은 그 OS 기기 |
| **P3** | | | | | |
| REQ-PROC-131 | 블록 생성 및 연결 성공 | 자동 | REG-T11(연결 규칙 표)·PM-T08~T14·T24~T26 + 창 모드 편집기 UI 테스트 SCN-03(팔레트 → 프로그램 영역 끌기·탭 추가·삭제·허용 안 된 연결 거부) | CI + W1 | ✘ |
| REQ-PROC-132 | 프로그램 검증 성공 | 자동 | PV-T01~T40 전부(검증 코드마다 실패 케이스 1개 이상) | CI | ✘ |
| REQ-PROC-133 | 순차 실행 성공 | 자동 | VM-T01~T05(L1 명령열·최종 상태) + EC-T03 | CI | ✘ |
| REQ-PROC-134 | 실행 중단 및 초기화 성공 | 자동 | EC-T07~T10·T26·T28·T30·T35~T37, CD-T04·T09·T11, ES-T10·T11(일시정지 메뉴에서 나가기·긴 일시정지 — R3 AR3-003·004·008) | CI | ✘ |
| REQ-PROC-135 | 잘못된 프로그램 처리 성공 | 자동 | PV 오류 → 실행 0(PV-T40·EC-T02), 한도 VM-T27~T32·EC-T20~T23·EC-T38·T39(시간원 하나·headless 명목 시간 — AR3-009), 무한 반복 열쇠 완전성 VM-T45·SIM-T52~T54(거짓 양성 방지 — AR3-020), ES-T09(끝나지 않는 반복 중 화면 반응), 크래시 0 | CI | ✘ |
| REQ-PROC-136 | 단위 테스트 통과 | 자동 | REQ-TEST-001~004 스위트(REG·PM·PV·VM·CD·SIM·EC·DBG) 실패 0 + R 게이트(P3 요구 ID 전부) | CI | ✘ |
| (P3 보고 필수) REQ-UI-906 · BRIEF D-037 | 퍼즐 3D 배치 재검토 조건 「Phase 3 저사양 측정에서 10 % 이상 불리하면 재검토」 | 측정 **〔보고형 — §6.4〕** | P3 보고서에 **PT-AB**(PERFORMANCE_PLAN §8 — BENCH-09, 방식 A SubViewport vs 방식 B 전체 화면) 행이 4값 판정(달성=A 유지 근거 있음 / 미달=Δ ≥ +10 % → ADR-0020 재검토 기록 / 판정 불가 / 미측정)과 함께 있음. RD-LOW가 없으면 그 행은 "판정 불가"(M4 값은 참고)로 적고 해소 계획(어느 기기로 언제 — 늦어도 P7 RD-LOW 측정)을 적는다 — **조용히 건너뛰지 않는다**(R2-022, PRD CHG-16). 행이 없으면 이 항목은 미실행 | `docs/release/perf/<날짜>_<device_id>_P3_puzzle_view_ab.md` | ⚠ 판정은 RD-LOW |
| **P4** | | | | | |
| REQ-PROC-141 | 처음부터 끝까지 플레이 가능 | 자동 + 수동 | SCN-04(새 저장 → W1 12개 스테이지를 기준 해답으로 자동 플레이 — headless + 창 모드 1회) 통과 + **MAN-P4-01 사람 1회 수동 플레이**(막힘·크래시 0) + `adventure_island` FULL PASS(MODULE_SYSTEM §9.5) + CT-T01~T08 W1 몫(§3.15 — 콘텐츠 규칙) | CI·W1·체크리스트 | ✘ |
| REQ-PROC-142 | 핵심 미션 완료 가능 | 자동 | W1 예시 미션 유형(WORLD-006) 스테이지 전부 TP-SOLVE 통과 | CI | ✘ |
| REQ-PROC-143 | 학습 목표 달성 여부 확인 | 자동 + (가능하면) 플레이테스트 | ① W1 학습 주제 5개마다 학습 목표 스테이지 ≥ 1(데이터 검사 SCN-05) + 완료 기록으로 달성 계산(PROG-022) — **이 게이트의 판정 기준** ② 어린이 개념 퀴즈(PRD §7, I-27 — PRD REQ-PROC-143 "가능하면"): 했으면 결과 보고, 못 했으면 "미실시"로 적고 **REQ-PLAY-019(학습 효과)는 "미확인"** — 어른 대리 점검으로 학습 효과를 판정하지 않는다(G-RULE-6). 퀴즈 미실시는 ①의 판정을 통과로 바꾸지도, 불통과로 바꾸지도 않는다 | CI + 보고서 | ✘ |
| REQ-PROC-144 | UI/UX 검증 | 자동 + 리뷰 + **어린이 플레이테스트** | UI_UX_SPEC §11.5 P4 행 ①②④ + 수정 라운드 1 QD-3의 ③: ① UX-A01~A11 실패 0(해상도: PERFORMANCE_PLAN §9 표에서 16:9·16:10·21:9 각 2개 이상 + 1280×720 필수) ② 작성자 아닌 리뷰어의 **UX-H01~H14** 기록·문제 목록(심각도) — **UX-H14 = P4 해당 없음**(보호자 공간 화면은 P6 — Queen D-074 Q-P4-4, v0.7.11 D-075 Q-S6. P6 게이트 REQ-PROC-163에서 판정) ③ **어린이 확인**: 어린이 플레이테스트(§7.4) 결과 보고. **못 하면 ③은 "판정 불가"** — 성인 대리 점검(UX-H·MAN-P4-01)은 문제 찾기용 참고 기록으로 남기되 ③의 판정 칸을 채우지 않는다. ③이 판정 불가인 채 P5로 가려면 사용자가 "REQ-PROC-144 ③"을 이름으로 지정해 승인(G-RULE-3·6·7, ADR-0023 결정 3, OD-23·OD-07) — 답이 없으면 진행하지 않는다 ④ **T1~T6 과제를 막는 '상' 문제 0**(어린이 세션 또는 대리 점검에서 나온 것 모두) | CI·W1·W2 + 리뷰 기록 + 플레이테스트 기록(또는 ③ 판정 불가 + 승인 기록) | ✘(사람·동의는 필요) |
| REQ-PROC-145 | 통합 테스트 통과 | 자동 | REQ-TEST-008~012 스위트(IT-CE·IT-SM·IT-MR·IT-SL·IT-LO) 실패 0 — R3 회귀 IT-CE-14·15(시간 한도 보증)·IT-MR-05(R3-E1 실제 트리)·IT-SM-11·IT-SL-09·10(ENDING 중 종료) 포함(§3.17) | CI | ✘ |
| **P5** | | | | | |
| REQ-PROC-151 | 4개 월드 정상 등록 | 자동 | `check_modules.sh --all` PASS + loaded 4(MODULE_SYSTEM §9.5) + MT-002 + IT-MR-01 + CT-T01~T08 4개 월드 전부(§3.15) | CI | ✘ |
| REQ-PROC-152 | 모듈 검증 기능 정상 | 자동 | MT 164케이스 전부 통과(v0.7.17 MT-165 JSON Schema 내보내기 포함 · G′ MT-180~195 — 씬의 실행 가능한 데이터 거부·uid 우선·재귀·`ext_resource` 글자 변형, R3-E1·E5·V1-E1 재현 포함)(R 게이트로 존재 확인), 검증 7항목마다 오류 견본 존재 | CI | ✘ |
| REQ-PROC-153 | 모듈 간 독립성 확인 | 자동 | MT-006·MT-007(하나씩 뺀 4구성 — 허용 차이 = 뺀 모듈을 가리키는 해금 대상 없음 경고뿐, MODULE_SYSTEM §12.3 MT-007 v0.7.10) | CI | ✘ |
| REQ-PROC-154 | 콘텐츠 추가 시 기존 월드 영향 없음 | 자동 | MODULE_SYSTEM §10.3 **G-1**(`CORE_UNTOUCHED RESULT: PASS` — 콘텐츠 추가 병합마다 `M^1 M^2`)·**G-2**(CI 전체)·**G-3**(`PLUG_REHEARSAL RESULT: PASS` — 게이트 리허설 단계) + MT-170(비교기)·MT-171. 병합된 모듈을 고친 PR이 있으면 그 PR마다 **G-1′**(`mode=modify` PASS) + 보고서 나열, 동결 뒤 Core 쪽 변경은 동결 규칙대로 보고(v0.7.17) | CI + 리허설 로그 | ✘ |
| **P6** | | | | | |
| REQ-PROC-161 | 전체 게임 흐름 검증 | 자동 + 수동 | SCN-06(새 게임 → 4개 월드 44스테이지 → 보상·업적·꾸미기 확인, 자동) + MAN-P6-01 사람 전체 흐름 1회 | CI·W1·체크리스트 | ✘ |
| REQ-PROC-162 | 진행률 저장 검증 | 자동 | IT-SL-07(저장 7항목 각각 저장·복원) + IT-SL-08(중간 강제 종료 뒤 복원) + IT-SL-09·10(결과 연출 중 종료·강제 종료 뒤에도 성공 남음) + IT-SM-11(보상 시도 ID 멱등) — R3 AR3-004, QD-12 | CI | ✘ |
| REQ-PROC-163 | UX 검증 | 리뷰 + **어린이 플레이테스트** | UI_UX_SPEC §11.5 P6 행 + 수정 라운드 1 QD-3: ① P4의 ①② 다시 통과(새 화면 포함) ② **어린이 확인**: 플레이테스트 보고(PRD §7.3 목표 대비 — 미달 자체는 불통과 사유 아님, 원인·조치 기록). **못 하면 ②는 "판정 불가"**(어른 대리 점검으로 대신 판정하지 않음), REQ-PLAY-016~020은 "미확인". 진행은 사용자가 "REQ-PROC-163 ②"를 이름으로 지정해 승인할 때만(G-RULE-3·6·7, ADR-0023 결정 3, OD-23·OD-07) ③ **'상' 문제 0**(P4에서 넘어온 것 100 % 해결) | 리뷰·플레이테스트 기록(또는 ② 판정 불가 + 승인 기록) | ✘(사람·동의는 필요) |
| REQ-PROC-164 | 오류 및 예외 상황 검증 | 자동 | ES-T01~T14(REQ-EXEC-022 상황 목록 — ES-T10~T14 = 일시정지 메뉴에서 나가기·긴 일시정지·ENDING 중 나가기, R3 회귀 §3.17) + 손상 저장(SD-T14·T15, IT-SL-05) + 잘못된 모듈(MT-150·MT-156) + 창 크기 변경(ES-T05) | CI·W1 | ✘ |
| **P7** | | | | | |
| REQ-PROC-171 | 크래시 없음 | 측정 + 자동 | PT-05 안정성 판정(2 h 크래시 0·타임아웃 0·ERROR 0 — PERFORMANCE_PLAN §8. **CI 밖**(v0.7.29 — Queen D-127 Q-PA7-2): 런처 계획 `soak` + `judge_perf.py pt05` → 측정 보고서) + 전체 흐름 반복(**SCN-06 3회** — v0.7.29 꼴: 게이트와 **같은 커밋**에서 SCN-06 suite를 **새 프로세스로 3번**(한 프로세스 안 3바퀴 아님), 매번 **시험 저장 루트를 새로**(앞 실행의 저장 · 잠금을 넘겨받지 않음 — 시험 머리 주석 그대로), 실행마다 커밋 · 시작 시각 · 소요 s · 종료 코드 · 결과 XML SHA-256을 적어 `docs/release/perf/`에 기록. 실행 스크립트 = 단계 1 몫 · CI 단계 아님 — 게이트 C6 · PR이 이미 SCN-06을 한 번씩 돈다) | `docs/release/perf/` | ⚠ macOS(M4) 판정 가능 · Windows 몫 = RD-LOW 세션의 PT-05(D-128 — 기준 기기 한 대, SCN-06은 Windows에 GdUnit이 없어 macOS만) · **Linux는 기기 없어 판정 불가** |
| REQ-PROC-172 | 심각한 성능 문제 없음 | 측정 **〔달성형〕** | PT-04: 기준 기기별 FPS 판정식(PERFORMANCE_PLAN §1.1 PF-1~PF-3 — 일반 PC `fps_avg ≥ 58.8 ∧ low1_fps ≥ 48`, 저사양 `fps_avg ≥ 30 ∧ low1_fps ≥ 24` — 58.8 경계는 사용자 승인(OD-29) 뒤에만, 승인 전에는 일반 PC 평균 60 그대로 + 1 % low로 판정하고 58.8 판정은 참고) 대비 결과, 미달 항목은 원인·대책 — 원인 칸은 **PT-06 CPU/GPU 사용량**으로 CPU 한계(스크립트·렌더 CPU)인지 GPU 한계인지 구분해 적는다. 판정 출력 = `judge_perf.py pt04`(PERFORMANCE_PLAN §8 — 4값 + 58.8 참고 열). **v0.7.29 — D-128(기준 기기 = 저사양 PC 한 대)**: 일반 PC 행(RD-NORMAL 목표 60 — REQ-PERF-010)은 **계획된 판정 불가**(RD-NORMAL을 재지 않는다 — M4 값은 "기준 기기 아님" 참고). 이 행을 두고 다음 Phase로 가려면 사용자가 "REQ-PROC-172 일반 PC 행"을 이름으로 지정해 승인해야 한다(G-RULE-3 · ADR-0023 — 통과로 바꿔 쓰지 않는다). 저사양 행(RD-LOW 목표 30 — REQ-PERF-011)은 RD-LOW 값으로 판정 | 측정 보고서 | **⛔ 일반 PC 행 = 계획된 판정 불가(D-128)** · 저사양 행 = RD-LOW로 판정 |
| REQ-PROC-173 | 메모리 누수 확인 | 측정 + 자동 | PT-05 누수 판정 L-1~L-6(`judge_perf.py pt05` — CI 밖) + PT-01 정확 검사 + LK 스위트(v0.7.29: **LK-T11** = 허브 ↔ 퍼즐 · 월드 전환 긴 반복 뒤 L-1 · L-2 · L-3 · L-6 headless 정확 판정 — §3.9) | 측정 보고서 + CI | ⚠ macOS 판정 가능 · Windows 몫 = RD-LOW 세션 PT-05(D-128 — **D-149/D-154로 하지 않음**(v0.7.32): 영향 = Windows 몫 미측정 · 판정 불가) · Linux는 판정 불가(기기 없음 — 드라이버 메모리 차이로 다른 OS 값을 옮기지 않는다) |
| REQ-PROC-174 | 목표 성능 달성 여부 보고 | 측정 + 리뷰 **〔보고형 — §6.4〕** | 원문 §10 성능 표 5행 각각의 측정값·판정(4값)·측정 기록 링크 + **CPU/GPU 사용량 표**(PT-06)가 보고서에 있음(PERFORMANCE_PLAN §10.2). **게이트 기준은 "보고"**: 판정 불가 행이 있어도 보고서가 완전하면 이 게이트는 통과 — 단 그 행의 REQ(PERF-010·011 등)는 "미확인"으로 남고 PROC-172가 판정 불가(ADR-0023 결정 5, PRD CHG-15 사용자 확인 대상) | 측정 보고서 | ✘(보고 자체) |
| (P7 목표) REQ-PERF-017 | 원문 §13 P7 「CPU/GPU 프로파일링」 | 측정 + 리뷰 | **PT-06**(PERFORMANCE_PLAN §8 — 판정 출력 `judge_perf.py pt06`): 대표 장면(BENCH-01~04)별 CPU 시간(프로세스·물리·스크립트·렌더)·GPU 시간(또는 대체 지표)·OS 프로세스 CPU %의 중앙값·p95 + 에디터 프로파일러 상위 함수(M4만 — "기준 기기 아님", D-127 Q-PB-9) + **병목 목록**(장면마다 CPU 한계/GPU 한계 판단과 근거) | 측정 보고서 | ⚠ 기준 기기 값은 RD-LOW만(D-128 — RD-NORMAL 없음) · M4 프로파일은 "기준 기기 아님"으로만 |
| (P7 목표) REQ-TEST-026 | 다양한 해상도 테스트 | 자동(W2) | PERFORMANCE_PLAN §9 매트릭스 + UI_UX_SPEC §11.5 P7 행: UX-A03·A08·A10 전 조합 실패 0. **v0.7.29 계약(Queen D-127 Q-PA7-5 · Q-PA7-8, 구현 = 단계 1 P7-R — 범위를 줄이지 않는다)**: UX-A08(headless) = PERFORMANCE_PLAN §9 15해상도 전부를 돌되 **같은 논리 화면 크기는 한 번만**(UI_UX_SPEC §4.5 "논리" 열 — 예: 2560×1440 · 3840×2160 = 1920×1080과 같은 논리 화면; 뺀 해상도와 대표 해상도를 결과 줄에 함께 적는다) · UX-A03(창) = 15해상도 + **전체 화면 두 크기**(1280×720 · 1920×1080) · IT-LO-06 · 08 = 화면 표 부분(UX-A03이 도는 표)까지 돈다. 지금 UX-A03 · A08은 7해상도(빠진 8 = 1600×900 · 2560×1440 · 3840×2160 · 1440×900 · 2560×1600 · 3840×1080 · 1600×1200 · 1280×1024 — 조사 `docs/phase-reports/PHASE7_SURVEY_TESTS.md` F-1). 시험 시간 한도는 첫 실측 뒤 §4.1 실측 × 5 규칙으로 함께 올린다. §9보다 줄이면 요구 축소라 사용자 승인 | W1·W2 | ⚠ Windows OS 배율 125·150 %는 기기 필요 — RD-LOW 세션 선택 항목(스크린샷, D-127 Q-PA7-7), 안 하면 그 칸 판정 불가 |
| (P7 목표) REQ-TEST-027 | 저사양 환경 테스트 | 측정 | RD-LOW(또는 사용자가 합의한 대체 환경 — PRD Q-01)에서 성능 표 항목 측정. v0.7.29: 기준 기기 = 사용자 저사양 PC 한 대, 두 세션(1차 Core 0.3.2 기준선 · 2차 0.3.3 뒤 + soak — D-128, 지시서 `docs/release/perf/RD_SESSION_GUIDE.md`) — 2차는 **D-149/D-154로 하지 않음**(v0.7.32): 영향 = 1차 한 세션(근사 D-148 · 기준선 `3f90687`) 값으로만 측정 보고서(`docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md`)를 쓰고 고친 빌드는 저사양 미측정 — 저사양 PT-04 미달 · PT-03 판정 불가 행은 게이트에서 사용자가 행 이름을 지정해 승인(ADR-0023) | 측정 보고서 | **⛔** 기기 없으면 — D-128로 RD-LOW 한 대 있음(등급이 근사면 "근사" 표시 — PERFORMANCE_PLAN §4.1) |
| (P7) REQ-PLAT-007 | OpenGL 3.3 구동 | 측정(구동) | RD-FLOOR 또는 근사 AP-2에서 부팅·퍼즐 1개·종료 오류 0. v0.7.29 — D-128: RD-FLOOR 없음. RD-LOW 세션의 `compat` 계획(호환 그래픽 경로 부팅 · 퍼즐 1개 · 종료)은 그 기기의 GL 판이 3.3 전용이 아니면 **근사** 기록뿐 — `compat`은 **D-149/D-154로 하지 않음**(v0.7.32): 영향 = 근사 기록도 없음 · ANGLE 경로는 Phase 8 Windows 실행 확인에서 본다 | 기록 | **⛔**(근사는 "판정 불가(근사)" — 이 Phase 계획대로면 판정 불가) |
| **P8** | | | | | |
| REQ-PROC-181 | 각 플랫폼 빌드 성공 | 자동(CI 밖 포장 도구 — 맥 한 대) | Windows·Linux·macOS 내보내기 종료 0·로그 오류 0·산출물 형식 확인(`file`)·SHA-256 기록 + 내보내기 직전 `check_modules --all --profile full` PASS — 출시 PCK의 모듈 바이트가 이 CI 검사본과 같음(D-034, REQ-MOD-911: 릴리스 builtin 부팅만 어휘 검사 생략). **v0.7.35 판정 기준(Queen D-166 결정 3 · 6 · 8, 사용자 D-167 U-P8-1 · 2)** — 같은 게이트 커밋 · 깨끗한 작업 트리에서 `tools/ci/package_release.sh`(맥에서만 — ADR-0027 개정)가: ① 내보내기 직전 모듈 FULL 검증 PASS(D-034 — 결과 줄을 manifest에 그대로) ② 릴리스 프리셋 3종 `--export-release` 각각 **종료 0** ③ 각 내보내기 로그의 `ERROR` 줄 **0 — 허용 목록 없음**(조사 때 빈 프리셋 칸이 낸 6줄은 프리셋을 채워 없앤다) ④ 형식: 패키지(zip · tar.gz · dmg)와 안 실행 파일을 `file`로 — Windows PE32+ x86-64 · Linux ELF 64-bit x86-64 · macOS `.dmg`는 `file`이 압축 자료로만 보여 `hdiutil verify` 통과 + 안 실행 파일 Mach-O universal(arm64 · x86_64)로 본다(결정 6) ⑤ 패키지마다 SHA-256(64자)을 SHA256SUMS · manifest에(이름 = ADR-0027 결정 1 꼴 · 판 = Core 판) ⑥ **출시 PCK 모듈 바이트 = 그 커밋의 저장소 · CI 검사본** — PCK 대조 도구(`tools/release/` 아래 `check_release_pck.py`)가 모듈 파일 전부 바이트 같음 · 금지 파일 0 · 세 OS PCK가 서로 같음을 본다(깨진 견본 시험 함께) ⑦ **반복 묶기**(v0.7.37 — D-175, P8-P 실측) — 같은 내보내기 결과를 두 번 묶어 zip · tar.gz는 SHA-256이 같고, `.dmg`는 안의 파일 목록 · 권한 · 바이트가 같음(`hdiutil`이 볼륨 ID · 시각을 새로 써 파일 해시는 다르다). 세 OS는 가져오기 한 번에서 만든다. 새 복제본에서 다시 만든 것과 바이트가 같을 것은 요구하지 않는다(장면 37개의 노드 ID가 가져올 때마다 새로 매겨짐 — 릴리스 노트에 밝힘) ⑧ 차례: 게이트 커밋 확정 → 창 게이트 `--phase 8` → **같은 커밋**에서 ①~⑦ · 스모크(182) → 새 버전 목록 서명(`tools/release/sign_update.py` — 0.6.0부터, ADR-0033. `--check`까지 PASS여야 공개에 함께 올린다) → E 게이트(§5.6 — 기록이 게이트 커밋을 가리키는지 대조). 하나라도 어긋나면 불통과 | 판 폴더(`docs/release/<core_version>/`)의 manifest · SHA256SUMS + `docs/phase-reports/evidence/P8/` PCK 대조 기록 + 게이트 run(§5.6) | ✘(맥에서 세 OS 모두 판정 — D-166 실측: Windows · Linux 종료 0, macOS는 앱 ID를 넣으면 종료 0) |
| REQ-PROC-182 | 각 플랫폼 실행 테스트 성공 | 수동 + 자동(스모크 · 대리 점검) | 플랫폼별 MAN-P8-01 실행 체크리스트 + 그 OS에서 스모크(내보낸 빌드 부팅·표식 줄). **v0.7.35 판정 기준(D-165 ① ② · Queen D-166 결정 2 · 12 · 사용자 D-167 U-P8-4)** — OS마다 두 몫: ⓐ **자동 스모크** — `tools/release/smoke_release.sh`가 내보낸 릴리스 빌드를 바이트 그대로 두고 `override.cfg` 하네스(제품 코드에 표식을 넣지 않음 — 결정 2, `check_export_uids.sh` 선례)로 부팅해 로그에서 모듈 적재 4 · 격리 0 · 부팅 끝 줄 · `ERROR` 0을 읽고, 남은 인스턴스 잠금을 치운다 → `SMOKE_<os>_<YYYY-MM-DD>.md` ⓑ **MAN-P8-01**(§7.2). **macOS**: ⓐ 실행 · 판정 + 객관 몫 **자동 대리 점검 AUTO-P8-01**(D-052 — §7.2) = **대리 기록, 통과로 세지 않음** · 사람 몫(MAN-P8-01) = **사람 확인 대기**(D-167 U-P8-4 — 판정 불가 기록, §7.1). **Windows** = **판정 불가**(D-165 ① — 맥 일 뒤 다시 물을 때까지, 스모크 `.ps1`은 초안만 — 결정 12). **Linux** = **판정 불가 · 사용자 지정 연기**(D-040 · D-165 ②). 행 값 = 가장 나쁜 몫(G-RULE-7) → 이 계획대로면 **판정 불가** — 다음으로 가려면 사용자가 이 행의 몫 이름을 지정해 승인(G-RULE-3 · G-RULE-6) | 스모크 기록 · AUTO-P8-01 기록 · OS별 MAN-P8-01 기록 또는 판정 불가 기록(§5.6 · §7.1) | **⛔ Windows · Linux**(판정 불가 — D-165 ① ②) · macOS = 스모크 ✘ · 사람 몫 대기 |
| REQ-PROC-183 | 핵심 기능 정상 작동 | 수동 + 자동(대리 점검) | 플랫폼별 MAN-P8-02: 시작·월드 선택·블록 조립·실행·저장·언어 전환·**오프라인(네트워크 끔)**. **v0.7.35 판정 기준(182와 같은 결정)** — **macOS**: 객관 몫 **자동 대리 점검 AUTO-P8-02**(D-052 — 릴리스 앱에서 시작 · 월드 선택 · 블록 조립 · 실행 · 저장 뒤 다시 실행해 이어 하기 · 언어 전환을 자동 입력으로, **네트워크를 막은 채**(`sandbox-exec` 네트워크 거부 + 실행 중 열린 소켓 0) 같은 흐름 — §7.2. **v0.7.39: 흐름 = 네 섬 44스테이지를 처음부터 끝까지**(대본 `p6_full` — D-180, REQ-PLAY-001 · PLAT-011)). 릴리스 앱에서 흐름 대본이 돌지 않으면 소스 트리 `run_p4_flow.sh`로 대신하되 기록에 "릴리스 바이트 아님 — 약한 증거"로 적는다. 대리 기록은 **통과로 세지 않음** · 사람 몫(MAN-P8-02) = **사람 확인 대기**(D-167 U-P8-4). **Windows · Linux** = 182와 같은 갈래(**판정 불가** — D-165 ① ② · D-040). 행 값 = **판정 불가**(G-RULE-7) — 이름 지정 승인(G-RULE-3) | AUTO-P8-02 기록 · OS별 MAN-P8-02 기록 또는 판정 불가 기록(§5.6 · §7.1) | **⛔** Windows · Linux / macOS = 사람 몫 대기 |
| REQ-PROC-184 | 최종 릴리스 문서 작성 | 리뷰 | `docs/release/`에 릴리스 노트(REQ-PROC-040: 버전·기능·알려진 문제·원문 §17 조건 판정·테스트 결과 링크) + 설치 가이드(PLAT-014, **작성자 아닌 사람이 따라 해 본 기록**). **v0.7.35 판정 기준(D-165 ③ · Queen D-166 결정 13 · 14)** — ① 릴리스 노트(판 폴더 — 칸: 판 = Core 판(D-167 U-P8-1) · 포함 기능 · **알려진 문제** = P2~P7 이름 지정 승인 전부 + D-163 ③ 행 + v1.1로 미룬 것(G-RULE-3) · 원문 §17 조건 12개 각각의 판정과 증거 링크(REQ-BRAND-018) · 시험 결과 링크(게이트 run_id · 패키지 SHA-256 64자) · "SD-T24 = macOS 몫 통과 · Windows · Linux 판정 불가" 줄) ② 설치 가이드 ko/en(ADR-0027 결정 5 목차 · OS 경고 대처 그림 · Windows "모두 압축 풀기" 그림 · Windows 절 "미확인" · Linux 절 "연기" 표시) ③ 리뷰 = **단계 4 반박 검토**(R-α 패키지 · 체크섬 · 고지 · 개인정보 / R-β 보호자가 가이드를 따라 할 수 있는지 — 문서 완전성 · 링크 · 판정 칸 대조, 결정 13) ④ **작성자 아닌 사람의 따라 하기(MAN-P8-03) = 대기**(D-165 ③ — 판정 불가 기록, 모든 OS). 행 값 = ④ 때문에 **판정 불가** — 이름 지정 승인(G-RULE-3) | `docs/release/`(판 폴더 · 설치 가이드) · 반박 검토 기록 · MAN-P8-03 기록 또는 판정 불가 기록 | ⚠ ①~③ 맥에서 가능 · ④ 사람 대기(모든 OS — D-165 ③) |

### 6.3 실기기·사람이 없어 판정 불가가 되는 항목 (D-028·REQ-PLAT-902 — 현재 개발 머신 macOS M4 한 대, OD-23 미응답)

**v0.7.29 — D-128(Phase 7)**: 기준 기기로 사용자의 **저사양 PC 한 대**(RD-LOW — 등급이 정의와 다르면 "근사" 표시, PERFORMANCE_PLAN §4.1)를 두 세션 쓴다(2차 세션은 **D-149/D-154로 하지 않음** — v0.7.32: 한 세션 · 근사 D-148). RD-NORMAL · RD-FLOOR · Linux 기기는 없다. 아래 행마다 RD-LOW로 풀리는 몫과 그대로 판정 불가인 몫을 적었다.

**v0.7.35 — Phase 8(사용자 D-165 · D-167, Queen D-166)**: Windows 실행 확인 · 체크리스트는 **미룸**(D-165 ① — 맥에서 할 수 있는 일 뒤 다시 묻는다), Linux는 **계속 연기**(D-040 · D-165 ②), 작성자 아닌 사람의 설치 가이드 리허설은 **대기**(D-165 ③), 맥 사람 체크리스트(MAN-P8-01 · 02)도 **미룸**(D-167 U-P8-4 — 맥은 자동 대리 점검만). 그래서 아래 P8 행은 "해소 안 되면" 칸이 이번 Phase의 계획된 값이다. 판정 불가 몫마다 **판정 불가 기록**(§7.1 — E 게이트가 "있음"으로 세지만 통과가 아님, §5.6)을 남기고, 진행은 그 몫 이름을 지정한 사용자 승인으로만(G-RULE-3 · G-RULE-6). 릴리스 노트 "알려진 문제"에 같은 행을 적는다(§6.2 REQ-PROC-184 ①).

| 항목 | 이유 | 해소 방법 | 해소 안 되면 |
|---|---|---|---|
| REQ-PROC-144 ③ · REQ-PROC-163 ② (어린이 확인), REQ-PLAY-016~020 | 어린이 플레이테스트 시행·보호자 동의가 사용자 결정(OD-23) — 답이 없거나 "못 함" | 사용자 승인 + 보호자 서면 동의(§7.4) | **판정 불가**(대리 점검으로 바꾸지 않음 — G-RULE-6). 진행은 그 기준 이름을 적은 사용자 승인으로만(G-RULE-3) |
| P3 보고 필수 PT-AB(REQ-UI-906·D-037) | RD-LOW 없음 | RD-LOW 기기(OD-05) | 판정 불가 + 해소 계획, P7 RD-LOW 측정에서 재판정(§6.4 보고형) |
| REQ-PERF-009·017의 GPU 시간 | Compatibility 렌더러의 GPU 타이머가 macOS M4에서 0(PERFORMANCE_PLAN §0.1a F4-E1) — Windows·Linux는 미실측 | Windows·Linux 기기에서 Phase 2(가능하면)·P8 실측 — v0.7.35: P8에서 재지 않음(D-165 ① ② · PERFORMANCE_PLAN P8 줄 — 성능 판정 없음) | 그 기기 GPU 시간 "미지원" + 대체 지표(OS GPU 사용률·해상도 스윕), 대체 사용은 사용자 확인(PERFORMANCE_PLAN U-PP-13) |
| REQ-PROC-172 · REQ-TEST-027 · REQ-PERF-001·010·011 | 기준 기기(RD-LOW·RD-NORMAL) 없음 — M4는 기준 아님. **v0.7.29 — D-128**: RD-LOW 한 대 있음 → TEST-027 · PERF-011 · 172 저사양 행은 RD-LOW로 판정. RD-NORMAL 없음 → PERF-010 · 172 일반 PC 행은 **계획된 판정 불가** | 사용자 기기 제공·대여(PRD Q-01·Q-21, PERFORMANCE_PLAN U-PP-01·02) | 판정 불가 → G-RULE-3 사용자 예외 승인(그 행 이름 지정 — "REQ-PROC-172 일반 PC 행") 없이는 P8로 못 감 |
| REQ-PLAT-007 (OpenGL 3.3) | 3.3 전용 환경 없음(v0.7.29 — D-128: RD-FLOOR 없음) | RD-FLOOR 기기, 또는 Linux + Mesa 근사(AP-2 — "근사"로만). RD-LOW 세션 `compat` 계획은 근사 기록만 낸다(`compat`은 **D-149/D-154로 하지 않음** — 영향: 근사 기록도 없음, v0.7.32). v0.7.35: ANGLE 경로를 보려던 Windows 실행 확인도 D-165 ①로 미룸 | 판정 불가(근사 기록은 참고) — 릴리스 노트 알려진 문제(D-163 ③) |
| REQ-PROC-171·173의 Windows·Linux 몫 | 그 OS 기기 없음(v0.7.29 — D-128: Windows 몫은 RD-LOW 세션 PT-05로 잰다 — **D-149/D-154로 하지 않음**(v0.7.32): 영향 = Windows 몫도 판정 불가) | P8 기기로 PT-05 축약(30분) 재실행 — v0.7.35: P8에서 하지 않음(D-165 ① Windows 미룸 · ② Linux 연기, P7 행 승인 D-164 그대로) | macOS · RD-LOW 몫만 판정하고 Linux는 판정 불가 — v0.7.35: Windows 몫도 판정 불가로 릴리스 노트 알려진 문제에(D-163 ③) |
| REQ-PROC-182·183 Windows·Linux, REQ-PLAT-001·002 | 실행 불가(TECH_SPIKE §10: 내보내기·형식만 확인) — v0.7.35: 내보내기 · 형식 · PCK 대조는 맥에서 판정(REQ-PROC-181) | 사용자 기기, VM 인정 여부 결정(PRD Q-02) — v0.7.35: Windows = D-165 ① 미룸(맥 일 뒤 다시 묻는다 · 지시서 뼈대 · 기록 양식 · 스모크 `.ps1` 초안까지 준비 — D-166 결정 12) · Linux = D-165 ② 연기(D-040) | 판정 불가 — v0.7.35: OS별 판정 불가 기록(MAN-P8-01 · 02 · 스모크 — §5.6) |
| REQ-PROC-182·183 macOS 사람 몫(MAN-P8-01 · 02) | v0.7.35: 기기는 있으나 사용자가 사람 체크리스트를 미룸(D-167 U-P8-4) | 사용자가 릴리스 후보로 약 15분 직접 확인(그때 MAN-P8 기록) | 사람 확인 대기 = 판정 불가 기록 — 객관 몫은 자동 대리 점검 AUTO-P8-01 · 02(D-052)로 기록하되 통과로 세지 않음 |
| SD-T24 · ARCHITECTURE U-AR-03 (Windows rename 의미) | Windows 없음 — v0.7.35: Linux도 연기(D-165 ②) | P8 Windows 기기 — v0.7.35: 시험은 만든다(D-166 결정 1 — 돌린 OS 몫만 판정 · OS 표식 줄, §3.3). 그 PC에서 돌릴지는 Windows 차례에 묻는다(결정 12) | 판정 불가 — 저장 설계가 rename 교체에 기대지 않게 만든 것(ADR-0007)이 위험 완화. v0.7.35: "SD-T24 = macOS 몫 통과 · Windows · Linux 판정 불가"로 보고 · 릴리스 노트에 적는다 |
| REQ-TEST-026 Windows OS 배율·실제 노트북 화면 | 기기 없음(v0.7.29: RD-LOW 세션 선택 항목 = OS 배율 125 · 150 % 스크린샷 — D-127 Q-PA7-7, 판정은 사람) | P8 Windows 기기 — v0.7.35: D-165 ①로 미룸 | 판정 불가(나머지 해상도 조합은 M4로 통과 가능) — 릴리스 노트 알려진 문제(D-163 ③) |
| REQ-PROC-184 설치 가이드 리허설(Windows·Linux) — v0.7.35: **모든 OS**(MAN-P8-03) | 기기 없음 — v0.7.35: 작성자 아닌 사람이 지금 없음(D-165 ③ — 대기) | 〃 — v0.7.35: 작성자 아닌 어른이 가이드만 보고 설치 · 실행(§7.2 MAN-P8-03) | 판정 불가 — v0.7.35: 판정 불가 기록 · 리뷰 몫은 단계 4 반박 검토(R-α · R-β — D-166 결정 13)로 대조하되 리허설을 대신하지 않음 |

> 지금 확인할 수 있는 대체 증거(M4 측정·근사 결과·성인 대리 점검)는 모두 보고서에 남기되 판정 칸에는 "판정 불가"로 쓴다. **"판정 불가"를 "통과(조건부)"로 바꿔 쓰는 표현을 금지**한다(ADR-0023).

### 6.4 보고형 게이트와 달성형 게이트 (ADR-0023 결정 5 — R2-022, PRD CHG-15·CHG-16)

게이트 문장이 **측정·보고 자체**인 항목은 기록이 빠짐없이 있으면 통과하고(보고형), 같은 측정의 **달성 여부**가 기준인 항목은 기준 기기가 없으면 판정 불가다(달성형). 보고형 안의 판정 불가 행은 해당 REQ를 "미확인"으로 남기며 그 행을 매 Phase 보고서의 "미해결 게이트"와 릴리스 문서 알려진 문제에 다시 적는다. 보고형으로 읽는 것은 원문 문구를 글자 그대로 읽은 해석이지만 숨기지 않고 사용자에게 확인받는다(PRD §6.2 CHG-15 — OD-07과 함께).

| 게이트 · 항목 | 유형 | 보고형이면 "완전한 기록"의 조건 | 연결된 달성형 판정 |
|---|---|---|---|
| REQ-PROC-124 「성능 측정 완료」(P2) | **보고형** | PERFORMANCE_PLAN §10.2 형식 + FPS·메모리·CPU/GPU 표 + 기기 등급 표시(M4면 "기준 기기 아님") | PERF-010·011 달성은 P7 REQ-PROC-172 |
| (P3 보고 필수) PT-AB — REQ-UI-906·D-037 | **보고형** | BENCH-09 A/B 표 + Δ 판정(4값) + 판정 불가면 해소 계획 | ADR-0020 재검토 여부(RD-LOW Δ ≥ +10 %) — RD-LOW 측정 때까지 "미확인"(PRD CHG-16) |
| REQ-PROC-174 「목표 성능 달성 여부 보고」(P7) | **보고형** | 원문 §10 표 5행 + CPU/GPU 표(PT-06) 각각의 값·4값 판정·원자료 링크 | REQ-PROC-172 |
| REQ-PROC-172 「심각한 성능 문제 없음」(P7) | **달성형** | — | 기준 기기 없으면 판정 불가(v0.7.29 — D-128: 일반 PC 행 = 계획된 판정 불가 · 저사양 행 = RD-LOW) |
| REQ-PROC-171·173(P7) | 달성형 | — | macOS 판정 가능, Windows 몫 = RD-LOW 세션 PT-05(D-128 — **D-149/D-154로 하지 않음**(v0.7.32): 영향 = 판정 불가), Linux 몫은 판정 불가(§6.3) |
| REQ-TEST-027 · REQ-PLAT-007(P7) | 달성형 | — | ⛔ 기기 없으면 판정 불가 |
| REQ-PROC-181~184(P8 — v0.7.35) | **달성형**(보고형 아님) | — | 181 = 맥에서 세 OS 판정 · 182 · 183 = OS마다 몫, Windows · Linux · macOS 사람 몫은 판정 불가(D-165 · D-167 U-P8-4) · 184 = 리허설 대기로 판정 불가. 판정 불가 기록이 있어 E 게이트가 COMPLETE여도 **통과가 아니다**(§5.6) |
| 그 밖의 P0~P8 게이트 | 달성형 | — | §6.2 각 행 |

### 6.5 상시 프로세스 규칙의 확인 방법 (REQ-PROC-001~004·016·018·020~022·025~030·035~037·040·901~904)

게이트 행이 아닌 개발 규칙(원문 §13 머리·§15·§16·§18)도 **Phase 보고서마다** 같은 4값으로 확인한다(Queen이 보고서에 표로 붙이고, 이 문서가 확인 방법을 정한다). 확인 근거가 없으면 "미실행".

| REQ | 규칙 | 확인 방법 | 근거 |
|---|---|---|---|
| REQ-PROC-001·035 | 단계별 개발 · 승인 후 순차 진행 | `docs/phase-reports/P<N>_report.md`가 0→8 순서로 있고 건너뛴 Phase 0 | 파일 목록 |
| REQ-PROC-002·003·004 | 결과 제출 · 게이트 통과 후 이동 · 실패 시 진행 금지 | §6.1 G-RULE-1·2, §6.2 판정표 전 행의 4값·증거 경로, `CI_VERDICT RESULT: PASS` run_id | Phase 보고서, `verdict.json` SHA-256 |
| REQ-PROC-016 | 작업 순서 8단계 | Phase 보고서에 8단계 수행 기록 | Phase 보고서 |
| REQ-PROC-018 | **동시 수정 금지** | 병렬 작업이 있는 Phase마다 보고서에 **파일 담당 표**(파일·폴더 → 담당자 1명)가 있고, 커밋·작업 기록에서 한 파일을 같은 시기 두 담당자가 고친 경우 0. Phase 0은 BRIEF §6과 수정 라운드 배정표(`docs/_shared/review/FIX_ROUND_1.md`) | 담당 표 + 커밋 기록(`git log --name-only` 대조) |
| REQ-PROC-020 | 통합 순서(테스트·리뷰 뒤) | 병합 기록마다 CI run_id·리뷰 기록 링크 | 병합 기록 |
| REQ-PROC-021·022 | 기존 파일 조사 · 무단 삭제·덮어쓰기 금지 | 작업 시작 조사 기록, 삭제·덮어쓰기 사유(보고서·커밋), 원문 정본 체크섬 불변 | `shasum docs/_shared/ORIGINAL_SPEC.md` 비교 |
| REQ-PROC-025·026 | 임시 구현을 완료로 보고 금지 · Mock 구분 | 보고서 기능 상태 "완료/임시/미구현" 3분류, **Mock 목록 = `tests/support/` 클래스 목록**(ARCHITECTURE v0.4 §4.5 — §1.4 (나)) + 임시 코드(예: PT-AB 방식 B 비교 코드). 제품 대체 구현 (가)는 Mock 목록에 넣지 않고 "headless 제품 경로"로 따로 표기. R-17(LC-T19)이 이름·위치 규칙을 강제 | 보고서, §1.4 |
| REQ-PROC-027·028 | 실행 안 한 테스트 통과 보고 금지 · 실제 실행 검증 | §4.2 PASS의 뜻(run_id·명령·일시·해시), §4.4 확인법, §7.1 MAN 기록 양식 | CI 산출물, MAN 기록 |
| REQ-PROC-029 | 오류 원인 분석·수정·재검증 | §8 결함 기록·회귀 규칙 RG-1~RG-6 | `docs/quality/defects/` |
| REQ-PROC-030 | 일괄 구현 금지 | Phase 0 승인 전 게임 구현 코드 0(스파이크는 `docs/architecture/spike/`만) | 파일 목록 |
| REQ-PROC-036·037 | 임의 축소 금지 · 변경 승인 | 변경 기록마다 사유·영향 REQ·사용자 승인. **무응답은 승인이 아니다**(G-RULE-6). 테스트 면제도 사용자 승인(§5.5) | PRD §6.2 변경 표 응답, `tests/waivers.json` |
| REQ-PROC-040 | 릴리스 문서 | §6.2 REQ-PROC-184 행 | `docs/release/` |
| REQ-PROC-901 | 문서 언어(한국어 본문 + 영어 식별자) | 문서 리뷰 체크리스트 항목(ARCH_REVIEW·Phase 보고 리뷰) | 리뷰 기록 |
| REQ-PROC-902 | REQ ID 체계 | 다른 문서의 REQ ID ⊆ PRD 부록 B — R1 `check_refs.py` REQ 대조를 Phase 보고마다 재실행 | R1 출력 |
| REQ-PROC-903 | 서드파티 대장 | PS-T08(§3.10 — v0.7.26: 배포 자산 전부, 모듈 폴더 · 모듈 대장 포함 = C4 대장 몫, 회귀 BUG-0087) | CI |
| REQ-PROC-904 | 게이트 판정 값 4종 | §6.1 표·G-RULE-3·6·7, 보고서의 모든 게이트 행이 4값 중 하나이고 판정 불가·미실행을 통과로 적은 곳 0, 판정 불가를 둔 진행마다 이름 지정 승인 | Phase 보고서 리뷰 |
| REQ-PLAT-902 | 실기기 없는 판정의 처리 | §6.3 표, 모든 성능·플랫폼 기록에 `device.json` `class`, 근사·M4 결과에 "기준 기기 아님"(PERFORMANCE_PLAN §3.3·§4.4) | 측정 보고서 |

---

## 7. 수동 테스트 · UX 검증 · 어린이 플레이테스트

### 7.1 체크리스트 형식 (모든 MAN-* 기록이 따르는 양식)

기록 파일: `docs/phase-reports/evidence/P<N>/MAN-<id>_<YYYY-MM-DD>.md` (Queen이 Phase 보고서에 링크). 양식 원본은 이 절.

```markdown
# MAN-P2-02 충돌 및 물리 — 10분 자유 이동
| 항목 | 값 |
|---|---|
| 빌드 | 커밋 <hash> · Core <ver> · 창 모드 실행 명령 `godot --path . --windowed --resolution 1920x1080` 또는 내보낸 빌드 경로 |
| 기기 | <device_id 또는 "M4 개발 머신"> · OS · 해상도 |
| 실행자 | <이름 대신 역할: 작성자 / 리뷰어 A> (작성자가 아닌 사람이 필요한 항목은 표시) |
| 일시 | YYYY-MM-DD HH:MM (현지) |
| 같이 돈 CI | run_id <…> (CI_VERDICT PASS) |

| # | 확인 | 절차 | 기대 | 결과(통과 / 문제[심각도] / 해당 없음) | 증거(스크린샷·영상 경로) |
|---|---|---|---|---|---|
| 1 | 벽 통과 | 허브의 벽·울타리 10곳을 각각 3초 밀기 | 통과 0 | | |

문제 목록: (심각도 상·중·하 — §8.2, 결함이면 BUG-ID)
```

- 결과 칸을 비우거나 "아마 됨"으로 쓰면 그 항목은 **미실행**이다(§6.1).
- 화면이 있는 기능은 창 모드 실제 실행 + 스크린샷·영상, 도메인 로직은 headless 자동 실행 로그도 인정(REQ-PROC-028, PRD I-26).

**판정 불가 기록**(v0.7.35 — Queen D-166 결정 5): 기기 · 사람이 없어 그 몫을 돌리지 못한 것을 "안 했다"가 아니라 "판정 불가로 정해졌다"로 남기는 작은 기록. E 게이트가 "있음"으로 세지만 **통과가 아니다**(§5.6 · §6.1 — ADR-0023). 기록 파일: `docs/phase-reports/evidence/P<N>/UNDECIDABLE_<항목 id>_<YYYY-MM-DD>.md`(`<항목 id>` = §5.6 항목 id 그대로 — 예: `UNDECIDABLE_MAN-P8-01-WINDOWS_2026-12-23.md`). 한 파일 = 한 항목.

```markdown
# 판정 불가 기록 — MAN-P8-01-WINDOWS
| 항목 | 값 |
|---|---|
| 항목 | MAN-P8-01-WINDOWS |
| 결과 | 판정 불가 |
| 결정 ID | D-165 |
| 커밋 | <게이트 커밋 40자> |
| 일시 | YYYY-MM-DD |
| 실행자 | <역할: Queen / 기록 작업자> |
| 사유 | Windows 실행 확인 · 체크리스트 미룸 — 맥 일 뒤 다시 묻는다 |
| 해소 조건 | 그 OS 기기에서 MAN-P8-01 실행 → 실제 기록으로 바꾸고 이 파일은 지운다 |
```

- **필수 칸**(빠지면 "증거 불완전"): 항목 · 결과(`판정 불가`로 시작) · 결정 ID(`D-` + 세 자리 — 그 몫을 판정 불가로 만든 결정) · 커밋(게이트 커밋 — §5.6 커밋 대조) · 일시 · 실행자. **권장 칸**: 사유 · 해소 조건.
- 칸 찾기는 §5.6 규칙 그대로(표 첫 칸 = 칸 이름). 맥 사람 몫(MAN-P8-01 · 02 macOS)은 결과 `판정 불가`, 사유 "사람 확인 대기 — D-167 U-P8-4"로 적는다. 대리 점검 기록(AUTO-P8-*)이 있어도 이 기록을 대신하지 않는다(D-052).
- 판정 불가 기록은 그 몫을 진행시키지 않는다 — 진행은 그 몫 이름을 지정한 사용자 승인으로만(G-RULE-3 · G-RULE-6). Phase 보고서 · 릴리스 노트 "알려진 문제"에 같은 몫을 적는다.

### 7.2 수동 체크리스트 목록

| ID | 게이트 | 내용(요지) | 실행자 |
|---|---|---|---|
| MAN-P1-01 | PROC-111 | Godot 4.7.2로 프로젝트 열기 → 실행 → 메인 메뉴까지 오류 로그 0, 메인 화면 스크린샷(ko·en) | 작성자 가능 |
| MAN-P2-01 | PROC-121 | 걷기·달리기·회전·점프·상호작용 각각 시연 영상(또는 연속 스크린샷), 애니메이션 상태가 동작과 맞음 | 작성자 가능 |
| MAN-P2-02 | PROC-122 | 10분 자유 이동: 벽 통과 0, 끼임 0, 낙하 복귀 동작, 경사·계단·좁은 틈 | **작성자 아닌 사람** |
| MAN-P2-03 | PROC-123 | 탐험 카메라: 캐릭터가 화면 밖으로 나가지 않음, 벽에 가릴 때 처리(투명화·당김), 급회전 멀미 없음 | 작성자 아닌 사람 |
| AUTO-P2-02·03·AUTO-SND | PROC-122·123(객관 몫) | **자동 대리 점검 기록**(D-052): `tools/development/auto_playcheck/run_playcheck.sh` — 창 모드·사람과 같은 입력 경로·실제 물리로 MAN-P2-02·03·효과음의 잴 수 있는 몫을 판정(검출기마다 넣은 고장 시험 필수), 기록 = `evidence/P2/AUTO-*_<날짜>.md`(§7.1 양식). **작성자 측 실행 — "작성자 아닌 사람" 점검을 대신하지 않는다**: 사람 몫(체감·연출·소리 어울림)은 "사람 확인 대기"로 남고, 그 상태로 다음 Phase에 가려면 사용자가 항목 이름으로 승인한다 | 자동 봇(작성자 측) |
| MAN-P4-01 | PROC-141 | 새 저장으로 W1 처음부터 끝까지 **손으로** 플레이(기준 해답을 보지 않고) — 막힌 곳·크래시·이상 동작 기록 | 작성자 아닌 사람 |
| AUTO-P4-01 | PROC-141(객관 몫) | **자동 대리 점검**(D-052·D-073 — v0.7.14 기록): `tools/development/auto_playcheck/run_p4_flow.sh --plan w1_full`(214걸음 — 실제 마우스·키·걷기, 창·headless 같은 몸통 `p4_flow.gd`, 창 짝 시험 `tests/ui/test_w1_playthrough_windowed.gd`도 같은 대본). 검출기 ① crash ② log_error ③ stuck ④ not_found ⑤ blank ⑥ **mismatch**(v0.7.14 — Queen D-086 RB-13 · D-088 CR-FT-6: 값·목적지 — 들어간 스테이지 · 보상 화면에 **그려진** 별 그림 수 · 코인·XP·끈기 카드 글 = `get_last_grant()` 값의 번역 문장, 기대가 맞은 뒤 8 s 안에 맞아야 함) — 검출기마다 고장 시험(⑥ = `wrong_value`). 마지막 줄 `AUTO_P4_01_VERDICT RESULT: PASS\|FAIL`. MAN-P4-01(이해해서 푸는지·재미·톤)을 대신하지 않는다 — 사람 확인 대기 | (자동) |
| MAN-P6-01 | PROC-161 | 새 게임 → 4개 월드 전체 → 보상·업적·꾸미기 확인(긴 세션은 나눠도 됨, 저장 이어 하기 포함) | 작성자 아닌 사람 |
| MAN-P8-01 | PROC-182 | 플랫폼별 실행: 설치(가이드대로) → 첫 실행 보안 경고 대처 → 실행 → 종료 → 재실행, 저장 위치(`%APPDATA%\BoKo` 등 — ARCHITECTURE §11.1) 확인. v0.7.35 기록 = OS마다 `evidence/P8/MAN-P8-01_<os>_<YYYY-MM-DD>.md`(`<os>` = `macos` · `windows` · `linux`) — 지금은 세 OS 모두 미룸(D-165 ① ② · D-167 U-P8-4) → 판정 불가 기록(§7.1) | 각 OS 기기 |
| MAN-P8-02 | PROC-183 | 플랫폼별 핵심 흐름: 시작·월드 선택·블록 조립·실행·저장·언어 전환·**네트워크를 끈 상태로 전체 흐름**(REQ-PLAT-011). v0.7.35 기록 = `evidence/P8/MAN-P8-02_<os>_<YYYY-MM-DD>.md` — 지금은 MAN-P8-01과 같이 판정 불가 기록 | 각 OS 기기 |
| MAN-P8-03 | PROC-184, PLAT-014 | 설치 가이드 리허설: **작성자가 아닌 어른**이 가이드만 보고 설치·실행(보호자 시점), 막힌 단계 기록. v0.7.35 기록 = `evidence/P8/MAN-P8-03_<YYYY-MM-DD>.md`(기록 안에 OS 적음) — 지금은 대기(D-165 ③) → 판정 불가 기록 | 작성자 아닌 사람 |
| SMOKE(macOS · Windows · Linux) | PROC-182 ⓐ | **릴리스 스모크**(v0.7.35 — Queen D-166 결정 2): `tools/release/smoke_release.sh`(macOS · Linux 공용 — Windows는 `.ps1` 초안만, 결정 12)가 내보낸 릴리스 빌드를 바이트 그대로 두고 `override.cfg` 하네스로 부팅 → 로그(macOS = 홈 아래 `Library/Application Support/BoKo/logs/`)에서 모듈 적재 4 · 격리 0 · 부팅 끝 줄 · `ERROR` 0 → 인스턴스 잠금 치움. 기록 = `evidence/P8/SMOKE_<os>_<YYYY-MM-DD>.md`(§7.1 칸 — 실행자 · 일시 · 빌드(커밋 40자) · 결과 · 패키지 SHA-256). Windows · Linux = 판정 불가 기록 | (자동) |
| AUTO-P8-01 | PROC-182(macOS 객관 몫) | **자동 대리 점검**(D-052 — v0.7.35, 실행 = 단계 3 P8-M): 릴리스 앱에서 ① 격리 속성을 붙여 첫 실행이 막히는지(`spctl` 거부 — 가이드 경고 대처 그림과 같은 화면) ② 종료 → 다시 실행 · 저장 위치 ③ 두 번째 실행이 막히는지(인스턴스 잠금) ④ 로그에 개인정보 없음(시험용 집 폴더에 심은 가짜 이름으로 봄) ⑤ (v0.7.40) 표준 출력과 게임 로그의 오류 줄 0 — 끝날 때 엔진이 적는 줄까지. 빠지거나 빈 기록은 통과가 아니다. 끝날 때 남은 객체는 하나라도 오류다(`judge_flow.py` — 0.4.0에서 BUG-0142를 고쳐 봐주던 자리를 없앰). 기록 = `evidence/P8/AUTO-P8-01_macos_<YYYY-MM-DD>.md`(§7.1 양식). **MAN-P8-01을 대신하지 않는다** — 사람 몫 대기(D-167 U-P8-4) | (자동) |
| AUTO-P8-02 | PROC-183(macOS 객관 몫) | **자동 대리 점검**(D-052 — v0.7.35): 릴리스 앱에서 시작 · 월드 선택 · 블록 조립 · 실행 · 저장 뒤 다시 실행해 이어 하기 · 언어 전환을 자동 입력으로, **네트워크를 막은 채**(`sandbox-exec` 네트워크 거부 + 실행 중 열린 소켓 0) 같은 흐름 — **네 섬 44스테이지를 처음부터 끝까지**(v0.7.39 — 대본 `p6_full`, D-180). 릴리스 앱에서 흐름 대본이 돌지 않으면 소스 트리 `run_p4_flow.sh`로 대신하고 "릴리스 바이트 아님 — 약한 증거"로 적는다. 기록 = `evidence/P8/AUTO-P8-02_macos_<YYYY-MM-DD>.md`. **MAN-P8-02를 대신하지 않는다** | (자동) |
| MAN-SAFE-01 | SAFE-802(P4·P5·P6) | 월드별 콘텐츠 적합성(폭력·공포·차별·위험 따라 하기 없음 — GAME_DESIGN 체크리스트), 광고·결제·외부 링크·계정 화면 0(UX-H10과 함께) | 작성자 아닌 사람 |
| MAN-BRAND-01 | BRAND-016·017(P4·P6) | 참고 서비스와 구도·형태가 같지 않은지(UX-H12 — 리뷰어 2명) | 리뷰어 2명 |
| UX-H01~H14 | PROC-144·163 | **UI_UX_SPEC §11.1 휴리스틱 점검표 그대로**(재정의 안 함) — 화면마다 통과/문제(심각도)/해당 없음 | 작성자 아닌 어른 1명 이상 |

### 7.3 UX 검증 연결 (UI_UX_SPEC §11 ↔ 이 문서)

| UI_UX_SPEC | 이 문서에서의 자리 |
|---|---|
| (A) 자동 검사 UX-A01~A11 | §2.2 X10 — R 게이트 대상(계획 ID), headless 부분은 C6, 그림·입력 지연은 W1·W2. 해상도 목록 = PERFORMANCE_PLAN §9 매트릭스(UI_UX §4.5 표 + 2560×1440·3840×2160·32:9) — **REQ-TEST-026에 합침** |
| (B) 휴리스틱 UX-H01~H14 | §7.2 — E 게이트(§5.6) 증거 |
| (C) 어린이 플레이테스트 | §7.4 |
| §11.5 게이트 판정 규칙(P4 ①~④, P6 ①~③, P7 해상도) | §6.2 REQ-PROC-144·163·TEST-026 행에 옮김. 단 "어린이 플레이테스트를 못 하면 성인 대리 점검으로 판정" 부분은 수정 라운드 1 Queen QD-3에 따라 **이 문서 §6.2·§7.4가 정본**(어린이 확인 기준 = 판정 불가, 이름 지정 승인으로만 진행 — PRD REQ-PROC-144·163과 같음) |
| 문제 심각도 상·중·하 | §8.2와 같은 정의 |

### 7.4 어린이 플레이테스트 — **사용자·보호자 동의가 있을 때만** (PRD Q-16, §7.2·§7.3, UI_UX_SPEC §11.3)

| 항목 | 규칙 |
|---|---|
| 시행 조건 | 사용자가 플레이테스트를 승인하고(인원·시점·장소), **참가 아동 보호자의 서면 동의**가 있을 때만. 동의서 원본은 저장소에 넣지 않는다(사용자가 보관) |
| 프로토콜 | PRD §7.2 그대로(참가자·세션 30~40분·과제 T1~T7·도움 단계 ①②③·사후 질문·사전/사후 퀴즈) + UI_UX_SPEC §11.3 관찰 항목 |
| 기록 위치 | `docs/quality/playtest/YYYY-MM-DD_<session>.md` (UI_UX_SPEC가 위치를 이 문서에 맡김) — 참가자 번호·나이대만, 이름·사진·목소리·학교 등 **개인 식별 정보 0**. 녹화는 별도 동의가 있을 때만이고 영상은 저장소에 넣지 않는다 |
| 빌드 | 플레이테스트 빌드 = 그날 CI PASS인 커밋의 내보낸 빌드(run_id 기록). 기기 안 익명 진행 기록(PRD Q-17)은 사용자가 승인한 경우에만 |
| 결과 해석 | 숫자는 신호일 뿐(소수 참가자 — PRD §7.3 판정 원칙). 미달 항목은 원인·조치를 기록, '상' 문제는 결함으로 등록(§8) |
| 못 할 때 (또는 사용자가 답하지 않았을 때) | 성인 대리 점검(UX-H01~H14 + MAN-P4-01·P6-01)은 **문제 찾기용으로 그대로 하고 기록**한다(그 '상' 문제는 REQ-PROC-144 ④·163 ③ 판정에 들어감). 그러나 대리 점검은 어린이 확인을 **대신하지 않는다**: REQ-PROC-144 ③·REQ-PROC-163 ②는 **"판정 불가"**, REQ-PLAY-016~020은 **"미확인"**, REQ-PROC-143의 개념 퀴즈는 "미실시"(REQ-PLAY-019 미확인). 판정 불가 기준을 둔 채 다음 Phase로 가려면 사용자가 그 기준을 이름으로 지정해 승인한다(§6.1 G-RULE-3·6·7, ADR-0023) — **무응답은 승인이 아니다**. 실행하지 않은 플레이테스트 결과를 쓰지 않는다(REQ-PROC-027) |

### 7.5 자동화하지 않는(못 하는) 테스트와 사유 (REQ-TEST-024 「자동화하지 못한 테스트는 수동 절차와 사유 목록」)

| 무엇 | 사유 | 대신 |
|---|---|---|
| 10분 자유 이동 끼임(MAN-P2-02) | 사람이 하는 불규칙 조작이 목적(대본으로는 경로가 고정) | SCN-02가 기본 경우를 자동으로, 수동이 나머지 |
| W1·전체 손 플레이(MAN-P4-01·P6-01) | "막힘"은 사람의 이해 문제를 포함 | SCN-04·06이 기술적 완주를 자동 확인 |
| 휴리스틱 UX-H01~H14 | 판단이 필요 | UX-A가 측정 가능한 부분을 자동 |
| 어린이 플레이테스트 | 사람·동의 필요 | §7.4 |
| 플랫폼별 설치·보안 경고(MAN-P8-01·03) | OS 대화 상자·서명 상태는 사람이 겪는 절차 | 내보내기·형식·체크섬은 자동(PROC-181) |
| 콘텐츠 적합성·브랜드 비교(MAN-SAFE-01·BRAND-01) | 판단 | 금지어 목록 검사(UX-A07의 문구 검사)로 일부 자동 |
| 기준 그림 차이 판단(W2) | 의도한 디자인 변경과 구분해야 함 | 차이가 기준을 넘으면 "사람 확인 요청"으로 멈춤 |
| 기준 기기 위 성능 측정 시작 | 기기에 사람이 실행 파일을 옮겨 시작 | 측정·판정 자체는 자동(PERFORMANCE_PLAN §2.3) |

---

## 8. 결함 · 회귀 관리 (원문 §16-9 「오류가 발생하면 원인을 분석하고 수정한 후 재검증한다」, REQ-PROC-029)

### 8.1 결함 기록 형식 — `docs/quality/defects/BUG-NNNN.md` (번호 재사용 금지)

| 필드 | 내용 |
|---|---|
| ID · 제목 | `BUG-0001` · 한 줄 |
| 발견 | 일시 · Phase · 경로(테스트 ID / CI run_id / MAN-* / 플레이테스트 세션 / 성능 측정) · 발견자(역할) |
| 환경 | 빌드(커밋·Core 버전·빌드 종류) · 기기·OS · 설정(품질·해상도·언어) |
| 재현 절차 | 번호 매긴 단계, 재현율(예: 10회 중 10회) |
| 기대 / 실제 | 각각 한 문단 + 로그·스크린샷 경로 |
| 심각도 | §8.2 |
| 원인 분석 | 왜 생겼나(코드 위치·설계 문서 절), 같은 원인의 다른 곳이 있는지 |
| 수정 | 커밋 해시, 바꾼 파일, 설계 문서·ADR을 고쳤으면 그 변경 이력 |
| 회귀 테스트 | 새로 만든 테스트 함수와 `@test-id BUG-NNNN`, 그 테스트가 **수정 전 커밋에서 실패**한 run_id |
| 재검증 | 수정 커밋에서 CI 전체 PASS run_id + (수동으로 발견한 결함은) 원래 재현 절차를 다시 해 본 기록 |
| 상태 | `열림` → `분석됨` → `수정됨` → `검증됨` → `닫힘` / `보류`(사용자 승인, 사유) / `중복`(원 BUG ID) |

### 8.2 심각도 (UI_UX_SPEC §11.3 정의와 같게 + 기술 항목)

| 등급 | 기준 |
|---|---|
| **상** | 과제를 끝내지 못하게 막음 · 크래시·멈춤 · 데이터 손실·저장 손상 · 안전·개인정보·결제·외부 링크 · **보안 검사 우회(모듈 스크립트 실행 등 MT-087~089 류)** · 거짓 통과(판정기 결함) · 아이가 포기하거나 울음 |
| **중** | 도움이 필요했음 · 같은 실수 2회 이상 · 혼란을 말로 표현 · 성능 예산 초과 · 잘못된 실패 설명 |
| **하** | 겉모양·사소한 불편 |

- '상' 결함이 열려 있으면 그 Phase 게이트는 불통과(REQ-PROC-163 "상 문제 0"을 모든 Phase로 넓힘 — 제안, U-TP-05).

### 8.3 회귀 테스트 규칙

| # | 규칙 |
|---|---|
| RG-1 | 자동으로 잡을 수 있는 결함은 **수정 전에** 그 결함을 드러내는 테스트를 먼저 쓴다(실패 확인 run_id를 결함 기록에). 자동화가 안 되면 체크리스트에 항목을 추가하고 사유를 적는다 |
| RG-2 | 회귀 테스트는 결함 ID를 단다(`## @test-id BUG-NNNN`) → 상태가 `수정됨` 이상이면 **영구 요구 테스트**(R5). 지우려면 사용자 승인 면제(§5.5) |
| RG-3 | 수정 후 재검증은 그 테스트 하나가 아니라 **CI 전체**(§4) — 새 run_id(G-RULE-5) |
| RG-4 | 결함이 계획 문서의 빈틈에서 왔다면(케이스 누락) 해당 문서(CODING_ENGINE §13 / MODULE_SYSTEM §12 / 이 문서 §3)에 케이스 ID를 추가하는 변경을 같이 제안한다 |
| RG-5 | **가끔 실패하는(flaky) 테스트는 결함이다**(심각도 중 이상). CI 재시도 없음(DT-11). 고칠 때까지 끄려면 면제(§5.5, 사용자 승인)만 — 몰래 `skip` 금지(V8가 잡음) |
| RG-6 | 성능 회귀(BENCH 결과가 같은 기기 직전 값보다 10 % 넘게 나빠짐)는 결함 `중`으로 기록하고 원인 조사 |

### 8.4 결함 목록

`docs/quality/defects/INDEX.md` — 결함 파일에서 스크립트로 만든 표(ID·제목·심각도·상태·Phase·회귀 테스트). Phase 보고서는 "열린 결함 수(상/중/하)"와 이 표를 링크한다.

- **v0.7.23 — 처음 만듦**(Phase 6 단계 0 — Queen D-111 목록 13 · 조사 Q-PA-4): P4·P5 보고서 4·5·9절 · R-α·R-β 발견 · 대리 점검 CD-1~7을 `BUG-0001`~`BUG-0063` 63줄로 모음. **심각도는 모두 "(추정)"**(사람이 매기지 않음). REQ-PROC-163 ③ 자동 몫 = 열린 '상'(추정) 0 · **사람 몫 = 미정 — 사람 리뷰 없음**. 옛 결함은 파일 없이 표 한 줄 — 고친 결함을 `BUG-NNNN.md` 파일로 만들면 판정기 R5가 `@test-id BUG-NNNN` 통과 시험을 요구하는데 옛 회귀 시험에는 BUG 태그가 없기 때문(태그를 더하면 파일로 옮김). 스크립트는 아직 없다(표는 손으로)

---

## 9. 미결정 · 변경 제안 · 변경 이력

### 9.1 미결정 사항

| ID | 내용 | 기본안 | 결정 주체 |
|---|---|---|---|
| U-TP-01 | 판정 불가 게이트를 둔 채 다음 Phase로 가는 예외를 허용할지(§6.1 G-RULE-3, ADR-0023, OD-07) | 사용자가 게이트(기준 단위 — G-RULE-7)를 이름으로 지정해 명시 승인할 때만. **무응답은 승인이 아니다**(G-RULE-6) | **사용자** |
| U-TP-02 | 어린이 플레이테스트 시행(PRD Q-16 → OD-23) — 인원·시점·동의 절차 | 동의 시 P4·P6 시행. 못 하거나 **답이 없으면** REQ-PROC-144 ③·163 ②는 "판정 불가"(대리 점검으로 바꾸지 않음 — 수정 라운드 1 QD-3, §7.4), 진행은 이름 지정 승인으로만 | **사용자** |
| U-TP-03 | Windows·Linux 실행 확인에 VM을 인정할지(PRD Q-02) | 기능 확인에는 인정, 성능 판정에는 불인정 | **사용자** |
| U-TP-04 | 외부 CI 서비스 사용(선택) | 쓰지 않음 — 로컬 스크립트가 정본 | 사용자 |
| U-TP-05 | '상' 결함 0을 모든 Phase 게이트 조건으로 넓히기(§8.2) | 넓힌다(제안) | 사용자·Queen |
| U-TP-06 | 테스트 ID 표기 방식(주석 `@test-id` vs 함수 이름에 ID) | 주석(계획 문서의 함수 이름을 그대로 쓰기 위해) | Queen |
| U-TP-07 | GdUnit4가 `assert_error`로 감싼 의도적 오류를 로그에 `SCRIPT ERROR`로 남기는지(V7 허용 목록 필요 여부) | Phase 1 첫 주 실측 | Phase 1 |
| U-TP-08 | headless에서 창 크기를 지정해 Control 사각형 검사(UX-A03·A08)를 돌릴 수 있는지(UI_UX U-UX-12) | 안 되면 창 모드 W1로 | Phase 1 |
| U-TP-09 | 씬 러너 `simulate_frames`가 headless에서 트윈을 결정적으로 진행시키는지(IT-CE의 전제) | Phase 1 실측, 안 되면 IT-CE를 창 모드로 | Phase 1 |
| U-TP-10 | GdUnit4 매개변수 테스트(스테이지별 케이스)의 XML testcase 이름 형식 | Phase 1 실측 후 R3·S1 파서 확정 | Phase 1 |
| U-TP-11 | ~~조건부 케이스(INST-T01·T02, RW-T08·T14)의 채택 — D-018 즉시 실행, GAME_DESIGN DM-GD-02·04~~ → **해소**: INST-T01·T02 채택(D-055 OD-15) · RW-T08 채택(D-073 끈기 보너스 — `tests/plan_decisions.json` adopted) · RW-T14는 조건부가 아니다(DATA_MODEL §11.1 규칙 8 반영됨 — v0.7.10 Queen D-074 E-1, 이름 칸 "조건부" 삭제) | — | 사용자(완료) |
| U-TP-12 | 게이트 검사 산출물 보관량(`docs/phase-reports/evidence/`에 XML 전체를 둘지) | 요약 4파일 + XML, 로그는 해시만 | Queen |

### 9.2 브리프 변경 제안 (Queen 검토)

| # | 제안 | 사유 | 영향 | 상태(수정 라운드 1 확인) |
|---|---|---|---|---|
| BP-TP-1 | BRIEF §8 함정 추가(B5 실측): **GdUnit4 CLI는 기본이 fail-fast** — `-c` 없이 돌리면 실패 suite의 나머지 테스트가 실행되지 않고 XML `skipped="0"`·루트 `tests` 속성은 그대로 → CI는 `-c` 필수, testcase는 요소 수로 센다 | ADR-0002 명령(`-c` 없음)대로 하면 실패 뒤 테스트가 조용히 빠진다 | ADR-0002 §2 명령 갱신(A1·Queen), ADR-0021 | **반영됨**(BRIEF §8 B5 실측 줄, ADR-0002 개정 이력) |
| BP-TP-2 | D-010 보충: 판정 규칙 = ADR-0002 V1~V7 + **ADR-0021 V8~V11·S1·R1~R5** | 확장된 판정을 모두가 같은 이름으로 | TEST_PLAN·Phase 보고 | 부분 반영(ADR-0002 개정 이력이 V8~V11·R 게이트를 ADR-0021 정본으로 인용) — BRIEF D-010 문구는 그대로, Queen 검토 대기 |
| BP-TP-3 | 용어집 추가: **계획 테스트 ID**(`@test-id`), **있어야 할 테스트 게이트(R 게이트)**, **면제(waiver)**, **게이트 판정 값 4종**(통과·불통과·판정 불가·미실행), **run_id** | | 용어집 | 미반영(BRIEF §3에 없음) — Queen 검토 대기 |
| BP-TP-4 | D-028 보충(PERFORMANCE_PLAN BP-PP-2와 같음): 판정 불가는 통과가 아니며, 판정 불가 게이트를 둔 채 진행하려면 사용자 명시 승인 | 원문 §13·§16-10 | 모든 Phase | **반영됨**(BRIEF D-028 보충 — 판정 값 4종, 판정 불가 ≠ 통과, 이름 지정 승인) |

### 9.3 다른 문서 변경 제안 (해당 작업자·A2 검토 — 이 문서는 고치지 않았다. 상태 = 수정 라운드 1에 대상 문서에서 확인)

| # | 대상 | 제안 | 사유 | 상태 |
|---|---|---|---|---|
| AP-TP-1 | ARCHITECTURE §10.1 | `tests/`에 `scenario/`, `ui/`, `fixtures/ci_selftest/`(`.gdignore`), `fixtures/i18n_check/`(`.gdignore`) 추가 / `docs/quality/`에 `defects/`, `playtest/`, `checklists/` | §1.1·§3·§7·§8 | **반영됨**(ARCHITECTURE v0.3 §10.1·§10.2) |
| AP-TP-2 | ARCHITECTURE §4.2 `AppConfig` | `random_seed: int`(presentation 난수 단일 출처) 필드 | DT-4 결정성 | **반영됨**(ARCHITECTURE v0.3 §4.2 `random_seed`) |
| AP-TP-3 | ADR-0002 §2 (A1) | GdUnit4 명령에 `-c` 추가, V6 문구를 "suite별 `<testcase>` 요소 수"로 | B5-T1 실측 | **반영됨**(ADR-0002 개정 이력, ARCHITECTURE v0.3 §2.4) |
| AP-TP-4 | ARCHITECTURE §2.4·layer_rules | CODING_ENGINE AMP-9(편집기 → 인터프리터 참조 금지) 채택 시 LC 견본 1쌍 추가(LC-T16) | REQ-BLOCK-040 | **반영됨**(ARCHITECTURE v0.3 §2.4 R-14·R-15) — 견본 등록은 이 문서 LC-T16·T17(§3.11) |
| AP-TP-5 | ARCHITECTURE §7.3 ResourceManager | `list_scope()`·로드 횟수 카운터(PERFORMANCE_PLAN AP-PP-4와 같음) | LK-T08·T09, PT-01 | **반영됨**(ARCHITECTURE v0.3 §5.9 `list_scope()`·`get_load_counts()`, §7.3) |
| AP-TP-6 | `.gitignore`(Queen) | `build/` 전체 무시 유지, `docs/phase-reports/evidence/`는 커밋 대상 | §4.3 | 부분 반영(`.gitignore`가 `build/**/*` 무시 — `docs/phase-reports/evidence/` 커밋 대상 여부는 Phase 1 첫 게이트 전 Queen 확인) |

### 9.4 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0): 피라미드·실행 모드·결정성 규칙, 원문 §14 23항목 매핑(누락 0)·추가 스위트 13종·REQ-TEST 전체 표, 모듈 테스트 147 전부 채택·우선순위·자동화, 새 케이스 186개(SC·ST·RW·SD·IT 5종·LK·ES·PS·L10N·LC·SELF·PB·SCN), CI C0~C10·W1~W3·판정 V1~V11·L1·T1·M1~M7·S1·R1~R5·산출물·신선도, "있어야 할 테스트" 게이트, Phase 0~8 게이트 판정표(41개 + TEST-026·027·PLAT-007)·판정 불가 처리, 수동 체크리스트·UX 연결·플레이테스트 규칙·자동화 안 하는 목록, 결함·회귀 관리. B5 실측 B5-T1~T6(GdUnit4 fail-fast·XML 구조·orphans·flaky 설정·CLI 옵션·오류 단언 API) | B5 |
| 2026-11-28 | 0.1 | Queen 추가 입력 반영: UI_UX_SPEC 완성본의 UX-A01~A11·해상도 목록을 TEST-026에 합침(§2.3·§7.3·PERFORMANCE_PLAN §9), UX-H01~H14·§11.5 P4/P6 판정 규칙을 게이트 표 PROC-144·163에 연결, MODULE_SYSTEM 완성본(147케이스, K 10개) 기준으로 §2.4 작성 | B5 |
| 2026-11-29 | 0.2 | **수정 라운드 1**(F4, Queen QD-1·2·3·5·6 — R2-001·003·007·011·016·022, R1-009·010, INTEGRATION_LOG §5 역방향 정합): §1.4 제품 대체 구현(`InstantPresenter`·`VirtualClock`·`RawDirModuleSource`) ↔ 테스트 전용 Mock 두 범주, `Instant*` 대역 접두어 삭제, 같은 `class_name` 중복 금지(R-10·LC-T10 견본), 보고 표기 3종 · LC-T16·T17(R-14·R-15) 등록, R-1~R-15 · IT-CE-12 이벤트 이름 확정, IT-CE-13(구름 발판 감지 tick+1 ↔ 다음 이동 일치) · PB-T08·T09 + X14(CPU/GPU 사용량 — PERFORMANCE_PLAN §1.3·PT-06) · §6.1 G-RULE-6(침묵 ≠ 승인)·G-RULE-7(기준 단위 판정) · §6.2 P0 전체 갱신(REQ-PROC-101 추적표 대조, **REQ-PROC-102 = 독립 검토자 9항목 체크리스트·`ARCH_REVIEW.md`·CRITICAL 0 ∧ MAJOR 수정 또는 사용자 수용**, 103~105, STEP 1~4 진행 조건), P2 REQ-PERF-009 행, P3 PT-AB 보고 필수 행, P4·P6 어린이 확인 = 판정 불가(이름 지정 승인으로만 진행), P7 REQ-PERF-017 행·172 원인 구분 · §6.3 행 3개 · §6.4 보고형/달성형 표 · §6.5 상시 프로세스 규칙 확인 방법 · §7.3·§7.4 대리 점검은 어린이 확인을 대신하지 않음 · R1-010 `§17` → 원문 §17 · §9 제안 표 상태 열 · **§3.15 CT-T01~T08 모듈별 콘텐츠 규칙** · ARCHITECTURE v0.4 반영(F6 완료 후 Queen 추가 지시): LC-T18·T19(R-16·R-17), PS-T12(가칭 폐기 REQ-BRAND-002 — R2-011 부분 반영 보강)·PS-T13(제품 이름·HiDPI)·PS-T14(InputMap = ADR-0026, 게임패드 이벤트 0), LG-T01·T02(로그 개인정보 — ADR-0028), §3.16 Phase 1 케이스 ↔ §5.14 매니저 API 표, §1.4 이름 규칙 = R-17(W1 보드 ≤ 8×8 등 — Core 검증기는 R-8로 못 봄, Queen 추가 지시) + X15, RW-T16·IT-SM-08을 데이터의 해금 조건으로(QD-7 — s11 고정 삭제) · 부록 A REQ 추적표(91행) · 계획 ID 수 갱신(CODING_ENGINE 216 → 231 인용, 이 문서 186 → 206, 전체 560 → **595**) | F4 |
| 2026-11-29 | 0.3 | **수정 라운드 2 — AR3-001~005·008·009·010·020·021 회귀**(수정자 G2, Queen `docs/_shared/review/FIX_ROUND_2.md` QD-11~15 — R3 독립 아키텍처 검토 `ARCH_REVIEW.md`): **§3.17 발견 ↔ 테스트 표**(MAJOR 5건 + MINOR 5건, R3-E1~E3 실측 재현 표시). 새 케이스 27개(기존 ID·내용 불변): AR3-001 IT-MR-05(R3-E1 원본을 실제 `/root`·실제 파일로 — MT-180~188 인용) · AR3-002 LC-T20~T25·T27(R3-E3 상대 경로·`uid://` 원본, R-4 전역 허용 목록, R-3 `/root` 접근, AR3-007 App 예외, R-16 접두, R-19) · AR3-003 정적 LC-T26(R-18) · AR3-003 ES-T10~T12(일시정지 메뉴에서 나가기 전환 완료·긴 일시정지·트리 정지 중 셸 처리) · AR3-004 ES-T13·T14·IT-SL-09·10·IT-SM-11(ENDING 진입 시 저장, ENDING 중 나가기·종료·강제 종료 뒤 성공 유지, 시도 ID 멱등) · AR3-005 SD-T25·T26·IT-SL-11·12(쓰기 충돌 사본, 잠금 규칙, 두 번째 인스턴스 거부, 오래된 잠금 회수) · AR3-009 IT-CE-14·15(표현 명목 상한, 화면 누적 ≤ headless) · AR3-021 SELF-13 · AR3-010 SELF-14 · AR3-017 PB-T10(퍼즐 SubViewport 픽셀 상한·갱신 정책 — PERFORMANCE_PLAN §5.10) · AR3-012 SD-T27(원자적 저장 재시도·최종 실패 상태 — ADR-0007 개정). **DT-12**(테스트 프로필 로그 싱크 = 기록 전용, 소비되지 않은 ERROR → 실패 — AR3-021, ADR-0002 개정·ADR-0028). **§4.1 C0b·§4.2 PI**(가져오기 전 텍스트 검사 `pre_import_check.py` — MODULE_SYSTEM §9, AR3-010; 실패 시 중단). §3.16 API 행 3개. 인용 갱신: CODING_ENGINE 231 → **241**(VM-T45·CD-T11·SIM-T52~T54·EC-T35~T39), MODULE_SYSTEM 147 → **158**(G′ MT-180~190 — §2.4 G′ 행·X11). 계획 ID: 이 문서 206 → **233**, 전체 595 → **643**. 게이트 표 연결: REQ-PROC-102(회귀 계획 = 재확인 근거)·103·112·113·115·134·135·145·152·162·164 | G2 |
| 2026-11-29 | 0.4 | **수정 라운드 2-보충 — AR3-101~104 회귀**(수정자 G3, R3 재검증 `ARCH_REVIEW.md` §6): §3.17에 AR3-101(MAJOR)·102·103·104 행. 새 케이스 4개(기존 ID·내용 불변): **LC-T28**(R3-E4 재현 — `.tscn` `ext_resource` uid를 먼저 푼 대상, `uid-mismatch`·`uid-unresolved`) · **LC-T29**(R3-E5 재현 — R-7 모듈 밖 실제 대상, 복사로 겹친 `uid-duplicate`) · **SD-T28**(AR3-103 — NOT_LOADED 쓰기 0, 빈 지문 = 만들기만, `FP_UNCHECKED` 설정 전용) · **PS-T15**(AR3-104 — 엔진 파일 로그 `enable_file_logging`·`.pc` 둘 다 false). **IT-SL-11 기대값 정정**(BoKo 파일·`logs/` 바이트 0, 엔진 캐시 변화는 기록만 — ARCHITECTURE G-16·U-AR-22). 모듈 테스트 MODULE_SYSTEM v0.5 G′ MT-191~194 채택 → **162**(§2.4). 합계: 이 문서 233 → **237**, 계획 ID 643 → **651**. L0·U7·X1·X7·X11 표의 개수 갱신, 게이트 행 PROC-103·113·152 | G3(수정 라운드 2-보충) |
| 2026-11-29 | 0.5 | **좁은 재검증 V1 대응 — AR3-201~205(V1)**(Queen 배정 수정자 G4, `ARCH_REVIEW.md` §7): §3.17에 AR3-201~205 행. 새 케이스 4개(기존 ID 불변): **LC-T30**(AR3-205 — R-10 `hides-native`, `class_name Logger` 위반·`BokoLog`·`EngineErrorCapture` 통과) · **LC-T31**(AR3-201 — 알고리즘 4 엔진 출력·`uid://` 한 조각·상대 path·글자 변형·`target-unknown`, 텍스트 흉내 = 엔진 판정) · **LC-T32**(AR3-203 — Core 자산을 모듈로 복사해 Core 씬이 모듈 파일을 인스턴스, V1-E4) · **SD-T29**(AR3-202 — 스키마 마이그레이션·복구 쓰기 뒤 일반 저장이 PRIMARY에, 다시 실행해도 충돌 0, 다른 인스턴스 쓰기는 여전히 충돌). **PS-T15 판정 정정**(AR3-204 — `get_setting()` → `get_setting_with_override()` + 실행 뒤 `godot.log` 없음) + §3.10 PS 설정 값 판정 규칙(PS-T02·T03·T04·T09·T10·T13도 같은 방식). MODULE_SYSTEM v0.6 인용 갱신(MT-195 → **163케이스**·G′ 16, MT-194 기대값 "정확히 한쪽"). 이름 `Logger` → `BokoLog`(BoKo 클래스 뜻 8곳 — C2의 "Logger와 함께 로드"는 네이티브라 그대로). 합계: 이 문서 **237 → 241**(LC 32·SD 29), 계획 ID 전체 **651 → 656**(MS +1, 이 문서 +4) | G4 |
| 2026-11-29 | 0.6 | **Phase 1 구현 중 정정(Queen)**: §4.1 아직 없는 도구의 도입 Phase 규칙(D-041, P1-A N-15) · PS-T03 GdUnit4 실제 설정 키 `gdunit4/settings/test/flaky_check_enable`(N-09) · LC-T20 통과 예는 R-1 기준임을 명시(N-12 — 정본 내부 모순) — 케이스 수·ID 불변 | Queen |
| 2026-11-29 | 0.7 | **Phase 1 정본 동기화**(병합 코드 대조 — 케이스 수·ID 불변, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md`): **§5.7 새 절 — 뒤 Phase 전제 계획 ID의 변형 실행 규칙 VR-1~5(D-045)** + §6.2 REQ-PROC-113·114 행 연결 · §3.8 IT-LO-08 = 대체 배치는 부분 통과(D-044 D44-4) · §3.9 LK-T10 실측 결과(람다 구독 남음, D44-6)·LK/LG 실제 파일 위치(N-C12·N-D27) · §3.10 UX-A11 선행 구현 `test_font_coverage.gd` 인용(N-C09) · §3.12 SELF-08·10 두 경우 견본·자기 검증 옵션(N-18) · §4 `run_ci.sh` 기본 `--phase 0`(N-14) · §4.1 C2 자기 자신 로드 생략(N-01)·C0b 규칙 데이터 내장 기본값(N-13) · §4.2 V2·V6·V9·V10 판정 세부(N-17) · §5.2 적용 Phase 결정 순서·실행 모드 표기(N-16) | P1-F(Queen 배정) |
| 2026-11-29 | 0.7.1 | **Phase 1 수정 라운드 정본 반영**(병합 코드 대조 — 계획 ID·케이스 수 불변(추출 656 = 문서 합계, R4 pass 확인), 근거 `docs/phase-reports/PHASE1_DOCSYNC.md` §4): **§3.8 IT-LO-08 이름 칸 "(창 모드)"**·판정 상태(F-10 — 계획 ID = 실제 화면 기하 검사, 대체 배치는 보조)·§6.2 REQ-PROC-114 · §3.9 ES-T12 바깥 관찰(B-07) · §3.11 LC-T26·T27 C-4 우회 견본 · §4.2 새 판정 **G1**(게이트 = 커밋된 깨끗한 트리, C-5·Q-FX3-3)·C9 목록·§6.1 G-RULE-2 · §4.3 게이트 증거 = `save_gate_evidence.py`(+ `planned_tests.json`, 큰 산출물은 SHA-256만 — B-11·Q-FX3-2) · §4.5 C8 살아 있는 견본·W1·G1 견본(B-01·B-02) · §5.3 사라진 ID 경고 = C8(B-11) · §5.7 변형 실행 기록 5건(Queen Q-E2·Q-E7, IT-SL-02 배율 판별 B-12) | P1-H(Queen 배정) |
| 2026-11-29 | 0.7.2 | Queen(Phase 2 단계 0): SCN-03·04·05·06 이름 칸에 실제 Phase 표기 `(P3)`·`(P4)`·`(P4)`·`(P6)` — 스위트 구현 Phase(P2)로 잡혀 `--phase 2`가 블록 편집기·W1을 요구하던 계획 오류(게이트 행 REQ-PROC-131·141·143·161과 일치). ID·케이스 수 불변. SCN-01·02 이름 칸에 `(창 모드)` — 모드 칸 "창"만으로는 추출기가 창 모드로 읽지 못함 | Queen |
| 2026-12-05 | 0.7.3 | **Phase 2 정본 동기화**(P2 병합 코드 `56f8472` 대조 — 계획 ID·케이스 수·판정 규칙 불변, 근거 `docs/phase-reports/PHASE2_DOCSYNC.md`): §1 DT-12 ⑤ `push_warning`·엔진 `ERROR:` 줄도 테스트 실패(실측 N-A07·N-C17) · §2 X9 실제 위치 가리킴 · §3.10 PS-T08 현재 구현 범위(N-A12) · §3.13 PB 실제 위치·판별 세부(N-A01·B-04·B-05·B-06·B-07·N-C02) · §3.14 SCN-01·02 실제 위치 · §4.1 C6 명령에 `tests/performance`(Q-FX2-3)·C6 실측 250 s 기록(타임아웃 값은 Queen (나))·W1 P2 suite · §4.2 V6 정적 계수에 `tests/performance` | P2-H(Queen 배정) |
| 2026-12-05 | 0.7.4 | Queen(P2-H Q-3): C6 타임아웃 900 s → **1500 s** — Phase 2 수정 라운드 뒤 실측 약 250 s, 이 문서의 "실측 × 5" 규칙(`tools/ci/ci_pipeline.py`·`run_tests.sh` 같은 커밋) | Queen |
| 2026-12-05 | 0.7.5 | Queen D-053: §7.2에 자동 대리 점검 기록 종류(AUTO-P2-02·03·AUTO-SND) 한 줄 — 사람 점검을 대신하지 않음을 명시(D-052) |
| 2026-12-06 | 0.7.6 | Queen(수정 라운드 2 FX3 병합): §4 C6 — 분석기 파이썬 시험 감싸기(`test_auto_playcheck_python_suite.gd`, F-8)가 C6에서 돎 · C6 타임아웃 1500 → **2100 s**(실측 409 s × 5 — `tools/ci/ci_pipeline.py`·`run_tests.sh` 같은 커밋) | Queen |
| 2026-12-07 | 0.7.7 | **Phase 3 착수 계약**(Queen D-056 — `docs/phase-reports/PHASE3_PLAN.md` 부록 C, 반영 P3-S(Queen 배정)): **C-1** §3.14 SCN-03 이름 칸 `(창 모드)`(SCN-01·02와 같게 — 추출 모드 windowed) · **C-2** §2.2 X10 위치 headless `tests/integration/ui/`·창 UX-A03·A09 `tests/ui/`, 이름 = UI_UX_SPEC §11.2 "이름" 열 · **C-5** §3.1 SC 입력 `AttemptFacts`·SC-T11 기대 = `null` · **C-9** §3.13 PB-T10 편집 중 `high` = 매 프레임 · **C-11** X10 UX-A03 P3·P4 조합 = P4 부분집합 · **C-13** §3.10 PS-T08 = `addons/**`+`assets/**` 전체, THIRD_PARTY 표 행 또는 "자체 제작" 목록(경로 접두어) · **C-14** PB-T07 C6 100회·측정 1,000회·직전 값 `build/perf/` · **C-15** §4.1 P3 C6·W1 타임아웃 = 단계 6 실측 × 5 · **D-047 재결정** §4.1 C4·§4.2 T1 gdlint·gdformat 켜지 않음 유지(P7 경고 전용 재검토). 계획 ID·케이스 수 불변(추출 656 — R4) | P3-S(Queen 배정) |
| 2026-12-07 | 0.7.8 | **Queen D-057**(단계 0 검토 결정, 반영 P3-S(Queen 배정)): §1.4 `RecordingRig extends FakeRig`(CR-16), P3 대역(ProgramBuilder·BoardFixtures·RecordingPresenter·ScriptedWorld) API 정본 = CODING_ENGINE v0.4.1 §13.0(CR-12~15). 계획 ID·케이스 수 불변 | P3-S(Queen 배정) |
| 2026-12-08 | 0.7.9 | **Queen D-064·D-065·D-066 — Phase 3 단계 6b**(반영 P3-K(Queen 배정), 항목별 처리 `docs/phase-reports/PHASE3_NOTES_K.md`): §4.1 C6 타임아웃 2100 → **2400 s**(CR-M5·C-15 — `tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`·`tools/ci/run_tests.sh` 기본값과 같은 커밋, W1 1200 s는 잠금 풀린 화면 실측 뒤) · C6 행 분석기 파이썬 시험 수 24(D-REQ5) · §3.11 LC-T16에 R-14 ② 편집기·HUD의 `get_world` 금지 견본 한 쌍(같은 ID — C6-7, P3-L 변경 요청 2) · §3.4 IT-CE 프레임 진행 = `simulate_frames` 또는 같은 Tween·tick을 `FakeClock` + `custom_step`으로(CR-G3) · §3.13 PB-T07 = BENCH-07 방법 v2(tick 루프만 + 최악 보드 forever — VM-P5, 직전 값 비교는 같은 방법끼리) · PB-T10 움직임 줄이기 분기(SV-2 ② — P3-N CR-N3) · 부록 REQ-PROC-123 UX-A10 = BoardFrame·실측 칸 기준(P3-N CR-N2). 계획 ID·케이스 수 불변(추출 656 — 전·후 비교) | P3-K |
| 2026-12-08 | 0.7.10 | **Phase 4 착수 계약**(Queen D-074 — `docs/phase-reports/PHASE4_PLAN.md` 부록 B-2·C E-1·E-5·E-13, 반영 P4-S(Queen 배정) — 계획 ID·케이스 수 불변(추출 656·R4 pass), 이름·문구·Phase 표기만): **E-1** §3.2 RW-T14 이름 칸 "조건부" 삭제(필수 유지 — 문서 정리, 축소 아님) · RW-T08 = 채택(D-073) · §9.1 U-TP-11 해소 · **E-5** §3.15 CT-T03 = OD-18 결정 44개(D-072) · CT-T04 도입 스테이지 목록 = 월드 표 "종류"·"개념 · 새 블록" 열 · **CT-T07 이름 `test_next_world_unlock_not_single_gate` → `test_next_world_unlock_matches_table`**, 규칙 = 표 `unlock_rule`과 같음 · 도전 스테이지 참조 0(GAME_DESIGN §7.1 s10 단일 해금과 맞춤) · **E-13** §5 머리 MODULE_SYSTEM §12.3 162 → 163개 · IT-SL-02(§3.7·§5.7) 입력 마커 `NpcPip` → W1 NPC 마커 `NpcLumi` · **부록 B-2** §5.7 P4 변형 실행 표(MT-002·006·007·150 · RW-T16 · IT-SM-08 · IT-MR-02·03 · LK-T04 · SCN-04 · CT-T07·T08 — 원형 P5) | P4-S(Queen 배정) |
| 2026-12-08 | 0.7.11 | Queen D-075 Q-S6(반영 P4-S): §6.2 REQ-PROC-144 ② 줄에 "UX-H14 = P4 해당 없음(보호자 공간 화면 P6 — Q-P4-4)"(UI_UX_SPEC §11.1 UX-H14와 같게). 계획 ID·케이스 수 불변 | P4-S(Queen 배정) |
| 2026-12-08 | 0.7.12 | Queen D-074 E-6(반영 P4-M — 계획 ID·합계·판정기 V6·R3 불변): §2.2 X2·§4.2 S1 = `test_reference_solutions.gd`가 스테이지마다 `SOLVE_CASE <stage_id> PASS\|FAIL` 표식 줄, C7 `check_solvability.py`가 C6 로그에서 센다(+ `--selftest`). MODULE_SYSTEM v0.7.5 §3.7과 같은 커밋 | P4-M |
| 2026-12-09 | 0.7.13 | **Phase 4 단계 6 정본 동기화**(Queen D-086 · D-076 Q-S8 · D-078 Q-T1·CR-T2 · D-084 Q-G3 · D-085 CR-I1-1, 반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`, **계획 ID·케이스 수·판정 기준 불변**(추출 656·R4 pass)): §4.1 **C6 타임아웃 2400 → 5000 s**(P4-I2 실측 981.4·975.2·972.1 s 최대 × 5 = 4,907 — `tools/ci/ci_pipeline.py`·`run_tests.sh`는 P4-FT가 같은 값) · W1 1200 s 그대로 + "게이트 전 풀린 화면 실측 뒤 개정" · 옛 "전체 상한 45분" → **실측 합 기준** 문장(단계 타임아웃 합이 상한, 보고서에 실측 합·단계별 소요) · §4.2 **`PENDING` 표식 줄 = FAIL**(RA-04 — 판정기 검사·자기 시험 견본은 P4-FT) · §1.4 (가) 시험 도우미 사본 `raw_dir_module_source.gd` 기록(Q-S8 — 합치기는 단계 6 `tests/support` 소유자) · §3.5 기준 견본 하나 = `manifest_cases/sky_garden_min` · 표 구동기 자리(Q-T1·CR-T2) · §3.6 IT-MR-05 견본 `p4_exec/exec_world`(Q-G3) · §3.9 LK-T02 측정 전 예열 기록(CR-I1-1 — 제품 고침 뒤 지움) · §3.14 SCN-04 진행 방법·`SystemClock` 기록(P4-I2 N-I2-03·N-I2-04) | P4-FD(Queen 배정) |
| 2026-12-09 | 0.7.14 | **Phase 4 단계 6 마지막 정본 문구**(Queen D-088, 반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md` 7절, **계획 ID·케이스 수 불변**(추출 656·R4 pass)): §4.2 **V12 행**(C6·W1 로그 `PENDING` 줄 = FAIL, 모든 Phase — CR-FT-2, v0.7.13 이름 없던 검사) · §4.1 C0b 새 위반 `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK` + 예외 `modules/.gitkeep`·`.DS_Store` 파일 하나(CR-FS3 · Q-FS1) · §7.2 **AUTO-P4-01** 행(검출기 ①~⑥, ⑥ mismatch — CR-FT-6 · RB-13) · §1.4 시험 도우미 = 도구 래퍼로 합침(Q-S8 끝) · §3.9 LK-T02 제품 고침 들어감(예열 지우기 = P4-FT 후속) | P4-FD(Queen 배정) |
| 2026-12-11 | 0.7.15 | Queen D-090: §4.1 W1 타임아웃 1200 → **2800 s**(풀린 화면 P4 창 suite 실측 554 s × 5 — `tools/ci/ci_pipeline.py` `TIMEOUTS["W1"]` 같은 커밋). 계획 ID·판정 기준 불변 | Queen |
| 2026-12-11 | 0.7.16 | Queen D-091: §4.1 W1 타임아웃 2800 → **2900 s**(3표본 554 · 560.2(게이트) · 556 s, 최대 × 5 = 2,801 — `ci_pipeline.py` 같은 커밋). 게이트 판정 무관(게이트 W1 560.2 s < 2800) | Queen |
| 2026-12-11 | 0.7.17 | **Phase 5 착수 계약**(Queen D-094·D-095 — `docs/phase-reports/PHASE5_PLAN.md` "단계 0 — 계약 목록" 5·7·8·9, 반영 P5-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`): **새 계획 ID MT-165**(MODULE_SYSTEM v0.7.10 — JSON Schema 내보내기, OD-27 (c) · E-16) → 모듈 테스트 163 → **164** · 계획 ID 전체 656 → **657**(§3.0·§2.4·§0.2·§5 문구 · R4 합계), `--phase 5` 필수 652 → **653** · §2.2 X11 M = MT-160~165·170·171(P5) 표기(E-18) · §2.4 M 행 MT-170 = 비교기 시험(E-6)·MT-171 G-1′ 갈래 · "Core 무수정" 판정에 **G-1′**·동결 규칙 · §3.15 CT-T01 = 짧은 변 3 이상(Q-P5-10) + **다음 월드 행 정책**(E-9 · Q-P5-12) · §5.7 **견본 ID 분리**(제안 `sample_w2` · 실제 모듈이 있으면 견본 루트를 뺀다 — Q-P5-11 · E-2) · §6.2 REQ-PROC-152·153·154 문구. 판정 기준 불변(시험 준비·CI 연결은 P5-T) | P5-S(Queen 배정) |
| 2026-12-12 | 0.7.18 | **P5-T 단계 1a — G-1·G-3 CI 연결**(Queen 지시 — §2.4 "판정 행·CI 단계는 P5 시험 준비 작업자", 근거 `docs/phase-reports/PHASE5_NOTES_T.md`): §4.1 단계 표 **CU**(`--phase ≥ 5` — `check_core_untouched.sh --list tools/ci/check_core_untouched.json`, 300 s) · **PR**(`--rehearsal` — `tools/ci/plug_rehearsal.py run`, 6000 s — 첫 실측 1,192 s) · §4.2 판정 **CU1**·**PR1**(DUE_PHASE 5, 그 전 Phase에서 단계·요청이 없으면 검사 없음 — 기존 판정 불변, `judge_ci.py --selftest` 51건 불일치 0) · §4.5 자기 검증 견본 7 · 게이트 명령 `run_windowed_gate.sh --phase 5`. 계획 ID·합계 657·판정 기준 V·M·S·R·G1 불변 | P5-T(Queen 배정) |
| 2026-12-12 | 0.7.19 | **Phase 5 단계 1.5**(Queen D-098 — 반영 P5-I0, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`): §3.15 CT-T05 "새 블록"에서 숫자 칩(`counts_as_block = false`)을 뺀다 — GAME_DESIGN §5.1 원칙 1(`value_number`는 새 블록으로 세지 않는다)과 시험을 맞춤(CR-C4-2, W4 s05가 "새 블록 3개"로 잘못 잡히던 것). 판정 기준(1개 · 2개면 사유 · 3개 이상 0) 그대로. 계획 ID·합계 657 불변 | P5-I0 |
| 2026-12-12 | 0.7.20 | **Phase 5 단계 3 — 원형 재실행 · 4월드 시험**(Queen 브리프 `PHASE5_STEP3_BRIEF.md` §2 — 반영 P5-I, 반영표 `docs/phase-reports/PHASE5_NOTES_I.md`): §3.15 CT-T07 행에 P5 원형(실제 W1~W4 world.json · 견본 대체 루트 삭제 · 표 행끼리 사슬 일치) — 표 `tests/module/content_rules.json` W2~W4 행 · `release_worlds` 4(§3.15 정책 ③·④) · §5.7 Phase 4 변형 표 아래 "P5 원형 재실행" 문단(같은 함수 원형 입력 · MT-007 엄격 판정 보조 · 숨은 P5 몫) · **§3.14 새 ID SCN-07** `test_w2_w4_full_autoplay`(P5 — headless, 창 짝 없음 — Queen Q-I-1) → §3.0 SCN 6 → 7 · 합계 241 → **242** · 계획 ID 전체 657 → **658** · `--phase 5` 필수 653 → **654**(P5 8 → 9). 판정 기준 불변 | P5-I |
| 2026-12-12 | 0.7.21 | **Phase 5 단계 6 — 시험 판별력 · G-1 도구**(Queen D-103 ⑥ · 브리프 `PHASE5_STEP6_BRIEF.md` §3 — 반영 P5-I2, 반영표 `docs/phase-reports/PHASE5_NOTES_I2.md`): §2.4 M 행 MT-171에 RA-04 갈래(같은 함수 — 새 ID 아님: `--merge` 두 점 · `--list` first-parent) · §3.14 SCN-07 그린 값에 시작 때 골라진 카드 별(시작 저장에서 셈 — RB-03). 판별력 시험 더함(계획 ID 없는 기존 suite·새 파일 — RB-03 월드맵 일부 진행 카드·이름표 · RB-04 끝 화면 섬 2 / 4 · RB-05 함께 풀기 지나침 → 🤝 칩 · 유령 화면 상한 ⌊par/2⌋ · 연결 표시 그리기). **계획 ID 658 · `--phase 5` 필수 654 불변**. 판정 기준 불변 | P5-I2(Queen 배정) |
| 2026-12-13 | 0.7.22 | **Phase 5 단계 4 — CI 시간 한도 3표본**(Queen D-106 — 측정 P5-M, 근거 `docs/phase-reports/PHASE5_NOTES_M.md` 7절): §4.1 한도 = 조용한 기계 3표본(run `20261212T091933Z-d20efe9-533u` · `20261212T135529Z-6e20977-95dz` · `20261212T151502Z-3a34ad9-twz8`, testcase 1,650~1,656) 최대 × 5 — **C6 5000 → 9900 s** · **W1 2900 → 3000 s** · **PR 6000 → 11000 s**(안쪽 한도 합 10,920 ≤ PR) · W2 1500 그대로(표본 1개). `run_tests.sh` 기본값과 `plug_rehearsal.py` 안쪽 `tests` 한도도 9900(Queen). 줄인 한도 없음 | P5-M · Queen |
| 2026-12-13 | 0.7.23 | **Phase 6 착수 계약**(Queen D-111·D-112 — `docs/phase-reports/PHASE6_PLAN.md` 단계 0 목록 12·13, 반영 P6-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`): **새 계획 ID 6**(이름 칸 `(P6)`) — §3.2 RW-T19 업적 한 번·알림(REQ-PROG-010) · RW-T20 꾸미기 사기·입기 규칙(REQ-PROG-008 · SAFE-904) · §3.7 IT-SL-13 입은 꾸미기가 탐험·퍼즐 둘 다(REQ-PROG-008 · SAVE-007) · IT-SL-14 바람방울 줍기 → 저장 → 업적(REQ-PROG-009·010) · §3.8 IT-LO-09 읽어 주기 시험 대역 포트(REQ-UI-809) · §3.9 ES-T15 쉬어 가기 실행 중 미룸(REQ-SAFE-803) → §3.0 이 문서 242 → **248** · 전체 658 → **664** · `--phase 5` 필수 654 그대로(새 ID는 P6). 추출기 자기 시험 줄(`tests/unit/tools/test_ci_selftest.gd`)의 합계 658 → 664. **§8.4 결함 기록부 `docs/quality/defects/INDEX.md` 처음 만듦**(BUG-0001~0063 — 심각도 모두 추정 · 163 ③ 사람 몫 미정) | P6-S |
| 2026-12-13 | 0.7.24 | **Phase 6 단계 1.5 정본 동기화**(Queen D-114 Q-T-2 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절 11, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`, 구현 P6-T N-T-04): §4.1 끝 "창 모드 게이트 한 번 실행" 한 줄 — 확인 차례 화면 잠금(3) → 주 모니터 논리 크기 ≥ 2560×1440(5 — `display_too_small`·`display_unknown`, 배율 2 Retina 막음) → 깨끗한 트리(4) · `--preflight`(확인만, 종료 0) · 시험용 `BOKO_DISPLAY_PROFILE_JSON`. **계획 ID·표 행 불변 — 전체 664 그대로** | P6-ID |
| 2026-12-14 | 0.7.25 | **Phase 6 단계 6 정본 동기화 2**(Queen D-116 · D-119 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절 2, 반영 P6-ID2(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`): §3.7 IT-SL-13 = 제품 리그를 그대로 잼(시험이 입히기를 대신 부르던 꼴 없앰) · 견본 저장 시작 코인 = 견본 + 부팅 업적 보상(CR-I0-11 · CR-PR-3) · §3.2 RW-T19 ④ 업적 목표 수 셈 = 내놓는 네 섬만(끼운 예제 월드는 셈 밖 — G-3 리허설과 맞음, CR-I0-14) · 업적이 세는 범위(설치된 모든 월드 — RA-08)와 구별 · RW-T19 · §3.14 SCN-06 업적 알림 자리(BUG-0082 — 0.3.1) · §3.9 ES-T15 ③ 스택 밖 겹창도(BUG-0076 — 0.3.1) · §3.10 PS-T08 모듈 폴더 자산도(BUG-0087 — 0.3.1). **계획 ID·표 행 불변 — 전체 664 그대로**. 결함 BUG-0075~0087은 상태 `분석됨`이라 R5 통과 시험 요구 없음(수정 뒤 `## @test-id BUG-NNNN`) | P6-ID2 |
| 2026-12-18 | 0.7.26 | **Phase 6 단계 6 통합 정본 줄**(Queen D-120 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 5, 반영 P6-I1(Queen 배정) — F2 메모 5절 요청, F3 R-F3-2 · Q-F3-1, ID2 메모 5절 "I1 확인 요청" 7 · 8): §3.3 SD-T08 `stats.<키>` = 선택 키 — 그 키만 버리고 경고(BUG-0085) · §3.10 PS-T08 구현 = C4 대장 몫 · 모듈 대장 `modules/<id>/third_party.md` · §3.13 PB-T02 끝 표식 줄 꼬리 · §6.5 · 부록 A REQ-PROC-903 줄. RW-T19 · SCN-06 · ES-T15 · PS-T08의 "0.3.1" 꼬리는 병합된 코드와 같아 그대로. 단계 6 작업자(F1 · F2 · F3)는 계획 ID를 더하지 않았다 — **계획 ID·표 행 불변, 전체 664 그대로**. 결함 BUG-0070~0087(0064 제외)은 이제 `수정됨` — R5가 결함마다 `## @test-id BUG-NNNN` 통과 시험 하나를 요구 | P6-I1 |
| 2026-12-19 | 0.7.27 | **Phase 6 단계 4 — CI 시간 한도 3표본**(Queen D-122 — 측정 P6-M, 근거 `docs/phase-reports/PHASE6_NOTES_M.md` 7절): §4.1 한도 = headless 3표본(run `20261218T111417Z-faac11c-zwle` · `20261218T180657Z-050105e-x1cj` · `20261218T195008Z-ef726d2-4hn4`, testcase 1,880) 최대 × 5 — **C6 9900 → 15000 s**(2,995.8 s × 5) · **PR 11000 → 16100 s**(안쪽 한도 합 16,020) · SCN-06 `test_full_game_autoplay` 1,500 → **2,200 s**(427.1 s × 5) · **W1 3000 → 3400 s**(단계 끝 창 게이트 665.1 s × 5 — 표본 1개) · W2 1500 그대로(200.0 s). 같은 값: `tools/ci/ci_pipeline.py` `TIMEOUTS` · `tools/ci/run_tests.sh` 기본 `TIMEOUT` · `tools/ci/plug_rehearsal.py` 안쪽 `tests`. 계획 ID · 판정 기준 불변 | Queen |
| 2026-12-19 | 0.7.28 | **Phase 7 착수 — W1 시간 한도**(Queen D-124 · D-126): Phase 6 게이트 run `20261219T064745Z-f4182ea-yarq` W1 684.4 s = 창 게이트 둘째 표본 → 최대 × 5 = 3,422 > 3,400 → **W1 3400 → 3500 s**(`tools/ci/ci_pipeline.py` `TIMEOUTS`). 같은 run의 PR 안쪽 시험 3,264.9 s(한 시험 `test_puzzle_board_not_covered` 701.8 s 이상치)는 Phase 7 첫 CI 표본들로 C6 · PR 한도와 함께 다시 본다. 계획 ID · 판정 기준 불변 | Queen |
| 2026-12-19 | 0.7.29 | **Phase 7 착수 계약**(Queen D-127 · D-128 — `docs/phase-reports/PHASE7_PLAN.md` 단계 0 계약 목록 2, 반영 P7-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE7_NOTES_S.md`): §3.9 **새 계획 ID LK-T11** `test_long_transition_cycles_return_to_baseline`(허브 ↔ 퍼즐 · 월드 전환 8바퀴 뒤 L-1 · L-2 · L-3 · L-6 headless 정확 판정, 파일 `tests/integration/scene/test_long_cycle_leaks.gd` — 단계 1 P7-L, Q-PA7-3) → 이 문서 248 → **249** · 전체 664 → **665** · `--phase 7` 필수 = **664**(§3.0) — `tests/unit/tools/test_ci_selftest.gd` 기대 `total=665`를 같은 커밋에서(R4) · §3.16 API 표 LK-T11 · §5.6 **E 게이트 최소판**(파일 · 필수 칸 존재만 — P7-T) · **창 시험 BUG 태그**(`tests/ui/` → R3 · R5를 `gdunit_wnd`에서 — P7-T, Q-PA7-4) · §6.2 171 **SCN-06 3회 꼴**(같은 커밋 · 새 프로세스 3번 · 저장 루트 매번 새로 · 기록 `docs/release/perf/`) · PT-05 = CI 밖(Q-PA7-2) · 172 **일반 PC 행 = 계획된 판정 불가**(D-128 — 이름 지정 승인 필요) · 173 LK-T11 · PERF-017 RD-LOW만 · **REQ-TEST-026 계약**(UX-A08 논리 화면 중복 제거 + 15해상도 · UX-A03 15해상도 + 전체 화면 두 크기 · IT-LO-06 · 08 화면 표까지 — P7-R, 범위 축소 없음, Q-PA7-5 · Q-PA7-8) · TEST-027 · PLAT-007(RD-FLOOR 없음) · §6.3 · §6.4 D-128 행. 판정 규칙 · 다른 계획 ID 불변 | P7-S |
| 2026-12-19 | 0.7.30 | **Phase 7 단계 1 정본 줄**(Queen — P7-T C-T-1 · C-T-2 · C-T-5 · P7-L 변경 요청 6, **계획 ID · 합계 665 불변**): §5.6 E 게이트 표식 줄 · JSON 칸 · P7 항목 · 칸 찾기 규칙 · 견본 · 창 시험 BUG 태그 읽는 법 / §4.1 창 게이트 확인 차례 ⓪ 다른 Godot · CI 프로세스(종료 6 `other_godot` · `others_unknown`) · `--preflight` 네 확인 / §3.9 LK-T11 실측 87 s × 5 < 600000 ms 그대로 · 저장 준비(N-L06) | Queen |
| 2026-12-20 | 0.7.31 | **E 게이트 PT02 항목**(D-139 · D-143 — 배정 P7-J2, 메모 `docs/phase-reports/PHASE7_NOTES_J2.md`, **계획 ID · 합계 665 불변**): §5.6 P7 항목에 `PT02`(`pt02.json` · `boko.pt02_verdict` · 경로에 `_P7` — 다른 PT 항목과 같은 꼴, 있는지 · format만) · 173 행에 `PT02` · 견본 `ev_p7_complete` `pt02.json` | P7-J2(Queen 배정) |
| 2026-12-21 | 0.7.32 | **D-149 · D-154로 하지 않기로 한 약속 표시**(D-155 — 배정 P7-P, 메모 `docs/phase-reports/PHASE7_NOTES_P.md`, 반박 검토 R-α M4, **계획 ID · 합계 665 · 판정 기준 불변**): §6.2 REQ-PROC-173 · REQ-TEST-027 · REQ-PLAT-007 행, §6.3 머리 · REQ-PLAT-007 · REQ-PROC-171·173 행, §6.4 REQ-PROC-171·173 행의 RD-LOW 2차 세션 · Windows `soak` · `compat`에 "D-149/D-154로 하지 않음 — 영향"을 더함(문장은 지우지 않음). 측정 보고서 = `docs/release/perf/2026-12-20_RD-LOW-01_P7_r1.md`(한 세션 · 근사 D-148) | P7-P(Queen 배정) |
| 2026-12-21 | 0.7.33 | **P7-T2 변경 요청 반영**(Queen D-157 · 사용자 D-158 — 배정 P7-P, 메모 `docs/phase-reports/PHASE7_NOTES_P.md` 10절 · 근거 `docs/phase-reports/PHASE7_NOTES_T2.md` 6절 1, **계획 ID · 합계 665 · 판정 기준 불변**): §4.1 창 게이트 확인 ② 모니터 = 하나 · 선언한 게이트 모니터 크기와 정확히 같음(기본 2560×1440) · 아니면 `WAITING reason=monitor`(종료 5) · `monitor_changed` 경고 · **게이트 모니터 = 단일 1920×1080(사용자 D-158)** · UX-A03 세 창 건너뜀(이유 기록 — headless UX-A08이 덮음) · C4 행에 `C4_paths`(`check_path_length.py` — 경고 검사) · C9 행 PL1 · §4.2 PL1 행(경고 · 230자 · v1.1 결과 파일 이름 줄인 뒤 fail — Q-T2-2) · §5.6 `PT02` 칸 = `format` + `overall.verdict`(Q-P-3 — 검사 구현 P7-T2) |
| 2026-12-21 | 0.7.34 | **W2 건너뜀(창 조건)**(Queen D-160 — 사용자 D-158 게이트 모니터 1920×1080의 W2 몫, 반영 P7-T2(Queen 배정) — 메모 `docs/phase-reports/PHASE7_NOTES_T2.md` 9.5절, **계획 ID · 합계 665 불변**): §4.1 W2 행 — 쓸 수 있는 화면에 안 들어가 창이 줄어든 해상도 = 건너뜀(`W2_SKIP` 줄 · `W2_RESULT: PASS_WITH_SKIPS … skipped=` · 판정 W2 warn — 통과로 세지 않음), 들어가는 해상도는 그대로 판정 · 모두 건너뛰면 FAIL · 화면을 모르면 예전 그대로 / 창 게이트 줄 — W2 건너뜀 요약 줄 · 게이트 명령 `--monitor 1920x1080`. 도구 `tools/development/ui_w2.sh`(`--screen` · NSScreen visibleFrame) · `ui_baseline.gd` · `tools/ci/judge_ci.py` W2 · `run_windowed_gate.sh` 요약 | P7-T2 |
| 2026-12-22 | 0.7.35 | **Phase 8 단계 0 정본 계약**(사용자 D-165 · D-167 · Queen D-166 — 배정 P8-S, 메모 `docs/phase-reports/PHASE8_NOTES_S.md`, **계획 ID · 합계 665 불변** · 새 계획 ID 없음 — 결정 14): §6.2 REQ-PROC-181~184 판정 기준(181 = 맥 한 대 포장 도구 ①~⑧ — 종료 0 · 허용 목록 없는 `ERROR` 0 · `file` · `.dmg`는 `hdiutil verify` + Mach-O universal · SHA-256 · 모듈 FULL · PCK 모듈 바이트 = 커밋 · 결정적 묶기 · 같은 커밋 차례 / 182 · 183 = macOS 자동 스모크(`override.cfg` 하네스 — 제품 표식 없음) + AUTO-P8-01 · 02 대리 기록(통과로 세지 않음) · 사람 몫 대기(D-167 U-P8-4) · Windows 판정 불가(D-165 ①) · Linux 판정 불가 · 연기(D-040 · D-165 ②) / 184 = 릴리스 노트 · 설치 가이드 ko/en · 단계 4 반박 검토 · 리허설 대기(D-165 ③)) · §6.3 머리 P8 줄 · 171·173 · 182·183 · macOS 사람 몫(새 행) · SD-T24 · TEST-026 · 184 리허설 · GPU 시간 · PLAT-007 행에 v0.7.35 덧붙임(문장은 지우지 않음) · §6.4 P8 행 · §5.6 Phase 8 최소판(`EVIDENCE_SPEC[8]` 항목 · 행 · 기록 자리 · 커밋 대조 — P7 `SCN06-3RUN` 포함(D-163 ⑤) · 판정 불가 기록 `basis` · `counts.undecidable`) · §7.1 판정 불가 기록 양식 · §7.2 MAN-P8 기록 이름 · SMOKE · AUTO-P8-01 · 02 행 · §3.3 SD-T24 문구(돌린 OS 몫만 판정 · OS 표식 줄 — 이름 `test_platform_rename_semantics` 그대로) · §4 `run_ci.ps1` 지금 안 만듦 · §4.1 P8 게이트 명령 · P8 첫 CI 변경 시간 한도 표(W1 6,000 s · UX-A03 3,300 s 정해짐 — 나머지 넷은 P8-T 실측 × 5 · Queen 확인, 단계 표 칸은 P8-T 병합 커밋에서) | P8-S(Queen 배정) |
| 2026-12-22 | 0.7.36 | **P8 증거 검사 · 시간 한도**(Queen D-171 · D-172 · D-173, 구현 P8-T `e5d3a2b2` — 메모 `docs/phase-reports/PHASE8_NOTES_T.md` 10절 글 그대로, 계획 ID · 합계 665 불변): §5.6 게이트 커밋은 PASS · 깨끗한 트리 · 그 Phase · 창 실행인 run만 정함 · 커밋과 run_id는 그 칸에서만 읽음 · 판정 불가라 적은 실제 이름 기록은 받지 않음 · 결과 꼬리 `outcome=` · 릴리스 노트 해시 = manifest 값 · manifest의 실패 값이면 `outcome=FAIL` · 견본 이름. §4.1 한도: W1 6,000 · C6 · `run_tests.sh` · PR 안쪽 17,000 · PR 단계 18,100 · UX-A03 3,300 · SCN-07 2,900 · IT-SL-08 810(안쪽 750) |
| 2026-12-22 | 0.7.37 | **REQ-PROC-181 ⑦ 반복 묶기 기준**(Queen D-175 — P8-P 실측, 메모 `docs/phase-reports/PHASE8_NOTES_P.md` 6절): zip · tar.gz = 같은 해시, `.dmg` = 안의 목록 · 권한 · 바이트 같음, 새 복제본과의 바이트 같음은 요구하지 않음. 계획 ID · 합계 665 불변 |
| 2026-12-22 | 0.7.38 | **시간 한도 다시 정함 · 출시 섬만 세는 규칙**(Queen D-182 — Phase 8 게이트 1회차 FAIL): §4.1 C6 · PR 행 · W1 · UX-A03 한도, 출시 섬 목록, 리허설을 게이트 전에 한 번. 계획 ID · 합계 665 불변 |
| 2026-12-23 | 0.7.39 | **AUTO-P8-02가 요구하는 범위를 글로 적음**(Queen D-183): §6.2 183 행 · §7.2 — 출시 앱으로 네 섬 44스테이지를 처음부터 끝까지. 도구는 D-180부터 그렇게 돌았고 글만 빠져 있었다. 계획 ID · 합계 665 불변 |
| 2026-12-23 | 0.7.40 | **AUTO-P8-01에 ⑤ 오류 줄을 더함**(Queen D-184 — BUG-0141 · 0142): §7.2 — 도구가 표준 출력의 종료 줄을 세지 않고 "오류 0"으로 적던 것을 막고, 이름과 개수가 똑같은 알려진 결함만 따로 센다. 계획 ID · 합계 665 불변 |
| 2026-12-26 | 0.7.41 | §4.1 창 게이트 확인 ②에 `--displays N`(모니터 여럿을 미리 선언 · 끝난 뒤 구성과 창 자리를 봄 — 아니면 종료 7). **계획 ID · 합계 665 · 판정 기준 불변** · Queen D-204 | Queen |
| 2026-12-26 | 0.7.42 | §4.1 창 게이트 확인에 시험 이름표(`--tags` — 시작할 때 1초, 어긋나면 종료 8) · §6.2 REQ-PROC-181 ⑧에 새 버전 목록 서명. **계획 ID · 합계 665 · 판정 기준 불변** · Queen D-206 · D-209 | Queen |
| 2026-12-26 | 0.7.43 | §4.1 창 게이트 종료 7 뒤의 길 — 창 단계만 다시 재기(`rerun_gate_windows.py`). · §5.6 같은 날 두 번째 판의 기록 이름(`_2`). **계획 ID · 합계 665 · 판정 기준 불변** · Queen D-210 | Queen |

---

## 부록 A. REQ 추적표 (수정 라운드 1, Queen QD-5)

PRD에서 담당 열에 TEST_PLAN(TP)이 있는 **Must REQ 전부**(91개 — 근거 `docs/_shared/review/r2/out/req_coverage.json`, 2026-11-28 생성분). 넓은 범위 인용(`REQ-PROC-101~184` 등) 대신 ID를 하나씩 적어 REQ-PROC-101 ③ 대조가 개별 인용으로 잡히게 한다. 담당 열에 PP만 있는 성능 REQ는 PERFORMANCE_PLAN 부록 A.

| REQ | 제목(PRD) | 다루는 절(이 문서) |
|---|---|---|
| REQ-MOD-911 | JSON 어휘 검사 단계 | §2.4 H(MT-100~109) · §6.2 REQ-PROC-181 |
| REQ-PLAT-902 | 실기기 없는 판정의 처리 | §6.3 · §6.5 |
| REQ-TEST-001 | Unit Test 「Program Model」 | §2.1 U1 · §2.3 |
| REQ-TEST-002 | Unit Test 「Program Validator」 | §2.1 U2 · §2.3 |
| REQ-TEST-003 | Unit Test 「Interpreter」 | §2.1 U3 · §2.3 |
| REQ-TEST-004 | Unit Test 「Command Dispatcher」 | §2.1 U4 · §2.3 · §3.4 IT-CE-13(구름 발판 연결) |
| REQ-TEST-005 | Unit Test 「Stage Completion」 | §2.1 U5 · §3.1 |
| REQ-TEST-006 | Unit Test 「Reward Calculation」 | §2.1 U6 · §3.2 |
| REQ-TEST-007 | Unit Test 「Save Data」 | §2.1 U7 · §3.3 |
| REQ-TEST-008 | Integration Test 「Coding Engine과 Character Controller 연동」 | §2.1 I1 · §3.4 |
| REQ-TEST-009 | Integration Test 「Stage와 Mission 연동」 | §2.1 I2 · §3.5 |
| REQ-TEST-010 | Integration Test 「Module Registry 연동」 | §2.1 I3 · §3.6 |
| REQ-TEST-011 | Integration Test 「Save/Load 연동」 | §2.1 I4 · §3.7 |
| REQ-TEST-012 | Integration Test 「Localization 연동」 | §2.1 I5 · §3.8 |
| REQ-TEST-013 | Module Test 「정상 모듈 로딩」 | §2.1 M1 · §2.4 A |
| REQ-TEST-014 | Module Test 「잘못된 Manifest」 | §2.1 M2 · §2.4 B |
| REQ-TEST-015 | Module Test 「누락된 리소스」 | §2.1 M3 · §2.4 C |
| REQ-TEST-016 | Module Test 「중복 ID」 | §2.1 M4 · §2.4 D |
| REQ-TEST-017 | Module Test 「버전 불일치」 | §2.1 M5 · §2.4 E |
| REQ-TEST-018 | Module Test 「의존성 오류」 | §2.1 M6 · §2.4 F |
| REQ-TEST-019 | Performance Test 「월드 로딩」 | §2.1 P1 · §2.3 (PERFORMANCE_PLAN §8 PT-01) |
| REQ-TEST-020 | Performance Test 「스테이지 전환」 | §2.1 P2 · §2.3 (PERFORMANCE_PLAN §8 PT-02) |
| REQ-TEST-021 | Performance Test 「메모리 사용량」 | §2.1 P3 · §2.3 (PERFORMANCE_PLAN §8 PT-03) |
| REQ-TEST-022 | Performance Test 「프레임 레이트」 | §2.1 P4 · §2.3 (PERFORMANCE_PLAN §8 PT-04) |
| REQ-TEST-023 | Performance Test 「장시간 실행」(Phase 7 목표 「장시간 실행 테스트」) | §2.1 P5 · §2.3 (PERFORMANCE_PLAN §8 PT-05) |
| REQ-TEST-024 | 자동화 | §2.3 · §4 · §7.5 |
| REQ-TEST-026 | 「다양한 해상도 테스트」 | §2.3 · §6.2(P7 목표) · §7.3 |
| REQ-TEST-027 | 「저사양 환경 테스트」 | §2.3 · §6.2(P7 목표) · §6.3 |
| REQ-TEST-901 | 테스트 프레임워크 | §2.3 · §3.12 · §4.5 |
| REQ-TEST-902 | 전 스테이지 자동 검증 | §2.2 X2 · §2.3 · §4.1 C7 · §4.2 S1 |
| REQ-PROC-001 | 단계별 개발 | §6.5 |
| REQ-PROC-002 | Phase 결과 제출 | §6.1 · §6.5 |
| REQ-PROC-003 | 게이트 통과 후 이동 | §6.1 G-RULE-1 · §6.5 |
| REQ-PROC-004 | 테스트 실패 시 진행 금지 | §6.1 G-RULE-2 · §6.5 |
| REQ-PROC-015 | 테스트 계획 | §2.3 · §6.2 REQ-PROC-105 |
| REQ-PROC-016 | 작업 순서 | §6.5 |
| REQ-PROC-018 | 동시 수정 금지 | §6.5 |
| REQ-PROC-020 | 통합 순서 | §6.5 |
| REQ-PROC-021 | 규칙 1 「기존 저장소와 파일을 먼저 조사한다」 | §6.5 |
| REQ-PROC-022 | 규칙 2 「기존 파일을 무단으로 삭제하거나 덮어쓰지 않는다」 | §6.5 |
| REQ-PROC-025 | 규칙 5 「임시 구현을 완료된 기능으로 보고하지 않는다」 | §6.5 |
| REQ-PROC-027 | 규칙 7 「실행하지 않은 테스트를 통과했다고 보고하지 않는다」. 「테스트 결과를 실제 실행하지 않고 통과했다 | §4.2 · §4.4 · §6.5 |
| REQ-PROC-028 | 규칙 8 「기능 구현 후 반드시 실제 게임 실행을 검증한다」 | §7.1 · §6.5 |
| REQ-PROC-029 | 규칙 9 「오류가 발생하면 원인을 분석하고 수정한 후 재검증한다」 | §8 · §6.5 |
| REQ-PROC-030 | 일괄 구현 금지 | §6.5 |
| REQ-PROC-031 | STEP 1 환경 조사 | §6.2 P0 진행 조건 |
| REQ-PROC-032 | STEP 2 Phase 0 설계 작업 | §6.2 P0 진행 조건 |
| REQ-PROC-033 | STEP 3 Phase 0 결과 보고 | §6.2 P0 진행 조건 |
| REQ-PROC-034 | STEP 4 사용자 승인 대기 | §6.2 P0 진행 조건 |
| REQ-PROC-035 | 승인 후 순차 진행 | §6.5 |
| REQ-PROC-036 | 임의 축소·변경 금지 | §5.5 · §6.5 |
| REQ-PROC-037 | 변경 승인 | §6.1 G-RULE-3·6 · §6.5 |
| REQ-PROC-040 | 릴리스 문서 | §6.2 REQ-PROC-184 · §6.5 |
| REQ-PROC-901 | 문서 언어 | §6.5 |
| REQ-PROC-902 | REQ ID 체계 | §6.2 REQ-PROC-101 · §6.5 |
| REQ-PROC-903 | 서드파티 대장 | §3.10 PS-T08(C4 대장 몫 — BUG-0087) · §6.5 |
| REQ-PROC-904 | 게이트 판정 값 4종 | §6.1 · §6.5 |
| REQ-PROC-101 | P0 게이트 「핵심 요구사항 누락 없음」 | §6.2 P0 |
| REQ-PROC-105 | P0 게이트 「테스트 전략 수립」 | §6.2 P0 |
| REQ-PROC-111 | P1 게이트 「프로젝트 실행 성공」 | §6.2 P1 |
| REQ-PROC-112 | P1 게이트 「기본 씬 전환 성공」 | §6.2 P1 |
| REQ-PROC-113 | P1 게이트 「저장 및 불러오기 성공」 | §6.2 P1 |
| REQ-PROC-114 | P1 게이트 「다국어 전환 성공」 | §6.2 P1 |
| REQ-PROC-115 | P1 게이트 「자동 테스트 통과」 | §6.2 P1 |
| REQ-PROC-121 | P2 게이트 「캐릭터 이동 정상」 | §6.2 P2 |
| REQ-PROC-122 | P2 게이트 「충돌 및 물리 정상」 | §6.2 P2 |
| REQ-PROC-123 | P2 게이트 「카메라 정상」 | §6.2 P2 |
| REQ-PROC-131 | P3 게이트 「블록 생성 및 연결 성공」 | §6.2 P3 |
| REQ-PROC-132 | P3 게이트 「프로그램 검증 성공」 | §6.2 P3 |
| REQ-PROC-133 | P3 게이트 「순차 실행 성공」 | §6.2 P3 |
| REQ-PROC-134 | P3 게이트 「실행 중단 및 초기화 성공」 | §6.2 P3 |
| REQ-PROC-135 | P3 게이트 「잘못된 프로그램 처리 성공」 | §6.2 P3 |
| REQ-PROC-136 | P3 게이트 「단위 테스트 통과」 | §6.2 P3 |
| REQ-PROC-141 | P4 게이트 「처음부터 끝까지 플레이 가능」 | §6.2 P4 |
| REQ-PROC-142 | P4 게이트 「핵심 미션 완료 가능」 | §6.2 P4 |
| REQ-PROC-143 | P4 게이트 「학습 목표 달성 여부 확인」 | §6.2 P4 · §7.4 |
| REQ-PROC-144 | P4 게이트 「UI/UX 검증」 | §6.2 P4 · §6.3 · §7.3 · §7.4 |
| REQ-PROC-145 | P4 게이트 「통합 테스트 통과」 | §6.2 P4 |
| REQ-PROC-151 | P5 게이트 「4개 월드 정상 등록」 | §6.2 P5 · §2.4 |
| REQ-PROC-152 | P5 게이트 「모듈 검증 기능 정상」 | §6.2 P5 · §2.4 |
| REQ-PROC-153 | P5 게이트 「모듈 간 독립성 확인」 | §6.2 P5 · §2.4 |
| REQ-PROC-154 | P5 게이트 「콘텐츠 추가 시 기존 월드 영향 없음」 | §6.2 P5 · §2.4 |
| REQ-PROC-161 | P6 게이트 「전체 게임 흐름 검증」 | §6.2 P6 |
| REQ-PROC-162 | P6 게이트 「진행률 저장 검증」 | §6.2 P6 |
| REQ-PROC-163 | P6 게이트 「UX 검증」 | §6.2 P6 · §6.3 · §7.4 |
| REQ-PROC-164 | P6 게이트 「오류 및 예외 상황 검증」 | §6.2 P6 |
| REQ-PROC-171 | P7 게이트 「크래시 없음」 | §6.2 P7 · §6.4 |
| REQ-PROC-181 | P8 게이트 「각 플랫폼 빌드 성공」 | §6.2 P8 · §6.3 |
| REQ-PROC-182 | P8 게이트 「각 플랫폼 실행 테스트 성공」 | §6.2 P8 · §6.3 |
| REQ-PROC-183 | P8 게이트 「핵심 기능 정상 작동」 | §6.2 P8 · §6.3 |
| REQ-PROC-184 | P8 게이트 「최종 릴리스 문서 작성」 | §6.2 P8 · §6.3 |
