# Phase 8 단계 1 브리프 (Queen, 2026-12-22 — D-168)

정본: `PHASE8_PLAN.md`(Queen 결정 1~15 · 사용자 답) · BRIEF D-165~D-168 · TEST_PLAN 0.7.35(5.6 · 6.2 · 6.3 · 7.1 · 7.2절) · ADR-0027(개정 포함). 이 브리프와 정본이 다르면 정본을 따르고 메모에 적는다.

## 1. 작업자 · 순서

| 작업자 | 일 | 병합 차례 |
|---|---|---|
| **P8-X** | 릴리스 프리셋 셋 채우기 · 앱 아이콘 | 1 |
| **P8-P** | 포장 도구 · PCK 대조 · 스모크 | 2(X 병합 뒤 실제 프리셋으로 한 번 더) |
| **P8-T** | CI 시간 한도 · E 게이트 P8 · SD-T24 시험 | 3 |
| **P8-D** | 설치 가이드 · 릴리스 노트 틀 · 패키지 안내 글 · Windows 지시서 뼈대 | 4(언제든) |

네 작업자가 동시에 돈다. 서로 다른 파일만 고친다(3절). 병합은 Queen이 한다.

## 2. 공통 규칙

- `PHASE7_STEP1_BRIEF.md` 2절 그대로(P7 → P8로 읽는다): 자기 worktree에서만 · 기준 커밋 확인(이 브리프가 든 main 이후) · 임시 파일 `build/scratch/<글자>/` · 메모 `docs/phase-reports/PHASE8_NOTES_<글자>.md` · push 금지 · 새 `.gd`는 `.uid`와 함께 · 소유 밖 = "변경 요청" · 원문 16절(실행 안 한 시험을 통과라 쓰지 않음 · 스텁은 스텁이라 적음).
- **커밋**: `git -c user.name=xgeekover -c user.email=94261459+xgeekover@users.noreply.github.com commit -F <파일>`. 끝 두 줄은 작업 지시문에 적힌 것. 더한 줄에 로컬 절대 경로 · 컴퓨터 이름 · 개인 메일 0(커밋 전 검사 — 걸리면 커밋하지 않는다).
- **검사는 로그 파일 + `$?`로 본다**(`| tail`은 종료 코드를 가린다). 문서를 고치면 R1 · R2 종료 0(R2 `out/`은 되돌림) · 추출기 `total=665 r4=pass` · `check_required_tests.py --evidence --phase 7` = `COMPLETE` 유지.
- **CI 자물쇠**: `tools/ci/run_ci.sh`를 돌리기 전에 `mkdir "$(git rev-parse --git-common-dir)/boko_ci.lock"`이 성공해야 한다(실패면 기다렸다 다시 — 한 번에 하나만, 이 맥은 16 GB). 끝나면 `rmdir`. 끝낼 때 한 번 깨끗한 커밋 트리에서 **`--phase 7`**(P8-T만 `--phase 8`도). 정상 FAIL = PR1 `not_run` · R3 `not_executed=10 failed=0` · R5 BUG-0064 창 몫 셋뿐. 문서만 고친 작업자(P8-D)는 CI를 돌리지 않는다.
- **창 자물쇠**: 창이 뜨는 실행(릴리스 앱 창 스모크 포함)은 `boko_windowed.lock`을 잡고 화면 잠김 아님 · 사람 입력 없음 90 s를 확인한 뒤 짧게(20 s 안쪽). 사용자가 맥을 쓰는 중이면 기다린다 — 기다림은 실패가 아니다.
- **템플릿**: 공식 4.7.2 템플릿 묶음은 주 저장소 `build/godot_templates/4.7.2-stable/download/`에 이미 있고 SHA-512가 맞다. worktree에는 없으니 **읽기만** 하고(복사 또는 심볼릭 링크) 다시 내려받지 않는다. **네트워크 0.** 사용자 전역 Godot 폴더 · 실제 `BoKo` 저장 폴더는 읽지도 쓰지도 않는다 — 격리 HOME만.
- **Core 변경 0**: `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot` · `modules/`는 아무도 고치지 않는다. 필요하면 "변경 요청".
- 끝 보고 = 7항목 40줄 이하(한 일 · 커밋 · 검사 결과 줄 · 못 한 것 · 찾은 문제 · 변경 요청 · Queen 질문).

## 3. 작업자별 범위 · 소유

### 3.1 P8-X 프리셋 · 아이콘

- 소유: `export_presets.cfg` · 새 `tools/release/icon/**` · `.gitattributes`(아이콘 바이너리 줄만) · 메모 X.
- 할 일: ① 릴리스 프리셋 `windows` · `linux` · `macos`의 options를 채워 세 `--export-release` 종료 0 · 로그 `ERROR` 0(허용 목록 없이) ② macOS `app.boko.codingadventure` · universal · ad-hoc 서명 · 최소 OS 값 명시 ③ 저작권 글(ADR-0027 결정 7)을 Windows · macOS에 같은 글로 · 제품 이름 `BoKo – Coding Adventure` ④ 앱 아이콘: 저장소 안 보코 모습에서 만드는 도구 + `.ico`(16~256) · `.icns` · 원본 `.png`. 독자 그림이어야 하고 엔진 · 다른 게임 그림을 쓰지 않는다. 폴더에 `.gdignore`를 둬 가져오기 · 내보내기에 들어가지 않게 ⑤ 벤치 프리셋(`bench_*`)의 동작은 바꾸지 않는다(`git diff`로 확인) ⑥ 기존 프리셋 시험(PS-T 계열) 통과.
- 확인: 내보낸 PCK가 아이콘 전과 같은 바이트인지(다르면 왜인지) · `codesign -dv` · `plutil -p` 앱 정보 · Windows exe 판 정보에 아이콘 · 저작권이 들어갔는지. 아이콘 그림은 16 · 32 · 256 크기로 직접 보고 메모에 적는다.

### 3.2 P8-P 포장 · 대조 · 스모크

- 소유: 새 `tools/ci/package_release.sh` · 새 `tools/release/**`(`icon/` 빼고) · `tools/development/build_windows_bench.sh`(템플릿 함수를 나눠 쓰는 데 필요한 만큼만 — 벤치 결과 불변) · 새 `tests/fixtures/release/**` · 새 `tests/unit/tools/test_release_tools.gd` · 메모 P.
- 할 일: ① `package_release.sh` — TEST_PLAN 6.2절 181 행 ①~⑧ · ADR-0027 결정 1 · 3 · 6 · 8 그대로. 깨끗한 트리가 아니면 멈춤(시험용 `--allow-dirty`는 manifest에 `git_dirty: true`) ② `check_release_pck.py` — PCK 목록을 직접 읽어 모듈 · Core 데이터 바이트 대조 · 금지 파일(시험 · 도구 · 애드온) 0 · 세 OS 같은 PCK, 깨진 견본(1바이트 다름 · 금지 파일 섞임 · 잘린 PCK)이 FAIL ③ `THIRD_PARTY.txt` + `licenses/` 만들기 ④ 결정적 묶기 + 두 번 묶어 같은지 스스로 확인 ⑤ `smoke_release.sh`(macOS · Linux 공용) + `.ps1` 초안(돌려 보지 못함이라고 적음) ⑥ manifest · SHA256SUMS · PCK 대조 JSON · 스모크 기록의 꼴은 TEST_PLAN 5.6절 표 그대로.
- **`.dmg` 결정성**: `hdiutil`이 만드는 파일은 시각 · 식별자 때문에 다시 만들면 해시가 다를 수 있다. 먼저 잰다. 같게 만들 수 없으면 억지로 맞추지 말고 "안의 파일 목록 · 바이트가 같음"으로 재는 방법을 만들고, 181 행 문구를 어떻게 고칠지 Queen에게 제안한다.
- 패키지 안내 글(`README_ko.txt` · `README_en.txt`)의 글은 P8-D가 쓴다(`docs/release/package/`). 병합 전에는 자리 글로 시험한다.
- X 병합 전에는 자기 스크래치에 프리셋 사본을 두고 시험한다. `export_presets.cfg`는 고치지 않는다.

### 3.3 P8-T CI · E 게이트 · SD-T24

- 소유: `tools/ci/ci_pipeline.py` · `tools/ci/check_required_tests.py` · `tools/ci/judge_ci.py` · `tools/ci/plug_rehearsal.py` · `tools/ci/run_tests.sh` · `tools/development/run_windowed_gate.sh`(한도 문구만) · 한도 줄만: `tests/ui/test_puzzle_layout_windowed.gd` · `tests/scenario/test_w2_w4_playthrough.gd` · `tests/integration/save/test_kill_mid_session.gd` · 새 `tests/integration/save/test_platform_rename_semantics.gd` · 새 `tests/unit/tools/test_ci_tools_p8.gd` · `tests/unit/tools/test_judge_perf.gd`(SCN06 규칙이 바뀌어 필요할 때만) · 메모 T.
- 할 일: `PHASE8_NOTES_S.md` 6절의 P8-T 줄 ①~⑧ 그대로. TEST_PLAN은 고치지 않는다 — 4.1절 단계 표에 넣을 값과 5.6절 견본 이름을 메모에 적으면 Queen이 병합 커밋에서 고친다.
- `--phase 8` CI에서 R1 `missing=0`이 되는지 확인한다. E 게이트 `--phase 8`은 지금 `INCOMPLETE`가 정상이다 — 어떤 항목이 왜 없는지 목록을 적는다.
- 판별력: 새 검사마다 일부러 틀린 견본이 `INCOMPLETE`가 되는지 본다(다른 커밋 · 해시 1자 다름 · 판정 불가를 쓸 수 없는 항목에 판정 불가 기록).

### 3.4 P8-D 릴리스 문서

- 소유: `docs/release/` 아래 새 파일 `INSTALL_ko.md` · `INSTALL_en.md` · 판 폴더 `0.3.4/`의 `RELEASE_NOTES.md` · `package/README_ko.txt` · `package/README_en.txt` · Windows 세션 지시서 `P8_WINDOWS_SESSION_GUIDE.md` · 기록 양식 · 메모 D. README · CHANGELOG는 "변경 요청"으로.
- 할 일: ① 설치 가이드 ko/en(ADR-0027 결정 5의 일곱 가지 — 보호자가 읽는 해요체, 짧은 문장) — macOS 절은 실제 순서, 그림 자리는 "그림 자리(단계 3에서 찍음)"로 비움. Windows 절 "아직 확인하지 못함" · Linux 절 "아직 확인하지 못함(연기)"을 숨기지 않는다. 지금 macOS에서 서명 안 된 앱을 여는 실제 순서(시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기)를 확인해 쓰고, 확인 못 한 것은 "확인 못 함"으로 ② 릴리스 노트: 판 · 포함 기능 · **알려진 문제**(P2~P7 보고서의 이름 지정 승인 전부 + D-163 ③ + v1.1 미룸 — 보호자가 알아듣는 말 + 원 ID) · 원문 §17 12조건 판정 · 시험 결과 링크. 게이트 뒤에 채울 칸(run_id · SHA-256)은 비워 표시 ③ 패키지 안내 글 ko/en ④ Windows 지시서 뼈대(`RD_SESSION_GUIDE.md` 꼴 — 비어 있는 값은 비었다고 적음).
- 원문 §17 판정은 근거가 있는 것만 "충족"으로 쓴다. 판정 불가 · 미달을 충족으로 바꿔 쓰지 않는다(ADR-0023).

## 4. 이번에 아무도 고치지 않는 것

BRIEF · `PHASE8_PLAN.md` · 결함 `INDEX.md` · TEST_PLAN · ADR · MODULE_SYSTEM · PERFORMANCE_PLAN · README · CHANGELOG(모두 Queen) · Core 경계 · `modules/`.
