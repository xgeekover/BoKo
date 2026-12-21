# Phase 8 메모 — P8-S 단계 0 (정본 계약: 릴리스 게이트 행 181~184 · E 게이트 P8 최소판 · 판정 불가 기록 · 커밋 대조 · SD-T24 · CI 한도 규칙 · ADR-0027 개정 · Core 판 규칙 · 릴리스 스모크 표식) (작업자 메모, 정본 아님)

> 지시: Queen → P8-S(2026-12-22). 읽은 것: `PHASE8_PLAN.md` 전부(사용자 결정 U-P8-1~4 답 · Queen 결정 1~15 · 작업 분해), `docs/_shared/BRIEF.md` D-040 · D-052 · D-126 · D-149 · D-158 · D-160 · D-162~D-167,
> `PHASE8_SURVEY_TESTS.md`(P8-PA) · `PHASE8_SURVEY_STRUCTURE.md`(P8-PB) 전부, `PHASE7_STEP1_BRIEF.md` 2절(공통 규칙), `PHASE7_NOTES_S.md`(형식),
> 고친 정본의 해당 절, 관련 도구(`check_required_tests.py` 증거 검사 부분 · `extract_planned_tests.py` · R1 `check_refs.py` · `check_api.py`).
> 기준 커밋 `1f739b97`(D-167). **단계 0만 하고 멈춘다** — 코드 · 도구 · 시험 · BRIEF · PHASE8_PLAN · README · CHANGELOG는 손대지 않았다.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `1f739b97`(main과 같음), 작업 트리 깨끗. 기준선 — R1 `checks=192 passed=192 findings=0` · 추출 `total=665 r4=pass` · E 게이트 P7 `COMPLETE phase=7 items=10 present=10 incomplete=0 not_run=0` · E 게이트 P8 `NO_SPEC phase=8`(종료 1 — 아직 명세 없음) · R2 종료 0 |
| A. TEST_PLAN | 완료 | 0.7.34 → **0.7.35** (2절 표) |
| B. ADR-0027 | 완료 | 개정 이력 두 줄 · 결정 1~6 아래 "개정" 줄 · 새 결정 7~9 (원래 문장은 지우지 않음) |
| C. MODULE_SYSTEM | 완료 | 0.7.24 → **0.7.25** — 10.3절 "Phase 8" 줄 |
| D. PERFORMANCE_PLAN | 완료 | 0.6.6 → **0.6.7** — T-2 · 2.2절 릴리스 빌드 · 10.1절 P8 · U-PP-14 |
| 검증 | 완료 | 5절 |

## 2. 정본 반영표 (지시 ↔ 고친 곳)

| 지시 | 고친 곳(판) |
|---|---|
| §6.2 REQ-PROC-181 | TEST_PLAN **0.7.35** §6.2 181 행 — 원래 문장 뒤 "v0.7.35 판정 기준" ①~⑧: 모듈 FULL PASS · `--export-release` 종료 0 · 로그 `ERROR` 0(허용 목록 없음 — 프리셋을 채움) · `file`(`.dmg` = `hdiutil verify` + Mach-O universal) · SHA-256 · PCK 모듈 바이트 = 커밋(D-034 · REQ-MOD-911) · 결정적 묶기(다시 묶어 같은 해시) · 같은 커밋 차례 |
| §6.2 182 · 183 | 같은 절 182 · 183 행 — macOS = 자동 스모크(`override.cfg` 하네스 — 제품 표식 없음, D-166 결정 2) + AUTO-P8-01 · 02 대리 기록(통과로 세지 않음 — D-052) · 사람 몫 대기(D-167 U-P8-4) / Windows 판정 불가(D-165 ①) / Linux 판정 불가 · 연기(D-040 · D-165 ②) / 행 값 = 판정 불가(G-RULE-7) |
| §6.2 184 | 같은 절 184 행 — 릴리스 노트 칸(REQ-PROC-040 · 알려진 문제 = P2~P7 이름 지정 승인 + D-163 ③ + v1.1 미룸 · 원문 §17 12조건 · SD-T24 줄) · 설치 가이드 ko/en · 리뷰 = 단계 4 반박 검토(D-166 결정 13) · 리허설 대기(D-165 ③) |
| §6.3 P8 판정 불가 행 | 머리에 "v0.7.35 — Phase 8" 문단 · 171·173 · 182·183 Windows·Linux · **새 행 182·183 macOS 사람 몫** · SD-T24 · TEST-026 · 184 리허설(모든 OS) · GPU 시간 · PLAT-007 행에 v0.7.35 덧붙임(지우지 않음). §6.4에 P8 행(달성형 — COMPLETE ≠ 통과) |
| SD-T24 행 | §3.3 — 이름 칸 `test_platform_rename_semantics` 그대로, 층 칸에 "실제 파일 · OS별 — 돌린 OS 몫만" · 입력 칸에 시험 파일 · OS 표식 줄 `SD_T24_HOST os=<…> result=PASS`(실패면 `FAIL`) · 기대 칸 "macOS 몫 통과 · Windows · Linux 판정 불가". 새 계획 ID 없음(D-166 결정 14) |
| 판정 불가 기록 꼴 | §7.1 새 문단 — 파일 `UNDECIDABLE_<항목 id>_<YYYY-MM-DD>.md`(evidence/P8 아래) · 필수 칸 항목 · 결과(`판정 불가`로 시작) · 결정 ID · 커밋 · 일시 · 실행자 · 권장 칸 사유 · 해소 조건 · 견본 |
| §5.6 E 게이트 P8 | §5.6 새 블록 "v0.7.35 — Phase 8 최소판 계약" — 기록 자리 · 항목 표 20개 id(묶음 줄 포함 14줄) · 행 5 · 커밋 대조 · run_id 대조 · 판정 불가 기록 처리(`basis=` · `counts.undecidable`) · P7 `SCN06-3RUN` 같은 규칙(D-163 ⑤) · 견본 다섯 경우 |
| §4.1 CI 한도 | §4.1 새 줄 둘 — P8 게이트 명령(`--phase 8 --monitor 1920x1080`, D-166 결정 15) · "P8 첫 CI 변경의 시간 한도" 표(hvvs 실측 · × 5 · W1 6,000 s · UX-A03 3,300 s 정해짐 · 나머지 넷 = P8-T 실측 × 5 · Queen 확인). 위 단계 표 칸은 **고치지 않음**(문서 = 도구 같은 커밋 규칙 — 변경 요청 6절) |
| §4 `run_ci.ps1` | §4 코드 블록 주석 — 지금 만들지 않음(D-165 ①) |
| MAN-P8 기록 이름 | §7.2 MAN-P8-01 · 02(`MAN-P8-0N_<os>_<YYYY-MM-DD>.md`) · 03(`MAN-P8-03_<YYYY-MM-DD>.md`) + 새 행 SMOKE · AUTO-P8-01 · AUTO-P8-02 |
| 변경 이력 | TEST_PLAN 머리 제목 · 작성 줄 · §9.4 0.7.35 행 |
| ADR-0027 | 상태 줄 · 결정 1(판 = Core 판 · `.dmg` universal + ad-hoc · `licenses/`) · 2(Windows exe + pck · "모두 압축 풀기" 그림) · 3(커밋 산출물 = SHA256SUMS · manifest · 노트 · 가이드, 패키지는 `build/release/` · 공개 업로드 없음) · 4(OD-31 답 D-126) · 5(리허설 대기) · 6(`.sh` 맥에서만 · `.ps1` 포장 도구 뺌 · 결정적 묶기) 아래 "개정" 줄 · **새 결정 7**(앱 ID `app.boko.codingadventure` · `© 2026 BoKo` 모든 권리 보유 — 네 곳 같은 글) · **8**(고지 글 `THIRD_PARTY.txt` + `licenses/`) · **9**(아이콘 프리셋에만) · 결과 · 관련 문서 · 개정 이력 |
| MODULE_SYSTEM 10.3 | **0.7.25** "Phase 8" 1~6 — Core 0.3.4 동결 · 1.0.0 안 함 · PATCH는 모아서 0.3.5 한 번 · 모듈 데이터 그대로 · 프리셋 · 도구 · 시험 · 문서 나열 · 릴리스 builtin 프로필(D-034) · CU1 · PR1 `--phase 8` 필수. 머리 제목 · 작성 줄 · 14.7절 행 |
| PERFORMANCE_PLAN | **0.6.7** T-2(제품 릴리스 표식 안 만듦 — Core 변경 · 판 동결 · 스모크는 하네스가 로그를 읽음) · 2.2절 릴리스 빌드(5 % 대조 판정 안 함 · M4 참고만) · 10.1절 P8(P8 성능 판정 없음 · P7 행 D-164 그대로 · Windows · Linux PT-04 축약 안 함) · U-PP-14 · 머리 · 작성 줄 · 12.4절 행 |

## 3. 확인한 사실

- **hvvs 실측**(조사 `PHASE8_SURVEY_TESTS.md` G-2 표 · D-162 게이트 run — 새로 재지 않음): W1 1,164.1 s · UX-A03 644.6 s · C6 2,999.2 s · PR 안쪽 `tests` 3,030.4 s · PR 단계 3,041.4 s · SCN-07 556.4 s · IT-SL-08 139.8 s. 지금 한도: W1 3,500 · UX-A03 3,000 · C6 15,000 · PR 안쪽 15,000 · PR 단계 16,100 · SCN-07 1,800 · IT-SL-08 540. × 5 규칙을 넘는 것 = W1 · UX-A03 · PR 안쪽 · SCN-07 · IT-SL-08, 여유 4 s = C6.
- **P7 SCN-06 기록 둘**: `docs/release/perf/2026-12-21_M4-DEV_P7_scn06.md` · `.json`(커밋 `100e797` — 게이트 전) · `_142844Z.md` · `.json`(`commit_full` = `09189399ff4ca90db6d47da6d11189be3015d6a1` = 게이트 run `20261221T122439Z-0918939-hvvs`의 `run.json` `commit`). P7 GATE-RUN 폴더는 그 하나뿐 → 새 커밋 대조 규칙에서도 P7은 COMPLETE여야 한다(도구는 안 고쳤으니 **돌려 보지 않은 예상** — P8-T가 확인).
- **칸 찾기 함정**: 지금 빌드(커밋) 칸 검사는 16진 7~40자 중 **글자 a-f가 하나 이상** 든 낱말만 센다. hvvs 짧은 커밋 `0918939`는 숫자뿐이라 짧은 꼴만 적은 기록은 "칸 빠짐"이 된다 → §5.6에 "기록은 40자 전체 커밋을 적는다"와 "대조에서는 숫자만으로 된 낱말도 센다"를 적었다.
- **추출기**: SD-T24 행을 고친 뒤에도 `phase 8`(`PHASE_EXCEPTIONS`) · `mode headless` · 이름 `test_platform_rename_semantics` 그대로(5절).
- **INDEX**: 이 저장소에는 문서 판 목록을 적은 INDEX가 없다(`docs/README.md`는 판 번호 없이 문서 이름만) — 판 목록 갱신 요청 없음.

## 4. 내가 정한 것 · 지시와 다른 곳 (N-S8)

| ID | 무엇 | 왜 |
|---|---|---|
| N-S8-1 | 판 폴더 `docs/release/<core_version>/`(앞에 `v` 없음) · `release_manifest.json` · `RELEASE_NOTES.md` · `BoKo-<ver>-SHA256SUMS.txt`(ADR-0027 결정 3 이름 그대로) · 설치 가이드는 판 폴더 밖 `docs/release/` 바로 아래 | 계획이 "판 폴더"만 말하고 이름은 안 정함. 가이드는 판마다 고쳐 쓰는 문서라 밖에 둠 |
| N-S8-2 | E 게이트 항목 id = 대문자 + OS 꼬리(`MAN-P8-01-WINDOWS`), 파일 이름 OS는 소문자(`MAN-P8-01_windows_…`). 판정 불가 기록은 **한 파일 = 한 항목** | 칸 찾기 규칙이 `·`에서 값을 끊어 한 칸에 여러 id를 적기 어렵다 |
| N-S8-3 | 게이트 커밋 = 완전한 GATE-RUN 중 run_id 순서 마지막 것의 `commit` · 앞부분 대조 · 대소문자 무시 | run_id가 UTC 시각으로 시작해 순서 = 시간 순서 |
| N-S8-4 | RELEASE-NOTES · PHASE-REPORT는 커밋 대신 **run_id 대조**(칸 `gate_run` = 그 게이트 run) | 두 문서는 run_id로 게이트를 가리키고 run_id 안에 짧은 커밋이 있다 |
| N-S8-5 | 마지막 줄 꼴은 그대로 · 항목 줄 끝 ` basis=record\|undecidable`(P8만) · JSON `counts.undecidable` · `items[].basis` | P7 출력 · 이를 읽는 쪽을 깨지 않으려고 |
| N-S8-6 | 실제 기록과 판정 불가 기록이 같이 있으면 실제 기록이 이김 · "안 됨" 항목의 판정 불가 기록은 세지 않음(예: SMOKE-MACOS) | 맥 몫은 실제로 돌 수 있으므로 판정 불가로 덮지 못하게 |
| N-S8-7 | SD-T24 표식 줄 `SD_T24_HOST os=<엔진이 준 OS 이름> result=PASS\|FAIL` | "OS 표식 줄" 꼴을 정해야 시험 작성자(P8-T)가 따른다. 계획 없는 값(보류 뜻의 낱말)은 쓰지 않음 |
| N-S8-8 | §4.1 한도 표: W1 · UX-A03만 값, 나머지 넷은 "P8-T 실측 × 5 이상 — Queen 확인" · 위 단계 표 칸은 그대로 | 문서 = 도구 같은 커밋 규칙(§4.1 머리 · v0.7.3). 지금 칸을 바꾸면 도구와 어긋난다 |
| N-S8-9 | AUTO-P8-01 내용 = 격리 속성 첫 실행 거부 · 종료 → 다시 실행 · 저장 위치 · 두 번째 실행 막힘 · 로그 개인정보 없음 / AUTO-P8-02 = 핵심 흐름 + 네트워크 막고 같은 흐름 · 릴리스 앱에서 안 되면 소스 트리 `run_p4_flow.sh`(약한 증거로 표시) | 조사 PA A-4 대리 점검 P-2 · P-3 · P-4 · P-5 · P-6 · P-8을 MAN-P8-01 · 02 갈래로 나눔. P-7(패키지 무결성)은 181, P-9(릴리스 vs 벤치 부팅 · RSS)는 PERFORMANCE_PLAN M4 참고 |
| N-S8-10 | ADR-0027은 원래 문장을 지우지 않고 결정마다 "개정" 줄 + 새 결정 7~9 | ADR 꼴 유지 · 다른 ADR 개정 선례 |
| N-S8-11 | MODULE_SYSTEM Phase 8 5번 끝 "둘 중 하나라도 어긋나면 그 패키지는 내보내지 않는다" | D-034 대가 조건을 지키지 못한 릴리스를 막는 문장 — 판정(181 불통과)과 같은 뜻 |

## 5. 실제로 돌린 명령과 결과

(작업 트리 = 이 worktree, 로그는 `build/scratch/s8/` — git 무시)

| 명령 | 결과(마지막 줄) |
|---|---|
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 — `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py` → 출력 폴더 되돌림 | 종료 0 · 바뀐 `r2/out/req_coverage.json` · `text_length.json`은 `git checkout`으로 되돌림 |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/s8/planned.json` | 종료 0 — `PLANNED_TESTS RESULT: PASS total=665 r4=pass` · SD-T24 = `phase 8` · `headless` · 이름 그대로 |
| `python3 -I tools/ci/check_required_tests.py --evidence --phase 7 --repo .` | 종료 0 — `REQUIRED_EVIDENCE RESULT: COMPLETE phase=7 items=10 present=10 incomplete=0 not_run=0` (참고: `--phase 8` = `NO_SPEC phase=8`, 종료 1 — 기준선 그대로) |
| 개인 경로 검사(main과 차이의 더한 줄) | 0줄 |

CI는 돌리지 않았다(문서만 — 지시). SD-T24 시험 · E 게이트 P8 검사는 아직 없다(단계 1 P8-T) — 위 계약은 **돌려 보지 않은 계약**이다.

## 6. 변경 요청 (내 소유가 아닌 곳)

| 받는 쪽 | 요청 |
|---|---|
| **P8-T** | ① `check_required_tests.py` `EVIDENCE_SPEC[8]` = TEST_PLAN §5.6 v0.7.35 표 그대로(항목 id · 이름 꼴 · 칸 · 행 5) ② 커밋 대조(게이트 커밋 · 앞부분 대조 · 숫자만 낱말 허용) · run_id 대조 · "하나 이상 맞으면 PRESENT" ③ 판정 불가 기록(`UNDECIDABLE_<id>_<date>.md` — 칸 여섯 · "됨" 항목만 · 실제 기록 우선 · ` basis=` 꼬리 · `counts.undecidable` · `items[].basis`) ④ 새 꼴 검사: JSON 겹친 키(`packages.windows.sha256` 64자 등) · SHA256SUMS 3줄 + manifest와 같음 · 설치 가이드 제목 줄 세 OS ⑤ P7 `SCN06-3RUN`을 같은 커밋 대조로 — 고친 뒤 `--evidence --phase 7` 이 `COMPLETE … incomplete=0 not_run=0` 그대로인지 확인 ⑥ 견본 다섯 경우 이상(이름을 알려 주면 Queen이 §5.6에 옮김) ⑦ SD-T24 시험 `tests/integration/save/test_platform_rename_semantics.gd` + 표식 줄 `SD_T24_HOST os=… result=PASS\|FAIL` ⑧ 시간 한도 — W1 6,000 · UX-A03 3,300 · PR 안쪽 · C6 · `run_tests.sh` · SCN-07 · IT-SL-08은 P8 새 시험을 더한 트리 실측 × 5 올림으로 **제안** → Queen 확인. TEST_PLAN은 고치지 않는다(값은 메모로) |
| **P8-P** | manifest `format: boko.release_manifest` · 키(§5.6 표) · `commit` 40자 · `git_dirty` · `module_full` = FULL 결과 줄 그대로 · `repack_same_hash` / PCK 대조 JSON `format: boko.release_pck_check` · 키 `commit` · `result` · `compared` · `mismatch` · `forbidden` · `same_across_os` → `PCK-CHECK_<date>.json` / SHA256SUMS 꼴(64자 + 빈칸 둘 + 이름, 3줄) / 스모크 기록 `SMOKE_macos_<date>.md` 칸(실행자 · 일시 · 커밋 40자 · 결과 · 패키지 SHA-256) / 내보내기 로그 `ERROR` 0은 허용 목록 없이 / `.dmg` 판정 = `hdiutil verify` + Mach-O universal / 기록 안 경로는 저장소 기준 상대 경로만 |
| **P8-D** | 판 폴더 이름 · 파일 이름(§5.6) · 릴리스 노트 칸(판 semver = 판 폴더 이름 · "알려진 문제"가 든 제목 줄 · 게이트 run_id 칸 `gate_run` · SHA-256 64자 · 원문 §17 12조건 · "SD-T24 = macOS 몫 통과 · Windows · Linux 판정 불가" 줄) · 설치 가이드 ko/en에 macOS · Windows · Linux가 든 제목 줄 · Windows 절 "미확인" · Linux 절 "연기" |
| **P8-X** | 앱 ID `app.boko.codingadventure` · 저작권 글 `© 2026 BoKo` 모든 권리 보유를 Windows `LegalCopyright` · macOS `NSHumanReadableCopyright`에 같은 글로 · 프리셋 빈 칸을 채워 내보내기 로그 `ERROR` 0 · 아이콘은 프리셋에만(ADR-0027 결정 7 · 9) |
| **P8-M** | AUTO-P8-01 · 02 · SMOKE 기록 이름과 칸(§7.2 · §7.1) · 맥 사람 몫(MAN-P8-01 · 02 macOS) 판정 불가 기록(사유 "사람 확인 대기 — D-167 U-P8-4") — 모두 게이트 커밋을 적어야 하므로 게이트 커밋이 정해진 뒤 |
| **Queen** | ① P8-T 병합 커밋에서 TEST_PLAN §4.1 단계 표 칸(C6 · W1 · PR 행)과 §5.6 견본 이름을 같은 값으로 고침(문서 = 도구 같은 커밋) ② 게이트 때 Windows · Linux · MAN-P8-03 판정 불가 기록(게이트 커밋 이름) — 또는 작업자 배정 ③ README · CHANGELOG는 손대지 않았다(판 목록 없음) |

## 7. Queen 결정 요청

| ID | 질문 | 내 제안 |
|---|---|---|
| Q-S8-1 | 시간 한도 넷(PR 안쪽 · C6 · SCN-07 · IT-SL-08)의 정확한 값 | P8-T 실측(조용한 기계 · 표본 둘 이상) 최대 × 5 올림 — hvvs × 5(15,152 · 14,996 · 2,782 · 699 s)보다 작게 잡지 않음 |
| Q-S8-2 | §4.1 단계 표 칸을 누가 고치나 | Queen이 P8-T 병합 커밋에서(P8-T는 TEST_PLAN 담당 아님) |
| Q-S8-3 | 릴리스 노트 이름 · 언어 | `RELEASE_NOTES.md` 한국어 한 파일(보호자 대상) — 영어판은 원하면 더하되 E 게이트에 넣지 않음 |
| Q-S8-4 | SD-T24 Windows · Linux 몫을 E 게이트 항목으로 둘까 | 두지 않음 — 계획 ID라 R3 · 보고서 문구로 충분. 원하면 `SDT24-WINDOWS` · `SDT24-LINUX`(판정 불가 기록 "됨")를 182 행에 |
| Q-S8-5 | AUTO-P8-02가 릴리스 앱에서 안 돌 때 소스 트리 대체 | 허용하되 "릴리스 바이트 아님 — 약한 증거"로 기록(통과로 세지 않는 점은 같음) |
| Q-S8-6 | E 게이트 마지막 줄에 판정 불가 수를 더할까 | 더하지 않음(P7 출력 꼴 유지) — JSON `counts.undecidable` + 항목 줄 `basis=` |
| Q-S8-7 | P7 SCN06-3RUN 규칙을 바꾸는 것(승인된 P7 — D-164) | 바꿈(D-163 ⑤가 요구) — 지금 기록으로 P7은 COMPLETE 그대로여야 함, P8-T가 확인 |
