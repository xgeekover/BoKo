class_name RewardGrant
extends RefCounted
## [P1 스텁 → P4 단계 0 필드 전부 — 계산 = RewardCalculator(P4-A)] 보상 지급 결과(DATA_MODEL §11.1 RewardGrant 표).
## 모든 수치는 0 이상(음수 필드 없음 — 규칙 1). 보상 화면(UI_UX_SPEC §6.12)은 이 값을 그대로 보여 준다(다시 계산하지 않는다).
## 메모리 값 객체 — 저장 형식이 아니다(진행 반영은 ProgressionService.apply_success).

## coins_breakdown·xp_breakdown 키(DATA_MODEL §11.1 — 보상 화면이 줄마다 보여 준다. "🌱 끈기 +5" = xp_breakdown.persistence)
const COIN_PARTS: Array[StringName] = [&"stage", &"stage_coins", &"mission", &"world", &"achievement", &"level_up"]
const XP_PARTS: Array[StringName] = [&"stage", &"persistence", &"mission", &"world", &"achievement"]
const UNLOCK_KINDS: Array[StringName] = [&"stages", &"missions", &"worlds", &"cosmetics"]

var coins: int = 0                                  # 이번에 얻은 양(coins_breakdown 합)
var xp: int = 0                                     # 이번에 얻은 양(xp_breakdown 합)
var coins_breakdown: Dictionary = {}                # COIN_PARTS → int ≥ 0
var xp_breakdown: Dictionary = {}                   # XP_PARTS → int ≥ 0
var items: PackedStringArray = PackedStringArray()  # 새로 얻은 꾸미기 NsId(규칙 7 — 이미 가진 것은 없음)
var achievements: PackedStringArray = PackedStringArray()   # 새로 달성한 업적 NsId(규칙 6)
var first_clear: bool = false
var new_stars: int = 0                              # 새로 얻은 별 수
var new_coin_entities: PackedStringArray = PackedStringArray()   # 규칙 8로 이번에 처음 적립한 스테이지 coin 엔티티 id(저장 갱신용)
var unlocked: Dictionary = {}                       # UNLOCK_KINDS → Array — 이번 결과로 새로 열린 것(보상 화면 🔓)
var level_before: int = 0
var level_after: int = 0
var new_title_key: String = ""                      # 새로 얻은 칭호(XpTable 레벨 title_key) — 없으면 ""(DATA_MODEL null)
## (P5 단계 0 — DATA_MODEL §11.1 v0.7.11) 이번 결과로 처음 완료한 월드(규칙 5 world_complete 지급과 같은 조건 — 보상이 0이어도).
## 없으면 &""(DATA_MODEL null). 월드 완료 흐름(GameManager GM-8)이 읽는다. 채우기 = RewardCalculator(P5-E1 — 단계 0은 늘 &"")
var world_completed: StringName = &""


## 빈 지급(모든 수치 0 · 내역 키 전부 0 · unlocked 4종 빈 목록) — RewardCalculator가 이것에서 시작한다(P4-A)
static func empty() -> RewardGrant:
	var g := RewardGrant.new()
	for k: StringName in COIN_PARTS:
		g.coins_breakdown[k] = 0
	for k2: StringName in XP_PARTS:
		g.xp_breakdown[k2] = 0
	for k3: StringName in UNLOCK_KINDS:
		g.unlocked[k3] = []
	return g


## 로그·시험 비교용(DATA_MODEL §11.1 표 꼴 — 키는 문자열, 목록은 Array). new_title_key ""는 null
func to_dict() -> Dictionary:
	var cb: Dictionary = {}
	for k: StringName in COIN_PARTS:
		cb[String(k)] = int(coins_breakdown.get(k, 0))
	var xb: Dictionary = {}
	for k2: StringName in XP_PARTS:
		xb[String(k2)] = int(xp_breakdown.get(k2, 0))
	var un: Dictionary = {}
	for k3: StringName in UNLOCK_KINDS:
		var arr: Array = []
		for id: Variant in (unlocked.get(k3, []) as Array):
			arr.append(String(id))
		un[String(k3)] = arr
	return {
		"coins": coins, "xp": xp, "coins_breakdown": cb, "xp_breakdown": xb,
		"items": Array(items), "achievements": Array(achievements), "first_clear": first_clear, "new_stars": new_stars,
		"new_coin_entities": Array(new_coin_entities), "unlocked": un, "level_before": level_before,
		"level_after": level_after, "new_title_key": null if new_title_key.is_empty() else new_title_key,
		"world_completed": null if world_completed == &"" else String(world_completed),
	}
