# Phase 5 단계 6 수정 라운드 브리프 — P5-F2 Core PATCH 0.2.2 · P5-C5 모듈 수정(G-1′) · P5-I2 시험·대본·G-1 도구 (Queen, 2026-12-12)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2절·3절(메모 `PHASE5_NOTES_<글자>.md`, 커밋 신원·끝 두 줄, 개인 경로 0, R1 함정). 근거 = 단계 5 반박 검토 `docs/phase-reports/PHASE5_REVIEW.md`(R-α RA-01~08 · R-β RB-01~09 — 각 항목의 재현·파일:줄·제안을 그대로 읽는다. 검토자의 `build/scratch/` 대본·견본은 남아 있지 않다 — 재현 설명대로 다시 만든다). 결정 = BRIEF D-103. 동결 규칙 = MODULE_SYSTEM 10.3절(0.2.0 뒤 Core 변경 = **Core PATCH** — 보고서 "Core 쪽 변경 목록" · 모듈 수정 = **G-1′**).
> 판정 원칙(P4-I1): 제품이 맞으면 시험 준비를 고치고, 제품이 틀리면 결함으로 고친다. 판정 뜻을 약하게 하지 않는다. 화면 시험 = **그려진 값 · 실제 목적지 · 키보드 길**. 고칠 때마다 **고친 줄을 되돌려 시험이 실패하는지**(변이) 본다 — 시간 경쟁·Tween은 특히(D-102 교훈: 첫 시험이 고침 없이도 통과했다).
> R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다.

## 0. 세 작업자의 파일 소유 (같은 파일을 둘이 고치지 않는다)

| 작업자 | 소유 | 고치지 않는 것 |
|---|---|---|
| **P5-F2** | `core/**` · `presentation/**` · `localization/**` · `project.godot` · `CHANGELOG.md` · 정본 `UI_UX_SPEC.md` · `CODING_ENGINE.md` · `DATA_MODEL.md` · `MODULE_SYSTEM.md` · `GAME_DESIGN.md`(본문 — 월드 짝 문서 제외) · 새 시험 `tests/**/test_p5_f2_*.gd` · 기존 시험 `tests/integration/ui/test_p5_f1_chip_tap_target.gd` · `tests/integration/ui/test_ending_screen.gd` · 보상 화면 시험 파일 · 버전 시험 · 새 저장 견본 | `modules/**` · `tools/**` · 위 밖의 `tests/**` |
| **P5-C5** | `modules/**`(세 새 모듈) · `tools/development/content/**` · `docs/game-design/worlds/*.md` · `tests/module/content_rules.json` | `core/**` 등 Core 경계 · 다른 `tests/**` · `tools/ci/**` |
| **P5-I2** | `tests/**`(F2·C5 몫 빼고) · `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `tools/ci/check_core_untouched.sh`(+ 그 시험·견본) · `docs/quality/TEST_PLAN.md` | Core 경계 · `modules/**` · `tools/ci/check_core_untouched.json`(Queen이 병합마다 줄을 더함) · `MODULE_SYSTEM.md`(G-1 정의 문구는 메모 "정본 요청"으로 — Queen이 F2 병합 뒤 반영) |

다른 쪽 파일이 필요하면 고치지 말고 메모 "요청"으로. 정본 문서 행 추가가 필요한 F2 시험 ID는 메모로(Queen/I2가 TEST_PLAN에).

## 1. P5-F2 — Core PATCH 0.2.2 (메모 `PHASE5_NOTES_F2.md`)

1. **RB-01 (important) 「변수 만들기」·⋯ 메뉴 키보드 길**: 프로그램 영역 머리줄 도구(`BlockView.Part` role `tool` — 「변수 만들기」 · ⋯ 「모두 지우기」 등)를 키보드로 닿게(Tab 정지점 + Enter 또는 프로그램 영역 키 — UI_UX_SPEC §5.11 표에 행). 꺼진 변수 타일도 ↑↓로 닿아 Enter = 이유 말풍선(지금은 건너뜀)인지 판단해 정본과 맞춘다. **시험: 실제 셸에서 키 이벤트만으로 W4 s07(프리셋 없음 — 변수를 만들어야 함)을 ★3**(R-β `kbd_main.gd` 꼴 — 저장 준비만 예외) + 변이. s12는 같은 길이면 읽기로, 가능하면 돌려서.
2. **RB-02 식 알약 키보드 고르기·빼기**: 칩 자리·◇ 칸에 들어간 알약을 키보드로 골라 빼거나 바꾸는 길(예: 선택 문장에서 Enter가 알약 이름 칩을 열고 그 말풍선에서 Delete = 알약 빼기 → 칩 숫자 돌아옴, 또는 → 로 식 칸에 내려가기 — 정본 §5.11과 맞게 하나 고르고 사유). 시험: 키만으로 알약 넣기 → 빼기 → 리터럴 돌아옴.
3. **RA-03·RB-07 칩 삽입 대상의 수명(Queen 결정 D-103)**: 0.2.1에서 칩을 한 번 누르기만 해도 커서가 칩에 남아 **W1에서도** 다음 탭 자리가 바뀌었다. 결정 = **칩 삽입 대상은 그 칩이 "골라진 동안"만**: 값 블록을 넣지 않고 말풍선을 닫으면(Esc · ✓ · 프로그램 영역 다른 곳 누름) 삽입 커서는 칩을 열기 전 자리로 돌아간다. 말풍선이 열린 채 **값 블록** 타일 누름(키보드 Enter) = 그 칩 자리(지금 그대로) · **문장 블록** 타일 누름 = 말풍선을 닫고 돌아간 자리에 넣기. 키보드 길(말풍선 → Shift+Tab 팔레트 → 값 블록 Enter)은 그대로 되어야 한다 — 팔레트로 초점이 옮겨 가는 것은 "닫기"가 아니다. 칩이 대상인 동안 그것이 **화면에 보이는지**(ED-CUR1 커서 막대)는 창 확인 목록. 정본 ED-CUR1(CODING_ENGINE) · UI_UX_SPEC §5.2·§5.5 문구. 시험: W1 꼴 팔레트로 "칩 열기 → Esc → 탭 = 끝에" · "말풍선 열린 채 문장 타일 = 원래 자리" + R-β 대조 실측(s05·s06 키보드 ★3)이 그대로.
4. **RB-05 C2c 말풍선 Shift+Tab 방향**: 칩 3개 문장(`variable_set` + `op_add`)으로 앞·뒤 방향을 가르는 단언(지금 시험은 칩 2개라 +1 = −1).
5. **RA-06 보상 화면 건너뛰기**: `reward_screen.gd` `finish_animation`도 별 `pop_in` Tween을 모아 멈추고 크기 1(끝 화면 CD-7과 같은 꼴). 시험 = 별이 튀는 중 끝내기 → 6틀 그대로(+ 되돌림 변이).
6. **RA-05 CD-7 시험 넓히기**: 두 별이 함께 튀는 50 ms 창에서 끝내기(`test_ending_screen.gd`) — "마지막 pop만 멈춤"·"첫 pop만 멈춤" 변이를 잡는지.
7. **RA-08 런타임 검증기 심볼릭 링크 = 오류**: 모듈 검증기 G0 인벤토리에서 링크(파일·폴더) = 오류 코드(외부 모듈 대비 — 지금은 C0b만 막음). 시험은 실행 중 임시 폴더에 링크를 만들어(저장소에 링크 파일을 커밋하지 않음). MODULE_SYSTEM 해당 절 문구.
8. **RB-06 긴 프로그램 넘김(한정)**: Compact W4 s12에서 바꿔야 하는 칩이 처음 36%만 보이고 넘김 수단은 8 px 막대뿐. 이번 PATCH 범위 = ① 칩을 누르거나 키로 고르면(그리고 블록을 넣은 뒤) 그 대상이 넘김 영역 안에 보이게 넘김 ② 프로그램 영역 넘김 막대 두께를 테마 값으로(정본 수치가 없으면 정하고 사유). 머리줄 접기·넘김 단추 같은 배치 변경은 하지 않고 메모 "Phase 6 후보"로. 전·후를 R-β 측정 꼴(`measure.gd` — 칩 노출 %)로 잰다.
9. **독자 IP 위험 줄이기(RB-08 — Queen 결정 D-103)**: 포리·소리 버섯 갓(`presentation/procedural/lowpoly_cosmetics.gd` `acc_mushroom_cap` — 분홍 갓 + 흰 점 = 알려진 캐릭터와 닮을 위험 중간~높음)을 **흰 점 없는** 숲섬 고유 무늬로 바꾼다(자산 키 그대로 · 색은 숲 팔레트 — GAME_DESIGN §9.8 행 갱신 · 기존 생성기 시험 통과 + 새 꼴 단언). 다른 IP 항목은 사람 확인 목록(바꾸지 않음).
10. **Core 문구(RB-09)**: 끝 화면 한 줄 `core.ui.banner.ending_line`의 "꽂히면"(개발 쪽 비유 → 아이 말로) · `core.fail.goals_not_met.entity_state.keep.hint`(되짚어 묻는 꼴 → 무엇을 하면 되는지) · 함께 풀기 마지막 줄 "힌트는 여기까지야."(끊는 느낌) — ko·en, 글자 수 규칙(R2 text_length). 아이템 이름 `{item}`(보석)과 모듈 이야기 낱말("별 조각")의 어긋남은 C5가 모듈 글을 맞춘다(Q-P5-9 그대로 — Core 이름 = 보석).
11. **Core 0.2.2**: `core_info.gd` · `project.godot` · CHANGELOG `[0.2.2]`(항목마다 출처 RA/RB-NN · 분류 "이전 Phase Core 결함" / "Phase 5 Core 0.2.0 결함" / "0.2.1이 만든 동작 변화 되돌림·정리") · **CHANGELOG `[0.2.1]` 바로잡기**(지우지 말고 "바로잡음(0.2.2 때)" 표시로): RA-07 분류(CD-5 끝 화면 부분 · CD-7 = Phase 5 Core 0.2.0 결함, 머리 문구 "CD-1~CD-6은 새 월드가 처음 써서"를 CD-5에 맞게) · RB-01 CD-2 범위(s07·s12는 0.2.1에서 키보드로 못 풂 → 0.2.2) · RA-03 W1 동작 변화가 0.2.1에 있었음 · 새 저장 견본 · 버전 시험.
- O-2(`ui_tour.gd` 데이터 구동)는 이번에도 선택 — 시간이 모자라면 건너뛰고 메모.

## 2. P5-C5 — 모듈 수정 G-1′ · 탐색 넓히기 (메모 `PHASE5_NOTES_C5.md`)

**가지를 둘로 나눈다** — G-1′는 병합이 `modules/<기존 id>/**`만 담아야 PASS다:
- 가지 A `modules/**`만(세 모듈을 한 가지에 담아도 됨 — G-1′ modify는 여러 기존 모듈 허용) · 가지 B = `tools/development/content/**` · `docs/game-design/worlds/*.md` · `tests/module/content_rules.json` · 메모. 커밋도 섞지 않는다. 최종 응답에 두 가지 이름과 끝 커밋.

1. **RA-01 (important) W4 개념 필수성**: s04(함수) · s08(세는 변수 + 비교) · s09(비교) · s10(그리고) · s11(또는·아니다)이 그 개념 없이 `max_blocks` 안에서 ★2로 풀린다(R-α 반례 표 — 손 `interact` 남발 · 숫자 고정 반복·함수 묶음). 스테이지마다 막는 수단을 골라(예: `block_limits` · 손을 쓰면 실패하는 칸(W3 덫 꼴) · 길 길이·배치 · `max_blocks`·par 조정) 고치고, **기준 해답·par·별 기준·학습 목표 그대로 성립**. 이야기·튜토리얼·힌트 문장이 바뀐 배치와 맞는지.
2. **탐색 넓히기(전 스테이지)**: `tools/development/content`의 경계 탐색에 반례 가족을 더한다 — "모든 칸 손" · "숫자 고정 반복 묶음" · "함수 본문 = 길 조각" · (W3) 덫 두 번 누르기. 그리고 **W2~W4 33 스테이지 전부**를 `max_blocks`까지(시간 상한을 정해 적고, 끝나지 않으면 INCOMPLETE와 도달 크기를 그대로) — 특히 W2 s10 `forever`(9까지 확인됨 · 10~14) · W3 s08(4까지) · W4 s12. 개념 없이 풀리는 곳이 새로 나오면 1과 같이 고친다. 제품 엔진 대조(`run_reference_solutions.gd` — R-α 재현 꼴)로 반례·해답을 확인.
3. **RB-09 모듈 문구**: W4 힌트의 "←" 대입 기호(편집기 블록 이름 "변수 정하기·변수 바꾸기"로) · W4 `ach.world_complete.desc` 해요체 → 반말 · W4 s11 ko·en 브리핑(덫 규칙이 바로 읽히게) · "별 조각" ↔ 실패 문장 "보석"(이야기 글을 Core 아이템 이름과 맞추거나 "별 조각(보석)"처럼 잇기 — 한 방식으로 · Q-P5-9) · 오토 "외바퀴" 대사 ↔ 다리 리그(대사를 그림에 맞춤) · W2 `obj_challenge.title` "최적화된 반복 설계"(아이 말로) · W2 en s03 "One extra and you fall!"(실패 주어 = 아이 → 상황). 글자 수 규칙 · R2.
4. **`minimum_core_version`(RA-02 — D-103)**: W2 = **0.2.1**(0.2.0에서는 s01 튜토리얼에서 막힘) · W4 = **0.2.2**(0.2.1까지는 s07·s12를 키보드로 못 풂) · W3 = 0.2.0 그대로(0.2.0에서 끝까지 됨). W4 0.2.2는 **Queen이 "F2 병합" 메시지를 보낸 뒤** main을 가지 A에 병합하고 올린다(그 전에는 0.2.1로). 검증기 `CORE_VERSION_*` 갈래가 그대로 통과하는지.
5. 짝 문서(`docs/game-design/worlds/*.md`)의 필수성 표를 "확인 범위(블록 수·시간 상한)"까지 적는 꼴로 — 보고서가 "필수"라고 쓸 수 있는 범위를 정직하게.

## 3. P5-I2 — 시험 판별력 · 대리 점검 대본 · G-1 도구 (메모 `PHASE5_NOTES_I2.md`)

1. **RA-04 (important) G-1 도구**: `check_core_untouched.sh --merge M`이 세 점(`M^1...M^2`)과 함께 **두 점 `M^1..M`**도 `modules/<id>/` 안인지 본다(evil merge — 병합 커밋 안의 Core 변경) · 목록 모드(`--list`)는 since 뒤 first-parent 커밋 중 `modules/`를 건드린 것 = 선언된 병합뿐인지(G-1′ 없이 기존 모듈을 일반 커밋으로 고친 꼴). 견본 한 쌍씩(버리는 저장소를 실행 중에 만듦 — R-α `g1_evil_merge_demo.sh` 꼴) + 지금 저장소에서 CU1 그대로 PASS. MODULE_SYSTEM 10.3절 G-1 정의 문구는 메모 "정본 요청".
2. **RB-03 월드맵 카드 별 글**: 일부만 깬 진행(예 별 4/36)에서 카드·이름표 글을 보는 빠른 시험 + SCN-07 시작 때 `card_stars` = `0/n` 한 줄 + P5-D ⑥ `map`도 중간 진행을 본다.
3. **RB-04 끝 화면 "끝낸 섬 n / m"**: 빠른 시험(예 `test_world_complete_flow.gd`)에 "섬 2개 중 1개 완료 = 1 / 2"(E2·E3 변이를 빠른 시험이 잡게).
4. **RB-05 남은 변이**: 함께 풀기 "권유에 답 없이 다시 실패 → 🤝 칩"(`test_solve_together.gd`) · 유령 수 화면 상한 ⌊par/2⌋(검증을 거치지 않은 견본 세션으로 화면 자름) · 연결 표시 그리기(`overlay_marks` 선 수를 세는 단위 시험 — 데이터가 아니라 그리기 몫). (Shift+Tab 방향은 F2 몫.)
5. **P5-D 대본 요청(F1)**: W4 칩 걸음 다섯을 끌기 대신 탭 길(칩 고르기 → 값 블록 탭)로 · F2 병합 뒤(Queen 메시지) 「변수 만들기」 걸음을 키보드 길로 바꾼 대본 갈래 하나(키보드 대리 점검 — R-β `kbd_main.gd` 꼴을 대본에 들일지 판단). F2의 칩 수명 결정(1절 3)이 대본 걸음과 맞는지.
6. 견본 `tests/fixtures/modules/p4_w2`는 **남긴다**(Q-I-2 — 삭제하지 않음). 새 시험 ID는 TEST_PLAN 행(계획 ID 수 변화를 메모에).

## 4. 검증 · 끝낼 때 (셋 다)

- 마지막 커밋 위 깨끗한 트리에서 `tools/ci/run_ci.sh --phase 5`(headless): 시험 실패 0 · 필수 누락 0 · CU1 PASS · M3·M6 `modules=4 errors=0` · S1 44 · 그 밖 실패는 R3(창 모드 미실행) · PR1(not_run)뿐. C5는 가지 A 위에서 `check_core_untouched.sh --modify --merge`를 흉내 내 G-1′ PASS를 확인(가지 A만 main 위에 시험 병합한 임시 가지 — 지우고 끝냄).
- 세 작업자가 같은 기계를 쓴다 — 전체 CI는 끝날 때 한 번씩. **Queen이 "CI 중" 메시지를 보내면 그 사이 Godot을 돌리지 않는다**("CI 끝" 뒤 재개). 창 모드 실행 금지(화면 잠김 — 창 확인 목록으로).
- 이 기계에는 프로젝트와 무관한 프로세스가 CPU 하나를 쓸 수 있다 — 시간 민감 시험이 실패하면 한 번 더 돌려 재현 여부·시간을 적는다.
- 메모(반영표 · 돌린 명령과 결과 · 변이 표 · 정본 다르게 한 곳 · 요청 · Queen 결정 요청) 커밋. R1·R2 0. 최종 응답 40줄 이하. **push 금지.**
