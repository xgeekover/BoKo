extends RefCounted
func f(a: int) -> int:
	return absi(a) + mini(a, 3) + len(str(a))
