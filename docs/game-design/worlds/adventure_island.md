# World 1 — 모험섬 Adventure Island (`adventure_island`) · 완전 명세 v0.4.1

| 항목 | 내용 |
|---|---|
| 목적 | Phase 4 "첫 플레이 가능 월드"(원문 §13 P4)의 모든 스테이지를 DATA_MODEL §7 형식으로 **완전 명세**하고, 기준 해답을 임시 시뮬레이터로 검증한 결과를 남긴다 |
| 상위 문서 | `docs/game-design/GAME_DESIGN.md` (§2 세계관, §3 캐릭터, §5 학습 곡선, §7 진행·보상) |
| 관련 문서 | `DATA_MODEL.md` §6(메커닉)·§7(스테이지)·§8(월드), `ARCHITECTURE.md` §6.2·§9, BRIEF §4·§5 |
| 관련 REQ | REQ-WORLD-004·005(a~e)·006(a~d)·901·902·903, REQ-PLAY-004·009·014·015, REQ-PROG-019·020, REQ-BLOCK-004~009·902, REQ-MODE-901·904 |
| 상태 | Proposed · 2026-11-28 · B3 작성, 수정 라운드 1 반영(F2) · v0.4 Phase 4 모듈 데이터 반영(P4-C, 2026-12-08 — 모듈 `modules/adventure_island/`, §6 변경 이력) · v0.4.1 바람방울 8(P6-C, 2026-12-13) · v0.4.2 단계 2(P6-C — `theme.music` · Core 0.3.0 · `module_version` 1.1.0) |

> **검증 표기**: §4의 모든 "시뮬레이션 결과"와 §5는 **Phase 0 임시 검증**(저장소의 Python 시뮬레이터 `docs/game-design/worlds/sim/`)이다. 의미 규칙은 **CODING_ENGINE.md §8(B1 확정)**, BRIEF D-031(`tick`·`timed_platform`, 감지는 `tick + 1` 기준, 서 있는 동안 사라지면 낙하)·D-032(경고/종료 구분), DATA_MODEL v0.3 §6.3 TP-1~TP-8·§7.6(`input_limits`)에 맞췄다(v0.3). **정식 검증은 Phase 4 자동 테스트**(TEST_PLAN, GdUnit4 + BoardSimulation)다. v0.2의 미확정 해석(구름 발판 위에서 사라질 때, §5.3 R14)은 엄격 해석으로 **확정**됐다.

---

## 1. 월드 개요

| 항목 | 내용 |
|---|---|
| 주제 (원문 §6 W1) | **순차 실행과 기본 명령** — 이동 · 방향 전환 · 점프 · 순차 실행 · 간단한 경로 찾기 |
| 학습 목표 | 블록을 놓은 **순서대로** 보코가 움직인다는 것을 몸으로 안다 · 앞/뒤/좌/우 회전/점프/상호작용/기다리기 7가지 명령을 구분해 쓴다 · 목표까지의 길을 계획한다 · 같은 일을 더 적은 블록으로 하는 법(`steps`, 뒷걸음)을 찾는다 |
| 이야기 | 탱글이의 재채기로 바람길이 끊긴 아침. 보코의 블록 주머니에 첫 블록이 들어온다. 루미(지도)·바우(다리)·솔 할머니(빵 배달)를 도우며 섬의 "차례"를 되찾으면 첫 바람길이 이어진다 |
| 분위기 | 맑은 아침, 부드러운 바람, 잔디 블록 섬이 구름 바로 위에 떠 있다. 바람 깃발·풍차 없는 작은 마을, 나무 다리, 빵 굽는 냄새(연기). 밝고 안전한 "첫 동네" |
| 지형 | 잔디 윗면 + 흙 옆면 타일 블록, 낮은 언덕(높이 0~2), 작은 연못(물), 큰 바위 기둥(벽), 나무 상자·바위(장애물), 섬 가장자리 아래로 구름바다 |
| 메커닉(BRIEF §5) | tile: `ground` `void` `water` `wall` `goal` / entity: `gem` `coin` `package` `switch` `bridge` `npc` `obstacle` `timed_platform`(s10, D-031) |
| NPC | 루미(안내·튜토리얼, m01·m02·m05), 바우(목수, m03), 솔 할머니(빵집·우체국, m04), 탱글이(s10부터 멀리서 숨바꼭질 카메오) — GAME_DESIGN §3.6 |
| 음악 분위기 | 밝은 우쿨렐레 + 마림바 + 손뼉, 110 BPM(추정), 장조. 퍼즐 계획 중엔 리듬 악기를 빼고 멜로디만, 실행 중엔 손뼉·셰이커 레이어가 더해진다(§10 적응형) |
| 블록 범위 | L1만: `move_forward` `move_backward` `turn_left` `turn_right` `jump` `wait` `interact` |
| 스테이지 | 12개 — 튜토리얼 2(s01·s02) + 일반 9(s03~s11) + 도전 1(s12). **다음 섬(W2) 해금 = s10 완료**(GAME_DESIGN §7.1) — s11(종합)·s12(도전)는 해금에 필요 없는 "더 해 보기"이고 월드 완료(보상·업적·모자)에만 필요 |

### 1.1 색 팔레트 (`world.json theme.palette` + 보조색 — 값은 Compatibility 렌더러 기준으로 Phase 2에서 재조정, GAME_DESIGN §9.3)

| 이름 | 값 | 쓰는 곳 |
|---|---|---|
| `sky_top` | `#5EC8FF` | 하늘 위쪽 |
| `sky_bottom` | `#DFF6FF` | 하늘 아래쪽·구름바다 경계 |
| `tile_top` | `#7CCB5B` | 잔디 윗면 |
| `tile_side` | `#B5835A` | 흙 옆면 |
| `accent` | `#FFC93C` | 목표 깃발·발밑 화살표·스위치 켜짐 |
| `fog` | `#E8F7FF` | 먼 거리 안개(아주 옅게) |
| 보조 `water` | `#3FB7E8` | 연못·폭포 |
| 보조 `rock` | `#A9A39B` | 바위 기둥·장애물 바위 |
| 보조 `wood` | `#C98B4E` | 다리 판자·상자 |
| 보조 `cloud` | `#F4F7FB` | 구름바다·구름 발판 `timed_platform`(순백 대신 살짝 푸른 흰색) |

---

## 2. `world.json` 값 (DATA_MODEL §8 형식)

### 2.1 학습 목표 (`learning_objectives`)

| objective_id | category | level | 제목(ko) | 원문 W1 주제 | 스테이지 |
|---|---|---|---|---|---|
| `adventure_island.obj_move` | sequencing | 1 | 앞으로·뒤로 움직이기 | (a) 이동 | s01, s04, s05 |
| `adventure_island.obj_turn` | sequencing | 1 | 왼쪽·오른쪽으로 돌기 | (b) 방향 전환 | s02, s03, s08 |
| `adventure_island.obj_jump` | sequencing | 1 | 점프로 높은 곳 오르내리기 | (c) 점프 | s06, s11 |
| `adventure_island.obj_sequence` | sequencing | 1 | 블록 순서대로 실행하기 | (d) 순차 실행 | s01~s11 |
| `adventure_island.obj_pathfinding` | sequencing | 1 | 목표까지 길 계획하기 | (e) 간단한 경로 찾기 | s08, s11, s12 |
| `adventure_island.obj_interact` | sequencing | 1 | 줍기·스위치·전달하기 | (원문 §5.1 상호작용, W1 예시 미션) | s03, s07, s09, s11 |
| `adventure_island.obj_wait` | sequencing | 1 | 때를 기다리기 | (원문 §5.2 L1 대기, D-031) | s10 |
| `adventure_island.obj_challenge` | problem_solving | 5 | 더 적은 블록으로 해내기 | (원문 §5.2 L5 최적화된 명령 작성) | s12 |

### 2.2 NPC와 미션

| mission_id | NPC (`npc_id`) | 미션 제목 (ko / en) | stage_ids | 수락 대사(`intro_keys`, ko 초안) | 완료 대사(`outro_keys`) | 미션 보상 |
|---|---|---|---|---|---|---|
| `adventure_island.m01` | `adventure_island.npc_lumi` | 보코, 첫 모험! / Boko's First Adventure | s01, s02 | ① "보코! 바람길이 끊겼어!" ② "그 주머니에 블록이 들어왔구나?" ③ "블록을 놓으면 그대로 움직여. 깃발까지 와 볼래?" — 게임에서 처음 읽는 NPC 대사라 말풍선 3개로 나눔(R2-015: 말풍선 ≤ 40자·≤ 2문장·문장 ≤ 30자, UI_UX_SPEC §1.3) | "봤지? 네가 시킨 대로 갔어!" | 코인 20 · XP 30 |
| `adventure_island.m02` | `npc_lumi` | 루미의 보물 지도 / Lumi's Treasure Map | s03, s04, s05 | ① "내 지도에 보물 표시가 세 개 있어." ② "같이 찾아 줄래?" | "지도가 완성됐어! 탑에 걸어 둘게." | 코인 20 · XP 30 |
| `adventure_island.m03` | `adventure_island.npc_bau` | 바우의 다리 공사 / Bau's Bridge Work | s06, s07, s08 | ① "튼튼! 바람에 다리가 접혀 버렸지 뭐야." ② "언덕 위 보석도 좀 가져다주고. 튼튼!" | "다리 완성, 튼튼! 전망대 섬까지 걸어가 봐." (v0.4 — 한 말풍선 ≤ 2문장, UX-R13) | 코인 20 · XP 30 |
| `adventure_island.m04` | `adventure_island.npc_sol` | 솔 할머니의 배달 / Grandma Sol's Delivery | s09, s10 | ① "아이고, 바람 때문에 우체부가 못 왔단다." ② "우리 보코가 빵을 좀 날라 주겠니?" | "고맙구나. 저기 봐, 바람길이 다시 이어졌구나!" — **m04 완료(= s10) = W2 해금**, 바람길 정거장이 빛난다 | 코인 20 · XP 30 |
| `adventure_island.m05` | `npc_lumi` | 섬 한 바퀴와 보물섬 / Island Tour & Treasure Quest | s11, s12 (도전) — 둘 다 해금에 필요 없음 | ① "바람길이 열렸어! 떠나기 전에 섬 한 바퀴 어때?" ② "마지막 지도도 있어. 보석 세 개, 블록은 열다섯 개까지만!" | "대단해! 너는 이제 길잡이 대장이야!" | 코인 30 · XP 40 |

NPC 정의(`npcs`): `npc_lumi`(`rig: core.rig.npc_basic`, `appearance.body_color: #7FA7FF`, `accessory: core.mesh.acc_map_roll`, `hub_anchor: NpcLumi`), `npc_bau`(`#E8B04A`, `core.mesh.acc_hardhat`, `NpcBau`), `npc_sol`(`#F7A8B8`, `core.mesh.acc_bread_hat`, `NpcSol`). 액세서리 메시 키는 asset_keys에 추가할 후보(GAME_DESIGN §12 DM-GD-11). 잡담(`idle_line_keys`)은 NPC마다 2줄 이상 — 예: 바우 "튼튼한 다리는 차례대로 놓는 거야. 튼튼!".

### 2.3 `world.json` 초안

```json
{
  "format": "boko.world",
  "schema_version": 1,
  "world_id": "adventure_island",
  "tagline_key": "adventure_island.world.tagline",
  "map": { "order": 1, "map_anchor": "island_1", "icon": "assets/ui/world_icon.png" },
  "unlock": { "mode": "all", "requires": [] },
  "completion": { "type": "all_stages" },
  "theme": {
    "palette": { "sky_top": "#5EC8FF", "sky_bottom": "#DFF6FF", "tile_top": "#7CCB5B",
                 "tile_side": "#B5835A", "accent": "#FFC93C", "fog": "#E8F7FF" },
    "tile_style": "grass",
    "music": "core.music.island",
    "ambience": null
  },
  "hub": { "player_spawn": "PlayerSpawn", "camera_preset": "follow_default", "stage_board_anchor": "MissionBoard",
           "presentation_hook": null, "intro_cutscene": "opening",
           "state_props": [
             { "node": "FlagWaving", "visible_when": { "mode": "all", "requires": [ { "type": "mission_completed", "mission_id": "adventure_island.m01" } ] } },
             { "node": "LumiMapOnTower", "visible_when": { "mode": "all", "requires": [ { "type": "mission_completed", "mission_id": "adventure_island.m02" } ] } },
             { "node": "BridgeFixed", "visible_when": { "mode": "all", "requires": [ { "type": "mission_completed", "mission_id": "adventure_island.m03" } ] } },
             { "node": "WindRoadRibbon", "visible_when": { "mode": "all", "requires": [ { "type": "stage_completed", "stage_id": "adventure_island.s10" } ] } },
             { "node": "BokoStatue", "visible_when": { "mode": "all", "requires": [ { "type": "mission_completed", "mission_id": "adventure_island.m05" } ] } }
           ] },
  "npcs": [
    { "npc_id": "adventure_island.npc_lumi", "name_key": "adventure_island.npc.npc_lumi.name",
      "rig": "core.rig.npc_basic", "appearance": { "body_color": "#7FA7FF", "accessory": "core.mesh.acc_map_roll" },
      "hub_anchor": "NpcLumi", "idle_line_keys": ["adventure_island.npc.npc_lumi.idle.1", "adventure_island.npc.npc_lumi.idle.2"] },
    { "npc_id": "adventure_island.npc_bau", "name_key": "adventure_island.npc.npc_bau.name",
      "rig": "core.rig.npc_basic", "appearance": { "body_color": "#E8B04A", "accessory": "core.mesh.acc_hardhat" },
      "hub_anchor": "NpcBau", "idle_line_keys": ["adventure_island.npc.npc_bau.idle.1", "adventure_island.npc.npc_bau.idle.2"] },
    { "npc_id": "adventure_island.npc_sol", "name_key": "adventure_island.npc.npc_sol.name",
      "rig": "core.rig.npc_basic", "appearance": { "body_color": "#F7A8B8", "accessory": "core.mesh.acc_bread_hat" },
      "hub_anchor": "NpcSol", "idle_line_keys": ["adventure_island.npc.npc_sol.idle.1", "adventure_island.npc.npc_sol.idle.2"] }
  ],
  "missions": [
    { "mission_id": "adventure_island.m01", "npc_id": "adventure_island.npc_lumi",
      "title_key": "adventure_island.mission.m01.title",
      "intro_keys": ["adventure_island.mission.m01.intro.1", "adventure_island.mission.m01.intro.2",
                     "adventure_island.mission.m01.intro.3"],
      "outro_keys": ["adventure_island.mission.m01.outro.1"],
      "stage_ids": ["adventure_island.s01", "adventure_island.s02"], "unlock": null,
      "rewards": { "coins": 20, "xp": 30, "items": [] } },
    { "mission_id": "adventure_island.m02", "npc_id": "adventure_island.npc_lumi",
      "title_key": "adventure_island.mission.m02.title",
      "intro_keys": ["adventure_island.mission.m02.intro.1", "adventure_island.mission.m02.intro.2"],
      "outro_keys": ["adventure_island.mission.m02.outro.1"],
      "stage_ids": ["adventure_island.s03", "adventure_island.s04", "adventure_island.s05"], "unlock": null,
      "rewards": { "coins": 20, "xp": 30, "items": [] } },
    { "mission_id": "adventure_island.m03", "npc_id": "adventure_island.npc_bau",
      "title_key": "adventure_island.mission.m03.title",
      "intro_keys": ["adventure_island.mission.m03.intro.1", "adventure_island.mission.m03.intro.2"],
      "outro_keys": ["adventure_island.mission.m03.outro.1"],
      "stage_ids": ["adventure_island.s06", "adventure_island.s07", "adventure_island.s08"], "unlock": null,
      "rewards": { "coins": 20, "xp": 30, "items": [] } },
    { "mission_id": "adventure_island.m04", "npc_id": "adventure_island.npc_sol",
      "title_key": "adventure_island.mission.m04.title",
      "intro_keys": ["adventure_island.mission.m04.intro.1", "adventure_island.mission.m04.intro.2"],
      "outro_keys": ["adventure_island.mission.m04.outro.1"],
      "stage_ids": ["adventure_island.s09", "adventure_island.s10"], "unlock": null,
      "rewards": { "coins": 20, "xp": 30, "items": [] } },
    { "mission_id": "adventure_island.m05", "npc_id": "adventure_island.npc_lumi",
      "title_key": "adventure_island.mission.m05.title",
      "intro_keys": ["adventure_island.mission.m05.intro.1", "adventure_island.mission.m05.intro.2"],
      "outro_keys": ["adventure_island.mission.m05.outro.1"],
      "stage_ids": ["adventure_island.s11", "adventure_island.s12"], "unlock": null,
      "rewards": { "coins": 30, "xp": 40, "items": [] } }
  ],
  "learning_objectives": [
    { "objective_id": "adventure_island.obj_move", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_move.title", "description_key": "adventure_island.obj.obj_move.desc" },
    { "objective_id": "adventure_island.obj_turn", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_turn.title", "description_key": "adventure_island.obj.obj_turn.desc" },
    { "objective_id": "adventure_island.obj_jump", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_jump.title", "description_key": "adventure_island.obj.obj_jump.desc" },
    { "objective_id": "adventure_island.obj_sequence", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_sequence.title", "description_key": "adventure_island.obj.obj_sequence.desc" },
    { "objective_id": "adventure_island.obj_pathfinding", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_pathfinding.title", "description_key": "adventure_island.obj.obj_pathfinding.desc" },
    { "objective_id": "adventure_island.obj_interact", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_interact.title", "description_key": "adventure_island.obj.obj_interact.desc" },
    { "objective_id": "adventure_island.obj_wait", "category": "sequencing", "level": 1,
      "title_key": "adventure_island.obj.obj_wait.title", "description_key": "adventure_island.obj.obj_wait.desc" },
    { "objective_id": "adventure_island.obj_challenge", "category": "problem_solving", "level": 5,
      "title_key": "adventure_island.obj.obj_challenge.title", "description_key": "adventure_island.obj.obj_challenge.desc" }
  ],
  "achievements": [
    { "achievement_id": "adventure_island.ach_world_complete", "name_key": "adventure_island.ach.world_complete.name",
      "description_key": "adventure_island.ach.world_complete.desc", "icon": "assets/ui/ach_world_complete.png",
      "hidden": false, "condition": { "type": "world_completed", "world_id": "adventure_island" }, "reward": null }
  ],
  "cosmetics": [
    { "cosmetic_id": "adventure_island.cos_hat_leaf", "slot": "hat", "name_key": "adventure_island.cos.hat_leaf.name",
      "icon": "assets/ui/cos_hat_leaf.png", "visual": { "kind": "procedural", "key": "core.mesh.hat_leaf", "color": "#5FBF4A" },
      "price_coins": null, "unlock": null, "source": "reward" }
  ],
  "rewards": { "world_complete": { "coins": 100, "xp": 150, "items": ["adventure_island.cos_hat_leaf"] } }
}
```

> - W2의 `unlock`은 `{ "mode": "all", "requires": [ { "type": "stage_completed", "stage_id": "adventure_island.s10" } ] }`(GAME_DESIGN §7.1 — v0.2의 s11에서 바꿈, R2-004·QD-7). s10은 W1의 마지막 **새 블록**(`wait`) 스테이지이고 s01~s10의 par는 모두 7블록 이하다.
> - `hub.state_props`(DATA_MODEL §8.2.2, DM-GD-05 반영)는 GAME_DESIGN §4.1.6 허브 변화 표를 스크립트 없이 데이터로 옮긴 것이다. 노드 이름은 허브 씬의 마커 규칙(`^[A-Z][A-Za-z0-9]*$`)을 따른다.
> - 업적·꾸미기 이름 키는 `adventure_island.ach.<name>.*`·`adventure_island.cos.<name>.name`(`<name>` = ID의 `ach_`·`cos_` 뒤 부분) — DATA_MODEL v0.3 §3.2 예약 영역(R1-007에서 추가됨)과 같다.
> - `theme.music` = `core.music.island`(v0.4.2 — P6-C 단계 2, Core 0.3.0 음악 키 · GAME_DESIGN §9.9. v0.4~v0.4.1은 null — Queen D-074 Q-P4-11: 임시 곡을 넣지 않는다) · `ambience` = null 그대로. 음악 분위기는 §1 표.
> - 바람방울 8개(허브 수집품 — v0.4.1, P6-C): `hub.collectibles`(DATA_MODEL v0.7.15 §8.2.2 HubCollectible — DM-GD-03 채택) 8줄 `adventure_island.bell_01`~`bell_08` · `marker` = 허브 씬 `Bell01`~`Bell08`(§3 표) · `coins` 5 · `bell_06`만 `visible_when` = m03 완료(끊긴 다리가 이어진 뒤). 줍기·코인은 Core 0.3.0(0.2.x Core는 이 필드를 모르는 필드 경고 `WORLD_UNKNOWN_FIELD`로 무시해 방울이 조용히 안 보인다 — MODULE_SYSTEM 3.4.11절 끝 표).
> - manifest(v0.4.2 — P6-C 단계 2): `minimum_core_version` **0.3.0**(이전 0.1.0 — 바람방울·음악 키를 읽는 Core) · `module_version` **1.1.1**(그림 다듬기 — Core 0.5.0. 1.1.0은 이전 1.0.0 — 새 콘텐츠 바람방울·음악, 스테이지 id·저장은 그대로라 MINOR).

### 2.4 오프닝 이야기 컷신 `opening` (R2-008 — W1 첫 진입 = 게임 첫 이야기)

게임을 처음 켠 아이는 언어 → 별명(선택) 다음에 **W1에 처음 들어가며** 이 컷신을 본다(트리거 `world_intro`, ARCHITECTURE §5.12.1 `CutsceneContext.trigger`). 화면 흐름(`first_run`)은 UI_UX_SPEC §2.4·WF-01이 정본이고, 여기는 데이터·문구 정본이다. **언제든 건너뛸 수 있다**(DATA_MODEL §8.3, ARCHITECTURE §5.12).

| 항목 | 값 |
|---|---|
| 컷신 ID(`script_id`) | **`opening`** — world.json `hub.intro_cutscene: "opening"` |
| manifest 선언(`scripts`, DATA_MODEL §9.5) | `{ "script_id": "opening", "hook": "cutscene", "path": "scripts/opening_cutscene.gd" }` — `CutsceneHook` 상속(S-5), `trust_level = builtin` |
| 길이 | 30~40 s(추정, 말풍선 6개 × 약 5 s + 전환) |
| 대사 키 | **`adventure_island.cutscene.opening.1` ~ `.6`**(아래 표) — 모듈 카탈로그(`locales/ko.json`·`en.json`). 영역 `<module_id>.cutscene.<script_id>.<n>`은 DATA_MODEL §3.2 예약 영역 추가 제안(GAME_DESIGN §12.3 DM-GD-14) |
| 언제 재생 | W1 허브 **첫 진입 1회** = `progress.worlds.adventure_island.first_entered_at`이 비어 있을 때(DATA_MODEL §12.3), trigger `world_intro`. 재생을 시작할 때 값을 기록 — 건너뛰거나 도중에 꺼도 다시 강제로 보여 주지 않는다(UI_UX_SPEC §2.4) |
| 건너뛰기 · 다시 보기 | 첫 장면부터 언제든 ⏭ 건너뛰기. 다시 보기 = 월드맵 섬 카드 「이야기 다시 보기」(WF-03)·탐험 일지(WF-13) — 진행·보상·`first_entered_at`을 바꾸지 않는다(UI_UX_SPEC §2.4가 정본) |
| 훅이 없을 때 | 현재 계약: 컷신 훅을 쓸 수 없으면(OD-25 = 0종, `HOOK_LOAD_FAILED`, S-9) HookHost 기본 처리 = **컷신 없이 바로 허브**(UI_UX_SPEC §2.4, U-UX-20). **GAME_DESIGN 제안(DM-GD-14, U-UX-20 해소 후보)**: 새 필드 없이 키 규칙만으로 Core가 **같은 키의 대사를 그림 카드 위 자막으로 차례로** 보여 준다(`…cutscene.opening.<n>`을 1부터 없는 번호까지, 배경 = Core 기본 구름바다·하늘 팔레트 + 말하는 쪽 리그). 채택되면 OD-25 = 0종이어도 오프닝 이야기가 남는다 |

```json
{ "scripts": [ { "script_id": "opening", "hook": "cutscene", "path": "scripts/opening_cutscene.gd" } ] }
```

(위는 `modules/adventure_island/manifest.json`의 `scripts` 부분만 — 나머지 manifest 필드는 MODULE_SYSTEM 견본 형식. 스크립트는 연출만 하고 퍼즐·진행·저장에 닿지 않는다 — DATA_MODEL §9.5 S-1~S-9.)

| # | 장면(`CutsceneFacade`로 하는 연출) | 말하는 쪽 | 키 | 문장(ko 초안) |
|---|---|---|---|---|
| 1 | 구름바다 위 섬들, 블록바람이 블록을 실어 나름(카메라를 넓게) | 이야기(내레이션) | `adventure_island.cutscene.opening.1` | "구름바다 위, 블록바람이 블록을 실어 날라." |
| 2 | 밤, 꼬마 회오리구름 탱글이가 하품 → 재채기 | 이야기 | `adventure_island.cutscene.opening.2` | "어느 밤, 꼬마 구름 탱글이가 에—취!" |
| 3 | 블록이 흩어지고 섬 사이 바람길이 끊김 | 이야기 | `adventure_island.cutscene.opening.3` | "블록이 흩어지고, 바람길이 끊겼어." |
| 4 | 아침, 보코의 주머니에 블록 하나가 쏙(보코 손 동작) | 이야기 | `adventure_island.cutscene.opening.4` | "아침, 보코 주머니에 블록 하나가 쏙!" |
| 5 | 보코가 블록을 놓자 발밑 타일이 움직임 → 루미가 달려옴 | 루미 | `adventure_island.cutscene.opening.5` | "보코! 블록바람의 말을 할 수 있구나!" |
| 6 | 루미가 지도를 펼침 → 제목 "BoKo – Coding Adventure" → 허브(PlayerSpawn)로 | 루미 | `adventure_island.cutscene.opening.6` | "엉킨 걸 풀면 바람길이 다시 이어질 거야." |

- 문구 규칙: 말풍선 ≤ 40자·≤ 2문장·문장 ≤ 30자(UI_UX_SPEC §1.3·UX-R13) — 6줄 모두 ≤ 2문장, 가장 긴 줄 24자. 탱글이는 악당이 아니다(GAME_DESIGN §2.2 — 무섭거나 처벌하는 장면 없음).
- 컷신이 끝나면(또는 건너뛰면) 보코가 착륙 광장에 내려앉고 루미가 바로 앞에서 `!` — m01 대화(§2.2)로 이어진다(GAME_DESIGN §8.4).

---

## 3. 허브 — 모험섬 (탐험 모드)

GAME_DESIGN §4.1의 구성을 따른다. 마커 노드 이름(`^[A-Z][A-Za-z0-9]*$`, DATA_MODEL §8.2.2):

| 마커 | 위치(대략, 허브 중심 기준 m) | 용도 |
|---|---|---|
| `PlayerSpawn` | (0, 0) 착륙 광장 | 시작·월드맵에서 들어올 때 |
| `NpcLumi` | (−6, −12) 지도탑 아래 | m01·m02·m05 |
| `NpcBau` | (−14, −4) 끊긴 다리 앞 | m03 |
| `NpcSol` | (10, 6) 빵집 문 앞 | m04 |
| `MissionBoard` | (4, −2) 광장 게시판 | 스테이지 바로 고르기 |
| `WindRoadGate` | (0, −20) 섬 북쪽 끝 | 바람길 정거장(W2로). 바람 리본 `WindRoadRibbon`은 **s10 완료(= W2 해금)** 때 보임 — `hub.state_props`(DM §8.2.2) |
| `FlagWaving` · `LumiMapOnTower` · `BridgeFixed` · `BokoStatue` | 광장 · 지도탑 · 끊긴 다리 · 지도탑 옆 | 미션 완료로 보이는 허브 소품(`hub.state_props`, GAME_DESIGN §4.1.6) |
| `Bell01`~`Bell08` | 아래 표 | 바람방울(DM-GD-03 — `hub.collectibles`, v0.4.1). 마커 = 방울 고리 자리(방울은 그 아래로 매달림) — 서는 면 위 약 1.3 m |

| 바람방울 | 숨은 곳 | 필요한 몸놀림 | 마커 (x, y, z) |
|---|---|---|---|
| Bell01 | 착륙 광장 분수 위 | 점프 | (−3.25, 2.4, 3.0) |
| Bell02 | 빵집 뒤 땅(v0.4.1 — 지붕은 오를 발판이 없고 허브 소품은 P4-W 제안 그대로라 통·차양을 더하지 않음) | 둘러보기 | (10, 1.3, 11.8) |
| Bell03 | 지도탑 뒤 북쪽 절벽 끝 | 가장자리 걷기 | (−8, 1.3, −20.5) |
| Bell04 | 연못 징검돌 끝 | 점프 3회 | (7, 1.45, 15.8) |
| Bell05 | 큰 나무(T8) 뒤 | 둘러보기 | (18.3, 1.3, 8.9) |
| Bell06 | m03 완료 후 이어진 다리 너머 전망대 섬(`visible_when` m03) | 미션 진행 | (−32.5, 1.3, −4) |
| Bell07 | 나무 T3·T4 사이 좁은 틈(v0.4.1 — '바위 기둥'은 허브에 없어 나무 틈으로) | 걷기 | (13.75, 1.3, −1.0) |
| Bell08 | 남쪽 가장자리 바위 L4 꼭대기(v0.4.1 — '섬 아래 매달린 바위'는 허브에 없어 가장자리 바위로) | 점프 | (−0.5, 1.95, 19.5) |

놓을 자리 점검(v0.4.1): `tools/development/content/bell_spot_check.gd`가 제품 허브를 띄워 보코 몸(캡슐 반지름 0.3 · 높이 0.9 · 오르기 0.3 · 점프 1.1 · 경사 46°)으로 걸을 수 있는 면을 넓혀 가며 마커마다 '방울이 묻히지 않음 · 수평 0.8 m 안 · 0.3~1.8 m 아래에 닿는 서는 면'을 본다 — 처음 상태 7(Bell06은 숨김) · 네 섬 완료 상태 8 모두 통과.

허브 변화(GAME_DESIGN §4.1.6 표)와 탱글이 카메오: m04 수락 후 빵집 굴뚝 위에 탱글이가 잠깐 나타났다가 구름 속으로 숨는다(컷신 아님 — 지나가는 연출).

---

## 4. 스테이지 상세 (완전 명세)

### 4.0 요약

| # | stage_id | 제목 (ko / en) | 종류 | 미션 | 개념 · 새 블록 | 보드 | 목표 | par 블록/명령 | 도전 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `s01` | 첫 걸음 / First Steps | tutorial | `m01` | 순서대로 실행 · 앞으로 가기 · `move_forward` | 3×3 | 도착 | 2 / 2 |  |
| 2 | `s02` | 빙글 돌아서 / Turn Around | tutorial | `m01` | 방향 전환(오른쪽) · `turn_right`, `turn_left`(팔레트 등장) | 3×3 | 도착 | 5 / 5 |  |
| 3 | `s03` | 보물을 찾아라 / Find the Treasure | normal | `m02` | 상호작용(줍기) · 왼쪽으로 돌기 · `interact` | 4×3 | 보석 모두 | 6 / 6 |  |
| 4 | `s04` | 한 번에 쭉! / All the Way | normal | `m02` | 블록 줄이기 — `steps` 숫자 바꾸기(최적화의 첫걸음) · `move_forward`의 `steps` | 6×5 | 도착 | 3 / 10 |  |
| 5 | `s05` | 뒷걸음 동굴 / Backstep Cave | normal | `m02` | 뒤로 가기(돌아서지 않고 나오기) · `move_backward` | 6×3 | 보석 모두 + 도착 | 7 / 12 |  |
| 6 | `s06` | 폴짝 언덕 / Hop Hill | normal | `m03` | 점프(높이 한 칸 오르내리기) · `jump` | 7×3 | 보석 모두 + 도착 | 7 / 7 |  |
| 7 | `s07` | 다리를 건너라 / Cross the Bridge | normal | `m03` | 순서가 중요해(스위치 먼저) · 상호작용(스위치) · (새 블록 없음) `interact`의 두 번째 쓰임 | 7×3 | 도착 | 7 / 11 |  |
| 8 | `s08` | 바위를 피해서 / Around the Rocks | normal | `m03` | 간단한 경로 찾기 · — | 7×6 | 도착 | 7 / 14 |  |
| 9 | `s09` | 할머니께 빵 배달 / Bread for Grandma | normal | `m04` | 상호작용(전달) · 들고 가기 · (새 블록 없음) `interact`의 세 번째 쓰임 | 5×4 | 전달 | 6 / 8 |  |
| 10 | `s10` | 숨쉬는 구름 발판 / Breathing Clouds | normal | `m04` | 기다리기(때 맞추기) · `wait` — 구름 발판 `timed_platform`(D-031) | 7×3 | 도착 | 4 / 8 |  |
| 11 | `s11` | 섬 한 바퀴 / Around the Island | normal | `m05` | 종합 응용(줍기·점프·스위치·전달) — 선택 종합 · — | 7×6 | 전달 + 보석 모두 | 12 / 14 |  |
| 12 | `s12` | 보물섬 대모험 / Treasure Island Quest | challenge | `m05` | 최적화된 명령 작성(L5) · 경로 순서 정하기 · —(도전) | 6×6 | 보석 모두 + 도착 | 13 / 23 | ★ 도전 |

보코 시작 방향 곡선(GAME_DESIGN §3.2): s01~s04 `N`(카메라를 등짐) → s05~s07 `E` → s07에서 처음 `S`를 보며 회전(스위치에서 나올 때) → s08~ 섞임.
별 기준: 모든 스테이지 `two_star_block_slack = 2`, `par.commands` 사용(GAME_DESIGN §7.2). 실행 한도: 스테이지마다 `execution_limits.max_commands = max(50, 3 × par.commands)`(CODING_ENGINE §7.1 권고). 보상: 일반·튜토리얼은 Core 기본(첫 성공 코인 10·XP 20, 새 별당 5·5), s12는 도전 보상(30·50, 새 별당 10·10).
보석 총 7개(s03·s05·s06·s11 각 1, s12 3), 코인 15개(모두 par 경로 위 — 검증 항목).

### 4.1 `adventure_island.s01` 첫 걸음 / First Steps — 튜토리얼

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m01` · 루미 |
| 미션 이야기 | 깃발 앞에서 루미가 손을 흔든다. "보코, 여기까지 와 볼래?" |
| 가르치는 개념 | 순서대로 실행 · 앞으로 가기 |
| 새 블록 | `move_forward` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록 카드(ko 초안) | "'앞으로 가기' — 누를 때마다 한 칸씩!" |
| 보드 | 3×3, 카메라 `iso_default` |
| 시작 | [1, 2], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `reach` [1, 0] |
| par | 블록 **2** · 명령 **2** → ★★★ 블록 ≤ 2 ∧ 명령 ≤ 2 / ★★ 블록 ≤ 4 / ★ 성공 |
| 성공 말풍선 | "와, 네가 시킨 대로 갔어!" |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012
z=0  _G_
z=1  _c_
z=2  _^_
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 깃발까지 몇 칸일까? 손가락으로 세어 봐! | 칸 [[1, 0]] 빛내기 |
| 2 | '앞으로 가기' 블록 하나 = 한 칸이야. | 블록 `move_forward` 빛내기 |
| 3 | 첫 블록은 이거야(흐린 블록 1개). 몇 개 더 필요할까? | 기준 해답 앞 1블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) | 성공 ★3 · 블록 2 · 명령 2 | 성공 ★3 · 블록 2 · 명령 2 | ✅ |
| `extra_block` | 앞으로(1) → 앞으로(1) → 앞으로(1) | 성공 ★2 · 블록 3 · 명령 2 | 성공 ★2 · 블록 3 · 명령 2 | ✅ |
| `fail_short` | 앞으로(1) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 1 · 명령 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(2, 2)** (`steps` 1~1 (input_limits)) → par와 일치.

튜토리얼 단계(`tutorial`, 문장은 §8 처음 10분과 같은 톤):

| step_id | `text_key` | 문장(ko 초안) | 강조(`highlight.ui` — 값은 UI_UX_SPEC §5.12) | 다음으로(`advance_on`) |
|---|---|---|---|---|
| `t1` | `adventure_island.tutorial.s01.1` | 보코한테 할 일을 알려 줘! 이 블록을 눌러 봐. | `palette_block:move_forward`  | `block_added` |
| `t2` | `adventure_island.tutorial.s01.2` | 한 번 더! 깃발까지 두 칸이야. | `palette_block:move_forward` 칸 [[1, 0]] | `block_added` |
| `t3` | `adventure_island.tutorial.s01.3` | 준비 끝! [실행]을 눌러 봐. | `run_button`  | `run_started` |
| `t4` | `adventure_island.tutorial.s01.4` | 보코가 네 말대로 움직여! | —  | `stage_succeeded` |

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s01.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s01",
  "mission_id": "adventure_island.m01",
  "kind": "tutorial",
  "title_key": "adventure_island.stage.s01.title",
  "briefing_key": "adventure_island.stage.s01.briefing",
  "success_key": "adventure_island.stage.s01.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [3, 3], "tiles": ["_G_", "_._", "_._"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [1, 1]}],
  "actor": {"start": {"cell": [1, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_goals_met", "list": [{"type": "reach", "cell": [1, 0]}]},
  "palette": {"blocks": ["move_forward"], "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}},
  "starter_program": null,
  "par": {"blocks": 2, "commands": 2},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s01.hint.1", "highlight_cells": [[1, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s01.hint.2", "highlight_blocks": ["move_forward"]},
    {"level": 3, "text_key": "adventure_island.stage.s01.hint.3", "reveal_solution_prefix": 1}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 2, "commands_executed": 2},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 3,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "튜토리얼 그대로"
    },
    {
      "solution_id": "extra_block",
      "expect": {"success": true, "stars": 2, "blocks_used": 3, "commands_executed": 2},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "신나서 세 번 누름 — on_goals_met: 깃발에 닿는 순간 성공(세 번째 블록은 실행 안 함, R2-012)"
    },
    {
      "solution_id": "fail_short",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}}]
      },
      "note": "한 칸 모자람 — 목표 미달(reach) 설명 테스트"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": [
    {
      "step_id": "t1",
      "text_key": "adventure_island.tutorial.s01.1",
      "highlight": {"ui": "palette_block:move_forward", "cells": []},
      "advance_on": "block_added"
    },
    {
      "step_id": "t2",
      "text_key": "adventure_island.tutorial.s01.2",
      "highlight": {"ui": "palette_block:move_forward", "cells": [[1, 0]]},
      "advance_on": "block_added"
    },
    {
      "step_id": "t3",
      "text_key": "adventure_island.tutorial.s01.3",
      "highlight": {"ui": "run_button", "cells": []},
      "advance_on": "run_started"
    },
    {
      "step_id": "t4",
      "text_key": "adventure_island.tutorial.s01.4",
      "highlight": {"ui": null, "cells": []},
      "advance_on": "stage_succeeded"
    }
  ]
}
```
</details>

### 4.2 `adventure_island.s02` 빙글 돌아서 / Turn Around — 튜토리얼

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m01` · 루미 |
| 미션 이야기 | 길이 꺾였다. "깃발은 저기 오른쪽이야!" |
| 가르치는 개념 | 방향 전환(오른쪽) |
| 새 블록 | `turn_right`, `turn_left`(팔레트 등장) |
| 학습 목표 · level | `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록이 2개인 이유(QD-7) | `turn_left`·`turn_right`는 한 쌍 — 하나만 있으면 '어느 쪽으로 돌까?'를 고르는 이 스테이지의 학습(발밑 화살표·회전 궤적)이 사라진다. 꼭 필요한 블록은 `turn_right` 하나(`turn_left`는 s03에서 처음 꼭 필요) |
| 새 블록 카드(ko 초안) | "'돌기' — 제자리에서 몸만 빙글! 발밑 화살표를 봐." |
| 보드 | 3×3, 카메라 `iso_default` |
| 시작 | [0, 2], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `reach` [2, 0] |
| par | 블록 **5** · 명령 **5** → ★★★ 블록 ≤ 5 ∧ 명령 ≤ 5 / ★★ 블록 ≤ 7 / ★ 성공 |
| 성공 말풍선 | "빙글! 이제 어디든 갈 수 있겠다." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012
z=0  .cG
z=1  .__
z=2  ^__
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [1, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 길 끝에서 보코는 어느 쪽을 봐야 깃발이 보일까? | 칸 [[0, 0]] 빛내기 |
| 2 | '오른쪽으로 돌기'는 제자리에서 몸만 돌아. 발밑 화살표를 봐! | 블록 `turn_right` 빛내기 |
| 3 | 앞 두 블록은 그대로(흐린 블록 2개). 그다음은? | 기준 해답 앞 2블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) → 오른쪽 → 앞으로(1) → 앞으로(1) | 성공 ★3 · 블록 5 · 명령 5 | 성공 ★3 · 블록 5 · 명령 5 | ✅ |
| `fail_wrong_turn` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) | 실패 `fell_void` | 실패 `fell_void` (블록 4 · 명령 4) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(5, 5)** (`steps` 1~1 (input_limits)) → par와 일치.

튜토리얼 단계(`tutorial`, 문장은 §8 처음 10분과 같은 톤):

| step_id | `text_key` | 문장(ko 초안) | 강조(`highlight.ui` — 값은 UI_UX_SPEC §5.12) | 다음으로(`advance_on`) |
|---|---|---|---|---|
| `t1` | `adventure_island.tutorial.s02.1` | 블록이 벌써 있네! [실행]을 눌러 볼까? | `run_button` 칸 [[0, 0]] | `run_finished` |
| `t2` | `adventure_island.tutorial.s02.2` | 깃발은 오른쪽! 이 블록을 끌어다 붙여 봐. | `palette_block:turn_right`  | `block_added` |
| `t3` | `adventure_island.tutorial.s02.3` | 앞으로 두 칸 더 붙이고 [실행]! | `palette_block:move_forward` 칸 [[2, 0]] | `run_started` |
| `t4` | `adventure_island.tutorial.s02.4` | 빙글 돌아서 깃발까지! | —  | `stage_succeeded` |

시작 프로그램(`starter_program`): 앞으로(1) → 앞으로(1) (잠금 없음 — 아이가 고칠 수 있다)

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s02.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s02",
  "mission_id": "adventure_island.m01",
  "kind": "tutorial",
  "title_key": "adventure_island.stage.s02.title",
  "briefing_key": "adventure_island.stage.s02.briefing",
  "success_key": "adventure_island.stage.s02.success",
  "learning": {
    "objectives": ["adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [3, 3], "tiles": ["..G", ".__", ".__"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [1, 0]}],
  "actor": {"start": {"cell": [0, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_goals_met", "list": [{"type": "reach", "cell": [2, 0]}]},
  "palette": {
    "blocks": ["move_forward", "turn_left", "turn_right"],
    "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}
  },
  "starter_program": {
    "format": "boko.program",
    "schema_version": 1,
    "next_node_seq": 3,
    "variables": [],
    "functions": [],
    "main": [
      {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
      {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}}
    ]
  },
  "par": {"blocks": 5, "commands": 5},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s02.hint.1", "highlight_cells": [[0, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s02.hint.2", "highlight_blocks": ["turn_right"]},
    {"level": 3, "text_key": "adventure_island.stage.s02.hint.3", "reveal_solution_prefix": 2}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 5, "commands_executed": 5},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_wrong_turn",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "왼쪽/오른쪽 혼동 — 회전 궤적·발밑 화살표 설명 테스트"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": [
    {
      "step_id": "t1",
      "text_key": "adventure_island.tutorial.s02.1",
      "highlight": {"ui": "run_button", "cells": [[0, 0]]},
      "advance_on": "run_finished"
    },
    {
      "step_id": "t2",
      "text_key": "adventure_island.tutorial.s02.2",
      "highlight": {"ui": "palette_block:turn_right", "cells": []},
      "advance_on": "block_added"
    },
    {
      "step_id": "t3",
      "text_key": "adventure_island.tutorial.s02.3",
      "highlight": {"ui": "palette_block:move_forward", "cells": [[2, 0]]},
      "advance_on": "run_started"
    },
    {
      "step_id": "t4",
      "text_key": "adventure_island.tutorial.s02.4",
      "highlight": {"ui": null, "cells": []},
      "advance_on": "stage_succeeded"
    }
  ]
}
```
</details>

### 4.3 `adventure_island.s03` 보물을 찾아라 / Find the Treasure — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 루미의 지도에 X 표시! "보석을 찾아 와 줘." — 원문 예시 미션 「보물을 찾아라」 |
| 가르치는 개념 | 상호작용(줍기) · 왼쪽으로 돌기 |
| 새 블록 | `interact` |
| 학습 목표 · level | `obj_interact`, `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right`, `interact` |
| 입력 제한 | `palette.input_limits` `move_forward.steps` 1~1 — 숫자 칩을 숨기고 한 블록 = 한 칸으로 고정(DATA_MODEL §7.6, DM-GD-10 채택) |
| 새 블록 카드(ko 초안) | "보석은 손으로 꺼내야 해! 보석 위에서 '손'." |
| 보드 | 4×3, 카메라 `iso_default` |
| 시작 | [3, 2], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem |
| par | 블록 **6** · 명령 **6** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 6 / ★★ 블록 ≤ 8 / ★ 성공 |
| 성공 말풍선 | "반짝! 첫 보물이야." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123
z=0  _*..
z=1  ___c
z=2  ___^
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [1, 0] | — |
| `coin_1` | `coin` | [3, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 보석이 있는 칸에 서야 주울 수 있어. | 칸 [[1, 0]] 빛내기 |
| 2 | 보석 위에서 '손(상호작용)' 블록! | 블록 `interact` 빛내기 |
| 3 | 앞 세 블록(흐린 블록). 보석까지 남은 길과 줍기는? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) → 앞으로(1) → 상호작용 | 성공 ★3 · 블록 6 · 명령 6 | 성공 ★3 · 블록 6 · 명령 6 | ✅ |
| `fail_forgot_pickup` | 앞으로(1) → 앞으로(1) → 왼쪽 → 앞으로(1) → 앞으로(1) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 5 · 명령 5) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(6, 6)** (`steps` 1~1 (input_limits)) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s03.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s03",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s03.title",
  "briefing_key": "adventure_island.stage.s03.briefing",
  "success_key": "adventure_island.stage.s03.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [4, 3], "tiles": ["_...", "___.", "___."]},
  "entities": [{"id": "gem_1", "type": "gem", "cell": [1, 0]}, {"id": "coin_1", "type": "coin", "cell": [3, 1]}],
  "actor": {"start": {"cell": [3, 2], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}]
  },
  "palette": {
    "blocks": ["move_forward", "turn_left", "turn_right", "interact"],
    "input_limits": {"move_forward.steps": {"min": 1, "max": 1}}
  },
  "starter_program": null,
  "par": {"blocks": 6, "commands": 6},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s03.hint.1", "highlight_cells": [[1, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s03.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s03.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 6, "commands_executed": 6},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n6", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_forgot_pickup",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "보석 위에 섰지만 줍지 않음"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.4 `adventure_island.s04` 한 번에 쭉! / All the Way — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 길고 곧은 징검다리 길. "블록 숫자를 바꾸면 한 번에 여러 칸 갈 수 있어!" |
| 가르치는 개념 | 블록 줄이기 — `steps` 숫자 바꾸기(최적화의 첫걸음) |
| 새 블록 | `move_forward`의 `steps` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `turn_left`, `turn_right`, `interact` |
| 새 블록 카드(ko 초안) | "숫자를 바꾸면 한 블록으로 여러 칸!" |
| 보드 | 6×5, 카메라 `iso_default` |
| 시작 | [0, 4], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [5, 0] |
| par | 블록 **3** · 명령 **10** → ★★★ 블록 ≤ 3 ∧ 명령 ≤ 10 / ★★ 블록 ≤ 5 / ★ 성공 |
| 성공 말풍선 | "블록 3개로 열 걸음! 똑똑한 길잡이네." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  ...c.G
z=1  ._____
z=2  c_____
z=3  ._____
z=4  ^_____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `coin_1` | `coin` | [0, 2] | — |
| `coin_2` | `coin` | [3, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 곧은 길이 두 개야. 각각 몇 칸일까? | 칸 [[0, 0]] 빛내기 |
| 2 | '앞으로 가기'의 숫자를 눌러 바꿔 봐. | 블록 `move_forward` 빛내기 |
| 3 | 첫 블록(흐린 블록 1개). 숫자를 잘 봐! | 기준 해답 앞 1블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(4) → 오른쪽 → 앞으로(5) | 성공 ★3 · 블록 3 · 명령 10 | 성공 ★3 · 블록 3 · 명령 10 | ✅ |
| `one_by_one` | 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) → 오른쪽 → 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) → 앞으로(1) | 성공 ★1 · 블록 10 · 명령 10 | 성공 ★1 · 블록 10 · 명령 10 | ✅ |
| `fail_too_far` | 앞으로(5) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 5) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(3, 10)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s04.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s04",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s04.title",
  "briefing_key": "adventure_island.stage.s04.briefing",
  "success_key": "adventure_island.stage.s04.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [6, 5], "tiles": [".....G", "._____", "._____", "._____", "._____"]},
  "entities": [{"id": "coin_1", "type": "coin", "cell": [0, 2]}, {"id": "coin_2", "type": "coin", "cell": [3, 0]}],
  "actor": {"start": {"cell": [0, 4], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [5, 0]}]},
  "palette": {"blocks": ["move_forward", "turn_left", "turn_right", "interact"]},
  "starter_program": null,
  "par": {"blocks": 3, "commands": 10},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s04.hint.1", "highlight_cells": [[0, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s04.hint.2", "highlight_blocks": ["move_forward"]},
    {"level": 3, "text_key": "adventure_island.stage.s04.hint.3", "reveal_solution_prefix": 1}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 3, "commands_executed": 10},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 4,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 5}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "one_by_one",
      "expect": {"success": true, "stars": 1, "blocks_used": 10, "commands_executed": 10},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 11,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "turn_right"},
          {"node_id": "n6", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 1}}
        ]
      },
      "note": "steps를 안 쓰면 1별 — 숫자 바꾸기 동기"
    },
    {
      "solution_id": "fail_too_far",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 5}}]
      },
      "note": "칸 수 세기 실수"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.5 `adventure_island.s05` 뒷걸음 동굴 / Backstep Cave — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m02` · 루미 |
| 미션 이야기 | 바위 틈 막다른 끝에 보석이 있다. "보석만 쏙 꺼내고 뒷걸음으로 나와!" |
| 가르치는 개념 | 뒤로 가기(돌아서지 않고 나오기) |
| 새 블록 | `move_backward` |
| 학습 목표 · level | `obj_move`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `interact` |
| 새 블록 카드(ko 초안) | "'뒤로 가기' — 보는 방향은 그대로, 뒷걸음!" |
| 보드 | 6×3, 카메라 `iso_default` |
| 시작 | [0, 2], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [5, 2] |
| par | 블록 **7** · 명령 **12** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 12 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "뒷걸음 성공! 게처럼 나왔어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  __#*#_
z=1  __#.#_
z=2  >c...G
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [3, 0] | — |
| `coin_1` | `coin` | [1, 2] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 보석을 주운 뒤, 꼭 몸을 돌려야 할까? | 칸 [[3, 0]] 빛내기 |
| 2 | '뒤로 가기'는 보는 방향은 그대로 두고 뒤로 걸어. | 블록 `move_backward` 빛내기 |
| 3 | 보석을 줍기까지(흐린 블록 3개). 나오는 길은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 뒤로(2) → 오른쪽 → 앞으로(2) | 성공 ★3 · 블록 7 · 명령 12 | 성공 ★3 · 블록 7 · 명령 12 | ✅ |
| `turn_around` | 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 오른쪽 → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(2) | 성공 ★2 · 블록 9 · 명령 14 | 성공 ★2 · 블록 9 · 명령 14 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 12)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s05.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s05",
  "mission_id": "adventure_island.m02",
  "kind": "normal",
  "title_key": "adventure_island.stage.s05.title",
  "briefing_key": "adventure_island.stage.s05.briefing",
  "success_key": "adventure_island.stage.s05.success",
  "learning": {
    "objectives": ["adventure_island.obj_move", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [6, 3], "tiles": ["__#.#_", "__#.#_", ".....G"]},
  "entities": [{"id": "gem_1", "type": "gem", "cell": [3, 0]}, {"id": "coin_1", "type": "coin", "cell": [1, 2]}],
  "actor": {"start": {"cell": [0, 2], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 2]}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 12},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s05.hint.1", "highlight_cells": [[3, 0]]},
    {"level": 2, "text_key": "adventure_island.stage.s05.hint.2", "highlight_blocks": ["move_backward"]},
    {"level": 3, "text_key": "adventure_island.stage.s05.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 12},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_left"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "move_backward", "params": {"steps": 2}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 9, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_left"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "turn_right"},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n8", "block_id": "turn_left"},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "뒤로 돌아 나오면 2별"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.6 `adventure_island.s06` 폴짝 언덕 / Hop Hill — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 바우: "언덕 꼭대기 보석을 가져다줘. 튼튼!" |
| 가르치는 개념 | 점프(높이 한 칸 오르내리기) |
| 새 블록 | `jump` |
| 학습 목표 · level | `obj_jump`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 새 블록 카드(ko 초안) | "'점프' — 앞 칸으로 폴짝, 한 칸 높이까지!" |
| 보드 | 7×3 (높이 있음), 카메라 `iso_low` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [6, 1] |
| par | 블록 **7** · 명령 **7** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 7 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "폴짝폴짝! 언덕도 문제없어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456    높이
z=0  _______    0000000
z=1  >c..*.G    0012210
z=2  _______    0000000
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [4, 1] | — |
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 높은 칸에는 걸어서 못 올라가. 보코가 '콩' 부딪힌 곳을 봐. | 칸 [[2, 1], [3, 1]] 빛내기 |
| 2 | '점프'는 앞 칸으로 한 칸 위·아래로 이동해. | 블록 `jump` 빛내기 |
| 3 | 언덕을 오르기까지(흐린 블록 3개). 내려가는 길은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 점프 → 점프 → 앞으로(1) → 상호작용 → 점프 → 점프 | 성공 ★3 · 블록 7 · 명령 7 | 성공 ★3 · 블록 7 · 명령 7 | ✅ |
| `fail_walk_into_hill` | 앞으로(6) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 1 · 명령 2, 경고 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 7)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s06.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s06",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s06.title",
  "briefing_key": "adventure_island.stage.s06.briefing",
  "success_key": "adventure_island.stage.s06.success",
  "learning": {
    "objectives": ["adventure_island.obj_jump", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {
    "size": [7, 3],
    "tiles": ["_______", "......G", "_______"],
    "heights": ["0000000", "0012210", "0000000"]
  },
  "entities": [{"id": "gem_1", "type": "gem", "cell": [4, 1]}, {"id": "coin_1", "type": "coin", "cell": [1, 1]}],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [6, 1]}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 7},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s06.hint.1", "highlight_cells": [[2, 1], [3, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s06.hint.2", "highlight_blocks": ["jump"]},
    {"level": 3, "text_key": "adventure_island.stage.s06.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 7},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "jump"},
          {"node_id": "n3", "block_id": "jump"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "jump"},
          {"node_id": "n7", "block_id": "jump"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_walk_into_hill",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "높이가 다른 칸으로 걸어가면 '콩'(경고) — 언덕 밑에서 멈춤"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_low", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.7 `adventure_island.s07` 다리를 건너라 / Cross the Bridge — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 바우: "다리 스위치를 꾹 밟아야 다리가 펼쳐져!" — 원문 예시 미션 「다리를 건너라」 |
| 가르치는 개념 | 순서가 중요해(스위치 먼저) · 상호작용(스위치) |
| 새 블록 | (새 블록 없음) `interact`의 두 번째 쓰임 |
| 학습 목표 · level | `obj_interact`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 7×3, 카메라 `iso_default` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 1] |
| par | 블록 **7** · 명령 **11** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 11 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "다리가 이어졌다! 바우가 엄지척." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  _______
z=1  >..==cG
z=2  __s____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `sw_1` | `switch` | [2, 2] | links=["br_1", "br_2"] |
| `br_1` | `bridge` | [3, 1] | state=retracted, orientation="EW" |
| `br_2` | `bridge` | [4, 1] | state=retracted, orientation="EW" |
| `coin_1` | `coin` | [5, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 다리는 언제 펼쳐질까? 스위치는 어디 있지? | 칸 [[2, 2]] 빛내기 |
| 2 | 스위치 위에 서서 '손' 블록. 그다음 다리로! | 블록 `interact` 빛내기 |
| 3 | 스위치까지(흐린 블록 3개). 그다음 순서는? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 오른쪽 → 앞으로(1) → 상호작용 → 뒤로(1) → 왼쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 11 | 성공 ★3 · 블록 7 · 명령 11 | ✅ |
| `fail_no_switch` | 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 3) | ✅ |
| `turn_around` | 앞으로(2) → 오른쪽 → 앞으로(1) → 상호작용 → 왼쪽 → 왼쪽 → 앞으로(1) → 오른쪽 → 앞으로(4) | 성공 ★2 · 블록 9 · 명령 13 | 성공 ★2 · 블록 9 · 명령 13 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 11)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s07.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s07",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s07.title",
  "briefing_key": "adventure_island.stage.s07.briefing",
  "success_key": "adventure_island.stage.s07.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 3], "tiles": ["_______", "...__.G", "__.____"]},
  "entities": [
    {"id": "sw_1", "type": "switch", "cell": [2, 2], "params": {"links": ["br_1", "br_2"]}},
    {
      "id": "br_1",
      "type": "bridge",
      "cell": [3, 1],
      "state": "retracted",
      "params": {"orientation": "EW"}
    },
    {
      "id": "br_2",
      "type": "bridge",
      "cell": [4, 1],
      "state": "retracted",
      "params": {"orientation": "EW"}
    },
    {"id": "coin_1", "type": "coin", "cell": [5, 1]}
  ],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 1]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 11},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s07.hint.1", "highlight_cells": [[2, 2]]},
    {"level": 2, "text_key": "adventure_island.stage.s07.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s07.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 11},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "move_backward", "params": {"steps": 1}},
          {"node_id": "n6", "block_id": "turn_left"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_no_switch",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "다리를 펼치지 않고 건넘"
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 9, "commands_executed": 13},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 10,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n4", "block_id": "interact"},
          {"node_id": "n5", "block_id": "turn_left"},
          {"node_id": "n6", "block_id": "turn_left"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n8", "block_id": "turn_right"},
          {"node_id": "n9", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.8 `adventure_island.s08` 바위를 피해서 / Around the Rocks — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m03` · 바우 |
| 미션 이야기 | 공사장 바위와 연못 사이로 깃발까지. — 원문 예시 미션 「장애물을 피해 목적지에 도착하라」 |
| 가르치는 개념 | 간단한 경로 찾기 |
| 새 블록 | — |
| 학습 목표 · level | `obj_pathfinding`, `obj_turn`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 7×6, 카메라 `iso_default` |
| 시작 | [0, 5], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 0] |
| par | 블록 **7** · 명령 **14** → ★★★ 블록 ≤ 7 ∧ 명령 ≤ 14 / ★★ 블록 ≤ 9 / ★ 성공 |
| 성공 말풍선 | "바위도 연못도 척척 피했어!" |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  ~~..c.G
z=1  ~~.#o.#
z=2  ..c~...
z=3  .o.~.o.
z=4  ...#...
z=5  ^.o....
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `rock_1` | `obstacle` | [4, 1] | variant="rock" |
| `rock_2` | `obstacle` | [1, 3] | variant="rock" |
| `rock_3` | `obstacle` | [5, 3] | variant="crate" |
| `rock_4` | `obstacle` | [2, 5] | variant="crate" |
| `coin_1` | `coin` | [2, 2] | — |
| `coin_2` | `coin` | [4, 0] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 깃발까지 가는 길을 손가락으로 먼저 따라가 봐. | 칸 [[2, 4], [2, 0]] 빛내기 |
| 2 | 길이 꺾이는 곳마다 돌기 블록이 하나 필요해. | 블록 `turn_right`, `turn_left` 빛내기 |
| 3 | 처음 세 블록(흐린 블록). 다음에 꺾을 곳은? | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(1) → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(4) → 오른쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 14 | 성공 ★3 · 블록 7 · 명령 14 | ✅ |
| `fail_pond` | 앞으로(4) | 실패 `fell_water` | 실패 `fell_water` (블록 1 · 명령 4) | ✅ |
| `long_way` | 앞으로(3) → 오른쪽 → 앞으로(2) → 왼쪽 → 앞으로(2) → 오른쪽 → 앞으로(4) | 성공 ★3 · 블록 7 · 명령 14 | 성공 ★3 · 블록 7 · 명령 14 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(7, 14)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s08.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s08",
  "mission_id": "adventure_island.m03",
  "kind": "normal",
  "title_key": "adventure_island.stage.s08.title",
  "briefing_key": "adventure_island.stage.s08.briefing",
  "success_key": "adventure_island.stage.s08.success",
  "learning": {
    "objectives": ["adventure_island.obj_pathfinding", "adventure_island.obj_turn", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 6], "tiles": ["~~....G", "~~.#..#", "...~...", "...~...", "...#...", "......."]},
  "entities": [
    {"id": "rock_1", "type": "obstacle", "cell": [4, 1], "params": {"variant": "rock"}},
    {"id": "rock_2", "type": "obstacle", "cell": [1, 3], "params": {"variant": "rock"}},
    {"id": "rock_3", "type": "obstacle", "cell": [5, 3], "params": {"variant": "crate"}},
    {"id": "rock_4", "type": "obstacle", "cell": [2, 5], "params": {"variant": "crate"}},
    {"id": "coin_1", "type": "coin", "cell": [2, 2]},
    {"id": "coin_2", "type": "coin", "cell": [4, 0]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 0]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 7, "commands": 14},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s08.hint.1", "highlight_cells": [[2, 4], [2, 0]]},
    {
      "level": 2,
      "text_key": "adventure_island.stage.s08.hint.2",
      "highlight_blocks": ["turn_right", "turn_left"]
    },
    {"level": 3, "text_key": "adventure_island.stage.s08.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 1}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_pond",
      "expect": {"success": false, "failure_code": "fell_water"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 4}}]
      },
      "note": "왼쪽 연못으로 곧장"
    },
    {
      "solution_id": "long_way",
      "expect": {"success": true, "stars": 3, "blocks_used": 7, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 8,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": "다른 길도 같은 par — 창의적 해답"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.9 `adventure_island.s09` 할머니께 빵 배달 / Bread for Grandma — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m04` · 솔 할머니 |
| 미션 이야기 | 솔 할머니: "빵 바구니를 내게 가져다주겠니?" — 원문 예시 미션 「NPC에게 아이템을 전달하라」 |
| 가르치는 개념 | 상호작용(전달) · 들고 가기 |
| 새 블록 | (새 블록 없음) `interact`의 세 번째 쓰임 |
| 학습 목표 · level | `obj_interact`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `interact` |
| 보드 | 5×4, 카메라 `iso_default` |
| 시작 | [0, 3], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `deliver` package → `npc_sol` |
| par | 블록 **6** · 명령 **8** → ★★★ 블록 ≤ 6 ∧ 명령 ≤ 8 / ★★ 블록 ≤ 8 / ★ 성공 |
| 성공 말풍선 | "고맙구나, 우리 보코! 따끈따끈하네." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     01234
z=0  __N__
z=1  pc.__
z=2  .____
z=3  ^____
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `pkg_1` | `package` | [0, 1] | — |
| `npc_sol` | `npc` | [2, 0] | npc_id="adventure_island.npc_sol", accepts=["package"], line_key="adventure_island.npc.npc_sol.board_line" |
| `coin_1` | `coin` | [1, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 할머니께 드리려면 먼저 무엇을 들고 있어야 할까? | 칸 [[0, 1], [2, 1]] 빛내기 |
| 2 | 할머니를 마주 보고 '손' 블록! | 블록 `interact` 빛내기 |
| 3 | 바구니를 줍기까지(흐린 블록 3개). | 기준 해답 앞 3블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 상호작용 → 오른쪽 → 앞으로(2) → 왼쪽 → 상호작용 | 성공 ★3 · 블록 6 · 명령 8 | 성공 ★3 · 블록 6 · 명령 8 | ✅ |
| `fail_empty_hands` | 앞으로(2) → 오른쪽 → 앞으로(2) → 왼쪽 → 상호작용 | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 5 · 명령 7) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(6, 8)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s09.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s09",
  "mission_id": "adventure_island.m04",
  "kind": "normal",
  "title_key": "adventure_island.stage.s09.title",
  "briefing_key": "adventure_island.stage.s09.briefing",
  "success_key": "adventure_island.stage.s09.success",
  "learning": {
    "objectives": ["adventure_island.obj_interact", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [5, 4], "tiles": ["__.__", "...__", ".____", ".____"]},
  "entities": [
    {"id": "pkg_1", "type": "package", "cell": [0, 1]},
    {
      "id": "npc_sol",
      "type": "npc",
      "cell": [2, 0],
      "params": {
        "npc_id": "adventure_island.npc_sol",
        "accepts": ["package"],
        "line_key": "adventure_island.npc.npc_sol.board_line"
      }
    },
    {"id": "coin_1", "type": "coin", "cell": [1, 1]}
  ],
  "actor": {"start": {"cell": [0, 3], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "deliver", "item": "package", "to_entity_id": "npc_sol"}]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "interact"]},
  "starter_program": null,
  "par": {"blocks": 6, "commands": 8},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s09.hint.1", "highlight_cells": [[0, 1], [2, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s09.hint.2", "highlight_blocks": ["interact"]},
    {"level": 3, "text_key": "adventure_island.stage.s09.hint.3", "reveal_solution_prefix": 3}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 6, "commands_executed": 8},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 7,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n5", "block_id": "turn_left"},
          {"node_id": "n6", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_empty_hands",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 6,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "turn_right"},
          {"node_id": "n3", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n4", "block_id": "turn_left"},
          {"node_id": "n5", "block_id": "interact"}
        ]
      },
      "note": "소포를 줍지 않고 말만 검 — NPC가 '소포는 어디 있니?'"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.10 `adventure_island.s10` 숨쉬는 구름 발판 / Breathing Clouds — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m04` · 솔 할머니 |
| 미션 이야기 | 탱글이가 남긴 구름 발판이 숨 쉬듯 나왔다 사라진다(넷을 세는 동안 둘만 있음). "구름이 나올 때를 기다려 건너렴." |
| 가르치는 개념 | 기다리기(때 맞추기) |
| 새 블록 | `wait` — 구름 발판 `timed_platform`(D-031) |
| 학습 목표 · level | `obj_wait`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait` |
| 새 블록 카드(ko 초안) | "'기다리기' — 한 박자 쉬기. 구름이 나올 때까지!" |
| 보드 | 7×3, 카메라 `iso_default` |
| 시작 | [0, 1], `E` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `reach` [6, 1] |
| par | 블록 **4** · 명령 **8** → ★★★ 블록 ≤ 4 ∧ 명령 ≤ 8 / ★★ 블록 ≤ 6 / ★ 성공 |
| 성공 말풍선 | "구름 타이밍 완벽해! 바람길이 반짝이기 시작했어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456
z=0  _______
z=1  >.C..CG
z=2  _______
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `cloud_1` | `timed_platform` | [2, 1] | period=4, solid_ticks=2, phase=1 |
| `cloud_2` | `timed_platform` | [5, 1] | period=4, solid_ticks=2, phase=1 |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 구름 옆 박자 구슬을 봐. 구름은 몇 박자 동안 있을까? | 칸 [[2, 1], [5, 1]] 빛내기 |
| 2 | '기다리기'는 한 박자 쉬는 블록이야. 구름 위에서 기다리면 안 돼! | 블록 `wait` 빛내기 |
| 3 | 처음 두 블록(흐린 블록). 두 번째 구름 앞에서는? | 기준 해답 앞 2블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 기다리기 → 앞으로(3) → 기다리기 → 앞으로(3) | 성공 ★3 · 블록 4 · 명령 8 | 성공 ★3 · 블록 4 · 명령 8 | ✅ |
| `fail_rush` | 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 1 · 명령 2) | ✅ |
| `fail_second_cloud` | 기다리기 → 앞으로(6) | 실패 `fell_void` | 실패 `fell_void` (블록 2 · 명령 6) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(4, 8)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s10.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s10",
  "mission_id": "adventure_island.m04",
  "kind": "normal",
  "title_key": "adventure_island.stage.s10.title",
  "briefing_key": "adventure_island.stage.s10.briefing",
  "success_key": "adventure_island.stage.s10.success",
  "learning": {
    "objectives": ["adventure_island.obj_wait", "adventure_island.obj_sequence"],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {"size": [7, 3], "tiles": ["_______", ".._.._G", "_______"]},
  "entities": [
    {
      "id": "cloud_1",
      "type": "timed_platform",
      "cell": [2, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}
    },
    {
      "id": "cloud_2",
      "type": "timed_platform",
      "cell": [5, 1],
      "params": {"period": 4, "solid_ticks": 2, "phase": 1}
    }
  ],
  "actor": {"start": {"cell": [0, 1], "facing": "E"}, "inventory": {}, "resources": {}},
  "goals": {"mode": "all", "evaluate": "on_program_end", "list": [{"type": "reach", "cell": [6, 1]}]},
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait"]},
  "starter_program": null,
  "par": {"blocks": 4, "commands": 8},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s10.hint.1", "highlight_cells": [[2, 1], [5, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s10.hint.2", "highlight_blocks": ["wait"]},
    {"level": 3, "text_key": "adventure_island.stage.s10.hint.3", "reveal_solution_prefix": 2}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 4, "commands_executed": 8},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "wait"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "wait"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 3}}
        ]
      },
      "note": "구름이 나오기 한 박자 전에 기다리고, 구름이 있는 두 박자 안에 건너기(구름 위에서 기다리지 않음)"
    },
    {
      "solution_id": "fail_rush",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 2,
        "variables": [],
        "functions": [],
        "main": [{"node_id": "n1", "block_id": "move_forward", "params": {"steps": 6}}]
      },
      "note": "첫 구름이 나오기 전에 건넘"
    },
    {
      "solution_id": "fail_second_cloud",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 3,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "wait"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 6}}
        ]
      },
      "note": "첫 구름은 맞췄지만 두 번째 구름 앞에서 기다리지 않음"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.11 `adventure_island.s11` 섬 한 바퀴 / Around the Island — 일반

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m05` · 루미 |
| 미션 이야기 | 루미: "떠나기 전에 섬 한 바퀴! 할머니 도시락을 나한테 가져다줄래?" 가는 길에 언덕 보석도 챙기자. — **다음 섬 해금에 필요 없는 종합 스테이지**(W2 해금 = s10, GAME_DESIGN §7.1). 첫 두 블록(도시락 줍기)은 시작 프로그램으로 놓여 있다(잠금 없음) |
| 가르치는 개념 | 종합 응용(줍기·점프·스위치·전달) — 선택 종합 |
| 새 블록 | — |
| 학습 목표 · level | `obj_jump`, `obj_interact`, `obj_pathfinding`, `obj_sequence` · L1 · concepts ['sequencing'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait`, `interact` |
| 보드 | 7×6 (높이 있음), 카메라 `iso_low` |
| 시작 | [0, 5], `N` |
| 목표 (`on_goals_met` — 목표가 채워지는 순간 성공, 남은 블록은 실행하지 않음) | `deliver` package → `npc_lumi` ∧ `collect_all` gem |
| par | 블록 **12** · 명령 **14** → ★★★ 블록 ≤ 12 ∧ 명령 ≤ 14 / ★★ 블록 ≤ 14 / ★ 성공 |
| 성공 말풍선 | "섬 한 바퀴 완주! 이제 어떤 길도 찾겠어." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     0123456    높이
z=0  ____N__    0000000
z=1  ____c__    0000000
z=2  ____=__    0000000
z=3  p.*.s__    0121000
z=4  c______    0000000
z=5  ^______    0000000
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `pkg_1` | `package` | [0, 3] | — |
| `gem_1` | `gem` | [2, 3] | — |
| `sw_1` | `switch` | [4, 3] | links=["br_1"] |
| `br_1` | `bridge` | [4, 2] | state=retracted, orientation="NS" |
| `npc_lumi` | `npc` | [4, 0] | npc_id="adventure_island.npc_lumi", accepts=["package"], line_key="adventure_island.npc.npc_lumi.board_line" |
| `coin_1` | `coin` | [0, 4] | — |
| `coin_2` | `coin` | [4, 1] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 할 일이 세 가지: 도시락, 보석, 다리. 어떤 순서가 좋을까? | 칸 [[4, 3]] 빛내기 |
| 2 | 다리 스위치는 언덕 반대편 끝에 있어. | 블록 `jump`, `interact` 빛내기 |
| 3 | 언덕 꼭대기까지(흐린 블록 5개). | 기준 해답 앞 5블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 앞으로(2) → 상호작용 → 오른쪽 → 점프 → 점프 → 상호작용 → 점프 → 점프 → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 | 성공 ★3 · 블록 12 · 명령 14 | 성공 ★3 · 블록 12 · 명령 14 | ✅ |
| `fail_no_switch` | 앞으로(2) → 상호작용 → 오른쪽 → 점프 → 점프 → 상호작용 → 점프 → 점프 → 왼쪽 → 앞으로(2) → 상호작용 | 실패 `fell_void` | 실패 `fell_void` (블록 11 · 명령 11) | ✅ |
| `fail_walk_hill` | 앞으로(2) → 상호작용 → 오른쪽 → 앞으로(4) | 실패 `goals_not_met` | 실패 `goals_not_met` (블록 4 · 명령 5, 경고 1) | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(12, 14)** (`steps` 1~9) → par와 일치.

시작 프로그램(`starter_program`): 앞으로(2) → 상호작용 (잠금 없음 — 아이가 고칠 수 있다)

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s11.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s11",
  "mission_id": "adventure_island.m05",
  "kind": "normal",
  "title_key": "adventure_island.stage.s11.title",
  "briefing_key": "adventure_island.stage.s11.briefing",
  "success_key": "adventure_island.stage.s11.success",
  "learning": {
    "objectives": [
      "adventure_island.obj_jump",
      "adventure_island.obj_interact",
      "adventure_island.obj_pathfinding",
      "adventure_island.obj_sequence"
    ],
    "concepts": ["sequencing"],
    "level": 1
  },
  "board": {
    "size": [7, 6],
    "tiles": ["____.__", "____.__", "_______", ".....__", ".______", ".______"],
    "heights": ["0000000", "0000000", "0000000", "0121000", "0000000", "0000000"]
  },
  "entities": [
    {"id": "pkg_1", "type": "package", "cell": [0, 3]},
    {"id": "gem_1", "type": "gem", "cell": [2, 3]},
    {"id": "sw_1", "type": "switch", "cell": [4, 3], "params": {"links": ["br_1"]}},
    {
      "id": "br_1",
      "type": "bridge",
      "cell": [4, 2],
      "state": "retracted",
      "params": {"orientation": "NS"}
    },
    {
      "id": "npc_lumi",
      "type": "npc",
      "cell": [4, 0],
      "params": {
        "npc_id": "adventure_island.npc_lumi",
        "accepts": ["package"],
        "line_key": "adventure_island.npc.npc_lumi.board_line"
      }
    },
    {"id": "coin_1", "type": "coin", "cell": [0, 4]},
    {"id": "coin_2", "type": "coin", "cell": [4, 1]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_goals_met",
    "list": [
      {"type": "deliver", "item": "package", "to_entity_id": "npc_lumi"},
      {"type": "collect_all", "entity_type": "gem"}
    ]
  },
  "palette": {"blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"]},
  "starter_program": {
    "format": "boko.program",
    "schema_version": 1,
    "next_node_seq": 3,
    "variables": [],
    "functions": [],
    "main": [
      {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
      {"node_id": "n2", "block_id": "interact"}
    ]
  },
  "par": {"blocks": 12, "commands": 14},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s11.hint.1", "highlight_cells": [[4, 3]]},
    {
      "level": 2,
      "text_key": "adventure_island.stage.s11.hint.2",
      "highlight_blocks": ["jump", "interact"]
    },
    {"level": 3, "text_key": "adventure_island.stage.s11.hint.3", "reveal_solution_prefix": 5}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 12, "commands_executed": 14},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 13,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "jump"},
          {"node_id": "n5", "block_id": "jump"},
          {"node_id": "n6", "block_id": "interact"},
          {"node_id": "n7", "block_id": "jump"},
          {"node_id": "n8", "block_id": "jump"},
          {"node_id": "n9", "block_id": "interact"},
          {"node_id": "n10", "block_id": "turn_left"},
          {"node_id": "n11", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n12", "block_id": "interact"}
        ]
      },
      "note": ""
    },
    {
      "solution_id": "fail_no_switch",
      "expect": {"success": false, "failure_code": "fell_void"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 12,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "jump"},
          {"node_id": "n5", "block_id": "jump"},
          {"node_id": "n6", "block_id": "interact"},
          {"node_id": "n7", "block_id": "jump"},
          {"node_id": "n8", "block_id": "jump"},
          {"node_id": "n9", "block_id": "turn_left"},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n11", "block_id": "interact"}
        ]
      },
      "note": "스위치를 안 켜고 다리 자리로"
    },
    {
      "solution_id": "fail_walk_hill",
      "expect": {"success": false, "failure_code": "goals_not_met"},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 5,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n2", "block_id": "interact"},
          {"node_id": "n3", "block_id": "turn_right"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}}
        ]
      },
      "note": "언덕을 걸어서 오르려 함 — 콩 경고 4번"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 50},
  "presentation": {"camera_preset": "iso_low", "backdrop_scene": null, "music": null},
  "tutorial": null
}
```
</details>

### 4.12 `adventure_island.s12` 보물섬 대모험 / Treasure Island Quest — **도전(L5)**

| 항목 | 값 |
|---|---|
| 미션 · 제공자 | `adventure_island.m05` · 루미 |
| 미션 이야기 | 루미의 마지막 지도: "보석 3개, 블록은 15개까지만! 할 수 있겠어?" |
| 가르치는 개념 | 최적화된 명령 작성(L5) · 경로 순서 정하기 |
| 새 블록 | —(도전) |
| 학습 목표 · level | `obj_challenge`, `obj_pathfinding` · L5 · concepts ['sequencing', 'problem_solving'] |
| 허용 팔레트 | `move_forward`, `move_backward`, `turn_left`, `turn_right`, `jump`, `wait`, `interact` · **max_blocks 15** |
| 보드 | 6×6, 카메라 `iso_default` |
| 시작 | [0, 5], `N` |
| 목표 (`on_program_end` — 프로그램이 끝났을 때 판정) | `collect_all` gem ∧ `reach` [5, 0] |
| par | 블록 **13** · 명령 **23** → ★★★ 블록 ≤ 13 ∧ 명령 ≤ 23 / ★★ 블록 ≤ 15 / ★ 성공 |
| 성공 말풍선 | "보물섬 정복! 루미가 너를 '길잡이 대장'이라고 불러." |

보드(텍스트 격자 + 오브젝트 겹쳐 보기 — `^>v<` 시작 방향, `*` 보석, `c` 코인, `o` 장애물, `s` 스위치, `=` 다리, `C` 구름 발판(`timed_platform`), `N` NPC, `p` 소포):

```text
     012345
z=0  ...o.G
z=1  .#.*~.
z=2  ....o*
z=3  .~~c#c
z=4  .....*
z=5  ^.....
```

오브젝트:

| id | type | cell | 상태·params |
|---|---|---|---|
| `gem_1` | `gem` | [3, 1] | — |
| `gem_2` | `gem` | [5, 2] | — |
| `gem_3` | `gem` | [5, 4] | — |
| `rock_1` | `obstacle` | [3, 0] | variant="rock" |
| `rock_2` | `obstacle` | [4, 2] | variant="rock" |
| `coin_1` | `coin` | [3, 3] | — |
| `coin_2` | `coin` | [5, 3] | — |

힌트 3단계:

| 단계 | 문장(ko 초안) | 함께 보여 주는 것 |
|---|---|---|
| 1 | 어느 보석부터 주우면 덜 돌아갈까? 가장 먼 것부터는 어때? | 칸 [[3, 1]] 빛내기 |
| 2 | 막다른 곳에서는 '뒤로 가기'가 돌아서기보다 짧아. | 블록 `move_backward` 빛내기 |
| 3 | 처음 네 블록(흐린 블록). | 기준 해답 앞 4블록을 흐린 블록으로 |

기준 해답(`reference_solutions`) — 시뮬레이터 결과:

| solution_id | 프로그램 | 기대 | 시뮬레이션 결과 | 일치 |
|---|---|---|---|---|
| `par` | 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(4) → 상호작용 → 뒤로(3) → 오른쪽 → 앞으로(2) → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 → 앞으로(2) | 성공 ★3 · 블록 13 · 명령 23 | 성공 ★3 · 블록 13 · 명령 23 | ✅ |
| `turn_around` | 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(4) → 상호작용 → 오른쪽 → 오른쪽 → 앞으로(3) → 왼쪽 → 앞으로(2) → 상호작용 → 왼쪽 → 앞으로(2) → 상호작용 → 앞으로(2) | 성공 ★2 · 블록 15 · 명령 25 | 성공 ★2 · 블록 15 · 명령 25 | ✅ |

par 최적성: 사전식 최소(블록, 명령) 탐색 결과 = **(13, 23)** (`steps` 1~9) → par와 일치.

<details><summary>스테이지 JSON 전체 (<code>modules/adventure_island/stages/s12.json</code> 초안)</summary>

```json
{
  "format": "boko.stage",
  "schema_version": 1,
  "stage_id": "adventure_island.s12",
  "mission_id": "adventure_island.m05",
  "kind": "challenge",
  "title_key": "adventure_island.stage.s12.title",
  "briefing_key": "adventure_island.stage.s12.briefing",
  "success_key": "adventure_island.stage.s12.success",
  "learning": {
    "objectives": ["adventure_island.obj_challenge", "adventure_island.obj_pathfinding"],
    "concepts": ["sequencing", "problem_solving"],
    "level": 5
  },
  "board": {"size": [6, 6], "tiles": [".....G", ".#..~.", "......", ".~~.#.", "......", "......"]},
  "entities": [
    {"id": "gem_1", "type": "gem", "cell": [3, 1]},
    {"id": "gem_2", "type": "gem", "cell": [5, 2]},
    {"id": "gem_3", "type": "gem", "cell": [5, 4]},
    {"id": "rock_1", "type": "obstacle", "cell": [3, 0], "params": {"variant": "rock"}},
    {"id": "rock_2", "type": "obstacle", "cell": [4, 2], "params": {"variant": "rock"}},
    {"id": "coin_1", "type": "coin", "cell": [3, 3]},
    {"id": "coin_2", "type": "coin", "cell": [5, 3]}
  ],
  "actor": {"start": {"cell": [0, 5], "facing": "N"}, "inventory": {}, "resources": {}},
  "goals": {
    "mode": "all",
    "evaluate": "on_program_end",
    "list": [{"type": "collect_all", "entity_type": "gem"}, {"type": "reach", "cell": [5, 0]}]
  },
  "palette": {
    "blocks": ["move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait", "interact"],
    "max_blocks": 15
  },
  "starter_program": null,
  "par": {"blocks": 13, "commands": 23},
  "stars": {"two_star_block_slack": 2},
  "hints": [
    {"level": 1, "text_key": "adventure_island.stage.s12.hint.1", "highlight_cells": [[3, 1]]},
    {"level": 2, "text_key": "adventure_island.stage.s12.hint.2", "highlight_blocks": ["move_backward"]},
    {"level": 3, "text_key": "adventure_island.stage.s12.hint.3", "reveal_solution_prefix": 4}
  ],
  "reference_solutions": [
    {
      "solution_id": "par",
      "expect": {"success": true, "stars": 3, "blocks_used": 13, "commands_executed": 23},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 14,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "turn_right"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "move_backward", "params": {"steps": 3}},
          {"node_id": "n7", "block_id": "turn_right"},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n9", "block_id": "interact"},
          {"node_id": "n10", "block_id": "turn_left"},
          {"node_id": "n11", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n12", "block_id": "interact"},
          {"node_id": "n13", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "가장 먼 보석부터 — 가운데 길로 올라갔다 뒷걸음"
    },
    {
      "solution_id": "turn_around",
      "expect": {"success": true, "stars": 2, "blocks_used": 15, "commands_executed": 25},
      "program": {
        "format": "boko.program",
        "schema_version": 1,
        "next_node_seq": 16,
        "variables": [],
        "functions": [],
        "main": [
          {"node_id": "n1", "block_id": "turn_right"},
          {"node_id": "n2", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n3", "block_id": "turn_left"},
          {"node_id": "n4", "block_id": "move_forward", "params": {"steps": 4}},
          {"node_id": "n5", "block_id": "interact"},
          {"node_id": "n6", "block_id": "turn_right"},
          {"node_id": "n7", "block_id": "turn_right"},
          {"node_id": "n8", "block_id": "move_forward", "params": {"steps": 3}},
          {"node_id": "n9", "block_id": "turn_left"},
          {"node_id": "n10", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n11", "block_id": "interact"},
          {"node_id": "n12", "block_id": "turn_left"},
          {"node_id": "n13", "block_id": "move_forward", "params": {"steps": 2}},
          {"node_id": "n14", "block_id": "interact"},
          {"node_id": "n15", "block_id": "move_forward", "params": {"steps": 2}}
        ]
      },
      "note": "뒷걸음 대신 돌아서면 2별(max_blocks 딱 맞음)"
    }
  ],
  "unlock": null,
  "execution_limits": {"max_commands": 69},
  "presentation": {"camera_preset": "iso_default", "backdrop_scene": null, "music": null},
  "tutorial": null,
  "rewards": {"first_clear": {"coins": 30, "xp": 50, "items": []}, "per_new_star": {"coins": 10, "xp": 10}}
}
```
</details>

---

## 5. 기준 해답 검증 결과 (Phase 0 임시 검증)

> **Phase 0 임시 검증 — 정식 검증은 Phase 4 자동 테스트.** 아래는 저장소의 Python 시뮬레이터 결과다. 게임 코드(BoardSimulation·ProgramInterpreter)가 아니며, 이 결과로 Phase 4 테스트를 대신하지 않는다(Phase 4에서 두 결과를 대조하는 기준선).

### 5.1 방법

| 항목 | 내용 |
|---|---|
| 실행 환경 | macOS 27.2, Python 3.14.6, 2026-11-28(v0.3 재실행: 수정 라운드 1, F2) |
| 파일(저장소) | `docs/game-design/worlds/sim/` — `boko_sim.py`(시뮬레이터·AST 실행기·프로그램 검증·별 공식), `search.py`(par 최적성 탐색), `w1_stages.py`(이 문서 §4의 스테이지 데이터 원본), `verify.py`(검증), `gen_w1.py`·`gen_w1_tables.py`·`build_w1_doc.py`(이 문서 §4·§5 생성·조립), `w1_head.md`·`w1_summary_notes.md`·`w1_tail.md`(손으로 쓴 앞뒤 부분) |
| 재현 | `cd docs/game-design/worlds/sim && python3 verify.py` → 종료 코드 0, 마지막 줄 `ALL OK`. 문서 다시 만들기: `python3 gen_w1.py && python3 gen_w1_tables.py && python3 build_w1_doc.py` |
| 의미 규칙 | **CODING_ENGINE §8 확정 규칙**: 이동 M1~M6(벽·장애물·NPC·닫힌 문 = `blocked` 경고, 땅끼리 높이 차 = `blocked` 경고, 보드 밖·`void`·`water`는 **높이와 무관하게** 낙하 = 종료), **막힌 단위 뒤 같은 블록의 남은 단위는 건너뜀**(VM-R3), `jump` J1~J6(앞 1칸, Δh −1·0·+1, \|Δh\| ≥ 2 = `too_high` 경고, 틈 못 건넘), `interact` SIM-I1(발밑 → 앞 칸, 규칙이 맞는 첫 후보), 코인 = 들어가면 자동, `sense_goal` = 목표 칸 위 ∨ 목표 모두 이룸, 목표 판정 = 스테이지의 `goals.evaluate`(`on_program_end` / `on_goals_met` — 단위 명령마다 확인, EC-G4), `repeat_forever`는 명령마다 + 반복 머리마다 목표 확인 |
| 시간(D-031) | 단위 명령마다 **`tick += 1`을 먼저**(SIM-G1, TP-1) 하고 그 틱으로 판정. `timed_platform`은 `((tick + phase) mod period) < solid_ticks`일 때만 밟을 수 있고 아니면 `void`와 같다(판정 식은 한 함수 — TP-8). **서 있는 동안 사라지면 낙하**(틱이 넘어간 직후 발밑이 `gone` → `fell_void`, 그 명령은 실행 안 함 — TP-3, 확정). **`sense_blocked`는 `tick + 1` 기준**으로 앞 칸을 본다(TP-5) — 자체 검사로 "감지 결과 = 바로 다음 `move_forward` 결과"를 s10 보드 48경우에서 확인(옛 "현재 틱" 감지로 돌리면 18경우가 어긋남 — 검사가 차이를 잡는다는 대조). 반복 감지 열쇠 = `tick mod L`(L = period 최소공배수, TP-7) |
| 프로그램 검증 | 모든 기준 해답과 시작 프로그램을 실행 전에 검사: 팔레트 밖 블록(잠긴 시작 블록 제외) · `max_blocks` · `block_limits` · 리터럴 입력 범위(블록 범위 ∩ `palette.input_limits` → `param_out_of_range`). 식이 꽂힌 입력의 런타임 범위 위반은 값 범위 실패(VM-V7) |
| 집계 | `blocks_used` = 모든 노드 중 `value_number` 제외(K-15, W1은 식 노드 없음), `commands_executed` = 발행한 단위 명령(막힌 1회 포함, 건너뛴 단위 제외, `goals_met`으로 끝나면 그 순간까지 — EV-2). 실행 한도 `max_steps` 10000 · `max_commands` = 스테이지 값 `max(50, 3 × par.commands)`(CE §7.1 권고) |
| 별 공식 | DATA_MODEL §7.7 기본 공식 + GAME_DESIGN §7.2 값(`two_star_block_slack = 2`, `par.commands` 사용) |
| par 최적성 | 상태(칸·방향·인벤토리·오브젝트 상태·`tick mod L`) 위에서 L1 블록 하나를 간선으로 하는 **사전식 (블록 수, 명령 수) 최소 탐색**(다익스트라). "목표를 모두 채운 상태"에 처음 닿는 비용 = 최적(`on_goals_met` 스테이지는 단위마다 목표를 확인해 채워지면 그 블록에서 멈춤). `steps` 범위 = 1~9 ∩ **`palette.input_limits`**(s01~s03은 1~1 — DATA_MODEL §7.6, R1-002). 구름 발판은 확정 엄격 해석(TP-3) |

### 5.2 결과 — 기준 해답 30개 전부 기대와 일치 (v0.3)

검증 항목 **237개, 실패 0**. 항목: 보드·오브젝트 배치·시작 칸 유효성, W1 보드 ≤ 8×8, 팔레트 L1만, **스테이지마다 새 팔레트 블록 ≤ 1(2개면 사유 기록 — s02, QD-7)**, **`palette.input_limits` 형식(min·max 둘 다, 키 블록 ∈ 팔레트, 블록 범위 안 — DATA_MODEL §7.6)**, **`x_` 필드 없음(R-4)**, `goals.evaluate` 명시, **s01·s02 `on_goals_met`(R2-012)**, **튜토리얼 키 영역 `adventure_island.tutorial.<stage>.<n>`(DATA_MODEL §3.2 — R1-007)**, 힌트 1~3단계, `reveal_solution_prefix ≤ ⌊par/2⌋`, 힌트 블록 ⊆ 팔레트, 힌트 칸 ⊆ 보드, **`max_blocks ≥ par + 2`(QD-7 — W1은 s12만 `max_blocks`)**, 시작 프로그램 검증, 3별 해답 존재, **기준 해답마다 프로그램 검증 통과**, 코인이 par 경로 위, 성공 해답 명령 수 ≤ 스테이지 `max_commands`, par = 탐색 최적, s10 `wait` 없이는 9블록 안에 풀 수 없음, **D-031 감지 `tick + 1` = 다음 이동 결과(48경우)**.

| 구분 | 수 | 결과 |
|---|---|---|
| 성공 해답(`expect.success = true`) | 18 | 전부 일치(성공 여부·별·블록 수·명령 수) |
| 실패 예시 해답(`expect.success = false`) | 12 | 전부 일치(`failure_code`) |
| par = 탐색 최적 | 12 스테이지 | 12 일치(s01~s03은 `input_limits` 1~1 조건 — 조건 없이 탐색하면 s01 (1, 2)·s02 (3, 5)·s03 (4, 6)이 더 짧다. 그래서 `input_limits`가 데이터에 실제로 있어야 par 주장이 참이다) |

| stage | solution_id | 기대 | 결과 | 블록 | 명령 | 별 | 경고 | 일치 |
|---|---|---|---|---|---|---|---|---|
| s01 | `par` | 성공 ★3 | 성공 | 2 | 2 | ★3 | 0 | ✅ |
| s01 | `extra_block` | 성공 ★2 | 성공 | 3 | 2 | ★2 | 0 | ✅ |
| s01 | `fail_short` | 실패 `goals_not_met` | 실패 `goals_not_met` | 1 | 1 | — | 0 | ✅ |
| s02 | `par` | 성공 ★3 | 성공 | 5 | 5 | ★3 | 0 | ✅ |
| s02 | `fail_wrong_turn` | 실패 `fell_void` | 실패 `fell_void` | 4 | 4 | — | 0 | ✅ |
| s03 | `par` | 성공 ★3 | 성공 | 6 | 6 | ★3 | 0 | ✅ |
| s03 | `fail_forgot_pickup` | 실패 `goals_not_met` | 실패 `goals_not_met` | 5 | 5 | — | 0 | ✅ |
| s04 | `par` | 성공 ★3 | 성공 | 3 | 10 | ★3 | 0 | ✅ |
| s04 | `one_by_one` | 성공 ★1 | 성공 | 10 | 10 | ★1 | 0 | ✅ |
| s04 | `fail_too_far` | 실패 `fell_void` | 실패 `fell_void` | 1 | 5 | — | 0 | ✅ |
| s05 | `par` | 성공 ★3 | 성공 | 7 | 12 | ★3 | 0 | ✅ |
| s05 | `turn_around` | 성공 ★2 | 성공 | 9 | 14 | ★2 | 0 | ✅ |
| s06 | `par` | 성공 ★3 | 성공 | 7 | 7 | ★3 | 0 | ✅ |
| s06 | `fail_walk_into_hill` | 실패 `goals_not_met` | 실패 `goals_not_met` | 1 | 2 | — | 1 | ✅ |
| s07 | `par` | 성공 ★3 | 성공 | 7 | 11 | ★3 | 0 | ✅ |
| s07 | `fail_no_switch` | 실패 `fell_void` | 실패 `fell_void` | 1 | 3 | — | 0 | ✅ |
| s07 | `turn_around` | 성공 ★2 | 성공 | 9 | 13 | ★2 | 0 | ✅ |
| s08 | `par` | 성공 ★3 | 성공 | 7 | 14 | ★3 | 0 | ✅ |
| s08 | `fail_pond` | 실패 `fell_water` | 실패 `fell_water` | 1 | 4 | — | 0 | ✅ |
| s08 | `long_way` | 성공 ★3 | 성공 | 7 | 14 | ★3 | 0 | ✅ |
| s09 | `par` | 성공 ★3 | 성공 | 6 | 8 | ★3 | 0 | ✅ |
| s09 | `fail_empty_hands` | 실패 `goals_not_met` | 실패 `goals_not_met` | 5 | 7 | — | 0 | ✅ |
| s10 | `par` | 성공 ★3 | 성공 | 4 | 8 | ★3 | 0 | ✅ |
| s10 | `fail_rush` | 실패 `fell_void` | 실패 `fell_void` | 1 | 2 | — | 0 | ✅ |
| s10 | `fail_second_cloud` | 실패 `fell_void` | 실패 `fell_void` | 2 | 6 | — | 0 | ✅ |
| s11 | `par` | 성공 ★3 | 성공 | 12 | 14 | ★3 | 0 | ✅ |
| s11 | `fail_no_switch` | 실패 `fell_void` | 실패 `fell_void` | 11 | 11 | — | 0 | ✅ |
| s11 | `fail_walk_hill` | 실패 `goals_not_met` | 실패 `goals_not_met` | 4 | 5 | — | 1 | ✅ |
| s12 | `par` | 성공 ★3 | 성공 | 13 | 23 | ★3 | 0 | ✅ |
| s12 | `turn_around` | 성공 ★2 | 성공 | 15 | 25 | ★2 | 0 | ✅ |

par 최적성:

| stage | par (블록, 명령) | 탐색 최적 | `steps` 범위 | 일치 |
|---|---|---|---|---|
| s01 | (2, 2) | (2, 2) | 1~1 (input_limits) | ✅ |
| s02 | (5, 5) | (5, 5) | 1~1 (input_limits) | ✅ |
| s03 | (6, 6) | (6, 6) | 1~1 (input_limits) | ✅ |
| s04 | (3, 10) | (3, 10) | 1~9 | ✅ |
| s05 | (7, 12) | (7, 12) | 1~9 | ✅ |
| s06 | (7, 7) | (7, 7) | 1~9 | ✅ |
| s07 | (7, 11) | (7, 11) | 1~9 | ✅ |
| s08 | (7, 14) | (7, 14) | 1~9 | ✅ |
| s09 | (6, 8) | (6, 8) | 1~9 | ✅ |
| s10 | (4, 8) | (4, 8) | 1~9 | ✅ |
| s11 | (12, 14) | (12, 14) | 1~9 | ✅ |
| s12 | (13, 23) | (13, 23) | 1~9 | ✅ |

### 5.3 확정 규칙과의 대조 · 바뀐 점

v0.1(DATA_MODEL §6.3 기본안) → v0.2(CODING_ENGINE §8 확정 규칙) → v0.3(DATA_MODEL v0.3 계약 필드·수정 라운드 1)로 바꾸며 달라진 것과, 앞으로 규칙이 바뀌면 다시 볼 곳.

| # | 규칙 | 변화 | 영향받은 W1 해답 | 상태 |
|---|---|---|---|---|
| R1 | 막힌 단위 뒤 같은 블록의 남은 단위 | 계속 시도(전부 막힘) → **건너뜀**(VM-R3) | s06 `fail_walk_into_hill` 명령 6 → **2**, s11 `fail_walk_hill` 명령 8 → **5**(경고도 1개) | 반영 완료. `failure_code` 그대로(`goals_not_met`) |
| R2 | 빈 곳·물로 이동할 때 높이 | 높이 검사가 먼저 → **높이와 무관하게 낙하**(M5) | 의존 해답 없음(모든 `void` 진입이 높이 0 → 0) | 반영 완료 |
| R3 | 부딪힘 | 경고(계속) → **경고 확정**(D-032) | s06·s11 실패 해답 | 일치 |
| R4 | `jump` | 앞 1칸 ±1 → **확정**(틈 못 건넘, K-3) | s06·s11·s12 par | 일치 |
| R5 | `interact` 대상 | 발밑 → 앞 칸 → **"규칙이 맞는 첫 후보"**(SIM-I1) | W1에는 발밑과 앞 칸에 동시에 대상이 있는 칸이 없음 | 일치 |
| R6 | 코인 | 자동(기본안) → **자동 확정**(CE §8.6) | 코인 15개 모두 par 경로 위(검증) | 일치 |
| R7 | `sense_goal` | 목표 칸 → **목표 칸 ∨ 목표 모두 이룸**(K-6) | W1은 감지 블록 없음 | 영향 없음(W3부터) |
| R8 | 목표 판정 | `on_program_end` 기본 유지(EC-G4) + **s01·s02·s11은 `on_goals_met`**(v0.3, R2-012·R2-004) | s01 v0.2 `fail_overshoot`(앞으로 3번 → 깃발을 지나 떨어짐)는 이제 **성공 ★★**(깃발에 닿는 순간 끝, 세 번째 블록은 실행 안 함) → 해답 이름 `extra_block`으로 바꾸고, 실패 예시는 `fail_short`(한 칸 모자람 → `goals_not_met`)로 새로 둠. s02·s11 기존 해답은 결과 같음 | 반영 완료. W1 JSON은 `evaluate`를 모든 스테이지에 명시. "멈추는 것까지가 프로그램"은 s03부터(`on_program_end`) |
| R9 | 블록 수 | 모든 노드 → **`value_number`만 제외**(K-15) | W1은 식 노드 없음 | 영향 없음(W4부터) |
| R10 | par와 시작 블록 | **잠긴 시작 블록도 par에 포함**(EV-1) — 잠기지 않은 시작 블록도 아이가 지우지 않으면 센다 | s02 시작 프로그램(앞으로 2개)·**s11 시작 프로그램(앞으로(2)·손, v0.3)**이 par 5·12에 포함 | 일치 |
| R11 | 실행 한도 | `max_steps` 5000 → **10000**, 스테이지 `max_commands = max(50, 3 × par.commands)` 권고 반영 | 모든 성공 해답이 스테이지 한도 안(검증) | 반영 완료 |
| R12 | `wait`의 쓸모 | pulse 제안(DM-GD-01 초안) → **D-031 `timed_platform` 채택** | s10 재설계: 구름 2개 `period 4 · solid_ticks 2 · phase 1`, par `기다리기 → 앞으로(3) → 기다리기 → 앞으로(3)` | 반영 완료 |
| R13 | 시간 순서 | 명령 뒤 상태 갱신 → **`tick += 1` 먼저, 그 틱으로 판정**(SIM-G1) | s10 | 반영 완료 |
| R14 | 구름 발판 위에 서 있는 동안 발판이 사라지면? | v0.2 미확정 → **확정: 엄격 해석**(틱이 넘어가는 순간 발밑이 `gone`이면 `fell_void`, 그 명령은 실행 안 함 — BRIEF D-031, DATA_MODEL v0.3 §6.3 TP-3, GAME_DESIGN DM-GD-01·BP-GD-01 채택) | s10 — 기준 해답 3개는 v0.2에서 두 해석 모두 같은 결과였다. 관대 해석이었다면 `앞으로 → 뒤로 → 앞으로(6)`(블록 3, 명령 8)가 par(4)보다 짧았다 — 확정으로 par 최적성이 성립 | **확정**(v0.3). 시뮬레이터는 엄격 해석 하나만 쓴다 |
| R15 | NPC에게 줄 것 없이 `interact` | 말하기(경고 아님) → **확정**(CE §8.5) | s09 `fail_empty_hands` | 일치 |
| R16 | `sense_blocked` 감지 시점 | 현재 틱 → **`tick + 1`**(D-031 갱신, TP-5) | W1은 감지 블록 없음(W3부터). 시뮬레이터 자체 검사로 확인 | 반영 완료(v0.3) |
| R17 | 튜토리얼 숫자 칩 | `x_input_limits`(로더가 무시 — R-4) → **`palette.input_limits` `{"move_forward.steps": {"min": 1, "max": 1}}`**(DATA_MODEL §7.6, DM-GD-10 채택, R1-002). 팔레트에 없는 `move_backward` 키는 뺐다(키의 블록 ∈ 팔레트) | s01~s03 par 최적성(이 조건에서만 참) | 반영 완료(v0.3) |
| R18 | 반복 감지 열쇠 | `tick % (period 곱)` → **`tick mod L`(최소공배수)**(TP-7) | s10(두 구름 period 같음 — 결과 같음) | 반영 완료(v0.3) |
| R19 | 다음 섬 해금 | W2 = s11 완료 → **W2 = s10 완료**(GAME_DESIGN §7.1, QD-7·R2-004) | s11은 미션 m05(루미)로 옮겨 "선택 종합"이 됨. 데이터: s11 `mission_id`, world.json `missions` | 반영 완료(v0.3) |
| R20 | 로컬라이즈 키 | 튜토리얼 `…stage.<s>.tut.<n>` → **`adventure_island.tutorial.<s>.<n>`**, 업적·꾸미기 `…ach.world_complete.*`·`…cos.hat_leaf.name`은 **그대로**(DATA_MODEL v0.3 §3.2에 `<module_id>.ach.<name>`·`<module_id>.cos.<name>` 영역이 추가됨 — R1-007, F6) | 키 이름만 | 반영 완료(v0.3) |

---

### 5.4 Phase 4 제품 엔진 재대조 (v0.4, P4-C)

기준 해답 30개를 **제품 코드**(`HeadlessRunner` — ProgramValidator·ExecutionController·BoardSimulation, `StageEvaluator`)로 다시 돌려 위 기준선(`sim/out/verify.json`)과 대조했다: 성공 여부·실패 코드·`blocks_used`·`commands_executed` **30개 모두 일치**(끝 칸·경고 수도 같음). 도구 `tools/development/content/run_reference_solutions.gd`(실행) · `compare_baseline.py`(대조표), 표 전체는 `docs/phase-reports/PHASE4_NOTES_C.md` §2. s12 도착 칸을 goal 타일로 바꾼 뒤에도 같은 결과. 별(`expect.stars`)은 StarRater 구현(P4-A) 뒤 Phase 4 시험이 대조한다.

## 6. 미결정 사항 · 변경 이력

| ID | 내용 | 기본안 | 결정 |
|---|---|---|---|
| Q-W1-01 | s10 구름 발판 위에서 발판이 사라질 때의 규칙(§5.3 R14) | 엄격 해석(떨어짐) | **확정**(BRIEF D-031 보충, DATA_MODEL v0.3 §6.3 TP-3) |
| Q-W1-02 | s01~s03의 `steps` 입력 제한 | 채택(튜토리얼 단순화) | **확정** — DATA_MODEL v0.3 §7.6 `palette.input_limits`(DM-GD-10 채택). v0.3 데이터에 반영(§5.3 R17) |
| Q-W1-03 | NPC 액세서리 메시 키 3종(`core.mesh.acc_map_roll`·`acc_hardhat`·`acc_bread_hat`) asset_keys 추가 | 추가 | 형식 반영(DATA_MODEL §1.6, DM-GD-11) — 키 목록 값은 Phase 2 asset_keys 작성 때 |
| Q-W1-04 | 튜토리얼 `highlight.ui` 값(`palette_block:<id>`, `run_button`) | UI_UX_SPEC §5.12 값 사용 | UI_UX_SPEC §5.12·`presets.json` `tutorial_targets`(DATA_MODEL §7.12) |
| Q-W1-05 | 오프닝 컷신 대사 키 영역 `<module_id>.cutscene.<script_id>.<n>`(§2.4) | DATA_MODEL §3.2 예약 영역 추가(GAME_DESIGN DM-GD-14) | A2(DATA_MODEL) |
| Q-W1-06 | s02 튜토리얼 t1(시작 프로그램 실행)은 일부러 깃발에 못 미치는 실행(`goals_not_met`)이다 — 실패 연출 대신 코치 마크 ②를 이어서 보일지 | 튜토리얼 단계가 진행 중이면 실패 설명 대신 코치 마크(꾸중·주황 고리 없이 "깃발은 오른쪽!") | UI_UX_SPEC(F3) |

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | v0.1 최초 작성(B3): 12 스테이지 완전 명세, 기준 해답 29개 Phase 0 임시 검증 통과(DATA_MODEL §6.3 기본안, 128 검사 실패 0) |
| 2026-11-28 | v0.2: CODING_ENGINE §8 확정 규칙·D-031·D-032로 시뮬레이터 개정 후 재검증 — 29개 해답 전부 일치, 174 검사 실패 0. s10을 `timed_platform`으로 재설계, 스테이지 `execution_limits.max_commands` 추가, 튜토리얼 `highlight.ui`를 UI_UX_SPEC §5.12 값(`run_button`)으로 |
| 2026-11-28 | v0.3(수정 라운드 1, F2): `x_input_limits` → `palette.input_limits`(R1-002) · s01·s02·s11 `on_goals_met`(R2-012·R2-004), s01 해답 교체(`extra_block` 성공 ★★ · `fail_short`) · W2 해금 s11 → s10, s11을 m05(선택 종합)로 + 시작 프로그램(R2-004·QD-7) · 오프닝 컷신 `opening` 데이터(§2.4, R2-008) · m01 첫 대사 3개로 나눔(R2-015) · 보석은 "손" 모양·새 블록 카드(R2-013) · 키 영역 정리(R1-007) · `hub.state_props`(DM-GD-05) · 시뮬레이터: 감지 `tick + 1`(D-031)·LCM 열쇠·프로그램 검증·`input_limits` → 재검증 30 해답 일치, 237 검사 실패 0 |
| 2026-12-08 | v0.4(Phase 4 모듈 데이터, P4-C — Queen D-074·`PHASE4_STEP2_BRIEF.md` §4.1): 모듈 `modules/adventure_island/`(manifest · world.json · 스테이지 12 = §4 JSON 그대로 · 로캘 ko·en · 허브 자리 씬 · 2D 그림 4) · s12 도착 칸 [5,0] `.` → `G`(깃발이 그려지게 — 결과 불변) · §2.2 m03 완료 대사 3문장 → 2문장(UX-R13) · world.json `theme.music`·`ambience` = null(Q-P4-11) · §5.4 제품 엔진 재대조(30/30 일치). 모듈 문장 정리(이 문서 표는 그대로): 힌트 3단계 "(흐린 블록 n개)"는 보여 주는 것의 설명이라 문장에서 뺐다 · 스테이지 `briefing`은 "미션 이야기"의 따옴표 대사(≤ 30자)로 · 문서에 없던 ko(학습 목표 설명 8 · NPC 잡담 6 · 보드 NPC 대사 2 · 태그라인 · 월드 설명 · 업적 이름·설명 · 꾸미기 이름)와 en(스테이지·미션 제목 17개는 이 문서 그대로, 나머지 약 130개)을 새로 씀(이름 = OD-08 승인본, D-073) |
| 2026-12-13 | v0.4.1(Phase 6 콘텐츠, P6-C — 단계 1 가지, 병합은 단계 2 G-1′): world.json `hub.collectibles` 바람방울 8(§2.3 주 · §3 표 — 마커 `Bell01`~`Bell08`를 허브 씬에 더함, 코인 5 · `bell_06` `visible_when` m03). 표에서 Bell02·Bell07·Bell08 자리를 허브에 있는 지형으로 바꿈(소품 추가 없음 — `test_w1_hub_scene.gd`가 props = P4-W 제안 28개를 지킨다). 스테이지·로캘·`theme.music` 그대로(음악 키 `core.music.island`는 P6-SN 병합 뒤) |
| 2026-12-13 | v0.4.2(Phase 6 단계 2, P6-C — G-1′ 가지 `p6-c-w1`, Core 0.3.0 태그 위): world.json `theme.music` = `core.music.island`(P6-I0 CQ-1) · manifest `minimum_core_version` 0.1.0 → 0.3.0 · `module_version` 1.0.0 → 1.1.0(CQ-2) · 바람방울 점검 다시(바로 밑 높이 검사 `under_too_low`를 더한 `bell_spot_check.gd` — 처음 7 + 숨김 1 · 완료 8 통과). 스테이지·로캘·마커 그대로 |
| 2026-12-25 | v0.4.3(그림 다듬기 — Queen D-195 · D-196, `module_version` 1.1.1): 오프닝 이야기 카메라 셋을 조금 가깝고 높게(보코 발이 자막에 가리지 않게) · 잎사귀 모자 목록 그림. 스테이지 · 문장 그대로 |
