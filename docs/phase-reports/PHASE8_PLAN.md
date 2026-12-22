# Phase 8 — Multi-platform Build & Release 착수 계획 (Queen, 2026-12-22)

- **원문 §13 Phase 8 목표**: Windows 빌드 · Linux 빌드 · macOS 빌드 · 플랫폼별 실행 검증 · 배포 패키지 생성 · 설치 및 실행 가이드 · 릴리스 문서. **게이트**: 각 플랫폼 빌드 성공 · 각 플랫폼 실행 테스트 성공 · 핵심 기능 정상 작동 · 최종 릴리스 문서 작성.
- **게이트 판정(TEST_PLAN §6.2 · §6.3)**:
  - REQ-PROC-181 빌드 성공(자동) = 세 OS 내보내기 종료 0 · 로그 오류 0 · `file` 형식 · SHA-256 + 내보내기 직전 모듈 FULL 검증 PASS + 릴리스 PCK 모듈 바이트 = CI 검사본(D-034 · REQ-MOD-911) — **맥에서 세 OS 모두 판정 가능**
  - 182 실행 테스트(수동 + 자동) = MAN-P8-01 + 그 OS 스모크 — macOS = 자동 스모크 + (사람 몫 — 아래 U-P8-4) · **Windows = 미룸(D-165 ① — 그때까지 판정 불가)** · **Linux = 판정 불가 · 사용자 지정 연기(D-040 · D-165 ②)**
  - 183 핵심 기능(수동) = MAN-P8-02(시작 · 월드 선택 · 블록 조립 · 실행 · 저장 · 언어 전환 · 오프라인) — 182와 같은 갈래
  - 184 릴리스 문서(리뷰) = 릴리스 노트(REQ-PROC-040: 버전 · 기능 · 알려진 문제 · 원문 §17 판정 · 시험 결과 링크) + 설치 가이드(REQ-PLAT-014) — **작성자 아닌 사람의 따라 하기 기록 = 대기(D-165 ③)**
- **R 게이트(계획 ID)는 P8 일을 거의 보지 않는다**: `--phase 8` 필수 ID = 665 — P8 ID는 SD-T24 하나뿐이고 아직 시험이 없어 R1이 실패한다(조사 PA). P8 기준의 근거는 패키지 기록 · 스모크 기록 · E 게이트(P8 최소판 — 단계 0에서 만듦)다.
- **조사 근거**: 착수 조사 두 건(읽기 전용) `PHASE8_SURVEY_TESTS.md`(P8-PA — 게이트 · 시험 · CI · 릴리스 문서) · `PHASE8_SURVEY_STRUCTURE.md`(P8-PB — 내보내기 실측 · 패키지 · 플랫폼 격리 · 작업 분해). 세부는 그 문서, **결정은 이 문서와 BRIEF D-165 · D-166이 정본**.
- **실측(P8-PB, 스크래치)**: 공식 4.7.2 템플릿(SHA-512 일치) · Windows `--export-release` 종료 0(exe 109 MB + pck 17 MB · 판 정보 0.3.4.0 · ANGLE 들어 있음) · Linux 종료 0 · **macOS 종료 1 — `bundle_identifier` 없음**(앞 Phase 도구는 `--export-pack`만 써서 몰랐음 — 임시 ID로는 zip · `.app` · `.dmg` 모두 종료 0, universal · ad-hoc 서명, 맥 실행 종료 0 · 모듈 4 적재 · 격리 0) · 세 OS PCK 바이트 같음 · 다시 내보내도 같은 해시 · PCK 안 모듈 JSON 60개 = 저장소와 같은 바이트 · 세 프리셋 options가 비어 로그에 `ERROR:` 줄 6개 · 앱 아이콘 없음 · 엔진 서드파티 고지 · BoKo 자체 저작권 줄 없음.

## 사용자 결정

- **이미 정해진 것(다시 묻지 않음)**: OD-31 = 서명 · 공증 없이 + 설치 가이드에 경고 대처 그림 + 파일 직접 전달(D-126) · D-165 ① Windows 실행 확인 · 체크리스트 직접 확인 미룸(맥에서 할 수 있는 일 먼저 — 맥 일 뒤 다시 묻는다) ② Linux 실행 확인 계속 연기(D-040) ③ 설치 가이드 리허설(작성자 아닌 사람) 못 함 — 대기 · ADR-0023(판정 불가 ≠ 통과 — 이름 지정 승인) · D-052(자동 대리 점검 먼저, 사람만 할 수 있는 것은 목록으로).
- **이 계획과 함께 물은 것 — 답(2026-12-22, D-167)**: U-P8-1 = **Core 판 그대로**(0.3.4 — P8에 Core 고침이 생기면 모아서 0.3.5 한 번) · U-P8-2 = **`app.boko.codingadventure`**(권장안 대신 개인 이름 없는 중립 이름) · U-P8-3 = **`© 2026 BoKo` · 모든 권리 보유** · U-P8-4 = **맥 사람 체크리스트도 미룸**(맥은 자동 대리 점검만 기록 — 사람 몫 대기, 통과로 세지 않음). 물은 표:

| ID | 질문 | 권장안 | 근거 |
|---|---|---|---|
| U-P8-1 | 릴리스 판(버전) | **Core 판 그대로**(지금 0.3.4 — P8에 Core 고침이 생기면 모아서 0.3.5 한 번). 1.0.0은 하지 않는다 — Core 1.x는 모듈의 MAJOR가 같아야 해서 네 모듈이 격리되고, 모듈 데이터 넷을 고쳐야 한다 | ARCHITECTURE 판 표(`application/config/version` = Core 판 · PS-T05) · 조사 PA Q-PA8-2 · PB Q-PB8-4 |
| U-P8-2 | macOS 앱 ID(bundle identifier — 한 번 정하면 바꾸지 않음) | 공개 저장소 주소에서 딴 역도메인 꼴 하나(예: `io.github.<GitHub 이름>.boko`) — 실제로 가진 이름공간이 그것뿐 | PB Q-PB8-1 |
| U-P8-3 | BoKo 저작권 줄 · 라이선스 | 저작권 줄 `© 2026 BoKo` · "모든 권리 보유"(코드는 공개 저장소에 있지만 다시 쓰기 허락은 따로) — 개인 이름은 넣지 않는다. Windows `LegalCopyright` · macOS `NSHumanReadableCopyright` · README · 패키지 안내 글에 같은 글 | PB Q-PB8-10 |
| U-P8-4 | macOS 사람 체크리스트(MAN-P8-01 · 02 — 약 15분) | D-165 ①을 "사람 체크리스트는 모두 미룸"으로 읽고 있다 — 맥에서도 자동 대리 점검만 기록하고 사람 몫은 대기(통과로 세지 않음). 직접 해 보실 수 있으면 릴리스 후보가 나온 뒤 넣는다 | PA Q-PA8-3 · PB Q-PB8-11 |

## Queen 결정 (D-166 — 조사 두 건 대조)

1. **SD-T24**(PA Q-PA8-1): 면제하지 않고 시험을 만든다 — 지금 OS에서 SD-T21 · T22(저장 파일 바꿔 쓰기 의미)를 되풀이하는 headless 통합 시험 + OS 표식 줄. 결과 = macOS 몫 통과 · Windows · Linux 판정 불가(D-165).
2. **스모크 표식**(Q-PA8-4): 제품 코드에 표식을 넣지 않는다 — `override.cfg` 자동 실행 하네스(`check_export_uids.sh` 선례)로 출시 바이트를 그대로 둔 채 부팅 · 모듈 적재 · 오류 줄을 읽는다. `--quit-after`가 남기는 인스턴스 잠금은 하네스가 치운다.
3. **포장은 CI 밖**(Q-PA8-5 · PB Q-PB8-8): ADR-0027 결정 6의 `tools/ci/package_release.sh`(맥에서만 — `.ps1` 포장 도구는 빼고 ADR에 한 줄 개정). 차례 = 게이트 커밋 확정 → 창 게이트 `--phase 8` → **같은 커밋**에서 포장 · PCK 대조 · 스모크 → E 게이트(커밋 대조).
4. **CI 시간 한도**(D-163 ② + PA Q-PA8-6): 첫 CI 변경 하나에서 함께 — W1 6,000 s · UX-A03 3,300 s · PR 안쪽 · SCN-07 · IT-SL-08 · C6 여유(게이트 hvvs 실측 × 5 올림). 값은 P8-T가 실측에서 정하고 Queen이 확인한다.
5. **E 게이트 P8 최소판**(Q-PA8-7): `check_required_tests.py`에 Phase 8 증거 목록(패키지 기록 · SHA256SUMS · manifest · PCK 대조 · macOS 스모크 · OS별 MAN-P8 기록 · 릴리스 노트 · 설치 가이드 ko/en · 게이트 증거 · 보고서). 기기가 없는 몫은 **"판정 불가 기록" 파일**(결과 = 판정 불가 · 결정 ID · 커밋)로 남기고 "있음"으로 센다 — 통과가 아니다(P7 원칙). 같은 고침에서 P7 SCN06-3RUN을 "하나 이상이 게이트 커밋과 같음"으로 바꾼다(D-163 ⑤).
6. **macOS 꼴**(Q-PA8-8 · PB Q-PB8-5): ADR-0027 그대로 `.dmg`(universal · ad-hoc 서명) — 판정 = `hdiutil verify` + 안 실행 파일 Mach-O universal.
7. **Windows**(PB Q-PB8-6): ADR-0027 결정 2 그대로 exe + pck 분리, 가이드에 "모두 압축 풀기" 그림. Windows 차례에 다시 본다.
8. **산출물**(PB Q-PB8-7): 패키지는 커밋하지 않는다(`build/release/`). `SHA256SUMS` · manifest · 릴리스 노트 · 가이드만 `docs/release/`에. 결정적 묶기(고정 시각 · 정렬) — 다시 묶어도 같은 해시. **GitHub Release 공개 업로드는 하지 않는다**(OD-31 직접 전달 — 바꾸려면 사용자 결정).
9. **고지 글**(PB Q-PB8-9 · PA 8): 패키지에 `THIRD_PARTY.txt` + `licenses/`(엔진 저작권 · 라이선스 정보 함수로 생성 + 글꼴 OFL + CC0 소리 목록 `assets/THIRD_PARTY.md`). 게임 안 고지 화면 확장은 v1.1(Core 변경이라).
10. **앱 아이콘 · 부팅 그림**(PB Q-PB8-2 · 3): 아이콘은 **프리셋에만**(Windows `.ico` · macOS `.icns` — 내보내기 제외 폴더, Core 변경 0). 그림은 저장소 안 도구로 보코 모델에서 절차 생성(독자 IP — 그림 판단은 사람 확인 목록). 부팅 그림은 엔진 기본 그대로(바꾸면 Core PATCH) — macOS 확인 때 다시 본다. Linux 창 아이콘은 엔진 기본(연기라 영향 작음).
11. **릴리스 PCK의 debug · test_hub 파일**(PB Q-PB8-13): 그대로 둔다(실행 중 닿지 않음).
12. **Windows 몫 준비**(Q-PA8-9 · PB Q-PB8-12): 지금은 지시서 뼈대 · 기록 양식 · 스모크 `.ps1` 초안 · 전달 zip까지. 실행 · SD-T24 · IT-SL-11을 그 PC에서 돌릴지는 Windows 차례에 묻는다.
13. **184 리뷰**(Q-PA8-10): 단계 4 반박 검토(R-α 패키지 · 체크섬 · 고지 · 개인정보, R-β 보호자가 가이드를 따라 할 수 있는지)로 문서 완전성 · 링크 · 판정 칸을 대조하고, 사람 리뷰 · 리허설은 대기(D-165 ③ — 이름 지정 승인).
14. **새 계획 ID는 더하지 않는다**(Q-PA8-11) — SD-T24 시험만 만든다. 알려진 문제 = P2~P7 이름 지정 승인 전부 + D-163 ③ + v1.1 미룸(G-RULE-3 — PA 8).
15. **게이트 모니터**: Phase 7과 같은 1920×1080(D-158 꼴 — 큰 창 크기 건너뜀 = 통과 아님).

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 병합마다 main CI)

| 단계 | 작업 | 하는 일 | 파일 담당 | 병렬 |
|---|---|---|---|---|
| 0 | **P8-S** 계약 | TEST_PLAN P8 행 보충(SD-T24 macOS 몫 문구 · 대리 점검 · 판정 불가 기록 꼴 · 한도 표 · MAN-P8 기록 이름) · §5.6 E 게이트 P8 최소판 계약 · ADR-0027 개정(OD-31 답 · dmg · `.ps1` 포장 뺌 · 패키지 이름 · bundle ID · 저작권 줄) · MODULE_SYSTEM §10.3 Phase 8 판 줄 · PERFORMANCE_PLAN P8 줄(릴리스 표식 = 하네스) | `docs/quality/TEST_PLAN.md` · `docs/adr/ADR-0027-distribution-package-format.md` · `docs/module-system/MODULE_SYSTEM.md` · `docs/quality/PERFORMANCE_PLAN.md` | 혼자 · 먼저 |
| 1 | **P8-T** CI | 결정 4(한도) · 5(E 게이트 P8 · SCN06 커밋 대조) · 자체 시험 · SD-T24 시험(결정 1) | `tools/ci/ci_pipeline.py` · `tools/ci/check_required_tests.py` · `tools/ci/plug_rehearsal.py` · 해당 시험 파일 한도 줄 · 새 `tests/integration/save/test_platform_rename_semantics.gd` · `tests/unit/tools/` 새 시험 | 병렬 |
| 1 | **P8-X** 프리셋 · 아이콘 | 세 릴리스 프리셋 options 채움(로그 `ERROR` 0) · bundle ID · 저작권 · universal · ad-hoc 명시 · 아이콘 그림 도구 + `.ico` · `.icns` | `export_presets.cfg` · 새 `tools/release/icon/**` · `.gitattributes` | 병렬 |
| 1 | **P8-P** 패키지 · 점검 · 스모크 | `package_release.sh`(템플릿 설치를 Linux · macOS까지 · FULL 모듈 검증 · 세 OS 내보내기 · 로그 · `file` · PCK 대조 · 고지 글 · 결정적 묶기 · SHA256SUMS · manifest) · `check_release_pck.py`(+ 깨진 견본 시험) · `smoke_release.sh`(macOS · Linux 공용) · `.ps1` 초안 | 새 `tools/ci/package_release.sh` · 새 `tools/release/**`(icon 빼고) · `tools/development/build_windows_bench.sh`(템플릿 함수 나눔) · 새 `tests/fixtures/release/**` | 병렬 |
| 1 | **P8-D** 문서 틀 | 설치 가이드 ko/en(맥 절 · Windows "미확인" · Linux "연기") · 패키지 안내 글 · 릴리스 노트 틀(값 칸 비움 — 알려진 문제 목록은 채움) · Windows 세션 지시서 뼈대(결정 12) | `docs/release/` 아래 새 파일: 설치 가이드 `INSTALL_ko.md` · `INSTALL_en.md` · 판 폴더(릴리스 노트 · SHA256SUMS · manifest) · Windows 세션 지시서 | 병렬 |
| 2 | **P8-I** 통합 · 릴리스 후보 | 단계 1 병합 → 깨끗한 커밋 → 포장 → 세 패키지 · PCK 대조 PASS · macOS 스모크 PASS · (Core 고침이 생겼으면 여기서 0.3.5 한 번) | 단계 1 소유 전부 | 혼자 |
| 3 | **P8-M** macOS 확인 · 그림 | 자동 대리 점검(릴리스 앱 — 시작 · 월드 · 블록 · 실행 · 저장 · 언어 · 네트워크 막고 실행) · 가이드 그림(격리 속성을 붙여 첫 실행 경고 재현) · (U-P8-4가 "직접"이면 사람 체크리스트) | `docs/release/**` · `docs/phase-reports/evidence/P8/**` | 혼자 |
| 4 | 반박 검토 R-α · R-β | 결정 13 | 읽기 전용 | 병렬 |
| 5 | 수정 · 정본 동기화 | 지적별 | 지적별 | Queen |
| 6 | 게이트 | 게이트 커밋 → 창 게이트 `--phase 8` → 같은 커밋 포장 · 스모크 → E 게이트 → `PHASE8_REPORT.md` · 릴리스 노트 값 · 이름 지정 승인 목록 | — | Queen |
| 나중 | Windows 차례 | D-165 ①을 다시 물은 뒤 — 세션 실행 · MAN-P8 · (보정이 필요하면 Core PATCH) · 다시 포장 | — | — |

- 임계 경로: 0 → {T · X · P · D} → I → M → 반박 → 게이트. 단계 1은 네 작업자가 서로 다른 파일만 맡는다(아이콘 폴더 `tools/release/icon/` = X, 그 밖 `tools/release/` = P).
- Core 변경은 기본 0이다. 생기면(예: Windows 차례 보정) 모아서 PATCH 한 번 — 동결 규칙 그대로.

## 위험

| 위험 | 영향 | 대응 |
|---|---|---|
| Windows · Linux 실행을 한 번도 하지 않음(D-165) | 182 · 183 Windows · Linux = 판정 불가, Windows에서만 나는 문제를 늦게 앎 | 판정 불가 기록 + 알려진 문제 + 이름 지정 승인. Windows 차례 지시서를 미리 준비 |
| macOS 앱이 서명 · 공증 없음 | 보호자가 첫 실행 경고에서 막힘 | 가이드에 경고 대처 그림(격리 속성 재현) — OD-31 |
| 결정적 묶기 실패 | 같은 커밋 다시 묶으면 해시가 달라 증거 대조 불가 | 고정 시각 · 정렬 · 두 번 묶어 같은지 자체 시험 |
| 템플릿을 사용자 전역 폴더에서 찾음(`tools/ci/g`가 빈 전역 폴더를 가리킴) | 내보내기 실패 · 전역 폴더 오염 | 격리 HOME만 쓴다 — 포장 도구가 전역 경로를 쓰면 멈춤 |
| 포장 뒤 Core 고침 | 패키지 판 · 해시가 바뀜 | Core 고침은 단계 2 전에 모음 · 게이트 커밋에서 다시 포장 |
| 작성자 아닌 사람 리허설 없음(D-165 ③) | 184 가이드 몫 = 대기 | 이름 지정 승인 · 알려진 문제 |

## 단계 진행 기록 (Queen)

- 2026-12-22 Phase 7 승인(D-164) · 착수 결정(D-165) · 착수 조사 P8-PA · P8-PB → 이 계획 + D-166. **사용자 계획 확인(U-P8-1~4) 전에는 단계 0 착수 금지.**
- 2026-12-22 사용자 답 U-P8-1~4(D-167) → 단계 0 P8-S 착수.
- 2026-12-22 단계 0 끝 — P8-S 병합(D-168). 단계 1 착수 — 브리프 `PHASE8_STEP1_BRIEF.md`(X · P · T · D).
- 2026-12-22 단계 1: P8-D 병합(D-169) · P8-X 병합(D-170) · P8-T · P8-P 진행. **단계 1.5를 새로 둠**(D-170 — 미룸 감사에서 빠진 약속 11가지, 사용자 "모두 만들고 내기" → Core 0.3.5): 브리프 `PHASE8_STEP15_BRIEF.md`(P8-G · E · H). 릴리스 판 = 0.3.5(U-P8-1 규칙 그대로).
- 2026-12-22 단계 1 · 1.5 끝 — P8-T(D-173) · P8-P(D-175) · P8-G(D-171) · P8-H(D-172) · P8-E(D-176) 병합 → 통합 · Core 0.3.5(Queen). 다음 = 전체 CI `--phase 8` → 태그 → 릴리스 후보(단계 2).
- 2026-12-22 단계 2 후보 1 · 단계 3 흐름 점검 · 단계 4 R-α · R-γ(D-178) → 단계 5 `PHASE8_STEP5_BRIEF.md`(P8-J · K). 남은 것: 병합 → 후보 2 → 흐름 점검 · 가이드 그림 → R-β → 태그 → 게이트.
- 2026-12-22 단계 5 끝 — P8-J · P8-K 병합 · R-β 반영(D-179). 다음 = 전체 CI(headless) → 후보 2 → 스모크 · 흐름 점검 · 메인 메뉴 그림 → 태그 `core-v0.3.5` → 게이트.
- 2026-12-22 후보 2 통과(전체 흐름 44스테이지) 뒤 **게이트를 미룸**(D-180): 요구 대조 2차와 코드 검토가 채워지지 않은 Must 하나와 버그 열을 찾음 → 단계 6 `PHASE8_STEP6_BRIEF.md`(P8-L · M · N). 다음 = 병합 → 전체 CI → 후보 3 → 태그 → 게이트.
- 2026-12-22 단계 6 끝 — P8-N · L · M 병합(BUG-0116 ~ 0133 수정됨 · 시험 이어 붙임 · 바쁜 컴퓨터에서 흔들리던 시험 하나 고침 — 제품 아님). 다음 = 전체 CI → 후보 3 → 흐름 점검 → 태그 → 게이트.
- 2026-12-22 전체 CI 2,186 · 실패 0 · 후보 3 통과 · R-δ3 → BUG-0134 ~ 0136 고침(D-181). 다음 = 게이트 커밋 → 창 게이트 → 같은 커밋 포장 · 스모크 · 흐름 · 안내 PDF → 태그 → 증거 → 보고서.
