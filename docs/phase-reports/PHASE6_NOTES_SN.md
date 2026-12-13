# Phase 6 메모 — P6-SN 단계 1a (소리: 합성 효과음 31 · 음악 6 · AudioManager P6) (작업자 메모, 정본 아님)

> 지시: Queen → P6-SN(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` 1·2·3.3절, `PHASE4_STEP2_BRIEF.md` 2·3절(공통 규칙 — P4 → P6),
> `PHASE6_NOTES_S.md`(특히 7.1 WAV 가져오기), 정본 GAME_DESIGN v0.4.10 §9.9(키 이름 그대로)·§10.2·§10.3, UI_UX_SPEC v0.4.17 §6.14(보드 사건 소리 규칙 ①~④),
> ARCHITECTURE v0.9.17 §5.15(P6 블록 규칙 ①~④), REQ-UI-806, BRIEF D-110, 관련 코드(AudioManager · EditorSfx · ExploreSfx · BoardPresenter · DialogueBox ·
> EndingScreen · CodingEditorScreen · ControlBar · ExecutionController · GameManager · SettingsData · SpeechPort · 소리 시험 3개 · PS-T08).
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `2103862` 위, 작업 트리 깨끗 |
| A. 합성 도구 + 효과음 31 | 완료 | `tools/development/audio/synth_sfx.py`(표준 라이브러리만) → `assets/audio/sfx/boko_synth/*.wav` 31개 · `--check` 바이트 같음(2절) |
| B. 자산 키 · 대장 | 완료 | `asset_keys.json` `core.sfx.*` 31줄 · `THIRD_PARTY.md` 자체 제작 행·파일 목록 |
| C. AudioManager P6 | 완료 | 음악 교차 페이드 · 곡 고르기 · 실행 중 소리 결 · 보드 사건 → 소리 · NPC 옹알이 · 창 떠나면 소리 끄기 · 업적 소리 |
| D. 편집기 · 탐험 소리 호출 | 완료 | `editor_sfx.gd`(제어 바 5종 · 실행 상태 → 소리 결) · `explore_sfx.gd`(월드 발소리 · 구름 퐁 · 바람방울) |
| E. 시험 | 완료 | `tests/unit/presentation/audio/test_audio_p6.gd` 19개 + 관련 시험 — 4절(커밋 `346e8cf` · 곡 `02472b1` · 출력 없음·객체 수 N-SN-16·17) |
| F. 음악 6곡(CC0) | 완료 | 3절 — 6곡 모두 CC0 확인 · 키 6줄 · 대장 7행 · 곡 표 음량 |
| G. 마지막 CI | 대기 | — |
| 귀로 듣는 확인(효과음 31 · 음악 · 필터 값) | **사람 확인 대기** | 통과로 쓰지 않는다(브리프 3.3) |

## 2. 합성 효과음 (GAME_DESIGN §9.9 키 31개)

- 도구: `python3 -I tools/development/audio/synth_sfx.py` — 파이썬 **표준 라이브러리만**(`wave`·`random`·`math`·`hashlib`). 소리마다 고정 시드(1001~1401)·고정 매개변수.
  libm 차이로 바이트가 바뀌지 않게 사인·지수·로그는 도구 안 결정적 급수(`dsin`·`dexp`·`dlog`)로 계산한다(`math.log10`은 보고 출력에만).
- 꼴: 16비트 PCM · 모노 · 44.1 kHz · 반복 없음 · 파일 피크 −4.00 dBFS(정규화) · 앞 무음(파일 −36 dBFS 아래) ≤ 10 ms(실측 최대 3.4 ms) · 꼬리 10 ms 페이드.
  길이 상한 3 s(`level_up`·`achievement`·`unlock_world`는 2 s — §9.9 "≤ 2 s"). 결과 줄 `SYNTH_SFX RESULT: PASS|FAIL`, 종료 0/1/2.
- 결: 어린이용으로 부드럽게 — 사인·삼각·부드러운 파형, 짧은 FM 종소리·마림바, 걸러 낸 잡음(물·구름·컨베이어), 버저·날카로운 고음 없음. `bump`·`fail` 계열은 "콩"·"어—오"처럼 낮고 둥글게.
- 다시 만들기 확인: `--check` = 다시 합성해 저장된 파일과 바이트 비교(쓰지 않음).

| 파일(`assets/audio/sfx/boko_synth/`) | 길이 s | 바이트 | SHA-256 |
|---|---|---|---|
| `run_start.wav` | 0.500 | 44,128 | `0f423a07…` |
| `step.wav` | 0.105 | 9,304 | `755a5948…` |
| `stop.wav` | 0.260 | 22,976 | `26ef4b0b…` |
| `reset.wav` | 0.320 | 28,268 | `c6467f89…` |
| `foot_metal.wav` | 0.160 | 14,156 | `883da69a…` |
| `foot_moss.wav` | 0.170 | 15,038 | `6b37ba5c…` |
| `foot_panel.wav` | 0.140 | 12,392 | `484340d1…` |
| `turn.wav` | 0.260 | 22,976 | `3f5991db…` |
| `bump.wav` | 0.320 | 28,268 | `e1fba07f…` |
| `fall.wav` | 0.780 | 68,840 | `5afef4f2…` |
| `cloud_puff.wav` | 0.300 | 26,504 | `143f9c6a…` |
| `splash.wav` | 0.600 | 52,964 | `6413f9ae…` |
| `pickup_gem.wav` | 0.900 | 79,424 | `503ed77c…` |
| `coin.wav` | 0.430 | 37,970 | `f25468b1…` |
| `pickup_item.wav` | 0.270 | 23,858 | `cfcd8fed…` |
| `switch.wav` | 0.160 | 14,156 | `aaa9eebc…` |
| `bridge_extend.wav` | 0.428 | 37,812 | `43184cef…` |
| `door_open.wav` | 0.700 | 61,784 | `974b2571…` |
| `door_locked.wav` | 0.300 | 26,504 | `a62126c1…` |
| `device_on.wav` | 0.680 | 60,020 | `8e2c4334…` |
| `conveyor.wav` | 0.450 | 39,734 | `3dfa0339…` |
| `deliver.wav` | 0.570 | 50,318 | `265f8e42…` |
| `nothing.wav` | 0.360 | 31,796 | `4df9463f…` |
| `goal.wav` | 0.935 | 82,474 | `f4d14a82…` |
| `level_up.wav` | 1.429 | 126,122 | `59dae40a…` |
| `achievement.wav` | 1.209 | 106,702 | `4554a807…` |
| `unlock_world.wav` | 1.659 | 146,352 | `07d4f4c1…` |
| `equip.wav` | 0.880 | 77,660 | `841231cc…` |
| `hint_open.wav` | 0.599 | 52,908 | `b7a4b3b0…` |
| `wind_bell.wav` | 1.010 | 89,118 | `e2f294d8…` |
| `npc_voice.wav` | 0.466 | 41,154 | `4eea534f…` |

- 합계 약 1.5 MB(WAV 원본 — 게임 빌드는 가져오기 QOA). 전체 해시는 도구 출력 `SFX <name> … sha256=` 줄. `.wav.import` 31개 = 기본 가져오기(`compress/mode=2` QOA · `loop_mode=0`).

## 3. 음악 (GAME_DESIGN §9.9 · §10.3 — CC0 OGG 6곡)

- 출처: 모두 OpenGameArt.org. **각 곡 페이지의 "License(s)" 칸을 내가 직접 받아 읽어 CC0를 확인**했다(후보 찾기는 보조 에이전트, 확인·내려받기는 직접).
  내려받은 파일은 `build/scratch/SN/dl/d<n>/`(파일마다 새 빈 폴더)에 두고, zip은 표준 라이브러리 `zipfile`로 이름이 정확히 같은 항목 하나만 꺼냈다(`python3 -I`).
  요청에는 이 프로젝트·사용자에 관한 것을 싣지 않았다(일반 브라우저 User-Agent, 쿼리 없음).
- 원본 그대로(다시 인코딩·자르기 없음 — 인코더를 쓰지 않음), 이름만 바꿈. 가져오기 `loop=true`(6개 `.ogg.import`). 라이선스 문서 `assets/audio/music/License.txt` =
  곡마다 페이지·파일 주소·라이선스 문구 인용 + CC0 1.0 법률 원문(creativecommons.org에서 받음). 대장 행 7개(곡 6 + 문서).

| 키 | 곡 · 지은이 | 바이트 | 길이 s | 원본 RMS / 피크 dBFS | 곡 표 음량 | 비고 |
|---|---|---|---|---|---|---|
| `core.music.title` | Cozy Puzzle Title · MintoDog | 2,087,338 | 60.6 | −13.6 / −1.0 | −4.5 dB | 페이지 "loopable" · 시작/끝 0.5 s RMS −15.0/−14.5(이음매 고름) |
| `core.music.island` | Feel Good Island Loop · Brandon Morris(HaelDB), 반복 편집 AntumDeluge | 356,652 | 51.7 | −15.3 / −2.9 | −2.5 dB | OGA-BY 3.0 · CC0 두 라이선스 → CC0. "made to loop" · 마림바·피아노 |
| `core.music.factory` | A Clockwork · skrjablin | 933,435 | 65.1 | −19.2 / −0.1 | 0 dB | "Loopable. Released as public domain." · 전자음 |
| `core.music.forest` | Forest Whisper Theme · Cleyton Kauffman | 2,001,071 | 82.3 | −31.6 / −15.8 | +12 dB | "Loops seamlessly: Yes" · 플루트·현·종 — 태그에 "melancholic"도 있어 분위기 귀 확인 필요 |
| `core.music.space` | Sci-fi Puzzle Stage Select · MintoDog | 2,222,175 | 64.0 | −13.5 / −0.9 | −4.5 dB | "loopable" · 신스 |
| `core.music.ending` | 8bit Action Ending · MintoDog | 1,667,002 | 60.0 | −12.8 / −1.3 | −5.0 dB | 태그 hopeful · peaceful — 8비트 음색(나머지와 결이 다름) |

- 크기: 6곡 합 9.27 MB. 목표 곡 하나 ≤ 2 MB(2,000,000 B)를 넘는 곡 3개(title 2.09 · forest 2.00 · space 2.22) — 다시 인코딩하지 않으려고(인코더 없이 원본 그대로) 받아들임,
  시험 한도는 2.5 MB(N-SN-12). 메모리는 스트림 재생이라 곡 파일 크기 + 디코더(한 번에 2곡 — 교차 페이드).
- RMS·피크·시작/끝 RMS는 Godot 헤드리스 디코드(`AudioStreamOggVorbis.load_from_file` → `mix_audio`)로 잰 값(작업 메모용 스크립트 `build/scratch/SN/tools/measure_ogg.gd`, 저장소에 넣지 않음).
  이음매 판정은 시작·끝 0.5 s RMS가 비슷한지만 본 것 — **실제로 이음매 없이 도는지·분위기는 사람 귀 확인 대기**.
- 고르지 않은 후보와 이유: Bright Eyes(끝이 잦아듦 −25 dB — 반복 이음매) · Magic Puzzle Title(2.84 MB) · Krakatoa(타악 위주 — 전투곡으로 쓰인 곡) ·
  Yellow Flowers and Tall Mossy Trees(작고 끝이 사라짐) · Out in Space Menu(피크 −25 dB로 아주 작고 36 s) · Space Echo(피크 +2.9 dBFS — 원본이 넘침) ·
  A start to space(테크노) · Observing The Star(앞뒤 무음 — 반복 불가) · Fuzzy, Was He?(끝 0.5 s −65 dB) · Hero's Reprise(다른 노래 후렴에서 왔다는 설명 — 2차 저작 의심, 제외) ·
  return home·Racing Game Ending(3.3·3.9 MB). FreePD는 닫힘, Kenney는 배경 음악 없음.
- 정본과 다른 곳: 엔딩 = "W1~W4 주제 메들리"(§10.3)는 CC0로 구할 수 없어 희망찬 엔딩 곡 하나로(N-SN-15). 악기·템포(§10.3 표)는 "추정"이라 가까운 곡을 고름 — 귀 확인 대기.

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `python3 -I tools/development/audio/synth_sfx.py` | `SYNTH_SFX RESULT: PASS count=31 mismatched=0 violations=0` |
| `python3 -I tools/development/audio/synth_sfx.py --check` | `SYNTH_SFX RESULT: PASS count=31 mismatched=0 violations=0`(두 번 — 생성 직후 · 커밋 전) |
| `tools/ci/g --headless --path . --import` | 종료 0 · `.wav.import` 31개(QOA) · 새 `.gd.uid` · 이미 있던 `preset.N.options` ERROR 줄만 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=655 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=753` |
| `tools/ci/run_tests.sh --add tests/unit/presentation/audio` (+ 관련 10개: `test_core_sfx_keys` · `test_project_settings`(PS-T08) · `test_hub_assembly` · `test_explore_hub_shell` · `test_coach_tutorial` · `test_shell_pause` · `test_settings_screen` · `test_core_info_asset_keys` · `test_cloud_puff` · `test_hub_props`) | 종료 0 · 시험 82개 실패 0 |
| `tools/ci/run_ci.sh --phase 6` 첫 회(`02472b1`, run `20261213T014339Z-02472b1-zas8`) | `CI_VERDICT RESULT: FAIL` · `required_tests.json` failed=0 · 1683 시험 · **V2·V5 실패 4개**(CR-I1-1 객체 수, 벤치 하위 프로세스 종료 경고 3개) → N-SN-16·17로 고침 |
| 고친 뒤 `run_tests.sh --add tests/unit/presentation/audio --add tests/integration/ui/test_fp_reward_flow.gd --add tests/performance/test_bench_runner_smoke.gd` | 종료 0 · 실패 0 · `CR_I1_1 objects A=3268 B=3268` · 벤치 7개 통과 |
| 고친 뒤 audio + 관련 7개(`test_core_sfx_keys` · `test_project_settings` · `test_hub_assembly` · `test_explore_hub_shell` · `test_coach_tutorial` · `test_shell_pause` · `test_settings_screen`) | 종료 0 · 실패 0 |
| R1 `run_all.py` · R2 `run_all.py`(출력 되돌림) · `extract_planned_tests.py` | `R1 ALL PASS` · 종료 0 · `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |

## 5. 내가 정한 것 · 정본과 다른 곳 (N-SN)

- **N-SN-01 효과음 음량 표**: 합성 31개 파일 피크 −4 dBFS → `SFX_TABLE` 0 dB = 기본 음량(Master·Sfx 0.8) 출력 ≈ −7.9 dBFS(정본 ≤ −6). 자주 나는 소리(`step` −2 · 발소리 3종 −3)와
  오래 이어지는 소리(`conveyor` −3 · `fall`·`device_on`·`coin`·`turn`·`npc_voice` −1)는 조금 낮춤. `test_sfx_levels`가 QOA 풀어 다시 잰다(통과). 귀 확인 대기.
- **N-SN-02 보드 사건 소리 시각**: 보드 표현기의 `command_started(events, generation, command_seq)`를 받으면 `BoardPresenter.plan(events)`의 사건 첫 단계 시작 시각 ÷ 표현 속도에
  소리를 낸다(0초 = 바로). 단계가 없는 사건(`goal_progress` 등)은 앞 사건 단계가 끝나는 때. 늦은 소리는 AudioManager 대기열(`_process`가 당김, 트리 일시정지면 멈춤 — N-SN-17)로 — 그 사이 표현이 취소되면
  내지 않는다: 멈춤·처음 자리로·표현 시간 초과는 모두 "세대 +1 · cancel · sync_to"(ExecutionController §6.3)라 새 세대이거나 표현기 `sync_calls`(시험·진단 공개 값)가
  늘었으면 버린다. 명령이 제 시간에 끝난 경우(마지막 박자의 `goal`)는 낸다. 실행 **일시정지**(컨트롤러 PAUSED — 트리 정지 아님) 중에는 이미 예약된 소리가 그대로 날 수 있다(한 명령 안 최대 약 1 s).
- **N-SN-03 목표 소리**: `goal` = 그 목표의 `satisfied`가 거짓 → 참으로 바뀔 때만. 기록은 실행 세대(`generation`)마다 새로.
- **N-SN-04 빈손 상호작용**: UI_UX_SPEC 표 그대로 `reason: needs_key`만 `door_locked`, `needs_switch`(스위치로 여는 문)는 "그 밖" → `nothing`. Queen 결정 요청 Q-SN-1.
- **N-SN-05 연결 길**: 화면 파일을 고치지 않고 AudioManager가 `SceneTree.node_added`로 `BoardPresenter.command_started` · `DialogueBox.line_started`(→ `get_npc_id()` 음높이) ·
  `EndingScreen`(들어오면 엔딩 곡, 나가면 되돌림)을 잇는다(버튼 tap과 같은 길 — "화면은 AudioManager를 모른다").
- **N-SN-06 곡 고르기**: `music_for(흐름, 월드 theme.music, 끝 화면)` — MAIN_MENU·WORLD_MAP = `core.music.title` · HUB·PUZZLE·RESULT = 그 월드 `theme.music`(빈 값 = 멈춤, N-S-09) ·
  BOOT = 멈춤 · 끝 화면 = `core.music.ending`. `route_requested`에서 미리(전환 구름 동안) 교차 페이드 1.0 s, `state_changed`에서 다시 맞춤(같은 곡이면 그대로).
  모듈 상대 참조(`theme.music`이 모듈 안 파일)는 그 월드 범위(`world_scope`)로, `core.music.*`는 core 범위로 읽는다.
- **N-SN-07 실행 중 소리 결(N-S-14)**: 편집 중 = Music 버스 `AudioEffectLowPassFilter` 3,000 Hz + 음악 −3 dB, 실행 중 = 풀림(20,000 Hz 뒤 효과 끔) + 0 dB, 0.5 s(차단 주파수는 로그 보간).
  −3 dB는 **음악 플레이어 음량**에 더한다(버스 음량 = 설정 값과 다투지 않게). 퍼즐 밖 흐름은 필터 없음. 버스 효과는 코드로 하나만 더한다(버스 배치 파일 없음).
- **N-SN-08 편집기 실행 상태**: `EditorSfx`가 부모(퍼즐 화면)의 `get_controller()`를 프레임마다 확인해 바뀌면 `state_changed`를 다시 잇는다(화면이 호스트의 퍼즐 무대를 받을 때마다
  컨트롤러가 바뀐다 — 화면 파일은 ED 소유라 고치지 않음). RUNNING·STEPPING·PAUSED·WAITING_PRESENTATION·ENDING = 실행 중. 제어 바는 부모의 `control_bar`를 이름으로 찾는다.
- **N-SN-09 제어 바 소리**: `run_pressed`(실행·이어서·다시) → `run_start` · `step_pressed` → `step` · `stop_pressed(stop)` → `stop`(결과 연출 건너뛰기 `skip`은 소리 없음) ·
  `reset_pressed` → `reset` · `hint_pressed` → `hint_open`.
- **N-SN-10 NPC 음높이**: FNV-1a 32비트(UTF-8 바이트) → 0.85~1.25배(엔진 `hash()`에 기대지 않음). 보드 `npc_spoke`는 지금 스테이지 원본 `entities[].params.npc_id`(없으면 엔티티 id).
- **N-SN-11 창 떠나면 소리 끄기**: AudioManager가 `NOTIFICATION_APPLICATION_FOCUS_OUT/IN`을 직접 받는다(OS·DisplayServer 호출 없음 — R-16). 설정 `audio.mute_when_unfocused` 참이면
  Master 음소거 + `services.speech.stop()`(SP-5, 포트가 있을 때). 창 밖 음소거 중에는 설정이 다시 걸려도 Master가 풀리지 않는다.
- **N-SN-12 음악 크기**: PERFORMANCE_PLAN에 소리 예산이 없어 곡 하나 ≤ 2 MB를 목표로 둠. 원본을 다시 인코딩하지 않아 3곡이 조금 넘음(3절) → 시험 한도는 2.5 MB
  (`test_music_keys_are_looping_ogg_within_budget`). 예산 행은 PERFORMANCE_PLAN 소유자가 정할 일(Q-SN-2).
- **N-SN-13 업적 소리**: `events.achievement_unlocked` → `core.sfx.achievement`(AudioManager가 직접 — 토스트를 띄우는 쪽은 소리를 따로 내지 않는다, 변경 요청 CR-SN-1).
- **N-SN-14 탐험 발소리**: `ExploreSfx`의 `foot_key` = AudioManager의 `current_foot_key`(지금 월드 `theme.tile_style`) — 상수 `FOOT`은 기본(AudioManager 없음)으로 남김.
  `CLOUD_POP` = `core.sfx.cloud_puff`(옛 임시 `core.sfx.land`).
- **N-SN-15 곡 음량 표·엔딩 곡**: CC0 원본끼리 크기가 많이 달라(RMS −12.8 ~ −31.6 dBFS) AudioManager `MUSIC_TABLE`로 곡마다 재생 음량을 줘 RMS ≈ −18 dBFS에 맞춤
  (플레이어 피크 ≤ −3 dBFS 한도 — factory는 0 dB, forest는 +12 dB). 엔딩은 메들리 대신 한 곡(3절).
- **N-SN-16 출력 없는 드라이버 = 재생 안 함**: 마지막 CI 첫 회(`20261213T014339Z-02472b1-zas8`)에서 벤치 하위 프로세스 시험 3개(`test_bench_runner_smoke.gd` —
  BENCH-01·05·08·09)가 "ObjectDB instances were leaked at exit / resources still in use at exit"(ERROR 줄)로 실패. 원인 실측(작업 메모 스크립트, 장면 실행):
  **소리가 재생 중이거나 멈춘 지 ~50 ms 안에 프로세스가 끝나면 엔진이 그 재생 객체를 풀지 못한다**(장면 실행 4/4 재현 · 멈추고 50·100 ms 뒤 종료 0/3 —
  `--script` 실행에서는 섞기가 돌지 않아 재현 안 됨). 음악은 늘 재생 중이라 매번 걸림. AudioManager 안에서는 "곧 종료"를 알 수 없다 →
  오디오 드라이버가 Dummy(헤드리스 CI·벤치·출력 장치 없는 PC — 어차피 들리지 않음)면 플레이어에 스트림·음량만 걸고 `play()`를 하지 않는다(디코딩 CPU도 아낌).
  기록·곡 고르기·페이드·소리 결 상태는 그대로. 소리 시험은 `set_output_enabled_for_test(true)`로 실제 재생 길을 본다. 실제 드라이버(창 실행)에서 종료 직전
  소리가 나고 있으면 같은 경고가 남을 수 있다 → 변경 요청 CR-SN-4.
- **N-SN-17 객체 수 안정**: 같은 CI에서 `test_fp_reward_flow.gd` CR-I1-1("화면을 떠난 뒤 1.6 s 동안 object_count 그대로")이 실패(−6: 음악 교차 페이드·소리 결 Tween,
  고친 뒤 −1: 떠나기 직전 낸 `goal` 효과음 재생 객체가 끝나며 풀림). → 페이드·소리 결 전환·보드 소리 시각을 `_process`로 진행(Tween·SceneTreeTimer 없음),
  플레이어마다 마지막 재생 객체를 그 자리를 다시 쓸 때까지 쥔다(효과음 8 + 음악 2 — 바뀌는 때가 다음 재생 = 새 객체가 생기는 때로 모임). 재측정 A=B.

## 6. 변경 요청 (내 소유가 아닌 곳)

- **CR-SN-1 (CS · 보상·월드맵·꾸미기 화면 — 1b)**: 화면 짝이 있는 소리는 그 화면이 낸다 — 레벨 업 줄 `core.sfx.level_up` · 새 섬 카드 `core.sfx.unlock_world` ·
  꾸미기 입기 미리보기 `core.sfx.equip` · 보상 코인 세기 `core.sfx.coin`. 업적 토스트는 AudioManager가 `events.achievement_unlocked`로 이미 내므로 **다시 내지 않는다**.
  화면이 AudioManager를 모르면 셸(app)이 잇거나 `ui_manager` 신호로(AudioManager에 같은 꼴의 `play_sfx(ref)` 공개).
- **CR-SN-2 (EX — 1b)**: 바람방울 줍기 판정에서 `ExploreSfx.play_wind_bell()`를 부른다(허브 반짝과 함께).
- **CR-SN-3 (C — 콘텐츠 가지)**: SN 병합 뒤 모듈 `world.json` `theme.music`에 `core.music.island`·`factory`·`forest`·`space`(6곡 모두 들어옴 — 3절). null이면 음악 멈춤(N-S-09).
- **CR-SN-4 (앱 종료 길 T16 `presentation/app/app.gd` 소유자 · 벤치 종료 `tests/performance/bench/` 소유자)**: 실제 오디오 드라이버에서 끝낼 때 소리를 먼저 멈추고
  ≥ 100 ms(몇 프레임) 뒤 `quit()` — 재생 중에 끝나면 엔진이 재생 객체를 풀지 못해 종료 경고가 남는다(N-SN-16). AudioManager에 "모두 멈춤"이 필요하면
  `stop_music(0.0)` + 공개 함수 하나를 더 낼 수 있다(요청 주면 SN이).
- `project.godot` 변경 필요 없음(버스·필터 모두 코드).

## 7. Queen 결정 요청

- **Q-SN-1**: `interacted_nothing` `reason: needs_switch`(스위치로 여는 잠긴 문)도 `door_locked`로 낼까? 지금은 UI_UX_SPEC §6.14 글자 그대로 `nothing`(N-SN-04).
- **Q-SN-2**: PERFORMANCE_PLAN에 소리 예산(곡 하나 크기·음악 합계)을 둘까? 지금은 P6-SN이 정한 목표 2 MB · 시험 한도 2.5 MB(N-SN-12).
