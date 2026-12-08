# Phase 4 메모 — P4-FS 단계 6 보안 · 로드 경로 (작업자 메모, 정본 아님)

> 지시: Queen → P4-FS(2026-12-09). 기준 커밋 `e6aa807`(`git merge-base --is-ancestor e6aa807 HEAD` 참). 중간에 Queen 추가 지시(D-087) — main `d0d1b3b`
> (P4-FD 병합) `git merge main` 뒤 MODULE_SYSTEM 문장 요청 6건 + RA-05를 같은 판 올림에(이번 라운드 MODULE_SYSTEM = FS 소유).
> 읽은 것: `PHASE4_STEP6_BRIEF.md` 전체 · `PHASE4_STEP2_BRIEF.md` 2·3절 · `PHASE4_REVIEW.md` R-α(RA-01·02·03·05·06·09)·R-β R28 · `docs/_shared/BRIEF.md`
> D-008·8절 B2·D-086·D-087 · `PHASE4_NOTES_{K,H,G,I2,FD}.md` · MODULE_SYSTEM 3.4.9·3.6·6절 · ARCHITECTURE 5.12. 임시 파일 = `build/scratch/FS/`(git 무시).
> **이 일은 보안이다 — GDScript에는 샌드박스가 없어 검사 빈틈 = 실제 코드 실행.**

## 1. 진행 (지적마다 재현 → 고침 → 통과)

| 지적 | 재현(고치기 전) | 고침 | 통과(고친 뒤) | 커밋 |
|---|---|---|---|---|
| **RA-01** `.remap` 옆 파일 | R-α 그대로의 견본 쌍(`tests/fixtures/modules_text/remap_repo` — `remap_ok` 대조 · `remap_script` = 무해한 `intro.gd` + `intro.gd.remap` → 숨김 `.payload.gd` · `remap_scene` = 깨끗한 `hub.tscn` + `.remap` → 숨김 `.evil.tscn`). 하네스: 로더·프로브 스크립트·프로브 씬·검증기 FULL(res·raw)에서 **payload 정적 초기화 실행(표지 파일 생김)**, 검증기 BOOT `loaded` 3/3, C0b `PASS violations=0`. 시험 `test_remap_side_files_and_hidden_payloads_never_load`·`test_remap_hidden_and_linked_files_are_rejected_before_import` = **실패 56**, 표지 2개 | C0b `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK` · G0 `.remap` = `SECURITY_FORBIDDEN_FILE_TYPE`, 숨김 = `FILE_BAD_NAME`, 그 모듈은 FULL 로드 검사 안 함 · `ResModuleSource` 원본 트리 = 원시 나열(숨김·옆 파일 포함) · 로더·프로브 `load()` 전에 `<path>.remap` 확인(원본 트리 = 거부, 내보낸 빌드 = 내보내기 꼴만 — `ModuleRemapRules`) · 로더 숨김 경로 거부 | 같은 시험 **38 통과 · 표지 0**. 하네스: 로더 `remapped` · 프로브 `SECURITY_FORBIDDEN_FILE_TYPE`(load 0) · FULL·BOOT `quarantined` · C0b `FAIL violations=4` · **실제 앱 부팅(릴리스·디버그)** `remap_*` 격리 · 입구 관문(RA-06 시험)도 거부 | `ee5ca6f` |
| **RA-02** 멤버 초기화식 | 견본 `bypass_member_init_{self_call,global_fn,method,var_ref}.gd` S-4 문제 0 · 생성에 600 ms 걸린 훅(가짜 시계)이 경고·`HOOK_TIMEOUT` 없이 불림 — **실패 13** | S-4: 멤버 var 초기화식 = 상수 식만(`rule = member_init`) · HookHost `_open_session`이 로더 `instantiate`(load·new·초기화식)를 `_guard`와 같은 계측 — 500 ms 초과 `HOOK_TIMEOUT` · 오류 `HOOK_RUNTIME_ERROR` · 끔 | **56 통과**(대조 `ok_member_init_constants.gd` 문제 0) · W1 FULL `PASS checks=157` | `fb7737c` |
| **RA-06** 입구 "로드 전" | 견본 `tests/fixtures/modules_text/entry_repo/modules/entry_exec`(릴리스 부팅 B 통과 · 진입 씬 루트 `metadata/boko_load = Resource("…load_victim.gd")` — E-K1)로 월드 진입 → `BOKO_FS_RA06_ENTRY_LOADED` 출력·**표지 생김**(S3가 먼저 로드), 그 뒤 S5 프로브 거부 — 실패 2 | SceneManager `check_hub_entry_before_load`(프로브 — 자기 로드 전 관문 뒤에만 로드)를 S3 `request_async` **앞**, S5는 마커만 | **표지 0 · 프로브 load 0** · `REF_ENTRY_SCENE_FAILED(probe_failed/scene_load_unsafe)` · 월드맵 복귀. 관련 suite **100 통과** | `154dd30` |
| **RA-03** 내보낸 빌드 | **실제 내보낸 릴리스 빌드**(macos 프리셋 `--export-pack` + 공식 릴리스 템플릿 — `tools/module_validator/check_export_hooks.sh`): 고치기 전 트리 `e6aa807` = `EXPORT_HOOK_CHECK RESULT: FAIL reason=fallback_card … loader_failure={code: source_unreadable}` | 로더 원문 정책(원문 있음 = S-4 · 내보낸 빌드 + 원문 없음 + 내보내기 remap = CI 보증 · 그 밖 거부) · 프로브 텍스트 관문 같은 방향(원본 트리에서 원문 없음 = 거부, 빈 글을 통과로 안 셈) · 판별 = `res://project.godot` 없음(PCK = `project.binary`만 — 실측) | 고친 트리 = `PASS reason=hook_played … calls=opening.play,opening.schedule:_scene_two ci_trusted=[…opening_cutscene.gd]`(자막 1·2 표시, 허브 입구 프로브 통과). **U-MS-18 다시 PASS**(`real=PASS fixture=PASS`, 8/8) · 판정 표 시험 | `0b54da1` |
| **RA-09** 숨김 건너뜀 | RA-01 실패 목록의 `needs FILE_BAD_NAME in []` + 견본 `hidden_marker`(모듈 안 `scenes/.gdignore`): 고치기 전 트리 검증기 BOOT·FULL `loaded 경고 0`, C0b PASS | RA-01과 같은 고침(G0 숨김 = `FILE_BAD_NAME` · 원시 나열) | G0 `FILE_BAD_NAME(scenes/.gdignore)` · C0b `HIDDEN_FILE` · 부팅 격리 — **39 통과** | `ee5ca6f` · `4a0270a` |
| **R28**(변이) | 변이(`hook_host.gd:101` 일시정지 시간 빼기 → `pass`)를 넣고 HUB 묶음(`test_hook_host` · `integration/{hooks,explore}` · `unit/presentation/hook_host` · `test_scene_security_flow`) = **45 통과(살아남음)** | 새 시험 `test_tree_pause_time_is_not_hook_time`(실제 트리 일시정지 3 s · 가짜 시계 · 1 s 예약) | 같은 변이 = **실패 2(잡힘)** · 원래 코드 = 통과 | `4c11dc1` |
| **RA-05** | (문서 — Queen 결정: 알려진 한계) | MODULE_SYSTEM 6.4 H-3 알려진 한계 한 줄 | R1 0 | 문서 커밋 |

### 1.1 변이 표 (내 몫 — R28)

| # | 넣은 곳(지금 줄) | 같은 뜻 | 고치기 전 | 고친 뒤 |
|---|---|---|---|---|
| R28 | `presentation/hook_host/hook_host.gd:101`(R-β 때 `:99`) `_pause_offset += maxi(_clock_now() - _paused_at, 0)` → `pass` | 일시정지가 풀리면 그 동안의 시간이 훅 시간에 한꺼번에 흐름 | 살아남음(45 통과) | **잡힘** — `test_tree_pause_time_is_not_hook_time` 실패 2(`the 3 s pause must not flow…` · `only 0.5 s of hook time…`) |

## 2. 만든 것 · 바꾼 것

- `tools/ci/pre_import_check.py`(C0b): ⑤ `REMAP_FILE`(대소문자 무관) · `HIDDEN_FILE`(파일·폴더, 예외 `modules/.gitkeep`) · `SYMLINK`(파일·폴더 — 들어가지 않음).
- `core/application/module/module_validator.gd`: `FORBIDDEN_EXTS += remap` · G0 숨김 마디 = `FILE_BAD_NAME`(`details.hidden`) 후 모듈 파일 목록에서 뺌 · `_Run.unsafe_inventory`(숨김·금지 파일) → FULL F1·F2 안 함.
- `core/infrastructure/module/res_module_source.gd`: `list_files` 숨김 포함 · 원본 트리 = `raw_collect`(DirAccess, 숨김·옆 파일, 깊이 32) · 내보낸 빌드 = `list_directory` · `is_source_tree()`. `tools/module_validator/raw_dir_module_source.gd`도 `raw_collect`.
- `core/domain/module/schema/module_remap_rules.gd`(새 — 텍스트만): `problem(path, remap_text, exported)` · `canonical_target`.
- `core/infrastructure/module/godot_module_probe.gd`: `_file_gate`(숨김 = `FILE_BAD_NAME` · `.remap` = `SECURITY_FORBIDDEN_FILE_TYPE`) — 스크립트 프로브·의존 닫힘 모든 파일 · 원문 없음 = 원본 트리 거부(`REF_SCENE_LOAD_FAILED what=unreadable`)/내보낸 빌드 + 내보내기 remap = 텍스트 관문 생략.
- `presentation/hook_host/module_script_loader.gd`: `FAIL_REMAPPED` · 숨김 경로 `bad_path` · `source_policy` · `is_exported_build` · `get_ci_trusted_paths`.
- `core/domain/module/schema/script_source_scanner.gd`: `_const_init`(멤버 초기화식 상수 식만).
- `presentation/hook_host/hook_host.gd`: 생성 계측 · `get_create_log()`(더한 보조).
- `presentation/app/scene_manager.gd`: `check_hub_entry_before_load`(S3 앞) · `check_hub_entry` = 그것 + 마커(시그니처 그대로).
- `tools/module_validator/check_export_hooks.{gd,sh}`(새 — RA-03 실측 도구, U-MS-18 점검과 같은 길).
- 견본: `tests/fixtures/modules_text/remap_repo/modules/{remap_ok,remap_script,remap_scene,hidden_marker}` · `entry_repo/` · `scripts/bypass_member_init_*.gd`(4) · `ok_member_init_constants.gd`. 모두 `modules_text`(`.gdignore`) 아래 — C2가 payload를 로드하지 않는다(C2는 `.gdignore` 폴더를 건너뜀).
- 시험: `tests/module/test_security.gd` +2 · `tests/unit/tools/test_pre_import_check.gd` +1 · `tests/integration/module/test_hook_host.gd` +2 · `test_scene_security_flow.gd` +1(계획 ID 없음).
- 문서: MODULE_SYSTEM **v0.7.7**(2.1 · 3.4.2 · 3.4.9 · 3.4.11 · 3.6.1 · 3.6.2 ①④⑤ · 6.3 · 6.4 · 9.5 · 10.1 · 0절 E-15 · 12.2 · 12.3 MT-001·005·160·189·194 · 14.1 U-MS-04·18·20 · 변경 이력). **새 검증 코드 없음** — 157·런타임 5·케이스 163 그대로(기존 `FILE_BAD_NAME`·`SECURITY_FORBIDDEN_FILE_TYPE`·`HOOK_*`의 뜻을 넓힘 → 코드 수 표 갱신 불필요).

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-FS)

| # | 무엇 | 왜 |
|---|---|---|
| N-FS01 | 숨김 = 기존 `FILE_BAD_NAME`, `.remap` = 기존 `SECURITY_FORBIDDEN_FILE_TYPE`(새 코드 없음) | 2.1 이름 규칙 정규식이 이미 점 시작을 막고, `.remap`은 "금지 확장자" 그대로 — 코드 수·M6·`--list-codes` 불변 |
| N-FS02 | 내보낸 빌드 판별 = `res://project.godot` 없음(로더·프로브·출처 각자) | `OS.has_feature`는 계층 규칙상 platform 폴더 밖 금지 · 조립 루트는 소유 밖 · PCK에는 `project.binary`만(실측). 시험용 끄기 스위치를 두지 않았다(제품에서 오용될 수 있는 느슨한 길 0) — 판정 함수는 정적 표 시험, 실제 경로는 내보낸 빌드 실측 |
| N-FS03 | 내보낸 빌드의 `.remap`도 **내보내기 꼴만** 받음(파일 전체 `[remap]`·빈 줄·`path=` 한 줄, 대상 `x.gdc` / `res://.godot/exported/<n>/export-<md5>-x.scn\|res`) | 엔진은 첫 `path`를 쓰고 ConfigFile은 마지막을 준다 — 글자 그대로 비교해 두 해석이 갈라질 틈 0 |
| N-FS04 | 심볼릭 링크 = C0b만 위반(`SYMLINK`) · 검증기·로더는 링크를 따라 같은 바이트를 읽음 | 실측: 링크로 생기는 "검사 글 ≠ 로드 글"은 C0b(os.walk가 링크 폴더를 안 따라감)뿐 — 검증기·로더는 링크 대상 글을 S-4로 거부했다 |
| N-FS05 | 생성 계측은 `_call_log`가 아니라 `get_create_log()` | 기존 시험이 호출 기록을 순서·개수로 단언(MT-080 등) — 섞으면 남의 시험 뜻이 바뀐다 |
| N-FS06 | RA-06 실패 사유 = `probe_failed`(프로브 로드 전 관문 `scene_load_unsafe`) | 예전엔 S5 프로브가 같은 씬을 이미 로드된 채 보고 `scene_rules`였다 — 이제 로드 전에 멈추므로 관문 사유가 나온다 |
| N-FS07 | `.import` 옆 파일 규칙은 바꾸지 않음 | 실측: `x.gd.import`·`hub.tscn.import`의 `[remap] path=`는 로드를 돌리지 못했다(표지 0) · C0b `IMPORT_SCRIPT`가 이미 거부 |

## 4. R-α가 못 해 본 변형 — 결과 (`build/scratch/FS/var_{before,after}.log`, 견본은 스크래치 — 막힌 것 중 셋은 커밋 시험에도)

| 변형 | 고치기 전 | 고친 뒤 |
|---|---|---|
| 대소문자 `intro.gd.REMAP`(macOS 기본 FS는 대소문자 무시 — 엔진이 따른다) | **뚫림** — 로더 payload 실행, FULL PASS, C0b PASS | 로더 `remapped` · G0 `FILE_BAD_NAME`+`SECURITY_FORBIDDEN_FILE_TYPE` · C0b `REMAP_FILE`(커밋 시험) |
| 폴더째 숨김 `scripts/.cache/payload.gd` + remap | **뚫림** | `remapped` · G0 `FILE_BAD_NAME(scripts/.cache)` · C0b `HIDDEN_FILE`(커밋 시험) |
| 숨김 아닌 모듈 **밖** 대상(remap → `res://…/outside/payload_out.gd`) | **뚫림** — 숨김이 없어도 된다 | `remapped` · G0 `.remap` 금지 |
| 자산 remap `thumbnail.png.remap` → 숨김 `.evil.tres`(내장 스크립트) | **뚫림**(무엇이든 썸네일을 로드하면 실행) | G0·C0b가 모듈을 격리 → 제품은 그 썸네일을 로드하지 않음(엔진 직접 `load()`는 여전히 실행 — 모듈 격리가 방어선) |
| 심볼릭 링크 폴더 `scripts` → 모듈 밖(그 안 `static`) | **C0b 뚫림**(os.walk가 안 따라감 → C2가 로드했을 것) · 검증기·로더는 S-4로 거부 | C0b `SYMLINK`(커밋 시험 — 링크 폴더·파일) |
| 심볼릭 링크 파일 `intro.gd` → 숨김 payload | 막힘(C0b·S-4가 링크 대상 글을 읽음) | 더해서 `HIDDEN_FILE`·`SYMLINK` |
| 스크립트 옆 `.import`(`intro.gd.import` `[remap] path=` → payload) | 막힘 — 엔진이 돌리지 않음(표지 0), C0b `IMPORT_SCRIPT` | 그대로 + 숨김 payload `FILE_BAD_NAME` |
| 씬 옆 `.import`(`hub.tscn.import` → `.evil.tscn`) | 막힘 — 엔진이 돌리지 않음(표지 0) | 그대로 + 숨김 `FILE_BAD_NAME` |
| 내보낸 빌드 `.remap` 꼴 흉내(path 두 줄 · 다른 키 · 다른 이름 · 짧은 md5 · `.res`/`.scn` 바꿈 · 숫자 아닌 폴더 · png) | — | `ModuleRemapRules` 모두 거부(커밋 판정 표 시험) |
| 멤버 초기화식 변형(전역 함수 · 값 타입 메서드 · var 참조) | 통과 | `member_init` 거부(커밋 견본) |

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor e6aa807 HEAD` | 참 |
| `build/scratch/FS/exp/ra01_run.sh`(고치기 전 / 뒤) | 위 1절 RA-01 행(로그 `build/scratch/FS/ra01_{before,after}.log`) |
| `tools/ci/run_tests.sh --add test_security --add test_pre_import_check`(고치기 전) | `38 test cases | 56 failures` · 표지 2 → (뒤) `38 | 0 failures` |
| `run_tests.sh … test_security · test_hook_host`(RA-02 고치기 전 스캐너) | `38 | 13 failures` → (뒤 + hooks·scene_security) `56 | 0` |
| `run_tests.sh … test_scene_security_flow`(RA-06 고치기 전) | `4 | 2 failures` + `BOKO_FS_RA06_ENTRY_LOADED` → (뒤, module·scene·explore·ES 묶음) `100 | 0` |
| `run_tests.sh --add tests/module --add unit/infrastructure/module --add unit/application/module --add integration/module --add integration/hooks --add test_module_cli` | `167 | 0`(RA-01 회귀) |
| `tools/development/build_windows_bench.sh --step fetch` · `--step verify` | `PASS fetched` · `sha512 match=true` |
| `tools/module_validator/check_export_hooks.sh --project <e6aa807 사본>` | `EXPORT_HOOK_CHECK RESULT: FAIL reason=fallback_card … source_unreadable` |
| `tools/module_validator/check_export_hooks.sh` | `EXPORT_HOOK_CHECK RESULT: PASS reason=hook_played … opening.play,opening.schedule:_scene_two` (끝에 엔진 `7 resources still in use at exit` — 컷신 도중 quit, 판정 무관) |
| `tools/development/check_export_uids.sh --out build/scratch/FS/uid_check` | `U_MS_18 RESULT: PASS real=PASS fixture=PASS`(8/8) |
| `--export-pack macos …zip` 목록 | 모듈 = `scripts/opening_cutscene.gdc` + `.gd.remap`(→ 같은 폴더 `.gdc`) · 허브 씬 `.tscn.remap`(→ `.godot/exported/<숫자>/` 아래 바이너리 씬) · 숨김 0 · `project.binary`만 |
| 고치기 전 트리 검증기 CLI(BOOT·FULL)·C0b on `remap_repo`(hidden_marker 포함) | 4/4 `loaded`(FULL은 payload 실행) · C0b PASS |
| `tools/ci/check_modules.sh --all --profile full` | `PASS … stages_solved=12 checks=157` |
| `tools/ci/check_layers.sh` | `PASS violations=0` |
| `python3 docs/_shared/review/r1/run_all.py` · `r2` | 7절 |
| `tools/ci/run_ci.sh --phase 4` | 7절 |
| 커밋마다 더한 줄의 `/Users/`·`/Volumes/`·`/private/` | 0 |

- Mock 구분: R28·RA-02 시험 = 가짜 시계(FakeClock)·이 suite의 엔진 오류 셈·가짜 로더(HookFakeLoader 상속 — 생성 지연·오류 흉내). 그 밖(스캐너·검증기·프로브·로더·`ResModuleSource`·실제 앱 셸 부팅·SceneManager·하위 프로세스 C0b·내보낸 빌드)은 실물.

## 6. 변경 요청 · Queen 결정 요청

- **Q-FS1(Queen)**: 숨김 거부의 부작용 — macOS Finder가 `modules/<id>/`를 열면 `.DS_Store`(gitignore 대상)가 생기고, 그 개발 기계의 디버그·릴리스 부팅이 그 모듈을 **격리**한다(`FILE_BAD_NAME`), C0b도 FAIL. 깨끗한 CI 체크아웃에는 없다. 결정대로 예외 없이 두었다. 보안상 `.DS_Store`는 엔진이 리소스로 로드하지 못해(로더 없음) 정확히 그 이름 하나만 G0·C0b에서 경고로 낮춰도 RA-01 길은 열리지 않는다 — 유지/예외 결정 요청.
- **CR-FS1(P4-FD/Queen — ARCHITECTURE)**: §5.5 `ModuleSourcePort.list_files` 주석("DirAccess 금지")을 "원본 트리 = 원시 나열(숨김·옆 파일 포함), 내보낸 빌드 = `list_directory`"로 · §7.4 S3/S5(입구 관문이 S3 **앞** — `check_hub_entry_before_load`) · §5.14.3 SceneManager 보조 `check_hub_entry_before_load` · §5.12.4 HookHost 보조 `get_create_log`·로더 보조(`is_exported_build`·`source_policy`·`get_ci_trusted_paths`·실패 코드 `remapped`) · §5.12.3 S-4 멤버 초기화식 규칙. 포트 파일 `core/application/ports/module_source_port.gd`의 같은 주석 한 줄(소유자 없음 — Queen).
- **CR-FS2(P4-FT — Q-S8 합치기)**: `tests/support/raw_dir_module_source.gd`를 `tools/module_validator/raw_dir_module_source.gd`와 합칠 때 **숨김 포함 나열**(`ResModuleSource.raw_collect`)을 유지해 달라 — 시험 도우미가 숨김을 건너뛰면 RA-09 시험 공백이 다시 생긴다.
- **CR-FS3(P4-FD — TEST_PLAN)**: §4.1 C0b 행에 새 위반 코드 `REMAP_FILE`·`HIDDEN_FILE`·`SYMLINK` 한 줄(정본 = MODULE_SYSTEM 9.5 v0.7.7).
- C2(`tools/ci/check_scripts.gd`, 소유자 없음)는 `.remap`을 따라 로드하지만 C0b FAIL이면 파이프라인이 C1 전에 멈추므로(`ci_pipeline.py` — 실측 코드) 고치지 않았다.

## 6.1 Queen Q-FS1 결정(2026-12-09 — BRIEF 번호는 Queen이 붙임) 반영 — 병합 `cafd2fe` 뒤(`git merge --ff-only main`)

- 결정: 숨김 이름의 유일한 예외 = **정확히 `.DS_Store`인 파일** — 조용히 건너뜀(문제·경고 0). 대소문자 변형·`._*`·그 이름의 폴더·`.gdignore` 거부 유지, `.remap` 그대로.
- 재현(바꾸기 전): `remap_ok`에 `.DS_Store` 둘 → 검증기 BOOT `quarantined`(`FILE_BAD_NAME` ×2) · C0b `HIDDEN_FILE` ×2(FAIL).
- 고침: 한 줄 규칙 `ModuleRemapRules.IGNORED_OS_FILE`·`has_hidden_segment`·`is_ignored_os_file` — 검증기 G0(나열에서 조용히 뺌) · `ResModuleSource` 원시 나열·`list_directory` 나열 ·
  훅 로더 경로 · 프로브 관문이 같은 함수. C0b는 같은 상수 `IGNORED_OS_FILE`(시험이 두 값 대조), 링크는 이름과 무관하게 `SYMLINK`.
- 시험: `test_security.gd` `test_ds_store_is_the_only_ignored_hidden_name`(① `.DS_Store` 3개 = remap_ok 부팅 릴리스·디버그·FULL 오류 0·그 파일 문제 0 · 실제 앱 부팅 `loaded` + 허브 진입 ② `.DS_store`·`._hub.tscn` = `FILE_BAD_NAME` ③ 그 안의 GDScript 글 = 표지 0, 엔진 `ResourceLoader.exists`(타입 힌트 GDScript 포함) false) ·
  `test_pre_import_check.gd` `test_ds_store_file_is_the_only_hidden_name_skipped`(C0b PASS 위반·경고 0 / 거부 3). `.DS_Store`는 `.gitignore` 대상·macOS FS 대소문자 무시라 견본을 커밋하지 않고 시험이 만들고 지운다(after_test에서도).
  결과 `51 test cases | 0 failures` · 표지 0 · 남은 숨김 파일 0 · `check_layers` PASS · 저장소 C0b PASS.
- MODULE_SYSTEM **v0.7.8**(2.1 이름 규칙 한 줄 · 변경 이력).
- CI run **`20261208T171815Z-4fbc097-57fp`**(`--phase 4`, 깨끗한 트리): C6 `1435 test cases | 0 failures` · 필수 645 실행·통과(missing 0 · failed 0) · PENDING 0 · PI(`violations=0 warnings=0`)·L1·M1~M7·S1·G1 PASS · 남은 판정 = R3 창 모드 9뿐. R1·R2 0.

## 7. 검증

- 1회차 run `20261208T163757Z-a278515-l3qi`: `FAIL failed_checks=4`(V2·V5·L1·R3) — 원인 하나 = 새 도구 `check_export_hooks.gd:75`의 `get_tree().root`(계층 규칙 R-3) → LC-T14 등 C6 실패 2. 고침 `aa904e6`(Autoload 부모에서 찾음 · `check_layers` PASS · 내보낸 빌드 실측 다시 PASS).
- **끝 run `20261208T165542Z-aa904e6-71dd`**(`--phase 4`, 깨끗한 트리 — G1 `dirty=False`): `CI_VERDICT RESULT: FAIL failed_checks=1` = **R3 `not_executed=9 failed=0`(창 모드 9뿐)**. C6 `1406 test cases | 0 errors | 0 failures | 0 orphans` · `required_tests.json` failed = [] · **R1 `required=645 missing=0`** · C6 로그 `PENDING` 0 · M1~M7·S1 PASS(W1 FULL `stages_solved=12`) · V3·V6·V11·PI(`violations=0 files=27`)·L1·T1·R4(656)·G1 PASS. 기존 P1~P3 testcase 깨짐 0.
- 문서: `python3 docs/_shared/review/r1/run_all.py` = 0(`R1 ALL PASS`) · r2 = 0(`r2/out` 변경 없음) · `extract_planned_tests.py` `total=656 r4=pass`.
- 이 메모 갱신 커밋은 문서만(코드 불변 — 위 run이 마지막 코드 상태).
