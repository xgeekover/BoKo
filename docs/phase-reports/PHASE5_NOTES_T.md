# Phase 5 메모 — P5-T 단계 1a (시험 준비 · 판정 도구 · 콘텐츠 도구) (작업자 메모, 정본 아님)

> **병합 가능 지점 ① (콘텐츠 도구)**: 커밋 **`c83fdb6`** — `tools/development/content/**`만 바꾼 커밋(기준 `beddddf` 바로 위). 콘텐츠 작업자(C2·C3·C4)는 이 커밋만 가져가도 된다(Core·시험 무변경).

> 지시: Queen → P5-T(2026-12-11). 읽은 것: `PHASE5_STEP1_BRIEF.md` §1·§2.1 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md` · `docs/_shared/BRIEF.md` D-092~D-096 ·
> `PHASE5_SURVEY_TESTS.md`(C-4 · D-2 · D-3 · E절) · MODULE_SYSTEM §10(G-1·G-1′·G-3) · §12.2 · §12.3 MT-163·164·170·171 · §13.3 · TEST_PLAN §2.4 · §3.15 · §4 · §6.2 P5 행 ·
> `PHASE4_NOTES_C.md`(W1 콘텐츠 도구). 기준 커밋 `beddddf`(`git merge-base --is-ancestor beddddf HEAD` 참). 계획 ID = MT-163 · MT-164 · MT-170 · MT-171.

## 1. 진행

| 단계 | 상태 | 커밋 | 비고 |
|---|---|---|---|
| 0. 시작 확인 | 완료 | — | worktree = `beddddf`, 작업 트리 깨끗 |
| ① 콘텐츠 도구 일반화 | 완료 | `c83fdb6` | 2절 — **병합 가능 지점 ①** |
| ② 견본 `sample_w2` · 견본 루트 규칙 · 가짜 W2~W4 리허설 | 완료 | `603a6e4` · `0049bf6` · `0ff3277` | 3절 |
| ③ G-1 · G-1′ · G-3 · 판정기 CU1·PR1 · 파이프라인 · run_windowed_gate | 완료(G-3 PASS는 예제 문장 고침 대기 — 8절 4) | `603a6e4` · `0ff3277` | 4절 |
| ④ MT-163 · 164 · 170 · 171 | 완료 — 4개 모두 실행·통과 | `603a6e4` | 5절 |
| 검증 CI | 완료 — run `20261211T144320Z-0049bf6-9jjp`(시험 실패 0) | `0049bf6` | 7절 |

## 2. ① 콘텐츠 도구 일반화 (`tools/development/content/**`)

W1 전용(P4-C)을 **월드 인수**로. 판정 규칙은 다시 만들지 않는다 — 실행·판정은 제품 코드(HeadlessRunner · StageEvaluator · StarRater · StageSolutionChecker).

| 도구 | 무엇 | 실행(요지) | 끝 줄 |
|---|---|---|---|
| `sketch_to_stage.py`(새) | 스케치 JSON(보드 글자 격자 = 월드 파일 4절 범례 그대로 + DSL 해답 = `sim/build2.py` 꼴) → DATA_MODEL 7절 스테이지 JSON. 키(`<id>.stage.<sNN>.title` 등)·엔티티 id(`<type>_<n>`)·컨베이어 방향·par(없으면 `par` 해답 expect) 자동 | `python3 -I tools/development/content/sketch_to_stage.py <sketch.json> --out modules/<id>/stages [--only s01] [--check]` | `SKETCH_TO_STAGE RESULT: PASS\|FAIL stages= written= problems=` |
| `run_reference_solutions.gd`(일반화) | `--module <id>[,…]` · `--root` · `--stages`(둘 다 없으면 모든 모듈) · 행마다 `module`·`stars`·**`expect_ok`/`expect_diff`**(적힌 expect 칸 대조) · 스테이지마다 **`REFSOL_CHECK`**(모듈 검증 F3와 같은 StageSolutionChecker — 결정성 2회·`STAGE_PAR_LOOSE`) | `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --module <id> --out <json>` | `REFSOL_SUMMARY stages= solutions= errors= expect_mismatch= check_errors=`(하나라도 ≠ 0이면 종료 1) |
| `compare_baseline.py`(일반화) | `--module <id>` · 기준선 두 꼴: W1 `sim/out/verify.json`(해답 이름까지) / W2~W4 `sim/out/sketches.json`(의도 해답 하나 ↔ 엔진 해답 `--solution`(기본 par)) · `--only-baseline` | `python3 -I tools/development/content/compare_baseline.py <engine.json> --module <id>` | `BASELINE_COMPARE rows= match= mismatch= missing=` |
| `search_programs.gd`(새) | **경계 있는 풀이 탐색**(제품 엔진 판정): ① 순서 블록 넓이 우선(상태 중복 제거 — 상한 안에서 끝나면 완전) ② 반복·조건 프로그램을 블록 수 차례로 전수 열거(예산 안에서 다 돌면 그 크기까지 완전, 건전한 가지치기만). `--below-par` = par 최소성 · `--without <블록>` = 개념 필수성. 함수·변수·계산은 열거하지 않음 → `unsearched=`로 밝힘(그때 NONE = "열거한 문법 안에서 없음") | `godot … --script res://tools/development/content/search_programs.gd -- --module <id> --id s05 --below-par` | `PROGRAM_SEARCH RESULT: FOUND\|NONE\|INCOMPLETE … seq_exhaustive= struct_exhaustive= struct_size_done= programs= unsearched=` |
| `make_world_icons.gd`(새 — `make_w1_icons.gd` 대체, 지움) | manifest·world.json이 가리키는 그림 전부(썸네일 · 월드 아이콘 · 업적 · 꾸미기 — 모자 모양 = `visual.key`, 색 = `visual.color`), 색 = `theme.palette`, 장면 무늬 `--motif island\|factory\|forest\|space` | `godot … --script res://tools/development/content/make_world_icons.gd -- --module <id> --motif factory` | `WORLD_ICONS RESULT: PASS\|FAIL module= motif= files=` |
| `make_stub_worlds.py`(새 — ② 리허설 전용) | 가짜 W2~W4(같은 id · 해금 사슬 · 스테이지 수 10·10·12 · map.order 2~4, 빈 껍데기) — 임시 작업 트리 `modules/`에만, **커밋하지 않는다** | `python3 -I tools/development/content/make_stub_worlds.py --out <modules>` | `STUB_WORLDS RESULT:` |
| `check_module_texts.py` | 그대로(이미 모듈 폴더 인수) | | |

- 회귀 시험(ID 없음): `tests/unit/tools/test_content_tools.gd` — 스케치 변환(글자 → 타일·엔티티·시작·키·par·DSL node_id, 제품 `StageDefinition.from_dict`가 읽음, 잘못된 글자 FAIL, `--check` same) · 기준선 대조 match/mismatch.

**실제로 돌린 확인**(2026-12-11, 이 worktree):
- W1 회귀: `run_reference_solutions.gd -- --module adventure_island` → `REFSOL_SUMMARY stages=12 solutions=30 errors=0 expect_mismatch=0 check_errors=0` · `compare_baseline.py … --module adventure_island` → `BASELINE_COMPARE rows=30 match=30 mismatch=0 missing=0`(P4 첫날과 같음).
- `make_world_icons.gd -- --module adventure_island` → 4장이 커밋된 W1 그림과 **md5 같음**(바이트 회귀 — 옛 도구를 지워도 W1 그림을 다시 만들 수 있다). factory·forest·space 무늬도 PASS(그림 눈으로 확인).
- 스케치 → 엔진 왕복: W2 스케치 s01·s02·s05(월드 파일 4절 그대로, 컨베이어 `→` + 스위치 links 덮어쓰기 포함)를 `sketch_to_stage.py`로 → `run_reference_solutions.gd --stages` → `expect_mismatch=0 check_errors=0` → `compare_baseline.py --module robo_factory --only-baseline` → s01·s02·s05 **3/3 일치**(sketches.json 기준선).
- 탐색: W2 s01 `--below-par` → NONE(완전 — seq 상태 23 · struct 80 프로그램) · `--without repeat_times`(limit = max_blocks 6) → NONE(seq 완전 — L1만으로 6 안에 못 푼다) · **W2 s05 `--below-par` → FOUND 3블록** `반복 7번{앞으로; 손}`(스케치 par 6). → **C2에게 알림**(9절).

## 3. ② 견본 `sample_w2` · 견본 루트 규칙 · 가짜 W2~W4 리허설

- **견본 id 분리**(D-096 Q-S8): `tests/fixtures/modules/p4_w2/robo_factory` → `p4_w2/sample_w2`(module_id·stage_id·키·NPC·미션 id 모두 sample_w2, 해금 = W1 s10 그대로, 썸네일 `.import` 다시 만듦). 메모리 견본 `P4WorldFixture.W2`도 `sample_w2`.
- **규칙 하나**(`tests/support/test_module_roots.gd` — class_name `TestModuleRoots`): ① 견본 루트 안 module_id가 `res://modules`에도 있으면 그 루트를 뺀다(G-3 리허설의 `rehearsal/sky_garden` 같은 경우 — E-3) ② 견본 W2 루트는 **실제 W2(`robo_factory`)가 있으면** 뺀다 — 시험은 `w2_id()`·`w2_root()`로 "지금의 W2"를 받는다 → 실제 W2 병합 순간 시험 코드 무수정으로 원형 입력(G-1). `ids_of`·`real_ids`(열거).
- 견본 루트를 싣는 모든 곳에 적용: `P4Shell.open`(roots → `TestModuleRoots.sources`, `P4Shell.W2` 상수 → `w2()`) · `P4WorldFixture.real_sources`(+ `real_w2()`) · `screen_tour.module_sources` · `test_menu_p4` Rig(**module_filter = 고른 월드만** — 제품 `--only-module`과 같은 길, `TestServices`에 `module_filter` 키) · `test_fh_menus`(R03·R34 메모리 견본 + 필터).
- **고정 목록 → 열거**: IT-MR-01(등록 = `res://modules` 열거 · 순서 보조 = module_filter 넷 + 지금의 W2) · MT-150(loaded = 실제 모듈 열거 + valid) · IT-MR-02(W2 허브 경로 = `WorldManager.get_entry_scene_path`) · LK-T04(B 접두 = 레지스트리 `root`, B 범위 비면 실패 — 강화) · CT-T07(다음 월드가 없으면 그 월드를 대신하는 견본 — `STAND_INS`) · RW-T16 · IT-SM-08 · SCN-04 · UXH H07 · test_world_map_screen · test_puzzle_translation_keys(견본 id).
- **가짜 W2~W4 리허설**: `make_stub_worlds.py --out modules`(이 worktree, 커밋 안 함) → `check_modules.sh --all --profile full` = `PASS modules=4 loaded=4 … stages_solved=44` → **headless 전체 GdUnit**(`run_tests.sh`, BOKO_CI_PHASE=4) — 결과 7절. 리허설로 드러난(또는 미리 고친) 시험 파일 목록 = 위 두 줄.
- **남긴 것(P5-I 원형 몫 — PLAN 부록 B)**: SCN-05 원문 주제 19 표 · UX-A10 전 월드 44 스테이지 · MT-002·006·007 원형 · `p4_w2` 견본·"P4 변형" 머리 주석 삭제(W2 병합 뒤). 지금은 W1 고정이라 가짜 W2~W4가 있어도 깨지지 않는다.

## 4. ③ G-1 · G-1′ · G-3 · 판정기 · 파이프라인

| 무엇 | 파일 | 요지 |
|---|---|---|
| G-1 · G-1′ | `tools/ci/check_core_untouched.sh` | `<base> <head>` · `--merge M`(= `M^1 M^2`) · `--modify`(G-1′) · `--list <json>`(게이트). `git diff --name-only --no-renames -z base...head` · 정규식 `^modules/[a-z][a-z0-9_]{2,31}/` · add = base에 없고 head에 manifest · modify = base에 있고 head에 manifest(삭제·추가 FAIL) · 빈 diff FAIL. 표식 `CORE_UNTOUCHED RESULT: PASS\|FAIL mode=add\|modify changed= violations= modules_added=\|modules_modified=` |
| 콘텐츠 병합 목록 | `tools/ci/check_core_untouched.json`(새) | `since` = `beddddf`(P5 시작) · `merges: [{merge, mode, module, reason}]` — **Queen이 콘텐츠 병합마다 한 줄**. `--list` 끝 줄 `CORE_UNTOUCHED_LIST RESULT: PASS\|FAIL merges= pass= fail= required= uncovered=`(since 뒤 새 modules/ 폴더가 PASS add 병합에 다 있어야, 병합 0 = FAIL) |
| G-3 | `tools/ci/plug_rehearsal.py`(새) | `run`(worktree add --detach HEAD → docs 예제 복사(메타데이터 없이) → pre_import → `--import` → `check_modules --all --profile full` → `run_tests.sh` headless → `git status --porcelain --untracked-files=all` → compare → worktree remove — prune 안 함) · `compare`(① loaded 수 = 전 + 1, 늘어난 것 = 리허설 모듈 ② 기존 보고 항목 같음(`load_order` 제외) ③ 기존 testcase(classname·name) 결과 같음 ④ 상태 줄 모두 `modules/<id>/` 아래 + 하나 이상 · 전 입력 비면 FAIL). 표식 `PLUG_REHEARSAL RESULT: PASS\|FAIL worlds_before= worlds_after= diffs=` |
| 사본 | `tests/fixtures/modules/rehearsal/sky_garden/` | docs 예제 바이트 사본 + Godot `.import` 하나(E-5) |
| 파이프라인 | `tools/ci/ci_pipeline.py` | `--phase ≥ 5` = **CU 단계**(`--list`, 한도 300 s, 로그 `logs/CU_core_untouched.log`) · `--rehearsal` = C6 뒤 **PR 단계**(한도 6000 s = 안쪽 단계 한도 합 — 실측 × 5로 다시, 로그 `logs/PR_plug_rehearsal.log`) · run.json `rehearsal` |
| 판정기 | `tools/ci/judge_ci.py` | **CU1**(CU 단계 시간 안·종료 0 · 요약 PASS · merges ≥ 1 · 병합 표식 수 = merges 모두 PASS · uncovered 없음) · **PR1**(표식 1개 = 마지막 줄 PASS · worlds +1 · diffs 0 · 종료 0) · `DUE_PHASE` CORE_UNTOUCHED 5 · PLUG_REHEARSAL 5. phase < 5이고 단계 기록·요청이 없으면 **검사를 만들지 않는다**(기존 판정 불변) |
| 자기 검증 | `tests/fixtures/ci_selftest/self_{p5_gate_pass,cu_fail,cu_empty,cu_uncovered,pr_fail,pr_notrun,p5_missing}` + `test_ci_selftest.gd` 새 함수 | `judge_ci.py --selftest` = **cases=51 mismatches=0**(기존 44 판정 그대로 + 새 7 — 각 FAIL 견본은 정확히 CU1 또는 PR1만 fail, p5_missing은 CU1·PR1 포함) |
| 창 게이트 | `tools/development/run_windowed_gate.sh` | `--phase N`(기본 4 — 옛 사용 그대로), N ≥ 5면 `--rehearsal`, 그림 목적지 `build/evidence/P<N>/`, 요약 줄에 `phase=`·`PR_s=` |

## 5. ④ 계획 ID 시험

| ID | 파일 · 함수 | 무엇 | 판별력(변이) |
|---|---|---|---|
| MT-163 | `tests/unit/tools/test_module_cli_p5.gd` `test_examples_validate_and_rehearsal_copy_is_identical` | CLI `--source raw --trust builtin --module res://docs/module-system/examples/sky_garden` = `PASS … errors=0 warnings=1 … stages_solved=2`(경고 = REF_UNLOCK_TARGET_MISSING 하나 — §13.3 그대로, **엔진 FULL 첫 실측**) · invalid 01·02·03 = sky_garden 위 덮어쓴 사본이 §13.3 코드(4·6·7)로 FAIL(LOC_URL_IN_TEXT = W) · 사본 바이트 동일(+ `*.import`만) | 사본 한 바이트 · 남는 파일 → FAIL 2줄(되돌림) |
| MT-164 | 같은 파일 `test_list_codes_counts_validation_and_runtime_codes` | `--list-codes` 162줄 · 중복 0 · 단계별 B 121 · B* 12 · F 24 · R 5(§3.4 개수 요약) · 표식 checks=157 | 심각도 꼴 `E/W`·`W>E`를 처음 정규식이 못 읽어 실패 → 꼴 정정(도구 출력 그대로) |
| MT-170 | `tests/unit/tools/test_plug_rehearsal.gd` `test_rehearsal_comparator_judges_small_input_pairs` | 작은 입력 쌍: PASS(load_order만 바뀜·새 케이스 1) / 보고 항목 다름 / 월드 +0·+2 / 리허설 모듈 격리 / testcase 결과 바뀜·사라짐 / 작업 트리 모듈 밖 변경·변경 없음 / 전 XML 비어 있음 → 각 FAIL과 그 종류 | 함수 자체가 FAIL 갈래 9 |
| MT-171 | `tests/unit/tools/test_check_core_untouched.gd` `test_core_untouched_add_and_modify_modes` | 임시 git 저장소(격리 HOME): G-1 모듈만 PASS · core 한 줄 FAIL · 기존 모듈 FAIL · 빈 diff FAIL / G-1′ 기존 모듈만 PASS · 새 모듈 FAIL · 삭제 FAIL · core 한 줄 FAIL · 빈 diff FAIL / `--merge M` PASS · 병합 아님 FAIL / `--list` PASS·병합 0 FAIL / 사용법 종료 2 | FAIL 갈래 8 |

- **§13.3 실측 메모**: invalid/02의 `STAGE_SOLUTION_FAILED`(§13.3 "미실측")는 엔진에서 **나오지 않는다** — 모르는 메커닉(`lava`)이 든 스테이지라 기준 해답을 돌리지 않는다. 그래서 MT-163 기대 = B 단계 6개(§13.3 "6/6 (B)"와 같음). 덮어쓴 사본은 가져오지 않은 user:// 폴더라 `REF_SCENE_LOAD_FAILED`가 더 나온다(여분 — 기대 ⊆ 실제로 판정, 여분은 `MT163 …` 줄에 보임).

## 6. 정본과 다르게 한 곳 (N-T)

| # | 무엇 | 왜 |
|---|---|---|
| N-T01 | `make_w1_icons.gd`를 지우고 `make_world_icons.gd`로 | "W1 전용을 월드 인수로"(브리프 §2.1). W1 그림 4장 바이트 같음으로 대체 확인. 옛 이름은 `PHASE4_NOTES_C.md`(지난 기록)에만 남는다 |
| N-T02 | G-1 판정 대상 병합 목록을 **파일**(`tools/ci/check_core_untouched.json`)로 — 병합 메시지 표기 대신 | 자동 분류(병합 diff 모양으로 콘텐츠 병합을 고름)는 `tests/`를 건드린 콘텐츠 병합을 "Core 쪽"으로 잘못 빼서 G-1을 조용히 건너뛴다. 명시 목록 + since 뒤 새 모듈 폴더 전부 덮음(uncovered = FAIL)으로 빠뜨림을 막는다 |
| N-T03 | MT-171 함수에 `--list` 갈래 · MT-170에 격리·비어 있음 갈래를 더함 | 정본 갈래 + 같은 도구의 게이트 경로(새 ID 아님 — Q-S6 "같은 함수") |
| N-T04 | PR 단계 한도 6000 s(안쪽 단계 한도 합) | 첫 실측 1,192.2 s(× 5 = 5,961 s) — 규칙 값과 거의 같아 그대로. 4모듈 게이트에서 다시 잰다 |

## 7. 실행한 명령과 결과

- **가짜 W2~W4 리허설**(②, 시험 고친 뒤 · 커밋 `603a6e4` 직전 트리): `python3 -I tools/development/content/make_stub_worlds.py --out modules` → `STUB_WORLDS RESULT: PASS modules=3 stages=32` ·
  `pre_import_check.py` PASS(files=77) · `--import` 0 · `check_modules.sh --all --profile full` → `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 … stages_solved=44 checks=157` ·
  `tools/ci/run_tests.sh`(headless 전체, BOKO_CI_PHASE=4) → **testcase 1,467 · 실패 1**: `test_save_load_flow.gd test_p3_shaped_dev_save_continues_to_world_map`(월드 카드 고정 목록
  `[adventure_island, engine_lab, alpha_world]` — 실제 모듈이 늘면 깨짐) → 열거(`real_ids()` + 저장에만 있는 쉬는 섬 둘)로 고침 → 가짜 모듈 있음·없음 둘 다 6/6 PASS.
  `SOLVE_CASE … PASS` 44 · `CONTENT_RULES_WARNING 규칙 없음` 3(표에 W2~W4 행 없음 — 정책대로 경고, 실패 아님). 그 밖 W2를 쓰는 시험(IT-MR · LK-T04 · IT-SM-08 · RW-T16 · SCN-04 ·
  UXH · 월드맵 · 메뉴)은 **미리 고친 덕에 모두 통과**. 가짜 모듈은 지웠다(커밋 안 함). 창 suite(`tests/ui`)는 이 리허설에서 돌리지 않았다(화면 — 게이트 창 실행 몫).
- 새·고친 suite 부분 실행(가짜 모듈 없이): IT-MR·LK·IT-SM·RW·월드맵·FH 메뉴·메뉴·UX-A07·CT 9 suite 88/88 · MT-163·164·170·171 + SELF 27/27(MT-164 첫 실행 실패 → 심각도 꼴 정정 후 통과) ·
  `test_content_tools` 2/2. MT-163 변이(사본 한 바이트 · 남는 파일) → FAIL, 되돌림.
- **CI `tools/ci/run_ci.sh --phase 4 --rehearsal`**(커밋 `0049bf6`, 깨끗한 트리) → run **`20261211T144320Z-0049bf6-9jjp`** · `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3**(창 모드 9 not_executed — 정상)
  + **PR1**(아래 G-3 첫 실측) · 그 밖 V1~V12 · PI · L1(files=682) · T1 · **M1~M7**(modules=1) · **S1**(12) · R1(required 645 missing 0) · R2 · R4(657) · R5 · G1 **PASS** ·
  **testcase 1,474 · 실패 0 · 필수 645 중 636 실행·통과 + 창 9 미실행** · C6 1,112.6 s · PR 1,192.2 s · 전체 2,348.6 s · verdict.json SHA-256 앞 16 `0549f50392dd3646`.
  MT-163 · 164 · 170 · 171(+ SELF 새 함수 · 콘텐츠 도구 시험)은 이 XML에서 **실행·통과**(`--phase 4` 요구 밖). 같은 XML로 `check_required_tests.py --phase 5` = required **653** ·
  missing **MT-165**뿐(P5-V 몫) · failed 0.
- **G-3 첫 실제 리허설**(위 run의 PR 단계 — 예제 sky_garden을 넣은 작업 트리): ① 월드 1 → 2 ✅ ② W1 보고 항목 같음 ✅ ④ 상태 줄 9개 모두 `modules/sky_garden/` ✅ ·
  ③ testcase 1,474 중 **2개가 바뀜**(비교기 재실행 `plug_rehearsal.py compare` — diffs=2): **(a) UX-A07** `test_translation_keys_complete_and_short` — **예제 sky_garden 문장이 지금 글자 수 표에 안 맞음**
  (ko `world.description` 33 > 30 · en 77 > 64 · `sky_garden.npc.npc_poppy.thanks`는 표에 범주 없음 — 8절 변경 요청 4) · **(b) SCN-04** `test_w1_full_autoplay` — sky_garden 해금 = W1 완료라 s12 보상이
  「새 섬으로」가 되는데 시험이 "s10만 섬을 연다"를 박아 둠 → **고침**(`0ff3277` — 그 스테이지 보상 기록 `unlocked.worlds`로 길을 고르고, s10은 W2를 반드시 연다 — 약화 없음).
  도구 결함 2개도 이 실행에서 드러나 고침(`0ff3277`): 후 XML 복사 이름(results_0.xml → glob이 0건 — 그래서 PR 로그의 diffs=1474) · 표식 뒤에 정리 줄이 찍혀 "마지막 줄" 아님.
- **G-3 다시**(고친 `0ff3277` 작업 트리 · "전" = 위 run): `python3 -I tools/ci/plug_rehearsal.py run --before build/ci/20261211T144320Z-0049bf6-9jjp --out build/scratch/T/reh --phase 4`
  → R4 1,193.1 s · `PLUG_REHEARSAL RESULT: FAIL worlds_before=1 worlds_after=2 diffs=1`(마지막 줄 · 작업 트리 지움 확인) — 남은 diff = **UX-A07 하나**(예제 문장, Q-T1). SCN-04는 sky_garden이 있어도 통과.
- (제안 문안 검증) 예제 사본에 8절 4 제안(ko·en 설명 · `thanks` → `board_line`)을 적용한 스크래치 폴더로 `plug_rehearsal.py run … --example <그 폴더>`
  → **`PLUG_REHEARSAL RESULT: PASS worlds_before=1 worlds_after=2 diffs=0`**(testcase 1,474 = 1,474, 상태 줄 9 모두 modules/sky_garden/) — 예제 문장만 고치면 G-3가 통과한다.
  (`check_module_texts.py` — 원본 FAIL 5 위반 · 제안본 PASS 24키)
- `python3 -I tools/ci/judge_ci.py --selftest` → `CI_SELFTEST RESULT: PASS cases=51 mismatches=0` · `check_brand.sh` PASS · `check_layers.sh` → `LAYER_CHECK RESULT: PASS violations=0 files=685` ·
  `extract_planned_tests.py` → `total=657 r4=pass` · R1 `run_all.py` 종료 0(192/192) · R2 종료 0(추적 파일 변경 없음).

## 8. 변경 요청 (소유 밖)

1. **Queen(TEST_PLAN §4.1·§4.2 · MODULE_SYSTEM §10.3)**: §4.1 단계 표에 **CU**(`--phase ≥ 5` — `check_core_untouched.sh --list tools/ci/check_core_untouched.json`, 300 s) · **PR**(`--rehearsal` — `plug_rehearsal.py run`, 6000 s 잠정) 행 · §4.2 판정 표에 **CU1** · **PR1** 행(4절 표 문구) · §4.5 견본 `self_cu_*`·`self_pr_*`·`self_p5_*` · MODULE_SYSTEM §10.3 G-1 "게이트 때 콘텐츠 병합 목록마다 다시 돌린다"의 목록 = `tools/ci/check_core_untouched.json`(N-T02). 게이트 명령 = `tools/development/run_windowed_gate.sh --phase 5`(= `run_ci.sh --phase 5 --windowed --w2 --rehearsal`).
2. **Queen — 콘텐츠 병합마다**: `tools/ci/check_core_untouched.json` `merges`에 `{"merge": "<M>", "mode": "add", "module": "<id>"}` 한 줄(Core 쪽 커밋 — G-1 대상 아님). 넣기 전 `tools/ci/check_core_untouched.sh --merge <M>`가 PASS인지.
3. **자동 대리 점검 소유자(P5-D — `tools/development/auto_playcheck/p4_plans.gd` · `run_p4_flow.sh`)**: `w1_full` 대본의 `"visible": "Tag_robo_factory"`(줄 126·135)는 견본 id가 `sample_w2`가 되어 실제 W2 병합 전까지 기다림이 끝나지 않는다 → `Tag_` + 지금의 W2 id(실제 robo_factory가 있으면 그것, 없으면 sample_w2 — `TestModuleRoots.w2_id()`와 같은 규칙)로. CI(C6)에는 영향 없음(`test_auto_p4_01`은 p3_shell 대본).

4. **Queen(예제 `docs/module-system/examples/sky_garden` 소유 — MODULE_SYSTEM §13 · 사본은 내 `tests/fixtures/modules/rehearsal/sky_garden`, MT-163이 바이트 같음을 본다) — G-3 PASS의 전제**:
   예제 문장이 P4 글자 수 표(`tools/development/text_limits.json` — UX-A07)에 안 맞아 5번째 월드를 넣으면 UX-A07이 깨진다. 제안(예제·사본을 같은 커밋에서, 내용만):
   ko `sky_garden.world.description` → "구름 위 정원에서 포피를 도와 씨앗을 날라요."(25자) · en → "Help Poppy carry seeds and parcels in the sky garden."(53자) ·
   NPC 엔티티 줄 키 `sky_garden.npc.npc_poppy.thanks` → W1과 같은 꼴 `…npc_poppy.board_line`(stages/s02.json `line_key` · locales 둘). 또는 `text_limits.json` npc_line 정규식을
   `npc.<id>.<아무 줄>`로 넓힘(C2~C4도 NPC 엔티티 `line_key`를 자유 이름으로 쓰면 같은 실패 — 어느 쪽이든 Queen 결정). 허락이 있으면 내가 예제·사본·MT-163을 한 커밋에.
5. **P5-E1 · P5-I0(알림 — 같은 파일)**: `tests/scenario/test_w1_playthrough.gd`(SCN-04) 미션 끝 분기를 고쳤다(`0ff3277` — 섬 해금은 보상 기록으로). E1의 월드 완료 흐름(T6c — s12 보상 뒤 컷신·끝 화면)이 같은 분기를 바꾸면 합칠 때 이 규칙을 남겨 달라(5번째 월드 리허설 · 실제 W2~W4).

## 9. 다른 작업자에게 알림

- **P5-C2(로보 공장섬)**: 스케치 s05(`>sddddd→G`, par 6)는 엔진에서 **3블록 풀이**가 있다 — `반복 7번{앞으로(1); 손}`(`search_programs.gd --below-par`, 프로그램 11,232개 전수 · 순서 블록 상태 438 전수). 스위치를 켜면 컨베이어가 돌아 도착까지 실려 간다.
- **C2·C3·C4 공통**: 자기 가지에서 `make_stub_worlds.py`를 쓰지 않는다(가짜 모듈은 자기 id와 겹친다). 시험이 "지금의 W2"를 `TestModuleRoots`로 받으므로 콘텐츠 가지에서 `tests/`를 고칠 일이 없어야 한다 — 깨지면 Core 요청으로.

## 10. Queen 결정 요청

- **Q-T1 — G-3 예제 문장**(8절 4): 예제 sky_garden 문장·줄 키를 고칠지(제안 문안 있음) 아니면 `text_limits.json` npc_line 범주를 넓힐지(또는 둘 다). 고치기 전에는 G-3 리허설 ③이 UX-A07 하나로 FAIL이다(게이트 REQ-PROC-154).
- (N-T02 목록 파일 방식은 8절 1에 문구 요청으로.)

## 11. Queen 결정 처리 (2026-12-12 — 같은 가지 이어서)

| 지시 | 한 것 | 커밋 |
|---|---|---|
| 2) `git merge main`(a16496d) | 충돌 없음 — P5-V(MODULE_SYSTEM v0.7.11 · 스키마) · E2 · P · WA 들어옴 | `9a82834` |
| 1) **Q-T1 = 예제 문장을 고친다** | 예제 `sky_garden` ko·en `world.description` · NPC 줄 키 `thanks` → `board_line`(stages/s02 · locales · invalid/03 덮어쓰기 파일) · 리허설 사본 같게 · MT-163에 예제 문장 점검 PASS 단언 | `11eea33` |
| 3) 문서 행 | TEST_PLAN **v0.7.18**(§4.1 CU·PR 단계 · §4.2 CU1·PR1 · §4.5 견본 7 · 이력) · MODULE_SYSTEM **v0.7.12**(§10.3 G-1 목록 파일 · CU 단계 · G-3 PR 단계 한도 6000 s · 게이트 명령 · 이력). R1 192/192(코드처럼 읽히는 낱말 하나를 풀어 씀) · R2 0 · 추출 657 | `1128c31` |
| 4) 마지막 코드 커밋 위 전체 CI | `tools/ci/run_ci.sh --phase 4 --rehearsal`(깨끗한 트리, `1128c31`) → run **`20261211T160942Z-1128c31-kbrt`** · `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3만**(창 9 not_executed) · **PR1 PASS** `PLUG_REHEARSAL RESULT: PASS worlds_before=1 worlds_after=2 diffs=0`(PR 1,052.0 s) · testcase 1,530 · 시험 실패 0 · 필수 645 중 636 실행·통과 + 창 9 · C6 1,044.5 s · 전체 2,129.0 s · verdict.json SHA-256 앞 16 `7ec7f85195cd133d` · 작업 트리 지움 확인. 같은 XML로 `--phase 5` 참고 = required **653 · missing 0** · failed 0 | — |

- 남은 요청: 8절 2(콘텐츠 병합마다 `tools/ci/check_core_untouched.json`에 한 줄 — 그 전에는 `--phase 5` CU1이 FAIL `merges=0`) · 8절 3(`p4_plans.gd` `Tag_robo_factory`) · 8절 5(E1·I0 — SCN-04 분기).
