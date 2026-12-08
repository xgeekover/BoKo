# Phase 4 메모 — P4-I1 단계 4-1 통합 수정 (단계 3 병합 뒤 main을 녹색으로) (작업자 메모, 정본 아님)

> 지시: Queen → P4-I1(2026-12-08). 읽은 것: `PHASE4_STEP4_BRIEF.md` §1 전체 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `docs/_shared/BRIEF.md` D-084(D-071~D-083 훑음) ·
> `PHASE4_NOTES_U.md` §4·§6·§9·§10 · `PHASE4_NOTES_G.md`(N-G08·N-G10 · `tests/support/p4_shell.gd`) · `PHASE4_NOTES_H.md`(진입 흐름 · N-H14 · CR-H4 · §10) ·
> `PHASE4_NOTES_R.md`(N-R05·N-R06·N-R08 · Q-R1) · `PHASE4_NOTES_D.md`(AUTO-P4-01 · 창 지킴이) · `PHASE4_NOTES_C.md` §8 변경 요청 2.
> 기준 커밋 `e70dc6d`(`git merge-base --is-ancestor e70dc6d HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/p4i1/`. 계획 ID 없음.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 · 기준 CI | 완료 | run `20261208T125353Z-e70dc6d-ojru` — §2 |
| A 첫 실행(시험 셸 기본 저장) | 완료 | §3 |
| B 안내 카드(안내 본 기록) | 완료 | §3 |
| C 허브 화면 배치(제품) | 완료 | §3 |
| D LK-T02 원인 찾기 | 진행 중 | §4 |
| E PENDING OFF-2 | 완료 | §3 |
| CR-U1 · CR-U2 · text_limits 범주 · CR-G2 확인 | 진행 중 | §5 |
| 끝 CI · 창 모드 · 보고 | 대기 | |

## 2. 기준 CI — run `20261208T125353Z-e70dc6d-ojru`(`--phase 4`, `e70dc6d`, 깨끗한 트리)

`CI_VERDICT RESULT: FAIL failed_checks=5` = V2·V5·V7(C6 실패 · SCRIPT ERROR 4 = ES 시험의 null) · R1 `required=645 missing=5`(IT-LO-02 · MT-080 · MT-188 · SCN-04 · SCN-05 —
P4-I2·P4-K 몫) · R3 `not_executed=9`(창 모드) `failed=13`. C6 `1378 test cases | 4 errors | 34 failures`. 그 밖(V3·V6·V11·PI·L1·T1·M1~M7·S1·R2·R4·R5·G1) PASS.

- **브리프 표와 대조**: R3 failed 13 = SD-T26 · IT-SL-02 · LK-T01 · LK-T03 · LK-T07 · MT-150 · IT-LO-01 · IT-LO-04 · ES-T03 · ES-T10 · ES-T14 · UX-A01 · UX-A02 —
  표 그대로. ID 없는 실패 = 불러오기 안내 1회 · 메인 메뉴 배경 섬 · playcheck 계약 · AUTO-P4-01 e2e 2 · AUTO-UXH H02·H13 실제 화면(표의 C 묶음 "(+ AUTO-UXH H13)").
- **다른 점 1개**: **LK-T02는 이 실행에서 통과**(`LK_T02 nodes=[528 ×10] objects=[10476 ×10]`) — 브리프의 "어느 회차에 1 줄어듦"은 이 기계에서 재현되지 않았다(§4).
- PENDING 줄: `LK_T07 PENDING OFF-2 no off-screen NPC in the W1 hub (npcs=3 …)` 1줄(브리프 E 그대로).

## 3. 묶음별 원인 · 고친 곳

| 묶음 | 원인(한 줄) | 고친 곳 | 구분 |
|---|---|---|---|
| A 첫 실행 | 화면 표에 `first_run`이 올라(P4-U) 저장 없는 셸 = 메인 메뉴 위 첫 실행 화면(OD-21·WF-01 — 제품이 맞다), 시험은 "맨 위 = main_menu" 기대 | `tests/integration/app/shell_fixture.gd` 기본 = "첫 실행을 마친 저장"(진행 없음 + `ui_state.tutorial_done = true` — `GameManager.is_first_run()` 둘째 조건, DATA_MODEL §12.3) 부팅 전 저장소에(넘긴 저장소도 저장 문서가 없을 때만 — 손상·견본 저장은 그대로) · 빈 저장 = overrides `"first_run": true` · `tools/development/auto_playcheck/p4_main.gd` `--save=first_run_done`(기본)·`empty` + 런처 `--save` | 시험 준비 |
| A 남은 셋 | ① 손상 저장(되살릴 사본 없음) = 새 저장 = 첫 실행 → 제품이 메인 메뉴 위에 first_run + 안내 모달 ② IT-SL-02는 셸에 조립한 서비스를 넘김(기본 저장 대상 아님) — P1 변형 흐름에 허브가 없어 첫 진입 기록이 없다 ③ 첫 실행 흐름 시험은 빈 저장이 필요 | ① `test_boot_shell.gd` 불러오기 안내 시험의 스택 기대에 first_run(판정 = 모달 하나·한 번 — 그대로) ② `test_save_load_flow.gd` `_first_run()`이 허브 자리에서 `ProgressionService.mark_world_entered`(P4 허브가 첫 진입에 부르는 같은 공개 경로) ③ `test_module_registry_flow.gd` 첫 실행 시험 = `"first_run": true` + 맨 위 first_run을 조건 없이 단언(강화) | 시험 준비 |
| B 안내 카드 | 허브 첫 진입 기록이 생겨(P4-H) s01 퍼즐에 새 블록 카드(→ 튜토리얼)가 뜨고(Q-R1) 시험의 Esc가 그 카드를 닫음(Esc = 맨 위 덮개 닫기 — 제품이 맞다). 허브 행(ES-T10)도 같은 꼴 — 첫 진입 오프닝 컷신이 맨 위, Esc = 건너뛰기(WF-01 §3) | `tests/support/p4_shell.gd` `mark_stage_guides_seen(stage_id)`(제품이 안내를 닫을 때 남기는 같은 기록 — `mark_seen` block 팔레트 전부 · tip `tutorial:<stage>` · `step_mode`) → `test_execution_safety.gd` `_w1_puzzle` · ES-T10 허브 행 = 이 섬에 이미 들어온 아이(`mark_world_entered`) | 시험 준비 |
| C 허브 화면 배치 | H의 HUD·대화 단추가 UI 아이콘 SVG(96 px — P4-U 아이콘 묶음 `svg/scale 2.0`)를 너비 상한 없이 달아 단추가 아이콘 높이로 커짐(≡ 112×118 → 미션 추적 카드와 겹침 · 「다음」 190×118 · 「건너뛰기」 233×118) + 대화 띠 1440 고정 폭이 Compact(논리 1280)에서 화면 밖(x = −80) | `presentation/hud/explore_hud.gd` ≡·✕ = 64×64 + `icon_max_width` 40(UX-R07) · `presentation/hud/dialogue_box.gd` 「다음」 200×80(UX-R08 주 행동) · 단추 아이콘 40 · 띠 폭 = min(1440, 화면 − 2×16) 가운데(크기 바뀌면 다시) | **제품** |
| E PENDING OFF-2 | 시험 허브가 첫 진입 → 오프닝 컷신(카메라가 하늘에서 섬 전체 · 컷신 동안 NPC 모두 돈다 — 설계)이라 시야 밖 NPC 상황이 없었다 | `test_scene_transition_leaks.gd` LK-T07: 오프닝을 본 아이(`mark_world_entered`)로 들어가 생성 지점(북쪽을 봄 — 솔 할머니 등 뒤) · 두 규칙이 다 생겼으니 PENDING 갈래를 지우고 늘 단언(시야 밖·안 NPC 둘 다 있어야 함 — 없으면 실패) | 시험 준비(강화) |

## 4. D — LK-T02(진행 중)

## 5. CR(같이 처리)

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-I1)

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor e70dc6d HEAD` | 참 |
| `tools/ci/run_ci.sh --phase 4`(e70dc6d) | §2 |
| `run_tests.sh --add test_execution_safety.gd`(B 고친 뒤) | `12 test cases \| 0 errors \| 0 failures` |
| `run_tests.sh --add test_scene_transition_leaks.gd`(E 고친 뒤) | `7 \| 0 failures` · PENDING 0 · `LK_T02 nodes=[528 ×10] objects=[3688 ×10]` |
| `run_tests.sh --add test_playcheck_contract · test_auto_p4_01 · test_uxh_check · test_screen_hit_areas · test_localization_screens · test_main_menu_layout` | `24 \| 0 failures`(AUTO-P4-01 e2e 깨끗한 실행 5.9 s · 고장 5종 48.9 s — 전에는 메인 메뉴 기다림 60 s씩) |

## 8. 변경 요청 · Queen 결정 요청
