# ADR-0010: 에셋 전략 — 절차적 로우폴리 + 교체 가능한 CharacterRig

- **상태**: Accepted (2026-11-29 사용자 Phase 0 승인)
- **날짜**: 2026-11-28
- **작성**: A2 아키텍트
- **근거 자료**: BRIEF D-004·D-014·D-015, `ARCHITECTURE.md` §7·§9, `DATA_MODEL.md` §1.6·§8.2.1·§11.2, `TECH_SPIKE_REPORT.md` §4

## 맥락

- 원문 §5.1: 캐릭터는 걷기·달리기·회전·점프·상호작용·성공·실패·대기 애니메이션을 지원하고, "캐릭터 모델과 애니메이션은 향후 교체할 수 있도록 구조를 분리", "최종 마스코트 디자인은 별도 자산으로 교체". 원문 §10: Low Poly, 가벼운 텍스처, 그림자 최소, 후처리 금지.
- 개발 환경에 Blender가 없다(BRIEF §1). BoKo 독자 IP여야 하고 참고 이미지는 분위기만(D-015).
- 실측(A1): Compatibility 렌더러는 같은 메시를 자동으로 묶지 않는다 — 타일 576개 노드 = draw call 1,176(그림자 켬), 재질별 MultiMesh = 32, FPS 167 → 287. 색감이 Forward+보다 밝고 채도가 낮다.

## 결정

1. v1 3D 자산은 **Godot 안에서 절차적으로 만든 로우폴리**(프리미티브·SurfaceTool, 플랫 셰이딩, 월드 `theme.palette` 색)로 만든다. 생성기는 `presentation/procedural/`, 결과는 Core 자산 키(`core.mesh.*`, `core.rig.*`, `core.visual.*`)로 부른다(`core/data/assets/asset_keys.json`). 모듈은 키 또는 자기 `assets/` 파일로 참조.
2. **반복 메시는 MultiMesh**(보드 타일 종류별 1개, 나무·바위 등 소품). 그림자는 품질 옵션, 후처리 없음. 아트 값(색)은 Compatibility 렌더러에서 맞춘다.
3. **CharacterRig**(`presentation/characters/character_rig.gd`, `@abstract` Node3D): `play_state(state, params)`, `get_state_duration(state)`, `set_locomotion(speed_ratio)`, `set_playback_speed()`, `apply_cosmetics(loadout)`, `get_socket(name)`, 시그널 `state_finished`. 상태 = `idle, walk, run, turn, jump, interact, success, fail`. **제자리 애니메이션만**(이동은 물리 또는 트윈이 리그 밖에서).
4. 두 모드가 같은 리그를 쓴다(D-004): 탐험 = `PlayerController(CharacterBody3D)` → RigSocket → 리그, 퍼즐 = `ActorView` → 리그(트윈 길이 = `get_state_duration`/속도).
5. 구현: v1 `ProceduralBokoRig`·`ProceduralNpcRig`(트윈 기반 절차 애니메이션). 향후 `GltfCharacterRig`(GLB의 AnimationPlayer 클립 이름을 상태에 대응시키는 `anim_map`). 어떤 구현을 쓸지는 `RigFactory`가 `core.rig.*` 키로 정한다 — 바꿔도 PlayerController·BoardPresenter 코드는 그대로.
6. 꾸미기는 리그 소켓(`head`·`back`·`hand_r`)과 `body_color`로 적용(DATA_MODEL §11.2).
7. 서드파티 자산을 쓰면 `assets/THIRD_PARTY.md`에 기록(D-013). CC0 에셋 팩 사용은 사용자 결정(미결정) — 쓰더라도 이 구조 안에서 키·리그 구현으로 들어온다.

## 근거

- Blender 없이도 일관된 로우폴리 스타일을 코드로 재현할 수 있고, 팔레트만 바꿔 월드 4개의 분위기를 다르게 만든다(데이터 중심).
- MultiMesh는 실측으로 draw call을 크게 줄여 저사양 목표에 직접 기여한다.
- 리그 경계가 상태 이름 8개뿐이라 마스코트 교체가 리그 파일 하나 교체로 끝난다(REQ-CHAR-010·012).
- 결과는 BoardSimulation이 정하므로(ADR-0004) 애니메이션 길이·품질이 퍼즐 판정에 영향을 주지 않는다.

## 대안과 기각 이유

| 대안 | 기각 이유 |
|---|---|
| Blender로 모델링 | 환경에 없음. 설치·학습 비용, 반복 속도 느림 |
| 외부 에셋 스토어 모델(유료·라이선스 불명) | 독자 IP·라이선스 위험, 원문 §16-11 유료 의존 금지 |
| 루트 모션 애니메이션 | 탐험(물리)과 퍼즐(칸 단위 트윈)이 같은 리그를 쓰기 어렵다 |
| 캐릭터를 PlayerController 안에 직접 구현 | 교체 경계가 없어 원문 §5.1 위반 |
| 타일마다 MeshInstance3D | 실측 draw call 폭증(1,176), 저사양 목표 위협 |

## 결과

- 장점: 외부 도구 없이 빠른 반복, 저사양 친화, 마스코트 교체 경로 확보, 스타일 일관성.
- 단점: 절차적 캐릭터는 표현력에 한계가 있다(귀여움·감정 표현) — 마스코트 GLB 교체를 대비해 상태·소켓 계약을 지금 고정. 절차 생성 비용은 캐시(`core` 범위)로 한 번만.
- 후속 작업: Phase 2에 `ProceduralBokoRig`·`RigFactory`·가짜 리그로 바꾸는 교체 테스트, 성능 측정(PERFORMANCE_PLAN). B3가 캐릭터 비율·팔레트·애니메이션 느낌을 GAME_DESIGN·UI_UX_SPEC에 정의.

## 관련 REQ·문서

- REQ-CHAR-001~014·901·902, REQ-MODE-903, REQ-PERF-002~007, REQ-PLAT-008, REQ-BRAND-015~017
- BRIEF D-004·D-013·D-014·D-015, ARCHITECTURE §7·§9, TECH_SPIKE_REPORT §4

## 개정 이력

- 개정(2026-11-28, I1 통합 — 결정 유지): CharacterRig 소켓에 **`face`** 추가(`head`·`back`·`hand_r`·`face` — 안경 같은 얼굴 장식, GAME_DESIGN DM-GD-09). 꾸미기 `visual.socket`(선택)으로 고른다(DATA_MODEL §11.2).
- 개정(2026-11-28): 퍼즐 3D는 CodingEditorScreen 안 **SubViewport(`own_world_3d=true`)** 에 그린다(D-037, ADR-0020) — 퍼즐 조명·환경은 메뉴·허브와 분리되고, Compatibility에서 그 조명·그림자·발밑 화살표(`no_depth_test`)를 Phase 3 첫 주에 확인한다. 구름 발판 표현 키 `core.visual.timed_platform`(D-031). 리그 코드는 배치 방식과 무관하다.
- 개정(2026-12-25, ADR-0030 — D-193): 결정 1의 "플랫 셰이딩"은 땅 · 나무 · 건물 · 판에만. 캐릭터와 꾸미기는 매끈한 법선. 빛 · 하늘 · 구운 명암 = ADR-0030.
