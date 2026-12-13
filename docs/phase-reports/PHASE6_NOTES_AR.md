# Phase 6 단계 1a — P6-AR 아트 · 애니 메모 (작업자 메모, 정본 아님)

> 지시: Queen → P6-AR(2026-12-13). 읽은 것: `PHASE6_STEP1_BRIEF.md` §1 · §2 · §3.5, `PHASE4_STEP2_BRIEF.md` §2 · §3, `PHASE6_NOTES_S.md`(3절 접두 · N-S-02 · N-S-03),
> GAME_DESIGN v0.4.10 §3.1~§3.5 · §4.2.3 · §7.5 · §7.6 · §7.7 · §9.5~§9.9, UI_UX_SPEC §7.6 · §7.7, `PHASE6_SURVEY_STRUCTURE.md` A.2 · C.2 · C.3 · D.3,
> DATA_MODEL "Core 카탈로그 꼴", 기존 생성기(`presentation/procedural/**`) · 리그(`presentation/characters/**`) · 퍼즐 보드(`presentation/puzzle/**`).
> 기준 커밋 `2103862`(`git merge-base --is-ancestor 2103862 HEAD` 참). 가지 `worktree-agent-a12b3a8d84b17b835`.

## 1. 진행 표

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 · 가져오기 | 완료 | 기준 커밋 참 · `--import` 종료 0 |

## 2. 만든 것 · 바꾼 것

(작업하며 채운다)

## 3. 정본과 다르게 한 곳 · 정해 둔 것 (N-ARnn)

| # | 무엇 | 왜 |
|---|---|---|

## 4. 자산 키 줄 — SN 병합 뒤에 넣을 것(지금은 넣지 않음)

`core/data/assets/asset_keys.json` 메시·효과 줄(GAME_DESIGN §9.9 키 이름 그대로 · 생성기는 이미 있음). 1a 소유 = P6-SN(소리·음악 줄)이라 **이 가지에서는 고치지 않는다**(브리프 §3.5).
Queen 지시가 오면 main을 따라잡고 아래 10줄을 그대로 넣는다(I0가 넣어도 같다).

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
| `tools/ci/g --headless --path . --import` | 종료 0 |

## 6. 변경 요청 · 다음 작업자에게

| 받는 이 | 요청 |
|---|---|

## 7. Queen 결정 요청

| # | 무엇 | 제안 |
|---|---|---|
