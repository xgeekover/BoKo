# Phase 3 메모 — P3-F 블록 편집기 (단계 3, 작업자 메모, 정본 아님)

> 지시: Queen → P3-F(2026-12-07). 읽은 것: `PHASE3_STEP3_BRIEF.md` 전부 · `PHASE3_STEP2_BRIEF.md` §1~§4 · `PHASE3_PLAN.md`(작업 분해 단계 3 P3-F 행 ·
> 부록 A P3-F = SCN-03ⓦ · 부록 C) · `PHASE3_NOTES_A.md`(편집 모델 — EditOp 14종·DT-1~8·ED-CUR·`tap_target`·`set_edit_context`) ·
> `PHASE3_NOTES_S.md` §3(BlockEditor 스텁 — CR-10) · `PHASE3_NOTES_D.md`(UX-A 규칙 N-D-02 `ui_aux_target`·N-D-03·N-D-04) ·
> UI_UX_SPEC §4·§5.1~§5.13·§6.6·§6.7·§7·§8 · CODING_ENGINE §3·§11 · TEST_PLAN §3.14 SCN-03 · ARCHITECTURE §7.2.
> 기준 커밋 `bb3435e` → `1156d28`(main ff — Queen 알림: F5~F8/F1 `program_*` 액션). 브랜치 `worktree-agent-abf703425d9b91048`.
> Queen 조정(작업 중): 프로그램 영역 키 `core.ui.program.title|start|end`·`core.ui.palette.title`·`core.ui.block_count`·`core.ui.edit_locked`·
> `core.ui.slot.empty_body`·`core.ui.cursor.here`는 F의 `editor.json`. 제어 바·상단 바·오버레이 키(`core.ui.run|…`)는 V의 puzzle.json — 겹치지 않게.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `bb3435e` → `git merge --ff-only main` = `1156d28`. 화면 잠김 `CGSSessionScreenIsLocked=Yes`(작업 내내 — 그래도 창은 그려졌다: §7 창 실행·그림) |
| A. DropResolver + 경계 시험 | 완료 | `drop_resolver.gd` · `test_drop_resolver.gd`(13) |
| B. 블록 모습·레일·칩·칸 | 완료 | `block_view.gd`(BlockView + 안쪽 Part·RailList·Metrics·Ctx) |
| C. 프로그램 영역·팔레트·커서·블록 수·숫자 말풍선·이름 고르기 | 완료 | `program_area_view.gd`·`palette_view.gd`·`insert_cursor.gd`·`block_counter.gd`·`param_popover.gd`·`name_picker.gd` |
| D. BlockEditor(끌기·탭·선택 도구·키보드·잠금·강조·실행 번호·검증 표시·해 보기·기록하기) | 완료 | `block_editor.gd` |
| E. 문장·아이콘 | 완료 | `localization/{ko,en}/editor.json`(41키) · `blocks.json` `core.var.preset_a~h`(Q-A1) · `assets/ui/icons/editor/` 39개(`svg/scale=2.0`) |
| F. headless 편집기 시험 · SCN-03(창) | 완료 | `tests/unit/presentation/editor_blocks/`(도우미 + 30 시험) · `tests/ui/test_block_editor_scenarios.gd`(SCN-03) |
| G. 변이 · 그림 · run_ci | 완료 | §5 변이 9 · §8 그림 · §7 실행 기록 |
| H. 후속 수정(Queen — P3-V UX-A03 창 실행이 찾은 제목 말줄임) | 완료 | main `5e555a8` ff 뒤. 제목·팔레트 이름 맞춤 라벨 FitLabel · 팔레트 ▲를 아래 띠로 · "내 코드"를 내용 맨 위로 — N-F-20, 시험 `test_editor_titles.gd`(2 — ko·en·xx × normal·large × 1920×1080·1280×720), 변이 3, 그림 다시 찍음 |

## 2. 만든 것

| 파일 | 하는 일 |
|---|---|
| `presentation/editor/block_editor.gd` | **BlockEditor**(정본 시그니처 AR §7.2 그대로 + 보조 — N-F-01). 프로그램 영역(가운데) + 팔레트(오른쪽 끝) **나란히**(D-055 OD-13). 편집은 모두 ProgramModel의 EditOp로만: 끌기 = `drop_targets` 한 번 + DropResolver → `insert_node`/`move_node`, 탭 = `tap_target`(ED-CUR3) → `insert_node`(같은 연산 — REQ-BLOCK-002), 지우기 = 휴지통·팔레트 위·도구 띠·Delete → `remove_node`(함수 정의는 `remove_function`), 복사 = `EditOp.duplicate_node`(CR-A1), 감싸기·풀기 = `wrap`/`unwrap`, 숫자 = `set_param`(merge_key — 말풍선을 연 동안 = 되돌리기 1칸), 이름 = `set_param`(label_key·function_id·variable_id)·`set_variable_label`, 변수 만들기 = `declare_variable`, 함수 만들기 = `define_function`. 놓을 수 없으면 연산 없이 유령이 제자리로(ED-R2). 잠금(§6.6) · 강조(§6.2) · 실행 번호(§6.3) · 검증 표시(§6.7) · ▶ 해 보기(CE IX-1 프로그램) · ● 기록하기(§11.4) · 키보드(§5.11) · 움직임(§7.7 — 탭 250 ms 날아감·놓기 80 ms·돌아감 200 ms·뿅 200 ms, 움직임 줄이기 = 반짝만) |
| `presentation/editor/drop_resolver.gd` | **DropResolver**(Node 없는 순수 함수 — §5.3 수치 전부: 기준점 (24,32) · 끌기 8 px · 틈 48/44 · 식 칸 56/48 · 가로 ±96 · 깊이 12/−16 · 떨림 12 · 자동 스크롤 64 px 띠 400 px/s). 세부 결정 N-F-06 |
| `presentation/editor/block_view.gd` | **BlockView** — 발판 타일(윗면 = 카테고리 색, 6 px 옆면 × 0.75, 모서리 14) · ㄷ자(머리 + 팔 24 + 꼬리 캡 40, 몸통 바탕 깊이 짝·홀 6·12 %, 깊이 4부터 팔에 점) · e_block 띠 "그렇지 않으면" · 이름표 발판(위가 둥근 hat) · 육각·둥근 알약 · 숫자 칩 56×48 · 이름 칩(그림 + 이름) · 빈 ◇·둥근 칸(점선) · 빈 몸통 "여기에 넣어요". 안쪽 **Part**(누르는 조각 — 입력은 handler로) · **RailList**(문장 목록 + 레일 4 px + 점 28 + 실행 번호·"×n"·현재 블록 별) · **Metrics**(Regular/Compact) · §7.2 색 표(N-F-03) |
| `presentation/editor/program_area_view.gd` | **ProgramAreaView** — 머리줄 [블록 수 칩][● 기록하기 / 실행 중 🔒][↶][↷] · 변수 띠(그림 이름 칩 + 변수 만들기) · 스크롤 내용 제목 줄 "내 코드"(N-F-20) → "시작" 깃발 발판 → main 레일 → "끝" 구름 발판 → "내 함수" 구역 · 잠금 베일 30 % · 끄는 동안만 휴지통 96×96 · program.bg + 점 격자 |
| `presentation/editor/palette_view.gd` | **PaletteView** — `build_palette` 항목 그대로(순서·켜짐·남은 개수·이유 툴팁), 카테고리 묶음 머리(32, 2묶음 이상일 때) · "내 함수" 묶음 맨 위(부르기 타일) · 타일 248×64 / Compact 176×64(이름 = 맞춤 라벨 — 1줄 85 %까지, Compact는 띄어쓰기 2줄, N-F-15·20) · ▲▼ 64×64(둘 다 아래 띠 — N-F-20) + 휠 · 흐림(실행 중·꺼진 항목) · 키보드 ↑↓ |
| `presentation/editor/insert_cursor.gd` | **InsertCursor** — 레일 위 노란 띠 4 px + "▶ 여기" 꼬리표(1 s 깜빡임, 움직임 줄이기 = 멈춤). 식 칸 커서 = 그 칸 노란 점선(Part) + 꼬리표 |
| `presentation/editor/block_counter.gd` | **BlockCounter** — "블록 {used}/{max}"(max 없으면 숫자만) + 칸 막대 · normal / near(≥ 80 % — 막대만) / reached(주황 테두리 + 자물쇠) / over(주황 채움 + "!") — 빨강 없음(D-035) · 흔들림(움직임 줄이기 = 깜빡 2회) |
| `presentation/editor/param_popover.gd` | **ParamPopover** — [−] 값(48 px) [＋] 72×72 + 범위 막대 · 폭 > 20이면 [−10][＋10] 64×64 · 끝에서 단추 흐림 + 숫자 튐 · 꾹 누르기 400 ms → 150 ms · 휠·←→·−/＋ · 바깥 누름·Esc·Enter로 닫힘 · 칩 위(자리 없으면 아래) |
| `presentation/editor/name_picker.gd` | **NamePicker** — 그림 이름 격자 4×2(각 120×96): 함수 `core.func.preset_a~h` · 변수 `core.var.preset_a~h` · 부르기 블록 = 정의된 함수 · 변수 블록 = 선언된 변수. 타이핑 없음(BD-4) |
| `localization/{ko,en}/editor.json` | 41키 — Queen 배정 8키(`core.ui.program.title|start|end`·`core.ui.palette.title`·`core.ui.block_count`·`core.ui.edit_locked`·`core.ui.slot.empty_body`·`core.ui.cursor.here`) + 정본 이름 3키(`core.ui.instant.try`·`core.ui.toast.removed`·`core.ui.palette.limit_reached`) + `core.ui.instant.record` + 정본에 이름이 없는 편집기 문구 `core.editor.{tool,lock,tap,branch,functions,variables,picker,wrap,counter,category,refuse}.*`(29). 놓을 수 없는 이유는 새로 만들지 않고 `coding.json`의 `core.editor.drop.*`·`core.editor.palette.*`(P3-E), 검증 문장은 `core.validate.*` |
| `localization/{ko,en}/blocks.json` | `core.var.preset_a~h` 칸 수·개수·크기·풍선·사과·상자·꽃·돌 / Steps·Count·Size·Balloon·Apple·Box·Flower·Pebble(GAME_DESIGN §8.5 — Q-A1) + ko `note` 한 줄 |
| `assets/ui/icons/editor/*.svg` (39) | 자체 제작(대장 접두어는 Queen이 미리 등록) — 해 보기·기록·멈춤·여기·빼기·복사·감싸기·풀기·되돌리기·다시하기·＋·−·▲·▼·깃발·구름·자물쇠·내 함수·내 코드·블록·반복 캡·계속 캡·변수 기본 + 함수 그림 a~h(별·달·구름·무지개·잎·방울·로켓·물고기) + 변수 그림 a~h(발자국·#·자·풍선·사과·상자·꽃·돌). 48 격자·둥근 굵은 선 ink + 포인트 1색, 생성 스크립트로 그린 단순 기하 도형(참고 서비스 아이콘을 따라 그리지 않음). `.import` `svg/scale=2.0`(TX-2) |
| `tests/unit/presentation/editor_blocks/editor_driver.gd` | 시험 도우미(class_name 없음) — 실제 blocks.json·ProgramModel·ThemeFactory, 입력 = `Viewport.push_input(ev, true)`(실제 GUI 길: 누른 컨트롤이 끌기 동안 움직임·떼기를 받는다), 선택 locale = 실제 카탈로그(TestServices real_catalogs, 끝에 DT-6 clear) |
| `tests/unit/presentation/editor_blocks/test_drop_resolver.gd` | ID 없음 — DropResolver 경계 13(±47/48/49 · Compact 43/44/45 · 식 칸 55/56/57·47/48/49 · 가로 95/96/97 · 깊이 152/153 · 묶음 12/13 · 떨림 11/12 · 보이는 영역 · 식 칸 먼저 · ok 무관 · 자동 스크롤 63/64) |
| `tests/unit/presentation/editor_blocks/test_editor_titles.gd` | ID 없음 — 맞춤 2(후속 수정): 팔레트 제목·프로그램 제목·팔레트 타일 이름·묶음 머리가 ko·en·xx × normal·large(테마 ×1.2) × 1920×1080·1280×720(UI 배율 1.5)에서 잘리지 않음(P3-V UX-A03 `text_overflow`와 같은 기준) · 85 % 하한 · 말줄임 없음 · ko·en은 줄바꿈 없이(제목 1줄, 타일 이름 Regular 1줄·Compact 2줄) · 타일이 팔레트보다 넓지 않음 · 두 영역이 편집기 안 |
| `tests/unit/presentation/editor_blocks/test_block_editor.gd` | ID 없음 — 편집기 headless 17: 탭·커서 규칙 · 거절(ED-CUR3) · **끌기 = 탭 같은 프로그램** · 놓을 수 없는 자리 · 자기 안으로 · 옮기기(같은 ID) · 지우기 4길 + 되돌리기 · 숫자 말풍선 + 되돌리기 1칸 · 잠금 + [멈추기] · 블록 수·max_blocks · 이름 고르기 · 키보드만 · 해 보기·기록하기 · 강조·번호 · UX-R05·R06 자기 확인(실제 en 카탈로그) · 검증 표시 · 거절 이유 키 |
| `tests/ui/test_block_editor_scenarios.gd` | **SCN-03** `test_block_editor_drag_and_tap`(창 모드 W1) — §6 |

## 3. 실제 / 스텁 / 대역 사용

| 시험 | 실물 | 대역 | 스텁 |
|---|---|---|---|
| SCN-03(창) | 실제 창·GUI 입력 길 · BlockEditor 전부 · blocks.json 레지스트리 · ProgramModel(P3-A) · ko 카탈로그(CoreDataLoader + GodotTranslationAdapter) · ThemeFactory | 없음 | 없음 — 화면 루트(CodingEditorScreen, P3-V)·실행 엔진은 띄우지 않는다(편집기 단독 시나리오). 조립 연결은 P3-H |
| 편집기 headless 17 | 위와 같음(카탈로그는 UX 자기 확인만 en 실제, 나머지 라벨 = 키) | 없음 | 없음 |
| DropResolver 13 | 순수 함수 | 없음(후보 = 숫자) | 없음 |

## 4. 정본과 다르게 한 곳 · 내가 정한 것 (N-F)

| # | 곳 | 무엇 · 왜 |
|---|---|---|
| N-F-01 | BlockEditor 보조 공개 이름(AR §7.2 밖) | `bind_services(services)`(accessibility.reduce_motion — BoardFrame `bind_services`와 같은 꼴) · `set_reduce_motion(on)` · **`show_issues(issues: Array[ValidationIssue])`**(§6.7 — 첫 오류에만 말풍선 `core.validate.<code>`, 오류 자리 주황 테두리, 빈 ◇ 칸은 그 칸, 경고 표시 안 함) · 조회(시험·코치 마크): `get_program`·`is_compact`·`is_locked`·`is_recording`·`is_dragging`·`selected_node_id`·`last_notice_key`·`palette_tile`·`block_head`·`block_view`·`selection_tool`·`try_button`·`trash_area`·`block_count` · IX-1 프로그램 만들기 `instant_program_for_node`·`instant_program_for_item` → CR-F1 |
| N-F-02 | 만들기·크기 | 씬 없이 BlockEditor를 `new()`로(코드 조립). 화면(P3-V)이 프로그램 + 간격 + 팔레트 사각형(§4.3 Regular `(1040,104) 864×848`)을 주면, 안에서 팔레트 너비 L = §4.2 식(논리 창 너비 W)·간격 16/12로 나누고 Regular/Compact(논리 ≥ 1760×900)를 스스로 고른다 |
| N-F-03 | 블록 색 표 위치(§7.8 `presentation/ui/theme/block_styles.gd` BlockStyles) | 이 단계 `presentation/ui/**`는 P3-V 소유 → §7.2 표를 `block_view.gd` 상수(CATEGORY_FILL·SIDE·SENSOR·WHITE_TEXT)로. UX-A05는 지금 정본 사본을 잰다(N-D-04) → CR-F2 |
| N-F-04 | 블록 줄 간격 | §4.3 "블록 줄(64 + 간격 8)" 대신 **12** — UX-R06 "이웃 히트 영역 ≥ 12"(UX-A02)와 맞춤. 1920×1080 내용 776 px에 76 px 줄이 여전히 10줄. 같은 까닭으로 ㄷ자 머리 ↔ 첫 안쪽 블록·빈 몸통 사이 12, 머리줄·변수 띠·팔레트 단추 사이 12 → CR-F3 |
| N-F-05 | 끄는 동안 미리 보기(§5.2 "틈이 120 ms 벌어지고 아래 블록이 64 px 밀림") | **겹쳐 그린 표시**(카테고리 색 50 % 점선 윤곽 + 레일 점 미리 보기 — 놓을 수 없으면 주황 + 이유 말풍선)로 했다. 틈을 벌리면 끌기 시작 때 잰 후보 자리가 움직여 판정이 흔들린다(끄는 동안 엔진·배치를 다시 부르지 않는 §5.3 원칙). 벌어지는 움직임은 시연 뒤 다시 볼 거리 → CR-F3 |
| N-F-06 | DropResolver 세부(§5.3이 정하지 않은 것) | ① 고를 때 `ok`를 쓰지 않는다 — 가장 가까운 자리가 놓을 수 없는 자리면 그 이유를 보인다(§5.3 "놓을 수 없는 자리") ② 식 블록은 닿는 식 칸을 틈보다 먼저, 문장 블록은 식 칸을 보지 않는다(식 칸은 언제나 wrong_context라 가까운 틈을 가리면 안 됨) — 식 블록을 틈 근처에 두면 틈의 `wrong_context` 이유가 나온다 ③ 보이는 스크롤 영역 밖 자리는 후보 아님(자동 스크롤로 데려옴) ④ 깊이 규칙 일반화: 묶음(가장 가까운 거리 + 12 안)에서 "기준점 x > 들여쓰기선 − 16"인 것 중 가장 깊은 것, 없으면 가장 바깥 ⑤ 떨림 방지는 깊이가 다른 같은 묶음 사이에는 걸지 않는다(가로로 움직여 안·밖을 바꿀 때) ⑥ 끄는 중 스크롤되면 기준점을 스크롤 차만큼 옮겨 끌기 시작 때 잰 자리와 비교 |
| N-F-07 | 초점·키 | 프로그램 영역·팔레트 뿌리 = `focus_mode` ALL(Tab 정지점 — 팔레트 → 프로그램 순 §5.11) + `mouse_filter` IGNORE(누름은 안쪽 조각이 받는다 — UX 검사기 `hit_controls`는 첫 "누를 수 있는" 컨트롤에서 멈추므로, 뿌리가 누를 수 있으면 블록·타일을 전혀 재지 않는다). Godot 4의 키는 초점 컨트롤에만 가고 부모로 올라가지 않는다(실측) → 두 뿌리가 `key_handler`로 BlockEditor에 넘긴다. 블록·타일을 누르면 키 초점을 그 영역 뿌리로 옮긴다(다시 만들기에 안전). 도구 띠·말풍선 단추는 `FOCUS_NONE`(눌러도 Delete·Ctrl+D가 계속 된다) |
| N-F-08 | 머리줄(§4.3 `(1040,104) 576×64`) | ~~제목이 안 들어가면 비워 둠~~ → **N-F-20으로 바꿈**(제목은 내용 맨 위로) · 블록 수 칩은 🧩 그림 없이 글자만(폭) · **Compact의 ● 기록하기는 아이콘만 + 툴팁**(글자 숨김) · 실행 중에는 기록하기 대신 🔒 "실행 중" 칩(해 보기가 꺼져 있다 — IX-R1) → CR-F3(아이콘만 허용 목록 §1.5) |
| N-F-09 | 선택 도구 띠(§5.7 한 줄) | 2×2 격자(빼기·복사 / 감싸기·풀기) — 한 줄이면 576(Compact 424)을 넘는다. 감싸기는 팔레트에 켜진 감싸는 블록이 하나면 바로, 둘 이상이면 고르기 상자. 풀기는 감싸는 블록일 때만 |
| N-F-10 | ▶ 해 보기 · ● 기록하기 | 해 보기 단추는 **문장 블록만**(명령·제어·함수 부르기·변수 — 식 블록은 혼자 프로그램이 될 수 없다), 잠금(실행 중) 동안 없음. 기록하기는 **팔레트에서 해 본 블록만** 커서 자리에 넣는다(프로그램 안 블록을 해 보면 이미 프로그램에 있다). 넣기는 `instant_requested` 앞에 한다 — 즉시 실행이 검증으로 거절돼도 넣은 블록은 남는다(편집기는 결과를 모른다; 되돌리기로 취소) |
| N-F-11 | IX-1 프로그램 | 지금 프로그램 사본에서 main = [그 블록], functions = **그 블록에서 (이어서) 부르는 함수만**(관계없는 함수의 검증 오류가 해 보기를 막지 않게), variables 그대로. 프로그램 블록 = 같은 node_id, 팔레트 블록 = 지금 프로그램의 next_node_seq부터 받은 새 ID(실제 블록과 겹치지 않음 — "임시 ID"), 팔레트 문맥 없이 넣어 max_blocks를 적용하지 않음(IX-2) |
| N-F-12 | 잠금 중 누름(§6.6) | 블록 클릭은 **선택만**(편집 아님 — 도구 띠는 숨김). 끌기·탭 넣기·칩·이름·되돌리기·Delete·Alt+↑↓·변수 만들기 → 편집 없이 "멈추고 고쳐 볼까?"(`core.editor.drop.edit_locked`) + [멈추기](= `stop_requested`). `set_locked`가 ProgramModel 읽기 전용도 함께 건다(세션이 걸어도 같은 값) |
| N-F-13 | 여러 개 뺌 안내(§5.7 토스트 `core.ui.toast.removed` "· ↶ 되돌리기") | UIManager 토스트에는 단추가 없어 편집기 말풍선(문장 + [되돌리기])으로 |
| N-F-14 | 레일·점(§5.1) | 맨 바깥 레일 = 블록 왼쪽 끝 − 12(점 28이 블록 왼쪽 끝에 살짝 얹힘 — "레일 위에 놓인" 모습), 몸통 안 레일 = 안쪽 블록 왼쪽 − 12(점이 팔에 조금 걸침 — 들여쓰기 40 그대로). 점·실행 번호·"×n"·현재 블록 별은 블록 **위에** 그린다(가리지 않게) |
| N-F-15 | Compact 팔레트 이름 2줄(§5.9) | 엔진 줄바꿈은 한글 음절 사이도 끊는다("돌\|기" 실측) → 한 줄에 안 들어가면 **띄어쓰기에서** 두 줄로(맞춤 라벨 FitLabel ② — N-F-20) |
| N-F-16 | 블록 아이콘 | 진한 아이콘(ink)이 보라·남색(loop·logic) 위에서도 보이게 흰 둥근 "돌" 위에 얹는다 |
| N-F-17 | 문장 키 이름 | §5에 이름이 있는 키는 그 이름(`core.ui.instant.try`·`core.ui.toast.removed`·`core.ui.palette.limit_reached`), 없는 것은 `core.editor.*`(coding.json의 `core.editor.drop`·`palette` 영역은 피함) + `core.ui.instant.record`. V의 UX-A07 범주 판정이 이 키들을 어떻게 셀지는 V가 정한다(→ §9) |
| N-F-19 | 거절 문장 | 연산 실패 코드 → 키: DT 코드·function_limit·bad_slot = `core.editor.drop.<code>`(P3-E) · variable_limit = `core.editor.palette.variable_limit` · function_in_use·variable_in_use = 새 `core.editor.refuse.*`(부르는·쓰는 블록이 있어. 먼저 빼 볼까?) · 그 밖 = `core.editor.drop.wrong_context` — 없는 키가 화면에 나오지 않게 |
| N-F-20 | **영역 제목·팔레트 이름 맞춤(후속 수정 — P3-V UX-A03 창 실행: Compact 팔레트 제목 칸 48 px에 en 75·en large 91·ko large 54·xx 전부 말줄임, 프로그램 제목 xx 말줄임)** | §9.1 "말줄임 금지, 85 %까지 줄임"대로 세 가지: ① **맞춤 라벨 `BlockView.FitLabel`**(이 파일 안 — `presentation/ui/widgets/auto_fit.gd`는 P3-V 가지에만 있고 main에 없어 같은 규칙을 편집기 안에 둠): 1줄, 테마 크기(글자 크게 따름) 100 %→85 %(≥ 22) 2 px씩 → (Compact 타일 이름·묶음 머리만) 띄어쓰기 2줄 → 그래도 넘치면 단어 줄바꿈(마지막 수단 — xx 길이 스트레스, 잘라 그리지 않음). 키를 쥐고 지금 언어 문장으로 다시 맞춘다. 말줄임은 끈다 ② **팔레트 ▲를 머리줄에서 아래 띠(▼ 옆)로** — §4.3 "머리줄 64(🧩 블록 · 스크롤 ▲)"와 다름. 머리줄에 ▲(64 + 간격 12)를 두면 Compact 팔레트 200에서 제목 칸이 48 px라 en "Blocks"(75)도 못 들어간다. ▲를 48 px 보조 대상으로 줄이는 안은 UX-R05(팔레트 스크롤 = 보조 대상 아님 — 64)를 낮추는 것이라 고르지 않았다. 아래 띠 [▲][▼] = 140 ≤ 176 · 제목 칸 Regular 196 / Compact 132(아이콘 + 간격 뺌) ③ **"내 코드" 제목을 머리줄에서 내용 맨 위 제목 줄로** — Compact 머리줄 424에는 블록 수·기록하기(아이콘)·↶·↷만으로 제목 칸이 거의 없다(줄바꿈이면 ko도 2~3줄). 내용 폭 Regular 496 / Compact 344 = 제목 1줄(xx large 212 px도). 아이콘만 제목(§1.5 아이콘만 허용 목록 밖 — 목록은 단추)은 쓰지 않았다. 측정(시험 출력 TITLE_FIT, 글 폭/칸 폭@글자 px): Compact 팔레트 ko 44/132@28 · ko large 54/132@34 · en 75/132@28 · en large 91/132@34 · **xx 129/132@24(줄여서 1줄 — 85 % 범위 안)** · **xx large 150 > 132@28 → 줄바꿈 2줄**(85 %에서도 1줄 불가 — 칸 132는 팔레트 200 − 여백 24 − 아이콘 32+8 − 간격 12) / 프로그램 제목 Compact 76~212/344 1줄 / Regular 팔레트 44~182/196 1줄(xx large 182 1줄) · 프로그램 76~212/496 1줄. 타일 이름(블록 이름 크기 26 / Compact 22에서 시작)도 같은 라벨 — ko·en은 Regular 1줄·Compact 2줄 이내, xx만 줄바꿈 |
| N-F-18 | 하지 않은 것(범위·소유 — "구현됨"으로 보고하지 않음) | ① 머리줄 ⋯ "모두 지우기" + 확인 대화 상자(§5.7 — 확인 모달은 UIManager 몫, 조립 P3-H 또는 후속) ② Shift+클릭 여러 개 선택(Could) ③ ㄷ자 접기(Could) ④ 새 블록 카드·NEW 리본(§5.9 — `seen_blocks` 저장, P4) ⑤ sticky drag(Could) ⑥ 실행 중 값 말풍선 "= 6"·변수 띠 현재 값·고른 분기 흐림·✔/✘ 배지·조건 설명 말풍선·"⤵ 함수 실행 중"·한 단계 "다음" 점선(§5.6·§6.3·§6.4 — 디버거 StepInfo·ConditionExplanation을 받을 편집기 API가 AR §7.2에 없음 → Q-F2) ⑦ 아이가 직접 스크롤하면 3 s 자동 스크롤 쉼(§6.2) ⑧ 소리("딸깍"·"통" — 오디오는 화면 루트) ⑨ 툴팁 속 3프레임 그림 ⑩ 변수 초기값 바꾸기 ⑪ 제어 바 멈춤 단추 맥박(§6.6 — V). `run_requested`·`step_requested`·`reset_requested`·`restart_requested` 신호는 계약대로 두었지만 편집기 안에서 내는 곳이 없다(제어 바·단축키 F5~F8은 V) |

## 5. 판별력 — 일부러 고장 낸 변이 (파일마다 3개, 코드는 되돌림)

스크립트 `build/scratch/p3f/mutate.py`(git 무시 폴더): 변이 하나를 넣고 → 그 시험 파일만 `tools/ci/run_tests.sh`(SCN-03은 `--windowed` — 실제 창)로 돌리고 → 원본으로
되돌린다(끝에 `git status` — presentation 변경 없음 확인).

| 변이 | 대상 | 고장 | 잡은 시험 · 실패 출력(GdUnit에서 옮김) |
|---|---|---|---|
| M-DR-1 | `drop_resolver.gd` | 틈 세로 허용 48 → 49(경계 밀기) | `test_gap_vertical_reach_regular FAILED`(dy ±49 should miss — 2 failures) |
| M-DR-2 | 〃 | 떨림 방지 `>` → `>=`(12 px에서 안 바뀜) | `test_hysteresis_twelve_px FAILED` — `Expecting: 1 but was …` |
| M-DR-3 | 〃 | 깊이 기준 −16 → 0 | `test_depth_choice_by_x_within_tie FAILED` — `Expecting: 1 but was …` |
| M-BE-1 | `block_editor.gd` | 탭 자리를 `tap_target` 대신 늘 main 끝(커서 무시) | `test_tap_adds_at_cursor_and_follows_cursor_rules FAILED` — `Expecting: '[jump]' but was …`(3 failures + 1 error) |
| M-BE-2 | 〃 | 휴지통·팔레트 위 놓기 = 지우기 끄기 | `test_remove_by_trash_palette_key_and_tool FAILED` — `Expecting: '[turn_right, jump, move_forward]' but was …`(5 failures) |
| M-BE-3 | 〃 | 말풍선 merge_key에 값을 넣음(누를 때마다 되돌리기 1칸) | 첫 시험은 **살아남음**(마지막 −1만 되돌려도 같은 값) → 시험 보강(−3번 → 되돌리기 한 번이면 연 때 값 8, 더 되돌릴 것 없음) 뒤 `test_param_popover_steps_and_merges_undo FAILED` — `Expecting: 8 but was 7` |
| M-SCN-1 | `drop_resolver.gd` | 끌기 시작 8 → 800 px(끌기가 시작되지 않음) | **SCN-03** `test_block_editor_drag_and_tap FAILED`(창) — `Expecting: 'true' but is 'false'`(`test_block_editor_scenarios.gd:50` is_dragging) |
| M-SCN-2 | `block_editor.gd` | 돌아가는 유령을 지우지 않음 | SCN-03 FAILED(창) — `Expecting: 0 but was 1`(유령 수 — 떠 있는 블록) |
| M-TT-1 | `palette_view.gd` | ▲를 다시 머리줄에(후속 수정 전 배치) | `test_titles_fit_compact_1280x720 FAILED` — `1280x720/en/normal palette title: falls back to word wrap (Blocks) — ko/en must fit without it` |
| M-TT-2 | `block_view.gd` FitLabel | 마지막 수단 줄바꿈 대신 85 % 1줄로 잘라 그림 | 두 시험 FAILED — `1920x1080/xx/normal tile move_forward: text 221 > 180 px (【Móvé fórwárd~~~~~】, 22 px)` |
| M-TT-3 | `block_view.gd` Part | 넓어지는 자식(맞춤 라벨)에 남는 폭을 주지 않음 | 두 시험 FAILED — `1920x1080/ko/normal tile move_forward: text 115 > 1 px (앞으로 가기, 26 px)` |
| M-SCN-3 | 〃 | 끌기 끝에 원래 블록의 흐림을 되돌리지 않음 | SCN-03 FAILED(창) — `Expecting: 1.000000 but was …`(원위치 모습 — 흐림 그대로) |

## 6. SCN-03 시나리오(창 모드)

`test_block_editor_drag_and_tap` — ① 팔레트 타일을 누르고 8 px 안 움직임 = 끌기 아님 → 넘으면 끌기(유령 1) → main 틈에 놓기 → 프로그램 `[move_forward]`·`program_changed`·블록이 프로그램 영역 안에 그려짐·블록 수 1 ② 탭 "N번 반복" → 뒤에 붙고 커서 띠가 반복 몸통 안(ED-CUR2) → 탭 "오른쪽으로 돌기" = 몸통 안 → "시작" 누름(커서 맨 앞) → 탭 "점프" = 맨 앞, 날아가기 끝나면 유령 0, 블록 수 4 ③ 감지(◇) 블록을 문장 틈에 끌기 → 놓기 전 이유 `core.editor.drop.wrong_context` → 놓으면 프로그램 그대로·유령 0 ④ 반복을 자기 몸통 안으로 → 끄는 동안 제자리 흐림 → 놓으면 그대로·이유 `into_itself`·**같은 자리(±0.5 px)로 원위치**·흐림 풀림 / 편집기 위쪽 바깥에 놓아도 원위치 ⑤ 휴지통(끄는 동안만 보임)에 놓아 지우기 → 선택 + 도구 띠 [빼기](반복 + 안쪽 = 2개 → "블록 2개를 뺐어") → [↶] = 같은 ID로 돌아옴.

## 7. 실제로 돌린 명령과 결과

격리 HOME = `build/scratch/p3f/home`(`BOKO_GODOT_HOME`). 숫자는 실제 출력에서 옮겼다.

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import`(시작 · 아이콘 들인 뒤 · `svg/scale` 2.0으로 고친 뒤 · 새 시험 `.uid`) | 종료 0 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=397 errors=0`(정적 타입 경고 = 오류 포함) |
| `… --script res://tools/development/i18n_check.gd` · `layer_check.gd` · `asset_check.gd` | `I18N_CHECK RESULT: PASS violations=0 files=239` · `LAYER_CHECK RESULT: PASS violations=0 files=420`(R-14 — 편집기에 VM·디스패처·시뮬레이션 이름 0) · `ASSET_CHECK RESULT: PASS violations=0 files=89 textures=69` |
| `tools/ci/run_tests.sh --add res://tests/unit/presentation/editor_blocks` | `29 test cases \| 0 errors \| 0 failures \| … 0 orphans`(첫 실행들: 키가 부모로 안 올라감 → N-F-07, 고아 노드 4/시험 → 커서 하나 재사용, `core.var.preset_` 접두 문자열이 L10N-T03 "참조 키"로 잡힘 → 접두 대신 키 목록) |
| `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_block_editor_scenarios.gd`(화면 잠김 Yes) | `1 test cases \| 0 errors \| 0 failures \| 0 orphans` — 창이 그려짐(창 1920×940으로 잡힘 — 화면 높이, 늘림 배율로 논리 1080) |
| `… --add res://tests/unit/localization --add res://tests/integration/ui --add …/test_project_settings.gd --add …/test_asset_check.gd --add res://tests/integration/localization` | 40 중 L10N-T03 1 실패(위 접두 문자열) → 고친 뒤 `tests/unit/localization` + editor_blocks `38 \| 0 failures` |
| `python3 -I build/scratch/p3f/mutate.py` | §5 — 9개 모두 잡힘(M-BE-3은 시험 보강 뒤) |
| (후속 수정) `run_tests.sh --add res://tests/unit/presentation/editor_blocks --add res://tests/unit/localization` | `42 test cases \| 0 errors \| 0 failures \| 0 orphans`(editor_blocks 32 = 13 + 17 + 2). 첫 실행: 타일·묶음 머리 이름이 맞춤 라벨이 되자 문장 카탈로그 없는 시험(라벨 = 키)에서 타일이 길어져 `function_define` 타일이 스크롤 밖 → 시험 도우미가 타일을 보이게 스크롤(`reveal_tile`)한 뒤 누름 |
| (후속 수정) `run_tests.sh --windowed --add res://tests/ui/test_block_editor_scenarios.gd` | `1 test cases \| 0 failures` |
| (후속 수정) `mutate.py M-TT-1 M-TT-2 M-TT-3` | §5 — 3개 모두 잡힘(M-TT-3 첫 변이 `extra` 미사용 → 경고 = 오류 컴파일 실패라 판별력 아님 → 값만 0으로 바꾼 변이로 다시) |
| run_ci — §7.1 | |

### 7.1 run_ci

| 실행 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 3` — `160997c`(첫 커밋, 깨끗한 트리) | run **`20261207T110605Z-160997c-83ra`** — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1** `required=428 missing=58`(= 메인 합친 실행 59 − SCN-03 — 남은 것은 G 42·V 4·H 12의 ID) · **R3** `not_executed=6 failed=0` = IT-LO-06·IT-LO-08·IT-SL-04·SCN-01·SCN-02·**SCN-03** — 모두 `(windowed)`(`--windowed` 없이 돌면 남는 창 모드 ID). V1~V11·PI·L1(`violations=0 files=420`)·T1(BRAND·I18N·SCENE_PERF·ASSET PASS)·R2·R4·R5·G1(`commit=160997c0e289 dirty=False`) pass, M1~M7·S1 해당 없음(모듈 검증기 P4). GdUnit testcase **925**(V6 xml=925 static=925 — 메인 896 + 29), orphans 0. `required_tests.json`: `failed` 0, SCN-03은 `missing_in_source`에 없음(소스 있음)·`not_executed`에만(창 모드 ID) |
| `tools/ci/run_ci.sh --phase 3 --windowed` — **`f042201`**(최종 코드 커밋, 깨끗한 트리, 화면 잠김 Yes) | run **`20261207T111503Z-f042201-gnyx`** — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1** `required=428 missing=58`(남의 ID — 위와 같음) · **W1** `testcases=11 V2:exit=100,V5:failures=9` · **R3 pass** `not_executed=0 failed=0`(창 모드 ID SCN-01·02·**03**·IT-LO-06·08·IT-SL-04 실행·통과 — `found_in_source` 370 = `executed_passed` 370). 그 밖 V1~V11(testcase 926 = 925 + 거절 키 시험 1, orphans 0)·PI·L1·T1·R2·R4·R5·G1(`commit=f0422019a3ac dirty=False`) pass. C6 433,440 ms · W1 99,023 ms. **W1 실패 9개는 모두 그리기를 재는 P2 suite**: `test_perf_windowed.gd` 2(`the W1 window did not draw` · `render CPU time stayed 0`) · `test_explore_visuals.gd` 2(`window never drew a frame (can_draw=false)`) — 잠긴 화면에서 창이 화면에 그려지지 않음. SCN-03 `test_block_editor_drag_and_tap PASSED 2s 484ms`(픽셀을 재지 않는 시험 — 입력·편집·배치만) |

### 7.2 창 모드 ID 판정 — SCN-03

- **창 실행 대기**(브리프 §2 — 꾸미지 않는다): 위 창 실행 run에서 SCN-03은 실제 창으로 실행·통과했지만, 같은 run의 창이 화면에 그리지 못했다
  (`can_draw=false` — `CGSSessionScreenIsLocked=Yes`, 그리기를 재는 P2 suite 4개 실패로 W1 FAIL). SCN-03은 픽셀을 보지 않아 잠김에서도 통과한다 —
  "창이 그린 상태의 통과"는 아직 없다. 잠금이 풀린 때 Queen 재실행(`tools/ci/run_ci.sh --phase 3 --windowed`)으로 판정.
- 참고: 잠긴 동안에도 뷰포트 렌더 결과(`get_texture()`)는 그려졌다(§8 그림 — 스크래치 도구가 뷰포트 텍스처를 저장). 화면에 나타나는지(`window_can_draw`)와는 다르다.

| (후속 수정) `tools/ci/run_ci.sh --phase 3` — **`36e63a4`**(깨끗한 트리) | run **`20261207T114017Z-36e63a4-cjj7`** — `CI_VERDICT RESULT: FAIL failed_checks=2`: **R1** `required=428 missing=58`(남의 ID — 같음) · **R3** `not_executed=6 failed=0`(창 모드 ID 6개 — SCN-03 포함, 같음). V1~V11(testcase **928** — 926 + 맞춤 시험 2, orphans 0)·PI·L1(`files=421`)·T1·R2·R4·R5·G1(`commit=36e63a407a78 dirty=False`) pass. C6 431,207 ms. SCN-03 창 판정은 §7.2 그대로(창 실행 대기) |

**C6 소요 시간(전 → 후)**: 내 기준선 실행은 따로 하지 않았다 — 기준 = 메인 합친 실행(`5b38f26`)의 PHASE3_PLAN 기록 **406~577 s**(작업자 동시 실행 부하로 흔들림), 후 =
**425,961 ms**(`160997c`). 내 두 스위트는 C6 로그 Statistics로 **약 1.3 s**(test_drop_resolver 44 ms · test_block_editor 1,275 ms). SCN-03(창)은 C6가 아니라 W1.

## 8. 그림(증거) — `docs/phase-reports/evidence/P3/editor_P3F_2026-12-07/`

실제 창(Compatibility, M4)에서 편집기만 띄워 찍었다(화면 루트·3D 없음 — 편집기 사각형만 잘라 냄, 각 ≤ 117 KB). 스크래치 도구 `build/scratch/p3f/shot.gd`(커밋 안 함).
창 1600×900 = 논리 1920×1080 Regular(편집기 `(1040,104) 864×848`) / 창 1280×720 + UI 배율 1.5 = 논리 1280×720 Compact(`(632,84) 636×536`). 견본 프로그램 =
앞으로 2 · 오른쪽 · 3번 반복{앞으로 1 · 만약 ◇앞이 막혔나? {점프}} · ⭐별 부르기 · 칸 수 정하기(칸 수 + 2) / 함수 ⭐별 {왼쪽 · 앞으로 1}, 팔레트 16종·max_blocks 20.

| 파일 | 보이는 것 |
|---|---|
| `regular_ko_basic.png` | 발판 타일·레일·시작 깃발·ㄷ자(팔·꼬리 ×3)·육각 감지·숫자 칩·변수 띠·블록 수 14/20 막대·팔레트 묶음 머리·내 함수 |
| `regular_ko_drag.png` | 팔레트 "점프"를 끄는 중 — 유령 + 틈 미리 보기(점선 윤곽 + 레일 점) |
| `regular_ko_bad_drop.png` | 감지 블록을 문장 틈에 — 주황 윤곽 + 이유 말풍선 "이 블록은 여기에 둘 수 없어" |
| `regular_ko_running.png` | 잠금(실행 중): 베일·🔒 실행 중 칩·팔레트 흐림 · 레일 실행 번호 1·2·3·6 · "×2" · 현재 블록 별 + ▶ + 테두리 |
| `regular_ko_select.png` | 선택 + 도구 띠(빼기·복사·감싸기·풀기) + 삽입 커서 "▶ 여기" |
| `regular_ko_popover.png` | 숫자 칩 말풍선 [−] 2 [＋] + 범위 막대 1~9 |
| `regular_ko_picker.png` | 함수 이름 고르기 — 그림 이름 8개(별·달·구름·무지개·잎·방울·로켓·물고기) |
| `regular_ko_try.png` | 팔레트 타일 위 ▶ 해 보기(48×48) |
| `regular_en_basic.png` | en |
| `compact_ko_basic.png` · `compact_ko_select.png` · `compact_en_basic.png` | Compact — 들여쓰기 32·아이콘 32·팔레트 176 이름 2줄(띄어쓰기에서)·기록하기 아이콘만 · 팔레트 ▲▼ 아래 띠 · "내 코드"/"My code" 내용 맨 위(N-F-20 — 후속 수정 뒤 다시 찍음) |

## 9. 계약 변경 요청 · Queen 결정 요청 · 다른 작업자에게

| # | 무엇 | 제안 |
|---|---|---|
| **CR-F1** | AR §7.2 BlockEditor 시그니처 | 단계 6에 `bind_services(services: AppServices)`·`set_reduce_motion(on: bool)`·`show_issues(issues: Array[ValidationIssue])`(§6.7 표시 주체 = 편집기)를 올릴지. 조회 보조(N-F-01)는 시험·코치 마크(§5.12 `palette_block:<id>`·`program_node:<id>`·`insert_cursor`·`block_counter`·`trash` 대상 찾기)용 |
| **CR-F2** | BlockStyles(§7.8) | 단계 6에 블록 색 표를 `presentation/ui/theme/block_styles.gd`(BlockStyles)로 옮기고 UX-A05가 정본 사본 대신 그 코드 값을 읽게(N-D-04). 지금 값은 §7.2와 같다 |
| **CR-F3** | UI_UX_SPEC | §4.3 블록 줄 간격 8 → 12(UX-R06과 맞춤, 10줄 그대로) · §5.2 끄는 동안 "틈이 벌어짐" → 겹쳐 그린 미리 보기(또는 P6 다시) · §1.5 아이콘만 허용 목록에 Compact 머리줄 "● 기록하기" · §5.7 도구 띠 2×2 |
| **CR-F4** | 도구 `tools/development/ui_check.gd`(P3-D) `hit_controls` | 스크롤로 가려진(클립 조상 사각형 밖) 컨트롤도 세어, 팔레트가 길면 아래로 가려진 타일이 ▼ 단추와 "겹침"으로 잡힌다(실측 — 내 자기 확인 시험은 스크롤 없는 팔레트로 피했다). 클립 조상 사각형과 겹치지 않는 컨트롤은 빼는 규칙 제안(UX-A01·A02가 퍼즐 화면을 돌 때 P3-H 전에) |
| Q-F1 | 조립(P3-V 화면·P3-H 연결) | 화면이 BlockEditor를 `new()`로 만들어 Program + Palette 사각형에 두고 `bind_services`. 연결: `program_changed` → 초안 디바운스 · `instant_requested(p)` → `instant_run(p)`(돌려준 issues는 `show_issues`로) · `record_toggled` · `stop_requested`(잠금 말풍선) · `set_locked(is_editing_locked())` · `highlight(node_entered의 id)`·`highlight("")` · `show_run_counts(get_block_run_counts())` · Run/Step 검증 실패 → `show_issues(issues)`. Tab 순서: 팔레트 → 프로그램은 편집기 안에서 걸었다(상단 바 → 팔레트, 프로그램 → 제어 바는 화면이 `focus_next`/`focus_previous`로) |
| Q-F2 | §5.6·§6.3·§6.4의 편집기 안 실행 표시 | 변수 현재 값 · 고른 분기 흐림·✔/✘ · 조건 설명 말풍선 · "⤵ 함수 실행 중" · 한 단계 "다음" 표시는 StepInfo·ConditionExplanation을 받는 편집기 메서드가 있어야 한다(AR §7.2에 없음). P3-H 조립 때 `show_step_info(info: StepInfo)` 같은 이름을 정할지 |
| Q-F3 | 창 모드 판정의 "그려짐" | SCN-03은 SCN-01·02처럼 픽셀을 보지 않아 잠긴 화면(`can_draw=false`)에서도 통과한다(§7.2). W1 판정에 "창이 그렸음"을 요구하려면 suite마다가 아니라 W1 공통 사전 조건(창이 그린 뒤 시작, 못 그리면 W1 = 실행 대기)으로 둘지 — 도구 소유자 결정 |
| (V에게) | 문장 키 | editor.json 키는 §2 표. `core.ui.block_count`는 "블록 {used}/{max}"(자리표시자 포함 14자) — UX-A07 범주(칩 5자?)를 어떻게 셀지 V 판단 |
