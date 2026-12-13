# Phase 6 반박 검토 — R-α · R-β (단계 5, 기준 커밋 `718d098`)

> 검토자 결과 원문을 Queen이 옮겼다(읽기 전용 검토 · 2026-12-14 — R1 꼴 검사 때문에 코드처럼 보이는 낱말 몇 개만 풀어 씀). 처리 = BRIEF D-119 · 결함 BUG-0075~0087 · 수정 = `PHASE6_STEP6_BRIEF.md`.

---

# Phase 6 단계 5 반박 검토 — R-α

| 항목 | 내용 |
|---|---|
| 검토자 | R-α (읽기 전용 — 저장소 편집·커밋·푸시 없음. 변이 실험은 내 worktree에서만 하고 되돌림) |
| 기준 커밋 | `718d098` (`git merge-base --is-ancestor 718d098 HEAD` 실패 → `git checkout --detach 718d098`) |
| 옛 Core | 태그 `core-v0.2.2` (`d20efe9`) — `build/scratch/ra/old` worktree (끝에 지움) |
| 실행 | Godot 4.7.2 headless만 · 격리 HOME `build/scratch/ra/home`(옛 Core는 `build/scratch/ra/home_old`) · `--import` 전 `pre_import_check.py` PASS · 창 실행 없음 |
| 범위 | `PHASE6_STEP5_BRIEF.md` R-α 1~6 |
| 이미 아는 결함 | BUG-0064 · BUG-0070~0074는 다시 보고하지 않음(넓은 경우만 차이를 적음) |

## 0. 요약 표

| ID | 심각도 | 한 줄 |
|---|---|---|
| RA-01 | important | 바람방울 월드 보너스(30)가 "월드마다 한 번"이 아니다 — 모듈 판이 바람방울을 더하면 **두 번** 받고, 안 주운 것을 빼면 **영영 못** 받는다(기록 없이 "지금 목록을 다 주웠나"로만 판정) — 실측 |
| RA-02 | important | 업적 시험이 제품 동작 변화를 가린다 — 변이(스테이지 성공 평가에서 `count ≥ 2` 업적을 건너뜀 = "10스테이지" 같은 배지가 보상 화면에서 사라지고 다음 실행 토스트로 밀림)에 업적 관련 시험 7파일 44개 통과 · SCN-06은 게임 끝 두 업적(count 44)만 잡고, 그 둘을 뺀 변이 M2(다섯 업적 이동)에는 **SCN-06도 통과**(RW-T19는 count 1만 봄 · `outside` 합 · "배지 또는 토스트") — 실측 |
| RA-03 | important (unverified — 실기기) | 읽어 주기가 글을 그대로 `DisplayServer.tts_speak`에 넘긴다. 설치된 Godot 4.7.2 문서: "Windows·Linux에서 utterance text는 SSML — 엔진이 SSML을 못 하면 XML 마크업을 지우고 불러라". 실제 출시 글에 `&`(en 미션 제목 "Island Tour & Treasure Quest" — 미션 패널 🔊) · `<`(ko 블록 이름 "작다(<)" — 배움 노트 🔊)가 있고, 모듈 글의 `<…>`·제어 문자를 검증기가 막지 않는다 |
| RA-04 | nit | 장부 `assets/THIRD_PARTY.md`가 음악·Kenney `License.txt`를 "게임 빌드에 포함"이라 쓰지만 내보낸 PCK에 `.txt`가 0개(내 `--export-pack linux` 실측 — 1,387 파일). CC0라 의무는 없음 — 문서 거짓 |
| RA-05 | pre_existing | OFL 글꼴(Jua · Pretendard): 장부 13행 "설정 ℹ 정보 탭이 이 글을 보인다"가 거짓(한 줄 안내뿐) · 라이선스 글도 PCK에 없음 → OFL 제2조(사본마다 저작권 고지 + 라이선스)를 지금 빌드는 못 지킴. Phase 8 포장(ADR-0027 `THIRD_PARTY.txt`) 전까지 열린 일 |
| RA-06 | nit / pre_existing | P6 새 선택 키 하나가 틀려도 저장 **전체**가 `save_invalid` → 백업이 없으면 `created_after_corrupt`(화면상 진행 0). 또 `add_play_time`에 상한이 없어 `play_time_sec`이 2^31−1을 넘으면 그 뒤 **모든 쓰기가 실패**(사기·줍기 `save_write_failed`, `save_now` = 30) — 현실 도달은 68년이라 nit |
| RA-07 | nit | `record_run_started`에서 풀린 업적은 `mark_dirty`(30 s 디바운스)만 → 그 30 s 안 강제 종료면 토스트는 이미 보였고 기록은 사라져, 다시 켜고 실행하면 **같은 "새 배지!"가 또 뜬다**(지갑은 한 번). IT-SL-08 kill 지점 밖 — 코드 추론, kill 실측 없음 |
| RA-08 | nit | Core "모두" 업적(`core.ach_bells_all` 32 · `three_stars_all` 44 · `gems_all` 44)이 **어느 모듈 기록이든** 센다 — 제3자 모듈 바람방울·스테이지로 출시 월드를 다 안 해도 받는다. 망가진 `hub_collectibles_total`(999)도 불러오기 평가에서 바로 업적 |
| RA-09 | nit / pre_existing | 장부 덮개 구멍·낡은 줄: `modules/*/assets/ui/*.png` 16개가 장부에 없고 PS-T08이 `addons/`·`assets/`만 봄 · 62~63행 "P6-AR 예정" 낡음(40 SVG는 이미 들어옴) |

---

## RA-01 (important) 바람방울 월드 보너스가 "월드마다 한 번"이 아님

**규칙**: DATA_MODEL §8.2.2(`docs/architecture/DATA_MODEL.md:1233`) "그 월드 `collectibles`를 모두 주우면 … `hub_collectibles_complete.coins`를 **월드마다 한 번** 더한다" · §11.1 규칙 12(`:1673`) "(월드마다 1회)" · §11 `rewards.json` 설명(`:1628`) "월드마다 1회".

**코드**: `core/application/progression/progression_service.gd:487-491` — 줍는 순간 `done = _all_collectibles_picked(world_id, picked)`이면 보너스. `_all_collectibles_picked`(`:726-733`)는 **지금 등록된 모듈 판의 목록**을 다 주웠는지만 본다. "보너스를 이미 줬다"는 기록이 저장 어디에도 없다(`worlds[id]`에는 `hub_collectibles` 목록뿐 — DATA_MODEL `:1848`).

**재현** (`build/scratch/ra/t/bell_bonus.gd` — 시험 고정물 `tests/fixtures/modules/manifest_cases/sky_garden_min`의 world.json을 메모리에서 고쳐 바람방울을 넣음, 실제 저장 파일·실제 ProgressionService):
1. 판 1.0 — 바람방울 2개(각 5코인). 둘 다 주움 → 둘째 줍기 값 `bonus_coins 30`, 지갑 40.
2. 판 1.1 — 같은 저장에 바람방울 3번째를 더한 모듈을 다시 등록 → 3번째 줍기 값 `bonus_coins 30` **다시**, 지갑 75. → **보너스 두 번**.
3. 다른 저장: 판 1.0에서 1개만 주움 → 안 주운 1개를 뺀 판을 등록 → 불러오기 평가 `[]` · 주운 것 다시 줍기 = `{coins 0, bonus_coins 0, world_done false}` → 남은 목록은 **이미 다 주웠는데 보너스 0, 앞으로도 0**.
4. (코드 추론, 실측 없음) 런타임에 마커가 없어 "그 바람방울만 빼고 월드를 여는" 경우(MODULE_SYSTEM `docs/module-system/MODULE_SYSTEM.md:348,498`)에도 판정은 모듈 전체 목록이라 그 월드 보너스와 `core.ach_bells_all`이 닿지 않는다.

**피해**: 낮음(코인 30, 아이에게 손해 없음/보너스 누락). 다만 계약 문장 "한 번"과 다르고, 출시 뒤 모듈 PATCH로 바람방울을 손보면 바로 생긴다. 바람방울을 더하거나 빼는 것을 막는 모듈 호환 규칙은 찾지 못했다.

**고침 제안**: 선택 필드 `progress.worlds[id].hub_collectibles_bonus`(bool, 없으면 false — M-1 그대로)를 두고 ① 보너스는 그 값이 false일 때만 주고 true로 ② `evaluate_achievements_after_load` 옆에서 "지금 목록을 다 주웠는데 false"면 그때 준다(목록이 줄어든 경우). 시험: 판 올림으로 1개 더함 → 보너스 0 · 1개 뺌 → 불러온 뒤 1번.

---

## RA-02 (important) 업적 시험이 "보상 화면 배지 → 다음 실행 토스트" 이동을 못 잡는다 (RW-T19 · 플레이스루 `outside`)

**변이 M1** (`core/domain/progression/reward_calculator.gd` 규칙 6 루프, `:96-99` 바로 뒤에 두 줄 — 시험 뒤 되돌림):
```gdscript
		if Ids.to_json_int(a.condition.get("count", 1), 1) >= 2:   # RA-MUTATION M1
			continue
```
= 스테이지 성공 평가(`RewardGrant.achievements`)가 `count ≥ 2` 업적(10스테이지 · 별 n개 · 보석 n개 · 끈기 등)을 주지 않는다. 그 업적은 다음 `record_run_started`(토스트)나 다음 불러오기에서야 풀린다 — 아이가 보는 동작이 바뀐다(보상 화면 배지 카드 없음, 코인이 한 실행 늦게 들어옴).

**결과**:
```
tools/ci/run_tests.sh --report-dir res://build/scratch/ra/gd_m1 --add tests/unit/progression/test_reward_calculator.gd
  --add tests/integration/progression/test_core_achievements.gd (RW-T19) --add tests/scenario/test_w1_playthrough.gd
  --add tests/integration/save/test_seven_items_persist.gd (IT-SL-07) --add tests/integration/ui/test_achievement_toast_queue.gd
  --add tests/integration/app/test_p6_i0_wiring.gd --add tests/integration/stage/test_stage_mission_flow.gd
→ Overall Summary: 44 test cases | 0 errors | 0 failures   (rc=0)
```
추적 print(`evaluate_achievements`가 새 업적을 낼 때 trigger·id — 실험용 한 줄)로 본 M1 아래 W1 플레이스루: `core.ach_stages_10`·`core.ach_no_hint_10`이 trigger `run_started`(= 다음 실행 토스트)로 옮겨 갔는데 `test_w1_full_autoplay` **PASSED**.

**SCN-06** (`tests/scenario/test_full_game_playthrough.gd`):
- M1 아래: **FAILED(3)** — 하지만 잡은 것은 **게임 끝 경계**뿐이다. 마지막 스테이지에서 문턱을 넘는 `core.ach_three_stars_all`·`core.ach_gems_all`(count 44)은 뒤에 실행이 없어 저장에 없다가 재조립 불러오기(trigger `load`)에서야 풀림 → "saved ≠ expected by the catalog"(`:116`) · "rewards not restored"·"whole document differs after reassembly"(`:138`·`:140`). 중간 업적(10스테이지 · 끈기 10 · 보석 10 · 30스테이지 · 별 60 · ★3 20)이 토스트로 옮긴 것은 실패 이유가 아니었다.
- **변이 M2** = M1 + "count < 40만"(게임 끝 두 업적은 그대로 둠): SCN-06 **PASSED** (`Overall Summary: 1 test cases | 0 errors | 0 failures`). 추적: `run_started` → `core.ach_stages_10`+`core.ach_no_hint_10` · `core.ach_gems_10` · `core.ach_stages_30` · `core.ach_three_stars_20` = **다섯 업적이 보상 화면 배지에서 다음 실행 토스트로 옮겨 갔는데 SCN-06 녹색**(결과 줄 `achievements=21 (badges 15 · toasts 6)` — 변이 없는 값과 비교하는 검사가 없음).

**왜 못 잡나**:
- `tests/scenario/test_w1_playthrough.gd` · `test_w2_w4_playthrough.gd`(P6-PR이 고침)와 SCN-06 `_check_wallet`(`test_full_game_playthrough.gd:398-412`)은 "저장에 있는데 스테이지 grant에 없는 업적"의 코인을 **아무 업적이나** `outside`로 더해 지갑 기대값에 넣는다 — 어느 길로 풀렸는지 묻지 않는다.
- SCN-06 `_check_achievements`(`:425-444`)는 "배지 카드 **또는** 토스트 중 하나"면 통과 — 배지가 토스트로 옮겨도 통과.
- RW-T19(`tests/integration/progression/test_core_achievements.gd`)는 `FIRST_CLEAR`(count 1)가 grant에 있음 · `FIRST_RUN`이 없음만 본다. `test_reward_calculator.gd:297-319`는 count 1(충족)과 count 10(미충족)뿐 — "문턱을 넘는 그 성공에서 count-N 업적이 grant에 들어간다"를 고정하는 시험이 없다.
- `test_execution_safety.gd` · `test_quit_during_ending.gd`의 첫 실행 코인은 "있으면 더함"(조건부 기대).

**고침 제안**: ① 플레이스루 `outside` 집합을 **정확히** 고정(지금 설계라면 `{core.ach_first_run}` — run_started 길) ② RW에 "s10 성공 grant ∋ `core.ach_stages_10`" · "별 문턱을 넘는 성공 grant ∋ 별 업적" 한 줄씩 ③ SCN-06에서 "스테이지 성공 때 조건이 처음 참이 된 업적 = 배지 카드"로(토스트 허용은 run_started·load·collectible 길만).

---

## RA-03 (important, unverified — 창/실기기 확인 필요) 읽어 주기에 마크업이 그대로 들어간다

**코드**: `core/infrastructure/platform/godot_speech_adapter.gd:31-39` — `speak(text, …)`는 빈 글만 거르고 `DisplayServer.tts_speak(text, voices[0], vol, 1.0, 1.0, 0, true)`. 글 = 화면 라벨 글(`presentation/ui/widgets/speak_button.gd:121`): 미션 패널 = 미션 제목 + 브리핑(`presentation/hud/mission_panel.gd:211-222`) · 힌트 카드(`presentation/hud/hint_card.gd:102,144`) · 실패 패널 · 배움 노트 블록 상세 = 이름 + 설명(`presentation/menus/learning_guide/learning_guide_screen.gd:387,421`).

**엔진 문서(설치된 4.7.2 바이너리 안 문서 데이터에서 꺼냄 — 네트워크 없음)**:
```
[b]Note:[/b] On Windows and Linux (X11/Wayland), utterance [param text] can use SSML markup. SSML support is engine and voice
dependent. If the engine does not support SSML, you should strip out all XML markup before calling [method tts_speak].
```

**출시 글에 이미 있는 XML 특수 문자** (python으로 `localization/*/*.json`·`modules/*/locales/*.json` 훑음):
- `&`: `adventure_island.mission.m05.title` en "Island Tour & Treasure Quest"(미션 패널 🔊가 읽음) · `mystery_forest.stage.s04.title` en "Pori & Sori's Fork" · `core.editor.category.condition`/`logic` en "Check & choose" · "And & or"
- `<`: `core.block.compare_less.name` ko "작다(<)"(배움 노트 블록 상세 🔊가 읽음) · `core.debug.compare.less`
- `>`: `space_adventure.stage.s09.hint.2/3` ko·en("크기 > 4 …" — 힌트 카드 🔊)

**모듈 쪽**: `core/application/localization/json_catalog_loader.gd` `check_messages`는 키·빈 값·길이(`LOC_MESSAGE_TOO_LONG`)·URL(`LOC_URL_IN_TEXT`)만 본다 — `<`·`>`·제어 문자 검사 없음. 그래서 외부 모듈 글에 `<silence msec="…"/>`·`<volume level="100">`·`<rate …>` 같은 태그를 넣으면(엔진이 해석한다면) 읽기 소리 크기·빠르기를 설정과 다르게 하거나 오래 멈추게 할 수 있다(D-008 "모듈 글 = 데이터" 취지에 어긋남).

**확인 못 한 것**: Windows SAPI·Linux speech-dispatcher가 실제로 이 글을 XML로 해석하는지, `&`·`<`에서 읽기가 실패/잘못 읽히는지 — 실기기가 필요하다(macOS는 문서상 해당 없음).

**고침 제안**: 어댑터 한 곳에서 ① `&`→`&amp;`, `<`→`&lt;`, `>`→`&gt;`(또는 태그 제거) ② 제어 문자(U+0000–U+001F, U+007F, 양방향 제어 U+202A–U+202E·U+2066–U+2069) 제거 ③ 길이 상한. 검증기에 새 검증 코드(이름 제안 "문장 안 표시 꼴")(외부 = 오류, builtin = 경고). 시험: 가짜 DisplayServer 대신 어댑터의 "보낼 글 만들기" 순수 함수를 따로 시험.

---

## RA-04 (nit) 장부가 "License.txt는 게임 빌드에 포함"이라 쓰지만 빌드에 없다

- 주장: `assets/THIRD_PARTY.md:47`(음악 `License.txt` — "게임 빌드에 포함") · Kenney 줄 23·33·38·40 같은 말.
- 사실: `export_presets.cfg:10,32,54` `include_filter`에 `*.txt` 없음. `docs/architecture/TECH_SPIKE_REPORT.md:266` "엔진이 모르는 확장자(`.txt` 등)는 필터가 없으면 빠진다".
- 실측: `tools/ci/g --headless --path . --export-pack linux build/scratch/ra/export/boko.pck` → rc 0, 로그 "Storing File" 1,387개 중 `.txt`·license 0 · PCK 바이트에 "Creative Commons Legal Code" 0.
- CC0라 법적 의무는 없다 → nit. 장부 글을 "저장소에만 있음(빌드 밖)"으로 고치거나 필터에 넣기.

## RA-05 (pre_existing) OFL 글꼴 라이선스 글이 빌드·화면 어디에도 없다

- 주장: `assets/THIRD_PARTY.md:13` "OFL 제2조: 글꼴과 함께 배포 — 설정 ℹ 정보 탭이 이 글을 보인다(WF-11)".
- 사실: `presentation/menus/settings/settings_screen.gd:432`는 `core.settings.info.fonts.desc` 한 줄("글꼴: Jua · Pretendard (SIL 오픈 폰트 라이선스 1.1)")뿐. 위 PCK 실측에서 OFL 본문 문자열 0(글꼴 파일 이름표 nameID 13에는 있으나 가져온 `.fontdata`라 사용자가 볼 수 없음 — 이 몫 unverified).
- Phase 6이 만든 것이 아니라 pre_existing. 포장 스크립트 `tools/ci/package_release.sh`(ADR-0027 `THIRD_PARTY.txt`)는 아직 없음 → Phase 8 몫으로 결함 기록부에 올릴 것을 제안.

## RA-06 (nit / pre_existing) 새 선택 키 하나가 저장 전체를 버리게 함 · 플레이 시간 상한 없음

**재현** (`build/scratch/ra/t/bad_boot.gd`, 새 Core가 쓴 저장 `rt/new1`을 한 칸씩 망가뜨림, "solo" = 주 파일만 · "withbak" = 온전한 `.bak` 있음):

| 경우 | solo | withbak |
|---|---|---|
| `worlds.<id>.hub_collectibles` 중복 id / 문자열 아님 / null | `created_after_corrupt` | `recovered_backup` |
| `stats.blocks_succeeded_with` = 문자열 | `created_after_corrupt` | `recovered_backup` |
| `stats.play_time_sec` = −1 · 12.5 · 1e19 · 2^53−10 | `created_after_corrupt` | `recovered_backup` |
| equipped가 owned에 없음 · coins 음수 (옛 규칙) | `created_after_corrupt` | `recovered_backup` |
| 모르는 꾸미기를 owned+equipped | `loaded`(장착은 기본으로) | — |
| 다른 모듈 바람방울 id | `loaded` | — |
| `stats.hub_collectibles_total` = 999 | `loaded` + 불러오기 평가가 `core.ach_bells_all` 지급 | — |

손상 파일은 보관되므로 데이터 손실은 아니지만, 아이 화면에서는 진행이 0으로 보인다. 이 엄격함은 옛 필드부터의 pre_existing 꼴이고 P6가 새 키에 그대로 넓혔다. 정상 길로는 이런 값이 생기지 않는다(옛 Core 0.2.2도 새 키를 손대지 않음 — 아래 "찾지 못한 것" 1).

**플레이 시간 상한** (`build/scratch/ra/t/pt_overflow.gd`): `Ids.JSON 정수 최댓값 상수` = 2147483647(`core/domain/common/ids.gd:12`). `play_time_sec` = 2147483600에서 `add_play_time(60)` → 2147483660 → 그 뒤
```
RA_E4b buy -> ok=false save_write_failed { … "api": "buy_cosmetic", "error": 30 }
RA_E4b pick -> ok=false save_write_failed
RA_E4b save_now(after add)=30 flush=30
```
= 쓰기 전 검증(`save_manager.gd` `_write_primary` → `ERR_INVALID_DATA`)이 영원히 막는다. `add_play_time`(`progression_service.gd:610-617`)에 `clampi(…, 0, JSON 정수 최댓값 상수)` 한 줄이면 된다. 68년 플레이라 현실성 없음 → nit.

**고침 제안**: 선택 키는 "그 키만 버리고 경고"(R-5 정신 — 예: 중복 바람방울은 중복 제거, 범위 밖 stat은 잘라냄)로 낮추고, 쓰는 쪽 누적값은 상한에서 자른다.

## RA-07 (nit) run_started 업적 + 강제 종료 = 같은 배지 알림 두 번

- `record_run_started`(`progression_service.gd:158-167`)는 `evaluate_achievements(&"run_started")` 뒤 `_save.mark_dirty(&"run_started")` — `DEBOUNCE_MS` 30000(`core/application/save/save_manager.gd:35`). 알림(`achievement_unlocked` → 토스트)은 바로 나간다.
- 그 30 s 안에 프로세스가 죽으면 `runs_total`·업적 기록이 함께 사라진다 → 다시 켠 뒤 불러오기 평가는 `runs_total` 0이라 안 줌 → 다음 실행에서 같은 업적이 다시 풀리고 "새 배지!" 토스트가 또 뜬다. 코인은 디스크에 한 번만 → 이중 지급은 아님.
- IT-SL-08 `run` 지점(`tests/integration/save/kill_harness.sh` 머리말)은 시작 저장이 이미 `runs_total`을 가져 이 길을 안 지난다. 코드 추론뿐(kill 실측 없음).
- 제안: run_started에서 **새 업적이 있을 때만** `save_now(&"achievement")`(load 길과 같게).

## RA-08 (nit) "모두" 업적이 어느 모듈이든 센다

- `core.ach_bells_all`(`hub_collectibles_total` ≥ 32) · `core.ach_three_stars_all`(44) · `core.ach_gems_all`(44)는 `core/data/progression/achievements.json`의 통계·셈 조건이라 모듈을 가리지 않는다. 제3자 모듈(최대 16 바람방울/월드)을 넣으면 출시 네 월드를 다 안 해도 "모두" 배지가 풀린다. 위 RA-06 표의 999도 같은 뿌리.
- 이름이 "모두"인 업적이면 출시 월드(`content_rules.json release_worlds`) 기준으로 세는 것이 맞는지 Queen 판단 필요.

## RA-09 (nit / pre_existing) 장부 덮개 구멍·낡은 줄

- `modules/*/assets/ui/*.png` 16개는 빌드에 들어가지만(모듈 폴더는 `exclude_filter` 밖) 장부에 없고, PS-T08(`tests/unit/tools/test_project_settings.gd:129`)은 `addons/`·`assets/`만 본다 — REQ-BRAND-015 "빌드에 포함된 모든 자산 … 누락 0"(`docs/PRD.md:191`). P6가 더한 모듈 자산은 없음 → pre_existing.
- `assets/THIRD_PARTY.md:62-63` "P6-AR 예정" — 40 SVG는 `d202ccb`로 들어왔고 장부 변경 줄 없음(59~60행도 같은 낡음).
- `test_core_sfx_keys.gd` 머리말의 "≤ 3 s · 반복 없음" 검사는 Ogg·Randomizer만 실제로 봄(합성 WAV 31은 `test_audio_p6.gd:430-447`이 봄) — 머리말 문구만 낡음.

---

## 시도했지만 찾지 못한 것

1. **옛 Core 0.2.2가 P6 키를 버리는가 (항목 1)** — 못 찾음. 새 Core가 쓴 0.3.0 저장(바람방울 · 업적 · 꾸미기 소유·장착 · play_time · `blocks_succeeded_with` · `gems_collected`)을 0.2.2로 열고 `record_run_started` · s11 `apply_success` · 별명 · `mark_seen` · `save_now` = 0 → JSON 비교: 바뀐 칸 = `core_version` · 별명 · s11 기록 · 통계 no_hint/par/runs · coins · xp · seen_tips · updated_at뿐, P6 키 모두 그대로(R-5). 다시 새 Core로 열면 `loaded` · 오류 0 · 불러오기 평가가 0.2.2 동안의 진행으로 `core.ach_first_three_star`·`core.ach_block_repeat`를 새로 줌(305→335), 두 번째 평가 `[]`. (주의: `blocks_succeeded_with`·`gems_collected`는 게임 흐름이 아니라 내가 저장 데이터에 직접 넣음.)
2. **사기·입기 길 (항목 2)** — 못 찾음 (`build/scratch/ra/t/buy_paths.gd`): 코인 부족 `not_enough_coins`(지갑 그대로) · 기본·레벨 보상·업적 보상·모듈 모자 사기 = `not_for_sale` · XP 369 `cosmetic_locked` / 370 성공 · 두 번 사기 `already_owned` · 안 가진 것 입기 `not_owned` · 쓰기 실패 강제(저장을 무효로) → 사기·입기·벗기 모두 `save_write_failed` 뒤 지갑·소유·장착 그대로 · 되살린 뒤 정상. 음수 지갑·중복 소유 없음. 화면 쪽: 확인 상자 기본 초점 = 「그만두기」, 사기 → 상자 닫기가 같은 호출 안이라 두 번 누르기는 `already_owned`. 사기 성공 + 입기 실패면 "가졌지만 안 입음"(반쪽 상태 아님).
3. **업적 이중 지급 (항목 3)** — 못 찾음: 다시 하기·불러오기 평가·run_started·바람방울 줍기 모두 `view.has_achievement`가 열쇠. 🎬 다시 보기는 `started_by = replay`라 `run_started`를 내지 않고(`core/application/coding/execution_controller.gd:280-302`) 평가·보상 없음. 알림 두 번만 RA-07.
4. **R-8 (항목 4)** — core·presentation의 모듈 id 문자열은 주석뿐(`presentation/procedural/lowpoly_cosmetics.gd:341,391` · `module_source_port.gd:10` · `app_config.gd:12`). 바람방울 id·마커 이름 grep 깨끗.
5. **콘텐츠 합치기 네 개(`8a8e03a` · `9d2c0f9` · `9bbc9c9` · `fb9f0ff`)** — 첫 부모 대비 `modules/<id>/**`만(manifest · `hub.tscn` · `world.json`, W4는 locale en/ko · `s12.json`). 이름 바꿈·심볼릭 링크·모드 바뀜 없음.
6. **태그 `core-v0.3.0`(`de6e2e3`) 뒤 Core 경계 변경** — `presentation/app/debug/ui_tour.gd`(+286/−17)뿐, D 메모 §8 · D-118에 이미 보고됨.
7. **보안 (항목 6)** — 바람방울 마커 경로(`core/domain/module/hub_collectible.gd` `is_marker_path` — `..`·`/`·`%` 막힘, 1~4마디) · `visible_when` = UnlockSpec 공통 검사 · 모듈 훅 파사드(`presentation/module_hooks`) P6 변경 없음 · 모듈 스크립트 허용 식별자에 `ParentCornerScreen` 없음 · 진행 지우기 실행기는 `app.gd`가 넣는 정적 값이고 `can_erase` = 실행기 있음 + 불러옴 + 읽기 전용·불가 아님 + `MAIN_MENU` → 주입 길 못 찾음(Q-PC-1). `theme.music`은 Core `music` 종류 키만(BUG-0065 고침 그대로) · 모르는 키 = `REF_UNKNOWN_CORE_ASSET_KEY`.
8. **자산·라이선스 (항목 5)** — 음악 6 · 합성 효과음 31 · 글꼴 · 새 SVG 40의 크기·SHA-256이 장부와 모두 같음(35 파일 줄) · 덮개 536 파일 = git 추적과 같음, 빠짐 0 · `boko_synth` 31 = 장부 = `asset_keys.json` · `synth_sfx.py --check` = `PASS count=31 mismatched=0 violations=0` · 음악 `.import` loop=true 6 · SVG 40에 href·image·base64·글꼴 참조 없음 · 절차 메시는 파일을 읽지 않음. (네트워크를 안 써서 원본 페이지·zip 해시는 unverified.)
9. **0.2.2에서 올라온 저장의 보석** — 0.2.2는 `stages[].gems_collected`를 안 채워서, 올라온 아이는 그 스테이지를 다시 해야 보석이 셈 — 설계대로(결함 아님).
10. **W4 s12 다시 만들기 뒤 옛 s12 초안·기록** — 확인 못 함(unverified, 우선 낮음).

---

## 실행한 명령

```
git merge-base --is-ancestor 718d098 HEAD; echo $?           # 1
git checkout --detach 718d098
python3 tools/ci/pre_import_check.py                         # PASS 0 violations
BOKO_GODOT_HOME=build/scratch/ra/home tools/ci/g --headless --path . --import
git worktree add build/scratch/ra/old core-v0.2.2             # (끝에 git worktree remove --force)
  (옛 worktree에서 pre_import_check → --import, HOME build/scratch/ra/home_old)

# 저장 왕복·부팅·보너스·사기·플레이 시간 (모두 tools/ci/to 300 tools/ci/g --headless --path . --script …, RA_ROOT = 저장 폴더)
build/scratch/ra/t/gen_030.gd     → rt/new1   (새 Core가 쓴 0.3.0 저장)
old/build/scratch/ra/t/old_rt.gd  → rt/old1   (옛 Core 0.2.2로 열고 쓰기)
build/scratch/ra/t/load_eval.gd   → rt/back1  (새 Core로 다시 열기)
build/scratch/ra/t/bad_boot.gd    → rt/bad/*  (망가진 새 키 26경우)
build/scratch/ra/t/bell_bonus.gd  (RA-01)
build/scratch/ra/t/pt_overflow.gd (RA-06)
build/scratch/ra/t/buy_paths.gd   (항목 2)

# 변이 M1 (RA-02) — reward_calculator.gd 두 줄 + progression_service.gd 추적 print 한 줄, 끝에 git checkout -- 로 되돌림
tools/ci/to 900 tools/ci/run_tests.sh --report-dir res://build/scratch/ra/gd_m1 --timeout 880 --add <7 파일>
tools/ci/to 1500 tools/ci/run_tests.sh --report-dir res://build/scratch/ra/gd_m1b --timeout 1480 \
    --add res://tests/scenario/test_w1_playthrough.gd --add res://tests/scenario/test_full_game_playthrough.gd   # W1 PASS · SCN-06 FAIL 3
# 변이 M2 (= M1 + count < 40)
tools/ci/to 1000 tools/ci/run_tests.sh --report-dir res://build/scratch/ra/gd_m2 --timeout 980 \
    --add res://tests/scenario/test_full_game_playthrough.gd                                                  # PASS
git checkout -- core/application/progression/progression_service.gd core/domain/progression/reward_calculator.gd

# 내보내기 (RA-04/05)
tools/ci/to 400 tools/ci/g --headless --path . --export-pack linux build/scratch/ra/export/boko.pck

# R-8 · 합치기 · 경계
git diff --name-status <merge>^1 <merge>     (네 합치기)
git diff --stat de6e2e3 718d098 -- core presentation localization project.godot …
grep -rn "<모듈 id들>" core presentation

# 엔진 문서 (RA-03) — 설치된 Godot 바이너리의 zlib 문서 덩어리를 python으로 풀어 "tts_speak" 설명을 읽음
# 자산 (항목 5) — shasum -a 256 / stat / synth_sfx.py --check (쓰지 않는 모드임을 먼저 확인)

git status --short   # 끝: 깨끗 · HEAD 718d098
```


---

# Phase 6 단계 5 — R-β 리뷰 (반박)

- 기준 커밋 `718d098`(HEAD의 조상이 아니어서 worktree를 `git checkout --detach 718d098`). 실행 = Godot 4.7.2 headless · 격리 HOME `build/scratch/rb/home` · 창 모드 실행 0.
- 대리 점검 도구는 worktree에서만 넓혀 썼고 끝에 `git checkout`으로 되돌렸다(4절). 끝 `git status` = `nothing to commit, working tree clean`.
- 심각도: important = 이번 Phase 결함(시험 판별력 빈틈 포함) / pre_existing = 이전 Phase부터 / nit = 작은 것·문구.

## 1. 요약 표

| ID | 심각도 | 한 줄 |
|---|---|---|
| RB-01 | important | 모달이 닫히면 아래 화면의 키보드 초점이 사라진다. 쉬어 가기 「계속하기」 뒤(월드맵·배움 노트)가 P6 몫이고, 끝내기·기본값 확인 상자 「그만두기」는 이전 Phase부터 같은 원인이다. BUG-0072보다 넓다 |
| RB-02 | important | 쉬어 가기 카드가 새 블록 카드 위에 뜬다. 정본 "다른 모달이 떠 있으면 닫힐 때까지 미룸"을 어긴다(대리 점검으로 재현) |
| RB-03 | important | 쉬어 가기 "다른 모달이면 미룸" 규칙은 시험이 판별하지 못한다. `_modal_open()`이 늘 false를 돌려주게 바꿔도 `test_break_reminder` 3/3이 통과한다 |
| RB-04 | important | 배움 노트 글 쪽(`BlockDetail` · `*Scroll`)은 Tab 정지점인데 포커스 링이 없다. H13은 ScrollContainer를 세지 않아 보지 못했다. BUG-0074보다 넓다 |
| RB-05 | pre_existing | NPC 대화 마지막 줄을 Enter·Space로 넘기면 `SCRIPT ERROR`가 난다(`dialogue_box.gd:180`). 키보드로 새 게임을 하면 미션마다 난다 |
| RB-06 | pre_existing | 탐험 HUD 「조작 안내」 ✕와 길 안내(미션 추적 카드)는 키보드로 닿을 길이 없다. Q-I0-2에서 받아들인 범위(👕·🗺, 대체 길 있음)보다 넓다 |
| RB-07 | nit | 업적 이름이 조건과 어긋난다. 「첫 미션 성공」은 사실 스테이지 1개이고, 「그리고·또는 탐정」은 `logic_and` 블록만 센다 |
| RB-08 | nit | 배움 노트 한 화면 안에서 말투가 섞인다. 아이 문장은 반말인데 과정 도장 3종은 해요체다(정본 WF-13 문장이 출처) |

## 2. 발견별

### RB-01 (important) 모달을 닫으면 초점이 사라짐 — 쉬어 가기 · 확인 상자

- **재현**: worktree에 임시 계획 `rb_break_kbd`를 만들어 돌렸다(`--save worlds_done:all`). 계획은 4절에 적었다.
  - 메인 → 「끝내기」 → 확인 상자에서 「그만두기」를 Enter로 누르면 메인 메뉴의 초점이 없어진다.
  - 설정 → 「기본값으로」 → Esc를 누르면 설정 화면의 초점이 없어진다.
  - 👪 → Break_20 → 월드맵 → 📖 → `time_skip 21` → 「계속하기」를 Enter로 누르면 배움 노트의 초점이 없어진다.
  - 배움 노트에서 Esc로 월드맵 → `time_skip 21` → 「계속하기」를 누르면 월드맵의 초점이 없어진다.
  - 새 게임 키보드 한 바퀴(`rb_newgame_kbd`)의 마지막 걸음(끝내기 상자 → Esc)도 같았다.
- **증거**:
  - `build/scratch/rb/runs/break1` 출력:
    - `RB_FOCUS step=b_quit_cancel_enter screen=main_menu owner=<none>`
    - 찾은 것 4개: `"reason":"keyboard: focus lost after the key press (no focus owner — Tab and arrows go nowhere)"`, 걸음 `b_quit_focus`(main_menu) · `b_defaults_focus`(settings) · `b_guide_focus`(learning_guide) · `b_map_focus`(world_map)
    - 판정 `AUTO_P4_01_VERDICT RESULT: FAIL … not_found=4`
  - `newgame5`: `rb_quit_focus` 걸음에서 `screen":"main_menu"`, 같은 이유.
  - 원인은 `presentation/ui/ui_manager.gd`에 있다.
    - 214–224 `open_modal`은 아래 화면의 초점 주인을 적어 두지 않는다.
    - 228–232 `close_modal` → 465 `_remove_from`도 모달이 닫힐 때 초점을 돌려주지 않는다.
    - 초점을 적어 두고 돌려주는 코드(487–524 `_hide_top` · `_reveal` · `_restore_focus`, P6-I0 CD-P6-02)는 push/pop에만 쓰인다.
  - 여는 쪽도 스스로 초점을 돌려주지 않는다.
    - `presentation/menus/main_menu/main_menu_screen.gd` 225–232 `_on_quit`: `_return_focus`는 189–196 보호자 공간 push에만 쓰인다.
    - `presentation/menus/settings/settings_screen.gd` 611–620 `_on_defaults`
    - `presentation/ui/overlays/break_reminder.gd` 89–97 `_on_continue` → `close_modal`
  - 그래도 초점을 직접 돌려주는 곳은 문제가 없다(`parent_corner_screen` 지우기 취소: `rb_erase_focus` ok · `character_status` 구매 상자 `close_confirm`).
  - 정본 `docs/game-design/UI_UX_SPEC.md:1277`: "메뉴·설정·대화 상자 … 키보드만으로 … 포커스 링 항상 보임".
- **왜 못 잡았나**: `p6_full_kbd`가 쉬어 가기를 보는 곳(`tools/development/auto_playcheck/p6_plans.gd:486–487`, `kf_break_hub` · `kf_break_continue`)은 탐험 HUD뿐이다. 탐험 HUD는 초점이 필요 없는 화면이라 초점 확인을 하지 않는다. 끝내기·기본값 상자의 「그만두기」는 키보드 계획에 없다.
- **BUG-0072보다 넓은 점**: BUG-0072는 보코 상태 화면 안에서 다시 그릴 때 초점을 잃는 것이다(`_rebuild_content`). 이 건은 다르다.
  - 원인이 UIManager의 모달 닫기에 있다.
  - 쉬어 가기(P6 새 모달)가 뜰 수 있는 모든 화면과 메인 메뉴·설정에 걸린다.
  - 메인 메뉴에서는 Esc(=끝내기 상자) → Esc만 눌러도 그 뒤 Tab이 아무 데도 가지 않아, 마우스 없이는 빠져나올 수 없다.
- **고칠 안**:
  - `open_modal`에서 그때의 초점 주인을 스택 항목에 `weakref`로 적는다. `_remove_from`이 모달을 지운 뒤 `_restore_focus(e)`를 부른다. CD-P6-02와 같은 꼴이다. 모달이 연 쪽이 초점을 다시 잡았으면 덮어쓰지 않는다.
  - 회귀 시험: 위 네 걸음을 대리 점검과 통합 시험에 넣는다.

### RB-02 (important) 쉬어 가기 카드가 새 블록 카드 위에 뜸

- **재현**: 임시 계획 `rb_card_break`(`--save empty`).
  - W1 첫 진입 → 일시정지 「처음 화면」 → 👪 → Break_20 → 이어하기 → 루미 → m01 「시작!」 → 새 블록 카드가 떠 있는 동안 `time_skip 21` → `probe break_card`.
- **증거**:
  - `build/scratch/rb/runs/cardbreak`의 찾은 것: `{"check":"probe:break_card","detector":"mismatch",…,"screen":"break_reminder","showing":true,"want":{"showing":false}}`. 바로 앞 걸음 `c_wait`에서 `NewBlockCard`가 보이는 것을 확인했다.
  - 원인 1 — `presentation/ui/overlays/break_reminder_clock.gd:165–171` `_modal_open()`은 UIManager 스택만 본다.
  - 원인 2 — `presentation/ui/ui_manager.gd:65–67` 주석: 코치 마크와 새 블록 카드는 퍼즐 화면의 자식 오버레이이고, MODALS 등록은 열거용이다.
  - 정본 `UI_UX_SPEC.md:182`(`break_reminder` 행): "다른 모달(보상·대화·컷신 등)이 떠 있으면 닫힐 때까지 — 그 뒤 곧바로 한 번".
- **영향**: 아이 화면에서 새 블록 설명 위에 다른 카드가 겹친다. 「계속하기」를 누르면 RB-01 때문에 새 블록 카드 「알았어!」의 초점도 사라진다(키보드를 쓰는 아이). 강제로 끝나지는 않는다.
- **고칠 안**: `_modal_open()`이 맨 위 화면에도 물어보게 한다. 예를 들어 `CodingEditorScreen`에 "막는 오버레이가 떠 있나"(new_block_card · coach)를 묻는 함수를 두고, `_can_show`가 그것을 본다.
- **unverified**: 코치 말풍선도 같은 꼴일 것으로 보지만(같은 자식 오버레이 경로) 돌려 보지 않았다.

### RB-03 (important — 판별력) "다른 모달이면 미룸" 규칙을 가리는 시험이 없음

- **재현**: 4절의 변이 스크립트 m4. `break_reminder_clock.gd`의 `_modal_open()` 첫 줄을 `if true: return false`로 바꾸고 `tests/integration/ui/test_break_reminder.gd`를 돌렸다.
- **증거**: `MUT m4_modal_open rc=0 :: 3 test cases | 0 errors | 0 failures` — 시험이 하나도 실패하지 않았다.
  - 시험 ③(`test_break_reminder.gd:195–210`, "다른 모달(보상)이 떠 있으면 닫힌 뒤 한 번")은 보상이 열려 있는 동안 Flow가 RESULT라서 `_can_show`의 ④ 규칙만으로 통과한다.
  - 대화·미션 패널·컷신(흐름 = HUB, 시간을 셈)이 떠 있는 경우를 보는 시험은 없다.
  - `tests/integration/app/test_p6_i0_wiring.gd:142–191`은 시계가 붙었는지와 MODALS 등록만 본다.
- **같은 묶음에서 시험이 잡은 변이**(비교용 — 판별력이 있는 곳):
  - m1 보코 상태 코인 글 +1 → 2 failures
  - m2 되짚기 「다음」이 끝에서도 켜짐 → 1
  - m3 바람방울 HUD 전체 수 −1 → 2
  - m5 보호자 요약 별 −1 → 2
  - m6 저장에서 마지막 꾸미기를 빼고 씀 → IT-SL-07 9 failures
- **고칠 안**: ③에 허브 대화(또는 미션 패널)가 떠 있는 경우와 새 블록 카드가 떠 있는 경우를 더한다(RB-02 회귀 시험도 겸함).

### RB-04 (important) 배움 노트 글 쪽 Tab 정지점에 포커스 링 없음

- **재현(코드 + 엔진 확인)**:
  - `presentation/menus/learning_guide/learning_guide_screen.gd:44–50`: `PageScroll extends ScrollContainer`이고, `keys = true`이면 `focus_mode = FOCUS_ALL`이다.
  - 쓰는 곳은 354 `BlockDetail`(블록 탭 설명 쪽)과 762 `_page_column` → `<이름>Scroll`(글 쪽)이다.
  - Godot 4.7.2에서 확인한 것(`build/scratch/rb/tmp/rb_sc.gd`, headless):
    - `RB has draw_focus_border prop: true value=false`
    - `RB project ScrollContainer focus: false`
  - 즉 엔진이 ScrollContainer에 초점 테두리를 그리지 않고, `ThemeFactory`도 ScrollContainer에 focus 상자를 주지 않는다. PageScroll도 `draw_focus_border`를 켜지 않는다.
- **왜 못 잡았나**: `tools/development/ui_check.gd:96–97`은 "넘기는 글 영역(ScrollContainer)은 누를 것이 아니다"라며 이것을 `hit_controls`에서 뺀다. 그래서 H13 `focus_ring`(`tools/development/uxh_check.gd:389–`)이 세지 않는다. D 메모의 "다른 Tab 정지점 304~323개는 모두 지킴"에는 이 정지점이 들어 있지 않다.
- **영향**: 키보드만 쓰는 아이가 Tab으로 블록 설명이나 글 쪽에 오면 초점이 어디 있는지 보이지 않는다. 화면에 아무 표시가 없는데 ↑↓만 먹는다. 정본 `UI_UX_SPEC.md:1277` "포커스 링 항상 보임"을 어긴다.
- **BUG-0074보다 넓은 점**: BUG-0074는 LineEdit(별명)과 HSlider 4개뿐이다. 이 건은 P6 새 화면의 ScrollContainer Tab 정지점이고, 측정 도구가 일부러 빼 둔 종류라 다른 화면에도 있을 수 있다.
- **고칠 안**:
  - `PageScroll._init(true)`에 `draw_focus_border = true`를 넣는다.
  - `ThemeFactory`에 ScrollContainer `focus` 상자(정본 7.1절 링)를 더한다.
  - H13이 "FOCUS_ALL인 ScrollContainer"도 링 검사 대상으로 세게 한다.
- **창 확인 필요**: 실제로 그려진 모습과 대비는 창 실측 몫이다.

### RB-05 (pre_existing) 대화를 키보드로 끝내면 SCRIPT ERROR

- **재현**: `rb_newgame_kbd`(`--save empty`). W1 대본을 키보드로 바꾸고, 대화 「다음」은 Enter를 반복해서 누르게 했다.
- **증거**:
  - `build/scratch/rb/runs/newgame5/stdout.log`에 두 번 나온다. 한 번은 루미 m01 시작 대사 뒤이고, 한 번은 s02 「미션 끝」 대사 뒤다.
    ```
    SCRIPT ERROR: Cannot call method 'set_input_as_handled' on a null value.
              at: DialogueBox._unhandled_key_input (res://presentation/hud/dialogue_box.gd:180)
    ```
  - 판정: `log_error=2`.
  - 원인: `presentation/hud/dialogue_box.gd:178–180`이 `advance()`를 부르면, 마지막 줄에서 `_finish` → 205–222 `close_modal`(먼저 닫고 그다음 알림, P4-I2 `90ec49f`)이 노드를 트리에서 떼어 낸다. 그다음 `get_viewport()`가 null이다.
- **영향**: 키보드만 쓰는 아이가 대화마다 오류 줄을 만든다. 디버그 빌드는 오류로 멈추고, 대리 점검 ② 탐지기도 실패한다. 이벤트가 처리됨으로 표시되지 않지만, `_unhandled_key_input`은 마지막 단계라 다른 동작이 일어나지는 않는다고 판단했다(엔진 순서 근거 — unverified).
- **이번 Phase 관련**: 코드는 P4부터 있었다. 다만 P6 키보드 한 바퀴(N-D01, `worlds_done:all`에서 시작)는 대화를 키보드로 넘긴 적이 없어서 드러나지 않았다. Q-D-4 "키보드 넓이 충분"의 반례다.
- **고칠 안**: `advance()` 전에 `var vp := get_viewport()`로 잡아 두고 `if vp: vp.set_input_as_handled()`. `cutscene_overlay.gd:195–196`은 `_advance`가 노드를 바로 닫지 않아(훅이 시간으로 진행) 괜찮았다.

### RB-06 (pre_existing) HUD 「조작 안내」 ✕ · 길 안내 — 키보드 길 없음 (Q-I0-2보다 넓음)

- **재현**: `rb_controls_kbd`(`--save empty`). W1 첫 진입에서 「조작 안내」 카드 ✕를 `kbd_press`로 눌렀다.
- **증거**:
  - `build/scratch/rb/runs/controls2`: `{"detector":"not_found","focus":"","reason":"keyboard: Tab never reached","step":"w1_controls_close","tabs":60,"target":"Close"}`
  - `presentation/hud/explore_hud.gd`:
    - 415–419 ✕
    - 498–499 `_on_controls_closed`만 카드를 숨긴다(걷기·Esc로는 닫히지 않음)
    - 360–367과 493–495의 Tracker → `toggle_guide`에 맞는 입력 동작이 `project.godot` 동작 목록에 없다
  - 정본 WF-04 39행: "조작 안내 카드 … ✕ 닫기".
- **Q-I0-2(D-116)와 견준 결과**:
  - 👕·🗺는 대체 길이 있다. `newgame5`에서 Esc → 일시정지 `Buttons/WorldMap` → `TopBar/Character`까지 모두 통과했다.
  - ✕와 길 안내는 대체 길이 없다. 키보드만 쓰는 아이에게는 첫 방문 카드가 그 방문 내내 남고, 길 안내도 켤 수 없다(첫 진입 5초 자동 표시뿐).
- **고칠 안**:
  - 조작 카드는 처음 걷기(또는 Esc·Enter)로 닫히게 한다.
  - 길 안내는 키 하나(예: G)를 주거나 일시정지 메뉴에 항목을 둔다.
  - D-116 수용 글에 ✕와 길 안내를 넣을지 결정한다.

### RB-07 (nit) 업적 이름 ↔ 조건

- `localization/ko/achievements.json:10` 「첫 미션 성공」/"First Success"
  - 조건은 `core/data/progression/achievements.json:6` `stages_completed_total 1`이다.
  - W1 m01은 s01과 s02로 되어 있어(`newgame5`의 s02 「미션 끝」) s01만 끝내도 「첫 미션 성공」이 뜬다.
  - 제안: 「첫 스테이지 성공」으로 바꾼다.
- `:46` 「그리고·또는 탐정」/"And-Or Detective"
  - 조건은 `achievements.json:24` `first_success_with_block logic_and`뿐이다.
  - `logic_or`는 W4 s11과 s12에 있다. 「또는」으로 먼저 풀면 이름과 달리 받지 못한다.
  - 제안: 조건을 and 또는 or 아무거나로 넓히거나, 이름을 「그리고 탐정」으로 바꾼다.

### RB-08 (nit) 배움 노트 말투 섞임

- 같은 화면의 아이 문장은 반말이다(`localization/ko/guide.json:30–34, 38–39`, 예: "섬에서 볼 수 있어", "골라 봐").
- 과정 도장 3종은 해요체다(`:35–37`, "한 단계씩 따라가 봤어요" · "고쳐서 성공했어요" · "힌트로 실마리를 찾았어요").
- 정본 `UI_UX_SPEC.md:109–111` 말투 표: 아이에게는 반말, 해요체는 시스템·보호자 문장이다.
- 보상 화면은 같은 사건을 반말로 쓴다("한 단계씩 따라가서 찾아냈구나", `UI_UX_SPEC.md:950`).
- 문장의 출처는 WF-13 32행과 GAME_DESIGN §7.2 ④ 정본이라, 고치려면 정본 결정이 필요하다(사람 확인 목록 7절).

## 3. 시도했지만 찾지 못한 것

- **키보드만으로 새 게임 한 바퀴**(`rb_newgame_kbd`, `newgame5`).
  - 첫 실행 → 컷신(Esc) → 루미 대화(Enter) → m01 「시작!」 → s01·s02(팔레트 ↑↓ Enter) → 보상 → 일시정지 → 월드맵 → 👕 옷장 → 밀짚 모자 사기(산 뒤 초점이 그 타일로 돌아옴) → 장착 확인(`rb_equipped got core.cos_hat_straw`) → 업적 탭 → 📖 튜토리얼 탭 → 메인 → 👪 Space 꾹 2.5 s → Break_20 → 지우기 Space 3.4 s → 확인 상자 → Esc → 초점 EraseHold 유지.
  - 길이 끊긴 곳은 RB-01(끝내기 「그만두기」), RB-05(오류 줄), RB-06(✕)뿐이다.
- **새 화면 초점**(`rb_screens_kbd`, `screens3` 통과).
  - 배지 칸 Enter, 모음 탭 보석 칸 → 스테이지 선택 → Esc 뒤 초점 복귀, 구매 상자 Esc 뒤 초점, 이미 입은 모자 Enter 뒤 초점(BUG-0072 "같은 꼴"보다 넓지 않음 — 입은 타일은 유지), 배움 노트 블록·튜토리얼·되짚기 「다음」×3(끝에서도 초점 유지), 일지 탭. 모두 초점이 남았다.
  - 보코 상태의 「벗기」와 `_blocked` 거절 경로는 같은 `_rebuild_content`라 BUG-0072와 같은 꼴로 본다. 따로 돌리지 않았다(unverified).
- **컷신과 대화 상자**:
  - 컷신 ⏭와 대화 「다음」은 Tab 정지점이 아니다(초점 주인 없음).
  - 그러나 Esc = 건너뛰기, Enter·Space = 넘기기(대화) · 글 다 보이기(컷신)로 설계되어 있고 실제로 그렇게 동작했다(`cutscene_overlay.gd:9`). Space를 80번 눌러도 훅 컷신이 끝나지 않은 것(`controls3` stuck)은 설계대로다. 훅 컷신은 시간으로 흐른다(`hook_host.gd:701–703`).
- **Q-I0-2**: 👕·🗺 대체 길이 있어 수용할 만하다. ✕와 길 안내는 RB-06.
- **판별력**: 새 화면 값과 저장 7항목에 넣은 변이 6개 가운데 5개를 시험이 잡았다(RB-03 비교 목록). 놓친 것은 m4 하나다.
- **SCN-06의 최대 속도와 ⏭(Q-T-5)**:
  - 끝까지 본 컷신은 다른 시험이 덮는다.
    - 기본 속도: SCN-04 `test_w1_playthrough.gd:74, 131`과 SCN-07 `test_w2_w4_playthrough.gd:125, 182, 189`(`settle_hub(false)` · `world_complete_flow(false)`)
    - IT-SL-07 `test_seven_items_persist.gd:138`
  - 미션 시작 컷신은 SCN-06에서도 `start_mission_stage`가 PUZZLE 경로를 기다리는 동안 끝까지 흐른다(`tests/support/scenario_driver.gd:247–259`).
  - 최대 속도에서는 실행 중 쉬어 가기 미룸 창이 짧아지지만, 이것은 `test_break_reminder` ②가 덮는다.
  - SCN-06만 놓치는 결함은 찾지 못했다.
- **색만으로 구분(Q-AX-1 · Q-ED-3)**: 색 말고는 구분할 수 없는 곳을 찾지 못했다.
  - 옷장 타일 상태는 글로 나온다.
  - 배지 상태: 받음은 날짜, 아직은 회색과 설명, 숨김은 자물쇠와 ???.
  - 보석 칸은 "n · a/b" 글이다.
  - 바람방울 점은 채움 원과 테두리 원에 "n/m" 글이 따른다(`character_status_screen.gd` BellDots, 1234–1242).
- **움직임 줄이기**:
  - 기준 `3f735485..718d098`에서 바뀐 presentation 파일 가운데 tween은 있는데 reduce를 보지 않는 것은 `toast.gd`(투명도 페이드만, 움직임 아님)와 `player_controller.gd`(구름 팝 — P6 변경인지 미확인)였다.
  - 바람방울, 쉬어 가기 카드, 보상 화면은 reduce를 본다.
- **결제·광고 낱말**: P6 문구에는 없다. 있는 것은 보호자 약속 "다른 상품을 보여 주지 않아요"(`parent_corner.json:20`)뿐이다. 구매 상자는 "코인 {coins}개로 살까?"로, 코인만 쓴다.
- **받아들인 다르게 한 곳 약 40건(ID §3)**: 아이에게 해로운 것은 찾지 못했다. 요구를 줄인 후보는 nit 수준이다.
  - N-AX-03: 보통 모드 이중 링 대신 바깥 링만 쓴다. 2D 대비는 H13 측정으로 통과했다. 3D 위는 창 확인 필요.
  - N-EX-09: 조작 카드에 클릭 걷기 안내가 없다. 마우스만 쓰는 아이가 클릭 걷기를 모를 수 있다.
  - N-PC-04: 보호자 공간에서 시점 돌려 보기를 숨겼다. 설정 화면에 남아 있는지는 확인하지 못했다 — unverified.
- **모듈 업적 XP로 레벨이 넘어가는 경우(N-PR-08)**: 지금 Core 업적 21개는 모두 `xp: 0`이고 모듈 업적 4개는 `reward: null`이라 영향이 없다(확인함).

## 4. 실행한 명령

```
git merge-base --is-ancestor 718d098 HEAD            # 1 → git checkout --detach 718d098
python3 tools/ci/pre_import_check.py --root .        # PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102
BOKO_GODOT_HOME=build/scratch/rb/home tools/ci/g --headless --path . --import    # exit 0
tools/development/auto_playcheck/run_p4_flow.sh --plan p6_kbd --headless        # PASS crash=0 … not_found=0
tools/development/auto_playcheck/run_p4_flow.sh --plan p6_full_kbd --headless   # FAIL not_found=1 (BUG-0072 재현)
# 임시 계획(worktree만 — 끝에 되돌림). 공통 --headless --module-root res://modules --out build/scratch/rb/runs/<이름>
run_p4_flow.sh --plan rb_screens_kbd --save worlds_done:all   # screens3 PASS (not_found=0)
run_p4_flow.sh --plan rb_newgame_kbd --save empty             # newgame5 FAIL log_error=2 not_found=1 (RB-05 · RB-01)
run_p4_flow.sh --plan rb_break_kbd   --save worlds_done:all   # break1 FAIL not_found=4 (RB-01)
run_p4_flow.sh --plan rb_card_break  --save empty             # cardbreak FAIL mismatch=1 (RB-02)
run_p4_flow.sh --plan rb_controls_kbd --save empty            # controls2 FAIL not_found=1 (RB-06) · controls3 stuck(설계 — 3절)
# 변이(스크립트는 저장소 밖 임시 폴더): 하나 바꿈 → 그 suite만 → git checkout
BOKO_GODOT_HOME=build/scratch/rb/home tools/ci/run_tests.sh --report-dir res://build/scratch/rb/mut/<m> --timeout 900 --add <suite>
#   m1 test_character_status_screen 2 fail · m2 test_learning_guide 1 · m3 test_hub_bells 2 · m4 test_break_reminder 0(!) · m5 test_parent_corner 2 · m6 test_seven_items_persist 9
BOKO_GODOT_HOME=build/scratch/rb/home tools/ci/to 60 tools/ci/g --headless --path . --script res://build/scratch/rb/tmp/rb_sc.gd   # RB-04 엔진 확인
git checkout -- tools/development/auto_playcheck/p4_flow.gd tools/development/auto_playcheck/p6_plans.gd
git status    # HEAD detached at 718d098 · nothing to commit, working tree clean
```

임시로 넓힌 도구(모두 되돌림):

- `p4_flow.gd`
  - `kbd_press`와 `key`에 `repeat` · `until`을 더했다.
  - `kbd_press` 끝에 초점 주인 기록(`RB_FOCUS` 줄과 `rb_focus_after` 사건)을 남겼다.
  - 걸음에 `soft`(실패해도 다음 걸음으로)를 더했다.
- `p6_plans.gd`: 위 계획 5개를 더했다. `rb_newgame_kbd`는 `P4Worlds.world_plan(1)`을 다음과 같이 바꾼다.
  - `Tile_*`는 `kbd_tile`로
  - 「Skip」은 Esc로
  - 대화 「Next」는 Enter 반복으로
  - 그 밖의 클릭은 `kbd_press`로
  - 보상 뒤에는 `reward_idle`을 기다린다

## 5. unverified

- RB-02의 코치 말풍선 쪽(같은 경로로 추정).
- RB-04가 화면에 실제로 그려지는 모습(코드와 엔진 속성으로는 확실 — 창 확인 필요).
- RB-05에서 처리되지 않은 Enter가 다른 동작을 일으키지 않는다는 판단(엔진 입력 순서 근거).
- 보코 상태 「벗기」와 `_blocked` 거절 뒤 초점(BUG-0072와 같은 꼴로 추정 — 돌리지 않음).
- N-PC-04 시점 돌려 보기가 설정 화면에 남아 있는지.
- `player_controller.gd` 구름 팝이 움직임 줄이기를 보는지(P6 변경 여부 미확인).

### 창 확인 필요

- RB-04 글 쪽 초점 표시.
- N-AX-03: 3D 위 포커스 링(보통 모드 바깥 링만).
- 🔊 읽어 주기: headless에는 목소리가 없어 단추가 숨는다. 보이기, 누르면 멈추기, 창을 떠나면 멈추기는 창에서 확인해야 한다.
- 고대비 × 큰 글자 × xx × Compact를 실제로 그린 모습(숫자는 D H13이 봄).
- 꾸미기 23종의 3D 모양(IP 확인, 7절).

## 6. 이미 아는 결함과 견줌

- BUG-0064, BUG-0070, BUG-0071, BUG-0073은 다시 보고하지 않는다.
- BUG-0072: RB-01은 원인(UIManager 모달 닫기)과 화면(메인·설정·월드맵·배움 노트, 쉬어 가기가 뜨는 모든 곳)이 달라 더 넓다. 보코 상태 「이미 입은 것 Enter」는 넓지 않았다(초점 유지).
- BUG-0074: RB-04는 다른 종류(ScrollContainer Tab 정지점)이고, H13이 구조적으로 빼 둔 종류라 더 넓다.

## 7. 독자 IP와 문구 — 사람 확인 목록

| 대상 | 무엇을 볼지 |
|---|---|
| `core.cos.hat_straw` 밀짚 챙모자 / Straw Sunhat | 붉은 띠를 두른 밀짚모자 모양이면 유명 만화 주인공의 상징과 닮을 수 있다 — 3D 모양 확인 |
| W3 꾸미기 「버섯 모자」 버섯 모자 / Mushroom Cap | 빨간 갓에 흰 점이면 유명 게임 캐릭터와 닮는다 — 색·무늬 확인 |
| `core.cos.acc_tangly` 탱글이 구름친구 / Tangly Buddy | 타고 다니는 노란 구름(유명 만화의 구름)과 닮지 않았는지 — 모양 확인 |
| `core.cos.hat_crown` 블록바람 왕관 · W4 꾸미기 우주 헬멧 / Bubble Helmet · W2 꾸미기 톱니 헬멧 | 일반 낱말 — 모양만 확인 |
| `core.ach.three_stars_20` 효율 장인 / Efficiency Pro | 8~12세에게는 어른 업무 말투 — 톤 판단 |
| `core.ach.retry_15` 오뚝이 / Never Give Up · `retry_3` 다시 일어서기 | 실패 횟수를 드러내지 않고 긍정으로 쓰였는지(F10) — 문장은 "다시 도전해서 n번 해냈어!"로 괜찮아 보임 |
| `space_adventure.ach.world_complete.desc` en "…stage." | 다른 3개 월드는 "!"로 끝남 — 구두점 통일 |
| 과정 도장 3종 해요체(RB-08) | 정본 WF-13 · GAME_DESIGN §7.2 ④ 말투 결정 |
| 업적 이름 2개(RB-07) | 이름과 조건 중 어느 쪽을 고칠지 결정 |

글로 확인한 것은 다음과 같다. 꾸미기 23개 = Core 19 + 월드 보상 모자 4이고, 업적 25개 = Core 21 + 월드 완료 4다. 등록상표 낱말, 결제·광고 낱말, 실패 압박 문장은 없었다. 아이에게 보이는 업적 설명은 모두 반말 "~했어!"로 같았다.
