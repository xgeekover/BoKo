# Phase 6 메모 — P6-CS 단계 1b (보코 상태 · 보상 연출) (작업자 메모, 정본 아님)

> 지시: Queen → P6-CS(2026-12-13, 1b · 임계 경로). 읽은 것: `PHASE6_STEP1_BRIEF.md` 1·2·3.8·5절(5.1 CS 행 · 5.2 = I0 몫은 손대지 않음) ·
> `PHASE4_STEP2_BRIEF.md` 2·3절(P4 → P6) · 1a 메모 `PHASE6_NOTES_{PR,AR,ED,SN,AX,T,S}.md`(자기에게 온 CR-SN-1 · CR-T-2 · CR-ED-6 · CR-AX-4 ·
> AR "CS가 쓸 것" · PR API) · UI_UX_SPEC §2.1 · §2.3 · §6.11~§6.14 · WF-03 · WF-09 · WF-12 · WF-14 · ARCHITECTURE PS-5~PS-8 · TEST_PLAN IT-SL-13 행.
> 기준 커밋 `7c5b5aa`(처음 HEAD가 `d0596e4`라 `git merge --ff-only main`으로 맞춤 — 그 뒤 `merge-base --is-ancestor 7c5b5aa HEAD` 참). 계획 ID **IT-SL-13**.

## 1. 진행

| 차례 | 일 | 상태 | 비고 |
|---|---|---|---|
| 0 | 시작 확인 | 끝 | 기준 커밋 맞춤(위) · 트리 깨끗 |
| 1 | `presentation/characters/loadout_resolver.gd`(허브 · 퍼즐 · 보코 상태 공용) | 끝 | visuals_of · visuals · apply · describe(시험용 모습 요약) |
| 2 | WF-12 보코 상태 화면 `character_status`(탭 4 · 3D 미리보기 · 구매 확인) + UIManager 등록(이 하나만) | 끝 | N-CS-01~03 · 05 · 11~15 |
| 3 | 업적 알림 대기열(보상 화면 배지와 안 겹침) · 토스트 아이콘 · 모달 Backspace ≠ 뒤로(Q-PB-13) · 효과음 요청 길 | 끝 | N-CS-04 · 08 · 09 |
| 4 | 보상 화면: CR-T-2(카탈로그 조회) · 레벨 업 배너 + `core.sfx.level_up` · 코인 소리 · 🎬(CR-ED-6) | 끝 | N-CS-07 |
| 5 | 월드맵 👕 · 새 섬 소리 `core.sfx.unlock_world` · 돌아오면 코인 다시 읽음 · 위 막대 맞춤 | 끝 | N-CS-10 |
| 6 | 로캘 `localization/{ko,en}/character.json`(새) · `reward.json`(🎬 한 키) | 끝 | 키 범주 = text_limits.json 그대로(N-CS-03) |
| 7 | 시험(IT-SL-13 + 화면 기능 시험 5파일) | 끝 | 3절 |
| 8 | 회귀에서 잡힌 둘 고침(UX-H10 상점 낱말 · UX-H13 넘김 아래 끝) | 끝 | N-CS-03 · N-CS-16 |
| 9 | 끝 CI | 끝 | run `20261213T052034Z-7a77289-lvy7` — 3절 끝 줄 |

## 2. 결정(N-CS)

- **N-CS-01 등록 하나 · 구매 확인 = 화면 안 상자**: 지시대로 UIManager 등록은 `character_status`(SCREENS — push, args {tab}) 하나. 구매 확인은 공용 `confirm`
  모달을 쓰지 않고 화면 안 상자(어둡게 + ModalPanel — 꼴은 WF-14 확인 상자와 같음: 「그만두기」 = PrimaryButton·기본 초점 · 「사기」 = SecondaryButton)로
  했다. 이유: 공용 모달은 제목·본문·단추 키만 받아 꾸미기 아이콘·코인 줄을 못 그리고, 산 뒤 코인 숫자 줄어듦·입기·반짝이 같은 화면에서 이어진다. 상자 동안
  아래 화면은 초점 없음(`focus_behavior_recursive`) · Esc = 상자만 닫음 · **Backspace = 아무 일 없음**(UIManager 모달 규칙과 같음 — N-CS-09).
- **N-CS-02 "벗기" 타일**: 기본 꾸미기가 있는 칸(모자 = 탐험 모자 · 몸 색 = 산호)은 그 기본 타일이 곧 벗기(PS: 기본을 입으면 칸 null)라 "벗기" 타일을 따로
  두지 않는다. 옷·장식 칸만 "벗기"(칸이 비면 골라진 모양 + ✓).
- **N-CS-03 키 이름(정본 WF-12 제안과 다름)**: WF-12의 `core.ui.shop.buy_confirm` · `core.ui.shop.need_more`는 text_limits.json 규칙상 버튼 범주(6/14자)에
  걸려 문장이 들어가지 않는다(규칙 = D 소유). 그래서 구매 물음 = `core.dialog.shop_buy.body`(대화 상자 범주 · 단추 `…confirm`·`…cancel`), 한 줄 안내 =
  `core.ui.banner.shop_*`·`badge_*`·`character_*`·`collection_*`(한 줄 범주 · 문장 규칙), 탭 = `core.ui.tab.*`, 칸·상태 = `core.ui.wardrobe.*`, 토스트 =
  `core.ui.toast.achievement`·`cannot_save_now`(24/52). P4-R 보상 키와 같은 선례. 이모지 글꼴이 없어 🪙·🏅·👕는 아이콘 + 글.
  **자리 표시자 = `{coins}`(WF-12 예 `{price}` 아님) · en 단추 "Get it"(Buy 아님)**: UX-H10 금지 낱말 검사(`uxh_check.gd` payment — `\bprice\b`·`\bbuy\b`)가
  번역 문장 안의 `{price}` 자리 표시자와 "Buy"를 결제 낱말로 잡는다(`test_h10_real_core_catalog_has_no_forbidden_text` — 회귀 묶음에서 실패로 확인 후 고침). ko "살까?"·"사기"는 그대로.
- **N-CS-04 효과음 길(CR-SN-1)**: 화면이 AudioManager를 받으면(args audio — 보상 화면은 퍼즐 화면이 넘김) 그것으로, 아니면 UIManager의 새 신호
  `sfx_requested`(request_sfx)로 요청한다. 셸이 그 신호를 AudioManager에 잇는 한 줄은 `app.gd`(I0 몫 — CR-CS-3). 부르는 소리: 레벨 업 `core.sfx.level_up`
  (보상 — 별 다음 한 번, 짝 그림 = 레벨 배너) · 코인 `core.sfx.coin`(보상 카운트업 시작 · 산 뒤 코인 줄어듦) · 입기 `core.sfx.equip`(짝 = 미리보기 반짝
  `fx_equip_twinkle`) · 새 섬 `core.sfx.unlock_world`(월드맵 "새 섬이 열렸어!" 줄이 처음 보일 때 화면마다 한 번). **업적 소리는 내지 않는다**(AudioManager가
  같은 사건으로 냄). 움직임 줄이기여도 소리는 한 번씩(그림이 바로 보이는 꼴과 짝).
- **N-CS-05 레벨 표 읽기**: AppServices에 레벨 표(XpTable) 공개 질의가 없어 보코 상태 화면이 Core 데이터(`progression/xp_levels.json`)를 읽어 XpTable로 푼다(읽기만 —
  다음 레벨까지 XP · 레벨 보상 꾸미기 "레벨 n이 되면 받아"). 공개 질의 요청 = CR-CS-4(PR).
- **N-CS-06 IT-SL-13 = P6 변형**: 허브(`world_hub_controller.gd` — EX)·퍼즐(`puzzle_stage.gd` — AR)이 리그를 만들 때 아직 LoadoutResolver를 부르지 않는다
  (CR-CS-1·2). 시험은 제품 리그 모습이 기준(같은 장착을 입힌 RigFactory 리그)과 다르면 **시험이** 제품 공용 함수 `LoadoutResolver.apply`를 불러 입힌 뒤
  같은 단언을 한다 — 표준 출력 `IT-SL-13 product_rigs_preapplied applied_by_test=hub,puzzle,hub_after_reload,puzzle_after_reload`(지금 넷 다 시험이
  입힘 = 제품 한 줄이 아직 없음). 그 줄이 들어오면 시험 수정 없이 제품 리그를 그대로 잰다(출력이 빈 목록이 된다). 시험 머리말에도 "P6 변형" 표기.
- **N-CS-07 🎬 차례(CR-ED-6 문구와 다름)**: ED 메모의 "모달 닫기 → start_replay"가 아니라 **start_replay를 먼저**(모달이 열린 채 — 컨트롤러 SUCCEEDED에서
  허용) 부르고, 받아들이면 모달 닫기 + GameManager dismiss_result(T9 — RESULT → PUZZLE, 「다시 하기」와 같은 흐름 길 · 컨트롤러 reset은 안 함), 거절이면
  모달 그대로 두고 단추를 흐리게(disabled). 거절 때 모달이 이미 닫혀 있으면 아이가 갈 곳이 없어서다. 🎬 = 몸통 맨 아래 왼쪽 200×72 SecondaryButton(§6.12 ·
  U-UX-16), 단추 줄 actions·주 행동 밖(`get_shown()["replay"]`). 아래 퍼즐 화면(UIManager 스택의 `coding_editor` — 새 공개 질의 get_screen)에
  start_replay가 있을 때만 보인다(목적지 없음 = 숨김). 다시 보여 주기 끝 = ED의 "해냈어!" 배너만(보상 화면 다시 안 엶 — 시험 ①이 확인).
- **N-CS-08 업적 알림 대기열(UIManager · 같은 토스트 큐)**: events.achievement_unlocked → 🏅(그 업적 아이콘) + "새 배지! {이름}"(이름 = 업적 이름 키 —
  LocText key_args, 언어를 바꾸면 따라감). 같은 평가의 events.reward_granted(StageOutcomeService가 먼저 보냄)에 든 배지는 보상 화면 카드가 보이므로 토스트를
  건너뛴다(한 번만). 보상 모달이 떠 있는 동안 업적 토스트는 기다리고(이미 떠 있던 것도 거둬 맨 앞으로), 다른 토스트(저장 실패 등)는 그대로 뜬다. 닫히면 차례로.
- **N-CS-09 모달에서 Backspace ≠ 뒤로(Q-PB-13)**: UIManager가 단축키 단계(`_shortcut_input` — GUI 다음 · InputManager의 `_unhandled_input`보다 먼저)에서
  Backspace 프레임을 표시하고, 그 프레임의 ui_back이 **맨 위가 모달일 때만** 버린다(Esc는 그대로). 모달이 아닌 push 화면(설정 · 보코 상태 등)에서는 Backspace도
  뒤로(ADR-0026 그대로). 화면 안 상자(보코 상태 구매 확인 · 배지 말풍선)는 공개 질의 is_backspace_back으로 같은 규칙. 영향: 일시정지 메뉴 · 보상 · 확인 상자
  같은 모달은 이제 Backspace로 닫히지 않는다(편집기에서 블록을 지우던 손 — D-107 참고 줄).
- **N-CS-10 월드맵 위 막대 맞춤**: 👕를 더하자 Compact 1280 × 의사 로캘 xx(보통 · 크게)에서 ⚙이 화면 밖으로 나갔다(1086 + 277 > 1280 — 시험 ⑧이 잡음).
  막대 최소 폭이 화면 폭(양옆 48 뺀)을 넘을 때만 👕 → ⚙ → ← 순서로 글을 숨겨 아이콘만(툴팁 = 그 글), 그래도 넘치면 제목을 숨긴다(프로그램 영역 🔒 칩
  Compact 아이콘만 선례). ko·en 보통 글자는 모든 창에서 글 그대로(시험이 확인).
- **N-CS-11 얻은 날짜**: ProgressView에 업적 날짜 질의가 없어 저장 데이터의 achievements[id].unlocked_at을 읽기만 한다(CR-CS-5). 꼴 "YYYY.MM.DD"(두 언어 같음).
- **N-CS-12 3D 미리보기**: SubViewport `own_world_3d`(퍼즐과 같은 방식 — ADR-0020) · 카메라 · 해 · 환경(LowPolyPalette — 3D는 고대비 밖, AX "3D·안개 불변") ·
  돌림 축 아래 보코 리그(RigFactory + LoadoutResolver) · 천천히 돎(0.35 rad/s) · 드래그로 돌림 · 움직임 줄이기 = 안 돎 + 리그 set_reduce_motion.
  teardown · _exit_tree에서 SubViewport째 트리에서 떼어 해제(시험 ⑦ — 인스턴스 무효 확인).
- **N-CS-13 CR-AX-4**: 직접 그리는 색 — 보코 상태 XP 막대 · 바람방울 칸 · 아직 배지 회색 = BokoPalette(고대비를 따라감 — 시험). `reward/**`에는 직접 그리는 색이
  없고, `world_map/**` 2D도 없다. `world_map_3d.gd`의 하늘 · 바다 · 깃발은 3D라 그대로(N-AX: 고대비는 세 2D 호스트에만).
- **N-CS-14 보상 전용 꾸미기 안내**: 업적 보상(카탈로그 업적 reward.items) → "「이름」 배지로 받아"(숨은 업적이면 이름 대신 "숨은 배지를 찾으면 받아") · 레벨 보상 →
  "레벨 n이 되면 받아" · 그 밖(월드 보상 등) → "모험을 하다 보면 받아". 못 사는 것을 눌러도 흔들림(움직임 줄이기 = 깜빡)만 — 상점으로 끄는 팝업 없음.
- **N-CS-15 모음 탭**: 섬마다 보석(스테이지 보드 gem 엔티티 수 · 저장 gems_collected) — 칸 = "순번 · 모은/전체", 누르면 그 섬 스테이지 선택 push(WF-12 "스테이지
  선택 경유") · 바람방울 = 채운 원/테두리 원(모양으로도 갈림 — 색만이 아님).
- **N-CS-16 넘김 아래 끝 지킴(EdgePad)**: 오른쪽 넘김 영역의 첫 화면(scroll 0) 아래 끝이 누를 것(타일 · 배지 · 보석 칸)을 가로질러 64 px 미만만 보이게 자르면,
  아래 끝을 그 컨트롤 위 틈으로 올린다(넘김 아래 여백 `EdgePad`) — 그 컨트롤은 다 가려지고 넘기면(휠 · follow_focus) 보인다. UX-R05 "보이는 부분 ≥ 64"(CR-F4 ·
  UX-H13)를 우연이 아니라 규칙으로 지키려는 것(꾸미기 · 업적 탭은 지금 우연히 통과). 다시 재는 때 = 오른쪽 열 크기 · Content 크기 · Content 다시 놓기.

## 3. 돌린 것(결과)

모두 headless 실제 실행(`tools/ci/run_tests.sh --add …` · 내 시험만 또는 관련 묶음). 시험 수는 그때 Overall Summary.

| 무엇 | 결과 |
|---|---|
| import · `check_scripts.gd` | import 종료 0 · 끝 판 `CHECK files=692 errors=0`(처음 한 번 UIManager `_input` 이름 겹침 Parse Error → `_shortcut_input`으로) |
| `tools/ci/check_layers.sh` | `LAYER_CHECK RESULT: PASS violations=0 files=791` |
| `test_character_status_screen.gd`(새 · 11) | 11/11. ⑧ 넘침 시험이 처음에 잡은 것: 타일 상태 줄 180 > 타일 160(아이콘 옆 좁은 글로 고침) · 월드맵 Compact xx ⚙ 화면 밖(N-CS-10). ⑨ 넘김 아래 끝 — 아래 회귀 ② 참고 |
| `test_character_status_keys.gd`(새 · 2) | 2/2 — **변이**: UIManager 모달 Backspace 막기를 끈 판에서 둘 다 실패함을 확인하고 되돌림 |
| `test_achievement_toast_queue.gd`(새 · 3) | 3/3 |
| `test_reward_replay.gd`(새 · 2 — 실제 셸 · 실제 W1 실행 → 보상 → 🎬) | 2/2 |
| `test_reward_screen.gd`(손댐 · 16) | 16/16(CR-T-2 = 실제 카탈로그 id `core.cos_acc_flag` 카드 · 없는 id는 카드 없음 · 레벨 업 배너·소리 차례 · 움직임 줄이기 · 🎬 없음) |
| IT-SL-13 `tests/integration/save/test_equipped_cosmetic.gd` | 통과 · 출력 `IT-SL-13 product_rigs_preapplied applied_by_test=hub,puzzle,hub_after_reload,puzzle_after_reload`(N-CS-06 — P6 변형) |
| 회귀 ① `tests/integration/ui` · `tests/unit/presentation` · `tests/integration/app` · `tests/unit/tools` | **771개 중 실패 2**, 둘 다 `test_uxh_check.gd`이고 둘 다 내 것이 원인 → 고침: ⓐ H10 금지 낱말(N-CS-03 끝 문단) ⓑ H13 `character_status:collection` ko 큰 글자 Compact — 섬 2 보석 칸 넷이 넘김 영역 아래 끝에 잘려 37 px만 보임 → **넘김 아래 끝 지킴**(EdgePad — 첫 화면 아래 끝이 누를 것을 64 미만으로 자르면 그 위 틈으로 올림). 처음 고침은 Content 크기 바뀜에만 걸어 순회 차례(연 뒤 언어 바꿈 — 크기 같고 자리만 바뀜)에서 그대로 실패 → `sort_children`에도 검. 새 시험 ⑨가 그 차례를 그대로 재현 — **변이**(`sort_children` 연결을 뺀 판)에서 ⑨ 실패(37 px 넷)를 확인하고 되돌림 |
| 회귀 ② `test_uxh_check.gd`(12) · `test_core_catalogs.gd` · `test_puzzle_translation_keys.gd` · `test_screen_hit_areas.gd` · `test_character_status_keys.gd` · `test_scene_transition_leaks.gd`(새 화면 push/pop 20회) · IT-SL-13 | **33/33** · `UXH_REAL visits=790 judged_combos=8 not_judged_combos=0` |
| R1 `docs/_shared/review/r1/run_all.py` · R2 `r2/run_all.py` | 둘 다 종료 0(`R1 ALL PASS` · R2가 다시 쓴 `req_coverage.json`은 되돌림) |
| 계획 ID `tools/ci/extract_planned_tests.py` | `PLANNED_TESTS RESULT: PASS total=664 r4=pass` |
| **끝 CI**(한 번 · 커밋 `7a77289` · 깨끗한 트리 — G1 `dirty=False`) | `tools/ci/run_ci.sh --phase 6` → run **`20261213T052034Z-7a77289-lvy7`**, 마지막 줄 `CI_VERDICT RESULT: FAIL failed_checks=3` = **PR1**(`PR:not_run` — 예상) · **R1**(`required=663 missing=5` — ES-T15 · IT-SL-07 · IT-SL-08 · IT-SL-14 · SCN-06, 다른 작업자 몫 · **IT-SL-13은 missing·not_executed에 없음**) · **R3**(`not_executed=9 failed=0` — 창 모드 ID ES-T05 · IT-LO-06 · IT-LO-08 · IT-SL-04 · SCN-01~03 · UX-A03 · UX-A09, headless 예상). 그 밖 모두 pass: V3 `CHECK files=692 errors=0` · V6 xml 1780 = static 1780 · V11 summary 1780 = xml 1780 · orphans 0 · V12 0 · L1 `violations=0 files=791` · T1 · PI · CU1 · M1~M7 · S1(44/44) · R2 · R4 `planned_total=664` · R5 · G1. **testcase 1,780 · failures 0**(results.xml) — 내 새 testcase 22(보코 상태 11 · 키 2 · 알림 3 · 🎬 2 · IT-SL-13 1 · 보상 +3), 기존 시험 깨짐 없음 |

## 4. 흉내(mock) · 대역

- 시험 대역 = TestServices 기본(FakeClock · FakePlatform · InMemorySaveStorage · MemoryLogSink)뿐. IT-SL-13은 실제 FileSaveStorage(user://test/it_sl_13/).
- 화면 기능 시험 일부(`test_character_status_screen.gd`)는 진행 값을 저장 SaveData에 직접 채운다(test_menu_p4.gd Rig.put_stage와 같은 시험 준비).
  업적 대기열 시험(`test_achievement_toast_queue.gd`)은 사건을 EventManager에 직접 보낸다 — 실제 순서(reward_granted → achievement_unlocked)는
  `test_reward_replay.gd`가 실제 실행으로 본다.
- 제품 쪽 스텁 없음. 단 효과음 요청 신호 `sfx_requested`는 셸이 아직 AudioManager에 잇지 않아(CR-CS-3) **월드맵 · 보코 상태의 소리는 지금 실제로 나지 않는다**
  (요청 · 짝 그림은 있음). 보상 화면은 퍼즐 화면이 넘긴 AudioManager로 실제로 낸다.

## 5. 정본과 다른 것

- 키 이름(N-CS-03 — WF-12 `core.ui.shop.*` 대신 범주에 맞는 키).
- 🎬 차례(N-CS-07 — start_replay 먼저).
- 구매 확인 = 화면 안 상자(N-CS-01 — 공용 confirm 모달 아님).
- 월드맵 위 막대가 넘칠 때만 아이콘만(N-CS-10 — WF-03은 늘 아이콘 + 글).
- 레벨 표를 화면이 Core 데이터로 읽음 · 업적 날짜를 저장 데이터로 읽음(N-CS-05 · 11 — 공개 질의 요청 중).

## 6. 변경 요청(다른 소유)

- **CR-CS-1 (P6-EX — `presentation/explore/world_hub_controller.gd` 플레이어 리그 만드는 자리)**: `_rig_factory.create(StringName(_args.get("player_rig_key",
  PLAYER_RIG_KEY)), {})`의 `{}`를 `LoadoutResolver.visuals(_services.progression)`로(한 줄). PS-8 "progress_changed(cosmetic)를 들으면 다시 입힌다"는
  `LoadoutResolver.apply(리그, _services.progression)`. 들어오면 IT-SL-13 출력에서 hub가 빠진다(시험 수정 불필요). 늦으면 I0.
- **CR-CS-2 (P6-AR — `presentation/puzzle/puzzle_stage.gd` 보코 만드는 자리)**: `factory.create(BOKO_RIG_KEY, {})`를
  `factory.create(BOKO_RIG_KEY, LoadoutResolver.visuals(_services.progression))`로(한 줄 — 1b 5.1절 "CS 장착 한 줄을 퍼즐에 받기"). 늦으면 I0.
- **CR-CS-3 (I0 — `presentation/app/app.gd` 셸 잇기)**: `ui.audio_preview_requested`를 잇는 자리 옆에 `ui.sfx_requested.connect(audio.play_sfx)` 한 줄
  (CR-SN-1의 월드맵 새 섬 · 보코 상태 코인·입기 소리가 실제로 나게).
- **CR-CS-4 (P6-PR — ProgressionService 공개 질의)**: 레벨 진행 질의(지금 레벨 문턱 · 다음 레벨 문턱 · 레벨별 보상 꾸미기) — 화면이 xp_levels.json을 읽지 않게(N-CS-05).
- **CR-CS-5 (P6-PR — ProgressView)**: 업적 얻은 시각 질의(achievements[id].unlocked_at) — 화면이 저장 데이터를 직접 읽지 않게(N-CS-11).
- **CR-CS-6 (P6-EX — 탐험 HUD 👕)**: `_ui.push(&"character_status", {"tab": &"wardrobe"})`(월드맵 👕와 같은 목적지 · 같은 args).
- **CR-CS-7 (문서 담당/Queen — 정본 글)**: UI_UX_SPEC WF-12 키 이름(N-CS-03 — 예 문장의 `{price}`도 `{coins}`로: UX-H10이 잡음) · §2.3 "모달에서 Backspace는 뒤로가 아님"(N-CS-09) · WF-03 위 막대 넘칠 때 아이콘만
  (N-CS-10) · §6.12 🎬 차례(N-CS-07) · ARCHITECTURE §4.3 UIManager 공개 질의(get_screen · is_backspace_back · request_sfx · sfx_requested 신호).
- **공유 시험 파일 손댐(알림)**: `tests/integration/ui/test_screen_hit_areas.gd` NO_PRIMARY에 `character_status` 한 줄(WF-12 — 주 행동 없는 탭·타일 화면) ·
  `tests/integration/ui/screen_tour.gd` states_of에 탭 넷(args {tab}). 새 화면을 등록하면 UX-A 순회가 그 화면을 돌기 때문(브리프 5.1 "씬 없이 등록하면 순회가 깨짐").

## 7. Queen 결정 요청

- **Q-CS-1**: 구매 확인을 화면 안 상자로 둔 것(N-CS-01)을 그대로 둘지, 공용 확인 모달에 아이콘·코인 줄을 더해 쓸지.
- **Q-CS-2**: 🎬 차례(N-CS-07 — start_replay 먼저, 거절 = 모달 그대로)를 정본 §6.12에 올릴지.
- **Q-CS-3**: Backspace ≠ 뒤로를 **모든** 모달(일시정지 · 보상 · 확인 · 미션 패널 …)에 건 것(N-CS-09)이 Q-PB-13의 뜻과 맞는지.
- **Q-CS-4**: 월드맵 위 막대가 넘칠 때 아이콘만(N-CS-10)을 허용할지(아니면 Compact 위 막대를 두 줄로).
