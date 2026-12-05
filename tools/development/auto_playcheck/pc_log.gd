extends RefCounted
## [자동 대리 점검 — class_name 없음, preload로 쓴다] 기록 파일(PHASE2_AUTO_CHECK_BRIEF §4 — 원시 결과는 `build/evidence/P2/auto/<run>/<mode>/`,
## git 무시). 폴더 = 실행 인수 `--out=<절대 폴더>`(셸 런처 run_playcheck.sh가 준다).
##   frames.jsonl — 물리 틱마다 한 줄(pc_probe.gd 관찰 + 틱 번호·구간 이름·누른 키)
##   events.jsonl — 사건(키·마우스·신호·효과음·구간 시작/끝·판정 check·스크린샷·고장 시험 구간)
##   meta.json    — 실행 조건(창·물리 틱·버스 음량·고장 시험 목록 등)
##   shots/NNNN_<이름>.jpg — 1280×720 스크린샷(창이 더 크면 줄인다)
## 기록 본문에는 절대 경로를 쓰지 않는다(스크린샷 = out 기준 상대 경로 — 개인 정보).

const SHOT_W: int = 1280
const SHOT_H: int = 720
const FLUSH_EVERY: int = 300

var out_dir: String = ""
var tick: int = 0
var shot_count: int = 0
var _frames: FileAccess = null
var _events: FileAccess = null
var _since_flush: int = 0


func open(dir: String) -> bool:
	out_dir = dir
	DirAccess.make_dir_recursive_absolute(dir.path_join("shots"))
	_frames = FileAccess.open(dir.path_join("frames.jsonl"), FileAccess.WRITE)
	_events = FileAccess.open(dir.path_join("events.jsonl"), FileAccess.WRITE)
	return _frames != null and _events != null


func frame(rec: Dictionary) -> void:
	if _frames == null:
		return
	_frames.store_line(JSON.stringify(rec))
	_since_flush += 1
	if _since_flush >= FLUSH_EVERY:
		_since_flush = 0
		_frames.flush()
		if _events != null:
			_events.flush()


func event(rec: Dictionary) -> void:
	if _events == null:
		return
	rec["i"] = tick
	rec["df"] = Engine.get_frames_drawn()
	_events.store_line(JSON.stringify(clean(rec)))


## JSON에 넣을 수 없는 값(NaN·무한)을 null로 — 파이썬 json이 읽게
static func clean(v: Variant) -> Variant:
	if v is float:
		var f: float = v
		return null if is_nan(f) or is_inf(f) else f
	if v is Dictionary:
		var d: Dictionary = {}
		var src: Dictionary = v
		for k: Variant in src.keys():
			d[k] = clean(src[k])
		return d
	if v is Array:
		var out: Array = []
		for x: Variant in (v as Array):
			out.append(clean(x))
		return out
	return v


func write_json(file_name: String, data: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(out_dir.path_join(file_name), FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(clean(data), " ", false))
	f.close()


## 지금 화면(마지막으로 그린 프레임)을 JPG로. 상대 경로를 돌려준다
func shot(vp: Viewport, label: String) -> String:
	if vp == null:
		return ""
	var img: Image = vp.get_texture().get_image()
	if img == null or img.is_empty():
		return ""
	if img.get_width() != SHOT_W or img.get_height() != SHOT_H:
		img.resize(SHOT_W, SHOT_H, Image.INTERPOLATE_BILINEAR)
	var safe: String = label.to_lower()
	for ch: String in [" ", "/", ":", "(", ")", ",", "·", "→", "#", "@"]:
		safe = safe.replace(ch, "_")
	var rel: String = "shots/%04d_%s.jpg" % [shot_count, safe.left(60)]
	shot_count += 1
	if img.save_jpg(out_dir.path_join(rel), 0.85) != OK:
		return ""
	event({"type": "shot", "file": rel, "label": label})
	return rel


func close() -> void:
	if _frames != null:
		_frames.flush()
		_frames.close()
		_frames = null
	if _events != null:
		_events.flush()
		_events.close()
		_events = null


## 실수 → 기록용(소수 셋째 자리, NaN·무한은 null)
static func num(x: float, step_size: float = 0.001) -> Variant:
	if is_nan(x) or is_inf(x):
		return null
	return snappedf(x, step_size)


static func vec(v: Vector3, step_size: float = 0.001) -> Array:
	return [num(v.x, step_size), num(v.y, step_size), num(v.z, step_size)]
