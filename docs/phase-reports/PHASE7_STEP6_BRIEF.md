# Phase 7 단계 6 브리프 (Queen, 2026-12-21 — D-155)

> 계획 = `PHASE7_PLAN.md` 단계 6(수정 + 정본 동기화) · 근거 = 단계 5 반박 검토(BRIEF **D-153** — R-α 측정 정직성 · R-β 접근성) · 사용자 결정 **D-154**(저사양 2차 없음 — 고침은 맥(참고)과 시험으로만 확인) · 앞 결정 D-145 · D-149 · D-152. **기준 커밋 = 이 브리프를 담은 커밋**(지시문에 적는다).

## 1. 작업자 · 순서

| 작업자 | 범위(요약) | 크기 |
|---|---|---|
| **P7-F 고침** | BUG-0100 · 0101 · 0098 · 0099 · 미리 그리기 방어 · BUG-0090 시험 보강 · 발자국 번호 대비(사용자 결정 뒤) · Core **0.3.4** PATCH | M~L |
| **P7-P 측정 문서 · 판정기** | R-α 지적 전부(H1 남은 몫 · M1~M5 · L) · D-149로 취소된 약속 정리 · 예산 확정 **제안** · 판정기 두 곳 | M |
| **P7-T2 도구 · 시험 · 정본** | 게이트 사전 검사(모니터) · UX-A03 창 크기 · 저장소 경로 길이 검사 · README 대문자 잔재 · MODULE_SYSTEM 태그 이름 · ARCHITECTURE · ADR-0024 계약 · 미리보기 캡처 옛 색 · 남은 변경 요청 | M |
| **P7-FP 발자국 사진**(읽기 전용) | 발자국 번호 안 셋을 같은 화면으로 찍어 사용자에게 보일 사진 | S |

- 셋(F · P · T2)은 나란히 간다. **병합 순서(Queen)**: T2 → P → F(F가 마지막 — 0.3.4 판 올림 · 태그 `core-v0.3.4`는 Queen).
- F는 발자국 번호 대비를 **맨 끝에** 한다 — FP 사진으로 Queen이 사용자 결정을 받아 전한다(SendMessage). 결정이 오기 전에 다른 일을 끝내면 메모에 "발자국 결정 대기"로 적고 끝 보고를 한다(Queen이 이어서 맡긴다).

## 2. 공통 규칙

- `PHASE7_STEP1_BRIEF.md` 2절 그대로(자기 worktree · 기준 커밋 확인 · 임시 파일 `build/scratch/<글자>/` · 메모 `docs/phase-reports/PHASE7_NOTES_<글자>.md` · 커밋 신원 · 끝 두 줄 · **push 금지** · 더한 줄에 로컬 절대 경로 · 컴퓨터 이름 · 개인 메일 0 · 새 `.gd`는 `.uid`와 함께 · 소유 밖 = "변경 요청" · `## @test-id` · 원문 16절). 끝 보고는 7항목 40줄 이하.
- **CI**: 끝낼 때 한 번 깨끗한 커밋 트리에서 `tools/ci/run_ci.sh --phase 7`. 정상 FAIL = PR1 `not_run` · R3 `not_executed=10` · R5 `BUG-0064(windowed)` 셋뿐. 확인: `required_tests.json` `failed` = 0 · 자기 BUG 태그가 R3 · R5에 통과로 · 기존 testcase가 하나도 깨지지 않음(P7-M2 CI `2gv5` 기준).
- 문서를 고치면 R1 · R2 종료 0(R2 `out/`은 되돌림) · 추출기 마지막 줄 `total=665 r4=pass` · E 게이트 `check_required_tests.py --evidence --phase 7` `incomplete=0` 유지.
- **결함 파일**: F = BUG-0098 · 0099 · 0100 · 0101 · P = BUG-0089 · 0094 · 그 밖은 아무도 고치지 않음. `INDEX.md` · `BRIEF.md` · `PHASE7_PLAN.md` 진행 기록은 Queen만. 새 결함은 메모에 적고 Queen에게(다음 번호 BUG-0102).
- **창 실행 · 측정 자물쇠(셋 공통)**: 창(비-headless) Godot 실행 · 측정 전에 `mkdir "$(git rev-parse --git-common-dir)/boko_windowed.lock"`(모든 worktree가 함께 보는 자리)이 성공해야 한다(실패면 기다렸다 다시). 끝나면 `rmdir`. 잡은 동안에는 ① 화면 잠김 아님(`ioreg -n Root -d1 -a` `CGSSessionScreenIsLocked` 없음) ② **사람 입력 없음 90 s 이상**(`ioreg -c IOHIDSystem` `HIDIdleTime`)을 확인하고 시작 · 실행 중 입력이 들어오면 그 실행은 버리고 다시. 사용자가 맥을 쓰는 중일 수 있다 — 기다리는 것은 실패가 아니다("창 실행 대기"로 적음).
- **성능 주장**은 같은 시각 A/B(PERFORMANCE_PLAN 3.2절 · `tools/performance/p7m_ab.sh`)로만 · MC-1(다른 Godot · CI 0) 지킴. 고침은 **맥(M4) 참고 값**으로만 확인한다(D-154) — "저사양에서 고쳐졌다"고 쓰지 않는다.
- **접근성 회귀 금지**: 고대비 · 움직임 줄이기 · 읽어 주기 · `large` · `xx` · 키보드만 길.

## 3. 작업자별 범위 · 소유

### 3.1 P7-F 고침

1. **BUG-0100(중)** — `SceneManager.request()`가 덮개 `set_transition(kind, reduce_motion)`에 설정 `accessibility.reduce_motion`을 넘긴다(덮인 채 설정이 바뀌는 경우도 확인). 회귀 시험 `## @test-id BUG-0100`은 **셸 경로**(실제 `request()` → 덮개 `get_transition()` = `&"fade"`)를 지난다(R-β 탐침 `build/scratch/rb/test_rb_probe.gd` 참고 — main worktree의 gitignore 폴더). UI_UX_SPEC 7.7절 · UX-R20.
2. **BUG-0101(하)** — 설정 화면을 열 때(또는 앱이 포커스를 다시 얻을 때) 음성 목록을 한 번 다시 묻는다(`forget_voices()`) — BUG-0095(열 때마다 느린 OS 호출) 고침을 되돌리지 않는 선에서. 회귀 시험 `@test-id BUG-0101`.
3. **미리 그리기 방어(R-β 5)** — `make_warmup()` 계약: **새로 만든 · 부모 없는 노드**를 돌려준다 · 소유는 SceneManager로 넘어가 덮개 아래 붙였다가 해제한다. 위반(부모 있음 · 같은 노드 재사용)이면 경고 + 건너뜀(해제하지 않음). 열쇠는 **그 노드가 한 틀 그려진 뒤** "데워짐"으로 표시한다(최소화 창 등으로 그 틀이 안 그려지면 다음 기회에 다시). headless 시험. ARCHITECTURE · ADR-0024 글은 T2가 이 계약대로 쓴다.
4. **BUG-0099(중)** — 허브 위 배움 노트 열기 첫 틀(RD-LOW 기준선 309~332 ms · M4 `437af16` 62.9~69.3 → `0efcd3e` 108.1~113.1 ms). 먼저 headless로 여는 틀의 CPU 일(`learning_guide_screen` 짓기 · 카드 · 블록 그림)을 쪼개 재고, 창 프로파일(자물쇠)로 셰이더 · 그리기 몫을 본다 → 고침 → 같은 시각 A/B(`p7m_ab.sh --only p6` — 전 = 기준 커밋) · headless 대리 판별 시험 `@test-id BUG-0099`(예: 여는 틀에 짓는 노드 수 · 그림 수 상한).
5. **BUG-0098(하)** — 설정 열기 첫 틀(RD-LOW 기준선 140~148 ms · M4 마지막 2/8). 같은 방법. BUG-0089 설정 몫 고침(P7-O2)을 되돌리지 않는다.
6. **BUG-0090 시험 보강(R-β 4)** — `tests/integration/ui/test_p7_o1_puzzle_redraw.gd`의 움직임 줄이기 확인이 실제로 무엇을 지키게: `_process`를 강제로 돌려도 층 변환이 항등인지 + 고대비에서 층이 다시 그려지는지.
7. (선택) N-I1-01 입기 반짝 첫 그리기 — 4 · 5에서 같은 원인이 보일 때만.
8. **발자국 번호 대비(R-β 2 · UX-R11 4.5:1)** — Queen이 전하는 사용자 결정대로(`presentation/hud/overlay_marks.gd` · UI_UX_SPEC §6.3 · 시험). 결정이 "예외로 둠"이면 코드는 그대로 · UI_UX_SPEC에 예외 행.
9. **Core 0.3.4 PATCH**(마지막): `CHANGELOG.md [0.3.4]` · `core_info.gd` · `project.godot` · `tests/fixtures/saves/v1/new_default.json` · `test_core_info_asset_keys.gd`(P7-I2 방식 — `PHASE7_NOTES_I2.md`) · headless 전부 + 접근성 suite.

- **소유**: `presentation/app/scene_manager.gd` · `presentation/app/shader_keeper.gd` · `presentation/ui/overlays/loading_overlay.gd` · `presentation/menus/{settings,learning_guide,character_status}/**` · `presentation/hud/overlay_marks.gd` · `core/infrastructure/platform/godot_speech_adapter.gd` · `presentation/app/composition/**`(필요할 때만) · 위 시험 파일과 새 시험 · `docs/game-design/UI_UX_SPEC.md`(8번만) · BUG-0098~0101 · 판 올림 파일 · 메모 `PHASE7_NOTES_F.md`.

### 3.2 P7-P 측정 문서 · 판정기

R-α 검토 결과(이 브리프의 부록 A 요약 · 원문은 Queen이 지시문에 붙임)를 정리한다.
1. **RD-LOW 보고서**(`2026-12-20_RD-LOW-01_P7_r1.md`): §10.2 빠진 절(목표 표 · CPU/GPU 표 · 병목 목록(`pt06.json` "CPU 한계" — REQ-PERF-017) · 예산 대조) · PT-04 미달은 **1 % low**(fps_avg 개선을 나란히 두지 않음) · `unstable_worst` 표시 · 판정마다 "근사(D-148)" · PT-01 MET가 J2 입력 규칙(v0.6.4)에 기댐 · 5줄 · 35줄 취소된 약속 · PT-01 돌아오기 범위 701.1~711.3 · zip SHA-256 64자 전부. 보관본 폴더(`data/**`)의 매니페스트 파일은 **고치지 않는다** — 근사 표시가 데이터 쪽에 필요하면 매니페스트 밖 새 파일 하나(이름은 P가 정함)로.
2. **M2 보고서 · 메모**(`2026-12-21_M4-DEV_P7_m2.md` · `PHASE7_NOTES_M2.md`): M1(1 % low −10.7 %를 요약에) · M3(설정 164.8 → 93.0은 부하 기다림 실행 몫 — 깨끗한 실행 기준 약 −29 % 병기) · L-M("I1 효과" → `437af16` → `0efcd3e` 차이 · stage_exit 최대 +198 ms) · PERFORMANCE_PLAN 판 번호(v0.6.4) · "허브 +14 %(O3)" 근거 없음 표시.
3. **D-149 · D-154로 취소된 약속**: PERFORMANCE_PLAN(R-α가 짚은 227 · 297 · 661 · 736줄 근처) · TEST_PLAN(997 · 998 · 1007 · 1015줄 근처) · BUG-0094(14줄 — 저사양 soak 재확인 예정) · BUG-0089(0/80에 제외 실행 1/10 144.5 ms 단서). 각 자리에 "D-149/D-154로 하지 않음 — 영향"을 적는다(지우지 않음).
4. **판정기**(`tools/performance/judge_perf.py`): MC-2 실패 실행을 PT-04에서 무효로(§ 규칙 그대로 적용 — 새 규칙 아님) · PT-02 `overall` 칸 필수. 고친 뒤 **보관본 셋(M1 · M2 · RD-LOW)에 다시 돌려** 판정이 바뀌는지 표로 남긴다(M2 · RD-LOW는 0 차이여야 함 — R-α 확인).
5. **예산 확정 제안(PERFORMANCE_PLAN 5.8절 · REQ-PERF-015)**: 기준 기기 값은 **최적화 전 기준선 · 근사 기기**뿐이다. `budgets.json` `severity`를 **바꾸지 않고**, 행마다 ① 확정 가능 여부 ② 제안 값 · 근거 파일 ③ `fail`로 올리면 게이트에서 생기는 판정(달성 · 미달 · 판정 불가)을 메모 표로 낸다 → Queen 결정(필요하면 사용자).
6. **도구 결함 기록**: Windows 벤치 검사점(`bench_transition.gd` `tasklist`)이 보코 상태 구간을 흐림 — PERFORMANCE_PLAN 알려진 한계에 "v1.1 — 다음 저사양 측정 전에 고침"(코드는 안 고침, D-154).
- **소유**: `docs/release/perf/*.md`(보고서 · 지시서 — `data/**` 매니페스트 파일 빼고) · `docs/quality/PERFORMANCE_PLAN.md` · `docs/quality/TEST_PLAN.md` · `tools/performance/**` · `tests/performance/budgets.json`(읽기 — 바꾸지 않음) · `docs/phase-reports/PHASE7_NOTES_M2.md` · BUG-0089 · BUG-0094 · 메모 `PHASE7_NOTES_P.md`.

### 3.3 P7-T2 도구 · 시험 · 정본

1. **게이트 사전 검사**(Q-I2-3): `tools/development/run_windowed_gate.sh --preflight`가 주 모니터 해상도를 읽어 게이트 조건(단일 2560×1440)과 다르면 `WAITING reason=monitor` 꼴로 알린다(실패로 고치지 않음).
2. **UX-A03 창 크기**(`tests/ui/test_puzzle_layout_windowed.gd`): 줄인 창이 제품 최소 1280×720 아래로 계산되면 그 조합을 "건너뜀(창 조건)"으로 세고 이유를 결과에 남긴다 — 판정을 느슨하게 하지 않는다(덮개 · 잘림 검사는 그대로). 창 실행으로 확인(자물쇠).
3. **저장소 경로 길이**(D-145): CI 자기 검사에 "추적 파일 경로 최대 길이 ≤ 230자"(지금 255 — Windows 260 한도, 짧은 폴더에 받는 전제) — 넘는 파일이 있으면 이름 줄이기 제안만(보관본 폴더 이름 바꾸기는 매니페스트 · 보고서 인용이 걸리니 Queen 결정). 문턱 값은 T2가 근거와 함께 제안.
4. **README 대문자 잔재**: `export_presets.cfg` · `tools/development/check_export_uids.sh` 91 · 188줄 · ARCHITECTURE 3324줄 근처 — 모듈 README 파일 이름 규칙(실제 파일 이름)과 맞춘다. 내보내기 결과가 바뀌지 않는지 `check_export_uids.sh`로 확인.
5. **MODULE_SYSTEM 10.3절**(Q-S-12): "`v0.3.0` 태그" → `core-v0.3.0` 꼴 · Phase 7 줄에 0.3.3 · 0.3.4.
6. **ARCHITECTURE · ADR-0024**: SceneManager의 `keep_shaders_from(root)` · 화면의 `make_warmup()` 계약(3.1의 3번 그대로) 선언 — R1 API-USE 검사가 통과하게.
7. `tests/unit/presentation/characters/preview/rig_preview_capture.gd` 212~213줄 옛 색 → 지금 팔레트.
8. 남은 변경 요청: `PHASE7_NOTES_L.md` 변경 요청 4(macOS `rss.csv` footprint 열) · `PHASE7_NOTES_J2.md` O-4 — 이번에 할 수 있으면 하고, 아니면 메모에 "v1.1"로.
- **소유**: `tools/development/run_windowed_gate.sh` · `tools/development/check_export_uids.sh` · `tools/ci/**`(경로 길이 검사 — `check_required_tests.py` · `judge_ci.py`는 필요할 때만) · `tests/ui/test_puzzle_layout_windowed.gd` · `export_presets.cfg` · `docs/architecture/ARCHITECTURE.md` · `docs/adr/ADR-0024-scene-and-resource-lifecycle.md` · `docs/module-system/MODULE_SYSTEM.md` · `tests/unit/presentation/characters/preview/rig_preview_capture.gd` · `tests/performance/launcher/**`(8번만) · 메모 `PHASE7_NOTES_T2.md`.

### 3.4 P7-FP 발자국 사진(읽기 전용)

- 같은 스테이지 · 같은 카메라 · 같은 지나간 칸으로 세 안을 찍는다: ⓐ 지금(숫자 · 종이 테두리 모두 55 %) ⓑ 종이 테두리 100 % + 숫자 65 % ⓒ 종이 테두리 100 % + 숫자 70 % — 각 W1~W4 한 장씩 + 고대비 한 장. 안마다 계산 대비(숫자 대 테두리 · 숫자 대 타일 윗면 색)를 표로.
- 저장소를 고치지 않는다 — 값 바꾸기는 `build/scratch/fp/` 안의 캡처 스크립트에서 노드 속성을 덮어써서. 창 실행은 자물쇠.

## 4. 이번에 아무도 고치지 않는 것

- 벤치 Windows 검사점 코드(D-154 — 기록만) · 저사양 측정 · 바람방울 '낮음' 규칙(Q-PB-7 그대로) · OD-30 · BUG-0064 창 판정(게이트에서).

## 부록 A — R-α · R-β 요약(D-153)

- R-α H1(고쳐 반영됨 D-153) · M1 PT-04는 1 % low · M2 근사 표시 · J2 의존 · M3 부하 기다림 실행 · M4 취소된 약속 · M5 RD-LOW §10.2 절 · L(I1 탓 단정 · MC-2 PT-04 · 판 번호 · 범위 · zip SHA · O3 근거 · BUG-0089 단서).
- R-β 1 BUG-0100 · 2 발자국 대비 · 3 BUG-0101 · 4 BUG-0090 시험 · 5 미리 그리기 방어 · 6 UX-A03 창 조건(설명은 맞음 — 1600×1200 · 1280×1024 · 3840×1080 창 증거 없음 · 게이트 2560×1440에서).
