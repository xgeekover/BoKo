# Phase 5 — World Module Expansion (로보 공장섬 · 신비의 숲섬 · 별항구) 결과 보고 (2026-12-13)

> **사용자 승인 2026-12-13(BRIEF D-109)**: 12절의 다섯 가지를 모두 승인("네. 진행해주세요") — ① Phase 5 결과 승인 → Phase 6 시작 ② "새 월드 추가에 Core 변경 불필요"를 G-1·G-3로 판정한 것과 2.2절 Core 쪽 변경 목록(0.2.0 계획 · 0.2.1·0.2.2 동결 뒤 계획 밖 PATCH) · 모듈 `minimum_core_version` W1 0.1.0 · W2 0.2.1 · W3 0.2.0 · W4 0.2.2 수용 ③ 2.3절 W1 동작 변화 수용(아이 체감은 9절 5번에서 나중에) ④ 9절 사람 확인 대기(독자 IP 대조 — 숲섬 허브 버섯 소품 포함 · 이름 검색 · 문구 톤 — en "Find a friend with !" 포함 · 「연료」 낱말 · W1 탭 느낌 · 24 px 넘김 막대 · W2 기준 그림 48장 · 아트 · 창 확인 · Windows 첫 측정 · MAN-SAFE-01 · Phase 4에서 넘어온 1~22)는 나중에 사람이 확인 — 통과로 세지 않는다 ⑤ 7절 미룸 목록 수용(W4 s12 다시 만들기 = Phase 6 콘텐츠 후보 · `module.discover_ms` 제품 로그 = Phase 6 Core 후보 · 대본 `tap_blocked` 승격 · 허브 놀이 요소 P6 이후 · BENCH-03 반복 수 미달 = 기록).
> **게이트 실행**: `20261212T220128Z-4e99025-fzva`(커밋 `4e99025` — 깨끗한 트리) = `CI_VERDICT RESULT: PASS failed_checks=0`. "게이트" 값은 모두 그 run의 `summary.md` · `verdict.json` · `required_tests.json`에서 옮겼다. 같은 커밋의 첫 회차는 W2 하나만 실패했다(모니터 크기 — 제품 결함 아님, §2.1).
> 판정 기준: 원문 §13 Phase 5 품질 게이트 4개 → TEST_PLAN §6.2 REQ-PROC-151~154. **네 행 모두 자동이고 사람 몫이 없다**(PHASE5_PLAN 머리 · D-095). 실행하지 않은 검증은 통과라고 쓰지 않는다(원문 §16-7). 아래 숫자는 실행 출력·측정 기록·BRIEF에서 옮겼고, 줄마다 출처를 붙였다.
> 게이트 밖 사람 몫(독자 IP · 문구 · 아트 · Windows 측정 등)은 §9 "사람 확인 대기"에 모은다. 앞 Phase와 같이 **기준 이름을 지정한 승인**을 받고, 통과로 세지 않는다(D-052 · D-073 · D-092).
> **먼저 밝혀 둘 것**: 원문 목표 "새 월드를 추가할 때 Core 코드 변경이 필요하지 않은지 검증"의 판정 근거는 **G-1(콘텐츠 병합이 `modules/`만 건드림)과 G-3(5번째 월드 `sky_garden`을 Core 변경 없이 꽂음)**이다(§2). **"Phase 5 동안 Core가 바뀌지 않았다"는 사실이 아니다** — Core는 세 번 바뀌었다(0.2.0 · 0.2.1 · 0.2.2, §2.2). 둘은 다른 주장이다(R-α RA-02 · D-103 ②).

## 0. 한눈에

| 항목 | 결과 |
|---|---|
| **Phase 5 게이트 실행** | **`CI_VERDICT RESULT: PASS failed_checks=0`** — `tools/development/run_windowed_gate.sh --phase 5` = `tools/ci/run_ci.sh --phase 5 --windowed --w2 --rehearsal`(MODULE_SYSTEM §10.3 끝 문단), run **`20261212T220128Z-4e99025-fzva`** |
| 테스트 | headless testcase **1,665 실패 0 · skipped 0** · 창 모드 W1 testcase 15 PASS · **필수 계획 테스트 654**(P1 118 + P2 9 + P3 301 + P4 217 + P5 9 — PHASE5_NOTES_S 끝 · NOTES_I 6절) R1 `required=654 missing=0` · R3 = 게이트 summary R3 행(`not_executed=0 failed=0`이어야 PASS) · 단계 시간 C6 2,048.4 s · PR 2,079.7 s · W1 576.0 s · W2 159.8 s(한도 9,900 · 11,000 · 3,000 · 1,500 — 모두 안쪽) · 전체 22:01:28Z → 23:23:03Z(81분) |
| 마지막 main CI(게이트 전) | `20261212T091933Z-d20efe9-533u`(= 태그 `core-v0.2.2`) **`CI_VERDICT RESULT: PASS failed_checks=0`** — testcase 1,650 실패 0 · W1 15 PASS · R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` · CU1 merges=4 · PR1 `worlds_before=4 worlds_after=5 diffs=0` · W2 `shots=48 expected=48 review=0 candidates=48`(기준 그림이 없어 비교 대상 없음)(D-105 · 그 run의 summary.md). P5-M 작업자 끝 CI `20261212T151502Z-3a34ad9-twz8` PASS(testcase 1,656 — D-106) |
| 네 월드 | `adventure_island`(12) · `robo_factory`(10) · `mystery_forest`(10) · `space_adventure`(12) = 스테이지 44. 게이트 모듈 검사 M3·M6 `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157` · M5 `modules=4 dirs=4 errors=0` · S1 44/44. 마지막 main: `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157`(경고 1 = W4 s01 `STAGE_PALETTE_INCONSISTENT` `$.palette.max_functions` — 의도, NOTES_C4 N-C4-1) |
| "Core 변경 불필요" 판정 | G-1·G-1′ = CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=4 pass=4 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=-`(목록 = add 3 + modify 1) · G-3 = PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` — 마지막 main에서 둘 다 PASS(위 줄) |
| Core 쪽 변경 | **세 번** — 0.2.0(동결 전 계획된 Core 업데이트 — D-094) · 0.2.1 PATCH(CD-1~CD-7 — D-101·D-102) · 0.2.2 PATCH(R-α·R-β 지적 — D-103·D-104). 태그 `core-v0.2.0` = `eab0094` · `core-v0.2.1` = `681cb15` · `core-v0.2.2` = `d20efe9`. 0.2.2 뒤 Core 경계 변경 0(§2.2) |
| 모듈 `minimum_core_version` | W1 **0.1.0** · W2 **0.2.1** · W3 **0.2.0** · W4 **0.2.2**(각 `modules/*/manifest.json` — 이 보고서를 쓸 때 직접 읽음) |
| 반박 검토 | R-α important 4 · R-β important 1(+ pre_existing 5 · nit 7) → 단계 6에서 Core PATCH 0.2.2 · 모듈 수정 G-1′ · 시험·도구로 처리(§5 · `PHASE5_REVIEW.md` · D-103~D-105) |
| 자동 대리 점검 | 실제 셸 · 실제 입력으로 W1~W4 끝까지: `all_worlds` 870/870(창 — Queen, D-107 · headless — D-105) · `w4_kbd` 287/287(「변수 만들기」 키보드 — D-105) · 키 이벤트만으로 W4 s07·s12 ★3(F2 시험 — D-104) |
| 성능(M4 참고 — 기준 기기 아님) | 66번 측정 모두 COMPLETED · **예산 넘음 0** · `module_discover_ms` 냉 59.5 ms(4모듈) · 63.8 ms(5모듈) = 벤치 재현 값(제품 로그 아님) · BENCH-03 = 반복 수 미달 3/5 · FPS 판정 무효(§4.4 · D-106) |
| 사람 확인 대기 | §9 — W2 기준 그림 후보 48 · 독자 IP(RB-08) · 문구 톤 · W1 탭 느낌 · 24 px 넘김 막대 · 「연료」 낱말 · 아트 · 창 확인(R-1·R-3 등) · Windows 첫 측정 · Phase 4에서 넘어온 1~22 |
| 증거 | 게이트 증거 ``docs/phase-reports/evidence/P5/20261212T220128Z-4e99025-fzva/`(verdict.json SHA-256 `754d71e72269e03ee8f5696d78f389fa85a9324da36809f4eec5ab4ff8dc231e`)` · 측정 `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md` · 반박 검토 `PHASE5_REVIEW.md` · 작업 메모 `PHASE5_NOTES_*.md` · CHANGELOG `[0.2.0]`·`[0.2.1]`·`[0.2.2]` · 콘텐츠 병합 목록 `tools/ci/check_core_untouched.json` |

## 1. 만든 것 (원문 §13 Phase 5 목표)

| 원문 목표 | 결과 | 상태 |
|---|---|---|
| Robo Factory | `robo_factory` "로보 공장섬 / Robo Factory" — 스테이지 10 · 미션 5 · 학습 범주 loops · problem_solving · NPC 오토·도·레·미 · 해금 = W1 s10 · 완료 컷신 `factory_complete`(모듈 훅 스크립트 — D-100 "훅 스크립트 두 개 = Queen 승인본과 바이트 같음") · 허브 변화(`visible_when`·`hidden_when` — 꺼진 등·멈춘 컨베이어가 미션 뒤 바뀜) · 컨베이어는 보이기만(올라타기 = P6 이후, D-094) | 완료 — `minimum_core_version` 0.2.1 |
| Mystery Forest | `mystery_forest` "신비의 숲섬 / Mystery Forest" — 스테이지 10 · 미션 4 · conditionals · loops · problem_solving · NPC 반디·포리·소리·모스 · 해금 = W2 s09 · 안개(`presentation.fog_radius`) + 안개 속 덫(`fog_reveal` — 버섯 스위치) · 완료 컷신 없음(완료 대사만 — NOTES_I 4절 SCN-07) | 완료 — 0.2.0 |
| Space Adventure | `space_adventure` "별항구 / Space Adventure" — 스테이지 12 · 미션 4 · functions · variables · problem_solving · NPC 노바 선장·셈 + Core 인물 탱글이(`core.npc.tangly.name`) · 해금 = W3 s09 · **마지막 월드**(`completion.finale: true`) → 컷신 `ending` → 끝 화면 → 월드맵 · s12 함께 풀기(`solve_together.npc_id` = 노바 선장 — OD-26, D-093) | 완료 — 0.2.2 |
| 각각 독립 모듈 | 모듈 사이 참조 = 해금 사슬 세 줄뿐(R-α `xref.py` — 다른 모듈의 문장 키·자산 경로·NPC id 참조 0) · MT-006·MT-007 4구성(§2) · 앞 월드가 빠지면 다음 월드 해금 = "충족 간주"(MT-153, MODULE_SYSTEM 정본 그대로) | 완료 |
| 새 월드 추가에 Core 변경이 필요한지 검증 | G-1 add 병합 3(`bde07bb` changed=25 · `e8ce509` 23 · `c11c472` 27) + G-1′ modify 1(`8a2bee0` changed=16) 모두 `modules/` 안(D-100 · D-104) · G-3 리허설 `sky_garden` 4 → 5 diffs=0(D-102 · D-105) · Core 쪽 변경은 동결 규칙대로 따로 보고(§2.2) | 완료 — 판정은 §2 |
| (P5 범위) Core 0.2.0 | 자산 키 38 · 엔딩 흐름·끝 화면 · 힌트 2·3단계 · 함께 풀기 · 안개 · 연결 표시 · 선택 필드 · JSON Schema 내보내기(OD-27 (c) — MT-165) 등 — 이름 목록은 §2.2 | 완료 — 동결 `core-v0.2.0` |
| (P5 범위) 검증 도구 | G-1·G-1′ `check_core_untouched.sh`(두 점 + 세 점 · first-parent — RA-04 고침) · G-3 `plug_rehearsal.py` · CI CU·PR 단계 · 판정 CU1·PR1 · 개념 필수성 탐색 `concept_search.py` · 데이터에서 만든 대리 점검 대본(`w1_full`~`w4_full` · `all_worlds` · `w4_kbd`) | 완료 |

## 2. 품질 게이트 판정 (원문 §13 Phase 5)

> 행 판정 = 게이트 run `fzva` 값(R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` — 아래 기준의 MT-002 · MT-006 · MT-007 · MT-150 · MT-153 · MT-165 · MT-170 · MT-171 · IT-MR-01 · CT-T08 · SCN-07은 모두 필수 계획 테스트라 실행·통과가 R3로 확인됨). "근거" 칸은 게이트 전 기록이다.

| 원문 게이트 | 기준(TEST_PLAN §6.2) | 게이트 결과 | 근거(게이트 전 기록) |
|---|---|---|---|
| 4개 월드 정상 등록 | REQ-PROC-151: `check_modules.sh --all` PASS + loaded 4(MODULE_SYSTEM §9.5) + MT-002 + IT-MR-01 + CT-T01~T08 4개 월드 전부(TEST_PLAN §3.15) | 모듈 M3·M6 `MODULE_VALIDATOR RESULT: PASS modules=4 loaded=4 quarantined=0 disabled=0 errors=0 warnings=1 stages_solved=44 checks=157` · M5 `modules=4 dirs=4 errors=0` · S1 44/44 · R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` · 판정: **통과** | 마지막 main M3 `modules=4 loaded=4 errors=0 warnings=1 stages_solved=44` · S1 44 · CT-T08 행 4 = 출시 4 = 모듈 4 · IT-MR-01 그린 이름표 = 등록 = W1·W2·W3·W4(리허설 5개 = 2쪽) · MT-002 = CLI FULL 조립(리허설에서 5/5) — NOTES_I 2·3절 |
| 모듈 검증 기능 정상 | REQ-PROC-152: MT 164케이스 전부 통과(MT-165 · MT-180~195 포함 — R 게이트로 존재 확인) · 검증 7항목마다 오류 견본 | R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` · C6 testcase 1,665 실패 0 · 시험 `CI_VERDICT RESULT: PASS failed_checks=0` · 판정: **통과** | 7항목 대응은 이 보고서 2.5절 표. 검증 코드 157 그대로(새 필드는 기존 코드로 — D-097 · D-099) · 링크 = 오류(RA-08 → 0.2.2) |
| 모듈 간 독립성 확인 | REQ-PROC-153: MT-006 · MT-007(하나씩 뺀 4구성 — 허용 차이 = 뺀 모듈을 가리키는 해금 대상 없음 경고뿐) | C6 testcase 1,665 실패 0(MT-006 · MT-007 — R3로 실행 확인) · 시험 `CI_VERDICT RESULT: PASS failed_checks=0` · 판정: **통과** | P5-I 실행: 4구성 모두 등록 1 · 다른 모듈 폴더 경로 호출 0 · 허용 경고 3(W1 뺌 → W2 · W2 → W3 · W3 → W4) · 그 밖 글자 그대로 같음(NOTES_I 2절). 변이 V5(W3 `dependencies` = W2)를 둘 다 잡음(9절) |
| 콘텐츠 추가 시 기존 월드 영향 없음 | REQ-PROC-154: MODULE_SYSTEM §10.3 **G-1**(콘텐츠 추가 병합마다) · **G-2**(CI 전체) · **G-3**(`PLUG_REHEARSAL RESULT: PASS`) + MT-170 · MT-171 · 수정 PR은 **G-1′** + 보고서 나열 · 동결 뒤 Core 쪽 변경은 동결 규칙대로 보고 | CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=4 pass=4 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=-` · PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0` · G-2 `CI_VERDICT RESULT: PASS failed_checks=0`(전체 CI) · MT-170 · MT-171 R3로 실행 확인 · 판정: **통과** | 목록 `tools/ci/check_core_untouched.json`: add `bde07bb`·`e8ce509`·`c11c472`(D-099 사유) · modify `8a2bee0`(사유 = W4 개념 필수성 RA-01 · 문구 RB-09 · `minimum_core_version` RA-02 — D-103·D-104). 마지막 main CU1 `PASS merges=4 pass=4 fail=0 … uncovered=- undeclared=-` · PR1 `worlds_before=4 worlds_after=5 diffs=0`. Core 쪽 변경 = §2.2 |

### 2.1 밝혀 둘 것

- **G-1이 증명하는 것은 "콘텐츠 병합이 Core 파일을 건드리지 않았다"까지다.** 동결 Core 0.2.0 위에서 W2는 s01 튜토리얼에서(대리 점검 13/189), W4는 변수 스테이지에서(106/268) 멈췄다. 같은 데이터가 Core PATCH 0.2.1 뒤에야 끝까지 갔다(D-101). 그래서 **세 월드를 플레이 가능하게 추가하는 데에는 Core 변경이 필요했다**(R-α RA-02 · CHANGELOG `[0.2.1]` 바로잡음). 원문 목표의 판정은 "월드를 더하는 길이 Core를 고치지 않는가"를 G-1(병합 범위)과 G-3(Core 변경 0으로 5번째 월드를 꽂고 기존 결과 차이 0)으로 본다.
- **G-3가 보지 않는 경계**: `sky_garden`은 기존 메커닉·L1 블록만 쓴다. 그래서 "새 규칙(새 메커닉·새 블록)이 필요한 월드는 Core MINOR"라는 경계(OD-33)는 시험하지 않는다(MODULE_SYSTEM §10 체크리스트 경계 문단). Phase 5 동안 `core/data/mechanics/mechanics.json` · `core/data/blocks/blocks.json` · `core/domain/coding/block_registry.gd`는 바뀌지 않았다(`git diff ef5a2b6 4e99025` — 이 보고서를 쓸 때 확인). 판정 엔진 `board_simulation.gd`에는 실패 원인 문장 변형(`.bridge_folded` · `.keep`)만 +21줄 더해졌다 — 새 메커닉·블록은 없다.
- **G-3는 실제로 결함을 잡았다** — 다만 둘 다 시험 쪽 가정이었다: ① 4월드 리허설에서 PR1 diffs=1(월드맵 시험이 다섯째 카드를 첫 쪽에서 찾음 — 제품은 쪽 넘김이 맞음, D-100 → P5-I가 시험 고침) ② PR1 diffs=2(P5-M 시험이 실제 모듈 수 4를 박아 둠 — D-106 → 고침). 제품 동작 변화는 아니었다.
- **개념 필수성은 "필수(확인 범위)"로만 쓴다**(Q-C5-5 · D-104). 탐색은 모형(boko_sim — 제품 엔진 아님)으로 했고, 찾은 반례는 모두 제품 엔진으로 다시 돌렸다(NOTES_C5 N-C506). 확인 범위 밖은 미확인이다(§5.1).
- **W4 s12(엔딩 도전)는 함수·논리 없이 풀린다** — 10블록 ★2. 그대로 두고 사실을 적었다(§5.1 · Q-C5-6).
- 창 모드 대리 점검 `all_worlds`의 2번 중 1번 실패는 **대본 밖 입력**이 보상 모달을 닫은 것이었다 — 제품 결함 아님(§4.5 · D-107).
- M4 값은 개발 머신 참고값이다 — 기준 저사양 기기 판정이 아니다.
- **게이트 회차 — 2번(같은 커밋 `4e99025`, 사이에 코드·문서 변경 없음)**:
  - 1회차 `20261212T173537Z-4e99025-g4au`(17:35:37Z → 18:55:51Z): `CI_VERDICT RESULT: FAIL failed_checks=1` — **W2 하나만** 실패. `W2_RESULT: FAIL shots=48 expected=48 review=0 candidates=12` · 크기 문제 36 = 1920×1080 · 2560×1080 · 1920×1200 창이 "1900x920"으로 줄어 찍힘(각 12). 그때 주 모니터가 1920×1080이라 macOS가 그보다 큰 창을 화면 안으로 줄였다 — Phase 5 앞 창 모드 실측(`ac17ae7-90k1` — D-101)과 같은 꼴, **제품 결함 아님**. 나머지는 모두 통과(testcase 1,665 · W1 15 · R1 `required=654 missing=0` · R3 0·0 · CU1 merges=4 PASS · PR1 `worlds_before=4 worlds_after=5 diffs=0` · M3 PASS · G1 `dirty=False`). 1회차 기록은 로컬 `build/ci/`에만 있다(증거 저장 도구가 FAIL run을 거부 — 이 줄이 기록).
  - 사용자 결정(2026-12-13 — "큰 모니터로 전체 재실행"): 주 모니터를 2560×1440으로 바꾸고 게이트 **전체**를 다시 돌림(W2만 따로 돌려 합치지 않음 — 한 run이 PASS여야 함).
  - 2회차 `20261212T220128Z-4e99025-fzva`(22:01:28Z → 23:23:03Z): **PASS failed_checks=0** — 이 보고서의 게이트 값. W2 48/48 · 크기 문제 0.
  - 한도 대조: PR 2,079.7 s는 D-106 3표본 최대(2,006.7 s)보다 3.6 % 길지만 한도 11,000 s 안(19 %).

### 2.2 Core 쪽 변경 목록 (동결 규칙 3·4 — MODULE_SYSTEM §10.3)

Core 경계 = `core/` `presentation/` `localization/` `assets/` `addons/` `project.godot`(동결 규칙 3). 아래 diff 크기는 이 보고서를 쓸 때 `git diff --stat`으로 잰 값이다.

| 판 | 언제 · 병합 | 무엇(이름으로) | 분류 | 월드 추가가 Core를 요구했나 | Core 경계 diff |
|---|---|---|---|---|---|
| **0.2.0**(동결 전 — 계획) | 단계 0~1.5: P5-S `4c94f0b`(계약·스텁) → WA `e70ed6c` → V `3b8b3b8` → E2 `18f97f4` → P `a16496d` → E1 `690c37f` → WB `5631b51` → T `60a8df8` → I0 `d810e76` · 동결 태그 `core-v0.2.0` = `eab0094`(동결 CI `20261211T185317Z-eab0094-i83r` 실패 0 — D-100) | ① 새 Core 자산 키 **38**(공장 9 · 숲 8 · 별항구 9 · NPC 액세서리 6 · 월드 모자 3 · 효과 3) + 생성기·허브 충돌 표 ② 선택 데이터 필드 `hub.state_props[].hidden_when` · `completion.finale` · `solve_together{npc_id}` · `presentation.fog_radius` 그리기 · `presentation.fog_reveal` · `RewardGrant.world_completed`(스키마 버전 그대로) ③ 월드 완료 흐름(GM-8 · T6c) · 끝 화면 `ending` · 월드맵 🎬 고르기 칸 ④ 힌트 2단계 팔레트 빛남 · 3단계 유령 블록 · 함께 풀기 권유(3번 실패 — 저장 시도 기록) · 🤝 칩 ⑤ 안개(안개 보드에만 Core 셰이더 하나 — PERFORMANCE_PLAN 예외, D-098) ⑥ 연결 표시 · 장치·컨베이어 켜짐/꺼짐 = 모양 ⑦ 실패 원인 변형 `.bridge_folded` · `.entity_state.keep` ⑧ Core 문장(목표 칩 `label_key` 범주 · `core.var.fuel` · `core.npc.tangly.name` · 끝 화면·함께 풀기 문장) ⑨ 검증기 새 필드 검증(코드 157 그대로) · 4모듈 해금 사슬 세트 검사 · `presentation` 모르는 키 경고 · `--export-schema`(MT-165) ⑩ I0 통합 고침(안개 → 칸 표시 배선 · 꾸미기 색 불투명 면만 · CT-T05 숫자 칩 셈 등) | 새 기능(D-094 범위) + 통합 고침 | **예 — 계획대로**: 새 섬에 필요한 Core 기능을 먼저 한 번에 넣고 동결한다는 사용자 결정(D-094 ①). 힌트 2·3단계는 W1 데이터가 있는데 안 그려지던 것(결함 성격 — PLAN 부록 C Q-P5-4) | P5 시작 전 `ef5a2b6` → `core-v0.2.0`: 65파일 +4,727 −100 |
| **0.2.1** PATCH(동결 뒤) | P5-F1 병합 `8439da9`(CD-1~CD-6 — 커밋 `a613219` · `6b08f3d`) + Queen 커밋 `681cb15`(CD-7) · 태그 `core-v0.2.1` = `681cb15`(main CI `20261212T020229Z-681cb15-isp2` testcase 1,624 실패 0 · PR1 PASS — D-103) | CD-1 미리 만든 변수가 스테이지를 열 때 프로그램에 안 들어감 · **CD-2 숫자 칩 자리에 식 넣기 — 탭·키보드 길**(전에는 끌기뿐) · CD-3 튜토리얼 코치 구멍이 팔레트 넘김 밖에 뚫림(W2 s01) · CD-4 「변수 만들기」 54 px → 64 · CD-5 끝 화면(xx·큰 글자 1411 px)·보상 제목 줄 넘침 · CD-6 미션 패널 보상 줄이 넘김 밖(UX-A08 4월드) · CD-7 끝 화면 연출 끝내기가 별 Tween을 안 멈춤(시간 경쟁) | **이전 Phase Core 결함 — 새 월드·새 조건이 처음 드러냄** = CD-1·2·3·4·6 · CD-5 보상 제목 줄 / **Phase 5 Core 0.2.0 결함(동결 뒤 발견)** = CD-5 끝 화면 부분 · CD-7(CHANGELOG `[0.2.1]` 바로잡음 — RA-07) | **예** — 0.2.0에서 W2·W4가 GUI로 끝까지 안 풀림(D-101). CD-2는 정본에 새 입력 길을 더한 것(CODING_ENGINE v0.4.8 §3.3 · UI_UX_SPEC §5.11 — RA-02) | `core-v0.2.0` → `core-v0.2.1`: 16파일 +404 −32(R-α B표와 같음 — 보고 안 된 Core 변경 0) |
| **0.2.2** PATCH | 단계 6 P5-F2 병합 `2ff1a83` · 태그 `core-v0.2.2` = `d20efe9`(main CI 533u PASS — D-105. `2ff1a83`..`d20efe9` Core 경계 변경 0) | RB-01 머리줄 도구(「변수 만들기」·⋯) Tab 정지점 · 팔레트 ↑↓ 꺼진 타일도 → **키보드만으로 W4 s07·s12 ★3** · Q-F2-5 ↑↓ 맨 위 = 🚩 시작 발판(빈 main으로 돌아가는 키보드 길) · RB-02 알약 키보드 고르기·빼기 · **D-103 ③ 칩 삽입 대상은 "골라진 동안"만**(0.2.1이 만든 W1 동작 변화 정리) · 말풍선 Shift+Tab = 팔레트로 · RA-06 보상 화면 건너뛰기 별 Tween · RA-08 검증기 링크 = 오류 · RB-06 고른 칩·넣은 블록 자동 넘김 + 넘김 막대 24 px · RB-08 버섯 갓·월드 모자 흰 점 없앰(독자 IP) · Q-F2-3 이름 고르기 칸 키 · RB-09 Core 문장 셋 | 항목마다 CHANGELOG `[0.2.2]`(이전 Phase 결함 / Phase 5 0.2.0 결함 / 0.2.1 동작 정리) | **W4에는 예** — 0.2.1까지는 s07·s12(엔딩 스테이지)를 키보드만으로 못 풂(RB-01 — UX-H09). 나머지는 기존 결함·IP 위험·문구 | `core-v0.2.1` → `core-v0.2.2`: 21파일 +603 −64 |
| 0.2.2 뒤 | `d20efe9` → `4e99025`(= 게이트 커밋) | 없음 | — | — | **0**(빈 출력 — 게이트 뒤 다시 확인) |

- **게이트 주장과의 관계**: ① 콘텐츠 병합 4개는 모두 `modules/` 안이다(G-1·G-1′ — 세 점과 두 점 `M^1..M` 둘 다, RA-04 뒤 도구로 다시 확인 — D-105). ② 예제 월드 `sky_garden`은 **Core 변경 0으로** 꽂혀 기존 4월드의 모듈 보고·시험 결과 차이가 0이다(G-3). ③ 그러나 W2~W4를 끝까지 플레이할 수 있게 하는 데에는 0.2.1·0.2.2가 필요했다 — 그 판을 모듈 `minimum_core_version`에 적었다(2.4절). 사용자 결정 D-094가 정한 "Core 0.2.0으로 먼저 넣고 동결 → 데이터만"이라는 길에서, 동결 뒤 PATCH 두 번은 계획 밖이다.
- **W1 모듈 데이터는 Phase 5 동안 바뀌지 않았다**: `git diff ef5a2b6 4e99025 -- modules/adventure_island` = 빈 출력(이 보고서를 쓸 때 확인). 그러나 Core가 바뀌어 W1 플레이어가 보는 동작은 바뀌었다 → §2.3.

**동결 뒤 `tests/` `tools/` `docs/` 변경(동결 규칙 4 — 전부 나열)** — first-parent 병합·커밋마다(`git diff --name-only M^1 M` 최상위 폴더별 파일 수, 이 보고서를 쓸 때 셈):

| 커밋 | 무엇 | tests | tools | docs(+ CHANGELOG) |
|---|---|---|---|---|
| `4a9795f` · `191d36a` · `ec71a0c` · `58179c0` | 콘텐츠 병합 목록 줄(add ×3 · modify ×1) | — | ci 1씩 | — |
| `fac7e1d` | 콘텐츠 짝 문서 W2~W4 · 시뮬레이터 · 메모 C2·C3·C4·CQ | — | — | 23 |
| `851f4bd` P5-D | 대리 점검 대본 데이터 구동 · 검출기 ⑥⑦ | — | development 7 | 1 |
| `fb063e7` P5-I | 원형 재실행 · 독립성 4구성 · SCN-07 · `content_rules.json` W2~W4 | 25 | — | 2 |
| `8439da9` P5-F1(0.2.1) | CD-1~CD-6 시험 | 17 | — | 5 + CHANGELOG |
| `681cb15`(CD-7) | 결정적 시험 | 1 | — | 3 + CHANGELOG |
| `2ff1a83` P5-F2(0.2.2) | 키보드·칩·링크·버섯 갓 시험 | 13 | — | 5 + CHANGELOG |
| `af67d9b` P5-C5 가지 B | `concept_search.py` · 확인 범위 표 · GAME_DESIGN v0.4.9 | — | development 3 | 7 |
| `d20efe9` P5-I2 | 판별력 시험 · 대본 탭 길·키보드 갈래 · G-1 도구 두 점·first-parent | 10 | ci 1 · development 5 | 2 |
| `3477d50` P5-M | 측정 장면·견본·런처 · CI 한도 | 66 | ci 1 · development 2 · performance 1 | 21 |
| `485a51d` | CI 한도(`run_tests.sh` · `plug_rehearsal.py` 9900 — Queen) · 정본 | — | ci 2 | 5 |
| `939c44c` P5-RF | 포커스 잃음 재현 시험 · 대본 막음 | 3 | development 4 | 1 |
| `ac17ae7` · `8b4ef46` · `8e18d65` · `11a0adc` · `b5ffee6` · `4e99025` | Queen 기록 · 브리프 · 정본 | — | — | 3 · 3 · 4 · 2 · 4 · 2 |

- 합계(`core-v0.2.0` → `4e99025`): `tests/`·`tools/` 150파일 · `docs/`·`CHANGELOG.md` 66파일. 폴더별(추가 A / 수정 M): tests/performance A 60 · M 6 · tests/integration/ui A 16 · M 9 · tests/unit/presentation A 6 · tests/unit/tools M 5 · tests/support A 4 · M 3 · tests/module A 2 · M 3 · tests/scenario A 2 · M 2 · 그 밖 tests 9 · tools/development A 5 · M 10 · tools/ci M 5 · tools/performance A 1. 파일 이름 목록은 `git diff --name-status core-v0.2.0 <게이트 커밋> -- tests tools docs`.

### 2.3 W1(기존 월드)에 보이는 동작 변화 — R-α RA-03 · R-β RB-07(important)

W1 데이터는 그대로다. 아래는 **Core 판이 바뀌어** W1 플레이어에게 달라진 것이다.

| Core 판 | W1에서 달라진 것 | 근거 |
|---|---|---|
| 0.2.0 | 힌트 2단계(팔레트 빛남) · 3단계(유령 블록 "따라 넣기")가 그려진다 — W1 힌트 데이터는 전부터 있었으나 화면에 안 그려졌다 | PLAN 부록 C Q-P5-4 · CHANGELOG `[0.2.0]` |
| 0.2.0 | 장치·컨베이어 켜짐/꺼짐이 색이 아니라 **모양**(솟은 등 + 빛 고리 / 납작한 단추) | D-099(“P5에서 고친 기존 결함 — W1 장치 포함”) |
| 0.2.0 | 스위치 → 받는 엔티티 **연결 표시**(점선 + 화살촉)가 W1 s07·s11에도 보인다 | D-099 Q-I0-1 |
| 0.2.1 → 0.2.2 | **칩 탭 자리**: 0.2.1은 숫자 칩을 건드리고 Esc로 닫기만 해도 다음 탭이 그 칩 문장 뒤에 들어갔다(전에는 끝). 0.2.2에서 "칩 자리는 골라진 동안만" — 값 블록 없이 닫으면 칩을 열기 전 자리로(W1 탭 자리 = 0.2.0과 같음 — D-104). **남은 차이**: 말풍선이 열린 채 팔레트 타일을 누르면 0.2.0은 닫기만 했고, 0.2.1부터는 닫고 그 타일을 넣는다(한 번 = 넣기 — 0.2.2에서 넣는 자리 = 칩을 열기 전 자리) | REVIEW RA-03 ② · CHANGELOG `[0.2.2]` Changed · UI_UX_SPEC v0.4.16 §5.2 |
| 0.2.1 | 튜토리얼 코치 구멍 = 대상의 보이는 사각형(가려지면 그 넘김 칸) — 모든 코치 대상 | REVIEW B표 · CD-3 |
| 0.2.1 | 레벨이 오를 때 보상 제목 줄 = 흐름 줄 · 미션 패널 보상·배우는 것 = 늘 보이는 칸 | CD-5 · CD-6 |
| 0.2.2 | 키보드: 머리줄 도구(기록하기·↶·↷·⋯)가 Tab 정지점 · 팔레트 ↑↓가 꺼진 타일도 고름(Enter = 이유 말풍선) · ↑↓ 맨 위 = 🚩 시작 발판 · Enter = 칩 차례 첫 칩 · 이름 고르기 칸 화살표 | CHANGELOG `[0.2.2]` |
| 0.2.2 | 보상 화면 건너뛰기 때 별이 바로 멈춤 · 프로그램 영역 넘김 막대 24 px · 고른 칩·넣은 블록 자동 넘김 | 〃 |

- 회귀 시험: W1 꼴 팔레트로 "칩 열기 → Esc → 탭 = 끝" · "말풍선 열린 채 문장 타일 = 원래 자리"(`test_p5_f2_chip_keyboard.gd` ① — 0.2.1 꼴 변이 D103a·D103b 잡힘, NOTES_F2 4절).
- 아이에게 자연스러운지는 사람 확인(9절).

### 2.4 모듈별 `minimum_core_version` (각 `manifest.json` — 이 보고서를 쓸 때 직접 읽음)

| 모듈 | `minimum_core_version` | `module_version` | 까닭 |
|---|---|---|---|
| `adventure_island` | **0.1.0** | 1.0.0 | Phase 4 그대로(데이터 변경 0) |
| `robo_factory` | **0.2.1** | 1.0.1 | 0.2.0에서는 s01 튜토리얼에서 막힘(CD-3 — D-101 13/189) |
| `mystery_forest` | **0.2.0** | 1.0.1 | 0.2.0에서 끝까지 됨(W3 s08 개념 고침으로 판 올림) |
| `space_adventure` | **0.2.2** | 1.0.1 | 0.2.1까지는 s07·s12를 키보드만으로 못 풂(RB-01) |

근거: D-103 ② · D-104 · NOTES_C5 9절 · G-1′ `8a2bee0`. 검증기 `VERSION_CORE_TOO_OLD` 갈래 그대로 통과(Core 0.2.2 위 FULL PASS — NOTES_C5 9절).

### 2.5 REQ-PROC-152 ③ 검증 7항목 ↔ 오류 견본

| MODULE_SYSTEM §3.3 항목 | 견본 폴더(`tests/fixtures/modules/`) | 시험 파일(`tests/module/`) |
|---|---|---|
| Manifest | `manifest_cases` | `test_manifest_errors.gd` |
| 필수 리소스 | `resources_missing` | `test_missing_resources.gd` |
| 씬 참조 | `scenes_bad` | `test_security.gd` 등 |
| Stage ID 중복 | `dup_module` | `test_duplicate_ids.gd` |
| 의존성 | `deps` | `test_dependency_errors.gd` |
| Core 버전 | `version_cases` | `test_version_mismatch.gd` |
| 데이터 구조 | `structure_cases` | `test_stage_structure.gd` |

- 착수 조사는 이 대응을 판정하는 도구가 없다고 적었다(SURVEY_TESTS 152 ③ · E-14 "ID 없는 시험 또는 보고서 대응표"). **Queen 확인(2026-12-13)**: 시험은 표 구동이고, 각 사례 표가 그 항목의 오류 코드를 기대한다 — `manifest_cases.json`(15 코드: `MANIFEST_*` · `JSON_*` · `ID_BAD_MODULE_ID` 등) · `resource_cases.json`(6: `REF_FILE_NOT_FOUND` · `REF_RESOURCE_NOT_FOUND` · `REF_MARKER_*` 등) · `test_security.gd`(`scenes_bad` — `REF_ENTRY_SCENE_FAILED` · `HOOK_LOAD_FAILED` 등) · `duplicate_cases.json`(7: `ID_DUPLICATE_*`) · `dependency_cases.json`(11: `DEP_*`) · `version_cases.json`(6: `VERSION_CORE_TOO_OLD` · `VERSION_CORE_MAJOR_MISMATCH` 등) · `stage_cases.json`(16: `STAGE_*`). 이 대응을 자동으로 판정하는 도구는 여전히 없다(E-14).

## 3. 변형 실행 (TEST_PLAN §5.7)

### 3.1 Phase 4가 남긴 변형의 원형 재실행(VR-4 — P5-I, NOTES_I 2절)

| ID | P4 변형 입력 | 원형 입력(P5) | P5-I 실행에서 본 값 | 게이트 |
|---|---|---|---|---|
| MT-002 | W1 + 견본, F1 끔 | 실제 4 + 리허설 루트 · CLI `--all --profile full` 조립 | (리허설) modules 5 · loaded 5 · solved 46 · 경고 1 | C6 — `CI_VERDICT RESULT: PASS failed_checks=0` |
| MT-006 | 메모리 견본 4 | 실제 4 · 기록 출처 | 4구성 등록 1 · 다른 폴더 경로 호출 0 | 〃 |
| MT-007 | 메모리 견본 4 | 실제 4에서 하나씩 뺀 4구성(변형은 ID 없는 엄격 보조로 남김) | 허용 경고 3뿐 | 〃 |
| MT-150 | W1 + 견본 | 실제 4 + 깨진 견본 | loaded = 출시 4 · 깨진 견본 격리 | 〃 |
| RW-T16 · IT-SM-08 | 견본 W2 | 실제 W2 + 실제 사슬 | W2 ← W1 s10 · W3 ← W2 s09 · W4 ← W3 s09 · 다음 칸 locked | 〃 |
| IT-MR-01(숨은 몫) | W1 하나 | 실제 4 · 쪽마다 그린 이름표 | 등록 = 그림 = W1~W4 | 〃 |
| IT-MR-02 · 03 · LK-T04 | 견본 W2 | 실제 W2 | 허브 = W2 `entry_scene` · NPC 마커 4 · 10회 node 531 · 고아 0 | 〃 |
| SCN-04◐ | "W2 열림" 견본 카드 | 실제 W2 카드 | 12 스테이지 · W3·W4 locked | C6 + W1 창 짝 — testcase 15 PASS |
| CT-T07 · CT-T08 | 견본 대체 루트 · W1 행 | 실제 W1~W4 · 출시 4 | 해금 대조 7 · 행 4 = 출시 4 = 모듈 4 | C6 |
| UX-A10(숨은 몫) | W1 12 | 44 스테이지 × 해상도 17 | 판정 544 실패 0 · 한 변 8 초과 10판 = 보고 줄(§9) | C6 |
| UX-A08(숨은 몫) | W1 12 | 44 스테이지 | 처음 실패 68줄(= CD-6) → 0.2.1 뒤 0줄(NOTES_F1 4절) | C6 |
| SCN-05(숨은 몫) | W1 주제 5 | 원문 주제 19(W1 5 · W2 4 · W3 5 · W4 5) | 44 = 44 | C6 |

- 새 계획 ID **SCN-07** `test_w2_w4_full_autoplay`(W2~W4 처음부터 끝까지 — headless, D-102 Q-I-1): W2 184 s · W3 141 s · W4 232 s · 막힘 0 · ERROR 0(NOTES_I 4절).

### 3.2 Phase 5가 남긴 변형

- P5 메모에서 "원형 = 뒤 Phase"로 남긴 새 변형 기록은 찾지 못했다. 남은 견본: `p4_w2/sample_w2`(지우지 않음 — Q-I-2 · D-103. 실제 W2가 있으면 루트에서 뺌) · MT-007 엄격 보조(메모리 견본) · 벤치 지도 견본 4(`perf_map_a~d` — 측정 전용).

## 4. 자동 대리 점검 · 그림 확인 · 측정

### 4.1 자동 대리 점검(AUTO-P4-01 — 대본을 월드 데이터에서 만듦, P5-D)

| 언제 · Core | 실행 | 결과 | 근거 |
|---|---|---|---|
| 0.2.0(동결) headless | `w1_full` · `w3_full` | 209/209 · 179/179 PASS | D-101 |
| 0.2.0 headless | `w2_full` · `w4_full` | **13/189 · 106/268에서 멈춤** = Core 결함 CD-1~CD-4(콘텐츠 결함 0) | D-101 |
| 0.2.1 headless | `w2_full` · `w4_full` · `all_worlds` | 189/189 · 268/268 · 839/839(우회 없음 — 끌기 표시 5) | D-102 · NOTES_F1 5절 |
| 0.2.2 headless | `all_worlds` · `w2_full` · `w3_full` · `w4_full` · `w4_kbd` | 모두 우회 없이 PASS(`all_worlds` 870/870 · `w4_kbd` 287/287 — 「변수 만들기」를 키보드로) | D-105 · NOTES_I2 |
| 0.2.2 창 1920×1080 | `w2_full` · `w3_full` · `w4_full`(시연) | PASS(crash · log_error · stuck · not_found · blank · mismatch · ux 모두 0) | NOTES_M 6절 |
| 0.2.2 창 | `all_worlds` | 1번째 FAIL(`w1_s06_run` 별 0) · 2번째 PASS 870/870 → 원인 = 대본 밖 입력(§4.5) | NOTES_M 6절 · D-107 |
| 0.2.2 창(P5-RF 가지, Queen) | `all_worlds` | `AUTO_P4_01_VERDICT RESULT: PASS` 870/870 · 포커스 변화 4 · 대본 밖 입력 0 | D-107 |
| 0.2.2 키 이벤트만(시험) | W4 s05 · s06 · s07 · s12 | ★3 — s05 키 125 · s06 180 · s07 204 · s12 439(지금 시험 차례 = 함수 먼저 → 🚩 시작 발판 → main, Q-F2-5 · 바꾸기 전 차례는 435) · 마우스 0 | NOTES_F2 4절 · D-104 |

- 검출기 판별력: P5-D 제품 고장 7/7 + 관찰 고장 3/3 잡힘(NOTES_D 6절) · I2 변이(월드맵 카드 별 · 끝 화면 섬 수 · 함께 풀기 · 유령 상한 · 연결 그리기)가 모두 잡힘(NOTES_I2 2절) · RF 변이 3/3(NOTES_RF 5절).
- 대본이 보지 않는 것: 컷신 안 내용 · 안개 칸 그림 · 끝 화면 연출(NOTES_D 6절 끝) · 함께 풀기 권유(★3 한 번에 깨는 대본 — 시험이 봄).

### 4.2 W2 화면 순회(기준 그림)

- 마지막 main 533u · 게이트 fzva 모두 `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48`(대표 6화면 main_menu · world_map · puzzle_ready · puzzle_failed · reward · settings × 해상도 4 × 언어 2). 게이트 2회차 fzva: `W2_RESULT: PASS shots=48 expected=48 review=0 candidates=48 waiting=none missing=none` · 크기 문제 0(주 모니터 2560×1440).
- **기준 그림이 아직 없다** — Phase 4 후보도 승인 전이다(D-092). 그래서 차이 비교 대상이 없고, 48장 모두 **사람 승인 대기 후보**다. 자동 실패가 아니다.
- 순회의 퍼즐 화면은 첫 월드 첫 스테이지에 묶여 있고 끝 화면이 없다(O-2 `ui_tour.gd` 데이터 구동 — F1·F2 모두 건너뜀, NOTES_D 5절 · NOTES_F1 1절). 새 세 월드의 퍼즐·허브 화면은 기준 그림 후보에 없다 — 대리 점검 ⑦과 시연 그림이 대신 봤다.
- **모니터 조건**: 주 모니터가 1920×1080이면 큰 해상도 3종(1920×1080 · 2560×1080 · 1920×1200)이 1900×920으로 줄어 W2가 FAIL한다 — 창 모드 실측 `20261211T221021Z-ac17ae7-90k1`(D-101)과 **게이트 1회차 g4au**(§2.1). 533u와 게이트 2회차 fzva는 2560×1440 주 모니터에서 48/48. W1(UX-A03)은 모니터보다 큰 목표를 비례로 줄여 재므로 모니터에 묶이지 않는다. → 게이트 W2는 2560×1440 이상 주 모니터에서 돌린다(실행 조건 — 제품 결함 아님).

### 4.3 시연 그림 13장(P5-M이 13장 모두 열어 봄 — NOTES_M 6절 · Queen이 02·05·10·11·12를 다시 열어 봄(2026-12-13) · `build/evidence/P5/demo/`, git 무시 — 로컬)

- W2·W3·W4 허브 첫 진입 · 미션 뒤 · 월드 완료 뒤(`hidden_when`으로 꺼진 등·멈춘 컨베이어가 숨음) · W4 컷신 → 끝 화면(별 3 · 132 · 섬 4 / 4) · 섬 4개 지도(모두 ✓) · 섬 8개 지도(벤치).
- 관찰: ① `10_w4_complete_cutscene` = 컷신 시작 무렵이라 3D 장면이 거의 안 보인다(Queen도 확인 — 남색 하늘 + 자막 첫 줄) ② `09_w4_hub_after_world_complete` = 이 카메라에서는 W4 전후 차이가 작다. → 연출 느낌은 사람 확인(9절).
- Queen이 더 본 것(결함 판정 아님 — 사람 확인으로 넘김): ③ `02_w3_hub_first_entry` 영어 안내 줄 **"Find a friend with !"** — "!"는 NPC 머리 위 표식을 뜻하는 Phase 4 Core 문장(`core.ui.hub.find_npc`, ko "! 표시 친구를 찾아봐")인데 영어로는 낱말이 빠진 것처럼 읽힌다 → §9-3 ④ 같은 그림의 **숲섬 허브 큰 버섯 소품(붉은 갓 + 흰 점)** — RB-08 0.2.2 고침은 NPC 포리·소리 갓만 바꿨다 → §9-1 ⑤ `11_w4_ending`(별 3 · 132 · 섬 4 / 4) · `12_world_map_4_islands`(36 + 30 + 30 + 36 = 132, 네 섬 모두 ✓)는 기록과 같다.

### 4.4 측정(실측 M4, 기준 기기 아님 — 참고, `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md` · D-106)

| 항목 | 값(창 1920×1080 중앙값) | 예산 | 넘음 |
|---|---|---|---|
| `world_enter_ms` 첫 진입 · 교차 진입(월드별) | 917.3 ~ 961.3 · 858.8 ~ 873.6 ms | ≤ 3000 | 없음 |
| `stage_enter_ms`(큰·작은 보드) | 최대 1,093.6 ms(W4 s01) | ≤ 1500 | 없음 |
| `stage_exit_ms` | 최대 1,105.4 ms | ≤ 2000 | 없음 |
| 덮개 밖 > 100 ms 프레임 | 0 / 410 전환 | 0 | 없음 |
| PT-01 정확 검사 | 앞 월드 캐시 0/60(검사 경로 = 전환마다 1개 — 얇은 검사) · Core 재로드 0/410 · 진입 실패 0/410 | — | — |
| `module_discover_ms` 냉 | 59.5 ms(4모듈) · 63.8 ms(5모듈 — 리허설) | ≤ 300 | 없음 |
| 안개 셰이더 첫 진입 최대 프레임 | 354.3 ms — 안개 없는 첫 진입 284.8 ~ 361.2 ms와 같은 범위 · 덮개 밖 0 | — | — |
| BENCH-03 섬 8개 | Compact 4개/쪽 · Regular 6개/쪽 · SC-MAP 예산 대조 넘음 0 · **창 3회 = 반복 수 미달 3/5 + fps 편차 16.1 · 19.9 % → FPS 판정 무효** | — | — |
| RSS 최대 | 386 MiB | ≤ 600 | 없음 |

- 66번 모두 빌드 `9b62ee1` `git_dirty=false` · MC-1 · MC-2 66/66 · SKIPPED · TIMEOUT 0 · 측정 중 화면 잠김 0.
- **`module_discover_ms`는 제품 계측이 아니다**: 제품은 BokoLog `module.discover_ms`를 내지 않는다. 이 값은 벤치가 제품 조립(`CompositionRoot.build`)을 다시 만들어 잰 재현 값이다. 제품 로그 한 줄 = Phase 6 Core 후보(MODULE_SYSTEM v0.7.16 §11.1 · D-106).
- Windows 벤치 zip `BoKo_bench_windows_9b62ee1.zip`(44,078,930 B · SHA-256 `e73c315abf079c544d07ad7c8629c7ca40457201f8e1c928ef258c651cebd14e`) — PowerShell 없는 Mac에서 만듦, **첫 Windows 실행이 `-Plan p5`의 첫 시험**(측정 기록 6절).
- 원문 §10 목표 대비 판정은 모두 "판정 불가(기준 기기 아님)". P5 게이트에 성능 달성 항목은 없다(PERFORMANCE_PLAN §10.1).

### 4.5 창 모드 간헐 실패 — 원인 = 대본 밖 입력(P5-RF · D-107)

- 증상: 창 `all_worlds` 2번 중 1번 `w1_s06_run` 보상 별 want 3 got 0 · 코인·XP "no grant"(NOTES_M 6절).
- 원인: 보상 모달이 열린 뒤 **대본이 보내지 않은 입력**(창 포커스가 나갔다 들어오며 들어온 「다시 하기」 클릭 또는 Esc·Backspace)이 보상을 닫음(`RewardScreen._close_and_dismiss` → `dismiss_result` T9). 포커스 잃음·되찾음만으로는 보상이 그대로였다(headless 재현 `tests/integration/ui/test_reward_focus_loss.gd` 6건 — 늘 도는 회귀 시험).
- **제품 결함 아님 · Core 0.2.3 불필요**(D-107). 대책 = 대본만: 대본 입력에 표식, 점검 노드가 표식 없는 입력을 먹고 `external_input` · `focus` 사건으로 기록. 판정 뜻은 그대로.
- 남는 한계(N-RF-01): 눌린 상태로 묻는 이동 키 · 실행 중 포커스 잃음 자동 멈춤은 막지 않는다. 참고: Backspace도 `ui_back`이라 보상 화면에서 Esc처럼 닫는다(결정 없음).

## 5. 반박 검토와 수정

| 무엇 | 찾은 것 | 처리 |
|---|---|---|
| 단계 1.5 통합(P5-I0) | Core 몫 19건 + `fog_reveal` · 3월드 미리 합치기 실패 0 | 반영 · 변이 22/22 → Core 0.2.0(D-099) |
| 단계 3 대리 점검(P5-D, 실제 셸) | CD-1~CD-4 — W2·W4를 GUI로 끝까지 못 감 | Core PATCH 0.2.1(D-101) |
| 창 모드 CI(`ac17ae7-90k1`) | CD-5 끝 화면 xx·큰 글자 1411 px(UX-A03 33건) | 0.2.1 |
| 4월드 원형 UX-A08(P5-I) | CD-I-1 = CD-6 미션 패널 보상 줄 | 0.2.1(D-102 Q-I-3) |
| 병합 뒤 main CI(`8439da9-3s2s`) | CD-7 끝 화면 별 Tween 시간 경쟁 | 0.2.1 + 결정적 시험(고친 줄을 되돌리면 실패 — D-102) |
| R-α 정직성·콘텐츠·보안·독립성(기준 `681cb15`) | important 4: **RA-01** W4 s04·s08·s09·s10·s11이 개념 없이 풀림 · **RA-02** "Core 변경 불필요" 문구가 사실과 다름 · **RA-03** CD-2가 W1 편집 동작을 바꿈(보고 안 됨) · **RA-04** G-1 도구가 병합 커밋 안 Core 변경(evil merge)을 못 봄 / pre_existing 2(RA-06 보상 건너뛰기 · RA-08 링크) / nit 2 · 보고 안 된 Core 변경 0 · 세 콘텐츠 병합은 두 점으로 봐도 `modules/`만 | RA-01 → G-1′ `8a2bee0`(넓힌 탐색이 W4 s02·s03·s06 · W3 s08도 찾음 → **9 스테이지** 팔레트·`block_limits`만 좁힘, 보드·기준 해답·par·별 기준·학습 목표 그대로 — D-104) · RA-02 → 2.2절 · `minimum_core_version` · RA-03 → 0.2.2 칩 수명 · RA-04 → 도구 두 점 + first-parent(D-105) · RA-05·06·08 → 0.2.2 |
| R-β 화면·흐름·판별력·IP | important 1: **RB-01** W4 s07·s12(엔딩)를 키보드만으로 못 풂 / pre_existing 3(RB-02 알약 · RB-03 카드 별 판별력 · RB-06 긴 프로그램 넘김) / nit 5(RB-04·05 판별력 · RB-07 W1 탭 자리 · RB-08 IP · RB-09 문구) · 변이 30 중 22 잡힘 · 8 살아남음 | RB-01·02·06·08·09 → 0.2.2 · RB-03·04·05 → I2 시험(살아남은 변이 모두 잡힘) · C2c → F2 시험 · RB-08 나머지 · RB-07 체감 → §9 |
| G-3 리허설 | PR1 diffs=1(D-100) · diffs=2(D-106) — 둘 다 시험 가정 | 시험 고침(제품 변화 아님) |
| 창 간헐 실패 | 대본 밖 입력(§4.5) | 대본 막음 · 재현 시험(D-107) |

### 5.1 개념 필수성 — 확인 범위(Q-C5-5 꼴 · NOTES_C5 7절 · 짝 문서 확인 범위 표)

- 방법: 반례 가족(손 남발 · 숫자 고정 반복 · 함수 = 길 조각 · 덫 두 번 누르기)을 문법으로 넣은 `concept_search.py` — W2~W4 32 스테이지 44줄, 벽시계 약 50분(jobs 2). 끝나지 않은 줄은 INCOMPLETE와 도달 크기를 그대로 적었다.
- **필수 — `max_blocks`까지 전수**: W2 s01~s10 반복 · s06 중첩 반복 · W3 s01·s02·s04·s08 등 · W4 s01(우주 분석) · s02 · s03 · s05 · **s06(변수 + 더하기 — REQ-WORLD-015 (c) "연료 계산", 대체 사유 없음 — D-098)** · s07.
- **필수(확인 범위)**: W4 s04 함수(전수 ≤ 5 · 맨 위 문장 ≤ 6) · s08 세는 변수 + 비교(≤ 5 · 함수 가족 INCOMPLETE) · s09 비교(≤ 3 · 함수 가족 INCOMPLETE) · s10 그리고(≤ 6) · s11 또는·아니다(≤ 5) · W3 만약 여러 줄 — 그 범위 위는 미확인.
- **확인 범위만(필수라고 쓰지 않음)**: W2 s10 `계속 반복` = 전수 ≤ 10 없음, 11~14 미확인(R-α는 ≤ 9 + 구조 논증) · W3 s10 만약 = 전수 ≤ 6 없음(그 위 미확인) · W3 덫 "두 번 눌러 이기기" = 블록 5개(s07·s10은 4)까지 없음(D-100).
- 설계상 필수 아님: W2 s08 `계속 반복`(N번 반복만으로 8블록 ★★ — `계속 반복`은 ★★★ 길, 짝 문서).
- **W4 s12(엔딩 도전 — 짝 문서 "주장 없음")**: 함수·논리 없이 풀린다 — 탐색이 17블록 ★2 반례를 찾았고, 손으로 만든 `v1 ← 6; 반복5{반복(v1){앞으로; 손}; 오른쪽; v1 ← v1 − 1}` **10블록 ★2**(par 16보다 짧음 · 명령 45 > 35라 ★2). 이 보드에는 손을 쓰면 안 되는 칸이 없어 par의 `만약 (아이템? 또는 막혔나?)`도, 한 곳에서만 부르는 함수도 필요 없다(함수를 펴 넣으면 14블록). **결정 = 그대로 둠**, 사실을 W4 짝 문서 4.12 · 5.2.1절과 GAME_DESIGN §5.1-4 · §5.6에 적음, **Phase 6 콘텐츠 후보**(덫 칸 + 한도로 다시 만들기 — par·기준 해답 다시 계산). 근거: NOTES_C5 4.1절 표 · 13절 Q-C5-6 · 14절 · D-104.

## 6. Mock(테스트 대역)과 실제 기능의 구분 (원문 §16-6)

| 영역 | 실제 | 대역 |
|---|---|---|
| 게이트 시험 | 실제 셸 · 실제 4모듈 · 실제 평가 사슬 · 실제 검증기·CLI · 실제 입력 경로(`Viewport.push_input`) | TestServices(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink) |
| G-3 리허설 | 임시 작업 트리에 문서 예제 `docs/module-system/examples/sky_garden/`를 `modules/sky_garden/`로 꽂고 import · 검증 · 시험 전체 | `sky_garden`은 **예제(출시 월드 아님)** · 작업 트리는 끝나면 지움 |
| 독립성 MT-006·007 | 실제 4모듈 · `RecordingResModuleSource`(제품 읽기 그대로 + 경로 기록) | 엄격 보조 = 메모리 견본(ID 없음) |
| 모듈 오류 시험 | 제품 검증기 · CLI 하위 프로세스 | 견본 폴더 7종(2.5절) 등 · `InMemoryModuleSource` |
| W2 견본 | — | `sample_w2`(P4 `p4_w2/robo_factory`에서 ID 분리 — 실제 W2가 있으면 루트에서 뺌) · 가짜 W2~W4(`make_stub_worlds.py` — 콘텐츠 전 리허설 전용, 커밋 안 함) |
| SCN-07 · SCN-05 | 실제 셸 · 실제 W2~W4 데이터 · 실제 화면 흐름 | 프로그램은 **편집 연산**(`ProgramFill`)으로 넣음 — 입력 길 판정 아님(입력 길은 대리 점검·키보드 시험) |
| 자동 대리 점검 | 실제 셸 · 실제 마우스·키 입력 · 월드 데이터에서 만든 대본 | 시작 저장만 준비(앞 월드 끝낸 저장) |
| 개념 필수성 탐색 | 찾은 반례·기준 해답은 제품 엔진(`run_reference_solutions.gd`)으로 확인 | 탐색 판정 = 모형 boko_sim(속도 — N-C506) |
| 측정 | 공식 4.7.2 릴리스 템플릿 벤치 빌드 · 실제 4모듈 | 리허설 `sky_garden` 사본 · 지도 견본 4(`perf_map_a~d`) · `module_discover_ms` = 벤치 재현 · 썸네일 = 벤치가 쥠(제품은 안 그림 — N-5M-03) · M4 = 참고값 |

## 7. 미구현·미룸 (숨기지 않고 적는다)

| 항목 | 언제 | 결정·근거 |
|---|---|---|
| 허브 놀이 요소: 로보 공장 컨베이어 올라타기(P5는 보이기만) · 별항구 낮은 중력 · 실시간 칠판 | P6 이후 | D-094 ② · NOTES_C2 N-C208 · NOTES_C4 N-C4-11 |
| `tile_style` 무늬 | P6 | D-095 Q-P5-16 |
| `core.cos_acc_tangly` 모양(지금은 지급 기록만) | P6 | D-095 Q-P5-14 |
| **W4 s12 다시 만들기**(덫 칸 + 한도) | Phase 6 콘텐츠 후보 | Q-C5-6 · D-104(§5.1) |
| **`module.discover_ms` 제품 로그 한 줄**(`discover_all()` 끝 또는 `App.boot`) | Phase 6 Core 후보 | MODULE_SYSTEM v0.7.16 §11.1 · D-106 · NOTES_M 8절 5 |
| **대본 `tap_blocked` → ④ not_found로 올림**(칩 말풍선 패널 자리 R-1을 고친 뒤) | Phase 6 | D-105 Q-I2-2 |
| 칩 말풍선 패널이 팔레트 끝 타일을 덮는 자리(R-1) · 첫 말풍선 높이 1217 px(R-3) — 0.2.2 대본에서 재현 안 됨 | 창 확인 + Phase 6 후보 | NOTES_I2 6절 · D-105 |
| 긴 프로그램 배치(머리줄 접기 · 가로 넘김 단추) | Phase 6 후보 | CHANGELOG `[0.2.2]` RB-06 · NOTES_F2 7절 |
| 변수 띠 변수 칩 이름 바꾸기 키보드 | Phase 6 Core 후보 | D-104 · NOTES_F2 7절 |
| Core 목표 요약 `resource_at_least`가 양을 말하지 않음 | Phase 6 Core 후보 | D-100 Q-CQ-2 |
| `ui_tour.gd` 데이터 구동(W2 순회 대표 화면이 첫 월드에 묶임 · 끝 화면 없음) | 미룸 — 결정 없음(선택 항목, F1·F2 건너뜀) | NOTES_D 5절 O-2 · NOTES_F1 1절 |
| Backspace = `ui_back`(보상 화면에서 Esc처럼 닫음) | 기록만 — 결정 없음 | D-107 |
| BENCH-03 5회 반복(PT-04) | P7 전체 측정 때 | 측정 기록 10절 · NOTES_M 8절 3 · PERFORMANCE_PLAN v0.5.6 |
| Phase 4 미룸 목록(보호자 공간·배움 노트 · 고대비 · 섬 클릭 이동 · 레벨 업 연출 · Core 꾸미기 카탈로그 · 업적 토스트 · 보코 상태 화면 · StageResult 보석 id · W1 음악 · NPC 대화 연출 훅 실사용 · 길 안내 곡선 · 동전 모양) | P6 그대로(P4 §7의 "미션·월드 완료 컷신"은 P5에서 월드 완료 흐름으로 당김 — D-094 · P4 §7의 "4모듈 세트·리허설·원형 재실행"은 P5에서 함 — §3.1) | PHASE4_REPORT §7 · D-092 ④ |
| 알려진 한계: 호출 사슬로 곱해지는 반복 · 지수 증가 문자열(builtin 신뢰 범위) | 기록 | P4 §7 그대로 |

## 8. 결정·기록 (Phase 5 중)

BRIEF **D-093~D-108**(사용자 결정 OD-26·OD-27 · Core 0.2.0 범위 · 착수 계획 · 단계 0~7 병합과 결정 · D-108 = 게이트). 계획·브리프: `PHASE5_PLAN.md` · `PHASE5_STEP1_BRIEF.md` · `PHASE5_STEP15_BRIEF.md` · `PHASE5_STEP3_BRIEF.md` · `PHASE5_PATCH021_BRIEF.md` · `PHASE5_STEP5_BRIEF.md` · `PHASE5_STEP6_BRIEF.md` · `PHASE5_STEP4_BRIEF.md`. 반박 검토 `PHASE5_REVIEW.md`. 정본 판(이 보고서를 쓸 때 각 문서 변경 이력 끝 줄): ARCHITECTURE 0.9.16 · DATA_MODEL 0.7.14 · MODULE_SYSTEM 0.7.17(이 보고서 커밋) · UI_UX_SPEC 0.4.16 · GAME_DESIGN 0.4.9 · CODING_ENGINE 0.4.9 · TEST_PLAN 0.7.22 · PERFORMANCE_PLAN 0.5.6 · CHANGELOG `[0.2.0]` · `[0.2.1]`(0.2.2 때 바로잡음 블록) · `[0.2.2]`. Core 태그 `core-v0.2.0` · `core-v0.2.1` · `core-v0.2.2`.

**CI 시간 상한**(3표본 최대 × 5 — D-106 · TEST_PLAN v0.7.22): C6 5,000 → **9,900 s** · W1 2,900 → **3,000 s** · PR 6,000 → **11,000 s**(안쪽 한도 합 10,920) · W2 1,500 그대로(표본 1개). 표본 = 533u(C6 1,942.6 · PR 1,970.9 · W1 580.3 · W2 160.4 s) · `20261212T135529Z-6e20977-95dz`(1,974.7 · 2,006.7 · 555.6) · twz8(1,971.3 · 2,003.2 · 555.5). `run_tests.sh` 기본 · `plug_rehearsal.py` 안쪽 `tests` 한도도 9,900(Queen). `tools/ci/ci_pipeline.py` `TIMEOUTS`에서 확인함. 줄인 한도 없음.

## 9. 사람 확인 대기 — 사람만 할 수 있는 점검

| # | 무엇을 | 왜 사람이 | 자동이 잰 것(참고) | 근거 |
|---|---|---|---|---|
| 1 | **독자 IP 대조(RB-08)**: 숲섬 s03·s07 · 별항구 s04·s08·s11 보드(보석 + 스위치 + 접히는 다리 + 감지) ↔ 참고 서비스 · 포리·소리(0.2.2 새 갓 — 흰 점 없앰) · W2 s05 "로봇" 장치 · 셈 · 미 · 반디 · 오토 · 별항구 칠판 무늬 · **숲섬 허브 큰 버섯 소품(붉은 갓 흰 점 — RB-08이 다루지 않은 소품, §4.3 ④)** · 아트 작업자의 A-8 자기 점검 | 실제 앱·작품과 나란히 대조 | R-β 글 근거(그림 닮음 단정 안 함) · 버섯 갓만 0.2.2에서 바꿈 | REVIEW RB-08 · 사람 확인 목록 1 · D-103 ⑤ · NOTES_WA·WB 5절 · NOTES_F2 7절 |
| 2 | **이름 상표·작품 검색**: Otto · 노바 선장 · W1 en "Adventure Island" · W2~W4 en 이름(REQ-BRAND-013) | 웹·상표 검색(검토자는 안 함 — unverified) | — | REVIEW 사람 확인 목록 2 · PLAN 위험 · NOTES_C3 |
| 3 | **문구 톤** — 세 월드 ko·en 문장(PLAN 추정 약 780) · RB-09 고친 줄(모듈 · Core 문장 셋) · 칩 말풍선 안내 줄 · 버섯 스위치 덫이 "함정"처럼 느껴지는지 · **en 허브 안내 "Find a friend with !"**(P4 Core 문장 — 낱말이 빠진 듯 읽힘, §4.3 ③ · 고치면 Core 문장 = Phase 6) | 말맛·이해 | 글자 수 규칙 · `check_module_texts.py` PASS | REVIEW 사람 확인 3 · NOTES_F1 8절 · NOTES_C3 10절 · PLAN 위험 |
| 4 | **「연료」 낱말** — W4 s06 미리 만든 변수 '연료'(`core.var.fuel`)와 실제 연료 자원(목표·연료 전지)이 같은 낱말 | 아이가 헷갈리는지 | — | D-100 Q-CQ-3 · NOTES_CQ |
| 5 | **W1 탭 느낌**(§2.3) — 칩을 고친 뒤 새 블록이 들어가는 자리 · 말풍선이 열린 채 팔레트 한 번 누름 = 넣기 · Tab 칩 차례 | 아이 체감 | W1 회귀 시험 셋 · 변이 D103a·b | REVIEW RB-07 · 사람 확인 4 · NOTES_F2 7절 · NOTES_F1 8절 |
| 6 | **24 px 넘김 막대·자동 넘김을 마우스로** — 특히 Compact W4 s12에서 값 칩을 가로로 넘겨 바꿀 수 있는가(8~9세) | 손 체감 | 고른 칩 노출 0~75 % → 100 %(측정) | D-104 Q-F2-2 · REVIEW RB-06 · 사람 확인 5 · NOTES_D O-1 |
| 7 | **W2 기준 그림 48장 승인**(이후 차이 비교의 기준) | 디자인 의도 판단 | 후보 48 · 사람 확인 요청 0 · 기준 없음 → 비교 안 함(§4.2) | 533u · fzva · D-092 |
| 8 | **아트 리뷰** — 세 월드 허브·소품·NPC·월드 모자 · 안개·연결 표시가 아이에게 읽히는가 · 완료 컷신·끝 화면 연출 느낌 | 눈·체감 | 시연 그림 13장(§4.3 — 컷신 그림은 장면이 거의 안 보이는 프레임) | NOTES_WA·WB 5절 · NOTES_C2·C3 · NOTES_D 7절 · NOTES_M 6절 |
| 9 | **창 확인(그림을 사람 눈으로)**: R-1 칩 말풍선 패널이 팔레트 끝 타일을 덮는 꼴 · R-3 첫 말풍선 높이 · 칩이 대상인 동안 노란 점선·커서 꼬리표 · 🚩 시작 발판·이름 고르기 흰 테두리 · 머리줄 도구 초점 링 · 넘김 막대 24 모양 · 보상·끝 화면 건너뛰기 때 별 멈춤 · Regular W4 s12 넘김 | headless는 값만 봄 | 0.2.2 대본에서 R-1·R-3 재현 안 됨 · 연결 그리기는 headless 판별 시험 있음(I2 P2) | NOTES_I2 6·7절 · D-105 · NOTES_F2 7절 · REVIEW 창 확인 |
| 10 | **Windows 기준 저사양 PC 측정** — `BoKo_bench_windows_9b62ee1.zip`(`run_bench_p5.cmd` · 기본 `-Plan all`도 들어 있음) — **첫 Windows 실행이 첫 시험** · 안개 첫 컴파일 끊김도 이때 다시 | 기기가 사용자에게 있음 | M4 참고값만(§4.4) | 측정 기록 6·10절 · D-106 |
| 11 | **MAN-SAFE-01 새 세 월드 콘텐츠 적합성**(REQ-SAFE-802) | 판단 | 금지어·URL·결제·광고 검사(앞 Phase 도구) | PLAN 위험 |
| 12 | 팔레트에서 블록이 줄어드는 스테이지(W3 · W4 s09~s11)의 혼란 · 함께 풀기 권유(실패 3번)의 말투·때 · 새 세 월드 재미·헷갈림(사람 수동 플레이) | 아이 체감 | SCN-07 · 대리 점검 · 함께 풀기 시험 | NOTES_C3 10절 · Q-C4-2 · Q-C5-1 · NOTES_D 7절 |
| 13 | 큰 보드 Compact 읽힘 — UX-A10 한 변 8 초과 10판(W2 s03·s07 · W3 s01·s03·s07 · W4 s02·s05·s07·s08·s11)은 칸 크기를 판정하지 않고 보고 줄 | 눈 | 꼭짓점 검사 통과 · 보고 줄 | NOTES_I 2절 · REVIEW R-α "시도했지만 찾지 못한 것" |
| 14~35 | **Phase 4에서 넘어온 1~22**(D-092 "나중에" — MAN-P4-01 사람 수동 플레이 · UX-H01~H14 작성자 아닌 리뷰어(P5 새 화면 — 끝 화면·힌트 2·3단계·함께 풀기 — 도 함께) · 어린이 확인(판정 불가 — OD-23) · W1 IP · 문구·「상호작용」·보상 제목 줄 · s11 Compact · 허브·월드맵 아트·오프닝 · MAN-SAFE-01(W1) · Phase 3에서 넘어온 1~12). P4 #4(W2 48장)는 위 7로, P4 #10(Windows zip `67aa88b`)은 위 10(새 zip)으로 바뀜 | `PHASE4_REPORT.md` 9절 | — | D-092 ③ |

## 10. 남은 것 · 미결정

| 항목 | 내용 | 언제 |
|---|---|---|
| 게이트 값 | 채움 — run fzva PASS(§0 · §2 · §2.1) | 끝 |
| Windows 기준 기기 측정 | §9-10 — REQ-UI-906 저사양 조건 = 미확인(매 Phase 보고에 다시) | 사용자 일정 — 늦어도 P7 |
| §9 사람 확인 | 위 목록 | 사용자 일정 — 또는 이름으로 승인 |
| Linux 실행 확인 | 사용자 지시로 연기(OD-06) | 사용자가 정할 때 |
| 정본 남은 문구 | **이 보고서와 같은 커밋에서 고침** — MODULE_SYSTEM v0.7.17: §10.3 G-3 행 외부 한도 6000 → 11000 s(CI 값은 D-106에서 이미 11000) · 동결 규칙 1에 지금 `minimum_core_version`(W2 0.2.1 · W3 0.2.0 · W4 0.2.2 — D-103 ②) 덧붙임. 코드·시험 변경 없음 | 끝 |

## 11. Phase 6 착수 가능 여부

- **자동 판정 — 통과**: 게이트 네 행(REQ-PROC-151~154)은 모두 자동이고 사람 몫이 없다. 게이트 실행(run `20261212T220128Z-4e99025-fzva`)이 **`CI_VERDICT RESULT: PASS failed_checks=0`**이고 R1 `required=654 missing=0` · R3 `not_executed=0 failed=0` · CU1 `CORE_UNTOUCHED_LIST RESULT: PASS merges=4 pass=4 fail=0 required=mystery_forest,robo_factory,space_adventure uncovered=- undeclared=-` · PR1 `PLUG_REHEARSAL RESULT: PASS worlds_before=4 worlds_after=5 diffs=0`다 → 자동 기준은 모두 통과, **Phase 6 착수 가능**(사용자 승인 뒤).
- **남는 것**: §9 사람 확인(이름 지정 승인 필요 — 통과로 세지 않음) · Phase 4에서 넘어온 사람 몫과 어린이 확인(판정 불가 — D-092에서 이미 이름 지정 승인) · §7 미룸 · Windows 측정.
- **Phase 6로 넘기는 일**: 원문 §13 Phase 6(보상 · 업적 · 캐릭터 꾸미기 · 사운드 · 애니메이션 · 튜토리얼 · 힌트 · UI 개선) + P4 미룸(보호자 공간 · 고대비 · 클릭 이동 · 레벨 업 연출 · 꾸미기 카탈로그 등) + P5 후보(W4 s12 콘텐츠 · `module.discover_ms` 로그 · 칩 말풍선 패널 자리 R-1 → `tap_blocked` 승격 · 긴 프로그램 배치 · 변수 칩 이름 바꾸기 키보드 · 목표 요약 양 · 허브 놀이 요소).

## 12. 사용자에게 요청하는 승인

1. Phase 5 결과 승인 → Phase 6(Game Progression & Polish) 시작 — 게이트 run `20261212T220128Z-4e99025-fzva` `CI_VERDICT RESULT: PASS failed_checks=0`(2회차 — 1회차 W2 실패는 모니터 크기, §2.1)
2. **"새 월드 추가에 Core 변경 불필요"를 G-1·G-3로 판정한 것과 §2.2 Core 쪽 변경 목록** 수용 — Core 0.2.0(계획) · 0.2.1 · 0.2.2 PATCH(동결 뒤 계획 밖 두 번), 모듈 `minimum_core_version` W1 0.1.0 · W2 0.2.1 · W3 0.2.0 · W4 0.2.2
3. **§2.3 W1 동작 변화** 수용(W1 데이터는 그대로 — Core가 바꾼 힌트·장치 모양·연결 표시·칩 탭·키보드 길) — 아이 체감은 9절 5번에서 나중에 사람이 확인
4. §9 사람 확인 대기 — **RB-08 독자 IP 대조 · 이름 검색 · 문구 톤 · 「연료」 낱말 · W1 탭 느낌 · 24 px 넘김 막대 마우스 · W2 기준 그림 48장 · 아트 · 창 확인(R-1·R-3 등) · Windows 첫 측정 · MAN-SAFE-01**과 Phase 4에서 넘어온 1~22를 **나중에 직접 점검하기로 하고 지금은 넘어가는 것**(이름 지정 승인 — 통과로 세지 않음)
5. §7 미룸 목록 수용 — 특히 **W4 s12(엔딩 도전)가 함수·논리 없이 10블록 ★2로 풀리는 것을 Phase 6 콘텐츠 후보로** · `module.discover_ms` 제품 로그 = Phase 6 Core 후보 · 대본 `tap_blocked` 승격 · 허브 놀이 요소 P6 이후 · BENCH-03 반복 수 미달(FPS 판정 무효)을 기록으로
