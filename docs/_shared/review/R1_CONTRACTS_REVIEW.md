# R1 반증 검토 — 계약·데이터 일관성 (Phase 0)

| 항목 | 내용 |
|---|---|
| 검토자 | R1 (계약·데이터 일관성 담당) — Queen 위임, 2026-11-28 |
| 방식 | "문서끼리 맞는다"를 **깨뜨리는 쪽**으로 스크립트 대조. 사람 눈 대조는 스크립트가 찾은 것의 확인에만 썼다 |
| 정본 | BRIEF(D-001~D-038, §4·§5) → DATA_MODEL v0.3 → ARCHITECTURE v0.3 → `blocks.catalog.json` |
| 제외 | `docs/_shared/review/KNOWN_ISSUES.md` 범주 1~6 (아래 §4에 건수) |
| 스크립트 | `docs/_shared/review/r1/` — 표준 라이브러리만, 읽기 전용. `python3 docs/_shared/review/r1/run_all.py` |
| 현재 출력 마지막 줄 | `R1 FAIL: 14 findings (CRITICAL 1 / MAJOR 3 / MINOR 10)` (스크립트 코드 14개 = 아래 발견 10건) |

---

## 1. 요약

| | 값 |
|---|---|
| 검사 항목(스크립트 `ctx.check` 수) | **192** (통과 178 · 실패 14) |
| 발견(이 문서 ID 기준, 같은 원인 묶음) | **10건 — CRITICAL 1 · MAJOR 2 · MINOR 7** |
| KNOWN_ISSUES 범주라서 뺀 것 | **10묶음 · 23곳** (#1 17곳 · #2 3곳 · #3 1곳 · #4 2곳) |
| 미확인(스크립트가 판정하지 못함) | 6항목 (§5) |

**고칠 문서별 발견 수**

| 문서 (소유자) | 발견 |
|---|---|
| `docs/adr/ADR-0013` (B1) | 1 — R1-001 (CRITICAL) |
| `docs/game-design/worlds/adventure_island.md` (B3) | 2 — R1-002 (MAJOR), R1-007 |
| `docs/game-design/GAME_DESIGN.md` (B3) | 1 — R1-007 (일부) |
| `docs/adr/ADR-0020` · `wireframes/WF-11` (B4) | 1 — R1-003 (MAJOR) |
| `docs/game-design/UI_UX_SPEC.md` (B4) | 1 — R1-008 |
| `docs/architecture/DATA_MODEL.md` (A2) | 1 — R1-005 |
| `docs/architecture/ARCHITECTURE.md` (A2) | 1 — R1-006 |
| `docs/adr/ADR-0006` · `ADR-0011` (A2) | 2 — R1-004, R1-010(일부) |
| `docs/PRD.md` (A3) | 1 — R1-009 |
| `docs/quality/TEST_PLAN.md` (B5) | 1 — R1-010 (일부) |

**반박하지 못한 주장(= 스크립트로 확인해 맞았던 것)** — 깨뜨리려 했지만 깨지지 않았다.

- **ID 집합**: 블록 30(BRIEF §4 = catalog = DM §4.5 = DM §5.3 = CE §1.3, 순서까지), block_type 대응, 카테고리 8(catalog = CE §1.2 = DM §4.3 enum = UX §7.2, 순서·모양까지), 메커닉 18(BRIEF §5 = DM §6.4), 목표 7(DM §7.5 = CE §8.7), 실패 12 + 경고 4(DM §10.6 = CE §10.3·§10.4, UX §6.8·§6.9가 전부 덮음, GD §8.2 코드도 정의 안), 이벤트 16, 실행 상태 10(AR = CE), 검증 코드 22 + 12, 모듈 오류 코드 사용 588곳 ⊆ MS §3.4 정의 155개, 사용된 블록·메커닉·목표·`core.fail/warn/validate` 키 모두 정의 안.
- **스키마**: W1 12 스테이지 JSON + world.json 초안, `sky_garden`(manifest·world·stage 2·locale 2)이 DM 필드 표 검사 약 60종을 통과. **독립 L1 시뮬레이터(CE §8 + DM TP-1~TP-8)로 W1 기준 해답 29개를 다시 돌려 29/29가 `expect`와 일치**(성공 여부·실패 코드·별·블록 수·명령 수). 코인 15·보석 7, 코인은 모두 par 경로 위. `invalid/` 3개는 README의 기대 코드가 **모두 검출되고 문서에 없는 추가 오류 0**.
- **수치**: 스테이지 44(12/10/10/12 — 월드 파일 절 수·선언·GD §6·PRD·W1 kind 구성), 한도 기본값(DM = CE = ADR-0013), 별점 문구(BRIEF·GD·PRD·ADR-0018·DM), TEST_PLAN ST 벡터를 DM §7.7 식으로 재계산해 전부 일치, XP 표 = 8L(L−1), 보상 값 GD = TP = W1, **UX §4.5 해상도 14행을 §4.2 식으로 재계산해 전부 일치**, §4.3/§4.4 사각형 = ADR-0020 = WF-06, Regular TopBar·두 ControlBar 가로 배치가 간격 식과 정확히 맞음, 성능 임계(PP = ADR-0022), 메모리 1,024 MiB.
- **참조**: REQ 인용 전부 PRD 정의(498개) 안, D-0xx·ADR·OD·PRD Q-xx 전부 존재, 인용된 테스트 ID(CE §13 216 · MS MT 147 · UX-A/H · PT/BENCH) 전부 존재·합계 일치, 상대 링크·앵커 깨짐 0(미래 산출물 `phase-reports/` 제외), `§` 참조 약 4,200건 해석.
- **API**: AR에 선언된 포트·클래스 20종이 있고, CE/MS/TP/UX 재선언과의 차이는 전부 KNOWN #1(제안 문서의 옛 모양)로만 남는다. 훅 종류 3종(DM = AR), CutsceneContext.trigger 4종, 계층 표기(AR §3 표 계층 열 = 파일 경로, 다른 문서의 "(계층)" 표기·경로 모두 일치 — ADR-0004 결정 6의 "domain"은 같은 ADR 개정 줄이 application으로 정정).
- **기타**: CharacterRig 8상태(AR §9 = GD §3.3 ⊇ CE §8.10·DM §10.3), presets 값 목록(튜토리얼 대상 DM = UX §5.12, 보드 카메라 DM = UX §4.7 = GD §4.2.2, 표정 = WF-04, 앵커 = WF-03), Settings 키 사용 ⊆ DM §12.4, catalog가 DM §4.3~§4.5 규칙(출력·배치·실행 enum·슬롯·입력·키 형식·`counts_as_block`)과 BRIEF 레벨을 모두 지킴, `interacted_nothing` reason DM = CE.

---

## 2. 발견 목록

### R1-001 · CRITICAL · ADR-0013 결정 3의 무한 반복 열쇠가 `tick`을 뺀다 — D-031·DM TP-7과 반대, 구현하면 정상 프로그램을 `endless_loop`로 죽인다

- **위치**: `docs/adr/ADR-0013-execution-limits-and-time-control.md:19`
- **증거**(`MISC-D031-LOOP`):
  ```text
  ADR-0013:19 3. **무한 반복 조기 감지(`endless_loop`)**: … (프레임 스택 서명 + 변수 + `tick` 뺀 보드 상태) 열쇠를 기록하고, 같은 열쇠가 다시 나오면 즉시 종료 실패
  (demo) head 1: tick=0 cloud=solid sense_blocked=True … | head 2: tick=1 cloud=gone sense_blocked=True …
         | head 3: tick=2 cloud=gone sense_blocked=False ADR-0013 key repeats=True TP-7 key repeats=False
         → ADR-0013 key: endless_loop fired although the loop exits at this very head (false positive)
  ```
  W1 s10 구름(`period 4 · solid_ticks 2 · phase 1`) 앞에서 `repeat_until(not sense_blocked){ wait }` — "구름이 올 때까지 기다리기"라는 교과서 풀이가 3번째 반복 머리에서 거짓 양성으로 실패한다. 구름 상태는 스냅숏에 틱에서 계산된 값으로 들어가므로(DM §10.5) `tick`을 빼면 "gone, gone" 두 머리가 같은 열쇠가 된다. ADR-0013 근거 절은 "거짓 양성이 없다"고 주장하지만 구름 발판이 있으면 성립하지 않는다.
- **정본**: BRIEF D-031("무한 반복 감지 열쇠에 `tick mod 주기`"), DM §6.3 TP-7, AR §5.2 `state_key()`.
- **KNOWN과의 관계**: KNOWN #2는 **CODING_ENGINE**의 D-031 미반영(§5.9 열쇠)만 적었다. ADR-0013은 결정 기록이라 따로 남는다 — 같은 수정 묶음에 넣어야 한다. ADR-0012(같은 B1 소유)에도 구름 발판·`tick+1` 감지가 없다(모순은 아니고 누락).
- **고칠 문서**: ADR-0013 (B1) — 결정 3을 "(프레임 스택 서명 + 변수 + `ProgramWorldPort.state_key()` = 스냅숏에서 `tick`을 빼고 `tick mod L`을 넣은 것, L = 구름 발판 `period`의 최소공배수, 없으면 1)"로 고치고 개정 줄 추가. ADR-0012 결정 1·8에 TP-3·TP-5 한 줄.

### R1-002 · MAJOR · W1 s01~s03의 `x_input_limits`는 로더가 무시한다 → 튜토리얼 제한이 사라지고 "par 12/12 = 탐색 최적"이 거짓이 된다. 그대로 `palette.input_limits`로 옮기면 검증 오류

- **위치**: `docs/game-design/worlds/adventure_island.md:377`(s01), `:550`(s02), `:684`(s03) JSON, 표 `:235·:392·:565`, `:2125`, `GAME_DESIGN.md` §6 "par 12/12 = 탐색 최적"
- **증거**(`SCH-W1-R1_X_FIELD_IGNORED`, `SCH-W1-PAROPT`, `SCH-W1-INPUTLIM-MIG`):
  ```text
  s01: $.x_input_limits is ignored by the loader (R-4)          (s02, s03 같음)
  s01: par {'blocks': 2, 'commands': 2} but [('move_forward', 2)] succeeds with fewer blocks/commands
  s02: par {'blocks': 5, 'commands': 5} but [('move_forward', 2), ('turn_right', None), ('move_forward', 2)] succeeds …
  s03: par {'blocks': 6, 'commands': 6} but [('move_forward', 2), ('turn_left', None), ('move_forward', 2), ('interact', None)] succeeds …
  (그대로 승격하면) s01: input_limits move_forward.steps needs both min and max ({'max': 1})
                    s01: input_limits move_backward.steps   (move_backward가 s01~s03 팔레트에 없음)
  ```
  제한을 지키면(시뮬레이터에 `max 1` 적용) s01·s02·s03·s04·s10의 par는 전수 탐색으로 최적이 맞았다 — 문제는 데이터가 v0.3 계약 필드에 없다는 것 하나다.
- **정본**: DM §1.2 R-4(`x_` 키는 무시), DM §7.6 `input_limits`(`{min, max}` 둘 다, 키의 `block_id` ∈ `blocks` — "W1 s01~s03의 `x_input_limits` 대체", DM-GD-10 채택).
- **KNOWN과의 관계**: 범주 #1(옛 문구)에 걸쳐 있지만 INTEGRATION_LOG §5 목록에 없고, 문구가 아니라 **데이터 결함**(실행 결과·별 기준이 달라짐)이라 보고한다.
- **고칠 문서**: `adventure_island.md` (B3) — s01~s03 `palette`에 `"input_limits": {"move_forward.steps": {"min": 1, "max": 1}}`, `x_input_limits` 삭제, 표의 "입력 제한(제안) … 채택 전에는 로더가 무시" 문구와 Q-W1-02를 "채택(DM §7.6)"으로. 그러면 GAME_DESIGN §6 검증 요약이 그대로 참이 된다.

### R1-003 · MAJOR · UI 배율 하한 1.0(D-036)을 ADR-0020과 WF-11이 어긴다 — 수동 0.85("작게") 선택지가 남아 있다

- **위치**: `docs/adr/ADR-0020-puzzle-screen-layout-and-3d-view.md:21`, `docs/game-design/wireframes/WF-11_settings_parent.md:30`
- **증거**(`NUM-UISCALE-MIN`):
  ```text
  ADR-0020:21 3. **UI 배율 자동**: … clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)가 기본(설정 "자동"), 수동 0.85·1.0·1.25·1.5.
  WF-11:30  … UI 크기: [자동] [작게] [보통] [크게] [아주 크게] — … 64 논리 px가 물리 48 px 미만이 되는 선택지는 비활성
  ```
- **정본**: BRIEF D-036("UI 배율 하한 1.0"), DM §12.4 `display.ui_scale` 1.0~1.5 · 선택지 1.0·1.25·1.5(+자동) · 실제 배율 = `max(자동, 수동)`.
- **KNOWN과의 관계**: INTEGRATION_LOG §5는 UI_UX_SPEC §4.2 3항·§8·DM-UX-05만 적었다(그쪽은 제외 처리). ADR-0020·WF-11은 목록 밖이다.
- **고칠 문서**: ADR-0020 결정 3 (B4) — "수동 1.0·1.25·1.5(자동 배율 이상만 적용)" + 개정 줄. WF-11 (B4) — `[자동] [보통] [크게] [아주 크게]`, 48 px 비활성 문장 삭제. (함께: UX §4.4 "UI 배율 수동 1.0 → 물리 43 px" 행은 `max(자동, 수동)` 규칙에서는 생길 수 없다 — KNOWN #1 묶음에서 같이 지우기를 권장.)

### R1-004 · MINOR · ADR-0006 대안 표에 "v1 메커닉 17종"이 남아 있다 — 같은 ADR의 개정 줄은 "18종으로 바꿨다"고 적었다

- **위치**: `docs/adr/ADR-0006-content-modules-trust-levels-mechanic-registry-script-hooks.md:42` (개정 줄 `:61`)
- **증거**(`NUM-COUNTS`): `ADR-0006:42 | 규칙(메커닉)을 모듈 데이터로 정의 … v1 메커닉 17종은 Core로 충분. 향후 확장 ADR |`
- **정본**: BRIEF §5 / DM §6.4 — 타일 5 + 오브젝트 13 = 18.
- **고칠 문서**: ADR-0006 (A2) — 표 본문을 18종으로(개정 줄의 말대로).

### R1-005 · MINOR · DATA_MODEL 예시 값이 값 정본과 어긋난다(예시 표류 3곳)

- **위치**: `docs/architecture/DATA_MODEL.md:298`(§4.2 `repeat_times`), §11 표의 `xp_levels.json` 예, §8.1 예 `rewards.world_complete`
- **증거**(`MISC-CAT-DMEX`, `NUM-XP-DM`, `NUM-REWARD-DMEX`):
  ```text
  repeat_times.inputs.count.min: DM example 1 vs catalog 0          (CE BD-2 "0~20", 경고 repeat_zero_times가 0을 전제)
  DM example xp_required(2)=100 vs GD §7.3 = 16                      (GD: 8·L·(L−1))
  DM §8.1 world_complete ('100', '200') vs GD §7.4 / W1 world.json 100/150
  ```
- **정본**: 블록 값 = CE §1.3·catalog(DM §4 "블록별 값은 B1"), 진행 값 = GAME_DESIGN §7.3·§7.4(DM §11 "값은 B3").
- **고칠 문서**: DATA_MODEL (A2) — 예시를 정본 값으로 맞추거나 각 예 위에 "값은 설명용(정본 CE §1.3 / GD §7.3·§7.4)" 한 줄. 구현자가 §4.2 예시를 그대로 복사하면 `repeat_times(0)`이 `param_out_of_range` 검증 오류가 된다.

### R1-006 · MINOR · ARCHITECTURE 안에서 `ModuleScriptLoader.instantiate` 인수가 다르다

- **위치**: `docs/architecture/ARCHITECTURE.md:987`(§5.12.4 시퀀스) vs `:1003`(시그니처)
- **증거**(`API-LOADER`): `instantiate(module_id, script_id, &"hub_presentation") has 3 args; AR signature (module_root:String, trust_level:StringName, decl:ModuleScriptDecl, expected_hook:StringName)`
- **정본**: AR §5.12.4 GDScript 시그니처(4인수 — `trust_level`이 있어야 "builtin이 아니면 load() 안 함"을 로더가 스스로 지킨다).
- **고칠 문서**: ARCHITECTURE (A2) — 시퀀스 줄을 `instantiate(module_root, trust_level, decl, &"hub_presentation")`로. (MODULE_SYSTEM 쪽 옛 호출 모양은 KNOWN #1.)

### R1-007 · MINOR · 로컬라이즈 키가 DM §3.2 예약 영역 밖에 있다

- **위치**: `adventure_island.md:354·360·366·372·527·533·539·545`(튜토리얼), `:156·157`(업적), `:161`(꾸미기), `GAME_DESIGN.md:140`
- **증거**(`LOC-AREA`):
  ```text
  adventure_island.stage.s01.tut.1 … s02.tut.4   (DM §3.2: <module_id>.tutorial.<stage_local>.<n>)
  adventure_island.ach.world_complete.name/.desc  (DM §3.2에 <module_id>.ach.* 영역 없음)
  adventure_island.cos.hat_leaf.name              (DM §3.2에 <module_id>.cos.* 영역 없음)
  core.npc.tangly.name                            (core 예약 영역에 npc 없음)
  ```
  D-012 정정형(`<module>.stage.<local>.title`)은 문서 전체에서 지켜졌다 — 옛 형 `adventure_island.s01.title` 0건, 정규식(≥3마디)·네임스페이스 위반 0건.
- **정본**: DM §3.1(정규식·네임스페이스 — 모두 통과), §3.2(영역 표 — "영역·이름 부분은 권장"이라 MINOR).
- **고칠 문서**: `adventure_island.md`·GAME_DESIGN (B3) — 튜토리얼 키를 `adventure_island.tutorial.s01.1`로. 업적·꾸미기·Core NPC 키는 둘 중 하나: B3가 기존 영역으로 옮기거나, A2가 DM §3.2에 `<module_id>.ach.*`·`<module_id>.cos.*`·`core.npc.*`를 추가.

### R1-008 · MINOR · UX §4.4 Compact TopBar에서 ≡ → 제목 간격만 8 px (나머지는 g = 12)

- **위치**: `docs/game-design/UI_UX_SPEC.md:381`
- **증거**(`NUM-LAYOUT-CTOP`): `12+64+12=88 but title at 84`
- **정본**: UX §4.2 표(Compact 바깥 여백·간격 12), UX-R06.
- **고칠 문서**: UI_UX_SPEC (B4) — 제목 `(88,4) 516×64`로(끝 604 유지) 또는 8 px가 의도면 표에 예외로 적기.

### R1-009 · MINOR · PRD CHG-13의 일반식(평균 ≥ 목표 × 0.98)이 저사양 기준(평균 ≥ 30)과 맞지 않는다

- **위치**: `docs/PRD.md:861`(CHG-13)
- **증거**(`NUM-PERF-PRD`): `PRD CHG-13: '평균 ≥ 목표 × 0.98' → 30 FPS 목표면 29.4, PP §1.1·ADR-0022는 저사양 fps_avg ≥ 30`
- **정본**: PERFORMANCE_PLAN §1.1 · ADR-0022 결정 2(일반 58.8 = 60×0.98, 저사양 30 = 원문 "30 FPS 이상" 그대로).
- **고칠 문서**: PRD (A3) — "일반 PC 평균 ≥ 58.8(60×0.98) · 저사양 평균 ≥ 30, 둘 다 1 % low ≥ 목표 × 0.8"로.

### R1-010 · MINOR · 문서 이름 없는 `§` 참조가 자기 문서에 없는 절을 가리킨다

- **위치**: `docs/adr/ADR-0011-directory-structure.md:60` "(§10.3 표)" → ARCHITECTURE §10.3, `docs/quality/TEST_PLAN.md:746` "알려진 문제·§17" → 원문 §17
- **증거**(`REF-SEC`): `ADR-0011:60 §10.3 not a heading of any of ['OS']` · `TEST_PLAN:746 §17 not a heading of any of ['TP']`
- **고칠 문서**: ADR-0011 (A2) "ARCHITECTURE §10.3", TEST_PLAN (B5) "원문 §17".

---

## 3. 스크립트 코드 ↔ 발견 대응 (회귀 게이트용)

| 발견 | 스크립트 코드 |
|---|---|
| R1-001 | `MISC-D031-LOOP` |
| R1-002 | `SCH-W1-R1_X_FIELD_IGNORED`, `SCH-W1-PAROPT`, `SCH-W1-INPUTLIM-MIG` |
| R1-003 | `NUM-UISCALE-MIN` |
| R1-004 | `NUM-COUNTS` |
| R1-005 | `MISC-CAT-DMEX`, `NUM-XP-DM`, `NUM-REWARD-DMEX` |
| R1-006 | `API-LOADER` |
| R1-007 | `LOC-AREA` |
| R1-008 | `NUM-LAYOUT-CTOP` |
| R1-009 | `NUM-PERF-PRD` |
| R1-010 | `REF-SEC` |

---

## 4. KNOWN_ISSUES 범주라 뺀 것 — 10묶음 · 23곳

스크립트는 이것도 찾지만 `KNOWN#n`으로 따로 세고 발견에 넣지 않는다(출력의 `known-excluded=`).

| 범주 | 곳 | 내용 |
|---|---|---|
| #1 | 17 | UX §0 S-6·§6.1 `FINISHED`(AR v0.3은 ENDING·SUCCEEDED·FAILED·CLOSED) · UX §8 "수동 4단계" · CE §6.10에 `run_started` 신호 없음·`RunOptions.started_by_override`(AR에 없음) · **MS §5.2 `ModuleProbePort` 모양이 AR §5.13과 다름**(`SceneProbe`/`probe_script`/`read_import_settings` vs `SceneInspection`/`probe_hook_script`) · CE `ExecutionController.instant_run()`·`prepare()` 표기, MS `ProgramValidator.new()` · CE §6.7·MS §3.7 "HeadlessRunner + **FakeClock**"(AR: VirtualClock = 제품 코드) · CE §13.0·**TP §1.4가 `InstantPresenter`를 `tests/support/` 대역으로 적음**(AR §3.2: 제품 코드 — 그대로 만들면 `class_name` 중복, 계층 검사 R-10) · GD §8.2 `hints[].for_failures`(DM: `for_failure_codes`) |
| #2 | 3 | CE §5.9 열쇠에서 `tick` 빼기(:759) · CE BD-12(:134)·§8.4(:1184) "v1 시간 메커닉 없음" |
| #3 | 1 | UX §6.15(:899) "`sense_blocked`는 현재 틱 기준" |
| #4 | 2 | W1 `hub.collectibles`(바람방울 — 보류 3건, `adventure_island.md:169`·`sim/w1_head.md:169`) |

> 묶음 #1 중 굵게 쓴 두 곳(MS `ModuleProbePort`, TP `InstantPresenter`)은 옛 문구라도 그대로 구현하면 포트 불일치·클래스 이름 충돌이 나므로 Stage D에서 우선 처리를 권한다.

---

## 5. 미확인 (통과로 치지 않음)

| # | 항목 | 이유 |
|---|---|---|
| U1 | W1 s05~s09·s11·s12의 par 최적성 | 전수 탐색 공간이 상한(26만 프로그램)을 넘음. s01~s04·s10만 확인 |
| U2 | W2~W4 스케치의 의도 해답·`max_blocks` 필수성 | 스테이지 JSON이 없다(Phase 5 명세). 표의 `max_blocks ≥ par.blocks`만 확인 |
| U3 | 컨베이어·연료·열쇠/문·장치 의미 | 독립 시뮬레이터가 W1 메커닉(L1)만 구현 — W1에 이 메커닉이 없다 |
| U4 | `SECURITY_IMPORT_SCRIPT`(MS §3.6.2)의 API 경로 | AR §5.13 `ModuleProbePort`에 `read_import_settings`가 없다. `ModuleSourcePort.read_text`로 `.import`를 읽으면 될 것으로 보이나 AR에 명시 없음 |
| U5 | 접두 없는 `§` 참조가 다른 문서를 가리키는데 자기 문서에도 같은 번호가 있는 경우 | 해석 규칙이 관대(자기·머리말·같은 칸에 이름이 나온 문서 중 하나에 절이 있으면 통과) |
| U6 | 문장 의미 수준의 모순 | 스크립트는 이름·수치·구조만 본다 |

---

## 6. 스크립트 (재실행·회귀 게이트)

```bash
python3 docs/_shared/review/r1/run_all.py            # 전체 (약 5초)
python3 docs/_shared/review/r1/run_all.py schema api # 일부 모듈만
python3 docs/_shared/review/r1/run_all.py -v         # PASS 줄도 출력
```

마지막 줄: 발견 0이면 `R1 ALL PASS`(종료 코드 0), 아니면 `R1 FAIL: N findings (…)`(종료 코드 1). KNOWN 제외 항목은 발견 수에 들어가지 않는다. 검사기가 예외로 죽으면 그 자체가 발견(`R1-CRASH-*`)이 되어 게이트가 조용히 통과하지 않는다. 저장소에 아무것도 쓰지 않는다(`sys.dont_write_bytecode`).

| 파일 | 맡는 주장 |
|---|---|
| `common.py` | 표·코드 블록·머리말 파서, "변경 제안/이력" 절 판별(제안·이력은 계약이 아니므로 사용 검사에서 뺌), 결과 집계·KNOWN 분류 |
| `check_ids.py` | 주장 1 — ID 집합(정의끼리 같음 + 사용 ⊆ 정의), 실패 코드 표 |
| `schema_lib.py` · `check_schema.py` | 주장 2 — DM 필드 표 재구현 검증기 + 독립 L1 BoardSimulation(CE §8·DM TP-1~8) + par 전수 탐색, `invalid/` 기대 코드 대조 |
| `check_numbers.py` | 주장 3 — 스테이지 수·한도·별점·XP·보상·UI 배율·레이아웃 재계산·성능 임계·개수 |
| `check_api.py` | 주장 4 — AR GDScript 선언 파싱 → 다른 문서 재선언·`Class.method()` 사용·훅/파사드·계층 배치 |
| `check_refs.py` | 주장 5 — REQ·D·ADR·OD·Q·`§`·테스트 ID·링크 |
| `check_lockeys.py` | 주장 6 — 로컬라이즈 키 정규식·네임스페이스·예약 영역·D-012 정정형 |
| `check_misc.py` | 주장 7 — D-031 옛 규칙 잔존(+ 열쇠 거짓 양성 시연), CharacterRig 상태, presets 값 목록, Settings 키, DM 필드 경로, catalog ↔ DM §4 규칙, 이벤트 페이로드 필드·reason |

수정 후 기대: R1-001~R1-010을 고치면 마지막 줄이 `R1 ALL PASS`. KNOWN 항목을 고치면 `known-excluded=` 수가 줄어든다. 텍스트 패턴 검사라 문서를 고치는 방식에 따라 검사식 갱신이 필요할 수 있다(예: R1-005를 "설명용" 주석으로 해결하면 `NUM-XP-DM`·`NUM-REWARD-DMEX`·`MISC-CAT-DMEX`를 그 주석을 인정하도록 바꿔야 한다).

## 7. 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | 최초 작성(R1). 192 검사, 발견 10건(C1·M2·m7), KNOWN 제외 23곳 |
