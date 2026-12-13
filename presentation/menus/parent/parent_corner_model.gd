class_name ParentCornerModel
extends RefCounted
## 보호자 공간(WF-11 2절)이 보여 줄 값 — 읽기 질의만(쓰기 0). 화면과 떼어 두어 시험이 그림 없이 잰다.
## - 진행 요약: 섬(등록된 월드 중 끝낸 수 / 전체) · 스테이지(등록된 스테이지 중 끝낸 수 / 전체) · 별(ProgressionService.get_profile_summary —
##   주인 없는 기록 포함, SV-3) · 플레이 시간(`stats.play_time_sec` — P6-PR 시계가 쓴다). 숫자만, 순위·비교 없음.
## - 아이가 배운 것(REQ-PROG-022): 월드마다 학습 목표 + ProgressionService.learning_progress(목표마다 {completed, total}). ✔ = 그 목표를 가르치는
##   스테이지를 모두 끝냄(total > 0).
## - 섬 정보: ModuleLoadReport 요약(모듈 수 · loaded가 아닌 수) — 오류 코드는 보이지 않는다(UI_UX_SPEC 10.3절).
## - 저장 위치(ARCHITECTURE 11.1절 — 글로만): PlatformPort가 준 사용자 데이터 폴더를 **사용자 이름 없이** 줄여 보인다 — 홈 폴더 = `~`(macOS·Linux),
##   윈도 = `%APPDATA%`·`%USERPROFILE%`(탐색기 주소 칸에 그대로 넣을 수 있는 꼴). 저장 파일은 그 안 `saves` 폴더(SaveFileNames.SAVES_DIR).
##   홈 폴더 표지는 BokoLog.redact와 같은 모양(첫 마디 `Users`·`home` 다음 한 마디 = 사용자 이름)을 소문자로 비교한다.

## 홈 폴더 첫 마디(소문자 비교) — 그다음 마디가 사용자 이름
const HOME_ROOTS: Array[String] = ["users", "home"]
## 윈도 홈 아래 앱 데이터(소문자 비교) — `%APPDATA%`로 줄인다
const WIN_APPDATA: Array[String] = ["appdata", "roaming"]


## 진행 요약 {worlds_done, worlds_total, stages_done, stages_total, stars, play_time_sec}
static func summary(services: AppServices) -> Dictionary:
	var out: Dictionary = {"worlds_done": 0, "worlds_total": 0, "stages_done": 0, "stages_total": 0, "stars": 0, "play_time_sec": 0}
	if services == null or services.save == null:
		return out
	var view: ProgressView = services.save.get_progress_view()
	if services.worlds != null:
		for rw: RegisteredWorld in services.worlds.list_worlds():
			if rw == null or rw.world == null:
				continue
			out["worlds_total"] = int(out["worlds_total"]) + 1
			if view.is_world_completed(rw.module_id):
				out["worlds_done"] = int(out["worlds_done"]) + 1
			for st: StageDefinition in rw.stages:
				out["stages_total"] = int(out["stages_total"]) + 1
				if view.is_stage_completed(st.stage_id):
					out["stages_done"] = int(out["stages_done"]) + 1
	if services.progression != null:
		out["stars"] = int(services.progression.get_profile_summary().get("stars_total", 0))
	else:
		out["stars"] = view.total_stars()
	out["play_time_sec"] = maxi(0, view.get_stat(&"play_time_sec"))
	return out


## 플레이 시간 → {hours, minutes}(초 단위 버림)
static func play_time_parts(seconds: int) -> Dictionary:
	var s: int = maxi(0, seconds)
	@warning_ignore("integer_division")
	var hours: int = s / 3600
	@warning_ignore("integer_division")
	var minutes: int = (s % 3600) / 60
	return {"hours": hours, "minutes": minutes}


## 아이가 배운 것 — 등록 순 월드마다 {world_id, name_key, objectives: [{objective_id, title_key, completed, total, done}]}. 목표 없는 월드는 뺀다
static func learned(services: AppServices) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if services == null or services.worlds == null or services.progression == null:
		return out
	for rw: RegisteredWorld in services.worlds.list_worlds():
		if rw == null or rw.world == null:
			continue
		var objectives: Array[LearningObjective] = services.worlds.list_objectives(rw.module_id)
		if objectives.is_empty():
			continue
		var progress: Dictionary = services.progression.learning_progress(rw.module_id)
		var rows: Array[Dictionary] = []
		for o: LearningObjective in objectives:
			var p: Dictionary = progress.get(o.objective_id, {}) as Dictionary
			var completed: int = int(p.get("completed", 0))
			var total: int = int(p.get("total", 0))
			rows.append({"objective_id": o.objective_id, "title_key": o.title_key, "completed": completed, "total": total,
					"done": total > 0 and completed >= total})
		out.append({"world_id": rw.module_id, "name_key": rw.manifest.display_name if rw.manifest != null else "", "objectives": rows})
	return out


## 섬 정보 문장 {key, args}: 모듈 0 = none · 모두 loaded = all_ok{count} · 아니면 some_bad{bad, count}
static func island_info(report: ModuleLoadReport) -> Dictionary:
	if report == null or report.module_count() == 0:
		return {"key": "core.parent.islands.none", "args": {}}
	var count: int = report.module_count()
	var bad: int = count - report.count_status(&"loaded")
	if bad <= 0:
		return {"key": "core.parent.islands.all_ok", "args": {"count": count}}
	return {"key": "core.parent.islands.some_bad", "args": {"bad": bad, "count": count}}


## 저장 위치 표시 글 = 사용자 데이터 폴더(사용자 이름 없이) + 구분자 + saves. 비면 ""
static func save_dir_display(user_data_dir: String) -> String:
	var shown: String = display_path(user_data_dir)
	if shown.is_empty():
		return ""
	var sep: String = "\\" if shown.contains("\\") else "/"
	var dir: String = SaveFileNames.SAVES_DIR.trim_suffix("/")
	if shown.ends_with("/") or shown.ends_with("\\"):
		return shown + dir
	return shown + sep + dir


## OS 경로를 사용자 이름 없이: `<루트>/Users|home/<이름>/나머지` → `~/나머지` · `X:\Users\<이름>\AppData\Roaming\나머지` → `%APPDATA%\나머지` ·
## `X:\Users\<이름>\나머지` → `%USERPROFILE%\나머지`. 그 밖(이미 `user://` 꼴 등)은 그대로
static func display_path(raw: String) -> String:
	var p: String = raw.strip_edges()
	if p.is_empty():
		return p
	if p.length() >= 3 and p.substr(1, 1) == ":" and (p.substr(2, 1) == "\\" or p.substr(2, 1) == "/"):
		var wsep: String = p.substr(2, 1)
		var wparts: PackedStringArray = p.split(wsep, false)
		if wparts.size() >= 3 and wparts[1].to_lower() == HOME_ROOTS[0]:
			var rest: PackedStringArray = wparts.slice(3)
			if rest.size() >= 2 and rest[0].to_lower() == WIN_APPDATA[0] and rest[1].to_lower() == WIN_APPDATA[1]:
				return "%" + "APPDATA" + "%" + _joined(wsep, rest.slice(2))
			return "%" + "USERPROFILE" + "%" + _joined(wsep, rest)
		return p
	if p.begins_with("/"):
		var parts: PackedStringArray = p.split("/", false)
		if parts.size() >= 2 and HOME_ROOTS.has(parts[0].to_lower()):
			return "~" + _joined("/", parts.slice(2))
	return p


static func _joined(sep: String, parts: PackedStringArray) -> String:
	if parts.is_empty():
		return ""
	return sep + sep.join(parts)
