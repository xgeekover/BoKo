# BoKo 결함 기록부 — 목록 (TEST_PLAN §8.4)

| 항목 | 내용 |
|---|---|
| 만든 때 | 2026-12-13 · Phase 6 단계 0(P6-S(Queen 배정) — Queen D-111, 계획 `docs/phase-reports/PHASE6_PLAN.md` 단계 0 목록 13 · 조사 Q-PA-4) |
| 모은 곳 | `docs/phase-reports/PHASE4_REPORT.md` 4·5·9절 · `PHASE4_REVIEW.md`(R-α RA-01~09 · R-β RB-01~15) · `PHASE4_STEP6_BRIEF.md`(처리) · `PHASE5_REPORT.md` 4·5·9절 · `PHASE5_REVIEW.md`(R-α RA-01~08 · R-β RB-01~09) · `PHASE5_NOTES_D.md`(CD-1~CD-4) · `PHASE5_NOTES_F2.md`(0.2.2 처리) |
| 심각도 | TEST_PLAN §8.2(상·중·하). **이 표의 심각도는 모두 "(추정)"이다** — 사람이 매기지 않았다. 처음 검토자가 붙인 꼬리표(important · nit · pre_existing)를 바탕으로 P6-S가 §8.2 기준에 맞춰 읽었다. Queen·사용자가 고치면 이 표를 고친다. 독자 IP·말맛처럼 사람만 판단할 수 있는 줄은 "미정" |
| 판정 몫(REQ-PROC-163 ③ "'상' 문제 0 — P4에서 넘어온 것 100 % 해결") | **자동 몫**: 아래 표에서 열린(열림 · 분석됨) '상'(추정) = **0**(BUG-0096 — Phase 7 P7-R이 찾아 같은 단계에서 고침 · `수정됨`, D-140 · D-141 — 검증됨은 Phase 7 게이트 뒤 · 4절 셈). **사람 몫 = 미정 — 사람 리뷰 없음**(작성자 아닌 사람의 리뷰·플레이가 없어 사람이 찾을 '상'은 아직 모른다 — PHASE4_REPORT 9절 · PHASE5_REPORT 9절). 사람 몫 없이 ③을 "통과"로 쓰지 않는다 |

## 1. 이 표의 규칙

- **옛 결함(P4·P5)은 파일 없이 이 표 한 줄**이다. 번호 `BUG-0001`~`BUG-0063`은 여기서 정했고 다시 쓰지 않는다(TEST_PLAN §8.1 "번호 재사용 금지"). 새 결함은 `BUG-0064`부터 `docs/quality/defects/BUG-NNNN.md` 파일(§8.1 꼴)을 만들고 이 표에 한 줄을 더한다.
- **왜 옛 결함은 파일이 없나**: CI 판정기 `tools/ci/check_required_tests.py` R5는 이 폴더의 `BUG-NNNN.md` 파일에서 상태가 `수정됨`·`검증됨`·`닫힘`이면 `## @test-id BUG-NNNN` 태그가 붙은 통과 시험을 요구한다. 옛 결함의 회귀 시험은 계획 ID(예: ES-T13)나 시험 이름으로 붙어 있고 BUG 태그가 없다. 단계 0은 시험 파일을 고치지 않는다 → 고친 결함을 파일로 만들면 CI가 FAIL한다. 옛 결함을 파일로 옮기려면 회귀 시험에 BUG 태그를 더하는 일(시험 소유 작업자)이 먼저다 — 변경 요청(`docs/phase-reports/PHASE6_NOTES_S.md`).
- 상태 낱말은 §8.1과 같다(`열림` → `분석됨` → `수정됨` → `검증됨` → `닫힘` / `보류` / `중복`). 이 표에서 **`검증됨`** = 고친 뒤 그 Phase 게이트 CI 전체가 통과했다는 뜻이다(PHASE4·5 보고서 게이트 run). **`열림(사람)`** = 사람만 판정할 수 있어 사람 확인을 기다린다.
- "결함 아님"으로 판정된 것도 지우지 않고 남긴다(왜 아닌지 한 줄).
- 회귀 시험 칸은 처리 근거 문서를 가리킨다. 시험 함수 이름은 그 문서에 있다.

## 2. Phase 4 (Core 0.1.x — W1)

| ID | 출처 | 한 줄 | 심각도 | 상태 | 처리 | 근거 |
|---|---|---|---|---|---|---|
| BUG-0001 | R-α RA-01 | `.remap` 옆 파일로 텍스트 검사 우회 — 검사한 파일과 실제로 로드되는 파일이 달라 임의 스크립트 실행(실측) | 상(추정 — 보안 검사 우회) | 검증됨 | P4-FS: 모듈 원본 트리의 `.remap`·숨김·링크 파일 거부(대소문자·숨김 폴더 변형까지) | PHASE4_REPORT 5절 · NOTES_FS |
| BUG-0002 | R-α RA-09 | 검증기 인벤토리가 숨김 파일·폴더를 경고 없이 건너뜀(BUG-0001의 바탕) | 상(추정 — BUG-0001과 한 묶음) | 검증됨 | P4-FS(같은 고침) | 같음 |
| BUG-0003 | R-α RA-02 | 멤버 변수 초기화식이 생성 때 훅 코드를 돌림 — 시간·오류 관문 밖(1.84 s 멈춤 실측) | 상(추정 — 멈춤 · 관문 밖 실행) | 검증됨 | P4-FS: 멤버 초기화식 = 상수만 + 생성도 계측 안 | PHASE4_REPORT 5절 |
| BUG-0004 | R-α RA-03 | 내보낸 빌드에 훅 원문이 없어 W1 오프닝 컷신 훅이 늘 대체 카드 | 중(추정) | 검증됨 | 입구 검사를 진입 씬 로드 앞으로 · 내보낸 릴리스 빌드 오프닝 훅 실제 실행 PASS | 같음 |
| BUG-0005 | R-α RA-04 | PENDING 건너뛰기 갈래가 남아 화면 회귀가 녹색으로 지나갈 수 있음 · 판정기가 안 봄 | 상(추정 — 거짓 통과) | 검증됨 | P4-FT: 판정기 V12(로그에 PENDING이 있으면 FAIL) | 같음 |
| BUG-0006 | R-α RA-05 | 지수 증가 문자열이 정적 검사(S-4)를 통과 — 메모리 고갈 종료 가능 | 중(추정 — builtin 신뢰 범위 안) | 보류 | 알려진 한계로 기록(MODULE_SYSTEM §6.4 표 — P4 단계 6 Queen 처리. 사용자 승인 기록은 찾지 못함) | PHASE4_STEP6_BRIEF 표 |
| BUG-0007 | R-α RA-06 | 허브 입구 probe의 "로드 전 관문"이 실제로는 로드 뒤 | 하(추정) | 검증됨 | SceneManager 순서 고침 | 같음 |
| BUG-0008 | R-α RA-07 | IT-SM·RW 일부가 W1 대역으로 돎(실제 W1 대조 어긋남 0) | 하(추정) | 검증됨 | P4-FT: 실제 W1 모듈로 | 같음 |
| BUG-0009 | R-α RA-08 | 잠긴 미션이 스테이지 완료로 바로 진행됨(DATA_MODEL §8.3 상태 기계 건너뜀) | 중(추정) | 검증됨 | P4-FH: MissionService 고침 + 시험 | 같음 |
| BUG-0010 | R-β RB-01 | 코치 마크를 키보드로 닫을 수 없음(키보드 덫) | 상(추정 — 키보드만 쓰면 진행 막힘) | 검증됨 | P4-FP: 키보드 길·Esc | PHASE4_REPORT 5절 |
| BUG-0011 | R-β RB-02 | 첫 말풍선 「⏭ 건너뛰기」 무동작 | 중(추정) | 검증됨 | P4 단계 6 | 같음 |
| BUG-0012 | R-β RB-03 | 월드맵에서 바로 들어간 섬의 퍼즐에 안내 없음(Q-R1 전제 틀림) | 중(추정) | 검증됨 | Q-R1 되돌림(안내 = 본 기록만) | 같음 |
| BUG-0013 | R-β RB-04 | "클릭 말하기"인데 클릭으로 말을 못 걺 | 중(추정) | 검증됨 | P4-FH: 클릭 말하기 | 같음 |
| BUG-0014 | R-β RB-05 | 자동 대리 점검이 새 화면을 빈 상태로만 잼 | 상(추정 — 거짓 통과) | 검증됨 | 실제 W1 데이터로 순회 | 같음 |
| BUG-0015 | R-β RB-06(셈 몫) | 고대비가 없는데 대리 점검이 "통과"로 셈 | 상(추정 — 거짓 통과) | 검증됨 | "미구현 — 판정 불가"로 보고(UI_UX_SPEC §7.1) | 같음 |
| BUG-0016 | R-β RB-06(기능 몫) | 고대비 모드 없음(설정 숨김) | 중(추정) | 검증됨 | **P6-AX** `6001322` — 고대비 토큰(`HC_*` — UI_UX_SPEC v0.4.17 §7.1) · 테마 `ThemeOptions.high_contrast` · UIManager 적용 · 설정 문구 ko/en · 시험 `tests/unit/presentation/ui/test_high_contrast_theme.gd` · `검증됨` = 게이트 `yarq`(D-124) · 실제 그림(고대비 × 큰 글자 × xx × Compact)은 사람 확인(PHASE6_REPORT 9절 10) | PHASE6_NOTES_AX |
| BUG-0017 | R-β RB-07 | 섬이 둘 이상이면 Tab으로 고른 섬의 「스테이지」·「이야기 보기」에 못 감 | 중(추정) | 검증됨 | P4-FH | PHASE4_STEP6_BRIEF |
| BUG-0018 | R-β RB-08 | 비활성 「시작!」에 초점이 없어 Tab 무동작 | 하(추정) | 검증됨 | P4-FH | 같음 |
| BUG-0019 | R-β RB-09 | 코치 말풍선이 첫 실행 중 보드·프로그램 가운데를 가림 | 중(추정) | 검증됨 | 자리 옮김 | 같음 |
| BUG-0020 | R-β RB-10 | 보상 화면 Enter·Space에 0.5 s 지킴이 없음 | 하(추정) | 검증됨 | P4 단계 6 | 같음 |
| BUG-0021 | R-β RB-11 | 아이 말 사전과 용어 어긋남 | 하(추정) | 검증됨 | 용어 맞춤 | 같음 |
| BUG-0022 | R-β RB-12 | 허브 길 안내가 장애물·물 위로 직선 점선 | 하(추정) | 검증됨 | **P6-EX**(PHASE6_PLAN 단계 1b "길 안내 곡선" — `presentation/explore/guide_path.gd`, PHASE6_NOTES_EX C·CR-EX-4) · 그림은 사람 확인 · `검증됨` = 게이트 `yarq`(D-124) | 같음 |
| BUG-0023 | R-β RB-13 | AUTO-P4-01이 P4 화면을 지나지 않고 내용도 못 봄 | 중(추정 — 판별력) | 검증됨 | P4-I2: 214걸음 + 값 대조 | PHASE4_REPORT 4절 |
| BUG-0024 | R-β RB-14 | 독자 IP — 보석·스위치·떠 있는 섬·작은 로봇 조합 | 미정 | 열림(사람) | 보석 차별 요소 구현(P4 단계 6) · UX-H12 사람 대조 대기 | PHASE4_REPORT 9절 5 |
| BUG-0025 | R-β RB-15 | 독자 IP — 그 밖 화면 구도(unverified) | 미정 | 열림(사람) | 사람 대조 대기 | 같음 |
| BUG-0026 | AUTO-P4-01 값 대조 | 보상 화면 코인 칸에 XP 값 | 중(추정) | 검증됨 | P4 단계 4·6 | PHASE4_REPORT 4절 |
| BUG-0027 | AUTO-P4-01 값 대조 | 「다음」이 같은 퍼즐로 감 | 중(추정) | 검증됨 | 같음 | 같음 |
| BUG-0028 | 통합(단계 3 → 4) | 성공 배너 지연 타이머가 화면이 사라져도 남음(LK-T02 객체 수) | 중(추정 — 누수) | 검증됨 | 단계 6: 화면 Timer로(예열 지움) | PHASE4_REPORT 5절 · TEST_PLAN LK-T02 |
| BUG-0029 | 시연 그림 관찰 1 | 보상 제목 줄 "해냈어! 첫 걸음 레벨 2!"가 한 줄에 붙어 읽힘 | 하(추정) | 열림(사람) | 사람 확인(문구) | PHASE4_REPORT 9절 6 |
| BUG-0030 | UX-A10 보고 줄 | Compact s11(`iso_low`) 칸 깊이 31.2 px(하한 32) — 보석·화살표가 읽히는지 | 하(추정) | 열림(사람) | 사람 눈 확인 | PHASE4_REPORT 9절 7 |

## 3. Phase 5 (Core 0.2.0 → 0.2.2 — W2~W4)

| ID | 출처 | 한 줄 | 심각도 | 상태 | 처리 | 근거 |
|---|---|---|---|---|---|---|
| BUG-0031 | 대리 점검 CD-1 | 프리셋 변수가 프로그램에 없어 변수 타일 꺼짐 — W4 s05에서 GUI로 진행 못 함 | 상(추정 — 진행 막힘) | 검증됨 | Core 0.2.1(D-101) | PHASE5_NOTES_D · PHASE5_REPORT 5절 |
| BUG-0032 | 대리 점검 CD-2 | 칩 자리에 변수 넣기 = 끌기뿐 | 중(추정) | 검증됨 | Core 0.2.1 · 0.2.2 정리 | 같음 |
| BUG-0033 | 대리 점검 CD-3 | 튜토리얼 코치 구멍이 화면 밖 타일 — W2 s01에서 멈춤 | 상(추정 — 진행 막힘) | 검증됨 | Core 0.2.1 | 같음 |
| BUG-0034 | 대리 점검 CD-4 | 「변수 만들기」 버튼 크기 규칙 어긋남 | 중(추정) | 검증됨 | Core 0.2.1 | 같음 |
| BUG-0035 | 창 모드 CI CD-5 | 끝 화면 의사 로케일·큰 글자에서 넘침(UX-A03 33건) | 중(추정) | 검증됨 | Core 0.2.1 | PHASE5_REPORT 5절 |
| BUG-0036 | 4월드 UX-A08 CD-6(= CD-I-1) | 미션 패널 보상 줄 | 중(추정) | 검증됨 | Core 0.2.1(D-102 Q-I-3) | 같음 |
| BUG-0037 | main CI CD-7 | 끝 화면 별 Tween 시간 경쟁(가끔 실패 — TEST_PLAN RG-5) | 중(추정) | 검증됨 | Core 0.2.1 + 결정적 시험 | 같음 |
| BUG-0038 | R-α RA-01 | W4 s04·s08·s09·s10·s11이 그 개념 없이 풀림 | 중(추정 — 학습 목표) | 검증됨 | G-1′ `8a2bee0` — 9 스테이지 팔레트·한도만 좁힘(D-104) | PHASE5_REPORT 5절 |
| BUG-0039 | R-α RA-02 | "월드 추가에 Core 변경 불필요" 문구가 사실과 다름 | 중(추정 — 보고 정직성) | 검증됨 | 보고서 2.2절 · `minimum_core_version` | 같음 |
| BUG-0040 | R-α RA-03 | CD-2가 W1 편집 동작을 바꿨는데 보고 안 됨 | 중(추정) | 검증됨 | Core 0.2.2 칩 수명 · CHANGELOG 바로잡음 | 같음 · NOTES_F2 |
| BUG-0041 | R-α RA-04 | G-1 도구가 병합 커밋 안 Core 변경(evil merge)을 못 봄 | 상(추정 — 거짓 통과) | 검증됨 | 도구 두 점 + first-parent(D-105) | 같음 |
| BUG-0042 | R-α RA-05 | CD-7 시험 판별 범위가 좁음 | 하(추정) | 검증됨 | Core 0.2.2 | 같음 |
| BUG-0043 | R-α RA-06 | 보상 화면 건너뛰기가 별 pop을 멈추지 않음 | 하(추정) | 검증됨 | Core 0.2.2 | 같음 |
| BUG-0044 | R-α RA-07 | "기존 결함" 분류 문구 | 하(추정 — 문서) | 검증됨 | CHANGELOG `[0.2.1]` 바로잡음 줄(0.2.2 때) | NOTES_F2 |
| BUG-0045 | R-α RA-08 | 런타임 검증기에 심볼릭 링크 관문 없음(외부 모듈) | 중(추정) | 검증됨 | Core 0.2.2 | PHASE5_REPORT 5절 |
| BUG-0046 | R-β RB-01 | W4 s07·s12를 키보드만으로 못 풂(「변수 만들기」 키보드 길 없음) | 상(추정 — 진행 막힘) | 검증됨 | Core 0.2.2 · `w4_kbd` 287/287 | 같음 · PHASE5_REPORT 4.1절 |
| BUG-0047 | R-β RB-02 | 키보드로 식 블록(알약)을 고르거나 뺄 수 없음 | 중(추정) | 검증됨 | Core 0.2.2 | 같음 |
| BUG-0048 | R-β RB-03 | 월드맵 카드 별 글 변이가 모든 자동 점검을 지남 | 중(추정 — 판별력) | 검증됨 | P5-I2 시험 | 같음 |
| BUG-0049 | R-β RB-04 | 끝 화면 "끝낸 섬 n / m" 변이를 10분 시나리오만 잡음 | 하(추정) | 검증됨 | P5-I2 시험 | 같음 |
| BUG-0050 | R-β RB-05 | 살아남은 작은 변이 넷 | 하(추정) | 검증됨 | P5-I2 시험 | 같음 |
| BUG-0051 | R-β RB-06 | Compact W4 s12 칩 다수가 화면 밖 · 넘김이 가는 막대뿐 | 중(추정) | 검증됨 | Core 0.2.2 넘김 · 마우스 체감은 사람 확인(9절 6) | 같음 |
| BUG-0052 | R-β RB-07 | 0.2.1이 W1 탭 넣기 자리도 바꿈 | 하(추정) | 열림(사람) | 체감 = 사람 확인(9절 5) | PHASE5_REPORT 9절 |
| BUG-0053 | R-β RB-08 | 독자 IP — 숲섬·별항구 보드 조합 · 버섯 쌍둥이 · W2 s05 장치 | 미정 | 열림(사람) | 0.2.2가 포리·소리 갓만 바꿈 · 나머지 사람 대조(9절 1) | 같음 |
| BUG-0054 | R-β RB-09 | 문구 톤(편집기에 없는 "←" · 해요체 · en 문법 등) | 하(추정) | 검증됨 | Core 0.2.2 · 모듈 문장 | 같음 |
| BUG-0055 | 창 모드 대리 점검 | `all_worlds` 2번 중 1번 `w1_s06_run` 별 0 — 대본 밖 입력이 보상을 닫음 | 중(추정 — 도구가 가끔 실패) · **제품 결함 아님**(D-107) | 검증됨 | 대본 입력 표식 · 표식 없는 입력 기록 · headless 재현 시험 `tests/integration/ui/test_reward_focus_loss.gd` | PHASE5_REPORT 4.5절 |
| BUG-0056 | W2 화면 순회 | 주 모니터 1920×1080이면 큰 해상도 3종이 줄어 FAIL | **결함 아님**(실행 조건 — 2560×1440 이상 주 모니터) | 닫힘 | 실행 조건으로 기록 | PHASE5_REPORT 4.2절 |
| BUG-0057 | 대리 점검 한계 N-RF-01 | 눌린 채 묻는 이동 키 · 실행 중 포커스 잃음 자동 멈춤은 막지 않음 | 하(추정) | 보류 | 대리 점검 한계로 기록(D-107) | 같음 4.5절 |
| BUG-0058 | 4.5절 참고 | Backspace도 `ui_back`이라 보상 화면에서 Esc처럼 닫음 | 하(추정) | 검증됨 | **P6-CS** N-CS-09(Q-PB-13 · Q-CS-3 — D-115): 맨 위가 모달이면 Backspace로 온 `ui_back`을 버림(`presentation/ui/ui_manager.gd` `_on_action` — 보상 화면 = 모달 `&"reward"`) · Esc는 그대로 뒤로 · 시험 `tests/integration/ui/test_character_status_keys.gd` `test_backspace_is_not_back_on_a_modal_but_still_back_on_a_screen`(확인 상자 모달로 잼 — **보상 화면 전용 키 시험은 없음**) · `검증됨` = 게이트 `yarq`(D-124) · Queen 코드 대조 | PHASE5_REPORT 4.5절 · PHASE6_NOTES_CS N-CS-09 |
| BUG-0059 | 시연 그림 ③ | en 허브 안내 "Find a friend with !" — 낱말이 빠진 듯 읽힘(Core 문장) | 하(추정) | 검증됨 | **P6-EX**(PHASE6_PLAN 단계 1b "en 허브 문장" — `core.ui.hub.find_npc` "Find a friend with a ! above", PHASE6_NOTES_EX N-EX-13) · 말맛은 사람 확인(9절 3) · `검증됨` = 게이트 `yarq`(D-124) | PHASE5_REPORT 4.3절 · 9절 3 |
| BUG-0060 | 시연 그림 ④ | 숲섬 허브 큰 버섯 소품(붉은 갓 흰 점) — 독자 IP | 미정 | 열림(사람) | 모듈 수정 = G-1′ 몫(사람 대조 뒤) | 같음 9절 1 |
| BUG-0061 | 개념 필수성 5.1절 | W4 s12(엔딩 도전)가 함수·논리 없이 10블록 ★2로 풀림 | 중(추정 — 학습 목표) | 검증됨 | **P6-C 모듈 G-1′** `fb9f0ff`(s12 다시 만들기 — 덫 스위치 · 손 · 만약 한도 · par · 기준 해답, D-117): 옛 반례 가족(10블록 ★2 등)을 같은 도구가 새 s12에서 못 찾음 · 개념 필수성 = "필수(확인 범위)"(전수 ≤ 3 · 맨 위 문장 ≤ 4 · 변수 가족 — 그 밖은 주장 안 함) · `검증됨` = 게이트 `yarq`(D-124)(S1 44/44) | PHASE5_REPORT 5.1절 · PHASE6_NOTES_C 1 · 2절 |
| BUG-0062 | 사람 확인 9절 4 | 「연료」 낱말 — 미리 만든 변수와 연료 자원이 같은 낱말 | 미정 | 열림(사람) | 아이 확인 대기 | PHASE5_REPORT 9절 4 |
| BUG-0063 | 측정 4.4절 | 제품이 `module.discover_ms` 로그를 내지 않음(벤치가 재현 값으로 잼) | 하(추정) | 검증됨 | **P6-PR**(PHASE6_PLAN 단계 1a "`module.discover_ms` 로그 한 줄" — MODULE_SYSTEM v0.7.16 §11.1 · D-106 · `ModuleService.discover_all` `perf` INFO) · `검증됨` = 게이트 `yarq`(D-124) | PHASE5_REPORT 4.4절 |

## 4. 셈 (2026-12-19 — 표에서 스크립트 없이 셈, 표를 고치면 같이 고친다 · P6-I0 단계 1.5 · Queen 단계 3(D-118) · P6-ID2 단계 6(D-119 — BUG-0075~0087 더함) · P6-I1 단계 6 통합(D-120 — BUG-0070~0087 수정됨) · Queen 단계 4(D-122 — BUG-0089~0092 더함 · 0064 하 · 분석됨) · P6-FL(BUG-0091 · 0092 수정됨 · 0092 중 → 하) · Queen(D-123 — BUG-0093 더함) · Queen(D-131 — BUG-0094 더함) · Queen(D-132 — BUG-0095 더함) · Queen(D-137 — P7-O1 · O2 · O3 병합: BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0095 수정됨) · Queen(D-138 — P7-LK 병합: BUG-0094 수정됨) · Queen(D-140 — BUG-0096 더함 · 상(추정)) · Queen(D-141 — P7-R 병합: BUG-0096 수정됨) · Queen(D-143 — BUG-0097 더함 · BUG-0089 분석됨으로 되돌림) · Queen(D-146 — P7-I1 병합: BUG-0089 · 0097 수정됨) · Queen(D-124 — Phase 6 게이트 `20261219T064745Z-f4182ea-yarq` PASS 뒤 `수정됨` 28 + 낡은 줄 3(BUG-0016 · 0058 · 0061) → `검증됨`) 다시 셈 · Queen D-152(BUG-0098 · 0099 더함 · 0089 좁힘) · Queen D-153(BUG-0100 · 0101 더함 · 0099 중으로) · Queen D-157(BUG-0102 더함) · Queen D-162(Phase 7 게이트 `20261221T122439Z-0918939-hvvs` PASS 뒤 `수정됨` 12 → `검증됨`: BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0094 · 0095 · 0096 · 0097 · 0099 · 0100 · 0101) · Queen D-170(BUG-0103 · 0104 더함) · Queen D-172(BUG-0105~0107 더함) · Queen D-174(BUG-0108~0110 더함) · Queen D-178(BUG-0111~0113 더함) · Queen D-179(BUG-0111~0113 수정됨 · 0114 · 0115 더함) · Queen D-180(BUG-0116~0133 더함 — 모두 수정됨) · Queen D-181(BUG-0134~0136 수정됨 · 0137~0139 v1.1 더함) · Queen D-182(BUG-0140 수정됨 더함) · Queen D-183(Phase 8 게이트 `20261222T133422Z-a5651f6-4crr` PASS 뒤 `수정됨` 35 → `검증됨`: BUG-0103 ~ 0136 · 0140) · Queen D-184(BUG-0141 수정됨 더함))

| | 상(추정) | 중(추정) | 하(추정) | 미정 | 결함 아님 |
|---|---|---|---|---|---|
| 모두 152 (2026-12-26 — BUG-0143 ~ 0152 열 더함: 상 1 · 중 7 · 하 2) | 14 | 73 | 59 | 5 | 1(BUG-0056) |
| 그중 `검증됨`·`닫힘`이 아닌 것 15 | **0**(열린 '상' 0) | 1(BUG-0006 보류) | 9(BUG-0029 · 0030 · 0052 열림(사람) · 0057 보류 · 0098 분석됨 — P7-F(D-159) · v1.1 · 0102 열림 — D-157 · v1.1 · 0137 · 0138 · 0139 분석됨 — v1.1(D-181)) | 5(BUG-0024 · 0025 · 0053 · 0060 · 0062 — 열림(사람)) | — |

- **163 ③ 자동 몫**(Phase 6 게이트 때): 열린 '상'(추정) **0**. (2026-12-20 — Phase 7에서 BUG-0096 상(추정)이 새로 생김 · Phase 7 게이트 전에 고친다, D-140) Phase 6 게이트 run `20261219T064745Z-f4182ea-yarq`(커밋 `f4182ea` · Core 0.3.2 · PASS failed_checks=0 · R5 BUG 25건 ok — D-124) 뒤 `수정됨`이던 28건(상 BUG-0065 · 중 0066 · 0067 · 0071 · 0072 · 0074~0077 · 0079 · 0081~0085 · 하 0022 · 0059 · 0063 · 0068 · 0069 · 0070 · 0073 · 0078 · 0080 · 0086 · 0087 · 0091 · 0092)과 P6에서 고쳤는데 상태가 낡아 있던 3건(BUG-0016 고대비 — P6-AX · 0058 모달 Backspace — P6-CS · 0061 W4 s12 — P6-C G-1′)을 `검증됨`으로 바꿨다. 창 확인 · 실기기 · 사람 확인 몫(BUG-0016 그림 · 0022 그림 · 0059 말맛 · 0072 창 `p6_full_kbd` · 0077 그림 · 0083 실기기)은 각 줄에 그대로 남긴다 — `검증됨`은 자동 게이트 몫이다. 남은 열린 것 = Phase 7 몫 BUG-0064 · 0088 · 0089 · 0090 · 0093 · 보류 0006 · 0057 · 사람 대기 0029 · 0030 · 0052 · 미정 5. P4에서 넘어온 '상'(추정) 7건(BUG-0001 · 0002 · 0003 · 0005 · 0010 · 0014 · 0015)은 모두 `검증됨`. P5 '상'(추정) 4건(BUG-0031 · 0033 · 0041 · 0046)도 모두 `검증됨`.
- **163 ③ 사람 몫: 미정 — 사람 리뷰 없음.** 위 "미정" 5건과 PHASE4·5 보고서 9절 사람 확인이 남아 있다. 사람이 심각도를 다시 매기면 '상'이 생길 수 있다(특히 독자 IP 줄).
- TEST_PLAN §8.4는 "결함 파일에서 스크립트로 만든 표"라고 적지만 아직 스크립트가 없다 — 이 표는 손으로 만들었다.

## 5. Phase 6 (Core 0.3.0 — 파일 있는 결함, `BUG-0064`부터)

| ID | 출처 | 한 줄 | 심각도 | 상태 | 처리 | 근거 |
|---|---|---|---|---|---|---|
| [BUG-0064](BUG-0064.md) | P6-AR Q-AR-1(계산) | GAME_DESIGN §7.6 표 아래 규칙 ② 보코 몸 색 ↔ 네 월드 타일 윗면 명도 차 ≥ 25(L*)를 정본 몸 색이 하나도 못 지킴(기본 산호색 포함) — 설계 문서 결함. 실제 화면 80칸 측정(P6-M) 뒤 규칙을 ΔE00 꼴로 다시 씀 — 76/80 통과 | 하 · Queen(D-122) | 검증됨 | Core 0.5.0에서 되살아나 다시 고침(D-199) · 게이트 `1lin` 80/80(D-200) · 앞: 게이트 hvvs PASS(D-162) · P7-O3 병합 `07e7c78f`(Core PATCH 0.3.3 몫 — 버전은 단계 3) — 꾸미기 몸 색 라벤더 `#A7B1FE` · 바다 파랑 `#0096D6` · GAME_DESIGN v0.4.15(칸마다 세 번 중앙값 — Queen D-133), 창 실측 80/80 두 번 · 회귀 = 창 시험 `tests/ui/test_boko_separation_windowed.gd`(`@test-id BUG-0064` — 창 게이트에서 확인) · 새 색 이름 어울림 = 사람 아트 검토 대기. 앞 처리: 문서 몫 됨 — GAME_DESIGN v0.4.14 규칙 ②(가장자리 ΔE00 p10 ≥ 13 ∧ 영역 ΔE00 ≥ 12) · 그림 몫(떨어지는 4칸 색 · 바닥 · 윤곽선) + `@test-id BUG-0064` = Phase 7 · 사람 아트 리뷰 대기 | `docs/phase-reports/PHASE6_NOTES_AR.md` · `docs/release/perf/2026-12-18_M4-DEV_P6_polish.md` 6절 · **0.5.0 그림 다듬기에서 7칸이 되살아나 다시 고침(D-199) — 게이트 재확인 대기** |
| [BUG-0065](BUG-0065.md) | P6-I0 콘텐츠 미리 합치기 1차 | 모듈 검증기가 `theme.music`의 Core 음악 키(`core.music.*` — 정본 DATA_MODEL §1.6)를 `WORLD_BAD_VALUE`로 막아 네 모듈 모두 격리 | 상(추정) | 검증됨 | P6-I0 — `theme.music`만 `core.music.*` 받음 · 자산 키 표 확인 · 스키마 사본 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_I0.md` |
| [BUG-0066](BUG-0066.md) | P6-I0 통합 CI(대리 점검 도구 e2e) | 끝낼 때 프로세스가 abort 134 — 셸이 정적 값에 넣은 지우기 실행기 람다가 스크립트 내림 뒤까지 남음(CD-P6-01) | 중(추정) | 검증됨 | P6-I0 — `App._exit_tree`에서 거둠 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_I0.md` 3절 |
| [BUG-0067](BUG-0067.md) | P6-I0 대리 점검 키보드만(`p6_kbd`) | push 화면(📖 · 👕 · ⚙)을 닫고 돌아오면 포커스가 없어 Tab이 아무 데도 닿지 않음(CD-P6-02) | 중(추정) | 검증됨 | P6-I0 — `UIManager`가 덮을 때 포커스를 적어 두고 드러낼 때 돌려줌 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_I0.md` 3절 |
| [BUG-0068](BUG-0068.md) | P6-I0 대리 점검 창(`p6_tour`) | 배움 노트 블록 상세에 같은 문장이 두 번(설명 · 「더 알아보기」 — Core 문장 help = desc인 블록) · 🔊도 두 번(CD-P6-03) | 하(추정) | 검증됨 | P6-I0 — 같은 글이면 「더 알아보기」를 두지 않음 · 블록별 help 문장 = Core 문장 요청 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_I0.md` 3절 |
| [BUG-0069](BUG-0069.md) | P6-I0 대리 점검 창(`p6_tour`) | 「블록 n개를 뺐어 · 되돌리기」 말풍선이 다음 편집 뒤에도 남아 [되돌리기]가 그 편집을 되돌림 · 4초 동안 팔레트 아래를 덮음(CD-P6-04) | 하(추정) | 검증됨 | P6-I0 — 다음 편집에서 되돌리기 말풍선을 닫음 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_I0.md` 3절 |
| [BUG-0070](BUG-0070.md) | P6-T IT-SL-07 개발 | 퍼즐을 「한 단계」·「멈춤」 직후 나가면 오디오 큐가 해제된 보드를 캐스트해 SCRIPT ERROR | 하(추정) | 검증됨 | P6-F2 `cee084e` — 해제된 보드의 소리 큐 버림 · IT-SL-07 2 s 기다림 뺌 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_T.md` D-T3-1 |
| [BUG-0071](BUG-0071.md) | P6-T IT-SL-07 개발 | 끝낸 스테이지 타일을 누르면 NPC의 다음 미션 패널이 열리고 「시작!」이 그 미션을 수락함 | 중(추정) | 검증됨 | P6-F1 `9e395de` — 타일 미션의 제안(다시 하기) · IT-SL-07 우회 걷음 P6-I1 `aafaab1` · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_T.md` D-T3-2 |
| [BUG-0072](BUG-0072.md) | P6-D 대리 점검 `p6_full_kbd` | 보코 상태 옷장 칸 단추를 키보드로 누르면 초점이 사라짐 | 중(추정) | 검증됨 | P6-F1 `accfd62` — 다시 그린 뒤 같은 자리 초점 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_D.md` 7절 CD-P6-10 |
| [BUG-0073](BUG-0073.md) | P6-D H13 숫자(xx) | Compact 1280×720 · 큰 글자 · 의사 로캘 xx에서 퍼즐 제어 바 「힌트」가 화면 밖으로 나감 | 하(추정) | 검증됨 | P6-F1 `1aa1e1c` — Compact 제어 바 줄임표 단계(D-120 Q-F1-2) · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_D.md` 7절 CD-P6-11 |
| [BUG-0074](BUG-0074.md) | P6-D H13 숫자 | 별명 칸 포커스 링이 흐리고(1.51:1) 설정 소리 슬라이더에는 포커스 링이 없음 | 중(추정) | 검증됨 | P6-F1 `0fd0e83` — LineEdit · HSlider focus 상자 · 슬라이더 FocusRing · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_NOTES_D.md` 7절 CD-P6-12 |
| [BUG-0075](BUG-0075.md) | R-β RB-01 | 모달(끝내기 · 「기본값으로」 확인 상자 · 쉬어 가기 카드)을 닫으면 아래 화면(메인 메뉴 · 설정 · 월드맵 · 배움 노트)의 키보드 초점이 사라짐 | 중(추정) | 검증됨 | P6-F1 `83b1f02` — 모달 초점 적고 돌려줌 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RB-01 |
| [BUG-0076](BUG-0076.md) | R-β RB-02 · RB-03 | 쉬어 가기 카드가 새 블록 카드 등 UIManager 스택 밖 겹창 위에 뜸 + "다른 모달이면 미룸" 규칙을 가리는 시험 없음 | 중(추정) | 검증됨 | P6-F1 `83b1f02` — `is_overlay_open` · 화면 계약 `has_blocking_overlay` · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RB-02 · RB-03 |
| [BUG-0077](BUG-0077.md) | R-β RB-04 | 배움 노트 넘기는 글 영역(Tab 정지점)에 포커스 링 없음 · H13이 그 종류를 세지 않음 | 중(추정) | 검증됨 | P6-F1 `0fd0e83` — 넘김 영역 안쪽 링 · H13 셈 넓힘 · `검증됨` = 게이트 `yarq`(D-124) · 그림은 창 확인 | `docs/phase-reports/PHASE6_REVIEW.md` RB-04 |
| [BUG-0078](BUG-0078.md) | R-β RB-05 | NPC 대화 마지막 줄을 Enter · Space로 넘기면 SCRIPT ERROR | 하(추정) · 이전부터 | 검증됨 | P6-F1 `83b1f02` — advance 전에 뷰포트 잡아 둠 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RB-05 |
| [BUG-0079](BUG-0079.md) | R-β RB-06 | 탐험 HUD 「조작 안내」 ✕ · 길 안내 켜기/끄기를 키보드로 누를 길이 없음(Q-I0-2 범위보다 넓음) | 중(추정) · 이전부터 | 검증됨 | P6-F1 `d6816dc` · `1a04305` — 길 안내 G(`guide_toggle`) · 카드 ✕ = Esc · project.godot 줄 P6-I1 `aafaab1`(D-120 Q-F1-1) · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RB-06 |
| [BUG-0080](BUG-0080.md) | R-β RB-07 · 7절 | 업적 이름 ↔ 조건(「첫 미션 성공」 · 「그리고·또는 탐정」) · 「효율 장인」 말투 | 하(추정) | 검증됨 | P6-F2 `cee084e` — 이름을 조건에 맞춤(「첫 스테이지 성공」 · 「그리고 탐정」 · 「별 세 개 달인」) · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RB-07 |
| [BUG-0081](BUG-0081.md) | R-α RA-01 | 바람방울 월드 보너스가 월드당 한 번이 아님(모듈 판이 방울을 더하면 두 번 · 빼면 영영 못 받음) | 중(추정) | 검증됨 | P6-F2 `cee084e` — 선택 필드 `hub_collectibles_bonus`(bool) · 불러온 직후 보충(D-120 Q-F2-1) · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-01 |
| [BUG-0082](BUG-0082.md) | R-α RA-02 | 업적 시험이 "보상 화면 배지 → 다음 실행 토스트" 이동을 못 잡음(변이 M1 · M2) | 중(추정 — 판별력) | 검증됨 | P6-F2 `cee084e` — 업적 알림 자리 시험 · 변이 M1 · M2 잡힘 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-02 |
| [BUG-0083](BUG-0083.md) | R-α RA-03 | 읽어 주기가 글을 그대로 넘김(표시 꼴 `&` · `<…>` · 제어 문자) · 모듈 문장 검사가 막지 않음 | 중(추정) · 실기기 미확인 | 검증됨 | P6-F2 `cee084e` — 읽어 주기 글 다듬기 · 검증 = 기존 `LOC_BAD_VALUE` · `검증됨` = 게이트 `yarq`(D-124) · 실기기 확인 대기 | `docs/phase-reports/PHASE6_REVIEW.md` RA-03 |
| [BUG-0084](BUG-0084.md) | R-α RA-04 · RA-05 | 라이선스 글(글꼴 OFL · 팩 License)이 배포물 · 화면에 없음 · 대장 문장이 거짓 | 중(추정) | 검증됨 | P6-F3 `e73e012` — 라이선스 글 7 내보내기 · 정보 탭 전문 · H10 원문 예외 P6-I1 `aafaab1` · `5d750e9` · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-04 · RA-05 |
| [BUG-0085](BUG-0085.md) | R-α RA-06 | 선택 키 하나가 깨지면 저장 전체 무효 · 플레이 시간 상한 없음(넘으면 모든 쓰기 실패) | 중(추정) | 검증됨 | P6-F2 `cee084e` — 선택 키만 버리고 경고 · 누적 통계 상한 2^31−1 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-06 |
| [BUG-0086](BUG-0086.md) | R-α RA-07 | 실행 시작 30 s 안 강제 종료 뒤 같은 "새 배지!" 토스트 두 번 | 하(추정) · 코드 읽기 | 검증됨 | P6-F2 `cee084e` — 실행 시작 새 업적 = 알림 전에 바로 저장 · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-07 |
| [BUG-0087](BUG-0087.md) | R-α RA-09 | 모듈 폴더 PNG 16개가 자산 대장 밖 · PS-T08이 모듈 자산을 안 봄 · 대장 낡은 줄 | 하(추정) · 이전부터 | 검증됨 | P6-F3 `e73e012` — 모듈 그림 16행 · 배포 자산 전부 대장 대조 · 모듈 대장 P6-I1 `aafaab1` · `5d750e9`(D-120 Q-F3-1) · `검증됨` = 게이트 `yarq`(D-124) | `docs/phase-reports/PHASE6_REVIEW.md` RA-09 |
| [BUG-0088](BUG-0088.md) | P6-I1 · Queen | 모듈 최상위 허용 파일 `README.md` · `CREDITS.md` · `LICENSE.txt`를 이름 규칙 `FILE_BAD_NAME`(오류)이 막음 — 정본대로 넣으면 모듈 격리 | 하 · 이전부터(영향 0 — 그런 모듈 없음) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-O3 병합 `07e7c78f` — 최상위 허용 파일 이름 소문자(readme.md · credits.md · license.txt) · MODULE_SYSTEM 0.7.23 2.1절 · `@test-id BUG-0088`(고치기 전 16건 실패 확인). 앞 처리: 다음 Core PATCH(Phase 7) — 허용 목록 소문자 · 정본 2.1절(D-121 Q-I1-1) | `docs/phase-reports/PHASE6_NOTES_I1.md` Q-I1-1 |
| [BUG-0089](BUG-0089.md) | P6-M Q-6M-2 · Q-6M-3(측정) | 모달 열기 첫 틀 > 100 ms — 설정 107~119 ms · 보코 상태(월드맵 위) 196.6 · 206.3 ms(M4 참고) — PERFORMANCE_PLAN §5.8(모달 열기도 든다 — D-122) 넘음 | 하 · Queen(D-122) | 검증됨 | 게이트 hvvs PASS(D-162) · **D-152: 보코 상태 몫으로 좁힘 · 고침 확인 P7-M2 A/B(30/30 → 0/80) · 설정 몫 남은 것 = BUG-0098** · P7-I1 병합(D-146) — 보코 상태 미리보기 셰이더 키를 닫을 때도 남김 + 월드맵 덮개 아래 미리 그리기(`make_warmup`) · 탐침(부하 중 · 참고) 지도 위 열기 100 ms 넘는 틀 30/30 → 0/30(최대 40.8 ms) · `@test-id BUG-0089` 넓힘 · 최종 = 단계 4 P7-M 2차. 앞 처리: Queen D-143 — P7-M A/B(M4 참고): 설정 119 → 61.5 ms 고침 확인 · **보코 상태 월드맵 위 100 ms 넘는 틀 30/30 그대로** → 수정됨에서 되돌림, 리그 미리 데우기(Q-O2-2) 단계 3 P7-I1. 앞 처리: P7-O2 병합 `4eb227b9` — 설정 열 때 OS 음성 목록 조회를 빼고 접근성 탭을 볼 때 한 번만(가장 큰 몫) · 보코 상태 3D 미리보기는 그대로(Q-O2-2 미리 데우기 = 단계 3) · `@test-id BUG-0089` · 실측 개선은 P7-M(같은 시각 A/B). 앞 처리: Phase 7 최적화 · 다음 Core PATCH — 보이는 탭 먼저 · 미리보기 다음 틀 등(ADR-0024 해제는 그대로) | `docs/phase-reports/PHASE6_NOTES_M.md` 9절 · 측정 기록 1 · 2절 |
| [BUG-0090](BUG-0090.md) | P6-M Q-6M-5(같은 시각 A/B) | 퍼즐 화면 여유 틀 ×2.2(편집만 1.98 → 4.51 ms · 실행 중 2.44 → 5.30 ms) · 실사용 fps_avg −21.8 % — `da44ea1`(P6-ED 1b)부터, 틀마다 2D 그리기 명령을 새로 만드는 노드로 추정(못 좁힘) | 중 · Queen(D-122) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-O1 병합 `4b7d4a68` — 원인 = 새 블록 카드 그림(NewBlockArt)이 카드가 떠 있는 동안 틀마다 다시 그림 → 한 번만 그림 · `@test-id BUG-0090` · 벤치는 카드 열림 · 닫힘 둘 다 잼(D-134) · 실측 개선은 P7-M(같은 시각 A/B). 앞 처리: Phase 7 첫 최적화 항목 — 기호 있는 빌드로 원인 노드 찾기 · 다음 Core PATCH | `docs/phase-reports/PHASE6_NOTES_M.md` 9절 · 측정 기록 4.3 · 4.4절 |
| [BUG-0091](BUG-0091.md) | P6-M 창 게이트 · Queen | 설정 정보 탭 글이 큰 글자 · 1280×720에서 화면 오른쪽 밖(탭 줄 483 + 글 폭 800 > 1280) — UX-A03 126건(전부 xx · large), 게이트 W1 실패. P6-I1이 화면 순회에 정보 탭을 더해 드러남(`edcde8d`) | 하 · P6-FL 126줄 확인(이전부터 · 게이트를 막음) | 검증됨 | P6-FL `ea33f2f` — Core PATCH 0.3.2: 설명 · 라이선스 원문 최소 폭 800 걷음(쪽 폭에서 줄바꿈) · 제품 이름 줄바꿈 · `@test-id BUG-0091`(headless) · `검증됨` = 게이트 `yarq`(D-124) | 창 게이트 run `20261218T230319Z-ce2c44d-8ljd` · `docs/phase-reports/PHASE6_NOTES_FL.md` |
| [BUG-0092](BUG-0092.md) | P6-M 커밋 좁히기 · Queen | 보상 카드 단추 줄이 1280×720(ko · 보통 글자)에서 가끔 화면 아래로(y 688 + 88 > 720) — 몸통 한도를 열 때 한 번만 재서, 더 큰 화면에서 연 카드가 작아진 화면에서 넘침(창 시험은 카드가 열린 동안 창 크기를 바꾼다 — 열리는 순간 = 실제 시간 1.2 s Timer라 "가끔") | 하 · P6-FL 다시 매김(중(추정) → 하 — 열린 채 화면이 작아질 때만 · Enter · Esc 됨) | 검증됨 | P6-FL `ea33f2f` · `2e720f6` — Core PATCH 0.3.2: 화면 크기 · 몸통 내용이 바뀌면 다시 잼(미션 패널과 같은 꼴) · 넘치는 몸통 끝이 🎬 단추를 가로지르면 그 줄 위에서 끊음 · `@test-id BUG-0092`(headless — 조건을 일부러 만듦) + 짝 시험(🎬 줄) · `검증됨` = 게이트 `yarq`(D-124) | P6-M 최종 보고(좁히기 기록) · `docs/phase-reports/PHASE6_NOTES_FL.md` |
| [BUG-0093](BUG-0093.md) | P6-FL Q-FL-1 · Q-FL-2(진단) · Queen | 설정 「화면」 · 「게임」 탭의 고정 폭 선택 단추 줄이 줄바꿈하지 않아 큰 글자에서 화면 · 카드 밖 — headless 101줄, **en · large 1280×720에서도** 「1.5」 끝 1298 > 1280. 창 게이트 순회가 두 탭을 안 들러 게이트 밖 | 중(추정 — Queen D-123) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-O2 병합 `4eb227b9` — 선택 단추 줄 줄바꿈 · 소리 슬라이더 카드 폭 · 화면 순회에 설정 탭 넷 더함 · `@test-id BUG-0093` · 창 실측 UX-A03 통과(설정 8상태, 1920×1080 화면 — 창 게이트에서 다시 확인). 앞 처리: Phase 7 다음 Core PATCH — 선택 줄 HFlow 등 · 화면 순회에 두 탭 더함 · `@test-id BUG-0093` | `docs/phase-reports/PHASE6_NOTES_FL.md` 7절 |
| [BUG-0094](BUG-0094.md) | P7-L M4 soak 시험 운전 · Queen | 장시간 반복(soak)에서 프로세스 메모리(macOS phys_footprint)가 바퀴마다 약 +12~14 MB — 노드 · 객체 · 자원 · orphan · 연결은 평탄, ps RSS는 압축 몫을 빼서 떨어져 보이지 않음 | 중(추정 — Queen D-131) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-LK 병합 `58ff6ba2` — 원인 = 장면 진입마다 같은 재질 셰이더를 다시 컴파일(재질이 모두 풀려 셰이더가 지워짐) · macOS GL → Metal 층이 지운 프로그램의 Metal 객체를 남김 → SceneManager S2 ShaderKeeper(키마다 재질 하나 앱 수명 — ADR-0024 개정 2026-12-19) · `@test-id BUG-0094` · M4 디버그 참고 +14.06 → +0.6 MB/바퀴, 판정은 PT-05 재측정(P7-M · RD-LOW 2차). 앞 처리: Phase 7 — 원인 가르기(곡 스트림 · 리그 · 재질 캐시 · 글꼴 캐시 후보) → Core 0.3.3 · PT-05 L-4 · L-5를 `footprint_mib`로 | `BUG-0094.md` |
| [BUG-0095](BUG-0095.md) | P7-O2 CR-O2-2 · Queen | 읽어 주기를 켜면 🔊 단추 · 음성 어댑터가 확인할 때마다 OS 음성 목록을 새로 물음(M4 한 번 42~69 ms · 부하 중 참고) | 중(추정 — Queen D-132) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-O2 병합 `4eb227b9` — 음성 어댑터가 언어마다 음성 목록을 한 번만 묻고, 다른 언어 · 읽어 주기 바뀜(composition root 연결 — CR-O2-4) · `forget_voices()`에서만 비움 · `@test-id BUG-0095`(고치기 전 OS 호출 51번 FAILED → 3번). 앞 처리: Phase 7 — 어댑터 한 곳 캐시(P7-O2) · `@test-id BUG-0095` | `BUG-0095.md` |
| [BUG-0096](BUG-0096.md) | P7-R 6절 · Queen | 편집기 프로그램 칸 ◀ ▶ 띠가 특정 칸 · 프로그램 크기(예: 논리 1280×1024 · W2 s02)에서 한 프레임 안에 끝없이 켜졌다 꺼졌다 → 메시지 큐 넘침 · 엔진 강제 종료. UX-A08 15해상도 매트릭스에서 네 곳 | 상(추정 — Queen D-140) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-R 병합(D-141) — 띠 판단을 "띠를 끈 칸 크기"로만(열 크기 · 다른 칸 최소 높이로 셈 — 지금 띠 상태가 입력에 없어 같은 입력 = 같은 답) · 같이 있던 결함(띠가 꺼진 채 세로 막대가 마지막 13 px를 가림)도 없앰 · `@test-id BUG-0096`(옛 논리: 한 프레임 판단 32번 · 감시 걸림 · 13 px 가림 → 고친 뒤 ≤ 2번) · UX-A08 23 논리 화면 문제 0 · 놀이만으로(블록 더하기 · 빼기) 그 자리에 들어가지만 크래시는 칸 크기가 바뀔 때만이었음. 앞 처리: Phase 7 · Core 0.3.3 — 띠 결정을 정렬 뒤 값으로(P7-R) · `@test-id BUG-0096` | `BUG-0096.md` · `docs/phase-reports/PHASE7_NOTES_R.md` 6 · 10절 |
| [BUG-0097](BUG-0097.md) | P7-M 7절 C-M-1 · Queen | 메인 → 월드맵 전환의 덮개가 다 덮이는 틀 98.7 ~ 116.3 ms — 9번 중 6번 100 ms 넘음(두 빌드 모두 · M4 참고) — PERFORMANCE_PLAN §5.8 | 하(추정 — Queen D-143) | 검증됨 | 게이트 hvvs PASS(D-162) · 고침 확인 P7-M2 A/B(D-152 — 1920x1080 `437af16` 3/3 → 마지막 0/8 · `검증됨`은 게이트 CI 뒤) · P7-I1 병합(D-146) — 원인 확인: 덮개가 다 덮이는 틀 안에서 S2~S5 + 첫 그리기(셰이더 컴파일) → 다 덮인 다음 틀에 짓고 첫 그리기 뒤 보통 틀 하나 지나 걷음 · 탐침(부하 중 · 참고) 덮개 밖 최대 틀 112.8 ~ 115.3 → 13.8 ~ 14.7 ms · `@test-id BUG-0097`(`test_p7_i1_first_frame.gd`) · 최종 = 단계 4 P7-M 2차. 앞 처리: Phase 7 단계 3 P7-I1 — 원인 확인 뒤 덮개 안 첫 그리기 미리 데우기 · `@test-id BUG-0097` | `BUG-0097.md` · `docs/phase-reports/PHASE7_NOTES_M.md` 7절 |
| [BUG-0098](BUG-0098.md) | P7-M2 8절 Q-M2-2 · Queen | 설정 열기 첫 틀이 마지막 빌드에서도 8번 중 2번 100 ms 넘음(103.2 · 112.4 — M4 1920x1080 참고) — BUG-0089에서 뗌 · PERFORMANCE_PLAN §5.8 | 하(추정 — Queen D-152) | 분석됨 | P7-F(D-159 — 미리 읽기만으로는 M4 A/B 개선 안 보임 · 남은 몫 = 일곱 탭 고를 때 짓기 → v1.1 · 게이트 승인 목록) · 단계 6(원인 좁히기 — RD-LOW 기준선 140 ~ 148 ms 3/3 · D-153 바로잡음) | `docs/phase-reports/PHASE7_NOTES_M2.md` 8절 |
| [BUG-0099](BUG-0099.md) | P7-M2 8절 Q-M2-3(C-M2-1) · R-α H1 · Queen | 허브 위 배움 노트 열기 첫 틀 100 ms 넘음 — RD-LOW 기준선 309 ~ 332 ms(3/3) · M4 같은 시각 A/B `437af16` 0/3(62.9 ~ 69.3) → 마지막 3/3(108.1 ~ 113.1) | 중(추정 — Queen D-153, D-152 하에서 올림) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-F 병합(D-159 — 덮개 아래 씬 미리 읽기 · 고를 때 짓기 · M4 같은 시각 A/B 첫 틀 −36 % · 저사양 값 없음 D-154) · 단계 6(두 빌드 프로파일로 원인 → 고침) | `docs/phase-reports/PHASE7_NOTES_M2.md` 8절 · D-153 |
| [BUG-0100](BUG-0100.md) | 단계 5 R-β 1번 · Queen | 움직임 줄이기가 장면 전환 덮개에 닿지 않음 — `SceneManager.request()`가 `set_transition`에 `reduce_motion`을 넘기지 않아 구름 닦기 · 타일 넘김 그대로(UX-R20) · P4부터 | 중(추정 — Queen D-153) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-F 병합(D-159 — `request()`가 움직임 줄이기를 덮개에 넘김 · 셸 경로 회귀 시험) · 단계 6(설정 값 넘김 + 셸 경로 회귀 시험) | Queen D-153 |
| [BUG-0101](BUG-0101.md) | 단계 5 R-β 3번 · Queen | 게임 중 OS 음성을 설치해도 읽어 주기 줄이 숨은 채(빈 음성 목록 기억 — P7-O2 BUG-0095 고침 뒤) | 하(추정 — Queen D-153) | 검증됨 | 게이트 hvvs PASS(D-162) · P7-F 병합(D-159 — 앱 창 포커스를 다시 얻을 때 "음성 없음" 기억을 잊음 · 알려진 한계: 게임 중 음성을 지운 언어) · 단계 6(설정 열 때 한 번 다시 묻기 + 회귀 시험) | Queen D-153 |
| [BUG-0102](BUG-0102.md) | P7-P 5절 C-P-1 · Queen | 저사양 기준선 온시작 부팅 6,055 ms > 예산 5 s(근사 기기 · 최적화 전 `3f90687` · 냉 7,696 ms는 안) | 하(추정 — Queen D-157) | 열림 | v1.1(다음 저사양 측정에서 몫 나누기) · P7 게이트 이름 지정 승인 목록 | `docs/phase-reports/PHASE7_NOTES_P.md` 5절 |
| [BUG-0103](BUG-0103.md) | Phase 8 미룸 감사 · Queen | 퍼즐 상단 목표 칩을 눌러도 아무 일이 없음(신호를 듣는 곳 0) | 하(추정 — Queen D-170) | 검증됨 | 게이트 4crr PASS(D-183) · P8-H · Core 0.3.5 | `docs/phase-reports/PHASE8_STEP15_BRIEF.md` 2절 |
| [BUG-0104](BUG-0104.md) | Phase 8 미룸 감사 · Queen(게이트 그림으로 확인) | 메인 메뉴 · 월드맵에 보코가 없음(REQ-BRAND-009 Must 미충족 — P1에서 P2로 옮긴 뒤 빠짐) | 중(추정 — Queen D-170) | 검증됨 | 게이트 4crr PASS(D-183) · P8-G · Core 0.3.5 | `docs/phase-reports/PHASE8_STEP15_BRIEF.md` 2절 |
| [BUG-0105](BUG-0105.md) | Phase 8 단계 1.5 P8-H | 박자 구슬 · 사라짐 예고 · 스위치 연결 점선이 첫 실행 전에는 화면에 없음 | 중(추정 — Queen D-172) | 검증됨 | 게이트 4crr PASS(D-183) · P8-H · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_H.md` |
| [BUG-0106](BUG-0106.md) | Phase 8 단계 1.5 P8-H | 구름 박자 안내 글이 1280×720에서 잘리고, 그대로 있는 구름을 "생겨"라고 말함 | 중(추정 — Queen D-172) | 검증됨 | 게이트 4crr PASS(D-183) · P8-E · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_H.md` 6절 |
| [BUG-0107](BUG-0107.md) | Queen(P8-H 그림) | 빈 자리의 "여기에 넣어요"가 노란 선에 그어져 지워진 글처럼 보임 | 중(추정 — Queen D-172) | 검증됨 | 게이트 4crr PASS(D-183) · P8-E · Core 0.3.5 | Queen D-172 |
| [BUG-0108](BUG-0108.md) | Phase 8 단계 1.5 P8-E | "또는" · "그리고" 조건에서 까닭 설명이 결정하지 않은 쪽을 말함 | 중(추정 — Queen D-174) | 검증됨 | 게이트 4crr PASS(D-183) · P8-E · Core 0.3.5 | Queen D-174 |
| [BUG-0109](BUG-0109.md) | Phase 8 단계 1.5 P8-E | 한 단계 꼬리표가 틀리게 나옴(✔ 자리에 시계 · 바퀴 수 하나 많음 · 「계속」 뒤에도 남음) | 하(추정 — Queen D-174) | 검증됨 | 게이트 4crr PASS(D-183) · P8-E · Core 0.3.5 | Queen D-174 |
| [BUG-0110](BUG-0110.md) | Phase 8 단계 1.5 P8-E | 움직임 줄이기에서 지금 블록이 화면 밖으로 나감 · 숫자 칩 위 휠이 먹지 않음 | 중(추정 — Queen D-174) | 검증됨 | 게이트 4crr PASS(D-183) · P8-E · Core 0.3.5 | Queen D-174 |
| [BUG-0111](BUG-0111.md) | Phase 8 단계 4 R-γ · Queen 확인 | 스테이지를 깨거나 실패해도 결과 소리가 나지 않음(REQ-PLAY-021 · UI-017 Must) | 중(추정 — Queen D-178) | 검증됨 | 게이트 4crr PASS(D-183) · P8-J · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_J.md` |
| [BUG-0112](BUG-0112.md) | Phase 8 단계 3 출시 앱 흐름 점검 | 박자 칩의 누르는 자리가 94×44(UX-A01 미달) | 하(추정 — Queen D-178) | 검증됨 | 게이트 4crr PASS(D-183) · P8-J · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_J.md` |
| [BUG-0113](BUG-0113.md) | Phase 8 단계 4 R-γ · Queen 확인 | 글만 있고 아이콘이 없는 단추가 남음(REQ-UI-012 Must) | 중(추정 — Queen D-178) | 검증됨 | 게이트 4crr PASS(D-183) · P8-K · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_K.md` |
| [BUG-0114](BUG-0114.md) | Phase 8 단계 5 P8-K | 섬을 끝내고 받는 모자 · 배지의 그림이 비어 있음 | 하(추정 — Queen D-179) | 검증됨 | 게이트 4crr PASS(D-183) · P8-K · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_K.md` |
| [BUG-0115](BUG-0115.md) | Phase 8 단계 5 P8-K | 첫 실행 별명 칸이 어두운 엔진 기본 모양이라 글이 잘 안 읽힘 | 중(추정 — Queen D-179) | 검증됨 | 게이트 4crr PASS(D-183) · P8-K · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_K.md` |
| [BUG-0116](BUG-0116.md) | Phase 8 단계 5 · 6 검토 R-γ 2차 | 실패한 블록이 화면에 표시되지 않음(REQ-EXEC-017 Must) | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0117](BUG-0117.md) | Phase 8 단계 5 · 6 검토 R-γ 2차 | 퍼즐 속 NPC의 말이 보이지 않음 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0118](BUG-0118.md) | Phase 8 단계 5 · 6 검토 R-γ 2차 | 경고가 난 블록에 표시가 없음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0119](BUG-0119.md) | Phase 8 단계 5 · 6 검토 R-γ 2차 | 6.14절 반응 표에 있는 반응 다섯이 없음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0120](BUG-0120.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 까닭 말풍선을 닫으면 "▶ 여기" 띠와 도구가 77 px 어긋남 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0121](BUG-0121.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 스크롤된 실행 뒤 "▶ 여기" 띠가 사라짐 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0122](BUG-0122.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 까닭 말풍선이 열려 있으면 스크롤해도 화면이 되돌아감 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0123](BUG-0123.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 고르지 않은 갈래 속 갈래가 16 %로 흐려짐 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0124](BUG-0124.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 한 단계로 끝낸 뒤 마지막 까닭 말풍선이 닫히지 않음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0125](BUG-0125.md) | Phase 8 단계 5 · 6 검토 R-δ1 | 스크롤한 뒤 「해 보기」를 화면이 따라가지 않음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0126](BUG-0126.md) | Phase 8 단계 5 · 6 검토 P8-E · P8-R | 한 단계마다 제어 바 단추 그림 크기가 바뀜 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0127](BUG-0127.md) | Phase 8 단계 5 · 6 검토 R-δ2 | 성공 말풍선을 두 번 누르면 보상 화면이 바로 닫힘 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0128](BUG-0128.md) | Phase 8 단계 5 · 6 검토 R-δ2 | 성공 직후 일시정지하면 보상의 「다음으로」가 죽고 다음 실행이 앞 별을 보임 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0129](BUG-0129.md) | Phase 8 단계 5 · 6 검토 R-δ2 | 보상이 뜨기 전에 다시 실행하면 보상이 두 겹 | 중(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0130](BUG-0130.md) | Phase 8 단계 5 · 6 검토 R-δ2 | 한 번에 푸는 아이는 둘째 스테이지부터 목표 소리를 못 들음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0131](BUG-0131.md) | Phase 8 단계 5 · 6 검토 R-γ 2차 | 블록 집기 · 끼움 반응(그림자 · 손 모양 · 반짝)이 없음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-L · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_L.md` |
| [BUG-0132](BUG-0132.md) | Phase 8 단계 5 · 6 검토 P8-M | 목표가 남은 채 끝나도 남은 목표를 가리키지 않음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0133](BUG-0133.md) | Phase 8 단계 5 · 6 검토 P8-L | 부딪힌 칸의 노란 테두리가 없음 | 하(추정 — Queen D-180) | 검증됨 | 게이트 4crr PASS(D-183) · P8-M · Core 0.3.5 | `docs/phase-reports/PHASE8_NOTES_M.md` |
| [BUG-0134](BUG-0134.md) | Phase 8 단계 6 검토 R-δ3 | 실패한 뒤 위쪽을 고칠 때마다 화면이 실패한 블록으로 되돌아감 | 중(추정 — Queen D-181) | 검증됨 | 게이트 4crr PASS(D-183) · Queen · Core 0.3.5 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0135](BUG-0135.md) | Phase 8 단계 6 검토 R-δ3 | 한 단계 모드에서 멈추면 경고 말풍선과 칸 테두리가 남음 | 하(추정 — Queen D-181) | 검증됨 | 게이트 4crr PASS(D-183) · Queen · Core 0.3.5 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0136](BUG-0136.md) | Phase 8 단계 6 검토 R-δ3 | 쉬지 않고 누르면 보상의 「다음으로」가 눌리지 않음 | 하(추정 — Queen D-181) | 검증됨 | 게이트 4crr PASS(D-183) · Queen · Core 0.3.5 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0137](BUG-0137.md) | Phase 8 단계 6 검토 R-δ3 | 작은 화면에서 실패 패널이 열어 둔 힌트 카드를 덮음 | 하(추정 — Queen D-181) | 분석됨 | v1.1 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0138](BUG-0138.md) | Phase 8 단계 6 검토 R-δ3 | 「해 보기」 뒤 새로 넣은 블록이 실행 중처럼 빛남 | 하(추정 — Queen D-181) | 분석됨 | v1.1 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0139](BUG-0139.md) | Phase 8 단계 6 검토 R-δ3 | 풍선 도움말이 떠 있을 때 첫 Esc가 먹히지 않음 | 하(추정 — Queen D-181) | 분석됨 | v1.1 | `docs/phase-reports/PHASE8_REVIEW.md` 6절 |
| [BUG-0140](BUG-0140.md) | Phase 8 게이트 1회차 PR1 | 자기 자산 대장이 있는 섬을 더하면 출시 포장이 멈춤 | 하(추정 — Queen D-182) | 검증됨 | 게이트 4crr PASS(D-183) · Queen · 출시 도구 | BRIEF D-182 |
| [BUG-0141](BUG-0141.md) | Phase 8 게이트 뒤 검토 R-δ5 | 출시 점검 도구가 오류 줄이나 빠진 기록을 "깨끗함"으로 셀 수 있음 | 중(추정 — Queen D-184) | 검증됨 | Queen · 출시 도구 · 같은 출시 파일 다시 점검 | `docs/phase-reports/PHASE8_REVIEW.md` 8절 |
| [BUG-0142](BUG-0142.md) | BUG-0141 원인 좇기(Queen) | 이야기 장면(컷신)을 볼 때마다 작은 객체 넷이 앱이 꺼질 때까지 남음 | 하(추정 — Queen D-184) | 검증됨 | Queen(D-188) · Core 0.4.0 · `검증됨` = 게이트 `4osh`(D-190) | `docs/phase-reports/PHASE8_REVIEW.md` 8절 |
| [BUG-0143](BUG-0143.md) | 그림 다듬기 넓은 시험(Queen) | 월드맵이 섬 파일을 안전 검사 전에 불러옴 | 상(보안 규칙 — 공개된 판에는 없음) | 검증됨 | Queen(D-193) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-193 |
| [BUG-0144](BUG-0144.md) | 그림 다듬기 화면 검토 | 마지막 섬의 엔딩 이야기 약 33초가 빈 하늘만 보임 | 중(추정) | 검증됨 | Queen(D-195) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-195 |
| [BUG-0145](BUG-0145.md) | 그림 다듬기 화면 검토 | 보코 화면이 보코의 뒷모습으로 열림 | 중(추정) | 검증됨 | Queen(D-195) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-195 |
| [BUG-0146](BUG-0146.md) | 그림 다듬기(Queen) | 공장섬과 별항구에서 게시판과 친구가 광장을 등짐 | 낮음(추정) | 검증됨 | Queen(D-196) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-196 |
| [BUG-0147](BUG-0147.md) | 그림 다듬기 두 번째 화면 검토 | 달리는 동안 목표 개수의 뒷자리가 잘림("18/20" → "18/2") | 중(추정) | 검증됨 | Queen(D-197) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-197 |
| [BUG-0148](BUG-0148.md) | 그림 다듬기 두 번째 화면 검토 | 세 번째 힌트의 띠가 프로그램 칸을 화면 밖으로 밀어냄 | 중(추정) | 검증됨 | Queen(D-197) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-197 |
| [BUG-0149](BUG-0149.md) | 그림 다듬기 두 번째 화면 검토 | 좁은 화면에서 블록 이름이 낱말 가운데서 끊김 | 낮음(추정) | 검증됨 | Queen(D-197) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-197 |
| [BUG-0150](BUG-0150.md) | 그림 다듬기 두 번째 화면 검토 | 바람길 문에서 바람 띠가 보코와 길을 가림 | 중(추정) | 검증됨 | Queen(D-197) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-197 |
| [BUG-0151](BUG-0151.md) | 창 시험 먼저 돌리기(Queen) | 두 줄이 되는 알림의 글이 상자와 화면 밖으로 나감 | 중(추정 — 공개된 판에는 없음) | 검증됨 | Queen(D-199) · Core 0.5.0 · `검증됨` = 게이트 `1lin`(D-200) | `docs/_shared/BRIEF.md` D-199 |
| [BUG-0152](BUG-0152.md) | **사용자**(공개된 0.5.0) | 섬에서 마우스로 단추를 쓴 뒤 스페이스를 누를 때마다 「잠깐 쉬기」가 다시 열림 | 중(추정) | 검증됨 | 게이트 uor8 PASS(D-210) · Core 0.5.1 | `docs/_shared/BRIEF.md` D-203 |

- **R-α RA-08 = 결함 아님(번호 없음 — Queen D-119)**: Core "모두" 업적(`core.ach_bells_all` · `three_stars_all` · `gems_all`)이 설치된 모든 모듈의 기록을 센다 — 「모든 월드」 = **설치된 모든 월드**(Plug & Play · Core는 module_id를 모름 R-8 · 출시 목록은 시험 도구 개념). 정본 GAME_DESIGN 7.7절 · DATA_MODEL 11.3절에 이 뜻을 적었다(P6-ID2).
