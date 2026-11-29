# R2 반증 검토 — 요구사항 반영 · Phase 0 품질 게이트 · 어린이 관점

| 항목 | 내용 |
|---|---|
| 검토자 | R2 (Stage C 반증 검토, Queen 위임) · 2026-11-28 |
| 대상 | `docs/_shared/ORIGINAL_SPEC.md`(정본) 대비 PRD v0.2 · BRIEF D-001~D-038 · OPEN_DECISIONS · 설계 문서 전부 · ADR-0001~0023 |
| 방법 | ① 스크립트 대조(`python3 docs/_shared/review/r2/run_all.py`, 출력 `docs/_shared/review/r2/out/`) ② 원문 열거 항목별 설계 문서 직접 확인 ③ 문서 간 의미 대조 ④ 8~12세 플레이 흐름 따라가기 |
| 태도 | "반영됐다·통과한다"를 반박하는 쪽으로 읽었다. 확신이 없으면 **미확인**(통과 아님) |
| 제외 | `docs/_shared/review/KNOWN_ISSUES.md` 1~6번 범주(다시 보고하지 않음) |
| 상태 | 완료(2026-11-28). 재현: `python3 docs/_shared/review/r2/run_all.py` |

---

## 요약

### Phase 0 품질 게이트(원문 §13) 판정 — 2026-11-28 현재 문서 기준

| # | 원문 게이트 | 판정 | 근거(문서·절) |
|---|---|---|---|
| ① | 핵심 요구사항 누락 없음 | **불통과** | 원문 열거 항목은 거의 다 설계에 있으나(§1 대조표) ⓐ §10 「CPU/GPU 사용량 모니터링」이 프레임 시간·드로콜로 조용히 바뀜(R2-001) ⓑ OD-23 무응답 기본값이 원문 축소를 승인 없이 적용(R2-007) ⓒ PRD가 §16-4를 "ADR 또는 문서 근거"로 완화(R2-010) ⓓ 게이트 자체 기준("모든 Must REQ의 담당 문서에 절 — 스크립트 대조")을 돌리면 85건이 담당 문서에 ID 없음(R2-011 — 내용 누락 0 · 부분 9) |
| ② | 아키텍처 검토 완료 | **불통과(미완)** | 작성자 아닌 아키텍처 **판단** 검토 기록이 없다. I1은 편집자, R1은 계약 일관성 스크립트, R2는 요구 반영. 기준 "ADR Proposed 이상"은 공허(R2-016). 이번 검토에서만 ARCHITECTURE 내부 모순(R2-003)·ADR-정본 모순(R2-006)이 나왔다 |
| ③ | 의존성 방향 명확 | **통과(단서 1)** | ARCHITECTURE §2.1~§2.4(계층 표·mermaid·금지 의존 표·금지 API·`layer_check` R-1~R-15)·ADR-0003, TEST_PLAN LC-T01~T15. 단서: 테스트 대역 이름 규칙이 제품 코드 `InstantPresenter`를 위반으로 만든다(R2-003) — 고친 뒤 확정 |
| ④ | 모듈 확장 전략 확정 | **미확정(문서 기준은 충족)** | MODULE_SYSTEM: manifest 11필드(DATA_MODEL §9.2)·검증 7항목 오류 코드(§3.3)·등록 7단계(§10.1)·보안 4원칙(§3.6·§6)·예시 모듈(examples/, 실측 대조) 모두 있음. 그러나 "확정"은 사용자 승인 대상 OD-14④⑤(CHG-10·11)·OD-25(훅 종류)·OD-27에 달려 있고, 외부 모듈 형식은 v1 스키마와 양립하지 않는 초안(R2-021). Phase 0 승인 때 함께 답하면 통과 가능 |
| ⑤ | 테스트 전략 수립 | **통과(단서 2)** | TEST_PLAN §2.1(원문 §14 23항목 전부)·§2.3(TEST-001~027·901·902 방법·도구·자동화·Phase)·§4(CI C0~C10)·§6(게이트 41개 판정표)·ADR-0002·0021·0023. 단서: Mock/제품 구분 충돌(R2-003), OD-23 기본값(R2-007) |

**결론**: 통과 2(단서 있음)·불통과 2·미확정 1 → **Phase 0 게이트 현재 불통과**. 불통과 사유는 모두 문서 수정·기록으로 풀리는 종류다(새 설계 불필요).

### 발견 수

| 심각도 | 개수 | ID |
|---|---|---|
| CRITICAL | 5 | R2-001, R2-007, R2-010, R2-011, R2-016 |
| MAJOR | 8 | R2-002, R2-003, R2-004, R2-005, R2-006, R2-008, R2-009, R2-012 |
| MINOR | 10 | R2-013, R2-014, R2-015, R2-017, R2-018, R2-019, R2-020, R2-021, R2-022, R2-023 |
| **합계** | **23** | |

**KNOWN_ISSUES로 뺀 것 10건**(봤지만 보고하지 않음): CODING_ENGINE §5.9 열쇠 "tick 제외"·§8.2 SIM-G1·U-CE-11(2번) · CODING_ENGINE 실패 문구 해요체(2번) · UI_UX_SPEC §6.15 감지=현재 틱(3번) · UI_UX_SPEC §4.2 수동 배율 0.85(1번, INTEGRATION_LOG §5) · CODING_ENGINE의 HeadlessRunner 위치 INT-1(1번) · GAME_DESIGN 변경 제안 절 "반영됨" 표시 없음(1번) · TEST_PLAN AP-TP "반영됨" 표시 없음(1번) · 바람방울·보드 변형·즉시 실행 기록 보류(4번) · ADR 전부 Proposed(5번) · 테스트 수가 계획일 뿐 미실행(6번). 같은 원인이 **목록 밖 위치**에 있는 것은 새 발견으로 올렸다(R2-002 OPEN_DECISIONS, R2-006 ADR-0012·0013·0020).

---

## 1. 원문 열거 항목 → 설계 문서 대조 (주장 1)

| 원문 열거 | 개수 | 설계 위치 | 결과 |
|---|---|---|---|
| Core 컴포넌트 §4.1-A | 13 | ARCHITECTURE §3.1(계층·파일·형태·Phase) | 13/13 — Phase 1 대상 7개의 공개 API 시그니처 없음(R2-009) |
| Coding Engine §4.1-B | 9 | ARCHITECTURE §3.2 + CODING_ENGINE §2~§10 | 9/9, 원문 흐름 대응표 있음 |
| World Module 요소 §4.1-C | 10 | ARCHITECTURE §3.3, DATA_MODEL §7~§9 | 10/10(Stage Scenes = 장식 씬 + Core 공용 퍼즐 씬 — 데이터 중심 해석) |
| UI 화면 §4.1-D | 10 | ARCHITECTURE §3.4, WF-02·03·05·06·07·09·10·11·12·13 | 10/10 와이어프레임 있음 |
| 블록 L1~L5 항목 §5.2 | 23 | blocks.catalog.json 30종, GAME_DESIGN §5.2·§5.3, worlds/* | 23/23 블록·도입 스테이지 있음(Repeat → `repeat_until`+`repeat_forever`, Repeat N Times → `repeat_times`, 중첩 반복 W2 s06, 변수 선언 → `variable_set` W4 s05). 곡선 문제는 R2-004·005 |
| 블록 속성 §5.2 | 10 | catalog: `block_id`·`name_key`·`description_key`·`icon`·`block_type`·`inputs`·`placement/slots`·`execution`·`level`·`availability` | 10/10(30블록 전부) |
| 실행·디버깅 §5.3 | 8 + 한도·취소·상태 변화 | CODING_ENGINE §6.3·§6.5·§9.5·§4.5·§10.3·§10.4·§7.1~§7.4·§6.9 | 전부 있음 |
| 월드 4 × 학습 주제·예시 미션 §6 | 19 · 13 | GAME_DESIGN §5.6, worlds/* | 전부 배정. W4 연료 계산(s06)·복합 문제 해결(s09~s12)은 미점검 스케치(R2-023) |
| manifest 필드 §7 | 11 | DATA_MODEL §9.2 | 11/11(+추가 8) |
| 등록 7단계 · 검증 7항목 · 보안 4원칙 §7 | 7·7·4 | MODULE_SYSTEM §10.1·§3.3·§3.6/§6 | 전부 |
| 보상 9종 · 평가 5기준 §8 | 9·5 | GAME_DESIGN §7.1~§7.9·§7.2 | 전부(문제 해결 과정 = 업적·끈기 XP·탐험 일지, 별에는 미반영) |
| 저장 7항목 §11.1 | 7 | DATA_MODEL §12.3 | 7/7 |
| 다국어 하드코딩 금지 §11.2 | — | UI_UX_SPEC §9.3 L-1~L-6, TEST_PLAN L10N-T04·C4, ADR-0008 | 있음 — ADR-0008 범위가 좁음(R2-019) |
| 저사양 핵심 목표 §10 | 10 | PERFORMANCE_PLAN §11 OPT-1~10 | 9/10 — **CPU/GPU 사용량 지표 없음(R2-001)** |
| 테스트 §14 | 23 | TEST_PLAN §2.1 | 23/23 |
| 개발 규칙 §16 | 15 | PRD §4.17·PLAT/SAFE, TEST_PLAN §1.4·§4·§6·§8, ADR-0021·0023, ARCHITECTURE §2.3·§5.8·§11 | 1·2·7~15 있음 · **3·4·6 부분**(R2-003·R2-010·R2-011) · 5(완료/임시/미구현 표기)는 Phase 보고서 양식이 아직 없음 |
| 최종 목표 §17 | 12 | PRD 부록 D | 12/12 매핑 — #1 재미는 OD-23 기본값이면 "미확인"인 채 게이트 통과(R2-007), #12 근거 약함(R2-021) |
| 캐릭터 기능 §5.1 | 8 | GAME_DESIGN §3.3, ARCHITECTURE §9 `STATES` | 8/8 |

**조용한 축소 점검(요청 항목별)**: Repeat N Times ✔ · 중첩 반복 ✔ · 변수 선언 ✔ · 캐릭터 꾸미기 ✔ · 부모와 함께 플레이 ✔(보호자 공간·어른과 함께 상자, OD-22) · Creator SDK 기반 △(R2-021) · 월드별 독립 실행 △(디버그 전용, R2-017) · **CPU/GPU 사용량 모니터링 ✘(R2-001)** · 추가로 **OD-23 무응답 기본값(R2-007)**, **PRD REQ-PROC-013 완화(R2-010)**, 보고형 게이트 해석(R2-022).

## 2. Phase 1 착수 가능성 (주장 3)

**판단: "조건부 가능" — 아래 막는 것 4개를 먼저 처리해야 한다.**

| 구분 | 항목 | 근거 |
|---|---|---|
| **막는 것** | ① 사용자 Phase 0 승인(원문 §18 STEP 4) + OD-01(디렉터리 확정안)·OD-02(git — ADR-0002가 `.uid` 커밋 전제) | OPEN_DECISIONS §0.1 |
| **막는 것** | ② Phase 1 매니저 7개 공개 API·`GameState`/`Route` 전이표 | R2-009 |
| **막는 것** | ③ 테스트 대역 vs 제품 대체 구현 구분(계층 검사기가 Phase 1 산출물) | R2-003 |
| **막는 것** | ④ Phase 0 게이트 ①②의 불통과 사유 해소(원문 §16-10) | 위 판정표 |
| Phase 1 중 필요 | 씬 전환·리소스 수명 ADR(SceneManager·ResourceManager 구현 전) | R2-010 |
| Phase 1 중 필요 | 한글 폰트(OD-03 — 없으면 「다국어 전환 성공」 화면 검증 불가), OD-04 | OPEN_DECISIONS |
| Phase 1 중 필요 | Phase 보고서 양식(`docs/phase-reports/` 없음 — 게이트 4값·완료/임시/미구현·Mock 목록·미해결 게이트, ADR-0023 후속) | REQ-PROC-002·025·026·904 |
| Phase 1 중 필요 | 도구: GdUnit4 6.2.3 vendoring(저장소에 아직 없음 — 내려받기 필요), gdtoolkit 4.5.0·`gdlintrc` 합의, `run_ci.sh`·`layer_check.gd`·`i18n_check.gd`·`extract_planned_tests.py` 구현 | ADR-0002, TEST_PLAN §4 |
| 이미 충분 | 저장(DATA_MODEL §12·ADR-0007·SaveStoragePort), 다국어(DATA_MODEL §3·ADR-0008·TranslationPort), 의존 규칙(ARCHITECTURE §2), 게이트 판정(TEST_PLAN §6·ADR-0023), P1 테스트 케이스(SD·IT-SL·IT-LO·LK·L10N·PS·LC·SELF) | — |

## 3. ADR 완결성 (주장 4)

- **형식**: 23개 모두 맥락·결정·근거·대안과 기각 이유·결과·관련 REQ 절이 있다(`adr_map.py` — 형식 누락 0).
- **D-번호 → ADR**(`out/adr_map.txt`): 인용 없는 D-번호 = D-003·D-024(문서 규칙 — ADR 불필요)·D-032(내용은 ADR-0012)·D-038(내용은 ADR-0018·0019) → D-032·D-038은 인용만 추가.
- **ADR이 필요한데 없음**: 씬 전환·리소스 수명, OS 종속 격리, 입력 체계(R2-010).
- **ADR이 정본과 모순**: ADR-0012·0013·0020(R2-006), ADR-0008(R2-019).

## 4. 문서 간 의미 대조 (주장 5)

| 대조 | 결과 |
|---|---|
| 실패 압박 완화 ↔ 별점·힌트 | 일치: 힌트·Step·재시도 감점 없음, 성공 = ★ 최소, `best_stars` 하락 없음, 실패 XP·차감 없음. 어긋남: 도입 스테이지 `max_blocks = par`(R2-005), "또?"(R2-014), OD-23(R2-007) |
| Reset / Restart | 엔진(CE §6.3)·용어집·제어 바 일치. 일시정지 메뉴만 다름(R2-018) |
| Optional Script 조건 | D-008 ↔ CHG-10 ↔ DATA_MODEL §9.5 S-1~S-9 ↔ ARCHITECTURE §5.12 일치. 컷신이 훅 의존이라 오프닝이 빠짐(R2-008) |
| 저장 위치·시점 | ARCHITECTURE §6.5·§11 ↔ ADR-0007 ↔ DATA_MODEL §12.1 ↔ CE §6.9 ↔ UX 일치 |
| 실행 중 상태 변화 | CE §6.9 ↔ ARCHITECTURE §6.4·§6.6 ↔ WF-10 일치 |
| 학습 곡선 ↔ 블록 등장 | 레벨 순서 규칙은 지켜짐. `variable_change` 등장 스테이지 GD §5.2 ↔ W4 파일 불일치(R2-005) |
| D-031 감지 시점 | BRIEF·DATA_MODEL·ARCHITECTURE = tick+1. OPEN_DECISIONS §2 반대(R2-002), ADR-0012·0013 미반영(R2-006) |
| Mock ↔ 제품 | ARCHITECTURE §3.2 ↔ TEST_PLAN §1.4·ARCHITECTURE §1.2 충돌(R2-003) |

## 5. 어린이 관점 상위 5개 개선점 (주장 6)

1. **첫 실행은 성공 쪽으로** — s01·s02 `on_goals_met`(또는 `max_blocks=2`)(R2-012).
2. **다음 섬 문지기 낮추기 + "덜 예쁜 정답" 허용** — W1 s11 분할·해금 조건 완화, 도입 스테이지 `max_blocks ≥ par+2`(R2-004·R2-005).
3. **오프닝 이야기를 실제 흐름에** — "왜 블록을 놓지?"의 답(탱글이 재채기)이 UI 흐름·데이터에 없다(R2-008).
4. **한 판에 새 것 하나** — W4 s05(새 블록 4)·s06(3+연료)·s01(함수 도입 par 13) 쪼개기, 코인 자동/보석 손 규칙을 모양으로 구분(R2-005·R2-013).
5. **짧고 탓하지 않는 말** — 첫 NPC 대사 51자 → 2말풍선, "또?" 대신 보코 주어 격려, 글자 상한 하나로(R2-014·R2-015). 어린이 플레이테스트를 못 하면 "미확인"으로 멈추게(R2-007).

부모 동반(보호자 공간·어른과 함께 상자·질문형 힌트 1단계)·안전(네트워크·외부 링크 API 금지, 로그에 닉네임 금지, 별명 선택·실명 유도 금지, 진행 초기화 2중 관문)은 원문 대비 충분하다고 판단했다.

## 6. D-028·ADR-0023 ↔ 원문 §16-7·§16-10 (주장 7)

- **§16-7**: ADR-0023 결정 1·4(통과만 통과, "조건부 통과" 표현 금지), TEST_PLAN §6.1·§6.3(대체 증거는 판정 칸에 쓰지 않음) → **부합**.
- **§16-10**: 결정 3(이름 지정 승인 시 판정 불가 상태로 진행)은 완화이며 CHG-12·OD-07에 "권장안 자체 승인 필요"로 정직하게 올라가 있고 무응답 = 정지 → **절차상 부합**.
- **어긋남**: ① OD-23 무응답 기본값은 같은 원칙을 따르지 않음(R2-007). ② 결정 5 "보고형 게이트"는 §6.2 CHG에 없음(R2-022). ③ D-037 Phase 3 저사양 재검토가 어떤 게이트에도 없음(R2-022).

---

## 발견 목록

### R2-001 · CRITICAL · 「CPU/GPU 사용량 모니터링」이 프레임 시간·드로콜로 조용히 바뀜
- **원문**: §10 핵심 목표 10번 「CPU/GPU 사용량 모니터링」, §13 P7 「CPU/GPU 프로파일링」
- **문서 위치**: `docs/quality/PERFORMANCE_PLAN.md:66-93`(지표 정의 — CPU 사용률·GPU 사용률·CPU/GPU 프레임 시간 지표 없음), `:109`(T-10 표시 항목 = FPS·프레임 ms·draw call·메모리·노드 수), `:601`(OPT-10 = "표시·로그·결과 파일"), `docs/PRD.md:603`(REQ-PERF-009 수용 기준 = "FPS·프레임 시간·메모리·드로콜")
- **증거**: 지표 ID 22개 중 CPU 점유·GPU 시간 지표가 0개. CPU는 측정 **전 조건**(MC-2 load average, `:150`)으로만, GPU는 수동 병목 조사(`--gpu-profile`, 에디터 비주얼 프로파일러 T-7·T-9)로만 나온다. `boko.perf_result` JSON(`:395-430`)에도 cpu/gpu 필드가 없다. PRD §6.1 I-24는 "개발용 vs 사용자용"만 해석했고 **무엇을 재는가**는 다루지 않았으며, §6.2 CHG 표·OPEN_DECISIONS에도 없다 → 원문 §18 위반 성격의 조용한 축소.
- **고칠 문서**: PERFORMANCE_PLAN §1.2·§2.1 T-10·§7.2, PRD REQ-PERF-009 수용 기준
- **수정 제안**: 지표 추가 — `cpu_frame_ms`(`Performance.TIME_PROCESS`+`TIME_PHYSICS_PROCESS`, 또는 `RenderingServer.get_frame_setup_time_cpu()`), `gpu_frame_ms`(`RenderingServer.viewport_set_measure_render_time(vp, true)` → `viewport_get_measured_render_time_gpu()`, 창 모드), `proc_cpu_pct`(OS 샘플러: `ps -o %cpu=`/`Get-Process CPU` 차분). T-10 오버레이·perf_result JSON·PT-04 보고 표에 넣고, Phase 2 첫 측정에서 Compatibility 렌더러가 GPU 시간 측정을 지원하는지 실측(못 하면 그 사실과 대체 지표를 CHG로 올려 승인).

### R2-002 · MAJOR · 정본 아닌 곳에서 D-031 감지 시점이 옛 해석으로 남음 (OPEN_DECISIONS)
- **원문**: §5.2 L3 「장애물 확인」·§5.3 「프로그램 실행 중 게임 상태가 변경되면 이를 안전하게 처리」
- **문서 위치**: `docs/_shared/OPEN_DECISIONS.md:513`(§2 표 `U-DM-17` 행)("Queen 결정(D-031 해석: 감지는 현재 틱, 이동은 다음 틱 — 화면 예고로 보완)")
- **증거**: BRIEF D-031(2026-11-28 I2 개정)은 "감지(`sense_blocked`)는 다음 이동이 판정될 틱(`tick+1`) 기준 — U-DM-17 해소"로 정했다. OPEN_DECISIONS는 사용자에게 보여 줄 결정 목록인데 정반대 해석을 "Queen 결정"으로 적고 있다. KNOWN_ISSUES 2·3번(CODING_ENGINE·UI_UX_SPEC §6.15)과 같은 원인이지만 **목록에 없는 위치**다. 사용자가 이 표를 근거로 승인하면 설계와 다른 의미를 승인하게 된다.
- **고칠 문서**: OPEN_DECISIONS §2 U-DM-17 행 (Stage D 수정 목록에 위치 추가)
- **수정 제안**: "해소 — D-031 개정: 감지 = tick+1(감지 결과와 다음 이동 결과 일치)"로 고친다.

### R2-003 · MAJOR · `InstantPresenter`가 "테스트 대역(Mock)"인지 "제품 코드"인지 문서마다 다름 — Mock/실제 구분 규칙과 계층 검사가 충돌
- **원문**: §16-6 「Mock 기능과 실제 기능을 구분한다」, §3.2 「테스트 가능한 도메인 로직」
- **문서 위치**: `docs/architecture/ARCHITECTURE.md:282`(InstantPresenter·VirtualClock = **제품 코드**, `core/application/coding/`) ↔ `ARCHITECTURE.md:70`(같은 문서 안에서 "`InstantPresenter`(테스트)") ↔ `docs/quality/TEST_PLAN.md:101-103`(대역은 **`tests/support/`에만**, 목록에 `InstantPresenter`·`RawDirModuleSource` 포함, "`Instant*` 접두어를 게임 코드가 참조하면 계층 검사 위반") ↔ `docs/coding-system/CODING_ENGINE.md:1537`(테스트 대역 목록에 InstantPresenter)
- **증거**: INTEGRATION_LOG §5는 CODING_ENGINE의 INT-1만 역방향 정합 대상으로 올렸고 TEST_PLAN §1.4·ARCHITECTURE §1.2(70행)는 목록에 없다(KNOWN_ISSUES 1번 범위 밖). TEST_PLAN 규칙대로 Phase 1 `layer_check`/이름 규칙을 만들면 `HeadlessRunner`(제품, D-021 기준 해답 자동 검증의 경로)가 위반으로 걸리고, 반대로 ARCHITECTURE대로 두면 TEST_PLAN의 "통과는 어떤 대역으로 통과했는지 함께 쓴다" 규칙에서 기준 해답 검증(TP-SOLVE·StageSolutionChecker)이 "대역 통과"인지 "실제 통과"인지 정할 수 없다. `RawDirModuleSource`도 ARCHITECTURE는 `tools` 전용 제품 도구, TEST_PLAN은 대역.
- **고칠 문서**: TEST_PLAN §1.4(목록·접두어 규칙), ARCHITECTURE §1.2 표(70행), CODING_ENGINE §13.0
- **수정 제안**: "제품 대체 구현(InstantPresenter·VirtualClock·RawDirModuleSource — 제품 코드, 헤드리스 실행 경로)"과 "테스트 대역(`tests/support/`, `Fake*`·`Recording*`·`Scripted*`·`InMemory*`)"을 두 범주로 나누고, 접두어 금지 목록에서 `Instant*`를 뺀다. 보고서 표기 규칙: "headless 경로(InstantPresenter) 통과"와 "창 모드 실제 표현 통과"를 구분.

### R2-004 · MAJOR · 어린이 관점 — 다음 월드 문지기 스테이지(W1 s11)가 W1 곡선의 급경사
- **원문**: §8 「처음 코딩을 접하는 어린이에게 지나친 실패 압박을 주지 않도록 한다」, 최종 지시(재미·성취감), §2.1 8~12세 초보자
- **문서 위치**: `docs/game-design/worlds/adventure_island.md:208-219`(W1 par 블록 2·5·6·3·7·7·7·7·6·4·**12**·13), `:1729-1775`(s11: 목표 2종 `deliver`+`collect_all`, 스위치·다리·점프·소포 4메커닉, par 12/14), `docs/game-design/GAME_DESIGN.md:519`(W2 해금 = **W1 s11 완료**)
- **증거**: s01~s10 최대 par는 7블록인데 s11은 12블록(+71%)·할 일 4종을 한 번에 계획해야 한다. 도전 스테이지(s12)는 해금에 필요 없게 해 두었지만(D-019·§7.1) **실질적 도전 수준의 s11이 해금 조건**이라 "막힌 8세는 다음 섬으로 못 간다". GD §5.1 원칙 "보드는 앞 스테이지보다 한 걸음만 크다"(`GAME_DESIGN.md:56`)와도 어긋난다. 플레이테스트 전 추정치(GD §5.5 1~4분)도 s11에는 근거가 없다.
- **고칠 문서**: GAME_DESIGN §7.1·§5.5, `worlds/adventure_island.md` s11
- **수정 제안**: (a) s11을 두 스테이지(배달 / 보석+다리)로 나누거나 par ≤ 9로 줄이고, (b) W2 해금을 "s11 또는 m04의 두 스테이지 완료"처럼 한 판에 막히지 않게 하고, (c) s11에 `on_goals_met`·시작 프로그램 일부 제공 같은 완충을 둔다. 결정은 OD-18에 "문지기 스테이지 난이도"로 추가.

### R2-005 · MAJOR · 어린이 관점 — 개념 도입 스테이지에서 `max_blocks = par`(여유 0)·한 판에 새 블록 여러 개
- **원문**: §8 실패 압박 완화, §2.2-7 「새로운 코딩 개념을 단계적으로 학습한다」
- **문서 위치**: `docs/game-design/worlds/mystery_forest.md:137-157`(W3 s04 `if_else` **도입** 스테이지 par 6 = `max_blocks` 6), `worlds/robo_factory.md`(s07 연습 par 8 = max 8, s09 7 = 7), `worlds/space_adventure.md` 표(s01 함수 도입 par **13**/max 15, s05 새 블록 **4개 동시** `variable_set`·`variable_change`·`value_number`·`value_variable`, s06 새 블록 3개 + 연료 자원), `GAME_DESIGN.md:417`(원칙 1 "새 블록이 나오는 스테이지는 그 블록 하나만"), `:418`(도입 스테이지는 "보드가 작고 정답 경로가 하나뿐"), `:64`(Creative — "같은 문제를 여러 방법으로")
- **증거**: ① `max_blocks`는 편집기가 넣기 자체를 막는다(`CODING_ENGINE.md:290,451`) → 도입 스테이지에서 아이는 "덜 효율적이지만 맞는" 프로그램을 시도조차 못 하고 "블록을 6개까지 놓을 수 있어요. 줄여 볼까?"만 본다. ★★(par+2) 규칙도 의미가 없어진다. ② GD §5.2(`GAME_DESIGN.md:444`)는 `variable_change`가 **W4 s07**에 처음 나온다고 하는데 월드 파일은 **s05**에 넣었다(문서 간 의미 모순). ③ W4 s01은 함수 **도입**인데 par 13 — 최종 도전 s12(≈15)와 비슷하고 W4 s05(6)의 두 배다.
- **고칠 문서**: `worlds/mystery_forest.md` s04, `worlds/robo_factory.md` s07, `worlds/space_adventure.md` s01·s05·s06, GAME_DESIGN §5.1·§5.2
- **수정 제안**: 도입·연습 스테이지는 `max_blocks ≥ par + 2`(★★ 여유와 같게)로 두고, "개념 강제"는 `block_limits`(예: `move_forward` 개수 제한)로 한다. W4 s05는 `variable_set`+`value_variable`만, `variable_change`는 GD §5.2대로 s07에. 함수 도입(s01)은 par ≤ 8의 짧은 보드로. Phase 5 확정 시 "도입 스테이지 par ≤ 이전 월드 도전 par의 60 %" 같은 검사 규칙을 GD §5.5에 둔다.

### R2-006 · MAJOR · ADR-0012~0023이 Stage B 이후 Queen 결정(D-031 갱신·D-036)과 정합되지 않음 — I1의 ADR 정합 범위가 0002~0011뿐
- **원문**: §16-3 「설계 문서와 ADR을 유지한다」, §16-4 「모든 주요 기술 결정은 ADR로 기록한다」
- **문서 위치**: `docs/adr/ADR-0013-execution-limits-and-time-control.md:19`(무한 반복 열쇠 = "`tick` 뺀 보드 상태", "거짓 양성이 없다") · `docs/adr/ADR-0012-board-simulation-semantics.md`(BoardSimulation 의미 확정 ADR인데 전역 tick·`timed_platform`·`sense_blocked`=tick+1·서 있는 동안 사라지면 `fell_void` 규칙이 없음, D-031 인용 0) · `docs/adr/ADR-0020-puzzle-screen-layout-and-3d-view.md:21`(수동 UI 배율 **0.85**·1.0·1.25·1.5) · `docs/_shared/INTEGRATION_LOG_DM_AR.md` §4(ADR 정합 대상 = 0002~0011)·§5(역방향 목록에 ADR-0012~0023 없음)
- **증거**: ① D-031 이후 `tick`을 뺀 열쇠는 구름 발판 보드에서 "기다리면 풀리는" 반복을 `endless_loop`로 **잘못 끊는다**(정본 ARCHITECTURE §5.2 `state_key()` = tick 빼고 `tick mod L` 넣음). ADR-0013의 "거짓 양성이 없다"는 더는 참이 아니다. ② D-036은 "UI 배율 하한 1.0(사용자가 1.0 밑으로 내릴 수 없음)"인데 ADR-0020은 0.85를 허용 — 1280×720에서 64 px 터치 타깃이 다시 깨진다(어린이 큰 버튼, 원문 §9.1). KNOWN_ISSUES 2번은 **CODING_ENGINE.md**만, 1번은 INTEGRATION_LOG §5 목록만 가리키므로 이 ADR들은 수정 목록에 없다. ADR은 Phase 0 승인 시 Accepted가 되므로 틀린 결정이 그대로 확정된다.
- **고칠 문서**: ADR-0012(개정 줄: D-031 규칙 TP-1~TP-8 인용), ADR-0013(열쇠 = tick mod L, "거짓 양성 없음" 근거 갱신), ADR-0020(수동 배율 1.0·1.25·1.5 + 자동, 수동 = max(자동, 수동)), INTEGRATION_LOG §5(ADR-0012~0023 행 추가)
- **수정 제안**: Stage D에서 ADR-0012~0023 전부를 BRIEF D-026~D-038·DATA_MODEL/ARCHITECTURE v0.3과 대조하는 정합 패스를 I1과 같은 방식으로 한 번 더 돌리고 "개정" 줄을 단다.

### R2-007 · CRITICAL · OD-23 "정하지 않으면" 기본값이 〔원문 축소 — 승인 필요〕 선택지 — 침묵이 승인으로 바뀜
- **원문**: §18 「변경이 필요하면 변경 사유와 영향 범위를 설명하고 승인받는다」, 최종 지시 「어린이가 직접 플레이했을 때의 재미, 직관성, 성취감, 학습 효과」
- **문서 위치**: `docs/_shared/OPEN_DECISIONS.md:385`·OD-23(선택지 (3) "못 함 — 어른 대리 점검만 … 〔원문 축소 — 승인 필요〕", "정하지 않으면 | **(3)으로 진행** — Phase 4·6 UX 게이트는 대리 점검으로 판정") · `docs/quality/TEST_PLAN.md:732`(REQ-PROC-163 "플레이테스트를 못 하면 대리 점검으로 판정") · 0.3 표(OD-23 "권장안도 승인이 필요한가 = 아니오")
- **증거**: 같은 문서 0.3 표는 OD-23의 축소 선택지가 (3)이라고 밝히면서, 답이 없을 때의 진행 방식을 바로 그 (3)으로 정했다. 사용자가 답하지 않으면 원문 축소가 승인 없이 적용된다. OD-05·OD-06은 무응답 시 "판정 불가"(멈춤)로 가는데 OD-23만 "진행"으로 가서 규칙이 일관되지 않다. TEST_PLAN P6 행도 같은 기본값을 게이트 판정 규칙으로 박아 두었다.
- **고칠 문서**: OPEN_DECISIONS OD-23·0.3 표, TEST_PLAN §6.2 REQ-PROC-144·163 행
- **수정 제안**: 무응답 기본값을 "P4·P6 UX 게이트 중 어린이 확인 부분 = 판정 불가(G-RULE-3 적용 — 이름 지정 승인 없이는 진행 금지)"로 바꾸고, 0.3 표에 "무응답 시 축소가 적용되는 항목 0개"를 검사 규칙으로 둔다. 모든 OD의 "정하지 않으면" 열을 같은 기준으로 재점검(OD-29도 승인 전 (a1) 기록 — 문자 그대로 판정 병기로 이미 완화됨, 유지 가능).

### R2-008 · MAJOR · 오프닝 이야기 컷신(GAME_DESIGN §2.2)이 UI 흐름·W1 데이터 어디에도 자리가 없음 — 첫 10분 흐름이 문서마다 다름
- **원문**: §2.2 「코딩을 이용해서 모험을 해결하는 것이 게임의 핵심 재미」, 최종 지시
- **문서 위치**: `docs/game-design/GAME_DESIGN.md:108-114`(오프닝 30~40 s: 블록바람·탱글이 재채기·블록 주머니 — "왜 블록을 놓는지 = 이야기"), `:746`(0:30 오프닝 컷신) ↔ `docs/game-design/UI_UX_SPEC.md:234`(`first_run` ③ = **보코 인사** 컷신 → 바로 W1 허브) ↔ `docs/game-design/wireframes/WF-01_boot_first_run.md` ③("안녕! 나는 보코야…", Phase P6) ↔ `docs/game-design/worlds/adventure_island.md:93`(W1 `hub.intro_cutscene: null`, manifest `scripts` 없음)
- **증거**: 컷신은 builtin Script Hook(`cutscene`)으로만 만들 수 있는데(D-008·DATA_MODEL §9.5 S-7), W1 초안은 훅을 선언하지 않았고 UI 흐름은 다른 컷신(인사)을 그 자리에 둔다. 결과적으로 아이는 "바람길이 끊겼다·블록바람의 말을 한다"는 동기 없이 루미의 "바람길이 끊겼어!" 한 줄로 시작한다. 또 OD-25가 "0종"으로 가면 오프닝·엔딩(§2.4) 컷신이 모두 사라지는데 OD-25 영향 설명에 이 결과가 없다.
- **고칠 문서**: UI_UX_SPEC §3 `first_run` 흐름·WF-01, `worlds/adventure_island.md` world.json(`intro_cutscene`·`scripts`), OPEN_DECISIONS OD-25(영향에 오프닝·엔딩 명시)
- **수정 제안**: 흐름을 "언어 → 별명 → **오프닝 이야기(W1 `intro_cutscene`, 건너뛰기)** → 허브"로 하나로 정하고, W1 manifest에 `cutscene` 훅 선언을 넣는다. 훅 0종일 때의 대안(Core 데이터 기반 그림 카드 슬라이드)을 정해 둔다.

### R2-009 · MAJOR · Phase 1 대상 매니저 7개의 공개 API(GDScript 시그니처)가 없음 — 계약 우선 원칙 미충족
- **원문**: §15 「공유 인터페이스와 계약을 먼저 확정한 후 병렬 작업을 수행한다」, §3.2 「명확한 인터페이스와 계약」, §13 P1 목표(GameManager·SceneManager·WorldManager·StageManager·ResourceManager·SaveManager·LocalizationManager)
- **문서 위치**: `docs/architecture/ARCHITECTURE.md:231-247`(책임 한 줄씩), `:447-1046` §5(포트·실행 엔진 API만 시그니처 있음), `:1479`(`GameState`·`Route` 파일만 언급), BRIEF §7-5(「인터페이스는 GDScript 시그니처로 적는다」)
- **증거**: §5에 `SaveStoragePort`·`TranslationPort`·`AssetLoaderPort` 등 **포트**는 있으나 GameManager(상태·`Route` 타입·`route_requested` 인자·전이표), SceneManager(전환 요청·로딩 세대·`setup()` 주입 순서), SaveManager(load/save/복구 순서 결과 타입·읽기 전용 모드 신호), LocalizationManager(`set_locale`·`locale_changed`·카탈로그 등록 결과), WorldManager/StageManager(P1 "골격"의 범위), ResourceManager(범위 API `acquire/release_scope`)의 **시그니처가 없다**. TEST_PLAN은 SD-T01~T23·IT-SL·IT-LO·LK-T01을 이 API에 기대어 계획했다(`TEST_PLAN.md:700-705`). PRD REQ-PROC-019 수용 기준("병렬 구현 시작 전에 인터페이스 문서(시그니처) 확정 기록")도 아직 충족 근거가 없다.
- **고칠 문서**: ARCHITECTURE §5(새 절 "Phase 1 서비스 공개 API") 또는 Phase 1 착수 첫 작업으로 명시
- **수정 제안**: `GameState` enum·`Route` 값 객체·GameManager 전이표, SceneManager `request(route) / transition_finished(gen)`, SaveManager `load_or_create() -> SaveLoadResult`(복구 단계·읽기 전용 여부)·`request_save(reason)`, LocalizationManager `set_locale()/register_catalog(source_id, locale, dict) -> Result`, ResourceManager 범위 API를 시그니처로 적고 PRD REQ-PROC-019의 "확정 기록"으로 삼는다.

### R2-010 · CRITICAL · 원문 §16-4 「모든 주요 기술 결정은 ADR로」 — ADR 없는 주요 결정 + PRD 수용 기준이 규칙을 완화
- **원문**: §16-4, §13 P0 목표 「ADR 작성」
- **문서 위치**: `docs/PRD.md:669`(REQ-PROC-013 수용 기준 "D-번호 결정마다 **ADR 또는 문서 근거**"), `:680`(REQ-PROC-024 "기술 결정 목록과 ADR 대조 누락 0"), `docs/architecture/ARCHITECTURE.md:1298-1370`(§7 씬 트리·`change_scene_*` 금지·리소스 범위 캐시·월드 전환 해제), `:651`·`:1599`(§5.8·§11 OS 종속 격리 `PlatformPort`), `:231-247`(InputManager 입력 문맥 스택), 스크립트 `docs/_shared/review/r2/out/adr_map.txt`
- **증거**: ① 씬 전환·리소스 수명 정책(Phase 1 게이트 「기본 씬 전환 성공」의 핵심, 원문 §10 「리소스 캐싱」「월드 전환 시 리소스 정리」), ② OS 종속 코드 격리(원문 §16-15), ③ 입력 체계(액션·문맥 스택, D-016 게임패드 제외)는 ARCHITECTURE 본문에만 있고 ADR이 없다(ADR-0001~0023 제목·본문 대조). ④ D-032(경고 vs 종료 실패)는 ADR-0012가 내용을 담지만 D-032를 인용하지 않고, D-036(UI 배율)은 ADR-0020이 반대 값을 적었다(R2-006). REQ-PROC-013의 "ADR **또는 문서 근거**"는 원문 규칙 4를 PRD가 스스로 완화한 것인데 §6.2 CHG 표에 없다.
- **고칠 문서**: `docs/adr/`(새 ADR 2~3개: 씬·리소스 수명, 플랫폼 격리, 입력 — 입력은 Phase 2 전까지), PRD REQ-PROC-013 수용 기준
- **수정 제안**: REQ-PROC-013을 "주요 기술 결정(BRIEF D-번호 중 기술 결정 + ARCHITECTURE의 구조 결정)마다 ADR, 제품·문서 규칙(D-003·D-024·D-035 등)은 문서 근거"로 기준을 명시하고, 그 분류표를 스크립트로 대조한다.

### R2-011 · CRITICAL · 게이트 ①의 자기 기준("모든 Must REQ의 담당 문서에 절이 있다 — 스크립트 대조")을 문자 그대로 돌리면 실패
- **원문**: §13 P0 Quality Gate 「핵심 요구사항 누락 없음」
- **문서 위치**: `docs/PRD.md:1002`(REQ-PROC-101 수용 기준), `docs/quality/TEST_PLAN.md:695`(증거 = "Stage C 검토 스크립트 출력(Queen)" — 아직 없음), 출력 `docs/_shared/review/r2/out/req_coverage.json`
- **증거**(`python3 docs/_shared/review/r2/req_coverage.py`): Must 457개 중 담당 문서에 **개별 인용 275**, 넓은 범위 인용(예: `REQ-PERF-001~019`, `REQ-PROC-101~184`)으로만 잡히는 것 97, **담당 문서엔 없고 다른 문서에만** 36, **설계 문서 어디에도 ID 없음 49**. 49개의 대부분은 PRD v0.2가 새로 발급한 9xx(Queen 결정) ID라 설계 문서가 D-번호로만 적었다. 내용으로 직접 판정한 결과(아래 표): **없음 0 · 부분 9 · 다뤄짐 나머지**. 즉 내용 누락보다 **추적성**이 깨져 있고, 게이트 기준을 그대로 적용하면 ①은 불통과다.
- **내용 판정(ID가 없는 49개 + 담당 문서에 없는 36개 중 "부분"만)**:

| REQ | 판정 | 근거 |
|---|---|---|
| BRAND-002 가칭 폐기 | 부분 | 수용 기준의 `grep -ri genesis` 검사가 TEST_PLAN 어느 스위트에도 없음 |
| PLAT-013 배포 패키지 · PLAT-014 설치 가이드 | 부분 | 내보내기 실측(TECH_SPIKE §10)·P8 리허설만, 패키지 형식(zip/dmg/AppImage)·가이드 목차 미정(OD-31 연동) |
| PROC-018 동시 수정 금지 · PROC-019 계약 우선 | 부분 | Phase 0 파일 담당(BRIEF §6)만 있고 구현 Phase의 담당표·계약 확정 기록 형식 없음(R2-009) |
| PROC-023 문서·ADR 유지 · PROC-024 ADR 기록 | 부분 | 구현 중 설계가 바뀔 때 ADR 개정/대체(Superseded) 절차가 어느 문서에도 없음(`Superseded` 검색 0건), R2-010 |
| PROC-026 Mock 구분 | 부분 | TEST_PLAN §1.4가 있으나 ARCHITECTURE와 충돌(R2-003) |
| PROC-033 Phase 0 결과 보고 8항목 | 미실행 | Stage D 예정(정상) — 게이트 판정 전에 있어야 함 |

- **고칠 문서**: CODING_ENGINE·MODULE_SYSTEM·GAME_DESIGN·UI_UX_SPEC·ARCHITECTURE·DATA_MODEL의 "관련 REQ" 머리말(9xx ID 추가), TEST_PLAN(BRAND-002 검사 PS-T 추가)
- **수정 제안**: 각 문서의 D-번호 인용 옆에 대응 9xx ID를 붙이고(기계적 치환 가능 — PRD 부록 A.2가 D→REQ 표를 이미 가짐), 이 스크립트(또는 R1 스크립트)를 REQ-PROC-101의 증거로 Phase 0 보고서에 붙인다. 넓은 범위 인용은 인용으로 인정할지 기준을 PRD §0.2에 적는다.

### R2-012 · MAJOR · 어린이 관점 — 생애 첫 실행(W1 s01)이 "깃발을 지나쳐 떨어짐"으로 끝날 수 있다
- **원문**: §8 실패 압박 완화, 최종 지시(성취감), PRD 목표 "첫 실행 ≤ 3분"
- **문서 위치**: `docs/game-design/worlds/adventure_island.md:238`·`:303`(s01 `goals.evaluate = on_program_end`, `max_blocks` 없음), `:270`(기준 실패 예 `fail_overshoot` = 앞으로 3번 → `fell_void`), `:276-281`(튜토리얼 t1·t2가 "블록 추가"마다 넘어감 — 세 번째 탭을 막지 않음), `docs/coding-system/CODING_ENGINE.md` §6.6 EC-G4("앞쪽 튜토리얼처럼 너그럽게 할 스테이지는 GAME_DESIGN이 `on_goals_met`를 고른다"), `GAME_DESIGN.md:552`("튜토리얼대로 하면 언제나 ★★★")
- **증거**: 8세가 신나서 블록을 세 번 누르면(코치 마크 ②가 "한 번 더!"라 연타 유도) 첫 실행에서 보코가 깃발을 지나 구름 아래로 떨어진다. EC-G4가 준비해 둔 너그러운 판정을 s01·s02에서 쓰지 않았다. 실패 연출이 귀엽더라도 "처음 누른 실행이 실패"는 첫 10분 설계(§8.4 "3번 성공하며")와 맞지 않는다.
- **고칠 문서**: `worlds/adventure_island.md` s01·s02
- **수정 제안**: s01·s02는 `goals.evaluate = on_goals_met`(깃발에 닿으면 성공 — 남은 블록은 실행하지 않음) 또는 s01 `max_blocks = 2`. "멈추는 것까지가 프로그램"은 s03 이후(또는 s04 `steps` 도입 때)에 가르친다.

### R2-013 · MINOR · 어린이 관점 — 코인은 지나가면 저절로, 보석은 "손"이 필요 — s01이 가르친 규칙을 s03이 뒤집는다
- **원문**: §9.1 「어린이가 직관적으로 사용할 수 있는 인터페이스」
- **문서 위치**: `GAME_DESIGN.md:588-593`(§7.5 코인 = `enter` 자동, 보석 = `interact` 필요), `:749`(s01에서 코인 "팅" 자동 수집), `:718`(`goals_not_met(collect_all)` "보석 위에 섰지만 줍지는 않았어")
- **증거**: 아이가 처음 배우는 수집 경험(s01 코인)이 "밟으면 모인다"인데 세 번째 스테이지에서 보석은 밟아도 안 모인다. §7.5는 "8세에게 '이건 주워야 하고 저건 안 주워도 되는' 구분이 혼란스럽다"고 스스로 적었지만 그 구분을 그대로 만든다.
- **고칠 문서**: GAME_DESIGN §4.2.3·§7.5, `worlds/adventure_island.md` s03
- **수정 제안**: 보석을 "덤불 속·받침대 위·상자 안"처럼 **손이 필요해 보이는 모양**으로 두고(아이콘에 손 표시), s03 새 블록 카드에 "보석은 손으로 꺼내야 해!"를 넣는다.

### R2-014 · MINOR · 어린이 관점 — 같은 실패 반복 시 "또?" / "또 여기서!" 문구가 꾸중으로 들린다 (문서끼리도 다름)
- **원문**: §8 「지나친 실패 압박을 주지 않도록」
- **문서 위치**: `docs/game-design/UI_UX_SPEC.md:116`(§1.6-3 "아이콘 + **'또?'** 한 줄"), `:788`(§6.8 "2회 → 패널이 한 줄(**'또 여기서!'**)"), `GAME_DESIGN.md:667`(F5 금지어 "또 틀렸네")·`:668`(F6: 2회 → 보코 "한 단계씩 같이 볼까?")
- **증거**: 반복을 짚는 "또"는 F5 금지어와 같은 결이고, 두 절이 서로 다른 문구를 정했다. GD F6은 같은 상황에 격려 말풍선을 정했다.
- **고칠 문서**: UI_UX_SPEC §1.6·§6.8
- **수정 제안**: 2회째 한 줄을 "여기가 어려운 곳이구나! 같이 볼까?"류(보코 주어, 반복 언급 없음)로 하나로 정하고 F5 금지어 목록에 "또?"를 추가.

### R2-015 · MINOR · 아이가 읽는 첫 말풍선이 글자 상한·문장 수 규칙을 넘음
- **원문**: §9.1 「과도한 텍스트 최소화」
- **문서 위치**: `docs/game-design/worlds/adventure_island.md:66`(m01 intro ② 51자·3문장 — 상한 40자·2문장, UI_UX_SPEC §1.3·UX-R13), `GAME_DESIGN.md:715`·`:723`·`:726`(§8.2 실패 예문 38·34·31자 — 실패 설명 상한 30자), `GAME_DESIGN.md:706`("힌트 한 문장 ≤ 40자, UI_UX_SPEC §1.3과 맞춤" ↔ UX §1.3 힌트 50자·UX-R13 문장 30자 — 서로 다른 수)
- **증거**: `python3 docs/_shared/review/r2/text_length.py` — W1 문구 71개 중 4개 위반(나머지는 상한 안). 위반 1개가 하필 게임에서 처음 읽는 NPC 대사다.
- **고칠 문서**: `worlds/adventure_island.md` m01, GAME_DESIGN §8.1·§8.2
- **수정 제안**: m01 ②를 두 말풍선으로 나누고("그 주머니에 블록이 들어왔구나?" / "블록을 놓으면 네가 그대로 움직여!"), GD §8.1의 40자를 UX §1.3 값(힌트 50·문장 30)으로 통일.

### R2-016 · CRITICAL · 게이트 ② 「아키텍처 검토 완료」 — 무엇이 "검토"인지 정의가 비어 있고 검토 기록이 아직 없다
- **원문**: §13 P0 Quality Gate 「아키텍처 검토 완료」, §15 역할 「Reviewer: 코드 및 아키텍처 검토」
- **문서 위치**: `docs/quality/TEST_PLAN.md:696`(REQ-PROC-102 기준 "작성자 아닌 리뷰어의 지적·조치·남은 문제 기록, **모든 ADR Proposed 이상**", 증거 "검토 기록"), `docs/_shared/PHASE0_LOG.md`(Stage B.5 I1 = 통합 **편집자**가 ARCHITECTURE·DATA_MODEL v0.3을 직접 고침, Stage C R1 = 계약·ID·스키마 스크립트 대조, R2 = 원문 반영)
- **증거**: ① "ADR Proposed 이상"은 ADR 파일이 있기만 하면 참인 기준이다(Proposed가 최저 상태). ② I1은 ARCHITECTURE를 고친 사람이라 "작성자 아닌 리뷰어"가 아니다. ③ R1은 이름·ID·스키마 일치를 보고, R2는 요구 반영을 본다 — 계층 설계의 적절성(SOLID·포트 경계·스레드 로딩·SubViewport 비용·실패 격리·씬 수명)을 **판단**하는 검토는 계획에 없다. 이번 검토에서만도 ARCHITECTURE 내부 모순(R2-003)과 ADR-정본 모순(R2-006)이 나왔다. 따라서 현재 ②는 **불통과(미완)** 이고, Stage D가 끝나도 "검토"가 무엇이었는지 기록이 없으면 판정 근거가 없다.
- **고칠 문서**: TEST_PLAN §6.2 REQ-PROC-102 행, Phase 0 보고서(Queen)
- **수정 제안**: 기준을 "① R1(계약 일관성)·R2(요구 반영) 보고서 + ② ARCHITECTURE §1.2 원칙 8개·§2 의존 규칙·§6 런타임 흐름·§7 씬 수명에 대한 작성자 아닌 검토 체크리스트(항목별 근거·지적) + ③ 지적별 조치/보류 기록 + ④ 검토 스크립트 재실행 출력"으로 구체화하고 "ADR Proposed 이상"은 "모든 ADR이 BRIEF 최신 D-번호와 모순 없음(R2-006)"으로 바꾼다.

### R2-017 · MINOR · 「월드별 독립 실행」이 디버그 빌드 전용으로 해석됐는데 "사용자 확인 불필요"로 처리
- **원문**: §6 끝 「월드별 독립 실행 및 콘텐츠 검증이 가능해야 한다」
- **문서 위치**: `docs/module-system/MODULE_SYSTEM.md` §8.1("**디버그 빌드에서만** 동작한다 … 릴리스 빌드는 이 인수들을 무시"), `docs/PRD.md` §6.1 I-05(해석 (1)+(2), "(3)은 원문이 요구한다고 보기 어려움", 사용자 확인 **불필요(해소)**)
- **증거**: 제품(릴리스)에서 아이·보호자가 한 월드만 골라 시작하는 방법은 월드맵(잠금 해제 조건 충족 시)뿐이다. 해석 자체는 합리적이지만 원문 문장이 제품 기능으로도 읽히므로 "확인 불필요"로 닫을 근거가 약하다(§6.1 표의 "권장" 기준에 해당).
- **고칠 문서**: PRD §6.1 I-05, OPEN_DECISIONS(OD-14 알림 목록)
- **수정 제안**: I-05를 "권장(OD-14 알림)"으로 바꿔 사용자에게 한 줄로 알린다.

### R2-018 · MINOR · 일시정지 메뉴의 "다시 시작(Restart)" 유무가 문서마다 다름
- **원문**: §5.3 「재시작」, §4.1-D 「Pause Menu」
- **문서 위치**: `docs/architecture/ARCHITECTURE.md:331`(Pause Menu "계속·**다시 시작**·설정·월드로"), `docs/coding-system/CODING_ENGINE.md:962`(§6.9 메뉴 "다시 하기"/"처음 자리로" → `restart()`/`reset()`), `docs/game-design/wireframes/WF-10_pause_menu.md`(버튼 = 계속하기·처음 자리로·섬으로·배움 노트·설정·메인 메뉴 — **다시 시작 없음**)
- **고칠 문서**: ARCHITECTURE §3.4 또는 WF-10, CODING_ENGINE §6.9 — 한쪽으로 통일(WF-10이 UI 정본이면 ARCHITECTURE·CE에서 "다시 시작" 삭제).

### R2-019 · MINOR · 하드코딩 금지 검사 범위가 ADR-0008과 UI_UX_SPEC에서 다름
- **원문**: §11.2 「게임 내 표시 텍스트는 코드에 직접 하드코딩하지 않는다」
- **문서 위치**: `docs/adr/ADR-0008-runtime-translation-loading.md:21`("사람용 문자열 리터럴(**한글·공백 포함 문장**)") ↔ `docs/game-design/UI_UX_SPEC.md:1112`(L-1: 표시 setter에 넘기는 리터럴 중 **키 정규식에 안 맞는 것 전부** — 영어 한 낱말 "OK"·"Run"도 걸림)
- **증거**: ADR 기준으로 만들면 영어 하드코딩("Run", "Back")과 한 낱말 문구를 놓친다. ADR이 정본 결정이므로 좁은 쪽이 구현될 위험.
- **고칠 문서**: ADR-0008 결정 6 → UI_UX_SPEC L-1 규칙으로 맞추고 `Label3D.text`·`RichTextLabel.append_text`·`AcceptDialog.dialog_text`·`Window.title`도 목록에 넣는다.

### R2-020 · MINOR · 블록 수 초과 카운터를 "빨갛게" — D-035 "실패 표시는 빨강 대신 주황"과 어긋남
- **문서 위치**: `docs/coding-system/CODING_ENGINE.md:452`(§3.8 "카운터가 빨갛게 되고") ↔ BRIEF D-035, UI_UX_SPEC UX-R22
- **수정 제안**: "주황"으로(KNOWN_ISSUES 2번의 해요체 문제와 같은 정리 때 함께).

### R2-021 · MINOR · Creator SDK "기반"의 외부 모듈 경로가 v1 manifest로 표현 불가
- **원문**: §7 끝 「향후 BoKo Creator SDK 또는 외부 콘텐츠 제작 도구로 확장할 수 있는 기반을 마련한다」, §17 「향후 콘텐츠 제작 도구로 확장할 수 있는 구조」
- **문서 위치**: `docs/architecture/DATA_MODEL.md:1296`(manifest `entry_scene` 필수, `.tscn/.scn`) ↔ `docs/module-system/MODULE_SYSTEM.md` §13.2 X-2(external은 **씬 금지**, 허브는 새 스키마 `hub.layout` 필요 — "DATA_MODEL 후속")
- **증거**: 정책이 "초안"이라 v1 범위 밖인 것은 맞지만, 외부 제작자가 따라야 할 형식이 v1 스키마와 양립하지 않아 "기반"이 builtin 전용으로 굳는다. PRD 부록 D #12는 이 조건을 PROC-152(모듈 검증 테스트 통과)로만 판정한다.
- **수정 제안**: DATA_MODEL §9.2에 "`entry_scene` 대신 `hub_layout`(데이터 허브)을 허용할 자리(v1은 builtin만 entry_scene)"를 예약 필드로 적어 두고 부록 D #12 판정에 "외부 모듈 형식 초안과 v1 스키마의 양립 확인(리뷰)"을 더한다.

### R2-022 · MINOR · "보고형 게이트"(ADR-0023 결정 5)와 D-037 Phase 3 저사양 재검토 — 원문 대비 변경 표에 없음
- **원문**: §10 「실제 하드웨어에서 프로파일링한 결과를 바탕으로 조정」, §13 P2 「성능 측정 완료」
- **문서 위치**: `docs/adr/ADR-0023-quality-gate-verdicts-and-undeterminable-gates.md` 결정 5, `docs/quality/TEST_PLAN.md` REQ-PROC-124 행("M4 기록만이면 통과하되 '기준 기기 측정 없음' 명시"), BRIEF D-037("Phase 3 저사양 측정에서 10 % 이상 불리하면 재검토") ↔ P3 게이트 표(`TEST_PLAN.md:712-717`)에 해당 측정 없음
- **증거**: 비대표 기기(M4) 측정만으로 P2 게이트를 통과로 치는 것은 해석이며 CHG-12와 성격이 비슷한데 §6.2에 없다. D-037의 재검토 조건은 저사양 기기 없이는 판정할 수 없는데 어느 게이트에도 걸려 있지 않아 조용히 건너뛰게 된다.
- **수정 제안**: PRD §6.2에 CHG-15(보고형 게이트 해석)를 올려 OD-07과 함께 묻고, PT-AB(D-037)를 P3 보고서 필수 항목(4값 판정)으로 TEST_PLAN P3 행에 추가.

### R2-023 · MINOR · W4 원문 예시 미션·L5 구간의 커버리지 주장이 미점검 스케치에 기대고 있음
- **원문**: §6 W4 예시 미션 「연료를 계산해 목적지에 도착하라」, 주제 「복합 문제 해결」
- **문서 위치**: `docs/game-design/GAME_DESIGN.md:487`(§5.6 W4 커버리지 표 — 연료 계산 → s06, 복합 문제 해결 → s09~s12), `docs/game-design/worlds/space_adventure.md` 표(s03·s04·s06·s08~s12 "**미점검(스케치만)**", s08 `max_blocks` "—(위험 참조)")
- **증거**: W4 12개 중 8개가 의도 해답 실행·개념 강제(REQ-WORLD-016) 점검 전이다. Phase 5 확정 예정이라 Phase 0 결함은 아니지만, §5.6 표는 "덮는다"고 단정한다.
- **수정 제안**: §5.6 W4 행에 "(s06·s09~s12 Phase 0 미점검)" 표시, OD-18 기본안 근거 문장("원문 학습 주제·예시 미션을 모두 덮고")에도 같은 단서.

