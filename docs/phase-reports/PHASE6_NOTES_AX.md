# Phase 6 메모 — P6-AX 접근성 (단계 1a) (작업자 메모, 정본 아님)

> 지시: Queen → P6-AX(2026-12-13). 지시문 = `PHASE6_STEP1_BRIEF.md` 3.4절(공통 규칙 = 같은 문서 2절 · `PHASE4_STEP2_BRIEF.md` 2·3절).
> 읽은 것: `PHASE6_NOTES_S.md`(3절 로케일 예약 · 4절 스텁 · N-S-08 · N-S-11 · 8절 요청) · UI_UX_SPEC v0.4.17 7.1절(고대비 토큰) · 7.2절(색 무늬 열) · 8절 · 1.6절-4 ·
> WF-11 1절 · ARCHITECTURE v0.9.17 5.8.1절(SpeechPort SP-1~SP-5) · 2.4절 R-16 · ADR-0025 · TEST_PLAN v0.7.23 IT-LO-09 · BRIEF D-110.
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 임시 파일 = `build/scratch/AX/`(git 무시).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | 기준 커밋 확인 · `--import` 종료 0 |
| A. 읽어 주기 포트(어댑터 · 대역 · 계약 시험 · `project.godot`) | 완료 | 커밋 `6001322` |
| B. 🔊 위젯 · IT-LO-09 | 완료 | 위젯 `6001322` · 시험 `8e97aff` — 미션 패널에 끼우는 것은 ED(변경 요청 CR-AX-2) |
| C. 고대비 테마(`ui_manager.gd` 적용) | 완료 | `6001322` · 실패 카드 채움 `8e97aff` |
| D. 색 무늬(그리기 도우미 · 띠 위젯) | 완료(도구까지) | 블록·칩에 잇는 것은 ED(CR-AX-3) · 칩 무늬 뜻은 Q-AX-1 |
| E. 설정 스위치 | 완료 | `8e97aff` |
| F. 검증(CI) | 완료 | 4절 끝 — run `20261213T014309Z-86c79f6-df32` |

## 2. 만든 것 · 고친 것

| 파일 | 무엇 |
|---|---|
| `core/infrastructure/platform/godot_speech_adapter.gd` (새) | SpeechPort 실물 `GodotSpeechAdapter`. `DisplayServer.tts_*`는 여기에만(R-16). 쓸 수 있음 = 표시 서버 `FEATURE_TEXT_TO_SPEECH` 그리고 `audio/general/text_to_speech`. 못 쓰면 엔진 TTS를 한 번도 부르지 않음(headless 경고 0) |
| `tests/support/fake_speech_port.gd` (새) | `FakeSpeechPort` — 로케일별 음성 주입 · 호출 기록(speak · rejected · stop · list) · `finish()` |
| `presentation/ui/widgets/speak_button.gd` (새) | `SpeakButton`(🔊 + "읽어 줘") — `SpeakButton.create(services, [라벨…])`. 보임 = 포트 있음 · `read_aloud` 켬 · 그 언어 음성 ≥ 1. 읽는 글 = 원천 라벨의 화면 글(번역 뒤). 누르면 speak 1회 / 다시 누르면 stop. 트리에서 빠질 때 · 포커스 잃음(`mute_when_unfocused`) · 설정 끔 → stop |
| `presentation/ui/widgets/pattern_band.gd` (새) | `PatternBand` — 칩·범례에 끼우는 무늬 자리. `color_patterns` 꺼지면 숨김. 입력·포커스 없음 |
| `presentation/ui/theme/color_patterns.gd` (새) | `ColorPatterns` — 9색 → 무늬 8(§7.2 마지막 열) · 모양 자료(단위 칸) · `draw_band(ci, rect, 색 이름, 고대비)` |
| `presentation/ui/theme/ui_tokens.gd` | §7.1 고대비 값 `HC_*` 18개 + `HC_DIM` · `HC_BORDER`(3) · `HC_FOCUS_OUTER`(4) · `DANGER` · `PALETTE_TYPE` · `palette(high_contrast)` |
| `presentation/ui/theme/theme_options.gd` | `high_contrast` · `for_settings(글자 크기, 고대비)` · `color(토큰)` · `same_as` |
| `presentation/ui/theme/theme_factory.gd` | 고대비 분기(글자 검정 · 모든 컨트롤 3 px 검정 · 포커스 4 px · 비활성 #E6E6E6/#595959 · 패널 흰색 · 실패 = #FFA24C 채움 + #B34700 · 경고·힌트·배너 = 그 색 채움 + 3 px 검정 · 슬라이더 #0A3D8F) + 색 묶음 `BokoPalette`. 보통 값 그대로 |
| `presentation/ui/widgets/ui_build.gd` | `dim()`·`sky()`가 색 묶음을 따라감(안쪽 클래스 `ThemedDim`·`ThemedSky`) |
| `presentation/ui/ui_manager.gd` | `_high_contrast` · `apply_high_contrast` · `is_high_contrast` · `get_theme_options` · 설정 `accessibility` 변경 = 글자 크기 + 고대비 함께. 세 2D 호스트에만 건다(3D·안개 불변) |
| `presentation/menus/settings/settings_screen.gd` | 소리 탭 끝 「자동 음소거」 · 보기 편하게 탭 「고대비」·「색 무늬」·「읽어 주기」(음성 없으면 줄·설명 숨김 · `locale_changed`로 다시 판정) · 「기본값으로」 키 · 숨은 읽어 주기는 돌리지 않음 |
| `localization/{ko,en}/access.json` (새) · `settings.json` | `core.ui.speak` · `.tip` · `.stop` / `core.settings.{high_contrast, color_patterns, read_aloud, mute_unfocused}` + `.desc` — 글자 수 범주 안(button 6/14 · title 10/24 · guardian 80/170, 실측 4절) |
| `project.godot` | `[audio] general/text_to_speech=true`(SP-4) |
| `tests/unit/application/ports/test_port_contracts.gd` | `speech_port.gd` 4함수 줄 |
| 시험(새) | `tests/integration/ui/test_read_aloud.gd`(IT-LO-09 + 보조 2) · `tests/integration/ui/test_accessibility_p6.gd` · `tests/unit/presentation/ui/test_high_contrast_theme.gd` · `test_color_patterns.gd` · `tests/unit/infrastructure/platform/test_godot_speech_adapter.gd` |
| `tests/integration/ui/test_settings_p4.gd` | 조사 C-3 "없음 단언" 뒤집기 — 고대비·색 무늬·읽어 주기·자동 음소거를 목록에서 빼고 새 시험 `test_p6_accessibility_switches_are_shown`. 클릭으로 집기·지나온 길·카메라·쉬는 시간은 그대로 숨김 단언 |

`SpeechPort`(`core/application/ports/speech_port.gd`) 계약은 **바꾸지 않았다**.

## 3. 벗어남 · 결정 (N-AX)

| ID | 무엇 | 왜 |
|---|---|---|
| N-AX-01 | 읽는 음성 = 그 언어 음성 목록의 **첫째**(운영체제가 준 차례). 음성 고르기 설정 없음 | 정본에 고르기가 없다. 운영체제 차례 첫째가 보통 기본 음성(이 Mac: ko = Yuna). `list_voices`는 계약대로 정렬 사본 |
| N-AX-02 | 🔊 단추 글은 읽는 중에도 "읽어 줘" 그대로 — 아이콘만 ■(stop)로, 풍선 도움말만 "그만 읽기"로 | 글이 바뀌면 단추 폭이 흔들린다(xx·큰 글자). §1.5 아이콘 + 글 규칙 지킴(🔊는 아이콘만 허용 목록 밖) |
| N-AX-03 | 고대비 포커스 링 = 바깥 4 px 검정만. 안쪽 3 px 흰 링은 그리지 않음 | StyleBoxFlat 포커스 상자는 테두리 하나. 보통 모드도 안쪽 링이 없다. 사람 확인 = UX-H13(Q-AX-3) |
| N-AX-04 | 고대비 경고·힌트·배너 = 그 색 **채움** + 3 px 검정 · 실패 = #FFA24C 채움 + #B34700 4 px | §7.1 표 "그 색 + 3 px 검정 테두리" · "fill #FFA24C, outline #B34700"을 패널에 옮김. 보통 모드처럼 흰 바탕 + 노랑 테두리면 테두리 대비가 1.3:1이라 고대비 뜻이 없다(Q-AX-2) |
| N-AX-05 | 고대비 슬라이더 트랙에 2 px 검정 테두리 | §7.1 표에 슬라이더 줄이 없음. #E6E6E6 트랙이 흰 카드 위에서 사라지지 않게 |
| N-AX-06 | 테마 색 묶음 `BokoPalette`(토큰 이름 `.`→`_` · 상수 `high_contrast`·`border_px`·`focus_px`) | §7.8에 없는 장치. 직접 그리는 화면(블록·오버레이·얼굴)이 UiTokens 상수 대신 이것을 읽어야 고대비를 따라간다 — 그 화면들은 다른 작업자 소유(CR-AX-4) |
| N-AX-07 | 고대비는 **배치를 바꾸지 않는다**: 모든 StyleBox 안쪽 여백 = 보통과 같음(시험 `test_hc_does_not_change_layout`) | 테두리가 굵어져도 Compact·xx·큰 글자 넘침이 새로 생기지 않게(E-5) |
| N-AX-08 | 색 무늬 = 글꼴 글자가 아니라 **벡터 모양**(자료 `ColorPatterns.SHAPES`). 띠 = 옆면 색 채움, 무늬 = 그 위 대비 큰 쪽(검정·흰색 — 9색 모두 ≥ 4.5) · 띠 너비 14 | ✦ ↻ ∧ 같은 글자는 동봉 글꼴에 없을 수 있다(UX-A11). 모양 자료는 시험이 그림 없이 잰다 |
| N-AX-09 | 읽어 주기 설정 줄은 **지금 언어의 음성이 없으면 숨김**(설명 포함), 「기본값으로」는 숨은 값을 돌리지 않음 | WF-11 "(음성 없으면 숨김)" · "그 탭에 보이는 값만" |
| N-AX-10 | 음량 = `audio.voice × audio.master`(0~1 → 엔진 0~100). 운영체제 음성은 오디오 버스를 안 거치므로 music·sfx 끔과 무관 | SP-5 그대로 |
| N-AX-11 | IT-LO-09 **P6 변형**: 미션 패널에 🔊가 아직 없어 시험이 같은 위젯을 머리 줄에 붙인다(원천 = 실제 `MissionTitle`·`Briefing`) — 표준 출력 `IT-LO-09 P6 변형` 줄. 패널이 단추를 가지면 그것을 그대로 잰다(시험 수정 불필요) | 미션 패널 = ED 소유. 포커스 잃음은 `panel.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)`(셸 전체에 보내면 App의 자동 멈춤까지 돈다 — 시험 범위 밖) |
| N-AX-12 | 단추 문구 키 = `core.ui.speak*`(파일은 예약대로 `access.json`) | `core.access.*`는 `text_limits.json` 규칙에 안 맞아 UX-A07이 실패한다(규칙 = D 소유). `core.ui.` = button 범주 6/14 |
| N-AX-13 | `test_settings_p4.gd` 없음 단언을 내가 뒤집음 | 조사 C-3 "바꾸는 것은 그 기능 작업자" — 설정 화면 = AX 소유 |
| N-AX-14 | 어댑터는 만들 때 한 번만 "쓸 수 있나"를 잰다(실행 중 음성 설치는 다시 켜야 반영) | 표시 서버 기능은 실행 중 바뀌지 않음 |
| N-AX-15 | 설정 소리 탭 줄 간격 24 → 16(`GAP_M`) | 자동 음소거 줄을 더하니 Compact 1280×720에서 그 줄 단추가 접힌 자리에 걸려(보이는 높이 50) UX-H13·UX-A01 히트 영역 검사가 실패 — 실측 첫 실행. 5줄이 넘기지 않고 다 보이게 |

## 4. 실제로 돌린 명령 · 결과

모두 `BOKO_GODOT_HOME=$PWD/build/scratch/AX/home`(격리 HOME).

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0(나오는 `preset.N.options` 오류 6줄은 기준 커밋 첫 가져오기에도 같음 — 내 변경과 무관) |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=665 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=757` |
| 글자 수(`text_limits.json` 규칙으로 직접 셈) | 새 키 22개 모두 상한 안 — 가장 긴 것 en `color_patterns.desc` 89/170 · ko `core.ui.speak.tip` 6/6 |
| `tools/ci/run_tests.sh --add …test_godot_speech_adapter.gd --add res://tests/unit/presentation/ui --add …test_port_contracts.gd` | 24 testcase · 실패 0(첫 실행은 실패 2 — 주석 속 `DisplayServer.` 문자열 · 단언 꼴. 고침) |
| `run_tests.sh --add …test_read_aloud.gd --add …test_accessibility_p6.gd --add …test_settings_p4.gd` | 13 testcase · 실패 0 · `IT-LO-09 P6 변형` 줄 5번(열 때마다) |
| 맞춤 시험(설정 소리·보기 편하게 탭 × ko·en·xx × 보통·큰 글자 × 고대비 끔·켬 × UI 배율 자동·1.5, 1280×720) | 48 조합 · 문제 0(글 넘침·화면 밖·겹침 + 소리 탭 UX-H13 판정 + 단추마다 넘겨 본 뒤 64×64) |
| `run_tests.sh --add …test_uxh_check.gd …test_theme_tokens_fonts.gd …test_screen_hit_areas.gd …test_menu_p4.gd …test_fh_menus.gd …test_mission_panel.gd`(기존 시험 — 영향 확인) | 47 testcase · **실패 2** — 소리 탭 자동 음소거 단추가 Compact에서 접힌 자리(보이는 높이 50 < 64): UX-H13 · UX-A01. → N-AX-15로 고침 |
| 고친 뒤 `…test_uxh_check.gd …test_screen_hit_areas.gd …test_accessibility_p6.gd …test_settings_p4.gd` | 25 testcase · 실패 0. `UXH_REAL … judged_combos=8 not_judged_combos=0` — **고대비 조합 4개가 처음으로 판정되고 문제 0**(전에는 NOT_JUDGED) |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 둘 다 종료 0(`R1 ALL PASS` · R2가 다시 쓴 `req_coverage.json`은 되돌림) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/AX/planned.json` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |

**마지막 CI**(깨끗한 커밋 트리 `86c79f6`, `tools/ci/run_ci.sh --phase 6`): run `20261213T014309Z-86c79f6-df32` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3`
— 실패 판정 3개는 지시서가 말한 예상 몫뿐: R1(`missing_in_source` 8 = 다른 작업자 ES-T15 · IT-SL-13 · IT-SL-14 · RW-T19 · RW-T20 + IT-SL-07 · IT-SL-08 · SCN-06) ·
R3(창 모드 `not_executed` 9) · PR1(`not_run`). `required_tests.json` `failed` = 0 · **IT-LO-09 = executed_passed**(missing·not_executed에 없음 — 표준 출력에
`IT-LO-09 P6 변형` 줄 5번). V3 · V6(xml 1689 = static 1689) · V11 · V12 · L1 · T1 · PI · CU1 · M1~M7 · S1 · G1(dirty=False) 모두 PASS.
GdUnit `Overall Summary: 1689 test cases | 0 errors | 0 failures` · 스위트 243/243 — 기존 1,665 + 내 새 testcase 24(어댑터 5 · 고대비 테마 7 · 색 무늬 6 ·
읽어 주기 3 · 접근성 셸 2 · 설정 P4 새 1), 기존 것 중 깨진 것 0.

**한국어 음성 관찰(이 Mac — 관찰만, 판정 아님)**: 저장소 밖 임시 프로젝트(`audio/general/text_to_speech=true`)를 Godot 4.7.2로 돌림.
- headless: `display=headless` · `FEATURE_TEXT_TO_SPEECH=false` → 어댑터는 빈 목록(🔊 숨김).
- 창 모드(macOS): 기능 참 · `tts_get_voices_for_language("ko")` = 9개(첫째 `com.apple.voice.compact.ko-KR.Yuna`, 나머지 `com.apple.eloquence.ko-KR.*` 8) · en = 41.
- 확인 방법: macOS `say -v '?' | grep ko_KR`(같은 9개가 나옴) · Godot 안에서는 창 모드로 `DisplayServer.tts_get_voices_for_language("ko")`. Windows(엔진이 SAPI를 씀 — 추정)·Linux(speech-dispatcher — `spd-say -L`)는 이 기기에서 못 봄 → **실기기 확인은 사람(Windows) · Queen(M4) 몫 그대로**(U-UX-14).

## 5. 변경 요청 (내 소유 밖)

| ID | 누구 · 파일 | 무엇 | 왜 · 제안 |
|---|---|---|---|
| CR-AX-1 | P6-PR(→ I0) `presentation/app/composition/composition_root.gd` | 플랫폼 조립 뒤 한 줄: `s.speech = overrides["speech"] if overrides.has("speech") else GodotSpeechAdapter.new()` | 지금 `AppServices.speech`가 늘 null이라 제품에서 🔊·읽어 주기 줄이 안 보인다. headless(시험)에서는 어댑터가 빈 목록이라 그대로 숨김 — 기존 시험 영향 없음 |
| CR-AX-2 | P6-ED `presentation/hud/mission_panel.gd` · 힌트 카드 · 실패 패널 | 머리 줄(또는 글 옆)에 `SpeakButton.create(services, [제목 라벨, 설명 라벨])` — 이름 `SpeakButton` 그대로 | §1.6-4. 미션 패널에 들어가면 IT-LO-09의 P6 변형이 저절로 사라진다 |
| CR-AX-3 | P6-ED `presentation/editor/block_view.gd`(· 목표 칩) | `accessibility.color_patterns`가 켜지면 `_draw`에서 블록 왼쪽 띠에 `ColorPatterns.draw_band(self, Rect2(0, 0, ColorPatterns.BAND_WIDTH, h), BlockStyles.style_name(category, type), 고대비)` · 칩은 `PatternBand.create(services, 색 이름)` | §8 "블록 왼쪽 띠·목표 칩에 카테고리 무늬". 칩은 Q-AX-1 답을 기다림 |
| CR-AX-4 | ED(블록 편집기 11파일) · HUD(오버레이·미션·힌트·보드·대화) · 그 밖 7파일(로딩·코치·월드맵·메뉴 배경·훅·허브) | 직접 그리는 색을 `UiTokens.X` 대신 `get_theme_color(&"x", UiTokens.PALETTE_TYPE)`로. 블록은 §7.1대로 카테고리 바탕 유지 + 3 px 검정 윤곽 + 이름 = 흰 판 위 검정 | 지금 고대비는 테마를 쓰는 2D(라벨·단추·패널·딤·하늘)에만 닿는다. 직접 그리는 곳(UiTokens 상수 사용 — 블록 32·오버레이 표지 17 등)은 그대로 |
| CR-AX-5 | P6-SN `presentation/audio/audio_manager.gd`(· App 포커스 알림) | `audio.mute_when_unfocused` → `set_focus_muted` 잇기 | 설정 스위치가 이제 보인다. 지금 이 값을 쓰는 곳 = 🔊 읽기 멈춤뿐 |
| CR-AX-6 | 도구 시험 소유자 `tests/unit/tools/test_uxh_check.gd` 10줄 머리말 | "지금(고대비 모드 = P6)은 NOT_JUDGED" 문장 → 고대비가 테마에 닿아 이제 판정됨 | 시험 몸통은 동적이라 그대로 맞다(`contrast_live` 참) — 글만 낡음 |
| CR-AX-7 | I0 · 도구 소유자 `tests/integration/ui/screen_tour.gd` · `tools/development/ui_check.gd` | (선택) 설정 `accessibility` 탭을 순회에 넣으려면 먼저 히트 영역 검사가 "넘기는 쪽에서 접힌 자리에 걸린 단추"를 넘겨 본 뒤 재게 해야 한다 | 지금 규칙은 보이는 부분만 재서, 넘기는 쪽(줄이 많은 탭)은 언제나 접힌 단추 하나가 걸린다. 내 시험(`test_accessibility_p6`)은 단추마다 `ensure_control_visible` 뒤 64×64를 잰다 |

## 6. Queen 결정 요청

| ID | 질문 | 지금 한 것(기본값) |
|---|---|---|
| Q-AX-1 | 목표 칩의 "카테고리 무늬"는 무엇인가 — 목표 칩에는 블록 카테고리가 없다(목표 종류 아이콘뿐) | 위젯(`PatternBand`)만 준비, 칩에 잇지 않음. 제안: 목표 칩은 무늬 없음(아이콘이 이미 색 아닌 구분) 또는 목표 종류별 무늬 표를 정본에 |
| Q-AX-2 | 고대비 경고·힌트·배너·실패 패널을 **그 색 채움**으로 한 것(N-AX-04) | 채움 + 검정(실패는 #B34700) 테두리. 글자 대비 모두 ≥ 10 |
| Q-AX-3 | 포커스 링 안쪽 3 px 흰 링 생략(N-AX-03) | 바깥 4 px 검정만 |
| Q-AX-4 | 읽는 음성 = 운영체제 차례 첫째 · 고르기 없음(N-AX-01) | 그대로 |
| Q-AX-5 | Q-S-2(N-S-11 고대비 값 사람 확인 없이 사용) | 그대로 씀 — UX-H13 사람 확인 대기 |

## 7. 대역(Mock) · 스텁

- 대역: `FakeSpeechPort`(소리 0) · 시험 기본 TestServices(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink).
- 실물: GodotSpeechAdapter(headless에서는 "못 씀" 경로만 실행됨 — 실제 음성 경로는 시험 밖), 테마·UIManager·설정 화면·미션 패널·Core 카탈로그 ko·en·xx·실제 W1 모듈.
- 스텁: 없음(이 단계에서 새 스텁을 만들지 않았다).
