# Phase 8 메모 — P8-X 단계 1 (릴리스 프리셋 셋 · 앱 아이콘) (작업자 메모, 정본 아님)

> 지시: Queen → P8-X(2026-12-22). 정본: `PHASE8_STEP1_BRIEF.md` 2 · 3.1 · 4절 · `PHASE8_PLAN.md` Queen 결정 6 · 7 · 10 · ADR-0027 결정 7 · 9. 기준 커밋 `7a18e3fb`(main과 같음).
> 작업 중 Queen이 더한 것: Q-I1-3 모듈 라이선스 글 포함 목록(2.6절) · 맥 사용자가 보는 앱 이름 확인(2.7절).
> 고친 것: `export_presets.cfg` · `.gitattributes` · 새 `tools/release/icon/**` · 이 메모 · `tests/unit/tools/test_project_settings.gd`의 PS-T07(Queen이 이 고침만 소유를 줌). **Core 변경 0** · `modules/` 변경 0.

## 1. 진행

| 단계 | 상태 | 결과 |
|---|---|---|
| 고치기 전 기준선 | 완료 | 세 프리셋 `--export-release`: windows 종료 0 · linux 종료 0 · **macos 종료 1**(앱 ID 없음), 로그 `ERROR` 6 · 6 · 8줄 — 조사 B.3과 같음 |
| 프리셋 채우기 | 완료 | 세 프리셋 모두 종료 0 · `ERROR` 0 · `WARNING` 0(2절) |
| 아이콘 | 완료 | 만들기 도구 + `boko.ico` · `boko.icns` · 원본 `.png` · 미리 보기(3절) |
| 벤치 프리셋 불변 | 완료 | options · 내보낸 바이트 같음, 포함 목록에 Q-I1-3 한 항목만 더함(2.4 · 2.6절) |
| Q-I1-3 포함 목록 | 완료 | 여섯 프리셋 모두 · PS-T07 좁힘(2.6절) |
| 시험 | 5절 | |

## 2. 프리셋

### 2.1 채운 값 (나머지는 엔진 기본값을 그대로 적음 — 기본값은 탐침 프로젝트에서 엔진에게 물어 확인)

| 프리셋 | 값 |
|---|---|
| `windows` | 아이콘 `res://tools/release/icon/boko.ico` · 회사 `BoKo` · 제품 이름과 설명 `BoKo – Coding Adventure` · 저작권 `© 2026 BoKo. All rights reserved.` · 자원 고치기 켬 · x86_64 · pck 분리(ADR-0027 결정 2) · 서명 끔 |
| `linux` | x86_64 · pck 분리 — 아이콘 칸이 없는 플랫폼(ADR-0027 결정 9) |
| `macos` | 앱 ID `app.boko.codingadventure` · 아이콘 `res://tools/release/icon/boko.icns` · 저작권 = Windows와 같은 글 · universal · 서명 = Xcode codesign + 신원 `-`(= ad-hoc) · 공증 끔 · 최소 OS x86_64 11.00 · arm64 13.00 · 분류 `Games`(엔진 기본) |

- 판 칸은 비워 둔다 — 비면 `project.godot`의 판(0.3.4)을 쓴다. 판을 두 곳에 적지 않는다.
- 저작권 글은 영어 한 줄("모든 권리 보유" = All rights reserved)로 두 OS가 같다. 개인 이름 없음.
- 서명 방식: Godot 내장 ad-hoc도 재 봤다(종료 0 · 검증 통과). 내장은 hardened runtime 표식이 붙어 지금까지 잰 앱과 달라지므로, 조사 때와 같은 애플 `codesign` 꼴로 명시했다.
- macOS `export_path`를 `build/macos/BoKo.zip` → `build/macos/BoKo.app`으로 바꿨다(2.7절 이유). 이 경로를 쓰는 도구 · 문서는 없다(검색 0건). `.app` · `.dmg` · `.zip` 셋 다 같은 프리셋으로 종료 0.

### 2.2 내보내기 결과 (격리 HOME · 공식 4.7.2 템플릿, SHA-512 다시 계산해 SUMS 줄과 같음)

| 대상 | 종료 | `ERROR` · `WARNING` | `file` | 크기(B) |
|---|---|---|---|---|
| `--import` | 0 | 0 · 0 | — | — |
| windows | 0 | 0 · 0 | `PE32+ executable (GUI) x86-64` | exe 109,251,072 · pck 17,023,624 |
| linux | 0 | 0 · 0 | `ELF 64-bit LSB executable, x86-64` | 73,519,416 · pck 같음 |
| macos → `.app` | 0 | 0 · 0 | `Mach-O universal binary with 2 architectures` x86_64 · arm64 | 실행 파일 169,617,632 |
| macos → `.dmg` | 0 | 0 · 0 | `zlib compressed data`, `hdiutil verify` VALID | 82,374,608 |
| macos → `.zip` | 0 | 0 · 0 | Zip | 75,021,078 |

### 2.3 안의 정보

- **macOS**: `codesign -dv` = `Identifier=app.boko.codingadventure` · `Signature=adhoc` · `flags=0x2(adhoc)` · `TeamIdentifier=not set`. `codesign --verify --deep --strict` = valid on disk · satisfies its Designated Requirement. 권한(entitlements) 비어 있음. `plutil -p` = `CFBundleIdentifier app.boko.codingadventure` · 판 0.3.4 · `NSHumanReadableCopyright "© 2026 BoKo. All rights reserved."` · 최소 OS arm64 13.00 / x86_64 11.00. 앱 안 `icon.icns` = 저장소 파일과 같은 바이트.
- **macOS 헤드리스 실행**(새 격리 HOME, `--quit-after 300`): 종료 0 · 오류 0 · 모듈 4 적재 · 격리 0. 창 실행은 하지 않았다.
- **Windows exe 자원**(직접 파싱): 회사 `BoKo` · 제품 이름 · 설명 `BoKo – Coding Adventure` · 저작권 글 · 판 0.3.4.0. 아이콘 6장(16 · 32 · 48 · 64 · 128 · 256)이 `boko.ico` 칸과 **같은 바이트**. 24 px 칸은 엔진이 넣지 않는다(엔진이 여섯 크기만 받음 — `.ico`에는 남겨 둠).
- 같은 자리에서 다시 내보내면 exe · `.app` 폴더 전체가 바이트까지 같다.

### 2.4 벤치 프리셋 불변

- `git diff`: preset.0~2의 options에 줄을 더했고, 바꾼 줄은 `macos`의 `export_path` 하나다. `[preset.3]`부터 파일 끝까지는 Q-I1-3 항목 세 번(프리셋마다 한 번)만 다르다 — 그 항목을 지우면 옛 글과 똑같다(확인).
- 옛 프리셋 파일과 새 프리셋 파일로 각각 내보내 견줌(같은 캐시): `bench_windows` exe + pck · `bench_linux` 실행 파일 + pck · `bench_macos` pck가 모두 같은 SHA-256.
- 벤치 로그의 빈 칸 `ERROR` 6줄도 사라진다. `build_windows_bench.sh`의 무해 줄 규칙은 이제 0줄을 센다(동작 그대로 — 규칙을 지울지는 P8-P).

### 2.5 PCK가 아이콘 전과 같은가

- **같다.** 같은 `.godot` 캐시에서 고치기 전 PCK와 새 windows · linux · macos PCK가 네 개 모두 같은 SHA-256. PCK 항목 1,398개에 `tools/` · `.ico` · `.icns` 0개.

### 2.6 모듈 라이선스 글 포함 목록 (Q-I1-3 — PHASE6_REPORT 미룸 줄)

- `include_filter`에 `modules/*/licenses/*.txt`를 **여섯 프리셋 모두** 한 번씩 넣었다.
- 벤치까지 넣은 이유: 자산 검사(`asset_check_ledger.gd`)의 `LICENSE_NOT_EXPORTED`가 벤치를 포함한 모든 프리셋을 본다. 저장소 사본에 견본 라이선스 글 + 모듈 대장 행을 넣어 확인 — 릴리스 셋에만 넣으면 `bench_*` 세 건 위반으로 FAIL, 여섯에 넣으면 PASS. 내보낸 PCK에도 그 글이 들어간다.
- 지금은 그런 모듈이 없어 릴리스 PCK는 넣기 전과 **같은 바이트**(windows · linux · macos). 벤치 PCK도 넣기 전 · 뒤를 잇달아 내보내면 같다.
- 엔진 필터의 `*`는 `/`에도 맞는다. 그래서 이 항목은 모듈 `licenses/` 아래 하위 폴더의 `.txt`까지 담는다 — 받아들임(Queen).
- **PS-T07 좁힘**: 이 항목 글자에 `*.txt`가 들어 있어 처음엔 여섯 건 실패했다. 이 시험은 뿌리의 로그까지 쓸어 담는 넓은 `*.txt`를 막는 것이다(TECH_SPIKE_REPORT 필터 함정 줄). Queen 허락으로 항목마다 보게 고쳤다: 와일드카드가 든 `.txt` 항목은 **정확히 `modules/*/licenses/*.txt`일 때만** 통과. 계획 ID · testcase 수 그대로(22).
- 판별력 — 시험 안 견본으로 넣어 모두 **거부**됨을 확인: `*.txt` · `assets/*.txt` · `modules/*/*.txt` · `modules/*/licenses/**/*.txt`. 옛 검사가 잡던 `*.txt*`와 대문자 `assets/?.TXT`도 거부한다(`.txt`로 "끝나는" 항목만 보면 `*.txt*`를 놓쳐서 "들어 있는" 항목으로 봄). 실제 프리셋 `linux`에 `assets/*.txt`를 넣은 변이도 `linux broad .txt filter: assets/*.txt`로 실패했다.
- 남은 틈: 모듈 검증기는 `licenses/` 폴더를 최상위 허용 목록에 두지 않아 `FILE_UNEXPECTED` **경고**를 낸다(오류 아님 — 모듈은 적재되고 결과도 PASS). 경고까지 없애려면 `ModuleValidator`와 MODULE_SYSTEM 2.1절을 고쳐야 한다(Core 변경 — 7절).

### 2.7 맥 사용자가 보는 이름 (설치 가이드용)

| 자리 | 값 |
|---|---|
| `.app` 파일 이름(경로를 `BoKo.app`으로 내보낼 때) | `BoKo.app` — 시스템 함수가 주는 화면 이름 = **BoKo** |
| `CFBundleName` · `CFBundleDisplayName` | `BoKo – Coding Adventure`(`project.godot`의 이름에서 온다 — 프리셋에 이름 칸이 없음) |
| Godot가 바로 만든 `.dmg` · `.zip` 안의 앱 | **`BoKo – Coding Adventure.app`**, `.dmg` 볼륨 이름도 긴 이름 — 프리셋으로 바꿀 수 없다 |
| 최소 macOS(`LSMinimumSystemVersionByArchitecture`) | Intel 11.00 · Apple silicon 13.00 |

- 그래서 "BoKo"로 보이게 하려면 **포장 도구가 `BoKo.app`으로 내보낸 뒤 `.dmg`를 직접 만들어야 한다**(볼륨 이름도 `BoKo`로).
- 첫 실행 경고(게이트키퍼) 창의 이름은 띄워 보지 않았다. 파일 이름 `BoKo`일 것으로 본다(추정 — P8-M이 격리 속성을 붙여 확인). 켜진 뒤 화면 위 메뉴 막대에는 긴 이름이 나올 수 있다(추정).
- `CFBundleDisplayName`을 `BoKo`로 바꾸는 길을 시험했다: 프리셋의 추가 plist 칸에 같은 키를 한 번 더 적으면 읽히는 값은 `BoKo`가 되고 서명 검증도 통과한다. 그러나 **한 plist에 같은 키가 두 번** 들어가 읽는 쪽마다 결과가 다를 수 있어 넣지 않았다. 바르게 고치려면 `project.godot`(Core)이다.

## 3. 아이콘

- 만들기: `godot --headless --path . --script res://tools/release/icon/make_app_icon.gd`(약 12초). `-- --check`는 저장소 파일과 다시 만든 바이트를 견준다(PASS 확인 — 9개 모두 같음). 창 · GPU · 네트워크 · 외부 그림 없음.
- 그림 출처: 몸 · 얼굴판 · 눈 · 볼 · 입 · 팔 = `BokoParts` 치수와 곡면 함수, 색 = `LowPolyPalette.BOKO_*`, 모자 = `LowPolyCosmetics.hat_explorer`와 같은 치수, 바탕 = 기본 월드 하늘색. 게임 모델 치수가 아이콘과 2.5 cm 넘게 어긋나면 도구가 FAIL을 낸다.
- 게임과 다르게 한 곳: 로우폴리 면 대신 촘촘한 격자(큰 그림에서 각이 보여서) · 눈 · 입을 조금 크게 · 손 흔드는 자세 · 등의 주머니와 꼬리 깃발은 뺌(깃발 대만 보여 연필처럼 읽힘).
- **직접 본 결과**(`tools/release/icon/preview/`, 밝은 바탕 · 어두운 바탕):

| 크기 | 본 것 |
|---|---|
| 256(48 · 64 포함) | 노란 모자 · 크림 얼굴 · 눈 · 볼 · 웃는 입 · 흔드는 손이 모두 보인다. 두 손이 타일 안에 들어온다 |
| 32 | 앞을 보는 얼굴. 눈 하이라이트 · 볼 · 웃는 입이 구분된다 |
| 16 | 네모난 눈 두 개(2×3 화소)와 웃는 입, 노란 모자가 읽힌다. 볼 · 하이라이트는 뺐다 |

- 첫 판(앞에서 본 모습)은 모자가 **꿀단지 뚜껑**처럼 보였다 → 큰 크기는 비스듬히 돌리고 손을 넣어 고쳤다. 작은 크기는 앞모습 그대로 두고 눈 · 입을 화소 격자에 맞췄다.
- macOS가 이 앱의 아이콘을 실제로 그린 그림(시스템 아이콘 함수로 꺼냄)도 봤다: 회색 바탕 타일 없이 둥근 네모 그대로 나온다. `iconutil`로 `.icns`를 다시 풀어 10칸 모두 읽힌다.
- Queen이 1024 · 16 · 32 px를 보고 받아들임. 사용자가 바꿔 달라고 할 수 있다(D-166 결정 10 — 사람 확인 몫).
- 이 폴더는 `.gdignore`라 엔진이 가져오지 않고 `.uid`도 생기지 않는다. 그래서 CI의 스크립트 검사(V3)도 이 `.gd`를 보지 않는다 — 대신 `--check-only`로 오류 0을 확인했다.

## 4. 찾은 문제

1. **PCK는 `.godot` 캐시가 바뀌면 바이트가 달라진다.** 캐시를 지우고 다시 가져와 내보내면 PCK 해시가 바뀐다(크기 · 파일 목록 · 순서는 같음). 원인: `.tscn` 37개에 노드 고유 번호(`unique_id`)가 없어, 엔진이 내보낼 때 임의 번호를 붙이고 `.godot/exported/`에 저장해 둔다. 달라지는 것은 그 `.scn` 37개의 번호 바이트뿐이고 JSON은 같다. 같은 폴더에서 캐시를 두면 해시가 같고, 세 OS PCK도 서로 같다. 벤치 PCK는 릴리스 내보내기가 사이에 끼면 달라진다(엔진이 이번 내보내기에 없는 장면을 캐시에서 지워서, 벤치 장면의 번호가 새로 붙음). 영향: 181 행 ⑦(다시 묶기 같은 해시)은 **같은 작업 폴더 · 같은 캐시**에서만 성립한다. 다른 폴더나 새로 받은 저장소에서는 PCK와 패키지 해시가 달라진다. 조사 B.5의 "결정적"은 캐시를 둔 경우였다.
2. **Windows 실행 중 창 아이콘(추정 — 확인 못 함)**: `project.godot`에 아이콘 설정이 없어서, 게임이 켜진 동안 창 제목 줄 · 작업 표시줄에는 엔진 기본 아이콘이 보일 수 있다. exe 파일 아이콘은 보코다. ADR-0027 결정 9는 Linux 창 아이콘만 적어 두었다. 고치려면 `project.godot` = Core PATCH.
3. **exe 아이콘 묶음 이름이 비어 있다(엔진 동작)**: 엔진이 자원을 다시 쓰면서 템플릿의 아이콘 묶음 이름을 잃는다. 아이콘을 넣기 전 exe도 같았다. 아이콘 자료는 온전하지만 탐색기가 제대로 보여 주는지는 Windows에서만 확인할 수 있다.
4. macOS 최소 OS arm64 13.00은 엔진 기본값이다. 템플릿 실행 파일 자체는 arm64 11.0이라고 적혀 있다. 기본값을 따랐다.

## 5. 시험

| 검사 | 결과 |
|---|---|
| `test_project_settings.gd`(PS-T07 포함) · `test_asset_check.gd` | 22/22 통과 |
| `asset_check_export.sh` | `EXPORT_LICENSE_CHECK RESULT: PASS … licenses=7/7` |
| `check_export_uids.sh`(새 macos 프리셋 · 릴리스 템플릿) | `U_MS_18 RESULT: PASS real=PASS fixture=PASS` |
| `check_export_hooks.sh`(〃) | `EXPORT_HOOK_CHECK RESULT: PASS` |
| 커밋 `e752580b`에서 세 릴리스 프리셋 다시 내보내기 | 종료 0 · `ERROR` 0 · `WARNING` 0, PCK는 고치기 전과 같은 바이트 |
| 문서 검사 | R1 종료 0(192/192) · R2 종료 0 · 추출 `total=665 r4=pass` · E 게이트 P7 `COMPLETE` |
| **전체 CI(`run_ci.sh --phase 7`)** | **이 가지에서 돌리지 않았다.** 다른 작업자가 자물쇠를 쥐고 있어 기다리다가 시작 전에 멈췄다(Queen 지시 — X · P · T를 합친 main에서 한 번 돈다). 통과로 세지 않는다 |

사용자 전역 Godot 폴더 · 실제 `BoKo` 폴더의 수정 시각은 시작 때와 같다. 네트워크 0.

## 6. 못 한 것

- 이 가지의 전체 CI(위 표). 이 가지로 확인한 시험은 관련 시험 22개와 내보내기 점검뿐이다.
- Windows · Linux 실행, Windows 탐색기 · 작업 표시줄에서 아이콘 보기(D-165 — 기기 없음).
- macOS 창 실행 · Dock 아이콘 보기(P8-M 몫. 헤드리스 실행만 했다).

## 7. 변경 요청

- **P8-P**: ⓪ macOS는 `BoKo.app`으로 내보낸 뒤 `.dmg`를 직접 만들기(2.7절) ① 결정적 묶기 확인은 같은 `.godot` 캐시에서 하고, 캐시가 다르면 PCK 해시가 달라진다는 것을 manifest나 메모에 적기(4절 1) ② 포장 도구가 `make_app_icon.gd -- --check`도 돌리면 아이콘이 모델과 어긋난 것을 잡는다(선택) ③ `test_release_tools.gd`에 "릴리스 프리셋 셋의 options가 비지 않음 · 앱 ID · 두 OS 저작권 글 같음" 시험 추가 — 지금 PS-T07은 options를 보지 않는다.
- **P8-D**: 맥 이름 · 최소 판은 2.7절 표 — 지금 가정(BoKo · Intel 11 · Apple silicon 13)이 맞다(포장 도구가 `BoKo.app`으로 만들 때). 패키지 안내 글 · README의 저작권 줄을 같은 글 `© 2026 BoKo. All rights reserved.`로. Windows 지시서에 "탐색기 · 작업 표시줄 · 창 제목 줄 아이콘 보기" 항목 추가(4절 2 · 3).

- **Core(v1.1 · 다음 PATCH)**: 모듈 최상위 허용 폴더에 `licenses/`(`txt`) 더하기 — `ModuleValidator.DIR_EXTS` + MODULE_SYSTEM 2.1절(2.6절).

## 8. Queen에게 묻는 것

1. 4절 1 — "같은 폴더 · 같은 캐시에서 다시 묶으면 같음"으로 181 행 ⑦을 읽어도 되는가? 새로 받은 저장소에서도 같게 하려면 `.tscn` 37개를 다시 저장해야 하고, Core와 모듈 변경이다. 권장: 이번에는 그대로 두고 v1.1.
2. 4절 2 — Windows 창 아이콘: 권장 = Windows 차례에 화면을 보고 정한다(Core 고침이 생기면 0.3.5에 함께).
3. macOS 앱 분류: `Games`(엔진 기본)로 두었다. `Educational-games`나 `Kids-games`로 바꿀지 — 앱 정보 한 줄이다.
