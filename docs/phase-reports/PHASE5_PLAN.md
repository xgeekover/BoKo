# Phase 5 — World Module Expansion 착수 계획 (Queen, 2026-12-11)

- **원문 §13 Phase 5 목표**: Robo Factory · Mystery Forest · Space Adventure를 각각 독립적인 모듈로 구현하고, **새로운 월드를 추가할 때 Core 코드 변경이 필요하지 않은지 검증**한다. **게이트**: 4개 월드 정상 등록 · 모듈 검증 기능 정상 · 모듈 간 독립성 확인 · 콘텐츠 추가 시 기존 월드 영향 없음.
- **게이트 판정(TEST_PLAN §6.2)**: REQ-PROC-151(`check_modules.sh --all` PASS + loaded 4 + MT-002 + IT-MR-01 + CT-T01~T08 4개 월드) · 152(MT 전부 통과 + 검증 7항목마다 오류 견본) · 153(MT-006 · MT-007 하나씩 뺀 4구성) · 154(MODULE_SYSTEM §10.3 **G-1** `CORE_UNTOUCHED RESULT: PASS` · **G-2** CI 전체 · **G-3** `PLUG_REHEARSAL RESULT: PASS` + MT-170 · MT-171). 네 행 모두 **자동** — 사람 몫 없음(게이트 밖 사람 확인은 §위험·보고서 9절).
- **필수 계획 ID(`--phase 5`)**: P1 118 + P2 9 + P3 301 + P4 217 + **P5 7**(MT-160~164 · MT-170 · MT-171) = 652, 그리고 **새 MT ID 하나 신설**(M군 165번 — 단계 0에 MODULE_SYSTEM 12.3절에 추가)(JSON Schema 내보내기 — 아래 E-16, 사용자 결정 OD-27 (c)를 시험으로) → **653**(단계 0에 정본·추출기 합계 갱신). MT-160~162는 P4가 앞당겨 구현했다.
- **조사 근거**: 착수 조사 두 건(읽기 전용) `PHASE5_SURVEY_TESTS.md` · `PHASE5_SURVEY_STRUCTURE.md` — 세부(월드별 스테이지 표 · Core에 없는 것 B절 · 변형 목록 C절 · 시간 추정)는 그 문서. 결정은 이 문서와 BRIEF D-094·D-095가 정본.

## 사용자 결정

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| OD-26 엔딩 (D-093) | 별항구 s12 성공 때 엔딩 + 3번 실패 뒤 "노바와 함께 풀기"(힌트 차례 권함, 정답 공개 아님) | Core 0.2.0에 엔딩 흐름 · 함께 풀기(P5-E1 · E2), W4 모듈에 엔딩 컷신 훅 |
| OD-27 제작 기능 (D-093) | 셰이더 금지 · 다시 읽기 없음 · **JSON Schema 내보내기 P5** · 외부 월드 규칙 v1 이후 | P5-V `--export-schema` + 새 MT ID(165번) |
| **Core 0.2.0 범위 (D-094)** | 새 섬에 필요한 Core 기능(공장·숲·우주 소품 생성기 — 자산 키 약 40 · NPC 액세서리·월드 모자 · 엔딩 흐름 · 힌트 2·3단계 표시 · 함께 풀기 · 선택 데이터 필드 `hidden_when`·`fog_radius`)을 **먼저 Core 업데이트 0.2.0으로 한 번에** 넣고 **동결**한 뒤, 세 월드는 **데이터만** 추가하며 Core 변경 0을 도구로 판정(OD-33을 아트 자산 키·엔딩·힌트 화면까지 넓혀 적용) — 보고서에 0.2.0 내용을 이름으로 | 단계 1(Core) → 1.5(통합·동결) → 2(데이터만 모듈 PR) |
| **허브 놀이 요소 (D-094)** | 로보 공장섬 "올라타면 움직이는 컨베이어"(보이기만 — 탈 수 없음) · 별항구 "낮은 중력"·"실시간 칠판" = **P6 이후** | 보고서 미룸 목록에 이름으로 |
| (D-092 이어짐) | P2~P4 사람 확인 · Windows 측정 = 나중 | P5 보고서 "사람 확인 대기"에 다시 |

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3, 병합마다 main CI)

| 단계 | 작업자 | 범위 | 비고 |
|---|---|---|---|
| 0 | Queen + **P5-S 계약** | 계약 목록(아래) 반영 → Queen diff 검토 → 병합 | 정본 · 스텁만 |
| 1a | **P5-T 시험 준비·판정 도구·콘텐츠 도구** · **P5-V 검증기·스키마** · **P5-WA 아트 ①(공장 + 자산 키 등록)** · **P5-E1 엔딩 흐름**(+ `hidden_when` 소비) · **P5-C4 별항구 콘텐츠**(첫날 — 가장 큼) | 콘텐츠 작업자는 자기 모듈 **가지에서만**(병합은 단계 2) | 동시 5 |
| 1b | **P5-WB 아트 ②(숲·우주·인물·모자)** · **P5-P 퍼즐 표현**(`fog_radius`) · **P5-E2 힌트 2·3단계·함께 풀기** · **P5-C2 로보 공장섬** · **P5-C3 신비의 숲섬** | 1a 일부가 끝나는 대로 | 동시 5 |
| 1.5 | **P5-I0 통합 수정** | 단계 1 Core 몫 병합 뒤 headless + 창 + xx → 어긋남 고침 → **Core 0.2.0**(`core_info.gd` · `project.godot` · CHANGELOG) · **동결 표지** | P4-I1 교훈 |
| 2 | P5-C2 → C3 → C4 **모듈 PR**(해금 순서) | 동결 main 위에서 `modules/<id>/**`만 · **G-1 PASS** · headless CI · 짝 문서 PR | 병합 직후 시험 PR이 그 월드 `content_rules.json` 행(E-9) |
| 3 | **P5-I 원형 재실행·4월드 시험·리허설** · **P5-D 자동 대리 점검 W2~W4** | 부록 B 원형 재실행 · W2~W4 처음부터 끝까지(headless + 창) · G-3 리허설 · 독립성 4구성 · 견본 `p4_w2` 정리 | |
| 4 | **P5-M 조립·시연·측정** | BENCH-05 월드마다(4 + 리허설 견본) · `module_discover_ms` · 월드맵 · C6·W1 시간 실측 · 시연 그림(세 월드 첫 진입 · 허브 변화 · W4 엔딩) · Windows 측정 zip | |
| 5 | 반박 검토 R-α · R-β | R-α: Core diff 정직성(G-1 우회 · 동결 뒤 몰래 바뀐 Core · 시험으로 숨긴 동작 변경) · 기준 해답·par·개념 필수성 반례 · 새 훅 스크립트 보안 · 독립성 / R-β: 4섬 월드맵 · 긴·큰 보드 Compact · 함수·변수 실제 콘텐츠 UI · 엔딩·힌트 흐름(그려진 값·목적지·키보드) · 변이 · 독자 IP · 문구 | 읽기 전용 |
| 6 | 수정 라운드 + 정본 동기화 | Core 결함 → **Core PATCH PR**(보고) · 콘텐츠 결함 → 모듈 수정 PR(**G-1′**) · 정본 반영 · 타임아웃 = 실측 × 5 | |
| 7 | Queen + 사용자 | `run_ci.sh --phase 5 --windowed --w2` + 리허설 단계 → `evidence/P5/` → PHASE5_REPORT → 승인 대기 | 화면 잠금 풀린 때 |

- 공유 파일 소유자 표 = `PHASE5_SURVEY_STRUCTURE.md` C.3 그대로(단계 1의 자산 키 = WA, Core 문장 파일 단위 — reward·explore·ending = E1 · puzzle·editor = E2 · module = V, 시뮬레이터 공유 파일 = C4 한 명, `modules/*/scripts/**` = Queen 승인). 단계 1.5 = I0 단독, 단계 2 이후 Core 동결.
- **R-8**: module_id 문자열(`robo_factory` 등)을 `core/**`·`presentation/**`에 쓰지 않는다 — 엔딩·함께 풀기·숨기기는 데이터 구동.
- **임계 경로**: `S → WA·WB 생성기 → I0 → 동결 → C4 모듈 PR(마지막) → I → M → 검토 → 수정 → 게이트`. C4는 단계 1a 첫날 띄우고 엔딩 훅은 단계 0 계약만 보고 먼저 쓴다.

### 단계 0 — 계약 목록 (ARCHITECTURE §13.1)

1. **새 Core 자산 키 목록**(이름 · 모양 번호 · 크기 인수 · 예산 범주 · `collide` 기본) — 콘텐츠·아트 작업자가 같은 이름을 쓴다.
2. **새 선택 필드 스텁**: `hub.state_props[].hidden_when` · 스테이지 `presentation.fog_radius`(정본에 있으면 소비만) · 함께 풀기 선택 필드(스테이지가 켬, NPC id 인수 — s12만 켬) — DATA_MODEL 표 + `from_dict`/접근자 + 검증 코드. 스키마 버전 불변(선택 필드), W2~W4 `minimum_core_version` = 0.2.0.
3. **엔딩 흐름 계약**: 월드 완료 스테이지 보상 화면 뒤 `completion.cutscene`(trigger `world_complete`) 1회 · 건너뛰기 · 대체 카드 재사용 · 끝나면 월드맵(마지막 월드면 엔딩 끝 화면 → 월드맵) · 월드맵 🎬 다시 보기 — UI_UX_SPEC 새 절 + WF-09 보충.
4. **힌트 2·3단계 · 함께 풀기 계약**: 2단계 팔레트 빛남 · 3단계 유령 블록(누르면 탭 추가와 같은 편집 연산) · 실패 횟수 = 시도 기록 · 3번 실패 → NPC가 "함께 풀기"를 권함(힌트를 차례로 — 정답 공개 아님).
5. **G-1 · G-1′ · G-3**: G-1 = 모듈 **추가** PR(`check_core_untouched.sh <merge>^1 <merge>^2` ⊆ `modules/<new>/`) · **G-1′(새)** = 모듈 **수정** PR(⊆ `modules/<기존 id>/`, Core 0) · G-3 = 리허설 표식 줄(MT-170 = 비교기 시험, 실제 리허설 = 게이트 단계 — E-6).
6. **동결 규칙**: 0.2.0 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot` 변경 = Core PATCH로 보고(숨기지 않음). `tests/ tools/ docs/`는 검증 확장으로 허용하되 보고서에 전부 나열.
7. **견본 `p4_w2/robo_factory` ID 분리**(실제 W2와 충돌 — E-2)와 "실제 모듈이 있으면 견본 루트를 뺀다" 규칙.
8. **`content_rules.json` W2~W4 행 정책**(E-9 · Q-P5-12)과 **CT-T01 정본 = "짧은 변 ≥ 3"**(Q-P5-10).
9. 새 MT ID(M군 165번) 신설 · MT-007 허용 차이 · MT-163 `--trust builtin` · TEST_PLAN·MODULE_SYSTEM 문구 정리(E-1·E-4·E-6·E-11·E-12·E-16·E-18).

## 위험

- **콘텐츠 ↔ 엔진 불일치**: 기준선이 Phase 0 Python 시뮬레이터. W4는 12 중 8이 미점검 스케치(연료 s06 · 문제 해결 s09~s12), s08·s11은 지금 어휘로 표현 불가 → 재설계(Q-P5-10). 첫날 엔진 재대조, 어긋남은 Queen이 가름(정본 = CODING_ENGINE §8).
- **REQ-WORLD-015 (c) "연료를 계산해 목적지에 도착하라"**: W4 s06을 변수·계산이 꼭 필요한 문제로 만들지 못하면 보고서에 "대체 사유"로 — 사용자에게 알린다.
- **Core diff = 0 유혹**: 콘텐츠 PR이 `tests/` 한 줄만 고쳐도 G-1 FAIL — 시험 준비를 콘텐츠 전에(P5-T), 병합 순서 고정.
- **CI 시간**: 스테이지 12 → 44(C6 1,013 s · W1 560 s 기준 증가 추정, 리허설 단계 +약 1,100~1,250 s) — 단계 4 실측 · 단계 6 개정.
- **성능**: 4섬 월드맵 · 허브 3개 새 소품 · W4 12×12 보드(Compact 칸 기준 32 px 미달 → 10×10 이하 또는 `top_down`).
- **독자 IP**: W4 "상자 머리 로봇이 격자 위", W3 버섯 배치, W2 작은 로봇 — 아트·리뷰에서 피한다(R-β · 사람 확인).
- **문장 양**: 세 월드 ko·en 약 780문장 — 글자 수 상한(UX-A07) · 톤은 사람 확인.
- **사람 몫**(게이트 밖): MAN-SAFE-01(새 3월드 콘텐츠 적합성) · W2~W4 en 이름(REQ-BRAND-013) · 문구 톤 · 독자 IP 대조 · 아트 리뷰 · 새 월드 W2 기준 그림 · Windows 측정 — "사람 확인 대기".

## 부록 A — 계획 ID 배정

| 작업자 | ID |
|---|---|
| P5-T | MT-163(예제 sky_garden CLI — `--trust builtin`) · MT-164 · MT-170(리허설 비교기 시험) · MT-171 |
| P5-V | **M군 165번**(새 — 단계 0에 정본 추가, `--export-schema` 결정성 · 저장소 사본 = 재생성 · 4모듈 + 예제 구조 통과) |
| (P4 완료) | MT-160 · MT-161 · MT-162 |

## 부록 B — 원형 재실행(VR-4 — 단계 3 P5-I, 보고서 "변형 실행" 표)

P4가 "원형 P5"로 남긴 것: MT-002 · MT-006 · MT-007 · MT-150(실제 모듈 4개 — MT-007 허용 차이 = 뺀 모듈을 가리키는 `REF_UNLOCK_TARGET_MISSING` 경고뿐) · RW-T16 · IT-SM-08 · IT-MR-02 · IT-MR-03 · LK-T04(진짜 W2) · SCN-04◐("W2 열림"을 진짜 W2로) · CT-T07 · CT-T08(4개 월드 행). 숨은 P5 몫: UX-A10 전 월드 · IT-MR-01(카드 4) · SCN-05 원문 주제 19 · UX-A08 4월드(`PHASE5_SURVEY_TESTS.md` C절).

## 부록 C — Queen 결정 (D-095, 착수 조사 두 건 → Queen 대조)

착수 조사의 권장안을 **모두 채택**한다(근거는 각 조사 문서 E절): Q-P5-1(Core PR 여러 개 → I0 → 0.2.0 → 동결) · Q-P5-2(G-1·G-1′ · 동결 범위) · **Q-P5-3 엔딩 = P5로 당김**(D-094) · **Q-P5-4 힌트 2·3단계 = 당김(W1 데이터가 이미 있는데 안 그려짐 — 결함 성격), 함께 풀기 = 범용 선택 필드** · Q-P5-5(Core 생성기 + 범용 키 재사용, 월드 상징 소품 월드당 6~10) · Q-P5-6(`hidden_when` Core 선택 필드) · Q-P5-7(허브 물리 = P6 이후 — D-094) · Q-P5-8(여러 몸 NPC = NPC 항목 나눔, 크기는 몸 색으로) · Q-P5-9(아이템 이름 = Core 이름에 맞추고 목표 칩만 `label_key`) · **Q-P5-10 설계 결함**(W3 s05·s07 `block_limits` · W4 s08 `reach`로 · W4 s11 재설계 · W2 s09 par 간격 · **CT-T01 = "짧은 변 ≥ 3"** · W4 s12 10×10 이하 또는 `top_down`) · Q-P5-11(견본 ID 분리 — 단계 1) · Q-P5-12(`content_rules` 행 = 병합 직후 시험 PR) · Q-P5-13(콘텐츠 작업자 짝 문서 PR · 시뮬레이터 공유 파일 = C4) · Q-P5-14(`core.cos_acc_tangly` 지급 기록만 — 모양 P6) · Q-P5-15(월드 모자 3 = Core 절차 키) · **Q-P5-16 `fog_radius` = 넣음 · `tile_style` 무늬 = P6**(아트 리뷰 사람 몫) · Q-P5-17(1a/1b) · E-1(MT-007 허용 차이) · E-2(시험 준비 PR이 콘텐츠보다 먼저) · E-3(MT-002 리허설 중복 제외) · E-4(MT-163 `--trust builtin`) · E-5(예제 사본 비교 = `*.import`만 추가 허용) · E-6(MT-170 = 비교기 시험 + 게이트 리허설 단계) · E-7(콘텐츠 PR = 월드당 가지, G-1 = `M^1 M^2`, Core 쪽 PR은 보고서 "Core 쪽 변경 목록") · E-8(병합 순서 W2 → W3 → W4) · E-9 · E-10(숨은 P5 몫을 원형 표에) · E-11(Core 경계 = G-1 정의) · E-12(OD-33 = 승인 문구로) · E-13(loaded 4 = CT-T08 `release_worlds` + 판정기 검사 선택) · E-14(7항목 대응 = ID 없는 시험) · E-15(콘텐츠 병합마다 headless `--phase 5`, 게이트에서 창 포함) · **E-16 새 MT ID(M군 165번) 신설** · E-17(엔딩·함께 풀기 = Core 쪽 PR, 데이터 구동) · E-18(X11 표기 정리) · E-19(기존 모듈 수정 PR = G-1′, 보고) · E-20(사람 확인 대기).

## 단계 진행 기록 (Queen)

- 2026-12-11 착수: 사용자 결정 D-093·D-094, Queen 결정 D-095(부록 C). 다음 = 단계 0 P5-S.
- 2026-12-11 단계 0 병합 4c94f0b(P5-S 11fa4df) — D-096. 단계 1 브리프 `PHASE5_STEP1_BRIEF.md`, 1a(T · V · WA · E1 · C4) 착수.
- 2026-12-11 P5-WA 병합 e70ed6c(공장 키 9 · 생성기 시험 10 · 변이 11/11). CR-WA1(허브 충돌 표) = P5-WB. 1b(WB · P · E2 · C2 · C3) 착수 — `board_overlay.gd` = E2, `overlay_marks.gd` = P.
- 2026-12-12 단계 1 Core 쪽 병합 끝(V · E2 · P · E1 · WB · T — D-097·D-098, main run `20261211T165233Z-60a8df8-apbq` PR1 PASS). 콘텐츠 C2 · C3 · C4 가지 완료(병합 대기). 단계 1.5 브리프 `PHASE5_STEP15_BRIEF.md` — P5-I0 착수.
- 2026-12-12 단계 1.5 P5-I0 병합 d810e76(끝 CI `20261211T181257Z-000836a-9t0k` · 미리 합치기 3월드 실패 0) — D-099. Core 0.2.0 = 이 기록 커밋 위 main CI 통과 뒤 태그 `core-v0.2.0`. 창 모드 + xx = 창 확인 대기. 다음 = 단계 2(C2 → C3 → C4 데이터만 병합).
- 2026-12-12 Core 0.2.0 동결(태그 `core-v0.2.0` = `eab0094`) · 단계 2 병합 W2 `bde07bb` → W3 `e8ce509` → W4 `c11c472`(G-1 PASS ×3 — 병합마다 main CI 시험 실패 0) · 문서 병합 fac7e1d — D-100. 4월드 리허설 PR1 diffs=1(월드맵 쪽 넘김 시험 가정 — 단계 3 P5-I가 고침). 단계 3 P5-I · P5-D 착수(`PHASE5_STEP3_BRIEF.md`).
- 2026-12-12 P5-D 병합 851f4bd — 실제 셸 대리 점검이 Core 결함 CD-1~CD-4를 찾음(W2·W4 GUI 끝까지 못 감) · 창 모드 실측 `20261211T221021Z-ac17ae7-90k1`(CD-5 끝 화면 xx 넘침 · W2 큰 해상도 = 모니터 크기) — D-101. **Core PATCH 0.2.1**(P5-F1, `PHASE5_PATCH021_BRIEF.md`)을 단계 4 측정·단계 5 검토 앞에 넣는다. P5-I 진행 중.
- 2026-12-12 P5-I 병합 fb063e7(SCN-07 · 4월드 원형 · PR1 diffs=0) · P5-F1 병합 8439da9 = Core PATCH 0.2.1(CD-1~CD-6 — 대리 점검 w2·w4·all_worlds 우회 없이 통과). 병합 뒤 main CI `20261212T005133Z-8439da9-3s2s`가 끝 화면 시간 경쟁 CD-7을 찾음 → 0.2.1에 고침(결정적 시험 · 변이 확인) — D-102. 다음 = main CI 통과 뒤 `core-v0.2.1` 태그 · 단계 5 R-α·R-β(`PHASE5_STEP5_BRIEF.md`) · 창 재확인과 단계 4 측정은 잠금 해제 때.
- 2026-12-12 `core-v0.2.1` = 681cb15(main CI `20261212T020229Z-681cb15-isp2` 실패 0 · PR1 PASS). 단계 5 R-α·R-β 끝 → `PHASE5_REVIEW.md`(important 5: W4 개념 우회 다섯 · "Core 변경 불필요" 문구 · CD-2 W1 동작 변화 · G-1 evil merge · W4 s07·s12 키보드 막힘) — D-103. 단계 6 착수(`PHASE5_STEP6_BRIEF.md`): P5-F2 Core PATCH 0.2.2 · P5-C5 G-1′ · P5-I2.
- 2026-12-12 단계 6 병합: P5-F2 `2ff1a83` = Core 0.2.2(키보드 W4 s07·s12·함수 먼저 ★3) · P5-C5 가지 A `8a2bee0`(G-1′ PASS — 개념 우회 9 스테이지 고침, CU 목록 merges=4) · 가지 B `af67d9b`(탐색 도구·짝 문서·GAME_DESIGN v0.4.9) — D-104. main C6 실패 1(옛 끝 문장 시험 — I2 몫) 남음. 다음 = P5-I2 병합 → main CI → `core-v0.2.2`.
- 2026-12-12 P5-I2 병합 d20efe9(G-1 두 점·first-parent · RB-03·04·05 · 대본 키보드 갈래) → main CI `20261212T091933Z-d20efe9-533u` **PASS failed_checks=0**(창 · W2 · 리허설 PR1 diffs=0 · CU1 merges=4) → 태그 `core-v0.2.2` = d20efe9 — D-105. 단계 6 남은 몫 = 타임아웃 개정(P5-M 3표본 뒤). 다음 = 단계 4 P5-M(`PHASE5_STEP4_BRIEF.md` — 혼자 도는 측정) → 단계 7 게이트.
- 2026-12-13 단계 4 P5-M 병합 3477d50(측정 기록 `docs/release/perf/2026-12-12_M4-DEV_P5_worlds.md` — 66번 MC-1·MC-2 모두 맞음 · 예산 넘음 0 · 끝 CI `20261212T151502Z-3a34ad9-twz8` PASS) · CI 한도 3표본(C6 9900 · W1 3000 · PR 11000) · 정본 반영 — D-106. 대리 점검 `all_worlds` 창 간헐 실패(1/2) 조사 P5-RF. 다음 = P5-RF 결론 → 단계 7(게이트 CI · `PHASE5_REPORT.md`).
- 2026-12-13 P5-RF 병합 939c44c — 창 간헐 실패 원인 = 대본 밖 입력이 보상 모달을 닫음(제품 결함 아님, Core 0.2.3 불필요) · 대본이 막고 기록 · Queen 창 확인 all_worlds PASS 870/870 — D-107. 다음 = 단계 7 게이트 CI(`--phase 5 --windowed --w2 --rehearsal`) → `PHASE5_REPORT.md`.
- 2026-12-13 단계 7 게이트: 1회차 `20261212T173537Z-4e99025-g4au` FAIL(W2만 — 주 모니터 1920×1080에서 큰 창 줄임, 제품 결함 아님) → 사용자 결정 "큰 모니터로 전체 재실행" → 2회차 `20261212T220128Z-4e99025-fzva` **PASS failed_checks=0**(testcase 1,665 · W1 15 · W2 48/48 · CU1 merges=4 · PR1 diffs=0 · R1 654 · R3 0·0) · 증거 `evidence/P5/` · `PHASE5_REPORT.md` · MODULE_SYSTEM v0.7.17 — D-108. 다음 = 사용자 승인 → Phase 6.
