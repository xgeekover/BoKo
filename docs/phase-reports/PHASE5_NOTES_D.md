# Phase 5 메모 — P5-D 단계 3 (자동 대리 점검 W2~W4) (작업자 메모, 정본 아님)

> 지시: Queen → P5-D(2026-12-12). 지시문 = `PHASE5_STEP3_BRIEF.md` 1절 · 3절 · 4절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절). 기준 커밋 `ec71a0c`
> (`git merge-base --is-ancestor ec71a0c HEAD` 참) → Queen "CI 끝" 뒤 `git merge ac17ae7`(충돌 0). 소유 = `tools/development/auto_playcheck/**` ·
> `tools/development/{ui_check,uxh_check}.gd` · 이 메모. 읽은 것: `PHASE4_NOTES_{D,FT,I2}.md` · `PHASE5_NOTES_{E1,E2,P}.md` · CODING_ENGINE 3.3절(ED-CUR) ·
> `presentation/editor/{block_editor,block_view,param_popover,program_area_view,palette_view,coding_editor_screen}.gd` · `core/domain/coding/program_model.gd` ·
> `core/application/stage/stage_manager.gd` · 월드 데이터 4개. 임시 파일 = `build/scratch/p5d/`(git 무시 — 진단 대본·what-if·고장 스크립트, 커밋 안 함).

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| ① | 월드 데이터 대본 `p4_worlds.gd`(`w<n>_full` · `all_worlds`) — `p4_plans.gd` W1 고정 목록 지움 | 끝 | `9cae33e` · `9304ab7` |
| ② | `p4_flow.gd` 새 대상·걸음·검출기 + 분석기 ⑦ · `p4_main.gd --save=worlds_done:<k>` · 런처 대본별 기본값 | 끝 | `9cae33e` · `9304ab7` |
| ③ | headless 실행 W1~W4 · all_worlds — **제품 결함 3개가 W2·W4를 막음**(5절) | 끝 | — |
| ④ | Queen 확인: 칩 자리에 변수 = 끌기뿐인가 | 끝 — **그렇다(CD-2)** | — |
| ⑤ | what-if · 우회 실행(되돌림 — 6절): W2 = 튜토리얼 본 기록(「건너뛰기」와 같음) · W4 = CD-1 한 줄 임시 고침 | 끝 — **W2 188/188 · W4 268/268** | — |
| ⑥ | 고장 시험(제품 7 + 관찰 3) | 끝 — **10/10 잡힘**(6절) | — |
| ⑦ | 창 모드 | **창 확인 대기**(작업 중 화면 잠김 · 풀린 뒤엔 Queen 창 CI 중이라 창 실행 금지 — Queen "창 끝" 뒤 몫) | — |
| ⑧ | 끝 CI `--phase 5` · R1 | 끝 — run `20261211T215720Z-c4582e1-69ei` FAIL 2 = R3·PR1뿐(4절) | `c4582e1` |

## 2. 만든 것 · 바꾼 것 (모두 `tools/development/auto_playcheck/`)

| 파일 | 무엇 |
|---|---|
| `p4_worlds.gd`(새) | 모듈 루트의 manifest(content_kind = world) · world.json · stages · Core blocks.json에서 대본. 구간 = 월드 하나: 들어가기(1번 = 첫 실행 · 혼자 2번+ = 메인 메뉴 「월드맵」 · 이어 = 앞 구간 끝 월드맵) → (오프닝 ⏭) → 조작 카드 ✕ → 미션마다 받는 길(첫 미션 = NPC hub_anchor로 걸어가 E · 같은 NPC + 허브 완료 대사 뒤 = 그 자리 E · 「새 섬 보기」 뒤 = 월드맵 → 그 섬 → 📋 · 그 밖 = HUD 🗺 → 📋) → 스테이지마다 ★3 기준 해답을 사람 손 길로 → 보상 ⑥ → 주 행동(다음 단계 · 새 섬 보기 = 해금 흉내로 계산 · 섬으로) → 월드 완료 흐름(completion.cutscene·finale: 「WorldStory」 줄 → 완료 대사 → 컷신 ⏭ → (finale) 끝 화면 ⑥ → 「월드맵」) → 월드맵 카드 ⑥. 힌트 2·3단계를 월드마다 한 번(둘째 미션 첫 비튜토리얼 스테이지) 들름 |
| `p4_plans.gd` | `W1_ID`·`W1_MISSIONS`·`W1_DIR`·`Tag_robo_factory`(옛 견본 id) 지움 → `plans()`(월드 수만큼) · `plan()`이 p4_worlds에 맡김. p3_shell 그대로 |
| `p4_flow.gd` | 대상 `prog:<main\|functions>/#n/List_<칸>/#n/Head/Chip_<입력>`(화면 차례 그대로 — `#n` n번째 블록, `*` 식 칸 안) · 기대 `block`(그 자리 블록 종류) · 걸음 `set_value`(칩 글 읽기 → 말풍선 ±10·±1 → 바깥 누름 → 칩 값 ⑥) · 끌기 `align: ghost`(유령 가운데를 칸 가운데에) · `ux`(⑦) · ⑥ `chip`·`map`(카드 별 n/m·진행)·`ending`(끝 화면 별·끝낸 섬) · 글 대조에 자동 번역 라벨(키 그대로 둔 이름표) · 넘김: 막대 띠 뺀 보이는 영역 · 세로 다음 가로(가로 막대 위 휠) · 휠 상한 80 · `mark` 사건 |
| `analyze_p4_flow.py` | ⑦ ux(판정 줄 끝에 `ux=` — 기존 `starts_with` 단언 그대로) · 대본 표시(mark) 요약 |
| `p4_main.gd` | `--save=worlds_done:<k>`(앞 k 월드 ★3 끝 저장 — 월드·미션·스테이지 기록 · 열림 계산 · 본 블록 · 본 튜토리얼) |
| `run_p4_flow.sh` | 대본별 기본(p3_shell = first_run_done·p3_engine·600 s / w1_full·all_worlds = empty·res://modules·1800·3600 s / w<n>_full = worlds_done:<n-1>·res://modules·1800 s). **견본 루트 `p4_w2` 안 씀**(Queen) |

대본 걸음 수(`P4Plans.plans()`): p3_shell 11 · w1_full 209 · w2_full 189 · w3_full 179 · w4_full 268 · all_worlds 839(set_value 62 · 끌기 55 · ux 110).
`ui_check.gd`·`uxh_check.gd`는 바꾸지 않았다(⑦은 ui_check 판정 몸통을 그대로 부른다 — 크기 사각형만 N-D03).

## 3. 정본과 다르게 한 곳 · 정한 것 (N-Dnn)

- **N-D01 화면 순회 = 실제 플레이 길**: 지시문 3절 2의 화면 순회(4섬 월드맵 · 끝 화면 · 힌트 2·3단계 · 안개 · 연결 표시)를 `tests/integration/ui/screen_tour.gd`(P5-I 소유)가 아니라 **대본 ⑦ ux 걸음**으로 했다 — 실제 데이터로 실제 길에서 연 상태(빈 `{}` 없음): 스테이지마다 해답을 다 만든 뒤 · 보상 · 스테이지 목록 · 힌트 마지막 단계 · 끝 화면 · 월드 끝 월드맵. 안개(W3)·연결 표시(W2 장치)는 그 스테이지 퍼즐 상태로 들어간다. 함께 풀기(W4 s12 `solve_together` — 평가 실패 3번 뒤 권유)는 대본에 넣지 않았다(★3 한 번에 깨는 대본 — 사람 확인 몫, 7절).
- **N-D02 🎬 고르기 칸**: 실제 데이터에 처음·끝 이야기를 둘 다 가진 월드 없음(W1 = 오프닝만 · W2·W4 = 완료만 · W3 = 없음) → 결함 아님(Queen). 견본 시험 몫 = `tests/integration/ui/test_world_complete_flow.gd` `test_main_menu_discards_then_the_world_map_story_picker_replays_the_last_story` · `test_a_single_story_plays_without_the_picker`. 도구 안에 가짜 월드를 만들지 않았다.
- **N-D03 ⑦ 크기 사각형**: 대본이 휠로 넘긴 임의 위치라 넘겨 보는 영역 가장자리에 걸린 조각(176×11 등)이 생긴다 — 첫 실행 26줄이 모두 그것. ⑦은 가장 가까운 넘길 수 있는 ScrollContainer 안이면 **그 사이 조상만** 겹친 사각형으로 잰다(`play_rect`). 그 밖 자르는 조상은 CR-F4 그대로 · 수치·문장은 `min_size_problems`와 같다. 화면 시험(UX-A01)의 판정 뜻은 그대로(ui_check 안 바꿈).
- **N-D04 프리셋 변수**: 대본은 정본(DATA_MODEL 7.6 "스테이지가 미리 만들어 둔 변수")대로 팔레트 `preset_variables`가 프로그램에 **있다고** 보고 「변수 만들기」를 누르지 않는다 → 지금 제품에서는 W4 s05에서 막힌다(CD-1 — 결함을 그대로 잡는다, 꾸며서 넘기지 않음).
- **N-D05 칩 자리 식 = 끌기 + 표시**: Queen 지시대로 끌기로 진행하고 걸음에 `mark: drag_only …(CD-2)`(요약 summary.md "대본 표시"). 미리 채운 값(AUTOFILL) 바꿔 끼우기 끌기는 표시하지 않았다 — 누르기 길이 있다(그 식 선택 → 지우기 → 빈 ◇ 누르기 → 타일).
- **N-D06 headless 창 크기**: headless는 `--resolution`을 받아도 1280×720(Compact) 그대로였다(실측 — 같은 사각형) → headless 실행은 모두 Compact. Regular는 창 모드 몫(창 확인 대기).

## 4. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor ec71a0c HEAD` · `git merge ac17ae7` | 참 · 충돌 0 |
| 대본 | `godot --headless --script build/scratch/p5d/plan_dump.gd`(임시) | 처음 = 안쪽 클래스가 바깥 static 함수를 못 부름(파스 오류) → 고침 → 6 대본 만들어짐(2절 걸음 수) |
| W1 | `run_p4_flow.sh --plan w1_full --headless` | 1회 FAIL ux=26(전부 스크롤 가장자리 조각 — N-D03) → 고친 뒤 **PASS 209/209** · ⑥ 0 · ⑦ 29상태 407개 0 · 159 s |
| W2 | `--plan w2_full --headless` | **FAIL not_found=1 @ `w2_s01_b04_interact`** 13/189 — 제품 결함 CD-3(튜토리얼 코치 구멍이 화면 밖 타일) |
| W3 | `--plan w3_full --headless` | 1회 not_found @ s08 else 빈 자리(가로 막대 밑 — 도구 넘김 고침) → **PASS 179/179** · ⑦ 25상태 0 |
| W4 | `--plan w4_full --headless` | **FAIL stuck @ `w4_s05_b04_value_variable_into_steps`** 106/268 — 제품 결함 CD-1(프리셋 변수 없음 → 변수 타일 꺼짐) + ⑦ ux 1(CD-4) |
| W4 끝 구간 | `build/scratch/p5d/run_tail.sh clean`(임시 — W1~W3 + W4 m01~m03 끝 저장으로 W4 m04 대본 걸음만) | 넘김 고침 3번 뒤 **49/49 완주** — s12(함수·변수·함수 안 칩 자리 변수 끌기) → 보상 ⑥ → 완료 대사 → 엔딩 컷신 ⏭ → 끝 화면 ⑥(별·끝낸 섬) → 월드맵 카드 ⑥. 찾은 것 = ⑦ ux 1(CD-4) |
| 이어 돌리기 | `--plan all_worlds --headless` | **FAIL @ `w2_s01_b04_interact`** 220/839(W1 전부 + W1→W2 월드맵 → 들어가기 → 조작 카드 → 오토에게 걷기 → 수락 → s01) — CD-3 |
| Queen ②③ | `build/scratch/p5d/chip_probe.gd`(임시 — 실제 셸 W4 s05) | 5절 CD-2 표 |
| CD 확인 | `build/scratch/p5d/plan_probe.gd`(임시) coach · preset | 5절 CD-1 · CD-3 |

| 끝 CI | `tools/ci/run_ci.sh --phase 5`(깨끗한 트리 `c4582e1`) | run **`20261211T215720Z-c4582e1-69ei`** · `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3 `not_executed=9 failed=0`(창 모드 9) · PR1 `not_run`**(`--rehearsal` 안 줌)뿐 · C6 1,598 testcase 실패 0(V2 all 0 · V11 orphans 0 · 1,108 s) · R1 `required=653 missing=0` · CU1 PASS merges=3 · M3·M6 `modules=4 errors=0 stages_solved=44` · S1 44 · V3 `files=633 errors=0` · L1 `violations=0 files=722` · G1 `dirty=False` |
| 끝 코드 재실행 | `--plan w1_full` · `--plan w3_full`(`c4582e1`) | **PASS 209/209**(160 s · ⑦ 29상태 407개 0) · **PASS 179/179**(180 s · ⑦ 25상태 359개 0) |
| R1 | `python3 docs/_shared/review/r1/run_all.py` | 1회 API-USE 1(메모 문장의 빈 모델 생성자 표기) → 풀어 씀 → `R1 ALL PASS` |
| what-if 1 | CD-1·CD-3 임시 고침(`build/scratch/p5d/whatif.py` — 되돌림) `--plan all_worlds` | CD-3 고침 후보(`coach_target`에서 `reveal_tile`)가 **안 먹음** — 같은 자리 220/839(넘김 v = 0 그대로: 팔레트가 블록을 넣을 때마다 다시 만들어져 그 전에 넘긴 것이 사라지는 것으로 보임 — 추정, 고침 방법은 단계 6 몫) |
| W2 우회 | `build/scratch/p5d/seg_probe.gd`(임시 — W1 끝 저장 + `seen_tips` "tutorial:robo_factory.s01" = 아이가 튜토리얼 「건너뛰기」를 누른 뒤와 같은 기록) w2 구간 대본 그대로 | **DONE 188/188 · 검출기 0** — s01~s10 · s09 「새 섬 보기」 → 월드맵 → W2로 돌아와 m05 · 완료 대사 → 완료 컷신 `factory_complete` ⏭ → 월드맵 카드 30/30 |
| W4 what-if | CD-1 한 줄 임시 고침(`_restore_program` 빈 프로그램 = 프리셋 변수 — 되돌림) `--plan w4_full` | **268/268 완주** · ⑥ 0 · 끝 화면 별·끝낸 섬 · 카드 · 남은 것 = ⑦ ux 9(전부 CD-4 「변수 만들기」 197×54) · 표시(mark) 5 = CD-2 끌기 걸음(s05·s06·s07·s09·s12) |

## 5. Core 결함 (단계 6 Core PATCH 후보 — 고치지 않음) · 관찰

### CD-1 (높음) 팔레트 `preset_variables`가 프로그램에 선언되지 않는다 — W4 s05·s06·s09는 GUI로 ★3을 못 낸다
- 재현(실제 셸 · W4 s05 · `plan_probe.gd preset`): 스테이지에 들어가면 변수 띠 = 「변수 만들기」뿐(`Var_v1` 없음) · 팔레트 `value_variable`·`variable_change` = 꺼짐(`core.editor.palette.need_variable` "Make a variable first") → 「변수 만들기」 → `v1` 이름 `core.var.preset_a`·처음 값 **0**(프리셋 = 1 · s06은 이름 `core.var.fuel`) → ★3 기준 해답 그대로 만들어 「실행」 → 90 s 안에 보상 화면 없음(성공 못 함).
- 원인: `core/application/stage/stage_manager.gd` `_restore_program` 끝이 초안·시작 프로그램이 없으면 프리셋 없는 빈 모델(`new` 생성자)을 돌려준다 — `ProgramModel.empty(palette.preset_variables)`(CODING_ENGINE 567줄 시그니처)를 쓰지 않는다. 처음 값을 바꾸는 편집기 길도 없다(`EditOp.set_variable_initial`을 부르는 presentation 코드 0).
- 영향: 프리셋이 있는 W4 s05(처음 1) · s06(1 · fuel) · s08(0 · preset_b — 만들기로 풀 수는 있음) · s09(1). headless 시험·콘텐츠 검증은 기준 해답 JSON이 `variables`를 직접 들고 있어 못 잡는다(편집기를 거치지 않음).
- 제안: `_restore_program`의 빈 프로그램 = `ProgramModel.empty(PaletteSpec.from_dict(stage.palette).value.preset_variables)`(시작 프로그램·초안에도 프리셋이 없으면 더할지 정본 결정). what-if(6절)에서 이 한 줄로 W4가 지나간다.

### CD-2 (높음 — Queen 확인) 숫자 칩 자리에 변수(식)를 넣는 길이 끌기뿐
- ① 필요한 스테이지(기준 해답 — 성공 해답 **모두**): W4 s05 · s06 · s07 · s09 = `move_forward.steps = value_variable` · s12 = 함수 f1 안 `repeat_times.count = value_variable`. W1~W3 = 0.
- ② 다른 길(실제 셸 W4 s05 `chip_probe.gd` + 코드):

| 길 | 결과 |
|---|---|
| 탭 — 커서 = 앞으로 가기 바로 뒤 → `value_variable` 타일 | 거절 말풍선 `core.editor.tap.need_slot`("Put this block in a ◇ slot") · 블록 수 그대로 |
| 탭 — 앞으로 가기 선택(머리) → 타일 | 같은 거절 |
| 칩 누름 | 숫자 말풍선 — 누를 것 `Step-1`·`Step1`뿐(범위 1~9라 ±10 없음) |
| 키보드 — 선택 → Enter | 같은 숫자 말풍선(`_open_first_chip`) · ↑↓ 선택 · →← 안·밖 · Del · Alt+↑↓ · Ctrl+D — 입력 자리로 커서를 옮기는 키 없음(`block_editor._handle_key`) |
| 힌트 3단계 유령 | 칩 자리 식은 따로 유령(`GhostStrip.literal_params`가 식을 뺌) → 누르면 같은 `_tap_add` → 같은 거절(코드) |
| (대조) 끌기 → 칩 위 | 됨(`Socket_input_steps` 안 `value_variable`) |

  원인: ED-CUR3 `tap_target`이 빈 **식 슬롯**만 본다(`_first_empty_in` → `_expr_slots_of` = 블록 정의 `slots`, 입력 `inputs`의 `accepts_expression`은 안 봄) · 리터럴이 늘 있는 입력은 "빈 칸"이 아니다 · 칩은 role chip(말풍선)이라 커서를 그 자리로 옮기지 못한다.
- ③ 재현: W1~W3 끝 저장 → W4 s05(「변수 만들기」 — CD-1 때문) → 「N번 반복」 → 「앞으로 가기」 → 「변수」 타일 누름 → 거절. 칩 누름·Enter = ±만.
- UX-H09("키보드만으로 블록 편집 전부") · 탭만으로 만들기(PRD 페르소나 A) 위반 — 아이가 W4 s05·s06·s07·s09·s12를 끌기 없이 못 푼다.

### CD-3 (높음) W2 s01 튜토리얼 3단계 — 코치 구멍이 팔레트 밖으로 넘친 타일 자리(제어 바 💡 위)에 뚫린다(Compact)
- 재현(실제 셸 headless 1280×720 · `plan_probe.gd coach`): t1 「N번 반복」 → t2 「앞으로 가기」 → t3 강조 `palette_block:interact` — 그 타일 `[1080, 645, 176×64]`이 팔레트 넘김 영역 `[1080, 168, 184×368]`(v = 0) 아래 · 구멍 `[1072, 637, 192×80]` = 제어 바 `ControlBar/Hint` 위(타일 가운데 누름 = 💡) · 팔레트 전체(▼ `ScrollDown` 포함)는 `Dim0` 밑(▼ 4번 눌러도 v = 0 · 휠 30번 v = 0) → 아이는 「건너뛰기」밖에 못 한다.
- 원인: `coding_editor_screen.coach_target("palette_block:…")`가 `palette_view.reveal_tile(t)`(주석 "코치 마크 palette_block:<id>"용으로 이미 있는 함수)를 부르지 않는다 · 코치 구멍은 넘김 영역 자름을 보지 않는 `get_global_rect` · 팔레트는 타일의 조상이라 "기다리는 사건의 단추" 구멍(P4-FP)에서 빠진다.
- 제안: `coach_target`의 palette_block에서 `reveal_tile` 뒤 돌려줌(what-if 6절 — 이 한 줄로 W2 s01 통과) · 코치 구멍을 보이는 사각형으로.

### CD-4 (중간) UX-A01 — 변수 띠 「변수 만들기」 197×54 < 64(Compact · W4 변수 스테이지마다)
- `presentation/editor/program_area_view.gd` `set_variables` `mk.min_size = Vector2(64.0, 48.0)` · 보조 그룹 아님 → 64 기준. W1 화면 순회에는 이 단추가 없다(변수 블록 없는 팔레트) → 실제 W4 데이터에서 처음 보임(⑦).

### 관찰(결함 판정 아님)
- O-1 Compact W4 s12 `variable_set v1 = 6` 머리가 프로그램 영역(400 px)보다 넓어 값 칩이 세로 막대 밑에 반쯤 — 가로로 넘겨야 누를 수 있다(넘길 수 있음 = UX-A01·clipped 규칙 통과). W3 s08 깊은 중첩도 가로 막대가 생긴다. 사람 확인 몫(7절).
- O-2 `ui_tour.gd`(Core — 동결): module_id 문자열 0(R-8 아님) · W2 모드 대표 화면이 W1에 묶임(`_sample_stage` = 첫 월드 첫 스테이지) · 보상 = `open_modal(&"reward", {})` 빈 인수(RB-05 꼴) · 끝 화면 없음 → **Core 결함 후보**(Queen — 단계 6에서 PATCH 여부 결정).

콘텐츠 결함: 없음(막힌 곳 셋은 모두 Core — 같은 데이터가 what-if에서 지나간다, 6절).

## 6. 고장 시험(P4-FT 꼴 — 제품 한 곳을 일부러 틀리게 → 대본 → 되돌림 · 커밋 안 함, 끝에 `git status` 제품 변화 0)

스크립트 = 작업 폴더 밖 임시(`fault.py` — 한 곳 바꿈·원본 보관). 실행 = W1은 `run_p4_flow.sh --plan w1_full`, 그 밖은 "끝 구간"(`build/scratch/p5d/tail_probe.gd` —
W1~W3 + W4 m01~m03 끝 저장으로 **실제 W4 대본의 마지막 미션 걸음 그대로** 49걸음 — 고장 없는 실행 = 49/49).

| # | 넣은 고장(제품) | 잡은 걸음 · 검출기 | 판정 |
|---|---|---|---|
| F1 | 보상 「새 섬 보기」 = 월드맵 대신 허브(`reward_screen.gd`) | `w1_s10_new_world` ③ stuck(want world_map + `Tag_robo_factory` · got explore_hud) 156/209 | **잡힘** |
| F2 | 마지막 월드 완료 흐름 then = 월드맵(끝 화면 건너뜀 · `game_manager.gd`) | `w4_m04_cutscene_skip` ③ stuck(want ending · got world_map) 40/49 | **잡힘**(첫 꼴은 안 쓰는 변수 경고 = 컴파일 실패라 판별 아님 → 컴파일되는 꼴로 다시) |
| F3 | 끝 화면 모은 별 +1(`ending_screen.gd`) | `w4_m04_ending` ⑥ mismatch ending.stars(want "Stars collected: 132" · got 133) | **잡힘** |
| F4 | 월드맵 카드 별 −1(`world_map_screen.gd`) | `w4_end_card` ⑥ mismatch map.stars(36/36 · got 35/36) | **잡힘** |
| F5 | ED-CUR2 — 감싸는 블록 뒤 커서가 몸 안이 아님(`program_model.gd`) | `w4_s12_b08_move_forward` ③ stuck(블록 자리 `prog:functions/#0/List_body/#0/List_body/#0`) 17/49 | **잡힘** |
| F6 | 숫자 말풍선이 보이는 값 + 1을 프로그램에(`param_popover.gd`) | `w4_s12_b17_value_6` ⑥ mismatch chip(want 6 · got 7) | **잡힘** |
| F8 | 월드 완료 흐름에서 NPC 완료 대사 뺌(T10 `outro_mission` · `game_manager.gd`) | `w4_s12_mission_end` ③ stuck(want dialogue) 37/49 | **잡힘** |
| T1~T3 | (도구 관찰 고장 `wrong_value`) 끝 화면 · 월드맵 카드 · 칩 걸음 | 각 ⑥ mismatch=1 · `caught=yes` | 새 ⑥ 셋의 판별력 |

7/7 제품 고장 + 3/3 관찰 고장 잡힘. 남는 것(이 대본이 보지 않음 — 화면 시험·사람 몫): 컷신 안 내용 · 안개 칸 그림(headless 그림 없음) · 연결 표시 그림 · 끝 화면 연출.

## 7. 사람만 할 수 있는 점검(창 확인 대기 포함)

- 창 모드 대본 실행(그림 판정 ⑤ · 실제 그리기) — 화면 잠김(창 확인 대기). 풀리면 `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan all_worlds`(Regular 창 크기는 `--size 1920x1080`).
- 재미·헷갈림·이야기 흐름(MAN 몫) · 컷신·끝 화면 연출 느낌 · 안개·연결 표시가 아이에게 읽히는가 · O-1 가로 넘김이 손으로 자연스러운가 · 함께 풀기 권유(실패 3번)의 말투·때.

## 8. Queen 결정 요청 · 변경 요청

- **Q-D1** CD-1·CD-2·CD-3을 단계 6 Core PATCH에 넣을지(셋 다 아이 길을 막음 — CD-1·CD-3은 한 줄 고침 후보, CD-2는 정본 결정 필요: 칩 말풍선에 「◇ 식 넣기」 · 또는 ED-CUR3에 식을 받는 입력 포함).
- **Q-D2** CD-4 「변수 만들기」 크기(64) — 화면 작업자.
- 변경 요청(P5-I — `tests/**`): 없음. 참고 — P5-I의 4월드 화면 순회가 W4 상태를 열면 CD-4가 UX-A01에 걸릴 것(같은 판정).
