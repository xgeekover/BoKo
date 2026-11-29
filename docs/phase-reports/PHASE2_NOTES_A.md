# Phase 2 작업 메모 — P2-A 캐릭터 리그·절차 로우폴리 자산·CC0 효과음 (작업자 메모, 정본 아님)

> P2-A가 단계마다 진행 상황과 "정본과 다르게 한 곳"을 적는다. 설계 정본(docs/**의 ARCHITECTURE·DATA_MODEL·TEST_PLAN·ADR·GAME_DESIGN)은 고치지 않았다.
> 형식: `N-Axx` = 정본과 다름 / 보충 — "정본 §… — 무엇 — 이유 — 제안". 계약 질문·변경 요청은 따로 표시.

## 진행 상황

| 단계 | 상태 | 비고 |
|---|---|---|
| 0. 시작 확인 | 완료 | worktree HEAD = `c2c48e9`(merge 불필요). 기준선 `tools/ci/run_ci.sh` → `CI_VERDICT RESULT: PASS failed_checks=0`(424 testcase, run_id `20261129T215507Z-c2c48e9-oycu`) |
| 1. 정본 읽기 | 완료 | PHASE2_PLAN(P2-A 행·D-050), WAVE1_BRIEF §2~§5, BRIEF §8·D-001~D-050, ADR-0010, ARCHITECTURE §2.3·§2.4·§5.9·§5.14.6·§9·§10.1·§10.2, DATA_MODEL §1.1·§1.6·§8.2.1·§8.3·§11.2, PERFORMANCE_PLAN §5.1~§5.6, TEST_PLAN §3.13(PB)·PS-T08·PS-T11, GAME_DESIGN §1.3·§3·§7.6·§9·§10, UI_UX_SPEC §7.1. 무드보드 jpg는 git 제외라 이 worktree에 없다 — GAME_DESIGN §9.1의 원칙(A1~A6)만 따랐다(메인 체크아웃은 읽지 않는다 — 공통 지시 §2) |
| 2. 절차 생성기 | 완료(1차) | `presentation/procedural/`: `LowPolyMeshBuilder`(면 법선 플랫 셰이딩, 정점 색, 상자·깎은 상자·원기둥·구·돔·초타원 둥근 상자·토러스·띠·울퉁불퉁 구), `LowPolyPalette`(theme.palette 6색 → 소품 색 계산, 공유 재질), `LowPolyProps`(나무 2·바위 2·풀·꽃·울타리·다리·작은 집·구름), `LowPolyTerrain`(허브 섬 — 들로네 윗면·흙 띠·바위 뿌리, 작은 섬, 언덕, 보드 타일), `LowPolyCosmetics`(모자 4·옷 2·장신구 2·NPC 장신구 4), `BokoParts`·`NpcParts`, `ProceduralAssetLibrary`(생성기 목록·캐시·기본 붙일 자리), `PropScatter`(MultiMesh, 16 m 덩어리, 인스턴스 색, visibility_range_end) |
| 3. 리그·RigFactory | 완료(1차) | `ProceduralRig`(@abstract 공통 — 위상 트윈 2개 + 상태별 평행 트윈), `ProceduralBokoRig`, `ProceduralNpcRig`(7모양), `RigFactory`(키 → source → 등록된 구현, 데이터·코드 두 교체 길) |
| 4. 자산 키 | 완료(메시·리그) | `core/data/assets/asset_keys.json` rig 8 · mesh 26 (sfx는 5단계) |
| 5. CC0 효과음 | 진행 중 | Kenney 공식 사이트에서 팩 5개 받음·라이선스 확인(아래) |
| 6. 테스트(PB-T01 + 단위) | 완료(1차) | 4 suite 31 케이스 통과(아래 실행 기록) |
| 7. 화면 확인 스크린샷 | 완료(1차) | `build/evidence/P2/rig/` 26장 + 시트 2장 |

## 정본과 다르게 한 곳 / 보충 (Queen 검토 요청)

(작업하며 채운다)

## 실행 기록 (실제로 돌린 명령과 결과 요지)

| 명령 | 결과 |
|---|---|
| `tools/ci/run_ci.sh`(기준선, 수정 전) | run_id `20261129T215507Z-c2c48e9-oycu` · `CI_VERDICT RESULT: PASS failed_checks=0` · 424 testcase |
