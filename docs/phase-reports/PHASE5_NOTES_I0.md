# Phase 5 메모 — P5-I0 단계 1.5 통합 수정 · Core 0.2.0 (작업자 메모, 정본 아님)

> 지시: Queen → P5-I0(2026-12-12). 읽은 것: `PHASE5_STEP15_BRIEF.md` 전체 · `PHASE4_STEP2_BRIEF.md` §2·§3 · `PHASE5_PLAN.md` · BRIEF D-092~D-098 ·
> `PHASE5_NOTES_{S,T,V,WA,WB,P,E1,E2}.md`(main) · 콘텐츠 메모 `PHASE5_NOTES_C2.md`(`worktree-agent-a4466781fd0ee9428` @ `1960546`) · `C3.md`(`worktree-agent-a02bb4812b2da97c8` @ `746e6f9`) ·
> `C4.md`(`worktree-agent-ad75e42acc45c1bfc` @ `6b055a2`) · `PHASE4_NOTES_I1.md`. 기준 커밋 `81b7b00`(`git merge-base --is-ancestor 81b7b00 HEAD` 참 — 시작 HEAD = `81b7b00`, 작업 트리 깨끗).
> 이 단계는 I0 단독 Core 수정(소유 = 브리프 1절). `modules/**`·월드 짝 문서는 고치지 않았다. 임시 파일 = `build/scratch/p5i0/`(git 무시).

## 1. 반영표 (브리프 3절 번호 그대로)

| # | 항목 | 한 것 | 시험(그려진 값·실제 목적지·변이) | 구분 |
|---|---|---|---|---|
| 1 | CR-P1 안개 → 칸 표시 | `CodingEditorScreen._bind_fog`: PuzzleStage가 호스트에 들어오면 `fog_changed` → `OverlayMarks.set_fog_cells` 연결 + 처음 값 `get_fog_hidden_cells()` + `fog_reveal` 목록 · 나갈 때 끊고 비움 | `test_puzzle_fog_reveal.gd` ②(실제 퍼즐 화면 — 처음·한 걸음 뒤 칸 표시 안개 칸 = 보드 안개 칸, 안개 속 구름 구슬 = 그리기 목록에서 빠짐) · 변이 M06·M07 | 제품 |
| 2 | CR-P2 정본 문구 | ARCHITECTURE v0.9.16 7.2절 BoardPresenter `fog_changed`·`set_fog_reveal` + **P5 보조 이름 기록**(P·E1·E2·I0) · PERFORMANCE_PLAN v0.5.5 TX-1·MM-6 안개 셰이더 예외(D-098) · `lowpoly_palette.gd` 머리 주석 · UI_UX_SPEC v0.4.14 6.16절 N-P01~N-P09 | R1 0 | 정본 |
| 3 | CR-WB1 투명 면 | `ProceduralRig._tint_opaque_surfaces`: 꾸미기 색 = 표면별 덮어쓰기, 재질 투명도가 켜진 표면(우주 헬멧 유리)은 건너뜀(`material_override` 안 씀) | `test_procedural_rigs.gd` 새 `test_cosmetic_colour_keeps_glass_surfaces_transparent`(표면 0 = 그 색 · 표면 1 = 덮어쓰기 없음 · 유리 투명 그대로) · 옛 시험의 "모자 물듦" 단언을 표면 0 덮어쓰기로(같은 뜻 — 제품이 바뀐 자리) · 변이 M19·M20 | 제품 |
| 4 | Q-WB1 셈 | GAME_DESIGN v0.4.7 3.6절: 셈 = 두 다리 상자 몸(`npc_box`) + 둥근 머리 숫자 화면(`acc_number_screen`) · 같은 표의 도·레·미(`npc_do`·`npc_re`·`npc_mi`)·포리·소리(`npc_pori`·`npc_sori`) id를 모듈 데이터와 맞춤 | R1 0 | 정본 |
| 5 | 목표 칩 `label_key` | `text_limits.json` 새 범주 `goal_label`(`^(?!core\.)…\.stage\.<id>\.goal\.<name>$` → 30/64 · 문장 규칙 — UI_UX_SPEC 1.3절 목표 요약 행) + `check_module_texts.py` 같은 줄 · **그리기**: 상단 목표 칩 툴팁이 `label_key`를 안 쓰고 있었다 → `TopBar.summary_key_of`(미션 패널과 같은 규칙) + 화면이 목표 목록에 `label_key`를 넘김 | `test_goal_label_key.gd`(실제 W1 사본 s01 목표 하나에 `label_key` + ko·en 문장 → 부팅 검증 통과 · 상단 칩 툴팁 = 그 키 · 📜 미션 패널 칩 글 = 그 키 · 번역된 글 = 모듈 문장 / 없으면 Core 요약 그대로) · 변이 M17·M18 | 제품 + 도구 |
| 6 | CR-C4-3 Core 문장 | `core.var.fuel`(연료 / Fuel — blocks.json) · `core.npc.tangly.name`(탱글이 / Tangly — explore.json). 탱글이 = **Core NPC**(GAME_DESIGN 2.5절 표 "특정 월드에 속하지 않는 등장인물" · DATA_MODEL 3.2절 `core.npc.<name>.*`) · text_limits `block_name`에 `^core\.npc\.<id>\.name$`(8/18 — NPC 이름 행) | UX-A07 통과 | Core 문장 |
| 7 | CR-C4-2 CT-T05 | GAME_DESIGN 5.1절 원칙 1 끝 문장 "`value_number`는 … 새 블록으로 세지 않는다" 그대로: 시험이 Core 블록 표의 `counts_as_block = false`를 읽어 새 블록 셈에서 뺀다(고정 목록 없음 · 표를 못 읽으면 실패 단언) · TEST_PLAN v0.7.19 CT-T05 행 | 판정 기준(1개 · 2개면 사유 · 3개 이상 0) 그대로 — 약화 아님(정본 정의로 셈을 맞춤). 변이 = 2절 표 | 시험 |
| 8 | CR-C4-7 장치 모양 | `EntityView`: 장치·컨베이어 켜짐 = 등이 크게 솟고(크기 1.4·0.65) 둘레 빛 고리, 꺼짐 = 몸에 붙은 납작한 단추(높이 0.35배) · 연출(Tween) 끝 모습 = 즉시 배치와 같음 · **W1 장치에도 같이(P5에서 고친 기존 결함)** · **연결 표시**(UI_UX_SPEC 새 6.17절): 스위치 → 받는 엔티티 점선 + 화살촉(보드 위 칸 표시 맨 아래 층, 같은 묶음 — draw call 늘지 않음, 끝이 안개 속이면 안 그림) — C3 버섯 스위치 → 덩굴 다리가 판 위에 모양으로 보인다 | `test_entity_state_shapes.gd`(켜짐/꺼짐 등 윗끝 높이·크기·고리 다름 · 연출 끝 = 즉시 배치, 움직임 줄이기 포함) · `test_puzzle_fog_reveal.gd` ③(연결 하나 · 안개 속이면 0) · 변이 M08·M09·M15·M16 | 제품 |
| 9 | CR-C4-8 "꺼 둔 채로" | BoardSimulation이 `entity_state` 목표 상태 = 그 엔티티 **시작 상태**면 `message_args.keep` → StageEvaluator가 `core.fail.goals_not_met.entity_state.keep`("그대로 둬야 할 것이 바뀌었어." 💭 "어디서 손을 쓰면 안 됐을까?") · 바꿔야 하는 목표는 옛 키 그대로 · C3 덫 = 10번과 함께(아래 15번) | `test_failure_cause_variants.gd` ②(켜 버림 = keep · 건드리지 않음 = 실패 없음 · 켜야 함 = 옛 키) · 변이 M13·M14 | 제품 + Core 문장 |
| 10 | CR-E1-1·2 | ARCHITECTURE GM-8 "허브가 탐험 HUD(UI 호스트)를 거쳐" · `get_pending_world_complete` 쓰는 곳 = 보상 화면 한 줄·시험·진단 · 7.2절 E1 보조 이름(N-E1-13) | R1 0 | 정본 |
| 11 | Q-E2-2 · E2 보조 이름 | DATA_MODEL v0.7.12 7.8절 `reveal_solution_prefix` 기준 = 첫 **성공** 기준 해답 · ARCHITECTURE 7.2절 E2 보조 이름(메모 7절 그대로) | R1 0 | 정본 |
| 12 | Q-C4-1 데이터 결함 | ModuleValidator가 **이미 모듈 오류로 잡는다** — 부팅 G7 = 첫 기준 해답을 ProgramValidator로(`STAGE_PROGRAM_INVALID` details `issue_code`), FULL F3 = 모든 해답(같은 코드). C4가 `internal_error`만 본 것은 `run_reference_solutions.gd`(HeadlessRunner 직접)로 돌려서다. 보강 불필요 · 코드 수 불변(157). 엔진 쪽: HeadlessRunner가 검증 오류 프로그램에 `internal_error` + details `program_invalid: <코드>`를 내는 것은 CODING_ENGINE 6.12절 "실행할 수 없을 때" 행 그대로(맞다 — 게임 길은 실행 전 검증 패널) · DATA_MODEL 7.6절 `max_functions` 기본값 문구("`function_define`이 있을 때만 1 — 잠긴 정의만 주면 명시") | `test_p5_i0_fields.gd` ③(잠긴 함수 정의 + 기본 0 → `too_many_functions` · 미리 만든 변수 선언 누락 → `unknown_variable` — 첫 해답 = 부팅, 둘째 해답 = F3) | 시험 + 정본 |
| 13 | SCN-04 ↔ E1 흐름 | 함께 맞는다: W1 world.json에 `completion.cutscene`·`finale`이 없어 T8이 대기 값을 만들지 않고(GM-8 ①) SCN-04의 미션 끝 분기(P5-T — 연 섬 = 보상 기록)는 그대로 — 미리 합치기(실제 W2~W4, W2는 완료 컷신 있음)에서 SCN-04 통과. 주의 한 줄: W1에 완료 컷신을 더하는 모듈 수정 PR이 오면 s12 분기는 흐름(허브 → 컷신 → 월드맵)으로 바뀐다 — 그때 SCN-04도 | 미리 합치기 run(2절) | 확인 |
| 14 | 정본 동기화 | GAME_DESIGN v0.4.7 5.1절 원칙 4 Phase 5 점검 결과(제품 엔진 대조 + 경계 있는 전수 탐색, W2 재설계 · W3 덫·앞 월드 반복 빼기 · W4 팔레트 줄임·s08 `reach`·s11 쉬는 신호등·s12 7×6 · 연료 계산 대체 사유 없음) · 5.2절 W4 `variable_change` 빼는 스테이지 · 5.5절 난이도 표 실제 값(모듈 데이터에서 셈) · 5.6절 점검 범위 · 8.5절 `core.var.fuel` · MODULE_SYSTEM v0.7.13 2.2절 W2·W3 학습 범주 · DATA_MODEL 7.6절(12번) · 스테이지 수 W2 10 · W3 10 · W4 12는 정본에 이미 그대로(바꿀 것 없음) | R1 0 | 정본 |
| 15 | CR-C3-5 `fog_reveal` · CR-C3-6 | **데이터**: DATA_MODEL 7.12절 `fog_reveal`(Array[string]\|null — 표현 전용) + StagePresentation 알려진 키 목록 · `StageDefinition.fog_reveal()` · **검증**(StageRules G7): 배열·문자열 아님 = `STAGE_WRONG_TYPE` · 그 스테이지에 없는 id = `REF_UNKNOWN_ID`(새 코드 없음 — MODULE_SYSTEM 3.4절 표 행) · **`presentation` 모르는 키 정책** = DATA_MODEL R-5 "콘텐츠 파일의 알 수 없는 키 = 경고" — 코드가 아무것도 안 하고 있었다(C3 가지의 `fog_reveal`이 그 꼴) → `STAGE_UNKNOWN_FIELD` 경고(`x_` 확장 키 제외) · 스키마 사본 다시 냄(MT-165, 스키마 키 = `StageRules.PRESENTATION_KEYS` 대조 줄을 시험에 더함) · **그리기**: `BoardFog.reveal_of` · BoardPresenter가 숨김에서 뺌(`set_fog_reveal`) · OverlayMarks가 그 엔티티 표시(구름·연결)를 숨기지 않음 · **CR-C3-6 원인 문장**: BoardSimulation `_fall`이 그 칸 다리의 시작 상태 = 펼침 ∧ 지금 = 접힘이면 `core.fail.fell_water.bridge_folded`/`fell_void.bridge_folded`("다리가 접혀서 물에 빠졌어." 💭 "스위치를 눌러서 다리가 접혔을까?") — 처음부터 접힌 다리(W1 꼴)는 옛 문장 | `test_p5_i0_fields.gd` ①②(통과 3 · 실패 3 exact · 경고 · 확장 키) · `test_puzzle_fog_reveal.gd` ①④(그려짐 = 노드 실제 보임 · 타일 안개 1 · 없는 보드 = 숨음 · 실패 패널 LocText 키) · `test_failure_cause_variants.gd` ①(물·구멍 · 누르지 않음 · 처음 접힘 · 두 번 누름 · 펴고 다시 접음) · `test_schema_export.gd` · 변이 M01~M05·M10~M12·M21 | 제품 + 검증 + 정본 |
| 16 | CR-WB2(선택) | `LowPolyFactory._slab`·`_rod` 지우고 `LowPolyCosmetics.slab`·`rod`(같은 본문) | 공장 생성기 시험 10 그대로 통과(삼각형·결정성·충돌) | 정리 |
| 17 | 창 모드 + xx | **창 확인 대기** — 4절 | — | 대기 |
| 18 | Core 0.2.0 | `CORE_VERSION` · `project.godot config/version` = 0.2.0 · CHANGELOG `[0.2.0]` 절(이름으로 — 자산 키 38 · 새 선택 필드 · 월드 완료 흐름·끝 화면 · 힌트 2·3단계·함께 풀기 · 안개 · 연결 표시 · 장치 모양 · 원인 문장 · 검증기·스키마 내보내기 · G-1·G-3 도구 · 이 단계 수정) + 옛 묶음 머리 `[0.1.0]` · 깨진 시험: `test_core_version_is_semver_0_1_0` → `…0_2_0` · SD-T01 고정 견본 `tests/fixtures/saves/v1/new_default.json` `core_version` 0.2.0(새 저장 = 지금 Core — 옛 판 저장 견본 셋은 그대로) | 미리 합치기 1차 run의 실패 3 = 정확히 이 둘 | 버전 |

(동결 기준 커밋 · 실행 결과는 5절)

## 2. 콘텐츠 미리 합치기 (병합·push 금지 가지 `p5-i0-content-probe` — 이 세션 scratchpad 작업 트리)

(작성 중)

## 3. 콘텐츠 요청 · Queen 결정 요청

(작성 중)
