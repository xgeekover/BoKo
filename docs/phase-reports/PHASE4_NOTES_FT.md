# Phase 4 메모 — P4-FT 단계 6 수정 · 시험 · 도구 · CI 판정 (작업자 메모, 정본 아님)

> **병합 가능 지점 = `0139cb6`** — 끝 run **`20261208T162619Z-0139cb6-lsys`**(`--phase 4`, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3
> `not_executed=9 failed=0`(창 모드 9뿐 — `--windowed` 안 돌림)** · C6 `1405 test cases | 0 errors | 0 failures | 0 orphans`(960.0 s — 한도 5000) · R1 `required=645
> missing=0` · **V12 `C6=0`(PENDING 0)** · V1~V11·PI·L1·T1·M1~M7·S1·R2·R4·R5·G1 PASS. 이 뒤 커밋은 이 메모뿐.

> 지시: Queen → P4-FT(2026-12-09). 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참 — 작업 트리 깨끗). 계획 ID 새로 없음.
> 읽은 것: `PHASE4_STEP6_BRIEF.md` 전체(§2 결정 표 · §3.4 · §4) · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE4_REVIEW.md`(RA-04 · RA-07 · RB-05 · RB-06 · RB-13 ·
> §4 판별력 표 · 변이 R33·R34) · `docs/_shared/BRIEF.md` D-052·D-086 · `PHASE4_NOTES_{D,I1,I2}.md`(AUTO-UXH · AUTO-P4-01 · 시험 셸 기본 저장 · CR-I2-2) ·
> `tools/ci/{judge_ci.py,ci_pipeline.py}` · `tests/unit/tools/test_ci_selftest.gd` · TEST_PLAN §4.1. 임시 파일 = `build/scratch/ft/`(git 무시).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| ① | RA-04 PENDING 갈래 지움 + 판정기 V12 + 자기 시험 견본 | 끝 | `6cb568b` |
| ⑥ | C6 시간 상한 5,000 s(`ci_pipeline.py` · `run_tests.sh`) | 끝 | `6cb568b` |
| ④ | RA-07 IT-SM-01~11 · RW-T09·T10·T16 실제 W1 | 끝 | `6af374e` |
| ⑤ | CR-I2-2 의사 로캘 xx = 모듈 문장도(제품 LocalizationManager 최소) | 끝 | `2313793` |
| ③ | RB-06 AUTO-UXH H13 고대비 조합 = NOT_JUDGED | 끝 | `eb70739` |
| ② | RB-05 실제 W1 데이터 순회 · R33·R34 판별력 | 끝(이미 P4-I2가 순회를 실제 W1로 바꿈 — 확인 + 변이 표) | (코드 변경 없음) |
| ⑦ | RB-13 AUTO-P4-01 ⑥ 값·목적지 검출기(mismatch) | 끝 | `dfca3c0`(⑧과 같은 커밋 — RB-13 커밋 명령이 실패해 스테이지된 채 ⑧ 커밋에 실림, 메시지는 Q-S8만) |
| ⑧ | (Queen 추가 D-087) Q-S8 원본 트리 출처 합침 — 시험 도우미 = 도구 `RawDirModuleSource` 얇은 래퍼 | 끝 | `dfca3c0` |
| — | `git merge main`(d0d1b3b — P4-FD 문서) | 끝 | `a3184f8` |
| ⑨ | (Queen 추가 D-087) LK-T02 예열 지우기 — P4-FP CR-I1-1 "예열 없이 통과" 알림 뒤 | **대기**(FP 알림 없음 — 그대로 둠) | |
| — | 끝 CI `--phase 4` | 끝 — 위 머리 줄 | `0139cb6` |

## 2. 고친 것 — 재현 → 고침 → 통과

- **RA-04** `tests/integration/module/test_module_registry_flow.gd` `_screen_card_ids`의 PENDING 갈래(MT-155 · IT-MR-01 ×2 · IT-MR-05)를 지우고 늘 단언 —
  맨 위 = `world_map` · 카드 질의 있음 · **그려진** `Tag_<world_id>` 단추(왼쪽부터) = 카드 질의 = 데이터 카드. grep으로 본 나머지 PENDING: LK-T07은 P4-I1이 이미 지움 ·
  `tests/ui/test_puzzle_layout_windowed.gd`는 주석뿐 · 표 구동 MT의 `pending` 갈래(`tests/module/module_case_runner.gd` · `tests/fixtures/modules/manifest_cases/
  module_case_table.gd`)는 내 소유 밖 — 지금 표에 `pending` 표시 0, **V12가 그 줄(`MT_TABLE … PENDING(…)`·`PENDING_NOW_MATCHES`)을 FAIL로 센다**(CR-FT-1).
  - 재현: 월드맵 `get_card_world_ids` 이름을 바꾼 변이 → 옛 시험 `10 | 0 failures` + `IT_MR_SCREEN PENDING` 줄 4 / 새 시험 실패 6 → 변이 되돌림 → 통과.
  - **판정기 V12**(`tools/ci/judge_ci.py` — 새 검사 ID): C6 로그(창 모드 W1을 돌렸으면 그 로그도)에 대문자 `PENDING` 표식 줄(앞이 글자·숫자가 아닌 `PENDING` —
    `IT_MR_SCREEN PENDING` · `MT_TABLE … PENDING(` · `PENDING_NOW_MATCHES` · `LK_T07 PENDING`)이 1개라도 있으면 fail. 소문자 `pending=0`·엔진 문장은 표식 아님.
    C6 로그가 없으면 볼 것 없음(그 실행은 V2·V11이 fail). 자기 시험 견본 `self_v12_pass`(소문자 pending 줄만 → PASS) · `self_v12_fail`(C6 표식 줄 1 → FAIL V12만) ·
    `self_v12_w1_fail`(W1 로그 표식 줄 1 → FAIL V12만) + `test_ci_selftest.gd` `test_pending_marker_lines_fail_the_run`. **기존 판정 불변**: 옛 판정기와 새 판정기로
    기존 41 견본(재생 28 + c8_live 13)을 같이 판정 — 결과·실패 목록 모두 같음(새 V12 = pass만 더함), `CI_SELFTEST RESULT: PASS cases=44 mismatches=0`.
- **RA-07** IT-SM-01~11 = 실제 `res://modules`(W1) + 견본 W2 · 프로그램 = 스테이지 JSON 기준 해답(★3 `par` · ★2 · 실패 예시 — 편집 연산). RW-T09·T10·T16 레지스트리 =
  실제 W1 + 견본 W2(`p4_world_fixture.real_sources()` · `boot_sources()` — 대역 W1은 스테이지 한 장 규칙 행·ST가 계속 씀). 단언 값은 그대로(실제 데이터와 같음).
  - 재현(판별력): W1 `world.json` m01 보상 코인 20 → 25 변이 → 옛 시험(대역) `11 | 0 failures` / 새 시험 IT-SM-04 실패 → 되돌림.
- **CR-I2-2** 제품 `core/application/localization/localization_manager.gd`만(14줄): `register_pseudo_locale()`이 이미 등록된 모듈 출처의 en으로 xx를 만들고,
  그 뒤 `register_module_catalogs`로 들어오는 모듈도 같게(공개 API 불변 · `PseudoLocale.build` 그대로). 시험 `tests/unit/tools/test_pseudo_locale_modules.gd`(새 — 의사
  로캘은 L-4 "디버그·시험 도구"라 tools 시험 폴더에): 순서 둘 · 출처 제거 · 실제 셸 W1 키 147개 모두 xx 의사 글.
  - 재현: 고치기 전 실패 6(W1 키 147개 모두 en 대체) → 고친 뒤 통과. xx 소비 시험(`test_puzzle_overlays_fit` · `test_puzzle_header_fit` · `test_puzzle_layout` ·
    `test_theme_tokens_fonts` · `test_editor_titles` · `test_localization_flow` · `test_localization_manager`) 모두 통과(모듈 문장이 늘어난 xx에서도).
- **RB-06** `tools/development/uxh_check.gd` — `contrast_signature`(보이는 Control의 글자색·panel/normal 상자 바탕·테두리 — 움직임·크기와 무관) · `contrast_applies` ·
  `judged_combos`/`not_judged_combos` · `HIGH_CONTRAST_NOT_JUDGED`. 실제 화면 두 시험(`test_h02_h13_real_screens` — 메인 메뉴 서명 끔·켬 / `test_uxh_real_w1_h02_h10_h13` —
  화면마다 같은 움직임·글자 크기의 끔 조합과 비교)이 고대비 조합을 판정하지 않고 `UXH H13 NOT_JUDGED … 미구현 — 판정 불가` 줄로 센다(통과 수에 안 넣음).
  고대비가 생기면(서명이 바뀌면) 저절로 판정 조합에. 고장 시험: 같은 서명(투명도·크기만 바뀜) → 판정 4 · 미판정 4 / 색이 바뀐 서명 → 8 · 0.
  실측: `UXH H13 PASS … judged=56 problems=0 not_judged=56` · `UXH_REAL visits=358 judged_combos=4 not_judged_combos=4`(전에는 8조합 710방문을 통과로 셈).

- **Q-S8**(D-087) `tests/support/raw_dir_module_source.gd` = `extends RawDirModuleSource`(tools/module_validator — P4-FS 소유, 고치지 않음) 얇은 래퍼 — 몸통 0줄,
  쓰는 쪽(`test_security.gd` MT-180·181 · `test_spine_p4_doubles.gd`)은 그대로 preload. 옛 도우미와 다른 점 = 나열에서 `.import`·`.uid` 옆 파일을 빼지 않음(도구 것) —
  지금 쓰는 시험은 그 파일을 나열하지 않는다(MT-180·181 = `inspect_scene` · 단순 동작 = `valid/alpha_world` 위 수준·json만) → 세 suite + `test_module_cli` 통과(§5).
  도구 쪽 API 모자람 없음(FS 요청 없음). FS가 이번 라운드에 도구 출처의 숨김·`.remap` 처리를 바꾸면 시험도 같은 동작을 본다(합친 까닭).

## 3. 확인한 것 · 판별력 표

### ② RB-05 — 실제 W1 데이터 순회(변이 R33·R34 다시 넣기)
P4-I2가 이미 `tests/integration/ui/screen_tour.gd`를 실제 W1 + 견본 W2 셸(① W1 흐름 25멈춤 — 월드맵 W1·W2 잠김 카드 · 오프닝 컷신 · 탐험 HUD · 루미·바우 대화 ·
미션 패널 오퍼·진행 중·다시 보기 · 허브·퍼즐 일시정지 · 스테이지 선택 12타일 · 새 블록 카드 · 퍼즐 9상태 · **그 성공의 실제 grant 보상** + ② 화면 표 — 첫 실행
언어·별명 포함)로 바꿨고, AUTO-UXH 두 실제 시험도 같은 데이터를 쓴다 — 리뷰 기준(a6f300a)의 "빈 상태" 순회는 지금 없다. 변이를 **같은 뜻(56×56)** 으로 지금 코드에 넣어 확인:

| 변이 | 넣은 곳(지금 코드) | 결과 | 잡은 시험 |
|---|---|---|---|
| R33 스테이지 선택 타일 Compact 56×56 | `presentation/menus/stage_select/stage_select_screen.gd:15` `TILE_COMPACT` | **잡힘** | UX-A01 `test_hit_areas_min_size`(`1280x720/ko/stage_select:w1_board: …/Tile_s01 hit area 56.0x56.0 < 64x64` …) · AUTO-UXH `test_h02_h13_real_screens` · `test_uxh_real_w1_h02_h10_h13`(`UXH H13 FAIL … problems=128`) |
| R34 월드맵 섬 이름표 Compact 56×56 | `presentation/menus/world_map/world_map_screen.gd:21` `TAG_SIZE_COMPACT` | **잡힘** | UX-A01(`world_map:w1_cards: …/Tag_adventure_island · Tag_robo_factory hit area 56.0x56.0`) · AUTO-UXH 두 시험(`problems=32`) |

- 변이마다 `build/scratch/ft/mut.py`(정확히 한 곳 · 원본 바이트 보관) → 두 suite → 되돌림 → `git status` 제품 변화 0.
- **끝 코드(RB-06 뒤 — 판정 조합 4)로 다시**: R33 `15 | 3 failures`(UX-A01 · AUTO-UXH 둘 — `UXH H13 FAIL … judged=56 problems=64`) ·
  R34 `15 | 3 failures`(`problems=16`). 둘 다 **잡힘**(내 몫 변이 표 2/2).
- 실제 데이터 순회가 찾은 제품 문제: **0**(기준 실행 통과) — FH·FP에 넘길 것 없음.

### ⑦ RB-13 — AUTO-P4-01 W1 전체 대본이 "내용"을 보는가
- 확인(고치기 전): `w1_full`(214걸음)의 기대는 화면 ID · 보이는 노드 · 개수 · 번역 글 · 상호작용 대상뿐 — 들어간 stage_id · 보상 별·코인·XP는 보지 않았다(못 봄).
- 더함: 검출기 ⑥ `mismatch`(`p4_flow.gd` `check_values` — 걸음의 `check`, 기대가 맞은 뒤 상한 8 s 안에 맞아야 함) — `{"stage"}` = 지금 퍼즐 세션 stage_id(들어간 곳) ·
  `{"reward": {"stars": n}}` = 보상 화면에 **그려진** 칠한 별 그림 수 = n · 코인·XP·끈기 카드 글 = `get_last_grant()` 값의 번역 문장(0이면 카드 없음).
  `w1_full`: 미션 「시작!」 = 그 미션 첫 스테이지 · 「다음 단계」 = 다음 스테이지 · 스테이지마다 「실행」 뒤 보상 ★3·카드 값. `p3_shell`: 견본 퍼즐 = `engine_lab.s01`.
  분석기 · 고장 `wrong_value`(그 걸음 관찰한 stage_id·별 수를 바꿔 넣음 — blank와 같은 관찰 고장) · 계약 이름(`App` 경로 · `get_services` · `get_last_grant` ·
  `get_session` · `get_top_screen`) + 존재 시험. 창 짝 시험(`tests/ui/test_w1_playthrough_windowed.gd` — 같은 대본·몸통)도 저절로 ⑥을 본다.
- **판별력(실제 제품 고장 — headless `run_p4_flow.sh --plan w1_full --save empty`)**:

| 실행 | 넣은 고장 | 판정 | 잡은 것 |
|---|---|---|---|
| 깨끗한 실행 | — | `PASS … blank=0 mismatch=0` · 214/214 걸음 · 값 확인 24(시작 5 · 다음 7 · 보상 12) | — |
| V1 | `reward_screen.gd` 코인 카드에 XP 값(R15 꼴 — 그린 값만 틀림) | `FAIL … stuck=0 not_found=0 … mismatch=1` | `s01_run reward.coins want=코인 +36 got=코인 +35` |
| V2 | `reward_screen.gd` 「다음 단계」 = 다시 하기(R09 꼴 — 퍼즐 화면은 열림) | `FAIL … stuck=0 not_found=0 … mismatch=1` | `s01_next stage want=adventure_island.s02 got=adventure_island.s01` |

  (추정 — 옛 대본으로 돌려 보지는 않음) ①~⑤만이었으면 V1은 코인 글을 읽는 검출기가 없어 PASS, V2는 몇 걸음 뒤 다른 꼴(블록 수 막힘)로만 보였을 것 —
  ⑥은 그 걸음에서 값·목적지로 잡는다(두 실행 모두 ①~⑤ = 0). 남는 것: R05(스테이지 선택 별 합) ·
  R22(NPC 기호) · R26(추적 카드 n/m)은 이 대본 확인 밖(화면 시험 몫 — FH).

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-FT)

- **N-FT-01** V12의 범위 = C6 로그 + (돌았으면) W1 로그. 브리프는 "C6 로그" — 창 모드 suite에도 같은 갈래가 생길 수 있어 W1도 본다(W1 견본 `self_v12_w1_fail`). 모든 Phase에서 fail(단계 구분 없음).
- **N-FT-02** CR-I2-2 시험 위치 = `tests/unit/tools/`(내 소유 — 의사 로캘은 UI_UX_SPEC §9.3 L-4 시험 도구). 제품 단위 시험 파일(`tests/unit/application/localization/`)은 손대지 않음.
- **N-FT-03** RB-06 "판정 불가" 기준 = 테마 색 서명(글자색·상자 색)이 고대비 끔·켬에서 같음. 고대비가 모양·굵기만 바꾸는 방식으로 구현되면 이 서명을 넓혀야 한다(P6).
- **N-FT-04** ⑥ 고장 `wrong_value`는 관찰 고장(blank와 같은 꼴). 실제 제품 고장으로 잡히는지는 §5 변이 실행.

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor e6aa807 HEAD` | 참 |
| `python3 -I tools/ci/judge_ci.py --selftest` | `CI_SELFTEST RESULT: PASS cases=44 mismatches=0` |
| 옛·새 판정기 대조(`build/scratch/ft/cmp_judge.py`) | 기존 재생 견본 28개 결과·실패 목록 같음 · `self_v12_fail`·`self_v12_w1_fail`만 옛 PASS → 새 FAIL V12 |
| `run_tests.sh --add test_module_registry_flow --add test_ci_selftest` | `32 \| 0 failures` |
| R33 · R34 변이 × (`test_screen_hit_areas` + `test_uxh_check`) | 둘 다 `14 \| 3 failures`(UX-A01 + AUTO-UXH 실제 둘) — §3 |
| 묶음 12 suite(pseudo · IT-SM · RW · ST · 로캘 3 · uxh · xx 소비 5) | `84 \| 0 failures` |
| CR-I2-2 고치기 전 LocalizationManager로 `test_pseudo_locale_modules` | `2 \| 6 failures`(W1 키 147개 en 대체) → 고친 뒤 통과 |
| RA-07 W1 m01 코인 20→25 변이 × IT-SM 옛·새 | 옛 `11 \| 0` · 새 IT-SM-04 실패 |
| `test_auto_p4_01` · `test_playcheck_contract` · `test_spine_p4_doubles` · `test_security` · `test_module_cli` · 파이썬 분석기 suite | `56 \| 0 failures` |
| `run_p4_flow.sh --plan w1_full --headless --save empty`(깨끗 · V1 · V2) | PASS 214/214 · FAIL mismatch=1 · FAIL mismatch=1 — §3 ⑦ |
| R33 · R34 끝 코드 다시 | 각 `15 \| 3 failures` — §3 ② |
| `python3 docs/_shared/review/r1/run_all.py` · 계획 ID 추출 | `R1 ALL PASS`(192/192) · `total=656 r4=pass` |
| `git merge main`(d0d1b3b — P4-FD 정본 동기화, 문서만) | 충돌 0 |
| R2 `run_all.py` | 0(추적 파일 변화 없음) |
| **`tools/ci/run_ci.sh --phase 4`**(`0139cb6`, 깨끗한 트리) | run **`20261208T162619Z-0139cb6-lsys`** — `FAIL failed_checks=1` = R3 `not_executed=9`(ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09 — 전부 windowed) `failed=0` · C6 `1405 \| 0 errors \| 0 failures \| 0 orphans` 960.0 s · R1 `required=645 missing=0` · V12 `C6=0` · V3 `CHECK files=584 errors=0` · L1 `violations=0 files=668` · M3·M6 `stages_solved=12 checks=157` · S1 12 · G1 `dirty=False` |

## 5b. D-088(P4-FP 병합 뒤 — `git merge main` 7436e32, 충돌 0)

- **CR-FP2** `test_uxh_check.gd` `_open_session` 첫 줄 `_p.mark_stage_guides_seen(stage_id)`(H05 잠긴 스테이지 행 = 안내 없는 퍼즐 — Q-R1 되돌림 뒤 본 기록 준비).
- **CR-FP3** `p4_plans.gd` `p3_shell`: `open_puzzle` 뒤 `new_block_ok`(Box/Ok → NewBlockCard 안 보임) — 걸음 10 → 11, `test_auto_p4_01` 기대 `steps=11/11`.
  `w1_full`은 이미 처음 보는 블록마다 카드 걸음이 있다 — headless `run_p4_flow.sh --plan w1_full --save empty` = `PASS … mismatch=0`(바꿀 것 없음).
- **CR-FP4** LK-T02 예열(`_warm_up`·`WARMUP_MARGIN_MS`) 지움 — 판정 그대로, 예열 없이 `LK_T02 nodes=[528 ×10] objects=[3869 ×10]` 통과.
- 확인: `test_uxh_check` · `test_auto_p4_01` · `test_scene_transition_leaks` · `test_playcheck_contract` = `30 | 0 failures`.
- **D-088 끝 CI** run **`20261208T173501Z-b80df03-x4bg`**(`--phase 4`, 깨끗한 트리 `b80df03`): `FAIL failed_checks=1` = **R3 `not_executed=9`(창 모드 9뿐) `failed=0`** ·
  C6 `1464 | 0 errors | 0 failures | 0 orphans`(972.4 s) · R1 `required=645 missing=0` · V12 `C6=0` · G1 `dirty=False` → 끝 조건 충족(병합 가능 지점 `b80df03`).

## 6. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 왜 |
|---|---|---|---|
| CR-FT-1 | `tests/module/module_case_runner.gd` · `tests/fixtures/modules/manifest_cases/module_case_table.gd`(단계 6 소유자 없음 — Queen) | 표 구동 MT의 `pending` 갈래(대조 실패를 줄로만 남김)를 지우거나 그대로 둠 | 지금 표에 `pending` 0이고 V12가 그 줄을 FAIL로 세서 조용히 통과할 길은 없다 — 지우면 더 단순 |
| CR-FT-2 | FD — TEST_PLAN §4.2(v0.7.13 "`PENDING` 표식 검사" 줄 — 이름 비어 있음) | **검사 ID = `V12`** · 출력 = `verdict.json`/`summary.md`의 `V12` 행(값 `C6=<n> W1=<n>` + 처음 표식 줄 3) · 범위 = C6 로그 + 창 모드 W1을 돌렸으면 그 로그 · 표식 = 대문자 낱말 `PENDING`(앞이 글자·숫자 아님 — 소문자 `pending=0`은 아님) · 자기 시험 견본 `self_v12_pass`·`self_v12_fail`·`self_v12_w1_fail`(SELF 표 밖, `test_ci_selftest.gd` `test_pending_marker_lines_fail_the_run`). V 표에 V12 행 하나 | 판정기 새 검사 ID |
| CR-FT-3 | FD — TEST_PLAN §4.1 C6 행 | 5000 s — **이미 반영됨**(main ba352fc, v0.7.13) · 코드도 같은 값(`6cb568b`) | D-086 |
| CR-FT-4 | FD — UI_UX_SPEC §11.1 UX-H13 줄 · P4 보고서 미구현 표 | "고대비 조합 = 미구현(§7.1 고대비 모드 P6) — AUTO-UXH가 `NOT_JUDGED`로 보고, 판정 불가(사람 확인 대상 아님 — 기능 없음)" | RB-06 |
| CR-FT-5 | 각 소유자(`test_puzzle_layout.gd` `register_module_pseudo` · `test_theme_tokens_fonts.gd` 모듈 xx) | 손으로 하던 모듈 xx 등록은 이제 겹침(해 없음 — 같은 값으로 바꿈) — 지워도 됨 | CR-I2-2 |
| CR-FT-6 | FD — TEST_PLAN AUTO-P4-01 설명(있으면) | 검출기 ⑥ 값·목적지(mismatch) 한 줄 | RB-13 |
