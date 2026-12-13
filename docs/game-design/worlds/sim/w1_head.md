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
> - manifest(v0.4.2 — P6-C 단계 2): `minimum_core_version` **0.3.0**(이전 0.1.0 — 바람방울·음악 키를 읽는 Core) · `module_version` **1.1.0**(이전 1.0.0 — 새 콘텐츠 바람방울·음악, 스테이지 id·저장은 그대로라 MINOR).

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
