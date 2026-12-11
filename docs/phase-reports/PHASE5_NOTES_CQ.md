# Phase 5 메모 — P5-CQ 단계 2 병합 준비(콘텐츠 세 월드 → 동결 Core 위 병합용 가지 · 콘텐츠 요청 CQ-1~CQ-4) (작업자 메모, 정본 아님)

- 작업자: P5-CQ(Queen 호출, 2026-12-12) · 기준 = main `eab0094`(Core 0.2.0 동결 후보 — D-099) · **push·main 병합 안 함**(Queen 몫).
- 읽은 것: `PHASE5_NOTES_I0.md` 3절(CQ-1~CQ-4) · BRIEF D-098·D-099 · MODULE_SYSTEM 10.3절(G-1) · `PHASE4_STEP2_BRIEF.md` 2·3절 · 세 콘텐츠 메모 `PHASE5_NOTES_C2.md`·`C3.md`·`C4.md`(이 가지에 그대로 옮김).
- 옮긴 원본(엔진 대조·검증은 각 가지에서 끝 — 메모 그대로): W2 `worktree-agent-a4466781fd0ee9428` @ `1960546` · W3 `worktree-agent-a02bb4812b2da97c8` @ `746e6f9` · W4 `worktree-agent-ad75e42acc45c1bfc` @ `6b055a2`. 세 가지 모두 갈라진 점 = `807d3ea`, 그 뒤 main이 바꾼 파일과 겹침 0(`git diff --name-only 807d3ea main -- docs/game-design/worlds modules` = 없음).
- 계획 ID 없음. Core·tests·tools는 고치지 않았다.

## 1. 진행 표

| # | 일 | 상태 |
|---|---|---|
| 0 | 읽기 · 세 가지의 바뀐 파일 목록(`git diff --name-only main...<가지>`) | 끝 — 모듈 25 · 23 · 27, 모듈 밖 11 · 2 · 7 = 20(겹침 0) |
| 1 | `p5-w2-module`(eab0094 ←) — `modules/robo_factory/**`만 + CQ-1 | 끝 |
| 2 | `p5-w3-module`(p5-w2-module ←) — `modules/mystery_forest/**`만 + CQ-1 · CQ-2 | 끝 |
| 3 | `p5-w4-module`(p5-w3-module ←) — `modules/space_adventure/**`만 + CQ-1 · CQ-3 | 끝 |
| 4 | `p5-content-docs`(eab0094 ←) — 모듈 밖 20파일 + CQ 반영 짝 문서 + 이 메모 | 끝 |
| 5 | Godot 검증(`--import` · 검증기 FULL · 기준 해답 엔진 대조) | **"CI 끝" 대기** — 5절 |

## 2. 가지 (끝 커밋은 Queen 보고 줄에)

| 가지 | 부모 | 담은 것 | G-1(`tools/ci/check_core_untouched.sh <부모> <가지>`) |
|---|---|---|---|
| `p5-w2-module` | `eab0094` | `modules/robo_factory/**` 25파일 | `CORE_UNTOUCHED RESULT: PASS mode=add changed=25 violations=0 modules_added=robo_factory` |
| `p5-w3-module` | `p5-w2-module` | `modules/mystery_forest/**` 23파일 | `CORE_UNTOUCHED RESULT: PASS mode=add changed=23 violations=0 modules_added=mystery_forest` |
| `p5-w4-module` | `p5-w3-module` | `modules/space_adventure/**` 27파일 | `CORE_UNTOUCHED RESULT: PASS mode=add changed=27 violations=0 modules_added=space_adventure` |
| `p5-content-docs` | `eab0094` | 아래 3절 20파일 + CQ 반영 + 이 메모 | (문서 커밋 — G-1 대상 아님) |

- 모듈 가지마다 모듈 폴더 밖 줄 0(커밋 전 `git diff --cached --name-only`로 확인) · 더한 줄에 개인 경로 0 · 모듈 파일은 원본 가지 그대로 옮긴 뒤 CQ 수정만 얹었다(바뀐 파일은 4절).

## 3. 모듈 밖 파일 → `p5-content-docs` (빠짐없이 — 목록 = 세 가지의 `git diff --name-only main...<가지> | grep -v '^modules/'`)

| 원본 | 파일 | CQ 반영 |
|---|---|---|
| C2 | `docs/game-design/worlds/robo_factory.md` | 다시 생성(`w2_doc.py`) — v0.3.1 |
| C2 | `docs/game-design/worlds/sim/w2_stages.py` · `w2_build.py` · `w2_doc.py` · `w2_head.md` · `w2_tail.md` | 목표 칩 원본·생성·문서 줄(4.1절) |
| C2 | `docs/game-design/worlds/sim/w2_search.py` · `out/w2_baseline.json` · `out/w2_engine.json` · `out/w2_search.json` | 그대로(`w2_build.py`가 다시 쓴 `out/w2_baseline.json`은 바이트 같음) |
| C2 | `docs/phase-reports/PHASE5_NOTES_C2.md` | 그대로 |
| C3 | `docs/game-design/worlds/mystery_forest.md` | v0.3.2 — 목표 칩 표 · `fog_reveal`·연결 표시·원인 문장 = Core 0.2.0 |
| C3 | `docs/phase-reports/PHASE5_NOTES_C3.md` | 그대로 |
| C4 | `docs/game-design/worlds/space_adventure.md` | v0.3.1 — s11 목표 칩 · s06 '연료' 변수 · 탱글이 이름 키 |
| C4 | `docs/game-design/worlds/sim/README.md` · `gen_worlds.py` · `w4_verify.py` · `w4_search.py` · `out/w4_verify.json` | 그대로(`out/w4_verify.json`에는 이름표·문장이 없다 — 바뀔 것 없음) |
| C4 | `docs/phase-reports/PHASE5_NOTES_C4.md` | 그대로 |

- 확인: 문서 가지에 올린 20파일 목록 = 세 목록의 합(`diff` 0) · 각 파일 = 원본 가지의 내용(`git checkout <가지> -- <경로>`) 뒤 위 CQ 반영만.

## 4. 콘텐츠 요청 반영 (PHASE5_NOTES_I0 3절)

### 4.1 CQ-1 목표 칩 `label_key` — 16개

키 꼴 `<module_id>.stage.<id>.goal.<이름>`(text_limits `goal_label` — ko 30 / en 64 · 문장 규칙, UI_UX_SPEC 1.3절 「목표 요약」 행). 넣은 곳 = Queen이 정한 세 자리(모호하거나 거꾸로 읽히는 목표) — 보관 문구가 있는 것은 그대로.

| 스테이지 | 목표 | 키 꼬리 | ko | en | 근거 |
|---|---|---|---|---|---|
| W2 s04 | `activate_all device` | `goal.lamps` | 램프 모두 켜기 | Turn on every lamp | C2 CR-C2-2 보관 문구 |
| W2 s05 | `activate_all device`(+ `reach`는 기본) | `goal.robots` | 로봇 모두 켜기 | Turn on every robot | 〃 |
| W2 s06 | `activate_all device` | `goal.shelves` | 선반 상자 모두 켜기 | Turn on every shelf box | 〃 |
| W2 s07 | `activate_all device` | `goal.chargers` | 충전기 모두 켜기 | Turn on every charger | 〃 |
| W3 s03 | `collect_all gem` | `goal.gems` | 반딧불 보석 모으기 | Collect the glowgems | C3 CR-C3-1 보관 문구 |
| W3 s03 | `reach` | `goal.flag_keep_bridge` | 스위치는 누르지 말고 깃발까지 가기 | Reach the flag without pressing the switch | 덫이 칩에 보이게(N-CQ02) |
| W3 s05 | `reach` | `goal.flag_keep_bridge` | 〃 | 〃 | 〃 |
| W3 s07 | `collect_all gem` | `goal.gems` | 반딧불 보석 모으기 | Collect the glowgems | C3 보관 문구 |
| W3 s07 | `reach` | `goal.flag_keep_bridge` | 스위치는 누르지 말고 깃발까지 가기 | Reach the flag without pressing the switch | 덫 |
| W3 s08 | `deliver package → npc_1`(반디) | `goal.lantern` | 반디에게 등불 주기 | Give Bandi the lantern | C3 보관 문구 |
| W3 s09 | `collect_all gem` | `goal.gems` | 반딧불 보석 모으기 | Collect the glowgems | C3 보관 문구 |
| W3 s09 | `reach` | `goal.flag_keep_bridge` | 스위치는 누르지 말고 깃발까지 가기 | Reach the flag without pressing the switch | 덫 |
| W3 s10 | `collect_all gem` | `goal.gems` | 반딧불 보석 모으기 | Collect the glowgems | C3 보관 문구 |
| W3 s10 | `reach` | `goal.flag_keep_bridge` | 스위치는 누르지 말고 깃발까지 가기 | Reach the flag without pressing the switch | 덫 |
| W4 s11 | `entity_state lamp_1 off` | `goal.lamp_first` | 첫째 신호등은 꺼진 채로 두기 | Leave the first light off | 기본 "알맞게 바꾸기"가 거꾸로 읽힘(C4 N-C4-6 · CR-C4-8) |
| W4 s11 | `entity_state lamp_2 off` | `goal.lamp_second` | 둘째 신호등도 꺼진 채로 두기 | Leave the second light off | 〃 |

- 세계별: W2 4 · W3 10 · W4 2 = **16**. 로캘 키 수 W2 125 → 129 · W3 114 → 124 · W4 135 → 136(아래 CQ-3의 지운 키 1 포함).
- W2 스테이지 JSON은 생성물이라 원본을 고쳤다: `w2_stages.py` 목표 튜플 셋째 칸(칩 이름) → `w2_build.py goals()`가 `label_key`로 → `--write`. W3·W4 스테이지 JSON은 손 관리(정본 = 모듈 데이터)라 `label_key`만 넣었다(들여쓰기 2 왕복이 바이트 같은 것을 먼저 확인).

### 4.2 CQ-2 W3 `fog_reveal`

- 이름·뜻 확정(D-099) — 데이터 그대로: s03·s05·s07·s09·s10 `presentation.fog_reveal = ["switch_1", "bridge_1"]`, 두 id 모두 그 스테이지 엔티티(파이썬 점검 — 5절). 바꾼 것 없음.

### 4.3 CQ-3 W4 Core 키

- C4 CR-C4-3 · N-C4-9 · N-C4-10이 "Core에 생기면 바꾼다"고 한 두 자리를 바꿨다:
  - s06 미리 만든 변수 이름표 `core.var.preset_a`('칸 수') → **`core.var.fuel`**('연료' — GAME_DESIGN 8.5절이 W4 s06에 정한 키). `palette.preset_variables` 1 + 기준 해답 프로그램 선언 3 + `par` 해답 메모 1. 이름표는 실행 의미가 없다(ProgramValidator는 변수 id만 본다) — 별·해답 결과 불변. s06 힌트 1~3 문장의 '칸 수'/'Steps'를 '연료'/'Fuel'로(ko·en). s05·s07·s12의 '칸 수'는 그대로(그 스테이지 변수는 걸음 수).
  - 탱글이 NPC `name_key` `space_adventure.npc.npc_tangly.name` → **`core.npc.tangly.name`**, 안 쓰게 된 모듈 키를 ko·en에서 지움(`npc_tangly.idle.1` 대사 키는 모듈 키 그대로 — 월드 대사).
- 숫자 칩(`value_number`) = 새 블록 아님(D-099) — 데이터로 할 것 없음. `content_rules.json` W2~W4 행은 단계 3(tests 금지 — 넣지 않음).

### 4.4 CQ-4 `presentation` 키 · manifest

- 세 모듈 32 스테이지 모두 `presentation` 키 ⊆ {camera_preset, backdrop_scene, music, theme_override, fog_radius, fog_reveal}(Core `stage_rules.gd` 알려진 키 표와 같음) — 파이썬 점검 0건. 검증기 경고 수는 5절(Godot — 대기).
- `minimum_core_version` = `0.2.0` — 세 manifest 모두 이미 그 값(고친 것 없음).

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `bash tools/ci/check_core_untouched.sh eab0094 p5-w2-module` · `p5-w2-module p5-w3-module` · `p5-w3-module p5-w4-module` | 셋 다 PASS(2절 표식 줄) — git·파이썬만(Godot 아님) |
| `python3 -I tools/development/content/check_module_texts.py modules/<id>`(각 모듈 가지 끝) | robo_factory `PASS keys=129 violations=0` · mystery_forest `PASS keys=124 violations=0` · space_adventure `PASS keys=136 violations=0` |
| `PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --write` → `--check`(scratch 조립 트리 — 문서 가지 sim + W2 모듈) | `W2_BUILD RESULT: PASS stages=10 solutions=32 problems=0` · `out/w2_baseline.json` 바이트 같음 |
| `PYTHONDONTWRITEBYTECODE=1 python3 w2_doc.py` → `--check`(같은 조립 트리) | `W2_DOC RESULT: PASS` |
| presentation 키 · `fog_reveal` id · `minimum_core_version` 점검(scratch 파이썬) | `PRES_CHECK RESULT: PASS bad=0` |
| `python3 docs/_shared/review/r1/run_all.py > <로그> 2>&1 && echo ok`(문서 가지) | **`R1 FAIL: 1 findings (CRITICAL 0 / MAJOR 0 / MINOR 1)`** · `checks=192 passed=191` — LOC-AREA: 목표 칩 키 5곳(`robo_factory.md` 스테이지 JSON 4 · `space_adventure.md` s11 1)이 "DATA_MODEL 3.2절 모듈 키 꼴에 없음". 원인 = 단계 1.5가 키 꼴을 UI_UX_SPEC 1.3절·text_limits에만 넣고 DATA_MODEL 3.2절 표와 R1 `check_lockeys.py` `MOD_FORMS`에는 안 넣음 → **CR-CQ-1**(7절) |
| 같은 R1, `MOD_FORMS`에 한 줄(`stage\.[a-z0-9_]+\.goal\.[a-z0-9_]+`)을 **잠시** 넣고(확인 뒤 `git checkout`으로 되돌림 — 커밋 없음) | `checks=192 passed=192 findings=0` · `R1 ALL PASS` — 이 한 줄이면 0 |
| `python3 docs/_shared/review/r2/run_all.py > <로그> 2>&1 && echo ok` | 종료 0(`R2_OK`) — `r2/out/req_coverage.json`이 다시 쓰여 되돌림(Queen 소유) |
| Godot: `--import` · 검증기 CLI FULL(네 모듈) · 기준 해답 엔진 대조 | **"CI 끝" 대기 — 아직 돌리지 않음** |

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-CQ)

| # | 무엇 | 왜 |
|---|---|---|
| N-CQ01 | 칩 키 이름 = 뜻 이름(`goal.lamps` …) — C2 제안 꼴 `.goal.0`(번호) 대신 | 키 꼴 규칙(`<이름>` = 소문자·숫자·`_`) 안에서 읽는 사람이 어느 목표인지 안다 |
| N-CQ02 | W3 덫 문구를 **도착(`reach`) 목표**에 붙임 | 다리를 건너야 깃발에 닿는다 — 덫은 도착을 막는 것이고, 칩이 "무엇을 하지 말아야 하는지"(스위치)를 직접 말한다. 보석 목표는 C3 보관 문구 그대로 |
| N-CQ03 | W4 s11 두 칩을 "첫째·둘째"로 나눔 | 같은 문장 칩 둘은 겹쳐 보인다 — `lamp_1` x 4 · `lamp_2` x 9, 보코가 동쪽으로 가며 만나는 차례 |
| N-CQ04 | W4 s06 힌트 1~3 문장을 '연료'로 고침 | 변수 이름표가 바뀌어 블록에 '연료'가 보이므로(힌트가 '칸 수'를 말하면 어긋남) |
| N-CQ05 | W2 생성기(`w2_stages.py`·`w2_build.py`·`w2_doc.py`)를 문서 가지에서 고침 | W2 스테이지 JSON은 생성물 — 원본을 같이 고쳐야 `w2_build.py --check`가 맞는다. 이 점검은 W2 모듈 가지와 문서 가지가 **둘 다 main에 들어간 뒤**에만 돈다(문서 가지 혼자는 `modules/robo_factory` 없음) |
| N-CQ06 | 짝 문서 판 올림: W2 v0.3.1 · W3 v0.3.2 · W4 v0.3.1(변경 이력 한 줄씩) | 데이터 정본(모듈)과 짝 문서를 같은 상태로 |

## 7. Core 요청

- **CR-CQ-1(정본 동기화 — DATA_MODEL 3.2절 표 · R1 `docs/_shared/review/r1/check_lockeys.py`, Queen 소유)**: 모듈 키 꼴 `<module_id>.stage.<local_id>.goal.<name>`(목표 칩 `label_key` — DATA_MODEL 7.5절 · UI_UX_SPEC 1.3절 · text_limits `goal_label`)이 DATA_MODEL 3.2절 모듈 키 표와 R1 `MOD_FORMS`에 없다 → 콘텐츠 짝 문서가 실제 키를 적으면 R1 LOC-AREA(MINOR). 제안: 3.2절 표에 행 하나(`<module_id>.stage.<local_id>.goal.<name>` · 목표 칩 문장(선택 — 목표 `label_key`가 부를 때만) · 예 `robo_factory.stage.s04.goal.lamps`) + `MOD_FORMS`에 `r"stage\.[a-z0-9_]+\.goal\.[a-z0-9_]+"` 한 줄(잠시 넣어 R1 0 확인 — 5절). 문서 가지는 이 판정을 피하려고 문서를 바꾸지 않았다(W2 짝 문서는 스테이지 JSON 전체를 싣는 생성물이라 피할 수도 없다).
- 참고 하나: Core 기본 요약 `core.goal.resource_at_least.summary` "연료 넉넉히 남기기"는 양을 말하지 않는다 — W4 s06(꼭 2)처럼 딱 맞는 판에서 모호할 수 있다. 자리표시자(`{amount}`)를 받는 Core 문장이 생기면 모든 월드가 데이터 없이 맞는다(Core PATCH 후보 — Queen 판단, 아래 Q-CQ-2).

## 8. Queen 결정 요청

- **Q-CQ-1** W3 덫 칩 문구 "스위치는 누르지 말고 깃발까지 가기 / Reach the flag without pressing the switch"(도착 목표 — N-CQ02) 승인. 바꾸면 ko·en 두 줄.
- **Q-CQ-2** W4 s06 `resource_at_least fuel 2` 칩은 Queen 목록 밖이라 넣지 않았다(기본 "연료 넉넉히 남기기"). 모듈 칩 "연료 2 이상 남기기 / Keep at least 2 fuel"을 이번 PR에 넣을지, Core 문장(7절)로 할지, 그대로 둘지.
- **Q-CQ-3** s06 변수 이름 '연료'(GAME_DESIGN 8.5절)와 실제 연료 자원(목표·연료 전지)이 같은 낱말 — "그 비행에 쓸 연료"로 이야기는 맞지만 아이가 둘을 헷갈릴 수 있다(사람 확인). 되돌리면 `core.var.preset_a`와 힌트 3줄.
- **Q-CQ-4** 병합 순서: `p5-w2-module` → `p5-w3-module` → `p5-w4-module`(해금 사슬 세트 검사) 뒤 `p5-content-docs`(문서 가지는 모듈 가지와 파일이 겹치지 않는다 — 어느 때 넣어도 충돌 없음, 단 W2 생성기 `--check`는 둘 다 들어간 뒤). 병합마다 `check_core_untouched.json` 한 줄은 Queen.
- **Q-CQ-5** R1: 문서 가지는 지금 LOC-AREA MINOR 1건(7절 CR-CQ-1 — 정본 표·R1 표의 빈칸)으로 R1 종료 1이다. 문서 가지 병합 전에 CR-CQ-1(DATA_MODEL 3.2절 행 + `MOD_FORMS` 한 줄)을 Queen이 같은 문서 커밋에 넣으면 0이 된다(확인함). 내가 넣기를 원하면 지시 주세요 — 소유 밖이라 넣지 않았다.
