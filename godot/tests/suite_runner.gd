extends SceneTree
## Single-process consolidated Godot test runner (tools/godot_suite.py).
##
## Runs a manifest of existing `extends SceneTree` test scripts sequentially inside one Godot
## process so engine startup, ResourceLoader caches, KMat decoded textures, KKit parsed GLBs,
## KCharFigure bodies/clips/gshapes, and explicit SuiteFixture scenes are shared across tests.
##
##   <godot> --headless --path godot --script res://tests/suite_runner.gd -- --manifest=<path.json> --out=<path.jsonl>
##
## Manifest JSON format:
##   {"tests": [{"key": "...", "script": "res://tests/...", "args": ["--town=kautoa"], "timeout_s": 300}]}

const SuiteFixture := preload("res://tests/suite_fixture.gd")
const SuiteTestBase := preload("res://tests/suite_test_base.gd")
const BASE_PATH := "res://tests/suite_test_base.gd"
const CACHE_ROOT := "user://_suite_cache"

var _manifest_path: String = ""
var _out_path: String = ""
var _tests: Array = []
var _idx: int = -1
var _state: String = "idle"      # idle | running | cleanup | done
var _cleanup_frames: int = 0

var _cur_entry: Dictionary = {}
var _cur_inst: Node = null
var _cur_has_proc: bool = false
var _cur_has_phys: bool = false
var _cur_start_ms: int = 0
var _cur_timeout_ms: int = 300000
var _cur_baseline_ids: Dictionary = {}

var _wrapped_cache: Dictionary = {}   # res_path -> user_cache_path
var _results: Array = []
var _overall_rc: int = 0
var _suite_start_ms: int = 0


func _initialize() -> void:
	_suite_start_ms = Time.get_ticks_msec()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--manifest="):
			_manifest_path = a.trim_prefix("--manifest=")
		elif a.begins_with("--out="):
			_out_path = a.trim_prefix("--out=")
	if _manifest_path == "":
		printerr("suite_runner: missing --manifest=<path.json>")
		quit(2)
		return
	var txt: String = FileAccess.get_file_as_string(_manifest_path)
	if txt == "":
		printerr("suite_runner: empty or unreadable manifest: " + _manifest_path)
		quit(2)
		return
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("tests"):
		printerr("suite_runner: manifest JSON must be an object with 'tests' array")
		quit(2)
		return
	_tests = (parsed as Dictionary)["tests"] as Array
	print("=== SUITE_START count=%d manifest=%s ===" % [_tests.size(), _manifest_path])
	_start_next()


func _physics_process(delta: float) -> bool:
	if _state != "running" or _cur_inst == null or not is_instance_valid(_cur_inst):
		return false
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
		return false
	_cur_inst.emit_signal("physics_frame")
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
		return false
	if _cur_has_phys:
		var ret: Variant = _cur_inst.call("_suite_physics_process", delta)
		if ret is bool and bool(ret) and not bool(_cur_inst.get("_suite_done")):
			_cur_inst.call("quit", 0)
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
	return false


func _process(delta: float) -> bool:
	if _state == "done":
		return true
	if _state == "cleanup":
		_cleanup_frames -= 1
		if _cleanup_frames <= 0:
			_start_next()
		return false
	if _state != "running":
		return false
	if _cur_inst == null or not is_instance_valid(_cur_inst):
		_finish_current("freed")
		return false
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
		return false
	var elapsed: int = Time.get_ticks_msec() - _cur_start_ms
	if elapsed > _cur_timeout_ms:
		printerr("suite_runner: TIMEOUT after %d ms in %s" % [elapsed, String(_cur_entry.get("key", ""))])
		_cur_inst.set("_suite_exit_code", 124)
		_cur_inst.set("_suite_done", true)
		_finish_current("timeout")
		return false
	_cur_inst.emit_signal("process_frame")
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
		return false
	if _cur_has_proc:
		var ret: Variant = _cur_inst.call("_suite_process", delta)
		if ret is bool and bool(ret) and not bool(_cur_inst.get("_suite_done")):
			_cur_inst.call("quit", 0)
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
	return false


func _start_next() -> void:
	_idx += 1
	if _idx >= _tests.size():
		_finish_suite()
		return
	_cur_entry = _tests[_idx] as Dictionary
	var key: String = String(_cur_entry.get("key", _cur_entry.get("script", "")))
	var script_path: String = String(_cur_entry.get("script", ""))
	var raw_args: Array = _cur_entry.get("args", []) as Array
	var uargs: PackedStringArray = PackedStringArray()
	for a in raw_args:
		uargs.append(String(a))
	_cur_timeout_ms = int(float(_cur_entry.get("timeout_s", 300.0)) * 1000.0)
	_cur_start_ms = Time.get_ticks_msec()

	print("=== SUITE_BEGIN %d/%d %s ===" % [_idx + 1, _tests.size(), key])

	# Snapshot existing root children so we only free children added by this test
	_cur_baseline_ids.clear()
	for ch in root.get_children():
		_cur_baseline_ids[ch.get_instance_id()] = true

	var wrapped_path: String = _wrap_script(script_path)
	if wrapped_path == "":
		_record_result(key, script_path, 2, 0, "wrap_error", "failed to wrap script")
		_state = "cleanup"
		_cleanup_frames = 1
		return

	var res: Resource = ResourceLoader.load(wrapped_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	if res == null or not (res is GDScript):
		_record_result(key, script_path, 2, Time.get_ticks_msec() - _cur_start_ms, "load_error", "failed to compile wrapped script: " + wrapped_path)
		_state = "cleanup"
		_cleanup_frames = 1
		return

	var gd: GDScript = res as GDScript
	if not gd.can_instantiate():
		_record_result(key, script_path, 2, Time.get_ticks_msec() - _cur_start_ms, "compile_error", "wrapped script cannot instantiate: " + wrapped_path)
		_state = "cleanup"
		_cleanup_frames = 1
		return

	# Set per-test CLI args before gd.new() so tests running in _init() see them
	SuiteTestBase._suite_active_args = uargs

	var inst: Variant = gd.new()
	if not (inst is Node):
		_record_result(key, script_path, 2, Time.get_ticks_msec() - _cur_start_ms, "type_error", "wrapped script did not produce a Node")
		_state = "cleanup"
		_cleanup_frames = 1
		return

	_cur_inst = inst as Node
	_cur_inst.name = "_SuiteTest_" + str(_idx)
	_cur_inst.set("root", root)
	_cur_inst.set("_suite_script_path", script_path)
	if bool(_cur_inst.get("_suite_done")):
		_finish_current("done")
		return
	root.add_child(_cur_inst)

	_cur_has_proc = _cur_inst.has_method("_suite_process")
	_cur_has_phys = _cur_inst.has_method("_suite_physics_process")
	_state = "running"

	if _cur_inst.has_method("_suite_initialize"):
		_cur_inst.call("_suite_initialize")
		if _cur_inst != null and is_instance_valid(_cur_inst) and bool(_cur_inst.get("_suite_done")):
			_finish_current("done")
			return
	elif not _cur_has_proc and not _cur_has_phys:
		_cur_inst.call("quit", 0)
		_finish_current("done")


func _finish_current(reason: String) -> void:
	var key: String = String(_cur_entry.get("key", _cur_entry.get("script", "")))
	var script_path: String = String(_cur_entry.get("script", ""))
	var rc: int = 0
	if _cur_inst != null and is_instance_valid(_cur_inst):
		rc = int(_cur_inst.get("_suite_exit_code"))
	var elapsed_ms: int = Time.get_ticks_msec() - _cur_start_ms
	_record_result(key, script_path, rc, elapsed_ms, reason, "")

	# Clean up test instance and any non-fixture children added to root during this test
	self.paused = false
	Engine.time_scale = 1.0
	for ch in root.get_children():
		var cid: int = ch.get_instance_id()
		if _cur_baseline_ids.has(cid):
			continue
		if SuiteFixture.is_owned(ch):
			continue
		root.remove_child(ch)
		ch.queue_free()
	if _cur_inst != null and is_instance_valid(_cur_inst):
		if _cur_inst.get_parent() != null:
			_cur_inst.get_parent().remove_child(_cur_inst)
		_cur_inst.queue_free()
	_cur_inst = null
	_cur_has_proc = false
	_cur_has_phys = false
	_state = "cleanup"
	_cleanup_frames = 2


func _record_result(key: String, script_path: String, rc: int, elapsed_ms: int, status: String, err: String) -> void:
	if rc != 0 and rc != 77:
		_overall_rc = 1
	elif rc == 77 and _overall_rc == 0:
		_overall_rc = 77
	var rec: Dictionary = {
		"key": key,
		"script": script_path,
		"rc": rc,
		"elapsed_ms": elapsed_ms,
		"status": status,
		"error": err,
	}
	_results.append(rec)
	print("=== SUITE_END %s rc=%d ms=%d status=%s ===" % [key, rc, elapsed_ms, status])
	if _out_path != "":
		var fa: FileAccess = null
		if FileAccess.file_exists(_out_path):
			fa = FileAccess.open(_out_path, FileAccess.READ_WRITE)
			if fa != null:
				fa.seek_end()
		else:
			fa = FileAccess.open(_out_path, FileAccess.WRITE)
		if fa != null:
			fa.store_line(JSON.stringify(rec))
			fa.flush()
			fa.close()


func _finish_suite() -> void:
	_state = "done"
	SuiteFixture.clear_all()
	var total_ms: int = Time.get_ticks_msec() - _suite_start_ms
	var n_pass: int = 0
	var n_fail: int = 0
	var n_couldnt: int = 0
	for r in _results:
		var rc: int = int((r as Dictionary).get("rc", 1))
		if rc == 0:
			n_pass += 1
		elif rc == 77:
			n_couldnt += 1
		else:
			n_fail += 1
	print("=== SUITE_SUMMARY total=%d pass=%d fail=%d couldnt=%d ms=%d ===" % [_results.size(), n_pass, n_fail, n_couldnt, total_ms])
	quit(_overall_rc)


func _wrap_script(res_path: String) -> String:
	if _wrapped_cache.has(res_path):
		return String(_wrapped_cache[res_path])
	var src: String = FileAccess.get_file_as_string(res_path)
	if src == "":
		printerr("suite_runner: cannot read " + res_path)
		return ""
	var base_dir: String = res_path.get_base_dir()
	var rel: String = res_path.trim_prefix("res://")
	var out_path: String = CACHE_ROOT.path_join(rel)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path.get_base_dir()))

	var lines: PackedStringArray = src.split("\n")
	var out_lines: PackedStringArray = PackedStringArray()
	var rx_ext_st := RegEx.new()
	rx_ext_st.compile("^extends\\s+SceneTree\\b(.*)$")
	var rx_ext_str := RegEx.new()
	rx_ext_str.compile("^extends\\s+\"([^\"]+)\"(.*)$")
	var rx_classname := RegEx.new()
	rx_classname.compile("^class_name\\s+[A-Za-z0-9_]+")
	var rx_rel_load := RegEx.new()
	rx_rel_load.compile("\\b(pre)?load\\(\\s*\"(?!res://|user://)([^\"]+)\"\\s*\\)")
	var rx_func := RegEx.new()
	rx_func.compile("^(func\\s+)(_initialize|_process|_physics_process)(\\s*\\()")
	var rx_super := RegEx.new()
	rx_super.compile("\\bsuper\\.(_initialize|_process|_physics_process)\\s*\\(")
	var rx_finish := RegEx.new()
	rx_finish.compile("([A-Za-z0-9_\\.\\(\\)]+)\\.finish\\(\\s*self\\s*\\)")
	var rx_rpath := RegEx.new()
	rx_rpath.compile("(?<!\\.)(?:\\(get_script\\(\\)\\s+as\\s+Script\\)|get_script\\(\\))\\.resource_path\\b")

	for raw_line in lines:
		var line: String = raw_line.trim_suffix("\r")

		# 1. Strip class_name in test scripts to avoid global-class collision
		if rx_classname.search(line) != null:
			out_lines.append("# [suite] " + line)
			continue

		# 2. Rewrite `extends SceneTree` or `extends "res://tests/..."`
		var m_st: RegExMatch = rx_ext_st.search(line)
		if m_st != null:
			out_lines.append("extends \"%s\"%s" % [BASE_PATH, m_st.get_string(1)])
			continue
		var m_str: RegExMatch = rx_ext_str.search(line)
		if m_str != null:
			var parent_raw: String = m_str.get_string(1)
			var parent_res: String = parent_raw if parent_raw.begins_with("res://") else base_dir.path_join(parent_raw).simplify_path()
			if parent_res.begins_with("res://tests/"):
				var parent_wrapped: String = _wrap_script(parent_res)
				if parent_wrapped == "":
					return ""
				out_lines.append("extends \"%s\"%s" % [parent_wrapped, m_str.get_string(2)])
				continue
			out_lines.append("extends \"%s\"%s" % [parent_res, m_str.get_string(2)])
			continue

		# 3. Resolve relative preload()/load() against original script's directory
		var m_rl: RegExMatch = rx_rel_load.search(line)
		while m_rl != null:
			var full: String = m_rl.get_string(0)
			var prefix: String = m_rl.get_string(1)
			var rel_target: String = m_rl.get_string(2)
			var abs_target: String = base_dir.path_join(rel_target).simplify_path()
			var repl: String = "%sload(\"%s\")" % [prefix, abs_target]
			line = line.substr(0, m_rl.get_start()) + repl + line.substr(m_rl.get_end())
			m_rl = rx_rel_load.search(line, m_rl.get_start() + repl.length())

		# 4. Rename SceneTree lifecycle methods so return types don't collide with Node._process(void)
		var m_fn: RegExMatch = rx_func.search(line)
		if m_fn != null:
			line = m_fn.get_string(1) + "_suite" + m_fn.get_string(2) + m_fn.get_string(3) + line.substr(m_fn.get_end())

		var m_sup: RegExMatch = rx_super.search(line)
		if m_sup != null:
			line = line.substr(0, m_sup.get_start()) + "super._suite" + m_sup.get_string(1) + "(" + line.substr(m_sup.get_end())

		# 5. Redirect CLI user args, own script resource_path, and KResult.finish(self)
		if "OS.get_cmdline_user_args()" in line:
			line = line.replace("OS.get_cmdline_user_args()", "_suite_user_args()")
		if "OS.get_cmdline_args()" in line:
			line = line.replace("OS.get_cmdline_args()", "_suite_all_args()")
		var m_rp: RegExMatch = rx_rpath.search(line)
		var lit_path: String = "\"%s\"" % res_path
		while m_rp != null:
			line = line.substr(0, m_rp.get_start()) + lit_path + line.substr(m_rp.get_end())
			m_rp = rx_rpath.search(line, m_rp.get_start() + lit_path.length())
		var m_fin: RegExMatch = rx_finish.search(line)
		if m_fin != null:
			line = line.substr(0, m_fin.get_start()) + "_suite_finish(" + m_fin.get_string(1) + ")" + line.substr(m_fin.get_end())

		out_lines.append(line)

	var fa: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if fa == null:
		printerr("suite_runner: cannot write " + out_path)
		return ""
	fa.store_string("\n".join(out_lines) + "\n")
	fa.close()
	_wrapped_cache[res_path] = out_path
	return out_path
