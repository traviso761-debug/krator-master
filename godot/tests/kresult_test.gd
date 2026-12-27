extends SceneTree
## The shared test result (tests/kresult.gd): every outcome by an injected case, each with the case beside it that must not
## give it. It writes its fixtures (a pointer file, an empty file, a real one) to user://kresult-test/ and removes them.
##   python tools/harness.py lock --desc "..." --lane auto --stall 60 -- godot --headless --path godot --script res://tests/kresult_test.gd
##   ... --script res://tests/kresult_test.gd -- --case=pass|fail|zero|pointer|missing|empty|scene|both|cut
## A case ends the process as a test in that state would, so its exit code can be read; tools/tests/test_kresult.py --godot
## runs them all. "cut" leaves without a result line, as a script error does.

const KResult := preload("res://tests/kresult.gd")
const DIR := "user://kresult-test/"
const POINTER := "version https://git-lfs.github.com/spec/v1\noid sha256:%s\nsize 123456\n"


func _write(fn: String, text: String) -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var f := FileAccess.open(DIR + fn, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	return DIR + fn


func _case(c: String) -> KResult:
	var r := KResult.new("case-" + c)
	match c:
		"pass":
			r.ok("one and one are two", 1 + 1 == 2)
		"fail":
			r.ok("one and one are two", 1 + 1 == 2)
			r.ok("one and one are three", 1 + 1 == 3)
		"pointer":
			r.need_file(_write("pack.glb", POINTER % "ab".repeat(32)))
		"missing":
			r.need_file("res://data/kits/no-such-kit.glb", "kit packs are git-ignored")
		"empty":
			r.need_file(_write("empty.glb", ""))
		"scene":
			var path := "res://no_such_scene.tscn"
			r.need(ResourceLoader.exists(path) and load(path) != null, "the scene %s does not load" % path)
		"both":
			r.ok("one and one are three", 1 + 1 == 3)
			r.need_file(_write("pack.glb", POINTER % "ab".repeat(32)))
		"partly":
			r.ok("one and one are two", 1 + 1 == 2)
			r.couldnt("the second half has no pieces")
	return r


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--case="):
			var c := a.substr(7)
			if c == "cut":
				print("case-cut: a script error would leave here")
				quit(0)
			else:
				_case(c).finish(self)
			return
	var R := KResult.new("kresult_test")
	var want := {"pass": KResult.PASS, "fail": KResult.FAIL, "zero": KResult.COULDNT, "pointer": KResult.COULDNT, "missing": KResult.COULDNT,
		"empty": KResult.COULDNT, "scene": KResult.COULDNT, "both": KResult.FAIL, "partly": KResult.COULDNT}
	print("(the lines from here to END OF CASES are the injected cases' own)")
	var got := {}
	for c2: String in want.keys():
		var r := _case(c2)
		got[c2] = [r.outcome(), r.checked, r.why.duplicate()]
	print("END OF CASES")
	for c3: String in want.keys():
		R.ok("case %s ends %s" % [c3, KResult.WORD[want[c3]]], int(got[c3][0]) == int(want[c3]), "got %s" % KResult.WORD[got[c3][0]])
	R.ok("the pointer is named, with the pull that fetches it", str(got["pointer"][2]).contains("LFS pointer") and str(got["pointer"][2]).contains("git lfs pull"))
	R.ok("a case that checked nothing counted nothing", int(got["zero"][1]) == 0)
	R.ok("negative: a real file beside the pointer is not called one", KResult.file_state(_write("real.glb", "glTF" + "x".repeat(200))) == "ok")
	R.ok("negative: a short text that names git-lfs further in is not a pointer", KResult.file_state(_write("note.txt", "see version https://git-lfs.github.com/spec/v1")) == "ok")
	var p := KResult.new("exit codes")
	R.ok("the three exit codes differ", KResult.PASS != KResult.FAIL and KResult.FAIL != KResult.COULDNT and KResult.PASS != KResult.COULDNT and p.outcome() == KResult.COULDNT)
	for f: String in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR + f)
	DirAccess.remove_absolute(DIR.trim_suffix("/"))
	R.finish(self)
