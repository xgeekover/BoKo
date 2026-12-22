# Phase 8 메모 — P8-P 단계 1 (릴리스 포장 · 출시 PCK 대조 · 고지 글 · 릴리스 스모크) (작업자 메모, 정본 아님)

> 지시: Queen → P8-P(2026-12-22) + 작업 중 받은 지시 셋(① 앱 이름 `BoKo.app` · 볼륨 이름 `BoKo` · 반복 확인의 종류를 manifest에 · `.txt` 허용 자리 ② 판을 도구에 박지 않음 · **브랜치 전체 CI는 돌리지 않음** ③ main 병합 뒤 실제 프리셋으로 마지막 실행).
> 정본: `PHASE8_STEP1_BRIEF.md` 2 · 3.2절 · TEST_PLAN 6.2절 REQ-PROC-181 · 182 · 5.6절 Phase 8 표 · ADR-0027 결정 1 · 3 · 6 · 7 · 8.

## 1. 진행

| 단계 | 상태 |
|---|---|
| 도구 · 견본 시험 작성 | 완료 |
| 실측(결정성 · dmg · 스모크 · 깨뜨린 견본 실물) | 완료 — 3 · 4절 |
| main 병합(P8-X · G · H · T) | 완료 |
| 병합 뒤 단위 시험 · 포장 · 스모크(커밋 `1d6ec321` — 실제 프리셋, 덮어쓴 것 없음) | 완료 — 4절 |
| 브랜치 전체 CI | **돌리지 않음**(Queen 지시 — X · P · T 병합 뒤 main에서 한 번) |

## 2. 만든 것

| 파일 | 하는 일 · 끝 줄 |
|---|---|
| `tools/ci/package_release.sh` → `tools/release/package_release.py` | 커밋 하나 → 세 OS 패키지. `PACKAGE_RELEASE RESULT: PASS\|TEST_ONLY\|FAIL …`(종료 0 · 3 · 1, 더러운 트리 4) · `--verify` → `PACKAGE_VERIFY RESULT: …` · `--install-records` → `PACKAGE_RECORDS RESULT: …` |
| `tools/release/check_release_pck.py` | 출시 PCK를 엔진 없이 읽어 커밋 블롭과 대조. `RELEASE_PCK_CHECK RESULT: PASS\|FAIL commit= compared= mismatch= forbidden= same_across_os= reasons=` |
| `tools/release/engine_notices.gd` · `make_notices.py` | 엔진 정보 함수 → `THIRD_PARTY.txt` + `licenses/`. `RELEASE_NOTICES RESULT: …` |
| `tools/release/smoke_release.sh` · `smoke_probe.gd` · `judge_smoke.py` | 패키지에서 꺼낸 사본을 켜 보고 로그 판정 → `SMOKE_<os>_<날짜>.md`. `RELEASE_SMOKE RESULT: PASS\|TEST_ONLY\|FAIL …` |
| `tools/release/smoke_release.ps1` | Windows **초안 — 한 번도 돌려 보지 않음**(이 맥에는 PowerShell도 없어 문법 확인도 못 함). 파일 머리 · 결과 줄(`draft=never_verified`)에 적음 |
| `tools/release/godot_templates.sh` | 템플릿 대조 · 설치 함수(벤치 도구와 나눠 씀). `GODOT_TEMPLATES RESULT: …` |
| `tests/unit/tools/test_release_tools.gd` + `tests/fixtures/release/release_checks.py` | 깨뜨린 견본 시험(계획 ID 없음) |

### 2.1 포장 차례

깨끗한 트리 확인 → 템플릿 SHA-512 다시 계산 · 격리 HOME 설치 → 커밋을 `git archive`로 **새 폴더에** 풂 → 가져오기(로그 오류 0) → 모듈 FULL → 세 OS `--export-release`(종료 0 · 로그 오류 줄 0, 허용 목록 없음) → 엔진이 원본을 고치지 않았는지 → `file` 형식 · 앱 ID · 판 · 저작권 글(두 OS 같음) · ad-hoc 서명 → PCK 대조 → 고지 글 → 묶기 두 번 · 다시 열어 넣은 것과 대조 → SHA256SUMS · manifest · PCK 대조 기록 → 스스로 다시 검사.

- 판은 `project.godot`와 Core 판 상수에서 읽는다. 다르면 `core_version_mismatch project.godot=… core_info.gd=…`로 멈춘다. 도구에 판 글자가 없다(견본 시험은 9.8.7로 돈다).
- 시험용 선택지(`--allow-dirty` · `--overlay` · `--placeholder-readme`)를 하나라도 쓰면 `git_dirty: true` · `TEST_ONLY`(종료 3)이고 `--install-records`가 거부한다.
- 끝난 릴리스 묶음이 이미 있으면 멈춘다(`release_exists` — 버리려면 `--replace`). 다시 만들면 해시가 달라 커밋된 기록이 가리키는 패키지가 사라지기 때문이다.
- `.dmg`: `BoKo.app`으로 내보낸 뒤 직접 만든다. 볼륨 이름 `BoKo`. 완성된 `.dmg`를 붙여 안의 앱 서명을 다시 확인한다(`signature_in_dmg`).
- 안내 글: 바이트 그대로 넣는다. Windows만 줄 끝 CRLF + UTF-8 BOM(옛 메모장이 한국어를 UTF-8로 읽게 — **BOM은 지시에 없던 덧붙임**). 원본은 LF 그대로다. 실제 패키지에서 대조함.

### 2.2 PCK 대조가 보는 것과 못 보는 것

- 바이트로 견준 것 125개 = 모듈 JSON 60 · Core 데이터와 번역 JSON 58 · 라이선스 글 7. 기준은 작업 파일이 아니라 커밋의 git 블롭이다.
- 가져온 그림 · 소리 · 글꼴 272개는 가져오기 기록의 원본 MD5 = 커밋 블롭, 결과 MD5 = PCK 안 바이트로 이었다.
- **한계**: 변환된 스크립트 325개와 장면 38개는 원문과 바이트로 견줄 수 없어 **있음만** 본다. 내용은 "새 사본 · 새 캐시에서 내보냄"이 받친다. 기록의 `derived`에 같은 말을 적는다.
- 금지 검사는 허용 목록 방식이다. PCK 항목 1,398개를 모두 커밋으로 설명할 수 있어야 하고, 설명 안 되는 항목은 이름이 무엇이든 떨어진다. `.txt`는 내보내기 목록에 이름으로 적힌 글꼴 · 소리 라이선스 글과 `modules/<id>/licenses/` 바로 아래만 된다.

## 3. 실측

| 무엇 | 결과 |
|---|---|
| zip · tar.gz를 두 번 묶기 | 같은 해시(파일을 만든 차례 · 시각이 달라도) |
| `.dmg`를 두 번 만들기 | **해시가 다르다.** 같은 원본 이미지를 두 번 변환만 해도 16바이트(조각 ID)가 다르고, 이미지 자체는 27바이트(시각 · 볼륨 ID)가 다르다. 억지로 고치지 않고 안의 목록 · 권한 · 바이트로 견준다 |
| 같은 커밋을 새 사본 둘에서 내보내기 | **PCK가 다르다**(P8-X 보고를 따로 확인). 장면 37개의 `node_ids`가 노드마다 4바이트씩 다르고, 그 배열을 빼면 37개 모두 같다. 글꼴 둘은 새 가져오기 7번 중 1번 달랐다(4번은 Jua만 봄) — 빈 `resource_name` 한 칸이 더 적힘(해 없음) |
| 같은 커밋 `1d6ec321`: 작업 트리 빌드 ↔ 새 복제본 빌드 | Windows · Linux 실행 파일은 같고 PCK와 세 패키지는 모두 다름 |
| 장면 37개에 고정 `unique_id`를 넣은 스크래치 사본 둘 | 새 가져오기 둘의 PCK가 **바이트까지 같음**(두 번만 잼. 글꼴의 드문 차이는 남을 수 있음) |
| 벤치 도구 고치기 전 ↔ 뒤 | exe · PCK · 실행 도구 · 템플릿 해시 모두 같음. 다른 것은 만든 시각과 그것이 든 zip뿐 |
| 외장 디스크 위 폴더에 `.dmg` 붙이기 | macOS가 거부(`Permission denied`) → 시스템 임시 폴더에 붙임 |
| `hdiutil create · attach · detach` | 이 macOS에서 "deprecated" 경고. 지금은 동작함 |

manifest `repeat_check`에 확인한 종류(`repack_from_same_export`), 가져오기 한 번으로 세 OS를 만든 것, 새 복제본 재현은 확인 · 주장하지 않음을 적는다. 그래서 **기록된 해시는 그 한 번의 빌드를 가리킨다 — 게이트 때 만든 패키지 파일을 따로 보관해야 한다.**

## 4. 돌린 것과 결과

병합 뒤, 커밋 `1d6ec321`, 깨끗한 트리:

| 무엇 | 결과 |
|---|---|
| `test_release_tools` 10 + 이웃 suite 5개 | 84 testcase · 실패 0 · 건너뜀 0 |
| 정적 검사 C2 · C3 · 브랜드 · i18n · 자산 · 추출기 | 모두 종료 0 · `total=665 r4=pass` |
| `package_release.sh`(작업 트리) | 종료 0 · `PACKAGE_RELEASE RESULT: PASS commit=1d6ec321… version=0.3.4 packages=3 repack=windows:same_hash,linux:same_hash,macos:same_content` |
| 같은 도구(새 복제본) | 종료 0 · 같은 끝 줄 |
| `smoke_release.sh --windowed` | 종료 0 · 세 실행 모두 적재 4 · 격리 0 · 오류 줄 0 · `RELEASE_SMOKE RESULT: PASS os=macos runs=3 windowed=pass`. 창 자물쇠를 잡고 놓음 |
| E 게이트 `--phase 8`(버리는 복제본에 기록을 넣고) | manifest · SHA256SUMS · PCK 대조 · 스모크 모두 빠진 칸 `gate_commit` 하나뿐(게이트 run이 아직 없음). 칸 함수를 따로 불러도 빠짐 0 · 결말 PASS |

| 패키지(시험 — 출시용 아님) | 크기(B) | SHA-256 |
|---|---|---|
| `BoKo-0.3.4-windows-x86_64.zip` | 53,613,918 | `c342e239e6f7f95c558738b16b5add58675a9e569959ff9532b608cf16911fb5` |
| `BoKo-0.3.4-linux-x86_64.tar.gz` | 44,040,243 | `fe04bd1e68aac9a38c04628be578d8a6af7ef2a6a904814ea7b79847c62c6153` |
| `BoKo-0.3.4-macos-universal.dmg` | 76,223,365 | `eafd84650a5e1f2baa94443bbb32059e618ccb0a01659bb993cf5ac343da4b3b` |

**깨뜨린 견본**

- 자동(파이썬 시험 30개): 모듈 JSON · Core 데이터 · 라이선스 글 1바이트 · 빠진 파일 6종 · 낡은 가져오기 · 금지 파일 9종 · 잘린 PCK 등 꼴 8종 · OS마다 다른 PCK · 더러운 트리 · 판 어긋남 · 색 표시 속 오류 줄 · 권한만 바뀐 파일 · 체크섬 1자 · 다른 커밋의 기록 · 빠진 고지 7종 · 스모크 로그 15종 · 템플릿 해시 — 모두 떨어짐.
- 실물(병합 전, 손으로): ① 실제 PCK의 모듈 `manifest.json` 1바이트(MD5까지 맞춤) → `mismatch=1` ② 실제 PCK 자르기 → `pck_broken` ③ 추적 안 된 JSON 둘을 넣고 내보내기 → `forbidden=2` ④ 빈 프리셋 → `import exit=0 errors=6` ⑤ 앱 안 PCK를 고친 `.dmg` → 스모크 `codesign`에서 멈춤 ⑥ 고치고 **다시 서명한** `.dmg`(첫 월드가 더 높은 Core 판을 요구) → `loaded=3 quarantined=1`로 떨어짐. 이때 오류 줄은 0이었다 — 오류 줄만 세는 스모크였다면 통과했을 것이다.

만드는 동안 도구가 스스로 잡은 것: `.uid` 없는 새 스크립트 · manifest에 섞인 이 컴퓨터의 절대 경로(universal 실행 파일의 `file` 출력 둘째 줄).

## 5. 하지 않은 것 · 확인 못 한 것

- **브랜치 전체 CI**: 돌리지 않음(Queen 지시).
- **Windows 스모크 `.ps1`**: 돌려 보지 않음 · 문법 확인도 못 함.
- **Linux 스모크**: 같은 `.sh`에 갈래를 넣었지만 Linux에서 돌려 보지 않음(D-165 ②).
- 위 실물 견본 ①~⑥은 병합 뒤 다시 돌리지 않았다(도구의 그 부분은 그대로 — 자동 견본은 다시 돌림).
- 격리 속성이 붙은 `.dmg`의 첫 실행(내려받은 파일 상황)은 보지 않음(P8-M 몫).
- 기록은 저장소에 넣지 않았다(시험 묶음). 게이트 때 `--install-records`로 넣는다.

## 6. 변경 요청

| 받는 쪽 | 요청 |
|---|---|
| **Queen** — TEST_PLAN 6.2절 181 행 ⑦ | 이렇게 고치기를 제안: "**반복 묶기** — 같은 내보내기 결과를 두 번 묶어 zip · tar.gz는 SHA-256이 같고, `.dmg`는 안의 파일 목록 · 권한 · 바이트가 같음(`hdiutil`이 볼륨 ID · 시각을 새로 써 파일 해시는 다르다). 세 OS는 가져오기 한 번에서 만든다. 새 복제본에서 다시 만든 것과의 바이트 같음은 요구하지 않는다" |
| **Queen** — ADR-0027 결정 1 · 6 | "같은 커밋에서 다시 묶으면 같은 해시"를 위 문장에 맞추고, `.dmg`는 엔진이 아니라 포장 도구가 `BoKo.app`에서 만든다는 줄(볼륨 이름 `BoKo`)을 더함 |
| **Queen**(선택) — Core 0.3.5 | 장면 37개에 고정 `unique_id`를 넣으면 새 복제본에서도 PCK가 같아진다(3절 실측). 그중 4개는 모듈 장면이라 모듈 데이터 규칙에 걸린다. 급하지 않다 |
| **P8-M** | 스모크 뒤 `package_release.sh --install-records build/release/<판>`이 네 기록을 자리로 옮긴다(통과하지 못한 스모크 · 시험 묶음은 거부) |
| **P8-D** | `.dmg`에 응용 프로그램 바로 가기는 **넣지 않았다**(안내 글의 복사 · 붙여 넣기 순서와 맞음) |

P8-X가 제안한 아이콘 `--check`는 포장 단계에 넣지 않았다(선택 사항 — 0.3.5에서 보코 모습이 바뀌면 포장이 막힌다). 벤치 도구의 "무해 줄" 규칙은 그대로 뒀다 — 이제 0줄을 센다.

## 7. Queen에게 묻는 것

1. 게이트 때 만든 세 패키지를 어디에 보관할까? 다시 만들면 해시가 달라진다. 제안: `build/release/<판>/`을 저장소 밖 한 곳에 더 복사.
2. `.dmg`에 응용 프로그램 바로 가기를 넣을까? 지금은 안 넣음(안내 글과 맞춤).
3. Windows 안내 글의 BOM을 그대로 둘까? 제안: 둔다.
