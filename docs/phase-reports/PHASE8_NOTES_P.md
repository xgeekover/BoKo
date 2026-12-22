# Phase 8 메모 — P8-P 단계 1 (릴리스 포장 · 출시 PCK 대조 · 고지 글 · 릴리스 스모크) (작업자 메모, 정본 아님)

> 지시: Queen → P8-P(2026-12-22) + 작업 중 받은 지시 셋(① 앱 이름 `BoKo.app` · 볼륨 이름 `BoKo` · 반복 확인의 종류를 manifest에 · `.txt` 허용 자리 ② 판을 도구에 박지 않음 · **브랜치 전체 CI는 돌리지 않음** ③ main 병합 뒤 실제 프리셋으로 마지막 실행).
> 정본: `PHASE8_STEP1_BRIEF.md` 2 · 3.2절 · TEST_PLAN 6.2절 REQ-PROC-181 · 182 · 5.6절 Phase 8 표 · ADR-0027 결정 1 · 3 · 6 · 7 · 8.

## 1. 진행

| 단계 | 상태 |
|---|---|
| 도구 · 견본 시험 작성 | 완료 |
| 실측(결정성 · dmg · 스모크 · 깨뜨린 견본 실물) | 완료 — 3 · 4절 |
| main 병합(P8-X · G · H · T) | 완료 |
| 병합 뒤 단위 시험 · 포장 · 스모크 | **아직 안 돌림** |
| 브랜치 전체 CI | **돌리지 않음**(Queen 지시 — X · P · T 병합 뒤 main에서 한 번) |

## 2. 만든 것

| 파일 | 하는 일 · 끝 줄 |
|---|---|
| `tools/ci/package_release.sh` → `tools/release/package_release.py` | 커밋 하나 → 세 OS 패키지. `PACKAGE_RELEASE RESULT: PASS\|TEST_ONLY\|FAIL …`(종료 0 · 3 · 1, 더러운 트리 4) · `--verify` → `PACKAGE_VERIFY RESULT: …` · `--install-records` → `PACKAGE_RECORDS RESULT: …` |
| `tools/release/check_release_pck.py` | 출시 PCK를 엔진 없이 읽어 커밋 블롭과 대조. `RELEASE_PCK_CHECK RESULT: PASS\|FAIL commit= compared= mismatch= forbidden= same_across_os= reasons=` |
| `tools/release/engine_notices.gd` · `make_notices.py` | 엔진 정보 함수 → `THIRD_PARTY.txt` + `licenses/`. `RELEASE_NOTICES RESULT: …` |
| `tools/release/smoke_release.sh` · `smoke_probe.gd` · `judge_smoke.py` | 패키지에서 꺼낸 사본을 켜 보고 로그 판정 → `SMOKE_<os>_<날짜>.md`. `RELEASE_SMOKE RESULT: PASS\|TEST_ONLY\|FAIL …` |
| `tools/release/smoke_release.ps1` | Windows **초안 — 한 번도 돌려 보지 않음**(이 맥에는 PowerShell도 없어 문법 확인도 못 함). 파일 머리 · 결과 줄(`draft=never_verified`)에 적음 |
| `tools/release/godot_templates.sh` | 템플릿 대조 · 설치 함수(벤치 도구와 나눠 씀). `GODOT_TEMPLATES RESULT: …` |
| `tests/unit/tools/test_release_tools.gd` + `tests/fixtures/release/release_checks.py` | 깨뜨린 견본 시험(계획 ID 없음) |

