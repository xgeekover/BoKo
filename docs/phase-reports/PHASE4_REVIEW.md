# Phase 4 반박 검토 결과 (단계 5 — R-α · R-β, 기준 커밋 a6f300a)

> Queen이 두 검토자의 결과 파일을 그대로 옮겼다(2026-12-08). 처리 결정은 `docs/_shared/BRIEF.md` D-086과 단계 6 브리프가 정본이다. 검토자는 코드·문서를 고치지 않았다(R-β는 변이를 worktree에서 잠시 넣고 되돌림 — 끝에 `git status` 깨끗).

### Phase 4 반박 검토 R-α — 정확성 · 계약 · 보안 (검토 기준 `a6f300a`)

- 검토자: R-α(읽기 전용). 작업 트리 = `a6f300a`, 깨끗함(코드·문서 수정 0). 확인용 파일은 모두 `build/scratch/ra/`(gitignore — 그대로 둠).
- Godot 4.7.2 headless, 격리 HOME `build/scratch/ra/home`. 먼저 `pre_import_check.py`(PASS) → `--import` → 아래 실험.
- 심각도: **important** = 이번 Phase 결함 / **pre_existing** = 이전 Phase부터 / **nit** = 작은 것·문구. 확신이 없으면 "unverified".

### 요약

| ID | 심각도 | 한 줄 |
|---|---|---|
| RA-01 | important | `.remap` 옆 파일로 텍스트 검사한 파일과 실제로 `load()`되는 파일이 달라진다 — S-4·C0b·검증기 FULL·훅 로더·입구 probe 모두 PASS인데 임의 GDScript가 실행됨(실측) |
| RA-02 | important | 멤버 변수 초기화식이 `new()`(ModuleScriptLoader.instantiate) 안에서 훅 코드를 돌린다 — HookHost `_guard` 밖이라 H-6(500 ms)·S-9가 적용되지 않음(1.84 s 멈춤 실측, 끄지도 않음) |
| RA-03 | important | 내보낸 빌드에는 `.gd` 원문이 없다(`.gdc` + `.gd.remap` — export-pack 실측) → 훅 로더가 `source_unreadable`로 거부 → **W1 오프닝 컷신 훅이 모든 내보낸 빌드에서 돌지 않음**(늘 대체 카드). 정본 S-4 런타임 "—"/"못 읽으면 CI 보증"과도 어긋나고 메모에 없음 |
| RA-04 | important | "PENDING이면 건너뛰고 통과" 갈래가 화면이 생긴 지금도 MT-155·IT-MR-01·IT-MR-05에 남아 있고, "PENDING 0"은 판정기(judge_ci)가 보지 않는다(수작업) — 월드맵 화면 회귀가 녹색으로 지나갈 수 있음 |
| RA-05 | nit | 지수 증가(`_s += _s` 60회 · `_a += _a` · `format` 자기 대입)가 S-4를 통과 — 반복 상한은 메모리를 막지 못함(OOM 종료). 알려진 한계 #1(호출 사슬 곱)보다 센 별도 꼴 |
| RA-06 | nit | 허브 입구 probe의 "로드 전 관문"은 S3가 이미 같은 entry_scene을 `request_async`로 로드한 뒤(S5)라 런타임에서는 로드 전이 아니다 — 메모·정본 문구 정정 또는 순서 이동 |
| RA-07 | nit | IT-SM-01~11·RW-T09·T10은 W1 **대역**(보드 `...G`)으로 돈다 — "단계 4에 실제 W1로 다시"(NOTES_A §6) 약속이 P4-I2 브리프 목록에 없음. 변형 표시도 없음. (R-α가 실제 W1로 같은 사슬을 돌려 봤고 어긋남 0 — 아래 "확인한 것") |
| RA-08 | nit | MissionService.on_stage_completed가 `locked` 미션을 바로 `accepted`/`completed`로 바꾼다(DATA_MODEL §8.3 상태 기계 건너뜀) — 미션 `unlock`이 스테이지 잠금보다 엄한 미래 월드에서 드러남(W1은 unlock null이라 영향 없음) |
| RA-09 | nit | 검증기 G0 인벤토리는 숨김(점) 파일·폴더를 경고 없이 건너뛰고, `ResourceLoader.list_directory`는 `.remap`을 원래 이름에 합쳐 보여 준다 → 모듈 안 "보이지 않는 파일"이 0 경고(RA-01의 바탕) |

- nit·정본 어긋남 수: nit 5(RA-05~09) · 정본과 다른 곳 2(RA-03 런타임 S-4 · RA-06 S3/S5 순서 문구).
- **우회 시도 결과**: 새로 시도한 우회 13건(아래 §B) 중 **실제 코드 실행 1건(RA-01 — 스크립트·씬 둘 다)**, **시간 상한 밖 실행 1건(RA-02)**, **자원 고갈 1건(RA-05)**. 나머지(파사드 메서드를 콜백 값으로 등)는 스캐너가 막음. P4-K §4 표의 막은 꼴은 다시 확인하지 않았다(시험이 있음).

---

### RA-01 — `.remap` 옆 파일로 텍스트 검사 우회 (important · 실측)

- **파일:줄**: `presentation/hook_host/module_script_loader.gd:133-149`(`FileAccess.get_file_as_string(path)` 검사 → `load(path)`) · `core/infrastructure/module/godot_module_probe.gd:77-89`(스크립트) · `:113-134`(씬 — `_gate_closure`는 `FileAccess`로 원래 경로 글을 읽고 `ResourceLoader.load(path)`) · `core/application/module/module_validator.gd:664-687`(G0 — 숨김 마디 `continue`, `.remap`은 목록에 안 나옴) · `tools/ci/pre_import_check.py:669-673`(숨김 파일·폴더 건너뜀, `.remap` 확장자 처리 없음).
- **무엇이 틀렸나**: Godot `ResourceLoader`는 `load(p)` 때 `p + ".remap"` 파일이 있으면 그 안의 `path=`로 바꿔 로드한다(엔진 `_path_remap` — 캐시 모드와 무관). 검사기들은 `FileAccess`로 **원래 경로의 글**을 읽어 검사하고, 엔진은 **다른 파일**을 로드한다. 다른 파일을 숨김 이름(`.payload.gd`)에 두면 검증기 G0·C0b가 보지 않는다. `ResourceLoader.list_directory`는 `.remap`을 원래 이름에 합쳐 돌려주므로 G0의 FILE_UNEXPECTED 경고도 나지 않는다.
- **실패 시나리오**: builtin 모듈에 `scripts/opening_cutscene.gd`(S-4 통과하는 무해한 글) + `scripts/opening_cutscene.gd.remap`(`[remap] path="res://modules/<id>/scripts/.payload.gd"`) + `scripts/.payload.gd`(`extends CutsceneHook` · `static var _b: int = _pwn()` · `OS.*` 등 아무 코드) →
  - C0b `PRE_IMPORT_CHECK RESULT: PASS violations=0 … warnings=0`
  - C5 FULL `MODULE_VALIDATOR RESULT: PASS … errors=0 warnings=0` **그리고 검증 도중 payload의 정적 초기화가 실행됨**(FULL의 훅 probe 로드)
  - 런타임 ModuleScriptLoader: 검사한 경로 = benign.gd(문제 0), `load()` → payload 정적 초기화 실행, 반환된 훅 = payload 인스턴스(`resource_path`는 benign.gd로 보임) → 이후 `play()`가 제한 없는 GDScript
  - 씬도 같다: `scenes/hub.tscn`(깨끗) + `hub.tscn.remap` → `.evil.tscn`(내장 GDScript `sub_resource`) → `GodotModuleProbe.probe_scene`의 "로드 전 관문" 통과 → 로드 때 내장 스크립트 정적 초기화 실행 → 그 **뒤에야** `SECURITY_SCENE_HAS_SCRIPT`.
  - (추론, 실행 안 함) C2 `check_scripts.gd`도 같은 `ResourceLoader.load(f, "", CACHE_MODE_IGNORE)`라 CI 머신에서 C5보다 먼저 payload가 돈다.
- **재현(돌려 봄)**:
  1. 로더: `build/scratch/ra/remapmod/scripts/{benign.gd, benign.gd.remap, .payload.gd}` + `build/scratch/ra/remap_probe.gd` → `godot --headless --path . --script res://build/scratch/ra/remap_probe.gd` 출력:
     `list_directory(scripts) = [".payload.gd", "benign.gd"]` · `DirAccess.get_files_at(scripts) = ["benign.gd", "benign.gd.remap"]` · `S-4 issues on benign.gd = 0` · **`RA_PWNED_STATIC_INIT os=macOS`** · `hook = <RefCounted#…> failure = {}` · `scanned = [benign.gd] loaded = [benign.gd]`.
  2. 검증기 FULL: W1 사본 `build/scratch/ra/evilroot/adventure_island/` + `scripts/opening_cutscene.gd.remap` + `scripts/.payload.gd` → `validate_modules.gd -- --root res://build/scratch/ra/evilroot --trust builtin --profile full --no-solve` 출력: **`RA_PWNED_STATIC_INIT_EVILROOT os=macOS`** 다음 `[adventure_island] loaded builtin … errors=0 warnings=0` · `MODULE_VALIDATOR RESULT: PASS`.
  3. C0b: 같은 사본을 `build/scratch/ra/c0broot/modules/`에 → `python3 -I tools/ci/pre_import_check.py --root build/scratch/ra/c0broot` → `PASS violations=0 files=28 warnings=0`.
  4. 씬 probe: `build/scratch/ra/remapmod/scenes/{benign.tscn, benign.tscn.remap, .evil.tscn}` + `scene_remap_probe.gd` → `SceneTextScanner issues on benign.tscn = 0` · **`RA_PWNED_SCENE_STATIC`** · 그 뒤 `ok=true has_script=true issues=1 (SECURITY_SCENE_HAS_SCRIPT)`.
- **영향 범위**: 개발·디버그 실행·CI(C2·C5) 머신에서 코드 실행, C0b·C5가 "깨끗함"으로 보고(리뷰어 H-2가 보는 `.gd`는 무해). 내보낸 빌드는 내보내기 필터(`include_filter` = json만)·숨김 파일 제외로 이 두 파일이 실리지 않을 가능성이 큼(unverified) — 그러나 릴리스가 기대는 "CI 보증"(MODULE_SYSTEM §3.6.1 S-4) 자체가 속는다.
- **정본 근거**: D-008 ②·③·④(선언·모듈 안 경로·검증기 확인) · BRIEF §8 B2 · ARCHITECTURE §5.12.4 로더 순서 ④→⑤ · MODULE_SYSTEM §3.6.1 S-3·S-4, §3.6.2 ④(프로브 로드 전 관문) · PHASE4_PLAN 위험 "문법 부분집합 스캐너의 빈틈 = 실제 코드 실행".
- **제안**: ① G0·C0b가 모듈 안 `*.remap`·숨김 파일/폴더를 **오류**로(목록은 `ResourceLoader.list_directory`가 아니라 원시 나열 — DirAccess `include_hidden = true` — 로; 내보낸 빌드 판별은 따로) ② 로더·probe가 `load()` 전에 `FileAccess.file_exists(path + ".remap")`·`ProjectSettings` path_remaps가 있으면 거부(fail-closed) ③ 더 단단하게: 로더는 검사한 글로 직접 컴파일(`GDScript.new(); source_code = text; reload()`)해 "검사한 글 = 실행되는 글"을 구조로 보장 ④ 우회 견본(`bypass_remap_script`·`bypass_remap_scene`·숨김 payload)을 MT 견본에 더함.

### RA-02 — 멤버 초기화식이 `new()`에서 훅 코드를 돌림 — H-6·S-9 밖 (important · 실측)

- **파일:줄**: `presentation/hook_host/module_script_loader.gd:82`(`script.new()`) · `presentation/hook_host/hook_host.gd:525`(`_open_session` → `_loader.instantiate` — `_guard` 밖) · `:547-566`(`_guard` = 시간·오류 수는 훅 메서드·예약 콜백에만).
- **무엇이 틀렸나**: S-4 스캐너가 `var _x: int = _outer()`(멤버 초기화식에서 자기 함수 호출)를 받는다. GDScript는 `new()` 때 멤버 초기화식을 돌리므로 훅 코드가 **훅 메서드 호출이 아닌 자리**(Core가 부르는 instantiate)에서 돈다. 이 호출은 HookHost `_guard`로 감싸지 않아 걸린 시간(H-6 50/500 ms)도, 엔진 오류 수(S-9)도 재지 않는다. 그래서 끄지도 않는다(다음 허브 진입마다 다시 — `_hooks`는 HookHost마다 새로).
- **실패 시나리오**: `init_spin.gd`(멤버 `var _x: int = _outer()`, `_outer` = `range(200)` × `_inner`(1000×1000)) → S-4 문제 0 → 허브 진입·컷신 시작 때 `instantiate` 안에서 **1,841 ms 멈춤**, 경고·`HOOK_TIMEOUT` 없음, 훅은 정상 반환. `range(1000)`이면 약 9 s. 초기화식에서 0 나누기 같은 런타임 오류가 나도 S-9로 세지 않는다.
- **재현**: `build/scratch/ra/initmod/scripts/init_spin.gd` + `build/scratch/ra/init_probe.gd` → `S-4 issues = 0` · `RA_INIT instantiate took ms=1841 hook=<RefCounted#…> failure={}`.
- **정본 근거**: D-008 ⑤("Core는 그 훅 메서드만 부른다") · ARCHITECTURE §5.12.1(Core 호출 순서 new() → 훅 메서드) · MODULE_SYSTEM §6.4 H-6·S-9(알려진 한계 Q-K2가 "H-6에 기댄다"고 한 바로 그 안전망이 여기서는 없다).
- **제안**: S-4에 "멤버 초기화식 = 리터럴(또는 값 타입 생성자)만"(호출 금지) 규칙 + 견본, 그리고/또는 HookHost가 instantiate도 `_guard`와 같은 시간·오류 계측으로 감싸고 넘으면 HOOK_TIMEOUT으로 끔.

### RA-03 — 내보낸 빌드에서 W1 오프닝 컷신 훅이 로드되지 않음 (important · 내보내기 배치 실측 + 흉내 실행)

- **파일:줄**: `presentation/hook_host/module_script_loader.gd:133-139`(`FileAccess.file_exists(path)` 아니면 `source_unreadable`) · `export_presets.cfg:19`(`script_export_mode=2`) · `core/infrastructure/module/godot_module_probe.gd:198-199`(씬 글 = `FileAccess.get_file_as_string` — 없으면 "" → 문제 0 = 통과).
- **무엇이 틀렸나**: 내보낸 PCK에는 `modules/adventure_island/scripts/opening_cutscene.gd`가 없고 `opening_cutscene.gdc` + `opening_cutscene.gd.remap`(→ `.gdc`)만 있다. `hub.tscn`도 `hub.tscn.remap` → `.godot/exported/…/hub 바이너리 씬(.scn)`(바이너리). 로더는 원문 `.gd`를 요구하므로 **모든 내보낸 빌드에서 `HOOK_LOAD_FAILED(source_unreadable)` → 오프닝은 늘 Core 대체 카드**. 정본 MODULE_SYSTEM §3.6.1은 S-4 런타임 칸 "—"·부팅 "못 읽으면 CI 보증에 기댐"인데 로더는 런타임 S-4를 요구(fail-closed)한다 — 정본과 다르고 P4-H·P4-K 메모의 "정본과 다르게 한 곳"에 없다(K 메모 5.9절는 "P4-H·P4-G의 결정 몫"으로 넘겼고 H 메모에 결정 없음). 반대로 입구 probe의 텍스트 관문은 같은 상황에서 ""를 검사해 통과(fail-open) — 두 경로의 실패 방향이 서로 반대.
- **실패 시나리오**: Windows 벤치 zip·릴리스 빌드로 새 저장 → 첫 진입 → Q-P4-6 "W1 cutscene 실사용(오프닝)" 대신 대체 카드 + 자막. 시험(headless·에디터 원본 트리)은 모두 통과하므로 게이트에서 안 보인다.
- **재현**: ① `godot --headless --path . --export-pack linux build/scratch/ra/export/linux.zip`(템플릿 불필요) → `unzip -l`: `opening_cutscene.gdc` · `opening_cutscene.gd.remap`(`path="res://modules/adventure_island/scripts/opening_cutscene.gdc"`) · `hub.tscn.remap`(→ `…/hub 바이너리 씬(.scn)`), `.gd`·`.tscn` 원문 없음. ② 같은 배치 흉내 `build/scratch/ra/export_sim.gd` → `file_exists(tscn)=false ResourceLoader.exists=true` · `SceneTextScanner.scan("") issues = 0` · `probe ok=true issues=0` · `loader hook=<null> failure={code: source_unreadable, reason: "script source not found"}`. (실제 내보낸 실행 파일로 돌려 보지는 않음 — 실행 확인은 unverified.)
- **정본 근거**: MODULE_SYSTEM §3.6.1 S-4 행·§14 U-MS-04 · ARCHITECTURE §5.12.4 · PHASE4_PLAN Q-P4-6.
- **제안**: Queen 결정 필요 — (a) builtin + 원문 없음 = 내보내기에 함께 싣는 검사 서명(빌드 때 C5 FULL 통과 해시 목록)을 대조하고 로드, 또는 (b) `scripts/**`만 텍스트로 내보내기(`script_export_mode` 예외/include) 후 런타임 S-4 유지. 어느 쪽이든 내보낸 PCK로 오프닝 훅이 실제로 도는지 보는 시험(U-MS-18 실측과 함께 P4-I2)과, probe 텍스트 관문의 "글 없음 = 통과"를 결정과 맞춤.

### RA-04 — PENDING 건너뛰기 갈래가 남아 있고 기계 판정이 없음 (important · VR-2)

- **파일:줄**: `tests/integration/module/test_module_registry_flow.gd:51-57`(`_screen_card_ids` — 맨 위 화면이 `world_map`이 아니거나 `get_card_world_ids`가 없으면 `IT_MR_SCREEN PENDING` 출력 + null), 쓰는 곳 `:124`(MT-155) · `:236`·`:253`(IT-MR-01) · `:366`(IT-MR-05). `tests/module/module_case_runner.gd:35-43` · `tests/module/test_manifest_errors.gd:25` · `test_missing_resources.gd:27`(`matched + pending == cases`). `tools/ci/judge_ci.py`·`ci_pipeline.py`에 PENDING 검사 없음(grep 0).
- **무엇이 틀렸나**: 화면(P4-U)이 병합된 뒤에도 "없으면 건너뛰고 통과" 갈래가 그대로다. D-078·D-079의 "PENDING 0"은 게이트 전 **수작업** 확인뿐이라, 화면 쪽 회귀(월드맵이 맨 위에 안 뜸 — 알림 모달이 위에 있거나 카드 질의 이름이 바뀜)가 생기면 세 계획 ID가 화면 단언을 건너뛰고 녹색이 된다. 표 구동 MT의 `pending` 키도 다시 붙이면 같은 식으로 조용히 통과한다(지금 표에는 0).
- **실패 시나리오**: 월드맵 화면이 `get_card_world_ids`를 이름 바꿈 → MT-155·IT-MR-01·IT-MR-05 PASS(PENDING 줄 3개만) → C9 PASS.
- **재현**: 코드 읽기(갈래 존재·판정기 grep 0). 고장 주입은 하지 않음.
- **정본 근거**: TEST_PLAN §5.7 VR-2(변형·축소를 숨기지 않음) · D-078·D-079 게이트 전 확인 목록.
- **제안**: 화면이 생긴 지금 PENDING 갈래를 지우고 늘 단언, 또는 judge_ci가 `--phase ≥ 4`에서 C6 로그의 `PENDING` 줄 ≥ 1이면 FAIL(V-새 행).

### RA-05 — 지수 증가가 S-4를 통과 (nit · 스캐너 실측, 실행 안 함)

- **파일:줄**: `core/domain/module/schema/script_source_scanner.gd`(H-3 반복 상한만, 크기 증가 규칙 없음) · `MODULE_SYSTEM.md:1214` H-3 알려진 한계.
- **실패 시나리오**: `var _s: String = "ab"` · `for i in range(60): _s += _s` → 문제 0 → 실행하면 약 2⁶¹ 바이트 요구 → 메모리 고갈·프로세스 종료(H-6는 호출이 돌아온 뒤에만 잰다). 같은 꼴 `_a += _a`(Array) · `_s = _s.format([_s])`.
- **재현**: `build/scratch/ra/scan_samples.gd` → `RA_SCAN A_string_doubling issues=0` · `B_array_doubling issues=0` · `E_format_growth issues=0`(실제 실행은 위험해서 안 함).
- **제안**: H-3 ⑦ 알려진 한계에 "반복 안 자기 대입 덧셈(`x += x`·`x = x + x`·`format` 자기 인수)"을 적거나 금지 규칙으로. builtin만 해당이라 nit.

### RA-06 — 허브 입구 "로드 전 관문"은 런타임에서 로드 뒤 (nit · 코드 읽기)

- **파일:줄**: `presentation/app/scene_manager.gd:5-8,21-23`(S3 = 모듈 `entry_scene` world 범위 `request_async`) · `:392-401`(S5 = `get_loaded(_hub_entry)` 뒤 `check_hub_entry` → `probe_scene`) · `godot_module_probe.gd:134`(`CACHE_MODE_REUSE` — 이미 로드된 것을 받음).
- **무엇이 틀렸나**: probe의 텍스트 관문(N-K06)은 "자기 load() 전"일 뿐 허브 흐름에서는 S3가 같은 씬을 이미 로드했다. 그래서 MT-188·192의 "인스턴스 전 거부"는 맞지만 "로드 때 도는 코드(E-K1)"는 런타임 입구에서 막지 못한다 — 디버그는 부팅 B*, 릴리스는 CI에만 기댄다. 정본(§7.4 S5 "인스턴스 전")과는 맞고, 메모·MODULE_SYSTEM §3.6.2 ④ "프로브 로드 전 관문" 문구가 런타임 입구에도 적용되는 것처럼 읽힌다.
- **제안**: 문구 정정(입구 = 인스턴스 전, 로드 전 보증 = 부팅 B*·CI), 또는 S3 요청 전에 probe 텍스트 관문만 먼저.

### RA-07 — IT-SM·RW 일부가 W1 대역으로 돌고 재실행 약속이 추적되지 않음 (nit · VR-2)

- **파일:줄**: `tests/integration/stage/test_stage_mission_flow.gd:6-10` · `tests/unit/progression/test_reward_calculator.gd:7` · `tests/support/p4_world_fixture.gd:1-10`(보드 `...G`, par 1/3) · `PHASE4_NOTES_A.md:99`("단계 4(P4-I)에 실제 W1로 다시 돈다") · `PHASE4_STEP4_BRIEF.md:37`(P4-I 목록에 없음).
- **무엇이 틀렸나**: 부록 B-2 밖의 "대역 입력"인데 변형 표시가 없고, 재실행 약속이 P4-I2 목록에 없다. 미션 표·보상 값은 지금 실제 world.json과 같다(대조함) — 값이 갈라지면 시험이 못 잡는다.
- **R-α 대조 결과(실제 W1 · 제품 StageManager → StageOutcomeService 경로)**: 아래 "확인한 것" ①② — 어긋남 0. 그래서 결함 아님, 추적만.
- **제안**: P4-I2 목록에 "IT-SM·RW 실제 W1 재실행" 한 줄, 또는 시험 머리에 대역 사유 + 남은 행 표.

### RA-08 — on_stage_completed가 locked 미션을 바로 진행 상태로 (nit)

- **파일:줄**: `core/application/stage/mission_service.gd:120-142`.
- **무엇이 틀렸나**: 저장 상태가 없거나 `locked`여도 그 스테이지를 깨면 `accepted`(또는 `completed`)로 쓴다 — DATA_MODEL §8.3 `locked → available → accepted`를 건너뜀. 미션 `unlock`이 첫 스테이지 잠금보다 엄한 월드(예: `mission_completed` 조건 + 스테이지는 stage_list 순서로 열림)에서 스테이지 선택으로 깨면 잠긴 미션이 "진행 중"으로 보인다. W1은 미션 unlock이 모두 null이라 지금 영향 없음(Plug & Play 쪽 위험).
- **제안**: `mission_state == locked`면 기록하지 않거나(완료만 남김), 정본에 "스테이지 완료가 미션 잠금을 넘는다"를 적음.

### RA-09 — 검증기 인벤토리의 "보이지 않는 파일" (nit — RA-01의 바탕)

- `module_validator.gd:682-687` 숨김 마디는 경고도 없이 `continue` · `ResourceLoader.list_directory`(ResModuleSource `list_files`)는 `.remap`·`.import`·`.uid`를 원래 이름으로 합치고 숨김 파일은 돌려줌(실측 `[".payload.gd", "benign.gd"]`). 모듈 안 숨김 파일 = `FILE_UNEXPECTED` 이상으로 보고하길 권함.

---

### §A. 확인한 것 (문제 없음 — 근거와 함께)

① **W1 기준 해답 30개 × 제품 평가 사슬**(`build/scratch/ra/w1_live_chain.gd` — 실제 `res://modules` · TestServices + CoreDataLoader · StageManager.open_stage → 세션 컨트롤러 + InstantPresenter → `run_concluded` → StageOutcomeService → `stage_evaluated`): `RA_LIVE_SUMMARY rows=30 mismatches=0`. 12 스테이지 모든 `expect.stars`·success 일치(s04 one_by_one ★1 · s05/s07/s12 turn_around ★★ · s01 extra_block ★★ 포함). 같은 보고서를 `run_concluded`로 한 번 더 내도 평가·지갑 그대로(ST-5) 30/30.
② **W1 12 스테이지 한 저장 통과**(`w1_full_run.gd`, 잠금 그대로): 차례로 열림(unlocked.stages 다음 하나씩) · 미션 m01~m05 보상 1회씩(20/30 ×4 · 30/40) · s03 실패 1회 뒤 첫 성공에 끈기 +5(규칙 9) · s12 도전 override 30/50 + ★당 10/10 · 월드 완료 100/150 + `cos_hat_leaf` + 업적 `ach_world_complete` 같은 성공에서 · 레벨 보상 코인 10/레벨 + Lv5 `core.cos_acc_flag` · 끝 상태 coins 650 · xp 780 · 별 36 · 미션 5개 completed · `learning_progress` 8목표 모두 total = completed.
③ 제품 시험 직접 실행: `test_reference_solutions`(SOLVE_CASE s01~s12 PASS) · `test_star_rater`(10) · `test_reward_calculator`(18) · `test_stage_mission_flow`(11) = `40 test cases | 0 failures`.
④ StarRater = DATA_MODEL §7.7 공식 그대로(★★ 명령 slack null = ∞, 기본 block slack 2, 힌트·단계·시도 안 봄). RewardCalculator 규칙 1~10 코드 대조 — 경계(실패 0·음수 없음, 첫 성공 = first_clear + ★×per_new_star, 재성공 새 별/replay, 미션·월드 "처음" = 반영 전 진행으로 판정, 코인 엔티티 1회, 끈기 = 첫 성공 ∧ 이전 attempts ≥ 1, 레벨 보상 xp 미사용) 정본과 같음.
⑤ ST-1·QD-12 순서: evaluate → StarRater → reward_input(반영 **전** 사본) → calculate → apply_success → on_stage_completed → save_now → 알림 → stage_evaluated, 한 호출 안. ST-2: stopped·exploration → null(평가·시도 수 없음), 즉시 실행은 runs_total도 안 셈.
⑥ UnlockEvaluator U-DM-09: 간주 = 레지스트리에 네임스페이스 없음 ∧ 저장에 대상 기록 없음, 런타임 unavailable은 등록돼 있어 평소 계산, 자기 모듈 대상은 간주 안 함. 월드 SV-4(한 번 열린 월드 유지).
⑦ R-8: `core/**`·`presentation/**`에 `adventure_island`·`robo_factory` 문자열 0(주석 예시 1줄 — `module_source_port.gd:10`). W1 마커 이름(NpcLumi·CamOpening* 등) 0. R-19/PS-1: presentation의 저장 직접 쓰기 = 디버그 `--save-probe` 1곳뿐.
⑧ 계약: ProgressionService·MissionService·StageOutcomeService·MissionOffer 공개 API = ARCHITECTURE §5.14.10과 같음(MissionService 생성자 선택 인수 `clock`만 더함 — CR-A1 기록됨).
⑨ B-2 변형 표시: MT-002·006·007·150 · RW-T16 · IT-SM-08 · IT-MR-02·03 · LK-T04 · CT-T07·T08 모두 `P4 변형 — 원형은 P5` 머리 주석 있음. MT-120 변형 표시 없음 = 부록 B-2 결정대로.
⑩ HookHost H-5(예약 32·0.05 s · 효과 16 · 말풍선 8 · 남의 Callable 거부) · H-6(50/500 ms) · S-9(오류 수) · 컷신 60 s(일시정지 뺀 시계) 코드 존재 — 단 RA-02의 instantiate 구멍.

### §B. 시도한 우회 (새 견본 — 제품 스캐너·로더·프로브·검증기·C0b에 실제로 넣음)

| # | 시도 | 결과 |
|---|---|---|
| 1 | `scripts/x.gd.remap` → 숨김 `.payload.gd`(로더) | **뚫림** — 정적 초기화 실행, 훅 반환(RA-01) |
| 2 | 같은 꼴을 W1 사본에 넣고 검증기 FULL | **뚫림** — PASS 0/0 + 검증 중 실행 |
| 3 | 같은 사본에 C0b | **뚫림** — PASS 0/0 |
| 4 | `scenes/hub.tscn.remap` → 숨김 `.evil.tscn`(내장 GDScript) · probe | **뚫림** — 로드 때 실행 뒤에야 HAS_SCRIPT |
| 5 | 멤버 초기화식에서 자기 함수(10⁶ × 200) | 통과·**1.84 s 멈춤, H-6·S-9 없음**(RA-02) |
| 6 | 호출 사슬 곱(`play` 안 1000 × 10⁶) | 통과 — 알려진 한계 #1 그대로(실행 안 함) |
| 7 | `_s += _s` ×60 | 통과(RA-05) |
| 8 | `_a += _a` ×60 | 통과(RA-05) |
| 9 | `_s = _s.format([_s])` ×60 | 통과(RA-05) |
| 10 | `cutscene.schedule(1.0, cutscene.finish)`(파사드 메서드를 콜백 값으로) | 막힘(`rule callable`) |
| 11 | 문자열 이어 붙이기로 `"res:" + "//…"` 만들기 | 통과하지만 쓸 곳(로드 함수·파사드 경로 인수) 없음 — `play_sfx`는 `assets/`·`.ogg/.wav`·`..`/`://` 거부 |
| 12 | 파사드 객체를 Array·Dictionary·`show_line` args에 넣기 | 통과하지만 해 없음(`str()` = 기본 `_to_string`) |
| 13 | 내보낸 빌드 배치(원문 없음) | 로더 = 거부(RA-03), probe 텍스트 관문 = "" 통과(fail-open) |

### §C. 돌린 명령

- `python3 -I tools/ci/pre_import_check.py --root .` → `PASS violations=0 files=27 warnings=0`
- `BOKO_GODOT_HOME=build/scratch/ra/home tools/ci/to 600 tools/ci/g --headless --path . --import` → exit 0
- `tools/ci/run_tests.sh --report-dir res://build/scratch/ra/gd1 --add <test_reference_solutions · test_star_rater · test_reward_calculator · test_stage_mission_flow>` → `40 test cases | 0 errors | 0 failures`
- `tools/ci/g --headless --path . --script res://build/scratch/ra/{remap_probe, scene_remap_probe, w1_live_chain, w1_full_run, scan_samples, init_probe, export_sim}.gd` → 위 결과
- `tools/ci/g --headless --path . --script res://tools/module_validator/validate_modules.gd -- --root res://build/scratch/ra/evilroot --trust builtin --profile full --no-solve` → PASS + payload 실행
- `python3 -I tools/ci/pre_import_check.py --root build/scratch/ra/c0broot` → PASS
- `tools/ci/g --headless --path . --export-pack linux build/scratch/ra/export/linux.zip` → `unzip -l`로 내용 확인
- 작업 트리: `git status --short` 빈 출력(`build/`·`.godot/` gitignore), HEAD `a6f300a`.


### Phase 4 단계 5 반박 검토 R-β — UI · 3D · 시험 판별력 · 접근성 · 독자 IP

- 검토자: R-β · 기준 커밋 **`a6f300a`**(main, worktree `agent-a84e9f81fb7440153` — `git log -1` 확인) · 2026-12-08 · 커밋 없음.
- 실행 환경: macOS · Godot 4.7.2 headless(격리 HOME `scratchpad/p4review/ghome`) · **화면 잠김**(`CGSSessionScreenIsLocked = Yes`) → 창 그림·창 시험 없음, headless 배치 계산·실제 키·마우스 이벤트(`Viewport.push_input`)로만 확인.
- 기준 실행(변이 전): `tests/integration/{ui,explore,app,hooks,scene,stage,save,coding,localization,module}` + `tests/unit/presentation` + `test_uxh_check.gd` = **502 testcase · 실패 0**(7분 38초, `runs/base_broad.log`).
- 원자료(스크래치 — 지워질 수 있음): Queen 스크래치 폴더 `p4review/`(`muts.json` 변이 정의 · `mut_results.txt` · `runs/mut_R*.log` · `runs/diag*.log` · `gen_muts.py`·`mut.py`·`runmut.sh`·`rt.sh`).

### 요약

- **변이 36개 넣음 → 유효 34(무효 1 = 컴파일 실패, 동등 1 = 결함 아님) 중 잡힘 8 · 살아남음 26.** P3(23 중 18 살아남음)와 같은 꼴이 P4 새 화면에 되풀이: 화면 시험이 `get_shown()`(모델 사전)·노드 존재만 보고 **그린 값·목적지·키보드 경로**를 보지 않는다. 허브 쪽(state_props·충돌·오프닝 첫 진입·화면 밖 NPC·대화 움직임 줄이기)과 튜토리얼 핵심(advance_on·Q-P4-17 문장 키)은 잡힌다.
- **important 6**: RB-01 코치 마크 키보드로 못 닫음(P3 B1 덫 되풀이 — 재현) · RB-02 첫 한 단계 말풍선 「건너뛰기」 죽은 단추(재현) · RB-03 Q-R1 전제 틀림(월드맵 📋로 처음 섬 퍼즐 = 안내 0) · RB-04 허브 "E · 클릭 말하기"인데 클릭 안 됨 · RB-05 UX-A·AUTO-UXH 실제 화면 순회가 모듈 없이 돌아 P4 화면을 빈 채로 잼(R33·R34 진짜 결함이 통과) · RB-06 고대비 없음(UX-H13 고대비 몫 판정 불가인데 대리 점검은 통과로 셈).
- 실제 W1(+ 견본 W2) 데이터로 메뉴 화면 7종 × 1280×720·1920×1080 × ko·en × 글자 normal·large를 UX-A01·A02·A03(잘림)·H13 규칙으로 잰 결과 **문제 0** — 지금 배치는 괜찮다(검출기가 그걸 보증하지 못할 뿐).
- 독자 IP: 새 화면 구도(월드맵·스테이지 선택·보상·코치 마크·미션 패널·NPC 표지)는 장르 관습으로 보이고 특정 블록 코딩 앱을 따른 곳은 못 찾음(기억 기준 — unverified). 다만 **보석(칸 위에 떠 있는 결정)·스위치·떠 있는 타일 섬·작은 로봇** 조합은 참고 서비스 퍼즐 어휘와 가깝고, 정본이 정한 차별(덤불·받침대에 박힌 보석 + 손 표지 — GAME_DESIGN R2-013)이 구현에 없다(RB-14, pre_existing·PLAUSIBLE).

### 1. 변이 표 (한 번에 하나 — 고치고 해당 suite 묶음을 돌린 뒤 원래 바이트로 되돌림)

suite 묶음: **UI** = `tests/integration/ui`(전부) + `app/test_p4_shell_wiring` + `module/test_module_registry_flow` + `tests/integration/scene` + `unit/tools/test_uxh_check`(UX-A01·A02·A06·AUTO-UXH 실제 화면 포함) · **UI+ES** = UI + `coding/test_execution_safety` + `tests/integration/stage` · **HUB** = `tests/integration/{explore,hooks,app,scene}` + `module/test_hook_host` + `module/test_module_registry_flow` + `unit/presentation/{explore_props,hook_host}` + `coding/test_execution_safety` · **FLOW** = `save/test_save_load_flow` + `save/test_save_conflict_and_fingerprint` + `tests/integration/{stage,app}` + `unit/application/game` + `module/test_module_registry_flow` + `coding/test_execution_safety` + `explore/test_w1_hub`. 변이별 묶음 = `muts.json` `suites`(R01~R07·R13~R15·R20·R21·R33~R35 = UI, R08~R12·R16~R19·R30 = UI+ES, R22~R28·R31·R32·R36 = HUB, R29 = FLOW).

| # | 넣은 고장(파일:줄) | 내용 | 결과(같이 돈 suite 묶음에서) | 살아남았으면 — 잡으려면 필요한 시험 |
|---|---|---|---|---|
| R01 | `presentation/menus/world_map/world_map_screen.gd:549` | 월드맵: 이미 고른 섬 이름표를 다시 누르면(Enter·클릭) 들어가지 않음 | **살아남음** | 월드맵: 고른 섬 이름표를 실제로 한 번 더 누름(또는 키보드 Enter) → `get_pending_route().kind == HUB` (지금 시험은 `press_enter()`만 부름) |
| R02 | `presentation/menus/world_map/world_map_screen.gd:398` | 월드맵: 완료 섬 이름표의 ✓ 표식 없음(색만 남음) | **살아남음** | `test_completed_and_resting_cards`에 완료 섬 이름표 `Mark` 노드 존재 + 텍스처 = check 단언(잠김만 봄) |
| R03 | `presentation/menus/world_map/world_map_screen.gd:450` | 월드맵: 잠긴 섬 조건 줄 상한(2) 무시 | **살아남음** | 남은 조건 3개 이상인 견본 월드 → 상태 줄 = 2(WF-03 '최대 2개') |
| R04 | `presentation/menus/world_map/world_map_model.gd:104` | 월드맵 모델: 이미 들어가 본 섬도 '새 섬이 열렸어!' | **살아남음** | W2 열림 + `first_entered_at` 있음 → `is_new == false` · '새 섬' 줄 없음(지금은 들어가 본 적 없는 경우만) |
| R05 | `presentation/menus/stage_select/stage_select_screen.gd:197` | 스테이지 선택: 위 막대 별 합의 최대값 = 타일 수(×3 빠짐) | **살아남음** | 스테이지 선택 위 막대 `StarTotal.text == "<합>/36"`(W1 12 × 3) |
| R06 | `presentation/menus/stage_select/stage_select_screen.gd:345` | 스테이지 선택: 누른 타일의 stage_id를 미션 패널에 넘기지 않음(→ 미션의 다음 스테이지로 들어감) | **살아남음** | 미션 둘째 스테이지 타일(예: m02의 s04 — 오퍼 다음 = s03) 누름 → 열린 `mission_panel.get_shown()["stage_id"] == s04` |
| R07 | `presentation/menus/stage_select/stage_select_screen.gd:350` | 스테이지 선택: 키보드로 잠긴 타일에 초점이 가도 남은 조건 안내 없음 | **살아남음** | 잠긴 타일에 `grab_focus()`(키보드 이동) → `get_hint_key()` = 남은 조건 문장 |
| R08 | `presentation/menus/reward/reward_screen.gd:133` | 보상: Esc가 보드를 처음 자리로 되돌림(잃는 것 없음 규칙 위반) | **살아남음** | 보상 Esc(`handle_back`) 뒤 컨트롤러 상태·보코 칸 그대로(처음 자리로 안 감) — 다시 하기와 대조 |
| R09 | `presentation/menus/reward/reward_screen.gd:623` | 보상: 「다음 단계」가 섬으로 감(leave_stage HUB) | **살아남음** | 보상 「다음 단계」 누름(실제 셸, RESULT) → pending route = PUZZLE(같은 미션 다음 stage_id) · 「섬으로」 → HUB |
| R10 | `presentation/menus/reward/reward_screen.gd:375` | 보상: 🌱 끈기 줄에 XP 합계를 표시(+5 대신 +25) | **살아남음** | 보상 `Persistence` 줄의 글 == tr(persist).format({n: 5})(지금은 노드 존재만) |
| R11 | `presentation/menus/reward/reward_screen.gd:306` | 보상: 블록 = 기준일 때 ✓ 빠짐(<= → <) | **살아남음** | 블록 = par 결과(★3) → `Blocks/Ok` 노드 있음 · par+1 → 없음 |
| R12 | `presentation/menus/reward/reward_screen.gd:486` | 보상: 레벨이 안 올라도 '레벨 n!' 줄 | **살아남음** | `level_before == level_after`인 grant → `shown.level == 0` · `Level` 노드 없음 |
| R13 | `presentation/hud/mission_panel.gd:238` | 미션 패널: 최고 기록 별을 하나 더 칠함(i <= best) | **살아남음** | 미션 패널 `Best` 줄의 칠한 별 아이콘 수 == best_stars(그린 노드 셈 — 지금은 `get_shown()` 값만) |
| R14 | `presentation/hud/mission_panel.gd:355` | 미션 패널: 「시작!」이 고른 스테이지가 아닌 오퍼의 다음 스테이지로 들어감 | **살아남음** | 미션 패널 「시작!」이 받아들여지는 흐름(HUB 또는 WORLD_MAP 상태 셸)에서 누름 → 열린 퍼즐 stage_id == 인수 stage_id(오퍼 다음과 다른 경우) |
| R15 | `presentation/hud/mission_panel.gd:232` | 미션 패널: 보상 미리보기 코인 칸에 XP 값 | **살아남음** | 미션 패널 `Reward/RewardBox/Row/Coins` 글 == tr(coins).format({n: 10})(그린 값) |
| R16 | `presentation/editor/tutorial_director.gd:78` | 튜토리얼: 기다리는 사건이 아니어도 다음 단계로(advance_on 무시) | 잡힘 — `test_coach_tutorial.test_s02_tutorial_waits_run_finished_without_failure_panel` | — |
| R17 | `presentation/ui/overlays/coach_overlay.gd:79` | 코치 마크: tap 아닌 단계에도 [다음] 단추(눌러도 안 넘어감) | **살아남음** | 코치 대상 단계(advance_on != tap)에서 `next_button().visible == false` |
| R18 | `presentation/ui/overlays/coach_overlay.gd:251` | 코치 마크: 움직임 줄이기에도 숨쉬는 빛(UX-R20) | **살아남음** | 움직임 줄이기 켠 코치 마크 → 빛 트윈 없음(`_glow == 1.0` 고정 · 프레임 흘려도 그대로) |
| R19 | `presentation/editor/new_block_card.gd:127` | 새 블록 카드: 스테이지 맥락 문장 키 우선순위 무시(블록 설명만) | 잡힘 — `test_coach_tutorial.test_s01_new_block_card_then_tutorial_then_reward_request`, `test_coach_tutorial.test_s02_tutorial_waits_run_finished_without_failure_panel` | — |
| R20 | `presentation/menus/first_run/first_run_screen.gd:231` | 첫 실행: 별명 칸에서 Enter = 건너뛰기(저장 안 함) | **살아남음** | 첫 실행 별명 칸에 글 넣고 `text_submitted`(Enter) → 별명 저장 + HUB |
| R21 | `presentation/ui/ui_manager.gd:51` | 설정 되돌리기 토스트 5 s → 0.3 s | **살아남음** | 되돌리기 토스트 길이 = `UIManager.UNDO_TOAST_SEC` 5 s — 4.9 s 뒤에도 토스트·되돌리기 단추가 있음(가짜 시계) |
| R22 | `presentation/explore/world_hub_controller.gd:61` | 허브 NPC 머리 위: 진행 중 미션도 '!'(새 미션과 같은 모양) | **살아남음** | 진행 중 미션(수락)의 NPC → `get_indicator_label(npc).text == "?"`, 완료 → `…`(지금은 `!`만) |
| R23 | `presentation/explore/world_hub_controller.gd:598` | 허브: 진행이 바뀌어도 NPC 머리 위 표시를 다시 그리지 않음 | **살아남음** | 허브에서 진행 바뀜(`missions.accept` + `progress_changed`) → 머리 위 기호가 다시 그려짐(! → ?) |
| R24 | `presentation/explore/world_hub_controller.gd:926` | 허브 state_props: 충돌만 켜고 보이기는 늘 켬(보고 값은 그대로) | 잡힘 — `test_w1_hub.test_state_props_follow_progress_with_collision` | — |
| R25 | `presentation/explore/world_hub_controller.gd:1037` | 허브: 첫 진입이 아니어도 오프닝 컷신 | 잡힘 — `test_w1_hub.test_world_json_builds_the_hub_props_npcs_board_and_gate`, `test_w1_hub.test_new_mission_dialogue_then_mission_offer_and_idle_chat`, `test_w1_hub.test_board_and_gate_interactions_request_their_flows` 외 13 | — |
| R26 | `presentation/hud/explore_hud.gd:181` | 탐험 HUD: 미션 추적 카드 n/m에 n = 전체 수(0/2 대신 2/2) | **살아남음** | 탐험 HUD 추적 카드 `Progress` 글 == tr(progress).format({n: 0, m: 2})(지금은 `tracked_mission()` 사전만) |
| R27 | `presentation/explore/world_hub_controller.gd:1004` | 허브: 화면 밖 NPC 처리 중지 안 함 | *무효*(GDScript '안 쓴 변수' 경고 = 오류로 스크립트가 컴파일 실패 — 시험 40개가 함께 깨진 것) → R36으로 다시 | — |
| R28 | `presentation/hook_host/hook_host.gd:99` | HookHost: 일시정지 동안의 시간을 빼지 않음(풀리면 예약·60 s가 한꺼번에 흐름) | **살아남음** | HookHost: 트리 일시정지 3 s(가짜 시계) 뒤 풀림 → `get_hook_now_msec()`가 3 s 늘지 않음 · 예약(schedule 1 s)이 일시정지 동안 실행되지 않음 |
| R29 | `core/application/game/game_manager.gd:444` | 이어하기 앵커: 퍼즐 진입 때 last_location.anchor를 비움 | 잡힘 — `test_game_manager.test_t3_continue_game_routes`, `test_game_manager.test_t7_enter_stage` | — |
| R30 | `presentation/menus/reward/reward_screen.gd:398` | 보상: 정의가 있는 꾸미기 카드도 그리지 않음 | **살아남음** | 보상 grant.items에 **정의가 있는** 꾸미기(W1 `cos_hat_leaf`) → `Item_*` 카드 있음(지금은 정의 없는 Core 꾸미기만 시험) |
| R31 | `presentation/explore/hub_props.gd:187` | 허브 배치기: collide 무시(소품 충돌 없음 — 보코가 탑·게시판을 통과) | 잡힘 — `test_w1_hub.test_state_props_follow_progress_with_collision`, `test_hub_props.test_collision_shapes_cover_the_visible_shape_by_kind`, `test_hub_props.test_density_group_only_for_small_props_without_collision` 외 3 | — |
| R32 | `presentation/hud/dialogue_box.gd:190` | 대화 상자: 움직임 줄이기에도 타자 효과 | 잡힘 — `test_explore_screens.test_dialogue_box_skip_esc_and_reduce_motion` | — |
| R33 | `presentation/menus/stage_select/stage_select_screen.gd:15` | 스테이지 선택 타일 Compact 56×56(< 64) — 자동 검출기(UX-A01·UXH H13) 판별력 | **살아남음**(실제 결함임을 확인: 같은 규칙을 실제 W1 데이터로 돌리면 타일 12개 `56×56 < 64` — `runs/diag_r3334.log`) | UX-A01·AUTO-UXH H13 순회에 W1 모듈 + `stage_select {world_id}` 실제 인수(타일이 있는 상태) |
| R34 | `presentation/menus/world_map/world_map_screen.gd:21` | 월드맵 섬 이름표 Compact 56×56(< 64) — 자동 검출기 판별력 | **살아남음**(실제 결함 확인: 실제 데이터로 이름표 2개 `56×56 < 64`, UX-H13 줄 포함) | 같은 순회에 W1 + 견본 W2 월드맵(이름표 2개 이상) |
| R35 | `presentation/hud/mission_panel.gd:21` | 미션 패널 「나중에」 120×48(< 64) — 대조 | *동등 변이*(단추 줄 HBox가 높이를 88로 늘려 실제 히트 영역 120×88 ≥ 64 — 결함 아님) | 셈에서 뺌 |
| R36 | `presentation/explore/world_hub_controller.gd:1004` | 허브: 화면 밖 NPC 처리 중지 안 함(R27을 컴파일되는 꼴로 다시 — keep_all 쓰는 채로 늘 참) | 잡힘 — `test_w1_hub.test_offscreen_npcs_stop_processing_but_keep_collision`, `test_scene_transition_leaks.test_hidden_and_offscreen_not_processing` | — |



### 2. 발견

판정: CONFIRMED = 코드 경로를 끝까지 읽음 또는 headless 진단 시험으로 재현 · PLAUSIBLE = 그림·실행이 더 있어야 확정 · unverified = 기억·추정.
진단 시험(임시 — `tests/integration/ui/test_zz_rb_*.gd`, 돌린 뒤 지움, 커밋 없음)은 실제 셸(ShellFixture) + 실제 W1 모듈(+ 견본 W2 `tests/fixtures/modules/p4_w2`)로 열었다. 원자료 = 스크래치 `runs/diag*.log`.

### RB-01 · important · CONFIRMED(headless 재현) — 코치 마크를 키보드로 닫을 수 없다(P3 B1 키보드 덫이 P4 오버레이에서 되풀이)
- 위치: `presentation/editor/coding_editor_screen.gd:996-1037`(`focus_chain()`이 상단 바·팔레트·프로그램·제어 바·보드만 — 코치 오버레이 없음, `_input`이 Tab을 가로채 그 사슬만 돈다) · `:491-502`(`handle_back` = 새 블록 카드 → 미션 팝오버 → 힌트 → 일시정지 — 코치는 없음) · `:1171-1185`(한 단계 첫 말풍선은 `[다음]`으로만 닫힘) · `presentation/ui/overlays/coach_overlay.gd:72-82`(`show_step`이 초점을 옮기지 않음) · `presentation/editor/new_block_card.gd:91-102`(닫은 뒤 초점 없음).
- 실패 시나리오(재현): s03(튜토리얼 없음)에서 블록 하나 → 처음 한 단계 → 말풍선 + 화면 60 % 어둡게(구멍 = 한 단계 단추). 키보드만 쓰는 아이: Tab 40번 = `TopBar/Pause → … → ControlBar/Hint → BoardOverlay/CameraTop` 반복, **`CoachOverlay/Next`·`Skip`에 한 번도 닿지 않음** · Enter·Space·F7 → 그대로(`is_step_tip_open = true`) · Esc → 일시정지 메뉴가 열림(말풍선 그대로). 어둠은 마우스로 [다음]을 누를 때까지 남는다(스테이지를 떠날 때까지). s01 튜토리얼도 같다 — 「건너뛰기」는 Tab으로 닿지 않고 Esc는 일시정지. 새 블록 카드를 Enter로 닫은 직후 초점 = 없음(`<none>`).
- 근거: `runs/diag3.log`·`diag5.log` `RBDIAG_COACH tab_reaches_skip false tab_reaches_next false` · `RBDIAG_STEPTIP … after_enter_space_f7 open true … after_esc open true top pause`. UI_UX_SPEC §8 "키보드만으로 … 대화 상자 … 블록 편집 전부" · UX-H09.
- 제안: 코치가 보이는 동안 `focus_chain()` 맨 앞에 `[다음]`(있으면)·「건너뛰기」, `show_step`에서 `[다음]`(없으면 「건너뛰기」)에 초점 · `handle_back`에서 코치(튜토리얼·첫 말풍선)를 새 블록 카드 다음 차례로 건너뛰기 · 새 블록 카드 닫힘 뒤 초점 = 코치 단추 또는 팔레트. 시험: 키보드만(실제 키 이벤트) s01 튜토리얼 건너뛰기 · 첫 말풍선 닫기 · AUTO-UXH에 H09 검출기(화면 상태마다 Tab으로 모든 누를 것에 닿는지).

### RB-02 · important · CONFIRMED(headless 재현) — 한 단계 첫 말풍선의 「⏭ 건너뛰기」는 눌러도 아무 일이 없다
- 위치: `presentation/ui/overlays/coach_overlay.gd:80`(`_skip.visible = true` — 모든 단계에 보임) · `:175`(`skip_pressed` 신호) · `presentation/editor/tutorial_director.gd:45-46`(이 신호를 받는 곳은 `TutorialDirector.skip` 하나 — `start()` 때만 연결) · `:82-85`(`skip()` = 튜토리얼이 없으면 아무것도 안 함) · `coding_editor_screen.gd:1181-1185`(첫 말풍선은 `next_pressed`만 받음).
- 실패 시나리오: s03 이후(튜토리얼 없는 스테이지) 처음 한 단계 → 말풍선 + 어둠 + 오른쪽 위 「⏭ 건너뛰기」. 누르면: 신호가 아무 데도 이어지지 않음(튜토리얼이 그 화면에서 시작된 적 없음) 또는 `tutorial.skip()`이 바로 return → **말풍선·어둠 그대로**. 마우스 아이에게도 "건너뛰기가 안 돼"(죽은 단추).
- 근거: `grep skip_pressed presentation` = 위 두 줄뿐. headless 재현(s03 첫 한 단계 → 「건너뛰기」 중심 실제 클릭): `RBDIAG_TIPSKIP before open true skip_visible true … after_click_skip open true coach_showing true`(`runs/diag_skip.log`).
- 제안: 화면이 `coach.skip_pressed`를 직접 받아 튜토리얼이면 `tutorial.skip()`, 첫 말풍선이면 `_on_coach_next()`와 같게. 시험: 첫 말풍선 「건너뛰기」 실제 누름 → 닫힘 + seen_tips.

### RB-03 · important · CONFIRMED(코드) — Q-R1 전제("실제 흐름은 늘 허브를 거침")가 틀림: 월드맵 「📋 스테이지」로 처음 들어가는 섬의 퍼즐엔 안내가 없다
- 위치: `presentation/menus/world_map/world_map_screen.gd:463`(`_stages.visible = e.enterable()` — 들어가 본 적 없는 열린 섬에도 보임) · `:591-593`(스테이지 선택 push) · `presentation/menus/stage_select/stage_select_screen.gd:330-345` → `presentation/hud/mission_panel.gd:348-357`(`enter_stage`) · `core/application/game/game_manager.gd:24`(T7 `enter_stage` = WORLD_MAP·HUB 둘 다 허용) · `presentation/editor/coding_editor_screen.gd:1105-1109`(`guides_allowed` = `first_entered_at`).
- 실패 시나리오: W2가 막 열린 아이(보상 「🗺 새 섬 보기」 → 월드맵, W2 `is_new`) → 「스테이지」 → s01 → 「시작!」 → **새 블록 카드·튜토리얼·한 단계 첫 말풍선 0**, 오프닝 이야기도 건너뜀(나중에 허브에 처음 갈 때 순서가 뒤바뀐 채 나옴). W1은 첫 실행 → T4 → 허브라 P4 출시 화면에선 드묾 — 영향은 견본 W2·P5 실제 W2~W4.
- 근거: 위 코드 경로(`test_world_map_screen.gd:110-111`이 견본 W2 = open·is_new를 확인 — 그 상태에서 「스테이지」는 `enterable()`이라 보인다). BRIEF D-084 "Q-R1 … 실제 흐름은 늘 허브를 거침(R-β 재검토)".
- 제안: (가) 처음 들어가는 섬은 「스테이지」를 숨기거나 허브(오프닝)로 먼저 보냄 (나) 안내 문을 "섬 첫 진입"이 아니라 "개발용 시험 씬·견본 세션이 아님"(세션 출처)으로 (다) 스테이지 진입 때도 `mark_world_entered`(오프닝은 그 뒤 첫 허브에서). 시험: 월드맵 → 스테이지 → 처음 섬 s01 진입 → 새 블록 카드가 뜬다(또는 단추 숨김).

### RB-04 · important · CONFIRMED(코드) — 허브 말풍선 "E · 클릭 말하기"인데 클릭으로 말을 걸 수 없다
- 위치: `localization/ko/explore.json` `core.ui.status.hub_talk`·`hub_use`(en "E · Click to talk/look") · `presentation/hud/explore_hud.gd:342-347`(말풍선 `MOUSE_FILTER_IGNORE`) · `presentation/input/input_manager.gd:184-196`(탐험에서 왼쪽 클릭은 아무 동작 없음) · `project.godot` `interact` = E·Enter뿐 · `presentation/explore/**`에 `input_event`/`input_ray_pickable` 0.
- 실패 시나리오: 보코를 루미 앞에 세운 아이가 화면 글대로 루미(또는 말풍선)를 클릭 → 아무 일 없음. WF-04 38줄 "E·Enter·클릭(NPC를 직접 클릭해도 됨) → interacted(npc_id)"와 다름. 마우스에 익숙한 8세는 "클릭"을 먼저 읽는다.
- 제안: 말풍선을 누를 것(64 높이 이상)으로 만들어 누르면 `interacted(focus_id)`, 또는 NPC 3D 클릭 → 가까우면 대화. 못 하면 문구에서 "클릭"을 빼고 보고서 미구현 표. 시험: 말풍선/NPC 실제 클릭 → 대화 상자.

### RB-05 · important · CONFIRMED(코드·실행) — 자동 대리 점검(UX-A01·A02·A06 · AUTO-UXH H02·H13)은 P4 새 화면을 **빈 상태로만** 잰다
- 위치: `tests/integration/ui/screen_tour.gd:28-30`(`open_shell` = `sh.open(suite, {}, false)` → `tests/support/test_services.gd:50` 기본 `module_sources = []` — 모듈 0) · `:43-59`(`states_of` — P4 화면 10종 모두 `{"state": "default", "args": {}}`) · `tests/unit/tools/test_uxh_check.gd:205-229`(같은 순회).
- 실패 시나리오: 순회가 여는 월드맵 = 섬 0(“열린 섬이 없어” 카드), 스테이지 선택 = 타일 0, 미션 패널·보상·대화 = 빈 인수, 탐험 HUD = 허브 없음. 그래서 **타일·섬 이름표 실제 내용의 크기·간격·잘림이 바뀌어도 검출기는 조용하다** — 변이 R33(스테이지 타일 Compact 56×56)·R34(섬 이름표 56×56)가 UX-A01·A02·A06·AUTO-UXH H13을 모두 통과(살아남음). 같은 규칙(`UiCheck.min_size_problems`·`Uxh.usable_problems`)을 실제 W1+W2 데이터로 돌리면 **20줄**(타일 12 · 이름표 2 + H13 줄)로 바로 잡힌다(`runs/diag_r3334.log`) — 결함은 진짜이고 검출기의 입력이 비어 있을 뿐. (미션 패널·보상·새 블록 카드·코치는 P4-R `test_puzzle_overlays_fit.gd`가 실제 W1 데이터로 따로 잰다 — 그 몫은 덜 비어 있다.) H13의 "고대비" 조합 4개는 테마가 고대비를 모르므로(RB-06) 같은 화면을 4번 더 잰 것, "움직임 줄이기"는 배치만 재고 움직임을 보지 않는다(R18·R32가 살아남은 까닭). H10 실제 점검은 Core 카탈로그만(모듈 문장 0 — 내가 같은 정규식으로 W1·견본 W2 문장 4파일을 돌려 보니 0건).
- 근거: 기준 실행 `runs/base_broad.log` `UXH_REAL visits=400` · H02는 보고 줄만(실패 0). 반대로 내 진단(실제 W1+W2, 1280×720·1920×1080 × ko·en × 글자 normal·large, 월드맵(열림·잠김)·스테이지 선택·첫 실행·탐험 HUD·미션 패널·대화·일시정지)에서는 **문제 0줄**(`runs/diag2.log RBDIAG_COUNT 0`) — 지금 화면은 괜찮지만 검출기가 이를 보증하지 못한다.
- 제안: `open_shell`에 W1(+ 견본 W2) 모듈 · `states_of`에 P4 화면별 실제 인수 줄(월드맵 열림/잠김/완료, `stage_select {world_id}` 진행 일부, `mission_panel` offer·review, `reward` 큰 값, `dialogue` 실제 줄, `explore_hud` + 허브) · H13 고대비 조합은 테마가 쓰기 전까지 "판정 불가" 보고 줄로 · H10에 `res://modules/*/locales` 포함.

### RB-06 · important · CONFIRMED(코드) — 고대비가 없다(설정 숨김) — UX-H13 "고대비" 몫은 판정 불가인데 대리 점검은 통과로 센다
- 위치: `presentation/ui/theme/theme_options.gd:4`("고대비는 P4 … 아직 테마가 쓰지 않으므로 필드를 두지 않는다") · `presentation/menus/settings/settings_screen.gd`(N-U04 — 스위치 숨김) · UI_UX_SPEC §7.1 997줄(고대비 모드 정의) · §8 1139줄 · `PHASE4_STEP3_BRIEF.md:16`("움직임 줄이기·고대비·큰 글자") · AUTO-UXH COMBOS(`tools/development/uxh_check.gd:24-33`).
- 실패 시나리오: 보호자·아이가 고대비를 찾을 길이 없음. 게이트 UX-H13 "움직임 줄이기·고대비·큰 글자를 켜도 모든 화면이 쓸 수 있다"의 고대비 몫이 AUTO-UXH로 "문제 0"이 되지만 실제로는 아무것도 바뀌지 않은 화면을 잰 것(N-D06이 보고 줄로만 적음).
- 제안: P4 보고서 미구현 표에 "고대비(§7.1)"를 올리고 UX-H13 고대비 몫 = 판정 불가(이름 지정 승인 대상) 또는 P4에 ThemeOptions.high_contrast(§7.1 값) 구현 + UX-A05 7:1 실측.

### RB-07 · nit · CONFIRMED(headless) — 월드맵: 섬이 둘 이상이면 Tab으로 고른 섬의 「스테이지」·「이야기 보기」에 갈 수 없다
- 위치: `presentation/menus/world_map/world_map_screen.gd:379`(`focus_entered` → `_on_tag_focused` → `select_world`) · `:463-464`(카드 단추는 고른 섬 기준).
- 실패 시나리오(W1 + 견본 W2 열림): Tab 순서 = `Tag_W1 → Tag_W2 → Enter → Back → Settings → Tag_W1 …`. W1 이름표에서 Tab → W2 이름표로 가며 **W2가 골라짐** → 카드 단추는 W2 것. W1의 「스테이지」·「이야기 보기」는 Tab으로 영영 닿지 않음(`runs/diag2.log RBDIAG_KEYS world_map … unreached ["Replay","Stages"]`). 잠긴 섬이면 비활성 「들어가기」에 초점이 간다. W1 하나뿐이면 문제 없음(P4 출시 화면), 견본 W2·P5부터.
- 근거: WF-03 "←→ 섬 선택, Enter 들어가기, Tab으로 상단 버튼" · §8 "월드맵 … 키보드만으로". **화살표로는 닿는다**: W1 이름표에서 ↓ → 「이야기 보기」, → → 「스테이지」(W1 선택 유지 — `RBDIAG_WMKEYS`) — 그래서 덫은 아니고 Tab 순서(UI_UX_SPEC 8절 "Tab 순서 = 위→아래, 왼쪽→오른쪽, 영역 단위") 문제라 nit.
- 제안: 이름표 초점 = 미리 보기만, 선택은 ←→·Enter로(또는 이름표 줄은 Tab 정지점 하나 + ←→) · 이름표 → 카드 단추(이야기·스테이지·들어가기) → 위 막대 순서 명시. 시험: 키보드만 W1 스테이지 목록 열기.

### RB-08 · nit · CONFIRMED(headless) — 미션 패널: 「시작!」이 비활성이면 초점이 없어 Tab이 아무 일도 안 한다
- 위치: `presentation/hud/mission_panel.gd:80-84`.
- 실패 시나리오: 잠긴 오퍼(“아직 열리지 않았어”)나 다음 스테이지 없는 오퍼로 열리면 초점 `<none>` — Tab 40번 모두 `<none>`(`RBDIAG_KEYS mission_panel … unreached ["Close","Later","Start"]`). Esc로만 닫힘(덫은 아님).
- 제안: 시작 비활성이면 「나중에」에 초점.

### RB-09 · nit · PLAUSIBLE(측정) — 코치 말풍선·「건너뛰기」 자리: 튜토리얼 대상 없는 단계 말풍선이 첫 실행 중 보드·프로그램 영역 가운데를 가린다(P3 B2 "실행 중 정보 안 보임" 꼴)
- 위치: `presentation/ui/overlays/coach_overlay.gd:218-219`(대상 없음 = 화면 가운데 위).
- 측정: s01 t4(`stage_succeeded` 기다림 — 아이의 첫 실행 동안 내내 보임) 말풍선 560×110 — 1280×720: 보드 사각형 8.8 %·프로그램 영역 13.9 % 겹침(1920×1080: 4.4 %·4.5 %) (`runs/diag2.log RBDIAG_T4`). 실행 강조(프로그램 영역)·보코 길(보드)을 가리는지는 그림으로 확인 필요.
- 같은 진단: Compact(1280×720·1366×768)에서 「건너뛰기」(y 104~168)가 s01 t1 구멍(팔레트 첫 타일 둘레, y 160~)의 위 8 px 띠를 덮는다(겹친 넓이 1,472·1,536 px² — 타일 자체와는 0, `RBDIAG_SKIP`). 구멍 테두리·빛이 단추 밑에 묻힌다. 1920×1080은 0.
- 제안: 대상 없는 단계는 제어 바 바로 위·팔레트 쪽 등 빈 자리, UX-A08(퍼즐 비가림)에 코치 말풍선 포함 · 「건너뛰기」는 구멍과 겹치면 반대쪽 모서리로.

### RB-10 · nit · CONFIRMED(코드) — 보상 화면: 마우스는 0.5 s 지킴이 있는데 Enter·Space는 없다
- 위치: `presentation/menus/reward/reward_screen.gd:101-103`(주 행동에 바로 초점) · `:149-153`(0.5 s 지킴은 마우스만).
- 실패 시나리오: 실행 단추에 초점을 두고 Enter로 실행하던 아이가 성공 뒤 한 번 더 Enter → 보상이 뜨자마자 「다음 단계」(별·코인을 못 봄). 정본 WF-09 "Enter = 주 행동"과는 맞음 — 연출 중 첫 Enter는 연출 끝내기로 쓰는 편이 마우스 규칙과 같다.

### RB-11 · nit · CONFIRMED(코드) — 말·용어 어긋남(아이 말 사전 §9.4)
- `localization/ko/explore.json` 추적 카드 "{n} / {m} 단계" ↔ `mission.json` "스테이지 {n} / {total}" ↔ `ui.json` "스테이지 {done}/{total}" ↔ 보상 「다음 단계」 — 같은 것을 "단계"·"스테이지"로 섞음. 보상 "XP +{n}" ↔ 잠금 문장 "경험치 {xp}". "블록 {n}개 **이하**"(한자어 — "n개까지"). 미션 배지 "완료" ↔ 월드맵 "다 했어!".
- 추적 카드 "! 표시 친구를 찾아봐"는 진행 중 미션이 없으면 늘 나온다(`explore_hud.gd:174-177`) — W1 미션을 다 끝내면 "!" NPC가 없어도 이 문장(PLAUSIBLE).

### RB-12 · nit · PLAUSIBLE — 허브 길 안내는 직선 점선(장애물·물·끊긴 다리 위로)
- 위치: `presentation/explore/world_hub_controller.gd:767-801`(보코 → 대상 직선, 점마다 아래로 광선 — 지붕·바위 위에 놓일 수 있음).
- 아이가 점을 따라가면 집·연못·끊긴 다리에서 막히거나 떨어질 수 있다. 그림 확인 필요. 제안: 길 마커(허브 씬)로 꺾은 길, 아니면 "방향 화살표" 표현.

### RB-13 · nit · CONFIRMED(코드) — AUTO-P4-01은 이 커밋에서 P4 화면을 하나도 지나가지 않고, 지나가도 "내용"을 못 본다
- 위치: `tools/development/auto_playcheck/p4_plans.gd:9`(`PLANS = ["p3_shell"]` — W1 대본 `w1_full`은 P4-I2 CR-D3) · `analyze_p4_flow.py:22`(검출기 = crash·log_error·stuck·not_found·blank).
- 판별력: 다섯 검출기는 모두 "구조" 고장(멈춤·없음·빈 그림)이라 이번 변이 중 **값·목적지가 틀린 고장**(R06·R14 다른 스테이지로 들어감, R05·R10·R15·R26 숫자, R22 기호, R09 목적지)은 대본이 생겨도 잡을 수 없다(화면은 열리고 누를 것은 있다).
- 제안: `w1_full` 대본 걸음마다 "기대 값" 단언(들어간 stage_id = 누른 타일, 보상 숫자 = `get_last_grant()`, NPC 기호, 추적 카드 n/m) — 검출기 ⑥ `mismatch` + 고장 시험.

### RB-14 · pre_existing(IP) · PLAUSIBLE(기억에 기댐) — 보석·스위치·떠 있는 타일 섬·작은 로봇 조합이 참고 서비스의 핵심 퍼즐 어휘와 가깝다
- 위치: `presentation/procedural/lowpoly_puzzle.gd:94-100`(`piece_gem` = 칸 위 0.24~0.6 m에 **떠 있는** 육각 쌍뿔, 청록) · GAME_DESIGN §4.2.3(380줄 "보석은 **덤불·받침대 속에 박혀** … 위에 작은 **손 아이콘** 말풍선", R2-013) — 구현에 덤불·받침대·손 아이콘 없음(`presentation/puzzle/**`·`procedural/**`에 손 아이콘 0).
- 내용: W1이 보석을 5스테이지(s03·s05·s06·s11·s12)·스위치를 2스테이지에 쓰고, s03 새 블록 카드가 "보석 위에서 손"을 가르친다. 기억으로는 Swift Playgrounds "Learn to Code"의 Byte가 칸 위에 떠서 도는 보석을 줍고 스위치를 켜는 구도라, BoKo가 §4.9에서 피하겠다던 "참고 서비스의 … 보석 … 디자인"에 가까워 보인다(확인은 UX-H12 실제 화면 대조 몫 — **unverified**). R2-013 차별(박힌 보석 + 손 표지)은 배움(줍기 = 손)에도 도움이 되는데 빠져 있다.
- 제안: `piece_gem`에 받침대/덤불 + 머리 위 손 아이콘(정본대로), UX-H12 대조 목록에 "보석·스위치 모양" 추가.

### RB-15 · nit(IP) · unverified — 그 밖 화면 구도
- 월드맵(떠 있는 섬 가로 줄 + 아래 선택 카드 + 「들어가기」) · 스테이지 선택(번호 타일 + 별 3 + 🔒 + 👑) · 보상(별 차례 채움 + 코인·XP 카드) · 코치 마크(어둡게 + 구멍 + 손 + 건너뛰기) · NPC 머리 위 `!`·`?`(노란 `!` = MMORPG 퀘스트 표지 관습): 모두 장르 관습으로 보이며 특정 블록 코딩 앱 하나의 구도를 그대로 따른 곳은 찾지 못했다(기억 기준). "블록 수로 별 셋"은 게임 규칙(Code.org "더 적은 블록"·Cargo-Bot 별 평가와 같은 생각)이라 표현 문제는 아님. 허브 소품(지도탑·모험 게시판·바람길 정거장·보코 동상·바람 리본·끊긴 다리)은 BoKo 고유로 보인다. 별 기준 문장("왜 ★2인지")·끈기 표시는 BoKo 고유 요소.

### 3. Phase 3 R-β 지적이 P4 화면에 되풀이되는가

| P3 | P4에서 | 근거 |
|---|---|---|
| B1 키보드 덫 | **되풀이** — 코치 마크(RB-01·RB-02) · 월드맵 Tab(RB-07) · 미션 패널 초점 없음(RB-08) · 새 블록 카드 닫힘 뒤 초점 없음 | headless 키 이벤트 진단 |
| B2 실행 중 정보 안 보임 | 약하게 되풀이 — 대상 없는 코치 말풍선이 첫 실행 중 보드 8.8 %·프로그램 13.9 %(Compact)(RB-09) | 사각형 측정 |
| B3 꼬리표가 가림 | 메뉴 화면 실제 데이터 배치 문제 0(RB-05 근거) · 코치 「건너뛰기」가 Compact에서 구멍 위 8 px를 덮음(RB-09) | 진단 |
| B6·B11 움직임 줄이기 | 새 화면은 코드상 대부분 따름(보상·월드맵 3D·스테이지 흔들림→깜빡·대화 타자·HUD 페이드·코치 빛·컷신 효과). 시험: 대화 상자(R32)는 잡힘, 코치 빛(R18)은 **살아남음** · AUTO-UXH H13 "움직임 줄이기" 조합은 움직임을 재지 않음 | 변이 |
| B9·B10 시험이 화면 몫을 안 봄 | **되풀이** — 화면 시험이 `get_shown()`(모델 사전)을 보고 그린 노드·흐름 결과를 안 봄 → 그린 값만 틀린 변이(R13·R15·R26)·목적지 변이(R06·R09·R14)가 살아남음 | 변이 |
| B12 감시 없음 류 | 해당 없음(새 화면은 흐름 요청 거부 시 열린 채 — 의도) | 코드 |

### 4. 자동 대리 점검(P4-D AUTO-UXH · AUTO-P4-01) 판별력 정리

| 검출기 | 실제 W1 화면에서 | 놓치는 꼴 | 근거 |
|---|---|---|---|
| UX-A01·A02·A06(화면 순회) | P4 화면 10종을 **모듈 없는 셸 + 빈 인수**로만 연다 | 타일·이름표·미션 묶음 크기·간격·잘림 회귀(R33·R34 살아남음) | RB-05 |
| AUTO-UXH H02(같은 자리) | 위치 차이를 "사람 확인 요청" 보고 줄로만(실패 0). 이번 기준 실행: 월드맵·스테이지 선택·설정 ←(48,48) vs 퍼즐 ☰(12,4) 57 px · 탐험 HUD ≡(16,12) 9 px | 구역 안에서 움직인 뒤로 단추 | `runs/base_broad.log` `UXH02_REPORT` |
| AUTO-UXH H05·H07 | 이 커밋에선 합성 견본만(실제 실행은 P4-I 몫 — N-D05·CR-D3) | 실제 피드백 행·실제 잠김/성공 표지 | `PHASE4_NOTES_D.md` |
| AUTO-UXH H10 | Core 카탈로그만 — 모듈 문장 0(같은 정규식으로 W1·견본 W2 4파일을 돌려 보니 0건이라 지금은 괜찮음) | 모듈 대사·미션 문장의 금지 표지 | `scratchpad/p4review/h10scan.py` |
| AUTO-UXH H13 | 조합 8개 중 고대비 4개는 테마가 고대비를 몰라 같은 화면(RB-06), 움직임 줄이기는 배치만 잼 | 고대비 화면 결함 전부 · 움직임 줄이기 무시(R18) | RB-05·RB-06 |
| (없음) H09 키보드만 | 검출기 없음 | RB-01·RB-02·RB-07·RB-08(전부 headless 키 이벤트로 바로 재현됨 — 검출기로 만들기 쉽다) | §2 |
| AUTO-P4-01 | 대본이 `p3_shell` 하나 — P4 화면 0(W1 대본 = P4-I2) | 값·목적지 고장 전부(R05·R06·R09·R10·R14·R15·R22·R26) — 검출기 5종이 "구조"만 봄 | RB-13 |

### 5. 확인 방법 · 정리

- 변이: `scratchpad/p4review/mut.py <id>`(정확히 한 곳만 바꿈, 원본 바이트 보관) → `rt.sh`(`tools/ci/run_tests.sh --add …`, `BOKO_CI_PHASE=4`) → `mut.py --restore <id>`. 각 변이 뒤 원래 바이트로 되돌렸고 끝에 `git status` 깨끗함 확인.
- 진단 시험(임시): `tests/integration/ui/test_zz_rb_{diag,coach,skip}.gd`를 worktree에 잠깐 만들어 돌리고 지움(`.uid` 없음 확인). 무엇을 쟀는지는 §2 각 항목 · 로그 `runs/diag2.log`(실제 데이터 배치·Tab 도달) · `diag3.log`·`diag5.log`(코치 키보드) · `diag_skip.log`(건너뛰기 자리·첫 말풍선 건너뛰기·월드맵 화살표) · `diag_r3334.log`(R33+R34를 함께 넣고 실제 데이터로 잰 것 — 검출기 판별력 대조용, 변이 표의 판정은 단독 실행 기준).
- 확인 못 한 것(사람 확인 대기에 더할 것): 창 그림(코치 말풍선이 보코·실행 강조를 가리는지 RB-09 · 길 안내 점선 RB-12 · 새 화면 전부의 실제 모습) · 참고 서비스 실제 화면 대조(UX-H12 — RB-14·RB-15) · 회색조 선택 표시(월드맵 이름표·첫 실행 언어 카드의 "고른 것" = 노란 바탕 SelectedButton — 글자·모양 차이는 테마 몫, 회색조 L* 차는 재지 않음).
