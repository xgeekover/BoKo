# Phase 6 단계 3 작업자 브리프 — P6-T 게이트 시험 · P6-D 자동 대리 점검 (Queen, 2026-12-13)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` 2절·3절(커밋 신원·끝 두 줄 · 개인 경로 0 · R1 함정). 계획 = `PHASE6_PLAN.md`(작업 분해 3단계 행), 조사 = `PHASE6_SURVEY_TESTS.md`(B절 161·162 · E-4 시간 · 160줄 근처 "리허설 다섯째 월드" 주의) · `PHASE6_SURVEY_STRUCTURE.md`, 결정 = BRIEF D-110~D-116, 앞 단계 결과 = `PHASE6_NOTES_{T,I0}.md`(I0 대리 점검 3절 · 대본 `p6_tour`·`p6_menu`·`p6_kbd`·`p6_bells`).

## 1. 지금 상태와 큰 규칙

- **Core 0.3.0 태그**(`core-v0.3.0` = `de6e2e3`). 태그 뒤 `core/ presentation/ localization/ assets/ addons/ project.godot`를 고치면 **Core PATCH**(0.3.x)다. 이 단계 작업자는 **Core 파일을 고치지 않는다** — 예외는 P6-D의 `presentation/app/debug/ui_tour.gd` 하나(개발용 순회 — 계획 3단계 행). 그것도 메모 "태그 뒤 Core 변경" 표에 사유와 함께 적는다(Queen이 단계 6에 0.3.1로 묶는다). 고쳐야 할 제품 결함은 멈추지 말고 메모 "Core 결함"(재현 · 원인 · 제안 · 새 BUG 번호는 Queen이 매김)으로.
- **`modules/**`도 고치지 않는다**(콘텐츠 결함 = 메모 "콘텐츠 결함" → G-1′).
- **콘텐츠가 이 단계 도중에 main에 들어온다**: P6-C가 같은 때 월드별 G-1′ 가지(`p6-c-w1`~`w4` · `p6-c-rest`)를 만들고 Queen이 main에 병합한다(바람방울 32 · `theme.music` · W4 s12 다시 만들기 · `minimum_core_version` 0.3.0). 그 전에는 버리는 가지에 콘텐츠를 합쳐 개발해도 된다(`worktree-agent-a068073fe57c76d26` 또는 `p6-c-*` — **병합·push 금지**). Queen이 "콘텐츠 병합 끝"을 알리면 `git merge main` 뒤 끝 검증을 한다.
- 판정 원칙(P4-I1): 제품이 맞으면 시험 준비를 고치고, 제품이 틀리면 결함으로 보고한다. 판정 뜻을 약하게 하지 않는다. 화면 시험은 **그려진 값 · 실제 목적지 · 키보드 길**. 저장을 직접 꾸며 상태를 만들지 않는다(VR-2 — 시작 견본은 되지만 바꾸는 것은 게임 흐름으로). 변이·고장 넣기로 판별력을 보인다.
- **월드 열거 = 출시 월드 목록**(`content_rules.json` `release_worlds` · `TestModuleRoots.release_worlds()`) + 표에 없는 월드 = 경고. 리허설(PR1)이 다섯째 월드를 꽂고 C6를 한 번 더 도는데 결과가 달라지면 안 된다(P5 D-100 · D-106 사례).
- R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다(시험·도구는 실제 id를 써도 되나 고정 목록 단언 대신 열거).
- 두 작업자는 같은 파일을 고치지 않는다(2절·3절 소유). 다른 쪽 파일이 필요하면 메모 요청.

## 2. P6-T 게이트 시험 (소유 = `tests/scenario/**` · `tests/integration/save/**` · `tests/fixtures/**` · 메모 `PHASE6_NOTES_T.md`에 "단계 3" 절을 덧붙임)

1. **SCN-06 `test_full_game_autoplay`**(TEST_PLAN — headless · REQ-PROC-161 ①): 새 게임 → 출시 4월드 44스테이지를 **한 저장으로 이어서**(SCN-04 · SCN-07 몸통 재사용 — 화면 단추 `pressed` · 입력 의도 · 편집 연산) → 보상 · 업적(흐름이 실제로 여는 것 — 알림과 저장 둘 다) · 상점 구매(보코 상태 화면에서) · 장착 → 허브·퍼즐 보코에 실제로 입혀짐 → **실제 파일 저장**(격리 폴더의 `FileSaveStorage`) → 다시 조립 → 상태 동일(7항목 + P6 선택 필드). `timeout` 인수(조사 E-4 — 약 2,400,000 ms, 실측으로 정함). P7이 "SCN-06 3회"를 쓰므로 되풀이해도 같은 결과.
2. **IT-SL-07 `test_each_of_seven_items_persists`**(REQ-PROC-162): 원문 §11.1 7항목(설정 · 완료 월드 · 완료 스테이지 · 획득 보상(코인 · 꾸미기 · 업적 · 바람방울) · 경험치 · 캐릭터 설정(장착) · 진행 중 미션)을 **게임 흐름으로 하나씩** 바꿈(표 구동 7행) → 다시 조립 → 각각 복원. 바람방울은 허브에서 실제로 걸어가 주움(EX 줍기 판정 — 수평 ≤ 0.8 m · 높이 0.3~1.8 m).
3. **IT-SL-08 `test_kill_mid_session_recovers`**: 1a에 만든 `kill_harness.sh mid`를 시험 함수로(IT-SL-10 꼴 — 하위 프로세스). I0가 넣은 `--dev-edit`(CR-T-1)로 draft 지점이 **이번 실행 안에서 편집한 초안**을 디바운스 저장 → SIGKILL → 다시 실행 → 마지막 확정 상태 · 손상 0 · P6 선택 키 보존까지.
4. Q-T-1: 견본 모듈 `minimum_core_version` — 태그가 생겼으니 바람방울을 쓰는 견본은 0.3.0으로(쓰지 않는 견본은 그대로 · 이유를 메모에).
5. 시간: SCN-06 · IT-SL-07 · IT-SL-08 실측 초와 C6 증가분을 메모에(단계 4 M이 CI 한도를 정한다).

## 3. P6-D 자동 대리 점검 (소유 = `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd`(1절 예외) · `tests/unit/tools/test_uxh_check.gd` · `tests/integration/ui/test_screen_hit_areas.gd` · 메모 `PHASE6_NOTES_D.md`)

1. **전체 한 바퀴(실제 셸)**: 새 게임 → 4월드 끝(기준 해답 · 월드 완료 흐름 · W4 끝 화면) → 상점 구매 · 장착 → 허브·퍼즐 보코에 보임 → 업적 알림 · 레벨 업 → 바람방울 32(월드 보너스 · `core.ach_bells_all`) → 보코 상태 네 탭 → 배움 노트 다섯 탭 → 보호자 공간 → 쉬어 가기 → 읽어 주기(가짜 포트) → 다시 보여 주기 🎬. **키보드만**으로 한 번 더. I0 대본(`p6_*`)을 이어 쓰고, 대본은 **월드 데이터에서** 만든다(고정 월드 목록 없이). 이 점검은 MAN-P6-01(사람 전체 플레이)을 **대신하지 않는다** — 메모에 그렇게 적는다.
2. **`ui_tour.gd` 데이터 구동 + 새 화면**(보코 상태 · 배움 노트 · 보호자 공간 · 쉬어 가기 · 방울 HUD · 새 블록 카드 · 🔊) — 실제 데이터 인수로 연다(빈 `{}` 금지 — P4 교훈).
3. **`tap_blocked` 승격**(조사 구조 표 31번 · D-105 Q-I2-2): 대본의 `tap_blocked`를 ④ not_found 판정으로.
4. **고대비 · `large` · xx 조합**(UX-H13 "판정 불가" 해소): `ui_check`·`uxh_check`가 고대비 켬/끔 × 글자 크기 × ko·en·xx로 돌고, 대비 · 잘림 · 포커스 링을 숫자로 낸다.
5. CR-AX-6 `test_uxh_check.gd` 머리말 낡은 글 · CR-AX-7 화면 순회가 **넘겨 본 뒤** 히트 영역을 잰다(`test_screen_hit_areas.gd`).
6. **BUG-0064 실측**(Q-AR-1): 네 월드 허브·퍼즐에서 보코 몸과 타일 윗면이 **실제 화면에서** 얼마나 갈라져 보이는지(윤곽 · 그림자 · 얼굴판 포함 — 실루엣 가장자리 명도 차 · 대비) 재는 도구를 만들고, 기본 산호색 + 몸 색 꾸미기 전부를 잰다. 렌더가 필요하므로 **창 모드** — 화면이 잠겨 있으면(`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`) 도구와 headless 몫까지 하고 "창 확인 대기"(Queen이 풀리면 돌린다 — 돌리는 명령 한 줄을 메모에). 결과로 단계 6이 규칙 ②를 잴 수 있는 꼴로 다시 쓴다(제안을 메모에).
7. **고장 넣기**(P4-FT 꼴): 대본이 실제 결함을 잡는지 일부러 넣은 고장 몇 개로(되돌림 · 커밋 안 함) — 메모 표.
8. 창 몫(1의 창 한 바퀴 · 4 · 6)은 화면이 풀려 있을 때 `caffeinate -dimsu`로. 잠겨 있으면 "창 확인 대기".

## 4. 검증 · 끝낼 때 (둘 다)

- 콘텐츠 병합 뒤 main을 합친 마지막 커밋 위 깨끗한 트리에서 `caffeinate -dimsu tools/ci/to 7200 tools/ci/run_ci.sh --phase 6`: 시험 실패 0 · CU1 · M3(`modules=4 errors=0`) · S1 44 PASS. P6-T는 `--rehearsal`도 한 번(PR1 PASS diffs=0 — 새 시험이 다섯째 월드에 흔들리지 않음)이고 R1 missing **0**이어야 한다. P6-D는 R1 missing = IT-SL-07 · IT-SL-08 · SCN-06(T 몫)이어도 된다. 그 밖 실패는 R3(창 모드 미실행)뿐.
- 메모(반영표 · 돌린 명령과 결과 · 고장 넣기 표(D) · 태그 뒤 Core 변경 · Core 결함 · 콘텐츠 결함 · Queen 결정 요청) 커밋. R1·R2 종료 0. 최종 응답 40줄 이하. **push 금지.**
