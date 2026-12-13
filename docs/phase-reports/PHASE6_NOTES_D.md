# Phase 6 메모 — P6-D 단계 3 자동 대리 점검 (작업자 메모, 정본 아님)

> 지시: Queen → P6-D(2026-12-13). 지시문 = `PHASE6_STEP3_BRIEF.md` 1절 · 3절 · 4절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절, "P4" → "P6").
> 기준 커밋 `ed7cd3f`(`git merge-base --is-ancestor ed7cd3f HEAD` 참). 가지 `worktree-agent-ae906d4978e99ab80`.
> 읽은 것: `PHASE6_NOTES_I0.md` 3절(대본 `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` · CD-P6-01~09) · `tools/development/auto_playcheck/**` ·
> `PHASE5_NOTES_D.md` · `PHASE5_NOTES_I2.md` 6절(tap_blocked · D-105 Q-I2-2) · `PHASE6_NOTES_AX.md`(CR-AX-6 · CR-AX-7 · N-AX-03 · Q-AX-3) · `PHASE6_NOTES_AR.md` ·
> `docs/quality/defects/BUG-0064.md` · UI_UX_SPEC 7.1절(포커스 링) · 제품 화면 코드(보상 · 보코 상태 · 배움 노트 · 보호자 공간 · 쉬어 가기 · 편집기 팔레트 · 리그).
> 소유 = 브리프 3절 머리(`tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` ·
> `tests/unit/tools/test_uxh_check.gd` · `tests/integration/ui/test_screen_hit_areas.gd` · 이 메모). 임시 파일 = `build/scratch/p6d/`(git 무시 — 대본 덤프 ·
> 고장 넣기 스크립트 · 콘텐츠를 미리 합친 버리는 가지 worktree, 커밋 안 함).
>
> **이 대리 점검은 사람 전체 플레이 MAN-P6-01을 대신하지 않는다.** 도구는 실제 셸·화면을 사람과 같은 입력 길(Viewport.push_input — 누름 · 끌기 · 키)로
> 끝까지 밟고 값 · 목적지 · 그려진 알림 · 키보드 초점을 확인했을 뿐이다. 재미 · 읽힘 · 손맛 · 연출 느낌 · "작성자 아닌 사람" 조건은 사람 몫(D-073)이다.

## 1. 반영표 (브리프 3절 → 한 것)

| # | 브리프 3절 | 한 것 | 상태 · 커밋 |
|---|---|---|---|
| 1 | 전체 한 바퀴(실제 셸) + 키보드만 | 새 대본 `p6_full`(빈 저장 → 모든 월드 `all_worlds` 그대로 → 진행 · **그려진 알림** 확인 → 둘러보기: 읽어 주기 켬 → 보코 상태 네 탭 → 상점 모자 사기 · 입기 → 배움 노트 다섯 탭 · 🔊(도구 음성) → 허브마다 들어가 보코 모자 · 바람방울 모두(걸어서) → `core.ach_bells_all` → 보호자 공간(2초 꾹 · 쉬어 가기 20분) → 쉬어 가기 카드 → 일시정지 📖 → 첫 스테이지 퍼즐(모자 · 📖 · 해답 · 실행 중 📖 꺼짐 · 카드 미룸) → 보상 → 🎬 → 카드). `p6_full_kbd` = 같은 둘러보기를 **키보드만**(마우스 누름·끌기 0 — 새 걸음 `kbd_tile` = 팔레트 ↑↓ Enter로 해답). 대본은 **데이터에서**(월드 · 첫 스테이지 · 바람방울 = 모듈 루트, 상점 모자 · 보너스 = Core 카탈로그) — 고정 월드 목록 없음. 출시 월드 표(`content_rules.json` `release_worlds`)와 대조해 표에 없는 월드 = 경고 줄. | 끝 `9c315ab` · `628f6f2` · `6c1b44f` |
| 2 | `ui_tour.gd` 데이터 구동 + 새 화면 | 기본 순회 끝에 P6 화면을 **실제 값**으로(빈 `{}` 0): 견본 스테이지를 기준 해답으로 풀어 **실제 보상** → 보코 상태 4탭 · 배움 노트 5탭(stage_id = 견본) · 🔊 · 보호자 공간(관문 → `pass_gate` 내용) · 쉬어 가기(설정 값/허용값) · 새 블록 카드(견본 팔레트 블록 — 「알았어!」로 닫음) · 끝 화면(`completion.finale` 월드) · 열린 월드마다 허브 방울 HUD. P5 O-2: W2 보상 = 실제 결과(전 `open_modal(reward, {})`) · 견본 = `--tour-world=<id>` 또는 카드 차례 첫 월드. headless = 열림 확인 줄 `UI_TOUR OPENED`. | 끝 `63500ac` · `6759ebf` · `628f6f2` |
| 3 | `tap_blocked` 승격 | 대본 표시 `tap_blocked` + 끌기 → **④ not_found 판정**(`p4_flow.tap_blocked` — 패널·타일 사각형 · 칩 · 이유). 끌기 대체 길 지움. | 끝 `9c315ab` |
| 4 | 고대비 × 글자 크기 × ko·en·xx 숫자 | `ui_check.text_contrast`(글자–바탕 대비 — 고대비면 7:1) · `ui_check.text_clip_problems`(글 잘림·넘침) · `uxh_check.focus_ring`(링 두께 · 링 ↔ 바깥 바탕 대비) · `uxh_check.h13_numbers`. 실제 화면 순회 H13 = **ko·en·xx × 조합 8**(고대비 켬 4 포함 — NOT_JUDGED 0)마다 `UXH H13_NUM` 줄. | 끝 `6c1b44f` · `fb25893` · `632c849` |
| 5 | CR-AX-6 · CR-AX-7 | CR-AX-6 머리말 고침. CR-AX-7 = UX-A01을 **넘긴 뒤** 잰다(`ensure_control_visible` → 재기 → 되돌림) + 설정 「보기 편하게」·「보호자」 탭 순회 · `ui_check.min_size_problems(after_scroll)`(H13도 같은 규칙). | 끝 `6c1b44f` |
| 6 | BUG-0064 실측 | 도구 `boko_sep.gd` + 대본 `p6_boko`(모든 월드 허브 · 첫 스테이지 퍼즐 × 몸 색 카탈로그 전부) + 합성 그림 자가 시험 `boko_sep_check.gd`(12/12). 숫자 = **창 확인 대기**(화면 잠김) — 5절 명령 · 규칙 ② 제안. | 도구 끝 `001f873` · 숫자 대기 |
| 7 | 고장 넣기 | 6절 표 — 제품 고장 10개(FI-1~8 · 7b · 9): 잡힘 8(⑥ 6 · ④ 2 — tap_blocked 포함) · 경고 1(FI-9 — 설계대로) · 효과 없음 1(FI-7) · 매번 되돌림 · 커밋 0 | 끝 |
| 8 | 창 몫 | 작업 내내 `CGSSessionScreenIsLocked = Yes` → **창 확인 대기**(4절 끝 · 5절 명령) | 대기 |

## 2. 만든 것 · 바꾼 것

| 파일 | 무엇 |
|---|---|
| `auto_playcheck/p6_plans.gd` | 데이터 구동(`first_stage` · `bells_of` · `shop_hat` · `shop_price` · `bell_bonus`) · 새 대본 `p6_full` · `p6_full_kbd` · `p6_boko` · 둘러보기 차례(쉬어 가기 20분을 바람방울 **뒤에** — 여러 월드를 걷는 동안 실제 시간 카드가 끼어들지 않게) · `stage_build`(p4_worlds 스테이지 대본에서 실행 앞까지) · `kbd_build`(평평한 해답만 — N-D02) · `p6_tour`에 그려진 알림 확인 |
| `auto_playcheck/p6_steps.gd` | 걸음 `kbd_tile`(Tab → 팔레트 → ↑↓로 그 블록 → Enter) · `boko_sep` · 탐침 `notices`(보상 화면 배지 + 업적 토스트 ≥ 풀린 업적 · 레벨 업 배너 수 — 매 6프레임 지켜보기) · `focus`(초점 주인이 있나 — 없으면 ④) · `reward_idle`(보상 연출 끝) · `coins_gain.at_most` |
| `auto_playcheck/boko_sep.gd` · `boko_sep_check.gd`(새) | BUG-0064 실측 도구 · 합성 그림 자가 시험(5절) |
| `auto_playcheck/p4_flow.gd` · `p4_worlds.gd` | `tap_path` → `tap_blocked` ④(3번) |
| `auto_playcheck/p4_main.gd` · `p4_driver.gd` · `run_p4_flow.sh` · `analyze_p4_flow.py` | `--save worlds_done:all`(월드 수 = 데이터) · 대본 기본값(p6_full 6000 s · p6_full_kbd 1500 s · p6_boko 1800 s) · `--release-worlds`(런처가 `content_rules.json`에서) → 사건 `release_worlds` · `AUTO_P4_01 WARN unlisted_world|missing_release_world` · 요약 줄 · 그려진 알림 요약 |
| `auto_playcheck/pc_contract.gd` | 새 이름: ui `get_toast_node` · reward `get_shown` `is_animating` · palette `keyboard_tile` · boko_rig `apply_cosmetics` `get_body_color` · `RIG_NODES`(BlobShadow) |
| `tools/development/ui_check.gd` | `backdrop_color` · `text_contrast` · `text_clip_problems` · `scrolled_rect` · `min_size_problems(after_scroll)` |
| `tools/development/uxh_check.gd` | `focus_ring` · `h13_numbers` · H13 `usable_problems` = 넘긴 뒤 크기 |
| `tests/unit/tools/test_uxh_check.gd` | CR-AX-6 머리말 · 실제 화면 H13 = ko·en·xx · 숫자 줄 · 알려진 결함 대기 줄(`KNOWN_DEFECTS` — CD-P6-11 · CD-P6-12) · H13 숫자 단언 |
| `tests/integration/ui/test_screen_hit_areas.gd` | CR-AX-7(넘긴 뒤 · 설정 두 탭 더) |
| `presentation/app/debug/ui_tour.gd` | 2번(8절 "태그 뒤 Core 변경") |

## 3. 정한 것 · 다르게 한 곳 (N-Dnn)

- **N-D01 키보드 한 바퀴의 넓이**: 44스테이지를 키보드로 푸는 것은 하지 않았다. 마우스 한 바퀴(`p6_full`)가 44스테이지 · 월드 완료 흐름 · 끝 화면을 밟고,
  키보드 한 바퀴(`p6_full_kbd`)는 **P6 화면·흐름 전부 + 퍼즐 하나(팔레트 키보드로 해답)**를 모든 월드를 끝낸 시작 견본에서 밟는다. 칩 값 바꾸기 · 감싸기 ·
  식의 키보드 몸통은 P5 `w<n>_kbd`(변수 만들기) · 시험 `test_editor_keyboard*` 몫.
- **N-D02 `kbd_build`**: 기준 해답 main이 평평한 문장 블록 줄이고 칩 값이 블록 기본값과 같을 때만(첫 월드 첫 스테이지 = `move_forward` 둘 — 데이터로 판단).
  아니면 대본이 비어 실행 인수 오류(bad_args)로 드러난다(조용히 넘기지 않음).
- **N-D03 시작 견본 코인**: 월드를 끝낸 저장 견본(`worlds_done:<k>`)은 코인 0이라 `p6_full_kbd` · `p6_menu`는 `seed_coins 300`(시작 견본 — VR-2 허용)으로 시작하고 사는 것은 게임 흐름.
  `p6_full`(빈 저장)은 실제로 번 코인으로 산다.
- **N-D04 그려진 알림 판정**: 업적 = 보상 화면 배지 카드(`get_shown().badges`) + 보상 밖 업적 토스트(`toast_kind = achievement`)의 합이 풀린 업적 사건 수 이상 ·
  레벨 업 = 보상 화면 `Level` 배너(보상 노드 하나당 1). 사건만 세던 I0 `progress` 탐침은 그대로 두고 그 위에 더했다.
- **N-D05 보상 연출 중 Enter**: 키보드 🎬은 보상 연출이 끝난 뒤 누른다(`reward_idle`) — 제품 규칙(RB-10: 연출 중 첫 Enter = 연출 끝내기)이라 결함 아님.
- **N-D06 옷장 칸**: 키보드 대본은 옷장의 처음 칸(모자 = 화면 기본)을 그대로 쓰고, 칸 단추를 키보드로 누르면 초점이 사라지는 것은 **대본 끝** `kf_slot_focus`가
  ④로 잡는다(CD-P6-10 — 그 앞 걸음을 다 밟은 뒤 드러나게).
- **N-D07 H13 숫자의 바탕색**: 그림 없이(headless) 테마 값으로 — 자기/조상의 **채운** StyleBoxFlat bg. 그런 상자가 없는 글(3D·그림 위 — 허브 HUD 등)은 `no_bg`로
  세고 판정 밖(그 화면은 창 그림 몫). 바탕이 그림인 곳도 같다(N-D09 ④).
- **N-D08 넘긴 뒤 크기(CR-AX-7)**: 순회 시험은 실제로 넘겨서(`ensure_control_visible`), H13 판정 몸통(정적)은 `scrolled_rect`(넘길 수 있는 조상의 보이는 크기 안
  컨트롤 크기 — 같은 값)로. 넘길 수 없는 자르는 조상에 걸린 것은 전처럼 실패.
- **N-D09 H13 숫자 재는 법**(처음 숫자가 틀렸던 곳들 — 고친 뒤 값만 4절에 적는다): ① 나타나기·사라지기 연출 중인 화면(쉬어 가기 카드 · 허브 월드 이름)은
  조상 modulate 알파가 글과 바탕을 **같이** 흐리게 한다 → 같이 받는 몫은 rgb만 · 글만 받는 몫(글 노드 ~ 바탕 노드 아래)은 알파까지. ② 글 잘림은 글 폭을
  손으로 재지 않고 **엔진 최소 폭**(자르기·줄임표를 잠깐 끄고 `get_minimum_size`)과 실제 폭을 비교 — Button·Label.text는 번역 키를 담고 화면은 번역된 글을
  그리며(자동 번역) 아이콘은 `icon_max_width`로 줄어든다(손 계산 = 거짓 7,449줄). ③ 포커스 링 = Tab 정지점(`FOCUS_ALL`)만 — 누를 때만 초점(`FOCUS_CLICK` — 보코 상태
  미리보기 SubViewportContainer)은 키보드 링 대상이 아니다. 편집기 Part(머리줄 도구 · 칩)는 Tab 정지점이 아니라 편집기 키 처리가 초점을 주고 스스로 잉크 외곽선을
  그린다(`BlockView.Part._draw`) — 이 숫자 밖(창 그림 몫). ④ 바탕 = 그림(3D 보드 BoardTexture · 미리보기)이 깔린 곳은 테마 값으로 정하지 않는다(`no_bg`) —
  처음엔 보드 덧판 단추 뒤를 BoardFrame(Panel 엔진 기본 상자 #1A1A1A)으로 잡아 링 1.2:1 거짓이 났다.

## 4. 돌린 명령과 결과

**아래 표 = main 병합 뒤 끝 실행**(Queen "콘텐츠 병합 끝" — main `0288771`을 합친 `cffdafe` 위, 깨끗한 트리). 개발 중에는 콘텐츠가 main에 없어
버리는 가지(`ed7cd3f` + P6-C 콘텐츠 가지 + 임시 커밋 1 + 이 가지 — 브리프 1절 허용, 병합·push 안 함)에서 돌렸고, 병합 뒤 그 가지·worktree는 지웠다.
병합 전·후 결과는 같다(다른 점 = `p6_full` 걸음 1048 → 1049 · W4 s12 다시 만든 콘텐츠). 모두 headless(Compact 1280×720 — P5 N-D06).
명령 꼴 = `tools/development/auto_playcheck/run_p4_flow.sh --plan <대본> --headless --out build/scratch/p6d/runs/<이름>`(대본별 기본 저장 · 시간 한도는 런처).

| 대본 | 시작 견본 | 결과 | 걸음 | 시간 | 확인한 것(사건 · check) |
|---|---|---|---|---|---|
| `p6_full`(브리프 3절 1 — 마우스) | 빈 저장(새 게임) | **PASS** · 검출기 0 · ⑦ 126상태 1,749개 0 | 1049/1049 | 1105 s | 4월드 44스테이지(기준 해답 · 월드 완료 흐름 · W4 끝 화면 · 다음 섬 카드) → 진행(업적 21 · 레벨 19 · 코인 2,587) → **그려진 알림**(보상 배지 20 · 레벨 업 배너 15 · 업적 토스트 2 ≥ 풀린 업적 21) → 읽어 주기 켬 → 보코 상태 4탭 → 모자 사기(코인 ⑥) · 입기 → 배움 노트 5탭 · 🔊(가짜 포트 `said 1`) → 허브 4곳 모자 ⑥ · 바람방울 8 × 4 걸어 줍기(저장 ⑥ · HUD 글 ⑥ · 보너스 코인 ⑥) → `core.ach_bells_all` ⑥ → 보호자 공간(2초 꾹 · 쉬어 가기 20분) → 시계 건너뛰기 → 쉬어 가기 카드 · 계속 → 일시정지 📖 → 퍼즐 모자 ⑥ · 📖(stage_id ⑥) · 실행 중 📖 꺼짐 · 실행 중 카드 미룸 ⑥ → 보상 → 🎬 → 카드. check 213개 실패 0 |
| `p6_full_kbd`(브리프 3절 1 — 키보드만) | 모든 월드 끝 + 코인 300 | FAIL **④ 1 = CD-P6-10**(마지막 확인 걸음 — 의도) | 90/92 | 89 s | 마우스 입력 **0**(키 46 · 꾹 1 · 팔레트 키 2 · 걷기 8): 설정 → 보호자(Space 꾹) → 쉬어 가기 20 → 보코 상태 4탭 → 모자 사기·입기 → 배움 노트 5탭 · 🔊 → 허브(태그 Enter) → 바람방울 → 시계 → 카드 → 📖 → 메인 → 스테이지 → 타일 → 시작 → 📖 → **팔레트 키보드로 해답** → 실행 → 보상 연출 끝 → 🎬 → 카드 · 업적 토스트 11 · 그리고 옷장 칸 단추 Enter 뒤 초점 ④ |
| `p6_tour` | 빈 저장 | **PASS** | 337/337 | 253 s | I0 둘러보기 + 그려진 알림(보상 배지 5 · 레벨 업 배너 7 · 토스트 1) · check 75 실패 0 |
| `p6_menu` | 첫 월드 끝 + 코인 300 | **PASS** | 126/126 | 99 s | check 23 실패 0 |
| `p6_kbd` | 첫 월드 끝 | **PASS** | 27/27 | 4 s | — |
| `p6_bells` | 모든 월드 끝 | **PASS** | 72/72 | 313 s | 월드 4곳 × 8 걸어 줍기 · HUD "Bells 0/8 → 8/8" ⑥ · 보너스 코인 ⑥ · `ach_bells_all` ⑥ |
| `p6_boko` | 모든 월드 끝 | **PASS**(흐름) | 62/62 | 18 s | 5절(숫자 = 창 확인 대기) |
| `all_worlds`(바꾸기 전 도구 — 비교) | 빈 저장 | PASS | 871/871 | 770 s | — |

- `release_worlds`(출시 월드 표 `tests/module/content_rules.json`) 대조: 모든 실행에서 데이터 4월드 = 표 4월드 · 경고 0(사건 `release_worlds`).
- 병합 뒤 바람방울 두 개 자리 바뀜(W3 B8 · W2 Bell05 — Queen 알림)은 대본이 데이터에서 자리를 읽어 그대로 걸어 주웠다(`p6_bells` · `p6_full` ⑥ 0).
- ui_tour(`presentation/app/debug/ui_tour.gd` — 디버그 개발 인수 `--ui-tour --out=<폴더>`, 격리 HOME, headless):
  기본 순회 **`UI_TOUR RESULT: PASS … opened=17 headless=1`** — 실제 보상(stars 3 · coins 66 · xp 35) · 쉬어 가기 `{"minutes":20}`(설정 허용값) ·
  새 블록 카드 `{"block_ids":["move_forward"],"stage_id":"adventure_island.s01"}` · 끝 화면 `{"world_id":"space_adventure"}`(completion.finale) ·
  보코 상태 4탭 · 배움 노트 5탭(stage = 견본) · 🔊 · 보호자 관문/내용(unlocked = true) · 허브 방울 HUD "방울 0/8". W2(`--w2`) **PASS**(보상 = 기준 해답 실제 결과).
  그림 판정은 창 몫(headless = `UI_TOUR SHOT_SKIPPED`).
- UX-H13 숫자(`tools/ci/run_tests.sh --add res://tests/unit/tools/test_uxh_check.gd` — 실제 셸 화면 57~60개 × 조합 8 × ko·en·xx, headless 1280×720):

| 숫자 | 보통 대비(조합 4) | 고대비(조합 4) | 문턱 |
|---|---|---|---|
| 글자 대비 최솟값 | **4.55** (보코 상태 꾸미기 타일 글 #4A5A70 on 노랑 #FFC83D) | **10.52** (실패 덧판 응원 글 #000 on #FFA24C) | 4.5(큰 단추 글 3) · 고대비 7 |
| 대비 미달 글 | 0 | 0 | 0(단언) |
| 잰 글 · 바탕 없는 글(3D·그림 위 — 창 몫) | 460~528 · 179~198 | 460~502 · 179~188 | — |
| 글 잘림 ko · en | 0 | 0 | 0(단언) |
| 글 잘림 xx(의사 로캘 — 보고만) | 12~21 | 12~21 | — 줄임표 4곳: 제어 바 상태 칩 글 · 상태 설명 · 퍼즐 머리줄 브리핑 · 허브 추적기 제목 |
| 포커스 링(Tab 정지점) 수 · 가장 얇은 두께 | 305~323 · 2 px(별명 칸 엔진 기본 상자 등) | 304~317 · 2 px | ≥ 2 px(테마 링 = 3 px · 고대비 4 px) |
| 링 대비 미달 · 링 없음 | 5 · 4 | 5 · 4 | 0 — **알려진 결함 CD-P6-12만**(별명 칸 1.51:1 / 고대비 1.61:1 · 소리 슬라이더 4개) |

  위 숫자는 병합 전 이 가지(`632c849`)에서 잰 값 — 단언(대비 미달 0 · ko·en 잘림 0 · 링 = 알려진 결함 밖 0)은 병합 뒤 끝 CI의 C6에서 다시 돈다(10절).
  화면이 잠겨 headless 값(테마 상자 색 — 그림 없이)이다. 3D·그림 위 글과 링(바탕 = 그림)은 숫자 밖 — 창 그림 몫(창 확인 대기 — 아래).
- 히트 영역(CR-AX-7 — `--add res://tests/integration/ui/test_screen_hit_areas.gd`): 3/3 PASS(설정 「보기 편하게」·「보호자」 탭 포함 · 넘긴 뒤 잼).
- 정적 검사 `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` → `CHECK files=714 errors=0`. 도구 시험 `test_playcheck_contract` 2/2 ·
  `test_auto_p4_01` 13/13 · ui_check를 쓰는 시험 85개 PASS · 분석기 `python3 -m unittest`(analyze_p4_flow) 24 OK.

**창 확인 대기**(브리프 3절 8 — 작업 내내 `ioreg -n Root -d1` `CGSSessionScreenIsLocked = Yes`). Queen이 화면이 풀린 기계에서
`tools/development/run_windowed_gate.sh --preflight` 뒤 한 줄씩(모두 `caffeinate -dimsu`):

| 몫 | 명령 |
|---|---|
| 창 한 바퀴(마우스) | `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full --out build/evidence/P6/p6_full` |
| 창 한 바퀴(키보드) | `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd --out build/evidence/P6/p6_full_kbd` |
| BUG-0064 | 5절 명령 |
| 새 화면 그림(ui_tour) | `caffeinate -dimsu tools/development/ui_w2.sh --out build/evidence/P6/w2`(W2 6화면 × 2언어 × 크기) 그리고 기본 순회 그림은 `godot --path . --windowed -- --ui-tour --out=<절대 폴더>` |
| UX-H13 창 몫(그림 위 글·링) | 위 그림을 사람이 본다(UX-H13 사람 행 — 숫자는 이 메모 표) |

## 5. BUG-0064 실측 (Q-AR-1)

**상태: 도구 끝 · 숫자 = 창 확인 대기**(작업 내내 `CGSSessionScreenIsLocked = Yes` — 렌더 그림이 없으면 숫자를 만들지 않는다).

- 도구: `tools/development/auto_playcheck/boko_sep.gd`(걸음 `boko_sep`) · 대본 `p6_boko`(월드 열거 = 모듈 루트 데이터 — 월드마다 허브 → 보드 → 첫 스테이지 퍼즐,
  자리마다 몸 색 카탈로그 전부 = `cosmetics.json` slot `body_color` 5색, 기본 산호 `core.cos_color_coral` #FF7A59 첫째).
- 방법(같은 틀을 `Engine.time_scale = 0`으로 멈춘 채 세 장): full(보이는 그대로) · no_shadow(BlobShadow 숨김 + 리그 메시 해 그림자 끔) · none(리그 숨김).
  몸 가면 = diff(no_shadow, none) — 몸·꾸미기·얼굴판 화소. 가장자리 쌍 = 가면 테두리에서 안·밖 2 px 표본(full 그림) → **|ΔL\*|**(CIE L\*) 중앙값 ·
  10번째 백분위 · ≥ 15 몫 · **WCAG 대비**(1.4.11 비텍스트) 중앙값 · ≥ 3 몫 · 같은 쌍의 no_shadow 값(그림자가 더한 분리) · 몸 영역 평균 L\* − 같은 화소 none 값.
  보코 둘레 상자(리그 ± 0.9 m 투영)만 재고, 가면 테두리 그림 `shots/boko_*.png`를 남긴다(사람이 맞는 곳을 쟀는지 본다).
- headless 실행(`--plan p6_boko --headless`): **62/62 걸음 · 사건 40개**(4월드 × 허브·퍼즐 × 5색) 모두 `applied = true`(공개 `apply_cosmetics` →
  `get_body_color` 확인) · `judged = false`("창 확인 대기") · 끝에 빈 꾸미기로 되돌림. 저장은 바꾸지 않는다(렌더 실측 도구 — 게임 흐름 시험 아님).
- 자가 시험(그림 합성 — 렌더 없이): `tools/ci/g --headless --path . --script res://tools/development/auto_playcheck/boko_sep_check.gd` →
  **`BOKO_SEP_CHECK PASS 12/12`**(같은 명도 = 가장자리 0.0 · 제안 규칙 FAIL / 어두운 몸 ↔ 밝은 바닥 = 색 ΔL\* 51.7 그대로 · PASS / 그림자 고리 = full > no_shadow /
  카탈로그 5색 · 기본 첫째 / 산호 L\* 66.4 = BUG-0064 계산 재현).
- **창 확인 대기 — Queen이 화면이 풀린 기계에서 한 줄**(먼저 `tools/development/run_windowed_gate.sh --preflight`):
  `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_boko --out build/evidence/P6/boko_sep && caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_boko --size 1920x1080 --out build/evidence/P6/boko_sep_regular`
  → `grep '^BOKO_SEP ' build/evidence/P6/boko_sep*/stdout.log`(크기마다 40줄 — 월드 · 자리 · 색 · 숫자) + `shots/boko_*.png`.

**규칙 ② 다시 쓰기 제안**(단계 6 정본 동기화 — 문턱 숫자는 창 실측 뒤 Queen이 정한다):

> ② 몸 색은 **실제 화면에서** 타일과 갈라져 보여야 한다: 출시 모든 월드의 허브 · 첫 스테이지 퍼즐(기본 카메라 · Compact 1280×720 · Regular 1920×1080 창)에서, 몸 색 카탈로그 **전부**에
> 대해 보코 실루엣 가장자리 안팎(2 px)의 명도 차 **|ΔL\*| 중앙값 ≥ 15 그리고 10번째 백분위 ≥ 5**(윤곽 · 바닥 그림자 · 얼굴판 · 조명 포함 — 렌더 그림에서
> 잼). 색 값끼리의 ΔL\* ≥ 25(지금 문장)는 쓰지 않는다 — 기본 산호(L\* 66.4)를 포함해 어떤 정본 몸 색도 지킬 수 없다(BUG-0064 계산).
> 잼 = `p6_boko` 대본(`boko_sep`) · 회귀 시험 = 같은 숫자를 창 suite에서(`## @test-id BUG-0064`).

- 왜 이 꼴: 아이 눈에 "묻힌다"는 가장자리에서 일어난다(영역 평균은 몸 가운데 하이라이트가 끌어올린다) — 중앙값 = 대부분의 둘레, 10번째 백분위 = 가장
  묻힌 쪽(그늘 진 옆구리)이 아예 0이 아님. WCAG 3:1(비텍스트)은 함께 내지만(판정 후보 2) 밝은 타일 위 밝은 몸에서 L\* 차보다 엄격하게 떨어지므로 첫 실측을 보고 고른다.
- 창 실측이 15/5를 못 넘는 색이 나오면: 그 색은 꾸미기 쪽 처리(윤곽선 · 그림자 진하게)로 갈지, 색을 바꿀지 = 단계 6 Queen 결정(지금 색은 그대로 — D-114).

## 6. 고장 넣기 (되돌림 · 커밋 안 함)

병합 전 버리는 가지(`build/scratch/p6d/probe` — 지금은 지움)의 **제품 코드 한 곳**을 일부러 망가뜨림(임시 스크립트 `build/scratch/p6d/fi/apply.py` — 정확히 한 군데 바꿈을 확인) →
대본 headless 한 번 → `git checkout -- presentation tests/module` → `git status` 깨끗함(매번 0줄) 확인. 런처 `--fault`(도구 안 관찰 고장)가 아니라 제품을 바꾼
것이라 판정 줄 `fault=none`이고, 잡혔는지 = 판정 FAIL + 그 고장 자리의 검출기 줄.

| # | 넣은 고장(제품 파일) | 대본 | 잡힘 | 검출기 · 걸음 · 근거 |
|---|---|---|---|---|
| FI-1 | 보상 화면이 업적 배지 카드를 그리지 않음(`reward_screen.gd` 배지 줄 건너뜀) | `p6_tour` | **잡힘** | ⑥ `p6_notices` — 그린 배지 0 + 토스트 1 < 풀린 업적 6 (202 s) |
| FI-2 | 레벨 업 배너를 그리지 않음(`_level_line` 조건 뒤집음) | `p6_tour` | **잡힘** | ⑥ `p6_notices` — 레벨 업 배너 0 < 1 (201 s) |
| FI-3 | 허브 보코가 장착을 입지 않음(`world_hub_controller.gd` 리그 만들 때 빈 꾸미기 + 갈아입기 다시 입힘 끔) | `p6_menu` | **잡힘** | ⑥ `p6_hub_hat` — 허브 보코 모자 ≠ 산 모자(② 0) |
| FI-4 | 허브 방울 HUD 수가 하나 적음(`explore_hud.gd` "%d/%d") | `p6_bells:4` | **잡힘** | ⑥ `b_space_adventure_hud` — "Bells 7/8"(기대 8/8) (58 s) |
| FI-5 | 쉬어 가기 카드가 퍼즐 실행 중에도 뜸(`break_reminder_clock.gd` 실행 중 미루기 지움) | `p6_menu` | **잡힘** | ⑥ `p6_break_deferred_run` — showing = true(기대 false) (92 s) |
| FI-6 | 🔊가 말하지 않음(`speak_button.gd` speak 부르지 않음) | `p6_menu` | **잡힘** | ⑥ `p6_spoken` — said 0(가짜 포트) (14 s) |
| FI-7 | 칩 말풍선이 팔레트를 피하지 않음(`param_popover.gd` `_clear_of_pass` 끔 — P6-ED R-1 되돌림) | `w4_full`(`worlds_done:3`) | **안 잡힘 — 이 크기·데이터에서 효과 없음** | PASS 288/288 · 말풍선이 탭할 타일을 덮은 적 0번(`reposition` 사건 0) — Compact headless W4에서는 R-1이 없어도 칩 말풍선이 팔레트 타일과 겹치지 않는다. 겹칠 때의 판별력은 FI-7b |
| FI-7b | 칩 말풍선이 팔레트 위 전체 높이를 덮음(`param_popover.gd` 패널 = 팔레트 가운데 · 높이 전부 — 넘겨도 패널 밖 자리 없음) | `w4_full`(`worlds_done:3`) | **잡힘** | ④ **tap_blocked** `w4_s05_b05_value_variable_into_steps` — 패널 [916, 84 · 352×536]이 `Tile_value_variable`을 덮고 사람 길(닫기 → 팔레트 휠 24번 → 칩 다시)로도 자리 없음 · 109/288에서 멈춤(끌기로 넘어가지 않음) |
| FI-8 | 배움 노트 「노트」 탭 단추가 키보드 초점을 못 받음(`learning_guide_screen.gd` focus_mode NONE) | `p6_kbd` | **잡힘** | ④ `k_guide_tab` — "keyboard: Tab never reached" `Tab_journal`(Tab 60번) (4 s) |
| FI-9 | 출시 월드 표에서 한 월드를 뺌(`tests/module/content_rules.json`) | `p6_kbd` | **경고**(설계대로 — 판정 아님) | `AUTO_P4_01 WARN unlisted_world space_adventure (not in release_worlds — warning only)` · 사건 `release_worlds` unlisted 1 · 판정 PASS |
| (실제) | CD-P6-10 — 고장이 아닌 제품 결함 | `p6_full_kbd` | 잡힘 | ④ `kf_slot_focus` |

- 처음 FI-3은 고친 줄이 쓰지 않는 지역 변수 경고(경고 = 오류)를 내 컴파일 오류(② 6)와 함께 잡혔다 — 동작 고장이 아니라 버리고 쓰는 값으로 다시 넣었다(위 행).
  처음 FI-7(말풍선 크기 = 팔레트 사각형)은 말풍선 자신의 ± 단추를 화면 밖으로 밀어 ④ "outside"(`w4_s02_b11_steps_2.0` `Step1`)로 잡혔다 —
  탭 길(tap_blocked)을 보이려고 실제로 있을 법한 회귀(R-1 되돌림)로 다시 넣었다(위 행).

## 7. 결함

### Core 결함 (태그 뒤 — 고치지 않음, BUG 번호는 Queen)

**CD-P6-10 (중간 — 키보드만) 보코 상태 옷장: 칸 단추(Slot_*)를 키보드로 누르면 초점이 사라진다**
- 재현: `run_p4_flow.sh --plan p6_full_kbd --headless`의 마지막 확인 걸음 `kf_slot_focus` — 메인 → 월드맵 → 보코 상태 → `Tab_wardrobe` → `Slot_body_color`에서 Enter
  → 초점 주인 없음(④ `keyboard: focus lost after the key press` — Tab·화살표가 어디로도 가지 않음, 키보드만 쓰는 아이는 그 자리에서 길을 잃는다).
- 원인(코드): `character_status_screen.gd` `select_slot` → `_rebuild_content` → `_clear_content`가 초점을 가진 칸 단추를 `remove_child` + `queue_free`하고 새 단추에
  초점을 주지 않는다. 같은 꼴(코드 읽기 — 대본은 안 밟음): 산 뒤가 아닌 **이미 가진 꾸미기를 Enter로 입기**(`_after_loadout_change` → `_rebuild_content`) —
  산 뒤(`_on_confirm_buy`)는 타일에 다시 초점을 주어 괜찮다(그래서 대본 앞 걸음 = 모자 사기·입기는 지나간다).
- 제안: 다시 만든 뒤 같은 칸 단추(`_slot_buttons[_slot]`) · 입은 타일(`get_tile(id)`)에 `grab_focus()`(산 뒤와 같은 꼴). 회귀 = `p6_full_kbd` 그대로(끝 걸음 PASS).

**CD-P6-11 (낮음 — 번역 여유) Compact 1280×720 · 큰 글자 · 의사 로캘 xx에서 퍼즐 제어 바 「힌트」가 화면 오른쪽 밖으로 나간다**
- 재현: `test_uxh_check.gd` `test_h02_h13_real_screens`(H13 — 이 단계에 ko·en에 xx를 더함) `1280x720/xx/coding_editor:*` `[text=large]` 조합 4개 × 상태 9 = 36줄 —
  `ControlBar/Hint` x 1147 · 폭 149 → 오른쪽 끝 1296 > 1280. ko·en은 0. 시험에는 알려진 결함 줄(`UXH H13 KNOWN_DEFECT`)로 두었다(그 밖 새 줄 = 실패).
- 원인: 제어 바 한 줄의 최소 폭(단추 글 · 상태 칩)이 글이 40 % 길어지고(UI_UX_SPEC L-4) 큰 글자면 Compact 폭을 넘고, 줄이는 규칙(아이콘만 · 줄임표 · 두 줄)이 없다.
- 제안: Compact 제어 바 = 넘치면 단추 글을 줄임표/아이콘만으로(UI_UX_SPEC 4.4 Compact 행) — 또는 xx를 출시 판정에서 뺄지 Queen 결정(Q-D-2).

**CD-P6-12 (중간 — 키보드 · 고대비) 테마 밖 포커스 링: 별명 칸(LineEdit) = 엔진 기본 상자 · 설정 소리 슬라이더 = 링 없음**
- 재현: `test_uxh_check.gd` H13 숫자(24 조합×언어 모두): 첫 실행 `NicknameStep/…/Nickname` 링 #CCCCCC 2 px — 흰 카드 위 **1.51:1**(고대비 1.61:1) ·
  설정 「소리」 `Slider_master|music|sfx|voice` = focus 상자 없음(`has no focus ring`). 시험에는 알려진 결함 줄.
- 원인: `ThemeFactory`가 Button 꼴에만 focus 상자(잉크 3 px · 고대비 검정 4 px)를 건다 — LineEdit · HSlider는 엔진 기본(LineEdit = 옅은 회색 2 px)이거나 없음.
  슬라이더는 `grabber_area_highlight` = `grabber_area`(같은 채움)라 초점이 와도 엔진 기본 손잡이 그림만 바뀐다.
- 제안: LineEdit · HSlider에도 같은 focus 상자(정본 7.1 `focus`) · 슬라이더 `grabber_area_highlight`를 다르게. 다른 Tab 정지점 링은 모두 바깥 테마 바탕과
  ≥ 3:1 · ≥ 2 px였다(4절 표 — 304~323개). 보드 덧판 단추처럼 3D 그림 위 링은 숫자 밖(창 그림 — N-AX-03의 "안쪽 흰 링"이 필요한 곳은 거기다).

### 콘텐츠 결함

없음 — 대리 실행(4월드 44스테이지 · 바람방울 32 · 월드 보너스 · `core.ach_bells_all` · W4 끝 화면)에서 콘텐츠 때문에 멈춘 곳 0 — 병합 전(버리는 가지)과
main 병합 뒤 끝 실행 모두. 검증기의 W4 s01 팔레트 경고 1개는 Queen이 그대로 두기로 한 것(Q-C-3 · D-117)이라 적지 않는다.

## 8. 태그 뒤 Core 변경

| 파일 | 바꾼 것 | 사유 |
|---|---|---|
| `presentation/app/debug/ui_tour.gd` | P6 새 화면 순회(실제 보상 · 보코 상태 4탭 · 배움 노트 5탭 · 🔊 · 보호자 공간 관문/내용 · 쉬어 가기 · 새 블록 카드 · 끝 화면 · 허브 방울 HUD) · W2 보상 = 기준 해답 실제 결과(빈 `{}` 열기 지움) · W2 실패 프로그램 = 비우고 넣기(앞 언어 초안이 남아도) · 견본 월드 개발 인수 `--tour-world` · headless 열림 줄 · 그림 없는 실행 판별 = 찍기 시도(frame_post_draw 30프레임 · 빈 그림 — 표시 서버 이름을 묻지 않음, R-16) | 브리프 1절 예외 · 3절 2(P5 O-2). 디버그 빌드 개발 인수에서만 실행(릴리스 = 무시). 게임 흐름·저장 경로 변경 없음 — 0.3.1로 묶을 것 |

## 9. Queen 결정 요청 · 변경 요청

| # | 무엇 | 제안 |
|---|---|---|
| Q-D-1 | BUG-0064 규칙 ② 다시 쓰기(5절) | 화면 실측 꼴(가장자리 \|ΔL\*\| 중앙값 ≥ 15 · 10번째 백분위 ≥ 5 — 모든 월드 허브·퍼즐 × 몸 색 전부). 문턱 숫자는 창 실측(5절 한 줄) 뒤 확정 |
| Q-D-2 | 의사 로캘 xx를 출시 판정에 넣는가 — CD-P6-11(Compact 큰 글자 「힌트」 화면 밖) · xx 줄임표 4곳(4절 표) | ko·en = 0이라 xx는 번역 여유 자리 보고로 두고, CD-P6-11만 0.3.x에서 고친다 |
| Q-D-3 | N-AX-03 · Q-AX-3(안쪽 흰 링 생략) — UX-H13 "판정 불가" 숫자 해소 | 테마 바탕 위 한 겹 링은 모든 조합에서 3:1 · 2 px 이상(CD-P6-12 두 곳 빼고) → 보통·고대비 정본 행을 "바깥 한 겹"으로 맞추되, 3D 그림 위 링(보드 덧판 · 허브 HUD)은 창 그림으로 판정(창 확인 대기) |
| Q-D-4 | 키보드 한 바퀴 넓이(N-D01) | P6 화면·흐름 전부 + 팔레트 키보드 해답 1스테이지로 충분한지 — 44스테이지 키보드는 P5 `w<n>_kbd` · 편집기 키보드 시험 몫 |
| CR-D-1 → P6-T | `tests/unit/tools/test_playcheck_contract.gd`(P6-T 소유) `P6_SCRIPTS`에 새 계약 묶음의 존재 확인 두 줄 | `"reward": "res://presentation/menus/reward/reward_screen.gd"` · `"palette": "res://presentation/editor/palette_view.gd"` — 지금은 묶음 이름·메서드 목록만 대조되고 스크립트에 메서드가 있는지는 안 본다(`get_shown` · `is_animating` · `keyboard_tile`) |

## 10. 끝 검증 (브리프 4절)

- Queen "콘텐츠 병합 끝"(main `0288771`) → `git merge main`(충돌 0 — 병합 커밋 `cffdafe`) · 버리는 가지 `p6-d-content-probe`와 그 worktree 지움(병합한 적 없음) ·
  병합 전 미리 돌린 CI는 멈춤(셈 안 함) · 끝 대리 실행 = 4절 표.
- 끝 CI 1회차 `20261213T152520Z-2651da4-9qqa`: `CI_VERDICT RESULT: FAIL failed_checks=6` — **내 잘못 1개**가 L1 · V2(C3 · C6) · V5(시험 실패 2) · R3(LC-T14 실패)를
  만들었다: `ui_tour.gd`의 headless 판별이 `DisplayServer` 이름을 물었다(R-16 — presentation은 운영체제·표시 서버 싱글턴 금지). 층 검사 시험
  `test_layer_rules.gd` 두 개(`test_real_project_has_no_layer_violations` · `test_marker_and_wrapper_verdict_on_hang`)가 잡음. 고침 = 찍기 시도로 판별(8절 행) →
  `layer_check.gd` `LAYER_CHECK RESULT: PASS violations=0 files=817` · `test_layer_rules.gd` 35/35 · ui_tour headless 기본·W2 PASS. 나머지 = PR1 `not_run`(리허설 =
  P6-T 몫) · R1 missing 3 = IT-SL-07 · IT-SL-08 · SCN-06(P6-T 몫 — 허용) · R3 not_executed 9(창 모드).
- **끝 CI 2회차** `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`(깨끗한 트리 `3e4102f`): run **`20261213T160644Z-3e4102f-w9rb`** ·
  마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1 `not_run`**(플러그 리허설 — `--rehearsal`은 P6-T 몫, I0 때와 같은 알려진 항목) ·
  **R1 `required=663 missing=3`** = IT-SL-07 · IT-SL-08 · SCN-06(P6-T 몫 — 브리프 4절 허용) · **R3 `not_executed=9 failed=0`**(창 모드 미실행). 그 밖 전부 PASS:
  시험 **1,843개 · 실패 0**(V5 0) · CU1 `merges=8 pass=8` · M3 `MODULE_VALIDATOR RESULT: PASS modules=4 … errors=0 warnings=1`(W4 s01 — Q-C-3) ·
  S1 44/44 · L1 `violations=0` · C6 안 UX-H13 숫자 `UXH H13_NUM PASS combos×langs=24 problems=0`(알려진 결함 줄 CD-P6-11 36 · CD-P6-12 24 + 96).
- 문서 검사(이 메모): R1 `R1 ALL PASS`(종료 0) · R2 종료 0(`out/req_coverage.json` · `out/text_length.json` 다시 씀 → 둘 다 되돌림) · 계획 시험 수 `PLANNED_TESTS RESULT: PASS total=664 r4=pass`(I0 값 그대로).
