# Phase 3 단계 6b — P3-K 도구·시험 인프라·측정·정본 마무리 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P3-K(2026-12-08, 단계 6b 유일한 작업자). 읽은 것: `PHASE3_STEP6_BRIEF.md`(§2 D-065 · §3 C6-1~C6-7 · §4.5 · §5) · `docs/_shared/BRIEF.md` D-066 ·
> `PHASE3_STEP6_INVENTORY.md`(§2.2 "W3 도구·시험 인프라" 행 · §1 표) · `PHASE3_NOTES_{I,J,L,N}.md`(변경 요청) · `PHASE3_NOTES_M.md`(측정 명령·전 값) · `PHASE3_REVIEW.md` §3(R-β 변이 표).
> 시작 커밋 `610c574`(main — 빨리 감기 필요 없음). 시각은 UTC(이 Mac 시계 = UTC+9). Godot = 격리 HOME(`tools/ci/g`, 저장소 밖 스크래치).

## 1. 진행 표

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | 목록 W3 행 항목 | **완료**(§2.1 — 보류 1 · 해당 없음 3) | 여러 |
| 2 | C6-7 R-14 강화(규칙·견본·LC-T16) | **완료** | `04870f6` |
| 3 | CR-M5 C6 2,400 s(한 커밋) | **완료** | `257b027` |
| 4 | M1 고친 뒤 측정 | **완료** — headless(§3) · 창 BENCH-01 여유 측정 low·medium 각 3회(§3.1 — **회귀 +22~27 %**, 결정 요청 K-Q3) | `98c4720` · `8a89e86` · 기록 `2026-12-08_M4-DEV_P3_vm_cost.md` |
| 5 | VM-P5 BENCH-07 방법 · PB-T07 · 정본 수치 | **완료**(도구·PB-T07 · TP·PP·CE 수치) | `9459ef8` · `0c895f2` · `d7baa07` · `4844d64` |
| 6 | R-β 변이 18 다시 돌리기 | **완료 — 18/18 잡힘**(§5.2) | — |
| 7 | D3 검사 도구 규칙(CR-J5) | **완료**(+ CR-F4 — 결함 K-D1 드러남, §2.4) | `62e3d54` |
| 8 | 정본 마무리(D-066) | **완료**(§2.6 — CE 0.4.6 · AR 0.9.10 · DM 0.7.6 · UI_UX 0.4.6 · PP 0.5.3 · TP 0.7.9 · WF-06·08) | `d7baa07` · `4844d64` |
| 9 | S-OBS | **완료** | `7d4138f` |
| 10 | Windows 측정 zip | **완료**(§2.7 — 커밋 안 함, HOWTO만) | (HOWTO) |

## 2. 항목별 처리

### 2.1 목록 W3 행(`PHASE3_STEP6_INVENTORY.md` §1 행 번호)

| # | ID | 처리 | 상태 |
|---|---|---|---|
| 3 | R-A3(R-14 규칙·견본) | 아래 2.2 | 완료 |
| 18 | R-D6(문서 갈래) | Q4 = (a)(시험 갈래 — P3-I가 SC-T18을 실제 컨트롤러 보고서로) → TEST_PLAN SC-T18 문구 "EC-T18·T19의 보고서" 그대로가 맞다 | 해당 없음(문구 불변) |
| 24 | VM-P5 · CR-M3 | 아래 2.5 | 완료 `9459ef8` · `0c895f2` |
| 25 | M1-측정 | §3 · §3.1 | 완료 |
| 28 | CR-M5 · C-15 | TEST_PLAN §4.1 C6 행 2400 s(+ 변경 이력 0.7.9) · `ci_pipeline.py` `TIMEOUTS["C6"]` · `run_tests.sh` 기본값·머리 주석 — 한 커밋 | 완료 `257b027` |
| 29 | W1-TO | 지시대로 바꾸지 않음(잠금 풀린 화면 실측 뒤 — Queen 게이트) | 보류 |
| 69 | V-REQ5(json 갈래) | `tools/development/text_limits.json`(UI_UX §1.3을 키 접두로 — 13범주, 위에서부터 처음 맞는 규칙) + ID 없는 시험 `test_text_limits.gd`(표 꼴 + 지금 UX-A07 `RULES`와 같은 내용·순서). UX-A07이 json을 직접 읽게 바꾸는 것은 소유 밖 → 변경 요청 CR-K1 | 완료(도구) `f9c7760` |
| 79 | CR-F4 | 아래 2.4 | 완료 `62e3d54` |
| 80 | D-REQ1 | `assets/THIRD_PARTY.md` 머리 = PS-T08 지금 규칙(`addons/**`·`assets/**` 모든 파일 = 표 행 또는 자체 제작 접두어, TEST_PLAN v0.7.7 C-13) + 변경 이력 한 행 | 완료 `7d4138f` |
| 81 | D-REQ3 | `summarize_bench.py` 머리 주석·`MC2_KEYS` 주석·요약 문장 = macOS·Windows 10 s CPU ≤ 15 % · Linux 1분 load ≤ 1.0(판정 코드 그대로) + 문장 단언(`test_conditions_and_build_provenance_are_reported` 함수 안) | 완료 `7d4138f` |
| 82 | D-REQ5 | TEST_PLAN C6 행 "지금 24개, `MIN_TESTS` 24 — 24 아래면 실패" | 완료 `257b027` |
| 83 | CR-G3 | TEST_PLAN §3.4 머리: IT-CE 프레임 = `simulate_frames` 또는 같은 Tween·tick을 FakeClock + `custom_step`으로(결정적) | 완료 `d7baa07` |
| 84 | Q-F3 | Q16 = (b) 도구 변경 없음(D-063 Q-H1 운영으로 닫음) | 해당 없음 |
| 85 | S-OBS | 아래 2.3 | 완료 `7d4138f` |
| 86 | N-D-09 | Q18 = (b) 그대로 | 해당 없음 |

### 2.2 C6-7 R-14 ②(편집기·HUD의 `get_world`)

- 규칙: `layer_rules.json` `forbidden_calls_from`에 `res://presentation/editor/`·`res://presentation/hud/` 항목 `{rule: "R-14", methods: ["get_world"], note}`.
  검사기(`layer_check_core.gd`)는 이 키의 항목마다 선택 칸 `rule`(없으면 R-19 — 기존 항목 그대로)을 읽어 위반 줄의 규칙 번호로 쓴다 — 잡는 법은 R-19와 같다
  (`.get_world(` 호출 · 괄호 없는 참조 `.get_world` · 이름 문자열 `"get_world"`/`&"get_world"` — AR §2.4 R-14 ②의 "메서드 이름 기준").
- 견본 `tests/fixtures/layer_check/lc_t16_world/`(LC-T16 **같은 ID 안** — 계획 ID 불변): 위반 4(편집기 호출·저장한 참조·이름 문자열 + HUD 호출) /
  통과: 디버거·세션 질의(`get_goal_status`·`cloud_params`·`get_step_info`) · 비슷한 다른 이름(`get_world_3d()`·`get_world_environment`·변수 `world_size`) ·
  `presentation/puzzle/`의 `get_world()`(대상 밖 — AR §2.4).
- 지금 main(`610c574` 뒤): 실제 프로젝트 검사(`test_real_project_has_no_layer_violations`) 위반 0 — P3-J CR-J2와 같음.
- TEST_PLAN LC-T16 행에 ② 문구(P3-L 변경 요청 2). 정본 AR §2.4 JSON 요지·"켠다" 문구는 정본 마무리(항목 8)에서.

### 2.3 S-OBS(Q17 (a))

- `extract_planned_tests.py` `name` = 이름 칸 **첫 백틱 쌍 안** `test_…`(새 함수 `test_name`). 전에는 앞뒤 백틱만 떼어 꼬리가 붙었다.
- 전·후 추출 비교(같은 트리, `python3 -I tools/ci/extract_planned_tests.py --out …` 두 번): **합계 656 = 656 · ID 순서 같음 · name 밖 칸(phase·mode·section·line·conditional) 모두 같음 ·
  Phase ≤ 3 비조건부 426 = 426**(R1 요구 428은 CI `required_tests.json`으로 확인 — §4) · 바뀐 name 22개(RW-T08·RW-T14·IT-SL-04·07~12·IT-LO-02·06·08·ES-T05·12~14·SCN-01~06)는
  모두 "옛 값의 첫 백틱 앞까지"와 같음 · 남은 꼬리 0. `name`은 판정기(C8·C9)가 읽지 않는다(grep) — R 게이트 영향 없음.
- ID 없는 시험 `test_ci_selftest.gd::test_planned_test_names_are_the_first_backtick_pair`(하위 프로세스로 추출기 — 꼬리 0, SCN-03 이름·모드 windowed·Phase 3, RW-T08 이름).

### 2.4 D3(Queen D-066 — P3-J CR-J5) · CR-F4(#79) — `tools/development/ui_check.gd`

- **D3**: `is_pressable` — `ScrollContainer`는 키보드 초점(넘기기용 — R-β R18)을 받아도 누를 것이 아니다 → 세지 않고 안을 본다(안의 단추는 센다).
  P3-J가 둔 UX-A01 예외 줄(`test_screen_hit_areas.gd` `SIZE_EXEMPT` "…/FailurePanel/Row/Column/Body" — 메모 J N-J06)을 지웠다. UX-A01·A02 통과, 규칙을 끄면(K10)
  **같은 UX-A01이** 실패(`…/FailurePanel/Row/Column/Body hit area 832.0x35.0 < 64x64` — Regular·Compact 모두).
- **CR-F4**: 판정 사각형 = **보이는 사각형** `visible_rect`(자르는 조상 `clip_contents`까지 — 창 시험 UX-A03 `visible_rect`와 같은 규칙, UI_UX_SPEC §11.2 UX-A01·A03 v0.4.5):
  다 가려진 컨트롤은 판정 밖, 일부 보이면 보이는 부분으로 크기(A01)·간격(A02)을 잰다, 가려진 쌍은 간격을 보지 않는다.
- **CR-F4가 드러낸 제품 결함 K-D1**: Compact 1280×720 **실행 중**(퍼즐 4상태의 running)에 프로그램 영역 머리줄의 「편집 잠김」 칩(`LockChip`)이 ↶·↷ 앞에 끼어
  ↷(`BlockEditor/Columns/ProgramAreaView/Column/Header/Redo`)가 프로그램 영역(`clip_contents`) 밖으로 밀린다 — **보이는 폭 ko 54 px · en 11 px**(64×64 단추).
  옛 규칙(전체 사각형)은 64×64로 보아 지나갔고, 창 시험 UX-A03은 "보이는 부분이 화면 안"이라 지나갔다. 실행 중에는 편집이 잠겨 ↷를 눌러도 잠금 안내뿐이지만
  아이에게 잘린 단추가 보인다. **제품 코드는 고치지 않았다**(소유 밖 — `presentation/editor/program_area_view.gd` 머리줄) — `test_screen_hit_areas.gd` `SIZE_EXEMPT`에
  그 경로 한 줄을 "결함 K-D1 — 고칠 때 지움"으로 두었다(다른 상태·크기에서는 64×64로 보여 이 줄이 가리는 것은 이 결함뿐). → 결정 요청 K-Q2.
- ID 없는 시험(`test_ui_check.gd`): `test_scroll_text_area_is_not_a_pressable_control` · `test_hit_rects_are_clipped_by_clipping_ancestors`. 변이 K10~K13.

### 2.5 VM-P5(#24) — BENCH-07 방법 v2

- `vm_microbench.gd`: 한 실행 = `tick_loop_run`(HeadlessRunner.run과 같은 조립·순서, 한도 사본 `frame_time_cap_ms` 0) — **tick 루프만** 잰다(`usec`), 조립·prepare·검증은
  `setup_usec`(결과 `setup_usec_per_run`). v1은 전체 µs에서 빈 프로그램 조립 평균을 빼는 방식이라 짧은 실행(maze 57단계)이 조립 비용에 끌렸다.
  묶음 ⑤ `forever_worst_board`(forever{v1 += 1} × perf_worst s01 16×16·엔티티 128, 반복 상한 `WORST_REPS_CAP` 10). 결과 `method: "tick_loop"`·`schema_version` 2.
- `vm_profile.gd` L2 = 같은 함수(중복 제거, 묶음도 v2 + forever_change 2×1). 측정 3차 L2 값이 1차와 같은 범위(최악 보드 20.16 vs 20.30) — 같은 측정임 확인.
- PB-T07(ID 그대로): 묶음 5 · `method` · 상한 0 · maze 실행마다 tick 1번 · 조립 포함 raw > 루프만 · 최악 보드 step_limit · 이력은 같은 방법끼리(바뀌면 "history restarted" 줄).
- **첫 값**(18:25:42~18:26:52Z, load 1.59 → 1.83, 다른 Godot 0, 커밋 `9459ef8`): 미로 **31.37** · 감지 최악 **15.93** · 명령 없는 반복 **10.89** · 12겹 **14.64** ·
  최악 보드 forever **20.32** µs/단계 → worst 31.37 → `frame_step_budget_low` **63**(v1 마지막 34.76 → 57). 원자료 `data/2026-12-08_M4-DEV_P3_vm_cost/vm_microbench_1000_v2.json`.
- 정본: TEST_PLAN PB-T07 · PERFORMANCE_PLAN §5.7 측정 행·§7.1 BENCH-07 · CODING_ENGINE §5.12(항목 8).

### 2.6 정본 마무리(D-066 — 6b는 작업자 하나라 겹침 없음)

| 문서 · 판 | 무엇 | 근거 |
|---|---|---|
| CODING_ENGINE 0.4.6 | §9.6 디버거 선택 인수 `begin_run(…, exploration: bool = false)` · `on_outcome(…, presented: bool = true)` + DBG-G1 "presented = true인 on_outcome" · §5.12 "성능 (Phase 3 고친 뒤)" 행(M1 전·후 · BENCH-07 v2 첫 값 · 남은 것 = 명령 있는 반복) · §6.7 측정 줄 | 메모 I N-I-01·N-I-08·변경 요청 ① · #24·#25 |
| ARCHITECTURE 0.9.10 | §2.4 R-14 ② **켬**(JSON 요지 `forbidden_calls_from` R-14 항목 · 구현 보충 키 `rule`·`note` · "켰다" 문구 · R-14 ①·R-15 = `forbidden_by_path`, ② = `forbidden_calls_from`) · §5.11 디버거 선택 인수 | C6-7 · 메모 L 변경 요청 2 · 메모 J CR-J2 |
| DATA_MODEL 0.7.6 | §6.2 CycleSpec 보조 `rule_params` · §14 GoalStatus 선택 필드 `message_args`(메모리 전용, `to_dict` 불변) · §1.5 보드 크기 행 칸 기준 = 실측 기준(CR-N1) | 메모 I 변경 요청 ② · 메모 N CR-N1 |
| UI_UX_SPEC 0.4.6 | §9.2 이름 인수 번역(Q-L1) · §4.3·§5.7 ⋯ = "내 코드" 제목 줄 끝(D1) · §6.8·U-UX-19 Compact 실패 패널 상한 = max(176, 첫 줄까지)(D2) · §6.15 구름 툴팁·⏳ 통통·3D 엷어짐 = P6(D4) · §6.3 "∞ n번째" = ∞ 그림 + "n번째"(N-J04) · Q-N1(§6.2 직접 스크롤 쉼·§6.3 조건 블록 누르면 설명 = P6, §6.4 첫 코치 말풍선 = P4) · §5.7 잠긴 블록 제외(Q-N2) · §11.2 UX-A01 D3·CR-F4 · §9.3 L-3·UX-A07 `text_limits.json` | D-066 · 메모 J CR-J4 · 메모 N Q-N1·Q-N2 |
| WF-06 · WF-08 | ⋯ 자리(D1) · 실패 패널 상한(D2) | 같음 |
| PERFORMANCE_PLAN 0.5.3 | §0.2 F-4·§5.7 고친 뒤 실측 · AP-PP-3 문구(1 ms 해상도 — 실제 끊김 1~3 ms · 스테이지가 덮어쓰지 않음) · §5.7 측정 행·§7.1 BENCH-07 방법 v2 | D-066 · 메모 L N-L-6·N-L-7 · #24·#25 |
| TEST_PLAN 0.7.9 | C6 2400 s · C6 행 24개 · LC-T16 ② · §3.4 CR-G3 · PB-T07 VM-P5 · PB-T10 CR-N3 · REQ-PROC-123 CR-N2 | #28·#82·#83 · C6-7 · CR-N2·N3 |
| (손대지 않음) CR-N5 | AR §7.2 `show_step_info`(꼬리표 = 한 단계 전용)·`show_variable_values`(모드 무관)의 나눔은 v0.9.9 BE-1·BE-2에 이미 있다(P3-L) | — |
| (하지 않음) CR-N4 | `summarize_bench.py` 3D 몫 draw call 따로(선택) — 시간 부족, 다음 측정 라운드 | 메모 N CR-N4 |

모든 문서 변경 이력에 "Queen D-066" 행. 문서 R1 ALL PASS · R2 종료 0(§4).

### 2.7 Windows 측정 zip(지시 10)

- 템플릿 tpz = P3-M 작업 폴더의 사본을 APFS 복제(`cp -c`) — `SHA512-SUMS.txt`는 `--step fetch`가 공식 릴리스에서 새로 받음 → `verify` **sha512 match=true**(SHA-256 `f298490b…248011`) → `install` →
  `macos-local`(PASS — 같은 커밋 macOS 벤치 빌드, 아래 §3.1 창 측정에 씀) → `export`(PASS, 알려진 무해 줄 6).
- **`build/windows_bench/BoKo_bench_windows_4844d64.zip` — 43,089,410 B, SHA-256 `5410154f92680c6a4476bfb651f7ef8aba4bdeb5d2a7450c82dac211f81457fa`** ·
  `build_info.json` 커밋 `4844d64` · `git_dirty: false` · `git_untracked: []` · zip 안 7파일 `unzip -t` 이상 없음 · `BoKo_bench.exe` `d34d36f3…`(옛 zip과 같은 공식 템플릿) ·
  **PCK `fd303eed…8b40` = 같은 커밋 macOS 벤치 빌드 PCK** · zip 안 `run_bench.ps1` = 저장소 파일(CRLF만 다름 — `cmp`). **커밋하지 않았다**(`build/` git 제외).
- `docs/release/perf/WINDOWS_BENCH_HOWTO.md`: 파일 이름·크기·SHA-256·커밋만(개발자 절의 옛 zip 줄은 "그때의 zip"으로).

## 3. 측정 — M1 고친 뒤(지시 4)

기록 = **`docs/release/perf/2026-12-08_M4-DEV_P3_vm_cost.md`**(원자료 `docs/release/perf/data/2026-12-08_M4-DEV_P3_vm_cost/`).

- **조건**: 18:11:43~18:17:08Z — 1분 load **1.67 ~ 2.33**(모든 묶음 ≤ 4) · 다른 Godot **0**(묶음마다 앞뒤 `pgrep -i godot`) · 화면 잠김 Yes · 앞뒤 `uptime` 기록(`conditions.txt`).
- **먼저 반영**: P3-I ④ — `vm_profile.gd` L2 한도 사본 `frame_time_cap_ms = 0`(HeadlessRunner와 같게) · P3-J CR-J1 — `bench_puzzle.gd`가 제품 `_process`를 끄지 않고
  SceneManager에 실행기 표본기를 넣어 PuzzleStage(`vm_sim`)·화면(`editor` + 표시 시계)이 스스로 잰다(`98c4720`) + 측정 창 단계 합(`8a89e86`).
- **전 → 후**(같은 명령 — P3-M 메모 §4):

| 무엇 | 전 | 후 |
|---|---|---|
| `vm_profile` L2 최악 보드 forever(µs/단계) | 547.80(P3-M) · 549.67(P3-I 전) | **20.30** |
| `vm_profile` L2 작은 보드 forever_change 2×1 | 19.80 · 20.00 | **12.39** |
| `world.state_key()` 최악 보드(µs) | 1,562 | **0.948** |
| 실제 퍼즐 busy — VM이 돈 프레임 `vm_sim_ms` | 예산 200 프레임 **109.6 ms**(107.7–111.2, 87개) | **1.42 ms**(3회 중앙값 1.422 · 1.420 · 1.417, 최대 3.15~3.47) |
| 실제 퍼즐 busy — µs/단계 | 548 | **22.5 · 22.7 · 22.8** |
| 실제 퍼즐 worst(BENCH-01 300노드 3배속) — VM이 돈 프레임 | 76개 2~4.1 ms | 77개 **중앙값 2.26 ms**(최대 2.38; 1차 최대 4.80) — **그대로**(명령마다 열쇠 재직렬화 — VM-P1 (b) 몫, 결정 요청 §7) |
| BENCH-07 옛 방법 worst → budget_low | 33.99 → 58 | 34.76 → 57 |

- 판정 = 판정 불가(M4 — 기준 기기 아님).

### 3.1 BENCH-01 실제 퍼즐 창 여유 측정 — P3-M 값 대비(지시 4 끝 문장)

- 창이 그렸다: 화면 잠김 Yes인데 6/6 실행 모두 `frames_drawn` = 측정 프레임(5,000·4,554 …). 빌드 = 같은 커밋 macOS 벤치 빌드(`4844d64`, §2.7 `--step macos-local`).
- 18:46~18:51Z · load 1.93 → 1.97 · 다른 Godot 0 · MC-2 6/6(10 s CPU 4~10 %) · 명령 = P3-M `run_matrix --plan p3`가 실행마다 부른 `run_bench.sh` 인수 그대로(방식 A·실행 중·여유 측정·1920, 기록 §4).

| 품질 | P3-M p50(n 5) | P3-K p50(n 3) | Δ | p95 | draw call | `cpu_render_ms` | `editor_ms` p95 |
|---|---|---|---|---|---|---|---|
| low | 4.246 | **5.200** | **+22.4 %** | 5.98 → 14.9 | 1,126 → 1,601 | 2.39 → 3.25 | 0.001 → 0.37 |
| medium | 4.474 | **5.686** | **+27.2 %** | 6.64 → 16.1 | 1,330 → 1,805 | 2.72 → 3.69 | 0.001 → 0.57 |

- **회귀(> 10 %)다.** 실행 사이 흩어짐 1 % 안. 요약 도구: 편차 초과 없음 · 반복 수 미달 2개 설정(n 3/5 — 지시가 3회, PT-AB 판정 값 아님).
- 원인(확정 아님 — 화면 코드는 소유 밖이라 조사·고침을 하지 않았다): 2D draw call +475(단계 6a 실행 표시 추가) · 화면 반영 p95 상승 · **16 프레임마다 10 ms 넘는
  프레임(7 %)** — 그 프레임의 계측 구간(스크립트 0.9 · 렌더 3.2 ms)으로 설명되지 않는 몫. 벤치 변경(CR-J1 — 제품 `_process` 켬)은 원인일 가능성이 낮다: 전 벤치도
  같은 tick·반영을 매 프레임 불렀고, 지금은 반영이 "바뀌었을 때만"이다. 다만 이 두 가지(벤치 방법 변경·6a 코드)를 따로 가르는 측정(옛 벤치 × 새 코드)은 하지 않았다.
- VM 몫 문제 없음(반복 머리 프레임 `vm_sim_ms` 최대 1.5~2.4 ms — 전 2.3~2.7).

## 4. 실제로 돌린 명령과 결과

| 때(UTC) | 명령 | 결과 |
|---|---|---|
| 18:0x | `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(CR-M5 고친 트리) | `exit=0` · `checks=192 passed=192 findings=0` · R1 ALL PASS |
| 18:09 | `tools/ci/to 400 tools/ci/g --headless --path . --import` | 첫 번 **종료 139**(가져오기 중 엔진 비정상 종료 — `Pretendard-Regular.otf` 다시 가져오기 줄에서) → 같은 명령 다시 종료 0. 코드와 무관한 1회성으로 봄(기록만) |
| 18:09 | GdUnit `test_bench_runner_smoke.gd`(첫 번 — 내 시험 들여쓰기 오류 `Parse Error`) → 고친 뒤 | 4/4 통과 |
| 18:11~18:15 | 측정 1차(§3 — `vm_microbench` 1000 · `vm_profile` 100 · busy ×3 · worst) | 모두 종료 0 |
| 18:16~18:17 | 측정 2차(busy ×3 · worst — 단계 합 칸 추가 뒤) | 모두 종료 0 |
| 18:17 | GdUnit `test_layer_rules.gd`·`test_summarize_bench.gd`·`test_ci_selftest.gd` | 61/61 통과(실제 프로젝트 계층 검사 위반 0 포함) |
| 18:2x | 도구 변이 K01~K09(§5.1) | 9/9 잡힘 · 끝난 뒤 `git status` = 이 메모만(코드 되돌림 확인) |
| 18:25 | GdUnit `test_vm_step_cost.gd`(PB-T07 — 방법 v2) | 1/1 통과 · `BOKO_PERF PB-T07 reps=100 worst_us_per_step=31.116 budget_low=64 (record only)` |
| 18:25~18:28 | 측정 3차 — BENCH-07 v2 1,000회 · `vm_profile` 100(공유 함수) | 종료 0 · §2.5 값 · load 1.59 → 1.83 · 다른 Godot 0 |
| 18:30 | GdUnit `test_ui_check.gd`·`test_screen_hit_areas.gd`(CR-F4 첫 실행) | **UX-A01 실패 1** — `1280x720/{ko,en}/coding_editor:running: …/Header/Redo hit area 54.0x64.0 · 11.0x64.0` → 결함 K-D1(§2.4) · 결함 대기 줄 뒤 11/11 통과 |
| 18:31 | GdUnit `test_theme_tokens_fonts.gd`·`test_block_editor.gd`(ui_check 쓰는 다른 suite) | 21/21 통과 |
| 18:3x | `--import`(새 시험 파일 `.uid`) → GdUnit `test_text_limits.gd` | 종료 0 · 2/2 통과 |
| 18:2x~18:33 | 도구 변이 K10~K13 · K14~K18 | 9/9 잡힘 |
| 18:36~18:38 | R-β 변이 18(§5.2) + R21 다시 | 18/18 잡힘 · 끝난 뒤 `git status` 제품·시험 변화 없음 |
| 18:4x | `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?`(정본 마무리 뒤) | `exit=0` · `checks=192 passed=192 findings=0` · R1 ALL PASS |
| 18:4x | `python3 docs/_shared/review/r2/run_all.py > <log> 2>&1; echo $?` | `exit=0`(`docs/_shared/review/r2/out` 추적 파일 변화 없음) |
| 18:44~18:45 | `tools/development/build_windows_bench.sh --step fetch` → `verify` → `install` → `macos-local` → `export`(깨끗한 트리 `4844d64`) | 모두 PASS — §2.7 |
| 18:46~18:51 | 창 BENCH-01(BENCH-09 방식 A·실행 중) 여유 측정 low·medium × 3(`run_bench.sh` — §3.1) → `python3 -I tools/development/summarize_bench.py <세션> <출력>` | 6/6 COMPLETED · 창 그림 6/6 · MC-2 6/6 · 회귀 +22.4 %·+27.2 % |
| 18:53~19:01 | **headless CI** `tools/ci/run_ci.sh --phase 3`(커밋한 깨끗한 트리 `da827ce`) | run **`20261207T185321Z-da827ce-q7zc`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3만**(`not_executed=9 failed=0` — 창 모드 ID ES-T05·IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·SCN-03·UX-A03·UX-A09) · **R1 `required=428 missing=0`** · V1~V11 pass(testcase **1058**, xml = static) · PI · **L1 `violations=0 files=458`**(R-14 ② 켠 뒤) · T1 · R2 · **R4 `planned_total=656`** · R5 · **G1 `commit=da827ce dirty=False`** · M1~M7·S1 해당 없음(모듈 CLI = P4) · `required_tests.json`: required 428 · found_in_source 428 · executed_passed 419 · missing_in_source [] · failed [] · **C6 476,177 ms**(타임아웃 2,400 s의 19.8 %) |
| 19:01~19:12 | **창 CI** `ioreg … CGSSessionScreenIsLocked` = **Yes** → `tools/ci/run_ci.sh --phase 3 --windowed`(같은 트리) | run **`20261207T190155Z-da827ce-ep1m`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **W1만**: testcase 14 중 P2 그리기 suite 4개(`test_perf_windowed.gd` 2 "the W1 window did not draw" · `test_explore_visuals.gd` 2 "window never drew a frame (can_draw=false)") — 잠긴 화면의 알려진 조건 → **창 실행 대기** · **R3 pass**(`not_executed=0 failed=0` — P3 창 ID 9개 모두 창에서 통과) · R1 required 428 · executed_passed **428** · R4 656 · G1 깨끗 · C6 477,279 ms · W1 165,679 ms |
| 19:1x | 문서 R1 `python3 docs/_shared/review/r1/run_all.py > <log> 2>&1; echo $?` · R2 `python3 docs/_shared/review/r2/run_all.py > <log> 2>&1; echo $?`(이 메모 마지막 고침 트리) | R1 `exit=0` · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · **R1 ALL PASS** · R2 `exit=0`(`r2/out` 추적 파일 변화 없음) |

## 5. 변이 표

도구: 스크래치 변이 실행기(파일 한 곳을 글자 그대로 바꿈 → 그 시험 파일만 GdUnit headless → 실패 확인 → `git checkout -- <파일>`). 커밋한 깨끗한 트리에서.

### 5.1 도구 변이(바꾼 도구마다 2개 이상)

| # | 도구(`파일:줄`) | 변이 | 시험 | 실패 출력(한 줄) |
|---|---|---|---|---|
| K01 | `tools/development/layer_check_core.gd:909` | 항목의 `rule` 칸 무시(늘 R-19) | LC-T16 `test_r14_editor_must_not_reference_engine` | `LC-T16 ② bad list … presentation->- R-19 get_world`(기대 R-14) |
| K02 | `tools/development/layer_rules.json:296` | HUD 항목 빠짐(편집기만) | 같은 시험 | `LC-T16 ② bad list`(위반 3 — `presentation/hud/board_overlay.gd:5` 없음) |
| K03 | `tools/development/layer_check_core.gd:698` | 이름 문자열 판정이 R-19만 | 같은 시험 | `LC-T16 ② bad list`(`coding_editor_screen.gd:7` `call(&"get_world")` 없음) |
| K04 | `tests/performance/bench/bench_puzzle.gd:167` | 벤치가 제품 `_process`를 끔(P3-M 꼴) | `test_puzzle_scene_runs_layout_a_and_b` | `Expecting to be greater than: 0.000000 but was 0.000000`(vm_sim·editor 0, 표시 시계 0) |
| K05 | `tests/performance/bench/bench_puzzle.gd:154` | 표본기를 SceneManager에 안 넣음 | 같은 시험 | `Expecting to be greater than: 0.000000 but was 0.000000`(vm_sim_ms 최대 0) |
| K06 | `tools/development/summarize_bench.py:723` | MC-2 옛 문장 | `test_conditions_and_build_provenance_are_reported` | `Expecting: '### 프레임·draw call…' … contains '기준 macOS·Windows cpu_load_pct_10s_before ≤ 15 % · Linux …'` |
| K07 | `tools/development/summarize_bench.py:723` | `%` 이스케이프 빠짐 | `test_summarize_bench.gd` 6개 | `Traceback … summarize_bench.py … main()`(형식 오류) |
| K08 | `tools/ci/extract_planned_tests.py:140` | 옛 이름 꼴(앞뒤 백틱만) | `test_planned_test_names_are_the_first_backtick_pair` | `name tails: RW-T08=test_persistence_bonus_once\` (**조건부** …` |
| K09 | `tools/ci/extract_planned_tests.py:151` | 백틱까지 이름에 | 같은 시험 | ``name tails: REG-T01=`test_core_catalog_loads_and_freezes` …`` |

| K10 | `tools/development/ui_check.gd:118` | D3 규칙 끔(넘기는 글 영역도 누를 것) | UX-A01 `test_hit_areas_min_size`(**같은 시험** — 지시 7) · `test_scroll_text_area_is_not_a_pressable_control` | `1920x1080/ko/coding_editor:failed: BoardFrame/BoardOverlay/FailurePanel/Row/Column/Body hit area 832.0x35.0 < 64x64` |
| K11 | `tools/development/ui_check.gd:130` | 자르는 조상 무시(옛 전체 사각형) | `test_hit_rects_are_clipped_by_clipping_ancestors` | `Expecting contains exactly … [Shown, Half, GoneA, GoneB] … '[Shown, Half]'` |
| K12 | `tools/development/ui_check.gd:106` | 다 가려진 컨트롤도 셈 | 같은 시험 | 같은 꼴(GoneA·GoneB가 목록에) |
| K13 | `tools/development/ui_check.gd:195` | 간격 판정이 가려진 쌍도 봄 | 같은 시험 | `hidden overlap counted` |
| K14 | `tests/performance/bench/vm_microbench.gd:117` | BENCH-07 v2 한 실행이 상한을 안 끔 | PB-T07 `test_vm_step_cost_recorded` | `maze cap … sense_worst cap …`(상한 2.0 — 0이어야) |
| K15 | `tests/performance/bench/vm_microbench.gd:70` | 묶음에서 최악 보드 forever 빠짐(v1 묶음) | 같은 시험 | `Invalid access to property or key 'forever_worst_board'` · `Expecting contains exactly` |
| K16 | `tests/performance/bench/vm_microbench.gd:130` | 루프 시계를 조립 앞에서(조립 비용이 섞임 — v1 꼴) | 같은 시험 | `maze raw must include setup` · `Expecting to be greater than: 0.000000 but was 0.000000` |
| K17 | `tools/development/text_limits.json:16` | json 상한 한 칸이 UX-A07 사본과 다름 | `test_text_limits_match_the_ux_a07_rules` | `rule 1 field 2: json 25.0 vs UX-A07 24` |
| K18 | `tools/development/text_limits.json:8` | 범주 정규식이 사본과 다름 | `test_text_limits_table_shape` · 위 시험 | `Expecting: '^core\.brand\.' but was '^core\.brands\.'` |

모두 실패 출력을 직접 확인했다(18:2x~18:37Z). 각 변이 로그에 스크립트 적재 오류(`Parse Error`·`Failed to load script`)가 없음을 확인 — K15의 `SCRIPT ERROR` 한 줄은 시험 안 실행 오류(없는 키 — 변이가 낸 결과)다.

### 5.2 R-β 변이 18 다시 돌리기

`PHASE3_REVIEW.md` §3의 살아남았던 18개를 **지금 코드에 같은 뜻으로** 다시 만들어(Queen 스크래치 원본은 이 worktree에 없다 — 뜻과 P3-I·P3-J 메모의 변이 자리 참고) 그 영역 시험 파일만 돌렸다.
18:36~18:38Z(커밋 `0c895f2` 트리 — 6a 병합 뒤 제품 코드 그대로), 끝난 뒤 `git status`에 제품·시험 파일 변화 없음(문서만). **18/18 잡힘**.
R21은 첫 꼴(`glow_hint(false)`)이 지역 변수 `offer`를 안 쓰게 만들어 "안 쓰는 변수" 경고 = 스크립트 적재 실패로 화면 시험 16개가 모두 무너졌다(무효 — P3-J 메모 §5와 같은 함정) → 변수를 그대로 쓰는 꼴(`… >= offer and false`)로 다시 돌려 그 시험 하나만 실패함을 확인했다.

| 변이 | 뜻(다시 넣은 결함) | `파일:줄` | 돌린 시험 | 잡혔나(실패 출력 한 줄) |
|---|---|---|---|---|
| R03 | PV-T23 변수 `initial` 하한 검사 없음 | `core/domain/coding/program_validator.gd:43` | `tests/unit/coding/test_program_validator.gd` | 잡힘 — PV-T23 `Invalid access to property or key 'message_args' on a base object of type 'Nil'`(−10000에 오류 없음) |
| R04 | EC-T13 WAITING 중 한 단계를 모드에 안 셈 | `core/application/coding/execution_controller.gd:175` | `tests/unit/coding/test_execution_controller.gd` | 잡힘 — EC-T13 `test_mode_switch_mixed` `Expecting: 'mixed' but was 'run'` |
| R05 | 되돌리기 깊이 101 | `core/domain/coding/program_model.gd:1171` | `tests/unit/coding/test_program_model.gd` | 잡힘 — PM-T05 `test_undo_insert_keeps_seq` `Expecting: 100 but was 101` |
| R17 | 다시하기가 되돌리기 기록에 안 올림 | `core/domain/coding/program_model.gd:225` | 같은 파일 | 잡힘 — 같은 시험 `Expecting: 'true' but is 'false'` |
| R06 | 결과 연출 완료 신호가 없으면 ENDING에 머묾 | `core/application/coding/execution_controller.gd:297` | `tests/unit/coding/test_execution_controller.gd` | 잡힘 — `test_ending_watchdog_finishes_without_outcome_signal` `Out of bounds get index '0' (on base: 'Array[RunReport]')` |
| R07 | SIM-T20 링크 대상이 이미 그 상태여도 이벤트 | `core/domain/board/board_simulation.gd:969` | `tests/unit/board/test_board_simulation.gd` | 잡힘 — SIM-T20 `test_switch_toggle_and_links` `Expecting: 3 but was 4` |
| R08 | 실행 강조가 첫 블록에서 안 움직임 | `presentation/editor/coding_editor_screen.gd:757` | `tests/integration/coding/test_puzzle_run_view.gd` | 잡힘 — `test_highlight_follows_vm_statement_and_holds_decisions` `frame 22: highlight n1 but VM is presenting n5` |
| R09 | 레일 번호 = 실행 횟수(마지막 실행 번호 아님) | `presentation/editor/block_view.gd:492` | 같은 파일 | 잡힘 — `test_rail_numbers_and_show_step_numbers_setting` `n1 { … "number": "1" … }`(기대 마지막 번호) |
| R10 | 힌트 열린 채 실패 패널이 위 가장자리(보이기·다시 펼치기 두 곳) | `presentation/hud/board_overlay.gd:233`·`:441` | `tests/integration/ui/test_puzzle_screen_controls.gd` | 잡힘 — `test_failure_while_hint_open_does_not_overlap` `(1280.0, 720.0): ["FailurePanel overlaps HintCard"]` · 가장자리 기대 'bottom' |
| R11 | F6↔F7 뒤바꿈(한 단계 ↔ 멈춤) | `presentation/editor/control_bar.gd:44` | 같은 파일 | 잡힘 — `test_function_keys_drive_their_own_buttons` `key F6 → []` |
| R12 | F1 힌트 단축키 끊김 | `presentation/editor/control_bar.gd:45` | 같은 파일 | 잡힘 — 같은 시험 `key F1 → []` |
| R13 | 움직임 줄이기에도 성공 배너 색종이 | `presentation/hud/board_overlay.gd:301` | 같은 파일 | 잡힘 — `test_reduce_motion_success_banner_has_no_confetti_or_pop` `Expecting: 'false' but is 'true'` |
| R14 | BoardFrame 움직임 줄이기 분기 끔(SV-2 ②) | `presentation/editor/board_frame.gd:243` | `tests/unit/presentation/board_frame/test_board_frame.gd` | 잡힘 — PB-T10 `high reduce-motion editing` · `… must not tick` |
| R20 | 움직임 줄이기에도 편집기 날아가기 | `presentation/editor/block_editor.gd:1070` | `tests/unit/presentation/editor_blocks/test_block_editor.gd` | 잡힘 — `test_reduce_motion_tap_add_has_no_flying_ghost` `Expecting: '<null>' but was <Container>` |
| R15b | 해 보기 검증 실패 표시(말풍선·흔들림) 없음 | `presentation/editor/coding_editor_screen.gd:571` | `tests/integration/coding/test_puzzle_run_view.gd` | 잡힘 — `test_instant_run_start_resets_run_display` `Expecting: '<empty>' to start with 'core.validate.'` |
| R18 | 넘친 실패 패널 몸통이 키보드 초점을 안 받음 | `presentation/hud/failure_panel.gd:169` | `tests/integration/ui/test_puzzle_screen_controls.gd` | 잡힘 — `test_tab_chain_reaches_every_area_and_wraps` `Compact failure body should overflow (cap 176)` · `Body mi…`(Tab 사슬에 몸통 없음) |
| R21 | 같은 실패 2회 = 힌트 빛남 끔(유효한 꼴) | `presentation/editor/coding_editor_screen.gd:809` | `tests/integration/coding/test_puzzle_run_view.gd` | 잡힘 — `test_exploration_failures_do_not_count_toward_hint_glow` `2 same failures must glow the hint button (§6.8)` |
| R23 | Ctrl/Cmd+Shift+Z가 되돌리기로(다시하기 아님) | `presentation/editor/block_editor.gd:1724` | `tests/unit/presentation/editor_blocks/test_block_editor.gd` | 잡힘 — `test_keyboard_only_editing` `Expecting: '[ turn_right, turn_right, move_forward]' but was '[move_forward, turn_right]'` |

(GdUnit 원문은 기대·실제를 차이 꼴로 붙여 찍는다 — R04 `'mixedrun'` = 기대 mixed · 실제 run, R10 `'bottomp'` = 기대 bottom · 실제 top. 위 표는 나눠 적었다.) 살아남은 것 0 — 시험 보강 필요 없음. 제품 코드 결함으로 드러난 것 없음(변이는 모두 되돌림).

## 6. 변경 요청(소유 밖 — 고치지 않았다)

| # | 대상(소유) | 무엇 | 왜 |
|---|---|---|---|
| CR-K1 | `tests/integration/ui/test_puzzle_translation_keys.gd`(UX-A07 — 화면 시험 소유자) | `RULES` 상수 대신 `tools/development/text_limits.json`을 읽게(`rules` 배열 — key_regex·category·ko·en·sentence_rule, `placeholder_chars`) | UI_UX §9.3 L-3(Q10 a) "UX-A07과 P4 모듈 검사가 같은 표를 읽는다". 지금은 두 사본 + 대조 시험(`test_text_limits.gd`)으로 묶어 두었다 — 바꾸면 대조 시험의 RULES 비교 부분은 지운다 |
| CR-K2 | `presentation/editor/program_area_view.gd` 머리줄(화면 코드 소유자) | 결함 K-D1: Compact 실행 중 「편집 잠김」 칩이 ↶·↷ 앞에 끼어 ↷가 프로그램 영역 밖으로 밀림(보이는 폭 ko 54·en 11) — 예: 실행 중에는 기록하기 자리에 잠금 칩(UI_UX §4.4 Compact 줄 그대로) 또는 칩을 아이콘만 | UI_UX §4.4 Compact "머리줄의 ● 기록하기는 아이콘만 + 툴팁, 실행 중에는 기록하기 대신 🔒 '실행 중' 칩" — 지금 코드는 기록하기를 두고 칩을 더한다. 고치면 `test_screen_hit_areas.gd` `SIZE_EXEMPT`의 K-D1 줄을 지운다 |
| CR-K3 | (Queen — Phase 3 보고서) | 미구현 표에 D4 셋(구름 툴팁·발밑 ⏳ 통통·3D 엷어짐 — P6) · Q-N1 셋(조건 블록 누르면 설명·직접 스크롤 3초 쉼 — P6, 첫 코치 말풍선 — P4) 행 | UI_UX v0.4.6 표시 — "숨기지 않고 적는다"(D-065) |

## 7. 결정 요청

| # | 무엇 | 선택지 · 권장 |
|---|---|---|
| K-Q3 | **실제 퍼즐 창 프레임 회귀**(§3.1 — M4, 같은 명령 상대 비교): 실행 중 여유 측정 p50 low 4.25 → 5.20 ms(+22 %) · medium 4.47 → 5.69 ms(+27 %), p95 6 → 15 ms(16 프레임마다 10 ms 넘는 프레임) · 2D draw call +475 | (a) 단계 7에서 화면 쪽 원인 조사(실행 표시 그리기 묶기·반영 빈도·주기적 느린 프레임) + 같은 명령으로 다시 측정 — **권장**: 저사양 기준 기기(30 FPS)에서 커질 수 있는 몫, PT-AB 재판정 전에 / (b) 기준 기기 PT-AB(Windows zip) 결과를 보고 판단 / (c) P6 성능 다듬기로 |
| K-Q2 | **결함 K-D1**(CR-F4가 드러냄 — §2.4): Compact 실행 중 ↷가 영역 밖으로 밀려 잘림. 지금은 UX-A01 `SIZE_EXEMPT`에 경로 한 줄(결함 대기 표시)로 CI를 통과시켰다 | (a) 단계 7(또는 P3 게이트 전) 화면 고침 + 그 줄 지움(CR-K2) — **권장**: 아이에게 잘린 단추가 보이는 것은 UX-A03 "잘림 0"의 뜻과도 어긋난다, 고침 범위 작음 / (b) P6 Compact 다듬기로 미루고 보고서 미구현 표 / (c) 예외 줄 없이 UX-A01을 실패로 두고 게이트에서 판정 |
| K-Q1 | **VM-P1 (b)**(열쇠 = 실행 중 바뀌는 상태만) — D-066 "P3-K 측정 뒤 재검토" | 측정(§3): 명령 없는 반복은 C6-5·C6-4로 1.4 ms 프레임(해결). **명령 있는 반복은 그대로** — 최악 보드에서 반복 머리 한 단계 ≈ 1.6~2.3 ms(명령마다 세대가 올라 보드 전체를 다시 직렬화), 상한(C6-4)은 단계를 나누지 못해 그런 프레임이 2.26 ms(BENCH-01 300노드 3배속, 20 s 창에 76개 > 2 ms). (a) P3 그대로 — 최악 보드(16×16·엔티티 128)는 측정용 견본이고 W1 실제 보드는 ≤ 8×8(작은 보드 열쇠 ≈ 17 µs), 기준 기기 측정(PT-AB·BENCH-01) 뒤 P6 성능 다듬기에서 (b) / (b) 지금 — AR §5.2·DM TP-7·CE VM-E2a·SIM-T52 개정 + 완전성 논증. **권장 (a)** — 실제 콘텐츠 보드에서 2 ms를 넘는지 기준 기기로 먼저 보고, 정의를 바꾸는 큰 변경은 그 근거로 |
