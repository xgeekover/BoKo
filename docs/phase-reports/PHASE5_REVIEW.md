# Phase 5 반박 검토 결과 (단계 5 — R-α · R-β, 기준 커밋 681cb15 = core-v0.2.1)

> Queen이 두 검토자의 결과 파일을 그대로 옮겼다(2026-12-12). 처리 결정은 `docs/_shared/BRIEF.md` D-103과 단계 6 브리프 `PHASE5_STEP6_BRIEF.md`가 정본이다. 검토자는 코드·문서를 고치지 않았다(변이·실험은 worktree에서 잠시 넣고 되돌림 — 끝에 `git status` 깨끗). 결과 파일이 가리키는 `build/scratch/{ra,rb}/` 확인용 파일(대본·견본·로그)은 검토자 worktree와 함께 지워졌다(git 무시 — 저장소에 없음). 수정 작업자는 각 항목의 "재현" 설명대로 다시 만든다.

### Phase 5 반박 검토 R-α — 정직성 · 콘텐츠 정확성 · 보안 · 독립성 (검토 기준 `681cb15` = `core-v0.2.1`)

- 검토자: R-α(읽기 전용). 작업 트리 = `681cb15`(detached). 끝에 `git status --short` 비었음(코드·문서 수정 0). 변이는 파일 백업 → 시험 → 복원(`build/scratch/ra/mut.py`·`mut_ending.py`)으로만 넣었다. 확인용 파일은 모두 `build/scratch/ra/`(git 무시).
- Godot 4.7.2 headless, 격리 HOME `build/scratch/ra/home`. `pre_import_check.py` PASS(violations=0 files=102) → `--import` → 아래 실험. 창 모드·전체 CI는 돌리지 않음.
- 콘텐츠 반례 탐색(항목 2)은 R-α 포크 하나가 같은 worktree에서 맡았다(`build/scratch/ra/content/`). 반례 다섯은 내가 제품 엔진으로 다시 돌려 확인했다.
- 심각도: **important** = Phase 5 결함 / **pre_existing** = 이전 Phase부터 / **nit** = 작은 것·문구.

### 요약

| ID | 심각도 | 한 줄 |
|---|---|---|
| RA-01 | important | W4 s04(함수) · s08(세는 변수) · s09(비교) · s10(그리고) · s11(또는·아니다)이 그 개념 **없이** `max_blocks` 안에서 풀린다(★★, 제품 엔진 success=true). 그 결과 W4에서 비교와 논리가 꼭 필요한 스테이지가 없다(s12는 미확인) |
| RA-02 | important | "월드 추가가 Core 변경을 요구했나 = 아니오"(F1 메모)는 사실과 다르다. 동결된 Core 0.2.0에서는 W2·W4를 GUI로 끝까지 풀 수 없었다(D-101: 13/189 · 106/268). 그런데도 모듈 `minimum_core_version`은 0.2.0이다. CD-2는 정본에 새 줄을 더한 새 입력 길이기도 하다 |
| RA-03 | important | CD-2가 **기존 월드 W1의 편집 동작을 바꿨는데** CHANGELOG·D-102에 없다. W1에서 숫자 칩을 건드리기만 해도(Esc로 닫아도) 다음 팔레트 탭이 끝이 아니라 그 블록 뒤에 들어간다. 칩 말풍선이 열린 채 타일을 누르면 전에는 닫기만 했지만 이제는 블록이 들어간다(실측) |
| RA-04 | important | G-1 도구(`check_core_untouched.sh`)는 세 점 diff(`M^1...M^2`)만 본다. 그래서 **병합 커밋 안에서 고친 Core 파일**(evil merge)이 PASS로 지나간다(실측). 목록 모드도 기존 모듈을 직접 고친 커밋은 보지 않는다. 실제 세 병합은 깨끗하다 |
| RA-05 | nit | CD-7 고침 자체는 완전하다(다시 열기 · 움직임 줄이기 갈래 확인). 다만 새 시험 `test_finish_mid_pop_stays_settled`는 별 하나가 튀는 중에만 끝내므로, "마지막 pop만 멈춤"·"첫 pop만 멈춤" 변이가 살아남는다 |
| RA-06 | pre_existing | 보상 화면 `finish_animation`(연출 중 Enter·클릭 = 건너뛰기)도 별 `pop_in`을 멈추지 않는다. 끝낸 뒤(`is_animating` 거짓)에도 별 크기가 계속 바뀐다(실측). D-102의 "결함 아님" 근거(카운트업이 더 김)는 자연 종료에만 맞는다 |
| RA-07 | nit | 분류 문구 문제. CD-5(끝 화면 부분)·CD-7은 Phase 5 단계 1(P5-E1)이 만든 0.2.0 새 화면의 결함인데 "기존 결함"이라 부른다. CHANGELOG [0.2.1] 머리의 "CD-1~CD-6은 새 월드가 처음 써서 드러났다"는 CD-5에 맞지 않는다(창 모드 UX-A03이 찾음) |
| RA-08 | pre_existing | 모듈 안 심볼릭 링크 폴더를 C0b는 막지만, 모듈 검증기(부팅·FULL — 런타임 관문)는 `FILE_UNEXPECTED` 경고만 낸다(실측). builtin은 CI C0b가 지키지만, 외부 모듈(v1 이후)에는 관문이 없다 |

- Core 경계 변경 16파일은 모두 CD-1~CD-7 또는 버전 올림에 대응한다. **보고 안 된 Core 변경은 0이다**(아래 B절 표). 다만 RA-03은 보고된 CD-2의 **보고 안 된 영향**이다.
- 콘텐츠 병합 셋은 두 점 diff(`M^1..M`)로 봐도 `modules/<id>/**`뿐이다. evil merge · 링크 · `.remap` · 숨김 · 대문자 · 모드 변경 모두 0.

---

### RA-01 — W4 개념 필수성 반례 다섯(important · 제품 엔진 확인)

- **무엇이 틀렸나**: 월드 파일 표가 "필수(시험 범위)"라고 적은 W4 스테이지 다섯이 그 개념 없이 `max_blocks` 안에서 성공(★★)한다. 작업자 탐색은 일반 프로그램 4블록 · N번 반복 가족 5블록까지만 봤다(`docs/phase-reports/PHASE5_NOTES_C4.md:111` "블록 5~max_blocks 사이 일반 프로그램 전부는 보지 못했다"). 반례는 모두 그 범위 밖(10~13블록)에 있다. 공통 원인은 둘이다. 빈 칸 손짓(`interact`)이 경고뿐이라 "칸마다 손"이 안전하고, 숫자를 정해 둔 반복·함수 묶음으로 길을 다 덮을 수 있다.
- **반례**(스테이지 사본은 `reference_solutions`만 바꿈 — `build/scratch/ra/check_cand.py`가 "differs only in reference_solutions" 확인):

| 스테이지 · 주장 개념 | max_blocks · par 블록 | 반례(쓴 블록) | 제품 결과 |
|---|---|---|---|
| s04 함수 | 15 · 13 | `반복5{손; 앞으로1}; 왼쪽; 반복4{손; 앞으로1}; 왼쪽; 반복3{손; 앞으로1}`(함수·만약 없음) | blocks 11 · commands 26 · ★2 · success · 경고 `interacted_nothing` |
| s08 세는 변수 + 비교 | 11 · 9 | f1 = `{앞으로1; 손; 앞으로1; 손}` + 본문 f1×5(변수·비교 없음). 11블록 변형(f1 3번)도 성공 | blocks 10 · commands 20 · ★2 · success |
| s09 비교(반복 끝내기) | 14 · 12 | f1 = `{반복3{앞으로(변수); 손; 오른쪽}; 변수 ← 변수×2}` + `f1; f1; f1; 뒤로1`(비교 없음, `repeat_times` ×1 제한 안) | blocks 13 · commands 40 · ★2 · success |
| s10 그리고 | 11 · 9 | `반복5{점프}; 손; 왼쪽; 반복3{점프}; 손; 왼쪽; 반복4{점프}`(만약·감지·논리 없음) | blocks 10 · commands 16 · ★2 · success |
| s11 또는·아니다 | 10 · 8 | `반복3{앞으로1; 손}; 앞으로1; 반복4{앞으로1; 손}; 앞으로2; 손; 앞으로1`(논리·만약·감지 없음) | blocks 10 · commands 19 · ★2 · success · 경고 2 |

- **재현**: `python3 -I build/scratch/ra/content/mkcand.py . build/scratch/ra/content/stages_{a,b,c}` → `bash build/scratch/ra/content/refsol.sh stages_c out_c_verify`. 안에서는 `tools/ci/g --headless --script res://tools/development/content/run_reference_solutions.gd -- --stages res://build/scratch/ra/content/stages_c/`가 돈다(게임과 같은 ExecutionLimits.merge → HeadlessRunner(ProgramValidator·ExecutionController) → StarRater). 출력 줄 예: `REFSOL {"blocks":10,"commands":19,…"solution":"ra_nologic_counted","stage":"s11","stars":2,…"success":true,"warning_codes":["interacted_nothing","interacted_nothing"]}`. stages_a(s04·s08)와 stages_b(s09·s10)도 같은 결과다. `REFSOL_CHECK … STAGE_PAR_MISMATCH`는 사본에서 par 해답을 뺀 탓이라 무관하다.
- **근거**: 주장한 곳 = `docs/game-design/worlds/space_adventure.md:317,321-324` · `docs/phase-reports/PHASE5_NOTES_C4.md:101,105-108` · 원칙 = `docs/game-design/GAME_DESIGN.md` 5.1절 원칙 4(REQ-WORLD-016 "개념을 써야만 풀리게", ② "앞 월드 전략으로 풀리지 않음"). s04·s10·s11 반례는 W2 블록(N번 반복)과 손·점프만 쓴다 — 원칙 4 ②의 바로 그 꼴이다. 데이터 = `modules/space_adventure/stages/s04.json` · `s08.json` · `s09.json` · `s10.json` · `s11.json`의 `palette`.
- **영향**: 학습 목표 obj_func_define(s04) · obj_variable_change · obj_math(비교) · obj_logic가 우회된다. s08과 s09를 합치면 W4에서 비교 블록이 꼭 필요한 스테이지가 없고, s10과 s11을 합치면 논리 블록이 꼭 필요한 스테이지가 없다(s12 = 도전 · 주장 없음 · 미확인).
- **제안**: 데이터 고침(G-1′ PR). `block_limits`(예: `repeat_times` ×0~1 · `interact` 수 상한 · 함수 본문 상한), 손을 쓰면 실패하는 칸(W3 덫 꼴), 길 길이·배치 바꾸기 중 스테이지마다 골라 막는다. 그다음 탐색 범위를 `max_blocks`까지 넓혀 다시 본다. 작업자 탐색기에 "모든 칸 손" 가족과 "숫자 고정 반복·함수 묶음" 가족을 더한다. 보고서의 개념 필수성 문구는 "시험 범위 = 블록 ≤ 4·5"로 낮춘다.

### RA-02 — "월드 추가에 Core 변경 불필요" 문구가 사실과 다르다(important · 보고 정직성)

- **무엇이 틀렸나**: `docs/phase-reports/PHASE5_NOTES_F1.md:6`은 "새 월드가 처음 쓴 Core 기능의 기존 결함(월드 추가가 Core 변경을 요구했나 = 아니오: 데이터는 그대로, 결함만 고침)"이라고 적었다. 그러나 D-101 실측은 다르다. 동결 Core 0.2.0 위에서 W2는 s01 튜토리얼에서 멈췄고(13/189 — 코치 구멍, CD-3), W4는 변수 스테이지에서 멈췄다(106/268 — CD-1·CD-2). 같은 데이터가 Core PATCH 0.2.1 뒤에야 끝까지 갔다. 즉 **세 월드를 플레이 가능하게 추가하려면 Core 변경이 필요했다**. G-1 PASS가 증명하는 것은 "콘텐츠 병합이 Core 파일을 건드리지 않았다"까지다.
- **함께 맞지 않는 것**:
  - ① W2·W3·W4 `manifest.json:6` `minimum_core_version` = `"0.2.0"`이다. 그런데 W2·W4는 0.2.0에서 GUI로 끝낼 수 없다. CHANGELOG [0.2.1]은 "0.2.0은 그대로 받아들인다(같은 MAJOR)"고 해 그 판을 최소 판으로 남겼다.
  - ② CHANGELOG [0.2.1] "새 기능이 아니라 정본에 이미 있는 동작을 맞춘다"는 CD-1·CD-3·CD-4·CD-6에는 맞다(CD-1은 CODING_ENGINE 3.9절 `ProgramModel.empty(preset_variables)`가 0.2.0 정본에 이미 있었다). 하지만 CD-2는 정본에 **새 줄을 더했다**: CODING_ENGINE v0.4.8 3.3절 표 새 행 · ED-CUR1 확장(`docs/coding-system/CODING_ENGINE.md:472,479`), UI_UX_SPEC 5.11절 새 키 줄(Tab = 같은 문장 다음 칩 — Q-F1-1 "새 키 줄"), 말풍선 위 팔레트 누름 통과(N-F1-03). 상위 요구(UX-H09 키보드만으로 편집 전부)는 전부터 있었지만, 이것을 만족시키려고 새 입력 길을 설계한 것이다.
- **재현·근거**: `docs/_shared/BRIEF.md` D-101 행(W2 13/189 · W4 106/268 "같은 데이터가 임시 한 줄 고침으로 끝까지") · `git show core-v0.2.0:docs/coding-system/CODING_ENGINE.md | grep -n "empty("`(567행 — CD-1 정본 근거 있음) · `git show a613219 -- docs/coding-system/CODING_ENGINE.md`(CD-2 정본 추가 행).
- **제안**: 보고서 "Core 쪽 변경 목록"에 이렇게 적는다. "G-1 = 콘텐츠 병합의 Core 변경 0(도구 PASS ×3). 다만 W2·W4는 동결 Core 0.2.0에서 끝까지 풀리지 않았다 → Core PATCH 0.2.1(새 월드가 처음 쓴 Core 기능의 잠복 결함 CD-1·CD-3·CD-4·CD-6 + UX-H09를 채우는 새 입력 길 CD-2)이 필요했다." 그리고 W2·W4 `minimum_core_version`을 0.2.1로 올릴지(G-1′ 수정 PR) 사용자·Queen이 정하게 한다.

### RA-03 — CD-2가 W1 편집 동작을 바꿨는데 보고되지 않았다(important · 실측)

- **파일:줄**: `presentation/editor/block_editor.gd:1640`(칩을 열면 `_set_cursor(at.parent_id, at.slot, -1)` — 커서 = `input:steps`) · `core/domain/coding/program_model.gd:341-350`(`tap_target`: 커서가 목록 칸이 아니면 문장 블록은 그 칸의 문장 **바로 뒤**) · `presentation/editor/param_popover.gd:268-274`(말풍선이 열린 채 팔레트 안 누름 = 닫고 그 누름을 타일로 통과).
- **무엇이 바뀌었나**: W1 팔레트의 `move_forward`·`move_backward`는 `steps`가 `accepts_expression`이다(`core/data/blocks/blocks.json`). 그래서 CD-2는 W1에도 걸린다. 0.2.1에서는 다음과 같다.
  - ① 가운데 블록의 숫자 칩을 누르고 Esc로 닫기만 해도 커서가 그 칩에 남는다. 다음 팔레트 탭은 프로그램 끝이 아니라 **그 블록 바로 뒤**에 들어간다.
  - ② 말풍선이 열린 채 팔레트 타일을 누르면, 전에는 말풍선만 닫혔는데 이제는 블록이 **그 블록 뒤에 들어간다**.
- **재현(돌려 봄)**: `build/scratch/ra/test_ra_probe_w1_chip_cursor.gd`(W1 꼴 팔레트 `move_forward·turn_right`, 프로그램 n1·n2, 커서 = main 끝).
  - 0.2.1 그대로: `RA_W1 popover open after Esc = false cursor = n1 input:steps` → `RA_W1 main after tap = [… "n1:move_forward", "n3:turn_right", "n2:move_forward"]` · `RA_W1B popover open after tile tap = false main = ["n1:move_forward", "n3:turn_right", "n2:move_forward"]`
  - 두 줄을 0.2.0처럼 끈 변이(`spec_w1.json` `chip_020_full` — 칩 커서 이동 끔 + 통과 끔): `cursor = main` → `main after tap = ["n1…", "n2…", "n3:turn_right"]`(끝) · `RA_W1B … main = ["n1:move_forward", "n2:move_forward"]`(누름 = 닫기만)
- **보고 상태**: 정본(ED-CUR1 v0.4.8 "문장 블록을 탭하면 그 문장 뒤")에는 있다. 하지만 CHANGELOG [0.2.1] CD-2와 D-102는 "새 월드가 처음 씀: W4 s05·s06·s07·s09·s12"라고만 적었다. W1(기존 월드) 동작이 바뀐다는 말은 F1 메모 7절 ①이 "시험 가정 확인 요청"으로 적은 것이 전부다. W1에서 탭 위치를 보는 회귀 시험은 없다(W1 대본·SCN-04는 편집 연산·끌기 길로 넣어 이 차이를 지나간다).
- **제안**: ① CHANGELOG·보고서 CD-2에 "기존 월드 W1에서도 바뀜: 칩을 고른 뒤 탭 = 그 문장 뒤 · 말풍선이 열린 채 팔레트 누름 = 넣기"를 적는다. ② 커서가 칩에 남는 것이 화면에 보이는지(ED-CUR1 깜빡이는 막대), 그리고 "Esc로 닫으면 커서를 이전 자리로 되돌림"이 더 맞는지 Queen·사람이 확인한다(탭만 쓰는 아이 — PRD 페르소나 A). ③ W1 꼴 팔레트로 "칩 건드림 → 탭 위치" 회귀 시험을 하나 둔다.

### RA-04 — G-1 도구가 병합 커밋 안의 Core 변경을 못 본다(important · 실측 · 실제 병합은 깨끗)

- **파일:줄**: `tools/ci/check_core_untouched.sh:118`(`git diff --name-only --no-renames -z "$BASE...$HEAD_C"` — `--merge M`이면 BASE = M^1, HEAD = M^2) · MODULE_SYSTEM 10.3절 G-1 행(같은 정의).
- **무엇이 틀렸나**: 세 점 diff는 "M^2 가지가 갈라진 뒤 바꾼 것"만 본다. main이 실제로 받은 변화는 `M^1..M`(두 점)이다. 병합 충돌 풀이나 `--no-commit` 뒤 손 편집으로 **병합 커밋 자체가** Core 파일을 바꾸면 G-1은 PASS를 낸다. 목록 모드(`--list`)도 선언된 병합과 "새로 생긴 모듈 폴더"의 짝만 본다. 그래서 기존 모듈을 **일반 커밋으로** 직접 고치면(G-1′ 없이) CU1이 잡지 못한다.
- **재현(돌려 봄)**: `bash build/scratch/ra/g1_evil_merge_demo.sh`(버리는 저장소 `build/scratch/ra/g1demo` — 콘텐츠 가지를 `--no-ff --no-commit`으로 합친 뒤 `core/x.gd`를 고쳐 커밋). 출력: `-- two-dot M^1..M: core/x.gd · modules/new_world/manifest.json` → `CORE_UNTOUCHED RESULT: PASS mode=add changed=1 violations=0 modules_added=new_world` · `exit=0`.
- **실제 저장소 확인**(`bash build/scratch/ra/evil_merge.sh`):
  - `bde07bb` · `e8ce509` · `c11c472` 모두 두 점 `M^1..M` 25·23·27파일 중 `modules/` 밖 0개다. 세 점 수와 같다. M과 M^2의 modules 차이 0이고, 모드는 모두 100644(링크 0)다. 숨김·`.remap`·대문자·ASCII 밖 경로도 0이다.
  - P5 시작(`since`) 뒤 first-parent로 `modules/`를 건드린 커밋은 이 세 병합뿐이다. `c11c472` 뒤 `modules/` 변경은 0이다.
- **제안**: `--merge` 판정에 "`git diff --name-only M^1 M` ⊆ `modules/<new>/`"를 더한다(두 점과 세 점을 둘 다). 목록 모드에는 "since 뒤 first-parent 커밋 중 `modules/`를 건드린 것 = 선언된 병합뿐"을 더한다. 각각 MT-170/171 꼴 견본 한 쌍을 둔다.

### RA-05 — CD-7 시험의 판별 범위가 좁다(nit · 변이 실측)

- **CD-7 고침 자체**(`presentation/menus/ending/ending_screen.gd:107-119,334-340`): 완전하다고 본다.
  - 별 `pop_in` Tween을 모두 모아 `finish_animation`에서 멈추고 크기·투명도를 끝 값으로 둔다. 자연 종료(화면 Tween 콜백)와 `_close()` 둘 다 같은 함수를 지난다.
  - 다시 열기는 새 인스턴스(`same_instance= false`)이고, 움직임 줄이기는 `_play_in`이 바로 `finish_animation`이라 pop을 만들지 않는다.
  - 이 화면에 다른 Tween은 없다. UIManager `open_modal`에도 Tween이 없다(`presentation/ui/ui_manager.gd` grep 0).
- **변이**(`build/scratch/ra/mut_ending.py`, 저장소 시험 `tests/integration/ui/test_ending_screen.gd`):

| 변이 | 결과 |
|---|---|
| M1 고친 줄 되돌리기 | `test_finish_mid_pop_stays_settled FAILED` — `picture moved … frame 1 scale=(0.601196…)` → 작성자 주장 "되돌리면 실패" 확인 |
| M4 크기 되돌림 빼기 | FAILED |
| **M2 마지막 pop만 멈춤** | **PASSED**(살아남음) |
| **M3 첫 pop만 멈춤** | **PASSED**(살아남음) |

- **잡을 수 있음을 보임**: pop은 0.3 s, 별 간격은 0.25 s라 두 별이 함께 튀는 50 ms 창이 있다. `build/scratch/ra/test_ra_probe_cd7.gd::test_finish_while_two_stars_pop`이 그 창에서 끝낸다(`RA_PROBE both-mid seen= true … s1 (1.01386…) s2 (0.600508…)`).
  - 실제 코드: PASS
  - M2: `frame 1 s1=(1.013819…) s2=(1.0, 1.0)` FAILED
  - M3: `s1=(1.0,1.0) s2=(0.600877…)` FAILED
  - M1: FAILED
- **안정성**: 저장소 suite를 이 기계(배경 프로세스가 CPU 하나 사용)에서 10번 돌렸다(`build/scratch/ra/repeat_ending.sh 10 0`). 10/10 통과, 한 번 4~5 s. `--fixed-fps 3`(프레임 333 ms 흉내)은 셸 고정 장치부터 오류가 나서 판별할 수 없었다(결론 없음).
- **제안**: 위 "두 별이 함께 튀는 중 끝내기" 단언을 저장소 시험에 더한다.

### RA-06 — 보상 화면 건너뛰기도 별 pop을 멈추지 않는다(pre_existing · 실측)

- **파일:줄**: `presentation/menus/reward/reward_screen.gd:132-140`(`finish_animation` = 화면 Tween만 멈추고 `_set_star`) · `:662-665`(`_fill_star` → `UiMotion.pop_in` 반환값 버림) · `:160-176`(연출 중 클릭·Enter = `finish_animation`).
- **재현**: `build/scratch/ra/test_ra_probe_reward_skip.gd`(W1 s03 · ★3 · coins 15 · xp 25). 별이 튀는 중 `finish_animation()`을 부르면 `RA_RW after finish animating= false scale (0.608652…)` → 그 뒤 6틀 `scale=(0.610192…) … (0.617226…)`. 끝났다고 한 뒤에도 별이 계속 자란다.
- **근거**: D-102는 "보상 화면도 같은 꼴이나 … 카운트업(600 ms)이 튀어 오름보다 길어 결함 아님"이라고 했다. 이 근거는 자연 종료에만 맞는다(replay xp 2 > 0이라 카운터가 늘 있음 — `core/data/progression/rewards.json` replay). 아이가 건너뛰는 길(RB-10 뒤 첫 Enter·클릭)에는 맞지 않는다. 주석은 "남은 연출을 바로 끝낸다"(`:131`)이다. 움직임 줄이기 갈래는 pop을 만들지 않아 영향이 없다.
- **제안**: 끝 화면과 같은 고침(`_pops` 모아 멈추고 크기 1)을 다음 Core PATCH 후보로 하고, 같은 꼴 시험을 둔다. 화면 결과는 0.3 s 남짓 움직임이라 사용자 영향은 작다.

### RA-07 — "기존 결함" 분류 문구(nit)

- `CHANGELOG.md:9` [0.2.1] 머리에 "CD-1~CD-6은 **새 월드(W2~W4)가 그 기능을 처음 실제로 써서** 드러났다"고 적혀 있다. 그런데 CD-5(끝 화면 넘침)는 새 월드가 아니라 창 모드 UX-A03(xx·큰 글자)이 찾았다(`CHANGELOG.md:19` 자신도 "0.2.0 새 화면의 결함 · 창 모드 UX-A03").
- CD-7은 D-102·커밋 `681cb15` 메시지에서 "0.2.0 새 화면의 **기존** 결함 / Existing defect in a 0.2.0 screen"이라 불린다. 끝 화면은 Phase 5 단계 1(P5-E1)이 만든 화면이므로, 심각도 규칙으로는 **이번 Phase 결함**이다. CD-5의 끝 화면 부분도 같다(보상 화면 제목 줄만 P4부터).
- **제안**: 보고서 "Core 쪽 변경 목록"에서 CD-5(끝 화면)·CD-7은 "Phase 5 Core 0.2.0 결함(동결 뒤 발견)"으로, CD-1·CD-2·CD-3·CD-4·CD-6과 CD-5(보상 화면 제목 줄)는 "이전 Phase Core 결함 — 새 월드·새 조건이 처음 드러냄"으로 나눈다.

### RA-08 — 런타임 검증기에 심볼릭 링크 관문이 없다(pre_existing · 실측)

- **재현**: `python3 -I build/scratch/ra/mk_secroots.py`로 W2 사본을 만들고, `sec_E_symlink/modules/robo_factory/assets/linked`를 숨김 파일 없는 폴더(`docs/module-system/schema`)로 링크했다. 두 검사 결과는 이렇다.
  - C0b: `PRE_IMPORT_VIOLATION modules/robo_factory/assets/linked:1 SYMLINK`
  - 검증기 `validate_modules.gd -- --root res://build/scratch/ra/sec_E_symlink/modules --trust builtin --profile full --no-solve`: 링크 아래 파일은 `FILE_UNEXPECTED` **경고**뿐이다. 유일한 오류 `REF_UNLOCK_TARGET_MISSING`은 단독 루트 세트 검사 탓이라 링크와 무관하다.
- **근거**: P4 RA-01·RA-09 고침(D-086)은 `.remap`·숨김을 검증기(`FILE_BAD_NAME` · `SECURITY_FORBIDDEN_FILE_TYPE`)와 C0b 둘 다에 넣었다. 링크는 C0b(`tools/ci/pre_import_check.py:683,695`)에만 넣었다. 링크로 들어온 파일도 검사한 글과 로드되는 글이 같아서, 실행 우회는 찾지 못했다.
- **제안**: 검증기 G0 인벤토리에 링크 = 오류(외부 모듈 전 필수)를 넣거나, 정본에 "링크 = C0b만(builtin 한정)"이라고 적는다.

---

### B. Core 경계 변경 전부(동결 `core-v0.2.0` = `eab0094` → `681cb15`) ↔ CHANGELOG [0.2.1]

`git diff --stat core-v0.2.0 681cb15 -- core presentation localization assets addons project.godot` = 16파일, +404 −32. 이 변경은 세 커밋 `a613219`(CD-1~CD-5) · `6b08f3d`(CD-6) · `681cb15`(CD-7)뿐이다. 사이 병합(`d762249` · `8439da9`)은 Core 경계에 더한 것이 없다(`git diff core-v0.2.0 a613219^` · `a613219 6b08f3d^` · `6b08f3d 681cb15^` 모두 빈 출력).

| 파일 | 대응 | 비고 |
|---|---|---|
| `core/application/stage/stage_manager.gd` | CD-1 | `_restore_program` → `ProgramModel.empty(presets)` · `with_preset_variables` |
| `core/domain/common/core_info.gd` · `project.godot` | 버전 0.2.1 | CHANGELOG 머리 · F1 6번 |
| `localization/{ko,en}/editor.json` | CD-2 | `core.editor.chip.tap_value` 한 줄씩 |
| `presentation/editor/block_editor.gd` | CD-2 | 칩 = 삽입 대상 · Tab 칩 차례 · 유령 `into`(힌트 3단계) — **W1 영향은 RA-03** |
| `presentation/editor/param_popover.gd` · `name_picker.gd` | CD-2 | 안내 줄 · 통과 사각형 · `chip_step` |
| `presentation/editor/ghost_strip.gd` | CD-2 | 식 유령 `into` |
| `presentation/editor/palette_view.gd` · `coding_editor_screen.gd` · `presentation/ui/overlays/coach_overlay.gd` | CD-3 | 배치 뒤 2틀 다시 보이기 · 구멍 = 보이는 사각형(모든 코치 대상에 적용) |
| `presentation/editor/program_area_view.gd` | CD-4 | 64×64 |
| `presentation/menus/ending/ending_screen.gd` | CD-5 + CD-7 | 흐름 줄·`_fit_stats` / `_pops` |
| `presentation/menus/reward/reward_screen.gd` | CD-5(Q-F1-3) | 제목 줄 흐름 줄 |
| `presentation/hud/mission_panel.gd` | CD-6 | 보상·배우는 것 = 늘 보이는 칸 · "도전" 한 줄 줄바꿈(CHANGELOG CD-6 글에는 없음 — F1 N-F1-09에만) |

`assets/` · `addons/` 변경 0. 이 밖에 바뀐 것: 모듈 셋(75파일, 모두 추가), `tools/`(대리 점검 대본 · CU 목록), `tests/`(23 수정 · 20 추가), `docs/`, `CHANGELOG.md`.

---

### 시도했지만 찾지 못한 것

- **콘텐츠 병합 꼴**: 이름 바꾸기 · 심볼릭 링크 · `.remap` · 숨김 · 대문자 · ASCII 밖 · 모드 변경(120000·160000) · 빈 diff · evil merge 모두 세 병합에서 0이다(`evil_merge.sh`). 콘텐츠 가지 커밋(`ddcad14` · `1f113ce` · `a1c802a` · `355471a`)이 `modules/` 밖을 건드린 적도 없다. `.import` 12개는 모두 표준 꼴(`path`·`dest_files` = `res://.godot/imported/…ctex`)이고, 모듈 `.uid` 셋은 저장소 안에서 겹치지 않는다.
- **시험이 제품 변경을 감춘 곳**: 수정 23파일의 삭제 줄을 모두 읽었다.
  - 판정 약화나 기대값 바꿈을 찾지 못했다. MT-002는 오히려 강해졌다(제품 probe · 기준 해답 검사기 · loaded = 열거).
  - `test_stage_manager.gd:110`의 기대값 변경(빈 사전 → `ProgramModel.empty().to_dict()`)은 CD-1로 보고돼 있다(F1 2절).
  - UX-A10 ">8×8 = 보고 줄만"은 P3 D-060 정본 그대로다. 다만 새 32 스테이지 중 10개(W3 s01·s03·s07 · W2 s03·s07 · W4 s02·s05·s07·s08·s11)가 8 초과라 칸 크기를 판정하지 않는다 → R-β(큰 보드 Compact) 몫으로 넘긴다.
- **보안**(새 모듈 W2 사본에 우회 꼴 6개 → C0b + 검증기 FULL):

| 꼴 | C0b | 검증기 FULL | 결과 |
|---|---|---|---|
| A `.remap` + 숨김 payload(P4 RA-01 꼴) | `HIDDEN_FILE` · `REMAP_FILE` | `FILE_BAD_NAME` · `SECURITY_FORBIDDEN_FILE_TYPE` | `RA_PWNED` 출력 없음 — 막힘 |
| B 멤버 초기화식 호출(RA-02 꼴) | 통과 | `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` | 막힘. 런타임 instantiate도 `hook_host.gd:553-558`이 재고 끈다 |
| C 문자열 동적 호출 · `Callable(_cs,"get_tree")` | 통과 | `SECURITY_SCRIPT_FORBIDDEN_IDENTIFIER` | 막힘 |
| D 허브 씬 내장 GDScript | `SCENE_HAS_SCRIPT` ×2 | `SECURITY_SCENE_HAS_SCRIPT` | 막힘 |
| F 대문자 폴더 | 통과 | `MANIFEST_ID_DIR_MISMATCH` | 막힘 |
| E 링크 | `SYMLINK` | 경고만 | RA-08 |

  - 새 훅 두 개(`modules/robo_factory/scripts/complete_cutscene.gd` · `modules/space_adventure/scripts/ending_cutscene.gd`)는 파사드 호출·`schedule` 사슬뿐이다. 문법 밖 · 정적 · 멤버 초기화 호출이 없고, 약 23 s · 33 s라 컷신 상한 60 s(`hook_host.gd:25`) 안이다.
  - `solve_together.npc_id`는 자기 모듈 NPC만 받는다(`module_validator.gd:554-556` `REF_UNKNOWN_ID`).
  - `presentation` 모르는 키는 설계대로 경고(Q-I0-2)다. 실제 4모듈의 경고는 W4 s01 `STAGE_PALETTE_INCONSISTENT` 하나뿐(의도 — Q-C4-1)이다.
  - `fog_reveal` 참조 우회는 찾지 못했다(검증 = `STAGE_WRONG_TYPE` · `REF_UNKNOWN_ID`, 표현 전용이라 풀이 가능성에 영향 없음).
- **독립성**:
  - 모듈 파일 전부에서 다른 모듈 id를 찾았다(`build/scratch/ra/xref.py`). 결과는 해금 사슬 세 줄뿐이다(`robo_factory/world.json:7` → `adventure_island.s10`, `mystery_forest/world.json:16` → `robo_factory.s09`, `space_adventure/world.json:16` → `mystery_forest.s09`).
  - 다른 모듈의 문장 키 · 자산 경로 · NPC id 참조는 0이다. W4가 쓰는 `core.npc.tangly.name` · `core.rig.tangly` · `core.var.fuel`은 Core 키다.
  - 앞 월드가 빠지거나 격리되면 다음 월드 해금은 "충족 간주"다(`unlock_evaluator.gd:189-194` · MT-153). 그 월드 스테이지 기록이 저장에 있으면 기록대로 판정한다 — 정본(MODULE_SYSTEM 137행) 그대로다.
  - 모듈 검증 FULL `--all` = `loaded=4 errors=0 warnings=1 stages_solved=44`.
- **CD-7 추가 갈래**:
  - 다시 열기(닫힌 인스턴스 Tween 남김) — 없음(probe `test_close_mid_pop_then_reopen` PASS).
  - 움직임 줄이기에서 pop 생성 — 없음.
  - 원래 깨진 시험 `test_reduce_motion_shows_a_still_picture` — 10/10 통과.
- **콘텐츠**(포크):
  - W2 s10 `forever` 없이 ≤ 9블록 풀이 없음(작업자 `w2_search.py` 사본, 451 s · 노드 58,458,850). 10~14는 시간 상한으로 미확인이다. 구조 논증(컨베이어가 남쪽 한 방향뿐 · N번 반복 마지막 바퀴가 `fell_void`)으로도 막혀 있다.
  - W4 s01·s02·s03·s05·s06·s07(손 계산)에서는 반례를 찾지 못했다.
  - W3 s03·s07·s09·s10은 손 풀이를 시도했고 모두 실패했다. 덫 "두 번 눌러 이기기"도 못 찾음.
  - W3 s08: 제품 탐색기 `search_programs.gd --without if,if_else --limit 6 --time-s 60`이 크기 4까지만 끝났다(INCOMPLETE). 그 위는 미확인이다.

### 창 확인 필요(검토자는 창을 열지 않음)

- RA-03: W1에서 칩을 고른 뒤 커서 막대가 칩 자리에 보이는지, Esc 뒤에도 그런지.
- RA-05·RA-06: 끝 화면·보상 화면에서 연출 중 건너뛰기 때 별이 튀는 것이 눈에 띄는지.

### 돌린 명령

- `git checkout --detach 681cb15` · `git log --oneline -1` · `git tag --points-at HEAD`(= `core-v0.2.1`)
- `python3 tools/ci/pre_import_check.py` → `BOKO_GODOT_HOME=build/scratch/ra/home tools/ci/to 900 tools/ci/g --headless --path . --import`(6 s, 종료 0)
- `git diff --stat core-v0.2.0 681cb15 -- core presentation localization assets addons project.godot` · `git log core-v0.2.0..681cb15 -- <같은 경로>` · 세 구간 빈 diff 확인 · 파일별 `git diff`
- `bash build/scratch/ra/evil_merge.sh` · `bash build/scratch/ra/g1_evil_merge_demo.sh`(버리는 저장소 — 끝에 지움)
- `tools/ci/run_tests.sh --report-dir res://build/scratch/ra/ending_base --timeout 900 --add res://tests/integration/ui/test_ending_screen.gd`(3/3, 2 s)
- `python3 -I build/scratch/ra/mut_ending.py . {M1_no_kill,M2_kill_last_only,M3_kill_first_only,M4_no_scale_reset,M5_no_append} [suite]`(M5는 스크립트 경고로 보고서 없음 — M1과 같은 뜻이라 버림)
- `run_tests.sh --add res://build/scratch/ra/test_ra_probe_cd7.gd`(0.2.1 PASS ×2 · M1·M2·M3 FAILED)
- `bash build/scratch/ra/repeat_ending.sh 10 0`(10/10 · 4~5 s/회) · `tools/ci/g --headless --fixed-fps 3 … GdUnitCmdTool.gd -a res://tests/integration/ui/test_ending_screen.gd`(오류 — 판별 불가)
- `python3 -I build/scratch/ra/mut.py . build/scratch/ra/spec_w1.json {none,chip_no_cursor_020,chip_020_full} … res://build/scratch/ra/test_ra_probe_w1_chip_cursor.gd`
- `run_tests.sh --add res://build/scratch/ra/test_ra_probe_reward_skip.gd`
- `python3 -I build/scratch/ra/expr_inputs.py` · `python3 -I build/scratch/ra/xref.py`
- `tools/ci/g --headless --path . --script res://tools/module_validator/validate_modules.gd -- --all --profile full [--format json --out res://build/scratch/ra/val_all.json]`
- `python3 -I build/scratch/ra/mk_secroots.py` → 변형마다 `python3 -I tools/ci/pre_import_check.py --root build/scratch/ra/sec_<v>` · `validate_modules.gd -- --root res://build/scratch/ra/sec_<v>/modules --trust builtin --profile full --no-solve --format json`
- (포크) `python3 ra_noforever.py 8|9 … s10 noforever`(작업자 시뮬레이터 사본 `build/scratch/ra/content/sim`) · `mkcand.py` · `refsol.sh stages_{a,b,c}` · `search.sh mystery_forest s08 … --without if,if_else --limit 6 --time-s 60`
- (검증) `python3 -I build/scratch/ra/check_cand.py` · `bash build/scratch/ra/content/refsol.sh stages_{a,b,c} out_{a,b,c}_verify`(다섯 반례 success=true 재현)
- 끝: `git status --short` → 빈 출력


---

### Phase 5 반박 검토 R-β — 화면 · 흐름 · 판별력 · 독자 IP (검토 기준 `681cb15` = 태그 `core-v0.2.1`)

- 검토자: R-β(읽기 전용). 작업 트리 = `681cb15`(detached). 저장소 파일 수정·커밋 0 — 변이는 한 파일씩 넣고 `git checkout -- <파일>`로 되돌림, 끝에 `git status --short` 빈 줄. 확인용 파일은 모두 `build/scratch/rb/`(git 무시: 키보드 대본 `kbd_main.gd`·`kbd_driver.gd` · 측정 `measure.gd` · 변이 `mut.py`·`spec.py`·`spec.json` · 실행 기록).
- Godot 4.7.2 headless, 격리 HOME `build/scratch/rb/**/home`. 먼저 `pre_import_check.py`(PASS violations=0 files=102) → `--headless --import`(종료 0). 창 모드 실행 안 함(지시) → "창 확인 필요" 목록. 전체 CI 안 돌림.
- 이 기계의 무관한 CPU 점유: 시간에 민감한 시험의 실패는 **0건**이었다(기준 19 suite 65 s 전부 통과 · 변이 30회 중 "잡힘"은 모두 단언 실패 내용으로 확인 — 시간 초과·flaky 0). 다시 돌릴 일이 없었다.
- 심각도: **important** = 이번 Phase 결함 / **pre_existing** = 이전 Phase부터 / **nit** = 작은 것·문구. 확신이 없으면 unverified.

### 요약

| ID | 심각도 | 한 줄 |
|---|---|---|
| RB-01 | important | **W4 s07 · s12(마지막 도전 — 엔딩 스테이지)는 키보드만으로 풀 수 없다**: 「변수 만들기」가 Tab 정지점이 아니고(FOCUS_CLICK) 변수 타일은 꺼진 채 ↑↓가 건너뛴다 — 실제 셸 키 입력만으로 재현. CHANGELOG [0.2.1] CD-2 "UX-H09 위반 해소(W4 s05·s06·s07·s09·s12)" 주장은 s07·s12에 틀림(F1 키보드 시험은 프리셋이 있는 s05만 본다) |
| RB-02 | pre_existing | 키보드로 식 블록(알약)을 고를 수 없다 — 칩 자리에 넣은 변수 알약은 키보드로 빼거나 바꿀 길이 없다(그 문장 Enter = 아무것도 안 열림 · Delete = 문장째 지움 · 되돌리기만). 0.2.1이 칩 자리 알약을 키보드로 넣는 길을 열면서 "넣을 수는 있는데 뺄 수는 없는" 꼴이 됨 |
| RB-03 | pre_existing | (판별력) 월드맵 **카드 별 글**을 "번 별 → 최대 별"로 틀려도 모든 자동 점검이 통과 — 빠른 suite 4개 · SCN-07(실측 PASSED 559 s) · P5-D ⑥(읽기) 모두 earned = total일 때만 카드 글을 본다 |
| RB-04 | nit | (판별력) 끝 화면 "끝낸 섬 n / m" 변이 둘(분자 = 등록 수 · 분모 = 분자)이 빠른 시험과 P5-D ⑥(실제 길에서는 늘 4 / 4)을 지나고 SCN-07(약 10분)만 잡는다 |
| RB-05 | nit | (판별력) 살아남은 작은 변이 넷: 함께 풀기 "권유에 답 없이 다시 실패 → 🤝 칩" 갈래 삭제 · 말풍선 Shift+Tab 방향(시험 문장에 칩이 2개뿐) · 유령 수 화면 상한 ⌊par/2⌋ · 연결 표시 그리기 삭제(데이터만 봄) |
| RB-06 | pre_existing | Compact W4 s12(16블록): 칩 10개 중 6개가 처음 화면 밖, 5개는 가로 넘김 필요(최대 326 px) · 첫 문장 값 칩(6으로 바꿔야 함)은 36%만 보임 · 프로그램 영역 넘김 = 8 px 막대·휠뿐(팔레트 같은 64 ▲▼ 없음) — UX-A01 검사는 막대를 재지 않음. 사람·창 확인 |
| RB-07 | nit | 0.2.1 CD-2가 **기존 월드(W1)의 탭 넣기 자리**도 바꾼다(숫자 칩을 누른 뒤 문장 블록 탭 = 그 칩 문장 뒤 — 전에는 커서 그대로). CE v0.4.8 ED-CUR1에는 있으나 CHANGELOG [0.2.1]은 "기존 결함 고침"만 적고 기존 월드 동작 변화로 적지 않음 |
| RB-08 | nit | (독자 IP — 글 근거, 판정은 사람) 숲섬·별항구 보드의 보석 + 스위치 + 접히는 다리 + "앞이 막혔나?·아이템 위인가?" 감지 조합(W2 문서는 같은 이유로 보석을 뺐다) · 포리·소리 = 분홍 갓 흰 점 버섯 쌍둥이 · W2 s05 "로봇 생산 라인"의 장치(상자 + 앞판 + 반구 등)가 W2 문서의 "상자 머리 로봇 두지 않는다"와 어긋남 |
| RB-09 | nit | (문구 톤) W4 힌트의 "←" 대입 기호(편집기에 없는 기호) · W4 업적만 해요체 · W4 s11 en 문법 · W4 "별 조각" ↔ 실패 문장 "보석" · 오토 대사 "외바퀴" ↔ 생성기 다리 · 끝 화면 "꽂히면" 등 |

- 키보드 길 실측: **W4 s05 ★3(키 96 · 마우스 0) · W4 s06 ★3(키 122 · 마우스 0 — op_add 안 칩까지 Tab) · W2 s01 튜토리얼(코치) ★3(키 48 · 마우스 0)** — 메인 메뉴부터 보상까지 키 이벤트(`Viewport.push_input`)만. 막힌 곳 = W4 s07·s12(RB-01). **건너뛴 걸음**: 시작 저장 준비(앞 월드 ★3 끝 · 같은 월드 앞 미션 끝 — 사람이 이미 놀았던 저장, 키 입력 아님) 하나뿐. 대본은 어느 타일·칩으로 갈지 정할 때 화면 상태(초점·고른 타일·칩 말풍선)를 **읽기만** 했고 마우스·내부 편집 함수는 쓰지 않았다. RB-06 측정만 기준 해답을 편집 연산으로 채웠다(입력 길 판정 아님).
- 판별력 변이 **30개(새 화면 값 17 · 0.2.1 CD-1~CD-7 고침 13)** → 잡힘 22 · 살아남음 8(RB-03·04·05). CD-1~CD-7은 각각 하나 이상 변이를 넣었고 **CD-2의 Shift+Tab 하나만 살아남음**.

---

### RB-01 — W4 s07 · s12는 키보드만으로 못 푼다(「변수 만들기」 키보드 길 없음) (important · 실측)

- **무엇이 틀렸나**: W4에서 변수 블록이 필요한 스테이지는 s05·s06·s07·s08·s09·s12, 그중 **s07·s12는 팔레트 `preset_variables`가 없어** 아이가 「변수 만들기」를 눌러야 변수 타일이 켜진다(기준 해답 변수 `v1` = 만들기 결과 — 처음 값 0 · 이름 `core.var.preset_a`). 그런데 「변수 만들기」는
  - `BlockView.Part`(role `tool`)라 `focus_mode = FOCUS_CLICK`(`presentation/editor/block_view.gd:129`) — 키보드 초점을 받지 않고,
  - 편집 화면 Tab 사슬(`presentation/editor/coding_editor_screen.gd:1230-1249` — 상단 바 · 팔레트 · 유령 띠 · **프로그램 영역 하나** · 제어 바 · 보드 위)에도 없으며,
  - 프로그램 영역 키(`presentation/editor/block_editor.gd:2078-2140` `_handle_key`)에도 만들기 키가 없다.
  - 팔레트 ↑↓는 꺼진 타일을 건너뛴다(`presentation/editor/palette_view.gd:306-317` — "켜진 타일만") → 꺼진 변수 타일에서 Enter로 이유 말풍선("먼저 '변수 만들기'를 해 봐")조차 볼 수 없다. 힌트 3단계 유령(s07 첫 유령 = `variable_set`)도 같은 꺼진 항목이라 거절(`block_editor.gd:1011`).
- **영향**: 키보드만 쓰는 아이는 W4 s07과 **엔딩 스테이지 s12**를 끝낼 수 없다 → 끝 화면에 닿지 못함. UI_UX_SPEC §8 "키보드만으로 … **블록 편집 전부**"(UX-H09) 위반. CHANGELOG `[0.2.1]` CD-2 줄은 "UX-H09 … 위반"을 W4 s05·s06·**s07**·s09·**s12**에 대해 고쳤다고 적었고(D-101 CD-2와 같은 범위), D-102는 그대로 받았다 — 실제로 키보드만으로 끝까지 되는 것은 s05·s06·s09(프리셋 있음)뿐이다(s09는 s05·s06과 같은 꼴이라 읽기로 — 돌리지 않음). F1 키보드 시험 `tests/integration/ui/test_p5_f1_chip_tap_target.gd:250` `test_cd2_keyboard_only_puts_the_variable_into_the_steps_chip`은 s05(프리셋 있음)만 본다. P5-D `w4_full` 대본은 「변수 만들기」를 마우스로 누른다.
- **재현(돌려 봄 — 키 이벤트 `Viewport.push_input`만, 마우스 0)**:
  - `BOKO_GODOT_HOME=$PWD/build/scratch/rb/kbd_s7/home tools/ci/g --headless --path . --script res://build/scratch/rb/kbd_main.gd -- --stage=7`(저장 준비 = W1~W3 ★3 끝 + W4 m01 끝 — 키 입력이 아님)
  - 메인 메뉴 ↓ Enter → 월드맵 → ←→ `Tag_space_adventure` → Tab `Stages` Enter → s07 타일 Enter → 「시작!」 Enter → 편집기. Tab 40번 한 바퀴의 정지점: `TAB STOPS forward=Pause, Goal0, Mission, PaletteView, ProgramAreaView, Speed, Hint, CameraTop` · `MakeVariable focused ever=false` · `palette variable_set enabled=false value_variable enabled=false` · 프로그램 영역에서 Enter·Space·Insert·N·V·+ 뒤 `variables after key attempts=0` · `pick variable_set by keyboard ok=false`(로그 `build/scratch/rb/kbd_s7/out.log`).
  - 대조(같은 대본, 프리셋 있는 스테이지): s05 `RESULT DONE keys=96 mouse=0` · 보상 `"stars":3` · s06 `RESULT DONE keys=122 mouse=0` · `"stars":3`(`build/scratch/rb/kbd1/out.log` · `kbd_s6/out.log`).
- **제안**: Core PATCH — 「변수 만들기」(와 같은 머리줄의 ⋯ 「모두 지우기」 메뉴 — 같은 `_tool`, 역시 키보드 길 없음)를 키보드로 닿게(프로그램 영역 키 하나 또는 Tab 정지점 + Enter, UI_UX_SPEC 5.11절 표에 행 추가). 시험: s07 또는 s12를 실제 키만으로 ★3(지금 `kbd_driver.gd`의 s05 꼴). CHANGELOG [0.2.1] CD-2 줄의 범위 문구를 고침(s07·s12는 미해결로).

### RB-02 — 키보드로 식 블록(알약)을 고를 수 없다 — 칩 자리 알약을 빼거나 바꿀 길 없음 (pre_existing · 실측)

- **무엇이 틀렸나**: 키보드 ↑↓는 문장 블록만 돈다(`block_editor.gd:2142` `_statement_order` · `:2160` `_select_step`). Enter는 선택 문장의 "첫 칩"을 여는데(`:2225` `_open_first_chip`) 칩 자리에 알약(`value_variable`)이 들어가면 그 문장 머리에 직접 붙은 칩이 없어 **아무것도 열리지 않는다**(알약의 이름 칩은 소켓 안). 그래서 Tab 칩 고리(0.2.1)에도 들어갈 수 없다. 이때 Delete = 선택 문장 **통째로** 지움. 마우스는 알약 머리를 눌러 고른 뒤 Delete로 뺀다(`tests/integration/ui/test_p5_f1_chip_tap_target.gd:319` — 그 시험도 알약 선택은 마우스 클릭).
- **재현(돌려 봄)**: `kbd_main.gd -- --stage=55`(W4 s05) — 키만으로 반복 + 앞으로 가기 + 칸 수 칩에 변수 → 앞으로 가기 선택 Enter: `Enter on move_forward: popover=false picker=false cursor=n1/body/1` → Delete: `main=[{"block_id":"repeat_times","body":[] …}]`(앞으로 가기째 사라짐)(`build/scratch/rb/k_pill/out.log`).
- **영향**: 키보드 아이는 잘못 넣은 알약을 되돌리기(Ctrl+Z)로만 고칠 수 있다(바로 뒤가 아니면 문장을 지우고 다시). ◇ 조건 알약(P3부터)도 같은 꼴이라 pre_existing으로 두지만, 0.2.1이 "칩 자리 식 넣기"를 키보드에 연 지금 W4 s05~s12에서 처음 자주 생긴다. UX-H09 "블록 편집 전부".
- **제안**: Core PATCH 후보(Queen) — 선택이 문장일 때 → 키로 그 문장 식 칸·알약으로 내려가기(§5.11 "→ = 몸통 안"처럼) 또는 Enter가 알약 이름 칩을 열고 그 말풍선에서 Delete = 알약 빼기. 시험: 키만으로 알약 넣기 → 빼기 → 칩 숫자 돌아옴.

### RB-03 — 월드맵 카드 별 글 변이가 모든 자동 점검을 지난다 (pre_existing · 판별력 · 실측 + 읽기)

- **변이 M1**: `presentation/menus/world_map/world_map_screen.gd:542` `_card_stars.text = "%d/%d" % [e.stars_earned, e.stars_total]` → `[e.stars_total, e.stars_total]`(번 별 대신 최대 별). 빠른 suite 4개(`test_world_map_screen` · `test_fh_menus` · `test_module_registry_flow` · `test_menu_p4`) **41 testcase 통과**(13.5 s). 이름표 별 −1(M2, `:506`)도 같은 4개 통과.
- **왜 못 잡나(읽기)**: SCN-07 `tests/scenario/test_w2_w4_playthrough.gd:236`은 카드 글을 월드를 다 끝낸 뒤(`3n/3n` — earned = total)만 보고, 시작 때(`:101`)는 이름표 별만 본다. P5-D ⑥ `map`은 월드 끝 카드만(`tools/development/auto_playcheck/p4_worlds.gd:346` — `stars = stars_total`). 그래서 "번 별 대신 최대"는 어디서도 다르지 않다. M2(이름표 −1)는 SCN-07 `:235`가 끝난 뒤 `30/30`과 비교하므로 잡힐 것(읽기 — 돌리지 않음).
- **SCN-07로 M1 실측**: `test_w2_w4_full_autoplay` **PASSED**(559.3 s · 변이 그대로) — W2~W4를 처음부터 끝까지 도는 시나리오도 카드 별 글이 틀린 것을 못 잡는다(로그 `build/scratch/rb/mut/M1_map_card_stars_scn07.log`).
- **어느 시험이 잡아야 했나**: `test_world_map_screen.gd`(일부만 깬 진행 — 예 별 4/36에서 카드·이름표 글) 또는 SCN-07 시작 때(`drawn0["card_stars"]` = `0/30`) 한 줄.
- **제안**: 시험 PR — 위 한 줄. P4부터 있던 카드라 pre_existing, P5가 더한 점검(SCN-07 · P5-D ⑥)도 같은 틈을 되풀이.

### RB-04 — 끝 화면 "끝낸 섬 n / m"은 10분 시나리오 하나만 잡는다 (nit · 판별력 · 실측)

- **변이 E2**: `presentation/menus/ending/ending_screen.gd` `totals()`의 `if view.is_world_completed(w.module_id):` → `if w != null:`(완료 안 한 섬도 셈) · **E3**: `out["worlds_done"] = done` 뒤에 `out["worlds_total"] = done`(분모 = 분자). 끝 화면 suite 3개(`test_ending_screen` · `test_world_complete_flow`(integration) · `test_p5_f1_ending_fit`) 11 testcase **통과**(각 24 s).
- **왜**: 빠른 시험은 등록 섬 1개(1/1) 또는 4개 모두 완료(4/4) 저장만 쓴다 — 두 변이 모두 같은 글. P5-D ⑥ `ending`의 기대값은 데이터에서 세지만(`p4_worlds.gd:330`) 실제 길(all_worlds·w4_full)에서는 늘 4 / 4라 역시 같다. SCN-07은 W1~W3에 완료 표시가 없는 저장이라 "1 / 4"를 기대 → 잡는다.
- **SCN-07 실측(E3)**: `test_w2_w4_full_autoplay` FAILED(559.8 s) — `Expecting: '끝낸 섬 1 / 4' but was '끝낸 섬 1 / 1'` at `tests/scenario/test_w2_w4_playthrough.gd:188`(로그 `build/scratch/rb/mut/E3_end_total_eq_done_scn07.log`). 즉 C6 전체에서는 잡히지만 10분짜리 시나리오 하나에만 걸려 있다. E2는 같은 단언으로 잡힐 것(읽기 — 돌리지 않음).
- **제안**: `test_world_complete_flow` 또는 끝 화면 시험에 "섬 2개 중 1개 완료 = 1 / 2" 한 줄(빠른 시험에서). nit.

### RB-05 — 살아남은 작은 변이 넷 (nit · 판별력 · 실측)

| 변이 | 넣은 곳 | 돌린 시험(통과) | 어느 시험이 잡아야 했나 |
|---|---|---|---|
| T2 권유에 답 없이 다시 실패하면 🤝 칩(`coding_editor_screen.gd:839` 줄 삭제) | 함께 풀기 | `test_solve_together.gd` 6 testcase | 같은 suite — "권유를 무시하고(거절·수락 없이) 다시 실패 → `is_together_chip_on()`". 지금 시험은 거절(Esc) 갈래만 — 거절은 `decline_together`가 칩을 따로 켠다 |
| C2c 말풍선 Shift+Tab도 다음 칩(`param_popover.gd` `chip_step.emit(1)`) | CD-2 | `test_p5_f1_chip_tap_target` 등 18 | `test_cd2_tab_walks_the_chips_of_one_statement`가 칩 **2개** 문장(variable_change)만 써서 +1 = −1. 칩 3개 문장(variable_set + op_add: 이름 · 왼쪽 · 오른쪽)으로 |
| H2 유령 수 화면 상한 ⌊par/2⌋ → par(`coding_editor_screen.gd:789`) | 힌트 3단계 | `test_hint_aids_w1` · `test_ghost_strip` · `test_solve_together` 17 | 실제 데이터는 검증기 상한 안이라 화면 상한이 쓰인 적이 없다 — 상한을 넘는 견본 스테이지(검증을 거치지 않은 세션)로 화면 자름을 한 줄 |
| P2 연결 표시 그리지 않음(`overlay_marks.gd` `_draw_links(b)` → `pass`) | 연결 표시 | `test_puzzle_fog_reveal` 등 30 | 시험은 `link_marks()` **데이터**만 본다 — 그리기 몫은 headless에서 아무도 안 본다(창 그림·사람 확인 몫, 아래 목록). `CanvasBatch` 선 수를 세는 단위 시험이면 headless로도 됨 |

### RB-06 — Compact 긴 프로그램(W4 s12) — 칩이 넘김 밖 · 넘김 수단 8 px (pre_existing · 측정 + 사람 확인)

- **측정(돌려 봄)**: 실제 셸 1280×720(Compact)에서 W4 s12 기준 해답 전체를 **편집 연산으로 채운 뒤**(ProgramFill — 입력 길 판정이 아님) 프로그램 영역의 칩·이름 칩을 잼(`build/scratch/rb/measure.gd`, 로그 `build/scratch/rb/m_w4s12/out.log`):
  - 넘김 칸 400×368 · 가로 막대 `max 796 page 392`(내용 폭 약 2배) · 세로 `max 1350 page 360` · **막대 두께 세로 8 px · 가로 8 px**(테마에 ScrollBar 지정 없음 — Godot 기본).
  - 칩 10개: 처음 화면에 다 보임 2 · 일부 2 · 밖 6 · **가로 넘김 필요 5**(필요 넘김 35 · 83 · 190 · 326 px). 첫 문장 `변수 정하기 v1 = 6`의 값 칩(아이가 0 → 6으로 바꿔야 함) = **처음에 36%(약 20 px 폭)만 보임** — P5-D 관찰 O-1과 같은 자리. `ensure_control_visible`로는 모두 98% 이상 보이게 됨(넘기면 닿는다).
  - W3 s08: 칩 1개, 처음엔 밖(세로 135 px + 가로 3 px) — 넘기면 됨. W2 s10: 칩 0개 문제 없음(19조각 모두 넘기면 보임).
- **왜 결함 후보인가**: 프로그램 영역에는 팔레트(UI_UX_SPEC 5.9절 "▲▼ 64×64 + 휠")와 달리 넘김 단추가 없다 — 마우스로 가로 넘김 = 8 px 가로 막대 끌기 또는 Shift+휠(아이가 알기 어려움). UX-A01(64 · 보조 48)은 "넘겨서 닿으면 통과"(P5-D N-D03)이고 막대 자체 크기는 재지 않는다. W1~W3은 가로 넘김이 거의 필요 없었고, W4 s12(엔딩)에서 처음 "바꿔야 하는 칩이 가로 넘김 뒤"가 된다.
- **제안**: Queen 판단 — 사람 확인(창 · 8~9세 마우스) 뒤 Core PATCH 후보: 프로그램 영역 가로 넘김 단추 또는 머리줄 접기, 넘김 막대 두께 테마 값. 또는 UX-A01 판정에 "넘김 막대 ≥ 보조 48" 추가.

### RB-07 — 0.2.1 CD-2가 기존 월드(W1)의 탭 넣기 자리를 바꿈 — 보고 문구에 없음 (nit · 읽기)

- `core/domain/coding/program_model.gd:341-350` `tap_target`: 커서가 식 칸(칩)이면 문장 블록은 "그 칩 문장 뒤". 0.2.1부터 칩 누름이 커서를 칩으로 옮긴다(`block_editor.gd` `_open_for_part` — `_set_cursor(... input:<이름>)`). → W1에서도 "블록 셋을 넣고 → 첫 블록 칸 수를 고치고 → 새 블록 탭"이면 새 블록이 **첫 블록 뒤**로 들어간다(전에는 커서 그대로 = 끝). F1 메모 7절 ①이 스스로 "전과 다를 수 있음"이라 적었고 CE v0.4.8 ED-CUR1에 규칙이 있다 — 그러나 CHANGELOG `[0.2.1]`은 "새 월드가 처음 쓴 기능의 기존 결함"만 적고 **기존 월드 동작 변화**로는 적지 않았다(D-101 "정본에 있는 동작을 맞춤").
- 실측은 마우스 클릭이 필요해 하지 않았다(키보드 선택은 원래도 커서를 그 블록 뒤로 옮김 — 차이 없음). unverified(실행) / 코드·정본으로는 확실.
- **제안**: 보고서 "Core 쪽 변경 목록"에 "W1 편집 동작 변화(칩 고친 뒤 탭 자리)" 한 줄 + 사람 확인(W1 아이가 헷갈리는가).

### RB-08 — 독자 IP: 글 근거 (nit · 판정은 사람 — 아래 "사람 확인 목록")

| 대상 | 무엇을 만드나(근거) | 닮을 수 있는 것 | 가능성(글로만) |
|---|---|---|---|
| W3 s03·s05·s07·s09·s10 · W4 s04·s08·s10·s11 보드 | 보석 결정(`presentation/procedural/lowpoly_puzzle.gd:101-114`) + 레버 스위치(`:216-232`) + 접히는 다리 + 감지 블록 "앞이 막혔나?·아이템 위인가?·목표에 왔나?"(`localization/ko/blocks.json:75-81`). W2 문서는 바로 이 이유로 "보석 없음 — 독자 IP"(`docs/game-design/worlds/robo_factory.md:25`) | Swift Playgrounds Learn to Code(보석·스위치·isBlocked·isOnGem) | 중간~높음 |
| 포리·소리(W3 NPC) | 분홍·파랑 몸 + 분홍 갓 `#E46F9C` + 흰 점 5(`presentation/procedural/lowpoly_cosmetics.gd:255-273` · `modules/mystery_forest/world.json` NPC 외형) | Toad · Toadette | 중간~높음 |
| W2 s05 "로봇 생산 라인" | 제목·브리핑이 장치를 "로봇"이라 부름(`modules/robo_factory/locales/ko.json:36-38`) · 장치 메시 = 둥근 상자 + 어두운 앞판 + 위 반구 등(`lowpoly_puzzle.gd:283-298`) — W2 문서 `robo_factory.md:146` "보드에 … 상자 머리 로봇을 두지 않는다" | 격자 위 상자 로봇(Lightbot 계열) | 중간 |
| 셈(W4 NPC) | 노란 상자 몸 + 두 다리 + 민트 둥근 상자 머리 + 목 + 어두운 화면(`npc_parts.gd` box 치수 · `lowpoly_cosmetics.gd:294-318`) | Wall-E · BMO | 중간 |
| 반디(W3) · 미(W2 분홍 구) · 오토(원기둥 + 돔) | `lowpoly_cosmetics.gd:233-250` · `:221-229` · `:207-217` | Navi · Kirby · R2-D2 실루엣 | 낮음~중간 |
| 이름 | Otto(어린이 코딩 로봇 "Otto DIY" — unverified) · 노바 선장 | 기존 교육 로봇·작품 이름 | 중간(웹 검색 안 함 — unverified) |
| 끝 화면 · 월드맵 · 컷신 | 카드 + 별 셋 + 숫자 둘(`ending_screen.gd`) · 5×5 타일 섬 줄 · 컷신 장면 차례(훅 두 개) | 흔한 3별 결과 화면 | 낮음 |

- 서브 검토(글 대조)로 모았고, 위 근거 줄은 R-β가 파일에서 다시 확인함(`robo_factory.md:25·146` · 오토 대사 `외바퀴` · `npc_parts.gd:24-26` 원기둥 `legs: true`). 그림 닮음은 단정하지 않는다.

### RB-09 — 문구 톤 (nit · 확인한 줄)

- W4 힌트에 대입 기호 "←": `modules/space_adventure/locales/ko.json:48` `s06.hint.2` "'연료 ← 연료 + 2'로 계산해 둬." · `:55` `s07.hint.2` · `:69` `s09.hint.2` — 편집기 어디에도 "←" 표기가 없다(블록 이름 = "변수 정하기·변수 바꾸기"). 8~9세가 블록으로 옮기기 어렵다.
- 말투 섞임: `space_adventure.ach.world_complete.desc`(`ko.json:136`) "…마쳤어요." — 다른 세 월드 같은 키는 반말 "해냈어!"(`adventure_island` ko:152 · `robo_factory` ko:134 · `mystery_forest` ko:129). §1.4 반말 규칙.
- en 문법: `space_adventure.stage.s11.briefing`(`en.json:80`) "On an item or blocked? Use a hand, not on lights." · ko(`:80`) "…신호등은 쉬게."도 덫 규칙이 수수께끼처럼 읽힘.
- 이름 어긋남: W4 s04·s08 이야기는 "별 조각"(`ko.json:31-33,59,61`)인데 `goals_not_met` 문장의 `{item}`은 `core.mechanic.gem.name`(보석)으로 번역(`core/domain/board/board_simulation.gd:445-452`) — 같은 스테이지 실패 화면이 "보석 …"이라 말함(Q-P5-9 "아이템 이름 = Core 이름"과 브리핑 글이 어긋남).
- 말·그림 어긋남: 오토 대사 "내 외바퀴도 하나-둘"(`modules/robo_factory/locales/ko.json:107`) — 생성기 원기둥 리그는 다리(`presentation/procedural/npc_parts.gd:24-26` `legs: true`), W2 문서도 "외바퀴".
- 끝 화면 한 줄 `core.ui.banner.ending_line`(`localization/ko/ending.json:9`) "새 섬이 꽂히면 또 만나!" — "꽂히다"는 모듈을 꽂는 개발 쪽 비유.
- 그 밖(서브 검토 — 가볍게): 덫 "그대로 둬" 실패 힌트 `core.fail.goals_not_met.entity_state.keep.hint`(`localization/ko/coding.json:96`) "어디서 손을 쓰면 안 됐을까?"는 되짚어 묻는 꼴 · W2 `obj_challenge.title` "최적화된 반복 설계"(미션 패널 "배우는 것"에 보임) · W2 en s03 "One extra and you fall!"(실패 주어 = 아이) · 함께 풀기 마지막 줄 "힌트는 여기까지야."(`localization/ko/puzzle.json:74`).
- 문제없음으로 확인: 함께 풀기 권유·「같이 풀기/혼자 할래」에 실패 수 표시·탓하는 말 없음 · 다리 접힘 실패 문장 · ko 금지어("실패·틀렸·또?·남은 기회") 0건.

---

### 새 화면 실제 동작 — 확인한 것(문제없음)

| 화면·길 | 무엇으로 | 본 값 |
|---|---|---|
| 메인 메뉴 → 월드맵 → 섬 고르기 → 📋 → 스테이지 목록 → 미션 패널 「시작!」 → 새 블록 카드 → 편집기 | 실제 셸 키만(위 대본) | 초점 = Continue → ↓ WorldMap → 월드맵 초점 `Tag_<섬>` → ←→ 섬 · ↓ = `Enter` · Tab 차례 Tag → Stages → Enter → Back → Settings · 스테이지 목록 초점 = 첫 열린 미완료 타일 · 미션 패널 초점 = Start · 새 블록 카드 초점 = Ok |
| 0.2.1 칩 길(CD-2): Enter = 첫 칩 + 커서 = 칩 · 안내 줄 · Esc 뒤 커서 유지 · Shift+Tab 팔레트 → 값 블록 Enter = 칩 자리 · 이름 고르기 안 Tab → 숫자 칩 · op_add 안 왼쪽·오른쪽 칩까지 Tab | 실측 s05·s06 | `popover open=true hint=core.editor.chip.tap_value param=steps cursor=n2/input:steps/-1` · `after Esc … cursor=n2/input:steps/-1` · `chip open node=n8(value_number) … cursor=n7/left/-1` · `n9 … cursor=n7/right/-1` |
| CD-3 코치(W2 s01): 팔레트 타일 대상 3단계 · 구멍 안 프로그램 영역(t4) Tab 닿음 · t5 실행 단추 | 실측 | t3 `Tile_interact` 구멍 `(1072,464) 192×80` = 타일 자리(넘김 안) · t4 Tab 사슬 Next → Skip → ProgramAreaView · ★3 `keys=48 mouse=0` |
| 보상 화면 Enter | 실측 | 연출 중 첫 Enter = 연출 끝(정본 RB-10), 둘째 Enter = 「다음 단계」 → 다음 스테이지(새 블록 카드 초점) |
| 4섬 월드맵 쪽 넘김(Compact 4/쪽) | 변이 M3(3/쪽) | 잡힘 — `test_boot_to_world_map_cards` |
| 힌트 3단계 유령이 정의 안 된 함수·변수를 부를 때 | 읽기(`block_registry.gd:216-248` · `block_editor.gd:1011`) | W4 s02·s03·s04·s07·s12 유령에 `function_call`/`variable_set`이 있으나 거절 말풍선이 "먼저 '함수 만들기'/'변수 만들기'를 해 봐" — 막다른 문장 아님(키보드는 RB-01) |

### 판별력 변이 표 (30개 — 넣고 그 suite → `git checkout` 되돌림)

| ID | 무엇을 틀렸나 | 파일 | 결과 | 잡은 시험(예) |
|---|---|---|---|---|
| E1 | 끝 화면 모은 별 +1 | `presentation/menus/ending/ending_screen.gd` | 잡힘 3/11 | `test_fallback_cards_then_the_ending_screen…` · `test_ending_fits_the_screen…` |
| E2 | 끝낸 섬 = 등록 섬 전부 | 〃 | **살아남음** 0/11 | RB-04 |
| E3 | 섬 수 분모 = 분자 | 〃 | **살아남음** 0/11 | RB-04 |
| M1 | 월드맵 카드 별 = 최대 | `presentation/menus/world_map/world_map_screen.gd` | **살아남음** 0/41 | RB-03 |
| M2 | 섬 이름표 별 −1 | 〃 | **살아남음**(빠른 4 suite) 0/41 | SCN-07 `:235`(읽기) |
| M3 | Compact 쪽당 섬 4 → 3 | 〃 | 잡힘 1/41 | `test_boot_to_world_map_cards` |
| R1 | 보상 새 줄 WorldStory 안 그림 | `presentation/menus/reward/reward_screen.gd` | 잡힘 3/32 | `test_next_goes_to_the_hub_story…` |
| F1 | 실패 원인 `.bridge_folded` 빠짐 | `core/domain/board/board_simulation.gd` | 잡힘 | `test_fall_through_a_bridge_this_run_folded…` |
| F2 | 목표 "그대로 둬" `.keep` 빠짐 | 〃 | 잡힘 | `test_keep_goal_failure_says_it_was_changed` |
| G1 | 목표 칩 `label_key` 무시 | `presentation/editor/top_bar.gd` | 잡힘 3/4 | `test_goal_label_key_is_drawn_on_goal_chips` |
| H1 | 힌트 2단계 팔레트 빛남 없음 | `presentation/editor/palette_view.gd` | 잡힘 7/17 | `test_glow_shows_on_a_dimmed_tile` |
| H2 | 유령 상한 ⌊par/2⌋ → par | `presentation/editor/coding_editor_screen.gd` | **살아남음** | RB-05 |
| T1 | 함께 풀기 3 → 4번 실패 뒤 | 〃 | 잡힘 | `test_keyboard_tab_to_accept_and_enter` 등 |
| T2 | 답 없이 다시 실패 → 🤝 칩 없음 | 〃 | **살아남음** | RB-05 |
| P1 | `fog_reveal` 무시 | `presentation/puzzle/board_presenter.gd` | 잡힘 | `test_fog_reveal_keeps_listed_entities_drawn` |
| P2 | 연결 표시 안 그림 | `presentation/hud/overlay_marks.gd` | **살아남음** | RB-05 |
| P3 | 장치 꺼짐도 켜짐 모양 | `presentation/puzzle/entity_view.gd` | 잡힘 | `test_on_and_off_differ_in_shape_not_only_colour` |
| C1 | CD-1 초안에 프리셋 안 더함 | `core/application/stage/stage_manager.gd` | 잡힘 | `test_draft_without_preset_gets_it_appended` |
| C1b | CD-1 시작 프로그램에 프리셋 안 더함 | 〃 | 잡힘 | `test_starter_program_gets_presets` |
| C2a | CD-2 말풍선 닫으면 커서가 main 끝 | `presentation/editor/block_editor.gd` | 잡힘 7/18 | `test_cd2_keyboard_only_puts_the_variable…`("closing the bubble moved the cursor") |
| C2b | CD-2 Tab 고리가 ◇ 칸 안 식 칩으로 안 내려감 | 〃 | 잡힘 | `test_cd2_tab_walks_the_chips_of_one_statement` |
| C2c | CD-2 말풍선 Shift+Tab = 다음 칩 | `presentation/editor/param_popover.gd` | **살아남음** | RB-05 |
| C2d | CD-2 안내 줄 안 보임 | `block_editor.gd` | 잡힘 | `test_chip_hint_only_when_a_value_block_fits` |
| C2e | CD-2 이름 고르기 안 Tab 무시 | `presentation/editor/name_picker.gd` | 잡힘 | `test_cd2_tab_walks_the_chips_of_one_statement` |
| C3 | CD-3 가려진 대상 = 보이는 조각만 | `presentation/ui/overlays/coach_overlay.gd` | 잡힘 | `test_hole_follows_the_visible_part_of_the_target` |
| C4 | CD-4 「변수 만들기」 64 → 56 | `presentation/editor/program_area_view.gd` | 잡힘 | `test_cd1_s05_opens_with_the_preset_variable_drawn` |
| C5a | CD-5 끝 화면 숫자 줄 맞춤 끔 | `ending_screen.gd` | 잡힘 | `test_ending_fits_the_screen…` |
| C5b | CD-5 보상 제목 줄 = 한 줄 상자 | `reward_screen.gd` | 잡힘 | `test_world_complete_reward_line_and_story_picker_fit` |
| C6 | CD-6 "배우는 것"을 넘김 몸통 안으로 | `presentation/hud/mission_panel.gd` | 잡힘 | `test_reward_and_learn_sit_outside_the_scrolling_body_in_order` |
| C7 | CD-7 끝내기가 별 Tween 안 멈춤 | `ending_screen.gd` | 잡힘 | `test_finish_mid_pop_stays_settled` |

- 각 변이의 suite·로그 = `build/scratch/rb/spec.json` · `build/scratch/rb/mut/<ID>.log` · 결과 줄 `build/scratch/rb/mut_results.jsonl`. "잡힘"은 모두 단언 실패 내용으로 확인(컴파일 오류·시간 초과 0).
- P5-D 대본(⑥⑦) 쪽은 돌리지 않고 읽기로 대조: ⑥ `map` = 월드 끝 카드만 · ⑥ `ending` = 실제 길 4/4 → M1·E2·E3를 못 잡는 꼴(RB-03·04). ⑦은 P5-D가 CD-4를 실제로 잡은 기록이 있어 다시 넣지 않음.

### 시도했지만 찾지 못한 것

- 키보드 덫·막힘: 메뉴 → 월드맵 → 📋 → 목록 → 미션 패널 → 새 블록 카드 → 편집 → 실행(F5) → 보상 → 다음 단계에서 초점이 사라져 막히는 곳 없음(새 블록 카드 닫은 직후 초점 = 없음 → 첫 Tab = 일시정지 단추, 막힘 아님). 코치 t4(구멍 = 프로그램 영역)에서 Tab이 프로그램 영역에 닿음.
- CD-3: W2 s01 t3 `palette_block:interact` 구멍이 타일 자리(넘김 안)에 뚫림 — 0.2.0 꼴(제어 바 💡 위) 재현 안 됨.
- 월드맵 4섬: Compact 한 쪽에 4개, ←→가 고른 섬을 따라가고 Tab이 「스테이지」에 닿음. 5섬(리허설) 쪽 넘김은 변이 M3·IT-MR-01이 봄.
- 끝 화면 숫자·보상 새 줄·실패 원인 변형·목표 칩 글·장치 모양·`fog_reveal`·코치 구멍·미션 패널 보상 줄·CD-7 끝내기: 변이 모두 잡힘.
- 힌트 3단계 유령이 정의 안 된 함수·변수를 부르는 W4 s02·s03·s04·s07·s12 — 막다른 문장 아님("먼저 '함수 만들기'를 해 봐").
- W3 덫(스위치 → 다리) 실패 문장: s03·s07·s10은 `.bridge_folded` 원인 문장, s05·s09의 덫 실패는 `endless_loop`(원인 문장 없음 — Q-I0-3 "힌트 1이 맡음"으로 이미 받은 결정 — 새 지적 아님).
- Compact W3 s08·W2 s10: 모든 칩이 넘기면 다 보임.
- 함께 풀기·🤝 칩 키보드: 기존 시험(`test_keyboard_decline_with_esc_then_chip_enter_accepts` · `test_keyboard_tab_to_accept_and_enter`)이 실제 키로 봄 — 변이 T1이 둘 다 깸.
- 월드 완료 컷신 흐름(W2 `factory_complete` · W4 `ending` → 끝 화면 → 월드맵)은 다시 돌리지 않았다 — SCN-07(훅 실행·대체 카드 아님 단언)과 P5-D `w2_full`·`w4_full`(⑥ 끝 화면 값)이 실제 셸로 본다. 흐름 쪽 빠른 시험(`test_world_complete_flow` 2개 · `test_ending_screen`)이 변이 E1·R1·C5·C7을 잡는 것은 확인했다.
- 하지 않은 것: 함께 풀기 권유를 실제 셸에서 3번 실패로 띄우기(시험이 봄) · P5-D 대본에 변이 넣고 돌리기(읽기로 대조) · W4 s09 키보드 실측(s05·s06과 같은 꼴 — 읽기) · 서브 검토가 웹 검색을 하지 않아 이름 충돌은 unverified.

### 창 확인 필요 (headless로는 판정 못 함 — Queen 창 실행 몫)

1. Regular(1920×1080) 편집기: W4 s12 프로그램 영역 넘김(RB-06은 Compact만 잼 — headless는 늘 1280×720).
2. 연결 표시 선이 실제로 그려지는가(변이 P2가 살아남음 — 그림만이 증거) · 안개 칸 그림 · 장치 켜짐/꺼짐 모양.
3. 끝 화면·보상 화면 xx·큰 글자 창 UX-A03(CD-5 — F1 메모의 창 확인 목록 그대로, 이번에 돌리지 않음).
4. 8 px 넘김 막대 · W4 s12 첫 값 칩 36% 노출(RB-06)이 실제 마우스로 눌리는가.

### 사람 확인 목록

1. **RB-08 그림 대조**: 숲섬 s03·s07, 별항구 s04·s08·s11 보드 캡처 ↔ Swift Playgrounds Learn to Code 보석·스위치 화면 · 포리·소리 정면·흑백 실루엣 ↔ Toad·Toadette · 보코 버섯 모자 · W2 s05 "로봇" 장치 ↔ 격자 위 상자 로봇 · 셈 ↔ Wall-E·BMO · 미 ↔ Kirby · 반디 ↔ Navi · 오토 ↔ R2-D2(외바퀴 없음도) · 별항구 칠판 무늬 ↔ Scratch 블록.
2. 이름: Otto(교육용 로봇 "Otto DIY") · 노바 선장 · W1 en "Adventure Island"(게임 시리즈 이름) — 상표·작품 검색.
3. RB-09 문구(톤 · "←" · 해요체 · en 문법 · 별 조각/보석 · "꽂히면") — 문구 담당 확인.
4. RB-07: W1에서 "칸 수를 고친 뒤 새 블록이 중간에 들어가는" 것이 아이에게 자연스러운가.
5. RB-06: 8~9세가 W4 s12를 Compact 마우스로 가로 넘겨 값 칩을 바꿀 수 있는가.

### 돌린 명령 (작업 트리 = 저장소 뿌리, `BOKO_GODOT_HOME=build/scratch/rb/<…>/home`)

| 명령 | 결과 |
|---|---|
| `git checkout --detach 681cb15` · `git log --oneline -1` | `681cb15 Core PATCH 0.2.1 CD-7 …` (태그 `core-v0.2.1`) |
| `python3 tools/ci/pre_import_check.py` | `PRE_IMPORT_CHECK RESULT: PASS violations=0 files=102 warnings=0` |
| `tools/ci/to 900 tools/ci/g --headless --path . --import` | 종료 0 |
| `tools/ci/run_tests.sh --report-dir res://build/scratch/rb/base1 --timeout 1500 --add <19 suite>`(끝 화면 · 월드 완료 흐름 2 · 월드맵 · 실패 원인 · 목표 칩 · 힌트 · 함께 풀기 · 안개 3 · 장치 모양 · 유령 띠 · 보상 2 · F1 칩 2 · F1 코치 · F1 프리셋) | 기준: 19 suite 모두 통과 · 65 s |
| `tools/ci/g --headless --path . --script res://build/scratch/rb/kbd_main.gd -- --stage=5` | W4 s05 키만 `RESULT DONE keys=96 mouse=0` · 보상 `"stars":3` · 약 30 s |
| 같은 대본 `--stage=6` · `--stage=7` · `--world=2 --stage=1` · `--stage=55` | s06 ★3 keys=122 · **s07 「변수 만들기」 못 닿음(RB-01)** · W2 s01 코치 ★3 keys=48(첫 판은 대본이 t4에서 칸 수를 안 고쳐 실패 — 대본 잘못, 고친 뒤 통과) · 알약 빼기 못 함(RB-02) |
| 같은 대본 `--mode=measure` W4 s12 · W3 s08 · W2 s10 | RB-06 수치 · 각 약 7 s |
| `python3 build/scratch/rb/mut.py build/scratch/rb/spec.json build/scratch/rb/mut_results.jsonl` | 변이 30 · 잡힘 22 · 살아남음 8 · 각 3~57 s · 끝에 `git status --short` 빈 줄 |
| `python3 build/scratch/rb/mut.py build/scratch/rb/spec_scn.json build/scratch/rb/mut_scn.jsonl`(E3 · M1 아래 SCN-07 `test_w2_w4_playthrough.gd`) | E3 → **잡힘**(559.8 s · "끝낸 섬 1 / 4" ≠ "1 / 1") · M1 → **살아남음**(559.3 s · PASSED) |
| `git status --short`(끝) | 빈 줄 — 변이 32회 모두 되돌림 확인 |
