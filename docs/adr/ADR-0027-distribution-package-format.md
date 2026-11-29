# ADR-0027: 배포 패키지 형식 · 체크섬 · 설치 가이드 구성 (Phase 8)

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인) — 서명·배포 방법은 사용자 결정 OD-31에 따라 개정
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

2. **`.pck` 분리 유지**(`embed_pck=false` — 실측한 설정). 한 파일 실행이 필요하다는 피드백이 있으면 Phase 8에 `embed_pck=true`를 실측하고 이 ADR을 개정한다.
3. **체크섬**: 패키지마다 SHA-256을 `BoKo-0.x.y-SHA256SUMS.txt`에 기록하고 릴리스 노트(`docs/release/`)에 함께 적는다(REQ-PLAT-013).
4. **서명·공증**: OD-31 기본안 = **하지 않음** + 가이드에 OS 경고 대처를 그림으로(Windows SmartScreen "추가 정보 → 실행", macOS "확인되지 않은 개발자 → 열기"). 사용자가 (2)·(3)을 고르면 서명 단계를 내보내기 뒤에 더하고 이 ADR을 개정한다.
5. **설치·실행 가이드**(Phase 8에 `docs/release/` 아래 INSTALL_ko.md·INSTALL_en.md로 만든다, 보호자 대상 해요체): ① 내려받은 파일 확인(체크섬 — 선택) ② 압축 풀기·옮기기 ③ 첫 실행과 OS 경고 대처(그림) ④ 저장 위치(OS별 — ADR-0025 결정 4)와 지우는 법 ⑤ 네트워크·계정·광고·결제가 없음 ⑥ 문제가 생길 때(로그 위치 — 개인정보 없음) ⑦ 지우기(삭제 = 폴더·앱 삭제, 저장은 별도). **작성자가 아닌 사람이 따라 해 본 기록**을 남긴다(REQ-PLAT-014).
6. **만드는 방법**: `tools/ci/package_release.sh`(.ps1)가 릴리스 프리셋 3종 내보내기 → 패키지 → 체크섬 → 크기 기록. 벤치 프리셋(`bench_*`)은 배포하지 않는다. Phase 8 릴리스 게이트의 FULL 모듈 검증 PASS(D-034) 뒤에만 돈다.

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

## 관련 REQ·문서

- REQ-PLAT-001·002·003·013·014, REQ-BRAND-018(릴리스 문서), REQ-SAFE-901
- ARCHITECTURE §10.2·§13(Phase 8), ADR-0001, ADR-0023, ADR-0025, TECH_SPIKE_REPORT §6.2·§10·§12, OPEN_DECISIONS OD-31

## 개정 이력

- (없음 — 2026-11-29 최초)
