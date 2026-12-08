# Phase 4 메모 — P4-U 단계 3 (메뉴 흐름 화면 · 새 화면 10종 UIManager 등록) (작업자 메모, 정본 아님)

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
| E. 등록 영향(UX-A01·A02·A06 · 첫 실행 push) 확인 · CI · 보고 | 진행 중 | §4 |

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

(전체 실행 결과를 여기에 — 진행 중)

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor 7f8e4ad HEAD` | 참 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=515 errors=0` |
| `run_tests.sh --add test_menu_p4.gd --add test_world_map_screen.gd` | `12 test cases \| 0 errors \| 0 failures` |
| `run_tests.sh --add test_stage_select_screen.gd …first_run…settings_p4…pause_p4` | 첫 실행 2 failures(시험 쪽 — 스택 바닥 없이 back) → 고친 뒤 stage_select `5 \| 0 failures` |

## 6. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 제안 |
|---|---|---|---|
| CR-U1 | P4-G(`core/application/game/**`) + P4-H(허브) | 월드맵 「🎬 이야기 다시 보기」(UI_UX_SPEC §2.4 다시 보기 · WF-03)의 흐름 요청이 GameManager에 없다 | GameManager에 새 흐름 요청 `replay_world_intro`(인수 world_id, 반환 Result) — T6과 같은 검사(WORLD_MAP에서) 후 `Route.hub(world_id)` + `route.args.replay_intro = true`. 허브(P4-H)가 이 인수면 `mark_world_entered` 없이 `hub.intro_cutscene` 재생. 화면은 이 메서드가 생기면(`has_method`) 버튼을 보인다 — 지금은 숨김 |
| CR-U2 | P4-G(`presentation/app/scene_manager.gd`) | 일시정지 「🏠 출발점으로」가 허브 콘텐츠(`WorldHubController.respawn`)를 부를 길 | `SceneManager.setup`에서 한 줄 `ui.set_content_provider(get_current_content)` — 없으면 항목 숨김(지금) |
| CR-U3 | 도구(`tools/development/text_limits.json` — 단계 3 소유 없음, 단계 4 P4-I) · UI_UX_SPEC §1.3(Queen) | `core.unlock.` 접두 범주(N-U01) | "한 줄 안내" 행에 `^core\\.unlock\\.` 추가 → 키를 `core.unlock.<type>`으로 되돌린다(화면 상수 `WorldMapModel.UNLOCK_KEY_PREFIX` 한 줄 + 카탈로그 9키) |
| CR-U4 | P4-G(SceneManager WORLD_MAP 행) | 월드맵 콘텐츠 경로 | `presentation/menus/world_map/world_map_3d.tscn`(ARCHITECTURE §5.14.3 제안 그대로 — `setup(services, {})`, 그룹 `world_map_3d`). HUB = `ui.replace(&"explore_hud", {world_id})` |
| CR-U5 | screen_tour.gd(UX-A 순회 — 단계 3 소유 없음) | 새 모달·화면이 인수 없이 열린다(`states_of`에 줄 없음) | H·R 화면이 인수 없이 열 때 비어 보이면 소유자가 `states_of`에 한 줄(예 `stage_select {world_id}`는 내 화면이 첫 월드로 대체해 필요 없음) |
