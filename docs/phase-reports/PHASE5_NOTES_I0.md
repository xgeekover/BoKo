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

**동결 기준 커밋 = `000836a`**(브랜치 `worktree-agent-a30aef19af9a26b9a` — 이 뒤는 메모 줄뿐, 태그 = Queen) · 실행 결과는 5절.

## 2. 콘텐츠 미리 합치기 (병합·push 금지 가지 `p5-i0-content-probe` — 이 세션 임시 작업 트리, 커밋은 그 가지에만)

- 만든 법: `81b7b00` + 콘텐츠 세 가지 no-ff 병합(W2 `1960546` · W3 `746e6f9` — s05 다시 만든 뒤 `fog_reveal`까지 · W4 `6b055a2`, 충돌 0) + Core 버전만 임시 0.2.0(커밋 `fb438c6`) → 1차 · 그 위에 이 가지(`7f02ba0`) 병합 → 2차. 판정은 참고(`--phase 5` — CU1 = 콘텐츠 병합 목록 0이라 FAIL 정상, PR1 = `--rehearsal` 안 줌).

| 차례 | run | testcase · 실패 | 모듈 검증 | 남은 실패와 설명 |
|---|---|---|---|---|
| 1차(I0 수정 전) | `20261211T173155Z-fb438c6-bmra` | 1,585 · **3**(V5) · R3 `failed=1`(SD-T01) | M3·M6 `PASS modules=4 loaded=4 errors=0 warnings=1 stages_solved=44` · S1 44 = 44 | ① `test_core_version_is_semver_0_1_0`(2 — 버전 글자 단언) ② SD-T01 `test_new_save_has_required_defaults`(새 저장 고정 견본 `core_version` 0.1.0) — **둘 다 Core 몫(버전 올림이 깨는 시험) → 18번에서 고침**. 경고 1 = W4 s01 `STAGE_PALETTE_INCONSISTENT`(의도 — C4 N-C4-1). 콘텐츠 몫 실패 0 · 시험 고정 목록 단언 실패 0(P5-T 열거화 덕) |
| 2차(I0 수정 뒤) | `20261211T181123Z-8e1344c-0rs2` | 1,598 · **0** · R1 `required=653 missing=0` · R3 `failed=0 not_executed=9` | M3·M6 `PASS modules=4 loaded=4 errors=0 warnings=1 stages_solved=44`(경고 = 위 W4 s01 하나 — `presentation` 모르는 키 경고 0 · `fog_reveal` 참조 오류 0) · S1 44 = 44 | CU1(콘텐츠 병합 목록 `merges=0` — 정상) · PR1(`--rehearsal` 안 줌) · R3(창 모드 9 미실행)뿐 → **남은 시험 실패 0 — 콘텐츠 요청으로 설명할 실패도 0**(3절 요청은 실패가 아니라 이제 쓸 수 있게 된 것) |

- C3 덫 데이터 점검(2차 가지): 스크래치 스크립트(`c3check.gd` — 커밋 안 함, 제품 정적 함수 그대로)로 W3 덫 스테이지 s03·s05·s07·s09·s10마다: `BoardFog.reveal_of` = `switch_1`·`bridge_1` · 화면 `link_marks_of` = 연결 1개(스위치 → 다리, 두 끝 모두 `fog_reveal` 안 — 안개 속에서도 그려짐) · 보코를 스위치 칸에 두고 손 → 다리 칸으로 한 걸음 = `core.fail.fell_water.bridge_folded` — **5/5**
- CT-T05 판별(2차 가지, 되돌림): C4 제안 W4 행을 `content_rules.json`에 임시로 넣고 CT-T05만: 지금 시험 = PASS(s05 새 블록 = `value_variable`·`variable_change` 2개 + 사유) / 숫자 칩 빼기를 지운 옛 꼴 = **FAIL** `space_adventure.s05 새 블록 3개 [variable_change, value_number, value_variable]`(C4 CR-C4-2 그대로 재현) — 두 파일 되돌림, 가지 트리 깨끗

## 3. 콘텐츠 요청 (어느 월드 · 무엇 — 모두 단계 2 모듈 PR 안에서, Core·tests 변경 없이)

| # | 월드 | 무엇 |
|---|---|---|
| CQ-1 | W2 · W3 · W4 | 목표 칩 `label_key` 범주가 생겼다: 키 꼴 = `<module>.stage.<id>.goal.<name>`(`<name>` = 소문자·숫자·`_` — C2 제안 `.goal.0`도 듦) · 글자 수 30/64 · 문장 규칙. **C4 제안 꼴 `<id>.goal.*`(stage 없이)는 이 범주에 들지 않는다** → stage 꼴로. 넣을지는 각 작업자(C2 s04~s07 · C3 s03·s07~s10 · C4 s11 "쉬는 신호등" 등 — 보관 문구 그대로 가능) |
| CQ-2 | W3 | `fog_reveal` 이름·뜻 그대로 확정 · s03·s05·s07·s09·s10 데이터가 새 검증(`REF_UNKNOWN_ID`)을 통과(2차). Q-C3-2 세 조건의 Core 몫 = ① 연결 표시(UI_UX_SPEC 6.17절 — 버섯 스위치 → 덩굴 다리 점선 · 손잡이·다리 모양) ③ 원인 문장 `core.fail.fell_water.bridge_folded` 들어감. s05 `endless_loop` 끝은 Core 원인 문장 없음(Q-I0-3) — 지금처럼 힌트 1 `for_failure_codes`가 맡음 |
| CQ-3 | W4 | CR-C4-7·8 들어감 → Q-C4-3 s11 "쉬는 신호등" 조건 ①③ 충족(재설계 불필요 — 쉬는 신호등을 켜 버리면 `core.fail.goals_not_met.entity_state.keep`, 단 첫 미달 목표가 앞 순서(보석)면 그 문장) · `core.var.fuel`·`core.npc.tangly.name` Core에 있음(선택 — s06 이름표 · 탱글이 이름 키를 바꾸려면 이 PR 안에서) · content_rules W4 행의 `two_new_blocks_reason`은 숫자 칩을 뺀 셈으로(C4 제안 s05·s06·s08·s09·s11 그대로 맞음) |
| CQ-4 | W2~W4 | `presentation` 안 키는 알려진 6개만(그 밖 = 경고). 세 월드 지금 데이터는 경고 0(2차) |

## 4. 창 모드 + xx 의사 로캘 (17번) — **창 확인 대기**

- `ioreg -n Root -d1` = `CGSSessionScreenIsLocked=Yes` — 시작 전(Queen 확인과 같음) · 끝 전 (2026-12-12 18:49 UTC — 여전히 `Yes`) 두 번 확인. 브리프대로 headless까지만.
- headless로 본 것: 새 화면 그리기 시험(끝 화면 · 월드맵 고르기 칸 · 안개 · 유령 띠 · 함께 풀기 · 🤝 칩 · 보상 새 줄 — 단계 1 작업자 시험 + 이 단계 안개·연결·목표 칩 시험)은 headless 전체 실행에서 통과. **Expanded·Compact × ko·en·xx 창 확인은 하지 않음** — 잠금이 풀리면 `caffeinate -dimsu tools/ci/run_ci.sh --phase 4 --windowed --w2`(Queen이 사용자에게 잠금 해제 요청).

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor 81b7b00 HEAD` | 참 |
| `tools/ci/g --headless --path . --import` · `--script res://tools/ci/check_scripts.gd` | 0 · `CHECK files=630 errors=0` |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=716` |
| `validate_modules.gd -- --export-schema res://docs/module-system/schema` | `stage.schema.json`만 바뀜(+14줄 — `fog_reveal`) · MT-165 4/4 |
| `run_tests.sh --add` 새·바뀐 suite(i0 필드 · 스키마 · P5 필드 · 실패 원인 · 시뮬레이션 · 콘텐츠 규칙 · 안개 덫 · 장치 모양 · 퍼즐 단위 · 목표 칩 · 리그) | 모두 0 failures |
| `BOKO_CI_PHASE=4 tools/ci/run_tests.sh`(headless 전체 — 커밋 전 작업 트리) | `1598 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans` |
| 변이 실행기 `build/scratch/p5i0/mutate.py`(커밋 안 함 — 하나 넣고 suite 실행 뒤 원래 글로) | **22 모두 잡힘**(M01~M21 + M20b, 살아남음 0) — M20 첫 꼴은 안 쓰는 변수 경고로 컴파일이 깨져 판별이 아니어서 컴파일되는 꼴 M20b로 다시 |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` | 0(`R1 ALL PASS` checks=192 — 메모가 생긴 뒤; 메모 전에는 아직 없는 이 파일을 가리키는 줄 하나만 MINOR) · 0(추적 파일 변화 없음) |
| `extract_planned_tests.py` | `PLANNED_TESTS RESULT: PASS total=657 r4=pass` |
| `check_brand.sh` · `pre_import_check.py` · `check_module_texts.py modules/adventure_island` | PASS · PASS · PASS keys=147 |
| **`tools/ci/run_ci.sh --phase 4 --rehearsal`**(커밋 `000836a`, 깨끗한 트리) | run **`20261211T181257Z-000836a-9t0k`** — `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 하나**(`not_executed=9 failed=0` — 창 모드 9, 예상). C6 `1598 test cases | 0 errors | 0 failures | 0 flaky | 0 skipped | 0 orphans`(1,058 s) · **PR1 PASS** `PLUG_REHEARSAL RESULT: PASS worlds_before=1 worlds_after=2 diffs=0`(1,059 s) · V1~V12 PASS(V3 `CHECK files=630 errors=0`) · **R1 `required=645 missing=0`**(636 실행·통과 + 창 9) · R2 · R4 `planned_total=657` · R5 · M1~M7 PASS(`checks=157 stages_solved=12`) · S1 · PI · L1 `violations=0 files=716` · T1 · G1 `dirty=False` |
| `--phase 5` 참고(같은 XML로 `check_required_tests.py --phase 5` + `check_core_untouched.sh --list`) | `REQUIRED_TESTS RESULT: FAIL phase=5 required=653 missing=0 failed=0`(executed_passed 644 + 창 모드 not_executed 9 — FAIL은 창 9 때문뿐) · `CORE_UNTOUCHED_LIST RESULT: FAIL merges=0`(콘텐츠 병합 전 — 정상). 판정 그 밖 0 |

| 변이 | 잡은 시험(실패 testcase) |
|---|---|
| M01 fog_reveal 검사 호출 없음 · M02 모르는 키 경고 없음 · M03 참조 검사 없음 | i0 필드 1 · 1 · 1 |
| M04 안개가 fog_reveal 무시 · M05 build가 안 읽음 | 안개 덫 3 · 4(+오류 1) |
| M06 fog_changed 안 이음 · M07 처음 값 안 넣음(CR-P1) | 안개 덫 1 · 4 |
| M08 연결 표시가 안개 무시 · M09 연결 안 넣음 · M10 구름 표시가 fog_reveal 무시 | 안개 덫(오류 49) · 2 · 1 |
| M11 접힌 다리 판정 없음 · M12 시작 상태를 안 봄 | 실패 원인 + 안개 덫 10 · 실패 원인(오류 8) |
| M13 keep 표시 없음 · M14 평가기가 keep 안 씀 | 실패 원인 2 · 2 |
| M15 장치 모양 그대로(색만) · M16 연출 끝 모양 다름 | 장치 모양 26 · 4 |
| M17 칩이 label_key 무시 · M18 화면이 안 넘김 | 목표 칩 3 · 1 |
| M19 옛 material_override · M20b 투명 표면도 칠함 | 리그 4(+1) · 1 |
| M21 스키마에서 fog_reveal 뺌 | 스키마 2 |

## 6. 정본과 다르게 한 곳 · 내가 정한 것 (N-I0)

- **N-I0-01** 연결 표시(UI_UX_SPEC 6.17절)는 **새 화면 요소**다 — 브리프 8·15번 "스위치 → 다리 연결을 보드에서 모양으로"를 정본에 없던 그림(점선 + 화살촉)으로 정했다. 3D 노드를 늘리지 않으려 2D 칸 표시 층(구름 그림과 같은 묶음)에. W1 s07·s11(스위치 → 다리)에도 보인다 → Q-I0-1.
- **N-I0-02** 장치 켜짐 모양 = 등 크기·높이 + 빛 고리(TorusMesh 하나 — 장치·컨베이어마다 노드 1). 9.8절 허브 소품이 아니라 퍼즐 보드 엔티티 모양 — 수치는 내가 정함(`EntityView.LAMP_SHAPES`).
- **N-I0-03** 원인 변형 키 이름 `.bridge_folded`·`.entity_state.keep`과 문장(ko·en)은 내가 정함(UI_UX_SPEC 6.8절 표에 적음). **CODING_ENGINE 10.3절 변형 표는 고치지 않았다** — 브리프 소유 목록에 `docs/coding-system/**`이 없다 → Q-I0-5.
- **N-I0-04** "이번 실행에서 접힘" 판정 = 그 칸 다리의 스테이지 **시작 상태** = 링크 켜짐 상태(펼침) ∧ 지금 = 꺼짐 상태(접힘). 새 불변 필드 `_ent_start_states`(BoardSimulation 필드 분류표 ②에 등록 — 스냅숏·`state_key` 불변, 결정성 그대로).
- **N-I0-05** keep 판정 = 목표 상태가 그 엔티티 시작 상태와 같다(구름 발판 같은 주기 엔티티는 틱 0 상태). 메시지 인수 `keep`은 메모리 값(GoalStatus.message_args — to_dict에 안 들어감).
- **N-I0-06** `presentation` 모르는 키 경고 자리 = StageRules(G7 — 부팅·CLI 모두), `x_` 확장 키는 스키마 해석기(`warn_unknown`)와 같게 조용히.
- **N-I0-07** 탱글이 이름 키를 Core 카탈로그 `explore.json`에 둠(허브 NPC 문장과 같은 파일). 글자 수 범주 = `block_name`(NPC 이름 행 8/18)에 정규식 한 줄.
- **N-I0-08** CHANGELOG 머리 구조: `[Unreleased]`(동결 뒤 변경 자리) → `[0.2.0]` → `[0.1.0]`(Phase 0~4 옛 묶음 — 내용 그대로, 머리만) → Q-I0-4.
- **N-I0-09** 옛 리그 시험의 "모자 물듦" 단언(`material_override` 있음)을 "표면 0 덮어쓰기 있음 · `material_override` 없음"으로 — 제품이 CR-WB1대로 바뀐 자리(뜻 같음, 약화 아님).

## 7. Queen 결정 요청

- **Q-I0-1**(N-I0-01) 연결 표시를 W1(s07·s11)에도 보이는 것 수용 — W2 기준 그림 후보에 차이가 생긴다(사람 확인 몫). 아니면 "덫 스테이지만"(데이터 표지 필요 — 새 선택 필드)이 되는데 동결 전 결정이 필요.
- **Q-I0-2** `presentation` 모르는 키 = 경고(R-5 그대로) 확인 — 오류로 올리면 앞으로 오타가 격리로 드러나지만 R-5와 다르다.
- **Q-I0-3** W3 s05의 `endless_loop` 끝(감지 프로그램이 접힌 다리 앞 물을 막힘으로 보고 맴돎)에는 Core 원인 문장을 두지 않았다 — 끝없는 반복의 원인을 다리로 단정할 수 없다. C3 힌트 1 `for_failure_codes`가 덫 힌트를 먼저 권한다.
- **Q-I0-4**(N-I0-08) CHANGELOG 머리 구조.
- **Q-I0-5**(N-I0-03) CODING_ENGINE 10.3절 실패 변형 표에 두 행(`fell_water`·`fell_void` `.bridge_folded` · `goals_not_met.entity_state.keep`) — 소유자(Queen/정본 동기화)에게.
- **Q-I0-6** 동결 표지(태그) = Queen — 동결 기준 커밋 = **`000836a`**(위 끝 CI가 본 깨끗한 트리 — 코드·시험·정본 전부)(이 메모 줄만 뒤에 더해짐).
- **Q-I0-7** 창 모드 + xx(17번) = 창 확인 대기 — 잠금 해제 뒤 누가 돌릴지(동결 뒤라도 화면 결함이 나오면 Core PATCH).
