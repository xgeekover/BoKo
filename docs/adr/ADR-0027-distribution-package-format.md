# ADR-0027: 배포 패키지 형식 · 체크섬 · 설치 가이드 구성 (Phase 8)

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인) — 서명·배포 방법은 사용자 결정 OD-31에 따라 개정 · **개정 2026-12-19(OD-31 답 D-126) · 2026-12-22(Phase 8 착수 — 사용자 D-165 · D-167, Queen D-166)** — 아래 개정 이력
- **날짜**: 2026-11-29
- **작성**: A2 아키텍트(수정 라운드 1, 수정자 F6 — Queen QD-4·QD-5, R2-011 "PLAT-013·014 부분 반영")
- **근거 자료**: `TECH_SPIKE_REPORT.md` §6.2(macOS 내보내기·`import_etc2_astc`)·§10(Linux·Windows 내보내기 실측)·§12(서명·공증 미실행), `ARCHITECTURE.md` §10.2(내보내기 프리셋), `OPEN_DECISIONS.md` OD-31, BRIEF D-023·D-028

## 맥락

- 원문 §13 Phase 8: 「Windows 빌드」 「Linux 빌드」 「macOS 빌드」 「배포 패키지 생성」 「설치 및 실행 가이드」. PRD REQ-PLAT-013 수용 기준이 "플랫폼별 배포 파일(**형식은 ADR**)이 생성되고 체크섬이 기록된다"이고, REQ-PLAT-014는 보호자가 따라 할 수 있는 플랫폼별 가이드(OS 보안 경고 대처 포함)를 요구한다. v0.3까지 형식을 정한 ADR이 없었다(R2-011 부분 반영).
- 실측(A1, macOS에서 내보내기): Linux x86_64 = 실행 파일 73.5 MB + `.pck`, Windows x86_64 = `.exe` 109 MB + `.pck`(`embed_pck=false`, `modify_resources=false`), macOS = 유니버설 `.app`(디버그 템플릿 178 MB, `import_etc2_astc=true` 필수). Windows·Linux **실행** 검증과 macOS 서명·공증은 미실행(D-028, OD-31).
- 보호자는 기술자가 아니다. 네트워크 기능·자동 업데이트·설치 프로그램 서비스는 쓰지 않는다(D-023, 원문 §16-11).

## 결정

1. **파일 형식**(플랫폼마다 1개, 이름 `BoKo-<core_version>-<os>-<arch>.<ext>`):

| 플랫폼 | 패키지 | 안의 것 | 이유 |
|---|---|---|---|
| Windows | `BoKo-0.x.y-windows-x86_64.zip` | 폴더 `BoKo/` = `BoKo.exe` + `BoKo.pck` + `README_ko.txt`·`README_en.txt` + `THIRD_PARTY.txt` | 압축 풀고 실행 — 설치 프로그램·관리자 권한 불필요 |
| Linux | `BoKo-0.x.y-linux-x86_64.tar.gz` | 같은 구성(`BoKo.x86_64` + `.pck`), 실행 권한 유지 | zip은 실행 권한이 빠지기 쉽다. AppImage·Flatpak은 도구 추가가 필요 — v1 밖 |
| macOS | `BoKo-0.x.y-macos-universal.dmg` (만들 수 없으면 같은 `.app`을 `.zip`) | `BoKo.app`(유니버설) + 안내 문서 | Godot macOS 내보내기가 macOS에서 `.dmg`를 만든다. arm64·x86_64 한 파일 |

   - **개정(2026-12-22 — 사용자 D-167 U-P8-1 · Queen D-166 결정 6 · 9)**: `<core_version>` = **Core 판 그대로**(지금 0.3.4 → `BoKo-0.3.4-windows-x86_64.zip` · `BoKo-0.3.4-linux-x86_64.tar.gz` · `BoKo-0.3.4-macos-universal.dmg`). P8에 Core 고침이 생기면 모아서 0.3.5 한 번이고 패키지 이름도 따라간다. 1.0.0은 하지 않는다(Core 1.x는 모듈 MAJOR 일치를 요구해 네 모듈이 격리됨 — MODULE_SYSTEM 10.3절 Phase 8 줄). macOS는 **`.dmg`(universal · ad-hoc 서명)로 정함** — `.zip` 대안은 쓰지 않는다. `.dmg`는 `file`이 압축 자료로만 보여 형식 판정 = `hdiutil verify` + 안 실행 파일 Mach-O universal(TEST_PLAN 6.2절 REQ-PROC-181). 세 패키지 모두 `THIRD_PARTY.txt` 옆에 `licenses/` 폴더(아래 결정 8).

2. **`.pck` 분리 유지**(`embed_pck=false` — 실측한 설정). 한 파일 실행이 필요하다는 피드백이 있으면 Phase 8에 `embed_pck=true`를 실측하고 이 ADR을 개정한다.
   - **개정(2026-12-22 — Queen D-166 결정 7)**: Windows는 exe + pck 분리 그대로. 압축 파일 안에서 바로 실행하면 pck를 못 찾으므로 설치 가이드에 **"모두 압축 풀기" 그림**을 넣는다. Windows 실행 확인 차례(D-165 ① — 맥 일 뒤 다시 묻는다)에 다시 본다.
3. **체크섬**: 패키지마다 SHA-256을 `BoKo-0.x.y-SHA256SUMS.txt`에 기록하고 릴리스 노트(`docs/release/`)에 함께 적는다(REQ-PLAT-013).
   - **개정(2026-12-22 — Queen D-166 결정 8)**: 커밋하는 산출물 = SHA256SUMS · manifest(`release_manifest.json` — 커밋 · 판 · 패키지별 프리셋 · 내보내기 종료 코드 · 로그 오류 수 · `file` 결과 · 이름 · 크기 · SHA-256 · 모듈 FULL 결과 · PCK 대조 요약 · 다시 묶기 같은 해시) · 릴리스 노트 · 설치 가이드만, 자리 = `docs/release/` 아래 판 폴더(`<core_version>/` — 이름 꼴 정본 TEST_PLAN 5.6절). **패키지 자체는 커밋하지 않는다**(`build/release/` — git 무시). 공개 저장소의 릴리스 업로드(GitHub Release 등)는 하지 않는다(OD-31 파일 직접 전달 — 바꾸려면 사용자 결정).
4. **서명·공증**: OD-31 기본안 = **하지 않음** + 가이드에 OS 경고 대처를 그림으로(Windows SmartScreen "추가 정보 → 실행", macOS "확인되지 않은 개발자 → 열기"). 사용자가 (2)·(3)을 고르면 서명 단계를 내보내기 뒤에 더하고 이 ADR을 개정한다.
   - **개정(2026-12-19 — 사용자 OD-31 답 D-126 = 기본안 (1) + (a))**: 서명 · 공증 **하지 않음** · 가이드에 경고 대처 그림 · **파일 직접 전달**(외부 배포 서비스 없음). 서명 단계는 더하지 않는다. macOS 앱은 내보내기가 붙이는 **ad-hoc 서명**만 있다(공증 아님 — 내려받은 파일에 격리 속성이 붙으면 첫 실행 경고가 뜬다. 가이드 그림은 격리 속성을 붙여 이 화면을 재현해 찍는다 — D-166 결정 6).
   - **개정(2026-12-22 — D-169)**: 지금 macOS에서 서명 안 된 앱을 여는 길은 처음 결정의 "확인되지 않은 개발자 → 열기"가 아니라 **시스템 설정 → 개인정보 보호 및 보안 → "그래도 열기"**다(이 맥 macOS 27.2의 시스템 글자표로 확인 — 창이 뜨는 차례는 단계 3에서 그림으로 확인). 옛 macOS의 오른쪽 클릭 → 열기는 가이드에 〔확인 못 함〕으로 남긴다.
5. **설치·실행 가이드**(Phase 8에 `docs/release/` 아래 INSTALL_ko.md·INSTALL_en.md로 만든다, 보호자 대상 해요체): ① 내려받은 파일 확인(체크섬 — 선택) ② 압축 풀기·옮기기 ③ 첫 실행과 OS 경고 대처(그림) ④ 저장 위치(OS별 — ADR-0025 결정 4)와 지우는 법 ⑤ 네트워크·계정·광고·결제가 없음 ⑥ 문제가 생길 때(로그 위치 — 개인정보 없음) ⑦ 지우기(삭제 = 폴더·앱 삭제, 저장은 별도). **작성자가 아닌 사람이 따라 해 본 기록**을 남긴다(REQ-PLAT-014). **보내는 꼴 = PDF**(2026-12-22 — Queen D-179, 검토 R-β): 정본은 마크다운이지만 보호자의 컴퓨터에서는 그림과 표가 깨져 보이므로 `tools/release/make_guides.py`가 그림을 품은 `BoKo-<판>-INSTALL_{ko,en}.pdf`를 만들어 패키지와 함께 보낸다(만드는 사람용 절 · 빈 그림 자리는 뺌).
   - **개정(2026-12-22 — 사용자 D-165 ③ · Queen D-166 결정 13)**: 작성자 아닌 사람의 따라 하기(TEST_PLAN MAN-P8-03)는 **대기** — 판정 불가 기록으로 남기고 진행은 이름 지정 승인(ADR-0023). 문서 리뷰는 반박 검토(보호자가 따라 할 수 있는지)로 대조하되 리허설을 대신하지 않는다. Windows 절은 "미확인"(D-165 ①) · Linux 절은 "연기"(D-040 · D-165 ②)로 표시한다.
6. **만드는 방법**: `tools/ci/package_release.sh`(.ps1)가 릴리스 프리셋 3종 내보내기 → 패키지 → 체크섬 → 크기 기록. 벤치 프리셋(`bench_*`)은 배포하지 않는다. Phase 8 릴리스 게이트의 FULL 모듈 검증 PASS(D-034) 뒤에만 돈다.
   - **개정(2026-12-22 — Queen D-166 결정 3 · 8)**: 포장 도구는 **`tools/ci/package_release.sh` 하나, 맥에서만** 돈다 — `.ps1` 포장 도구는 만들지 않는다(Windows 스모크 `.ps1` 초안은 다른 일 — D-166 결정 12). CI 단계가 아니다. 차례 = 게이트 커밋 확정 → 창 게이트 `--phase 8` → **같은 커밋**에서 모듈 FULL 검증 → 세 OS 내보내기 → 로그 · 형식 확인 → PCK 대조(출시 PCK 모듈 바이트 = 그 커밋 — D-034 · REQ-MOD-911) → 고지 글 → 묶기 → SHA256SUMS · manifest. **결정적 묶기**: 고정 시각 · 정렬된 파일 순서 · 정해진 권한으로 묶어, 같은 커밋에서 다시 묶으면 같은 해시(판정 TEST_PLAN 6.2절 REQ-PROC-181).
   - **개정(2026-12-22 — D-175, P8-P 실측)**: 같은 해시가 되는 것은 **같은 내보내기 결과를 다시 묶은 zip · tar.gz**뿐이다. `.dmg`는 안의 파일 목록 · 권한 · 바이트가 같은지로 본다(`hdiutil`이 볼륨 ID · 시각을 새로 씀). 저장소를 새로 받아 다시 만들면 PCK가 달라지므로(장면 37개의 노드 ID) 배포하는 세 파일은 게이트 때 만든 것을 그대로 보관하고, 포장 도구는 끝난 묶음을 `--replace` 없이 지우지 않는다. `.dmg`는 엔진이 아니라 포장 도구가 `BoKo.app`에서 만든다 — 볼륨 이름 `BoKo`, 안에 응용 프로그램 폴더 바로 가기를 둬 보호자가 끌어다 놓게 한다. Windows 패키지의 안내 글은 줄 끝 CRLF · UTF-8 BOM(옛 메모장)
7. **앱 ID · 저작권 줄**(개정 2026-12-22 추가 — 사용자 D-167 U-P8-2 · U-P8-3): macOS 앱 ID(bundle identifier) = **`app.boko.codingadventure`**(한 번 정하면 바꾸지 않는다 — 개인 이름 없는 중립 이름). 저작권 줄 = **`© 2026 BoKo` · 모든 권리 보유**(All rights reserved — 코드가 공개 저장소에 있어도 다시 쓰기 허락은 따로). 같은 글이 Windows 판 정보 `LegalCopyright` · macOS `NSHumanReadableCopyright` · README · 패키지 안내 글에 들어간다(값은 내보내기 프리셋 — Core 변경 0).
8. **고지 글**(개정 2026-12-22 추가 — Queen D-166 결정 9): 패키지마다 `THIRD_PARTY.txt` + `licenses/` — 엔진 저작권 · 라이선스 정보 함수로 만든 엔진 · 엔진 서드파티 고지 + 글꼴 OFL + CC0 소리 목록(`assets/THIRD_PARTY.md`). 포장 도구가 같은 커밋에서 만든다. 게임 안 고지 화면 확장은 v1.1(Core 변경이라).
9. **앱 아이콘**(개정 2026-12-22 추가 — Queen D-166 결정 10): 아이콘은 **내보내기 프리셋에만**(Windows `.ico` · macOS `.icns` — 원본은 내보내기 제외 폴더, Core 변경 0). 부팅 그림은 엔진 기본 그대로(바꾸면 Core PATCH — macOS 확인 때 다시 본다). Linux 창 아이콘은 엔진 기본(연기라 영향 작음).
   - **개정(2026-12-22 — D-170 · D-176)**: Core를 0.3.5로 올리게 되어 "Core 변경 0"이라는 까닭이 없어졌다 → 창 아이콘(`application/config/icon`)과 엔진 부팅 그림도 보코로 바꿨다(`assets/ui/brand/` — 같은 도구가 만듦). 프리셋의 `.ico` · `.icns`는 그대로. 결정 1의 판 = 0.3.5(패키지 `BoKo-0.3.5-…`).

## 근거

- 압축 파일 + 실행 파일은 설치 프로그램 없이 보호자가 따라 하기 쉽고, 외부 서비스·도구가 필요 없다(원문 §16-11).
- 형식이 정해져야 Phase 8 게이트(REQ-PROC-181·182)가 "무엇을 검사하는가"를 미리 안다.
- `.pck` 분리는 이미 실측한 설정이라 위험이 가장 작다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| Windows 설치 프로그램(MSI·Inno Setup) | 도구·관리자 권한·서명 문제가 늘고 이점이 작다 |
| Linux AppImage·Flatpak | 추가 도구·검증 필요. v1은 tar.gz, 요청이 있으면 별도 ADR |
| 게임 스토어 배포 | 계정·외부 서비스(OD-31 (c)) — 별도 검토 |
| 자동 업데이트 | 네트워크 기능 금지(D-023) |

## 결과

- 장점: 플랫폼별 한 파일, 체크섬, 보호자용 가이드 목차 확정, 외부 의존 없음.
- 단점: 서명이 없으면 첫 실행에 OS 경고가 뜬다(가이드로 대처). Windows·Linux 실행 확인은 기기 결정 전까지 판정 불가(D-028, ADR-0023).
- 후속 작업: Phase 8 — `package_release` 스크립트, 가이드 2종, 체크섬, 세 OS 실행 검증. OD-31 답에 따라 서명 단계.
- 개정 뒤(2026-12-22): 서명 단계 없음(D-126). Windows 실행 확인은 미룸(D-165 ①) · Linux는 연기(D-165 ②) — 두 OS의 실행 · 핵심 기능 몫은 판정 불가로 릴리스 노트 알려진 문제에 남는다. 맥은 자동 스모크 · 대리 점검(사람 몫 대기 — D-167 U-P8-4).

## 관련 REQ·문서

- REQ-PLAT-001·002·003·013·014, REQ-BRAND-018(릴리스 문서), REQ-SAFE-901
- ARCHITECTURE §10.2·§13(Phase 8), ADR-0001, ADR-0023, ADR-0025, TECH_SPIKE_REPORT §6.2·§10·§12, OPEN_DECISIONS OD-31
- (개정 2026-12-22) TEST_PLAN §5.6(E 게이트 P8 · 기록 자리) · §6.2 REQ-PROC-181~184 · §7.1(판정 불가 기록), MODULE_SYSTEM §10.3(Phase 8 줄), 계획 `docs/phase-reports/PHASE8_PLAN.md` · 조사 `docs/phase-reports/PHASE8_SURVEY_STRUCTURE.md`

## 개정 이력

- 2026-11-29 최초.
- 개정(2026-12-19, 사용자 OD-31 답 D-126 — 결정 유지·확정): 결정 4 = 서명 · 공증 없이 + 경고 대처 그림 + 파일 직접 전달(기본안 그대로). 서명 단계는 더하지 않는다.
- 개정(2026-12-22, Phase 8 단계 0 P8-S — 사용자 D-165 · D-167, Queen D-166 — 결정 유지·보충): ① 결정 1 판 = Core 판(U-P8-1 — 지금 0.3.4) · macOS `.dmg` universal + ad-hoc 서명으로 정함(D-166 결정 6) · `licenses/` ② 결정 2 Windows exe + pck · "모두 압축 풀기" 그림(D-166 결정 7) ③ 결정 3 커밋 산출물 = SHA256SUMS · manifest · 노트 · 가이드만, 패키지는 `build/release/` · 공개 업로드 없음(D-166 결정 8) ④ 결정 4 OD-31 답 반영 · ad-hoc 서명(D-126) ⑤ 결정 5 리허설 대기(D-165 ③) ⑥ 결정 6 `.sh` 맥에서만 · `.ps1` 포장 도구 뺌 · CI 밖 차례 · 결정적 묶기(D-166 결정 3 · 8) ⑦ 새 결정 7 앱 ID `app.boko.codingadventure` · 저작권 `© 2026 BoKo` 모든 권리 보유(U-P8-2 · U-P8-3) ⑧ 새 결정 8 고지 글(D-166 결정 9) ⑨ 새 결정 9 아이콘은 프리셋에만(D-166 결정 10). 원래 문장은 지우지 않았다. 반영표 `docs/phase-reports/PHASE8_NOTES_S.md`.
- 개정(2026-12-22, Phase 8 단계 5 — Queen D-179, 검토 R-β — 결정 유지·보충): 결정 5 가이드를 PDF로도 만들어 보낸다. 저장소 정본 = `docs/release/INSTALL_*.md` 그대로.
