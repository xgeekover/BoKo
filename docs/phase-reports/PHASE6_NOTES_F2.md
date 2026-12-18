# Phase 6 메모 — P6-F2 단계 6 (진행 · 저장 · 소리 · 읽어 주기 · 문장 — Core 0.3.1 PATCH 몫) (작업자 메모, 정본 아님)

- 기준 커밋 `bc279ea`(조상 확인 OK) · 브랜치 = 이 작업자 worktree 브랜치 · push 안 함.
- 브리프 = `PHASE6_STEP6_BRIEF.md` 1절 · 3절 1~9 · 6절. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2~3절. 지적 원문 = `PHASE6_REVIEW.md` RA-01 · 02 · 03 · 06 · 07 · RB-07 · 08 · 결함 `BUG-0070`.
- 사용자 지시로 **`docs/quality/defects/**`는 고치지 않았다** — 결함별 상태 · 회귀 시험은 아래 2절 표(I1이 결함 파일 · INDEX에 옮김).
- 화면 잠김(`CGSSessionScreenIsLocked = Yes`) → headless만. 창 · 실기기 확인은 7절 대기 목록.

## 1. 진행 · 반영표

| 브리프 §3 | 결함 | 한 일 | 상태 |
|---|---|---|---|
| 1 | BUG-0081 (RA-01) | 선택 필드 `progress.worlds.<id>.hub_collectibles_bonus`(bool, 없으면 false). 줍기: 지금 목록을 다 모았고 표시가 true가 아니면 보너스 + 표시. 불러온 직후(`evaluate_achievements_after_load` 안 — App.boot가 이미 부름): 등록 월드 중 "다 모았는데 표시 없음"이면 한 번 보충 + 저장 1회 + 알림(world · wallet). 모듈이 방울을 더해도 다시 안 줌 · 뺀 방울 때문에 못 받는 일 없음 | 수정됨 |
| 2 | BUG-0082 (RA-02) | 시험만: RW 새 함수(문턱을 넘는 그 성공의 grant에 count-N 업적 · 둘 이상) · W1 `outside` = 정확히 `{core.ach_first_run}` · W1 · W2~W4 · SCN-06 `outside` 종류 = 실행 시작 · 바람방울 길만(`full_game_support.gd OUTSIDE_GRANT_TYPES`) · SCN-06 업적마다 자리 고정(스테이지 길 = 배지 1 · 토스트 0, 실행 시작 · 바람방울 길 = 배지 0) | 수정됨 |
| 3 | BUG-0083 (RA-03) | 어댑터 `GodotSpeechAdapter.speech_text()`(순수 함수): 엔티티 한 번 풀기 → 태그 꼴 지움 → 제어 · 양방향 제어 지움(줄바꿈은 남김) → 빈칸 겹침 · 상한 2,000자 → Windows · Linux(BSD)는 남은 `& < >`를 XML 글자로. 검증기: 글 안 태그 꼴 · 제어 문자 = **기존 코드 `LOC_BAD_VALUE`**(외부 오류 / builtin 경고 — 새 코드 없음, M6 157 그대로) | 수정됨(실기기 대기) |
| 4 | BUG-0085 (RA-06) | `SaveData.from_dict`: 선택 키(월드 `module_version_seen` · `hub_collectibles` · `hub_collectibles_bonus` · 스테이지 `coins_collected` · `process_stamps` · `stats.<키>` 전부)는 그 키만 버리거나 고쳐 읽고 경고 `save_optional_repaired`(SaveManager WARN에 field) — 저장 전체는 받음. int 상한을 넘는 정수 stat은 상한으로. `ProgressionService._add_stat`(play_time 포함 모든 누적) = 상한에서 멈춤 | 수정됨 |
| 5 | BUG-0086 (RA-07) | `record_run_started`: 새 업적이 열렸으면 알림 **전에** `save_now(&"achievement")`(실패면 예전처럼 mark_dirty — 메모리에 둠) | 수정됨 |
| 6 | BUG-0070 | `AudioManager._advance_cues`: 대기열 항목의 보드가 해제됐으면 캐스트 전에 버림. IT-SL-07 2 s 기다림(`CUE_SETTLE_MS`) 뺌 | 수정됨 |
| 7 | BUG-0080 (RB-07) | 이름을 조건에 맞춤(조건 스키마 그대로): first_clear 「첫 스테이지 성공」/"First Stage Cleared" · block_logic 「그리고 탐정」/"And Detective" · three_stars_20 「별 세 개 달인」/"Three-Star Champ" | 수정됨 |
| 8 | (RB-08 · 문장) | help = desc이던 블록 20개(ko · en 함께)에 「더 알아보기」 한 줄(반말). `repeat_times`는 F1 시험 때문에 I1 요청(문장은 5절). 과정 도장 3종 ko 반말 | 반영(repeat_times 요청) |
| 9 | RA-08 | 결함 아님(D-119) — 바꾸지 않음 | — |

### 1.1 이름을 조건에 맞춘 근거(BUG-0080)

- 「첫 미션 성공」: 조건 `stages_completed_total 1`. W1 m01은 s01 · s02 두 스테이지라 s01만 끝내도 뜬다 → 받는 순간 "미션"이 아직 안 끝났다. 조건을 미션으로 바꾸면 W1 첫 보상 화면 배지(GAME_DESIGN §11 2:40 장면 "보코가 움직였다!·첫 …")가 한 스테이지 늦어지고 조건 종류도 새로 필요(스키마 변경) → **이름을 조건에 맞춤**(「첫 스테이지 성공」 — 설명 "처음으로 스테이지를 해냈어!"와도 같음).
- 「그리고·또는 탐정」: 조건 `first_success_with_block logic_and` 하나(조건 꼴이 블록 하나만 받음). 「또는」 블록으로 해내도 안 뜬다 → **이름을 조건에 맞춤**(「그리고 탐정」 — 설명 "그리고 블록으로 처음 해냈어!"와 같음).
- 「효율 장인」: 8~12세에게 어른 업무 말(R-β 7절) → 「별 세 개 달인」(설명 "별 3개를 20번 받았어!"와 같은 낱말).

## 2. 결함별 상태 · 회귀 시험 (I1이 결함 파일 · INDEX에 옮길 것)

| 결함 | 상태(제안) | 회귀 시험(`## @test-id`) | 보조 시험(표지 없음) |
|---|---|---|---|
| BUG-0070 | 수정됨 | `tests/unit/presentation/audio/test_audio_cue_freed_board.gd::test_queued_board_cues_are_dropped_quietly_when_the_board_is_freed` | IT-SL-07 2 s 기다림 없이 통과 |
| BUG-0080 | 수정됨 | `tests/integration/progression/test_core_achievements.gd::test_achievement_names_match_their_conditions` | — |
| BUG-0081 | 수정됨 | `tests/integration/progression/test_bell_bonus_once.gd::test_world_bell_bonus_is_paid_once_per_world` | R-5 0.2.2 왕복(4절) |
| BUG-0082 | 수정됨 | `tests/integration/progression/test_core_achievements.gd::test_count_achievements_arrive_with_the_stage_success_that_meets_them` | SCN-04 · SCN-07 · SCN-06 자리 검사(3절 M1 · M2) |
| BUG-0083 | 수정됨(실기기 대기) | `tests/unit/infrastructure/platform/test_godot_speech_adapter.gd::test_speech_text_strips_display_forms_before_the_engine` | `tests/module/test_locale_text_markup.gd` · `tests/unit/domain/localization/test_loc_key.gd::test_markup_and_control_char_markers` |
| BUG-0085 | 수정됨 | `tests/unit/domain/save/test_save_data.gd::test_broken_optional_key_drops_only_that_key` | `test_save_manager.gd::test_broken_optional_key_still_loads_and_writes` · `tests/integration/progression/test_play_time_limit.gd` |
| BUG-0086 | 수정됨 | `tests/integration/progression/test_run_start_badge_after_kill.gd::test_run_start_badge_is_saved_before_its_toast` | 같은 파일 `…_kept_for_the_next_save_when_the_write_fails` |

## 3. 변이 표 (모두 되돌림 · 커밋 안 함)

- 방법: 같은 커밋의 따로 둔 worktree(`build/scratch/F2/mut` — git 무시 폴더 · 따로 import)에서 변이 하나씩 넣고(`mut_apply.py`) 그 시험만 돌린 뒤 `git checkout -- <파일>`로 되돌림(`mut_run.sh`). 변이마다 되돌린 뒤 `git status` 깨끗(작업 트리에 변이 커밋 없음). 끝나고 worktree 지움.

| 변이 | 넣은 곳 · 내용 | 돌린 시험 | 결과 |
|---|---|---|---|
| M0081a | `progression_service.gd _settle_bell_bonus` 표시 검사 뺌(`if not done:`만) — 다 모았으면 매번 지급 | `test_bell_bonus_once.gd` | **잡힘** 1 case · 2 failures(BUG-0081 시험) |
| M0081b | `evaluate_achievements_after_load` 불러온 직후 보충 끔(`bonus_worlds = []`) | 같음 | **잡힘** 1 errors · 8 failures |
| M0085 | `save_data.gd _read_world` `hub_collectibles`를 옛 엄격 읽기(`r.string_list`)로 | `test_save_data.gd` | **잡힘** `test_broken_optional_key_drops_only_that_key` 3 failures |
| M0085b | `_add_stat` 상한 뺌(옛 식) | `test_play_time_limit.gd` | **잡힘** 3 failures |
| M0086 | `record_run_started` 바로 쓰기 뺌(옛 `mark_dirty`만) | `test_run_start_badge_after_kill.gd` | **잡힘** 2 cases 모두 · 1 errors · 6 failures |
| M0083 | `speech_text()`가 받은 글 그대로 돌려줌 | `test_godot_speech_adapter.gd` | **잡힘** BUG-0083 시험 13 failures |
| M0083b | `json_catalog_loader.gd` 태그 꼴 · 제어 문자 경고 끔 | `tests/module/test_locale_text_markup.gd` · `test_loc_key.gd` | **잡힘** 모듈 시험 15 failures(LocKey 시험은 그 함수 직접 — 통과가 맞음) |
| M0070 | `audio_manager.gd _advance_cues` `is_instance_valid` 막이 뺌 | `test_audio_cue_freed_board.gd` | **잡힘** 2 errors(해제된 객체 캐스트 SCRIPT ERROR) |
| M0080 | ko `core.ach.block_logic.name` = 「그리고·또는 탐정」(옛 이름) | `test_core_achievements.gd` | **잡힘** `test_achievement_names_match_their_conditions` 1 failure |
| **M1**(R-α) | `reward_calculator.gd` 규칙 6 — 조건을 만족해도 `count ≥ 2`면 `continue`(스테이지 grant에 안 넣음 → 다음 평가 토스트로 밀림) | `test_core_achievements.gd` · SCN-04 · SCN-07 · SCN-06 | **잡힘** 7 cases · 24 failures — BUG-0082 시험 · SCN-04(`outside` = first_run · stages_10 · no_hint_10) · SCN-07(섬마다 stars_60 · three_stars_20 · gems_10 · stages_30 · no_hint_10가 밖으로) · SCN-06(밖 업적 + "not on the reward screen … (badge 0 · toast 1)") 모두 실패. 옛 RW-T19(`test_achievement_awarded_once_and_notified`)는 그대로 통과 — R-α 지적대로 혼자서는 못 잡음 |
| **M2**(R-α) | M1과 같되 `2 ≤ count < 40`만 | 같음 | **잡힘** 7 cases · 18 failures — BUG-0082 시험 · SCN-04 · SCN-07 · SCN-06("not on the reward screen" 5건) 모두 실패 |

## 4. 저장 왕복 증거(R-5 · `boko.save` v1 그대로)

- 방법: `git worktree add build/scratch/F2/old core-v0.2.2`(d20efe9) → 그 폴더 pre_import PASS · `--import` rc 0(따로 둔 Godot 홈). 스크립트 두 개(`build/scratch/F2/rt_new.gd` 새 Core · `build/scratch/F2/old/rt_old.gd` 0.2.2 — 둘 다 `SaveManager` + `FileSaveStorage`를 같은 임시 폴더에)로 새 → 옛 → 새 순서.
- ① 새 Core(0.3.0 + 이 고침)가 씀: `adventure_island` 방울 8개 + `hub_collectibles_bonus: true` · `robo_factory` 방울 1개(표시 없음) · stats · coins 100 → `RT_NEW save_now=0`.
- ② Core 0.2.2가 읽고(`RT_OLD core=0.2.2 status=loaded read_only=false coins=100`) coins +7 하고 씀(`RT_OLD save_now=0`).
- ③ 파일 비교(① 뒤 ↔ ② 뒤, 모든 잎 경로): `only_new [] · only_old [] · changed ['core_version', 'updated_at', 'wallet.coins']` — **0.2.2가 `hub_collectibles_bonus`를 지우지 않았다**(`rt_after_old … bonus True bells 8`).
- ④ 새 Core가 다시 읽음: `RT_NEW read coins=107 bonus=true bells=8 robo_bonus=absent stats={"hub_collectibles_total":9,"play_time_sec":3600}`.
- 새 Core가 표시 없는 옛 저장을 읽는 쪽 = `test_bell_bonus_once.gd`(옛 0.3.0 저장 꼴 — 표시 없음 → 한 번 보충) · `test_save_data.gd` 왕복.
- 뒤처리: `git worktree remove --force build/scratch/F2/old`(10절).

## 5. 요청 (내 소유 밖)

| 받는 쪽 | 무엇 · 왜 · 제안 |
|---|---|
| **ID2** DATA_MODEL §12.3 | 월드 기록 필드 목록에 `(선택, P6 0.3.1) hub_collectibles_bonus`(bool — 그 월드 바람방울 보너스를 줬는가, 없으면 false) · "P6 새 선택 필드 — 쓰는 규칙" 표에 한 줄: 쓰는 곳 = `ProgressionService.pick_collectible`(다 모은 줍기) · `evaluate_achievements_after_load`(불러온 직후 "다 모았는데 표시 없음" 보충) · 저장 = 줍기 쓰기와 같은 쓰기 / 보충은 `save_now` 1회. §8.2.2 · §11.1 규칙 12 "월드마다 한 번" 옆에 "= 이 표시". R-5 견본 문장에 이 키도(0.2.2가 지우지 않음 — 4절) |
| **ID2** DATA_MODEL §12.3 "불러올 때의 관대한 읽기" | 선택 키(월드 `module_version_seen` · `hub_collectibles` · `hub_collectibles_bonus` · 스테이지 `coins_collected` · `process_stamps` · `stats.<키>`)가 틀리면 **그 키만** 버리거나 고쳐 읽고 경고 `save_optional_repaired`(목록 = 맞지 않는 원소 · 중복을 뺌, stat = int 상한 넘는 정수는 상한으로, 그 밖 꼴은 버림). 누적 통계(`_add_stat` — play_time_sec 등)는 int 상한(2^31−1)에서 멈춤. 필수 필드 · 옛 규칙은 그대로 `save_invalid` |
| **ID2** TEST_PLAN SD-T08 행 | 기대 "`1.5`는 오류"에 "단 `stats.<키>`는 선택 키 — 그 키만 버리고 경고(BUG-0085)" 덧붙임. 시험 `test_integers_from_json_floats`의 `stats.runs_total = 0.5` 사례를 "버림 + 경고 1(field = stats.runs_total)"로 바꿨다(값을 정수로 받지 않는다는 판별은 그대로) |
| **ID2** MODULE_SYSTEM §3.4 머리 · §3.8 G9 · DATA_MODEL §3.3 | 로캘 값 규칙 한 줄: 글 안 **태그 꼴**(`<` + (`/` `!` `?` 하나) + 영문자 · `<!-` 로 시작해 다음 `<` 전에 `>`로 닫힘) · **제어 문자**(U+0000–U+001F — 줄바꿈 포함 · U+007F–U+009F) · **양방향 제어**(U+202A–U+202E · U+2066–U+2069) = `LOC_BAD_VALUE`(B — **builtin 경고 / external 오류**, "심각도가 조건에 따라 갈리는 코드" 목록에 더함). 새 코드 없음 → §3.4 표 수 · M6 `checks ≥ 157` 그대로. 홑 글자 「<」 「>」 「&」는 허용(출시 글 「작다(<)」 · 「크기 > 4」 · "Tour & Treasure") |
| **ID2** ARCHITECTURE §5.8.1(SP) | 어댑터 규칙 SP-6(제안): 넘기기 전 `speech_text()` — 엔티티 한 번 풀기 · 태그 꼴 지움 · 제어/양방향 제어 지움(줄바꿈 = 쉼으로 남김) · 2,000자 상한 · Windows · Linux(BSD)는 남은 `& < >`를 `&amp; &lt; &gt;`로(엔진 문서 "SSML일 수 있다"), macOS는 평문 |
| **ID2** ARCHITECTURE §5.14.10 PS-5 | 실행 시작에서 새 업적이 열리면 `mark_dirty` 대신 **`save_now(&"achievement")` 뒤 알림**(실패면 mark_dirty — 메모리에 둠). 새 업적이 없으면 예전처럼 mark_dirty |
| **ID2** GAME_DESIGN §7.7 표 · §11 2:40 장면 | 업적 이름 3개: `core.ach_first_clear` 「첫 스테이지 성공 / First Stage Cleared」 · `core.ach_block_logic` 「그리고 탐정 / And Detective」 · `core.ach_three_stars_20` 「별 세 개 달인 / Three-Star Champ」(1.1절 근거). §11 2:40 "첫 미션 성공" → "첫 스테이지 성공" |
| **ID2** GAME_DESIGN §7.2 ④ · WF-13 | 과정 도장 3종 ko = 「한 단계씩 따라가 봤어」 · 「고쳐서 성공했어」 · 「힌트로 실마리를 찾았어」(D-119 — 로캘 반영함) |
| **ID2** CODING_ENGINE §1.5 | "help = 전문" → help가 desc와 같던 블록은 help = **「더 알아보기」 한 줄(반말)** — 같은 문장을 두 번 보이지 않게(BUG-0068). 나머지 9개(function_call · function_define · interact · jump · repeat_forever · repeat_until · sense_blocked · sense_goal · sense_item)는 지금 그대로(desc + 더 · 해요체) — 8절 Q-F2-2 |
| **I1** 결함 파일 · INDEX | 2절 표대로 BUG-0070 · 0080 · 0081 · 0082 · 0083 · 0085 · 0086 = `수정됨` + 회귀 시험 이름(BUG-0083은 "실기기 확인 대기" 줄 함께) |
| **I1** `localization/{ko,en}/blocks.json` `core.block.repeat_times.help` + F1 시험 `tests/integration/ui/test_learning_guide.gd` | 문장: ko 「같은 블록을 여러 번 놓지 않아도 돼. 블록 수가 줄어서 별을 받기 쉬워.」 · en "No need to place the same blocks again and again. Fewer blocks make stars easier to earn." 이 줄을 넣으면 그 시험 268줄(`BlockHelp` 없음 단언) · 280~302줄(`repeat_times` = help 같음 예시)이 깨진다 → 같은 병합에서 "같음" 예시를 다른 방법(예: 시험 안에서 번역 하나를 같게 등록)으로 바꾸고, 내 시험 `tests/unit/domain/localization/test_kid_text_tone.gd`의 `PENDING_SAME`을 비운다 |
| **I1** Core 0.3.1 CHANGELOG | 9절 목록(파일 · 사유) |

## 6. 정본과 다르게 한 곳 · 알려 둘 것 (N-F2)

- **N-F2-01 (BUG-0081 보충 = 옛 0.3.0 저장에 한 번 더)**: 브리프 §3-1 문장 그대로 "불러올 때 다 모았는데 표시 없음 → 한 번 보충"을 했다. 0.3.0으로 한 월드 방울을 이미 다 모은 저장은 그때 보너스를 받았는데 표시가 없으니 0.3.1 첫 부팅에 **30코인을 한 번 더** 받는다(0.3.0은 출시 전 · 아이에게 손해 없음 · 그 뒤로는 표시가 있어 다시 안 줌). 가려낼 기록이 저장에 없다 — 8절 Q-F2-1.
- **N-F2-02 (BUG-0083 검증 코드)**: 새 코드를 만들지 않고 기존 `LOC_BAD_VALUE`(E/W, B)를 썼다 — 새 코드는 문서 표 = 구현 표 시험(`tests/module/test_isolation_report.gd`)이 ID2 문서 고침 전까지 깨지고 M6 수도 바뀐다. 심각도 = 외부 오류 / builtin 경고(URL 규칙과 같은 꼴 — 검토 제안). B* 텍스트 검사(`text_checks`) 문 밖 — 언제나 돈다.
- **N-F2-03 (BUG-0083 SSML 이스케이프)**: Windows · Linux에서 `& < >`를 XML 글자로 바꾸는 것은 엔진 문서(SSML일 수 있다)에 맞춘 것. SSML을 안 쓰는 음성 엔진이면 "amp"처럼 읽힐 수 있다 — 실기기 확인(7절)에서 들어 보고 Linux만 평문으로 돌릴지 정한다.
- **N-F2-04 (BUG-0085 범위)**: 관대한 읽기는 **선택 키**만(위 목록). 닉네임 길이 · 장착 미보유 · 코인 음수 같은 필수/옛 규칙은 그대로 `save_invalid`(SD-T06 그대로). SD-T08의 `stats.runs_total 0.5` 사례 기대를 "오류"에서 "그 키 버림 + 경고"로 바꿨다(5절 ID2 요청).
- **N-F2-05 (BUG-0086 쓰기 수)**: 새 업적이 열리는 실행 시작(대개 게임 첫 실행 · 「한 단계」 5번째)에서 저장 쓰기가 1회 는다. 새 업적이 없는 실행 시작은 예전처럼 mark_dirty.
- **N-F2-06 (BUG-0082 W2~W4)**: SCN-07은 섬마다 시작 저장에 앞 섬 진행을 채워 두므로, 그 섬 첫 실행에 풀리는 업적이 있으면 `outside` 종류 규칙에 걸릴 수 있다 — 실행 결과 걸리지 않음(10절 gd_scn).
- **N-F2-07 (소유 밖 새 파일 · 손댄 파일)**: `tests/unit/presentation/audio/test_audio_cue_freed_board.gd`(새 — 소유 표에 없는 폴더, 내 `presentation/audio`의 시험) · `tests/unit/infrastructure/platform/test_godot_speech_adapter.gd`(함수 하나 더함 — 소유 표에 없는 폴더, 내 어댑터의 시험). 다른 작업자 파일은 고치지 않았다.
- **N-F2-08 (help 문장 꼴)**: 새 help = 더 배울 것 **한 줄만**(desc를 다시 쓰지 않음 — BUG-0068 "같은 줄 두 번" 반복 방지). 배움 노트 상세는 desc(해요체) 아래 「더 알아보기」(반말)로 보인다.

## 7. 창/실기기 확인 대기

| 무엇 | 어디서 | 한 줄 |
|---|---|---|
| BUG-0083 읽어 주기가 `&` · `<` · `>` 글을 바르게 읽는가(SSML 이스케이프 · 태그 지움) | Windows 실기기(SAPI) · Linux(speech-dispatcher) · macOS | 설정 「소리 내어 읽기」 켬 → 미션 m05 패널(en "Island Tour & Treasure Quest") 🔊 · 배움 노트 「작다(<)」 🔊 · W4 s09 힌트 2(「크기 > 4」) 🔊 — 글자 그대로("and" · "less than" 등) 읽고 멈추거나 "amp"라 읽지 않는지 |
| BUG-0070 창 모드 IT-SL-07(2 s 기다림 없이) | 창 | `caffeinate -dimsu tools/ci/run_tests.sh --windowed --report-dir res://build/scratch/F2/w --add res://tests/integration/save/test_seven_items_persist.gd` (headless는 10절에서 통과) |

## 8. Queen 결정 요청

- **Q-F2-1** (N-F2-01): 옛 0.3.0 저장이 이미 받은 방울 보너스를 0.3.1 첫 부팅에 한 번 더 받는 것을 그대로 둘지(지금 = 브리프 문장대로 보충). 대안 = 0.3.0 저장(`core_version` 0.3.0)은 표시만 세우고 돈은 안 줌 — 그러면 "뺀 방울" 경우의 0.3.0 저장은 못 받는다.
- **Q-F2-2** (D-119 범위): 블록 desc(해요체 — CODING_ENGINE §1.3 원문)와 나머지 9개 help(해요체)는 그대로 뒀다. 배움 노트 상세가 한 화면에 해요체 desc + 반말 「더 알아보기」로 섞인다 — 블록 desc · help도 반말로 통일할지(그러면 CODING_ENGINE §1.3 · §1.5 원문을 ID2가 고침).

## 9. 태그 뒤 Core 변경 (`core-v0.3.0` 뒤 — 0.3.1 PATCH 몫)

| 파일 | 사유 |
|---|---|
| `core/domain/save/save_data.gd` | BUG-0085 선택 키 관대한 읽기(경고 `save_optional_repaired`) · BUG-0081 `hub_collectibles_bonus` 읽기 · 스키마 경로 목록 |
| `core/application/save/save_manager.gd` | BUG-0085 "save loaded with a dropped entry" WARN에 field 더함 |
| `core/application/progression/progression_service.gd` | BUG-0081 보너스 한 번 · 불러온 직후 보충 · BUG-0086 실행 시작 업적 바로 저장 · BUG-0085 누적 통계 상한 |
| `core/infrastructure/platform/godot_speech_adapter.gd` | BUG-0083 넘길 글 다듬기(`speech_text` · `uses_markup`) |
| `core/domain/localization/loc_key.gd` | BUG-0083 `has_markup` · `has_control_char` |
| `core/application/localization/json_catalog_loader.gd` | BUG-0083 글 안 태그 꼴 · 제어 문자 = `LOC_BAD_VALUE` 경고 |
| `core/application/module/module_validator.gd` | BUG-0083 그 경고를 외부 오류 / builtin 경고로 |
| `presentation/audio/audio_manager.gd` | BUG-0070 해제된 보드 소리 버림 |
| `localization/{ko,en}/achievements.json` | BUG-0080 업적 이름 3개 · note |
| `localization/{ko,en}/blocks.json` | 브리프 §3-8 help 20개 · note |
| `localization/ko/guide.json` | RB-08(D-119) 과정 도장 반말 · note |

## 10. 돌린 명령과 결과

(셸 = zsh · Godot 홈 = `BOKO_GODOT_HOME=$PWD/build/scratch/F2/home` · 시험 = `tools/ci/run_tests.sh --timeout N --report-dir res://build/scratch/F2/<x> --add …`)

| 명령 | 결과 |
|---|---|
| `ioreg -n Root -d1 \| grep CGSSessionScreenIsLocked` | `Yes` → headless만 |
| `git merge-base --is-ancestor bc279ea HEAD` | 0(조상) |
| `python3 tools/ci/pre_import_check.py` | `PASS violations=0` |
| `tools/ci/g --headless --path . --import`(새 `.uid` 만들기 · 세 번) | rc 0 |
| `tools/ci/check_scripts.gd`(headless) | rc 0 · `CHECK files=724 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=826` |
| 대상 묶음 gd1(저장 데이터 · 저장 관리자 · LocKey · 읽어 주기 어댑터 · 로캘 태그 꼴(모듈) · 오디오 해제 보드 · 방울 보너스 · 실행 시작 배지 · 플레이 시간 상한 · Core 업적 · 바람방울 · JSON 카탈로그 로더 — 12 묶음) | 63 cases · 실패 1(로캘 태그 꼴 — 패처가 U+0007을 날로 써서 JSON 오류 → 시험을 `text_replace`로 고침) → gd2 재실행 1 case 0 failures |
| 문장 묶음 gd3(`test_kid_text_tone` · `test_text_limits` · `test_core_progression_catalog` · `test_learning_guide`(F1 — 읽기만) · `test_spine_blocks` · `test_puzzle_translation_keys`) | 26 cases · 0 errors · 0 failures |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/F2/r1.log 2>&1; echo $?` | 0 · `R1 ALL PASS`(checks 192 · findings 0 · known-excluded 1) |
| `python3 docs/_shared/review/r2/run_all.py` | 0 · `out/req_coverage.json` · `out/text_length.json` 다시 씀 → `git checkout --`로 되돌림(커밋 안 함) |
| `python3 tools/ci/extract_planned_tests.py` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| `tools/ci/check_brand.sh` | `BRAND_CHECK RESULT: PASS hits=0` |
| 더한 줄 개인 경로 검사(`git diff bc279ea` 의 `+` 줄에서 홈 · 볼륨 · 임시 폴더 절대 경로 접두와 사용자 이름을 grep) | 0줄 |
| R-5 왕복(4절) · `git worktree remove --force build/scratch/F2/old` | 위 4절 줄 그대로 · 지움 |
| 긴 묶음 gd_scn(SCN-04 W1 · SCN-07 W2~W4 · SCN-06 전체 · IT-SL-07(2 s 기다림 없음) · `test_audio_p6` · `test_p6_i0_wiring` · `test_stage_mission_flow` · `test_save_load_flow` · `test_achievement_toast_queue` · `test_reward_calculator`) | rc 0 · **69 cases · 0 errors · 0 failures** · SCRIPT ERROR 0 (W1 1분 58초 · W2~W4 9분 17초 · SCN-06 6분 51초 · IT-SL-07 21초) |
| 변이 11개(3절) — `build/scratch/F2/mut/mut_run.sh` · 끝나고 `git worktree remove --force build/scratch/F2/mut` | 11개 모두 잡힘(3절 표) · 변이마다 되돌린 뒤 그 worktree `git status` 깨끗 |
| `git worktree remove --force build/scratch/F2/mut` · `git worktree list` | `build/scratch/F2` 아래 임시 worktree 0 |

### 10.1 최종 CI (브리프 §6 — 깨끗한 트리 · 마지막 코드 커밋 뒤)

- 명령: `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`(커밋 `6ba91ab` · `G1 pass dirty=False`).
- run_id = `20261213T191321Z-6ba91ab-hjnw` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2` · **testcases 1860 · failed 0**(V6 xml=1860 · V11 orphans=0 · V12 C6=0 · C6 gdunit 46분 27초).
- 실패 = **PR1 `PR:not_run`** · **R3 `not_executed=9 failed=0`**(창 모드 — 화면 잠김) 둘뿐(브리프 §6이 허용한 둘).
- 나머지 PASS: R1 `required=663 missing=0` · CU1 `merges=8 pass=8 fail=0` · M3 · M6 `checks=157`(경고 1 = space_adventure s01 `STAGE_PALETTE_INCONSISTENT` — 팔레트 규칙이라 이 변경과 무관(모듈 · 팔레트 검사 안 건드림), 내 `LOC_BAD_VALUE`는 출시 모듈에서 0건) · S1 `stages_solved 44` · L1 `files=827` · T1(BRAND · I18N · SCENE_PERF · ASSET) · R2 · R4 `planned_total=664` · R5 · V1~V12 · PI · G1.

