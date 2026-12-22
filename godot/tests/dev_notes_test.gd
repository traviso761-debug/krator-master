extends SceneTree
## THE DEV NOTE BOX's files and switches (krator/dev_notes.gd), headless (no scene: the parts that need none):
##   python tools/harness.py lock --lane auto --stall 90 --desc "dev notes unit" -- <godot> --headless --path godot
##       --script res://tests/dev_notes_test.gd -- [--git-root=<a checkout with .git>] [--git-expect=<its HEAD, 10 chars>]
## Checks, each with a negative:
##   - a headless run never wants the box (the switches are read: --notes would want it in a window)
##   - this binary is not Krator.exe's KratorHost.exe
##   - the checkout's HEAD is read from .git without git (a worktree's "gitdir:" file, its common dir); negative: a folder
##     with no .git reads none
##   - a note's three files: the .md (text, pose, the shot command naming its .shot.json), the .png, the .shot.json whose
##     job holds the scene-frame eye; negative: no camera state writes nothing
##   - the live command's --eye is the scene eye less the snapped origin --start gives
##   - the repro keeps the run's own args and drops the ones the note sets

const DevNotes := preload("res://krator/dev_notes.gd")
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var git_root := ProjectSettings.globalize_path("res://..").simplify_path()
	var git_expect := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--git-root="):
			git_root = a.get_slice("=", 1)
		elif a.begins_with("--git-expect="):
			git_expect = a.get_slice("=", 1)
	ok("a headless run never wants the box", not DevNotes.wanted(git_root), DisplayServer.get_name())
	ok("this binary is not KratorHost.exe", not DevNotes.is_exe_run(), OS.get_executable_path().get_file())

	var dn: Node = DevNotes.new()
	dn.set("root_dir", git_root)
	var gh: Array = dn.call("git_head")
	var sha := str(gh[0])
	ok("the checkout's HEAD is read from .git", sha.length() == 10 and sha.is_valid_hex_number() and (git_expect == "" or sha == git_expect),
		"%s on %s (expected %s)" % [sha, gh[1], git_expect if git_expect != "" else "any"])
	var tmp := OS.get_user_data_dir().path_join("dev_notes_test")
	DirAccess.make_dir_recursive_absolute(tmp)
	dn.set("root_dir", tmp)
	ok("negative: a folder with no .git reads no HEAD", str((dn.call("git_head") as Array)[0]) == "")

	# a note from a made-up state (no scene: the snap is 1 m, the towns none)
	var se := Vector3(16742.53, -523.08, 9162.68)
	var fwd := Vector3(-0.4566, -0.4074, -0.7909).normalized()
	var stamp := "test-%d" % Time.get_ticks_usec()
	var c := {"stamp": stamp, "when": "now", "scene_eye": se, "scene_at": se + fwd * 100.0, "fwd": fwd, "local_eye": se - Vector3(16768.0, 0.0, 9152.0),
		"sphere_eye": se + Vector3(-238000.0, 0.0, -64200.0), "walk_mode": false, "mode": "fly", "hour": 9.5, "day": 30.0, "weather": "rain",
		"drawn": true, "towns": [{"mount": "kirstabal_mount", "busy": false, "mounted": true, "dist_m": 568}], "args": [], "gallery_args": ["--fauna"],
		"exe": OS.get_executable_path(), "root": tmp}
	var img := Image.create(64, 36, false, Image.FORMAT_RGB8)
	img.fill(Color(0.2, 0.4, 0.6))
	var md := str(dn.call("write_note", "the river has a weird hump", img, c))
	var base := md.trim_suffix(".md")
	ok("a note is written", md != "" and FileAccess.file_exists(md), md)
	var t := FileAccess.get_file_as_string(md)
	ok("the .md holds the text and the eye in the scene and sphere frames", t.contains("> the river has a weird hump") and t.contains("| eye, scene | 16742.53 | -523.08 | 9162.68 |")
		and t.contains("| eye, sphere | -221257.47 |"))
	ok("the .md's shot command names its .shot.json and the weather", t.contains("--shot-batch=" + base + ".shot.json") and t.contains("--weather=rain") and t.contains("--drawn"))
	ok("the .md lists the towns", t.contains("- kirstabal_mount: idle; mounted; 568 m"))
	ok("the .png is written", Image.load_from_file(base + ".png") != null and Image.load_from_file(base + ".png").get_size() == Vector2i(64, 36))
	var job: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".shot.json"))
	var good_job := job is Array and (job as Array).size() == 1
	if good_job:
		var e: Array = (job as Array)[0]["eye"]
		good_job = absf(float(e[0]) - se.x) < 0.01 and absf(float(e[2]) - se.z) < 0.01 and float((job as Array)[0]["hour"]) == 9.5 and str((job as Array)[0]["out"]).ends_with(".repro.png")
	ok("the .shot.json's job holds the scene-frame eye, the hour and its repro.png", good_job, JSON.stringify(job))
	ok("no .tmp is left", not FileAccess.file_exists(md + ".tmp"))
	var n_before := DirAccess.get_files_at(tmp.path_join("notes/new")).size()
	ok("negative: no camera state writes nothing", str(dn.call("write_note", "x", img, {})) == "" and DirAccess.get_files_at(tmp.path_join("notes/new")).size() == n_before)

	# the live command: --start at the eye, --eye in the local frame that start gives (snap 1 m with no scene)
	var va: Array = dn.call("view_args", c, false)
	var eye_arg := ""
	for a_v: Variant in va:
		if str(a_v).begins_with("--eye="):
			eye_arg = str(a_v)
	var want := "--eye=%s,%s,%s" % [str(snappedf(se.x - roundf(se.x), 0.01)), str(snappedf(se.y, 0.01)), str(snappedf(se.z - roundf(se.z), 0.01))]
	ok("--eye is the scene eye less the snapped origin", eye_arg == want, "%s vs %s" % [eye_arg, want])
	ok("the repro keeps the gallery's args and sets --drawn", va.has("--fauna") and va.has("--drawn") and va.has("--start=16742.53,9162.68"), str(va))
	var kept: Array = dn.call("_kept_args", {"gallery_args": ["--shot-batch=x.json", "--hour=3", "--no-grass", "--notes"]})
	ok("negative: the args the note sets are dropped from the run's own", kept.has("--no-grass") and not kept.has("--shot-batch=x.json") and not kept.has("--hour=3") and not kept.has("--notes"), str(kept))
	dn.free()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
