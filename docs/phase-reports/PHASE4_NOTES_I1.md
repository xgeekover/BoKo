# Phase 4 메모 — P4-I1 단계 4-1 통합 수정 (단계 3 병합 뒤 main을 녹색으로) (작업자 메모, 정본 아님)

> **병합 가능 지점 = `8e8b5a1`**(main b17cdff 병합 뒤 — 묶음 A~E · CR 전부) — 끝 run **`20261208T133511Z-8e8b5a1-skg5`**(`--phase 4`, 깨끗한 트리): C6 `1385 test cases |
> 0 errors | 0 failures | 0 orphans` · `required_tests.json` failed = [] · C6 로그 `PENDING` 0 · V·M1~M7·S1·L1·T1·PI·R2·R4·R5·G1 PASS · R1 missing 3(IT-LO-02 · SCN-04 · SCN-05 =
> P4-I2 몫 — MT-080·MT-188은 실행·통과) · R3 not_executed 9(창 모드)뿐 → **끝 조건 충족**. 그 앞 `45db9f5`(D 예열 전)도 같은 판정(run `20261208T132141Z-45db9f5-az2h`).
> 이 뒤 커밋은 이 메모 줄뿐. 창 모드 = 화면 잠김 → 창 실행 대기.

> 지시: Queen → P4-I1(2026-12-08) + 도중 Queen 알림(main b17cdff 병합 · **CR-K8** 추가). 읽은 것: `PHASE4_STEP4_BRIEF.md` §1 전체 · `PHASE4_STEP2_BRIEF.md` §2·§3 ·
> `docs/_shared/BRIEF.md` D-084(D-071~D-083 훑음) · `PHASE4_NOTES_U.md` §4·§6·§9·§10 · `PHASE4_NOTES_G.md`(N-G08·N-G10 · `tests/support/p4_shell.gd`) ·
> `PHASE4_NOTES_H.md`(진입 흐름 · N-H12·N-H14 · CR-H4 · §10) · `PHASE4_NOTES_R.md`(N-R05·N-R06·N-R08 · Q-R1) · `PHASE4_NOTES_D.md`(AUTO-P4-01 · 창 지킴이) ·
> `PHASE4_NOTES_C.md` §8 변경 요청 2 · `PHASE4_NOTES_K.md` CR-K8.
> 기준 커밋 `e70dc6d`(`git merge-base --is-ancestor e70dc6d HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4i1/`. 계획 ID 없음.

## 1. 진행

| 단계 | 상태 | 커밋 |
|---|---|---|
| 0. 시작 확인 · 기준 CI | 완료 | run `20261208T125353Z-e70dc6d-ojru` — §2 |
| A 첫 실행 · B 안내 카드 · C 허브 화면 배치 · E PENDING OFF-2 | 완료 | `5126d62` — §3 |
| CR-U1 · CR-U2 | 완료 | `8508162` — §5 |
| text_limits 범주(CR-U3 · CR-H4 · P4-C) · UI_UX_SPEC §1.3·§9.3 | 완료 | `6049a28` — §5 |
| main 병합(b17cdff — P4-K 3차, Queen 지시) | 완료(충돌 0) | `3925413` |
| CR-K8(Queen 추가) | 완료 | `45db9f5` — §5 |
| D LK-T02 원인 · 측정 전 예열 | 완료 | 이 메모와 같은 커밋 — §4 |
| 끝 CI · 창 모드 · 보고 | 완료(창 = 화면 잠김 → 창 실행 대기) | §7 |

## 2. 기준 CI — run `20261208T125353Z-e70dc6d-ojru`(`--phase 4`, `e70dc6d`, 깨끗한 트리)

`CI_VERDICT RESULT: FAIL failed_checks=5` = V2·V5·V7(C6 실패 · SCRIPT ERROR 4 = ES 시험의 null) · R1 `required=645 missing=5`(IT-LO-02 · MT-080 · MT-188 · SCN-04 · SCN-05) ·
R3 `not_executed=9`(창 모드) `failed=13`. C6 `1378 test cases | 4 errors | 34 failures`. 그 밖(V3·V6·V11·PI·L1·T1·M1~M7·S1·R2·R4·R5·G1) PASS.

- **브리프 표와 대조**: R3 failed 13 = SD-T26 · IT-SL-02 · LK-T01 · LK-T03 · LK-T07 · MT-150 · IT-LO-01 · IT-LO-04 · ES-T03 · ES-T10 · ES-T14 · UX-A01 · UX-A02 — 표 그대로.
  ID 없는 실패 = 불러오기 안내 1회 · 메인 메뉴 배경 섬 · playcheck 계약 · AUTO-P4-01 e2e 2 · AUTO-UXH H02·H13 실제 화면(표의 C "(+ AUTO-UXH H13)").
- **다른 점 1개**: **LK-T02는 이 실행에서 통과**(`objects=[10476 ×10]`) — 브리프의 "어느 회차에 −1"은 자연 실행에서 다시 나오지 않았다(시점에 달림 — §4에서 만들어 냄).
- PENDING 줄: `LK_T07 PENDING OFF-2 no off-screen NPC in the W1 hub (npcs=3 …)` 1줄(브리프 E 그대로).

## 3. 묶음별 원인 · 고친 곳

| 묶음 | 원인(한 줄) | 고친 곳 | 구분 |
|---|---|---|---|
| A 첫 실행 | 화면 표에 `first_run`이 올라(P4-U) 저장 없는 셸 = 메인 메뉴 위 첫 실행 화면(OD-21·WF-01 — 제품이 맞다), 시험은 "맨 위 = main_menu" 기대 | `tests/integration/app/shell_fixture.gd` 기본 = "첫 실행을 마친 저장"(진행 없음 + `ui_state.tutorial_done = true` — `GameManager.is_first_run()` 둘째 조건, DATA_MODEL §12.3)을 부팅 전 저장소에(넘긴 저장소도 저장 문서가 없을 때만) · 빈 저장 = overrides `"first_run": true` · 도구 셸 `tools/development/auto_playcheck/p4_main.gd` `--save=first_run_done`(기본)·`empty` + 런처 `run_p4_flow.sh --save` | 시험 준비 |
| A 남은 셋 | ① 손상 저장(되살릴 사본 없음) = 새 저장 = 첫 실행 → 제품이 first_run 위에 안내 모달 ② IT-SL-02는 조립한 서비스를 셸에 넘김(기본 저장 대상 아님) — P1 변형 흐름에 허브가 없어 첫 진입 기록이 없다 ③ 첫 실행 흐름 시험은 빈 저장이 필요 | ① `test_boot_shell.gd` 불러오기 안내 시험의 스택 기대에 first_run(판정 = 토스트 0 · 모달 하나 · 한 번 — 그대로) ② `test_save_load_flow.gd` `_first_run()`이 허브 자리에서 `ProgressionService.mark_world_entered`(P4 허브가 첫 진입에 부르는 같은 공개 경로) ③ `test_module_registry_flow.gd` 첫 실행 시험 = `"first_run": true` + 맨 위 first_run을 조건 없이 단언(강화) | 시험 준비 |
| B 안내 카드 | 허브 첫 진입 기록이 생겨(P4-H) s01 퍼즐에 새 블록 카드(→ 튜토리얼)가 뜨고(Q-R1) 시험의 Esc가 그 카드를 닫음(Esc = 맨 위 덮개 닫기 — 제품이 맞다). ES-T10 허브 행도 같은 꼴 — 첫 진입 오프닝 컷신이 맨 위, Esc = 건너뛰기(WF-01 §3) | `tests/support/p4_shell.gd` `mark_stage_guides_seen(stage_id)`(제품이 안내를 닫을 때 남기는 같은 기록 — `mark_seen` block 팔레트 전부 · tip `tutorial:<stage>` · `step_mode`) → `test_execution_safety.gd` `_w1_puzzle` · ES-T10 허브 행 = 이 섬에 이미 들어온 아이(`mark_world_entered`) | 시험 준비 |
| C 허브 화면 배치 | H의 HUD·대화 단추가 UI 아이콘 SVG(96 px — P4-U 아이콘 묶음 `svg/scale 2.0`)를 너비 상한 없이 달아 단추가 아이콘 높이로 커짐(≡ 112×118 → 미션 추적 카드와 겹침 · 「다음」 190×118 · 「건너뛰기」 233×118) + 대화 띠 1440 고정 폭이 Compact(논리 1280)에서 화면 밖(x = −80) | `presentation/hud/explore_hud.gd` ≡·✕ = 64×64 + `icon_max_width` 40(UX-R07) · `presentation/hud/dialogue_box.gd` 「다음」 200×80(UX-R08 주 행동) · 단추 아이콘 40 · 띠 폭 = min(1440, 화면 − 2×16) 가운데(크기 바뀌면 다시). 고친 뒤 ≡ 64×64(카드와 28 px) · 「다음」 200×80 · 「건너뛰기」 177×64 · Compact 띠 x 16~1264 | **제품** |
| D LK-T02 | 앞 시험이 남긴 SceneTree 타이머(퍼즐 성공 배너 → 보상 1.2 s)가 측정 회차 사이에 울려 풀림 → 그 회차부터 object_count 정확히 −1(§4) | `test_scene_transition_leaks.gd` LK-T02 측정 전 예열(`UiTokens.BANNER_SEC` + 0.3 s) — 기준·허용 오차 그대로 · 제품 쪽은 변경 요청 CR-I1-1 | 시험 준비 |
| E PENDING OFF-2 | 시험 허브가 첫 진입 → 오프닝 컷신(카메라가 하늘에서 섬 전체 · 컷신 동안 NPC 모두 돈다 — 설계)이라 시야 밖 NPC 상황이 없었다 | `test_scene_transition_leaks.gd` LK-T07: 오프닝을 본 아이(`mark_world_entered`)로 들어가 생성 지점(북쪽을 봄 — 솔 할머니 등 뒤) · 두 규칙(OFF-1·OFF-2)이 다 생겼으니 PENDING 갈래를 지우고 늘 단언(시야 밖·안 NPC 둘 다 있어야 함 — 없으면 실패) | 시험 준비(강화) |

- **변이 점검**(진단 사본 `build/scratch/p4i1/wt2` — 고장 → 해당 suite → 되돌림): SceneManager 콘텐츠 알림 끔 → 출발점 시험·퍼즐 일시정지 시험 실패 · replay args 비움 → 다시 보기 시험 실패 ·
  허브 화면 밖 NPC 처리 중지 끔 → LK-T07만 실패. 묶음 A·B·C·E의 고장(되돌림)은 기준 CI 실패 그 자체.

## 4. D — LK-T02(원인 찾음 · 측정 전 예열 — 허용 오차 없음)

- **재현**: 자연 실행에서는 다시 안 났다 — 기준 CI·끝 전 CI(`[10357 ×10]`)·단독 반복(지금 코드 ×10 · c0d4981 사본 ×7)·`coding`→`scene` 순서 ×2·통합 전체 ×1 모두 10회 같음.
  진단 시험(`build/scratch/p4i1/wt2/tests/diag/test_diag_lk.gd` — 커밋 안 함)으로 **같은 꼴을 만들어 냈다**: 퍼즐 성공(실행 끝) → 허브로 떠남 → 곧바로 허브↔퍼즐 22회 =
  `objects 3603 ×17 → 3602 ×5`(1.19 s 회차부터 **정확히 1**, nodes 523 그대로) · 같은 준비 + 측정 전 1.5 s 기다림 = 22회 모두 3624.
- **원인**: `CodingEditorScreen._on_run_finished`가 성공 배너 뒤 보상을 `get_tree().create_timer(UiTokens.BANNER_SEC = 1.2 s)`로 건다 — **SceneTree 타이머라 퍼즐 화면이 사라져도
  1.2 s 동안 남고, 울리면 풀린다**(객체 1, 노드 0). `Performance.OBJECT_COUNT`는 프로세스 전체 값이라 앞 시험(C6 차례 = 바로 앞 `tests/integration/coding/*` — ES-T13·T14 등
  성공 실행)이 남긴 그 타이머가 LK-T02 1회차 측정 뒤에 울리면 그 회차부터 −1. **대조 실험**: 같은 사본에서 그 줄만 화면 자식 Timer 노드로 바꾸면 −1이 사라짐(되돌림).
  측정 대상(허브↔퍼즐 순환) 자신의 누수가 아니라 **다른 시험이 남긴 정당한 일회성 지연 해제**. (g9b1 실행의 −1 그 자체는 다시 볼 수 없어 같은 객체였다고 단정하지는 않는다 —
  제품에서 트리에 거는 지연 해제는 이것 하나뿐이고 꼴(객체만 정확히 1)이 같다.)
- **처리(브리프 D — 측정 전 안정화)**: LK-T02 맨 앞에 예열 = `UiTokens.BANNER_SEC` + 0.3 s 기다린 뒤 P4 셸을 연다(앞 시험의 트리 타이머가 측정 창 밖에서 울리게).
  판정 기준 "2회차부터 1회차와 같음"은 그대로 · 허용 오차 없음 · 시험 시간 +1.5 s.
- **제품 쪽 제안 = CR-I1-1**(§8).

## 5. CR(같이 처리)

| # | 한 것 | 시험 |
|---|---|---|
| CR-U1 | **제품**: GameManager 보조 흐름 요청 `replay_world_intro`(인수 world_id — 전이표 행 `replay_world_intro` = WORLD_MAP): T6과 같은 입구 검사(`_world_check` — 코드 그대로) → `no_intro`(world.json `hub.intro_cutscene` 없음) · `not_entered`(첫 진입 기록 없음) → `Route.hub(world_id)` + args `{play_cutscene: <intro>}` · reason `replay_world_intro`. 허브(P4-H)는 이 args면 진행을 바꾸지 않고 그 컷신을 튼다. 월드맵 「이야기 보기」 단추(`has_method`)가 이것으로 켜진다 — 화면 코드는 고치지 않았다 | 전이표 행렬(`test_game_manager.gd` REQUEST_CALLS += replay) · 단위 1(no_intro · not_entered · world_locked · world_unknown · 거절 = 경로 0 · 받으면 HUB+args · HUB에서 bad_transition) · 실제 셸 2(`tests/integration/app/test_p4_shell_wiring.gd`: 월드맵 단추 → 허브 오프닝 재생 · 첫 진입 기록 그대로 / 안 들어간 섬 = 단추 없음 + not_entered) |
| CR-U2 | **제품**: `SceneManager.setup`에서 `ui.set_content_provider(get_current_content)` → 허브 일시정지 「🏠 출발점으로」가 보인다 | 실제 셸 2(허브: 계속하기 바로 아래 · 누르면 생성 지점 · 메뉴 닫힘 · 트리 재개 / 퍼즐: 없음) |
| CR-U3·CR-H4·P4-C | `tools/development/text_limits.json`: 한 줄 안내(line) 범주에 `^core\.unlock\.` · `^core\.ui\.hub\.(find_npc\|talk\|use\|controls\|mission_progress)$`(단추 키 `core.ui.hub.world_map`·`coins`는 버튼 범주 그대로 — 넓은 `^core\.ui\.hub\.` 행은 단추 상한 6을 30으로 풀어 버리므로 쓰지 않음) · 모듈 키(`core.`로 시작하지 않는 `<module_id>.…`) **§1.3에 있는 요소만**: 스테이지 제목 `stage_title` 12/28 · 미션 한 줄 briefing = `summary` 30/64 · NPC 대사 말풍선 `npc_line` 40/90(mission intro·outro · npc idle·board_line — N-I1-04) · 힌트 한 단계 `hint` 50/110. UI_UX_SPEC §1.3 두 행 · §9.3 L-3 한 줄 | `test_text_limits.gd`(꼴 · 범주 이름 겹침 없음) · UX-A07 통과 · W1 147키 중 84키 · 견본 W2 22키 중 13키가 새 범주 — 상한 넘음 0(`build/scratch/p4i1/check_limits.py`) |
| CR-G2 | 확인만: 허브 args `anchor` = 그 마커 앞 `ANCHOR_STAND_OFF` 1.6 m에서 마커를 봄(P4-H `world_hub_controller.gd`) · `test_w1_hub.gd` `test_arrival_anchor_places_boko_in_front_of_the_npc` 통과 | — |
| **CR-K8**(Queen 추가) | **제품**: `SceneManager.check_hub_entry` scene_rules 오류 args에 프로브 rule_issues 중 **첫 하위 씬 위반**의 `instance_path`·`instance_of`(진입 씬 자신의 위반뿐이면 키 없음, codes는 전부 차례대로 — N-I1-05) → GameManager T18이 args를 복사해 REF_ENTRY_SCENE_FAILED details로 | 입구 probe 갈래(`test_module_registry_flow.gd` — FakeModuleProbe 위반 둘: codes 차례 · instance_path PropA · instance_of / 자기 위반뿐 = 키 없음). **기존 시험이 이 값을 받는지**: K의 MT-192 ①(`test_scene_security_flow.gd` — K 소유, 손대지 않음)은 reason·codes만 단언(값을 보지 않음) — 진단 사본에서 실제 GodotModuleProbe 경로의 details를 찍으면 `nested_exec` = `instance_path "PropA"` · `instance_of "…/nested_exec/scenes/props/prop.tscn"`가 실려 온다(MT-188 `exec_world` = 진입 씬 자신의 위반뿐 → 키 없음). MT-080·MT-188·MT-192 통과 |

### 5.1 §1.3에 없는 모듈 요소 — 제안 값(Queen 확인 뒤 반영, 지금 표에 넣지 않음)

P4-C `check_module_texts.py` RULES 값 그대로(W1·견본 W2 모두 이 값으로 PASS — PHASE4_NOTES_C):

| 모듈 키 꼬리 | 요소 | 제안 ko/en · 문장 규칙 | 근거(가장 가까운 §1.3 행) |
|---|---|---|---|
| `world.name` · `mission.<id>.title` · `ach.<id>.name` | 섬 이름 · 미션 제목 · 업적 이름 | 12/28 · 아니오 | 스테이지 제목 |
| `world.description` · `world.tagline` · `obj.<id>.title`·`desc` · `ach`·`cos.<id>.desc` | 섬 소개 · 학습 목표 · 업적·꾸미기 설명 | 30/64 · 예 | 미션 한 줄 / 목표 요약 |
| `stage.<id>.success` · `stage.<id>.new_block` · `tutorial.<stage>.<n>` · `cutscene.<script>.<n>` | 성공 한마디 · 새 블록 카드 맥락 · 튜토리얼 말풍선 · 컷신 자막 | 40/90 · 예 | NPC 대사 말풍선 |
| `npc.<id>.name` · `cos.<id>.name` | NPC·꾸미기 이름 | 8/18 · 아니오 | 블록 이름 |

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-I1)

- **N-I1-01** 셸 기본 저장 = 진행 없는 저장 + `ui_state.tutorial_done = true`. 제품의 첫 실행 끝은 허브 첫 진입 기록(진행)이 생기는 꼴이지만 그 꼴이면 메인 메뉴에 「이어하기」가 생겨
  P1~P3 셸 시험의 메인 메뉴 모양이 바뀐다 → is_first_run의 둘째 조건(DATA_MODEL §12.3 정의 필드)만 세운다. 제품 코드는 아직 `tutorial_done`을 쓰지 않는다(정의 그대로 — 어긋남 없음).
- **N-I1-02** 넘긴 저장소에도 기본 저장을 둔다 — 저장 문서(PRIMARY·BACKUP·TEMP)가 하나도 없을 때만(손상·견본·다시 조립은 그대로). InMemory = `put_text`(저장소 기록 `ops`에 남지 않음 —
  SD-T26 held의 "쓰기 0" 판정 그대로), FileSaveStorage = 제품 쓰기(`FP_ABSENT`). `"services"`를 넘긴 시험은 건드리지 않는다. 도구 셸(p4_main)은 격리 HOME의 `user://`에 같은 저장.
- **N-I1-03** 안내 본 기록 = 제품이 안내를 닫을 때 쓰는 공개 경로(`ProgressionService.mark_seen` block·tip)로 퍼즐 전에 남김(저장 문서를 손으로 꾸미지 않음). "이미 들어온 아이" =
  `mark_world_entered`(허브가 첫 진입에 부르는 같은 경로).
- **N-I1-04** NPC 대사 말풍선 행(§1.3 키 예 `.intro.<n>`)을 outro·idle·board_line에도 적용 — 같은 화면 요소(대화 말풍선 하나)로 읽었다. Queen이 따로 두라면 그 셋을 §5.1 표로 옮긴다.
- **N-I1-05** CR-K8 "첫 위반" = rule_issues 차례에서 **instance_path가 있는 첫 위반**(첫 위반이 진입 씬 자신이면 그 뒤 하위 씬 위반의 자리) — codes는 전부 그대로.
- **N-I1-06** `replay_world_intro`와 실패 코드 `no_intro`·`not_entered`는 새 이름(정본에 다시 보기 흐름 요청이 없다 — CR-U1 제안 그대로) → 단계 6 ARCHITECTURE §5.14.2 "보조" 줄.
- **N-I1-07** 대화 「다음」 = 200×80(UX-R08 주 행동) — WF-04의 176×72와 다르다(기준을 따름). WF-04 크기 줄 정정 = 단계 6.
- **N-I1-08** LK-T07의 PENDING 갈래를 지우고 늘 단언(강화) — 두 처리 중지 규칙이 다 있으니 "규칙 없음"을 보고 줄로 남길 까닭이 없다(N-G08의 끝).

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor e70dc6d HEAD` | 참 |
| `tools/ci/run_ci.sh --phase 4`(e70dc6d — 기준) | §2 |
| `run_tests.sh --add test_execution_safety.gd`(B 뒤) | `12 test cases \| 0 errors \| 0 failures` |
| `run_tests.sh --add test_scene_transition_leaks.gd`(E 뒤) | `7 \| 0 failures` · PENDING 0 |
| `run_tests.sh --add test_playcheck_contract · test_auto_p4_01 · test_uxh_check · test_screen_hit_areas · test_localization_screens · test_main_menu_layout` | `24 \| 0 failures`(AUTO-P4-01 e2e 깨끗한 실행 5.9 s · 고장 5종 48.9 s — 전에는 메인 메뉴 기다림 60 s씩) |
| `run_tests.sh --add test_game_manager · test_p4_shell_wiring · test_world_map_screen · test_pause_p4` | `35 \| 0 failures` |
| `run_tests.sh --add tests/integration/module --add tests/module/test_security.gd`(main 병합 + CR-K8 뒤) | `56 \| 0 failures`(MT-080 · MT-188 · MT-192 · 입구 probe 갈래 통과) |
| `run_tests.sh --add test_text_limits.gd --add test_puzzle_translation_keys.gd` | `3 \| 0 failures` |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 0(`R1 ALL PASS` 192/192) · 0(`r2/out/text_length.json` 변경은 되돌림) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/p4i1/planned.json` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| **`tools/ci/run_ci.sh --phase 4`(`45db9f5`, 깨끗한 트리)** | run **`20261208T132141Z-45db9f5-az2h`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = R1 `required=645 missing=3`(IT-LO-02 · SCN-04 · SCN-05) · R3 `not_executed=9 failed=0`. C6 `1385 test cases \| 0 errors \| 0 failures \| 0 orphans`(C6 630.7 s — 기준 943.3 s) · PENDING 0 · `LK_T02 objects=[10357 ×10]` · V1~V11·PI·L1·T1·M1~M7·S1·R2·R4·R5·G1 PASS |
| `run_tests.sh --add test_scene_transition_leaks.gd`(D 예열 뒤) | `7 \| 0 failures` |
| 끝 CI(D 예열 + 메모 커밋) | §7.1 |
| 창 모드 `run_ci.sh --phase 4 --windowed` | **돌리지 않음 — 창 실행 대기**: `ioreg -n Root -d1` = `CGSSessionScreenIsLocked=Yes`(시작·끝 두 번 확인) — 브리프 지시대로 |

### 7.1 끝 CI

- `tools/ci/run_ci.sh --phase 4`(커밋 `8e8b5a1`, 깨끗한 트리) → run **`20261208T133511Z-8e8b5a1-skg5`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = R1 `required=645
  missing=3`(IT-LO-02 · SCN-04 · SCN-05 — P4-I2) · R3 `not_executed=9 failed=0`(창 모드 9)뿐. C6 `1385 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`
  (629.8 s) · `PENDING` 0 · `LK_T02 nodes=[528 ×10] objects=[10357 ×10]` · V3 `CHECK files=578 errors=0` · L1 `violations=0 files=661` · M3·M6 `stages_solved=12 checks=157` ·
  S1 · T1 · PI · R2 · R4(656) · R5 · G1 `dirty=False` PASS. **끝 조건 모두 충족.**

## 8. 변경 요청 · Queen 결정 요청

| # | 대상(소유) | 무엇 | 제안 |
|---|---|---|---|
| CR-I1-1 | 퍼즐 화면 `presentation/editor/coding_editor_screen.gd`(단계 3 P4-R · 지금 소유 밖) | 성공 배너 → 보상 지연이 SceneTree 타이머(`get_tree().create_timer`) — 화면이 해제돼도 1.2 s 남는 객체(§4) | 지연을 화면에 묶기(자식 `Timer` 또는 `create_tween().tween_interval(BANNER_SEC)` — ARCHITECTURE §6.4·SC-5 "트윈은 노드에 묶는다"와 같은 생각). 그러면 LK-T02 예열을 지워도 된다 |
| CR-I1-2 | `localization/{ko,en}/{ui,explore}.json` · `WorldMapModel.UNLOCK_KEY_PREFIX` · `explore_hud.gd` 키 상수(카탈로그는 소유 밖) | text_limits에 범주가 생겼으니 정본 키 이름으로 되돌릴 수 있다: `core.ui.status.unlock.<type>` 9키 → `core.unlock.<type>`(CR-U3) · `core.ui.status.hub_{find_npc,talk,use,controls,mission_progress}` → `core.ui.hub.*`(CR-H4) | 카탈로그 소유자 + 화면 상수 한 줄씩(같은 커밋) — 단계 6 정본 동기화 때 |
| CR-I1-3 | UI_UX_SPEC 머리 버전·변경 이력(Queen) | §1.3 두 행 · §9.3 L-3에 "(P4-I1 — Queen D-084)" 줄을 더했다(내 허락 = 그 줄만) | 버전 0.4.10 · 이력 한 줄 |
| Q-I1-1 | Queen | §5.1 §1.3에 없는 모듈 요소 제안 값 · N-I1-04(outro·idle·board_line = NPC 말풍선 행) | 승인되면 text_limits에 범주 행 + §1.3 행 |
| Q-I1-2 | Queen | `ShellFixture` 기본 저장(N-I1-01·02) — P4-I2의 W1 전체 흐름·SCN-04 셸 시험도 이 기본을 쓴다. 첫 실행부터 밟는 대본은 `"first_run": true` / `--save=empty` | 확인만 |
