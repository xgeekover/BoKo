# WF-09 보상 화면 (`reward`, 원문 Reward Screen)

| 항목 | 내용 |
|---|---|
| 씬 | `presentation/menus/reward/reward_screen.tscn` — 퍼즐 화면 위 모달 |
| REQ | REQ-UI-007, REQ-PROG-004~007·009·010·011~015·901·902, REQ-PLAY-013·018, REQ-BRAND-014 |
| 데이터 | `StageResult`(DATA_MODEL §10.9), `RewardGrant`(§11.1), 별 기준 읽기 모델(par·slack → 문장용 숫자), 이전 `best_stars` — **수치는 GAME_DESIGN, 화면은 받은 값을 보여 줄 뿐** |
| 상세 | UI_UX_SPEC §6.11·§6.12 |
| Phase | P4(별·코인·XP·열림) · **P5(월드 완료 흐름 — v0.4.13)** · P6(업적·꾸미기·레벨 업 연출) |

```text
┌──────────────────────────────── 모달 1200×760 (Compact 1040×640) ────────────────────────────────┐
│                         🎉 해냈어!  · 3 다리를 건너자            (`core.ui.reward.title`)         │
│                                                                                               │
│            ★                       ★                       ☆          ← 별 슬롯 120×120, 0.4 s 간격 │
│        목표 달성!             블록 9개 이하              블록 7개 이하     ← `core.ui.reward.star1/2/3`│
│                 블록 9 / 기준 7  ·  걸음 14 / 기준 11       (`core.ui.reward.stats` — 기준 이하면 ✓)    │
│                 포기하지 않았구나!  (과정 격려 `core.ui.reward.praise.*`, 있을 때만)                  │
│                                                                                               │
│   ┌──────────────┐   ┌──────────────┐   ┌───────────────────────────────┐                      │
│   │ 🪙 +15        │   │ ✨ XP +25     │   │ 🔓 새로 열림 · 4 바위 언덕          │  ← 카드 높이 120     │
│   │               │   │ 🌱 끈기 +5    │   │                               │  (끈기 보너스는 있을 때만)│
│   └──────────────┘   └──────────────┘   └───────────────────────────────┘                      │
│   ⬆ 레벨 3!  (level_after > level_before일 때만 배너)     🏅 첫 반복 성공! (업적 카드, 있을 때만)       │
│                                                                                               │
│           블록을 2개 줄이면 ★★★! 도전해 볼래?   (★3 미만일 때만, 22 px, `core.ui.reward.try_par`)    │
│                                                                                               │
│   [ ↺ 다시 하기 ] 240×88          [ 🏝 섬으로 ] 240×88              [ 다음으로 ▶ ] 320×88 (주 행동)     │
└───────────────────────────────────────────────────────────────────────────────────────────────┘
```

| 요소 | 자료 | 상태·규칙 |
|---|---|---|
| 별 | `StageResult.stars`(1~3), 이전 `best_stars` | 이번 별을 채움. 이번 별 < 최고 기록이면 아래에 "최고 기록 ★★★ 그대로!"(`core.ui.reward.best_kept`) — 기록은 내려가지 않는다(DATA_MODEL §7.7) |
| 기준 문장 | 별 기준(StarRater `rate`로 잼 — UI_UX_SPEC §6.12) | ko "블록 {n}개까지"·`par.commands`가 있으면 "블록 {n}개·걸음 {m}번까지"(v0.4.12 — CR-FP7: "이하" 대신 "까지", 그림의 "이하"도 같은 뜻) |
| 코인·XP | `RewardGrant.coins/xp` | 0 → 값 카운트업 600 ms. 값이 0이면 카드 숨김 |
| 새로 열림 | `RewardGrant.unlocked{stages,missions,worlds,cosmetics}` | 항목당 카드. 월드가 열리면 주 행동 = [새 섬 보러 가기 🗺] |
| 꾸미기·업적 | `RewardGrant.items`, `.achievements` | 아이콘 카드. 이 화면에서 보였으면 업적 토스트 생략 |
| 레벨 | `level_before/after` | 배너 + `core.sfx.level_up` |
| 버튼 | — | 주 행동 = 「다음으로」(v0.4.12 — Queen D-088 Q-FP1: ko 버튼 ≤ 6자, "단계"는 Step 말). 미션 마지막 스테이지면 「다음으로」 대신 「🏝 섬으로」가 주 행동 |
| 🎬 다시 보여 주기(Could) | — | 몸통 맨 아래 왼쪽 200×72 보조 단추(주 행동 밖). 아래 퍼즐 화면에 다시 보여 주기 진입점이 있을 때만 보임. 차례(v0.4.18 — Queen D-115 Q-CS-2, P6-CS N-CS-07): 모달이 열린 채 다시 보여 주기를 먼저 부탁 → 받아들이면 모달 닫기 + `dismiss_result`(「다시 하기」와 같은 흐름 길) / 거절이면 모달 그대로 + 단추 흐림. 다시 보여 주기 = 처음 자리에서 평가·보상·통계 없이 재생(ExecutionController `replay` — U-UX-16 해소), 끝 = "해냈어!" 배너만 · 꽃가루 없음(Q-ED-1) |
| 레벨 칭호 | `level_after` + GAME_DESIGN §7.3 칭호 | 레벨 업 배너에 칭호(예: "꼬마 탐험가") |
| 월드 완료(v0.4.13 — P5) | `RewardGrant.world_completed` + 그 월드 `completion.cutscene`·`completion.finale`(DATA_MODEL §8.2·§11.1) | 처음 완료한 결과이고 둘 중 하나라도 있으면: 기준 문장 아래 한 줄 "🎬 섬에 이야기가 기다려!"(`core.ui.banner.reward_world_story` — 제안 키). 단추 셋·주 행동 규칙은 그대로(미션 마지막이면 「섬으로」가 주 행동) |

출력: 「다음으로」 → `GameManager.enter_stage(next)` · 「섬으로」 → `route_requested(HUB)` · 「다시 하기」(`core.ui.reward.retry`) → 모달 닫고 `ExecutionController.reset()`(프로그램은 그대로, 실행하지 않음 — 재시작 Restart "다시 실행"과 다른 동작, UI_UX_SPEC §6.1·§9.4). **월드 완료(v0.4.13)**: 「다음으로」·「섬으로」 = 다음 스테이지를 열지 않고 **월드 완료 흐름**(그 섬 허브 → 미션 완료 대사 → 완료 컷신 → 마지막 월드면 끝 화면 `ending` → 월드맵 — UI_UX_SPEC §2.4, GameManager 규칙 GM-8), 「다시 하기」 = 흐름을 미룬다(같은 세션에서 다음에 퍼즐을 떠날 때 이어짐).

입력: 연출 중 클릭 = 남은 연출 즉시 완료(0.5 s 뒤부터 — v0.4.12 N-FP03: 카드 밖 바탕을 눌러도). Enter = 주 행동 — **v0.4.11(Queen D-086 RB-10)**: Enter·Space도 마우스와 같은 0.5 s 지킴이(화면이 뜬 직후 실행 단추의 Enter가 그대로 「다음 단계」가 되지 않게), 연출 중 첫 Enter·Space = 연출 끝내기(구현 P4-FP). 키 이름(v0.4.11 — CR-R1): 이 그림의 `core.ui.reward.star1/2/3`·`stats`·`praise.*`·`try_par`·`best_kept` = UI_UX_SPEC §6.12의 `core.ui.banner.reward_*` 이름. 움직임 줄이기 = 카운트업·튀어 오름 없이 값 바로 표시.

**어린이 관점**: 별이 왜 2개인지 그림 아래 한 줄로 알고, "더 줄이면 3개"가 꾸중이 아니라 도전 제안으로 들린다.

## 변경 이력

| 날짜 | 내용 |
|---|---|
| 2026-11-28 | 최초 작성(B4) |
| 2026-11-28 | 수정 라운드 1(QD-8): 「다시 하기」 키와 Restart("다시 실행")와의 구분을 적음 |
| 2026-12-09 | UI_UX_SPEC v0.4.11(P4-FD — 단계 6 정본 동기화): Enter·Space 0.5 s 지킴이(RB-10) · 문장 키 = `core.ui.banner.reward_*`(CR-R1 — 버튼·제목은 `core.ui.reward.*` 그대로) |
| 2026-12-09 | UI_UX_SPEC v0.4.12(P4-FD — 마지막 정본 문구): 주 행동 「다음으로」(Q-FP1) · 기준 "n개까지"(CR-FP7) · 바탕 누름도 연출 끝내기(CR-FP5 · N-FP03) |
| 2026-12-11 | UI_UX_SPEC v0.4.13(P5-S — Phase 5 착수 계약, Queen D-095 Q-P5-3 · OD-26): 월드 완료 결과의 한 줄 · 「다음으로」·「섬으로」 = 월드 완료 흐름 · 「다시 하기」 = 흐름 미룸 |
| 2026-12-13 | UI_UX_SPEC v0.4.18(P6-ID — Phase 6 단계 1.5 정본 동기화, Queen D-114·D-115): 🎬 다시 보여 주기 차례 = 먼저 부탁 → 받으면 닫기·거절이면 흐림(Q-CS-2 · N-CS-07) · `replay` 메서드·꽃가루 없음(CR-ED-5 · Q-ED-1) |
