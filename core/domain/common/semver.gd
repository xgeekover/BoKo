class_name SemVer
extends RefCounted
## semver `MAJOR.MINOR.PATCH` (DATA_MODEL §1.3 정규식, §9.3 호환성 판정 — 시그니처 정본 MODULE_SYSTEM §5.4).
## v1은 pre-release·build 표기를 받지 않는다. 숫자 비교는 major → minor → patch.

const _MAX_PART_DIGITS: int = 18   # int64 안전 범위(9.2e18). 더 긴 숫자는 형식 오류로 본다(PHASE1_NOTES N-04)

var major: int = 0
var minor: int = 0
var patch: int = 0


static func make(p_major: int, p_minor: int, p_patch: int) -> SemVer:
	var v := SemVer.new()
	v.major = p_major
	v.minor = p_minor
	v.patch = p_patch
	return v


## DATA_MODEL §1.3: ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ — 아니면 null.
static func parse(text: String) -> SemVer:
	var parts: PackedStringArray = text.split(".", true)
	if parts.size() != 3:
		return null
	var nums: Array[int] = []
	for part: String in parts:
		if not _is_numeric_part(part):
			return null
		nums.append(part.to_int())
	return make(nums[0], nums[1], nums[2])


static func _is_numeric_part(part: String) -> bool:
	var n: int = part.length()
	if n == 0 or n > _MAX_PART_DIGITS:
		return false
	for i: int in range(n):
		var c: int = part.unicode_at(i)
		if c < 48 or c > 57:
			return false
	# 선행 0 금지("0" 하나만 허용)
	if n > 1 and part.unicode_at(0) == 48:
		return false
	return true


## -1 | 0 | 1 (self 가 작으면 -1). other == null 이면 1(어떤 버전도 "없음"보다 크다).
func compare(other: SemVer) -> int:
	if other == null:
		return 1
	if major != other.major:
		return -1 if major < other.major else 1
	if minor != other.minor:
		return -1 if minor < other.minor else 1
	if patch != other.patch:
		return -1 if patch < other.patch else 1
	return 0


## [min_inclusive, max_exclusive). max_exclusive == null → 상한 없음. min_inclusive == null → 하한 없음.
func in_range(min_inclusive: SemVer, max_exclusive: SemVer) -> bool:
	if min_inclusive != null and compare(min_inclusive) < 0:
		return false
	if max_exclusive != null and compare(max_exclusive) >= 0:
		return false
	return true


## DATA_MODEL §9.3: 0.x 동안 core ≥ minimum, 1.0.0부터 major 일치 추가.
## &"ok" | &"too_old" | &"major_mismatch"
static func core_compatibility(core: SemVer, minimum: SemVer) -> StringName:
	if core == null or minimum == null:
		return &"too_old"
	if core.compare(minimum) < 0:
		return &"too_old"
	if core.major >= 1 and core.major != minimum.major:
		return &"major_mismatch"
	return &"ok"


func equals(other: SemVer) -> bool:
	return other != null and compare(other) == 0


func _to_string() -> String:
	return "%d.%d.%d" % [major, minor, patch]
