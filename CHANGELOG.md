# Changelog

이 프로젝트의 주요 변경을 기록한다. 형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.1.0/)를 따르고, Core 버전은 [Semantic Versioning](https://semver.org/lang/ko/)을 따른다(Phase 1 시작 시 `0.1.0`, BRIEF D-022).

## [Unreleased]

(Core 0.2.0 동결 뒤 변경 — 동결 규칙 MODULE_SYSTEM §10.3: `core/ presentation/ localization/ assets/ addons/ project.godot` 변경은 Core PATCH로 보고)

### Added — Phase 8 (Multi-platform Build & Release, 2026-12-22 ~ 2026-12-23 — 게이트 PASS, 2026-12-23 승인)
- 보호자용 설치 안내 ko/en · 릴리스 노트 0.3.5 · 패키지 안내 글 ko/en · Windows 실행 확인 세션 지시서 뼈대(P8-D) — Core 변경 0
- 릴리스 포장 도구 `tools/ci/package_release.sh`(세 OS 패키지 · 출시 PCK 바이트 대조 · 고지 글 · 스모크 — P8-P) · 릴리스 프리셋과 앱 아이콘(P8-X) · Phase 8 증거 게이트와 시간 한도(P8-T). Core 쪽 기능 · 고침은 `[0.3.5]`
- **BUG-0140**(출시 도구 — 게임 안의 결함 아님): 자기 자산 대장이 있는 섬을 더하면 포장이 멈추던 것 → 서드파티 행이 없는 대장은 통과. 섬 · 스테이지 개수를 보는 시험은 출시 섬만 센다(섬을 더해도 기존 시험 결과가 그대로 — D-182)
- **BUG-0141**(출시 도구): 점검이 끝날 때의 오류 줄이나 빠진 기록을 "깨끗함"으로 셀 수 있던 것 → 없는 증거는 떨어뜨린다(`tools/release/judge_flow.py`). 게이트 뒤에 고쳤고 출시 파일은 그대로다. 그 길에 찾은 게임의 작은 결함 BUG-0142(컷신마다 작은 객체 넷이 앱이 꺼질 때까지 남음 — 보이는 차이 없음)는 v1.1(D-184)
- 세 OS 패키지와 안내 PDF를 GitHub Release에 **시험판**으로 공개(D-186 — 게이트를 통과한 파일 그대로) · 설치 안내에 GitHub에서 받는 길을 더함
- 게이트 커밋에서 두 시간 켜 두기 `MET`(177바퀴) · 게임 전체 세 번 3/3 PASS — `docs/release/perf/2026-12-23_M4-DEV_P8_*.md`

### Added — Phase 6 (Game Progression & Polish, 2026-12-13 ~ 2026-12-19 — 게이트 PASS, 2026-12-19 승인)
- Core 쪽 기능 · 고침은 `[0.3.0]` · `[0.3.1]` · `[0.3.2]`에 있다(Core는 Phase 6 동안 세 번 바뀜 — 보고서 §2.2)
- 콘텐츠(데이터만 — 모듈 G-1′ 넷, Core 파일 변경 0 · CU1 merges=8): 네 월드 바람방울 8씩(32) · `theme.music` = `core.music.*` · W4 `s12` 다시 만들기(덫 스위치 · 손 · 만약 한도 — BUG-0061) · 네 모듈 `module_version` 1.1.0 · `minimum_core_version` 0.3.0
- 검증 도구 · 시험: SCN-06(새 게임 → 4월드 44스테이지 → 보상 · 업적 · 꾸미기) · IT-SL-07(저장 7항목) · IT-SL-08(중간 강제 종료 하네스) · 자동 대리 점검 대본 `p6_full` · `p6_full_kbd` · `p6_tour` · `p6_menu` · `p6_kbd` · `p6_bells` · `p6_boko` · 결함 기록부 `docs/quality/defects/`(BUG-0064부터 파일) · 창 게이트 run `20261219T064745Z-f4182ea-yarq` — `docs/phase-reports/PHASE6_REPORT.md`

### Changed — Phase 6
- ARCHITECTURE v0.9.20 · DATA_MODEL v0.7.18 · MODULE_SYSTEM v0.7.21 · UI_UX_SPEC v0.4.21 · GAME_DESIGN v0.4.14 · CODING_ENGINE v0.4.11 · TEST_PLAN v0.7.27 · PERFORMANCE_PLAN v0.5.7 정본 동기화(BRIEF D-110~D-124) · CI 한도 C6 15,000 s · PR 16,100 s · SCN-06 2,200 s · W1 3,400 s(D-122)

### Added — Phase 5 (World Module Expansion, 2026-12-11 ~ 2026-12-13 — 게이트 PASS, 2026-12-13 승인)
- 월드 모듈 셋(데이터만 — Core 파일 변경 0, G-1·G-1′): `robo_factory` "로보 공장섬"(스테이지 10 · 반복 — `minimum_core_version` 0.2.1) · `mystery_forest` "신비의 숲섬"(10 · 조건 · 안개 — 0.2.0) · `space_adventure` "별항구"(12 · 함수·변수 · 마지막 월드 → 엔딩 — 0.2.2). 네 월드 44 스테이지 · 기준 해답 44/44 · 해금 W1 s10 → W2 · W2 s09 → W3 · W3 s09 → W4
- 검증 도구: G-1·G-1′ `tools/ci/check_core_untouched.sh`(콘텐츠 병합이 `modules/`만 건드리는지 — 두 점·세 점·first-parent) · G-3 `tools/ci/plug_rehearsal.py`(예제 월드 `sky_garden`을 Core 변경 없이 꽂고 기존 결과 차이 0) · CI CU·PR 단계(판정 CU1·PR1) · 개념 필수성 탐색 `concept_search.py` · 월드 데이터에서 만든 자동 대리 점검 대본(`w1_full`~`w4_full` · `all_worlds` · `w4_kbd`) · 대본 밖 입력 막음·기록
- 시험: 실제 4모듈 원형 재실행(MT-002 · MT-006 · MT-007 독립성 · IT-MR-01 등) · SCN-07 W2~W4 처음부터 끝까지 · 측정(BENCH-05 네 월드 · BENCH-03 섬 8개) — `docs/phase-reports/PHASE5_REPORT.md`

### Changed — Phase 5
- ARCHITECTURE v0.9.16 · DATA_MODEL v0.7.14 · MODULE_SYSTEM v0.7.17 · UI_UX_SPEC v0.4.16 · GAME_DESIGN v0.4.9 · CODING_ENGINE v0.4.9 · TEST_PLAN v0.7.22 · PERFORMANCE_PLAN v0.5.6 정본 동기화(BRIEF D-093~D-108) · CI 한도 C6 9,900 s · W1 3,000 s · PR 11,000 s

## [0.6.0] — 만드는 중 (Core MINOR — 놀이 친구 · 새 음악과 효과음, 새 버전 알리기, 사용자 요청 BRIEF D-207 ~ D-209 · ADR-0031 ~ ADR-0033)

### Added
- **놀이 친구**: 한 컴퓨터에서 여섯까지 아이마다 자기 진행 · 스튜디오 · 언어 · 소리 · 보기 설정. 켤 때 「누가 놀까?」(둘 이상일 때), 메인 메뉴 「친구 바꾸기」, 보호자 공간의 빼기(지우지 않고 옮긴다). 인터넷 계정 · 비밀번호 없음. 지금까지의 기록은 첫 친구의 것으로 그 자리에 그대로
- **새 버전 알리기와 바꾸기**: 켤 때 GitHub 공개를 확인하고, 있으면 첫 화면에 알린다. 어른이 고르면 받아서 서명 · 해시를 확인하고 스스로 바뀐다(윈도우 — 맥 · 리눅스는 알리기만). 보호자 공간에서 끌 수 있다. **약속이 바뀐다**: "인터넷 없음" → "새 버전을 확인하고 받을 때만". 다음 판부터 쓰인다
- `UpdateService` · `UpdatePort` · `WebUpdateAdapter` · `UpdateFinishJob` · `tools/release/sign_update.py` · 윈도우 끝까지 시험 `.github/workflows/update-windows.yml`
- `ProfileService` · `GameManager.play_as`(T21) · `SaveManager.reload` · `SettingsService.use_profile` · `StudioService.use_profile` · `SaveStoragePort`의 자리 바꾸기

### Changed
- **음악 여섯 곡을 새로 작곡**: 60 ~ 80 BPM, 섬마다 다른 악기와 조, 같은 짧은 가락. 전보다 훨씬 조용하다(−11.6 → −19.5 LUFS)
- **효과음 47종을 새로 만듦**: 음악과 같은 악기. 가락이 있는 소리는 지금 흐르는 곡의 조로 울린다
- 보호자 설정(쉬어 가기)과 화면 설정은 컴퓨터에 하나, 그 밖은 친구마다. 친구가 바뀌면 쉬어 가기 시간은 0부터
- 설치 안내: "아이가 둘일 때" · 기록 옮기기에 `profiles` 폴더
- (만드는 쪽) 창 게이트가 시작할 때 시험 이름표를 먼저 본다(`check_required_tests.py --tags` — 0.5.1 게이트가 세 시간 뒤 이름표 중복 하나로 떨어진 뒤, D-206)
- (만드는 쪽) 점검하는 동안 모니터 구성이 바뀌면 창 단계만 다시 잰다(`rerun_gate_windows.py` — 통과하지 못한 실행은 거절) · 그때 게이트 도구가 7이 아니라 1로 끝나던 것을 고침(맥의 bash 3.2가 변수 이름을 뒤따르는 한글까지 읽음 — D-210)

### Removed
- CC0 음악 6곡(OpenGameArt)과 Kenney 효과음 20개 — 게임 빌드에 남의 소리가 없다

## [0.5.1] — 2026-12-26 (Core PATCH — 사용자가 찾은 결함 하나, 게이트 PASS · GitHub 시험판, BRIEF D-203 · D-205 · D-206 · D-210 · 태그 `core-v0.5.1`)

### Fixed
- **BUG-0152**: 섬에서 마우스로 단추를 쓴 뒤 스페이스를 누를 때마다 「잠깐 쉬기」가 다시 열리던 것(할 일 카드 · 「보코」 단추도 같음). 섬 화면의 단추는 이제 초점을 받지 않는다 — 스페이스는 점프만, 엔터는 말하기만. 공개된 0.4.0 · 0.5.0에도 있었다

### Changed
- 걷기 대본 `p6_full` · `p6_tour` · `p6_menu`에 "마우스로 메뉴를 쓴 뒤 스페이스" 다섯 걸음을 더함
- (만드는 쪽) 같은 날 두 번째 판의 점검 기록이 앞 판의 기록을 덮어쓰지 않는다(`_2` — D-210)

## [0.5.0] — 2026-12-26 (Core MINOR — 그림 다듬기, 게이트 PASS · 2026-12-26 병합과 공개 승인 · GitHub 시험판, BRIEF D-193 ~ D-202 · ADR-0030 · 태그 `core-v0.5.0`)

사용자 요청으로 게임 전체의 그림과 화면을 다듬었다(`docs/game-design/ART_POLISH.md`, 화면 검토 두 번 — D-195 · D-197). 저장 `boko.save` v1 · 스튜디오 파일 · 스테이지 · 문장 · 규칙과 판정은 그대로다. 네 섬 모듈은 1.1.1 — 이야기 카메라 · 친구와 게시판의 방향 · 모자와 섬 그림만 바뀌었다.

### Added
- 모든 3D 화면이 함께 쓰는 빛과 하늘(`SceneLook`): 따뜻한 해 · 푸른 그늘 · 층이 진 하늘 · 구름바다 · 밤 월드의 별. 명암은 정점 색에 미리 칠한다 — 새 셰이더 · 후처리 · 텍스처 없음
- 허브 섬 자동 꾸밈(`HubDecor`): 길 · 풀과 꽃 · 접지 그림자 · 먼 섬. 구름과 깃발과 풀의 작은 움직임(`HubLife` — 움직임 줄이기면 멈춤)
- 퍼즐 판이 떠 있는 작은 섬으로: 바위 뿌리 · 곁 섬 · 아래 구름 · 월드마다 다른 벽 · 두 톤 물
- 첫 화면의 그린 로고와 꾸민 섬 · 월드맵의 축소 모형 섬(월드 데이터에서 만든다) · 섬 사이 바람길 · 엔딩의 하늘 무대
- 화질 **자동**(새 기본값): 그래픽 칩을 보고 고르고 느리면 한 단계씩 내린다
- 말하는 친구의 3D 얼굴: 대화 · 미션 · 힌트 · 실패 안내 · 이야기 자막(보코와 탱글이도). 이름표는 그 친구 색
- 별항구를 끝내면 고친 배가 하늘에 떠 있고, 모인 네 섬과 새 섬이 보인다. 공장섬에서는 s09 뒤에 숲섬이 보인다
- 창 없이 화면을 찍는 도구 `tools/development/art/run_shot.sh` · `run_p4_flow.sh --no-window`

### Changed
- 화질 「낮음」이 또렷해짐: 3D를 원래 크기로 그리고 가장자리를 다듬는다(전에는 75 %로 줄여 그림)
- 명소와 소품을 모두 다시 만듦(기와집 · 돌탑 · 공장 · 버섯 · 우주 정거장 등 — 크기 · 충돌 · 자리는 그대로, 숲섬 안개 둘레만 몇 cm)
- 2D 화면: 테두리와 옆면이 있는 단추 · 따뜻한 카드 · 섬 지도 같은 스테이지 고르기 · 햇살 무대의 보상 화면 · 제목을 가리지 않는 작은 알림 · 테두리 있는 새 블록 그림
- 이야기 장면: 자막을 가운데로 · 화면 전체를 어둡게 하지 않음
- 퍼즐 화면: 힌트 카드나 실패 안내가 열리면 판이 옆으로 비켜서 목표와 보코가 가리지 않는다 · 실패 안내의 두 문장이 넘기지 않아도 다 보인다 · 새 블록 표시는 이름을 가리지 않는 작은 별 · 접힌 다리가 놓일 자리를 점선으로 보여 준다 · 튜토리얼 손이 단추를 정확히 가리킨다 · 여러 새 블록이 한 카드에 모두 들어간다 · 보상 카드가 열리면 친구의 축하 말풍선을 거둔다(전에는 카드 뒤에 반쯤 덮여 남았다)
- 작은 알림은 창이나 카드가 떠 있으면 기다렸다 나온다(저장 실패와 되돌리기는 바로)
- 실패하면 어디서 잘못됐는지(고리와 그림)가 언제나 다 보이고, 고리 · 번호 · 구름 박자 구슬이 보코를 덮지 않는다
- 1280×720에서도 미션 줄이 말줄임 없이 다 보인다(출시 스테이지 44개, ko · en, 큰 글자) · 가장 큰 보상도 카드가 잘리지 않는다
- 친구와 이야기하면 두 사람이 대화 상자 위에 온전히 보인다 · 머리 위 표시는 그 친구를 가리키는 작은 말풍선 · 구름과 바람개비 날개가 카메라를 가리지 않는다
- 먼 섬이 제 섬의 땅과 나무를 갖는다 · 공장섬 남쪽 빈 바닥에 화단과 짐 부리는 곳 · 다시 보는 여는 이야기는 처음 섬의 모습
- 네 섬의 둥근 아이콘과 섬 완주 배지 = 게임 속 명소를 찍은 그림(모듈 1.1.1)
- 꾸미기 목록 그림 23개 = 실제로 입는 3D 물건 그대로. 목도리와 나비넥타이는 턱 밑에서 어깨로 도는 목둘레
- 한글은 띄어쓰기에서만 줄을 바꾼다

### Fixed
- **BUG-0143**(만드는 중에 찾아 고침 — 공개된 판에는 없음): 월드맵의 섬 모형이 섬 파일을 안전 검사 전에 불러오던 것
- **BUG-0144**(0.4.0에도 있음): 별항구의 엔딩 이야기 약 33초가 빈 하늘만 보이던 것. 공장섬 완료 이야기의 뒤집힌 카메라도
- **BUG-0145**(0.4.0에도 있음): 「보코」 화면이 보코의 뒷모습으로 열리던 것
- **BUG-0146**(0.4.0에도 있음): 공장섬과 별항구에서 게시판과 친구가 광장을 등지고 서 있던 것, 바람개비 날개가 탑과 어긋나던 것
- **BUG-0147**(0.4.0에도 있음): 달리는 동안 목표 개수의 뒷자리가 잘려 "18/20"이 "18/2"로 보이던 것
- **BUG-0148**(0.4.0에도 있음): 작은 화면 영어에서 세 번째 힌트를 열면 프로그램 칸의 단추가 화면 밖으로 밀려나던 것
- **BUG-0149**: 작은 화면에서 블록 이름이 낱말 가운데서 끊기던 것
- **BUG-0150**(0.4.0에도 있음): 바람길 문에서 넓은 바람 띠가 보코를 가리던 것
- **BUG-0151**(만드는 중에 찾아 고침 — 공개된 판에는 없음): 두 줄이 되는 알림의 글이 상자와 화면 밖으로 나가던 것
- **BUG-0064**가 만드는 중에 되살아난 것(보코의 라벤더 · 바다 · 금 · 산호색 몸이 몇몇 바닥에서 덜 갈라져 보임)을 다시 고침: 광장 표지 · 돌 · 밤하늘의 그늘 · 얼굴판

## [0.4.0] — 2026-12-24 (Core MINOR — 스튜디오 A단계, 게이트 PASS · 2026-12-24 승인 · GitHub 시험판, BRIEF D-187 ~ D-192 · ADR-0029 · 태그 `core-v0.4.0`)

아이가 게임 안에서 스테이지를 만들고 직접 풀어 보고 자기 기기에 모은다(`docs/game-design/STUDIO.md`). 네 모듈의 데이터와 `minimum_core_version` 0.3.0, 저장 `boko.save` v1은 그대로다.

### Added
- 스튜디오 모델 · 파일 `boko.studio_stage` v1(`user://studio/`) · `StudioService` · 흐름 STUDIO(T19 · T20). 스튜디오에서 놀아도 코인 · XP · 별 · 배지 · 섬 진행 · 마지막 장소가 바뀌지 않는다
- 화면 넷: 내 스튜디오(3D 그림 카드 · 복사 · 지우기와 되돌리기) · 판 만들기와 목표·블록(놓을 것 17종 · 60° 편집 카메라 · 스위치 잇기 · 되돌리기 50번) · 이름 카드(낱말 100가지) · 결과 카드. 월드맵 위 막대에 「스튜디오」
- 모듈 이름 예약어 `studio`
- 풀 길 찾기 `StudioSolver`: 진짜 규칙으로 갈 수 있는 경우를 모두 훑어, 풀 수 없는 판이면 까닭과 함께 말한다(다 못 보면 막지 않는다)
- 되돌리면 완성(별 · 이름 · 풀이)까지 되살아남 · 하던 블록이 껐다 켜도 남음 · 퍼즐의 「판 고치기」 단추 · 실패한 저장은 될 때까지 다시 쓰기

### Fixed
- **BUG-0142**: 이야기 장면을 볼 때마다 작은 객체 넷이 앱이 꺼질 때까지 남던 것. 출시 점검이 이 결함의 종료 줄을 따로 봐주던 자리도 없앴다 — 이제 하나라도 남으면 오류다
- 게임 파일 속 README가 '아는 사람에게 직접 받은 파일일 때만' 열라고 해서 GitHub에서 받은 집에 맞지 않던 것(D-186)
- 설치 안내의 "다른 컴퓨터로 기록 옮기기"에 `studio` 폴더를 더함 — 빠지면 만든 스테이지가 옮겨지지 않는다(D-191)

### Tools
- `tools/release/run_release_studio.sh`: 포장한 맥 앱에서 스튜디오 만들기 · 다시 켜기 · 폴더 옮기기를 인터넷을 막고 걷는다(게이트 뒤에 더함)

## [0.3.5] — 2026-12-22 (Core PATCH — Phase 8 단계 1.5 빠진 약속 D-170 · D-174 + BUG-0103 ~ 0136 + 창 아이콘 · 부팅 그림, BRIEF D-170 ~ D-181 · 태그 `core-v0.3.5` = Queen)

앞 Phase 보고서가 뒤로 옮긴다고 적고 만들지 않은 것을 모두 만든 PATCH다(사용자 결정 D-170 "모두 만들고 내기" — MODULE_SYSTEM 10.3절 "Phase 8" 2: 모아서 한 번). 네 모듈
`minimum_core_version` 0.3.0은 그대로 읽힌다(새 요구 없음). 저장 `boko.save` v1 · 설정 키 · 모듈 `schema_version` · 검증 코드 · 케이스 수 그대로. **월드 추가가 Core 변경을 요구했나 = 아니오**.
성능 값은 맥(M4) 참고뿐이다 — 저사양에서 재지 않았다. 메모 `docs/phase-reports/PHASE8_NOTES_G.md` · `PHASE8_NOTES_E.md` · `PHASE8_NOTES_H.md` · `PHASE8_NOTES_J.md` · `PHASE8_NOTES_K.md` · `PHASE8_NOTES_L.md` · `PHASE8_NOTES_M.md` · `PHASE8_NOTES_N.md`.

### Added — 첫 화면 · 월드맵(P8-G — BUG-0104, REQ-BRAND-009)
- 메인 메뉴 섬 위에서 저장된 꾸미기를 입은 보코가 쉬고 뒤로 구름이 흐른다. 월드맵에서는 고른 섬 위에 서고 다른 섬을 고르면 뛰어 건너간다(잠긴 섬에는 서지 않고 그쪽을 바라봄). 움직임
  줄이기 = 뛰기 · 구름 흐름 없음 · 고대비 = 메뉴 하늘 흰색, 구름 숨김. 완료 깃발을 낮춰 작은 창에서 위 막대 글자를 가리지 않게 함
- 창 아이콘과 부팅 그림이 엔진 기본 그림에서 보코로(`assets/ui/brand/`, 부팅 스플래시에도 보코 — Queen D-176)

### Added — 실행을 따라가는 표시(P8-E — D-170 ②~⑦ · D-174)
- 한 단계에서 멈추면 다음에 실행할 블록에 점선 + "다음"(판단 블록이면 "다음: 확인하기") — 실행을 바꾸지 않고 알아본다
- 고르지 않은 몸통 40 % 흐리게(고대비 = 빗금 + 점선) · 판단 블록을 누르거나 ↑↓로 고르면 예/아니요의 까닭
- 부른 블록에 "⤵ 함수 실행 중" · 변수 블록 · 알약에 지금 값 "= 6"
- 지금 실행 중인 블록이 1.04배로 커지고 별 점이 맥박 뜀 · 변수 띠에서 바뀐 값이 반짝(움직임 줄이기 = 둘레 고리만)
- 실행 중 직접 넘기면 3초 동안 자동 넘김을 쉼 · 한 단계에서는 지금 블록과 다음 블록을 함께 보이게 넘김

### Added — 구름 발판 · 상단 바(P8-H — D-170 ⑧~⑪)
- 구름 발판: 사라지기 한 박자 전에 구름이 갈라지고, 보코가 서 있으면 발밑 ⏳가 한 번 튄다. 구름에 마우스를 올리면(키보드는 박자 칩) 리듬을 말해 준다
- 상단 바 보상 미리 보기(최고 별 · 첫 클리어 코인, 누르면 미션 패널). 넓은 화면에서만, 미션 줄이 길면 숨는다

### Added — 퍼즐 결과 · 상단 바(P8-J — D-178 · D-179)
- 스테이지를 깨면 "해냈어!" 대신 그 스테이지의 말이 미션을 준 친구의 말풍선으로 나온다(44 스테이지 · ko · en). 말풍선이나 보드를 누르면 바로 보상으로 간다
- 퍼즐 상단 바 제목 앞에 섬 이름과 스테이지 번호(스테이지 선택과 같은 번호). 자리가 모자라면 섬 이름부터 숨고, 미션 줄 · 목표 칩 · 보상 미리 보기의 자리는 바뀌지 않는다

### Added — 월드맵 · 조작 안내 · 확인(P8-K — D-178 · D-179)
- 월드맵 섬 카드에 섬 설명(REQ-MOD-029) · 조작 안내에 달리기 「Shift 누른 채 걸으면 달리기」
- 부팅이 블록 아이콘이 있는지 확인한다(CODING_ENGINE REG-04 — 없으면 부팅 오류)
- 시험: 데이터만으로 새 메커닉 하나(REQ-ARCH-001 ②) · 있는 섬에 스테이지 하나를 더해도 Core가 그대로임(REQ-ARCH-010)

### Added — 실패에서 배우기 · 퍼즐 속 친구 · 반응(P8-L · P8-M — D-180)
- **실패하면 원인 블록이 흔들리고 주황 테두리와 "!"가 붙는다**(REQ-EXEC-017 — BUG-0116). 화면 밖이면 보이게 넘긴다. 목표가 남았으면 "여기서 끝났어", 숫자가 너무 크면 그 값
- 부딪히거나 빈손이었던 블록에는 노란 세모 "!"(BUG-0118), 부딪힌 칸에는 노란 테두리(BUG-0133)
- 퍼즐 보드의 친구가 하는 말이 말풍선으로 보인다(얼굴 · 이름) — 소포 없이 다가가면 무엇이 필요한지 말해 준다(BUG-0117)
- 목표가 남은 채 끝나면 남은 것이 보드에서 반짝이고 그 목표 칩이 흔들린다(BUG-0132)
- 목표 칩이 튀어 오르고 다 이루면 하나씩 ✔로 뒤집힌다 · 처음 자리로 = 작은 연기 · 코인 = 반짝 · 연료가 떨어지면 연료 칸이 깜빡 · 단추에 마우스를 올리면 살짝 커짐(BUG-0119) · 블록을 집고 끼울 때 그림자 · 손 모양 · 반짝(BUG-0131)
- 월드맵 카드와 퍼즐 제목 줄에 섬마다 자기 그림(`map.icon`)

### Fixed
- **BUG-0103** 목표 칩을 눌러도 아무 일이 없던 것 → 보드의 그 칸이 반짝이고 목표 문장이 열린다
- **BUG-0105** 박자 구슬 · 사라짐 예고 · 스위치 연결 점선이 첫 실행 전에는 화면에 없던 것
- **BUG-0106** 좁은 화면에서 상태 칩의 다음 박자 예고 끝이 잘리고, 그대로 있는 구름에도 "구름이 생겨"가 나옴 → 짧은 글 · 바뀔 때만
- **BUG-0107** 빈 자리의 "여기에 넣어요"를 노란 삽입 띠가 가로질러 지운 글처럼 보임 → 띠는 빈 자리 위, 끄는 중에는 둘레
- **BUG-0108** "또는" · "그리고" 조건의 까닭이 결정하지 않은 쪽을 말함 → 그 판단이 나온 쪽
- **BUG-0109** 한 단계 꼬리표: "예"에 ✔ 대신 시계 그림 · 다 돈 반복의 "2번 중 3번째" · 「계속」 뒤에도 남음 · 낱말 가운데 줄바꿈
- **BUG-0110** 움직임 줄이기에서 지금 블록이 화면 밖으로 넘어감 · 실행 중 숫자 칩 위에서 휠이 먹지 않음
- **BUG-0111** 스테이지를 깨거나 실패해도 결과 소리가 나지 않던 것 → 별 수에 맞는 성공 소리 · 부드러운 실패 소리가 실행마다 한 번(떨어짐 · 목표 소리가 잦아든 뒤)
- **BUG-0112** 구름 스테이지의 박자 칩이 누르기에 작던 것(94×44) → 64 이상
- **BUG-0113** 글만 있던 단추에 모두 그림 — 일시정지 · 확인 · 알림 · 안내 · 첫 실행 · 시작 오류 · 허브 · 상점 · 미션 · 꾸미기 칸 · 설정. 지우기는 휴지통, 취소는 뒤로. 모든 화면을 훑는 시험이 다시 빠지지 않게 지킨다
- **BUG-0114** 섬을 끝내고 받는 모자 · 배지의 그림이 꾸미기 · 업적 · 보상 · 알림에서 비어 있던 것
- **BUG-0115** 첫 실행 별명 칸이 어두워 글이 잘 안 읽히던 것 → 밝은 칸 · 진한 글 30 px · 읽히는 자리 글(고대비 포함)
- **성공 하나 = 보상 화면 하나**: 성공 말풍선을 두 번 눌러도(BUG-0127) · 성공 직후 일시정지해도(BUG-0128) · 다시 실행해도(BUG-0129) 별과 코인을 보지 못한 채 지나가지 않는다
- **BUG-0120** ~ **0125** 실행 따라가기 여섯: "▶ 여기" 띠 자리와 사라짐 · 까닭을 연 채 넘기기 · 겹친 흐림 · 마지막 까닭 닫기 · 새 실행은 바로 따라감
- **BUG-0126** 한 단계를 누를 때마다 제어 바 단추 그림 크기가 바뀌던 것
- **BUG-0130** 한 번에 푸는 아이가 둘째 스테이지부터 목표 소리를 못 듣던 것
- 섬 모듈에 글꼴 파일이 들어 있으면 이제 불러오지 않는다(REQ-MOD-910 — 전에는 경고만 하고 불러왔다). 기본 섬 넷에는 글꼴이 없어 달라지는 것이 없다

## [0.3.4] — 2026-12-21 (Core PATCH — Phase 7 단계 6 Core 고침 BUG-0099 · 0100 · 0101 + BUG-0098 부분 + 미리 그리기 계약 방어, BRIEF D-153 ~ D-155 · 판 올림 = P7-F · 태그 `core-v0.3.4` = Queen)

고침뿐인 PATCH다(MODULE_SYSTEM 10.3절 "Phase 7" — 단계 6 고침 뒤 한 번 올림 · 0.3.3과 0.3.4 사이 다른 태그 없음). 네 모듈 `minimum_core_version` 0.3.0은 그대로 읽힌다
(같은 MAJOR · 더 새 판 — 새 요구 없음). 저장 `boko.save` v1 · 설정 키 · 모듈 `schema_version` · 검증 코드 수 · 케이스 수 · 번역 키 그대로 — 새 공개 함수는 진단 · 선택 계약뿐
(`SceneManager.get_warmed_screens()` · `LoadingOverlay.get_drawn_style()` · 음성 어댑터 `watch_focus` · `unwatch_focus` · `forget_missing_voices`). MINOR 사유 없음. **월드 추가가 Core
변경을 요구했나 = 아니오**(Phase 7은 월드를 더하지 않음). **성능 개선을 주장하지 않는다** — 값은 맥(M4) 참고 · 같은 시각 A/B(D-154: 저사양 PC 2차 회차 없음).
반영표 `docs/phase-reports/PHASE7_NOTES_F.md` · 결함 기록 `docs/quality/defects/`. 같은 단계의 다른 작업(P7-P · P7-T2)이 Core 경로를 바꿔 이 판보다 먼저 병합되면 그 줄은 병합 때 더한다(Queen).

### Fixed — 접근성(P7-F)
- **BUG-0100** 움직임 줄이기를 켜도 장면 전환 덮개가 구름 닦기 · 타일 뒤집기 모양으로 움직이던 것(설정이 덮개에 닿지 않음) → `presentation/app/scene_manager.gd`가 전환마다
  덮개에 `set_transition(종류, 움직임 줄이기)`를 넘기고, 덮인 채 설정이 바뀌면 다시 알린다(걷기부터 새 모양). `presentation/ui/overlays/loading_overlay.gd`는 덮기 · 걷기를 시작한
  모양으로 끝까지 그린다(도중에 바뀌어도 덮개가 사라지지 않음). 움직임 줄이기면 모든 전환 = 페이드
- **BUG-0101** 게임 중 운영체제 음성을 깔아도 설정 「보기 편하게」의 읽어 주기 줄이 숨은 채이던 것(BUG-0095 기억이 "음성 없음"도 붙잡음) → 앱 창이 포커스를 다시 얻으면 음성 어댑터가
  **"음성 없음"으로 기억한 언어만** 잊고 다시 묻는다(음성이 있던 목록은 그대로 — BUG-0095 그대로 · `core/infrastructure/platform/godot_speech_adapter.gd` · 조립
  `presentation/app/composition/composition_root.gd` · 설정 탭은 탭을 다시 열지 않아도 다시 판정 — `presentation/menus/settings/settings_screen.gd`). 알려진 한계: 게임 중 음성을
  **지운** 언어는 언어를 바꾸거나 다시 시작할 때까지 기억이 남는다

### Fixed — 틀 시간(P7-F — 맥 참고 값)
- **BUG-0099** 허브 위에서 배움 노트를 처음 열 때 첫 틀이 길던 것(씬 · 스크립트 디스크 읽기 + 안 보이는 쪽 다섯을 한 틀에 짓기) → ① 메뉴 화면 미리 읽기: 앱에서 처음 덮개 연출이 있는
  전환의 덮개 아래에서 한 번, 설정 · 배움 노트 · 보코 상태 씬을 core 범위(앱 수명)로 스레드 로딩(노드는 만들지 않음 — 닫으면 해제 그대로 · 틀을 늘리지 않음 · 연출 없는 전환은 예전 그대로 —
  `scene_manager.gd`) ② 배움 노트 쪽은 처음 고를 때 짓는다(`presentation/menus/learning_guide/learning_guide_screen.gd` — 탭 · 블록 고르기 · 다시 보기 동작 그대로)
- **BUG-0098(부분 — 결함 상태 `분석됨`)** 설정을 처음 열 때 첫 틀이 길던 것 → BUG-0099 ① 미리 읽기(설정 씬 — 여는 호출에서 디스크 읽기가 빠짐). 같은 시각 A/B(맥 참고)에서
  첫 틀 개선은 보이지 않았다(두 쪽 모두 3번 중 1번 100 ms 넘음) — 일곱 탭을 한 틀에 짓고 처음 그리는 남은 몫은 그대로(BUG-0089 설정 몫 — 여는 틀에 음성 목록을 묻지 않음 — 그대로)
- 미리 그리기 계약 방어(R-β 5 — 결함 번호 없음): 화면 계약 `make_warmup()`이 부모가 있거나 트리에 있거나 다시 쓰는 · 해제된 · 노드가 아닌 것을 주면 경고 한 번(`warmup_contract`) 뒤
  건너뛰고(해제하지 않음), 셰이더 키는 실제로 그려진 틀 뒤에만 "데워짐"으로 친다(`scene_manager.gd` — headless는 그리기가 없어 예외)

### Changed
- 판 글자: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` = 0.3.4 · 저장 견본 `tests/fixtures/saves/v1/new_default.json` `core_version`
- 시험(회귀 `@test-id`): BUG-0100 `tests/integration/scene/test_p7_f_cover_reduce_motion.gd` · BUG-0101 `tests/integration/ui/test_p7_f_voice_recheck.gd` · BUG-0099 · 0098
  `tests/integration/scene/test_p7_f_menu_first_open.gd` · 미리 그리기 방어 `tests/integration/scene/test_p7_f_warmup_contract.gd` · BUG-0090 보강(움직임 줄이기 강제 구동 · 고대비 다시 그림)
  `tests/integration/ui/test_p7_o1_puzzle_redraw.gd` · 판 시험 `test_core_version_is_semver_0_3_4`
- 문서: 발자국 번호 대비 — 보통 모드 UX-R11 예외 · 고대비 100 %가 접근 경로(사용자 결정 D-156 — UI_UX_SPEC 0.4.23 · 코드 바뀜 없음)

## [0.3.3] — 2026-12-20 (Core PATCH — Phase 7 단계 1 · 3 Core 고침 BUG-0064 · 0088 · 0089 · 0090 · 0093 · 0094 · 0095 · 0096 · 0097 + 발자국 번호 모양(사용자 결정 D-142), BRIEF D-130 ~ D-146 · 판 올림 = 통합 P7-I2 · 태그 `core-v0.3.3` = Queen)

고침뿐인 PATCH다(MODULE_SYSTEM 10.3절 "Phase 7" 1 — 단계 1 Core 고침은 작업마다 main에 병합하되 판은 그대로, 단계 3 통합 뒤 한 번 올림 · 0.3.2와 0.3.3 사이 다른 태그 없음).
네 모듈 `minimum_core_version` 0.3.0은 그대로 읽힌다(같은 MAJOR · 더 새 판 — 새 요구 없음). 저장 `boko.save` v1 · 설정 키 · 모듈 `schema_version` · 검증 코드 수(157) ·
케이스 수(164) · 번역 키 그대로. 모듈 최상위 허용 파일 이름(BUG-0088)은 정본 목록과 이름 규칙이 서로 어긋나던 것을 맞춘 고침이다 — 0.3.2에서 읽히던 모듈은 0.3.3에서도
읽힌다(소문자 `readme.md` 등은 0.3.2에서 경고 `FILE_UNEXPECTED`뿐이었고 0.3.3에서는 경고 없음 · 대문자 이름은 두 판 모두 `FILE_BAD_NAME` 오류). OD-30 호환 그래픽 모드 칸은 열지
않아(D-149) 설정 키가 늘지 않았다 — MINOR 사유 없음. **월드 추가가 Core 변경을 요구했나 = 아니오** — Phase 7은 월드를 더하지 않았고(새 G-1′ · 새 모듈 없음), 이 판의
Core 변경은 측정(P6-M · P7-M · RD-LOW 1차)과 창 시험이 찾은 결함 고침 · 사용자 보기 결정(D-142)이다. **성능 개선을 주장하지 않는다** — 판정은 단계 4 P7-M 2차 · 기준 기기 기록
(D-149: 저사양 PC 2차 회차 없음). 반영표 `docs/phase-reports/PHASE7_NOTES_{O1,O2,O3,LK,R,I1,I2}.md` · 결함 기록 `docs/quality/defects/`.

### Fixed — 틀 시간 · 메모리(P7-O1 · P7-O2 · P7-LK · P7-I1)
- **BUG-0090** 퍼즐 화면 새 블록 카드 그림이 틀마다 장면 전체를 다시 그리던 것(P6에서 퍼즐 여유 틀 +117 ~ 128 %) → 장면을 층(바탕 · 소품 · "?" · 보코 · 방향 화살 · 칩과 리본)으로
  나눠 한 번 그리고 움직임은 층의 변환으로만, 다시 그리는 때는 준비 · 리본 글 · 움직임 줄이기 · 테마 · 크기 · 정해진 박자뿐(`presentation/procedural/new_block_art.gd` —
  장면 값 · 그리는 차례 · 공개 함수 그대로, 움직임 줄이기 그림은 옛 코드와 같음 0 px)
- **BUG-0094** 허브 · 퍼즐 · 월드맵에 들어갈 때마다 같은 재질 셰이더를 다시 컴파일하고 macOS GL → Metal 층이 지운 프로그램 몫을 남겨, 장면에 들어갈 때마다 프로세스 메모리
  (phys_footprint)가 약 +12 ~ 14 MB 늘던 것 → 새 `presentation/app/shader_keeper.gd`(`ShaderKeeper` — 셰이더 키마다 재질 하나를 앱 수명 동안 쥠 · 상한 512 · 노드는
  캐시하지 않음) + `presentation/app/scene_manager.gd` S2(ADR-0024 개정 — 결정 5 보충)
- **BUG-0097** 메인 → 월드맵 전환에서 덮개가 다 덮이는 틀 안에 새 장면 짓기 · 첫 그리기(셰이더 컴파일)를 해 그 틀(98.7 ~ 116.3 ms)이 덮개 밖으로 잡히던 것 → 덮개 연출이 있는
  전환은 다 덮인 **다음 틀**에 짓고, 첫 그리기 뒤 보통 틀 하나를 지나 덮개를 걷는다(`scene_manager.gd` — 전환이 2 ~ 3틀 길어짐 · 덮개 길이 0 · 실패 길은 그대로 · ADR-0024 개정)
- **BUG-0089** 설정 열기 첫 틀 107 ~ 119 ms · 월드맵 위 보코 상태(꾸미기 탭) 열기 첫 틀 ~200 ms(덮개 밖 > 100 ms) → ① 설정: 운영체제 음성 목록은 「보기 편하게」 탭을 볼 때만
  묻는다(P7-O2 — `presentation/menus/settings/settings_screen.gd`) ② 보코 상태: 미리보기 3D는 연 다음 틀에 짓고(P7-O2), 월드맵에 들어가는 덮개 아래에서 미리보기를 한 번
  미리 그린 뒤 그 셰이더 키를 앱 수명 동안 남긴다(P7-I1 — 화면 계약 선택 메서드 `make_warmup()` · `SceneManager.keep_shaders_from` — `presentation/menus/character_status/character_status_screen.gd` ·
  `presentation/menus/world_map/world_map_screen.gd`). ADR-0024 "닫으면 해제"(노드)는 그대로
- **BUG-0095** 읽어 주기를 켜면 🔊 단추 · 음성 어댑터가 확인마다 운영체제 음성 목록을 새로 묻던 것(M4 한 번 42 ~ 69 ms) → 음성 어댑터 한 곳이 언어별로 기억하고 언어 ·
  읽어 주기 설정이 바뀔 때만 비운다(`core/infrastructure/platform/godot_speech_adapter.gd` · 조립 `presentation/app/composition/composition_root.gd` — 🔊 단추 동작 그대로)
- 허브 바람방울 반짝(P7-O3 — 결함 번호 없음, 조사 PB C-2): 방울마다 따로 만들던 입자 재질 · 조각 메시 · 곡선을 허브 하나에서 한 벌만 만들고, 보이는 상자를 반짝이 닿는 곳
  (1.4 × 1.5 × 1.4 m — 예전 8 m)으로 줄여 화면 밖 방울은 엔진이 처리 · 그리기를 하지 않으며, 품질 입자 비율을 이미 붙은 반짝에도 곧바로 건다(`presentation/procedural/procedural_fx.gd` ·
  `presentation/explore/hub_bells.gd`). 그림 · 움직임 줄이기 대체(멈춘 반짝) 그대로, '낮음' 품질 규칙은 바꾸지 않음(Q-PB-7 — D-149)
- 글 검사 빠른 길(P7-O3 — 조사 PB C-5): `LocKey.has_control_char`를 글자마다 돌던 반복 대신 코드 포인트 정렬 + 이분 탐색으로(같은 판정 — `core/domain/localization/loc_key.gd`)

### Fixed — 화면 · 크래시(P7-O2 · P7-R)
- **BUG-0096** 편집기 프로그램 칸의 가로 넘김 띠(◀ ▶)가 어떤 칸 크기(예: 논리 1280×1024 · 1600×1200)에서 한 프레임 안에 켬 · 끔을 끝없이 번갈아 엔진이 강제 종료되던 것 →
  띠를 끈 꼴의 칸 크기로만 판단(같은 입력 = 같은 답 — `presentation/editor/program_area_view.gd`). 띠가 꺼진 채 세로 막대가 마지막 13 px를 가리던 것도 같이 없어짐
- **BUG-0093** 설정 「화면」 · 「게임」 탭의 선택 단추 줄이 큰 글자 · 긴 번역에서 줄바꿈하지 않아 화면이나 카드 밖으로 넘치던 것(출시 언어 en · large · 1280×720에서도) →
  이름 칸 240(넘치면 줄바꿈) + 단추 묶음이 남은 폭에서 다음 줄로 · 소리 · 실행 속도 슬라이더 폭을 카드 안쪽 폭에 맞춤(`settings_screen.gd` — 넓을 때는 예전과 같은 한 줄,
  단추 이름 · 크기 · Tab 차례 그대로)

### Fixed — 데이터 · 모듈(P7-O3)
- **BUG-0064** 꾸미기 몸 색 일부가 타일과 갈라져 보이지 않던 것(창 실측 규칙 ② 76/80) → 라벤더 `#B69CFF` → `#A7B1FE` · 바다 파랑 `#4D8BFF` → `#0096D6`
  (`core/data/progression/cosmetics.json` · 카드 아이콘 `assets/ui/icons/cosmetics/color_{lavender,ocean}.svg` — id · 이름 · 슬롯 · 가격 그대로 · GAME_DESIGN v0.4.15 · 창 실측 80/80).
  새 색 이름 어울림은 사람 아트 검토 대기
- **BUG-0088** 모듈 검증기 최상위 허용 파일 `README.md` · `CREDITS.md` · `LICENSE.txt`(대문자)를 같은 검증기의 이름 규칙(`FILE_BAD_NAME`)이 오류로 막던 것 → 허용 목록을
  소문자 `readme.md` · `credits.md` · `license.txt`로(`core/application/module/module_validator.gd` · MODULE_SYSTEM v0.7.23). 새 코드 없음 · 대문자 이름은 그대로 오류

### Changed — 보기(사용자 결정 D-142)
- 퍼즐 보드 발자국 번호: 흰 원판 · 잉크 테두리를 빼고 **숫자만**(22 px caption + 종이색 테두리 4 px · 불투명도 55 % · 고대비 100 %) — 지나간 칸 번호가 크고 진해 보드 그림을
  해친다는 사용자 의견(`presentation/hud/overlay_marks.gd` · UI_UX_SPEC 0.4.22 6.3절). 최소 글자 22 px(UX-R09) 그대로

### Changed
- 판 글자: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` = 0.3.3 · 저장 견본 `tests/fixtures/saves/v1/new_default.json` `core_version`
- 시험(회귀 `@test-id`): BUG-0090 `tests/integration/ui/test_p7_o1_puzzle_redraw.gd` · BUG-0089 · 0093 `tests/integration/ui/test_p7_o2_settings_status.gd` · BUG-0095
  `tests/integration/ui/test_p7_o2_voice_list_cache.gd` · BUG-0094 `tests/integration/scene/test_shader_keeper.gd` · BUG-0097 `tests/integration/scene/test_p7_i1_first_frame.gd` ·
  BUG-0096 `tests/integration/ui/test_p7_r_hscroll_band.gd` · BUG-0088 `tests/module/test_module_top_files.gd` · BUG-0064 `tests/ui/test_boko_separation_windowed.gd`(창) ·
  발자국 번호 `tests/unit/presentation/puzzle/test_overlay_path_numbers.gd` · 반짝 `tests/integration/explore/test_hub_bells_glint.gd` · 글 검사
  `tests/unit/domain/localization/test_loc_key_control_fast.gd` · 판 시험 `test_core_version_is_semver_0_3_3`

## [0.3.2] — 2026-12-19 (Core PATCH — Phase 6 단계 4 창 게이트 W1을 막은 화면 결함 BUG-0091 · 0092만 고침, BRIEF D-122 · 작업자 P6-FL · 태그 `core-v0.3.2` = Queen)

고침뿐인 PATCH다 — Core 0.3.1 동결의 예외(게이트를 막는 결함만, Queen D-122). 네 모듈 `minimum_core_version` 0.3.0은 그대로 읽힌다(같은 MAJOR · 더 새 판 —
새 요구 없음). 저장 `boko.save` v1 · 모듈 `schema_version` · 검증 코드 수(157) · 번역 키 그대로. **월드 추가가 Core 변경을 요구했나 = 아니오** — 두 결함 모두 창 시험
UX-A03(`tests/ui/test_puzzle_layout_windowed.gd`)이 찾은 Core 화면의 배치 결함이다. 반영표 `docs/phase-reports/PHASE6_NOTES_FL.md` · 결함 기록 `docs/quality/defects/`.

### Fixed — 화면 배치(P6-FL)
- **BUG-0091** 설정 쪽 한 줄 설명(`_desc`)과 라이선스 원문에 걸린 최소 폭 800(카드 둘) 때문에, 큰 글자 · 긴 번역으로 탭 줄이 넓어지면(xx · large — 1280×720)
  정보 쪽이 카드와 화면 오른쪽 밖으로 넘치던 것(창 게이트 126줄 — 정보 접힘 63 + 라이선스 펼침 63) → 설명 · 원문은 쪽 폭에서 줄바꿈(언어 탭 설명과 같은 꼴),
  제품 이름도 쪽보다 길면 줄바꿈(`presentation/menus/settings/settings_screen.gd`). ko · en 보통 글자 · Regular 화면은 보이는 것이 같다(전에도 쪽 폭만큼 채움)
- **BUG-0092** 보상 카드 몸통 높이 한도를 열 때 한 번만 재서, 큰 논리 화면(예: 1920×1080 창 · UI 배율 1.25 = 1536×864)에서 연 카드가 그 뒤 작아진 화면
  (1280×720 · 1366×768)에서 단추 줄(다시 하기 · 섬으로 · 다음)을 화면 아래로 밀던 것(창 시험에서 보상이 열리는 순간의 화면 크기에 따라 "가끔" — 162줄) →
  화면 크기 · UI 배율이 바뀔 때와 몸통 내용 높이(언어 · 글자 크기)가 바뀔 때 다시 잼(미션 패널 · 새 블록 카드와 같은 꼴 — `presentation/menus/reward/reward_screen.gd`).
  넘치는 몸통의 아래 끝이 🎬 다시 보기 단추를 가로지르면 그 줄 위에서 끊는다(단추가 몇 px만 보이는 채로 서지 않게 — 넘겨서 다 봄. 다시 재면서 한도가 화면마다
  달라져 창 시험 IT-LO-08이 찾음: xx · Compact 카드를 1920×1080에서 305×7)

### Changed
- 판 글자: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` = 0.3.2 · 저장 견본 `tests/fixtures/saves/v1/new_default.json` `core_version`
- 시험: `tests/integration/ui/test_p6_fl_layout_fixes.gd`(headless — `@test-id BUG-0091` · `BUG-0092`(큰 화면에서 연 카드) + 짝 시험(실제 W1 보상의 🎬 줄 — 태그 없음)) · 판 시험 `test_core_version_is_semver_0_3_2`

## [0.3.1] — 2026-12-18 (Core PATCH — Phase 6 단계 5 반박 검토 R-α · R-β가 찾은 결함 고침 BUG-0070~0087(0064 제외) · 단계 6 F1 · F2 · F3 · 통합 P6-I1, BRIEF D-119 · D-120 · 태그 `core-v0.3.1` = Queen)

고침뿐인 PATCH다. 네 모듈 `minimum_core_version` 0.3.0은 그대로 읽힌다(같은 MAJOR · 더 새 판 — 새 요구 없음). 저장 `boko.save` v1 그대로 — 선택 칸
`progress.worlds.<id>.hub_collectibles_bonus` 하나를 더했다(R-5: Core 0.2.2가 읽고 다시 써도 지우지 않음 — `PHASE6_NOTES_F2.md` 4절). 모듈 `schema_version` ·
검증 코드 수(157) 그대로. **월드 추가가 Core 변경을 요구했나 = 아니오** — 이 판의 Core 변경은 모두 단계 5 검토가 찾은 결함(이전 Phase부터 있던 것 · 0.3.0이 만든 것)의
고침과 통합 몫이다. 콘텐츠 병합(G-1 · G-1′ — CU1)이 Core 파일을 요구한 일은 없고, 모듈 자산 대장(아래 Changed)은 오히려 앞으로 월드를 더할 때 Core 대장을
고치지 않게 한다. 반영표 `docs/phase-reports/PHASE6_NOTES_{F1,F2,F3,ID2,I1}.md` · 결함 기록 `docs/quality/defects/`.

### Fixed — 화면 · 접근성(P6-F1)
- **BUG-0075** 모달(확인 상자 · 쉬어 가기 등)을 닫으면 키보드 초점이 사라지던 것 → 열 때 아래 화면 초점을 적고 닫을 때 돌려줌(`presentation/ui/ui_manager.gd`)
- **BUG-0076** 쉬어 가기 카드가 새 블록 카드 · 코치 말풍선 · 허브 대화 · 컷신 · 구매 확인 위에 뜨던 것 → 화면이 알리는 선택 계약 `has_blocking_overlay`까지 "겹창 열림"으로 셈
  (`ui_manager.gd` · `presentation/ui/overlays/break_reminder_clock.gd` · `presentation/editor/coding_editor_screen.gd` · `presentation/hud/explore_hud.gd` ·
  `presentation/menus/character_status/character_status_screen.gd`)
- **BUG-0077** Tab 초점을 받는 넘기는 글 영역(배움 노트 · 실패 패널 몸통 · 설정 정보 쪽)에 포커스 링이 없던 것 → 테마 `ScrollContainer` 안쪽 링 · `draw_focus_border`
  (`presentation/ui/theme/theme_factory.gd` · `presentation/menus/learning_guide/learning_guide_screen.gd` · `presentation/hud/failure_panel.gd`)
- **BUG-0074** 별명 칸(LineEdit) · 설정 슬라이더에 포커스 링이 없던 것 → 테마 `LineEdit` · `HSlider` focus 상자 + 엔진이 그리지 않는 슬라이더 링을 새 위젯
  `presentation/ui/widgets/focus_ring.gd`로(UIManager가 슬라이더마다 붙임)
- **BUG-0078** NPC 대화를 Enter · Space로 끝낼 때 SCRIPT ERROR(닫힌 뒤 뷰포트) → 뷰포트를 먼저 잡음(`presentation/hud/dialogue_box.gd`)
- **BUG-0079** 탐험 HUD 「조작 안내」 ✕ · 길 안내 켜기/끄기를 키보드로 못 누르던 것 → Esc = 카드 먼저 닫기(뒤로 규칙) · 새 입력 동작 `guide_toggle` = **G**
  (`project.godot` · `presentation/input/input_manager.gd` · `presentation/explore/world_hub_controller.gd` · `explore_hud.gd`) · 카드 둘째 줄 「G 길 안내」
  (`localization/{ko,en}/explore.json` 새 키 `core.ui.hub.controls_guide`)
- **BUG-0071** 끝낸 스테이지 타일이 그 미션 대신 NPC의 다음 미션을 수락하던 것 → 타일 미션의 제안(다시 하기)을 띄움(`presentation/menus/stage_select/stage_select_screen.gd`)
- **BUG-0072** 옷장 칸 · 입기 · 벗기 뒤 키보드 초점이 사라지던 것 → 다시 그린 같은 자리에 돌려줌(`character_status_screen.gd`)
- **BUG-0073** Compact 제어 바가 긴 번역 · 큰 글자에서 넘치던 것 → 마지막 단계로 단추 글 끝 줄임표(`presentation/editor/control_bar.gd`)

### Fixed — 진행 · 저장 · 소리 · 문장(P6-F2)
- **BUG-0081** 바람방울 월드 보너스가 월드당 한 번이 아니던 것 → 선택 칸 `hub_collectibles_bonus`(bool) · 옛 저장은 불러온 직후 한 번 보충(Queen D-120 Q-F2-1 —
  0.3.0 저장은 한 번 더 받을 수 있음, 0.3.0은 배포한 적 없음) · 모듈이 방울을 더하거나 빼도 다시 주거나 못 받는 일 없음(`core/domain/save/save_data.gd` ·
  `core/application/progression/progression_service.gd`)
- **BUG-0085** 선택 키 하나가 깨지면 저장 전체를 무효로 보던 것 → 그 키만 버리거나 고치고 경고 `save_optional_repaired` · 누적 통계(플레이 시간 등)는 2^31−1에서 멈춤
  (`save_data.gd` · `core/application/save/save_manager.gd` · `progression_service.gd`)
- **BUG-0086** 실행 시작에서 열린 업적이 강제 종료 뒤 같은 토스트로 두 번 나오던 것 → 알림 전에 바로 저장(`progression_service.gd`)
- **BUG-0083** 읽어 주기가 표시 꼴(엔티티 · 태그 꼴 · 제어 문자)을 그대로 넘기던 것 → 넘기기 전 다듬기(`core/infrastructure/platform/godot_speech_adapter.gd`) ·
  모듈 문장 검사가 태그 꼴 · 제어 문자를 기존 코드 `LOC_BAD_VALUE`로(builtin 경고 / 외부 오류 — `core/domain/localization/loc_key.gd` ·
  `core/application/localization/json_catalog_loader.gd` · `core/application/module/module_validator.gd`). 실기기 음성 확인은 대기
- **BUG-0070** 해제된 퍼즐 보드의 소리 대기열이 SCRIPT ERROR를 내던 것 → 캐스트 전에 버림(`presentation/audio/audio_manager.gd`)
- **BUG-0080** 업적 이름과 조건이 어긋나던 것 → 「첫 미션 성공」→「첫 스테이지 성공」 · 「그리고·또는 탐정」→「그리고 탐정」 · 「효율 장인」→「별 세 개 달인」(`localization/{ko,en}/achievements.json`)
- **BUG-0082** 업적 시험이 알림 자리(그 스테이지 보상 화면 · 다음 실행 토스트)를 보지 않던 것 → 시험만(제품 변경 없음)

### Fixed — 출시 준수(P6-F3)
- **BUG-0084** 대장이 "빌드에 포함"이라 적은 라이선스 글 7개가 내보낸 PCK에 없던 것 → 모든 내보내기 프리셋 `include_filter`(`export_presets.cfg`) · 설정 ℹ 정보 탭
  「만든 사람들」 · 「라이선스 전문」(빌드 안 원문 · 엔진 MIT · 키보드 넘김 — `presentation/menus/settings/settings_screen.gd` · `localization/{ko,en}/settings.json`)
- **BUG-0087** 모듈 폴더 그림 16개가 대장에 없고 자산 검사가 모듈을 보지 않던 것 → 대장 행(`assets/THIRD_PARTY.md`) · CI C4 자산 검사가 배포 자산 전부를 대장과 대조
  (`tools/development/asset_check.gd` · `asset_check_ledger.gd` · `asset_check_export.sh` — 개발 도구)

### Changed
- **아이에게 보이는 배움 노트 글 = 반말**(Queen D-119 RB-08 · D-120 Q-F2-2): 과정 도장 3(`localization/ko/guide.json`) · 블록 desc 30 · 해요체 help 9 ·
  help가 desc와 같던 블록 21개는 「더 알아보기」 한 줄(`localization/{ko,en}/blocks.json` — en은 help 한 줄만)
- **모듈 자산 대장**(Queen D-120 Q-F3-1 · P6-I1): 모듈 폴더 맨 위 선택 파일 `third_party.md`(Core 대장과 같은 표 꼴 · 모듈 폴더 기준 경로 · 모듈 안 이름 규칙 때문에 소문자) — 모듈 자산은 Core 대장
  또는 자기 모듈 대장에 있으면 통과, 자기 폴더 밖은 덮지 못함(`asset_check_ledger.gd`) · 검증기 최상위 허용 항목에 더함(`module_validator.gd`)
- **라이선스 원문 안 웹 주소 = UX-H10 예외**(Queen D-120 Q-F3-2): 원문 Label 표지(`settings_screen.gd`) · 검사는 웹 주소 범주만 빼고 그대로(`tools/development/uxh_check.gd`)
- 개발 도구 화면 순회 `presentation/app/debug/ui_tour.gd`(디버그 개발 인수에서만 — 릴리스는 무시): P6 새 화면을 실제 값으로(실제 보상 · 보코 상태 · 배움 노트 · 🔊 ·
  보호자 공간 · 쉬어 가기 · 새 블록 카드 · 끝 화면 · 허브 방울 HUD — P6-D) · 그림 없는 실행 판별 = 찍기 시도 · 설정 정보 탭(접힘 · 라이선스 펼침 — P6-I1)
- 판 글자: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` = 0.3.1
- 정본 줄(P6-I1 — D-120): GAME_DESIGN 0.4.13 · UI_UX_SPEC 0.4.20 · ARCHITECTURE 0.9.20 · DATA_MODEL 0.7.18 · MODULE_SYSTEM 0.7.21 · TEST_PLAN 0.7.26 ·
  CODING_ENGINE 0.4.11 · ADR-0026(`guide_toggle` 행) · 와이어프레임 WF-04 · WF-13 — 코드 이름 · 개수 157 · 케이스 수 164 · 계획 시험 664 그대로

## [0.3.0] — 2026-12-13 (Core MINOR — Phase 6 "꾸미기·업적·바람방울·소리·접근성·새 화면" · 태그 `core-v0.3.0` = Queen, BRIEF D-111~D-115)

0.x의 MINOR라 모듈 `minimum_core_version` 0.2.0 · 0.2.1 · 0.2.2는 그대로 읽힌다(같은 MAJOR · 더 새 판). 저장 `schema_version` 1 그대로 — 새 칸은 모두 선택(v1 유지).
Phase 6 단계 1a·1b(P6-PR · AX · CS · LG · PC · EX · ED · AR · SN · T)가 만든 것 + 단계 1.5 통합(P6-I0 — 반영표 `docs/phase-reports/PHASE6_NOTES_I0.md`).

### Added
- **꾸미기 23**(Core 19 + 월드 모자 4 — 모자·옷·몸 색·장식 칸) · **상점**(보코 상태 화면 안 — 코인으로 사기, 돈 말 없음 · 확인 상자 · 읽기 전용 저장 안내) · **업적 25**(Core 21 + 월드 4 — 블록 6 · 실행·별·바람방울 등, 알림 토스트 대기열) · 레벨 업 배너 · 보상 화면 🎬 다시 보기
- **바람방울**(허브 `hub.collectibles` — `visible_when` · 줍기 규칙 · 마커 없음 = 그 방울만 빼고 보고서 문제 · HUD 🔔 수 · 월드 보너스) · 허브 **클릭으로 이동**(막힘 감시) · 길 안내 곡선 · 미션 시작·끝 컷신
- **저장 선택 칸**(DATA_MODEL §12.3 — `cosmetics_owned` · `equipped` · `achievements` · `worlds.<id>.hub_collectibles` · `stats.hub_collectibles_total` · `stats.play_time_sec` 등, v1 그대로 읽고 씀) · 플레이 시간 시계(메뉴·일시정지·창을 떠난 동안은 세지 않음)
- **소리**: 합성 효과음 31(`assets/audio/sfx/boko_synth/` — 자체 제작) · 음악 6곡(CC0 — 타이틀 · 섬 넷 · 엔딩) · 보드 사건 소리 · 창을 떠나면 소리 끄기 · 끝낼 때 소리를 먼저 멈춤
- **접근성**: 읽어 주기 포트(`SpeechPort` — 운영체제 음성이 그 언어에 있을 때만 🔊 · 설정 줄) · 고대비(2D UI — 테마 색 묶음 `BokoPalette`) · 색 무늬(블록 범주 띠)
- **새 화면 넷**: 보코 상태 `character_status`(WF-12 탭 넷 · 3D 미리보기) · 배움 노트 `learning_guide`(WF-13 탭 다섯) · 보호자 공간 `parent_corner`(2초 꾹 관문 · 진행 요약 · 진행 지우기 3초 꾹 + 확인 + 백업) · 쉬어 가기 카드 `break_reminder`(퍼즐 실행 중에는 미룸)
- 새 블록 카드 그림(`NewBlockArt` — 보코가 그 동작을 되풀이) · 자산 키(메시·효과 — 바람방울 `core.mesh.wind_bell` · `core.fx.bell_glint` 등)

### Changed — 단계 1.5 통합(P6-I0)
- 셸 조립: 읽어 주기 = `GodotSpeechAdapter`(CR-AX-1) · 플레이 시간 시계 `AppServices.play_clock`(셸 `_process`가 poll · 창 포커스 · 끝낼 때 flush — CR-PR-4) · 쉬어 가기 시계 부착(CR-PC-3 — 두 시계의 "세지 않는 때" = `PlayTimeClock.counts` 한 곳) · `UIManager.sfx_requested` → `AudioManager`(CR-CS-3) · 진행 지우기 실행기(CR-PC-1 안 A — `presentation/app/` 한 줄, R-19 그대로)
- 화면 표 등록: `learning_guide` · `parent_corner`(SCREENS) · `break_reminder`(MODALS) → 일시정지 📖 · 메인 메뉴 👪가 실제로 열림 · 입구 더함: 설정 「👪 보호자」 탭 · 월드맵 📖 · 퍼즐 📖 = 배움 노트 push(이 스테이지 · 편집 중만)
- 이야기 다시 보기를 허브(일시정지 위 포함)에서도(전이표 `replay_world_intro`·`replay_world_complete` HUB — CR-LG-5)
- 블록 업적 6이 실제 실행에서 풀림(`StageOutcomeService` — 이번 실행 프로그램의 블록 종류, CR-PR-2) · 저장을 불러온 직후 업적 평가 한 번(옛 저장이 이미 채운 업적 — CR-PR-3)
- 보코 장착이 허브·퍼즐 보코에 보임(`LoadoutResolver` — CR-CS-1·CR-CS-2 · 허브 위에서 갈아입으면 바로) · 미션 패널 「시작!」 = 허브 `start_mission`(수락 → 시작 컷신 → 스테이지 — CR-EX-1) · 👕 글 키 하나(`core.ui.character` — Q-EX-2)
- 바람방울 그림 = 자산 키만(대체 `procedural:` 길 없앰 — CR-EX-3) · 로딩·코치·컷신 덮개 색 = `BokoPalette`(CR-AX-4 나머지) · 새 블록 리본 글 ≥ 22 px · 띠 길이 맞춤(긴 번역 넘침 없음 — CR-ED-7)
- 보코 상태 화면이 저장·Core 자료를 직접 읽지 않음(ProgressionService 질의 — CR-CS-4·CR-CS-5) · 개발 인수 `--dev-edit`(기준 해답을 넣기만 — kill 하네스 draft 지점, CR-T-1)

### Fixed — 단계 1.5 미리 합치기·대리 점검·통합이 찾은 것(`docs/phase-reports/PHASE6_NOTES_I0.md` 2·3절 · `docs/quality/defects/INDEX.md`)
- **BUG-0065** 모듈 `theme.music`에 Core 음악 키(`core.music.*` — 정본 DATA_MODEL §1.6)를 쓰면 검증기가 `WORLD_BAD_VALUE`로 막아 모듈이 격리되던 것 → `theme.music`만 Core 키 종류 `music`을 받고 자산 키 표에서 확인(`REF_UNKNOWN_CORE_ASSET_KEY`), 다른 종류 Core 키는 그대로 막음 · JSON Schema 사본 고침(콘텐츠 미리 합치기 1차가 찾음 — 네 모듈 모두 격리)
- **BUG-0066** 끝낼 때 프로세스가 abort(134)로 끝나던 것(셸이 정적 값에 넣은 진행 지우기 실행기 람다가 스크립트 내림 뒤까지 남음) → 셸이 트리에서 나갈 때 거둠
- **BUG-0067** 월드맵 📖 · 👕 · ⚙로 연 화면을 닫고 돌아오면 키보드 포커스가 없어 Tab이 아무 데도 닿지 않던 것 → `UIManager`가 덮을 때 포커스를 적어 두고 다시 드러낼 때 돌려줌(키보드만 대리 점검이 찾음)
- **BUG-0068** 📖 배움 노트 블록 상세가 설명과 같은 문장을 「더 알아보기」에 한 번 더 그리고 🔊가 두 번 읽던 것 → 같은 글이면 「더 알아보기」를 두지 않음(창 대리 점검이 찾음)
- **BUG-0069** 「모두 지우기」 뒤 "블록 n개를 뺐어 · 되돌리기" 말풍선이 다음 편집 뒤에도 남아 [되돌리기]가 방금 편집을 되돌리던 것 → 다음 편집에서 닫음(창 대리 점검이 찾음)
- 월드맵 위 막대: 언어·테마를 바꾼 같은 프레임의 옛 폭으로 맞춰 en 1280에서 ⚙가 화면 밖으로 나가던 것 → 다음 프레임에 한 번 더 맞춤 · 글을 숨겨도 자리가 안 나는 단추(👕)는 글을 그대로 둠
- 설정 「👪」 탭 en 글이 xx 의사 로캘 168 px를 넘어 큰 글자에서 설정 칸이 화면 밖으로 밀리던 것 → en "Parents"
- 결함 기록 상태: BUG-0022(허브 길 안내 곡선 — P6-EX) · BUG-0059(en 허브 문장 — P6-EX) · BUG-0063(`module.discover_ms` 로그 — P6-PR) → `수정됨`(게이트 CI 뒤 `검증됨`)

## [0.2.2] — 2026-12-12 (Core PATCH — Phase 5 단계 5 반박 검토 R-α·R-β가 찾은 Core 결함 · 0.2.1 동작 정리, BRIEF D-103)

분류(R-α RA-07 기준 — 항목마다): **이전 Phase Core 결함** = 0.1.0(Phase 4까지) Core에 있던 것 · **Phase 5 Core 0.2.0 결함** = 이번 Phase가 만든 Core(새 화면·자산·문장)의 결함 · **0.2.1이 만든 동작 변화 되돌림·정리**.
월드 데이터는 고치지 않았다. 모듈 `minimum_core_version`(D-103 ②) = W2 0.2.1 · W4 0.2.2 · W3 0.2.0 — 모듈 수정 G-1′(P5-C5) 몫. 저장·모듈 `schema_version` 그대로. 반영표 `docs/phase-reports/PHASE5_NOTES_F2.md`.

### Fixed
- **「변수 만들기」·⋯ 키보드 길(RB-01 — 이전 Phase Core 결함, 새 월드 W4가 처음 드러냄 · important)**: 프로그램 영역 머리줄 도구(기록하기·↶·↷·「변수 만들기」·⋯)가 Tab 정지점이 아니어서(누름 초점만) 프리셋 변수가 없는 W4 s07·**s12(엔딩 스테이지)**를 키보드만으로 풀 수 없었다(UX-H09). 화면 Tab 사슬에 프로그램 영역 다음 정지점으로 · Enter = 누름 · 「변수 만들기」 뒤 초점 유지 · ⋯를 키로 열면 「모두 지우기」에 초점(Esc = 닫기) · 팔레트 ↑↓가 **꺼진 타일도** 고른다(Enter = 이유 말풍선 — 마우스와 같음). Tab 사슬이 정지점 자신보다 조상(프로그램 영역)을 먼저 잡아 머리줄 도구에서 멈추던 것도 고침. 시험: 실제 셸에서 메인 메뉴부터 키 이벤트만으로 W4 s07 ★3(키 204 · 마우스 0) · s05·s06 ★3(R-β 대조)
- **알약 키보드 고르기·빼기(RB-02 — 이전 Phase Core 결함: ◇ 칸 알약은 P3부터, 0.2.1이 칩 자리 알약을 키보드로 넣는 길을 열며 "넣을 수 있고 뺄 수 없는" 꼴)**: Enter = 선택 문장의 칩 차례 첫 칩(칸에 든 알약의 칩까지 — 전에는 문장에 바로 붙은 칩만 찾아 아무것도 안 열림) · 칩이 없고 ◇ 칸에 알약만 있으면 그 알약 선택 · 칩 말풍선·이름 고르기 안 Delete = 그 칩이 붙은 알약 빼기(칩은 숫자로 · ◇은 빈칸) · 이름 고르기를 Esc로 닫으면 초점이 프로그램 영역에(전에는 초점 없음 — 다음 Esc가 일시정지)
- **보상 화면 건너뛰기(RA-06 — 이전 Phase Core 결함)**: `finish_animation`(연출 중 첫 Enter·클릭)이 별마다 도는 튀어 오름(`UiMotion.pop_in`)을 멈추지 않아 건너뛴 뒤에도 별이 0.3 s 더 자랐다 → 끝 화면 CD-7과 같은 꼴로 모아 멈추고 크기 1
- **모듈 검증기 심볼릭 링크(RA-08 — 이전 Phase Core 결함)**: G0 인벤토리가 링크(파일·폴더)를 `SECURITY_FORBIDDEN_FILE_TYPE`(`details.what = symlink`) 오류로(전에는 CI C0b만 막고 런타임 관문은 링크 아래 파일을 경고로만 — 외부 모듈 대비) · `ModuleSourcePort.list_links` · 링크 아래 파일은 목록에서 빼고 로드 검사 안 함. 새 코드 없음(157)
- **긴 프로그램 넘김(RB-06 — 이전 Phase Core 결함, W4 s12 Compact가 처음 드러냄 — 한정)**: 칩을 고르면(누름·키) 그 칩이, 블록을 넣으면 그 블록이 넘김 칸 안에 다 보이게 바로 넘김(세로·가로 — s12 칩 10개 처음 노출 0~75 % → 고르면 모두 100 %) · 프로그램 영역 넘김 막대 두께 = 테마 값 24(엔진 기본 8). 머리줄 접기·넘김 단추 같은 배치 변경은 Phase 6 후보
- **포리·소리 버섯 갓(RB-08 — Phase 5 Core 0.2.0 결함 · 독자 IP 위험, Queen D-103 ⑤)**: `core.mesh.acc_mushroom_cap` "분홍 갓 + 흰 점" → 흰 점 없는 숲섬 고유 무늬(이끼 갓 + 라벤더 안개 줄 둘 + 보랏빛 흙 테 + 반딧불 꼭지 — 숲 팔레트). 자산 키·크기·자리 그대로. **월드 모자 `core.mesh.hat_mushroom`(W3 완료 보상)도 같은 계열**(Queen Q-F2-4 — 이끼 갓 · 흙 테 · 안개 줄 하나 · 반딧불 꼭지 · 크림 챙 그대로)
- **키보드로 빈 main에 못 돌아감(Queen Q-F2-5 — 이전 Phase Core 결함 · important, 키보드 막다른 곳)**: main 처음(🚩 시작 발판 자리)은 마우스로만 닿아, 함수를 먼저 만들고 그 몸통을 쌓으면(아이의 자연스러운 차례) 빈 main으로 커서를 돌릴 길이 없었다(W4 s02·s03·s04·s12 같은 함수 스테이지). 프로그램 영역 ↑↓의 맨 위 정지점 = 🚩 시작 발판(커서 = main 처음 · 흰 테두리 · Esc = 풀기) — 시험: 키만으로 s12를 "함수 먼저 → ↑ 시작 발판 → main" 차례로 ★3
- **이름 고르기 키보드(Queen Q-F2-3 — 이전 Phase Core 결함)**: 함수·변수 이름 격자 칸이 누름 초점만이라 키보드로 다른 이름을 고를 수 없었다 → 열리면 지금 이름 칸 · ←→↑↓ 칸 옮기기 · Enter·Space 고르기
- **Core 문장(RB-09 — Phase 5 Core 0.2.0 결함)**: 끝 화면 한 줄 "새 섬이 꽂히면 또 만나!" → "새 섬이 나타나면 또 만나!"(개발 쪽 비유 → 아이 말) · "그대로 둬" 실패 힌트 "어디서 손을 쓰면 안 됐을까?" → "그대로 둘 것에는 손을 쓰지 말아 봐."(무엇을 하면 되는지) · 함께 풀기 마지막 줄 "힌트는 여기까지야." → "힌트를 다 봤네!"(ko·en)

### Changed — 0.2.1이 만든 동작 변화 되돌림·정리
- **칩 삽입 대상의 수명(RA-03·RB-07 — Queen D-103 ③)**: 0.2.1은 칩을 한 번 누르기만 해도(Esc로 닫아도) 커서가 칩에 남아 **기존 월드 W1에서도** 다음 탭 자리가 바뀌었고(그 칩 문장 뒤), 말풍선이 열린 채 문장 타일을 누르면 그 문장 뒤에 들어갔다. 이제 칩 자리는 그 칩이 **골라진 동안만** 대상: 값 블록 없이 닫으면(Esc·Enter·프로그램 영역 다른 곳 누름) 커서 = 칩을 열기 전 자리 · 말풍선이 열린 채 값 블록 = 칩 자리(그대로) · 문장 블록 = 열기 전 자리. 팔레트로 옮겨 가는 것(팔레트 누름 · 말풍선 안 **Shift+Tab**)은 닫기가 아니다 — 팔레트를 떠나면(Tab·밖 누름) 닫기와 같다
- **말풍선 안 Shift+Tab = 팔레트로**(D-103 ③ "말풍선 → Shift+Tab 팔레트 → 값 블록 Enter"): 0.2.1(Q-F1-1)의 "Shift+Tab = 앞 칩"을 바꿈 — Tab = 다음 칩(끝 → 처음)은 그대로
- 시험: 끝 화면 두 별이 함께 튀는 창에서 끝내기(RA-05 — "마지막·첫 pop만 멈춤" 변이를 잡음) · 말풍선 Tab 방향을 칩 3개 문장으로(RB-05 C2c)

### Changed — 정본
- UI_UX_SPEC v0.4.16(§5.2 칩 대상 수명 · §5.5 · §5.6 알약 키보드 빼기·긴 프로그램 넘김 · §5.11 키 표 · 끝 화면·실패·함께 풀기 예문) · CODING_ENGINE v0.4.9(ED-CUR1) · MODULE_SYSTEM v0.7.14(§2.1·§3.4.2 링크) · GAME_DESIGN v0.4.8(§9.8 버섯 갓 행)

## [0.2.1] — 2026-12-12 (Core PATCH — Phase 5 단계 3 자동 대리 점검·4월드 원형 시험이 찾은 **기존 결함** 여섯 + 병합 CI가 찾은 하나(CD-7), BRIEF D-101·D-102)

새 기능이 아니라 정본에 이미 있는 동작을 맞춘다. 일곱(CD-6·CD-7 = Queen 추가) 모두 0.1.0~0.2.0에 있던 Core 결함이고 CD-1~CD-6은 **새 월드(W2~W4)가 그 기능을 처음 실제로 써서** 드러났다(CD-6은 4월드 원형 시험 UX-A08이 찾음 — P5-I CD-I-1) —
월드 데이터는 고치지 않았다(콘텐츠 결함 0). 모듈 `minimum_core_version` 0.2.0은 그대로 받아들인다(같은 MAJOR). 저장·모듈 `schema_version` 그대로.

> **바로잡음(0.2.2 때 — R-α RA-02·RA-03·RA-07 · R-β RB-01·RB-07, BRIEF D-103)** — 위 머리와 아래 항목의 글은 0.2.1 당시 그대로 두고 여기서 바로잡는다.
> - **분류(RA-07)**: "CD-1~CD-6은 새 월드가 처음 써서 드러났다"는 CD-5에 맞지 않는다 — CD-5는 창 모드 UX-A03(xx·큰 글자)이 찾았다. 분류는 이렇게 읽는다: **이전 Phase Core 결함(새 월드·새 조건이 처음 드러냄)** = CD-1 · CD-2 · CD-3 · CD-4 · CD-6 · CD-5의 보상 화면 제목 줄 / **Phase 5 Core 0.2.0 결함(동결 뒤 발견 — 이번 Phase 단계 1 P5-E1이 만든 끝 화면)** = CD-5의 끝 화면 부분 · CD-7("0.2.0 새 화면의 기존 결함"이라 부른 것도 이 분류).
> - **CD-2 범위(RB-01)**: "W4 s05·s06·s07·s09·s12"를 고쳤다고 적었으나 0.2.1에서 키보드만으로 끝까지 되는 것은 프리셋 변수가 있는 s05·s06·s09뿐이었다 — **s07·s12는 「변수 만들기」에 키보드 길이 없어 0.2.2에서 고침**.
> - **W1 동작 변화(RA-03·RB-07)**: CD-2는 기존 월드 W1의 편집 동작도 바꿨다(칩을 건드리고 Esc로 닫아도 다음 탭이 그 칩 문장 뒤 · 말풍선이 열린 채 문장 타일 = 넣기) — 0.2.1 글에는 없었다. 0.2.2에서 "칩 대상은 골라진 동안만"(Queen D-103 ③)으로 정리.
> - **"Core 변경 불필요"(RA-02)**: 이 PATCH가 없으면 W2·W4는 동결 Core 0.2.0에서 GUI로 끝까지 풀리지 않았다 — 월드 추가에 Core 변경(잠복 결함 고침 + UX-H09를 채우는 새 입력 길 CD-2)이 필요했다. 그래서 모듈 `minimum_core_version`을 W2 0.2.1 · W4 0.2.2로 올린다(D-103 ② — G-1′).

### Fixed
- **미리 만든 변수(CD-1 — 기존 결함 · 새 월드가 처음 씀: W4 s05·s06·s08·s09)**: 스테이지를 열 때 팔레트 `preset_variables`가 프로그램에 선언되지 않아 변수 띠에 「변수 만들기」뿐 · 변수 타일 꺼짐 → GUI로 ★3을 못 냈다. 빈 프로그램 = `ProgramModel.empty(preset_variables)`, 초안·시작 프로그램에 같은 id 선언이 없으면 프리셋 선언을 더함(아이 블록·같은 id 선언은 그대로 — 옛 초안 호환)
- **숫자 칩 자리에 식 넣기 — 탭·키보드 길(CD-2 — 기존 결함 · 새 월드가 처음 씀: W4 s05·s06·s07·s09·s12 — *바로잡음(0.2.2 때): 키보드로는 s07·s12 미해결 · W1 동작도 바뀜, 위 머리*)**: 칩 자리(`accepts_expression` 입력)에 변수·계산을 넣는 길이 끌기뿐이었다(UX-H09 "키보드만으로 블록 편집 전부" · 탭만으로 만들기 위반). 칩을 고르면(누름 · 키보드 Enter = 첫 칩, 말풍선 안 Tab = 같은 문장의 다음 칩) 삽입 커서가 그 입력 자리 — 그때 팔레트 값 블록 누름(Enter) = 그 자리에(끌기와 같은 편집 연산) · 말풍선 안내 한 줄 · 말풍선이 열린 채 팔레트 누름이 그대로 타일로 · 힌트 3단계 유령의 식도 같은 길
- **튜토리얼 코치 구멍과 팔레트 넘김(CD-3 — 기존 결함 · 새 월드가 처음 씀: W2 s01 t3)**: 넘김 밖 타일을 가리키는 코치 구멍이 팔레트 밖(제어 바 💡 위)에 뚫려 「건너뛰기」밖에 못 했다. 대상 타일을 보이게 넘김(막 만든 타일은 배치 뒤 다시) · 구멍 = 보이는 사각형(넘김 영역에 가려졌으면 그 넘김 칸 — ▲▼·휠이 어둠에 막히지 않음)
- **「변수 만들기」 단추 크기(CD-4 — 기존 결함 · 새 월드가 처음 씀: W4 변수 스테이지)**: 197×54 < 64(UX-A01) → 높이 64
- **끝 화면 넘침(CD-5 — 0.2.0 새 화면의 결함 · 창 모드 UX-A03 — *바로잡음(0.2.2 때): 끝 화면 부분 = Phase 5 Core 0.2.0 결함, 보상 화면 제목 줄 = 이전 Phase*)**: 긴 언어(xx)·큰 글자에서 숫자 두 칸이 한 줄로 늘어 카드가 1411 px로 화면 밖 → 흐름 줄(넘치면 다음 줄) + 넘치는 줄만 줄바꿈(언어·글자 크기가 바뀌면 다시). 같은 조건에서 찾은 보상 화면 제목 줄(레벨이 오를 때)도 흐름 줄
- **미션 패널 다시 보기 보상 줄(CD-6 — 기존 결함 · 새 월드가 처음 씀: 목표 칩이 여럿·긴 W2 s06 · W3 s03·s05·s07·s09·s10 · W4 s11, UX-A08)**: Compact·긴 언어·큰 글자에서 보상 줄이 카드 아래로 밀려 넘겨야만 보였다 → 넘기는 몸통 = 머리·할 일, 보상·배우는 것은 늘 보임(차례 그대로)
- **끝 화면 연출 끝내기(CD-7 — 0.2.0 새 화면의 결함 · 병합 뒤 main CI `8439da9`에서 시험 하나가 가끔 실패 — *바로잡음(0.2.2 때): Phase 5 Core 0.2.0 결함*)**: `finish_animation`이 화면 Tween만 멈추고 별마다 따로 도는 튀어 오름(`UiMotion.pop_in`)은 두어, 연출이 "끝났다"(`is_animating` 거짓) 뒤에도 마지막 별 크기가 한 박자 더 움직였다(부하가 크면 1 너머). 별 Tween도 함께 멈춤 — 결정적 시험 `test_finish_mid_pop_stays_settled`(고친 줄을 되돌리면 실패)

### Changed — 정본
- UI_UX_SPEC v0.4.15(§5.2 삽입 커서 · §5.5 칩 말풍선 · §5.6 · §5.11 키 · §5.12 코치 구멍 · §2.4 끝 화면 글 폭 · WF-07 미션 패널 넘김) · CODING_ENGINE v0.4.8(§3.3 입력 경로 한 줄) · DATA_MODEL v0.7.14(§7.6 프리셋 규칙 줄) — 반영표 `docs/phase-reports/PHASE5_NOTES_F1.md`

## [0.2.0] — 2026-12-12 (Core 0.2.0 — Phase 5 동결 판: 새 월드 셋은 이 Core 위에 **데이터만** 더한다, BRIEF D-094)

W2~W4 모듈의 `minimum_core_version` = 0.2.0. 저장·모듈 파일의 `schema_version`은 모두 그대로(선택 필드만 더함 — DATA_MODEL M-1).

### Added — Core 0.2.0 (Phase 5 단계 0~1.5, 2026-12-11 ~ 2026-12-12)
- **새 Core 자산 키 38**(GAME_DESIGN §9.8): 공장 소품 9 · 숲 소품 8 · 별항구 소품 9 · NPC 액세서리 6 · 월드 모자 3 · 효과 3 — 절차 생성기 `LowPolyFactory`·`LowPolyForest`·`LowPolySpace` · 꾸미기 부품 · 효과(반딧불·비눗방울·별가루) · 허브 배치기 충돌 표(trimesh·원기둥)
- **새 선택 데이터 필드**(DATA_MODEL v0.7.11~0.7.12): 허브 `state_props[].hidden_when`(숨기기) · 월드 `completion.finale`(이야기의 마지막 월드) · 스테이지 `solve_together {npc_id}`(함께 풀기) · `presentation.fog_radius` 그리기 · **`presentation.fog_reveal`**(안개 안에서도 그리는 엔티티 — 덫) · 메모리 필드 `RewardGrant.world_completed`
- **월드 완료 흐름 · 끝 화면**: 보상 화면 「이야기」 한 줄 → 허브 미션 대사 → 완료 컷신(trigger `world_complete` · 건너뛰기 · 대체 카드) → (마지막 월드) 끝 화면 `ending` → 월드맵 · 월드맵 🎬 고르기 칸(처음 이야기 · 끝 이야기) · GameManager GM-8·T6c
- **힌트 2·3단계 · 함께 풀기**: 2단계 팔레트 빛남 · 3단계 유령 블록 "따라 넣기" 띠(누름 = 탭 추가와 같은 Insert 1회) · 3번 실패(저장 시도 기록) → NPC가 「같이 풀기」를 권함(힌트를 차례로 — 정답 공개 없음) · 🤝 칩
- **안개**: 표현 기준 칸에서 맨해튼 거리 밖 타일 = 안개 색조 + 결 무늬, 엔티티·깃발 숨김(안개 보드에만 Core 셰이더 하나 — PERFORMANCE_PLAN 예외 D-098) · `fog_reveal` 엔티티는 보임
- **보드 표시**: 스위치 → 받는 엔티티 **연결 표시**(점선 + 화살촉 — UI_UX_SPEC §6.17) · 장치·컨베이어 켜짐/꺼짐 = **모양**(솟은 등 + 빛 고리 / 납작한 단추 — 색만으로 구분하지 않음)
- **실패 원인 문장**: 이번 실행에서 스위치가 접은 다리에 빠짐 = `core.fail.fell_water.bridge_folded`·`fell_void.bridge_folded` · "그대로 둬" 목표를 바꿔 버림 = `core.fail.goals_not_met.entity_state.keep`
- **문장**: 목표 칩 `label_key` 범주(`<module>.stage.<id>.goal.<name>` 30/64 — 상단 칩 툴팁·미션 패널) · Core 변수 이름 `core.var.fuel` · Core 등장인물 이름 `core.npc.tangly.name` · 끝 화면·함께 풀기·따라 넣기 문장 ko·en
- **모듈 검증기 · 스키마 내보내기**: 새 필드 검증(새 코드 없음 — 157 그대로) · 4모듈 해금 사슬 세트 검사(`REF_UNLOCK_TARGET_MISSING` 갈래) · `presentation` 모르는 키 경고 · JSON Schema 내보내기 `--export-schema` + 저장소 사본(MT-165)
- **G-1·G-1′·G-3 도구**: `check_core_untouched.sh`(모듈 추가·수정 PR = Core 변경 0 판정, 병합 목록 파일) · `plug_rehearsal.py`(예제 월드를 넣고 전·후 비교) · CI CU·PR 단계 · 판정 CU1·PR1 · 견본 `sample_w2` 분리 · 콘텐츠 도구 일반화(스케치 → 스테이지 · 경계 있는 풀이 탐색 · 월드 아이콘)

### Fixed — 단계 1.5 통합 수정(P5-I0)
- 퍼즐 화면이 보드 안개 칸을 보드 위 칸 표시에 잇지 않던 것(구름 박자 구슬이 안개 속에서 보임 — CR-P1)
- 꾸미기 색이 반투명 표면(우주 헬멧 유리)까지 칠하던 것 → 불투명 표면만(CR-WB1)
- 장치 켜짐이 색·밝기로만 다르던 것(W1 장치 포함 — P5에서 고친 기존 결함, CR-C4-7)
- "꺼 둔 채로" 목표의 실패 설명이 반대 뜻이던 것 · 덫 다리에 빠진 실패가 "다리를 펼 방법이 있을까?"라고 하던 것(CR-C4-8 · CR-C3-6)
- `presentation` 안 알 수 없는 키가 경고 없이 지나가던 것(DATA_MODEL R-5와 맞춤)
- 콘텐츠 규칙 CT-T05가 숫자 칩(`value_number`)을 새 블록으로 세던 것(GAME_DESIGN §5.1 원칙 1 — CR-C4-2)
- 공장 생성기의 판·막대 도우미 중복 제거(CR-WB2)

### Changed — 정본
- ARCHITECTURE v0.9.16 · DATA_MODEL v0.7.12 · MODULE_SYSTEM v0.7.13 · UI_UX_SPEC v0.4.14 · GAME_DESIGN v0.4.7 · TEST_PLAN v0.7.19 · PERFORMANCE_PLAN v0.5.5(BRIEF D-094~D-098 — 반영표 `docs/phase-reports/PHASE5_NOTES_S.md`·`PHASE5_NOTES_I0.md`)

## [0.1.0] — Phase 0~4 (Core 0.1.0 — 태그 없음)

### Added — Phase 4 (First Playable World — Adventure Island, 2026-12-08 ~ 2026-12-11 — 게이트 PASS, 2026-12-11 승인)
- 모험섬 모듈 `modules/adventure_island`(스테이지 12 · ko·en 문장 · 허브(소품 28 · NPC 3 · 허브 변화 6) · 오프닝 컷신 훅 · 아이콘) — 기준 해답 30개를 제품 엔진으로 다시 대조(30/30)
- 진행·평가 사슬: StarRater(OD-19) · RewardCalculator(규칙 1~10 · 끈기 보너스 XP +5) · UnlockEvaluator · ProgressionService · MissionService · StageOutcomeService(같은 시도 두 번 = 한 번, 확정·저장이 연출보다 먼저)
- 화면: 월드맵(3D 섬 · 카드 상태 5종) · 스테이지 선택 · 첫 실행(별명 선택) · 미션 패널 · 보상 화면 · 탐험 HUD · 대화 상자(E·클릭 말하기) · 컷신 오버레이 · 튜토리얼 코치 마크 · 새 블록 카드 · 설정 6탭 · 일시정지 전체 · 편집기 소리
- 모듈 검증기 FULL(G0·G7·G9·G10 · F1~F4 · 기준 해답 실행 검사)·명령줄 도구 · 모듈 스크립트 보안(허용 문법 검사 S-4 · 씬 텍스트 검사 · 로드 전 검사 · `.remap`·숨김·링크 파일 거부) · 스크립트 훅 3종(HookHost · 파사드 · 시간·오류 계측)
- 흐름: 첫 실행 → 오프닝 → 허브 → NPC → 미션 → 퍼즐 → 보상 → 허브 변화 · 이어하기 · 허브·월드맵 전환(월드 범위 로드·해제 · 입구 검사) · 개발용 월드 런처
- 시험·도구: SCN-04(W1 처음부터 끝까지 — headless + 실제 입력 창) · 자동 대리 점검 AUTO-P4-01·AUTO-UXH · W2 화면 순회·기준 그림 후보 · 판정기 V12(로그 PENDING = FAIL) · 창 시험 그리기 지킴이 · PT-01 첫 판정 · 전환 측정 — `docs/phase-reports/PHASE4_REPORT.md`

### Changed — Phase 4
- ARCHITECTURE v0.9.14 · DATA_MODEL v0.7.10 · MODULE_SYSTEM v0.7.9 · UI_UX_SPEC v0.4.12 · GAME_DESIGN v0.4.5 · TEST_PLAN v0.7.16 · PERFORMANCE_PLAN v0.5.4 정본 동기화(BRIEF D-071~D-091) · C6 타임아웃 5,000 s · W1 2,900 s

### Added — Phase 3 (Coding Engine, 2026-12-07 ~ 2026-12-08 — 게이트 PASS, 2026-12-08 승인)
- 블록 30종 데이터(`core/data/blocks/blocks.json`) · BlockDefinition · BlockRegistry(등록 규칙 14 · 놓을 자리 질의 · 팔레트 만들기) · 독자 블록 아이콘 30 · ko·en 블록 문구
- ProgramModel(편집 연산 14종 · 되돌리기 100칸 · 초안 자동 저장·복구 · 실행 중 읽기 전용) · ProgramValidator(검증 코드 34개)
- ProgramInterpreter(명시적 스택 VM — 재귀·await 0, 반복 3종·조건·함수·변수, 실행 한도 · 끝나지 않는 반복 감지 · 한 프레임 VM 시간 상한) · CommandDispatcher · 보드 시뮬레이션(메커닉 18종) · ExecutionController(실행·한 단계·멈춤·처음 자리로·다시 실행) · ExecutionDebugger
- BlockEditor 화면(끌기·탭·키보드만 편집 · 매개변수 팝오버 · 「모두 지우기」) · 퍼즐 화면(3D 보드 + 편집기 나란히, Regular/Compact) · 실패 패널·힌트 카드 · 실행 시각화(발자국 · 박자 구슬 · 한 단계 꼬리표 · 변수 띠) · 해 보기·기록하기(OD-15)
- 측정: 퍼즐 화면 방식 비교 PT-AB · VM 비용 · 창 프레임 회귀 기록(M4 참고값) · Windows 측정 zip 만드는 법 `docs/release/perf/WINDOWS_BENCH_HOWTO.md`
- 반박 검토 R-α·R-β, 측정 결함 M1, 수정 라운드(단계 6 · 게이트 전 P3-J2) — `docs/phase-reports/PHASE3_REPORT.md`

### Changed — Phase 3
- CODING_ENGINE v0.4.6 · ARCHITECTURE v0.9.10 · DATA_MODEL v0.7.6 · MODULE_SYSTEM v0.7.3 · UI_UX_SPEC v0.4.7 · PERFORMANCE_PLAN v0.5.3 · GAME_DESIGN v0.4.3 · TEST_PLAN v0.7.9 정본 동기화(BRIEF D-056~D-070) · C6 타임아웃 2400 s · P3 창 시험 2파일이 GdUnit이 최소화한 창을 되살림(D-069)

### Added — Phase 2 (3D Character Adventure, 2026-11-30 ~ 2026-12-06 — 게이트 PASS, 2026-12-07 승인)
- 보코 절차 로우폴리 캐릭터(599 삼각형)·NPC 리그, 리그 계약 `CharacterRig`(교체 가능), RigFactory
- 탐험: PlayerController(걷기·달리기·회전·점프·상호작용·경사 46°·구름 퐁 낙하 복귀·끼임 감시), 3인칭 카메라(지형 안 금지·좁은 곳 높이각 올림·몸 전체 화면 안·한 틱 회전 상한·투샷), 입력 컨텍스트, 시험 허브(울타리 = 못 넘는 경계)
- CC0 효과음 13개(Kenney 4팩, `assets/THIRD_PARTY.md`) · 효과음 표(음량·시작 위치)
- 성능: 디버그 오버레이·PerfSampler·품질 프리셋·장면 성능/자산 예산 검사(CI C4)·BENCH 장면·실행기·요약기·Windows 측정 빌드, M4 측정 기록 `docs/release/perf/P2_M4_2026-12-05.md`
- 자동 대리 점검 도구 `tools/development/auto_playcheck/`(창 모드 봇·검출기 19종·고장 시험·소리 분석 — 사용자 결정 D-052)
- 반박 검토 2건(결함 16건)·자동 점검 결함 6건 반영 — `docs/phase-reports/PHASE2_REPORT.md`

### Changed — Phase 2
- GAME_DESIGN v0.4.2 · TEST_PLAN v0.7.6 · ARCHITECTURE v0.9.4 · UI_UX_SPEC v0.4.2 등 정본 동기화(BRIEF D-050~D-053) · C6 타임아웃 2100 s

### Added — Phase 1 (Core Foundation, 2026-11-29 — 게이트 PASS, 2026-11-29 승인)
- Core 매니저: GameManager(전이표 T1~T18) · SceneManager · WorldManager·StageManager(골격) · ResourceManager · SaveManager(원자적 저장·복구·지문 충돌 방지·실행 잠금) · SettingsService · LocalizationManager(ko·en 실행 중 전환) · EventManager · BokoLog
- 셸·화면: App·Main·CompositionRoot, 메인 메뉴·설정(소리·언어)·일시정지·안내·부팅 오류, 디버그 시험 씬, 글꼴 Jua + Pretendard(OFL 1.1)
- 모듈·월드 정보 검증(manifest·world 수준), 엄격 JSON 검사
- CI 창 모드 단계 W1, 게이트 증거 저장, 판정기 자기 검증 37 시나리오, 깨끗한 커밋에서만 게이트 PASS(G1)
- 반박 검토 2건(결함 26건) 반영 — `docs/phase-reports/PHASE1_REPORT.md`
- Godot 4.7.2 프로젝트 뼈대(`project.godot` 고정값·InputMap·내보내기 프리셋), GdUnit4 6.2.3 동봉, 서드파티 대장 `assets/THIRD_PARTY.md`
- 공통 도메인 타입(Result·BokoError·SemVer·Ids·Dir·GridMath·CoreInfo·AssetKeyTable), application 포트, Phase 3·4 타입 스텁과 단계 간 시그니처 골격
- 로컬 CI(`tools/ci/run_ci.sh` C0~C10): 가져오기 전 검사, 스크립트 검사, 계층 검사 R-1~R-19, 엔진 밖 판정 V1~V11, "있어야 할 테스트" 게이트 R1~R5, 판정기 자기 검증 SELF-01~14

### Changed — Phase 1
- ADR-0001~0028 Accepted(2026-11-29 Phase 0 승인). ARCHITECTURE v0.8 · TEST_PLAN v0.6 · DATA_MODEL v0.7.1 정본 정정(BRIEF D-041~D-043)

### Added — Phase 0 (분석·상세 설계, 2026-11-28 ~ 2026-11-29)
- 요구사항 원문 정본 `docs/_shared/ORIGINAL_SPEC.md`, Queen 결정·용어집 `docs/_shared/BRIEF.md`
- PRD(REQ 498개, 원문 대비 변경 표 CHG-01~19), ARCHITECTURE, DATA_MODEL, CODING_ENGINE(블록 30종 카탈로그), MODULE_SYSTEM(검증 코드 157개, 예제 모듈), GAME_DESIGN(4개 월드 · 스테이지 44개 · W1 완전 명세), UI_UX_SPEC(와이어프레임 WF-01~14), TEST_PLAN(계획 ID 656개), PERFORMANCE_PLAN
- ADR-0001 ~ ADR-0028 (작성 시 Proposed — 2026-11-29 Phase 0 승인으로 Accepted)
- Godot 4.7.2 기술 스파이크 보고서와 재현 스크립트 `docs/architecture/spike/`
- 반증 검토 기록 `docs/_shared/review/`(R1 계약 · R2 원문 반영 · 독립 아키텍처 검토와 재검증) 및 재실행 가능한 검사 스크립트
- 사용자 결정 목록 `docs/_shared/OPEN_DECISIONS.md`(OD-01~33)
- Phase 0 결과 보고 `docs/phase-reports/PHASE0_REPORT.md`
