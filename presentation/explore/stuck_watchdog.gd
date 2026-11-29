class_name StuckWatchdog
extends RefCounted
## 끼임 감시(순수 판정 — 단위 테스트 대상). PlayerController가 매 물리 프레임 update()를 부르고, true가 나오면 빠져나오기를 한다.
## "끼임" = 움직이려고 하는데(이동 입력이 있음) STUCK_SEC 동안 STUCK_EPS 넘게 움직이지 못했고, **벽에 막힌 것이 아닌** 상태.
## 벽을 미는 것(입력 반대쪽 면에 닿아 있음 — 정상, SCN-02 "벽 5 s 밀기")은 끼임이 아니다. 공중에 걸려 떨어지지도 않는 것은 막힘과 무관하게 끼임.

var _elapsed: float = 0.0
var _travel: float = 0.0
var trips: int = 0     # 끼임으로 판정한 횟수(시험·진단)


func reset() -> void:
	_elapsed = 0.0
	_travel = 0.0


## wants_move: 이동 입력이 있음 · moved: 이번 프레임 실제 이동 거리(m) · blocked_by_wall: 입력 방향을 막는 벽에 닿아 있음 ·
## on_floor: 바닥에 서 있음 · rising_or_falling: 수직으로 움직이는 중(점프·낙하 — 끼임 아님)
func update(delta: float, wants_move: bool, moved: float, blocked_by_wall: bool, on_floor: bool, rising_or_falling: bool) -> bool:
	var suspicious: bool
	if rising_or_falling:
		suspicious = false
	elif not on_floor:
		suspicious = true            # 바닥도 아닌데 떨어지지도 않음 = 모서리에 걸림(입력과 무관)
	else:
		suspicious = wants_move and not blocked_by_wall
	if not suspicious:
		reset()
		return false
	_elapsed += delta
	_travel += moved
	if _travel > PlayerTuning.STUCK_EPS:
		reset()
		return false
	if _elapsed >= PlayerTuning.STUCK_SEC:
		trips += 1
		reset()
		return true
	return false
