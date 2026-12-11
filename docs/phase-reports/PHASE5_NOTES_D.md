# Phase 5 메모 — P5-D 단계 3 (자동 대리 점검 W2~W4) (작업자 메모, 정본 아님)

> 지시: Queen → P5-D(2026-12-12). 지시문 = `PHASE5_STEP3_BRIEF.md` 1절 · 3절 · 4절(공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절). 기준 커밋 `ec71a0c`
> (`git merge-base --is-ancestor ec71a0c HEAD` 참). 소유 = `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · 이 메모.
> 읽은 것: `PHASE4_NOTES_{D,FT,I2}.md`(AUTO-P4-01 틀 · ⑥ 값 검출기 · w1_full) · `PHASE5_NOTES_{E1,E2,P}.md`(월드 완료 흐름 · 힌트 2·3단계·함께 풀기 · 안개) ·
> CODING_ENGINE 3.3절(ED-CUR 삽입 커서) · `presentation/editor/{block_editor,block_view,param_popover,program_area_view}.gd` · `core/domain/coding/program_model.gd`
> (tap_target · AUTOFILL · define_function · declare_variable) · 월드 데이터 4개. **Godot 실행은 Queen "CI 끝" 뒤**(지시) — 그 전은 코드·조사만.

## 1. 진행

| # | 일 | 상태 | 커밋 |
|---|---|---|---|
| ① | 월드 데이터 대본 `p4_worlds.gd`(w<n>_full · all_worlds) + `p4_plans.gd` 고정 목록 지움 | 코드 끝 — 실행 대기(CI 끝 뒤) | |
| ② | `p4_flow.gd` 새 대상·걸음·검출기(prog 자리 · set_value · 유령 맞춰 끌기 · ⑥ chip·map·ending · ⑦ ux) + 분석기 | 코드 끝 — 실행 대기 | |
| ③ | `p4_main.gd --save=worlds_done:<k>` · 런처 대본별 기본값 | 코드 끝 — 실행 대기 | |
| ④ | headless 실행 W1~W4 · all_worlds | 대기 | |
| ⑤ | 고장 시험(제품 고장 넣고 되돌림) | 대기 | |
| ⑥ | 창 모드(잠금 확인) | 대기 | |
| ⑦ | 끝 CI `--phase 5` | 대기 | |

## 2. 만든 것 · 바꾼 것

(실행 뒤 채움)

## 3. 정본과 다르게 한 곳 · 정한 것 (N-Dnn)

(실행 뒤 채움)

## 4. 실제로 돌린 명령과 결과

| 때 | 명령 | 결과 |
|---|---|---|
| 시작 | `git merge-base --is-ancestor ec71a0c HEAD` | 참 |

## 5. Core 결함 · 콘텐츠 결함 · 관찰

- **ui_tour.gd(Core — 동결, 고치지 않음)**: module_id 문자열 0(R-8 위반 아님). 다만 W2 모드 대표 화면 6이 **W1 하나에 묶임** — 퍼즐 = `_sample_stage()`(월드 카드 차례 첫 월드의 첫 열린 스테이지 = W1 s01) · 보상 = `ui.open_modal(&"reward", {})`(**빈 인수** — 마지막 결과가 없으면 빈 상태 보상 화면 = P4 교훈 RB-05 꼴) · 끝 화면·4섬 월드맵 상태·힌트 2·3단계 없음. → 단계 6 Core PATCH 후보(제안: 대표 화면 표에 `ending` · 보상 = 실제 판 결과로 · 퍼즐 = 월드마다 첫 스테이지). 이번 자동 점검은 이 빈 곳을 **실제 플레이 길**(아래 ⑦ ux 걸음)로 채운다.

## 6. Queen 결정 요청 · 변경 요청

(실행 뒤 채움)
