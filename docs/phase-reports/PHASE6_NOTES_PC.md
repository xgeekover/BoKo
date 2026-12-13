# Phase 6 메모 — P6-PC 단계 1b (보호자 공간 · 쉬어 가기 · 메인 메뉴 👪) (작업자 메모, 정본 아님)

> 지시: Queen → P6-PC(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.8절 PC 문단 · 5절(5.1 PC 행 · 5.2 I0 몫). 공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절.
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 · N-S-07) · `PHASE6_NOTES_PR.md`(플레이 시계 `stats.play_time_sec` · 읽기 API) · `PHASE6_NOTES_AX.md`(CR-AX-4 · `BokoPalette`) ·
> BRIEF D-110(OD-17 쉬어 가기 넣음) · OD-30 · UI_UX_SPEC v0.4.17 2.1절 "P6 새 화면 4" · 10.2~10.4절 · 7.7절 · WF-11 2절 · WF-14 3·5절 · WF-02 · TEST_PLAN v0.7.23 ES-T15 ·
> DATA_MODEL 12.1절("진행 처음부터") · 12.4절(`parental.break_reminder_min`) · ARCHITECTURE 2.4절 R-19 · `tools/development/layer_rules.json`.
> 기준 커밋 `7c5b5aa`(처음엔 조상이 아니어서 `git merge --ff-only main` → `7c5b5aa`). 임시 파일 = `build/scratch/PC/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | ff-only로 `7c5b5aa` · 작업 트리 깨끗 · `--import` 종료 0 |
| A. 쉬어 가기 카드 · 시계 · ES-T15 | 완료 | 등록 전 = 시험이 카드 씬을 직접 띄움(opener) |
| B. 보호자 공간 화면 | 완료 | 등록 전 = 시험이 씬을 직접 띄움. 진행 지우기는 실행기 주입(CR-PC-1) |
| C. 메인 메뉴 👪 · 배경 색 → 색 묶음(CR-AX-4) | 완료 | 👪 = 화면이 등록돼 있을 때만 보임 |
| D. 검증(CI) | 완료 | 4절 끝 — run `20261213T053653Z-239b57e-dlz3` |

## 2. 만든 것 · 고친 것

| 파일 | 무엇 |
|---|---|
| `presentation/menus/parent/parent_corner_screen.gd` · `.tscn` (새) | `ParentCornerScreen`(SCREENS push, args `{}`). 입구 = 「어른이 2초 꾹 누르기」(400×96, 첫 포커스) → 같은 화면 안 내용(한 줄 세로 목록, 넘침 = 위아래 넘기기): 진행 요약 · 아이가 배운 것 · 이 게임의 약속 · 함께 하는 방법 · 설정(쉬어 가기 끔·20·30·45분) · 위험 구역(진행 처음부터 = 3초 꾹 → 확인 대화 상자 `confirm`, 기본 포커스 = 취소) · 기록과 섬(저장 위치 글 · 섬 정보) · 문제 해결(OD-30 자리만). 뒤로·Esc = pop |
| `presentation/menus/parent/parent_hold_button.gd` (새) | `ParentHoldButton`(Button) — 마우스 왼쪽 · 키보드 `ui_accept`(Space·Enter) 누르고 있기 = BaseButton의 button_down·button_up. 짧게 누름(`pressed`)은 쓰지 않음. 떼기·마우스 나감·포커스 잃음·숨김·꺼짐 = 0으로. 다 채우면 `held` 한 번(뗄 때까지 다시 안 셈). 시간원 = ClockPort. 테두리 원 = 색 묶음(`brand_blue` · 위험 = `danger` 채움 + 흰 글) |
| `presentation/menus/parent/parent_corner_model.gd` (새) | `ParentCornerModel` — 읽기 질의만: 요약(등록 월드·스테이지 수 · 끝낸 수 · 별 = 프로필 요약 `stars_total` · `play_time_sec`) · 배운 것(월드 학습 목표 + `learning_progress`) · 섬 정보(ModuleLoadReport 수만) · 저장 위치 줄이기(아래 N-PC-05) |
| `presentation/ui/overlays/break_reminder.gd` · `.tscn` (새) | 쉬어 가기 카드(MODALS, args `{minutes}`) — 800×480 · 보코 얼굴(`guide_face`) · 「잠깐 쉬어 갈까?」 · 「눈을 감고 다섯까지 세어 봐!」 · [계속하기] 하나(기본 포커스) · 뒤로 = 계속하기 · 움직임 줄이기 = 페이드(`UiMotion.pop_in`). 스택에 있으면 `close_modal`, 아니면 스스로 해제 |
| `presentation/ui/overlays/break_reminder_clock.gd` (새) | `BreakReminderClock`(Node, 일시정지 중에도 돎) — 언제 띄울지(N-PC-07). 조립 한 줄 `attach`(CR-PC-3) · 진단 `elapsed_msec` · `opened_count` · `set_opener` · `set_focused` |
| `presentation/menus/main_menu/main_menu_screen.gd` | 「👪 보호자 공간」(`core.ui.menu.parent` · 아이콘 `face`) — 설정 아래 · 끝내기 위(WF-02 순서). 보임 = `has_screen(&"parent_corner")`(bind_ui). 누름 = `push(&"parent_corner", {})`. 다시 보일 때 저장이 지워졌으면 「이어하기」→「시작하기」 · 🗺 숨김 · 포커스를 잃었으면 되찾기 |
| `presentation/menus/main_menu/menu_backdrop.gd` | CR-AX-4: 하늘 배경·주변광 = `UiTokens.palette(고대비)`의 `sky_top`·`sky_bottom`(3D라 테마가 안 닿음 → 설정을 읽고 `settings_changed(accessibility)`에 다시 칠함). 섬 타일 재질 색은 그대로 |
| `localization/{ko,en}/parent_corner.json` · `break.json` (새) | `core.parent.*` 42키 · `core.dialog.erase.*` 3 · `core.ui.toast.erase_done`·`erase_failed` / `core.dialog.break_reminder.title`·`body`·`continue`. 글자 수 범주 안(N-PC-14). `parent.json` 4키는 그대로 |
| 시험(새) | `tests/integration/ui/test_break_reminder.gd`(ES-T15 + 보조 2) · `tests/integration/ui/test_parent_corner.gd`(화면 기능 11) |
| `tests/integration/ui/test_menu_p4.gd` | 조사 C-3 "없음 단언" 뒤집기: `Parent` 단추가 있고, 보임 = `has_screen(&"parent_corner")` |

## 3. 벗어남 · 결정 (N-PC)

| ID | 무엇 | 왜 |
|---|---|---|
| N-PC-01 | **진행 지우기를 화면이 직접 부르지 않는다** — 실행기 `reset_executor`(`func(services) -> Result`, 정적 기본값 `default_reset_executor`)를 밖에서 넣는다. 실행기가 없으면 위험 구역을 **숨긴다** | R-19(ARCHITECTURE 2.4절 · `layer_rules.json`)가 SaveManager의 진행 지우기 이름을 `presentation/menus/guardian/`에서만 허용하는데 정본 화면 경로는 `presentation/menus/parent/`(UI_UX_SPEC 2.1절 · 브리프 3.8절). 이름 기준 검사라 문자열·참조로도 걸린다. 예외 추가는 Queen 몫 → CR-PC-1. 숨김 = D-061 "목적지 없음 = 숨김". **지금 제품에서는 위험 구역이 보이지 않는다**(CR-PC-1 반영 전) |
| N-PC-02 | 지우기 순서 = **3초 꾹 → 확인 대화 상자**(꾹은 위험 구역의 단추, 상자는 기존 `confirm`) | WF-11 2절 · UI_UX_SPEC 10.2절 그대로. WF-14 3절은 "확인 대화 상자 안의 꾹 단추"로 읽힌다 — 어긋남 정리는 CR-PC-6 |
| N-PC-03 | 배치 = 상자를 **한 줄 세로 목록**(넘기기)으로. 차례: 요약 → 배운 것 → 약속 → 함께 → 설정 → 위험 → 기록과 섬 → 문제 해결 | WF-11 그림의 2~3열은 배치 스케치. xx · 큰 글자 · Compact에서 넘침 없이(시험 48조합). "무엇을 배웠는지"(UX-H14)를 둘째에 |
| N-PC-04 | 설정 상자 = 쉬어 가기만. `gameplay.allow_camera_rotate`(시점 돌려 보기 단추)는 숨김 | 쓰는 곳이 없음 — 숨김 목록(D-086 · `test_settings_p4` 숨김 단언과 같은 뜻) |
| N-PC-05 | 저장 위치 = PlatformPort 글을 **사용자 이름 없이** 줄여 보임: macOS·Linux 홈 = `~` · 윈도 사용자 폴더 아래 `AppData\Roaming` = `%APPDATA%` · 그 밖 사용자 폴더 = `%USERPROFILE%`, 끝에 `saves`. 복사 단추 없음 | 지시 "사용자 이름이 든 전체 경로를 남기지 않음". 줄인 꼴은 Finder·탐색기 주소 칸에 그대로 넣을 수 있다. 복사 = DisplayServer(R-16 — platform 밖 금지), WF-11 "복사 버튼 가능"(선택) |
| N-PC-06 | 지우기는 **메인 메뉴 위에서 연 때만**(흐름 = 메인 메뉴) · 저장을 쓸 수 있을 때만(읽기 전용 · 열 수 없음 · 안 읽음 = 꺼짐) — 그 밖엔 꾹 단추 꺼짐 + 까닭 한 줄. 지운 뒤 = 토스트 → pop(메인 메뉴) | 퍼즐·허브 세션이 열린 채 저장을 갈아 끼우지 않게. 설정 👪(CR-PC-4)로 게임 중에 들어와도 안전 |
| N-PC-07 | 쉬어 가기 시간 = 흐름이 메인 메뉴·부팅 밖 ∧ 창이 앞 ∧ 일시정지 아님 ∧ 카드가 없을 때. 구간마다 끊지 않음(플레이 시간 시계와 같은 뜻). 앞 구간은 그 구간이 시작될 때의 상태로(흐름·덮개 신호 · 창 알림마다 잰다). **미룸** = 퍼즐 실행 중(편집 잠김 상태 전부) · 다른 모달 · 전환 중 · **결과 흐름**(보상 모달이 열리기 전 지연 포함) · 재는 조건이 아닐 때(메인 메뉴 등 — 다시 놀 때 곧바로) | 2.1절 표 그대로 + 결과 흐름을 모달과 같이 본 것은 해석(성공 직후 1.2 s 안에 카드가 먼저 뜨고 보상이 그 위에 쌓이는 것을 막음) |
| N-PC-08 | 간격을 바꾸면 0부터 다시 · 카드가 닫히면 0부터 다시 | "마지막 카드(없으면 실행 시작) 뒤로" |
| N-PC-09 | 카드 글 = WF-14 5절 문장 그대로(제목 + 본문 두 키). `minutes`는 들고만 있음(글에 안 넣음) | 정본 문장에 분이 없다 |
| N-PC-10 | 메인 메뉴 👪 아이콘 = 기존 UI 아이콘 `face` | 👪 그림 아이콘이 없고 새 아이콘은 자산 소유자 몫 |
| N-PC-11 | 입구 = 2초 꾹 누르기 | WF-11 2절 · 10.2절(셈 문제 관문은 쓰지 않음 — U-UX-03). 2.1절 표 "보호자 확인 문제를 푼 뒤"와 어긋남 → CR-PC-5 |
| N-PC-12 | 꾹 단추 키보드 = 포커스가 있을 때 `ui_accept`(Space·Enter) 누르고 있기 | WF-14 3절 "키보드는 Space를 3 s 누르기". 키 반복 입력은 엔진이 거른다 |
| N-PC-13 | 꾹 진행 원은 움직임 줄이기에서도 그린다 | 누르는 동안의 진행 표시(꾸밈 움직임 아님). 맥박·튐 없음 |
| N-PC-14 | 확인 상자 본문 키 = `core.parent.erase.body`(보호자 범주 80/170) · 제목·단추 = `core.dialog.erase.*` · 토스트 = `core.ui.toast.erase_*`(파일은 `parent_corner.json`) | `core.dialog.<id>.body`(40자 · 문장 규칙)로는 "지워지는 것 목록 + 보관 안내"(DM-UX-09)가 들어가지 않는다 |
| N-PC-15 | 약속 상자 문장은 금지 낱말을 쓰지 않고 뜻으로 말한다: 「다른 상품을 보여 주지 않아요.」 · 「돈이 드는 것이 없어요.」 · 「인터넷을 쓰지 않아요.」 · 「개인정보를 모으지 않아요.」(en 같은 뜻) | WF-11 2절 그림은 "🚫 광고 없음 · 🚫 결제 없음"인데 UX-H10 도구(`tools/development/uxh_check.gd` 금지 표지 — 시험 `test_h10_real_core_catalog_has_no_forbidden_text`)가 부정문도 잡는다. 도구는 내 소유가 아님 → CR-PC-8 |

## 4. 실행한 것 · 결과

- `tools/ci/g --headless --path . --import` 종료 0(새 `.uid` 9개 — 같은 커밋에 넣음).
- `check_scripts.gd` → `CHECK files=690 errors=0` · `tools/ci/check_layers.sh` → `LAYER_CHECK RESULT: PASS violations=0` · i18n 검사 → `I18N_CHECK RESULT: PASS violations=0`.
- 내 시험: `test_break_reminder.gd` 3/3 · `test_parent_corner.gd` 11/11 통과(FakeClock). 메인 메뉴를 쓰는 기존 시험 25개 파일(127) 통과.
- 첫 CI(run `20261213T045640Z-5f1e02e-kaq0`)가 잡은 것 1: IT-LO-08 대체 배치(`test_localization_flow`, 보호자 글 624 px × 4줄)에서 xx `core.parent.erase.body` · `core.parent.break.desc`가 5줄 → 영어 글을 줄임(`239b57e`). 그 전 UX-H10 도구 시험이 약속 문장을 잡음 → N-PC-15.
- **마지막 CI** run `20261213T053653Z-239b57e-dlz3`(커밋 `239b57e`, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=3` — PR1 `not_run` · R1 missing 5(IT-SL-07·08·13·14 · SCN-06 — 다른 작업자) · R3 창 모드 9 `not_executed`뿐. 시험 1,772 실패 0 · `required_tests.json` failed 0 · ES-T15 실행·통과. V1~V12 · L1 · T1 · PI · CU1 · M1~M7 · S1 · R2 · R4 · R5 · G1 통과.

## 5. 대역

- FakeClock(시험이 옮김 — 실제로 기다리지 않음) · FakePlatform(`user_data_dir_display`에 가짜 사용자 이름 `someone`이 든 홈 경로 — 화면에 안 나오는지 단언) · InMemorySaveStorage(지우기 전 보관본 `slot_1.reset-*` 확인).
- 등록 전 길: 보호자 공간 = 씬을 직접 만들어 UIManager `ScreenHost` 맨 위 자식으로(같은 테마) · 카드 = 시계 opener가 씬을 `ModalHost`에. 등록 뒤엔 같은 시험이 실제 push · open_modal 길을 탄다(분기 = `has_screen`).
- 메인 메뉴 👪 요청 = 시험 안 UIManager 하위 클래스 `MenuUiProbe`(push 기록 · `has_screen` 덮어쓰기 — 트리에 붙이지 않음).
- 진행 지우기 실행기 = 시험이 넣음(SaveManager 정본 API 호출 — 시험은 R-19 범위 밖).

## 6. 변경 요청 (무엇 · 왜 · 제안)

| ID | 대상(소유) | 무엇 · 왜 · 제안 |
|---|---|---|
| CR-PC-1 | Queen(레이어 예외) · I0 | **진행 지우기 경로**. 왜: N-PC-01 — 지금은 위험 구역이 제품에서 숨는다. 제안 둘 중 하나: **(A) 규칙 그대로** — 셸 조립 `presentation/app/app.gd` `_attach_shell`(R-19 예외 폴더 `presentation/app/`)에 한 줄(아래 블록). **(B) 예외 경로 바꿈** — `layer_rules.json` `forbidden_calls_from` → `res://presentation/` → `except`의 `"res://presentation/menus/guardian/:reset_progress"` → `"res://presentation/menus/parent/:reset_progress"`, ARCHITECTURE 2.4절 요지 코드 블록 같은 줄 · R-19 글, TEST_PLAN LC-T27 견본 경로(`tests/fixtures/layer_check/lc_t27/ok/presentation/menus/guardian/` · `lc_r19_bypass/ok/presentation/menus/guardian/`) — 그 뒤 화면 `setup`의 기본 실행기를 직접 호출로. (A)는 정본 변경 없이 바로 된다 |
| CR-PC-2 | I0(`presentation/ui/ui_manager.gd` — 1b CS 소유 · 브리프 5.2절) | 화면 등록 두 줄(아래 블록). 등록하면 메인 메뉴 👪가 보이고 내 시험이 실제 push · open_modal 길로 돈다 |
| CR-PC-3 | I0(`presentation/app/app.gd`) | 쉬어 가기 시계 조립 한 줄 — `_attach_shell`의 UIManager `setup` 바로 뒤(아래 블록). 창 앞·뒤 알림은 엔진이 모든 노드에 보내므로 더 이을 것 없음. 시계는 시험 셸에도 붙는다(내 시험은 붙은 시계를 찾아 쓴다) |
| CR-PC-4 | AX(`settings_screen.gd`) · 늦으면 I0 | 설정의 「👪 보호자 공간」 입구(UI_UX_SPEC 2.1절 입구 둘째) — 단추 하나 → `push(&"parent_corner", {})`, 보임 = `has_screen(&"parent_corner")`(D-061). 들어온 흐름이 메인 메뉴가 아니면 지우기는 꺼진다(N-PC-06) |
| CR-PC-5 | D(정본 글) | UI_UX_SPEC 2.1절 "P6 새 화면 4" `parent_corner` 행 "보호자 확인 문제를 푼 뒤" → "2초 꾹 누르기 관문을 지난 뒤"(10.2절 · WF-11 2절과 맞춤 — 셈 문제 관문은 10.2절이 쓰지 않기로 함) |
| CR-PC-6 | D(정본 글) | WF-14 3절 꾹 누르기 문장을 WF-11 2절 · 10.2절 순서(꾹 → 확인 상자)로 맞추거나 "어느 쪽이든"으로 |
| CR-PC-7 | I0(등록 뒤 확인) | 화면 순회(`screen_tour.gd`)가 `parent_corner`(입구 상태)와 `break_reminder`(args `{}` — 카드는 기본값으로 뜸)를 돈다. 메인 메뉴 키보드 차례에 설정 다음 👪가 끼므로 ↓ 횟수로 끝내기를 찾는 시험이 있으면 확인(찾은 것: `test_p5_f2_w4_keyboard`는 월드맵까지만 — 영향 없음) |
| CR-PC-8 | UX-H10 도구 소유자(`tools/development/uxh_check.gd`) · D | 보호자 공간 약속 줄(`core.parent.promise.*`)만은 "없음"을 말하는 문장이라 금지 표지 검사에서 빼는 목록(키 접두 허용)을 두면 WF-11 그림 문구(광고 없음 · 결제 없음)를 그대로 쓸 수 있다. 정하지 않으면 지금 문장(N-PC-15) 유지 |

CR-PC-1 (A) · CR-PC-2 · CR-PC-3 정확한 줄:

```text
# presentation/ui/ui_manager.gd — SCREENS
	&"parent_corner": "res://presentation/menus/parent/parent_corner_screen.tscn",       # P6 #17 WF-11 §2 · args {} — P6-PC
# presentation/ui/ui_manager.gd — MODALS
	&"break_reminder": "res://presentation/ui/overlays/break_reminder.tscn",             # P6 #18 WF-14 §5 · args {minutes} — P6-PC
# presentation/app/app.gd — _attach_shell, ui.setup(s, input, overlay) 바로 뒤
	BreakReminderClock.attach(ui, s)   # 쉬어 가기 시계(UI_UX_SPEC §2.1 break_reminder — P6-PC)
	ParentCornerScreen.default_reset_executor = func(sv: AppServices) -> Result: return sv.save.reset_progress()   # CR-PC-1 (A)
```

## 7. Queen 결정 요청

| ID | 질문 | 권장 |
|---|---|---|
| Q-PC-1 | CR-PC-1 (A) 셸 한 줄 주입 / (B) R-19 예외 경로를 `parent/`로 | (A) — 정본 변경 없이 단계 1.5에서 바로. (B)는 정본 문서 셋을 고침 |
| Q-PC-2 | 지우기 순서 WF-11(꾹 → 확인) vs WF-14 3절(확인 상자 안 꾹) | WF-11 · 10.2절(지금 구현) |
| Q-PC-3 | 쉬어 가기 시간이 차서 메인 메뉴로 나간 경우 — 메뉴에서 띄울지, 다시 놀 때 띄울지 | 다시 놀 때(지금 구현 — 메뉴 시간은 세지 않는 규칙과 같은 쪽) |
| Q-PC-4 | 약속 상자 문구 — WF-11 그림 그대로(광고 없음 · 결제 없음, UX-H10 도구에 예외 필요 · CR-PC-8) / 금지 낱말 없는 지금 문장 | 지금 문장(도구·정본 변경 없음) |
