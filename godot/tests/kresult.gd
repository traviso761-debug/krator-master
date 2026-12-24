extends RefCounted
## THE SHARED TEST RESULT: a Godot test ends in one of three outcomes, each with its own exit code.
##
##   pass            0    every check ran and held, and at least one ran
##   fail            1    a check ran and did not hold
##   couldn't check  77   something the test needs is not here (a kit pack, a file still a Git LFS pointer, a scene that never
##                        loads, no GPU), so nothing can be said. Never a pass, and not a fault found either
##
## 77 and not 2: 2 is a bad command line here already (test_all.py, the shot tools, Python's argparse); 75, 124 and 130 are
## tools/harness.py's own. A test that ends with no check run is refused as a pass: it couldn't check. A failed check
## outranks a missing input: the run fails, and the missing input is still named.
##
##   const KResult := preload("res://tests/kresult.gd")
##   var R := KResult.new("cape_test")
##   if not R.need_file("res://data/kits/dasri.glb", "hard-link the kit packs"):  R.finish(self); return
##   R.ok("the hem hangs", hem < 0.12, "%.3f m" % hem)
##   R.finish(self)                    # prints the result, then quits with its code
##
## finish() prints "KRESULT {json}" (tools/kresult.py reads it; tools/test_all.py reports by it) and then
## "KTEST-END code=<n>" (krator/run_guard.gd and tools/harness.py read that as the run's last word). A test that uses this
## file and ends without its KRESULT line (a script error cut it short) is a fail to the runner, whatever its exit code.
## Test: tests/kresult_test.gd (every outcome, by an injected case). The idea of a refused empty pass is from
## LeanEntropy/playdreams-harness's verdict contract (Apache-2.0); the code is Krator's own.

const PASS := 0
const FAIL := 1
const COULDNT := 77
const WORD := {PASS: "pass", FAIL: "fail", COULDNT: "couldnt-check"}
const LFS_HEAD := "version https://git-lfs.github.com/spec/"

var name := ""
var checked := 0
var failed := 0
var why: Array[String] = []           # what could not be checked, each with its reason
var failures: Array[String] = []
var quiet_passes := false             # a test with thousands of checks prints only the ones that fail
var finished := false


func _init(test_name: String) -> void:
	name = test_name


## one check
func ok(what: String, good: bool, detail: String = "") -> bool:
	checked += 1
	if not good:
		failed += 1
		failures.append(what)
	if not good or not quiet_passes:
		print("%s  %s%s" % ["PASS" if good else "FAIL", what, ("  (" + detail + ")") if detail != "" else ""])
	return good


## something this test should have checked and cannot, and why
func couldnt(reason: String) -> void:
	if not why.has(reason):
		why.append(reason)
		print("COULDN'T CHECK  " + reason)


## a condition the test stands on (character pieces, a renderer): false says why and the test goes no further with it
func need(there: bool, reason: String) -> bool:
	if not there:
		couldnt(reason)
	return there


## a file the test reads: missing, empty or still an LFS pointer is "couldn't check", with what to do about it
func need_file(path: String, hint: String = "") -> bool:
	var s := file_state(path)
	if s == "ok":
		return true
	var tail := (": " + hint) if hint != "" else ""
	match s:
		"pointer":
			couldnt("%s is still a Git LFS pointer%s" % [path, tail if tail != "" else ": git lfs pull --include=\"%s\"" % repo_path(path)])
		"empty":
			couldnt("%s is empty%s" % [path, tail])
		_:
			couldnt("%s is not here%s" % [path, tail])
	return false


## "ok", "missing", "empty" or "pointer"
static func file_state(path: String) -> String:
	if path.begins_with("res://../"):   # the material library and the like: beside the project, not in it
		path = ProjectSettings.globalize_path("res://").path_join(path.trim_prefix("res://")).simplify_path()
	if not FileAccess.file_exists(path):
		return "missing"
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "missing"
	if f.get_length() == 0:
		return "empty"
	if f.get_length() < 1024 and f.get_buffer(LFS_HEAD.length()).get_string_from_ascii() == LFS_HEAD:
		return "pointer"
	return "ok"


static func repo_path(path: String) -> String:
	return path.replace("res://../", "").replace("res://", "godot/")


func outcome() -> int:
	if failed > 0:
		return FAIL
	if not why.is_empty() or checked == 0:
		return COULDNT
	return PASS


## the result printed and the run ended with its code. Call it once, last
func finish(tree: SceneTree = null) -> int:
	if finished:
		return outcome()
	finished = true
	if checked == 0 and why.is_empty():
		why.append("no check ran")
	var c := outcome()
	match c:
		PASS:
			print("%s: PASS, %d checked" % [name, checked])
		FAIL:
			print("%s: FAIL, %d of %d checks failed%s" % [name, failed, checked, "" if why.is_empty() else "; and could not check: " + "; ".join(why)])
		_:
			print("%s: COULDN'T CHECK (%d checked before that): %s" % [name, checked, "; ".join(why)])
	print("KRESULT " + JSON.stringify({"name": name, "outcome": WORD[c], "checked": checked, "failed": failed, "why": why}))
	print("KTEST-END code=%d" % c)
	if tree != null:
		tree.quit(c)
	return c
