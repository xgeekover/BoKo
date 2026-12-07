class_name VmFrame
extends RefCounted
## VM 프레임(작업) 하나 — "앞으로 할 일 하나"(CODING_ENGINE §5.3). ProgramInterpreter만 만든다(P3-E).
## 명령 포인터 = 스택 맨 위 LIST 프레임의 (nodes, index), 그 아래 프레임들이 "돌아갈 곳"(반복 머리·호출 표식).
##
## **열쇠 분류(VM-E2c)**: 이 스크립트의 변수는 모두 KEY_FIELDS(무한 반복 열쇠에 넣음 — 넣는 방법) 또는 KEY_EXCLUDED(뺌 — 사유)
## 둘 중 한 곳에 이름이 있어야 한다. 변수를 더하면 여기 분류도 더한다 — 빠뜨리면 VM-T45가 실패한다(거짓 양성 방지, AR3-020).
## 열쇠 문자열 = signature()(프레임마다) — ProgramInterpreter가 스택 순서대로 잇는다.

enum Kind { LIST, STMT, EXPR, LOOP, CALL, UNITS }
enum LoopKind { TIMES, UNTIL, FOREVER }

## 열쇠에 넣는 변수 → 넣는 방법
const KEY_FIELDS: Dictionary = {
	"kind": "프레임 종류",
	"node": "node_id(STMT·EXPR·LOOP·UNITS)",
	"nodes": "LIST — 목록의 첫 node_id + 길이(어느 목록인가)",
	"index": "LIST — 다음 문장 위치",
	"phase": "STMT·EXPR·LOOP — 자식 식을 쌓았나",
	"loop_kind": "LOOP 종류",
	"total": "LOOP TIMES — 남은 횟수(total − iteration)로",
	"iteration": "LOOP TIMES만 — 남은 횟수(total − iteration)로. UNTIL·FOREVER의 iteration은 표시용이라 넣지 않는다(§5.9 표)",
	"unit_index": "UNITS — 이미 낸 단위 수",
	"unit_count": "UNITS — 전체 단위 수(진입 때 1번 계산)",
	"function_id": "CALL — 돌아갈 함수 표식",
}
## 열쇠에서 빼는 변수 → 사유
const KEY_EXCLUDED: Dictionary = {
	"command": "UNITS — node의 블록 정의(execution.command)에서 다시 계산되는 파생 값",
	"args": "UNITS — node의 블록 정의(execution.args)에서 다시 계산되는 파생 값",
}

var kind: Kind = Kind.LIST
var node: ProgramNode = null             # STMT·EXPR·LOOP·UNITS의 대상 노드
var nodes: Array[ProgramNode] = []       # LIST: 문장 목록
var index: int = 0                       # LIST: 다음 문장 위치
var phase: int = 0                       # STMT·EXPR·LOOP: 0 = 자식 식을 아직 안 쌓음, 1 = 값 준비됨
var loop_kind: LoopKind = LoopKind.TIMES # LOOP
var iteration: int = 0                   # LOOP: 지금까지 방문한 머리 수(1부터 = 몇 번째)
var total: int = -1                      # LOOP TIMES: 횟수(진입 때 1번 계산). 그 밖 -1
var command: StringName = &""            # UNITS: &"move" …
var args: Dictionary = {}                # UNITS: {"direction": "forward"} …
var unit_index: int = 0                  # UNITS: 이미 낸 단위 수
var unit_count: int = 1                  # UNITS: 전체 단위 수(steps)
var function_id: String = ""             # CALL: 돌아갈 때 깊이를 줄일 표식


static func list(p_nodes: Array[ProgramNode]) -> VmFrame:
	var f := VmFrame.new()
	f.kind = Kind.LIST
	f.nodes = p_nodes
	return f


static func of(p_kind: Kind, p_node: ProgramNode) -> VmFrame:
	var f := VmFrame.new()
	f.kind = p_kind
	f.node = p_node
	return f


## 무한 반복 열쇠의 이 프레임 몫(KEY_FIELDS만 — 같은 동작 ⇔ 같은 문자열)
func signature() -> String:
	var nid: String = node.node_id if node != null else ""
	match kind:
		Kind.LIST:
			var first: String = nodes[0].node_id if not nodes.is_empty() else ""
			return "L%s/%d@%d" % [first, nodes.size(), index]
		Kind.STMT:
			return "S%s:%d" % [nid, phase]
		Kind.EXPR:
			return "E%s:%d" % [nid, phase]
		Kind.LOOP:
			var remaining: String = str(total - iteration) if loop_kind == LoopKind.TIMES else ""
			return "P%s:%d:%d:%s" % [nid, loop_kind, phase, remaining]
		Kind.CALL:
			return "C" + function_id
		Kind.UNITS:
			return "U%s:%d/%d" % [nid, unit_index, unit_count]
	return "?"
