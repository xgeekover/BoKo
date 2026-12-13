# Phase 6 단계 1a · 1b — P6-AR 아트 · 애니 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P6-AR(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` §1 · §2 · §3.5, `PHASE4_STEP2_BRIEF.md` §2 · §3, `PHASE6_NOTES_S.md`(3절 접두 · N-S-02 · N-S-03),
> GAME_DESIGN v0.4.10 §3.1~§3.5 · §4.2.3 · §7.5 · §7.6 · §7.7 · §9.5~§9.9, UI_UX_SPEC §7.6 · §7.7, `PHASE6_SURVEY_STRUCTURE.md` A.2 · C.2 · C.3 · D.3,
> DATA_MODEL "Core 카탈로그 꼴", 기존 생성기(`presentation/procedural/**`) · 리그(`presentation/characters/**`) · 퍼즐 보드(`presentation/puzzle/**`).
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 가지 `worktree-agent-a12b3a8d84b17b835`.

## 1. 진행 표

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 · 가져오기 | 완료 | 기준 커밋 참 · `--import` 종료 0 |
| 1. 생성기(꾸미기 7 · 바람방울 · 효과 2) · 예산 행 | 완료 | 커밋 `6e049e8` |
| 2. 리그 다듬기(금빛 · 꾸미기 움직임 · 두리번 · ★★★) · 퍼즐(무늬 · 동전 · 별 수) | 완료 | `6e049e8` · `518595c` |
| 3. 새 블록 카드 그림 · 시험 4묶음 | 완료 | `518595c` · `33506d2` |
| 4. 아이콘 SVG 40 · 시험 | 완료 | `d202ccb` |
| 5. 창 그림 확인 | 완료(로컬) | `build/evidence/P6/ar/*.png` — 커밋 밖. 독창성 · 실루엣은 **사람 확인 대기** |
| 6. 자산 키 10줄 | **대기** | P6-SN 병합 뒤(4절) |
| 7. 마지막 CI | 완료 | 5절 — 판정 FAIL(예상 3개뿐) |

## 2. 만든 것 · 바꾼 것

| 파일 | 내용 |
|---|---|
| `presentation/procedural/lowpoly_cosmetics.gd` | 꾸미기 7: `outfit_bowtie`(76) · `outfit_star_vest`(100) · `acc_pinwheel`(57, variant 1 = 도는 날개 42 — 원점 = 회전축 `PINWHEEL_HUB`) · `acc_lantern`(96 + 발광 구 24 = 두 번째 표면) · `acc_kite`(108) · `hat_crown`(138 — 블록 5개 = `BlockStyles` 범주 색, 앞 보석) · `acc_tangly`(146 — `core.rig.tangly` 구름 0.42배, 왼어깨 위 `TANGLY_FLOAT`). 망토 경첩 `CAPE_HINGE`. 숫자 = 삼각형(설계 목표 300 · 예산 600 안) |
| `presentation/procedural/lowpoly_collectibles.gd`(새) | `wind_bell`(144 ≤ hub_rock 150): 원점 = 고리 가운데(마커 자리), 종 몸 가운데 `BELL_CENTER` (0, −0.19, 0), 리본 끝 `HANG_DEPTH` 0.52 아래 |
| `presentation/procedural/procedural_fx.gd` | `fx_bell_glint`(한 번 6 · 늘 4, 상한 12) · `fx_equip_twinkle`(한 번 20 · 늘 4, 상한 24) · `particle_cap` · `build_for(…, reduce_motion)` · `build_still`(입자 없는 멈춘 반짝 하나 — 16삼각형, 한 번이면 같은 시간 뒤 지워짐) |
| `presentation/procedural/procedural_asset_library.gd` | 생성기 등록(7 = cosmetic, `wind_bell` = prop) · 기본 붙일 자리 · 발광 표면(`glow_material` — 그늘 없음, 라이브러리당 하나) |
| `presentation/procedural/lowpoly_palette.gd` · `lowpoly_puzzle.gd` | `tile_style`(기본 grass) · `TILE_STYLES` · `tile_style_variant` · `tile_ground(p, variant)` 윗면 무늬(grass 50 · metal 48 · forest 46 · space 46 ≤ 60) · `piece_coin` = 바닥 원판(88 — 높이 0.012~0.068, 돋을새김 별, 손 말풍선 없음) |
| `presentation/procedural/new_block_art.gd`(새) | `NewBlockArt`(Control): 블록 동작 되풀이 2D 보코 장면(8종) + 범주 칩 + 리본(글자 = 부르는 쪽), 움직임 줄이기 = 멈춘 한 장 |
| `presentation/characters/procedural_rig.gd` · `procedural_boko_rig.gd` | 금빛 금속성 0.3 · 꾸미기 움직임 · 8초 두리번 · ★★★ 블록 불꽃 · `set_reduce_motion`(아래 "CS에게") |
| `presentation/puzzle/board_view.gd` · `board_presenter.gd` · `entity_view.gd` · `puzzle_stage.gd` | 땅 타일 무늬 variant + 칸마다 90° 돌림(`ground_turns`) · `set_outcome_stars` → success params `{"stars": n}` · 리그에 움직임 줄이기 · 코인 `Spin` 회전 · `tile_style_of`(월드 → 스테이지 덮기) · `stage_evaluated` 구독 |
| `assets/ui/icons/{cosmetics,achievements}/*.svg`(+ `.import`) | 꾸미기 Core 19 · 업적 Core 21 — 자체 제작(48 격자 · 획 3~5 · 잉크 #1F2A44 + 강조 한 색 · 글자 없음 · `svg/scale=2.0`) |
| `tests/performance/budgets.json` | 생성기 행 8(7 × `cosmetic_item` · `wind_bell` = `hub_rock`) |
| `tests/unit/presentation/procedural/` | `test_p6_cosmetics_collectibles.gd`(7) · `test_p6_board_style_coin.gd`(3) · `test_p6_new_block_art.gd`(3) · `test_p6_icons.gd`(1) · `p6_pending_keys.gd`(대기 키 도우미) · 기존 2파일 역방향 검사에 대기 면제 |
| `tests/unit/presentation/characters/test_p6_rig_polish.gd` | 7 |

**CS(P6-CS 1b — 로드아웃 해석기)에게 — 리그 쪽 공개 길**: `apply_cosmetics(loadout)`(slot → visual, 꾸미기 노드 이름 `Cosmetic_<slot>`, 부모 = 소켓 그대로) ·
`get_cosmetic_node(slot)` · `get_socket(&"head"|&"back"|&"hand_r"|&"face")` · `get_body_color()` · `get_body_metallic()` · `ProceduralRig.body_metallic(color)` ·
`set_reduce_motion(on)`/`get_reduce_motion()`(CharacterRig 계약 밖 — 부르는 쪽은 `has_method`로, ADR-0010 결정 5 시험이 구현 이름을 막는다) ·
`reset_idle_timer()`(입력 있음 — 탐험 컨트롤러가 부르면 "입력 없음 8초"에 더 가깝다) · `is_glancing()` · `get_cosmetic_motion(slot)` ·
바람개비 돌림 노드 `Cosmetic_accessory/Spinner`. 입기 반짝 = `ProceduralFx.build_for(&"fx_equip_twinkle", palette, false, ratio, reduce_motion)`를 보코 발밑에(링 반지름 0.45 · 높이 0.5).
**허브 배치기(C)에게**: 바람방울 = `core.mesh.wind_bell` 원점 고리(마커 = 매다는 점), 반짝 = `build_for(&"fx_bell_glint", palette, true, ratio, reduce_motion)`를 같은 마커에(입자 자리는 `BELL_CENTER` 둘레로 이미 맞춤).

## 3. 정본과 다르게 한 곳 · 정해 둔 것 (N-ARnn)

| # | 무엇 | 왜 |
|---|---|---|
| N-AR01 | **(1b 끝 — 8절: 키 넣고 대역 지움)** 1a: 자산 키 10줄을 넣지 않고 시험은 `p6_pending_keys.gd`(실제 키 표 + 빠진 줄)로 본다. 기존 역방향 검사(생성기 → 키)는 "목록에 있고 실제 파일에 없는" 생성기만 건너뜀 | 키 파일 1a 소유 = P6-SN(브리프 §3.5). 줄이 들어오면 면제가 저절로 꺼지고 실물 줄을 본다 — 병합 뒤 도우미를 지워도 된다 |
| N-AR02 | 랜턴 "약한 발광 구" = 두 번째 표면 + 그늘 없는 재질(빛 계산 없음 — OmniLight 안 씀). 꾸미기 색은 이 표면을 물들이지 않는다 | Compatibility · 저사양(빛 수 늘리지 않음). 유리(hat_bubble) 두 번째 표면과 같은 꼴 |
| N-AR03 | 번쩍임 ≤ 3회/초 해석: 입자마다 크기 곡선 봉우리 1개(깜빡임 없음), 늘 도는 효과는 입자 수 ÷ 수명 ≤ 3, 한 번 효과는 한 번 터짐(수명 ≥ 1 s). 입기 반짝 늘 도는 꼴 = 4개 | UI_UX_SPEC §7.7 — 작은 면적이지만 보수적으로 |
| N-AR04 | `tile_style` = 라이브러리 팔레트 칸(색이 아니라 무늬라 `theme.palette` 밖) → 땅 타일 variant. 무늬 색 = 윗면 색 밝게·어둡게(월드 팔레트를 따름). 땅 타일을 칸마다 90° 돌림(결정적) | GAME_DESIGN §9.9 "기존 타일 생성기 인수 — 새 키 아님" |
| N-AR05 | 두리번 시계 = "쉬는 자세(idle 반복 · 한 번 재생 없음)가 이어진 시간" — `play_state` · 움직이기(≥ 0.05) · `reset_idle_timer()`가 0으로. 한 쉬는 동안 한 번. 조용한 한 번 재생(state_finished 없음) · 보코만 | 리그는 입력을 모른다. 퍼즐(코드 짜는 동안)·허브 둘 다 "가만히 8초"로 같게 |
| N-AR06 | ★★★ 판단 = `StageManager.stage_evaluated`의 별 수를 `BoardPresenter.set_outcome_stars`로(평가가 결과 연출보다 먼저 — EC-END1 같은 호출 사슬). 모르면 예전 params `{}` | CharacterRig 계약(play_state params)만 쓴다 |
| N-AR07 | 블록 불꽃 = 기존 `fx_block_scatter`(코딩 블록 4색 · 20입자)를 주머니 위에서(새 키 아님) | §9.9 새 효과 2종에 없음 |
| N-AR08 | 새 블록 카드 그림은 `presentation/procedural/new_block_art.gd` — 카드(`presentation/editor/new_block_card.gd`, P6-ED)에 붙이지 않았다 | 소유 밖. 6절 변경 요청 |
| N-AR09 | 금빛 = 금속성 0.3 + 거칠기 0.5 · metallic_specular 0.5(몸·팔다리 재질). 하늘 반사가 없는 배경색 환경에서는 노랑이 어둡게(겨자색) 보인다 — 창 그림 확인 | 정본 값 그대로. 허브 하늘 환경에서 다시 볼 것(사람 확인) |
| N-AR10 | **사람 확인 대기**(통과로 세지 않음): 왕관 실루엣 · 꾸미기 7 · 바람방울 · 아이콘 40의 독창성/24 px 가독성, 카드 그림 | 브리프 §3.5 "원작성 — 사람 눈" |

## 4. 자산 키 줄 — SN 병합 뒤에 넣을 것(1b에 넣음 — 8절)

`core/data/assets/asset_keys.json` 메시·효과 줄(GAME_DESIGN §9.9 키 이름 그대로 · 생성기는 이미 있음). 1a 소유 = P6-SN(소리·음악 줄)이라 **이 가지에서는 고치지 않는다**(브리프 §3.5).
Queen 지시가 오면 main을 따라잡고 아래 10줄을 그대로 넣는다(I0가 넣어도 같다). 넣은 뒤 `tests/unit/presentation/procedural/p6_pending_keys.gd`는 할 일이 없어진다(지워도 됨 — 면제는 저절로 꺼짐).

```json
    { "key": "core.mesh.outfit_bowtie", "kind": "mesh", "source": "procedural:outfit_bowtie" },
    { "key": "core.mesh.outfit_star_vest", "kind": "mesh", "source": "procedural:outfit_star_vest" },
    { "key": "core.mesh.acc_pinwheel", "kind": "mesh", "source": "procedural:acc_pinwheel" },
    { "key": "core.mesh.acc_lantern", "kind": "mesh", "source": "procedural:acc_lantern" },
    { "key": "core.mesh.acc_kite", "kind": "mesh", "source": "procedural:acc_kite" },
    { "key": "core.mesh.hat_crown", "kind": "mesh", "source": "procedural:hat_crown" },
    { "key": "core.mesh.acc_tangly", "kind": "mesh", "source": "procedural:acc_tangly" },
    { "key": "core.mesh.wind_bell", "kind": "mesh", "source": "procedural:wind_bell" },
    { "key": "core.fx.bell_glint", "kind": "fx", "source": "procedural:fx_bell_glint" },
    { "key": "core.fx.equip_twinkle", "kind": "fx", "source": "procedural:fx_equip_twinkle" },
```

## 5. 실제로 돌린 명령과 결과

| 명령 | 결과 |
|---|---|
| `tools/ci/g --headless --path . --import` | 종료 0(여러 번 — 새 `.uid` · 아이콘 `.import`) |
| `tools/ci/g --headless --path . --script res://tools/ci/check_scripts.gd` | `CHECK files=663 errors=0` |
| `tools/ci/run_tests.sh … --add tests/unit/presentation/{procedural,characters,puzzle}` | 137 testcases, 실패 0(아이콘 시험 1 · 카드 그림 3은 따로 다시 — 실패 0) |
| `asset_check.gd` · `i18n_check.gd` · `check_brand.sh` · `check_layers.sh` | PASS · PASS · PASS · PASS(경고 1 = 기존 perf 견본 썸네일) |
| `python3 -I tools/ci/extract_planned_tests.py …` | `total=664 r4=pass` |
| `python3 docs/_shared/review/r1/run_all.py` | 종료 0 · `R1 ALL PASS`(192/192) |
| 창 그림(`tools/ci/g --path . --windowed` + 임시 스크립트) | 4장 `build/evidence/P6/ar/`(앞 · 뒤 · 타일 · 카드 그림) — 커밋 밖, 사람 확인 대기 |
| `tools/ci/run_ci.sh --phase 6`(깨끗한 커밋 트리 `0681f78`) | run `20261213T015654Z-0681f78-ugys` · 끝 줄 `CI_VERDICT RESULT: FAIL failed_checks=3` — C6 종료 0 · testcases 1,686(기존 1,665 + 이 가지 21) · `REQUIRED_TESTS … required=663 missing=9 failed=0`. FAIL 3 = R1(missing_in_source 9 — 모두 다른 작업자 ID: RW-T19·T20 PR · IT-SL-13 CS · IT-SL-14 EX · IT-LO-09 AX · ES-T15 PC · IT-SL-07·08·SCN-06 T) · R3(창 모드 not_executed 9) · PR1(not_run) = 브리프 §2 예상대로. V3 · V6 · V11 · V12 · L1 · T1 · PI · CU1 · M1~M7 · S1 · G1 PASS. P6-AR 계획 ID = 없음 |

## 6. 변경 요청 · 다음 작업자에게

| 받는 이 | 요청 |
|---|---|
| P6-ED(새 블록 카드) | 무엇: `NewBlockCard`에 `NewBlockArt`를 끼운다(`setup(block_id, category)` · `set_ribbon_text(tr(<키>))` · 설정 reduce_motion이면 `set_reduce_motion(true)`). 왜: "보코가 그 동작을 하는 반복 그림 · NEW 리본"(카드 머리 주석 P6 몫). 제안: 리본 문장 키 하나(예 `ui.new_block.ribbon` ko "새 블록!" · en "NEW")를 ED 로케일 예약 칸에 |
| P6-C · 허브 소유자(I0 경유) | 무엇: 허브 보코에 `set_reduce_motion`(has_method) 연결 · 입력이 있을 때 `reset_idle_timer()`. 왜: 꾸미기 움직임 · 두리번을 움직임 줄이기에서 멈추고 "입력 없음 8초"에 맞추려고. 제안: 퍼즐은 이 가지에서 이미 연결(BoardPresenter) |
| P6-PR(카탈로그) | 무엇: 새 꾸미기 7개 `visual.color` = null(메시 정점 색이 곧 디자인 — 색을 주면 불투명 표면 전체가 한 색), `icon` = 이 가지의 SVG 경로 그대로. 금빛 = `body_color` `#F2C14E`(리그가 금속성 0.3을 스스로 붙인다) |
| P6-CS(1b) | 2절 "CS에게" 목록. 꾸미기 노드를 다시 만들 때는 `apply_cosmetics` 한 번(움직임 · 돌림 노드도 같이 다시 만든다) |
| Queen / I0 | 4절 자산 키 10줄 병합 순서 |

## 7. Queen 결정 요청 (1a — 결정 D-114: Q-AR-1 → BUG-0064 · Q-AR-2 = 제안대로 · Q-AR-3 → I0 — 8절)

| # | 무엇 | 제안 |
|---|---|---|
| Q-AR-1 | GAME_DESIGN §7.5 규칙 ② "body_color는 네 월드 tile_top과 명도 차 ≥ 25(L*)"를 정본 색이 **하나도** 다 지키지 못한다 — 색마다 적어도 세 월드에서 25 미만(계산 — CIE L*, D65): 산호 66.4 · 라벤더 70.1 · 바다 59.2 · 산딸기 57.1 · 금빛 80.5 vs tile_top W1 74.7(#7CCB5B) · W2 71.7(#9FB2C4) · W3 68.3(#5DB88A) · W4 87.5(#D3DCEB). 가장 작은 차 = 라벤더/W2 1.6 · 산호/W3 1.9 · 금빛/W1 5.8 (25 넘는 짝은 바다/W4 28.3 · 산딸기/W4 30.4 둘뿐) | 규칙을 "보코 외곽 · 그림자 · 얼굴판으로 갈림"(실제 화면 대비)으로 다시 쓰거나 색을 정본에서 바꾸기 — 이 가지는 정본 색 그대로(시험·CI 판정 아님, 보고만) |
| Q-AR-2 | 두리번 시계(N-AR05)를 "리그 쉬는 시간"으로 둔 것 — 정본 "8초 이상 입력이 없으면"과 다르다(입력 연결은 컨트롤러 몫) | 그대로 두고 컨트롤러가 `reset_idle_timer()`를 부르게(6절) |
| Q-AR-3 | `set_reduce_motion`을 CharacterRig 계약(ARCHITECTURE §9.1)에 넣을지 | 넣으면 has_method 없이 부를 수 있다. 지금은 계약 밖 선택 기능 |

## 8. 단계 1b (SN 병합 뒤 — main `7c5b5aa` 위, 브리프 §5.1 AR 줄)

| 일 | 상태 | 어디 |
|---|---|---|
| 자산 키 10줄(4절) + `p6_pending_keys.gd` 대역 걷기 | 끝 | `asset_keys.json` 메시 8줄(`hat_bubble` 뒤) · fx 2줄(`stardust` 뒤) — SN 소리·음악 줄 그대로. 키 192 · 중복 0 |
| 퍼즐 보코 입력 때 `reset_idle_timer()`(Q-AR-2) | 끝 | `puzzle_stage.gd` — N-AR11 · 시험 `test_p6_rig_polish.gd` 8번째 |
| CS 장착 한 줄을 퍼즐에 | **못 함 — I0 몫** | `presentation/characters/loadout_resolver.gd`가 main `7c5b5aa`에 없음(CS 1b 아직 병합 전). 자리 = `PuzzleStage._build`의 `rig = factory.create(BOKO_RIG_KEY)` 바로 뒤(주입 리그 `args.rig`에도 걸지는 CS 규약대로) |
| 새 블록 카드 칸 크기 맞춤(CR-ED-4 권장 ≤ 240×160) | 끝(AR 쪽만) | `NewBlockArt.fit_transform` — N-AR12 |

- **대역 걷기**: `p6_pending_keys.gd`(+ `.uid`) 지움. 기존 역방향 검사 두 곳(`test_lowpoly_generators.gd` · `test_hub_landmarks.gd`)은 1a 전 꼴 그대로
  되돌림(건너뜀 없음 — 메시 생성기·효과마다 키가 있어야 통과). P6 시험 2개(`test_p6_cosmetics_collectibles.gd` · `test_p6_rig_polish.gd`)는 실제 키 파일을 읽는다.
- **N-AR11 퍼즐 입력 = 두리번 시계 처음부터**: PuzzleStage는 보드 SubViewport 안이라 화면 입력이 오지 않는다 → 트리에 들어갈 때 창(`get_window()` — 트리 루트 직접 접근은 R-3 위반)의 `window_input`을
  구독(`_disconnect_services`에서 끊음 — 떠나면 끊긴 것을 시험이 봄). GUI가 먹은 입력(블록 끌기 · 단추 · 키)도 센다. 입력 = 누름(마우스 버튼 · 키(반복 제외) · 터치 ·
  패드 버튼) · 끌기(버튼 누른 채 마우스 이동 · 터치 끌기) — `PuzzleStage.is_child_input`. **호버 이동은 세지 않는다**(마우스에 손만 얹어도 8초 두리번이 나오게).
  두리번 중 입력 = 시계만 0(그 두리번은 끝까지 — 리그 1a 규칙 그대로). 리그 구현 이름 대신 `has_method`(ADR-0010 결정 5). 실행 중 걷기는 1a대로 `play_state`가 시계를 0으로.
- **N-AR12 카드 그림 맞춤**: `NewBlockArt`는 늘 ART_SIZE(320×200) 좌표로 그리고 노드 크기에 같은 비율로 줄여 가운데 둔다(`fit_transform`). 카드 칸에 붙이는 쪽이
  `custom_minimum_size = Vector2(240, 160)`으로 바꾸면 0.75배로 들어간다. 제공자 파일 `presentation/characters/new_block_demo.gd`는 **만들지 않았다** — 브리프 §5.1
  ED 줄("Demo 칸에 AR `NewBlockArt` 연결")이 ED 몫이라 같은 파일을 둘이 만들지 않게. ED가 이 폴더에 만들어도 된다(AR 쪽 이견 없음). 본문 예:
  `var a := NewBlockArt.new(); a.setup(block_id); a.set_reduce_motion(reduce_motion); a.custom_minimum_size = Vector2(240, 160); return a`(모르는 블록 = `think` 그림 — null 없음).
- **Queen 결정 반영**: Q-AR-1 → BUG-0064(보코 몸 색 그대로 — 이 가지는 색을 바꾸지 않음, 단계 3 D가 화면 분리를 잰다). Q-AR-2 → N-AR11. Q-AR-3 → I0가 CharacterRig 계약에
  `set_reduce_motion`을 넣는다 — 그 전까지 `BoardPresenter` · `PuzzleStage`는 `has_method` 그대로(계약에 들어가도 무해 — 바꿀 필요 없음).
- 다른 작업자 메모에서 AR 앞 변경 요청 = CR-ED-4(위 N-AR12)뿐. 허브 보코 `set_reduce_motion` · `reset_idle_timer()` = EX(CR-AR) · 새 꾸미기 7 `visual.color` null = I0(CR-AR) —
  이 가지에서 하지 않음. 숲 허브 버섯 손대지 않음.
- **1b 돌린 것(커밋 전, 실제 실행)**: check_scripts 684 errors=0 · asset_check PASS(violations 0 · 경고 1 = 기존 perf 견본 썸네일) · i18n PASS · brand PASS · layers PASS
  (첫 판은 `get_tree().root` R-3 위반 4줄 → `get_window()`로 고침) · 추출기 total=664 r4=pass · R1 192/192. gdUnit: procedural · characters · puzzle · audio ·
  explore_props · integration/explore · module 315개 실패 0 / test_p6_new_block_art · integration/coding · test_puzzle_layout · test_p6_ed_presentation 71개 실패 0 /
  (R-3 고친 뒤) characters · puzzle · test_p6_new_block_art 66개 실패 0. 마지막 CI는 보고서에.
