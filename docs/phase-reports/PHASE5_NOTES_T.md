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
| ② 견본 `sample_w2` · 견본 루트 규칙 · 가짜 W2~W4 리허설 | 진행 중 | | |
| ③ G-1 · G-3 · 판정기·파이프라인 · run_windowed_gate | 대기 | | |
| ④ MT-163 · 164 · 170 · 171 | 대기 | | |

## 2. ① 콘텐츠 도구 일반화 (`tools/development/content/**`)

W1 전용(P4-C)을 **월드 인수**로. 판정 규칙은 다시 만들지 않는다 — 실행·판정은 제품 코드(HeadlessRunner · StageEvaluator · StarRater · StageSolutionChecker).

| 도구 | 무엇 | 실행(요지) | 끝 줄 |
|---|---|---|---|
| `sketch_to_stage.py`(새) | 스케치 JSON(보드 글자 격자 = 월드 파일 4절 범례 그대로 + DSL 해답 = `sim/build2.py` 꼴) → DATA_MODEL 7절 스테이지 JSON. 키(`<id>.stage.<sNN>.title` 등)·엔티티 id(`<type>_<n>`)·컨베이어 방향·par(없으면 `par` 해답 expect) 자동 | `python3 -I tools/development/content/sketch_to_stage.py <sketch.json> --out modules/<id>/stages [--only s01] [--check]` | `SKETCH_TO_STAGE RESULT: PASS\|FAIL stages= written= problems=` |
| `run_reference_solutions.gd`(일반화) | `--module <id>[,…]` · `--root` · `--stages`(둘 다 없으면 모든 모듈) · 행마다 `module`·`stars`·**`expect_ok`/`expect_diff`**(적힌 expect 칸 대조) · 스테이지마다 **`REFSOL_CHECK`**(모듈 검증 F3와 같은 StageSolutionChecker — 결정성 2회·`STAGE_PAR_LOOSE`) | `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --module <id> --out <json>` | `REFSOL_SUMMARY stages= solutions= errors= expect_mismatch= check_errors=`(하나라도 ≠ 0이면 종료 1) |
| `compare_baseline.py`(일반화) | `--module <id>` · 기준선 두 꼴: W1 `sim/out/verify.json`(해답 이름까지) / W2~W4 `sim/out/sketches.json`(의도 해답 하나 ↔ 엔진 해답 `--solution`(기본 par)) · `--only-baseline` | `python3 -I tools/development/content/compare_baseline.py <engine.json> --module <id>` | `BASELINE_COMPARE rows= match= mismatch= missing=` |
| `search_programs.gd`(새) | **경계 있는 풀이 탐색**(제품 엔진 판정): ① 순서 블록 넓이 우선(상태 중복 제거 — 상한 안에서 끝나면 완전) ② 반복·조건 프로그램을 블록 수 차례로 전수 열거(예산 안에서 다 돌면 그 크기까지 완전, 건전한 가지치기만). `--below-par` = par 최소성 · `--without <블록>` = 개념 필수성. 함수·변수·계산은 열거하지 않음 → `unsearched=`로 밝힘(그때 NONE = "열거한 문법 안에서 없음") | `godot … --script res://tools/development/content/search_programs.gd -- --module <id> --id s05 --below-par` | `PROGRAM_SEARCH RESULT: FOUND\|NONE\|INCOMPLETE … seq_exhaustive= struct_exhaustive= struct_size_done= programs= unsearched=` |
| `make_world_icons.gd`(새 — `make_w1_icons.gd` 대체, 지움) | manifest·world.json이 가리키는 그림 전부(썸네일 · 월드 아이콘 · 업적 · 꾸미기 — 모자 모양 = `visual.key`, 색 = `visual.color`), 색 = `theme.palette`, 장면 무늬 `--motif island\|factory\|forest\|space` | `godot … --script res://tools/development/content/make_world_icons.gd -- --module <id> --motif factory` | `WORLD_ICONS RESULT: PASS\|FAIL module= motif= files=` |
| `check_module_texts.py` | 그대로(이미 모듈 폴더 인수) | | |

**실제로 돌린 확인**(2026-12-11, 이 worktree):
- W1 회귀: `run_reference_solutions.gd -- --module adventure_island` → `REFSOL_SUMMARY stages=12 solutions=30 errors=0 expect_mismatch=0 check_errors=0` · `compare_baseline.py … --module adventure_island` → `BASELINE_COMPARE rows=30 match=30 mismatch=0 missing=0`(P4 첫날과 같음).
- `make_world_icons.gd -- --module adventure_island` → 4장이 커밋된 W1 그림과 **md5 같음**(바이트 회귀 — 옛 도구를 지워도 W1 그림을 다시 만들 수 있다). factory·forest·space 무늬도 PASS(그림 눈으로 확인).
- 스케치 → 엔진 왕복: W2 스케치 s01·s02·s05(월드 파일 4절 그대로, 컨베이어 `→` + 스위치 links 덮어쓰기 포함)를 `sketch_to_stage.py`로 → `run_reference_solutions.gd --stages` → `expect_mismatch=0 check_errors=0` → `compare_baseline.py --module robo_factory --only-baseline` → s01·s02·s05 **3/3 일치**(sketches.json 기준선).
- 탐색: W2 s01 `--below-par` → NONE(완전 — seq 상태 23 · struct 80 프로그램) · `--without repeat_times`(limit = max_blocks 6) → NONE(seq 완전 — L1만으로 6 안에 못 푼다) · **W2 s05 `--below-par` → FOUND 3블록** `반복 7번{앞으로; 손}`(스케치 par 6 — 스위치에 손을 대 컨베이어가 켜지고 장치·도착을 다 이룸). → **C2에게 알림**(아래 6절): W2 s05 스케치는 par가 최소가 아니다(재설계 또는 par 3 — 콘텐츠 몫).

## 3. 정본과 다르게 한 곳 (N-T)

| # | 무엇 | 왜 |
|---|---|---|
| N-T01 | `make_w1_icons.gd`를 지우고 `make_world_icons.gd`로 | "W1 전용을 월드 인수로"(브리프 §2.1). W1 그림 4장 바이트 같음으로 대체 확인. 옛 이름은 `PHASE4_NOTES_C.md`(지난 기록)에만 남는다 |

## 4. 실행한 명령과 결과

- 2절 표의 확인 명령(모두 `tools/ci/to` 외부 시간 제한 안).

## 5. 변경 요청 (소유 밖)

- (아직 없음)

## 6. 다른 작업자에게 알림

- **P5-C2(로보 공장섬)**: 스케치 s05(`>sddddd→G`, par 6)는 엔진에서 **3블록 풀이**가 있다 — `반복 7번{앞으로(1); 손}`(`search_programs.gd --below-par`, 프로그램 11,232개 전수 · 순서 블록 상태 438 전수). 스위치를 켜면 컨베이어가 돌아 도착까지 실려 간다.

## 7. Queen 결정 요청

- (아직 없음)
