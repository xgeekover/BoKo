# Phase 5 단계 1.5 작업자 브리프 — P5-I0 통합 수정 · Core 0.2.0 (Queen, 2026-12-12)

> 작업 전에 끝까지 읽는다. 공통 규칙 = `PHASE4_STEP2_BRIEF.md` §2·§3(메모 `PHASE5_NOTES_I0.md`, 커밋 신원·끝 두 줄, 개인 경로 0, R1 함정). 계획 = `PHASE5_PLAN.md`, 결정 = BRIEF D-092~D-098, 단계 1 결과 = `PHASE5_NOTES_{S,T,V,WA,WB,P,E1,E2}.md`(Core 쪽 — main에 병합됨)와 콘텐츠 메모 `PHASE5_NOTES_{C2,C3,C4}.md`(각 가지 — `git show <가지>:docs/phase-reports/PHASE5_NOTES_C*.md`).

## 1. 목표와 소유

- 단계 1 Core 쪽 8개 가지를 합친 main에서 **어긋남을 고치고**, 콘텐츠 세 가지가 요청한 Core 몫을 **동결 전에** 넣은 뒤 **Core 0.2.0**을 만든다. 이 단계는 **너 혼자** Core를 고친다 — 소유 = `core/**` · `presentation/**` · `localization/**` · `assets/**` · `project.godot` · `tests/**` · `tools/**` · 정본 문서(`docs/architecture/**` · `docs/game-design/*.md`(월드 짝 문서 제외) · `docs/quality/**` · `docs/module-system/**` · `docs/performance/**`) · `CHANGELOG.md`. **`modules/**`와 월드 짝 문서 `docs/game-design/worlds/**`는 고치지 않는다**(콘텐츠 가지 몫).
- 판정 원칙(P4-I1 교훈): 제품이 맞으면 시험 준비를 고치고, 제품이 틀리면 제품을 고친다. 판정 뜻을 약하게 하지 않는다. 화면 시험은 그려진 값 · 실제 목적지 · 키보드 길. 변이로 판별력.
- R-8: module_id 문자열을 `core/**`·`presentation/**`에 쓰지 않는다.

## 2. 콘텐츠 미리 합치기 (동결 전에 Core 요청을 다 찾는다)

- 버리는 가지(`p5-i0-content-probe` 등, **병합·push 금지**)에 main + 콘텐츠 세 가지(`worktree-agent-a4466781fd0ee9428` W2 · `worktree-agent-a02bb4812b2da97c8` W3 · `worktree-agent-ad75e42acc45c1bfc` W4)를 합쳐 Core 버전만 임시로 0.2.0으로 두고 `run_ci.sh --phase 5`(headless — 판정은 참고)를 돌린다. 실패마다 **Core 몫인지 콘텐츠 몫인지** 가른다 → Core 몫은 네 가지(main 기준)에서 고치고, 콘텐츠 몫은 메모 "콘텐츠 요청"(어느 월드 · 무엇)으로 Queen에게. W3 가지는 아직 s05를 다시 만드는 중일 수 있다 — 그 시점 가지를 쓰고 커밋을 메모에.
- 콘텐츠 가지 시험 결과가 "고정 목록 단언" 등 tests 쪽이면 지금 고친다(동결 뒤 콘텐츠 PR은 tests를 못 고친다 — G-1).

## 3. 할 일 (Queen이 모은 목록 — 번호를 메모 반영표에 그대로)

1. CR-P1 `coding_editor_screen.gd`: `BoardPresenter.fog_changed` → `marks.set_fog_cells`, 처음 값 `get_fog_hidden_cells()`.
2. CR-P2 정본 문구: ARCHITECTURE · PERFORMANCE_PLAN(**MM-6·TX-1 예외 — 안개 보드에만 Core 셰이더 하나, Queen D-098 승인**) · UI_UX_SPEC 6.16절(N-P01~P09).
3. CR-WB1 `procedural_rig.gd`: 꾸미기 색이 모든 면을 칠함 → 투명 면(비눗방울 헬멧 유리) 제외 + 시험.
4. Q-WB1 GAME_DESIGN 3.6절: 셈 = 두 다리 상자 몸(D-098).
5. CR-C2-2 · CR-C3-1 · CR-C4-1 `text_limits.json`: 목표 칩 `label_key` 범주(Q-P5-9 — 키 꼴 `<module>.stage.<id>.goal.<name>`, 요약 30/64 제안 — 정본 UI_UX_SPEC·UX-A07에 맞춰 확정) + 목표 칩이 실제로 그 문장을 그리게(이미 그리면 시험만).
6. CR-C4-3 Core 문장: 변수 이름표 `core.var.fuel` 등 W4가 쓰는 변수 이름 · `core.npc.tangly.name`(탱글이가 Core NPC인지 정본으로 확인 — 아니면 모듈 키로, 메모에).
7. CR-C4-2 CT-T05가 `value_number`를 새 블록으로 셈 → 정본(GAME_DESIGN 4.2.1 ③ "새 블록")의 뜻대로 판정 규칙을 정하고 시험을 맞춘다(약하게 하지 않는다 — 근거를 메모에).
8. **CR-C4-7 장치 켜짐/꺼짐이 색·밝기로만 다름**(`entity_view.gd`) → 모양 변화(UI_UX_SPEC 8절 색만으로 구분 금지). W1 장치에도 같이 — 기존 결함 성격(보고서에 "P5에서 고친 기존 결함"). C3 버섯 스위치 → 덩굴 다리 연결도 보드에서 모양으로 보이는지 확인(C3 메모).
9. **CR-C4-8 "꺼 둔 채로"(바꾸면 안 되는) 목표의 실패 설명이 반대로 말함** → 목표 종류에 맞는 실패 문장(또는 목표 칩 `label_key`를 실패 설명에) + 시험. C3 함정(다리 접힘 → 물에 빠짐)의 실패 설명이 원인을 말하는지도.
10. CR-E1-1·2 ARCHITECTURE GM-8 "허브가 탐험 HUD를 거쳐" · `get_pending_world_complete` 용도 · 공개 보조 이름 기록.
11. Q-E2-2 DATA_MODEL 7.8절 "3단계 유령 = 첫 **성공** 기준 해답" · E2 메모 7절 보조 이름 → ARCHITECTURE 7.2절 P5 블록.
12. Q-C4-1 확인: 데이터 결함(`max_functions` 기본값 · 미리 만든 변수 선언 누락)이 엔진 `internal_error`로만 드러났다 → ModuleValidator가 **모듈 오류**로 잡는지 시험으로 보이고, 아니면 검증을 보강(코드 수가 늘면 MODULE_SYSTEM 3.4 표·M6). 엔진이 데이터 결함으로 `internal_error`를 내는 것 자체가 맞는지(CODING_ENGINE 기준)도 한 줄.
13. P5-T SCN-04(`test_w1_playthrough.gd`) 미션 끝 분기 규칙과 E1 월드 완료 흐름이 함께 맞는지.
14. 정본 동기화: CR-C4-5 GAME_DESIGN 5절·DATA_MODEL 7.6절 W4 문장 · GAME_DESIGN 표(스테이지 수 W2 10 · W3 10 · W4 12, C2~C4 재설계 — 팔레트 줄임 · 함정 · s08 `reach` 등)를 콘텐츠 메모와 맞춤(월드 짝 문서는 건드리지 않음).
15. **CR-C3-5 안개 속 덫 — 새 선택 필드 `presentation` 안 새 선택 필드 `fog_reveal`**(Queen D-098 결정): 스테이지가 엔티티 id 목록을 주면 그 엔티티는 안개 안에서도 그린다(타일은 안개 그대로). W3 덫 스테이지(s03·s05·s07·s09·s10 — 안개를 쓰는 스테이지가 모두 덫 스테이지)에서 스위치·연결된 다리가 시작부터 보이게. DATA_MODEL 표 · `StageDefinition` 접근자 · 검증(엔티티 id 참조 — 없으면 기존 코드 `REF_UNKNOWN_ID`, 꼴 = `STAGE_*`) · 스키마 사본 재생성(MT-165) · `BoardPresenter`/`BoardFog`가 숨김에서 뺌 · 시험(그려짐을 본다) · 변이. 스키마 버전 불변(선택 필드). C3 가지(`746e6f9`)가 이미 `["switch_1", "bridge_1"]`을 넣었는데 **지금 검증기·스키마가 알 수 없는 `presentation` 키를 거부도 경고도 안 했다** → `presentation` 안 알 수 없는 키의 정본 정책(DATA_MODEL — 앞으로 호환 경고인지 오류인지)을 확인하고, 정책과 코드가 어긋나면 고친다(오타가 조용히 지나가면 안 된다). **CR-C3-6** 물에 빠진 실패의 원인 문장("다리가 접혀서" — 지금 "다리를 펼 방법이 있을까?"는 덫에서 반대 뜻) — 9번과 같은 묶음: 실패 설명이 원인 엔티티 상태(스위치가 눌려 다리가 접힘)를 보고 고르게. 스위치 → 다리 연결을 보드에서 모양으로(8번과 같은 묶음).
16. 선택: CR-WB2 공장 `_slab`·`_rod` → 공유 도우미(시험 불변이면).
17. 창 모드 + xx 의사 로캘: 새 화면(끝 화면 · 월드맵 이야기 고르기 칸 · 안개 · 유령 띠 · 함께 풀기 · 🤝 칩 · 보상 화면 새 줄)을 Expanded·Compact · ko·en·xx로. **화면 잠금**: `ioreg -n Root -d1 | grep CGSSessionScreenIsLocked`로 확인 — 잠겨 있으면 headless까지 하고 메모에 "창 확인 대기"로 남긴 뒤 보고(Queen이 사용자에게 잠금 해제를 부탁한다). 풀려 있으면 `caffeinate -dimsu`로 `run_ci.sh --phase 4 --windowed --w2`.
18. **Core 0.2.0**: `core/domain/common/core_info.gd` `CORE_VERSION` · `project.godot` `config/version` · CHANGELOG `[0.2.0]` 절(Core 0.2.0 내용을 이름으로 — D-094: 자산 키 38 · 새 선택 필드 · 월드 완료 흐름·끝 화면 · 힌트 2·3단계·함께 풀기 · 안개 · 검증기·스키마 내보내기 · G-1·G-3 도구 · 이 단계 수정) · 이 버전 변경이 깨는 시험(버전 글자 단언 등)을 고친다. 동결 표지(태그는 Queen) — 메모에 동결 기준 커밋.

## 4. 검증 · 끝낼 때

- 마지막 커밋 위에서 `tools/ci/run_ci.sh --phase 4 --rehearsal`(깨끗한 트리): 시험 실패 0 · 필수 645 · PR1 PASS · M1~M7·S1·V12 PASS(창 9 미실행만 R3). `--phase 5` 참고 판정(CU1은 콘텐츠 병합 전이라 `merges=0` FAIL이 정상 — 그 밖 0). 콘텐츠 미리 합치기 가지에서 `--phase 5` 다시 — 남은 실패가 모두 "콘텐츠 요청"으로 설명되어야 한다. R1·R2 0.
- 메모 `PHASE5_NOTES_I0.md`(반영표 1~18 · 미리 합치기 결과표 · 콘텐츠 요청 · 정본 다르게 한 곳 · 돌린 명령과 결과 · Queen 결정 요청)를 커밋. 최종 응답 40줄 이하. **push 금지.**
