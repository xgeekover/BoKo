# Phase 8 착수 조사 — 내보내기 · 패키지 · 플랫폼 격리 · 작업 분해 (P8-PB)

> **조사 원본**이다. 결정은 `docs/phase-reports/PHASE8_PLAN.md`(새 — Queen이 P8-PA 조사와 대조해 쓴다)가 정본이다. 줄 번호는 조사 시점 main `1417ec1` 기준.

| 항목 | 내용 |
|---|---|
| 작성 | P8-PB(조사 — 이 파일 말고는 저장소 추적 파일을 바꾸지 않음) · 2026-12-22 |
| 범위 | 내보내기 설정 현황 · 템플릿 상태 · **플랫폼마다 시험 릴리스 내보내기 1회(실측)** · macOS 실행 확인 · D-034 PCK 대조 방법 · 패키지 꼴 · 플랫폼 격리 · 남은 구조 일 · 작업 분해. **게이트 · 시험 ID · CI 판정 · 릴리스 문서 요구는 P8-PA 몫**이라 다루지 않는다(겹치는 곳은 "→ PA") |
| 근거 표기 | `파일:줄`(main `1417ec1`). 이번에 직접 돌려 본 것은 "실측". 확인하지 않은 판단에는 **(추정)** |
| 이미 정해진 것(다시 묻지 않음) | D-126: OD-31 = 서명 · 공증 없이 + 가이드에 경고 대처 그림 + 파일 직접 전달. D-165: ① Windows 실행 확인 · 사람 체크리스트는 미루고 맥에서 할 수 있는 일 먼저 ② Linux 실행 확인은 계속 연기(D-040 — Linux 빌드는 만든다) ③ 설치 가이드 리허설은 대기. D-163 ②: Phase 8 첫 CI 변경에서 W1 6,000 s · UX-A03 3,300 s. D-164: Phase 7 승인 |
| 실측 환경 | 이 맥(M4) · `godot --version` = `4.7.2.stable.official.ed1daf0bf`. 시험 내보내기 · 실행은 **저장소 밖 임시 폴더**(아래 `<scratch>`)와 그 안의 **격리 HOME**에서만 했다. 사용자 전역 Godot 폴더(템플릿 폴더는 비어 있음)와 실제 `BoKo` 사용자 폴더는 수정 시각이 그대로다(실측). 저장소에서는 `--import`가 `.godot/`(git 제외) 캐시만 고쳤다 — `git status` 깨끗(실측) |
| 크기 표기 | S ≤ 반나절 · M 1~2일 · L 3일 이상(작업자 1명 기준 — 추정) |

**한눈에(실측)**

- 템플릿: 공식 tpz 1,281,349,702 B. 오늘 SHA-512를 다시 계산해 공식 `SHA512-SUMS.txt` 줄과 같음.
- Windows `windows` 프리셋: **exit 0**, `BoKo.exe` 109,127,680 B + `BoKo.pck` 17,023,624 B.
- Linux `linux` 프리셋: **exit 0**, `BoKo.x86_64` 73,519,416 B(템플릿과 같은 바이트) + 같은 PCK.
- macOS `macos` 프리셋: **지금 그대로는 exit 1**(`Invalid bundle identifier: Identifier is missing.`). 임시 사본 프리셋에 bundle id 한 줄만 넣으면 exit 0이다. 결과는 universal · ad-hoc 서명이고, 헤드리스와 창 실행이 모두 exit 0이다.
- PCK는 세 OS가 바이트까지 같다. 다시 내보내도 exe · PCK · macOS 실행 파일 해시가 같다(결정적).
- 아이콘이 없다: Windows는 **단색 파란 사각형**이고 macOS는 **Godot 로고**다.
- D-034: PCK 목록을 파싱해 보니 모듈 JSON 60/60이 저장소와 바이트까지 같다. 점검 도구로 만들 수 있다.

---

## A. 내보내기 설정 현황

### A.1 프리셋 (`export_presets.cfg`)

| 프리셋 | 플랫폼 | 기능 태그 | export_path | options 섹션 | 상태 |
|---|---|---|---|---|---|
| `windows`(preset.0) | Windows Desktop | 없음 | `build/windows/BoKo.exe` | **비어 있음**(`:21`) | 기본값으로 내보낸다. 아이콘 · 회사 · 제품 이름 · 설명 · 저작권이 비어 있다(B.3) |
| `linux`(preset.1) | Linux | 없음 | `build/linux/BoKo.x86_64` | **비어 있음**(`:43`) | 기본값(x86_64 · pck 분리) |
| `macos`(preset.2) | macOS | 없음 | `build/macos/BoKo.zip` | **비어 있음**(`:65`) | **bundle id가 없어 `--export-release`가 실패한다**(B.3) |
| `bench_windows` | Windows Desktop | `bench` | `build/windows_bench/BoKo_bench.exe` | `:87-99` | `embed_pck=false` · `export_console_wrapper=1` · x86_64 · `codesign/enable=false` · `modify_resources=false` · `export_angle=0` · `export_d3d12=0` |
| `bench_linux` | Linux | `bench` | `build/linux/BoKo_bench.x86_64` | `:121-128` | x86_64 · pck 분리 |
| `bench_macos` | macOS | `bench` | `build/macos/BoKo_bench.zip` | `:151-155` | universal. 이 프리셋과 점검 도구는 `--export-pack`만 쓰므로 bundle id 문제가 드러나지 않았다(`build_windows_bench.sh:294` · `check_export_hooks.sh:49`) |

- 공통 필터: include = 모듈 · 로캘 · `core/data` JSON + 라이선스 글 7개(이름으로), exclude = `tests/*` · `tools/*` · `addons/gdUnit4/*` · `modules/*/readme.md`. 벤치 프리셋은 `tests/performance/*`를 더 싣는다.
- **빈 options 섹션의 부작용(실측)**: Godot를 부를 때마다 `ERROR: Cannot get keys from nonexistent section "preset.N.options"`(N = 0 · 1 · 2)가 두 번씩, 모두 6줄 나온다(`--import` · `--export-*` 모두). `build_windows_bench.sh:111-127`은 이 줄을 "알려진 무해 줄"(`BENIGN_RE` `:115`)로 따로 센다. 그 주석은 이 줄의 소유를 "P8"로 적었다.

### A.2 `project.godot`의 릴리스 관련 값

| 설정 | 값 | 줄 | 메모 |
|---|---|---|---|
| `config/name` | `BoKo – Coding Adventure`(en dash) | `:13` | 창 제목, macOS 실행 파일 · PCK 이름, `CFBundleName` · `CFBundleDisplayName`이 이 글이 된다(실측) |
| `config/version` | `0.3.4` = `CoreInfo.CORE_VERSION` | `:14` · `core_info.gd:6` | Windows `FileVersion` · `ProductVersion` `0.3.4.0`과 macOS `CFBundleShortVersionString` `0.3.4`에 그대로 들어간다(실측) |
| 사용자 폴더 | `use_custom_user_dir=true` · `"BoKo"` | `:16-17` | D.2 |
| 읽어 주기 | `audio/general/text_to_speech=true` | `:22` | |
| HiDPI | `allow_hidpi=true` | `:43` | macOS `NSHighResolutionCapable true`(실측) |
| 렌더러 | `gl_compatibility`(+ `.mobile`) · `driver.macos="opengl3"` | `:222-224` | ANGLE 대체는 기본값을 쓴다(설정 줄 없음 = `fallback_to_angle` 기본 true — TECH_SPIKE §11.1) |
| `import_etc2_astc` | true | `:225` | macOS universal 내보내기 전제 |
| **`config/icon`** | **없음** | — | B.3 · E.3 X-2 |
| **`boot_splash/*`** | 없음(기본값) | — | 엔진 기본 부팅 그림이 뜬다(추정 — 화면은 찍지 않았다) |
| 엔진 파일 로그 | 둘 다 false | — | BoKo 자체 `user://logs/boko.log`는 켜져 있다(실측 `"file_log":true`) |

### A.3 빌드 · 점검 도구

| 도구 | 하는 일 | 릴리스에 쓸 때 |
|---|---|---|
| `tools/development/build_windows_bench.sh` | fetch → verify(SHA-512) → install(격리 HOME) → export → `build_info.json` · zip | 받기 · 대조는 그대로 쓸 수 있다. **install은 Windows 3파일만 넣는다**(`NEEDED` `:62`) — `linux_release.x86_64` · `macos.zip`은 넣지 않는다. 템플릿 자리 분기는 Darwin과 그 밖 둘뿐이다(`:129-134`) |
| `tools/development/check_export_uids.sh` · `tools/module_validator/check_export_hooks.sh` | `--export-pack macos` + 공식 macOS 릴리스 템플릿 실행 파일 + `override.cfg` autoload로 릴리스 부팅 점검 | 릴리스 빌드를 점검한 선례다(점검 스크립트를 빌드 밖 파일로 붙이는 길) |
| `tools/development/asset_check_export.sh` | `--export-pack` → 빈 프로젝트에서 `load_resource_pack` → 라이선스 글 SHA-256 대조 | D-034 대조와 같은 꼴이다(엔진 안에서 PCK 읽기). 다만 `tools/ci/g`를 쓰는데, `g`는 **사용자 전역 `export_templates`를 격리 HOME에 링크한다**(`tools/ci/g:9-12`). 템플릿이 필요 없는 `--export-pack`에는 문제가 없지만 **릴리스 내보내기에 쓰면 실패한다**(전역 폴더는 비어 있음) |
| `tools/ci/to` | 외부 시간 제한 | 그대로 |
| 패키지 도구 | ADR-0027 결정 6 `tools/ci/package_release.sh`(.ps1) | **아직 없다** |
| Windows CI · 스모크 | TEST_PLAN REQ-PROC-182 "그 OS에서 `run_ci.ps1`/`.sh` 스모크" | **`run_ci.ps1`은 없다**(`run_ci.sh`만) → PA |

### A.4 정본 · 기록 문서

- **ADR-0027**(`:16-28`): 파일 이름 `BoKo-<core_version>-<os>-<arch>.<ext>` · Windows zip / Linux tar.gz / macOS dmg(안 되면 zip) · pck 분리 유지 · `BoKo-0.x.y-SHA256SUMS.txt` · 서명 안 함 · INSTALL_ko/en.md 목차 · 패키지 도구 · 벤치 프리셋 배포 금지 · FULL 검증 뒤에만 실행.
- **ADR-0025**: OS 코드는 `core/infrastructure/platform/**`에만 둔다 · 경로 · 포트 · R-16.
- ARCHITECTURE §10.2(프리셋 3 + 3 · 필터) · §11.1 · §12 · §12.1(고정 설정 · 판 규칙) · §13 P8 행.
- TECH_SPIKE §10(macOS에서 Linux · Windows 내보내기 exit 0 — 그때 Windows는 `modify_resources=false`로 rcedit를 건너뜀) · §12(실행 · 서명 미실행).
- MODULE_SYSTEM `:565-569`: 릴리스 builtin 부팅은 어휘 검사를 생략하므로 내보내기 직전에 같은 소스 트리로 FULL PASS를 받는다. U-MS-04: PCK에 원문이 없다.
- TEST_PLAN REQ-PROC-181~184(`:1001-1004`) · MAN-P8-01~03(`:1103-1105`) → PA.
- `assets/THIRD_PARTY.md`: 글꼴 OFL 2종, Kenney CC0 4팩, 음악 CC0 6곡, gdUnit4(빌드 밖). **엔진(Godot MIT)과 엔진 안 서드파티 구성요소는 표에 없다.** 게임 설정 ℹ 탭은 엔진 MIT 원문을 `Engine.get_license_text()`로 보여 준다(`settings_screen.gd:71` · `:279`).
- `CHANGELOG.md`: `[0.3.4]` 절이 있다. `README.md`의 상태 표는 "Phase 7 진행 중"(옛 상태)이다. 저장소 루트에는 BoKo 자체 라이선스 파일이 없다(README "독자 IP").

---

## B. 템플릿 · 시험 내보내기 실측

### B.1 템플릿

- `build/godot_templates/4.7.2-stable/download/`: tpz 1,281,349,702 B + `SHA512-SUMS.txt` 5,682 B. `verify.json`에는 `sha512_match: true`(2026-12-19)가 적혀 있다.
- 오늘 다시 계산했다(3.2 s). SHA-512 `ca4d71c4…ccb84079`는 SUMS의 그 파일 줄과 같다. SUMS 파일의 SHA-256 `b8bdff67…a5c7c0`도 `verify.json` 값과 같다.
- 저장소 격리 HOME(`build/godot_templates/home/…/export_templates/4.7.2.stable/`)에는 `windows_release_x86_64.exe` · `windows_debug_x86_64.exe` · `version.txt` **셋만** 있다. `macos_extract/`에는 universal 릴리스 실행 파일과 `macos.zip`이 있다(점검 도구가 꺼낸 것).
- 저장소 격리 HOME을 건드리지 않으려고 `<scratch>`에 새 격리 HOME을 만들었다. 거기에 같은 tpz에서 6파일(windows release/debug · linux release/debug · `macos.zip` · `version.txt`)을 이름으로 꺼냈다.

### B.2 명령(세 OS 같은 꼴 — `build_windows_bench.sh:212-217`과 같은 환경 변수)

```
env HOME=<iso> XDG_DATA_HOME=<iso>/.local/share XDG_CONFIG_HOME=<iso>/.config \
  tools/ci/to 600 godot --headless --path <repo> --import
env HOME=<iso> XDG_DATA_HOME=<iso>/.local/share XDG_CONFIG_HOME=<iso>/.config \
  tools/ci/to 600 godot --headless --path <repo> --export-release <windows|linux|macos> <scratch>/out/<os>/<파일>
```

### B.3 결과

| 대상 | 종료 | 시간 | 로그(ERROR · WARNING) | 산출물 · 크기(B) | `file` |
|---|---|---|---|---|---|
| `--import` | 0 | 4.5 s | 빈 options 6줄뿐 | — | — |
| `windows` | **0** | 5 s | 빈 options 6줄뿐. 그 밖 0 | `BoKo.exe` 109,127,680 · `BoKo.pck` 17,023,624 | `PE32+ executable (GUI) x86-64 (stripped to external PDB), for MS Windows` |
| `linux` | **0** | 3 s | 빈 options 6줄뿐 | `BoKo.x86_64` 73,519,416 · `BoKo.pck` 17,023,624 | `ELF 64-bit LSB executable, x86-64, version 1 (SYSV), dynamically linked, interpreter /lib64/ld-linux-x86-64.so.2, for GNU/Linux 5.15.0, stripped` |
| `macos`(저장소 그대로) | **1** | 3 s | `ERROR: Cannot export project with preset "macos" due to configuration errors: Invalid bundle identifier: Identifier is missing.` + 공증 꺼짐 · ad-hoc 안내 | 없음 | — |
| `macos`(임시 사본 — `[preset.2.options]`에 `application/bundle_identifier` 한 줄, 값은 자리표시) → `.zip` | 0 | 8 s | 빈 options(0 · 1) 4줄뿐 | `BoKo.zip` 74,838,173 | Zip |
| 〃 → `BoKo.app` | 0 | 4 s | 〃 | `.app` 178 MB | — |
| 〃 → `BoKo.dmg` | 0 | 22 s | 〃 | `BoKo.dmg` 82,173,040 | `zlib compressed data`(UDIF) |

```
SHA-256 (실측)
windows BoKo.exe          26d3560b3ca43ba56db48ae6dbfd972ea2adc8536d80e09b5f0680e065011469
PCK (세 OS 모두 같음)      06c1cbd8885339c068328fbeb29ad51054a860ea4822a70f2c0b57fd67aa8172
linux BoKo.x86_64         d9f79ab89b5ae369aeed11c6052d402e8218cd503bf85b4a235f9c30c46a7c63  (= linux_release.x86_64 템플릿)
macos 실행 파일(universal) cde62db55a20bbd9fcc9010033a825995a346293569c790efea7968952babd49
macos BoKo.zip            478460a6803d9ce1b0e3fd64d2b0a5b3beacadae49f493de38ec0682405c9ff2
macos BoKo.dmg            db9f910845b200243711c26c1c4d228f55bec1aecd145e41e1080c302855946d
```

**Windows 실측 메모**

- 버전 정보(PE 자원): `FileVersion` · `ProductVersion` = `0.3.4.0`. 템플릿에 있던 `FileDescription "Godot Engine"`은 빠졌다. `CompanyName` · `ProductName` · `FileDescription` · `LegalCopyright`는 비어 있으며, 프리셋 옵션으로 채운다.
- 4.7.2는 rcedit 없이 자원을 고친다. 기본값이 `application/modify_resources=true`이고, 실제로 exe가 템플릿보다 140,800 B 작아지고 아이콘 · 판 자원이 바뀌었다. TECH_SPIKE §10의 `modify_resources=false` 우회는 이제 필요 없다.
- **아이콘**: RT_ICON 6개(16~256 px)가 모두 **단색 파란 사각형**(95~773 B PNG)으로 바뀌었다(꺼내서 봄).
- **ANGLE**: 공식 Windows 템플릿에 libANGLE(D3D11 백엔드)이 정적으로 들어 있다(실행 파일 문자열). 따라서 `libEGL.dll` 같은 별도 파일 없이 엔진 기본 `fallback_to_angle`이 동작한다(동작 자체는 미확인).
- 콘솔: GUI 하위 시스템이고 `.console.exe`가 생기지 않았다. 그래서 Windows 스모크는 표준 출력이 아니라 `%APPDATA%\BoKo\logs\boko.log`를 읽어야 한다.
- `binary_format/embed_pck=true`(임시 사본)로도 exit 0이 나왔고, 한 파일 126,151,320 B가 된다.

**macOS 실측 메모**

- 번들: `BoKo – Coding Adventure.app/Contents/{MacOS/BoKo – Coding Adventure, Resources/{BoKo – Coding Adventure.pck, icon.icns, PrivacyInfo.xcprivacy}, Info.plist, _CodeSignature}`. export 경로를 `BoKo.app`으로 주면 겉 이름은 `BoKo.app`이 되지만 안의 실행 파일 · PCK 이름은 `config/name` 그대로다.
- `Info.plist`: `CFBundleIdentifier`(자리표시) · `ShortVersion` / `Version` 0.3.4 · `LSMinimumSystemVersionByArchitecture` arm64 13.00 · x86_64 11.00 · `NSHighResolutionCapable` true · `LSApplicationCategoryType` games · `NSHumanReadableCopyright` 빈 값.
- 실행 파일: `Mach-O universal binary with 2 architectures: [x86_64] [arm64]`, 169,617,616 B. `icon.icns`(67,500 B)는 **Godot 로고**다(변환해서 봄).
- 서명: `codesign -dv` → `Signature=adhoc` · `flags=0x2(adhoc)` · `TeamIdentifier=not set`. `codesign --verify --deep --strict` → `valid on disk` · `satisfies its Designated Requirement`. `spctl --assess --type execute` → **rejected**(공증이 없으니 예상대로). Apple Silicon이 요구하는 최소 ad-hoc 서명은 Godot 내보내기가 기본으로 해 준다(로그 "Code signing: Using ad-hoc signature").
- dmg: 비공개로 붙여 보았다(`-nobrowse`). 안에는 ad-hoc 서명된 `.app` 하나뿐이고(같은 PCK), **Applications 바로 가기가 없다**.

### B.4 macOS 실행 (실측)

| 실행 | 명령 꼴 | 종료 | 시간 | 본 것 |
|---|---|---|---|---|
| 헤드리스 | `env HOME=<run> … "<app>/Contents/MacOS/BoKo – Coding Adventure" --headless --quit-after 300` | 0 | 2 s | `boot: services assembled {"boot_errors":0,"file_log":true,"lock":"acquired","profile":"release"}` · `i18n: core catalogs registered {"keys":865}` · `module: modules discovered {"loaded":4,"quarantined":0}` · `perf: module.discover_ms 62` · `boot: boot finished — starting`. 오류 줄 0 |
| 창(짧게) | 같은 꼴 `--quit-after 480`, 외부 제한 20 s | 0 | 6 s | `OpenGL API 4.1 Metal - 91.7 - Compatibility - Using Device: Apple - Apple M4` + 같은 부팅 줄. 오류 줄 0. 창이 몇 초 떴다가 스스로 닫혔다 |

- 사용자 폴더는 격리 HOME의 `Library/Application Support/BoKo/`였다(`logs/boko.log` · `logs/module_report.json` · `boko.lock/`, 창 실행은 `shader_cache/`도). 실제 사용자 `BoKo` 폴더의 수정 시각은 그대로다. macOS에서는 `XDG_DATA_HOME`을 줘도 사용자 폴더가 `HOME/Library/Application Support` 아래였다. 그러니 시험은 HOME을 바꿔서 격리한다.
- **주의**: `--quit-after`는 엔진이 바로 끝내므로 앱 종료 흐름(T16)을 건너뛴다. 그래서 `boko.lock/owner.json`이 남는다. 다음 실행은 하트비트 15 s 규칙으로 회복한다(ADR-0025 개정). 개발 인수 `--auto-quit=`는 릴리스에서 무시된다(`app.gd:336-338`). 릴리스 스모크는 ① `--quit-after` + 로그 읽기 + 실행마다 새 격리 HOME, 또는 ② 점검 autoload(`check_export_hooks` 꼴)로 정상 종료하기 중 하나로 한다.
- 게이트키퍼 경로(격리 속성이 붙은 내려받은 파일 → 첫 실행 경고)는 실행하지 않았다. 직접 만든 파일이라 격리 속성이 없기 때문이다. 가이드 그림은 격리 속성을 붙인 사본으로 찍어야 한다.

### B.5 결정성 · 같은 PCK

- 같은 커밋에서 다시 내보냈더니 Windows exe · PCK, macOS 실행 파일 · `_CodeSignature/CodeResources`의 SHA-256이 모두 같았다(실측).
- **세 OS PCK가 바이트까지 같다**(`06c1cbd8…`). 텍스처 형식 설정(Windows · Linux s3tc/bptc, macOS etc2/astc 추가) 차이가 지금 내용에는 나타나지 않는다(VRAM 압축 텍스처가 없음 — 추정). → **맥에서 부팅한 PCK가 곧 Windows · Linux가 받을 PCK**다. 다른 것은 엔진 실행 파일과 OS 길뿐이다.
- zip · tar.gz는 파일 시각을 담으므로 다시 묶으면 해시가 바뀐다(묶음 표본). 체크섬을 다시 만들 수 있게 하려면 고정 시각(커밋 시각) · 정렬 순서 · uid/gid 0으로 묶는다(추정 권장).

### B.6 D-034 · REQ-MOD-911 — 릴리스 PCK 모듈 바이트 = CI 검사본

실측(임시 도구, 표준 라이브러리 python): PCK 머리 `GDPC` · pack 형식 4 · 엔진 4.7.2 · flags 2(파일 기준 상대) · 디렉터리 오프셋 → 항목 1,398개, 항목마다 MD5가 모두 맞았다.

- `modules/` 항목 86개: `.json` 60 · `.import` 16 · `.remap` 7 · `.gdc` 3.
- 추적 파일 103개와 대조: **모듈 JSON 60/60이 바이트까지 같다**. `core/data` + `localization` JSON도 58/58 같다. `.import` 16개는 내보내기가 고쳐 쓴 것이라 다르다(정상). `.png` 16 · `.tscn` 4 · `.gd` 3은 변환본(`.ctex` · `.scn` · `.gdc`)으로만 들어간다(U-MS-04).
- PCK에 `tests/` · `tools/` · `addons/`는 없다. 라이선스 `.txt` 7개는 있다. `presentation/app/debug/*`(perf_overlay · test_scene · ui_tour)와 `presentation/explore/test_hub/*`는 들어 있지만, 실행 중에는 디버그 빌드에서만 닿는다(E.2).

| 점검 꼴 | 방법 | 장점 | 단점 |
|---|---|---|---|
| **① PCK 목록 파싱**(`python3 -I`) | 디렉터리 읽기 → MD5 확인 → JSON(모듈 · `core/data` · `localization`)마다 SHA-256을 **게이트 커밋의 git 블롭**과 대조. JSON 빠짐 · 더함 0, 금지 항목(`tests/` · `tools/` · `addons/` · `override.cfg` · `.gd` 원문) 0, 라이선스 글 7, 세 OS PCK 해시 같음 | 엔진 없이 몇 초 · 결정적 | PCK 형식(v4)은 엔진 내부 꼴이다. 엔진을 4.7.2로 고정해서 위험은 작다(추정) |
| ② 엔진 안 탐침(`asset_check_export.sh` 꼴) | 빈 프로젝트에서 `load_resource_pack` → `FileAccess`로 `res://` 읽기 → 대조 | 게임이 읽는 길 그대로 | Godot 실행 · 느림 |
| ③ 릴리스 빌드 자체 표식 | 릴리스 부팅이 이미 `modules discovered {loaded:4, quarantined:0}`와 `user://logs/module_report.json`(모듈 ID · 판)을 남긴다 | 그 OS 실행 확인과 함께 된다 | 바이트 대조는 아니다(보조) |

- 권장: **① + 같은 커밋의 `check_modules --all --profile full` PASS + `git_dirty false`**로 "CI 검사본 = 커밋 블롭 = PCK 바이트" 사슬을 만든다. ②는 ①의 자체 시험 대조용, ③은 스모크 판정 줄로 쓴다(판정 줄 이름 → PA).

---

## C. 패키지 제안 (OD-31 · ADR-0027)

### C.1 꼴

| OS | 파일 | 안의 것 | 크기(묶음 표본, 실측) | 메모 |
|---|---|---|---|---|
| Windows | `BoKo-0.3.4-windows-x86_64.zip` | `BoKo/` = `BoKo.exe` · `BoKo.pck` · `README_ko.txt` · `README_en.txt` · `THIRD_PARTY.txt` · `licenses/` | 53.5 MB(exe + pck, deflate 9) | ADR-0027 그대로. pck 분리가 기본(결정 2). 한 파일(126 MB)로 할지는 Q-PB8-6 |
| Linux | `BoKo-0.3.4-linux-x86_64.tar.gz` | 같은 구성, `BoKo.x86_64`는 0755 | 44.0 MB | 실행 확인은 연기(D-165 ②) — 만들기만 |
| macOS | `BoKo-0.3.4-macos-universal.dmg`(ADR 1안) · 안 되면 `.zip` | `BoKo.app`(universal · ad-hoc) | dmg 82.2 MB · `ditto` zip 74.8 MB | dmg는 Godot가 만든다(hdiutil, 22 s). Applications 바로 가기가 없으니 가이드에 "응용 프로그램 폴더로 끌기" 그림을 넣는다. zip이면 `ditto -c -k --keepParent`(서명 · 속성 유지). universal 유지를 권한다(가정의 옛 인텔 맥 — 추정) |

- 이름: ADR-0027 `BoKo-<core_version>-<os>-<arch>.<ext>`. Windows 실행 파일 이름은 export 경로가 정한다(`BoKo.exe`). macOS는 export 경로를 `BoKo.app`으로 주면 겉 이름이 `BoKo.app`이 된다. 안의 실행 파일 이름을 바꾸려면 `config/name`(브랜드 고정 설정 — ARCHITECTURE §12.1)을 바꿔야 하므로 그대로 둔다.
- 벤치 프리셋 · `override.cfg` · `run_bench*`는 넣지 않는다. 패키지 도구가 없는지 확인한다(엔진은 실행 파일 옆 `override.cfg`를 읽는다).

### C.2 산출물 자리 · 커밋할 것

- 패키지 본체는 `build/release/<ver>/`에 둔다(git 제외 — `.gitignore` `build/**/*`). 공개 저장소에는 바이너리를 올리지 않는다(OD-31 직접 전달).
- 커밋할 것(자리 이름 추정): `docs/release/<ver>/` 아래
  - `BoKo-<ver>-SHA256SUMS.txt`
  - `release_manifest.json`: 커밋 · `git_dirty` · 템플릿 tpz SHA-256 · 엔진 판 · 프리셋 · 파일별 크기와 SHA-256 · 내보내기 로그 오류 0 · PCK 대조 결과
  - 릴리스 노트(→ PA)
  - 설치 가이드는 ADR-0027 결정 5대로 `INSTALL_ko.md`(docs/release/ 아래 — 새) · `INSTALL_en.md`
- 내보내기 · 점검 로그는 게이트 증거 폴더로 보낸다(→ PA). manifest · 로그에는 절대 경로 · 사용자 이름을 넣지 않는다(D-011 정신 — `build_info.json`처럼 상대 이름만).

### C.3 패키지에 넣을 고지 글

- `THIRD_PARTY.txt` + `licenses/`:
  1. Godot Engine MIT 원문
  2. **엔진 안 서드파티 구성요소** 저작권 · 라이선스. 이 엔진 판의 `Engine.get_copyright_info()` · `Engine.get_license_info()`로 뽑는다(네트워크 없음 · 정확한 판). Godot 문서 "라이선스 준수"가 FreeType 등 구성요소 고지를 권한다(추정 — 문서는 이번에 다시 보지 않음).
  3. 글꼴 Jua · Pretendard(OFL 1.1 원문 그대로 — OFL 2조 "글꼴과 함께")
  4. 오디오 CC0 목록(Kenney 4팩 · 음악 6곡, 출처 이름)
  5. BoKo 자체 저작권 한 줄(문구 · 라이선스는 Q-PB8-10)
- 게임 안 설정 ℹ 탭은 이미 글꼴 OFL 전문과 엔진 MIT를 보여 준다. 엔진 구성요소 목록까지 게임 안에 넣으면 presentation 변경 = Core PATCH다(Q-PB8-9).
- `README_ko.txt` · `README_en.txt`에 넣을 것: 실행 3단계 · 첫 실행 경고 한 줄 · 저장 위치 · 네트워크 없음. 링크 대신 글로만 적는다(D-023). Windows용 txt는 CRLF + UTF-8 BOM으로 만든다(벤치 `읽어주세요.txt`와 같은 꼴 — `build_windows_bench.sh:234-235`).

### C.4 OS 경고(가이드 몫 — 이번에 실측하지 않음)

- Windows: SmartScreen "Windows의 PC 보호" → "추가 정보" → "실행"이 뜬다. 내려받은 zip의 MOTW 표시가 풀린 파일로 옮겨진다(추정). zip 안에서 바로 exe를 두 번 누르면 pck를 못 찾을 수 있다(추정) → 가이드 첫 단계를 "모두 압축 풀기"로 한다.
- macOS: 공증 없는 ad-hoc 앱에 격리 속성이 붙으면 첫 실행이 막힌다. 최근 macOS는 Control-클릭 "열기" 우회가 없고, 시스템 설정 → 개인정보 보호 및 보안 → "그래도 열기"로 연다(추정 — 이 맥의 실제 화면으로 찍어 확인한다). 내려받기 폴더에서 바로 열면 앱이 임시 경로로 옮겨져 실행된다(App Translocation). 저장은 Application Support라 영향이 없다(추정).
- Linux: 실행 권한 · 데스크톱 항목 없음. 연기.

---

## D. 플랫폼 격리

### D.1 OS를 묻는 코드의 위치

- 검색(`OS.*` · `DisplayServer.*`, 범위 `core` · `presentation` · `modules`): platform 폴더 밖에서는 허용 목록 항목만 나온다 — `engine_error_capture.gd:31` · `:38`(add/remove_logger)과 `OS.is_debug_build` 네 곳(`app.gd:140` · `dev_scene_fallback.gd:13` · `block_editor.gd:709` · `input_manager.gd:45`). R-16 규칙 그대로다(ADR-0025 결정 3). `res_module_source.gd:110`과 `module_script_loader.gd:118`은 `OS.has_feature` 대신 "`res://project.godot` 없음"으로 내보낸 빌드인지 판별한다.
- platform 폴더 안 OS 갈래:

| 자리 | 갈래 | macOS(실측) | Windows · Linux 릴리스에서 |
|---|---|---|---|
| `godot_platform_adapter.gd:24-32` `get_os_family` | Windows · macOS · Linux/BSD | macos | 갈래 미실행. 제품에서 부르는 곳이 없다(grep) → 영향 작음 |
| `:36-37` `get_preferred_locale` | OS 언어가 ko인가 | ✔ | Windows 표시 언어 · Linux `LANG` 미실측 |
| `:54-65` `apply_display` | 창 · 전체 화면 · 독점 전체 화면 · vsync | ✔ | Windows 독점 전체 화면 · vsync 미실측 |
| `:73-77` `get_screen_scale` | `DisplayServer.screen_get_scale()` | Retina 2.0 | Windows는 OS 배율을 이 값으로 주지 않을 수 있다(추정) → REQ-TEST-026 OS 배율은 판정 불가(D-164 ⑫) |
| `godot_speech_adapter.gd:23` · `:39-41` | `MARKUP_OS`(Windows · Linux = SSML 이스케이프) | 평문 길만 | SSML 길은 순수 함수 시험뿐이고 실제 음성은 미확인. Linux는 speech-dispatcher가 없으면 목록이 비어 🔊 단추가 숨는다(추정) |
| `instance_lock.gd:57` | 디렉터리 배타 생성(G-12) | ✔ | Windows · Linux 미실측(IT-SL-11 — P8 기기) |
| `file_save_storage.gd:110-116` | 삭제 → rename 단계 + 재시도 | ✔ | Windows 공유 위반 · rename = SD-T24(P8 Windows) |
| `composition_root.gd:51-55` `build_profile` | `bench` 태그 · 디버그 | release(실측 부팅 줄) | 같은 코드 |

### D.2 `user://` 이름

- 제품은 `BoKo`(`project.godot:17`)다. 위치는 Windows `%APPDATA%\BoKo`, macOS `~/Library/Application Support/BoKo`(실측), Linux `~/.local/share/BoKo`(문서 기준 — 미실측)다.
- 벤치는 `BoKo_bench`다(`override.cfg` — `build_windows_bench.sh:77-80`, D-134). 릴리스 패키지에는 `override.cfg`가 **없어야** 한다(C.1).

### D.3 Windows · Linux 릴리스 빌드에서 처음 도는 갈래

1. **엔진 실행 파일 자체**: Windows는 RD-LOW에서 벤치 빌드(같은 릴리스 템플릿 + `override.cfg`)로 Windows 10 Pro · Intel UHD 620 · `opengl3` 부팅이 실측됐다(`2026-12-20_RD-LOW-01_P7_r1.md:25` · `:29`). 릴리스 프리셋 exe(자원 고침 · 아이콘 · 다른 사용자 폴더)는 아직 실행되지 않았다.
2. ANGLE 대체(GL 3.3 없는 기기) — REQ-PLAT-007 판정 불가(D-164 ⑫).
3. 잠금 · rename · 경로 · 음성 · 배율(D.1 표).
4. 글꼴: 한글은 동봉 글꼴로 그린다(테마 `theme_factory.gd:49`, Label3D `world_hub_controller.gd:1179-1182`). 엔진 기본 글꼴로 남은 자리가 있다면 macOS에서는 시스템 대체 글꼴이 가려 버리고, 한글 글꼴이 없는 Linux에서만 드러난다(추정 — 가능성 낮음).

→ 이 갈래들은 D-165 ①대로 Windows 실행 확인 전까지 판정 불가다.

---

## E. Phase 8에 남은 구조 일

### E.1 판 올림

- 규칙: 제품 판 = Core 판(`config/version` = `CORE_VERSION` — ARCHITECTURE §12 · PS-T05). Windows · macOS 판 정보도 이 값을 쓴다(실측).
- **Core 변경 없이 가면 릴리스 판은 0.3.4**다(이미 `core-v0.3.4` 태그가 있다). 패키지 이름은 `BoKo-0.3.4-…`.
- Core PATCH가 되는 것(동결 규칙 — MODULE_SYSTEM `:1557` · `:1563`: `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot`): `project.godot` 아이콘(`config/icon`) · 부팅 그림 · 게임 안 고지 · Windows 실측 보정. 하나라도 하면 **0.3.5 한 번**으로 묶는다(`CORE_VERSION` · `project.godot` · CHANGELOG 같은 커밋).
- **1.0.0은 권하지 않는다.** 1.0부터 모듈 호환 규칙에 `C.major == M.major`가 더해진다(DATA_MODEL `:1364`). 그러면 네 모듈의 `minimum_core_version` 0.3.0이 맞지 않아 모듈 G-1′ 네 번이 함께 필요해진다.
- `export_presets.cfg` · `tools/**` · `tests/**` · `docs/**`는 Core 경계 밖이다(동결 규칙 4 — 허용 · 나열).

### E.2 릴리스 모드 확인 (지금 상태)

| 항목 | 릴리스에서 | 근거 |
|---|---|---|
| 빌드 프로필 | `release`(bench 태그 없음) | 실측 부팅 줄 · `composition_root.gd:51-55` |
| 디버그 오버레이(F3) | 만들지 않음 | `perf_overlay.gd:14` · `:33` · `app.gd:257-261` |
| 개발 인수(`--auto-quit` · `--ui-tour` · `--dev-solve` · `--unlock-all`) | 무시 + WARN | `app.gd:336-338` · `composition_root.gd:177` · `:198` |
| 시험 장면 단추 | 디버그 빌드에서만 | `main_menu_screen.gd:108` |
| 벤치 계측 | `bench` 태그 · `override.cfg`가 없으면 꺼짐 | ARCHITECTURE §10.2 |
| 로그 수준 | INFO | `composition_root.gd:47` · `:92` |
| PCK 안 debug · test_hub 파일 | 들어 있지만 닿지 않음 | B.6. 빼려면 release 프리셋 exclude에 더한다. 크기 이득이 작고 시험 영향 확인이 필요하다 → "그대로" 권장(추정) |
| 창 제목 | `config/name` | ARCHITECTURE §12.1(`core.brand.product_name`과 같은 글) |

### E.3 남은 일 목록

| # | 일 | 근거 | Core 변경? | 맥에서 | 크기 |
|---|---|---|---|---|---|
| X-1 | **릴리스 프리셋 options 채우기**. 공통: 판 · 이름. Windows: 아이콘 `.ico` · company/product/description/copyright · embed 여부. macOS: **`bundle_identifier`(필수)** · 아이콘 `.icns` · copyright · `architecture=universal` 명시 · ad-hoc 서명 명시 · 최소 OS(기본값 기록). Linux: x86_64 명시. 빈 섹션 ERROR 6줄이 사라지므로 `build_windows_bench.sh`의 무해 줄 규칙(`:111-127`) 주석을 정리한다 | A.1 · B.3 | 아니오(경계 밖) | ✔ | S |
| X-2 | **앱 아이콘**: 그림(`.ico` 16~256 · `.icns` · `.png`)을 자체 제작한다(기존 `tools/development/content/make_world_icons.gd`처럼 절차 생성 — 추정). 자리는 두 갈래다: 프리셋만 쓰면 export 제외 폴더(예: `tools/release/icon/`)에 둬서 Core가 아니다. `config/icon`으로 쓰면 `assets/` + `project.godot`이라 Core PATCH다. `.gitattributes`에 `*.ico` · `*.icns` binary를 더한다 | B.3 | 갈림(Q-PB8-2) | ✔ | S~M |
| X-3 | 부팅 그림: 엔진 기본을 유지할지, BoKo 그림으로 바꿀지(`project.godot` → Core PATCH) | A.2(추정) | 갈림(Q-PB8-3) | ✔ | S |
| P-1 | **패키지 도구**. 순서: 템플릿 fetch/verify 재사용 → install을 Linux · macOS까지 넓힘 → `--import` → FULL 모듈 검증 → 세 프리셋 `--export-release` → 로그 오류 0 → `file` 형식 확인 → PCK 점검(V-1) → 고지 글 생성 → 결정적 zip · tar.gz와 dmg → SHA256SUMS · manifest. 깨끗한 트리를 요구한다 | ADR-0027 결정 6 · REQ-PROC-181(→ PA) | 아니오 | ✔ | M~L |
| V-1 | **`check_release_pck`**(B.6 ①) + 자체 시험(깨진 PCK · JSON 1바이트 다름 · `tests/` 섞임 → FAIL이 나와야 함) | D-034 · REQ-MOD-911 | 아니오 | ✔ | M |
| V-2 | **릴리스 스모크**. macOS `smoke_release.sh`: 헤드리스 + 창 짧게 · 격리 HOME · 부팅 줄 · `module_report` loaded 4 · 오류 0 · 남은 잠금 처리. Windows `smoke_release.ps1`은 초안만(GUI exe라 로그 파일을 읽는다). Linux는 `.sh` 공용 | REQ-PROC-182(→ PA) | 아니오 | macOS ✔ · Windows 초안 | M |
| D-1 | INSTALL_ko/en.md: 맥 절은 이 맥 화면 그림으로, Windows 절은 RD-LOW 경험 + "미확인" 표시로, Linux 절은 "연기"로. 패키지 `README_*.txt` · `THIRD_PARTY.txt` 틀도 | ADR-0027 결정 5 · REQ-PLAT-014 | 아니오 | ✔(리허설은 대기 — D-165 ③) | M |
| D-2 | 릴리스 노트 · CHANGELOG `[Unreleased]` → 릴리스 절 · README 상태 줄 · 알려진 문제(D-163 ③) | REQ-PROC-184(→ PA) | 아니오 | ✔ | S~M |
| C-1 | CI 한도: `tools/ci/ci_pipeline.py:42` W1 3500 → 6000, `tests/ui/test_puzzle_layout_windowed.gd:277` UX-A03 3,000,000 → 3,300,000 ms | D-163 ② | 아니오 | ✔ | S |
| W-1 | Windows 실행 확인 꾸러미(실행은 미룸): 세션 지시서(`RD_SESSION_GUIDE.md` 꼴) · zip 전달 · MAN-P8-01 · 02 · 스모크 · SD-T24 · IT-SL-11(그 PC에서 시험을 돌리려면 편집기가 필요 — Q-PB8-12) | D-165 ① | 결과에 따라 | 준비만 | M |
| W-2 | 플랫폼 어댑터 보정(Windows 결과가 나온 뒤 — `core/infrastructure/platform/**`만) | ADR-0025 | **Core PATCH** | ✘ | ? |
| L-1 | Linux 패키지는 만들기만(실행은 연기 — D-040 · D-165 ②) | | 아니오 | ✔ | (P-1 안) |

---

## F. 위험

| # | 위험 | 근거 | 대책 |
|---|---|---|---|
| F-1 | **macOS 릴리스 프리셋은 지금 내보내기가 실패한다**(bundle id). 기존 도구가 모두 `--export-pack`만 써서 드러나지 않았다 | B.3 | X-1을 첫 일로 한다. 패키지 도구는 세 프리셋 모두 `--export-release`로 내보낸다 |
| F-2 | 아이콘 없이 나가면 Windows는 파란 사각형, macOS는 Godot 로고다. 보호자가 다른 프로그램으로 오인할 수 있다 | B.3 | X-2 |
| F-3 | 아이콘 · 부팅 그림을 `project.godot`에 넣으면 Core 0.3.5가 되고, 게이트 커밋 · CI를 다시 돌려야 한다 | E.1 | 프리셋만 쓰는 안(Linux 창 아이콘만 Godot 그대로 — Linux는 연기) 또는 0.3.5 한 번으로 묶기 |
| F-4 | Windows · Linux 릴리스 실행 미확인 → 판정 불가 | D-165 | 이름 지정 승인(ADR-0023) · W-1 준비 |
| F-5 | Windows: zip 안에서 바로 실행 · SmartScreen · 백신 오탐(추정) | C.4 | 가이드 그림 · embed 결정 · 첫 실행 확인 |
| F-6 | macOS 게이트키퍼 화면은 OS 판마다 다르다(Control-클릭 우회가 없어짐 — 추정) | C.4 | 이 맥에서 격리 속성을 붙인 사본으로 그림을 찍는다. 다른 사람 리허설은 대기 |
| F-7 | 다시 묶을 때마다 패키지 해시가 바뀌면 SHA256SUMS를 믿기 어렵다 | B.5 | 결정적 묶기(고정 시각 · 정렬 · uid 0). 내보내기 자체는 결정적이다(실측) |
| F-8 | PCK 파싱이 엔진 내부 형식에 기댄다 | B.6 | 엔진 고정 · 자체 시험에서 ② 엔진 탐침과 대조 |
| F-9 | `tools/ci/g`가 전역 템플릿 폴더를 링크한다. 릴리스 도구가 잘못 쓰면 실패하거나 전역 폴더에 템플릿을 깔고 싶어진다 | A.3 | 패키지 도구는 격리 HOME(`build/godot_templates/home`)만 쓴다 · 전역 쓰기 0을 자체 시험으로 확인 |
| F-10 | en dash가 든 `config/name`이 macOS 실행 파일 · PCK 이름이 된다 | B.3 | 겉 이름은 export 경로 `BoKo.app`으로 맞춘다. 실제 문제는 보지 못했다(추정 — 낮음) |
| F-11 | `--quit-after` 스모크는 잠금을 남긴다. 15 s 안에 같은 HOME으로 다시 돌리면 "이미 켜져 있어"가 뜬다 | B.4 | 실행마다 새 격리 HOME, 또는 점검 autoload로 정상 종료 |
| F-12 | 엔진 서드파티 고지가 빠져 있다 | A.4 · C.3 | `THIRD_PARTY.txt` 생성(엔진 정보 함수) |
| F-13 | BoKo 자체 라이선스 · 저작권 줄이 없다(공개 저장소 + 직접 전달) | A.4 | 사용자 결정(Q-PB8-10) |
| F-14 | 디스크: tpz 1.2 GB + 격리 HOME + 회당 산출 약 0.5 GB(추정) | — | `build/release/` 정리 규칙 · 지난 후보 지우기 |

---

## Queen에게 묻는 것

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| Q-PB8-1 | macOS `bundle_identifier` 값 | 역도메인 꼴 고정 문자열 하나. 실제 소유 도메인이 없으면 사용자에게 한 번 확인하고, 정한 뒤에는 바꾸지 않는다(OS 권한 · 설정이 이 ID에 붙음 — 추정) | B.3 · F-1 |
| Q-PB8-2 | 앱 아이콘 자리 | **① 프리셋만**(Windows `.ico` · macOS `.icns`, export 제외 폴더) — Core 변경 0, 0.3.4 유지. Linux 창 아이콘은 Godot 그대로(Linux 연기라 영향 작음). ② `config/icon` + `assets/` → Core 0.3.5 | E.1 · F-3 |
| Q-PB8-3 | 부팅 그림 | 엔진 기본 그대로(바꾸면 Core PATCH). macOS 사람 확인 때 화면을 보고 다시 묻는다 | A.2(추정) |
| Q-PB8-4 | 릴리스 판 | Core 변경이 없으면 **0.3.4 그대로** 묶는다(새 Core 태그 없음 — manifest에 커밋을 적음). Core PATCH가 생기면 모아서 0.3.5 한 번. 1.0.0은 하지 않는다 | E.1 |
| Q-PB8-5 | macOS 꼴 | ADR-0027 그대로 dmg(실측 exit 0) + universal. zip은 dmg를 못 만들 때만 | C.1 |
| Q-PB8-6 | Windows `embed_pck` | ADR-0027 결정 2 그대로 분리(exe + pck) + 가이드에 "모두 압축 풀기" 그림. Windows 실행 확인 때 zip 안 실행 증상을 보고 한 파일(126 MB, 실측 exit 0)로 바꿀지 다시 정한다 | C.1 · C.4 |
| Q-PB8-7 | 커밋할 산출물 · 배포 | 패키지는 커밋하지 않는다(`build/release/`). SHA256SUMS · manifest · 노트 · 가이드만 `docs/release/`에 둔다. GitHub Release 공개 업로드는 하지 않는다(OD-31 직접 전달 — 바꾸려면 사용자 결정) | C.2 |
| Q-PB8-8 | 패키지 도구 자리 · 이름 | ADR-0027 결정 6의 `tools/ci/package_release.sh`를 유지하고 `.ps1`은 뺀다(맥에서만 묶음 — ADR 한 줄 개정). 템플릿 받기 · 대조 · 설치 함수는 `build_windows_bench.sh`와 나눠 쓴다 | A.3 |
| Q-PB8-9 | 서드파티 고지 범위 | 패키지의 `THIRD_PARTY.txt` + `licenses/`(엔진 정보 함수로 생성)만 한다. 게임 안 구성요소 목록은 v1.1(Core 변경이라) | C.3 |
| Q-PB8-10 | BoKo 자체 저작권 줄 · 라이선스 | 사용자에게 묻는다(저작권 문구 · "모든 권리 보유"로 둘지). Windows `LegalCopyright` · macOS `NSHumanReadableCopyright` · README에 같은 글을 쓴다 | A.4 · F-13 |
| Q-PB8-11 | macOS MAN-P8-01 · 02(사람 체크리스트) | 맥에서 할 수 있는 일이다. D-165 ①이 Windows 몫만 미룬 것인지 사용자에게 확인하고, 되면 릴리스 후보 뒤에 넣는다. 자동 대리 점검은 기록으로만 쓰고 통과로 세지 않는다(→ PA) | D-165 · E.3 |
| Q-PB8-12 | Windows 몫 준비 범위 | 지금은 지시서 · 스모크 `ps1` · zip까지(맥 작업)만 한다. SD-T24 · IT-SL-11(그 PC에 Godot 편집기 필요)을 Windows 세션에 넣을지는 Windows 차례에 사용자에게 묻는다 | W-1 |
| Q-PB8-13 | 릴리스 PCK의 debug · test_hub 파일 | 그대로 둔다(실행 중 닿지 않음 · 빼면 시험 영향 확인 일이 생김) | B.6 · E.2 |

## 권장 작업 단위

**원칙**

1. **맥에서 되는 일 먼저**(D-165): 프리셋 → 패키지 · 점검 도구 → 릴리스 후보 · 맥 실행 → 문서. Windows · Linux 실행은 판정 불가로 두고 준비만 한다.
2. **Core 변경 0이 기본**이다. 아이콘 · 고지는 프리셋 · 패키지 쪽에서 해결한다. Core PATCH가 생기면 통합 단계에서 하나로 모아 0.3.5 한 번으로 낸다.
3. 같은 파일은 한 명만 맡는다: `export_presets.cfg` = P8-X, `build_windows_bench.sh` = P8-P, `ci_pipeline.py` = P8-C.
4. 릴리스 후보는 **깨끗한 커밋 하나**에서 만든다(`git_dirty false`). 내보내기가 결정적이라 다시 만들어도 해시가 같다(실측).

| 단계 | 단위 | 범위 | 소유 파일 | 병렬 | 기기 | 크기 |
|---|---|---|---|---|---|---|
| 0 | Queen + **P8-S 계약** | Q-PB8-1~13 결정 · ADR-0027 개정 줄(도구 이름 · `.ps1` · macOS 겉 이름) · 산출물 이름 · manifest 칸 · 스모크 판정 줄(→ PA) | `docs/adr/ADR-0027-distribution-package-format.md` · `PHASE8_PLAN.md` | — | 맥 | S |
| 1 | **P8-C CI 한도** | C-1(D-163 ② — 첫 CI 변경) | `tools/ci/ci_pipeline.py` · `tests/ui/test_puzzle_layout_windowed.gd` | ✔ 독립 | 맥 | S |
| 1 | **P8-X 프리셋 · 아이콘** | X-1 · X-2(그림 + `.ico` · `.icns` 만들기 도구) · `.gitattributes` · 세 프리셋 `--export-release` exit 0 · 로그 ERROR 0 확인 | `export_presets.cfg` · 아이콘 폴더(새 — 예 `tools/release/icon/`) · `.gitattributes` | ✔(P8-P와 프리셋 이름 · 경로 계약) | 맥 | S~M |
| 1 | **P8-P 패키지 도구** | P-1 · 고지 글 생성(엔진 정보 함수를 부르는 작은 `.gd` — 새, 추정) · README 틀 · 결정적 묶기 · manifest | `tools/ci/package_release.sh`(새) · `tools/release/**`(새) · `tools/development/build_windows_bench.sh`(템플릿 설치 넓히기 · 무해 줄 주석) | ✔ | 맥 | M~L |
| 1 | **P8-V 점검 · 스모크** | V-1 · V-2 · 자체 시험 견본 | `tools/release/check_release_pck.py` · `tools/release/smoke_release.{sh,ps1}`(새) · `tests/fixtures/release/**`(새) | ✔ | 맥(`ps1`은 초안) | M |
| 1 | **P8-D 문서 틀** | D-1 · D-2 틀(값 칸은 비움) | docs/release/`INSTALL_ko.md` · `INSTALL_en.md`(새) · `docs/release/<ver>/`(새) · `README.md` · `CHANGELOG.md` | ✔ | 맥 | M |
| 2 | **P8-I 통합 · 릴리스 후보** | 단계 1 병합 → 깨끗한 커밋 → `package_release.sh` → 세 패키지 · SHA256SUMS · manifest · PCK 대조 PASS · macOS 스모크 PASS. Core PATCH가 있으면 여기서 0.3.5 한 번 | 단계 1 소유 전부(이 단계 단독) · (있으면) `core_info.gd` · `project.godot` · `CHANGELOG.md` | 단독 | 맥 | M |
| 3 | **P8-M macOS 실행 · 그림** | Q-PB8-11에 따라 MAN-P8-01 · 02 macOS · 가이드 macOS 그림(격리 속성을 붙여 첫 실행 경고 재현) · D-1 값 채움 | `docs/release/**` | — | 맥 + 사람 | S~M |
| 3 | **P8-W Windows 준비** | W-1 지시서 · zip 전달 꼴 · 판정 불가 표시(실행은 하지 않음) | docs/release/`P8_WINDOWS_SESSION_GUIDE.md`(새 — 이름 추정) | ✔ | 맥 | S~M |
| 4 | 반박 검토 R-α · R-β | R-α: 패키지 · 체크섬 · PCK 대조 · 고지 정직성 · 개인정보(manifest · 로그에 절대 경로 · 사용자 이름 없음). R-β: 보호자가 가이드를 따라 할 수 있나 | 읽기 전용 | — | 맥 | — |
| 5 | 수정 · 정본 동기화 → 게이트(→ PA) | 지적별 · Queen | — | — | 맥 | — |
| 나중 | Windows 차례(D-165 ① 다시 물음) | W-1 실행 · W-2 보정(Core PATCH) · 패키지 다시 | `core/infrastructure/platform/**` 등 | — | Windows 노트북 | ? |
| 연기 | Linux 실행(D-040 · D-165 ②) | 패키지는 단계 2에서 만든다 | — | — | — | — |

- **임계 경로**: `0 계약(bundle id · 아이콘 자리 · 판)` → `P8-X` ∥ `P8-P` ∥ `P8-V` → `P8-I 릴리스 후보` → `P8-M macOS 확인 · 그림 · 문서 값` → 반박 → 게이트. P8-C · P8-D 틀 · P8-W는 곁가지다.
- 단계 1의 동시 작업은 최대 5개(C · X · P · V · D)다. 합칠 수 있는 것: V → P(같은 `tools/release/` — 작으면), C는 어느 작업자에게 붙여도 된다(S). 뺄 수 있는 것: Windows `smoke_release.ps1` 초안(W-1 때 해도 됨) · dmg(zip으로 대체 — Q-PB8-5).
