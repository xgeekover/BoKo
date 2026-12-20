# Phase 7 메모 — P7-I1 첫 틀 멈칫 고침 (BUG-0097 · BUG-0089 남은 몫) (작업자 메모, 정본 아님)

> 지시: Queen → P7-I1(2026-12-20 — Phase 7 단계 3, D-143). 기준 커밋 `3ba4a955`(`git merge-base --is-ancestor` 참 — 확인함).
> 읽은 것: `docs/quality/defects/{BUG-0089,BUG-0097,BUG-0094}.md` · `PHASE7_NOTES_O2.md`(6절 Q-O2-2) · `PHASE7_NOTES_M.md`(2.1 · 2.3 · 7절) · `PHASE7_NOTES_LK.md` ·
> `docs/release/perf/2026-12-20_M4-DEV_P7_m1.md` · PERFORMANCE_PLAN §3 · §5.8 · BRIEF D-130 ~ D-143 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE7_STEP1_BRIEF.md` ·
> ADR-0024(결정 5 · BUG-0094 개정) · `scene_manager.gd` · `shader_keeper.gd` · `loading_overlay.gd` · `character_status_screen.gd` · `world_map_screen.gd` · `world_map_3d.gd` ·
> `procedural_rig.gd` · `bench_p6.gd`(측정 대본) · `test_p7_o2_settings_status.gd` · `test_shader_keeper.gd` · 셸 시험 도우미(ShellFixture · P4Shell).
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/I1/home`. 탐침 코드는 `build/scratch/I1/probe/`(커밋 안 함).
> **화면 = 잠김**(`CGSSessionScreenIsLocked` = true, 2026-12-20 — 창 탐침은 잠긴 채 그려짐: 60틀 중 59틀 그림 확인). 다른 작업자(P7-J2)가 때때로 시험을 돌린다.
> **시간 값은 모두 "디버그 엔진 · 화면 잠김 · 참고"** — 원인 확인 · 고침 동작 확인용이며 성능 주장이 아니다(같은 때 A/B는 3.2절 — 그것도 참고).

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 0 | 시작 확인 · import | 끝 — 기준 커밋 조상 참 · `--import` exit 0 | — |
| 1 | 원인 확인(추정으로 고치지 않음) — 기록 데이터 재분석 + 창 탐침 | 끝 — 둘의 원인이 다름(BUG-0097 = 짓는 틀 차례 · BUG-0089 = 닫을 때 셰이더 지워짐 + 미리보기 환경 변형) | 2절 |
| 2 | 고침 — 덮개 안에서 첫 그리기 끝내기 · 미리 데우기 | 끝 | 4절 |
| 3 | 회귀 시험(headless 대리) — 고치기 전 실패 확인 | 끝 — 두 시험 모두 고치기 전 FAILED | 5절 |
| 4 | 실측(같은 때 A/B ≥ 5) | 벤치 실측은 **창 실행 대기**(화면 잠김) → 단계 4 P7-M 2차. 창 탐침 같은 때 A/B 5 × 5는 함(부하 중 — 참고) | 3절 |
| 5 | 결함 파일 두 개 `수정됨` | 끝(고침과 같은 커밋) | 결함 파일 |
| 6 | 관련 suite · R1 · R2 · `run_ci.sh --phase 7` | 끝 — 고침 커밋 `e7a20b3`에서 run `20261220T073810Z-e7a20b3-mq1z`, FAIL = 기대한 셋뿐 | 7절 |

## 2. 원인 확인

### 2.1 BUG-0097 — 메인 → 월드맵 "덮개 밖" 첫 틀 ~100 ms

**기록 데이터 재분석**(P7-M 1차 `docs/release/perf/data/2026-12-20_M4-DEV_P7/` — BENCH-05 `--p6=ui` 9회, 구간 `t_main_map`, 릴리스 벤치 빌드):

| 묶음 | 실행 | 덮개 밖 최대 틀 | 그 자리(틀 번호) | 처음 덮인 틀 | 덮인 틀 최대 | 덮개가 걷힌 뒤 세 틀 |
|---|---|---|---|---|---|---|
| A/B 전 `3f90687` | r1 · r2 · r3 | 106.5 · 100.2 · 112.8 ms | 34 · 29 · 30 | 35 · 30 · 31(**바로 뒤**) | 15.2 · 16.3 · 14.5 ms | ≤ 16.1 ms |
| A/B 후 `437af16` | r1 · r2 · r3 | 101.6 · 116.3 · 100.8 ms | 32 · 29 · 29 | 33 · 30 · 30 | 16.5 · 16.1 · 16.1 ms | ≤ 16.4 ms |
| `p7` `437af16` | r1 · r2 · r3 | 98.7 · 101.4 · 99.1 ms | 30 · 29 · 29 | 31 · 30 · 30 | 15.8 · 15.9 · 15.6 ms | ≤ 15.1 ms |

→ 9/9 느린 틀은 "덮개가 걷힌 뒤"가 아니라 **덮개 트윈이 끝나 covered가 되는 그 틀**이다(결함 파일 제목 · 기대/실제 칸의 "걷힌 뒤"는 틀린 추정 — Queen 요청 8절).

**왜 그 틀이 "덮개 밖"으로 세이나**: 벤치 기록 i = `_process` k-1 → k 사이, 덮임 표시 = k-1 때의 `is_covered()`. Godot 틀 순서는 `process_frame` → 노드 `_process` → 미룬 호출 → 타이머 → **트윈** → 그리기라,
덮개 트윈이 끝나는(`covered`) 틀의 `_process` 때는 아직 덮이지 않았다. 고치기 전 SceneManager는 그 트윈 끝 콜백(`_on_covered`)에서 곧바로 S2 ~ S5(메인 메뉴 해제 ·
월드맵 화면 · 3D 지도 짓기)를 하고 S7 걷기 트윈까지 시작했다 → 짓기 + 첫 그리기가 모두 "덮개 밖"으로 센 그 틀에 들었다.

**창 탐침**(`build/scratch/I1/probe/probe.tscn --part=map|status` — 제품 셸을 벤치처럼 띄우고 틀마다 `_process` · `frame_pre_draw` · `frame_post_draw` 시각과 덮임 · 그린 수를 적음.
고치기 전 = `3ba4a955` 코드. 디버그 엔진 · 화면 잠김 · 참고):

| 전환 | 그 틀 길이 | 짓기(처리 단계) | 그리기 | 나머지 | 덮임(틀 시작 → 끝) | 걷기 걸음이 받은 가장 긴 틀 |
|---|---|---|---|---|---|---|
| 메인 → 월드맵 처음 | 169.6 · 177.5 ms | 76.1 · 79.5 ms | 75.3 · 74.3 ms(첫 그리기 — 셰이더 컴파일) | 18 · 24 ms | 0 → 1 | 그 틀 자체(178 ms) |
| 메인 → 월드맵 둘째 · 셋째 | ~57 ms | ~31 ms | 4 ~ 5 ms(BUG-0094 ShaderKeeper가 키를 쥠) | — | 0 → 1 | 그 틀 자체 |

- 릴리스 벤치 ~100 ms와 디버그 탐침 ~170 ms는 같은 틀이다(디버그 엔진 · GDScript가 느림). 원인 = **짓는 틀의 차례**(덮개 다 덮인 틀 = 틀 시작 때 덜 덮임) + 그 한 틀에 첫 그리기까지.
- 덤(같은 원인): 걷기 트윈을 그 긴 틀 안에서 시작해 걷기 걸음 하나가 그 긴 틀의 delta를 한꺼번에 받았다 — 덮개가 한 번에 크게 열림(릴리스 ~100 ms ≈ 닦기 0.3 s의 ⅓ · 디버그 178 ms ≈ 60 %).
- 추정에 있던 "섬 카드 3D 미리보기"는 없다(월드맵 화면에 SubViewport 0 — 3D는 지도 하나).

### 2.2 BUG-0089 남은 몫 — 월드맵 위 보코 상태 열기 160 ~ 214 ms

**기록 데이터**: P7-M `p7` · A/B 모두 `status_map_open_NN` 10번 열기마다 연 뒤 셋째 틀이 ~185 ms(허브 위 `status_hub_open` ~52 ms).

**창 탐침**(`--part=status` — 메인 → 월드맵 → 보코 상태(꾸미기) 여닫기 6번, 열 때마다 미리보기 재질의 셰이더 RID를 읽음(`inspect_native_shader_code` 길 — BUG-0094 시험과 같은 방법)):

| 경우(고치기 전 코드) | 열기마다 긴 틀 | 그 틀 그리기 | 새 셰이더 RID(열 때마다) | ShaderKeeper |
|---|---|---|---|---|
| 그대로 | 6/6 — 198 ~ 208 ms(연 뒤 셋째 틀) | 175 ~ 183 ms | **2**(6/6) | 1 키 |
| `--keep=1`(탐침이 둘째 바퀴에 미리보기 재질을 keeper에 쥠) | 셋째 바퀴부터 40 ms 넘는 틀 0 | — | 0 | +2 |
| `--part=hubstatus`(허브를 먼저 — 허브 리그가 같은 두 키를 쥠) | 첫 열기 78.5 ms · 그다음 40 ms 넘는 틀 0 | 51.6 ms | 0(키는 같음) | 6 키 |

- 미리보기 리그 = 재질 4개 · 셰이더 키 2개. 닫으면 재질이 모두 풀려 Godot가 그 셰이더를 지우고, 다음 열기에 새로 만든다(= GL 프로그램 다시 컴파일 — BUG-0094와 같은 길).
  O2 메모 6절의 "노드를 풀어도 GPU 캐시가 남을 것" 가정은 맞지 않다 — **재질을 쥐어야** 남는다.
- 허브를 거쳐도 첫 열기 51.6 ms 그리기가 남는다: 같은 키라도 **렌더 환경에 따른 셰이더 변형**(허브 해 = 그림자 켬 · 미리보기 해 = 그림자 끔 · 자체 세계)이 따로 컴파일된다.
  → 미리 데우기는 **미리보기와 같은 셋업**(환경 · 해 · 카메라 · 리그 · 장착)으로 한 번 그려야 한다. 허브 리그 · 다른 자리의 리그로는 모자란다.

### 2.3 측정 대본 참고(변경 요청 아님 — P7-J2 · Queen 참고)

`bench_p6.gd`의 덮임 표시는 틀 시작(`_process`) 때 값이라, 덮개 트윈이 끝나는 틀은 "덮개 밖"으로 센다. 이번 고침으로 그 틀에는 무거운 일이 없어졌으므로 판정은 맞게 된다.
다만 덮개 트윈이 끝나는 틀 안에 무거운 일을 하는 다른 길이 생기면 같은 꼴로 보일 것이다.

## 3. 고친 뒤 창 탐침 (참고)

### 3.1 한 번씩 (같은 때 A/B 아님 — 고침 동작 확인용)

| 경우(고친 코드) | 덮개가 다 덮이는 틀(덮개 밖으로 세는 틀) | 덮인 틀(짓기 · 미리 그리기) | 걷기 걸음이 받은 가장 긴 틀 | 보코 상태 열기(월드맵 위 6번) |
|---|---|---|---|---|
| `--part=map` 처음 | 27.3 ms(처리 0.4 · 그리기 2.8) | 181.9 ms(짓기 85.8 · 그리기 74.4) → 176.4 ms(미리 그리기 153.3) — 둘 다 1 → 1 | 26.8 ms | — |
| `--part=map` 둘째 ~ 여섯째 | 21.9 ~ 27.8 ms | 38 ~ 59 ms(짓기 10 ~ 31) · 다음 틀 처리 0 ~ 5 ms(미리 그리기 만들고 바로 해제 — 이미 그린 키) | 29.2 ~ 30.7 ms | — |
| `--part=status` | 22.7 ms | 175.3 → 177.1 ms(1 → 1) | 29.1 ms | **6/6 그리기 15 ms 넘는 틀 0** · 새 RID 둘째부터 0 · 열기 틀 43 ~ 51 ms(2D 화면 — 고치기 전과 같음) |
| `--part=hubstatus` | 21.3 ms | 171.6 → 178.6 ms | 30.8 ms | 첫 열기 78.5 ms 틀 **없어짐** · 6/6 그리기 ≤ 6 ms |

- 무거운 일(월드맵 짓기 + 첫 그리기 · 미리보기 미리 그리기)이 모두 **틀 시작 때 이미 덮인 틀**(1 → 1)로 갔고, 두 컴파일은 서로 다른 틀에 나뉜다.
- 덮인 동안의 긴 틀(~180 ms × 2 — 처음 들어갈 때 한 번)은 PERFORMANCE_PLAN §5.8 셈 밖(덮개 안)이다. 덮개는 다 덮이면 하늘색 한 장이라 멈춤이 보이지 않는다.
- 첫 열기 "새 RID 2"는 탐침이 앞 RID를 모르는 첫 바퀴라서 그렇다(긴 틀 없음 — 이미 미리 그린 셰이더).

### 3.2 같은 때 A/B (탐침 — **부하 중 — 참고**)

> 조건: Queen CI와 P7-J2 CI가 함께 도는 중(실행마다 다른 godot · CI 프로세스 4개 안팎 — `pgrep` 기록) · 화면 잠김 · 디버그 엔진 · 창 1280x720.
> 이 값은 판정 · 성능 주장에 쓰지 않는다 — **최종 판정은 단계 4 P7-M 2차**(Queen 지시 2026-12-20).

방법: `--part=status`(부팅 → 메인 → 월드맵 처음 → 보코 상태(꾸미기) 여닫기 6번)를 A(`3ba4a955` 제품 파일 4개) · B(고친 파일) **번갈아 5번씩**(A1 B1 A2 B2 …) — 제품 파일만
바꿔 끼우고 끝에 고친 파일로 되돌림(`cmp` 4/4 같음). "덮개 밖" = 벤치와 같은 셈(틀 k를 그 `_process` 때 덮임 값으로 표시). 대본 `build/scratch/I1/ab/`(커밋 안 함).

| 쪽 | 메인 → 월드맵 덮개 밖 최대 틀(5번) | 같은 전환 덮인 틀 최대 | 월드맵 위 보코 상태 열기 최대 틀(6번 × 5) | 100 ms 넘은 열기 | 열기 그리기 최대 |
|---|---|---|---|---|---|
| A 고치기 전 | 115.3 · 114.8 · 115.1 · 112.8 · 113.9 ms(가운데 114.8) | 13.5 ~ 17.9 ms | 158 ~ 188 ms | **30/30** | 160.2 ~ 164.1 ms |
| B 고친 뒤 | 13.8 · 14.1 · 14.7 · 13.9 · 14.0 ms(가운데 14.0) | 162.5 ~ 173.8 ms(짓기 · 첫 그리기 · 미리 그리기 — 덮개 안) | 29 ~ 41 ms | **0/30** | 14.0 ~ 16.2 ms |

- A의 무거운 틀은 덮개 밖으로 세이고 B는 같은 일이 덮인 틀로 옮겨졌다(덮인 틀 최대가 A 18 ms → B 163 ~ 174 ms). 보코 상태 열기는 B에서 첫 열기부터 셰이더 컴파일 틀이 없다.
- 이 값은 2절 탐침(같은 A 코드 170 ~ 178 ms · 198 ~ 208 ms)보다 작다 — 실행마다 부하 · 운영체제 셰이더 캐시가 다른 것으로 보인다(확인 안 함). 그래서 **크기 비교는 하지 않고**,
  "무거운 일이 덮개 밖 틀에 있나"만 본다(A 5/5 있음 · B 0/5).

## 4. 고침

### 4.1 BUG-0097 — `presentation/app/scene_manager.gd` (덮개 연출이 있는 전환만: `_duration(route) > 0` — 제품 값)

1. **덮인 채 시작한 틀에 짓는다**: `_on_covered`가 그 틀 번호를 적고(`_covered_frame`), `_try_leave`는 그 틀에서는 떠나지 않는다. 다음 틀 `_process`(`_step_cover_frames`)가
   `_try_leave.call_deferred` — 그 틀의 노드 `_process`가 모두 돈 뒤(벤치 기록상 덮인 틀)에 S2 ~ S5.
2. **첫 그리기 뒤 보통 틀 하나를 지나 걷는다**: S5 끝(`_after_build`)이 바로 `_finish`하지 않고 덮개를 쥔다(`_holding`). 마지막 무거운 틀(S5를 마친 틀 · 미리 그리기를 붙인 틀)
   + `UNCOVER_AFTER_BUILD_FRAMES`(2) 틀에 `_finish`(걷기) — 걷기 트윈 첫 걸음이 긴 delta를 받지 않는다.
3. **미리 그리기 계약**(화면 계약 선택 메서드 `make_warmup() -> Node`, 새 콘텐츠 · 맨 위 화면이 가지면): S5 **다음 틀**에 그 노드를 SceneManager 아래 붙여 한 번 그리고
   (`keep_shaders_from` — 키를 ShaderKeeper에), 다음 틀에 떼어 `queue_free`. 노드는 남기지 않는다(ADR-0024 결정 5 그대로). 이 앱에서 이미 그린 키(`_warmed_keys`)뿐이면
   붙이지 않고 바로 해제(틀을 더 쓰지 않음). 진단: `get_warmup_log()`(최근 16개) · `is_holding_cover()`.
- 덮개 길이 0(시험 셸 `transition_time_scale = 0` · Route `none` · 부팅 오류)과 실패(S6)는 예전 그대로 — 셸 시험 24개가 모두 ShellFixture · P4Shell(배율 0)을 써서 틀 가정이 바뀌지 않음(조사함).
- 새 전환 · 실패 때 쥔 상태 · 미리 그리기 노드를 모두 비움(`request` · `_fail`). 모든 Route(허브 · 퍼즐 비동기 짓기 포함)가 같은 차례.
- 대가: 덮개 연출 전환이 2 ~ 3틀 길어진다(처음 월드맵은 미리 그리기 한 틀 더). PT-01(전환 3 s 예산)에 비해 작다.

### 4.2 BUG-0089 — 리그 미리 데우기(Q-O2-2 · D-143)

- `character_status_screen.gd`: 미리보기 짓기를 정적 `build_preview_viewport(services, reduce_motion) -> SubViewport` 하나로(환경 · 해 · 카메라 · 돌림 축 · 리그 · 장착 · 움직임 줄이기 —
  화면과 미리 그리기가 같은 것을 씀). `make_preview_warmup(services)` = 같은 셋업 · 이름 `StatusPreviewWarmup` · 64 × 64 · `UPDATE_ONCE`(셰이더 변형은 렌더 타깃 크기와 무관).
  미리보기를 만들 때와 장착이 바뀔 때 그 재질의 셰이더 키를 `SceneManager.keep_shaders_from`(그룹 `boko_scene_manager`로 찾음 — 없으면 = 시험 단독, 아무 일 없음)으로 남긴다
  → 닫아도 셰이더 · 변형이 남는다(새로 입은 꾸미기의 유리 · 발광 표면 키도).
- `world_map_screen.gd`: `make_warmup()` = 👕 목적지(`character_status`)가 있으면 `CharacterStatusScreen.make_preview_warmup(_services)`.
- `shader_keeper.gd`: 훑기를 `_walk`(정적 — 재질마다 콜백) 하나로 `retain_from` · `retain` · 새 `keys_under(root)`(쥐지 않고 키만) · `key_of(m)`가 같이 씀. 키 규칙 · 상한 · 사본 규칙은 그대로.
- **하지 않은 것**: 입기 반짝(`fx_equip_twinkle` 입자)의 첫 그리기 — 여는 틀이 아니라 처음 입을 때의 일이라 이번 범위 밖(측정 안 함). 둘째 입기부터는 위 "장착이 바뀔 때 남김"으로
  다시 컴파일하지 않는다. 기준 기기에서 입기 첫 틀이 문제면 미리 그리기에 반짝 하나를 더하면 된다(후속 후보 N-I1-01).

### 4.3 접근성 · 화면 동작 점검

- **움직임 줄이기**: 덮개는 페이드(길이 > 0)라 같은 차례 — 다 덮인 채 2 ~ 3틀 더 있을 뿐 움직임이 늘지 않는다. 미리 그리기 리그는 지금 설정의 움직임 줄이기를 그대로 받는다(꾸미기 움직임 표면이 같게).
- **고대비 · 색 무늬**: 덮개 색 · 화면 테마 경로 손대지 않음. 미리보기 셋업 값(환경 · 빛) 그대로 — 시험 ③이 미리 그리기와 화면 미리보기의 셋업이 같음을 단언.
- **읽어 주기**: 화면 · 초점 경로 손대지 않음. 입력 잠금은 예전처럼 걷힌 뒤(`_on_uncovered`) 풀린다(2 ~ 3틀 늦게).
- **화면 동작**: 월드맵 · 보코 상태의 화면 · 탭 · 장착 · 닫기 동작 그대로(관련 suite 7절). 미리 그리기 노드는 UI 트리 밖(SceneManager 아래 · 보이지 않는 SubViewport — 화면에 붙지 않음).

## 5. 회귀 시험 (headless 대리 판별 — 시간 값 아님)

| 시험 | 태그 | 고치기 전(`3ba4a955` 제품 파일 4개 + 새 시험) | 고친 뒤 |
|---|---|---|---|
| `tests/integration/scene/test_p7_i1_first_frame.gd` `test_world_map_is_built_and_first_drawn_under_the_cover`(새 파일) | `## @test-id BUG-0097` | **FAILED 7 단언** — main→map · map→main · main→map again 모두 ① "the new screen was built in the frame the cover finished covering (built seen at N, covered seen at N)" · ② "the cover started lifting right after the heavy frame (… lift seen at N+1)" + ③ "the status preview was not drawn under the cover" | PASSED |
| `tests/integration/ui/test_p7_o2_settings_status.gd` `test_opening_settings_and_status_keeps_slow_work_out_of_the_first_frame`(늘림 — R2 한 ID 한 함수) | `## @test-id BUG-0089` | **FAILED** — ② 끝 "the preview material key was not kept after closing" × 2(키 2개) · ③ "the status preview was not drawn under the world map cover" | PASSED |

- BUG-0097 시험: 덮개 제품 길이(배율 1)로 메인 → 월드맵 → 메인 → 월드맵, 틀마다 `process_frame` 첫머리 상태(덮임 · 덮개 수준 · 맨 위 화면 · 3D 지도 · 미리 그리기 노드)를 적어
  ① 새 화면을 본 틀 > 다 덮인 것을 본 틀 ② 덮개 수준 < 1을 본 틀 ≥ 마지막 무거운 틀(화면 · 3D 지도 · 미리 그리기) + 2 ③ 미리 그리기 = 짓는 틀과 다른 틀 · 다 덮인 동안에만 ·
  걷기 전에 떨어짐 · 전환 뒤 해제 ④ 두 번째 들어가기 = 미리 그리기 없음.
- BUG-0089 늘린 몫: ② 끝 — 닫아 재질이 모두 풀린 뒤에도 미리보기 재질 서명(시험 쪽 독립 훑기)을 ShaderKeeper가 쥠. ③ — 메인 → 월드맵(배율 1) 동안 다 덮인 덮개 아래
  `StatusPreviewWarmup`이 있었고 그때 이미 그 키를 쥠 → 월드맵 위에서 연 미리보기 셋업(세계 · 바탕 · 환경 · 해 · 카메라 · 리그 장착 · 재질 서명) = 미리 그리기 셋업 ·
  재질 키 모두 쥔 것 → 닫은 뒤 미리 그리기 · 미리보기 해제.
- 두 시험 모두 제품의 새 공개 함수를 쓰지 않아(노드 이름 · 덮개 수준 · `ShaderKeeper.held()` · `signature`) 고치기 전 코드에서 **단언으로** 실패한다(구문 오류 아님).
- 판별 실행: 고친 파일 4개를 `build/scratch/I1/fixbak/`에 두고 `git checkout 3ba4a955 --` 그 4개 → 실행 → 되돌림(`cmp` 4/4 같음).

## 6. 남는 것 (메모리)

headless 탐침(`build/scratch/I1/memtest/test_i1_mem.gd` — 커밋 안 함, 셸 + 실제 W1 · `OS.get_static_memory_usage` · `Performance` 객체 · 자원 수 · keeper 키 수. CPU 쪽만 —
headless 더미 렌더러라 GPU · 드라이버 쪽은 재지 못함. 다른 작업자 시험이 도는 중 — 참고):

| 무엇 | 값 | 남나 |
|---|---|---|
| 미리 그리기 하나(리그 · 환경 · 64 × 64 SubViewport)가 살아 있는 동안 | 정적 +306.5 KB · 객체 +84 · 자원 +0 | **한 틀 뒤 해제**(+ 렌더 타깃 64 × 64 RGBA8 + 깊이 ≈ 32 KB — GPU, 같이 해제) |
| 그 키를 keeper에 남김 | 키 +2 · 객체 +2(텍스처 없는 StandardMaterial3D 얕은 사본 2개) · 정적 +8.8 KB | **앱 수명**(ShaderKeeper — BUG-0094와 같은 규칙 · 상한 512 안) |
| 미리 그리기 해제 뒤 기준 대비 | 객체 +2 · 자원 +0 · 정적 +32.9 KB(사본 + 정적 메모리 잡음) | 사본 2개만 남음 |
| 제품 길 메인 → 월드맵 처음(덮개 배율 1) | keeper 키 +3(메인 메뉴 떠날 때 BUG-0094 몫 1 + 미리보기 2) | 앱 수명 |
| 메인 ↔ 월드맵 한 바퀴 더(미리 그리기 = 이미 그린 키 → 그리지 않고 해제) | 객체 +0 · 자원 +0 · keeper +0 · 정적 +18.9 KB(잡음) | 쌓이지 않음 |
| SceneManager `_warmed_keys` · `_warmup_log` | 문자열 키 2개 · 기록 ≤ 16줄(WARMUP_LOG_MAX) | 앱 수명 · 상한 있음 |

- 셰이더 쪽: 미리보기 두 키의 GL 프로그램(미리보기 환경 변형 포함)이 앱 수명 동안 남는다 — 크기는 재지 못함(드라이버 메모리). 고치기 전에는 열 때마다 만들고 지웠고, macOS GL → Metal
  층은 지운 프로그램의 Metal 함수 · 파이프라인을 남겼으므로(BUG-0094 원인) 이번 고침이 열기마다 그 몫이 쌓이던 길도 막는다(추정 — 재지 않음, 판정은 P7-M soak).
- 저사양 예산(PERFORMANCE_PLAN §3) 대비: 남는 CPU 쪽 몫은 재질 객체 2개(수 KB)뿐이고, 미리 그리기의 짐(~0.3 MB · 리그 한 벌)은 덮개 아래 한 틀만 있다.

## 7. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(시작) | exit 0 |
| `tools/ci/g --path . --windowed --resolution 1280x720 res://build/scratch/I1/probe/probe.tscn -- --part=map\|status\|hubstatus [--keep=1]`(고치기 전 · 고친 뒤) | 2 · 3절 값(참고) |
| `run_tests.sh --add …/test_p7_i1_first_frame.gd --add …/test_p7_o2_settings_status.gd`(고친 뒤) | 4 testcase · 실패 0 · exit 0 |
| 같은 것(고치기 전 제품 파일 4개) | 4 testcase · 10 failures · exit 100(5절) |
| `run_tests.sh --add res://tests/integration/scene --add …/app --add …/ui --add res://tests/unit`(고친 뒤 · 다른 작업자 시험과 동시) | **1,616 testcase · 0 errors · 0 failures** · exit 0. 끝 엔진 줄 `ERROR: 51 resources still in use at exit` · `522 ObjectDB instances leaked` — GdUnit 판정 밖(O2 메모 9.3절과 같은 종류, 고치기 전 같은 묶음과 대조는 안 함) |
| 마지막 손질(`has_key` 뺌 · 기록 상한) 뒤: 새 시험 둘 + `test_shader_keeper`(BUG-0094) + `test_character_status_screen` · `_keys` + `test_long_cycle_leaks`(LK-T11) | 22 testcase · 실패 0 · exit 0 |
| `build/scratch/I1/memtest/test_i1_mem.gd`(남는 것 재기 — 커밋 안 함) | 6절 값 |
| `build/scratch/I1/ab/run_ab.sh`(창 탐침 A/B 5 × 5 — 커밋 안 함) | 3.2절 값 · 되돌림 `cmp` 4/4 |
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(새 시험 `.uid`) | exit 0 · `test_p7_i1_first_frame.gd.uid` 생김 |
| R1 · R2 · 추출기(커밋 전) | R1 exit 0 `checks=192 passed=192 findings=0` · R2 exit 0(출력 폴더 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `tools/ci/run_ci.sh --phase 7`(깨끗한 트리 `e7a20b3` · G1 dirty=False phase=7 · Queen · P7-J2 CI와 동시 — 부하 중) | run_id `20261220T073810Z-e7a20b3-mq1z` · `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1 `not_run` · R3 `not_executed=10 failed=0`(창 모드) · R5 `BUG-0064(windowed)`뿐**(지시가 기대한 셋). R1 required 664 missing 0 · R2 dup 0 · R4 665 · R5 BUG-0089 ok · **BUG-0097 ok**. C6 testcase **1,939** · 실패 0(새 BUG-0097 시험 · 늘린 BUG-0089 함수 PASSED) · C6 3,038 s(부하 중 — 참고). 그 밖 검사 모두 pass(V1 ~ V12 · CU1 · PI · L1 `files=855` · T1 · M1 ~ M7 · S1 · G1) |

## 8. Queen 요청

- **INDEX**: BUG-0089 `분석됨` → `수정됨`, BUG-0097 `열림` → `수정됨`(두 결함 파일은 이 커밋에서 `수정됨` — 재검증은 단계 4 P7-M 2차 · 기준 기기).
- **BUG-0097 제목 · 기대/실제 칸**: "덮개가 걷힌 뒤(직후)" → "덮개가 다 덮이는 틀(덮개 밖으로 센 틀)"로 고치기 제안(2.1절 — 9/9 그 틀). 제목은 손대지 않음(Queen 몫).
- **ADR-0024 개정 메모 제안**(BUG-0094 개정에 이어): ① 덮개 연출이 있는 전환의 틀 차례(덮인 채 시작한 틀에 S2 ~ S5 · 마지막 무거운 틀 뒤 한 틀 지나 걷기) ② 화면 계약 선택 메서드
  `make_warmup()`(덮개 아래 한 번 그리고 해제 — 노드 캐시 아님) ③ 화면이 자기 재질 키를 남기는 길(`SceneManager.keep_shaders_from` · 그룹 `boko_scene_manager`).
- **Core 0.3.3 CHANGELOG 줄 제안**: "장면 전환: 새 장면 짓기 · 첫 그리기를 덮개가 다 덮인 뒤의 틀로 옮기고 첫 그리기 뒤에 덮개를 걷는다(BUG-0097). 보코 상태 미리보기 셰이더를
  월드맵에 들어갈 때 덮개 아래에서 미리 그리고 앱 수명 동안 남긴다(BUG-0089)."
- **P7-M 2차 요청**: BENCH-05 `--p6=ui` · `--p6=status` 같은 때 A/B(고치기 전 `3ba4a955` · 고친 뒤 이 커밋) — `t_main_map` 덮개 밖 최대 틀 · `status_map_open_NN` 최대 틀 ·
  PT-01 전환 시간(2 ~ 3틀 늘어남 확인).
- **후속 후보 N-I1-01**: 입기 반짝 첫 그리기(4.2절 끝) — 기준 기기 값을 본 뒤.
