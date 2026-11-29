extends Node
var vm := ProgramInterpreter.new()
var sim: BoardSimulation
var d = CommandDispatcher
const W := preload("res://core/domain/coding/ports/program_world_port.gd")
