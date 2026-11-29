extends SceneTree
func _init() -> void:
	var cases := {
		"err_on_line1": "{ \"a\" 1 }",
		"err_on_line2": "{\n\"a\" 1\n}",
		"err_on_line4": "{\n\"a\": 1,\n\"b\": 2,\n\"c\": [1 2]\n}",
		"trailing_comma_line3": "{\n\"a\": 1,\n}",
		"dup_key": "{\"a\": 1, \"a\": 2}",
		"int_value": "{\"n\": 3}",
	}
	for k: String in cases:
		var j := JSON.new()
		var err := j.parse(cases[k])
		print(k, " -> err=", error_string(err), " line=", j.get_error_line(), " msg=", j.get_error_message(), " data=", j.data, " type_of_n=", typeof(j.data.get("n")) if err == OK and j.data is Dictionary else -1)
	quit(0)
