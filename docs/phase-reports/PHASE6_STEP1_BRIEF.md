# Phase 6 단계 1 작업자 브리프 (Queen, 2026-12-13)

> 단계 1 작업자(1a: P6-PR · SN · AR · AX · ED · T + 콘텐츠 가지 P6-C / 1b: P6-CS · LG · PC · EX)가 **작업 전에 끝까지** 읽는다. 계획 정본 = `PHASE6_PLAN.md`(작업 분해 · 부록 A Queen 결정), 계약 = 단계 0 P6-S 병합 `b757201`(반영표·예약·스텁·ID 제안 = `PHASE6_NOTES_S.md`), 결정 기록 = `docs/_shared/BRIEF.md` D-110~D-113. 이 브리프와 PLAN이 어긋나면 **이 브리프가 이긴다**.

## 1. 순서

| 묶음 | 작업자 | 언제 | 왜 |
|---|---|---|---|
| **1a** | **T** 시험 준비 · **PR** 진행 Core · **SN** 소리 · **AX** 접근성 · **AR** 아트·애니 · **ED** 편집기 · (가지) **C** 콘텐츠 | 지금 | 계약(스텁)만 보고 시작할 수 있다 |
| **1b** | **CS** 보코 상태 · **LG** 배움 노트 · **PC** 보호자 공간 · **EX** 탐험 | **P6-PR 병합 뒤**(Queen이 띄움) | 실제 ProgressionService · 카탈로그가 필요 · `ui_manager.gd` 소유가 AX(1a) → CS(1b)로 넘어감 |

- 병합 순서(Queen): T → PR → SN → AX → AR(`asset_keys.json` 메시 줄은 SN 병합 뒤 main을 따라잡고 넣는다) → ED. 병합마다 main CI. 1b는 PR 병합 뒤 시작, 병합 순서 CS → LG · PC · EX.
- **공유 파일 소유 = 조사 `PHASE6_SURVEY_STRUCTURE.md` D.3 그대로, 한 곳만 바꿈(D-113)**: `project.godot` 1a = **AX**(읽어 주기 `audio/general/text_to_speech` 줄이 꼭 필요). SN은 버스를 코드로 만든다(`audio_manager.gd`가 이미 `AudioServer.add_bus`) — 그래도 `project.godot`가 필요하면 변경 요청 → I0. 저장 견본 `tests/fixtures/**` = **T**(조사 D.2 PR 행의 `tests/fixtures/saves/v1/**`는 T로 옮김 — PR은 T에 요청하거나 자기 시험 파일 안에 사전 데이터로).
- **C는 main에 병합하지 않는다**(단계 2 — `core-v0.3.0` 태그 뒤 월드마다 G-1′). 단계 1 동안 가지에서 설계·데이터를 만들고, 필요한 Core가 main에 들어오면 main을 가지에 병합해 검증한다.

## 2. 공통 규칙

- `PHASE4_STEP2_BRIEF.md` **§2 · §3 그대로**(P4 → P6로 읽는다): 자기 worktree에서만 · 기준 커밋 확인(`git merge-base --is-ancestor <지시문의 기준 커밋> HEAD`, 아니면 `git merge --ff-only main`, 그래도 안 되면 멈추고 보고) · 임시 파일 `build/scratch/<글자>/` · 메모 `docs/phase-reports/PHASE6_NOTES_<글자>.md` 단계마다 갱신 · 커밋 신원·끝 두 줄 · push 금지 · 더한 줄에 로컬 절대 경로 0 · 새 `.gd`는 `.uid`와 함께 · 소유 밖 = "변경 요청" · `## @test-id` 태그 · 원문 §16(실행 안 한 시험을 통과라 쓰지 않음 · Mock/실물 구분 · 스텁은 스텁이라 적음) · 알려진 함정(R-8 module_id 문자열 금지 · 모듈 씬 스크립트 금지 · 하드코딩 문장 금지 · 정적 타입 경고 = 오류 · 창 시험 · 부하 거짓 실패 · R1 버릇 · zsh `:t`).
- **zsh 함정 추가**: 셸 루프 변수 이름에 `path`를 쓰지 않는다(zsh에서 `PATH`와 묶여 명령을 못 찾는다).
- **CI**: 중간에는 자기 시험만(`tools/ci/run_tests.sh` 일부 — 여러 작업자가 동시에 돈다). **끝낼 때 한 번** 깨끗한 커밋 트리에서 `tools/ci/run_ci.sh --phase 6`. 판정은 **FAIL이 정상**(다른 작업자 ID·IT-SL-07·08·SCN-06이 `missing_in_source`, 창 모드 ID `not_executed`, PR1 `not_run`). 확인할 것: ① `required_tests.json` `failed` = **0**, 자기 배정 ID가 `missing_in_source`·`not_executed`에 없음 ② 그 밖 검사(V3 · V6 · V11 · V12 · L1 · T1 · PI · CU1 · M1~M7 · S1 · G1) PASS ③ 기존 testcase(1,665)가 하나도 깨지지 않음.
- 문서를 고치면 R1·R2 종료 0. 계획 ID 합계 불변: 추출기 마지막 줄 `total=664 r4=pass`(새 ID가 필요하면 Queen에게 — 추출기 MT 범위 규칙 N-S-01).
- **새 화면·연출**: 하드코딩 문장 0 · ko·en 함께 · `reduce_motion` 대체 규칙(UI_UX_SPEC §7.7) · 번쩍임 ≤ 3회/초(REQ-UI-804) · 소리마다 화면 짝(REQ-UI-806) · 키보드만으로 닿음 · xx 의사 로캘·`large` 글자·Compact 넘침 확인(P5 CD-5 교훈) · 화면 시험은 **그려진 값 · 목적지 · 키보드 길**을 본다(R-β 판별력 교훈).
- **새 로캘 파일**은 P6-S 예약표(`PHASE6_NOTES_S.md` 3절)대로 작업자마다 따로(폴더 안 `*.json` 자동 로드).
- **외부 내려받기는 P6-SN만**(개발 중에만 · CC0 확인 · 팩 `License.txt` 동봉 · 대장 행). 다른 작업자는 네트워크 0.
- **끝낼 때 보고**(40줄 이하): 1 만든·바꾼 것 2 실제 실행 결과(run_id · 마지막 줄 · testcase 수 · 자기 ID 상태 · failed) 3 Mock 목록 4 정본과 다르게 한 곳 5 못 한 것 6 변경 요청·Queen 결정 요청 7 마지막 커밋·가지.

## 3. 작업자별 범위 · 소유 · 계획 ID

### 3.1 P6-T 시험 준비·도구 (1a — 먼저 병합)

- 저장 견본 `tests/fixtures/saves/v1/p6_optional_fields.json`(새 선택 키 셋을 든 v1 — `PHASE6_NOTES_S.md` 7.4절 꼴) · 레벨 보상 꾸미기 id만 든 옛 저장 견본(카탈로그가 들어오면 그대로 나타나는지) · 바람방울 든 **시험 전용 견본 모듈**(`tests/fixtures/modules/` — `modules/` 밖, IT-SL-14·MT 바람방울 경우용) · `kill_harness.sh` "플레이 중" 모드(허브 · 퍼즐 초안 · 실행 중 — IT-SL-08용, `ending` 모드 그대로) · `run_windowed_gate.sh` 주 모니터 ≥ 2560×1440 사전 검사(`WAITING reason=display_too_small`) + 안내문 W1 한도 2900 → 3000 · 조사 C-3 "없음 단언" 6곳을 메모에 표로(바꾸는 것은 그 기능 작업자).
- 소유: `tests/support/**`(단 `fake_speech_port.gd`는 AX) · `tests/fixtures/**` · `tests/integration/save/kill_harness.sh` · `tools/development/run_windowed_gate.sh`.
- 계획 ID: 이 단계 없음(IT-SL-07 · IT-SL-08 · SCN-06 = 단계 3에 같은 T가).

### 3.2 P6-PR 진행 Core (1a — L)

- `core/data/progression/cosmetics.json`(23 — Core 19 + 모듈 모자 4는 각 world.json에 이미) · `achievements.json`(Core 21 — `core.ach_bells_all` 코인 50) + 읽기·조립 · 스텁 11개 본문 채우기(사기 = **한 번의 저장 쓰기**로 코인·소유 · 읽기 전용 저장이면 막음 · 저장 실패면 되돌림 · 입기·벗기 · 장착 꼴 기본값 N-S-10) · **업적 판정 한 곳**(스테이지 성공 + 허브 줍기 · 이미 있으면 다시 안 줌 · 알림 사건 하나) · StageResult 보석 id·쓴 블록 → `gems_collected` · `blocks_succeeded_with` 통계 · 바람방울 줍기·저장·통계·조건 `hub_collectibles_total` · 월드 8개 보너스 코인 30(`rewards.json` `hub_collectibles_complete`) · `stats.play_time_sec` 쓰기(조립에서 시계 하나) · `hub.collectibles` 파싱·검증(기존 코드 — MODULE_SYSTEM v0.7.18) · 스키마 내보내기(`docs/module-system/schema/**` 다시 만듦) · `module.discover_ms` 제품 로그 한 줄 · 꾸미기·업적 문장(ko·en).
- 소유: `core/domain/progression/**` · `core/application/progression/**` · `core/domain/save/**` · `core/domain/stage/**` · `core/data/progression/**` · `core/domain/module/**` · `core/application/module/**` · `tools/module_validator/**` · `docs/module-system/schema/**` · `presentation/app/composition/composition_root.gd`(1a) · `localization/{ko,en}/{cosmetics,achievements,progression}.json` · 그 시험(새 파일).
- 계획 ID: **RW-T19 · RW-T20** · MT-046 · 048 · 054 · 055 · 153의 바람방울 경우(기존 표에 행 추가).
- 주의: 모듈 정의 꾸미기·업적(월드 4)과 Core 카탈로그 합치기 · 해석 안 되는 장착(모듈 빠짐) = 기본 모습 + 데이터 보존 · 저장 v1 그대로(M-1) · 0.2.2 빌드가 새 키를 지우지 않음(R-5) · E-6 이중 지급 · E-7 처음 생기는 코인 차감 길.

### 3.3 P6-SN 소리 (1a — L)

- `tools/development/audio/`(새 — Python **표준 라이브러리만**, 시드·매개변수 고정 → WAV, 다시 만들 수 있게) · 효과음 ≈ 31(GAME_DESIGN §9.9 표 키 그대로) · 음악 6(`core.music.{title,island,factory,forest,space,ending}` — CC0 OGG, `assets/audio/music/`, 대장 행: 출처 · 라이선스 · 해시) · AudioManager(음악 교차 페이드 · 경로 신호로 곡 고르기 — 월드 `theme.music` null이면 멈춤 N-S-09 · 실행 중 저역 통과·음량 변화 N-S-14 · 보드 사건 → 소리표 `sfx_for_event`(UI_UX_SPEC §6.14 규칙 ① "대응 누락 = 시험 실패") · 창 떠나면 소리 끄기 연결) · 탐험·편집기 소리 호출 · `ui_press` → `ui_tap` 하나로.
- 소유: `presentation/audio/**` · `assets/audio/**` · `assets/THIRD_PARTY.md`(1a) · `tools/development/audio/**`(새) · `presentation/editor/editor_sfx.gd` · `presentation/explore/explore_sfx.gd` · `core/data/assets/asset_keys.json`(**소리·음악 줄만**) · `tests/unit/presentation/audio/**`.
- 버스: 음악 저역 통과·음량 변화는 코드로 붙이는 버스 효과(`AudioEffectLowPassFilter`)로 — `project.godot` 소유는 AX(1a).
- 주의: 효과음 피크 ≤ −6 dBFS · 앞 무음 ≤ 20 ms(`test_sfx_levels.gd`) · WAV 가져오기 압축 = P6-S 확인(기본 QOA — `PHASE6_NOTES_S.md`) · `project.godot`가 필요하면 변경 요청(이 단계 소유 = AX) · 귀로 듣는 확인은 사람 확인 대기(통과로 쓰지 않음).

### 3.4 P6-AX 접근성 (1a — M~L)

- 고대비(UI_UX_SPEC §7.1 토큰 — 2D 테마만 · 3D·안개 그대로 · 대비 ≥ 7:1 UX-A05) · 색 무늬(블록 왼쪽 띠 · 목표 칩 — REQ-UI-801) · 읽어 주기: `core/infrastructure/platform/` 어댑터(`DisplayServer.tts_*` — 여기서만, R-16) + `tests/support/fake_speech_port.gd` + 🔊 위젯(`presentation/ui/widgets/speak_button.gd` — 음성 없으면 숨김) · 설정 스위치 보이기(고대비 · 색 무늬 · 읽어 주기 · 창 떠나면 소리 끄기 — 클릭으로 집기·지나온 길은 계속 숨김) · `project.godot` `audio/general/text_to_speech = true` · `test_port_contracts.gd`에 speech_port 4함수 · 테마 적용(`ui_manager.gd`).
- 소유: `presentation/ui/theme/**` · `presentation/ui/widgets/**` · `core/application/ports/speech_port.gd`(P6-S 스텁 — 계약을 바꾸면 메모에 이유) · `core/infrastructure/platform/**` · `presentation/menus/settings/**` · `presentation/ui/ui_manager.gd`(**1a**) · `project.godot`(1a) · `tests/support/fake_speech_port.gd` · `tests/unit/application/ports/test_port_contracts.gd` · `localization/{ko,en}/{access,settings}.json`.
- 계획 ID: **IT-LO-09**.
- `AppServices.speech` 조립 한 줄은 `composition_root.gd`(PR 소유) → 변경 요청(I0가 합침). M4에서 실제 한국어 음성 확인은 Queen 몫 — 메모에 방법만.

### 3.5 P6-AR 아트·애니 (1a — L)

- 꾸미기 메시 7(`outfit_bowtie` · `outfit_star_vest` · `acc_pinwheel` · `acc_lantern` · `acc_kite` · `hat_crown` · `acc_tangly`) · 금빛 몸 금속성 0.3 · 꾸미기 움직임(망토 · 바람개비 · 탱글이) · 바람방울 메시 · fx `core.fx.bell_glint` · `core.fx.equip_twinkle` · 애니 다듬기(★★★ 마지막 포즈 · 8초 두리번 · 새 블록 카드 그림·"NEW") · `tile_style` 무늬 4(퍼즐 타일 윗면) · 동전 원판(`piece_coin` 모양) · 아이콘 SVG(꾸미기 Core 19 · 업적 Core 21 — 자체 제작 접두 `assets/ui/icons/{cosmetics,achievements}/`).
- 소유: `presentation/procedural/**` · `presentation/characters/**`(`loadout_resolver.gd` 제외) · `presentation/puzzle/**` · `assets/ui/icons/{cosmetics,achievements}/**` · `tests/performance/budgets.json` · `tests/unit/presentation/{procedural,characters}/**` · `core/data/assets/asset_keys.json`(**메시·fx 줄 — SN 병합 뒤**).
- 규칙: 모자 앞 방향 단서 · 높이 ≤ 0.35 m · 몸 색 명도 차 ≥ 25 %(§7.6) · 예산 행 · 독자 IP(왕관·헬멧 실루엣은 사람 확인 대기) · 숲섬 허브 버섯 소품은 **고치지 않는다**(사람 확인 뒤).

### 3.6 P6-ED 편집기·퍼즐 UI (1a — M~L)

- 긴 프로그램 배치(머리줄 접기 · 가로 넘김 단추) · 칩 말풍선 패널 자리 R-1 · 첫 말풍선 높이 R-3 · 변수 칩 이름 바꾸기 키보드 · 목표 요약 `resource_at_least` 양 · 새 블록 카드 연출(AR 그림을 받는 자리) · 🔊 끼우기(미션 · 힌트 · 실패 — AX 병합 뒤 main을 따라잡고, 늦으면 I0) · **다시 보여 주기(OD-15 c) = 마지막 물결**: 즉시 실행의 평가 없는 길로 재생 API(평가·보상·통계 없음) — 보상 화면 🎬 단추는 CS(1b), 늦으면 미룸 목록.
- 소유: `presentation/editor/**`(`editor_sfx.gd` 제외) · `presentation/hud/{hint_card,failure_panel,mission_panel,board_overlay,overlay_marks}.gd` · `core/application/coding/**`(다시 보여 주기만) · `localization/{ko,en}/{puzzle,editor}.json`.
- 그 뒤 대본 `tap_blocked` → ④ not_found 승격은 단계 3 P6-D(R-1을 고친 뒤).

### 3.7 P6-C 콘텐츠 (가지 — main 병합은 단계 2)

- **W4 s12 다시 만들기**(먼저 — 가장 김): 덫 칸 + `interact`·`if` 한도로 "함수·논리 없이 10블록 ★2" 길을 막음 · P5-C5 탐색 도구(`tools/development/content/concept_search.py`) 재사용 · par · 기준 해답 · 힌트 · 함께 풀기 그대로 · 보석 수 바뀌면 `core.ach_gems_all` count 다시 셈(메모 → Queen) · 짝 문서 4.12절.
- **바람방울 자리 8 × 4월드**: W1 `adventure_island.md` 표 자리 · W2 `Bell01~08` · W3 `WindBellSpots/B1~B8`(셋은 안개 구역 — `visible_when`) · W4 새 설계 · 걸어서 닿는 자리(막힘 감시 · 충돌) · `marker` = 허브 씬 안 노드 경로(DATA_MODEL v0.7.15 예시).
- `theme.music` = `core.music.*`(SN 키 — main에 들어온 뒤) · `minimum_core_version` 0.3.0 · `module_version` 올림.
- (Could) W1 NPC 대화 훅 1개(루미) — 모듈 스크립트는 Queen 승인·로드 전 검사 대상. 늦으면 미룸.
- **갈라 두기**: 월드마다 커밋이 `modules/<id>/**`만 건드리게(G-1′는 병합마다 모듈 밖 경로 0) · 짝 문서 `docs/game-design/worlds/**`는 따로 커밋. Queen이 단계 2에 월드별 가지로 옮겨 병합한다.
- 소유: `modules/**`(가지에서만) · `docs/game-design/worlds/**` · `tools/development/content/**`.

### 3.8 1b (PR 병합 뒤 — 띄울 때 Queen이 기준 커밋을 알려 줌)

- **P6-CS 보코 상태·보상 연출**: WF-12 화면(탭 4 · 3D 미리보기 SubViewport — 닫으면 해제 · 구매 확인 — 돈·할인·"지금만!" 문구 금지) · `presentation/characters/loadout_resolver.gd`(허브 · 퍼즐 · 보코 상태 공용) · 탐험·퍼즐 보코에 장착 반영(허브 `world_hub_controller.gd`·퍼즐 `puzzle_stage.gd` 한 줄은 그 소유자에게 요청 → I0) · 레벨 업 연출 · 업적 알림 대기열(보상 화면 배지와 겹치지 않게) · 월드맵 👕 · 모달에서 Backspace ≠ 뒤로(Q-PB-13) · 보상 화면 🎬(ED API) · **새 화면 넷 등록**(`ui_manager.gd` 1b — LG·PC 씬과 같은 단계). 소유: `presentation/menus/character_status/**`(새) · `presentation/menus/reward/**` · `presentation/menus/world_map/**` · `presentation/characters/loadout_resolver.gd` · `presentation/ui/overlays/toast*` · `presentation/ui/ui_manager.gd`(1b) · `core/application/game/game_manager.gd`(1b) · `localization/{ko,en}/{character,reward}.json`. 계획 ID **IT-SL-13**.
- **P6-LG 배움 노트**: WF-13 다섯 탭(블록 사전 · 배운 것 · 탐험 일지 + 이야기 다시 보기 · 어른 설명 · 튜토리얼 다시 보기 — `seen_tips` 안 지움) · 일시정지 📖. 소유: `presentation/menus/learning_guide/**`(새) · `presentation/menus/pause/**` · `core/data/learning/**` · `localization/{ko,en}/{guide,learn}.json`.
- **P6-PC 보호자 공간·쉬어 가기**: WF-11 §2(2초 꾹 입구 · 진행 요약 · 3초 꾹 + 확인 지우기 · 섬 정보 · 저장 위치 글 · OD-30 "문제 해결" 칸 자리만) · 쉬어 가기 카드(퍼즐 실행 중엔 미룸) · 메인 메뉴 👪. 소유: `presentation/menus/parent/**`(새) · `presentation/ui/overlays/break_reminder*`(새) · `presentation/menus/main_menu/**` · `localization/{ko,en}/{parent_corner,break}.json`. 계획 ID **ES-T15**.
- **P6-EX 탐험**: 클릭 이동(OD-11 — 막힘 감시 재사용) · 바람방울 보기·줍기·HUD 수 · 길 안내 곡선 · 미션 시작·끝 컷신 호출 · 탐험 HUD 👕 · en 허브 문장 고침. 소유: `presentation/explore/**`(`explore_sfx.gd` 제외) · `presentation/hud/{explore_hud,dialogue_box,cutscene_overlay}.gd` · `presentation/hook_host/**` · `localization/{ko,en}/explore.json`. 계획 ID **IT-SL-14**(T 견본 모듈).

## 4. 받는 변경 요청 (P6-S → 각자 — `PHASE6_NOTES_S.md` 8절)

- AX: speech_port 계약 시험 · `project.godot` TTS 줄 · 어댑터 자리(R-16) — 위 3.4에 넣음.
- T: v1 견본 · 바람방울 견본 모듈 — 3.1에 넣음.
- PR: 스키마 내보내기 · 스텁 본문 — 3.2에 넣음.
- CS: 화면 넷 등록 — 3.8에 넣음.
- SN: 음악 대장 행 — 3.3에 넣음.

## 5. 1b 착수 추가 (Queen, 2026-12-13 — 1a 병합 뒤)

1a 병합: T `415d45e` · AX `5f5d315` · AR `5c498f2` · ED `b1044fa` · PR `d0596e4` · SN(main CI 뒤). 음악 6곡 CC0는 Queen이 출처 페이지를 따로 열어 확인(둘은 OGA-BY 3.0 · CC0 이중 — CC0로 씀). 1a 메모 = `PHASE6_NOTES_{T,AX,AR,ED,PR,SN}.md` — **자기에게 온 변경 요청(CR-…)을 먼저 읽는다**. 1b 기준 커밋 = 지시문.

### 5.1 1b 소유 다시 정리 (같은 단계 같은 파일 한 명)

| 작업자 | 1b에 더 받는 것 (1a 변경 요청 · Queen 결정 D-114) |
|---|---|
| **CS** | 3.8 그대로 + CR-SN-1(레벨 업 · 월드 열림 · 장착 · 코인 소리를 그 화면에서 부름) · CR-T-2(보상 화면 시험의 `core.cos_level5_hat` → 실제 카탈로그 id로 단언 바꿈) · CR-ED-6(🎬 단추 — ED의 `start_replay()` 계약, `PHASE6_NOTES_ED.md`) · CR-AX-4 중 `world_map/**`·`reward/**`·`character_status/**`의 직접 그리는 색 → `BokoPalette` · AR 붙는 자리·API(`PHASE6_NOTES_AR.md` "CS가 쓸 것") · PR API(`PHASE6_NOTES_PR.md`). **화면 등록은 `character_status`만** — `learning_guide`·`parent_corner`·`break_reminder` 등록 줄은 LG·PC가 메모에 적고 I0가 넣는다(씬 없이 등록하면 UX-A 순회가 깨짐). 허브·퍼즐 보코에 장착 반영 한 줄은 EX(허브)·AR(퍼즐)에게 요청 → 늦으면 I0 |
| **LG** | 3.8 그대로. 일시정지 📖은 `ui.push(&"learning_guide")`를 부르는 자리까지 — 등록 전엔 시험에서 씬을 직접 띄워 검증 |
| **PC** | 3.8 그대로 + CR-AX-4 중 `main_menu/**` 배경 색 → `BokoPalette`. 👪 입구·쉬어 가기 카드도 등록 전엔 씬 직접 띄워 검증 |
| **EX** | 3.8 그대로 + CR-PR-5(허브 들어갈 때 마커 노드가 없는 방울은 건너뜀 — N-S-05) · CR-AR(허브 보코 `set_reduce_motion` · 입력 때 `reset_idle_timer()`) · CR-AX-4 중 `explore/**`·`hook_host/**`·허브 HUD 색 → `BokoPalette` · CR-SN-2(바람방울 주울 때 `play_wind_bell()`) · **줍기 판정 = P6-C가 마커를 놓은 기준 그대로**(마커와 수평 거리 ≤ 0.8 m · 마커 높이가 보코 발밑 기준 0.3~1.8 m — 구 0.8 m로 재면 1.3 m 높이 마커를 못 줍는다, `PHASE6_NOTES_C.md`). IT-SL-14 = T 견본 모듈 `tests/fixtures/modules/p6_bells/sample_bells` |
| **ED(이어서)** | CR-AX-2(`SpeakSlot.mount(SpeakButton.create(...))` — 미션 · 힌트 · 실패) · CR-AX-3(블록 왼쪽 띠 `ColorPatterns.draw_band` — 목표 칩은 무늬 없음, Q-AX-1) · CR-AX-4 중 편집기·HUD 파일 색 → `BokoPalette`(블록 = 카테고리 바탕 + 3 px 검정 윤곽 + 이름 흰 판 검정 글자, UI_UX_SPEC §7.1) · 새 블록 카드 Demo 칸에 AR `NewBlockArt` 연결 + 띠 문장 로캘 키 |
| **AR(이어서 — SN 병합 뒤)** | `asset_keys.json` 메시·fx 10줄(메모 4절) + `p6_pending_keys.gd` 대역 걷기 · 퍼즐 보코 입력 때 `reset_idle_timer()`(`puzzle_stage.gd`) · CS 장착 한 줄을 퍼즐에 받기(CS 병합 뒤, 늦으면 I0) |

### 5.2 I0(단계 1.5)로 모은 것 — 지금 아무도 고치지 않는다

CR-T-1(`app.gd` `--dev-edit`) · CR-SN-4(끝낼 때 소리 멈추고 ≥ 100 ms 기다린 뒤 종료 — 앱 몫) · CR-AX-1 = CR-PR-1(`composition_root.gd` `AppServices.speech` 조립) · CR-PR-2(`StageOutcomeService.conclude`에 `blocks_used_ids`) · CR-PR-3(불러온 뒤 `evaluate_achievements(&"load")`) · CR-PR-4(플레이 시계 조립·호출) · CR-AX-4 중 로딩·코치 오버레이 색 · LG·PC 화면 등록 줄 · 새 꾸미기 7개 `visual.color` null(CR-AR) · 정본 글(CR-ED-1·2·5 — UI_UX_SPEC §5.5·§5.6·§5.11, ARCHITECTURE §5.11 replay, U-UX-16 닫기 · Q-AR-3 `set_reduce_motion`을 ARCHITECTURE §9.1 CharacterRig 계약에 · CR-PR-7 `save_write_failed` 정본 코드 · Q-PR-1 GAME_DESIGN §7.6 상점 "열림" = XP 문턱 370·715·1030 · GAME_DESIGN §5.1 원칙 4 · §5.3 표 아래 주석의 옛 W4 s12 글 — P6-C 변경 요청).

### 5.3 단계 3·6로 넘긴 것

CR-SN-4의 벤치 몫 · Q-SN-2(소리 예산 — 음악 3곡이 2 MB 목표를 넘음, 2.5 MB 상한 안) → **M(단계 4)**. CR-AX-6(`test_uxh_check.gd` 머리말 낡은 글) · CR-AX-7(화면 순회가 넘겨 본 뒤 히트 영역 재기) → **D(단계 3)**. Q-AR-1(보코 몸 색 ↔ 타일 윗면 명도 규칙이 정본 색으로 지킬 수 없음 — 결함 BUG-0064) → D가 실제 화면 분리(윤곽·그림자·얼굴판)를 재고, 단계 6 정본 동기화가 규칙을 잴 수 있는 꼴로 다시 쓴다(사람 아트 리뷰 대기).
