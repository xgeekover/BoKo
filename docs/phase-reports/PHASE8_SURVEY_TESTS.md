# P8-PA 조사 — Phase 8 게이트·시험·CI·릴리스 문서 (2026-12-22, 읽기 전용 조사)

> **Phase 8 착수 조사 원본**(읽기 전용 조사 작업자 산출 — 게이트 · 시험 · CI · 릴리스 문서 요구). Queen이 P8-PB(내보내기 · 패키지 · 플랫폼 격리 · 작업 분해)와 대조해 `PHASE8_PLAN.md`를 쓴다. **결정은 `PHASE8_PLAN.md`와 BRIEF가 정본**이다 — 이 문서의 권장안 · 추정이 그와 다르면 PLAN을 따른다. 줄 번호는 조사 시점(HEAD `1417ec17` — D-165 커밋) 기준이다.

- 범위: 게이트 · 시험 · CI · 릴리스 문서 요구만 본다. 저장소는 읽기만 했다(Godot 미실행 · CI 미실행 · git 쓰기 0 · `build/` 안 건드림 — 목록 · 로그 읽기만 · 스크래치 출력만).
- 이미 정해진 것(다시 묻지 않음)
  - **D-164**(BRIEF L190): Phase 7 승인 열네 가지 → Phase 8 착수. P7의 판정 불가 · 미달 행은 이름 지정 승인으로 넘어옴
  - **D-165**(BRIEF L191): ① Windows 실행 확인(노트북 + Claude Code 세션 · MAN-P8-01 · 02 사람 체크리스트) = **미룸** — 맥에서 할 수 있는 일 먼저, Windows 몫은 맥 작업 뒤 다시 묻는다(그때까지 판정 불가 · 통과로 세지 않음) ② Linux 실행 확인 = **계속 연기**(D-040 · 홈 서버 Docker 근사도 하지 않음 · Linux 빌드는 만든다 · REQ-PLAT-007 근사도 없음) ③ 설치 가이드 리허설(작성자 아닌 사람) = **못 함 — 대기**
  - **OD-31 = (1)+(a)**(D-126 · BRIEF L152 · OPEN_DECISIONS L71): 서명 · 공증 없이 + 경고 대처 가이드(그림) + 파일 직접 전달
  - **D-052**(BRIEF L78): 객관적으로 잴 수 있는 몫은 자동 대리 점검, 사람만 판단할 몫은 "사람 확인 대기" 목록. 자동은 "작성자 아닌 사람" 조건을 채우지 않는다
  - **ADR-0023 · G-RULE-3 · 6 · 7**(ADR-0023 L16~21 · TEST_PLAN L933 · L936 · L937): 판정 불가 ≠ 통과, 진행은 기준 이름 지정 승인으로만, 승인 항목은 릴리스 문서 "알려진 문제"에 남는다
  - **D-163 ② ③ ⑤**(BRIEF L189): Phase 8 첫 CI 변경에서 W1 3,500 → 6,000 s · UX-A03 시험 3,000 → 3,300 s / P7 판정 불가 · 미달 행 → 릴리스 노트 "알려진 문제" / E 게이트 SCN06-3RUN 커밋 대조 = Phase 8 도구 몫
  - **D-034 · REQ-MOD-911**(BRIEF L60 · PRD L430): 내보내기 직전 `check_modules --all --profile full` PASS, 출시 PCK 모듈 바이트 = CI 검사본
- 기계 근거(이번 조사에서 실제로 돌린 것 — 모두 읽기 전용 · 스크래치 출력)
  - `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json` → `PLANNED_TESTS RESULT: PASS total=665 r4=pass`(CE 241 · MS 164 · UX 11 · TP 249). Phase별: P1 118 · P2 9 · P3 301 · P4 217 · P5 9 · P6 9 · **P7 1(LK-T11) · P8 1(SD-T24)**
  - `python3 -I tools/ci/check_required_tests.py <scratch>/run_p{7,8} --phase {7,8} --repo .`(스크래치 폴더에 `planned_tests.json` 사본만 — XML이 없어 R3 · R5 FAIL은 의미 없음) → P7 `required=664 missing=0` · **P8 `required=665 missing=1` — `missing_in_source: SD-T24`** · `removed_since_last_gate: []`(비교 대상 = `evidence/P7/20261221T122439Z-0918939-hvvs/planned_tests.json`)
  - `python3 -I tools/ci/check_required_tests.py --evidence --phase 8 --repo . --out <scratch>/ev8.json` → **`REQUIRED_EVIDENCE RESULT: NO_SPEC phase=8 items=0 …`(종료 1)** · 같은 명령 `--phase 7` → `COMPLETE phase=7 items=10 present=10`(종료 0)
  - P7 게이트 증거 `docs/phase-reports/evidence/P7/20261221T122439Z-0918939-hvvs/run.json`의 단계 시간 + 로컬(저장소 밖) `build/ci/<hvvs>/` 결과 XML 셋 · `logs/PR_plug_rehearsal.log`를 스크래치 스크립트로 읽음(느린 testcase · 리허설 안쪽 시험 시간)
  - `grep -c ERROR build/windows_bench/export.log build/macos_bench_local/export.log` → 각 6(내용 = `ERROR: Cannot get keys from nonexistent section "preset.{0,1,2}.options".` 세 줄 + 위치 줄)
  - `ls build/godot_templates/…` · `verify.json` 읽기 → 공식 4.7.2 템플릿 tpz `sha512_match: true`(2026-12-19), 격리 HOME 템플릿 자리에는 **Windows 템플릿 둘 + version.txt만**(Linux · macOS 템플릿 없음)
  - `command -v sandbox-exec file shasum hdiutil spctl codesign xattr lsof tar` → 모두 있음 · `pwsh` 없음
- 표기
  - **(추정)** = 코드 · 문서 · 실행 결과로 확인하지 않은 판단
  - "hvvs" = P7 게이트 run `20261221T122439Z-0918939-hvvs`
  - TP = `docs/quality/TEST_PLAN.md` · PP = `docs/quality/PERFORMANCE_PLAN.md` · OS = ORIGINAL_SPEC(`docs/_shared/ORIGINAL_SPEC.md`)
  - 분류 (a) 맥에서 지금 자동으로 완전히 가능 · (b) 맥에서 가능하나 사람 점검의 대리 · 자동 몫뿐 · (c) Windows 노트북 필요(나중) · (d) Linux 연기 → 판정 불가 · (e) 사람만 — 대기

---

## A. 게이트 판정표 — 행별(REQ-PROC-181~184)

정본은 다음 셋이다.
- 원문 §13 Phase 8(OS L896~913): 목표 7줄 · 게이트 4줄(각 플랫폼 빌드 성공 · 각 플랫폼 실행 테스트 성공 · 핵심 기능 정상 작동 · 최종 릴리스 문서 작성)
- TP §6.2 P8 행 L1000~1004 · §6.3 L1018 · L1021(판정 불가 행) · §6.4 L1037("그 밖의 P0~P8 게이트 = **달성형**" — 184도 보고형이 아니다)
- PRD L1048~1051 수용 기준 · 원문 §17(OS L1014~1033 — 12조건, PRD 부록 D L1929~1946)

### A-1. 기준별로 있는 것 · 없는 것 · 판정 가능성

| 게이트 · 기준 | 있는 것 | 없는 것 | 맥 자동 | 기기 · OS | 사람 |
|---|---|---|---|---|---|
| **181 ①** 세 OS 내보내기 종료 0 | 릴리스 프리셋 3종(`export_presets.cfg` L1~66 — 경로 `build/windows/BoKo.exe` L12 · `build/linux/BoKo.x86_64` L34 · `build/macos/BoKo.zip` L56) · 검증된 공식 템플릿 tpz(로컬 `build/godot_templates/`) · 스파이크 실측(TECH_SPIKE L370~374 — Linux · Windows 종료 0) | **릴리스 프리셋 `[preset.0~2.options]`가 비어 있다**(L21 · L43 · L65). 격리 HOME에 Linux · macOS 템플릿 없음(Windows만). 이 저장소에서 릴리스 프리셋으로 `--export-release`를 한 기록 없음(벤치 · `--export-pack`만 — `build_windows_bench.sh` L280~ · `check_export_uids.sh`) | **가능**(a) | macOS에서 3종 다(TP L1001 ✘) | 없음 |
| **181 ②** 로그 오류 0 | 오류 줄 검사 함수 `check_export_log`(`tools/development/build_windows_bench.sh` L114~125) | **지금 모든 내보내기 로그에 `ERROR:` 3줄**(빈 옵션 절 — 같은 파일 L115 `BENIGN_RE`가 "owner P8"로 무해 처리). 글자 그대로의 "로그 오류 0"은 지금 **불통과**다 | 옵션을 채우면 가능(a) | — | 없음 |
| **181 ③** `file` 형식 | 스파이크 예(PE32+ · ELF 64 — TECH_SPIKE L372~373) | macOS `.dmg`(ADR-0027 L22) 판정 문구가 없다 — `.dmg`는 `file`이 "zlib compressed data" 등으로 나올 수 있다(추정) → 안의 `Contents/MacOS/BoKo`가 Mach-O universal(x86_64 · arm64)인지 + `hdiutil verify`. `.pck` = 머리 `GDPC` | 가능(a) | — | 없음 |
| **181 ④** SHA-256 | ADR-0027 L25(`BoKo-<ver>-SHA256SUMS.txt` + 릴리스 노트) | 포장 스크립트 `tools/ci/package_release.sh` 없음(ADR-0027 L28 · L49 · PHASE6_REVIEW L119) | 가능(a) | — | 없음 |
| **181 ⑤** 내보내기 직전 `check_modules --all --profile full` PASS | `tools/ci/check_modules.sh`(C5와 같은 것) · MODULE_SYSTEM L569 · L1480 "P8 릴리스 = 내보내기 직전 같은 소스 트리로" | 포장 절차 안의 순서 · 같은 커밋 기록 | 가능(a) | — | 없음 |
| **181 ⑥** 출시 PCK 모듈 바이트 = CI 검사본(D-034) | PCK를 빈 프로젝트에 붙여 `res://` 파일을 읽고 SHA-256을 견주는 선례 `tools/development/asset_check_export.sh` L8~11(라이선스 `.txt`) | 모듈 JSON 대조 도구 없음. 범위 주의: 씬 · 스크립트는 내보내기에서 바뀐다(`.tscn.remap` → `.scn`, `.gdc` — MODULE_SYSTEM L2046 U-MS-04) → **바이트 대조 = 모듈 JSON · 원문 그대로 실리는 파일**, 씬 · 스크립트는 같은 커밋 내보내기로 보증(추정) | 가능(a) | — | 없음 |
| **182 ①** MAN-P8-01 macOS(설치 → 첫 실행 경고 대처 → 실행 → 종료 → 재실행 · 저장 위치 — TP L1103) | 수동 양식 §7.1(TP L1067~1089) · 작성자 실행 선례 MAN-P2-01(`evidence/P2/MAN-P2-01_2026-11-30.md` — "작성자 가능" 항목을 작성자가 대본으로 찍음) | 설치 가이드 · 패키지 자체가 없음. Gatekeeper 대화 상자 "열기"는 사람 조작 | 경고 대처 빼고 (b) | macOS ✘ | 경고 대화 상자 · 가이드 따라 하기(e) — **MAN-P8-01에는 "작성자 아닌 사람" 조건이 없다**(TP L1103 실행자 = "각 OS 기기") |
| **182 ②** 그 OS에서 스모크(내보낸 빌드 부팅 · 표식 줄 — TP L1002) | 부팅 로그 줄 `boot finished — starting`(`presentation/app/app.gd` L122) · 공식 릴리스 템플릿에 `override.cfg` 자동 로드로 점검 노드를 붙여 진짜 릴리스 부팅을 돌린 선례(`tools/development/check_export_uids.sh` L13~17) | **제품 릴리스 표식 줄이 없다** — PP L167 "릴리스 빌드 표식은 미룬다(P8 — 제품이 아직 이 줄을 내지 않는다)". 릴리스는 개발 인수(`--auto-quit` 등)를 무시한다(`app.gd` L336~338) → 스스로 끝나는 길도 없다. `run_ci.ps1` 없음(TP L691 · BRIEF L69 "P8") | 하네스를 만들면 가능(a)/(b) | macOS만. Windows (c) · Linux (d) | 없음 |
| **182 ③** Windows MAN-P8-01 + 스모크 | 벤치 zip · `run_bench.ps1` · 세션 지시서 선례(`docs/release/perf/RD_SESSION_GUIDE.md`) | 릴리스 zip · 릴리스 스모크 `.ps1`. 이 맥에 `pwsh`가 없어 `.ps1`을 시험할 수 없다 | 준비만 | **(c) — D-165 ① 미룸** | 사람 |
| **182 ④** Linux | Linux 빌드(내보내기)는 만든다 | — | — | **(d) — D-165 ② · D-040** | — |
| **183 ①** MAN-P8-02 macOS 핵심 흐름(시작 · 월드 선택 · 블록 조립 · 실행 · 저장 · 언어 전환 — TP L1104) | 자동 대리 점검 대본(`tools/development/auto_playcheck/run_p4_flow.sh` — `w1_full` · `p6_full` · `p6_full_kbd` 등, 실제 입력 길) · SCN-04 · 06 · 07(headless) | 대본은 **에디터 바이너리 + `--script`**로 원본 트리를 돈다(`run_p4_flow.sh` L64~66 · `p4_main.gd` `extends SceneTree`) — 공식 릴리스 템플릿은 `--script`를 거부한다(`check_export_uids.sh` L15 "N-C03"). 내보낸 빌드에서 도는 대본이 없다 | (b) | macOS ✘ | 체감 · 이해 몫(e) |
| **183 ②** 네트워크를 끈 상태로 전체 흐름(PLAT-011 · TP L1104) | 정적: C3 계층 검사 R-12가 `HTTPRequest` · `HTTPClient` · `StreamPeerTCP` · `PacketPeerUDP` · `WebSocketPeer` · `MultiplayerPeer` · `OS.shell_open` 등을 금지(`tools/development/layer_rules.json` L206~219) | 실행 중 네트워크 차단 확인 기록 없음 | (b) — `sandbox-exec`(있음)로 망을 막고 실행 | macOS ✘ | — |
| **183 ③ ④** Windows · Linux | — | — | — | (c) · (d) | 사람 |
| **184 ①** 릴리스 노트(PROC-040 — 버전 · 기능 · 알려진 문제 · §17 조건 판정 · 테스트 결과 링크, PRD L696 · TP L1004) | CHANGELOG(`[Unreleased]` L5 · `[0.3.4]` L25) · Phase 보고서 · 게이트 증거 · PRD 부록 D(12조건 → 판정 근거 게이트) | `docs/release/`에 릴리스 노트 · 설치 가이드 없음(지금 `docs/release/perf/`만) | 쓰기 (a) | — | 판정 방법 = **리뷰**(TP L941 정의: 작성자 아닌 사람의 검토 기록) → (e) |
| **184 ②** 설치 가이드(PLAT-014 — 보호자용 · OS 경고 대처 포함, ADR-0027 L27 = docs/release/`INSTALL_ko.md` · `INSTALL_en.md`, 7항목) | 목차(ADR-0027 L27 ①~⑦) · 저장 위치(ADR-0025 결정 4) | 문서 없음 · 경고 그림 없음 | 쓰기 · macOS 그림 (a)/(b) · Windows SmartScreen 그림 (c) | — | — |
| **184 ③** 작성자 아닌 사람이 따라 해 본 기록(MAN-P8-03 — TP L1105) | — | — | — | 각 OS 기기 | **(e) — D-165 ③ 대기** |

### A-2. 행 판정 예상(G-RULE-7 — 가장 나쁜 기준 값)

| 행 | 맥 작업만으로 | 막는 것 · 남는 것 |
|---|---|---|
| **181** | **통과 가능**(a) — 세 OS 모두 macOS에서 내보내기 · 형식 · 체크섬 | 릴리스 프리셋 옵션 채우기(로그 `ERROR` 0) · Linux · macOS 템플릿 설치 · 포장 스크립트 · PCK 모듈 바이트 대조 도구 |
| **182** | macOS 몫 = 대리 점검 + (Q-PA8-3 답에 따라) 작성자 실행 체크리스트로 통과 가능 · **Windows 판정 불가(D-165 ①) · Linux 판정 불가(D-165 ② · D-040)** → **행 = 판정 불가** | 이름 지정 승인("REQ-PROC-182 Windows 몫 · Linux 몫") |
| **183** | 182와 같은 꼴 → **행 = 판정 불가** | 이름 지정 승인 |
| **184** | ① ② 쓰기 가능 · **③ 리허설 = 사람 대기(D-165 ③)** · ① "리뷰"도 사람 → **행 = 판정 불가(사람 대기)** | 이름 지정 승인("REQ-PROC-184 ③ 설치 가이드 리허설") |

- P8은 **마지막 Phase**다. 판정 불가로 넘긴 항목은 "다음 Phase 보고서"가 없으므로 **릴리스 노트 "알려진 문제"가 유일한 자리**다(G-RULE-3 · TP L933).
- §6.4 L1037: P8 네 행은 모두 **달성형**이다 — 184도 "문서가 있으면 통과"가 아니라 리허설 기록까지가 기준이다(PRD L584 PLAT-014 수용 기준).

### A-3. P8 게이트 항목 분류 — (a)~(e)(D-165 반영)

| # | 항목 | 출처 | 분류 | 맥에서 지금 할 수 있는 것 |
|---|---|---|---|---|
| 1 | 세 OS 내보내기 종료 0 · 로그 `ERROR` 0 | TP L1001 · PRD L1048 | (a) | 프리셋 옵션 채움 → 내보내기 → `check_export_log`를 허용 목록 없이 |
| 2 | `file` 형식 · SHA-256 · `SHA256SUMS` | TP L1001 · ADR-0027 L25 | (a) | 포장 스크립트가 기록 |
| 3 | 내보내기 직전 FULL PASS · PCK 모듈 바이트 대조 | D-034 · PRD L430 · MODULE_SYSTEM L1480 | (a) | `check_modules.sh` + PCK 탐침(asset_check_export.sh 꼴) |
| 4 | 패키지 형식(zip · tar.gz 실행 권한 · dmg/zip) · 안의 구성(`BoKo.exe` + `.pck` + `README_ko/en.txt` + `THIRD_PARTY.txt`) | ADR-0027 L16~22 · PRD L583(PLAT-013) | (a) | 목록 대조 · `tar -tvf` 권한 |
| 5 | 빌드 폴더 `build/{windows,linux,macos}/` | PRD L585(PLAT-015 Should) | (a) | 프리셋 경로 그대로 |
| 6 | 라이선스 글이 실제 PCK에 실림(릴리스 프리셋 3종) | `asset_check_export.sh` L1~11 · `THIRD_PARTY.md` L9 | (a) | `--preset windows|linux|macos` 세 번 |
| 7 | 엔진 서드파티 고지(FreeType · HarfBuzz 등) `THIRD_PARTY.txt` | PHASE6_REPORT L221 · PHASE6_NOTES_F3 L124(R-F3-3) · BRIEF L151(D-125 ⑧) | (a) | headless에서 `Engine.get_copyright_info()` · `get_license_info()` 출력 → 파일. 엔진 MIT 원문은 이미 정보 탭(`settings_screen.gd` L279) |
| 8 | Q-I1-3 모듈 자기 라이선스 `modules/*/licenses/*.txt`를 포함 목록에 | PHASE6_REPORT L220 · BRIEF L147(D-121) | (a) | `export_presets.cfg` include_filter 한 번(지금 그런 모듈 없음) |
| 9 | 릴리스 빌드에 스크립트 원문 없음 · uid 표(U-MS-04 · U-MS-18 · U-AR-15) 재실측 | MODULE_SYSTEM L2046 · L2059 · ARCHITECTURE L3632 | (a) | `check_export_uids.sh --variant real`을 릴리스 프리셋으로 |
| 10 | 개인정보 · 계정 · 광고 · 결제 · 네트워크 없음(정적) | PRD L708~715(SAFE-001 · 002 · 901~906) | (a) | C3 R-12 · UX-H10 도구(`uxh_check.gd` L14) · LG-T01 · 02(`privacy_scan.gd`) · 저장 스키마 시험 — 이미 CI에 있음 |
| 11 | macOS 릴리스 빌드 부팅 스모크(표식 줄) | TP L1002 | (a)/(b) | B-절 대리 P-1 |
| 12 | MAN-P8-01 macOS 객관 몫(풀기 · 실행 · 종료 · 재실행 · 저장 위치) | TP L1103 | (b) | P-1 · P-2 · P-3 |
| 13 | MAN-P8-01 첫 실행 경고 대처(Gatekeeper) | TP L1103 · ADR-0027 L26 | (b) 대리 + (e) | P-6(`xattr` 격리 표시 + `spctl --assess` 거부 확인 · 가이드 그림 찍기). 대화 상자를 따라 여는 것은 사람 |
| 14 | MAN-P8-02 macOS 핵심 흐름 | TP L1104 | (b) + (e) | P-5 |
| 15 | 네트워크 끈 전체 흐름(macOS) | TP L1104 · PRD L581 | (b) | P-4(`sandbox-exec` 망 차단 + `lsof -i` 소켓 0) |
| 16 | 릴리스 빌드 부팅 · RSS 스모크(벤치 빌드와 5 % 안) | PP L764(P8 행) · PP L184 | (b) 참고(M4 = 기준 기기 아님) | P-9 |
| 17 | 릴리스 노트 · §17 12조건 표 · 알려진 문제 · 시험 결과 링크 | PRD L696 · L194(BRAND-018) · 부록 D L1929~1946 | (a) 쓰기 · 리뷰 (e) | D-절 |
| 18 | 설치 가이드 ko · en + macOS 경고 그림 | ADR-0027 L27 · PRD L584 | (a)/(b) | Windows 그림은 (c) |
| 19 | 설치 가이드 리허설(작성자 아닌 어른) | TP L1105 · L1021 | **(e)** | D-165 ③ 대기 |
| 20 | Windows 내보낸 빌드 실행 · MAN-P8-01 · 02 · 스모크 · 오프라인 | TP L1002~1003 · L1018 | **(c)** | 세션 꾸러미 준비만(Q-PA8-9) |
| 21 | compat(ANGLE) Windows 확인 | D-149 ④(BRIEF L175) · PHASE7_REPORT L247 | (c) | — |
| 22 | SD-T24 Windows rename 의미 · IT-SL-11 실물 잠금(Windows) | TP L334 · L407 · L1019 · ARCHITECTURE L3613(U-AR-03) | (c) | macOS 몫 태그(B절) |
| 23 | Windows OS 배율 125 · 150 % 화면 | TP L1020 | (c) | — |
| 24 | PT-05 축약(30분) Windows · Linux(171 · 173 다른 OS 몫) | TP L1017 | (c) · (d) | P7에서 판정 불가로 승인됨(D-164 ② ⑥) — 다시 할지 선택 |
| 25 | GPU 타이머 · OS GPU 사용률(Windows) | TP L1014 · PP L842(U-PP-14) | (c) | — |
| 26 | 읽어 주기 실기기(Windows SAPI · Linux) · BUG-0101 Windows | PHASE6_REPORT L228 · L260 · PHASE7_REPORT L271 | (c) · (d) · macOS는 (e) | — |
| 27 | Linux 실행 · MAN-P8-01 · 02 · REQ-PLAT-002 실행 몫 · REQ-PLAT-007 | D-165 ② · D-040 · TP L1016 | **(d)** | Linux 빌드만 |
| 28 | MAN-SAFE-01 · UX-H01~H14 · MAN-P4-01 · MAN-P6-01 · 어린이 확인 · W2 기준 그림 · 소리 · IP 대조 등(P2~P7 사람 확인) | PHASE6_REPORT L246~263 · PHASE7_REPORT L264~273 | **(e)** | 자동 몫은 이미 있음 — 알려진 문제에 남김 |

### A-4. (b) 대리 점검 — 구체안(작성자 측 실행 · "사람 확인"을 대신하지 않음 — D-052)

| # | 대리 | 방법(추정 포함) | 잡는 것 | 근거 · 선례 |
|---|---|---|---|---|
| **P-1** | macOS 릴리스 부팅 스모크 | 포장된 `.app`(dmg면 `hdiutil attach`)의 `Contents/MacOS/BoKo`를 **격리 HOME** · 외부 시간 제한(`tools/ci/to`)으로 창 모드 실행 → 부팅 로그(`…/Library/Application Support/BoKo/logs/boko.log` — `use_custom_user_dir` PS-T09) `boot finished — starting` 1줄 · `ERROR` 0 · 모듈 4 loaded · 격리 0. 끝내기: 릴리스가 개발 인수를 무시하므로(`app.gd` L336) ① `override.cfg` 자동 로드 점검 노드(`check_export_uids.sh` 선례 — 제품 파일 불변)가 메인 메뉴를 확인하고 표식 줄 · 스크린샷 뒤 T16으로 끝내거나 ② 제품에 `--perf-marks` 릴리스 표식(PP L167 — Core 변경)을 넣는다(Q-PA8-4) | 템플릿 · PCK 짝 오류, 릴리스에서만 나는 부팅 실패(uid · 어휘 검사 생략 경로 — MODULE_SYSTEM L565) | TP L1002 "내보낸 빌드 부팅 · 표식 줄" |
| **P-2** | 종료 → 재실행 · 저장 위치 | P-1을 같은 HOME으로 두 번 → 둘째 부팅 로그 `save` 상태 정상 · 저장 파일이 `Library/Application Support/BoKo/` 아래에만 · 다른 곳 0 | MAN-P8-01 "종료 → 재실행 · 저장 위치" 객관 몫 | TP L1103 · ARCHITECTURE §11.1 |
| **P-3** | 두 번째 실행(릴리스 빌드) | A를 띄운 채 B 실행 → B 로그 `another BoKo is already running`(`app.gd` L288) · A 저장 불변 | IT-SL-11의 릴리스 빌드 판(아이콘 두 번 누르기) | TP L407 · `instance_harness.sh` 꼴 |
| **P-4** | 네트워크 차단 | P-1 · P-5를 `sandbox-exec -p '(version 1)(allow default)(deny network*)'` 안에서(이 맥에 있음 — 다만 Apple이 "deprecated"로 둔 도구, 추정) + 실행 중 `lsof -i -a -p <pid>` 표본 = 0 | 숨은 네트워크 의존(엔진 · 애드온) — 정적 R-12와 짝 | PRD L581 · L710 |
| **P-5** | 핵심 흐름(릴리스 빌드) | P-1의 점검 노드가 하네스 PCK(`tools/development/auto_playcheck/**`를 따로 `--export-pack` — 저장소 프리셋을 늘리지 않고 복사본 프로젝트에서, `check_export_uids.sh` fixture 변형 꼴)를 `ProjectSettings.load_resource_pack`으로 붙여 대본 일부(시작 → 월드 선택 → 블록 조립 → 실행 → 저장 → 언어 전환)를 밟는다 — `p4_main.gd`가 `SceneTree` 스크립트라 **노드형 진입점이 새로 필요**(추정 — 가능성 미확인). 못 하면 대체 = 게이트 커밋에서 `run_p4_flow.sh --plan w1_full` · `p6_full_kbd`(원본 트리 · 에디터 바이너리 — 같은 코드, 더 약한 근거) | MAN-P8-02 객관 몫 | D-052 · AUTO-P4-01 선례(TP L1101) |
| **P-6** | 첫 실행 경고(Gatekeeper) | 패키지를 풀고 `xattr -w com.apple.quarantine …` → `spctl --assess --type execute -vv BoKo.app`가 거부(서명 없음 · ad-hoc)임을 기록 · `codesign -dv` · 경고 대화 상자 그림(가이드용)을 작성자가 찍음. 대화 상자를 따라 여는 것 = 사람 | "경고가 뜬다"는 사실 · 가이드 그림 | ADR-0027 L26 · OD-31 |
| **P-7** | 패키지 무결성 | `shasum -a 256 -c SHA256SUMS` · zip/tar 목록 = ADR-0027 표 · Linux 실행 권한 · `.pck` 머리 `GDPC` · `file` 형식 | 포장 실수 | ADR-0027 L16~25 |
| **P-8** | 로그 개인정보 | P-1~P-5가 만든 `boko.log`에 `privacy_scan.gd`(사용자 이름 · 절대 경로) | 릴리스 로그 개인정보(SAFE-902) | LG-T01 · 02 |
| **P-9** | 릴리스 vs 벤치 부팅 · RSS | P-1 시간(바깥 시계) · RSS를 같은 커밋 `bench_macos`(BENCH-08)와 비교 — M4 참고 · "기준 기기 아님" | PP P8 행 | PP L764 · L184 |

---

## B. 필수 ID 수(`--phase 8`) — **지금 그대로면 R1 FAIL**

| 구분 | 수 | 근거 |
|---|---|---|
| 계획 ID 전체 | 665 | TP L241 · 추출 실측 |
| `--phase 7` required | 664 | hvvs R1과 같음 |
| **`--phase 8` required** | **665** | `check_required_tests.py` L470(phase ≤ N) |
| **`--phase 8`에서 소스에 없는 필수 ID** | **1 — SD-T24** | 스크래치 실행 `missing_in_source: ['SD-T24']` → **R1 FAIL → `CI_VERDICT FAIL`** |
| 면제 · 조건부 보류 | 0 · 0 | `tests/waivers.json` `waivers: []` · L459(면제 = `approved_by` + `expires_phase ≥ N`) |

- **SD-T24** `test_platform_rename_semantics`(TP L334): integration(**OS별**) — "그 OS에서 SD-T21 · T22 반복", 기대 "macOS는 P1, **Windows · Linux는 P8 기기(없으면 판정 불가)**". 그런데 **macOS 몫 태그도 지금 없다**(`grep -rn SD-T24 tests/` = 0 · SD-T21 · T22는 `tests/integration/save/test_file_save_storage.gd` L71 · L132).
- 길 셋(Q-PA8-1):
  1. **태그한다(권장)**: 새 headless 시험(예: `tests/integration/save/test_platform_rename_semantics.gd`)이 그 OS에서 SD-T21 · T22 순서를 되풀이하고 `OS` 이름을 표식 줄로 남긴다 → 맥 CI에서 R1 · R3 통과. **보고서 · 릴리스 노트에 "SD-T24 = macOS 몫 통과 · Windows 판정 불가(D-165 ①) · Linux 판정 불가(D-165 ②)"를 적는다**(R3 통과가 Windows 몫 통과로 읽히지 않게). Windows 실행은 에디터 · GdUnit이 있어야 한다(벤치 zip에는 없음 — 다시 물을 때 정함).
  2. 면제(`tests/waivers.json`) — 사용자 승인 필요 · 면제는 통과로 세지 않음(TP §5.5).
  3. 계획 문서에서 빼기 — 축소라 안 됨(원문 §18).
- **R 게이트는 P8 일을 거의 보지 않는다**(P7과 같은 꼴 — PHASE7_REPORT L44): 내보내기 · 포장 · 스모크 · 문서는 계획 ID가 아니다. P8 판정은 포장 기록 · 체크리스트 · 문서와 E 게이트(C절)에 기댄다. `--phase 8`의 `CI_VERDICT PASS`는 회귀 막이다.
- 선택(권장 작게): 릴리스 프리셋 옵션 정적 검사를 **PS-T07을 넓혀** 넣는다(같은 ID — 합계 불변). 지금 PS-T07은 필터 · 이름만 본다(`tests/unit/tools/test_project_settings.gd` L90~116, 이름 여섯 정확히 L116 — **하네스용 프리셋을 저장소에 더하면 PS-T07이 깨진다**).

---

## C. E 게이트 — `EVIDENCE_SPEC[8]` 없음 → 최소판 제안

- 지금: `EVIDENCE_SPEC = {7: …}`뿐(`tools/ci/check_required_tests.py` L187~232) → `--evidence --phase 8` = `NO_SPEC`(L377~383 · 실측). 자기 시험의 NO_SPEC 견본은 phase 6이라(`tests/unit/tools/test_ci_tools_p7.gd` L70) P8 명세를 더해도 깨지지 않는다.
- **D-163 ⑤ 커밋 대조**: 지금 SCN06-3RUN은 "있는지"만 본다. `docs/release/perf/`에 옛 1회차 기록(`…_P7_scn06.json` — commit `100e797`)과 게이트 기록(`…_P7_scn06_142844Z.json` — `0918939`)이 함께 있다 → 대조는 **"GATE-RUN의 커밋과 같은 기록이 하나 이상"**(gate 꼴 L368~369와 같은 "하나라도" — 일반 항목은 L371에서 "파일 하나라도 칸이 빠지면 INCOMPLETE"라, 파일마다 커밋 대조를 걸면 옛 기록 때문에 P7이 INCOMPLETE로 뒤집힌다) 이어야 P7 결과(COMPLETE)를 뒤집지 않는다. 같은 칸 검사를 P8 포장 기록에도 쓴다.
- 제안 항목(있는지 · 칸만 — 값 · 판정은 사람 몫, P7 꼴 그대로)

| id | 파일(제안 — 경로는 PB · Queen이 정함) | 칸 |
|---|---|---|
| `BUILD` | `docs/release/<ver>/build_{windows,linux,macos}.json` — `format: boko.release_build`(프리셋 · 종료 코드 · 오류 줄 수 · `file` 출력 · SHA-256 · 크기 · 커밋) | format · 세 OS 모두 · **커밋 = GATE-RUN** |
| `SUMS` | `docs/release/<ver>/BoKo-<ver>-SHA256SUMS.txt` | 64자리 줄 ≥ 3 |
| `MODULE-FULL` | 포장 때 `check_modules --all --profile full` 결과 줄 기록 | `MODULE_VALIDATOR RESULT: PASS` · 커밋 = GATE-RUN |
| `PCK-BYTES` | `pck_modules.json`(`boko.pck_module_bytes` — 대조 파일 수 · 다름 0) | format · `mismatch` = 0 칸 있음 |
| `SMOKE-MACOS` | `docs/phase-reports/evidence/P8/SMOKE-macos_<date>.md` | 실행자 · 일시 · 커밋 · 결과 |
| `MAN-P8-01-<os>` · `MAN-P8-02-<os>` | `evidence/P8/MAN-P8-0N_<os>_<date>.md`(TP §7.1 양식) | 실행자 · 일시 · 빌드 · 결과 |
| `MAN-P8-03` | `evidence/P8/MAN-P8-03_<date>.md` | 같음 |
| `RELEASE-NOTES` | `docs/release/RELEASE_NOTES_<ver>.md`(이름 PB) | 버전(semver) · "알려진 문제" 머리 · §17 12행 · 게이트 run_id |
| `INSTALL-KO` · `INSTALL-EN` | docs/release/`INSTALL_ko.md` · `INSTALL_en.md`(ADR-0027 L27) | 있음 |
| `GATE-RUN` · `PHASE-REPORT` | P7과 같은 꼴(`evidence/P8/<run_id>/` windowed · `PHASE8_REPORT.md`) | P7 그대로 |

- 행: 181 = BUILD · SUMS · MODULE-FULL · PCK-BYTES · GATE-RUN / 182 = SMOKE-MACOS · MAN-P8-01-* / 183 = MAN-P8-02-* / 184 = RELEASE-NOTES · INSTALL-* · MAN-P8-03 / PLAT-013 = BUILD · SUMS / PLAT-014 = INSTALL-* · MAN-P8-03 / PROC-040 · BRAND-018 = RELEASE-NOTES / PHASE8_REPORT.
- **주의**: D-165로 Windows · Linux MAN 기록과 MAN-P8-03은 생기지 않는다 → 그대로면 E 게이트는 언제나 `INCOMPLETE`(NOT_RUN = "미실행")다. "결정으로 판정 불가"와 "빠뜨림"을 가르려면 **판정 불가 기록**(결과 칸 "판정 불가" + 결정 ID · 일시 · 커밋 — `EV_RESULT_WORDS`에 "판정 불가"가 이미 있음 L167) 파일을 두는 꼴을 정해야 한다(Q-PA8-7). PRESENT ≠ 통과는 그대로.
- 자기 시험: 견본 `tests/fixtures/ci_selftest/ev_p8_complete` · `ev_p8_partial` + 커밋 대조 견본(SCN06 옛 커밋만 있는 경우 → INCOMPLETE) — 새 계획 ID 아님.

---

## D. PRD 요구 ↔ Phase 8(질문 2)

| 요구 | 내용 · 수용 기준 | 지금 | P8 할 일(시험 · 문서 관점) |
|---|---|---|---|
| REQ-PLAT-001 · 002 · 003(PRD L571~573) | 각 OS 내보내기 성공 + 그 OS 기기 체크리스트 통과 기록(macOS는 서명 · 공증 = Q-03 → OD-31) | 내보내기 기록 없음 | 181 (a) · 182/183 macOS (b) · Windows (c) · Linux (d) |
| REQ-PLAT-007(L577) | OpenGL 3.3 구동 기록 | P7 판정 불가 승인(D-164 ⑫) | D-165 ②: 근사도 없음 → 판정 불가 그대로 · 알려진 문제 |
| REQ-PLAT-010(L580) | OS 분기 코드 지정 위치 밖 0 | C3 검사 | (a) 그대로 |
| REQ-PLAT-011(L581) | 네트워크를 끈 기기에서 전체 흐름(P8 체크리스트 항목) | 정적 R-12만 | P-4(b) · Windows (c) |
| REQ-PLAT-012(L582) | 외부 서비스 SDK 0 | 애드온 = GdUnit4뿐(대장 L16 — 내보내기 제외) | (a) — 릴리스 PCK 파일 목록에 `addons/gdUnit4` 0 확인 |
| **REQ-PLAT-013**(L583) | 플랫폼별 배포 파일(형식 ADR) + 체크섬 기록 | ADR-0027 결정 1~3 · 포장 스크립트 없음 | (a) |
| **REQ-PLAT-014**(L584) | 보호자용 가이드(OS 경고 대처 포함) + **작성자 아닌 사람이 따라 해 본 기록** | 없음 | 쓰기 (a) · 리허설 (e) 대기 |
| REQ-PLAT-015(L585, Should) | `build/{windows,linux,macos}/` | 프리셋 경로 맞음 | (a) |
| REQ-PLAT-902(L587) | 기기 등급 표시 · 근사 결과로 "달성" 금지 | 측정 기록 규칙 | 스모크 · P-9 기록에 "M4 — 기준 기기 아님" |
| **REQ-PROC-040**(L696) | `docs/release/` 릴리스 노트: 버전 · 포함 기능 · 알려진 문제 · 원문 §17 조건 판정 · 테스트 결과 링크 | 없음 | (a) 쓰기 · 리뷰 (e) |
| REQ-BRAND-018(L194) | 릴리스 문서가 원문 §17 12조건 각각의 판정 · 증거 링크(부록 D L1931~1944 — 조건 → 게이트) | 없음 | 표 12행. 조건 1(재미 — PROC-183 · 163 어린이 판정 불가) · 7(저사양 — 172 판정 불가 · 미달) · 8(3 OS — 182 판정 불가) · 10(오프라인 — 183) 은 **판정 불가 · 미달 행을 그대로** |
| **REQ-MOD-911 · D-034**(L430 · BRIEF L60) | 릴리스 builtin 부팅만 어휘 검사 생략 → P8 게이트에서 출시 PCK 모듈 바이트의 FULL PASS 기록(PROC-181 증거) | FULL은 매 CI C5. 출시 PCK 바이트 대조 없음 | A-1 181 ⑤ ⑥ |
| REQ-PROC-181(L1048) · TP L1001 | 내보내기 로그 오류 0 · `file` · SHA-256 · 직전 FULL PASS | 로그에 `ERROR` 3줄(빈 옵션 절) | 프리셋 옵션 · 포장 스크립트 |
| REQ-SAFE-001 · 002 · 901~906(L708~715) | 개인정보 · 계정 · 광고 · 결제 · 외부 링크 · 텔레메트리 0 | 정적 검사 · UX-H10 · LG-T01/02 · 저장 스키마 시험이 CI에 있음 | 릴리스 노트에 "없음" 문장 + 근거 링크(ADR-0027 L27 ⑤ 가이드에도). MAN-SAFE-01(내용 적합성)은 (e) |
| REQ-PROC-903(L699) · 서드파티 고지 | 대장 `assets/THIRD_PARTY.md` 누락 0(PS-T08) — 글꼴 OFL 2 · Kenney CC0 4 · 음악 · GdUnit4. **엔진 Godot 행은 대장에 없다**(대장은 `addons/` · `assets/` 파일 대장 — 엔진 바이너리는 저장소 밖) | 정보 탭에 엔진 MIT 원문(`settings_screen.gd` L279) · OFL 전문. 엔진이 쓰는 서드파티 고지 없음(R-F3-3) | 패키지 `THIRD_PARTY.txt` = 대장 요약 + 엔진 MIT + `Engine.get_copyright_info()` · `get_license_info()` 전문(ADR-0027 L20) |
| 버전 번호 | 정본: 패키지 이름 `BoKo-<core_version>-<os>-<arch>`(ADR-0027 L16 — 예 `0.x.y`) · 앱 버전 = `CoreInfo.CORE_VERSION` = `application/config/version`(ARCHITECTURE L3458 · L3486 · PS-T05) · 지금 **0.3.4**(`project.godot` L14 · CHANGELOG L25). PRD는 범위 이름으로 "v1"을 쓴다(PRD L144 · L926 — v1 = Phase 0~8 · §17) | **"제품 버전"을 따로 두는 정본은 없다.** Core를 **1.0.0**으로 올리면 호환 규칙이 major 일치로 바뀌어(`docs/architecture/DATA_MODEL.md` L1364 · `core/domain/common/semver.gd` L77) **minimum 0.3.0인 네 모듈이 모두 `VERSION_CORE_MAJOR_MISMATCH`로 격리된다**(manifest 넷 · 예제 `sky_garden` 0.1.0) | Q-PA8-2. MODULE_SYSTEM §10.3(L1530~)에는 "Phase 6" · "Phase 7" 판 규칙만 있고 **"Phase 8" 줄이 없다** |

---

## E. 앞 Phase가 Phase 8로 넘긴 것(질문 3)

| 항목 | 출처 | P8 분류 | 비고 |
|---|---|---|---|
| Windows · Linux 실행 확인(182 · 183) | PHASE7_REPORT L295 · TP L1018 | (c) · (d) | D-165 ① ② |
| compat(ANGLE) 확인 | D-149 ④(BRIEF L175) · PHASE7_REPORT L247 · PP L227 | (c) | "Phase 8 Windows 실행 확인에서" |
| Q-I1-3 모듈 라이선스 `.txt` 포함 목록 | PHASE6_REPORT L220 · D-121(BRIEF L147) · D-125 ⑧(L151) | (a) | 지금 해당 모듈 없음 |
| 엔진 서드파티 고지 전문 → `THIRD_PARTY.txt` | PHASE6_REPORT L221 · NOTES_F3 L124 · PHASE7_REPORT L255 | (a) | |
| 포장 스크립트 `package_release.sh` | ADR-0027 L28 · L49 · PHASE6_REVIEW L119 | (a) | "Phase 8 몫으로 결함 기록부에 올릴 것을 제안" — 기록부 등록은 확인 못 함 |
| `run_ci.ps1`(Windows 같은 단계) | TP L691 · BRIEF L69(D-043) · `run_ci.sh` L9 | (c) | 맥에 `pwsh` 없음 — 시험 불가 |
| 릴리스 빌드 표식 줄(`--perf-marks`) | PP L167 "릴리스 빌드 표식은 미룬다(P8)" | (a) Core 변경 | Q-PA8-4 |
| 릴리스 빌드 부팅 · RSS 스모크 · 각 OS PT-04 축약 | PP L764 | macOS (b) · (c) | |
| SD-T24 · U-AR-03 · IT-SL-11 다른 OS | TP L334 · L407 · L1019 | macOS 태그 (a) · (c) · (d) | B절 |
| 171 · 173 다른 OS PT-05 축약 30분 | TP L1017 | (c) · (d) | P7에서 판정 불가로 승인(D-164 ② ⑥) — 반드시는 아님 |
| GPU 타이머(Windows · Linux) | TP L1014 · PP L842 | (c) · (d) | |
| TEST-026 Windows OS 배율 | TP L1020 · D-164 ⑫ | (c) | |
| U-MS-04 · U-AR-15 · U-MS-18 릴리스 게이트 재실측 | MODULE_SYSTEM L2046 · L2059 · ARCHITECTURE L3632 | (a) | |
| 플랫폼 어댑터 실측 보정(저장 경로 · rename · HiDPI) | ARCHITECTURE L3513 · L3623(U-AR-13) | (c) · (d) | 고칠 곳 = `core/infrastructure/platform/`뿐 |
| CI 한도 W1 6,000 · UX-A03 3,300 | D-163 ②(BRIEF L189) · PHASE7_REPORT L77 · L283 | (a) | G-2 — 같은 규칙에 걸린 것이 더 있음 |
| E 게이트 SCN06-3RUN 커밋 대조 | D-163 ⑤ | (a) | C절 |
| P7 판정 불가 · 미달 행 → 알려진 문제 | D-163 ③ · PHASE7_REPORT L295 · D-164 ②~⑥ ⑧ ⑫ | (a) | 171 · 173 Win/Linux · 172 두 행 · PT-03 저사양 · 예산 미달 5행 · PLAT-007 · TEST-026 배율 · PERF-017 프로파일러 |
| **P2~P6 이름 지정 승인 항목도 알려진 문제에**(G-RULE-3 "승인된 항목은 … 릴리스 문서의 알려진 문제에 남는다") | TP L933 · PHASE2_REPORT L140 · PHASE3 L160 · PHASE4 L39 · L42 · PHASE5 L326 · PHASE6 L282 · L289~291 | (a) 쓰기 | D-163 ③은 P7만 말한다 — **앞 Phase 몫(어린이 확인 144 ③ · 163 ② · UX-H · MAN-P4-01 · MAN-P6-01 등)도 빠지면 안 된다** |
| 사람 확인 목록(P6 §9 1~14 · P7 §8 1~6) | PHASE6_REPORT L246~263 · PHASE7_REPORT L264~273 | (e) | 통과로 세지 않음(D-164 ⑬) |
| MAN-SAFE-01(P4 · P5 · P6 몫) | TP L1106 · PHASE6_REPORT L262 | (e) | 릴리스 노트 "확인 대기"로 |
| 읽어 주기 실기기 · BUG-0101 | PHASE6_REPORT L228 · L260 · PHASE7_REPORT L271 | macOS (e) · (c) · (d) | |
| Linux 실행 연기 | D-040 · PHASE6_REPORT L233 · PHASE7_REPORT L254 | (d) | |
| v1.1 미룸(BUG-0098 · 0102 · CR-F-1 · PL1 fail 승격 등) | PHASE7_REPORT L236~245 · D-164 ⑨ | 릴리스 노트 "알려진 문제 / 다음 판" | |

---

## F. Phase 8을 묶는 사용자 결정(질문 4 — 다시 묻지 않음)

| 결정 | 내용 | P8에 주는 제약 |
|---|---|---|
| OD-31 = (1)+(a)(D-126 · OPEN_DECISIONS L71) | 서명 · 공증 없음 · 경고 대처 가이드(그림) · 파일 직접 전달 | 포장에 서명 단계 없음 · 가이드에 SmartScreen · Gatekeeper 그림 필수. **ADR-0027 개정 이력이 비어 있다**(L56~58 "없음") — 상태 줄(L3)은 "OD-31에 따라 개정"이라 적지만 OD-31 답(D-126)이 아직 ADR에 안 들어감 |
| D-165 ①(BRIEF L191) | Windows 실행 확인 · 사람 체크리스트 미룸 — 맥 일 먼저, 뒤에 다시 물음 | 182 · 183 Windows = 판정 불가(통과로 세지 않음). Windows 세션 꾸러미는 "다시 물을 때"까지 실행 없음 |
| D-165 ② · D-040(L66) | Linux 실행 계속 연기 · Docker 근사 없음 · 빌드는 만듦 · PLAT-007 근사 없음 | 182 · 183 Linux = 판정 불가(사용자 지정 연기). 홈 서버 컨테이너로 Linux ELF를 돌리지 않는다 |
| D-165 ③ | 설치 가이드 리허설 = 못 함 · 대기 | 184 ③ = 사람 대기 → 이름 지정 승인으로만 |
| D-052(L78) | 자동 대리 점검 먼저 · 사람 몫은 목록 | A-4 P-1~P-9는 "작성자 측 대리"로 적고 사람 몫을 따로 남김 |
| ADR-0023 · G-RULE-3 · 6 · 7 | 판정 불가 ≠ 통과 · 기준 단위 이름 지정 승인 · "조건부 통과" 같은 표현 금지 | 보고서 · 릴리스 노트 판정 칸에 "macOS에서는 통과" 꼴 금지(ADR-0023 L19) |
| D-164 ⑬(L190) | 사람 확인 목록을 나중에 · 통과로 세지 않음 | 릴리스 노트에 "확인 대기"로 |

---

## G. CI — `--phase 8`에서 무엇이 바뀌나(질문 6)

### G-1. 코드가 `--phase 8`로 하는 일(dry reasoning — 실행 안 함)

| 곳 | `--phase 8`일 때 | 근거 |
|---|---|---|
| `tools/ci/ci_pipeline.py` | `BOKO_CI_PHASE=8`(L111) · CU(`phase ≥ 5` L43 · L152) · PR은 `--rehearsal`일 때만(L173) · W1은 `--windowed`일 때만(L179) · C8 `--phase 8`(L188) · G1 경고(C0). **phase ≥ 8 분기 없음 · 내보내기 단계 없음** | 코드 읽기 |
| `tools/ci/judge_ci.py` | `DUE_PHASE` 최댓값 5(L39~40) → CU1 · PR1 필수(L436 — `--rehearsal` 없으면 PR1 fail) · G1. **P8 검사 없음** | 코드 읽기 |
| `tools/ci/check_required_tests.py` | required 665 · **SD-T24 missing → R1 FAIL** | B절 실측 |
| `tools/development/run_windowed_gate.sh` | `--phase 8` → `--rehearsal`(L70) · `--windowed --w2` · 모니터 조건(기본 2560×1440 — P7은 `--monitor 1920x1080`, D-158) | 코드 읽기 |
| `--evidence --phase 8` | `NO_SPEC`(종료 1) | 실측 |

**결론**: `run_ci.sh --phase 8`은 지금 `--phase 7`과 같은 일을 하고 **SD-T24 하나 때문에 FAIL**한다. P8 기준(내보내기 · 포장 · 스모크 · 문서)은 하나도 보지 않는다. 병합 CI(headless)의 예상 FAIL(P7 끝 hnq4 — PR1 not_run · R3 창 ID · R5 BUG-0064 창, D-163)에 `--phase 8`이면 R1(SD-T24)이 더해진다.

### G-2. 시간 한도 — D-163 ②에 더해 "실측 × 5"에 걸린 것(hvvs 값)

| 한도 | 곳 | 지금 | hvvs 실측 | × 5 | 상태 |
|---|---|---|---|---|---|
| W1 단계 | `ci_pipeline.py` L42 | 3,500 | 1,164.1 | 5,820.5 | **넘음 → 6,000(D-163 ②)** |
| UX-A03 시험 | `tests/ui/test_puzzle_layout_windowed.gd` L277(`timeout := 3000000`) | 3,000 | 644.6 | 3,223 | **넘음 → 3,300(D-163 ②)** |
| C6 단계 · `run_tests.sh` 기본 | `ci_pipeline.py` L41 · `tools/ci/run_tests.sh` L13 | 15,000 | 2,999.2 | 14,996 | **여유 4 s**(PHASE7_REPORT L77 ③) — P8 시험(SD-T24 등)이 더해지면 넘음(추정) |
| **PR 안쪽 시험** | `tools/ci/plug_rehearsal.py` L33(`"tests": 15000`) | 15,000 | **3,030.4**(로컬 `PR_plug_rehearsal.log` R4_tests) | **15,152** | **넘음 — D-163에 없음** |
| PR 단계 | `ci_pipeline.py` L42 | 16,100 | 3,041.4 | 15,207 | 안(안쪽 한도 합 규칙 — 안쪽을 올리면 같이) |
| **SCN-07** `test_w2_w4_full_autoplay` | `tests/scenario/test_w2_w4_playthrough.gd` L41(`1800000`) | 1,800 | **556.4**(C6 556.3 · PR 556.4) | **2,782** | **넘음 — D-163에 없음** |
| **IT-SL-08** `test_kill_mid_session_recovers` | `tests/integration/save/test_kill_mid_session.gd` L26(`540000`) | 540 | **139.8** | **699** | **넘음 — D-163에 없음** |
| SCN-06 · UX-A08 · LK-T11 · W1 대본 · BUG-0064 80칸 · W2 | 각 시험 L73 · L613 · L42 · L38 · L216 / `ci_pipeline.py` | 2,200 · 1,600 · 600 · 1,500 · 1,800 · 1,500 | 410.4 · 301.5 · 86.4 · 174.3 · 128.1 · 199.9 | 2,052 · 1,508 · 432 · 872 · 641 · 1,000 | 안 |

- 모두 통과했고 50 % 경고선(TP L720) 아래다 — **실패가 아니라 "다음 변경 때 다시 정함" 몫**이다. D-163 ②의 "첫 CI 변경" 커밋에 함께 넣을지 = Q-PA8-6.
- 한도를 바꾸면 TP §4.1 표(L707 C6 · L712 W1 · L716 PR)와 도구를 **같은 커밋**에서(TP L721 규칙).

### G-3. 새 단계가 필요한가

| 후보 | 권장 | 까닭 |
|---|---|---|
| **포장(내보내기 → 형식 → 체크섬 → PCK 대조)을 CI 단계로** | **CI 밖 스크립트**(ADR-0027 L28 `package_release.sh`) + 마지막 줄 `RELEASE_PACKAGE RESULT: PASS|FAIL …` + 기록 JSON(C절 `BUILD`) + **E 게이트가 GATE-RUN과 커밋 대조** | 게이트 창 실행이 이미 약 2시간(hvvs 7,445 s). 템플릿 설치 · `.dmg` 만들기 · 서명 상태는 CI 판정 V 규칙 밖. P7 측정(PT-05 · SCN-06 3회)도 CI 밖 + 증거 대조였다(PHASE7_SURVEY_TESTS E-2). 선택안 = `run_ci.sh --release`(요청 때만 단계 RL + `judge_ci.py` RL1 — PR1 꼴)(Q-PA8-5) |
| 릴리스 스모크(P-1~P-4) | CI 밖 · 포장 뒤 · 화면 풀린 맥에서(창) | 창 실행 · 다른 Godot 0 조건 — `run_windowed_gate.sh` 사전 검사와 같은 꼴 |
| `run_ci.ps1` | Windows 세션을 다시 물을 때 | `pwsh` 없음 — 만들어도 시험 못 함 |
| E 게이트 `EVIDENCE_SPEC[8]` + 커밋 대조 | **필요** | C절 |
| 시간 한도 | **필요**(D-163 ②) + G-2 추가분 | |

### G-4. 도구 변경 목록(시험 · CI 관점)

| 무엇 | 필수? | 파일 |
|---|---|---|
| W1 6,000 · UX-A03 3,300(+ G-2 추가분) | 필수(D-163) | `tools/ci/ci_pipeline.py` · `tests/ui/test_puzzle_layout_windowed.gd` · (+ `plug_rehearsal.py` · `run_tests.sh` · SCN-07 · IT-SL-08 시험) · TP §4.1 |
| SD-T24 태그 시험 | 필수(R1) | 새 `tests/integration/save/test_platform_rename_semantics.gd`(추정 이름 = 계획 함수 이름) |
| `EVIDENCE_SPEC[8]` + 커밋 대조(SCN06 포함) | 필수(D-163 ⑤ · E 게이트) | `tools/ci/check_required_tests.py` · 새 견본 `tests/fixtures/ci_selftest/ev_p8_*` · 새 `tests/unit/tools/test_ci_tools_p8.gd` |
| 내보내기 로그 검사를 허용 목록 없이 | 필수(181 ②) | 릴리스 프리셋 옵션을 채운 뒤 `BENIGN_RE`(`build_windows_bench.sh` L115) 무해 처리가 필요 없어짐 — 포장 스크립트는 처음부터 허용 목록 0 |
| 포장 · PCK 대조 · 스모크 하네스 | 필수(181 · 182 macOS) | PB 몫(새 파일) |
| PS-T07 넓히기(릴리스 옵션) | 권장 | `tests/unit/tools/test_project_settings.gd` |

---

## H. 위험

1. **R1이 SD-T24로 막힌다**(B절) — 게이트 직전에 알면 창 게이트 2시간을 한 번 더 돈다. 단계 1에 태그.
2. **"로그 오류 0"이 지금 글자 그대로 불통과**(A-1 181 ②) — 빈 옵션 절 `ERROR` 3줄. 무해 목록으로 넘기면 "오류 0"을 바꿔 읽는 것이 된다.
3. **macOS `.app`/`.dmg` 정식 내보내기 선례가 없다** — 이 저장소의 macOS 실행은 모두 "공식 릴리스 바이너리 + `--export-pack`"(`build_windows_bench.sh` L280~ "앱 번들 · 서명 · 공증 없음 … 배포용 아님, P8"). 번들 식별자 · ad-hoc 서명 · 유니버설 · `.dmg` 만들기가 처음이다(추정 위험: 빈 `bundle_identifier`면 내보내기 거부 — 미확인).
4. **버전 번호** — "1.0.0 출시"를 택하면 네 모듈이 격리된다(D절). 늦게 정하면 포장 · 노트 · 가이드 · 파일 이름을 다시 만든다.
5. **릴리스 노트 알려진 문제 누락** — D-163 ③은 P7 행만 적었다. P2~P6 이름 지정 승인 항목(어린이 확인 · UX-H · MAN-P4/P6 · W2 기준 그림 · MAN-SAFE-01 등)도 G-RULE-3상 들어가야 한다.
6. **E 게이트가 늘 INCOMPLETE** — Windows · Linux · 리허설 기록이 D-165로 생기지 않는다(C절). "판정 불가 기록" 꼴을 정하지 않으면 E 게이트가 판별력을 잃는다.
7. **대리 점검이 통과로 읽힐 위험** — macOS 스모크 · 오프라인 · 핵심 흐름 대리가 PASS여도 182 · 183 행은 판정 불가다(Windows · Linux). 보고서 문구를 기준 단위로.
8. **P-5(릴리스 빌드에서 대본 돌리기) 실현 가능성 미확인** — 하네스 PCK · 노드형 진입점이 필요(추정). 막히면 원본 트리 대본으로 물러서고 근거가 약해짐을 적는다.
9. **C6 여유 4 s**(G-2) — P8 시험이 하나만 늘어도 "× 5"를 넘는다. 단계 6 무렵 게이트 직전 한도 개정은 피한다.
10. **Windows 세션 준비물을 맥에서 시험할 수 없다**(`pwsh` 없음) — 다시 물을 때 세션 안에서 고치는 비용(P7 RD-LOW 1차 2-1 경로 길이 사건 — D-145)이 생긴다. PL1 경고(최대 255자 > 230 — PHASE7_REPORT L71)도 그 세션의 clone에 걸린다.

---

## Queen에게 묻는 것

| # | 질문 | 권장안 |
|---|---|---|
| **Q-PA8-1** | SD-T24를 어떻게(`--phase 8` R1)? | **태그한다** — host OS에서 SD-T21 · T22를 되풀이하는 headless 시험(OS 표식 줄). 보고서 · 노트에 "macOS 몫 통과 · Windows · Linux 판정 불가(D-165)". 면제는 쓰지 않는다 |
| **Q-PA8-2** | 릴리스 버전 = ? (Core 0.3.x / 1.0.0 / 따로 제품 버전) | **Core 버전 그대로**(ADR-0027 L16 · PS-T05 정본 그대로 — 0.3.4, P8에 Core 변경이 있으면 그 판). 노트 머리에 "PRD v1 범위 = Core 0.3.x 빌드"를 적는다. 1.0.0은 모듈 넷 격리 → 하려면 별도 계약(G-1′ 넷 + 예제)과 사용자 확인. **이름 붙이기라 사용자에게 한 줄 확인 권장** |
| **Q-PA8-3** | macOS MAN-P8-01 · 02를 작성자 측 대본 실행(MAN-P2-01 "작성자 가능" 선례)으로 채워 macOS 몫 "통과"로 칠 수 있나, 아니면 D-165 ①의 "사람 체크리스트 미룸"이 macOS도 덮나? | TP L1103 · 1104에 "작성자 아닌 사람" 조건은 없다 → **객관 몫은 작성자 실행 + 그림으로 기록, 경고 대화 상자를 사람이 여는 단계만 "사람 확인 대기"**. 다만 D-165 문구가 "MAN-P8-01 · 02 사람 체크리스트"를 Windows 괄호 안에 둬 해석이 갈린다 — 사용자 확인 권장 |
| **Q-PA8-4** | 스모크 표식: 제품 `--perf-marks` 릴리스 표식(PP L167 — Core 변경 → 판 올림) vs `override.cfg` 하네스만(제품 불변) | **하네스만**(check_export_uids.sh 선례 — 출시 바이트 그대로). 제품 표식은 PP 계약 몫으로 따로 정함(넣으면 Core PATCH/MINOR 판단 + 패키지 버전 영향) |
| **Q-PA8-5** | 포장을 CI 단계로? | **CI 밖 `package_release.sh` + E 게이트 커밋 대조**(G-3). 순서: 게이트 커밋 확정 → 창 게이트 → 같은 커밋 포장 · 스모크 → E 게이트 |
| **Q-PA8-6** | 첫 CI 변경에 G-2 추가분(PR 안쪽 15,000 · SCN-07 1,800 · IT-SL-08 540 · C6 여유)을 함께? | **함께**(같은 커밋 · TP §4.1 동시) — 값 = 최대 실측 × 5 올림(예: PR 안쪽 · C6 16,000 → PR 단계 안쪽 합 + 여유) |
| **Q-PA8-7** | E 게이트 P8 최소판: 항목 · 행(C절) · "판정 불가 기록" 꼴 | **C절대로 + 판정 불가 기록 파일**(결과 "판정 불가" · 결정 ID · 커밋)을 PRESENT로 센다(통과 아님 — P7 원칙 그대로) |
| Q-PA8-8 | macOS 패키지 = `.dmg`(ADR-0027 L22) vs `.zip`(프리셋 L56) · `file` 판정 문구 | PB와 맞춤. `.dmg`면 `hdiutil verify` + 안 바이너리 Mach-O universal로 판정 |
| Q-PA8-9 | Windows 세션 꾸러미(릴리스 zip · 스모크 `.ps1` · 체크리스트 지시서)를 지금 만드나? | **뼈대만 지금**(지시서 · 기록 양식 — 시험 없는 `.ps1`은 최소), 실행 · 다듬기는 사용자에게 다시 물을 때(D-165 ①) |
| Q-PA8-10 | 184 ① "리뷰"를 누가? | 작성자 아닌 검토 = 반박 검토(R-α 꼴) 기록으로 대신할지 — 사람 리뷰로만 칠지. 권장: 반박 검토로 문서 완전성 · 링크 · 판정 칸을 기계 대조하고, "리뷰 = 사람"이면 (e)로 남김 |
| Q-PA8-11 | P8 계획 ID를 더하나? | **더하지 않음**(PS-T07을 같은 ID로 넓히는 것만). P8 판정은 포장 기록 · E 게이트로 |

## 권장 작업 단위

| 작업자(가칭) | 하는 일 | 파일 담당(혼자) | 병렬 |
|---|---|---|---|
| **P8-S**(정본 계약 — 단계 0) | TP §5.6 P8 최소판 계약 · §6.2 P8 행 보충(SD-T24 macOS 몫 문구 · 대리 P-1~P-9 · 판정 불가 기록 꼴) · §4.1 한도 표 · §7.2 MAN-P8 기록 이름 · ADR-0027 개정(OD-31 답 · dmg/zip · 패키지 버전 이름) · MODULE_SYSTEM §10.3 "Phase 8" 판 줄 · PP P8 행(릴리스 표식 결정) | `docs/quality/TEST_PLAN.md` · `docs/adr/ADR-0027-…md` · `docs/module-system/MODULE_SYSTEM.md` · `docs/quality/PERFORMANCE_PLAN.md` | **먼저 · 혼자**(다른 단위의 계약) |
| **P8-T**(CI · E 게이트) | W1 6,000 · UX-A03 3,300(+ Q-PA8-6) · `EVIDENCE_SPEC[8]` · 커밋 대조 · 견본 · 자기 시험 | `tools/ci/ci_pipeline.py` · `tools/ci/check_required_tests.py` · `tools/ci/plug_rehearsal.py` · `tools/ci/run_tests.sh` · `tests/ui/test_puzzle_layout_windowed.gd` · (`tests/scenario/test_w2_w4_playthrough.gd` · `tests/integration/save/test_kill_mid_session.gd`) · 새 `tests/unit/tools/test_ci_tools_p8.gd` · 새 `tests/fixtures/ci_selftest/ev_p8_*` | P8-S 뒤 · P8-B · P8-D와 병렬(파일 겹침 없음) |
| **P8-SD**(SD-T24) | host OS rename 의미 시험 + 표식 줄 | 새 `tests/integration/save/test_platform_rename_semantics.gd` | 병렬(새 파일 하나 — P8-T에 합쳐도 됨) |
| **P8-B**(빌드 · 포장 — PB가 정함) | 릴리스 프리셋 옵션 · Q-I1-3 포함 목록 · Linux/macOS 템플릿 설치 · `package_release.sh` · `THIRD_PARTY.txt` 만들기 · PCK 모듈 바이트 대조 · PS-T07 넓히기 | `export_presets.cfg` · 새 `tools/ci/package_release.sh` · (템플릿 설치 단계 — `tools/development/build_windows_bench.sh`를 넓힐지 새 스크립트일지 PB) · `tests/unit/tools/test_project_settings.gd` | P8-S 뒤 · 병렬 |
| **P8-R**(릴리스 스모크 · 대리 점검) | P-1~P-9 하네스 · 기록 양식 · 실제 실행(화면 풀린 맥) | 새 `tools/development/release_smoke/**` · `docs/phase-reports/evidence/P8/` 기록 | P8-B의 패키지가 있어야 실행(개발은 병렬) |
| **P8-D**(릴리스 문서) | 릴리스 노트(버전 · 기능 · 알려진 문제 = P2~P7 승인 + D-163 ③ + v1.1 미룸 · §17 12행 · 시험 결과 링크) · INSTALL ko/en(ADR-0027 7항목 · macOS 경고 그림) · 패키지 README ko/en | 새 `docs/release/RELEASE_NOTES_<ver>.md` · docs/release/`INSTALL_ko.md` · `INSTALL_en.md` · 패키지 안내 글 원본(위치 PB) | 초안 병렬 · 값은 게이트 뒤 채움 |
| (선택) **P8-C**(Core — Q-PA8-4가 "제품 표식"이면) | `--perf-marks` 릴리스 표식 · 판 올림 · CHANGELOG | `presentation/app/**`(해당 파일) · `core/domain/common/core_info.gd` · `project.godot` · `CHANGELOG.md` | **혼자 · 포장 최종 전**(버전이 패키지 이름에 들어감) |
| (나중) **P8-W**(Windows 세션 꾸러미) | 지시서 · 스모크 `.ps1` · MAN-P8-01 · 02 기록 양식 | 새 docs/release/`P8_WINDOWS_SESSION_GUIDE.md`(가칭) · 새 `.ps1` | D-165 ① 다시 물은 뒤 |

- 차례(권장): P8-S → {P8-T · P8-SD · P8-B · P8-D 초안} 병렬 → (P8-C 있으면 여기) → P8-R 실행 → 게이트 커밋 → 창 게이트(`--phase 8`) → 같은 커밋 포장 · 스모크 → E 게이트 → 보고서 · 릴리스 노트 값 채움.

---

## 부록 — 이번 조사에서 돌린 명령(모두 읽기 전용 · 스크래치 출력)

- `python3 -I tools/ci/extract_planned_tests.py --repo . --out <scratch>/planned.json`
- `python3 -I tools/ci/check_required_tests.py <scratch>/run_p{7,8} --phase {7,8} --repo .`(스크래치 폴더에 `planned_tests.json` 사본만)
- `python3 -I tools/ci/check_required_tests.py --evidence --phase {8,7} --repo . --out <scratch>/ev{8,7}.json`
- 스크래치 파이썬: `planned.json` Phase별 수 · P7/P8 ID / hvvs `run.json` 단계 시간 / 로컬 `build/ci/<hvvs>/` 결과 XML 셋의 느린 testcase
- `grep`(정본 · 도구 · 시험 줄 위치) · `grep -c ERROR build/windows_bench/export.log build/macos_bench_local/export.log` · `tail logs/PR_plug_rehearsal.log`(로컬)
- `ls build/godot_templates/…` · `verify.json` 읽기 · `command -v sandbox-exec file shasum hdiutil spctl codesign xattr lsof tar pwsh` · `sw_vers`
- `git log --oneline -1` · `git status --porcelain`(시작 · 끝 모두 깨끗 — 이 파일 하나만 새로)
