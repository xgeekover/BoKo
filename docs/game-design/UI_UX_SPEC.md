# BoKo UI/UX SPEC — 화면·상호작용·시각 디자인 명세 (v0.4.32, 놀이 친구 · 새 버전 화면의 글 상한(1.3절). 앞 판 v0.4.31, 새 버전 알리기(3.6절 — ADR-0033) · v0.4.30, 놀이 친구 「누가 놀까?」(3.5절 — ADR-0031) · v0.4.29, 섬 화면의 단추는 초점을 받지 않음(BUG-0152) · v0.4.28, 그림 다듬기 — 새 2D 모습 · 로고 · 월드맵 모형 섬 · 스테이지 지도(3.4절). 앞 판 v0.4.27, Phase 8 — Core 0.3.5: 실패한 블록 표시 · 퍼즐 속 NPC의 말 · 빠졌던 실행 표시 · 구름 발판 · 보상 미리 보기 · 첫 화면과 월드맵의 보코 · 결과 소리와 성공 말 · 모든 단추의 그림)

| 항목 | 내용 |
|---|---|
| 문서 | `docs/game-design/UI_UX_SPEC.md` (원문 §13 Phase 0 산출물 「UI_UX_SPEC.md」, 「UI/UX 와이어프레임」) + 화면별 와이어프레임 `docs/game-design/wireframes/WF-*.md` + ADR-0020 |
| 목적 | 8~12세 코딩 초보 어린이(와 옆에 앉은 보호자)가 **설명서 없이** 쓰고, "공부"가 아니라 "게임"으로 느끼는 BoKo 화면·상호작용·시각 규칙을 정한다. Phase 3(블록 편집 UI)·Phase 4(첫 플레이 가능 월드)·Phase 6(UI 개선) 구현과 UI/UX 품질 게이트 판정의 **계약**이다 |
| 범위 | UX 원칙(측정 가능한 규칙) · 화면 목록·흐름 · 화면별 와이어프레임 · 퍼즐(코딩) 화면 배치 · 블록 편집(방식 A) · 실행 시각화(방식 B) · 시각 디자인 토큰과 Godot Theme 구조 · 접근성 · 다국어 UI · 부모·어린이 안전 UX · UX 검증 계획. 별점·보상 **수치**, 스토리·대사 **내용**, 스테이지 설계는 GAME_DESIGN(B3), 블록 **의미**·실패 코드·카테고리 ID는 CODING_ENGINE(B1)이 정한다 — 이 문서는 그 값을 받아 **보여 주는 방식**만 정한다 |
| 작성 · 상태 | B4 UI/UX 디자이너 · 2026-11-28 · **Proposed** (Phase 0 사용자 승인 시 Accepted) · v0.4 Phase 1 정본 동기화(P1-F(Queen 배정), 2026-11-29) · v0.4.1 Phase 1 수정 라운드 정본 반영(P1-H(Queen 배정), 2026-11-29 — WF-02·WF-14 포함) · v0.4.2 Phase 2 정본 동기화(P2-H(Queen 배정), 2026-12-05 — WF-02·WF-04, `docs/phase-reports/PHASE2_DOCSYNC.md`) · v0.4.3 Phase 3 착수 계약(P3-S(Queen 배정), 2026-12-07 — Queen D-056 C-2·C-8·C-9·C-11, `docs/phase-reports/PHASE3_PLAN.md` 부록 C) · v0.4.4 Queen D-057 · v0.4.5 Phase 3 단계 6 정본 맞춤(P3-N(Queen 배정), 2026-12-08 — Queen D-058~D-065, 항목별 처리 `docs/phase-reports/PHASE3_NOTES_N.md`) · v0.4.6 Phase 3 단계 6b 정본 마무리(P3-K(Queen 배정), 2026-12-08 — Queen D-066: 이름 인수 번역 · ⋯ 자리 · Compact 실패 패널 상한 · 구름 P6 셋 · "∞ n번째" · Q-N1·Q-N2 · D3·CR-F4·L-3 파일) · v0.4.7 Phase 3 게이트 전 수정(P3-J2(Queen 배정), 2026-12-08 — Queen D-067 CR-K2: Compact 실행 중 🔒 칩 = 기록하기 자리에 아이콘만) · v0.4.8 Phase 4 착수 계약(P4-S(Queen 배정), 2026-12-08 — Queen D-074: 탐험 HUD 화면 ID `explore_hud` · 컷신 대체 · 월드맵 · s02 코치 마크 · UX-H14 P4 해당 없음 · L-3 모듈 문장) · **v0.4.11 Phase 4 단계 6 정본 동기화**(P4-FD(Queen 배정), 2026-12-09 — Queen D-084~D-086: 안내 = 본 기록만 · 코치 키보드·자리 · 보상·미션·편집기 키 이름 = 코드 이름 · 소리 키 하나로 · 고대비 P6 · §1.3 모듈 요소 네 행 판 올림, 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`) · **v0.4.12 Phase 4 단계 6 마지막 정본 문구**(P4-FD(Queen 배정), 2026-12-09 — Queen D-087·D-088: 코치 작은 구멍·Tab 사슬·대상 없는 말풍선 자리 · 보상 「다음으로」·"n개까지"·바탕 누름 · 아이 말 사전 · UX-H13 고대비 판정 불가) · **v0.4.13 Phase 5 착수 계약**(P5-S(Queen 배정), 2026-12-11 — Queen D-094·D-095 단계 0: 월드 완료 흐름·끝 화면 `ending`(2.1절 #21 · 2.4절 · WF-09·WF-03 보충) · 힌트 2·3단계 표시·함께 풀기(6.10절) · 안개 `fog_radius` 그리기(6.16절 새), 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`) · **v0.4.15 Core PATCH 0.2.1**(P5-F1, 2026-12-12 — Queen D-101: 숫자 칩 = 탭 삽입 대상·칩 말풍선 안내·Tab 칩 차례(5.2절·5.5절·5.6절·5.11절) · 코치 구멍 = 보이는 사각형(5.12절) · 「변수 만들기」 64 · 끝 화면 글 폭(2.4절) · 미션 패널 보상 줄 늘 보임(WF-07), 반영표 `docs/phase-reports/PHASE5_NOTES_F1.md`) · **v0.4.16 Core PATCH 0.2.2**(P5-F2, 2026-12-12 — Queen D-103: 칩 삽입 대상의 수명(5.2절·5.5절) · 머리줄 도구 키보드 길 · 꺼진 타일 ↑↓ · 알약 키보드 고르기·빼기 · 말풍선 Shift+Tab = 팔레트(5.11절) · 긴 프로그램 넘김(5.6절) · 끝 화면·실패·함께 풀기 문장(2.4절·6.8절·6.10절), 반영표 `docs/phase-reports/PHASE5_NOTES_F2.md`) · **v0.4.17 Phase 6 착수 계약**(P6-S(Queen 배정), 2026-12-13 — Queen D-111·D-112: 2.1절 "P6 새 화면 4" 표 · 6.14절 보드 사건 열·소리 이름 하나로(`ui_press` → `ui_tap` 등) · 7.1절 고대비 토큰 값(2D만) · 1.3절 Core 꾸미기·업적 문장 범주, 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`) · **v0.4.18 Phase 6 단계 1.5 정본 동기화**(P6-ID(Queen 배정), 2026-12-13 — Queen D-114·D-115: 긴 프로그램 접기·넘김 · 칩 말풍선 자리 · 목표 요약 양(5.5절·5.6절·5.11절·4.8절) · 새 블록 그림·NEW 띠(5.9절) · 다시 보여 주기 차례(6.12절 — U-UX-16 해소) · 모달 Backspace(2.3절) · 고대비 포커스·패널 채움 · 색 무늬 자리(7.1절·7.2절·8절) · 클릭 이동(U-UX-15 해소) · WF-03·04·07·09·10·11·12·13·14 맞춤, 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`) · **v0.4.19 Phase 6 단계 6 정본 동기화 2**(P6-ID2(Queen 배정), 2026-12-14 — Queen D-116 · D-119: I0 정본 요청 · 받아들인 다르게 한 곳(구현대로) · 보통 모드 포커스 링 = 바깥 링만 · 초점 돌려주기(push · 모달) · 쉬어 가기 기다림 · 배움 노트 도장 반말, 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`) · **v0.4.20 Phase 6 단계 6 통합 정본 줄**(P6-I1(Queen 배정), 2026-12-18 — Queen D-120: 탐험 HUD 키보드 길 G · Esc · 실행 시작 배지 저장 · Compact 제어 바 줄임표 단계 · 넘김 영역 안쪽 링 · 슬라이더 링 위젯 · 라이선스 원문 URL = UX-H10 예외) · **v0.4.21 Phase 6 단계 4 마감**(Queen, 2026-12-19 — D-123: §6.12 보상 몸통 넘김 규칙 — BUG-0092 · Core 0.3.2) |
| 정본 | 원문 `docs/_shared/ORIGINAL_SPEC.md`, Queen 결정 `docs/_shared/BRIEF.md`, 요구 ID `docs/PRD.md`, 계약 `docs/architecture/ARCHITECTURE.md`·`DATA_MODEL.md` |
| 관련 문서 | `docs/game-design/GAME_DESIGN.md`(B3), `docs/coding-system/CODING_ENGINE.md`(B1), `docs/quality/TEST_PLAN.md`·`PERFORMANCE_PLAN.md`(B5), `docs/architecture/TECH_SPIKE_REPORT.md`, `docs/reference/moodboard/README.md`, ADR-0001·0003·0004·0009·0010·0020 |
| 관련 REQ (주 담당 UX) | 전체 목록·절 대응은 **부록 A "REQ 추적표"**. 요약: REQ-UI-001~022·801~811·901~906, REQ-BRAND-003·004·005·007·008·010·012·016·017·901, REQ-PLAY-010·011·017·021(UX 몫)·006(UX 몫), REQ-MODE-902(UX 몫), REQ-CHAR-014(UX 몫), REQ-BLOCK-001·002·030·040(UX 몫), REQ-EXEC-014·015·016·018(UX 몫), REQ-PROG-017·021(UX 몫), REQ-L10N-001·002·003·005, REQ-SAFE-903, REQ-PROC-010(이 문서), REQ-PROC-144·163(UX 몫), REQ-TEST-026(UX 몫), REQ-BRAND-001·REQ-EXEC-905·REQ-PROG-904·REQ-ARCH-020(UX 몫) — 절마다 머리에 다시 적는다 |
| 반영한 BRIEF 결정 | D-004(탐험·퍼즐 두 모드), D-012(다국어), D-013(한글 OFL 폰트), D-016(마우스+키보드, 64 px), D-017(1920×1080 기준·최소 1280×720·`canvas_items`·`expand`·UI 배율), D-018(방식 A/B 같은 엔진), D-023(외부 링크·결제 없음), D-026(실패 압박 완화), D-027(`repeat_forever`), D-029(Autoload `App` 하나), D-031(시간 발판·전역 tick, 감지 = `tick + 1`), D-032(경고 vs 종료 실패), D-035(문구 톤 — REQ-UI-904), D-036(UI 배율 자동·하한 1.0 — REQ-UI-905), D-037(퍼즐 3D = SubViewport — REQ-UI-906), Queen 수정 라운드 1 결정 QD-8(일시정지 메뉴 "다시 실행")·QD-9(경고 주황), 용어집(Run/Step/Stop/Reset/Restart/Hint), §4 블록 ID, §8 함정(기본 폰트에 한글 없음) |

**표기**: 크기는 따로 적지 않으면 **논리 픽셀(logical px)** = Godot 캔버스 단위(기준 해상도 1920×1080에서 1 논리 px = 1 물리 px). "물리 px"는 실제 화면 픽셀. 규칙 ID는 `UX-R<번호>`(원칙 규칙), `UX-H<번호>`(휴리스틱 점검), `UX-A<번호>`(자동 검사). 미결정은 `U-UX-<번호>`, 브리프 변경 제안은 `BP-UX-<번호>`, DATA_MODEL 변경 제안은 `DM-UX-<번호>`. **추정**은 "추정"이라고 쓰고, 측정한 것은 출처를 붙인다(BRIEF §7-2).

---

## 0. 이 문서를 쓰기 위해 확인한 사실 (2026-11-28)

| # | 확인한 것 | 결과 | 출처 |
|---|---|---|---|
| S-1 | Godot 4.7.2 `canvas_items` + `expand`에서 창 크기·`content_scale_factor`(UI 배율)에 따른 논리 화면 크기 | 1920×1080 창 → 논리 1920×1080(배율 1.0) · 1280×720 창 → 논리 1920×1080, 캔버스 배율 0.667 · 1280×720 창 + `content_scale_factor=1.5` → 논리 1280×720, 배율 1.0 · 1920×1080 창 + 1.25 → 논리 1536×864 · 2560×1080 → 논리 2560×1080 · 1920×1200 → 논리 1920×1200 | 스크래치 스파이크 `<scratchpad>/B4/svp/spike.gd`, `godot --windowed --resolution …` 6회 실행 로그 |
| S-2 | `SubViewportContainer(stretch=true)` 안 `SubViewport`의 크기 | **항상 컨테이너의 논리 크기**(1056×880으로 둔 경우 창이 1280×720이든 1920×1080+배율 1.25든 1056×880). 즉 작은 창에서는 필요 이상으로 크게 그리고(낭비), 큰 화면·UI 배율을 올리면 작게 그려 확대된다(흐림). 기본 `own_world_3d=false`이고 `find_world_3d()`가 루트와 같다(같은 World3D를 본다) | 같은 스파이크 |
| S-3 | 한글 폰트 후보 파일 크기 | Jua `Jua-Regular.ttf` **2,119,352 B**(굵기 1개, OFL, Google Fonts, 분류 DISPLAY) · Noto Sans KR 가변 `NotoSansKR[wght].ttf` **10,414,588 B**(OFL) · Pretendard 1.3.9 정적 OTF **약 1.49~1.60 MB/굵기**(Regular 1,574,352 B), TTF 약 2.66~2.87 MB, 가변 TTF 6,739,336 B(OFL) · NanumSquareRound: 이번에 공식 배포 파일 크기를 확인하지 못했다(추정 약 1 MB/굵기, Phase 1 실측) | GitHub API `google/fonts` `ofl/jua`·`ofl/notosanskr` 목록, `orioncactus/pretendard` `packages/pretendard/dist/public/static` 목록 (2026-11-28 조회) |
| S-4 | 블록 카테고리 색 후보의 글자 대비·색각 이상 구분도 | §7.2 표의 값. 대비는 WCAG 2.x 상대 휘도 식, 색 거리는 CIEDE2000, 색각 이상은 Machado(2009) 심각도 1.0 행렬로 모사 | 스크래치 스크립트 `<scratchpad>/B4/palette_check.py` |
| S-5 | 기본 폰트의 한글 | 기본 폰트에 한글이 없고 macOS에서만 OS 대체 폰트로 보인다(시스템 대체를 끈 줄은 두부 □). → 한글 OFL 폰트를 동봉해 테마 기본 폰트로 지정 필수. 폰트를 얕게 `duplicate()`하면 글리프 캐시 공유로 글자가 깨진다 → `FontVariation` 사용 | `docs/architecture/TECH_SPIKE_REPORT.md` §7.3, `spike/screenshots/i18n_ko.png` |
| S-6 | 기존 계약(작성 당시 v0.2 → 수정 라운드 1에서 v0.3 정본으로 갱신) | 퍼즐 3D 배치는 아키텍트가 미결정(U-AR-02)으로 넘김 → **D-037로 해소**(ARCHITECTURE v0.3 §7) · ExecutionController 상태 = ARCHITECTURE v0.3 §5.11 = CODING_ENGINE §6.1의 10개 `IDLE·RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING·SUCCEEDED·FAILED·STOPPED·CLOSED`, 신호 `state_changed`·`node_entered(node_id, generation)`·`run_finished(RunReport)` · Settings v1 필드 · FailureInfo·RunReport·StageResult·RewardGrant 형식 · `TutorialStep.highlight.ui`·`camera_preset`·`map.map_anchor`·대화 `emote` 목록은 UI_UX_SPEC이 정하기로 됨 | ARCHITECTURE §5.11·§6.3~6.6·§7, DATA_MODEL §7.12·§8.2·§10·§11·§12.4 |

스크래치(`<scratchpad>` = 세션 임시 폴더)는 지워질 수 있다. 같은 측정을 Phase 1에서 다시 할 수 있도록 방법을 각 절에 적었고, 자동 검사 도구로 옮길 것을 제안한다(§11.2).

---

## 1. UX 원칙 — 원문 §9.1을 측정 가능한 규칙으로

관련 REQ: REQ-UI-011~017, REQ-UI-801~811, REQ-UI-901, REQ-BRAND-012·014, REQ-PLAY-010·017, REQ-PROG-017(UX 몫)

### 1.1 설계 기준이 되는 사용자 (PRD §2 페르소나 요약)

| 대상 | 화면에서 특히 고려할 점 (PRD §2.2 · 추정 포함) |
|---|---|
| A. 8~9세 첫 코딩("하늘") | 한글은 읽지만 긴 문장은 부담 → **아이콘이 먼저, 글은 짧게**. 마우스 드래그가 서툴다 → **탭(클릭)으로 추가**가 드래그와 같은 대접. 실패가 꾸중처럼 느껴지면 포기 → 실패 표시는 부드럽게(D-026) |
| B. 10~12세 게이머("준서") | "교육용" 느낌이면 이탈 → 실제 게임 같은 연출·반응 속도·3별 도전. 튜토리얼은 건너뛸 수 있게 |
| C. 보호자 + 아이 | 두 사람이 한 화면을 같이 본다 → 큰 요소, 화면 위 위치가 늘 같음(어디를 누르라고 말해 주기 쉬움). 보호자는 광고·결제·개인정보 걱정 없음을 확인하고 싶다 → 보호자 공간(§10) |

### 1.2 원칙별 측정 가능한 규칙

| 원문 §9.1 원칙 | 규칙 ID | 규칙 (수치) | 확인 방법 |
|---|---|---|---|
| 「어린이가 직관적으로 사용할 수 있는 인터페이스」 REQ-UI-011 | UX-R01 | 한 화면에 **주 행동(primary) 버튼은 1개**, 눈에 띄는 버튼은 합쳐 **최대 5개**(예외 2개: 퍼즐 화면 하단 제어 바 6개 Run·Step·Stop·Reset·속도·Hint / 일시정지 메뉴는 목록형 메뉴라 주 행동 1 + 보조 목록 — WF-10). **판정 대상 밖(v0.4.5 — Queen D-058 Q-D1)**: 와이어프레임에 주 행동이 없는 화면(설정 — WF-11)은 주 행동 0개여야 하고, 누를 컨트롤이 하나도 없는 화면(부팅 스플래시·토스트)은 판정하지 않는다. 둘 다 시험의 근거 표(`NO_PRIMARY`·`NOTHING_TO_PRESS`)에 있어야 통과한다 — 새 화면이 조용히 검사 밖으로 빠지지 않게 | 와이어프레임 리뷰(UX-H01), 자동 검사 UX-A06(primary 개수) |
| | UX-R02 | 같은 기능은 **모든 화면에서 같은 자리**: 왼쪽 위 = 뒤로/일시정지, 오른쪽 위 = 보조(설정·가이드), 주 행동 = 아래쪽 또는 가운데 아래 | 휴리스틱 점검 UX-H02 |
| | UX-R03 | 이어하기는 **메인 메뉴에서 클릭 1번**으로 마지막 장소(허브 또는 퍼즐)로 간다. 새 스테이지 시작은 허브에서 **NPC 클릭 → 시작** 2번 | 흐름 표(§2.2) 대조 |
| | UX-R04 | 처음 쓰는 기능은 코치 마크(§5.12)로 **딱 한 번** 알려 준다(다시 보기는 학습 가이드에서) | 튜토리얼 데이터 리뷰 |
| 「큰 버튼과 명확한 아이콘」 REQ-UI-012, REQ-UI-901 | UX-R05 | 누를 수 있는 모든 컨트롤의 **히트 영역 ≥ 64×64 논리 px**(D-016). 편집기 안의 보조 대상(삽입 지점·파라미터 칩·식 슬롯)은 **히트 영역 ≥ 48×48**(보이는 크기보다 크게 잡는다) — §5.3 | 자동 검사 UX-A01 |
| | UX-R06 | 이웃한 두 히트 영역 사이 간격 **≥ 12 px**(퍼즐 하단 제어 바 ≥ 16 px) | UX-A02 |
| | UX-R07 | 버튼 안 아이콘 크기: 64 px 버튼 → 40 px, 88 px 버튼 → 48 px. 아이콘은 단색 실루엣 + 2 px 이상 외곽(§7.6) | 아이콘 리뷰 |
| | UX-R08 | 주 행동 버튼은 **높이 ≥ 80 px**(Regular 88 px), 너비 ≥ 200 px | UX-A01 |
| 「읽기 쉬운 폰트」 REQ-UI-013, REQ-UI-803 | UX-R09 | 아이가 읽는 본문 **≥ 24 px**, 버튼 글자 ≥ 26 px(굵게), 보조 글자(캡션·툴팁) ≥ 22 px, 제목 40~56 px. 글자 크기 `large` 설정 시 ×1.2 | 테마 검사 UX-A04 |
| | UX-R10 | 줄 간격 1.35~1.5, 한 줄 길이 ≤ 한글 24자 / 영어 42자, 본문 정렬 왼쪽(가운데 정렬은 2줄 이하 제목·말풍선만) | 리뷰 |
| | UX-R11 | 글자–배경 대비 ≥ 4.5:1(24 px 이상 굵은 글자는 ≥ 3:1 허용, WCAG "큰 글자"), 고대비 설정 시 ≥ 7:1. **예외(v0.4.23 — 사용자 결정 D-156)**: 발자국 번호(§6.3 "발자국 길")는 지나간 길의 보조 흔적 표시라 **보통 모드에서 4.5:1 밖** — 고대비 모드(불투명 100 %)가 접근 경로다 | 팔레트 대비 계산 UX-A05 |
| 「과도한 텍스트 최소화」 REQ-UI-014 | UX-R12 | 요소별 **최대 글자 수**는 §1.3 표. 퍼즐 화면에 **늘 보이는 문장은 1개**(상단 미션 한 줄), 그 밖의 글은 누를 때만 | 번역 자동 검사 UX-A07 |
| | UX-R13 | 아이에게 말하는 한 문장 ≤ 한글 30자(공백 포함), 한 말풍선 ≤ 2문장. 한자어·외래어 대신 쉬운 말(예: "초기화" → "처음 자리로", §9.4) | 문구 리뷰(GD와 공동) |
| 「시각적인 피드백」 REQ-UI-015 | UX-R14 | 모든 입력에 **100 ms 안에** 눈에 보이는 반응(눌림 상태·하이라이트), Run을 누르면 **300 ms 안에** 캐릭터가 움직이기 시작하거나 "왜 안 되는지"가 보인다 | 프레임 기록 측정(UX-A09) |
| | UX-R15 | 1 s 넘게 걸리는 일(로딩·저장)은 진행 표시를 띄우고, 300 ms 미만이면 띄우지 않는다(깜빡임 방지) | 리뷰 |
| | UX-R16 | 상호작용 피드백 목록(§6·§5의 표 "피드백")의 모든 항목에 시각 반응이 있다 | 체크리스트 UX-H05 |
| 「부드러운 애니메이션」 REQ-UI-016, REQ-UI-804·805 | UX-R17 | 길이 단계: 누름 80~120 ms · 작은 전환(패널 열림) 200~250 ms · 화면 전환 300~500 ms · **모드 전환(허브↔퍼즐 "타일 넘김", GAME_DESIGN §4.3) 0.6~0.8 s** · 축하 연출 ≤ 2.5 s(0.5 s 뒤부터 클릭으로 건너뛰기) | 모션 표(§7.7) 대조 |
| | UX-R18 | UI 애니메이션이 입력을 막는 시간 ≤ 300 ms(축하 연출 제외, 그것도 건너뛰기 가능) | 리뷰 |
| | UX-R19 | 1초에 3번 넘게 번쩍이는 효과 금지, 큰 면적(화면 25% 이상) 밝기 급변 금지 | 효과 목록 리뷰 |
| | UX-R20 | 움직임 줄이기(`accessibility.reduce_motion`)를 켜면 흔들림·카메라 급이동·튀어 오름이 0, 길이는 ×0.5 또는 페이드로 대체 | 시연 |
| 「명확한 성공/실패 표시」 REQ-UI-017, REQ-UI-801·806 | UX-R21 | 성공·실패는 **색 + 모양(아이콘) + 움직임(캐릭터 애니메이션) + 글 + 소리** 중 **소리를 뺀 4개로도** 구별된다(색만·소리만 금지) | 회색조·음소거 시연(UX-H07) |
| | UX-R22 | 실패 표시는 빨간 X·"실패"·"틀렸습니다" 금지. 머리말은 "아깝다!"류(D-026), 색은 부드러운 주황 `oops.orange`(§7.3). **종료 실패·실행 전 검증 문제·블록 수 한도 도달/초과 등 아이 화면의 모든 주의·경고 표시에 빨강을 쓰지 않는다 — 주황**(D-035, Queen QD-9). 빨강 계열 `danger`는 보호자 공간 위험 버튼에만 | 문구·색 리뷰, 테마 검사(실패·경고 색 = `oops.orange`, 빨강 0 — REQ-UI-904) |

### 1.3 텍스트 분량 상한 (UX-R12) — 번역 자동 검사의 기준

글자 수 = 공백 포함 유니코드 문자 수. **ko / en** 상한. 넘으면 자동 검사(UX-A07)가 실패로 알리고, 디자이너·작가가 줄인다(키 범주는 키 접두로 판정 — §9.3).

| 요소 | 키 예 | ko 상한 | en 상한 | 줄 수 |
|---|---|---|---|---|
| 버튼 레이블 | `core.ui.run` | 6 | 14 | 1 (넘치면 85%까지 축소, 그래도 넘치면 오류) |
| 블록 이름(팔레트·프로그램) | `core.block.move_forward.name` | 8 | 18 | 1 (팔레트 Compact는 2줄 허용) |
| NPC·꾸미기 이름(P4-I2 — Queen D-085 Q-I1-1: 블록 이름 행 값) | `<module>.npc.<id>.name` · `<module>.cos.<id>.name` · (v0.4.14) Core 등장인물 `core.npc.<id>.name`(탱글이 — GAME_DESIGN §2.5) · (v0.4.17 — P6) Core 꾸미기 `core.cos.<name>.name`(범주 `core_cos_name`) | 8 | 18 | 1 |
| 탭·칩·배지 | `core.ui.tab.blocks` | 5 | 12 | 1 |
| 화면 제목 | `core.ui.settings.title` | 10 | 24 | 1 |
| 스테이지 제목 | `<module>.stage.<id>.title` | 12 | 28 | 1 |
| 섬 이름 · 미션 제목 · 업적 이름(P4-I2 — Queen D-085 Q-I1-1: 스테이지 제목 행 값) | `<module>.world.name` · `<module>.mission.<id>.title` · `<module>.ach.<id>.name` · (v0.4.17 — P6) Core 업적 `core.ach.<name>.name`(범주 `core_ach_name`) | 12 | 28 | 1 |
| 미션 한 줄(퍼즐 상단) / 목표 요약 | `<module>.stage.<id>.briefing`, `core.goal.*.summary`, `core.mechanic.*`(이름 `.name`은 블록 이름 범주) · (v0.4.14 — Queen D-095 Q-P5-9) 목표 칩 `label_key` = `<module>.stage.<id>.goal.<name>`(DATA_MODEL §7.5 — 기본 요약 대신, 상단 칩 툴팁·미션 패널 칩 글) | 30 | 64 | 1~2 |
| 섬 소개·태그라인 · 학습 목표 · 업적·꾸미기 설명(P4-I2 — Queen D-085 Q-I1-1: 미션 한 줄 행 값, 문장 규칙 함께) | `<module>.world.description` · `<module>.world.tagline` · `<module>.obj.<id>.title`·`.desc` · `<module>.ach.<id>.desc` · `<module>.cos.<id>.desc` · (v0.4.17 — P6) Core `core.ach.<name>.desc`·`core.cos.<name>.desc`(범주 `core_desc`) | 30 | 64 | 1~2 |
| 한 줄 안내(v0.4.5 — Queen D-061 수용, P3-V N-V05): 상태 칩·한 단계 정보·사건·박자 예고·배너 줄 + 편집기 안 안내 줄 (+ P4-I1 — Queen D-084: 월드맵 잠금 조건 줄 · 탐험 HUD 카드·말풍선) | `core.ui.status.*`·`core.ui.step.*`·`core.ui.event.*`·`core.ui.rhythm.*`·`core.ui.banner.*`(+ `core.ui.test_scene.*`·`core.ui.loading.*`) · `core.ui.slot.*`·`core.ui.cursor.*`·`core.ui.block_count`·`core.ui.palette.limit_reached` · `core.unlock.*`(잠금 조건 문장 — DATA_MODEL §3.2) · (v0.4.32) `core.ui.update.card` · `core.ui.profile.full` · `core.ui.hub.{find_npc,talk,use,controls,mission_progress}`(WF-04 — 단추 `core.ui.hub.world_map` 등은 버튼 범주 그대로) | 30 | 64 | 1 |
| 대화 상자 본문(v0.4.5) | `core.dialog.*.body` | 40 | 90 | ≤ 2 |
| NPC 대사 말풍선 1개 | `<module>.mission.<id>.intro.<n>`(+ P4-I1: 같은 말풍선 — `.outro.<n>` · `<module>.npc.<id>.idle.<n>` · `<module>.npc.<id>.board_line`) | 40 | 90 | ≤ 2 |
| 성공 한마디 · 새 블록 카드 맥락 · 튜토리얼 말풍선 · 컷신 자막(P4-I2 — Queen D-085 Q-I1-1: NPC 대사 말풍선 행 값, 문장 규칙 함께) | `<module>.stage.<id>.success` · `<module>.stage.<id>.new_block` · `<module>.tutorial.<stage>.<n>` · `<module>.cutscene.<script>.<n>` | 40 | 90 | ≤ 2 |
| 힌트 1단계 문장 | `<module>.stage.<id>.hint.<n>` | 50 | 110 | ≤ 3 |
| 실패 설명(v0.4.5: 디버거 설명·편집기 거절·경고·반복 실패 줄도 같은 상한) | `core.fail.<code>` · `core.debug.*`·`core.editor.*`·`core.warn.*`·`core.ui.fail.*` | 30 | 64 | ≤ 2 |
| 검증 안내 | `core.validate.<code>` | 30 | 64 | ≤ 2 |
| 블록 한 줄 설명(툴팁) | `core.block.*.desc` | 30 | 64 | ≤ 2 |
| 학습 가이드 긴 설명 | `core.block.*.help`, `core.learn.*` | 120 | 260 | 스크롤 허용 |
| 토스트 | `core.ui.toast.*` | 24 | 52 | ≤ 2(v0.4.1 — WF-14 §2 상자 640×80 = 24 px × 줄 높이 1.45 두 줄. en 52자는 1줄 글 폭 544 px에 들어가지 않는다 — Queen D-046 Q-6·수정 목록 F-14) |
| 보호자용 안내(보호자 공간·설정 설명) | `core.parent.*`, `core.settings.*.desc` · (v0.4.32 — 0.6.0) 「새 버전」 화면의 어른 글 `core.ui.update.*`(관문 · 까닭 · 진행 — 단추와 카드 제목은 아님) | 80 | 170 | ≤ 4 |
| 친구 단추(v0.4.32 — 0.6.0: 별명 + 「친구 바꾸기」 한 줄, 그림과 함께) | `core.ui.menu.profile` | 12 | 28 | 1 |

- **문장 규칙이 함께 걸린다**: 위 상한과 별도로 아이에게 말하는 모든 문구(대사·실패·힌트·코치 마크·검증 안내)는 UX-R13 — **한 문장 ≤ 30자, 한 말풍선 ≤ 2문장** — 을 지킨다. 예: NPC 말풍선은 40자 안이라도 3문장이면 둘로 나눈다(키 `.intro.<n>`을 하나 더 쓴다). 힌트 한 줄 50자는 "두 문장 합계" 상한이며 각 문장은 30자 안(GAME_DESIGN §8.1이 같은 값을 쓰도록 맞춤 — R2-015).
- **세는 법·범주 밖(v0.4.5 — P3-V N-V05, Queen D-061 수용)**: 자리표시자 `{x}`는 2자로 센다. 제품명·슬로건(`core.brand.*`)은 길이 검사 없음(원문 그대로 — TEST_PLAN PS-T13). 위 표의 어느 범주에도 들지 않는 새 키 접두는 **실패**다(범주를 근거와 함께 이 표에 더한다 — 새 접두가 조용히 검사 밖으로 빠지지 않게). 키 접두 → 범주 대응의 기계용 사본 위치는 §9.3 L-3.
- **게임에서 처음 읽는 말풍선**(오프닝 이야기 자막·첫 NPC 대사·첫 코치 마크)은 특히 이 규칙을 지킨다 — 8~9세가 처음 1분에 읽기를 포기하지 않게. 자동 검사 UX-A07이 범주별 상한 + 문장 수(마침표·물음표·느낌표로 센다)를 함께 본다.

en 상한이 ko의 약 2.1~2.2배인 근거: 같은 뜻에서 영어 글자 수가 한국어보다 대략 1.8~2.5배 많다(예: "처음 자리로" 6자 ↔ "Back to start" 13자) — 추정, 실제 번역으로 Phase 4에 보정. 라틴 글자는 한글보다 폭이 좁아(약 0.5~0.6 em vs 1 em, 추정) 화면 폭은 1.0~1.4배 정도가 된다 → 레이아웃 폭은 **en 기준으로 잡는다**(§9.1).

### 1.4 문체(톤) 규칙 — 아이에게 말하는 방식 (BRIEF D-035로 확정 · REQ-UI-904 · GAME_DESIGN §7.8 F5와 공통)

| 누가 말하나 | 문체 | 예 (ko / en) |
|---|---|---|
| 보코·NPC·실행 피드백(실패·경고·힌트·격려)·튜토리얼 | 친근한 반말, 권유형 | "아깝다! 다시 해 볼까?" / "So close! Want to try again?" |
| 화면 버튼·라벨 | 짧은 아이 말(§9.4 사전) | "멈춤", "처음 자리로", "다시 실행" / "Stop", "Reset", "Run again" |
| 시스템 안내(설정·저장·보호자 공간) | 해요체, 짧게 | "저장이 잘 안 됐어요. 어른께 알려 주세요." / "Saving didn't work. Please tell a grown-up." |
| 금지 | 꾸중·비교·압박·**반복 지적** | "틀렸습니다", "실패!", "또?", "또 여기서!", "또 틀렸네"(GAME_DESIGN F5), "왜 못 해", "다른 친구들은…", "시간이 얼마 안 남았어요", 남은 기회·실패 횟수 표시 |

- 주어는 보코("보코가 떨어졌어")로 — 아이를 탓하지 않는다(PRD R-1·D-026). 같은 실패가 되풀이돼도 "또"처럼 **횟수를 짚지 않고**, 보코가 "여기가 어려운 곳이구나!"처럼 함께 고민하는 말로 바꾼다(§6.8).
- 영어는 2~3학년 읽기 수준의 짧은 낱말(추정 기준), 명령형보다 권유형.

### 1.5 아이콘 + 글자 병기 (REQ-UI-810)

- **모든 버튼 = 아이콘 + 글자 레이블**이 기본이다. 아이콘만 있는 버튼은 아래 목록만 허용하고, 그때도 **툴팁(마우스 올림 400 ms 뒤)**과 번역 키 레이블(보조 기술·검사용)을 반드시 가진다. **글만 있는 단추**(언어 카드 · 별명 칩 · 숫자 고르기처럼 글이나 숫자가 곧 고를 것)는 시험 `tests/integration/ui/test_button_icons.gd`의 `EXEMPT` 표에 까닭과 함께 있는 것뿐이다(v0.4.25 — BUG-0113, P8-K).
- 아이콘만 허용 목록(10종): 닫기(✕), 뒤로(←), 일시정지(≡), 되돌리기(↶), 다시하기(↷), 보드 돌려 보기(⟲·⟳), 위에서 보기(🔍), 팔레트 스크롤(▲▼), 음소거(🔇), **Compact 프로그램 머리줄의 ● 기록하기**(v0.4.5 — Queen D-061 CR-F3, P3-F N-F-08: Compact 머리줄 424 px에 글자 칸이 없음. Regular는 아이콘 + 글자). 이 목록을 늘리려면 이 표를 고친다.
- 블록은 **아이콘 + 이름**을 항상 함께 보인다(아이콘만 있는 "작은 블록 보기"는 v1에 없다).

### 1.6 8~9세 읽기 부담을 줄이는 장치

1. **아이콘 먼저**: 목표는 "💎 0/3", "🏁" 같은 아이콘+숫자 칩으로 보여 주고 문장은 미션 패널에만.
2. **문장 대신 미리 보기**: 블록 툴팁에 작은 그림(보코가 한 칸 앞으로 가는 그림)을 붙인다.
3. **같은 말 반복 금지**: 같은 실패를 연속으로 하면 두 번째부터 긴 설명 대신 아이콘 + 보코 말 한 줄 "여기가 어려운 곳이구나! 한 단계씩 같이 볼까?"(`core.ui.fail.repeat`) + 힌트 버튼 강조(§6.8). 되풀이를 짚는 말("또?")은 쓰지 않는다(§1.4 금지).
4. **선택적 읽어 주기(제안, REQ-UI-809 Could, Q-20)**: 설정 `accessibility.read_aloud`(DM-UX-03)를 켜면 미션·힌트·실패 패널 옆에 🔊 버튼이 생기고, 누르면 OS 내장 음성(오프라인)으로 읽는다. Godot `DisplayServer.tts_speak()`를 쓰고 네트워크는 쓰지 않는다. OS마다 한국어 음성이 없을 수 있다(추정 — Phase 6 실기기 확인, 음성이 없으면 버튼을 숨김). **읽는 음성(v0.4.18 — Queen D-114 Q-AX-4, P6-AX N-AX-01)** = 지금 언어 음성 목록의 **첫째**(운영체제가 준 차례). 음성 고르기 설정은 없다. **🔊 단추(v0.4.19 — Queen D-116, P6-AX N-AX-02 · N-AX-09)**: 읽는 동안에도 단추 글은 「읽어 줘」 그대로 두고 아이콘만 ■(멈춤)으로, 풍선 도움말만 「그만 읽기」로 바꾼다(글이 바뀌면 단추 폭이 흔들린다). 설정 「읽어 주기」 줄은 지금 언어의 음성이 없으면 설명까지 숨는다. **읽는 글(v0.4.19 — Queen D-119 BUG-0083, 0.3.1)**: 화면에 보이는 글만 읽는다 — 표시 꼴(`&amp;` 같은 엔티티 · `<…>` 꼴)과 제어 문자는 음성에 넘기기 전에 풀거나 지운다(모듈 글이 읽기 소리 크기·빠르기·멈춤을 바꾸지 못하게).

### 1.7 어린이 관점 확인 (BRIEF §7-8)

| 규칙 | 아이가 겪는 것 |
|---|---|
| UX-R05 64 px | 손이 조금 빗나가도 버튼이 눌린다 |
| UX-R12 문장 1개 | 퍼즐 화면에서 읽을 것이 거의 없고, 그림(보드·블록)을 보며 생각한다 |
| UX-R14 100 ms | 누르면 바로 반응해서 "고장 났나?" 하고 연타하지 않는다 |
| UX-R21·R22 | 실패해도 혼나는 느낌이 없고, 보코가 귀엽게 넘어졌다가 일어난다 |

---

## 2. 화면 목록과 흐름

관련 REQ: REQ-UI-001~010, REQ-PLAY-008~013·015, REQ-MODE-901~904, REQ-PROG-021, REQ-SAFE-903, REQ-BRAND-001·003·005·007·008, REQ-ARCH-020(UX 몫 — UIManager 화면 스택)

### 2.1 화면 목록

원문 §4.1-D의 10개 화면은 모두 그대로 둔다(축소 없음). 흐름에 필요한 화면·오버레이를 추가했다(★ = 추가). 레이어: **S** = 화면(UIRoot, CanvasLayer 10, UIManager 스택), **O** = 오버레이(OverlayRoot, CanvasLayer 50, `process_mode=ALWAYS`), **H** = HUD(콘텐츠 위에 상주) — ARCHITECTURE §7.1.

| # | 화면 ID | 이름 | 원문 | 레이어 | 씬 (ARCHITECTURE §3.4·§10 기준, ★은 제안 경로) | 진입 | REQ · Phase | 와이어프레임 |
|---|---|---|---|---|---|---|---|---|
| 1 | `main_menu` | 메인 메뉴 | Main Menu | S | `presentation/menus/main_menu/main_menu_screen.tscn` | 부팅 후 | UI-001, BRAND-003·005·007·008 · P1(최소)·P4 | WF-02 |
| 2 | `world_map` | 월드 선택(월드맵) | World Selection | S | `presentation/menus/world_map/world_map_screen.tscn` | 메인 메뉴·허브·일시정지 | UI-002, PROG-002 · P4 | WF-03 |
| 3 | `stage_select` | 스테이지 선택 | Stage Selection | S | `presentation/menus/stage_select/stage_select_screen.tscn` | 허브 모험 게시판·월드맵 | UI-003, PROG-003 · P4 | WF-05 |
| 4 | `coding_editor` | 퍼즐 화면(코딩 에디터) | Coding Editor | S | `presentation/editor/coding_editor_screen.tscn` | 미션 패널 「시작!」 | UI-004·018~021, MODE-902 · P3 | WF-06 |
| 5 | `mission_panel` | 미션 패널 | Mission Panel | O(모달) | `presentation/hud/mission_panel.tscn` | NPC 대화 뒤 · 퍼즐 상단 📜 | UI-005, PLAY-009·010 · P4 | WF-07 |
| 6 | `character_status` | 보코 상태(꾸미기·업적·수집 탭) | Character Status | S | `presentation/menus/character_status/character_status_screen.tscn` | 월드맵·허브 HUD 👕 | UI-006, PROG-008~010 · P6 | WF-12 |
| 7 | `reward` | 보상 화면 | Reward Screen | O(모달) | `presentation/menus/reward/reward_screen.tscn` | 스테이지 성공 | UI-007, PROG-005~007 · P4 | WF-09 |
| 8 | `settings` | 설정 | Settings | S(모달 스택) | `presentation/menus/settings/settings_screen.tscn` | 메인 메뉴·일시정지·월드맵 ⚙ | UI-008, SAVE-002, L10N-005 · P1(최소)·P4 | WF-11 |
| 9 | `pause` | 일시정지 메뉴 | Pause Menu | O(모달) | `presentation/menus/pause/pause_menu.tscn` | Esc · ≡ (허브·퍼즐) | UI-009, EXEC-022 · P4 | WF-10 |
| 10 | `learning_guide` | 학습 가이드 | Learning Guide | S(모달 스택) | `presentation/menus/learning_guide/learning_guide_screen.tscn` | 퍼즐 📖 · 일시정지 · 월드맵 | UI-010, PROG-022 · P6 | WF-13 |
| 11★ | `boot` | 부팅 스플래시 | — | S | `presentation/menus/boot/boot_splash.tscn` | 앱 시작 | BRAND-007·008, PERF-013 · P1 | WF-01 |
| 12★ | `first_run` | 첫 실행(언어·별명) | — | S | `presentation/menus/first_run/first_run_screen.tscn` | 저장 없음 + 첫 실행 | SAFE-001·905, PROG-021 · P4 | WF-01 |
| 13★ | `loading` | 로딩·전환 | — | O | `presentation/ui/overlays/loading_overlay.tscn` | 월드·스테이지 전환 | UX-R15, PERF-013·014 · P1 | WF-14 |
| 14★ | `explore_hud` | 탐험 HUD(v0.4.8 — 화면 ID `hub` → `explore_hud`: Route `HUB`·world.json `hub`와 이름이 겹치지 않게, Queen D-074 단계 0 목록 4) | — | H | `presentation/hud/explore_hud.tscn` | 월드 진입(허브) | MODE-901, PLAY-008 · P4 | WF-04 |
| 15★ | `dialogue` | NPC 대화 상자 | — | O | `presentation/hud/dialogue_box.tscn` | 허브 NPC 상호작용 | PLAY-009, MOD-007·008 · P4 | WF-04 |
| 16★ | `hint_card` · `failure_panel` · `coach` · `new_block_card` · `param_popover` | 퍼즐 위 오버레이 5종 | — | O(퍼즐 안) | `presentation/hud/hint_card.tscn` 등 (§3 표) | 퍼즐 중 | PROG-018·019·021, EXEC-016·017 · P3~P6 | WF-08 |
| 17★ | `parent_corner` | 보호자 공간 | — | S | `presentation/menus/parent/parent_corner_screen.tscn` | 메인 메뉴 👪 · 설정 | PLAY-006, PROG-022, SAFE-* · P6 | WF-11 |
| 18★ | `confirm` · `notice` · `toast` · `break_reminder` | 공용 대화 상자·알림 | — | O | `presentation/ui/overlays/*.tscn` | 위험 동작·저장 실패·업적 | UI-811, SAFE-803 · P1~P6 | WF-14 |
| 19★ | `boot_error` | 시작 오류(코어 데이터 손상) | — | S | `presentation/menus/boot/boot_error_screen.tscn` | 부팅 실패 | ARCHITECTURE §8 · P1 | WF-14 |
| 20★ | `cutscene` | 컷신 자막·건너뛰기 띠(오프닝 이야기 등) | — | O | `presentation/hud/cutscene_overlay.tscn`(제안) — 3D 연출은 HookHost가 부르는 모듈 `cutscene` 훅(ARCHITECTURE §5.12), 이 오버레이는 `CutsceneFacade.show_line()` 자막과 건너뛰기만 그린다 | 월드 첫 진입(`hub.intro_cutscene`, trigger `world_intro`) · 미션 시작·완료 · 월드 완료(`completion.cutscene`, trigger `world_complete`) · 다시 보기 | PLAY-008·015(이야기), PROG-021 · P4(오프닝)·**P5(월드 완료 — v0.4.13, OD-26 · §2.4 월드 완료 흐름)**·P6(미션 컷신) | WF-01 §3 |
| 21★ | `ending` | 끝 화면(엔딩 뒤 — 모은 별·끝낸 섬·월드맵으로) | — | O(모달) | `presentation/menus/ending/ending_screen.tscn`(v0.4.13 제안 — 구현 P5-E1) — args `{world_id}` | 이야기의 마지막 월드(`completion.finale`)의 월드 완료 컷신 뒤 1회 | PLAY-015(이야기), BRAND-018 · P5 | §2.4 월드 완료 흐름 |
| 22★ | `studio` · `studio_editor` · `studio_name` · `studio_result` | 스튜디오(내 목록 · 만들기 · 이름 짓기 · 해 본 결과) | — | S · S · O(모달) · O(모달) | `presentation/studio/*.tscn` | 월드맵 위 막대 「스튜디오」(Core 0.4.0) | 사용자 요청(2026-12-23 — BRIEF D-187 · D-188) | `STUDIO.md` 3절 · 6.2절 |

추가 화면의 근거: ★11·13 = 원문 §10 「초기 로딩 최소화」를 체감 지연 없이 보여 주기 + 브랜드 노출(REQ-BRAND-007·008), ★12 = 언어 선택·튜토리얼 진입(REQ-PROG-021), ★21 = 사용자 결정 OD-26(D-093 — 마지막 도전 성공 때 엔딩)과 GAME_DESIGN §2.4 "다음 섬으로!"(새 월드 모듈이 꽂히는 자리를 이야기로), ★20 = 원문 §2.2 「코딩을 이용해서 모험을 해결하는 것이 게임의 핵심 재미」 — 왜 블록을 놓는지를 이야기로 먼저 보여 주는 오프닝(GAME_DESIGN §2.2, R2-008), ★14·15 = D-004 탐험 모드와 원문 §2.2-② 「NPC가 미션을 제공」, ★16 = 원문 §5.3·§8의 실패 원인·힌트·튜토리얼, ★17 = 원문 §2.1 「부모와 함께」(PRD I-08 기본안 (2) — 사용자 확인 Q-10), ★18·19 = 원문 §16-9 오류 처리와 REQ-UI-811. **계정·로그인·결제 화면은 없다**(REQ-SAFE-903·904).

**P6 새 화면 4 — 계약**(v0.4.17 — P6 단계 0, Queen D-111 · 계획 단계 0 목록 6. 위 표 #6·#10·#17·#18의 씬 경로 그대로. UIManager 등록 = ARCHITECTURE §5.15 — 그 씬과 같은 커밋에 넣는다. **GameState에 새 Overlay 값 없음** — 넷 다 흐름을 바꾸지 않는 UI 스택 화면):

| 화면 ID | UIManager | 인수(args) | 입구(부르는 곳) | 닫기 | 규칙 · 작업자 |
|---|---|---|---|---|---|
| `character_status` | SCREENS · `push` | `{tab: StringName}` = `record`·`wardrobe`·`achievements`·`collection`(WF-12 탭, 없으면 `wardrobe`) | 월드맵 👕 · 탐험 HUD 👕(허브 — 위에 push, 허브 HUD는 덮여 숨음) | 「뒤로」·Esc = `pop` | 상점 = 게임 코인만(사기·입기 = `ProgressionService.buy_cosmetic`·`equip_cosmetic` — ARCHITECTURE §5.14.10). 읽기 전용 저장이면 사기·입기 단추가 안내 토스트로 끝남(PS-6). 사기 확인 = **화면 안 상자**(공용 `confirm` 모달이 아님 — WF-12, v0.4.18 Queen D-115 Q-CS-1) · P6-CS |
| `learning_guide` | SCREENS · `push`(설정과 같은 "S(모달 스택)") | `{tab: StringName, stage_id: StringName}` — tab = `blocks`·`learned`·`journal`·`parents`·`tutorial`(WF-13, 없으면 `blocks`) · stage_id = 퍼즐에서 열면 그 스테이지(없으면 `&""`) | 퍼즐 📖(편집 중만 — 실행 중에는 📖 비활성, 편집기 실행 잠금과 같다) · 일시정지 「📖」(PAUSED 위 push — PAUSED 그대로. 화면 표에 `learning_guide`가 없으면 단추를 만들지 않는다 — v0.4.18 Queen D-115 Q-LG-1) · 월드맵 📖(탭 `blocks` · stage_id 없음 — v0.4.19 Queen D-116 CR-I0-6) | 「뒤로」·Esc = `pop` | 퍼즐 화면은 덮이는 동안 처리 중지(push 규칙). 본 블록만(`seen_blocks`). 일시정지에서 연 노트는 탭 `blocks`로 연다(퍼즐 일시정지면 stage_id = 그 스테이지 — v0.4.19 P6-LG N-LG-11) · P6-LG |
| `parent_corner` | SCREENS · `push` | `{}` | 메인 메뉴 👪(2초 꾹 누르기 관문을 지난 뒤 — WF-11 §2 · 10.2절, v0.4.18 P6-PC CR-PC-5) · 설정 「👪 보호자」 탭의 단추 하나(v0.4.19 — Queen D-116 CR-I0-5, WF-11 §1) | 「뒤로」·Esc = `pop` | 해요체 · 쉬어 가기 간격(`parental.break_reminder_min` 0·20·30·45) · 플레이 시간(`stats.play_time_sec`) · 진행 지우기는 **메인 메뉴에서 열었고 저장을 쓸 수 있을 때만**(그 밖엔 꾹 단추 꺼짐 + 까닭 한 줄 — v0.4.19 P6-PC N-PC-06, WF-11 §2) · P6-PC |
| `break_reminder` | MODALS · `open_modal` | `{minutes: int}`(설정된 간격) | 쉬어 가기 시계(P6-PC — `presentation/ui/overlays/break_reminder*`): 마지막 카드(없으면 실행 시작) 뒤로 메인 메뉴 밖·창이 앞·일시정지 아님 시간이 간격에 닿으면 | 「계속하기」 하나(강제 종료 없음) | **미룸**: 퍼즐이 실행 중(실행·한 단계·빠른 실행 — 결과가 나오기 전)이면 실행이 끝날 때까지, 다른 모달(보상·대화·컷신 등)이 떠 있으면 닫힐 때까지 — 그 뒤 곧바로 한 번. 간격에 닿았을 때 메인 메뉴처럼 시간을 재지 않는 곳에 있으면 **다시 놀 때** 곧바로 한 번(v0.4.18 Queen D-115 Q-PC-3). 간격 0 = 끔. **세는 시간 · 미룸 세부(v0.4.19 — Queen D-116, P6-PC N-PC-07 · N-PC-08)**: 시간은 흐름이 메인 메뉴·부팅 밖 ∧ 창이 앞 ∧ 일시정지 아님 ∧ 카드가 없을 때만 센다(플레이 시간 시계와 같은 규칙 한 곳 — ARCHITECTURE §5.14.10 `PlayTimeClock`). 미룸에는 전환 중과 **결과 흐름**(보상 모달이 열리기 전 지연 포함 — 성공 직후 카드가 먼저 뜨고 보상이 그 위에 쌓이지 않게)도 든다. 간격을 바꾸거나 카드가 닫히면 0부터 다시 센다. **"다른 모달"(v0.4.19 — Queen D-119 BUG-0076, 0.3.1)** = UIManager 스택의 모달만이 아니라 스택 밖 겹창(새 블록 카드 · 코치 말풍선 · 허브 대화 · 미션 패널 · 컷신)도 — 그 화면이 열림을 알린다. 시험 ES-T15 |

**이름 표기**(REQ-BRAND-001·003·004·005): 창 제목(`Window.title`)·부팅 스플래시·메인 메뉴 타이틀·설정 ℹ 정보 탭에 나오는 이름은 프로젝트·브랜드 **BoKo**(ko 화면 브랜드명 "보코"), 제품명 **"BoKo – Coding Adventure"**(대시 – 그대로)뿐이다. 모두 `core.brand.*` 키로만 넣고(§9.3 L-1 — 하드코딩 금지), 다른 이름(옛 가칭 포함)은 화면 어디에도 없다.

### 2.2 화면 전환 다이어그램

```mermaid
flowchart TD
    BOOT["boot<br/>로고 · CODE · PLAY · EXPLORE"] -->|저장 없음| FR["first_run<br/>언어 · 별명(선택)"]
    BOOT -->|저장 있음| MM["main_menu"]
    BOOT -->|코어 데이터 손상| BE["boot_error"]
    FR -->|W1 허브 첫 진입| OP["cutscene: 오프닝 이야기<br/>(W1 hub.intro_cutscene · 30~40 s · 언제든 ⏭ 건너뛰기)"]
    OP -->|끝 · 건너뛰기| HUB
    MM -->|▶ 이어하기 · 1클릭| LAST{"마지막 장소"}
    LAST -->|허브| HUB
    LAST -->|퍼즐 초안 있음| CE
    MM -->|🗺 월드맵| WM["world_map"]
    MM -->|⚙| SET["settings"]
    MM -->|👪| PC["parent_corner"]
    MM -->|✕ 끝내기| QUIT(["앱 종료 확인"])
    WM -->|열린 섬 선택 → 들어가기| HUB["hub (탐험 모드 + explore_hud)"]
    WM -->|📋 스테이지 목록| SS["stage_select"]
    WM -->|👕| CS["character_status"]
    HUB -->|NPC 클릭/상호작용| DLG["dialogue"]
    DLG --> MP["mission_panel (offer)"]
    MP -->|시작!| CE["coding_editor (퍼즐 모드)"]
    MP -->|나중에| HUB
    HUB -->|모험 게시판| SS
    SS -->|스테이지 타일| MP
    CE -->|📜| MP2["mission_panel (다시 보기)"]
    MP2 --> CE
    CE -->|성공| RW["reward"]
    RW -->|다음 단계 ▶| CE
    RW -->|다시 하기 ↺| CE
    RW -->|섬으로 🏝| HUB
    RW -->|"월드를 처음 완료 · 다음으로·섬으로 (v0.4.13)"| WC["cutscene: 월드 완료<br/>(completion.cutscene · trigger world_complete · ⏭ 건너뛰기)"]
    WC -->|이야기의 마지막 월드| END["ending 끝 화면"]
    WC -->|그 밖| WM
    END -->|🗺 월드맵| WM
    CE -->|Esc / ≡| PAUSE["pause"]
    HUB -->|Esc / ≡| PAUSE
    PAUSE -->|계속| BACK(["원래 화면"])
    PAUSE -->|"⟳ 다시 실행 (퍼즐: Restart)"| CE
    PAUSE -->|"↺ 처음 자리로 (퍼즐: Reset)"| CE
    PAUSE -->|섬으로 / 월드맵| HUB
    PAUSE -->|월드맵| WM
    PAUSE -->|메인 메뉴| MM
    PAUSE -->|⚙ / 📖| SET
    CE -->|📖| LG["learning_guide"]
    PAUSE --> LG
    HUB -->|🗺| WM
    HUB -->|👕| CS
    SET -->|👪 보호자 공간| PC
    WM -->|섬 카드 🎬 이야기 다시 보기| OP2["cutscene: 다시 보기<br/>(그 섬 허브에서 · 진행 기록 안 바뀜)"]
    OP2 --> HUB
```

- 허브와 퍼즐 사이 이동(→ CE, → HUB)은 항상 `loading` 오버레이의 **"타일 넘김" 전환**(화면이 발판 타일 모양으로 뒤집히며 바뀜, 0.8 s — GAME_DESIGN §4.3)을 거친다. 그 밖의 화면 전환은 구름 와이프 300 ms. 로딩이 전환 시간 안에 끝나면 진행 표시는 띄우지 않는다(UX-R15).
- 「다음 단계 ▶」는 같은 미션의 다음 스테이지가 있으면 바로 퍼즐로, 미션이 끝났으면 허브로 돌아가 NPC 완료 대사(`outro_keys`)를 보여 준다(REQ-MODE-904).
- 월드 완료 조건을 처음 채운 스테이지(그 월드가 `completion.cutscene`·`completion.finale`을 선언했을 때)는 보상 화면 뒤 그 섬 허브에서 월드 완료 컷신 → (마지막 월드면 끝 화면) → 월드맵 — §2.4 "월드 완료 흐름 · 엔딩"(v0.4.13).
- 퍼즐 성공 후 새 월드가 열리면 보상 화면이 "새 섬이 열렸어!" 카드를 보여 주고 「섬으로」 대신 「새 섬 보러 가기」(월드맵)를 주 행동으로 바꾼다.

### 2.3 GameManager 상태 ↔ 화면, UIManager 스택 규칙 (REQ-ARCH-020 UX 몫 — 화면 열기·닫기·쌓기·해상도 대응, ARCHITECTURE v0.3 §3.1)

| GameManager 상태(ARCHITECTURE §3.1) | 콘텐츠(ContentRoot) | 화면(UIRoot) | 상주 HUD/오버레이 |
|---|---|---|---|
| BOOT | 없음 | `boot` | — |
| MAIN_MENU | 메뉴 배경 3D(떠 있는 섬 위 보코 idle) | `main_menu` (+ `first_run`, `settings`, `parent_corner` push) | — |
| WORLD_MAP | 월드맵 3D(섬들 + 고른 섬 위 보코 — v0.4.24) | `world_map` (+ `stage_select`, `character_status` push) | — |
| HUB | 월드 허브 3D(탐험) | — | `explore_hud`, `dialogue`·`mission_panel` 모달 |
| PUZZLE | **없음** — 퍼즐 3D는 `coding_editor`의 BoardViewport 안(§4.6, ADR-0020) | `coding_editor` | `hint_card`·`failure_panel`·`coach`·`mission_panel` |
| RESULT | (퍼즐 유지) | `coding_editor` 위 `reward` 모달 | — |
| PAUSED·SETTINGS(겹침) | 유지(트리 일시정지) | — | `pause` → `settings`/`learning_guide` push |

UIManager 규칙:

1. **스택**: `replace(screen)`은 메인 흐름 이동(메뉴 ↔ 월드맵 ↔ 퍼즐), `push(screen)`은 되돌아올 화면(설정·학습 가이드·보호자 공간·스테이지 선택·보코 상태), `pop()`은 뒤로.
2. **모달은 한 번에 하나**(확인 대화 상자는 예외로 모달 위에 1개 더). 모달이 떠 있으면 아래 화면 입력을 막고, 배경을 50% 어둡게(`#1E2A3B` 50%).
3. **뒤로 규칙**: 맨 위 모달 닫기 → 없으면 `push`된 화면 `pop` → 없으면 허브·퍼즐에서는 일시정지 메뉴 열기, 월드맵에서는 메인 메뉴로. 같은 규칙을 Esc 키와 화면 왼쪽 위 ← 버튼이 공유한다. **모달에서 Backspace(v0.4.18 — Queen D-115 Q-CS-3, P6-CS N-CS-09)**: 맨 위가 모달이면 Backspace는 뒤로가 아니다(아무 일 없음 — Esc는 그대로 닫는다. 편집기에서 블록을 지우던 손이 일시정지·보상·확인 상자를 닫지 않게). 모달이 아닌 push 화면(설정·보코 상태 등)에서는 Backspace도 뒤로(ADR-0026). 화면 안 상자(보코 상태 구매 확인 등)도 같은 규칙(UIManager `is_backspace_back` — ARCHITECTURE §5.15).
4. **토스트**는 큐(동시에 1개, 2.5 s, 업적·저장 실패·되돌리기 안내). **자리(v0.4.28)**: 글 너비(≤ 640) × 높이 64 이상의 작은 상자를 제목 · 탭 · 고정 단추를 덮지 않는 자리에 놓는다(넘기는 목록 위는 잠깐 덮을 수 있고 클릭은 지나간다). 모달 · 카드 · 컷신이 떠 있으면 보통 토스트는 **기다린다** — 저장 실패와 되돌리기만 단추를 비켜 바로 뜬다. 월드맵에서는 섬 카드가 아니라 보코 반대쪽 하늘에 뜬다. **업적 토스트(v0.4.19 — Queen D-116, P6-CS N-CS-08)**: 「새 배지! {이름}」(이름 = 업적 이름 키 — 언어를 바꾸면 따라감). 같은 평가에서 보상 화면 배지 카드로 보이는 업적은 토스트를 건너뛴다(한 번만). 보상 모달이 떠 있는 동안 업적 토스트는 기다리고(이미 떠 있던 것도 거둬 맨 앞으로), 다른 토스트(저장 실패 등)는 그대로 뜬다 — 모달이 닫히면 차례로. **강제 종료 뒤(v0.4.20 — Queen D-119 · D-120 BUG-0086, Core 0.3.1)**: 실행 시작에서 열린 업적은 알리기 **전에** 저장한다 — 강제 종료 뒤 다시 켜도 같은 배지 토스트는 한 번(저장이 실패하면 메모리에 두고 다음 저장에).
5. **입력 문맥**(InputManager EXPLORE/PUZZLE/UI_MODAL, ARCHITECTURE §3.1): 모달이 열리면 UI_MODAL을 push → 탐험 이동 키가 캐릭터를 움직이지 않는다. 퍼즐에서는 이동 키가 처음부터 캐릭터를 움직이지 않는다(REQ-MODE-902).
6. **키보드 초점 돌려주기(v0.4.19 — Queen D-116 CR-I0-4 · BUG-0067, D-119 BUG-0075)**: push로 덮인 화면의 키보드 초점을 적어 두었다가 pop으로 다시 드러낼 때 돌려준다 — 그 사이 다른 것이 초점을 잡았거나 그 컨트롤이 사라졌·숨었으면 그대로 둔다. 모달도 같다: 열 때 아래 화면의 초점을 적고 닫을 때 돌려준다(모달을 연 쪽이 그 사이 초점을 다시 잡았으면 덮어쓰지 않음 — 모달 몫 = Core 0.3.1 BUG-0075). 키보드만 쓰는 아이가 화면을 닫은 뒤 길을 잃지 않게.

### 2.4 대표 흐름

**첫 실행(새 아이)** — 목표: 앱 실행부터 **첫 Run까지 3분 이내**(PRD §7.3 P4 목표, 추정). 흐름은 GAME_DESIGN §8.4 "처음 10분"과 **하나로** 맞춘다(R2-008): **언어 → 별명 → 오프닝 이야기 → W1 허브**.

1. `boot`(최대 2 s, 클릭하면 건너뜀) → 2. `first_run` ① 언어 카드(OS 언어로 미리 선택, "한국어 / English" 두 버튼) ② 별명(선택, 「건너뛰기」가 기본 강조 — Q-14) → 3. **오프닝 이야기**(`cutscene` 오버레이, 30~40 s — GAME_DESIGN §2.2의 블록바람·탱글이의 재채기·블록 주머니·루미의 부탁): W1 허브를 불러온 뒤 **월드 첫 진입 컷신 = W1 world.json `hub.intro_cutscene`**(trigger `world_intro`, `hook=cutscene` Script Hook — D-008, DATA_MODEL §8.2·§9.5 S-7)으로 재생 → 4. 컷신이 끝나거나 건너뛰면 바로 W1 허브(모험섬) 탐험, 첫 NPC(루미 — GAME_DESIGN §3.6)가 바로 앞에 서 있고 머리 위 「!」 → 5. 대화 2줄 → 미션 패널 「시작!」 → 6. 튜토리얼 스테이지(`kind=tutorial`): 코치 마크가 블록 1개 넣기 → 「실행」을 안내.

**오프닝 이야기(컷신) 규칙** — 화면 배치는 WF-01 §3:

| 규칙 | 내용 |
|---|---|
| 언제 재생 | 월드 허브 **첫 진입** 1회 = `progress.worlds.<world_id>.first_entered_at`이 비어 있을 때(DATA_MODEL §12.3). 재생을 **시작할 때** 값을 기록한다(건너뛰어도, 도중에 앱을 꺼도 다시 강제로 보여 주지 않음 — 다시 보기로 볼 수 있다). W1에서는 이것이 곧 "오프닝 이야기"이고, W2~W4는 각 섬의 짧은 첫 진입 컷신(있으면) |
| 건너뛰기 | **언제든**(첫 프레임부터) 오른쪽 위 「⏭ 건너뛰기」(`core.ui.skip`, 160×64, 아이콘+글자) 또는 Esc → 확인 없이 즉시 끝. HookHost가 훅의 `on_skipped()`를 부르고 `cutscene_finished(script_id, skipped = true)`(ARCHITECTURE §5.12) → 허브 조작으로. 건너뛴 직후 토스트 1회 "이야기는 섬 카드에서 다시 볼 수 있어"(`core.ui.toast.story_replay`, ≤ 24자) |
| 넘기기 | 클릭·Space·Enter = 지금 자막 말풍선의 남은 글자를 바로 다 보이기(타자 효과 생략). 장면 진행 시간은 훅이 정한다(`CutsceneFacade.schedule`) — 아이가 클릭을 연타해도 건너뛰기가 되지 않는다(건너뛰기는 버튼·Esc로만) |
| 자막 | `CutsceneFacade.show_line(speaker, loc_key)` → 화면 아래 가운데 `SpeechBubble`(최대 너비 960, `body` 24 px + 말하는 이 얼굴 88 — v0.4.28: 그 친구의 **3D 초상**과 그 친구 색의 이름표. 탱글이 · 보코도 있고 내레이션은 얼굴이 없다). 자막 키는 모듈 키(`<module_id>.…`, 영역은 GAME_DESIGN·W1 데이터가 정함). 한 말풍선 ≤ 2문장·한 문장 ≤ 30자·말풍선 40자(§1.3, UX-R13) — 게임에서 처음 읽는 글이므로 특히 지킨다 |
| 화면 | 위아래 검은 띠 없이 3D 전체 화면(루트 뷰포트 — 허브와 같은 장면). HUD·미션 카드·조작 안내 카드는 숨기고, 끝나면 페이드 300 ms로 나타난다. 움직임 줄이기면 카메라 이동은 컷(UX-R20) |
| 소리 없이 | 자막이 항상 나오므로 음소거로도 이야기를 안다(REQ-UI-806) |
| 다시 보기 | 월드맵 섬 카드의 「🎬 이야기 다시 보기」(그 섬에 한 번 들어간 뒤에만 보임 — WF-03) → 그 섬 허브로 전환 후 같은 컷신을 trigger `world_intro`로 재생, 끝나면 그 허브에 머문다. 그 섬에 완료 컷신도 볼 수 있으면(완료 기록이 있을 때) 먼저 「처음 이야기」·「마지막 이야기」 고르기 칸(v0.4.13 — 아래 "월드 완료 흐름 · 엔딩" 다시 보기 행). 배움 노트 📒 탐험 일지에도 같은 목록(퍼즐 중에 연 배움 노트에서는 비활성 + 툴팁 "섬에서 볼 수 있어" — 퍼즐을 갑자기 떠나지 않게). 다시 보기는 진행·보상·`first_entered_at`을 바꾸지 않는다 |
| 훅이 없거나 실패 | **v0.4.8(Queen D-074 Q-P4-9 — U-UX-20 해소)**: 데이터가 컷신을 선언했는데(`hub.intro_cutscene` 등에 `script_id`) 훅을 쓸 수 없으면(로드 실패·실행 오류(S-9)·시간 초과) HookHost가 **Core 기본 그림 카드 위에 자막 키 `<module_id>.cutscene.<script_id>.1`부터 키가 없을 때까지 차례로** 보여 준다(ARCHITECTURE §5.12.4 — 실패 경로 전용, 새 필드 없음, 아이에게 오류 표시 없음). 건너뛰기·넘기기·자막 규칙은 위와 같다. 컷신을 선언하지 않은 자리(`intro_cutscene: null`)는 컷신 없이 바로 허브 |

**월드 완료 흐름 · 엔딩**(v0.4.13 — Phase 5 착수 계약, 사용자 OD-26(D-093) · Queen D-095 Q-P5-3. 흐름 상태 = ARCHITECTURE GameManager 규칙 GM-8, 데이터 = DATA_MODEL §8.2 `completion.cutscene`·`completion.finale`, §11.1 `world_completed`. **module_id를 Core에 쓰지 않는다** — 어느 월드가 마지막인지도 데이터가 정한다, R-8):

| 규칙 | 내용 |
|---|---|
| 언제 | 성공한 스테이지의 결과가 그 월드 완료 조건을 **처음** 충족했을 때(`RewardGrant.world_completed` = 그 world_id — 보상 규칙 5와 같은 조건, 1회) **그리고** 그 월드가 `completion.cutscene` 또는 `completion.finale`을 선언했을 때만. 둘 다 없으면 지금 흐름 그대로(다음으로·섬으로 — 이 절 위 흐름도) |
| 보상 화면 | 단추 셋·주 행동 규칙은 그대로(§6.12 — 미션 마지막 스테이지면 「🏝 섬으로」가 주 행동). 한 줄 더: "🎬 섬에 이야기가 기다려!"(`core.ui.banner.reward_world_story` — 제안 키·한 줄 범주). 「다음으로」·「섬으로」 = **월드 완료 흐름으로**(다음 스테이지를 열지 않는다), 「↺ 다시 하기」 = 흐름을 **미룬다** — 같은 세션에서 다음에 퍼즐을 떠날 때(다음으로·섬으로·일시정지의 섬으로·월드맵) 흐름이 이어진다 |
| 순서 | 그 섬 허브로(타일 넘김 전환) → ① 미션 완료 대사(`outro_keys` — 있으면, 미션 끝과 같음) → ② **월드 완료 컷신** `completion.cutscene`(trigger `world_complete` — 컷신 훅이 `CutsceneContext.trigger`로 안다) → ③ `finale` 월드면 **끝 화면** `ending` → ④ **월드맵**(GameManager `open_world_map` — HUB에서 T5). 마지막 장소(`last_location`)는 그 허브 그대로 |
| 건너뛰기·넘기기·자막 | 오프닝 컷신과 같은 규칙(위 표 — ⏭·Esc 언제든 확인 없이, 클릭·Space·Enter = 남은 글자 보이기). 건너뛰면 ③(finale) 또는 ④로. 건너뛴 직후 토스트 `core.ui.toast.story_replay` 1회(같은 키) |
| 훅이 없거나 실패 | 오프닝과 같은 **대체 카드**(Core 그림 카드 + `<module_id>.cutscene.<script_id>.1`부터 키가 없을 때까지 — Q-P4-9 실패 경로 전용, 아이에게 오류 표시 없음). 60 s 상한을 넘으면 강제 종료 후 ③·④로(대체 카드를 다시 틀지 않는다 — ARCHITECTURE HH-3). `finale`만 있고 컷신 선언이 없으면 ②를 건너뛴다 |
| 끝 화면 `ending`(★21) | `finale` 월드만. 모달(O). 제목 `core.ui.ending.title`(제목 범주 — 예 "모험을 끝냈어!") · 한 줄 `core.ui.banner.ending_line`(예 "새 섬이 나타나면 또 만나!" — v0.4.16 RB-09: "꽂히면"은 개발 쪽 비유라 아이 말로 · GAME_DESIGN 2.4절 "다음 섬으로!"와 같은 뜻, 새 월드 모듈 자리를 이야기로) · 모은 별 ⭐ n(진행 보기 전체 별 합) · 끝낸 섬 n / 등록된 섬 m(등록 월드 수로 계산 — 섬 수에 고정되지 않음, MODULE_SYSTEM 10.2절 전제) · 단추 하나 「🗺 월드맵」(`core.ui.ending.to_map`, 주 행동 280×88). 입력 = 보상 화면과 같은 0.5 s 지킴이(§6.12 RB-10) 뒤 Enter·Space·클릭·Esc = 월드맵. 움직임 줄이기 = 멈춘 그림. **글 폭(v0.4.15 — CD-5)**: 카드 폭(Regular 960 · Compact 840, 화면 − 2×24 이하) 밖으로 늘지 않는다 — 제목·한 줄은 안쪽 폭에서 줄바꿈, 별·끝낸 섬 두 칸은 흐름 줄(넘치면 둘째가 다음 줄), 한 칸이 안쪽 폭을 넘으면 그 글만 줄바꿈(언어·글자 크기가 바뀌면 다시 잰다 — §9.1 말줄임 금지). 문체 = 반말 권유형(§1.4). 키 이름은 제안(문장·범주 확정 = 구현 작업자 — `text_limits.json`) |
| 진행 | 이 흐름은 진행·보상을 바꾸지 않는다(확정·저장은 ENDING 진입 때 이미 — ARCHITECTURE ST-1). "처음 1회" 판단 = `world_completed`(저장된 완료 기록에서 나온 값) — 흐름 전에 앱을 끄거나 메인 메뉴로 가면 다시 틀지 않는다(아래 다시 보기로 볼 수 있다 — 오프닝 "시작할 때 기록"과 같은 정신) |
| 다시 보기 | 월드맵 섬 카드 「🎬 이야기 보기」(WF-03): 그 섬에 **오프닝**(`hub.intro_cutscene` — 첫 진입 기록이 있을 때)과 **완료 컷신**(`completion.cutscene` — 그 월드 완료 기록이 있을 때)이 둘 다 볼 수 있으면 작은 고르기 칸 「처음 이야기」(`core.ui.map.story_intro`)·「마지막 이야기」(`core.ui.map.story_complete`), 하나만이면 바로 그것. 완료 컷신 다시 보기 = GameManager `replay_world_complete`(전이표 T6c) — 그 섬 허브로 전환해 trigger `world_complete`로 틀고 **그 허브에 머문다**(끝 화면·월드맵 이동 없음, 진행 불변). 키보드: 고르기 칸 ↑↓·Enter, Esc = 닫기 |

**이어하기** — 메인 메뉴 「▶ 이어하기」 1클릭 → `progress.last_location`의 허브, 또는 퍼즐 초안(`drafts`)이 있는 스테이지에서 종료했으면 그 퍼즐로(초안 블록 그대로, 보드는 처음 자리).

**실패 → 고쳐서 성공**(원문 §2.3 방식 B) — §6.8·§6.10.

---

## 3. 화면별 와이어프레임

관련 REQ: REQ-UI-001~010·018·019, REQ-PROC-010(원문 §13 Phase 0 「UI/UX 와이어프레임」·산출물 UI_UX_SPEC.md) — 화면별 REQ는 각 파일 머리에

### 3.1 읽는 법

- 와이어프레임은 `docs/game-design/wireframes/WF-*.md`에 화면(묶음)별로 둔다. 각 파일 = ASCII 배치(Regular 1920×1080 논리, Compact 차이) + **요소 표**(크기·아이콘·로컬라이즈 키) + **상태**(기본·비활성·진행 중·오류) + **입력 → 출력 이벤트**(어느 서비스·신호로 가는가) + 어린이 관점 한 줄.
- ASCII는 비율이 정확하지 않다. **수치는 표가 정본**이다. 퍼즐 화면 수치의 정본은 이 문서 §4.
- 이름·대사·수치(월드 "모험섬", NPC "루미", 코인 +10 등)는 GAME_DESIGN 초안에서 가져온 **자리 채움 예시**다 — 확정값은 GAME_DESIGN·월드 데이터가 정본이다.
- 버튼 레이블 키는 `core.ui.*`, 대화 상자 `core.dialog.*`, 설정 `core.settings.*`, 보호자 공간 `core.parent.*`, 학습 `core.learn.*`(DATA_MODEL §3.2 예약 영역). 이 문서가 새로 쓴 접두 `core.brand.*`·`core.unlock.*`·`core.parent.*`와 CODING_ENGINE이 쓰는 `core.editor.*`(드롭 거절 이유)·`core.debug.*`(조건 설명)·`core.fail.goals_not_met.<goal_type>`은 DM-UX-11로 **DATA_MODEL v0.3 §3.2 표에 반영됨**.

### 3.2 목록

| WF | 파일 | 화면 | 핵심 결정 |
|---|---|---|---|
| WF-01 | `wireframes/WF-01_boot_first_run.md` | `boot`, `first_run`, `cutscene`(오프닝 이야기) | 브랜드(로고·CODE · PLAY · EXPLORE·슬로건) 노출 위치, 언어 카드 → 별명(선택, 건너뛰기 기본) → **오프닝 이야기**(W1 `hub.intro_cutscene`, 언제든 건너뛰기, 섬 카드에서 다시 보기) → W1 허브. 첫 Run까지 3분 목표 |
| WF-02 | `wireframes/WF-02_main_menu.md` | `main_menu` | 주 행동 = 이어하기(1클릭으로 마지막 장소). "처음부터"는 메인 메뉴에 없음(보호자 공간에만) |
| WF-03 | `wireframes/WF-03_world_map.md` | `world_map` | 3D 섬 전경형 월드맵, 잠긴 섬도 보이고 해금 조건 한 줄, 앵커 `island_1~8` |
| WF-04 | `wireframes/WF-04_explore_hud_dialogue.md` | `explore_hud`(탐험 HUD), `dialogue` | 가장자리 띠만 쓰는 HUD, NPC 표식 !/?/…(색+모양), 길 안내, 대화 표정 `emote` 8종 |
| WF-05 | `wireframes/WF-05_stage_select.md` | `stage_select` | 미션별 묶음, 200×200 타일, 도전 스테이지 금테+👑 |
| WF-06 | `wireframes/WF-06_coding_editor.md` | `coding_editor` | §4·§5·§6 요약 — 상태별 모습 표, Compact 배치, 입력·출력 |
| WF-07 | `wireframes/WF-07_mission_panel.md` | `mission_panel` | 할 일(아이콘 칩)·보상·배우는 것, offer / 다시 보기 두 모드 |
| WF-08 | `wireframes/WF-08_puzzle_overlays.md` | `hint_card`, `failure_panel`(+ 경고 말풍선), `coach`, `new_block_card`, `param_popover` | 실패 = BoardFrame 가장자리에 붙는 패널(실패 칸 반대쪽), 경고 = 보드 위 짧은 말풍선, 팝오버 −/＋ 72 px |
| WF-09 | `wireframes/WF-09_reward.md` | `reward` | 별 + 기준 문장, 블록·걸음 vs 기준, 과정 격려, 받은 값만 표시 |
| WF-10 | `wireframes/WF-10_pause_menu.md` | `pause` | 무엇을 눌러도 블록이 사라지지 않음, 어른과 함께 상자 |
| WF-11 | `wireframes/WF-11_settings_parent.md` | `settings`, `parent_corner` | 설정 7탭, 언어 즉시 전환 + 5초 되돌리기, 보호자 공간(2초 꾹 입장, 위험 구역 3초 꾹) |
| WF-12 | `wireframes/WF-12_character_status.md` | `character_status`(나의 기록·꾸미기·업적·모음) | 게임 코인만, 결제·유도 문구 없음, 3D 미리보기 |
| WF-13 | `wireframes/WF-13_learning_guide.md` | `learning_guide`(배움 노트) | 본 블록만 사전에, 탐험 일지(긍정 도장), 어른을 위한 설명 |
| WF-14 | `wireframes/WF-14_common_overlays.md` | `loading`, `toast`, `confirm`, `notice`, `break_reminder`, `boot_error` | 기본 포커스 = 안전한 쪽, 꾹 누르기, 보호자를 향한 오류 문장 |

### 3.3 공용 위젯과 상태 어휘

모든 화면은 아래 공용 위젯(`presentation/ui/widgets/`, 제안)으로 만든다 — 크기·상태 규칙을 한 곳에서 지키고 자동 검사(UX-A01·A04)가 위젯 종류로 판정할 수 있게.

| 위젯 | 용도 | 크기 규칙 |
|---|---|---|
| `BokoButton` (변형 `Primary`·`Secondary`·`Quiet`·`Danger`·`ControlBar`·`Run`) | 모든 글자+아이콘 버튼 | 높이 64/80/88, 최소 너비 = 높이 |
| `IconButton` | §1.5 허용 목록 9종만 | 64×64, 툴팁 필수 |
| `HoldButton` | 꾹 누르기(보호자 입장 2 s, 위험 동작 3 s) | ≥ 400×96 |
| `Chip` · `GoalChip` · `CounterChip` | 목표·블록 수·코인 | 높이 64(정보용 칩은 누를 수 없음 — 누를 수 있으면 버튼 규칙) |
| `Card` · `Panel` · `ModalFrame` | 카드·모달 | 모서리 24, 안쪽 여백 24 |
| `SpeechBubble` | NPC·보코·실패·코치 말풍선 | 최대 너비 560, 꼬리 위치 자동 |
| `AutoFitLabel` | 버튼·칩 글자 1줄 맞춤(85%까지 축소) | §9.1 |
| `TabBar` · `SegmentedButtons` · `BokoSlider` · `BokoSwitch` | 설정·탭 | 탭 높이 72~80, 슬라이더 손잡이 히트 64, 스위치 히트 96×64 |
| `BlockView` · `ParamChip` · `Rail` · `PaletteTile` | 블록 편집기 | §5 |
| `StarRow` · `CountUpLabel` | 보상 | §6.12 |

| 상태 | 시각 규칙 (모든 위젯 공통) |
|---|---|
| 기본 | 토큰 색(§7), 아래 "옆면" 6 px |
| 마우스 올림 | 1.03배 + 밝기 +8%, 커서 손 모양 |
| 누름 | 옆면 6 → 2 px(눌려 들어감), 80 ms |
| 키보드 포커스 | 포커스 링: 안쪽 3 px 흰색 + 바깥 3 px 잉크색(§7.3) — 어떤 바탕에서도 보임 |
| 비활성 | 바탕 `disabled` 토큰, 글자 `ink.disabled`, 아이콘 위 작은 🔒 또는 사선 — **색만 흐리게 하지 않는다**(REQ-UI-801). 툴팁으로 "왜 안 되는지" |
| 진행 중 | 버튼 안 작은 회전 표시(움직임 줄이기면 점 3개 정지) + 입력 잠금 |
| 오류 | 주황 테두리 + "!" 배지 + 짧은 말풍선(빨강·X 금지, UX-R22) |
| 선택됨 | 4 px 흰 테두리 + 체크 배지 |


### 3.4 v0.4.28 — 그림 다듬기로 바뀐 배치 (WF 파일보다 이 표가 먼저다)

사용자 요청(D-193). 기능 · 글자 키 · 초점 순서 · 키보드 길 · 크기 하한 · 대비 규칙은 그대로이고 **모양과 자리만** 바뀌었다. 3D 배경의 빛과 하늘 = `SceneLook`(GAME_DESIGN 9.10절).

| WF | 바뀐 것 |
|---|---|
| WF-01 | 로고 = Jua 글자에 두께 · 테두리 · 노란 모자를 그린 것 + 파란 리본 「BoKo – Coding Adventure」(글자는 그대로 Label — 읽어 주기 · 번역). 언어 단추 440×116 세로로, 고른 것에 ✓. 자리가 있으면 첫 실행 카드 옆에 첫 화면의 섬이 보인다. 컷신 자막 28 px — 말하는 이가 없으면 가운데, 있으면 이름표 + 왼쪽 맞춤. 위아래 40 px 띠, 화면 전체를 어둡게 하지 않는다 |
| WF-02 | 제목 흰 카드 없음(로고가 하늘 위에). 버전 글자는 오른쪽 아래. 배경 = 꾸민 섬 위 보코 · 먼 섬 · 구름 |
| WF-03 | 섬 = 그 월드 허브 소품으로 만든 작은 모형(데이터에서 — Core는 월드 이름을 모른다). 섬 사이 점선 바람길 · 고른 섬 둘레 고리 · 잠긴 섬은 흐리게 + 구름. 이름표 줄 0.60 · 섬 줄 0.47, Compact 0.45 · 0.35. 카드 = 월드 색 띠 + 큰 그림 + 별 막대, 단추는 옅은 받침 위. 별과 코인은 칩 하나. 「보코」 단추는 모자 쓴 보코 얼굴(`boko.svg`) |
| WF-04 | 칩에 그림(코인 · 방울 · 섬). 대화 상자 얼굴 = 그 친구의 3D 모습. 「E · 클릭 말하기」 말풍선은 친구 머리 바로 위 — 위 막대와 길 안내 카드에 닿으면 옆으로 비킨다 |
| WF-05 | 바탕 = 그 섬의 하늘과 언덕. 미션 묶음을 폭에 맞춰 나란히, 스테이지 타일을 다리로 잇는다. 번호 배지 색 · 모양 = 끝냄 · 지금 · 잠김 |
| WF-07 | 친구 얼굴 = 3D 모습 |
| WF-09 | 별 줄 = 햇살 무대(가운데 별이 크다). 결과와 「보여 주기」가 한 줄. 코인 · XP · 새로 열림 = 배지 카드. 카드 폭은 끝 숫자로 미리 정해 세는 동안 움직이지 않고, 레벨 칩은 제목 오른쪽. 넘치면 세 단계로 촘촘해진다: ① 카드 ② 별 · 줄 사이 ③ 별 옆에 기준 글, 격려 글은 비교 줄 옆에. 출시 콘텐츠에서 가장 큰 보상(카드 여덟 — 마지막 스테이지를 모두 별 셋으로)이 1280×720에서 ko · en, 보통 · 큰 글자 모두 넘기지 않는다. 카드 아홉(재도전 성공 15번째가 겹칠 때, en 큰 글자)은 넘긴다 — 카드 줄을 가늘게 자르지 않고 아래 끝에 "더 있음" 화살표 |
| WF-10 | 「계속하기」 아래 나머지는 두 줄 두 칸 |
| WF-11 | 그래픽 = 자동 · 낮음 · 보통 · 높음(기본 자동 — D-194). 슬라이더에 손잡이 |
| WF-12 | 보코 미리 보기에 받침과 배경, 꾸미기 타일이 폭을 채운다. 미리 보기는 **처음부터 얼굴이 아이 쪽**(BUG-0145)이고, 입으면 앞을 본다(등에 다는 것은 1.6초 등을 보이고 돌아옴 · 움직임 줄이기 = 바로 앞). 목록 그림 = 입는 3D 물건을 찍은 그림. 「꾸미기」 탭 그림 = 옷걸이 |
| WF-13 | 블록 그림 = 테두리 있는 작은 장면. 「읽어 줘」는 글 아래 작은 단추 |
| 스튜디오 | 조각 그림의 바탕을 비움 · 빈 목록에는 「새로 만들기」 카드 하나만 |
| 엔딩(2.4절) | 어두운 층 대신 하늘 무대 — 보코 · 색종이 · 월드마다 배지 하나 |

---

### 3.5 놀이 친구 — 「누가 놀까?」(v0.4.30 — 0.6.0 · ADR-0031 · Queen D-208)

한 컴퓨터에서 아이마다 자기 기록으로 들어간다. 비밀번호 · 인터넷 계정 없음(사용자 결정). 글을 못 읽어도 **자기 보코**로 찾는다.

| 자리 | 무엇 | 규칙 |
|---|---|---|
| `profile_select`(S — 메인 메뉴 위 push, args `{at_start}`) | 제목 「누가 놀까?」 · 카드 3열(보통 344×336 · Compact 296×252, 틈 24) · 뒤로 | 카드 = 그 친구의 보코(입은 옷 · 몸 색 — `PortraitView.create_boko_wearing`, 멈춘 그림) · 별명(없으면 "친구 n") · ★ 수. 자리는 늘 같다(p1 … p6). 지금 친구 = 노란 카드 + ✓ + 「지금」. 마지막 = 「새 친구」(빈자리가 있을 때만), 여섯이 차면 안내 한 줄 |
| 언제 뜨나 | 켤 때 — 저장이 **둘 이상**일 때만. 혼자면 묻지 않는다 | 첫 초점 = 마지막에 논 친구(Enter 한 번 = 이어서). Esc · 뒤로 = 그 친구 그대로 |
| 메인 메뉴 오른쪽 위 | 두 얼굴 그림(`friends`) + 「<별명> · 친구 바꾸기」(ChipButton 64) | 저장이 하나라도 있으면. 별명은 번역하지 않는다 |
| 고르기 | 다른 친구 = 메인 메뉴를 그 친구의 것으로 새로 연다 · 지금 친구 = 그냥 닫힘 · 새 친구 = 첫 실행 화면(언어 → 별명) | 앞 친구의 저장이 실패하면 바꾸지 않고 토스트. 새 친구가 별명 없이 나가면 아무도 늘지 않는다 |
| 보호자 공간 「놀이 친구」 상자 | 둘 이상일 때만. 줄마다 보코 · 이름 · 스테이지와 별, 지금 놀지 않는 친구에게만 「빼기 (3초 꾹)」 → 확인 | 지우지 않고 옮긴다고 알린다. 아이 화면에는 빼기가 없다 |

아이마다: 진행 · 별 · 코인 · 꾸미기 · 스튜디오 · 언어 · 소리 · 보기 편하게 · 놀이 설정. 컴퓨터에 하나: 화면 설정 · 쉬어 가기.

### 3.6 새 버전 — 「새 버전이 나왔어!」(v0.4.31 — 0.6.0 · ADR-0033 · Queen D-209)

켤 때 뒤에서 확인하고, 있을 때만 말한다. 없거나 확인하지 못했으면 아이 화면에는 아무것도 나오지 않는다.

| 자리 | 무엇 | 규칙 |
|---|---|---|
| 메인 메뉴 오른쪽 위(친구 단추 아래) 카드 `UpdateCard` | 「새 버전이 나왔어!」 · 「업데이트」 · 「나중에」(둘 다 보조 단추 — 주 행동은 「이어하기」 하나) | 초점을 빼앗지 않는다. 「나중에」 = 이번에 켠 동안 숨김. 다른 단추를 덮지 않는다 |
| `update`(S — push, args `{gate_passed}`) | ① 어른이 2초 꾹 ② 「0.6.0 → 0.6.1」 · 새로워진 것(3줄까지) · 기록은 그대로 · 받는 크기 · 「지금 바꾸기」 ③ 진행 막대 + 「그만두기」 ④ 확인 · 다시 켜기 | 보호자 공간에서 열면 ①을 건너뛴다. 뒤로 = 받기를 그만두고 닫음. ④ 동안에는 닫히지 않는다. 안 되면 까닭 한 줄과 다시 하기 |
| 스스로 바꿀 수 없는 컴퓨터 | ②의 단추 자리에 까닭과 할 일 | 맥 · 리눅스 · 쓸 수 없는 폴더 · 자리 모자람. 링크를 열지 않는다 |
| 보호자 공간 「새 버전」 상자 | 켜고 끄기 · 지금 상태 · 「지금 확인하기」 / 「새 버전 보기」 | 배포판에서만 보인다 |
| 그림 | 화살표가 받침에 내려앉는 그림(`download`) = 새 버전에 관한 단추 셋(「업데이트」 · 「지금 바꾸기」 · 「지금 확인하기 / 새 버전 보기」). 「나중에」 = ←, 「그만두기」 = 멈춤 그림 | 한 그림 = 한 뜻(7.6절). 꾹 누르기는 스스로 원을 그린다 |
| 바뀐 뒤 | 토스트 「새 버전으로 바뀌었어!」 | 안 됐으면 「못 바꿨어. 지금 게임은 그대로야」 |
| 바꾸는 동안(몇 초) | 하늘 · 보코 그림 한 장 | 글 없음 — 설정(언어)을 읽지 않는다 |

## 4. 퍼즐 화면(Coding Editor) 상세 배치

관련 REQ: REQ-UI-004·018·019·020·021, REQ-UI-902·905·906, REQ-MODE-902, REQ-CHAR-014, REQ-PLAY-010·011·012, REQ-BRAND-016·017 · ADR-0020 · BRIEF D-036·D-037 · U-AR-02 해소됨(ARCHITECTURE v0.3 §15)

> **이름(v0.4.3 Queen D-056 C-8 · v0.4.4 Queen D-057 Q-4)**: 화면의 보드 사각형(배치 표의 칸·너비·"… 안"·SubViewport 크기 계산)은 `presentation/editor/board_frame.gd` **BoardFrame**(ARCHITECTURE §7.2 트리 이름)이다 — v0.4.4에서 이 문서와 WF-06·WF-08의 그 뜻 "BoardView"를 모두 BoardFrame으로 바꿨다. **BoardView**는 3D 타일 노드(`presentation/puzzle/board_view.gd` — MultiMesh, TEST_PLAN PB-T05)만 가리킨다.

### 4.1 구조 — 원문 §9.2와의 대응

```text
원문 §9.2                                   BoKo 퍼즐 화면 (Regular, 1920×1080 논리)
┌──────────────────────────────────────┐    ┌──────────────────────────────────────────────────────────────┐
│ World Name           Mission / Reward│    │ ≡ │ 🏝 모험섬 · 3 다리를 건너자  │💎0/3│🏁│🔑0/1│ ☆☆☆ 🪙+10 │📜미션│📖배움 노트│  TopBar 88
├───────────────────┬──────────────────┤    ├──────────────────────────────┬──────────────────┬────────────┤
│                   │  Coding Blocks   │    │                              │ 📜 내 코드  블록 7/12 ↶ ↷│ 🧩 블록     │
│   3D GAME VIEW    │                  │    │      BoardFrame (3D)         │ ● 시작                   │ ➡ 앞으로 가기│
│                   │  Program Area    │    │      보코 · 격자 보드          │ ①┃➡ 앞으로 가기 [2]       │ ⬅ 뒤로 가기 │
│   Character       │                  │    │                              │ ②┃↪ 오른쪽으로 돌기       │ ↩ 왼쪽으로…  │
│                   │                  │    │                     🔍       │  ┃ …                    │ ⤴ 점프      │
├───────────────────┴──────────────────┤    ├──────────────────────────────┴──────────────────┴────────────┤
│ Run   Step   Stop   Reset   Hint     │    │ ▶ 실행 │▶| 한 단계│■ 멈춤│↺ 처음 자리로│🐢 보통│ (실행 상태)       │💡 힌트│  ControlBar 112
└──────────────────────────────────────┘    └──────────────────────────────────────────────────────────────┘
```

| 원문 요소 | BoKo | 같은 점 / 다른 점(사유) |
|---|---|---|
| 상단 World Name | TopBar 왼쪽: 월드 아이콘·이름 · 스테이지 번호·제목 + 미션 한 줄 | 같음 |
| 상단 Mission / Reward | TopBar 가운데~오른쪽: 목표 칩(아이콘+진행), 보상 미리보기(최고 별·첫 클리어 코인), 📜 미션 다시 보기 | 같음 — 문장 대신 아이콘 칩(UX-R12) |
| 왼쪽 3D GAME VIEW · Character | BoardFrame: 3D 보드와 보코 | 같음. 3D는 **자기 사각형 안에서만** 그린다(§4.6) |
| 오른쪽 Coding Blocks · Program Area | 오른쪽 두 열: **Program Area(가운데 열) + Palette(오른쪽 끝 열)** | **다른 점**: 원문 그림은 오른쪽 칸 안에 Coding Blocks를 위, Program Area를 아래로 적었다. BoKo는 같은 오른쪽 영역 안에서 **나란히** 둔다. 사유 ① 프로그램은 아래로 길어지는데 위아래로 나누면 1920×1080에서 보이는 블록 줄이 7줄, 나란히 두면 10줄(§4.3 계산) ② 실행 중 아이는 3D와 프로그램(강조된 블록)을 번갈아 보므로 프로그램을 3D 바로 옆에 둔다 — 팔레트는 실행 중 쓰지 않는다 ③ 팔레트 → 프로그램 끌기 거리가 짧다. REQ-UI-018은 Should이며 "다르면 사유를 적는다"를 이 표로 충족한다 |
| 하단 Run Step Stop Reset Hint | ControlBar: 실행(Run) · 한 단계(Step) · 멈춤(Stop) · 처음 자리로(Reset) · 속도 · 힌트(Hint). **재시작(Restart, 원문 §5.3)** = 화면 문구 **"다시 실행"**(`core.ui.restart`): 멈춤·끝 상태에서 실행 버튼이 "⟳ 다시 실행"으로 바뀌어 맡고(§6.1), **일시정지 메뉴에도 「⟳ 다시 실행」 버튼**이 있다(WF-10, QD-8) | 같음 + 속도 토글 추가(원문 §5.3 실행 순서를 아이 속도로 보기 위해). 5개 버튼은 퍼즐 화면에 **항상 보인다**(REQ-UI-019) |

### 4.2 UI 배율과 레이아웃 모드 — 어떤 창에서도 버튼이 작아지지 않게

D-017(`canvas_items` + `expand`, 기준 1920×1080)만으로는 1280×720 창에서 64 px 버튼이 **물리 43 px**로 줄어든다(S-1: 캔버스 배율 0.667). 그래서 UI 배율을 다음처럼 정한다 — BRIEF **D-036**(REQ-UI-905)으로 확정, 저장 형식은 DATA_MODEL v0.3 §12.4(`display.ui_scale_auto`·`display.ui_scale`), 계산 주체는 ARCHITECTURE v0.3 §3.1 UIManager.

1. **UI 배율 = 루트 `Window.content_scale_factor`**. 논리 화면 = 창 ÷ (기준 배율 × UI 배율), 기준 배율 = `min(창W/1920, 창H/1080)`(S-1 실측과 일치).
2. **자동(기본값, `display.ui_scale_auto = true`)**: 자동 배율 = `clamp(1 / 기준 배율, 1.0, 1.5)` = `clamp(1 / min(창W/1920, 창H/1080), 1.0, 1.5)`. 1080p보다 작은 창에서는 **논리 px = 물리 px**가 되어 64 px 버튼이 실제로 64 px다. 1080p 이상에서는 1.0(더 커질 뿐 작아지지 않는다).
3. **수동**(`ui_scale_auto = false`): 설정 「UI 크기」에서 **보통 1.0 / 크게 1.25 / 아주 크게 1.5** 세 단계(DATA_MODEL §12.4 `display.ui_scale` 범위 1.0~1.5 — **하한 1.0, D-036**). 수동 값은 자동 배율보다 작게 적용되지 않는다: **실제 배율 = `max(자동 배율, 수동 값)`**. 그래서 지원 해상도(≥ 1280×720)에서 64 px 버튼(1080p 기준 논리 px)은 어떤 설정에서도 실제 화면 픽셀 64 이상이다. 수동은 "큰 화면에서 더 크게" 고르는 용도다(WF-11). 범위 밖 옛 값은 읽을 때 1.0으로 자른다(DATA_MODEL §12.4).
4. UI 배율 최대 1.5에서 논리 화면은 수학적으로 **항상 ≥ 1280×720**이다(가로가 16:9보다 넓으면 높이 기준, 좁으면 너비 기준으로 늘어나므로) → 레이아웃은 **논리 1280×720 ~ 무한**만 지원하면 된다.
5. **레이아웃 모드**: 논리 너비 ≥ 1760 **그리고** 논리 높이 ≥ 900 → **Regular**, 아니면 **Compact**. 모드는 창 크기·UI 배율·글자 크기 설정이 바뀔 때 다시 고른다(전환 애니메이션 없이 즉시, 프로그램·실행 상태 유지).

| 값 | Regular | Compact |
|---|---|---|
| 바깥 여백 m / 영역 사이 간격 g | 16 / 16 | 12 / 12 |
| TopBar 높이 T / ControlBar 높이 B | 88 / 112 | 72 / 88 |
| 제어 버튼 높이 | 88 | 64 |
| Program 너비 P | `clamp(round(0.30·W), 576, 720)` | `clamp(round(0.33·W), 424, 576)` |
| Palette 너비 L | `clamp(round(0.1417·W), 272, 320)` | `clamp(round(0.156·W), 200, 272)` |
| BoardFrame 너비 V | `W − 2m − 2g − P − L` | 같음 |
| 세 영역 높이 h | `H − T − B − 2m` | 같음 |
| 블록 줄 높이 / 중첩 들여쓰기 / 블록 아이콘 | 64 / 40 / 40 | 64 / 32 / 32 |
| 블록 글자 · 본문 글자 | 26 · 24 | 24 · 24(캡션 22) |

### 4.3 1920×1080 (Regular, UI 배율 자동 = 1.0, 논리 = 물리)

| 영역 | x | y | 너비 | 높이 | 화면 비율 |
|---|---|---|---|---|---|
| TopBar | 0 | 0 | 1920 | 88 | 높이 8.1% |
| BoardFrame(3D) | 16 | 104 | **1008** | **848** | 너비 52.5% |
| ProgramArea | 1040 | 104 | **576** | 848 | 너비 30.0% |
| Palette | 1632 | 104 | **272** | 848 | 너비 14.2% |
| ControlBar | 0 | 968 | 1920 | 112 | 높이 10.4% |

TopBar 내부(y 12, 높이 64): ≡ 일시정지 `(16,12) 64×64` · 제목 블록 `(96,8) 760×72`(1줄: 섬 이름(섬 그림 28 + 글 22 px) + 스테이지 번호 · 제목 28 px 굵게, 2줄: 미션 한 줄 24 px) · 목표 칩 영역 `(872,12) 496×64`(칩 112×64 최대 4개 — 112는 최소 너비: 그 칩이 가질 수 있는 가장 넓은 숫자가 들어가게 넓어진다. 칸 · 글자 크기는 처음부터 그 숫자로 정해 달리는 동안 이웃이 움직이지 않는다, 간격 16 — 5개 이상이면 마지막 칩이 "+2") · 보상 미리보기 `(1384,12) 192×64` · 📜 미션 `(1592,12) 128×64` · 📖 배움 노트 `(1736,12) 168×64`.

- **제목 블록 채우기(v0.4.5 — Queen D-059 ②·D-061, P3-V N-V08)**: ① 제목 줄·미션 줄 각 1줄(글자 맞춤 85 %까지 — §9.1) ② 안 되면 미션 줄 **두 줄** ③ Regular에서 미션 줄이 760 칸보다 넓어야 하면 목표 칩 수를 줄여(마지막 칩 "+n") 그 너비를 준다 — Regular 미션 줄은 말줄임하지 않는다. Compact는 §4.4.
- **보상 미리보기 자리 = P4**(v0.4.5 — P3-V N-V06): 보상 값이 연결되는 P4에 넣는다(빈 자리를 잡아 두지 않음 — 긴 미션 줄이 그 자리를 쓴다). 📜 미션·📖 배움 노트는 그 화면이 화면 표에 생길 때까지 비활성(누르면 아무 일 없는 버튼을 두지 않는다). **구현(v0.4.24 — Core 0.3.5, P8-H)**: ☆☆☆ + 🪙 +n, 누르면 미션 패널, 이미 깬 스테이지 = 별만(미션 패널과 같은 규칙). **미션 줄이 먼저다** — 자리를 주면 미션 줄이 두 줄이 되거나 작아지거나 목표 칩이 줄어드는 조합(긴 말 · 큰 글자)에서는 그리지 않는다.
- **섬 이름 · 스테이지 번호 자리**(v0.4.25 — Core 0.3.5, P8-J): 제목 줄 = 섬 그림 28(그 섬의 `map.icon` — 없으면 `thumbnail`, 그것도 없으면 Core 섬 그림. v0.4.26) + 섬 이름(보조 글자 22) + 간격 14 + 번호(제목과 같은 글자) + 간격 10 + 제목. 누를 수 없으므로 칩 모양이 아니다. 번호 = 스테이지 선택 타일의 번호(`StageCard.number` — 같은 값을 읽고 따로 세지 않는다). 자리 차례 = 미션 줄 → 목표 칩 → 제목 → 보상 미리보기 → 번호 → 섬 이름: 제목이 지금 글자 크기 그대로 들어가고 **남는 자리에만** 그리며, 둘 가운데 하나만 들어가면 번호다. 안 들어가면 그리지 않는다 — 줄이거나 말줄임하지 않는다. 다른 요소의 자리 · 글자 크기는 둘이 있으나 없으나 같다. 실측(44 스테이지): 번호는 ko · en의 모든 조합에서 보이고, 섬 이름은 Compact en에서만 보통 글자 2 · 큰 글자 7 스테이지에서 숨는다.

ControlBar 내부(y 980, 높이 88): ▶ 실행 `(16) 256` · ▶| 한 단계 `(288) 192` · ■ 멈춤 `(496) 192` · ↺ 처음 자리로 `(704) 272` · 🐢/🚶/🐇 속도 `(992) 160` · 실행 상태 칩(누를 수 없음) `(1168) 512` · 💡 힌트 `(1696) 208`. 버튼 사이 간격 16(UX-R06).

- **칸 너비 규칙(v0.4.5 — Queen D-061, P3-V N-V02)**: 버튼 칸 = max(위 정본 칸, 그 버튼이 보일 수 있는 모든 글(실행·계속·다시 실행 / 속도 3단 등)을 85 %로 넣는 너비). **상태 칩 = 남는 너비**. 칩이 지금 글을 85 %로 못 넣으면 좁아짐 단계: 아이콘 R48·C40 → 32 · 안쪽 여백 12 → 6 → 지금 글 기준 칸 → 아이콘 24(UX-R07 아이콘 크기는 이때만 작아짐). 그래도 모자라면 배치 실패(시험이 잡음). ko·en은 모든 조합에서 0~1단계로 들어간다(P3-V 실측). **단계는 그 배치에서 하나다**(v0.4.26 — BUG-0126): 화면 너비 · 언어 · 글자 크기 · ⚠ 칩이 있는가로만 고르고, 칩에 나올 수 있는 글이 모두 들어가는 첫 단계를 쓴다 — 지금 글에 따라 그림이 커졌다 작아졌다 하지 않는다. 순서 = 정본 → 여백 6 → 그림 32 → 그림 24 · 지금 글 기준 칸. ko · en 보통 글자는 그림 40 · 48(너비 1760에 ⚠ 칩이 있을 때만 32). 큰 글자는 1280에서 32(en에 ⚠ 칩까지 있으면 24), 1366 · 1760은 ⚠ 칩이 있을 때 32.

ProgramArea 내부: 머리줄 `(1040,104) 576×64`(블록 수 칩 · ● 기록하기 · ↶ 되돌리기 64 · ↷ 다시하기 64 — ⋯ 메뉴는 머리줄이 아니라 아래 "📜 내 코드" 제목 줄 오른쪽 끝, v0.4.6 Queen D-066 D1) · 스크롤 내용 `(1040,176) 576×776` = 맨 위 **"📜 내 코드" 제목 줄** + 블록 줄(64 + 간격 **12** — UX-R06 이웃 히트 영역 ≥ 12와 맞춤, v0.4.5 Queen D-061 CR-F3·P3-F N-F-04) **10줄** 보임(776 ÷ 76 — 위아래로 나눴다면 7줄, §4.1 사유) · 끄는 중에만 나타나는 휴지통 `(1496,848) 96×96`. ㄷ자 머리 ↔ 첫 안쪽 블록·빈 몸통 사이, 머리줄·변수 띠·팔레트 단추 사이도 12.
- **"내 코드" 제목을 내용 맨 위 줄로(v0.4.5 — Queen 단계 3 후속 수정, P3-F N-F-20 ③)**: Compact 머리줄 424에는 블록 수·기록하기·↶·↷만으로 제목 칸이 거의 남지 않는다(줄바꿈하면 ko도 2~3줄). 내용 폭(R 496 · C 344)이면 제목이 1줄로 들어간다(xx large 212 px 포함 — 실측).

Palette 내부: 머리줄 64(🧩 블록 제목) · 타일 248×64, 간격 12 → **10개** 보임 · 넘치면 **아래 띠 [▲][▼]**(각 64×64, 합 140 — v0.4.5)와 마우스 휠.
- **▲를 머리줄에서 아래 띠로(v0.4.5 — P3-F N-F-20 ②)**: 머리줄에 ▲(64 + 간격 12)를 두면 Compact 팔레트 200에서 제목 칸이 48 px라 en "Blocks"(75 px)도 못 들어간다. ▲를 48 px 보조 대상으로 줄이는 안은 UX-R05(팔레트 스크롤 = 64)를 낮추는 것이라 고르지 않았다. 제목 칸 = Regular 196 / Compact 132(아이콘 + 간격을 뺀 값). 제목·타일 이름은 맞춤 라벨(§9.1)로 그린다.

### 4.4 1280×720

| 경우 | 논리 화면 | 모드 | TopBar | BoardFrame | ProgramArea | Palette | ControlBar | 64 논리 px의 물리 크기 · 24 px 글자 |
|---|---|---|---|---|---|---|---|---|
| **UI 배율 자동(=1.5, 기본)** | 1280×720 | Compact | `(0,0) 1280×72` | `(12,84) 608×536` (47.5%) | `(632,84) 424×536` | `(1068,84) 200×536` | `(0,632) 1280×88` | 64 px · 24 px |

수동 「보통·크게·아주 크게」를 골라도 실제 배율은 `max(자동 1.5, 수동)` = 1.5이므로 1280×720에서는 늘 위 행과 같다(§4.2 3항, D-036). 그래서 "논리 1920×1080을 1280×720 창에 줄여 그려 버튼이 물리 43 px가 되는" 경우는 설정으로도 생기지 않는다.

Compact 내부(UI 배율 자동, 논리 = 물리):

- TopBar(y 4, 높이 64): ≡ `(12,4) 64` · 제목 블록 `(88,4) 516×64`(1줄 섬 이름 22 px + 번호 · 제목 24 px 굵게 — 섬 이름과 번호는 남는 자리에만, 번호가 먼저(§4.3) + 2줄 미션 22 px — ≡와 간격 12 = g, 끝 604 유지. 미션 줄이 516보다 길면 칩 오른쪽 빈자리만큼 넓어지고 칩이 오른쪽으로 물러난다) · 목표 칩 `(616,4)` 96×64 최대 3개(96은 최소 너비 — Regular와 같은 규칙, 넘치면 "+n") · 보상 미리보기는 **숨김**(미션 패널에서 봄) · 📜 미션 `(1032,4) 104×64` · 📖 배움 `(1148,4) 120×64`.
  - **Compact 미션 줄 = 1줄, 넘치면 말줄임(…)**. **v0.4.28: 출시 스테이지 44개는 말줄임이 없다** — 제목 블록이 빈자리만큼 넓어지고, 모자라면 칩 · 미션 · 배움 단추의 그림을 작게 그린다(글자는 그대로). 말줄임은 그래도 넘치는 글(의사 로케일 · 새 모듈의 아주 긴 문장)에만 남는다(v0.4.5 — P3-V N-V08, WF-06 §3 그림). **조건(Queen D-065 R-β B18)**: 미션 줄을 **한 번 누르면 전문 팝오버**(말풍선 — 미션 문장 전체, 바깥 누르기·Esc로 닫힘)가 열릴 때만 말줄임을 허용한다(§9.1 예외). 팝오버가 없으면 말줄임 금지(Regular처럼 두 줄·칩 줄이기). 미션 패널(P4)이 생겨도 이 팝오버는 남긴다 — 퍼즐 화면을 떠나지 않고 읽게.
- ControlBar(바 `(0,632)` 높이 88 — 버튼 64는 y 644, 실행 80만 y 636): ▶ 실행 `(12)` **200×80** · ▶| 한 단계 `(228) 136` · ■ 멈춤 `(380) 136` · ↺ 처음 자리로 `(532) 168`(레이블 85% 축소 허용) · 속도 `(716) 120` · 실행 상태 칩 `(852)` **남는 너비 ≈ 252** · 💡 힌트 `(1120) 148`. **버튼 사이 간격 16**. — v0.4.5(Queen D-061, P3-V N-V01·N-V04): v0.4.4의 간격 12·실행 176×64는 UX-R06(제어 바 ≥ 16)·UX-R08(주 행동 높이 ≥ 80·너비 ≥ 200)과 어긋나 규칙 쪽을 따랐다. 위 x는 정본 칸 기준 계산값이고, 글자 맞춤으로 칸이 넓어지면(§4.3 칸 너비 규칙) 상태 칩이 그만큼 좁아진다. 상태 칩 높이도 실행 높이(한 단계 모드 두 줄이 들어가게).
- ProgramArea: 머리줄 56 → 내용 480 = 블록 줄(64 + 간격 12) **6줄**. 들여쓰기 32, 깊이 3에서도 블록 너비 ≥ 280. 머리줄의 ● 기록하기는 **아이콘만 + 툴팁**(§1.5 목록), 실행 중에는 기록하기 **자리에** 🔒 칩 — 기록하기처럼 **아이콘만 + 툴팁** "실행 중"이고 폭도 기록하기 아이콘 칸(64) 그대로다(v0.4.7 — Queen D-067 CR-K2: 글이 붙은 칩은 기록하기보다 넓어 ↷가 프로그램 영역 밖으로 밀려 잘렸다, 결함 K-D1).
- Palette: 타일 176×64(아이콘 32 + 이름 2줄 22 px까지) → 6개 보임 · 아래 띠 [▲][▼] 140 ≤ 176.
- **두 줄 제어 바 재검토(v0.4.5 — Queen D-059 ①)**: `xx` 길이 스트레스에서 Compact 제어 바가 넘치는 것은 쪼갤 수 없는 레이블 합(≈ 659 px) 때문이라 Compact 재설계(보드 공간 손해)로만 풀린다 → 새 실제 언어를 들이기 전 P6·P7에 "Compact 두 줄 제어 바"를 다시 본다(지금 판정은 §11.2 UX-A03 보고 줄).
- **Compact 제어 바 줄임표 단계(v0.4.20 — Queen D-120 Q-F1-2, BUG-0073 · Core 0.3.1)**: 아이콘 · 여백 단계를 다 써도 칩 최소 너비가 남지 않으면 넓힌 칸을 정본 칸 쪽으로 되돌리고 단추 글 끝을 줄임표(`…`)로 줄인다 — 아이콘만으로 바꾸지 않는다(제어 바 단추는 §1.5 아이콘만 허용 목록 밖). ko · en(보통 · 큰 글자)에서는 쓰이지 않고 `xx` · 큰 글자에서만 쓰인다. 그래도 맞지 않으면 배치 실패로 그대로 보고한다(숨기지 않음).

### 4.5 다른 해상도·비율 (UI 배율 자동, 스크립트 계산 — `<scratchpad>/B4/layout_calc.py`)

| 창 | 비율 | UI 배율 | 논리 | 모드 | BoardFrame(w×h) | Program w | Palette w | 3D 너비 비율 |
|---|---|---|---|---|---|---|---|---|
| 1366×768 | 16:9 | 1.406 | 1366×768 | C | 654×584 | 451 | 213 | 47.9% |
| 1600×900 | 16:9 | 1.2 | 1600×900 | C | 774×716 | 528 | 250 | 48.4% |
| 1760×990 | 16:9 | 1.091 | 1760×990 | R | 848×758 | 576 | 272 | 48.2% |
| 2560×1440 | 16:9 | 1.0 | 1920×1080 | R | 1008×848 (물리 ×1.333) | 576 | 272 | 52.5% |
| 3840×2160 | 16:9 | 1.0 | 1920×1080 | R | 1008×848 (물리 ×2) | 576 | 272 | 52.5% |
| 1280×800 | 16:10 | 1.5 | 1280×800 | C | 608×616 | 424 | 200 | 47.5% |
| 1440×900 | 16:10 | 1.333 | 1440×900 | C | 692×716 | 475 | 225 | 48.1% |
| 1680×1050 | 16:10 | 1.143 | 1680×1050 | C | 816×866 | 554 | 262 | 48.6% |
| 1920×1200 | 16:10 | 1.0 | 1920×1200 | R | 1008×968 | 576 | 272 | 52.5% |
| 2560×1600 | 16:10 | 1.0 | 1920×1200 | R | 1008×968 | 576 | 272 | 52.5% |
| 2560×1080 | 21:9 | 1.0 | 2560×1080 | R | **1456×848** | 720 | 320 | 56.9% |
| 3440×1440 | 21:9 | 1.0 | 2580×1080 | R | 1476×848 | 720 | 320 | 57.2% |
| 1600×1200 | 4:3 | 1.2 | 1600×1200 | C | 774×1016 | 528 | 250 | 48.4% |
| 1280×1024 | 5:4 | 1.5 | 1280×1024 | C | 608×840 | 424 | 200 | 47.5% |

- **16:10·4:3·5:4**(세로가 긴 화면): `expand`가 논리 높이를 늘린다 → 늘어난 높이는 세 영역이 모두 나눠 갖는다(프로그램 줄이 늘고, 3D는 세로로 길어져 카메라가 보드를 더 크게 맞춘다).
- **21:9 이상**(가로가 긴 화면): 늘어난 너비는 Program(최대 720)·Palette(최대 320)를 채운 뒤 **나머지를 모두 3D**에 준다. 32:9(3840×1080)에서도 같은 식(3D 약 2,700 px) — 카메라가 보드를 가운데 맞추고 양옆은 배경(하늘·구름)이다.
- 모든 경우 BoardFrame ≥ 600×530, ProgramArea ≥ 424 너비가 유지된다(위 표의 최소값). 이 표는 자동 검사 UX-A03의 해상도 목록 초안이다(§11.2, TEST-026).

### 4.6 3D 뷰 배치 방식 — 비교와 결정 (U-AR-02 해소 → ADR-0020 · BRIEF D-037 · REQ-UI-906)

원문 §9.2 「3D 플레이 영역과 코딩 영역이 서로 가려지지 않도록 한다」(REQ-UI-021). Godot 4에는 Unity의 "카메라 뷰포트 사각형" 같은 속성이 없으므로 현실적인 방식은 둘이다.

| 기준 | **A. 별도 SubViewport에 3D를 그려 BoardFrame 사각형에 붙임 (권고)** | B. 전체 화면 3D(루트 뷰포트) + 카메라 오프셋, 코딩 패널을 위에 덮음 |
|---|---|---|
| 비가림 보장 | **구조로 보장**: 3D는 BoardFrame 사각형 밖에 그려질 수 없다. 검사 = Control 사각형 두 개의 교집합이 비었는지(UX-A08) | 카메라 수학으로 "보드가 왼쪽 사각형 안에 투영되는지"를 보장해야 함. 3D 자체는 패널 밑에도 그려진다 → 검사 = 보드 8꼭짓점 투영 검사 + 패널 불투명 검사 |
| 저사양 비용(원문 §10) | 1920×1080에서 3D가 그리는 픽셀 **1008×848 = 0.85 MP** | 전체 **1920×1080 = 2.07 MP**를 그리고 45%를 패널로 덮음 → 3D 픽셀 비용 약 **2.4배**(계산). 내장 GPU는 채움률(fill rate)에 민감하다고 본다(추정, Phase 7 측정) |
| 추가 비용 | 렌더 타깃 1개(색+깊이 약 7 MB VRAM, 추정) + 화면에 붙이는 사각형 1번 그리기 | 없음 |
| 카메라 | 사각형 비율이 곧 카메라 비율 → 보드 맞춤이 단순 | 비대칭 투영(`Camera3D.projection = FRUSTUM` + `frustum_offset`) 또는 `h_offset`으로 보드를 왼쪽으로 밀어야 함. 21:9·UI 배율 변화마다 다시 계산 |
| 해상도 대응 | ⚠ `SubViewportContainer(stretch)`는 논리 크기로 그린다(S-2) → **컨테이너를 쓰지 않고** `TextureRect` + `SubViewport.size = 사각형 논리 크기 × 캔버스 배율 × render_scale`을 직접 계산(창 크기·UI 배율 변경 시 갱신). 이렇게 하면 어느 화면에서도 물리 해상도로 선명하게 그린다 | 루트 뷰포트라 자연히 물리 해상도 |
| 품질 조절 | `render_scale`(예: 저품질 0.75)로 **3D만** 낮은 해상도로 그리고 UI 글자는 선명하게 유지 | `scaling_3d_scale`로 가능(Compatibility는 bilinear만) — 비슷 |
| 씬 구조 영향 | 퍼즐 중 `ContentRoot`는 비고, PuzzleStage는 `CodingEditorScreen`의 BoardViewport(`own_world_3d=true`) 안에 인스턴스된다 — **ARCHITECTURE v0.3 §6.2·§7.1·§7.2에 반영됨**(D-037, `screen.get_3d_host()`). BoardPresenter·CameraController 코드는 영향 없음(ARCHITECTURE §7.2 "BoardPresenter는 어느 방식인지 몰라도 된다") | 변경 없음 |
| 화면 위 말풍선 위치 | 3D 좌표 → `camera.unproject_position()`(SubViewport 픽셀) → BoardFrame 사각형 좌표로 비율 변환 | `unproject_position()` 그대로 |
| 아이가 겪는 것 | 3D가 **둥근 액자 안 "게임 창"**처럼 보이고 코딩 영역과 경계가 분명 — 어디를 봐야 할지 헷갈리지 않는다 | 하늘이 패널 뒤로 이어져 몰입감은 조금 더 있음 |

**결정: A**(BRIEF D-037, ADR-0020 — 3D 렌더 사각형 ⊆ BoardFrame, 물리 해상도 직접 계산, `SubViewportContainer(stretch)` 금지 — REQ-UI-906). 근거 — ① 원문 §9.2 비가림을 구조로 보장하고 검사가 단순하다 ② 원문 §10 저사양 목표에 유리(3D 픽셀 약 2.4배 절감 — 계산값, 실제 FPS 차이는 PERFORMANCE_PLAN이 Phase 3에 A/B 비교 측정) ③ 3D만 해상도를 낮추는 품질 손잡이가 생긴다. 메뉴 배경·월드맵·허브(탐험 모드)는 옆 패널이 없으므로 **루트 뷰포트 전체 화면(B 방식)** 그대로 쓴다.

A 구현 규칙(Phase 3 구현 계약):

```text
CodingEditorScreen (Control, 전체)
├── TopBar
├── BoardFrame (Panel, presentation/editor/board_frame.gd — 모서리 24, 테두리 4 px, 사각형 = 배치 표의 BoardFrame 칸)
│   ├── BoardTexture (TextureRect: expand_mode=IGNORE_SIZE, stretch_mode=SCALE, texture=ViewportTexture → BoardViewport)
│   ├── BoardViewport (SubViewport: own_world_3d=true, transparent_bg=false, msaa_3d=품질값, render_target_update_mode = PERFORMANCE_PLAN §5.10 SV-2: 실행 중 ALWAYS · 편집 중 low·medium 30 Hz / high 매 프레임 · 모달 아래·트리 일시정지 중 DISABLED — v0.4.3 C-9)
│   │   └── PuzzleStage (SceneManager가 screen.get_3d_host()로 받은 자리에 인스턴스 — ARCHITECTURE §7.2 구조 그대로)
│   └── BoardOverlay (Control, BoardFrame 전체 — 실패 패널·경고 말풍선·힌트 카드·카메라 버튼·성공 배너·발자국 번호·박자 칩)
├── ProgramArea · Palette · ControlBar
```

```gdscript
# presentation/editor/board_frame.gd — BoardFrame(v0.4.3 확정, Queen D-056 C-8. SV-1 픽셀 상한은 PERFORMANCE_PLAN §5.10)
func _update_render_size() -> void:
	var canvas_scale: Vector2 = get_viewport().get_final_transform().get_scale()  # S-1: 1280×720 창 = 0.667
	var px: Vector2 = size * canvas_scale * _render_scale                          # _render_scale: 품질 설정(PERFORMANCE_PLAN)
	_board_viewport.size = Vector2i(maxi(64, roundi(px.x)), maxi(64, roundi(px.y)))
```

- 갱신 시점: `resized`, 루트 `size_changed`, `settings_changed(&"display")`. 연속 크기 변경(창 드래그) 중에는 100 ms 디바운스.
- **B로 되돌릴 조건**(ADR-0020 결과 절): Phase 3 측정에서 A가 저사양 기준 기기(또는 합의한 대체 환경, Q-01)에서 B보다 프레임 시간이 10% 이상 나쁘면 재검토. 이 화면 구조는 BoardFrame 안만 바뀌므로 교체 비용이 작다.
- 실측 필요(추정으로 남긴 것): SubViewport 렌더 타깃 VRAM, Compatibility에서 SubViewport 1개 추가의 프레임 비용, `own_world_3d=true`에서 WorldEnvironment·DirectionalLight 그림자가 정상인지 — Phase 3 첫 주 스파이크(§12 U-UX-02).
- **실측 결과(v0.4.5 — Queen D-058 Q-C1, P3-C 스파이크 2026-12-07 M4 창 모드, 근거 `docs/phase-reports/PHASE3_NOTES_C.md` §2·그림 `evidence/P3/spike_own_world_2026-12-07/`)**: ① **세계 분리 정상**(루트 세계의 빨간 배경·빛이 퍼즐에 섞인 화소 0) ② **조명 정상**(Compatibility 그림자 패스 sRGB 보정이 SubViewport에서도 맞음 — 품질별 평균 색 차 ≤ 1) ③ **그림자 = 거리 문제**: 퍼즐 카메라가 보드에서 멀어(8×8 iso_default 23.9 m) 표 값 20 m면 그림자 화소 0.19 % → 거리 = max(표 값, 카메라 → 맞춤 상자 가장 먼 꼭짓점 + 2 m)(31 m에서 1.80 %) — PERFORMANCE_PLAN §5.4 SH-3 ④ **glow는 퍼즐 SubViewport에서 품질과 상관없이 끔**(high에서 화소 80.6 %가 순백 — PERFORMANCE_PLAN §6) ⑤ 깊이 안개는 동작하나 지수 0.03이면 보드 전체가 뿌옇다(지금 퍼즐은 안개를 쓰지 않음). VRAM·프레임 비용 = PT-AB M4 참고 측정(`docs/release/perf/2026-12-07_M4-DEV_P3_puzzle_view_ab.md` — **판정 불가, A 유지**, 기준 저사양 기기 측정 대기).

### 4.7 보드 카메라 프리셋과 맞춤 규칙 (`StagePresentation.camera_preset` 값 목록 — DATA_MODEL §7.12, GAME_DESIGN §4.2.2와 일치)

GAME_DESIGN §4.2.2의 학습 근거(**보드 남쪽에서 북쪽을 보는 고정 3/4 시점, N = 화면 위**, 45° 대각 시점 금지 — 좌우 회전 학습)를 따른다. 프리셋 값은 GAME_DESIGN 제안을 그대로 확정 목록으로 삼는다.

| 값 | 요(yaw) | 피치 | 투영 | 용도 |
|---|---|---|---|---|
| `iso_default` (기본) | 15° | 55° | 원근 FOV 35° | 대부분의 스테이지. 살짝 비스듬해 타일 옆면(무드보드의 흙·바위 옆면)과 높이 차가 보인다 |
| `iso_low` | 15° | 40° | 원근 FOV 35° | 높이 차가 큰 스테이지(점프 읽기). **깊이가 너비의 약 0.7배**(실측 8×8 Compact 가운데 칸 36.0 × 25.3 px — P3-V N-V09) → 작은 보드·≥ 1600 px 창·더 완만한 피치 중 하나가 필요, P4 W1 점프 스테이지 설계 때 재검토(v0.4.5 — Queen D-060) |
| `wide` | 15° | 60° | 원근 FOV 35° | 10×10 이상 |
| `top_down` | 0° | 80° | 원근 FOV 30°(직교 투영으로 바꿀지는 Phase 3 시안 비교) | 미로·W3 안개 스테이지, 아이가 켜는 "위에서 보기" |

- **맞춤**: 보드 AABB(칸 1 m, `heights`, 엔티티 높이, 보코 키 1.2 m) + **여백 1칸**(GAME_DESIGN)의 8꼭짓점이 BoardFrame 안에 투영될 때까지 거리를 이분 탐색(사각형 비율 반영, 최소 여백 6%). 자동 검사 UX-A10이 모든 스테이지 × 해상도 목록에서 확인(REQ-CHAR-014, PROC-123).
  - **해석(v0.4.5 — Queen D-058 Q-C2d·D-060, P3-C N-C10·P3-G N-G23)**: 요 15° = 남쪽(+Z)에서 **동쪽으로** 돈 각(카메라가 보드 남남동에서 북북서를 봄), `top_down`은 화면 위 = N 유지. 최소 여백 6 % = 화면 너비·높이의 6 %씩(정규 좌표 x·y의 절댓값 ≤ 0.88). 거리를 정한 뒤 카메라 방향(요·피치·FOV)은 그대로 두고 자기 오른쪽·위로 옮겨 **8꼭짓점 투영 범위의 가운데를 화면 가운데에** 맞춘다 — 상자 가운데(3D)를 바라보면 원근 때문에 아래 꼭짓점만 여백에 닿고 위가 13~16 % 비었다(높이 채움 79 % → 맞춘 뒤 88 %, 가운데 칸 약 10~13 % 커짐 — 실측). 맞춤 시점은 그대로(스테이지 열 때·상자·돌리기·크기 변경 — 실행 중 움직임 없음).
- **칸 크기 기준(v0.4.5 — Queen D-060·D-062, P3-V 실측이 v0.4.4 어림을 대신함)**: v0.4.4의 "칸 한 변 ≥ 40 px(추정)"과 어림(12×12 ≈ 43 px 통과)은 15° 요·55° 피치·원근·보코 키 상자를 빼고 계산한 것이라 실측이 반박했다(12×12 Compact 가운데 칸 = 카메라 가운데 맞춤 뒤 29.1 × 23.5 px — P3-G N-G23). 지금 기준: ① **8꼭짓점이 BoardFrame 안 = 모든 보드·해상도에서 엄격** ② **보드 ≤ 8×8(W1 한도)의 `iso_default`·`top_down`**: 가운데 칸 투영 너비·깊이 **≥ 40 px(Regular)·≥ 32 px(Compact)**, 먼 줄 최소 변은 보고 줄 ③ **10×10~16×16 = 보고 줄**(12×12 콘텐츠는 Compact에서 위험 → P5 스테이지 설계 때 재검토 — GAME_DESIGN §4.2.1) ④ **`iso_low` ≤ 8×8 = 보고 줄**(위 표 — P4 재검토). **기준을 카메라에 맞춰 더 낮추지 않는다** — 고칠 것은 카메라(위 해석)나 콘텐츠다. 높이 차 3이 있는 8×8 견본(`hills_8x8`)은 Compact 가운데 칸 깊이 31.9 px로 카메라가 이미 여백 한도까지 채운 뒤의 **콘텐츠 한계 탐침**이다(시험이 판정기가 그것을 잡는지 단언 — D-062) → GAME_DESIGN §4.2.1 W1 설계 규칙. 사람 확인 대기: "Compact에서 보석·화살표가 읽히는가"(D-060).
- **아이 조작**: BoardOverlay 오른쪽 위 🔍 "위에서 보기"(`top_down` 켜기/끄기 — N이 위로 유지되므로 학습 혼동 없음). **90° 돌려 보기 ⟲ ⟳는 기본 숨김**(GAME_DESIGN 결정), 설정 `gameplay.allow_camera_rotate`(DM-UX-07)를 켜면 나타난다. 실행 중 카메라는 스스로 움직이지 않는다(멀미 방지, UX-R20). 스테이지를 다시 열면 프리셋으로 돌아간다.
- **스테이지 시작 소개**(GAME_DESIGN §4.2.2): 보코 가까이에서 보드 전체로 1.2 s 물러나며 목표 칸·아이템이 차례로 반짝 — 클릭하면 건너뜀. 움직임 줄이기면 카메라 이동을 생략(바로 전체 시점)하고, 목표 칸·아이템 강조는 **크기 튐 없이 같은 시간 동안 고정 테두리**로 보인다(§7.7 "반짝이 = 정지"와 같은 뜻 — v0.4.5 Queen D-065 R-β ⑥: v0.4.4의 "반짝임만"은 §7.7과 어긋났다). 소개 중 카메라가 움직이는 동안 SubViewport는 매 프레임 그린다(PERFORMANCE_PLAN §5.10 SV-2 ① — 움직임 줄이기면 이동이 없으므로 한 번).
- **보코 방향 표시**(GAME_DESIGN §3.2 D4·D5): 칸 경계의 화살촉(흰 바탕에 짙은 잉크 테 — v0.4.28. 전에는 발밑 V자, 월드 `accent` 색)은 보코 몸은 비켜 가되 벽 · 친구에 **가려져도 보이게** 깊이 검사 없이 맨 위에 그린다(머티리얼 `no_depth_test` + 높은 `render_priority` — Compatibility에서 동작 확인은 Phase 3, GAME_DESIGN이 물은 "그리기 순서를 위로"의 답). 회전 순간 원호 화살표 0.3 s. `top_down`에서도 보인다.

### 4.8 상단 바와 하단 제어 바 요소

| 요소 | ID(코치 마크용 `ui` 값) | 크기(R / C) | 아이콘 · 레이블 키 | 누르면 | 비활성·숨김 조건 |
|---|---|---|---|---|---|
| 일시정지 | `pause_button` | 64 / 64 | ≡ · `core.ui.pause` | `pause` 모달 + `ExecutionController.pause()` | 없음 |
| 위에서 보기 · 돌려 보기 | `camera_buttons` | 64 / 64 (BoardFrame 안 오른쪽 위) | 🔍 `core.ui.camera.top` · ⟲ ⟳ `core.ui.camera.rotate_left/right` | §4.7 | ⟲ ⟳는 설정이 켜졌을 때만 |
| 제목 블록 | — | 760×72 / 516×64(긴 미션 줄이면 넓어짐 — §4.4) | 섬 그림 · `<module>.world.name` · 스테이지 번호, `<module>.stage.<id>.title`, `…briefing` | Regular: (누를 수 없음) · Compact: 미션 줄이 말줄임이면 누를 때 전문 팝오버(§4.4 — v0.4.5 R-β B18) | 섬 이름 · 번호 = 자리가 모자라면 숨김(§4.3) |
| 목표 칩 | `goal_chips` | 112×64 / 96×64 | 목표 종류 아이콘 + `{current}/{required}` · 툴팁 `core.goal.<type>.summary`(v0.4.18 — P6-ED N-ED-06: `resource_at_least` 요약은 양 `{amount}`를 받는다 — ko "연료 {amount} 이상 남기기", 모듈 `label_key`가 없을 때만) | 칩 아래 목표 문장 + 해당 칸 반짝임(보드 — 별빛 고리 1.8 s, 남은 대상만, 안개 속 칸은 빼고, 움직임 줄이기 = 멈춘 고리) · "+n" 칩 = 묶인 목표 모두(v0.4.24 — BUG-0103) | — |
| 보상 미리보기 | — | 192×64 / 숨김 | ☆☆☆(최고 별) · 🪙 +n(첫 클리어 코인 — B3 값) | 미션 패널 열기 | Compact 숨김 · 자리가 모자라면 숨김(§4.3) |
| 미션 | `mission_button` | 128 / 104 | 📜 · `core.ui.mission` | `mission_panel`(다시 보기) | 없음 |
| 배움 노트 | `guide_button` | 168 / 120 | 📖 · `core.ui.guide` / `core.ui.guide.short` | `learning_guide` push(실행은 일시정지) | 없음 |
| 실행 | `run_button` | 256×88 / **200×80**(v0.4.5 — UX-R08) | ▶ `core.ui.run` · ▶ `core.ui.continue` · ⟳ `core.ui.restart` | §6.1 상태 표 | §6.1 |
| 한 단계 | `step_button` | 192 / 136 | ▶\| · `core.ui.step` | §6.1 | §6.1 |
| 멈춤 | `stop_button` | 192 / 136 | ■ · `core.ui.stop` | §6.1 | 실행 중이 아닐 때 |
| 처음 자리로 | `reset_button` | 272 / 168 | ↺ · `core.ui.reset` | §6.1 | 보드가 이미 처음 상태일 때 |
| 속도 | `speed_toggle` | 160 / 120 | 🐢·🚶·🐇 · `core.ui.speed.slow/normal/fast` | 0.5× → 1× → 2× 순환(§6.5) | 없음 |
| 실행 상태 칩 | — | 512 / 남는 너비(정본 칸 기준 Compact ≈ 252 — v0.4.5, §4.3 칸 너비 규칙) | 상태 아이콘 + `core.ui.status.*` | (누를 수 없음) · 경고가 있으면 "⚠ n" 칩은 누를 수 있음(§6.9) | — |
| 힌트 | `hint_button` | 208 / 148 | 💡 · `core.ui.hint` (+ 단계 점 셋 — v0.4.28: 글자 오른쪽에 세로로) | `hint_card`(§6.10) | 힌트 데이터 없음(모듈 검증상 없어야 함) |

### 4.9 참고 서비스와 다른 점 (REQ-BRAND-016·017 — "그대로 복제하지 않는다")

원문 §2.3은 Apple Swift Playgrounds의 **학습 방식**에서 아이디어를 얻되 UI·콘텐츠를 복제하지 말라고 한다. 다른 블록 코딩 도구(Scratch·Blockly 계열)와도 겹치지 않게 아래를 BoKo 고유 규칙으로 둔다. 비교 대상의 세부 화면은 이 문서에서 단정하지 않으며(기억에 의존하지 않기 위해), 구현 리뷰 때 체크리스트 UX-H12(§11.1)로 실제 화면과 대조한다.

| 항목 | BoKo 고유 설계 | 피하는 것 |
|---|---|---|
| 블록 모양 | **발판 타일 블록**: 무드보드의 떠 있는 타일 발판처럼 윗면이 밝고 아래에 6 px 두께의 어두운 "옆면"이 있는 두꺼운 타일. 블록끼리 홈·돌기로 맞물리지 않고, 왼쪽의 **레일(길)** 위에 순서대로 놓인다 — 레일의 점 = 실행 순번 자리(§5.1) | 직소 퍼즐식 홈·돌기 맞물림 |
| 프로그램 시작·끝 | 레일 위쪽 **"시작" 깃발 발판**, 아래쪽 **"끝" 구름 발판** — 보코가 걷는 길 은유 | 이벤트 모자(hat) 블록으로 시작 |
| 화면 배치 | 3D 왼쪽 · 내 코드 가운데 · 블록 상자 오른쪽 끝, 하단 전체 폭 제어 바(원문 §9.2) | 텍스트 코드 편집기 + 명령 바로가기 줄, 실행 버튼이 결과 화면 안에 있는 구성 |
| 코드 표현 | 블록만(텍스트 코드 없음, PRD 비목표) | 텍스트 코드·자동 완성 |
| 실패 설명 | 보드 위 표시 + 보코 말풍선 + 원인 블록 흔들기를 **동시에**(§6.8) | 콘솔식 오류 메시지 |
| 캐릭터·세계 | 보코와 떠 있는 섬 4개(독자 IP, GAME_DESIGN) | 참고 서비스의 캐릭터·보석·섬 디자인 |

---

## 5. 블록 편집 상호작용 (방식 A — 블록 조립)

관련 REQ: REQ-BLOCK-001·002·003·030·036·040·041, REQ-PLAY-011, REQ-UI-015·811, REQ-EXEC-018·902, REQ-BRAND-017 · D-018 · CODING_ENGINE(B1)과 맞출 것: 카테고리 ID, `block_type`별 슬롯, 편집 연산 이름

**원칙**: 드래그 앤 드롭(a)과 탭(클릭) 추가(b)는 **같은 편집 연산**(ProgramModel `insert/move/remove/set_param`, ARCHITECTURE §3.2)을 부른다 → 두 방식으로 같은 프로그램을 만들 수 있다(REQ-BLOCK-002 수용 기준). BlockEditor는 ProgramModel만 고치고 인터프리터를 부르지 않는다(REQ-BLOCK-040).

### 5.1 블록의 생김새 — 모양은 "무엇을 하는 블록인가", 색은 "어느 무리인가", 아이콘은 "정확히 어떤 동작인가"

| `ui.shape`(DATA_MODEL §4.3) | `block_type` | BoKo 시각 형태 | 크기(R) | 예 |
|---|---|---|---|---|
| `stack` | `command`, `variable`, `function_call` | **발판 타일**: 모서리 14, 윗면 = 카테고리 색, 아래 6 px "옆면" = 같은 색 25% 어둡게, 왼쪽 끝이 레일에 닿음. [아이콘 40][이름 26 px][파라미터 칩] | 높이 64, 너비 = 내용(최소 200) | `move_forward` "➡ 앞으로 가기 [2]" |
| `c_block` | `control`(반복·조건 1분기) | **ㄷ자 발판**: 머리 타일(64) + 왼쪽 팔(폭 24, 카테고리 색) + 꼬리 캡(40, 반복은 ↻·횟수 배지). 안쪽은 카테고리 색 10% 바탕 | 머리 64 · 팔 24 · 꼬리 40 · 빈 몸통 56 | `repeat_times` "🔁 [3]번 반복" |
| `e_block` | `if_else` | ㄷ자 두 칸: 머리(조건 소켓) · "그렇지 않으면" 가운데 띠(48) · 꼬리 | 위와 같음 + 띠 48 | `if_else` |
| `hat` | `function_define` | **이름표 발판**: 위가 둥근 아치(리본) + 몸통 슬롯. 최상위에만(`functions` 줄) | 머리 72 | "⭐ [춤추기] 만들기" |
| `hexagon` | `sensor`, `compare`, `logic` | **양끝이 뾰족한 육각 알약**(참/거짓 값). 조건 소켓에만 맞는다 | 높이 48, 최소 너비 120 | `sense_blocked` "👀 앞이 막혔나?" |
| `reporter` | `value`, `operator` | **양끝이 둥근 알약**(숫자 값) + "#" 표식. 숫자 칩 자리에만 맞는다 | 높이 48, 최소 너비 96 | `op_add` "( ) + ( )" |

- **카테고리**(CODING_ENGINE §1.2 확정 — 8개, 팔레트 순서도 같음): `motion`(이동·회전·점프) · `action`(기다리기·손 쓰기) · `loop` · `condition`(`if`·`if_else` + **감지 3종**) · `function` · `variable`(`value_variable` 포함) · `math`(`value_number`·`op_*` + **비교 3종**) · `logic`. 감지는 `condition` 색의 옅은 변형, 비교는 `math` 색 + 육각 모양으로 구분한다(§7.2).
- **모양이 곧 끼울 자리**: 육각 알약은 육각 소켓에만, 둥근 알약은 둥근 숫자 칩에만, 타일은 레일 위에만 들어간다. 잘못된 자리에 놓으면 "이 블록은 ◇ 모양 칸에 들어가요"처럼 **모양 그림**으로 알려 준다(§5.3). 색각 이상이 있어도 모양·아이콘으로 구분된다(REQ-UI-801).
- **레일(길)**: 프로그램 영역 왼쪽(블록 왼쪽 끝에서 12 px)에 세로로 이어진 4 px 길. 블록마다 레일 위에 지름 28 px 점이 있고, 실행하면 이 점에 순번 숫자가 찍힌다(§6.3). ㄷ자 블록 안에서는 레일이 안쪽으로 한 칸 들어가 "길이 갈라지고 돌아오는" 모양을 만든다.
- **시작·끝**: 레일 맨 위 "🚩 시작" 발판(지울 수 없음, 클릭하면 삽입 커서가 맨 앞으로), 맨 아래 "☁ 끝" 발판. 함수(`functions`)는 프로그램 영역 맨 아래 "📦 내 함수" 구역에 따로 놓인다(원문 §4.1 예시의 START…END = `main` 배열, DATA_MODEL §5.1).
- **잠긴 블록**(`starter_program`의 `locked`): 회색 자물쇠 배지, 끌기·지우기·파라미터 변경 불가. 그 앞뒤에는 블록을 넣을 수 있다.

### 5.2 블록 넣기 — (a) 끌어다 놓기 · (b) 눌러서 넣기

| 단계 | (a) 드래그 앤 드롭 | (b) 탭(클릭) 추가 |
|---|---|---|
| 시작 | 팔레트 타일 또는 프로그램 블록을 누른 채 **8 px 이상** 움직이면 끌기 시작(그 전에는 클릭으로 본다). 프로그램 블록을 끌면 그 블록과 **아래에 딸린 것 없이 그 블록 하나**(ㄷ자면 안쪽 포함)가 따라온다 | 팔레트 타일을 **누르고 8 px 안에서 떼면** 추가 |
| 위치 | 끄는 블록의 "잡은 점"이 아니라 **블록 왼쪽 위 + (24, 32)** 를 기준점으로 가장 가까운 삽입 지점을 찾는다(§5.3) | **삽입 커서** 자리에 들어간다. 커서 = 레일 위 깜빡이는 노란 띠(4 px) + "▶ 여기" 꼬리표. 빈 목록이면 띠는 빈 자리 **위 틈**(첫 블록 앞과 같은 자리)이고, 끄는 중에는 빈 자리 **둘레**를 표시한다 — 안내 글 "여기에 넣어요"를 가로지르지 않는다(Core 0.3.5 — BUG-0107). 기본 위치 = `main`의 끝 |
| 미리 보기 | **겹쳐 그린 미리 보기**(v0.4.5 — Queen D-065 Q8 (a), P3-F N-F-05): 들어갈 자리에 카테고리 색 50% 점선 윤곽 + 레일 점 미리 보기를 **겹쳐** 그린다 — 놓을 수 없으면 윤곽이 주황 + 이유 말풍선(§5.3). 틈은 벌리지 않는다: 틈을 벌리면 끌기 시작 때 잰 후보 자리가 움직여 판정이 흔들린다(끄는 동안 엔진·배치를 다시 부르지 않는 §5.3 원칙). v0.4.4의 "틈이 120 ms 벌어지고 아래 블록이 64 px 밀림"은 **P6 사람 확인 뒤 재검토**(U-UX-21) | 커서 띠가 늘 보이므로 "어디에 들어갈지"가 누르기 전부터 보인다 |
| 놓기 | 놓으면 "딸깍" + 블록이 자리로 80 ms 끼워지는 움직임 | 팔레트에서 커서 자리까지 블록이 **날아가는 250 ms 궤적**(어디에 들어갔는지 눈으로 따라감) + "딸깍" |
| 다음 | 커서가 방금 놓은 블록 **바로 뒤**로 옮겨 간다(이어서 누르면 차례로 쌓인다) | 같음 |

**삽입 커서**(CODING_ENGINE §3.3 ED-CUR1~5가 규칙의 정본, 화면은 그것을 보여 준다): 처음 = `main` 끝 · 프로그램 블록을 클릭 → 그 블록이 **선택**되고 커서는 그 블록 **뒤**로 · "🚩 시작" 클릭 → 맨 앞 · 빈 몸통·빈 ◇ 칸 클릭 → 그 자리 · 블록을 넣으면 커서는 그 블록 뒤, 단 **비어 있는 필수 ◇ 칸이 있으면 그 칸으로**(예: "만약"을 넣으면 커서가 조건 칸에서 깜빡) → 그다음 감싸는 블록이면 첫 몸통 안. 커서가 ◇·숫자 칸에 있을 때는 그 칸이 노란 점선으로 깜빡이고, 그때 감지·계산 블록을 누르면 그 칸에 들어간다. **숫자 칩을 고르면**(칩 누름 = 말풍선이 열림 · 키보드 Enter·Tab — §5.11, v0.4.15 — Queen D-101 CD-2) 커서 = 그 칩 자리(칩이 노란 점선) — 그때 변수·계산 블록을 누르면(키보드 Enter) 칩 자리에 들어간다(끌어 놓기와 같은 연산 — 미리 채운 숫자 칩이면 그 숫자와 바꿔 끼움, CE ED-CUR1). 말풍선이 열린 채 팔레트를 누르면 말풍선이 닫히고 그 누름이 그대로 그 타일로 간다(한 번 = 넣기). **칩 자리는 그 칩이 "골라진 동안"만 대상(v0.4.16 — Queen D-103 ③, R-α RA-03·R-β RB-07)**: 값 블록을 넣지 않고 말풍선을 닫으면(Esc · Enter · 프로그램 영역 다른 곳 누름) 커서는 **칩을 열기 전 자리**로 돌아간다(0.2.1은 칩에 남겨 W1에서도 다음 탭 자리가 바뀌었다). 말풍선이 열린 채 **값 블록**을 누르면(키보드 Enter) 그 칩 자리 · **문장 블록**을 누르면 말풍선을 닫고 돌아간 자리에 넣는다. 팔레트로 옮겨 가는 것(팔레트 누름 · 말풍선 안 Shift+Tab — §5.11)은 닫기가 아니다 — 그동안 칩은 노란 점선 + 커서 꼬리표로 대상임을 보이고(창 확인 목록), 팔레트를 떠나면(Tab · 팔레트 밖 누름) 닫기와 같다. 끌기는 놓는 자리가 정한다(칩 고르기 끝). 맞는 칸이 없으면 "이 블록은 빈칸(◇)에 끼워요"(ED-CUR3). 키보드 ↑↓도 커서를 옮긴다(§5.11).

**왜 둘 다 1급인가**: 마우스 드래그가 서툰 8~9세와 터치패드 사용자(PRD 가정 A-2)는 (b)만으로 모든 스테이지를 풀 수 있어야 한다. 튜토리얼은 (b)를 먼저, (a)는 두 번째 스테이지에서 알려 준다(GAME_DESIGN과 맞출 것).

### 5.3 넉넉한 드롭 판정 (마우스 정밀도가 낮은 아이)

| 규칙 | 값(Regular / Compact) |
|---|---|
| 후보 삽입 지점 | 모든 문장 사이 · 각 몸통의 처음과 끝 · 빈 몸통 자리 · 빈 조건 소켓 · 숫자 칩(`accepts_expression` 입력) |
| 문장 지점 선택 | 기준점(블록 왼쪽 위 + (24,32))과 각 지점 가로선의 **세로 거리 ≤ 48 / 44 px** 중 가장 가까운 것 |
| 가로 허용 범위 | 프로그램 영역 안 전체 + 영역 밖 **96 px**까지(블록이 반쯤 걸쳐도 인정) |
| 중첩 깊이 고르기 | 세로 거리가 같거나 12 px 안이면, 기준점 x가 몸통 들여쓰기선 − 16 px보다 오른쪽이면 **안쪽**, 아니면 **바깥** |
| 떨림 방지(히스테리시스) | 미리 보기 중인 지점에서 다른 지점으로 바뀌려면 새 지점이 **12 px 이상 더 가까워야** 함 |
| 값 소켓(육각·둥근) | 끄는 블록 중심과 소켓 중심 거리 ≤ 56 / 48 px → 소켓이 커지며 빛남 |
| 자동 스크롤 | 끄는 중 프로그램 영역 위·아래 64 px 띠에 들어가면 초당 400 px 스크롤 |
| 놓을 곳이 없는데 놓음 | 팔레트에서 온 블록 → 팔레트로 200 ms 날아 돌아감(아무 일 없음) · 프로그램 블록 → **원래 자리로** 돌아감(지워지지 않음) |
| 놓을 수 없는 자리 | 미리 보기 대신 블록 윤곽이 주황으로 바뀌고 이유 꼬리표 = CODING_ENGINE §3.4의 `reason_code` 문구(`core.editor.drop.<code>`: `wrong_context`·`type_mismatch` → "여기에는 예·아니요 블록(◇)이 들어가"처럼 **모양 그림과 함께**, `too_deep`·`too_many_nodes`·`block_limit`·`max_blocks`·`into_itself`·`recursive_call`·`locked`·`edit_locked`) — 놓으면 돌아감 |
| 한도 초과 | 블록 수가 `max_blocks`·`block_limits`에 닿았으면 끌기 시작부터 막고 블록 수 칩이 흔들림(§5.8) |

**역할 나눔**: *어디가 유효한가*는 domain — 끌기를 시작할 때 `ProgramModel.drop_targets(source, registry, palette, limits)`(CE §3.4)를 **한 번** 불러 유효한 자리 목록(`DropTarget{address, mode, ok, reason_code}`)을 받는다. *그중 어디가 가장 가까운가*는 화면 — `DropResolver`(Node 없는 순수 함수, `presentation/editor/drop_resolver.gd` 제안)가 위 수치로 고른다. 그래서 끄는 동안 프레임마다 엔진을 부르지 않는다(60 FPS). 모든 수치는 Phase 3 플레이테스트(또는 대리 점검)로 조정한다(추정값). 자동 테스트는 "기준점이 지점에서 ±47 px면 그 지점으로, ±49 px면 아님" 같은 경계값으로 `DropResolver`를 단위 테스트한다.

### 5.4 ㄷ자 블록(반복·조건·함수)의 중첩 표현

- 들여쓰기 40 px(Compact 32) = 팔 24 + 여백 16. 안쪽 몸통 바탕은 카테고리 색 10% → 깊이가 짝수면 6%, 홀수면 12%로 번갈아 칠해 **겹겹이 몇 단인지** 눈으로 센다.
- 깊이 4부터는 팔에 작은 단계 점(●●●●)을 찍는다. 최대 깊이는 CODING_ENGINE의 `too_deep` 한도를 따른다 — 한도에 닿은 몸통은 끌기 미리 보기 대신 "더 깊이는 못 넣어요" 꼬리표.
- 빈 몸통: 높이 56 점선 자리 + 흐린 글 "여기에 넣어요"(`core.ui.slot.empty_body`). `required` 몸통(CE 정의)이 비면 실행 시 그 자리가 깜빡인다(§6.7).
- `if_else`의 두 몸통은 "✔ 그렇다면" / "✘ 그렇지 않으면" 띠로 나누고, 실행 중 고른 쪽만 밝게 남긴다(§6.3).
- `repeat_times`의 꼬리 캡: ↻ + 횟수 배지 "×3", 실행 중엔 "2/3". `repeat_until`: 꼬리에 "⟲ 될 때까지"(블록 이름 "될 때까지 반복" — v0.4.5 Queen D-058 CR-A3) + 조건 소켓 요약. `repeat_forever`(D-027): 꼬리에 "∞ 계속" + 작은 깃발 🏁("목표에 닿으면 멈춰요" 툴팁 `core.block.repeat_forever.help`).
- 접기(선택, Could): ㄷ자 머리의 ▾를 누르면 "🔁 3번 반복 (블록 4개)" 한 줄로 접힌다(AST `ui.collapsed`, DATA_MODEL §5.3). 실행 강조가 접힌 블록 안으로 들어가면 자동으로 펼친다.

### 5.5 파라미터 편집 — 큰 −/＋, 숫자 키패드 없음

```text
 블록 위:  ➡ 앞으로 가기 ( 2 )        ← 숫자 칩 56×48, 글자 28 px 굵게 (히트 영역 64×56)
 칩 클릭 → 칩 위에 말풍선 팝오버(param_popover) 320×144:
          ┌──────────────────────────────┐
          │  [ − ]      2      [ ＋ ]     │   − / ＋ 버튼 72×72, 숫자 48 px
          │        1 ─────●──── 9        │   범위 막대(누를 수 없음, 범위 보여 주기)
          └──────────────────────────────┘
```

- 값은 누를 때마다 **바로** 바뀐다(확인 버튼 없음). 바깥을 누르거나 Esc로 닫힌다. 팝오버는 열린 블록을 가리지 않도록 블록 위(공간이 없으면 아래)에 뜬다.
- 범위 `min`/`max`(InputParam, DATA_MODEL §4.4)에 닿으면 그 버튼이 비활성 + 숫자가 살짝 튕김(80 ms). 범위 밖 값은 만들 수 없으므로 `param_out_of_range` 검증 오류가 UI로는 생기지 않는다.
- 꾹 누르기: 400 ms 뒤부터 150 ms마다 1씩. 마우스 휠(칩 위) ±1, 키보드 ←→ 또는 −/＋ ±1.
- 범위 폭이 20을 넘으면(예: `value_number` −99~99, CE §1.3) 팝오버에 [−10] [＋10] 버튼(64×64)이 더 생긴다. 0을 지나 음수가 되면 숫자 앞에 큰 "−" 표시와 색 변화 없이 글자만(음수가 "틀림"처럼 보이지 않게).
- 변수·계산 슬롯의 숫자 칩은 CE §3.6에 따라 편집기가 자동으로 넣은 `value_number`(블록 수에 안 셈)이며, 겉모양은 파라미터 칩과 같다.
- `enum` 입력(있다면): 칩 대신 아이콘 버튼 줄(각 64×64).
- 변경은 ProgramModel `set_param(node_id, name, value)` 1회 = 되돌리기 1칸(팝오버를 닫을 때 연속 변경을 1칸으로 합친다).
- **칩 = 탭 삽입 대상**(v0.4.15 — Queen D-101 CD-2): 칩 자리에 넣을 수 있는 변수·계산 블록이 팔레트에 있으면(켜짐과 상관없이 — 꺼진 타일은 누르면 이유 말풍선) 말풍선 아래에 안내 한 줄 `core.editor.chip.tap_value`("변수·계산 블록을 눌러서 넣을 수도 있어." — 편집기 안내 범주 30자). 그런 블록이 없는 팔레트(모험섬 꼴)에는 안내가 없다. 말풍선 안 Tab = 같은 문장의 다음 칩(이름 칩 포함 — §5.11) · Shift+Tab = 팔레트로(칩 대상 그대로 — v0.4.16) · Delete = 그 칩이 붙은 알약 빼기(v0.4.16).
- **말풍선 자리(v0.4.18 — P6-ED N-ED-03·04, CR-ED-2)**: 말풍선이 지나가는 사각형(팔레트)과 겹치면 반대쪽으로 비켜 뜬다(팔레트가 칩 오른쪽이면 말풍선 오른쪽 끝 = 팔레트 왼쪽 − 8). 프로그램 영역이 좁으면(Compact — 넓은 범위 말풍선 504 > 영역 424) 편집기 왼쪽 밖(보드 위)으로 나갈 수 있다(화면 왼쪽 12까지). 말풍선이 열린 동안 팔레트 위 휠 = 팔레트 누름과 같은 지나감(칩 대상 그대로 — 휠은 팔레트를 넘긴다). 처음 연 말풍선 높이 = 다시 연 높이(안내 줄 폭을 먼저 맞춘 뒤 잰다 — Phase 5 남은 일 R-1·R-3 닫음).

### 5.6 값 슬롯(L3 조건 · L4 계산)

- **조건 소켓**(육각, 빈 상태): 높이 48, 너비 120, 점선 + "?" 아이콘. 비어 있으면 실행 전 검증(`empty_slot`)으로 깜빡인다.
- **숫자 칩 + 식**(`accepts_expression=true`, L4): 칩에 둥근 알약(`value_variable`, `op_*`)을 끌어다 놓으면 칩 자리에 알약이 들어가고 칩은 사라진다. **누르기·키보드로도 같다**(v0.4.15 — 칩을 고르고 알약 타일을 누름, §5.2 삽입 커서). 알약을 빼면 칩이 숫자(블록 기본값)로 돌아온다(되돌리기 = 알약 다시). **키보드로 빼기(v0.4.16 — R-β RB-02)**: 그 문장 Enter = 칩 차례 첫 칩(알약의 이름 칩까지) → 말풍선·이름 고르기 안 Delete = 그 알약 빼기 · 칩이 없고 ◇ 칸에 알약만 있으면 Enter = 그 알약 선택(Delete = 빼기). 리터럴이 들어 있는 칩도 소켓처럼 받는다(덮어쓰기 미리 보기).
- **긴 프로그램 넘김(v0.4.16 — Core 0.2.2, R-β RB-06)**: 칩을 고르면(누름 · 키) 그 칩이, 블록을 넣으면 그 블록이 프로그램 영역 넘김 칸 안에 **다** 보이게 바로 넘긴다(세로·가로 — 가장자리 여백 16 · 말풍선은 넘긴 뒤 자리에). 넘김 막대 두께 = 테마 값 `UiTokens.PROGRAM_SCROLLBAR` 24(엔진 기본 8 — 손잡이 최소 길이 48): 막대는 누를 것이 아니다(UX-A01 — 넘기는 영역은 판정 밖) — 주된 넘김 수단은 자동 넘김 + 휠(Shift+휠 = 가로)이고 막대는 보조라, 보조 대상 48의 절반으로 블록 자리(Compact 400 폭)를 덜 먹게 했다. **머리줄 접기 · 가로 넘김 단추(v0.4.18 — P6-ED N-ED-01·02, CR-ED-1)**: ① **접기** = 머리줄 오른쪽 끝(↷ 다음) 64×64 단추(⌃/⌄ — 툴팁 `core.editor.header.fold`·`core.editor.header.unfold`). **변수 띠가 있는 스테이지에서만** 보인다. 누르면 변수 띠를 숨기고 넘김 칸이 그만큼 길어진다. 실행 중(편집 잠금)에는 접혀 있어도 띠가 보인다(REQ-BLOCK-020 지금 값). 기본 = 펼침, 세션 동안만(저장 안 함). Compact에서 머리줄이 넘치면 블록 수 칩이 줄어든다(접기 단추가 ↷를 밀어내지 않음) ② **◀ ▶** = 넘김 칸 아래 오른쪽 정렬 64×64 둘(간격 12). **내용이 보이는 폭보다 넓을 때만** 보인다. 한 번 = 보이는 폭의 절반(≥ 76 px), 끝에 닿으면 그쪽 단추가 흐려진다. 보기만 바꾸므로 실행 중에도 된다. 넘김 막대(24)는 그대로 둔다. 키보드 차례 = 5.11절.
- 알약 안 알약(중첩 계산)은 깊이 2까지만 화면에서 권장 — 그 이상은 검증기 한도(`too_deep`)를 따른다(CE).
- **실행 중 값 보기**(REQ-BLOCK-020 「실행 중 현재 값을 화면에서 볼 수 있다」): 프로그램 영역 머리줄 아래 **변수 띠**(높이 48 — 「변수 만들기」 단추가 있으면 64: 누르는 단추 = UX-A01 64, 변수 칩은 보조 대상 48 — v0.4.15 CD-4)에 `🧮 연료 6 · 걸음 2`처럼 모든 변수의 현재 값이 보인다(변수가 있는 스테이지만). 실행 중·끝난 뒤에는 변수 블록·변수 알약의 이름 칩 오른쪽 아래에도 같은 값의 작은 꼬리표 "= 6"이 걸린다 **[Core 0.3.5]**(좁은 화면에서 오른쪽 끝이 보이는 폭 밖이면 그만큼 왼쪽으로 — 블록 크기는 바뀌지 않는다). IDLE·고치기에서 숨긴다.
  - **변수 띠 갱신(v0.4.5 — Queen D-065 계약 C6-6 · R-β B2)**: 모드와 상관없이 — 자동 실행(Run) 중·한 단계 중·결과 연출 중 모두 — 화면이 실행 표시를 반영할 때마다(`refresh_run_view`) `BlockEditor.show_variable_values(values)`(variable_id → 정수)로 띠 값을 바꾸고, 바뀐 값은 그 칩이 노랗게 0.7초 반짝(0.35초 머묾 + 0.35초 흐려짐 — 거듭 바뀌면 깜빡이지 않고 머묾, UX-R19 · 움직임 줄이기면 둘레 고리만 — **Core 0.3.5**에서 만듦). **끝난 뒤(성공·실패·멈춤)에도 마지막 값을 남기고**, IDLE(처음 자리로 · 다음 실행의 `prepare`)에서 비운다. v0.4.4까지 구현은 한 단계 모드에서만 띠를 갱신해 Run 중·끝난 뒤 값이 안 보였다(R-β B2). 한 단계 꼬리표(`show_step_info`)는 한 단계 전용 그대로다(§6.4).
  - **Phase(v0.4.5 — Queen D-065 Q9 + R-β B8)**: 이번(P3) = 변수 띠 실행 중 갱신. 블록·알약 옆 값 꼬리표 "= 6"은 P6로 옮겼다가 만들지 않은 채 남아(D-170) **Core 0.3.5에서 만들었다**(P8-E). 요구를 줄인 것이 아니라 일정이다 — REQ-BLOCK-020 수용 기준("실행 중 현재 값")은 변수 띠로 채워지고, 블록 옆 말풍선은 설계의 다듬기라 P6 UI 개선에서 만든다(Phase 3 보고서 미구현 표에 적는다).

### 5.7 선택 · 지우기 · 복사 · 되돌리기

| 동작 | 방법 | 피드백 |
|---|---|---|
| 선택 | 프로그램 블록 클릭(끌지 않고) | 4 px 흰 테두리 + 위에 작은 도구 띠 `[🗑 빼기] [⧉ 복사] / [🔁 감싸기] [↥ 풀기]`(**2×2 격자** — 한 줄이면 576(Compact 424)을 넘는다, v0.4.5 Queen D-061 CR-F3·P3-F N-F-09. 각 64 높이, 레이블 포함 — CE §3.3 "큰 버튼"). 감싸기 = 팔레트에 있는 감싸는 블록(`repeat_*`·`if`·`if_else`) 중 하나를 골라 선택 블록을 그 안에 넣기(CE `Wrap`), 풀기 = 감싸는 블록을 없애고 안쪽을 펼치기(`Unwrap`, 감싸는 블록일 때만 보임). Shift+클릭으로 같은 목록의 연속 블록 여러 개 선택(감싸기용, Could) |
| 지우기 | ① 휴지통(끄는 중 프로그램 영역 오른쪽 아래에 96×96으로 나타남)에 놓기 ② **팔레트 위에 놓기** ③ 도구 띠 🗑 ④ Delete/Backspace | 블록이 "뿅" 하고 작아지며 사라짐(200 ms). 2개 이상(ㄷ자+안쪽)이 지워지면 "블록 4개를 뺐어" + **[↶ 되돌리기]** 안내(`core.ui.toast.removed`) — v0.4.5(Queen D-061 CR-F3, P3-F N-F-13): 공용 토스트(WF-14)에는 단추가 없어 **편집기 말풍선**(문장 + [되돌리기])으로 보인다. 이 말풍선은 **다음 편집이 오면 닫힌다**(v0.4.19 — Queen D-116 CR-I0-13 · BUG-0069: [되돌리기]가 그 뺌만 가리키게) |
| 복사 | 도구 띠 ⧉ → 선택 블록 바로 뒤에 복사본(`node_id`는 새로 발급 — DATA_MODEL `next_node_seq`) | 복사본이 옆에서 미끄러져 들어감 |
| 되돌리기 / 다시하기 | 머리줄 ↶ ↷(64×64, 아이콘만 허용 목록) · Ctrl/Cmd+Z, Ctrl/Cmd+Shift+Z(또는 Ctrl+Y) | 바뀐 블록이 300 ms 반짝 |
| 모두 지우기 | ⋯ 메뉴(**자리 = "📜 내 코드" 제목 줄 오른쪽 끝**, 48×48 편집기 보조 대상 — v0.4.6 Queen D-066 D1·P3-J N-J01: Compact 머리줄에는 64 단추가 하나 더 들어가지 않는다, Regular·Compact 같은 자리) → "모두 지우기" → **확인 대화 상자**(REQ-UI-811 — Should, P3: OD-17 "Should 전부" 채택이라 이번에 만든다, Queen D-065 R-β B4): "블록을 모두 뺄까? · 되돌리기로 다시 가져올 수 있어" [그대로 두기(기본)] [모두 빼기]. **연산(Queen D-065 계약 C6-2)**: 새 연산 종류를 만들지 않는다 — 고정 블록(🚩 시작·☁ 끝) 밖의 최상위 노드(`main` 문장 → 함수 정의 순)를 지우는 연산 묶음 **하나**(CE ED-BATCH `Composite` — 전부 아니면 전무)를 적용한다. 이미 비었으면 아무 일도 하지 않는다(되돌리기 기록 없음). **잠긴 블록(`starter_program` `locked`)은 묶음에서 뺀다**(v0.4.6 — Queen D-066 Q-N2: 넣으면 묶음 전체가 `locked`로 실패 — 잠긴 것만 남고 나머지는 지워진다, CE §3.2 ED-R4). 실행 중 잠금은 다른 편집과 같다(§6.6) | 되돌리기 **1칸**으로 전부 복구 |

되돌리기 깊이는 CODING_ENGINE K-14 = **100단계**(UI 요구 최소 30칸을 넘음). 실행·Reset·Restart는 되돌리기 기록에 넣지 않는다(편집만). 스테이지를 나가면 기록은 사라지고 초안(`drafts`)만 남는다.

### 5.8 블록 수 한도 표시 (원문 §6 W2 「제한된 블록으로」, REQ-BLOCK-041)

- 머리줄 **블록 수 칩**: `🧩 7 / 12`(`core.ui.block_count` = "블록 {used}/{max}") + 칩 아래 12칸 막대. `max_blocks`가 없으면 `🧩 7`만.
  - 상태: 평소 흰 칩 · 80% 이상 = 색 변화 없이 막대 칸만 채워짐(압박 없이 "얼마 남았나"만 — D-026) · 한도 도달 = **주황**(`oops.orange`) 테두리 + 🔒 + 팔레트 전체 흐려짐(70%) · 넘음(초안 복원 등으로 생길 때만) = **주황** 채움 + "!" — 실행 버튼 비활성 + 안내 "블록이 너무 많아. 몇 개 빼 볼까?"(`core.validate.max_blocks_exceeded`). **빨강은 쓰지 않는다**(D-035, QD-9 — CODING_ENGINE §3.8의 "카운터가 빨갛게"는 이 문서의 주황으로 읽는다).
- 블록별 한도(`block_limits`): 팔레트 타일 이름 뒤 배지 "×2"(남은 개수 — Compact 타일은 그림 아래, v0.4.28). 0이 되면 타일 흐림 + 🔒(Compact는 그림 귀퉁이에 겹쳐 — 이름 칸을 먹지 않아 낱말이 끊기지 않는다) + 툴팁 "이 블록은 다 썼어"(`core.ui.palette.limit_reached`).
- 셈은 DATA_MODEL §5.6 `blocks_used`와 **같은 함수**를 쓴다 — 칩 숫자와 별점 판정 숫자가 어긋나지 않게(CE 공용 함수). CODING_ENGINE K-15에 따라 숫자 칸(`value_number`)은 세지 않으므로, 숫자 알약을 넣어도 칩 숫자는 그대로다(아이에게 "숫자는 블록으로 안 세" 툴팁).
- 3별 기준(par)을 퍼즐 화면에 보일지는 GAME_DESIGN 결정(U-UX-13). 보인다면 미션 패널 안 "도전: 블록 7개 이하로 ★★★"로만(퍼즐 화면 상단에는 넣지 않음 — 압박 완화, D-026).

### 5.9 팔레트 — 구성 · 잠금 · 새 블록 등장

- **내용 = 스테이지 `palette.blocks`만**(REQ-BLOCK-036). 아직 배우지 않은 블록은 보이지 않는다(잠긴 실루엣도 두지 않음 — 화면을 단순하게).
- **순서·묶음**: 카테고리 순서 motion → action → loop → condition → function → variable → math → logic(§7.2), 같은 카테고리 안은 `blocks.json` 순서. 카테고리가 2개 이상이면 묶음마다 얇은 머리(아이콘 + 이름 22 px, 높이 32 — 누를 수 없음).
- **타일**: [아이콘][이름] 248×64(Compact 176×64, 이름 2줄 허용). 마우스를 400 ms 올리면 툴팁 = 한 줄 설명(`desc_key`) + 작은 그림(보코가 하는 동작 3프레임, 아이콘 세트에 포함).
- **새 블록 등장**(그 블록을 처음 보는 스테이지 — 저장 `ui_state.seen_blocks`, DM-UX-04):
  1. 스테이지가 열리면 가운데에 **새 블록 카드**(`new_block_card`, 864×440 모달 — v0.4.28, 전에는 720×480): 큰 블록 그림 · 이름 · 한 줄 설명 · 보코가 그 동작을 하는 짧은 반복 그림 · [알았어! ✓](주 행동). 움직임 줄이기면 반복 그림 대신 정지 그림 3장. **v0.4.28**: 새 블록이 여럿이어도 넘기지 않게 배치와 블록 배율(1.5 · 1.25 · 1)을 스스로 고른다(출시된 모든 묶음이 들어감). 설명 문장(v0.4.8 — Queen D-074 Q-P4-17) = 스테이지 맥락 선택 키 `<module_id>.stage.<local_id>.new_block`이 있으면 그것, 없으면 블록 `description_key`(DATA_MODEL §3.2).
  2. 카드를 닫으면 블록이 팔레트 자리로 **날아 들어가고**(400 ms) 타일 왼쪽 위에 작은 **노란 별**(첫 사용까지 유지 — v0.4.28. 전에는 "새것" 꼬리표가 블록 이름을 가렸다. "새것" 글자는 도움말 풍선 맨 앞과 새 블록 카드 그림에).
  3. 배움 노트 블록 사전에 그 블록 카드가 생긴다(REQ-UI-010).
  - **v0.4.11 — 안내를 띄울지(Queen D-086 RB-03 — P4의 Q-R1 되돌림)**: 새 블록 카드 · 튜토리얼 코치(§5.12) · 한 단계 첫 말풍선(§6.3)은 **본 기록만**으로 정한다 — 카드 = `ui_state.seen_blocks`, 코치·말풍선 = `ui_state.seen_tips`(`tutorial:<stage_id>`·`step_mode` — DATA_MODEL §12.3). 섬 첫 진입 기록(`first_entered_at`)과 **무관**하다: 월드맵 📋 스테이지 목록으로 허브를 거치지 않고 들어간 퍼즐에도 뜬다. 안내를 보지 않아야 하는 시험은 본 기록을 준비한다(시험 셸 기본 저장 D-085 그대로). 구현 = P4-FP 단계 6.
  - **v0.4.11 기록(P4-R N-R05·N-R07)**: 카드·코치는 **퍼즐 화면이 자기 자식 오버레이로** 띄운다(UIManager 모달로 쌓으면 퍼즐 화면이 맨 위가 아니게 되어 보드 그리기·단축키가 멈춘다 — 화면 계약 `setup(services, args)`는 그대로, 표 등록은 열거·시험용). 카드 args = `{block_id, stage_id}` + 선택 `block_ids`(Array — 한 스테이지에 새 블록이 둘 이상이면 카드 하나에 함께, 스테이지 맥락 문장 하나). 2·3의 날아가기·"NEW" 리본·보코 반복 그림은 **P6**(Q-P4-5 "연출 다듬기" — 보고서 미구현 표).
  - **v0.4.18 — P6 구현 기록(P6-ED N-ED-07·13·14 · P6-AR 새 블록 그림 · Queen D-114 Q-ED-2 · D-115 Q-LG-4)**: 보코 반복 그림 = 블록마다 **반복 그림 한 장**(블록 하나면 240×160, 둘 이상이면 192×120 — 위 1의 "정지 그림 3장" 대신 움직임 줄이기 = 멈춘 한 장). 「알았어!」 뒤 카드의 블록 자리에서 팔레트 타일로 0.4 s 날아가는 그림(움직임 줄이기 = 날지 않음, 리본만). 타일 오른쪽 위 "NEW" 리본(`core.editor.new_block.ribbon` — ko 「새것」 · 누름·깜빡임 없음)은 **처음 넣을 때까지, 그 세션 동안만**(저장하지 않는다 — 스테이지를 나가면 사라짐). 배움 노트 블록 사전도 같은 그림을 쓴다(WF-13).
- **팔레트가 길 때**: 위아래 ▲▼ 버튼(64×64) + 휠. 자동 스크롤은 하지 않는다(아이가 잃어버리지 않게).
- **즉시 실행(제안 Q-08, REQ-BLOCK-903 Could — CODING_ENGINE §11)**: 채택되면 팔레트 타일과 프로그램 블록에 마우스를 올렸을 때 오른쪽 끝에 "▶ 해 보기" 미니 버튼(히트 48×48, 툴팁 `core.ui.instant.try`). IDLE·STOPPED·EXPLORED에서만(실행 중 비활성, 끝 상태면 먼저 자동 Reset — CE IX-R1). **지금 보드 상태에서** 그 블록만 실행하고 평가·보상·별과 무관 — 목표를 다 이뤄도 성공이 아니라 배너 "길을 찾았어! 이제 블록으로 프로그램을 만들어 볼까?"(별·코인 없음, IX-R2). 상태 칩 "둘러보는 중"(EXPLORED). 선택 확장 "● 기록하기" 토글(프로그램 영역 머리줄)을 켜면 해 본 블록이 커서 자리에 차례로 쌓인다(CE §11.4). 채택 전까지 숨김(U-UX-11).

### 5.10 함수·변수 이름 — 키보드 없이 (CODING_ENGINE BD-4·BD-7)

- 아이는 이름을 **타이핑하지 않는다**. 함수 = 그림 이름 프리셋 8개(`core.func.preset_a`~`preset_h`, 예: ⭐ 별 · 🌙 달 · ☁ 구름 …), 변수 = 프리셋(`core.var.preset_*`) 또는 스테이지가 준 이름(예: ⛽ 연료 `core.var.fuel`). 프리셋의 그림·이름 목록은 GAME_DESIGN, 키 형식은 DATA_MODEL §5.2.
- 고르는 방법: `function_define`·변수 블록을 넣으면 이름 칩이 자동으로 빈 프리셋을 고르고(`f1`~`f8` 빈 번호 — 아이에게 안 보임), 칩을 누르면 그림 이름 8개 격자(각 120×96)에서 바꾼다. 키보드 = 그 블록 Enter(이름 칩) → ←→↑↓ 칸 · Enter 고르기(v0.4.16 — §5.11).
- 자유 이름(`label`, ≤ 12자)은 형식만 있고 **v1 편집기에는 노출하지 않는다**(CE BD-4 — 타이핑 부담·실명 유입 방지, D-011).
- 함수를 만들면 팔레트 맨 위 "📦 내 함수" 묶음에 그 함수의 **부르기 타일**(`function_call`, 같은 그림·이름)이 자동으로 생긴다. 프로그램 영역에서는 "📦 내 함수" 구역(레일 아래)에 정의 블록이 놓인다.
- 변수가 있는 스테이지는 프로그램 영역 머리줄 아래 변수 띠(§5.6)에 그림 이름 + 현재 값.

### 5.11 키보드만으로 편집 (REQ-UI-808 확장, §8)

| 키 | 동작 |
|---|---|
| Tab / Shift+Tab | 영역 이동: 상단 바 → 팔레트 → 프로그램 → **프로그램 머리줄 도구**(v0.4.16 — R-β RB-01: 기록하기 → ↶ → ↷ → 「변수 만들기」 → ⋯, 보이는 것만 · v0.4.18 — P6-ED N-ED-01·02·05: 기록하기 → ↶ → ↷ → 접기 → 변수 칩 → 「변수 만들기」 → ⋯ → ◀ → ▶) → 제어 바 (포커스 링 §7.3) |
| Enter·Space (머리줄 도구) | 그 도구 누름(v0.4.16) — 「변수 만들기」 뒤 초점은 새 「변수 만들기」(남은 자리가 있으면) 또는 프로그램 영역 · ⋯ = 메뉴를 열고 초점 = 「모두 지우기」(Enter = 확인 대화 상자 · Esc = 닫고 ⋯로) · 변수 칩 = 이름 고르기(마우스 놓기와 같은 길 — 고르거나 Esc로 닫으면 초점 = 그 변수 칩, v0.4.18 N-ED-05) |
| ↑ ↓ (팔레트) | 블록 고르기 · Enter = 커서 자리에 넣기 · **꺼진 타일도 고른다**(v0.4.16 — Enter = 이유 말풍선, 마우스 누름과 같음: 「변수 만들기」 전 변수 타일 "먼저 변수를 만들어 봐") |
| ↑ ↓ (프로그램) | 삽입 커서·선택을 위아래로 · → = ㄷ자 몸통 안으로(빈 몸통 = 그 처음), ← = 밖으로 · **맨 위 정지점 = 🚩 시작 발판**(v0.4.16 — Queen Q-F2-5: 고르면 블록 선택 없이 커서 = main 처음 — 빈 main · 첫 블록 앞에 넣기, 시작 발판 누름과 같음 · 흰 테두리 · Esc = 풀기). 전에는 함수를 먼저 만들고 그 몸통을 쌓으면 키보드로 빈 main에 돌아갈 길이 없었다 |
| Enter (프로그램) | 선택 블록의 칩 차례 첫 칩 말풍선 열기(머리 줄 차례 — 칩 자리·◇ 칸에 든 알약의 칩까지, v0.4.16 RB-02) — 숫자 칩이면 그 칩이 삽입 대상(§5.2 — 골라진 동안만, v0.4.16 D-103 ③). 칩이 없고 ◇ 칸에 알약만 있으면 그 알약을 고른다(Delete = 빼기 · ← = 문장으로) |
| Tab (칩 말풍선·이름 고르기 안) | 같은 문장의 다음 칩(머리 줄 차례 — ◇ 칸 안 식 블록의 칩까지, 몸통 안 문장은 빼고 · 끝에서 처음으로, v0.4.15) |
| Shift+Tab (칩 말풍선·이름 고르기 안) | **팔레트로**(v0.4.16 — Queen D-103 ③ "말풍선 → Shift+Tab 팔레트 → 값 블록 Enter" · Q-F2-1 받음): 숫자 칩이면 그 칩이 대상인 채(값 블록 Enter = 칩 자리 · 문장 블록 Enter = 칩을 열기 전 자리) · 이름 칩이면 칩 고르기를 닫고 팔레트. v0.4.15의 "앞 칩"은 이것으로 바뀜(앞 칩 = Tab 고리) |
| ←→↑↓ · Enter·Space (이름 고르기 안) | 칸 옮기기(격자 4열 — 끝에서 멈춤, 열리면 지금 이름 칸) · 그 이름 고르기(v0.4.16 — Queen Q-F2-3: 전에는 칸이 누름 초점만이라 키보드로 다른 이름을 못 골랐다) |
| Esc · Enter (칩 말풍선) · Esc (이름 고르기) | 닫기 — 커서 = 칩을 열기 전 자리(v0.4.16) · 초점 = 프로그램 영역 |
| Delete / Backspace (칩 말풍선·이름 고르기 안) | 그 칩이 붙은 알약(칩 자리·◇ 칸의 값·계산·감지·논리) 빼기 — 칩 자리는 숫자로, ◇ 칸은 빈칸으로(v0.4.16 RB-02). 문장에 바로 붙은 칩이면 아무 일 없음 |
| Alt+↑ / Alt+↓ | 선택 블록을 한 칸 위/아래로 옮기기(`move`) |
| Delete / Backspace | 선택 블록 빼기 |
| Ctrl/Cmd+Z · Ctrl/Cmd+Shift+Z | 되돌리기 · 다시하기 |
| Ctrl/Cmd+D | 복사 |

### 5.12 코치 마크(튜토리얼) 대상 ID — `TutorialStep.highlight.ui` 값 목록 (DATA_MODEL §7.12)

형식 `^[a-z_]+(:[a-z0-9_]+){0,2}$`. 모르는 값은 모듈 검증 경고 + 강조 없이 말풍선만 표시. **손 그림(v0.4.28)**: 손끝이 대상의 아래 가장자리에 닿고(하단 바는 위 가장자리), 말풍선은 손과 대상을 가리지 않는 자리에. 말풍선의 얼굴 = 보코 3D 초상.

| 값 | 가리키는 것 |
|---|---|
| `palette` · `palette_block:<block_id>` | 팔레트 전체 · 특정 타일 |
| `program_area` · `program_start` · `program_end` · `insert_cursor` | 프로그램 영역 · 🚩 시작 · ☁ 끝 · 삽입 커서 |
| `program_node:<node_id>` · `param_chip:<node_id>:<param>` | `starter_program`의 특정 블록 · 그 블록의 숫자 칩 |
| `block_counter` · `undo_button` · `trash` | 블록 수 칩 · 되돌리기 · 휴지통(끄는 중) |
| `run_button` · `step_button` · `stop_button` · `reset_button` · `speed_toggle` · `hint_button` | 제어 바 |
| `mission_button` · `guide_button` · `goal_chips` · `pause_button` | 상단 바 |
| `board` · `board_actor` · `camera_buttons` | 3D 영역 · 보코 · 카메라 버튼 |

코치 마크 표시: 대상 바깥을 `#1E2A3B` 60%로 어둡게, 대상은 모서리 16의 밝은 구멍 + 2 px 흰 테두리 + 숨쉬는 빛(1.2 s 주기 — 움직임 줄이기면 정지). **구멍 = 대상의 보이는 사각형**(v0.4.15 — Queen D-101 CD-3): 팔레트 타일 대상(`palette_block:*`)은 단계를 보일 때 보이게 넘긴다(블록을 넣을 때마다 다시 만든 타일 포함) · 대상이 넘김 영역에 일부·전부 가려지면(아이가 넘김) 구멍 = 그 넘김 칸(팔레트 = 제목·타일·▲▼) — ▲▼·휠이 어둠에 막히지 않고, 대상이 다 보이면 구멍이 대상으로 돌아온다(자동으로 다시 넘기지 않는다). 보코 말풍선(≤ 30자) + 손가락 그림이 끌기 경로를 1회 보여 줌. `advance_on`(DATA_MODEL)에 맞춰 넘어가고, "건너뛰기"(64 px) 항상 있음 — **자리(v0.4.11 — P4-I2 N-I2-10)**: 퍼즐 화면이 넘긴 안전 구역 둘(① 팔레트 타일 위 띠 ② 보드 위 띠) 중 구멍에서 12 px 이상 떨어진 자리(Compact (1056, 84) 212×64 · Regular (1684, 104)), 구멍이 ①을 덮으면 ② 보드 오른쪽 위 — 고정 (w − 244, 104)는 Compact에서 프로그램 머리줄 ↷와 겹쳐 UX-A02가 실패했다. **말풍선 자리(Queen D-086 RB-09)**: 대상이 있으면 대상 옆(구멍과 겹치지 않게), **대상이 없는 말풍선**은 퍼즐 화면이 넘긴 구역(편집기 열 = 프로그램 + 팔레트)의 **오른쪽 아래** — 보드 0 · 프로그램 영역 가운데 절반 0 · 제어 바 0(v0.4.12 — P4-FP 구현 기록, D-088 CR-FP1). **키보드(Queen D-086 RB-01 — 덫 금지, §8)**: [다음]·「건너뛰기」는 포커스를 받고 Enter·Space = 누름, **Esc = 코치 닫기**(코치가 맨 위 덮개 — 일시정지 메뉴를 열지 않는다, §2.3-3 뒤로 규칙), 실제 키 이벤트 시험. v0.4.12: Tab 사슬 맨 앞 = 「건너뛰기」, 그다음 구멍 안 대상·[다음] · **말풍선만 있는 단계**(대상 없음 · `advance_on` ≠ tap)는 초점을 옮기지 않는다 — 실행 단추를 누르던 손의 Enter가 코치를 건너뛰지 않게(N-FP02). 구멍 안 대상은 아이가 직접 누른다(구멍 밖만 어둡게·누름 막음 — P4-R N-R05). **작은 구멍(v0.4.12 — D-088 CR-FP1, P4-FP N-FP01)**: 지금 단계가 기다리는 사건을 일으키는 단추(블록 넣기 → 팔레트 · 실행 시작·끝·성공 → 실행 단추)가 구멍 밖이면 코치가 그것도 **작은 구멍**(흰 테두리, 숨쉬는 빛 없음)으로 밝혀 누를 수 있게 하고 Tab 사슬에도 넣는다 — 어둠 = 화면에서 구멍들을 뺀 가로 띠(구멍 하나면 전과 같은 네 조각). 그러지 않으면 "실행을 눌러 봐" 단계에서 실행 단추가 어둠 밑이라 「건너뛰기」 말고 길이 없었다(모험섬 s02 셋째 단계). **창 크기·배치 모드·글자 크기·언어가 바뀌면** 지금 단계를 다시 보인다(대상 타일을 다시 만들어도 구멍이 돌아온다 — P4-I2 CR-I2-1, 구현 P4-FP). **튜토리얼 단계가 실행 끝(`advance_on: run_finished`)을 기다리는 동안은 그 실행이 실패로 끝나도 실패 패널(§6.8)을 띄우지 않고 코치 마크가 다음 단계를 안내한다**(v0.4.8 — Queen D-074 Q-P4-16, GAME_DESIGN §8.4 s02의 일부러 깃발에 못 미치는 실행).

### 5.13 BlockEditor가 내는 의도(intent) — 다른 계층과의 계약 초안

| UI 의도 | 받는 쪽 | 비고 |
|---|---|---|
| `insert(block_id, parent_node_id, slot, index)` · `move(node_id, parent_node_id, slot, index)` · `remove(node_id)` · `set_param(node_id, name, value)` · `duplicate(node_id)` · (ㄷ자로 감싸기/풀기 `wrap`/`unwrap` — 채택 시) · `undo()` · `redo()` | ProgramModel(domain) | 이름·시그니처는 CODING_ENGINE §3(명령 패턴 Insert·Move·Remove·SetParam·Wrap·Unwrap·Duplicate, K-14)이 정본. 모든 연산은 성공/실패 `Result`를 돌려주고, 실패(규칙 위반)면 UI는 블록을 원래 자리로 돌린다. **떠 있는 블록(어디에도 안 붙은 블록)은 없다**(CE K-14) — 놓을 곳이 없으면 돌아간다(§5.3) |
| `drop_targets(source, registry, palette, limits)` 질의(끌기 시작 때 1회) · `can_place(block_id, slot)` | ProgramModel · BlockRegistry(domain) | 유효한 자리·거절 이유(CE §3.4). 모든 변경은 `ProgramModel.apply(EditOp) -> Result`(CE §3.2) |
| `program_changed` → 초안 저장 디바운스 | StageManager | 저장 시점은 ARCHITECTURE §6.5 |
| `run_requested` / `step_requested` / `stop_requested` / `reset_requested` / `restart_requested` | CodingEditorScreen → ExecutionController | §6.1. BlockEditor는 ExecutionController를 직접 부르지 않고 화면 루트가 중계(REQ-BLOCK-040) |
| `instant_requested(program: ProgramModel)`(▶ 해 보기 — 편집기가 CODING_ENGINE IX-1 프로그램을 만들어 넘김) / `record_toggled(enabled: bool)`(● 기록하기 §11.4) | CodingEditorScreen → `ExecutionController.instant_run(program)` | v0.4.4 Queen D-057 CR-10(D-055 즉시 실행 채택). 화면 루트 → BlockEditor 방향: `bind(program, registry, palette, limits)` · `set_locked(locked)` · `highlight(node_id)`(세대 대조는 화면 루트 — CE §9.1) · `show_run_counts(counts)`(= `ExecutionDebugger.get_block_run_counts()`) — 시그니처 정본 ARCHITECTURE §7.2 |

**어린이 관점 확인**: 드래그가 서툴러도 "누르면 들어가고, 날아가는 걸 보며 어디 들어갔는지 안다". 잘못 놓아도 블록이 사라지지 않고 제자리로 돌아온다. 실수로 지워도 ↶ 한 번이면 돌아온다.

---

## 6. 실행 시각화 (방식 B — 명령 실행·실패 원인·고쳐서 다시)

관련 REQ: REQ-EXEC-009·011·012·013·014·015·016·017·018·019·021·022, REQ-UI-015·017·019, REQ-PLAY-012·013·018, REQ-PROG-005·017·018·019·903, REQ-BLOCK-020 · D-026 · CODING_ENGINE(B1)과 맞출 것: "보이는 단계" 단위, FailureInfo 코드 목록, `FailureExplanation` 필드 · GAME_DESIGN(B3)과 맞출 것: 별·보상 값, 실패·힌트 문구

### 6.1 제어 바 상태 표 (ExecutionController.State → 버튼)

UI 상태는 `ExecutionController.get_state()` + "보드가 처음 상태인가"(`board_at_start`) + 프로그램 비었는가로 정한다. 상태 이름은 **ARCHITECTURE v0.3 §5.11 = CODING_ENGINE §6.1**의 10개(끝 상태를 `ENDING`·`SUCCEEDED`·`FAILED`로 나누고 `CLOSED`를 더한 확정본 — AMP-4 반영됨)를 그대로 쓴다. `WAITING_PRESENTATION`은 UI에서 RUNNING 또는 STEPPING과 같게 취급하고, `CLOSED`(스테이지를 나감)에서는 제어 바를 그리지 않는다.

| UI 상태 | 조건 | 실행 버튼 | 한 단계 | 멈춤 | 처음 자리로 | 힌트 | 편집 | 상태 칩 |
|---|---|---|---|---|---|---|---|---|
| **준비** | IDLE ∧ board_at_start | ▶ **실행**(`core.ui.run`) → `prepare()` 후 오류 없으면 `run()`. 프로그램이 비면 비활성 + 툴팁 "블록을 먼저 넣어 줘" | ▶\| → `prepare()` 후 `step()` | 비활성 | 비활성 | ✔ | ✔ | "준비 완료" |
| **실행 중** | RUNNING | 눌린 모양 + 비활성("실행 중…") | ✔ `step()` → 한 단계 모드로(CE 전이: RUNNING → STEPPING, 다음 보이는 단계에서 멈춤) | ✔ `stop()` | ✔ `reset()`(멈추고 바로 처음 자리로) | ✔(실행은 계속) | 🔒 | "▶ 실행 중 · n번째" |
| **한 단계 모드** | PAUSED (한 단계가 진행 중인 STEPPING 동안에는 한 단계 버튼만 눌린 모양·비활성, 나머지 같음) | ▶ **계속**(`core.ui.continue`) → `run()`(CE 전이: PAUSED·STEPPING → RUNNING, 멈춘 자리에서 이어서) | ✔ `step()` | ✔ | ✔ | ✔ | 🔒 | "▶\| 한 단계 · n번째" |
| **결과 연출** | ENDING | 비활성 | 비활성 | ■ → **연출 건너뛰기**(CE 전이 표) | ✔ | ✔ | 🔒 | "해냈어!" / "아깝다!" |
| **멈춤/끝(실패)** | STOPPED ∨ FAILED | ⟳ **다시 실행**(`core.ui.restart`) → `prepare()` 후 `restart()` = Reset 후 곧바로 Run(원문 §5.3 재시작, CE §6.3) | ✔ → `prepare()`(보드가 처음으로) 후 `step()` | 비활성 | ✔ | ✔(실패 n회 뒤 빛남) | ✔ | "■ 멈췄어" / "아깝다!" |
| **끝(성공)** | SUCCEEDED | (보상 화면이 덮음) 보상 화면에서 "다시 하기"를 고르면 `reset()` 후 **준비** | | | | | | "해냈어!" |
| **검증 실패** | Run/Step 직후 `prepare()`가 오류를 돌려줌 | 실행 버튼 흔들림(300 ms) 후 **준비**로 | | | | | ✔ | "아직 준비가 덜 됐어" |
| **둘러보기**(즉시 실행 채택 시) | EXPLORED(CE §11.3) | ▶ 실행 → `prepare()`가 보드를 처음 자리로 되돌린 뒤 실행(IX-R4) | ✔ | 비활성 | ✔ | ✔ | ✔ | "둘러보는 중" |

- IDLE에서 "처음 자리로"는 엔진상 허용(CE §6.1)이지만 화면에서는 **비활성**으로 둔다 — 눌러도 아무것도 바뀌지 않아 "고장 났나?" 하게 만들지 않기 위해.
- **연타 안전**: 버튼 입력은 상태가 바뀔 때까지 무시하지 않고 그대로 ExecutionController에 넘긴다 — 컨트롤러가 허용 안 된 전이를 무시·기록하고(REQ-EXEC-004), 세대 번호가 늦은 콜백을 버린다(ARCHITECTURE §6.4). UI는 상태 신호(`state_changed`)로만 버튼을 다시 그린다.
- **단축키**(REQ-UI-808, Could — 채택 시): 실행 F5 · 한 단계 F6 · 멈춤 F7 · 처음 자리로 F8 · 힌트 F1. 버튼 툴팁에 단축키를 함께 보인다. 마우스만으로 모든 기능이 된다(ARCHITECTURE §11.1).
- **재시작과 초기화가 따로 보이는가**(용어집 Reset/Restart): Reset은 언제나 "↺ 처음 자리로" 버튼, Restart는 멈춤/끝 상태에서 실행 버튼이 "⟳ 다시 실행"으로 바뀐 것 + 일시정지 메뉴의 「⟳ 다시 실행」(실행 중에도 — 메뉴를 닫고 `prepare()` → `restart()`, WF-10). 둘 다 블록은 지우지 않는다.
- **표기 하나로(QD-8)**: 문서 용어 재시작(Restart) ↔ 화면 "다시 실행"(ko)·"Run again"(en) ↔ 키 `core.ui.restart` ↔ `ExecutionController.restart()`. 화면 어디에서도 "다시 시작"·"다시 하기"를 Restart의 이름으로 쓰지 않는다 — 「↺ 다시 하기」는 보상 화면에서 **같은 스테이지를 처음 자리에서 다시 풀기**(`reset()` 후 준비, `core.ui.reward.retry`)라는 다른 동작이다(§6.12, WF-09).

### 6.2 현재 실행 중인 블록 강조 (REQ-EXEC-014)

> **Phase 표시(v0.4.5 — Queen D-065 Q9 + R-β B8, §6.2~§6.4 공통)**: 각 표시 끝의 **[P3]** = 이번(Phase 3)에 만든다 · **[P6로 옮김]** = Phase 6(UI 개선)에서 만든다. 옮긴 것은 요구를 줄인 것이 아니라 **일정**이다 — 원문 §5.3 「현재 실행 중인 블록 표시·실행 순서 표시」와 REQ-EXEC-014·015 수용 기준은 [P3] 표시로 채워지고, [P6로 옮김]은 설계의 다듬기라서 Phase 3 보고서 미구현 표에 그대로 적는다(숨기지 않는다). 지운 항목은 없다. 표시가 없는 줄은 D-065 범위 목록에 이름이 없는 것으로 v0.4.4 문장 그대로다. **v0.4.6(Queen D-066 Q-N1)**: 그중 셋의 Phase를 정했다 — 자동 실행 중·끝난 뒤 조건 블록을 누르면 조건 설명 **[P6로 옮김]** · 직접 스크롤하면 3초 쉼 **[P6로 옮김]** · 한 단계 첫 코치 말풍선 **[P4]**(`seen_tips` 저장과 함께). **v0.4.24(Queen D-170 — P8-E)**: [P6로 옮김] 여섯은 Phase 6에서 만들어지지 않았고 **Core 0.3.5에서 모두 만들었다** — 아래 표시를 **[Core 0.3.5]**로 바꿨다.

- 신호: `node_entered(node_id, generation)` — 현재 세대가 아니면 무시. 강조된 `node_id` == 인터프리터의 현재 `node_id`(REQ-EXEC-014 수용 기준, 통합 테스트).
- 표시(동시에 4가지 — 색 하나에 기대지 않음): ① 블록 테두리 4 px 흰색 + 바깥 2 px 잉크색 ② 블록 1.04배로 커짐(80 ms) ③ 레일 점이 노란 별 모양으로 바뀌며 맥박(움직임 줄이기면 정지) ④ 레일 왼쪽 바깥에 ▶ 표시. **[P3]** — ②의 커짐과 ③의 맥박은 P3에 빠졌고 **Core 0.3.5**에서 만들었다(D-174). ②는 머리의 그림만 커지고 배치 · 누르는 자리는 바뀌지 않는다(누르는 자리까지 커지면 이웃과 10.7 px가 되어 UX-R06에 어긋난다). 둘 다 도는 동안만, 움직임 줄이기면 없다. 종료 실패로 끝나면 이 강조를 끈다 — 눈에 띄는 블록은 실패한 블록 하나(6.8절, v0.4.26 — BUG-0116).
- 프로그램 영역은 강조 블록이 보이도록 자동 스크롤(블록이 보이는 영역 위아래 20% 밖으로 나가면 200 ms 스크롤). 아이가 실행 중 직접 스크롤하면 3초 동안 자동 스크롤을 쉰다 **[Core 0.3.5]**. "직접" = 휠·두 손가락·넘김 막대·◀ ▶·키보드 ↑↓(입력으로만 판단 — 자동 넘김이 낸 움직임은 세지 않는다). 미끄러지는 도중이면 그 자리에서 멈춘다. 실행·한 단계·계속을 누르면 바로 다시 따라간다. 새로 시작하는 모든 길(해 보기 · 다시 보여 주기 · 일시정지 메뉴의 다시 실행)도 같다. 까닭 말풍선은 **여는 그때만** 보이게 넘긴다(v0.4.26 — BUG-0122 · 0125). 한 단계에서는 지금 블록과 다음 블록이 한 칸에 들어가면 둘 다 보이게 넘긴다.
- 함수 안으로 들어가면 아래 "내 함수" 구역의 함수 블록이 강조되고 **[P3]**, 부른 `function_call` 블록에는 "⤵ 함수 실행 중" 꼬리표가 남는다(`StepInfo.callers`) **[Core 0.3.5]** — 함수 안의 함수면 부른 블록마다, 실행이 끝나면 사라진다. 그 블록에는 "함수 안이야" 꼬리표를 겹치지 않는다.
- 감지·조건처럼 명령 없는 단계도 강조는 한다(최소 표시 시간 = 1배속에서 250 ms — 너무 빨라 안 보이는 것을 막음. 0.5배속 500 ms, 2배속 125 ms) **[P3]**. 이 최소 시간은 **표시 전용**이다 — **VM을 기다리게 하지 않는다**(CODING_ENGINE 정본 그대로: 기다리게 바꾸면 표현 계약 LIM-T6에 넣어야 한다). 결과·명령열·시간 한도에 영향이 없다(D-005) — v0.4.5에서 "표현 계층의 대기" 문구를 고쳤다(Queen D-065).

### 6.3 실행 순서 표시 (REQ-EXEC-015, 원문 §2.3-B 「실행 순서를 시각적으로 확인」)

| 표시 | 어디 | 규칙 |
|---|---|---|
| **레일 순번** [P3] | 프로그램 영역 레일 점(지름 28) | 블록이 처음 실행될 때 점에 순번(1, 2, 3…) — `gameplay.show_step_numbers`(DATA_MODEL)가 끄면 숫자 대신 채운 점. 반복으로 같은 블록을 다시 실행하면 숫자를 **가장 최근 순번**으로 바꾸고 점 옆에 "×3"(몇 번 실행했나) 작은 배지 |
| **단위 진행** [P3] | 숫자 칩 | `move_forward(3)`처럼 단위 명령이 여럿인 블록은 실행 중 칩이 "2/3"으로 바뀐다(`Command.unit_index/unit_count`, CE §6.5) |
| **반복 횟수** [P3] | ㄷ자 꼬리 캡 | `repeat_times` "2/3", `repeat_until` "2번째", `repeat_forever` "∞ 5번째". **"∞" 표기(v0.4.6 — Queen D-066, P3-J N-J04·CR-J4)**: 동봉 글꼴에 ∞ 글자가 없으므로(UX-A11) ∞는 글자가 아니라 꼬리 캡의 ∞ **그림**(`forever` 꼬리 아이콘)이고 그 옆 글이 "5번째"(`core.editor.loop.nth`)다 — 번역 문장에 ∞를 넣지 않는다 |
| **고른 분기 · 왜?** | `if`/`if_else`/`repeat_until` 머리와 몸통 | 조건 소켓에 판정 결과 배지 ✔ 예 / ✘ 아니요 **[P3]** + 고르지 않은 몸통은 40% 흐리게 **[Core 0.3.5]**(고대비 = 흐리지 않고 바탕 빗금 + 점선 둘레. `repeat_until`은 한 번도 들어가지 않고 끝났을 때만. 다시 실행·처음 자리로·고치기 = 원래대로) — 고르지 않은 몸통이 겹치면 가장 바깥 하나만 흐리게 해 언제나 40 %다(v0.4.26 — BUG-0123). **조건 설명 말풍선**(CE §9.3 조건 설명 트리, 키 `core.debug.*`): "앞 칸에 벽이 있어서 '예'" — 한 단계 모드에서는 자동으로(= 한 단계 꼬리표의 조건 근거 문장, §6.4) **[P3]**, 자동 실행 중·끝난 뒤에는 조건 블록(또는 그 안 조건 알약)을 누르면, 키보드는 ↑↓로 고르면(프로그램 영역 안, 3D를 가리지 않음 — 한 단계 꼬리표와 같은 자리·같은 문장) **[Core 0.3.5]**. 다시 누르기·다른 블록·Esc = 닫기 (한 단계로 끝낸 뒤 남은 까닭도 — BUG-0124). 고친 뒤에는 보이지 않는다. 문장 = 그 판단이 나온 쪽의 근거(또는 = 예인 쪽·그리고 = 아니요인 쪽 — BUG-0108) |
| **감지 근거** [P3] | 3D 보드 | 감지 블록 단계에서 보코 앞(또는 발밑) 칸에 살짝 빛나는 네모 + 머리 위 작은 말풍선 "앞이 막혔나? → 응!"(아이콘 위주, `SenseResult.reason`을 아이콘으로: 벽 🧱·물 💧·빈 곳 ☁·문 🚪·없음 ✔ · 구름 발판이 다음 박자에 없음 = ☁⏳ — `sense_blocked`는 `tick + 1` 기준, §6.15). 실행 기록(TraceEntry `kind=sense`)과 같은 값 |
| **발자국 길** [P3] | 3D 보드 | 보코가 지나간 칸에 발자국 데칼 + 순번 숫자 = **지나간 길 순서 번호**(디버거 `get_path_cells()` 순서 — v0.4.5 Queen D-065 Q11 (a): v0.4.4의 "그 칸에 처음 들어간 명령의 `Command.seq`"는 디버거가 칸과 seq를 함께 주지 않아 구현 쪽으로 정본을 맞춤, P3-V N-V19). 같은 칸을 다시 지나면 그 칸 숫자는 **가장 최근 번호** 하나만(겹치지 않게). 점프는 포물선 점선. **보코가 서 있는 칸의 번호는 빈 귀퉁이로 비킨다**(앞쪽 귀퉁이 먼저 — v0.4.28). **모양(v0.4.22 — Queen D-142, 사용자 결정)**: 원판 없이 **숫자만** — 22 px 숫자(caption · 최소 글자 UX-R09 그대로) + 종이색 테두리 4 px, 불투명도 55 %(숫자 · 테두리 같이 — 사용자가 전후 사진을 보고 70 %보다 연하게 고름), **고대비에서는 100 %**(§8). 예전 흰 원판(지름 28) + 잉크 테두리는 칸을 가려 보드 그림을 해쳤다. **대비 예외(v0.4.23 — UX-R11, 사용자 결정 D-156 — 안 A "지금 모양 그대로")**: 발자국 번호는 지나간 길의 **보조 흔적 표시**라 보통 모드에서는 글자 대비 4.5:1(UX-R11)을 적용하지 않는다 — 사진으로 잰 숫자–칸 대비 ≈ 2.0 ~ 3.1:1(W1 ~ W4). 4 px 종이색 테두리는 글자 밖으로 1 ~ 1.5 px 남짓만 그려져 숫자가 칸 색 위에 놓인다. **고대비 모드는 100 %**(잰 대비 ≈ 12.6:1)로 그리며 이것이 접근 경로다. 코드 바뀜 없음(`overlay_marks.gd` 55 % · 고대비 100 % 그대로). 증거 사진은 P7-FP가 찍었다(커밋 안 함) |
| **명령 수** [P3] | 상태 칩 | "n번째"(= `commands_executed`, 원문 §8 명령 실행 횟수와 같은 수) |

표시 자료는 `ExecutionDebugger`(CE §9.6: `trace_appended`·`get_block_run_counts()`·`get_path_cells()`·`get_condition_explanation()`)와 SimulationEvent에서 만든다 — UI가 스스로 실행 순서를 계산하지 않는다. CE §9.5는 "이미 실행한 블록을 옅게"를 예로 들지만, 화면에서는 블록 글자 대비를 지키기 위해(UX-R11) **블록 자체는 흐리게 하지 않고** 레일 점을 채우고 번호를 찍는 것으로 "지나간 길"을 보인다(흐리게 하는 것은 고르지 않은 분기뿐). 순번·발자국은 다음 Run·Reset 때 지워지고, **실패·멈춤 뒤에는 남아 있어** 아이가 "어디까지 갔나"를 본다(REQ-EXEC-018).

### 6.4 한 단계 실행일 때의 표시 (REQ-EXEC-013)

- 한 번 누르면 **보이는 단계 1개**(블록 1개 진입 또는 명령 1개 표현 완료 — ARCHITECTURE §6.3, 단위는 CODING_ENGINE 확정)만 진행하고 멈춘다. **[P3]**
- 멈춰 있는 동안 **한 단계 정보**(CE §9.4 `get_step_info()`)를 나눠 보여 준다 **[P3]**: 상태 칩 2줄 = ① 진행("3번째 · 3번 중 2번째", 함수 안이면 "⭐ 함수 안") ② 방금 일어난 일("보석을 주웠어", "콩! 벽이야") · 조건 판단 = 방금 실행한 블록 옆 **한 단계 꼬리표 1개**(조건 설명 트리의 맨 아래 근거 문장 + 그 근거의 예/아니요 — 예 "앞 칸에 벽이 있어서 '예'", 반복이면 "n번 중 i번째", 함수 안 — P3-H N-H06·N-H13) · 변수 = 변수 띠(§5.6, 바뀐 값 반짝) · 보코 상태 = BoardOverlay 왼쪽 아래 작은 칩(💎 2 · 🔑 1 · ⛽ 3 — 그 스테이지에 있는 것만).
- **문장 키(v0.4.5 — Queen D-061, P3-V N-V13)**: 진행·조건 근거는 디버거가 주는 키 + 인수(`core.debug.*`). "방금 일어난 일"은 디버거가 키를 주지 않으므로 화면이 그 단계의 마지막 사건 종류로 **`core.ui.event.<SimulationEvent.type>`**(16종 — 움직임·돌기·목표 진행·자원보다 줍기·막힘 등을 먼저)을 고른다. 다음 박자 예고는 **`core.ui.rhythm.next_appear` / `core.ui.rhythm.next_vanish`**(StepInfo `next_tick_cloud` — §6.15). 예고는 **바뀔 때만** 나온다(Core 0.3.5 — BUG-0106): 생김 = 지금 없고 다음 박자에 있음 · 없음 = 있던 구름이 사라져 다음 박자에 하나도 없음. 그대로이거나 구름마다 다르면 방금 일어난 일을 보인다. 이 줄의 글은 Compact 상태 칩(글 너비 189 px, 22 px 글)에 다 들어가야 한다.
- **꼬리표 자리(v0.4.5 — Queen D-065 Q15 · R-β B3)**: 꼬리표는 블록 오른쪽 바깥에 두고, 오른쪽 자리가 없으면 **블록 아래 틈**으로 — 다른 블록의 머리·「🚩 시작」·"📜 내 코드" 제목을 **가리지 않는다**(겹침 0).
- 멈춰 있는 동안: 방금 실행한 블록 = 강조(§6.2) **[P3]** · **다음에 실행할 블록** = 점선 테두리 + "다음" 꼬리표(`core.ui.step.next`) — 다음 블록을 아직 모르면(조건 판단 전) 조건 블록 자체에 "다음: 확인하기"(`core.ui.step.next_check`) 표시 **[Core 0.3.5]**. 다음 = 컨트롤러의 `get_next_statement_id` — 멈춰 있을 때만, 프로그램 끝·한도에 걸림이면 표시하지 않는다.
- 상태 칩 "▶| 한 단계 · 3번째" **[P3]**. 제어 바 위에 처음 한 번만 코치 말풍선 "한 단계를 누를 때마다 보코가 한 걸음씩 움직여"(`seen_tips`, DM-UX-04) **[P4]**(v0.4.6 — Queen D-066 Q-N1: 저장 `seen_tips`가 P4).
- Step만 반복한 최종 상태 == Run 최종 상태(REQ-EXEC-013 수용 기준) — UI는 같은 신호만 그리므로 따로 할 일이 없다.

### 6.5 속도 조절

- 토글 3단: 🐢 느리게 0.5× → 🚶 보통 1× → 🐇 빠르게 2× → 다시 🐢. 설정 화면에는 0.5~3.0 슬라이더(`gameplay.execution_speed`, DATA_MODEL)가 있고, 토글은 그 값을 세 프리셋 중 가장 가까운 것으로 보여 준다.
- 바꾸면 **다음 표현부터** 즉시 반영(`ExecutionController.set_speed()`, ARCHITECTURE §6.6). 2배속 이상이면 걷기 대신 달리기 애니메이션(ARCHITECTURE §9.1 표 — 선택).
- 속도는 설정에 저장되어 다음 스테이지에도 유지(아이가 고른 속도 존중).
- 실행 시간 한도는 **1배속 환산**(CE LIM-T4) — 🐢 느리게 보는 아이가 시간 한도 때문에 손해 보지 않는다. 그래서 화면에 "느리게 하면 시간이 모자랄 수 있어" 같은 안내는 필요 없다.

### 6.6 실행 중 편집 잠금 표시 (CODING_ENGINE §3.5 · DT-8 `edit_locked`)

- 잠금 구간 = `ExecutionController.is_editing_locked()`가 참인 상태(RUNNING·STEPPING·WAITING_PRESENTATION·PAUSED·ENDING). 이때 프로그램 영역 위에 흰 30% 베일, 팔레트 60% 흐림, 머리줄 오른쪽에 작은 🔒 칩(누를 수 없음).
- 블록을 끌거나 칩·되돌리기를 누르면: 블록은 제자리(움직이지 않음) + 그 자리에서 말풍선 **"멈추고 고쳐 볼까?"**(`core.editor.drop.edit_locked`) + 말풍선 안 **[■ 멈추기]** 버튼(160×64, = `stop()`) — 제어 바까지 눈을 옮기지 않아도 된다. 제어 바의 멈춤 버튼도 1회 맥박.
- 카메라 버튼·힌트·미션 다시 보기·배움 노트는 잠금 중에도 된다(힌트 3단계 유령 블록은 겹쳐 그리기일 뿐 편집이 아님 — CE §6.9).
- 끝나면(SUCCEEDED·FAILED·STOPPED) 바로 편집 가능. 보드는 끝 자리(실패 표시 포함)를 그대로 보여 주어 "어디서 어긋났는지" 보면서 고친다. 실패 · 경고 표시가 붙은 블록을 고치거나 빼거나 **순서를 바꾸면** 그 블록의 표시만 사라지고, 되돌리면 다시 보인다. 반복의 몸통을 고치는 것은 그 반복을 고친 것이 아니다(CE §3.5, v0.4.26). 다음 Run/Step 때 보드는 저절로 처음 자리로(`prepare()`).

### 6.7 실행 전 검증 문제 표시 (REQ-EXEC-002·016, CODING_ENGINE §4.5·§10.5)

Run/Step을 누르면 `prepare()`가 `ValidationIssue` 목록을 돌려준다(순서 결정적 — CE §4.4). 오류가 있으면 실행하지 않고:

1. 실행 버튼 흔들림(3회 × 6 px, 300 ms) + 부드러운 "통"(`core.sfx.block_reject` — v0.4.11 Queen D-084 CR-R3: 같은 뜻 소리 키를 GAME_DESIGN §10.2 이름 하나로).
2. **말풍선은 한 번에 1개** — 목록의 첫 오류 블록(또는 빈 자리) 옆, 머리 **"아직 준비가 덜 됐어"**(`cheer_key`) + `core.validate.<code>` 한 문장. 자동 스크롤로 보이게. 빈 자리(`empty_slot` — ◇ 조건 칸 등)는 그 자리 자체가 깜빡인다.
3. 나머지 오류 블록은 **주황 점선 테두리만**(말풍선 없음). 첫 오류를 고치면 다음 오류에 말풍선이 옮겨 간다 — 고칠 것이 여러 개여도 한꺼번에 쏟아지지 않는다.
4. "오류·에러·잘못" 낱말을 쓰지 않는다(CE §4.5). 테두리 색은 CE 문서의 "빨간 테두리" 대신 `oops.orange`(UX-R22 — 빨강 금지).
5. 경고(`severity=warning`: `empty_loop_body`·`repeat_zero_times`·`empty_branch`·`empty_function_body`·`unreachable_after_forever`·`unused_variable`·`unused_function`)는 실행을 막지 않고 블록에 회색 "?" 배지만, 실행이 끝난 뒤 상태 칩의 "살펴볼 것"에 모인다(§6.9).
6. `empty_program`: Run·Step 비활성 + 팔레트가 한 번 반짝(실행해서 "목표 미달"이 나오는 허무한 경험을 막음 — CE §4.5).

문구 예(아이 말·반말로 다듬은 최종안 — CE §10.1이 문장 최종본을 UI_UX_SPEC에 맡김): `empty_slot` "여기 ◇ 칸에 질문 블록을 넣어 줘" · `loop_body_required` "반복 안에 블록을 넣어 줘" · `missing_param` "어떤 함수(변수)인지 골라 줘" · `recursive_call` "함수 안에서 자기 자신을 부르면 끝나지 않아" · `unknown_function` "이 함수는 아직 안 만들었어" · `max_blocks_exceeded` "블록이 너무 많아. 몇 개 빼 볼까?" · `repeat_zero_times`(경고) "0번 반복이면 안쪽 블록은 안 해". **모든 `core.validate.*`·`core.fail.*`·`core.warn.*` 코드에 문구와 표시 위치가 있어야 한다**(REQ-EXEC-016, CE §10.6 DBG-T06 + UX-A07).

### 6.8 종료 실패 — 실패 패널 (REQ-EXEC-016·017·905, REQ-PROG-017·018·904, D-026, D-032)

종료 실패(`RunReport.ended_by = failed`, `FailureInfo.terminal = true`)는 **세 곳에 동시에** 보인다 — "어디서(칸)·어느 블록에서·왜". 자료는 `ExecutionDebugger.explain(failure) -> FailureExplanation`(CE §10.2: `code`·`terminal`·`cheer_key`·`message_key/args`·`tip_key`·`node_id`·`mark_cells`·`board_marker`·`block_marker`·`suggest{try_step, hint_level}`)을 **그대로** 쓴다 — UI가 원인을 다시 계산하지 않는다.

1. **보드**: `mark_cells`에 주황 고리(지름 0.9칸, 천천히 맥박 — 움직임 줄이기면 정지) + `board_marker` 아이콘. 고리는 보코가 서 있는 곳에서 끊기고(보코 뒤로 지나가는 것처럼) 아이콘은 보코 옆에 선다(v0.4.28). 보코는 `fail` 애니메이션(GAME_DESIGN §3.4 — 구름 위로 통통 튀어 돌아오기, 울거나 다치는 모습 금지).
2. **블록**(v0.4.26 — BUG-0116, REQ-EXEC-017): `node_id` 블록에 굵은 주황 테두리(5 px + 잉크 선) + 머리 왼쪽 위 큰 톱니 "!" 배지(44 px), `block_marker` = 흔들기 3회 × 6 px / 빛 1.2 s에 두 번 / 테두리. 결과가 정해지는 그때 붙어 다음 Run · Reset까지 남는다. 보이는 칸 위아래 20 % 안으로 **한 번** 넘긴다 — 그 뒤로는 고치는 동안 아이가 보던 자리 그대로다(BUG-0134). 움직임 줄이기 = 테두리 깜빡 2회. 목표 미달 = 머리 아래 말풍선 "여기서 끝났어"(`core.editor.fail.ended`), 값 범위 = 그 값 "= 120"(`core.editor.fail.value`). 표시할 블록이 프로그램에 없으면(내부 오류 · 해 보기의 팔레트 블록) 없다.
3. **실패 패널**(`failure_panel`): BoardFrame 안 **위 또는 아래 가장자리에 붙는 카드** — `mark_cells`·보코가 있는 쪽의 **반대쪽 가장자리**에 붙여 실패 칸을 가리지 않는다. Regular: 너비 = BoardFrame − 32, 높이 ≤ 200 / Compact: 너비 = BoardFrame − 24, 높이 ≤ 176. **상한 = max(위 값, 머리말·단추 줄 + 원인 문장 첫 줄)**(v0.4.6 — Queen D-066 D2, P3-J N-J02: 아이가 원인 문장을 보는 것이 숫자보다 먼저다 — Compact는 머리말 44 + 단추 64 + 간격·여백 + 첫 줄 ≈ 198 > 176이라 176으로 자르면 몸통이 11 px만 남아 "보코가 구멍에 빠졌어"가 안 보였다. 첫 줄 뒤 나머지만 몸통 넘김).
   - **높이·넘침(v0.4.5 — Queen D-059 ② · D-065 R-β B5, P3-V N-V10)**: 높이 = min(필요한 높이, 위 상한, BoardFrame 안에서 줄 수 있는 높이 — 카메라 단추 줄 아래). 문장이 넘치면 **가운데 문장 몸통만 세로로 넘긴다**(스크롤 — 넘칠 때만 키보드 초점을 받고, 새 실패마다 맨 위로). 머리말(`cheer_key`)과 버튼 줄은 **늘 보인다**(`xx` 길이 스트레스·글자 크게·Compact에서도 예외 없음 — D-059 ②). 위 가장자리에 붙을 때는 카메라 단추 줄 아래(겹치지 않게), 위에 안 들어가면 아래. 패널이 아래쪽 칩 자리(박자·보코 상태)를 덮으면 그 칩을 잠깐 숨긴다. v0.4.4 구현은 상한 없이 230 px까지 커져 1280×720에서 보드 약 43 %를 가렸다(R-β B5).
   - **v0.4.28(그림 다듬기 — 위 두 항목보다 먼저)**: 패널은 **늘 아래 가장자리**에 붙고, 원인과 도움말 두 문장이 다 보일 때까지 커진다(판 높이의 62 %까지 — 넘칠 때만 넘김). 가리는 대신 **판이 비켜선다**: 목표 · 아이템 · 보코 · 실패 칸이 남은 자리에 들어오게 옮기고 필요하면 조금 줄인다(`board_room.gd`, 실행 중에는 움직이지 않음). **어디서 잘못됐는지(고리 전체와 그 아이콘 — 판 밖의 구멍이어도)는 언제나 다 보인다.** 구멍에 떨어진 보코는 자리가 될 때 함께 보인다. 단추 셋은 한 줄. 얼굴 = 보코(말하는 친구가 있으면 그 친구) 3D 초상.

```text
┌──────────────────────────────────────────────────────────────────────────────┐
│ ┌─────┐  아깝다!                                    (cheer_key, 32 px Jua)      │
│ │ 보코  │  보코가 구멍에 빠졌어.                         (message_key, 26 px)         │
│ │ 얼굴  │  💭 구멍 앞에서 멈추거나 돌아가 볼까?            (tip_key, 24 px — 정답 아님)    │
│ └─────┘          [💡 힌트 보기]  [▶| 한 단계씩 보기]  [✓ 고쳐 볼게]   ← 각 높이 64      │
└──────────────────────────────────────────────────────────────────────────────┘
```

- 버튼: 💡 = `suggest.hint_level > 0`일 때(다음 힌트 단계 열기), ▶| = `suggest.try_step`일 때(`prepare()` 후 `step()` — 한도·무한 반복·목표 미달처럼 따라가 보면 좋은 실패), ✓ = 패널을 작은 칩("아깝다! ▾", 다시 펼치기)으로 접기. 아이가 블록을 고치기 시작하면 패널은 저절로 칩으로 접힌다. 보드 고리·블록 "!"는 다음 Run/Reset까지 남는다.
- 머리말(`cheer_key`)은 "아깝다! / 거의 다 왔어! / 괜찮아!" 중 돌아가며(CE §10.1). 기준 해답은 어떤 경우에도 패널에 나오지 않는다(REQ-PROG-018).

| `code`(CE §10.3 · BRIEF D-032 종료 실패 목록) | 보드 표시(`board_marker`) · 보코 | 패널 문장 예(ko 반말 최종안 / en) — 키는 CE 그대로. message·💭 tip **각각** ≤ 30자·1문장(§1.3 실패 설명, UX-R13) |
|---|---|---|
| `fell_void` (+ 변형 `.conveyor`·`.vanish`) | ☁ 구름 고리 · 떨어졌다가 구름 타고 복귀 | "보코가 구멍에 빠졌어." 💭 "구멍 앞에서 멈추거나 돌아가 볼까?" / "Boko fell into a hole." · `.vanish`(서 있던 구름 발판이 사라짐, D-031·DATA_MODEL §6.3 TP-3): "구름이 사라져서 보코가 떨어졌어." 💭 "구름이 있을 때 건너가 볼까?" / "The cloud faded and Boko fell." |
| `fell_water` | 💧 물보라 · 튜브 타고 둥둥 | "첨벙! 물에 빠졌어." 💭 "다리를 펼 방법이 있을까?" / "Splash! Into the water." |
| `fell_water`·`fell_void` 변형 `.bridge_folded`(v0.4.14 — Queen D-098 CR-C3-6: **이번 실행에서 스위치가 접은 다리** 칸 — 시작 = 펼침 → 지금 접힘. 처음부터 접힌 다리는 위 기본 문장) | 위와 같음 | "다리가 접혀서 물에 빠졌어." / "다리가 접혀서 떨어졌어." 💭 "스위치를 눌러서 다리가 접혔을까?" / "The bridge folded and Boko fell in the water." |
| `out_of_fuel` | ⛽ 게이지 깜빡 · 분사구 "푸시식" | "연료가 다 떨어졌어." 💭 "연료 전지를 먼저 주워 볼까?" / "Out of fuel!" |
| `conveyor_loop` | ↻ 고리 칸들 · 빙글빙글 | "컨베이어가 보코를 계속 돌리고 있어." 💭 "스위치로 컨베이어를 꺼 볼까?" / "The belts keep spinning Boko around." |
| `goals_not_met` (`core.fail.goals_not_met.<goal_type>`) | 못 이룬 목표 대상 반짝 + 목표 칩 흔들림(패널이 뜬 0.6 s 뒤 — 패널 · 힌트 카드에 걸리는 칸은 그때는 칩만 알리고, 패널이 접힐 때 한 번 반짝인다. 움직임 줄이기 = 1.8 s 동안 멈춘 고리 + 칩 테두리. v0.4.26 — BUG-0132) · 보코 "갸웃"(머리 위 남은 목표 아이콘) · 마지막 블록 옆 "여기서 끝났어" | reach "깃발까지 {n}칸 남았어!" · collect "보석이 {left}개 남았어." · deliver "{item}, 아직 {npc}에게 안 줬어."(조사 병기 없이 — §9.1) · activate "아직 꺼진 장치가 {left}개 있어." · resource "연료가 {need} 필요해. 지금은 {have}." |
| `goals_not_met` 변형 `.entity_state.keep`(v0.4.14 — Queen D-098 CR-C4-8: 목표 상태 = 그 엔티티의 **시작 상태**("그대로 둬" — 쉬는 신호등)인데 못 이룸 = 바꿔 버림. 바꿔야 하는 목표는 위 기본 문장) | 위와 같음 | "그대로 둬야 할 것이 바뀌었어." 💭 "그대로 둘 것에는 손을 쓰지 말아 봐."(v0.4.16 RB-09 — 되짚어 묻는 꼴 대신 무엇을 하면 되는지) / "Something that had to stay the same was changed." 💭 "Don't use a hand on what must stay the same." |
| `step_limit` · `command_limit` · `time_limit` (`repeat_forever` 안이면 메시지 키만 `core.fail.forever_limit`) | ⏳ 보코 "어질어질" · **가장 안쪽 반복 블록** 반짝 | "너무 오래 걸려서 멈췄어." 💭 "반복이 언제 끝나는지 볼까?" / forever: "'계속 반복'이 멈추지 않았어." 💭 "목표에 닿게 길을 바꿔 볼까?" |
| `call_depth_limit` | 🌀 · 그 호출 블록 | "함수가 너무 깊이 이어져서 멈췄어." (재귀는 실행 전 `recursive_call`로 먼저 막힘) |
| `endless_loop` (CE K-9 — 같은 상태 되풀이를 바로 감지) | 🔁 되풀이 구간 발자국 강조 · 그 반복 블록 반짝 | "보코가 같은 일을 끝없이 되풀이해." 💭 "'될 때까지 반복'의 조건을 바꿔 볼까?"(블록 이름 — v0.4.5 Queen D-058 CR-A3) |
| `value_out_of_range` (+ `.input`) | 🔢 계산 블록 옆 값 말풍선 | "숫자가 너무 크거나 작아({value})." 💭 "{min}~{max} 사이로 해 볼까?" · input "칸 수는 1~9야. 지금은 {value}." |
| `internal_error` (정상 흐름에서는 없음) | 표시 없음 · 보드를 처음 자리로 | "앗, 잠깐 문제가 생겼어." 💭 "처음 자리에서 다시 해 볼까?" (상세는 로그만 — ARCHITECTURE §8) |

- **같은 실패 반복**(GAME_DESIGN §7.8 F6, 같은 `code`·같은 칸 연속): **2회** → 패널이 보코 생각 말풍선 한 줄 **"여기가 어려운 곳이구나! 한 단계씩 같이 볼까?"**(`core.ui.fail.repeat` — 보코가 주어, 반복을 짚지 않음, 2문장·각 ≤ 30자)로 짧아지고 💡 힌트 버튼(패널·제어 바 둘 다)이 크게 빛나며 1회 통통 + ▶| 한 단계씩 보기 버튼 강조 · **3회** → 💭 줄 아래에 힌트 1단계 문장 한 줄 미리 보기. 기준 횟수 = `gameplay.offer_hints_after_failures`(기본 2, CE §10.2 `suggest.hint_level`과 같은 기준). 힌트를 **자동으로 열지는 않는다**(원문 §8, REQ-PROG-018). 실패 횟수 숫자는 어디에도 보이지 않는다(F10).
- **차감 없음 표시**: 실패해도 코인·별·XP 숫자가 화면에서 바뀌지 않고, "남은 기회" 표시가 없다(D-026).
- 문체: 실패·경고·힌트·격려는 **친근한 반말 권유형**(BRIEF D-035, REQ-UI-904 — §1.4) — 키는 CE 그대로, 카탈로그 문장만. GAME_DESIGN F5·D-026 예시("아깝다! 다시 해 볼까?")와 같은 톤. 위 표의 문장이 CE 카탈로그 최종 문장의 기준이다(CE §10.1이 UI_UX_SPEC에 맡김).

### 6.9 비종료 경고 — 보드 위 짧은 표시 (`terminal = false`, D-032 · REQ-EXEC-905 — 경고 = 보드 위 짧은 말풍선, 실패 = 실패 패널)

경고는 실행을 멈추지 않으므로 **패널을 띄우지 않는다**. 실행 중에는 보드 위 작은 표시만, 끝난 뒤에 모아서 보여 준다(CE §10.1-6).

| `code` (`core.warn.<code>.<reason>`) | 실행 중 (보드 위, 배속에 맞춰 1.2 s · 한 단계 모드 = 다음 단계까지) | 블록 | 끝난 뒤 |
|---|---|---|---|
| `blocked` (`wall`·`obstacle`·`npc`·`door_closed`·`height`) | 보코 "콩" 튕김 + 앞 칸 노란 테두리 + 머리 위 작은 말풍선(280×72) "콩! 벽이야" / 높이면 "높이가 달라. 점프해 볼까?" | 작은 노란 세모 "!" 배지(36 px — 부딪히는 그때부터 다음 Run · Reset까지. 같은 블록이 실패하면 실패 배지만. v0.4.26 — BUG-0118) | 상태 칩 옆 "⚠ n" |
| `too_high` | 점프 자세로 들썩 + "너무 높아(낮아)!" | 〃 | 〃 |
| `interacted_nothing` (`.<reason>`) | 손 흔들고 갸웃 + "?" 구름 "여긴 손 쓸 게 없네" / "이미 켜져 있어" | 〃 | 〃 |
| `door_locked` (`.needs_key` / `.needs_switch`) | 🔒 흔들림 + "열쇠가 필요해!" / "이 문은 스위치로 열려" | 〃 | 〃 |

- **칸 테두리**(v0.4.26 — BUG-0133): 칸을 가리키는 모든 경고에서 그 타일을 두른 노란 네모(잉크 바깥 선). 1.2 s ÷ 배속, 한 단계 모드 = 다음 단계까지(「멈춤」이면 1.2 s ÷ 배속이 이미 지난 것은 바로, 아니면 그 시간까지만 — 말풍선 · NPC의 말도 같다. BUG-0135). "⚠ n" 칩으로 다시 볼 때도. 움직임 줄이기 = 처음부터 멈춘 모습.
- **"살펴볼 것" 칩**: 실행이 끝나면(성공·실패·멈춤 모두) 경고가 있었을 때 제어 바 상태 칩 자리에 **"⚠ 2"(⚠ + 개수)** 칩이 생긴다 — 전체 문장 "살펴볼 것 2"(`core.ui.status.warnings` — "살펴볼 것 {n}")는 **툴팁**(좁은 Compact·en에서 상태 칩이 남게 — v0.4.5 Queen D-061, P3-V N-V03). 누르면 실패 패널을 칩으로 접고, 묶인 경고를 **보드 위 말풍선으로 하나씩 다시** 보여 주며 그 블록(보이게 넘기고 노란 테두리 두 번)과 그 칸(노란 테두리)을 함께 가리킨다(v0.4.4의 "작은 목록 말풍선" 대신 — 간단화, 사람 확인 대기 후보). 같은 경고는 묶어서 "벽에 2번 부딪혔어"(CE §10.4). IDLE(처음 자리로·다음 실행의 `prepare`)이 되면 칩은 사라진다(R-α A2).
- 경고 말풍선은 보드 위 보코 머리 위에만(BoardFrame 안). 실패 패널과 모양이 다르다(작고, 버튼 없고, 저절로 사라짐) — 아이가 "멈췄다(실패)"와 "부딪혔지만 계속 간다(경고)"를 구분한다.

### 6.10 힌트 (REQ-PROG-019·903, Hint Level 1~3)

- 💡 힌트 → BoardFrame **왼쪽 위**에 힌트 카드(`hint_card`, R 520×최대 240 / C 504×최대 200(v0.4.28 — 전에는 400) — 코딩 영역을 가리지 않음. 카드가 열려 있는 동안 판이 비켜서 목표와 보코를 가리지 않는다. 「더 큰 힌트」는 문장 오른쪽): 안내 캐릭터 얼굴 + 문장(≤ 50자, `hint.<n>`) + 단계 점 ●●○ + [더 큰 힌트 ▶](다음 단계, 앞 단계를 본 뒤에만 — REQ-PROG-903) + [닫기].
- 단계별 보조 표시(DATA_MODEL §7.8): `highlight_cells` → 보드 칸에 별빛 고리 · `highlight_blocks` → 팔레트 타일이 빛남 · `reveal_solution_prefix`(3단계만) → 프로그램 영역 맨 앞에 **흐린 유령 블록** n개(40% 투명, 점선) — 유령 블록을 누르면 그 자리에 실제 블록이 놓인다(탭 추가와 같은 연산). v0.4.13: 유령의 자리("따라 넣기" 띠)·누름(차례인 하나 → 삽입 커서 자리)·세는 단위는 아래 "2·3단계 보조 표시 계약"이 정본. 유령은 정답 전체가 아니라 앞부분만이다(원문 §8).
- 힌트 단계는 기록만 한다(`hints_used_max_level`) — 별·보상에 영향 없음(DATA_MODEL §7.7, U-DM-08 기본안) → 화면에 "힌트를 쓰면 별이 줄어요" 같은 문구를 쓰지 않는다.
- 보호자가 옆에 있을 때: 힌트 카드 문장은 보호자가 읽어 주기 좋은 길이(≤ 50자) — 페르소나 C "정답 대신 힌트 함께 보기".
- **2·3단계 보조 표시 계약**(v0.4.13 — Phase 5 착수 계약, Queen D-095 Q-P5-4: W1 12 스테이지가 이미 `highlight_blocks`·`reveal_solution_prefix`를 갖고 있는데 그려지지 않던 결함 성격 — Core 0.2.0에서 그린다. 구현 P5-E2, 이름 = ARCHITECTURE 7.2절 P5 블록):
  - **표시 = 지금 연 단계의 필드만**(다음 단계를 열면 앞 단계 표시는 지운다 — 데이터가 단계마다 필요한 표시를 적는다, 1단계 칸 고리의 지금 동작과 같음). 표시 수명 = 힌트 카드가 열려 있는 동안(닫으면 지우고, 💡로 다시 열면 그 단계를 다시 보인다). 별·보상·`hints_used_max_level` 규칙은 위 그대로.
  - **2단계 팔레트 빛남**(`highlight_blocks` ⊆ 팔레트): 그 팔레트 타일에 accent 테두리(3 px) + 1회 통통(움직임 줄이기 = 테두리만). 첫 빛나는 타일이 팔레트 스크롤 밖이면 보이게 스크롤한다. 키보드 초점은 옮기지 않는다. 블록 수 한도로 흐려진 타일도 빛은 보인다(한도 이유 말풍선 그대로). 색만으로 알리지 않는다(테두리 두께·통통 — REQ-UI-801).
  - **3단계 유령 블록**(`reveal_solution_prefix` = n, 3단계만): 첫 번째 기준 해답 `main`의 **앞 n개 블록**(전위 순서 — 블록 수 집계 DATA_MODEL §5.6 단위: 감싸는 블록 1개 + 그 안쪽은 다음 차례, 숫자 칩 `value_number`는 세지 않는다 · 함수 정의 본문은 보이지 않는다)을 프로그램 영역 위쪽 **"따라 넣기" 띠**에 40% 투명·점선 테두리로 보인다(아이 블록과 섞지 않는다 · 해답의 파라미터 값 그대로 · 안쪽 블록은 한 단계 들여쓰기). 띠는 프로그램 영역을 넓히지 않는다 — Compact의 유령은 빈 칸("?")을 짧게 그리고, 그래도 길면 블록을 조금 줄여 그린다(v0.4.28). 정답 전체가 아니다 — n ≤ ⌊par.blocks/2⌋(DATA_MODEL §7.8 검증), 나머지는 아이가 만든다.
  - **유령 누름 = 탭 추가와 같은 편집 연산**: 누를 수 있는 것은 **차례인 유령 하나**(맨 앞부터 — 나머지는 흐리게 잠김). 누르면 그 블록 하나(해답의 파라미터 값, 몸통·◇ 칸은 비움)를 **삽입 커서 자리**에 팔레트 탭 추가(§5.2 (b))와 같은 Insert 연산 1회로 넣는다 — ↶ 한 번에 되돌려지고, 블록 수 한도·`block_limits`·잠금 규칙도 탭 추가와 똑같이(거절이면 같은 이유 말풍선, 유령은 그대로). 넣은 유령은 ✓로 흐리게 남고 다음 유령이 차례가 된다. 커서는 탭 추가 규칙대로 움직인다(감싸는 블록을 넣으면 첫 몸통 안 — 그래서 다음 유령이 안쪽이면 그대로 들어간다). 키보드: 띠 = Tab 정지점 하나, Enter·Space = 차례인 유령 넣기.
- **실패 횟수 = 시도 기록**(v0.4.13): 그 스테이지 저장 기록의 시도 수(`progress.stages[<stage_id>].attempts`)를 **첫 성공 전까지** 센 값(DATA_MODEL §7.8 SolveTogether — Stop·즉시 실행은 시도가 아니다). 화면에 숫자로 보이지 않는다(F10). §6.8 "같은 실패 반복"(같은 코드·같은 칸 연속 — 세션 안)과 다른 수다.
- **함께 풀기**(v0.4.13 — 사용자 OD-26 "3번 실패하면 노바와 함께 풀기" · Queen D-095 Q-P5-4: 스테이지의 선택 필드 `solve_together`(DATA_MODEL §7.8)가 켜고 NPC를 정한다 — 출시 세트는 별항구 마지막 도전만. 구현 P5-E2):
  - 실패 횟수가 **3 이상**이 되는 종료 실패 직후, 실패 패널(§6.8) 위쪽 줄에 그 NPC의 권유: NPC 이름(world.json `name_key`) + 몸 색 원(`appearance.body_color`) + 한 줄 `core.ui.banner.together_offer`(예 "같이 풀어 볼까? 힌트를 하나씩 줄게.") + 단추 「🤝 같이 풀기」(`core.ui.together.accept`)·「혼자 할래」(`core.ui.together.decline`). 3 = Core 상수(데이터 필드 아님). 권유는 한 세션(스테이지 열기 ~ 닫기)에 한 번 — 거절해도 💡 버튼 옆 작은 🤝 칩으로 언제든 다시. §6.8 같은 실패 반복 줄과 겹치면 한 패널 안 한 줄로 합친다(카드를 겹쳐 띄우지 않는다).
  - 「🤝 같이 풀기」 = 아이가 고른 것이므로 **아직 안 본 가장 낮은 힌트 단계를 바로 연다**(1단계부터 차례로). 힌트 카드 머리의 안내 캐릭터 얼굴 대신 그 NPC 이름·몸 색, 문장은 그 단계 `hint.<n>` 그대로(새 문장 없음), 2·3단계 보조 표시 그대로. 그 세션의 다음 종료 실패부터 실패 패널의 💡 버튼이 "🤝 다음 힌트"(`core.ui.together.next_hint` — 같은 동작: 다음 단계 열기)로 바뀐다. **힌트를 자동으로 열지 않는다**(원문 §8 — 누르는 것은 아이).
  - 마지막 단계까지 봤으면 NPC 한 줄 `core.ui.banner.together_last`(예 "힌트를 다 봤네! 이제 한 단계씩 같이 볼까?" — v0.4.16 RB-09: 끊는 느낌 대신 다 본 것을 알아줌) + ▶| 한 단계씩 보기 강조. **정답 전체·기준 해답은 보여 주지 않는다**(REQ-PROG-018 — 3단계 유령 상한 그대로). 별·보상 영향 없음(힌트 기록만).
  - 키 이름은 제안(문장·범주 확정 = 구현 작업자 — `text_limits.json`). 실패 횟수·"몇 번 틀렸어" 같은 말은 쓰지 않는다(D-026).

### 6.11 성공 연출 → 보상 화면

1. 마지막 목표가 채워지는 순간 목표 칩이 하나씩 ✔로 뒤집힘(150 ms 간격) + "딩".
2. 보코 성공 애니메이션(`success`) + BoardFrame 안 "해냈어!"(`core.ui.success.header`) 배너가 튀어 오름(300 ms) + 색종이(BoardOverlay의 2D 입자 — 3D 비용 없음). 움직임 줄이기면 배너만 페이드 + 정지 반짝이.
3. 1.2 s 뒤(또는 성공 말풍선 · 배너 · 보드를 누르면 바로 — 결과 연출 중에도) 보상 화면 모달(§6.12). **성공 하나 = 보상 화면 하나**(v0.4.26 — BUG-0128 · 0129): 기다리는 동안 실행 · 한 단계 · 해 보기 = 보상부터, 처음 자리로 = 보드를 처음으로 + 보상. 겹창(일시정지 · 미션 패널)이 덮고 있으면 닫힌 뒤에 뜬다. 스스로 나가면(섬으로 · 메인 메뉴) 보상 화면 없이 나가고, 별 · 코인은 저장돼 있다. 스테이지에 `success_key`가 있으면 배너 대신 **말풍선**(v0.4.25 — Core 0.3.5, P8-J): 얼굴(Regular 88 · Compact 64) + 이름 + 말(제목 글꼴 Regular 32 · Compact 28) + ★(Regular만), 성공 배너와 같은 초록 테두리. 말하는 이 = 그 스테이지 미션의 NPC, 말 속에 그 NPC 이름이 나오면 보코. 자리 = 보드 아래 가장자리(그동안 아래 칩은 숨김), 보코를 가리면 위 — 업적 토스트 자리 아래(y 140). 줄은 낱말 사이에서만 바꾼다. 말이 없으면 "해냈어!" 배너. 보상 화면이 열리면 말풍선과 배너를 거둔다(카드 뒤에 반쯤 덮인 말이 남지 않게 — Core 0.5.0). 🎬 다시 보여 주기의 끝은 배너만.

### 6.12 보상 화면 — 별점·보상 (REQ-UI-007, REQ-PROG-005~007·011~015, REQ-PLAY-013·018)

수치는 GAME_DESIGN이 정하고 이 화면은 **받은 값을 그대로 보여 준다**. 입력: `StageResult`(DATA_MODEL §10.9), `RewardGrant`(§11.1), 별 기준(StageDefinition `par`·`stars` — 화면용 문장을 만들려고 기준값이 필요), 이전 최고 기록(`progress.stages[id].best_stars`).

```text
┌──────────────────────── 보상 (모달 1200×760, 배경 50% 어둡게) ────────────────────────┐
│                   🎉  해냈어!  · 3 다리를 건너자                                        │
│        ★            ★            ☆           ← 별이 하나씩 0.4 s 간격으로 채워짐        │
│     목표 달성!   블록 9개 이하   블록 7개 이하  ← 별 아래 기준 문장(아이가 "왜 ★2인지" 안다) │
│     블록 9 / 기준 7 · 걸음 14 / 기준 11          (최고 기록 ★★★이면 "최고 기록 ★★★ 그대로!")│
│   ┌────────────┐ ┌────────────┐ ┌────────────────────┐                                 │
│   │ 🪙 +15     │ │ ✨ XP +25   │ │ 🔓 새로 열림: 4 섬의 끝│   ← RewardGrant 값만큼 카운트업  │
│   └────────────┘ └────────────┘ └────────────────────┘                                 │
│   (레벨 업이면) ⬆ 레벨 3! 배너     (꾸미기 · 업적을 얻었으면 아이콘 카드)                    │
│   포기하지 않았구나! 🌱 끈기 보너스 ✨+5            ← 과정 격려(GAME_DESIGN §7.2), 있을 때만        │
│   블록을 2개 줄이면 ★★★! 도전해 볼래?            ← ★3 미만일 때만, 작게                     │
│  [↺ 다시 하기]          [🏝 섬으로]          [ 다음 단계 ▶ ] ← 주 행동(가장 큼, 오른쪽)      │
└───────────────────────────────────────────────────────────────────────────────────────┘
```

- 별: 이번 실행의 `stars`만큼 채움. 기준 문장은 StarRater 규칙(DATA_MODEL §7.7)을 화면 문장으로 바꾼 것(★ `core.ui.banner.reward_star1` "목표 달성!", ★★·★★★ `core.ui.banner.reward_star_blocks` "블록 {n}개까지", `par.commands`가 있으면 ★★★ = `core.ui.banner.reward_star_both` "블록 {n}개·걸음 {m}번까지" — v0.4.12(D-088 CR-FP7 · RB-11): 아이 말은 "이하" 대신 "까지", §9.4). **v0.4.11(Queen D-084 CR-R2 — 지금 코드 그대로 정본화)**: ★★의 n = StarRater `rate`로 par부터 위로 잰 "★★를 받는 가장 큰 블록 수", ★★★ = par(데이터) — 화면 정적 보조 `RewardScreen.star_criteria`·`two_star_blocks`가 `rate`만 부른다(UI가 공식을 다시 구현하지 않음 — 따로 둔 application 읽기 모델은 없다, ARCHITECTURE §6.5 보조 표).
- **키 이름(v0.4.11 — Queen D-084 CR-R1, P4-R N-R02: 코드 이름으로 정본을 맞춤)**: 보상·미션 화면 문장 키는 `tools/development/text_limits.json`에 이미 있는 범주에 드는 이름이다 — 버튼·카드 제목 = `core.ui.reward.*`(`title`·`next`·`to_island`·`retry`·`new_world`·`coins`·`xp`·`level`·`item`·`badge`·`unlocked`·`persist`)·`core.ui.mission.*`(버튼 범주 6/14, 제목 `core.ui.reward.title` = 제목 범주 10/24) / 별 기준·블록·걸음 비교·격려·도전 제안·최고 기록·새 섬 한 줄 = `core.ui.banner.reward_*`(`star1`·`star_blocks`·`star_both`·`blocks`·`steps`·`praise_retry`·`praise_step`·`praise_hint`·`try_blocks`·`try_steps`·`best_kept`·`new_world`) / 미션 패널 한 줄 = `core.ui.banner.mission_*`(한 줄 안내 범주 30/64·문장 규칙). 이 절과 WF-07·WF-09의 옛 이름(`core.ui.reward.star1/2/3`·`stats`·`praise.*`·`try_par`·`best_kept`·`core.ui.later`)은 이 이름을 뜻한다.
- **블록·걸음과 기준을 나란히**(GAME_DESIGN §7.2): "블록 9 / 기준 7 · 걸음 14 / 기준 11" — 걸음 = `commands_executed`, 기준 = `par.blocks`·`par.commands`. 아이가 무엇을 줄이면 되는지 안다. 기준 이하인 숫자는 초록 ✓.
- **과정 격려 한 줄**(GAME_DESIGN §7.2 ③): `attempt_index > 1` → "포기하지 않았구나!", `step_mode_used` → "한 단계씩 따라가서 찾아냈구나", `hints_used_max_level > 0` → "힌트로 실마리를 찾았구나" 중 하나(`core.ui.banner.reward_praise_retry`·`_step`·`_hint` — v0.4.11 CR-R1). 끈기 보너스 XP(GAME_DESIGN U-DM-08 결정)는 XP 카드 안에 "🌱 끈기 보너스 +5"로 따로 표시 — 값은 `RewardGrant.xp_breakdown.persistence`(DATA_MODEL v0.3 §11.1, DM-UX-10 반영됨)를 그대로 보여 준다. 실패 횟수 숫자는 쓰지 않는다(F10).
- 코인·XP는 `RewardGrant.coins/xp`를 0에서 카운트업(600 ms, 움직임 줄이기면 즉시). **재도전에서 새 별이 없으면** `replay` 보상만 보여 주고 "이미 받은 보상"을 다시 세지 않는다.
- `RewardGrant.unlocked`의 각 항목은 카드(🔓 + 이름 + 작은 아이콘). 새 월드가 열렸으면 주 행동이 [새 섬 보러 가기 🗺].
- 업적·꾸미기 새로 얻음: 카드 + 토스트 큐로 하나씩(WF-14 업적 토스트와 중복 표시하지 않음 — 보상 화면에서 보였으면 토스트 생략).
- 버튼 3개(각 높이 88): 「다음으로 ▶」(주 행동, 280 폭 — v0.4.12 Queen D-088 Q-FP1: ko 「다음 단계」는 "단계"가 「한 단계」(Step)와 섞이고, 「다음 스테이지」는 7자라 버튼 ko 상한 6(§1.3)을 넘어 UX-A07이 실패한다 — 기준을 약하게 하지 않고 「다음으로」(4자, 「🏝 섬으로」와 같은 꼴), 키 `core.ui.reward.next`) · 「🏝 섬으로」 · 「↺ 다시 하기」. 미션의 마지막 스테이지면 「다음으로」 대신 「🏝 섬으로」가 주 행동(NPC 완료 대사로 이어짐). 이 절과 WF-09 그림의 「다음 단계」는 「다음으로」를 뜻한다.
- **입력(v0.4.12 — D-088 CR-FP5, P4-FP · v0.4.26 — BUG-0127)**: 열린 지 0.5 s 안의 Enter · Space · Esc · 마우스 누름은 **단추 위여도** 먹고 아무것도 하지 않는다(실행 단추를 누르던 Enter가 그대로 주 행동이 되지 않게 — RB-10 · 성공 말풍선을 두 번 누르는 손). 그 뒤 연출 중이면 어디를 눌러도 **연출 끝내기**(카드 밖 바탕도 — N-FP03). 연출이 끝난 뒤에는 단추와 초점 단추가 바로 듣되, 먹힌 누름과 같은 자리(48 px)를 0.5 s 안에 이어 누른 것은 먹는다(마구 누르는 손) — 연출이 끝난 뒤 1.5 s까지만, 서두르는 아이의 단추가 죽지 않게(BUG-0136). 원칙: 성공 하나 = 보상 화면 하나.
- 별·보상이 없는 실패에는 이 화면이 뜨지 않는다(§6.8로 처리).
- **월드를 처음 완료한 결과**(v0.4.13 — `RewardGrant.world_completed`가 있고 그 월드가 `completion.cutscene`·`completion.finale`을 선언): 한 줄 "🎬 섬에 이야기가 기다려!"를 더하고, 「다음으로」·「섬으로」가 다음 스테이지 대신 **월드 완료 흐름**(§2.4)으로 간다. 「다시 하기」는 흐름을 미룬다(같은 세션에서 다음에 떠날 때). 단추 수·크기·주 행동 규칙은 그대로.
- **"🎬 다시 보여 주기"(Could — GAME_DESIGN P5 "내가 만든 거 봐!" · v0.4.18 P6 구현, Queen D-114 Q-ED-1 · D-115 Q-CS-2 — P6-ED N-ED-09·14 · P6-CS N-CS-07)**: 보상 화면 몸통 맨 아래 왼쪽 작은 버튼(200×72, 주 행동 밖). 아래 퍼즐 화면에 다시 보여 주기 진입점이 있을 때만 보인다(목적지 없음 = 숨김). **차례**: 모달이 열린 채 퍼즐 화면에 다시 보여 주기를 먼저 부탁한다 → 받아들이면 모달을 닫고 결과 흐름을 끝낸다(GameManager `dismiss_result` — 「다시 하기」와 같은 흐름 길) / 거절이면 모달은 그대로 두고 단추만 흐린다(아이가 갈 곳을 잃지 않게). 다시 보여 주기 = **처음 자리로 되돌린 뒤** 같은 프로그램을 실행한다(ExecutionController `replay` — ARCHITECTURE §5.11, U-UX-16 해소): **평가·보상·통계 없음**(실행 수·시도도 세지 않는다). 목표를 다 이루면 보상 화면 없이 "해냈어!" 배너만 — **꽃가루 없음**(Q-ED-1). 실패로 끝나면 보통 실패 연출.
- **몸통 넘김(v0.4.21 — Queen D-123, P6-FL R-FL-1 · BUG-0092 · Core 0.3.2)**: 몸통(단추 줄 위 전부)이 화면보다 길면(큰 글자 · 긴 번역 · 작은 창) 몸통만 세로로 넘기고 **단추 줄은 늘 화면 안에 보인다**(§6.8 실패 패널과 같은 꼴). 몸통 한도는 열 때뿐 아니라 창 크기 · UI 배율 · 언어 · 글자 크기로 화면이나 몸통 길이가 바뀔 때마다 다시 잰다. 넘김 끝이 누를 것이 든 줄(🎬 다시 보여 주기 등)을 가로지르면 그 줄 위에서 끊는다 — 단추가 몇 px만 보이는 채로 두지 않는다(UX-A01 누를 곳 64 px). Compact/Regular 크기 꼴(모달 폭 · 별 크기)은 열 때 정한 그대로(다시 만들면 연출 · 초점이 처음으로 — P6-FL Q-FL-4).

### 6.13 실행 중 게임 상태 변경 (원문 §5.3 마지막 줄, REQ-EXEC-022 — ARCHITECTURE §6.6과 같은 표의 UI 쪽)

| 상황 | 화면 |
|---|---|
| 일시정지 메뉴 열기(Esc/≡) | 즉시 멈춤(트리 일시정지) → 메뉴 닫으면 그 자리에서 계속 |
| 일시정지 메뉴 「⟳ 다시 실행」 / 「↺ 처음 자리로」 | 메뉴를 닫고 `prepare()` 후 `restart()`(처음부터 곧바로 실행) / `reset()`(처음 자리, 실행 안 함) — CODING_ENGINE §6.9의 메뉴 행과 같은 호출, WF-10. 보상이 기다리는 동안이면 메뉴를 닫고 보드를 처음 자리로 둔 뒤 보상을 연다(v0.4.26) |
| 창 포커스 잃음(`auto_pause_on_focus_loss`) | 돌아오면 BoardFrame 가운데 "잠깐 멈췄어 · ▶ 계속" 큰 버튼(제어 바 실행 버튼과 같은 동작) |
| 배움 노트·미션 다시 보기 열기 | 실행 일시정지 → 닫으면 "▶ 계속" 상태(자동 재개하지 않음 — 아이가 놓친 동작이 없게) |
| 언어 바꾸기 | 열린 화면 글이 바로 바뀜(§9). 실행은 영향 없음 |
| 스테이지 나가기·월드맵·메인 메뉴 | 확인 없이 나감(초안이 저장되므로 잃는 것 없음) → 전환 오버레이 |
| 저장 실패(디바운스 저장) | 토스트(보호자용 문구) — 실행은 계속 |

### 6.14 상호작용 피드백 목록 (UX-R16 · REQ-UI-015 「블록 놓기·연결 실패·버튼 누름·실행 상태·성공/실패마다 시각 반응」)

| 상호작용 | 시각 반응 | 소리 키(AudioManager, `core.sfx.*`) | 보드 사건(`SimulationEvent.type` — `AudioManager.sfx_for_event`, v0.4.17) |
|---|---|---|---|
| 버튼 마우스 올림 / 누름 | 그림만 1.03배(누를 곳 그대로 · 잘릴 자리와 못 누르는 단추는 밝기만 · 움직임 줄이기 = 밝기만) + 밝게 / 옆면 두께 6→2 px로 눌림(80 ms) | — / `core.sfx.ui_tap`(v0.4.17 — 옛 이름 `ui_press`를 코드·GAME_DESIGN §10.2 이름으로 하나로) | — |
| 블록 집기 | 블록이 들려 그림자 커짐, 커서 손 모양 **[Core 0.3.5 — BUG-0131]** | `core.sfx.block_pick` | — |
| 놓을 자리 미리 보기 | 겹쳐 그린 점선 윤곽(틈 벌어짐은 v1.1 — D-170) | — | — |
| 블록 끼움 | 80 ms 끼워짐 + 레일 점 반짝(끌기 · 눌러 넣기 · 복사 모두. 움직임 줄이기 = 멈춘 고리 한 번. 알약은 레일 점이 없다) **[Core 0.3.5 — BUG-0131]** | `core.sfx.block_snap` | — |
| 놓을 수 없음 | 주황 윤곽 + 모양 안내 + 제자리 귀환 | `core.sfx.block_reject`(v0.4.11 — Queen D-084 CR-R3: GAME_DESIGN §10.2 이름, 옛 `soft_bonk`) | — |
| 블록 빼기 | 뿅 작아짐 | `core.sfx.block_delete`(v0.4.11 — CR-R3, 옛 `poof`) | — |
| 되돌리기 | 바뀐 블록 반짝 | `core.sfx.rewind` | — |
| 한도 도달 | 블록 수 칩 흔들림 + 🔒 | `core.sfx.block_reject`(v0.4.11 — CR-R3) | — |
| 실행 시작 | 실행 버튼 눌림 유지 + 레일 점 1 강조 | `core.sfx.run_start` | —(실행 시작 신호 — 사건 아님) |
| 한 단계 | 다음 꼬리표 이동 | `core.sfx.step`(v0.4.17 — 옛 `step_tick`) | — |
| 멈춤 / 처음 자리로 | 상태 칩 변경 / 보코가 시작 칸으로 순간 이동 + 작은 연기(보드 위 2D · 0.55 s · 보코가 옮겨졌을 때) | `core.sfx.stop` / `core.sfx.reset`(v0.4.17 — 옛 `reset_whoosh`) | — |
| 보코 한 칸 걷기 | 걷기 동작 | `core.sfx.foot_<style>`(그 월드 `theme.tile_style` → 키 — GAME_DESIGN §10.2) | `actor_moved` |
| 회전 / 점프 | 돌기 / 뛰기 동작 | `core.sfx.turn` / `core.sfx.jump` | `actor_turned` / `actor_jumped` |
| 경고(부딪힘 등) | §6.9 보코 "콩" + 짧은 말풍선 + 블록 노란 "!" | `core.sfx.bump`(v0.4.17 — 옛 `bonk`) | `actor_blocked` |
| 떨어짐 | 실패 동작(§6.8) | `core.sfx.fall`(`hazard: fall`) / `core.sfx.splash`(`hazard: water`) | `actor_fell` |
| 컨베이어에 실려 감 | 미끄러짐 | `core.sfx.conveyor` | `actor_conveyed` |
| 줍기 | 그 칸 위 별 셋 0.45 s(코인) · 손 동작(그 밖) | `core.sfx.pickup_gem`(`entity_type: gem`) / `core.sfx.coin`(`coin`) / `core.sfx.pickup_item`(`key`·`package`·`fuel_cell`) | `item_collected` |
| 전달 | 손 동작 + NPC 반응 | `core.sfx.deliver` | `item_delivered` |
| 오브젝트 상태 바뀜 | 오브젝트 동작(구름 = §6.15 부풀기·흩어지기 + 박자 구슬 이동) | `core.sfx.switch`(스위치) / `core.sfx.bridge_extend`(다리 → `extended`) / `core.sfx.door_open`(문 → `open`) / `core.sfx.device_on`(장치 → `on`) / `core.sfx.cloud_puff`(`timed_platform` — `cause: tick`) / 그 밖 — | `entity_state_changed` |
| 빈손 상호작용 | 갸웃 | `core.sfx.door_locked`(`reason: needs_key`) / `core.sfx.nothing`(그 밖 — 스위치로 여는 잠긴 문 `needs_switch`도 여기, v0.4.18 Queen D-114 Q-SN-1) | `interacted_nothing` |
| NPC 한마디 | NPC 머리 위 말풍선(얼굴 + 이름 + 말 + 꼬리) — 1.2 s ÷ 배속, 한 단계 모드 = 다음 단계까지, 부탁하는 말로 끝난 실패 = 실패 패널이 있는 동안. 보코 · 다른 표시를 덮지 않는 자리에만(v0.4.26 — BUG-0117) | `core.sfx.npc_voice`(음높이 = NPC마다 — GAME_DESIGN §10.2) | `npc_spoke` |
| 목표 진행 | 칩이 튀어 오름(1.16배 → 1, 300 ms) · 모두 이루면 하나씩 ✔로 뒤집힘(6.11절 1번) | `core.sfx.goal`(v0.4.17 — 옛 `goal_ding`. `satisfied`가 참으로 바뀐 때만) | `goal_progress` |
| 소리 없는 사건 | 보코 상태 칩의 연료 칸 주황 테두리 3번(1초에 2번) 뒤 켜진 채 · 1박자 쉼 · HUD 숫자 | —(실패 소리는 결과 때 `fail`) | `out_of_fuel` · `actor_waited` · `resource_changed` · `item_used`(문 열림은 뒤따르는 `entity_state_changed`가 낸다) |
| 성공 | §6.11 | `core.sfx.success_1`~`success_3`(별 수 — v0.4.17, 옛 `success_fanfare`). 성공 말풍선이 뜰 때 한 번 — 아래 ⑤ | — |
| 실패 | §6.8 실패 패널 + 원인 블록 표시 → (목표가 남았으면) 그 칸 반짝 + 그 칩 흔들림 | `core.sfx.fail`(부드러운 "어—오" — 버저음 금지. v0.4.17, 옛 `oops`). 실패 패널이 뜰 때 한 번 — 아래 ⑤ | — |
| 별 채움 / 코인 카운트 | 별 튀어 오름 / 숫자 굴러감 | `core.sfx.star` / `core.sfx.coin` | — |
| 업적 | 토스트(배지 아이콘) | `core.sfx.achievement` | — |
| 레벨 업 · 새 섬 열림 · 꾸미기 입기 · 힌트 열기 · 바람방울 줍기 | 보상 화면 줄 · 월드맵 카드 · 미리보기 반짝 · 힌트 카드 · 허브 반짝 | `core.sfx.level_up` · `core.sfx.unlock_world` · `core.sfx.equip` · `core.sfx.hint_open` · `core.sfx.wind_bell` | — |

이 표는 시험 `tests/integration/ui/test_reaction_table.gd`가 한 줄씩 읽어 확인한다 — 줄을 더하면 그 시험에 제품 신호와 증거를 적는다(v0.4.26 — BUG-0119: 표에 있는데 없던 반응 다섯이 드러남).

**보드 사건 소리 규칙**(v0.4.17 — P6 단계 0, 구현 P6-SN): ① 표의 "보드 사건" 열 = 16종(DATA_MODEL §10.3 `SimulationEventTypes.ALL`) 전부 — 소리 없는 사건도 줄에 있다(대응 누락 = 시험 실패) ② 한 명령의 사건 열에서 같은 키는 한 번만 ③ 퍼즐 보드 소리만 이 표 — 탐험 허브 발소리·점프는 `ExploreSfx`(같은 키) ④ 옛 이름(`ui_press`·`step_tick`·`reset_whoosh`·`goal_ding`·`success_fanfare`·`oops`·`bonk`)은 키가 아니다 — 새 이름 = GAME_DESIGN §9.9·§10.2 ⑤ **결과 소리**(v0.4.25 — BUG-0111, Core 0.3.5): 실행마다 한 번, 성공 말풍선(배너) · 실패 패널이 뜨는 그때. 떨어짐 · 물의 실패에도 낸다 — 단 앞 보드 소리가 잦아든 뒤(최대 1 s 기다림: 떨어짐 = 휘슬이 끝난 뒤, 마지막 목표 = 팡파르가 작아지는 0.48 s 뒤). 멈춤 · 처음 자리로 · 다시 실행 · 연출 건너뛰기로 끊기면 기다리던 소리는 내지 않는다. 화면 짝이 없으면 소리도 없다(튜토리얼이 실패 패널을 숨긴 실행 · 해 보기 성공 · 🎬).

모든 행은 **소리를 꺼도** 시각 반응만으로 알 수 있다(REQ-UI-806). 효과음 파일·음량은 GAME_DESIGN·AudioManager가 정하고, 키 목록은 이 표가 시작점이다.

**어린이 관점 확인**: 실행하면 "지금 어느 블록을 하고 있는지" 손가락으로 가리키듯 보이고, 실패하면 보코가 넘어진 자리·원인 블록·이유가 한꺼번에 보여서 "아, 여기서 왼쪽으로 돌아야 했구나"를 스스로 찾는다. 몇 번을 실패해도 아무것도 잃지 않는다.

### 6.15 시간 발판(구름 발판) 예고 표시 (D-031 `timed_platform` · 전역 tick — 규칙 정본 DATA_MODEL v0.3 §6.3 TP-1~TP-8)

> **Phase(v0.4.5 — Queen D-065 R-β B7)**: 이 절 전부(박자 구슬·상태 4가지 예고·박자 칩·전환 연출)가 **P3 범위**다 — 정본에 Phase 표시가 없고 구름 발판 메커닉이 P3에 있다. v0.4.4 구현에는 박자 구슬·4상태 예고가 없었다(R-β B7). **v0.4.6(Queen D-066 D4 — P3-J N-J08·CR-J4)**: 그중 셋은 P6으로 옮겼다가 빠졌고 **[Core 0.3.5]**에 만들었다 — 발판 툴팁("2박자 있고 1박자 없어") · 보코가 선 발판의 발밑 ⏳ 1회 통통 · 3D 구름 자체가 엷어지는 모습(P3는 4상태를 2D 오버레이 — 점선 네모 + ⏳·점선 윤곽·진한 윤곽 — 로 그린다). 박자 구슬·다음 박자 ▶·4상태 예고·박자 칩은 P3에 들어갔다. 숨기지 않고 Phase 3 보고서 미구현 표에 적는다.

D-031: 보드에 전역 `tick`(단위 명령 1개 = 1틱, `wait` 포함, 명령 처리의 맨 처음에 `tick += 1` — TP-1)이 있고, 구름 발판은 `((tick + phase) mod period) < solid_ticks`일 때만 밟을 수 있다. 아이가 `wait`로 "기다렸다 건너기"를 **계획**하려면 실행 전에도 발판의 박자가 보여야 한다. 핵심: 다음 명령은 **다음 틱(`tick + 1`)**에 판정되므로, 화면이 아이에게 보여 줄 "지금 앞으로 가면 되나?"의 답은 언제나 **다음 틱의 발판 상태**다.

| 표시 | 규칙 |
|---|---|
| **박자 구슬** | 구름 발판마다 칸 가장자리를 도는 작은 구슬 `period`개. 그중 `solid_ticks`개는 흰 구름 구슬(있음), 나머지는 점선 빈 구슬(없음). **지금 틱의 구슬**은 노란 테두리, **다음 틱의 구슬**(= 다음 명령이 판정될 박자)은 그 옆에 작은 ▶ 표시 — 실행 전(IDLE, tick 0)에도 보인다(Core 0.3.5 — 시작 소개 카메라가 끝나면 그린다. 그 전에는 첫 실행까지 화면에 없던 결함 BUG-0105). 구슬은 위에서 볼 때 시계 방향으로 다음 틱 순서. 보코에 닿는 구슬이 있으면 보코 반대쪽 반원으로 모인다(차례는 여전히 시계 방향 — v0.4.28) |
| 상태 4가지(다음 틱 기준 예고) | 있음 = 폭신한 흰 구름 발판 · **곧 사라짐**(지금은 있고 `tick + 1`에 없음) = 3D 구름이 작은 뭉치 셋으로 갈라지고(투명 재질이 아니라 모양 — 그 앞 명령 동안, Core 0.3.5) 가장자리에 점선 테두리 + 작은 ⏳ · 없음 = 구멍 위에 점선 구름 윤곽만(나중에 생긴다는 것을 알림) · **곧 나타남**(지금은 없고 `tick + 1`에 있음) = 윤곽이 진해짐 |
| 보코가 선 발판 **[Core 0.3.5]** | 보코가 서 있는 발판이 "곧 사라짐"이면 발밑 ⏳가 1회 통통 튀어 "다음 명령 때 떨어진다"를 알린다(D-031 "서 있는 동안 사라지면 떨어진다", TP-3 — 다음 명령 시작 때 `actor_fell{by_command: vanish}` → 종료 실패 `fell_void`, 실패 패널 변형 `core.fail.fell_void.vanish`, §6.8). ⏳는 이때만 칸 모서리가 아니라 발 아래 흰 동그라미에 그린다. 움직임 줄이기 = 멈춘 표시 |
| 박자 칩 | 보드 오른쪽 아래(BoardOverlay) "⏱ 3" — 누르고 초점을 받는 칩이라 64×64 이상, 카메라 단추와 12 px 안으로 붙게 되면 숨긴다(v0.4.25 — BUG-0112) (지금 틱 = `BoardSnapshot.tick`) — 구름 발판이 있는 스테이지만. 한 단계 모드에서는 다음 틱 예고("다음 박자: 구름 생김") 한 줄을 상태 칩에 |
| 리듬 말풍선 **[Core 0.3.5]** | 발판에 마우스를 올리거나 누르면 그 구름 위에 "2박자 있고 1박자 없어"(`core.mechanic.timed_platform.pattern`, `{solid}`·`{gap}`). 키보드 = 박자 칩에 초점(Enter·←·→ = 다른 구름). en "Cloud beats: 2 on, 1 off" |
| 전환 연출 | 틱이 바뀔 때 구름이 0.25 s 동안 부풀며 생기고 / 흩어지며 사라짐(`entity_state_changed{cause: tick}` 이벤트마다). 움직임 줄이기면 즉시 바뀌고 구슬 강조만 이동(깜빡임 없음 — UX-R19) |
| 색 의존 금지 | 있음/없음은 구슬 **모양**(꽉 찬 원 vs 점선 원)과 발판 유무로 구분(REQ-UI-801) |
| 감지와 같은 기준 | `sense_blocked`는 "지금 앞으로 가면 괜찮나?"를 답하므로 **다음 이동이 판정될 틱(`tick + 1`) 기준**으로 앞 칸을 본다(BRIEF D-031 갱신, DATA_MODEL §6.3 TP-5 — 감지 결과와 바로 다음 `move_forward` 결과가 늘 같다). 감지 자체는 틱을 올리지 않는다. `sense_item`·`sense_goal`은 현재 상태 기준. 그래서 조건 설명 말풍선(§6.3)은 "앞으로 가면 구름이 없어서 '예'"처럼 **다음 박자**를 말한다(CE `core.debug.sense.blocked.void.cloud`(앞 구름이 다음 박자에 없음)·`core.debug.sense.blocked.clear.cloud`(다음 박자에 구름이 있음 — v0.4.5 키 이름을 CE §9.3·카탈로그와 맞춤, Queen D-058 CR-E5) + `{tick}` 인수 = `SenseResult.tick`, 즉 기준으로 삼은 틱 `tick + 1` — CE §9.3). 감지 근거 표시(§6.3)의 칸 네모는 박자 구슬의 ▶(다음 틱) 구슬과 같은 박자를 가리킨다 — 화면의 "곧 사라짐/곧 나타남" 예고와 감지 결과가 언제나 일치한다 |

자료(DATA_MODEL v0.3 §10 확정 이름):
- 상태 변화 이벤트: `entity_state_changed{entity_id, entity_type: timed_platform, from_state, to_state ∈ {solid, gone}, cause: tick}`(§10.3 — 구름 발판이 있는 보드에서는 각 명령 이벤트 열의 **맨 앞**에 온다, TP-3).
- 서 있던 발판이 사라짐: `actor_fell{into, hazard: fall, by_command: vanish}`(§10.3) → `FailureInfo.code = fell_void`, `message_args.cause = vanish`(§10.6).
- 현재 틱: `BoardSnapshot.tick`(§10.5, 실행 시작 0 — 스냅숏의 발판 `state`는 그 틱에서 계산한 값).
- **화면이 읽는 곳(v0.4.5 — Queen D-065 계약 C6-1·C6-7, R-α A3)**: 박자 구슬·상태 예고·박자 칩·목표 칩은 **표현까지 끝난 상태** 기준 값만 쓴다 — 지금 틱·다음 박자 = 디버거 StepInfo의 `tick`·`next_tick_cloud`, 목표 진행 = `ExecutionDebugger.get_goal_status()`, 구름 파라미터 = `StageSession.cloud_params()`. 화면(`presentation/editor/**`·`presentation/hud/**`)은 세션의 월드 포트를 받지 않는다 — 시뮬레이션은 표현보다 한 명령 앞서 있어 직접 물으면 보코가 닿기 전에 1/1이 되고(R-α A3), 해 보기(둘러보기) 실행 뒤에도 칩이 바뀌었다. 해 보기는 목표 칩을 바꾸지 않는다(실행 전 값 — CE IX-R2 "시도로 세지 않음"과 같은 뜻). 처음 자리(IDLE)에서는 그 보드의 처음 상태 값.
- 감지가 기준으로 삼은 틱: `SenseResult.tick`(§10.2 — `blocked` = 현재 `tick + 1`, `item`·`goal` = 현재 `tick`), 원인 발판 = `SenseResult.entity_id`, `reason = void`.
- 박자 구슬·예고 상태 계산: 화면은 규칙을 다시 구현하지 않고 domain 순수 함수 **`TimedPlatformRule.is_solid(params: Dictionary, tick: int) -> bool`**(·`state_at(params, tick)`, `core/domain/board/rules/timed_platform_rule.gd`, DATA_MODEL §6.3 TP-8·§14, ARCHITECTURE v0.3 §5.2 — presentation이 읽기로 호출하는 허용 범위)을 지금 틱과 다음 틱(`tick + 1`)으로 두 번 불러 4가지 상태를 고른다. 입력 = 스테이지 엔티티 파라미터 `period`·`solid_ticks`·`phase`(DATA_MODEL §6.4 범위)와 `BoardSnapshot.tick`.

**어린이 관점 확인**: 구름 옆 ▶ 구슬이 "다음에 움직일 때 구름이 있을까?"를 보여 주고, "앞이 막혔나?" 블록도 같은 답을 한다 — 아이가 본 것과 보코가 겪는 것이 어긋나지 않는다.

---

### 6.16 안개 — `presentation.fog_radius` 그리기 (v0.4.13 — Phase 5 착수 계약, Queen D-095 Q-P5-16 "넣음" · 데이터 DATA_MODEL §7.12 · 구현 P5-P)

스테이지 `presentation.fog_radius` = r(1~16, 없거나 null = 안개 없음)이면 보코의 **표현 기준 칸**(그려진 보코가 서 있는 칸 — 명령 연출이 끝날 때마다 다시 계산)에서 맨해튼 거리가 r보다 큰 칸을 흐리게 그린다. "조건문이 필요해 보이게" 하는 **표현 전용** 장치다(실행·감지·목표·실패 판정과 무관 — 결정적 보드 그대로).

| 규칙 | 내용 |
|---|---|
| 흐리게 | 안개 칸의 **타일**은 월드 `theme.palette.fog` 색 쪽으로 섞어 흐린 발판으로 그린다(반투명 덧그림 없이 색 섞기 — 높이·구멍 윤곽은 보여 보드 모양은 안다). 안개 칸의 **엔티티**(보석·코인·장치·스위치·문·NPC 등)와 목표 깃발은 **그리지 않는다** — 보코가 r칸 안으로 다가가면 나타난다(W4 스케치 "3칸 앞까지만 보임"). 시뮬레이션의 엔티티는 그대로 있다(감지·목표는 평소대로) |
| 경계 | r칸 경계는 계단 모양 그대로(칸 단위). 보코가 움직이면 경계가 따라오며 0.2 s 엷어지고 짙어짐 — 움직임 줄이기 = 즉시 |
| 안개 위에도 보이는 것 | 힌트 1단계 칸 고리 · 실패 칸 고리·보드 표시(§6.8) · 경고 말풍선 · 발자국 — 아이가 안내·실패 원인을 못 보는 일이 없게 안개 **위에** 그린다. 목표 칩(위 막대)은 늘 보인다 — 무엇을 해야 하는지는 안다 |
| 실행 전 | IDLE에도 시작 칸 기준으로 그린다(처음 보는 보드부터 안개). 처음 자리로·다시 실행 = 시작 칸 기준으로 되돌림 |
| 카메라 | 프리셋·위에서 보기 모두 같은 규칙(카메라가 안개를 걷지 않는다) |
| 접근성 | 고대비 모드(P6)에서도 흐림 비율을 낮추지 않는다(퍼즐 뜻이 바뀌므로) — 대신 칸 경계선은 그대로 보인다 |
| 늘 보이는 엔티티(v0.4.14 — Queen D-098 CR-C3-5) | 스테이지 `presentation.fog_reveal`(엔티티 id 목록 — DATA_MODEL §7.12)에 든 엔티티는 안개 칸에 있어도 **그린다**(타일은 안개 그대로). 덫(누르면 다리가 접히는 스위치와 그 다리)처럼 "보여야 공정한" 것만 — 감지가 필요한 물건은 넣지 않는다(조건문 필요성). 그 엔티티에 붙은 칸 표시(구름 박자 구슬·연결 표시 §6.17)도 함께 보인다 |

**구현 세부(v0.4.14 — P5-P 메모 N-P01~N-P09, Queen D-098 수용)**:
- **N-P01 칸 표시 숨김 범위** = 엔티티에 붙은 표시만: 안개 칸의 구름 박자 구슬·4상태 예고(§6.15 — 그 구름 발판 엔티티가 숨으면 함께)는 그리지 않고, 위 "안개 위에도 보이는 것"은 그대로 그린다. 퍼즐 화면이 보드의 안개 칸 목록(바뀔 때마다)을 보드 위 칸 표시에 넘긴다(처음 값 포함).
- **N-P02 안개 칸 타일 = 안개 색조로 다 바꿈**(섞임 1): 끝 모습 = 안개 색 × 면 음영(윗면 1 · 옆면 0.8) × 결 무늬 — 목표 타일 색(강조색)이 안개 속에서 비쳐 목표 자리가 새지 않게 타일 종류 색은 안개 안에서 같아진다. 높이 기둥·벽·구멍·물의 **모양**(메시·빛)은 그대로라 보드 모양은 보인다.
- **N-P03 색만으로 구분하지 않기**: 안개 칸 = 밝은 안개 색조(휘도 차) + **비스듬한 결 무늬**(세계 좌표 고정, 시간에 따라 움직이지 않음) + 엔티티·깃발 없음(§8).
- **N-P04 엔티티는 즉시** 나타나고 사라진다(0.2 s 엷어짐은 타일 경계만 — 반투명 재질 정렬 비용을 피함).
- **N-P05 다시 계산 시점** = 명령 연출이 끝날 때 그 명령의 끝 칸 기준(연출 도중 칸을 바꾸지 않음) · 엷어짐 0.2 s는 실행 속도 배율을 따르지 않는다 · 낙하는 떨어진 칸이 기준.
- **N-P06 안개 재질** = 안개 보드에만 Core 셰이더 하나(PERFORMANCE_PLAN TX-1·MM-6 예외 — Queen D-098). r = 0 보드는 재질·버퍼 꼴까지 예전 그대로.
- **N-P07 범위 밖 반지름**은 화면이 0~16으로 자른다(범위 검사는 모듈 검증 G7).
- **N-P08 소개 반짝임**(§4.7)에서 안개 속 깃발·물건은 뺀다(반짝이면 자리가 샌다 — `fog_reveal` 엔티티는 보이므로 반짝임).
- **N-P09 안개를 켰다 끄면** 재질·엔티티·깃발은 되돌리고 인스턴스 값 버퍼는 남긴다(그리기 결과 같음).

**어린이 관점 확인**: 안개 너머 물건이 보이지 않으니 "만약 앞에 보석이 있으면?"을 블록으로 물어보는 이유가 생긴다 — 그래도 발판 모양·목표 칩·힌트 고리는 보여 길을 잃지 않는다.

### 6.17 연결 표시 — 스위치 → 받는 엔티티 (v0.4.14 — Queen D-098 Q-C3-2 ① · CR-C4-7, 구현 P5-I0)

스위치(링크를 보내는 엔티티 — DATA_MODEL §6.4 `params.links`)와 그것이 바꾸는 엔티티(다리·문·장치·컨베이어)의 **연결**을 보드 위에 모양으로 보인다 — "이 버섯을 누르면 저 다리가 접힌다"를 아이가 판 위에서 안다(덫 스테이지의 공정성 조건).

| 규칙 | 내용 |
|---|---|
| 모양 | 보내는 칸 → 받는 칸 **점선**(흰 밑줄 위 잉크 점선, 칸 끝에서 한 변의 0.32만큼 비움 — 엔티티 그림을 덮지 않음) + 받는 쪽 끝 **화살촉**(방향). 여러 칸 다리도 화살표는 **하나**(v0.4.28). 색만으로 구분하지 않는다(§8 — 점선·화살촉 모양) |
| 층 | 보드 위 칸 표시의 맨 아래 층(구름 그림과 같은 묶음 — draw call 늘지 않음). 실패 고리·힌트 별빛·발자국 아래 |
| 안개 | 두 끝 중 하나라도 안개에 숨은 엔티티면 그 연결은 그리지 않는다(자리가 새지 않게). `fog_reveal`로 둘 다 보이면 그린다(§6.16) |
| 언제 | 스테이지를 열 때부터 늘(IDLE·실행 중 같음 — 연결은 바뀌지 않는다). 엔티티 상태(켜짐·꺼짐·펼침·접힘)는 엔티티 모양이 보인다(아래) |
| 상태 모양 | 스위치 = 손잡이 기울기 · 다리 = 펼침/접힘(v0.4.28: 접힌 다리는 놓일 자리에 비치는 널빤지와 점선 테두리) · 문 = 열림/닫힘 · **장치·컨베이어 등 = 켜짐이면 등이 크게 솟고 둘레 빛 고리, 꺼짐이면 몸에 붙은 납작한 단추**(v0.4.14 — CR-C4-7: 전에는 등 색·밝기만 달랐다 — P5에서 고친 기존 결함, W1 장치도 같음) |

---

## 7. 시각 디자인 토큰

관련 REQ: REQ-BRAND-009·010·011·012·014·015, REQ-UI-012·013·016·017·801·802·803·804, REQ-UI-903, REQ-BLOCK-001·030 · D-013·D-014·D-015 · S-3·S-4·S-5

**방향**: 무드보드(D-015, REQ-BRAND-901 — 참고 이미지는 분위기 참고로만 쓰고 UI 자산·스크린샷 기준 그림·빌드·외부 공개 자료에 넣지 않는다, `docs/reference/moodboard/README.md`)에서 가져온 원칙 — 밝은 하늘색 바탕, 떠 있는 타일 발판(밝은 윗면 + 어두운 옆면), 플랫 셰이딩, 채도 높은 원색 포인트. UI는 **"발판 타일"**을 공통 모티프로 쓴다: 버튼·블록·카드 모두 아래쪽에 두께가 보이는 옆면(lip)을 가져 "눌러 보고 싶은 물건"처럼 보이게 한다(교육용 소프트웨어의 납작한 폼이 아니라 장난감 느낌 — REQ-BRAND-014). Compatibility 렌더러는 색이 밝고 채도가 낮게 나오므로(TECH_SPIKE §4.4) **3D 색은 Compatibility에서 맞추고**, 아래 UI 토큰(2D)은 렌더러와 무관하다.

### 7.1 브랜드·UI 색 토큰 (REQ-BRAND-010 팔레트)

대비 수치는 S-4 스크립트 실측(WCAG 상대 휘도).

| 토큰 | 값 | 용도 | 대비(글자색 기준) |
|---|---|---|---|
| `ink` | `#1E2A3B` | 기본 글자·아이콘·포커스 링 바깥 | 흰 바탕 14.49, 크림 13.59 |
| `ink.soft` | `#4A5A70` | 보조 글자 | 흰 바탕 7.03, `program.bg` 6.41 |
| `ink.disabled` | `#5B6B80` | 비활성 글자(굵은 큰 글자만) | `disabled.bg` 위 4.21(큰 글자 기준 통과) |
| `paper` / `paper.cream` | `#FFFFFF` / `#FFF7E6` | 패널 / 모달·말풍선 | — |
| `paper.warm` / `paper.sky` | `#FFFCF3` / `#F1F8FF` | 화면 카드 바탕 / 카드 안 조용한 칸(v0.4.28) | ink 14.12 / 13.53 |
| `sunny` / `locked.bg` | `#FFF3CC` / `#E9EEF4` | 지금 할 것 · 별 무대 / 잠긴 타일(v0.4.28) | ink 13.07 / ink.soft 6.03 |
| `bar.bg` | `#CFE5FA` | 퍼즐 제어 바 띠(v0.4.28) | — |
| `line` · `line.warm` · `line.green` · `line.yellow` | `#A9BFD9` · `#EBD3A0` · `#1E9E5A` · `#DB9712` | 단추 · 카드의 테두리와 옆면(v0.4.28 — 흰 바탕 위 약 1.9:1, 꾸밈선. 고대비는 3 px `#000000`) | — |
| (단추 상태) | 흰 단추 올림 `#E9F4FF` + `#6CA5EE` · 누름 `#D5E8FD` · 못 누름 테두리 `#C4CFDB` · 못 누르는 초록 `#CDE9DA` + `#A9D2BC` | v0.4.28 | ink.disabled 4.21 |
| `program.bg` / `program.grid` | `#EEF5FF` / `#D6E4F5` | 프로그램 영역 바탕·점 격자 | ink 13.20 |
| `sky.top` / `sky.bottom` | `#8FD3FF` / `#EAF7FF` | 메뉴 2D 하늘 그라데이션 | ink 8.92 |
| `brand.blue` | `#1F6FE0` | 강조·선택·탭 표시(흰 글자) | 흰 글자 4.76 |
| `brand.yellow` | `#FFC83D` | 보코 모자색(GAME_DESIGN §3.1)·별·코인 | ink 9.37 |
| `go.green` | `#3DDC84` | **실행 버튼**·주 행동·성공 | ink 8.12 |
| `oops.orange` | `#FFA24C` | 실패 고리·오류 테두리(부드러운 주의) | ink 7.26 |
| `warn.yellow` | `#FFD43B` | 비종료 경고 배지 | ink 10.16 |
| `danger` | `#E5484D` | 보호자 공간 위험 버튼만(아이 화면에는 쓰지 않음) | 흰 굵은 큰 글자 3.91(큰 글자 기준) |
| `disabled.bg` | `#DCE3EB` | 비활성 바탕(+ 🔒) | — |
| `dim` | `#1E2A3B` α 0.5 / 0.6 | 모달 배경 / 코치 마크 | — |
| `glow.star` | `#FFE066` | 힌트 별빛 고리·현재 블록 레일 점 | — |
| `focus` | 바깥 3 px `ink`만(v0.4.19 — Queen D-116 · 단계 6 브리프 5절 2, P6-AX N-AX-03: 테마 포커스 상자 = 테두리 하나. 옛 값 "안쪽 3 px `#FFFFFF` + 바깥 3 px"의 안쪽 흰 링은 그리지 않는다. 2D 테마 바탕 위 대비는 대리 점검 H13 숫자로 재고, 3D 그림 위 링은 창 실측 대기 — Q-D-3) | 키보드 포커스 링 — Tab 정지점 전부(단추 · 입력 칸 · 슬라이더 · 초점을 받는 넘기는 글 영역. 입력 칸 · 슬라이더 · 넘기는 영역 몫은 Core 0.3.1 — BUG-0074 · BUG-0077. **그리는 꼴(v0.4.20 — Queen D-120 Q-F1-4)**: 넘기는 글 영역은 **안쪽** 테두리(바깥으로 그리면 부모 넘김 · 카드가 자른다 — 두께 · 색은 단추 링과 같은 토큰) · 슬라이더는 엔진(4.7.2)이 focus 상자를 그리지 않아 UIManager가 붙이는 링 위젯(FocusRing — 화면 코드는 모르고, 앞으로 생길 슬라이더도 저절로)이 같은 링을 그린다) | — |

**고대비 모드**(`accessibility.high_contrast`): 글자 `#000000`, 패널 `#FFFFFF`, 모든 컨트롤에 3 px `#000000` 테두리, 흐린 바탕·투명도 효과 끔, 글자 대비 ≥ 7:1(UX-R11). **Phase = P6**(값 = 아래 표 — v0.4.17. 처음 기록 v0.4.11 — Queen D-086 RB-06: PRD에 요구 행이 없고 Phase 표기가 없었다 → P6. 그때까지 설정 스위치는 숨김(WF-11 — 쓰는 곳 없는 설정은 보이지 않는다), 테마 `ThemeOptions`에 필드 없음. 자동 대리 점검 UX-H13은 고대비 조합을 "통과"로 세지 않고 "미구현 — 판정 불가"로 보고한다. 토큰 대비 계산 UX-A05의 ≥ 7:1 값은 그대로 잰다).

**고대비 토큰 값**(v0.4.17 — P6 단계 0, Queen D-111 Q-PB-11 · 구현 P6-AX): `high_contrast`가 켜지면 UI 테마(2D)가 위 토큰을 아래 값으로 바꾼다. **2D UI만** — 3D 장면(허브·퍼즐 보드·하늘)과 퍼즐 안개(§6.16)는 바꾸지 않는다(안개를 줄이지 않는다 — 학습 장치). 대비 = WCAG 상대 휘도(단계 0 계산).

| 토큰 | 고대비 값 | 대비(글자색 기준) |
|---|---|---|
| `ink` · `ink.soft` | `#000000`(보조 글자도 같은 검정) | 흰 바탕 21.0 |
| `ink.disabled` | `#595959` + 🔒 | 흰 바탕 7.0 |
| `paper` · `paper.cream` | `#FFFFFF` · `#FFFFFF`(크림 없음) | — |
| `program.bg` / `program.grid` | `#FFFFFF` / `#595959`(점 격자) | — |
| `sky.top` · `sky.bottom` | `#FFFFFF`(메뉴 하늘 그라데이션 끔) | — |
| `brand.blue` | `#0A3D8F` | 흰 글자 10.11 |
| `brand.yellow` · `warn.yellow` | `#FFD43B` + 3 px `#000000` 테두리 | 검정 글자 14.73 |
| `go.green` | `#3DDC84`(그대로) + 3 px `#000000` 테두리 | 검정 글자 11.77 |
| `oops.orange` | 채움 `#FFA24C` · **윤곽선 `#B34700`**(흰 바탕 위 선이 보이게) | 검정 글자 10.52 · 선 대 흰 바탕 5.5 |
| `danger` | `#9E1B1B` | 흰 글자 8.0 |
| `disabled.bg` | `#E6E6E6` + 🔒 | 검정 글자 16.83 |
| `dim` | `#000000` α 0.75(단색 — 흐림 효과 없음) | — |
| `glow.star` | `#FFE066` + 3 px `#000000` 테두리 | 검정 글자 16.11 |
| `focus` | 바깥 **4 px** `#000000`만(안쪽 흰 링 없음 — v0.4.18 Queen D-114 Q-AX-3, P6-AX N-AX-03) | — |
| (모든 컨트롤) | 3 px `#000000` 테두리 | — |
| 블록(§7.2) | 카테고리 바탕색 그대로(색으로 묶음을 알아보는 길을 지킨다) + 3 px `#000000` 윤곽 + 블록 이름은 **흰 이름판 위 검정 글자** | 21.0 |

**고대비 패널(v0.4.18 — Queen D-114 Q-AX-2, P6-AX N-AX-04)**: 경고·힌트·배너 패널 = 그 색 **채움** + 3 px `#000000` 테두리(보통 모드처럼 흰 바탕 + 노랑 테두리면 테두리 대비가 낮아 고대비 뜻이 없다) · 실패 패널 = `#FFA24C` 채움 + `#B34700` 4 px. 글자는 검정.

**고대비 세부(v0.4.19 — Queen D-116, P6-AX N-AX-05 · N-AX-07 · CR-I0-8)**: 슬라이더 트랙에 2 px `#000000` 테두리(`#E6E6E6` 트랙이 흰 카드 위에서 사라지지 않게). 고대비는 **배치를 바꾸지 않는다** — 모든 상자 안쪽 여백은 보통과 같다(테두리가 굵어져도 Compact·xx·큰 글자 넘침이 새로 생기지 않게). 직접 그리는 2D 색(코치 덮개 어둠 · 컷신 검정 페이드·구름 · 로딩 바탕 · 보코 상태 XP 막대·바람방울 칸·아직 배지 회색)도 테마 색 묶음 `BokoPalette` 이름으로 읽어 고대비를 따라간다 — 화면 코드에 직접 쓰는 색 값 없음.

### 7.2 블록 카테고리 색 · 모양 · 아이콘 (CODING_ENGINE §1.2 카테고리 ID와 일치)

| 순서 | `category` | 아이에게(묶음 머리) | 바탕(윗면) | 옆면(×0.75) | 글자 | 대비(실측) | 모양(`ui.shape`) | 아이콘 예 | 색 보조 무늬(색 구분 도우미) |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `motion` | 🏃 움직이기 | **하늘 파랑** `#4FA8FF` | `#3B7EBF` | ink | 5.78 | stack | ➡ ⬅ ↩ ↪ ⤴(화살표 방향 = 동작 방향) | ››› 화살 |
| 2 | `action` | ✋ 행동 | **햇살 노랑** `#FFD43B` | `#BF9F2C` | ink | 10.16 | stack | ✋ ⏸ | ••• 점 |
| 3 | `loop` | 🔁 반복 | **포도 보라** `#7448E0` | `#5736A8` | **흰색** | 5.61 | c_block | 🔁 ⟲ ∞ | ↻ 고리 |
| 4 | `condition` (`if`·`if_else`) | 🤔 살펴보고 고르기 | **딸기 분홍** `#FF6FA8` | `#BF537E` | ink | 5.58 | c_block / e_block | ❓ ⑂ 갈림길 | ◇ 마름모 |
| 4' | `condition` 중 감지(`sensor`) | (같은 묶음) | **연분홍** `#FFB3D0` | `#BF869C` | ink | 8.70 | hexagon | 👀 앞 · 💎 발밑 · 🏁 목표 | ◇ 마름모 |
| 5 | `function` | 📦 함수 | **새싹 초록** `#2FBF71` | `#238F55` | ink | 6.08 | hat(정의) / stack(부르기) | 📦 + 그림 이름(⭐🌙☁) | ✦ 별 |
| 6 | `variable` | 🧮 변수 | **귤 주황** `#FF8A3D` | `#BF682E` | ink | 6.18 | stack(정하기·바꾸기) / reporter(변수 값) | 🧮 + 그림 이름(⛽👣) | ▪ 네모 |
| 7 | `math` (값·계산·**비교**) | ➕ 계산 | **얼음 하늘** `#9FE8FF` | `#77AEBF` | ink | 10.67 | reporter(숫자·계산) / **hexagon(비교)** | ＃ ＋ − × · < = > | ＋ 더하기 |
| 8 | `logic` | 🔗 그리고·또는 | **돌 남색** `#4F5D75` | `#3B4658` | **흰색** | 6.66 | hexagon | ∧ ∨ ¬ (아이 글자 "그리고/또는/아니다" 함께) | ∧ 지그재그 |

**색 구분도 실측**(S-4, CIEDE2000 최소값 — 클수록 잘 구분, 대략 10 미만은 헷갈릴 수 있음): 정상 시각 14.4(일부러 같은 무리인 condition–감지, 그 외 최소 17.1 loop–logic) · 적색맹 모사 8.7(function–variable) · 녹색맹 모사 9.9(condition–감지), 그다음 10.8(action–variable) · 청색맹 모사 5.7(condition–variable). → **색만으로는 완전하지 않으므로 모양·아이콘·묶음 머리 글자·(선택) 무늬를 함께 쓰는 것이 규칙**이다(REQ-UI-801). 헷갈릴 수 있는 쌍은 모양이 다르다: function(hat·📦) vs variable(stack·🧮), condition(ㄷ자) vs variable(타일).

- 감지(4')를 독립 카테고리로 나누지 않은 것은 CODING_ENGINE §1.2 결정(감지 = `condition`)을 따른 것이다. 화면에서는 같은 분홍 무리의 옅은 색 + 육각 모양으로 "조건 칸에 끼우는 질문"임을 보여 준다.
- 비교(`compare_*`)는 CODING_ENGINE BD-8에 따라 `math` 색이지만 **육각** 모양 → 숫자 칸이 아니라 조건 칸(◇)에 들어간다는 것을 모양이 말해 준다.
- 블록 글자색은 카테고리마다 대비 ≥ 4.5를 만족하는 쪽(ink 또는 흰색)을 고정한다. 새 카테고리를 추가하면(CE 변경) 이 표에 행을 추가하고 S-4 검사를 다시 돌린다(UX-A05).
- 블록 아이콘 파일: `res://assets/ui/icons/blocks/<block_id>.svg`(CODING_ENGINE §1.1). 이 문서의 이모지는 자리 표시일 뿐이다(§7.6).
- **색 무늬를 그리는 곳(v0.4.18 — Queen D-114 Q-AX-1 · D-115 Q-ED-3, P6-ED N-ED-11)**: `accessibility.color_patterns`를 켜면 **문장 블록 머리**(발판·모자)와 **팔레트 타일 전부** 왼쪽에 위 표 마지막 열 무늬의 띠(너비 14)를 그린다. **식 블록(알약·육각)과 목표 칩에는 무늬가 없다** — 식 블록은 모양이, 목표 칩은 아이콘이 색 아닌 구분이다.

### 7.3 상태 색 · 성공/실패 표현 (UX-R21·R22)

| 상황 | 색 | 모양·아이콘 | 움직임 | 글 | 소리 |
|---|---|---|---|---|---|
| 성공 | `go.green` + `brand.yellow` | ✔ 목표 칩, ★ | 보코 `success`, 배너 튀어 오름 | "해냈어!" | 팡파르 |
| 종료 실패 | `oops.orange` | 고리 + 원인 아이콘(☁💧⏳…) + 블록 "!" | 보코 `fail`(귀엽게), 블록 흔들림 | "아깝다!" + 원인 | 부드러운 "아잇" |
| 비종료 경고(D-032 — 실행은 계속) | `warn.yellow` | "!" 배지 · 💥 | "콩" 튕김 | "쿵!" | 작은 "통" |
| 검증 오류(실행 전) | `oops.orange` 점선 | 빈 자리 깜빡 · ◇ 모양 안내 | 실행 버튼 흔들림 | 고칠 곳 한 줄 | "통" |
| 블록 수 한도 도달 · 초과(§5.8) · 블록별 한도 0 | `oops.orange`(도달 = 테두리, 초과 = 채움) | 🔒(도달) · "!"(초과) | 블록 수 칩 흔들림 | "블록이 너무 많아. 몇 개 빼 볼까?" | "통" |
| 잠김 | `disabled.bg` | 🔒 | 눌러도 살짝 흔들림 | 조건 한 줄 | — |
| 현재 실행 블록 | 흰 테두리 + ink 바깥선 + `glow.star` 레일 점 | ▶ 표시 | 1.04배 + 맥박 | — | — |

- **색 규칙(D-035, QD-9)**: 아이 화면의 실패·검증 문제·한도(블록 수 초과 등) 표시는 모두 **주황 `oops.orange`**, 빨강 0. 실행이 멈추지 않는 비종료 경고(D-032 부딪힘 등)만 `warn.yellow`로 한 단계 가볍게 구분한다(종료 실패 = 주황 패널, 경고 = 노란 작은 말풍선 — §6.8·§6.9, 모양도 다름). 테마 검사(UX-A05)가 이 표의 토큰만 쓰였는지 본다.

### 7.4 타이포그래피 — 한글 OFL 폰트 후보 비교 (D-013, REQ-UI-903 — 확정은 Phase 1)

| 후보 | 라이선스 | 굵기 | 파일 크기(S-3) | 한글 글자 범위 | 라틴·숫자 | 귀여움(게임 느낌) | 본문 가독성 | 판단 |
|---|---|---|---|---|---|---|---|---|
| **Jua**(배달의민족 주아, Google Fonts) | OFL(Google Fonts 메타데이터 `license: "OFL"`) | 1(Regular) | **2.12 MB**(TTF 1개) | 미확인 — Phase 1에 cmap으로 11,172자/KS X 1001 2,350자 확인 → **실측(v0.4, P1-C)**: 전체 2,519자 — 한글 음절 2,367자(KS X 1001 수준, 11,172자 아님)·ASCII 94자, `–`(U+2013)·`·`(U+00B7)·`…`·악센트 라틴·화살표 **없음** | 있음(둥근 디스플레이) | **높음** — 둥글고 두꺼워 장난감 같음 | 긴 글에는 낮음(굵기 하나, 획이 두꺼워 작은 크기에서 뭉침 — 추정) | **제목·버튼·블록 이름** 후보 |
| **Pretendard** 1.3.9 | OFL 1.1 | 9 | 정적 OTF **약 1.57 MB/굵기**(Regular 1,574,352 B) · 가변 6.74 MB | 현대 한글 11,172자로 알려짐(추정 — Phase 1 확인) → **실측(v0.4)**: Regular·Bold 각 14,336자 — 한글 11,172자 전부·Latin-1·`–`·`·`·`…`·`【】` 있음(`⟦⟧`·`✕`·`⭐`·`↶`·`⟳`는 두 글꼴 모두 없음) | 매우 좋음(Inter 기반, 숫자 고정폭 기능 `tnum`) | 낮음(중립) | **높음** | **본문·숫자·설정** 후보 |
| NanumSquareRound(나눔스퀘어라운드) | 네이버 배포 — OFL 1.1로 알려짐(추정, 배포본 라이선스 파일로 확인 필요) | 4 | 미확인(추정 약 1 MB/굵기) | 미확인 | 둥근 라틴 | 중~높음(둥근 끝) | 중~높음 | **한 가족으로 제목+본문** 대안 |
| Noto Sans KR | OFL 1.1 | 가변 100~900 | **10.41 MB**(가변 TTF) | 한글 + 한자 다수 | 좋음 | 낮음 | 높음 | 크기가 커서 기본 폰트로는 비권장. 글리프 대체(fallback) 후보로만 |

**권고(추정 — Phase 1 확인 후 확정, U-UX-01)**: **두 폰트 체계** — 제목·버튼·블록 이름 = **Jua**, 본문·숫자·긴 글 = **Pretendard Regular + Bold**(OTF 2개). 합계 약 **5.3 MB**(2.12 + 약 3.15). 근거: 아이에게 보이는 큰 글(버튼·블록)은 "게임처럼 귀엽게"(REQ-BRAND-009·014), 읽어야 하는 글(힌트·설정·보호자 공간)은 "읽기 쉽게"(REQ-UI-013)를 한 폰트로 둘 다 만족시키기 어렵다. 숫자 칩은 Pretendard Bold `tnum`(1·l·I, 0·O 구분이 분명). 대안 A = NanumSquareRound 한 가족(용량 작고 통일감, 귀여움은 Jua보다 약함 — 추정). 

**확정(v0.4 — 사용자 결정 D-040 OD-03, Queen D-044 D44-5)**: 제목·버튼·블록 = **Jua**, 본문·숫자 = **Pretendard**(Regular·Bold) 동봉(라이선스·SHA-256 = `assets/THIRD_PARTY.md`). 테마 규칙: ① Jua를 쓰는 토큰(아래 표 `display`~`block`)은 Jua 단독이 아니라 **`FontVariation`(base = Jua, fallbacks = [Pretendard])** — Jua에 없는 `–`·`·`·`…`(제품명 "BoKo – Coding Adventure"·핵심 메시지 "CODE · PLAY · EXPLORE")가 같은 테마 안에서 Pretendard로 나온다 ② 모든 동봉 글꼴의 **`allow_system_fallback = false`** — OS마다 다른 대체 글꼴이 섞이지 않게(글자 범위는 자동 검사가 보증: P3 UX-A11, P1 선행 구현 `tests/unit/localization/test_font_coverage.gd`). **정하는 곳 = 각 글꼴의 `.import`**(`assets/fonts/*.import`의 `allow_system_fallback=false` — Godot 표준 위치, 한 곳, 에디터 미리보기도 같다. v0.4.1 수정 라운드 F-09 — 테마 코드(ThemeFactory)에서 실행 중 다시 걸지 않는다) ③ 글꼴을 얕게 `duplicate()`하지 않는다(BRIEF §8, 아래 마지막 줄). 주의: ②로 시스템 대체가 꺼지므로 동봉 글꼴에 없는 글자(위 `✕`·`⭐`·`↶`·`⟳` 등 — 와이어프레임에 기호로 적힌 것)는 문자열에 넣으면 두부로 보인다 → 이런 기호는 아이콘(§7.6)으로 그린다.

Phase 1 확정 절차: ① 배포본의 라이선스 파일 확보·`assets/THIRD_PARTY.md` 기록(D-013) ② cmap 검사(현대 한글 11,172자 + 영문·숫자·기호 — 별명·변수 이름이 아니더라도 번역 문장에 쓰는 모든 글자; 번역 카탈로그 전체 글자 집합 ⊆ 폰트 글자 집합을 자동 검사 UX-A11로) ③ Compatibility 렌더러에서 18/22/24/32/48 px를 1280×720·2560×1440 창에 띄운 스크린샷 비교 ④ 가능하면 아이 2~3명에게 "어느 글자가 게임 같아?" 간단 선호 확인.

**크기 단계**(논리 px, `text_size=normal` — `large`는 ×1.2 후 2 px 단위로 반올림):

| 토큰 | 크기 · 줄 높이 | 폰트 | 용도 |
|---|---|---|---|
| `display` | 56 · 1.2 | Jua | 타이틀·"해냈어!" 배너 |
| `h1` | 40 · 1.25 | Jua | 화면 제목 |
| `h2` | 32 · 1.3 | Jua | 대화 상자·카드 제목, 실패 머리말 |
| `h3` | 28 · 1.3 | Jua | 스테이지 제목, 버튼(88 높이) |
| `button` | 26 · 1.2 | Jua | 버튼(64~80 높이) |
| `block` | 26 · 1.2 (Compact 24) | Jua | 블록 이름 |
| `body` | 24 · 1.45 | Pretendard Regular/Bold | 말풍선·힌트·설명 |
| `caption` | 22 · 1.4 | Pretendard Regular | 툴팁·보조(최소) |
| `number` | 28(칩) · 48(팝오버) | Pretendard Bold `tnum` | 숫자 |

- 최소 글자 22 px(UX-R09). Compact에서도 줄이지 않는다(대신 레이아웃이 줄어듦).
- 한국어 자간 0, 영어 자간 0. 굵게는 Jua에 없으므로 강조는 색·크기로.
- 폰트 변형은 `FontVariation`으로(얕은 `duplicate()` 금지 — S-5 글리프 깨짐).

### 7.5 크기 · 간격 · 모서리 · 그림자

| 토큰 | 값 |
|---|---|
| 간격 단계 | 4 · 8 · 12 · 16 · 24 · 32 · 48 · 64 |
| 모서리 | `r.s` 8(칩 안 작은 요소) · `r.m` 14(블록 · 도구) · `r.button` 18(단추 — v0.4.28) · `r.l` 24(카드·모달·BoardFrame) · `r.pill` 999(알약·칩) |
| 옆면(lip) | 블록 아래쪽 6 px, 색 = 바탕 × 0.75, 흐림 없음 — 누르면 2 px. **단추 · 카드(v0.4.28)**: 네 변 2 px + 아래 6 px, 색 = `line` · `line.warm` · `line.green` · `line.yellow`(7.1절). 누르면 아래 2 px가 되고 윗면이 4 px 내려앉는다. 못 누름 = 눌린 꼴 |
| 떠 있는 그림자 | 끄는 블록: y +8, 흐림 16, `ink` 18%. **v0.4.28**: 카드 y4 · 번짐 8 · 14 % · 모달 y10 · 20 · 24 % · 토스트 y6 · 12 · 24 %. 고대비 = 없음 |
| 테두리 | 흰 패널 2 px `ink` 12% · 카드 · 칩 2 px `#C3D3E6`(v0.4.28) · 고대비 3 px `#000` |
| 터치 타깃 | §1.2 UX-R05(64 / 편집기 보조 48), 간격 UX-R06 |

### 7.6 아이콘 원칙

- **BoKo 자체 아이콘 세트**(SVG, `assets/ui/icons/blocks/`·`assets/ui/icons/ui/`). 서드파티 아이콘을 쓰면 라이선스(CC0/OFL 등)를 `assets/THIRD_PARTY.md`에 기록(D-013). 참고 서비스 아이콘을 따라 그리지 않는다(REQ-BRAND-016).
- 모양: 48 px 격자, 둥근 끝 굵은 외곽(2.5 px 이상 — 64 px 버튼의 40 px 아이콘에서도 선명), 단색 + 포인트 1색. **24 px로 줄여도 실루엣만으로 알아볼 것**(흑백 실루엣 리뷰 — REQ-BRAND-011과 같은 방식).
- **한 그림 = 한 뜻**(v0.4.25 — P8-K): 같은 일을 하는 단추는 어느 화면에서나 같은 그림이고, 한 화면에서 다른 일을 하는 두 단추가 같은 그림을 쓰지 않는다.
- 「보코」(내 보코 화면으로 가는 단추)는 허브와 월드맵 모두 `boko.svg` — 모자 쓴 보코 얼굴. 꾸미기 탭은 `hanger.svg`(v0.4.28).
- 방향이 있는 아이콘은 실제 동작 방향과 같게: `turn_left` = 왼쪽으로 휘는 화살표, `move_backward` = 뒤로 가는 발자국.
- **글자 안에 이모지를 쓰지 않는다**: 폰트에 이모지가 없고 OS마다 다르게(또는 두부로) 보인다 — 이 문서의 이모지는 자리 표시이며 실제 화면은 SVG 아이콘이다.
- SVG는 Godot가 가져올 때 비트맵으로 굽는다 → UI 배율 1.5·4K에서도 선명하도록 가져오기 배율 2.0(`svg/scale`)으로 굽는 안(추정 — Phase 1 스크린샷으로 확인, 메모리 영향은 PERFORMANCE_PLAN).

### 7.7 모션 원칙 (UX-R17~R20)

| 종류 | 길이 | 가속 곡선 | 움직임 줄이기(`reduce_motion`) |
|---|---|---|---|
| 누름·끼움 | 80~120 ms(단추는 0.97배로 — v0.4.28) | `out_quad` | 단추 크기 변화 없음 · 그 밖 같음(작아서 유지) |
| 단추 올림 · 목표 칩(v0.4.26) | 100 ms / 300 ms(뒤집기 240 ms) | `out_quad` / `out_back` | 크기 변화 없음 |
| 패널 열림·닫힘(모달은 0.94 → 1배로 — v0.4.28) | 200~250 ms / 150 ms | `out_cubic` / `in_cubic` | 페이드만 120 ms |
| 튀어 오름(배너·별·카드) | 300 ms | `out_back`(넘침 1.2) | 페이드 150 ms, 넘침 없음 |
| 블록 날아가기(탭 추가·새 블록) | 250 / 400 ms | `in_out_sine` 곡선 경로 | 즉시 놓고 자리만 반짝 200 ms |
| 화면 전환 / 모드 전환 | 300~500 ms / 0.6~0.8 s | `in_out_cubic` | 페이드 300 ms |
| 흔들림(오류) | 3회 × 6 px, 300 ms | — | 흔들림 대신 테두리 깜빡 2회 |
| 숨쉬기·맥박(강조) | 주기 1.2 s, 진폭 ≤ 4% | `in_out_sine` | 정지(색·테두리만) |
| 색종이·반짝이 | ≤ 2.5 s | — | 정지 반짝이 그림 |
| 스테이지 시작 소개 반짝임(목표 칸·아이템 차례로 — §4.7) | 소개 1.2 s 안 | `in_out_sine` | **크기 튐 없이 같은 시간 동안 고정 테두리 강조**(v0.4.5 — Queen D-065 R-β ⑥: §4.7의 "반짝임만"을 이 행에 맞춤. 3D 퍼즐의 구름 부풂·흩어짐·튐도 이 표를 따른다 — §6.15, R-β B6) |
| 월드맵 보코 뛰기(v0.4.24) | 0.55 s 포물선 | — | 즉시 옮김 |
| 메뉴 구름 흐름(v0.4.24) | 느리게 계속 | — | 정지(고대비면 구름 숨김) |
| 카메라 | 시작 소개 1.2 s, 돌려 보기 250 ms | `in_out_sine` | 컷 |

- 번쩍임 금지(UX-R19), 화면 흔들림(카메라 셰이크) 없음 — 효과에 쓰지 않는다.
- 실행 애니메이션 길이(보코 걸음 0.45 s/칸 등)는 GAME_DESIGN §3.3이 정본이고, UI의 강조 최소 시간(§6.2)은 그 길이에 맞춘다.
- 모든 트윈은 노드에 묶어 만든다(`node.create_tween()`, ARCHITECTURE §6.4).

### 7.8 Godot Theme 리소스로 옮기는 구조

```text
presentation/ui/theme/
├── ui_tokens.gd          # class_name UiTokens extends RefCounted — §7.1~7.5의 색·크기·간격·모서리·길이를 const로 (단일 정본)
├── block_styles.gd       # class_name BlockStyles — category → {fill, side, label_color, pattern, header_icon}, block_type → shape (§7.2)
├── theme_factory.gd      # class_name ThemeFactory — static func build(opts: ThemeOptions) -> Theme
├── theme_options.gd      # text_scale(1.0 | 1.2) · high_contrast(bool)   (UI 배율은 Theme이 아니라 content_scale_factor — §4.2)
├── fonts/
│   ├── jua_regular.ttf · pretendard_regular.otf · pretendard_bold.otf   (+ LICENSE 파일, THIRD_PARTY.md 기록)
│   └── title.tres · body.tres · body_bold.tres · number.tres            (FontVariation — 대체 글꼴 순서: 자기 → Pretendard)
└── boko_theme.tres       # 에디터 미리보기용으로 ThemeFactory가 구운 결과(도구로 재생성, 손으로 고치지 않음)
```

- **Theme 타입 변형(type variation)**: `PrimaryButton`·`SecondaryButton`·`QuietButton`·`DangerButton`·`ControlBarButton`·`RunButton`·`IconButton`·`TitleLabel`·`HeadingLabel`·`BodyLabel`·`CaptionLabel`·`ChipPanel`·`CardPanel`·`ModalPanel`·`BubblePanel`·`ToastPanel`·`BlockLabel`·`ParamChipLabel`. 버튼 상태는 `StyleBoxFlat`(normal/hover/pressed/disabled/focus) — 옆면은 `border_width_bottom` + `border_color`(바탕 × 0.75), 누름은 `content_margin`·`expand_margin`으로 2 px 내려앉게.
- **적용**: UIManager가 UIRoot·OverlayRoot 최상위 Control에 Theme 하나를 건다. 접근성 설정(`text_size`·`high_contrast`)이 바뀌면 `ThemeFactory.build()`로 새 Theme을 만들어 교체(`settings_changed(&"accessibility")`). 화면 코드는 색·크기 숫자를 직접 쓰지 않는다(정적 검사 대상 — Color 리터럴·font_size 리터럴 금지, 허용 목록 관리).
- **블록**: BlockView는 Theme 대신 `BlockStyles`에서 색을 읽어 직접 그린다(`_draw` — 모양이 StyleBox로 표현되지 않음). 카테고리 색은 데이터(blocks.json)가 아니라 Core 표현 계층에 둔다 — 새 카테고리는 어차피 CE·Core 변경이므로(CODING_ENGINE §2.7).
- **폰트 가져오기 설정**(추정, Phase 1 확인): 안티에일리어싱 gray, 힌팅 light, 서브픽셀 위치 auto, **MSDF 끔**(한글 글리프 수가 많아 MSDF 생성 비용이 클 수 있음 — 확대·축소 선명도는 Godot 폰트 오버샘플링에 맡기고 1280×720·4K 스크린샷으로 확인).
- **월드 테마**: 월드 `theme.palette.accent`(DATA_MODEL §8.2.1)는 3D 연출(목표 고리 — v0.4.28: 방향 화살표는 흰 바탕 · 잉크 테)과 월드맵 섬 카드 띠에만 쓰고, UI 토큰은 바꾸지 않는다(모든 월드에서 버튼 색·위치가 같아야 함 — UX-R02).
- **글 칸**(`LineEdit` — 별명, v0.4.25 — BUG-0115): `paper` 칸 · `ink` 글자 30 px · 자리 글 `ink.soft`(고대비 `ink.disabled`) · 테두리 2 px `ink.disabled`(고대비 3 px 검정) · 고른 글 `brand.blue` + 흰 글자 · 커서 3 px · 엔진 기본 오른쪽 클릭 메뉴 끔. 대비 검사(UX-A05 · H13)는 글 칸도 잰다.

**어린이 관점 확인**: 블록 색만 봐도 "파란 건 움직이는 것, 보라는 반복"이 익숙해지고, 색을 잘 구분하지 못하는 아이도 모양(ㄷ자·육각)과 그림으로 찾는다. 버튼이 장난감 발판처럼 생겨 눌러 보고 싶다.

---

## 8. 접근성

관련 REQ: REQ-UI-801~811(PRD 제안 — 사용자 승인 대상 Q-18), REQ-UI-012~017, REQ-UI-901·902·905 · Settings `accessibility.*`·`display.*`(DATA_MODEL v0.3 §12.4 — DM-UX-01~03·06 반영됨)

| 영역 | v1 규칙 | 설정 | 확인 |
|---|---|---|---|
| **색각 이상**(UI-801) | 정보는 색 + 모양 + 아이콘(+ 글)으로. 블록은 카테고리 색 + 모양(§7.2) + 아이콘, 목표 칩은 아이콘, 잠김은 🔒, NPC 표식은 !/?/… 모양이 다름, 성공/실패는 4채널(UX-R21). 측정: 색각 이상 모사 최소 ΔE(§7.2) | `accessibility.color_patterns`(DM-UX-02): 문장 블록 머리·팔레트 타일 왼쪽 띠에 카테고리 무늬(§7.2 마지막 열 — 식 블록·목표 칩은 무늬 없음, v0.4.18) | 회색조 스크린샷 리뷰 UX-H07, 모사 필터 스크린샷(Phase 4) |
| **움직임 줄이기**(UI-805) | §7.7 표의 대체 규칙. 카메라는 원래도 스스로 움직이지 않음(§4.7). 화면 흔들림 효과는 아예 없음 | `accessibility.reduce_motion` | 시연: 켠 상태로 전체 흐름 1회 — 흔들림·튀어 오름 0 |
| **번쩍임**(UI-804) | 1초에 3회 초과 번쩍임 금지, 25% 이상 면적의 급격한 밝기 변화 금지 | — | 효과 목록 리뷰 |
| **글자 크기·UI 배율**(UI-803·902·905) | 최소 22 px(본문 24). 글자 `large` ×1.2. UI 배율 자동(§4.2) + 수동 3단계(보통 1.0·크게 1.25·아주 크게 1.5 — 하한 1.0, 실제 = max(자동, 수동), D-036). 레이아웃은 논리 1280×720까지 반응형 | `accessibility.text_size`, `display.ui_scale_auto`·`display.ui_scale`(DATA_MODEL §12.4) | UX-A04(테마 최소 크기), UX-A03(해상도 × 배율 × 글자 크기 × 언어 조합에서 잘림 0) |
| **고대비**(P6 — v0.4.11 Queen D-086 RB-06) | §7.1 고대비 모드 | `accessibility.high_contrast`(P6까지 숨김) | 대비 계산 UX-A05(≥ 7:1 — 토큰 값) |
| **키보드만으로**(UI-808 확장) | 메뉴·설정·대화 상자·월드맵·스테이지 선택·보상·**블록 편집 전부**(§5.11)·제어 바(단축키 F1·F5~F8 채택 시)를 키보드만으로. 탐험 모드는 원래 키보드 조작. Tab 순서 = 위→아래, 왼쪽→오른쪽, 영역 단위. 포커스 링 항상 보임. Esc = 뒤로(§2.3). **탐험 HUD(v0.4.20 — Queen D-120 Q-F1-1, BUG-0079)**: 길 안내 켜기/끄기 = **G**(ADR-0026 표 `guide_toggle`) · 「조작 안내」 카드 ✕ = Esc(카드가 떠 있으면 첫 Esc는 카드만) — WF-04. **섬 화면의 단추는 초점을 받지 않는다(v0.4.29 — BUG-0152)**: Space(점프) · Enter(말하기) · 화살표(걷기)가 단추도 누르거나 고르지 않게. 마우스로 누르는 것은 그대로 | — | 키보드만 쓰는 시나리오 시연(UX-H09) |
| **마우스만으로** | 키보드 없이도 전부 됨(D-016) — 탐험 모드 이동은 **클릭 이동**(v0.4.18 — P6: 땅·대상을 누르면 그쪽으로 곧게 걷고, 막히면 멈춘다 · 길 찾기 없음 — U-UX-15 해소, Queen D-115 Q-EX-3, GAME_DESIGN Q-GD-07). 오른쪽 클릭·더블 클릭·마우스 올림에만 있는 정보 없음(툴팁 내용은 포커스·꾹 누르기로도 열림) | — | 마우스만 시연 |
| **손 정밀도** | 64 px 타깃, 넉넉한 드롭(§5.3), 탭 추가(§5.2), 놓쳐도 사라지지 않음, 되돌리기 | `accessibility.sticky_drag`(DM-UX-06, Could — 클릭으로 집고 클릭으로 놓기: 누른 채 끌기가 어려운 아이·터치패드) | 플레이테스트 끌기 성공률 |
| **소리 없이**(UI-806) | 모든 소리에 짝이 되는 시각 반응(§6.14). 음성 대사 없음(v1) — 읽어 주기를 켜도 글이 함께 보임. 음량 4개 분리 | `audio.*` | 음소거로 전체 흐름 시연(UX-H08) |
| **읽기 부담**(UI-809·810, UX-R12·R13) | 아이콘 먼저, 글자 수 상한(§1.3), 아이 말 사전(§9.4), 문장 대신 그림 툴팁 | `accessibility.read_aloud`(DM-UX-03, Could — OS 음성, 오프라인) | 번역 자동 검사 UX-A07 |
| **시간 압박 없음**(UI-807) | 퍼즐에 시간 제한·빠른 반응 요구 없음. 실행 한도는 안전장치(아이에게 "너무 오래 걸렸어"로만) | — | 스테이지 스키마 검사(GD) |
| **화면 읽기 프로그램** | v1 범위 밖. 다만 모든 컨트롤이 번역 키 레이블을 가지므로(§1.5) 나중에 붙일 수 있다. Godot 최근 버전의 접근성(AccessKit) 지원 범위는 미확인(U-UX-07) | — | — |

**어린이 관점 확인**: 색을 헷갈리는 아이도, 마우스가 서툰 아이도, 소리를 끈 채 하는 아이도 같은 스테이지를 끝까지 풀 수 있다.

---

## 9. 다국어 UI

관련 REQ: REQ-L10N-001·002·003·004·005·901·902, REQ-BRAND-004·008·013, REQ-UI-014·904 · D-012·D-035 · DATA_MODEL §3 · ADR-0008

### 9.1 한국어·영어 길이 차이 대응

| 규칙 | 내용 |
|---|---|
| 폭은 en 기준 | 버튼·칩·탭의 최소 너비는 en 레이블 기준으로 잡는다(§1.3: en 글자 수가 약 2배, 폭은 1.0~1.4배 — 추정) |
| 버튼·칩·탭(1줄) | `AutoFitLabel`: 1줄에 맞을 때까지 글자를 100% → 85%까지 2 px씩 줄임. 85%에서도 넘치면 **검사 실패**(UX-A07) — 말줄임(…)으로 숨기지 않는다(아이가 뜻을 잃음) |
| 블록 이름 | 프로그램 영역: 1줄, 블록 너비가 늘어남(최대 = 영역 너비 − 들여쓰기). 팔레트 Compact: 2줄 허용 |
| 본문·말풍선 | 자동 줄바꿈 `AUTOWRAP_WORD_SMART`(한국어는 띄어쓰기 단위 — 어절 중간에서 끊지 않음), 줄 수 상한(§1.3) 넘으면 검사 실패. 하이픈 없음 |
| 숫자·이름 | 자리표시자 `{name}`(DATA_MODEL §3.1)로만 넣고, 문장 안 순서는 언어별 문장이 정한다(조사 처리: 한국어 "을(를)" 같은 병기 대신 값이 들어가도 자연스러운 문장으로 쓰기 — 예 "⭐ {stars}개 모으면 열려") |
| 복수형 | 영어만 `.one`/`.other`(DATA_MODEL §3.1) — 예 `core.ui.reward.gems.one/.other` |
| 말줄임 허용 | 별명(≤ 12자) 표시처럼 사람이 정한 값만. **예외 하나(v0.4.5 — Queen D-065 R-β B18)**: Compact 퍼즐 화면의 미션(브리핑) 줄은 **그 줄을 한 번 누르면 전문 팝오버가 열릴 때만** 말줄임을 허용한다(§4.4). 팝오버가 없으면 이 예외도 없다. 출시 스테이지 44개는 이 예외를 쓰지 않는다(v0.4.28 — §4.4) |
| 편집기 영역 제목·팔레트 타일 이름(맞춤 라벨 — v0.4.5, P3-F N-F-20 ①) | 1줄, 테마 크기(글자 크게 따름) 100 % → 85 %(≥ 22 px)까지 2 px씩 줄임 → (팔레트 타일 이름 — Compact · Regular 모두(v0.4.28) · Compact 묶음 머리만) **띄어쓰기에서** 2줄(엔진 줄바꿈은 한글 음절 사이도 끊으므로 — N-F-15) → 그래도 넘치면 단어 줄바꿈(마지막 수단 — `xx` 길이 스트레스, 잘라 그리지 않음). 말줄임은 쓰지 않는다. 언어가 바뀌면 지금 언어 문장으로 다시 맞춘다 |
| 폰트 | 두 언어가 같은 폰트(Jua·Pretendard 모두 라틴 포함) → 언어를 바꿔도 줄 높이가 같다 |

### 9.2 언어 전환 즉시 반영 (REQ-L10N-005, TEST-012)

1. 화면 코드는 **번역된 문장을 저장하지 않는다**. Label/Button의 `text`에는 키를 두고 Godot 자동 번역(`auto_translate_mode` 상속, 스파이크에서 동작 확인 — TECH_SPIKE §7.2)을 쓴다.
2. 인수가 있는 문장(`{used}/{max}` 등)은 공용 도우미 `LocText`(제안: `presentation/ui/widgets/loc_text.gd` — `key`·`args`를 보관하고 `NOTIFICATION_TRANSLATION_CHANGED`에서 다시 그림)로만 만든다.
   - **이름 인수 번역(v0.4.6 — Queen D-066 Q-L1, P3-J N-J10·P3-I N-I-05·P3-L 변경 요청 1)**: 엔진이 설명 문장(실패·경고·검증·한 단계 판단)의 인수에 넣는 **내부 값**은 화면이 그리기 직전 아이가 읽는 이름으로 바꾼다 — `item`·`npc` = **메커닉 id**(`gem`·`package`·`npc` …, 스테이지 엔티티 id면 그 종류) → `core.mechanic.<id>.name`(보석·소포·친구) · `name` = 변수 id → 그 변수의 **그림 이름 키**(`core.var.preset_*` — 프로그램 `variables.label`)·함수 id → `core.func.preset_*`. 모르는 값은 그대로 둔다(빈 글을 만들지 않음). 한 곳(`presentation/ui/widgets/name_args.gd`)에서 하고, 키 + 인수 원칙(엔진 `message_args` 값 형식)은 바꾸지 않는다. 바꾼 이름은 그릴 때의 언어 글이라 패널이 열린 채 언어를 바꾸면 이름은 다음 그리기 때 바뀐다(N-J10).
3. 언어가 바뀌면 `AutoFitLabel`이 다시 맞추고, 레이아웃이 다시 계산된다(같은 프레임 안, 깜빡임 없이).
4. 실행 중 바꿔도 실행에 영향 없음(ARCHITECTURE §6.6) — 실패 패널·힌트 카드도 열린 채로 새 언어로 바뀐다.
5. 언어 카드를 누른 직후 5초 동안 "↶ 되돌리기" 토스트(새 언어로 표시 + 원래 언어 이름 병기) — 아이가 실수로 모르는 언어로 바꿔도 돌아올 수 있게.

### 9.3 하드코딩 금지 확인 방법 (REQ-L10N-003)

| # | 방법 | 도구·시점 | 판정 |
|---|---|---|---|
| L-1 | **정적 검사 — 범위는 ADR-0008 결정 6과 같다**(R2-019 정렬, 이 행이 검사 대상 목록의 정본): 아래 "표시 지점"에 넘기는 문자열 리터럴 중 **키 정규식(DATA_MODEL §3.1 `^[a-z0-9_]+(\.[a-z0-9_]+){2,}$`)에 맞지 않는 것 전부** — 언어·글자 종류·낱말 수와 무관하다(한글 문장뿐 아니라 영어 한 낱말 `"OK"`·`"Run"`·`"Back"`도 위반). 표시 지점: `.gd` — `text =`·`tooltip_text =`·`placeholder_text =`·`set_text(`·`add_item(`(ItemList·OptionButton·PopupMenu)·`set_item_text(`·`add_tab(`/`set_tab_title(`·`Label3D.text`·`RichTextLabel.text`/`append_text(`/`add_text(`·`AcceptDialog.dialog_text`/`ok_button_text`·`Window.title`·`tr(`/`tr_n(`의 인수(키가 아닌 문장을 번역 함수에 넣는 것), 그리고 `String.format()`의 틀 문자열이 리터럴 문장인 경우 / `.tscn`·`.tres` — `text`·`tooltip_text`·`placeholder_text`·`title`·`dialog_text`·`ok_button_text` 속성 값 | `tools/development/i18n_check.gd`(ARCHITECTURE §10.1) — CI C4 매 실행, 견본 검사 TEST_PLAN L10N-T04. 구현 해석(v0.4, 범위 불변): `&"…"`·`^"…"`(StringName·NodePath) 리터럴은 ID로 본다 · 속성 대입은 식의 **맨 바깥** 리터럴만(`text = tr("key").format({…})`의 사전 키·값은 표시 문자열이 아님) · 호출 규칙은 그 호출 괄호 바로 안 인수만 · `func set_text(` 같은 정의 줄은 호출이 아님 · 지역 변수 `var text = "…"`도 `text =`로 잡힌다(표시 지점 이름을 지역 변수로 쓰지 않는다) · 예외 설정 `tools/development/i18n_check_rules.json`(ADR-0008 결정 6 "검사 설정 파일") | 0건(허용 목록: 빈 문자열, 숫자·기호만(`"0"`, `"/"`, `"×"`), 개발 전용 디버그 씬·`presentation/app/debug/`. 제품명·핵심 메시지도 키 `core.brand.*`로만 넣는다) |
| L-2 | **키 완전성**: ko·en 키 집합이 같고 값이 비지 않음 | 같은 도구 + 모듈 검증(DATA_MODEL §3.1) | 누락 0 (REQ-L10N-001·002) |
| L-3 | **글자 수 상한**: 키 접두 → 범주 → §1.3 상한 | 도구 설정 파일 `tools/development/text_limits.json`(게임 데이터가 아님 — DATA_MODEL 변경 불필요). **v0.4.5(Queen D-065 Q10 (a))**: 이 파일을 만들고 UX-A07 시험과 P4 모듈 카탈로그 검사(MS §12.3 MT-130~137)가 **같은 표**를 읽는다(도구 몫 = P3-K). 그 전까지의 사본 = 시험 `tests/integration/ui/test_puzzle_translation_keys.gd`의 `RULES`(§1.3을 키 접두로 옮긴 것 — P3-V N-V05). 정본은 §1.3 표다. **v0.4.6(P3-K)**: 파일을 만들었다(13범주 — `format: boko.text_limits`, 위에서부터 처음 맞는 규칙, 자리표시자 2자, 상한 null = 제품명·슬로건). UX-A07은 아직 `RULES` 사본을 읽고, ID 없는 대조 시험(`tests/unit/tools/test_text_limits.gd`)이 두 사본의 내용·순서가 같은지 본다 — UX-A07이 파일을 직접 읽게 바꾸는 것은 그 시험 소유자 몫(P3-K 메모 변경 요청). **v0.4.7(Queen D-068 — CR-K1·CR-J2-3, P3-J2)**: UX-A07이 이 파일을 **직접 읽는다**. 시험 파일에 남은 `RULES` 사본은 대조 시험이 읽어서만 남아 있다(지우기 = P4 도구 작업, CR-J2-1). **v0.4.8(Queen D-074 E-9)**: P4부터 UX-A07·UX-A11이 Core 카탈로그와 함께 **`res://modules/*/locales`(모듈 문장)도 열거**한다(같은 ID — 요구 확장, 모듈 키도 같은 표의 범주로 — 모듈 키 범주 행은 단계 4 P4-I가 더하고 §1.3에 없는 요소(학습 목표·업적·꾸미기 이름)는 Queen 확인, D-079). **v0.4.9(P4-D CR-J2-1)**: 옛 `RULES` 사본과 대조 시험을 지웠다 — 표는 이 파일 하나. **(P4-I1 — Queen D-084)**: 한 줄 안내 범주에 `core.unlock.*`·`core.ui.hub.{find_npc,talk,use,controls,mission_progress}`, 모듈 키 범주 행 = §1.3에 있는 요소만(스테이지 제목 · 미션 한 줄 briefing · NPC 대사 말풍선 · 힌트 1단계 — 키 `<module_id>.…`, `core.`로 시작하지 않음). §1.3에 없는 모듈 요소(섬 이름·소개 · 미션 제목 · 성공·새 블록 문장 · 튜토리얼 · 컷신 자막 · NPC·꾸미기 이름 · 업적 · 학습 목표)는 Queen 확인 뒤. **(P4-I2 — E-9 · D-085)**: 그 모듈 요소를 Queen 승인 값(Q-I1-1 — 가장 가까운 §1.3 행)으로 §1.3 네 행과 이 파일 범주 `module_title`·`module_summary`·`module_bubble`·`module_name`에 더했고, UX-A07(글자 수·문장 규칙)·UX-A11(글꼴 글자 범위)이 Core 카탈로그와 함께 `res://modules/*/locales`를 열거한다(같은 ID — 요구 확장, 견본 W2는 ID 없는 보조 시험) | 초과 0 (REQ-UI-014, UX-A07) |
| L-4 | **의사 언어(pseudo-locale) `xx`**(디버그 빌드만): 모든 값을 "【Rûñ~~~】"처럼 꺾쇠로 감싸고 40% 늘린 가짜 언어(v0.4 표기 정정: 꺾쇠 `【】`·악센트는 동봉 글꼴 Pretendard가 가진 Latin-1만 — `⟦⟧`·`Ŕ`는 두 글꼴에 없음, P1-C 실측. 제품명·핵심 메시지 같은 고정 문자열은 늘리지 않은 원문 길이로 잰다 — L-5 허용 목록과 같은 생각) | 화면 순회 스크린샷(§11.2)을 `xx`로 한 번 더 | 꺾쇠 없는 글자가 보이면 하드코딩, 잘림이 보이면 길이 대응 실패 |
| L-5 | **전환 검사**: 각 화면을 열고 ko→en 전환 후 모든 Label/Button 글자가 바뀌었는지 | GdUnit4 UI 테스트(TEST-012) | 안 바뀐 글자 0(허용 목록: 숫자, 제품명 "BoKo – Coding Adventure", "CODE · PLAY · EXPLORE") |
| L-6 | **폰트 글자 범위**: 두 언어 카탈로그 전체 글자 ⊆ 폰트 글자 | UX-A11(§7.4) | 없는 글자 0 |

### 9.4 아이 말 사전 — 화면에 쓰는 낱말 (용어집 ↔ UI 표시, BRIEF D-035 · REQ-UI-904)

키와 문서 용어는 BRIEF 용어집 그대로이고, **화면 문구만** 아이 말로 바꾼다.

| 용어집(문서) | 키 | 화면 ko | 화면 en |
|---|---|---|---|
| 실행 (Run) | `core.ui.run` | 실행 | Run |
| 한 단계 (Step) | `core.ui.step` | 한 단계 | Step |
| 중지 (Stop) | `core.ui.stop` | **멈춤** | Stop |
| 초기화 (Reset) | `core.ui.reset` | **처음 자리로** | Reset |
| 재시작 (Restart) | `core.ui.restart` | **다시 실행** (제어 바 실행 버튼의 멈춤·끝 상태 + 일시정지 메뉴 — 화면 이름은 이것 하나) | Run again |
| (보상 화면) 같은 스테이지 다시 풀기 | `core.ui.reward.retry` | 다시 하기 (Restart가 아님 — `reset()` 후 준비) | Play again |
| 힌트 (Hint) | `core.ui.hint` | 힌트 | Hint |
| 블록 팔레트 | `core.ui.palette.title` | 블록 | Blocks |
| 프로그램 영역 | `core.ui.program.title` | 내 코드 | My Code |
| Learning Guide | `core.ui.guide` | 배움 노트 | Learning Notes |
| Character Status | `core.ui.character`(👕 입구 글 — 월드맵 · 탐험 HUD. v0.4.19 — Queen D-116 CR-I0-7 · Q-EX-2: 키마다 몫 하나 — 보코 상태 화면 **제목** = `core.ui.character.title`, 대화에서 말한 이 이름 = `core.ui.hub.boko_name`) | 보코 | Boko |
| 상호작용(`interact` 블록) | `core.block.interact.name` | **손 쓰기**(제안 — CODING_ENGINE U-CE-04에 대한 UX 답). v0.4.12(Queen D-087): P4 화면 ko = 블록 카탈로그 이름 「상호작용」 그대로 — 「손 쓰기」는 대안으로 **사람 확인 대기**("블록 이름 '상호작용' 이해도")에 올리고 P6 문구 다듬기에서 정한다 | Use hand |
| 스테이지 (Stage) | `core.ui.mission.*` · `core.ui.hub.mission_progress` · `core.unlock.stages_completed_in_world` | **스테이지**(v0.4.12 — Queen D-086 RB-11 · D-088 CR-FH-3: "단계"라고 쓰지 않는다 — "단계"는 「한 단계」(Step) 말. 예 "스테이지 {n} / {m}") | Stage |
| XP(경험치) | `core.ui.reward.xp` · `core.unlock.xp_at_least` | **XP**(v0.4.12 — 같은 결정: 보상 화면 "✨ XP"와 같게, "경험치"라고 쓰지 않는다) | XP |
| 기준 이하(별 기준·도전) | `core.ui.banner.reward_star_*` · `core.ui.banner.mission_challenge` | **n개까지**(v0.4.12 — D-088 CR-FP7: "블록 {n}개까지", "블록 {n}개까지 써서" — "이하"는 아이에게 어렵다) | up to n |
| (보상 화면) 다음 스테이지로 | `core.ui.reward.next` | **다음으로**(v0.4.12 — Q-FP1, 버튼 ko ≤ 6자) | Next |
| 실패 | `core.ui.fail.header` | 아깝다! | So close! |
| 성공 | `core.ui.success.header` | 해냈어! | You did it! |

**어린이 관점 확인**: 어려운 한자어 대신 "멈춤·처음 자리로"처럼 몸으로 아는 말을 쓰고, 영어로 바꿔도 화면이 깨지지 않는다.

---

## 10. 부모·어린이 안전 UX

관련 REQ: REQ-SAFE-001·002·801·802·803·901~905, REQ-PLAY-006, REQ-PROG-017, REQ-UI-811, REQ-MOD-046 · D-011·D-023·D-026

### 10.1 없는 것 (화면 목록 대조로 확인 — UX-H10)

| 없는 것 | UI에서 지키는 방법 |
|---|---|
| 외부 링크·브라우저(D-023, SAFE-801) | 어떤 글에도 누를 수 있는 URL·QR 코드가 없다. 크레딧·라이선스는 글로만(v0.4.20 — Queen D-120 Q-F3-2: 설정 ℹ 정보 탭 「라이선스 전문」의 원문은 바꿀 수 없어 그 안의 웹 주소는 **누를 수 없는 글**로만 남긴다 — UX-H10 예외). "웹사이트 방문" 같은 문구 없음. (코드는 ARCHITECTURE 계층 검사 R-12가 `OS.shell_open` 금지) |
| 결제·광고(SAFE-002·904) | 상점은 게임 코인만. 가격 옆에 화폐 기호·"구매"·"할인"·타이머 없음, 코인이 모자라도 다른 곳으로 유도하지 않음(WF-12) |
| 계정·로그인·개인정보(SAFE-001·903·905) | 별명은 선택(건너뛰기 기본), "진짜 이름 말고 별명" 안내, 자유 이름 짓기 없음(CE BD-4). 나이·학교·사진 묻지 않음 |
| 공유·채팅·순위 | 없음(네트워크 없음, SAFE-901). 보호자에게 보여 주기는 같은 화면에서(🎬 다시 보여 주기, U-UX-16) |
| 압박 장치(PROG-017, D-026) | 에너지·하트·쿨다운·남은 기회·시간 제한·실패 횟수 표시 없음(GAME_DESIGN §7.8) |

### 10.2 아이를 지키는 확인 장치 (제안)

| 동작 | 장치 | 이유 |
|---|---|---|
| 진행 처음부터(별·코인·꾸미기 모두 지움) | **보호자 공간 안에만** + 3초 꾹 누르기 **→ 그다음** 확인 대화 상자(차례 = 꾹 → 확인, v0.4.18 Queen D-115 Q-PC-2 · WF-14 §3 · 지워지는 것 목록, 기본 포커스 = 취소) + **지우기 전 기록을 따로 보관**(`slot_1.reset-<unix>.json`, DM-UX-09). 지우기는 메인 메뉴에서 연 보호자 공간 · 쓸 수 있는 저장일 때만(v0.4.19 — P6-PC N-PC-06 · 2.1절 표) | 아이가 실수로 지우면 되돌릴 수 없는 유일한 동작 |
| 보호자 공간 들어가기 | 2초 꾹 누르기(키보드 = 초점이 있을 때 Space·Enter를 누르고 있기 · 진행 원은 움직임 줄이기에서도 그린다 — 누르는 동안의 진행 표시라 꾸밈 움직임이 아님, v0.4.19 P6-PC N-PC-12 · N-PC-13) | 보안이 아니라 "실수로 들어가지 않기". 셈 문제(예: 17+25) 같은 관문은 10~12세가 풀 수 있어 보호 효과가 작고 아이에게 "여긴 너 못 들어와"라는 느낌을 주므로 쓰지 않는다(U-UX-03에서 사용자 확인) |
| 모두 지우기(블록) | 확인 대화 상자 + 되돌리기 가능 | REQ-UI-811 |
| 언어 바꾸기 | 5초 되돌리기 토스트 | 모르는 언어 화면에 갇히지 않게 |
| 전체 화면 | Esc → 일시정지 메뉴(메인 메뉴·끝내기로 가는 길 항상 있음), 설정에서 창 모드 | "나갈 수 없는 화면" 없음 |
| 끝내기 | 확인 대화 상자 "끝낼까? 기록은 저장돼 있어" | 안심 |
| 쉬어 가기(SAFE-803, Could) | 보호자가 켜면 n분마다 부드러운 카드(강제 종료 아님, 퍼즐 실행 중엔 미룸 · 메인 메뉴에 있으면 다시 놀 때 — v0.4.18 Q-PC-3) | 보호자 선택 |

설정 화면 자체는 잠그지 않는다 — 아이가 소리·속도·보기 편하게를 스스로 바꾸는 것은 좋은 일이다. 아이 화면의 설정에는 기록을 지우는 기능이 없다(보호자 공간으로만 연결).

### 10.3 오류를 무섭지 않게 보여 주기

| 오류 | 아이가 보는 것 | 보호자가 보는 것 |
|---|---|---|
| 격리된 모듈(검증 실패, D-009) | **아무것도 안 보임** — 그 섬이 월드맵에 나타나지 않을 뿐. 다른 섬의 해금 조건이 그 섬을 가리키면 충족으로 간주(DATA_MODEL U-DM-09)되므로 막히지 않는다 | 보호자 공간 "섬 정보": "1개 섬을 불러오지 못했어요 — 기록 파일 `logs/module_report.json`"(글만). 디버그 빌드는 개발자용 토스트(모듈 ID·오류 코드) |
| 모듈 Script Hook 고장(D-008) | 기본 연출로 그냥 진행(ARCHITECTURE §14) | 로그만 |
| 저장 실패 | 토스트 "저장이 잘 안 됐어요. 어른께 알려 주세요."(24자 — v0.4.1 F-05, 10 s, ✕) — 놀이는 계속. 설정 화면의 설정 저장 실패도 같은 토스트(화면을 연 동안 1번 — WF-11 §1) | 같은 문장 + 보호자 공간에 저장 위치 |
| 저장 손상 → 백업 복구 / 새로 시작 / 새 버전 저장(읽기 전용) / 저장 파일을 열 수 없음(v0.4.1 — 이번 실행은 저장 안 함, Queen D-048 C-2) | `notice` 대화 상자(WF-14 §4) — 해요체, 코드·경로 없음. **메인 메뉴가 처음 열린 뒤 1회**(`SaveLoadResult.notice_key`가 유일한 경로 — 부팅 중 토스트 없음, D-044 D44-1). 그 뒤 메인 메뉴의 저장 상태 줄은 원인별(충돌 → 열 수 없음 → 새 버전 — WF-02, Queen F-20) | 보호자 공간에 보관 파일 위치 |
| 코어 데이터 손상(부팅 불가) | 조는 보코 + "어른에게 알려 주세요" + 다시 해 보기 | 로그 경로(글) |
| 프로그래밍 버그(불변식 위반) | 월드맵으로 부드럽게 돌아감 + 토스트 "잠깐 문제가 있었어요. 기록은 안전해요" | 로그 |

공통: 빨간 경고 아이콘·"Error"·영어 기술 용어·스택 추적을 아이 화면에 띄우지 않는다. 오류 문구 키는 `core.ui.notice.*`·`core.ui.toast.*`.

### 10.4 부모 동반(REQ-PLAY-006, PRD I-08 기본안 (1)+(2) — 사용자 확인 Q-10)

(1) **UX로**: 큰 화면 요소(두 사람이 같이 봄), 늘 같은 위치(말로 안내하기 쉬움 — UX-R02), 힌트 1단계가 질문형이라 보호자가 정답 대신 질문을 던지기 좋음. (2) **보호자용 정보**: 보호자 공간(진행·배운 것·약속·함께 하는 방법), 배움 노트 "어른을 위한 설명"·탐험 일지, 일시정지 메뉴 "어른과 함께" 상자(GAME_DESIGN §7.10). 2인 동시 조작은 범위 밖(PRD §3.2).

**어린이 관점 확인**: 아이는 무서운 경고나 돈 얘기를 볼 일이 없고, 실수로 기록을 지울 수 없다. 보호자는 "광고·결제·인터넷 없음"을 화면에서 직접 확인한다.

---

## 11. UX 검증 계획 — Phase 4 「UI/UX 검증」 · Phase 6 「UX 검증」 판정

관련 REQ: REQ-PROC-144(P4 「UI/UX 검증」), REQ-PROC-163(P6 「UX 검증」), REQ-UI-011·020·021·022, REQ-TEST-026(P7 해상도 — UX 몫), REQ-PLAY-016~020, PRD §7(성공 지표)·§6 I-28·Q-16 · 판정 원칙: 실행하지 않은 검사를 통과로 적지 않는다(REQ-PROC-027)

검증은 세 갈래다: **(A) 자동 검사**(사람 없이, 매 빌드) · **(B) 휴리스틱 점검**(작성자가 아닌 어른 1명 이상) · **(C) 어린이 플레이테스트**(사용자·보호자 동의 시, PRD §7.2). 게이트는 아래 §11.5 규칙으로 판정한다. TEST_PLAN(B5)이 이 절을 테스트 ID로 옮겨 확정한다.

### 11.1 휴리스틱 점검표 (B) — 화면마다 표시: 통과 / 문제(심각도) / 해당 없음

| ID | 점검 (근거) | 방법 |
|---|---|---|
| UX-H01 | 주 행동이 화면마다 1개이고 가장 크다(UX-R01) | 화면 순회 스크린샷 |
| UX-H02 | 뒤로·일시정지·설정이 모든 화면에서 같은 자리(UX-R02) | 스크린샷 나란히 비교 |
| UX-H03 | 처음 보는 사람이 설명 없이 블록 추가 → 실행까지 간다(REQ-UI-011) | 작성자 아닌 어른 1명이 말 없이 시도, 걸린 시간·막힌 곳 기록 |
| UX-H04 | 글이 §1.3 상한 안이고, 아이 말 사전(§9.4)과 톤(§1.4)을 지킨다 | 문구 리뷰(GAME_DESIGN 문구 체크리스트 F5와 함께) |
| UX-H05 | §6.14 피드백 목록 모든 행에 시각 반응이 있다(REQ-UI-015) | 행마다 시연 |
| UX-H06 | 실패 표시가 세 곳(보드·블록·말풍선)에 동시에, 꾸중 없이 나온다(D-026) | 실패 예시 해답(DATA_MODEL §7.9 `expect.success=false`)마다 실행 |
| UX-H07 | 회색조 스크린샷에서 블록 카테고리·성공/실패·잠김이 구분된다(REQ-UI-801) | 회색조 변환 스크린샷 |
| UX-H08 | 음소거로 W1 전체를 끝낼 수 있다(REQ-UI-806) | 시연 |
| UX-H09 | 키보드만으로 메뉴 → 블록 편집 → 실행 → 보상 → 다음 단계가 된다(§8) | 시연 |
| UX-H10 | 외부 링크·결제·계정·광고·압박 장치가 화면 어디에도 없다(§10.1). **예외(v0.4.20 — Queen D-120 Q-F3-2)**: 라이선스 원문 Label(표지 메타 `license_original`) 안의 웹 주소는 URL 규칙에서만 빠진다 — 누를 수 없는 글(LinkButton · RichTextLabel 링크 0)이고 그 밖 규칙은 그대로 본다 | 화면 목록 대조 |
| UX-H11 | 실행 중 상태 변경(일시정지·포커스·언어·나가기)에서 화면이 꼬이지 않는다(§6.13, REQ-EXEC-022) | 표의 행마다 시연 |
| UX-H12 | 참고 서비스와 같은 구도·형태가 없다(§4.9, REQ-BRAND-016·017). **v0.4.5(Queen D-065 — R-β 독자 IP 메모)**: 블록 범주 색 중 움직이기 하늘 파랑 `#4FA8FF`·변수 귤 주황 `#FF8A3D`가 참고 서비스의 같은 뜻 범주 색과 가깝다는 지적(기억에 기댄 비교 — PLAUSIBLE)도 이 대조에 넣는다. P3는 색표를 유지한다(§7.2 색각 모사 구분도 S-4 실측과 묶여 있어 하나만 바꾸면 다른 범주 구분이 흔들린다) — Phase 3 승인 때 사용자에게 알린다. **v0.4.19(Queen D-119 — 단계 5 R-β 7절)**: 꾸미기 모양 셋을 이 대조에 더한다 — `core.cos.hat_straw` 밀짚 챙모자(붉은 띠 밀짚모자 모양이 유명 만화 주인공 상징과 닮지 않았는지) · W3 「버섯 모자」(빨간 갓 + 흰 점 무늬) · `core.cos.acc_tangly` 탱글이 구름친구(타고 다니는 노란 구름 모양) | 리뷰어 2명이 참고 서비스 실제 화면과 나란히 비교 |
| UX-H13 | 움직임 줄이기·고대비·큰 글자를 켜도 모든 화면이 쓸 수 있다. **v0.4.12(Queen D-086 RB-06 · D-088 CR-FT-4)**: 고대비 = **미구현(P6 — §7.1)** — 고대비를 켠 조합은 **판정 불가**(AUTO-UXH가 `NOT_JUDGED`로 보고 · 보고서 미구현 표, "통과"로 세지 않음 · 사람 확인 대상도 아님 — 기능이 없다). 판정 불가 기준 = 테마 색 서명(글자색·상자 색)이 고대비 끔·켬에서 같음(P4-FT N-FT-03). **v0.4.19(Queen D-119 BUG-0077, Core 0.3.1)**: 포커스 링 판정에 Tab 초점을 받는 넘기는 글 영역(배움 노트 `BlockDetail` · `<이름>Scroll` 등)도 센다 — 누를 것 셈(UX-A01)은 D-066 D3 그대로, 링 판정만 넓힘 | 설정 조합 순회 |
| UX-H14 | 보호자가 보호자 공간에서 "무엇을 배웠는지"를 1분 안에 찾는다(PLAY-006). **P4 게이트 = 해당 없음**(v0.4.8 — Queen D-074 Q-P4-4: 보호자 공간·배움 노트 화면은 일정대로 P6, P4는 일시정지 "👪 어른과 함께" 상자만) — P6 게이트에서 판정 | 어른 리뷰어 과제 |

### 11.2 자동 검사 (A) — headless `tests/integration/ui/`(C6) · 창 모드 UX-A03·A09만 `tests/ui/`(W1) + `tools/development/ui_check.gd`(제안)

| ID | 이름 | 검사 | 방법 | 대상 REQ |
|---|---|---|---|---|
| UX-A01 | `test_hit_areas_min_size` | 누를 수 있는 모든 컨트롤 히트 영역 ≥ 64×64(편집기 보조 ≥ 48), 주 행동 높이 ≥ 80 | 화면 씬을 열어 `BaseButton`·`BokoButton` 등 모든 입력 컨트롤의 `get_global_rect()` 검사(논리 px), 예외 목록. **편집기 보조(≥ 48) 대상 = 그룹 `ui_aux_target`에 든 컨트롤**(삽입 지점·파라미터 칩·식 슬롯 — 넣지 않으면 64로 잰다, v0.4.5 Queen D-058, P3-D N-D-02). 판정 사각형 = 보이는 사각형(UX-A03 줄과 같은 규칙 — 도구 `ui_check.gd` `visible_rect`, v0.4.6 P3-K CR-F4). **넘기는 글 영역(`ScrollContainer`)은 누를 것이 아니다**(v0.4.6 — Queen D-066 D3, P3-J CR-J5): 넘친 실패 패널 몸통처럼 키보드 초점(넘기기용)을 받아도 세지 않고 그 안의 단추를 잰다 — 예외 줄 대신 도구 규칙. **넘겨 볼 수 없는 영역에 다 가려진 누를 것 = 실패(P4-D — CR-J2-2)**: 자르는 조상이 넘겨 보는 스크롤(`ScrollContainer`, 한 방향이라도 넘김이 켜짐)이 아닌데 **다** 가려진 누를 것은 보이는 사각형이 비어도 판정 밖으로 빼지 않고 따로 실패 줄을 낸다(도구 `ui_check.gd` `clipped_away_problems` — 단추가 영역 밖으로 다 밀리면 크기 검사가 보지 못하던 사각지대, P3 변이 J01). 일부만 가려지면 보이는 부분으로 크기 검사. 쪽 넘김 영역(▲▼·쪽 단추로 넘기는데 스크롤 컨테이너가 아닌 영역)은 시험의 쪽 넘김 예외 표에 근거와 함께 적는다(지금 0줄 — 팔레트 타일 목록은 스크롤 컨테이너) | UI-012·901 |
| UX-A02 | `test_hit_area_spacing_no_overlap` | 히트 영역 사이 간격 ≥ 12(제어 바 16), 겹침 0 | 같은 순회, 사각형 쌍 비교. **제어 바 16 = 두 컨트롤이 모두 Theme 변형 `ControlBarButton`·`RunButton`일 때**(§7.8 — v0.4.5 Queen D-058, P3-D N-D-03) | UI-012 |
| UX-A03 | `test_no_clipping_or_overlap_matrix` | **잘림·겹침 0**: 모든 화면 × 해상도 목록(§4.5) × UI 배율(자동 · 수동 1.25 · 1.5 — 수동 1.0은 실제 = max(자동, 1.0)이라 자동과 같음) × 언어(ko·en·`xx`) × 글자 크기(normal·large)에서 컨트롤이 화면 밖으로 나가지 않고, 글자가 넘치지 않는다(`Label.get_line_count()`·`get_visible_line_count()`). **P3·P4 게이트 범위(v0.4.3 — Queen D-056 C-11)**: 해상도 = P4 부분집합(종횡비마다 2개 + 1280×720 — TEST_PLAN §6.2 REQ-PROC-144 ①) × UI 배율 3 × 언어 3 × 글자 크기 2, 전체 행렬은 P7(REQ-TEST-026). 기준 그림은 그때 있는 화면만. **판정 사각형(v0.4.5 — Queen D-063 N-H14)** = 보이는 사각형: 자르는 조상(`clip_contents`)까지 적용해, 스크롤로 **다 가려진** 컨트롤은 판정 밖, 일부 보이면 보이는 부분만(도구 `tools/development/ui_check.gd` `hit_controls`도 같은 규칙 — CR-F4). 단 **넘겨 볼 수 없는** 영역(스크롤 컨테이너가 아닌 자르는 조상)에 다 가려진 누를 것은 실패(P4-D — CR-J2-2, UX-A01 줄과 같은 규칙·같은 쪽 넘김 예외 표). **`xx` × Compact 제어 바 예외(v0.4.5 — Queen D-059 ①)**: 언어 `xx` + Compact(논리 너비 < 1760)에서 **제어 바(상태·살펴볼 것 칩 포함)의 넘침 줄만** "사람 확인 요청 — xx 길이 스트레스(D-059)" 보고 줄로 세고 실패로 치지 않는다(쪼갤 수 없는 레이블 합 ≈ 659 px — §4.4 두 줄 제어 바 재검토). ko·en 전 조합·`xx` Regular·다른 모든 요소는 그대로 엄격하고, 시험이 예외가 좁은지(실제로 넘치게 만든 ko 제어 바는 실패) 스스로 확인한다. **실패 패널 넘침은 예외 없음**(D-059 ② — §6.8) | 창 모드 실행 `--resolution W×H` + 화면 순회 씬 | UI-020, TEST-026 |
| UX-A04 | `test_theme_min_font_sizes` | 테마 최소 글자 ≥ 22 px, 본문 ≥ 24 | Theme·씬 순회로 `font_size` 확인 | UI-013·803 |
| UX-A05 | `test_token_contrast_ratios` | 토큰 대비: 글자–바탕 ≥ 4.5(큰 굵은 글 ≥ 3.0), 고대비 ≥ 7.0. 블록 9색 색각 모사 최소 ΔE 보고 | `ui_tokens.gd`를 읽는 계산 스크립트(S-4 방법을 GDScript로 옮김) | UI-802·801 |
| UX-A06 | `test_one_primary_action_per_screen` | 화면마다 `PrimaryButton`/`RunButton` 변형 개수 = 1 | 씬 순회 | UX-R01 |
| UX-A07 | `test_translation_keys_complete_and_short` | 번역 키: ko·en 완전성, 글자 수 상한(§1.3), 모든 `core.fail.*`·`core.validate.*` 코드에 문구 있음. 범주 없는 새 키 접두 = 실패(§1.3) | i18n 도구 + `text_limits.json`(§9.3 L-3 — v0.4.5 Queen D-065 Q10 (a). v0.4.6: 파일 있음 · 시험은 아직 같은 내용의 `RULES` 사본 — 대조 시험이 묶는다. v0.4.7(Queen D-068): 시험이 파일을 직접 읽는다. P4-D(CR-J2-1): 옛 사본 `RULES`·대조 시험을 지웠다 — 표 하나) | L10N-001·002, UI-014, EXEC-016 |
| UX-A08 | `test_puzzle_board_not_covered` | **퍼즐 비가림**: BoardFrame 사각형 ∩ (ProgramArea ∪ Palette ∪ TopBar ∪ ControlBar) = ∅, 그리고 모두 화면 안 | UX-A03과 같은 조합에서 사각형 계산(`xx` × Compact 제어 바 넘침 보고 줄 예외도 UX-A03과 같다 — D-059 ①. W4 s05~s08 프로그램 머리줄의 `xx` × Compact 넘침도 같은 까닭으로 보고 줄 — D-179) + (v0.4.25 — BUG-0112) 퍼즐 화면의 모든 누를 것 크기(UX-R05 — UX-A01과 같은 도구) · 보드 위 누를 것끼리 간격(UX-R06)을 **모든 스테이지**에서. UX-A01은 순회가 여는 스테이지만 재므로 어떤 스테이지에만 나오는 것은 여기서 본다 | **UI-021** |
| UX-A09 | `test_input_latency_press_and_run` | 입력 반응 지연: 버튼 누름 → 눌림 그림까지 ≤ 100 ms, Run → 첫 이동 시작 ≤ 300 ms(검증 통과 프로그램) | 입력 흉내 + 프레임 시각 기록(창 모드) | UI-015, UX-R14 |
| UX-A10 | `test_board_fits_board_view` | 보드 맞춤: 모든 스테이지 × 해상도 목록에서 보드 8꼭짓점이 BoardFrame 사각형 안(엄격). **칸 크기(v0.4.5 — Queen D-060·D-062, §4.7)**: 보드 ≤ 8×8 `iso_default`·`top_down` = 가운데 칸 투영 너비·깊이 Regular ≥ 40 · Compact ≥ 32 px(엄격), 먼 줄 최소 변·10×10~16×16·`iso_low` = 보고 줄. 콘텐츠 한계 탐침 `hills_8x8`(높이 0~3)은 판정기가 Compact 미달 줄을 **잡아내는지** 단언(음성 시험) — v0.4.4의 "칸 한 변 ≥ 40 px(추정)"을 실측 기준으로 바꿈 | 스테이지를 열어 카메라 투영 계산(렌더 없이 가능 — P3 headless 실측으로 확인) | CHAR-014, PROC-123 |
| UX-A11 | `test_fonts_cover_catalog_glyphs` | 폰트 글자 범위 ⊇ 카탈로그 전체 글자 | 폰트 cmap ↔ 카탈로그 글자 집합 | UI-903, L10N |

- **위치(v0.4.3 — Queen D-056 C-2)**: headless 검사(UX-A01·02·04~08·10·11)는 `tests/integration/ui/`(C6가 돌린다 — C6는 `tests/ui`를 돌리지 않는다), 창 모드 UX-A03·A09만 `tests/ui/`(W1). 화면은 UIManager 화면 표에서 열거한다(뒤에 생기는 화면도 자동 포함).
- **실행 환경**: A1 실측상 headless는 그리지 않는다. 그래서 사각형·글자 수 검사(UX-A01·02·04·06·07·08·10·11)는 **headless에서도 돌 수 있게 만들되**(Control 배치는 그리기 없이 계산됨 — 단 headless에서 창 크기를 원하는 값으로 줄 수 있는지는 Phase 1 확인, U-UX-12), 스크린샷이 필요한 UX-A03의 그림 비교·UX-A09는 **창 모드**(현재 macOS 개발 머신)에서 돈다. 판정은 ADR-0002 방식(외부 시간 제한 + 결과 파일).
- **해상도 스크린샷 비교**: 화면 순회 씬(`tests/manual/ui_tour.tscn`, 제안)이 화면·상태별로 정해진 순서대로 열고 `get_viewport().get_texture().get_image().save_png()`(A1이 쓴 방법). 결정적으로 만들기: 고정 난수, `reduce_motion=true`, 애니메이션 시간 0, 3D 카메라 고정, 보코 idle 정지 프레임. **기준 그림**은 대표 화면 6개(메인·월드맵·퍼즐 준비·퍼즐 실패·보상·설정) × 해상도 4개(1280×720·1920×1080·2560×1080·1920×1200) × 언어 2개 = 48장만 `tests/baselines/ui/`에 둔다(저장소 크기 관리). 비교: 채널 차이 > 16인 픽셀이 0.5% 넘으면 **사람 확인 요청**(자동 실패가 아님 — 의도한 디자인 변경과 구분). 나머지 조합은 기하 검사(UX-A03·A08)만.

### 11.3 어린이 플레이테스트 (C) — 사용자·보호자 동의가 있을 때만 (PRD §7.2, Q-16)

PRD §7.2 프로토콜(참가자·동의·세션·과제 T1~T7·사후 질문)을 그대로 쓰고, UI 관찰 항목을 더한다. 개인 식별 정보는 기록하지 않는다(참가자 번호·나이대만, 녹화는 별도 동의).

| 관찰 항목 | 기록 방법 | 연결 |
|---|---|---|
| 첫 Run까지 시간 | 초시계 | PRD §7.3 ≤ 3분(P4) |
| 블록 넣기 방식: 탭 vs 끌기, 끌기 시도 중 **의도한 자리에 놓인 비율** | 시도마다 ✔/✘ | §5.3 수치 조정 |
| 잘못 누름(의도와 다른 버튼) 횟수와 위치 | 바를 정(正) 자 | 버튼 크기·간격 |
| Run·Step·Stop·Reset·Hint를 **스스로 찾았나**(T2·T4·T5) | ✔/도움 단계 ①②③ | REQ-UI-011 |
| 실패 후 원인을 말로 설명할 수 있나("보코가 왜 떨어졌어?") | 예/부분/아니요 | REQ-EXEC-017, PLAY-019 |
| 읽기 도움 요청(글을 읽어 달라고 함) | 횟수·어느 화면 | UX-R12, 읽어 주기 필요성(Q-20) |
| 좌절·즐거움 신호 | PRD §7.2 정의 | PLAY-016·018 |
| 보호자 개입 방식(정답 말하기 vs 힌트 같이 보기) | 관찰 | PLAY-006 |
| 블록 색·모양을 말로 구분하나("보라는 반복") | 사후 질문 | §7.2 |

기록 양식: `docs/quality/playtest/YYYY-MM-DD_<session>.md`(TEST_PLAN이 위치 확정) — 과제별 완료/도움 단계, 관찰 메모, 문제 목록(아래 심각도).

**문제 심각도**: **상** = 과제를 끝내지 못하게 막음 · 아이가 포기하거나 울음 · 안전·개인정보·결제 관련 · 데이터 손실 / **중** = 도움이 필요했음 · 같은 실수 2회 이상 · 혼란을 말로 표현 / **하** = 겉모양·사소한 불편.

### 11.4 PRD §7 지표와의 연결

| PRD §7.3 지표 | 이 문서에서 무엇이 그 지표를 움직이나 | 확인 |
|---|---|---|
| T2 무도움 완료 ≥ 70% / 첫 Run ≤ 3분 | 탭 추가·삽입 커서(§5.2), 튜토리얼 코치 마크(§5.12), 64 px(UX-R05) | (C) |
| T3 실패 후 고쳐서 성공 ≥ 70% | 실패 3곳 표시(§6.8), 순번·발자국(§6.3), 힌트 단계(§6.10) | (C) + UX-H06 |
| "또 하고 싶어?" · "게임 같았어" | 발판 타일 모티프·성공 연출(§7, §6.11), 보상 화면(§6.12) | (C) |
| 보호자 "안심" | 보호자 공간 약속(§10), 안전 장치(UX-H10) | (C) 보호자 질문 |
| 텍스트 분량 초과 0(§7.1 자동 지표) | §1.3 상한 | UX-A07 |

### 11.5 게이트 판정 규칙

| 게이트 | 통과 조건 | 불가 시 |
|---|---|---|
| **P4 「UI/UX 검증」**(REQ-PROC-144) | ① UX-A01~A11 자동 검사 실패 0(해상도 목록 = §4.5 표의 16:9·16:10·21:9 각 2개 이상 + 1280×720 필수) ② 작성자 아닌 리뷰어의 UX-H01~H14 점검 기록과 문제 목록(심각도 포함) ③ (C)를 했다면 결과 보고, 안 했다면 어린이 확인 항목은 **"판정 불가"**로 남긴다 — 성인 대리 점검 결과는 참고 기록일 뿐 통과 근거가 아니며, 다음 Phase 진행은 사용자가 그 항목을 이름으로 지정해 승인할 때만(Queen QD-3, TEST_PLAN §6 G-RULE-6이 정본, ADR-0023) ④ **T1~T6 과제를 막는 '상' 문제 0** | ④를 못 채우면 불통과. 그 밖의 '상'·'중'은 P6까지 해결 계획(REQ-UI-022) |
| **P6 「UX 검증」**(REQ-PROC-163) | ① P4의 ①② 다시 통과(새 화면 포함: 보코 상태·배움 노트·보호자 공간) ② (C) 플레이테스트 보고(PRD §7.3 목표 대비 — 미달 항목은 원인·조치 기록, 미달 자체는 불통과 사유가 아님) ③ **'상' 문제 0**(P4에서 넘어온 것 100% 해결, REQ-UI-022) | (C)를 못 하면 ②는 **"판정 불가"**(성인 대리 점검은 참고 기록), REQ-PLAY-016~020은 "미확인". 진행은 이름 지정 승인으로만(QD-3, TEST_PLAN §6 정본) |
| P7 「다양한 해상도」(REQ-TEST-026, TEST_PLAN 주관) | UX-A03·A08·A10을 확장 해상도 목록 전체(§4.5 + 2560×1440·3840×2160)에서 실패 0 | — |

**어린이 관점 확인**: 검사 숫자가 모두 통과해도 아이가 막히면 통과가 아니다 — 그래서 P4·P6 모두 "과제를 막는 문제 0"을 따로 둔다.

---

## 12. 미결정 · DATA_MODEL 변경 제안 · 브리프 변경 제안 · 다른 작업자에게 · 변경 이력

### 12.1 미결정 사항

| ID | 내용 | 기본안(이 문서) | 결정 주체 |
|---|---|---|---|
| U-UX-01 | 폰트 확정 | Jua(제목·버튼·블록) + Pretendard R/B(본문·숫자), 대안 NanumSquareRound 한 가족 — 라이선스 파일·cmap·렌더 비교 후(§7.4) | Phase 1 · 사용자 |
| U-UX-02 | 퍼즐 3D = SubViewport 방식(ADR-0020)의 실측: VRAM·프레임 비용·`own_world_3d`에서 조명·그림자 | A 권고, B로 되돌릴 조건 명시. **v0.4.5 부분 해소**: `own_world_3d` 조명·그림자·안개 = 실측 정상(그림자 거리·glow 조건 — §4.6 실측 결과, Queen D-058 Q-C1) · VRAM·프레임 비용 = PT-AB M4 참고 "판정 불가 — A 유지"(기준 저사양 기기 측정 대기 — PERFORMANCE_PLAN §8) | Phase 3 스파이크(완료) · PERFORMANCE_PLAN(RD-LOW) |
| U-UX-03 | 보호자 공간 관문 방식 | 2초 꾹 누르기(셈 문제 관문 안 씀) | 사용자 |
| U-UX-04 | ~~함수·변수 자유 이름~~ → **해결**: v1은 프리셋만(CODING_ENGINE BD-4·BD-7) | — | B1(완료) |
| U-UX-05 | 속도 프리셋(0.5/1/2)에 3배속 추가 여부 | 토글 3단, 3배속은 설정 슬라이더에서만 | GAME_DESIGN · 플레이테스트 |
| U-UX-06 | 제어 바 단축키(F1·F5~F8) 채택(REQ-UI-808 Could) | 채택 권장(비용 작음) | 사용자(Q-18) |
| U-UX-07 | 화면 읽기 프로그램 지원 | v1 범위 밖, 레이블 키는 준비 | 사용자 |
| U-UX-08 | Compact 레이아웃 수치(블록 6줄·팔레트 200 폭)의 실사용 적합성 | §4.4 | Phase 4 플레이테스트 |
| U-UX-09 | ~~월드맵을 3D 섬 장면으로 할지 2D 일러스트 지도로 할지~~ → **해소(v0.4.8 — Queen D-074 Q-P4-8)**: **3D 절차 섬**(메뉴 배경 자산 재사용) + **등록된 월드만 그린다**(미등록 자리 표시 없음 — 섬 개수에 고정되지 않는 월드맵). "새 섬이 열렸어!"는 등록된 다음 월드가 있을 때만. 비용은 BENCH 기록 | — | Queen(완료) |
| U-UX-10 | 영어 슬로건(Q-12) | 임시 영문안 + `TODO(Q-12)`, en 화면에서 슬로건 줄 숨김 | 사용자 |
| U-UX-11 | 즉시 실행(Q-08, REQ-BLOCK-903) UI | 블록 "▶ 해 보기" + EXPLORED 상태 + "기록하기" 토글(CE §11, 채택 전 숨김) | 사용자 |
| U-UX-12 | headless에서 창 크기를 지정해 Control 배치 검사를 돌릴 수 있는지 | 안 되면 UX-A03·A08도 창 모드 | Phase 1 실측 |
| U-UX-13 | par(3별 기준)를 퍼즐 전에 보여 줄지 | 미션 패널 "도전" 한 줄만(퍼즐 화면 상단에는 없음) | GAME_DESIGN |
| U-UX-14 | 읽어 주기(Q-20) — OS별 한국어 음성 유무 | Could, 음성 없으면 버튼 숨김. v0.4.18: 읽는 음성 = 그 언어 첫 음성(Queen D-114 Q-AX-4 — 1.6절) | 사용자 · Phase 6 실기기 |
| U-UX-15 | ~~탐험 모드 클릭 이동(GAME_DESIGN Q-GD-07)~~ → **해소(v0.4.18 — Queen D-115 Q-EX-3, P6-EX N-EX-05)**: 클릭 이동 = **곧게 걷기**(길 찾기·내비게이션 메시 없음) — 벽에 막혀 0.5 s 못 가면 멈춤, 상한 15 s. 먼 NPC를 누르면 걸어가서 말 걸기(막히면 "가까이 가서 눌러 봐"). 내비게이션 메시 = v1.1로 미룸 | — | Queen(완료) |
| U-UX-16 | ~~"🎬 다시 보여 주기"(평가 없는 재생)~~ → **해소(v0.4.18 — P6-ED CR-ED-5, Queen D-114 Q-ED-1 · D-115 Q-CS-2)**: `RunOptions.replay` 대신 ExecutionController `replay` 메서드(즉시 실행과 같은 꼴 — ARCHITECTURE §5.11). 화면 차례 = 6.12절 | — | Queen(완료) |
| U-UX-17 | 설정 화면에 "호환 그래픽 모드(ANGLE)" 노출(TECH_SPIKE §13) | 노출하지 않음(보호자 공간 "문제 해결" 항목으로만 — Phase 7 측정 후) | PERFORMANCE_PLAN |
| U-UX-18 | 구름 발판(D-031) 박자 구슬 표시를 8~9세가 읽을 수 있나(§6.15) | 박자 구슬 + 상태 3가지 + 박자 칩. 안 읽히면 "다음 박자 미리 보기"(유령 구름)로 바꿈 | GAME_DESIGN · Phase 4 플레이테스트(W1 wait 스테이지) |
| U-UX-19 | 실패 패널 위치(실패 칸 반대쪽 가장자리)가 작은 화면에서 보드를 너무 가리는가 | Compact 높이 ≤ 176, 편집 시작하면 칩으로 접힘. v0.4.5: 높이 = min(필요, 상한, 줄 수 있는 높이) + 몸통만 스크롤(§6.8 — D-059 ②·R-β B5). v0.4.6: 상한 = max(176, 머리말·단추 + 원인 문장 첫 줄 — 실측 Compact ≈ 198, Queen D-066 D2) | Phase 4 대리 점검 |
| U-UX-20 | ~~컷신 훅이 없을 때(OD-25 "0종" 또는 모듈이 훅을 선언하지 않음)의 오프닝·엔딩 이야기 대체안~~ → **해소(v0.4.8 — Queen D-074 Q-P4-9)**: ARCHITECTURE §5.12.4 쪽 — 선언된 컷신 훅을 쓸 수 없을 때만 Core 기본 그림 카드 + 자막 키 차례(새 필드 없음, §2.4 표). 선언하지 않은 자리는 컷신 없이 진행 | — | Queen(완료) |
| U-UX-21 | 끄는 동안 "틈이 벌어지는" 미리 보기(v0.4.4 §5.2)를 되살릴지(v0.4.5 — Queen D-065 Q8) | 겹쳐 그린 미리 보기(점선 윤곽 + 레일 점) — 틈을 벌리면 끌기 시작 때 잰 후보 자리가 움직여 판정이 흔들린다 | P6 사람 확인(끌기 시연) 뒤 B4 |
| U-UX-22 | Compact 두 줄 제어 바(v0.4.5 — Queen D-059 ①) | 지금은 한 줄 + `xx` 넘침 보고 줄(§11.2 UX-A03) | 새 실제 언어를 들이기 전 P6·P7 |

### 12.2 DATA_MODEL 변경 제안 — 처리 결과 (DATA_MODEL v0.3에 모두 반영, 처리 기록 `docs/_shared/INTEGRATION_LOG_DM_AR.md` §1.3)

모두 선택 필드 추가라 `schema_version` 유지(DATA_MODEL §12.5 M-1). 아래 "처리" 열이 현재 상태이고, 제안 원문은 기록으로 남긴다.

| ID | 대상 | 제안(원문 요지) | 처리(수정 라운드 1 확인) |
|---|---|---|---|
| DM-UX-01 | Settings `display` | `ui_scale_auto: bool = true` — true면 §4.2 자동 식 | **반영됨**(DATA_MODEL v0.3 §12.4 `display.ui_scale_auto`, D-036) |
| DM-UX-02 | Settings `accessibility` | `color_patterns: bool = false` | **반영됨**(§12.4) |
| DM-UX-03 | Settings `accessibility` | `read_aloud: bool = false`(음량은 `audio.voice`) | **반영됨**(§12.4 — 기능 채택은 사용자 OD-17) |
| DM-UX-04 | SaveData 최상위 | `ui_state{seen_blocks, seen_tips, tutorial_done}`(선택) | **반영됨**(§12.2 예시·§12.3 필드 표) |
| DM-UX-05 | Settings `display.ui_scale` 설명 | 화면 선택지 설명(v0.2 안은 1.0 미만 단계 포함) | **반영됨(변형)** — D-036 갱신에 맞춰 범위 **1.0~1.5**(하한 1.0), 선택지 1.0·1.25·1.5(+자동), 실제 배율 = `max(자동, 수동)`(§12.4, ARCHITECTURE v0.3 §3.1). 이 문서 §4.2·§4.4·§8·WF-11도 같은 값으로 고침 |
| DM-UX-06 | Settings `accessibility` | `sticky_drag: bool = false` | **반영됨**(§12.4) |
| DM-UX-07 | Settings `gameplay` | `allow_camera_rotate = false`, `show_trail = true` | **반영됨**(§12.4) |
| DM-UX-08 | Settings 새 묶음 `parental` | `break_reminder_min: int = 0` | **반영됨**(§12.4) |
| DM-UX-09 | §12.1 파일 배치 | "진행 처음부터" 전 `slot_1.reset-<unix>.json` 보관(최근 1개) | **반영됨**(§12.1, `SaveStoragePort.preserve_copy`) |
| DM-UX-10 | §11.1 RewardGrant | 끈기 보너스를 따로 보이게 `xp_breakdown` 등 | **반영됨**(§11.1 `xp_breakdown{stage, persistence, mission, world, achievement}` — DM-GD-04와 합침) |
| DM-UX-11 | §3.2 키 영역 표 | `core.brand.*`·`core.unlock.*`·`core.parent.*`·`core.editor.drop.*`·`core.debug.*`·`core.fail.<code>.<variant>`·`core.fail.forever_limit`·`core.warn.<code>.<reason>` 예약, `core.sfx.*`는 오디오 키 | **반영됨**(§3.2 — 자산 키 접두 `core.sfx`·`core.fx`·`core.mesh` 등은 번역 키 예약 제외) |
| DM-UX-12 | §7.12 값 목록 | `camera_preset`·`highlight.ui`·`map_anchor`·`emote` 값 목록 링크 | **반영됨**(§1.1·§7.12 `core/data/presentation/presets.json` = 런타임 정본, 값 정의 = 이 문서 §4.7·§5.12·WF-03·WF-04) |
| DM-UX-13 | §10 SimulationEvent·BoardSnapshot | 구름 발판 상태 변화 이벤트 + `BoardSnapshot.tick` | **반영됨**(§10.3 `entity_state_changed{cause: tick}`, §10.5 `BoardSnapshot.tick`, §10.2 `SenseResult.tick` — 이름 확정, §6.15에 반영) |

### 12.3 브리프 변경 제안 — 처리 결과 (Queen 검토 완료)

| ID | 제안(요지) | 처리(수정 라운드 1 확인) |
|---|---|---|
| BP-UX-1 | 문서 용어와 화면 문구 구분 — 키는 용어집 그대로, 화면 ko는 아이 말(멈춤·처음 자리로·다시 실행, §9.4) | **반영됨**(BRIEF D-035 "화면 버튼·라벨 = 짧은 아이 말", PRD REQ-UI-904) |
| BP-UX-2 | D-017 보충: UI 배율 = `content_scale_factor`, 기본 자동 `clamp(1/기준 배율, 1.0, 1.5)`, Regular/Compact | **반영됨**(BRIEF D-036 — 하한 1.0 추가, REQ-UI-905, DATA_MODEL v0.3 §12.4, ARCHITECTURE v0.3 §3.1) |
| BP-UX-3 | D-016 보충: 64 px = 논리 px 히트 영역, 편집기 보조 대상 48 px | **반영됨**(BRIEF D-036 — 64 px은 1080p 기준 논리 px이고 배율 하한 1.0으로 실제 px도 ≥ 64, 48 px 하한은 이 문서 UX-R05) |
| BP-UX-4 | U-AR-02 해소: 퍼즐 3D = BoardView SubViewport + TextureRect, ARCHITECTURE §7.1·§7.2 갱신 | **반영됨**(BRIEF D-037, REQ-UI-906, ARCHITECTURE v0.3 §6.2·§7.1·§7.2·§15 U-AR-02 해결, ADR-0020) |
| BP-UX-5 | 문체 규칙을 BRIEF에: 아이에게 반말 권유형, 시스템·보호자 해요체, 금지어 | **반영됨**(BRIEF D-035, REQ-UI-904, DATA_MODEL §3.1 문구 톤 줄). 금지어는 이 문서 §1.4 + GAME_DESIGN F5 |
| BP-UX-6 | 부모 동반(PRD I-08) 기본안을 보호자 공간 화면으로 구체화(§10.4, WF-11) | **보류 — 사용자 확인 대기**(OPEN_DECISIONS OD-22). 화면 설계는 기본안대로 유지 |

### 12.4 다른 작업자가 알아야 할 것 (수정 라운드 1에서 처리 상태 표시)

**GAME_DESIGN(B3)**
- 별·보상·XP **값**은 B3, 화면은 `StageResult`·`RewardGrant`를 받아 보여 줄 뿐. 보상 화면은 "블록 n / 기준 · 걸음 n / 기준", 과정 격려 한 줄, 끈기 보너스를 따로 보여 준다(§6.12) — 끈기 보너스 필드는 **반영됨**(DATA_MODEL v0.3 §11.1 `xp_breakdown.persistence`).
- **오프닝 이야기(R2-008)**: 첫 실행 흐름은 "언어 → 별명 → 오프닝 이야기 → W1 허브"(§2.4, WF-01 §3). 이야기는 W1 world.json `hub.intro_cutscene`(trigger `world_intro`) + manifest `scripts[]`의 `hook: cutscene` 선언으로 재생된다 — `script_id`·자막 키·장면은 GAME_DESIGN §8·`worlds/adventure_island.md`가 정한다. 자막 말풍선도 §1.3·UX-R13(≤ 2문장·문장 ≤ 30자·말풍선 ≤ 40자)을 지킨다.
- 힌트 문장 상한은 §1.3 "힌트 1단계 50자(두 문장 합) · 한 문장 30자(UX-R13)" — GAME_DESIGN §8.1의 "40자"를 이 값으로 맞춰 달라(R2-015).
- 글자 수 상한(§1.3)과 문체(§1.4)를 대사·힌트·미션 문구에 적용. NPC 말풍선 40자는 B3 규칙과 같다. 화면 문구 사전(§9.4) — "손 쓰기" 제안.
- 카메라 프리셋은 B3 제안값을 그대로 확정(§4.7). ~~12×12 보드는 1080p·1280×720 모두 칸 크기 하한 통과(추정)~~ → **v0.4.5 정정(Queen D-060 실측)**: 12×12는 Compact 가운데 칸 약 29 × 24 px로 ≤ 8×8 기준(32 px) 아래 — 12×12 콘텐츠는 P5 스테이지 설계 때 재검토, W1 설계 규칙(8×8 + 높이 차 ≥ 3 `iso_default`)은 GAME_DESIGN §4.2.1(D-062).
- 튜토리얼 `highlight.ui` 값은 §5.12 표만 쓴다. 튜토리얼 순서: 탭 추가를 먼저, 끌기는 두 번째.
- 함수 프리셋 8개·변수 프리셋의 그림 이름 목록이 필요(§5.10). 대화 표정 8종(WF-04) — `sad`·`worried`는 아이 실패 반응에 쓰지 않기.
- 꾸미기 상점 화면은 결제 연상 문구 금지(WF-12). `hat`은 앞 방향 요소 필수(B3 D2)라 미리보기 3D 회전으로 확인 가능.

**CODING_ENGINE(B1)**
- 카테고리 ID 8개와 모양 계약(CE §1.2)을 그대로 썼고, 색은 §7.2. 감지는 `condition` 색의 옅은 변형, 비교는 `math` 색 + 육각.
- 상태 기계 K-13(ENDING·SUCCEEDED·FAILED·CLOSED)을 전제로 제어 바 표를 썼다(§6.1). IDLE에서 Reset은 화면상 비활성.
- 화면은 CE §10.2 `FailureExplanation`(`cheer_key`·`message_key/args`·`tip_key`·`node_id`·`mark_cells`·`board_marker`·`block_marker`·`suggest`)을 **그대로** 쓴다(§6.8). 추가로 필요한 것: ① `core.fail.*`·`core.warn.*`·`core.validate.*`·`core.debug.*` 카탈로그 문장은 **아이에게 반말 권유형**(BRIEF D-035, §1.4, GAME_DESIGN F5)으로 — 키는 그대로, 문장 기준은 §6.7·§6.8·§6.9 표(각 ≤ 30자) ② 보드·블록·블록 수 칩 표시 색은 "빨간" 대신 `oops.orange`(UX-R22, QD-9 — CE §3.8 포함) ③ 구름 발판 이벤트·`BoardSnapshot.tick`·`SenseResult.tick` — **반영됨**(DATA_MODEL v0.3 §10.2·§10.3·§10.5), 감지 설명 구름 변형 `core.debug.sense.blocked.void.cloud`·`core.debug.sense.blocked.clear.cloud`(v0.4.5 키 이름 정정 — CR-E5)에 `{tick}`(= `tick + 1`) 인수, 실패 변형 `core.fail.fell_void.vanish` ④ 구름 발판 판정 순수 함수 — **반영됨**(`TimedPlatformRule`, DATA_MODEL §6.3 TP-8, ARCHITECTURE §5.2) ⑤ `drop_targets()`는 끌기 시작 때 1회 호출로 충분하도록(§5.3) ⑥ 즉시 실행 채택 시 EXPLORED 상태·`instant_run()`(§5.9·§6.1) ⑦ **재시작 표기(QD-8)**: CE §6.9 메뉴 행의 "다시 하기"를 화면 문구 "다시 실행"(`core.ui.restart`)으로 — 일시정지 메뉴의 Restart 버튼은 WF-10이 정본 ⑧ CE §3.7 제목의 "실행 취소 / 다시 실행"(undo/redo)은 화면에서 "되돌리기 / 다시하기"(↶ ↷)로 쓴다 — 재시작의 "다시 실행"과 헷갈리지 않게.
- 편집 연산(Insert·Move·Remove·SetParam·Wrap·Unwrap·Duplicate)과 `can_place` 질의를 드롭 미리 보기에서 프레임마다 부를 수 있을 만큼 가벼워야 한다(끄는 중 60 FPS — 결과 캐시 허용).
- "🎬 다시 보여 주기"(U-UX-16)에는 `RunOptions.replay`(평가·보상·통계 생략) 같은 선택이 필요. → v0.4.18 해소: ExecutionController `replay` 메서드(ARCHITECTURE §5.11 · CODING_ENGINE §6.10).

**TEST_PLAN · PERFORMANCE_PLAN(B5)**
- 자동 검사 UX-A01~A11(§11.2)을 테스트 ID로 옮기고, 화면 순회 씬·기준 그림 48장·해상도 목록(§4.5)을 TEST-026과 합칠 것. 스크린샷·입력 지연 검사는 **창 모드 전용**(headless는 그리지 않음).
- 게이트 판정 규칙 §11.5(P4: 자동 0 실패 + 대리/아이 점검 + 과제를 막는 '상' 0, P6: '상' 0).
- PERFORMANCE_PLAN: 퍼즐 3D SubViewport(A)와 전체 화면(B)의 프레임 시간 비교(Phase 3), `render_scale` 품질 값, SVG 아이콘 굽기 배율 2.0의 메모리, 폰트 2종 메모리·첫 글리프 지연(한글 글리프 동적 생성).

**ARCHITECTURE(A2) · MODULE_SYSTEM(B2)**
- BP-UX-4(퍼즐 3D 호스트)·UIManager "UI 배율 자동 계산·레이아웃 모드 통지" — **반영됨**(ARCHITECTURE v0.3 §3.1·§6.2·§7.1·§7.2).
- **재시작 표기(QD-8)**: ARCHITECTURE §3.4 Pause Menu 줄의 "계속·다시 시작·설정·월드로"를 WF-10 버튼 이름(계속하기·다시 실행·처음 자리로·섬으로/월드맵·배움 노트·설정·메인 메뉴)으로 맞춰 달라 — 화면 문구 "다시 실행" = 재시작(Restart).
- **하드코딩 검사 범위(R2-019)**: ADR-0008 결정 6을 §9.3 L-1(키 정규식에 안 맞는 모든 표시 리터럴, 영어 한 낱말 포함, `Label3D.text`·`RichTextLabel.append_text`·`AcceptDialog.dialog_text`·`Window.title` 등)과 같은 범위로.
- 모듈 검증기: `camera_preset`·`highlight.ui`·`map_anchor`·`emote` 값 목록 검사 — **반영됨**(`presets.json`, MODULE_SYSTEM AP-3·DATA_MODEL §7.12). 모듈 번역 문구의 글자 수 상한(§1.3)을 경고로 검사하면 모듈 작가에게 도움.

### 12.5 변경 이력

| 날짜 | 버전 | 내용 | 작성 |
|---|---|---|---|
| 2026-11-28 | 0.1 | 최초 작성(Phase 0): UX 원칙·화면 19종·와이어프레임 14개·퍼즐 화면 픽셀 배치(Regular/Compact)·3D 배치 권고(ADR-0020)·블록 편집·실행 시각화·디자인 토큰(블록 9색 대비·색각 실측)·폰트 비교(파일 크기 실측)·접근성·다국어·안전 UX·검증 계획. 실측 S-1~S-5 | B4 |
| 2026-11-28 | 0.1 | 같은 날 CODING_ENGINE·GAME_DESIGN 초안과 맞춤: 상태 기계 K-13, `endless_loop`, 되돌리기 100단계, `value_number` 안 셈, 함수·변수 프리셋 이름, 카메라 프리셋(B3 값), 실패 반복 F6, 보상 화면 par 표시·과정 격려, 월드·NPC 이름 | B4 |
| 2026-11-28 | 0.2 | CODING_ENGINE 완성본·BRIEF D-031·D-032 반영(Queen 지시): 실패 = 실패 패널(실패 칸 반대쪽 가장자리, CE `FailureExplanation` 그대로) / 경고 = 보드 위 짧은 말풍선 + "살펴볼 것" 모음, 종료 실패 코드 목록에 `internal_error`·`endless_loop`, `forever_limit`은 메시지 변형 키로, 검증 말풍선 1개씩(CE §4.5), 편집 잠금 "멈추고 고쳐 볼까?" + [멈추기], 삽입 커서 ED-CUR·`drop_targets()`·감싸기/풀기, 한 단계 정보·조건 설명(`core.debug.*`), 시간 한도 1배속 환산, 즉시 실행 EXPLORED, §6.15 구름 발판 박자 표시, DM-UX-13 | B4 |
| 2026-11-29 | 0.3 | **수정 라운드 1**(Queen `FIX_ROUND_1.md`, 수정자 F3): ① R1-003·역방향 정합 — §4.2 3항·§4.4·§8·UX-A03의 수동 UI 배율을 1.0·1.25·1.5(하한 1.0, 실제 = max(자동, 수동), D-036·DATA_MODEL v0.3 §12.4)로, §4.4 "수동 1.0 → 물리 43 px" 행 삭제 ② R1-008 — Compact TopBar 제목 `(88,4) 516×64`(간격 12) ③ KNOWN #3 — §6.15 감지 = `tick + 1`(D-031 갱신·DM TP-5), "곧 사라짐/곧 나타남"을 다음 틱 기준으로, 확정 이벤트 이름(`entity_state_changed{cause: tick}`·`actor_fell{by_command: vanish}`·`BoardSnapshot.tick`·`SenseResult.tick`·`TimedPlatformRule.is_solid`), 실패 변형 `fell_void.vanish` ④ 역방향 정합 — S-6·§6.1 상태 이름 AR v0.3 10개, §3.1·§4.6 "A2 수정 필요" 삭제, §12.2 DM-UX-01~13·§12.3 BP-UX-1~6 처리 열(반영됨/보류), §12.4 처리 표시 ⑤ R2-008 — 오프닝 이야기를 §2.1(★20 `cutscene`)·§2.2 다이어그램·§2.4 흐름("언어 → 별명 → 오프닝 이야기 → 허브", W1 `hub.intro_cutscene`)·건너뛰기·다시 보기·훅 없을 때 규칙, U-UX-20 ⑥ QD-8·R2-018 — 일시정지 메뉴 「⟳ 다시 실행」, Restart 표기 하나로(§4.1·§6.1·§6.13·§9.4·UX-R01 예외) ⑦ R2-019 — §9.3 L-1 범위 = ADR-0008 결정 6(표시 지점 목록 확장) ⑧ QD-9·R2-020 — 블록 수 한도·초과 등 경고 표시 주황(§5.8·§7.3·UX-R22) ⑨ R2-014·015 — "또?"·"또 여기서!" 삭제·금지어 추가, 실패 문구 각 ≤ 30자·1문장으로, 첫 말풍선 규칙(§1.3) ⑩ QD-5 — 부록 A REQ 추적표(67행), 머리말 REQ·BRIEF 결정 갱신, REQ-UI-904·905·906·EXEC-905·PROG-904·BRAND-001·ARCH-020 인용·보강 | F3(수정 라운드 1) |
| 2026-11-29 | 0.4 | **Phase 1 정본 동기화**(병합 코드 대조 — 더하기·정정만, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md`): §7.4 글꼴 확정(D-040 OD-03)과 테마 규칙 — 제목·버튼·블록 = `FontVariation(Jua → Pretendard)`, `allow_system_fallback = false`(D-044 D44-5), Jua·Pretendard 글자 범위 실측(P1-C), 동봉 글꼴에 없는 기호는 아이콘으로 · §9.3 L-4 꺾쇠 `【】`·Latin-1 악센트·고정 문자열 원문 길이(N-C05·N-C13), L-1 i18n_check 구현 해석(범위 불변, N-C14) · §10.3 불러오기 안내 = 메인 메뉴가 처음 열린 뒤 1회(D44-1) · **와이어프레임**: WF-14 §4 키 열·표시 경로·TEMP만 정상이면 안내 없음(D44-1·N-B12), WF-02 제품명 키 `core.brand.product_name`(N-C10) | P1-F(Queen 배정) |
| 2026-11-29 | 0.4.1 | **Phase 1 수정 라운드 정본 반영**(병합 코드 대조, 근거 `docs/phase-reports/PHASE1_DOCSYNC.md` §4): §1.3 토스트 줄 수 1 → **≤ 2**(en 52자 유지 — Queen D-046 Q-6·F-14) · §1.4·§10.3 저장 실패 문장 = 카탈로그 24자 "어른께"(F-05) · §10.3 저장 파일을 열 수 없음 안내(C-2)·메인 메뉴 원인별(F-20)·설정 저장 실패 토스트(B-03) · §7.4 시스템 대체 끔을 정하는 곳 = 글꼴 `.import`(F-09) · **WF-14** §2 토스트 ≤ 2줄·문장 24자 · §4 `core.ui.notice.save_unavailable` 행 · **WF-02** 저장 상태 알림 줄 원인별(F-20) | P1-H(Queen 배정) |
| 2026-12-05 | 0.4.2 | **Phase 2 정본 동기화**(P2 병합 코드 `56f8472` 대조, 근거 `docs/phase-reports/PHASE2_DOCSYNC.md`): **WF-04** §1 상호작용 말풍선 거리 ≤ 2.5 m → **≤ 1.6 m·정면 ±60°**(Queen Q-B5 — 게임 규칙 GAME_DESIGN §4.1.2 값으로 맞춤, 말풍선 표시 거리를 따로 두지 않음) · **WF-02** 디버그 빌드 전용 단추 「시험 장소」(P1)·「탐험 시험」(P2-D, `core.ui.menu.explore_test`) 행 | P2-H(Queen 배정) |
| 2026-12-07 | 0.4.3 | **Phase 3 착수 계약**(Queen D-056 — `docs/phase-reports/PHASE3_PLAN.md` 부록 C, 반영 P3-S(Queen 배정)): **C-2** §11.2 표에 "이름" 열(UX-A01~A11 테스트 함수 이름 11개 — ID·개수 불변) + 위치 headless `tests/integration/ui/`·창 UX-A03·A09 `tests/ui/` · **C-8** §4 머리 이름 주석(배치 표의 "BoardView" = 화면 사각형 BoardFrame `presentation/editor/board_frame.gd`, 3D 노드 BoardView와 구별)·§4.6 트리·코드 블록 파일 이름·UX-A10 문구 · **C-9** §4.6 `render_target_update_mode` = PERFORMANCE_PLAN SV-2("ALWAYS" 고정 줄 정정) · **C-11** UX-A03 P3·P4 게이트 범위 = P4 부분집합, 전체 행렬 P7 | P3-S(Queen 배정) |
| 2026-12-07 | 0.4.4 | **Queen D-057**(단계 0 검토 결정, 반영 P3-S(Queen 배정)): **Q-4** 화면의 보드 사각형을 뜻하는 "BoardView"를 **BoardFrame**으로 — 이 문서 22곳(§3.2 와이어프레임 목록 1 · §4 14 · §6 7) + WF-06 1곳 + WF-08 7곳, §4 머리 이름 주석·§4.6 트리·UX-A10 문구 정리. 3D 타일 노드 뜻과 이력 기록(§12.3 BP-UX-4·변경 이력)은 그대로 · **CR-10** §5.13 의도 표에 `instant_requested`·`record_toggled`와 화면 루트 → BlockEditor 메서드 | P3-S(Queen 배정) |
| 2026-12-08 | 0.4.5 | **Queen D-065**(Phase 3 단계 6 정본 맞춤 — 결정 D-058~D-065, 반영 P3-N(Queen 배정), 항목별 처리 `docs/phase-reports/PHASE3_NOTES_N.md`): **실행 시각화 범위(D-065 Q9 + R-β B8)** §6.2~§6.4에 Phase 표시 — [P3] 변수 띠 실행 중 갱신(C6-6)·강조 최소 표시 250 ms(표시 전용 — VM을 기다리게 하지 않음)·단위 진행 "2/3"·반복 꼬리·고른 분기 ✔/✘ / [P6로 옮김] 몸통 흐림·"⤵ 함수 실행 중"·"다음" 점선·식 값 말풍선 "= 6"(지우지 않음 — 일정) · §5.6 변수 띠 = 모드 무관 갱신·끝난 뒤 유지·IDLE에서 비움(C6-6, R-β B2) · §5.7 「모두 지우기」 = ED-BATCH 묶음 하나·되돌리기 1칸(C6-2, R-β B4)·도구 띠 2×2·여러 개 뺌 = 편집기 말풍선(CR-F3) · §5.2 겹쳐 그린 미리 보기(Q8 a, U-UX-21) · §4.3·§4.4 제목 블록 채우기·보상 미리보기 P4·칸 너비 규칙·상태 칩 = 남는 너비·Compact 간격 16·실행 200×80(D-059·D-061)·블록 줄 간격 12·"내 코드" 제목 내용 맨 위·팔레트 ▲ 아래 띠(N-F-20)·Compact 미션 줄 말줄임 = 전문 팝오버가 있을 때만(R-β B18, §9.1 예외) · §1.5 Compact ● 기록하기 아이콘만 · §1.2 UX-R01 판정 대상 밖(Q-D1) · §1.3 범주 행(한 줄 안내·대화 상자 본문·실패 설명 접두)·자리표시자 2자·범주 없는 접두 = 실패(D-061) · §9.3 L-3 `text_limits.json`(Q10 a) · §4.6 own_world_3d 실측 결과(Q-C1)·§4.7 카메라 해석(요 방향·여백·투영 가운데 맞춤 — Q-C2d·D-060)·칸 크기 실측 기준(D-060·D-062)·`iso_low` 깊이 0.7배·소개 반짝임 = 움직임 줄이기면 고정 테두리(R-β ⑥, §7.7 행) · §6.3 발자국 번호 = 지나간 길 순서·칸마다 최근(Q11 a) · §6.4 문장 키 `core.ui.event.*`·`core.ui.rhythm.*`·꼬리표가 블록을 가리지 않음(Q15·R-β B3) · §6.8 "될 때까지 반복"(CR-A3)·실패 패널 높이 상한 + 몸통 스크롤(D-059 ②·R-β B5) · §6.9 "⚠ n" 칩·말풍선 하나씩(N-V03) · §6.15 P3 범위(R-β B7)·키 `core.debug.sense.blocked.clear.cloud`(CR-E5)·화면은 표현 기준 질의만(C6-1·C6-7) · §11.1 UX-H12 블록 범주 색 대조 · §11.2 UX-A01 `ui_aux_target`·UX-A02 변형·UX-A03 보이는 사각형(N-H14)·`xx` Compact 제어 바 보고 줄(D-059)·UX-A07·A08·A10 · §12.1 U-UX-02 부분 해소·U-UX-19·새 U-UX-21·22 · §12.4 12×12 어림 정정 · **와이어프레임** WF-06(내 코드 제목·▲ 위치·한 단계 모드 칸·Compact 미션 팝오버)·WF-08(실패 패널 높이·⚠ n)·WF-10(떠나는 항목 = 목적지 화면이 있을 때만·월드맵 키 `core.ui.menu.world_map` — D-061·D-063 CR-H2) | P3-N(Queen 배정) |
| 2026-12-08 | 0.4.6 | **Queen D-066**(Phase 3 단계 6b 정본 마무리 — 결정 Q-L1·Q-N1·Q-N2·P3-J D1~D4, 반영 P3-K(Queen 배정), 근거 `docs/phase-reports/PHASE3_NOTES_J.md` CR-J4·N-J01·N-J02·N-J04·N-J08 · `PHASE3_NOTES_N.md` Q-N1·Q-N2 · `PHASE3_NOTES_K.md`): **§9.2 이름 인수 번역**(`item`·`npc` = 메커닉 id → `core.mechanic.<id>.name`, `name` = 변수·함수 id → 그림 이름 키 — 한 곳 `name_args.gd`) · **§5.7·§4.3 ⋯ 자리 = "📜 내 코드" 제목 줄 오른쪽 끝**(D1) · **§6.8·U-UX-19 Compact 실패 패널 상한 = max(176, 머리말·단추 + 원인 문장 첫 줄)**(D2 — WF-08도) · **§6.15 구름 툴팁·발밑 ⏳ 통통·3D 엷어짐 = [P6로 옮김]**(D4 — 박자 구슬·▶·4상태·박자 칩은 P3) · §6.3 "∞ n번째" = ∞ 그림 + "n번째" 글(N-J04) · §6.2~§6.4 Q-N1(조건 블록 누르면 설명·직접 스크롤 3초 쉼 = P6, 한 단계 첫 코치 말풍선 = P4) · §5.7 「모두 지우기」 잠긴 블록은 묶음에서 뺌(Q-N2) · §11.2 UX-A01 넘기는 글 영역은 누를 것 아님(D3 — 도구 규칙)·보이는 사각형(CR-F4) · §9.3 L-3 `text_limits.json` 만듦(UX-A07은 대조 시험으로 묶은 사본) | P3-K(Queen 배정) |
| 2026-12-08 | 0.4.7 | **Queen D-067**(Phase 3 게이트 전 수정 — 결정 K-Q2·CR-K2, 반영 P3-J2(Queen 배정), 근거 `docs/phase-reports/PHASE3_NOTES_K.md` 결함 K-D1 · `docs/phase-reports/PHASE3_NOTES_J2.md`): **§4.4 Compact 실행 중 🔒 칩 = 기록하기 자리에 아이콘만 + 툴팁 "실행 중"(폭 64)** — 글이 붙은 칩이 기록하기보다 넓어 Compact 1280×720에서 ↷가 프로그램 영역 밖으로 밀려 잘렸다(보이는 폭 ko 54 · en 11). Regular는 아이콘 + 글 그대로 · **Queen D-068**: §9.3 L-3·§11.2 UX-A07 행 — UX-A07이 `text_limits.json`을 직접 읽는다(CR-K1, CR-J2-3) | P3-J2(Queen 배정) · Queen |
| 2026-12-08 | 0.4.8 | **Phase 4 착수 계약**(Queen D-074 — `docs/phase-reports/PHASE4_PLAN.md` 부록 C·"단계 0 — 계약 목록" 4·8, 반영 P4-S(Queen 배정)): §2.1 #14 탐험 HUD 화면 ID `hub` → **`explore_hud`**(Route `HUB`와 이름 충돌 해소 — §2.3 표·§3.2 WF-04 행·WF-04 제목 같이) · §2.4 "훅이 없거나 실패" = Core 기본 그림 카드 + 자막 키 차례, 실패 경로 전용(Q-P4-9) · §5.9 새 블록 카드 문장 = 선택 키 `<module_id>.stage.<local_id>.new_block` 우선(Q-P4-17) · §5.12 튜토리얼이 실행 끝을 기다리는 동안 실패 패널 없음(Q-P4-16) · §9.3 L-3 UX-A07·A11이 P4부터 모듈 문장도(E-9) · §11.1 UX-H14 = P4 해당 없음(Q-P4-4) · §12.1 U-UX-09(Q-P4-8)·U-UX-20(Q-P4-9) 해소 | P4-S(Queen 배정) |
| 2026-12-08 | 0.4.9 | Queen D-079(P4-D CR-D1): §11.2 UX-A01·UX-A03 판정에 "넘겨 볼 수 없는(스크롤 아닌) 자르는 조상에 다 가려진 누를 것 = 실패"(P4-D CR-J2-2 — 쪽 넘김 영역은 예외 표) · §9.3 L-3 옛 사본·대조 시험 지움(CR-J2-1) · 모듈 키 범주는 단계 4 | Queen |
| 2026-12-08 | 0.4.10 | Queen D-085(P4-I1 CR-I1-3): §1.3 한 줄 안내 범주에 월드맵 잠금 조건 줄·탐험 HUD 카드·말풍선, NPC 대사 말풍선 범주에 `.outro.<n>`·NPC `idle`·`board_line` · §9.3 L-3 모듈 키 행(§1.3에 있는 요소만) · 대화 「다음」 단추 200×80(UX-R08 — WF-04의 176×72보다 우선). §1.3에 없는 모듈 요소(섬 이름·미션 제목·업적·학습 목표·꾸미기·성공 한마디·튜토리얼·컷신 자막·NPC 이름)의 상한 = Queen 승인(D-085) — 행 추가는 P4-I2 | Queen |
| 2026-12-09 | 0.4.11 | **Phase 4 단계 6 정본 동기화**(반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md`): **판 올림 기록**(Queen D-086 §2 표 "P4-I2 남은 요청") — §1.3 모듈 요소 **네 행**(NPC·꾸미기 이름 8/18 · 섬 이름·미션 제목·업적 이름 12/28 · 섬 소개·태그라인·학습 목표·업적·꾸미기 설명 30/64 문장 규칙 · 성공 한마디·새 블록 카드 맥락·튜토리얼 말풍선·컷신 자막 40/90 문장 규칙)·§9.3 L-3 줄은 P4-I2(커밋 `94c99fb`, Queen D-085 Q-I1-1 승인 값)가 넣었고 이 판에 기록한다 · §5.9 **안내 = 본 기록만**(Queen D-086 RB-03 — Q-R1 되돌림) · 카드·코치 = 퍼즐 화면 자식 오버레이 · 카드 선택 args `block_ids`(N-R05·N-R07) · 날아가기·NEW 리본 P6 · §5.12 코치 **키보드**(포커스·Enter/Space·Esc = 코치 닫기 — RB-01) · 건너뛰기 자리 = 안전 구역(N-I2-10) · 말풍선 자리(RB-09) · 크기·언어 바뀌면 다시(CR-I2-1) · §6.12 **키 이름 = 코드 이름**(`core.ui.reward.*`·`core.ui.mission.*`·`core.ui.banner.reward_*`·`mission_*` — Queen D-084 CR-R1, text_limits 범주 그대로) · ★★ 기준 = StarRater `rate`로 잼, 읽기 모델 없음(CR-R2) · §6.7·§6.14 소리 키 = GAME_DESIGN §10.2 이름(`block_reject`·`block_delete` — CR-R3) · §7.1·§8 **고대비 = P6**(RB-06 — 설정 숨김, UX-H13 고대비 조합 = 판정 불가 보고). §11 UX-A·UX-H 줄은 손대지 않았다(P4-FT 요청 시) | P4-FD(Queen 배정) |
| 2026-12-09 | 0.4.12 | **Phase 4 단계 6 마지막 정본 문구**(Queen D-087·D-088, 반영 P4-FD(Queen 배정) — 반영표 `docs/phase-reports/PHASE4_NOTES_FD.md` 7절): §5.12 코치 — 대상 없는 말풍선 = 편집기 열 오른쪽 아래(RB-09) · Tab 사슬(건너뛰기 먼저)·말풍선만 단계는 초점 안 옮김 · **작은 구멍**(기다리는 사건의 단추가 구멍 밖이면 밝혀 누르게 — CR-FP1·N-FP01) · §6.12 보상 주 행동 **「다음으로」**(Q-FP1) · 입력 0.5 s 지킴이·바탕 누름 = 연출 끝내기(CR-FP5 · RB-10 · N-FP03) · 별 기준 "n개까지"(CR-FP7) · §9.4 아이 말 사전 넷(스테이지 · XP · n개까지 · 다음으로 — RB-11 · CR-FH-3 · CR-FP7) + `interact` 이름 = P4 「상호작용」 유지·「손 쓰기」 사람 확인 대기(D-087) · §11.1 **UX-H13 고대비 = 미구현(P6) — 판정 불가**(CR-FT-4 · RB-06) | P4-FD(Queen 배정) |
| 2026-12-11 | 0.4.13 | **Phase 5 착수 계약**(Queen D-094·D-095 — `docs/phase-reports/PHASE5_PLAN.md` "단계 0 — 계약 목록" 2·3·4, 반영 P5-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`): §2.1 #20 월드 완료 컷신 = P5 · **새 #21 끝 화면 `ending`** · §2.2 흐름도 월드 완료 갈래 · §2.4 **"월드 완료 흐름 · 엔딩"** 표(처음 완료 1회 · 미션 대사 → 완료 컷신 → 끝 화면(마지막 월드) → 월드맵 · 건너뛰기 · 대체 카드 · 다시 보기 고르기 칸 — OD-26 · Q-P5-3) · §6.10 **2·3단계 보조 표시 계약**(팔레트 빛남 · 유령 블록 = 탭 추가와 같은 Insert) · **실패 횟수 = 시도 기록** · **함께 풀기**(3번 실패 → NPC 권유, 힌트 차례로, 정답 공개 없음 — Q-P5-4) · §6.12 월드 완료 결과의 보상 화면 줄 · **새 §6.16 안개 `fog_radius` 그리기**(Q-P5-16) · WF-09·WF-03 보충 | P5-S(Queen 배정) |
| 2026-12-12 | 0.4.14 | **Phase 5 단계 1.5 통합 수정 · Core 0.2.0**(Queen D-098 — 반영 P5-I0, 반영표 `docs/phase-reports/PHASE5_NOTES_I0.md`): §6.16 `fog_reveal`(늘 보이는 엔티티) 행 + 구현 세부 N-P01~N-P09(CR-P2) · **§6.17 새 절** 연결 표시(점선 + 화살촉 — Q-C3-2 ①) · 장치·컨베이어 켜짐 = 모양(CR-C4-7) · §6.8 실패 표 원인 변형 2(`fell_*.bridge_folded` · `goals_not_met.entity_state.keep` — CR-C3-6·CR-C4-8) · §1.3 목표 칩 `label_key`·Core NPC 이름 범주 | P5-I0 |
| 2026-12-12 | 0.4.15 | **Core PATCH 0.2.1**(Queen D-101 — 반영 P5-F1, 반영표 `docs/phase-reports/PHASE5_NOTES_F1.md`, 정본 동작을 맞춤 — 새 화면 없음): §5.2 숫자 칩 = 탭 삽입 대상(CD-2 — 칩 고르기 → 변수·계산 누름 = 칩 자리, 말풍선 위 팔레트 누름 = 닫고 넣기) · §5.5 칩 말풍선 안내 한 줄 · Tab 칩 차례 · §5.6 누르기 길 · 변수 띠 「변수 만들기」 64(CD-4) · §5.11 Enter·Tab 두 줄 · §5.12 코치 구멍 = 보이는 사각형(CD-3) · §2.4 끝 화면 글 폭(CD-5) · WF-07 미션 패널 넘김 = 머리·할 일만(보상·배우는 것 늘 보임 — CD-6 = P5-I CD-I-1) | P5-F1 |
| 2026-12-12 | 0.4.16 | **Core PATCH 0.2.2**(Queen D-103 — 반영 P5-F2, 반영표 `docs/phase-reports/PHASE5_NOTES_F2.md`): §5.2 칩 삽입 대상은 골라진 동안만(③ — 값 블록 없이 닫으면 열기 전 자리 · 문장 타일 = 그 자리 · 팔레트로 옮겨 감 = 닫기 아님) · §5.5 말풍선 Shift+Tab = 팔레트 · Delete = 알약 빼기 · §5.6 알약 키보드 빼기 · 긴 프로그램 넘김(고른 칩·넣은 블록 보이게 · 넘김 막대 24) · §5.11 머리줄 도구 Tab 정지점 · 꺼진 타일 ↑↓ · Enter = 칩 차례 첫 칩(알약 칩까지) · Shift+Tab·Esc·Delete 줄 · ↑↓ 맨 위 = 🚩 시작 발판(Q-F2-5) · 이름 고르기 칸 키(Q-F2-3 · §5.10) · 끝 화면 한 줄·"그대로 둬" 힌트·함께 풀기 마지막 줄 예문(RB-09) | P5-F2 |
| 2026-12-13 | 0.4.17 | **Phase 6 착수 계약**(Queen D-111·D-112 — `docs/phase-reports/PHASE6_PLAN.md` "단계 0 — 계약 목록" 6·7·9·11, 반영 P6-S(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_S.md`): **2.1절 "P6 새 화면 4" 표**(`character_status`·`learning_guide`·`parent_corner` = push · `break_reminder` = 모달 — 인수·입구·닫기·미룸 규칙, GameState Overlay 새 값 없음) · **6.14절** 열 "보드 사건"(SimulationEvent 16종 전부 → 소리 키) + 소리 이름을 GAME_DESIGN §10.2·코드 이름으로 하나로(`ui_press`→`ui_tap` · `step_tick`→`step` · `reset_whoosh`→`reset` · `goal_ding`→`goal` · `success_fanfare`→`success_1~3` · `oops`→`fail` · `bonk`→`bump`) + 보드 사건 소리 규칙 · **7.1절 고대비 토큰 값 표**(2D UI만 — 3D·퍼즐 안개 그대로, Q-PB-11) · 1.3절 Core 꾸미기·업적 문장 범주(`core_cos_name` 8/18 · `core_ach_name` 12/28 · `core_desc` 30/64 — `tools/development/text_limits.json`과 같은 커밋) | P6-S |
| 2026-12-13 | 0.4.18 | **Phase 6 단계 1.5 정본 동기화**(Queen D-114·D-115 — `docs/phase-reports/PHASE6_STEP15_BRIEF.md` 5절, 반영 P6-ID(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID.md`, 받아들인 다르게 한 곳만): 5.5절 칩 말풍선 자리(N-ED-03·04) · 5.6절 머리줄 접기·◀ ▶(N-ED-01·02) · 5.11절 Tab 사슬·변수 칩 Enter(N-ED-05) · 4.8절 목표 요약 양 `{amount}`(N-ED-06) · 5.9절 새 블록 반복 그림 한 장·날아가기·NEW 띠 = 그 세션만(Q-ED-2 · Q-LG-4) · 6.12절 🎬 차례·꽃가루 없음·`replay` 메서드(Q-ED-1 · Q-CS-2 · CR-ED-5) · U-UX-16 해소 · 2.1절 새 화면 표(구매 확인 상자 Q-CS-1 · 📖 등록 전 숨김 Q-LG-1 · 보호자 입구 = 2초 꾹 CR-PC-5 · 쉬어 가기 다시 놀 때 Q-PC-3) · 2.3절 모달 Backspace ≠ 뒤로(Q-CS-3) · 1.6절 읽어 주기 첫 음성(Q-AX-4) · 6.14절 `needs_switch` = 없음 소리(Q-SN-1) · 7.1절 고대비 포커스 바깥 4 px만(Q-AX-3)·패널 채움(Q-AX-2) · 7.2절·8절 색 무늬 = 문장 블록 머리·팔레트 타일(목표 칩·식 블록 없음 — Q-AX-1 · Q-ED-3) · 8절·U-UX-15 클릭 이동 = 곧게 걷기(Q-EX-3) · 10.2절 지우기 차례 꾹 → 확인(Q-PC-2) · WF-03 위 막대 아이콘만(Q-CS-4) · WF-04 클릭 이동·방울 칩·미션 시작 컷신(Q-EX-1·3·4) · WF-07 미션 시작 = 수락 → 컷신 → 스테이지(Q-EX-1) · WF-09 🎬 · WF-10 📖 · WF-11 보호자 공간(입구·한 줄 배치·약속 문장 Q-PC-4) · WF-12 키 이름·화면 안 상자·`{coins}`(CR-CS-7) · WF-13 키·그림·튜토리얼 카드·✔ 기준(Q-LG-1~4) · WF-14 §3·§5(CR-PC-6 · Q-PC-3) | P6-ID |
| 2026-12-14 | 0.4.19 | **Phase 6 단계 6 정본 동기화 2**(Queen D-116 · D-119 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절, 반영 P6-ID2(Queen 배정) — 반영표 `docs/phase-reports/PHASE6_NOTES_ID2.md`, 구현대로 받아들인 것 + 0.3.1에서 고칠 결함의 정본 꼴): 1.6절 🔊 단추 글 그대로 · 아이콘만 ■(N-AX-02) · 음성 없으면 줄 숨김(N-AX-09) · 읽는 글은 표시 꼴 · 제어 문자를 풀거나 지움(BUG-0083) · 2.1절 배움 노트 들어오는 길(CR-I0-6 · N-LG-11) · 보호자 공간 입구 = 👪 탭 단추 하나(CR-I0-5) · 지우기 조건(N-PC-06) · 쉬어 가기 세는 시간 · 미룸 · 0부터(N-PC-07·08) · 스택 밖 겹창도 기다림(BUG-0076) · 2.3절 규칙 4 업적 토스트 대기열(N-CS-08) · 규칙 6 초점 돌려주기 push(CR-I0-4 · BUG-0067) · 모달(BUG-0075) · 5.7절 되돌리기 말풍선은 다음 편집에 닫힘(CR-I0-13 · BUG-0069) · 7.1절 보통 `focus` = 바깥 3 px 링만(코드대로 — N-AX-03 · Q-D-3) · 고대비 슬라이더 테두리 · 배치 불변 · 2D 직접 색 = `BokoPalette`(N-AX-05·07 · CR-I0-8) · 9절 `core.ui.character` · `.title` · `core.ui.hub.boko_name` 몫(CR-I0-7 · Q-EX-2) · 10.2절 꾹 키보드 · 진행 원(N-PC-12·13) · WF-03 위 막대 목적지(CR-I0-6·7) · WF-04 조작 카드 클릭 걷기(N-EX-09) · ✕ · 길 안내 키보드 길(BUG-0079 — 키는 0.3.1) · NPC 리그 움직임 줄이기(N-EX-11) · 미션 끝 차례(N-EX-08) · WF-05 끝낸 스테이지 = 그 미션 다시 하기(BUG-0071) · WF-11 👪 탭(CR-I0-5) · 주 행동 없음(CR-I0-9) · 보호자 설정 · 저장 위치 · 지우기(N-PC-04·05·06·12·13) · WF-12 벗기 타일 · 보상 전용 안내 · 모음 · 3D 미리보기 · EdgePad · 날짜 꼴(N-CS-02·05·11·12·14·15·16) · WF-13 과정 도장 반말(RB-08) · 「더 알아보기」 조건(CR-I0-12) · 만나 본 생각 · 예시 그림 · 넘기는 글(N-LG-05·06·09·10·12) · WF-14 §5 쉬어 가기(N-PC-07·08 · BUG-0076) · 11.1절 UX-H12에 꾸미기 모양 셋(D-119 R-β 7절) · UX-H13 링 판정에 초점 받는 넘김 영역(BUG-0077) | P6-ID2 |
| 2026-12-18 | 0.4.20 | **Phase 6 단계 6 통합 정본 줄**(Queen D-120 — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 8절 5, 반영 P6-I1(Queen 배정) — ID2 메모 5절 "I1 확인 요청" 1 · 6 · 7, F1 R-F1-2 · Q-F1-2 · Q-F1-4, F3 Q-F3-2): 2.3절 규칙 4 실행 시작 배지 = 알리기 전에 저장, 강제 종료 뒤에도 토스트 한 번(BUG-0086) · 규칙 6 모달 몫 = 0.3.1(BUG-0075) · 4.4절 Compact 제어 바 줄임표 단계(BUG-0073) · 7.1절 `focus` 그리는 꼴 — 넘김 영역 안쪽 링 · 슬라이더 링 위젯(BUG-0074 · BUG-0077) · 8절 키보드만으로 — 탐험 HUD G · Esc(BUG-0079) · 10.1절 · UX-H10 라이선스 원문 안 웹 주소 = URL 규칙 예외 · **와이어프레임** WF-04 조작 안내 카드 ✕ = Esc · 길 안내 = G · 카드 둘째 줄 `core.ui.hub.controls_guide`(BUG-0079) · WF-13 넘기는 글 영역 안쪽 링(BUG-0077) · 블록 설명 반말 · help ≠ desc(Q-F2-2). 0.3.1 꼬리를 단 나머지 줄(1.6절 4 · 2.1절 `break_reminder` · UX-H13 · WF-05 · WF-14 5절)은 병합된 코드와 같아 그대로 | P6-I1 |
| 2026-12-19 | 0.4.21 | **Phase 6 단계 4 마감 — 보상 몸통 넘김 규칙**(Queen D-123 — P6-FL `docs/phase-reports/PHASE6_NOTES_FL.md` 7절 R-FL-1 · Q-FL-4): §6.12에 "몸통 넘김" 한 줄 — 단추 줄은 늘 보임 · 화면 · 몸통 길이가 바뀌면 다시 잼 · 넘김 끝이 누를 것을 가로지르지 않음(BUG-0092 · Core 0.3.2 구현을 정본으로). 다른 절은 그대로 | Queen |
| 2026-12-20 | 0.4.22 | **발자국 번호 모양**(Queen D-142 — 사용자 결정 "원판 없애고 반투명 숫자"): §6.3 "발자국 길" 행에 모양 — 원판 · 잉크 테두리 없이 22 px 숫자 + 종이색 테두리 4 px · 불투명도 55 %(사진 확인 뒤 70 → 55 — 사용자) · 고대비 100 %. 최소 글자 22 px(UX-R09)는 그대로. 구현 `presentation/hud/overlay_marks.gd` · 시험 `tests/unit/presentation/puzzle/test_overlay_path_numbers.gd` |
| 2026-12-21 | 0.4.23 | **발자국 번호 대비 예외**(사용자 결정 D-156 — 안 A "지금 모양 그대로", Phase 7 단계 6 R-β 2 · 반영 P7-F `docs/phase-reports/PHASE7_NOTES_F.md` 8절): §1 UX-R11 행에 예외 한 줄 · §6.3 "발자국 길" 행에 대비 예외 — 보조 흔적 표시라 보통 모드는 4.5:1 밖(사진으로 잰 숫자–칸 ≈ 2.0 ~ 3.1:1 · W1 ~ W4 · 테두리는 글자 밖 1 ~ 1.5 px 남짓) · 고대비 100 %(≈ 12.6:1)가 접근 경로. 코드 바뀜 없음 · 시험 `tests/unit/presentation/puzzle/test_overlay_path_numbers.gd`(고대비 1.0 이미 봄) | P7-F(Queen 배정) |
| 2026-12-22 | 0.4.24 | **Core 0.3.5 — 빠졌던 약속을 만듦**(사용자 D-170 "모두 만들고 내기" · Queen D-174 · D-176, 글 = `docs/phase-reports/PHASE8_NOTES_E.md` 6절 · `PHASE8_NOTES_H.md` 5절 · `PHASE8_NOTES_G.md` 5절): §6.2~§6.4 · §5.6 실행 표시([P6로 옮김] → [Core 0.3.5]) · §6.15 구름 발판 셋 · §4.3 · §4.8 보상 미리보기 · 목표 칩 누르기 · §5.2 빈 자리 띠 · §2.3 월드맵의 보코 · §7.7 두 줄 |
| 2026-12-22 | 0.4.25 | **Core 0.3.5 단계 5**(Queen D-178 · D-179 — 글 = `docs/phase-reports/PHASE8_NOTES_J.md` 4절 · `PHASE8_NOTES_K.md` 7절): §4.3 · §4.4 · §4.8 섬 이름 · 스테이지 번호 · §6.11 성공 말풍선 · 누르면 바로 보상 · §6.14 ⑤ 결과 소리(BUG-0111) · §6.15 박자 칩 64(BUG-0112) · §11.2 UX-A08 크기 · 간격 · §1.5 · §7.6 모든 단추의 그림(BUG-0113) · §7.8 글 칸(BUG-0115) · WF-03 섬 설명 · WF-04 달리기 · WF-10 · WF-14 단추 그림 |
| 2026-12-22 | 0.4.26 | **Core 0.3.5 단계 6**(Queen D-180 — 글 = `docs/phase-reports/PHASE8_NOTES_L.md` 6절 · `PHASE8_NOTES_M.md` 7절): §6.8 2번 실패한 블록 표시(BUG-0116) · 목표 미달의 반짝과 흔들림(0132) · §6.9 경고 블록과 칸(0118 · 0133) · §6.11 성공 하나 = 보상 화면 하나(0128 · 0129) · §6.12 두 번 누르는 손(0127) · §6.14 반응 표의 빠진 줄(0117 · 0119 · 0131)과 표를 읽는 시험 · §6.2 · §6.3 · §6.6 따라가기와 흐림(0120 ~ 0125) · §4.4 제어 바 그림 크기(0126) · §4.3 섬 그림 · 검토 뒤 고침 셋(D-181 — BUG-0134 ~ 0136) |
| 2026-12-22 | 0.4.27 | **경고와 「멈춤」**(Queen D-182 — 검토 R-δ4): §6.9 — 「멈춤」이면 1.2 s가 이미 지난 경고 · NPC의 말만 바로 사라지고, 아직 안 지난 것은 그 시간까지 보인다(BUG-0135 다듬음) |
| 2026-12-25 | 0.4.28 | **그림 다듬기**(사용자 요청 · Queen D-193 · D-194): 3.4절 새로(화면별 바뀐 배치) · 7.1절 토큰 5줄 · 7.5절 모서리 · 옆면 · 그림자 · 7.7절 누름과 모달 · 2.3절 토스트 자리 · 5.9절 새 블록 카드 크기 · 2.4절 자막 얼굴(3D 초상) · 7.6절 「보코」 그림 · 4.7 · 4.8 · 5.9 · 5.12 · 6.8 · 6.10 · 6.17절 퍼즐 화면(판이 카드를 비켜섬 · 새 블록 별 · 접힌 다리) · 한글은 띄어쓰기에서만 줄을 바꿈(9.1절) |
| 2026-12-26 | 0.4.29 | 8절 「키보드만으로」 행에 한 줄: 섬 화면의 단추는 초점을 받지 않는다(사용자가 찾은 BUG-0152 · Queen D-203). 배치 · 크기 · 문장은 그대로 | Queen |
| 2026-12-26 | 0.4.31 | **새 버전 알리기**(사용자 요청 · Queen D-209 · ADR-0033): 3.6절 새로 · 화면 `update` · 메인 메뉴 카드 · 보호자 공간 상자 하나 · 약속 글 「인터넷은 새 버전을 확인하고 받을 때만 써요」 | Queen |
| 2026-12-26 | 0.4.30 | **놀이 친구**(사용자 요청 · Queen D-207 · D-208 · ADR-0031): 3.5절 새로 · 화면 `profile_select` · 메인 메뉴 오른쪽 위 단추 · 보호자 공간 상자 하나 | Queen |

---

## 부록 A. REQ 추적표 (Queen QD-5 — PRD에서 담당에 UX가 있는 Must REQ 전부)

근거: `docs/_shared/review/r2/out/req_coverage.json`(PRD 담당 열에 UX가 있는 Must 67개 = 주 담당 48 + 다른 문서 주 담당·UX 몫 19). "다루는 절"은 이 문서(§)·와이어프레임(WF)·ADR-0020에서 그 REQ의 수용 기준을 설계로 다루는 곳이다. R2가 "ID 없음"으로 본 REQ-UI-904·905·906·EXEC-905·PROG-904·BRAND-001·ARCH-020(UX 몫)은 수정 라운드 1에서 해당 절 머리에 ID를 달고 내용을 보강했다(§2.1 이름 표기·§6.8·§6.9·§7 방향 등). R2-011의 "부분 반영 9건"에는 UX 담당 REQ가 없다.

| REQ | 요구(PRD 제목 요약) | 담당 | Phase | 다루는 절 |
|---|---|---|---|---|
| REQ-BRAND-003 | 브랜드명 | 주 담당 | P4 | §2.1 이름 표기 · WF-01 §1 · WF-02 |
| REQ-BRAND-004 | 한글명 | 주 담당 | P1 | §2.1 이름 표기 · §9 · WF-01 §1(`core.brand.name` 보코/BoKo) |
| REQ-BRAND-005 | 제품명 | 주 담당 | P4 | §2.1 이름 표기 · WF-01 · WF-02 |
| REQ-BRAND-008 | 한국어 슬로건 | 주 담당 | P4 | §2.1 · §9.3 L-5 · WF-01 §1 · U-UX-10 |
| REQ-BRAND-010 | 디자인 방향 ② | 주 담당 | P2 | §7.1 · §7.2 · WF-03 |
| REQ-BRAND-012 | 디자인 방향 ④ | 주 담당 | P4 | §1.2 · §7 · §11.3 · §11.4 |
| REQ-BRAND-017 | 참고 서비스 차별화 | 주 담당 | P3 | §4.9 · §5.1 · §11.1 UX-H12 |
| REQ-BRAND-901 | 무드보드 사용 규칙 | 주 담당 | 상시 | §7 방향(무드보드 사용 규칙) |
| REQ-PLAY-010 | 진행 ③ | 주 담당 | P4 | §1.6 · §4.1 · §4.8 · WF-07 |
| REQ-PLAY-011 | 진행 ④ | 주 담당 | P3 | §5.2~§5.7 · WF-06 · WF-08 §5 |
| REQ-PLAY-017 | 직관성 | 주 담당 | P4 | §1.2 · §11.3 · §11.5 |
| REQ-CHAR-014 | 카메라 | 주 담당 | P2 | §4.7 · §11.2 UX-A10 |
| REQ-BLOCK-002 | 드래그·선택 연결 | 주 담당 | P3 | §5.2 · §5.3 · ADR-0020 결정 6 · WF-06 |
| REQ-EXEC-014 | 「현재 실행 중인 블록 표시」 | 주 담당 | P3 | §6.2 |
| REQ-EXEC-015 | 「실행 순서 표시」 | 주 담당 | P3 | §6.3 |
| REQ-UI-001 | 화면 「Main Menu」 | 주 담당 | P4 | §2.1 · WF-02 |
| REQ-UI-002 | 화면 「World Selection」(Phase 4 목표 「… | 주 담당 | P4 | §2.1 · WF-03 |
| REQ-UI-003 | 화면 「Stage Selection」(Phase 4 목표 「… | 주 담당 | P4 | §2.1 · WF-05 |
| REQ-UI-004 | 화면 「Coding Editor」 | 주 담당 | P3 | §4 · §5 · §6 · WF-06 · ADR-0020 |
| REQ-UI-005 | 화면 「Mission Panel」 | 주 담당 | P4 | §2.1 · WF-07 |
| REQ-UI-006 | 화면 「Character Status」 | 주 담당 | P6 (추정) | §2.1 · WF-12 |
| REQ-UI-007 | 화면 「Reward Screen」 | 주 담당 | P4 | §6.12 · WF-09 |
| REQ-UI-008 | 화면 「Settings」 | 주 담당 | P4 (추정) | §2.1 · WF-11 §1 |
| REQ-UI-009 | 화면 「Pause Menu」 | 주 담당 | P4 (추정) | §2.1 · §6.13 · WF-10 |
| REQ-UI-010 | 화면 「Learning Guide」 | 주 담당 | P6 (추정) | §5.9 · WF-13 |
| REQ-UI-011 | UX 원칙 「어린이가 직관적으로 사용할 수 있는 인터페이스」 | 주 담당 | P4 | §1.2 UX-R01~R04 · §11.1 UX-H03 · §11.3 |
| REQ-UI-012 | UX 원칙 「큰 버튼과 명확한 아이콘」 | 주 담당 | P4 | §1.2 UX-R05~R08 · §7.5 · §11.2 UX-A01·A02 |
| REQ-UI-013 | UX 원칙 「읽기 쉬운 폰트」 | 주 담당 | P4 | §1.2 UX-R09~R11 · §7.4 · §11.2 UX-A04 |
| REQ-UI-014 | UX 원칙 「과도한 텍스트 최소화」 | 주 담당 | P4 | §1.2 UX-R12·R13 · §1.3 · §9.3 L-3 · §11.2 UX-A07 |
| REQ-UI-015 | UX 원칙 「시각적인 피드백」 | 주 담당 | P4 | §1.2 UX-R14~R16 · §6.14 · §11.2 UX-A09 |
| REQ-UI-016 | UX 원칙 「부드러운 애니메이션」(Phase 6 목표 「애니… | 주 담당 | P6 | §1.2 UX-R17~R20 · §7.7 |
| REQ-UI-017 | UX 원칙 「명확한 성공/실패 표시」 | 주 담당 | P4 | §1.2 UX-R21·R22 · §6.8 · §6.11 · §7.3 |
| REQ-UI-019 | 하단 제어 버튼 | 주 담당 | P3 | §4.1 · §4.8 · §6.1 · WF-06 |
| REQ-UI-020 | 해상도·비율 대응 | 주 담당 | P4 | §4.2~§4.5 · §11.2 UX-A03 |
| REQ-UI-021 | 비가림 | 주 담당 | P3 | §4.6 · §11.2 UX-A08 · ADR-0020 |
| REQ-UI-022 | UI 개선 | 주 담당 | P6 | §11.5 |
| REQ-UI-901 | 입력 방식 | 주 담당 | P3 | §1.2 UX-R05 · §8 · §5.11 |
| REQ-UI-902 | 해상도 기준 | 주 담당 | P1 | §4.2 · §8 |
| REQ-UI-903 | 폰트 | 주 담당 | P1 | §7.4 · §11.2 UX-A11 · U-UX-01 |
| REQ-UI-904 | 문구 톤 | 주 담당 | P4 | §1.3 · §1.4 · §6.7~§6.9 · §7.3 · §9.4 |
| REQ-UI-905 | UI 배율 자동 | 주 담당 | P3 | §4.2 · §4.4 · §8 · ADR-0020 결정 3 · WF-11 |
| REQ-UI-906 | 퍼즐 화면 3D 뷰 = 자기 사각형 안의 SubViewport | 주 담당 | P3 | §4.6 · ADR-0020 결정 4 |
| REQ-L10N-001 | 초기 지원 언어 「한국어」. 최종 조건 「한국어/영어 지원」 | 주 담당 | P1 | §9 · §9.3 L-2 |
| REQ-L10N-002 | 초기 지원 언어 「영어」 | 주 담당 | P1 | §9 · §9.3 L-2 |
| REQ-L10N-003 | 하드코딩 금지 | 주 담당 | P1 | §9.2 · §9.3 L-1(범위 = ADR-0008 결정 6)·L-4 |
| REQ-L10N-005 | 언어 전환 | 주 담당 | P1 | §9.2 · §9.3 L-5 · WF-01 · WF-11 |
| REQ-PROC-010 | Phase 0 산출물 「UI_UX_SPEC.md」(목표 「U… | 주 담당 | P0 | 문서 전체 · §3(와이어프레임 14개) |
| REQ-SAFE-903 | 계정 없음 | 주 담당 | 상시 | §2.1 · §10.1 |
| REQ-BRAND-001 | 프로젝트명 | UX 몫(주 ARC) | 상시 | §2.1 이름 표기 · §9.3 L-1 · WF-01 |
| REQ-BRAND-007 | 핵심 메시지 | UX 몫(주 GD) | P4 | §2.1 · WF-01 §1 · WF-02 |
| REQ-BRAND-016 | 복제 금지 | UX 몫(주 GD) | 상시 | §4.9 · §7.6 · §11.1 UX-H12 |
| REQ-PLAY-006 | 부모 동반 | UX 몫(주 GD) | P6 | §10.4 · WF-10(어른과 함께) · WF-11 §2 · WF-13 |
| REQ-PLAY-021 | 사운드 | UX 몫(주 GD) | P6 | §6.14(소리 키) · §8 소리 없이 · WF-11 🔊 |
| REQ-MODE-902 | 퍼즐 모드(Puzzle Mode) | UX 몫(주 GD) | P3 | §2.3 입력 문맥 · §4 · WF-06 §4 |
| REQ-BLOCK-001 | 독자 블록 시스템 | UX 몫(주 CE) | P3 | §5.1 · §7.2 |
| REQ-BLOCK-030 | 블록 속성 「아이콘」 | UX 몫(주 CE) | P3 | §5.1 · §7.2 · §7.6 |
| REQ-BLOCK-040 | 「BlockEditor」 | UX 몫(주 CE) | P3 | §5 원칙 · §5.13 |
| REQ-EXEC-016 | 「잘못된 명령 안내」 | UX 몫(주 CE) | P3 | §6.7 · §6.8 · WF-08 §2 |
| REQ-EXEC-018 | 고쳐서 다시 실행 | UX 몫(주 CE) | P3 | §6.3 · §6.6 |
| REQ-EXEC-905 | 경고와 종료 실패 구분 | UX 몫(주 CE) | P3 | §6.8 · §6.9 · WF-08 §2 |
| REQ-PROG-017 | 실패 압박 완화 | UX 몫(주 GD) | P4 | §1.4 · §6.8 · §10.1 · WF-08 |
| REQ-PROG-021 | 튜토리얼 | UX 몫(주 GD) | P6 | §2.4 · §5.12 · WF-01 · WF-08 §3 · WF-13 |
| REQ-PROG-904 | 실패 압박 완화 원칙 | UX 몫(주 GD) | P4 | §1.4 · §6.8 · §6.10 · §10.1 |
| REQ-ARCH-020 | Core 「UIManager」 | UX 몫(주 ARC) | P3 (추정) | §2.3 · §4.2 |
| REQ-TEST-026 | 「다양한 해상도 테스트」 | UX 몫(주 TP) | P7 | §4.5 · §11.2 UX-A03 · §11.5 |
| REQ-PROC-144 | P4 게이트 「UI/UX 검증」 | UX 몫(주 TP) | P4 | §11 · §11.5 |
| REQ-PROC-163 | P6 게이트 「UX 검증」 | UX 몫(주 TP) | P6 | §11 · §11.5 |
