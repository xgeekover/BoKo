extends Node
func f() -> void:
	var h := HTTPRequest.new()
	OS.shell_open("x")
	OS.execute("ls", [])
