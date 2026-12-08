# Phase 4 메모 — P4-M 검증기 FULL · StageSolutionChecker · 모듈 검증 CLI (작업자 메모, 정본 아님)

> **병합 가능 지점**: `6f657c3`(가지 `worktree-agent-aef478e4ed8d45406` — CLI·FULL F1~F4·StageSolutionChecker·SOLVE_CASE·G0/G7/G9/G10·CR-T1 7건·MT 43개. 깨끗한 트리 CI run `20261208T104753Z-6f657c3-jgn8`: M1~M7·S1 PASS, failed 0). **W1 FULL PASS의 남은 전제 = P4-A StarRater · P4-K GodotModuleProbe·inspect_scene**(§5) — 병합 순서(A·K → M → C)대로면 M 병합 때 풀린다.
>
> 지시: Queen → P4-M(2026-12-08, 계획 ID 46 — PHASE4_PLAN 부록 A M 행). 읽은 것: `PHASE4_STEP2_BRIEF.md` §1~§3·§4.5, `PHASE4_PLAN.md`
> (부록 A·B-2·C E-6·E-10·Q-P4-7·Q-P4-13), `BRIEF.md` D-071~D-076·§8, `PHASE4_SURVEY_TESTS.md` D-2·D-3, MODULE_SYSTEM §2.2·§3·§5·§9·§12,
> TEST_PLAN §2.2 X2·§4.1 C5·C7·§4.2, `tools/ci/judge_ci.py`(M1~M7·S1), `PHASE4_NOTES_S.md`, `PHASE4_NOTES_T.md`(CR-T1).
> 기준 커밋 `3b6eeb0`(`git merge-base --is-ancestor 3b6eeb0 HEAD` 참). 단계 2 중 main(P4-W·P4-T 병합 4faf540·cd40b33)을 병합했다.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| ① 검증기 FULL F1~F4 · StageSolutionChecker · CLI · 표식 줄 | 완료 | C5 `check_modules.sh --all --profile full` → main(모듈 0) M1~M7 PASS `checks=157` · S1 PASS. 견본 FULL 결과 §4 |
| ② E-6 SOLVE_CASE 셈 | 완료 | `test_reference_solutions.gd`(MT-120·TP-SOLVE) · `check_solvability.py`(C6 로그 셈 + `--selftest` 5사례 — 변이 확인) · 문구(TEST_PLAN §2.2 X2·§4.1 C7·§4.2 S1·ID-3, MODULE_SYSTEM §3.7) |
| ③ G0·G7·G9·G10 연결·validate_set·WorldRegistry P4 질의·CoreCatalogIndex | 완료 | `get_cosmetic`·`get_achievement` 색인은 값 객체 `from_dict`(P4-A 소유 — 지금 스텁)를 부른다(CR-M3) |
| CR-T1(P4-T 검증기 대기 7건) | 완료 | 7건 `PENDING_NOW_MATCHES` → 표 3개 `pending` 키 지움(c277003) |
| ④ MT 시험 · MT-160~162 · U-MS-19 | 거의 | 배정 46 중 **45 통과**(MT-152·153은 P4-A 병합 뒤 §7). 남은 1 = MT-194(P4-D `strip_module_uids.py`·P4-K `inspect_scene` uid). MT-160~162는 앞당김(P5 ID) |

## 2. 만든 것 · 바꾼 것 (요약)

- `core/application/module/`: `module_validator.gd`(G0·G5 보충·G6 보충·G7·G9·G10·F1~F4·`validate_set`·U-MS-19·I-8 계수에서 로드 검사 엔진 오류 빼기) ·
  `stage_solution_checker.gd`(F3 — §3.7 ①~⑥) · `module_codes.gd`(새 — §3.4 코드 표 사본 157 + 런타임 5, `checks` 셈·`--list-codes`) ·
  `core_catalog_reader.gd`(새) · `module_asset_stats.gd`(새 — N-M04) · `validation_options.gd`(`resolves_text_checks`·`is_full`·`asset_stats`) ·
  `module_record.gd`(`solved_stages`) · `module_service.gd`(`validate_set` 호출 · 보고 `mode`) · `module_service_options.gd`(`report_mode`)
- `core/domain/`: `common/core_catalog_index.gd`(필드·질의 — CR-S3) · `module/schema/stage_rules.gd`(새 — G7) · `module/world_definition.gd`(`definitions_of`)
- `tools/module_validator/`: `validate_modules.gd`(CLI) · `raw_dir_module_source.gd`(`RawDirModuleSource`) · `file_asset_stats.gd`
- `tools/ci/check_solvability.py`(E-6) · 문서 MODULE_SYSTEM v0.7.5 · TEST_PLAN v0.7.12
- 견본: `valid/alpha_world`·`beta_world` 스테이지를 G7 정본 꼴로(액터 `start` · `goals.list` · 힌트 1 · 3별 기준 해답 — 보드·par·팔레트 그대로) ·
  `p3_engine/engine_lab` s03 `expect.commands_executed` 7 → 6(제품 엔진 실측 — 해답이 명령 6개) · s08 `learning.level` 1 → 5(팔레트에 L2·L3·L5 블록) ·
  `solvability/selftest/`(check_solvability 자기 시험 5사례) · 표 `structure_cases/stage_cases.json`(22사례)·`locale_cases/locale_cases.json`(12)·
  `solvability/solvability_cases.json`(12)
- 시험(계획 ID 43): `tests/module/test_module_loading.gd`(MT-001~004·007·009 — 002·007 = P4 변형, 원형 P5) · `test_solvability.gd`(MT-110..118 표 + MT-119
  FlakyHeadlessRunner) · `test_reference_solutions.gd`(MT-120·TP-SOLVE) · `test_locale_completeness.gd`(MT-130..137) · `test_stage_structure.gd`
  (MT-140..149 + presets tile_style 일치 — Q-S10) · `test_isolation_report.gd`(MT-151·154·157·158 + 코드 표 = 문서 = 구현) ·
  `tests/integration/module/test_module_discovery.gd`(MT-005·006·008·046 — 006 = P4 변형) · `tests/unit/tools/test_module_cli.gd`(MT-160~162 앞당김 +
  check_solvability 자기 시험 + `--list-codes`). 공용: `tests/module/module_test_kit.gd`(실물 Core 데이터 조립) · `module_case_runner.gd`(표 구동)

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-M)

- **N-M01 `checks`의 뜻**: 표식 줄 `checks` = 코드 표(`ModuleCodes` — §3.4 사본)에서 이번 실행이 켠 코드 수. 단계 B 언제나 · B* 텍스트 검사 · F는 FULL에서(F3 9개는 풀이 실행, 로드 검사 7개는 probe, 예산 3개는 크기 출처가 있을 때). 표의 모든 코드가 실제로 낼 수 있는지는 시험이 본다(④ 진행 중).
- **N-M02 결정성 이벤트 열**: 제품 HeadlessRunner는 이벤트를 밖으로 내지 않는다 → 검사기가 HeadlessRunner를 상속한 내부 실행기로 받은 runner의 `_make_world(stage)`(문서화된 상속 지점)에서 월드를 받아 감싸 이벤트를 받아 적는다. 비교 = 이벤트 열 + `RunReport.to_dict()`(`duration_ms` 제외). 제품 코드·대역 변경 없음. MODULE_SYSTEM §3.7에 적음.
- **N-M03 F3는 G7 오류가 없는 스테이지만**(구조가 틀리면 해답 실행은 연쇄 실패라서). F1·F2는 G10 텍스트 보안 오류가 없는 builtin 씬·스크립트만(P-9).
- **N-M04 자산 예산 크기 출처**: `ModuleSourcePort`에 크기 질의가 없고 바이너리를 `read_text`로 읽으면 UTF-8 해석 오류가 난다 → `ValidationOptions.asset_stats: ModuleAssetStats`(application 기반 클래스, 기본 "모름")를 두고 CLI가 `FileAssetStats`(PNG IHDR 머리)를 넣는다. 부팅·대부분의 시험은 null = 생략. 정본 포트에 넣을지는 Queen 결정 요청 Q-M1.
- **N-M05 씬 의존 판정 자리**: `ModuleSourcePort.inspect_scene()`(P4-K)은 사실(`dependencies`·`dependency_refs {uid, path, resolved}`)만, 판정(UID_MISMATCH·HAS_SCRIPT·EXTERNAL_DEPENDENCY·DEPENDENCY_MISSING)은 검증기가 한다. `resolved` = uid를 푼 경로(못 풀었거나 uid가 없으면 ""), `path`가 `uid://`로 시작하면 언제나 UID_MISMATCH. `inspect_scene`이 `error`를 주면(지금 제품 = not_implemented) 의존 판정을 건너뛴다. 텍스트 규칙은 검증기가 `SceneTextScanner.scan`을 직접 부르고, `rule_issues`에 같은 문제가 있으면 한 번만 넣는다(코드·파일·json_path·메시지 같음). → P4-K에 알림(§6 변경 요청 CR-M2).
- **N-M06 G9는 `core_catalogs`가 있을 때만**: 인수 null(단위 시험 — P1 견본이 로케일 키를 다 갖지 않음)이면 P1 범위 그대로. 조립 루트가 색인을 넣으면 부팅에서도 돈다(CR-M1).
- **N-M07 도달성(WORLD_UNREACHABLE_CONTENT)은 그 모듈에 오류가 없을 때만** — 잠금 참조 오류(REF_UNKNOWN_ID)의 연쇄 판정을 피한다. 판정 = 자기 모듈 대상 조건만(다른 모듈·XP·전체 별 = 충족), 미션 잠금이 그 스테이지도 잠근다.
- **N-M08 CLI `--baseline` 미지원**: `boko.module_report`에 `stage_list`가 없어 비교 재료가 없다 → 사용법 오류(종료 2)로 "미지원"을 밝힌다. CLI `--module`은 필수 의존을 함께 읽는다(부팅 개발 런처와 같은 길). CLI `is_debug_build = true`(언제나 편집기 실행 파일).
- **N-M09 U-MS-19 생략 줄**: 파일당 처음 200개 + 경고 1줄(코드 = 그 파일 201번째 문제 코드, 심각도 warning, `details.omitted`). 이 결정이 P1 시험 `test_validation_time_grows_linearly_with_lexical_issues`(무소유 — `tests/unit/application/module/`)의 "중복 키 n−1개 기록" 단언과 부딪혀 그 단언만 "오류 200 + 생략 수 n−201"로 고쳤다(시간 선형 단언 그대로). **소유 밖 수정 — Queen 확인 요청 Q-M2**.
- **N-M10 견본 정정**: `valid/*`(내 소유) 스테이지가 P1 뼈대 꼴(액터 `cell`·목표 `all`·힌트·해답 0)이라 실제 부팅(조립 루트 검증기 = 메커닉·블록 있음)에서 G7로 격리된다 → 정본 꼴로 채움. `engine_lab`의 두 값도 F3·G7이 잡은 실제 어긋남.
- **N-M11 MT-045 "배경 씬" 등 CR-T1 견본 꼴**은 P4-T가 만든 대역(`InMemoryModuleSource.scene_inspections`·`FakeModuleProbe`)을 그대로 읽는 구현으로 맞췄다.
- **N-M12 견본 자리**: 기준 견본 = P4-T의 `manifest_cases/sky_garden_min`을 그대로 읽어 쓴다(정본 §12.2 `base/sky_garden_min`을 따로 만들지 않음 — Q-T1을 따른다). MT-003의 `gamma_world`는 `valid/`에 디렉터리를 더하지 않고 메모리에서 beta 사본으로 만든다(`valid/`를 세는 기존 시험 `test_module_boot_fixtures`가 2개를 단언). MT-009의 `mechanic_zoo/zoo` 대신 같은 뜻의 P3 견본 `p3_engine/engine_lab`(메커닉 18종·구름 발판 wait 해답)을 쓴다. 표 시험 구동 = P4-T 구동기의 `build_sources`·`match_record`를 preload해 쓰고 검증기만 실물 Core 카탈로그·F3로 바꾼 `tests/module/module_case_runner.gd`.
- **N-M13 외부 전제 대기 표시(pending)**: StarRater(P4-A) 병합 전 별 대조에 기대는 사례(MT-110·112, MT-001·002·009의 F3 별 부분)는 P4-T와 같은 `pending` 줄로 남긴다(대조 실패를 통과로 세지 않고 줄로 보인다 — 게이트 전 0).

- **N-M14 G0의 res 출처 한계**: 제품 `ResModuleSource.list_files`(ResourceLoader.list_directory — 내보낸 빌드 호환, A1)는 **리소스로 인식되는 파일만** 준다(json·tscn·tres·png·gd 등 — `.import`·`.uid`·`.md`·`.sh`·`.py`는 안 나온다). 그래서 res 출처의 G0는 리소스 파일에 대해서만 이름·자리·금지 규칙을 본다. 리소스가 아닌 금지 파일(`.sh`·`.py`·`.dll` 등)은 `--source raw`(RawDirModuleSource — DirAccess) CLI와 CI C0b `pre_import_check.py`(P4-K)가 본다. 정본 §2.1 "list_files() 결과에 적용" 그대로.
- **N-M15 소유 밖 수정 2건(Queen 확인 요청 Q-M3)**: ① `tests/performance/fixtures/modules/perf_worst/stages/s01.json`(P4-D 소유, D 끝남) — G7이 켜지자 실제 부팅에서 격리돼 `test_bench_runner_smoke`(P3 시험)가 깨졌다. 정본 꼴로 세 곳만: `learning.level` 1 → 5(팔레트 L2~L5 블록), 구름 `cloud_5` `solid_ticks` 2 → 1(period 2 — 늘 있는 퇴화 발판), 연료 규칙 `resource_rules.fuel` + 액터 `resources.fuel` 99(fuel_cell 8개). 보드·엔티티 수·프로그램 그대로(최악 부하 뜻 불변). ② N-M09의 P1 시험 한 단언.

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/check_modules.sh --all --profile full --out …`(모듈 0 — 지금 main) | `MODULE_VALIDATOR RESULT: PASS modules=0 … stages_solved=0 checks=157`, 종료 0 |
| `check_modules.sh --module res://tests/fixtures/modules/p3_engine/engine_lab --trust builtin`(FULL) | 견본 정정 뒤 남은 오류 = `STAGE_SOLUTION_STARS_MISMATCH`(StarRater 스텁 — P4-A) · `REF_SCENE_LOAD_FAILED`(GodotModuleProbe 스텁 — P4-K) · 경고 `SIZE_THUMBNAIL`(견본 1×1) |
| `check_modules.sh --root res://tests/fixtures/modules/valid --trust builtin`(FULL) | 같은 두 종류만(StarRater·probe 스텁) |
| `python3 -I tools/ci/check_solvability.py --selftest tests/fixtures/modules/solvability/selftest` | `SOLVABILITY SELFTEST RESULT: PASS cases=5 failed=0` |
| `tools/ci/run_tests.sh … --add res://tests/module`(main 병합 뒤 — P4-T 시험 포함) | 7 testcase 0 실패, CR-T1 7건 `PENDING_NOW_MATCHES` |
| `tools/ci/run_ci.sh --phase 4`(b1a57ab+병합, 고치는 중) | run `20261208T102821Z-c277003-196k` — L1 위반 5(R-4 RegEx·var_to_str, R-16 OS.is_debug_build — 고침) · C6 실패 2: `test_bench_runner_smoke`(perf_worst 견본이 G7로 격리 — N-M15 ①) · `test_strict_json_scanner` 선형 시간(벽시계 — 따로 다시 돌려 통과, 부하) |
| 표 시험 변이 확인: `stage_cases.json`의 MT-142 기대 코드를 바꿔 돌림 → 되돌림 | 그 사례만 `missing issue` 실패(failures=1) — 표 구동기가 실제로 대조한다(값 타입 PackedStringArray 복사 버그를 이때 잡아 고침) |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `6f657c3`, 깨끗한 트리)** | run **`20261208T104753Z-6f657c3-jgn8`** — `CI_VERDICT RESULT: FAIL failed_checks=2` = R1(`missing=113` — 다른 작업자 ID + 내 MT-152·153·194) · R3(`not_executed=9 failed=0` — 창 모드 9개). **M1~M7 PASS(`checks=157`) · S1 PASS · R5 PASS** · V3 `files=511 errors=0` · V6 `xml=1135 static=1135` · V11 PASS · L1 `violations=0 files=548` · T1·PI PASS · G1 `dirty=False`. 내 배정 46 중 43 통과, `not_executed`·`failed`에 없음 |
| `python3 docs/_shared/review/r1/run_all.py` · `r2/run_all.py` · `extract_planned_tests.py` | 0 · 0(`r2/out` 변경 없음) · `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |

## 5. 외부 전제 (게이트 W1 FULL PASS에 필요한 남의 몫)

- **아직 없는 내 ID 3개**: MT-152(저장 왕복·resting 카드 — WorldManager P4 카드, P4-A) · MT-153(간주 규칙 — UnlockEvaluator, P4-A. 검증기 쪽 `REF_UNLOCK_TARGET_MISSING` 경고는 구현됨) · MT-194(`strip_module_uids.py` — CR-M4, uid 풀기 — P4-K). 전제가 main에 들어오면 이어서 만든다.
- **pending 줄(게이트 전 0)**: MT-110·112·114b(표) · MT-001·002·009의 F3 별 부분 — StarRater. MT-008은 정본 견본 `valid_hooks/hook_demo`(P4-K) 병합 뒤 그 견본으로 바꾼다(지금 = 기준 견본 + 훅 3종 선언 + FakeModuleProbe). 코드 표 시험의 `MT_CODES pending(P4-K scanners)` 7코드도 K 병합 뒤 0.

- **StarRater**(P4-A — `core/domain/stage/star_rater.gd` 지금 0 반환): F3의 별 대조가 이것을 부른다(§3.7 ④). 병합 순서상 A가 먼저라 M 병합 때 풀린다.
- **GodotModuleProbe · ResModuleSource.inspect_scene**(P4-K — 지금 not_implemented): F1 씬 로드·마커, F2 훅 스크립트, 씬 의존 판정. 스텁이면 F1이 `REF_SCENE_LOAD_FAILED`를 낸다(통과로 보이지 않게 — 정직).

## 6. 변경 요청 · Queen 결정 요청

- **CR-M1 → P4-A(조립 루트 소유)**: `composition_root.gd`의 ModuleValidator 넷째 인수를 `CoreCatalogReader.read(s.core_data, s.presets)["index"]`로(지금 null). 넣으면 부팅에서도 G9·presets 대조가 돈다 — 그때 `InMemoryModuleSource.add_module`(tests/support — A 소유) 견본의 로케일에 참조 키를 다 넣어야 기존 시험이 깨지지 않는다(world.name 말고도 description·npc·mission·obj·stage 제목·설명).
- **CR-M2 → P4-K**: N-M05 꼴(`dependency_refs` 키 `uid`·`path`·`resolved`, 판정은 검증기)로 `inspect_scene`을 채워 주길. 다르게 정했으면 메모로 알려 주면 검증기를 맞춘다.
- **CR-M3 → P4-A**: `CosmeticDefinition.from_dict`·`AchievementDefinition.from_dict`(지금 not_implemented) — WorldRegistry `get_cosmetic`·`get_achievement` 색인이 이것을 부른다(구현 후 내가 색인을 켠다).
- **CR-M4 → P4-D**: MT-194(모듈 폴더 복사 uid)에 필요한 `tools/development/strip_module_uids.py`(MODULE_SYSTEM §10.1 1-b)가 없다.
- **Q-M1**: N-M04(자산 예산 크기 출처를 `ValidationOptions`에 둔 것)를 정본 포트(ModuleSourcePort `file_size` 등)로 옮길지.
- **Q-M2**: N-M09 무소유 P1 시험 한 단언 수정 승인.
- **Q-M3**: N-M15 ① P4-D 견본 perf_worst 정본 꼴 정정 승인.

## 7. main 병합 뒤(P4-D·P4-A·P4-C — ae1325a) 이어서

- main에 P4-A(StarRater·UnlockEvaluator·WorldManager P4 카드)와 P4-C(`modules/adventure_island`)가 들어와 병합했다(ae1325a, 충돌 0).
- **W1 FULL**: `check_modules.sh --all --profile full` → `[adventure_island] … stages_solved=12`, 오류 = `REF_SCENE_LOAD_FAILED scenes/hub.tscn` **하나**(GodotModuleProbe 스텁 — P4-K), 경고 6 = `LOC_UNUSED_KEY adventure_island.cutscene.opening.1~6`(오프닝 컷신 스크립트가 단계 3 P4-H 몫이라 아직 참조 없음 — 스크립트가 들어오면 훅 소스 리터럴로 참조된다). 즉 **K의 probe가 병합되면 W1 FULL PASS**가 되는 상태.
- `test_reference_solutions.gd`: `SOLVE_CASE adventure_island.s01~s12 PASS` 12줄.
- StarRater 대기 표시 지움: MT-110·112·114b `PENDING_NOW_MATCHES` 확인 → 표에서 뺌, MT-001·002·009의 별 부분도 엄격하게(a51f691).
- **MT-152·153 구현**(제품 WorldManager·UnlockEvaluator·SaveData): 배정 46 중 **45**. 남은 것 = MT-194(CR-M4 `strip_module_uids.py` + P4-K uid 풀기).
- **CI(커밋 `a51f691`, 깨끗한 트리)** run **`20261208T110001Z-a51f691-sj9t`** — `CI_VERDICT RESULT: FAIL failed_checks=5` = **M2·M3·M5**(W1 FULL 오류 1 = `REF_SCENE_LOAD_FAILED` — GodotModuleProbe 스텁, P4-K) · R1(`missing=64` — 다른 작업자 ID + 내 MT-194) · R3(창 모드 9). **M1·M4·M6·M7 PASS(`stages_solved=12 checks=157`) · S1 PASS(12 = 12 = 12)** · V6 `xml=1215 static=1215` · L1 `violations=0 files=569` · G1 깨끗 · `failed` 0. 내 배정 46 중 45 통과(남은 MT-194).
