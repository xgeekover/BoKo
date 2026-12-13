# Phase 6 메모 — P6-I0 단계 1.5 통합 · 미리 합치기 · 대리 점검 · Core 0.3.0 (작업자 메모, 정본 아님)

> 지시: Queen → P6-I0(2026-12-13). 읽은 것: `PHASE6_STEP15_BRIEF.md` 전체 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE6_PLAN.md` · BRIEF D-110~D-115 ·
> `PHASE6_NOTES_{S,T,PR,SN,AX,AR,ED,CS,LG,PC,EX}.md`(main) · 콘텐츠 메모 `PHASE6_NOTES_C.md`(가지 `worktree-agent-a068073fe57c76d26`). 기준 커밋 `a4cd030`(시작 HEAD — 확인함).
> 도중 지시(코디네이터): 9b(CharacterRig 계약 메서드 기본값) · 12번 키 셋 → 정본 키 하나 · main(P6-ID `8da1e8e`) 병합 뒤 마지막 CI — 모두 했다(`0e588cd` 병합).
> 소유 = 브리프 1절. 정본 문서·`modules/**`는 고치지 않았다(정본 몫 = 6절 "정본 요청" · 콘텐츠 몫 = 5절). 임시 파일 = `build/scratch/i0/`(git 무시).
> **이 메모의 대리 점검(19)은 사람 전체 플레이 MAN-P6-01을 대신하지 않는다** — 도구가 실제 셸·화면을 사람과 같은 입력 길로 밟았을 뿐, 재미·읽힘·손맛은 사람 몫.

## 1. 반영표 (브리프 3절 번호 그대로)

| # | 항목 | 한 것 | 시험(그려진 값·실제 목적지·변이) | 구분 |
|---|---|---|---|---|
| 1 | CR-AX-1 = CR-PR-1 읽어 주기 포트 | `composition_root.gd`: `AppServices.speech` = `GodotSpeechAdapter`(시험 = `overrides["speech"]` — `TestServices`는 기본 null, `"product_speech": true`면 제품 포트) | `test_p6_i0_wiring.gd` ①(제품 조립 = GodotSpeechAdapter · headless = 음성 0 → 🔊·설정 줄 숨김) · 창: 대리 점검 `p6_product_voices`(이 컴퓨터 ko 음성 수 — 3절) · 변이 M01_speech | 제품 |
| 2 | CR-PR-2 `blocks_used_ids` | `StageOutcomeService.conclude`: `facts.blocks_used_ids = StageEvaluator.block_ids_of (이번 프로그램)` | wiring ②(실제 실행 — 블록 업적 하나 이상 · 두 번째 평가 = 빈 목록) · M02_blocks_used | 제품 |
| 3 | CR-PR-3 불러온 뒤 업적 | `ProgressionService.evaluate_achievements_after_load`(읽기 전용 저장 = 건너뜀) → `save_now` → 알림 사건. 셸이 저장을 불러온 직후 한 번 | wiring ②③(옛 저장 = 한 번만 · 읽기 전용 = 0) · IT-SL-13 · `test_character_status_keys` 시작 코인 = 견본 + 부팅 업적 보상(아래 N-I0-3) · M03_load_ach | 제품 |
| 4 | CR-PR-4 + CR-PC-3 두 시계 | `AppServices.play_clock` · `Main._process` poll · 창 포커스 → 플레이 시계 · 끝낼 때 flush · `BreakReminderClock.attach`. "세지 않는 때" = `PlayTimeClock.counts (flow, paused, focused)` **한 곳**(쉬어 가기 시계도 이것을 부름) | wiring ④(가짜 시계 65 s → 프레임 → 저장 +60 · flush = 나머지 · 같은 규칙 표) · 대리 점검(쉬어 가기 · 퍼즐 실행 중 미룸) · M04_counts · M15(셸 poll 줄 — 처음엔 살아남음 → 시험 ④ 단언을 강하게 해 KILLED, 8절) | 제품 |
| 5 | CR-CS-4 · CR-CS-5 공개 질의 | `ProgressionService.level_progress ()` · `get_achievement_unlocked_at(id)` · `reward_level_of(id)` → 보코 상태 화면이 Core 자료·저장을 직접 읽지 않음 | `test_character_status_screen.gd` · `test_character_status_keys.gd` · 대리 점검(네 탭) | 제품 |
| 6 | 화면 등록 | `UIManager.SCREENS` += `learning_guide` · `parent_corner`, `MODALS` += `break_reminder` · NO_PRIMARY(`test_screen_hit_areas.gd` — 배움 노트 · 보호자 공간 WF-11 §2) · `screen_tour.gd` 상태(노트 다섯 탭 · 보호자 공간) | wiring ⑥(등록 · 일시정지 📖 · 메인 메뉴 👪 실제로 열림) · 화면 투어 · M05_register_guide | 제품 |
| 7 | 입구 넷 | 설정 「👪 보호자」 탭(CR-PC-4 — `OpenParentCorner`) · 월드맵 📖(CR-LG-6 — 블록 사전 · stage_id 없음) · 허브 이야기 다시 보기(CR-LG-5 — 전이표 HUB, PAUSED를 지우고) · 퍼즐 📖 = `ui.push(&"learning_guide", {tab, stage_id})` + 실행 중 꺼짐(CR-LG-4) | wiring ⑥ · `test_game_manager.gd`(HUB 다시 보기 · 퍼즐에선 여전히 없음) · `test_settings_p4.gd`(탭 7 · 👪 탭엔 「기본값」 없음) · 대리 점검 · M11_guide_editing · M12_replay_hub | 제품 |
| 8 | CR-PC-1 지우기 실행기 | `app.gd` `_attach_shell`에서 `ParentCornerScreen.default_reset_executor` 한 줄(안 A · R-19) · 끝낼 때 거둠(CD-P6-01) · `ParentCornerScreen.pass_gate ()`(시험·도구용 관문 통과) | wiring ⑥(메인 메뉴 위 · 쓸 수 있는 저장 = 지우기 보임 / 설정 위 = 꺼짐) · M06_erase_exec · M18_exit_tree_executor | 제품 |
| 9 | 허브·퍼즐 보코 꾸미기 · IT-SL-13 | `world_hub_controller.gd`(만들 때 + 허브 위에서 갈아입으면 바로) · `puzzle_stage.gd`(리그 만든 바로 뒤) `loadout_resolver` · IT-SL-13 "P6 변형" 걷고 실제 리그 | wiring ⑨ · `test_equipped_cosmetic.gd`(IT-SL-13) · 대리 점검(상태 미리보기 모자 = 허브 보코 모자 = 퍼즐 보코 모자, 기본 모자와 다름) · M07_hub_reapply · M13_puzzle_loadout · M14_hub_create | 제품 |
| 9b | (도중 지시 Q-AR-3) CharacterRig 계약 | `character_rig.gd`에 `set_reduce_motion(_on)` · `reset_idle_timer()` 조용한 기본(추상 아님) · 부르는 쪽 `has_method`/`call` → 바로 부름(`board_presenter` · `player_controller` · `puzzle_stage` · `world_hub_controller` · `character_status_screen`) | `test_p6_rig_polish.gd` `test_reduce_motion_and_idle_timer_are_contract_methods_with_quiet_defaults`(FakeRig = 기록 없음 · ProceduralRig를 CharacterRig로) — 계약 꼴이라 변이 대신 정적 검사(없애면 부르는 쪽 파싱 오류) | 제품 |
| 10 | CR-CS-3 · CR-SN-4 | `ui_manager.sfx_requested` → `AudioManager.play_sfx` · `App.stop_sound_then (cb)` = 소리 멈춤 → 출력이 켜져 있으면 ≥ 100 ms 뒤 종료(`AudioManager.stop_all_sound` · `is_any_playing`) | wiring ⑩ · M08_sfx · M10_stop_sound | 제품 |
| 11 | CR-EX-1 미션 패널 | `mission_panel.gd`: 「시작!」 → `args.start_mission`(허브 — 수락 → `mission_intro` 컷신 → 스테이지) | wiring ⑪(W1 intro 컷신 → 대기 스테이지 → PUZZLE) · M09_panel_start | 제품 |
| 12 | 👕 글 키 하나(Q-EX-2 · CR-CS-6) | 월드맵 👕 · 탐험 HUD 👕 = `core.ui.character`(정본 WF-04 · §9) — ko·en `character.json` 한 곳. `core.ui.character.title` = 상태 화면 **제목**만(WF-12), `core.ui.hub.boko_name` = 대화 말한 이 이름만(hook_host) | wiring ⑨(그 키가 로캘마다 파일 하나에만) · `test_character_status_screen.gd` · 월드맵 위 막대 맞춤(글 숨겨도 자리가 안 나면 글 그대로 — en 1280 normal) | 제품 |
| 13 | CR-EX-3 바람방울 그림 | `hub_bells.gd`: 메시·fx = 자산 키(`core.mesh.wind_bell` · `core.fx.bell_glint`)만, `procedural:` 대체 길 없앰 | `test_hub_bells.gd` · 미리 합치기 대리 점검(`p6_bells`) | 제품 |
| 14 | CR-AX-4 나머지 | 로딩 · 코치 덮개 · 컷신(검정 페이드 · 구름) 색 → `BokoPalette`(고대비) | `test_high_contrast_theme.gd` · 화면 투어 | 제품 |
| 15 | CR-ED-7 · CR-ED-8 | `NewBlockArt.ribbon_layout`(리본 글 ≥ 22 px · 띠 길이 = 글 폭 — 긴 번역·xx·고대비에서 넘침 없음) · `test_read_aloud.gd` 죽은 "P6 변형" 갈래 걷음 | `test_p6_ed_*` · `test_read_aloud.gd` | 제품·시험 |
| 16 | 새 꾸미기 `visual.color` null | main에 이미 null(확인) → 회귀 단언만 더함(메시 꾸미기 = 정점 색이 디자인) | `test_core_progression_catalog.gd` | 시험 |
| 17 | CR-T-1 `--dev-edit` | `app.gd`: 실행 없이 기준 해답을 편집기에 넣기만 → `kill_harness.sh` draft 지점이 실제 편집을 함 | `kill_harness.sh`(draft 모드) | 제품·도구 |
| 18 | 결함 기록부 | BUG-0022 · BUG-0059 · BUG-0063 → `수정됨`(INDEX 표 한 줄씩 — 게이트 CI 뒤 `검증됨`) · 새 결함 파일 **BUG-0065**(theme.music Core 키 — 미리 합치기) · **BUG-0066**(끝낼 때 abort — CD-P6-01) · **BUG-0067**(push 뒤 포커스 — CD-P6-02) · **BUG-0068**(배움 노트 같은 문장 두 번 — CD-P6-03) · **BUG-0069**(되돌리기 말풍선 — CD-P6-04), 모두 `수정됨` · INDEX 4절 세는 표 고침(모두 69) | R5 결함 규칙(ID마다 `## @test-id` 시험 하나 — N-I0-5) | 기록 |
| 19 | 실제 셸 대리 점검 | `tools/development/auto_playcheck/p6_{plans,steps,tools}.gd` + `p4_flow` 걸음 넘김 — 대본 `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells`(3절) | 3절 표 CD-P6-01~ · 대본이 기대는 제품 이름 = `pc_contract.gd` 목록 + `test_playcheck_contract.gd`(완전성 · 스크립트·셸에 실제로 있음) | 도구 |
| 20 | 창 모드 + 조합 | 4절 | 4절 | 검증 |
| 21 | Core 0.3.0 | `core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · `new_default.json` 견본 · 버전 단언(`test_core_info_asset_keys.gd`) · CHANGELOG `[0.3.0]` | C-steps | 제품 |

변이(판별력): 임시 스크립트 `build/scratch/i0/mutate.py`(바꿈 → 그 시험 묶음 → 실패해야 함 → 되돌림). M01~M15(단계 처음 — 15/15 KILLED, M15는 두 번째에) · M16~M21(뒤에 고친 것 — 6/6 KILLED, 8절).

## 2. 콘텐츠 미리 합치기 (브리프 2절 — 버리는 가지, 병합·push 안 함)

가지 `p6-i0-content-probe`(작업 폴더 `build/scratch/i0/probe` — git 무시 폴더 안 worktree): `a4cd030` + 콘텐츠 가지 `worktree-agent-a068073fe57c76d26`(`476be2d`) 병합 `8c28df6` → 임시 `1b6c749`(Core 0.3.0 · 네 모듈 `minimum_core_version` 0.3.0 · `theme.music` = `core.music.*` — 콘텐츠 몫을 흉내만, 5절 CQ-1·CQ-2) → 내 가지를 차례로 병합(`1c17f66` · `38dd0b7` · `14e52b0` · `dd24018`). 내 가지에는 `modules/**` 변경 커밋 0.

| 차례 | 실행 | 결과 | 읽은 것 |
|---|---|---|---|
| 1차 | `run_ci.sh --phase 6` run `20261213T065412Z-1b6c749-b5pj` | `CI_VERDICT RESULT: FAIL failed_checks=13` · 실패 273 | M3 `MODULE_VALIDATOR … loaded=0 quarantined=4 errors=7` — 네 모듈 모두 격리 → 그 뒤 시험이 줄줄이. 원인 = Core 검증기가 `theme.music`의 Core 키를 막음 = **BUG-0065**(Core 결함 — 고침 `a02de67`). CU1 FAIL = 임시 커밋이 Core·모듈을 같이 고침(버리는 가지 몫 — 설명됨) |
| 2차 | `run_ci.sh --phase 6` run `20261213T092128Z-f3bed34-fcjg`(내 가지 `cd02eb6`까지 병합) | `CI_VERDICT RESULT: FAIL failed_checks=6` · 시험 1843 · 실패 1 | M1~M7 · S1(44/44) · V12 PASS · M3 `loaded=4 quarantined=0 errors=0 warnings=1`(CQ-5). 남은 것: **V2·V5 실패 1** = `test_character_status_screen.gd` `test_scroll_edge_never_leaves_a_sliver_after_a_language_switch` — Core 시험이 옛 콘텐츠 자리(「collection en→ko」에서 보석 칸이 잘림)에 판별력을 기댐 → 새 콘텐츠에선 안 잘려 "판별 경우 없음"(조각 문제 0 — 제품은 맞음). **시험 고침**(콘텐츠 무관 — Content 맨 위 시험 틈을 키워 누를 것이 아래 끝을 지나가게, 내 가지 `ff3b4c2`, 두 가지 콘텐츠 모두 PASS · 변이 M24 KILLED). CU1 = 버리는 가지의 선언 안 된 콘텐츠 병합 `8c28df6`·임시 커밋 `1b6c749`(단계 2에서 Queen이 선언된 G-1′ 병합 — 설명됨) · PR1 = `--rehearsal` 없음 · R1 = 정본에 없는 계획 ID 3(IT-SL-07 · IT-SL-08 · SCN-06 — 알려짐) · R3 = 창 ID 9 실행 안 됨. **콘텐츠 몫 실패 0** |
| 바람방울 | 대리 점검 `p6_bells`(실제 셸 · 걸어서 줍기 — 3절) | W1 8/8(`pb_bells5` · 창 `pw_tour2`) · W2 8/8(`pb_bells8`) · W3 8/8 · W4 8/8(`pb_bells10`) — 월드마다 HUD "n/8" → "8/8" · 저장 8 · 코인 +70(방울 5 × 8 + 월드 보너스 30 = `rewards.json` `hub_collectibles_complete`) · 처음부터 네 월드 한 번에(`ph_p6_bells` · 미리 합치기 `dd24018` · headless): **32/32 PASS** — W1~W3 +70씩 · W4 +120(= 70 + `core.ach_bells_all` 보상 50) · 업적 확인 PASS(`core.ach_bells_all` 풀림). 뛰기 필요 6 · 비켜서기 9 · 둘레 돌기 1(W3 B8) | 줍기 판정 = 수평 ≤ 0.8 m · 높이 0.3~1.8 m(DATA_MODEL §8.2.2) 그대로 — 도구는 사람처럼 걷고·뛰고·둘레를 돎(텔레포트 없음). 걸음이 어려웠던 곳 = 5절 CQ-3 · CQ-4 |

## 3. 대리 점검 (브리프 3절 19 — 실제 셸·화면, 서비스 직접 부르기 없음)

> **사람 전체 플레이 MAN-P6-01을 대신하지 않는다.** 도구 `tools/development/auto_playcheck/run_p4_flow.sh --plan <대본>`이 실제 `main.tscn` 셸을 띄우고 화면 컨트롤을 이름으로 찾아 마우스·키 이벤트를 넣는다(허브 걷기 = 실제 이동 입력). 확인은 그려진 값(라벨 글 · 보이는 단추 · 리그 메시 모양 · 저장 값) — 도구가 바꾸는 것은 시간(`SkipClock` — 쉬어 가기 20분 건너뛰기)과 읽어 주기 기록(`LogSpeech` — 창 실행에서 제품 포트 음성 수를 먼저 잰 뒤)뿐(N-I0-2).

대본: `p6_tour`(빈 저장 → 첫 실행 → W1 전체 10 스테이지·미션·컷신 → P6 화면 순회) · `p6_menu`(W1 끝낸 견본 — 메뉴·꾸미기·쉬어 가기) · `p6_kbd`(키보드만 — Tab·화살표·Enter·Esc) · `p6_bells`(네 월드 바람방울).

| ID | 대본 · 실행 | 찾은 것 | 처리 |
|---|---|---|---|
| CD-P6-01 | 도구 e2e(`test_auto_p4_01`) · 통합 CI | 끝낼 때 프로세스 abort 134(정적 지우기 실행기 람다가 스크립트 내림 뒤까지 남음) | **BUG-0066** 고침(`App._exit_tree`) · M18 KILLED |
| CD-P6-02 | `p6_kbd`(headless) | 월드맵 📖 · 👕 · ⚙를 닫고 돌아오면 포커스 없음 → Tab이 아무 데도 안 닿음 | **BUG-0067** 고침(UIManager 포커스 돌려줌) · M21 KILLED · 다시 `p6_kbd` PASS |
| CD-P6-03 | `p6_tour` 창 `pw_tour1`(그림 `p6_07_guide_blocks` · 🔊 읽은 글) | 배움 노트 블록 상세에 같은 문장 두 번 · 🔊 두 번 읽음(Core 문장 help = desc — ko 21 · en 10 블록) | **BUG-0068** 고침(같은 글이면 「더 알아보기」 없음) · M22 KILLED · 블록별 help 문장 = Core 문장 요청(5절 끝) |
| CD-P6-04 | `p6_tour` 창 `pw_tour2`(UX 판정 `p6_s01_built`) | 「모두 지우기」 뒤 "n개를 뺐어 · 되돌리기" 말풍선이 다음 편집 뒤에도 남음 — [되돌리기]가 방금 더한 블록을 되돌리고 4초 동안 팔레트 아래(▲ · 타일)를 덮음 | **BUG-0069** 고침(다음 편집에서 닫음) · M23 KILLED · 다시 실행 `ph_p6_tour`(headless) UX 0 · 창 다시 실행 = 창 확인 대기(4절) |
| CD-P6-05 | `p6_kbd` | 탐험 HUD 👕 · 🗺은 Tab 정지점이 아님 → 키보드만으로 허브에서 보코 상태를 못 엶(월드맵 👕로는 됨) | 정본대로(접근성 표 "탐험 모드는 원래 키보드 조작") — 바꾸지 않음 · N-I0-6 · **Q-I0-2** |
| CD-P6-06 | `p6_tour` 창 `pw_tour1` 첫 그림 | 창이 뜬 지 2틀 뒤 첫 그림 = 하늘색 한 가지(글자 아직 없음 — lum_range 0) | 결함 아님(부팅 스플래시가 그려지기 전) — 대본이 첫 화면을 기다린 뒤 재도록 고침 · 스플래시 깜박임 느낌은 MAN-P6-01 몫 |
| CD-P6-07 | `p6_tour` 창 `pw_tour1` | W1을 실제로 끝낸 진행에서 s01을 다시 열면 풀었던 초안이 되살아남(StageManager 초안 복원) | 제품 맞음 — 대본이 ⋯ 「모두 지우기」(실제 화면 길)로 비우고 쌓음(그 길에서 CD-P6-04를 찾음) |
| CD-P6-08 | `p6_bells` W2 | Bell05(섬 끝 바위 위)를 북쪽에서 걸어가면 섬 밖으로 떨어져 되살아남(사람도 그럴 수 있음) | 도구 = 다가가며 뛰어 올라섬(1번에 주움) · 콘텐츠 관찰 CQ-4 |
| CD-P6-09 | `p6_bells` W3 | Bell08이 언덕(H2) 비탈 위 — 방울 바로 밑에 서면 발이 높아져 높이 창(≥ 0.3 m) 밖 → 안 주워짐, 언덕 옆 낮은 자리에서만 주움(도구 = 둘레 돌기 5번째 자리) | 콘텐츠 요청 CQ-3 |

통과한 확인(창 `pw_tour2` — ko · 1280×720 · 이 컴퓨터): 제품 읽어 주기 포트 `GodotSpeechAdapter` ko 음성 9 · W1을 끝낸 뒤 업적 6 · 레벨 10 · 코인 730(레벨 업 배너 = 보상 화면 그림 `w1_s01_05_reward`) · 설정 「👪」 → 관문 2.5 초 꾹 → 보호자 공간 · 보코 상태 네 탭 · 밀짚 챙모자 사기(확인 대화 상자) → 입음 · **모자 메시 = 상태 미리보기 = 허브 보코 = 퍼즐 보코**(기본 모자와 다름) · 월드맵 📖(stage 없음) · 퍼즐 📖(그 스테이지) · 실행 중 📖 꺼짐 · 🔊 한 번 · W1 바람방울 8/8(HUD "방울 8/8" · +70) · 허브에서 21분 → 쉬어 가기 카드 · 퍼즐 실행 중 · 보상 화면에서 미룸 → 다시 하기 뒤 나타남 · 일시정지 📖 → 뒤로 = 일시정지.
headless(내 가지): `p6_menu` PASS(`p6menu4`) · `p6_kbd` PASS(`p6kbd4`). headless(미리 합치기 가지 `dd24018` — BUG-0068 · 0069 고친 뒤): `p6_tour` PASS(UX 0 · 🔊 읽은 글 = 한 문장) · `p6_kbd` PASS · `p6_bells` PASS(32/32 · `core.ach_bells_all`).

## 4. 창 모드 + 조합 (브리프 3절 20)

- 사전 확인 `tools/development/run_windowed_gate.sh --preflight` → `display=2560x1440>=2560x1440` · `RESULT: WAITING reason=dirty_tree`(그때 작업 트리가 깨끗하지 않았음 — 창 CI는 깨끗한 커밋에서만).
- 창으로 돈 것(화면 잠금 전 — `caffeinate -dimsu`): 대리 점검 `pw_tour1` · `pw_tour2`(미리 합치기 가지 · 실제 창 1280×720 · ko · 이 컴퓨터 음성 9) — 3절. 그림 = `build/scratch/i0/pw_tour2/shots/`(git 무시).
- **창 확인 대기**: `pw_tour2`가 끝난 뒤(2026-12-13 오후) 화면이 잠김(`ioreg … CGSSessionScreenIsLocked = Yes` — 이 단계 끝까지 그대로) → `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --windowed --w2`(W1 창 GdUnit · W2 화면 순회) · BUG-0069 뒤 창 `p6_tour` 다시 실행은 **못 함**. headless 몫은 다 함(3절 `ph_*` · 8절 CI). 잠금이 풀리면 할 일: `run_windowed_gate.sh --preflight` → 위 명령 → R3 창 ID 9개 실행 확인(지금 리허설은 이 9개만 "실행 안 됨" — 브리프 4절이 허용한 몫).

## 5. 콘텐츠 요청 (P6-C 몫 — 미리 합치기에서 본 것)

- **CQ-1** 네 월드 `world.json` `theme.music` = `core.music.island` · `factory` · `forest` · `space`(DATA_MODEL §1.6 — 이제 Core가 받음, BUG-0065 고침 `a02de67`). 미리 합치기는 임시 커밋으로 넣어 봄 → 검증 오류 0.
- **CQ-2** 단계 2에서 네 모듈 `minimum_core_version` 0.3.0 · `module_version` 올림(Core 0.2.2는 `hub.collectibles`를 모르는 필드 경고로 무시 — 바람방울이 조용히 안 보임, 콘텐츠 메모 6절과 같음).
- **CQ-3** W3 `mystery_forest` WindBellSpots/B8 (−17.5, 0.9, 11)이 언덕 H2 (−15.5, 0, 10.5) 비탈 위 — 바로 밑에 서면 안 주워짐(높이 창 0.3 m 아래). 마커를 언덕 윗면 기준 1.3 m로 올리거나 언덕 밖으로 옮기기를 권함(CD-P6-09).
- **CQ-4**(관찰 · 바꿀지는 콘텐츠 판단) W2 `robo_factory` Bell05 = 섬 끝 바위 위 — 북쪽에서 다가가면 떨어지기 쉬움(되살아남 = 벌 없음). 의도된 도전이면 그대로.
- **CQ-5** W4 `space_adventure` `stages/s01.json` `palette.max_functions` > 0인데 함수 블록이 팔레트에 없음(검증기 경고 `STAGE_PALETTE_INCONSISTENT` — main에도 있음, M3 warnings=1).
- 2차 미리 합치기 CI에 콘텐츠 몫 실패는 **없다**(남은 실패 1 = Core 시험 판별력 — 내가 고침, 2절). CU1 · PR1 · R1 · R3은 버리는 가지·실행 방식 몫.
- Core 문장 요청(P6 문장 담당 — 이 단계 밖): 블록 help 문장이 desc와 같은 블록 ko 21 · en 10(BUG-0068 — 지금은 「더 알아보기」를 숨김). 블록마다 "더 알아볼 것"을 쓰면 다시 보인다.

## 6. 정본 요청 (P6-ID 또는 단계 6 정본 동기화 몫 — 이 단계는 정본을 고치지 않았다)

| # | 문서 · 절 | 요청 | 근거(코드) |
|---|---|---|---|
| CR-I0-1 | ARCHITECTURE §5.13(ProgressionService) · §5.6(시계) | 공개 이름 더하기: `evaluate_achievements_after_load()`(불러온 뒤 한 번 · 읽기 전용 저장 = 건너뜀) · `level_progress()` · `get_achievement_unlocked_at(id)` · `reward_level_of(id)` · `PlayTimeClock.counts (flow, paused, focused)`(두 시계의 "세지 않는 때" 한 곳) · `AppServices.play_clock` | 1절 3·4·5 |
| CR-I0-2 | ARCHITECTURE §5.14(셸) · §5.9(오디오) | `App.stop_sound_then (cb)`(끝낼 때 소리 멈춤 → 출력 켜짐이면 ≥ 100 ms 뒤) · `AudioManager.stop_all_sound ()` · `is_any_playing()` · 개발 인수 `--dev-edit` · 셸이 트리에서 나갈 때 정적 실행기를 거둠(BUG-0066) | 1절 8·10·17 |
| CR-I0-3 | ARCHITECTURE §5.14.2 전이표 | `replay_world_intro` · `replay_world_complete`를 HUB(일시정지 위 포함 — PAUSED를 먼저 지움)에서도 받는다(CR-LG-5). 퍼즐(일시정지 포함)은 그대로 `bad_transition` | `game_manager.gd` · `test_game_manager.gd` |
| CR-I0-4 | ARCHITECTURE UIManager 절 · UI_UX_SPEC §2.3 | push로 덮인 화면의 키보드 포커스를 적어 두었다가 다시 드러낼 때 돌려준다(그 사이 다른 것이 잡았거나 그 단추가 사라졌·숨었으면 그대로 — BUG-0067) | `ui_manager.gd` `_hide_top` · `_restore_focus` |
| CR-I0-5 | UI_UX_SPEC WF-11 §1 · §9 문장 표 | 설정 「👪 보호자」 탭 = `OpenParentCorner` 단추 하나(「기본값」 없음) · en 탭 글 "Parents"(같은 영역의 다른 en 글 "Grown-ups"는 xx 168 px를 넘음) | `settings_screen.gd` · `localization/en/settings.json` |
| CR-I0-6 | UI_UX_SPEC WF-03 · WF-13 | 월드맵 위 막대 📖 = 배움 노트 push(탭 `blocks`, stage_id 없음) · 퍼즐 📖 = push(그 스테이지, 편집 중만 — 실행 중 꺼짐) | 1절 7 |
| CR-I0-7 | UI_UX_SPEC §9 키 표 · WF-04 · WF-12 | 키 셋의 몫: `core.ui.character` = 👕 입구 글(월드맵 · 탐험 HUD) · `core.ui.character.title` = 보코 상태 화면 제목 · `core.ui.hub.boko_name` = 대화 말한 이 이름(Q-EX-2) | 1절 12 |
| CR-I0-8 | UI_UX_SPEC §7.1 고대비 토큰 | 코치 덮개 어둠 · 컷신 구름 · 로딩 바탕 = `BokoPalette` 이름으로(직접 그리는 색 0 — CR-AX-4 나머지) | 1절 14 |
| CR-I0-9 | UI_UX_SPEC WF-11 §2 | 보호자 공간 = "주 행동 없음"(관문 「어른이 2초 꾹 누르기」는 주 행동 표시가 아님 — NO_PRIMARY 등록 문구) | `test_screen_hit_areas.gd` |
| CR-I0-10 | MODULE_SYSTEM 오류 표 · §world.json `theme` | `theme.music`만 Core 키 종류 `music`(`core.music.*`)을 받고 자산 키 표에서 확인(`REF_UNKNOWN_CORE_ASSET_KEY`), 다른 종류 Core 키·모듈 밖 경로는 그대로 `WORLD_BAD_VALUE` — DATA_MODEL §1.6과 맞춤(BUG-0065) | 1절 18 |
| CR-I0-11 | TEST_PLAN IT-SL-13 | "P6 변형" 문구 걷기 — 실제 리그(허브·퍼즐 보코 `loadout_resolver`), 시작 코인 = 견본 + 부팅 업적 보상(CR-PR-3) | `test_equipped_cosmetic.gd` |
| CR-I0-12 | UI_UX_SPEC WF-13(배움 노트 블록 상세) | 「더 알아보기」 = help 글이 desc 글과 다를 때만(같으면 두지 않음 · 🔊도 한 번) — BUG-0068 | `learning_guide_screen.gd` |
| CR-I0-13 | UI_UX_SPEC §5.7 지우기 행 | "블록 n개를 뺐어 · ↶ 되돌리기" 말풍선은 다음 편집이 오면 닫힘(되돌리기가 그 뺌만 가리키게) — BUG-0069 | `block_editor.gd` `_on_program_changed` |
| CR-I0-14 | TEST_PLAN RW-T19 | 업적 목표 수(보석 · 별 셋 스테이지) 셈 = 내놓는 네 섬(끼운 예제 월드는 셈 밖 — G-3 리허설과 맞음) | `test_core_achievements.gd` |

## 7. 정본과 다르게 한 곳 · 내가 정한 것 (N-I0)

- **N-I0-1** `TestServices`의 읽어 주기 포트는 기본 null(시험이 운영체제 음성에 기대지 않게) — 제품 조립을 재는 시험만 `"product_speech": true`.
- **N-I0-2** 대리 점검의 시간·음성 대역(`SkipClock` · `LogSpeech`)은 `tools/development/auto_playcheck/p6_tools.gd` 안쪽 클래스(class_name 없음) — 시험 대역 접두(Fake·Recording…)는 `tests/support` 전용(R-17)이라 쓰지 않음. 도구가 셸 서비스 칸(`clock` · `speech`)을 실행 중 바꾼다(그 칸을 매번 읽는 쪽 — 쉬어 가기 시계 · 🔊 — 만 영향).
- **N-I0-3** 저장 견본으로 코인을 재는 시험(IT-SL-13 · `test_character_status_keys`)의 시작 코인 = 견본 + 부팅 때 새로 풀린 업적의 보상(카탈로그 값으로 셈 — 단언은 그대로 "뺀 값과 같다", 보너스 > 0도 단언). CR-PR-3이 생긴 뒤 제품이 맞다.
- **N-I0-4** en 「👪」 탭 글 = "Parents"(다른 en 글은 "Grown-ups") — 탭 폭 168 px(xx 22 px). 정본 en 글 표가 없어 내가 정함(CR-I0-5).
- **N-I0-5** BUG-0065 결함 ID 태그는 스키마 읽기 시험 하나에만(R2가 같은 ID 두 곳을 중복으로 셈) — 검증기 쪽 시험은 주석으로 짝을 적음.
- **N-I0-6** 탐험 HUD 단추(👕 · 🗺)는 Tab 정지점이 아님(바꾸지 않음) — UI_UX_SPEC 접근성 표 「키보드만으로」가 "탐험 모드는 원래 키보드 조작"이라 적어서. 키보드 사용자의 👕 길 = 월드맵 👕(대리 점검 `p6_kbd`가 지남). Queen 결정 요청 Q-I0-2.
- **N-I0-7** 9b 계약 메서드는 변이 대신 정적 검사로 판별(없애면 부르는 쪽 다섯 파일이 파싱 오류 — 시험이 아니라 컴파일이 잡음).
- **N-I0-8** 시험 안 `GuideUi` · `MenuUiProbe`(등록 전 숨김을 재는 UIManager 대역)는 그대로 둠 — 등록 뒤에도 "등록 안 됐으면 숨김" 갈래를 재는 데 쓰임.
- **N-I0-9** 보코 상태 넘김 끝 시험의 판별력을 콘텐츠 자리 대신 시험 틈 순회로 바꿈(2절 2차) — 시험이 제품 Content에 틈 하나를 끼워 넣는다(재는 것은 제품 EdgePad 그대로).
- **N-I0-10** RW-T19 시험이 내놓는 네 섬 id를 목록으로 적음(`SHIPPED_WORLDS` — 시험 파일만, R-8은 core·presentation 규칙) — 끼운 월드를 걸러 내는 다른 방법(출처·신뢰 등급)은 리허설이 같은 builtin으로 꽂아 쓸 수 없음.

## 8. 명령 · 결과

**정적·문서 검사**(마지막 코드 커밋 `8a367aa`에서): `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` → `CHECK files=712 errors=0` · `tools/ci/check_layers.sh` → `LAYER_CHECK RESULT: PASS violations=0 files=814` · `tools/ci/check_brand.sh` → `BRAND_CHECK RESULT: PASS hits=0` · `python3 docs/_shared/review/r1/run_all.py` → 0(checks=192 · 알려진 제외 1) · `python3 docs/_shared/review/r2/run_all.py` → 0(출력 `req_coverage.json`은 되돌림 — 커밋 안 함) · `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/i0/planned.json` → `PLANNED_TESTS RESULT: PASS total=664 r4=pass`.

**CI**:

| run_id | 무엇 | 마지막 줄 | 시험 · 실패 | 읽은 것 |
|---|---|---|---|---|
| `20261213T065412Z-1b6c749-b5pj` | 미리 합치기 1차(`--phase 6`) | `CI_VERDICT RESULT: FAIL failed_checks=13` | 실패 273 | 2절 — BUG-0065 |
| `20261213T072708Z-0e588cd-qxc0` | 내 가지 통합(`--phase 6` — 도중 변이·편집이 섞임) | `CI_VERDICT RESULT: FAIL failed_checks=9` | 실패 8 | 실패 시험 6개 = 메뉴 탭 7 · 시작 코인 견본 + 부팅 보상 · en 「👪」 글 넘침(xx 178 px > 168) · 월드맵 맞춤 한 틀 늦음 · e2e 끝낼 때 abort(BUG-0066) — 모두 고침(제품 4 · 시험 기준 2, 1절 · N-I0-3). R2 중복 = BUG-0065 태그 둘 → 하나 |
| `20261213T090136Z-ea7e861-fmsx` | 리허설 1(`--phase 6 --rehearsal`) — PR 단계에서 멈춤(버림) | — | 시험 1843 · 실패 1 | `test_playcheck_contract.gd` — P6 대본이 쓰는 이름이 목록 `pc_contract.gd`에 없음 → 목록 · 존재 확인 더함(`cd02eb6`). 그 출력으로 C8을 손으로 돌림 → R2 · R4 · R5 PASS · R1 = 3 · R3 = 창 9 |
| `20261213T094237Z-75a5a51-bnh1` | 리허설 2 — C6 중에 멈춤(버림) | — | — | 미리 합치기 2차가 찾은 넘김 끝 시험 판별력을 고치려고 멈춤(`ff3b4c2`) |
| `20261213T100150Z-5ad42da-4q2l` | 리허설 3 | `CI_VERDICT RESULT: FAIL failed_checks=3` | 시험 1843 · 실패 0 | **PR1 FAIL** `PLUG_REHEARSAL_DIFF test_core_achievements :: test_achievement_awarded_once_and_notified pass -> failure` — RW-T19(P6-PR가 main에 넣은 시험)가 등록된 모든 월드를 세어 Core 카탈로그 수와 견줌 → 끼운 sky_garden이 5 · 45 · 46. 셈을 내놓는 네 섬으로(`8a367aa` — 끼운 상태에서 옛 시험 실패 3 · 새 시험 PASS 확인, N-I0-10). R1 = 3 · R3 = 창 9(알려짐) |
| **`20261213T111807Z-8a367aa-rcai`** | **마지막 리허설**(`caffeinate -i tools/ci/run_ci.sh --phase 6 --rehearsal` · 깨끗한 커밋 `8a367aa` = 마지막 코드 커밋) | `CI_VERDICT RESULT: FAIL failed_checks=2` | 시험 **1843 · 실패 0** | 판정 V1~V12 · CU1 · **PR1 PASS**(`PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0`) · PI · L1 · T1 · **M1~M7 · S1 PASS**(44/44) · R2 · R4 · R5 · G1 PASS. FAIL 2 = **R1**(정본에 없는 계획 ID: IT-SL-07 · IT-SL-08 · SCN-06만) · **R3**(창 ID 9 실행 안 됨: ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09만) — 브리프 4절 기대와 같음 |

**대리 점검 실행**(`tools/development/auto_playcheck/run_p4_flow.sh --plan <대본> [--headless] --out build/scratch/i0/<이름>` — 결과 줄 `AUTO_P4_01_VERDICT`):

| 이름 | 가지 · 창 | 대본 | 결과 |
|---|---|---|---|
| `p6menu4` · `p6kbd4` | 내 가지 · headless | `p6_menu` · `p6_kbd` | PASS · PASS |
| `pb_bells5` · `pb_bells8` · `pb_bells9` · `pb_bells10` | 미리 합치기 · headless | `p6_bells` · `p6_bells:2` · `p6_bells:3` | W1 8/8 · W2 8/8 + W3 7/8(B8 못 주움 → 도구 둘레 돌기) · 같은 자리 · W3 8/8 + W4 8/8 PASS |
| `pw_tour1` | 미리 합치기 · 창 | `p6_tour` | FAIL stuck 1(s01 초안 — CD-P6-07, 대본 고침) · blank 1(CD-P6-06) |
| `pw_tour2` | 미리 합치기 · 창 | `p6_tour` | 끝까지 · FAIL ux 1 = CD-P6-04 → BUG-0069 |
| `ph_p6_tour` · `ph_p6_kbd` · `ph_p6_bells` | 미리 합치기 `dd24018` · headless | `p6_tour` · `p6_kbd` · `p6_bells` | PASS(ux 0 · 🔊 한 문장) · PASS · PASS(32/32 · 업적) |

P5 선례대로 마지막 리허설은 마지막 코드 커밋에서 돌렸고(위 표 마지막 줄) 이 메모는 그 뒤에 메모만 바꾼 커밋으로 넣었다.

**변이**(`build/scratch/i0/mutate.py` · 손 변이 — 바꿈 → 그 시험 묶음 → 실패 확인 → 되돌림, 모두 KILLED):

| ID | 바꾼 것 | 잡은 시험 |
|---|---|---|
| M01~M14 | 1절 각 줄(조립 포트 · blocks_used_ids · 불러온 뒤 업적 · 세는 규칙 · 화면 등록 · 지우기 실행기 · 허브 다시 입힘 · sfx 잇기 · 미션 시작 · 끝낼 때 소리 · 편집 중 📖 · HUB 다시 보기 · 퍼즐 꾸미기 · 허브 만들 때 꾸미기) | `test_p6_i0_wiring.gd` ①~⑪ · `test_game_manager.gd` · `test_equipped_cosmetic.gd` |
| M15 | `Main._process` poll 줄 지움 | 처음 살아남음 → wiring ④에 "프레임만으로 저장이 는다" 단언 더해 KILLED |
| M16 · M17 | `theme.music` Core 키 갈래 · 검증기 자산 키 확인 | `test_world_definition.gd` `test_theme_music_accepts_core_music_keys_only` · `test_module_validator.gd` |
| M18 | `App._exit_tree` 실행기 거둠 지움 | `test_auto_p4_01.gd` e2e(BUG-0066) |
| M19b | 월드맵 맞춤 "글 숨겨도 자리 안 나면 그대로" 조건 뒤집음(M19는 컴파일 오류 — 무효, 다시 함) | `test_world_map_screen.gd` `test_fits_compact_large_text_and_pseudo_locale` |
| M20 | 테마·번역 바뀜 뒤 다음 틀 맞춤 지움 | `test_uxh_check.gd` `test_h02_h13` |
| M21 | UIManager 포커스 돌려줌 지움 | wiring 입구 시험(BUG-0067) |
| M22 | 「더 알아보기」 같은 글 조건 지움 | `test_learning_guide.gd` 두 시험(BUG-0068) |
| M23 | 되돌리기 말풍선 닫기 지움 | `test_puzzle_screen_controls.gd` `test_removed_undo_bubble_closes_on_the_next_edit`(BUG-0069) |
| M24 | 보코 상태 EdgePad 늘 숨김 | `test_character_status_screen.gd` 넘김 끝 시험(시험 틈 순회 — 새 판별) · 맞춤 시험 |

## 9. Queen 결정 요청

- **Q-I0-1** 게이트 CI 뒤 BUG-0022 · 0059 · 0063 · 0065 · 0066 · 0067 · 0068 · 0069 → `검증됨`으로 올릴지(이 단계는 `수정됨`까지).
- **Q-I0-2** 탐험 HUD 👕 · 🗺을 Tab 정지점으로 할지(N-I0-6) — 지금은 정본대로 아님. 하면 Space(점프)와 포커스된 단추 누름이 겹치지 않게 규칙이 필요.
- **Q-I0-3** 창 몫(4절 — 화면 잠금으로 못 함): `--windowed --w2` CI · BUG-0069 뒤 창 `p6_tour` 다시 실행을 태그 전에 누가 언제 돌릴지(P6-I0 다시 부름 / Queen 직접). 창 몫 결과가 없어도 리허설 판정(브리프 4절 — 창 R3 9개만 실행 안 됨)은 맞음.
