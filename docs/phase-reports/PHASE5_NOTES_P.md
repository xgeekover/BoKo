# Phase 5 단계 1b — P5-P 퍼즐 보드 안개 `fog_radius` 그리기 메모 (작업자 메모, 정본 아님)

- 작업자: P5-P(1b) · 기준 커밋 `2449769`(`git merge-base --is-ancestor 2449769 HEAD` = 참, 시작 HEAD = `2449769`) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE5_STEP1_BRIEF.md` 1절 · 2.6절 P5-P 줄 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` 2·3절 · BRIEF D-096 Q-S4(안개 안 엔티티·깃발 숨김)
- 읽은 정본: UI_UX_SPEC 6.16절(안개 — P5-S 새로 씀) · DATA_MODEL 7.12절 `fog_radius` 소비 계약 · ARCHITECTURE 7.2절 P5 블록(`BoardPresenter.set_fog_radius`) ·
  `PHASE5_NOTES_S.md` 4·6절(N-S08) · `docs/game-design/worlds/mystery_forest.md`(Q-W3-01) · `space_adventure.md`("3칸 앞까지만 보임") ·
  `presentation/puzzle/**` · `presentation/hud/overlay_marks.gd` · `PHASE3_NOTES_C.md`(BoardView MultiMesh · PB5 변이) · `PHASE3_NOTES_J2.md`(창 프레임 회귀 — 칸 표시 draw call) ·
  `PHASE3_NOTES_G.md`(N-G10 프레임 진행) · `PHASE4_NOTES_W.md`(EntityView NPC 겉모습)
- 계획 ID 0(시험은 ID 없음). 엔진·판정 코드(`core/**`) 변경 0.

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본·코드·옛 메모 읽기 | 끝 | 칸 표시 숨김 범위는 정본이 정해 둠 → 3절 N-P01 |
| 2 | 안개 계산·재질(`BoardFog` 새) · BoardView 안개 칸 · EntityView 숨김 · BoardPresenter `set_fog_radius` · OverlayMarks 안개 칸 | 끝 | 커밋 `3d28a4f` |
| 3 | 시험 — 단위 12(`test_board_fog.gd`) · 제품 실행 경로 4(`test_puzzle_fog_flow.gd`) | 끝 | `1b9d5ed` · 변이 13개 모두 잡음 — 5절 |
| 4 | 창 모드 측정(12×12) — **맑은 칸이 검게 그려지는 결함 발견 → 고침**(N-P10) | 끝 | `d1b2f6c` · 6절 |
| 5 | CI `--phase 4` · 보고 | 끝 | 7.1절 |

## 2. 만든 것 · 바꾼 것

| 파일 | 바꾼 것 |
|---|---|
| `presentation/puzzle/board_fog.gd`(새, `BoardFog`) | 순수 계산 `hidden_cells(size, center, r)`·`is_fogged`(맨해튼 거리 > r — 계단 모양 칸 단위) · `radius_of(stage 원본)`(`StageDefinition.fog_radius()`와 같은 읽기 + 0~16으로 자름) · 안개 타일 재질 `make_material(fog_color, base)`(아래 N-P02·N-P06) |
| `presentation/puzzle/board_view.gd` | 만들 때 칸 → 인스턴스 자리(타일 + 높이 기둥) · 깃발 칸 목록을 적어 둠. `enable_fog`(깃발 밖 조각 MultiMesh에 안개 재질 + 인스턴스 사용자 값 켬 — 노드·MultiMesh 수 그대로) · `disable_fog` · `set_cell_fog(cell, 0~1)` · `set_goal_flag_hidden`(크기 0 변환) · 안개를 켤 때 흰 인스턴스 색도 함께 켬(N-P10) + 조회(`get_cell_fog`·`is_goal_flag_hidden`·`get_flag_drawn_transform`·`get_goal_cells`·`get_cell_slots`·`is_flag_index_hidden`·`is_fog_enabled`·`get_fog_material`). 그린 값 사본은 MultiMesh에 쓰는 같은 함수가 적는다(headless 더미 렌더러는 MultiMesh 값을 돌려주지 않는다 — 7절 탐침) |
| `presentation/puzzle/entity_view.gd` | `fog_hidden` · `set_fog_hidden(on)`(노드 통째 — 상태·수집 값과 따로: 숨긴 동안의 상태 변화·수집은 그대로 적용, 걷히면 그 상태로 보임, 주운 수집형은 안 나타남) · `apply_state`가 안개를 덮어쓰지 않게 |
| `presentation/puzzle/board_presenter.gd` | `set_fog_radius(r)`(ARCHITECTURE 7.2절 P5 블록 그대로) · `build`가 스테이지 원본 `presentation.fog_radius`로 켬(화면 배선 없음) · 기준 칸 = 그려진 보코 칸: 처음 자리·`sync_to`(처음 자리로·멈춤·표현 시간 초과·되돌림) = 즉시, 명령 연출이 끝날 때(완료 신호 바로 앞) = 그 명령의 끝 칸으로 · 경계가 바뀐 타일만 `FOG_FADE_SEC` 0.2 s(움직임 줄이기 = 즉시, 엷어지는 도중에 켜면 바로 끝 모습) · 소개 반짝임에서 안개 속 깃발·물건 뺌(도중에 안개가 덮으면 다시 그리지 않음) · 신호 `fog_changed(hidden_cells)` + 조회 `get_fog_radius`·`get_fog_center`·`is_cell_fogged`·`get_fog_hidden_cells`·`is_fog_fading`·`advance_fog`(시험 보조 — `advance`가 함께 부름) |
| `presentation/hud/overlay_marks.gd` | `set_fog_cells`·`get_fog_cells`(안개 칸의 **구름 박자 구슬·4상태 예고만** 그리지 않음 — `cloud_marks()`에서 뺌) · `get_hint_cells`(조회). 힌트 별빛·실패 고리·발자국은 그대로(N-P01) |
| `tests/unit/presentation/puzzle/test_board_fog.gd`(새) | 12 — 4절 |
| `tests/integration/coding/test_puzzle_fog_flow.gd`(새) | 4 — 4절 |

손대지 않은 것: `presentation/procedural/{lowpoly_puzzle,lowpoly_terrain,lowpoly_palette}.gd`(조각 메시·공유 재질은 그대로 — 안개 재질이 공유 재질의 빛 값을 옮겨 쓴다) · `puzzle_stage.gd`(이미 `StageDefinition.to_dict()`를 그대로 넘긴다) · `board_overlay.gd`·`presentation/editor/**`(P5-E2 — 변경 요청 CR-P1).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-Pnn)

- **N-P01 칸 표시 숨김 범위 = 정본대로 "엔티티에 붙은 표시만"**: 지시문은 "그 칸의 2D 칸 표시(힌트 별빛·실패 고리 등) 숨김 — 정본이 어떻게 정하는지 확인"이었다. 정본은 이미 정했다 — UI_UX_SPEC 6.16절 "안개 위에도 보이는 것: 힌트 1단계 칸 고리 · 실패 칸 고리·보드 표시(6.8절) · 경고 말풍선 · 발자국 … 안개 **위에** 그린다" + DATA_MODEL 7.12절 "힌트 칸 고리·실패 표시는 안개와 무관". 그래서 **힌트 별빛·실패 고리·아이콘·발자국 번호는 숨기지 않았다.** 정본 표에 없는 OverlayMarks 표시는 구름 박자 구슬·4상태 예고(6.15절)뿐인데, 이것은 구름 발판 **엔티티**의 표시라(엔티티를 숨겨도 구슬이 남으면 자리·박자가 샌다) 엔티티와 함께 숨겼다 → **Q-P1**(확인).
- **N-P02 안개 칸 타일 = 안개 색조로 다 바꿈(섞임 1)**: 정본 "월드 `palette.fog` 쪽으로 섞어 흐린 발판으로". 섞는 비율을 정하지 않았다. 일부만 섞으면 목표 타일 윗면(강조색)이 안개 속에서도 밝게 남아 **목표 자리가 샌다**(깃발을 숨기는 뜻과 어긋남 — D-096 Q-S4). 그래서 끝 모습 = 안개 색 × 면 음영(윗면 1 · 옆면 0.8) × 결 무늬, 타일 종류 색(땅·목표·물·벽)은 안개 안에서 같아진다. 높이 기둥·벽·구멍·물의 **모양**(메시·빛)은 그대로라 보드 모양은 보인다(정본 "높이·구멍 윤곽은 보여"). 경계가 바뀔 때만 0→1·1→0으로 섞인다(0.2 s) → **Q-P2**.
- **N-P03 색만으로 구분하지 않기(접근성) = 휘도 + 결 무늬 + 엔티티 없음**: 안개 칸은 밝은 안개 색조(휘도 차) + **비스듬한 결 무늬**(세계 좌표 고정, 밝기 14 % 물결, 1 m에 2.5줄 — 시간에 따라 움직이지 않음) + 엔티티·깃발 없음. 정본 6.16절 접근성 줄은 고대비(P6)만 적었다 — 결 무늬는 내가 정했다(UI_UX_SPEC 8절 "색만으로 구분하지 않음" 원칙).
- **N-P04 엔티티는 즉시 나타나고 사라진다**(타일 경계만 0.2 s): 엔티티를 엷게 하려면 반투명 재질(정렬·추가 비용)이 필요하다. 정본 "경계가 따라오며 0.2 s 엷어지고 짙어짐"은 경계(타일) 문구로 읽었다.
- **N-P05 다시 계산 시점 = 명령 연출 끝 · 기준 = 그 명령의 끝 칸**(계획할 때의 끝 칸을 묶어 둠 — 연출 도중 칸을 바꾸지 않음). 엷어짐 0.2 s는 실행 속도 배율을 따르지 않는다(3배속이면 다음 명령과 겹친다 — 새 계산은 그때 그린 값에서 이어 섞음). 낙하는 떨어진 칸이 기준(`actor_fell.into`).
- **N-P06 Core 셰이더 하나(안개 보드에만)**: LowPolyPalette 머리 주석·PERFORMANCE_PLAN TX-1·MM-6은 "셰이더 없이 StandardMaterial3D 하나 공유"다. 칸마다 안개를 섞으면서 draw call·노드를 늘리지 않으려면 같은 MultiMesh에 칸 값(인스턴스 사용자 값)을 주고 재질이 읽어야 한다 — StandardMaterial3D의 인스턴스 색은 **곱하기**라 밝은 안개 색 쪽으로 섞을 수 없다(어두워짐 — 숲섬 "밝기를 낮추지 않는다" REQ-SAFE-802와 어긋남). 대안(조각마다 MultiMesh 둘 — 맑음·안개)은 PB-T05 "같은 (메시, 재질) 짝이 두 MultiMesh로 나뉘지 않음" 판정과 PB5-M2 변이 기준에 걸리고 엷어짐도 못 한다. 그래서 `ShaderMaterial` 하나(코드 문자열 — 파일 없음, 화면 읽기·TIME 없음, 맑은 칸은 공유 재질과 같은 빛: 정점 색 변환·roughness 0.92·specular 0.2를 공유 재질에서 옮김)를 **fog_radius > 0인 보드에만** 건다. r = 0 보드는 재질·MultiMesh 버퍼 꼴까지 예전 그대로 → **Q-P3**.
- **N-P07 범위 밖 반지름 = 0~16으로 자름**(화면). 범위 검사는 검증기 G7(P5-V) 몫 — 화면은 오류를 내지 않는다.
- **N-P08 소개 반짝임**(UI_UX_SPEC 4.7절)에서 안개 속 깃발·수집형·NPC를 뺐다(반짝이면 자리가 샌다). 반짝일 수 = 보이는 것만.
- **N-P09 안개를 켠 뒤 끄면**(`set_fog_radius(0)`) 재질·엔티티·깃발은 되돌리지만 이미 켠 인스턴스 사용자 값 버퍼는 남긴다(공유 재질은 읽지 않는다 — 그리기 결과 같음). 처음부터 0인 보드는 버퍼를 건드리지 않는다.
- **N-P10 (창 실측에서 찾은 결함) 사용자 값만 켜면 맑은 칸이 검다**: 첫 창 측정(Compatibility · OpenGL 4.1 Metal · Apple M4)에서 안개 재질을 건 보드의 **맑은 칸 타일이 검게** 그려졌다(안개 칸은 정상). MultiMesh에 `use_custom_data`만 켜고 `use_colors`를 끄면 셰이더의 `COLOR`(정점 색 × 인스턴스 색)가 0으로 들어왔다. 흰 인스턴스 색을 함께 켜서 고침 — 고친 뒤 같은 자리 화소가 안개 없는 보드와 같다(`#8ce367` = `#8ce367`, 6절). headless 시험은 그리지 못하므로 `use_colors`를 단언으로 묶었다(변이 M13이 잡음). 이것은 headless 시험만으로는 못 잡는 종류라 창 측정을 함께 둔 이유다.

## 4. 시험 (ID 없음 — 실행 결과는 7절)

| 파일 | 시험 | 보는 것(그려진 상태) |
|---|---|---|
| `test_board_fog.gd` | `test_radius_of_reads_stage_presentation_like_stage_definition` | 원본 읽기(없음·null·"3"·2.5 = 0 · 3.0 = 3 · 99 → 16) + `StageDefinition.fog_radius()`와 같음 |
| | `test_hidden_cells_are_outside_manhattan_radius` | 맨해튼(대각선 = 2) · 정확히 r = 맑음 |
| | `test_fog_shader_compiles_and_keeps_tile_light` | 셰이더 uniform 목록(깨지면 엔진이 비운다 — headless도 해석) · 빛 값 = 공유 재질 · 화면 읽기·TIME 없음 |
| | `test_idle_board_draws_fog_from_start_cell` | 엔티티 `is_visible_in_tree` · 깃발 그린 변환 크기 0 · 조각 MultiMesh `material_override` = 안개 재질(깃발 제외) · 칸마다 섞임 0/1 · 노드·MultiMesh 수 = 안개 없는 보드 · 반짝임 수 |
| | `test_fog_follows_boko_when_each_command_finishes` | 걷는 중 = 옛 기준 · 완료 = 새 기준 · 경계 칸 섞임 0.05~0.95(엷어지는 중) → 0.2 s 뒤 끝 모습 · `fog_changed` 1회 |
| | `test_reduce_motion_applies_fog_at_once` | 움직임 줄이기 = 엷어짐 없음 · 도중에 켜면 끝 모습 |
| | `test_sync_to_restores_fog_at_once` | 처음 자리로 = 시작 칸 기준 즉시 · 엷어지는 중 멈춤 + sync_to · 낙하 = 떨어진 칸 |
| | `test_hidden_entities_keep_state_and_collection` | 주운 동전은 걷혀도 안 보임 · 숨긴 채 다리 펼침 트윈 → 걷히면 펼친 모습 |
| | `test_radius_zero_draws_like_a_board_without_fog` | r = 없음·0·켰다 끔 → 엔티티 보임·깃발 변환·재질·반짝임 수 = 안개 없는 보드, 버퍼 꼴 그대로 |
| | `test_intro_outline_never_lights_a_fogged_flag` | 반짝임 도중 안개가 덮은 깃발 고리 = 켜지지 않음 |
| | `test_overlay_marks_hide_entity_marks_but_keep_guidance` | 안개 칸 구름 구슬 = `cloud_marks()`(그리기 목록)에서 빠짐 · 힌트 별빛·실패 고리·발자국 그대로 · 실제 `_draw` 1프레임 |
| | `test_fog_changed_drives_overlay_marks` | 제자리 회전 = 신호 없음 · 걸음 = 1회, 이은 OverlayMarks 칸 = 보드 안개 칸 |
| `test_puzzle_fog_flow.gd`(제품 경로 — StageDefinition → PuzzleStage → 세션·컨트롤러·BoardSimulation·실제 리그) | `test_run_playback_redraws_fog_after_each_command` | 실행 전 = 시작 칸 기준 · 명령 완료마다 안개 기준 = 그려진 보코 칸 · 동전 보임 [아니오, 아니오, 예, 아니오(주움), 아니오] · 깃발 |
| | `test_step_stop_and_reset_redraw_fog` | 한 단계마다 · 처음 자리로 = 즉시 시작 칸 · 걷는 도중 멈춤 = 시뮬레이션 칸 |
| | `test_fog_does_not_change_the_result` | 감지(`sense_goal`·`sense_item`) 프로그램을 안개 있음·없음으로 → 끝 상태·보드·틱·단계·명령·기록 수 같음 |
| | `test_puzzle_screen_draws_fog_from_stage_data_alone` | 실제 퍼즐 화면(CodingEditorScreen + BoardFrame SubViewport)에서 편집기 배선 없이 켜지고 끝까지 따라감 · BokoLog ERROR 0 |

Mock: 단위 시험의 리그 = `RecordingRig`(tests/support 대역 — 리그 호출 기록), 이벤트 = 손으로 만든 SimulationEvent. 실행 경로 시험은 실물(리그도 실제 `core.rig.boko`), 시계만 `FakeClock`(리그 도우미).

## 5. 변이 — 시험 판별력 (실제로 돌림, 각 변이 뒤 `git checkout`으로 되돌림)

명령: `python3 build/scratch/P/mutate.py`(새 시험 두 파일 16 testcase를 변이마다 실행 — 스크립트는 커밋 안 함).

| 변이 | 바꾼 곳 | 결과(실패 testcase 수 · 잡은 시험) |
|---|---|---|
| M1 체비쇼프 거리 | `BoardFog.is_fogged` | 5 · hidden_cells · follows · reduce_motion |
| M2 명령 끝 갱신 없음 | `_finish_command` | 70 · 실행 경로 4 중 3 + 단위 4 |
| M3 `apply_state`가 안개 무시 | `entity_view.gd` | 8 · keep_state · 실행 경로 3 |
| M4 깃발 숨김 안 함 | `set_goal_flag_hidden` | 31 · idle · intro_outline · 실행 경로 3 · sync_to |
| M5 움직임 줄이기 무시 | `_update_fog` | 2 · reduce_motion |
| M6 칸 표시 거르기 없음 | `cloud_marks` | 1 · overlay_marks |
| M7 sync_to 갱신 없음 | `sync_to` | 97 · 9 시험 |
| M8 반짝임 거르기 없음 | `play_intro_sparkle` | 1 · idle |
| M9 끄면 재질 그대로 | `disable_fog` | 3 · radius_zero |
| M10 타일 섞임 안 씀 | `set_cell_fog` | 165 · 7 시험 |
| M11 엷어짐 없이 즉시 | `_update_fog` | 5 · follows · reduce_motion · sync_to |
| M12 엔티티 숨김 안 함 | `set_fog_hidden` | 12 · 6 시험 |
| M13 인스턴스 색 안 켬(N-P10 결함 재현) | `enable_fog` | 3 실패 + 엔진 오류 354 · 13 시험 |

## 6. 성능 — 12×12 창 모드 측정

- 명령: `BOKO_GODOT_HOME=<scratch> tools/ci/to 300 tools/ci/g --windowed --resolution 1280x720 --path . --script res://build/scratch/P/perf_fog.gd`(커밋 안 함). 렌더러 `OpenGL API 4.1 Metal - Compatibility - Apple M4`, 수직 동기 끔, 창 1280×720.
- 장면: BoardPresenter만(제품 길의 퍼즐 화면·편집기는 없음 — 보드 몫만 비교) · 12×12(벽·물·구멍·높이 0~2·목표) · 엔티티 24(12종 — NPC는 실제 절차 리그) · 실제 보코 리그 · 해 1 · 고정 카메라. 단계마다 워밍업 40프레임 뒤 표본(정지 120 · 걷기 = 3배속으로 12걸음 동안).
- 기준 = 안개 없는 보드. **칸마다 노드·draw call을 늘리지 않는다**(P3 프레임 회귀 교훈 — PHASE3_NOTES_J2) — 안개 칸 값은 같은 MultiMesh의 인스턴스 값, 숨김은 노드 보임 끄기·깃발 크기 0이라 늘 수 없다.

| 단계 | draw call | 물체 | 삼각형 | BoardPresenter 아래 노드 | 프레임 ms p50 / p95 | 비고 |
|---|---|---|---|---|---|---|
| 안개 없음(presentation 없음) | 76 | 76 | 10,377 | 196 | 1.19 / 2.17 | |
| r = 0 | 76 | 76 | 10,377 | 196 | 1.35 / 1.99 | 안개 없음과 같음 |
| r = 3 정지(시작 칸 구석 — 안개 칸 134) | **26** | 26 | 7,521 | **196** | 1.15 / 1.60 | 숨긴 엔티티 = 그리지 않으니 오히려 준다 |
| r = 3 걷기(12걸음, 엷어지는 프레임 719/962) | **24~28** | 24~28 | 7,259~7,645 | **196** | 1.52 / 3.65 | 엷어지는 동안 draw call 변화 0(재질 하나·사용자 값만 갱신) |
| 안개 없음 걷기(12걸음) | 76 | 76 | 10,377 | 196 | 1.85 / 4.31 | 비교 |

- 프레임 시간은 이 개발 기기에서 모두 2 ms 안팎이라 차이는 잡음 범위(판정 아님 — 기준 저사양 기기 측정은 PERFORMANCE_PLAN 몫). 그림(`build/scratch/P/shot_*.png`, 커밋 안 함): r = 3에서 맑은 칸은 안개 없는 보드와 같은 색, 안개 칸은 밝은 라벤더 색조 + 비스듬한 결, 벽·높이·구멍 모양이 보이고 엔티티·깃발 없음.

## 7. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor 2449769 HEAD` | 종료 0 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0 |
| headless 탐침(`build/scratch/P/probe.gd` — 커밋 안 함) | MultiMesh `get_instance_transform`·`get_instance_custom_data` = 기본값(더미 렌더러가 보관 안 함), `buffer` 크기 0 → 그린 값 사본이 필요 · `INSTANCE_CUSTOM`을 fragment에서 쓰면 더미 렌더러도 `SHADER ERROR`를 내고 uniform 목록을 비운다 → vertex에서 읽어 varying으로 |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=595 errors=0` |
| `tools/ci/run_tests.sh … --add res://tests/unit/presentation/puzzle/test_board_fog.gd` | `12 test cases | 0 errors | 0 failures` |
| `tools/ci/run_tests.sh … --add res://tests/integration/coding/test_puzzle_fog_flow.gd` | `4 test cases | 0 errors | 0 failures` |
| `tools/ci/run_tests.sh … --add res://tests/unit/presentation --add res://tests/integration/coding --add res://tests/integration/ui --add res://tests/integration/scene`(기존 P3·P4 퍼즐 시험 포함) | `444 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` |
| 고친 뒤(`d1b2f6c`) 새 시험 두 파일 | `16 test cases | 0 errors | 0 failures` |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/P/r1.log 2>&1; echo $?` | 종료 0 · `R1 ALL PASS`(checks=192) |

### 7.1 CI

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `tools/ci/run_ci.sh --phase 4`(커밋 `f1af9f4`, 깨끗한 트리) | run **`20261211T151605Z-f1af9f4-y9w3`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 ID, 예상). C6 `1493 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` · V1~V12 PASS(V3 `CHECK files=597 errors=0` · V6 `xml=1493 static=1493` · V11 orphans 0 · V12 `C6=0`) · **R1 `required=645 missing=0`** · R2 pass · R4 `planned_total=657` · R5 pass · M1~M7·S1 PASS(`checks=157 stages_solved=12`) · PI · L1 `violations=0 files=681` · T1(브랜드·i18n·씬 성능·에셋) PASS · G1 `dirty=False` |

기존 testcase 1,477(P5-WA 메모 7절 run의 수)에 이 작업의 16이 더해진 수와 맞다(1,493). 계획 ID 수 불변(657).

## 8. 변경 요청 · Queen 결정 요청

- **CR-P1(→ P5-E2, `presentation/editor/coding_editor_screen.gd`)**: 안개 칸의 구름 박자 구슬을 숨기려면 화면이 `BoardPresenter.fog_changed`를 OverlayMarks에 이어야 한다 — `_on_host_child_entered`에서 `(node as PuzzleStage).get_presenter()`의 `fog_changed`를 `board_frame.get_overlay().marks.set_fog_cells`에 connect + 처음 값 `get_fog_hidden_cells()`(PuzzleStage가 호스트에 들어오기 전에 build가 끝나 첫 신호는 이미 지나감) · `_on_host_child_exiting`에서 disconnect(또는 BoardOverlay에 `set_fog_cells` 통로). 지금 안개 스테이지(W3·W4 계획)와 구름 발판(W1만)이 겹치는 콘텐츠는 없어 당장 보이는 결함은 없다. 시험 `test_fog_changed_drives_overlay_marks`가 이은 뒤의 계약을 보인다.
- **CR-P2(→ 정본 소유자)**: ARCHITECTURE 7.2절 P5 블록에 보조 이름(`BoardPresenter.fog_changed` 신호 · `OverlayMarks.set_fog_cells` · `BoardFog`) 한 줄 · PERFORMANCE_PLAN MM-6·TX-1과 LowPolyPalette 머리 주석 "셰이더 없이"에 "안개 보드의 안개 재질 하나 예외"(N-P06) · UI_UX_SPEC 6.16절에 N-P02·N-P03·N-P04 문구(안개 색조로 다 바꿈 · 결 무늬 · 엔티티 즉시).
- **Q-P1**(N-P01) 구름 박자 구슬·예고 = 엔티티 표시로 보고 안개 속에서 숨김(내 안) — 정본 "안개 위에도 보이는 것" 표에 넣어 보이게 할지.
- **Q-P2**(N-P02) 안개 칸 타일 = 안개 색조로 다 바꿈(목표 타일 색이 새지 않음) vs 일부만 섞기(타일 종류가 비쳐 보이지만 목표 자리가 샘).
- **Q-P3**(N-P06) 안개 보드에만 Core 셰이더 하나(ShaderMaterial, 코드 문자열) 승인 — 첫 안개 스테이지에서 셰이더 컴파일 1회(냉시작 끊김 — PERFORMANCE_PLAN OPT-6d 셰이더 미리 데우기 목록에 넣을지 P7).
- **Q-P4**(N-P04) 엔티티가 안개 경계에서 즉시 나타남·사라짐(엷어짐 없음) 확인.
