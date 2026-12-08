# Phase 4 메모 — P4-FD 단계 6 정본 동기화 (문서만, 코드 없음) (작업자 메모, 정본 아님)

> 지시: Queen → P4-FD(2026-12-09). 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참 — 작업 트리 깨끗). 임시 파일 = `build/scratch/fd/`.
> 읽은 것: `PHASE4_STEP6_BRIEF.md` 전체 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `docs/_shared/BRIEF.md` D-071~D-086 · 작업자 메모 S·A·M·T·K·C·W·D·H·U·R·G·I1·I2(정본 변경 요청·CR·N 절) · `PHASE4_REVIEW.md`(정본 근거 줄).
> 코드는 **읽기만** 했다(기준 커밋 상태). 정본 ↔ 코드가 어긋나면 결정과 대조: 결정대로면 정본을 코드에 맞춤, 결정과 다르면 고치지 않고 아래 "코드 쪽 어긋남".

## 1. 판 올림

| 문서 | 판 | 변경 이력 줄 |
|---|---|---|
| `docs/architecture/ARCHITECTURE.md` | 0.9.12 → **0.9.13** | 17절 |
| `docs/architecture/DATA_MODEL.md` | 0.7.9 → **0.7.10** | 17절 |
| `docs/game-design/UI_UX_SPEC.md` | 0.4.10 → **0.4.11** | 12.5절 (P4-I2의 1.3절 네 행 판 올림 포함) |
| `docs/game-design/GAME_DESIGN.md` | 0.4.3 → **0.4.4** | 12.6절 |
| `docs/quality/TEST_PLAN.md` | 0.7.12 → **0.7.13** | 9.4절 |
| `docs/quality/PERFORMANCE_PLAN.md` | 0.5.3 → **0.5.4** | 12절 (P4-I2의 7.2절 `transitions[]` 판 올림 포함) |
| 와이어프레임 WF-01·03·04·07·08·09·10·11 | (판 없음) | 각 파일 변경 이력 줄(WF-04·WF-07은 이력 절을 새로) |

CODING_ENGINE·`worlds/adventure_island.md`는 요청이 없어 손대지 않았다. MODULE_SYSTEM은 단계 6 소유 = P4-FS라 손대지 않고 4절에 문장 요청.

## 2. 타임아웃 (P4-FT와 맞출 숫자)

- **C6 = 5000 s**(TEST_PLAN 4.1절): P4-I2 실측 981.4 · 975.2 · 972.1 s 최대 × 5 = 4,907 → 5,000. `tools/ci/ci_pipeline.py` `TIMEOUTS["C6"]`·`tools/ci/run_tests.sh` 기본값은 P4-FT가 **같은 5000**으로(문서는 이 값으로 적었다 — Queen 같은 날 병합).
- **W1 = 1200 s 그대로** + "게이트 전 풀린 화면 실측(`run_windowed_gate.sh` 3회) 뒤 같은 규칙으로 개정" 한 줄(마지막 실측 = P3 171 s).
- 옛 "전체 상한 45분"(2,700 s — C6 한도 하나로 넘음) → **실측 합 기준**: 고정 전체 상한 없음, 단계 타임아웃 합이 상한, 게이트 보고서에 `run.json` 실측 합·단계별 소요. 기록 = P3 게이트 664.8 s(C6 474.9 · W1 170.9 · 나머지 약 19 s) · P4-I2 C6 972~981 s(전체 합은 P4 게이트 실행에서).
- 4.2절 **`PENDING` 표식 줄 = FAIL**(RA-04): 검사 이름·출력 줄·자기 시험 견본은 P4-FT가 정한다고 적었다(이름이 정해지면 그 이름으로 한 줄 고칠 것 — FT 메모로).

## 3. 반영표

판 = 위 1절의 새 판. AR = ARCHITECTURE · DM = DATA_MODEL · UX = UI_UX_SPEC · GD = GAME_DESIGN · TPL = TEST_PLAN · PPL = PERFORMANCE_PLAN · MS = MODULE_SYSTEM.

| 요청 ID | 출처 | 바꾼 곳 | 처리 · 사유 |
|---|---|---|---|
| C6 타임아웃 | 브리프 §2 · I2 5.3 | TPL 4.1 C6 행 | 반영 — 5000 s(위 2절) |
| W1 타임아웃 | 브리프 §2 · I2 Q-I2-2 | TPL 4.1 W1 행 | 반영 — 1200 s 그대로 + 개정 조건 한 줄 |
| 전체 상한 45분 | 브리프 §2 | TPL 4.1 끝 문단 | 반영 — 실측 합 기준 문장 |
| RA-04 | 브리프 §2 | TPL 4.2 표 아래 | 반영 — `PENDING` 줄 = FAIL(판정기 = FT) |
| CR-A1 | A | AR 5.14.10 MissionService 생성자 | 반영 — 선택 인수 `clock`(D-080 승인, 정본에 없었다) |
| CR-A2 | A | AR 5.14.10(`record_run_started`·`mission_state`·`attempt_id_for`) · 6.5 보조 표(UnlockEvaluator 5 · RewardCalculator 5 · `RewardGrant.empty`) | 반영 — 코드 이름 대조 |
| N-A02·04·05·09·13 | A | AR 6.5 · DM 7.10(칸별 덮어쓰기) · 11.1 규칙 10 · AR accept `save_unavailable` · DM 8.3 | 반영 |
| Q-A2 | A · D-080 | DM 10.9 선택 필드 `gems_collected`·`blocks_used_ids` = **P6** | 반영 — 자리만(구현 P6, P4는 저장 칸이 빔 — 보고서 미구현 표). 필드 이름은 내가 정함(`coins_collected` 꼴) |
| CR-K6 | K · D-083 | PPL 5.5(모듈 안 builtin 바이너리 = 경고) | 반영(코드 `scene_perf_check.gd` 그대로) · MS 2.1 `scenes/` 행 "v0.7.2 주의"·14.1 U-MS-20 = **보류 → 4절 FS 요청** |
| N-M16 | M | — | **보류 → 4절 FS 요청**(MS 0절 E-15 · 10.1 1-b · MT-194만 대상) |
| Q-M1 | M · D-082 | AR 5.5 "자산 크기 출처" | 반영 — 지금 코드 그대로 정본화(`ValidationOptions.asset_stats: ModuleAssetStats`, CLI `FileAssetStats`, 포트에 넣지 않음 — 넣으려면 계약 변경) |
| CR-K3 ↔ CR-M2 | K · M · D-082 | AR 5.5 "씬 의존 판정 자리 하나로" | 반영 — 코드 대조: `ResModuleSource.inspect_scene`이 B 판정(`details.stage "B"`)·B*를 내고 검증기는 옮김, 사실만 주는 대역이면 같은 규칙으로 직접 판정, `_add_unique`로 중복 하나. MS 3.6.2 (B) 문장 = 4절 FS 요청 |
| CR-R1 | R · D-084 | UX 6.12(키 이름 절) · 6.12 격려 줄 · WF-07(`core.ui.mission.later`) · WF-09 | 반영 — **정본 → 코드 이름**(text_limits 범주에 이미 드는 이름 — `text_limits.json`을 늘리는 다른 길은 도구 변경이라 FD 몫 아님) |
| CR-R2 | R · D-084 | UX 6.12 별 줄 · AR 6.5 StarRater 행 | 반영 — 읽기 모델 없음 정본화(`RewardScreen.star_criteria`·`two_star_blocks`가 `rate`만 부름 — 공식 재구현 없음) |
| CR-R3 | R · D-084 | UX 6.7 · 6.14(`block_reject`·`block_delete`) · GD 10.2(`rewind` 행) | 반영 — 코드 = GAME_DESIGN 이름(`editor_sfx.gd`) |
| N-R05·07·08 | R | UX 5.9 · DM 12.3 · WF-08 | 반영 — 자식 오버레이 · `block_ids` · `seen_tips` 꼴 |
| CR-I1-1 | I1 · D-085 | AR 7.4 SC-5(지연 타이머도 화면에 묶기) · TPL LK-T02 예열 기록 | 정본 반영 · **코드 쪽 어긋남**(5절 ①) |
| CR-I1-2 | I1 · D-085 | 정본 그대로(UX 1.3 `core.unlock.*`·`core.ui.hub.{…}` · DM 3.2) | 결정 = "코드 키를 정본 이름으로 되돌림" → **코드 쪽 어긋남**(5절 ②) |
| N-I1-06 · CR-U1 | I1 · U | AR 5.14.2 `replay_world_intro` + 전이표 **T6r** · WF-03 | 반영 — 실패 code `no_intro`·`not_entered`, WORLD_MAP에서만(코드 `_REQUEST_FLOWS`) |
| N-I1-07 | I1 | WF-04 「다음」 200×80 | 반영 |
| Q-H1 · Q-H2 | H · D-084 | AR 5.12.4 HH-3 | 반영 · MS 3.4.11 `HOOK_TIMEOUT` 행(500 ms 호출 포함) = 4절 FS 요청 |
| Q-H3 | H · D-084 | GD 4.1.4 표시 행(`!`·`?`·`…`) · WF-04 이력 | 반영 |
| CR-H5 · N-H01·02·05·06·09·11·19 | H | DM 8.2.2 `WindRoadGate` · AR 5.12.4 HH-1~HH-4 · GD 4.1.4 말 걸기 행 | 반영 |
| CR-G4 · N-G02·04·05·07·11·12·13 | G | AR 4.1 `--dev-solve`·4.2 `make_hook_loader`·5.14.2 `dev_unlock_active`·T1d `world_map`·5.14.3 `set/get_hook_loader`·`check_hub_entry`·5.14.5 `allow_locked`·7.4 S2·S5·S6 | 반영 |
| Q-G2 | G · D-084 | AR 5.14.3 "P4 구현 기록 ②" | 반영 — 지금 코드 그대로(미등록 화면 = clear + WARN `screen_unregistered`, 남김). 지우려면 SceneManager 소유자 — 요청 없음 |
| Q-G3 | G · D-084 | TPL IT-MR-05 행 | 반영 — `p4_exec/exec_world` 따로 둠(이유: 코드 집합 = MT-180 기대 집합) — 합치기는 선택 |
| Q-T1 · CR-T2 | T · D-078 | TPL 3.5 견본 자리 | 반영 — 기준 견본 하나 = `manifest_cases/sky_garden_min`(`base/` 없음), 구동기 자리 그대로(옮기기 선택). MS 12.2·MT-001·005·194의 `base/sky_garden_min` = 4절 FS 요청 |
| Q-S8 | S · D-076 | TPL 1.4 (가) 행 기록 | 정본 기록 · **코드 남은 일**(5절 ③) |
| U-AR-27 | S | AR 15절 | 이미 해소(v0.9.12) — 확인만 |
| CR-U2 · CR-G1 · N-U(UIManager) | U · G | AR 5.14.3 ③④ · 5.15 UIManager 보조·화면 표·가려진 화면 처리 중지 · 월드맵 카드 질의·덮개 `set_transition`·`LocText.set_key` | 반영 |
| N-U02·03·04·05·09 | U | WF-01 · WF-03 · WF-10 · WF-11 | 반영 — 키 `core.dialog.nickname.*`·`core.parent.pause.*`·「출발점으로」·「이야기 보기」·「스테이지」·숨긴 설정 목록 |
| N-I2-01·03·04·08·10 · CR-I2-1 | I2 | WF-04 이력(도착 1.2 m) · TPL SCN-04 행 · WF-03 · UX 5.12 · WF-08 | 반영 |
| Q-I2-3 | I2 · 브리프 §2 | GD 5.6 모험섬 행 | 반영 — 월드 파일 2.1절·world.json과 같게 |
| UX 판 올림(E-9 1.3절 네 행) | 브리프 §2 | UX 0.4.11 이력 | 반영 |
| Q-I2-1 | I2 · 브리프 §2 | — | 변경 없음 — 정본(UX-A10 · D-060)이 이미 `iso_low` ≤ 8×8 = 보고 줄 |
| CR-I2-4 | I2 | PPL 이력 한 마디 | 기록만 — P7 |
| CR-I2-2·3·5·6 | I2 | — | 정본 변경 없음 — 코드·빌드 몫(FT·FP·FH·사람) |
| CR-D2 | D · D-079 | PPL 0.5.4 이력 | 판 올림 기록(내용은 P4-I2가 7.2절에 넣음) |
| Q-W1 | W · D-077 | PPL 5.2 허브 소품 행 | 반영 — 땅 덮개 = `hub_building` |
| RA-01 · RA-09 | 브리프 §2 | AR 5.5 · HH-7 | 반영(구현·새 코드 = FS, MS 3.4.9) |
| RA-02 | 브리프 §2 | AR 5.12.3 문법 `const_expr` + **S4-G6** · HH-5 | 반영(스캐너·`_guard` = FS, MS 6.4 S-4 = FS) |
| RA-03 | 브리프 §2 | AR HH-6 | 반영(MS 3.6.1은 이미 이 규칙) |
| RA-05 | 브리프 §2 | — | 보류 — MS 6.4 알려진 한계 표 = FS 몫 |
| RA-06 | 브리프 §2 | AR 7.4 S3 | 반영(코드 순서 = FS). MS 3.6.2 ④ "프로브 로드 전 관문" 문구도 FS |
| RA-07 | 브리프 §2 | — | 정본 변경 없음(시험 추적 — FT) |
| RA-08 | 브리프 §2 | DM 8.3 · AR 5.14.10 `on_stage_completed` | 반영(코드 = FH) |
| RB-01 · 02 · 09 | 브리프 §2 | UX 5.12 · WF-08 | 반영(코드 = FP) |
| RB-03 | 브리프 §2 | DM 12.3 · UX 5.9 · WF-08 | 반영 — Q-R1은 정본에 들어간 적이 없어 "되돌림"을 문장으로 박음(코드 `guides_allowed` = 아직 첫 진입 기록 — FP 고침 중) |
| RB-04 · RB-12 | 브리프 §2 | WF-04 · GD 4.1.4 | 반영 — NPC 클릭 = 말 걸기, 클릭 이동·길 곡선 P6 |
| RB-05 · RB-06 H13 | 브리프 §2 | — | 보류 — UX 11절 UX-A·UX-H 줄은 FT가 요청하면 씀(요청 없음) |
| RB-06 | 브리프 §2 | UX 7.1 · 8절 표 · WF-11 | 반영 — 고대비 = P6, 설정 숨김 |
| RB-07 · 08 · 10 | 브리프 §2 | WF-03 · WF-07(첫 포커스 「나중에」) · WF-09(Enter·Space 0.5 s) | 반영 |
| RB-11 | 브리프 §2 | — | 정본(9.4절) 그대로 — 고침 = 문장 카탈로그(FH·FP) |
| RB-14 | 브리프 §2 | GD 4.2.3 보석 행 | 기록 — 정본 R2-013은 이미 있음, 구현 FH·FP |
| D-076 Q-S7 | S | DM 11.1 규칙 10 | 반영 — Core 꾸미기 지급 기록 |
| C 8.5(ko `interact` = "상호작용" vs 문장 "손") | C | — | 보류 — 블록 이름 카탈로그 문제(정본 문장 변경 아님), Queen |
| N-D05(H02 구역 15 %·25 % · H07 ΔL* 15 제안값) | D | — | 보류 — UX 11절 = FT 요청 시 |
| N-K01~K14 · CR-K1·5 | K | — | 이미 MS 0.7.6(P4-K)에 반영 — 확인만 |
| N-C02 · C 8.3 | C | — | 이미 MS 2.2(P4-M) — 확인만 |

**셈**(표 59행): 반영 43 · 변경 없음·확인만·기록만 8 · 보류 5(N-M16 · RA-05 · RB-05/H13 · C 8.5 · N-D05) · 코드 쪽 어긋남 3(5절 — 정본 쪽은 반영) — 그리고 반영 행 가운데 MS 몫(CR-K6 · CR-K3↔M2 · Q-H1·H2 · Q-T1)과 U-MS-18은 **MS 문장 요청 6건**(4절)으로 FS에.

## 4. MODULE_SYSTEM 문장 요청 (단계 6 소유 = P4-FS — Queen 경유)

1. **CR-K6**: 2.1절 표 `scenes/` 행 끝 "v0.7.2 주의(C4가 모듈 안 바이너리를 **위반**으로 센다…)" → "v0.7.x: C4 `scene_perf_check`는 모듈 안 builtin 바이너리를 **경고**(`BINARY_SCENE_UNCHECKED`)로 센다(Queen D-082 CR-K2) — 보안은 FULL probe, external은 B 거부. 텍스트 저장 권장 그대로" · 14.1 U-MS-20 행 끝 "구현과 … 문구 맞춤은 P4-K" → "구현 완료(D-082 CR-K2 · PERFORMANCE_PLAN v0.5.4 §5.5)".
2. **U-MS-18**(14.1): "미실측" → "**실측 PASS**(P4-I2 2026-12-08: 실제 `macos` 프리셋 내보낸 릴리스 빌드에서 W1 uid 5/5 · 견본 포함 8/8 풀림, 릴리스 부팅 W1 REGISTERED, 대조 위장 = `SECURITY_SCENE_UID_MISMATCH` — `tools/development/check_export_uids.{gd,sh}`, 증거 `docs/release/perf/data/2026-12-08_M4-DEV_P4_w1_transitions/u_ms_18/`)".
3. **N-M16**: 0절 E-15 · 10.1 1-b · 12.3 MT-194에 "겹침 경고 `uid-duplicate` = 겹친 파일 × 2(머리 uid 씬 2 + 가져온 썸네일 1 → 6, 정본 예 4는 파일 둘일 때) · 이미 한 번 가져온 사본을 끊은 뒤 **첫** `--import`는 가져온 자산에 대해 편집기 파일 캐시의 옛 uid로 겹침 경고를 한 번 더 내고 새 uid를 붙인다 — 그다음부터 0(MT-194는 두 번 가져온 뒤 0을 단언)".
4. **씬 의존 판정 자리**(CR-K3 ↔ CR-M2): 3.6.2 (B) 문단에 ARCHITECTURE v0.9.13 §5.5 "씬 의존 판정 자리 하나로"와 같은 문장(제품 출처가 B를 `details.stage "B"`로 냄 · 검증기는 옮기고 사실만 주는 대역이면 같은 규칙으로 직접 판정 · 중복 하나 · B*는 텍스트 검사 켜졌을 때만).
5. **Q-H1·Q-H2**: 3.4.11 `HOOK_TIMEOUT` 행 원인 칸에 "훅 호출 하나가 500 ms를 넘어 그 훅을 끔(S-9 — 50 ms 넘음은 코드 없는 WARN)"을 더하고, 처리 칸 "강제 종료·기본 흐름" 뒤에 "(컷신 60 s 초과 = 대체 카드를 다시 틀지 않고 흐름을 잇는다)".
6. **Q-T1·CR-T2**: 12.2 견본 트리 `base/sky_garden_min/`·표 경로 `modules_text/cases/*.json` → 실제 자리(`manifest_cases/sky_garden_min` 하나 · 표 = 각 하위 디렉터리 `*_cases.json` · 구동기 `manifest_cases/module_case_table.gd`) — MT-001·005·194 행의 `base/sky_garden_min`도.
7. (FS 자기 몫 확인) RA-01·09 새 코드(3.4.9 코드 수 표) · RA-02 S-4 멤버 초기화식 · RA-05 6.4 알려진 한계 한 줄 · RA-06 3.6.2 ④ "프로브 로드 전 관문" 문구.

## 5. 코드 쪽 어긋남 (Queen에게 — FD는 코드를 고치지 않음)

| # | 어긋남 | 결정 | 지금 코드(기준 `e6aa807`) | 소유(단계 6) |
|---|---|---|---|---|
| ① | 성공 배너 → 보상 지연이 트리 타이머 | D-085 CR-I1-1 "단계 6 — 지연을 화면에 묶기"(ARCHITECTURE SC-5 v0.9.13) | `presentation/editor/coding_editor_screen.gd:893` `get_tree().create_timer(UiTokens.BANNER_SEC)` — LK-T02 예열이 이것을 덮고 있음 | P4-FP 소유 경로지만 FP 브리프 범위 목록에 없음 → 배정 필요 |
| ② | 문장 키 이름 | D-085 CR-I1-2 "정본 이름으로 되돌림 — 단계 6"(text_limits 범주는 P4-I1이 이미 만듦) | `core.ui.status.unlock.<type>` 9키(→ `core.unlock.<type>`, `WorldMapModel` 접두 상수 한 줄) · `core.ui.status.hub_{find_npc,talk,use,controls,mission_progress}` 5키(→ `core.ui.hub.*`, `explore_hud.gd` 상수) | 카탈로그 `localization/{ko,en}/{ui,explore}.json`·월드맵·탐험 HUD = P4-FH 소유 경로지만 FH 브리프 범위 목록에 없음 → 배정 필요 |
| ③ | 시험 도우미 사본 둘 | D-076 Q-S8 "중복이면 단계 6에서 합친다" | `tests/support/raw_dir_module_source.gd`(class_name 없음)와 `tools/module_validator/raw_dir_module_source.gd`(`RawDirModuleSource`)가 같은 동작으로 둘 | `tests/support/**` = P4-FT 소유, 브리프 범위 목록에 없음 → 배정 필요 |

- **같은 라운드에서 고치는 중(결정은 정본에 반영 — 병합 뒤 정본과 다시 대조할 것)**: RB-03 `guides_allowed`(지금 = 첫 진입 기록 — FP) · RA-08 `MissionService.on_stage_completed` locked 미진행(FH) · RA-06 입구 검사 순서(FS) · RA-01·02·03·09(FS) · RB-01·02·09·10(FP) · RB-04·07·08·14(FH·FP).

## 6. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor e6aa807 HEAD` | 참 |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/fd/r1_base.log 2>&1; echo $?`(시작) | 0 — `R1 ALL PASS`(checks=192) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/fd/planned_base.json`(시작) | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| R1(중간 1회) | 종료 1 — REF-PATH(TEST_PLAN 이력이 아직 없던 이 메모 경로) → 메모 먼저 만들어 해소 |
| R1(커밋마다 · 마지막) | 종료 0 — `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/fd/r2.log 2>&1; echo $?` | 0 — `r2/out/text_length.json` 줄 번호만 다시 씀(정본 줄 이동) → 이번엔 FD 소유라 함께 커밋 |
| 계획 ID 추출(마지막) | `PLANNED_TESTS RESULT: PASS total=656 r4=pass`(ID·이름 불변 — 표 칸 안 문장만 더함) |
| 더한 줄 개인 경로(`/Users/`·`/Volumes/`·`/private/`) | 커밋마다 0 |
| `tools/ci/run_ci.sh` | 돌리지 않음 — 문서만 바꿈(코드·시험·데이터 0) |

## 7. 마지막 정본 문구 라운드 (Queen D-088 — 2026-12-09)

> `git merge main`(e987980 — FS·FP·FH·FT 병합 뒤) = fast-forward. 이번 라운드 MODULE_SYSTEM도 FD 소유. 출처 = `PHASE4_NOTES_{FS,FP,FH,FT}.md` 변경 요청 절 · BRIEF D-087·D-088. 코드는 읽기만(e987980).

판 올림: ARCHITECTURE **0.9.14** · TEST_PLAN **0.7.14** · UI_UX_SPEC **0.4.12** · GAME_DESIGN **0.4.5** · MODULE_SYSTEM **0.7.9** · WF-03·04·08·09 이력 줄.

| 요청 ID | 출처 | 바꾼 곳 | 처리 · 사유 |
|---|---|---|---|
| CR-FS1 ① | FS | AR 5.5 `list_files` 주석 | 반영 — 원본 트리 = 원시 나열(숨김·옆 파일 포함) / 내보낸 빌드 = `list_directory` |
| CR-FS1 ② | FS | AR 5.14.3 `check_hub_entry_before_load` · 7.4 S3 | 반영 — 관문 이름·원인 `probe_failed`(N-FS06), S5엔 마커만 |
| CR-FS1 ③ | FS | AR 5.5(`ModuleRemapRules` 5 이름 · `ResModuleSource.is_source_tree`·`raw_collect` · 내보내기 꼴 remap) · HH-5 `get_create_log` · HH-6 `source_policy`·`is_exported_build`·`get_ci_trusted_paths` · HH-7 `remapped` | 반영 — 코드 이름 대조. 새 검증 코드 없음(N-FS01)으로 v0.9.13 문장 고침 |
| CR-FS1 ④ | FS | AR 5.12.3 S4-G6 · `const_expr` | 반영 — MS `member_init` 꼴로 맞춤(v0.9.13의 "배열·사전" 문구는 코드 근거 없어 지움) |
| CR-FS1 ⑤ | FS | — | **하지 않음** — 포트 파일 `core/application/ports/module_source_port.gd` 16행 주석 "DirAccess 금지"(코드 — 소유자 없음, Queen) |
| CR-FS3 · Q-FS1 | FS | TPL 4.1 C0b 행 · MS 9.5 C0b 예외 | 반영 — `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK` + 예외 `modules/.gitkeep`·`.DS_Store` 파일 하나 |
| CR-FT-2 | FT | TPL 4.2 **V12** 행 · `PENDING` 문단 | 반영 — C6·W1 로그, 모든 Phase FAIL, 견본 3 |
| CR-FT-3 | FT | — | 이미 반영(v0.7.13 C6 5000 s · 코드 `6cb568b`) — 확인만 |
| CR-FT-4 · RB-05/H13(보류였음) | FT | UX 11.1 UX-H13 | 반영 — 고대비 = 미구현(P6) — 판정 불가(`NOT_JUDGED`) |
| CR-FT-6 · RB-13 | FT | TPL 7.2 **AUTO-P4-01** 행 | 반영 — 검출기 ①~⑥, ⑥ mismatch(그려진 별·코인·XP·목적지) |
| CR-FH-3 | FH | WF-03(Tab 정지점 하나 · Compact 배치 값) · WF-04(클릭 말하기 거리만·`core.ui.toast.hub_go_closer` · `core.ui.status.find_board`) · UX 9.4(스테이지 · XP) | 반영 |
| CR-FH-4 · RB-14 | FH | GD 4.2.3 보석 행 | 반영 — 덤불(짝)·받침대(홀) · 엇갈린 두 장 손 말풍선 · 결정만 날아감 |
| CR-FH-5 | FH · D-088 | GD 4.2.3 코인 행 | 반영 — "바닥에 붙은 납작한 원판" = P6 기록 |
| CR-FP1 | FP | UX 5.12 · WF-08 | 반영 — 작은 구멍(N-FP01) · Tab 사슬·말풍선만 단계 초점(N-FP02) · 대상 없는 말풍선 = 편집기 열 오른쪽 아래(RB-09) |
| CR-FP5 · RB-10 | FP | UX 6.12 입력 줄 · WF-09 | 반영 — 0.5 s 지킴이 · 바탕 누름 = 연출 끝내기(N-FP03) |
| CR-FP7 · Q-FP1 | FP · D-088 | UX 6.12 버튼·별 기준 · 9.4 표 · WF-09 | 반영 — 「다음으로」 · "n개까지" |
| C 8.5(보류였음) | C · D-087 | UX 9.4 `interact` 행 | 반영 — P4 「상호작용」 유지, 「손 쓰기」 = 사람 확인 대기 → P6 |
| N-M16 · RA-05(보류였음) | M · R-α | — | 확인만 — MS v0.7.7(P4-FS)에 들어감 |
| N-D05(보류였음) | D | — | **보류 그대로** — UX-H02 구역·H07 ΔL* 15는 제안값, Queen 결정·FT 요청 없음 |
| Q-S8 · CR-FS2 | S · FS · FT | TPL 1.4 (가) 행 | 반영 — 시험 도우미 = 도구 래퍼(몸통 0줄)로 합쳐짐 · 원시 나열 유지 |
| CR-I1-1 | I1 · D-087 | TPL LK-T02 행 | 반영 — 제품 고침 들어감(화면 자식 Timer), 예열 지우기 = FT 후속(CR-FP4) |
| CR-FH-6 · CR-FP6 · CR-FT-1·5 | FH · FP · FT | — | 정본 변경 없음 — 선택 사항이거나 코드·시험 몫(결정 없음) |

**셈**(이번 22행): 반영 17 · 확인만 2 · 하지 않음(코드 주석) 1 · 보류 1(N-D05) · 변경 없음 1. 앞 반영표의 보류 5 → 남은 보류 **1**(N-D05).

**코드 쪽 어긋남**: 앞 5절의 셋은 모두 풀렸다(e987980 대조) — ① `coding_editor_screen.gd`에 `create_timer` 0(P4-FP) ② 옛 키 `core.ui.status.unlock.*`·`core.ui.status.hub_*` 0(P4-FH) ③ `tests/support/raw_dir_module_source.gd` = `RawDirModuleSource` 래퍼(P4-FT). **새로 남은 것 1** = 포트 파일 주석(`core/application/ports/module_source_port.gd:16` "DirAccess 금지" — 정본 v0.9.14와 다름, 동작 무관, 소유자 없음). LK-T02 예열은 FT 후속 배정 그대로(어긋남 아님).

| 명령(이번 라운드) | 결과 |
|---|---|
| `git merge main` | Fast-forward → e987980 |
| R1(중간 1회) | 종료 1 — API-USE: 로더 정적 보조 `source_policy`·`is_exported_build`를 "클래스.메서드 + 여는 괄호" 꼴로 씀(정본 코드 블록 미선언) → 괄호 없이 고침 |
| R1 · R2(마지막) | 0 · 0 |
| `extract_planned_tests.py` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
