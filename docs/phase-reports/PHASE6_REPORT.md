# Phase 6 — Game Progression & Polish 결과 보고 (2026-12-19)

> **사용자 승인 2026-12-19(BRIEF D-125)**: 12절 아홉 가지를 기준별로 모두 승인 — ① Phase 6 결과 승인 → **Phase 7 시작**("모두 승인, Phase 7 시작") ② REQ-PROC-161 자동 몫(SCN-06) 통과 · MAN-P6-01 사람 확인 대기인 채로 ③ REQ-PROC-162 통과 ④ REQ-PROC-163 ① UX-A 자동 몫 통과 · UX-H01~H14 대기 · ② 어린이 확인 판정 불가 · ③ 자동 몫 '상' 0 · 사람 몫 미정(대기) ⑤ REQ-PROC-164 통과 ⑥ 2.2절 Core 쪽 변경 목록(0.3.0 · 0.3.1 · 0.3.2 동결 예외) · 모듈 `minimum_core_version` 0.3.0 · `module_version` 1.1.0 수용("수용") ⑦ 9절 사람 확인은 나중에 직접(통과로 세지 않음) ⑧ 7절 미룸 목록 수용("둘 다 수용") ⑨ BUG-0093 = 중(추정) · Phase 7 첫 Core PATCH("중 · Phase 7").
> **게이트 실행**: `20261219T064745Z-f4182ea-yarq` = `PASS failed_checks=0`(커밋 `f4182ea` = 태그 `core-v0.3.2` · 깨끗한 나무 G1 · 2026-12-19 06:47:45Z → 08:44:56Z). 명령 = `tools/development/run_windowed_gate.sh --phase 6`(= `tools/ci/run_ci.sh --phase 6 --windowed --w2 --rehearsal` — 스크립트 머리 11 · 12줄 · 38줄 · 91줄, 주 모니터 논리 크기 2560×1440 이상이어야 돌림 — 같은 머리 · D-108). "게이트" 값은 모두 그 run의 `summary.md` · `verdict.json` · `required_tests.json`에서 옮겼다. 같은 Phase의 앞 창 게이트 `20261218T230319Z-ce2c44d-8ljd`는 W1 한 testcase(BUG-0091)로 실패했다(§2.1).
> 판정 기준: 원문 §13 Phase 6 품질 게이트 4개 → TEST_PLAN §6.2 REQ-PROC-161~164. **162 · 164는 자동만으로 끝나고, 161 · 163은 사람 몫이 행 안에 있다**(PHASE6_PLAN 머리 · D-111). 실행하지 않은 검증은 통과라고 쓰지 않는다(원문 §16-7). 아래 숫자는 실행 출력 · 측정 기록 · BRIEF · 작업 메모에서 옮겼고 줄마다 출처를 붙였다. 출처를 찾지 못한 것은 "(확인 못 함)"이라 적었다.
> **사람 몫은 하지 못했다 — 사용자 결정 D-112("못 함 — 대기")**: MAN-P6-01(작성자 아닌 사람의 전체 플레이) · UX-H01~H14(작성자 아닌 어른 리뷰어) · 163 ③ 사람 몫은 **대기**, 163 ② 어린이 확인은 **판정 불가**(OD-23 · D-110). 자동 대리 점검(`p6_full` 등)은 문제 찾기용이고 이것들을 대신하지 않는다(D-112 · NOTES_I0 머리 · NOTES_D 머리). 게이트 밖 사람 몫은 §9에 모은다. 앞 Phase와 같이 기준 이름을 지정한 승인을 받고, 통과로 세지 않는다(PHASE5_REPORT 머리 · D-109).
> **먼저 밝혀 둘 것**: ① 이 보고서의 "자동 몫 통과"는 161 · 163 행 전체의 통과가 아니다 — 두 행은 사람 몫이 남아 이름 지정 승인으로만 넘어간다(TEST_PLAN §6.2 163 행 · G-RULE-3·6·7). ② **Core는 Phase 6 동안 세 번 바뀌었다** — 0.3.0(계획된 MINOR — D-111) · 0.3.1(단계 6 PATCH — D-118 · D-119 · D-121) · 0.3.2(0.3.1 동결의 예외 — 게이트를 막은 결함만, D-122 · D-123). "콘텐츠 병합 4개가 `modules/`만 건드렸다(G-1′)"와 "Phase 6 동안 Core가 그대로였다"는 다른 주장이고, 뒤의 것은 사실이 아니다(§2.2). ③ 창 게이트 순회 밖에서 찾은 UX 결함 **BUG-0093**(중(추정) — 설정 「화면」 · 「게임」 탭 선택 단추 줄이 큰 글자에서 화면 밖, en · 1280×720에서도 18 px)은 고치지 않고 Phase 7로 넘긴다(D-123). 게이트 PASS는 이 결함이 없다는 뜻이 아니다.

## 0. 한눈에

| 항목 | 결과 |
|---|---|
| **Phase 6 게이트 실행** | **`PASS failed_checks=0`** — `tools/development/run_windowed_gate.sh --phase 6` = `tools/ci/run_ci.sh --phase 6 --windowed --w2 --rehearsal`(MODULE_SYSTEM §10.3 끝 문단), run **`20261219T064745Z-f4182ea-yarq`** |
| 테스트 | headless testcase **1,883**(실패 0 · 건너뜀 0 — V5 · V8) · 창 모드 W1 testcase 15(`testcases=15 all V rules pass` · 창 대본 `W1_WINDOWED RESULT: DONE steps=212/212 findings=0`) · **필수 계획 테스트 663**(P1 118 + P2 9 + P3 301 + P4 217 + P5 9 = 654 — PHASE5_REPORT 0절, + P6 9 = IT-SL-07 · IT-SL-08 · SCN-06 · RW-T19 · RW-T20 · IT-SL-13 · IT-SL-14 · IT-LO-09 · ES-T15 — NOTES_S 진행 표 12 · 7.5절) R1 `required=663 missing=0` · R3 `not_executed=0 failed=0` · 단계 시간 C6 2,830.1 s · PR 3,276.5 s · W1 684.4 s · W2 200.6 s(한도 15,000 · 16,100 · 3,400 · 1,500 — `tools/ci/ci_pipeline.py` `TIMEOUTS` · D-122 Q-6M-8) · 전체 1시간 57분 11초(06:47:45Z → 08:44:56Z UTC) |
| 마지막 headless CI(게이트 전) | `20261219T050742Z-05ac53e-pnsm`(P6-FL 가지 `05ac53e` — 리허설) `FAIL failed_checks=1` = **R3만**(`not_executed=9` — 창 전용 ID ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09, failed 0) · testcase 1,883 실패 0 · R1 `required 663 missing 0` · R2 dup 0 · R5 BUG-0091 · 0092 ok · PR1 PASS(4 → 5 · diffs 0) · CU1 · M3(157 checks · 44 stages) · S1 · G1(dirty=False) PASS · C6 2,857 s · PR 2,874 s(NOTES_FL 5절 · D-123). 병합 커밋 `a4d9963` · 태그 커밋 `f4182ea` 위에서 끝난 다른 CI 기록은 문서에서 찾지 못했다(게이트 run이 그 몫) |
| 네 월드 | `adventure_island`(12) · `robo_factory`(10) · `mystery_forest`(10) · `space_adventure`(12) = 스테이지 44(PHASE5_REPORT §0) · 바람방울 8 × 4 = 32(D-117). 게이트 모듈 검사 M3 `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157` · S1 `stage_list 44 = CLI 44 = 기준 해답 시험 44 · 실패 0`. 경고 1 = W4 s01 `STAGE_PALETTE_INCONSISTENT` 그대로(Q-C-3 (a) — D-117) |
| 콘텐츠 병합과 Core | G-1′ = CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0`(목록 `tools/ci/check_core_untouched.json` 8줄 = P5 add 3 · modify 1 + P6 modify 4 — 이 보고서를 쓸 때 읽음 · D-117) · G-3 = PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` |
| Core 쪽 변경 | **세 번** — 0.3.0 MINOR(계획 — D-111 · D-116) · 0.3.1 PATCH(단계 6 — D-119~D-121) · 0.3.2 PATCH(0.3.1 동결 예외 — D-122 · D-123). 태그 `core-v0.3.0` = `de6e2e3` · `core-v0.3.1` = `5009ed7` · `core-v0.3.2` = `f4182ea`(`git rev-parse` — 이 보고서를 쓸 때). 0.3.2 뒤 Core 경계 변경 0(§2.2 끝 줄) |
| 모듈 `minimum_core_version` | 네 모듈 모두 **0.3.0** · `module_version` 1.1.0(각 `modules/*/manifest.json` — 이 보고서를 쓸 때 직접 읽음 · D-117) |
| 반박 검토 | R-α 9 · R-β 8(`PHASE6_REVIEW.md` — 기준 `718d098`) → 결함 BUG-0075~0087 13건(중 9 · 하 4 — NOTES_ID2) · RA-08 결함 아님 · RB-08 말투 = 반말 통일(D-119) → 단계 6 F1 · F2 · F3 · ID2 · I1 → Core 0.3.1(D-120 · D-121) |
| 자동 대리 점검 | 실제 셸 · 실제 마우스 · 키 · 허브 걷기 입력: `p6_full` 1049/1049(빈 저장 → 4월드 44스테이지 → 업적 21 · 레벨 19 · 코인 2,587 — headless, NOTES_D 4절) · `p6_full_kbd` headless 92/92(NOTES_F1 1절 8) · 창 `p6_boko` Compact · Regular · `p6_full_kbd` PASS(D-121) · `p6_bells` 72/72(NOTES_D 4절). **MAN-P6-01을 대신하지 않는다**(D-112) |
| 성능(M4 참고 — 기준 기기 아님) | **판정 불가**(D-122). 넘음: 모달 열기 첫 틀 > 100 ms(설정 107~119 ms · 월드맵 위 보코 상태 196.6 · 206.3 ms = BUG-0089 하) · 퍼즐 화면 여유 틀 ×2.2(BUG-0090 중) · 허브 바람방울 반짝 입자 +45~94 %(Q-6M-6 — 결함으로 세지 않음) — 측정 기록 `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · NOTES_M 5절 · INDEX §5 |
| 결함 셈(163 ③ 자동 몫) | 모두 93 = 상 12 · 중 43 · 하 32 · 미정 5 · 결함 아님 1. 게이트 PASS 뒤 `수정됨` 28건과 P6에서 고쳤는데 상태가 낡아 있던 3건(BUG-0016 · 0058 · 0061)을 `검증됨`으로 바꿔 `검증됨` · `닫힘`이 아닌 것 **46 → 15**(D-124). **열린 '상'(추정) 0**(BUG-0065도 `검증됨`). 사람 몫 = 미정(사람 리뷰 없음)(`docs/quality/defects/INDEX.md` §4) |
| 사람 확인 대기 | §9 — MAN-P6-01 · UX-H01~H14 · 어린이 확인(판정 불가) · 독자 IP(밀짚 챙모자 · 버섯 모자 · 탱글이 구름친구 · 숲섬 허브 큰 버섯) · BUG-0064 아트 · W2 기준 그림 후보 48 · 설정 정보 탭 · 소리 귀 확인 · 읽어 주기 실기기 · Windows N-6M-03 · 기준 기기 측정 · MAN-SAFE-01 · 앞 Phase에서 넘어온 것 |
| 증거 | 게이트 증거 `docs/phase-reports/evidence/P6/20261219T064745Z-f4182ea-yarq/`(verdict.json SHA-256 `beb93b983e4121fa1c768ef9854055e33ec2c279a1368e3ab079f59942ae9519`) · 측정 `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · 반박 검토 `PHASE6_REVIEW.md` · 작업 메모 `PHASE6_NOTES_*.md` · 결함 `docs/quality/defects/` · CHANGELOG `[0.3.0]` · `[0.3.1]` · `[0.3.2]` · 콘텐츠 병합 목록 `tools/ci/check_core_untouched.json` |

## 1. 만든 것 (원문 §13 Phase 6 목표)

| 원문 목표 | 결과 | 상태 |
|---|---|---|
| 보상 | 레벨 업 배너 + `core.sfx.level_up` · 코인 소리 · 보상 화면 🎬 다시 보기(NOTES_CS 1절 4 · CHANGELOG `[0.3.0]` Added) · 상점(보코 상태 화면 안 — 코인으로 사기, 돈 말 없음 · 화면 안 확인 상자 — Q-CS-1 · D-115) · 바람방울 월드 보너스 코인 30(`rewards.json` `hub_collectibles_complete` — D-111 · NOTES_PR 진행 표) · 보너스 월드당 한 번(BUG-0081 → 0.3.1 · 저장 선택 칸 `hub_collectibles_bonus` — CHANGELOG `[0.3.1]` 머리) | 완료 — Core 0.3.0 · 0.3.1 |
| 업적 | 업적 **25**(Core 21 + 월드 완료 4 — CHANGELOG `[0.3.0]` · REVIEW 7절 끝) · 25번째 `core.ach_bells_all`(코인 50 — D-111 · Q-S-1 D-113) · 판정 한 곳 `RewardCalculator.achievement_met`(NOTES_PR 진행 표) · 업적 토스트 대기열(보상 배지와 안 겹침 — N-CS-08) · 블록 업적 6이 실제 실행에서 풀림(CR-PR-2 — CHANGELOG `[0.3.0]` Changed) | 완료 |
| 캐릭터 꾸미기 | 꾸미기 **23**(기본 2 + 코인 11 + 보상 10 = Core 19 + 월드 모자 4 — OD-28 · D-110 · GAME_DESIGN §7.6) · 새 꾸미기 메시 7(NOTES_AR 진행 표 1) · 상점 W2~W4 "열림" = XP 370 · 715 · 1030(Q-PR-1 — D-114) · 보코 상태 화면(탭 넷 · 3D 미리보기 — WF-12) · 상태 미리보기 · 허브 · 퍼즐 보코가 같은 장착(`LoadoutResolver` — NOTES_I0 1절 9 · 3절) · 수집품 바람방울 32(D-110 · D-117) | 완료 — 3D 모양의 독창성은 사람 확인(§9) |
| 사운드 | 합성 효과음 31(표준 라이브러리 `tools/development/audio/synth_sfx.py` · `--check` 31/0 — D-114) · 음악 6곡 CC0(타이틀 · 섬 넷 · 엔딩 — Queen이 해시를 대장과 대조하고 출처 페이지 라이선스를 확인, D-114) · 교차 페이드 · 실행 중 소리 결 · 보드 사건 소리 · NPC 옹알이 · 창 떠나면 소리 끄기(NOTES_SN 진행 표 C) | 완료 — 귀로 듣는 확인은 사람(§9) · 엔딩 메들리 = 한 곡(§7) |
| 애니메이션 | 보코 리그 다듬기(금빛 · 꾸미기 움직임 · 두리번 · ★★★ — NOTES_AR 진행 표 2) · 새 블록 카드 그림(`NewBlockArt` — CHANGELOG `[0.3.0]` Added) · 미션 시작 · 끝 컷신(NOTES_EX 진행 표 D) · REQ-UI-016 측정: 보코 걷기 · 점프 · 성공 · 실패 · 대기 · 업적 토스트 · 바람방울 · 모달 닫기 · 쉬어 가기 카드 = 덮개 밖 50 ms 넘는 틀 0, 한 번 생기는 틀 다섯 곳(측정 기록 1절 · NOTES_M 5절) | 완료 — 측정은 M4 참고(판정 불가) · 설정 열기 > 100 ms = BUG-0089(§7) |
| 튜토리얼 | 배움 노트 `learning_guide`(탭 다섯 — WF-13) 안 튜토리얼 다시 보기 카드(Q-LG-4 — D-115) · 이야기 다시 보기(허브 포함 — CR-LG-5, CHANGELOG `[0.3.0]` Changed) · 일시정지 · 월드맵 · 퍼즐 📖 입구(같은 곳) · 새 블록 카드 연출(N-ED-07) · 아이가 보는 배움 노트 글 반말 통일(D-119 RB-08 · D-121 "요 끝 39 → 0") | 완료 |
| 힌트 시스템 | 2 · 3단계 힌트는 P5 Core 0.2.0이 그렸다(PHASE5_REPORT §2.3). P6가 더한 것: 힌트 카드 🔊 읽어 주기(CR-AX-2 → NOTES_ED 8.1 진행 1) · 소리 `core.sfx.hint_open`(`core/data/assets/asset_keys.json` · SURVEY_STRUCTURE A.2) | 완료(P6 몫) |
| UI 개선 | 새 화면 넷: 보코 상태 `character_status` · 배움 노트 · 보호자 공간 `parent_corner`(2초 꾹 관문 · 진행 지우기 3초 꾹 + 확인 + 백업) · 쉬어 가기 카드 `break_reminder`(퍼즐 실행 중 미룸)(CHANGELOG `[0.3.0]`) · 읽어 주기 `SpeechPort`(운영체제 음성이 그 언어에 있을 때만 · 기본 꺼짐 — OD-17 · D-110) · 고대비(2D UI — NOTES_AX 진행 표 C) · 색 무늬 띠(NOTES_AX D · N-ED-11) · 허브 클릭 이동(곧게 걷기 — Q-EX-3) · 길 안내 곡선(BUG-0022) · 긴 프로그램 배치(머리줄 접기 · 가로 넘김 — N-ED-01 · 02) · 변수 칩 이름 바꾸기 키보드(N-ED-05) · 목표 요약 `resource_at_least` 양(N-ED-06) · 모달 안 Backspace ≠ 뒤로(Q-CS-3) · 키보드 · 초점 결함 고침(BUG-0067 · 0071 · 0072 · 0074 · 0075 · 0077 · 0079 — CHANGELOG `[0.3.0]` · `[0.3.1]`) | 완료 — UX-H 사람 점검 대기(§9) · BUG-0093 Phase 7(§7) |
| (P6 범위) 콘텐츠 G-1′ | W1~W4 바람방울 8씩 · `theme.music` = `core.music.*` · **W4 s12 다시 만들기**(PHASE5 §5.1 · BUG-0061 몫 — 기준 해답 33 · 개념 확인 범위 1단계와 같음) · `module_version` 1.1.0 · `minimum_core_version` 0.3.0(D-117) | 완료 — 모듈 데이터만(§2.2) |
| (P6 범위) 검증 도구 | SCN-06 · IT-SL-07 · IT-SL-08(NOTES_T) · 대본 `p6_full` · `p6_full_kbd` · `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` · `p6_boko`(NOTES_D · NOTES_I0) · 화면 순회 데이터 구동 · 대본 `tap_blocked` → ④(D-118) · BUG-0064 재는 도구 `boko_sep.gd`(NOTES_D 5절) · 결함 기록부 `docs/quality/defects/`(NOTES_S · Q-S-3 D-113) · `module.discover_ms` 제품 로그(BUG-0063 — CHANGELOG `[0.3.0]` Fixed 끝 줄) | 완료 |

## 2. 품질 게이트 판정 (원문 §13 Phase 6)

> 행 판정 = 게이트 run `20261219T064745Z-f4182ea-yarq` 값(R1 `required=663 missing=0` · R3 `not_executed=0 failed=0`). 아래 기준의 SCN-06 · IT-SL-07~10 · IT-SM-11 · UX-A01~A11 · ES-T01~T14 · SD-T14 · T15 · IT-SL-05 · MT-150 · MT-156 · ES-T05는 `--phase 6` 필수 계획 테스트 663에 들어 있어(PHASE6_PLAN 머리 · NOTES_S 7.5절) 실행 · 통과가 R3로 확인된다 — R3는 창 전용 9개(UX-A03 · UX-A09 · ES-T05 · IT-LO-06 · IT-LO-08 등 — NOTES_FL 5절)도 본다. "근거" 칸은 게이트 전 기록이다. 사람 몫은 실행하지 않았으므로 "대기"이고 통과로 세지 않는다.

| 원문 게이트 | 기준(TEST_PLAN §6.2) | 게이트 결과 | 근거(게이트 전 기록) |
|---|---|---|---|
| 전체 게임 흐름 검증 | REQ-PROC-161: SCN-06(새 게임 → 4개 월드 44스테이지 → 보상 · 업적 · 꾸미기 확인, 자동) + **MAN-P6-01** 사람 전체 흐름 1회 | 자동 몫(SCN-06 = `test_full_game_autoplay` 410.9 s — 이 게이트 C6 XML): R1 `required=663 missing=0` · R3 `not_executed=0 failed=0` · C6 testcase 1,883 · `PASS failed_checks=0` · 판정: **자동 몫 통과 · MAN-P6-01 대기**(D-112 — 통과로 세지 않음) → 행 전체 = 이름 지정 승인(12절 2) | SCN-06 결과 줄 `worlds=4 stages=44 bells=[adventure_island.bell_07, robo_factory.bell_01, mystery_forest.bell_03, space_adventure.bell_07] bought=[core.cos_hat_straw, core.cos_outfit_scarf, core.cos_color_lavender] achievements=21 (badges 20 · toasts 1) coins=2387 xp=2920 stuck=0`(NOTES_T 18절) · 변이 4 모두 잡힘(토스트 끔 · 배지 업적 두 번 알림 · 허브 갈아입기 · 불러올 때 장착 버림 — NOTES_T 14절) · SCN-06 한도 2,200 s(3표본 최대 427.1 s × 5 — NOTES_M 7절 · Q-6M-8) · 대리 점검 `p6_full` 1049/1049(NOTES_D 4절 — MAN-P6-01 대신 아님) |
| 진행률 저장 검증 | REQ-PROC-162: IT-SL-07(저장 7항목 각각 저장 · 복원) + IT-SL-08(중간 강제 종료 뒤 복원) + IT-SL-09 · 10(결과 연출 중 종료 · 강제 종료) + IT-SM-11(보상 시도 ID 멱등) | R1 `required=663 missing=0` · R3 `not_executed=0 failed=0` · C6 testcase 1,883 · `PASS failed_checks=0` · 판정: **통과**(자동 행) | IT-SL-07 `rows=7` · 23.3 s · IT-SL-08 `KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0` · 약 140 s(NOTES_T 16 · 18절) · 변이 IT-SL-07 4 · IT-SL-08 2 모두 잡힘(NOTES_T 14절) · IT-SL-09 · 10 · IT-SM-11은 P6 전부터 있음(P6에 없던 것 = IT-SL-07 · 08 · SCN-06뿐 — PHASE6_PLAN 머리) · P6 새 ID IT-SL-13(장착 저장 — 실제 `FileSaveStorage`, NOTES_CS 4절) · IT-SL-14(방울 — NOTES_EX 진행 표 F) · 선택 키 하나가 깨져도 저장 전체를 버리지 않음(BUG-0085 → 0.3.1 — D-120) · 0.2.2 저장 왕복에서 새 키 보존(D-120) · IT-SL-08 하네스가 `core_version`을 비교하던 낡은 준비 고침(판정 약화 없음 — D-121) · `boko.save` v1 그대로(선택 칸만 — CHANGELOG `[0.3.0]` · `[0.3.1]` 머리) |
| UX 검증 | REQ-PROC-163(UI_UX_SPEC §11.5 P6 행): ① P4의 ①②를 새 화면(보코 상태 · 배움 노트 · 보호자 공간) 포함 다시 — UX-A01~A11 자동 실패 0 + UX-H01~H14 작성자 아닌 리뷰어 ② 어린이 확인(못 하면 "판정 불가") ③ **'상' 문제 0**(P4에서 넘어온 것 100 % 해결) | ① 자동: R3 `not_executed=0 failed=0`(창 UX-A03 · UX-A09 포함) · W1 684.4 s · W2 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none` → **자동 몫 통과** · UX-H01~H14 = **대기**(D-112) ② **판정 불가**(OD-23 · D-110 — REQ-PLAY-016~020 미확인) ③ 자동 몫: 열린 '상'(추정) **0** · P4 '상' 7 · P5 '상' 4 · P6 '상' 1(BUG-0065 — 이 게이트 뒤) 모두 `검증됨`(INDEX §4) · 사람 몫 = **미정**(사람 리뷰 없음 — INDEX §4) → 행 전체 = 이름 지정 승인(12절 4) | 새 화면이 자동 UX 검사 순회에 든다: `states_of`에 보코 상태(탭 4) · 배움 노트(탭 5) · 보호자 공간(관문 · 내용) · 쉬어 가기 · 설정 정보 · 라이선스 펼침(`tests/integration/ui/screen_tour.gd` — 이 보고서를 쓸 때 읽음) · ui_tour `UI_TOUR RESULT: PASS … opened=17`(NOTES_D 4절) · UX-H13 글자 대비 최솟값 4.55(보통) · 10.52(고대비)(NOTES_D 4절 — headless 테마 값, 3D 위 글 · 링은 숫자 밖) · 앞 창 게이트 8ljd W1 1 실패 = BUG-0091(→ 0.3.2 — D-122) · FL 창 UX-A03 0 · 0 · 0 · 창 폴더 15/15(`2e720f6` — NOTES_FL 4절) · 창 순회 밖 BUG-0093(중(추정) · Phase 7 — D-123) |
| 오류 및 예외 상황 검증 | REQ-PROC-164: ES-T01~T14 + 손상 저장(SD-T14 · T15 · IT-SL-05) + 잘못된 모듈(MT-150 · MT-156) + 창 크기 변경(ES-T05) | R1 `required=663 missing=0` · R3 `not_executed=0 failed=0` · C6 testcase 1,883 · `PASS failed_checks=0` · 판정: **통과**(자동 행) | 이 ID들은 P6 전부터 있고 P5 게이트 fzva에서 통과(PHASE6_PLAN 머리 · D-111) · ES-T05는 창 전용(R3 창 9 — NOTES_FL 5절) · P6 새 ID ES-T15(쉬어 가기 카드 — NOTES_PC 진행 표 A) · P6에서 고친 예외 꼴: 다른 모달 · 겹창 위 쉬어 가기(BUG-0076) · 대화 Enter · Space 끝 SCRIPT ERROR(BUG-0078) · 강제 종료 뒤 같은 배지 두 번(BUG-0086) · 끝낼 때 abort 134(BUG-0066)(CHANGELOG `[0.3.0]` · `[0.3.1]` · INDEX §5) |

### 2.1 밝혀 둘 것

- **161 · 163은 자동만으로 끝나지 않는다.** MAN-P6-01 · UX-H01~H14 · 163 ③ 사람 몫 = 대기, 163 ② = 판정 불가. 진행은 사용자가 그 기준을 이름으로 지정해 승인할 때만이다(TEST_PLAN §6.2 163 행 · G-RULE-3 · 6 · 7 · D-112). P6는 원문의 마지막 UX 게이트이고(P7 · P8에는 UX 게이트 없음 — PHASE6_PLAN 머리), D-112는 남는 사람 몫을 릴리스 문서 "알려진 문제"로 옮긴다고 정했다.
- **자동 대리 점검은 사람 몫을 대신하지 않는다**: 대본은 실제 `main.tscn` 셸에서 화면 컨트롤을 찾아 마우스 · 키 이벤트를 넣고 허브를 실제로 걷는다. 그러나 재미 · 읽힘 · 손맛은 보지 않는다(NOTES_I0 3절 머리 · NOTES_D 머리).
- **SCN-06이 한 판에서 보지 않는 것**: 설정 화면으로 최고 속도를 켜고 ⏭로 컷신을 건너뛴다(Q-T-5 — D-118, 컷신은 따로 봄). 한 판이 사는 꾸미기는 3개, 줍는 바람방울은 월드마다 1개, 풀리는 업적은 21개다(결과 줄 — NOTES_T 18절). 꾸미기 23 · 업적 25 · 방울 32 전부는 다른 시험과 대리 점검 몫이다(RW-T19 · RW-T20 — NOTES_S · NOTES_PR · `p6_bells` 32/32 — D-117).
- **콘텐츠 병합은 `modules/`만 건드렸지만 Core는 세 번 바뀌었다**(§2.2). P6는 새 월드를 더하지 않았다. 네 모듈 G-1′은 Core 0.3.0의 선택 필드(바람방울 · `theme.music`)를 쓰려고 `minimum_core_version`을 0.3.0으로 올렸다(D-117). P5와 달리 **W1 데이터도 이번에 바뀌었다**(G-1′ `8a8e03a` — 바람방울 8 · 음악 키).
- **BUG-0091은 심각도 '하'인데 게이트를 막았다**: INDEX는 BUG-0091을 '하'(P6-FL 126줄 확인 · 이전부터)로 적는다. 게이트를 막은 것은 심각도가 아니라 자동 검사 UX-A03 실패다(D-122 "게이트 W1을 막으므로"). 0.3.2 동결 예외의 근거도 이것이다.
- **BUG-0092는 8ljd 게이트 run 안에서는 나오지 않았다**(D-122 · INDEX §5) — 커밋 좁히기에서 찾았고 "가끔"이다(카드가 열리는 순간 = 실제 시간 1.2 s Timer — INDEX §5). 고침의 증거는 조건을 일부러 만드는 headless 시험이다(고치기 전 늘 실패 · 뒤 늘 통과). 창 3번 통과는 "다른 문제가 새로 안 생김" 확인일 뿐이다(NOTES_FL 4절 끝). 심각도는 중(추정) → 하로 다시 매겼다(Q-FL-3 — D-123).
- M4 값은 개발 머신 참고값이다 — 기준 저사양 기기 판정이 아니다(D-122).
- **창 몫 기록이 문서마다 다르다**: PHASE6_PLAN 진행 줄(2026-12-18)은 P6-I1 때 창에서 "`p6_boko` ×2 · `p6_full_kbd` · `p6_full` · W2 그림 48장 PASS"라 적고, BRIEF D-121은 `p6_boko` Compact · Regular · `p6_full_kbd`만 적는다. 창 `p6_full` · 그때의 W2 48장은 PLAN 줄 말고는 출처를 찾지 못했다(확인 못 함). 창 W2 48/48의 확실한 기록은 8ljd(D-122)다.
- **게이트 회차**:
  - 앞 창 게이트 `20261218T230319Z-ce2c44d-8ljd`(P6-M 가지 끝 `ce2c44d` — 병합 `54b7222`, 주 모니터 2560×1440): **FAIL** — W1 15 중 1 실패 → R3 FAIL(UX-A03 설정 정보 탭 큰 글자 · 1280×720 넘침 126건 = BUG-0091). 나머지: 시험 1,880 실패 0 · R1 missing 0 · PR1 · CU1 · M3 · S1 · G1 PASS · W2 48/48(D-122). 단계 시간 W1 665.1 s · W2 200.0 s(`tools/ci/ci_pipeline.py` 한도 주석). C6 2,842.4 s · PR 2,854.7 s(그 run의 `summary.md` 단계 표 — P6-M 작업 트리의 `build/ci/`에서 Queen이 읽음 · 저장소 문서에는 없던 숫자).
  - 사이: P6-FL(Core 0.3.2) — 창 UX-A03 3번 0줄 · 창 폴더 15/15(`2e720f6`) · headless `20261219T033003Z-3b7871d-fr86` FAIL 2(R2 dup 1 — 짝 시험에도 `@test-id BUG-0092` · R3 창 9) → 태그를 걷고 `pnsm`에서 R3만(NOTES_FL 4 · 5절) → 병합 `a4d9963` · 태그 `core-v0.3.2` = `f4182ea`(D-123).
  - 이 게이트 `20261219T064745Z-f4182ea-yarq`: `PASS failed_checks=0` · W2 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none` · PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` · CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0` · M3 `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157` · S1 `stage_list 44 = CLI 44 = 기준 해답 시험 44 · 실패 0` · 시간 1시간 57분 11초(06:47:45Z → 08:44:56Z UTC).
  - 한도 대조: C6 2,830.1 / 15,000 s · PR 3,276.5 / 16,100 s · W1 684.4 / 3,400 s · W2 200.6 / 1,500 s. W1 한도 3,400은 창 표본 1개(8ljd 665.1 s × 5)로 정했다. 이 run이 둘째 창 표본이다(D-122 · `ci_pipeline.py` 주석).
  - **한도 규칙에 걸린 것 둘(실패 아님 · 숨기지 않음)**: ① W1 684.4 s × 5 = **3,422 > 3,400** — 규칙("실측 × 5가 넘으면 개정" — 게이트 스크립트 끝 줄 · D-122)대로 **3,500으로 올린다**(Phase 7 첫 커밋 — 게이트 커밋의 도구를 이 보고서 뒤에 바꾸지 않으려고 미룸, D-124). ② PR 3,276.5 s(안쪽 시험 R4 3,264.9 s)는 앞 표본(2,811~2,881 s)보다 +14 %다. 거의 모두 한 시험 `test_puzzle_layout` `test_puzzle_board_not_covered`가 **701.8 s**로 혼자 두 배가 된 몫이다(같은 run C6 337.4 s · 앞 PR 11회 320~414 s · 다른 시험 차이 최대 +11.5 s — 두 XML 대조). 그 시험 자체 한도 1,500 s · PR 16,100 s 안이다. 원인은 좁히지 못했다(일시 부하로 추정 — 화면이 풀려 있던 시간). 이 값으로 "× 5"를 적용하면 3,264.9 × 5 = 16,325 > C6 한도 15,000이라, Phase 7 첫 CI 표본들로 C6 · PR 한도와 이 시험의 시간을 다시 본다(D-124).

### 2.2 Core 쪽 변경 목록 (동결 규칙 3·4 — MODULE_SYSTEM §10.3)

Core 경계 = `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot`(동결 규칙 3). 아래 diff 크기는 이 보고서를 쓸 때 `git diff --shortstat`으로 잰 값이다.

| 판 | 언제 · 병합 | 무엇(이름으로) | 분류 | 월드 추가가 Core를 요구했나 | Core 경계 diff |
|---|---|---|---|---|---|
| **0.3.0** MINOR(계획) | 단계 0 P6-S `b757201` → 1a T `415d45e` · AX `5f5d315` · AR `5c498f2` · ED `b1044fa` · PR `d0596e4` · SN `4d3e480` → 1b AR `04c0796` · LG `c4372e0` · ED `da44ea1` · EX `2532372` · CS `2cd0f02` · PC `cc43af6` → 1.5 ID `e46fcb2` · I0 `794107d` · 태그 `core-v0.3.0` = `de6e2e3`(리허설 `20261213T111807Z-8a367aa-rcai` 시험 1,843 실패 0 · PR1 · CU1 · S1 44/44 PASS — D-113~D-116) | 꾸미기 23 · 상점 · 업적 25 · 레벨 업 배너 · 🎬 다시 보기 · 바람방울(선택 필드 `hub.collectibles`) · 클릭 이동 · 길 안내 곡선 · 미션 컷신 · 저장 선택 칸 · 플레이 시간 시계 · 효과음 31 · 음악 6 · 읽어 주기 · 고대비 · 색 무늬 · 새 화면 넷 · 새 블록 카드 그림 · I0 연결 21항목 · 태그 전 대리 점검이 찾은 BUG-0065~0069(CHANGELOG `[0.3.0]`) | 계획된 MINOR 한 번(D-111 · D-112) | 해당 없음 — P6는 월드를 더하지 않음. 네 모듈은 0.3.0 선택 필드를 쓰려고 0.3.0을 요구(D-117) | `core-v0.2.2..core-v0.3.0` 309파일 +14,387 −431(P6 시작 커밋 `f589f5a`에서 재도 같음 · `4e99025..f589f5a` = 0) |
| **0.3.1** PATCH(태그 뒤 — 단계 6) | 단계 3 P6-D `29206dc`(`presentation/app/debug/ui_tour.gd` — 0.3.1에 묶음, D-118) · 단계 6 F3 `6edd434` · F2 `d5f9085` · F1 `4581ced`(ID2 `b2c90d8`는 문서만) → P6-I1 병합 `edcde8d` · 태그 `core-v0.3.1` = `5009ed7`(리허설 `20261218T111417Z-faac11c-zwle` 시험 1,880 실패 0 · PR1 PASS · R3만 — D-120 · D-121) | BUG-0070~0087(0064 제외 — RA-08은 결함 아님): 오디오 큐 · 끝낸 스테이지 타일 · 옷장 초점 · xx 큰 글자 「힌트」 · 포커스 링 · 모달 닫은 뒤 초점 · 쉬어 가기 겹창 · 넘기는 글 링 · 대화 SCRIPT ERROR · 조작 안내 키보드 · 업적 이름 · 방울 보너스 월드당 한 번 · 업적 시험 판별력 · 읽어 주기 표시 꼴 · 라이선스 글 배포 · 선택 키 하나가 저장을 버림 · 배지 두 번 · 모듈 PNG 대장 + 배움 노트 반말 · 모듈 자기 대장 `third_party.md` · 저장 선택 칸 `hub_collectibles_bonus`(CHANGELOG `[0.3.1]`) | 고침 PATCH — 항목마다 "이전 Phase부터 있던 것 / 0.3.0이 만든 것"(CHANGELOG `[0.3.1]` 머리) | 아니오(CHANGELOG `[0.3.1]` 머리 — "콘텐츠 병합이 Core 파일을 요구한 일은 없다") | `core-v0.3.0..core-v0.3.1` 37파일 +1,241 −235. 덧붙여 경계 목록 밖 제품 빌드 파일 `export_presets.cfg` 6줄(F3 — 라이선스 글을 모든 내보내기 프리셋에 · BUG-0084) |
| **0.3.2** PATCH(0.3.1 동결 예외) | P6-FL 병합 `a4d9963`(고침 커밋 `ea33f2f` · `2e720f6`) · 태그 `core-v0.3.2` = `f4182ea`(D-123) | BUG-0091 설정 설명 · 라이선스 원문 최소 폭 800 걷음(쪽 폭에서 줄바꿈) · 제품 이름 줄바꿈 / BUG-0092 보상 몸통 한도를 화면 크기 · 내용이 바뀔 때 다시 잼 + 넘치는 몸통 끝이 🎬 줄을 가로지르면 그 줄 위에서 끊음(CHANGELOG `[0.3.2]`) | 게이트를 막은 화면 배치 결함만(D-122) — BUG-0091 = 이전부터(INDEX §5) | 아니오(CHANGELOG `[0.3.2]` 머리) | `core-v0.3.1..core-v0.3.2` 4파일 +47 −9 |
| 0.3.2 뒤 | 게이트 커밋 = 태그 커밋 `f4182ea` | 없음 | — | — | **0**(게이트 커밋이 태그 커밋과 같다 · `git diff core-v0.3.2 f4182ea -- <Core 경계>` 빈 출력. 게이트 뒤 커밋 D-124는 `docs/` · README · CHANGELOG만) |

- **게이트 주장과의 관계**: ① P6 콘텐츠 병합 4개(G-1′ modify)는 모두 `modules/` 안이다(각 `check_core_untouched.sh --modify` PASS · 목록 `--list` merges=8 · undeclared 0 — D-117; 게이트 CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0`). ② 예제 월드 `sky_garden`은 Core 변경 0으로 꽂혀 기존 4월드 결과 차이가 0이어야 한다(G-3 — PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0`). ③ Core는 계획대로 0.3.0을 한 번 올린 뒤(D-111), 반박 검토 결함으로 0.3.1, 창 게이트 결함으로 0.3.2를 더 냈다. 0.3.2는 D-111 계획 밖이다(D-122 "동결의 예외").
- **모듈 데이터 변경**(`core-v0.3.0..HEAD -- modules` = 15파일 +700 −139 — manifest · `hub.tscn` · `world.json` ×4 + W4 로캘 · `s12.json`): 모두 G-1′ 넉 줄 안이다(first-parent 병합 `8a8e03a` 3파일 · `9d2c0f9` 3 · `9bbc9c9` 3 · `fb9f0ff` 6 — 이 보고서를 쓸 때 셈).

**동결 뒤 `tests/` `tools/` `docs/` 변경(동결 규칙 4 — 전부 나열)** — first-parent 커밋마다(`git diff --name-only M^1 M` 최상위 폴더별 파일 수 — 이 보고서를 쓸 때 셈):

| 커밋 | 무엇 | tests | tools | docs(+ CHANGELOG) |
|---|---|---|---|---|
| `ed7cd3f` | 단계 3 브리프 | — | — | 1 |
| `59c2f3c` | 콘텐츠 병합 목록 넉 줄(modify ×4) | — | ci 1 | — |
| `5da9608` | P6-C 짝 문서 · 콘텐츠 도구 | — | 5 | 9 |
| `0288771` · `718d098` · `bc279ea` | D-117 · D-118 기록 · 반박 검토 원문 | — | — | 3 · 9 · 4 |
| `78ccc1e` P6-T | SCN-06 · IT-SL-07 · IT-SL-08 · 견본 | 11 | — | 1 |
| `29206dc` P6-D | 대본 · 화면 순회 · BUG-0064 도구(+ Core 1 = `ui_tour.gd` — 위 0.3.1) | 2 | 15 | 1 |
| `b2c90d8` P6-ID2 | 결함 파일 BUG-0075~0087 · 정본 6종 | — | — | 28 |
| `6edd434` P6-F3 | 라이선스 글 배포 시험 · 검사(+ Core · `export_presets.cfg`) | 1 | 4 | 1 |
| `d5f9085` P6-F2 | 저장 · 방울 · 업적 · 읽어 주기 시험 | 22 | — | 1 |
| `4581ced` P6-F1 | 초점 · 쉬어 가기 · 배치 시험 | 15 | 1 | 1 |
| `3fc01b4` | D-120 기록 | — | — | 4 |
| `edcde8d` P6-I1 | 통합 시험 · 하네스 고침 · 정본 9종 | 18 | 4 | 31 + CHANGELOG |
| `5009ed7` · `7b0c2ab` · `b166e20` | D-121 · 단계 4 브리프 · BUG-0088 | — | — | 2 · 1 · 2 |
| `54b7222` P6-M | 측정 장면 · 회귀 도구 · Windows zip 도구 | 7 | 7 | 42 |
| `86ab840` | D-122 · CI 한도(`ci_pipeline.py` · `plug_rehearsal.py` · `run_tests.sh` — Queen) | — | ci 3 | 11 |
| `a4d9963` P6-FL | 회귀 시험 `test_p6_fl_layout_fixes.gd` 등 | 4 | — | 4 + CHANGELOG |
| `f4182ea` | D-123 · UI_UX_SPEC v0.4.21 | — | — | 5 |
| (게이트 뒤) | D-124 · 이 보고서 · 게이트 증거 · 결함 `검증됨` · README · CHANGELOG | — | — | 문서만 |

- 합계(`core-v0.3.0` → `f4182ea`): `tests/` 66파일 · `tools/` 31파일 · `docs/` 108파일 · `CHANGELOG.md`(`git diff --name-only` 폴더별 — 이 보고서를 쓸 때 셈). 파일 이름 목록은 `git diff --name-status core-v0.3.0 <게이트 커밋> -- tests tools docs`.

### 2.3 모듈별 `minimum_core_version` (각 `manifest.json` — 이 보고서를 쓸 때 직접 읽음)

| 모듈 | `minimum_core_version` | `module_version` | 까닭 |
|---|---|---|---|
| `adventure_island` | **0.3.0** | 1.1.0 | 바람방울 8 · `theme.music` — 0.3.0 선택 필드(G-1′ `8a8e03a`) |
| `robo_factory` | **0.3.0** | 1.1.0 | 같음(`9d2c0f9`) · Bell05를 바위 가운데로(CQ-4) |
| `mystery_forest` | **0.3.0** | 1.1.0 | 같음(`9bbc9c9`) · B8을 언덕 윗면으로(CQ-3) |
| `space_adventure` | **0.3.0** | 1.1.0 | 같음 + s12 다시 만들기(`fb9f0ff`) |

근거: D-117(`module_version` 1.1.0 = 새 콘텐츠 · 스테이지 id · 저장 불변이라 MINOR). P5 끝 값(W1 0.1.0 · W2 0.2.1 · W3 0.2.0 · W4 0.2.2 — PHASE5_REPORT §2.4)에서 올렸다. Core 0.3.1 · 0.3.2는 0.3.0을 그대로 읽는다(같은 MAJOR · 더 새 판 — CHANGELOG `[0.3.1]` · `[0.3.2]` 머리).

## 3. 변형 실행 (TEST_PLAN §5.7)

### 3.1 앞 Phase가 남긴 변형의 원형 재실행(VR-4)

- 착수 조사가 P6 몫으로 꼽은 원형 재실행: **IT-LO-06 나머지 화면**(TEST_PLAN IT-LO-06 행 "P3 · P4 · P6" — 화면 19종 중 그 화면이 생기는 Phase마다) · **UX-A01 · A02 · A06 변형(원형 P4 · P6)**. 둘 다 이미 `@test-id` 태그가 있어 R 게이트는 원형을 못 본다 — 행마다 원형 run_id 표가 필요하다고 적었다(SURVEY_TESTS A-3).
- 지금 있는 것: 창 UX-A03 · IT-LO-06 · IT-LO-08이 도는 화면 순회의 `states_of`에 P6 새 화면 넷과 설정 정보 · 라이선스 펼침이 들어 있다(`tests/integration/ui/screen_tour.gd` — 이 보고서를 쓸 때 읽음). 창 폴더 15/15(`2e720f6` — NOTES_FL 4절)와 이 게이트 R3 `not_executed=0 failed=0`(창 전용 9 포함)가 그 실행이다.
- **행마다 원형 run_id를 적은 P6 VR-4 표는 찾지 못했다(확인 못 함).** `tests/ui/test_shell_windowed.gd` 머리 주석(15 · 199줄)은 아직 "P6 몫 — 보코 상태 · 배움 노트 · 보호자 공간 … 화면 19종의 나머지"라 적는다. 주석이 낡은 것인지, 그 파일 몫이 남은 것인지 (확인 못 함). `check_required_tests.py --evidence`(이 대응을 판정할 도구)는 코드에 없다(SURVEY_TESTS 58줄 — Queen 수작업).

### 3.2 Phase 6 안에서 생겼다 사라진 변형

- **IT-LO-09 "P6 변형"**(단계 1a — 미션 패널에 🔊가 없어 시험이 같은 위젯을 붙임, N-AX-11) → ED 1b가 실제 단추를 끼우자 그 줄이 사라짐(끼우기를 끄면 다시 찍힘을 확인 — NOTES_ED 8.1 · 8.3) → I0가 죽은 갈래를 걷음(NOTES_I0 1절 15).
- **IT-SL-13 "P6 변형"**(허브 · 퍼즐 리그에 아직 장착 한 줄이 없음 — N-CS-06) → I0가 실제 리그(`loadout_resolver`)로 바꾸고 문구를 걷음(NOTES_I0 1절 9 · CR-I0-11).
- P6 메모에서 "원형 = 뒤 Phase"로 남긴 새 변형 기록은 찾지 못했다. 남은 견본: 바람방울 견본 모듈 `tests/fixtures/modules/p6_bells/sample_bells/`(`modules/` 밖 — NOTES_T 3절) · 저장 견본 `tests/fixtures/saves/v1/`(NOTES_T 2절).

## 4. 자동 대리 점검 · 그림 확인 · 측정

### 4.1 자동 대리 점검(실제 셸 · 실제 입력 — NOTES_I0 3절 · NOTES_D)

| 언제 · Core | 실행 | 결과 | 근거 |
|---|---|---|---|
| 0.3.0 태그 전(미리 합치기 `dd24018`) headless | `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` | 대리 점검 CD-P6-01~09 → BUG-0066~0069 고침(미리 합치기 1차 = BUG-0065) · 고친 뒤 모두 PASS · `p6_bells` 32/32 · 변이 24 모두 잡힘 | NOTES_I0 2 · 3절 · D-116 |
| 0.3.0 창(`pw_tour2` — ko · 1280×720) | `p6_tour` | 통과 — 제품 읽어 주기 ko 음성 9 · W1 끝 업적 6 · 레벨 10 · 코인 730 · 모자 메시 = 상태 미리보기 = 허브 = 퍼즐 보코 | NOTES_I0 3절 끝 |
| 0.3.0 + G-1′ headless | `p6_full` · `p6_full_kbd` · `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` · `p6_boko` | 1049/1049 · **90/92**(멈춘 곳 = BUG-0072) · 337/337 · 126/126 · 27/27 · 72/72 · 62/62 | NOTES_D 4절 · D-118 |
| 0.3.1 전(F1 가지) headless | `p6_full_kbd` | 92/92(BUG-0072 고친 뒤) | NOTES_F1 1절 8 |
| 창(main `3fc01b4` — 단계 6 병합 뒤 · I1 전, 2560×1440) | `p6_boko` Compact · Regular · `p6_full_kbd` | PASS(오류 0) | D-121 |

- 검출기 판별력: 제품 고장 10개(FI-1~8 · 7b · 9) — 잡힘 8 · 경고 1(FI-9 — 설계대로) · 효과 없음 1(FI-7 — 이 크기 · 데이터에서는 칩 말풍선 자리 고침이 없어도 겹치지 않음, 판별력은 FI-7b가 봄)(NOTES_D 1절 7 · 6절).
- 대본이 보지 않는 것: 재미 · 읽힘 · 손맛(NOTES_I0 3절 머리) · 🔊 소리 자체(headless = 가짜 포트 `said` 수 — NOTES_D 4절) · 그림 판정(headless = `UI_TOUR SHOT_SKIPPED` — NOTES_D 4절).

### 4.2 W2 화면 순회(기준 그림)

- 앞 창 게이트 8ljd W2 48/48 PASS(D-122) · 이 게이트 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none` · 경고 1 "W2 사람 확인 요청 — 그림 차이 0 · 기준 없음(후보) 48"(자동 실패 아님 — `summary.md`).
- **기준 그림이 아직 없다** — P4 · P5 후보도 승인 전이다(PHASE5_REPORT §4.2 · D-092). P6에서 기준 그림을 승인한 기록은 찾지 못했다. 그래서 48장은 모두 **사람 승인 대기 후보**이고 차이 비교 대상이 없다.
- 모니터 조건: 주 모니터 논리 크기 2560×1440 미만이면 게이트 스크립트가 돌지 않고 끝난다(`run_windowed_gate.sh` 머리 6~9줄 · D-108). P6-M 동안 주 모니터가 1920×1080으로 바뀌어 창 측정 · 창 게이트가 한동안 막혔다(NOTES_M 6절 — 측정 조건 사건).

### 4.3 BUG-0064 — 보코 몸 색 ↔ 타일 구분(실제 화면 측정)

- 첫 창 측정(D-121): 유효 80 중 68(12개 = 보드 카메라가 색 사이에 다시 맞춰짐 — 측정 도구 결함) · ΔL\* 중앙값의 중앙 17.2(Compact) · 18.2(Regular) · 제안 명도 규칙은 26/40 FAIL → **명도만 보는 잣대가 맞지 않음**.
- 다시 잼(P6-M — 카메라 고정 · 80행 모두 유효): 규칙 ② 후보 통과 수 R1 76/80 · E1 80 · E2 75 · R2 78 · 옛 규칙 27(측정 기록 6절) → **Q-6M-1 = R1**(가장자리 ΔE00 p10 ≥ 13 그리고 영역 ΔE00 ≥ 12 — 눈으로 약한 공장 허브 라벤더를 떨어뜨리는 유일한 후보) → GAME_DESIGN v0.4.14 · BUG-0064 하 · 분석됨 · 떨어지는 4칸의 그림 몫과 `@test-id BUG-0064`는 Phase 7 · **사람 아트 리뷰 대기**(D-122 · INDEX §5).

### 4.4 측정(실측 M4, 기준 기기 아님 — 참고, `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` · D-122)

| 항목 | 값 | 기준 | 결과 |
|---|---|---|---|
| REQ-UI-016 덮개 밖 > 50 ms 틀 | 보코 동작 · 토스트 · 방울 · 모달 닫기 · 쉬어 가기 = 0 · 한 번 생기는 틀: 메인 → 월드맵 ~97 · 보상 ~52 · **설정 열기 107~119** · 보코 상태 열기 52~59 · 배움 노트 열기 ~67 ms | PERFORMANCE_PLAN §5.8 덮개 밖 > 100 ms 0회(모달 열기도 든다 — Q-6M-2) | 설정 열기 넘음 → BUG-0089(측정 기록 1절) |
| 보코 상태 미리보기(E-14) | 닫으면 해제 90/90 · 자원 · 노드 수 처음 값 · RSS 10번에 +3~5 MiB · 월드맵 위 열기 196.6 · 206.3 ms | ADR-0024 "닫으면 해제" | 해제 맞음 · RSS 추이 판정 불가 · 열기 = BUG-0089(측정 기록 2절) |
| 음악 | OggVorbis 압축 7.5 MB 통째 메모리 · 곡 바꿀 때 틀 최대 32~41 ms · RSS 바퀴마다 +13 MiB · 최대 413.6 MiB | RSS ≤ 600 MiB | 넘음 없음 · 추이 = P7 PT-05(Q-6M-4)(측정 기록 3절) |
| 회귀(같은 시각 A/B) | 퍼즐 여유 틀 1.98 → 4.51 · 2.44 → 5.30 ms(+117~+128 % — `da44ea1`부터) · 허브 여유 틀 +45~94 % · draw call +13~21 %(바람방울 반짝 입자 — 끄면 1.80 ms) · discover 65.9 ms(+10~12 % — 예산 300의 22 %) · VM · 전환 · 월드맵 10 % 안 | P3 · P4 값 대비 10 %(PERFORMANCE_PLAN P6 행) | BUG-0090(중) · Q-6M-6 · Q-6M-7(측정 기록 4절 · NOTES_M 5절) |
| CI 시간(headless 3표본) | C6 2,800.5 · 2,791.7 · 2,995.8 s · PR 2,835.5 · 2,881.7 · 2,811.2 s · SCN-06 최대 427.1 s(`zwle` · `x1cj` · `4hn4`) | 최대 × 5 | 한도 C6 15,000 · PR 16,100 · SCN-06 2,200 s(NOTES_M 7절 · Q-6M-8) |

- Windows 벤치 zip `BoKo_bench_windows_4f19a24.zip`(53,951,473 B · SHA-256 `f85cc64b67da8b43db6ea49738506712f74b6b25729b11071b1cc8f1112a7705` — 측정 기록 5절). **Windows `-P6` 런처가 없다** — zip은 P5 런처 그대로라 P6 측정 몫은 Windows에서 이 zip으로 돌릴 수 없다(N-6M-03 · 측정 기록 8절).
- 측정 조건 사건(숨기지 않음): 다른 프로젝트 시험 프로세스가 코어 하나를 ~100 % 씀(시스템 CPU 13~15 % — MC-2 한도 바로 아래) · 주 모니터 바뀜 · 다른 작업 부하 동안 잰 A/B 둘째 쌍은 버림 · P5 headless 한 번 부하 통제 실패 → 그 한 번만 다시 잼(NOTES_M 6절).
- 원문 §10 목표 대비 판정은 모두 "판정 불가(기준 기기 아님)"다. P6 게이트에 성능 달성 항목은 없다(PERFORMANCE_PLAN P6 행 — 회귀 비교 기록).

## 5. 반박 검토와 수정

| 무엇 | 찾은 것 | 처리 |
|---|---|---|
| 단계 1.5 통합(P6-I0 — 미리 합치기 · 태그 전 대리 점검) | 미리 합치기 1차에서 네 모듈 모두 격리(BUG-0065 — Core 검증기가 `theme.music` Core 키를 막음) · 대리 점검 CD-P6-01~09 → BUG-0066~0069 | 0.3.0 태그 전 고침 · 변이 24 모두 잡힘(D-116) |
| 단계 3(P6-T · P6-D) | BUG-0070~0074(오디오 큐 · 끝낸 스테이지 타일이 다음 미션 수락 · 옷장 초점 · xx 큰 글자 「힌트」 · 포커스 링) | 단계 6 → 0.3.1(D-118 · D-120) |
| R-α 정직성 · 저장 · 출시 준수(기준 `718d098`) | RA-01 방울 보너스 월드당 한 번 아님(BUG-0081) · RA-02 업적 시험 판별력(0082) · RA-03 읽어 주기 마크업(0083 — 실기기 미확인) · RA-04 · 05 라이선스 글 배포(0084) · RA-06 선택 키 하나가 저장 전체 무효 · 플레이 시간 상한(0085) · RA-07 배지 두 번(0086) · **RA-08 결함 아님**("모든 월드" = 설치된 모든 월드 — Plug & Play) · RA-09 모듈 PNG 대장(0087) | F2 · F3 → 0.3.1(D-119 · D-120). 변이 11 모두 잡힘(R-α M1 · M2 포함 — D-120) |
| R-β 화면 · 키보드 · 판별력 · IP | RB-01 모달 닫은 뒤 초점(0075) · RB-02 · 03 쉬어 가기 겹창 + 그 규칙 시험 없음(0076) · RB-04 넘기는 글 링(0077) · RB-05 대화 SCRIPT ERROR(0078) · RB-06 조작 안내 키보드(0079) · RB-07 업적 이름 ↔ 조건(0080) · RB-08 배움 노트 말투 → **반말 통일** 결정 · 독자 IP 목록(7절) → UX-H12 사람 대조에 더함 | F1 · I1 → 0.3.1(D-119~D-121) · IP = §9 |
| P6-I1 통합 | 모듈 대장 대문자 이름이 검사기 소문자 규칙에 격리 → `third_party.md` · IT-SL-08 하네스 낡은 준비 · 같은 뿌리의 잠든 모순 BUG-0088(허용 목록 대문자 — 영향 0) | 0.3.1 · BUG-0088 Phase 7(D-121) |
| 단계 4 측정(P6-M) | BUG-0089 · BUG-0090 · BUG-0064 규칙 다시 씀 · 방울 반짝 비용 | Phase 7 · GAME_DESIGN v0.4.14(D-122) |
| 창 게이트 8ljd | BUG-0091(126건) · 커밋 좁히기에서 BUG-0092 | 0.3.2(D-122 · D-123) |
| P6-FL | 첫 고침 뒤 창 IT-LO-08이 🎬 305×7 조각을 찾음(BUG-0092 둘째 몫) · 진단 중 BUG-0093 | 0.3.2 안 · BUG-0093 Phase 7(D-123) |

- 검토자가 "시도했지만 찾지 못한 것" · unverified 목록은 `PHASE6_REVIEW.md` R-α "시도했지만 찾지 못한 것" · R-β 3 · 5절. 그중 창 확인이 필요한 것(RB-04 그려진 모습 · N-AX-03 3D 위 링 · 🔊 보이기 · 멈추기 · 고대비 × 큰 글자 × xx × Compact 실제 그림 · 꾸미기 23종 3D 모양)은 §9에 넣었다.
- 수정 검증: F1 · F2 · F3의 회귀 시험과 변이(NOTES_F1 · F2 · F3) · BUG-0091 · 0092 회귀 시험 `@test-id BUG-0091`(756 조합) · `BUG-0092`(648) — 고침을 되돌리면 각각 실패(238 · 2,486 · 24 · 4줄 — D-123 · NOTES_FL 3절).

## 6. Mock(테스트 대역)과 실제 기능의 구분 (원문 §16-6)

| 영역 | 실제 | 대역 |
|---|---|---|
| 게이트 시험 | 실제 셸 · 실제 4모듈 · 실제 검증기 · 실제 입력 경로 | TestServices(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink — NOTES_CS 4절 · NOTES_LG 5절 · NOTES_PR 4절) |
| 저장 게이트(IT-SL-07 · 08 · 13) | 실제 `FileSaveStorage`(`user://test/…`) · `SystemClock` · 하위 Godot 프로세스 강제 종료(NOTES_T · NOTES_CS 4절) | FakePlatform · MemoryLogSink(NOTES_T) |
| SCN-06 | 실제 셸 · 실제 4모듈 데이터 · 실제 화면 흐름 · 설정 화면으로 최고 속도 | 컷신은 ⏭로 건너뜀(Q-T-5) |
| 읽어 주기 | 제품 `GodotSpeechAdapter`(창에서 ko 음성 9 — NOTES_I0 3절) · headless는 "못 씀" 길만(NOTES_AX 7절) | 시험 `FakeSpeechPort`(소리 0) · 대리 점검 `LogSpeech`(N-I0-2) · **Windows(SAPI) · Linux(speech-dispatcher) 실기기 미확인**(NOTES_AX · NOTES_F2 7절) |
| 쉬어 가기 · 플레이 시간 | 제품 시계 `PlayTimeClock` · 쉬어 가기 시계(CHANGELOG `[0.3.0]` Changed) | 시험 FakeClock(NOTES_PC 5절) · 대리 점검 `SkipClock`(20분 건너뛰기 — N-I0-2) |
| 보호자 공간 | 제품 지우기 실행기(지우기 전 보관본) | FakePlatform 가짜 사용자 이름(화면에 안 나오는지 단언) · InMemorySaveStorage(NOTES_PC 5절) |
| 소리 | 합성 WAV 31 · 음악 6 실제 파일 · 디코드해 다시 재는 음량 시험(`test_sfx_levels` — NOTES_SN) | 귀로 듣는 판정 없음 — 사람(§9) |
| 모듈 경우(MT) | 제품 검증기 | FakeModuleProbe · InMemoryModuleSource(NOTES_PR 4절) |
| 자동 대리 점검 | 실제 셸 · 실제 마우스 · 키 · 허브 걷기(텔레포트 없음) | 시작 저장 견본 · `SkipClock` · `LogSpeech`(NOTES_I0 3절 머리) |
| G-3 리허설 | 임시 작업 트리에 예제 `sky_garden`을 꽂고 import · 검증 · 시험 전체 | `sky_garden`은 예제(출시 월드 아님) |
| BUG-0064 측정 | 창 렌더 그림(Compact · Regular) | 측정 도구 `boko_sep.gd`(제품 아님 — NOTES_D 5절) |
| 측정 | 벤치 빌드 · 실제 4모듈 | M4 = 참고값 · 같은 기계에 다른 프로젝트 부하(NOTES_M 6절) |

## 7. 미구현 · 미룸 (숨기지 않고 적는다)

| 항목 | 언제 | 결정 · 근거 |
|---|---|---|
| 허브 놀이 요소 셋(로보 공장섬 컨베이어 올라타기 · 별항구 낮은 중력 · 실시간 칠판) | v1.1 | D-112 ②(U-1 — 원문 요구 아님) |
| **BUG-0093** 설정 「화면」 · 「게임」 탭 선택 단추 줄 넘침(en · large 1280×720 포함) + 화면 순회에 두 탭 더하기 + `@test-id BUG-0093` | Phase 7 다음 Core PATCH | 중(추정) · 분석됨 — D-123 · INDEX §5(12절 9에서 심각도 · 때 승인 요청) |
| **BUG-0088** 모듈 최상위 허용 파일 이름(README · CREDITS · LICENSE)을 소문자로 | Phase 7 다음 Core PATCH | 하 · 영향 0 — D-121 Q-I1-1 · INDEX §5 |
| **BUG-0064** 그림 몫(떨어지는 4칸 색 · 바닥 · 윤곽선) + 회귀 시험 | Phase 7 | D-122 Q-6M-1 · INDEX §5 |
| **BUG-0089** 모달 열기 첫 틀 > 100 ms(설정 · 월드맵 위 보코 상태) | Phase 7 최적화 · 다음 Core PATCH | 하 — D-122 Q-6M-2 · 3 |
| **BUG-0090** 퍼즐 화면 여유 틀 ×2.2(`da44ea1`부터 — 원인 노드 못 좁힘) | Phase 7 첫 최적화 | 중 — D-122 Q-6M-5 |
| 바람방울 반짝 입자 비용(허브 +45~94 %) | Phase 7 RD-LOW 측정으로 고칠지 결정 | 결함으로 세지 않음 — D-122 Q-6M-6 |
| RSS 추이(보코 상태 10번 +3~5 MiB · 음악 바퀴마다 +13 MiB) | Phase 7 PT-05 긴 놀이 측정 | D-122 Q-6M-4 |
| `discover_all` 글 검사 줄이기(+10~12 %) | 다음 Core 판 후보 | D-122 Q-6M-7 |
| Q-I1-3 모듈 자기 라이선스 `.txt` 배포(`modules/*/licenses/*.txt`를 내보내기 포함 목록에 한 번) | Phase 8 | D-121 — 지금 그런 모듈 없음(G-1 그대로) |
| 엔진이 쓰는 서드파티 고지 전문(FreeType · HarfBuzz 등) | Phase 8 포장(`THIRD_PARTY.txt`) | NOTES_F3 R-F3-3 · ADR-0027 |
| Q-F1-3 스테이지 선택이 `MissionOffer`를 스스로 채움 → MissionService로 | v1.1(다음 MINOR) | D-120 — 기술 부채 기록 |
| 클릭 이동 길 찾기(내비게이션 메시) | v1.1 | D-115 Q-EX-3 · UI_UX_SPEC U-UX-15 |
| 엔딩 = W1~W4 주제 메들리(지금은 희망찬 엔딩 곡 하나) | 미룸 | D-114 Q-SN-2 · NOTES_SN N-SN-15 |
| 앰비언스 | 미룸 | D-111(조사 권장안 채택) |
| 새 블록 "NEW" 띠 저장(지금은 그 실행 동안만) | 미룸 | D-114 Q-ED-2 |
| (Could) W1 루미 대화 훅(모듈 스크립트) | 미룸 | NOTES_C 진행 표 4 · 6절 |
| 읽어 주기 Windows · Linux 실기기(음성 목록 · SSML 이스케이프 — Linux만 평문으로 돌릴지) | 사람(Windows) · Linux는 연기 | NOTES_AX(U-UX-14) · NOTES_F2 7절 · N-F2-03 · D-040 |
| Windows `-P6` 런처(N-6M-03) | 다음 측정 전 | NOTES_M 3절 · 측정 기록 8절 |
| 기준 기기(RD-LOW) 측정 | Phase 7 | 측정 기록 8절 · D-028 |
| 창 회귀를 기록과 같은 조건(2560×1440 · 1920 창)으로 다시 재기 · BENCH-08 discover 첫 계단(~+3 ms) 원인 | 미룸 | 측정 기록 8절 |
| BENCH-03 5회 반복(PT-04) | Phase 7 전체 측정 | PHASE5_REPORT §7(P6에서 하지 않음) |
| Linux 실행 확인 | 사용자 지시로 연기 | D-040(OD-06) |
| BUG-0060 숲섬 허브 큰 버섯 소품(분홍 갓 `#E46F9C` + 흰 점 — `presentation/procedural/lowpoly_forest.gd` 97 · 121줄) | 사람 대조 뒤 G-1′ | 미정 · 열림(사람) — INDEX §3 |
| CI 시간 한도 다시 정하기 — W1 3,400 → 3,500(684.4 × 5 = 3,422) · C6 · PR 한도와 `test_puzzle_board_not_covered` 시간(이 게이트 PR 701.8 s 이상치) | Phase 7 첫 커밋 · 첫 CI 표본들 | D-124(§2.1 게이트 회차) |
| BUG-0058 보상 화면 전용 키 시험(보상 모달에서 Backspace가 닫지 않음) — 고침은 P6-CS가 했고(N-CS-09 · 아래 10절) 규칙 시험은 확인 상자 모달로 잰다 | Phase 7(시험 한 줄 — 권장) | D-124 · INDEX §3 |
| `check_required_tests.py --evidence`(VR-4 · 사람 증거 대응 판정) | 코드 없음 — Queen 수작업 | SURVEY_TESTS 26 · 58줄 |
| 알려진 한계: 지수 증가 문자열(BUG-0006 보류) · 대리 점검 한계 N-RF-01(BUG-0057 보류) | 기록 | INDEX §2 · §3 |

## 8. 결정 · 기록 (Phase 6 중)

BRIEF **D-110~D-124**(착수 사용자 결정 OD-28 · OD-10 · OD-17 · OD-23 · 계획 · U-1 v1.1 · 사람 몫 대기 · 단계 0~6 병합과 결정 · Core 0.3.0 · 0.3.1 · 0.3.2 태그 · 측정 결정 Q-6M-1~8 · FL 처리 · 게이트 PASS 뒤 결함 `검증됨` · CI 한도 개정 예정 — D-124). 계획 · 브리프: `PHASE6_PLAN.md` · `PHASE6_STEP1_BRIEF.md` · `PHASE6_STEP15_BRIEF.md` · `PHASE6_STEP3_BRIEF.md` · `PHASE6_STEP5_BRIEF.md` · `PHASE6_STEP6_BRIEF.md` · `PHASE6_STEP4_BRIEF.md`. 착수 조사 `PHASE6_SURVEY_TESTS.md` · `PHASE6_SURVEY_STRUCTURE.md`. 반박 검토 `PHASE6_REVIEW.md`. 결함 기록부 `docs/quality/defects/`(P6 단계 0에 만듦 — 옛 63줄은 표 한 파일, BUG-0064부터 파일 — Q-S-3 D-113). 정본 판(이 보고서를 쓸 때 각 문서 변경 이력 끝 줄): ARCHITECTURE 0.9.20 · DATA_MODEL 0.7.18 · MODULE_SYSTEM 0.7.21 · UI_UX_SPEC 0.4.21 · GAME_DESIGN 0.4.14 · CODING_ENGINE 0.4.11 · TEST_PLAN 0.7.27 · PERFORMANCE_PLAN 0.5.7.

**CI 시간 상한**(3표본 최대 × 5 — D-122 Q-6M-8 · TEST_PLAN v0.7.27): C6 9,900 → **15,000 s** · PR 11,000 → **16,100 s**(안쪽 한도 합 16,020) · SCN-06 1,500 → **2,200 s** · W1 3,000 → **3,400 s**(창 표본 1개 — 8ljd 665.1 s) · W2 1,500 그대로(P5-M 160.4 · 8ljd 200.0 s). `run_tests.sh` 기본 · `plug_rehearsal.py` 안쪽 `tests` 한도도 같은 값(`tools/ci/ci_pipeline.py` 주석 · `86ab840`).

## 9. 사람 확인 대기 — 사람만 할 수 있는 점검

| # | 무엇을 | 왜 사람이 | 자동이 잰 것(참고) | 근거 |
|---|---|---|---|---|
| 1 | **MAN-P6-01** — 새 게임 → 4개 월드 전체 → 보상 · 업적 · 꾸미기 확인(나눠도 됨 · 저장 이어 하기 포함) | 작성자 아닌 사람의 플레이(재미 · 막힘 · 읽힘) | SCN-06 · `p6_full` 1049/1049 · `p6_full_kbd` 92/92(§4.1) | TEST_PLAN MAN-P6-01 행 · D-112 |
| 2 | **UX-H01~H14** — P6 새 화면(보코 상태 · 배움 노트 · 보호자 공간 · 쉬어 가기)과 P5 새 화면(끝 화면 · 힌트 2 · 3단계 · 함께 풀기) 포함 | 작성자 아닌 어른 리뷰어 | UX-A01~A11 · UX-H10 금지 표지 도구 · UX-H13 대비 숫자 4.55 · 10.52(headless 테마 값) | UI_UX_SPEC §11.5 P6 행 · D-112 · NOTES_D 4절 |
| 3 | **어린이 확인(163 ②)** — PRD §7.3 목표 대비 | 아이 | — | **판정 불가**(OD-23 · D-110 · REQ-PLAY-016~020 미확인) |
| 4 | **독자 IP 대조(UX-H12 · MAN-BRAND-01 — 리뷰어 2명)**: ① 밀짚 챙모자 `core.cos_hat_straw` ② W3 버섯 모자 `mystery_forest.cos_hat_mushroom` ③ 탱글이 구름친구 `core.cos_acc_tangly` ④ 숲섬 허브 큰 버섯 소품(BUG-0060) ⑤ 왕관 · 톱니 헬멧 · 우주 헬멧 모양 ⑥ 꾸미기 7 · 바람방울 · 아이콘 40의 독창성 · 24 px 가독성 ⑦ 앞 Phase IP 줄(BUG-0024 · 0025 · 0053) | 실제 작품과 나란히 대조 — R-β의 지적은 글로 한 추론이다(그림 비교 아님) | 코드 사실(이 보고서를 쓸 때 `presentation/procedural/lowpoly_cosmetics.gd` · `npc_parts.gd` · `lowpoly_forest.gd`를 읽음 — 닮음 판단 아님): ① 밀짚 `#F2D37A` 챙 · 원기둥 + 띠 `#FF7A59`(주황빛 빨강) + 앞 크림 꽃 ② 0.2.2부터 흰 점 없음(이끼 갓 · 흙 테 · 안개 줄 · 반딧불 꼭지 — GAME_DESIGN §7.6 v0.4.8) — R-β 7절의 "빨간 갓 + 흰 점"과 다름 ③ 구름 색 `#F4F7FB`(흰빛) · 왼 어깨 위에 둥실 — R-β 7절의 "노란 구름"과 다름 ④ 분홍 갓 `#E46F9C` + **흰 점**(지금도) | D-119 · UI_UX_SPEC UX-H12 행 v0.4.19 · REVIEW 7절 · NOTES_AR N-AR10 · INDEX §3 |
| 5 | **문구 톤** — 업적 설명 21쌍(정본에 없어 P6-PR이 씀 — N-PR-05) · 「효율 장인」을 바꾼 말 · 「오뚝이」 · 「다시 일어서기」 · W4 완료 업적 en 구두점 · 배움 노트 반말 · 보호자 공간 약속 문장(금지 낱말 없이 뜻으로 — Q-PC-4) · en 허브 안내 "Find a friend with a ! above"(BUG-0059 말맛 — N-EX-13) | 말맛 · 이해 | 글자 수 규칙 · UX-H10 금지 낱말 검사 | REVIEW 7절 · D-119 · NOTES_PR · NOTES_PC N-PC-15 · NOTES_EX N-EX-13 |
| 6 | **소리 귀 확인** — 효과음 31 · 음악 6곡이 이음매 없이 도는지 · 분위기(숲 곡 태그 "melancholic") · 엔딩 한 곡 · 필터 값 · 음량 | 귀 | 시작 · 끝 0.5 s RMS 비교 · 디코드 음량 시험 | NOTES_SN 진행 표 · 3절 |
| 7 | **BUG-0064 아트 리뷰** — 규칙 ② R1에서 떨어지는 4칸(공장 허브 라벤더 등) · 금빛 보코가 하늘 반사 없는 배경에서 겨자색으로 보임(N-AR09) | 눈 | 80칸 측정 R1 76/80(§4.3) | D-121 · D-122 · NOTES_AR N-AR09 |
| 8 | **W2 기준 그림 후보 48장 승인**(이후 차이 비교의 기준) | 디자인 의도 판단 | 후보 48 · 기준 없음 → 비교 안 함(§4.2) | D-122 · 이 게이트 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none` · D-092 |
| 9 | **설정 정보 탭** — `run_game.sh --fresh` → 설정 → ℹ 정보 → Tab · [전문 보기] · PageDown, 포커스 테두리 · 글 잘림(1280×720 · 큰 글자 · 고대비) | 창에서 사람 눈 | UX-A03 창 0줄(0.3.2 뒤 — NOTES_FL 4절) | NOTES_I1 7절 · NOTES_F3 |
| 10 | **창 확인(그림을 사람 눈으로)**: 배움 노트 글 쪽 초점 표시(RB-04) · 3D 위 포커스 링(N-AX-03 · Q-D-3) · 🔊 보이기 · 누르면 멈춤 · 창을 떠나면 멈춤 · 고대비 × 큰 글자 × xx × Compact 실제 그림 · 꾸미기 23종 3D 모양 · 끌기 미리 보기(U-UX-21 — "P6 사람 확인(끌기 시연) 뒤") | headless는 값만 봄 | H13 숫자(headless) · 창 UX-A03 | REVIEW 5절 "창 확인 필요" · NOTES_F1 6절 · UI_UX_SPEC U-UX-21 |
| 11 | **읽어 주기 실기기** — `&` · `<` · `>` 글을 바르게 읽는가(미션 m05 en · 배움 노트 「작다(<)」 · W4 s09 힌트 2) · Windows 음성 목록 | Windows(SAPI) · Linux(speech-dispatcher) · macOS 기기 | 어댑터 순수 함수 시험(BUG-0083) | NOTES_F2 7절 · NOTES_AX(U-UX-14) |
| 12 | **Windows N-6M-03 · 기준 기기 측정** — P6 Windows 런처를 만든 뒤 `BoKo_bench_windows_*.zip`을 기준 저사양 PC에서 | 기기가 사용자에게 있음 | M4 참고값만(§4.4) | NOTES_M 3절 · 측정 기록 5 · 8절 · D-028 |
| 13 | **MAN-SAFE-01(P6 몫)** — 새 문장 · 보호자 공간 · 꾸미기 · 업적이 콘텐츠 적합성에 맞는지 · 광고 · 결제 · 외부 링크 · 계정 화면 0 | 판단 | UX-H10 금지 표지 도구 · 라이선스 원문 예외(Q-F3-2 · Q-I1-2) | TEST_PLAN MAN-SAFE-01 행 · SURVEY_TESTS A-3 |
| 14 | **Phase 5에서 넘어온 1~13과 거기 묶인 Phase 4 몫 1~22**(PHASE5_REPORT §9 — D-109 "나중에"). P6가 바꾼 것: P5 #3 en "Find a friend with !" → 문장 고침(BUG-0059 — 말맛은 위 5) · P5 #7 W2 48장 → 위 8 · P5 #9 R-1 · R-3 칩 말풍선 → ED가 고침(N-ED-03 · 04 — 창 그림은 위 10) · P5 #10 Windows zip → 위 12 · P5 #1 숲섬 허브 버섯 → 위 4 ④ | `PHASE5_REPORT.md` 9절 | — | D-109 ④ |

## 10. 남은 것 · 미결정

| 항목 | 내용 | 언제 |
|---|---|---|
| 게이트 값 | run `20261219T064745Z-f4182ea-yarq` 값으로 §0 · §2 · §2.1 · §11을 채움 | **했음**(D-124) |
| 게이트 증거 | `docs/phase-reports/evidence/P6/20261219T064745Z-f4182ea-yarq/` 저장(`save_gate_evidence.py` — P5 선례) · verdict.json SHA-256 `beb93b983e4121fa1c768ef9854055e33ec2c279a1368e3ab079f59942ae9519` | **했음**(D-124) |
| 결함 상태 `수정됨` → `검증됨` | `수정됨` 28건 — 상 1(BUG-0065) · 중 14(0066 · 0067 · 0071 · 0072 · 0074 · 0075 · 0076 · 0077 · 0079 · 0081 · 0082 · 0083 · 0084 · 0085) · 하 13(0022 · 0059 · 0063 · 0068 · 0069 · 0070 · 0073 · 0078 · 0080 · 0086 · 0087 · 0091 · 0092) → `검증됨`(R5 BUG 25건 ok). BUG-0083 "실기기 대기" · 0072 · 0077 창 확인 · 0022 그림 · 0059 말맛 줄은 그대로 남김 | **했음**(D-124 · INDEX §4 — 열린 것 46 → 15) |
| INDEX 낡은 줄 | P6에서 고쳤는데 상태가 "열림"으로 남아 있던 3줄을 Queen이 코드 · 메모와 대조해 `검증됨`으로: **BUG-0016** 고대비(P6-AX `6001322` · `test_high_contrast_theme.gd` — 그림은 사람 §9-10) · **BUG-0058** Backspace(P6-CS N-CS-09 — `ui_manager.gd` `_on_action`: 맨 위가 모달이면 Backspace의 `ui_back`을 버림, 보상 화면 = 모달 `&"reward"` · 시험은 확인 상자 모달로만 — 보상 전용 시험 §7) · **BUG-0061** W4 s12(P6-C `fb9f0ff` — 개념 필수성 "필수(확인 범위)", NOTES_C 2절). 이 보고서 초안 7절의 "BUG-0058 결정 없음 · 보상 화면 해당 여부 확인 못 함"은 틀렸다 — 바로잡음 | **했음**(D-124) |
| BUG-0093 심각도 · 때 | 중(추정) · Phase 7(D-123) — 12절 9 | 사용자 승인 |
| W1 한도 표본 | 3,400 s는 창 표본 1개로 정함 — 이 게이트 W1 684.4 s가 둘째 표본 → × 5 = 3,422 > 3,400 → **3,500으로 올림**(Phase 7 첫 커밋 — D-124) | Phase 7 첫 커밋 |
| Windows 기준 기기 측정 | §9-12 — 저사양 조건 미확인(매 Phase 보고에 다시) | 사용자 일정 — 늦어도 P7 |
| §9 사람 확인 | 위 목록 | 사용자 일정 — 또는 이름으로 승인 |
| Linux 실행 확인 | 사용자 지시로 연기(OD-06 · D-040) | 사용자가 정할 때 |

## 11. Phase 7 착수 가능 여부

- **자동 판정**: 게이트 run `20261219T064745Z-f4182ea-yarq` = **`PASS failed_checks=0`** · R1 `required=663 missing=0` · R3 `not_executed=0 failed=0` · CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=8 pass=8 fail=0` · PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` · M3 `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157` · S1 `stage_list 44 = CLI 44 = 기준 해답 시험 44 · 실패 0` · W2 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none`. → 162 · 164 = 통과(자동 행). 161 · 163 = 자동 몫 통과.
- **자동으로 끝나지 않는 것**: 161 MAN-P6-01 대기 · 163 ① UX-H01~H14 대기 · 163 ② 판정 불가 · 163 ③ 사람 몫 미정 → **기준 이름 지정 승인 없이는 넘어가지 않는다**(G-RULE-3 · 6 · 7 · D-112).
- **남는 것**: §9 사람 확인(통과로 세지 않음) · §7 미룸(특히 BUG-0093 · 0089 · 0090 · 0088 · BUG-0064 그림 몫) · Windows · 기준 기기 측정.
- **Phase 7로 넘기는 일**: 원문 §13 Phase 7(게이트 REQ-PROC-171~174 — 크래시 없음 · 심각한 성능 문제 없음 · 메모리 누수 확인 · 목표 성능 보고, TEST_PLAN §6.2) + 위 결함 다섯 · 바람방울 반짝 비용(RD-LOW) · RSS 추이(PT-05) · BENCH-03 5회(PT-04) · Windows `-P6` 런처 · 기준 기기(RD-LOW · RD-NORMAL) 측정. **기준 기기가 없으면 REQ-PROC-172 등은 판정 불가**이고 사용자 예외 승인 없이는 P8로 못 간다(TEST_PLAN §6.3 표).

## 12. 사용자에게 요청하는 승인

1. **Phase 6 결과 승인 → Phase 7 시작** — 게이트 run `20261219T064745Z-f4182ea-yarq` `PASS failed_checks=0`(앞 창 게이트 8ljd는 W1 BUG-0091로 FAIL → Core 0.3.2로 고친 뒤 다시 돌림, §2.1)
2. **REQ-PROC-161 「전체 게임 흐름 검증」** — 자동 몫(SCN-06) 통과, **MAN-P6-01은 사람 확인 대기인 채로**(D-112) 넘어가는 것
3. **REQ-PROC-162 「진행률 저장 검증」** — 자동 행 통과(IT-SL-07 · 08 · 09 · 10 · IT-SM-11)
4. **REQ-PROC-163 「UX 검증」** — ① 자동 몫(UX-A01~A11) 통과, **UX-H01~H14는 대기** ② **어린이 확인 = 판정 불가**(OD-23) ③ 자동 몫 열린 '상'(추정) 0, **사람 몫은 미정(대기)** — 이 세 가지를 이름으로 지정해 넘어가는 것
5. **REQ-PROC-164 「오류 및 예외 상황 검증」** — 자동 행 통과
6. **§2.2 Core 쪽 변경 목록 수용** — 0.3.0(계획 MINOR) · 0.3.1(단계 6 PATCH) · **0.3.2(0.3.1 동결의 예외 — 게이트를 막은 BUG-0091 · 0092만, D-122)**, 네 모듈 `minimum_core_version` 0.3.0 · `module_version` 1.1.0
7. **§9 사람 확인 목록을 나중에 직접 점검하기로 하고 지금은 넘어가는 것**(통과로 세지 않음) — MAN-P6-01 · UX-H01~H14 · 독자 IP 대조(밀짚 챙모자 · 버섯 모자 · 탱글이 구름친구 · 숲섬 허브 큰 버섯 BUG-0060 등) · BUG-0064 아트 리뷰 · W2 기준 그림 후보 48장 · 설정 정보 탭 사람 확인 · 문구 톤 · 소리 귀 확인 · 창 확인 · 읽어 주기 실기기 · **Windows N-6M-03과 기준 기기 측정** · MAN-SAFE-01 · Phase 5 · 4에서 넘어온 것
8. **§7 미룸 목록 수용** — BUG-0088(P7 Core) · BUG-0064 그림 몫(P7) · BUG-0089 · 0090(P7) · BUG-0093(P7) · 바람방울 반짝 비용(P7 RD-LOW) · RSS 추이(P7 PT-05) · Q-I1-3(P8) · Q-F1-3 MissionService(v1.1) · 허브 놀이 요소(v1.1 — D-112) · 읽어 주기 Windows · Linux 실기기 · Windows N-6M-03 · 기준 기기 측정 · 그 밖 표의 줄(엔딩 메들리 · 앰비언스 · NEW 띠 저장 · 내비게이션 메시 · 루미 대화 훅 · 엔진 서드파티 고지 P8 등)
9. **BUG-0093 심각도 · 때** — 중(추정) · Phase 7 다음 Core PATCH(D-123 — 창 게이트 순회 밖이라 게이트를 막지 않음, en · 1280×720에서도 18 px 넘침)
