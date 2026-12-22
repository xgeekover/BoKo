# ADR-0026: 입력 체계 — InputMap 액션 · 입력 문맥 스택 · 마우스+키보드 · 큰 타깃 · 게임패드 미결정

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-29
- **작성**: A2 아키텍트(수정 라운드 1, 수정자 F6 — Queen QD-4·R2-010)
- **근거 자료**: BRIEF D-016·D-036, `ARCHITECTURE.md` §3.1(InputManager)·§5.15·§11.1, `UI_UX_SPEC.md` §2.3(뒤로 규칙·입력 문맥)·§5.11(키보드만으로 편집)·§6(제어 바 단축키)·§8(접근성), `GAME_DESIGN.md` §4.1.2·§4.1.3(탐험 조작·카메라), `OPEN_DECISIONS.md` OD-12(게임패드)·OD-17(단축키)

## 맥락

- 원문 §9.1 「어린이가 직관적으로 사용할 수 있는 인터페이스」 「큰 버튼」, §5.1 걷기·달리기·회전·점프·상호작용, §5.3 실행 제어, §16-15(OS 차이 격리). D-016: 마우스+키보드 기본, 큰 타깃(1080p 기준 64 px), 게임패드는 v1 범위 밖(미결정).
- 두 모드(D-004)가 같은 키를 다르게 쓴다: 탐험에서 W·화살표는 보코를 움직이지만, 퍼즐에서는 **어떤 키도 보코를 움직이면 안 된다**(REQ-MODE-902 — 프로그램만 움직인다). 모달(대화·일시정지·별명 입력)이 열리면 그 아래 입력이 새면 안 된다.
- 8~12세 아이는 키보드가 서툴 수 있다 → 마우스만으로 전부 되어야 하고(탐험 이동만 예외 — 클릭 이동 제안 Q-GD-07), 키보드만으로도 메뉴·블록 편집이 되어야 한다(UI_UX_SPEC §8 UX-H09).
- macOS Cmd / Windows·Linux Ctrl 차이가 있다(ADR-0025 결정 8).
- Godot 기본 `ui_*` 액션에는 게임패드 이벤트가 들어 있다 — 그대로 두면 지원하지 않는 게임패드가 **일부만** 동작한다.
- 이 결정은 v0.3까지 ARCHITECTURE 본문 한 줄(§3.1 InputManager)에만 있었고 ADR이 없었다(R2-010).

## 결정

1. **액션만 읽는다**: 게임 코드는 키·버튼 코드를 직접 보지 않고 InputMap **액션 이름**만 본다(`Input.is_action_*`·`InputEvent.is_action*`). 키 배정은 `project.godot` `[input]` 한 곳이고 아래 표가 정본이다.
2. **입력 문맥 스택**(InputManager, ARCHITECTURE §5.15): `EXPLORE`(허브) · `PUZZLE`(퍼즐 화면) · `UI_MODAL`(모달·텍스트 입력). **맨 위 문맥만** 입력을 받는다. 빈 스택 = 메뉴 문맥(`ui_*`만). 문맥은 `push_context(ctx, owner)` 토큰으로 쌓고, owner가 해제되면 자동으로 빠진다(누수 방지). 전환 중에는 SceneManager가 `set_locked(true)`로 전부 막는다(ADR-0024). **구현 기록(2026-12-22, D-180)**: 퍼즐 화면은 `PUZZLE` 문맥을 쌓지 않는다 — 허브를 떠나며 `EXPLORE`가 빠져 빈 스택이 되고, 편집 · 실행 키는 화면이 스스로 받는다. 아이가 겪는 결과는 이 결정과 같다(걷는 키가 퍼즐에서 아무 일도 하지 않음 — `tests/integration/ui/test_move_keys_in_puzzle.gd`).
3. **읽는 자리**: GUI(Control)가 먼저 먹도록 InputManager는 `_unhandled_input`에서 액션을 의도로 바꾼다. 이동 벡터는 `get_move_vector()`가 맨 위가 `EXPLORE`일 때만 값을 준다. InputManager는 `process_mode = ALWAYS`(일시정지 중 Esc).
4. **기본 액션·키 표**(정본):

| 액션 | 문맥 | 키 | 마우스 | 뜻 |
|---|---|---|---|---|
| `walk_forward` · `walk_back` · `walk_left` · `walk_right` | EXPLORE | W·S·A·D / ↑·↓·←·→ | (제안: 땅 클릭 이동 — Q-GD-07) | 카메라 기준 이동 |
| `run` | EXPLORE | Shift(누르는 동안) | — | 달리기(몰라도 진행 가능) |
| `jump` | EXPLORE | Space | — | 점프(코요테 0.12 s·버퍼 0.10 s — GAME_DESIGN §4.1.2) |
| `interact` | EXPLORE | E · Enter | 대상 클릭 | 말하기·줍기·조작 |
| `camera_orbit_left` · `camera_orbit_right` | EXPLORE | Q · R | 오른쪽 드래그 · 휠 줌 | 카메라 수동 회전(**E는 상호작용이라 쓰지 않는다** — GAME_DESIGN §4.1.3의 "Q/E"를 Q/R로, 아래 결과 참조) |
| `guide_toggle` | EXPLORE | G | 미션 추적 카드 누름 | 길 안내 켜기/끄기(Core 0.3.1 — Queen D-119 · D-120 Q-F1-1, BUG-0079: 맨 위가 EXPLORE일 때만 · 대화 · 컷신 중 제외 · Space · E · Q/R · Shift와 안 겹침). 「조작 안내」 카드 ✕는 새 액션 없이 `ui_back`(Esc — 카드가 떠 있으면 첫 Esc는 카드만, 그다음 Esc = 일시정지) |
| `pause` | EXPLORE · PUZZLE | Esc | ≡ 버튼 | 일시정지 메뉴(GameManager T14 — `set_overlay(PAUSED, true)`, 트리 정지는 Main이 적용 — ARCHITECTURE GM-7) |
| `ui_back` | 전부 | Esc · Backspace(텍스트 입력 밖) | ← 버튼 | 뒤로 규칙(UI_UX_SPEC §2.3-3) — 처리할 것이 없으면 허브·퍼즐에서 `pause` |
| `ui_accept` · `ui_focus_next` · `ui_focus_prev` · `ui_up/down/left/right` | 메뉴 · UI_MODAL · PUZZLE(편집기 포커스) | Enter·Space / Tab / Shift+Tab / 화살표 | 클릭 | Godot 기본 `ui_*`(게임패드 이벤트는 지움 — 결정 6) |
| `edit_undo` · `edit_redo` · `edit_duplicate` · `edit_delete` · `edit_move_up` · `edit_move_down` | PUZZLE | Ctrl/Cmd+Z · Ctrl/Cmd+Shift+Z(또는 Ctrl+Y) · Ctrl/Cmd+D · Delete/Backspace · Alt+↑ · Alt+↓ | ↶ ↷ 버튼, 끌어 놓기 | UI_UX_SPEC §5.11 |
| `program_run` · `program_step` · `program_stop` · `program_reset` · `program_hint` | PUZZLE | F5 · F6 · F7 · F8 · F1 (REQ-UI-808 — OD-17 **채택**(2026-12-07, BRIEF D-055), `project.godot`에 배정 — Queen D-058) | 제어 바 버튼(64 px) | 제어 바와 같은 호출. Restart는 버튼만 |
| `debug_overlay` | 전부(디버그·벤치 빌드만) | F3 | — | 성능 오버레이(PERFORMANCE_PLAN) — 릴리스 빌드는 배정 없음 |

   Ctrl/Cmd 조합은 InputEventKey `command_or_control_autoremap = true`로 적어 OS 분기 없이 macOS에서 Cmd가 된다(ADR-0025).
5. **마우스·큰 타깃**: 모든 기능은 마우스(왼쪽 클릭·끌기)만으로 된다 — 탐험 이동만 예외(클릭 이동 제안). 오른쪽 클릭·더블 클릭·마우스 올림에만 있는 기능·정보는 두지 않는다(툴팁 내용은 포커스·꾹 누르기로도). 버튼 최소 64 px(1080p 기준 논리 px) + UI 배율 하한 1.0·자동 배율 → 지원 해상도에서 실제 64 px 이상(D-036), 편집기 보조 대상 히트 하한 48 px(UI_UX_SPEC). 끌기가 어려운 아이용 `accessibility.sticky_drag`(클릭으로 집고 클릭으로 놓기).
6. **키보드만으로**: 메뉴·설정·대화 상자·월드맵·스테이지 선택·보상·**블록 편집 전부**·제어 바를 키보드만으로 쓸 수 있다(UI_UX_SPEC §5.11·§8, UX-H09). 포커스 링은 늘 보인다. 탐험 모드는 원래 키보드 조작.
7. **게임패드 = 미결정(v1 미지원)**: OD-12 기본안(뺀다)에 따라 v1은 게임패드 입력을 읽지 않고, Godot 기본 `ui_*` 액션의 게임패드 이벤트를 `project.godot`에서 **지운다**(일부만 동작하는 혼란 방지). 액션 기반이므로 나중에 지원하면 액션에 이벤트를 더하고 포커스 이동만 다듬으면 된다 — 게임 코드 변경 없음. OD-12가 "넣는다"로 정해지면 이 ADR을 개정한다.
8. **텍스트 입력**(별명 등 LineEdit)이 포커스를 가지면 InputManager는 `UI_MODAL`을 쌓아 W·A·S·D·Space·Backspace가 이동·뒤로로 새지 않게 한다.

## 근거

- 액션 + 문맥 스택이면 "퍼즐에서 키가 보코를 움직이지 않는다"·"모달 아래로 입력이 새지 않는다"가 한 규칙으로 지켜지고 테스트할 수 있다(맨 위 문맥 = 하나).
- 키 표를 한 곳에 두면 아이용 화면 안내(HUD 키 그림·툴팁)와 실제 배정이 어긋나지 않는다.
- `command_or_control_autoremap`은 Godot 기능이라 OS 분기 코드가 필요 없다.
- 게임패드 이벤트를 지우면 "되는 것 같다가 안 되는" 상태가 없다 — 미지원이 분명하다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| 화면마다 `_input`에서 키 코드를 직접 처리 | 겹침 차단·키 재배정·안내 일치를 지킬 수 없다 |
| 문맥 대신 화면마다 `set_process_input(false)` 토글 | 토글 누락이 곧 입력 누수 — 누가 켜고 껐는지 추적이 안 된다 |
| 카메라 회전 Q/E(GAME_DESIGN 초안) 유지 | E가 상호작용이라 한 키에 두 뜻 — 8세에게 혼란. Q/R로 바꾼다(GAME_DESIGN 정렬 필요) |
| 게임패드를 v1에서 지원 | 원문 요구가 아니고(D-016), 포커스 이동·UI 안내·테스트 비용이 크다. 사용자 결정 OD-12 |
| Godot 기본 `ui_*` 게임패드 이벤트를 그대로 둠 | 미지원 장치가 일부 메뉴만 움직이는 혼란 |

## 결과

- 장점: 모드·모달 사이 입력 누수 0을 구조로 보장, 마우스만·키보드만 둘 다, OS 차이 없음, 게임패드는 나중에 데이터(InputMap)로 추가 가능.
- 단점·비용: 새 기능마다 액션 이름을 이 표에 더해야 한다(이 ADR 개정). 키 표와 HUD 안내 문구를 함께 바꿔야 한다.
- 후속 작업: Phase 1 — 메뉴 문맥(`ui_*`·`ui_back`·`pause`), 프로젝트 설정 검사(게임패드 이벤트 0, 액션 목록 = 이 표 — TEST_PLAN PS-T 추가 필요, F4/B5에 요청). Phase 2 — EXPLORE 액션·카메라·문맥 스택 테스트. Phase 3 — PUZZLE 편집 키. GAME_DESIGN §4.1.3 "Q/E"를 "Q/R"로 맞추기(F2/B3에 요청). 단축키 F1·F5~F8은 OD-17 결과에 따른다.

## 관련 REQ·문서

- REQ-UI-901(입력 방식 — 수용 기준이 이 ADR을 가리킨다), REQ-UI-012·808·905, REQ-MODE-902, REQ-CHAR-002~006, REQ-ARCH-018, REQ-PLAT-010
- BRIEF D-016·D-036, ARCHITECTURE §3.1·§5.15·§11.1, ADR-0024, ADR-0025, UI_UX_SPEC §2.3·§5.11·§8, GAME_DESIGN §4.1.2·§4.1.3, OPEN_DECISIONS OD-12·OD-17

## 개정 이력

- (없음 — 2026-11-29 최초)
- 개정(2026-11-29, 수정 라운드 2 — 결정 유지, Queen QD-11·ARCH_REVIEW AR3-003): `pause` 액션의 결과는 `GameManager.set_overlay(PAUSED, true)` 요청뿐이다 — 트리 일시정지(`get_tree().paused`)의 소유자는 GameManager, 적용은 `Main` 하나(계층 검사 R-18). 결정 3의 `InputManager process_mode = ALWAYS`는 ARCHITECTURE §7.1의 노드별 `process_mode` 표(App·Main·SceneManager·UIRoot·OverlayRoot·InputManager·AudioManager·DebugRoot = ALWAYS, ContentRoot·PuzzleStage = PAUSABLE)의 한 행이 됐다. 일시정지는 RESULT(결과 연출·보상 모달)에서도 허용(T14, QD-12).
- 정정(2026-11-29, Phase 1 수정 라운드 정본 반영 P1-H(Queen 배정) — 결정 유지·표기만, Queen D-046 Q-1 · 수정 목록 F-11): 결정 4 표 `debug_overlay` 행의 "릴리스 빌드는 배정 없음"은 "**배정은 모든 빌드**(F3 — `project.godot` `[input]`은 빌드마다 따로 두지 않는 한 파일), **반응은 InputManager(P2)가 디버그·벤치 빌드에서만** — 릴리스에서 F3은 아무 일도 하지 않는다"로 읽는다. 아이가 겪는 결과(릴리스에서 성능 오버레이가 열리지 않음)는 같고, 설정 파일을 하나로 유지한다(P1-A N-08).
- 개정(2026-12-07, Queen D-058 — 결정 유지, 배정만): 사용자 결정 D-055(OD-17 단축키 채택)에 따라 결정 4 표의 `program_run`·`program_step`·`program_stop`·`program_reset`·`program_hint`를 F5·F6·F7·F8·F1로 `project.godot`에 배정했다. PS-T14 기대 목록(`tests/unit/tools/expected_input_actions.json`)의 `pending_od17`은 비었다.
- 개정(2026-12-18, Queen D-120 Q-F1-1 — 결정 유지, 액션 하나 더함 · 반영 P6-I1(Queen 배정)): BUG-0079(탐험 HUD 키보드 길)로 결정 4 표에 `guide_toggle`(EXPLORE · G — 미션 추적 카드 누름과 같은 길 안내 켜기/끄기)을 더했다. `project.godot` `[input]`(물리 키 G 하나 · 게임패드 없음 — 결정 7)과 PS-T14 기대 목록(`tests/unit/tools/expected_input_actions.json`)에 같은 줄. 「조작 안내」 카드 ✕는 기존 `ui_back` 뒤로 규칙(새 액션 없음). 정본 조작표 = GAME_DESIGN §4.1.2 · UI_UX_SPEC WF-04.
