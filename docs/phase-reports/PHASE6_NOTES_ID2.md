# Phase 6 메모 — P6-ID2 단계 6 (정본 동기화 2 · 결함 파일 BUG-0075~0087) (작업자 메모, 정본 아님)

> 지시: Queen → P6-ID2(2026-12-14) — `docs/phase-reports/PHASE6_STEP6_BRIEF.md` 5절(1~4) · 6절. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2·3절("P4" → "P6").
> 기준 커밋 `bc279ea`(`git merge-base --is-ancestor bc279ea HEAD` 참). 손댄 곳 = 정본 문서 · 결함 파일 BUG-0075~0087 · INDEX · 이 메모(코드 · 시험 · 로캘 · 스키마 사본 = F1 · F2 · F3).
> 다른 worktree(F1 · F2 · F3)는 읽지 않았다(공통 규칙). 그래서 F1 · F2가 지금 정하는 값은 정본에 지어 넣지 않고 5절 "I1 확인 요청"에 넘긴다.

## 1. 진행

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree = `bc279ea`, 기준선 R1 `checks=192 passed=192 findings=0` · 추출기 `total=664 r4=pass` |
| A. 결함 파일 BUG-0075~0087 · INDEX | 완료 | `b349403` — 13개 파일(상태 `분석됨` · 심각도 D-119 표) · INDEX 5절 13줄 · 4절 셈 · RA-08 한 줄 |
| B. UI_UX_SPEC + 와이어프레임 | 완료 | `677d039` · 뒤에 같은 판 안 더하기 `112ffda`(UX-H12) · `2e394cb`(UX-H13) |
| C. ARCHITECTURE | 완료 | `9aea873` |
| D. DATA_MODEL | 완료 | `112ffda` (+ BUG-0085 수정 칸 한 줄 고침) |
| E. GAME_DESIGN | 완료 | `718a1f3` |
| F. MODULE_SYSTEM | 완료 | `3d8b85e` |
| G. TEST_PLAN | 완료 | `2568ebb` · 같은 판 안 더하기 `2e394cb` · `465452e` |
| H. 마지막 확인 · 이 메모 | 완료 | 7절 |

## 2. 판 올림 (문서마다 한 번 · 변경 이력 한 줄)

| 문서 | 옛 판 → 새 판 | 변경 이력 줄 |
|---|---|---|
| `docs/game-design/UI_UX_SPEC.md`(+ WF-03 · 04 · 05 · 11 · 12 · 13 · 14) | 0.4.18 → **0.4.19** | 12.5절 한 줄. 변경 이력 표가 있는 WF-03 · 04 · 11 · 13은 그 표에도 한 줄(WF-05 · 12 · 14는 표가 없어 12.5절 줄이 대신) |
| `docs/architecture/ARCHITECTURE.md` | 0.9.18 → **0.9.19** | 변경 이력 한 줄 |
| `docs/architecture/DATA_MODEL.md` | 0.7.16 → **0.7.17** | 한 줄 — 선택 필드 · 문구만, 모든 `schema_version` 불변(M-1) |
| `docs/game-design/GAME_DESIGN.md` | 0.4.11 → **0.4.12** | 12.6절 한 줄 — 월드 짝 문서는 건드리지 않음 |
| `docs/module-system/MODULE_SYSTEM.md` | 0.7.19 → **0.7.20** | 한 줄 — 코드 이름 · 개수 157 · 케이스 수 164 불변 |
| `docs/quality/TEST_PLAN.md` | 0.7.24 → **0.7.25** | 한 줄 — **계획 ID · 표 행 불변, 전체 664 그대로**(새 ID 없음 — 0.3.1 결함은 기존 행 설명에 덧붙임) |
| CODING_ENGINE · PERFORMANCE_PLAN | 바꾸지 않음 | 대상 항목 없음 |

## 3. 반영표 (출처 ↔ 문서 · 절 · 판)

### 3.1 I0 정본 요청 CR-I0-1~14 (`PHASE6_NOTES_I0.md` 5절 · Queen D-116)

| 출처 | 문서 · 절 | 판 |
|---|---|---|
| CR-I0-1 진행 공개 질의 · 시계 | ARCHITECTURE 4.2절 `AppServices.play_clock` · 5.14.7절 ProgressView `get_achievement_unlocked_at` · 5.14.10절 `evaluate_achievements_after_load` · `level_progress` · `reward_level_of` · P6 구현 기록 ② "세는 때 한 곳" `PlayTimeClock` 정적 `counts` · UI_UX_SPEC WF-12 업적 탭(공개 질의로 읽음) | AR 0.9.19 · UX 0.4.19 |
| CR-I0-2 셸 끝내기 소리 · `--dev-edit` · 정적 실행기 | ARCHITECTURE 4.1절 App 공개 보조 ①~③ · 5.15절 AudioManager `stop_all_sound` · `is_any_playing` | AR 0.9.19 |
| CR-I0-3 다시 보기 HUB에서도 | ARCHITECTURE 5.14.2절 T6c · T6r 시작 상태 + T14 허용 목록 | AR 0.9.19 |
| CR-I0-4 push 초점 돌려주기 | ARCHITECTURE 5.15절 UIManager 주석 · UI_UX_SPEC 2.3절 규칙 6 | AR 0.9.19 · UX 0.4.19 |
| CR-I0-5 설정 👪 탭 | WF-11 1절 표 👪 행 · UI_UX_SPEC 2.1절 `parent_corner` 행 | UX 0.4.19 |
| CR-I0-6 📖 들어오는 길 | WF-03 "위 막대 단추 목적지" · WF-13 "들어오는 길" · UI_UX_SPEC 2.1절 `learning_guide` 행 | UX 0.4.19 |
| CR-I0-7 👕 키 셋의 몫 | UI_UX_SPEC 9절 표 Character Status 행 · WF-04 월드맵/보코 행 · WF-12 키 줄 · WF-03 | UX 0.4.19 |
| CR-I0-8 2D 직접 색 = `BokoPalette` | UI_UX_SPEC 7.1절 "고대비 세부" | UX 0.4.19 |
| CR-I0-9 보호자 공간 주 행동 없음 | WF-11 2절 입장 문단 | UX 0.4.19 |
| CR-I0-10 `theme.music` Core 키 | MODULE_SYSTEM 3.4절 `REF_UNKNOWN_CORE_ASSET_KEY` 행 · 3.6.3절 Core 자산 키 행 | MS 0.7.20 |
| CR-I0-11 IT-SL-13 | TEST_PLAN 3.7절 IT-SL-13 행 | TP 0.7.25 |
| CR-I0-12 「더 알아보기」 조건 | WF-13 블록 사전 행 | UX 0.4.19 |
| CR-I0-13 되돌리기 말풍선 | UI_UX_SPEC 5.7절 지우기 행 | UX 0.4.19 |
| CR-I0-14 RW-T19 셈 범위 | TEST_PLAN 3.2절 RW-T19 ④ | TP 0.7.25 |

### 3.2 ID 메모 "Queen 확인 요청" 표(`PHASE6_NOTES_ID.md` 3절 — Queen D-116 "구현대로")

| 출처 | 문서 · 절 | 판 |
|---|---|---|
| N-PR-04 탱글이 이름 | GAME_DESIGN 2.3절 · 7.6절 표 「탱글이 구름친구」(브리프 5절 2) | GD 0.4.12 |
| N-PR-08 스테이지 밖 업적 XP | DATA_MODEL 11.1절 규칙 10 | DM 0.7.17 |
| N-LG-05 만나 본 생각 | WF-13 배운 것 행 | UX 0.4.19 |
| N-LG-06 · 09 · 10 · 11 · 12 | WF-13 블록 사전 행(예시 그림) · "넘기는 글과 간격" · "들어오는 길" · UI_UX_SPEC 2.1절 `learning_guide` 행(N-LG-11) | UX 0.4.19 |
| N-CS-02 · 14 | WF-12 꾸미기 행(벗기 타일 · 보상 전용 안내) | UX 0.4.19 |
| N-CS-05 · 11 | WF-12 업적 행(날짜 꼴 "YYYY.MM.DD" · 공개 질의) + CR-I0-1 | UX 0.4.19 · AR 0.9.19 |
| N-CS-08 업적 토스트 대기열 | UI_UX_SPEC 2.3절 규칙 4 · ARCHITECTURE 5.15절 UIManager `show_achievement_toast` · WF-12 키 줄 | UX 0.4.19 · AR 0.9.19 |
| N-CS-12 · 15 · 16 | WF-12 미리보기 줄 · 모음 행 · "넘김 아래 끝 지킴" | UX 0.4.19 |
| N-CS-13(CR-AX-4) | UI_UX_SPEC 7.1절 "고대비 세부"(CR-I0-8과 한 문장) | UX 0.4.19 |
| N-PC-04 · 05 · 06 | WF-11 2절 설정 · 저장 위치 · 위험 구역 행 · UI_UX_SPEC 2.1절 `parent_corner` 행 · 10.2절 | UX 0.4.19 |
| N-PC-07 · 08 | UI_UX_SPEC 2.1절 `break_reminder` 행 · WF-14 5절 · WF-11 설정 행(N-PC-08) | UX 0.4.19 |
| N-PC-12 · 13 | WF-11 2절 입장 문단 · UI_UX_SPEC 10.2절 보호자 공간 행 | UX 0.4.19 |
| N-EX-01 줍기 판정 때 | DATA_MODEL 8.2.2절 처리 길 | DM 0.7.17 |
| N-EX-08 미션 끝 차례 | GAME_DESIGN 4.1.4절 5행 · MODULE_SYSTEM 6.2절 · WF-04 | GD 0.4.12 · MS 0.7.20 · UX 0.4.19 |
| N-EX-09 · 11 | WF-04 조작 안내 카드 행 · 대화 상자 "움직임 줄이기" | UX 0.4.19 |
| N-AX-02 · 09 | UI_UX_SPEC 1.6절 4 · WF-11 1절 「기본값으로」 줄 | UX 0.4.19 |
| N-AX-03 보통 포커스 링 | UI_UX_SPEC 7.1절 `focus` 행 = 바깥 3 px `ink`만(코드 `theme_factory.gd` 테두리 하나와 맞춤 — 브리프 5절 2) | UX 0.4.19 |
| N-AX-05 · 07 | UI_UX_SPEC 7.1절 "고대비 세부" | UX 0.4.19 |
| N-SN-02 · 06 · 07 · 11 · 13 | ARCHITECTURE 5.15절 AudioManager P6 규칙 ⑦ · GAME_DESIGN 10.3절 "구현 세부" | AR 0.9.19 · GD 0.4.12 |
| Q-EX-2 | CR-I0-7과 같음 | UX 0.4.19 |
| Q-T-1 | 정본 바꿀 것 없음 — 기록만 | — |

### 3.3 단계 6 브리프 5절 2 · 3의 나머지 · D-118 · D-119

| 출처 | 문서 · 절 | 판 |
|---|---|---|
| RA-08 결함 아님(「모든 월드」 = 설치된 모든 월드) | DATA_MODEL 11.3절 표 아래 · GAME_DESIGN 7.7절 · TEST_PLAN RW-T19 ④(문턱 셈과 구별) · INDEX 5절 아래 한 줄 | DM 0.7.17 · GD 0.4.12 · TP 0.7.25 |
| RB-08 반말 통일 | WF-13 탐험 일지 행(해요체 → 반말) · GAME_DESIGN 7.2절 ④(이미 반말 — 추적 한 줄, 7절 ④) | UX 0.4.19 · GD 0.4.12 |
| BUG-0064 규칙 ② (Q-D-1 · 브리프 5절 3) | GAME_DESIGN 7.6절 규칙 ② 다시 씀 — 실루엣 가장자리 안팎 2 px |ΔL*| 중앙값 ≥ 15 · 10번째 백분위 ≥ 5, **"제안 · 실측 대기"** 표시 · 옛 색 값 ΔL* ≥ 25 버림 · 잼 `p6_boko` · 회귀 `## @test-id BUG-0064` | GD 0.4.12 |
| BUG-0071 | WF-05 스테이지 타일 행 | UX 0.4.19 |
| BUG-0075 | UI_UX_SPEC 2.3절 규칙 6(모달 몫 = 0.3.1) · ARCHITECTURE 5.15절 UIManager 주석 · WF-14 5절 | UX 0.4.19 · AR 0.9.19 |
| BUG-0076 | UI_UX_SPEC 2.1절 `break_reminder` 행 · WF-14 5절 · TEST_PLAN ES-T15 ③ | UX 0.4.19 · TP 0.7.25 |
| BUG-0077 | UI_UX_SPEC 7.1절 `focus` 행(대상) · UX-H13 행(링 판정 넓힘) · WF-13 넘기는 글 | UX 0.4.19 |
| BUG-0079 | WF-04 조작 안내 카드 행 — 키보드 길이 있어야 함 · Space와 겹치지 않음만(키 이름은 5절 ①) | UX 0.4.19 |
| BUG-0080 | GAME_DESIGN 7.7절 표 세 줄에 "0.3.1에서 맞춤"만(새 이름 · 조건은 5절 ②) | GD 0.4.12 |
| BUG-0081 | DATA_MODEL 8.2.2절 보상 · 12.3절 `progress.worlds` 행 — 선택 필드 `hub_collectibles_bonus`(이름 · 뜻 · 규칙 넷만, 꼴은 5절 ④) | DM 0.7.17 |
| BUG-0082 | TEST_PLAN RW-T19 ③ 뒤 · SCN-06 행 — 알림 자리까지 | TP 0.7.25 |
| BUG-0083 | UI_UX_SPEC 1.6절 4 — 읽는 글은 표시 꼴 · 제어 문자를 풀거나 지움(검증 코드는 5절 ③) | UX 0.4.19 |
| BUG-0085 | DATA_MODEL 12.3절 "관대한 읽기" — 깨진 선택 키만 버리고 WARN · `play_time_sec` 상한에서 멈춤(상한 값 · 키별 처리는 5절 ⑤). BUG-0085 파일의 수정 칸도 이에 맞춤 | DM 0.7.17 |
| BUG-0087 | TEST_PLAN PS-T08 행 — `modules/**` 배포 자산도 | TP 0.7.25 |
| R-β 7절 독자 IP 사람 대조(D-119) | UI_UX_SPEC 11.1절 UX-H12 행 — 꾸미기 모양 셋 | UX 0.4.19 |

## 4. 결함 파일 · INDEX

- 새 파일 13개 `docs/quality/defects/BUG-0075.md`~`BUG-0087.md`: BUG-0070 꼴(ID · 제목 / 발견 / 환경 / 재현 / 기대 / 실제 / 심각도 / 원인 / 수정 / 회귀 / 재검증 / 상태 / 출처), 상태 모두 `분석됨`(R5 통과 시험 요구 없음), 출처 = `PHASE6_REVIEW.md` RX-nn · Queen D-119 · 단계 6 브리프 절.
- 심각도(D-119 표): 중 9 = 0075 · 0076 · 0077 · 0079(이전부터) · 0081 · 0082(판별력) · 0083(실기기 미확인) · 0084 · 0085 / 하 4 = 0078(이전부터) · 0080 · 0086(코드 읽기) · 0087(이전부터).
- INDEX 4절 셈: **모두 87**(상 12 · 중 41 · 하 27 · 미정 6 · 해당 없음 1) · **`검증됨` · `닫힘`이 아닌 것 40**(상 1 · 중 17 · 하 16 · 미정 6). 5절 표 13줄 + "RA-08 = 결함 아님(번호 없음)" 한 줄.

## 5. I1 확인 요청 (F1 · F2 · F3 병합 뒤 — 넣을 문장 그대로)

`<…>` 자리만 F 메모 값으로 채운다. 판은 I1의 판(이 동기화 다음 판)으로 적는다.

1. **BUG-0079 키(F1)** — F1이 키를 정했으면 GAME_DESIGN 4.1.2절 표 "일시정지" 줄 아래에 한 줄:
   `| 조작 안내 닫기 · 길 안내 켜기/끄기 | <키>(\`<InputMap 액션>\`) · <키>(\`<InputMap 액션>\`) — Core 0.3.1, Queen D-119 BUG-0079 | Space 점프와 겹치지 않음 · 조작 안내 카드 글에 보임 |`
   WF-04 조작 안내 카드 행의 "키는 정본 조작표(GAME_DESIGN 4.1.2절)를 따르고, 없으면 0.3.1에서 정해 이 카드 글에 보인다(Space 점프와 겹치지 않게)"를 → "✕ = <키> · 길 안내 = <키>(GAME_DESIGN 4.1.2절 · ADR-0026 표)"로. 새 InputMap 액션이면 ADR-0026 키 표에도 한 줄. **F1이 키를 정하지 않았으면 이 칸은 Queen 결정 요청**(브리프 5절 2 — "F1 정함" 자리표를 정본에 두지 않았다).
2. **BUG-0080 업적 이름 · 조건(F2)** — GAME_DESIGN 7.7절 표 세 줄의 "(v0.4.12 — Queen D-119 BUG-0080: … 0.3.1)"을 지우고 F2 값으로:
   `| \`core.ach_first_clear\` | <ko> / <en> | <condition.type> <값> | 코인 10 | |` · `| \`core.ach_block_logic\` | <ko> / <en> | <condition> | 코인 10 | |` · `| \`core.ach_three_stars_20\` | <ko> / <en> | \`three_stars_total\` 20 | 코인 40 | |`. 조건을 넓혔으면(예: `logic_and` 또는 `logic_or`) 그 조건 종류가 DATA_MODEL 11.3절 표에 있는지도 본다(없으면 DATA_MODEL에 행 + 조건 종류 수 13 → 14).
3. **BUG-0083 검증 코드(F2)** — 새 코드를 만들었으면 MODULE_SYSTEM 3.4절 LOC 묶음에 한 줄: `| \`LOC_<NAME>\` | E | B | 모듈 문장에 \`<…>\` 꼴 · 제어 문자(화면 · 읽어 주기에 표시 꼴이 새지 않게 — Core 0.3.1, Queen D-119 BUG-0083) | \`<메시지>\` |` + 머리 "코드 157" → 158 · M6 수 · 12.3절 MT 행(새 MT ID면 추출기 664 → 665와 TEST_PLAN 3.0절 합계). 기존 코드에 붙였으면 그 코드 행 끝에 "(v<판> — BUG-0083: `<…>` 꼴 · 제어 문자도)".
4. **BUG-0081 필드 꼴(F2)** — DATA_MODEL 12.3절 `progress.worlds` 행의 "`hub_collectibles_bonus`(그 월드 바람방울 보너스 지급 표시 …)"를 → "`hub_collectibles_bonus`(<bool \| int 유닉스 초 …> — 그 월드 바람방울 보너스 지급 표시 …)". 같은 절 "옛 빌드 보존(R-5)"의 "세 필드가 남는다" → "네 필드가 남는다"(0.2.2 왕복 견본에 이 필드가 들어갔으면), 견본 파일 이름이 새로 생겼으면 그 경로.
5. **BUG-0085 상한 · 키별 처리(F2)** — DATA_MODEL 12.3절 "선택 필드도 같다" 문장 끝 "누적 통계 `stats.play_time_sec`는 상한에서 멈춘다"를 → "`stats.play_time_sec`는 <상한 값>(<근거 — 예: JSON 정수 최댓값 상수>)에서 멈춘다. 키마다: <hub_collectibles 중복 = 중복 제거 · 꼴이 틀림 = 그 키 버림 · stats 범위 밖 = 자름 …>". BUG-0085 수정 칸의 "I1 확인 요청"도 그때 지운다.
6. **BUG-0086(F2)** — 고쳤으면 UI_UX_SPEC 2.3절 규칙 4 끝에 "강제 종료 뒤 다시 켜도 같은 배지 토스트는 한 번(Core 0.3.1 — BUG-0086)". 재현 시험으로 아님을 보였으면 BUG-0086을 그 근거로 닫고 정본은 그대로.
7. **"0.3.1" 표시 걷기** — 병합 뒤 실제 코드와 맞는지 보고 맞으면 "(… Core 0.3.1)" 꼬리를 그대로 두거나 "구현 0.3.1"로: UI_UX_SPEC 1.6절 4(BUG-0083) · 2.1절 `break_reminder`(BUG-0076) · 2.3절 규칙 6 모달 몫(BUG-0075) · 7.1절 `focus`(BUG-0074 · BUG-0077) · UX-H13(BUG-0077) · WF-04(BUG-0079) · WF-05(BUG-0071) · WF-13 넘기는 글(BUG-0077) · WF-14 5절 · DATA_MODEL 8.2.2절 · 12.3절(BUG-0081 · BUG-0085) · TEST_PLAN RW-T19 · SCN-06(BUG-0082) · ES-T15(BUG-0076) · PS-T08(BUG-0087) · GAME_DESIGN 7.7절(BUG-0080). 다르게 고쳤으면 그 문장을 코드대로.
8. **새 계획 ID** — F1 · F2 · F3가 BUG 시험 말고 계획 ID를 더했으면 TEST_PLAN 3.0절 합계 · 추출기 664를 그만큼. 이 동기화는 ID를 더하지 않았다(664).
9. **WF-13 도장 글 · 로캘** — F2가 `localization/ko/guide.json` `core.ui.status.stamp_*`를 반말 「한 단계씩 따라가 봤어」 · 「고쳐서 성공했어」 · 「힌트로 실마리를 찾았어」로 바꿨는지(정본 WF-13 · GAME_DESIGN 7.2절 ④와 같은 문장). 다른 문장이면 정본 셋을 로캘에 맞춘다.

## 6. Queen 확인 요청

- **BUG-0079 키**: F1 메모를 볼 수 없어(다른 worktree 읽기 금지) 키를 확인하지 못했다. F1이 정하지 않았으면 키 결정을 요청한다 — 조건은 브리프 1절 5(정본 조작표 키 · HUD 안내에 표시 · Space 점프와 겹치지 않음).
- **BUG-0064 기록부의 절 번호**: `BUG-0064.md` · D-114는 "GAME_DESIGN §7.5 규칙 ②"라 적지만 규칙 ②는 **7.6절**(ID 메모 5절 ③과 같은 지적). 이번에 다시 쓴 곳도 7.6절이다. BUG-0064 파일은 내 소유가 아니라 그대로 둠.

## 7. 어긋남 (정본 ↔ 코드 · 메모)

1. **CR-I0-1 · CR-I0-4의 절 번호**: I0 메모는 "ARCHITECTURE §5.13(ProgressionService) · §5.6(시계)"라 쓰지만 5.13절은 ModuleProbePort, 5.6절은 ClockPort다. ProgressionService = 5.14.10절, UIManager = 5.15절. 실제 자리에 넣었다. `get_achievement_unlocked_at`은 ProgressionService가 아니라 **ProgressView**(`core/domain/save/progress_view.gd`)에 있어 5.14.7절 ProgressView 목록에 넣었다.
2. **시점 돌려 보기(N-PC-04)**: PC 메모는 "쓰는 곳이 없음"이라 하지만 코드에서 편집기(`coding_editor_screen.gd`)가 `gameplay.allow_camera_rotate`를 읽고 켜졌을 때 보드 돌려 보기 단추를 보인다. 다만 그 값을 켤 곳(설정 · 보호자 공간)이 없어 늘 기본값 끔이다. WF-11에는 코드대로 적었다.
3. **D-119 "GAME_DESIGN §7.2 ④ 고침"**: 7.2절 ④는 이미 반말이었다("한 단계씩 따라가 봤어 · …"). 해요체는 WF-13과 로캘 `localization/ko/guide.json`(F2 몫)에만 있었다. GAME_DESIGN에는 추적 한 줄만 더했다.
4. **정본에 없는 UIManager 공개 이름**(요청 밖 — 다음 동기화 후보): `get_theme` · `get_text_size` · `is_high_contrast` · `get_theme_options` · `apply_text_size` · `apply_high_contrast` · `get_top_screen` · `has_screen` · `get_toast_queue_size`. 이번에는 N-CS-08의 `show_achievement_toast`만 ARCHITECTURE 5.15절에 넣었다.
5. **정본이 코드보다 앞선 곳(0.3.1 대기)**: 5절 ⑦ 목록 — F1 · F2 · F3 병합 전 main 코드는 아직 옛 동작이다(예: 모달 초점 돌려주기 없음 · 쉬어 가기가 스택만 봄 · 도장 글 해요체 · 방울 보너스 표시 없음).
6. **보통 모드 포커스 링(해소)**: UI_UX_SPEC 7.1절 `focus`가 "안쪽 흰 3 px + 바깥 3 px"였는데 코드(`presentation/ui/theme/theme_factory.gd` — 테두리 하나 `focus_px` 3 · `ink`)는 바깥 링만. 정본을 코드에 맞췄다(브리프 5절 2). 3D 그림 위 링 대비는 창 실측 대기(Q-D-3) 그대로.
7. **RW-T19 ④와 RA-08(구별만)**: 업적이 세는 범위 = 설치된 모든 월드(RA-08), 시험 ④가 세는 문턱 = 내놓는 네 섬(CR-I0-14). 둘 다 맞는 말이라 TEST_PLAN에 구별 문장을 넣었다.
8. **WF-11 정보 탭(어긋남 아님)**: "폰트 라이선스(OFL 전문 보기)"는 이미 정본에 있다 — BUG-0084는 코드가 정본을 따라오는 일이다.

## 8. 하지 않은 것 (지시대로)

- 코드 · 시험 · 로캘 · `docs/module-system/schema/**` · 기존 BUG 파일(INDEX 밖) · 월드 짝 문서(`docs/game-design/worlds/**`)는 손대지 않았다.
- F1 · F2가 정하는 것(BUG-0079 키 · BUG-0080 이름 · BUG-0083 코드 · BUG-0081 꼴 · BUG-0085 상한)은 정본에 지어 넣지 않았다 → 5절.
- BUG-0064 몸 색은 바꾸지 않았다(D-114 — 규칙 문장만 다시 씀, 문턱 = 제안 · 실측 대기).
- 계획 ID를 더하지 않았다 — 664 그대로.

## 9. 실행한 명령 · 결과

| 명령 | 결과 |
|---|---|
| `git merge-base --is-ancestor bc279ea HEAD` · `git status` (시작) | 참 · 깨끗 |
| `python3 docs/_shared/review/r1/run_all.py > build/scratch/ID2/r1.log 2>&1; echo $?` (시작 · 문서마다 커밋 전 · 마지막) | 매번 종료 **0** · `checks=192 passed=192 findings=0 (CRITICAL 0 / MAJOR 0 / MINOR 0) known-excluded=1` · `R1 ALL PASS` |
| `python3 docs/_shared/review/r2/run_all.py > build/scratch/ID2/r2.log 2>&1; echo $?` (마지막) | 종료 **0** · 글 길이 검사 58개 위반 0 · `out/req_coverage.json` · `out/text_length.json`이 다시 쓰여 `git checkout docs/_shared/review/r2/out/`로 되돌림 |
| `python3 -I tools/ci/extract_planned_tests.py --repo . --out build/scratch/ID2/planned.json` (마지막) | `R4 ALL declared=664 extracted=664 ok` · `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| 커밋마다 더한 줄 검사(로컬 절대 경로 · 기계 이름 · 사용자 이름) | 0건 |
