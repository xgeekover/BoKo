# Phase 6 메모 — P6-S 단계 0 (계약 고정: 꾸미기·업적·종 계약 · 소리·음악 키 · 새 화면 4개 · 읽어 주기 포트 · 새 계획 ID · 결함 목록) (작업자 메모, 정본 아님)

> 지시: Queen → P6-S(2026-12-13). 읽은 것: `PHASE6_PLAN.md` 전부(특히 "단계 0 — 계약 목록" 1~14 · 부록 A Q-PB-1~19 · Q-PA-1~12),
> `docs/_shared/BRIEF.md` D-109~D-112, `PHASE6_SURVEY_STRUCTURE.md` · `PHASE6_SURVEY_TESTS.md` 전부, `PHASE5_NOTES_S.md`(형식) · `PHASE4_STEP2_BRIEF.md` 2·3절,
> 고친 정본의 해당 절, 관련 코드(ProgressionService · GameState · AppServices · AudioManager · EditorSfx · CosmeticDefinition · AchievementDefinition · CoreDataLoader · `text_limits.json` · `extract_planned_tests.py` · `test_ci_selftest.gd`).
> 기준 커밋 `f589f5a`(`git merge-base --is-ancestor f589f5a HEAD` 참). **단계 0만 하고 멈춘다.**

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `f589f5a`, 작업 트리 깨끗, 기준선 추출 `total=658 r4=pass` · R1·R2 종료 0 |
| WAV 가져오기 확인(위험 E-1) | 완료 | 7.1절 — 저장소 밖 임시 프로젝트 |
| A. 정본 계약 | 완료 | 2절 표 — 커밋 `f21fb7c` · `e3749dc` · `ac059c4` |
| B. 코드 스텁 | 완료 | 4절 — 커밋 `1b89d86` |
| C. 예약(THIRD_PARTY 접두 · 로케일 파일 · 글자 수 범주) | 완료 | 3절 |
| D. 결함 기록부 | 완료 | `docs/quality/defects/INDEX.md` — BUG-0001~0063 |
| 검증(추출 · R1·R2 · 빠른 시험 · CI) | 완료 | 추출 `total=664 r4=pass` · R1·R2 종료 0 · CI `20261213T002948Z-18a641d-eotp` = 시험 1,665 · 실패 0, 실패 판정은 예상한 R3(창 모드 9)·PR1(not_run)뿐 — 7.5절 |

## 2. 정본 반영표 (계획 단계 0 목록 ↔ 고친 곳)

| 목록 | 무엇 | 고친 곳(버전) |
|---|---|---|
| 1 | Core 카탈로그 꼴 · 개수(꾸미기 23 = Core 19 + 모듈 4 · 업적 25 = Core 21 + 모듈 4 · `ach_gems_all` 44) | DATA_MODEL **0.7.15** "Core 카탈로그 꼴" 절 · §3.2 키 꼴 · §11.3 조건 `hub_collectibles_total` · GAME_DESIGN **0.4.10** §7.7 |
| 2 | 새 자산 키 이름표 | GAME_DESIGN §9.9 — 메시 8 · fx 2 · 효과음 31 · 음악 6 = 47. `ui_press` → `ui_tap` 하나(UI_UX_SPEC 6.14절 · ARCHITECTURE §5.15 규칙) |
| 3 | ProgressionService P6 공개 API · 결과 코드 · 알림 사건 | ARCHITECTURE **0.9.17** §5.14.10 "P6 더하기" + PS-5~PS-8(알림 = 기존 `EventManager.achievement_unlocked`) |
| 4 | 저장 새 선택 필드 쓰기 규칙 · v1 그대로 · R-5 | DATA_MODEL §12.3 "P6 새 선택 필드 — 쓰는 규칙" · 견본 이름 `tests/fixtures/saves/v1/p6_optional_fields.json`(만드는 것 = P6-T) · 지금 빌드 R-5 실측 = 7.4절 |
| 5 | `hub.collectibles` · 마커 = 노드 경로 · 30코인 · 조건 · 검증 코드 · MT 경우 | DATA_MODEL §8.2.2 HubCollectible · §11 rewards.json `hub_collectibles_complete` · MODULE_SYSTEM **0.7.18** §3.4.11 끝 표(새 코드 0) · §12.3 MT-046·048·054·055·153 경우 덧붙임 |
| 6 | 새 화면 4 · Overlay 값 | UI_UX_SPEC **0.4.17** §2.1 "P6 새 화면 4" 표 · ARCHITECTURE §5.15 UIManager 메모(Overlay 새 값 없음) |
| 7 | AudioManager 음악 API · 보드 사건 → 소리 · 한 곡 + 실행 중 변화 | ARCHITECTURE §5.15 P6 블록 · UI_UX_SPEC 6.14절 "보드 사건" 열(16종 전부) · GAME_DESIGN §10.2 · §10.3 다시 씀 |
| 8 | 읽어 주기 포트 | ARCHITECTURE §5.8.1 SpeechPort(SP-1~SP-5) · ADR-0025 개정 줄 · §4.2 `AppServices.speech` |
| 9 | 고대비 토큰 값(2D만) | UI_UX_SPEC §7.1 "고대비 토큰 값" 표(대비 계산값 함께) |
| 10 | Core 버전 규칙 | MODULE_SYSTEM §10.3 "Phase 6" 줄(0.3.0 한 번 → 태그 → G-1′ ×4 → 그 뒤 0.3.x PATCH) |
| 11 | 자체 제작 접두 · 로케일 파일 · 글자 수 범주 | `assets/THIRD_PARTY.md` 접두 3 · 3절 로케일 표 · `tools/development/text_limits.json` 범주 3 + UI_UX_SPEC §1.3 |
| 12 | P6 기능 계획 ID | TEST_PLAN **0.7.23** — RW-T19·T20 · IT-SL-13·14 · IT-LO-09 · ES-T15 → 합계 **664** · 자기 시험 줄 664 |
| 13 | 결함 기록부 | `docs/quality/defects/INDEX.md` + TEST_PLAN §8.4 줄 |
| 14 | 바람방울 모순 | GAME_DESIGN §4.1.5 · §7.4 · §7.7 · §7.9 — **30코인만, 32개 = `core.ach_bells_all`**, 꾸미기 23 그대로 |

## 3. 예약

**로케일 파일 이름**(`localization/{ko,en}/<이름>.json` — CoreDataLoader가 폴더의 `*.json`을 다 읽으므로 이름은 병합 충돌만 막는다. ko·en 둘 다 만든다):

| 작업자 | 새 파일(지금 없음) | 고쳐도 되는 기존 파일 |
|---|---|---|
| P6-PR | `cosmetics.json`(`core.cos.*`) · `achievements.json`(`core.ach.*`) | `progression.json` |
| P6-CS | `character.json`(보코 상태 · 상점) | `reward.json`(레벨 업 · 업적 알림) |
| P6-LG | `guide.json`(배움 노트 화면) · `learn.json`(`core.learn.*`) | — |
| P6-PC | `parent_corner.json`(보호자 공간) · `break.json`(쉬어 가기) | `parent.json`은 그대로 둔다(기존 4키 — 충돌 피함) |
| P6-AX | `access.json`(고대비 · 색 무늬 · 읽어 주기 · 🔊) | `settings.json`(스위치 이름 — AX만) |
| P6-ED | — | `puzzle.json` · `editor.json` |
| P6-EX | — | `explore.json` |
| P6-I0 | — | `ui.json`(공용 통) |
| SN · AR · T · C · D · M | 없음(C의 문장은 `modules/` 안) | — |

**글자 수 범주**(`text_limits.json` — 일반 규칙보다 앞에 둠): `core_cos_name` 8/18 · `core_ach_name` 12/28 · `core_desc` 30/64 문장 규칙. null 범주는 여전히 `core.brand.` 하나.

**자체 제작 접두**: `assets/audio/sfx/boko_synth/`(P6-SN) · `assets/ui/icons/cosmetics/` · `assets/ui/icons/achievements/`(P6-AR). 음악 `assets/audio/music/`은 서드파티(CC0) — 파일을 들일 때 P6-SN이 대장 위 표에 행을 더한다(미리 넣으면 PS-T08이 "가리키는 파일 없음"으로 FAIL).

## 4. 스텁 (모두 "스텁"이라고 적어 둠 — 본문 없음)

| 파일 | 무엇 |
|---|---|
| `core/application/progression/progression_service.gd` | P6 공개 함수 11개(`set_core_catalog` · `get_cosmetic` · `list_cosmetics` · `buy_cosmetic` · `equip_cosmetic` · `unequip_slot` · `get_loadout` · `pick_collectible` · `hub_collectibles` · `evaluate_achievements` · `add_play_time`) — `Result`는 `not_implemented`, 질의는 빈 값, 쓰기 0. 부르는 곳 없음 |
| `core/application/ports/speech_port.gd`(+ `.uid`) | `@abstract class_name SpeechPort` — `list_voices` · `speak` · `stop` · `is_speaking` |
| `core/application/common/app_services.gd` | `var speech: SpeechPort = null`(조립 = P6-AX) |

화면 등록 스텁은 넣지 않았다 — 씬 없이 SCREENS·MODALS에 넣으면 UX-A 화면 순회가 깨진다(N-S-06).

## 5. 계획 ID → 맡을 작업자 (제안)

| ID | 맡을 작업자 | 기대는 무엇에 기대나 |
|---|---|---|
| RW-T19 업적 한 번·알림 | P6-PR | Core 카탈로그 · `evaluate_achievements` |
| RW-T20 사기·입기 규칙 | P6-PR | `buy_cosmetic` 등 |
| IT-SL-13 탐험·퍼즐 둘 다 보임 | P6-CS | `loadout_resolver.gd` + PR API |
| IT-SL-14 바람방울 → 저장 → 업적 | P6-EX | PR `pick_collectible` · T 견본 모듈(G-1′ 전) |
| IT-LO-09 읽어 주기 | P6-AX | `tests/support/fake_speech_port.gd` |
| ES-T15 쉬어 가기 미룸 | P6-PC | 쉬어 가기 시계 |
| MT-046·048·054·055·153 바람방울 경우 | P6-PR | 검증기 · 스키마 |
| IT-SL-07 · IT-SL-08 · SCN-06(기존 P6 ID) | P6-T | 계획 단계 3 |
| 보드 사건 → 소리(ID 없음 — UI_UX_SPEC 6.14절 규칙 ①이 "대응 누락 = 시험 실패") | P6-SN | `AudioManager.sfx_for_event` |
| 고대비 · 화면 순회(기존 UX-A·UX-H) | P6-AX · P6-D | — |

## 6. 내가 정한 것 · 계획과 다른 곳 (N-S)

| # | 무엇 | 왜 |
|---|---|---|
| N-S-01 | **새 MT ID 없음** — 바람방울 검증 경우는 기존 MT 행에 덧붙임 | 추출기는 MT 번호 160~171만 P5, 나머지는 P4로 본다 → 새 MT는 곧바로 `--phase 5` 필수가 되어 C8 FAIL. 새 ID가 필요하면 추출기 소유자가 `MT_P6` 범위를 더해야 한다(8절 요청) |
| N-S-02 | 새 메시 **8**(계획 "≈9") | 꾸미기 7 + 바람방울 1. 동전 원판은 `piece_coin` 모양 바꿈이라 새 키 아님 |
| N-S-03 | fx 이름 `core.fx.bell_glint` · `core.fx.equip_twinkle`, 음악 키 `core.music.{title,island,factory,forest,space,ending}` | 정본에 이름이 없었음 |
| N-S-04 | `core.ach_bells_all` 보상 = 코인 50 | 다른 "전부 모으기" 업적과 같은 층. Queen 확인 요청(9절) |
| N-S-05 | 런타임에 바람방울 마커가 없으면 그 방울만 빠지고 월드는 열림(검증 FULL은 REF_MARKER_MISSING) | 아이 진행을 막지 않음 |
| N-S-06 | GameState에 Overlay 새 값 없음 · 화면 등록 스텁 없음 | 넷 다 흐름을 바꾸지 않는 UI 스택. 씬 없는 등록은 UX-A를 깸 |
| N-S-07 | `learning_guide` = SCREENS push(표 #10 "S(모달 스택)" — 설정과 같은 꼴), `break_reminder`만 MODALS | 탭 많은 전체 화면 · 덮인 화면 처리 중지 |
| N-S-08 | 읽어 주기 = **따로 포트**(PlatformPort에 안 붙임) | 시험 대역을 따로 끼우고, null이면 기능 없음으로 끝 |
| N-S-09 | `music_for`: 월드 `theme.music`이 null이면 음악 멈춤 | 모듈이 곡을 안 정하면 소리 없음이 안전 |
| N-S-10 | `get_loadout` 빈 슬롯 = 기본 Core 꾸미기(hat 탐험 모자 · body_color 코랄) | 화면마다 기본값을 다르게 정하지 않게 |
| N-S-11 | 고대비 토큰 값(§7.1 표)은 내가 계산해 고름 — 대비 7:1 이상 | 정본에 값이 없었음. 사람 눈 확인 없음 |
| N-S-12 | **결함 기록부 = 표 한 파일**(옛 결함 63줄, `BUG-NNNN.md` 파일 없음) | 고친 결함을 파일로 만들면 판정기 R5가 `@test-id BUG-NNNN` 통과 시험을 요구 — 옛 회귀 시험에 BUG 태그가 없어 CI FAIL. 새 결함은 BUG-0064부터 파일 |
| N-S-13 | 결함 심각도 63줄 모두 "(추정)", 독자 IP·말맛 5줄은 "미정" | 계획 지시 · 사람 리뷰 없음 |
| N-S-14 | 음악 "한 곡 + 실행 중 변화" 값(저역 통과 약 3,000 Hz · −3 dB · 0.5 s) | Q-PB-3. 사람 귀 확인은 대기(D-112) |

## 7. 실제로 돌린 명령과 결과

### 7.1 Godot WAV 가져오기 확인 (위험 E-1)

- 자리: 저장소 밖 임시 프로젝트(`build/scratch/S/wavcheck` — git 무시, 지금은 지움). Godot `4.7.2.stable.official.ed1daf0bf`, `BOKO_GODOT_HOME` = 격리 폴더.
- 입력: Python 표준 `wave`로 만든 16비트 모노 44.1 kHz · 0.3초 · 440 Hz 사인(최고 12000). 외부 도구(ffmpeg·sox·oggenc·numpy) 없음.
- `--import` 종료 0. 기본 `.wav.import` = importer `wav`, 형 `AudioStreamWAV`, 결과 `.sample`. 기본 값 `compress/mode=2`, `edit/trim=false`, `edit/normalize=false`, `edit/loop_mode=0`, `force/mono=false`, `force/max_rate=false`.
- `AudioStreamWAV.Format` = `FORMAT_8_BITS, FORMAT_16_BITS, FORMAT_IMA_ADPCM, FORMAT_QOA`. 엔진 안내 글 = "PCM (Uncompressed), IMA ADPCM, Quite OK Audio".

| `compress/mode` | 가져온 형식 | `.sample` 크기 | 길이 |
|---|---|---|---|
| 0 | 16비트 PCM | 26,831 B | 0.300 s |
| 1 | IMA ADPCM | 6,991 B | 0.300 s |
| **2(기본)** | **QOA** | 5,747 B | 0.300 s |
| 3 · 4(범위 밖) | 16비트 PCM | 26,831 B | 0.300 s |

- 헤드리스 디코드: `instantiate_playback()` → `start()` → `mix_audio(1.0, n)`이 세 형식 모두 된다. 최고값 PCM 0.3662 · ADPCM 0.3670 · QOA 0.3664(기대 0.3662). → `tests/unit/presentation/audio/test_sfx_levels.gd`의 디코드 방식이 WAV(어느 압축이든)에 그대로 쓰인다.
- 결론: 합성 효과음은 **WAV로 넣고 기본 가져오기(QOA)**로 둔다 — 원본 대비 약 1/4.7, 디코드·음량 시험 가능. `AudioStreamWAV.save_to_wav`는 PCM만 저장한다(엔진 안내 "Saving IMA_ADPCM and QOA samples is not supported yet") — 도구가 WAV를 쓸 때는 Python `wave`(PCM)로 쓰고 압축은 가져오기에 맡긴다.

### 7.2 계획 ID 추출 · 문서 검사

| 명령 | 결과 |
|---|---|
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/S/planned.json`(기준선 `f589f5a`) | `PLANNED_TESTS RESULT: PASS total=658 r4=pass` |
| 같은 명령(TEST_PLAN 0.7.23 뒤) | R4 CE 241 · MS 164 · UX 11 · TP 248 · ALL 664 모두 ok → `PLANNED_TESTS RESULT: PASS total=664 r4=pass`. 새 6개 = phase 6 · headless · 이름 칸의 `test_…`. Phase별(조건부 제외) P1 118 · P2 9 · P3 299 · P4 216 · P5 9 · P6 9 · P8 1 |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 — `checks=192 passed=192 findings=0` · `R1 ALL PASS`(중간에 한 번 MAJOR 1 — P6 API 블록에 `class_name` 줄이 없어 API-USE가 `evaluate_achievements`를 못 찾음 → 줄 더해 고침) |
| `python3 docs/_shared/review/r2/run_all.py` | 종료 0. 다시 쓴 `docs/_shared/review/r2/out/req_coverage.json`(Queen 소유)은 `git checkout`으로 되돌림 |
| 더한 줄의 경로 검사(`git diff f589f5a..HEAD`의 `+` 줄에서 `/Users/` · `/Volumes/` · `/private/`) | 0건 |

### 7.3 스텁 확인

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import` | 종료 0 · `speech_port.gd.uid` 생김(내보내기 프리셋 `preset.N.options` 오류 줄은 원래 있던 것) |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=655 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=752` |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/S/gd_quick --timeout 900 --add` `tests/unit/application` · `tests/unit/progression` · `tests/unit/domain/progression` · `test_ci_selftest.gd` · `test_text_limits.gd` · `test_puzzle_translation_keys.gd` · `test_world_complete_flow.gd` | 종료 0 · `239 test cases · 0 errors · 0 failures` |

### 7.4 R-5 — 지금 빌드(Core 0.2.2)가 새 선택 필드를 지키는가

- 임시 스크립트(`build/scratch/S/r5/` — git 무시): `tests/fixtures/saves/v1/p4_w1_through_s10.json`에 `progress.worlds.adventure_island.hub_collectibles = ["adventure_island.bell_01", "adventure_island.bell_02"]` · `stats.hub_collectibles_total = 2` · `stats.play_time_sec = 3600`을 더해 `SaveData.from_dict` → `to_dict` → JSON → 다시 `from_dict`.
- 결과: `from_dict ok=true` · 세 값 그대로 나옴 · 두 번째 왕복 같음 · `validate()` 문제 0. → 옛 빌드가 새 키를 지운다는 걱정 없음(DATA_MODEL §12.3 R-5). 견본 파일은 P6-T(8절).

### 7.5 마지막 CI (커밋된 깨끗한 트리)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh --phase 5`(커밋 `18a641d`, `git_dirty` 없음 — G1 pass) | run **`20261213T002948Z-18a641d-eotp`** — 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=2` = **R3**(`not_executed=9 failed=0` — 창 모드 ID ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09, `--windowed` 없이 예상) · **PR1**(`PR:not_run` — 예상). 그 밖 모두 pass: C6 `1665 test cases · 0 errors · 0 failures` · V11 summary 1665 = xml 1665 · R1 `required=654 missing=0` · R4 `planned_total=664` · R5 pass(BUG 파일 0) · CU1 pass · L1 pass |

## 8. 변경 요청 (내 소유가 아닌 곳)

| 받는 이 | 요청 |
|---|---|
| P6-AX | ① `tests/unit/application/ports/test_port_contracts.gd` PORTS에 `speech_port` 4함수 더하기 ② `project.godot`에 `audio/general/text_to_speech = true`(없으면 `DisplayServer.tts_*`가 안 됨) ③ 어댑터는 `core/infrastructure/platform/` 안(R-16) |
| P6-T | `tests/fixtures/saves/v1/p6_optional_fields.json` 견본 — 새 키 셋을 든 v1 저장(7.4절 실측 꼴 그대로 쓰면 됨) · 바람방울 든 시험 전용 표본 모듈(IT-SL-14 — `modules/` 밖) |
| P6-PR | `docs/module-system/schema/**` 내보내기에 `hub.collectibles` · `rewards.json` `hub_collectibles_complete` 넣기 · 스텁 본문 채우기(인수 앞 밑줄 떼기) |
| P6-CS(`ui_manager.gd` 1b 소유) | `learning_guide` · `parent_corner` · `break_reminder` 등록 줄도 같은 단계에 받아 넣기(LG·PC 씬과 같은 커밋) — UI_UX_SPEC §2.1 "P6 새 화면 4" |
| P6-SN | 음악 CC0 파일을 들일 때 대장 서드파티 행(출처 · 라이선스 · 해시) |
| 추출기 소유자 | 새 MT ID를 원하면 `tools/ci/extract_planned_tests.py`에 `MT_P6` 범위(N-S-01) |
| 시험 소유 작업자(선택) | 옛 회귀 시험에 `## @test-id BUG-NNNN` 태그를 더하면 결함 기록부를 파일로 옮길 수 있다(N-S-12) |

## 9. Queen 결정 요청

| # | 무엇 | 제안 |
|---|---|---|
| Q-S-1 | `core.ach_bells_all` 보상 코인 50(N-S-04) | 그대로 |
| Q-S-2 | 고대비 토큰 값(N-S-11) — 사람 눈 확인 없이 P6-AX가 그대로 써도 되나 | 쓰고 UX-H13에서 사람 확인 |
| Q-S-3 | 결함 기록부 = 표 한 파일(N-S-12) | 그대로 · 새 결함부터 파일 |
| Q-S-4 | 결함 심각도 추정 63줄 — Queen 눈으로 한 번 | 특히 '상' 11줄 · '미정' 5줄 |
| Q-S-5 | 새 MT ID 없음(N-S-01) | 그대로 |
| Q-S-6 | `learning_guide` push(N-S-07) | 그대로 |
