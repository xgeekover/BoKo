# Phase 2 수정 라운드 지시 (Queen → FX2-1 · FX2-2, 2026-12-05)

> 입력: 반박 검토 `docs/phase-reports/review/P2_REVIEW_A.md`(A-01~A-06, 전부 재현) · `P2_REVIEW_B.md`(B-01~B-10) · Queen 스크린샷 확인과 결정(`PHASE2_PLAN.md` "단계 1 진행 기록" — V-1·V-2·N-D16·N-D13). 공통 규칙: `PHASE1_WAVE1_BRIEF.md` §2~§5, 그리고 Phase 1 수정 라운드 규칙 `PHASE1_FIX_ROUND_BRIEF.md` §1(**실패 먼저** 회귀 테스트 → 고침 → 통과, 판별력 지적은 검토자의 변이를 다시 넣어 이번엔 실패하는지 확인, **정본 문서는 고치지 않고** 메모에 "정본 변경 요청", 자기 suite는 예상 밖 ERROR에 실패).

## 1. 사전 승인된 결정 (Queen D-051)

| # | 결정 | 이유 |
|---|---|---|
| E-1 (A-01) | 카메라는 **어떤 경우에도 충돌 지형 안에 들어가지 않는다**. 가림이 `MIN_DISTANCE`보다 가까우면 최소 거리를 지키느라 벽 안에 두지 말고, 캐릭터 쪽으로 더 당기거나(머리 근처 하한) 가리는 물체를 반투명 처리 — UI_UX_SPEC·MAN-P2-03 "벽에 가릴 때 처리(투명화·당김)" 범위 안에서 고른다 | 사용자 수동 점검 MAN-P2-03 #4 그대로의 상황에서 벽 속 카메라 |
| E-2 (A-05) | 섬 밖 낙하 = GAME_DESIGN §4.1.2 "구름 퐁"대로(구름 받침 연출 + 리그 `fail {kind: fall}` 또는 문서가 정한 상태) — 지금의 1 s 뒤 순간 이동만으로 두지 않는다 | 정본 연출 누락 |
| E-3 (A-06) | 경사 한계 46°(정본 수치)가 실제로 동작해야 한다 — 그보다 가파른 경사는 오르지 못하고 미끄러지며, 끼임 감시가 그 상황을 끼임으로 오판하지 않는다 | 계약 수치 무력화 |
| E-4 (V-1) | medium·high 품질도 low와 **같은 색감**이어야 한다(하얗게 바램·풀 주변 번짐 없음), 그림자 가장자리 계단(앨리어싱)·acne를 bias·필터로 줄인다. Compatibility 렌더러에서 맞춘다(ADR-0010 결정 2) | 일반 PC 기본 품질의 화면 결함 |
| E-5 (V-2) | 울타리 너머 흰 띠를 없앤다(원인 확인 — 의도 아닌 면·안개·하늘 지평선 등) | 화면 결함 |
| E-6 (B-04 등) | 디버그 성능 오버레이·디버그 키 반응이 **배포(release)·test 프로필에서 절대 붙지 않음**을 App 조립 경로로 시험한다(정적 함수만이 아니라) | 판별력 없음 재현 |
| E-7 (B-10) | 측정 실행기는 조용한 조건(MC-1 다른 Godot 프로세스 없음·MC-2 부하)이 안 맞으면 **기다리거나 그 실행을 "조건 불충족"으로 표시**(그냥 기록만 하고 유효 측정처럼 쓰지 않는다) | 다시 측정·Windows 무인 실행이 같은 구멍 |

## 2. 작업 나누기 (같은 파일을 두 작업자가 고치지 않는다)

| 작업자 | 맡는 것 | 소유 파일 |
|---|---|---|
| **FX2-1 탐험·카메라·화면** | A-01~A-06 · V-1 · V-2 · N-D16(허브 렌더 끊김 75~146 ms — 원인 조사, 셰이더 첫 컴파일이면 미리 데우기; 못 고치면 원인·재현을 메모에 남기고 P7로) · 자기 suite의 예상 밖 ERROR | `presentation/explore/**`(시험 허브 포함), `presentation/camera/**`, `presentation/characters/**`(계약 파일 제외), `presentation/procedural/**`(A-04 충돌 모양), `presentation/app/perf/quality_presets.gd`(V-1 — 품질 값), 조명·환경 관련 허브 코드, `tests/unit/presentation/{explore,camera,characters,procedural}/**`, `tests/ui/`의 탐험 파일, `tests/integration/explore/**`, `docs/phase-reports/PHASE2_NOTES_FX1.md` |
| **FX2-2 성능 도구·측정 정직성·테스트 공백** | B-01~B-10 · N-D13(런처 Godot 프로세스 수) · E-6 · E-7 · 자기 suite의 예상 밖 ERROR | `tools/development/{summarize_bench.py,build_windows_bench.sh,scene_perf_check.gd,asset_check.gd}`, `tests/performance/**`(런처·벤치 실행기·`budgets.json` 제외 — 값은 FX2-1이 안 건드림), `presentation/app/perf/`의 **quality_presets.gd 밖** 파일, `presentation/app/debug/perf_overlay.gd`, App 조립 경로의 오버레이 부착 부분(`presentation/app/app.gd`·composition — 오버레이·프로필 관련 줄만), `tests/unit/presentation/perf/**`, `tests/unit/tools/`의 성능 도구 파일, `tests/fixtures/{scene_perf_check,asset_check}/**`, `docs/release/perf/{MEASUREMENT_FORM.md,WINDOWS_BENCH_HOWTO.md}`, `docs/phase-reports/PHASE2_NOTES_FX2.md` |

- B-05(PB-T06 그림자 맵 크기)는 **테스트만**으로 판별력을 고친다 — `quality_presets.gd` 코드 변경이 필요하면 FX2-1에게 맡기지 말고 메모에 적는다(Queen이 병합 뒤 처리).
- 측정 보고서 `docs/release/perf/P2_M4_2026-11-30.md`는 **고치지 않는다**: 수정 라운드 뒤 조용한 시간의 **다시 측정**(Queen 배정, 다른 작업자 없을 때)이 새 보고서를 쓰며, 그때 B-01·B-02·B-09의 서술 기준(편차·반복 수 공개, GPU 대체 지표가 사실상 미측정이면 그렇게, 미측정 행 표시)을 따른다 — FX2-2는 그 기준을 `MEASUREMENT_FORM.md`와 `summarize_bench.py`에 반영해 다음 보고서가 자동으로 맞게 만든다.
- 끝 조건: `tools/ci/run_ci.sh` PASS, **커밋한 깨끗한 트리에서** `tools/ci/run_ci.sh --phase 2 --windowed` → `CI_VERDICT RESULT: PASS`, `python3 -I tools/ci/judge_ci.py --selftest` PASS. FX2-1은 실제 창 스크린샷(허브 low·medium·high, 1280×720·가능한 최대 창, 벽 가까이 카메라 장면, 낙하 "구름 퐁")을 `build/evidence/P2/fix/`에 — Queen이 직접 본다.
- 보고: `PHASE1_WAVE1_BRIEF.md` §5 형식 + 지적별 표(지적 · 회귀 테스트 파일:함수 · 고치기 전 실패 출력 · 고친 뒤 통과 · 고친 파일) + "정본 변경 요청" + 마지막 커밋·브랜치.
