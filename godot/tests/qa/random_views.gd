extends SceneTree
## THE RANDOM-VIEW LOOK CHECK, the Godot side: pictures of a world from places a player can stand, drawn by a seed and not chosen
## by hand, each with the record that retakes it. godot/tools/random_views.py runs this and does the rest (the lane, the flags,
## the contact sheets, the judge's pack, the report); godot/README.md, "Random views", is the manual.
##
##   godot --path godot --resolution 1280x720 --script res://tests/qa/random_views.gd -- --view-scene=xanadu_open --drawn \
##       --sets=fixed=@<records.json>,fresh=<seed text> --view-out=<dir> [--clusters=3] [--settle-s=600] [--groups=street,water] [--ids=a,b] [--dry]
##
## --sets: one or more name=value, taken in one run so a big world is loaded once. A value is a seed (a new draw) or @ and a
## records file, whose poses are taken again (--ids picks some of them): a replay, and how the fixed set is taken.
##
## A set named probe (--sets=probe=bad) takes no picture: it puts the player on spots known to be bad (the middle of houses, the
## middle of the water, past the edge) and fails for each one the rules accept.
##
## --view-scene: xanadu_open, esper, stand-in, or res://<town>.tscn for another scene built on esper.gd. --dry takes no picture
## (headless: the sampler alone). Writes <out>/<id>.png and, after every view, <out>/records.json. Ends in the shared result
## (tests/kresult.gd): pass when every view asked for was taken, couldn't check when some could not be, each with its reason.

const KResult := preload("res://tests/kresult.gd")
const ViewRun := preload("res://tests/qa/views/view_run.gd")
const ADAPTERS := {"xanadu_open": "res://tests/qa/views/xanadu_open.gd", "esper": "res://tests/qa/views/esper_town.gd",
	"stand-in": "res://tests/qa/views/stand_in.gd"}
const BOOT_S := 1500

var R := KResult.new("random_views")
var ad: RefCounted = null
var run: RefCounted = null
var runs: Array[RefCounted] = []   # one a set
var scene: Node = null
var out_dir := ""
var opt := {}
var dry := false
var _t0 := 0
var _written := -1
var _commit := ""
var _edited: Array = []           # scripts and scenes that differed from that commit
var _over := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	for a: String in args:
		if a.begins_with("--") and a.contains("="):
			opt[a.substr(2).get_slice("=", 0)] = a.substr(a.find("=") + 1)
	dry = args.has("--dry")
	_stamp()
	out_dir = str(opt.get("view-out", ""))
	var key := str(opt.get("view-scene", ""))
	if out_dir == "" or key == "":
		printerr("random_views: --view-scene=<scene> and --view-out=<dir>, please")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var town_path := key if key.begins_with("res://") else ""
	if town_path == "" and not ADAPTERS.has(key):
		printerr("random_views: no scene '%s' (%s, or res://<town>.tscn)" % [key, ", ".join(ADAPTERS.keys())])
		quit(2)
		return
	ad = (load(ADAPTERS["esper"] if town_path != "" else ADAPTERS[key]) as GDScript).new()
	var ready := R.need(dry or DisplayServer.get_name() != "headless", "a picture needs the GPU: run it windowed (or --dry)")
	for f: String in (ad.call("needed_args") as Array):
		if not args.has(f):
			printerr("random_views: %s needs %s" % [key, f])
			quit(2)
			return
	if town_path == "":
		for f2: String in (ad.call("needed_files") as Array):
			ready = R.need_file(f2) and ready
	if ready:
		if key == "stand-in":
			scene = ((ad.get_script() as GDScript).get_script_constant_map()["World"] as GDScript).new()
		else:
			var ps := load(town_path if town_path != "" else str(ad.call("scene_path"))) as PackedScene
			if R.need(ps != null, "the scene does not load: %s" % key):
				scene = ps.instantiate()
	if scene == null:
		_end()
		return
	_t0 = Time.get_ticks_msec()
	root.add_child(scene)


## what code this run is of, asked now and not when the job was queued: hours can lie between the two
func _stamp() -> void:
	var dir := ProjectSettings.globalize_path("res://")
	var out: Array = []
	if OS.execute("git", ["-C", dir, "rev-parse", "--short=9", "HEAD"], out) == 0:
		_commit = str(out[0]).strip_edges()
	out = []
	if OS.execute("git", ["-C", dir, "diff", "--name-only", "HEAD", "--", "*.gd", "*.tscn", "*.gdshader", "*.gdshaderinc"], out) == 0:
		_edited = Array(str(out[0]).strip_edges().split("\n", false))


func _process(_dt: float) -> bool:
	if _over or scene == null:
		return false
	if run == null:
		if not bool(ad.call("bind", scene)):
			if Time.get_ticks_msec() - _t0 > BOOT_S * 1000:
				R.couldnt("the scene never came up in %d s" % BOOT_S)
				_end()
			return false
		print("random_views: the scene is up in %.0f s" % (float(Time.get_ticks_msec() - _t0) / 1000.0))
		var bad := str(ad.call("broken"))
		if bad != "":
			R.couldnt(bad)
			_end()
			return false
		if not _deal():
			_end()
			return false
	run.call("step")
	if bool(run.call("wants_picture")):
		_shoot()
	_save()
	if bool(run.call("finished")):
		var i := runs.find(run) + 1
		if i < runs.size():
			run = runs[i]
		else:
			_end()
	return false


func _deal() -> bool:
	for s: String in str(opt.get("sets", "")).split(",", false):
		if not _deal_set(s.get_slice("=", 0), s.substr(s.find("=") + 1)):
			return false
	if not R.need(not runs.is_empty(), "no set was asked for (--sets=fresh=<seed>)"):
		return false
	run = runs[0]
	return true


func _deal_set(set_name: String, what: String) -> bool:
	var r: RefCounted = ViewRun.new()
	r.set("commit", _commit)
	r.set("settle_s", float(opt.get("settle-s", "600")))
	var keep: Array = []
	for a: String in OS.get_cmdline_user_args():
		if not a.get_slice("=", 0) in ["--view-scene", "--view-out", "--sets", "--clusters", "--settle-s", "--groups", "--ids", "--dry"]:
			keep.append(a)
	r.set("scene_args", keep)
	runs.append(r)
	if set_name == "probe":
		var spots: Array = ad.call("bad_spots")
		r.call("probe", ad, spots)
		return R.need(not spots.is_empty(), "the scene names no bad spot to probe")
	if not what.begins_with("@"):
		var gs: Array = Array(str(opt.get("groups", "")).split(",", false))
		r.call("deal", ad, set_name, what, int(opt.get("clusters", "3")), gs)
		return true
	var f := what.substr(1)
	if not R.need_file(f, "the records to replay"):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(f))
	var recs: Array = (doc as Dictionary).get("views", []) if doc is Dictionary else []
	var ids: Array = Array(str(opt.get("ids", "")).split(",", false))
	recs = recs.filter(func(v: Dictionary) -> bool: return v.has("feet") and (ids.is_empty() or ids.has(str(v["id"]))))
	if not R.need(not recs.is_empty(), "%s holds no pose to replay" % f):
		return false
	r.call("replay", ad, set_name, recs)
	return true


func _shoot() -> void:
	var cur: Dictionary = run.get("cur")
	if dry:
		run.call("taken", "(dry)")
		return
	var img := root.get_texture().get_image()
	var file := "%s.png" % cur["id"]
	var err := img.save_png(out_dir.path_join(file)) if img != null and not img.is_empty() else ERR_CANT_CREATE
	run.call("taken", file if err == OK else "", "the picture could not be saved (error %d)" % err)


func _save() -> void:
	var recs := _records()
	if recs.size() == _written:
		return
	_written = recs.size()
	if _written > 0:
		var r: Dictionary = recs[-1]
		if r.has("refused"):
			print("random_views: %d/%d %s: %s" % [_written, _asked(), r["id"], r["refused"] if r["refused"] != "" else "NOT REFUSED" + (" (indoors)" if r.get("roofed") else "")])
		else:
			print("random_views: %d/%d %s %s" % [_written, _asked(), r["id"], "loaded in %s s, %d refused first" % [
			str(r.get("load_s", "?")), (r.get("rejected", []) as Array).size()] if r.has("file") else "COULDN'T CHECK: " + str(r.get("unchecked", ""))])
	var f := FileAccess.open(out_dir.path_join("records.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"format": "krator-random-views", "version": 1, "sets": opt.get("sets", ""),
		"scene": ad.call("scene_path") if not str(opt["view-scene"]).begins_with("res://") else opt["view-scene"],
		"view_scene": opt["view-scene"], "commit": _commit, "edited": _edited, "asked": _asked(),
		"gpu": RenderingServer.get_video_adapter_name(), "renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
		"size": [root.size.x, root.size.y], "views": recs}, "\t"))
	f.close()


func _end() -> void:
	_over = true
	R.quiet_passes = true
	for r_v: Variant in _records():
		var r: Dictionary = r_v
		if r.has("refused"):
			# in a house's middle a floor under a roof with a way out is a room: a player can be there
			R.ok("%s is refused, or is a room" % r["id"], r["refused"] != "" or bool(r.get("roofed")), str(r["refused"]))
		elif r.has("file"):
			R.ok("%s taken" % r["id"], true)
		else:
			R.couldnt("%s: %s" % [r["id"], r.get("unchecked", "")])
	for v: RefCounted in runs:
		print("random_views: coverage of ", v.get("set_name"), " ", JSON.stringify(v.call("coverage")))
	R.finish(self)


func _records() -> Array:
	var out: Array = []
	for v: RefCounted in runs:
		out.append_array(v.get("records"))
	return out


func _asked() -> int:
	var n := 0
	for v: RefCounted in runs:
		n += (v.get("slots") as Array).size()
	return n
