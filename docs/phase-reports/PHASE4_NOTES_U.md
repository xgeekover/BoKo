# Phase 4 메모 — P4-U 단계 3 (메뉴 흐름 화면 · 새 화면 10종 UIManager 등록) (작업자 메모, 정본 아님)

> **병합 가능 지점: `efccd1b`**(가지 `worktree-agent-ac8acd6b1f51ba2f0` — main `c0d4981`(G·H·R·M·K)을 이미 병합, 충돌 0). 이 뒤 커밋은 이 메모뿐.
> 마지막 CI run `20261208T123156Z-efccd1b-u0nz`(`--phase 4`): testcase 1,378 · V3·V6·V11·L1·T1·PI·M1~M7·S1·R2·R4·R5·G1 PASS · R1 missing 5(남의 ID) · R3 failed 13(모두 남의 시험 — §10).
> 남은 실패는 모두 **남의 소유 시험·화면**(§4·§10): 첫 실행 push로 바뀐 기대(P4-G 시험 — ShellFixture 한 곳 제안) · 허브 HUD 등록으로 켜진 새 블록 카드가 ES-T03·T10·T14의
> Esc를 받음(P4-G 시험) · H 화면 배치(UX-A01·A02). PENDING: `IT_MR_SCREEN` 0 ·
> `LK_T07 OFF-1` 0(남은 `LK_T07 PENDING OFF-2`는 P4-H 몫).

> 지시: Queen → P4-U(2026-12-08). 읽은 것: `PHASE4_STEP3_BRIEF.md` 전체(§2·§3.2), `PHASE4_STEP2_BRIEF.md` §2·§3, `docs/_shared/BRIEF.md` D-071~D-081,
> `PHASE4_PLAN.md` 부록 C(Q-P4-2·4·8 · E-8), UI_UX_SPEC §1·§2·§3.3·§4.2·§4.9·§8·§9·§10 · WF-01·02·03·05·10·11, GAME_DESIGN §7.1·§7.10,
> ARCHITECTURE §3.4·§5.14.3~§5.14.5·§5.14.10, `PHASE4_NOTES_A.md`, `PHASE4_NOTES_S.md` §3, 기존 `presentation/menus/**`·`presentation/ui/**`.
> 기준 커밋 `7f8e4ad`(`git merge-base --is-ancestor 7f8e4ad HEAD` 참 — 작업 트리 깨끗).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `7f8e4ad` |
| A. UIManager 등록 10종 · 되돌리기 토스트 · 콘텐츠 알림 | 완료 | §2 |
| B. 월드맵(화면 + 3D + 모델) | 완료 | |
| C. 스테이지 선택 · 첫 실행 · 메인 메뉴 P4 · 설정 P4 · 일시정지 P4 | 완료 | |
| D. 화면 기능 시험(ID 없음 — E-8) 6 suite | 완료 | §5 |
| E. 등록 영향(UX-A01·A02·A06 · 첫 실행 push) 확인 · CI · 보고 | 완료 | §4 |
| F. **CR-G1**(Queen이 P4-G 변경 요청을 넘김) — 카드 질의 · 덮개 set_transition · OFF-1 · 일시정지 단추 이름 | 완료 | §7 |
| G. **CR-R4**(Queen) — `git merge main`(7beb81a — P4-R·M·K) + 코치 `NOTHING_TO_PRESS` | 완료(병합 aa23960 — 충돌 0) | §8 |
| H. **CR-H1**(Queen) — `git merge main`(c0d4981 — P4-G·H) · 등록 종류 확인 · G 경로와 맞춤 | 완료(병합 c7d77b1 — 충돌 0, 맞춤 efccd1b) | §9 |

## 2. 만든 것 · 바꾼 것

- **UIManager 화면 표**(`presentation/ui/ui_manager.gd`): SCREENS += `world_map`·`stage_select`·`first_run`·`explore_hud` / MODALS += `mission_panel`·`reward`·
  `dialogue`·`cutscene`·`coach`·`new_block_card` — 경로 = 단계 0 스텁 그대로(PHASE4_NOTES_S §3). 레이어 = UI_UX_SPEC §2.1(S·O·H). `explore_hud`(H)는
  SCREENS — HUB 진입 = `ui.replace(&"explore_hud", {world_id})`(§5.14.3 HUB 행 "clear() + HUD"와 같은 결과, 그 위에 일시정지 모달·설정 push).
  더한 공개 보조(계약 불변·더하기만): `show_action_toast(key, args, action_key, action, seconds = 5)` · `get_toast_node()` ·
  `set_content_provider(provider)` · `get_current_content()`. 토스트(`overlays/toast.gd`) = 누를 것 하나 `set_action`.
- **월드맵**(`presentation/menus/world_map/`): `WorldMapModel`(등록 월드만 · 앵커 `MAP_ANCHORS` island_1~8 · 카드 상태 · 잠금 조건 문장 · 새 섬) ·
  `WorldMapScreen`(위 막대 ← · 제목 · ⭐ · 🪙 · ⚙ / 섬 이름표 줄(쪽 최대 6, ◀▶) / 선택 카드 [이야기 보기][스테이지][들어가기]) ·
  `WorldMap3D` + `world_map_3d.tscn`(ARCHITECTURE §5.14.3 제안 경로 그대로 — 메뉴 배경의 발판 타일 섬 재사용, 팔레트 색, 잠김·쉬는 중 = 구름, 완료 = 깃발,
  선택 = 떠오름(움직임 줄이기면 즉시), 섬 클릭 = 선택). 화면 ↔ 3D = 그룹 `world_map_3d`(같은 폴더 두 파일).
- **스테이지 선택**(`stage_select_screen.gd`): 미션 묶음(제목 + 상태 배지 아이콘·글) · 타일(번호 · 제목 · 별 3칸 · 🎓/👑「도전」/🔒/「새로!」) ·
  진입 = `check_open`(카드 unlocked) ∧ `WorldManager.check_enter` · 열린 타일 = `mission_panel` 모달 `{offer = MissionService.get_offer(미션 NPC),
  mode = &"offer", stage_id}` · 잠긴 타일 = 흔들림 + 안내 줄(남은 조건). args 없으면 지금 월드 → 첫 월드 카드.
- **첫 실행**(`first_run_screen.gd`): ① 언어 카드 2(즉시 `set_locale`) + 「다음」(주 행동) ② 별명(LineEdit ≤ 12 · 추천 칩 4 · 안내) + 「건너뛰기」(주 행동) ·
  「이걸로 할래」 → `ProgressionService.set_nickname` → `GameManager.finish_first_run`(T4). 열린 섬 없음 = 안내 토스트 + 닫힘.
- **메인 메뉴 P4**: 「🗺 월드맵」(저장 있음 ∧ `SceneManager.has_destination(WORLD_MAP)`) · 버튼 아이콘. 보호자 공간 없음(P6).
- **설정 P4**: 탭 6(소리·화면·언어·보기 편하게·게임·정보) · 탭별 「기본값으로」(확인 상자) · 언어 5초 되돌리기 토스트 · 화면 탭 즉시 적용
  (`PlatformPort.apply_display`) · UI 크기 자동/보통/크게/아주 크게 + "이 창에서는 이미 이 크기예요" · Compact 탭 64 높이 · 쪽마다 ScrollContainer.
- **일시정지 P4**: (허브) 「🏠 출발점으로」(콘텐츠 `respawn()`) · (퍼즐) 「👪 어른과 함께」 상자(첫 학습 목표 설명 · 힌트 1단계) — 버튼 열 오른쪽.
- `LocText.set_key(key, args, key_arg_names)` — 값이 번역 키인 인수를 그릴 때마다 번역(섬 이름·스테이지 제목·학습 목표).
- `presentation/app/debug/ui_tour.gd`: first_run이 떠 있으면(일반 순회만 한 장) 닫고 시작 · W2 월드맵은 경로가 있으면 실제 흐름(T5→T12)으로.
- 아이콘 23(`assets/ui/icons/ui/` — back·prev·next·map·gear·star·check·list·story·play·home·undo·cloud·crown·cap·info·sound·display·eye·game·
  globe·coin·island, 48 격자 · `svg/scale=2.0`). 문구 ko·en(`ui.json` 41 · `settings.json` 36 · `parent.json` 3).
- 시험: `tests/integration/ui/test_{menu_p4,world_map_screen,stage_select_screen,first_run_screen,settings_p4,pause_p4}.gd`(ID 없음 — E-8) ·
  `test_screen_hit_areas.gd` NO_PRIMARY += `stage_select`(WF-05 근거) · `tests/ui/test_shell_windowed.gd`(first_run 닫고 시작 + 순회에 first_run 2단계).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-U)

- **N-U01** 잠금 해제 조건 문장 키: DATA_MODEL §3.2·§8.4 예약 영역은 `core.unlock.<type>`인데 글자 수 범주 표(`tools/development/text_limits.json` — 내 소유 아님)에
  그 접두가 없어 UX-A07이 "범주 밖"으로 실패한다 → **`core.ui.status.unlock.<type>`**("한 줄 안내" 범주 30/64·문장 규칙)로 두었다. 변경 요청 CR-U3.
- **N-U02** 일시정지 「어른과 함께」 상자 키: WF-10의 `core.ui.pause.parent_box·learn·ask`는 버튼 범주(ko 6자)라 "배우는 것: …"이 넘친다 → 보호자 말
  범주 **`core.parent.pause.{title,learn,ask}`**(해요체·80/170). 별명 카드 제목·안내도 같은 이유로 **`core.dialog.nickname.{title,body}`**(WF-01의
  `core.ui.first_run.nick_hint`는 버튼 범주). 「시작 지점으로」(7자) → 「출발점으로」(`core.ui.pause.respawn`, 5자).
- **N-U03** WF-03 버튼 문구 줄임(버튼 범주 ko ≤ 6): 「📋 스테이지 목록」 → 「스테이지」, 「🎬 이야기 다시 보기」 → 「이야기 보기」.
- **N-U04** 설정: **쓰는 곳이 아직 없는 설정은 보이지 않는다** — 고대비(테마 — ThemeOptions에 필드 없음)·색 무늬·클릭으로 집기(편집기)·읽어 주기(P6)·
  창을 떠나면 소리 끄기(오디오 P6)·지나온 길(퍼즐)·카메라 돌려 보기·쉬어 가기(보호자 공간 P6). 눌러도 아무 일이 없는 스위치를 두지 않으려는 것 —
  쓰는 쪽이 생기면 그 줄만 더한다(보고서 "미구현" 표 후보). 화면 탭의 창 모드는 창/전체 화면 둘(DATA_MODEL의 `exclusive_fullscreen`은 숨김).
- **N-U05** 「기본값으로」는 **그 탭에 보이는 값만** 되돌린다(WF-11 "탭별") — 숨긴 설정은 건드리지 않는다.
- **N-U06** 월드맵 위 막대: 👕 보코·📖 배움 노트(P6 화면)는 없음. ⚙ = T15. 카드의 "간주"(U-DM-09 assumed)는 아이에게 열린 섬과 같게 그린다(보고용 칸만).
- **N-U07** 월드맵 섬 배치: 3D 섬 줄과 화면 이름표 줄이 같은 칸 나누기(화면 너비 80 % n등분 — 같은 깊이의 점은 화면 x ∝ 월드 x). 완만한 호(WF-03 그림)는
  이름표가 섬 아래에 정확히 서도록 일직선으로 두었다.
- **N-U08** 스테이지 선택은 주 행동이 없는 화면으로 판정(UX-A06 NO_PRIMARY — WF-05에 주 행동 표시 없음, 타일마다 같은 무게). 「새로!」 = 열렸고 아직 못 깬 타일.
- **N-U09** 첫 실행: 별명 빈 칸으로 「이걸로 할래」 = 건너뛰기 · Esc는 ②→①, ①에서는 닫힘(메인 메뉴의 「시작하기」로 같은 T4).
- **N-U10** 언어 되돌리기 토스트 문장 = 새 언어로 "언어를 바꿨어요 · <원래 언어 이름>"(`core.ui.toast.language_undo`) — 원래 언어 이름은 두 카탈로그에서 같은
  글(언어 자기 이름)이라 미리 번역해 넣는다. 토스트는 기다리던 다른 토스트보다 먼저(지금 떠 있는 것은 닫음).

## 4. 등록 영향 (브리프 §2 — 같은 커밋에서 확인)

전체 headless 실행(`run_tests.sh` 네 폴더 + performance, `--ignore test_auto_p4_01` — 그 suite만 따로: 고장 시험마다 60 s 기다림) 커밋 962e784 + 수정
작업 트리 → `1211 test cases | 2 errors | 18 failures`. 내 몫 4건(i18n 리터럴 · 제목 11자 · UX-H10 낱말 · UX-H13 아이콘 크기)은 고쳐 218f8ce에서
`tests/integration/ui` 전체 + 두 suite 다시 돌림 → **UX-A06만 실패(아래 ①)**. 남은 실패는 모두 **남의 소유 시험의 기대가 바뀐 것**(제품 결함 아님):

| # | 원인 | 시험(소유) | 계획 ID | 무엇이 바뀌었나 · 제안 |
|---|---|---|---|---|
| ① | 화면 표 열거 — H·R 화면이 **단계 0 스텁**(누를 것 0) — **main 병합(§8·§9) 뒤 해소**: R 넷 내용 + 코치 NOTHING_TO_PRESS, H 셋 내용 + explore_hud·cutscene NO_PRIMARY. 대신 H 화면 배치 2건(§9 CR-U6) | `tests/integration/ui/test_screen_hit_areas.gd` UX-A06(내 파일) — 대상 화면 explore_hud·dialogue·cutscene(**P4-H**) · mission_panel·reward·coach·new_block_card(**P4-R**) | UX-A06 | 7화면 × 2크기 × 2언어 "no pressable control". **NOTHING_TO_PRESS로 숨기지 않았다** — 소유자가 내용을 채우면 풀린다(H·R 병합 순서를 Queen이 맞춤). UX-A01·A02는 통과 |
| ② | 화면 표 열거 — 인수 표가 고정 | `tests/integration/scene/test_scene_transition_leaks.gd` `test_ui_stack_push_pop`(**P4-G**) | **LK-T05** | `screen_args[id]`·`modal_args[id]`에 새 ID가 없어 런타임 오류 → `.get(id, {})`로(새 화면은 인수 없이 열린다 — 내 시험 `test_new_menu_screens_push_pop_without_leaks`가 P4-U 화면 20회 열고 닫기 노드·연결 누수 0 확인) |
| ③ | **첫 실행 push가 켜짐**(SceneManager MAIN_MENU 행 `args.first_run ∧ has_screen(first_run)`) — 저장 없는 셸은 메인 메뉴 위 first_run | `tests/integration/app/test_boot_shell.gd`(**P4-G**) SD-T26 · 불러오기 안내 1회 · `test_main_menu_layout.gd` 배경 섬 · `tests/integration/scene/test_scene_transition_leaks.gd` **LK-T01**(노드 수 첫 메뉴 80 ≠ 돌아온 메뉴 56 — first_run은 돌아올 때 안 뜸) · **LK-T03**(settings_changed 구독 3 ≠ 2 — first_run 화면 구독) · `tests/integration/save/test_save_load_flow.gd` **IT-SL-02** | SD-T26 · LK-T01 · LK-T03 · IT-SL-02 | 기대가 "메인 메뉴가 맨 위". 제안(**P4-G — ShellFixture 한 곳**): `ShellFixture.open`이 기본으로 첫 실행을 건너뛴 셸을 띄우게(예: 저장에 `ui_state.tutorial_done = true`를 미리 넣거나, 부팅 뒤 맨 위 first_run이면 닫기 — 불러오기 안내가 그 위에 뜨는 SD-T 경우엔 앞쪽) + first_run을 보는 시험만 선택 인수로 켠다 |
| ④ | 같은 원인 ③ | `tests/integration/localization/test_localization_screens.gd`(**단계 3 소유 없음** — P1-C 파일) | **IT-LO-01 · IT-LO-04** | ③의 ShellFixture 제안이면 그대로 풀린다(IT-LO-04 둘째 부팅 = 저장 없음 → first_run) |
| ⑤ | 같은 원인 ③ | `tests/unit/tools/test_playcheck_contract.gd` · `tests/unit/tools/test_auto_p4_01.gd` e2e 2(**단계 3 소유 없음** — P4-D 도구, AUTO-P4-01 W1 대본은 D-079 CR-D3로 단계 4 P4-I) | 없음 | 도구가 메인 메뉴 「시험 장소」·「탐험 시험」을 찾는데 first_run이 덮음(UIManager push가 아래 화면을 숨긴다). 제안: 대본 첫 단계 "맨 위가 first_run이면 ← 뒤로(Esc)" — first_run ①단계의 뒤로 = 닫기(N-U09). 고장 시험 8개는 각 60 s 기다린 뒤 실패라 C6가 약 8분 길어진다 |

- 내 소유로 맞춘 것: `tests/ui/test_shell_windowed.gd`(_open이 first_run을 닫고 시작 + 순회에 first_run 두 단계 — IT-LO-06 기대 화면 수 13 → 15) ·
  `presentation/app/debug/ui_tour.gd`(first_run 닫고 시작 — W2 대표 화면 목록 불변).
- 창 시험: 이 기계 화면이 잠겨 있어 `tests/ui/test_shell_windowed.gd` 4개 모두 "창 실행 대기"(15 s 안에 실패 — D-069·창 지킴이). **새 화면 그림(월드맵 3D·
  스테이지 선택·첫 실행·설정 6탭·일시정지 상자)은 직접 열어 보지 못했다 — 사람 확인 대기**(창이 풀린 기계에서 `--ui-tour --out=…` 또는 W2).

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor 7f8e4ad HEAD` | 참 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=515 errors=0` |
| `run_tests.sh --add test_menu_p4.gd --add test_world_map_screen.gd` | `12 test cases \| 0 errors \| 0 failures` |
| `run_tests.sh --add test_stage_select_screen.gd …first_run…settings_p4…pause_p4` | 첫 실행 2 failures(시험 쪽 — 스택 바닥 없이 back) → 고친 뒤 stage_select `5 \| 0 failures` |
| `BOKO_CI_PHASE=4 run_tests.sh`(네 폴더 + performance, `--ignore test_auto_p4_01`) — 962e784 + 작업 트리 | `1211 test cases \| 2 errors \| 18 failures` → §4 표(내 몫 4건은 218f8ce에서 고침) |
| 첫 전체 실행(같은 커밋, 무시 없이) — 도중에 멈춤 | `test_auto_p4_01` e2e 깨끗한 실행 `AUTO_P4_01 RESULT: FAILED plan=p3_shell steps=0/10`(메인 메뉴 대기 60 s) — 고장 시험이 하나에 60 s씩이라 끊었다 |
| `run_tests.sh --add res://tests/integration/ui --add …/test_core_catalogs.gd --add …/test_uxh_check.gd` — 218f8ce | `74 test cases \| 0 errors \| 1 failures` = UX-A06(스텁 7화면 — §4 ①) |
| `run_tests.sh --windowed --add res://tests/ui/test_shell_windowed.gd` | 4개 모두 "창 실행 대기"(화면 잠김 — window_can_draw=false) |
| `run_tests.sh --add res://tests/integration/ui --add res://tests/integration/scene --add …/test_boot_shell.gd` — CR-G1 뒤 | `74 test cases \| 1 errors \| 7 failures` = UX-A06(스텁) · LK-T01·T03·T05 · SD-T26 · 불러오기 안내(§4 ②③ — 남의 시험) — 내 시험 모두 통과 |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 0 · 0(R2가 다시 쓴 `r2/out/text_length.json`은 되돌림) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out …` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |

## 6. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 제안 |
|---|---|---|---|
| CR-U1 | P4-G(`core/application/game/**`) + P4-H(허브) | 월드맵 「🎬 이야기 다시 보기」(UI_UX_SPEC §2.4 다시 보기 · WF-03)의 흐름 요청이 GameManager에 없다 | GameManager에 새 흐름 요청 `replay_world_intro`(인수 world_id, 반환 Result) — T6과 같은 검사(WORLD_MAP에서) 후 `Route.hub(world_id)` + `route.args.replay_intro = true`. 허브(P4-H)가 이 인수면 `mark_world_entered` 없이 `hub.intro_cutscene` 재생. 화면은 이 메서드가 생기면(`has_method`) 버튼을 보인다 — 지금은 숨김 |
| CR-U2 | P4-G(`presentation/app/scene_manager.gd`) | 일시정지 「🏠 출발점으로」가 허브 콘텐츠(`WorldHubController.respawn`)를 부를 길 | `SceneManager.setup`에서 한 줄 `ui.set_content_provider(get_current_content)` — 없으면 항목 숨김(지금) |
| CR-U3 | 도구(`tools/development/text_limits.json` — 단계 3 소유 없음, 단계 4 P4-I) · UI_UX_SPEC §1.3(Queen) | `core.unlock.` 접두 범주(N-U01) | "한 줄 안내" 행에 `^core\\.unlock\\.` 추가 → 키를 `core.unlock.<type>`으로 되돌린다(화면 상수 `WorldMapModel.UNLOCK_KEY_PREFIX` 한 줄 + 카탈로그 9키) |
| CR-U4 | P4-G(SceneManager WORLD_MAP 행) | 월드맵 콘텐츠 경로 | `presentation/menus/world_map/world_map_3d.tscn`(ARCHITECTURE §5.14.3 제안 그대로 — `setup(services, {})`, 그룹 `world_map_3d`). HUB = `ui.replace(&"explore_hud", {world_id})` |
| CR-U6 | P4-H(`presentation/hud/{dialogue_box,explore_hud}.*`) | UX-A01 dialogue 「다음」 190 < 200(UX-R08) · UX-A02 explore_hud ≡(Pause)·미션 추적 카드 겹침 | 주 행동 너비 ≥ 200 · 위 띠와 추적 카드 사이 ≥ 12 px |
| CR-U5 | screen_tour.gd(UX-A 순회 — 단계 3 소유 없음) | 새 모달·화면이 인수 없이 열린다(`states_of`에 줄 없음) | H·R 화면이 인수 없이 열 때 비어 보이면 소유자가 `states_of`에 한 줄(예 `stage_select {world_id}`는 내 화면이 첫 월드로 대체해 필요 없음) |

## 7. CR-G1 (Queen → P4-U, P4-G 변경 요청) — 메시지 꼴로 만들었다(G 메모는 아직 main에 없음 — G 가지는 읽지 않았다)

| # | 요청 | 한 것 | 시험 |
|---|---|---|---|
| 1 | 월드맵 카드 질의 `get_card_world_ids() -> Array[StringName]`(IT-MR-01) | `WorldMapScreen.get_card_world_ids()` = 지금 쪽에 보이는 섬 카드(이름표)의 world_id, 왼쪽부터(등록 월드 + resting, 쪽당 최대 6) | `test_world_map_screen` W1·W2 = [adventure_island, robo_factory] |
| 2 | 덮개 `set_transition(…)` | `loading_overlay.gd` `set_transition(kind: Variant, reduce_motion: Variant = null)` — kind = StringName(&"tile_flip"·&"cloud_wipe"·그 밖 = 페이드) **또는 Route**(그 `transition`), 둘째 인수 bool = 움직임 줄이기(페이드로 — UX-R20), 숫자 = 무시. `get_transition()`(&"tile_flip"·&"cloud_wipe"·&"fade") · `get_progress()`. 타일 넘김 = 120 px 칸이 대각선 차례로 세로로 뒤집혀 덮음, 구름 와이프 = 왼쪽부터 띠 + 앞머리 구름. covered·uncovered 신호·입력 막기·길이(cover/uncover duration)는 그대로 | `test_menu_p4` `test_transition_overlay_styles` |
| 3 | 가려진 화면 처리 중지(OFF-1 — LK-T07) | UIManager `_hide_top()`: push로 덮인 화면 = 숨김 + `process_mode = DISABLED`(can_process false — 트윈·_process·타이머 정지), 다시 드러나면 원래 process_mode. **모달 아래 화면은 덮인 것으로 보지 않는다**(보상 모달 아래 퍼즐 3D가 계속 돌아야 — 모달은 이미 아래 입력만 막음) | `test_menu_p4` `test_covered_screen_stops_processing` |
| 4 | 일시정지 단추 노드 이름 `ToHub`·`WorldMap`·`ToMain` 유지 | 그대로(P3 이름 — 바꾸지 않음). 새 「출발점으로」 = `Respawn`(계속하기 바로 아래) | `test_pause_p4`(목적지가 있으면 `ToHub`·`WorldMap`이 그 이름으로 있다) |

- 확인 필요(G 메모와 대조 — Queen): ② 인수 꼴(G가 다른 순서·종류를 넘기면 첫 인수 Variant가 받는 범위 밖일 수 있다) · ③ G의 LK-T07이 **모달 아래**도 can_process false를 기대하면 정책이 다르다(위 이유로 push만 멈춤).

## 8. CR-R4 (Queen → P4-U) — main 병합 · 코치 마크

- `git merge --no-ff main`(7beb81a — P4-R 화면 넷 · P4-M CLI · P4-K) → 병합 커밋 aa23960, **충돌 0**(R은 `presentation/hud/**`·`menus/reward/**`·`ui/overlays/coach_overlay.*`·
  `editor/**`만 — 내 파일과 겹침 없음). 병합 뒤 카탈로그 중복 키 0(내 `core.ui.mission.state.*`와 R의 `mission.json`·`reward.json` 겹침 없음).
- `test_screen_hit_areas.gd` NOTHING_TO_PRESS += **`coach`**(근거: 퍼즐 화면이 자식 오버레이로 띄우는 강조·말풍선 — R N-R05, 단계 없이 열면 숨김).
  UIManager 표 주석: 코치·새 블록 카드는 퍼즐 화면 자식 오버레이 — 표 등록은 열거·시험용.
- 다시 돌림: `run_tests.sh --add res://tests/integration/ui --add res://tests/unit/localization --add …/test_uxh_check.gd` → `101 test cases | 0 errors | 1 failures`
  = UX-A06 **explore_hud·dialogue·cutscene(P4-H 스텁)만**. R 화면(mission_panel·reward·new_block_card)은 UX-A01·A02·A06 통과.

## 9. CR-H1 · G·H 병합 뒤 (Queen → P4-U)

- `git merge --no-ff main`(c0d4981 — P4-G 경로·조립 · P4-H 허브·HUD·대화·컷신) → c7d77b1, **충돌 0**. G는 `scene_manager.gd`에서 `world_map`·`explore_hud`를 이 표로
  열고(`replace(&"world_map", route.args)` · `replace(&"explore_hud", {world_id})`) 덮개에 `set_transition(route.transition)`을 부른다 — 내 꼴(§7)과 맞음.
- **CR-H1 등록 종류**: `explore_hud` = SCREENS · `dialogue`·`cutscene` = MODALS — 처음 등록(962e784)부터 그대로(바꿀 것 없음). 인수 꼴 = 단계 0 표(H 메모 90줄).
- **월드맵 카드 순서**(IT-MR-01 — TEST_PLAN "순서 = map.order → module_id"): 처음엔 앵커 자리 순서로 그렸다 → 실제 견본(valid: 겹치는 앵커)에서 IT-MR-01과
  어긋남 → **WorldManager 카드 순서 그대로**로 고침(앵커는 Entry.anchor·slot 정보로만 — N-U07 갱신). `IT_MR_SCREEN PENDING` 4줄 사라짐, IT-MR-01 통과.
- **T18 대체 경로 args**(G: 허브 진입 실패 → `world_map {notice_key, world_id}`): 월드맵이 그 섬을 골라 두고 안내 토스트 한 번(시험 `test_entry_failure_fallback_args_…`).
- `test_screen_hit_areas.gd` NO_PRIMARY += `explore_hud`(WF-04 — HUD 띠뿐) · `cutscene`(WF-01 §3 — 건너뛰기는 보조) → UX-A06 통과.
- **H 화면 배치 결함 2(변경 요청 CR-U6 → P4-H)**: UX-A01 `dialogue` 「다음」(주 행동) 190×118 < 200×80(UX-R08 너비) · UX-A02 `explore_hud` `TopLeft/Pause`가
  `Tracker`(미션 추적 카드)와 겹침(1920×1080·1280×720 × ko·en). 화면 내용 = H 소유라 고치지 않았다.
- 여전히 열린 요청: **CR-U1**(다시 보기 흐름 — H는 HUB args `play_cutscene: <script_id>`를 받게 해 두었다(H CR-H2 ⑥) → GameManager에 그 args로 HUB를 여는
  요청만 있으면 월드맵 버튼이 켜진다, P4-G) · **CR-U2**(`ui.set_content_provider(get_current_content)` — G가 아직 안 걸었다, 일시정지 「출발점으로」 숨김 유지).

## 10. 마지막 CI — run `20261208T123156Z-efccd1b-u0nz`(`--phase 4`, 커밋 efccd1b, 깨끗한 트리)

`CI_VERDICT RESULT: FAIL failed_checks=5` — V2·V5·V7(C6 실패·SCRIPT ERROR 4 = 아래 ES 시험의 null) · R1 `required=645 missing=5`(IT-LO-02·MT-080·MT-188·SCN-04·SCN-05 —
남의 ID) · R3 `not_executed=9`(창 모드 9) `failed=13`. 그 밖 PASS: V3 `CHECK files=577 errors=0` · V6 `xml=1378 static=1378` · V11 orphans 0 · L1 `violations=0 files=660` ·
T1(BRAND·I18N·SCENE_PERF·ASSET) · PI · M1~M7·S1(CLI `stages_solved=12 checks=157`) · R2 · R4 656 · R5 · G1 `dirty=False`. testcase 1,378.
**PENDING**: `IT_MR_SCREEN` 0 · `LK_T07 OFF-1` 0 — 남은 줄 `LK_T07 PENDING OFF-2`(P4-H) 1. **내 화면 기능 시험 7 suite 모두 통과.**

| 실패 ID(13) | 원인 | 시험 소유 | 제안 |
|---|---|---|---|
| SD-T26 · IT-SL-02 · LK-T01 · LK-T03 · **LK-T07** · MT-150 · IT-LO-01 · IT-LO-04 (+ ID 없음: 불러오기 안내 1회 · 메인 메뉴 배경 섬 · playcheck 계약 · AUTO-P4-01 e2e 2) | 첫 실행 push(저장 없는 셸 = 메인 메뉴 위 first_run) — 시험이 "맨 위 = main_menu"를 기대 | P4-G(`tests/integration/{app,scene,save,module}` · ShellFixture · `tests/support/p4_shell.gd`) · localization(소유 없음) · 도구(P4-I) | §4 ③: ShellFixture(·P4Shell) 기본 = 첫 실행을 건너뛴 셸(예: 저장에 `ui_state.tutorial_done = true`), first_run을 보는 시험만 선택 인수. LK-T07의 OFF-1 판정 자체는 통과(PENDING 0 — 지금은 first_run 위에 설정을 쌓아 잰다) |
| ES-T03 · ES-T10 · ES-T14 | **허브 HUD·컷신이 등록되자 H의 허브 진입 흐름이 끝까지 돈다**(오프닝 → `mark_world_entered`) → 퍼즐에서 R의 안내(`guides_allowed` = 첫 진입 기록)가 켜져 s01 **새 블록 카드**가 뜬다 → 시험의 Esc가 카드를 닫고(`CodingEditorScreen.handle_back`) 일시정지가 안 열림(`find_child` on null). 진단: 허브 뒤 스택 `[explore_hud, cutscene]` → 퍼즐 `[coding_editor]`, `new_block_card` 열림, `first_entered_at` 있음 | P4-G(`tests/integration/coding/test_execution_safety.gd`) | 시험이 퍼즐 진입 뒤 새 블록 카드를 닫거나(`new_block_card.close()`), 견본 저장에 `seen_blocks`를 넣고 시작. 제품 동작은 정본대로(첫 진입한 아이의 첫 퍼즐에 새 블록 카드) |
| UX-A01 · UX-A02 (+ AUTO-UXH H13) | H 화면 배치: `dialogue` 「다음」 190×118 < 200 · 「건너뛰기」·「다음」이 Compact·큰 글자에서 화면 밖(H13 31건) · `explore_hud` ≡(Pause)·미션 추적 카드 겹침 | P4-H(`presentation/hud/{dialogue_box,explore_hud}.*`) | CR-U6 |
