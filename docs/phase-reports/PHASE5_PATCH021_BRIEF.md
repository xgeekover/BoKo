# Phase 5 Core PATCH 0.2.1 작업자 브리프 — P5-F1 (Queen, 2026-12-12 · 근거 CD-1~CD-5)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2절·3절(메모 `PHASE5_NOTES_F1.md`, 커밋 신원·끝 두 줄, 개인 경로 0, R1 함정). 근거 = `PHASE5_NOTES_D.md` 5절 CD-1~CD-4 · O-2(자동 대리 점검이 실제 셸에서 찾은 Core 결함, what-if 6절) · 동결 규칙 = MODULE_SYSTEM 10.3절(0.2.0 뒤 Core 변경 = **Core PATCH**, 보고서 "Core 쪽 변경 목록"에 사유와 "월드 추가가 Core를 요구했나"). 결정 = BRIEF D-101.

## 1. 왜 지금

새 세 월드가 Core의 기존 기능(미리 만든 변수 · 입력 자리 식 · 팔레트 넘김 안 튜토리얼 대상)을 처음 실제로 썼고, 그 기능의 **기존 결함**이 드러났다 — W2는 s01 튜토리얼에서 「건너뛰기」밖에 못 하고, W4는 GUI로 변수 스테이지를 못 푼다(headless 시험·콘텐츠 검증은 해답 JSON이 편집기를 거치지 않아 못 잡음). 측정(단계 4)·반박 검토(단계 5)를 고친 Core 위에서 하려고 지금 고친다. **새 기능을 만들지 않는다** — 정본에 이미 있는 동작(CODING_ENGINE `ProgramModel.empty(preset_variables)` · UI_UX_SPEC "키보드만으로 = 블록 편집 전부"(UX-H09) · 탭만으로 만들기(PRD 페르소나 A) · UX-A01)을 맞춘다. R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다. `modules/**`는 고치지 않는다.

## 2. 할 일 (번호를 메모 반영표에 그대로)

1. **CD-1 미리 만든 변수**: 스테이지를 열 때 프로그램에 팔레트 `preset_variables` 선언이 들어가게(`StageManager._restore_program` — 빈 프로그램 = `ProgramModel.empty(preset_variables)`). 시작 프로그램·초안에 프리셋 선언이 없을 때의 규칙을 정본(CODING_ENGINE · DATA_MODEL)에서 확인하고 없으면 정한다(권장: 같은 id 선언이 없으면 프리셋 선언을 더함 — 사용자 블록은 건드리지 않음, 옛 초안 호환). 처음 값을 바꾸는 편집기 길이 정본에 있는데 화면에 없으면 메모(필요 여부 — W4 기준 해답이 프리셋 처음 값을 바꾸지 않으면 결함 아님으로 기록).
2. **CD-2 입력 자리에 식 넣기(Queen 방향 — D-101)**: 끌기 말고 **탭·키보드로도** 숫자 칩 자리(`accepts_expression` 입력)에 값 블록(변수·계산)을 넣는다. 방향: 칩을 고르면(칩 누름 = 말풍선이 열린 상태, 또는 키보드로 그 칩에 초점) **그 입력 자리가 탭 삽입 대상**이 되고, 그때 팔레트의 값 블록을 누르면(키보드 Enter) 그 자리에 들어간다 — 끌기와 **같은 EditOp**(새 편집 연산 만들지 않음). 말풍선에 한 줄 안내(Core 문장 — "변수 블록을 눌러 넣을 수도 있어" 꼴, ko·en, 글자 수 규칙). 넣은 식을 빼면 리터럴로 돌아가는 길(이미 있으면 확인만) · 키보드로 칩에 초점을 옮기는 길(지금 없음 — `block_editor._handle_key`) · 힌트 3단계 유령이 칩 자리 식을 같은 길로 넣게. 정본 UI_UX_SPEC(ED-CUR3 확장 — 편집 커서 절) · CODING_ENGINE(편집 연산 표에 입력 경로만) 문구. 다른 방향이 더 낫다고 판단되면 바꾸기 전에 메모 Queen 결정 요청으로(구현 전에 멈추지는 말고, 이 방향으로 하되 사유를 적는다).
3. **CD-3 코치 구멍과 팔레트 넘김**: `coach_target("palette_block:<id>")`가 대상 타일을 넘김 영역 안에 보이게 한 뒤(`palette_view.reveal_tile` — P5-D의 말이 엇갈린다: 최종 보고 = "이 한 줄은 효과 없음", 메모 5절 = "이 한 줄로 W2 s01 통과". 메모 6절 what-if를 읽고 실제로 재현해 정한다) 구멍을 **보이는 사각형**(넘김 영역 자름 반영)으로. 팔레트 ▼·휠이 어둠에 막히는 문제도 함께(대상이 이미 보이면 필요 없을 수 있음 — 판단 기록).
4. **CD-4** 「변수 만들기」 단추 UX-A01(≥ 64 — 보조 그룹 대상 아님) · 같은 띠의 다른 단추도 함께 확인.
5a. **CD-5 끝 화면 넘침**(창 모드 CI `20261211T221021Z-ac17ae7-90k1` W1 — UX-A03 `test_no_clipping_or_overlap_matrix` 33건): `ending` 화면 `Card/Box/Title`·`Line`·`Stats/Worlds/Value`가 **xx · 큰 글자**에서 폭 1411 px로 화면 밖(모든 해상도·배율). 글 줄바꿈·폭 상한 등으로 고치고(UI_UX_SPEC 끝 화면 절 · 글자 수 규칙 그대로 — 넘침을 "가짜 언어라 괜찮다"로 넘기지 않는다, P4 교훈), 같은 꼴의 다른 새 화면(월드맵 🎬 칸 · 보상 새 줄 · 함께 풀기 · 🤝 칩)도 같은 조건에서 본다. 창 모드 짝 확인은 Queen 허락 뒤.
5. **O-2(선택)** `presentation/app/debug/ui_tour.gd` 대표 화면을 데이터에서(첫 월드 고정 아님) · 보상 화면을 실제 인수로 · 끝 화면 추가. 시간이 모자라면 메모에 남기고 건너뛴다.
6. **Core 0.2.1**: `core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · CHANGELOG `[0.2.1]`(고친 것 이름으로 — 각 항목에 "기존 결함 · 새 월드가 처음 씀") · 버전 글자 시험 · 새 저장 견본(`tests/fixtures/saves/v1/new_default.json`) — 모듈 `minimum_core_version` 0.2.0은 그대로 호환.
7. **시험**: 결함마다 실제 셸 경로 시험(그려진 값 · 실제 목적지 · 키보드 길 — 모델 사전만 보는 단언 금지) + 변이로 판별력. 그리고 **P5-D 대본**(`tools/development/auto_playcheck/run_p4_flow.sh` — `w2_full` · `w4_full` · `all_worlds`)을 headless로 돌려 **우회 없이 끝까지** 통과(CD-2 걸음의 `drag_only` 표시는 대본 소유자 몫 — 끌기 대신 탭 길로 바꾸는 것은 P5-D 파일이니 메모에 "대본 요청"으로).

## 3. 소유 · 함께 일하는 작업자

- 소유 = `core/**` · `presentation/**` · `localization/**` · `project.godot` · `CHANGELOG.md` · 정본 문서 해당 절(UI_UX_SPEC · CODING_ENGINE · DATA_MODEL · ARCHITECTURE) · **새** 시험 파일(`tests/**/test_p5_f1_*.gd` 꼴) · 버전 시험 · 새 저장 견본.
- **P5-I가 동시에 `tests/**`를 고치고 있다**(가지 `worktree-agent-ad20342680ebd0795`). 기존 시험 파일을 고쳐야 하면 먼저 `git diff --name-only main...worktree-agent-ad20342680ebd0795`에 그 파일이 있는지 보고, 있으면 고치지 말고 메모 "시험 요청"으로(Queen이 병합 때 맞춘다). `tools/**`도 고치지 않는다(대본 = P5-D 몫 — 병합됨).

## 4. 검증 · 끝낼 때

- 마지막 커밋 위 깨끗한 트리에서 `tools/ci/run_ci.sh --phase 5`(headless): 시험 실패 0 · CU1 PASS · M3·M6 `modules=4 errors=0` · S1 44 · 그 밖 실패는 R3 · PR1(not_run)뿐. G-1 목록은 그대로 PASS여야 한다(이 PATCH는 콘텐츠 병합이 아님).
- P5-D 대본 headless `w2_full`·`w4_full`·`all_worlds` 우회 없이 통과 줄을 메모에.
- 창 모드: 화면 잠금 확인(`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`). 풀려 있고 Queen이 허락하면 `caffeinate -dimsu`로 대본 창 실행 — 허락 없으면 headless까지.
- 메모(반영표 1~7 · 돌린 명령과 결과 · 정본 다르게 한 곳 · 시험 요청 · 대본 요청 · Queen 결정 요청) 커밋. R1·R2 0. 최종 응답 40줄 이하. **push 금지.**
