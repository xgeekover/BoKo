# Phase 2 작업 메모 — P2-C 성능 계측·정적 성능 검사·측정(벤치) 빌드

> 작업자 P2-C(worktree). 범위 = `PHASE2_PLAN.md` 표 P2-C 행 + Queen 지시문. 공통 규칙 = `PHASE1_WAVE1_BRIEF.md` §2~§5.
> 이 메모는 단계마다 바로 갱신한다(사용량 한도로 끊길 수 있다).

## 진행 표

| # | 단계 | 상태 | 근거(실제 실행) |
|---|---|---|---|
| 0 | 기준선 `git log -1` = c2c48e9 · `run_ci.sh` | 완료 | `CI_VERDICT RESULT: PASS failed_checks=0`, testcase 424, T1 = `SCENE_PERF_CHECK:n/a(due P2); ASSET_CHECK:n/a(due P2)` |
| 1 | 공식 템플릿 내려받기·체크섬 대조 | 완료 | `build_windows_bench.sh --step fetch/verify/install` — 아래 "템플릿" 절 |
| 2 | `scene_perf_check.gd` + 견본 + PB-T03 | 완료 | 견본 bad 33 위반 / ok 0, 실제 프로젝트 PASS files=158 |
| 3 | `asset_check.gd` + 견본 + PB-T02 | 완료 | 견본 bad 17 위반·경고 1 / ok 0·경고 1, 실제 프로젝트 PASS |
| 4 | PerfSource·GodotPerfSource·PerfSampler·FakePerfSource + PB-T08 | 진행 중 | |
| 5 | 성능 오버레이 PB-T09 | 진행 중 | |
| 6 | 품질 프리셋 PB-T06 · 그림자 정책 PB-T04 | 진행 중 | |
| 7 | BENCH-00·01·02 씬·실행기 | 대기 | |
| 8 | Windows 벤치 빌드 내보내기 | 대기 | |
| 9 | 사용자 안내·보고 양식(`docs/release/perf/`) | 대기 | |

## 템플릿 (D-050 — 빌드 도구만 네트워크, 게임은 오프라인 그대로)

- 출처: godotengine 공식 GitHub 릴리스 `4.7.2-stable` — `https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz`
- 크기 1,281,349,702 바이트(약 1.2 GB). 공식 체크섬 파일 = 같은 릴리스의 `SHA512-SUMS.txt`(공식은 **SHA-512만** 낸다 — SHA-256 파일 없음).
- SHA-512 공식 = 계산 = `ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079` → **일치**.
- SHA-256(기록용, 계산) = `f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011`. `SHA512-SUMS.txt` 자체의 SHA-256 = `b8bdff6704f833e7a021df16ec08e1478edd5a285c1f894929b91a7f74a5c7c0`.
- 격리: 내려받기 `build/godot_templates/4.7.2-stable/download/`, 꺼낸 파일(windows_release_x86_64.exe · windows_debug_x86_64.exe · version.txt 만)은 격리 HOME `build/godot_templates/home/`의 엔진 템플릿 자리. 사용자 전역 Godot 폴더는 읽지도 쓰지도 않는다(`tools/ci/g`는 전역 템플릿을 링크하므로 이 스크립트는 쓰지 않는다).

## 정본과 다르게 한 곳 (N-C 번호)

- (작성 중)

## 다른 작업자·Queen에게

- (작성 중)
