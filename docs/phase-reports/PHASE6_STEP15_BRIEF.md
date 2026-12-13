# Phase 6 단계 1.5 작업자 브리프 — P6-I0 통합 · Core 0.3.0 (Queen, 2026-12-13)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `PHASE6_NOTES_I0.md` · 커밋 신원·끝 두 줄 · 개인 경로 0 · R1 함정). 계획 = `PHASE6_PLAN.md`, 결정 = BRIEF D-110~D-115, 단계 1 결과 = `PHASE6_NOTES_{S,T,PR,SN,AX,AR,ED,CS,LG,PC,EX}.md`(main에 병합됨) · 콘텐츠 `PHASE6_NOTES_C.md`(가지 — `git show worktree-agent-a068073fe57c76d26:docs/phase-reports/PHASE6_NOTES_C.md`). 변경 요청 배정 = `PHASE6_STEP1_BRIEF.md` 5절 + 이 브리프 3절.

## 1. 목표와 소유

- 단계 1(1a · 1b) 12개 가지를 합친 main에서 **작업자들이 서로에게 남긴 연결을 잇고**, 콘텐츠 가지가 필요로 하는 Core 몫을 **태그 전에** 찾아 넣고, **실제 셸 대리 점검 한 바퀴를 태그 전에** 돌려(P5 교훈 — 동결 뒤 대리 점검이 CD-1~CD-4를 찾아 PATCH가 두 번 생겼다) 어긋남을 고친 뒤 **Core 0.3.0**을 만든다.
- 이 단계는 **너 혼자** 코드를 고친다 — 소유 = `core/**` · `presentation/**` · `localization/**` · `assets/**` · `project.godot` · `tests/**` · `tools/**` · `CHANGELOG.md` · `docs/quality/defects/**`(상태 칸) · 메모. **정본 문서(`docs/architecture/**` · `docs/game-design/*.md` · `docs/quality/TEST_PLAN.md` · `docs/module-system/**`(스키마 사본 제외) · `docs/performance/**`)는 같은 때 도는 P6-ID(정본 동기화)가 고친다** — 정본을 바꿔야 하면 메모 "정본 요청"에 적는다(스키마 사본 `docs/module-system/schema/**` 재생성은 너).
- `modules/**`는 고치지 않는다(G-1′ — 콘텐츠는 단계 2에 월드별로). 미리 합치기 가지에서만 만진다.
- 판정 원칙(P4-I1 교훈): 제품이 맞으면 시험 준비를 고치고, 제품이 틀리면 제품을 고친다. 판정 뜻을 약하게 하지 않는다. 화면 시험은 그려진 값 · 실제 목적지 · 키보드 길. 고친 곳은 변이로 판별력.
- R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다. 하드코딩 문장 금지(ko·en 함께). 정적 타입 경고 = 오류.

## 2. 콘텐츠 미리 합치기 (태그 전에 Core 요청을 다 찾는다)

- 버리는 가지(`p6-i0-content-probe` — **병합·push 금지**)에 main + 콘텐츠 가지 `worktree-agent-a068073fe57c76d26`(W1~W4 바람방울 32 · W4 s12 다시 만들기)을 합치고, Core 버전을 임시로 0.3.0, 네 모듈 `minimum_core_version` 0.3.0 · `theme.music` = `core.music.{island,factory,forest,space}`(SN 키)로 두고 `run_ci.sh --phase 6`(headless — 판정은 참고)을 돌린다. 실패마다 **Core 몫인지 콘텐츠 몫인지** 가른다 → Core 몫은 네 가지(main 기준)에서 고치고, 콘텐츠 몫은 메모 "콘텐츠 요청"(어느 월드 · 무엇)으로.
- 이 가지에서 실제 4월드 바람방울 32개가 허브에 보이고 주워지고(EX 줍기 판정 = 수평 ≤ 0.8 m · 높이 0.3~1.8 m), 월드 보너스 30 코인 · `core.ach_bells_all`이 실제 흐름으로 나오는지 본다(대리 점검 4절에서 같이).

## 3. 할 일 (Queen이 모은 목록 — 번호를 메모 반영표에 그대로)

**조립·연결**
1. CR-AX-1 = CR-PR-1 `composition_root.gd`: `AppServices.speech` = `GodotSpeechAdapter`(시험은 `overrides["speech"]`). 그 뒤 제품에서 🔊 · 설정 읽어 주기 줄이 음성이 있을 때 보이는지(창 — 이 Mac은 한국어 음성 9개) · headless에선 숨는지.
2. CR-PR-2 `StageOutcomeService.conclude`: `facts.blocks_used_ids`를 StageEvaluator의 정적 함수 `block_ids_of`(이번 프로그램)로 채움(R1 API-USE가 정적 함수를 못 봐 호출 꼴을 풀어 씀) → 블록 업적 6개가 제품에서 열린다(시험: 실제 흐름으로 `core.ach_block_repeat` 하나 이상).
3. CR-PR-3 저장을 불러온 뒤 `evaluate_achievements(&"load")` → `save_now` → 알림 사건(옛 저장이 이미 조건을 채웠으면 한 번만).
4. CR-PR-4 + CR-PC-3 플레이 시계 · 쉬어 가기 시계 조립과 호출(`AppServices` 필드 · `Main`/`App` — 메뉴 · 일시정지 · 창 떠남은 세지 않음, 끝낼 때 털어 넣기). 두 시계의 "안 세는 때"가 같은 규칙인지 한 곳에서.
5. CR-CS-4 · CR-CS-5 ProgressionService 공개 질의(레벨 진행 · 업적 받은 날) → 보코 상태 화면이 core 데이터·저장을 직접 읽던 것을 바꿈.
6. 화면 등록: CR-LG-1 `learning_guide` · CR-PC-2 `parent_corner` · `break_reminder`(MODALS) · CR-LG-2 `test_screen_hit_areas.gd` NO_PRIMARY · CR-LG-3 · CR-PC-7 `screen_tour` 상태(배움 노트 다섯 탭 · 보호자 공간) · 키보드 차례 검사 다시. 등록되면 일시정지 📖 · 메인 메뉴 👪가 보인다(LG·PC가 "등록 전엔 숨김"으로 만듦) — 실제로 열리는지.
7. 입구: CR-PC-4 설정 👪 · CR-LG-6 월드맵 📖 · CR-LG-5 허브·일시정지에서 이야기 다시 보기 허용 · CR-LG-4 퍼즐 `_open_target` → `ui.push(&"learning_guide", {tab, stage_id})` + 실행 중 비활성.
8. CR-PC-1 지우기 함수 주입(안 A — `app.gd` 한 줄, R-19 규칙 그대로 · Q-PC-1) → 보호자 공간 지우기 칸이 제품에서 보인다(쓰기 가능한 저장 · 메인 메뉴에서 열었을 때만).
9. CR-CS-1 · CR-EX-2 허브 보코 · CR-CS-2 퍼즐 보코에 `loadout_resolver` 한 줄씩(`PuzzleStage._build`의 `rig = factory.create(BOKO_RIG_KEY)` 바로 뒤 — AR 메모) → **IT-SL-13의 "P6 변형"을 걷고 실제 리그로**.
10. CR-CS-3 `ui_manager.sfx_requested` → AudioManager · CR-SN-4 끝낼 때 소리 멈추고 ≥ 100 ms 뒤 종료(앱 몫 — 실제 사운드 카드에서 끝낼 때 경고).
11. CR-EX-1 미션 패널이 `args.start_mission`을 불러 "수락 → `mission_intro` 컷신 → 스테이지"(Q-EX-1).
12. 👕 글 키 하나로(Q-EX-2 · CR-CS-6 — CS `character.json`과 EX가 쓴 `core.ui.hub.boko_name` 중 정본 표의 `core.ui.character` 쪽으로, 중복 키 0).
13. CR-EX-3 바람방울 메시·fx가 AR이 넣은 실제 키(`core.mesh.wind_bell` 등)를 쓰는지 — `procedural:` 대체 길 걷기.
14. CR-AX-4 남은 몫: 로딩 · 코치 · 컷신 오버레이(검정 페이드 · 구름)의 직접 그리는 색 → `BokoPalette`(고대비).
15. CR-ED-7 `NewBlockArt` 띠(16 px · 고정 80 px 폭 · 상수 색) → 긴 번역·xx·고대비에서 넘치지 않게 · CR-ED-8 `test_read_aloud.gd`의 죽은 "P6 변형" 갈래 걷기.
16. 새 꾸미기 7개 `visual.color` null(AR 요청 — `cosmetics.json`).
17. CR-T-1 `app.gd` `--dev-edit`(실행 없이 초안 고치기 — `kill_harness.sh` draft 모드가 실제 편집을 하게, T 메모).
18. 결함 기록부 상태: BUG-0063(`module.discover_ms` 로그 — PR) · BUG-0059(en 허브 문장) · BUG-0022(EX 메모 CR-EX-4) → `수정됨`(표 한 줄 — 게이트 CI 뒤 `검증됨`). 새로 찾은 결함은 BUG-0065부터 파일.

**검증 · 태그 전**
19. **실제 셸 대리 점검 한 바퀴**(`tools/development/auto_playcheck/**` — P5-D 도구를 이어 씀, 이 단계 소유): 미리 합치기 가지에서 새 게임 → W1 몇 스테이지 → 업적 알림 · 레벨 업 → 상점에서 사기 → 입기 → 허브·퍼즐 보코에 보임 → 바람방울 줍기 · HUD 수 · 월드 보너스 → 보코 상태 화면 네 탭 → 배움 노트 다섯 탭 → 보호자 공간(2초 꾹 · 진행 요약) → 쉬어 가기(가짜 시계 · 퍼즐 실행 중 미룸) → 읽어 주기(가짜 포트) → 다시 보여 주기 🎬. **키보드만**으로 한 번 더(📖 · 👪 · 👕 입구 포함). 찾은 것 = 메모 "대리 점검" 표(CD-P6-nn: 무엇 · 재현 · Core/콘텐츠 · 고침). 이 점검은 MAN-P6-01(사람 전체 플레이)을 **대신하지 않는다**.
20. 창 모드 + 조합: 새 화면(보코 상태 · 배움 노트 · 보호자 공간 · 쉬어 가기 · 바람방울 HUD · 새 블록 카드 · 🔊)을 Expanded·Compact · ko·en·xx · `large` · 고대비 켬/끔으로. **화면 잠금**: `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked` — 잠겨 있으면 headless까지 하고 "창 확인 대기"로 남긴 뒤 보고(Queen이 사용자에게 부탁). 풀려 있으면 `caffeinate -dimsu tools/ci/run_ci.sh --phase 6 --windowed --w2`(주 모니터 ≥ 2560×1440 — `run_windowed_gate.sh --preflight`로 먼저 확인).
21. **Core 0.3.0**: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · CHANGELOG `[0.3.0]` 절(이름으로: 꾸미기 23 · 상점 · 업적 25 · 바람방울 `hub.collectibles` · 저장 선택 필드(v1 그대로) · 소리 31 · 음악 6(CC0) · 읽어 주기 포트 · 고대비 · 색 무늬 · 새 화면 4 · 클릭 이동 · 다시 보여 주기 · 이 단계 수정) · 버전 글자 단언 고침. 태그는 Queen.

## 4. 검증 · 끝낼 때

- 마지막 커밋 위에서 `tools/ci/run_ci.sh --phase 6 --rehearsal`(깨끗한 트리): 시험 실패 0 · R1 missing = IT-SL-07 · IT-SL-08 · SCN-06(단계 3 몫)뿐 · PR1 PASS · M1~M7 · S1 · V12 · CU1 PASS(창 9 미실행만 R3). 미리 합치기 가지에서 `--phase 6` 다시 — 남은 실패가 모두 "콘텐츠 요청"으로 설명되어야 한다. 정본 요청을 적었으면 R1·R2 0(메모만).
- 메모 `PHASE6_NOTES_I0.md`(반영표 1~21 · 미리 합치기 결과표 · 대리 점검 표 · 콘텐츠 요청 · 정본 요청 · 다르게 한 곳 · 돌린 명령과 결과 · Queen 결정 요청)를 커밋. 최종 응답 40줄 이하. **push 금지.**

## 5. P6-ID 정본 동기화 (I0와 같은 때 — 정본 문서만)

- **소유**: `docs/architecture/**` · `docs/game-design/*.md`(월드 짝 문서 `worlds/**` 제외) · `docs/quality/TEST_PLAN.md` · `docs/module-system/**`(스키마 사본 `schema/**` 제외 — I0) · `docs/performance/**` · `docs/coding-system/**` · 메모 `PHASE6_NOTES_ID.md`. 코드·시험·로캘은 고치지 않는다. 문서마다 판 올림 + 변경 이력 한 줄(그 문서의 꼴 그대로, 한국어 · 짧은 문장).
- **할 일**: 단계 1 작업자 메모의 "정본과 다르게 한 곳"(N-…) 가운데 **Queen이 받아들인 것**(BRIEF D-114 · D-115 · `PHASE6_STEP1_BRIEF.md` 5절)을 정본에 옮긴다. 받아들이지 않았거나 Queen 결정이 없는 N-…은 옮기지 않고 메모 "Queen 확인 요청"에. 적어도:
  1. CR-ED-1 · 2 · 5: UI_UX_SPEC §5.5 · §5.6 · §5.11(긴 프로그램 접기·넘김 · 칩 말풍선 자리 · 목표 요약 양) · ARCHITECTURE §5.11 `ExecutionController.replay`(평가·보상·통계 없음) · U-UX-16 닫기 · Q-ED-1(다시 보여 주기 꽃가루 없음) · Q-ED-2("NEW" 띠 = 그 실행 동안만).
  2. Q-AR-3: ARCHITECTURE §9.1 CharacterRig 계약에 `set_reduce_motion` · `reset_idle_timer`(Q-AR-2 두리번 = 리그 쉬는 시간 + 입력 때 다시 셈).
  3. CR-PR-7 · Q-PR-2 `save_write_failed` 결과 코드 · Q-PR-1 GAME_DESIGN §7.6 상점 "열림" = XP 문턱 370 · 715 · 1030(이유: Core에 module_id 없이 · 월드가 빠져도 영영 잠기지 않음) · N-PR(동그란 안경 `socket: face` · 기본 꾸미기를 입으면 그 슬롯 null · 플레이 시계는 멈출 때 털어 넣음 · 업적 설명 21개 새로 씀).
  4. CR-CS-7 · Q-CS-1~4: UI_UX_SPEC WF-12(키 이름 · 화면 안 구매 확인 상자 · 모달에서 Backspace ≠ 뒤로(Esc는 닫음) · 월드맵 윗줄 넘치면 아이콘만 · 🎬 차례 · `{coins}`).
  5. CR-PC-5 · 6 · Q-PC-1~4: WF-11(입구 글 · 한 줄 스크롤 배치) · WF-14 §3 지우기 차례 = 3초 꾹 → 확인 · 메뉴에 있는 동안 된 쉬어 가기는 놀이를 다시 할 때 · 약속 문장(결제·광고 낱말 대신).
  6. LG N-LG(키 이름 · 등록 전 숨김 · 반복 그림 한 장 · 튜토리얼 다시 보기 = 노트 안 카드 · 학습 목표 ✔ 기준).
  7. EX: 클릭 이동 = 곧게 걷기 · 막히면 멈춤(내비게이션 메시 U-UX-15 = v1.1 미룸) · HUD 「방울 {count}」 · 줍기 판정(수평 ≤ 0.8 m · 높이 0.3~1.8 m — DATA_MODEL `hub.collectibles` 옆) · 런타임 `REF_MARKER_WRONG_TYPE`(MODULE_SYSTEM 코드 표) · 미션 시작 = 수락 → 컷신 → 스테이지.
  8. AX: 고대비 포커스 링 = 바깥 4 px만 · 경고·실패 패널 채움 · 목표 칩 무늬 없음(Q-AX-1) · 식 블록 띠 없음(Q-ED-3 — 모양이 색 아닌 구분) · 읽어 주기 = 그 언어 첫 음성.
  9. SN: 스위치 필요 = "없음" 소리(Q-SN-1) · 엔딩 = 한 곡(메들리 미룸) · 출력 장치 없으면 소리 안 냄 · 음악 3곡 2.0~2.2 MB(상한 2.5 MB — 예산 표는 단계 4 M).
  10. GAME_DESIGN §5.1 원칙 4 · §5.3 표 아래 주석의 옛 W4 s12 글 → 새 s12(`PHASE6_NOTES_C.md` — 덫 스위치 · 팔레트 23 · par 17/35 · 한도 19 · "탐색 범위 안에서 필요"(증명 아님, Q-C-1)).
  11. T: 창 게이트 주 모니터 ≥ 2560×1440(배율 1 — Retina 막음, Q-T-2) · `--preflight`.
- **하지 않는 것**: BUG-0064(보코 몸 색 규칙)는 단계 3 측정 뒤 단계 6 — 지금은 GAME_DESIGN §7.5 규칙 ② 옆에 "BUG-0064 — 지킬 수 없음이 확인됨, 다시 씀 예정" 한 줄만. 계획 ID 수 불변(`total=664 r4=pass`).
- **끝낼 때**: R1 · R2 종료 0(R2 `req_coverage.json` 되돌림) · 추출기 664. 메모(반영표 — 출처 N-…/CR-… ↔ 문서 · 절 · 판) 커밋. 최종 응답 40줄 이하. **push 금지.**
