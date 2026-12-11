# Phase 5 단계 1b — P5-E2 힌트 2·3단계 표시 · 함께 풀기 메모 (작업자 메모, 정본 아님)

- 작업자: P5-E2 · 기준 커밋 `2449769`(조상 확인 — `git merge-base --is-ancestor 2449769 HEAD` = 참) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE5_STEP1_BRIEF.md` 1절·2.6절(E2 줄) · 공통 규칙 `PHASE4_STEP2_BRIEF.md` 2·3절 · BRIEF D-093·D-095·D-096(Q-S5 · Q-S12) · UI_UX_SPEC 6.10절(P5-S 보충분) · DATA_MODEL 7.8절(Hint · SolveTogether) · ARCHITECTURE 7.2절 P5 블록 · `PHASE5_NOTES_S.md` 4절
- 계획 ID 0(시험은 모두 ID 없음 — 그려진 값 · 실제 결과 · 키보드 길 · 변이로 판별력)

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본·편집기·HUD·P3/P4 메모 읽기 · W1 힌트 데이터 조사 | 끝 | W1 12 스테이지 모두 2단계 `highlight_blocks` · 3단계 `reveal_solution_prefix`(1~5, 합 33)가 있는데 그려지지 않았다(D-095 Q-P5-4 확인) |
| 2 | 2단계 팔레트 빛남 · 3단계 유령 띠 · 편집기 API | 끝 | `04176e8` |
| 3 | 함께 풀기(권유 · 같이 풀기 · 혼자 할래 · 🤝 칩 · 다음 힌트 · 마지막 줄) · 힌트 카드 머리 · 키보드 · 문장 ko·en | 끝 | `04176e8` · `b8620fa` |
| 4 | 시험 3파일(17 testcase) + 변이 15(13 잡힘 · 2 설계상 생존) | 끝 | 4절 · 5절 |
| 5 | CI `--phase 4` · 보고 | 끝 | 6절 |

## 2. 만든 것 · 바꾼 것

- **2단계 팔레트 빛남** — `PaletteView.set_hint_glow(block_ids)`(ARCHITECTURE 7.2절 이름 그대로): 그 블록 타일의 `BlockView.Part.glow`(그리는 값) = brand.blue 3 px 테두리 + 안쪽 흰 2 px 줄(타일 사각형 안쪽 — 팔레트 스크롤이 자식을 잘라 바깥 테두리는 왼쪽이 잘린다), 1회 통통(위로 8 px · 0.3 s, 움직임 줄이기 = 테두리만), 첫 빛나는 타일(팔레트 순서)이 스크롤 밖이면 보이게 넘김(다음 틀 — 배치 뒤), 키보드 초점 그대로. 편집마다 팔레트를 다시 만들어도 빛은 다시 입힌다(넘기기·통통은 다시 안 함). 한도로 흐려진 타일에도 빛.
- **3단계 유령 블록 "따라 넣기" 띠** — 새 `presentation/editor/ghost_strip.gd`(GhostStrip): 프로그램 영역 머리줄·변수 띠 아래, 스크롤 내용(아이 블록) **밖** · 유령 = 그 블록의 **머리 한 줄**(제품 BlockView 머리를 그대로 만들고 몸통·꼬리는 버림 — 해답 파라미터 값이 칩 글로 보임, ◇는 빈칸) · 40 % 투명 · 점선 테두리 · 깊이마다 들여쓰기 · 차례 = 맨 앞 넣지 않은 유령 하나(brand.blue 점선 · 누를 수 있음), 나머지 더 흐림 · 넣은 유령 = ✓ + 흐림. 높이 = 유령 2줄까지(넘치면 띠 안에서 넘기고 차례를 보이게). 키보드 = 띠 하나가 Tab 정지점(Enter · Space = 차례 넣기).
  - 앞 n개 셈 = 정적 함수 prefix_of(main, n, registry): ProgramModel 앞순서와 같은 자식 차례(파라미터 식 이름 순 → 식 슬롯 → 문장 슬롯) · `counts_as_block`인 블록만(value_number는 세지 않고 그 값을 부모의 리터럴 파라미터로) · main만(함수 정의 본문 안 보임) · depth = 감싸는 블록 깊이.
  - `BlockEditor.show_ghosts(ghosts)` · `clear_ghosts()` · `ghost_strip()` · 신호 `ghost_placed(index)`(정본 이름 그대로). **누름 = 팔레트 탭 추가와 같은 길**: 그 블록의 팔레트 항목으로 기존 탭 추가 함수를 부르고(잠금 · 한도 · block_limits · 삽입 커서 자리 · 거절 말풍선 · 날아 들어가는 움직임이 한 글자도 다르지 않다) 파라미터만 해답 값으로 덮는다 — Insert 1회라 ↶ 한 번에 되돌림. 되돌리거나 빼서 그 블록이 프로그램에서 사라지면 그 유령이 다시 차례(편집기가 다시 만들 때마다 맞춤). 띠를 닫았다가 같은 목록으로 다시 열면 넣은 표시를 잇는다.
- **화면 루트(CodingEditorScreen)** — 💡로 연 단계의 보조 표시 = **지금 단계의 필드만**(Q-S12): 칸 별빛(예전 그대로) · `highlight_blocks`(팔레트에 있는 것만) → 빛남 · `reveal_solution_prefix`(3단계만, 화면도 ⌊par.blocks/2⌋로 한 번 더 자름) → 첫 성공 기준 해답 main 앞 n개 유령. 힌트 카드 ✕ · Esc = 빛남·유령도 지움. Tab 사슬 = 팔레트 → 띠 → 프로그램.
- **함께 풀기**(스테이지 `solve_together.npc_id`가 있을 때만 — R-8, module_id 문자열 0):
  - 실패 횟수 = **저장 시도 기록**(Q-S5): `progress.stages[id].attempts`(첫 성공 뒤 = 0). 평가 사슬이 같은 run_concluded 안에서 먼저 센다(세션이 컨트롤러에 먼저 연결 — 화면은 그 뒤) → 3 이상인 평가된 종료 실패 직후 권유(세션에 한 번). 해 보기(즉시 실행) 실패는 보지 않는다.
  - 권유 = 실패 패널 몸통 **맨 위 줄**(NPC 얼굴 = 몸 색 원 · 이름 글 · `core.ui.banner.together_offer`) + 단추 줄 맨 앞 「같이 풀기」·「혼자 할래」. 권유 중에는 💡 숨김 · 같은 실패 반복 줄과 겹치면 권유 줄 하나(카드를 겹쳐 띄우지 않음).
  - 「같이 풀기」 = 아직 안 본 가장 낮은 단계를 바로 연다 · 힌트 카드 머리 = 그 NPC(`HintCard` 머리의 안내 얼굴 → NPC 얼굴 + 이름) · 그 뒤 실패 패널 💡 글 = 「다음 힌트」(같은 동작) · 마지막 단계까지 봤으면 그 실패 패널에 `core.ui.banner.together_last` 줄 + ▶| 강조, 💡 없음.
  - 「혼자 할래」 · Esc · 답하지 않고 다시 실패 = 왼쪽 위(힌트 카드 자리 — 카드가 닫혀 있을 때) 🤝 칩 「같이 풀기」(💡 그림 + 모서리 NPC 얼굴) — 누르면 같이 풀기. 힌트는 **자동으로 열지 않는다**(여는 것은 아이의 누름뿐).
  - `BoardOverlay` 신호 `together_accepted()` · `together_declined()` + `show_together_offer(npc_name_key, body_color)` · `set_hint_presenter(npc_name_key, body_color)`(정본 이름 그대로).
- **문장**(`localization/{ko,en}/{puzzle,editor}.json` — `text_limits.json` 범주 안): `core.ui.banner.together_offer` "같이 풀어 볼까? 힌트를 하나씩 줄게." / "Let's solve it together! One hint at a time." · `core.ui.banner.together_last` "힌트는 여기까지야. 한 단계씩 같이 볼까?" / "That's all my hints. Shall we go step by step?" (한 줄 안내 30/64) · `core.ui.together.accept` "같이 풀기" / "Together" · `.decline` "혼자 할래" / "On my own" · `.next_hint` "다음 힌트" / "Next hint"(단추 6/14) · `core.editor.ghost.title` "따라 넣기" / "Follow along" · `.tip` "차례인 블록을 누르면 들어가." / "Tap the next block to add it." · `.unavailable` "지금은 이 블록을 넣을 수 없어." / "You can't add this block right now."(설명 30/64). 키 이름은 P5-S 제안 그대로(+ 편집기 셋).

## 3. 정본과 다르게 한 곳 · 정해 둔 것 (N-E2nn)

- **N-E201 🤝 칩 자리**: 6.10절 "💡 버튼 옆 작은 🤝 칩"을 제어 바 💡 옆이 아니라 **보드 오버레이 왼쪽 위(힌트 카드 자리 — 카드가 닫혀 있을 때)** 에 두었다. 제어 바는 좁아짐 단계·상태 칩 최소 폭으로 시험된 칸(UX-A03 · R-β)이라 칸 하나를 더하면 Compact에서 상태 칩이 밀린다. 칩 글 = 「같이 풀기」 + 💡 그림 + NPC 얼굴. 실패 패널이 위 가장자리여도 카메라 줄 아래라 겹치지 않는다(오버레이 layout_problems에 칩을 더했다). → Q-E2-1.
- **N-E202 지나친 권유 = 칩**: 6.10절은 거절 뒤 칩만 적었다 — 권유에 답하지 않고 다시 실패해도(다음 실패 패널은 새로 그려진다) 칩을 둔다(한 세션 한 번 권유 규칙과 "언제든 다시"를 함께 지키게).
- **N-E203 권유 중 💡 숨김**: 권유 줄의 「같이 풀기」가 같은 일(다음 단계 열기 + NPC 머리)이라 단추 넷 이상이 Compact에서 두 줄로 넘어가지 않게 숨겼다. 거절·지나친 뒤 실패부터 💡가 다시 보인다.
- **N-E204 "첫 번째 기준 해답"** = `expect.success`가 참인 첫 해답(없으면 맨 앞). DATA_MODEL 7.8절 글자는 "첫 번째 기준 해답"이지만 실패 예시 해답이 앞에 오면 틀린 앞부분을 보여 주게 된다. W1은 모두 첫 해답이 성공(`par`)이라 결과 같음. → Q-E2-2.
- **N-E205 함께 풀기 기준 수 3의 자리**: "3 = Core 상수"를 화면 루트 상수로 두었다(Core 쪽 파일은 내 소유 밖이고, 쓰는 곳이 화면 한 곳). 시도 수 읽기는 기존 `ProgressView.get_stage_attempts`·`is_stage_completed`만 — **Core 변경 0**(저장 쓰기는 이미 평가 사슬이 한다).
- **N-E206 유령 상한을 화면에서도**: 검증기(G7)가 ⌊par.blocks/2⌋를 보지만, 검증을 지나지 않는 길(시험 셸 · 개발 도구)에서도 정답 전체가 보이지 않게 화면이 한 번 더 자른다(REQ-PROG-018).
- **N-E207 유령 머리 모양**: 감싸는 블록도 머리 한 줄만(ㄷ자 몸통·꼬리 없이) — 안쪽 유령은 다음 줄에 들여써서 보인다. 그래서 띠가 블록 나무처럼 길어지지 않는다(유령 2줄 높이).
- **N-E208 💡 다시 누름**: 6.10절 "💡로 다시 열면 그 단계를 다시 보인다"는 기존 동작(💡 = 다음 단계 열기, 다 봤으면 마지막 단계 다시 — P3-V)을 바꾸지 않고, **보이는 단계의 보조 표시를 그때마다 다시 그린다**로 읽었다(카드 ✕ 뒤 💡 = 다음 단계 + 그 단계 표시).

## 4. 시험(ID 없음 — 새 파일 3)

| 파일 | testcase | 보는 것 |
|---|---|---|
| `tests/unit/presentation/editor_blocks/test_ghost_strip.gd` | 9 | prefix_of = 전위 · 블록 수 단위(실제 ProgramModel 블록 수와 같음) · 함수 본문 안 보임 · 유령 머리에 해답 값 **글** · 몸통 없음 · 들여쓰기 · 차례 투명도 · **실제 클릭**: 차례 아닌 유령 = 변화 없음 · 차례 = 커서 자리에 해답 값 · ✓ · ↶(실제 클릭) 1번 = 한 개만 빠지고 다시 차례 · 감싸는 유령 → 안쪽 유령이 몸통 안(탭과 같은 나무 모양) · 한도·잠금 거절 = 탭과 같은 말풍선 · Enter·Space · 빛남 = 그 타일만 · 스크롤 밖 → 보이게 · 초점 그대로 · 다시 만들어도 · 흐린 타일에도 |
| `tests/integration/ui/test_hint_aids_w1.gd` | 2 | **실제 W1 12 스테이지**: 💡·[더 큰 힌트] 실제 클릭 → 1단계 표시 없음 · 2단계 빛남 = 그 스테이지 `highlight_blocks`(12/12) · 3단계 빛남 지움 + 유령 = 해답 main 앞 n개(시험이 원본에서 따로 셈 — 33개) · 유령 실제 클릭 → main에 그 블록·값 · ↶ 1번 = 이전 · ✕ = 지움 / s12 3단계 Compact·Regular 배치 문제 0 · 보드 비가림(UX-A08 판정 몸통) · Tab 사슬 · 진짜 Tab·Enter·Shift+Tab·Esc |
| `tests/integration/ui/test_solve_together.gd` | 6 | 실제 평가 사슬 + 진짜 실패 실행: 실패 2 → 저장 flush → **셸 닫고 같은 저장소로 다시 부팅** → 실패 1 = 권유(이름 글 "루미" · 얼굴 색 · 문장 · 두 단추) · 힌트 자동 안 열림 / 같이 풀기 = 1단계 + NPC 머리 → 실패마다 「다음 힌트」 실제 클릭 → 2·3단계 → 마지막 줄 + ▶| 강조 · 아이 프로그램 그대로 · 유령 ≤ ⌊par/2⌋ / Tab 사슬 · Esc = 혼자 할래(일시정지 아님) · 칩 · 세션 한 번 · 칩 Enter / Tab → Enter / solve_together 없는 실제 W1 = 실패 4에도 0 / 첫 성공 뒤 = 0 |

- 입력 견본(함께 풀기): 실제 W1 모듈을 InMemoryModuleSource로 옮기고 s01에 `solve_together` 한 필드만 더함(ModuleFixturePatcher — 파일 복사 없음, `tests/fixtures` 손대지 않음). 출시 데이터에서 함께 풀기를 켜는 것은 W4 s12(P5-C4)뿐이라 W1 사본으로 본다.
- Mock: TestServices(InMemorySaveStorage · FakeClock · FakePlatform 등 셸 기본) · RecordingRig(W1 그리기 시험) · InMemoryModuleSource(위 사본). 평가 사슬 · 저장 · 편집 모델 · 화면은 실물.

## 5. 변이(판별력 — 변이 실행기 `build/scratch/p5e2/mut.py`, 커밋 안 함. 하나씩 넣고 해당 suite를 돌린 뒤 원본으로)

| 변이 | 잡은 시험(실패 testcase) |
|---|---|
| M1 함께 풀기 기준 3 → 2 | 함께 풀기 4(재시작 전 2번째 실패에 권유) |
| M2 실패 수 = 세션 안 같은 실패 연속(저장 시도 기록 아님) | 재시작 시험 1(재부팅 뒤 1번째 실패에 권유 없음) |
| M3 「같이 풀기」가 힌트를 열지 않음 | 함께 풀기 3 |
| M4 유령 누름이 해답 값을 버림(팔레트 기본값) | 편집기 2 · W1 1(12 스테이지 중 값이 1이 아닌 곳) — 처음 꼴은 안 쓰는 변수 경고로 스크립트가 안 읽혀 행동 변이가 아니어서 바꿔 다시 돌림 |
| M5 3단계에서 2단계 빛남을 남김 | W1 1 |
| M6 띠의 차례 검사만 뺌 · M6c 띠·편집기 차례 검사 둘 다 뺌 | **살아남음** — 차례 지킴이 세 겹(잠긴 유령은 마우스 통과 · 칸 상태 검사 · 번호 검사)이라 하나·둘만 빼면 행동이 같다(설계) |
| M6d 세 겹을 모두 뺌 | 편집기 1(차례 아닌 유령 클릭이 블록을 넣음) |
| M7 되돌린 뒤 유령 상태를 다시 맞추지 않음 | 편집기 1 · W1 1 |
| M8 Esc가 권유를 닫지 않음(일시정지로 감) | 함께 풀기 1 |
| M9 힌트 카드 머리를 NPC로 안 바꿈 | 함께 풀기 3 |
| M10 띠가 Tab 사슬에 없음 | W1 1 |
| M11 빛남이 스크롤 밖 타일을 보이게 넘기지 않음 | 편집기 1 |
| M12 팔레트를 다시 만들면 빛남이 사라짐 | 편집기 1 |
| M13 힌트 카드를 닫아도 띠·빛남이 남음 | W1 1 |

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(새 class_name GhostStrip 등록 · `.uid` 생성. 내보내기 프리셋 ERROR 6줄은 기준 커밋에서도 나는 것) |
| `godot --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=595 errors=0`(정적 타입 경고 = 오류 기준) |
| `tools/ci/run_tests.sh --add …/test_ghost_strip.gd` | 9 testcase · 0 errors · 0 failures(첫 실행 실패 4 = 시험 쪽 — after_test 빈 열기 · next_node_seq 비교 · 첫 빛나는 타일 가정 — 고친 뒤 통과) |
| `tools/ci/run_tests.sh --add …/test_hint_aids_w1.gd` | 2 testcase · 0 failures · 출력 `P5E2_W1_HINT_AIDS stages=12 glow=12 ghosts=33` |
| `tools/ci/run_tests.sh --add …/test_solve_together.gd --add …/test_puzzle_translation_keys.gd` | 9 testcase · 0 failures(UX-A07 — 새 문장 키 8개가 범주 상한·문장 규칙 안) |
| 변이 실행기(5절) | 15 변이 — 13 잡힘 · 2 살아남음(설계상 겹친 지킴, 5절) |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 종료 0 · 0(`checks=192 findings=0 ALL PASS`, R2 출력 파일 변화 없음) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p5e2/planned.json` | `PLANNED_TESTS RESULT: PASS total=657 r4=pass`(계획 ID 수 불변) |
| **`tools/ci/run_ci.sh --phase 4`**(커밋 `f47d4a1`, 깨끗한 트리) | run **`20261211T151436Z-f47d4a1-le70`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 ID 9, 예상). C6 `1494 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(1,248 s) · V1~V12 PASS(V6 `xml=1494 static=1494` · V11 orphans 0 · V12 `C6=0`) · R1 `required=645 missing=0` · R2 · R4 `planned_total=657` · R5 · M1~M7 · S1 PASS(`checks=157 stages_solved=12`) · L1 `violations=0 files=682` · T1 · PI · G1 `dirty=False` |
| 더한 줄의 `/Users/`·`/Volumes/`·`/private/` | 커밋마다 0 |

- 기존 P3·P4 힌트·편집기 시험은 고치지 않았다(판정 뜻 그대로 — 위 CI의 기존 testcase 전부 통과). 실패 패널·힌트 카드의 예전 보이기 규칙은 함께 풀기 줄이 없을 때 글자 하나 다르지 않게 두었다(같은 실패 반복 줄 · 💡·▶| 보임 조건).

## 7. 변경 요청 · 다음 작업자에게

- **정본 기록 요청(ARCHITECTURE 7.2절 P5 블록 — 문서 동기화 작업자/Queen)**: 정본 이름은 바꾸지 않았다. 더한 공개 보조 이름(시험·코치 마크·화면 연결용): PaletteView `hint_glow_ids` · `glowing_tiles` · `reduce_motion` · BlockEditor `ghosts` · `ghost_turn` · `ghost_node_id` · GhostStrip(새 클래스 — `build` · `set_done` · `turn` · `slot` · `slot_count` · `slot_state` · `press` · 정적 `prefix_of` · `ghost_head` · `literal_params`, 신호 `ghost_pressed`) · BoardOverlay `set_together_active` · `show_together_last` · `show_together_chip` · `decline_together` · `is_together_offer_shown` · `is_together_chip_on` · `reset_together` · 변수 `together_chip` · FailurePanel 신호 `together_accepted`·`together_declined` + `show_together` · `set_together_active` · `get_together_state` · 단추 `accept_button`·`decline_button` · HintCard `set_presenter` · `presenter_key` · 안쪽 클래스 NpcBadge · 정적 `body_color_of` · CodingEditorScreen `hint_ghosts` · `together_failures` · `together_state`. BlockView.Part 변수 `glow`.
- **P5-C4에게**(W4 s12 `solve_together`): NPC는 그 모듈 `npcs[]`의 항목 — 얼굴 색 = `appearance.body_color`(없으면 크림), 이름 = `name_key`(module_name 범주 8/18자 — 권유 줄에 함께 보인다). 함께 풀기는 힌트 3단계를 차례로 여는 것뿐이라 **세 단계 문장이 모두 있어야** 한다(1단계만 있으면 「같이 풀기」 = 1단계 하나).
- **P5-P에게**: 안개 스테이지에서도 힌트 칸 별빛 · 실패 표시는 안개 위(6.16절) — 이 작업은 칸 표시(`overlay_marks.gd`)를 건드리지 않았다.

## 8. Queen 결정 요청

- **Q-E2-1**(N-E201) 🤝 칩 자리 = 보드 오버레이 왼쪽 위(힌트 카드 자리) 수용 여부 — 아니면 제어 바 💡 옆(제어 바 배치 시험 손봄 필요).
- **Q-E2-2**(N-E204) "첫 번째 기준 해답" = 첫 **성공** 해답으로 DATA_MODEL 7.8절 한 줄 보충.
