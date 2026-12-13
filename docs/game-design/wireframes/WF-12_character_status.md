# WF-12 보코 상태 (`character_status`, 원문 Character Status) — 나의 기록 · 꾸미기(옷장·상점) · 업적 · 모음

| 항목 | 내용 |
|---|---|
| 씬 | `presentation/menus/character_status/character_status_screen.tscn` + 탭 `tabs/{record,wardrobe,achievements,collection}.tscn`(제안) |
| REQ | REQ-UI-006, REQ-PROG-006~010, REQ-SAVE-005·007, REQ-CHAR-010, REQ-SAFE-904 |
| 데이터 | `ProgressionService.get_profile_summary()`(XP·레벨·코인·별), CosmeticDefinition(§11.2: slot·price_coins·unlock·source), AchievementDefinition(§11.3: hidden), `character.equipped`, `inventory.cosmetics_owned`, 수집(`progress.stages[].gems_collected`) — **가격·목록은 GAME_DESIGN** |
| Phase | P6 |

```text
┌────────────────────────────────────────────────────────────────────────────────────────┐
│ ←  👕 보코                                                         🪙 120   Lv 3 ▓▓▓░░ │
├──────────────────────────────┬─────────────────────────────────────────────────────────┤
│ ╭ 보코 미리보기 (560×800) ────╮ │ [⭐ 나의 기록] [👕 꾸미기 ◀] [🏅 업적] [💎 모음]   ← 탭 높이 72   │
│ │                            │ ├─────────────────────────────────────────────────────────┤
│ │      🤖 (3D 보코, 천천히 돎)   │ │ [🎩 모자] [👕 옷] [🎨 몸 색] [🎀 장식]  ← 칸(slot) 고르기 64     │
│ │   드래그하면 돌려 볼 수 있음     │ │ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐                      │
│ │                            │ │ │ 🍃   │ │ 🎩   │ │ 👑   │ │ 🔒   │  ← 아이템 타일 160×176  │
│ │                            │ │ │나뭇잎  │ │신사모 │ │왕관   │ │???   │                      │
│ │                            │ │ │✓ 쓰는 중│ │가짐   │ │🪙 50  │ │섬 2 완료│                      │
│ ╰────────────────────────────╯ │ └──────┘ └──────┘ └──────┘ └──────┘                      │
└──────────────────────────────┴─────────────────────────────────────────────────────────┘
```

| 탭 | 내용 | 상호작용 |
|---|---|---|
| ⭐ 나의 기록 | 별명(있으면) · 레벨 배지 + **칭호**(GAME_DESIGN §7.3, 예 "꼬마 탐험가") + XP 막대(다음 레벨까지) · 🪙 코인 · ⭐ 별 합 · 끝낸 스테이지 수 · 💎 모은 보석 · 🔔 바람방울 | 보기만 |
| 👕 꾸미기 | 칸(slot) 4개(`hat`·`outfit`·`body_color`·`accessory`) × 아이템 타일. 상태: **쓰는 중 ✓ / 가짐 / 🪙 가격(살 수 있음) / 🪙 가격(코인 부족 — 흐림 + "🪙 30개 더 모으면 돼") / 🔒 조건(UnlockSpec 문장) / 보상 전용(`source=reward/achievement` — "섬 2를 끝내면 받아")** | 가진 것 클릭 = 바로 입기(미리보기 즉시 반영, 저장). 살 수 있는 것 클릭 = **화면 안 확인 상자**(v0.4.18 — Queen D-115 Q-CS-1, P6-CS N-CS-01: 공용 `confirm` 모달 아님 — 꾸미기 아이콘·코인 줄을 그리고 산 뒤 연출이 같은 화면에서 이어진다. 꼴 = WF-14 확인 상자와 같음: 어둡게 + 패널, 「그만두기」 = 주 단추·첫 포커스, 「사기」 = 보조 단추. 상자 동안 아래 화면은 포커스 없음. Esc = 상자만 닫음 · **Backspace = 아무 일 없음**(UI_UX_SPEC §2.3 모달 규칙 — Q-CS-3)) "코인 50개로 살까?" [사기] [그만두기] → 코인 숫자 감소 연출 + 바로 입기. 칸마다 "벗기" 타일 |
| 🏅 업적 | 배지 타일 160×200: 얻음(색·날짜) / 아직(회색 + 조건 한 줄) / 숨김(`hidden` — "???" + "어떤 업적일까?") | 클릭 = 설명 말풍선 |
| 💎 모음 | 월드별 보석 칸(스테이지 번호 × 보석 아이콘 채움) + 🔔 바람방울(월드당 8, GAME_DESIGN §7.9) | 보석 칸 클릭 = 그 스테이지로 가기(스테이지 선택 경유) |

- 미리보기 3D: 퍼즐과 같은 방식(작은 SubViewport `own_world_3d`, ADR-0020)으로 CharacterRig를 그린다 — 리그가 바뀌어도 화면 코드는 같다(REQ-CHAR-010).
- **결제 장치 없음**(REQ-SAFE-904): 코인은 플레이로만 얻는다. "코인 사기", 시간 제한 할인, "지금만!" 같은 문구·타이머 금지. 코인이 모자라도 상점으로 유도하는 팝업을 띄우지 않는다.
- 키(v0.4.18 — P6-CS N-CS-03 · CR-CS-7, 코드 이름. 옛 제안 `core.ui.shop.buy_confirm`·`need_more`는 버튼 범주 길이에 걸려 쓰지 않음): `core.ui.character.title` · `core.ui.tab.record|wardrobe|achievements|collection` · 칸·상태 `core.ui.wardrobe.*` · `core.cos.<id>.name` · 구매 물음 `core.dialog.shop_buy.body` ko "코인 {coins}개로 살까?"(자리 표시자 = `{coins}` — `{price}`는 결제 낱말 검사 UX-H10에 걸림) + 단추 `core.dialog.shop_buy.confirm` 「사기」(en "Get it") · `core.dialog.shop_buy.cancel` 「그만두기」 · 한 줄 안내 `core.ui.banner.shop_*`·`badge_*`·`character_*`·`collection_*`(예 `core.ui.banner.shop_need_more` "{n}개 더 모으면 돼") · 토스트 `core.ui.toast.achievement` "새 배지! {name}"·`core.ui.toast.cannot_save_now` · `core.ach.<id>.name|desc`. 이모지 🪙·🏅·👕는 이모지 글꼴이 없어 **아이콘 + 글**로 그린다.

**어린이 관점**: 모은 코인으로 보코를 꾸미는 재미가 "또 하고 싶다"로 이어지고, 돈 얘기는 어디에도 없다.
