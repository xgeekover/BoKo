# Phase 2 정본 동기화 결과 (P2-H — 2026-12-05)

> P2-H(Queen 배정)가 Phase 2 작업 메모 6개(`PHASE2_NOTES_A.md`·`_B`·`_C`·`_D`·`_FX1`·`_FX2`)의 "정본과 다르게 한 곳"·"정본 변경 요청"과 `PHASE2_PLAN.md` "단계 1 진행 기록"의 Queen 결정, 그리고 R1 지적 3건을 **병합된 코드와 대조**해 분류한 표다. 코드·테스트·도구는 고치지 않았다. Godot·`run_ci.sh`는 돌리지 않았다(같은 Mac에서 성능 측정 중 — Python 문서 검사 R1·R2·sim만).
> 분류(Phase 1과 같다 — `PHASE1_STEP2_BRIEF.md` §3): **(가) 반영** = 구현이 계약에 더한 것(보조 메서드·선택 인수·이름 규칙·실측 세부)·문서 내부 모순·표기 정정·Queen이 이미 정한 결정의 기록 — 정본에 반영, 기존 의미를 줄이지 않음 · **(나) Queen 판단** = 의미 변경·축소 의심, 도구·코드 변경이 필요한 것, 지시와 정본이 부딪히는 것 — 고치지 않고 선택지를 적음 · **(다) 기록만** = 진행 기록·실측 메모·이미 처리된 것·뒤 Phase로 정해진 것.
> 기준 커밋 `56f8472`(FX2-1·FX2-2 병합 + Q-FX2-3 반영 뒤). "확인한 코드" 열은 이 커밋의 파일:줄이다. 작업 브랜치 `p2-h-docsync`.

## 1. 요약

- **분류 122행**(P2-A N-A01~19 · P2-B N-B01~10 + Q-B·못 한 것 · P2-C N-C01~18 · P2-D N-D01~17 + 정본 변경 요청 1~9 · FX2-1 요청 1~4 + N-FX1-01~10 · FX2-2 R-1~R-5 + N-FX2-01~05 + Q-FX2-1~3 · `PHASE2_PLAN.md` Queen 결정 · R1 지적 3건 — 같은 항목이 여러 정본에 걸치면 정본마다 한 행): **(가) 95** · **(나) 6행 = Queen 판단 5건**(아래 §1.1 — R1 기록 폴더 2행이 Q-5 하나) · **(다) 21**.
- **고친 정본과 새 버전**: ARCHITECTURE 0.9.3 → **0.9.4** · PERFORMANCE_PLAN 0.4 → **0.5**(지표 정의·예산 값·반복 수·판정 규칙 불변) · TEST_PLAN 0.7.2 → **0.7.3**(계획 ID·케이스 수·판정 규칙 불변 — 머리가 0.7.1에 머물던 것도 맞춤) · GAME_DESIGN 0.3 → **0.4** · UI_UX_SPEC 0.4.1 → **0.4.2**(WF-02·WF-04 포함) · MODULE_SYSTEM 0.7.1 → **0.7.2**(코드 157·케이스 수 불변) · `docs/release/perf/MEASUREMENT_FORM.md`(§ 표기 — R1 REF-SEC). DATA_MODEL·ADR은 바꿀 것이 없었다(DATA_MODEL §1.6이 자산 키 꼴을 이미 정함, ADR-0026 정정 줄 "반응은 디버그·벤치 빌드"와 구현이 같음, ADR-0010 캐시 문장과 다른 현재 상태는 ARCHITECTURE U-AR-26로).
- **R1 지적 해소**: API-USE(MAJOR) = 코드에 실제로 있는 `SceneManager.set_audio`·`content_args`(+ `set_perf_sampler`)를 ARCHITECTURE §5.14.3에 옮김 → 해소 · REF-SEC = `MEASUREMENT_FORM.md` 해소, 같은 문장을 복사한 측정 보고서 `P2_M4_2026-11-30.md:45`는 고치지 않음(다른 작업자 소유·옛 보고서 고정) → Q-5 · ID-BLK-TYPO = 작업 메모·증거 기록의 비블록 토큰 → Q-5. 검사 스크립트·작업 메모·증거·측정 보고서는 고치지 않았다.
- **원문·기존 계약 약화 없음 확인**: 더 엄격해진 것 = `asset_keys.json` 없음 → `boot_errors`(P1의 "생략 + INFO"는 파일이 없던 때의 규칙), 카메라는 지형 안에 절대 안 들어감(E-1), C4 검사 범위(`.gd` 세터·바이너리 씬), MC-1·MC-2 기다림·SKIPPED. 넓어진 해석 = 낙하 복귀 "마지막 안전 지점" = 가장 가까운 정해진 복귀 지점(GAME_DESIGN ↔ TEST_PLAN SCN-02 두 정본 문장을 함께 — 가장자리에서 다시 떨어지지 않음), WF-04 말풍선 거리 2.5 → 1.6 m(Queen Q-B5 — 게임 규칙 값으로 정본끼리 맞춤). 뒤로 미룬 것은 모두 Queen 결정을 그대로 적었다(대상 클릭 상호작용 P4·`core.sfx.fall`/`cloud_puff` P6·low 배율 Windows 뒤·바이너리 씬 P4·앱 전체 메시 캐시 P7).
- **코드 쪽 참고(정본 밖 — 이 작업이 고치지 않음)**: `presentation/app/perf/quality_presets.gd:34-37` 주석이 medium 바이어스를 "엔진 기본 0.1·법선 1.0"이라 하지만 상수 `:39-40`은 0.2/2.0(정본은 상수를 따름 — 다음 코드 손볼 때 주석 정리) · 계약 파일 `presentation/characters/character_rig.gd` 주석은 §9.1 시그니처 그대로라 바꿀 필요 없음(이번 해석은 정본 §9.1 "계약 해석" 글머리에).
- **작업 공간**: 처음 받은 worktree(`agent-a7fbdff…`)가 사용량 한도로 끊긴 사이 정리돼(변경 없음 — 읽기만 했던 상태) 같은 기준 `56f8472`에서 새 worktree·브랜치 `p2-h-docsync`(`.claude/worktrees/p2-h-docsync`)로 다시 했다.

### 1.1 (나) Queen 판단 목록 — 선택지와 추천

| Q | 항목 | 문제(정본 ↔ 코드) | 선택지 | 추천 |
|---|---|---|---|---|
| Q-1 | N-C09 | 자산 폴리곤 상한(PERFORMANCE_PLAN §5.2)이 두 사본: PB-T01은 `tests/performance/budgets.json`, C4 `asset_check.gd:39-46`은 자기 상수 `MESH_BUDGETS` — 표를 바꿀 때 한쪽만 고치면 조용히 어긋난다 | (a) `asset_check`가 `budgets.json`을 읽게(도구 코드 변경 — CI에서만 도는 도구라 `tests/` 파일 읽기 가능) (b) 두 사본 유지 + 두 표가 같은지 보는 ID 없는 시험 하나(PB-T02 옆) (c) 지금대로(정본 §5.2 끝에 "두 곳을 같이 고친다"만 — 이번에 적음) | (b) — 도구가 자립 스크립트로 남고 어긋남은 시험이 잡는다. 변경 작음 |
| Q-2 | N-A12 | TEST_PLAN PS-T08 계획 행 = "서드파티 자산 파일 모두"인데 구현은 `addons/`·`assets/fonts/`만, CC0 효과음은 ID 없는 `test_core_sfx_keys.gd`가 따로 본다(계획 ID 구현이 계획보다 좁음 — 다른 시험이 메움) | (a) PS-T08을 `assets/**` 서드파티 파일 전부(폰트·오디오·앞으로의 모델)로 넓히고 오디오 쪽 보조 단언은 지움(시험 코드 — 소유자) (b) 지금대로 둘로 나눔(정본 PS-T08 행에 현재 범위를 적음 — 이번에 적음) | (a) — 원문 대장 요구(REQ-PROC-903)를 계획 ID 하나가 온전히 보증한다. P2-A 요청과 같음 |
| Q-3 | C6 타임아웃 | TEST_PLAN §4.1 규칙 "실측 × 5, 최소 표의 값" — C6 실측이 132 s → 약 250 s(Q-FX2-3 뒤)라 규칙값 1,250 s인데 표·`ci_pipeline.py:27`·`run_tests.sh:13`은 900 s(소요 28 % — "50 % 넘으면 원인부터" 경고선 아래) | (a) C6을 1,250 s(또는 넉넉히 1,500 s)로 — TEST_PLAN 표 + `TIMEOUTS["C6"]` + `run_tests.sh` 기본값을 한 커밋에, 판정기 자기 검증 다시 (b) 900 s 유지 + 규칙 문장을 "Phase 1에 한 번 적용, 그 뒤는 50 % 경고선"으로 고침(규칙 완화 — Queen 결정) (c) 소요가 450 s(50 %)를 넘을 때 다시 | (a) — 적힌 규칙대로이고 실제 실행 시간은 변하지 않는다(상한만). 허브 물리 시험이 P3·P4에 더 늘어난다 |
| Q-4 | P2-D 요청 8 | 수동 점검 기록 이름: TEST_PLAN §7.1 `docs/phase-reports/evidence/P<N>/MAN-<id>_<YYYY-MM-DD>.md` ↔ 지시대로 만든 `evidence/P2/MAN-P2-01_2026-11-30.md`(도구는 이 이름을 읽지 않음) | (a) TEST_PLAN §7.1에 "같은 ID의 기록이 그 Phase에 하나뿐이면 날짜 없는 `MAN-<id>.md`도 허용(날짜는 기록 머리)" (b) Queen이 증거 파일 이름을 `MAN-P2-01_2026-11-30.md`로 바꾸고 링크 정리(증거 폴더 = Queen 소유) | (b) — 정본 형식은 다시 하는 점검(사용자 MAN-P2-02·03, 수정 뒤 재점검)을 이름으로 가른다. 바꿀 파일 하나 |
| Q-5 | R1 ID-BLK-TYPO · REF-SEC(나머지) | R1이 기록 파일을 설계 문서처럼 검사: `PHASE2_NOTES_FX2.md:31` move_window_to_foreground(엔진 메서드 이름) · `evidence/P2/MAN-P2-01_2026-11-30.md:39` turn_1~turn_4(시연 스크린샷 이름) → ID-BLK-TYPO, `docs/release/perf/P2_M4_2026-11-30.md:45` "— §1.3"(양식에서 복사한 문장, 양식은 이번에 고침) → REF-SEC. 셋 다 이 작업의 금지 파일(작업 메모·증거·측정 보고서) | (a) R1이 기록을 건너뛰게: ID-BLK-TYPO는 작업 메모(`check_refs.py`의 `_is_working_note`와 같은 판별)와 `docs/phase-reports/evidence/**`를, REF-SEC는 `docs/phase-reports/evidence/**`와 측정 보고서 `docs/release/perf/P*_*.md`를 건너뜀(검사 스크립트 = Queen 소유) (b) 기록 파일을 고침(증거·보고서 원문을 바꾸는 것 — 기록의 뜻에 어긋남) (c) 토큰을 R1 허용 목록에 넣음(가짜 통과) | (a) — Phase 1 P1-H H-1과 같은 방식. 설계 정본(계약)의 검사는 그대로 남는다. 측정 보고서는 새 보고서부터 양식(이번에 고친 `PERFORMANCE_PLAN §1.3` 표기)을 따르면 생기지 않는다 |

## 2. 검사 전후

| 검사 | 전(`56f8472`) | 후(이 브랜치 마지막 커밋) |
|---|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | `checks=192 passed=189 findings=3 (CRITICAL 0 / MAJOR 1 / MINOR 2) known-excluded=1` · `R1 FAIL: 3 findings (CRITICAL 0 / MAJOR 1 / MINOR 2)` — API-USE(NOTES_D `SceneManager.set_audio`·`content_args`) · ID-BLK-TYPO(NOTES_FX2 1 · 증거 2) · REF-SEC(양식 1 · 측정 보고서 1) | `checks=192 passed=190 findings=2 (CRITICAL 0 / MAJOR 0 / MINOR 2) known-excluded=1` · `R1 FAIL: 2 findings (CRITICAL 0 / MAJOR 0 / MINOR 2)` — API-USE 해소, 남은 2건 = **기록 파일 안**: ID-BLK-TYPO(`PHASE2_NOTES_FX2.md:31` · `evidence/P2/MAN-P2-01_2026-11-30.md:39`) · REF-SEC(`P2_M4_2026-11-30.md:45`) → 둘 다 Q-5(R1이 기록을 어떻게 다룰지). 정본(설계 문서)에서 나온 지적은 0 |
| `python3 docs/_shared/review/r2/run_all.py` | Must REQ 457 · owner-exact 456 · other-doc-only 1(REQ-PROC-005) · nowhere 0 · 글자 수 위반 0/58 · ADR 빠진 절 0 — 종료 0 | **출력이 전과 같음**(`56f8472` docs를 스크래치에 풀어 돌린 출력과 `diff` — 출력 폴더 경로 줄 1줄만 다름), 종료 0, `r2/out/` 변경 없음 |
| `(cd docs/game-design/worlds/sim && python3 verify.py)` | `solutions: 30 mismatch: 0` · `checks: 237 failed: 0` · `ALL OK` | 같음 — **`ALL OK`** |
| Godot·`run_ci.sh`·`extract_planned_tests.py` | — | **돌리지 않음**(지시 — 같은 Mac 성능 측정 중). TEST_PLAN 변경은 계획 표의 ID 칸·이름 칸을 바꾸지 않았다(설명 칸·머리 인용만) — R1 TEST_PLAN 개수 대조(REF-TEST-TPCOUNT) PASS |

## 3. 항목 표

### 3.1 P2-A (`PHASE2_NOTES_A.md` N-A01~19)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-A03 | (가) | `presentation/characters/procedural_rig.gd:613-630`(`_seq_turn` — 부품만 기울이고 루트 회전 없음), `presentation/explore/player_controller.gd:304`·`:390`(제자리 회전 0.25 s는 PlayerController가) | ARCHITECTURE §9.1 "계약 해석" · §9.2 그림 | turn은 방향을 바꾸지 않는다 — 실제 90° 회전은 리그 밖(같은 길이로 트윈), params `direction`. §9.1 "제자리 애니메이션만"의 적용(의미 불변) |
| N-A04 | (가) | `procedural_rig.gd:632-641`(`height_delta`가 있을 때만 호 0.4 + 0.25 × 오르는 단) | ARCHITECTURE §9.1 "계약 해석" | 퍼즐(`height_delta` 있음) = 리그가 호를 더함, 탐험(없음) = 제자리 동작만 |
| N-A05 | (가) | `procedural_rig.gd:11-14`(`DURATIONS` fail 1.2)·`:707` | ARCHITECTURE §9.1 "계약 해석" | `get_state_duration`에 params가 없어 fail = 1.2 s(GAME_DESIGN §3.3 0.9~1.4 s 안), 받는 `kind` 목록 |
| N-A06 | (가) | `procedural_rig.gd:9`·`:501-519`(끊긴 한 번 재생 → `call_deferred` 알림)·`:552-562`(끝 → `_apply_loop_pose` 후 `state_finished`)·`:116-121`(`play_state(loop)` = 걸음 위상 0) | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | 끊긴 한 번 재생도 다음 프레임 `state_finished`, 반복 상태는 안 보냄, 걸음 위상 되돌리기 — Q-B3과 한 글머리 |
| N-A08 | (가) | `procedural_rig.gd:18`(`SLOT_DEFAULT_ATTACH`), `presentation/procedural/procedural_asset_library.gd:23`(`DEFAULT_ATTACH`) | ARCHITECTURE §9.1 "계약 해석" | 꾸미기 loadout 해석 순서(socket → 생성기 기본 → 칸 기본)·전체 교체·`kind: scene`은 P4 |
| N-A09 | (가) | `presentation/characters/rig_factory.gd:32`·`:37`·`:46`·`:61`·`:80` | ARCHITECTURE §9.2 RigFactory 글머리 | `from_assets`·`from_key_table`·`register_builder`·`create`(모르는 키 = 대체 리그 + 경고)·`loadout_from_appearance` |
| N-A16 | (가) | `tests/unit/presentation/characters/test_rig_factory.gd`(`test_consumer_code_does_not_name_rig_implementations`) | ARCHITECTURE §9.1 "계약 해석" 마지막 글머리 | 구현 보조 메서드는 시험·미리보기 전용, 소비 코드는 계약만 — 경계 시험이 지킨다 |
| N-A17 | (가) | `procedural_rig.gd:24`(`BLOB_SHADOW_GROUP`), `presentation/app/perf/quality_presets.gd:29`·`:152` | ARCHITECTURE §9.1 "계약 해석" · PERFORMANCE_PLAN §5.4 SH-4 | 계약 메서드를 더하지 않고 그룹 `boko_blob_shadow`로 — 질문("메서드를 더할지")의 답은 구현이 이미 정함 |
| N-A02 | (가) | `tests/performance/budgets.json`(PERFORMANCE_PLAN §5.2 값), `tests/unit/presentation/procedural/test_procedural_mesh_budgets.gd`(PB-T01 — 숨긴 효과 메시 포함) | PERFORMANCE_PLAN §5.2 "두 예산 표의 역할" · GAME_DESIGN §9.5 표 아래 | 문서 간 불일치 정리: §5.2 = 검사 상한(CI), GAME_DESIGN §9.5 = 디자인 목표(제목이 이미 "PERFORMANCE_PLAN이 측정으로 확정"). 두 값 모두 남기고 실측(바위 62·보드 타일 36이 디자인 목표를 조금 넘음)을 숨기지 않고 적음 |
| N-A03(GD 쪽) | (가) | (N-A03 행) | GAME_DESIGN §3.3 turn 행 | 묘사 "90° 회전"은 그대로 두고 "몸 방향 회전은 리그 밖"·탐험 제자리 회전 0.25 s를 덧붙임 |
| N-A11 | (가) | `core/data/assets/asset_keys.json:45`(`core.sfx.interact` → `kenney_interface_sounds/pluck_002.ogg`), `presentation/explore/explore_sfx.gd`(상호작용 소리) | GAME_DESIGN §10.2 새 행 | 탐험 상호작용 공용 키 — 목록에 없던 실제 키를 더함(퍼즐용 키는 그대로) |
| N-A01 | (가) | `tests/unit/presentation/procedural/test_procedural_mesh_budgets.gd:10`(`@test-id PB-T01`), `tools/ci/run_tests.sh:30-31`(C6 기본 묶음에 `tests/performance` — `56f8472`) | TEST_PLAN §3.13 "실제 위치" · §2 X9 행 · §4.1 C6 명령 | PB-T01 실제 위치를 적음(판정은 위치를 보지 않음). PS-T11 문제(`tests/performance` suite 0)는 P2-C 연기 시험 + Queen Q-FX2-3(C6에 `tests/performance`)으로 해소 — C6 명령·V6 계수에 반영 |
| N-A07 | (가) | `procedural_rig.gd`(경고 = BokoLog `last_warning`), `rig_factory.gd` | TEST_PLAN §1 DT-12 ⑤ | 실측: `push_warning`도 테스트 실패 → 제품 코드 경고는 BokoLog로만 |
| N-A10 | (다) | `core/data/assets/asset_keys.json`(43키 = rig 8·mesh 26·sfx 9 — 메모 시점), DATA_MODEL §1.6(키 꼴 `core.mesh.*`·`core.rig.*` 이미 정본) | — | 키 이름은 DATA_MODEL §1.6·W1 문서 예를 따랐다(정본 그대로). `core.visual.*` = P3 BoardView, W1 NPC 실루엣(`npc_cylinder`·`npc_box`·`npc_cone`) = **P4 콘텐츠**(Queen, `PHASE2_PLAN.md` P2-A 병합 줄) |
| N-A12 | **(나)** + (가) | `tests/unit/tools/test_project_settings.gd`(PS-T08 — `addons/`·`assets/fonts/`만), `tests/unit/presentation/procedural/test_core_sfx_keys.gd:45`(오디오 대장 검사, ID 없음) | TEST_PLAN §3.10 PS-T08 행(현재 구현 범위만 적음) | 계획 행은 이미 "서드파티 자산 파일 모두"인데 PS-T08 구현이 더 좁다 — 오디오는 다른 시험이 맡는 사실을 적고, PS-T08 확장(시험 코드)은 Queen(§1.1 Q-2) |
| N-A13 | (다) | git `3168586`(`character_rig.gd.uid` 커밋) | — | Queen 처리 완료 |
| N-A14 | (다) | `presentation/characters/procedural_boko_rig.gd`(초타원 몸) | — | GAME_DESIGN §3.1 표가 허용한 두 번째 방법 안의 디자인 결정 — 정본 변경 없음(Queen이 스크린샷 확인) |
| N-A15 | (다) | `world_hub_controller.gd:36-41`(환경광 0.62·햇빛 0.9 `#FFF6E8`) | — | 조명 값은 코드 상수 한 곳, GAME_DESIGN §9.3 원칙("색은 Compatibility에서 맞춘다") 그대로. 그림자 품질의 색 맞추기는 PERFORMANCE_PLAN §5.4(요청 4 행) |
| N-A18 | (다) | `npc_view.gd`(`VisibleOnScreenEnabler3D` 없음) | — | OFF-2(화면 밖 처리 중지)는 아직 적용 안 함 — PERFORMANCE_PLAN §5.9 규칙 그대로, 필요하면 P7 |
| N-A19 | (다) | — | — | N-D02 행으로 처리 |

### 3.2 P2-B (`PHASE2_NOTES_B.md` N-B01~10 · Q-B1~B6)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-B01 | (가) | `presentation/explore/player_controller.gd:14-20`(신호 7)·`:111-247`(공개 메서드)·`:66`(`script_timer`) | ARCHITECTURE §5.15 PlayerController 블록 "v0.9.4 보조" | 계약 신호 3개·메서드 그대로 + 보조(신호 `unstuck`, `set_rig`·`set_input`·`set_camera`·`set_spawn`·`set_recovery_points`·`set_fall_limit`, 읽기 질의) |
| N-B02 | (가) | `player_controller.gd:247`(`recovery_target`)·`:458`·`:485` | ARCHITECTURE §5.15 PlayerController "낙하 복귀 규칙" | GAME_DESIGN "마지막 안전 지점" ↔ TEST_PLAN SCN-02 "정해진 복귀 지점"(정본 안 두 문장)을 함께: 0.25 s 서 있던 마지막 위치에 **가장 가까운 정해진 복귀 지점**. 문서 내부 불일치 해소 — 아이가 겪는 결과는 같거나 낫다(가장자리 앞에서 다시 떨어지지 않음) |
| N-B05 | (가) | `presentation/input/input_manager.gd:42`·`:88-171` | ARCHITECTURE §5.15 InputManager 블록 "v0.9.4 보조" | `is_locked`·`is_explore_active`·`get_camera_zoom`·`accepts`·`trigger`·`process_event`·`debug_reactions`(ADR-0026 범위 안) |
| N-B06 | (가) | `presentation/camera/camera_controller.gd:62-318` | ARCHITECTURE §5.15 CameraController 블록 "v0.9.4 보조" | `get_view_yaw`·`hold`·`snap`·`is_target_on_screen` 등 + 추적 규칙 4가지(가림 당기기 — A-01·A-03·A-02·N-B09가 정한 최종 동작) |
| N-B07 | (가) | `presentation/explore/world_hub_controller.gd:13-16`·`:80`, `presentation/app/scene_manager.gd:83-91` | ARCHITECTURE §5.14.3 표 TEST_SCENE·HUB 행(N-D01과 함께) | 허브는 `args["input"]`(셸 InputManager) — Q-B1이 P2-D에서 구현됨 |
| N-B08 | (가) | `world_hub_controller.gd:26-35`(마커 이름·메타 상수) | ARCHITECTURE §7.2 그림 아래 "P2 구현" 문단 | 마커 규약 `PlayerSpawn`·`RecoveryPoints/*`·`FallLimit`·`NpcAnchors/*`(메타 `rig`·`appearance`), 시험 허브 = Core 시험 콘텐츠(D-030 대상 아님) |
| N-B10 | (가) | `player_controller.gd:555-556`(`state_finished` → 혼합 값 다시 보냄), `presentation/explore/npc_view.gd:163` | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | Q-B3 결정과 함께 — 리그 복귀 + 소비 코드 재전송 둘 다 안전 |
| Q-B1 | (가) | `scene_manager.gd:73-91`·`:238`, `presentation/app/app.gd:211` | ARCHITECTURE §5.14.3 블록·표 | P2-D가 구현(= N-D01 행) |
| Q-B2 | (가) | `project.godot:178-183`(`[layer_names]`), `tests/unit/presentation/audio/test_audio_manager.gd:76-81` | ARCHITECTURE §12.1 표 새 행 | 3D 물리 층 이름 World·Player·NPC·Interact = `PlayerTuning.LAYER_*`(편집기 표시용) |
| N-B02(GD 쪽) | (가) | (N-B02 행) | GAME_DESIGN §4.1.2 낙하 행 | "마지막 안전 지점"의 뜻을 적음(가장 가까운 정해진 복귀 지점) |
| N-B03 | (가) | `presentation/explore/player_tuning.gd:8-60`, `presentation/camera/camera_tuning.gd:7-57` | GAME_DESIGN §4.1.2 표 아래 "P2 구현 값" · §4.1.3 "P2 구현 값" | 정본에 없던 수치(중력·가감속·제자리 회전·카메라 감쇠·한계)를 "조정 대상"으로 적음 — §4.1.2 제목이 이미 "Phase 2 플레이 감으로 조정". 메모의 카메라 값 중 "135° 넘게 오면 정렬 안 함"은 수정 라운드 A-02로 바뀌었으므로(`ALIGN_FORWARD_DEG` 60) 지금 값으로 적음 |
| N-B09 | (가) | `camera_tuning.gd:20`(`AIR_DROP_LIMIT` 1.0) | GAME_DESIGN §4.1.3 "P2 구현 값" · ARCHITECTURE §5.15 카메라 규칙 ④ | 공중일 때 바라보는 점 하한 — SCN-02가 잡은 실측 문제의 해결 |
| Q-B5 | (가) 결정 기록 | `player_tuning.gd:40-41`(`INTERACT_DISTANCE` 1.6 · ±60°) | WF-04 §1 그림·요소 표 · UI_UX_SPEC 변경 이력 | Queen 결정: 게임 규칙 = GAME_DESIGN 1.6 m, WF-04 "≤ 2.5 m" → "≤ 1.6 m·정면 ±60°"(말풍선 표시 거리를 따로 두지 않음) |
| N-B04 | (다) | `player_controller.gd:79`(다리 광선 `SeparationRayShape3D`, `slide_on_slope` 끔) | — | 계단 방식(구현 선택) — GAME_DESIGN "계단 0.3 m 자동으로 오름" 그대로 충족. 46° 처리는 N-FX1-04 행 |
| 못 한 것(대상 클릭·클릭 이동) | (가) | `input_manager.gd`(마우스 고르기 없음) | GAME_DESIGN §4.1.2 "P2 구현 값" 끝 문장 | "E·Enter 또는 대상 클릭" 중 대상 클릭·클릭 이동(Q-GD-07 제안)은 마우스 고르기 HUD(P4)와 함께 — 요구를 빼지 않고 구현 Phase를 적음 |
| Q-B4 | (다) | git `3168586` | — | uid 커밋 완료 |
| Q-B6 | (다) | `tests/support/fake_rig.gd`(하나뿐) | — | FakeRig 이름 충돌 없음(Queen 확인) |
| SCN-01·02 위치 | (가) | `tests/ui/test_explore_scenarios.gd:31`·`:127`(`@test-id SCN-01`·`SCN-02`) | TEST_PLAN §3.14 "실제 위치" | 계획 머리 `tests/scenario/` ↔ 실제 `tests/ui/`(창 모드 W1) — 판정은 위치를 보지 않음(P1 N-C12와 같은 방식) |

### 3.3 P2-C (`PHASE2_NOTES_C.md` N-C01~18)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-C04·N-C05 | (가) | `presentation/app/debug/perf_overlay.gd:14`(`ALLOWED_PROFILES` = debug·dev_scene·bench)·`:32-37`, `app.gd:216-239` | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | 오버레이 = 디버그·벤치 프로필, F3 한 곳 = InputManager(N-D15가 최종). PERFORMANCE_PLAN §1.3 문장은 아래 PP 행 |
| N-C01 | (가) | `presentation/app/perf/perf_sampler.gd`·`perf_source.gd`·`godot_perf_source.gd`·`quality_presets.gd` | PERFORMANCE_PLAN §2.1 T-1 | 위치 = `presentation/app/perf/`(오버레이만 `debug/`) — "위치(제안)" 갱신 |
| N-C02 | (가) | `perf_sampler.gd:9`·`:14-15`·`:46`·`:51`, `tests/performance/bench/bench_runner.gd:235`·`:250-254` | PERFORMANCE_PLAN §7.2 "v0.5에 더한 칸" | Queen Q-C4: §7.2 v1의 상위 집합(`samples_1s`·`summary`·`abort_reason`·`measurement_note`·`settings.content`·`quality_applied`·`display_server`), PB-T08 글의 이름 = `_1s` 이름 |
| N-C03 | (가) | `tools/development/build_windows_bench.sh:18-24`(`override.cfg`), `bench_runner.gd`(인수 없으면 `main.tscn`) | PERFORMANCE_PLAN §2.2 벤치 빌드 행 | 공식 릴리스 템플릿이 명령줄 씬 경로를 거부(실측) → 시작 씬 = `override.cfg`(Queen Q-C2 — `project.godot` 기능 태그 방식은 P8 재검토). BRIEF §8 함정 후보는 Queen 몫(BRIEF는 이 작업이 고치지 않음) |
| N-C04(PP 쪽) | (가) | `perf_overlay.gd:14`·`:32-37`, `bench_runner.gd`(측정 중 오버레이 없음) | PERFORMANCE_PLAN §1.3 오버레이 문단 · §2.1 T-10 | Queen Q-C1: "릴리스·벤치 빌드에는 오버레이가 없다" → 릴리스 없음, 벤치 = 붙되 측정 중엔 없음(ADR-0026 정정 줄·ARCHITECTURE §7.1 "디버그·벤치 빌드만"과 세 문서 일치) |
| N-C06 | (가) | `quality_presets.gd:27-29`·`:143`·`:152`·`:228-232` | PERFORMANCE_PLAN §5.4 "적용 대상을 고르는 그룹" | `boko_sun`·`boko_prop`·`boko_blob_shadow` 약속 — 충돌 있는 나무·바위는 `boko_prop`에 넣지 않음(N-D08) |
| N-C07 | (가) | `quality_presets.gd:76`(`values`)·`:92`(`apply`) | PERFORMANCE_PLAN §6 "적용 범위" | vsync·`max_fps`는 설정 서비스, 퍼즐 SubViewport 칸은 표 값만(적용 P3 PB-T10) |
| N-C08 | (가) | `tools/development/scene_perf_check.gd:13`·`:25-30`(SHADOW_SAVED_ON·`.gd` 리터럴·세터·ClassDB) | PERFORMANCE_PLAN §5.4 "PB-T04 판정" · §5.5 "검사 범위 세부" | 정적 검사 해석(저장된 그림자 켬 = 위반, `.gd` 리터럴 true도) — §5.5 범위를 넓히는 쪽(축소 아님), 한계(식 값)는 실행 시험이 맡음 |
| N-C09 | **(나)** | `tools/development/asset_check.gd:20`·`:39-46`(`MESH_BUDGETS` 자기 상수) ↔ `tests/performance/budgets.json` | PERFORMANCE_PLAN §5.2 끝(현재 상태만 적음) | 같은 표 두 사본 — 합칠지 Queen(§1.1 Q-1) |
| N-C10 | (가) | `asset_check.gd:15`·`:35`·`:186-187`(`UI_SVG_SCALE` 위반) | PERFORMANCE_PLAN §5.3 TX-2 | Queen Q-C3: 정본 TX-2 "배율 2.0"을 검사가 위반으로 센다고 적음(UI_UX_SPEC §12.4 "(추정)" 값은 그대로 — 저장소 SVG 0개) |
| N-C11 | (가) | `tests/performance/bench/bench_scenes.gd:95`(`empty`)·`:215`·`:341`(`standin`), `bench_runner.gd:183`(`scene:`) | PERFORMANCE_PLAN §7.1 "대리 장면" 글머리 | BENCH-01·02 대리 장면 = `standin`, 실제 장면과 한 표에 섞지 않음 + 실행기 인수 |
| N-C12 | (가) | `tests/performance/launcher/run_bench.{sh,ps1,cmd}`·`run_matrix.sh` | PERFORMANCE_PLAN §2.1 T-4·T-5 | Queen Q-C4: 런처 = `tests/performance/launcher/`(`tools/**`는 벤치 PCK에서 빠짐), `judge_perf.py`는 아직 없음(P2 요약 도구 = `summarize_bench.py`) |
| N-C13 | (다) | — | — | W3 성능 스모크(선택) 안 함 — 판정 규칙·SELF 무변경. TEST_PLAN W3 행 그대로 |
| N-C14 | (다) | `export_presets.cfg`(벤치 프리셋) | — | tests 루트 JSON이 벤치 PCK에 들어감 — 무해, PS-T07 규칙 그대로 |
| N-C15 | (다) | `export_presets.cfg` `[preset.0~2.options]` 비어 있음 | — | 릴리스 프리셋 options = P8(Queen) |
| N-C16 | (다) | — | — | uid(N-A13과 같음) |
| N-C17 | (가) | `tools/development/asset_check.gd`(`JSON.new().parse()`·머리 확인 뒤 디코드) | TEST_PLAN §1 DT-12 ⑤ | 실측: 엔진 `ERROR:` 줄도 테스트 오류 — BRIEF §8 함정 후보는 Queen 몫 |
| N-C18 | (다) | — | — | 동시 부하 아래 짧은 실행(측정 아님) — 수치로 쓰지 않음. GPU 타이머 0은 F4-E1과 같음(릴리스 템플릿 포함) |

### 3.4 P2-D (`PHASE2_NOTES_D.md` N-D01~17 · 정본 변경 요청 1~9)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-D01 · 요청 1 | (가) | `scene_manager.gd:73-91`(`set_audio`·`set_perf_sampler`·`content_args`)·`:238` | ARCHITECTURE §5.14.3 코드 블록 "v0.9.4 보조" · 표 TEST_SCENE·HUB args 열 | args = route.args + `input`·`audio`·`perf_sampler`(오버레이 있을 때만). R1 API-USE(`SceneManager.set_audio()`·`content_args()`)가 이것으로 해소 |
| N-D02 · 요청 2 | (가) | `presentation/app/composition/composition_root.gd:24`·`:87-115`·`:170-190`(없음 `core_data_missing`·읽기 `core_data_unreadable`·해석 `core_data_invalid`) | ARCHITECTURE §4.2 asset_keys 문장 · §6.1 "P1 구현 범위" ② | P1의 "없으면 검증기 null + INFO"는 파일이 생긴 P2에 맞지 않는다 → 없음·실패 = `boot_errors`. 경로 = `core/data/assets/asset_keys.json`. 규칙을 엄격히 하는 쪽(축소 아님) |
| N-D03 · 요청 3 | (가) | `composition_root.gd:31-35`(`build_profile`), `app.gd:191-195`(`_make_config`) | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" · §4.2 `build_profile` | `bench` 기능 태그 → bench · 디버그 → debug · 그 밖 release. OS 질의는 PlatformPort만(계층 규칙) |
| N-D04 · 요청 3 | (가) | `app.gd:221-234` | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | 디버그·벤치 프로필이면 오버레이 → DebugRoot, 표본기 → SceneManager |
| N-D05 · 요청 4 | (가) | `player_controller.gd:18-19` | ARCHITECTURE §5.15 PlayerController "v0.9.4 보조" | `jumped()`·`landed(fall_speed)`(공중 ≥ 0.12 s) — 계약 신호 3개 그대로 |
| N-D07 · 요청 4 | (가) | `presentation/audio/audio_manager.gd:3-12`·`:184-189`(`_ensure_buses`)·`:209`(Main 아래 node_added) | ARCHITECTURE §5.15 AudioManager 머리 주석·보조 | 버스 실행 중 생성, 풀 8, 모든 BaseButton → tap(화면은 AudioManager를 모른다), 시험 보조 6개 |
| N-D11 · 요청 4 | (가) | `player_controller.gd:66`(`script_timer`), `world_hub_controller.gd:156-157`·`:292-293` | ARCHITECTURE §5.15 PlayerController `script_timer` · (PERFORMANCE_PLAN §1.2는 아래 PP 행) | 플레이어 물리 처리 µs → `PerfSampler.add_script_usec(&"player")` |
| N-D14 | (가) 결정 기록 | `world_hub_controller.gd:305-317`(허브마다 `RigFactory.from_assets` — 새 라이브러리) | ARCHITECTURE §15 새 **U-AR-26** | Queen Q-D7(앱 전체 캐시 = P7)을 정본 미결정 표에. ADR-0010 "캐시로 한 번만"과 다른 현재 상태를 숨기지 않는다 |
| N-D15 | (가) | `app.gd:216-238`(`handle_toggle_input = false`·`action_triggered` → `toggle`·`debug_reactions = overlay != null`) | ARCHITECTURE §4.1 "셸 프로필과 디버그 도구" | F3 = 셸 InputManager 한 곳(실측 — 오버레이가 직접 읽으면 F3가 닿지 않음) |
| 요청 4(WorldHubController) | (가) | `world_hub_controller.gd:8-20`(머리 주석 — args·메타·데우기) | ARCHITECTURE §7.2 "P2 구현" 문단 | args `audio`·`rig_factory`·`player_rig_key`·`perf_sampler`, NPC 마커 메타 `rig`·`appearance` |
| N-D11(PP 쪽) | (가) | `player_controller.gd:66`, `world_hub_controller.gd:156-157`·`:292-293` | PERFORMANCE_PLAN §1.2 `cpu_script_ms` 행 | `player_ms` 연결 경로(셸 = 오버레이 표본기, 벤치 = 실행기 표본기) |
| N-D12 | (가) | (측정 기록 `docs/release/perf/P2_M4_2026-11-30.md` — 읽기만) | PERFORMANCE_PLAN §3.2 표 아래 "실측 주의" | M4 vsync 켬 = 빈 장면도 약 39.6 FPS(기기·드라이버 상한) → 장면 비용은 여유 측정으로. 측정 해석 규칙에 필요한 실측(판정 기준 불변) |
| N-D13 | (가) | `run_bench.sh:9-16`(`ps -A -o comm=` 실행 파일 이름) — FX2-2가 고침 | PERFORMANCE_PLAN §3.1 MC-1 · §2.3 1) | 명령줄이 아니라 실행 파일 이름으로 센다(Q-D6 해소) |
| N-D17 | (가) 결정 기록 | `quality_presets.gd`(low `scaling_3d_scale` 0.75 그대로) | PERFORMANCE_PLAN §6 표 아래 · §12.1 U-PP-07 | Queen Q-D3: Windows 기준 기기 측정 뒤 low 배율 결정, 그때까지 0.75 유지 |
| 요청 5 | (가) | `tests/performance/bench/bench_hub.{gd,tscn}`, `run_bench.sh`(`--scene`·`--render-scale`·`--tag`·`--plan full`), `run_matrix.sh` | PERFORMANCE_PLAN §7.1 BENCH-02 행 · §2.3 "실제 런처" | BENCH-02 실제 장면 = `bench_hub.tscn`. 기본 계획은 메모 이후 FX2-2가 바꿨다 — 요청 문장("× 5 → 허브 여유 3")이 아니라 **지금 코드**(`--plan full` 23회 · `run_matrix.sh` 146회)로 적음 |
| 요청 6 | (가) | `quality_presets.gd:118-128`·`:186`(`_match_sun_color`) | PERFORMANCE_PLAN §6 표 아래(U-PP-07 결과) · §5.4 | Q-D1 결정 뒤 문구: 배율·MSAA는 적용됨, 바램은 원인(sRGB 패스 합성)과 고친 방법으로 — FX2-1 요청 4와 같은 글머리 |
| N-D06 · 요청 7 | (가) | `explore_sfx.gd:6-8`·`:20-25` | GAME_DESIGN §10.2 `foot_<style>`·`jump`/`land` 행 | 발소리 간격(보폭 0.9/1.4 m·최대 0.6 s·0.4 m/s 아래 없음·착지 뒤 0.15 s)·착지 소리 조건 — 요청대로 "사용자 귀 점검(MAN-P2-03) 뒤 확정" 표시. `core.sfx.interact`는 N-A11 행 |
| 요청 9 | (가) | `presentation/menus/main_menu/main_menu_screen.gd:5`·`:10-11`·`:88-98`·`:136-141`, `localization/ko/ui.json:24-25` | WF-02 요소 표 새 행 | 디버그 빌드 전용 「시험 장소」(P1 — 정본에 없던 단추)·「탐험 시험」(P2-D) 함께 |
| N-D08 | (다) | `presentation/explore/test_hub/explore_test_hub.gd`(나무·큰 바위 충돌, 풀·꽃 충돌 없음) | — | 시험 허브 꾸미기 결정. 충돌 = 보이는 모양은 FX2-1 A-04가 이어받음(GAME_DESIGN §4.1.2 충돌 행) |
| N-D09 | (가) 결정 기록 | (실측 — 창 크기) | PERFORMANCE_PLAN §3.2 "실측 주의" 끝 | Queen Q-D2: 이 Mac의 1920×1080 요청 창 = 1900×920·1920×940, 기록으로 수용(결과 `settings.resolution`에 실제 크기) |
| N-D10 | (가) | `quality_presets.gd:123`·`:186`(수정 라운드가 고침) | PERFORMANCE_PLAN §5.4 · §6 | 메모의 원인 추정("환경광이 더 크게 더해짐")은 FX2-1이 실측으로 바로잡음(패스마다 sRGB 합) — 정본에는 확인된 원인만 |
| N-D16 | (가) | `world_hub_controller.gd:17-19`·`:37-39`·`:174-178` | ARCHITECTURE §7.2 "P2 구현" 문단 | 원인 = 재질 변형 첫 컴파일(FX2-1 확인), 미리 데우기로 고침(Q-D4) |
| 요청 8 | **(나)** | `docs/phase-reports/evidence/P2/MAN-P2-01_2026-11-30.md`(Queen 지시 이름) ↔ TEST_PLAN §7.1 `MAN-<id>_<YYYY-MM-DD>.md`, `tools/ci/*.py`는 이 이름을 읽지 않음(grep 0) | — | 지시와 정본이 다름 — 이 작업은 증거 폴더를 고치지 않는다(§1.1 Q-4) |

### 3.5 FX2-1 (`PHASE2_NOTES_FX1.md` 정본 변경 요청 1~4 · N-FX1-01~10)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| N-FX1-01 · N-FX1-02 | (가) | `camera_controller.gd`(`_cast_arm` 하한 없음·높이각 단계)·`presentation/camera/camera_tuning.gd:36-52` | ARCHITECTURE §5.15 CameraController "탐험 추적 규칙" ①② | 카메라는 충돌 지형 안에 절대 들어가지 않는다(D-051 E-1) — 당김 + 높이각 올리기, 머리 점 기울이기 |
| N-FX1-04 | (가) | `player_controller.gd:286-289`·`:397`(`_steep_normal_at`), `player_tuning.gd:33-35` | ARCHITECTURE §5.15 PlayerController "46°보다 가파른 면" | 다리 광선 + 발밑·발끝 법선 검사로 46° 실제 동작(D-051 E-3) |
| N-FX1-05 | (가) | `npc_view.gd:91-94`(`_fit_body`) | ARCHITECTURE §7.2 "P2 구현" 문단 끝 | NPC 충돌 원기둥 = 리그 보이는 메시에서(구체 클래스 모름) |
| N-FX1-10 | (가) | `world_hub_controller.gd:17-19`·`:37-39`(`WARMUP_*`)·`:174-178` | ARCHITECTURE §7.2 "P2 구현" 문단 | 허브 진입·그림자 상태 변경 때 셰이더 미리 데우기(N-D16 원인 = 재질 변형 첫 컴파일) |
| 요청 4 · N-FX1-07 · N-FX1-08 | (가) | `quality_presets.gd:33-41`(필터 SOFT_HIGH·바이어스 medium 0.2/2.0·high 0.3/3.0·분할 0.4)·`:123`·`:186-212`(햇빛 색 맞추기, Compatibility에서만), `explore_test_hub.gd`(땅 덮개 그림자 끔) | PERFORMANCE_PLAN §5.4 "Compatibility 렌더러의 그림자 광원 합성" | 실측 원인·고친 값 그대로. 참고: `quality_presets.gd:34-37` **코드 주석**은 medium 바이어스를 "엔진 기본 0.1·법선 1.0"이라 적지만 상수(`:39-40`)는 0.2/2.0(FX2-1 33b33c0에서 올림) — 정본은 상수를 따름, 주석 정리는 코드 소유자 몫 |
| 요청 1 · N-FX1-03 | (가) 결정 기록 | `camera_tuning.gd:26-33`(`ALIGN_FORWARD_DEG` 60·`MANUAL_SETTLE_SEC`), `player_tuning.gd:19`(`MOVE_RELATCH_DEG` 5) | GAME_DESIGN §4.1.3 첫 글머리 | Queen 수용(PHASE2_PLAN FX2-1 요청 1): 자동 정렬 = 앞쪽 ±60°에서만, 같은 키를 누르는 동안 이동 기준 유지. 요청 문장 + 다시 잡는 조건(새 입력·5°·손 회전)을 코드대로 |
| 요청 3 · N-FX1-06 | (가) | `player_controller.gd:496`(`_start_cloud_pop`), `player_tuning.gd:47-49` | GAME_DESIGN §4.1.2 낙하 행 | 구름 퐁 모양(발밑 구름·`fail {kind: fall}`·약 1.0 s 조작 쉼) — 시간·복귀 규칙은 그대로 |
| N-FX1-01·02(GD 쪽) | (가) 결정 기록 | (N-FX1-01 행) | GAME_DESIGN §4.1.3 둘째 글머리 | "스프링 암으로 지형에 박히지 않음"을 D-051 E-1(절대 들어가지 않음)·높이각 올리기·머리 점으로 구체화 |
| N-FX1-04(GD 쪽) · N-FX1-05 | (가) 결정 기록 | `player_tuning.gd:33-35`, `presentation/procedural/prop_collision.gd`, `npc_view.gd:91-94` | GAME_DESIGN §4.1.2 충돌 행 | 경사 46°(D-051 E-3)·충돌 = 보이는 모양(A-04) |
| 요청 2 | (다) | `explore_sfx.gd`(`CLOUD_POP` = `core.sfx.land` 빌려 씀), `asset_keys.json`(`core.sfx.fall`·`cloud_puff` 없음) | — | Queen: 효과음 키 추가는 **P6(사운드)** — 이번에 적지 않음(GAME_DESIGN §10.2의 `fall`·`cloud_puff` 행은 원래 계획 그대로) |
| N-FX1-09 | (다) | `explore_test_hub.gd`(구름 바다 = 빛 받지 않는 4 km 판 `#D4EBFE`) | — | 시험 허브 콘텐츠 수정 — GAME_DESIGN §9.3-4(순백 넓은 면 금지) 그대로 지킴 |

### 3.6 FX2-2 (`PHASE2_NOTES_FX2.md` 정본 변경 요청 R-1~R-5 · N-FX2-01~05 · Q-FX2-1~3)

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| R-1 · N-FX2-02 | (가) | `app.gd:55-76`(`boot(main, services = null, profile = &"")`, 셸 프로필 기본 test)·`:221-224` | ARCHITECTURE §4.1 "App 공개 보조" 첫 항목 · "셸 프로필과 디버그 도구" | 셋째 인수 `profile`(테스트 조립 때만), release·test = 오버레이 없음·디버그 키 반응 끔(Queen E-6) |
| R-2 · N-FX2-01 | (가) | `tools/development/summarize_bench.py:33-34`·`:157` | PERFORMANCE_PLAN §1.2 `gpu_util_pct` 행 | 샘플러 0 = 미측정(0 비율 > 25 % 또는 3번 이상 연속, 문턱은 M4 실측 추정), 설정 하나라도 무효 = 그 칸 미측정 |
| R-3 | (가) | `scene_perf_check.gd:13`·`:46`(`MODULES_ROOT`)·`:28-30` | PERFORMANCE_PLAN §5.5 "검사 범위 세부" · MODULE_SYSTEM §3.1 `scenes/` 행 주의 · §14.1 새 **U-MS-20** | Queen Q-FX2-2(지금 위반 유지, P4 재결정)를 함께. 요청의 MODULE_SYSTEM 문구 "텍스트 권장이 아니라 필수"는 쓰지 않음 — Queen이 P4에 다시 정한다고 했으므로 "지금 C4가 위반으로 센다 + P4 정리"로 적음(허용 표를 바꾸지 않음) |
| R-4 · N-FX2-03 | (가) | `bench_runner.gd:132-151`(`build_provenance`)·`:235` | PERFORMANCE_PLAN §7.2 견본 `build` 줄 · "빌드 출처" 글머리 | `source`·`pck_sha256`, 모르면 `unknown`/`null`(false로 적지 않음) |
| R-5 · N-FX2-04 | (가) | `run_bench.sh:9-16`(조건 기다림·SKIPPED·`load_control_failed`), `run_matrix.sh`(146회) | PERFORMANCE_PLAN §2.3 1)·"실제 런처" · §3.1 MC-1·MC-2 | MC-1도 5분 기다린 뒤 SKIPPED, 10 s 간격, load −1 = 통과 아님, 측정 행렬 위치 |
| N-FX2-05 | (가) | `run_matrix.sh` 머리 ③(허브 여유 `--render-scale 1.0` 명시) | PERFORMANCE_PLAN §2.3 "실제 런처" | PT-06 ② 스윕 기준점 1.0을 지키는 실측 발견 |
| Q-FX2-1 | (가) 결정 기록 | `tests/unit/presentation/perf/test_quality_presets.gd:89`(PB-T06 소스 구조 확인) | TEST_PLAN §3.13 "실제 위치" 문단 | Queen: 주입 지점 불필요 — PB-T06이 표 값·적용 호출을 소스로 대조 |
| Q-FX2-3 | (가) 결정 기록 | `tools/ci/run_tests.sh:30-31`, `tools/ci/judge_ci.py:34`(`TEST_SUITE_ROOTS`) | TEST_PLAN §4.1 C6 명령 · §4.2 V6 | C6·V6에 `tests/performance` — Queen이 코드에 반영(`56f8472`), 정본을 맞춤 |
| 지적별 표 B-04~B-07(시험 판별 세부) | (가) | `tests/unit/presentation/perf/test_perf_overlay.gd:56`(PB-T09 — App 조립 경로), `test_quality_presets.gd:89`·`:183`(PB-T06 소스 구조·PB-T04 세터), `tests/ui/test_perf_windowed.gd`(W1 2), `tests/unit/presentation/perf/test_godot_perf_source.gd` | TEST_PLAN §3.13 "실제 위치" 문단 · §4.1 W1 행(P2 창 모드 suite 10) | 계획 ID·기대는 그대로, 시험이 더 엄하게 보는 방식을 적음(정본보다 넓음 — 축소 아님) |

### 3.7 `PHASE2_PLAN.md` 단계 1 진행 기록의 Queen 결정

| 항목 | 분류 | 확인한 코드 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| Q-B3 | (가) 결정 기록 | `procedural_rig.gd:552-562`·`:133-141`(`_loop_state` = 마지막 `set_locomotion`), `player_controller.gd:555-556` | ARCHITECTURE §9.1 "계약 해석" 첫 글머리 | 한 번 재생이 끝나면 리그는 마지막 `set_locomotion`의 반복 상태로 + `state_finished`. 소비 코드의 재전송도 안전 |
| Q-D7 | (가) 결정 기록 | (N-D14 행) | ARCHITECTURE §15 U-AR-26 | 앱 전체 절차 메시 캐시 = P7 |
| Q-C1 | (가) 결정 기록 | (N-C04 행) | PERFORMANCE_PLAN §1.3 · ARCHITECTURE §4.1 | 벤치 빌드 오버레이 허용·측정 중엔 끔 |
| Q-C2 | (가) 결정 기록 | (N-C03 행) | PERFORMANCE_PLAN §2.2 | `override.cfg` 유지, 기능 태그 방식 P8 |
| Q-C3 | (가) 결정 기록 | (N-C10 행) | PERFORMANCE_PLAN §5.3 TX-2 | SVG 배율 = 위반 |
| Q-C4 | (가) 결정 기록 | (N-C02·N-C12 행) | PERFORMANCE_PLAN §2.1·§7.2 | 런처 위치·결과 형식 칸 |
| Q-D1 | (가) 결정 기록 | (FX2-1 요청 4 행) | PERFORMANCE_PLAN §5.4·§6 | 바램 = 수정 라운드에서 고침 → 원인·값 기록 |
| Q-D2 | (가) 결정 기록 | — | PERFORMANCE_PLAN §3.2 "실측 주의" | 이 Mac 창 1900×920·1920×940 = 기록으로 수용 |
| Q-D3 | (가) 결정 기록 | (N-D17 행) | PERFORMANCE_PLAN §6·U-PP-07 | low 배율 = Windows 측정 뒤 |
| Q-D6 | (다) | `run_bench.sh:9-16` | — | FX2-2가 고침(N-D13 행) |
| Q-FX2-2 | (가) 결정 기록 | (R-3 행) | PERFORMANCE_PLAN §5.5 · MODULE_SYSTEM U-MS-20 | 모듈 바이너리 씬 = 지금 위반, P4 재결정 |
| Q-B5 | (가) 결정 기록 | (Q-B5 행 §3.2) | WF-04 · UI_UX_SPEC 0.4.2 | 상호작용 거리 = 1.6 m(게임 규칙) |
| FX2-1 요청 1 수용 | (가) 결정 기록 | (§3.5 요청 1 행) | GAME_DESIGN §4.1.3 | A-02 동작 변경 |
| FX2-1 요청 2 → P6 | (다) | (§3.5 요청 2 행) | — | 적지 않음 |
| FX2-1 요청 3(medium 그림자 필터 비용) | (가) 결정 기록 | `quality_presets.gd:38` | PERFORMANCE_PLAN §5.4 끝 문장 | 다시 측정의 medium 행에서 확인 |
| Q-D4 | (가) | (N-D16 행) | ARCHITECTURE §7.2 | 허브 끊김 = 수정 라운드에서 원인 확인·고침 |
| Q-D5 | (다) | — | — | 부하 통제 실패 측정은 조용한 시간에 다시 — 지금 다른 작업자가 측정 중(이 작업은 그 보고서를 고치지 않음) |
| Windows zip 다시 만들기 | (다) | — | — | 수정 라운드 병합 뒤 다시(Queen) — 정본 변경 없음 |
| C6 소요 약 250 s → 타임아웃 재검토 | **(나)** | `tools/ci/ci_pipeline.py:27`(`"C6": 900`), `tools/ci/run_tests.sh:13`(`TIMEOUT=900`) | TEST_PLAN §4.1 "타임아웃 값" 글머리(실측 기록만) | 규칙 "실측 × 5, 최소 표의 값" → 1,250 s인데 표·도구는 900 s. 표만 고치면 문서 ≠ 도구 — 판단: **올리는 것이 규칙대로**(§1.1 Q-3) |

### 3.8 R1 지적 3건 (작업 시작 때 `python3 docs/_shared/review/r1/run_all.py -v`)

| 지적 | 분류 | 확인한 것 | 고친 문서·절 | 요지 |
|---|---|---|---|---|
| API-USE(MAJOR) `PHASE2_NOTES_D.md:28`·`:55` — `SceneManager.set_audio()`·`content_args()` | (가) | `scene_manager.gd:73`·`:83` — 코드에 실제로 있다(메모가 옳다) | ARCHITECTURE §5.14.3 코드 블록 | 실제 시그니처를 정본에 옮김(`set_perf_sampler` 함께) → 해소 |
| REF-SEC(MINOR) `docs/release/perf/MEASUREMENT_FORM.md:60` | (가) | — | `MEASUREMENT_FORM.md` 머리 인용 줄·`## CPU/GPU 사용량` 제목 | "— §1.3" → "— PERFORMANCE_PLAN §1.3" + 양식의 문서 이름 없는 `§` = PERFORMANCE_PLAN이라는 한 줄 → 이 파일 해소 |
| REF-SEC(MINOR) `docs/release/perf/P2_M4_2026-11-30.md:45` | **(나)** | 같은 문장(양식에서 복사) | — (측정 보고서 — 고치지 않음) | 다른 작업자가 측정 보고서를 쓰는 중이고 옛 보고서도 "다시 측정 때 새 보고서"(FX2-2 지시) — §1.1 Q-5 |
| ID-BLK-TYPO(MINOR) `PHASE2_NOTES_FX2.md:31` move_window_to_foreground · `evidence/P2/MAN-P2-01_2026-11-30.md:39` turn_1·turn_4 | **(나)** | `docs/_shared/review/r1/check_ids.py:337-349`(모든 `*.md`의 백틱 토큰 — 작업 메모·증거 건너뛰기 없음) | — | 엔진 메서드 이름(GdUnit 창 이야기)·시연 스크린샷 파일 이름이지 블록 ID가 아니다. 작업 메모·증거 기록은 이 작업의 금지 파일 — R1이 기록 폴더를 어떻게 다룰지 Queen(§1.1 Q-5) |
