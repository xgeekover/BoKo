class_name HeadlessRunner
extends RefCounted
## [P3 단계 0 스텁 — 구현 P3-E] 화면 없이 끝까지 실행(ARCHITECTURE §3.2·v0.9.5 §5.11, CODING_ENGINE §6.12). **제품 코드**.
## 실제 화면과 같은 ExecutionController·VM·CommandDispatcher·BoardSimulation 경로를 InstantPresenter + VirtualClock으로 돌린다.
## 생성자 = Queen D-056 C-7. 상속할 수 있다(테스트 대역은 상속 — MODULE_SYSTEM MT-119).

var _blocks: BlockRegistry
var _mechanics: MechanicRegistry


func _init(blocks: BlockRegistry, mechanics: MechanicRegistry) -> void:
	_blocks = blocks
	_mechanics = mechanics


func run(_stage: StageDefinition, _program: ProgramModel, _limits: ExecutionLimits) -> RunReport:
	return null
