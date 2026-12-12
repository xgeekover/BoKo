# P6-PB — Phase 6 착수 계획 조사: 콘텐츠 · 구조 · 작업 분해 (2026-12-13)

> **Phase 6 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 콘텐츠·구조·작업 분해, 2026-12-13). Queen이 대조해 `PHASE6_PLAN.md`를 쓴다. **결정은 `PHASE6_PLAN.md`와 BRIEF D-110 이후 결정이 정본** — 이 문서의 권장안·추정과 다르면 PLAN을 따른다. 줄 번호는 조사 시점(main `ba71c0d`) 기준.

- 작성: 계획 조사 작업자 P6-PB(읽기 전용). 받는 사람: Queen(`docs/phase-reports/PHASE6_PLAN.md` 작성용).
- 범위 밖(P6-PA 몫): 게이트 판정표 · 시험 ID 배정 · CI 변경. 이 글은 기능 현황 · 데이터·저장 영향 · 자산 · 작업 분해 · 위험 · 질문만 다룬다.
- 근거 표기: 문서 `문서 §절` 또는 `문서:줄`, 코드 `파일:줄`. **(추측)** = 문서·코드에 직접 적혀 있지 않은 내 해석이다.
- 이미 정해진 것(BRIEF D-110 — 질문으로 다시 묻지 않는다): OD-28 그대로(꾸미기 23 · 바람방울 32) · OD-10 소리 (a)(효과음 자체 합성 + CC0 보충 · 음악 CC0로 시작, 대표곡 나중 교체 · 외부 파일은 개발 중에만 받고 `assets/THIRD_PARTY.md`에 기록) · OD-17 나머지 = 읽어 주기(OS 음성, 오프라인, 음성 있을 때만, 기본 꺼짐) · 쉬어 가기(보호자 공간에서 켜고 끔) 둘 다 넣음 · OD-23 P6도 어린이 플레이테스트 못 함(REQ-PROC-163 ② 판정 불가).
- 조사 기기 사실: 이 기기에 `ffmpeg` · `sox` · `oggenc` · `lame`이 없고 Python에 `numpy`도 없다(`which`·`import`로 확인). 네트워크는 쓰지 않았다. Godot은 실행하지 않았다.
- 크기 표기: **S** ≈ 1~2일 1인 · **M** ≈ 3~5일 1인 · **L** ≈ 1주 이상(추측 — P5-PB와 같은 상대값).

---

## A. 기능 현황 — 원문 §13 Phase 6 목표 + 미룸 목록

### A.1 한 줄 판정

- **계산·저장 바탕은 거의 다 있다.** 보상 계산 · 레벨 · 잠금 · 저장 필드(`character.equipped` · `cosmetics_owned` · `achievements` · `stats` · `gems_collected`)가 P1·P4에 들어왔다(`core/domain/save/save_data.gd:36-47`).
- **화면 세 개가 통째로 없다.** 보코 상태(WF-12) · 배움 노트(WF-13) · 보호자 공간(WF-11 §2). 입구 단추도 숨겨져 있다(`presentation/hud/explore_hud.gd:5` · `presentation/menus/world_map/world_map_screen.gd:6` · `presentation/menus/main_menu/main_menu_screen.gd:10` · `presentation/menus/pause/pause_menu.gd:15`).
- **Core 카탈로그 두 개가 없다.** `core/data/progression/cosmetics.json`(23) · `achievements.json`(24 + 바람방울 1) — `core/data/progression/`에는 `rewards.json` · `xp_levels.json`뿐.
- **소리는 P2·P4 최소판이다.** 효과음 키 16개, 음악 0곡, 퍼즐 보드 사건 소리 0(`presentation/audio/audio_manager.gd:135-147`).
- **애니메이션 8상태 · 튜토리얼 · 힌트 3단계 · 단축키는 이미 있다.** P6 몫은 다듬기 · 다시 보기 · 읽어 주기 단추다.

### A.2 기능별 현황 표

| # | 기능 | PRD REQ | 설계 정본 | 지금 있는 것(코드) | 빠진 것 | 크기 |
|---|---|---|---|---|---|---|
| 1 | 보상 계산(별·XP·코인·레벨·잠금) | PROG-002~007·011~015·901~905(P4) | GAME_DESIGN §7.1~7.5 · DATA_MODEL §11.1 | 완성 — `core/domain/progression/reward_calculator.gd:23` · `core/application/progression/progression_service.gd:57-115` · `core/data/progression/xp_levels.json`(Lv5·10·15·20 꾸미기 id 4개 이미 지급 — D-076) | 레벨 보상 꾸미기는 정의가 없어 안 그림(`presentation/menus/reward/reward_screen.gd:9-10`) | — (#6에서) |
| 2 | 레벨 업 연출 | BRAND-014 · PLAY-018 | UI_UX_SPEC §6.12 레벨 행 · GAME_DESIGN §10.2 `level_up` | 제목 줄 끝 "레벨 n!" + 칭호만(`reward_screen.gd:550`) | 연출 · 소리 · 칭호 카드 | S |
| 3 | 보석 id·쓴 블록 기록 | PROG-009·010 | DATA_MODEL §11.3 조건 표 · §12.3 `gems_collected` | 저장 필드는 읽고 씀(`save_data.gd:354`) · 계산은 못 함(`reward_calculator.gd:144` "StageResult에 보석 id·블록 목록이 없어") | StageResult에 보석 id · 블록 id 목록 → `progress.stages[].gems_collected` · `stats.gems_collected_total` · `stats.blocks_succeeded_with` 반영 | S~M |
| 4 | 업적 Core 카탈로그 · 평가 | PROG-010 · PROG-016 | GAME_DESIGN §7.7(24 + 제안 `core.ach_bells_all` `:679`) · DATA_MODEL §11.3 | 정의 읽기 · 조건 12종(`core/domain/progression/achievement_definition.gd:2-14`) · 모듈 업적 4(월드 완주) | `achievements.json` · 읽어 조립(`presentation/app/composition/composition_root.gd:34-35` 옆) · 이름·설명 문장 · 아이콘 ≈ 21 · 스테이지 밖(허브 바람방울) 달성 평가 길 | M |
| 5 | 업적 토스트 | PROG-010 "달성 시 알림" | UI_UX_SPEC §2.1 #18 · WF-14 | 토스트 오버레이(`presentation/ui/ui_manager.gd:54`) · 보상 화면 배지 카드(정의 있는 것만) | 알림 대기열(보상 화면과 겹치지 않게) · `core.sfx.achievement` | S |
| 6 | 꾸미기 카탈로그 · 상점 · 장착 | PROG-008 · SAVE-007 · SAFE-904 | GAME_DESIGN §7.6(23종) · §3.5 소켓 · DATA_MODEL §11.2 · WF-12 | 정의 읽기(`core/domain/progression/cosmetic_definition.gd:3`) · 리그 `apply_cosmetics`(`presentation/characters/procedural_rig.gd:149`) · 저장 필드(`save_data.gd:36,39`) · 꾸미기 생성기 11개(`presentation/procedural/lowpoly_cosmetics.gd:33-401`) | `cosmetics.json` · 사기(**처음 생기는 코인 차감 길**)·입기·벗기 API(ProgressionService에 없음) · 탐험·퍼즐 보코에 입히기(지금 둘 다 빈 꾸미기로 만듦 — `presentation/explore/world_hub_controller.gd:457` · `presentation/puzzle/puzzle_stage.gd:221`) · 메시 7 · 금빛 금속성 · 아이콘 23 | L |
| 7 | 수집 — 보석 현황 | PROG-009 | GAME_DESIGN §7.9 · WF-12 💎 탭 | 저장 필드만 | 모음 탭. 지금 보석 수 = W1 7 · W2 0(설계상 — `docs/game-design/worlds/robo_factory.md:25`) · W3 16 · W4 21 = **44**(스테이지 JSON을 세어 봄) | (#9에 포함) |
| 8 | 수집 — 바람방울 32 | PROG-009(D-110 OD-28) | GAME_DESIGN §7.4 · §7.9 · DATA_MODEL U-DM-18(`DATA_MODEL.md:1990`) | 스키마 없음(보류 상태). **허브 마커는 반쯤 있다**: W2 `Bell01`~`Bell08`(최상위 — `modules/robo_factory/scenes/hub.tscn:311`) · W3 `WindBellSpots/B1`~`B8`(`modules/mystery_forest/scenes/hub.tscn:326`) · W1 0(짝 문서 표만 — `adventure_island.md:230`) · W4 0(짝 문서에도 자리 없음) | Core: 허브 선택 필드 · 검증 · 저장 · 통계 · 업적 조건 · 월드 8개 보너스(코인 30 — GAME_DESIGN §7.4 `:603`) · 허브 보기·줍기 · HUD 수 · 메시 · 소리 / 모듈: W1·W4 마커 새로 · 마커 이름 하나로(G-1′) | M(Core) + S×4(모듈) |
| 9 | 보코 상태 화면 | UI-006 · PROG-006~010 | UI_UX_SPEC §2.1 #6 · WF-12 | 없음. `ProgressionService.get_profile_summary()`(`progression_service.gd:221`)만 있음 | 화면 + 탭 4(나의 기록 · 꾸미기 · 업적 · 모음) + 3D 미리보기(SubViewport `own_world_3d`) + 구매 확인 + 입구 2곳 | L |
| 10 | 효과음 | PLAY-021 · UI-806 · BRAND-014 | GAME_DESIGN §10.1·§10.2 · UI_UX_SPEC §6.14(`:961`) | 키 16(`core/data/assets/asset_keys.json:142-157`) · 효과음 표(`audio_manager.gd:27-45`) · 탐험(`presentation/explore/explore_sfx.gd`) · 편집기(`presentation/editor/editor_sfx.gd`) · 보상 별(`reward_screen.gd:675`) | 퍼즐 보드 사건 → 소리(`audio_manager.gd:135-137` 빈 함수) · 새 키 ≈ 31(B.3 · C.1) · 이름 어긋남 `core.sfx.ui_press`(UI_UX_SPEC §6.14) ↔ `core.sfx.ui_tap`(코드) | L |
| 11 | 음악 | PLAY-021 · ARCH-019 | GAME_DESIGN §10.3(6곡 · 적응형 2레이어) · DATA_MODEL `theme.music` · ARCHITECTURE §5.15 | 신호만(`audio_manager.gd:140-147`) · 4월드 `theme.music = null` · `theme.ambience = null` | 곡 · 교차 페이드 · 화면별 곡 고르기 · `core.music.*` 키 | M~L |
| 12 | 창 떠나면 소리 끄기 | (설정 — SAVE-002) | DATA_MODEL §12.4 | Master 음소거만(`audio_manager.gd:149-151`) · 설정 숨김(`presentation/menus/settings/settings_screen.gd:15-17`) | 연결 · 스위치 보이기 | S |
| 13 | 캐릭터 애니메이션 | CHAR-002~009(P2 완료) · UI-016 | GAME_DESIGN §3.3 · §3.4 | 8상태 전부(`presentation/characters/character_rig.gd:10` · `procedural_rig.gd:11-16`) · 실패 종류 5(`procedural_rig.gd:719`) | 다듬기: ★★★ 마지막 포즈 · 8초 두리번 · 꾸미기 움직임(망토 · 바람개비 · 탱글이) · 새 블록 카드 그림(`presentation/editor/new_block_card.gd:10`) · 끊김 측정 기록(UI-016) | M |
| 14 | 튜토리얼 | PROG-021 | GAME_DESIGN §8.3·§8.4 · UI_UX_SPEC §5.12 | 진행 · 코치 · 건너뛰기 · 한 번만(`presentation/editor/tutorial_director.gd:1-12`) | **다시 보기**(배움 노트 탭 — WF-13, REQ-PROG-021 "건너뛰기·다시 보기") | S |
| 15 | 힌트 | PROG-018·019·903 | GAME_DESIGN §8.1·§8.2 · UI_UX_SPEC §6.10 | 1~3단계 · 함께 풀기(P5-E2 — `presentation/hud/hint_card.gd:1-7`) · 반복 실패 줄(`presentation/hud/failure_panel.gd:6`) | 🔊 읽어 주기 단추 · `core.sfx.hint_open` 소리. 나머지 완료 | S |
| 16 | 배움 노트 | UI-010 · PROG-022 · PLAY-006 | WF-13 · UI_UX_SPEC §2.1 #10 | 퍼즐 📖 단추는 화면이 등록되면 켜짐(`presentation/editor/top_bar.gd:216` · `coding_editor_screen.gd:547`) · 블록 `help` 문장 30 | 화면 + 탭 5(블록 사전 · 배운 것 · 탐험 일지 + 🎬 이야기 다시 보기 · 어른을 위한 설명 · 튜토리얼 다시 보기) · `core.learn.*` 약 24키 | L |
| 17 | 보호자 공간 | PLAY-006 · SAFE-803 | WF-11 §2 · GAME_DESIGN §7.10 · UI_UX_SPEC §10.4 | `SaveManager.reset_progress()` 본체(`core/application/save/save_manager.gd:308`) · `core.parent.*` 4키 | 화면 · 2초 꾹 입구 · 3초 꾹 + 확인 지우기 · 진행 요약(`stats.play_time_sec` — **쓰는 곳 없음**) · 섬 정보 · 저장 위치 글 | M |
| 18 | 쉬어 가기 안내 | SAFE-803(D-110) | GAME_DESIGN §7.10 · DATA_MODEL §12.4 | 설정 필드만(`core/domain/save/settings_data.gd:46`) | 플레이 시간 재기 · 카드(퍼즐 실행 중엔 미룸) | S |
| 19 | 읽어 주기 | UI-809(D-110) | UI_UX_SPEC §1.6-4(`:128`) · U-UX-14 | 설정 필드만(`settings_data.gd:34`) | OS 음성 포트(ADR-0025 — 새 포트 + 플랫폼 어댑터) · 🔊 단추(미션 · 힌트 · 실패) · 음성 없으면 숨김 · 네트워크 0 | M |
| 20 | 고대비 | (PRD 행 없음 — D-086 RB-06으로 P6) · UX-R11 · UX-H13 | UI_UX_SPEC §7.1(`:1087`) · §8 | 없음(`presentation/ui/theme/theme_options.gd:3-4`) · 설정 숨김 | 토큰 · 테마 · 스위치 · 대비 ≥ 7:1(UX-A05) | M |
| 21 | 색 무늬 | UI-801(Should — OD-17로 채택) | UI_UX_SPEC §7.2 · §8 | 설정 숨김(`settings_screen.gd:16-17`) | 블록 왼쪽 띠 · 목표 칩 무늬(Q-PB-12) | S |
| 22 | 클릭 이동 | (OD-11 채택 — D-073) | GAME_DESIGN §4.1 · WF-04 · UI_UX_SPEC §8 "마우스만으로" | 클릭 = 말 걸기만(`world_hub_controller.gd:37` "걷는 클릭 이동은 OD-11 P6") | 바닥 클릭 → 걷기(`presentation/explore/stuck_watchdog.gd` 재사용) | M |
| 23 | 길 안내 곡선 · 동전 원판 | (D-086 · D-088) | WF-04 · GAME_DESIGN §7.5 | 바닥 반짝이 길(`explore_hud.gd:6`) | 곡선 · 납작한 동전 메시 | S |
| 24 | 미션 시작·끝 컷신 · NPC 대화 훅 실사용 | PLAY-008·015 · MOD-007·008 | MODULE_SYSTEM §6.2 표(`:1200-1202`) · ARCH §13 P6 행(`:3297`) | 필드 읽기(`core/domain/module/world_definition.gd:263-264` · `npc_definition.gd:13`) · 대화 훅 연결(`presentation/hud/dialogue_box.gd:9`) · 4월드 모두 안 씀 | 미션 컷신을 Core가 부르는 곳 · "실사용" = 모듈 스크립트(G-1′ — Q-PB-8) | S + S(선택) |
| 25 | 편집기 다듬기(P5 미룸) | UI-022 | PHASE5_REPORT §7 | — | 긴 프로그램 배치(M) · 칩 말풍선 R-1·R-3(S) · 변수 칩 이름 키보드(S) · 목표 요약 양(`top_bar.gd:33,39` — S) · Backspace = `ui_back`(Q-PB-13) | M |
| 26 | 다시 보여 주기(OD-15 c) | BLOCK-903(Could) | UI_UX_SPEC §6.12(`:947`) · U-UX-16 | 즉시 실행의 평가 없는 길(`RunReport.exploration` — DATA_MODEL §10.8) | 보상 화면 🎬 · 평가·보상·통계 없는 재생(Q-PB-7) | S |
| 27 | `tile_style` 무늬 | (D-095 Q-P5-16) | DATA_MODEL §7.12 · `core/data/presentation/presets.json` | 값 4개(grass · metal · forest · space) · **그리는 곳 0**(`presentation/` grep 0) | 타일 윗면 무늬 4종(퍼즐 · 허브 바닥) | M |
| 28 | `core.cos_acc_tangly` 모양 | (D-095 Q-P5-14) | GAME_DESIGN §7.6 | 지급 기록(`modules/space_adventure/world.json`) | 메시 · 어깨 위 둥실 | (#6에 포함) |
| 29 | W4 s12 다시 만들기 | (PHASE5_REPORT §7 — D-109 ⑤) | PHASE5_NOTES_C5 Q-C5-6 · `space_adventure.md` 4.12절 | 함수·논리 없이 10블록 ★2로 풀림 | 덫 칸 + `interact`·`if` 한도 + par·기준 해답 다시 계산 + 짝 문서(G-1′) | M |
| 30 | `module.discover_ms` 로그 | (MODULE_SYSTEM §11.1 v0.7.16) | MODULE_SYSTEM §11.1(`:1553`) | 개수만 로그 | 제품 로그 한 줄 | S |
| 31 | 대본 `tap_blocked` → ④ not_found | — (D-105 Q-I2-2) | NOTES_I2 6절 | — | #25 R-1 고친 뒤 도구 한 줄 | S |
| 32 | `ui_tour.gd` 데이터 구동 | — | NOTES_D O-2 | W1에 묶임(`presentation/app/debug/ui_tour.gd`) | 월드 데이터에서 + P6 새 화면 | S~M |
| 33 | en "Find a friend with !" | BRAND-013 | PHASE5_REPORT §9-3 | `localization/en/explore.json:12` | 문장 고침(사람 확인과 함께) | S |
| 34 | 숲섬 허브 큰 버섯 흰 점 | BRAND-016 | PHASE5_REPORT §9-1 | `presentation/procedural/lowpoly_forest.gd` | 사람 확인 뒤 모양 고침 | S |
| 35 | 허브 놀이 요소(탈 컨베이어 · 낮은 중력 · 실시간 칠판) | — (GAME_DESIGN 기획, 원문 요구 아님) | D-094 ② | 컨베이어 보이기만(`lowpoly_factory.gd:339`) · 칠판 글자 없음(`lowpoly_space.gd:343`) | 물리 · 허브 연출 | L(합) — **권장 P6 밖**(U-1) |

### A.3 PRD Phase 6 REQ 29개 ↔ 위 표

PRD 단계 열이 `P6`인 행(`docs/PRD.md` 단계 열 grep — "P6 (추정)" 3개 포함):

| REQ | 요지 | 위 표 # | 메모 |
|---|---|---|---|
| BRAND-014 | 성공 때 애니·효과음·보상 연출 | 2 · 10 · 13 | 플레이테스트 문항 = 판정 불가(D-110) |
| PLAY-006 | 부모 동반 | 16 · 17 | 보호자 동반 세션 = 판정 불가 |
| PLAY-018 · 019 | 성취감 · 학습 효과 | 1~9 | 관찰·퀴즈 = 판정 불가 |
| PLAY-021 | 효과음·배경음·음량 저장 | 10 · 11 · 12 | "월드별 배경음" = 4월드 곡 필요 |
| PROG-001 | 계속 도전하고 싶은 구조 | (설계 있음 — GAME_DESIGN §5.5 · §7) | '또 하고 싶다' 응답 = 판정 불가 |
| PROG-008 · SAVE-007 | 꾸미기 · 캐릭터 설정 저장 | 6 · 9 | 통합 시험 "탐험·퍼즐 모두에 반영" |
| PROG-009 | 수집 아이템 | 3 · 7 · 8 | |
| PROG-010 | 업적 + 알림 + 저장 | 4 · 5 | |
| PROG-016 | 문제 해결 과정 | 3 · 16(탐험 일지) | 정의는 GAME_DESIGN §7.2 ④에 있음 |
| PROG-019 · 903 | 힌트 단계 | 15 | 대부분 P5에 끝남 |
| PROG-021 | 튜토리얼 + 다시 보기 | 14 · 16 | |
| UI-006 · UI-010 | Character Status · Learning Guide | 9 · 16 | |
| UI-016 | 부드러운 애니메이션(측정 기록) | 13 | P6-M 측정 |
| UI-022 | P4 UX '상' 100% 해결 | 25 + 게이트 | '상' 목록 자체는 P6-PA 몫 |
| ARCH-019 | AudioManager | 10 · 11 · 12 | |
| SAFE-803 | 쉬어 가기 | 18 | D-110 채택 |
| UI-804 | 번쩍임 ≤ 3회/초 | (새 연출 전부 — 레벨 업 · 업적 · 바람방울) | 효과 목록 리뷰 |
| UI-805 · 806 · 808 | 움직임 줄이기 · 소리 없이 · 단축키 | 있음(P3·P4) | 새 연출이 `reduce_motion`을 따르는지 · 소리마다 화면 짝 |
| UI-809 | 읽어 주기 | 19 | D-110 채택 |
| PROC-161~164 | 게이트 | — | P6-PA 몫 |

---

## B. 데이터 · 저장 영향

### B.1 저장(`boko.save` v1) — **스키마 버전을 올리지 않아도 된다**

| 기능 | 쓰는 저장 위치 | 지금 | 바뀌는 것 | 근거 |
|---|---|---|---|---|
| 꾸미기 사기 · 입기 | `wallet.coins` · `inventory.cosmetics_owned` · `character.equipped` | 필드 있음 · 검증 있음(장착 = 가진 것 안, `DATA_MODEL.md` §12.3) | **쓰기 길만 새로**(구매 = 코인 줄고 소유 늘기 — 한 번의 저장 쓰기 안에서). 형식 그대로 | M-1(선택 필드도 아님 — 기존 필드) |
| 업적 | `achievements` · `stats.*` | 필드 있음 | 값만 더 채움 | 같음 |
| 보석 id · 쓴 블록 | `progress.stages[].gems_collected` · `stats.gems_collected_total` · `stats.blocks_succeeded_with` | 필드 있음 · 안 채움 | 채움 | 같음 |
| 바람방울 | **새 선택 필드** `progress.worlds[id].hub_collectibles`(Array) · `stats.hub_collectibles_total` | 없음 | U-DM-18 제안 그대로(`DATA_MODEL.md:1990` "선택 필드 — 버전 불변") | M-1 · R-5(모르는 키 보존 — 0.2.2 빌드가 0.3.0 저장을 읽어도 지우지 않음) |
| 플레이 시간 | `stats.play_time_sec` | 예시에만 있음(§12.2) · 쓰는 곳 없음 | 채움(보호자 요약 · 쉬어 가기) | 같음 |
| 튜토리얼 다시 보기 | `ui_state.seen_tips` | 있음 | **바꾸지 않는다**(다시 보기는 기록을 지우지 않고 그 판만 띄움 — 추측 권장) | — |
| 설정 4개(고대비 · 읽어 주기 · 쉬어 가기 · 창 떠나면 소리 끄기) | `settings.json` | 필드 · 기본값 전부 있음(`settings_data.gd:19,32-35,46`) | 없음 | — |
| 진행 처음부터 | `slot_1.reset-<t>.json` 보관 → 새 저장 | `reset_progress()` 본체 있음 | 화면만 | ARCH `:1827` |

- **v2가 필요해지는 경우(경계)**: 필드 이름·뜻·구조를 바꾸거나 필수 필드를 더하면 ADR-0007 · DATA_MODEL §12.5 M-1~M-6대로 `core/domain/save/migrations/save_v1_to_v2.gd` + `SaveMigrator.standard_steps()` 등록(`core/domain/save/save_migrator.gd:5,16`) + `tests/fixtures/saves/v2/` 견본 영구 보관이 필요하다. **P6 계획은 선택 필드만 더하는 것으로 묶는 것을 권장**(Q-PB-6). 그래도 새 선택 필드가 든 `tests/fixtures/saves/v1/` 견본 하나는 더한다(옛 빌드가 모르는 키를 보존하는지 — R-5).
- 레벨 보상 꾸미기 4종(`core.cos_acc_flag` 등)은 P4부터 저장에 id만 쌓여 있다(D-076). 카탈로그가 같은 id로 들어오면 **옛 저장에 그대로 나타난다** — 이전 없이 되지만, 그 견본으로 시험할 것.
- 읽기 전용 저장(M-5 — 더 새 게임이 쓴 파일)에서는 **사기 · 입기 · 바람방울 줍기를 막아야** 한다(쓰기 길이 새로 생김 — 위험 E-7).

### B.2 Core 데이터 · 문장

| 파일 | 상태 | P6 |
|---|---|---|
| `core/data/progression/cosmetics.json` | 없음(DATA_MODEL §11 표에 이름만) | 23종(기본 2 + 상점 11 + Core 보상 6 — 모듈 모자 4는 각 world.json에 이미 있음). `visual.key` = Core 자산 키, `icon` = `res://` 경로(Core 데이터만 허용 — DATA_MODEL §1.6) |
| `core/data/progression/achievements.json` | 없음 | Core 20 + (채택 시) `core.ach_bells_all` 1 = 21. `core.ach_gems_all`의 `count` = **44**(지금 콘텐츠 — W4 s12를 고치면 다시 셀 것) · `core.ach_three_stars_all` = 44 스테이지 |
| `core/data/learning/categories.json` | 있음 | `core.learn.<category>.title·kid·parent·question` 키 연결(6 × 4 = 24) |
| `core/data/assets/asset_keys.json` | 145키 | 메시 ≈ 9(꾸미기 7 · 바람방울 1 · (선택) fx 1) · 소리 ≈ 31 · 음악 ≈ 6 |
| `localization/{ko,en}/*.json` | 파일마다 이름 공간 `core`, 폴더 안 `*.json`을 자동으로 읽음(`core/infrastructure/data/core_data_loader.gd:43`) | **새 파일을 작업자마다 따로 만들면 등록 없이 읽힌다** → 공유 파일 충돌을 피하는 길(D.3). 양(추측): 꾸미기 이름 23 · 업적 이름·설명 50 · 배움 24 · 화면 글 ≈ 80 → 약 180키 × 2언어 ≈ 360문장 |

- 문장 길이 범주(UI_UX_SPEC §1.3 — 꾸미기 이름 8/18 · 업적 이름 12/28 · 설명 30/64)는 이미 정본에 있다(v0.4.11). `tools/development/text_limits.json`에 그 범주가 있는지 단계 0에 확인(추측 — 이번에 열어 보지 않음).

### B.3 모듈 스키마 변경 → MODULE_SYSTEM · 검증기 · 스키마 내보내기

| 변경 | 종류 | 정본 | 검증기 | 비고 |
|---|---|---|---|---|
| `hub.collectibles[{collectible_id, marker, coins}]` | 새 선택 필드(world.json) | DATA_MODEL §8.2 HubSpec · U-DM-18 해소 | 마커 존재(허브 씬) · id 유일 · coins ≥ 0 · 월드당 개수 | W3 "셋은 안개가 걷힌 구역 안"(`mystery_forest.md:102`) · W1 "m03 다리가 이어져야 가는 섬에 1개"(GAME_DESIGN `:340`)이므로 **선택 `visible_when`(UnlockSpec)도** 필요(Q-PB-6, 추측) · 월드 8개 보너스 코인 칸(`all_bonus_coins` 같은 이름 — 추측) |
| 업적 조건 `hub_collectibles_total` | 조건 종류 추가(12 → 13) | DATA_MODEL §11.3 | `AchievementDefinition.CONDITIONS`(`achievement_definition.gd:9-15`) | Core 조건 — 모듈도 쓸 수 있게 됨 |
| `theme.music` 값 | 필드는 이미 있음(`DATA_MODEL.md:1201`) | — | 값이 `core.music.*`이면 자산 키 대조 | 값만 바꾸는 것(G-1′) |
| `missions[].intro_cutscene` · `outro_cutscene` · `npcs[].dialogue_hook` | 필드 이미 있음 | MODULE_SYSTEM §6.2 | 있음 | Core 호출만 새로(A.2 #24) |

- 모르는 키는 경고 후 무시한다(`F_UNKNOWN_FIELD` W — `MODULE_SYSTEM.md:291`, `core/domain/module/schema/schema_reader.gd:126`). 그래서 **모듈 PR을 Core보다 먼저 넣으면 바람방울이 조용히 사라지고 CI 경고 수가 바뀐다**(P5 게이트 M3 `warnings=1`). 순서 = Core 0.3.0 → 모듈 G-1′.
- JSON Schema 내보내기(OD-27 (c) · MT-165)가 있으므로 `docs/module-system/schema/**` 생성물을 같은 PR에서 다시 만든다.

### B.4 4월드 모듈 데이터에 닿는 것 → 모두 **G-1′(모듈 수정 PR — MODULE_SYSTEM §10.3 `:1522`)**

| 월드 | 바람방울 마커 8 + `hub.collectibles` | `theme.music` | 그 밖 | `minimum_core_version` |
|---|---|---|---|---|
| W1 `adventure_island` | `scenes/hub.tscn` 마커 8 **새로**(자리는 짝 문서 `:230` 표) · world.json | `core.music.*`(Q-PB-2) | (선택) NPC 대화 훅 실사용 1개(Q-PB-8 — `modules/*/scripts/**` = Queen 승인) | 0.1.0 → 0.3.0 |
| W2 `robo_factory` | 마커 **이미 8**(`Bell01`~`08`) → 이름만 맞춤 · world.json | 같음 | — | 0.2.1 → 0.3.0 |
| W3 `mystery_forest` | 마커 **이미 8**(`WindBellSpots/B1`~`B8`) → 이름만 맞춤 · world.json(안개 구역 3개 — `visible_when`) | 같음 | — | 0.2.0 → 0.3.0 |
| W4 `space_adventure` | 마커 8 **새로**(짝 문서에 자리 표도 없음 — 설계부터) · world.json | 같음 | **s12 다시 만들기**(A.2 #29 — 보드 · 한도 · par · 기준 해답 · 힌트 · 짝 문서) | 0.2.2 → 0.3.0 |

- 각 PR = `modules/<id>/**`만 · `module_version` 올림 · `check_core_untouched.sh --modify` PASS · CU 목록(`tools/ci/check_core_untouched.json`)에 줄 추가(이 줄은 P6-PA가 정함). 짝 문서 PR(`docs/game-design/worlds/<id>.md`)은 따로.
- 바람방울은 **걸어서 닿는 자리**여야 한다(막힘 감시 · 충돌). W2 m03 · W3 안개처럼 숨기기·드러내기 소품과 겹치지 않게(추측).
- 콘텐츠 작업자는 단계 1 첫날부터 **가지에서** 마커 자리 · s12 설계를 하고, 병합은 Core 0.3.0 태그 뒤(P5 단계 2 방식).

### B.5 Core 버전

- **동결 규칙은 P5 한정이다**: MODULE_SYSTEM §10.3 동결 규칙 1~5(`:1530-1536`)는 "Phase 5"·"Core 0.2.0" 문장으로 묶여 있다. P5 뒤 Core에 대한 규칙은 ARCH §12(`:3240`) — MINOR = "블록·메커닉·목표 종류 추가 등 하위 호환 기능" · PATCH = 버그 수정 — 과 G-1(추가)·G-1′(수정)뿐이다. **P6에 Core를 바꾸는 것 자체를 막는 규칙은 없다**(추측 아님 — 문장 대조).
- P6 Core 변경은 새 조건 종류 · 새 선택 필드 · 새 화면이라 **MINOR → 0.3.0**이 맞다(ARCH §12). 지금 `CORE_VERSION = "0.2.2"`(`core/domain/common/core_info.gd:6`), `project.godot:14`와 같아야 한다(시험).
- 모듈이 `minimum_core_version` 0.3.0을 쓰려면 그 전에 Core가 0.3.0이어야 한다(0.x 동안 `C ≥ M` — DATA_MODEL §9.3). → **P5와 같은 두 걸음**(Core 단계 → 통합 → 0.3.0 태그 → 모듈 G-1′) 권장(Q-PB-1). 0.3.0 뒤 고침은 0.3.x PATCH로 보고.

---

## C. 자산

### C.1 소리

**지금 있는 것**

- 파일: Kenney CC0 팩 4개에서 19개(`assets/audio/sfx/kenney_*` — 발소리 5 · 착지 · 인터페이스 10 · 징글 4 · 점프 1) + 발소리 묶음 `assets/audio/sfx/foot_grass.tres`. 모두 `assets/THIRD_PARTY.md` 행 있음(PS-T08이 `assets/**` 전부를 대장과 대조 — `THIRD_PARTY.md:3-5`). `assets/animations/` · `assets/characters/` · `presentation/effects/`는 비어 있다.
- AudioManager(`presentation/audio/audio_manager.gd`): 버스 Master · Music · Sfx · Voice를 실행 중에 만듦(버스 배치 파일 없음) · 효과음 풀 8 · 효과음 표(재생 음량 · 시작 위치) · 미리 듣기 · 모든 버튼 누름 → `ui_tap`. **빈 것**: `play_for_events`(`:135-137`) · `play_music`/`stop_music`(신호만 `:140-147`) · `set_focus_muted`(Master만 `:149-151`).
- 시험: `tests/unit/presentation/audio/test_sfx_levels.gd`가 **어떤 AudioStream이든** 재생기로 풀어 피크 ≤ −6 dBFS · 앞 무음 ≤ 20 ms를 잰다(`:66-82`) → WAV도 같은 시험을 탄다. `tests/unit/presentation/procedural/test_core_sfx_keys.gd`가 키 ↔ 대장을 본다.

**필요한 것(GAME_DESIGN §10.2 · §10.3 대조)**

| 묶음 | 키(새) | 수 |
|---|---|---|
| 실행 제어 | `run_start` · `step` · `stop` · `reset` | 4 |
| 월드 발소리 | `foot_metal` · `foot_moss` · `foot_panel` | 3 |
| 보드 사건 | `turn` · `bump` · `fall` · `cloud_puff` · `splash` · `pickup_gem` · `coin` · `pickup_item` · `switch` · `bridge_extend` · `door_open` · `door_locked` · `device_on` · `conveyor` · `deliver` · `nothing` · `goal` | 17 |
| 진행 · UI | `level_up` · `achievement` · `unlock_world` · `equip` · `hint_open` · `wind_bell` | 6 |
| NPC 옹알이 | `npc_voice`(하나 + 음높이 — `npc_voice_<id>`를 Core 키로 두면 Core에 모듈 NPC 이름이 들어감 → R-8과 부딪힘, 추측) | 1 |
| 음악 | 타이틀·월드맵 · W1 · W2 · W3 · W4 · 엔딩 | 6곡(2레이어면 12 스템) |

**만드는 방법(권장 — Q-PB-4)**

- **효과음 = 자체 합성**: 이 기기에는 오디오 도구가 없으므로 **Python 표준 라이브러리(`wave` · `math` · `struct`)만 쓰는 합성기**를 `tools/development/audio/`(새)에 두고 `.wav`를 만든다. 시드 · 매개변수를 스크립트에 고정해 다시 만들 수 있게 한다(결정적). Godot은 WAV를 가져오면서 압축할 수 있다(추측 — 4.x의 WAV 가져오기 압축 선택지, 단계 0에 실제로 확인). 자체 제작 경로 접두어(예: `assets/audio/sfx/boko_synth/`)를 `THIRD_PARTY.md` "자체 제작" 표에 **단계 0에 미리** 연다(P3 D-058 방식).
- **부족분 = CC0 보충**: 이미 있는 Kenney 팩에서 먼저 고른다(새 내려받기 없이). 새로 받으면 개발 중에만 · 팩 `License.txt` 동봉 · 대장 행(D-110 · D-013).
- **음악 = CC0로 시작**: OGG를 받아 `assets/audio/music/`(Core 자산)에 둔다. **모듈 폴더에 두지 않는 것을 권장** — 서드파티 대장 시험(PS-T08)은 `addons/**`·`assets/**`만 보고, 모듈 manifest에는 라이선스 칸이 없다(조사 — `modules/adventure_island/manifest.json`). 월드는 world.json `theme.music = "core.music.<이름>"`으로 부른다(G-1′ — B.4).
- **적응형 2레이어**(GAME_DESIGN §10.3 — 편집 중 차분 · 실행 중 신남): CC0 곡은 보통 스템이 없다(추측) → 한 곡 + 실행 중 음량·필터만 바꾸는 것으로 줄이고 정본에 적기를 권장(Q-PB-3 — 원문 요구가 아니라 GAME_DESIGN 기획이므로 사용자 축소 승인 대상 아님, 추측).
- 곡 고르기: AudioManager가 GameManager 경로 신호(`route_requested` · `state_changed` — `core/application/game/game_manager.gd:16-17`)를 듣고 그 월드의 `theme.music`을 튼다(추측 설계) → 허브 · 장면 관리자 파일을 고치지 않아도 된다(공유 파일 줄이기).

### C.2 애니메이션

- 원문 §5.1 8상태(걷기 · 달리기 · 회전 · 점프 · 상호작용 · 성공 · 실패 · 대기)는 **P2에 다 있다**: 계약 `presentation/characters/character_rig.gd:10`(`STATES`) · 구현 `procedural_rig.gd:11-16`(길이표 · 반복/한 번 상태) · 실패 종류 fall·void·water·fuel·limit(`:719`) · 상호작용 "할 것 없음"(`:672`). 교체 구조 = ADR-0010(리그 파일 하나 교체 — GLB `anim_map`은 미래).
- P6 다듬기 후보(GAME_DESIGN §3.3 대조, 조사 시점 코드에 없음): ★★★ 마지막 포즈("주머니에서 블록 불꽃") · 8초 입력 없을 때 두리번 1회 · 꾸미기 움직임(망토 펄럭 · 바람개비 회전 · 탱글이 둥실 — §7.6) · 금빛 보코 금속성 0.3 · 새 블록 카드 움직이는 그림 + "NEW" 리본(`new_block_card.gd:10`) · 레벨 업 · 업적 · 바람방울 반짝(`core.fx.*` — 번쩍임 ≤ 3회/초, UI-804) · 길 안내 곡선. 모두 `reduce_motion` 대체 규칙(UI_UX_SPEC §7.7)을 따라야 한다.

### C.3 꾸미기 메시 · 아이콘

| 카탈로그(GAME_DESIGN §7.6) | 생성기 · 키 |
|---|---|
| 있음(11): `hat_explorer` · `hat_straw` · `hat_captain` · `hat_leaf` · `hat_gear` · `hat_mushroom` · `hat_bubble` · `outfit_scarf` · `outfit_glasses` · `acc_flag` · `acc_cape` | `lowpoly_cosmetics.gd:33-401` · `asset_keys.json` `core.mesh.*` |
| 몸 색(5): coral · lavender · ocean · berry · gold | 메시 없음(색) — gold만 금속성 0.3 필요 |
| **없음(7)**: `outfit_bowtie` · `outfit_star_vest` · `acc_pinwheel` · `acc_lantern` · `acc_kite` · `hat_crown` · `acc_tangly` | 새 생성기 + 키 + 예산 행(`tests/performance/budgets.json`) |
| 바람방울 | 새 `core.mesh.wind_bell`(추측 이름) |

- 아이콘: 꾸미기 23 중 Core 19(모듈 모자 4는 모듈 PNG 있음 — `modules/adventure_island/assets/ui/cos_hat_leaf.png`) · 업적 Core 20~21. **자체 제작 SVG**(블록 아이콘 30개와 같은 길 — `THIRD_PARTY.md` 자체 제작 표)를 권장. 새 접두어(예: `assets/ui/icons/cosmetics/` · `assets/ui/icons/achievements/`)는 단계 0에 미리 연다.
- 규칙(§7.6): 모자는 앞으로 튀어나온 요소(방향 단서) · 높이 ≤ 0.35 m · 몸 색은 네 월드 `tile_top`과 명도 차 ≥ 25 %. 독자 IP: 왕관 · 선장 모자 · 거품 헬멧 실루엣(R-β · 사람 확인).

---

## D. 작업 분해 제안

### D.1 원칙 (P5에서 배운 것)

1. **Core MINOR 한 번 → 통합 → 태그 → 모듈 G-1′**(P5 D-099·D-100). P6는 P5와 달리 일 대부분이 Core 쪽(화면 · 소리 · 접근성)이고 모듈 변경은 작다.
2. **실제 셸 대리 점검을 태그 전에**: P5는 동결 뒤 대리 점검이 Core 결함 CD-1~CD-4를 찾아 PATCH 0.2.1 · 0.2.2가 생겼다(D-101 · D-102). P6는 단계 1.5(I0) 안에 대리 점검 한 바퀴(상점 · 장착 · 업적 · 새 화면 포함)를 넣는다.
3. **창 모드 · xx 의사 로캘을 일찍**(D-090 · P5 CD-5 끝 화면 xx 넘침). 새 화면 셋 · 고대비 · `large` 글자는 넘침 위험이 크다.
4. **화면 시험은 그려진 값 · 목적지 · 키보드 길을 본다**(R-β — P4 변이 34 중 26 생존). 상점 구매 · 장착 반영 · 업적 알림 · 보호자 꾹 누르기 · 읽어 주기 단추에 그대로.
5. **같은 단계에서 같은 파일 두 작업자 금지**(D.3). 문장은 **작업자마다 새 로캘 파일**(B.2 — 자동 등록).
6. **module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다**(R-8). 음악 · NPC 옹알이 · 바람방울은 데이터 구동.
7. **외부 내려받기는 소리 작업자 한 명만**(D-110 — 개발 중에만, 대장 기록). 다른 작업자는 네트워크를 쓰지 않는다.

### D.2 단계 · 작업자 · 범위 · 소유

| 단계 | 작업자 | 범위 | 소유(glob) | 크기 |
|---|---|---|---|---|
| 0 | Queen + **P6-S 계약** | D.5 계약 목록 반영 · 정본 판 올림 · 스텁 | 정본 `docs/{architecture,module-system,game-design,quality}/**` · 스텁 `core/application/game/game_state.gd`(Overlay 값) · `core/application/ports/speech_port.gd`(새, 추상) · `core/domain/stage/stage_result.gd`(필드 이름만) · ProgressionService 새 메서드 시그니처 · `assets/THIRD_PARTY.md`(자체 제작 접두어만) | S~M |
| 1a | **P6-PR 진행 Core** | `cosmetics.json` · `achievements.json` + 읽기·조립 · 사기·입기·벗기·장착 꼴(loadout) API · 업적 평가(스테이지 밖 — 바람방울 · 실행 시작) · StageResult 보석·블록 · 바람방울 저장·통계·조건 · 플레이 시간 · `hub.collectibles` 파싱·검증·스키마 내보내기 · 꾸미기·업적 문장 | `core/domain/progression/**` · `core/application/progression/**` · `core/domain/save/**` · `core/domain/stage/**` · `core/data/progression/**` · `core/domain/module/**` · `core/application/module/**` · `tools/module_validator/**` · `docs/module-system/schema/**` · `presentation/app/composition/composition_root.gd`(1a) · `localization/{ko,en}/{cosmetics,achievements}.json`(새) · `tests/fixtures/saves/v1/**`(새 견본) | L |
| 1a | **P6-SN 소리** | 합성 도구 · 효과음 ≈ 31 · CC0 음악 6 · 대장 · AudioManager(음악 교차 페이드 · 보드 사건 소리표 · 창 떠나면 소리 끄기 · 경로 신호로 곡 고르기) · 탐험·편집기 소리 호출 | `presentation/audio/**` · `assets/audio/**` · `assets/THIRD_PARTY.md`(1a) · `tools/development/audio/**`(새) · `presentation/editor/editor_sfx.gd` · `presentation/explore/explore_sfx.gd` · `core/data/assets/asset_keys.json`(**1a — 소리·음악 줄**) · `project.godot`(1a — 버스 배치가 필요하면) · `tests/unit/presentation/audio/**` | L |
| 1a | **P6-AR 아트 · 애니** | 꾸미기 메시 7 · 금빛 · 꾸미기 움직임 · 바람방울 메시 · fx · 애니 다듬기(C.2) · `tile_style` 무늬 · 동전 원판 · (사람 확인 뒤) 숲 버섯 · 아이콘 SVG ≈ 40 | `presentation/procedural/**` · `presentation/characters/**`(아래 `loadout_resolver.gd` 제외) · `presentation/puzzle/**` · `assets/ui/icons/{cosmetics,achievements}/**`(새) · `core/data/assets/asset_keys.json`(**1b — 메시 줄**, 1a엔 생성기·시험만) · `tests/performance/budgets.json` · `tests/unit/presentation/{procedural,characters}/**` | L |
| 1a | **P6-AX 접근성** | 고대비(토큰 · 테마 · UX-A05) · 색 무늬 · 읽어 주기(포트 구현 · OS 어댑터 · 가짜 · 🔊 위젯) · 설정 스위치 보이기(고대비 · 색 무늬 · 읽어 주기 · 창 떠나면 소리 끄기) · 번쩍임 목록 | `presentation/ui/theme/**` · `presentation/ui/widgets/**`(+ 새 `speak_button.gd`) · `core/application/ports/speech_port.gd` · `core/infrastructure/platform/**` · `presentation/menus/settings/**` · `presentation/ui/ui_manager.gd`(**1a**) · `localization/{ko,en}/settings.json` | M~L |
| 1a | **P6-ED 편집기 · 퍼즐 UI** | A.2 #25 전부 · 다시 보여 주기(#26 — 채택 시) · 🔊 위젯 끼우기(미션 · 힌트 · 실패) · 새 블록 카드 연출 | `presentation/editor/**`(`editor_sfx.gd` 제외) · `presentation/hud/{hint_card,failure_panel,mission_panel,board_overlay,overlay_marks}.gd` · `core/application/coding/**`(다시 보여 주기만) · `localization/{ko,en}/{puzzle,editor}.json` | M~L |
| 1b | **P6-CS 보코 상태 · 보상 연출** | WF-12 화면 · 3D 미리보기 · 구매 확인 · 레벨 업 연출 · 업적 토스트 대기열 · 장착을 탐험·퍼즐 보코에(`loadout_resolver`) · 월드맵 👕 | `presentation/menus/character_status/**`(새) · `presentation/menus/reward/**` · `presentation/menus/world_map/**` · `presentation/characters/loadout_resolver.gd`(새) · `presentation/ui/overlays/toast*` · `presentation/ui/ui_manager.gd`(**1b — 새 화면 등록**) · `core/application/game/game_manager.gd`(1b) · `localization/{ko,en}/{character,reward}.json` | L |
| 1b | **P6-LG 배움 노트 · 보호자 공간** | WF-13 다섯 탭(튜토리얼 다시 보기 · 이야기 다시 보기 포함) · WF-11 §2 · 쉬어 가기 카드 · 메인 메뉴 👪 · 일시정지 📖 | `presentation/menus/learning_guide/**`(새) · `presentation/menus/parent/**`(새) · `presentation/ui/overlays/break_reminder*`(새) · `presentation/menus/{main_menu,pause}/**` · `core/data/learning/**` · `localization/{ko,en}/{guide,learn,parent}.json` | L(둘로 나누면 M + M) |
| 1b | **P6-EX 탐험** | 클릭 이동 · 바람방울 보기·줍기·HUD 수 · 길 안내 곡선 · 미션 시작·끝 컷신 호출 · 탐험 HUD 👕 · en 허브 문장 | `presentation/explore/**`(`explore_sfx.gd` 제외) · `presentation/hud/{explore_hud,dialogue_box,cutscene_overlay}.gd` · `presentation/hook_host/**` · `localization/{ko,en}/explore.json` | M~L |
| 1a~1b | **P6-T 시험 준비 · 도구**(P6-PA와 합칠지 Queen) | 새 저장 견본 · 바람방울 든 견본 모듈 · W4 s12 탐색 도구 재사용 준비 | `tests/support/**` · `tests/fixtures/modules/**` · `tools/development/content/**` | M |
| 1~2 | **P6-C 콘텐츠(가지 — 첫날부터)** | B.4 표: 4월드 바람방울 자리 · `theme.music` · W4 s12 다시 만들기 · (채택 시) W1 대화 훅 | `modules/<id>/**`(월드마다 PR) · `docs/game-design/worlds/*.md`(짝 PR) · `docs/game-design/worlds/sim/**` | M |
| 1.5 | **P6-I0 통합 수정** | 단계 1 병합 뒤 headless + 창 + xx + **대리 점검 한 바퀴** → 어긋남 고침 → 0.3.0(`core_info.gd` · `project.godot` · CHANGELOG) → 태그 | 단계 1 소유 전부(이 단계 단독) · `localization/{ko,en}/ui.json` | M |
| 2 | P6-C **모듈 G-1′ PR** | W1 → W2 → W3 → W4 · `--modify` PASS · CU 줄 | 위와 같음 | — |
| 3 | **P6-D 자동 대리 점검** | 새 게임 → 4월드 끝 → 상점 · 장착 · 업적 · 바람방울 32 · 보코 상태 확인(REQ-PROC-161 꼴) · `ui_tour.gd` 데이터 구동 + 새 화면 · `tap_blocked` 승격 · 고대비 조합(UX-H13 판정 불가 해소) | `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` | M |
| 3 | (P6-PA가 정하는) 시험 작업자 | 게이트 시험 · 저장 7항목 · 예외 상황 | P6-PA 몫 | — |
| 4 | **P6-M 측정** | UI-016 끊김 · 보코 상태 3D 미리보기 비용 · 음악 메모리 · `module.discover_ms` 제품 로그(#30 — Core 한 줄은 단계 1 PR 몫으로 넣고 여기선 값만) | `docs/release/perf/**` · `tools/performance/**` | M |
| 5 | 반박 검토 R-α · R-β | E절 위험을 그대로 과녁으로(R-α: 저장 호환 · 구매 길 · 업적 이중 지급 · R-8 · 대장 · 훅 보안 · Core diff 정직성 / R-β: 새 화면 셋 · 고대비 · 읽어 주기 · 소리 없이 전체 흐름 · 움직임 줄이기 · 키보드만 · xx) | 읽기 전용 | — |
| 6 | 수정 라운드 + 정본 동기화 | Core 결함 → 0.3.x PATCH(보고) · 콘텐츠 → G-1′ | 지적별 | — |
| 7 | Queen + 사용자 | 게이트(P6-PA 판정표) → PHASE6_REPORT | — | — |

- **작업자 수**: 구현 13(S · PR · SN · AR · AX · ED · CS · LG · EX · T · C · I0 · D) + 측정 1(M) + 반박 검토 2. 단계 1 동시 최대 = 1a 5(PR · SN · AR · AX · ED) + C 가지 / 1b 4(CS · LG · EX · T). P5의 1a/1b와 같은 꼴.
- **합칠 수 있는 것**: T → P6-PA 쪽 작업자 · 다시 보여 주기 → ED(이미) · 업적 토스트 → CS(이미) · LG를 둘(배움 노트 / 보호자 공간 + 쉬어 가기)로 나누면 임계 경로가 짧아짐(추측).
- **뺄 수 있는 것(미룸 후보)**: 허브 놀이 요소(#35) · 적응형 2레이어 · 대화 훅 실사용 콘텐츠 · 다시 보여 주기 · 색 무늬.

### D.3 공유 파일 소유자 (단계마다 한 명)

| 파일 | 0 | 1a | 1b | 1.5 | 2 | 6 |
|---|---|---|---|---|---|---|
| `core/data/assets/asset_keys.json` | S(이름 표 — 정본 문서에만) | SN(소리·음악 줄) | AR(메시 줄) | I0 | — | 배정 |
| `assets/THIRD_PARTY.md` | S(자체 제작 접두어) | SN | (AR는 S가 연 접두어만 — 대장 손대지 않음) | I0 | — | 배정 |
| `project.godot` | — | SN(버스 배치 필요 시) | — | I0(버전) | — | Queen |
| `presentation/app/composition/composition_root.gd` | — | PR(AX 포트 연결은 요청) | (요청 → I0) | I0 | — | 배정 |
| `presentation/ui/ui_manager.gd` | — | AX(테마 적용) | CS(새 화면 등록 — LG는 요청) | I0 | — | 배정 |
| `core/application/game/game_state.gd` · `game_manager.gd` | S(Overlay 값 스텁) | — | CS(LG는 요청) | I0 | — | 배정 |
| `presentation/explore/world_hub_controller.gd`(1,388줄) | — | — | EX(CS 장착 한 줄 · SN 소리는 요청) | I0 | — | 배정 |
| `presentation/puzzle/puzzle_stage.gd` | — | AR | AR(CS 장착 한 줄 요청) | I0 | — | 배정 |
| `presentation/editor/coding_editor_screen.gd`(1,563줄) | — | ED | ED | I0 | — | 배정 |
| `presentation/hud/explore_hud.gd` | — | — | EX(CS 👕 요청) | I0 | — | 배정 |
| `presentation/menus/world_map/**` | — | — | CS(LG 📖 요청) | I0 | — | 배정 |
| `presentation/menus/settings/**` | — | AX | (LG 👪 입구 요청 → I0) | I0 | — | 배정 |
| `presentation/menus/reward/**` | — | — | CS(ED 🎬 요청) | I0 | — | 배정 |
| `localization/{ko,en}/ui.json`(공용 통) | — | — | — | I0만 | — | 배정 |
| `localization/{ko,en}/<새 파일>.json` | S(파일 이름 예약) | 각 작업자 | 각 작업자 | I0 | — | 배정 |
| `core/domain/save/**` · `core/domain/module/**` · 검증기 · 스키마 생성물 | S(스텁) | PR | — | I0 | — | 배정 |
| `tests/performance/budgets.json` | — | AR | AR | I0 | — | 배정 |
| `tools/development/text_limits.json` · `i18n_check_rules.json` | S(새 범주 확인) | — | — | I0 | — | 배정 |
| `modules/**` | — | C(가지만) | C(가지만) | — | C(G-1′, 월드마다) | 배정(G-1′) |
| `modules/*/scripts/**` | — | — | — | — | Queen 승인 뒤 | — |
| `core/domain/common/core_info.gd` · `CHANGELOG.md` | — | — | — | I0(Queen 승인) | — | Queen |

### D.4 의존 순서 · 임계 경로

```text
S(계약 · 스텁 · 키 이름 · 접두어) ─┬─ PR(L) ──────────────┬─ CS(L, 1b) ─┐
                                 │                       └─ EX(1b) ────┤
                                 ├─ SN(L — 합성 도구 · 31 + 음악 6) ───┤
                                 ├─ AR(L — 생성기 1a, 키 1b) ──────────┤
                                 ├─ AX · ED ───────────────────────────┤
                                 ├─ LG(1b) ────────────────────────────┤
                                 └─ C 가지(첫날 — 자리 · s12 설계) ─┐   ▼
                                                                   │  I0(대리 점검 한 바퀴 포함) → 0.3.0 태그
                                                                   ▼   ▼
                                                  단계 2: C G-1′ W1 → W2 → W3 → W4
                                                                   ▼
                                                  D(전체 흐름 대본 · 화면 순회) · P6-PA 시험
                                                                   ▼
                                                  M → R-α · R-β → 수정 → 게이트
```

- **임계 경로(추정)**: `S → PR(카탈로그 · API) → CS(보코 상태 · 장착 반영) → I0 → 0.3.0 → C G-1′ ×4(바람방울 마커) → D(바람방울 32 · 왕관까지 도는 대본) → R → 수정 → 게이트`.
- 둘째 줄: `S → SN`(합성 도구를 만들고 31개를 귀 없이 맞추는 일 + CC0 곡 찾기 · 대장). 소리는 사람이 들어 봐야 하는 몫이 남는다(사람 확인 대기 — E-11).
- CS · EX는 S 스텁(API 시그니처)만 보고 1a 중반에 먼저 시작할 수 있다(가짜 서비스로).

### D.5 단계 0 계약 목록 (ARCHITECTURE §13.1 "Phase 착수 계약")

1. **Core 카탈로그 형식 확정**: `cosmetics.json` · `achievements.json` 꼴(DATA_MODEL §11.2·§11.3 그대로) · id 23 · 21(바람방울 업적 채택 여부 — Q-PB-5) · `ach_gems_all` count 44.
2. **새 자산 키 이름 표**(GAME_DESIGN §9.8 꼴): 메시 ≈ 9 · 소리 ≈ 31 · 음악 6 · fx — 이름 · 종류 · 예산 범주. `ui_press` ↔ `ui_tap` 이름 하나로.
3. **ProgressionService 새 공개 API**(ARCH §5.14.10): 사기 · 입기 · 벗기 · 장착 꼴 · 바람방울 줍기 · 업적 평가 시점(스테이지 성공 · 실행 시작 · 허브 줍기) · 읽기 전용 저장일 때의 결과 코드 · 업적 알림 사건(이벤트 이름).
4. **저장 새 선택 필드**: `progress.worlds[id].hub_collectibles` · `stats.hub_collectibles_total` · `stats.play_time_sec` 쓰는 규칙 — **v1 그대로**(M-1) 명시.
5. **모듈 새 선택 필드** `hub.collectibles`(+ `visible_when`) · 조건 `hub_collectibles_total` · 검증 코드 이름 · MT 케이스(ID는 P6-PA).
6. **새 화면 ID · Overlay 값**: `character_status` · `learning_guide` · `parent_corner` · `break_reminder`(UI_UX_SPEC §2.1 #6·#10·#17·#18) — 씬 경로 · 인수 · 입구.
7. **AudioManager 음악 API**(ARCH §5.15): 곡 고르기 규칙(경로 → `theme.music` · 타이틀 · 엔딩) · 교차 페이드 · 보드 사건 → 소리 표(UI_UX_SPEC §6.14에 열 추가).
8. **읽어 주기 포트**(ADR-0025): 음성 목록 · 말하기 · 멈추기 · 음성 없음 → 단추 숨김 · 시험용 가짜.
9. **고대비 토큰 값**(UI_UX_SPEC §7.1) · 퍼즐 안개 흐림은 줄이지 않음(`:1028`).
10. **Core 버전 규칙**: 단계 1 = 0.3.0 MINOR 하나 · 태그 뒤 Core 변경 = 0.3.x PATCH로 보고 · 모듈 `minimum_core_version` 0.3.0(Q-PB-1). MODULE_SYSTEM §10.3에 "Phase 6" 줄 추가.
11. **자체 제작 접두어 · 로캘 새 파일 이름 예약**(D.3).

---

## E. 위험

| # | 위험 | 근거 | 완화 |
|---|---|---|---|
| E-1 | **소리 제작 도구가 없다** — `ffmpeg` · `sox` · `oggenc` · `numpy` 없음. OGG로 만들 수 없다 | 조사 기기 `which` · `import` | 표준 라이브러리 WAV 합성 + Godot 가져오기 압축(단계 0에 확인) · 효과음 시험은 WAV도 잰다(`test_sfx_levels.gd:66-82`) |
| E-2 | **CC0 음악 품질 · 고유성 · 2레이어 불가** — 다른 게임과 같은 곡 · 스템 없음 | GAME_DESIGN §10.3 · §10.4 B안 단점 | 대표곡은 나중 교체(D-110) · 2레이어 줄임을 정본에(Q-PB-3) · 사람 귀 확인 대기 |
| E-3 | **외부 내려받기** — 라이선스 증거 · 개발 중에만 · 네트워크 권한 | D-013 · D-110 | 소리 작업자 한 명만 · 팩 `License.txt` 동봉 · PS-T08 |
| E-4 | **공유 큰 파일** — `coding_editor_screen.gd` 1,563 · `world_hub_controller.gd` 1,388 · `game_manager.gd` 791 · `reward_screen.gd` 725줄에 여러 기능이 닿는다 | `wc -l` | D.3 소유 표 · 요청 메모 · 단계 1.5에서만 여러 갈래를 합침 |
| E-5 | **고대비가 모든 화면에 닿는다** — 대비 · 테두리 3 px로 Compact 넘침 · 창 그림 · UX-A03 | UI_UX_SPEC §7.1 · §7.5 · UX-H13 | AX를 1a에 두어 다른 화면이 새 토큰 위에서 만들어지게 · xx + `large` + 고대비 조합을 일찍 |
| E-6 | **업적 이중 지급 · 빠짐** — 지금 업적은 스테이지 성공 계산 안에서만 판정(`progression_service.gd:100-102`). 허브 · 실행 시작에서도 판정하면 두 길이 같은 업적을 두 번 줄 수 있다 | DATA_MODEL §11.1 규칙 6 | 판정 한 곳(Service) · 저장에 이미 있으면 다시 안 줌 · 토스트와 보상 화면 배지가 같은 업적을 두 번 알리지 않게 |
| E-7 | **처음 생기는 코인 차감 길** — 구매 = 지갑 감소. F1("실패해도 차감 없음")과는 다르지만 시험 · 문구가 헷갈릴 수 있다 · 읽기 전용 저장에서 막기 · 저장 실패 시 되돌리기 | GAME_DESIGN §7.8 F1 · DATA_MODEL §12.5 M-5 | 한 저장 쓰기 안에서(코인 · 소유 · 장착) · RewardGrant 경로와 분리 · R-α 과녁 · REQ-SAFE-904 문구 검사(돈 · 할인 · "지금만!" 금지 — WF-12) |
| E-8 | **저장 호환** — 선택 필드라도 뜻을 바꾸면 v2 · 이전 · 견본이 필요 | ADR-0007 · M-1~M-6 | 계약에 "v1 그대로" 명시 · 옛 빌드가 새 저장 읽기 시험 견본 |
| E-9 | **모듈 G-1′ 네 번** — 마커가 W2·W3에만 있고 이름 규칙이 다름(`Bell01` ↔ `WindBellSpots/B1`) · W4는 자리 설계도 없음 · 허브 씬 마커 편집(`.tscn` uid · `tools/development/strip_module_uids.py`) · 닿을 수 있는 자리 · W3 안개 · Core보다 먼저 넣으면 조용히 무시 | B.3 · B.4 | Core 태그 뒤 · 견본 모듈로 먼저 · 대리 점검이 32개를 실제로 주움 |
| E-10 | **W4 s12 다시 만들기가 엔딩 판을 흔든다** — par · 기준 해답 · 개념 필수성 반례(P5 R-α RA-01 꼴) · 보석 수(→ `ach_gems_all` 44) · 엔딩 대리 점검 대본 | PHASE5_NOTES_C5 4.1절 · D-104 | P5-C5 탐색 도구 재사용 · 함께 풀기 그대로 · 바꾸면 업적 count 다시 셈 · R-α |
| E-11 | **사람 확인 대기가 더 쌓인다** — 소리 · 음악 귀 확인 · 꾸미기 아트 · en 이름(꾸미기 · 업적 — REQ-BRAND-013) · 문구 톤 · 독자 IP(왕관 · 헬멧 · CC0 소리) · 이미 P2~P5에서 넘어온 35개 | PHASE5_REPORT §9 · D-109 ④ | "사람 확인 대기"에 이름으로 · 통과로 세지 않음 |
| E-12 | **어린이 확인 판정 불가** — PROG-001 · PLAY-018·019 · PROC-163 ② | D-110 · OD-23 | 대리 점검으로 대신하지 않음 · 게이트 때 이름 지정 승인(P6-PA) |
| E-13 | **읽어 주기 OS 차이** — OS마다 한국어 음성 유무가 다르고 CI(headless)엔 음성이 없음 | UI_UX_SPEC U-UX-14 | 포트 + 가짜로 시험 · 음성 없으면 단추 숨김 · 실기기 확인은 사람 몫(Windows 측정과 함께) |
| E-14 | **보코 상태 3D 미리보기 비용** — SubViewport 하나 더(퍼즐과 같은 방식) · 메모리 예산 | ADR-0020 · PERFORMANCE_PLAN 장면 예산 | P6-M 측정 · 화면 닫으면 해제(ADR-0024) |
| E-15 | **R-8 새는 곳** — 월드별 음악 · NPC 옹알이 · 모음 탭 월드 칸을 Core가 모듈 이름으로 고를 유혹 | P5 R-8 | 전부 데이터(`theme.music` · NPC 겉모습 · 레지스트리 순서) · LC-T08 |
| E-16 | **범위 커짐** — 허브 놀이 요소(물리) · 앰비언스 · 미션 컷신 콘텐츠 · 2레이어 음악 | D-094 ② · A.2 #24·#35 | 미룸을 계획에 이름으로(U-1 · Q-PB-3 · Q-PB-8) |
| E-17 | **새 연출의 번쩍임 · 움직임** — 레벨 업 · 업적 · 바람방울 반짝 | REQ-UI-804 · 805 | 효과 목록 리뷰 · `reduce_motion` 대체 규칙 |

---

## F. 질문

### F.1 Queen 결정 질문 (Q-PB-n)

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| Q-PB-1 | P6 Core 버전 · 동결 꼴 | 단계 1 Core PR들 → I0(대리 점검 포함) → **0.3.0 MINOR 한 번** → 태그 → 모듈 G-1′ → 그 뒤 Core는 0.3.x PATCH로 보고. MODULE_SYSTEM §10.3에 "Phase 6" 줄 추가 | 동결 규칙은 P5 문장(`:1530-1536`) · ARCH §12 MINOR 정의 · `C ≥ M` 규칙 때문에 모듈 0.3.0은 Core 0.3.0 뒤 |
| Q-PB-2 | 음악 파일 자리 | **Core 자산**(`assets/audio/music/` + `core.music.*` 키 + 대장) · 월드는 `theme.music`으로 부름(G-1′) | 대장 시험이 `assets/**`만 봄 · 모듈 manifest에 라이선스 칸 없음 · R-8 |
| Q-PB-3 | 적응형 2레이어 음악 | 한 곡 + 실행 중 음량·필터 변화로 줄이고 GAME_DESIGN §10.3을 고침(스템이 있는 CC0를 찾으면 그대로) | CC0 곡은 보통 스템 없음(추측) · 원문 요구 아님 |
| Q-PB-4 | 효과음 제작 방식 | 표준 라이브러리 합성기(`tools/development/audio/`) → WAV · 시드 고정 · 자체 제작 접두어 · 모자라면 이미 있는 Kenney 팩부터 | E-1 · D-110 (a) |
| Q-PB-5 | 25번째 업적 `core.ach_bells_all` | **넣는다**(업적 25) | GAME_DESIGN `:679` "채택되면 25개" · 바람방울 채택(D-110) |
| Q-PB-6 | 바람방울 스키마 | U-DM-18 제안 그대로(`hub.collectibles[{collectible_id, marker, coins}]` · `hub_collectibles` · 조건 · 통계) + 선택 `visible_when`(W3 안개 · W1 m03 섬) + 월드 8개 보너스 코인 30 칸 · 코인 5개씩(GAME_DESIGN §7.4) · **마커 이름 규칙 하나로**(지금 W2 `Bell01` 최상위 ↔ W3 `WindBellSpots/B1` — 권장: `marker`는 허브 씬 안 노드 경로, 정본에 예시 하나) · 저장 v1 그대로 | `DATA_MODEL.md:1990` · `mystery_forest.md:102` · GAME_DESIGN `:340`·`:603` · 두 hub.tscn · M-1 |
| Q-PB-7 | OD-15 (c) 다시 보여 주기("P6 여유 시") | **넣되 마지막 물결(ED 1a 끝)** — 즉시 실행의 평가 없는 길을 다시 써서 작게. 일정이 밀리면 미룸 목록에 이름으로 | U-UX-16 · DATA_MODEL §10.8 `exploration` · 보호자에게 "내가 만든 거 봐!"(§10.1 표) |
| Q-PB-8 | 미션 시작·끝 컷신 · NPC 대화 훅 "실사용" | Core 호출(미션 컷신)은 **넣음**(견본 모듈로 시험) · 실제 월드 콘텐츠는 **W1 대화 훅 1개만**(루미 표정·카메라 — Queen 승인 · 로드 전 검사 · R-α) 또는 미룸 | ARCH §13 P6 행 · D-074 Q-P4-6 · 스크립트 = 보안 표면(D-008) |
| Q-PB-9 | 보석 0개인 W2 모음 칸 | W2 칸은 바람방울만 보여 줌(보석 칸 숨김 — 빈 칸 0/0 안 그림) | `robo_factory.md:25` 설계상 보석 없음 |
| Q-PB-10 | W4 s12 다시 만들기 | **P6에서 함**(단계 1 가지 설계 → 단계 2 G-1′) — 덫 칸 + `interact`·`if` 한도 · P5-C5 탐색 도구 · 함께 풀기 그대로 | PHASE5_REPORT §7 · 엔딩 판이 L5 "문제 해결"을 강제하지 못함 |
| Q-PB-11 | 고대비 범위 | 2D UI 테마(토큰 · 테두리 · 투명도 끔)만 — 3D 장면 색은 그대로 · 퍼즐 안개 흐림 그대로 | UI_UX_SPEC §7.1 · `:1028` |
| Q-PB-12 | 숨겨 둔 설정 셋(색 무늬 · 지나온 길 · 클릭으로 집기) | 색 무늬 = **넣음**(UI-801 Should — OD-17로 채택) · 클릭으로 집기 = 계속 숨김(Could, 미채택) · 지나온 길 = 계속 숨김(쓰는 곳 정해지면) | `settings_screen.gd:16-17` · OD-17 (1) |
| Q-PB-13 | Backspace = `ui_back` | 보상 · 끝 화면 같은 모달에서는 Backspace를 뒤로로 쓰지 않음(편집기에서 블록 지우던 손이 모달을 닫음 — D-107 꼴) — 또는 기록만 | D-107 · PHASE5_REPORT §7 |
| Q-PB-14 | 튜토리얼 "다시 보기" 뜻 | 배움 노트 탭에서 튜토리얼 스테이지를 코치 마크와 함께 다시 엶(저장 `seen_tips`는 지우지 않음) + 탐험 조작 카드 다시 보기 | WF-13 🔁 탭 · REQ-PROG-021 |
| Q-PB-15 | 장착을 보코에 입히는 길 | 새 `presentation/characters/loadout_resolver.gd`(저장 장착 → Core·모듈 꾸미기 정의 → `visual`) 하나를 허브 · 퍼즐 · 보코 상태가 같이 씀. 해석 안 되는 장착(모듈 빠짐)은 기본 모습(데이터 보존) | DATA_MODEL §12.3 장착 행 · `world_hub_controller.gd:457` · `puzzle_stage.gd:221` |
| Q-PB-16 | 업적 평가 시점 | 스테이지 성공(지금) + 허브 줍기 + (선택) 실행 시작. 알림은 대기열 하나 — 보상 화면이 떠 있으면 그 화면 배지로, 아니면 토스트 | E-6 · GAME_DESIGN §8.4(s01 성공 때 업적 둘) |
| Q-PB-17 | 앰비언스(`theme.ambience`) | P6 밖(미룸 목록) — 음악 · 효과음 먼저 | P4 §7 "W1 음악·앰비언스" · 범위(E-16) |
| Q-PB-18 | P6-T와 P6-PA | 시험 준비 · 도구 작업자는 P6-PA 계획 쪽으로 합침 | 범위 겹침 방지 |
| Q-PB-19 | 바람방울 8개 다 모은 보상 — 정본이 서로 다름: §7.9 "그 월드 꾸미기 1개 + 업적"(GAME_DESIGN `:329`) ↔ §7.4 "코인 30"(`:603`) · §7.6 카탈로그에는 바람방울로 얻는 꾸미기가 없음 | **코인 30만**(월드별 업적 · 꾸미기 없음) + 32개 전부 = `core.ach_bells_all`(Q-PB-5). §7.9 문장을 고침 | D-110이 꾸미기 23으로 수를 정함 — 꾸미기를 더하면 그 결정이 바뀜 · §7.6 표에 해당 행 없음 |

### F.2 사용자 결정이 필요한 것 (적게)

- **U-1 허브 놀이 요소 셋(로보 공장섬 컨베이어 올라타기 · 별항구 낮은 중력 · 실시간 칠판)** — D-094 ②가 "P6 이후"로 미뤘다. 원문 요구가 아니라 GAME_DESIGN 기획이고, 물리 · 허브 연출이 커서(L) P6 소리 · 화면 일과 겹친다. **권장: P6에서도 만들지 않고 v1.1 후보로 넘김**(축소 아님 — 미룸 목록에 이름으로). 사용자가 P5 승인 때 "P6 후보"로 본 목록에 있으므로 한 번 확인받는 것이 좋다.
- (참고 — 지금 묻지 않아도 됨) **OD-30 "호환 그래픽 모드" 노출**은 "Phase 7 전" 결정이다. P6가 보호자 공간을 만들므로 "문제 해결" 칸 자리만 비워 두고(권장안 = 보호자 공간 "문제 해결"에만), 결정은 P7 착수 때 묻는다.
- 그대로 이어지는 사람 몫(D-092 · D-109 방식): 소리 · 음악 귀 확인 · 꾸미기 · 업적 아트 · 꾸미기 · 업적 en 이름(REQ-BRAND-013) · 문구 톤 · 독자 IP · 읽어 주기 실기기 · Windows 측정 → "사람 확인 대기"로.
