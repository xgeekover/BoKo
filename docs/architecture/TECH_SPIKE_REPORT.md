# BoKo Phase 0 — 기술 스파이크 보고서 (Godot 4.7.2 기술 검증)

> 상태: **완료 (Phase 0 검토 대기)** — 항목 1~9 모두 실행. 실행하지 못한 부분은 §12 "미실행·미확인"에 따로 모았다.
> 작성: A1 기술 스파이크 · 2026-11-28

## 요약 — 항목별 한 줄 결론

| # | 항목 | 결론 (측정값) |
|---|---|---|
| 1 | headless 종료 코드 | 파싱 오류·push_error·호출된 함수의 런타임 오류·`--check-only` 오류가 **모두 exit 0**, 진입 함수 런타임 오류·`assert(false)` 는 **끝나지 않음**. `quit(n)` 만 믿을 수 있고, `Logger`(`OS.add_logger`)로 오류를 7/7건 잡아 직접 판정 가능 |
| 2 | 첫 import·class_name | import 전 `class_name` 미해석(exit 0), `--import` 2.3 s 후 해석. 새 class_name 추가 후 재import 안 하면 다시 실패 → CI는 **매번 `--import` 먼저** |
| 3 | Compatibility 렌더 | M4(저사양 아님) 1280×720 vsync 끔: opengl3 그림자 끔 219 / 켬 167 FPS, ANGLE 182 / 151 FPS, 타일 MultiMesh로 draw call 1,176→32·287 FPS. 정적 메모리 90 MB, VRAM 14 MB, RSS 190~280 MB |
| 4 | 테스트 프레임워크 | GUT 9.7.1: 깨진 테스트 파일을 **조용히 건너뛰고 exit 0**. GdUnit4 6.2.3: 설정 1줄 추가 시 4/4 시나리오 정확(실패 100, 파싱 오류 105). 둘 다 MIT, 둘 다 import 전 exit 0 |
| 5 | 모듈 JSON·PCK | `res://modules/*/manifest.json` 나열·읽기가 PCK·내보낸 앱에서 동일. **`.json` 은 필터 없이도 PCK에 포함**(4.7.2에서 JSON은 리소스 형식). 내보낸 빌드에서 `DirAccess` 는 `icon.png.import`·`prop.tscn.remap` 을 돌려줌 → `ResourceLoader.list_directory()` 사용. JSON 오류 줄은 **0 기준** |
| 6 | 런타임 번역 | JSON→`Translation`→`TranslationServer` 등록·`set_locale` 전환·`tr()`·별도 도메인 모두 동작. 없는 키는 키 문자열 그대로. 기본 폰트엔 한글 없음(macOS는 시스템 fallback으로 보임) |
| 7 | GDScript 4.7 | 정적 타입·typed Array/Dictionary·`@abstract` 클래스/메서드·RefCounted 순수 클래스·타입 시그널·await·가변 인자 동작. `trait`/`interface` 없음. ⚠️ `load(path).new()` 는 추상 클래스도 만들어짐 |
| 8 | 린트·포맷 | gdtoolkit 4.5.0이 4.7 문법 8/8 파싱, 포맷 결과도 Godot에서 정상. 의미 검사는 Logger 기반 `check_scripts.gd`(깨끗 0 / 깨짐 1) |
| 9 | Linux·Windows 내보내기 | macOS에서 둘 다 exit 0(ELF x86-64 73.5 MB, PE32+ 109 MB). 실행은 불가(미확인) |

## 0. 문서 정보

- **목적**: Godot 4.7.2-stable로 BoKo를 만들 때 필요한 엔진 동작을 실제로 실행해 확인하고, Phase 1의 프로젝트 설정·CI 순서·테스트 판정 방법을 권고한다.
- **범위**: headless 종료 코드, class_name 가져오기 순서, Compatibility 렌더러 실측, 테스트 프레임워크 비교, 모듈 JSON 나열(PCK 포함), 런타임 번역, GDScript 4.7 문법, 린트 도구, Linux/Windows 내보내기.
- **관련 문서**: `docs/_shared/BRIEF.md`(D-001, D-002, D-008, D-009, D-010, D-012), `docs/_shared/ORIGINAL_SPEC.md` §3 · §10 · §13 Phase 0 · §14, `docs/adr/ADR-0001-engine-godot-4-7-compatibility-renderer.md`, `docs/adr/ADR-0002-test-framework-and-ci-verdict.md`
- **관련 REQ ID**: PRD(A3)가 아직 REQ ID를 확정하지 않았다 → 확정되면 성능(§10)·테스트(§14)·다국어(§11.2)·모듈(§7) 영역 ID를 여기에 연결한다.

## 1. 실험 환경

| 항목 | 값 |
|---|---|
| 엔진 | `godot --version` → `4.7.2.stable.official.ed1daf0bf` (`/opt/homebrew/bin/godot`, 에디터 빌드) |
| 내보내기 템플릿 | `~/Library/Application Support/Godot/export_templates/4.7.2.stable` (읽기만 함) |
| 머신 | macOS 27.2 · Apple M4 · 16 GB · arm64 — **고사양 개발 머신이다. 여기서 잰 FPS는 저사양 기준값이 아니다** |
| 격리 | 모든 실행은 `HOME=<scratch>/A1/home` 으로 띄웠다(래퍼 `spike/tools/g`). 그래서 editor settings·`user://`·셰이더 캐시가 사용자 홈이 아니라 스크래치에 생긴다. 내보내기 템플릿은 심볼릭 링크로 읽기만 한다 |
| 타임아웃 | macOS에는 `timeout` 이 없어 perl 래퍼 `spike/tools/to`(N초 뒤 SIGKILL, 종료 코드 124)를 썼다 |
| 동시 부하 | 다른 Phase 0 작업자가 같은 머신에서 동시에 Godot를 돌렸다(load average 2.7~4.9). 렌더 측정 편차가 큰 이유 중 하나다 |

스크래치 경로: `<scratchpad>/A1/` (이하 `<A1>`). 재현에 필요한 스크립트 사본은 `docs/architecture/spike/` 에 있다.

---

## 2. 항목 1 — headless 스크립트 실행과 종료 코드

### 2.1 실행 방법

```bash
# spike/exit_codes/ 의 스크립트를 빈 프로젝트(project.godot 하나)에 두고
to 15 g --headless --path . --script res://<case>.gd < /dev/null; echo $?
```

### 2.2 결과 (모두 실측)

| # | 경우 | 스크립트 | 종료 코드 | 실제 출력 요지 |
|---|---|---|---|---|
| a | 정상 `quit(0)` | `ok.gd` | **0** | 정상 |
| b | `quit(1)` | `quit1.gd` | **1** | 정상 |
| c | 진입 스크립트 파싱 오류 | `parse_error.gd` | **0** ⚠️ | `SCRIPT ERROR: Parse Error: Unexpected "Indent"` → `Failed to load script` 후 그냥 종료 |
| c2 | 정적 타입 오류(`var x: int = "a"`) | `typed_err.gd` | **0** ⚠️ | 파싱 단계 오류로 처리 → c와 같음 |
| c3 | 깨진 스크립트를 `preload` | `preload_broken.gd` | **0** ⚠️ | 진입 스크립트까지 로드 실패 |
| c4 | 깨진 스크립트를 런타임 `load()` | `load_broken.gd` | **0** ⚠️ | `load()` 가 **null이 아닌 GDScript 객체를 돌려줌**(사용하면 터짐) → null 검사로 못 잡는다 |
| d1 | `_init` 안 런타임 오류(null 메서드 호출) 뒤에 `quit(0)` | `runtime_null_noquit.gd` | **종료 안 함(무한 대기)** → 타임아웃 124 ⚠️ | 오류가 난 함수가 그 자리에서 중단 → `quit()` 에 도달 못 함 |
| d2 | 호출된 함수 안 런타임 오류 | `runtime_null_callee.gd` | **0** ⚠️ | 오류 함수만 중단되고 **호출자는 기본값(0)을 받아 계속 실행** |
| d3 | `_process` 안 런타임 오류(없는 Dictionary 키) | `runtime_in_process.gd` | **0** ⚠️ | 그 프레임 함수만 중단, 다음 프레임 정상 |
| e | `push_error()` + `printerr()` 뒤 `quit(0)` | `push_error.gd` | **0** ⚠️ | `ERROR: this is push_error` 출력만 |
| f | `assert(false)` 뒤 `quit(0)` | `assert_false.gd` | **종료 안 함** → 124 ⚠️ | 디버그 빌드(에디터 바이너리)에서 assert 실패 = 함수 중단. 릴리스 템플릿에서는 assert가 제거된다(공식 문서 동작, 이번엔 미실측) |
| g | `--scene` 으로 연 씬의 스크립트 파싱 오류 | `scene_parse.tscn` | **종료 안 함** → 124 ⚠️ | 스크립트 없는 노드로 씬이 계속 돈다 |
| h | 씬에서 `get_tree().quit(2)` | `scene_quit2.tscn` | **2** | 정상 |
| i | `--check-only --script` 파싱 오류 | `parse_error.gd` | **0** ⚠️ | 오류는 출력하지만 종료 코드에 반영 안 됨 |
| i2 | `--check-only` 로 깨진 의존 스크립트 | `broken_dep.gd` | **0** ⚠️ | 같음 |
| j | `-d`(로컬 디버거) + 런타임 오류, stdin=/dev/null | `runtime_null_callee.gd` | **134** (SIGABRT) | `debug>` 프롬프트에서 EOF → `handle_crash: signal 11`. CI에서 `-d` 금지 |
| k | `OS.exit_code = 3` | `exit_code_prop.gd` | **0** | 4.7에 `OS.exit_code` 없음(파싱 오류). 종료 코드는 `SceneTree.quit(code)` 로만 정한다 |
| l | **Logger로 오류 수집 후 직접 판정** | `logger_probe.gd` | **1** ✅ | `OS.add_logger()` 로 등록한 `Logger` 하위 클래스가 push_error·push_warning·런타임 SCRIPT ERROR·`load()` 파싱 오류·typed array 타입 오류 등 **7건을 모두 잡음** → 스크립트가 `quit(1)` |

Logger가 받은 `error_type` 값(실측): `push_error`·엔진 오류 = `0`(ERROR_TYPE_ERROR), `push_warning` = `1`(WARNING), GDScript 런타임·파싱 오류 = `2`(SCRIPT). (`3` = SHADER, 이번엔 발생시키지 않음)

### 2.3 결론

- **"실패해도 exit 0" 함정은 4.7.2에서도 그대로 있다.** 파싱 오류, push_error, 호출된 함수의 런타임 오류, `--check-only` 오류가 모두 0으로 끝난다.
- 그보다 더 나쁜 함정: **진입 함수에서 런타임 오류·assert 실패가 나면 프로세스가 끝나지 않는다**(무한 대기). 외부 타임아웃이 없으면 CI가 멈춘다.
- 종료 코드가 의미를 갖는 경우는 **스크립트가 직접 `quit(n)` 을 부른 경우뿐**이다.

### 2.4 테스트 러너 판정 권고 (ADR-0002에 반영)

CI는 다음을 **모두** 만족해야 "통과"로 본다. 하나라도 어긋나면 실패.

1. 외부 타임아웃 안에 끝났다(타임아웃 = 실패).
2. 종료 코드 = 0.
3. 결과 파일(JUnit XML)이 **이번 실행에서 새로** 만들어졌고, `tests` 수가 기대 최소값 이상, `failures`·`errors` = 0.
4. 로그에 `SCRIPT ERROR:` / `Parse Error:` / `Failed to load script` 가 없다(테스트 프레임워크가 못 보는 파싱 오류 대비).
5. 테스트 실행 전 별도 "스크립트 전수 로드" 단계에서 Logger 오류 0건.

---

## 3. 항목 2 — 첫 import 와 class_name

### 3.1 결과

| 단계 | 명령 | 종료 코드 | 결과 |
|---|---|---|---|
| import 전(`.godot/` 없음) | `g --headless --path . --script res://main.gd` (main이 `Greeter.new()` 사용) | 0 ⚠️ | `Parse Error: Identifier "Greeter" not declared in the current scope.` — 실행 안 됨 |
| import 전 | `ProjectSettings.get_global_class_list()` | 0 | `[]` (전역 클래스 0개) |
| 첫 import | `g --headless --path . --import` | 0 | 2.31 s. `.godot/global_script_class_cache.cfg` 생성(Greeter 등록) |
| import 후 | 같은 main.gd | 0 | `RESULT hello boko` ✅ |
| import 후 **새 class_name 파일 추가**, 재import 없이 실행 | `main2.gd` (`Farewell.new()`) | 0 ⚠️ | `Identifier "Farewell" not declared` — **캐시가 낡으면 실패** |
| 재import 후 | 같은 명령 | 0 | 정상 |
| 대안 | `g --headless --path . --editor --quit` | 0 | 캐시가 똑같이 만들어짐 |
| 파싱 오류가 있는 class_name 파일을 두고 import | `--import` | 0 ⚠️ | **오류 출력 없음**, 깨진 클래스도 캐시에 등록됨 → import는 검증 단계가 아니다 |
| `--script` 실행만 할 때 | — | — | `.godot/` 를 만들지 않는다(캐시를 갱신하지 않음) |

### 3.2 CI 순서 권고

```text
1) git checkout (깨끗한 상태, .godot/ 는 .gitignore)
2) godot --headless --path . --import            # 전역 클래스 캐시·리소스 import (항상, 매 실행)
3) godot --headless --path . --script res://tools/ci/check_scripts.gd   # 모든 .gd 를 load 하고 Logger 오류 0건인지 확인 → quit(0/1)
4) 테스트 프레임워크 실행 (JUnit XML 출력)
5) 판정 스크립트: 타임아웃·종료 코드·JUnit 내용·로그 grep (§2.4)
```

- `.godot/` 캐시를 CI 캐시로 재사용하지 않는다(낡은 캐시 = 위 표의 "Farewell" 실패). 재사용하더라도 2)는 반드시 돈다.

---

## 4. 항목 3 — Compatibility 렌더러 실측

### 4.1 테스트 씬 (`spike/render/render_bench.gd`)

- 지형 타일 24×24 = **576개** (BoxMesh, 팔레트 재질 4종). `tile_mode=nodes` 는 타일마다 MeshInstance3D 1개(순진한 방식), `tile_mode=multimesh` 는 재질별 MultiMesh 4개.
- 나무 **1,500그루** = MultiMesh 1개(줄기·수관 2 surface, 로우폴리).
- 물 평면 1개, ProceduralSky, DirectionalLight3D 1개(그림자 끔/켬, ORTHOGONAL, 최대 거리 60 m), 카메라가 천천히 회전.
- UI: PanelContainer + Label(한글 포함) + 64 px 높이 Button 4개.
- 창 모드 1280×720, `--disable-vsync`(+ 프로젝트 `vsync_mode=0`), MSAA 끔. 워밍업 2 s → 측정 5 s → JSON·PNG 저장 → `quit(0)`. 안전망 타이머 9.5 s에 `quit(3)`, 외부 타임아웃 20 s.

```bash
cd <A1>/p3_render
g --path . --rendering-driver opengl3 --disable-vsync --windowed --resolution 1280x720 \
  -- --shadows=on --tile_mode=nodes --label=X --out=<A1>/results/rep/X
```

모든 실행이 종료 코드 0, 남은 Godot 프로세스 없음(`pgrep` 확인).

### 4.2 드라이버 확인 (실행 로그 첫 줄)

| 드라이버 | 엔진이 출력한 API |
|---|---|
| `opengl3` | `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4` (Apple의 GL→Metal 변환 계층) |
| `opengl3_angle` | `OpenGL API OpenGL ES 3.0 (ANGLE 2.1.1 git hash: aaebda1c5a40) - Compatibility - ANGLE Metal Renderer: Apple M4` |

### 4.3 측정값 (설정당 3회, 중앙값. 괄호는 최소–최대)

| 설정 | 평균 FPS | 프레임 ms 평균 | p95 ms | p99 ms | draw calls/프레임 | 오브젝트/프레임 | 프리미티브/프레임 | 정적 메모리 MB | 비디오 메모리 MB | 프로세스 RSS MB | 노드 수 | 오브젝트 수 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| opengl3 · 그림자 끔 · 타일 노드 | 219 (193–311) | 4.57 | 7.89 | 11.04 | 597 | 714 | 114,024 | 89.9 | 14.3 | 188 | 594 | 2,111 |
| opengl3 · 그림자 켬 · 타일 노드 | 167 (150–172) | 5.99 | 10.10 | 11.94 | 1,176 | 1,293 | 227,438 | 90.0 | 14.3 | 278 | 594 | 2,111 |
| opengl3 · 그림자 켬 · 타일 MultiMesh | 287 (282–292) | 3.48 | 5.66 | 8.51 | **32** | 153 | 227,446 | 87.6 | 14.4 | 274 | 22 | 1,543 |
| ANGLE · 그림자 끔 · 타일 노드 | 182 (176–221) | 5.50 | 7.14 | 7.72 | 597 | 720 | 114,036 | 89.9 | 14.3 | 271 | 594 | 2,111 |
| ANGLE · 그림자 켬 · 타일 노드 | 151 (128–175) | 6.63 | 8.99 | 10.21 | 1,176 | 1,299 | 227,450 | 89.9 | 14.3 | 273 | 594 | 2,111 |
| ANGLE · 그림자 켬 · 타일 MultiMesh | 265 (241–284) | 3.78 | 4.94 | 5.81 | **32** | 159 | 227,458 | 87.6 | 14.3 | 269 | 22 | 1,543 |
| (참고) Forward+ / Metal · 그림자 켬 · 타일 노드, 1회 | 381 | 2.62 | 3.78 | 7.91 | 48 | 1,287 | 227,426 | 102.6 | 136.0 | 273 | 594 | 2,118 |

- 측정 모니터: `Performance.TIME_FPS`, `MEMORY_STATIC`, `RENDER_VIDEO_MEM_USED`, `RENDER_TOTAL_DRAW_CALLS_IN_FRAME`, `RENDER_TOTAL_OBJECTS_IN_FRAME`, `RENDER_TOTAL_PRIMITIVES_IN_FRAME`, `OBJECT_COUNT`, `OBJECT_NODE_COUNT` (60프레임마다 표본, 중앙값). 프레임 시간은 `_process` 사이 `Time.get_ticks_usec()` 차이. RSS는 종료 직전 `ps -o rss=`.
- 원자료: `spike/results/render_json/*.json`(설정별 3회 + Forward+ 참고 1회), 요약 `spike/results/render_rep_summary.md`. 스크린샷(960 px로 축소): `spike/screenshots/render_opengl3_shadow_on.png`, `render_angle_shadow_on.png`, Forward+ 참고 `render_ref_forwardplus.png`. 스크린샷은 `get_viewport().get_texture().get_image().save_png()` 로 저장.
- 같은 스크립트의 첫 측정(1회씩, 반복 전)에서는 opengl3 그림자 끔 310 FPS / 켬 201 FPS로, 반복 측정 중앙값과 차이가 컸다 → 한 번 측정한 값은 믿지 않고 반복 중앙값을 쓴다.

### 4.4 해석

1. **이 머신에서는 어떤 설정도 60 FPS 목표를 크게 넘는다 — 저사양 기준값이 아니다.** 저사양(내장 GPU·OpenGL 3.3급) 실측은 Phase 7 대상(미실행).
2. **Compatibility 렌더러는 같은 메시·재질을 자동으로 묶지 않는다**: 타일 576개를 노드로 두면 draw call 597(그림자 켜면 1,176). 재질별 MultiMesh로 바꾸면 **32**로 줄고 FPS가 167→287로 오른다. Forward+는 자동 인스턴싱으로 48. → **퍼즐 보드·섬 지형 타일은 MultiMesh(또는 메시 병합)로 그리는 것을 아키텍처 규칙으로 권고.**
3. **DirectionalLight 그림자 1개 = draw call·프리미티브 약 2배**(그림자 패스). 저사양 설정에서 그림자 끄기 옵션 필요.
4. `opengl3` 가 ANGLE보다 대체로 약간 빠르다(노드 타일 기준 중앙값 10~20 %). 그러나 실행 간 편차(최대 ±30 %)가 그 차이보다 크므로 "유의미하게 빠르다"고 단정하지 않는다.
5. 메모리: 정적 메모리 약 90 MB, 비디오 메모리 약 14 MB(Forward+는 136 MB), 프로세스 RSS 190~280 MB → 원문 §10 "1 GB 이내" 목표 대비 여유가 크다(이 씬 기준).
6. **색감 차이**: 같은 씬·같은 조명 값이 Compatibility에서 Forward+보다 밝고 채도가 낮게 나온다(스크린샷 비교). 아트·조명 값은 Compatibility에서 직접 맞춰야 한다(Forward+에서 맞춘 값을 옮기지 말 것).

---

## 5. 항목 4 — 테스트 프레임워크 비교

### 5.1 GUT 9.7.1 (실측 완료)

- 출처: <https://github.com/bitwes/Gut> README 버전 표 — `9.7.1 (godot_4_7 branch) | 4.7.x`. 받은 파일: `https://github.com/bitwes/Gut/archive/refs/tags/v9.7.1.zip` (1,118,303 B, SHA-256 `14969aa46adc84aa08cdd21b9f6d1a64addd92ae60b36f02d0521ed305aa4086`). 릴리스 태그의 target = `godot_4_7`.
- 라이선스: MIT (`addons/gut/LICENSE.md`). 설치 크기: `addons/gut` 3.2 MB, 파일 259개(GDScript 약 19,700줄).
- 실행: `g --headless --path . -s res://addons/gut/gut_cmdln.gd -gdir=res://<dir> -gexit -gjunit_xml_file=res://reports/<dir>.xml`

| 시나리오 | 종료 코드 | JUnit XML | 판정 정확? |
|---|---|---|---|
| import 전에 실행 | **0** ⚠️ | 없음 | ❌ `ERROR: Some GUT class_names have not been imported` 출력 후 **테스트 0개로 exit 0** |
| 통과 1개 | 0 | 생성(`tests="1" failures="0"`) | ✅ (0.91 s) |
| 통과 1 + 실패 1(assert_eq) | **1** | 생성(`failures="1"`, 실패 메시지·줄 번호) | ✅ |
| 테스트 안 `push_error` 만 | **1** | 생성(`Unexpected Errors: <push_error>`) | ✅ (기본 `failure_error_types = ["engine","gut","push_error"]`, Logger 사용) |
| 테스트 안 런타임 null 오류 | **1** | 생성(`<engine-2>Cannot call method...`), 다음 테스트는 계속 실행 | ✅ |
| **테스트 파일 자체 파싱 오류** | **0** ⚠️ | 생성되지만 **그 파일이 빠진 채** `failures="0"` | ❌ `[GUT WARNING]: Ignoring script ... because it does not extend GutTest` → "All tests passed!" |

### 5.2 GdUnit4 6.2.3 (실측 완료)

- 출처: <https://github.com/godot-gdunit-labs/gdUnit4> (구 MikeSchulze/gdUnit4가 옮겨진 곳, GitHub API `full_name` 확인). README 호환 표: `v6.2.x | v4.5 … v4.7, v4.7.1`, `master (v7.0.0) | v4.7, v4.7.1, v4.8.dev7`. **4.7.2는 표에 없음**(패치 버전이라 호환으로 추정, 아래 실측에서 문제 없음). 받은 파일: `https://github.com/godot-gdunit-labs/gdUnit4/archive/refs/tags/v6.2.3.zip` (474,730 B, SHA-256 `8fb1a298af110be6d73067af66132bf036049deb6d5929d4a16756e18d2228bb`). 2026-11-01 릴리스(Latest).
- 라이선스: MIT (`addons/gdUnit4/LICENSE`, GitHub API `license.spdx_id = MIT`). 설치 크기: `addons/gdUnit4` 1.8 MB, 파일 272개 → **import 후 2.7 MB, 516개**(zip에 `.uid` 파일이 없어 import 때 애드온 폴더 안에 `.uid` 가 생성됨 → 저장소에 함께 커밋해야 함). GDScript 약 27,500줄.
- 실행: `g --headless --path . -s res://addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://<dir> -rd res://reports_<dir>` → `reports_<dir>/report_1/results.xml` + HTML 보고서.
- 종료 코드 상수(`GdUnitTestSessionRunner.gd`): 0 성공, 100 실패/오류, 101 경고, 103 headless 거부, 104 Godot 버전 미지원, 105 스크립트 오류 감지.

| 시나리오 | 종료 코드 | JUnit XML | 판정 정확? |
|---|---|---|---|
| import 전에 실행 | **0** ⚠️ | 없음 | ❌ 러너 스크립트 자체가 `Could not find type "GdUnitTestCIRunner"` 파싱 오류 → exit 0 |
| headless에서 `--ignoreHeadlessMode` 없이 | 103 | 없음 | (의도된 거부. CI에는 플래그 필수) |
| 통과 1개 | 0 | 생성 | ✅ (0.64 s) |
| 통과 1 + 실패 1 | **100** | 생성(`failures="1"`, 기대값·실제값·줄 번호) | ✅ |
| 테스트 안 `push_error` 만 (기본 설정) | **0** ⚠️ | 생성, PASSED | ❌ 기본값 `gdunit4/report/godot/push_error = false` |
| 같은 경우 + `project.godot` 에 `[gdunit4] report/godot/push_error=true` | **100** | 생성(`errors=1`) | ✅ |
| 테스트 안 런타임 null 오류 | **100** | 생성. 단 **`<error type="ABORT">` 로 기록되고 루트 `<testsuites>` 에는 `errors` 속성이 없음**(`failures="0"`). testsuite 수준에만 `errors="1"` | ✅ (종료 코드 기준) / XML 판정은 `<error>`·`<failure>` 요소 수를 세야 함 |
| **테스트 파일 자체 파싱 오류** | **105** | 만들지 않음 | ✅ `Script errors were detected during test discovery!` |

### 5.3 비교 요약

| 기준 | GUT 9.7.1 | GdUnit4 6.2.3 |
|---|---|---|
| 4.7 대응 근거 | README에 `godot_4_7` 브랜치·4.7.x 명시 | README에 4.7·4.7.1 명시(4.7.2 미표기) |
| 라이선스 | MIT | MIT |
| 설치 크기 | 3.2 MB / 259 파일 | 1.8 MB / 272 파일(import 후 2.7 MB / 516) |
| 통과 → exit | 0 | 0 |
| 실패 → exit | 1 | 100 |
| JUnit XML | `-gjunit_xml_file` 지정 경로에 생성 | `-rd` 아래 `report_N/results.xml` (+HTML) |
| push_error를 실패로 | ✅ 기본 | ⚠️ 설정 필요(`gdunit4/report/godot/push_error=true`), 설정 후 ✅ |
| 런타임 오류를 실패로 | ✅ | ✅ (XML에서는 `<error>`) |
| 테스트 파일 파싱 오류 | ❌ **조용히 건너뛰고 exit 0** | ✅ exit 105 |
| import 안 한 상태 | ❌ exit 0 | ❌ exit 0 |
| headless | 그대로 됨 | `--ignoreHeadlessMode` 필요 |
| 4가지 오류 시나리오 정확 판정(설정 후, import 후) | 3/4 | 4/4 |

**결론**: 두 프레임워크 모두 **종료 코드만으로는 믿을 수 없는 경우가 있다**(import 전 exit 0은 공통). 설정 한 줄을 더하면 GdUnit4가 이번에 만든 오류 시나리오를 모두 맞게 판정했다. → ADR-0002에서 GdUnit4 6.2.3 + 외부 판정 래퍼를 제안한다.

---

## 6. 항목 5 — 모듈 시스템 관련 동작 (JSON 나열·PCK)

### 6.1 준비 (`spike/modules/`)

```text
modules/adventure_island/  manifest.json, stage_01.json, locales/{ko,en}.json, icon.png(이미지, import 대상), prop.tscn, notes.txt(비리소스 파일)
modules/robo_factory/      manifest.json
modules/broken_mod/        manifest.json  ← 4번째 줄에 쉼표 빠짐
modules/no_manifest/       readme.json    ← manifest 없음
scan.gd / scan.tscn        DirAccess·ResourceLoader·FileAccess·JSON 으로 위를 훑어 SCAN_RESULT JSON 출력 후 quit(0)
```

내보내기 프리셋 2개(`spike/modules/export_presets.cfg`): `macOS`(`include_filter="*.json, *.txt"`), `macOS_no_json_filter`(`include_filter=""`). 둘 다 `export_filter="all_resources"`.

### 6.2 결과

| 확인 | 명령 | 결과 |
|---|---|---|
| (a) 프로젝트 폴더에서 나열 | `g --headless --path .` | `DirAccess.get_directories_at("res://modules")` → 4개 폴더. manifest 있는 3개 읽음, `no_manifest` 는 `file_exists=false` |
| (a) JSON 오류 줄 번호 | 같은 실행 | `JSON.new().parse()` → `Parse error`, `get_error_message()="Expected ','"`, **`get_error_line()=3`** (실제 4번째 줄) |
| (a) 줄 번호 기준 확인 | `spike/exit_codes/json_line.gd` | 1번째 줄 오류 → `0`, 2번째 → `1`, 4번째 → `3` ⇒ **`get_error_line()` 은 0부터 센다** (사람에게 보일 땐 +1) |
| JSON 파서 관대함 | 같은 스크립트 | **끝 쉼표 허용**(`{"a":1,}` → OK), **중복 키 허용·뒤 값이 이김**(`{"a":1,"a":2}` → `{a:2}`), **정수도 float**(`3` → `3.0`, `TYPE_FLOAT`) |
| PCK 만들기(필터 있음) | `g --headless --path . --export-pack "macOS" with_filter.pck` | exit 0. PCK 안: 모든 `.json` + `notes.txt` |
| PCK 만들기(필터 없음) | `... --export-pack "macOS_no_json_filter" no_filter.pck` | exit 0. PCK 안: **모든 `.json` 이 그대로 들어 있음**, `notes.txt` 만 빠짐 |
| 필터 함정 | — | `*.txt` 필터가 프로젝트 루트의 로그 파일(`out_*.txt`)까지 PCK에 넣었다 → 필터는 `modules/*/*.txt` 처럼 경로를 좁혀 쓴다 |
| (b) PCK 안에서 나열·읽기 (에디터 바이너리) | `g --headless --main-pack no_filter.pck` (빈 폴더에서) | exit 0. 나열·읽기·JSON 오류 줄 모두 프로젝트 폴더와 같음 |
| (b) **실제 내보낸 앱**에서 | `g --headless --path . --export-debug "macOS" spike.app` → `spike.app/Contents/MacOS/spike_modules --headless` | exit 0. `OS.has_feature("editor")=false`. 나열·JSON 읽기·오류 줄 모두 같음. `.pck` 6,684 B, 앱 178 MB(유니버설 디버그 템플릿) |
| (b) 내보낸 앱의 파일 이름 | 같은 실행 | ⚠️ `DirAccess.get_files_at()` 이 **`icon.png.import`, `prop.tscn.remap`** 을 돌려줌(원래 이름 아님). `FileAccess.file_exists("icon.png")=false`, 하지만 `ResourceLoader.exists("icon.png")=true` 이고 `load()` 됨. **`ResourceLoader.list_directory()` 는 `icon.png`, `prop.tscn`, `locales/` 처럼 원래 이름을 돌려줌** |
| 공식 템플릿에서 `--main-pack` | `spike_modules --headless --main-pack no_filter.pck` | **exit 1**: `--main-pack ... compiled without support for path overrides. Aborting.` → 공식 내보내기 템플릿은 `--main-pack` 불가(에디터 바이너리만 가능) |
| macOS 전체 내보내기 전제 | 첫 시도 | exit 1: `Cannot export for universal or arm64 if ETC2 ASTC texture format is disabled` → `rendering/textures/vram_compression/import_etc2_astc=true` 필요(`--export-pack` 은 이 검사를 하지 않았다) |

### 6.3 결론 (B2 모듈 시스템·A2 아키텍트 참고)

1. `res://modules/*/manifest.json` 스캔은 프로젝트 폴더·PCK·내보낸 앱에서 **똑같이 동작한다**(D-009 성립).
2. 4.7.2에서 `.json` 은 엔진이 아는 리소스 형식(`JSON` 리소스)이라 **필터 없이도 PCK에 들어간다**. 그래도 의도를 드러내려고 `include_filter="modules/*/*.json, localization/*/*.json"` 처럼 **경로를 좁힌 필터를 명시**하길 권고. 엔진이 모르는 확장자(`.txt` 등)는 필터가 없으면 빠진다.
3. 모듈 안의 이미지·씬을 나열할 때 `DirAccess` 를 쓰면 내보낸 빌드에서 `.import`/`.remap` 이름이 나온다 → **나열은 `ResourceLoader.list_directory()`, 존재 확인은 `ResourceLoader.exists()`** 를 쓴다. 비리소스 데이터(JSON)는 `FileAccess` 로 읽는다.
4. Godot `JSON` 은 관대하다(끝 쉼표·중복 키 허용, 숫자는 모두 float). 모듈 검증기(`tools/module_validator`)는 **중복 키 검사·정수 필드 검사를 따로 해야** 한다(원문 §14 "중복 ID"). 오류 줄 번호는 0 기준이므로 +1.

---

## 7. 항목 6 — 런타임 번역

### 7.1 방법 (`spike/i18n/i18n_demo.gd`)

`localization/{ko,en}/core.json` 과 `modules/adventure_island/locales/{ko,en}.json` 을 `FileAccess` + `JSON.parse_string` 으로 읽어 `Translation.new()` → `locale` 지정 → `add_message(key, value)` → `TranslationServer.add_translation()`. 모듈 문자열은 (1) 메인 도메인에 같이 넣는 방법과 (2) `TranslationServer.get_or_add_domain(&"adventure_island")` 별도 도메인에 넣는 방법을 둘 다 시험. import 단계·`.translation` 파일 없음.

```bash
g --headless --path .                                  # tr() 결과만 출력
g --path . --windowed --resolution 960x360 -- --out=<A1>/results/i18n_<mode> --nofb=<dup|deepdup|none>   # 스크린샷 ko/en
```

### 7.2 결과 (headless, exit 0)

| `set_locale()` | `get_locale()` | `tr("core.ui.run")` | `tr("core.greeting").format({name})` | ko에만 있는 키 | 없는 키 | 모듈 키(메인 도메인) | 모듈 키(별도 도메인 `dom.translate`) |
|---|---|---|---|---|---|---|---|
| `ko` | ko | 실행 | 안녕, 보코! | 한국어에만 있는 키 | `core.no_such_key`(키 그대로) | 모험의 섬 | 모험의 섬 |
| `en` | en | Run | Hello, 보코! | **`core.only_ko`(키 그대로)** | 키 그대로 | Adventure Island | Adventure Island |
| `ko_KR` | ko_KR | 실행 | 안녕, 보코! | 한국어에만 있는 키 | 키 그대로 | 모험의 섬 | 모험의 섬 |
| `fr`(번역 없음) | fr | Run | Hello, 보코! | 키 그대로 | 키 그대로 | Adventure Island | Adventure Island |

- `get_loaded_locales()` = `["ko", "en"]`. `ko_KR` 은 `ko` 로 맞춰지고, 번역이 없는 `fr` 은 기본 fallback 로캘 `en`(`internationalization/locale/fallback` 기본값)으로 간다.
- **en에 키가 빠지면 ko로 가지 않고 키 문자열이 그대로 보인다** → 키 누락 검사(모든 로캘의 키 집합 비교)를 모듈 검증기·테스트에 넣어야 한다.
- `TranslationServer.remove_domain(&"adventure_island")` → `has_domain=false`. 별도 도메인은 월드 전환·모듈 비활성화 때 문자열을 통째로 내릴 수 있다. 단 Control의 자동 번역은 노드의 `translation_domain` 을 따르므로(`Object.set_translation_domain`, `Node.set_translation_domain_inherited` API 존재 확인) 도메인을 쓰면 UI 노드에 도메인을 지정해야 한다 — **UI 연결은 미실측**.

### 7.3 한글 글리프 (창 모드 스크린샷)

| 스크린샷 | 내용 |
|---|---|
| `spike/screenshots/i18n_ko.png` (`--nofb=deepdup`) | 기본 폰트(`ThemeDB.fallback_font` = `FontFile`, `allow_system_fallback=true`)로 한글이 **보인다**. Label `text="core.ui.run"` 이 자동 번역되어 "실행", Button "한 단계". 시스템 fallback을 끈 복사본 폰트 줄은 한글이 **두부(□)** |
| `spike/screenshots/i18n_en.png` (`--nofb=deepdup`) | 같은 화면 en: "Run", "Step" |
| `spike/screenshots/i18n_shallow_dup_glyph_cache_bug.png` (`--nofb=dup`) | 아래 "부수 발견"의 깨진 글자 |

- 결론: 기본 폰트에는 한글이 없다. macOS에서 한글이 보인 것은 **OS 시스템 폰트 fallback 덕분**이다. 한글 폰트가 없는 Linux·Windows PC에서는 두부가 될 수 있다(추정 — 해당 OS에서 미실행). → **D-013대로 한글 OFL 폰트를 프로젝트에 넣어 기본 테마 폰트로 지정하는 것이 필수.**
- ⚠️ 부수 발견: 기본 폰트를 `duplicate()`(얕은 복사)해 설정만 바꾸면 **글리프 캐시를 공유해 다른 글자가 깨져 보였다**("Boko"가 "Bₙkₕ"처럼). `duplicate(true)` + `clear_cache()` 로 하면 깨지지 않았다(`i18n_ko.png`·`i18n_en.png`). 폰트 오버라이드 없이(`--nofb=none`) 찍은 화면도 깨지지 않았다 → 원인은 얕은 복사로 추정. → 폰트 변형은 `FontVariation` 을 쓰거나 깊은 복사 + 캐시 초기화.

## 8. 항목 7 — GDScript 4.7 언어 기능

스크립트: `spike/lang/` (`ports/world_port.gd`, `ports/grid_world.gd`, `ports/bad_world.gd`, `main.gd`, `abstract_*.gd`, `trait_try.gd`, `interface_try.gd`, `strict/untyped.gd`). import 후 `g --headless --path . --script res://<file>.gd`.

### 8.1 인터페이스·도메인 코드에 쓸 수 있는 문법 (실측)

| 기능 | 4.7.2 결과 | 실측 근거(출력) | 아키텍트 사용 권고 |
|---|---|---|---|
| 정적 타입(변수·인자·반환) | ✅ | `main.gd` 정상 실행 | 전부 정적 타입(D-001) |
| typed Array `Array[int]`, `Array[Vector2i]` | ✅ | `get_typed_builtin()=2`(INT) | 사용 |
| typed Dictionary `Dictionary[Vector2i, StringName]` | ✅ | `get_typed_key_builtin()=6`(VECTOR2I), `value=21`(STRING_NAME) | 사용(보드 칸 맵 등) |
| `@abstract` 클래스 + `@abstract func` (본문 없음) | ✅ | `WorldPort` 로드 성공, `is_abstract()=true` | **포트(인터페이스)는 `@abstract class_name XxxPort extends RefCounted`** 로 쓴다 |
| 추상 메서드 미구현 하위 클래스 | ✅ 오류로 잡힘 | `Parse Error: Class "BadWorld" must implement "WorldPort.is_blocked()" ... or be marked as "@abstract"` | 컴파일 시 계약 검사 효과 |
| 추상 클래스 정적 생성 `WorldPort.new()` | ✅ 오류로 잡힘 | `Parse Error: Cannot construct abstract class "WorldPort"` | — |
| ⚠️ 추상 클래스 **동적** 생성 `load(path).new()` | ❌ **막히지 않음** | `can_instantiate()=true`, 인스턴스 생성됨, 추상 메서드 호출 → **오류 없이 `null` 반환** | 경로·ID로 동적 생성하는 레지스트리는 `script.is_abstract()` 를 먼저 검사해야 함 |
| 추상 클래스 안 구현 메서드 | ✅ | `describe()` → `WorldPort(GridWorld)` | 공통 헬퍼 가능 |
| `class_name` + `extends RefCounted` 순수 클래스(Node 없음) | ✅ | `GridWorld` 생성·`is RefCounted=true` | 시뮬레이션·인터프리터 도메인(D-005) |
| `is` 타입 검사 / 포트 타입 변수에 대입 | ✅ | `var port: WorldPort = w`, `w is WorldPort=true` | — |
| inner `enum` + `match` + `static func` | ✅ | `GridWorld.step((0,0), Dir.E)=(1,0)` | 방향 enum(D-025) |
| `static var` | ✅ | `created_count=1` | 남용 금지(테스트 간 상태 누수) |
| 타입 있는 시그널 `signal cell_changed(cell: Vector2i, tile: StringName)` + 람다 연결 | ✅ | `events=["(2, 2)=goal"]` | — |
| `await` 코루틴 함수 | ✅ | `await _slow_add(2,3)=5` | 표현 계층(애니메이션 대기)에만. 인터프리터 VM은 await 없음(D-007) |
| `await` 시그널 값 받기 | ✅ | `await done` → 42 | — |
| 가변 인자 `func sum(...values: Array)` | ✅ | `sum(1,2,3,4)=10` | 필요 시 |
| `trait` 키워드 | ❌ 없음 | `Unexpected "trait" in class body` | 쓰지 않는다 |
| `interface` 키워드 | ❌ 없음 | `Unexpected identifier "interface"` | `@abstract` 로 대신 |

### 8.2 경고를 오류로 다루기

- 프로젝트 설정 이름(`--doctool` 로 뽑은 `ProjectSettings.xml` 에서 확인): `debug/gdscript/warnings/<이름>` = `0` 무시 / `1` 경고 / `2` **오류**. "전부 오류" 스위치는 **없다** — 항목마다 2로 지정.
- 주요 항목과 4.7.2 기본값: `untyped_declaration=0`, `inferred_declaration=0`, `unsafe_call_argument=0`, `unsafe_method_access=0`, `unsafe_property_access=0`, `unsafe_cast=0`, `return_value_discarded=0`, `missing_await=0`, `unused_variable=1`, `unused_parameter=1`, `unused_signal=1`, `shadowed_variable=1`, `integer_division=1`, `narrowing_conversion=1`, `unreachable_code=1`, `get_node_default_without_onready=2`, `inference_on_variant=2`, `native_method_override=2`, `onready_with_export=2`, `enable=true`.
- 애드온 제외: `debug/gdscript/warnings/directory_rules` (Dictionary, 기본 `{ "res://addons": 0 }`) — 예전 `exclude_addons` 를 대신하는 설정. 테스트 프레임워크 애드온의 경고가 우리 규칙에 걸리지 않게 해 준다.
- 실측: `untyped_declaration=2`, `unused_variable=2` 를 넣자 `var x = 5` → `Parse Error: Variable "x" has no static type. (Warning treated as error.)`, 안 쓰는 지역 변수도 오류 → 스크립트 로드 실패. 설정을 빼면 같은 스크립트가 실행됨(`STRICT ran x=5`).
- ⚠️ 경고가 오류로 바뀌어도 결국 "파싱 오류"이므로 **`--script` 실행의 종료 코드는 0**(항목 1의 c와 같음). CI의 스크립트 전수 로드 단계(Logger)가 잡아야 한다.

## 9. 항목 8 — 린트·포맷 도구

### 9.1 gdtoolkit

- 설치: `python3 -m venv <A1>/venv && <A1>/venv/bin/python -I -m pip install "gdtoolkit==4.*"` → **gdtoolkit 4.5.0** (PyPI 최신. `pip index versions` 결과 `4.5.0, 4.3.4, …` — 4.6/4.7 전용 릴리스는 없음). 라이선스 MIT, 저장소 <https://github.com/Scony/godot-gdscript-toolkit>. venv 크기 26 MB. 명령: `gdparse`, `gdlint`, `gdformat`, `gdradon`, `gd2py`.
- 대상: 이번 스파이크의 4.7 문법 파일 8개(`@abstract` 클래스·메서드, typed Dictionary, 가변 인자 `...values`, 람다, inner class Logger 등).

| 도구 | 결과 |
|---|---|
| `gdparse` | 8/8 **파싱 성공**(종료 코드 0). `@abstract`, `Dictionary[K, V]`, `func f(...values: Array)` 모두 처리 |
| `gdlint` | 문법 오류 없음. 스타일 지적만: `max-line-length`(기본 100), `class-definitions-order`(enum·static var 순서). 지적이 있으면 종료 코드 1 → CI 게이트로 쓸 수 있음 |
| `gdformat --check` | 7/8 "would be reformatted"(종료 코드 1). 주요 변경: 함수 사이 빈 줄 2개, 긴 호출 줄바꿈, `@abstract` + `class_name` 을 한 줄(`@abstract class_name WorldPort`)로 합침 |
| 포맷 결과가 여전히 Godot에서 돌아가나 | `gdformat` 으로 6개 파일을 고친 뒤 import → `main.gd` 실행 결과 동일, 전수 로드 검사 오류 0건 ✅ |

### 9.2 Godot 쪽 검사

- `--check-only --script` 는 오류를 출력하지만 **종료 코드가 항상 0**(항목 1의 i) → 게이트로 못 쓴다.
- 대안으로 만든 **`spike/ci/check_scripts.gd`**: `res://` 아래 `.gd` 를(애드온 제외) 모두 `ResourceLoader.load(..., CACHE_MODE_IGNORE)` 하고 `Logger` 로 오류를 센 뒤 `quit(0|1)`. 실측: 깨끗한 상태 `CHECK files=6 errors=0` → exit 0, 깨진 파일 하나 추가 → `errors=3`(Parse Error·Failed to load·not instantiable) → **exit 1** ✅. 경고를 오류로 바꾼 설정(항목 7)도 여기서 걸린다.

### 9.3 결론

- 린트·포맷: **gdtoolkit 4.5.0을 쓸 수 있다**(4.7 문법 파싱 확인). 단 4.7 전용 버전이 아니므로 새 문법이 나오면 깨질 수 있다 → 버전을 고정하고(`gdtoolkit==4.5.0`), `gdparse` 실패는 "도구 한계"로 따로 표시. 규칙 설정(`gdlintrc`: 줄 길이 등)은 Phase 1에서 정한다.
- 의미 검사(타입·추상 메서드·경고=오류)는 gdtoolkit이 아니라 **Godot 자체 로드 검사(check_scripts.gd)** 가 정본이다.

## 10. 항목 9 — Linux·Windows 내보내기

프리셋: `spike/modules/export_presets.cfg` 의 `Linux`(`platform="Linux"`, x86_64, `embed_pck=false`), `Windows`(`platform="Windows Desktop"`, x86_64, `embed_pck=false`, `application/modify_resources=false` — rcedit 없이 아이콘·버전 정보 수정을 건너뜀). 필터 `modules/*/*.json, modules/*/locales/*.json`.

| 대상 | 명령 | 종료 코드 | 산출물 | 비고 |
|---|---|---|---|---|
| Linux x86_64 | `g --headless --path . --export-release "Linux" <out>/linux/spike.x86_64` | 0 (1.9 s) | `spike.x86_64` 73.5 MB (`ELF 64-bit LSB executable, x86-64 … for GNU/Linux 5.15.0, stripped`) + `spike.pck` 6.5 KB | PCK 안에 모듈 JSON 모두 있음(`strings` 확인) |
| Windows x86_64 | `g --headless --path . --export-release "Windows" <out>/windows/spike.exe` | 0 (1.4 s) | `spike.exe` 109 MB (`PE32+ executable (GUI) x86-64`) + `spike.pck` 6.5 KB | 경고·오류 출력 없음 |
| macOS (항목 5에서) | `--export-debug "macOS" spike.app` | 0 (2.1 s) | 유니버설 `.app` 178 MB, 템플릿 ad-hoc 서명 유지(`codesign -dv` → `godot.macos.template_debug.arm64`) | `import_etc2_astc=true` 필요 |

- **실행 확인은 하지 않았다(불가)** — macOS 머신이라 Linux ELF·Windows PE를 실행할 수 없다. "내보내기 성공 = 파일 생성 + 형식 확인"까지만 검증했다. 실제 실행·렌더링 확인은 Phase 8의 각 OS 머신(또는 CI 러너)에서 해야 한다.
- macOS 앱의 공증(notarization)·정식 서명은 이번 범위 밖(미실행).

---

## 11. Phase 1 권고

### 11.1 `project.godot` 설정 값 (스파이크 근거가 있는 것만)

```ini
[rendering]
renderer/rendering_method="gl_compatibility"           ; ADR-0001
renderer/rendering_method.mobile="gl_compatibility"
textures/vram_compression/import_etc2_astc=true         ; macOS universal/arm64 내보내기 필수(§6.2 실측)
; gl_compatibility/driver.macos 는 기본값 "opengl3" 유지, fallback_to_angle=true(기본) 유지

[debug]
; D-001 정적 타입 강제 — 실측으로 오류 전환 확인한 2개 + Phase 1에서 조정할 후보
gdscript/warnings/untyped_declaration=2                 ; 실측: "(Warning treated as error.)"
gdscript/warnings/unused_variable=2                     ; 실측
; 후보(미실측, Phase 1에서 실제 코드로 소음 확인 후 결정): unsafe_call_argument, unsafe_method_access,
; unsafe_property_access, unsafe_cast, shadowed_variable, integer_division, narrowing_conversion, return_value_discarded
gdscript/warnings/directory_rules={ "res://addons": 0 } ; 기본값. 애드온은 경고 제외

[gdunit4]
report/godot/push_error=true                            ; ADR-0002 (없으면 push_error가 통과로 처리됨, 실측)

[internationalization]
; locale/fallback 기본값 "en" 이 번역 없는 로캘(fr)을 en으로 보냄(실측). 값을 바꿀지는 PRD 결정 사항
```

- 내보내기 프리셋 `include_filter` 는 경로를 좁혀 명시: `modules/*/*.json, modules/*/locales/*.json, localization/*/*.json` (`.json` 은 없어도 들어가지만 의도를 드러냄. `*.txt` 같은 넓은 필터는 루트의 로그까지 넣음 — 실측).
- `docs/`·`build/` 에 `.gdignore`(D-002). 이 스파이크 사본 폴더에는 `docs/architecture/spike/.gdignore` 를 넣어 두었다(안에 `project.godot` 이 여러 개 있음).
- Godot 4.7은 import 때 모든 스크립트 옆에 `.uid` 파일을 만든다(테스트 파일·GdUnit4 애드온 포함, 실측) → **`.uid` 는 커밋 대상**(`.gitignore` 에 넣지 말 것).

### 11.2 CI 순서

§3.2와 ADR-0002 §2: `version 확인 → --import → check_scripts.gd → GdUnit4 → 엔진 밖 판정(V1~V7)`. 모든 Godot 호출에 외부 타임아웃. `-d`, `--check-only` 를 판정에 쓰지 않는다.

### 11.3 테스트 통과 판정

ADR-0002 §3의 V1~V7(타임아웃, 종료 코드, check_scripts 오류 0, 새 `results.xml` 1개, `<failure>`·`<error>` 0개, testcase 수 ≥ `func test_` 수, 로드 실패 문자열 없음).

### 11.4 아키텍처·모듈·성능 작업자에게 넘기는 규칙

| 대상 | 규칙 | 근거 |
|---|---|---|
| A2 아키텍트 | 포트는 `@abstract class_name …Port extends RefCounted`. 동적 생성(`load(path).new()`) 전 `script.is_abstract()` 검사 | §8.1 |
| A2·B1 | 도메인(시뮬레이션·인터프리터) 클래스는 Node 없는 RefCounted, `static var` 상태 금지(테스트 간 누수) | §8.1 |
| A2·B4 | 반복 메시(보드 타일·나무·소품)는 MultiMesh/병합. 그림자는 품질 옵션 | §4.4 |
| B2 모듈 | 나열은 `ResourceLoader.list_directory()`, 존재 확인 `ResourceLoader.exists()`, JSON은 `FileAccess`. 중복 키·정수 필드 검사는 검증기가 직접. 오류 줄 +1 | §6.3 |
| B2·B3 | 모든 로캘 키 집합 비교(누락 키는 화면에 키 문자열로 보임). 모듈 문자열을 별도 TranslationDomain에 둘지는 UI 연결 실측 후 결정 | §7.2 |
| B3·B4 | 한글 폰트 동봉 필수(기본 폰트에 한글 없음). 폰트 변형은 `FontVariation` 또는 깊은 복사+`clear_cache()` | §7.3 |

---

## 12. 미실행·미확인

| 항목 | 상태 | 이유 / 다음 단계 |
|---|---|---|
| 저사양 PC 렌더 성능(30 FPS 목표) | **미실행** | 저사양 기기 없음. Phase 7에서 `spike/render/render_bench.gd` 로 측정 |
| Linux·Windows 실행 파일 실행·렌더링 | **미실행** | macOS에서 실행 불가. 내보내기 성공·파일 형식만 확인 |
| Windows의 `fallback_to_angle` 동작, macOS에서 native GL 실패 시 ANGLE로 넘어가는지 | 미확인 | 설정 기본값만 확인(`--doctool`), 동작은 해당 환경 필요 |
| 릴리스 템플릿에서 `assert` 제거 | 미실측 | 공식 문서 동작(추정). 릴리스 내보내기 실행 테스트 안 함 |
| macOS 서명·공증 | 미실행 | 범위 밖 |
| GdUnit4 창 모드 실행(`runtest.sh`, InputEvent 테스트) | 미실행 | headless만 확인. UI 입력 테스트 CI 방식은 Phase 1~2 |
| GdUnit4의 기대된 오류 단언 API(의도적 push_error 테스트) | 미확인 | Phase 1에서 확인 |
| GdUnit4·GUT 테스트 타임아웃(무한 루프 테스트) | 미실측 | 외부 타임아웃(V1)으로 대비 |
| TranslationDomain을 UI 노드 자동 번역에 연결(`set_translation_domain`) | 미실측 | API 존재만 확인 |
| 나머지 GDScript 경고 항목을 2로 올렸을 때의 소음 | 미실측 | `untyped_declaration`, `unused_variable` 만 실측 |
| 셰이더 오류(Logger `ERROR_TYPE_SHADER=3`) 포착 | 미실측 | 상수만 확인 |
| 측정 중 다른 작업자의 동시 부하 | 통제 못 함 | 편차 큼. 반복 3회 중앙값으로 완화 |

## 13. 미결정 사항

- macOS 기본 GL 드라이버를 장기적으로 ANGLE로 옮길지 — Phase 7 저사양 Mac 측정 후(ADR-0001 후속).
- 게임 설정에 "호환 그래픽 모드(ANGLE)" 노출 여부 — B3·B4.
- `internationalization/locale/fallback` 을 `en` 으로 둘지 `ko` 로 둘지 — PRD(A3).
- 모듈 번역을 메인 도메인에 넣을지 모듈별 TranslationDomain에 넣을지 — B2(MODULE_SYSTEM).
- gdlint 규칙(줄 길이 등) — Phase 1.

## 14. 브리프 변경 제안

- BRIEF §1 "알려진 함정" 보강 제안: "exit 0" 외에 **"끝나지 않음(무한 대기)"** 경우가 있다(진입 함수 런타임 오류·`assert(false)`·`--scene` 파싱 오류). 모든 Godot CI 호출에 외부 타임아웃을 두는 것을 공통 규칙으로.
- D-001 보강 제안: `rendering/textures/vram_compression/import_etc2_astc=true` 를 기본 설정에 포함(macOS arm64/universal 내보내기 전제).
- D-013 보강 제안: "한글 폰트 동봉은 필수" 근거 추가 — 기본 폰트에 한글이 없고 macOS에서만 시스템 fallback으로 보인다(§7.3).

## 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | 부분 기록: 항목 1·2·3, 항목 4(GUT) |
| 2026-11-28 | 항목 4(GdUnit4)·5·6·7·8·9 추가, 요약·Phase 1 권고·미실행·미결정·브리프 변경 제안 추가, 상태 완료 |
