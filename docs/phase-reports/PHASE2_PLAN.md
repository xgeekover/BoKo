# Phase 2 — 3D Character Adventure 착수 계획 (Queen, 2026-11-30)

- **원문 §13 Phase 2 목표**: 플레이어 캐릭터 · 3D 이동 · 카메라 · 충돌 및 물리 · 상호작용 · 애니메이션 · 기본 게임 환경. **게이트**: 캐릭터 이동 정상 · 충돌 및 물리 정상 · 카메라 정상 · 성능 측정 완료.
- **게이트 판정(TEST_PLAN §6.2)**: REQ-PROC-121(MAN-P2-01 작성자 시연 기록 + SCN-01 창 모드) · 122(**MAN-P2-02 사용자** + SCN-02 창 모드) · 123(**MAN-P2-03 사용자**; UX-A10은 P3 퍼즐 카메라 — P2 해당 없음) · 124(성능 측정 기록 PERFORMANCE_PLAN §10.2 형식 — **보고형: 측정 완료가 기준, 달성 여부 아님**, M4 측정 + 기준 기기 측정 여부 명시) · REQ-PERF-009(PB-T08·T09 + 측정 보고의 CPU/GPU 값, GPU 타이머 미지원이면 실측 사실 + 대체 지표).
- **필수 계획 ID(`--phase 2`, Phase 1 118개에 더해)**: PB-T01 · PB-T02 · PB-T03 · PB-T04 · PB-T06 · PB-T08 · PB-T09 · SCN-01(창) · SCN-02(창). **C4 도구 `scene_perf_check`·`asset_check`의 도입 Phase = P2**(D-041) — 없으면 FAIL.
- **계약**: ARCHITECTURE §9(CharacterRig — 단계 0에 계약 파일 `presentation/characters/character_rig.gd` 작성 완료) · §13 P2 행 · §7.1(process_mode) · ADR-0010(절차 로우폴리·리그·MultiMesh) · ADR-0026(입력 액션·컨텍스트) · PERFORMANCE_PLAN §5(예산)·§6(품질 프리셋)·§7(BENCH)·§10.2(보고 형식) · GAME_DESIGN 캐릭터·허브 절 · UI_UX_SPEC 탐험 화면·카메라. 구현 중 계약을 바꿔야 하면 멈추고 메모에 "계약 변경 요청".

## 사용자 결정 (2026-11-30, D-050)

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| MAN-P2-02·03(작성자 아닌 사람 수동 점검) | **사용자가 게이트 때 이 Mac에서 직접**(약 15분) | 단계 2에서 실행 방법 1줄 + 점검표(TEST_PLAN §7 양식)를 준비 |
| 기본 효과음 | **CC0 효과음 팩 사용**(ADR-0010 결정 7의 미결정 해소) | **공식 출처**에서만, 팩 안 라이선스 파일로 CC0 확인, `assets/THIRD_PARTY.md`에 출처·SHA-256·라이선스, 필요한 소리만(발소리·점프·착지·상호작용·버튼·성공·실패) |
| 기준 저사양 PC | **Windows** | 단계 2에서 Windows x86_64 측정용(벤치) 빌드 + 사용자 실행 안내. 공식 Godot 4.7.2 내보내기 템플릿 내려받기(약 1 GB, 빌드 도구 — 게임은 오프라인 그대로) |

## 작업 분해 (같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙은 `PHASE1_WAVE1_BRIEF.md` §2~§5 그대로)

| 단계 | 작업자 | 범위 | 작업 공간 |
|---|---|---|---|
| 0 | Queen | CharacterRig 계약 파일, TEST_PLAN SCN-03~06 Phase 표기·SCN-01·02 창 모드 표기 | 완료 |
| 1 | **P2-A 캐릭터·절차 자산·효과음** | `presentation/characters/**`(계약 파일 제외 — `ProceduralBokoRig`·`ProceduralNpcRig`·`RigFactory`), `presentation/procedural/**`(팔레트·보코·NPC·소품·섬 지형 생성기, MultiMesh 소품), `core/data/assets/asset_keys.json`(`core.mesh.*`·`core.rig.*`·`core.visual.*`·`core.sfx.*`), `assets/audio/**`(CC0), `assets/THIRD_PARTY.md`, `tests/performance/budgets.json` + PB-T01, `tests/unit/presentation/{characters,procedural}/**`, 리그 교체 시험(가짜 리그로 바꿔도 소비 코드 무변경) | worktree |
| 1 | **P2-B 탐험·카메라·입력** | `presentation/explore/**`(`PlayerController` CharacterBody3D — 걷기·달리기·회전·점프·상호작용·낙하 복귀, `InteractionArea`, `NpcView`, `WorldHubController`, **시험용 허브 씬** — 벽·울타리·경사·계단·좁은 틈·섬 가장자리, 프리미티브 충돌 지형), `presentation/camera/**`(따라가기·가림 처리·한계), `presentation/input/**`(ADR-0026 컨텍스트), `tests/support/fake_rig.gd`(CharacterRig 대역 — 리그는 주입받는다), SCN-01·SCN-02(`tests/ui/`), 단위 테스트 | worktree |
| 1 | **P2-C 성능·도구·측정 빌드** | `presentation/app/debug/`의 **새 파일만**(성능 오버레이 PB-T09), `PerfSampler`+`FakePerfSource`(PB-T08), 품질 프리셋 적용(PB-T06)·그림자 정책(PB-T04), `tools/development/scene_perf_check.gd`·`asset_check.gd`(C4 표식 줄, PB-T02·T03 + 견본), BENCH-01·02 씬·실행기(PERFORMANCE_PLAN §7), `export_presets.cfg` 벤치 프리셋 점검, Windows 측정 빌드 스크립트(템플릿 내려받기·검증), `docs/release/perf/` 보고 양식 | worktree |
| 2 | **P2-D 조립·시연·측정** | 허브에 보코 리그·NPC·소품·카메라·오버레이·효과음 연결(RigFactory → PlayerController), 디버그 메뉴에서 허브 열기, MAN-P2-01 시연 기록(연속 스크린샷/GIF), **첫 성능 측정(M4)** → `docs/release/perf/`, Windows 측정 빌드 + 사용자 안내, 사용자 수동 점검 MAN-P2-02·03 점검표·실행 방법 | 메인(단계 1 병합 뒤) |
| 3 | 반박 검토 2명 | 정확성·계약(리그·이동·카메라·입력) / 성능 도구·판정기·테스트 공백 | 읽기 전용 |
| 4 | 수정 라운드 + 정본 반영 | 검토 지적 + 메모의 정본 변경 요청 | worktree |
| 5 | Queen + 사용자 | 커밋된 깨끗한 트리에서 `run_ci.sh --phase 2 --windowed` → 증거 저장 → **사용자 MAN-P2-02·03** → PHASE2_REPORT → 승인 대기 | — |

## 위험

- **보코 디자인**: 독자 IP(원문 §1.1·§17) — 참고 이미지(`docs/reference/moodboard/`, 배포 안 함)는 분위기만, 기존 게임·서비스 캐릭터를 닮게 만들지 않는다. 절차 생성 로우폴리라 표현 한계가 있다(최종 마스코트는 리그 교체로 바꿀 수 있게 — ADR-0010).
- **물리 끼임·낙하**: CharacterBody3D 경사·계단 처리, 섬 가장자리 복귀 — SCN-02와 사용자 10분 점검이 잡는다.
- **GPU 타이머**: M4 Compatibility에서 0(Phase 0 실측) → 대체 지표(해상도 스윕·OS GPU 사용률)와 "미지원" 실측 기록, Windows 기준 기기에서 다시.
- **Windows 측정**: 템플릿 1 GB 내려받기, 기준 기기 실행은 사용자 일정 — 기준 기기 측정이 없으면 보고서에 명시(게이트는 "측정 완료" 보고형).

## 단계 1 진행 기록 (Queen)

- **P2-A 병합(a64c988)**: Queen이 보코 정면·상태 8종 스크린샷을 직접 확인(둥근 독자 로우폴리, 599 삼각형). `character_rig.gd.uid`를 메인에 커밋(3168586 — 작업자마다 다른 uid가 생겨 G1 실패를 부르던 것). 요청: PS-T11(`tests/performance` suite) → P2-C 벤치 suite로 해소 · PS-T08 `assets/audio/**` 확장·GAME_DESIGN 효과음 목록·W1 NPC 실루엣·turn/jump 계약 해석 → 정본 반영 단계 · NPC 실루엣은 P4 콘텐츠.
- **P2-C 병합(84be58b)**: 메인 CI PASS 467 testcase, T1 `SCENE_PERF_CHECK:PASS; ASSET_CHECK:PASS`, 판정기 자기 검증 37 PASS. Windows 벤치 빌드 내보내기 성공(공식 템플릿 SHA-512 일치), **Windows 실제 실행은 사용자 기기 대기**. 결정: Q-C1 벤치 빌드 오버레이 허용·측정 중엔 끔(ADR-0026 정정과 일치) · Q-C2 시작 씬은 `override.cfg` 유지(릴리스 템플릿이 명령줄 씬 경로를 거부하는 실측 — `project.godot` 기능 태그 방식은 P8에 재검토) · Q-C3 SVG 배율 규칙·Q-C4 런처 위치·결과 형식 칸 → 정본 반영 단계에서 PERFORMANCE_PLAN과 맞춤 · 릴리스 프리셋 options는 P8 · `App._make_config` bench 프로필은 P2-D.
- **P2-B 병합(0452f2f)**: 병합 직후 P2-A의 경계 시험(ADR-0010 — 리그 소비 코드는 구체 리그 이름을 모른다)이 `npc_view.gd` 주석의 구체 클래스 이름을 잡음 → 주석 수정(e994167). **메인 `run_ci.sh --phase 2 --windowed` PASS**(run 20261129T230329Z-e994167-afch, 518 + W1 6, required 127 missing 0, G1 깨끗). 결정: Q-B1 셸 InputManager를 허브에 넘기기·Q-B2 충돌 층 이름 → P2-D · Q-B3 한 번 재생 상태 뒤 리그 처리·Q-B5 상호작용 거리(게임 규칙 = GAME_DESIGN 1.6 m, WF-04 값은 정본 반영 단계에서 맞춤) → 정본 반영 · Q-B4 uid 커밋 완료(3168586) · Q-B6 FakeRig 이름 충돌 없음.
- **P2-D 병합(341af5d)**: 조립 허브·시연·첫 M4 측정·Windows 벤치 빌드(`BoKo_bench_windows_1a44d25.zip`)·사용자 점검표. Queen 스크린샷 직접 확인 — **medium·high 품질에서 화면이 하얗게 바램(N-D10, 풀 밝은 민트·계단 흰색·그림자 계단 현상·풀 주변 번짐)**, **모든 품질에서 울타리 너머 흰 띠**(의도 아닌 면 또는 과노출로 보임) → 수정 라운드. 결정: Q-D1 바램 = 수정 라운드 필수 · Q-D2 이 Mac 화면 제약(1920×1080 요청 → 1900×920) 기록으로 수용 · Q-D3 low 배율 0.75는 Windows 측정 뒤 · Q-D4 허브 끊김 75~146 ms = 수정 라운드에서 원인 조사(셰이더 첫 컴파일 의심 — 못 고치면 P7) · Q-D5 **부하 통제 실패 측정은 수정 라운드 뒤 다른 작업자가 없는 조용한 시간에 다시** · Q-D6 런처 프로세스 수 오류 = 수정 라운드 · Q-D7 앱 전체 절차 메시 캐시 = P7.
- **수정 라운드 FX2-2 병합(dfacf12)**: 메인 CI PASS 543. 검토자 변이 M1·M2·M3 이번엔 모두 실패. 결정: Q-FX2-1 그림자 맵 크기 주입 지점은 불필요(PB-T06이 표 값·적용 호출을 소스로 대조 — 판별력 확보) · Q-FX2-2 모듈 안 바이너리 씬 = 지금은 위반 유지(모듈 0개라 영향 없음), **P4 모듈 보안 규칙과 함께 builtin 경고/외부 거부로 재결정** · Q-FX2-3 C6 기본 묶음에 `tests/performance` 추가 = 수용(정본 반영 단계에서 Queen이 CI에 연결, PS-T11과도 맞음) · **Windows 측정 zip은 수정 라운드 병합 뒤 다시 만든다**(옛 zip에는 옛 런처·실행기).
- **수정 라운드 FX2-1 병합(9b1db9a)**: Queen 스크린샷 직접 확인 — medium 색감이 low와 같아짐(원인: Compatibility가 조명 패스를 sRGB로 바꾼 뒤 더함 — 실측 색 값으로 확인), 울타리 너머 흰 띠 없음, 집 뒤 카메라는 벽 위에서 내려다봄(벽 속 아님), 구름 퐁 보임. 메인 CI PASS 569. 결정: FX2-1 요청 1 A-02 동작 변경(자동 정렬 ±60°·누른 동안 이동 방향 유지) 수용 → 정본 반영 · 요청 2 `core.sfx.fall`·`cloud_puff` 효과음 = **P6(사운드)로**(지금은 착지 소리 재사용) · 요청 3 medium 그림자 필터 비용 = 다시 측정에서 확인.
- **Q-FX2-3 반영(Queen)**: C6·V6 정적 계수에 `tests/performance` 추가(`run_tests.sh`·`ci_pipeline.py`·`judge_ci.py`), 판정기 자기 검증 37 PASS, 572 testcase. **C6 소요가 132 s → 약 250 s**(FX2-1의 허브 물리 시험) — 타임아웃 900 s 안, TEST_PLAN "실측 × 5" 규칙에 따라 정본 반영 단계에서 타임아웃 값 재검토.
- **정본 동기화 P2-H 병합(796bc69)**: 122행(가 95·나 5건·다 21), 설계 정본 지적 0. 결정: Q-1 메시 상한 두 벌(`budgets.json` ↔ `asset_check.gd`) = 두 표 일치 시험 하나 추가 → **P3 착수 때** · Q-2 PS-T08을 `assets/**` 전체로 넓힘 → **P3 착수 때** · Q-3 C6 타임아웃 900 → **1500 s**(TEST_PLAN v0.7.4·`ci_pipeline.py`·`run_tests.sh` 같은 커밋 — 실측 × 5 규칙) · Q-4 증거 파일 이름 `MAN-P2-01_2026-11-30.md`로(정본 이름 규칙) · Q-5 R1이 기록 파일(작업 메모·증거·날짜 붙은 측정 보고서)을 블록 ID 오타·절 참조 검사에서 건너뜀 → R1 ALL PASS. 코드 주석 `quality_presets.gd:34-37`의 medium 그림자 bias 값이 상수와 다름(정본은 상수 기준) → P3 착수 때 주석 정정.
- **사용자 결정 D-052(2026-12-05)**: "PC를 직접 조작할 수 없으니 직접(자동으로) 점검하고, 사람이 꼭 해야 하는 것은 목록에 남겨 나중에 알려 달라" → 단계 5의 사용자 MAN-P2-02·03을 **자동 대리 점검 P2-AUTO**(`PHASE2_AUTO_CHECK_BRIEF.md` — 창 모드·실제 입력 경로·실제 물리, 무작위 봇 ≥ 3 씨앗 × 10분, 검출기 고장 시험 필수, 소리 녹음 분석)로 대신 확인하고, 사람만 판단할 수 있는 항목은 "사람 확인 대기"로 PHASE2_REPORT에 적는다(자동은 "작성자 아닌 사람" 조건을 채우지 않음 — 그 부분은 판정 보류로 보고, 다음 Phase로 가려면 사용자가 이름으로 승인하거나 나중에 직접 점검). P2-AUTO는 다시 측정이 끝날 때까지 Godot을 띄우지 않는다(`build/.queen/quiet_ok` 신호).
- **다시 측정 P2-M 병합(ca14033)**: `docs/release/perf/P2_M4_2026-12-05.md` — 146회 완료·MC-1 146/146 통과·**MC-2 0/146(부하 통제 실패, 실행 직전 load 최소 1.06·중앙 1.92·최대 35.84 — 부하는 BoKo 밖: 다른 세션·Spotlight)**·중단 1(조건 대기 중, Godot 띄우기 전)·실패 0. Queen 대조: summary.json의 실행 수·MC 수·허브 여유 측정 값(1920 low 882.8 · 1280 low 1189.8 · 1280 medium 408.3)이 보고서와 같음, 개인 경로·호스트 이름 0. Windows 측정 zip `BoKo_bench_windows_56f8472.zip`(SHA-256 HOWTO에 기록). 결정: N-M-01 MC-2 대기 60 s 수용(실행별 기록 있음) · **Q-M1 macOS MC-2를 Windows처럼 CPU 사용률 기준으로 바꾸는 안 = P3 착수 정본 묶음에서 PERFORMANCE_PLAN 개정**(macOS load는 CPU가 놀 때도 1을 넘음) · Q-M2 그림자 필터만의 A/B = P7 · N-M-02·03 도구 작은 문제 = P3 착수 묶음 · **새 발견: M4에서 렌더 배율 0.75·0.5가 1.0보다 느림**(여유 측정 1920 low 1.10 ms → 0.75에서 2.71 ms — Compatibility 배율 경로의 중간 버퍼·확대 비용으로 추정, 판정 무효 조건) → Q-D3(low 배율 0.75)은 Windows 기준 기기 측정에서 같은 비교를 보고 결정. P2 게이트 REQ-PROC-124는 보고형(측정 완료 기준) — 이 기록과 Windows 측정 안내로 충족, 기준 기기 수치는 사용자 측정 뒤.
- **자동 대리 점검 P2-AUTO 병합(e830dc6)**: 창 모드·실제 입력 경로·실제 물리, 대본 20.85분 + 무작위 봇 씨앗 11·22·33 × 10분(fixed-fps 60 — 물리 틱·간격·위치가 실시간과 같음을 확인), 고장 시험 18개 전부 검출. 결과: 벽·울타리·집 통과 0 · 끼임 0 · 낙하 복귀 1.000 s(낙하 한계부터)·구름 퐁·조작 회복 1.017 s · 경사·계단·틈·턱·옆걸음 통과 · 두 NPC 대화 · 소리 간격 0.299/0.256 s. 결함: **D-CAM-1(중)** 카메라가 0.19~0.9 m로 보코에 붙음(Queen 스크린샷 확인 — 화면이 머리로 가득) · D-CAM-2(하) 발 잘림 · D-CAM-3(하) 한 틱 6~54° 튐 207회 · D-VIS-1(하) 문·창 꾸밈 겹침 · D-SND-1(하) 점프 소리 앞 약 120 ms 무음 · 관찰: 1.0 m 울타리를 점프로 넘음. Queen 결정 **D-053**(BRIEF) → 정본 GAME_DESIGN v0.4.1·TEST_PLAN v0.7.5에 먼저 반영(계약 먼저) → **수정 라운드 2 FX3**(`PHASE2_FIX_ROUND2_BRIEF.md`): 위 결함 + 울타리 못 넘음 + 효과음 피크 −6 dBFS + 분석기 시험 CI 감싸기 + 보코 팔 침투 깊이 기록 전용 측정, 끝나면 자동 점검 전체 다시 실행.
