extends Node
## The gallery's loader (res://loading.tscn): between the gallery and a page, the page's files are read on a thread
## with the bar moving as they come in, then the page is built. A page whose script declares LOAD_STEPS and stages them
## itself (skywatch.gd) is handed over marked `krator_staged_load` and shows its own steps on the same screen; any
## other is built in one step, named on the screen before it holds the frame, so a load that hangs is seen where.
##   SceneLoader.go(tree, "res://esper.tscn", "Esper")          (krator/gallery_nav.gd open_entry does this)

const LoadScreen := preload("res://krator/load_screen.gd")
const LOADER_SCENE := "res://loading.tscn"

static var target := ""
static var title := ""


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
	ls.setup([["files", "Reading %s's files: models, textures, scripts" % title, 1.0], ["build", "Building %s" % title, 3.0], ["first", "The first look", 0.15]])
	ls.begin(0)
	var t0 := Time.get_ticks_msec()
	var packed: PackedScene = null
	if ResourceLoader.load_threaded_request(path, "PackedScene", true) == OK:
		var prog: Array = []
		while true:
			var st := ResourceLoader.load_threaded_get_status(path, prog)
			if st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				break
			ls.progress(0, float(prog[0]) if not prog.is_empty() else 0.0)
			await tree.process_frame
		packed = ResourceLoader.load_threaded_get(path) as PackedScene
	if packed == null:
		packed = load(path) as PackedScene
	ls.done(0, Time.get_ticks_msec() - t0)
	if packed == null:
		push_error("scene_loader: could not load " + path)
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
	ls.begin(2)
	var t2 := Time.get_ticks_msec()
	await tree.process_frame
	await tree.process_frame
	ls.done(2, Time.get_ticks_msec() - t2)
	ls.finish()
	queue_free()
