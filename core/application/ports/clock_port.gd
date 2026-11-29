@abstract
class_name ClockPort
extends RefCounted
## 시계·시간 (ARCHITECTURE §5.6). domain은 시계를 쓰지 않는다 — 시간이 필요한 domain 함수는 인수로 받는다.
## 실행 시간 한도·디바운스용 단조 증가 밀리초 (Time.get_ticks_msec 기반)
@abstract func now_msec() -> int
## 저장 시각 기록용 벽시계 초 (Time.get_unix_time_from_system 기반)
@abstract func unix_now() -> int
