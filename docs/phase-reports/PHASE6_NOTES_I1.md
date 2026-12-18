# Phase 6 메모 — P6-I1 단계 6 통합 · Core 0.3.1 (작업자 메모, 정본 아님)

> 지시: Queen → P6-I1(2026-12-18) — `PHASE6_STEP6_BRIEF.md` 1절 · 8절 1~9, BRIEF D-119 · D-120. 읽은 것: `PHASE6_NOTES_{F1,F2,F3,ID2}.md` · `PHASE6_REVIEW.md`.
> 기준 = main `3fc01b4`(ID2 `b2c90d8` · F3 `6edd434` · F2 `d5f9085` · F1 `4581ced` 병합 + D-120 — 작업 트리가 `bc279ea`에 있어 `git merge --ff-only 3fc01b4`로 맞춤).
> 화면이 잠겨 있어(`CGSSessionScreenIsLocked=Yes`) 모두 headless — 창 확인은 7절 "창 확인 대기".
> 커밋: `aafaab1`(요청 모음 · 모듈 대장 · 0.3.1 판 글자) · `b3f75c2`(결함 상태) · `8251707`(정본 줄) · `5d750e9`(모듈 대장 이름 소문자 · MT-163 사본 · BUG-0084 단언 · CHANGELOG) · `faac11c`(IT-SL-08 run 지점 쓰기 표지 — 5절 run 2) · 이 메모 커밋. push · 태그 없음.

## 1. 반영표(브리프 8절 1~9)

| # | 지시 | 상태 | 어디서 · 근거 |
|---|---|---|---|
| 1 | 합친 나무 CI | 완료 — 합친 나무에 깨진 곳 없음 | run `20261218T091452Z-3fc01b4-emqr`(`3fc01b4` · headless `--phase 6`): 시험 1,877 · 실패 0 · R1 required 663 missing 0 · CU1 · M3 · S1 PASS. 실패 판정 2 = PR1 `not_run`(`--rehearsal` 없이 — 뜻대로) · R3 `not_executed=9`(창 전용). I1 변경이 드러낸 깨짐 2: 모듈 대장 대문자 이름(6절 D-1 — 대상 시험에서 찾아 `5d750e9`) · IT-SL-08 run 지점 판정이 Core 판 글자에 묶여 있던 것(6절 D-8 — 끝 검증 run 2에서 찾아 `faac11c`) |
| 2 | 요청 모음 | 완료 | 2절 |
| 3 | Q-F3-1 모듈 대장 | 완료(파일 이름 = 소문자 `third_party.md` — 6절 D-1 · 8절 Q-I1-1) | `tools/development/asset_check_ledger.gd`: 모듈 폴더 안 배포 자산 = Core 대장 **또는** 그 모듈 대장(첫 칸 = 모듈 폴더 기준 · 모듈 밖 행 `..` · `/` · `res://` = 낡은 줄 위반 · 모듈 대장 행도 낡은 줄 · 라이선스 글 내보내기를 Core 대장처럼) · 표식 줄 끝 `module_ledgers=<k>`(`asset_check.gd`) · 검증기 최상위 허용 목록(`module_validator.gd`) · MODULE_SYSTEM 0.7.21 2.1절 · 예제 `docs/module-system/examples/sky_garden/third_party.md`(썸네일 자체 제작 1행) + 사본 3곳(MT-163 리허설 사본 · 성능 리허설 사본 · perf_map_a~d 재생성). 리허설 다섯째 월드가 자기 대장으로 PR1 통과 = 5절 |
| 4 | Q-F2-2 반말 | 완료 | `localization/ko/blocks.json` 블록 desc 30 · help 9를 반말로(문장 끝 「요」 39 → 0 · desc ≤ 30자 · help ≠ desc) · 새 시험 `test_kid_text_tone.gd::test_block_desc_and_help_speak_to_the_child`(60글) · `PENDING_SAME` 비움. en은 `repeat_times` help 한 줄만 |
| 5 | 정본 줄 | 완료 | 3절 |
| 6 | 결함 상태 | 완료 | BUG-0070~0087(0064 제외) 18개 → `수정됨`: 파일마다 수정(고친 커밋) · 회귀 테스트(`## @test-id BUG-00nn` 하나씩) · 재검증("I1 메모 반영표 6") · 상태 줄, INDEX 5절 18행 · 4절 셈(전체 87 · 열림 40 그대로 — `수정됨`은 열림으로 셈, `검증됨` = 게이트 CI 뒤). 고친 커밋: F1 `83b1f02` `0fd0e83` `d6816dc` `1a04305` `9e395de` `accfd62` `1aa1e1c` · F2 `cee084e` · F3 `e73e012` · I1 `aafaab1` `5d750e9`. **재검증 근거** = 마지막 CI `20261218T111417Z-faac11c-zwle`(5절 — 회귀 시험 18개가 든 GdUnit 실패 0 · R1 missing 0) + 변이(4절). BUG-0064 그대로(창 실측 대기 — 7절) |
| 7 | Core 0.3.1 | 완료 | `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` = 0.3.1 · `CHANGELOG.md` `[0.3.1]`(결함 번호마다 · "월드 추가가 Core를 요구했나 = 아니오" 이유) · 단언 `test_core_info_asset_keys.gd::test_core_version_is_semver_0_3_1` · 저장 견본 `tests/fixtures/saves/v1/new_default.json` `core_version`. 네 모듈 `minimum_core_version` 0.3.0 그대로(`modules/**` 안 건드림) |
| 8 | 창 | 창 확인 대기 | 7절 |
| 9 | 끝 검증 | 완료 — run `20261218T111417Z-faac11c-zwle`: 시험 실패 0 · R1 missing 0 · PR1 PASS · CU1 · M3 · S1 PASS · 그 밖 실패 R3(창)뿐 | 5절 |

## 2. 요청 모음(8절 2)

| 요청 | 반영 |
|---|---|
| R-F1-1 | `project.godot` 입력 동작 `guide_toggle` = 물리 키 G(71) 하나 · `tests/unit/tools/expected_input_actions.json`(PS-T14) · `test_p6_f1_hud_keys.gd`가 동작을 잠깐 세우던 갈래를 걷고 제품 줄을 단언(키 하나 = G) |
| R-F1-2 | 정본(3절) — ADR-0026 표 · WF-04 · UI_UX_SPEC |
| R-F1-3 | IT-SL-07은 `tests/integration/save/test_seven_items_persist.gd`에 있다(요청에 적힌 `test_save_load_flow.gd` 아님 — 6절 D-4). `_replayable`이 "NPC 지금 제안 = 그 미션"만 고르던 우회를 걷음: 끝낸 미션의 ★3 스테이지 중 NPC가 지금 **다른** 미션을 제안하는 것을 먼저(BUG-0071 길 — 실행 기록 줄을 남김), 없으면 아무 ★3 |
| R-F1-4 | `tools/development/auto_playcheck/p6_plans.gd` 454행 주석(BUG-0072 뒤 사정) |
| R-F1-5 | 조작 안내 둘째 줄 키는 단추 범주(ko 6 · en 14) 그대로 — 줄 범주보다 좁아 판정 약화 없음 · `text_limits.json` 그대로(6절 D-3) |
| F2 `repeat_times` help | ko 「같은 블록을 여러 번 놓지 않아도 돼. 블록 수가 줄어서 별을 받기 쉬워.」 · en "No need to place the same blocks again and again. Fewer blocks make stars easier to earn." |
| F1 `test_learning_guide.gd` | help = desc 가정 걷음: BlockHelp 글 = `repeat_times` help 글을 단언 · BUG-0068 시험은 같은 문장 경우를 시험 카탈로그(`test_same_help`)로 스스로 만들고 끝에 되돌림 |
| R-F3-1 | 결함 파일 · INDEX(반영표 6) · CHANGELOG 줄 |
| R-F3-2 | TEST_PLAN PS-T08 행 · REQ-PROC-903 줄 · PB-T02 끝 표식 줄 꼬리(3절). REQ-BRAND-015는 TEST_PLAN에 줄이 없어 새로 만들지 않음(6절 D-5) |
| R-F3-3 | 메모만 — 엔진 서드파티 고지 전문은 Phase 8 포장(ADR-0027) 몫 |
| R-F3-4 | 정보 쪽 넘김 영역 포커스 링: 화면 순회 표에 설정 `info` · `info_licenses` 상태를 더해 H13 표 걷기에 들어감 → `test_uxh_check.gd::test_h02_h13_real_screens` 통과 |
| R-F3-5 | `tests/unit/presentation/procedural/test_core_sfx_keys.gd` 머리말 한 줄(합성 WAV = `test_audio_p6.gd::test_synth_sfx_files_match_the_name_contract`) |
| R-F3-6 | `presentation/app/debug/ui_tour.gd` P6 ⑤ 설정 정보 탭 접힘 `p6_settings_info_ko` · 라이선스 펼침 `p6_settings_licenses_ko`(들어가는 길에 `p6_settings_sound_ko` — 6절 D-6) · `tests/integration/ui/screen_tour.gd` 상태 `calls` 지원 |
| R-F3-7 | 메모만 — `make_world_icons.gd`(개발 도구 · 이전부터): 모듈 그림을 다시 만들 일이 생기면 먼저 고칠 것 |
| Q-F3-2(D-120) | 원문 Label 메타 `license_original`(`settings_screen.gd`) → `tools/development/uxh_check.gd` H10은 그 Label에서 **웹 주소 범주만** 뺌(다른 범주 · LinkButton · 표지 없는 Label은 그대로) · 새 시험 `test_uxh_check.gd::test_h10_licence_original_urls_are_exempt_only_from_the_url_rule` · BUG-0084 시험에 실제 정보 탭 단언(원문 셋에 표지 · H10 웹 주소 줄 0) |

## 3. 정본 줄(8절 5 — `8251707` · `5d750e9`)

| 문서 | 판 | 줄 |
|---|---|---|
| GAME_DESIGN | 0.4.13 | 4.1.2절 Esc · G 행 · 7.7절 새 업적 이름 · 11절 2:40 |
| UI_UX_SPEC | 0.4.20 | 2.3절 규칙 4 · 6 · 4.4절 줄임표 단계 · 7.1절 포커스(스크롤 안쪽 링 · 슬라이더 링 위젯) · 8절 키 · 10.1절 UX-H10 라이선스 원문 예외 |
| WF-04 · WF-13 | — | 조작 안내 카드 키 · 배움 노트 안쪽 링 · 반말 |
| ADR-0026 | — | `guide_toggle` 행 |
| ARCHITECTURE | 0.9.20 | SP-6 · PS-5 · MissionOffer 기술 부채(Q-F1-3 — v1.1 MissionService) · UIManager `is_overlay_open` · `has_blocking_overlay` · FocusRing |
| DATA_MODEL | 0.7.18 | 3.3절 `LOC_BAD_VALUE` · 12.3절 보너스 bool · R-5 · 너그러운 읽기 · 상한 2,147,483,647 |
| MODULE_SYSTEM | 0.7.21 | 2.1절 트리 · 최상위 허용 항목 · 모듈 대장 문단(`third_party.md`) · `LOC_BAD_VALUE` 행 — 코드 157 · 케이스 164 그대로 |
| TEST_PLAN | 0.7.26 | SD-T08 · PS-T08(모듈 대장) · PB-T02 표식 · REQ-PROC-903 — 계획 시험 664 그대로 |
| CODING_ENGINE | 0.4.11 | 1.5절 반말 규칙 · 줄인 문장 표 반말(6절 D-2) |

## 4. 시험 · 변이

대상 시험(이 worktree · 격리 홈 `build/scratch/i1/home` · `BOKO_CI_PHASE=6` · `tools/ci/run_tests.sh --add …`):

| 묶음 | 결과 |
|---|---|
| 1 — HUD 키 · 프로젝트 설정 · 배움 노트 · 말투 · 효과음 키 · 자산 검사 · CoreInfo · 저장 데이터 · 이전 · 글 한도 · 번역 키 · P5 견본 · 스키마 | 66 · 실패 0 |
| 2 — UX-H 검사 · IT-SL-07 · 누를 영역 · 접근성 P6 · 검증기 · 소리 P6 · 설정 화면 · 리허설 · 모듈 CLI · 블록 척추 · P6 아이콘 | 78 · 실패 4(모두 MT-163 한 함수 — 모듈 대장 대문자 이름 FILE_BAD_NAME · 리허설 사본에 대장 없음 → 6절 D-1로 고침) |
| 3 — 고친 뒤: 모듈 CLI · 자산 검사 · 검증기 · P5 견본 · 리허설 | 37 · 실패 0 |
| 4 — 바뀐 곳을 읽는 나머지 32 suite(입력 문맥 · UI 기준 · 버전 불일치 · 견본 · 블록 편집기 · 업적 · 방울 보너스 등) | 211 · 실패 0 |
| 5 — `faac11c` 뒤 IT-SL-08(`test_kill_mid_session.gd` — hub · draft · run 40 검사) | 1 · 실패 0(`KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0`) |

변이(돌린 뒤 되돌림 · 커밋 안 함 — 되돌린 뒤 `git diff` 해시 같음 확인):

| 변이 | 잡은 시험 |
|---|---|
| 모듈 대장을 읽지 않음 | `test_asset_check.gd::test_module_ledger_covers_its_own_module_assets` |
| 모듈 대장 행에 모듈 폴더를 붙이지 않음 | 같은 시험 |
| 라이선스 원문에 H10 모든 범주 예외 | `test_uxh_check.gd::test_h10_licence_original_urls_are_exempt_only_from_the_url_rule` |
| H10이 표지 메타를 무시 | 같은 시험 + `test_asset_check.gd::test_bug_0084_license_texts_ship_and_show_in_the_info_tab` |
| `project.godot` `guide_toggle` 줄 뺌 | `test_p6_f1_hud_keys.gd` · `test_project_settings.gd::test_input_map_matches_adr` |
| 설정 화면 표지 메타 뺌 | `test_bug_0084_license_texts_ship_and_show_in_the_info_tab`(원문 표지 셋) |
| IT-SL-08 run 지점(진짜 스냅숏을 바꿔 하네스 판정 `point run`에 넣음): 옛 판 표지 0.3.0 · 동전 +1 · 위치를 s11로 · 지금 판 틀림 · 지금 판 빈 값 | 모두 실패(진짜 스냅숏 = 통과) |

## 5. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`(`3fc01b4` 깨끗한 트리) | run `20261218T091452Z-3fc01b4-emqr` — `CI_VERDICT RESULT: FAIL failed_checks=2`(PR1 not_run · R3 창) · 시험 1,877 · 실패 0 |
| `python3 tools/ci/pre_import_check.py` · `tools/ci/g --headless --path . --import` | PASS violations=0 · 가져오기 종료 0(`preset.N.options` 오류 6줄은 run 1 C1과 같은 기존 줄) |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 — checks 192 · passed 192 |
| `python3 docs/_shared/review/r2/run_all.py` | 종료 0(`git checkout docs/_shared/review/r2/out/`) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass`(664 그대로) |
| `python3 -I tests/performance/fixtures/gen_perf_map.py docs/module-system/examples/sky_garden tests/performance/fixtures/map_samples` | 결정적 — 바뀐 것은 대장 파일뿐 |
| `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 6 --rehearsal`(`5d750e9` 깨끗한 트리) — run 2 | run `20261218T102135Z-5d750e9-2o59`: C6 시험 1,880 · **실패 1** = IT-SL-08 `run.a_committed_point`(아래). 리허설 단계 R3 검증기 `modules=5 loaded=5`(sky_garden 오류 0 · `third_party.md` 있음) · 꽂은 나무 GdUnit `test_asset_check.gd` 7/7 통과(PB-T02 · BUG-0087 · 모듈 대장)까지 본 뒤 멈춤(C6 실패로 끝 검증이 될 수 없어 — 6절 D-8) · 리허설 작업 트리 지움 |
| `tests/integration/save/kill_harness.sh run --home … --out …`(고치기 전) | 재현 — 늘 실패. 스냅숏과 시작 저장 차이 = 업적 · 보상 동전(판정이 걷어 냄) · updated_at(되돌림) · **core_version 0.3.1 ↔ 0.3.0**(판정이 다루지 않음) |
| 같은 명령(`faac11c` 고친 뒤) | `KILL_HARNESS RESULT: PASS mode=run checks=14 failed=0` |
| `caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 6 --rehearsal`(`faac11c` 깨끗한 트리) — 끝 검증 | run `20261218T111417Z-faac11c-zwle`(`faac11c`) — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3뿐**(`not_executed=9 failed=0` — 창 전용) · 시험 1,880 · 실패 0(V5 · V6 · V11) · R1 required 663 missing 0 · **PR1 PASS** `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` · CU1 `merges=8 pass=8` · M3 `modules=4 loaded=4 errors=0 checks=157` · S1 44/44 · G1 `commit=faac11cbe903 dirty=False` · C6 2,800.5 s · 꽂은 나무 IT-SL-08 통과 |

## 6. 브리프 · 정본과 다르게 한 곳

| ID | 내용 |
|---|---|
| D-1 | **모듈 대장 파일 이름 = `third_party.md`(소문자)** — D-120 글은 `THIRD_PARTY.md`. 모듈 안 이름 규칙(MODULE_SYSTEM 2.1절 `^[a-z0-9_][a-z0-9_.-]*$` · FILE_BAD_NAME 오류 — R-α RA-09 보안 규칙)이 대문자 이름을 막아, 대문자로 두면 sky_garden이 격리되고 MT-163 · PR1이 실패한다(묶음 2에서 찾음). 검증기 규칙은 건드리지 않고 이름을 규칙에 맞춤. Core 대장 `assets/THIRD_PARTY.md`는 그대로 — 8절 Q-I1-1 |
| D-2 | CODING_ENGINE 1.3절 블록 표 "설명" 칸(30행)은 해요체 그대로 둠(뜻의 원천) — 1.5절에 "로케일은 끝말만 바꾼다(ko = 반말)"를 적음. 아이가 보는 글(`blocks.json`)은 반말 |
| D-3 | R-F1-5: 조작 안내 둘째 줄 키를 줄 범주로 옮기지 않음 — 단추 범주가 더 좁아 판정이 약해지지 않는다 |
| D-4 | R-F1-3이 가리킨 파일(`test_save_load_flow.gd`)에는 우회가 없음 — IT-SL-07이 실제로 있는 `test_seven_items_persist.gd`를 고침 |
| D-5 | R-F3-2의 "REQ-BRAND-015 줄"은 TEST_PLAN에 없음(PRD에만) — 추적 행을 새로 만들지 않고 PS-T08 · REQ-PROC-903 줄에만 반영 |
| D-6 | `ui_tour.gd`가 정보 탭에 들어가는 길에 소리 탭 그림 `p6_settings_sound_ko`를 하나 더 찍음(설정을 여는 공용 도움 함수가 첫 탭을 찍는다) |
| D-7 | Q-F3-1 경로 뜻: 모듈 대장 첫 칸 = 모듈 폴더 기준 · 모듈 대장은 자기 폴더 밖을 덮지 못함 · 다른 모듈 대장도 덮지 못함 · 대장 파일 자체는 자산이 아님 · 지금 네 월드 줄은 Core 대장에 그대로 |
| D-8 | 끝 검증 run 2(`5d750e9`)를 C6 실패(IT-SL-08 한 함수) 뒤 리허설 단계 중간에 멈춤 — 시험 실패 0이 아니라 끝 검증이 될 수 없고, 리허설에서 가장 걱정한 몫(꽂은 나무 검증기 · 자산 검사 시험)은 이미 통과를 봄. 원인 = Core 0.3.1 판 올림이 드러낸 **낡은 시험 준비**: SaveManager 쓰기 공통 경로가 쓸 때마다 updated_at과 core_version을 찍는데 하네스 run 판정은 updated_at만 되돌려, 시작 저장 견본(0.3.0)과 Core 판이 같을 때만 통과했다. 고침 = core_version도 되돌려 비교하고 따로 "썼으면 지금 Core 판 · 안 썼으면 시작 저장 값"을 단언(판정 약화 없음 — 변이 4절). 제품 결함 아님(결함 ID 없음) |

## 7. 창 확인 대기(화면 잠김 — 풀리면)

- `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6 --windowed --w2`(R3 · W1 · W2)
- `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd`(창 — G 길 안내 · Esc 카드 닫기 포함)
- `caffeinate -dimsu tools/development/auto_playcheck/run_p4_flow.sh --plan p6_boko` — BUG-0064 숫자(`PHASE6_NOTES_D.md` 5절)
- F2 실기기 읽어 주기(BUG-0083 — `PHASE6_NOTES_F2.md` 7절 대기 목록)
- F3 정보 탭: `tools/development/run_game.sh --fresh` → 설정 → ℹ 정보 → Tab · [전문 보기] · PageDown, 포커스 테두리 · 글 잘림(1280×720 · 큰 글씨 · 고대비)

콘텐츠 요청: 없음(`modules/**` 안 건드림 — 네 월드 자산 줄은 Core 대장에 그대로 있어 모듈 대장이 필요 없다).

## 8. Queen 결정 요청

| ID | 내용 | 제안 |
|---|---|---|
| Q-I1-1 | 모듈 대장 이름 `third_party.md`(소문자, D-1)를 받아들일지. 같은 뿌리의 잠든 모순: MODULE_SYSTEM 2.1절 최상위 허용 항목 `README.md` · `CREDITS.md` · `LICENSE.txt`도 같은 이름 규칙에 걸려 FILE_BAD_NAME(오류)이다(지금 네 월드 · 예제에 그 파일이 없어 드러나지 않음) | 허용 목록을 소문자 이름으로 고치기(이름 규칙 · 보안 규칙 그대로) — 정확한 이름 예외는 RA-09 규칙을 넓히므로 Queen 몫 |
| Q-I1-2 | 글꼴 OFL 원문 두 개에 "advertise"가 있어 UX-H10 광고 범주(ad) 표지에 걸린다. D-120은 웹 주소만 예외로 했다. 지금은 H10 노드 검사가 화면 순회 표 상태 · W1 흐름에서 펼친 원문을 보지 않아 실패가 없지만, H10을 그 자리로 넓히면 걸린다 | 라이선스 원문 표지에 광고 범주도 예외로 하거나, 광고 패턴을 낱말 경계로 좁히기 |
| Q-I1-3 | 모듈 대장의 라이선스 글(`.txt`) 행은 Core `export_presets.cfg` include_filter에 있어야 내보내진다(검사 = LICENSE_NOT_EXPORTED). 서드파티 라이선스 글이 있는 월드를 더하면 Core 파일 변경이 필요해 G-1과 부딪친다(지금 네 월드 · 예제엔 없음) | 모듈 라이선스 글 이름 규칙(예: `modules/*/licenses/*.txt`)을 정하고 include_filter에 한 번 넣기(다음 Core 판) |
