# Phase 4 단계 3 — P4-H 허브 · 스크립트 훅 · 오프닝 컷신 · 대화 메모 (작업자 메모, 정본 아님)

- 작업자: P4-H · 기준 커밋 `7f8e4ad`(조상 확인 — `git merge-base --is-ancestor 7f8e4ad HEAD` = 참) · 브랜치 = 이 worktree 가지
- 지시문: `PHASE4_STEP3_BRIEF.md` 2·3.1절 · 공통 규칙 `PHASE4_STEP2_BRIEF.md` 2·3절 · 계획 ID 4: MT-095·096·098·099(`tests/integration/module/test_hook_host.gd`)

## 1. 진행 표

| # | 일 | 상태 | 비고 |
|---|---|---|---|
| 1 | 정본·이전 메모(S·W·C)·허브 배치 제안·기존 허브 컨트롤러 읽기 | 끝 | |
| 2 | 훅 스크립트 로더(텍스트 검사 → 로드 순서) · HookHost · 파사드 구현 3종 | 끝 | 커밋 `3f73548` |
| 3 | 허브 컨트롤러 P4 · 탐험 HUD · 대화 상자 · 컷신 오버레이 · 모험섬 허브 마커·props·BakerySmoke | 끝 | 커밋 `3f73548` |
| 4 | 오프닝 컷신 연결 한 커밋(스크립트 + world.json `intro_cutscene` + manifest `scripts`) | 끝 | 커밋 `f82ffc0` |
| 5 | 시험(계획 ID 4 + ID 없는 시험 6 suite) · emote 이름 일치 · 문구 범주 맞춤 | 끝 | 커밋 `3e8de86` |
| 6 | CI `--phase 4` · 창 화면 그림 · 보고 | 7절·9절 | 커밋 `e3992cc` |
| 7 | main 병합(P4-M CLI · P4-K 스캐너 본문) → 실제 스캐너·FULL로 모험섬 확인 · 오프닝 자막 키를 글자 그대로(LOC_UNUSED_KEY 경고 0) | 끝 | 병합 `4048b0e` |
| 8 | **P4-G CR-G2**(Queen이 넘김): HookHost 한 번만 붙이기 · release_all 두 번 안전 · 도착 앵커 · 화면 밖 NPC 처리 중지(OFF-2) · 허브마다 새 HookHost여도 끈 훅이 이어짐 | 끝 | 10절 |
| — | OD-11 섬 탐험 마우스 클릭 이동(여유 몫) | 못 함 → P6 | 게이트 항목 아님(D-073) |

## 2. 만든 것 · 바꾼 것

**훅 실행 길(presentation/hook_host)**
- `module_script_loader.gd`(스텁 → 구현): 순서 고정 — ① 신뢰 builtin(아니면 로드 안 함) ② 선언 있음·훅 종류 일치 ③ 경로 = `scripts/` 아래 `.gd`, 탈출·절대·스킴·역슬래시·빈 조각 없음, 합친 경로가 모듈 안 ④ 원본 텍스트 → `ScriptSourceScanner` 검사, 위반 하나라도 있으면 **로드하지 않음** ⑤ 그 뒤에만 로드 → 추상 아님·생성 가능·기반 스크립트 사슬에 규칙 파일 `hook_bases` 경로 ⑥ 인스턴스가 그 훅 종류. 실패 사유 = `last_failure`(code·reason). 검사 통과 스크립트는 경로별 캐시(월드 범위 — 허브 정리 때 비움). 스캐너는 생성자 셋째 인수로 바꿀 수 있다(시험).
- `hook_host.gd`(스텁 → 구현): 허브 훅(`on_hub_entered` · 다음 진입 때 진행이 바뀌었으면 `on_progress_changed` · 떠날 때 `on_hub_exiting`) · 컷신(`play` · 건너뛰기 `on_skipped` · 60 s 제한 · 대체 그림 카드 + 자막 키 차례) · 대화(`on_line` · `on_dialogue_finished`). 부를 때마다 엔진 오류 수 전후 비교(S-9 → HOOK_RUNTIME_ERROR) · 시계로 잰 시간(50 ms 경고 · 500 ms 넘으면 끔 — H-6). 생성 실패 = HOOK_LOAD_FAILED + 그 스크립트를 이번 실행 동안 다시 시도하지 않음. 보고 = BokoLog ERROR(`module`) + `ModuleService` 런타임 문제 기록(모듈은 격리하지 않음). 시간은 시계에서 트리 일시정지 동안을 뺀 값(일시정지 중 예약·60 s가 흐르지 않음).
- 파사드 구현 3종(`hub_facade_impl.gd`·`cutscene_facade_impl.gd`·`dialogue_facade_impl.gd`) + 상태 값 `hook_session.gd`: 사용량 상한(H-5 — 예약 대기 32·최소 0.05 s · 효과 동시 16 · 말풍선 대기열 8 · 훅 자신의 메서드가 아닌 Callable(람다·bind·남의 객체) 거부 → 그 호출만 무시 + HOOK_FACADE_REJECTED 경고) · 무효 뒤 모든 호출 false · 컷신 배우 `boko`·npc_id·Core 리그 키 `core.rig.*`(컷신 동안만 만들고 끝나면 지움 — Q-P4-18) · 움직임 줄이기면 한 번 터지는 효과를 그리지 않음(UX-R20 — P4-W N-W08) · 상태는 `CharacterRig.STATES`만 · 표정은 presets `emote`만(모르면 neutral + 경고).

**허브(presentation/explore)**
- `world_hub_controller.gd` P4: args `world`(또는 `world_id` → 레지스트리)가 있으면 world.json대로 — 허브 씬 인스턴스 → **배치기**(`HubProps.apply_world`) → 마커 읽기(`hub.player_spawn`·`RecoveryPoints`·`FallLimit`) → NPC = `npcs[].hub_anchor` 마커(이름으로 — 그룹 무관), 리그 = `RigFactory.create_npc`(겉모습 표 = world.json — 보드와 같음) → 모험 게시판(`hub.stage_board_anchor`)·바람길 정거장(고정 마커 이름 WindRoadGate) 상호작용 → 품질 → 허브 변화 `state_props`(UnlockSpec 충족 = 보임, 충돌 함께) → NPC 머리 위 표시(MissionService `npc_indicator` → `!`·`?`·`…` Label3D, 모양이 모두 다름) → HookHost 허브 훅 → 한 프레임 뒤 진입 흐름(① args `play_cutscene` = 다시 보기 ② 첫 진입이면(`mark_world_entered`가 참) `hub.intro_cutscene` 컷신 → 끝나면 길 안내 5 s + 조작 안내 카드 ③ args `outro_mission` = 그 미션 NPC의 `outro_keys` 대화). NPC 말 걸기 = 새 미션 `intro_keys` → `mark_intro_seen` → 미션 패널 차례(`mission_panel {offer, mode: offer, stage_id}`), 진행 중 = 바로 미션 패널, 그 밖 = 잡담(`idle_line_keys`). 게시판 → `stage_select {world_id}`, 정거장 → `GameManager.open_world_map`. 도착 마커 args `anchor` = 그 마커 앞 1.6 m에서 마커 쪽을 봄. 길 안내(바닥 점 길 — 새 미션 NPC → 진행 중 NPC → 게시판). world가 없으면(시험 허브) P2 동작 그대로.
- `explore_object_view.gd`: 선택 `with_body`(false = 자리 표시 상자·충돌 없이 상호작용 영역만 — 소품이 이미 그린 게시판·정거장) · `interact_radius`. 기본값 = 예전 그대로.

**화면(presentation/hud — UIManager 등록은 P4-U)**
- `explore_hud.gd`(WF-04 1절): 위 띠(≡ 64 · 섬 이름 칩 · 코인 칩 · 월드맵 160×64), 미션 추적 카드 440×88(진행 중 미션 제목 + n/m, 없으면 "! 표시 친구를 찾아봐", 누르면 길 안내 켜기/끄기), 상호작용 말풍선(대상 위 — 말하기/살펴보기), 조작 안내 카드 760×96(첫 방문). 허브와 그룹으로 서로 찾는다. 컷신 동안 숨김 → 끝나면 300 ms 페이드(움직임 줄이기면 바로). 건너뛰었으면 토스트(`core.ui.toast.story_replay`).
- `dialogue_box.gd`(WF-04 2절): 아래 띠 1440×248 · 얼굴 200×200(NPC 몸 색 + 표정 8종을 눈·입 모양으로 — 색만으로 구분하지 않음) · 이름 · 대사 30 px 최대 2줄 · 타자 효과 초당 40자(움직임 줄이기면 한 번에) · 건너뛰기 · 다음 176×72 · ●○ 진행. 클릭·Space·Enter = 다 보이기 → 다음, Esc = 건너뛰기. 줄마다 대화 훅. 끝나면 스스로 닫음.
- `cutscene_overlay.gd`(WF-01 3절): 자막 말풍선(아래 가운데, 최대 960, 얼굴 72 + body) · ⏭ 건너뛰기 160×64 오른쪽 위(첫 프레임부터, Esc 같음) · 클릭·Space·Enter = 글자 다 보이기(훅 컷신은 연타로 넘어가지 않음, 대체 카드만 다음 장) · 페이드 · Core 기본 그림 카드(하늘 + 구름).
- 문구 `localization/{ko,en}/explore.json`(새, 13키씩).

**모험섬 모듈(modules/adventure_island — 단계 3 소유)**
- `scenes/hub.tscn`: P4-W 제안(마커 33 + 자식 74) 그대로 + 오프닝용 마커 8(CamOpeningSky·CamOpeningTangly·TanglySpot·TanglyAway·CamOpeningGate·CamOpeningPlaza·LumiGreetSpot·CamOpeningMeet). Node3D·Marker3D만(스크립트·groups=·연결·외부 리소스 없음). 생성은 scratch의 개발용 Godot 스크립트로(커밋 안 함) — 시험이 제안 JSON과 자리를 대조한다.
- `world.json`: `hub.props` 28(제안 그대로) · `state_props` + BakerySmoke(m04 — CR-W3) · `hub.intro_cutscene: "opening"`.
- `manifest.json`: `scripts: [{opening, cutscene, scripts/opening_cutscene.gd}]`(P4-C N-C01 — Queen이 이 한 줄을 단계 3 H에 넘김).
- `scripts/opening_cutscene.gd`: CutsceneHook 상속, 6장면 약 34 s(5.5 s 간격 + 아침 전 페이드), `schedule` 사슬만(while·await·static·class_name·주석 annotation 없음), 모든 선언에 타입, 파사드·값 타입만 씀. 탱글이 = `core.rig.tangly`, 루미 = npc_id, 보코 = `boko`, 내레이션 = `narrator`.

## 3. 정본과 다르게 한 곳 · 내가 정한 것 (N-H)

| # | 무엇 | 왜 · 처리 |
|---|---|---|
| N-H01 | HookHost에 더한 공개 보조: 컷신 건너뛰기·재생 중 질의·대체 경로 질의·컷신 화면/대화 화면 연결·대화 끝 훅·시간 처리(tick)·훅 시간 질의·끈 스크립트 질의·호출 기록·자막 기록·대체 키 목록·로더 질의, 그리고 파사드 구현이 부르는 `facade_*` 묶음 | 정본 5.12.4 절의 여섯 시그니처는 그대로. 정본 동기화 때 "보조" 줄 요청 |
| N-H02 | 로더 생성자 `(rules = null, logger = null, scanner = 빈 Callable)` + 규칙·로거 넣기 · 마지막 실패 · 로드/검사 경로 목록 · 캐시 비우기 · 경로 풀기(정적) | `instantiate` 시그니처 그대로. 조립 루트는 인수 없이 만들어도 된다(HookHost 준비 때 services의 규칙·로거를 넣음) |
| N-H03 | 500 ms 넘는 호출로 끌 때 코드 = HOOK_TIMEOUT, 50 ms 경고는 코드 없는 WARN "hook call slow" | 모듈 문서 오류 표에 "느린 호출" 전용 코드가 없다(S-9 줄은 HOOK_RUNTIME_ERROR·HOOK_TIMEOUT). Queen 확인 요청 Q-H1 |
| N-H04 | 컷신 60 s 시간 초과 = 강제 종료 후 흐름 계속(대체 카드를 처음부터 다시 틀지 않음). 실행 오류·500 ms 초과(S-9)·로드 실패 = 대체 카드 + 자막 키 차례 | Q-P4-9 문구 "시간 초과"를 S-9의 한 호출 시간으로 읽음 — 60 s 동안 이미 이야기를 보여 준 뒤 다시 30 s 카드는 아이에게 길다(MT-096 기대 "흐름 계속"). Queen 확인 요청 Q-H2 |
| N-H05 | 예약 최소 간격 0.05 s = "0.05 s보다 짧은 예약은 거부" | 정본 문구 "최소 간격"의 해석 |
| N-H06 | 파사드가 받는 문장 키 = 그 모듈 이름 영역(`<module_id>.`)만(Core·다른 모듈 키 거부) | "키만 받는다"보다 좁힘 — 다른 출처 문장을 훅이 빌려 쓰지 않게 |
| N-H07 | 컷신 카메라 = 마커의 전역 변환(자리 + 마커 −Z 쪽을 봄). 말하는 이 `narrator`·빈 이름 = 내레이션(이름·얼굴 숨김), `boko` = `core.ui.hub.boko_name`, npc_id = 그 NPC `name_key` | 정본은 마커 이름만 적음 |
| N-H08 | 컷신이 끝나면 옮긴 배우를 원래 자리로 · 보코는 생성 지점 · 카메라 따라가기 · 첫 진입이면 길 안내 5 s(루미 — 새 미션) | 정본 "컷신이 끝나면 보코가 착륙 광장 … 루미가 바로 앞에서 !" — 루미는 자기 마커(13 m 앞)에 서고 길 안내가 그리로 이끈다 |
| N-H09 | 바람길 정거장 = 고정 마커 이름 WindRoadGate(없으면 없음) | HubSpec에 정거장 칸이 없다. 데이터 문서 8.2.2 고정 마커 표에 한 줄 요청 CR-H5 |
| N-H10 | NPC 머리 위 기호 = 화면 문서 WF-04(`!` 새 미션 · `?` 진행 중 · `…` 완료) | 게임 문서 4.1.4절 표는 (`!` · `…` · `✓`) — 화면 정본을 따랐다. Queen 정리 요청 Q-H3 |
| N-H11 | 진행 중 미션 NPC에 말 걸기 = 대사 없이 바로 미션 패널 · 잠김·완료·미션 없음 = 잡담 | 정본이 진행 중 대화를 정하지 않음 |
| N-H12 | 대화·컷신 화면은 UIManager에 등록돼 있으면 HUD가 모달로, 아니면 허브가 자기 CanvasLayer(50)에 직접 그린다. 미션 패널·스테이지 선택은 HUD(UIManager)가 있을 때만 | U 병합 전·F6·시험에서도 오프닝·대화가 돈다 |
| N-H13 | HUD ↔ 허브 = 그룹으로 서로 찾기(먼저 붙은 쪽이 나중 쪽을 찾음) | 화면 args 계약(`explore_hud {world_id}`)을 바꾸지 않으려고 |
| N-H14 | 문구 키: 긴 HUD 문장 5개를 `core.ui.status.hub_*`(text_limits "line" 범주)로. 화면별 버튼 키 `core.ui.dialogue.next/skip`·`core.ui.cutscene.skip`·`core.ui.hub.world_map` | text_limits.json에 `core.ui.hub.` 행이 없어 UX-A07이 button(ko 6자)으로 판정 → 기존 시험이 깨진다. 일반 키(`core.ui.skip`·`core.ui.next`·`core.ui.world_map`)는 U가 동시에 만들 수 있어 충돌을 피함. 조작 안내는 30자 안으로 줄임(달리기 Shift는 뺌 — 달리기는 선택). 정리 요청 CR-H4 |
| N-H15 | HUD에서 👕 보코 상태(P6 화면)·🔔 바람방울(DM-GD-03 보류)은 숨김, 코인 = 글자 칩("코인 n") | 이모지 글꼴 없음(글꼴 범위 시험) |
| N-H16 | 제안 JSON의 GrassPatchesSmall 자식 `g1`~`g5` → `Gs1`~`Gs5`(허브 씬도) | 마커 이름 규칙 `^[A-Z]…`. 제안 파일은 단계 3에 내 소유 |
| N-H17 | 첫 진입 판정은 허브가 한다(진입 흐름에서 `mark_world_entered` — 참일 때만 오프닝) | 이 함수는 두 번째부터 false — 흐름 쪽(G)이 먼저 부르면 오프닝이 안 나온다. 변경 요청 CR-H2 |
| N-H18 | 진입 흐름 = 한 프레임 뒤 | SceneManager가 같은 프레임에 탐험 HUD를 붙이면 모달을 UIManager로 연다 |
| N-H19 | 진행 스냅샷(다음 진입 때 `on_progress_changed`)·끈 훅 기록 = 실행 범위 상태(AppServices 메타 `boko_hook_run_state`) | G가 허브마다 HookHost를 새로 만든다(CR-G2) — 그래도 이어지게. 정본에 없는 저장 자리(메모리만) |
| N-H20 | 허브 훅 `show_bubble` = 대상 머리 위 Label3D(3 s, 대기열 8) | 실사용 P6(W1 허브 연출 훅 없음) |

## 4. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `godot --headless --path . --import` | 끝 0(가져오기 — 새 `.gd`의 `.uid` 생성) |
| `tools/ci/run_tests.sh … --add res://tests/integration/module/test_hook_host.gd` | 4 testcase · 0 failures(MT-095·096·098·099) |
| `… --add res://tests/integration/hooks` | 12 testcase · 0 failures(로더 7 · 오프닝 5) |
| `… --add res://tests/integration/explore/test_w1_hub.gd` · `test_explore_screens.gd` · `tests/unit/presentation/hook_host` · `explore_props` | 7 · 5 · 2 · 19(기존 15 + 새 4) — 0 failures |
| 회귀 `… --add tests/unit/presentation/explore --add tests/integration/explore --add tests/unit/presentation/explore_props --add tests/module` | 88 testcase · 0 failures(모듈 시험 CT-T·MT 표 포함 — 모험섬 world.json·manifest 바꾼 뒤) |
| `… --add res://tests/integration/ui/test_puzzle_translation_keys.gd`(UX-A07) | 2 · 0 failures(새 문구 범주) |
| `tools/ci/run_ci.sh --phase 4` | 7절 |

## 5. Mock · 대역 사용

| 시험 | 대역 | 실물 |
|---|---|---|
| MT-095·096·098·099 | FakeClock(훅이 앞으로 돌려 600 ms·60 ms 호출을 흉내) · 엔진 오류 수 = suite의 셈(훅이 늘려 런타임 오류를 흉내 — 진짜 스크립트 오류는 GdUnit이 시험 실패로 잡음) · 훅 = suite 안 내부 클래스(가짜 로더가 script_id로 돌려줌) · 레지스트리의 manifest scripts·허브 훅 칸을 메모리에서 바꿈 | HookHost·파사드 구현·허브 컨트롤러·모험섬 허브 씬·모듈 등록·카탈로그 |
| 로더 순서·거부 | 스캐너 결과 = 시험이 넣은 Callable(거부 경로를 정적 초기화 표지 견본으로 보려고) · 견본 훅 4개(`.gdignore` 폴더). 기본 스캐너 경로 시험은 main 병합(`4048b0e`) 뒤 **P4-K 실제 S-4 검사**로 돈다(그 전 실행 `e3992cc`까지는 스텁 — 빈 목록) | 로더·규칙 파일·기반 클래스·실제 오프닝 스크립트(기본 스캐너 경로 = 스텁) |
| 오프닝·허브·화면 | FakeClock(advance + tick) · InMemory 저장 · MemoryLogSink · 진행은 SaveData 칸을 직접 채움 · 대체 카드 시험은 manifest scripts를 비움 · 효과 시험은 가짜 로더 | 실제 오프닝 스크립트·허브·HUD·대화 상자·컷신 띠·MissionService·ProgressionService |

## 6. 변경 요청

- **CR-H1(P4-U — UIManager 화면 표)**: `explore_hud` = 화면(SCREENS), `dialogue`·`cutscene` = 모달(MODALS) 권장(허브가 HUD의 `open_overlay`로 연다 — SCREENS에 있으면 push, 아니면 open_modal). 경로·args는 단계 0 표 그대로. 화면 순회(ui_tour)에서 `cutscene`·`dialogue`를 args 없이 열면 빈 자막·대사로 그려진다(오류 없음).
- **CR-H2(P4-G — HUB 경로·조립 루트)**: ① HUB args에 `world`·`world_id`·`anchor` + 모듈 entry_scene을 `content_scene`(PackedScene — S5 확인 뒤) 또는 `HubContent` 자식으로 미리 ② `hook_host` = 허브마다 새로 만들어도 된다(CR-G2 반영 — 실행 범위 상태는 services 메타, 10절). 허브가 setup 안에서 자식으로 붙인다 ③ 탐험 HUD(`explore_hud {world_id}`)는 콘텐츠와 같은 프레임에 ④ **`mark_world_entered`는 부르지 말 것**(허브 진입 흐름이 부른다 — N-H17) ⑤ S2에서 콘텐츠 `teardown()`(HookHost 정리) ⑥ 다시 보기(월드맵 「이야기 다시 보기」) = HUB route args `{"play_cutscene": <script_id>}`(진행 불변) ⑦ 미션 끝 `outro_mission`은 이미 Route.args — 그대로 받는다.
- **CR-H3(P4-R — 미션 패널)**: 허브가 대화 끝에 `mission_panel {offer: MissionOffer, mode: &"offer", stage_id: offer.next_stage_id}`를 HUD(UIManager)로 연다. 「시작!」 = 패널 몫(수락·스테이지 진입).
- **CR-H4(P4-D/Queen — text_limits.json)**: `^core\.ui\.hub\.` 행(범주 line — HUD 카드·말풍선, WF-04)을 더하면 N-H14의 `core.ui.status.hub_*` 5키를 `core.ui.hub.*`로 되돌릴 수 있다(UI_UX_SPEC WF-04 키 이름과 맞춤). 그때까지 지금 이름.
- **CR-H5(Queen — 정본 문구)**: 데이터 문서 8.2.2 고정 마커에 WindRoadGate(정거장 — 없으면 없음) · 구조 문서 5.12.4 HookHost "보조" 줄(N-H01·N-H02) · 게임 문서 4.1.4절 NPC 표시 기호를 WF-04와 하나로(N-H10).
- **CR-H6(P4-K — 실제 스캐너)**: `modules/adventure_island/scripts/opening_cutscene.gd`가 S-4 부분집합 안인지 실제 스캐너로 확인 부탁(쓰는 꼴: `#` 주석 · `const NAME: Type = 리터럴` · `&"…"` 리터럴 · `상수 + "1"` 이어 붙이기 · 타입 있는 멤버 `_cs: CutsceneFacade`의 파사드 메서드 · `schedule(초, 자기 메서드)`). 시험 견본 `tests/integration/hooks/fixtures/hook_mod/scripts/side_effect.gd`는 일부러 `static`을 쓴다(`.gdignore` — 부팅·CLI 대상 아님).
- **CR-H7(P4-M — FULL)**: 모험섬에 이제 `scripts` 선언이 있다 — S-5·S-6 probe(`probe_hook_script`)·S-7 참조 대조 대상. 허브 씬 마커 116개(이름 규칙·유일)·props 28·state_props 6(G5·G7). FULL에서 오류가 나면 이 메모로 요청해 주세요(단계 3 동안 모듈 파일은 H 소유).

## 7. CI

- run `20261208T113950Z-3e8de86-d21y`(1회차): V10만 내 몫 실패 — CI가 도는 중에 캡처 도구 파일을 만들어 걷기 수(526)가 C2(525)와 어긋남(커밋 뒤 재실행으로 해소).
- run `20261208T115705Z-e3992cc-3c00`(커밋 `e3992cc`, 깨끗한 트리 — main 병합 전): `CI_VERDICT RESULT: FAIL failed_checks=10` = M1~M7·S1(그 가지엔 모듈 CLI 없음) · R1(missing 105 = 다른 작업자 몫, **내 4 ID 없음**) · R3(창 모드 9 미실행). testcase 1,221 · V6 xml = static · failed 0 · L1·T1·PI·V3·V10·R4·G1 pass. **MT-095·096·098·099 실행·통과.**
- main 병합(`4048b0e`) 뒤 `tools/ci/check_modules.sh --all --profile full`: `MODULE_VALIDATOR RESULT: PASS modules=1 … errors=0 warnings=0 stages_solved=12`(실제 S-4 스캐너 + 훅 probe — 오프닝 스크립트 통과). 병합 직후 첫 FULL은 경고 6(LOC_UNUSED_KEY — 자막 키를 `상수 + "n"`으로 이어 붙여 검사기가 못 봄) → 스크립트에 키를 글자 그대로 적어 0.
- 마지막 실행(CR-G2 반영 커밋): 11절.

## 10. P4-G CR-G2 반영(Queen이 단계 3 중 넘김)

| # | 요청 | 한 것 | 시험 |
|---|---|---|---|
| ① | HookHost는 허브에 한 번만 붙는다 | 허브 setup 안에서 args `hook_host`를 부모가 없을 때만 자식 `HookHost`로(트리에 붙기 전). 진입 때 다시 붙이지 않음 | `tests/integration/hooks/test_hook_host_lifecycle.gd` 1 |
| ② | `release_all` 두 번 안전 | 정리한 뒤 표시를 두고, 다음 허브 진입 전까지 다시 불리면 아무것도 하지 않음(허브 teardown · SceneManager S2 · 허브 `_exit_tree`가 모두 불러도 on_hub_exiting 1번) | 같은 파일 2 |
| ③ | 도착 앵커 | args `anchor` = 그 마커 앞 1.6 m에서 마커 쪽을 봄(NPC·게시판). **생성 지점 이름이면 그 자리 그대로**(last_location 기본 PlayerSpawn), 비면 생성 지점 | `test_w1_hub.gd` 도착 2 |
| ④ | 화면 밖 NPC 처리 중지(OFF-2 · LK-T07) | 허브가 매 프레임 카메라 절두체로 NPC 발 위치를 보고 밖 = `process_mode` DISABLED(`can_process` false), 안 = INHERIT. 충돌·상호작용 영역은 DISABLE_MODE_KEEP_ACTIVE(등 뒤 NPC를 지나가지 않게). 컷신 동안은 모두 돈다(배우 이동 트윈) | `test_w1_hub.gd` 화면 밖 NPC(생성 지점에서 솔 할머니 = 밖) |
| ⑤ | 모험섬 NPC = world.json `hub_anchor` | 이미(2절) | `test_w1_hub.gd` 1 |
| 더함 | 허브마다 새 HookHost | "이번 실행 동안 다시 시도하지 않음"(끈 훅)·진행 스냅샷(on_progress_changed)을 AppServices 메타(`boko_hook_run_state`)에 둔다 — 실행(services) 하나에 하나, 시험마다 새 services면 새로 | lifecycle 3 |

- N-H19 정정: 진행 스냅샷·끈 훅은 HookHost 인스턴스가 아니라 실행 범위(위) — CR-H2 ②("하나를 계속")는 철회, G 방식(허브마다 새로) 그대로 동작.
- 창 모드 `tests/ui/test_explore_scenarios.gd`(시험 허브 NPC 상호작용 — 처리 중지가 닿을 수 있는 곳)를 `run_tests.sh --windowed`로 돌렸으나 "창 실행 대기"(GdUnit 창이 그리지 못함 — 30 프레임 0) — 판정 못 함. 같은 장면의 headless 회귀(`tests/unit/presentation/explore` 전부)는 통과. 상호작용 대상은 보코 앞(화면 안)이라 처리 중지 대상이 아니다.

## 8. Queen 결정 요청

- **Q-H1**: 500 ms 넘는 훅 호출로 끌 때의 코드 = HOOK_TIMEOUT로 둘지(N-H03), 따로 코드를 둘지.
- **Q-H2**: 컷신 60 s 시간 초과 뒤 대체 카드를 다시 틀지 않는 해석(N-H04) 승인.
- **Q-H3**: NPC 머리 위 기호 — 화면 문서(`! ? …`) 기준 승인(N-H10).

## 9. 창 화면 그림 · 사람 확인 대기

- 도구: `tests/unit/presentation/explore_props/preview/w1_hub_capture.gd`(개발용 — suite 아님). 실행 `godot --path . --resolution 1280x720 -s res://tests/unit/presentation/explore_props/preview/w1_hub_capture.gd` → `build/evidence/P4/hub_h/*.png` 10장(gitignore): 오프닝 1~6 · 오프닝 뒤 허브(HUD·길 안내) · 루미 대화 상자 · 모든 미션을 끝낸 허브(생성 지점 · 위에서). 조립 = TestServices(실제 카탈로그·자산·모듈, 가짜 시계 — 컷신 장면 시작까지 시계를 흘리고 카메라 이동은 실제 시간으로 기다림). UIManager 없이 HUD·오버레이에 같은 테마 공장(ThemeFactory)을 직접 걸었다.
- 화면이 풀려 있어 실제 창으로 그렸다(2026-12-08, 작업자가 직접 봄). **작업자가 본 것**: 오프닝 1 하늘에서 섬 전경 · 2 탱글이(구름 리그)가 가까이 · 3 바람길 정거장 + 멀어지는 탱글이 · 4 착륙 광장의 보코 · 5·6 보코 옆으로 걸어온 루미, 말하는 이 얼굴·이름 · 끝난 뒤 HUD(≡·섬 이름·코인·월드맵·미션 추적 카드·조작 안내 카드) + 루미까지 노란 점 길 + 루미 머리 위 `!` · 대화 상자(얼굴·이름·대사·건너뛰기·다음·●○○) · 허브 변화(이어진 다리·바람 리본·동상) 보임.
- **그림을 보고 고친 것**(커밋 마지막): 건너뛰기 단추·조작 안내 카드가 화면 밖으로 잘림(자라는 방향을 안쪽으로) · 미션 추적 카드 아이콘과 글자 겹침(안쪽을 칸으로 나눔) · 오프닝 카메라 마커(탱글이가 너무 멀었음 · 깃대가 화면을 가림 · 루미가 보코 뒤에 숨음) · 컷신 동안 NPC 머리 위 표시 숨김 · UIManager 밖 오버레이에 테마.
- **사람 확인 대기**(통과로 세지 않음): 오프닝 연출 느낌(장면 길이·카메라·탱글이 모습 — 밤 장면은 조명 연출이 파사드에 없어 낮 그대로) · 허브 HUD 배치(가장자리 띠만 쓰는지) · 대화 상자 얼굴 그림(표정 8종 절차 그림) · NPC 표시 기호 크기·높이 · 길 안내 점 길의 읽힘 · UIManager 테마·배율에서의 실제 모습(P4-U 등록 뒤).

## 11. 마지막 CI (main 병합 + CR-G2 반영 커밋)

- run `20261208T121232Z-0c2556e-5eyz`(커밋 `0c2556e`, 깨끗한 트리): `CI_VERDICT RESULT: FAIL failed_checks=2` = **R1**(required 645 · missing 20 = 다른 작업자 몫 — 내 4 ID 없음) · **R3**(창 모드 9 미실행). 그 밖 모두 pass — **M1~M7·S1 pass**(모듈 CLI가 있는 main 위에서 모험섬 FULL·풀이 가능성 통과 — 내 허브 씬·props·scripts 포함), V1~V11·PI·L1·T1·R2·R4·R5·G1 pass. testcase **1,302** · failed **0** · **MT-095·096·098·099 실행·통과**.
- 이 메모 갱신 커밋은 문서만(코드 불변 — 위 run이 마지막 코드 상태).

