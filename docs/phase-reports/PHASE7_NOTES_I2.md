# Phase 7 메모 — P7-I2 단계 3 통합: 대리 점검 한 바퀴 · Core 0.3.3 판 올림 (작업자 메모, 정본 아님)

> 지시: Queen → P7-I2(2026-12-20 — `PHASE7_PLAN.md` 작업 분해 3행 "P7-I 통합 · 0.3.3" 남은 몫, BRIEF D-146 ~ D-149). 기준 커밋 = main `0f8d75b0`(D-149 — 작업 트리가 그 커밋에서 시작, 깨끗함 확인).
> 가지 `worktree-agent-aa30e352fbd677699`. **push · 태그 없음**(태그 `core-v0.3.3` = Queen).
> 읽은 것: `PHASE7_PLAN.md`(작업 분해 3단계 행 · 54 · 55 · 69 · 82줄) · BRIEF D-130 ~ D-149 · `PHASE6_STEP3_BRIEF.md` 3절 · `PHASE6_NOTES_D.md`(1 · 4 · 6절) · `PHASE6_REPORT.md` 4.1절 ·
> `PHASE6_NOTES_I1.md`(0.3.1 판 올림 꼴) · 0.3.2 판 올림 커밋 `ea33f2f3` · `PHASE7_NOTES_{I1,O3,R}.md` · 결함 파일 BUG-0064 · 0088 · 0089 · 0090 · 0093 ~ 0097 ·
> MODULE_SYSTEM 10.3절 "Phase 7" · 도구 `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check,ui_w2.sh}` · `presentation/app/debug/ui_tour.gd` ·
> `tests/unit/tools/test_uxh_check.gd`.
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/i2/home`(시작 때 `tools/ci/to 600 tools/ci/g --headless --path . --import` exit 0). 임시 파일 = `build/scratch/i2/`(git 무시 — 대본 결과 · 로그).
> **화면 = 잠김**(`CGSSessionScreenIsLocked` = true — 작업 시작 · headless 동안 · 끝 CI 동안 · 주 모니터 1920×1080 하나) → 2026-12-21 03:39 풀림 뒤 창 몫(5절 — 모니터가 둘로 바뀜). 게이트 조건(단일 2560×1440) 아님.
> **이 대리 점검은 사람 몫(MAN-P6-01 · UX-H 사람 행 · 아이 확인)을 대신하지 않는다**(D-052 · D-112 — NOTES_D 머리와 같음). 시간 값은 판정 · 주장에 쓰지 않는다
> (다른 프로젝트 node 프로세스 부하 — 시작 때 load 10 안팎 · 대본 둘 + GdUnit 하나를 나란히 돌림).

## 1. 진행 표

| 할 일 | 상태 | 커밋 · 근거 |
|---|---|---|
| A-1 headless 대리 점검(대본 7 · ui_tour 둘 · 접근성 suite 11) | **끝 — 모두 PASS · 결함 0** | 2 · 3절(main `0f8d75b0`) |
| A-2 창 대리 점검 | **끝** — 대본 3 · ui_tour · W2 · 창 suite 15/16 통과, **UX-A03 실패 = 창 조건 어긋남뿐**(모니터 — 제품 결함 아님) · 첫 레인 대본 둘은 사람 손(환경)으로 실패 → 다시 PASS | 5절 · 이 커밋 |
| A-3 다섯 모드 덮음 정리 | 끝 | 4절 |
| B Core 0.3.3 PATCH(태그 없음) | **끝** — MINOR 사유 없음(7절) | `fdd21bc5` |
| 끝 CI `--phase 7` | **예상한 FAIL 3뿐** — run `20261220T145142Z-fdd21bc-iac7` | 8절 |
| 문서 검사 · 이 메모 | 끝 | 8절 · 이 커밋 |

## 2. headless 대리 점검 — 돌린 것과 Phase 6 값 비교

명령 꼴 = `tools/development/auto_playcheck/run_p4_flow.sh --plan <대본> --headless --out build/scratch/i2/runs/h_<대본>`(대본별 기본 저장 · 시간 한도 = 런처 ·
Compact 1280×720 · 격리 HOME — 런처가 만듦). 두 줄로 나란히(줄 1 = `p6_full` · 줄 2 = 나머지 차례로) + 그동안 GdUnit 묶음 하나(3절). 모두 main `0f8d75b0`(판 올림 전 — 판 글자만 다름).

| 대본 | 시작 견본 | 결과(분석기 마지막 줄) | 걸음 | 시간(참고) | 확인한 것 | Phase 6 값(NOTES_D 4절 · REPORT 4.1절) |
|---|---|---|---|---|---|---|
| `p6_full`(마우스 — 전체 한 바퀴) | 빈 저장 | **PASS** · 검출기 7종 모두 0 · ⑦ 126상태 1,740개 0 | 1049/1049 | 1,110 s | 4월드 44스테이지(기준 해답 · 월드 완료 흐름 · W4 끝 화면) → 업적 21 · 레벨 19 · 코인 2,587 → 그려진 알림(보상 배지 20 · 레벨 업 배너 15 · 업적 토스트 2) → **읽어 주기 켬**(설정 「보기 편하게」 클릭) → 보코 상태 4탭 · 모자 사기 · 입기 → 배움 노트 5탭 · 🔊(도구 음성 `said 1`) → 허브 4곳 바람방울 32 걷기 → `core.ach_bells_all` → 보호자 공간 · 쉬어 가기 → 퍼즐 · 보상 · 🎬. check 213 실패 0 | 1049/1049 · ⑦ 126상태 1,749개 · 업적 21 · 레벨 19 · 코인 2,587 · 배지 20 · 배너 15 · 토스트 2 · check 213 · 1,105 s — **같음**(⑦ 컨트롤 수만 −9: 아래 주) |
| `p6_full_kbd`(키보드만) | 모든 월드 끝 + 코인 300 | **PASS** · 0 | 92/92 | 89 s | 마우스 입력 0 · 설정 → 보호자(Space 꾹) → **읽어 주기 켬(키보드)** → 보코 상태 4탭 → 사기 · 입기 → 배움 노트 · 🔊 → 허브 → 바람방울 → 쉬어 가기 → 📖 → 팔레트 키보드 해답 → 보상 → 🎬 → 옷장 칸 Enter 뒤 초점(BUG-0072 회귀 걸음). check 22 · 토스트 11 | 92/92(P6-F1 BUG-0072 고친 뒤) — **같음** |
| `p6_tour` | 빈 저장 | **PASS** | 337/337 | 257 s | I0 둘러보기 + 그려진 알림(배지 5 · 배너 7 · 토스트 1) · check 75 실패 0 · 제품 음성 포트 탐침 `voices 0 judged=false`(창에서만 판정 — 5절) | 337/337 · check 75 · 253 s — 같음 |
| `p6_menu` | 첫 월드 끝 + 코인 300 | **PASS** | 126/126 | 100 s | check 23 실패 0 · ⑦ 15상태 143개 0 · 🔊 `said 1` | 126/126 · check 23 — 같음 |
| `p6_kbd` | 첫 월드 끝 | **PASS** | 27/27 | 7 s | 키보드 Tab 길 | 27/27 — 같음 |
| `p6_bells` | 모든 월드 끝 | **PASS** | 72/72 | 314 s | 월드 4 × 방울 8 걸어 줍기(`picked 8` × 4) · HUD · 보너스 · `ach_bells_all` · check 21 | 72/72 · 313 s — 같음 |
| `p6_boko` | 모든 월드 끝 | **PASS**(흐름) | 62/62 | 20 s | 4월드 × 허브 · 퍼즐 × 몸 색 5 = 사건 40 모두 `applied=true` — **새 색**(라벤더 `#A7B1FE` · 바다 `#0096D6` — BUG-0064) · `judged=false`(그림 = 창) | 62/62 · 18 s — 같음 |

- 출시 월드 표 대조(`tests/module/content_rules.json` `release_worlds`): 모든 실행 4월드 = 표 4월드 · 경고 0. SCRIPT ERROR · `[BoKo ERROR]` 줄 0(분석기 ② = 0).
- **⑦ 컨트롤 수 1,749 → 1,740(−9)**: 상태 126개 중 보상 화면 9곳(w1 s11 · w2 s01 · s05 · s08 · w3 s06 · s08 · w4 s04 · s10 · s11)만 4 → 3 · 3 → 2(P6-D 실행 `6d9f918`의
  사건 파일과 상태별로 대조). 그 사이 바뀐 것은 Core 0.3.2 P6-FL `2e720f60`(넘치는 보상 몸통의 아래 끝이 🎬 다시 보기 줄을 가로지르면 그 줄 위에서 끊음 — 넘겨서 봄)이고,
  `core-v0.3.2..HEAD`에서 `presentation/menus/reward/**` · `tools/development/ui_check.gd` · `auto_playcheck/**`는 바뀌지 않았다 → **Phase 7 변경 탓 아님**(알림이 많은 보상에서 🎬가
  넘김 영역 아래로 간 것 — 0.3.2 의도대로, 문제 0). 0.3.2 위 `p6_full`과 직접 대조는 하지 않았다(같은 코드 길이라 생략).
- **ui_tour**(디버그 개발 인수 · 격리 HOME · headless): 기본 순회 `BOKO_GODOT_HOME=build/scratch/i2/home_tour tools/ci/to 900 tools/ci/g --headless --path . -- --ui-tour --out=<절대 폴더>`
  → **`UI_TOUR RESULT: PASS shots=0 missing=none waiting=none opened=20 headless=1`**(47 s — 실제 보상 stars 3 · coins 66 · xp 35 · 쉬어 가기 `{"minutes":20}` · 새 블록 카드 ·
  끝 화면 · 보코 상태 4탭 · 배움 노트 5탭 · 🔊 · 보호자 관문/내용 · 설정 소리 · 정보 · 라이선스 · 허브 방울 HUD "방울 0/8" · 잠긴 허브 3 = `P6 SKIP locked`). P6-D 값
  opened=17 + P6-I1 설정 정보 탭 셋(R-F3-6) = 20 — 같음. W2 모드(`-- --ui-tour --w2 --module-root=res://tests/fixtures/modules/p3_engine`) **PASS**(6화면 × ko · en =
  12 `SHOT_SKIPPED` · missing 0 · 47 s). 그림 판정 = 창(5절).

## 3. headless 접근성 suite 묶음 · UX-H13 숫자

`BOKO_CI_PHASE=7 BOKO_GODOT_HOME=build/scratch/i2/home tools/ci/run_tests.sh --report-dir res://build/scratch/i2/gd_a11y --timeout 5400 --add …`(11 suite — 대본 둘과 동시 · 163 s):
**51 testcase · 0 errors · 0 failures**(exit 0 — 끝 엔진 줄 `7 resources still in use at exit`, GdUnit 판정 밖 · D-137과 같은 종류).

| suite | 모드 | 결과 |
|---|---|---|
| `tests/unit/tools/test_uxh_check.gd`(UX-H 검출기 + 실제 셸 화면 순회 H02 · H13 = **움직임 줄이기 × 고대비 × 글자 크기 8조합 × ko · en · xx**) | 다섯 중 넷 | 15/15 · `UXH H13_NUM PASS combos×langs=24 problems=0` · `NOT_JUDGED` 0 · 알려진 결함 줄 0 |
| `tests/integration/ui/test_screen_hit_areas.gd`(넘긴 뒤 히트 영역 — 설정 탭 포함) | — | 3/3 |
| `test_accessibility_p6.gd` · `test_read_aloud.gd` · `test_p7_o2_voice_list_cache.gd`(BUG-0095) · `tests/unit/infrastructure/platform/test_godot_speech_adapter.gd` | 읽어 주기(+ 고대비 · xx 일부) | 2/2 · 3/3 · 2/2 · 7/7 |
| `tests/unit/presentation/ui/test_high_contrast_theme.gd` · `test_p6_f1_focus_rings.gd` · `tests/unit/presentation/puzzle/test_overlay_path_numbers.gd`(D-142 — 고대비 불투명 100 %) | 고대비 | 7/7 · 3/3 · 3/3 |
| `test_p7_o2_settings_status.gd`(BUG-0093 · 0089 — 설정 일곱 탭 × 큰 글자 · xx) · `test_p6_fl_layout_fixes.gd`(BUG-0091 · 0092 — 창 7 × 배율 3 × 언어 3 × 글자 2) | large · xx | 3/3 · 3/3 |

**UX-H13 숫자 — 0.3.2(Phase 6 창 게이트 `20261219T064745Z-f4182ea-yarq` C6 로그) ↔ 지금(`0f8d75b0`)** — 실제 셸 화면 순회, headless 1280×720, 테마 값(그림 없이 — N-D07):

| 숫자 | 0.3.2(`yarq`) | 지금 | 문턱 · 판정 |
|---|---|---|---|
| 순회 상태(조합마다 · 첫 조합) | 59 · 62 | **63 · 66**(+4 = P7-O2가 순회에 더한 설정 「화면」 · 「보기 편하게」 · 「게임」 · 「보호자」 탭 — BUG-0093) | — |
| 글자 대비 최솟값 보통 · 고대비 | 4.55 · 10.52 | **4.55 · 10.52**(같은 자리 — 보코 상태 꾸미기 타일 글 · 실패 덧판 응원 글) | 4.5(큰 단추 글 3) · 고대비 7 |
| 대비 미달 글 | 0(24 조합×언어 모두) | **0** | 0(단언) |
| 글 잘림 ko · en | 0 | **0** | 0(단언) |
| 글 잘림 xx(보고만) | 보통 글자 12 ~ 13 · 큰 글자 70 · 합 329줄 10종 | **같음**(합 329줄 · 10종 같은 자리 — 제어 바 상태 칩 · 단추 줄임표 · 퍼즐 브리핑 · 허브 추적기 제목) — 새 설정 탭 넷의 xx 잘림 0 | 보고(Q-D-2 — xx는 번역 여유 보고) |
| 포커스 링 수(조합마다) | 328 ~ 343 | 387 ~ 407(+ 새 설정 탭의 Tab 정지점) | — |
| 링 가장 얇은 두께 보통 · 고대비 | 3 px · 4 px | **3 px · 4 px** | ≥ 2 px |
| 링 대비 최솟값 보통 · 고대비 | 8.12 · 10.52 | **8.12 · 10.52** | ≥ 3 |
| 링 미달 · 링 없음 | 0 · 0 | **0 · 0** | 0(단언 — 알려진 결함 줄 없음) |

→ 최적화 · 고침(O1 · O2 · O3 · LK · R · I1 · D-142) 뒤에도 다섯 모드의 headless 숫자는 0.3.2와 같고, 늘어난 것은 순회가 새로 보는 설정 탭 넷(문제 0)뿐이다.

## 4. 다섯 모드 — 무엇이 어디서 덮였나

| 모드 | headless(이번에 돌림) | 창(5절) | 지금 도구로 못 덮는 것 |
|---|---|---|---|
| **고대비** | UX-H13 8조합 중 4(고대비 켬) × ko · en · xx — 글 대비 ≥ 7 · 링 4 px · 링 대비 ≥ 3(3절) · 테마 · 링 · 발자국 번호 불투명 suite | 창 도구 가운데 고대비를 켜는 것 없음(UX-A03 조합 = 창 · 배율 · 언어 · 글자 크기) — 창 그림 27 · 12장(ui_tour · W2)은 보통 설정, 고대비 그림은 사람 몫 | 대본(`p6_*`)은 설정을 바꾸는 시작 인수가 없어 **고대비 켠 채 놀이 한 바퀴는 없다** · 3D · 그림 위 글과 링(`no_bg` 186 ~ 206)은 숫자 밖 — 창 그림을 사람이 봄(UX-H13 사람 행) |
| **움직임 줄이기** | UX-H13 8조합 중 4(움직임 줄임) × 3언어 — 배치 · 대비 · 링 숫자 같음 · ui_tour W2(`reduce_motion=true` 고정) | W2 12장 PASS(`reduce_motion=true`) · UX-A03 순회도 움직임 줄임으로 잼(창 조건 어긋남 밖 조합 잘림 0) | 대본 놀이 한 바퀴는 움직임 그대로(켜는 인수 없음). 줄인 움직임의 그림 자체(새 블록 카드 같은 그림 0 px · 멈춘 반짝)는 C6 시험(`test_p7_o1_puzzle_redraw.gd` · `test_hub_bells_glint.gd` ⑤ — 끝 CI) 몫 |
| **읽어 주기** | 대본 4개(`p6_full` 마우스 · `p6_full_kbd` 키보드 · `p6_menu` · `p6_tour`)가 설정 화면에서 **실제로 켬** → 🔊 누름 → 도구 음성 `said 1`(글 = 화면 글) · suite 4개(BUG-0095 기억 포함) | `p6_tour` 창 = 제품 음성 포트 ko 음성 **9 · `judged=true ok`** · `p6_full_kbd` 창 읽어 주기 켬(키보드) PASS | 소리 자체 · Windows(SAPI) · Linux 실기기 음성(Phase 6부터 미확인 — REPORT 4.1절) |
| **xx(의사 로캘)** | UX-H13 × 8조합(잘림 = 보고 · 0.3.2와 같음) · BUG-0091 · 0093 배치 suite(xx × 큰 글자) | **IT-LO-08 통과**(xx 기하 · 1920×1080 · 1280×720 실제 창) · UX-A03 xx 조합 잘림 0(창 조건 어긋남 창 셋 밖) · xx 길이 보고 1,966줄(판정 밖) | 대본 놀이는 ko · en(대본에 따라 — `p6_bells` HUD "Bells 8/8") — xx로 놀이 한 바퀴는 없다 |
| **큰 글자(large)** | UX-H13 8조합 중 4(large) × 3언어 · BUG-0091 · 0093 suite · 히트 영역 | UX-A03 큰 글자 조합 잘림 0(창 조건 어긋남 창 셋 밖) | 대본 놀이 한 바퀴는 보통 글자 |

- **조합**: 고대비 × 움직임 줄이기 × 큰 글자 × (ko · en · xx)의 **모든 조합(24)**을 UX-H13 순회가 한 번에 본다(실제 셸 화면 63 ~ 66상태 — 화면 표 전부 + 퍼즐 상태 + 설정 일곱 탭).
  읽어 주기는 그 조합에 들지 않는다(UX-H13 조합 표 = 세 설정 — `uxh_check.gd` COMBOS). 읽어 주기 + 다른 모드의 조합은 지금 도구에 없다 — 놀이 대본에 설정 시작 인수를 더하는 것은 단계 6 선택 후보(9절 Q-I2-2).
- **위험 R-8(최적화가 접근성 · 움직임 줄이기 · 고대비를 깨뜨림)과 이번 점검의 짝**: O1 새 블록 카드(움직임 줄이기 같은 그림 = C6 · 카드 열기 = `p6_full` · `p6_tour` · ui_tour) ·
  O2 설정 줄바꿈(H13 새 탭 넷 × 24 — 문제 0) · 음성 기억(BUG-0095 suite · 대본 🔊) · 보코 상태 미리보기(대본 4탭 · ui_tour) · O3 반짝(대본 `p6_bells` 32 · 움직임 줄이기 대체 = C6) ·
  새 몸 색(`p6_boko` 40 적용 · 판정 = 창) · LK ShaderKeeper · I1 덮개 차례(모든 전환 — `p6_full` 1049걸음 stuck 0) · R 띠(UX-A08 = 끝 CI C6) · D-142 발자국 번호(고대비 불투명 suite).

## 5. 창 대리 점검

**환경**: 화면 = 2026-12-21 03:39(로컬) 풀림 → 걸음마다 다시 확인(잠김 · 다른 Godot · CI 없음). 모니터 = 풀린 뒤 **주 2560×1440@144 + 둘째 1920×1080@60**
(시작 때 1920×1080 하나 — P7-M 메모 "측정 조건 어긋남 — 화면"과 같은 사람 쪽 바뀜 · 이 작업이 바꾸지 않음), 마지막 UX-A03 다시 돌림 끝에는 **다시 1920×1080 하나**(실행 중 2560이 빠짐).
**게이트 대신이 아니다**(게이트 = `run_windowed_gate.sh` · 단일 주 모니터 2560×1440 · Queen). 트리 = 메모 커밋 `1ae7f66c`(깨끗함 — 제품 · 시험 코드는 `fdd21bc5`와 같음).
첫 레인 `build/scratch/i2/lane_windowed.sh` → 사람 손이 닿아(아래 ①) 멈추고, 둘째 레인 `lane_windowed2.sh`(걸음마다 HIDIdleTime ≥ 90 s도 기다림) · 셋째 `lane_a03_debug.sh`(UX-A03만 · `BOKO_UI_DEBUG=1`).

| 몫 | 명령(모두 `caffeinate -dimsu`) | 결과 | 시간(참고) | 보는 모드 · 메모 |
|---|---|---|---|---|
| 키보드 한 바퀴 창 | `tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd --out <폴더>`(Compact 1280×720) | **PASS** 92/92 · 검출기 0 · 그림 18장 모두 판정(밝기 폭 ≥ 0.77 — 빈 그림 0) · check 22 · 토스트 11 | 113 s | 읽어 주기(키보드로 켬) · 대본 밖 마우스 28(막힘 — 키보드 대본이라 영향 없음) |
| 둘러보기 창 | `run_p4_flow.sh --plan p6_tour --out <폴더>` | ① 첫 레인 **FAIL**(3/337 — 첫 누름 `Locale_ko` "mouse reaches no control" · 대본 밖 마우스 45 · 분석기 "환경 간섭 의심" · HIDIdleTime 0 = 사람이 쓰는 중) → **다시 PASS** 337/337 · 그림 47장 판정 · check 75 · 배지 5 · 배너 7 · 토스트 1 · **제품 음성 포트 ko 음성 9 `judged=true ok`** · 대본 밖 입력 0 | 386 s | 읽어 주기 — 제품 `GodotSpeechAdapter` |
| 보코 몸 색 창 | `run_p4_flow.sh --plan p6_boko --out <폴더>` | ① 첫 레인 FAIL(같은 까닭 — 3걸음) → **다시 PASS** 62/62 · 그림 15장 판정 · `BOKO_SEP` 40 모두 `applied=true`(새 색 — 숫자 참고 · 판정 = BUG-0064 시험) | 76 s | — |
| ui_tour 창 | `BOKO_GODOT_HOME=<격리> tools/ci/to 900 tools/ci/g --path . --windowed --resolution 1280x720 -- --ui-tour --out=<절대 폴더>` | **`UI_TOUR RESULT: PASS shots=27 missing=none waiting=none opened=20 headless=0`**(그림 27장) | 51 s | P6 새 화면 그림(사람이 볼 몫 — `build/scratch/i2/runs/w_uitour/`) |
| W2 한 크기 | `tools/development/ui_w2.sh --out <폴더> --sizes "1280x720"` | **`W2_RESULT: PASS shots=12 expected=12 review=0 … missing=none`** | — | 대표 화면 6 × ko · en(`reduce_motion=true`) |
| 창 suite 전부(`tests/ui` — W1과 같은 묶음) | `BOKO_CI_PHASE=7 BOKO_GODOT_HOME=<격리> tools/ci/run_tests.sh --windowed --report-dir res://build/scratch/i2/gd_wnd --timeout 5400` | **16 testcase · 15 통과 · 1 실패(UX-A03 — 아래 ②)** · exit 100 | 1,395 s | 아래 |

창 suite 통과 15: **BUG-0064**(80칸 몸 색 — 새 색 `#A7B1FE` · `#0096D6`, `BOKO_SEP` 줄 323) · **SCN-01** · **SCN-02** · **SCN-03** · **IT-SL-04** · **IT-LO-06**(`seen=160` · 순회 66) ·
**IT-LO-08**(xx 기하 1920×1080 · 1280×720 `real` · 잰 130 · 보고 17줄) · **ES-T05** · **UX-A09**(누름 6.4 ~ 16.2 ms · 이동 6.9 ~ 11.1 ms) · W1 창 놀이 `W1_WINDOWED RESULT: DONE steps=212/212 findings=0` ·
창 성능 둘 · 탐험 그림 둘 · 메인 배경. → CI R3의 창 ID 10개 중 **9개가 이 기계 창에서 통과**(CI R3에는 세지 않는다 — R3 = 같은 CI run의 창 XML).

② **UX-A03 실패 = 창 조건 어긋남뿐(제품 결함 아님 — 결함 파일 안 만듦, 9절 Q-I2-3)**:
- 첫 실행: 문제 2,538줄(보이는 40줄 모두 "창 조건 어긋남"). 다시 돌림(`BOKO_UI_DEBUG=1` — 문제 줄 전부): **1,242줄 = 모두 "창 조건 어긋남"**, 창 셋뿐
  — `3840x1080` · `1600x1200` · `1280x1024` 각 414(23 멈춤 × 배율 3 × 언어 3 × 글자 2). **잘림 · 겹침 문제 0**(나머지 창 12 + 전체 화면 두 크기 × 65 멈춤 × 18조합 — 그리고 어긋난 조합도 잰 값에는 잘림 0).
- 까닭(재현 탐침 — `screen_probe` · `seq_probe`, 저장소 밖 스크립트): 창이 1920×1080 모니터(메뉴 막대 · Dock을 뺀 쓸 수 있는 높이 ≈ 971 — 추정)에 있을 때 시험 `set_window`가 줄인 창을 계산하면
  `1600x1200` → 1241×931 · `1280x1024` → 1163×931 · `3840x1080` → 1920×540 — **제품 창 최소 크기 1280×720**(`min_size`)보다 작아 창 관리자가 (1280, 931) · (1920, 720)으로 키움 →
  비율이 달라져 보이는 화면 ≠ 목표 논리 화면 → P7-R이 넣은 창 조건 확인이 그대로 잡음(설계대로 — 다른 화면을 잰 것을 통과로 두지 않음). 2560×1440 모니터 위 창에서는 같은 순서로 창 15를 줘도 모두 목표대로(탐침 — `1600x1200` · `1280x1024` 실제 창, `3840x1080` → 2560×720).
  첫 실행은 2560 모니터가 있었으나(`fullscreen ok 2560x1440`) 멈춤 47곳에서 창이 1920×1080 쪽에 있었던 것으로 보이고(추정 — 그때 창 크기 (1280, 931) · (1920, 720)이 위 계산과 같음), 다시 돌림 끝에는 2560 모니터가 빠져 있었다 → **모니터 조건(게이트 = 단일 2560×1440)을 못 갖춘 기계의 몫**.
- xx 길이 보고(판정 밖 — D-059): 1,966 · 1,964줄(제어 바 상태 칩 · 단추 — 3절 H13 xx 잘림과 같은 자리).

## 6. 결함

**새 결함 없음** — headless 대본 7 · ui_tour 둘 · 접근성 suite 11(51 testcase) · 판 suite 6(39) · 끝 CI(1,947 testcase)에서 실패 · 멈춤 · 오류 줄 0.
창 몫(5절)의 실패 셋은 모두 환경으로 확인: 대본 둘 = 사람 손(다시 돌려 PASS) · UX-A03 = 창 조건 어긋남뿐(모니터 · 제품 창 최소 크기 — 잘림 · 겹침 0). BUG-0098 초안을 만들지 않았다.
고친 것도 없다(제품 · 시험 코드 변경 = 판 글자와 판 시험뿐 — 7절).

관찰(결함 아님):
- (2절) ⑦ 컨트롤 수 1,749 → 1,740은 Core 0.3.2 P6-FL의 보상 🎬 줄 끊기(`2e720f60`) 때문으로, Phase 7 변경 밖이다.
- (5절 ②) P7-R이 다시 짠 UX-A03(창 15 + 전체 화면 두 크기 · 306조합)이 창에서 돈 기록은 **이번이 처음**이다(P7 메모를 찾아봄 — P7-R 4절은 잠김, P7-O2 9.4절 창 통과는 P7-R 전 126조합). 작은 모니터(1920×1080 + Dock)에서는 줄인 창이 제품 최소 크기 1280×720 아래로 계산되는 창 셋이 늘 "창 조건 어긋남"이 된다 — 게이트 모니터(단일 2560×1440)에서는 생기지 않는다(탐침). 시험 도구 쪽 다듬기 후보(9절 Q-I2-3).

## 7. Core 0.3.3 PATCH 판 올림(`fdd21bc5` — 태그 없음)

0.3.2 판 올림(`ea33f2f3`)과 같은 꼴 · MODULE_SYSTEM 10.3절 "Phase 7" 1(판 글자 · project.godot · CHANGELOG 같은 커밋).

| 파일 | 바꾼 것 |
|---|---|
| `core/domain/common/core_info.gd` | `CORE_VERSION` 0.3.2 → **0.3.3** |
| `project.godot` | `application/config/version` 0.3.2 → **0.3.3**(PS-T05 `test_project_settings.gd`가 같음을 봄) |
| `tests/fixtures/saves/v1/new_default.json` | 저장 견본 `core_version` 0.3.3 |
| `tests/unit/domain/common/test_core_info_asset_keys.gd` | 판 시험 `test_core_version_is_semver_0_3_2` → `test_core_version_is_semver_0_3_3`(0.2.0 ~ 0.3.3 받아들임 · 0.3.4 · 0.4.0은 아직 없음) |
| `CHANGELOG.md` | `[0.3.3]` 절 — `git log core-v0.3.2..main --first-parent` + 병합 메시지 + 결함 파일 "수정" 칸에서: P7-O1 BUG-0090 · P7-O2 BUG-0089(설정 몫) · 0093 · 0095 · P7-O3 바람방울 반짝 · LocKey 빠른 길 · BUG-0088 · BUG-0064 색 · P7-LK BUG-0094 · P7-R BUG-0096 · P7-I1 BUG-0097 · BUG-0089(보코 상태 몫 — I1 메모 8절 초안) · D-142 발자국 번호(원판 없음 · 55 % · 고대비 100 %) · 회귀 시험 목록 |

- 판을 읽는 다른 곳은 손대지 않아도 맞는다(모두 `CoreInfo.CORE_VERSION` · `project.godot`에서 읽음): 저장 `save_data.gd` · `save_manager.gd` · 메인 메뉴 · 부팅 · 설정 정보 판 글자 ·
  모듈 검증기 표식 · 벤치 결과 `build.core_version` · IT-SL-08 하네스(`kill_harness.sh` — project.godot에서). 옛 판 글자가 남은 곳은 이력 주석(`reward_screen.gd` · `settings_screen.gd`의
  "Core 0.3.2 BUG-0091/0092") · 옛 견본(`p6_optional_fields.json` 0.3.0 등 — 이전 판 저장 견본) · 자가 시험 견본 보고서(`tests/fixtures/ci_selftest/…/2026-12-20_RD-LOW-01_P7.md` — 측정 빌드 기록) — 판 올림 대상 아님.
- **PATCH 근거(MINOR 사유 없음)**: 저장 `boko.save` v1 · 설정 키 · 모듈 `schema_version` · 검증 코드 157 · 케이스 164 · 번역 키(`localization/` 변경 0) 그대로 ·
  판 올림 전 `core-v0.3.2..0f8d75b0` Core 경로 19파일(`core` 4 · `presentation` 13(`.uid` 하나 포함) · `assets` 2 — `localization` · `addons` · `modules` · `project.godot` 0). BUG-0088은 모듈 계약을 늘린 것처럼 보이나 0.3.2에서 읽히던
  모듈은 0.3.3에서도 읽히고 거꾸로도 같다(소문자 `readme.md` 등은 0.3.2 = 경고 `FILE_UNEXPECTED`뿐 · 0.3.3 = 경고 없음, 대문자는 둘 다 오류) — 고침. OD-30 설정 키 없음(D-149).
  네 모듈 · 리허설 `sky_garden` `minimum_core_version` 0.3.0 그대로(`modules/**` 안 건드림).
- 확인(headless — 판 올린 트리): 판을 읽는 suite 6개(`test_core_info_asset_keys` · `test_project_settings` · `test_save_data` · `test_save_migrator` · `test_kill_mid_session`(IT-SL-08) ·
  `test_save_load_flow`) **39 testcase 실패 0**(179 s · `IT_SL_08 RESULT: KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0`) · R1 exit 0. 전체 = 끝 CI(8절).

## 8. 끝 CI · 문서 검사

**끝 CI** — `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 7`(깨끗한 트리 `fdd21bc5` = 판 올림 커밋 · G1 `dirty=False phase=7` · 다른 Godot 없음 · 화면 잠김):
run **`20261220T145142Z-fdd21bc-iac7`**(2026-12-20 14:51:42Z → 15:42:29Z) · 마지막 줄 **`CI_VERDICT RESULT: FAIL failed_checks=3`** = 지시가 기대한 셋뿐:
**PR1** `not_run`(`--rehearsal` 없이) · **R3** `not_executed=10 failed=0`(창 ID — BUG-0064 · ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01 · 02 · 03 · UX-A03 · UX-A09) ·
**R5** `BUG-0064(windowed)`만 ok=false(source `gdunit_wnd` — 창 몫; BUG-0088 · 0089 · 0090 · 0093 · 0094 · 0095 · 0096 · 0097 모두 ok).
그 밖 모두 pass: C6 GdUnit **1,947 testcase · 0 failures · 0 errors**(V5 0 · V6 xml = static 1,947 · V11) · C6 3,007.7 s(한도 15,000 — 부하 적음, 참고) ·
`UXH H13_NUM PASS combos×langs=24 problems=0` · V1 ~ V12 · CU1 `merges=8 pass=8` · PI · L1 `violations=0 files=856` · T1 · M1 ~ M7(`modules=4 … errors=0 warnings=1 stages_solved=44 checks=157`) ·
S1 44/44 · R1 `required=664 missing=0` · R2 `dup=0 orphan=0 placement=0` · R4 `planned_total=665` · G1. 끝 엔진 줄 `123 resources still in use at exit`(GdUnit 판정 밖 — 앞 CI와 같은 종류).
testcase 1,947 = I1 병합 뒤 main CI `20261220T083205Z-c1354b2-vtkn`(D-146 — 같은 FAIL 3)과 같은 수 — 이 작업이 더한 시험 0(판 시험은 이름만 바꿈).

**문서 검사**(이 메모 커밋 전): R1 `python3 docs/_shared/review/r1/run_all.py` → exit 0 `R1 ALL PASS checks=192 passed=192 findings=0` · R2 `python3 docs/_shared/review/r2/run_all.py` → exit 0(출력 `req_coverage.json` · `text_length.json`을 다시 써서 `git checkout docs/_shared/review/r2/out/`로 되돌림) ·
계획 시험 `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>` → **`PLANNED_TESTS RESULT: PASS total=665 r4=pass`**(`R4 ALL declared=665 extracted=665 ok` — 바뀐 수 없음).

| 명령 | 결과 |
|---|---|
| `BOKO_GODOT_HOME=build/scratch/i2/home tools/ci/to 600 tools/ci/g --headless --path . --import`(시작) | exit 0 · 9 s |
| 대본 7(2절 — 두 줄 나란히) | 모두 `AUTO_P4_01_VERDICT RESULT: PASS` · exit 0 |
| ui_tour headless 기본 · W2 | 둘 다 `UI_TOUR RESULT: PASS` · exit 0 |
| 접근성 suite 11(3절) | 51 · 실패 0 · exit 0 · 163 s |
| 판 suite 6(7절 — 판 올린 트리, `p6_full`과 동시) | 39 · 실패 0 · exit 0 · 179 s |
| R1(판 올림 커밋 전) | exit 0 `checks=192 passed=192 findings=0` |
| 끝 CI | 위 |
| 창 레인 1(`lane_windowed.sh` — 03:39 ~ 03:42 · 사람 손으로 멈춤) | `p6_full_kbd` PASS · `p6_tour` · `p6_boko` FAIL(환경) · ui_tour PASS · W2 PASS(레인 셸을 멈춘 뒤 혼자 끝남 — 결과는 로그에서) |
| 창 레인 2(`lane_windowed2.sh` — 손 없음 ≥ 90 s 기다림) | `p6_tour` · `p6_boko` PASS(대본 밖 입력 0) · 창 suite 16 중 15 통과 · UX-A03 실패(창 조건) · 1,395 s |
| 창 레인 3(`lane_a03_debug.sh` — UX-A03만 · `BOKO_UI_DEBUG=1`) | 실패 1,242줄 모두 창 조건 어긋남 · 849 s · 끝에 모니터 1920×1080 하나 |

## 9. Queen 요청

| # | 요청 | 제안 · 근거 |
|---|---|---|
| 1 | **태그 `core-v0.3.3`** | 이 가지 병합 뒤 main의 병합 커밋에(판 글자 = `fdd21bc5`에서 0.3.3) — MODULE_SYSTEM 10.3절 "Phase 7" 1(태그 한 번) · 0.3.2 꼴. 새 벤치 zip 없음(D-149) |
| 2 | INDEX | **더할 행 · 바꿀 상태 없음**(새 결함 0). 선택: Phase 7 고침 행(BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0094 · 0095 · 0096 · 0097) 처리 칸에 "Core 0.3.3(`core-v0.3.3`)" 한 마디 — 결함 파일 "수정" 칸의 "판 글자는 단계 3 P7-I" 문구도 같은 뜻으로 바꿀지(파일은 각 작업자 소유였음 — 이 작업은 건드리지 않음). `검증됨`은 게이트 CI 뒤(그대로) |
| 3 | CHANGELOG `[Unreleased]` · README | Phase 7 줄("Added — Phase 7" · 도구 · 측정)은 Phase 끝 보고 때(Queen — 0.3.2 때와 같음). `[0.3.3]` 절은 `fdd21bc5`에 있음 |
| 4 | 창 몫 | 5절 — 대리로 돌린 것 끝(UX-A03 빼고 통과). **UX-A03 · R3 창 ID 10 · R5 BUG-0064(windowed)는 창 게이트(`run_windowed_gate.sh` — 단일 2560×1440 주 모니터)에서** — 이 기계의 지금 모니터 구성(둘 · 실행 중 바뀜)으로는 게이트 조건이 안 된다 |
| Q-I2-1 | ⑦ 컨트롤 수 −9(2절) | 결함 아님으로 받기(0.3.2 P6-FL 🎬 줄 끊기 — 넘겨서 봄) |
| Q-I2-2 | 놀이 대본에 접근성 시작 설정이 없음(4절) | 단계 6 선택 후보(도구만 — Core 아님): `run_p4_flow.sh --a11y hc,rm,large` · `--locale xx` 같은 시작 견본 인수(VR-2 — 시작 견본은 허용, 바꾸는 것은 게임 흐름)로 고대비 · 움직임 줄이기 · 큰 글자 · xx 켠 채 `p6_full_kbd` · `p6_menu` 한 바퀴. 지금은 UX-H13 순회(24조합) + 놀이 대본(보통 설정 + 읽어 주기)으로 나눠 덮음 |
| Q-I2-3 | UX-A03 창 조건 어긋남(5절 ②) | 결함 아님으로 받기(제품 결함 0 — 잘림 · 겹침 0). 선택(도구 · 시험만, Core 아님): ① `set_window` 줄인 창 계산에 창 최소 크기(1280×720)를 넣어, 줄여도 비율을 못 지키면 "창 조건 어긋남" 대신 "이 모니터로 못 잼"(대기)로 남기기 · ② 게이트 앞 확인(`run_windowed_gate.sh` 1b)에 모니터 수(하나) · 실행 중 바뀜 확인을 더하기 · ③ 첫 게이트에서 P7-R CR-R-2(W1 한도 · UX-A03 시험 인수) 실측 — 이번 대리 창 suite 1,395 s · UX-A03 847 s(모니터 조건 밖이라 참고만) |
