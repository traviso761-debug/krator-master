extends Logger
## What the arena's own scripts did wrong while a test ran. A script error stops only the function it is in: the show goes on without it,
## and every check may pass all the same. A test adds one of these at its start (OS.add_logger) and asks for `seen` at its end. Those of
## other scripts are not counted: a checkout without all the character pieces makes some in kchar_figure.gd
var seen := {}                    # "file:line what" -> true
var _mx := Mutex.new()


func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
	if type != ERROR_TYPE_SCRIPT or not file.contains("arena"):
		return
	_mx.lock()
	seen["%s:%d %s" % [file.get_file(), line, code if rationale.is_empty() else rationale]] = true
	_mx.unlock()
