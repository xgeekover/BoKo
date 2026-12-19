# Phase 6 — Game Progression & Polish 착수 계획 (Queen, 2026-12-13)

- **원문 §13 Phase 6 목표**: 보상 · 업적 · 캐릭터 꾸미기 · 사운드 · 애니메이션 · 튜토리얼 · 힌트 시스템 · UI 개선. **게이트**: 전체 게임 흐름 검증 · 진행률 저장 검증 · UX 검증 · 오류 및 예외 상황 검증.
- **게이트 판정(TEST_PLAN §6.2)**: REQ-PROC-161(SCN-06 + **MAN-P6-01 사람**) · 162(IT-SL-07 · 08 · 09 · 10 · IT-SM-11 — 자동) · 163(UX-A01~A11 + **UX-H01~H14 사람** · ② **어린이 확인 = 판정 불가**(D-110) · ③ **'상' 문제 0**) · 164(ES-T01~T14 · SD-T14·T15 · IT-SL-05 · MT-150·156 · ES-T05 — 자동, 모두 이미 있고 fzva 통과). **162 · 164는 자동만으로 끝나고, 161 · 163은 사람 몫이 행 안에 있다**(P4와 같은 꼴 — D-092). P6는 원문의 **마지막 UX 게이트**다(P7·P8에는 UX 게이트 없음).
- **필수 계획 ID(`--phase 6`)**: `--phase 5` 654 + **P6 3**(IT-SL-07 · IT-SL-08 · SCN-06 — 모두 아직 없음) = **657**, 그리고 단계 0에 **P6 기능 계획 ID를 조금 신설**(아래 Q-PA-3 — 상점·장착 · 업적 · 바람방울 · 읽어 주기 · 쉬어 가기)해 합계를 정본·추출기에서 갱신한다. CI는 `--phase 6`에서 C8 required만 바뀐다 — 새 판정 검사 필요 0(조사 E-1). CU1(G-1·G-1′)·PR1(G-3 리허설)은 `phase ≥ 5`라 **P6에도 필수**.
- **조사 근거**: 착수 조사 두 건(읽기 전용) `PHASE6_SURVEY_TESTS.md`(게이트·시험·CI) · `PHASE6_SURVEY_STRUCTURE.md`(기능 현황 35행 · 저장 영향 · 자산 · 작업 분해 · 위험 17). 세부는 그 문서, **결정은 이 문서와 BRIEF D-110·D-111이 정본**.

## 사용자 결정

| 항목 | 결정 | 계획에 미치는 것 |
|---|---|---|
| OD-28 꾸미기·수집품 (D-110) | 그대로 — 꾸미기 23종(기본 2 + 코인 11 + 보상 10) · 바람방울 32 | Core 카탈로그 `cosmetics.json` 23 · 꾸미기 메시 7 새로 · 바람방울 = 모듈 선택 필드 + 4월드 G-1′ |
| OD-10 소리 (D-110) | 효과음 자체 합성 + CC0 보충 · 음악 CC0로 시작(대표곡 나중 교체) | 표준 라이브러리 합성기(이 기기에 ffmpeg·sox·oggenc·numpy 없음 — Queen 확인) · 내려받기는 P6-SN 한 명만, 대장 기록 |
| OD-17 나머지 (D-110) | 읽어 주기(운영체제 음성 — 있을 때만 · 기본 꺼짐) · 쉬어 가기 안내(보호자 공간에서 켬/끔) 넣음 | 새 플랫폼 포트(ADR-0025 — presentation에서 `DisplayServer.tts_*` 직접 호출은 L1 R-16 위반) + 시험용 가짜 |
| OD-23 (D-110) | P6도 어린이 플레이테스트 못 함 | REQ-PROC-163 ② 판정 불가 — 게이트 때 이름 지정 승인으로만 |
| U-1 허브 놀이 요소 셋 (D-112) | **v1.1로 미룸**(이름 지정 — 원문 요구 축소 아님) | 컨베이어 올라타기 · 낮은 중력 · 실시간 칠판 — P6 범위 밖, 미룸 목록에 이름으로 |
| 사람 몫(MAN-P6-01 · UX-H01~H14) (D-112) | **못 함 — 사람 확인 대기로** | 자동 대리 점검으로 문제는 찾되 통과로 세지 않음 · 게이트 때 기준 이름 지정 승인 요청(REQ-PROC-161 ② · 163 ① UX-H · 163 ③ 사람 몫 · 163 ② 판정 불가) · 남으면 릴리스 문서 "알려진 문제" |

## 작업 분해 (같은 단계에서 같은 파일을 두 작업자가 고치지 않는다 — 공통 규칙 `PHASE4_STEP2_BRIEF.md` §2·§3, 병합마다 main CI)

Core 변경은 **0.3.0 MINOR 한 번**(ARCHITECTURE §12 — 새 조건 종류 · 새 선택 필드 · 새 화면)으로 묶는다: 단계 1 Core PR들 → 단계 1.5 통합(**실제 셸 대리 점검 한 바퀴를 태그 전에** — P5에서 동결 뒤 대리 점검이 CD-1~CD-4를 찾아 PATCH 두 번이 생긴 교훈) → `core-v0.3.0` 태그 → 단계 2 모듈 G-1′ 네 번. 태그 뒤 Core 변경은 0.3.x PATCH로 보고한다. 모듈 `minimum_core_version` = 0.3.0(0.x 동안 `C ≥ M`이라 Core 태그 뒤).

| 단계 | 작업자 | 범위 | 소유 | 크기 |
|---|---|---|---|---|
| 0 | **P6-S 계약** | 아래 "단계 0 계약 목록" · 정본 판 올림 · 스텁 · 새 계획 ID | 정본 `docs/{architecture,module-system,game-design,quality,coding-system}/**` · 스텁(시그니처만) · `assets/THIRD_PARTY.md`(자체 제작 접두어만) · `tools/ci/extract_planned_tests.py` 자기 시험 합계 | M |
| 1a | **P6-PR 진행 Core** | `cosmetics.json`(23) · `achievements.json`(Core 21 = 20 + `core.ach_bells_all`) + 읽기·조립 · 사기·입기·벗기 API(**한 번의 저장 쓰기** · 읽기 전용 저장이면 막음) · 업적 평가 한 곳(스테이지 성공 · 허브 줍기 · 이미 있으면 다시 안 줌) · 알림 사건 · StageResult 보석 id·쓴 블록 · 바람방울 저장·통계·조건 · `stats.play_time_sec` 쓰기 · `hub.collectibles` 파싱·검증·스키마 내보내기 · `module.discover_ms` 로그 한 줄 · 꾸미기·업적 문장 | 조사 D.2 PR 행 | L |
| 1a | **P6-SN 소리** | 합성 도구(`tools/development/audio/` — 표준 라이브러리 · 시드 고정 · WAV) · 효과음 ≈ 31 · CC0 음악 6(타이틀·월드맵 · W1~W4 · 엔딩 — `assets/audio/music/` Core 자산 · `core.music.*`) · 대장 · AudioManager(음악 교차 페이드 · 경로 신호로 곡 고르기 · 보드 사건 소리표 · 창 떠나면 소리 끄기) · `ui_press`↔`ui_tap` 이름 하나로 | 조사 D.2 SN 행 · `asset_keys.json` 1a = 소리·음악 줄 | L |
| 1a | **P6-AR 아트·애니** | 꾸미기 메시 7 · 금빛 · 꾸미기 움직임 · 바람방울 메시 · 연출 fx(번쩍임 ≤ 3회/초 · `reduce_motion`) · 애니 다듬기(★★★ 포즈 · 8초 두리번 · 새 블록 카드) · `tile_style` 무늬 4 · 동전 원판 · 아이콘 SVG(꾸미기 19 · 업적 21) | 조사 D.2 AR 행 · `asset_keys.json` 1b = 메시 줄 | L |
| 1a | **P6-AX 접근성** | 고대비(2D 테마만 — 3D·안개 그대로) · 색 무늬 · 읽어 주기(포트 · OS 어댑터 · 가짜 · 🔊 위젯) · 설정 스위치 보이기(고대비 · 색 무늬 · 읽어 주기 · 창 떠나면 소리 끄기) | 조사 D.2 AX 행 · `ui_manager.gd` 1a | M~L |
| 1a | **P6-ED 편집기·퍼즐 UI** | 긴 프로그램 배치 · 칩 말풍선 R-1·R-3 · 변수 칩 이름 키보드 · 목표 요약 양 · 🔊 끼우기(미션 · 힌트 · 실패) · 새 블록 카드 연출 · **다시 보여 주기(OD-15 c) = 마지막 물결, 늦으면 미룸 목록** | 조사 D.2 ED 행 | M~L |
| 1a | **P6-T 시험 준비·도구** | 새 저장 견본(v1 + 새 선택 필드 · 레벨 보상 id만 든 옛 저장) · 바람방울 든 견본 모듈 · `kill_harness.sh` "플레이 중" 모드(허브 · 퍼즐 초안 · 실행 중 — Q-PA-9) · `run_windowed_gate.sh` 주 모니터 ≥ 2560×1440 사전 검사 · "없음 단언" 6곳 목록(조사 C-3 — 바꾸는 것은 그 기능 작업자) | `tests/support/**` · `tests/fixtures/**` · `tests/integration/save/kill_harness.sh` · `tools/development/run_windowed_gate.sh` | M |
| 1b | **P6-CS 보코 상태·보상 연출** | WF-12 화면(탭 4 · 3D 미리보기 · 구매 확인 — 돈·할인·"지금만!" 문구 금지) · `loadout_resolver.gd`(허브 · 퍼즐 · 보코 상태가 같이 씀) · 레벨 업 연출 · 업적 알림 대기열(보상 화면 배지와 겹치지 않게) · 월드맵 👕 · 모달에서 Backspace ≠ 뒤로(Q-PB-13) | 조사 D.2 CS 행 · `ui_manager.gd`·`game_manager.gd` 1b | L |
| 1b | **P6-LG 배움 노트** | WF-13 다섯 탭(블록 사전 · 배운 것 · 탐험 일지 + 이야기 다시 보기 · 어른 설명 · 튜토리얼 다시 보기 — `seen_tips` 안 지움) · 일시정지 📖 | `presentation/menus/learning_guide/**`(새) · `presentation/menus/pause/**` · `core/data/learning/**` · 새 로캘 파일 | M |
| 1b | **P6-PC 보호자 공간·쉬어 가기** | WF-11 §2(2초 꾹 입구 · 진행 요약 · 3초 꾹 + 확인 지우기 · 섬 정보 · 저장 위치 글) · 쉬어 가기 카드(퍼즐 실행 중엔 미룸) · 메인 메뉴 👪 · OD-30 "문제 해결" 칸 자리만 | `presentation/menus/parent/**`(새) · `presentation/ui/overlays/break_reminder*`(새) · `presentation/menus/main_menu/**` · 새 로캘 파일 | M |
| 1b | **P6-EX 탐험** | 클릭 이동(OD-11) · 바람방울 보기·줍기·HUD 수 · 길 안내 곡선 · 미션 시작·끝 컷신 호출(Core) · 탐험 HUD 👕 · en 허브 문장("Find a friend with !") | 조사 D.2 EX 행 · `world_hub_controller.gd` 1b | M~L |
| 1~2 | **P6-C 콘텐츠(가지 — 첫날부터)** | 4월드 바람방울 자리 8씩(W1·W4 새로 · W2·W3 이름 규칙 맞춤 · 걸어서 닿는 자리) · `theme.music` · **W4 s12 다시 만들기**(덫 칸 + 한도 · P5-C5 탐색 도구 · par·기준 해답·보석 수 다시 셈 · 함께 풀기 그대로) · (Could) W1 대화 훅 1개 · 짝 문서 | `modules/<id>/**`(월드마다 따로 no-ff 병합 + `check_core_untouched.json` `modify` 줄) · `docs/game-design/worlds/**` | M |
| 1.5 | **P6-I0 통합** | 단계 1 병합 뒤 headless + 창 + xx + 고대비·`large` 조합 + **대리 점검 한 바퀴**(상점 · 장착 · 업적 · 새 화면) → 어긋남 고침 → 0.3.0(`core_info.gd` · `project.godot` · CHANGELOG) → 태그 | 단계 1 소유 전부(단독) | M |
| 2 | P6-C **모듈 G-1′** | W1 → W2 → W3 → W4 · `--modify` PASS · `minimum_core_version` 0.3.0 | 위 C 행 | — |
| 3 | **P6-D 자동 대리 점검** | 새 게임 → 4월드 끝 → 상점 · 장착 · 업적 · 바람방울 32 · 보코 상태(161 ①의 객관 몫 — MAN-P6-01을 **대신하지 않음**) · `ui_tour.gd` 데이터 구동 + 새 화면 · `tap_blocked` 승격 · 고대비 조합 | `tools/development/auto_playcheck/**` · `tools/development/{ui_check,uxh_check}.gd` · `presentation/app/debug/ui_tour.gd` | M |
| 3 | **P6-T 게이트 시험** | SCN-06(한 저장으로 44 스테이지 이어서 · `release_worlds` 기준 · 실제 파일 저장 · `timeout` 인수) · IT-SL-07(7항목을 게임 흐름으로 — 저장 직접 꾸미기 금지 VR-2) · IT-SL-08 | `tests/scenario/**` · `tests/integration/save/**` | M |
| 4 | **P6-M 측정** | UI-016 끊김 기록 · 보코 상태 3D 미리보기 비용 · 음악 메모리 · BENCH 회귀(P3·P4 대비 10 %) · CI 한도 3표본 → 최대 × 5 · Windows 벤치 zip | `docs/release/perf/**` · `tools/performance/**` · CI 한도 줄 | M |
| 5 | 반박 검토 R-α · R-β | R-α: 저장 호환 · 구매 길 · 업적 이중 지급 · R-8(module_id 문자열) · 대장 · 훅 보안 · Core diff 정직성 · G-1′ / R-β: 새 화면 셋 · 고대비 · 읽어 주기 · 소리 없이 전체 흐름 · 움직임 줄이기 · 키보드만 · xx · 판별력 | 읽기 전용 | — |
| 6 | 수정 라운드 + 정본 동기화 | Core 결함 → 0.3.x PATCH(보고) · 콘텐츠 → G-1′ | 지적별 | — |
| 7 | Queen + 사용자 | 게이트(`run_windowed_gate.sh --phase 6`, 주 모니터 ≥ 2560×1440) → `PHASE6_REPORT.md` | — | — |

- **공유 파일 소유 표 = 조사 `PHASE6_SURVEY_STRUCTURE.md` D.3 그대로 채택**(단계마다 한 명 — `asset_keys.json` 1a SN · 1b AR · `ui_manager.gd` 1a AX · 1b CS · `world_hub_controller.gd` 1b EX · `coding_editor_screen.gd` ED · `composition_root.gd` 1a PR · `localization/{ko,en}/ui.json` I0만 · `core_info.gd`·CHANGELOG = I0(Queen 승인)). 바뀐 점: 조사의 LG를 **LG(배움 노트) · PC(보호자 공간 + 쉬어 가기)** 둘로 나눔 — `main_menu/**` = PC, `pause/**` = LG. 다른 작업자 파일이 필요하면 "요청 메모" → 단계 1.5 I0가 합친다.
- **문장은 작업자마다 새 로캘 파일**(`core_data_loader.gd`가 폴더 안 `*.json`을 자동으로 읽음 — 등록 없이). 파일 이름은 단계 0에 예약.
- **외부 내려받기는 P6-SN 한 명만**(개발 중에만 · 팩 `License.txt` 동봉 · 대장 행). 다른 작업자는 네트워크를 쓰지 않는다.
- **임계 경로(추정)**: S → PR → CS → I0 → 0.3.0 → C G-1′ ×4 → D·T(SCN-06) → R → 수정 → 게이트.

### 단계 0 — 계약 목록 (ARCHITECTURE §13.1)

1. Core 카탈로그 형식(DATA_MODEL §11.2·§11.3): `cosmetics.json` 23 · `achievements.json` Core 21(`core.ach_bells_all` 포함 — 모듈 업적 4와 합쳐 25) · `ach_gems_all` count = 지금 콘텐츠 44(W4 s12를 고치면 다시 셈).
2. 새 자산 키 이름 표(GAME_DESIGN §9.8 꼴): 메시 ≈ 9 · 소리 ≈ 31 · 음악 6 · fx — 이름 · 종류 · 예산 범주. `ui_press`↔`ui_tap` 하나로.
3. ProgressionService 새 공개 API(ARCH §5.14.10): 사기 · 입기 · 벗기 · 장착 꼴 · 바람방울 줍기 · 업적 평가 시점 · 읽기 전용 저장 결과 코드 · 업적 알림 사건 이름.
4. 저장: 새 선택 필드 `progress.worlds[id].hub_collectibles` · `stats.hub_collectibles_total` · `stats.play_time_sec` 쓰는 규칙 — **`boko.save` v1 그대로**(M-1 — 이전 없음) 명시 · 옛 빌드가 새 키를 보존하는지(R-5) 견본.
5. 모듈 새 선택 필드 `hub.collectibles[{collectible_id, marker, coins}]`(+ 선택 `visible_when`) · `marker` = 허브 씬 안 노드 경로(정본에 예시 하나 — W2 `Bell01` · W3 `WindBellSpots/B1` 둘 다 경로로 표현됨) · 월드 8개 보너스 코인 30 · 조건 `hub_collectibles_total` · 검증 코드 이름(새 코드는 최소) · MT 케이스.
6. 새 화면 ID · Overlay 값: `character_status` · `learning_guide` · `parent_corner` · `break_reminder`(UI_UX_SPEC §2.1 #6·#10·#17·#18) — 씬 경로 · 인수 · 입구.
7. AudioManager 음악 API(ARCH §5.15): 곡 고르기(경로 → `theme.music` · 타이틀 · 엔딩) · 교차 페이드 · 보드 사건 → 소리 표(UI_UX_SPEC §6.14 열 추가). **적응형 2레이어 → 한 곡 + 실행 중 음량·필터 변화**로 GAME_DESIGN §10.3 고침(원문 요구 아님 — Q-PB-3).
8. 읽어 주기 포트(ADR-0025 — 새 포트 + 플랫폼 어댑터): 음성 목록 · 말하기 · 멈추기 · 음성 없음 → 단추 숨김 · 시험용 가짜 · 네트워크 0.
9. 고대비 토큰 값(UI_UX_SPEC §7.1) · 2D만(Q-PB-11).
10. Core 버전 규칙: MODULE_SYSTEM §10.3에 "Phase 6" 줄(0.3.0 한 번 → 태그 → G-1′ · 태그 뒤 0.3.x PATCH 보고).
11. 자체 제작 접두어(`assets/audio/sfx/boko_synth/` · `assets/ui/icons/{cosmetics,achievements}/`) · 로캘 새 파일 이름 예약 · `text_limits.json` 새 범주 확인.
12. **P6 기능 계획 ID 신설**(Q-PA-3 — 작게, REQ마다 하나 이상): 상점 구매·장착 반영(탐험·퍼즐 둘 다) · 업적 판정·알림·이중 지급 없음 · 바람방울 줍기·저장·업적 · 읽어 주기(가짜 포트 — 음성 없으면 단추 숨김) · 쉬어 가기(퍼즐 실행 중 미룸). 합계를 정본·추출기에서 갱신.
13. **결함 기록부 `docs/quality/defects/`**(TEST_PLAN §8.1·§8.4 — Q-PA-4): P4·P5 보고서 9절 · 자동 대리 점검 · R-α·R-β 기록을 모아 심각도를 적는다. **자동·Queen이 매긴 심각도는 "(추정)"**, 사람 리뷰가 없으면 163 ③ 사람 몫은 미정으로 남긴다.
14. GAME_DESIGN 모순 정리: §7.9 "8개 다 모으면 그 월드 꾸미기 1개 + 업적" ↔ §7.4 "코인 30" → **코인 30만 · 32개 전부 = `core.ach_bells_all`**(꾸미기 23 = D-110 그대로 — Q-PB-19).

## 위험

| # | 위험 | 대책 |
|---|---|---|
| E-1 | 이 기기에 오디오 도구가 없다(ffmpeg · sox · oggenc · numpy) | 표준 라이브러리 WAV 합성 · Godot 가져오기 압축을 단계 0에 확인 · 효과음 시험은 WAV도 잰다(`test_sfx_levels.gd`) |
| E-2 | CC0 음악 품질·고유성 · 스템 없음 | 대표곡 나중 교체(D-110) · 2레이어 줄임을 정본에 · 귀 확인 = 사람 확인 대기 |
| E-4 | 큰 공유 파일(`coding_editor_screen.gd` 1,563 · `world_hub_controller.gd` 1,388 · `game_manager.gd` 791 · `reward_screen.gd` 725줄) | 소유 표 · 요청 메모 · 1.5에서만 합침 |
| E-5 | 고대비·`large`·xx가 모든 화면에 닿음 | AX를 1a에 · 조합 창 검사를 1.5에 |
| E-6 | 업적 이중 지급·빠짐(스테이지 밖 판정이 새로 생김) | 판정 한 곳 · 저장에 있으면 다시 안 줌 · 알림 한 대기열 |
| E-7 | 처음 생기는 코인 차감 길(구매) | 한 저장 쓰기 · 읽기 전용 저장에서 막음 · 저장 실패면 되돌림 · REQ-SAFE-904 문구 검사 |
| E-9 | 모듈 G-1′ 네 번 · 마커 이름 규칙 둘 · W4 자리 설계 없음 · Core보다 먼저 넣으면 조용히 무시 | Core 태그 뒤 · 견본 모듈로 먼저 · 대리 점검이 32개를 실제로 주움 |
| E-10 | W4 s12 다시 만들기가 엔딩 판·보석 수·대본을 흔듦 | 탐색 도구 재사용 · 함께 풀기 그대로 · 업적 count 다시 셈 · R-α |
| E-11 | 사람 확인 대기가 더 쌓임(P2~P5 35개 + 소리·꾸미기 아트·en 이름·문구·IP·읽어 주기 실기기) — P6가 마지막 UX 게이트 | 사용자에게 사람 몫 가능 여부를 착수 때 물음 · 못 하면 기준 이름 지정 승인, 남으면 릴리스 문서 "알려진 문제"로(G-RULE-3) |
| E-12 | PR1 리허설: "등록된 모든 월드"를 도는 새 시험은 5번째 월드에서 diffs를 냄(P5 D-100·D-106 사례) | 새 시험은 `release_worlds` 기준 + 표에 없는 월드 = 경고 · 예제 `sky_garden`이 새 스키마를 따라가는지 |
| E-13 | 읽어 주기 OS 차이 · CI엔 음성 없음 | 포트 + 가짜 · 음성 없으면 단추 숨김 · M4 실제 음성은 Queen이 확인 · Windows = 사람 확인 |
| E-14 | 보코 상태 3D 미리보기 비용 | P6-M 측정 · 닫으면 해제(ADR-0024) |
| E-15 | R-8(Core에 module_id 문자열) 유혹 — 월드별 음악 · NPC 옹알이 · 모음 칸 | 전부 데이터(`theme.music` · 레지스트리 순서) · LC-T08 |
| E-16 | 게이트 시간 81분 → 약 105~115분(추정) · W2는 주 모니터 ≥ 2560×1440에서만 통과(D-108) | 사전 모니터 검사 · 한도는 지금도 31 % 안쪽 · P6 끝 3표본 재측정 |

## 부록 A — Queen 결정 (D-111, 착수 조사 두 건 → Queen 대조)

- **조사 P6-PB(구조)**: Q-PB-1 Core 0.3.0 MINOR 한 번 → 통합(대리 점검 포함) → 태그 → G-1′ · Q-PB-2 음악 = Core 자산 + `theme.music` · Q-PB-3 2레이어 → 한 곡 + 음량·필터(GAME_DESIGN 고침) · Q-PB-4 표준 라이브러리 합성기 · Q-PB-5 업적 25번째 `core.ach_bells_all` 넣음 · Q-PB-6 바람방울 스키마 U-DM-18 + `visible_when` + 마커 = 노드 경로 · Q-PB-7 다시 보여 주기 = ED 마지막 물결(늦으면 미룸) · Q-PB-8 미션 컷신 Core 호출 넣음, 실제 대화 훅 콘텐츠는 W1 하나(Could — 스크립트는 Queen 승인·로드 전 검사), 늦으면 미룸 · Q-PB-9 W2 모음 칸 = 바람방울만 · Q-PB-10 W4 s12 다시 만들기 P6에서 · Q-PB-11 고대비 = 2D 테마만 · Q-PB-12 색 무늬 넣음, 클릭으로 집기·지나온 길 계속 숨김 · Q-PB-13 보상·끝 화면 같은 모달에서 Backspace ≠ 뒤로 · Q-PB-14 튜토리얼 다시 보기 = 그 판만 다시(`seen_tips` 그대로) · Q-PB-15 `loadout_resolver.gd` 하나 · Q-PB-16 업적 판정 = 스테이지 성공 + 허브 줍기, 알림 대기열 하나 · Q-PB-17 앰비언스 = 미룸 목록 · Q-PB-18 시험 준비는 P6-T 하나로 · Q-PB-19 바람방울 8개 보너스 = 코인 30만. **모두 조사 권장안.** 바꾼 것: LG를 LG · PC 둘로 나눔.
- **조사 P6-PA(게이트)**: Q-PA-1 SCN-06 = 한 저장 이어서 · `release_worlds` · 실제 파일 저장 · `timeout` · Q-PA-2 SCN-06 창 짝 새 ID 없음 — 대리 점검으로 넓힘(통과로 안 셈) · Q-PA-3 P6 기능 계획 ID 신설(단계 0 12번) · Q-PA-4 결함 기록부 단계 0 · Q-PA-5 사람 몫 가능 여부를 착수 때 사용자에게 물음 · Q-PA-6 리허설 유지 · Q-PA-7 모니터 사전 검사(P6-T) · Q-PA-8 P6 끝 3표본 재측정(P6-M) · Q-PA-9 IT-SL-08 = 허브 · 퍼즐 초안 · 실행 중 · Q-PA-10 모듈 수정은 모듈만 가지 · Q-PA-11 OD-04는 P6를 막지 않음(163 ③은 그 자체로 요구) · Q-PA-12 읽어 주기 실제 음성: M4는 Queen이 확인, Windows는 사람 확인 대기.

## 단계 진행 기록 (Queen)

- 2026-12-13 Phase 5 승인(D-109) → 착수 사용자 결정(D-110) → 착수 조사 두 건 → 이 계획 · Queen 결정(D-111). 다음 = 사용자 확인(U-1 · 사람 몫) → 단계 0 P6-S.
- 2026-12-13 사용자: 계획대로 시작 · U-1 v1.1 미룸 · 사람 몫 못 함(대기) — D-112. 단계 0 P6-S 착수.
- 2026-12-13 단계 0 P6-S 병합 `b757201`(정본 6 판 올림 · 계획 ID 664 · 스텁 · 결함 기록부 — `PHASE6_NOTES_S.md`) · Queen 결정 Q-S-1~6(D-113) · 단계 1 브리프 `PHASE6_STEP1_BRIEF.md` → 1a(T · PR · SN · AX · AR · ED) + C 가지 착수.
- 2026-12-13 단계 1a 병합 T · AX · AR · ED · PR(main CI `20261213T032507Z-d0596e4-bii6` 시험 1,739 · 실패 0) → SN `4d3e480`. Queen 결정·변경 요청 배정 D-114(브리프 5절) · 결함 BUG-0064. P6-C 단계 1 끝(가지, 병합은 단계 2). → 1b(CS · LG · PC · EX + ED · AR 이어서) 착수.
- 2026-12-13 단계 1b 병합 AR · LG · ED · EX · CS · PC(main CI `20261213T061434Z-cc43af6-l73l` 시험 1,830 · 실패 0 · 빠진 ID = 단계 3 몫 3개뿐) · Queen 결정 D-115 → 단계 1.5 착수: **P6-I0**(연결 · 콘텐츠 미리 합치기 · 태그 전 대리 점검 · Core 0.3.0) + **P6-ID**(정본 동기화 — 계획에 없던 분리, 파일 안 겹침) — `PHASE6_STEP15_BRIEF.md`.
- 2026-12-13 단계 1.5 마감: ID 병합 `e46fcb2` · I0 병합 `794107d`(리허설 `20261213T111807Z-8a367aa-rcai` 시험 1,843 · 실패 0 · PR1 PASS) · 대리 점검이 태그 전에 결함 5개(BUG-0065~0069)를 찾아 고침 · D-116 → **태그 `core-v0.3.0`**. 창 몫은 화면 잠금으로 대기(Queen이 풀리면 돌림). 다음 = 단계 2 P6-C G-1′ ×4.
- 2026-12-13 단계 2 끝: P6-C G-1′ W1 `8a8e03a` → W2 `9d2c0f9` → W3 `9bbc9c9` → W4 `fb9f0ff`(모두 `--modify` PASS · CU 목록 merges=8 PASS) + 문서·도구 `5da9608` — D-117. 단계 3 P6-T · P6-D는 같은 때 시작(브리프 `PHASE6_STEP3_BRIEF.md`) → 이제 main을 합쳐 끝 검증.
- 2026-12-14 단계 3 끝: T `78ccc1e`(SCN-06 · IT-SL-07 · IT-SL-08 — R1 missing 0) · D `29206dc`(전체 대본 마우스·키보드만 · 화면 순회 · 고대비 숫자 · BUG-0064 도구) · 새 결함 BUG-0070~0074 → 단계 6 0.3.1 — D-118. **순서 바꿈**: 단계 5 반박 검토(읽기 전용)를 main CI와 같은 때 먼저 하고, 단계 4 M 측정은 그 뒤 다른 일이 없을 때(측정이 다른 실행에 흔들리지 않게). 창 몫은 화면 잠금으로 대기.
- 2026-12-14 main CI `20261213T164742Z-718d098-poth`(리허설 — 시험 1,846 · 실패 0 · R1 missing 0 · PR1 PASS) push. 단계 5 반박 검토 R-α 9 · R-β 8(`PHASE6_REVIEW.md`) → BUG-0075~0087 — D-119. 단계 6 착수: F1 · F2 · F3 · ID2 동시 → I1 통합 · Core 0.3.1 → 단계 4 M(0.3.1 위) → 게이트 — `PHASE6_STEP6_BRIEF.md`.
- 2026-12-18 단계 6 수정 네 가지 병합(ID2 `b2c90d8` · F3 `6edd434` · F2 `d5f9085` · F1 `4581ced` — 각 CI 시험 실패 0, 12-13~18 사용량 한도로 멈췄다 이어감) · 결정 D-120 → **P6-I1** 착수(브리프 8절).
- 2026-12-18 P6-I1 병합(`edcde8d` — 리허설 CI `20261218T111417Z-faac11c-zwle` 시험 1,880 · 실패 0 · PR1 PASS · R3만) · **Core 0.3.1 태그 `core-v0.3.1`** · 화면 풀림 → 창 대리 점검 `p6_boko` ×2 · `p6_full_kbd` · `p6_full` · W2 그림 48장 PASS · BUG-0064 숫자(명도 잣대 부적합 — 도구 · ΔE00 다시 재기) · 결정 D-121 → 단계 4 **P6-M**(0.3.1 위 · 홀로).
- 2026-12-19 P6-M 병합(`54b7222` — headless CI 3표본 `zwle` · `x1cj` · `4hn4` → 한도 C6 15000 · PR 16100 · SCN-06 2,200 s) · 끝 창 게이트 `20261218T230319Z-ce2c44d-8ljd`: 시험 1,880 실패 0 · W2 48/48 · **W1 1 실패(R3)** = 설정 정보 탭 큰 글자 넘침(BUG-0091) · 같은 시험 가끔 보상 카드 단추 줄(BUG-0092) · 측정 결정 Q-6M-1~8 · BUG-0089 · 0090 → Phase 7 · W1 한도 3400 — 결정 D-122 → **P6-FL**(Core 0.3.2 — BUG-0091 · 0092만) → 창 게이트 다시 → 게이트 보고.
- 2026-12-19 P6-FL 병합(`a4d9963` — Core 0.3.2 · 태그 `core-v0.3.2`): BUG-0091 · 0092 수정됨(headless 회귀 시험 · 창 UX-A03 0 · 0 · 0 · 창 폴더 15/15 · headless CI 실패 0 — R3만) · FL이 찾은 설정 화면 · 게임 탭 넘침 = BUG-0093(중 · Phase 7) · UI_UX_SPEC v0.4.21 — 결정 D-123 → 창 게이트 → 게이트 보고.
- 2026-12-19 **Phase 6 창 게이트 PASS** — run `20261219T064745Z-f4182ea-yarq`(커밋 `f4182ea` = `core-v0.3.2` · 시험 1,883 실패 0 · W1 15 · W2 48/48 · R1 663 · R3 0 · 0 · CU1 · PR1 · M3 · S1 · G1) · 증거 `evidence/P6/` · 결함 31건 `검증됨`(열린 것 46 → 15) · W1 684.4 s(둘째 창 표본 → 한도 3,500 예정) — 결정 D-124 → `PHASE6_REPORT.md` → **사용자 기준별 승인 대기**(Phase 7 착수 전).
- 2026-12-19 **Phase 6 승인**(D-125 — 기준별 아홉 가지 모두 · 사람 몫 대기인 채로 이름 지정) → **Phase 7 착수**.
