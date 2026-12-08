# Phase 4 단계 3 — P4-R 퍼즐 위 P4 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P4-R(2026-12-08). 범위 = `PHASE4_STEP3_BRIEF.md` §3.3(공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3). 계획 ID 0 — 화면 기능 시험(ID 없음, E-8).
> 읽은 것: 단계 3 브리프 전체 · 단계 2 브리프 §2·§3 · `docs/_shared/BRIEF.md` D-071~D-081 · `PHASE4_PLAN.md` 부록 C · UI_UX_SPEC §1.3·§2·§5·§6·§7 · WF-07·08·09 ·
> GAME_DESIGN §7.2~§7.5·§8.3·§8.4·§10.2 · DATA_MODEL §7.12·§8.2.1·§10.9·§11.1 · `PHASE4_NOTES_{A,D,S,W}.md` · `PHASE3_NOTES_J2.md`(K-D1).
> 기준 커밋 `7f8e4ad`(`git merge-base --is-ancestor 7f8e4ad HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4r/`.

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| 1 | **D-079 D-Q1 xx 머리줄 ↷ 밀림 제품 고침 + 창 시험 결함 대기 표 `XX_PENDING` 지움**(같은 커밋) + headless 배치 계산 시험 · 변이 | 끝(창 = 잠긴 화면 "창 실행 대기" — §3, Queen 다시 봄) | `6263d8f` |
| 2 | 보상 화면 `reward`(WF-09 P4분) | 끝 | `49f1b7a` |
| 3 | 미션 패널 `mission_panel`(WF-07 offer · review) | 끝 | `49f1b7a` |
| 4 | 코치 마크 `coach` + TutorialDirector(`advance_on` 5종 · Q-P4-16) · 새 블록 카드(Q-P4-17) · 한 단계 첫 코치 말풍선 | 끝 | `49f1b7a` |
| 5 | 퍼즐 화면 연결(📜 다시 보기 · 실행 끝 → 보상 요청 · 테마 팔레트 · 배경 씬 · CR-W1 NPC 겉모습) | 끝(배경 씬 = W1 데이터에 없음 — 코드만, §5) | `49f1b7a` |
| 6 | 편집기 소리 7키(Kenney Interface Sounds CC0 — 대장) · AudioManager 음량 표 | 끝 | `49f1b7a` |
| 7 | presets 이름 일치 `tutorial_targets`(Q-S10) · 화면 기능 시험 · 새 화면 headless 배치 판정 | 끝 | `49f1b7a` · `874a405` · `8ca85fc` |

## 2. 정본과 다르게 한 곳 · 내가 정한 것 (N-R)

- **N-R01** (D-Q1 고침 방법) 블록 수 칩에 **폭 상한**: `ProgramAreaView.fit_header()` = 영역 안쪽 폭 − (나머지 보이는 머리줄 칸 = 빈칸·기록하기/🔒·↶·↷의 최소 폭) − 칸 사이 간격 →
  `BlockCounter.set_max_width()`(크기·글자 크기·언어·보이기가 바뀌면 다시 — 한 프레임 한 번). 글자 꼴("블록 7/12")이 넘으면 **🧩 + 숫자**("7/12" — 말 없음, 언어와 상관없는 폭,
  UI_UX_SPEC §5.8 칩 그림 `🧩 7 / 12` 그대로), 그래도 넘으면 숫자만. 자물쇠·"!"·칸 막대·툴팁은 그대로. 넘치지 않으면 지금까지와 같다(ko·en Compact 기본 = 글자 꼴 — 시험 확인).
  - 부수 발견: 고치기 전에는 **ko·en도** 한도 도달(12/12 🔒)·넘음(13/12 "!") 칩에서 Compact 머리줄이 영역 안쪽 폭을 넘었다(en은 ↷ 일부 밀림 — 창 시험 8상태에는 그 칩 상태가 없어
    안 잡혔다). 같은 고침으로 풀렸다.
- **N-R02** (새 문장 키 범주) `text_limits.json`(UX-A07 범주 표 — 내 소유 밖)에 새 접두를 더하지 않고 **있는 범주에 맞는 이름**으로 키를 지었다: 버튼·카드 제목 = `core.ui.reward.*`·
  `core.ui.mission.*`(버튼 6/14) · 제목 `core.ui.reward.title`(제목 10/24) · 별 기준·비교·격려·도전·진행 한 줄 = `core.ui.banner.reward_*`·`core.ui.banner.mission_*`(한 줄 안내 30/64, 문장 규칙) ·
  새 블록 카드·코치 = `core.editor.new_block.*`·`core.editor.coach.*`(편집기 설명 30/64). 정본 문서의 이름(UI_UX_SPEC §6.12 `core.ui.reward.star1`·`praise.*`, WF-07 `core.ui.later`)과 다르다 —
  변경 요청 CR-R1. `core.ui.later` → `core.ui.mission.later`는 다른 화면 키와 겹치지 않게(단계 3 동시 작업).
- **N-R03** (★★ 기준 문장) "블록 {n}개 이하"의 n = **StarRater.rate로 잰 값**(par부터 위로 ★★를 받는 가장 큰 블록 수) — UI가 공식을 다시 쓰지 않는다(§6.12 "application 읽기 모델" 대신 —
  그 읽기 모델이 없음, CR-R2). ★★★ = par(데이터) 그대로.
- **N-R04** (미션 패널 보상 미리보기) = **첫 성공 기본 보상 행 하나**(스테이지 `rewards.first_clear` 칸이 있으면 그 칸, 없으면 Core `rewards.json` first_clear — 도전 스테이지는
  first_clear_challenge)를 CoreDataPort로 읽어 그대로 보인다(별 보너스·미션 보상은 더하지 않음 — 계산은 RewardCalculator만). 이미 깬 스테이지 = 미리보기 없이 최고 기록 별만.
  상단 바(Regular) 보상 미리보기 자리(UI_UX_SPEC §4.3 "P4")는 **만들지 않았다**(상단 바 배치 변경 — 미션 패널에서 봄, §5 미구현).
- **N-R05** (코치 마크·새 블록 카드 띄우는 곳) **퍼즐 화면 자식 오버레이**(UIManager 모달이 아님 — D-075 CR-S5 "퍼즐 화면이 직접 띄우는 오버레이"): 모달로 쌓으면 퍼즐 화면이 맨 위가
  아니게 되어 보드 그리기가 멈추고(BoardFrame suspended) 단축키·누름이 막힌다. 코치 마크 = 대상 둘레 네 조각만 어둡게(누름 막음) — 구멍 안 대상은 아이가 직접 누른다(시험이 실제 누름으로 확인).
  화면 계약 `setup(services, args)`는 그대로 받는다(P4-U가 화면 표에 올려 UIManager로 열어도 동작 — 그때 코치는 단계 없이 숨김).
- **N-R06** (**안내 문 — Queen 확인 요청 Q-R1**) 새 블록 카드·튜토리얼·한 단계 첫 말풍선은 `guides_allowed()` = **저장에 그 섬의 첫 진입 기록**(`progress.worlds.<world>.first_entered_at` —
  허브 첫 진입·오프닝 때 `ProgressionService.mark_world_entered`)이 **있을 때만**. 까닭: 개발용 시험 씬·견본 세션으로 연 퍼즐(P3 시험 전부 — ES-T·UX-A01/A02/A06·퍼즐 화면 시험)은 "돌아온 아이"를
  전제로 실제 입력·단축키·Esc를 쓴다 — 안내가 뜨면 그 시험 19건이 깨졌다(처음 실행 기록 `build/scratch/p4r/reg2.log`). 실제 놀이는 언제나 허브로 섬에 들어온 뒤 퍼즐이라 같다.
  틈: 월드맵 📋 스테이지 목록으로 **한 번도 허브에 안 들어간 섬**의 퍼즐에 바로 가면 안내가 없다 — (a) 이대로(허브 첫 진입을 거치는 흐름 — P4-G/U) (b) P4-G가 스테이지 진입 때도
  첫 진입을 기록 (c) 안내를 늘 띄우고 P3 시험(소유 G·U·R)을 "본 블록·본 안내" 저장으로 고침 중 결정 요청(권장 (a) — 단계 4 P4-I W1 전체 흐름이 허브를 지난다).
- **N-R07** (새 블록 카드 args) 정본 `{block_id, stage_id}`(CR-S5)에 선택 `block_ids`(Array)를 더했다 — 한 스테이지에 새 블록이 둘 이상이면 카드 하나(W1 s02 왼쪽·오른쪽 돌기 + 스테이지 맥락
  문장 하나). 스테이지 키가 없으면 블록마다 `description_key`. 보코 반복 그림·팔레트로 날아가기·"NEW" 리본은 만들지 않았다(Q-P4-5 "P6 = 연출 다듬기" — §5 미구현).
- **N-R08** (튜토리얼 한 번만) 끝나거나 건너뛰면 `mark_seen(&"tip", "tutorial:<stage_id>")`, 한 단계 첫 말풍선 = `mark_seen(&"tip", "step_mode")`(DATA_MODEL §12.3 seen_tips — id 꼴은 내가 정함).
  `advance_on` = 정본 5종(tap·block_added·run_started·run_finished·stage_succeeded — 브리프 "4종"은 DATA_MODEL §7.12의 5종으로 읽음). block_added = 편집기 블록 수가 늘었을 때.
- **N-R09** (보상 화면 레벨 줄) 레벨이 오르면 제목 줄 끝 "레벨 n!"(+ 새 칭호 키)만 — 배너·소리 연출은 P6(브리프). Compact 높이 안전망: 단추 줄 위 몸통이 화면보다 길면(큰 글자·긴 번역)
  몸통만 세로로 넘기고 단추 줄은 늘 보인다(실패 패널 §6.8과 같은 꼴). 새로 열림 카드 = Regular 3 · Compact 2장 + 마지막 카드에 "+n".
- **N-R10** (보상 화면 Esc) = 모달만 닫고 퍼즐로(`dismiss_result` — 처음 자리로 돌리지 않음, 잃는 것 없음). 「다시 하기」= 닫기 + dismiss_result + `reset()`(WF-09).
  허브로 가는 단추(섬으로·미션 끝)는 목적지 화면이 있을 때만(일시정지 메뉴 D-061 규칙 — 지금 main에는 HUB·WORLD_MAP 목적지가 없어 주 행동 = 다음 단계, 미션 끝이면 다시 하기).
- **N-R11** (편집기 소리 키 이름) GAME_DESIGN §10.2 이름(`block_pick`·`block_snap`·`block_reject`·`block_delete`·`param_change`)을 따랐다 — UI_UX_SPEC §6.14 표의 같은 뜻 다른 이름
  (`soft_bonk`·`poof`)과 어긋남(CR-R3). 되돌리기 = `core.sfx.rewind`(§6.14), 별 = `core.sfx.star`. 화면은 AudioManager를 모르므로 PuzzleStage가 받은 셸 AudioManager(args.audio)를
  퍼즐 화면이 `get_audio()`로 받아 EditorSfx에 건다. 보상 화면 별 소리는 퍼즐 화면이 요청 args `audio`로 넘긴다.
- **N-R12** (배경 씬) `presentation.backdrop_scene` = AssetLoaderPort.resolve(월드 루트)·load_now(&"stage") → Backdrop 하나(못 부르면 WARN 한 번, 배경 없이). **W1 스테이지는 모두 null**이라
  실데이터로 돌지 않았다(코드만 — 임시 구현 아님, 입력이 없음). 테마 팔레트 = 월드 theme.palette 위에 스테이지 theme_override.palette 칸별 덮기(시험 2 + 실제 W1 대조).

## 3. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor 7f8e4ad HEAD` | 참 |
| 1 | `tools/ci/run_tests.sh --add res://tests/integration/ui/test_puzzle_header_fit.gd`(headless — 창 7 × 배율 3 × ko·en·xx × 글자 크기 2 × 칩 3상태 × 잠금 2 = 756) | `2 test cases \| 0 failures` · `HEADER_FIT checked=756 numbers_only={ "ko": 36, "en": 72, "xx": 148 }` |
| 1 변이 M0 | 제품 두 파일(`block_counter.gd`·`program_area_view.gd`)을 기준 커밋 것으로 되돌림(시험이 부르는 새 함수 셋만 빈 몸) → 같은 시험 | **잡힘** — 문제 816줄: xx 634(그중 "넘겨 볼 수 없음" 196 = 창 시험 D-Q1 줄과 같은 규칙, 예 `1280x720@auto/xx/normal/ready/open/3-<null>: …/Header/Redo is hidden by …/ProgramAreaView which does not scroll`) · ko 36 · en 144. 되돌린 뒤 제품 = 고친 것 |
| 1 창 | `tools/ci/run_tests.sh --windowed --add res://tests/ui/test_puzzle_layout_windowed.gd`(**잠긴 화면** — `CGSSessionScreenIsLocked = true`) | "창 실행 대기 — … window_can_draw=false …" 6 s — **창 결과(결함 대기 0 확인)는 Queen이 풀린 화면에서 다시**(브리프 §3.3) |
| 2~7 | `run_tests.sh --add tests/integration/ui/test_{reward_screen,mission_panel,coach_tutorial,puzzle_overlays_fit}.gd --add tests/unit/presentation/puzzle/test_puzzle_world_look.gd` | 8 + 4 + 5 + 1 + 2 = **20 testcase 통과**(코치 시험 = 실제 W1 s01·s02·s03, 실제 누름) · `OVERLAYS_FIT judged=108` |
| 2~7 변이 | `build/scratch/p4r/mut.sh`(제품 한 줄 바꾸고 시험 하나 → 되돌림) | m1 Q-P4-16 억제 끔 → `test_s02_…` 실패 · m2 보상 코인 +1 → 보상 시험 3 실패 · m3 코치 어둠 누름 통과(IGNORE) → `test_s01_…` 실패(처음엔 못 잡음 — 빈 프로그램에서 실행 단추를 눌러 판정이 비었다 → 누르면 배속이 바뀌는 속도 단추로 고침) · M0(위) |
| 2~7 배치 | `test_puzzle_overlays_fit.gd` 첫 실행 | 잡힘 33줄 → 고침: Compact 1280×720 보상 화면 몸통이 화면보다 김(단추 y 731) → Compact 크기·카드 상한·레벨 줄을 제목 줄로·몸통 세로 넘김 · 코치 [다음] 160×64 < 주 행동 200×80 → 200×80 |
| 회귀 | `run_tests.sh --add tests/integration/ui --add tests/unit/presentation --add tests/integration/coding --add tests/integration/app`(안내 문 전) | `316 test cases \| 52 failures` — 안내가 P3 시험을 가림(N-R06) + 새 소리 파일 가져오기 전 → 안내 문·음량 표 뒤 `tests/integration/ui` + ES 시험 + 편집기 = `82 \| 0 failures` · 소리·절차 `30 \| 0 failures` |
| 소리 | `test_sfx_levels.gd`(0 dB로 잰 피크) | block_pick −3.45 · snap −4.93 · reject −4.77 · delete −4.80 · param −5.08 · rewind −4.84 · star −4.92 dBFS → 음량 표(출력 ≤ −7.08) · delete 앞 무음 → start 0.03 s |
| 1·7 | `check_scripts.gd` · `check_layers.sh` | `CHECK files=… errors=0` · `LAYER_CHECK RESULT: PASS violations=0` |
| 문서 | R1 · R2 · `extract_planned_tests.py` | R1 `ALL PASS`(192) · R2 종료 0(`r2/out/text_length.json`을 다시 썼다 — 커밋하지 않고 되돌림) · `total=656 r4=pass` |
| CI 1 | `tools/ci/run_ci.sh --phase 4`(깨끗한 트리 `874a405`) | run `20261208T114744Z-874a405-x81x` — **내 회귀 1**: T1 ASSET_CHECK 11 위반 = 새 편집기 아이콘 SVG 가져오기 배율 1.0(TX-2는 2.0) → R3 failed 1 = PB-T02(`test_texture_sizes_within_budget`) → `8ca85fc`에서 `.import` 배율 2.0 |
| **CI 2** | `tools/ci/run_ci.sh --phase 4`(깨끗한 트리 `8ca85fc`) | run **`20261208T115821Z-8ca85fc-cmcm`** · `CI_VERDICT RESULT: FAIL failed_checks=10` = 예정 실패만(M1~M7·S1 모듈 CLI 없음 · R1 `required=645 missing=109` = 남의 ID, main과 같은 수 · R3 `not_executed=9` 창 모드) · **R3 `failed=0`** · C6 `1209 test cases \| 0 failures`(main 1,187 + 내 22) · V3 `files=521 errors=0` · L1 `violations=0 files=560` · T1 PASS · PI PASS · R4 656 · G1 깨끗. 이 뒤 커밋은 이 메모뿐 |

## 4. 변경 요청 · 결정 요청

| # | 대상 | 무엇 | 제안 |
|---|---|---|---|
| CR-R1 | UI_UX_SPEC §6.12·WF-07·WF-09 키 이름(Queen · 단계 6) | 보상·미션 문장 키를 text_limits 범주에 맞춘 이름으로 지음(N-R02) | 정본 키 이름을 코드 이름으로 고치거나, `text_limits.json`에 `core.ui.reward.`·`core.ui.mission.` 한 줄 안내 범주를 더하고 키를 정본 이름으로(어느 쪽이든 같은 커밋) |
| CR-R2 | ARCHITECTURE·StarRater(P4-A 파일) | ★★ 기준 블록 수 읽기 모델이 없음(N-R03) | StarRater에 별 기준 읽기 함수(새 이름 — 예 "criteria", 돌려주는 값 = ★★ 블록 수 · par 블록 · par 명령)를 더하고 보상 화면이 그것을 부르게(단계 6) |
| CR-R3 | GAME_DESIGN §10.2 ↔ UI_UX_SPEC §6.14 | 같은 소리 다른 이름(N-R11) | 한쪽으로 맞춤 — 코드는 GAME_DESIGN 이름 |
| CR-R4 | P4-U(화면 표 등록) | 새 화면 넷을 표에 올리면 UX-A01·A02·A06 순회가 `ScreenTour.states_of(id)` args로 연다 — 네 화면 모두 `{}` args로 열려도 오류 없이 그린다(시험 `reward_empty_args`·`mission_empty_args`). 코치는 단계 없이 숨김 = 누를 것 0 → `NOTHING_TO_PRESS` 줄 필요(근거: 퍼즐 화면이 띄우는 오버레이 — N-R05) | P4-U 등록 커밋에서 |
| Q-R1 | Queen | 안내 문(N-R06) (a)·(b)·(c) | 권장 (a) |

## 5. 못 한 것 · 미구현(보고서 미구현 표 후보)

- 상단 바 Regular 보상 미리보기 자리(N-R04) · 새 블록 카드의 보코 반복 그림·날아가기·"NEW" 리본(N-R07) · 코치 마크 손가락 끌기 경로 움직임(지금 = 정지 손 그림) · 레벨 업 연출(P6) ·
  "🎬 다시 보여 주기"(Could — U-UX-16) · 보상 화면 업적 토스트 생략 연결(P6 업적 카탈로그).
- 그림 확인: 화면이 잠겨 새 화면(보상·미션 패널·코치 마크·새 블록 카드)을 창으로 그려 보지 못했다 — **사람 확인 대기**(headless 배치 판정 108조합은 통과).
