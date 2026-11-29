class_name DependencyResolver
extends RefCounted
## 모듈 의존성 해석(MODULE_SYSTEM §5.4, ADR-0016, DATA_MODEL §9.3): 선언 검사 → 대상 찾기 → 순환(Tarjan) → 순서(Kahn,
## 동률은 module_id 사전순) → 실패 전파. O(V+E)·결정적(같은 입력 → 같은 순서·같은 문제). domain — I/O 없음.
## 문제는 SchemaIssue(json_path = manifest 안 위치) — ModuleService가 file = "manifest.json"으로 ModuleIssue에 옮긴다.

const STATUS_OK: StringName = &"ok"
const STATUS_QUARANTINED: StringName = &"quarantined"
const STATUS_DISABLED: StringName = &"disabled_dependency"


## core = 현재 Core 버전. Core 호환(VERSION_CORE_*)은 모듈 하나만 보면 되므로 ModuleValidator G3가 이미 했다 — 여기서는 쓰지 않는다.
static func resolve(candidates: Array[ModuleCandidate], _core: SemVer) -> ResolutionPlan:
	var plan := ResolutionPlan.new()
	# 같은 module_id 후보가 여럿이면(ID_DUPLICATE_MODULE 경우) 자기 오류 없는 쪽을 대표로 쓴다
	var by_id: Dictionary = {}
	for c: ModuleCandidate in candidates:
		if c == null or c.module_id == &"":
			continue
		if not by_id.has(c.module_id):
			by_id[c.module_id] = c
		else:
			var prev: ModuleCandidate = by_id[c.module_id]
			if prev.has_own_errors and not c.has_own_errors:
				by_id[c.module_id] = c
	var ids: Array[StringName] = []
	for k: StringName in by_id.keys():
		ids.append(k)
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))

	var own_error: Dictionary = {}       # id → bool
	var issues: Dictionary = {}          # id → Array[SchemaIssue]
	var req_deps: Dictionary = {}        # id → Array[StringName] (해석된 필수 의존 대상, 선언 순서)
	var req_index: Dictionary = {}       # id → {target: dependencies 안 index}
	for id: StringName in ids:
		issues[id] = []
		req_deps[id] = []
		req_index[id] = {}
		var c: ModuleCandidate = by_id[id]
		var own: bool = c.has_own_errors
		var seen: Dictionary = {}
		for i: int in range(c.dependencies.size()):
			var dep: ModuleDependency = c.dependencies[i]
			var at: String = "$.dependencies[%d]" % i
			var dep_id: StringName = dep.module_id
			# 1. 선언 검사
			if dep_id == id:
				_add(issues, id, SchemaIssue.error(&"DEP_SELF", at, "module depends on itself", {"module_id": String(id)}))
				own = true
				continue
			if seen.has(dep_id):
				_add(issues, id, SchemaIssue.error(&"DEP_DUPLICATE", at, "dependency \"%s\" listed twice" % dep_id,
						{"module_id": String(dep_id)}))
				own = true
				continue
			seen[dep_id] = true
			if dep.min_version != null and dep.max_version_exclusive != null \
					and dep.min_version.compare(dep.max_version_exclusive) >= 0:
				_add(issues, id, SchemaIssue.error(&"DEP_BAD_RANGE", at,
						"empty version range [%s, %s)" % [dep.min_version, dep.max_version_exclusive],
						{"min": str(dep.min_version), "max": str(dep.max_version_exclusive)}))
				own = true
				continue
			# 2. 대상 찾기
			if not by_id.has(dep_id):
				if dep.optional:
					_add(issues, id, SchemaIssue.warning(&"DEP_OPTIONAL_MISSING", at,
							"optional dependency \"%s\" is not installed" % dep_id, {"module_id": String(dep_id)}))
				else:
					_add(issues, id, SchemaIssue.error(&"DEP_MISSING", at,
							"required dependency \"%s\" is not installed" % dep_id, {"module_id": String(dep_id)}))
					own = true
				continue
			var target: ModuleCandidate = by_id[dep_id]
			if target.version != null and not target.version.in_range(dep.min_version, dep.max_version_exclusive):
				var range_txt: String = "[%s, %s)" % [_ver(dep.min_version), _ver(dep.max_version_exclusive)]
				var details: Dictionary = {"module_id": String(dep_id), "found": str(target.version),
						"min": _ver(dep.min_version), "max": _ver(dep.max_version_exclusive)}
				if dep.optional:
					_add(issues, id, SchemaIssue.warning(&"DEP_OPTIONAL_MISMATCH", at,
							"optional \"%s\" %s is outside %s; ignored" % [dep_id, target.version, range_txt], details))
				else:
					_add(issues, id, SchemaIssue.error(&"DEP_VERSION_MISMATCH", at,
							"\"%s\" %s is outside %s" % [dep_id, target.version, range_txt], details))
					own = true
				continue
			if c.trust_level == &"builtin" and target.trust_level == &"external":
				_add(issues, id, SchemaIssue.error(&"DEP_TRUST_MISMATCH", at,
						"builtin module cannot depend on external \"%s\"" % dep_id, {"module_id": String(dep_id)}))
				own = true
				continue
			if not dep.optional:   # 선택 의존은 순환 판정·순서·전파에 쓰지 않는다
				(req_deps[id] as Array).append(dep_id)
				(req_index[id] as Dictionary)[dep_id] = i
		own_error[id] = own

	# 3. 순환 — 필수 의존 간선의 강한 연결 요소(크기 ≥ 2)
	var scc_of: Dictionary = _tarjan(ids, req_deps)
	var scc_members: Dictionary = {}     # scc 번호 → Array[StringName]
	for id: StringName in ids:
		var s: int = scc_of[id]
		if not scc_members.has(s):
			scc_members[s] = []
		(scc_members[s] as Array).append(id)
	for id: StringName in ids:
		var members: Array = scc_members[scc_of[id]]
		if members.size() < 2:
			continue
		var cycle: Array[StringName] = _cycle_path(id, req_deps, scc_of)
		var names: PackedStringArray = PackedStringArray()
		for n: StringName in cycle:
			names.append(String(n))
		var first_target: StringName = cycle[1] if cycle.size() > 1 else id
		var at_c: String = "$.dependencies[%d]" % int((req_index[id] as Dictionary).get(first_target, 0))
		_add(issues, id, SchemaIssue.error(&"DEP_CYCLE", at_c, "dependency cycle: " + " -> ".join(names),
				{"cycle": names}))
		own_error[id] = true

	# 4. 순서 — Kahn(의존 대상 먼저). 같은 고리 안 간선은 빼고(고리 = 응축 정점), 동률은 module_id 사전순
	var dependents: Dictionary = {}      # target → Array[StringName]
	var in_deg: Dictionary = {}
	for id: StringName in ids:
		in_deg[id] = 0
		dependents[id] = []
	for id: StringName in ids:
		for t: StringName in req_deps[id]:
			if scc_of[t] == scc_of[id]:
				continue
			in_deg[id] = int(in_deg[id]) + 1
			(dependents[t] as Array).append(id)
	var ready: Array[StringName] = []
	for id: StringName in ids:
		if int(in_deg[id]) == 0:
			ready.append(id)
	var topo: Array[StringName] = []
	while not ready.is_empty():
		ready.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
		var cur: StringName = ready.pop_front()
		topo.append(cur)
		for d: StringName in dependents[cur]:
			in_deg[d] = int(in_deg[d]) - 1
			if int(in_deg[d]) == 0:
				ready.append(d)

	# 5. 전파 — 자기 오류 → quarantined / 필수 의존 하나라도 ok 아님 → DEP_FAILED · disabled_dependency / 그 밖 ok
	for id: StringName in topo:
		if own_error[id]:
			plan.status[id] = STATUS_QUARANTINED
			continue
		var failed: StringName = &""
		for t: StringName in req_deps[id]:
			if plan.status.get(t, STATUS_QUARANTINED) != STATUS_OK:
				failed = t
				break
		if failed != &"":
			var st: StringName = plan.status.get(failed, STATUS_QUARANTINED)
			var at_f: String = "$.dependencies[%d]" % int((req_index[id] as Dictionary).get(failed, 0))
			_add(issues, id, SchemaIssue.error(&"DEP_FAILED", at_f,
					"required dependency \"%s\" is not available (%s)" % [failed, st],
					{"module_id": String(failed), "status": String(st)}))
			plan.status[id] = STATUS_DISABLED
			continue
		plan.status[id] = STATUS_OK
		plan.order.append(id)
	for id: StringName in ids:
		if not plan.status.has(id):   # 위상 순서에 못 들어온 정점(방어 — 응축 그래프는 언제나 DAG)
			plan.status[id] = STATUS_QUARANTINED
		var arr: Array = issues[id]
		if not arr.is_empty():
			plan.issues[id] = arr
	return plan


static func _add(issues: Dictionary, id: StringName, issue: SchemaIssue) -> void:
	(issues[id] as Array).append(issue)


static func _ver(v: SemVer) -> String:
	return "" if v == null else str(v)


## Tarjan 강한 연결 요소 — id → 요소 번호. 방문 순서는 ids(사전순)·간선 선언 순서 → 결정적.
static func _tarjan(ids: Array[StringName], edges: Dictionary) -> Dictionary:
	var state: Dictionary = {"index": 0, "comp": 0, "stack": [], "on": {}, "idx": {}, "low": {}, "out": {}}
	for v: StringName in ids:
		if not (state["idx"] as Dictionary).has(v):
			_strong(v, edges, state)
	return state["out"]


static func _strong(v: StringName, edges: Dictionary, state: Dictionary) -> void:
	var idx: Dictionary = state["idx"]
	var low: Dictionary = state["low"]
	var on: Dictionary = state["on"]
	var stack: Array = state["stack"]
	idx[v] = state["index"]
	low[v] = state["index"]
	state["index"] = int(state["index"]) + 1
	stack.append(v)
	on[v] = true
	for w: StringName in edges.get(v, []):
		if not idx.has(w):
			_strong(w, edges, state)
			low[v] = mini(int(low[v]), int(low[w]))
		elif on.get(w, false):
			low[v] = mini(int(low[v]), int(idx[w]))
	if int(low[v]) == int(idx[v]):
		var comp: int = state["comp"]
		state["comp"] = comp + 1
		var out: Dictionary = state["out"]
		while true:
			var w2: StringName = stack.pop_back()
			on[w2] = false
			out[w2] = comp
			if w2 == v:
				break


## start에서 같은 요소 안 간선만 따라 start로 돌아오는 가장 짧은 길(BFS, 간선 선언 순서) — [start, …, start]
static func _cycle_path(start: StringName, edges: Dictionary, scc_of: Dictionary) -> Array[StringName]:
	var comp: int = scc_of[start]
	var prev: Dictionary = {}
	var queue: Array[StringName] = []
	for w: StringName in edges.get(start, []):
		if scc_of[w] == comp and not prev.has(w):
			prev[w] = start
			queue.append(w)
	var found: bool = false
	while not queue.is_empty() and not found:
		var cur: StringName = queue.pop_front()
		for w2: StringName in edges.get(cur, []):
			if scc_of[w2] != comp:
				continue
			if w2 == start:
				prev[start] = cur
				found = true
				break
			if not prev.has(w2):
				prev[w2] = cur
				queue.append(w2)
	var path: Array[StringName] = [start]
	if not found and not prev.has(start):
		return path
	# start ← … ← start 를 거꾸로 따라간다
	var rev: Array[StringName] = []
	var node: StringName = prev[start]
	var guard: int = 0
	while node != start and guard < scc_of.size() + 1:
		rev.append(node)
		node = prev[node]
		guard += 1
	rev.reverse()
	path.append_array(rev)
	path.append(start)
	return path
