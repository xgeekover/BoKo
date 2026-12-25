# World 2 — 로보 공장섬 Robo Factory (`robo_factory`) · 완전 명세 v0.3.3

| 항목 | 내용 |
|---|---|
| 목적 | Phase 5 "월드 모듈 확장"(원문 §13 P5)의 W2 스테이지 10개를 DATA_MODEL §7 형식으로 **완전 명세**하고, 기준 해답을 제품 엔진과 Phase 0 시뮬레이터로 대조한 결과·개념 필수성 탐색 결과를 남긴다 |
| 상위 문서 | `docs/game-design/GAME_DESIGN.md` (§2 세계관, §3.6 NPC, §5 학습 곡선, §7 진행·보상, §9.8 Core 0.2.0 자산 키) |
| 관련 문서 | `DATA_MODEL.md` §6~§8(v0.7.11 — `hidden_when` · `completion.cutscene`), `CODING_ENGINE.md` §5.6·§5.10·§8, `MODULE_SYSTEM.md` §3·§9.5, BRIEF D-093~D-097 |
| 관련 REQ | REQ-WORLD-001~003·007·008(a~d)·009(a~c)·016·901~903, REQ-PLAY-014·015, REQ-BLOCK-010~014·024~026·041, REQ-SAFE-802 |
| 정본 데이터 | **모듈 `modules/robo_factory/`**(manifest · world.json · 스테이지 10 · 로캘 ko·en · 허브 씬 · 그림 4 · 컷신 훅 1). 스테이지 원본 = `sim/w2_stages.py` → `sim/w2_build.py --write`로 모듈 스테이지 파일을 만든다(이 문서 4·5절도 같은 원본에서 `sim/w2_doc.py`가 만든다 — 손으로 고치지 않는다) |
| 상태 | Proposed · 2026-11-28 B3(v0.1·v0.2 개요 + 스케치) · **v0.3 Phase 5 완전 명세(P5-C2, 2026-12-12)** · v0.3.1 목표 칩 `label_key`(P5-CQ) · **v0.3.2 단계 6(P5-C5 — 넓힌 탐색 확인 범위 5.5절 · RB-09 문구 · `minimum_core_version` 0.2.1)** · v0.3.3 바람방울 8(P6-C, 2026-12-13) · v0.3.4 단계 2(P6-C — `theme.music` · Core 0.3.0 · Bell05 자리) — 6절 변경 이력 |

> **검증 표기**: 4·5절의 "기준선"은 Phase 0 Python 시뮬레이터(`sim/boko_sim.py` — CODING_ENGINE §8 규칙), "제품 엔진"은 `HeadlessRunner`(`tools/development/content/run_reference_solutions.gd` — ProgramValidator·ExecutionController·BoardSimulation·StageEvaluator, 대역 없음)다. **par 최적성·개념 필수성은 "경계 있는 탐색으로 시험한 범위"만 주장한다**(5.3절에 범위) — 모든 우회 풀이가 없다는 증명이 아니다(PHASE5_PLAN 위험 D-2, R2-023).

---

## 1. 월드 개요

| 항목 | 내용 |
|---|---|
| 주제 (원문 §6) | **반복문** — 반복 · 반복 횟수 · 중첩 반복 · 명령 최적화 |
| 학습 목표 | 똑같은 일을 `N번 반복`으로 줄인다 · 반복 횟수를 정확히 센다(넘치면 떨어진다) · 반복 안에 반복을 넣는다 · 목표를 이루면 멈추는 `계속 반복` · 정해진 블록 수 안에 해낸다 |
| 이야기 | 바람개비 발전기로 돌던 공장섬. 탱글이의 재채기에 공장의 **박자**가 엉켜 기계가 모두 멈췄다. 공장장 오토와 꼬마 로봇 도·레·미를 도와 생산 라인의 리듬을 되찾으면 숲섬으로 가는 바람길이 열린다 |
| 분위기 | 따뜻한 늦은 오후 햇살, 놋쇠·청록 기계, 둥근 리벳 금속판, 돌아가는 바람개비, 굴뚝 대신 비눗방울 같은 바람 구름. 시끄럽거나 위험한 공장이 아니라 **장난감 공방** 같은 느낌 |
| 지형 | 리벳 금속판 발판(`tile_style: metal`), 기둥 사이 빈칸(공장 비계 사이 하늘), 기계 상자 벽(s04), 컨베이어 벨트(s10), 스위치로 펴지는 금속 다리(s05). 높이는 모두 0(평평한 공장 바닥 — 점프는 '앞으로(1)'과 같다) |
| 메커닉(BRIEF §5) | tile: `ground` `void` `wall` `goal` / entity: `device` `switch` `bridge` `conveyor` `coin`. v0.2 목록의 `door`·`gem`은 쓰지 않는다(보석 없음 — 3절 독자 IP) |
| NPC | **오토**(공장장·안내, 박자 맞춰 말함 — m01·m03·m05), **도·레·미**(같은 말을 돌림노래처럼 되풀이하는 꼬마 로봇 3대 — NPC 항목 셋, 미션은 대표 도가 줌: m02·m04, Q-P5-8) — GAME_DESIGN §3.6·§9.8 |
| 음악 분위기 | 실로폰·우드블록·째깍 소리의 장난스러운 기계 타악기, 100 BPM(추정), **4마디 반복 리프**(반복 주제와 같은 구조). `theme.music` = `core.music.factory`(v0.3.4 — P6-C 단계 2 · GAME_DESIGN §9.9. 그 전에는 null — Q-P4-11) |
| 블록 범위 | L1(`wait` 제외) + L2 `repeat_times`(s01~) · `repeat_forever`(s08~). `repeat_until`은 조건 블록(L3)이 필요해 **W3에서 도입**(CODING_ENGINE BD-10, ADR-0019). **`wait`는 W2 팔레트에서 뺀다** — 구름 발판(박자 맞추기)이 없어 쓸 곳이 없다(GAME_DESIGN §5.1 원칙 3 "일부러 빼면 월드 파일에 표시") |
| 스테이지 | 10개 — 일반 9(s01~s09) + 도전 1(s10). **다음 섬(W3) 해금 = s09 완료**(GAME_DESIGN §7.1), 월드 완료(보상·업적·톱니 헬멧·완료 컷신) = s10까지 |
| Core 버전 | manifest `minimum_core_version` **0.3.0**(v0.3.4 — P6-C 단계 2: 바람방울 `hub.collectibles`·`theme.music`을 읽는 Core. 0.2.x Core는 바람방울을 경고 후 무시한다 — MODULE_SYSTEM 3.4.11절 끝 표) · `module_version` **1.1.1**(그림 다듬기 — Core 0.5.0. 1.1.0은 이전 1.0.1 — 새 콘텐츠라 MINOR) · 이전 값 0.2.1(v0.3.2 — RA-02 · D-103 ②: 0.2.0에서는 s01 튜토리얼 코치 구멍(CD-3)에서 막혔다 — D-101) · 0.2.0부터 쓰는 것: 공장 자산 키 9 · NPC 액세서리 · 월드 모자 · 효과 `core.fx.bubbles` · `hidden_when` · 월드 완료 흐름 — D-094·D-096) |

### 1.1 색 팔레트 (`theme.palette` + 보조색 — Compatibility 렌더러 기준, GAME_DESIGN §9.3)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| sky_top | `#7FB8E6` | 하늘 위 |
| sky_bottom | `#FBE3C4` | 따뜻한 오후 노을빛 |
| tile_top | `#9FB2C4` | 밝은 회청 금속판 |
| tile_side | `#5B6C80` | 금속판 옆면 |
| accent | `#FF8C42` | 신호 주황 — 목표·켜진 스위치·켜진 램프 |
| fog | `#F3E6D8` | 옅은 증기 |
| 보조 brass | `#D9A441` | 놋쇠 기계·톱니·오토 몸·톱니 헬멧 |
| 보조 teal | `#3DD6C6` | 청록 불빛 · 도 몸 |
| 보조 device_off / on | `#8A94A6 / #7CF0C0` | 꺼진 장치 / 켜진 장치(모양도 다름: 꺼짐 = 닫힌 뚜껑, 켜짐 = 열린 뚜껑 + 빛) |

## 2. `world.json` 값 (DATA_MODEL §8 형식 — 정본 = `modules/robo_factory/world.json`)

### 2.1 학습 목표 (`learning_objectives`)

| objective_id | category | level | 제목(ko) | 원문 주제 | 스테이지 |
|---|---|---|---|---|---|
| `robo_factory.obj_repeat` | loops | 2 | N번 반복하기 | (a) 반복 | s01·s02·s03·s04·s05 |
| `robo_factory.obj_count` | loops | 2 | 반복 횟수 정확히 세기 | (b) 반복 횟수 | s03·s05 |
| `robo_factory.obj_nested` | loops | 2 | 반복 안의 반복 | (c) 중첩 반복 | s06·s07·s09 |
| `robo_factory.obj_optimize` | loops | 2 | 블록 아껴 쓰기 | (d) 명령 최적화 | s09·s10 |
| `robo_factory.obj_forever` | loops | 2 | 목표까지 계속 반복 | 원문 「Repeat」(D-027) | s08·s10 |
| `robo_factory.obj_challenge` | problem_solving | 5 | 가장 짧은 반복 만들기(v0.3.2 — RB-09, 옛 "최적화된 반복 설계") | L5 최적화된 명령 작성 | s10 |

manifest `learning_categories` = `[loops, problem_solving]`(s10 `learning.concepts`에 `problem_solving` — W1 N-C02와 같은 꼴).

### 2.2 NPC와 미션

| npc_id | 이름 (ko / en) | 리그 · 몸 색 · 액세서리(GAME_DESIGN §9.8) | 허브 자리 | 역할 |
|---|---|---|---|---|
| `robo_factory.npc_otto` | 오토 / Otto | `core.rig.npc_cylinder` · `#D9A441`(놋쇠) · `core.mesh.acc_gear_top` | `NpcOtto` 생산 라인 홀 앞 | 공장장·안내, m01·m03·m05 |
| `robo_factory.npc_do` | 도 / Do | `core.rig.npc_sphere` · `#3DD6C6`(청록) · `core.mesh.acc_antenna` | `NpcDo` 충전소 마당 | 도·레·미 대표 — m02·m04 |
| `robo_factory.npc_re` | 레 / Re | `core.rig.npc_sphere` · `#FFB347`(귤빛) · `core.mesh.acc_antenna` | `NpcRe` | 돌림노래 잡담 |
| `robo_factory.npc_mi` | 미 / Mi | `core.rig.npc_sphere` · `#E88BB5`(분홍) · `core.mesh.acc_antenna` | `NpcMi` | 돌림노래 잡담 |

- **여러 몸 NPC = 항목 나눔(Q-P5-8)**: v0.2의 `npc_minibots` 한 항목(크기 다른 구 3대)을 NPC 항목 셋으로 나누고, 크기 차이는 몸 색으로 대신한다(`appearance.scale` 필드는 만들지 않음). 미션을 주는 것은 대표 `npc_do` 하나.
- 이름 = OD-08 승인(D-073 "NPC 이름들 모두 승인") — 오토 · 도·레·미. en 이름 리뷰(REQ-BRAND-013)는 사람 확인 대기.

| mission_id | NPC | 미션 제목 (ko / en) | stage_ids | 수락 대사(`intro_keys`, ko) | 완료 대사(`outro_keys`) | 미션 보상 |
|---|---|---|---|---|---|---|
| `robo_factory.m01` | 오토 | 공장을 깨워라 / Wake the Factory | s01, s02, s03 | ① "하나-둘! 나는 공장장 오토야." ② "탱글이 재채기에 공장 박자가 엉켰어." ③ "똑같은 일은 반복으로! 깨워 줄래?" | "하나-둘! 바람개비가 다시 돈다!" | 코인 20 · XP 30 |
| `robo_factory.m02` | 도 | 램프와 라인 / Lamps and Lines | s04, s05 | ① "램프 켜 줘, 켜 줘, 켜 줘!" ② "라인도 돌려 줘! 돌려 줘!" | "반짝반짝! 고마워, 고마워!" | 코인 20 · XP 30 |
| `robo_factory.m03` | 오토 | 창고와 충전소 / Shelves and Chargers | s06, s07 | ① "줄마다 똑같이, 그걸 또 똑같이!" ② "선반도 충전기도 부탁해. 하나-둘!" | "선반 정리, 충전 끝! 하나-둘!" | 코인 20 · XP 30 |
| `robo_factory.m04` | 도 | 끝없는 라인 / The Endless Line | s08, s09 | ① "끝까지, 끝까지, 끝까지!" ② "세지 않아도 멈추는 반복이 있대!" | "라인이 끝까지 돈다, 돈다, 돈다!" — **s09 = W3 해금** | 코인 20 · XP 30 |
| `robo_factory.m05` | 오토 | 공장장의 시험 / Otto's Challenge | s10(도전) — 해금에 필요 없음 | ① "바람길이 열렸어! 마지막 시험이야." ② "공장 네 줄을 블록 열네 개로!" | "하나-둘! 너는 최고의 박자 길잡이야!" | 코인 30 · XP 40 |

- 대사 규칙: 말풍선 ≤ 40자 · ≤ 2문장 · 문장 ≤ 30자(UX-R13), 다정한 반말(D-035). 도·레·미의 되풀이는 쉼표로 한 문장 안에 둔다("켜 줘, 켜 줘, 켜 줘!" — 문장 수 규칙). 점검 = `tools/development/content/check_module_texts.py`(5절).
- 월드 해금·완료·보상(GAME_DESIGN §7.1·§7.4·§7.6): 해금 = `stage_completed adventure_island.s10` · 완료 = `all_stages` · `world_complete` 코인 100·XP 150 + 꾸미기 `robo_factory.cos_hat_gear`(톱니 헬멧 / Gear Helmet — `visual.kind: procedural`, 키 `core.mesh.hat_gear`, 색 `#D9A441`) · 업적 `robo_factory.ach_world_complete`(공장섬 완주 / Factory Finished). **W3 해금 대상**: `robo_factory.s09`(스테이지 ID는 이 이름으로 고정 — W3·W4 해금 사슬 세트 검사, D-097).
- **아이템 이름(Q-P5-9)**: W2 목표는 모두 Core 이름 "장치"(`activate_all device`)다. 이야기 낱말(램프·로봇·충전기·선반)은 브리핑·성공 말풍선의 별명이고, **목표 칩**은 s04~s07만 이야기 낱말로 — `label_key` `robo_factory.stage.<id>.goal.<이름>`(DATA_MODEL 7.5절 · 글자 수 범주 `goal_label` 30/64 — Core 0.2.0, D-099): s04 `goal.lamps` "램프 모두 켜기" · s05 `goal.robots` "로봇 모두 켜기" · s06 `goal.shelves` "선반 상자 모두 켜기" · s07 `goal.chargers` "충전기 모두 켜기"(en은 4절 각 스테이지 표). 나머지 장치 목표 칩은 Core 기본 요약 "장치 모두 켜기" 그대로(단계 2 P5-CQ CQ-1).

### 2.3 월드 완료 이야기 컷신 `factory_complete` (OD-26 흐름 — UI_UX_SPEC 2.4절 "월드 완료 흐름")

| 항목 | 값 |
|---|---|
| 선언 | world.json `completion: {type: all_stages, cutscene: "factory_complete"}` · manifest `scripts: [{script_id: factory_complete, hook: cutscene, path: scripts/complete_cutscene.gd}]` · `completion.finale` 없음(마지막 월드가 아니다) |
| 언제 | 그 월드 완료 조건을 **처음** 채운 스테이지(보통 s10)의 보상 화면 뒤 1회, trigger `world_complete` → 끝나면 월드맵. 다시 보기 = 월드맵 섬 카드 「🎬 이야기 보기」(오프닝이 없으므로 고르기 칸 없이 바로) |
| 훅 | `CutsceneHook` 상속, `schedule` 사슬만(while·await·static 없음), 파사드·값 타입만 — S-4 허용 문법(**Queen 승인 대상**). 모듈 검증 FULL(실제 S-4 스캐너 + 훅 probe) 통과(5절) |
| 훅이 없거나 실패 | Core 대체 카드가 `robo_factory.cutscene.factory_complete.1`~`.4` 자막을 차례로(Q-P4-9 — 아이에게 오류 표시 없음) |
| 길이 | 약 23 s(말풍선 4 × 5.5 s + 페이드) — 언제든 ⏭ 건너뛰기 |

| # | 장면(`CutsceneFacade`) | 말하는 쪽 | 키 | 문장(ko) |
|---|---|---|---|---|
| 1 | 카메라 `CamCompleteMill` — 돌아가는 바람개비 | 이야기 | `robo_factory.cutscene.factory_complete.1` | "바람개비가 돌고, 공장이 박자를 되찾았어." |
| 2 | `CamCompleteHall` — 홀 앞, 오토가 `OttoCheerSpot`으로 · 기뻐함 | 오토 | `…factory_complete.2` | "하나-둘! 네 반복 덕분에 다 돌아가!" |
| 3 | `CamCompleteYard` — 충전소 마당, 도가 `DoCheerSpot`으로 · 폴짝 | 도 | `…factory_complete.3` | "또 해, 또 해, 또 하자!" |
| 4 | `CamCompleteGate` — 바람길 정거장 너머 숲섬(`ForestIsland` — s09 뒤에 보임) | 이야기 | `…factory_complete.4` | "바람길 너머로 안개 낀 숲섬이 보여." |

## 3. 허브 — 로보 공장섬 (탐험 모드)

GAME_DESIGN §4.1의 구성을 따른다. 허브 씬 `scenes/hub.tscn` = 스크립트 없는 `Node3D` + `Marker3D` 107개 + `AnimationPlayer` 1개(값 트랙 3 — D-030이 허용하는 트랙: 바람개비 날개·톱니 `rotation`, 컨베이어 위 상자 `position`. 메서드 트랙·연결·그룹 없음). 모양은 world.json `hub.props` 31줄(Core 자산 키 — 공장 키 9 + 범용 키, 허브 배치기 `HubProps`가 그린다). 섬 약 48 × 48 m, 높이 0.

```text
                 [바람길 정거장 WindRoadGate] ← s09 완료 = 리본 점등(숲섬으로)
                               │
     [통풍구 BubbleVent]  [생산 라인 홀 FactoryHall]══[컨베이어 7 m]══▶ [창고 선반 거리]
                               │  (오토 NpcOtto · 램프 4)        (톱니 GearSpin)  (선반 3 · 상자 더미)
 [충전소 마당]                 │
 (충전기 3 · 도·레·미)    [바람개비 탑]   [착륙 광장 PlayerSpawn]   [모험 게시판]
                               (가장자리 바위·덮개, 바람방울 Bell01~08 — 표 아래)
```

| 마커 | 위치(x, z m — 허브 중심 기준, −Z = 북) | 용도 |
|---|---|---|
| `PlayerSpawn` · `LandingPlaza` | (0, 5) | 착륙 광장(바람개비 언덕 옆) |
| `NpcOtto` | (0, −7) 홀 앞, 광장을 봄 | m01·m03·m05 |
| `NpcDo` · `NpcRe` · `NpcMi` | (−10.6, −9) · (−12, −6) · (−10.6, −3.2) 충전소 마당 | m02·m04(도) · 잡담 — 오토와 10 m 넘게 떨어짐 |
| `MissionBoard` | (5, 2.5) 광장 게시판 | 스테이지 바로 고르기 |
| `WindRoadGate` · `WindRoadRibbon` | (0, −20.5) 섬 북쪽 끝 | 바람길 정거장(W3로) — 리본 = `stage_completed robo_factory.s09` |
| `WindmillTower` · `WindmillBladesStill` / `WindmillBladesSpin` | 탑 (−8, −0.5), 날개 = 탑 원점 + 탑 yaw로 돌린 (0, 5.0, −0.92)(N-WA02 — 형제 마커) | 바람개비 — m01 뒤 도는 날개 |
| `FactoryHall` · `HallLampsOff` / `HallLampsOn`(자식 4) | 홀 (0, −12) 앞이 남쪽 · 램프 (±2.6, −3.2)·(±2.6, −7.8) | 생산 라인 홀 · m02 뒤 램프 켜짐 |
| `ConveyorStopped` / `ConveyorRunning` · `ConveyorCrate` | (7, −10.4) 길이 7 m, 앞 = 동쪽(N-WA04) · 상자 4.2 → 9.8 | m04 뒤 컨베이어가 돌고 상자가 실려 감(보이기만 — 올라타기 P6, D-094) |
| `ShelvesMessy` / `ShelvesTidy`(자식 3) · `CrateStacksTall`·`CrateStacksLow` | (13.2, −8.5)·(13.2, −4)·(13.2, 0.5), 앞이 서쪽 | 창고 선반 거리 — m03 뒤 정리 |
| `ChargersOff` / `ChargersOn`(자식 3) | (−14, −10.5)·(−15.5, −6.5)·(−14, −2.5), 앞이 동쪽 | 충전소 — m03 뒤 켜짐 |
| `BubbleVent` · `VentBubbles` | (−5.6, −15.6) · 입 높이 1.78(N-WA03) | 굴뚝 대신 비눗방울 — m01 뒤 방울(`core.fx.bubbles`) |
| `GearStill` / `GearSpin` | (3.62, 1.8, −13.55) 홀 동쪽 벽 바깥(옆 둥근 창을 가리지 않게), 앞이 동쪽 | m05 뒤 톱니가 돈다 |
| `RecoveryPoints`(자식 6) · `FallLimit`(y −4) | 가장자리 안쪽 | 낙하 복귀(DATA_MODEL §8.2.2 고정 마커) |
| `Bell01`~`Bell08` | Bell01 풍차탑 서쪽 발치 (−10.25, 1.3, −1) · Bell02 홀 뒤 (1, 1.3, −16.5) · Bell03 선반 사이 틈 (13.2, 1.3, −6.5) · Bell04 충전기 뒤 (−17, 1.3, −6.5) · Bell05 섬 끝 바위(Rl2) 한가운데 위 (19.5, 1.6, −14) · Bell06 바위 위 (−19.2, 1.8, 2.2) · Bell07 컨베이어 위 (7, 0.9, −10.4) · Bell08 정거장 앞 (0, 1.2, −22.6) | 바람방울 — world.json `hub.collectibles` 8(v0.3.3, P6-C — DATA_MODEL v0.7.15 §8.2.2 · 코인 5 · 조건 없음). 마커 = 방울 고리 자리(서는 면 위 약 1.3 m). Bell01~04는 v0.3.3에서 옮김(탑 꼭대기 옆 y 5.6 · 홀 지붕 y 4.8 · 선반 위 · 충전기 위는 보코가 닿는 서는 면이 없었다 — `tools/development/content/bell_spot_check.gd` 처음·완료 상태 8/8 통과). **Bell05는 v0.3.4에서** 바위 북쪽 가장자리 위 (19.6, 1.6, −14.4)에서 바위(Rl2 — 윗면 약 0.9) 한가운데 위로 옮김(P6-I0 CQ-4): 점프로 섬 끝 바위에 오르는 도전은 **일부러 남긴다**(여덟 중 둘 — Bell05·Bell06 — 이 '바위 위' 방울. 떨어져도 벌 없이 되살아남) — 다만 줍는 자리가 섬 끝 쪽 가장자리가 아니라 바위 가운데라 방울을 향해 걷다가 북쪽으로 걸어 나갈 일이 줄어든다. 점검 다시(v0.3.4 — 바로 밑 높이 검사를 더한 도구, Core 0.3.0 태그 위): 처음·완료 8/8 |
| `CamComplete*` 4 · `BokoCheerSpot`·`OttoCheerSpot`·`DoCheerSpot` | 2.3절 | 월드 완료 컷신 |

**허브 변화**(GAME_DESIGN §4.1.6 — 데이터만, `hub.state_props` 16줄: 두 모양을 서로 다른 마커에 두고 하나는 `hidden_when`, 하나는 `visible_when` — §9.8 · N-WA01):

| 진행 | 허브 변화 | 숨김(`hidden_when`) → 보임(`visible_when`) |
|---|---|---|
| m01 공장을 깨워라 | 바람개비가 돌기 시작 · 통풍구에서 비눗방울 | `WindmillBladesStill` → `WindmillBladesSpin`(애니메이션) · `VentBubbles` |
| m02 램프와 라인 | 홀 앞 램프 네 개가 켜짐(닫힌 갓 → 열린 갓 + 빛) | `HallLampsOff` → `HallLampsOn` |
| m03 창고와 충전소 | 선반의 상자가 정리됨 · 충전기 플러그가 꽂힘 | `ShelvesMessy` → `ShelvesTidy` · `ChargersOff` → `ChargersOn` |
| m04 끝없는 라인 | 컨베이어가 돌고 상자가 실려 감(**보이기만** — 올라타기 P6, D-094·Q-W2-02) | `ConveyorStopped` → `ConveyorRunning` · `ConveyorCrate`(애니메이션) |
| s09 완료(= W3 해금) | 바람길 정거장 점등 — 리본이 숲섬 쪽 하늘로 | `WindRoadRibbon`(+ `core.fx.sparkle`) |
| m05 공장장의 시험(선택 — 해금과 무관) | 홀 벽의 큰 톱니가 돈다 | `GearStill` → `GearSpin`(애니메이션) |

- 충돌(`collide`) = GAME_DESIGN §9.8 권장값(탑·홀·선반·충전기·통풍구·컨베이어·상자 더미 = true, 날개·램프·톱니·효과 = false). 컨베이어 trimesh 모양은 Core 배치기 몫(CR-WA1 — P5-WB).
- **독자 IP**(GAME_DESIGN §1.3 · R-β): 보드에 보석·상자 머리 로봇을 두지 않는다(목표는 장치뿐) · NPC는 원기둥 + 두 다리(오토 — 생성기 리그 `legs`와 대사, GAME_DESIGN 3.6절 v0.3.2 맞춤)와 구 셋(도·레·미 — 몸 색으로 구분)이고 소품에 얼굴을 그리지 않는다 · 공장은 장난감 공방(종이 바람개비·둥근 지붕 홀). 판정은 사람 확인 대기(MAN-BRAND-01).

## 4. 스테이지 상세 (완전 명세)

### 4.0 요약

| stage_id | 제목 (ko / en) | 종류 | 미션 | 개념 · 새 블록 | 보드 | 목표 | par 블록/명령 | `max_blocks` | 도전 |
|---|---|---|---|---|---|---|---|---|---|
| `s01` | 생산 라인 깨우기 / Wake the Line | normal | `m01` | N번 반복 도입 · `repeat_times` | 6×3 | activate_all | 3 / 8 | 6 |  |
| `s02` | 지그재그 점검길 / Zigzag Check | normal | `m01` | 반복 안에 블록 여러 개 · — | 5×5 | reach | 5 / 12 | 8 |  |
| `s03` | 몇 번일까? / How Many Times? | normal | `m01` | 반복 횟수 정확히 세기 · — | 9×3 | activate_all | 3 / 12 | 6 |  |
| `s04` | 네 변의 램프 / Four-Side Lamps | normal | `m02` | 반복으로 여러 장치 활성화(응용) · — | 5×5 | activate_all | 5 / 24 | 8 |  |
| `s05` | 로봇 생산 라인 / Robot Assembly Line | normal | `m02` | 반복 앞뒤에 다른 블록(응용) · — | 7×3 | activate_all ∧ reach | 6 / 16 | 8 |  |
| `s06` | 창고 선반 정리 / Shelf Sweep | normal | `m03` | 중첩 반복 도입 · (중첩) | 7×4 | activate_all | 8 / 39 | 10 |  |
| `s07` | 충전소 네 줄 / Four Charging Rows | normal | `m03` | 중첩 반복 연습 · — | 9×3 | activate_all | 8 / 40 | 10 |  |
| `s08` | 끝없는 계단 라인 / Never-Ending Stairs | normal | `m04` | `계속 반복` 도입 — 목표를 이루면 멈춘다 · `repeat_forever` | 7×6 | activate_all | 6 / 27 | 8 |  |
| `s09` | 블록이 모자라! / Short on Blocks | normal | `m04` | 제한된 블록으로 정상화(최적화) · — | 5×3 | activate_all | 7 / 20 | 9 |  |
| `s10` | 오토의 시험 / Otto's Challenge | challenge | `m05` | L5 최적화된 명령 작성 — 계속 반복 + 중첩 · — | 6×7 | activate_all | 13 / 49 | 14 | ★ 도전 |

시작 방향 섞임(N · E). 별 기준: 모든 스테이지 `two_star_block_slack = 2`, `par.commands` 사용(GAME_DESIGN §7.2). 실행 한도: `max_commands = max(50, 3 × par.commands)`. 보상: 일반은 Core 기본, s10은 도전 보상(30·50, 새 별당 10·10). 장치 68대 · 코인 4개(모두 par 경로 위 — `w2_build.py` 점검) · 보석 0. 모든 스테이지 `goals.evaluate = on_program_end`("멈추는 것까지가 프로그램" — CE EC-G4; `계속 반복` 안에서는 명령마다 목표 확인 — CE §5.10).

### 4.1 `robo_factory.s01` 생산 라인 깨우기 / Wake the Line — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m01` · 오토 |
| 미션 이야기 | 장치 네 대가 나란히 잠들어 있다. 오토: "하나-둘! 똑같은 일을 네 번!" — 블록 칸은 6개뿐이라 하나씩 쓰면 모자란다 |
| 가르치는 개념 | N번 반복 도입 |
| 새 블록 | `repeat_times` |
| 학습 목표 · level | `obj_repeat` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 6 (par 3 + 3) |
| 보드 · 카메라 | 6×3 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) |
| par | 블록 **3** · 명령 **8** → ★★★ 블록 ≤ 3 ∧ 명령 ≤ 8 / ★★ 블록 ≤ 5 / ★ 성공 |
| 실행 한도 | `max_commands` 50 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "하나-둘! 똑같은 일을 네 번!" / "착착착착! 라인이 깨어났어." |
| 새 블록 카드 | "'N번 반복' — 안에 넣은 블록을 여러 번!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     012345
z=0  ______
z=1  >dddd.
z=2  ______
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [1, 1] | — |
| `dev_2` | `device` | [2, 1] | — |
| `dev_3` | `device` | [3, 1] | — |
| `dev_4` | `device` | [4, 1] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 장치마다 하는 일이 똑같지? 몇 번 되풀이될까? | 칸 [[1, 1], [2, 1], [3, 1], [4, 1]] 빛내기 |
| 2 | 'N번 반복' 안에 되풀이할 블록을 넣어 봐. | 블록 `repeat_times` 빛내기 |
| 3 | 반복 블록이야. 안에 무엇을 넣을까? | 기준 해답 앞 1블록을 흐린 블록으로(≤ ⌊par/2⌋ = 1) |

코치 마크(`tutorial`): "새 블록이야! 'N번 반복'을 눌러 봐."(palette_block:repeat_times · block_added) → "이번엔 '앞으로 가기'! 반복 안으로 쏙 들어가."(palette_block:move_forward · block_added) → "이어서 '손'도 넣어 봐."(palette_block:interact · block_added) → "반복의 숫자를 눌러 장치 수로 바꿔 봐!"(program_area · tap) → "준비 끝! [실행]을 눌러 봐."(run_button · run_started) → "블록 세 개로 장치 네 대!"(강조 없음 · stage_succeeded)

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 4번{ 앞으로(1); 손 } | 성공 ★3 · 블록 3 · 명령 8 | 성공 · 블록 3 · 명령 8 | 성공 · 블록 3 · 명령 8 | ✅ | 장치 앞으로 한 칸 + 손, 네 번 |
| `one_more` | 반복 5번{ 앞으로(1); 손 } | 성공 ★2 · 블록 3 · 명령 10 | 성공 · 블록 3 · 명령 10 | 성공 · 블록 3 · 명령 10 | ✅ | 한 번 더 돌아도 끝 칸이 땅이라 괜찮다 — 명령이 늘어 ★★ |
| `fail_count_short` | 반복 3번{ 앞으로(1); 손 } | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 3 · 명령 6) | 실패 `goals_not_met` (블록 3 · 명령 6) | ✅ | 세 번이면 마지막 장치가 남는다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 6 풀이 **없음** ✅ · 전수(블록 ≤ 3): 최소 3 / 8 `반복 4번{ 앞으로(1); 손 }` — par 최소 증명

- **설계 메모**: 코치 마크 6단계: 반복 블록을 넣으면 삽입 커서가 몸통 안으로 들어가 다음 블록이 '감싸 넣어진다'(UI_UX_SPEC §5.3 커서 규칙). 숫자 칩(기본 2)을 4로 바꾸게 한다. 끝 칸(x=5)이 땅이라 한 번 넘쳐도 떨어지지 않는다(`one_more` — 첫 반복 판의 너그러움, 정확히 세기는 s03이 맡는다)

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s01.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s01",
  "mission_id": "robo_factory.m01",
  "kind": "normal",
  "title_key": "robo_factory.stage.s01.title",
  "briefing_key": "robo_factory.stage.s01.briefing",
  "success_key": "robo_factory.stage.s01.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_repeat"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      6,
      3
    ],
    "tiles": [
      "______",
      "......",
      "______"
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        1,
        1
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        1
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        3,
        1
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        4,
        1
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        1
      ],
      "facing": "E"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 6
  },
  "starter_program": null,
  "par": {
    "blocks": 3,
    "commands": 8
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s01.hint.1",
      "highlight_cells": [
        [
          1,
          1
        ],
        [
          2,
          1
        ],
        [
          3,
          1
        ],
        [
          4,
          1
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s01.hint.2",
      "highlight_blocks": [
        "repeat_times"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s01.hint.3",
      "reveal_solution_prefix": 1
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 3,
        "commands_executed": 8
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "장치 앞으로 한 칸 + 손, 네 번"
    },
    {
      "solution_id": "one_more",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 3,
        "commands_executed": 10
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 5
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "한 번 더 돌아도 끝 칸이 땅이라 괜찮다 — 명령이 늘어 ★★"
    },
    {
      "solution_id": "fail_count_short",
      "expect": {
        "success": false,
        "failure_code": "goals_not_met"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "세 번이면 마지막 장치가 남는다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 50
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": [
    {
      "step_id": "t1",
      "text_key": "robo_factory.tutorial.s01.1",
      "highlight": {
        "ui": "palette_block:repeat_times",
        "cells": []
      },
      "advance_on": "block_added"
    },
    {
      "step_id": "t2",
      "text_key": "robo_factory.tutorial.s01.2",
      "highlight": {
        "ui": "palette_block:move_forward",
        "cells": []
      },
      "advance_on": "block_added"
    },
    {
      "step_id": "t3",
      "text_key": "robo_factory.tutorial.s01.3",
      "highlight": {
        "ui": "palette_block:interact",
        "cells": []
      },
      "advance_on": "block_added"
    },
    {
      "step_id": "t4",
      "text_key": "robo_factory.tutorial.s01.4",
      "highlight": {
        "ui": "program_area",
        "cells": []
      },
      "advance_on": "tap"
    },
    {
      "step_id": "t5",
      "text_key": "robo_factory.tutorial.s01.5",
      "highlight": {
        "ui": "run_button",
        "cells": []
      },
      "advance_on": "run_started"
    },
    {
      "step_id": "t6",
      "text_key": "robo_factory.tutorial.s01.6",
      "highlight": {
        "ui": null,
        "cells": []
      },
      "advance_on": "stage_succeeded"
    }
  ]
}
```
</details>

### 4.2 `robo_factory.s02` 지그재그 점검길 / Zigzag Check — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m01` · 오토 |
| 미션 이야기 | 계단처럼 꺾인 점검 통로를 따라 오토에게. "오른쪽-왼쪽, 오른쪽-왼쪽!" |
| 가르치는 개념 | 반복 안에 블록 여러 개 |
| 새 블록 | — |
| 학습 목표 · level | `obj_repeat` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 8 (par 5 + 3) |
| 보드 · 카메라 | 5×5 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 4], `N` |
| 목표 (`on_program_end`) | 도착(`reach`) [3, 1] |
| par | 블록 **5** · 명령 **12** → ★★★ 블록 ≤ 5 ∧ 명령 ≤ 12 / ★★ 블록 ≤ 7 / ★ 성공 |
| 실행 한도 | `max_commands` 50 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "오른쪽-왼쪽, 오른쪽-왼쪽!" / "계단 점검 끝! 하나-둘!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     01234
z=0  _____
z=1  __.G_
z=2  _.c__
z=3  ..___
z=4  ^____
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `coin_1` | `coin` | [2, 2] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 한 계단을 오르는 데 블록이 몇 개 필요해? | 칸 [[0, 3], [1, 3]] 빛내기 |
| 2 | 한 계단 묶음을 반복 안에 넣어 봐. | 블록 `repeat_times`, `turn_right`, `turn_left` 빛내기 |
| 3 | 반복과 첫 블록이야. 계단은 몇 개지? | 기준 해답 앞 2블록을 흐린 블록으로(≤ ⌊par/2⌋ = 2) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 3번{ 앞으로(1); 오른쪽; 앞으로(1); 왼쪽 } | 성공 ★3 · 블록 5 · 명령 12 | 성공 · 블록 5 · 명령 12 | 성공 · 블록 5 · 명령 12 | ✅ | 한 계단 = 앞으로·오른쪽·앞으로·왼쪽 |
| `fail_wrong_turn` | 반복 3번{ 앞으로(1); 왼쪽; 앞으로(1); 오른쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 5 · 명령 3) | 실패 `fell_void` (블록 5 · 명령 3) | ✅ | 처음 도는 쪽이 반대 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 8 풀이 **없음** ✅ · 전수(블록 ≤ 5): 최소 5 / 12 `반복 3번{ 앞으로(1); 왼쪽; 뒤로(1); 오른쪽 }` — par 최소 증명

- **설계 메모**: 탐색이 같은 비용의 다른 풀이 `반복 3번{앞으로; 왼쪽; 뒤로; 오른쪽}`도 찾았다(블록 5 · 명령 12 — 뒷걸음 계단, ★★★)

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s02.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s02",
  "mission_id": "robo_factory.m01",
  "kind": "normal",
  "title_key": "robo_factory.stage.s02.title",
  "briefing_key": "robo_factory.stage.s02.briefing",
  "success_key": "robo_factory.stage.s02.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_repeat"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      5,
      5
    ],
    "tiles": [
      "_____",
      "__.G_",
      "_..__",
      "..___",
      ".____"
    ]
  },
  "entities": [
    {
      "id": "coin_1",
      "type": "coin",
      "cell": [
        2,
        2
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        4
      ],
      "facing": "N"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "reach",
        "cell": [
          3,
          1
        ]
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 8
  },
  "starter_program": null,
  "par": {
    "blocks": 5,
    "commands": 12
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s02.hint.1",
      "highlight_cells": [
        [
          0,
          3
        ],
        [
          1,
          3
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s02.hint.2",
      "highlight_blocks": [
        "repeat_times",
        "turn_right",
        "turn_left"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s02.hint.3",
      "reveal_solution_prefix": 2
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 5,
        "commands_executed": 12
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "turn_right"
              },
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n5",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "한 계단 = 앞으로·오른쪽·앞으로·왼쪽"
    },
    {
      "solution_id": "fail_wrong_turn",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "turn_left"
              },
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              }
            ]
          }
        ]
      },
      "note": "처음 도는 쪽이 반대"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 50
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.3 `robo_factory.s03` 몇 번일까? / How Many Times? — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m01` · 오토 |
| 미션 이야기 | 두 칸마다 장치가 있고 줄 끝은 낭떠러지. 한 번 더 반복하면 떨어진다! |
| 가르치는 개념 | 반복 횟수 정확히 세기 |
| 새 블록 | — |
| 학습 목표 · level | `obj_count`, `obj_repeat` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 6 (par 3 + 3) |
| 보드 · 카메라 | 9×3 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) |
| par | 블록 **3** · 명령 **12** → ★★★ 블록 ≤ 3 ∧ 명령 ≤ 12 / ★★ 블록 ≤ 5 / ★ 성공 |
| 실행 한도 | `max_commands` 50 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "장치 수만큼만! 넘치면 떨어져." / "딱 맞게 세었어! 하나도 안 넘쳤네." |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     012345678
z=0  _________
z=1  >cd.d.d.d
z=2  _________
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `coin_1` | `coin` | [1, 1] | — |
| `dev_1` | `device` | [2, 1] | — |
| `dev_2` | `device` | [4, 1] | — |
| `dev_3` | `device` | [6, 1] | — |
| `dev_4` | `device` | [8, 1] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 장치는 모두 몇 대야? 손가락으로 세어 봐. | 칸 [[2, 1], [4, 1], [6, 1], [8, 1]] 빛내기 |
| 2 | 횟수 숫자는 장치 수와 같게! | 블록 `repeat_times` 빛내기 |
| 3 | 반복 블록이야. 안에 두 칸 걷기와 손을! | 기준 해답 앞 1블록을 흐린 블록으로(≤ ⌊par/2⌋ = 1) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 4번{ 앞으로(2); 손 } | 성공 ★3 · 블록 3 · 명령 12 | 성공 · 블록 3 · 명령 12 | 성공 · 블록 3 · 명령 12 | ✅ | 두 칸 + 손, 장치 수만큼 네 번 |
| `fail_count_over` | 반복 5번{ 앞으로(2); 손 } | 실패 `fell_void` | 실패 `fell_void` (블록 3 · 명령 13) | 실패 `fell_void` (블록 3 · 명령 13) | ✅ | 한 번 넘치면 줄 끝에서 떨어진다 |
| `fail_count_under` | 반복 3번{ 앞으로(2); 손 } | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 3 · 명령 9) | 실패 `goals_not_met` (블록 3 · 명령 9) | ✅ | 세 번이면 마지막 장치가 남는다 |
| `one_step_loop` | 반복 8번{ 앞으로(1); 손 } | 성공 ★2 · 블록 3 · 명령 16 | 성공 · 블록 3 · 명령 16 | 성공 · 블록 3 · 명령 16 | ✅ | 한 칸씩 여덟 번 — 빈 칸 손짓이 늘어 ★★ |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 6 풀이 **없음** ✅ · 전수(블록 ≤ 3): 최소 3 / 12 `반복 4번{ 앞으로(2); 손 }` — par 최소 증명

- **설계 메모**: 원문 (b) 반복 횟수. 실패 예시 둘(넘침 = `fell_void` · 모자람 = `goals_not_met`). 한 칸씩 8번(`one_step_loop`)도 성공하지만 빈 칸 손짓 4번만큼 명령이 늘어 ★★

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s03.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s03",
  "mission_id": "robo_factory.m01",
  "kind": "normal",
  "title_key": "robo_factory.stage.s03.title",
  "briefing_key": "robo_factory.stage.s03.briefing",
  "success_key": "robo_factory.stage.s03.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_count",
      "robo_factory.obj_repeat"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      9,
      3
    ],
    "tiles": [
      "_________",
      ".........",
      "_________"
    ]
  },
  "entities": [
    {
      "id": "coin_1",
      "type": "coin",
      "cell": [
        1,
        1
      ]
    },
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        2,
        1
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        4,
        1
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        6,
        1
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        8,
        1
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        1
      ],
      "facing": "E"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 6
  },
  "starter_program": null,
  "par": {
    "blocks": 3,
    "commands": 12
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s03.hint.1",
      "highlight_cells": [
        [
          2,
          1
        ],
        [
          4,
          1
        ],
        [
          6,
          1
        ],
        [
          8,
          1
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s03.hint.2",
      "highlight_blocks": [
        "repeat_times"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s03.hint.3",
      "reveal_solution_prefix": 1
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 3,
        "commands_executed": 12
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "두 칸 + 손, 장치 수만큼 네 번"
    },
    {
      "solution_id": "fail_count_over",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 5
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "한 번 넘치면 줄 끝에서 떨어진다"
    },
    {
      "solution_id": "fail_count_under",
      "expect": {
        "success": false,
        "failure_code": "goals_not_met"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "세 번이면 마지막 장치가 남는다"
    },
    {
      "solution_id": "one_step_loop",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 3,
        "commands_executed": 16
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 8
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "한 칸씩 여덟 번 — 빈 칸 손짓이 늘어 ★★"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 50
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.4 `robo_factory.s04` 네 변의 램프 / Four-Side Lamps — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m02` · 도(도·레·미) |
| 미션 이야기 | 원문 예시 「반복 명령으로 여러 장치를 활성화하라」 — 기계 상자 둘레 통로의 네 변 가운데마다 램프. 도·레·미: "켜 줘, 켜 줘, 켜 줘!" |
| 가르치는 개념 | 반복으로 여러 장치 활성화(응용) |
| 새 블록 | — |
| 학습 목표 · level | `obj_repeat` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 8 (par 5 + 3) |
| 보드 · 카메라 | 5×5 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 4], `N` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) — 칩 "램프 모두 켜기" / "Turn on every lamp" |
| par | 블록 **5** · 명령 **24** → ★★★ 블록 ≤ 5 ∧ 명령 ≤ 24 / ★★ 블록 ≤ 7 / ★ 성공 |
| 실행 한도 | `max_commands` 72 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "램프 켜 줘, 켜 줘, 켜 줘!" / "네 변이 다 반짝! 고마워 고마워!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     01234
z=0  ..d..
z=1  .###.
z=2  d###d
z=3  c###.
z=4  ^.d..
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [2, 0] | — |
| `dev_2` | `device` | [0, 2] | — |
| `dev_3` | `device` | [4, 2] | — |
| `coin_1` | `coin` | [0, 3] | — |
| `dev_4` | `device` | [2, 4] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 네 변에서 하는 일이 똑같이 되풀이되지 않아? | 칸 [[0, 2], [2, 0], [4, 2], [2, 4]] 빛내기 |
| 2 | 한 변은 두 칸, 손, 두 칸, 돌기야. | 블록 `repeat_times`, `turn_right` 빛내기 |
| 3 | 반복과 첫 블록이야. 나머지는? | 기준 해답 앞 2블록을 흐린 블록으로(≤ ⌊par/2⌋ = 2) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 4번{ 앞으로(2); 손; 앞으로(2); 오른쪽 } | 성공 ★3 · 블록 5 · 명령 24 | 성공 · 블록 5 · 명령 24 | 성공 · 블록 5 · 명령 24 | ✅ | 한 변 = 두 칸·손·두 칸·돌기 |
| `corner_loop` | 반복 4번{ 반복 2번{ 앞으로(2); 손 }; 오른쪽 } | 성공 ★2 · 블록 5 · 명령 28 | 성공 · 블록 5 · 명령 28 | 성공 · 블록 5 · 명령 28 | ✅ | 모퉁이에서도 손짓 — 블록은 같고 명령이 늘어 ★★ |
| `fail_turn_left` | 반복 4번{ 앞으로(2); 손; 앞으로(2); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 5 · 명령 7) | 실패 `fell_void` (블록 5 · 명령 7) | ✅ | 왼쪽으로 돌면 섬 밖 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 8 풀이 **없음** ✅ · 전수(블록 ≤ 5): 최소 5 / 24 `반복 4번{ 앞으로(2); 손; 앞으로(2); 오른쪽 }` — par 최소 증명

- **설계 메모**: 모퉁이에서도 손짓하는 중첩 꼴(`corner_loop`)은 블록이 같고(5) 명령이 늘어 ★★

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s04.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s04",
  "mission_id": "robo_factory.m02",
  "kind": "normal",
  "title_key": "robo_factory.stage.s04.title",
  "briefing_key": "robo_factory.stage.s04.briefing",
  "success_key": "robo_factory.stage.s04.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_repeat"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      5,
      5
    ],
    "tiles": [
      ".....",
      ".###.",
      ".###.",
      ".###.",
      "....."
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        2,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        0,
        2
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        4,
        2
      ]
    },
    {
      "id": "coin_1",
      "type": "coin",
      "cell": [
        0,
        3
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        2,
        4
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        4
      ],
      "facing": "N"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on",
        "label_key": "robo_factory.stage.s04.goal.lamps"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 8
  },
  "starter_program": null,
  "par": {
    "blocks": 5,
    "commands": 24
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s04.hint.1",
      "highlight_cells": [
        [
          0,
          2
        ],
        [
          2,
          0
        ],
        [
          4,
          2
        ],
        [
          2,
          4
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s04.hint.2",
      "highlight_blocks": [
        "repeat_times",
        "turn_right"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s04.hint.3",
      "reveal_solution_prefix": 2
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 5,
        "commands_executed": 24
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              },
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              }
            ]
          }
        ]
      },
      "note": "한 변 = 두 칸·손·두 칸·돌기"
    },
    {
      "solution_id": "corner_loop",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 5,
        "commands_executed": 28
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 2
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 2
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              }
            ]
          }
        ]
      },
      "note": "모퉁이에서도 손짓 — 블록은 같고 명령이 늘어 ★★"
    },
    {
      "solution_id": "fail_turn_left",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              },
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n5",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "왼쪽으로 돌면 섬 밖"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 72
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.5 `robo_factory.s05` 로봇 생산 라인 / Robot Assembly Line — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m02` · 도(도·레·미) |
| 미션 이야기 | 원문 예시 「로봇 생산 라인을 작동시켜라」 — 줄의 첫 기계 = 출하 다리 스위치, 그다음 조립 로봇 다섯. 북쪽을 보고 서 있으니 먼저 돌고, 마지막엔 돌아서 다리를 건너 출하장으로 |
| 가르치는 개념 | 반복 앞뒤에 다른 블록(응용) |
| 새 블록 | — |
| 학습 목표 · level | `obj_repeat`, `obj_count` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 8 (par 6 + 2) |
| 보드 · 카메라 | 7×3 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 2], `N` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) — 칩 "로봇 모두 켜기" / "Turn on every robot" ∧ 도착(`reach`) [6, 0] |
| par | 블록 **6** · 명령 **16** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 16 / ★★ 블록 ≤ 8 / ★ 성공 |
| 실행 한도 | `max_commands` 50 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "라인을 켜고 출하장까지 가 줘!" / "생산 라인 가동! 출하 완료!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     0123456
z=0  ______G
z=1  ______=
z=2  ^sddddd
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `br_1` | `bridge` | [6, 1] | state `retracted` · orientation `"NS"` |
| `sw_1` | `switch` | [1, 2] | links `["br_1"]` |
| `dev_1` | `device` | [2, 2] | — |
| `dev_2` | `device` | [3, 2] | — |
| `dev_3` | `device` | [4, 2] | — |
| `dev_4` | `device` | [5, 2] | — |
| `dev_5` | `device` | [6, 2] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 처음 한 번, 여러 번, 마지막으로 나눠 봐. | 칸 [[1, 2]] 빛내기 |
| 2 | 줄의 첫 기계가 스위치야. 다리를 펴 줘! | 블록 `turn_right`, `repeat_times` 빛내기 |
| 3 | 처음 두 블록이야. 반복 다음엔? | 기준 해답 앞 2블록을 흐린 블록으로(≤ ⌊par/2⌋ = 3) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 오른쪽; 반복 6번{ 앞으로(1); 손 }; 왼쪽; 앞으로(2) | 성공 ★3 · 블록 6 · 명령 16 | 성공 · 블록 6 · 명령 16 | 성공 · 블록 6 · 명령 16 | ✅ | 돌기 → 스위치와 로봇 다섯(여섯 번) → 돌아서 다리 건너기 |
| `fail_skip_switch` | 오른쪽; 앞으로(1); 반복 5번{ 앞으로(1); 손 }; 왼쪽; 앞으로(2) | 실패 `fell_void` | 실패 `fell_void` (블록 7 · 명령 14) | 실패 `fell_void` (블록 7 · 명령 14) | ✅ | 스위치를 지나치면 다리가 없다 |
| `fail_count_over` | 오른쪽; 반복 7번{ 앞으로(1); 손 }; 왼쪽; 앞으로(2) | 실패 `fell_void` | 실패 `fell_void` (블록 6 · 명령 14) | 실패 `fell_void` (블록 6 · 명령 14) | ✅ | 일곱 번이면 줄 끝에서 떨어진다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 8 풀이 **없음** ✅ · 전수(블록 ≤ 6): 최소 6 / 16 `왼쪽; 반복 6번{ 뒤로(1); 손 }; 왼쪽; 뒤로(2)` — par 최소 증명

- **설계 메모**: v0.3 재설계(R-W2-1): v0.2(9×3 `>sddddd→G`)는 빈 칸 손짓이 경고뿐이라 `반복 7번{앞으로; 손}` 3블록이 스위치·로봇·컨베이어를 한 반복에 삼켜 '앞 · 반복 · 뒤'가 사라졌다(첫날 관찰). 이제 앞(돌기)·뒤(돌아서 다리)는 방향이 달라 반복에 흡수되지 않고, 스위치를 지나치면 다리가 없어 떨어진다(`fail_skip_switch`)

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s05.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s05",
  "mission_id": "robo_factory.m02",
  "kind": "normal",
  "title_key": "robo_factory.stage.s05.title",
  "briefing_key": "robo_factory.stage.s05.briefing",
  "success_key": "robo_factory.stage.s05.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_repeat",
      "robo_factory.obj_count"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      7,
      3
    ],
    "tiles": [
      "______G",
      "_______",
      "......."
    ]
  },
  "entities": [
    {
      "id": "br_1",
      "type": "bridge",
      "cell": [
        6,
        1
      ],
      "state": "retracted",
      "params": {
        "orientation": "NS"
      }
    },
    {
      "id": "sw_1",
      "type": "switch",
      "cell": [
        1,
        2
      ],
      "params": {
        "links": [
          "br_1"
        ]
      }
    },
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        2,
        2
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        3,
        2
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        4,
        2
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        5,
        2
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        6,
        2
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        2
      ],
      "facing": "N"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on",
        "label_key": "robo_factory.stage.s05.goal.robots"
      },
      {
        "type": "reach",
        "cell": [
          6,
          0
        ]
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 8
  },
  "starter_program": null,
  "par": {
    "blocks": 6,
    "commands": 16
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s05.hint.1",
      "highlight_cells": [
        [
          1,
          2
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s05.hint.2",
      "highlight_blocks": [
        "turn_right",
        "repeat_times"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s05.hint.3",
      "reveal_solution_prefix": 2
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 6,
        "commands_executed": 16
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "turn_right"
          },
          {
            "node_id": "n2",
            "block_id": "repeat_times",
            "params": {
              "count": 6
            },
            "body": [
              {
                "node_id": "n3",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n4",
                "block_id": "interact"
              }
            ]
          },
          {
            "node_id": "n5",
            "block_id": "turn_left"
          },
          {
            "node_id": "n6",
            "block_id": "move_forward",
            "params": {
              "steps": 2
            }
          }
        ]
      },
      "note": "돌기 → 스위치와 로봇 다섯(여섯 번) → 돌아서 다리 건너기"
    },
    {
      "solution_id": "fail_skip_switch",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "turn_right"
          },
          {
            "node_id": "n2",
            "block_id": "move_forward",
            "params": {
              "steps": 1
            }
          },
          {
            "node_id": "n3",
            "block_id": "repeat_times",
            "params": {
              "count": 5
            },
            "body": [
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n5",
                "block_id": "interact"
              }
            ]
          },
          {
            "node_id": "n6",
            "block_id": "turn_left"
          },
          {
            "node_id": "n7",
            "block_id": "move_forward",
            "params": {
              "steps": 2
            }
          }
        ]
      },
      "note": "스위치를 지나치면 다리가 없다"
    },
    {
      "solution_id": "fail_count_over",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "turn_right"
          },
          {
            "node_id": "n2",
            "block_id": "repeat_times",
            "params": {
              "count": 7
            },
            "body": [
              {
                "node_id": "n3",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n4",
                "block_id": "interact"
              }
            ]
          },
          {
            "node_id": "n5",
            "block_id": "turn_left"
          },
          {
            "node_id": "n6",
            "block_id": "move_forward",
            "params": {
              "steps": 2
            }
          }
        ]
      },
      "note": "일곱 번이면 줄 끝에서 떨어진다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 50
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.6 `robo_factory.s06` 창고 선반 정리 / Shelf Sweep — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m03` · 오토 |
| 미션 이야기 | 선반 세 줄(기둥 사이가 빈칸)에 상자 장치가 셋씩. 오토: "한 줄 하는 법을 반복하고, 그걸 또 반복!" |
| 가르치는 개념 | 중첩 반복 도입 |
| 새 블록 | (중첩) |
| 학습 목표 · level | `obj_nested` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 10 (par 8 + 2) |
| 보드 · 카메라 | 7×4 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 3], `N` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) — 칩 "선반 상자 모두 켜기" / "Turn on every shelf box" |
| par | 블록 **8** · 명령 **39** → ★★★ 블록 ≤ 8 ∧ 명령 ≤ 39 / ★★ 블록 ≤ 10 / ★ 성공 |
| 실행 한도 | `max_commands` 117 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "한 줄 하는 법을 또 반복!" / "선반 세 줄 정리 끝! 반복의 반복!" |
| 새 블록 카드 | "반복 안에 반복도 넣을 수 있어!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     0123456
z=0  d_d_d__
z=1  d_d_d__
z=2  d_d_d__
z=3  ^......
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [0, 0] | — |
| `dev_2` | `device` | [2, 0] | — |
| `dev_3` | `device` | [4, 0] | — |
| `dev_4` | `device` | [0, 1] | — |
| `dev_5` | `device` | [2, 1] | — |
| `dev_6` | `device` | [4, 1] | — |
| `dev_7` | `device` | [0, 2] | — |
| `dev_8` | `device` | [2, 2] | — |
| `dev_9` | `device` | [4, 2] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 한 줄을 위로 가며 켜는 반복부터 만들어 봐. | 칸 [[0, 2], [0, 1], [0, 0]] 빛내기 |
| 2 | 한 줄이 끝나면 뒷걸음으로 내려와 옆 줄로. | 블록 `repeat_times`, `move_backward` 빛내기 |
| 3 | 처음 세 블록이야. 바깥 반복 안에 또 무엇이? | 기준 해답 앞 3블록을 흐린 블록으로(≤ ⌊par/2⌋ = 4) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 3번{ 반복 3번{ 앞으로(1); 손 }; 뒤로(3); 오른쪽; 앞으로(2); 왼쪽 } | 성공 ★3 · 블록 8 · 명령 39 | 성공 · 블록 8 · 명령 39 | 성공 · 블록 8 · 명령 39 | ✅ | 한 줄 반복을 또 반복 — 뒷걸음으로 내려와 옆 줄로 |
| `fail_no_return` | 반복 3번{ 반복 3번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 7 · 명령 8) | 실패 `fell_void` (블록 7 · 명령 8) | ✅ | 내려오지 않으면 선반 사이 틈으로 떨어진다 |
| `fail_inner_count` | 반복 3번{ 반복 4번{ 앞으로(1); 손 }; 뒤로(3); 오른쪽; 앞으로(2); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 8 · 명령 7) | 실패 `fell_void` (블록 8 · 명령 7) | ✅ | 안쪽 횟수가 넘치면 선반 끝에서 떨어진다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 10 풀이 **없음** ✅ · 전수(블록 ≤ 8): 최소 8 / 39 `반복 3번{ 앞으로(3); 반복 3번{ 손; 뒤로(1) }; 왼쪽; 뒤로(2); 오른쪽 }` — par 최소 증명 · 중첩 없이: 블록 ≤ 10 풀이 **없음** ✅(중첩 필수)

- **설계 메모**: v0.3 재설계(R-W2-2): v0.2(4×4 장치 덩어리)는 경계 있는 탐색이 **7블록 나선 풀이**(`앞으로; 반복 4번{앞으로; 반복 3번{왼쪽; 뒤로; 손}}`)와 **중첩 없는 10블록 풀이**를 찾았다 — par가 틀리고 중첩이 꼭 필요하지 않았다. 이제 줄 사이가 빈칸이라 아래 통로로만 오갈 수 있고, 중첩 없이 블록 ≤ 10 풀이 없음(5.3절). 바깥 반복의 마지막 바퀴도 옆으로 비켜 서므로 아래 통로를 두 칸 더 둔다. `move_backward`(W1) 복습

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s06.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s06",
  "mission_id": "robo_factory.m03",
  "kind": "normal",
  "title_key": "robo_factory.stage.s06.title",
  "briefing_key": "robo_factory.stage.s06.briefing",
  "success_key": "robo_factory.stage.s06.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_nested"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      7,
      4
    ],
    "tiles": [
      "._._.__",
      "._._.__",
      "._._.__",
      "......."
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        0,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        0
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        4,
        0
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        0,
        1
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        2,
        1
      ]
    },
    {
      "id": "dev_6",
      "type": "device",
      "cell": [
        4,
        1
      ]
    },
    {
      "id": "dev_7",
      "type": "device",
      "cell": [
        0,
        2
      ]
    },
    {
      "id": "dev_8",
      "type": "device",
      "cell": [
        2,
        2
      ]
    },
    {
      "id": "dev_9",
      "type": "device",
      "cell": [
        4,
        2
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        3
      ],
      "facing": "N"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on",
        "label_key": "robo_factory.stage.s06.goal.shelves"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 10
  },
  "starter_program": null,
  "par": {
    "blocks": 8,
    "commands": 39
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s06.hint.1",
      "highlight_cells": [
        [
          0,
          2
        ],
        [
          0,
          1
        ],
        [
          0,
          0
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s06.hint.2",
      "highlight_blocks": [
        "repeat_times",
        "move_backward"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s06.hint.3",
      "reveal_solution_prefix": 3
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 8,
        "commands_executed": 39
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 9,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 3
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "move_backward",
                "params": {
                  "steps": 3
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_right"
              },
              {
                "node_id": "n7",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n8",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "한 줄 반복을 또 반복 — 뒷걸음으로 내려와 옆 줄로"
    },
    {
      "solution_id": "fail_no_return",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 3
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "내려오지 않으면 선반 사이 틈으로 떨어진다"
    },
    {
      "solution_id": "fail_inner_count",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 9,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 3
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 4
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "move_backward",
                "params": {
                  "steps": 3
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_right"
              },
              {
                "node_id": "n7",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n8",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "안쪽 횟수가 넘치면 선반 끝에서 떨어진다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 117
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.7 `robo_factory.s07` 충전소 네 줄 / Four Charging Rows — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m03` · 오토 |
| 미션 이야기 | 충전기 네 줄, 줄마다 두 대. 도·레·미를 차례로 충전해 주자 |
| 가르치는 개념 | 중첩 반복 연습 |
| 새 블록 | — |
| 학습 목표 · level | `obj_nested` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times` |
| `max_blocks` | 10 (par 8 + 2) |
| 보드 · 카메라 | 9×3 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 2], `N` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) — 칩 "충전기 모두 켜기" / "Turn on every charger" |
| par | 블록 **8** · 명령 **40** → ★★★ 블록 ≤ 8 ∧ 명령 ≤ 40 / ★★ 블록 ≤ 10 / ★ 성공 |
| 실행 한도 | `max_commands` 120 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "충전기 네 줄, 줄마다 두 대!" / "도·레·미 모두 충전 완료!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     012345678
z=0  d_d_d_d__
z=1  d_d_d_d__
z=2  ^........
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [0, 0] | — |
| `dev_2` | `device` | [2, 0] | — |
| `dev_3` | `device` | [4, 0] | — |
| `dev_4` | `device` | [6, 0] | — |
| `dev_5` | `device` | [0, 1] | — |
| `dev_6` | `device` | [2, 1] | — |
| `dev_7` | `device` | [4, 1] | — |
| `dev_8` | `device` | [6, 1] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 선반 정리 때와 무엇이 같고 무엇이 달라? | 칸 [[0, 1], [0, 0]] 빛내기 |
| 2 | 안쪽 횟수와 바깥 횟수를 따로 세어 봐. | 블록 `repeat_times`, `move_backward` 빛내기 |
| 3 | 처음 두 블록이야. 안쪽 반복 안에는? | 기준 해답 앞 2블록을 흐린 블록으로(≤ ⌊par/2⌋ = 4) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 반복 4번{ 반복 2번{ 앞으로(1); 손 }; 뒤로(2); 오른쪽; 앞으로(2); 왼쪽 } | 성공 ★3 · 블록 8 · 명령 40 | 성공 · 블록 8 · 명령 40 | 성공 · 블록 8 · 명령 40 | ✅ | s06과 같은 꼴 — 안쪽 2번, 바깥 4번 |
| `outer_only` | 반복 4번{ 앞으로(1); 손; 앞으로(1); 손; 뒤로(2); 오른쪽; 앞으로(2); 왼쪽 } | 성공 ★2 · 블록 9 · 명령 40 | 성공 · 블록 9 · 명령 40 | 성공 · 블록 9 · 명령 40 | ✅ | 바깥 반복 하나 — 블록 9, ★★ |
| `fail_counts_swapped` | 반복 2번{ 반복 4번{ 앞으로(1); 손 }; 뒤로(2); 오른쪽; 앞으로(2); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 8 · 명령 5) | 실패 `fell_void` (블록 8 · 명령 5) | ✅ | 횟수를 바꿔 넣으면 충전기 줄 끝에서 떨어진다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 10 풀이 **없음** ✅ · 전수(블록 ≤ 8): 최소 8 / 40 `반복 4번{ 앞으로(2); 반복 2번{ 손; 뒤로(1) }; 왼쪽; 뒤로(2); 오른쪽 }` — par 최소 증명 · 중첩 없이: 블록 ≤ 10 최소 9 / 40 `반복 4번{ 앞으로(1); 손; 앞으로(1); 손; 뒤로(2); 왼쪽; 뒤로(2); 오른쪽 }`

- **설계 메모**: v0.3 재설계(R-W2-2와 같은 까닭 — v0.2 5×3 덩어리는 6블록 풀이). 바깥 반복 하나만 쓴 풀이(9블록 — `outer_only`)는 `max_blocks` 10 안에 들어와 ★★(연습 스테이지 — QD-7 여유). 중첩이 꼭 필요한 곳은 s06

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s07.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s07",
  "mission_id": "robo_factory.m03",
  "kind": "normal",
  "title_key": "robo_factory.stage.s07.title",
  "briefing_key": "robo_factory.stage.s07.briefing",
  "success_key": "robo_factory.stage.s07.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_nested"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      9,
      3
    ],
    "tiles": [
      "._._._.__",
      "._._._.__",
      "........."
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        0,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        0
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        4,
        0
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        6,
        0
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        0,
        1
      ]
    },
    {
      "id": "dev_6",
      "type": "device",
      "cell": [
        2,
        1
      ]
    },
    {
      "id": "dev_7",
      "type": "device",
      "cell": [
        4,
        1
      ]
    },
    {
      "id": "dev_8",
      "type": "device",
      "cell": [
        6,
        1
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        2
      ],
      "facing": "N"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on",
        "label_key": "robo_factory.stage.s07.goal.chargers"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times"
    ],
    "max_blocks": 10
  },
  "starter_program": null,
  "par": {
    "blocks": 8,
    "commands": 40
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s07.hint.1",
      "highlight_cells": [
        [
          0,
          1
        ],
        [
          0,
          0
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s07.hint.2",
      "highlight_blocks": [
        "repeat_times",
        "move_backward"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s07.hint.3",
      "reveal_solution_prefix": 2
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 8,
        "commands_executed": 40
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 9,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 2
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "move_backward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_right"
              },
              {
                "node_id": "n7",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n8",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "s06과 같은 꼴 — 안쪽 2번, 바깥 4번"
    },
    {
      "solution_id": "outer_only",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 9,
        "commands_executed": 40
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              },
              {
                "node_id": "n4",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n5",
                "block_id": "interact"
              },
              {
                "node_id": "n6",
                "block_id": "move_backward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              },
              {
                "node_id": "n8",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n9",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "바깥 반복 하나 — 블록 9, ★★"
    },
    {
      "solution_id": "fail_counts_swapped",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 9,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 2
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 4
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "move_backward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_right"
              },
              {
                "node_id": "n7",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n8",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "횟수를 바꿔 넣으면 충전기 줄 끝에서 떨어진다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 120
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.8 `robo_factory.s08` 끝없는 계단 라인 / Never-Ending Stairs — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m04` · 도(도·레·미) |
| 미션 이야기 | 장치가 계단을 따라 여섯 대, 마지막 계단 아래는 낭떠러지. 도: "끝까지, 끝까지!" — 세지 않아도 되고, 넘쳐 떨어질 걱정도 없는 반복 |
| 가르치는 개념 | `계속 반복` 도입 — 목표를 이루면 멈춘다 |
| 새 블록 | `repeat_forever` |
| 학습 목표 · level | `obj_forever` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times`, `repeat_forever` |
| `max_blocks` | 8 (par 6 + 2) |
| 보드 · 카메라 | 7×6 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 0], `E` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) |
| par | 블록 **6** · 명령 **27** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 27 / ★★ 블록 ≤ 8 / ★ 성공 |
| 실행 한도 | `max_commands` 81 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "끝까지, 끝까지, 끝까지!" / "끝에서 딱 멈췄어! 세지 않아도 돼." |
| 새 블록 카드 | "'계속 반복' — 목표를 이루면 저절로 멈춰!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     0123456
z=0  >d_____
z=1  _.d____
z=2  __.d___
z=3  ___cd__
z=4  ____.d_
z=5  _____.d
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [1, 0] | — |
| `dev_2` | `device` | [2, 1] | — |
| `dev_3` | `device` | [3, 2] | — |
| `coin_1` | `coin` | [3, 3] | — |
| `dev_4` | `device` | [4, 3] | — |
| `dev_5` | `device` | [5, 4] | — |
| `dev_6` | `device` | [6, 5] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 계단 하나에서 하는 일을 블록으로 만들어 봐. | 칸 [[1, 0], [1, 1], [2, 1]] 빛내기 |
| 2 | '계속 반복'은 장치를 다 켜는 순간 멈춰. | 블록 `repeat_forever` 빛내기 |
| 3 | 처음 세 블록이야. 계단 내려가기는? | 기준 해답 앞 3블록을 흐린 블록으로(≤ ⌊par/2⌋ = 3) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 계속{ 앞으로(1); 손; 오른쪽; 앞으로(1); 왼쪽 } | 성공 ★3 · 블록 6 · 명령 27 | 성공 · 블록 6 · 명령 27 | 성공 · 블록 6 · 명령 27 | ✅ | 계속 반복 — 마지막 장치를 켜는 순간 멈춘다 |
| `times_rotated` | 앞으로(1); 손; 반복 5번{ 오른쪽; 앞으로(1); 왼쪽; 앞으로(1); 손 } | 성공 ★2 · 블록 8 · 명령 27 | 성공 · 블록 8 · 명령 27 | 성공 · 블록 8 · 명령 27 | ✅ | N번 반복으로도 되지만 첫 장치를 따로 — 블록 8, ★★ |
| `fail_times_overrun` | 반복 6번{ 앞으로(1); 손; 오른쪽; 앞으로(1); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 6 · 명령 29) | 실패 `fell_void` (블록 6 · 명령 29) | ✅ | 여섯 번째 반복의 나머지가 계단 아래로 — N번 반복은 끝까지 돈다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 8 풀이 **없음** ✅ · 전수(블록 ≤ 6): 최소 6 / 27 `계속{ 앞으로(1); 손; 왼쪽; 뒤로(1); 오른쪽 }` — par 최소 증명 · `계속 반복` 없이: 블록 ≤ 8 최소 8 / 27 `앞으로(1); 손; 반복 5번{ 왼쪽; 뒤로(1); 오른쪽; 앞으로(1); 손 }`

- **설계 메모**: v0.3 재설계(R-W2-3, Q-W2-01 해소 · Q-P5-10 s09 par 간격): v0.2(12×3 한 줄)는 `반복 11번`과 블록 수가 같아 `계속 반복`의 쓸모가 없었다. 계단 몸체(앞으로·손·오른쪽·앞으로·왼쪽)는 마지막 장치 뒤에 '내려가기'가 남아 `N번 반복`은 마지막 바퀴에 떨어진다(`fail_times_overrun`) — `계속 반복`은 마지막 손에서 멈춘다(블록 6). `N번 반복`으로는 첫 장치를 따로 떼어야 해 블록 8(`times_rotated` — ★★, 탐색 최소). par 6 → s09(par 7)와 1.17배(§5.5 규칙 ①)

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s08.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s08",
  "mission_id": "robo_factory.m04",
  "kind": "normal",
  "title_key": "robo_factory.stage.s08.title",
  "briefing_key": "robo_factory.stage.s08.briefing",
  "success_key": "robo_factory.stage.s08.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_forever"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      7,
      6
    ],
    "tiles": [
      ".._____",
      "_..____",
      "__..___",
      "___..__",
      "____.._",
      "_____.."
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        1,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        1
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        3,
        2
      ]
    },
    {
      "id": "coin_1",
      "type": "coin",
      "cell": [
        3,
        3
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        4,
        3
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        5,
        4
      ]
    },
    {
      "id": "dev_6",
      "type": "device",
      "cell": [
        6,
        5
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        0
      ],
      "facing": "E"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times",
      "repeat_forever"
    ],
    "max_blocks": 8
  },
  "starter_program": null,
  "par": {
    "blocks": 6,
    "commands": 27
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s08.hint.1",
      "highlight_cells": [
        [
          1,
          0
        ],
        [
          1,
          1
        ],
        [
          2,
          1
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s08.hint.2",
      "highlight_blocks": [
        "repeat_forever"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s08.hint.3",
      "reveal_solution_prefix": 3
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 6,
        "commands_executed": 27
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              },
              {
                "node_id": "n4",
                "block_id": "turn_right"
              },
              {
                "node_id": "n5",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "계속 반복 — 마지막 장치를 켜는 순간 멈춘다"
    },
    {
      "solution_id": "times_rotated",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 8,
        "commands_executed": 27
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 9,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "move_forward",
            "params": {
              "steps": 1
            }
          },
          {
            "node_id": "n2",
            "block_id": "interact"
          },
          {
            "node_id": "n3",
            "block_id": "repeat_times",
            "params": {
              "count": 5
            },
            "body": [
              {
                "node_id": "n4",
                "block_id": "turn_right"
              },
              {
                "node_id": "n5",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_left"
              },
              {
                "node_id": "n7",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n8",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "N번 반복으로도 되지만 첫 장치를 따로 — 블록 8, ★★"
    },
    {
      "solution_id": "fail_times_overrun",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 6
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              },
              {
                "node_id": "n4",
                "block_id": "turn_right"
              },
              {
                "node_id": "n5",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n6",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "여섯 번째 반복의 나머지가 계단 아래로 — N번 반복은 끝까지 돈다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 81
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.9 `robo_factory.s09` 블록이 모자라! / Short on Blocks — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m04` · 도(도·레·미) |
| 미션 이야기 | 원문 예시 「제한된 블록으로 공장을 정상화하라」 — 위아래 두 줄 라인(4+4대)을 블록 9개 안에 |
| 가르치는 개념 | 제한된 블록으로 정상화(최적화) |
| 새 블록 | — |
| 학습 목표 · level | `obj_optimize`, `obj_nested` · L2 · concepts ['loops'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times`, `repeat_forever` |
| `max_blocks` | 9 (par 7 + 2) |
| 보드 · 카메라 | 5×3 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 0], `E` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) |
| par | 블록 **7** · 명령 **20** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 20 / ★★ 블록 ≤ 9 / ★ 성공 |
| 실행 한도 | `max_commands` 60 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "두 줄 라인을 블록 아홉 개 안에!" / "블록을 아껴서 해냈어! 바람길도 반짝!" |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     01234
z=0  >dddd
z=1  .___.
z=2  dddd.
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [1, 0] | — |
| `dev_2` | `device` | [2, 0] | — |
| `dev_3` | `device` | [3, 0] | — |
| `dev_4` | `device` | [4, 0] | — |
| `dev_5` | `device` | [0, 2] | — |
| `dev_6` | `device` | [1, 2] | — |
| `dev_7` | `device` | [2, 2] | — |
| `dev_8` | `device` | [3, 2] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 위 줄과 아래 줄에서 하는 일이 같지 않아? | 칸 [[1, 0], [2, 0], [3, 0], [4, 0]] 빛내기 |
| 2 | 한 줄과 U자 돌기를 묶어서 되풀이해 봐. | 블록 `repeat_forever`, `repeat_times` 빛내기 |
| 3 | 처음 세 블록이야. U자 돌기는? | 기준 해답 앞 3블록을 흐린 블록으로(≤ ⌊par/2⌋ = 3) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 계속{ 반복 4번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2); 오른쪽 } | 성공 ★3 · 블록 7 · 명령 20 | 성공 · 블록 7 · 명령 20 | 성공 · 블록 7 · 명령 20 | ✅ | 한 줄 + U자 돌기를 계속 — 마지막 장치에서 멈춤 |
| `nested_times` | 반복 2번{ 반복 4번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2); 오른쪽 } | 성공 ★2 · 블록 7 · 명령 24 | 성공 · 블록 7 · 명령 24 | 성공 · 블록 7 · 명령 24 | ✅ | N번 반복 2번 — 블록 7, 마지막 돌기만큼 명령이 늘어 ★★ |
| `two_loops` | 반복 4번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2); 오른쪽; 반복 4번{ 앞으로(1); 손 } | 성공 ★2 · 블록 9 · 명령 20 | 성공 · 블록 9 · 명령 20 | 성공 · 블록 9 · 명령 20 | ✅ | 중첩 없이 반복 둘 — 블록 9, ★★ |
| `fail_no_uturn` | 계속{ 반복 4번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2) } | 실패 `fell_void` | 실패 `fell_void` (블록 6 · 명령 12) | 실패 `fell_void` (블록 6 · 명령 12) | ✅ | 한 번만 돌면 아래 줄 끝에서 떨어진다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 9 풀이 **없음** ✅ · 전수(블록 ≤ 7): 최소 7 / 20 `계속{ 반복 4번{ 앞으로(1); 손 }; 왼쪽; 뒤로(2); 왼쪽 }` — par 최소 증명 · 중첩 없이: 블록 ≤ 9 최소 9 / 20 `반복 4번{ 앞으로(1); 손 }; 왼쪽; 뒤로(2); 왼쪽; 반복 4번{ 앞으로(1); 손 }` · `계속 반복` 없이: 블록 ≤ 9 최소 7 / 24 `반복 2번{ 왼쪽; 뒤로(2); 왼쪽; 반복 4번{ 손; 뒤로(1) } }`

- **설계 메모**: **W3 해금 스테이지**(GAME_DESIGN §7.1). v0.3: 팔레트에 `계속 반복`이 있어 par = 계속{반복 4번{…}; U자 돌기}(7 · 20) — v0.2 par(N번 반복 2번, 7 · 24)는 사전식 최소가 아니었다(첫날 관찰) → 그 풀이는 ★★. 중첩 없이(반복 둘) 9블록도 ★★ — '제한된 블록'의 뜻은 별로 남는다

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s09.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s09",
  "mission_id": "robo_factory.m04",
  "kind": "normal",
  "title_key": "robo_factory.stage.s09.title",
  "briefing_key": "robo_factory.stage.s09.briefing",
  "success_key": "robo_factory.stage.s09.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_optimize",
      "robo_factory.obj_nested"
    ],
    "concepts": [
      "loops"
    ],
    "level": 2
  },
  "board": {
    "size": [
      5,
      3
    ],
    "tiles": [
      ".....",
      ".___.",
      "....."
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        1,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        0
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        3,
        0
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        4,
        0
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        0,
        2
      ]
    },
    {
      "id": "dev_6",
      "type": "device",
      "cell": [
        1,
        2
      ]
    },
    {
      "id": "dev_7",
      "type": "device",
      "cell": [
        2,
        2
      ]
    },
    {
      "id": "dev_8",
      "type": "device",
      "cell": [
        3,
        2
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        0
      ],
      "facing": "E"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times",
      "repeat_forever"
    ],
    "max_blocks": 9
  },
  "starter_program": null,
  "par": {
    "blocks": 7,
    "commands": 20
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s09.hint.1",
      "highlight_cells": [
        [
          1,
          0
        ],
        [
          2,
          0
        ],
        [
          3,
          0
        ],
        [
          4,
          0
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s09.hint.2",
      "highlight_blocks": [
        "repeat_forever",
        "repeat_times"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s09.hint.3",
      "reveal_solution_prefix": 3
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 7,
        "commands_executed": 20
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 4
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              }
            ]
          }
        ]
      },
      "note": "한 줄 + U자 돌기를 계속 — 마지막 장치에서 멈춤"
    },
    {
      "solution_id": "nested_times",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 7,
        "commands_executed": 24
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 2
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 4
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              }
            ]
          }
        ]
      },
      "note": "N번 반복 2번 — 블록 7, 마지막 돌기만큼 명령이 늘어 ★★"
    },
    {
      "solution_id": "two_loops",
      "expect": {
        "success": true,
        "stars": 2,
        "blocks_used": 9,
        "commands_executed": 20
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n3",
                "block_id": "interact"
              }
            ]
          },
          {
            "node_id": "n4",
            "block_id": "turn_right"
          },
          {
            "node_id": "n5",
            "block_id": "move_forward",
            "params": {
              "steps": 2
            }
          },
          {
            "node_id": "n6",
            "block_id": "turn_right"
          },
          {
            "node_id": "n7",
            "block_id": "repeat_times",
            "params": {
              "count": 4
            },
            "body": [
              {
                "node_id": "n8",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n9",
                "block_id": "interact"
              }
            ]
          }
        ]
      },
      "note": "중첩 없이 반복 둘 — 블록 9, ★★"
    },
    {
      "solution_id": "fail_no_uturn",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 4
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              }
            ]
          }
        ]
      },
      "note": "한 번만 돌면 아래 줄 끝에서 떨어진다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 60
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null
}
```
</details>

### 4.10 `robo_factory.s10` 오토의 시험 / Otto's Challenge — **도전(L5)**

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `robo_factory.m05` · 오토 |
| 미션 이야기 | 공장 전체 네 줄(5대씩)을 블록 14개 안에. 줄 끝마다 아래로 실어 가는 컨베이어. "`N번 반복` 두 번으로 감싸면 마지막에 떨어진다? 그럼…" |
| 가르치는 개념 | L5 최적화된 명령 작성 — 계속 반복 + 중첩 |
| 새 블록 | — |
| 학습 목표 · level | `obj_challenge`, `obj_forever`, `obj_optimize` · L5 · concepts ['loops', 'problem_solving'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact`, `repeat_times`, `repeat_forever` |
| `max_blocks` | 14 (par 13 + 1 — 도전) |
| 보드 · 카메라 | 6×7 · `iso_default` · 높이 모두 0 |
| 시작 | [0, 0], `E` |
| 목표 (`on_program_end`) | 장치 모두 켜기(`activate_all device`) |
| par | 블록 **13** · 명령 **49** → ★★★ 블록 ≤ 13 ∧ 명령 ≤ 49 / ★★ 블록 ≤ 15 / ★ 성공 |
| 실행 한도 | `max_commands` 147 (= max(50, 3 × par.commands) — CODING_ENGINE §7.1 권고) |
| 브리핑 / 성공 말풍선 | "공장 네 줄을 블록 열네 개로!" / "하나-둘! 공장이 다 돌아간다!" |
| 보상 | 도전 — 첫 성공 코인 30 · XP 50, 새 별당 10 · 10 |

보드(`^>v<` 시작 방향, `d` 장치, `s` 스위치, `=` 다리(빈칸 위), `c` 코인, `→↑←↓` 컨베이어, `#` 기계 상자 벽, `_` 빈칸, `G` 목표 칸):

```text
     012345
z=0  >ddddd
z=1  _____↓
z=2  ddddd.
z=3  ↓_____
z=4  .ddddd
z=5  _____↓
z=6  ddddd.
```

| id | type | cell | 상태 · params |
|---|---|---|---|
| `dev_1` | `device` | [1, 0] | — |
| `dev_2` | `device` | [2, 0] | — |
| `dev_3` | `device` | [3, 0] | — |
| `dev_4` | `device` | [4, 0] | — |
| `dev_5` | `device` | [5, 0] | — |
| `conv_1` | `conveyor` | [5, 1] | dir `"S"` |
| `dev_6` | `device` | [0, 2] | — |
| `dev_7` | `device` | [1, 2] | — |
| `dev_8` | `device` | [2, 2] | — |
| `dev_9` | `device` | [3, 2] | — |
| `dev_10` | `device` | [4, 2] | — |
| `conv_2` | `conveyor` | [0, 3] | dir `"S"` |
| `dev_11` | `device` | [1, 4] | — |
| `dev_12` | `device` | [2, 4] | — |
| `dev_13` | `device` | [3, 4] | — |
| `dev_14` | `device` | [4, 4] | — |
| `dev_15` | `device` | [5, 4] | — |
| `conv_3` | `conveyor` | [5, 5] | dir `"S"` |
| `dev_16` | `device` | [0, 6] | — |
| `dev_17` | `device` | [1, 6] | — |
| `dev_18` | `device` | [2, 6] | — |
| `dev_19` | `device` | [3, 6] | — |
| `dev_20` | `device` | [4, 6] | — |

힌트 3단계:

| 단계 | 문장(ko) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 컨베이어를 봐. 한 칸만 걸어도 한 칸 더 실어 줘. | 칸 [[5, 1], [0, 3], [5, 5]] 빛내기 |
| 2 | 몇 번 왕복할지 세지 말고 '계속 반복'! | 블록 `repeat_forever` 빛내기 |
| 3 | 처음 네 블록이야. 두 줄 왕복을 만들어 봐. | 기준 해답 앞 4블록을 흐린 블록으로(≤ ⌊par/2⌋ = 6) |

기준 해답(`reference_solutions`) — 기준선(Python) · 제품 엔진:

| solution_id | 프로그램 | 기대(`expect`) | 기준선 | 제품 엔진 | 일치 | 메모 |
|---|---|---|---|---|---|---|
| `par` | 계속{ 반복 5번{ 앞으로(1); 손 }; 오른쪽; 앞으로(1); 오른쪽; 반복 5번{ 앞으로(1); 손 }; 왼쪽; 앞으로(1); 왼쪽 } | 성공 ★3 · 블록 13 · 명령 49 | 성공 · 블록 13 · 명령 49 | 성공 · 블록 13 · 명령 49 | ✅ | 두 줄 왕복을 계속 — 컨베이어가 한 칸 더 실어 준다 |
| `backward_rows` | 계속{ 반복 5번{ 앞으로(1); 손 }; 오른쪽; 앞으로(1); 왼쪽; 반복 5번{ 뒤로(1); 손 }; 오른쪽; 앞으로(1); 왼쪽 } | 성공 ★3 · 블록 13 · 명령 49 | 성공 · 블록 13 · 명령 49 | 성공 · 블록 13 · 명령 49 | ✅ | 뒷걸음 줄 — 내려가는 길이 늘 같다(블록·명령 같음) |
| `fail_repeat_twice` | 반복 2번{ 반복 5번{ 앞으로(1); 손 }; 오른쪽; 앞으로(1); 오른쪽; 반복 5번{ 앞으로(1); 손 }; 왼쪽; 앞으로(1); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 13 · 명령 51) | 실패 `fell_void` (블록 13 · 명령 51) | ✅ | N번 반복 2번 — 마지막 줄 뒤 내려가기가 섬 밖 |
| `fail_two_steps` | 계속{ 반복 5번{ 앞으로(1); 손 }; 오른쪽; 앞으로(2); 오른쪽; 반복 5번{ 앞으로(1); 손 }; 왼쪽; 앞으로(2); 왼쪽 } | 실패 `fell_void` | 실패 `fell_void` (블록 13 · 명령 13) | 실패 `fell_void` (블록 13 · 명령 13) | ✅ | 컨베이어가 실어 준 뒤 한 칸 더 — 떨어진다 |

탐색(5.3절 범위): 순서 블록만(반복 없음): 블록 ≤ 14 풀이 **없음** ✅ · 전수(블록 ≤ 8): 없음 — 블록 ≤ 8 풀이 없음 · `계속 반복` 없이: 블록 ≤ 8 풀이 없음 — 단 `max_blocks` 14까지는 시험 범위 밖(필수라고 주장하지 않음)

- **설계 메모**: v0.3: 내려가는 자리 셋에 컨베이어(켜짐, 남쪽)를 둔다 — 공장섬의 컨베이어를 퍼즐에서 처음 쓰는 곳(한 칸만 걸으면 한 칸 더 실어 줌, `앞으로(2)`면 실려 간 뒤 한 칸 더 가 떨어짐 — `fail_two_steps`). `N번 반복 2번`으로 감싸면 마지막 줄 뒤 내려가기가 섬 밖(`fail_repeat_twice`). 뒷걸음 줄 풀이(`backward_rows`)도 같은 비용

<details><summary>스테이지 JSON 전체 (<code>modules/robo_factory/stages/s10.json</code>)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "robo_factory.s10",
  "mission_id": "robo_factory.m05",
  "kind": "challenge",
  "title_key": "robo_factory.stage.s10.title",
  "briefing_key": "robo_factory.stage.s10.briefing",
  "success_key": "robo_factory.stage.s10.success",
  "learning": {
    "objectives": [
      "robo_factory.obj_challenge",
      "robo_factory.obj_forever",
      "robo_factory.obj_optimize"
    ],
    "concepts": [
      "loops",
      "problem_solving"
    ],
    "level": 5
  },
  "board": {
    "size": [
      6,
      7
    ],
    "tiles": [
      "......",
      "_____.",
      "......",
      "._____",
      "......",
      "_____.",
      "......"
    ]
  },
  "entities": [
    {
      "id": "dev_1",
      "type": "device",
      "cell": [
        1,
        0
      ]
    },
    {
      "id": "dev_2",
      "type": "device",
      "cell": [
        2,
        0
      ]
    },
    {
      "id": "dev_3",
      "type": "device",
      "cell": [
        3,
        0
      ]
    },
    {
      "id": "dev_4",
      "type": "device",
      "cell": [
        4,
        0
      ]
    },
    {
      "id": "dev_5",
      "type": "device",
      "cell": [
        5,
        0
      ]
    },
    {
      "id": "conv_1",
      "type": "conveyor",
      "cell": [
        5,
        1
      ],
      "params": {
        "dir": "S"
      }
    },
    {
      "id": "dev_6",
      "type": "device",
      "cell": [
        0,
        2
      ]
    },
    {
      "id": "dev_7",
      "type": "device",
      "cell": [
        1,
        2
      ]
    },
    {
      "id": "dev_8",
      "type": "device",
      "cell": [
        2,
        2
      ]
    },
    {
      "id": "dev_9",
      "type": "device",
      "cell": [
        3,
        2
      ]
    },
    {
      "id": "dev_10",
      "type": "device",
      "cell": [
        4,
        2
      ]
    },
    {
      "id": "conv_2",
      "type": "conveyor",
      "cell": [
        0,
        3
      ],
      "params": {
        "dir": "S"
      }
    },
    {
      "id": "dev_11",
      "type": "device",
      "cell": [
        1,
        4
      ]
    },
    {
      "id": "dev_12",
      "type": "device",
      "cell": [
        2,
        4
      ]
    },
    {
      "id": "dev_13",
      "type": "device",
      "cell": [
        3,
        4
      ]
    },
    {
      "id": "dev_14",
      "type": "device",
      "cell": [
        4,
        4
      ]
    },
    {
      "id": "dev_15",
      "type": "device",
      "cell": [
        5,
        4
      ]
    },
    {
      "id": "conv_3",
      "type": "conveyor",
      "cell": [
        5,
        5
      ],
      "params": {
        "dir": "S"
      }
    },
    {
      "id": "dev_16",
      "type": "device",
      "cell": [
        0,
        6
      ]
    },
    {
      "id": "dev_17",
      "type": "device",
      "cell": [
        1,
        6
      ]
    },
    {
      "id": "dev_18",
      "type": "device",
      "cell": [
        2,
        6
      ]
    },
    {
      "id": "dev_19",
      "type": "device",
      "cell": [
        3,
        6
      ]
    },
    {
      "id": "dev_20",
      "type": "device",
      "cell": [
        4,
        6
      ]
    }
  ],
  "actor": {
    "start": {
      "cell": [
        0,
        0
      ],
      "facing": "E"
    },
    "inventory": {},
    "resources": {}
  },
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [
      {
        "type": "activate_all",
        "entity_type": "device",
        "state": "on"
      }
    ]
  },
  "palette": {
    "blocks": [
      "move_forward",
      "move_backward",
      "turn_left",
      "turn_right",
      "jump",
      "interact",
      "repeat_times",
      "repeat_forever"
    ],
    "max_blocks": 14
  },
  "starter_program": null,
  "par": {
    "blocks": 13,
    "commands": 49
  },
  "stars": {
    "two_star_block_slack": 2
  },
  "hints": [
    {
      "level": 1,
      "text_key": "robo_factory.stage.s10.hint.1",
      "highlight_cells": [
        [
          5,
          1
        ],
        [
          0,
          3
        ],
        [
          5,
          5
        ]
      ]
    },
    {
      "level": 2,
      "text_key": "robo_factory.stage.s10.hint.2",
      "highlight_blocks": [
        "repeat_forever"
      ]
    },
    {
      "level": 3,
      "text_key": "robo_factory.stage.s10.hint.3",
      "reveal_solution_prefix": 4
    }
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 13,
        "commands_executed": 49
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              },
              {
                "node_id": "n8",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n9",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n10",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n11",
                "block_id": "turn_left"
              },
              {
                "node_id": "n12",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n13",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "두 줄 왕복을 계속 — 컨베이어가 한 칸 더 실어 준다"
    },
    {
      "solution_id": "backward_rows",
      "expect": {
        "success": true,
        "stars": 3,
        "blocks_used": 13,
        "commands_executed": 49
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_left"
              },
              {
                "node_id": "n8",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n9",
                    "block_id": "move_backward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n10",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n11",
                "block_id": "turn_right"
              },
              {
                "node_id": "n12",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n13",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "뒷걸음 줄 — 내려가는 길이 늘 같다(블록·명령 같음)"
    },
    {
      "solution_id": "fail_repeat_twice",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_times",
            "params": {
              "count": 2
            },
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              },
              {
                "node_id": "n8",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n9",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n10",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n11",
                "block_id": "turn_left"
              },
              {
                "node_id": "n12",
                "block_id": "move_forward",
                "params": {
                  "steps": 1
                }
              },
              {
                "node_id": "n13",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "N번 반복 2번 — 마지막 줄 뒤 내려가기가 섬 밖"
    },
    {
      "solution_id": "fail_two_steps",
      "expect": {
        "success": false,
        "failure_code": "fell_void"
      },
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {
            "node_id": "n1",
            "block_id": "repeat_forever",
            "body": [
              {
                "node_id": "n2",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n3",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n4",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n5",
                "block_id": "turn_right"
              },
              {
                "node_id": "n6",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n7",
                "block_id": "turn_right"
              },
              {
                "node_id": "n8",
                "block_id": "repeat_times",
                "params": {
                  "count": 5
                },
                "body": [
                  {
                    "node_id": "n9",
                    "block_id": "move_forward",
                    "params": {
                      "steps": 1
                    }
                  },
                  {
                    "node_id": "n10",
                    "block_id": "interact"
                  }
                ]
              },
              {
                "node_id": "n11",
                "block_id": "turn_left"
              },
              {
                "node_id": "n12",
                "block_id": "move_forward",
                "params": {
                  "steps": 2
                }
              },
              {
                "node_id": "n13",
                "block_id": "turn_left"
              }
            ]
          }
        ]
      },
      "note": "컨베이어가 실어 준 뒤 한 칸 더 — 떨어진다"
    }
  ],
  "unlock": null,
  "execution_limits": {
    "max_commands": 147
  },
  "presentation": {
    "camera_preset": "iso_default",
    "backdrop_scene": null,
    "music": null
  },
  "tutorial": null,
  "rewards": {
    "first_clear": {
      "coins": 30,
      "xp": 50,
      "items": []
    },
    "per_new_star": {
      "coins": 10,
      "xp": 10
    }
  }
}
```
</details>

## 5. 검증 결과 (Phase 5 — 제품 엔진 대조 + 경계 있는 탐색)

### 5.1 방법

- **원본 → 모듈**: `PYTHONDONTWRITEBYTECODE=1 python3 w2_build.py --write`(스테이지 JSON 10 · 기준선 `out/w2_baseline.json` · 원본 규칙 점검 — 보드 짧은 변 ≥ 3 · 긴 변 ≤ 12(CT-T01, Q-P5-10) · `max_blocks ≥ par + 2`(도전 제외, QD-7) · 첫 해답 ★3 · 힌트 블록 ⊆ 팔레트 · 흐린 블록 ≤ ⌊par/2⌋ · 코인 = par 경로 위 · 해답 프로그램 검증) — `W2_BUILD RESULT: PASS`. `--check`는 모듈 파일 = 원본인지 본다.
- **제품 엔진 대조**: `godot --headless --path . --script res://tools/development/content/run_reference_solutions.gd -- --stages res://modules/robo_factory/stages/ --out <파일>` → 결과 사본 `out/w2_engine.json` → `python3 w2_build.py --compare <파일>`(성공 · 실패 코드 · 블록 · 명령 · 경고 수 · 성공 때 끝 칸).
- **경계 있는 탐색**: `python3 w2_search.py`(결과 `out/w2_search.json`) — 먼저 자기 점검(빠른 해석기 = 기준선 `boko_sim.Runner` — 모든 기준 해답 + 스테이지마다 무작위 프로그램 300~1,500개, 어긋남 0), 그다음 ① 순서 블록만 ② 전수 ③ 중첩 없이 ④ `계속 반복` 없이.
- 모듈 검증·문장: `tools/ci/check_modules.sh --all --profile full`(실제 S-4 스캐너·훅 probe·씬 검사·F3 풀이 가능성·해금 사슬 세트 검사) · `python3 -I tools/development/content/check_module_texts.py modules/robo_factory`(키 129 · 글자 수 · 문장 수) — 결과는 작업 메모 `PHASE5_NOTES_C2.md`(목표 칩 4키 = `PHASE5_NOTES_CQ.md`).

### 5.2 결과 — 기준 해답 32개, 제품 엔진과 기준선 32/32 일치

성공 18(그중 ★★★ 11) · 실패 예시 14. 실패 코드는 `fell_void`(넘침·다리 없음·컨베이어 뒤 한 칸 더)와 `goals_not_met`(모자람) 두 가지. 스테이지별 표는 4절 각 스테이지.

### 5.3 par 최적성 · 개념 필수성 (REQ-WORLD-016 — 시험한 범위만)

**탐색 범위**(모든 줄 공통): 블록 = 팔레트 블록(점프 제외 — 높이 0 보드에서 '앞으로(1)'과 결과·명령이 같다) · 걸음 1~(보드 긴 변 − 1) · `N번 반복` 횟수 2~20 · 중첩 깊이 제한 없음 · 명령 ≤ 스테이지 `max_commands`. **정규형**(빼도 최소가 바뀌지 않는 꼴): 같은 쪽 걸음 두 블록 잇기 · 앞뒤 걸음 잇기(컨베이어 없는 보드) · 돌기 상쇄·오른쪽 두 번(= 왼쪽 두 번)·세 번 돌기 · 손 두 번 잇기 · 돌기 다음 손(W2엔 앞 칸 상호작용 대상이 없어 손과 돌기 순서가 무관) · 반복 1번·0번 · 몸체가 블록 하나뿐인 반복 · 몸체가 반복 하나뿐인 반복(횟수 곱 > 20이면 다른 프로그램이지만 이 탐색은 뺐다) · 맨 바깥에서 아무것도 바꾸지 않는 손 · 첫 바퀴에 상태가 그대로인 반복. 맨 바깥 같은 상태에 (블록, 명령)이 더 나쁘게 오면 자른다(이어지는 동작은 상태로만 정해짐).

| 스테이지 | par | `max_blocks` | ① 순서 블록만 (≤ `max_blocks`) | ② 전수 (≤ par 블록, s10은 ≤ 8) | ③ 중첩 없이 (≤ `max_blocks`) | ④ `계속 반복` 없이 (≤ `max_blocks`, s10은 ≤ 8) |
|---|---|---|---|---|---|---|
| s01 | 3 / 8 | 6 | 없음 ✅ | par 최소 증명 (3 / 8) | — | — |
| s02 | 5 / 12 | 8 | 없음 ✅ | par 최소 증명 (5 / 12) | — | — |
| s03 | 3 / 12 | 6 | 없음 ✅ | par 최소 증명 (3 / 12) | — | — |
| s04 | 5 / 24 | 8 | 없음 ✅ | par 최소 증명 (5 / 24) | — | — |
| s05 | 6 / 16 | 8 | 없음 ✅ | par 최소 증명 (6 / 16) | — | — |
| s06 | 8 / 39 | 10 | 없음 ✅ | par 최소 증명 (8 / 39) | 없음 ✅ 중첩 필수 | — |
| s07 | 8 / 40 | 10 | 없음 ✅ | par 최소 증명 (8 / 40) | 9 / 40 | — |
| s08 | 6 / 27 | 8 | 없음 ✅ | par 최소 증명 (6 / 27) | — | 8 / 27 |
| s09 | 7 / 20 | 9 | 없음 ✅ | par 최소 증명 (7 / 20) | 9 / 20 | 7 / 24 |
| s10 | 13 / 49 | 14 | 없음 ✅ | 블록 ≤ 8 풀이 없음 (없음) — par 13 최소는 시험 밖 | — | ≤ 8 없음 · 14까지는 시험 밖 |

- **읽는 법**: ① "없음" = 반복 없이는 `max_blocks` 안에 못 푼다(모든 스테이지 — 반복 개념 필수). ② "par 최소 증명" = 블록 ≤ par인 모든 정규형 프로그램 중 사전식 최소가 par와 같다(par보다 블록이 적거나 같은 블록에 명령이 적은 풀이 없음). ③·④에 숫자가 있으면 그 개념 없이도 `max_blocks` 안에 풀린다 — 그 스테이지에서는 그 개념이 ★★★의 길이지 필수는 아니다(s07 바깥 반복만 9 · s08 `N번 반복`만 8 · s09 반복 둘 9 · `N번 반복` 중첩 7/24). **중첩 필수 = s06**(시험 범위 안). **s10의 `계속 반복`은 블록 ≤ 8까지만 시험했다**(파이썬 전수 탐색 시간 — 블록 8에 221 s, 한 블록마다 약 10배): 그 범위에 `계속 반복` 없는 풀이도, 아예 블록 ≤ 8인 풀이도 없다 — `max_blocks` 14까지 '계속 반복 필수'와 par 13 최소는 **증명하지 않았다**. 설계 근거(마지막 줄 뒤 내려가기가 섬 밖이라 `N번 반복`으로 감싸면 떨어짐 — `fail_repeat_twice`, 한 번 펼친 꼴은 21블록)와 함께 반례 찾기는 R-α 몫. 반복 개념 필수(REQ-WORLD-016 · GAME_DESIGN §5.1-4 기준 ①)는 10 스테이지 모두 완전 탐색으로 확인.
- 한계: 정규형 밖의 "같은 결과·블록 더 많은" 꼴은 최소를 바꾸지 못하므로 빼도 된다는 것이 근거다. 걸음·횟수 범위 밖(걸음 > 긴 변 − 1은 떨어지거나 같은 자리에 더 많은 명령 · 횟수 > 20은 블록 입력 상한 밖)은 원래 쓸 수 없다. **시간 한도에 걸린 칸은 "판정 못 함"**이고 "없음"으로 세지 않는다.

### 5.4 난이도 곡선 검사 (GAME_DESIGN §5.5 규칙 ①~④)

| 규칙 | 결과 |
|---|---|
| ① 다음 섬 해금 스테이지 par ≤ 앞 스테이지 par × 1.5 | s09 7 ≤ s08 6 × 1.5 = 9.0 ✅ (v0.2: 7 / 3 = 2.33배 ✗ — Q-P5-10, s08 재설계로 해소) |
| ② 도전 아닌 스테이지 `max_blocks ≥ par + 2` | ✅ (모두 par + 2, 도전 s10은 par + 1) |
| ③ 새 블록 ≤ 2(2개면 사유) | ✅ s01 `repeat_times` 1 · s08 `repeat_forever` 1 · 나머지 0(`wait`는 빠짐 — 1절) |
| ④ 개념 도입 스테이지 par ≤ 앞 월드 도전 par × 2/3 | s01 3 ≤ W1 s12 13 × 2/3 ≈ 8.7 ✅ |

par 흐름(블록): s01 3 → s02 5 → s03 3 → s04 5 → s05 6 → s06 8 → s07 8 → s08 6 → s09 7 → s10 13.

### 5.5 넓힌 탐색 — 개념 필수성 확인 범위 (P5-C5, 2026-12-12 — 반박 검토 RA-01 · D-103 ①)

- 위 5.3절(P5-C2)을 같은 데이터로 다시 본 것(5.4절은 그대로). W2는 감지 블록이 없어 열린 고리 문법(factored — 위치 × 켠 장치)으로 `max_blocks`까지 본다.
- 도구 = `tools/development/content/concept_search.py`(관찰 동치 의미 탐색 — 판정 모형 boko_sim, 찾은 것은 제품 엔진으로 다시 확인) · 확인 목록 = `tools/development/content/concept_plan.json`(줄마다 시간 상한) · 실행 = `run_concept_plan.py --jobs 2`. 작업 기록 = `docs/phase-reports/PHASE5_NOTES_C5.md` 5~7절.
- **읽는 법**: "필수 — max_blocks까지 전수" = 그 문법의 모든 프로그램(블록 ≤ `max_blocks`)을 봤고 풀이 없음 · "필수(확인 범위)" = 크기 ≤ K 전수 + 맨 위 문장이 각각 ≤ K+1블록인 모든 프로그램(총 ≤ `max_blocks`)에 풀이 없음 — 그 밖(맨 위에 K+2블록 이상인 문장 하나)은 보지 못했다 · "확인 범위만" = 적힌 크기까지만 · "반례" = 그 개념 없이도 풀린다. "탐색 밖 블록"은 열거하지 않은 블록(변수·계산) — 그 줄의 "없음"은 열거한 문법 안에서다. 시간 상한 = 줄마다(Queen 예산 — 전체 벽시계 약 2시간 · jobs ≤ 2). 판정 모형과 제품 엔진의 대조 = 무작위 2,100개 끝 상태 어긋남 0 · 찾은 반례 전부 제품 엔진 success 재현.

| 스테이지 | 확인한 개념(문법에서 뺀 것) | `max_blocks` | 문법 | 확인 범위 | 시간 s / 상한 | 탐색 밖 블록 | 결과 |
|---|---|---|---|---|---|---|---|
| s01 | 반복 (순서 블록 밖 전부) | 6 | 순서 블록만 | ≤ 6 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 6까지 전수 |
| s02 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s03 | 반복 (순서 블록 밖 전부) | 6 | 순서 블록만 | ≤ 6 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 6까지 전수 |
| s04 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s05 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s06 | 반복 (순서 블록 밖 전부) | 10 | 순서 블록만 | ≤ 10 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s06 | 중첩 반복 (반복 안의 반복) | 10 | 열린 고리(단순 + N번 반복) | ≤ 10 전부 | 66.1 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s07 | 반복 (순서 블록 밖 전부) | 10 | 순서 블록만 | ≤ 10 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 10까지 전수 |
| s08 | 반복 (순서 블록 밖 전부) | 8 | 순서 블록만 | ≤ 8 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 8까지 전수 |
| s08 | 계속 반복 (계속 반복) | 8 | 열린 고리(단순 + N번 반복) | ≤ 8 전부 | 0.4 / 300 | - | **반례 8블록** — 이 개념 없이도 풀림 |
| s09 | 반복 (순서 블록 밖 전부) | 9 | 순서 블록만 | ≤ 9 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 9까지 전수 |
| s10 | 반복 (순서 블록 밖 전부) | 14 | 순서 블록만 | ≤ 14 전부 | 0.0 / 300 | - | **필수** — `max_blocks` 14까지 전수 |
| s10 | 계속 반복 (계속 반복) | 14 | 열린 고리(단순 + N번 반복) | ≤ 10 전부 | 566.5 / 600 | - | 확인 범위만 — 전수 ≤ 10 없음(11~14 미확인) |

- **s08 계속 반복**은 5.3절대로 필수가 아니다(N번 반복만으로 8블록 ★★ — `계속 반복`은 ★★★ 길). **s10 계속 반복**은 블록 ≤ 표의 크기까지 없음 — C2의 ≤ 8에서 넓혔지만 `max_blocks` 14까지는 아직 미확인(그대로 적음).

## 6. 미결정 · 변경 이력

| ID | 내용 | 기본안 | 결정 |
|---|---|---|---|
| Q-W2-01 | s08 `계속 반복`이 `N번 반복`보다 블록이 적지 않음(같음) | — | **해소(v0.3)**: s08 계단 재설계 — `계속 반복` 6블록, `N번 반복`은 최소 8블록(탐색) |
| Q-W2-02 | 허브 컨베이어를 탐험 모드에서 탈 수 있게(물리) 할지 | — | **P6 이후**(D-094 ②) — P5는 보이기만(`ConveyorRunning` + 실려 가는 상자 애니메이션) |
| Q-W2-03 | 목표 칩 `label_key`로 이야기 낱말(램프·로봇·충전기)을 보일지(Q-P5-9) | 지금은 Core 이름 "장치" | **해소(v0.3.1)**: 범주 `goal_label`이 Core 0.2.0에 생김(D-099) → s04~s07 칩 4개를 모듈 추가 PR 안에서 넣음(2.2절 아이템 이름) |

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | v0.1 최초 작성(B3) — 스케치 점검은 CODING_ENGINE §8 규칙의 스크래치 시뮬레이터(Phase 0 임시) |
| 2026-11-28 | v0.2 수정 라운드 1(F2): 도전이 아닌 스테이지 `max_blocks ≥ 의도 해답 + 2`(QD-7·R2-005), 새 블록 1개 원칙, 점검에 프로그램 검증·앞 월드 전략 추가(R2-023), 해금 문장(W2 = W1 s10) |
| 2026-12-12 | **v0.3 Phase 5 완전 명세(P5-C2)** — 모듈 `modules/robo_factory/` 데이터가 정본, 이 문서는 생성물(`sim/w2_stages.py` · `w2_build.py` · `w2_search.py` · `w2_doc.py` + 손으로 쓴 `w2_head.md`·`w2_tail.md`, 시뮬레이터 공유 파일은 고치지 않음). 첫날 제품 엔진 재대조(스케치 의도 해답 10 + 실패 예시 1 — 의미 어긋남 0). **재설계**: R-W2-1 s05 앞·뒤가 반복에 흡수되던 줄 → 북쪽을 보고 시작 · 다리 스위치 · 돌아서 다리 건너기(7×3) · R-W2-2 s06·s07 장치 덩어리 → 빈칸으로 나뉜 기둥 줄(s06 7×4 · s07 9×3 — 덩어리는 나선 7블록·6블록 풀이와 중첩 없는 풀이가 있었다) · R-W2-3 s08 한 줄 → 계단(7×6, `계속 반복` 6블록 · `N번 반복`만으로는 8블록 · par 6 — s09 par 간격 Q-P5-10) · s09 par = `계속 반복` 판(7 · 20) · s10 내려가는 자리 셋에 컨베이어(par 13 · 49 — `계속 반복` 필수·par 최소는 블록 ≤ 8까지만 시험, 5.3절). 기준 해답 32(성공 18 · 실패 예시 14) · 힌트 3단계 · 코치 마크 s01 · NPC 항목 나눔(Q-P5-8) · 허브 마커·props·`hidden_when` 허브 변화 · 월드 완료 컷신 `factory_complete` · `minimum_core_version` 0.2.0 · CT-T01 "짧은 변 ≥ 3" 적합(Q-P5-10) |
| 2026-12-12 | **v0.3.1 단계 2 병합 준비(P5-CQ)** — CQ-1 목표 칩 `label_key` s04 램프 · s05 로봇 · s06 선반 상자 · s07 충전기 "모두 켜기"(ko·en, 원본 `w2_stages.py` 목표 튜플 셋째 칸 → `w2_build.py`가 `label_key`로). 로캘 125 → 129키. 기준 해답·par·보드 불변(`out/w2_baseline.json` 바이트 같음) |
| 2026-12-13 | **v0.3.3 Phase 6 콘텐츠(P6-C — 단계 1 가지, 병합은 단계 2 G-1′)**: world.json `hub.collectibles` 바람방울 8(`robo_factory.bell_01`~`bell_08` → 허브 씬 `Bell01`~`Bell08`, 코인 5) · 닿지 않던 Bell01~04를 땅 위 숨은 자리로 옮김(3절 표). 스테이지·로캘·`theme.music` 그대로(음악 키 `core.music.factory`는 P6-SN 병합 뒤) |
| 2026-12-13 | **v0.3.4 Phase 6 단계 2(P6-C — G-1′ 가지 `p6-c-w2`, Core 0.3.0 태그 위)**: world.json `theme.music` = `core.music.factory`(P6-I0 CQ-1) · manifest `minimum_core_version` 0.2.1 → 0.3.0 · `module_version` 1.0.1 → 1.1.0(CQ-2) · Bell05를 바위 한가운데 위로(CQ-4 — 3절 표). 스테이지·로캘 그대로 |
| 2026-12-25 | **v0.3.5 그림 다듬기(Queen D-195 · D-196 — `module_version` 1.1.1)**: 완료 이야기 카메라 넷을 다시 잡음(셋은 좌우가 뒤집혀 있었다) · s09 뒤 숲섬이 실제로 보임(`ForestIsland` — 기존 Core 생성기) · 도 · 레 · 미 · 게시판 · 바람개비 탑과 날개의 회전 부호를 바로잡음(BUG-0146) · 톱니 헬멧 목록 그림. 스테이지 · 문장 그대로 |
