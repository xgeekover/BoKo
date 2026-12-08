# Phase 4 메모 — P4-G 단계 3 (흐름 연결 · 앱 조립: SceneManager 허브·월드맵 경로 · 첫 실행 → 허브 · 이어하기 · 개발용 월드 런처) (작업자 메모, 정본 아님)

> **병합 가능 지점 = 커밋 `1d56e0e`**(main bd55e83 병합 뒤) — run `20261208T120337Z-1d56e0e-km8k`(`--phase 4`, 깨끗한 트리): C6 `1281 test cases | 0 errors |
> 0 failures | 0 orphans` · `required_tests.json` failed = [] · 내 15 ID + ES-T03·T10 실행·통과 · M1~M7·S1 PASS · V2·V5·V6·V11·L1·T1·PI·R4·G1 PASS.
> 남은 fail = R1 `missing=9`(남의 ID: H 4 · K MT-080·188 · I 3) · R3 `not_executed=9`(창 모드)뿐. PENDING 6줄(N-G08)은 그대로 — P4-U·P4-H 병합 뒤 다시 본다.
> 이 뒤 커밋은 이 메모 줄뿐.

> 지시: Queen → P4-G(2026-12-08). 읽은 것: `PHASE4_STEP3_BRIEF.md` 전체(§2·§3.4) · `PHASE4_STEP2_BRIEF.md` §2·§3 · `docs/_shared/BRIEF.md` D-061·D-071~D-081 ·
> `PHASE4_PLAN.md`(작업 분해 "3 P4-G" · 공유 파일 소유자 · 부록 A G 행 · 부록 B-1 ES-T03·T10 · B-2) · ARCHITECTURE §4.2~§4.5 · §5.12.4 · §5.13 ·
> §5.14.2(T1~T18·GM-1~7) · §5.14.3 · §7.1~§7.4 · MODULE_SYSTEM §4(격리·보고 SV-1~7) · §8.1(개발용 런처) · §11.2·§11.3 · §12.3 L군 ·
> DATA_MODEL §12.1~§12.3 · TEST_PLAN §3.6 IT-MR · §3.7 IT-SL · §3.9 LK·ES · `PHASE4_NOTES_{A,S}.md` · 단계 3 도중 Queen 추가 지시(CoreCatalogIndex 주입 — P4-M CR-M1, 아래 §3 N-G15).
> 기준 커밋 `7f8e4ad`(`git merge-base --is-ancestor 7f8e4ad HEAD` 참). 도중에 `git merge main`(02d0bc2 — P4-K·P4-M 병합분, Queen 지시) = 병합 커밋 06a0035.
> 계획 ID 15: MT-150 · MT-155 · MT-156 · IT-MR-01~05 · IT-SL-09·10 · LK-T02·04·07 · ES-T13·14 + 원형 재실행 ES-T03·ES-T10(같은 파일 — 부록 B-1).

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `7f8e4ad` |
| A. SceneManager WORLD_MAP·HUB 경로(입구 검사 · HookHost · 범위) | 완료 | §2 |
| B. 조립 루트(GodotModuleProbe · 훅 로더 · CoreCatalogIndex(Queen 추가 지시) · 개발 잠금) · GameManager · StageManager · App(--dev-solve) | 완료 | §2 |
| C. 시험 15 ID + ES-T03·T10 원형 · kill 하네스 · 견본 저장 2 · 개발용 런처 | 완료 | §5 |
| D. 변이 점검 · CI · 보고 | 완료 | §5 |

## 2. 만든 것 · 바꾼 것

- `presentation/app/scene_manager.gd` — `SCREEN_ROUTES` += WORLD_MAP·HUB(그래서 일시정지 메뉴에 「섬으로」(퍼즐)·「월드맵」(허브)이 저절로 — D-061 규칙 그대로).
  **WORLD_MAP**: ContentRoot = `presentation/menus/world_map/world_map_3d.tscn`(있으면 — P4-U) 없으면 메뉴 배경(Q-P4-8 "메뉴 배경 자산 재사용"), UIRoot = `replace(&"world_map", route.args)`.
  **HUB**: S3 = 모듈 `entry_scene`(world:<id>) + `world_hub.tscn`(core) → S5 = 입구 검사(정적 보조 `check_hub_entry` — probe ok·rule_issues + SceneState 마커
  있음·하나뿐: hub.player_spawn·stage_board_anchor·npcs[].hub_anchor) → world_hub 인스턴스 + HookHost(허브마다 새 Node, 이름 `HookHost`) → setup(args =
  content_args + world_id·anchor·world·hook_host·content_scene) 먼저 → ContentRoot → UIRoot = `replace(&"explore_hud", {world_id})`.
  S2 = 허브 루트 teardown 뒤 `HookHost.release_all()`. S6 = 이번 전환이 새로 쥔 범위(world:<id>·stage)를 놓는다(지금 화면이 쓰면 남김).
  덮개에 연출 종류(`set_transition` — 덮개가 그 메서드를 가지면, 그림 = P4-U). 보조 `set_hook_loader`·`get_hook_loader`.
- `presentation/app/composition/composition_root.gd` — module_probe = 제품 GodotModuleProbe(rules, logger) + 공개 Core 씬 의존(asset_keys) — 모듈 규칙을 읽은 뒤
  (overrides 키가 있으면 그 값, null 포함) · 보조 `make_hook_loader()` · **Queen 추가 지시(CR-M1)**: ModuleValidator 넷째 인수 = CoreCatalogReader 색인(부팅에서도 G9·presets
  대조) · StageManager.allow_locked = dev_unlock_all ∧ 디버그 빌드.
- `presentation/app/app.gd` — 셸을 붙일 때 SceneManager에 훅 로더 · 디버그 개발 인수 `--dev-solve[=quit]`(퍼즐 화면이 열리면 기준 해답(성공·별 3)을 편집
  연산으로 넣고 실행 단추 — kill 하네스·개발용 런처).
- `core/application/game/game_manager.gd` — T1d 시작 경로 `world_map` · 보조 `dev_unlock_active()`(월드 world_locked만 통과) · T18 HUB 실패의
  REF_ENTRY_SCENE_FAILED details = SceneManager 오류 args + reason.
- `core/application/stage/stage_manager.gd` — 보조 필드 `allow_locked`(stage_locked만 통과 — 카드 표시는 그대로).
- 시험: `tests/integration/module/test_module_registry_flow.gd`(새 — MT-150·155·156 · IT-MR-01~05 + ID 없는 probe 갈래 1 · 첫 실행 → 첫 월드 허브 1) ·
  `tests/integration/save/test_save_load_flow.gd`(IT-SL-09·10 + ID 없는 "P3 모양" 저장 1) · `tests/integration/scene/test_scene_transition_leaks.gd`
  (LK-T02·04·07, LK-T05 화면 args 표에 P4 화면 10종 — 등록되면 같은 push/pop 20회) · `tests/integration/coding/test_execution_safety.gd`(ES-T03·T10 원형 ·
  ES-T13·T14).
- 도우미·견본: `tests/support/p4_shell.gd`(P4 흐름 셸 — class_name 없음) · `tests/integration/save/kill_harness.sh`(IT-SL-10 · P6 IT-SL-08 공유) ·
  `tests/fixtures/saves/v1/{p4_w1_through_s10,p3_dev_shape}.json` · `tests/fixtures/modules/p4_empty/`(빈 루트) · `tests/fixtures/modules/p4_exec/exec_world/`
  (IT-MR-05 — N-G09) · 개발용 런처 `tools/development/run_world.{sh,ps1}`.

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-G)

- **N-G01** `has_destination(kind)` = SCREEN_ROUTES 그대로(화면 등록 여부를 보지 않는다) — 경로가 생겼으니 「섬으로」·「월드맵」이 나온다(브리프 §2 예상 그대로).
- **N-G02** 허브 입구 검사 실패 = BokoError code에 원인(`marker_missing`·`marker_not_unique`·`scene_rules`·`probe_failed`·`scene_load_failed`·`entry_scene_missing`·
  `world_unknown`, args.path·missing·repeated·codes·probe_code) → GameManager T18이 REF_ENTRY_SCENE_FAILED(phase entry) details로 옮긴다. 마커 확인은 로드된
  PackedScene의 SceneState(인스턴스 없음 — MODULE_SYSTEM §11.2 ③)로 늘 하고, probe가 있으면 그 결과(ok·rule_issues)를 먼저 본다. TestServices 기본 probe = null.
- **N-G03** 주 화면이 화면 표에 아직 없으면(`world_map`·`explore_hud` — 등록 = P4-U, 같은 날 병합) 전환은 끝내고 UIRoot `clear()` + WARN `screen_unregistered`
  한 번(T18 대체 경로 끝 = 월드맵이 BOOT_ERROR로 번지지 않게. P3의 `first_run` 조건 push와 같은 방식). 등록되면 이 갈래는 쓰이지 않는다.
- **N-G04** 훅 로더 주입 길: AppServices(application)는 presentation 타입을 담지 못한다 → 조립 루트 보조 `make_hook_loader()` → App(R-2 예외 자리) →
  SceneManager `set_hook_loader`. HookHost는 허브 전환마다 SceneManager가 새로 만들고 `setup(services, loader)` 뒤 args `hook_host`로 넘긴다. 허브 루트가
  setup 안에서 붙이지 않았으면 SceneManager가 허브 루트 자식 `HookHost`로 붙인다(§7.2 트리) — 두 번 붙이지 않게 P4-H는 부모를 확인(CR-G2).
- **N-G05** S2에서 허브 루트 teardown 뒤 SceneManager도 `HookHost.release_all()`을 부른다(§7.4 S2 ① — 허브가 빠뜨려도 무효화). 두 번 불려도 안전해야 한다(CR-G2).
- **N-G06** ES-T10 원형 행: WF-10 — 퍼즐 일시정지의 떠나는 항목 = 「섬으로」, 허브 일시정지 = 「월드맵」. 그래서 행 = 퍼즐 「섬으로」(걷기 · 한 단계 멈춤) ·
  퍼즐 「메인 메뉴」 · **허브 일시정지 「월드맵」** · 허브 일시정지 「메인 메뉴」(B-1 "「섬으로」·「월드맵」 실제 목적지 + 허브 일시정지 → 메인 메뉴 행").
  허브 행의 순서 기대 = 오버레이 닫힘 → 트리 해제 → request(퍼즐이 없어 stop·close 없음).
- **N-G07** S6이 그 전환이 새로 쥔 범위를 놓는다(MT-156: 실패한 입구 씬 `has_cached` false — 정본 §7.4 S6 "만들던 것을 S2와 같은 순서로 정리"의 해석).
- **N-G08** **PENDING 줄**(P4-T 방식 — 숨기지 않음, 0이어야 그 부분까지 통과로 센다): `IT_MR_SCREEN PENDING`(MT-155·IT-MR-01·05 — 월드맵 화면 등록 +
  카드 질의 `get_card_world_ids()`가 없을 때, P4-U) · `LK_T07 PENDING OFF-1`(가려진 화면 처리 중지 — UIManager, P4-U) · `LK_T07 PENDING OFF-2`(화면 밖 NPC —
  W1 허브에 NPC가 아직 없음/처리 중지 없음, P4-H). 흐름·데이터·나머지 단언은 언제나 돈다. 이 가지 실행에서 PENDING 6줄(§5).
- **N-G09** IT-MR-05 견본 = `tests/fixtures/modules/p4_exec/exec_world`(견본 W2를 이름만 바꾼 깨끗한 모듈 + 엔트리 씬 = P4-K `scenes_exec/exec_world/scenes/hub.tscn`
  텍스트 그대로 + NPC 마커). K의 `scenes_exec/exec_world`는 부팅에서 STAGE_* 오류가 함께 나와 "코드 집합 = MT-180 기대 집합"이 성립하지 않고, 같은 루트의
  `binary/`도 모듈 디렉터리로 읽힌다(MT-188용 견본이라 목적이 다름). `p4_*` = 단계 3 G 소유(PLAN 공유 파일 표).
- **N-G10** LK-T02 측정 회차 안에서는 GdUnit 단언을 부르지 않는다 — **단언 객체가 시험 함수가 끝날 때까지 남아 object_count가 단언 수만큼 는다**(진단 실측:
  같은 회차를 단언 없이 돌리면 10회 모두 같음, 단언 2개면 회차당 +4). 회차 문제는 모았다가 끝에 단언. 검사점 = node·object 수가 연속 20프레임 같을 때.
- **N-G11** `--unlock-all`(AppConfig.dev_unlock_all — 조립 루트가 디버그 빌드 ∧ 개발 저장에서만 켬): 월드는 GameManager가 world_locked만 통과, 스테이지는
  StageManager.allow_locked가 stage_locked만 통과(unknown·unavailable은 그대로). 카드·화면 표시는 바꾸지 않는다.
- **N-G12** T1d 시작 경로에 `world_map`을 더했다(MODULE_SYSTEM §8.1 문법에 있음, ARCHITECTURE T1d 행에는 hub·stage만) — 정본 T1d 줄 보강 요청.
- **N-G13** App 개발 인수 `--dev-solve[=quit]`(디버그 빌드만 — §2) — 정본 §4.1 개발 인수 목록에 한 줄 요청.
- **N-G14** 제품 probe = `GodotModuleProbe.new(s.script_rules, s.logger)` + `set_public_scene_dependencies(asset_keys 공개 경로)`(PHASE4_NOTES_K CR-K3). 부팅 검증은
  여전히 probe를 부르지 않는다(로드 = 코드 실행).
- **N-G15** **Queen 추가 지시(P4-M CR-M1 — CoreCatalogIndex)**: ModuleValidator 넷째 인수 = `CoreCatalogReader` 색인(`read(core_data, presets)`의 index). problems가 있으면
  INFO 한 줄(boot). 이 변경 뒤 전체 시험에서 `InMemoryModuleSource.add_module` 견본 로케일 때문에 깨진 시험 0(TestServices 기본 core_data = 빈 InMemoryCoreData라
  색인이 비어 G9 대조가 생략되고, real_catalogs 셸 시험의 견본·W1은 키가 다 있다) → add_module은 고치지 않았다.
- **N-G16** 「첫 실행 → 오프닝(첫 진입일 때만) → 허브」: G 몫 = T1(first_run 인수 → 등록된 `first_run` 화면 push — 기존) → T4 `finish_first_run`(첫 월드
  허브) → HUB 경로. 오프닝 재생 판단(`ProgressionService.mark_world_entered`가 참일 때만)·컷신 오버레이는 허브 쪽(P4-H 브리프 ③④) — GameManager에서
  첫 진입을 미리 표시하지 않는다(두 곳에서 첫 진입을 쓰지 않게).

## 4. 변경 요청 · Queen 보고

| # | 대상 | 무엇 | 제안 |
|---|---|---|---|
| CR-G1 | P4-U | ① 월드맵 화면 읽기 질의 `get_card_world_ids() -> Array[StringName]`(그린 카드 차례 — IT-MR-01·MT-155·IT-MR-05의 화면 몫) ② 덮개(`loading_overlay`)에 `set_transition(kind)`(cloud_wipe·tile_flip·none — SceneManager가 cover 전에 부른다, 있으면) ③ OFF-1: UIManager가 가린 화면을 `process_mode = DISABLED`(LK-T07) ④ 일시정지 메뉴 단추 노드 이름 `ToHub`·`WorldMap`·`ToMain` 유지(ES-T03·T10·T14가 찾는다) ⑤ 새 화면 10종이 빈 값 args(LK-T05 표 — 단계 0 args 꼴)로 push/pop 20회 되게 | 같은 날 병합 뒤 PENDING 줄 0 확인 |
| CR-G2 | P4-H | ① 허브 루트가 args `hook_host`를 setup 안에서 붙이면 SceneManager는 붙이지 않는다 — 이미 부모가 있으면 다시 `add_child`하지 않기 ② `HookHost.release_all()` 두 번 불려도 안전(S2) ③ args `anchor`(도착 마커 — 비면 hub.player_spawn) ④ OFF-2: 화면 밖 NPC 처리 중지(LK-T07) ⑤ W1 NPC = world.json `hub_anchor` | — |
| CR-G3 | Queen(소유자 없음 — 단계 3 표 밖) → **처리됨: Queen이 G에게 소유를 주어 G가 고침(§10)** | **남의 시험이 바뀜**: `tests/integration/coding/test_puzzle_assembly.gd`의 `test_pause_menu_shows_only_reachable_destinations`는 P3 목적지 규칙(HUB·WORLD_MAP 화면 없음)을 단언한다 → 이 가지에서 실패(경로를 더한 것이 그 기대를 바꿈 — 브리프 §2 예상). 고치지 않았다 | 기대를 P4로: `has_destination(HUB/WORLD_MAP)` true · 퍼즐 일시정지에 `ToHub` 있음 · 표 = 실제 전환(HUB·WORLD_MAP 요청이 screen_unavailable로 실패하지 않음) — 소유자 지정 또는 G에게 |
| CR-G4 | 정본(단계 6) | ARCHITECTURE §5.14.3 SceneManager 보조 `set_hook_loader`·`get_hook_loader`·`check_hub_entry` · §5.14.2 T1d `world_map` · GameManager 보조 `dev_unlock_active` · StageManager 보조 `allow_locked` · CompositionRoot 보조 `make_hook_loader` · App 개발 인수 `--dev-solve` · §7.4 S6 "새로 쥔 범위 놓기" 한 줄 | 단계 6 정본 동기화 |
| CR-G5 | P4-K(참고) | `scenes_exec/exec_world`는 부팅에서 STAGE_GOAL_INVALID·STAGE_HINTS_INVALID·STAGE_MISSING_FIELD·STAGE_NO_THREE_STAR_SOLUTION이 함께 난다 — MT-188(월드 진입 재확인)은 그 모듈이 부팅을 **통과**해야 하므로(릴리스 부팅) 스테이지 파일 확인 권장 | — |

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과(출력에서 옮김) |
|---|---|
| `git merge-base --is-ancestor 7f8e4ad HEAD` | 참 |
| `git merge main`(Queen 지시 — 02d0bc2) | 병합 커밋 06a0035, 충돌 0 |
| `BOKO_GODOT_HOME=<scratch> tools/ci/to 900 tools/ci/g --headless --path . --import` → `… --script res://tools/ci/check_scripts.gd` | 종료 0 · `CHECK files=547 errors=0` |
| `tests/integration/save/kill_harness.sh ending --home <scratch> --out <scratch>`(직접) | `KILL_HARNESS RESULT: PASS mode=ending checks=12 failed=0` — 비교한 진행: coins 36 · xp 35 · s01 별 3 · m01 accepted(current s02) |
| `tools/ci/run_tests.sh --add …/test_module_registry_flow.gd --add …/test_save_load_flow.gd --add …/test_scene_transition_leaks.gd` | `22 test cases \| 0 errors \| 0 failures`(LK-T02 고친 뒤) · `IT_MR_03 nodes=[115 ×10] orphans=[0 ×10]` static_mem 증가 0.4 MiB · `LK_T02 nodes=[113 ×10] objects=[2872 ×10]` |
| `tools/ci/run_tests.sh --add …/test_scene_transition_leaks.gd --add …/test_execution_safety.gd` | `19 test cases \| 0 errors \| 0 failures \| 0 orphans` |
| 전체 headless(`run_tests.sh`, 이 가지 — 새 시험 전) | `1256 test cases \| 13 failures` = ES-T03·T10 옛 변형(이 커밋에서 원형으로) · `test_puzzle_assembly` 1(CR-G3) · main 기존(§8) |
| `python3 docs/_shared/review/r1/run_all.py > …; echo $?` · r2 | r1 = 0(`R1 ALL PASS` — 처음 1회 REF-D: 메모의 아직 없는 결정 번호를 풀어 씀) · r2 = 0(`r2/out` 변경은 되돌림) |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out …` | `PLANNED_TESTS RESULT: PASS total=656 r4=pass` |
| **`tools/ci/run_ci.sh --phase 4`(커밋 `e2ef9cd`, 깨끗한 트리)** | run **`20261208T114957Z-e2ef9cd-yhvq`** — `CI_VERDICT RESULT: FAIL failed_checks=4` = V2·V5(C6 실패 4 시험 — 아래) · R1 `required=645 missing=14`(남의 ID: H 4 · K MT-080·081·082·092·093·188 · M MT-194 · I 3) · R3 `not_executed=9`(창 모드) `failed=1`(MT-008 — main 기존). **M1~M7·S1 pass**(main의 CLI) · V3 `CHECK files=547 errors=0` · V6 `xml=1274 static=1274` · V11 orphans 0 · L1 `violations=0 files=629` · T1·PI·R2·R4·R5·G1(dirty False) pass. **내 15 ID = 모두 실행·통과**(missing·not_executed·failed 어디에도 없음) |

- C6 `Overall Summary: 1274 test cases | 0 errors | 9 failures`의 실패 시험 4개 = main 기존 3(§8: K 몫 `test_module_boot_fixtures` 2 · M 몫 MT-008) + **`test_puzzle_assembly`의 목적지 규칙 1(CR-G3 — 경로 추가로 바뀐 남의 시험)**. 그 밖 P1~P3·P4 시험 깨짐 0.

- PENDING 줄(이 가지 — N-G08): `IT_MR_SCREEN PENDING` 4(MT-155 · IT-MR-01 ×2 · IT-MR-05) · `LK_T07 PENDING OFF-1` 1 · `LK_T07 PENDING OFF-2` 1.
- 진단(N-G10): 같은 허브↔퍼즐 회차를 SceneManager·StageManager로 직접 돌리면 object_count 불변, GameManager로 돌려도 회차 안 단언을 빼면 불변 — 늘어난 수 = 단언 객체.

### 5.1 변이 점검(일부러 고장 → 해당 suite → 되돌림, `build/scratch/p4g/mut.sh`)

| 변이 | 실패한 시험 |
|---|---|
| 허브 입구 검사 끔(검사 결과를 늘 통과로) | MT-156 · (보조) probe 갈래 |
| S6 새로 쥔 범위 놓기 끔 | MT-156(has_cached·범위 목록) · (보조) probe 갈래 |
| T18 details에 SceneManager 오류 값 안 옮김 | MT-156(missing) |
| SCREEN_ROUTES에서 HUB 뺌 | ES-T03 · ES-T10 · ES-T14 |
| S2 `HookHost.release_all()` 뺌 | **잡지 못함** — HookHost가 스텁(P4-H 본문)이라 관찰할 것이 없다. P4-H 병합 뒤 MT-080 계열·허브 훅 시험 몫(CR-G2) |

## 6. 변형 실행

| ID | 이번 | 원형 |
|---|---|---|
| ES-T03 | **원형**(P3 변형 = 목적지 메인 메뉴 → 이번 = 실제 W1 허브) | — (PHASE4_PLAN 부록 B-1 재실행 완료, run = §5 CI) |
| ES-T10 | **원형**(섬·월드맵 행 → 실제 허브·월드맵 + 허브 일시정지 → 메인 메뉴 — N-G06) | — (같음) |
| MT-150 | P4 변형 — 실제 W1 + `tests/fixtures/modules/valid/*` + resources_missing 사례 1(썸네일 없는 sky_garden_min 메모리 사본) | P5(실제 4개) |
| IT-MR-02 · IT-MR-03 · LK-T04 | P4 변형 — 실제 W1 ↔ 견본 robo_factory(해금 = 저장 견본 `p4_w1_through_s10.json`) | P5(실제 W2) |
| IT-MR-01 | 원형(P4의 실제 res://modules = W1 하나) + 보조 순서 확인(W1 + 견본 W2 + valid 둘) | — |

## 7. Mock / 실제 구분

- **실제**: 셸 전부(App.boot · CompositionRoot · SceneManager · UIManager · InputManager · Main 트리 일시정지 · 일시정지 메뉴 · 퍼즐 화면 · PuzzleStage) · W1 모듈 파일 ·
  WorldHubController · HookHost(스텁 — 본문 P4-H) · ModuleService·Validator(부팅, CoreCatalogIndex 색인) · ResModuleSource · WorldManager · GameManager · StageManager ·
  평가 사슬 · SaveManager · ResourceManager · CoreDataLoader · GodotTranslationAdapter · FileSaveStorage(IT-SL-09 · ES-T14 · MT-150 보고 파일 FileModuleReportSink) ·
  IT-SL-10 = 실제 게임 프로세스 3개(격리 HOME).
- **대역**: TestServices(FakeClock · FakePlatform(디버그 빌드) · InMemorySaveStorage · MemoryLogSink) · module_probe = null(입구 검사 = SceneState 마커) /
  FakeModuleProbe(입구 probe 갈래 시험) · InMemoryModuleSource(MT-150 격리 사례 · MT-156 W1 사본 — 씬은 실제 파일).
- **제품 GodotModuleProbe 입구 경로**는 이 가지 시험이 돌리지 않는다(MT-188 — P4-K 몫).

## 8. main 기존 실패(Queen 지시 — 내 판정에서 무시)

- P4-K 몫: `tests/integration/module/test_module_boot_fixtures.gd`의 `test_fixture_modules_are_canonical_with_zero_issues`·`test_release_build_boot_skips_lexical_but_debug_boot_runs_it`(+ K 몫 하나 — 이 가지 실행에서는 보이지 않음).
- P4-M 몫: MT-008 `test_hook_module_loads_full_with_three_hook_kinds`.

## 9. Queen 결정 요청

- ~~**Q-G1**~~ → Queen 결정: G가 고친다(§10).
- **Q-G2** N-G03(화면 미등록 → clear + WARN)을 P4-U 병합 뒤에도 남길지(남겨도 쓰이지 않음) — 단계 6 정리 후보.
- **Q-G3** N-G09: IT-MR-05 견본을 P4-K `scenes_exec/exec_world`로 합칠지(그 모듈 스테이지를 깨끗하게 하면 하나로 쓸 수 있다).

## 10. Queen 검토 뒤 (병합 전 두 가지)

- main 병합(bd55e83 — P4-K·M 2차) = 병합 커밋 5a1f294, 충돌 0. 조립 루트의 GodotModuleProbe 생성(rules, logger)은 바뀐 생성자와 그대로 맞음
  (관문을 끄는 시험 전용 생성은 쓰지 않음 — CR-K4 계층 규칙).
- **Q-G1 → G가 고침**(이 파일 단계 3 소유 = G, Queen 지시): `tests/integration/coding/test_puzzle_assembly.gd`의 `test_pause_menu_shows_only_reachable_destinations` —
  이름·뜻 그대로, 목적지 집합만 원형으로: has_destination이 여섯 종류 모두 참 · 퍼즐 일시정지에 `ToHub` · 보이는 떠나는 항목마다 그 목적지 Route가 표에 있음
  (D-061 원칙 그대로 — 섬으로 = HUB·WORLD_MAP, 월드맵 = WORLD_MAP) · 표 = 실제 전환(견본 engine_lab으로 WORLD_MAP·HUB 요청이 끝까지 처리 — 실패 0).
  그 suite `6 test cases | 0 failures`.
