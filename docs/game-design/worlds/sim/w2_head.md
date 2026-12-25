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
