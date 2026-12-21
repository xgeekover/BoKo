# Phase 7 메모 — P7-F 고침 (단계 6 — BUG-0100 · 0101 · 0099 · 0098 · 미리 그리기 방어 · BUG-0090 시험 · 발자국 대비 · Core 0.3.4) (작업자 메모, 정본 아님)

> 지시: Queen → P7-F(2026-12-21 — 브리프 `PHASE7_STEP6_BRIEF.md` 3.1절, D-155). 기준 커밋 `ac7d1001`(worktree HEAD = 그 커밋 — 확인함).
> 읽은 것: 브리프 1 · 2 · 3.1절 · `PHASE7_STEP1_BRIEF.md` 2절 · `PHASE4_STEP2_BRIEF.md` 2 · 3절 · `PHASE6_STEP1_BRIEF.md` 2절 · BRIEF D-142 · D-149 · D-152 ~ D-155 ·
> `docs/quality/defects/BUG-0098 ~ 0101.md` · `PHASE7_NOTES_O2.md`(BUG-0089 · 0095) · R-β 탐침(main worktree `build/scratch/rb/test_rb_probe.gd` — 읽기만, 복사 안 함).
> 격리 홈 `BOKO_GODOT_HOME=build/scratch/f/ghome` · 시작 때 `--import` exit 0. 다른 작업자(P7-P · T2 · FP)가 동시에 돈다 — **시간 값은 같은 시각 A/B 밖에서는 "부하 중 · 참고"**.

## 1. 진행 표

| # | 할 일 | 상태 | 근거 |
|---|---|---|---|
| 1 | BUG-0100 움직임 줄이기 → 전환 덮개 · 셸 경로 회귀 시험 | 끝 | 2절 |
| 2 | BUG-0101 음성 목록 다시 묻기(BUG-0095 그대로) | 끝 | 3절 |
| 3 | `make_warmup()` 방어(계약 — 브리프 3.1-3) | 끝 | 4절 |
| 4 | BUG-0099 허브 위 배움 노트 열기 첫 틀 | 끝 — `수정됨` · 같은 시각 A/B 첫 틀 중앙값 −36 %(M4 참고) | 5절 |
| 5 | BUG-0098 설정 열기 첫 틀 | **부분** — 미리 읽기는 들어감 · 같은 시각 A/B에서 개선 안 보임 → `분석됨`으로 되돌림(Q-F-2) | 6절 |
| 6 | BUG-0090 시험 보강(R-β 4) | 끝 | 7절 |
| 7 | (선택) N-I1-01 | 하지 않음 — 창 프로파일에서 같은 원인이 보이지 않음 | 5절 |
| 8 | 발자국 번호 대비 — Queen이 전하는 사용자 결정 뒤 | 끝 — 사용자 결정 2026-12-21(안 A 그대로 · BRIEF 다음 결정 번호로 적힐 예정 — Queen 전달) · 코드 바뀜 없음 · UI_UX_SPEC v0.4.23 | 8절 |
| 9 | Core 0.3.4 PATCH(마지막) | 판 글자 · CHANGELOG · 판 시험 끝 — 확인 10절 | 10절 |

## 2. BUG-0100 — 움직임 줄이기가 전환 덮개에 닿지 않음

- **원인(확인)**: `SceneManager.request()`가 `set_transition(route.transition)`만 불러 덮개의 `_reduce_motion`이 늘 false. 덤으로 본 것: 덮개 `_draw`가 그때그때
  `get_transition()`을 물어, 덮는 **도중** 모양이 페이드로 바뀌면 남은 덮기 동안 아무것도 그리지 않았다(하늘색 판은 덮기를 시작할 때만 켬). 설정이 전환 중에
  바뀌는 길을 새로 여는 고침이라 함께 막았다.
- **고침**: `scene_manager.gd` — `request()`가 `set_transition(kind, reduce_motion)`(설정을 아직 읽지 않았으면 false — 카메라 · 보드와 같은 읽기) · 설정 버스
  `settings_changed(&"accessibility")` 구독(메서드 Callable) → 전환 중이면 덮개에 다시 알림(걷기부터 새 모양). `loading_overlay.gd` — 덮기 · 걷기 시작 때 모양을
  `_anim_style`로 정해 그것으로 그림 · 진단 `get_drawn_style()`(하늘색 판이면 fade). 걷기 규칙(모양으로 덮였으면 모양 · 페이드로 덮였으면 페이드 · 움직임 줄이기면
  페이드)은 그대로.
- **시험** `tests/integration/scene/test_p7_f_cover_reduce_motion.gd`(새 파일 · `.uid` 함께 — headless C6, 셸 경로 · 실제 W1 모듈 · 덮개 제품 길이):

| 함수 | 태그 | 고치기 전(`ac7d1001` 코드 + 이 시험) | 고친 뒤 |
|---|---|---|---|
| `test_reduce_motion_turns_every_scene_cover_into_a_fade` | `## @test-id BUG-0100` | **FAILED** — main->map · map->hub "drew [cloud_wipe]" · hub->puzzle "drew [tile_flip]" · 모두 "progress (1.0)" | PASSED |
| `test_reduce_motion_changed_while_covered_applies_from_the_uncover` | 없음(짝) | **FAILED** — ① 덮인 채 켬이 덮개에 안 닿음(걷기 2,850틀이 구름) · ② 켬으로 시작해도 구름 | PASSED |
| `test_a_cover_in_progress_keeps_drawing_its_style` | 없음(짝 — 덮개 단위) | **FAILED** — 덮는 도중 켬 → 구름 그리기 0번(덮개가 안 보임) | PASSED |

  - 판정은 **그린 모양**(틀마다 첫머리 — `get_drawn_style` · 모양 진행 · 불투명도)이다. 고치기 전 덮개에도 같은 판정이 돌도록 시험은 `get_drawn_style`이 없으면
    "하늘색 판이 보이면 fade, 아니면 get_transition"(고치기 전 그리기 규칙)으로 읽는다. 대조(움직임 줄이기 끔 = 구름 닦기)를 같은 시험 안에 둬 판별력을 확인.
  - 관련 suite(고친 뒤 · 부하 중): `tests/integration/scene` 전부(BUG-0097 틀 차례 · 장면 누수 · LK-T11 긴 순환 · ShaderKeeper) + `test_menu_p4`(덮개 모양) +
    `test_p7_o2_settings_status`(BUG-0089 미리 그리기) = **9 suite · 27 testcase 실패 0**.

## 3. BUG-0101 — 게임 중 음성을 깔아도 읽어 주기 줄이 숨은 채

- **어느 때에 다시 묻나(N-F-01 — 브리프 문구와 다르게 한 곳)**: 브리프 · 결함 파일은 "설정 화면을 열 때(또는 앱이 포커스를 다시 얻을 때) 한 번 `forget_voices()`".
  **설정을 열 때마다 비우기는 하지 않았다**: ① BUG-0095 회귀 시험(소유 밖)이 "설정 「보기 편하게」를 열고 닫고 다시 열기 = 운영체제 질의 `["ko"]` 1번"을 단언한다 —
  열 때마다 비우면 2번(BUG-0095를 되돌림) ② 설정 화면(presentation)은 어댑터를 바로 부를 수 없다(L1 R-2 — P7-O2 실험) · 포트 `SpeechPort`에는 비우기가 없다
  (포트 계약 = 소유 밖 — 넣으려면 변경 요청). → **"앱 창이 포커스를 다시 얻을 때"**(운영체제 음성을 깔려면 앱을 떠나야 한다)로 하고, 비우는 것은 **"음성 없음"으로
  기억한 언어만**(음성이 있던 목록은 그대로 — 돌아올 때마다 느린 질의 0, BUG-0095).
- **고침**: 어댑터 `watch_focus(window)` · `unwatch_focus()` · `forget_missing_voices()` · 조립(`composition_root.gd` — 소유 "필요할 때만")이 `watch_settings` 다음에
  `watch_focus(SceneTree root)`. 설정 화면은 앱 창 `focus_entered`를 `CONNECT_DEFERRED`로 받아 「보기 편하게」를 보고 있으면 줄을 다시 판정(어댑터가 먼저 잊은 뒤 —
  탭을 다시 열지 않아도 줄이 나타남). 여는 틀에 묻지 않음(BUG-0089) 그대로.
- **알려진 한계(적음 — 고치지 않음)**: 게임 중 음성을 **지운** 경우 그 언어 기억(음성 있음)은 남는다 — BUG-0095 때와 같음(언어를 바꾸거나 다시 시작하면 다시 묻는다).
  말하기가 지운 음성 id로 가면 운영체제가 무시한다(추정 — 확인 안 함).
- **시험** `tests/integration/ui/test_p7_f_voice_recheck.gd`(새 파일 · `.uid` — headless C6): `test_read_aloud_row_comes_back_after_a_voice_is_installed`(`## @test-id BUG-0101`)
  ①~⑥(결함 파일 회귀 칸) · 짝 `test_composition_root_wires_the_adapter_to_the_app_window`. 대역 = 운영체제 질의 `_voices`만 바꾼 하위 클래스(BUG-0095 시험과 같은 방식) ·
  앱 창 포커스는 headless에 운영체제 사건이 없어 root 창 `focus_entered`를 시험이 낸다(엔진이 창을 다시 앞으로 가져올 때 내는 신호). **고치기 전** = FAILED
  (② "row stayed hidden … BUG-0101" · 질의 `["ko"]` · ⑥ en 숨김 · 짝 `watch_focus` 없음) → **고친 뒤** PASSED.
- 관련 14 suite(새 시험 · BUG-0095 · 어댑터 단위 · 포트 계약 · 소리 P6 · 설정 P4 · 설정 화면 · 읽어 주기 · 접근성 · ED 1b · ED 표현 · I0 조립 · BUG-0089/0093 · BUG-0091)
  **75 testcase 실패 0** · L1 `LAYER_CHECK RESULT: PASS violations=0 files=858`.

## 4. `make_warmup()` 계약 방어 (R-β 5 — 브리프 3.1-3)

- **계약(구현 = 브리프 문구 그대로 — T2가 ARCHITECTURE · ADR-0024에 같은 꼴로 씀)**: 화면은 **새로 만든 · 부모 없는 노드**(또는 null)를 준다 → 소유가 SceneManager로
  (덮개 아래 붙였다가 해제). 위반이면 **경고(화면 스크립트 · 원인마다 한 번, `code = warmup_contract`) + 건너뜀 · 해제하지 않음**. 원인 = `has_parent` · `in_tree` ·
  `reused`(이미 넘겨받은 노드 id — 최근 32개) · `freed`(해제된 객체 — 화면이 첫 미리 그리기를 쥐고 다시 준 "같은 노드 재사용"은 실제로 이 꼴) · `not_a_node`.
  셰이더 키는 **붙인 뒤 엔진이 한 틀이라도 그렸을 때**(`Engine.get_frames_drawn()`이 늘었나) 뗄 때 "데워짐"으로 적는다 — 안 그려졌으면(최소화 창) 적지 않아
  다음 들어갈 때 다시 그린다.
- **정본과 다르게 · 더한 것(N-F-02 — T2 · Queen 확인 요청 Q-F-1)**: ⓐ **headless 예외** — headless는 그리기가 아예 없어 그린 틀 수가 늘 0이다(탐침 9절).
  "그려진 뒤에만"을 그대로 두면 headless에서는 매번 다시 붙여 BUG-0097 시험 ④("두 번째 들어가기 = 미리 그리기 없음" — 소유 밖)가 깨진다. 그래서 **그린 틀이
  하나도 없는 실행(= 0)은 붙였다 뗀 것을 그린 것으로 본다**(다시 해도 셰이더 컴파일이 없어 얻는 것이 없음). `DisplayServer.get_name()`으로 headless를 묻는 길은
  L1 `forbidden_outside`(`DisplayServer.`는 `core/infrastructure/platform/` 밖 금지)라 쓰지 않았다. 창 제품 실행은 메인 메뉴를 그린 뒤라 0일 수 없다.
  ⓑ **시험 보조** `SceneManager.frames_drawn_source: Callable`(비면 `Engine.get_frames_drawn`) — headless 시험이 최소화 창 · 그려진 틀을 흉내 낸다(`transition_time_scale`과
  같은 시험 손잡이). ⓒ 진단 기록 `get_warmup_log()` 칸: `drawn`(옛 뜻 = 붙였나)을 `attached`로 옮기고 `drawn` = 실제로 그려져 키를 적었나 · `skipped` = 위반 원인
  (읽는 곳 없음 — 확인함).
- **시험** `tests/integration/scene/test_p7_f_warmup_contract.gd`(새 · headless C6 · 태그 없음 — 계획 ID · 결함 ID 없음) + 시험 도우미 `warmup_probe.gd` · `warmup_probe.tscn`
  (콘텐츠 씬 — `make_warmup`이 정적 mode대로 줌, 셸 시험 씬 길 T13):

| 함수 | 고치기 전(SceneManager = `d1b0cade`) | 고친 뒤 |
|---|---|---|
| `test_warmup_keys_count_as_warmed_only_after_a_drawn_frame` — 최소화(그린 틀 그대로) → 다시 들어가면 재시도 · 그려짐 → 데워짐 → 셋째 = 안 붙임 | **FAILED** — "no frame was drawn … but the keys were marked warmed" · "not tried again" | PASSED |
| `test_a_warmup_with_a_parent_is_skipped_not_freed` — 화면 자기 자식 → 경고 1번 · 건너뜀 · 그 노드 제자리 · 전환 끝 · 입력 풀림 | **FAILED** — 화면 자식을 붙였다가 해제(`Trying to cast a freed object`) | PASSED |
| `test_a_reused_or_non_node_warmup_is_skipped` — 쥐어 둔 첫 노드를 다시 줌(해제됨) · 자원을 줌 | **FAILED** — `_start_warmups`에서 `Trying to cast a freed object`(스크립트 오류) | PASSED |
| `test_the_same_live_node_given_twice_is_refused` — 살아 있는 같은 노드 두 번(전환 길로는 생기지 않음 — 안 함수 `_take_warmup` 직접) | (함수 없음) | PASSED |

- 관련 suite(고친 뒤 · 부하 중): `tests/integration/scene` 전부(BUG-0097 ④ 포함) · BUG-0089 미리 그리기(`test_p7_o2_settings_status`) · `test_menu_p4` · `tests/unit/presentation/menus`
  = **35 testcase 실패 0** · L1 PASS violations=0 files=861.

## 5. BUG-0099 — 허브 위 배움 노트 열기 첫 틀

- **방법**: ① headless 탐침(scratch `build/scratch/f/probe/test_lg_probe.gd` — 커밋 안 함): 벤치와 같은 저장(`bench_p5.seed_save` — 네 월드 ★3) · 제품 조립(벤치 프로필) ·
  허브 위에서 설정 → 보코 상태 → 배움 노트 순서로 열며 `UIManager.push`를 쪼갬(`_instance` · `_hide_top` · `add_child` · 남은 틀) + 글꼴 캐시 글자 수.
  ② BENCH-05 P6 `ui` 대본 그대로를 **편집기 실행 파일 headless**로(`bench_runner.tscn -- --bench=BENCH-05 --p6=ui`) — 열린 첫 틀 = 그 틀의 CPU 일(그리기 없음).
  ③ 창 프로파일(**자물쇠** · 잠김 아님 · 입력 없음 ≥ 90 s 확인 · 실행마다 쉼 시간 대조 — 입력 0): 같은 흐름을 창(1280×720 · 편집기 실행 파일)으로 — 틀 간격 · 여는 호출 시간.
  GL 호환 렌더러라 뷰포트 렌더 시간 측정(CPU 0.5 ms 안팎 · GPU 0)은 쓸 수 없었다 — 첫 틀 간격 − 여는 호출 시간을 보통 틀과 견줌. **모두 부하 중 · 참고**(다른 작업자).
- **headless 쪼갬(M4 · 참고)**: 첫 push 74.6 ms = **`load()` 38.3**(씬 · 스크립트 읽기 · 컴파일) + 짓기 8.1(바깥) + 트리에 붙이기 2.3 + 남은 틀 1.9 · 새 글자 16개.
  두 번째 push 23.9 ms. 짓기 = 다섯 쪽 모두(노드 616: 블록 76 · 배운 것 211 · 일지 248 · 어른 45 · 튜토리얼 21 — 보이는 것은 하나).
  설정(6절)도 같은 꼴. → **여는 틀은 디스크 읽기 · 컴파일 + 안 보이는 쪽 짓기**.
- **창 프로파일(참고)**: 첫 틀 간격 ≈ 여는 호출 + 보통 틀 하나(25 ~ 30 ms) — 기준 96.3 · 102.0 · 176.1(호출 66.0 · 74.7 · 147.2) / 고친 뒤 38.9 · 38.9 · 45.5
  (호출 11.2 · 11.9 · 22.6). 첫 그리기에 따로 붙는 몫(셰이더 컴파일 · 글자 올리기)은 보이지 않았다. N-I1-01(입기 반짝)과 같은 원인은 보이지 않음 → 7번은 하지 않음.
- **고침**: ① SceneManager 머리 주석 ④ 메뉴 화면 미리 읽기(처음 연출 있는 전환의 덮개 아래 · core 범위 스레드 로딩 · 앱에서 한 번 · 노드 없음 · 틀 안 늘림 ·
  연출 없는 시험 셸은 예전 그대로 · 진단 `get_warmed_screens()`). ② 배움 노트 쪽은 처음 고를 때 짓기(`_ensure_page` — 여는 틀 616 → 91 노드).
  UIManager(소유 밖)는 건드리지 않았다 — 같은 `load()`가 캐시에서 바로 돌아온다(RM-1 같은 경로 = 같은 인스턴스).
- **headless 벤치(같은 대본 · 번갈아 · 참고 — 열린 첫 틀 ms)**: 기준 73.6 · 64.5 · 62.5 → 미리 읽기만 38.8 · 26.5 · 36.3 → 미리 읽기 + 쪽 나중에 21.8 · 23.2.
  쪽 나중에만(미리 읽기 없이) 49.8.
- **시험** `tests/integration/scene/test_p7_f_menu_first_open.gd`(새 · C6): BUG-0099 · BUG-0098 태그 함수 + 연출 없는 셸은 미리 읽기 없음.
  고치기 전(SceneManager · 배움 노트 = `dd53580f`) **3 함수 모두 FAILED(13 실패)** · 고친 뒤 PASSED. 관련 suite 108 testcase 실패 0 · L1 PASS.
- **같은 시각 A/B(M4 참고)**: 벤치 빌드 둘(`build_windows_bench.sh --step macos-local` — 전 `ac7d100`(Core 경로가 P7-M2 마지막 `0efcd3e`와 같음) · 후 `ef43feb` · 둘 다 dirty false ·
  실행 파일 · 실행기 같음 — PCK만 다름) · `tools/performance/p7m_ab.sh --only p6`(기본 3쌍 · 번갈아 · 실행 사이 10 s · 창 1280x720 · 모니터 1920x1080 하나 · low) ·
  2026-12-21 06:41:43 ~ 07:08:32Z · 자물쇠 잡음 · 잠김 아님 · 시작 쉼 43,107 s · 실행 내내 쉼 시간 5 s 표본이 한 번도 줄지 않음(입력 0) · 다른 Godot 0(앞서 다른 작업자 CI 둘이 끝나기를 기다림) ·
  유효 11/12(무효 1 = 후 `p6_status` r1 — MC-2 CPU 100 % · 304 s 기다림 · 이 결함 구간 아님).

  | 구간(열린 첫 틀 ms) | 전 `ac7d100` r1 · r2 · r3 | 후 `ef43feb` r1 · r2 · r3 | 중앙값 | 100 ms 넘음 |
  |---|---|---|---|---|
  | `modal_learning_guide_open` | 69.2 · 77.1 · 73.5 | 38.5 · 48.1 · 46.9 | 73.5 → 46.9(**−36 %**) | 0/3 → 0/3 |
  | `modal_settings_open` | 55.7 · 105.3 · 69.6 | 49.6 · 141.6 · 90.7 | 69.6 → 90.7(+30 % — 흩어짐 큼) | 1/3 → 1/3 |

  배움 노트: 쌍마다 후가 전 쪽 어느 값보다 낮다. 다만 이 A/B의 전 쪽은 100 ms를 넘지 않았다(P7-M2의 108.1 ~ 113.1은 다시 나오지 않음 — 같은 Core 코드) — 보인 것은 같은 시각
  같은 조건의 첫 틀 감소이고, "100 ms 넘음이 없어짐"은 이 A/B로 보이지 않는다. 저사양 값은 없다(D-154). → BUG-0099 `수정됨` 그대로(재검증 칸에 적음).

## 6. BUG-0098 — 설정 열기 첫 틀

- **headless 쪼갬(참고)**: 첫 열기 48 ~ 54 ms = `load()` 22.1 + 짓기 4.1(바깥) + **트리에 붙이기 22.8**(두 번째 5.6 — 새 글자 85개 · 일곱 탭 207 노드를 한 틀에) · 두 번째 열기 9 ms.
- **창 프로파일(참고)**: 기준 73.6 · 76.1 · 80.3(호출 47.1 · 50.1 · 54.0) → 고친 뒤 49.2 · 51.4 · 58.2(호출 25.1 · 25.3 · 28.4).
- **고침**: 5절 ① 미리 읽기(설정 씬이 `WARM_SCREENS`에 든다). headless 벤치(참고): 51.8 · 49.7 · 47.7 → 34.5 · 25.7 · 28.3(+ 배움 노트 고침과 함께 32.2 · 32.8).
- **남은 몫(건드리지 않음 — Q-F-2)**: 일곱 탭을 한 틀에 짓고 그 글자를 처음 그리는 몫(창 호출 25 ms 중 16 ~ 19). 배움 노트처럼 쪽을 처음 고를 때 지으면 줄지만,
  설정 화면은 공개 메서드(`press_choice` · `selected_choice` · `get_parent_button` · `set_licenses_shown` …)와 시험 22개 파일이 숨은 탭의 줄을 바로 찾는다 — 따로 할 일로 남긴다.
- **BUG-0089 설정 몫(P7-O2)**: 그대로 — 여는 틀에 음성 목록을 묻지 않음(`test_p7_o2_settings_status` · `test_p7_o2_voice_list_cache` PASSED).
- **같은 시각 A/B(M4 참고 — 5절과 같은 실행)**: 설정 열기 첫 틀 전 55.7 · 105.3 · 69.6 → 후 49.6 · 141.6 · 90.7 ms · 100 ms 넘음 1/3 → 1/3. 둘째 쌍(후 → 전 차례)은 두 쪽 모두
  높았다(그 앞 6분 동안 다른 프로세스가 CPU 100 % — 무효 실행의 MC-2 기다림). **기대(덮개 밖 100 ms 넘는 틀 0)를 맞추지 못하고 개선도 보이지 않는다** — 3쌍으로는 나빠짐 ·
  좋아짐을 가를 수 없다(바뀐 코드에 설정 여는 틀을 늘릴 길은 찾지 못함 — 미리 읽기는 모달 구간보다 몇 전환 앞에서 끝남). 창 탐침(편집기 실행 파일)의 여는 호출 감소(47 ~ 54 → 25 ~ 28 ms)는
  첫 틀에서 남은 몫(일곱 탭 짓기 · 첫 그리기)과 허브가 뒤에서 그리는 보통 틀(≈ 25 ms — 이 구간 fps 29 ~ 38)과 흩어짐에 묻힌다.
  → **BUG-0098 상태를 `분석됨`으로 되돌림**(결함 파일 · CHANGELOG `[0.3.4]` "부분" — 이 커밋). 다음 걸음 = Q-F-2(설정 탭을 처음 고를 때 짓기) — Queen 판단. `@test-id BUG-0098` 시험은
  미리 읽기 동작을 지키는 시험으로 남김(R5는 `수정됨` 이상만 봄).

## 7. BUG-0090 시험 보강 (R-β 4 — 브리프 3.1-6)

- **빈 곳**: ②의 움직임 줄이기 그림(`still`)은 `_process`를 한 번도 부르지 않았고(시험이 부르지 않음 · 엔진도 부르지 않음) — "다시 그림 0"이 저절로 참이었다.
  층 변환을 보지 않았고 고대비는 다루지 않았다.
- **보강**(`tests/integration/ui/test_p7_o1_puzzle_redraw.gd` ② — 같은 `@test-id BUG-0090` 함수, 제품 코드 바꾸지 않음):
  ②-a 제품의 멈춤 장치 = `is_processing()` 거짓 + 엔진 틀 한 주기 동안 층 변환 · 보이기가 틀마다 그대로 + 다시 그림 0.
  ②-b `_process`를 **강제로** 한 주기(돌기 · 뛰기 · 손): 움직임 줄이기 그림의 보코 층 크기 변환이 틀마다 항등(눌림은 그 값 그대로 그림 — 변환으로 흉내 내지 않음) ·
  주기 끝 = 처음 자세 · 시계 = `STILL_PHASE`. 같은 구동의 보통 그림은 항등이 아닌 틀이 있어야 한다(이 확인이 실패할 수 있음을 함께 봄).
  ②-c 고대비를 켜면(제품 설정 → UIManager 테마 — 그림을 퍼즐 화면 아래에 둠) 그림 아홉 모두 고대비 색 묶음을 읽고, 보이는 그리는 층(그림 노드 + 스크립트 있는 층)이 모두 다시 그려진다.
- **"층 변환이 항등"의 범위**: 강제 구동에서 움직임 줄이기 그림의 자리 · 돌림은 바뀐다(탐침 — 걷기 · 뛰기 · 되풀이의 보코 · 화살 자리, 돌기의 화살 돌림, 손 · 감지의 소품) —
  `_process`가 시계를 미는 함수라 그렇다. 제품은 엔진이 그 그림을 돌리지 않는 것(②-a)으로 멈춘다. 그래서 "강제로 돌려도 항등"은 **크기 변환**(눌림)과 주기 끝 복귀로 잡았다.
  자리까지 항등을 요구하려면 제품을 바꿔야 한다(`_process`가 움직임 줄이기에서 시계를 밀지 않게) — 브리프는 시험 보강만이라 하지 않았다(Q-F-3).
- **실패할 수 있는지(변이 — 되돌림)**: `new_block_art.gd`에서 ① 고대비(테마 바뀜)에 다시 그리지 않게 ② 움직임 줄이기에도 눌림을 눈금으로 그리게 바꾼 채 → **FAILED 240 failures**
  (고대비 다시 그림 · 크기 변환 항등 둘 다 잡힘). 되돌린 뒤 PASSED. `git checkout`으로 되돌림 확인.
- **결과**: 그 suite + `tests/unit/presentation/procedural` 10 suite 실패 0.

## 8. 발자국 번호 대비 (R-β 2 — 브리프 3.1-8)

- **결정**(사용자 2026-12-21 · Queen 전달 — BRIEF 다음 결정 번호로 적힐 예정): **안 A — 지금 모양 그대로**(숫자 · 종이색 테두리 55 % · 고대비 100 %). `overlay_marks.gd` 바꾸지 않음.
- **정본**: `docs/game-design/UI_UX_SPEC.md` v0.4.22 → **v0.4.23** — §1 UX-R11 행에 예외 한 줄 · §6.3 "발자국 길" 행에 대비 예외(보조 흔적 표시 → 보통 모드 4.5:1 밖 ·
  사진으로 잰 숫자–칸 ≈ 2.0 ~ 3.1:1 W1 ~ W4 · 4 px 테두리는 글자 밖 1 ~ 1.5 px 남짓이라 숫자가 칸 색 위 · 고대비 100 % ≈ 12.6:1 = 접근 경로 · 증거 사진 P7-FP, 커밋 안 함) ·
  고친 이력 행. 결정 번호는 BRIEF에 아직 없어(R1 REF-D) 문서에는 "사용자 결정 2026-12-21, Queen 전달"로 적었다 — Queen이 BRIEF에 적은 뒤 번호를 붙일지(Q-F-4).
- **시험**: D-142 회귀 시험 `tests/unit/presentation/puzzle/test_overlay_path_numbers.gd`가 이미 고대비 = 1.0을 본다(`test_path_number_alpha_is_translucent_and_opaque_in_high_contrast`
  58행) → 더하지 않음. UI_UX_SPEC 머리 판 글자를 적는 다른 정본(INDEX 등)은 이 작업 소유 밖 — 건드리지 않음.

## 9. 실행한 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/to 900 tools/ci/g --headless --path . --import`(시작 · 새 시험 `.uid`) | exit 0 |
| 짧은 탐침(`build/scratch/f/probe/draw_probe.gd` — headless에서 그리기가 도는가) | `DS=headless can_draw=false` · 10틀 뒤 `frames_drawn=0` · `frame_post_draw` 0번 → 4절(미리 그리기 "그려졌나" 판정) |
| `run_tests.sh --add …/test_p7_f_cover_reduce_motion.gd`(제품 두 파일을 `ac7d1001`로 되돌린 채) | 3 testcase · 13 failures · exit 100(2절 표) |
| 같은 것(고친 뒤) | 3 testcase · 실패 0 · exit 0 |
| `run_tests.sh --add res://tests/integration/scene --add …/test_menu_p4.gd --add …/test_p7_o2_settings_status.gd`(고친 뒤) | 9 suite · 27 testcase · 0 errors · 0 failures · exit 0 |
| `run_tests.sh --add …/test_p7_f_voice_recheck.gd`(제품 세 파일을 `ac7d1001`로 되돌린 채 / 고친 뒤) | FAILED(3절) / 2 testcase 실패 0 |
| 관련 14 suite(3절) · `tools/ci/check_layers.sh` | 75 testcase 실패 0 · L1 PASS violations=0 |
| 짧은 탐침(`build/scratch/f/probe/variant_probe.gd`) — `make_warmup`이 null · 해제된 노드를 줄 때 | null = typeof 0 · 해제된 노드 = typeof 24(OBJECT) · 둘 다 `== null` 참 · `is_instance_valid` 거짓 → typeof로 가름 |
| `run_tests.sh --add …/test_p7_f_warmup_contract.gd`(SceneManager를 `d1b0cade`로 되돌린 채 / 고친 뒤) | 4 testcase · 3 errors · 14 failures / 실패 0(4절) |
| `run_tests.sh --add res://tests/integration/scene --add …/test_p7_o2_settings_status.gd --add …/test_menu_p4.gd --add res://tests/unit/presentation/menus` | 35 testcase 실패 0 · L1 PASS |
| headless 탐침 `build/scratch/f/probe/test_lg_probe.gd`(벤치 저장 · 허브 위 열기 쪼갬 — `LGP_SPLIT=1/2/3`) | 5 · 6절 쪼갬 값 |
| `tools/ci/g --headless --path . res://tests/performance/bench/bench_runner.tscn -- --bench=BENCH-05 --p6=ui --quality=low --warmup=1 --window=5`(기준 · 미리 읽기 · 둘 다 — 번갈아 9번) | 5 · 6절 headless 벤치 값 |
| 창 탐침 `build/scratch/f/probe/test_lg_window.gd`(`run_tests.sh --windowed` · **자물쇠** · 기준 ↔ 고친 것 번갈아 4 + 4 · 2번은 단일 실행 잠금 잔재로 시작 실패 → 버리고 다시) | 5 · 6절 창 값 · 실행마다 입력 없음 |
| `run_tests.sh`(배움 노트 · 설정 · 보코 상태 · 장면 · 접근성 등 18 suite) · `check_layers.sh` | 108 testcase 실패 0 · L1 PASS violations=0 files=862 |
| `run_tests.sh --add …/test_p7_f_menu_first_open.gd`(고치기 전 / 고친 뒤) | 3 testcase · 13 failures / 실패 0 |
| headless 탐침 `build/scratch/f/probe/test_art_probe.gd`(움직임 줄이기 그림 여덟에 `_process` 144번) | 크기 변환 항등 · 자리 · 돌림은 바뀜(7절) |
| `run_tests.sh --add …/test_p7_o1_puzzle_redraw.gd`(`new_block_art.gd` 변이 / 되돌린 뒤) + `tests/unit/presentation/procedural` | 1 testcase · 240 failures / 실패 0 · procedural 실패 0 |
| R1 · R2 · 추출기(7 · 8절 문서 바뀜 뒤 — 각 커밋 전) | R1 ALL PASS · R2 exit 0(`out/` 되돌림) · `PLANNED_TESTS RESULT: PASS total=665 r4=pass` |
| `tools/ci/g --headless --path . --import`(판 올린 뒤) | exit 0 |
| `BOKO_CI_PHASE=7 run_tests.sh --timeout 5400 …`(판 suite 6 · 접근성 suite 11 · 새 시험 5 — 10절) | 22 suite · 103 testcase · 0 errors · 0 failures · exit 0 · 350 s |
| `tools/performance/p7m_ab.sh --before …/macos_ac7d100 --after …/macos_ef43feb --out build/scratch/f/ab_p6 --only p6`(자물쇠 · 쉼 시간 표본 — 작업 폴더 스크립트 `build/scratch/f/ab_run.sh`) | planned 12 · ran 12 · 유효 11 · 무효 1(MC-2) · 입력 0 · 5 · 6절 표 |
| `python3 -I tools/performance/p7m_ab_table.py build/scratch/f/ab_p6 --out …` | 배움 노트 73.5 → 46.9(−36.2 %) · 설정 69.6 → 90.7(+30.3 %) · 무효 1 |

## 10. Core 0.3.4 PATCH (브리프 3.1-9 — P7-I2 방식, 태그 없음)

0.3.3 판 올림(`fdd21bc5`)과 같은 꼴 · MODULE_SYSTEM 10.3절 "Phase 7"(판 글자 · project.godot · CHANGELOG 같은 커밋). 태그 `core-v0.3.4` = Queen(병합 순서 T2 → P → F).

| 파일 | 바뀜 |
|---|---|
| `core/domain/common/core_info.gd` | `CORE_VERSION` 0.3.3 → **0.3.4** |
| `project.godot` | `application/config/version` 0.3.3 → **0.3.4**(PS-T05 `test_project_settings.gd`가 같음을 봄) |
| `tests/fixtures/saves/v1/new_default.json` | 저장 견본 `core_version` 0.3.4 |
| `tests/unit/domain/common/test_core_info_asset_keys.gd` | 판 시험 `test_core_version_is_semver_0_3_3` → `test_core_version_is_semver_0_3_4`(0.2.0 ~ 0.3.4 받아들임 · 0.3.5 · 0.4.0은 아직 없음) — 함수 이름을 읽는 곳 없음(grep) |
| `CHANGELOG.md` | `[0.3.4]` 절 — `core-v0.3.3..HEAD` Core 경로 = 이 가지 6파일뿐(`core-v0.3.3..ac7d1001` Core 경로 바뀜 0): BUG-0100 · 0101 · 0099 · 0098 · 미리 그리기 방어 + 시험 · 문서 줄 |

- **PATCH 근거(MINOR 사유 없음)**: 저장 `boko.save` v1 · 설정 키 · 모듈 `schema_version` · 검증 코드 · 케이스 · 번역 키(`localization/` 바뀜 0) 그대로. 새 공개 함수는 진단 · 선택 계약
  (`get_warmed_screens()` · `get_drawn_style()` · 음성 어댑터 `watch_focus` · `unwatch_focus` · `forget_missing_voices` · 시험 손잡이 `frames_drawn_source`)뿐 — 모듈이 쓰는 계약 아님.
  네 모듈 · `sky_garden` `minimum_core_version` 0.3.0 그대로(`modules/**` 안 건드림).
- **병합 때(Queen)**: P7-P · P7-T2가 Core 경로를 바꿔 먼저 병합되면 그 줄을 `[0.3.4]`에 더한다(이 가지는 그 일을 볼 수 없음 — Q-F-5).
- **확인(headless — 판 올린 트리 · `--import` 다시 exit 0)**: 판을 읽는 suite 6개(`test_core_info_asset_keys` · `test_project_settings` · `test_save_data` · `test_save_migrator` ·
  `test_kill_mid_session`(IT-SL-08) · `test_save_load_flow`) + **접근성 suite 11개**(P7-I2 3절 묶음 그대로 — UX-H 순회 · 히트 영역 · 읽어 주기 넷 · 고대비 셋 · large/xx 둘) +
  이 단계 새 시험 5개(BUG-0100 · 0101 · 0099/0098 · 미리 그리기 방어 · BUG-0090) = **22 suite · 103 testcase · 0 errors · 0 failures**(exit 0 · 350 s — 끝 엔진 줄
  `7 resources still in use at exit`은 GdUnit 판정 밖, I2와 같음). `IT_SL_08 … KILL_HARNESS RESULT: PASS mode=mid checks=40 failed=0` · `UXH H13_NUM PASS combos×langs=24 problems=0` ·
  글자 대비 최솟값 보통 4.55 · 고대비 10.52(I2와 같은 자리 — 움직임 줄이기 · 고대비 · ko · en · xx 조합). **headless 전부 = 끝 CI**(14절 — I2와 같은 방식).

## 11. 변경 요청 (소유 밖)

| # | 파일 | 요청 | 왜 |
|---|---|---|---|
| CR-F-1 | `presentation/procedural/new_block_art.gd`(P7-O1 몫 — 이 단계 소유자 없음) | 움직임 줄이기에서 `_process`가 시계를 밀지 않게(첫 줄 `if _reduce_motion: return`) | 지금은 엔진이 그 그림을 돌리지 않는 것(`set_process(false)`)으로만 멈춘다 — 누가 `_process`를 부르면 자리 · 돌림이 움직인다(7절 탐침). 화면에는 안 보임 · 선택 |
| CR-F-2 | `INDEX.md`(Queen) | BUG-0099 · 0100 · 0101 행 → `수정됨` · BUG-0098 행 → `분석됨`(부분 — A/B에서 기대 못 맞춤) | 결함 파일 상태(각 고침 커밋 · 0098은 A/B 뒤 커밋) |
| CR-F-3 | `docs/module-system/MODULE_SYSTEM.md` 10.3절(브리프 5 — T2 몫) | Phase 7 줄에 0.3.4 | 판 올림 = 이 가지 |
| CR-F-4 | `docs/architecture/ARCHITECTURE.md` · ADR-0024(T2 몫 — 브리프 6) | SceneManager ④ **메뉴 화면 미리 읽기** 한 줄: 앱에서 처음 덮개 연출이 있는 전환의 미리 그리기 차례에 한 번 `WARM_SCREENS`(설정 · 배움 노트 · 보코 상태) 씬을 core 범위 스레드 로딩 · 노드 없음 · 기다리지 않음 · 진단 `get_warmed_screens()`. 배움 노트 쪽은 처음 고를 때 짓기 | 5절 — ADR-0024 "닫으면 해제"(노드)와 부딪히지 않음(리소스만 core 범위) |

## 12. Queen 확인 요청

| # | 내용 |
|---|---|
| Q-F-1 | 미리 그리기 "그려진 뒤에만 데워짐"의 **headless 예외**(그린 틀 0 = 그린 것으로 봄) · 시험 손잡이 `frames_drawn_source`(4절 N-F-02) — ADR-0024 정본 줄은 T2가 적을지 |
| Q-F-2 | **BUG-0098 다음 걸음**: 같은 시각 A/B에서 미리 읽기만으로는 설정 첫 틀이 나아지지 않음(6절) → 설정 화면 일곱 탭을 처음 고를 때 짓기(남은 몫) — 시험 22개 파일 · 공개 메서드가 숨은 탭 줄을 바로 찾아 큰 일 · 누구에게 · 언제(Phase 7 안 / 뒤). 더 많은 쌍(예 `--reps-p6 6`)으로 흩어짐을 줄여 볼지도 |
| Q-F-3 | CR-F-1을 받을지(BUG-0090 시험은 지금 제품의 멈춤 장치 = `is_processing()` 거짓을 보고, 강제 구동은 크기 변환 · 주기 끝 복귀만 본다 — 7절) |
| Q-F-4 | 발자국 결정 번호: main에 그 결정 행(`6c2ad0dc` — 다음 번호)이 생겼으나 이 가지 기준(`ac7d1001`)의 BRIEF에는 없어(R1 REF-D) UI_UX_SPEC 0.4.23 · CHANGELOG · 이 메모에 "사용자 결정 2026-12-21, Queen 전달"로 적음 — 병합 때 그 결정 번호로 바꿀지 |
| Q-F-5 | CHANGELOG `[0.3.4]`에 P7-P · T2 Core 줄(있으면) 더하기 · 태그 `core-v0.3.4` |
| Q-F-6 | 같은 시각 A/B 원자료(`build/scratch/f/ab_p6` — 실행 12 · 결과 JSON · conditions · rss · 표)는 커밋하지 않았다 — `docs/release/perf/data/`에 보관할지(`p7m_archive.py`) |
| N-F-01 | BUG-0101을 "설정을 열 때마다"가 아니라 "앱 창이 포커스를 다시 얻을 때 · 음성 없음 기억만"으로 고친 것(3절 — BUG-0095 회귀 시험을 지키려고) 받아들일지 · 알려진 한계(게임 중 음성을 지운 언어는 기억 남음) |

## 13. 새 결함

없음(다음 번호 BUG-0102는 쓰지 않음).

## 14. 끝 CI

- `BOKO_GODOT_HOME=build/scratch/f/ghome caffeinate -dimsu tools/ci/to 10800 tools/ci/run_ci.sh --phase 7` — 깨끗한 트리 `f5b01e21`(G1 `commit=f5b01e21862a dirty=False phase=7`) ·
  run **`20261221T071156Z-f5b01e2-j3gx`**(07:11:56Z → 08:03:44Z) · 마지막 줄 **`CI_VERDICT RESULT: FAIL failed_checks=3`** = 브리프가 기대한 셋뿐:
  PR1 `not_run` · R3 `not_executed=10 failed=0` · R5 BUG-0064(`gdunit_wnd` — 창 몫).
- R5 이 작업 태그: BUG-0090 · 0099 · 0100 · 0101 모두 `ok`(BUG-0098은 `분석됨`이라 R5가 요구하지 않음 — 시험은 C6에서 통과). R1 `required=664 missing=0` · R2 `dup=0 orphan=0 placement=0` ·
  R4 `planned_total=665` · S1 44/44 · L1 PASS `files=862` · CU1 PASS · M3 · M6 PASS(`checks=157`).
- GdUnit4 testcase **1,959 · 0 errors · 0 failures**(P7-M2 `2gv5` 1,947 + 이 작업 새 시험 12 = 3 · 2 · 4 · 3) → 기존 testcase 깨짐 0. 이 줄은 CI 뒤 문서만 고친 커밋으로 더했다.

## 15. Queen 병합 메모(2026-12-21 — D-159)

- Q-F-6: A/B 원자료를 `docs/release/perf/data/2026-12-21_M4-DEV_P7F/`에 보관(`p7m_archive.py` — 파일 123 · 줄임 0 · `ab.log`는 보관 대상 밖). Q-F-4: UI_UX_SPEC · CHANGELOG의 "사용자 결정 2026-12-21"을 D-156으로 바꿈. 나머지 결정은 BRIEF D-159.
