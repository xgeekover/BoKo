# Phase 6 메모 — P6-LG 배움 노트 (단계 1b) (작업자 메모, 정본 아님)

> 지시: Queen → P6-LG(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.8절 · 5절(공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `PHASE1_WAVE1_BRIEF.md` 2~5절).
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 — LG = `guide.json`·`learn.json`(`core.learn.*`) · N-S-06·07) · `PHASE6_NOTES_AX.md`(🔊 · 고대비 · N-AX-12) ·
> `PHASE6_NOTES_ED.md` · `PHASE6_NOTES_AR.md`(NewBlockArt) · UI_UX_SPEC v0.4.17 2.1절 「P6 새 화면」 · 4절 · WF-13 · WF-10 · GAME_DESIGN 7.2절 ④ · F10 ·
> CODING_ENGINE 블록 목록(= `BlockRegistry` 그대로 읽음) · DATA_MODEL 12.3절(`ui_state` — 읽기만).
> 기준 커밋 `7c5b5aa`(처음 `merge-base --is-ancestor` 거짓 → `git merge --ff-only main` 성공 후 참). 임시 파일 = `build/scratch/LG/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | ff 병합 `d0596e4 → 7c5b5aa` · `--import` 종료 0 |
| A. 문구(`guide.json` · `learn.json` ko·en) | 완료 | 글자 수 범주 실측 — 4절 |
| B. 화면(`learning_guide/` 모델 · 화면 · 씬) | 완료 | `check_scripts` 오류 0 · `check_layers` 0 · i18n 0 · 글꼴 글자 0 |
| C. 일시정지 「📖 배움 노트」 | 완료 | 화면 표에 있을 때만 보임(N-LG-02) |
| D. 시험 | 완료 | 화면 기능 8 + 맞춤 2 testcase · 실패 0. 등록 시험(임시 — 되돌림)으로 순회 시험 영향 확인 — 4절 |
| E. 최종 CI | 완료 | run `20261213T044530Z-ae38004-xc1p` — 4절 끝 |

## 2. 만든 것 · 고친 것

| 파일 | 무엇 |
|---|---|
| `presentation/menus/learning_guide/learning_guide_model.gd` (새) | `LearningGuideModel` — 탭 내용 계산(읽기 전용). 블록 = `BlockRegistry` + `ui_state.seen_blocks` · 배운 것 = `WorldRegistry` 학습 목표 + `ProgressionService.learning_progress` · 이야기 = 월드 컷신 id + `first_entered_at`·완료 · 도장 = `process_stamps` · 분류 = `core/data/learning/categories.json` · 튜토리얼 = `stage.tutorial_steps()` + `seen_tips`. 저장 쓰기 없음 |
| `presentation/menus/learning_guide/learning_guide_screen.gd` · `.tscn` (새) | 화면(WF-13) — 머리줄 ← 📖 · 탭 5(HFlow) · `Page_<tab>` · 블록 상세(1.5배 실물 블록 · desc · help · 예시 · NewBlockArt · 개념 · 🔊) · 배운 것 ✔/○ · 일지(이야기 · 도장) · 어른 설명 · 튜토리얼 다시 보기 카드 |
| `presentation/menus/pause/pause_menu.gd` | 「📖 배움 노트」 단추(설정 앞) — `ui.push(&"learning_guide", {tab: &"blocks", stage_id})`. 화면 표에 있을 때만. 닫히면 그 단추로 초점 |
| `localization/{ko,en}/guide.json` (새) | `core.ui.guide.*` · `core.ui.status.guide_*` · `core.ui.status.stamp_*` · `core.parent.guide.*` |
| `localization/{ko,en}/learn.json` (새) | `core.learn.<6 분류>.title·kid·parent·question` |
| `tests/integration/ui/test_learning_guide.gd` (새) | 모델(데이터·진행 계산) · 탭마다 그린 값 · 🎬 목적지(대기 Route) · 퍼즐에서 연 노트 비활성 · 일시정지 📖 push/Esc pop/초점 복귀 · 키보드 길 · 다시 보기 · 저장 쓰기 0 · 움직임 줄이기 — 8 testcase |
| `tests/integration/ui/test_learning_guide_layout.gd` (새) | 셸에서 탭 5 × Regular·Compact × 보통·큰 글자 × 고대비 끔·켬 × ko·en·xx = 120 조합 맞춤 + 일시정지(퍼즐 — 가장 긴 열) + 📖 12 조합 — 2 testcase |

`core/data/learning/**`는 바꾸지 않았다(기존 `categories.json`을 읽기만 — 새 데이터 형식 없음).

## 3. 벗어남 · 결정 (N-LG)

| ID | 무엇 | 왜 |
|---|---|---|
| N-LG-01 | WF-13 키 `core.ui.guide.unseen_count` → `core.ui.status.guide_unseen` · `core.ui.guide.story_in_hub` → `core.ui.status.guide_story_in_hub` | `core.ui.guide.*`는 `text_limits.json` 버튼 범주(6/14)라 문장이 UX-A07에 걸린다(규칙 = D 소유 — N-AX-12와 같은 처리). 탭 이름도 버튼 상한 안으로 줄임(「어른을 위한 설명」 → 「어른 설명」 · 「튜토리얼 다시 보기」 → 「튜토리얼」) |
| N-LG-02 | 일시정지 📖은 **화면 표(`UIManager.SCREENS`)에 `learning_guide`가 있을 때만** 보인다 | UI_UX_SPEC 4절 "화면이 생길 때까지 … 누르면 아무 일 없는 버튼을 두지 않는다" · D-061 목적지 규칙. 등록은 I0(6절 CR-LG-1) — 등록 전에는 시험이 기록용 UIManager(`has_screen` 참)로 단추·요청을 확인 |
| N-LG-03 | 이야기 다시 보기 단추 = GameManager 전이표가 **지금** 허용할 때만 켬. 못 볼 때 안내 = 전이표가 HUB를 허용하면 "섬에서 볼 수 있어"(WF-13), 아니면 "월드맵에서 볼 수 있어" | 지금 `replay_world_intro`·`replay_world_complete` = WORLD_MAP만 · 일시정지 중 불가 → 허브 일시정지·퍼즐에서 연 노트에서는 늘 거부된다. 거부될 요청을 누르게 하지 않고, 안내 글이 사실과 맞게. 전이표가 바뀌면(CR-LG-3) 글도 따라 바뀐다 |
| N-LG-04 | 학습 목표 ✔ = 그 목표를 가진 스테이지를 **모두** 끝냄(`learning_progress` completed ≥ total > 0) · ○ = 아직. 숫자·퍼센트 없음 | PROG-022 "달성 여부" · SCN-05 "다 끝내면 completed = total". 아이 글 「해냈어 / 아직」 + 아이콘(✔ = `check.svg` · ○ = 테마 글자색 고리 — 색만으로 구분하지 않음) |
| N-LG-05 | "만나 본 생각"(배운 것 · 어른 설명의 만남 표시) = 본 블록의 `concepts` ∪ 끝낸 스테이지가 하나라도 있는 학습 목표의 `category` | 정본에 만남 기준이 없다. 둘 다 저장·데이터에서 계산 |
| N-LG-06 | 예시 프로그램 = 데이터로 만든 정적 그림: 칸 있는 블록 → 문장 칸마다 **본** 단순 명령 하나 · 식 칸 = **본** 감지·수 블록 · 식 블록 → 그 식을 받는 **본** 문장 블록 안. 단순 명령(칸 없음)은 예시 칸을 숨김 | 새 데이터 파일(형식)을 만들지 않기 위해(Core 형식 16개 고정 — CoreInfo 시험). 못 본 블록은 예시에도 쓰지 않음(WF-13 기대감) |
| N-LG-07 | "보코 그림 3컷" = AR의 `NewBlockArt` 한 장(반복 동작 · 움직임 줄이기 = 멈춘 한 장) | 3컷을 따로 그리는 공개 API가 없다(`NewBlockArt` 위상은 내부). 같은 그림을 새 블록 카드와 공유 |
| N-LG-08 | 튜토리얼 다시 보기 = 노트 안 카드에서 단계 글(`text_key`)을 이전/다음으로 넘김. 열림 = `seen_tips`에 `tutorial:<id>` 있음 또는 그 스테이지 완료. 잠긴 것 = 🔒 비활성(글 안 보임) | 실제 퍼즐 위 코치 마크 재생은 퍼즐 화면(ED) 몫 — 강제 재생 진입점이 없다(CR-LG-5). 저장은 건드리지 않음(`seen_tips` 그대로 — 시험) |
| N-LG-09 | 글만 있는 쪽(배운 것 · 일지 · 어른 설명 · 블록 상세)은 넘기는 영역(`<이름>Scroll`)이 초점을 받아 ↑↓·PageUp/Down으로 넘긴다 | 누를 것이 없는 긴 쪽도 키보드로 끝까지 읽게. 끝에 닿으면 보통 초점 이동. 안쪽 단추의 ↑↓는 건드리지 않음 |
| N-LG-10 | 넘기는 영역은 **높이를 맞춘다**: 맨 위에서 아래 끝에 걸쳐 잘리는 단추가 없도록 그 단추 위쪽까지 줄인다(`PageScroll.fit`) | 반쯤 잘린 단추는 보이는 히트 영역 < 64(UX-A01 보이는 사각형 규칙 CR-F4) — 맞춤 시험이 처음에 잡음(4절). 잘린 것은 통째로 아래(넘겨서 봄) |
| N-LG-11 | 「📖」 진입: 일시정지에서 연 노트는 tab = blocks 고정(퍼즐 일시정지는 stage_id = 그 스테이지) | UI_UX_SPEC §2.1 인수 표. 다른 탭으로 여는 길은 없음(정본에 없음) |
| N-LG-12 | 탭·목록 간격 12(UX-R06 최소) — 목록 카드 사이 · 두 줄로 접힌 탭 줄 사이 | 맞춤 시험이 8 px를 잡음(4절) |

## 4. 실제로 돌린 명령 · 결과

모두 `BOKO_GODOT_HOME=$PWD/build/scratch/LG/home`(격리 HOME).

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0(`preset.N.options` 오류 줄은 기준 커밋 첫 가져오기에도 같음 — 내 변경과 무관) · `.uid` 3개 생김 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=689 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=788`(고친 뒤 다시) |
| `tools/ci/g --headless --path . --script res://tools/development/i18n_check.gd` | `I18N_CHECK RESULT: PASS violations=0 files=344` |
| `tools/ci/g --headless --path . -s res://tools/development/ui_check.gd`(글꼴 글자 범위) | `UI_CHECK RESULT: PASS missing=0 chars=560 fonts=3` |
| 글자 수(`text_limits.json` 규칙으로 직접 셈) | 새 키 60개 모두 상한 안 — ko·en 키 집합 같음 · 문장 규칙 위반 0. 보호자 문장(`core.learn.*.parent`)은 긴 설명 범주지만 §1.3 보호자 상한 80자 안(최장 ko 61) |
| `run_tests.sh --add …test_learning_guide.gd` | 처음: 변수 이름 `log`(전역 함수 이름 — 경고 = 오류) → 고침. 다음: 키보드 시험 기대가 틀림(탭 다음 Tab = 다음 탭) → 시험 고침. 그 뒤 8 testcase · 실패 0 |
| `run_tests.sh --add …test_learning_guide_layout.gd` | 처음 **문제 308줄**: 목록·두 줄 탭 간격 8 < 12 · 넘기는 목록 아래 끝 반쯤 잘린 카드(보이는 52 < 64). → N-LG-10·12로 고침. 다음: 높이 맞춤이 부모 HBox를 기준으로 해 되먹임(Compact로 줄지 않음 — 화면 밖 442줄) → 바깥 영역 기준으로 고침. 그 뒤 2 testcase · 실패 0(`LG guide fit: 120 combos, modes [0, 1]` · `LG pause fit: 12 combos, compact view 1280×720`) |
| 관련 기존 시험 `tests/unit/localization` · `test_puzzle_translation_keys`(UX-A07) · `test_pause_p4` · `test_menu_p4` · `test_shell_pause` · `test_dev_scene_fallback` · `test_core_data_loader` · `test_fh_menus` · `test_accessibility_p6` | 처음 실패 1: L10N-T03 `test_referenced_keys_exist` — 코드 리터럴 `"core.ui.status.stamp_"`(접두)를 키로 봄 → 도장 키 표 `STAMP_KEYS`로 고침. 그 뒤 실패 0 |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 둘 다 종료 0(R2가 다시 쓴 `req_coverage.json`은 되돌림) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/LG/planned.json` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| **등록 시험(임시)**: `ui_manager.gd` SCREENS에 6절 CR-LG-1 한 줄을 넣고 `test_screen_hit_areas` · `test_theme_tokens_fonts` · `test_scene_transition_leaks` · `test_learning_guide` · `test_menu_p4` · `test_uxh_check` → 끝나고 `git checkout -- presentation/ui/ui_manager.gd`로 되돌림(커밋 안 함) | 실패 1 = UX-A06 `learning_guide:default: 0 primary actions (want 1)`(1920×1080·1280×720 × ko·en) — WF-13에 주 행동이 없다 → CR-LG-2(NO_PRIMARY 한 줄). 그 밖(UX-A01·A02·A04 · 누수 · 내 시험 · UX-H) 모두 통과 |

**마지막 CI**(깨끗한 커밋 트리 `ae38004`, `tools/ci/run_ci.sh --phase 6`): run `20261213T044530Z-ae38004-xc1p` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3`
— 실패 판정 3개는 지시서가 말한 예상 몫뿐: R1(`missing_in_source` 6 = 다른 작업자 ES-T15 · IT-SL-13 · IT-SL-14 + IT-SL-07 · IT-SL-08 · SCN-06) ·
R3(창 모드 `not_executed` 9, failed 0) · PR1(`not_run`). `required_tests.json` `failed` = 0 · 내 계획 ID 없음(배정 0).
V3(`CHECK files=689 errors=0`) · V6(xml 1768 = static 1768) · V11(summary 1768 = xml 1768 · orphans 0) · V12 · L1(`files=788`) · T1 · PI · CU1 · M1~M7 · S1 · R2 · R4(664) · R5 · G1(`dirty=False`) 모두 PASS.
GdUnit `Overall Summary: 1768 test cases | 0 errors | 0 failures` — 기준 커밋 `7c5b5aa`(1a 다섯 작업자 합친 뒤) 1,758 + 내 새 testcase 10(화면 기능 8 · 맞춤 2), 기존 것 중 깨진 것 0
(정적 `func test_` 수 7c5b5aa 1815 → HEAD 1825 = +10으로 맞춤).

## 5. 대역(Mock) · 스텁

- 대역: TestServices 기본(FakeClock · FakePlatform · InMemorySaveStorage — `write_attempts`로 저장 쓰기 0 확인 · MemoryLogSink). 진행 기록은 시험이 SaveData를 직접 채움(Rig.put_stage 방식 — 흐름 아님).
- 시험용 `GuideUi`(UIManager 하위 — 화면 표에 이 화면 한 줄만 더해 `_instance`를 부르고 `has_screen` 참): **등록 전이라** 제품 push/pop/back 길을 그대로 쓰려고. 제품 코드에는 없음. 맞춤 시험의 일시정지 📖 단추는 트리 밖 `GuideUi`를 `bind_ui`로 건네 만든다(누르지 않음).
- 실물: 셸 · UIManager · 테마 · Core 카탈로그 ko·en·xx · 실제 모듈 4개 · BlockRegistry · WorldRegistry · ProgressionService · GameManager(전이표·대기 Route) · StageManager · 일시정지 메뉴 · NewBlockArt · BlockView.
- 스텁: 없음.
- 사람 확인 안 한 것: 실제 화면 그림(창 모드 스크린샷 없음 — headless 판정만) · 아이·보호자 문장 읽기 쉬움(UX-H).

## 6. 변경 요청 (무엇 · 왜 · 제안)

| ID | 누구 · 파일 | 무엇 | 왜 · 제안 |
|---|---|---|---|
| CR-LG-1 | **I0** `presentation/ui/ui_manager.gd` `SCREENS` | `explore_hud` 줄 다음에 한 줄: `&"learning_guide": "res://presentation/menus/learning_guide/learning_guide_screen.tscn",   # P6 #10 WF-13 · args {tab, stage_id} — push · P6-LG` | UI_UX_SPEC §2.1 「P6 새 화면」 SCREENS · push. 넣으면 일시정지 📖이 저절로 나타난다(N-LG-02). 등록 시험(4절)으로 확인 |
| CR-LG-2 | **I0**(CR-LG-1과 같은 커밋) `tests/integration/ui/test_screen_hit_areas.gd` `NO_PRIMARY` | 한 줄: `&"learning_guide": "WF-13 — 탭·목록·글 화면, 주 행동 표시 없음(← 뒤로 · 탭 · 목록 카드 · 🎬 보기 · 이전/다음은 보조)",` | 안 넣으면 UX-A06이 4줄 실패(4절 등록 시험 실측) |
| CR-LG-3 | **I0**(선택) `tests/integration/ui/screen_tour.gd` `states_of` | `&"learning_guide": return [{"state": "blocks", "args": {"tab": &"blocks"}}, {"state": "learned", "args": {"tab": &"learned"}}, {"state": "journal", "args": {"tab": &"journal"}}, {"state": "parents", "args": {"tab": &"parents"}}, {"state": "tutorial", "args": {"tab": &"tutorial"}}]` | 기본 인수만이면 블록 사전 탭만 순회된다. 다섯 탭 모두 UX-A01·A02·A04·A06을 받게. (순회 저장 = 첫 실행 저장이라 내용이 적다 — 많이 그린 조합은 내 맞춤 시험이 잰다) |
| CR-LG-4 | **P6-ED**(→ I0) `presentation/editor/coding_editor_screen.gd` `_open_target` | `learning_guide`면 `_ui.open_modal(screen_id, {"session": _session})` 대신 `_ui.push(&"learning_guide", {"tab": &"blocks", "stage_id": _stage_id()})`. 📖은 실행·한 단계 중 비활성(UI_UX_SPEC §2.1 "편집 중만") | 등록되면 이 화면은 MODALS가 아니라 SCREENS라 `open_modal`은 `screen is not available` 경고만 내고 아무것도 열지 않는다. 퍼즐에서 연 노트는 `stage_id`로 이야기 다시 보기를 끈다(WF-13) |
| CR-LG-5 | **P6-CS**(→ I0) `core/application/game/game_manager.gd` 전이표 | `replay_world_intro`·`replay_world_complete`의 `ALLOWED_FLOWS`에 `HUB`를 더하고(허브 → 그 섬 허브로 다시 들어가 재생), 일시정지 메뉴 위 노트에서 쓰려면 `ALLOWED_WHILE_PAUSED`에도(open_world_map처럼 PAUSED를 지우고 요청) | WF-13 "이야기 다시 보기는 그 섬 허브로 가서 재생" · 지금은 WORLD_MAP만이라 일시정지(허브)에서 연 노트의 🎬은 늘 비활성. 내 화면은 전이표를 읽으므로 바꾸면 코드 수정 없이 켜지고 안내 글도 "섬에서 볼 수 있어"로 바뀐다(N-LG-03) |
| CR-LG-6 | **P6-CS** `presentation/menus/world_map/world_map_screen.gd` | 월드맵 머리줄에 「📖 배움 노트」(UI_UX_SPEC §2.1 들어오는 길) — `ui.push(&"learning_guide", {"tab": &"blocks", "stage_id": &""})`, `ui.has_screen` 참일 때만 | 지금 🎬 보기가 실제로 켜지는 곳은 월드맵에서 연 노트뿐(CR-LG-5 전까지) |
| CR-LG-7 | **P6-ED**(다음 Phase 가능) 퍼즐 튜토리얼 | 노트의 튜토리얼 다시 보기를 실제 퍼즐 위 코치 마크로 하려면 퍼즐이 `seen_tips`와 무관하게 튜토리얼을 다시 시작하는 진입점(예: args `replay_tutorial: true` — 저장 안 씀)이 필요 | N-LG-08. 지금은 노트 안 카드로 단계 글만 다시 본다 |
| CR-LG-8 | **D**(도구 소유) `tools/development/text_limits.json` | (선택) WF-13 키를 그대로 쓰려면 `core.ui.guide.(unseen_count|story_in_hub)`를 한 줄 안내 범주에 더하기 | N-LG-01. 더하면 키 이름을 정본대로 되돌릴 수 있다(지금 키로도 문제 없음) |

## 7. Queen 결정 요청

| ID | 질문 | 지금 한 것(기본값) |
|---|---|---|
| Q-LG-1 | 일시정지 📖을 등록 전에 **숨김**(N-LG-02) vs **비활성**(UI_UX_SPEC 4절 "비활성(누르면 아무 일 없는 버튼을 두지 않는다)") | 숨김 — D-061 목적지 규칙과 같게. 등록되면 보임 |
| Q-LG-2 | 학습 목표 ✔ 기준(N-LG-04 — 그 목표의 스테이지 모두 완료) · "만나 본 생각" 기준(N-LG-05) | 그대로 |
| Q-LG-3 | 이야기 다시 보기 안내 글(N-LG-03) — 지금 전이표로는 "월드맵에서 볼 수 있어". WF-13의 "섬에서 볼 수 있어"로 하려면 CR-LG-5 | 전이표를 따라 바뀜 |
| Q-LG-4 | 튜토리얼 다시 보기를 노트 안 카드로 한 것(N-LG-08) · 보코 그림 3컷 대신 반복 그림 한 장(N-LG-07) | 그대로 |
