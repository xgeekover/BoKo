#!/bin/bash
# BoKo 배포 패키지 만들기 진입점(ADR-0027 결정 6 · TEST_PLAN 6.2절 REQ-PROC-181) — 맥에서만 돈다. CI 단계가 아니다(run_ci.sh가 부르지 않는다).
#   tools/ci/package_release.sh                                   # 깨끗한 커밋 트리에서 세 OS 패키지 → build/release/<core_version>/
#   tools/ci/package_release.sh --verify build/release/<판>          # 이미 만든 묶음을 다시 검사
#   tools/ci/package_release.sh --install-records build/release/<판> # 커밋할 기록만 docs/release/<판>/ · docs/phase-reports/evidence/P8/로
# 릴리스 차례(TEST_PLAN 181 ⑧): 게이트 커밋 → 창 게이트 --phase 8 → 같은 커밋에서 이 도구 → tools/release/smoke_release.sh → tools/release/sign_update.py(새 버전 목록 — ADR-0033) → E 게이트.
# 전제: 공식 템플릿(build/godot_templates/4.7.2-stable/download — 작업 트리에 없으면 주 저장소 것을 읽기만). 네트워크를 쓰지 않는다.
# 시험용 선택지(--allow-dirty · --overlay · --placeholder-readme)와 종료 코드는 tools/release/package_release.py 머리글.
# 마지막 줄: PACKAGE_RELEASE RESULT: PASS|TEST_ONLY|FAIL …
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
exec python3 -I "$HERE/../release/package_release.py" "$@"
