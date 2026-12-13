# Phase 6 메모 — P6-F3 단계 6 (출시 준수: 자산 대장 · 라이선스 글 — BUG-0084 · BUG-0087) (작업자 메모, 정본 아님)

> 지시: Queen → P6-F3(2026-12-14). 읽은 것: `PHASE6_STEP6_BRIEF.md` §1 · §4 항목 1~2 · §6, `PHASE4_STEP2_BRIEF.md` §2 · §3(공통 규칙 — P4 → P6),
> `PHASE6_REVIEW.md` RA-04 · RA-05 · RA-09, WF-11(정보 탭 "버전, 만든 사람·폰트 라이선스(OFL 전문 보기), 서드파티 목록 | 링크 없음(D-023)"),
> TEST_PLAN PS-T07 · PS-T08 · PB-T02, `assets/THIRD_PARTY.md`, `export_presets.cfg`.
> 기준 커밋 `bc279ea`(`git merge-base --is-ancestor bc279ea HEAD` 참). 지시 변경: `docs/quality/defects/**`는 고치지 않는다(ID2가 만든다) — 결함 상태 · 회귀 시험은 이 메모 7절, 결함 파일 반영은 I1.
> 화면이 잠겨 있어(`CGSSessionScreenIsLocked=Yes`) 모두 headless. 창 확인 대기 1줄 = 8절 끝.

## 1. 진행(반영표)

| 지시 | 상태 | 어디서 |
|---|---|---|
| BUG-0084 ① 배포물에 라이선스 글 — 대장이 "동봉/게임 빌드에 포함"이라 적은 것 전부 | 완료 | `export_presets.cfg` 프리셋 6개(배포 3 · 벤치 3) `include_filter`에 7개 이름 |
| BUG-0084 ② 실제 내보내기로 센다 | 완료 | 5절 — `--export-pack` linux · macos · windows 모두 `.txt` 7 · PCK 안 글 = 저장소 글(SHA-256) |
| BUG-0084 ③ 설정 정보 탭: 글꼴 OFL 전문 · 자산 출처 · 오프라인 · 넘김 · 키보드 | 완료 | `settings_screen.gd` 「만든 사람들」 8줄 + 「라이선스 전문」(전문 보기/접기 — 빌드 안 파일을 읽음) · 쪽 `InfoScroll`(Tab 정지점 · ↑↓ · PageUp/PageDown) |
| BUG-0084 ④ 새 문장 ko + en · 글자 한도 | 완료 | `localization/{ko,en}/settings.json` 키 13개 — 최대 ko 71/80 · en 101/170(설명), 제목 ko 7/10 · en 13/24 |
| BUG-0087 ① 모듈 폴더 PNG 16개 대장 행 | 완료 | `assets/THIRD_PARTY.md` 자체 제작 표 — 파일마다 크기 · 바이트 · SHA-256 · 만든 커밋 |
| BUG-0087 ② 낡은 대장 행 정리 | 완료 | `editor/` · `ui/`(P3 "예정") · `cosmetics/` · `achievements/`(P6-AR "예정") → 실제 커밋 · 개수, `License.txt` 줄의 "`.import` 있음" 틀린 말 · 정보 탭 "제안" 줄 → "있음" |
| BUG-0087 ③ 자산 검사가 `modules/**`도 대장과 대조(대장에 없는 배포 자산 = 실패) | 완료 | 새 `tools/development/asset_check_ledger.gd`(CI C4 `asset_check.gd`가 부름) — 2절 |
| 결함마다 회귀 시험 + 변이 | 완료 | 3절 · 4절 |
| 마지막 CI | 완료 | 6절 |

## 2. 만든 것 · 바꾼 것

| 파일 | 내용 |
|---|---|
| `tools/development/asset_check_ledger.gd`(새, `.uid` 함께) | 대장 대조(정적 함수만). ① **ASSET_NOT_IN_LEDGER** — 배포되는 자산 파일(배포 프리셋 = `bench` 기능 없는 프리셋 중 **하나라도** 빼지 않는 파일 · 숨김/`.gdignore` 폴더 제외 · 데이터 확장자(`gd tscn tres json gdshader gdshaderinc cfg godot md import uid remap`) 밖은 모두 자산 = 모르는 꼴은 실패 쪽)이 대장 서드파티 행 또는 자체 제작 접두어에 없음. ② **LEDGER_ROW_DANGLING** — 서드파티 행 경로가 없음 · 자체 제작 접두어 아래 파일 0. ③ **LICENSE_NOT_EXPORTED** — 대장의 `.txt` 행마다, 프리셋(벤치 포함) 각각의 `include_filter`가 그 경로를 잡지 않거나 `exclude_filter`가 뺌(엔진과 같은 `matchn` — 경로 / `res://` 경로 둘 다) |
| `tools/development/asset_check.gd` | 뿌리에 `assets/THIRD_PARTY.md`가 있으면 대장 몫을 돌려 위반을 합침 · 끝 표식 줄에 `ledger_assets=… licenses=…`(견본 뿌리 = 대장 없음 → 0 · 기존 견본 시험 그대로) |
| `tools/development/asset_check_export.sh`(새) | 실제 `--export-pack`(기본 linux, `--preset`) → "Storing File" 줄 = 파일 목록 · `.txt` 수 → 빈 탐침 프로젝트가 그 PCK를 `load_resource_pack`으로 열어 대장 `.txt` 행마다 PCK 안 글 SHA-256 = 저장소 글 · 글꼴 글은 "SIL OPEN FONT LICENSE" 포함. 끝 줄 `EXPORT_LICENSE_CHECK RESULT: PASS|FAIL preset=… files=… txt=… licenses=ok/want` |
| `export_presets.cfg` | 6 프리셋 `include_filter` 끝에 `assets/fonts/Jua-OFL.txt, assets/fonts/Pretendard-LICENSE.txt, assets/audio/music/License.txt, assets/audio/sfx/kenney_{impact_sounds,interface_sounds,music_jingles,digital_audio}/License.txt` |
| `assets/THIRD_PARTY.md` | 머리 글(두 검사 · 정보 탭) · 라이선스 글 7줄 "용도 · 배포"를 사실대로(내보내기 포함 · 정보 탭) · Kenney 24줄 · 음악 줄 크레딧 칸 → 「만든 사람들」 · 자체 제작 접두어 4줄 낡은 "예정" → 실제(editor 51 `160997c`·`af79e6a`·`49f1b7a` · ui 75 `41c16d7`·`962e784` · cosmetics 19 · achievements 21 `d202ccb`) · 모듈 그림 16행 · 변경 이력 1줄 |
| `presentation/menus/settings/settings_screen.gd` | 정보 탭: 제품 · 버전 · 만든 이 · 약속 → 「만든 사람들」 머리 + `Credit_*` 8줄(글꼴 요약 · Jua · Pretendard · Kenney 효과음 · 음악 · 반복 곡 편곡 · 자체 제작 · 엔진) → 「라이선스 전문」 머리 + 안내 + [전문 보기](SecondaryButton 240×64, 아이콘 list/fold) → 처음 누를 때 만드는 `Licenses` 상자: 이름마다 「{name} 라이선스」 + 원문 `Label`(번역 끔 · 줄 바꿈 · 캡션 글꼴) — Jua · Pretendard = `res://assets/fonts/*.txt`(빌드 안 그 파일) · Godot Engine = `Engine.get_license_text()`. 정보 쪽 = 안쪽 클래스 `InfoScroll`(ScrollContainer, `FOCUS_ALL` · `draw_focus_border`) — 쪽에 초점: ↑↓ 64 px · PageUp/PageDown 0.8 화면, 끝이면 키를 놓아 줌 · 안쪽 단추에 초점: PageUp/PageDown은 `_unhandled_key_input`으로 쪽이 넘김. 공개 `set_licenses_shown` · `get_licenses_button` · 정적 `license_text(id)` |
| `localization/{ko,en}/settings.json` | 새 키 13: `core.settings.info.credits` · `credit.{jua,pretendard,sfx,music,music_loop,self,engine}.desc` · `licenses` · `licenses.desc` · `licenses.show` · `licenses.hide` · `license.title`(`{name}`) — 링크 · URL 없음(UX-H10) |
| `tests/unit/tools/test_asset_check.gd` | 회귀 시험 2 + 키보드 시험 1(3절) |

## 3. 시험

| 시험(`tests/unit/tools/test_asset_check.gd`) | 태그 | 무엇을 모는가 |
|---|---|---|
| `test_bug_0087_every_shipped_asset_is_in_the_ledger` | `## @test-id BUG-0087` | user:// 견본 뿌리(대장 · 프리셋 배포 1 + 벤치 1 · 글꼴 + OFL · 자체 제작 SVG · 대장에 없는 `modules/demo/assets/ui/thumbnail.png` · 모르는 꼴 `.mp3` · 모듈 데이터 · 프리셋이 뺀 `tests/`·`tools/` 그림 · `.gdignore` · 숨김 폴더): ① 위반 = 모듈 그림 · mp3 정확히 둘, 자산 목록 5 ② 자체 제작 줄 더함 → 0 · 없는 서드파티 행 · 빈 접두어 = LEDGER_ROW_DANGLING 2 ③ CI C4와 같은 CLI(`asset_check.gd --root`) 종료 1 · 위반 줄 · `ledger_assets=6 licenses=1` ④ **실제 저장소** 위반 0 · `modules/` 자산 ≥ 16 · 견본 뿌리(대장 없음)는 대장 몫 0 |
| `test_bug_0084_license_texts_ship_and_show_in_the_info_tab` | `## @test-id BUG-0084` | ① 실제 대장의 `.txt` 행 = 7개 정확히 · 파일 있음 · 실제 프리셋 6개 모두 포함·안 뺌 · 판별력(메모리 안 변형: 이름 하나 지움 → "preset linux include_filter does not list it" · `assets/fonts/*` 빼기 → "preset macos exclude_filter removes it") ② **실제 셸**(ShellFixture) 설정 ℹ 정보 탭: `Credit_*` 8줄 보임 · 키 13개 ko · en 있음 · 처음 접힘 → [전문 보기] → 펼침 · 단추 글 `…licenses.hide` · Jua/Pretendard 원문 = 파일 글 그대로(끝 공백만 뺌) · "SIL OPEN FONT LICENSE Version 1.1" · "Reserved Font Name Pretendard" · 번역 끔 · 엔진 원문 = `Engine.get_license_text()` · `LinkButton`·`RichTextLabel` 0 · 다시 누르면 접힘 · 셸 로그 오류 0 |
| `test_info_tab_is_keyboard_reachable_and_scrolls` | (없음 — R2는 한 태그 한 함수) | 실제 키(`Viewport.push_input`): `Tab_info` → Tab → 쪽(`Page_info`) → Tab → [전문 보기] → Enter 펼침 · 넘길 거리 > 500 px · 단추 초점에서 PageDown → 쪽이 넘어가고 초점 그대로 · 쪽 초점 ↓ = +64 · PageDown · PageUp · 맨 위에서 ↑ = 0 그대로 |

함께 돌린 관련 시험 15개(PS-T07 · PS-T08 `test_project_settings` · `test_text_limits` · `test_core_sfx_keys` · `test_audio_p6` · `test_spine_blocks` · `test_p6_icons` · `test_settings_p4` · `test_settings_screen` · `test_puzzle_translation_keys` · `test_accessibility_p6` · `test_dev_scene_fallback` · `test_scene_transition_leaks` · `test_fh_menus` · `test_layer_rules` · `test_pseudo_locale_modules`): 122 testcase 실패 0.

## 4. 변이(판별력 — 돌린 뒤 `git checkout`으로 되돌림 · 커밋 안 함)

| # | 깨뜨린 것 | 결과 |
|---|---|---|
| M1 | 대장에서 모듈 그림 한 줄(`modules/robo_factory/assets/ui/cos_hat_gear.png`) 지움 | `asset_check` **FAIL** `violations=1`(ASSET_NOT_IN_LEDGER 그 파일) · BUG-0087 시험 **실패**(④) · PB-T02 `test_texture_sizes_within_budget`도 실패(실제 저장소 위반 0 단언) |
| M2 | 대장 대조 범위를 옛 PS-T08처럼 `addons/` · `assets/`로 좁힘 | BUG-0087 시험 **실패**(① 모듈 그림 · mp3 위반 기대 → 비어 있음). 나머지 5 통과 |
| M3 | 6 프리셋 `include_filter`에서 `assets/fonts/Jua-OFL.txt` 지움 | `asset_check` **FAIL** `violations=6`(LICENSE_NOT_EXPORTED × 프리셋 6) · BUG-0084 시험 **실패**(①) · BUG-0087 · PB-T02도 실패(실제 저장소 위반) · 실제 내보내기 `EXPORT_LICENSE_CHECK RESULT: FAIL preset=linux files=1393 txt=6 licenses=6/7`(Jua-OFL.txt missing) |
| M4 | 정보 탭이 파일을 읽지 않음(`license_text` = "" — 옛 한 줄 안내 수준) | BUG-0084 시험 **실패**(②) · 나머지 통과 |
| M5 | `InfoScroll` `focus_mode = FOCUS_NONE` | 키보드 시험 **실패** · 나머지 통과 |

## 5. 실행한 명령과 결과(이 worktree, `BOKO_GODOT_HOME=build/scratch/F3/home` 격리 홈)

| 명령 | 결과 |
|---|---|
| (고치기 전) `tools/ci/g --headless --path . --export-pack linux build/scratch/F3/export_before/boko.pck` | 종료 0 · "Storing File" **1,387** · `.txt` **0**(RA-04 재현) |
| `tools/ci/g --headless --path . --script res://tools/development/asset_check.gd`(처음, 대장 몫만 넣고 고치기 전) | FAIL 71(LICENSE_NOT_EXPORTED 42 · 모듈 그림 16 · 벤치 전용 `tests/performance/**` — 배포 범위를 배포 프리셋으로 좁힘, N-F3-04) |
| 같은 명령(고친 뒤) | `ASSET_CHECK RESULT: PASS violations=0 files=269 textures=218 meshes=0 warnings=1 ledger_assets=279 licenses=7`(279 = `assets/audio` ogg 26 · wav 31 · txt 5 · `assets/fonts` otf 2 · ttf 1 · txt 2 · `assets/ui` svg 196 · `modules/` png 16) |
| `tools/development/asset_check_export.sh --out build/scratch/F3/export_after` | `EXPORT_LICENSE_CHECK RESULT: PASS preset=linux files=1394 txt=7 licenses=7/7` — 앞뒤 파일 목록 차이 = 라이선스 글 7개뿐 |
| `… --preset macos` · `… --preset windows` | `PASS preset=macos files=1394 txt=7 licenses=7/7` · `PASS preset=windows files=1394 txt=7 licenses=7/7` |
| `tools/ci/run_tests.sh --add res://tests/unit/tools/test_asset_check.gd` | 6 testcase 실패 0 · 엔진 오류/경고 줄 0 |
| 관련 시험 15개(3절 끝) | 122 testcase 실패 0 |
| `i18n_check.gd` · `check_scripts.gd` · `check_layers.sh` · `check_brand.sh` | `I18N_CHECK RESULT: PASS violations=0 files=356` · `CHECK files=720 errors=0` · `LAYER_CHECK RESULT: PASS violations=0 files=822` · `BRAND_CHECK RESULT: PASS hits=0` |
| 글자 한도(`build/scratch/F3/keys.py` — text_limits.json 범주 규칙 그대로, `{x}` = 2자) | 새 키 13 모두 안: 설명 최대 ko 71/80 · en 101/170, 제목 최대 ko 7/10 · en 13/24 |
| `make_world_icons.gd`(모듈 그림 출처 확인 — 남의 도구, 돌리기만) | W1 바이트 같음(= 커밋 `e1d8990` 그림) · W2 다름 · W3 · W4 `SCRIPT ERROR: Invalid call 'String' constructor`(91행 — 지금 모듈 데이터 꼴과 안 맞음) → 대장에는 W2~W4 "재생성 가능"을 적지 않고 만든 커밋만 |

## 6. 마지막 CI

`caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6` — 커밋 `e73e012` 위 깨끗한 트리(G1 `dirty=False`), 화면 잠김 → headless.

- run_id `20261213T184744Z-e73e012-uxgh` · 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2` · 실패 = **PR1**(`PR:not_run`) · **R3**(`not_executed=9 failed=0` — 창 모드) 둘뿐(브리프 §6이 허용한 둘)
- GdUnit4 testcase **1,849** · 실패 0 · 오류 0(results.xml 스위트 274 모두 `failures="0"`) · C6 2,778 s · V7 0 hits
- R1 `required=663 missing=0` · R2 `dup=0 orphan=0 placement=0` · R4 `planned_total=664`
- CU1 PASS(`merges=8 pass=8 fail=0`) · M3 PASS(`modules=4 … errors=0 stages_solved=44 checks=157`) · S1 PASS(44 = CLI 44 = 시험 44)
- T1 `ASSET_CHECK:PASS`(대장 몫 포함) · L1 · PI · V1~V12 PASS

## 7. 결함 상태(결함 파일 반영 = I1)

| 결함 | 상태(제안) | 회귀 시험 | 고친 커밋 |
|---|---|---|---|
| BUG-0084(RA-04 · RA-05) | 수정됨 | `tests/unit/tools/test_asset_check.gd::test_bug_0084_license_texts_ship_and_show_in_the_info_tab` (+ 키보드 `test_info_tab_is_keyboard_reachable_and_scrolls` · 실측 `tools/development/asset_check_export.sh`) | `e73e012` |
| BUG-0087(RA-09) | 수정됨 | `tests/unit/tools/test_asset_check.gd::test_bug_0087_every_shipped_asset_is_in_the_ledger` (CI C4 `asset_check` 대장 몫) | `e73e012` |

RA-09 셋째 점(`test_core_sfx_keys.gd` 머리말 "≤ 3 s · 반복 없음"이 합성 WAV는 안 봄 — 문구만 낡음)은 내 파일이 아니라 고치지 않음 → 요청 R-F3-5.

## 8. 정본과 다르게 한 곳 · 내가 정한 것 (N-F3)

| ID | 내용 | 까닭 |
|---|---|---|
| N-F3-01 | 라이선스 원문은 정보 탭에 바로 펼치지 않고 [전문 보기]를 눌러야 만든다(처음 접힘) | WF-11 "OFL 전문 보기" 그대로 · 원문 세 개(OFL 둘 약 8,800자 + MIT 약 1,100자)가 탭을 열 때마다 생기지 않게 · 원문 안 URL(OFL · Pretendard 글에 있음)이 화면 둘러보기(UX-H10 "보이는 화면에 URL 없음")에 늘 걸리지 않게 — Q-F3-2 |
| N-F3-02 | 엔진 Godot의 MIT 원문도 넣었다(`Engine.get_license_text()`) | 브리프는 글꼴 OFL · 자산 출처만 — MIT도 "사본마다 고지" 조건이라 같은 자리에. 엔진이 쓰는 서드파티(FreeType 등) 고지는 넣지 않음 → R-F3-3 |
| N-F3-03 | "PS-T08(자산 검사)이 modules도 본다"를 **CI C4 `asset_check`의 대장 몫**으로 했다. `test_project_settings.gd`의 PS-T08 자체(`addons/` · `assets/`)는 그대로 | PS-T08 파일은 내 소유가 아님 · 자산 검사(C4)는 이미 모든 CI에서 도는 표식 줄 판정(T1)이라 빠지지 않음 → R-F3-2 |
| N-F3-04 | "배포되는 자산" = **배포 프리셋**(`bench` 기능 없음)이 싣는 파일. 벤치 프리셋만 싣는 `tests/performance/**`는 대장 대상 밖. 라이선스 글 포함은 **벤치 포함 6개 모두** 본다 | 벤치 빌드는 아이에게 가지 않는 측정용 · 그래도 라이선스 글은 어느 빌드에나 같이 |
| N-F3-05 | 대장 대상 = 데이터 확장자 목록 밖의 **모든** 파일(모르는 꼴도 자산) | 새 자산 꼴이 생겨도 조용히 빠지지 않게(실패 쪽으로 닫힘) |
| N-F3-06 | 모듈 그림 16개는 접두어가 아니라 **파일마다** 행(크기 · 바이트 · SHA-256 · 만든 커밋) | 모듈 폴더에 나중에 서드파티 그림이 들어와도 접두어가 덮어 버리지 않게 |
| N-F3-07 | `include_filter`는 `*.txt`가 아니라 **경로 이름 7개** | PS-T07(`*.txt` 금지 — 개발 문서가 빌드에 들지 않게)과 맞춤 |
| N-F3-08 | 안쪽 단추에 초점이 있을 때 PageUp/PageDown을 쪽이 받는 길 = `_unhandled_key_input` | 키 입력은 초점 컨트롤에만 가고 부모 `_gui_input`으로 올라가지 않음(실측 — 처음 구현이 그 가정으로 실패) · ↑↓는 그 단추의 초점 이동이라 건드리지 않음 |

창 확인 대기(화면 잠김 — 풀리면 한 줄): `tools/development/run_game.sh --fresh` → 설정 ⚙ → ℹ 정보 → Tab으로 쪽 · [전문 보기] · PageDown, 포커스 테두리가 보이는지 · 글이 잘리지 않는지(1280×720 · 큰 글씨 · 고대비).

## 9. 태그 뒤 Core 변경(`core-v0.3.0` 뒤 — 0.3.1 PATCH에 들어감)

| 파일 | 사유 |
|---|---|
| `export_presets.cfg` | BUG-0084 — 라이선스 글 7개 `include_filter`(6 프리셋) |
| `presentation/menus/settings/settings_screen.gd` | BUG-0084 — 정보 탭 「만든 사람들」 · 라이선스 전문 · 키보드 넘김(`InfoScroll`) |
| `localization/ko/settings.json` · `localization/en/settings.json` | BUG-0084 — 새 키 13 |
| `assets/THIRD_PARTY.md` | BUG-0084 · BUG-0087 — 배포 문구 사실대로 · 모듈 그림 16행 · 낡은 줄 |
| `tools/development/asset_check.gd` · `asset_check_ledger.gd`(+`.uid`) · `asset_check_export.sh` | BUG-0087 · BUG-0084 — 대장 대조 · 내보내기 실측(개발 도구 — `tools/*`는 배포 프리셋이 뺌) |
| `tests/unit/tools/test_asset_check.gd` | 회귀 시험 |

버전 · CHANGELOG는 건드리지 않음(I1). `modules/**` 변경 없음.

## 10. 변경 요청(R-F3)

| ID | 누구 | 내용 |
|---|---|---|
| R-F3-1 | I1 | 결함 파일 BUG-0084 · BUG-0087 · INDEX 줄 → `수정됨` + 7절 회귀 시험 · 커밋. CHANGELOG `[0.3.1]` 한 줄씩 |
| R-F3-2 | ID2(TEST_PLAN) · I1 | TEST_PLAN §3.10 PS-T08 행 · REQ-PROC-903 · REQ-BRAND-015 줄에 "배포 자산 전부(모듈 폴더 포함) = C4 `asset_check` 대장 몫(ASSET_NOT_IN_LEDGER · LEDGER_ROW_DANGLING · LICENSE_NOT_EXPORTED) · 회귀 BUG-0087" 추가. PB-T02 끝 표식 줄에 `ledger_assets` · `licenses`. (선택) PS-T08 시험이 `asset_check_ledger.gd`를 불러 같은 규칙을 쓰게 |
| R-F3-3 | Phase 8 포장(ADR-0027 `THIRD_PARTY.txt`) | 엔진이 쓰는 서드파티 고지(`Engine.get_copyright_info()` · `get_license_info()` — FreeType · HarfBuzz 등) 전문은 정보 탭에 없음. 포장 때 `THIRD_PARTY.txt`에 |
| R-F3-4 | F1(BUG-0077) | 정보 쪽 `Page_info`(`InfoScroll` — ScrollContainer, `FOCUS_ALL` · `draw_focus_border`)도 Tab 정지점 넘김 영역 → 테마 `ScrollContainer` focus 꼴 · H13 넓힌 셈에 들어가는지 병합 때 확인 |
| R-F3-5 | I1(파일 주인) | `tests/unit/presentation/procedural/test_core_sfx_keys.gd` 머리말 "≤ 3 s · 반복 없음" — 합성 WAV 31은 `test_audio_p6.gd`가 봄을 한 줄(RA-09 셋째 점, 문구만) |
| R-F3-6 | I1(`ui_tour.gd`) | 설정 둘러보기가 소리 · 언어(· 접근성 · 보호자) 탭만 감 → ℹ 정보 탭(전문 펼친 상태 포함)도 가서 누를 영역 · 포커스 링 · 글 잘림을 보게. 펼친 원문 안 URL은 Q-F3-2 결정대로 |
| R-F3-7 | `make_world_icons.gd` 주인 | 지금 모듈 데이터로 W3 · W4가 91행에서 멈춤 · W2 출력이 커밋 그림과 다름 — 모듈 그림을 다시 만들 일이 생기면 먼저 고칠 것(관찰만) |

## 11. Queen 결정 요청

| ID | 질문 | 내 제안 |
|---|---|---|
| Q-F3-1 | 모듈 자산의 대장 행이 Core 파일 `assets/THIRD_PARTY.md`에 있다 → 콘텐츠 병합(G-1 · G-1′ = `modules/<id>/**`만)이 새 그림을 넣으면 C4가 ASSET_NOT_IN_LEDGER로 실패하고, 고치려면 Core 파일을 건드려야 한다(CU 게이트와 부딪힘) | (a) 모듈마다 대장 `modules/<id>/ASSETS.md`(같은 표 꼴)를 대장 몫이 함께 읽음 — Core 0.3.1 또는 다음 MINOR. (b) 지금처럼 Queen이 콘텐츠 병합 때 Core 대장에 행 추가(Core 변경으로 기록). (c) `modules/` 접두어 전체를 자체 제작으로 — 서드파티가 숨어 들 수 있어 비추천. **(a) 제안** |
| Q-F3-2 | 펼친 라이선스 원문 안의 URL(OFL 1줄 · Pretendard 2줄 — 원문은 바꿀 수 없음) vs UX-H10 "보이는 화면에 URL 없음" · D-023 "링크 없음" | 누를 수 없는 글(Label, LinkButton · RichTextLabel 0 — 시험이 봄)이므로 "링크 아님" → UX-H10의 예외로 "라이선스 원문 안 URL" 한 줄(ID2 UI_UX_SPEC) |
