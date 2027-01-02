extends Node
## The gallery's loader (res://loading.tscn): between the gallery and a page, the page's files are read on a thread
## with the bar moving as they come in, then the page is built. A page whose script declares LOAD_STEPS and stages them
## itself (skywatch.gd) is handed over marked `krator_staged_load` and shows its own steps on the same screen; any
## other is built in one step, named on the screen before it holds the frame, so a load that hangs is seen where.
##   SceneLoader.go(tree, "res://esper.tscn", "Esper")          (krator/gallery_nav.gd open_entry does this)
##
## THE READ (2026-12-22) is ResourceLoader's threaded one (load_threaded: the frames go on, the bar follows the engine's
## own progress). The blocking read it replaced is still here: `--sync-load` (or force_sync) takes it from the start, and
## a threaded read that is refused or fails falls back to it by itself, the reason kept in last_load. The loader only
## asks for the result once the status says LOADED, so the main thread never waits on the loading thread (the wait
## KWorkers warns of: a thread that needs the render server flushed, and a main thread that has stopped flushing it).
## THE WARM-UP: a page built in one step has its pipelines warmed under the same screen once it is in the tree
## (krator/kwarmup.gd; headless it only walks; `--no-warmup` leaves the step out). A staged page warms itself, or not.

const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")
const LOADER_SCENE := "res://loading.tscn"

static var target := ""
static var title := ""
## take the blocking read (a test, a host that must not spread a load over frames)
static var force_sync := false
## the last read's account: what load_threaded returned
static var last_load := {}


static func wants_sync() -> bool:
	return force_sync or OS.get_cmdline_user_args().has("--sync-load")


## read `path` on the engine's loading thread, the frames going on meanwhile: `var got: Dictionary = await
## SceneLoader.load_threaded(tree, path, "PackedScene", func(f: float) -> void: bar.value = f)`. Returns {"res": the
## Resource or null, "threaded": it came from the thread, "fallback": the blocking read was tried after the threaded one
## failed, "error": why nothing came ("" when res is there), "note": why the threaded read was given up (when the
## blocking one then worked), "progress", "ms"}. on_progress gets 0..1, and 1.0 once the resource is there.
static func load_threaded(tree: SceneTree, path: String, type_hint: String = "", on_progress: Callable = Callable()) -> Dictionary:
	var out := {"res": null, "path": path, "threaded": false, "fallback": false, "error": "", "note": "", "progress": 0.0, "ms": 0}
	var t0 := Time.get_ticks_msec()
	var sync := wants_sync()
	var why := ""
	var has_win := DisplayServer.get_name() != "headless"
	if not sync:
		var pushed_vsync := LoadScreen.uncap_vsync_push()
		var err := ResourceLoader.load_threaded_request(path, type_hint, false)
		if err != OK:
			why = "the threaded request was refused (%s)" % error_string(err)
		else:
			var prog: Array = []
			var last_sync_ms := Time.get_ticks_msec()
			while true:
				var st := ResourceLoader.load_threaded_get_status(path, prog)
				if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
					out["progress"] = float(prog[0]) if not prog.is_empty() else 0.0
					if on_progress.is_valid():
						on_progress.call(float(out["progress"]))
					if has_win:
						var now_ms := Time.get_ticks_msec()
						if now_ms - last_sync_ms >= 33:
							last_sync_ms = now_ms
							RenderingServer.force_sync()
						OS.delay_msec(6)
					await tree.process_frame
					continue
				if st == ResourceLoader.THREAD_LOAD_LOADED:
					out["res"] = ResourceLoader.load_threaded_get(path)
					out["threaded"] = out["res"] != null
					if out["res"] == null:
						why = "the threaded read gave nothing"
				else:
					why = "the threaded read failed (status %d)" % int(st)
				break
		if pushed_vsync:
			LoadScreen.uncap_vsync_pop()
	if out["res"] == null:
		# the blocking read: asked for, or what is left
		out["fallback"] = not sync
		if ResourceLoader.exists(path):
			out["res"] = ResourceLoader.load(path, type_hint)
			if out["res"] == null:
				out["error"] = ("%s; the blocking read failed too" % why) if why != "" else "the blocking read failed"
			else:
				out["note"] = why
		else:
			out["error"] = ("%s; no such file" % why) if why != "" else "no such file"
		if out["fallback"]:
			print("[load] %s: %s; %s" % [path, why, "read blocking" if out["res"] != null else "nothing read"])
	if out["res"] != null:
		out["progress"] = 1.0
		if on_progress.is_valid():
			on_progress.call(1.0)
	out["ms"] = Time.get_ticks_msec() - t0
	last_load = out
	return out


static func go(tree: SceneTree, scene_path: String, p_title: String = "") -> int:
	if not ResourceLoader.exists(LOADER_SCENE):
		return tree.change_scene_to_file(scene_path)
	target = scene_path
	# (the gallery's name for it, up to its long description: "Skywatch — Grand Observatory ..." is "Skywatch")
	title = p_title.get_slice(" — ", 0).strip_edges() if p_title != "" else scene_path.get_file().get_basename().capitalize()
	return tree.change_scene_to_file(LOADER_SCENE)


func _ready() -> void:
	_load.call_deferred()


func _load() -> void:
	# (run on its own, for a test: --load=res://esper.tscn [--load-shot=<png>, the screen pictured as the page is built])
	var shot := ""
	var warm := not OS.get_cmdline_user_args().has("--no-warmup")
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--load="):
			target = a.substr(7)
			if title == "":
				title = target.get_file().get_basename().capitalize()
		elif a.begins_with("--load-shot="):
			shot = a.substr(12)
	var path := target
	var tree := get_tree()
	var ls := LoadScreen.new()
	ls.title = title
	add_child(ls)
	var steps: Array = [["files", "Reading %s's files: models, textures, scripts" % title, 1.0], ["build", "Building %s" % title, 3.0]]
	if warm:
		steps.append(["warm", "Warming the shaders", 0.3])
	steps.append(["first", "The first look", 0.15])
	var i_warm := 2 if warm else -1
	var i_first := steps.size() - 1
	ls.setup(steps)
	ls.begin(0)
	await tree.process_frame
	await tree.process_frame
	var t0 := Time.get_ticks_msec()
	var got: Dictionary = await load_threaded(tree, path, "PackedScene", func(f: float) -> void: ls.progress(0, f))
	var packed: PackedScene = got["res"] as PackedScene
	ls.done(0, Time.get_ticks_msec() - t0)
	if packed == null:
		push_error("scene_loader: could not load %s (%s)" % [path, str(got["error"])])
		tree.change_scene_to_file("res://gallery.tscn")
		return
	var inst := packed.instantiate()
	var scr: Script = inst.get_script()
	var staged: bool = scr != null and scr.get_script_constant_map().has("LOAD_STEPS") and inst.has_method("_load_step")
	if staged:
		# it shows its own steps from here: its screen goes up in its _ready, over this one, which then goes
		inst.set_meta("krator_staged_load", true)
		tree.root.add_child(inst)
		tree.current_scene = inst
		queue_free()
		return
	ls.begin(1)
	await tree.process_frame
	await tree.process_frame
	if shot != "":
		get_viewport().get_texture().get_image().save_png(shot)
		print("[load] pictured: ", shot)
	var t1 := Time.get_ticks_msec()
	tree.root.add_child(inst)
	tree.current_scene = inst
	ls.done(1, Time.get_ticks_msec() - t1)
	if i_warm >= 0:
		ls.begin(i_warm)
		var tw := Time.get_ticks_msec()
		var w: Node = KWarmup.warm(self, inst, {
			"screen": ls, "step": i_warm,
			"dedup_base_materials": true, "fast_proxy": true,
			"per_frame": 32, "hold_frames": 2, "node_budget": 16000, "settle_max": 10,
		})
		await w.finished
		ls.done(i_warm, Time.get_ticks_msec() - tw)
	ls.begin(i_first)
	var t2 := Time.get_ticks_msec()
	await tree.process_frame
	await tree.process_frame
	ls.done(i_first, Time.get_ticks_msec() - t2)
	ls.finish()
	if shot != "" or OS.get_cmdline_user_args().has("--quit-after-load"):
		if shot != "":
			for _q in 12:
				await tree.process_frame
			get_viewport().get_texture().get_image().save_png(shot + ".first.png")
			print("[load] first look pictured: %s (total %d ms)" % [shot + ".first.png", Time.get_ticks_msec() - t0])
		tree.quit(0)
		return
	queue_free()
