## THE RUN GUARD autoload (KRunGuard, 2026-12-15). Two jobs:
##
## 1. On every run, as the tree closes, the worker tasks filed with KWorkers.track are joined with the render server
##    pumped (krator/kworkers.gd), so quit() never leaves the engine's own join waiting on a worker that waits on the main
##    thread, and the engine's own queue of low-priority tasks (shaders built in the background) is run empty, which its
##    shutdown can otherwise wait on for ever. An autoload is the root's first child, and the tree closes its children last first, so this runs after the
##    scene's own _exit_tree joins. In a --script run (the headless tests, the bakes and tools) the drain is bounded:
##    a tracked task still blocked DRAIN_MS after quit ends the process with the run's result (its printed summary's,
##    else 1), and it says so, instead of a run that never exits. The game itself waits WINDOW_DRAIN_MS: a city half built
##    is not waited for by a player who has closed the window (2026-12-24; a build cache entry is written under a temporary
##    name and renamed, so none is left half written).
##
## 2. In a --script run a script error fails the run fast instead of looping: a parse or compile error (a script that does
##    not compile, loaded by the run) at once, and the same runtime script error LOOP_N times over (a _process that breaks
##    every frame) then. It prints "FAIL the run stopped on a script error: ...", then "KTEST-END code=1"
##    (tools/harness.py reads it as the run's summary) and quits with 1.
##
## KRATOR_RUN_GUARD=0 turns off part 2 (a test that makes a script error on purpose); KRATOR_RUN_GUARD_DRAIN=0 leaves the
## tracked tasks to the engine's own join (the 2026-12-15 hang, for its negative).
extends Node

const KWorkers := preload("res://krator/kworkers.gd")
const LOOP_N := 20
const DRAIN_MS := 20000
const WINDOW_DRAIN_MS := 5000

var _logger: GuardLogger = null
var _tripped := false
var _script_run := false


## reads the run's log: script errors (part 2) and the run's summary line (its result, for a bounded drain's exit)
class GuardLogger extends Logger:
	var mx := Mutex.new()
	var counts := {}
	var fired := false
	var errors_on := true
	var on_trip: Callable
	var code := -1                    # the last summary's result: 0 passed, 1 failed, -1 none printed
	var _rx: Array = []

	func _init() -> void:
		for p: String in ["^\\s*(\\d+)\\s+passed,\\s*(\\d+)\\s+failed\\b", "^\\s*all passed\\s*$", "^\\s*(\\d+)\\s+FAILED\\s*$",
				"^(?:PASS|FAIL):\\s*(\\d+)\\s+failed\\s*$", "^KTEST-END\\s+code=(-?\\d+)"]:
			var r := RegEx.new()
			r.compile(p)
			_rx.append(r)

	func _log_message(message: String, _error: bool) -> void:
		if not message.contains("passed") and not message.contains("FAIL") and not message.contains("KTEST-END"):
			return
		for ln: String in message.split("\n", false):
			mx.lock()
			for i in _rx.size():
				var m: RegExMatch = (_rx[i] as RegEx).search(ln.strip_edges())
				if m == null:
					continue
				match i:
					0: code = 1 if int(m.get_string(2)) > 0 else 0
					1: code = 0
					2: code = 1 if int(m.get_string(1)) > 0 else 0
					3: code = 1 if int(m.get_string(1)) > 0 else 0
					4: code = 0 if int(m.get_string(1)) == 0 else 1
				break
			mx.unlock()

	func _log_error(function: String, file: String, line: int, err_code: String, rationale: String, _editor_notify: bool,
			error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if not errors_on:
			return
		var text := err_code if rationale == "" else "%s: %s" % [err_code, rationale]
		var compile := text.contains("Parse Error") or text.contains("Compile Error") or text.contains("Failed to load script")
		if error_type != ERROR_TYPE_SCRIPT and not compile:
			return
		var key := "%s:%d %s" % [file, line, text]
		mx.lock()
		var n: int = int(counts.get(key, 0)) + 1
		counts[key] = n
		var trip := not fired and (compile or n >= LOOP_N)
		if trip:
			fired = true
		mx.unlock()
		if trip:
			var why := ("a compile error" if compile else "the same error %d times" % n)
			on_trip.call_deferred("%s (%s, %s:%d in %s)" % [text.strip_edges().left(300), why, file, line, function])

	func result() -> int:
		mx.lock()
		var c := code
		mx.unlock()
		return c


func _enter_tree() -> void:
	var args := OS.get_cmdline_args()
	_script_run = args.has("--script") or args.has("-s")
	if not _script_run:
		return
	var lg := GuardLogger.new()
	lg.on_trip = _trip
	lg.errors_on = OS.get_environment("KRATOR_RUN_GUARD") != "0"
	_logger = lg
	OS.add_logger(lg)


func _trip(msg: String) -> void:
	if _tripped:
		return
	_tripped = true
	print("FAIL the run stopped on a script error: " + msg)
	print("KTEST-END code=1")
	get_tree().quit(1)


func _exit_tree() -> void:
	if OS.get_environment("KRATOR_RUN_GUARD_DRAIN") != "0":
		var ms := DRAIN_MS if _script_run else WINDOW_DRAIN_MS
		var d := KWorkers.drain(ms)
		if int(d["running"]) > 0:
			print("KRunGuard: %d worker task(s) still running at exit" % int(d["running"]))
		if not (d["stuck"] as Array).is_empty():
			var code := 1 if _script_run else 0
			if _logger != null and _logger.result() >= 0:
				code = 1 if _tripped else _logger.result()
			print("KRunGuard: %s still blocked %d ms after quit; ending the process with the run's result, exit %d" % [
				", ".join(d["stuck"] as Array), ms, code])
			_end_process(code)
	if OS.get_environment("KRATOR_KEEP_ORPHANS") == "":
		free_patterns(get_tree().root)
	if _logger != null:
		OS.remove_logger(_logger)
		_logger = null


## THE PATTERNS NOBODY FREES (2026-12-29). A dozen static caches keep a model outside the tree to copy from (the props in hand, the
## goods, the caravans' beasts, a room's furniture). A node that is in no tree is never freed at quit: what it draws is still in the
## render server when that goes, and each is a "Leaked instance dependency" at exit (the Black Ninth: 201, and Girder, Longsong and
## the Sanctum theirs). So they go here, when every scene has left the tree and no worker runs.
## Only where the engine lists them (a debug build: the editor's binary, which Krator.exe is too). -> how many went
static func free_patterns(except: Node) -> int:
	var n := 0
	for id: int in Node.get_orphan_node_ids():
		var q := instance_from_id(id) as Node      # (null: it went with one before it)
		if q != null and q != except and q.get_parent() == null and not q.is_inside_tree():
			q.free()
			n += 1
	return n


## the last resort of a --script run whose worker cannot end: the process stopped with `code` (Windows: TerminateProcess
## gives 0 through OS.kill and 1 through taskkill /F; elsewhere OS.kill, a kill signal)
func _end_process(code: int) -> void:
	OS.delay_msec(200)
	var pid := OS.get_process_id()
	if OS.get_name() == "Windows" and code != 0:
		OS.execute("taskkill", ["/F", "/PID", str(pid)])
	OS.kill(pid)
