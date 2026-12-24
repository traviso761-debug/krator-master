# The z-fighting check, rendered (ASSET-PACK-NOTES.md, idea 12; ASSET-PACK-QUALITY-PLAN.md): a town's fixed cameras
# rendered twice with the camera moved a fraction of a millimetre, the pixels that flip counted. Two surfaces drawn in
# one place trade places under so small a move; a sound surface does not. It needs no knowledge of the geometry, so it
# covers what a mesh audit skips: kit pieces against terrain, decals, water, interiors.
#
#   python tools/harness.py lock --priority --lane rtx -- godot --path godot --resolution 1280x720 \
#       --script res://tests/qa/zfight_run.gd -- --scene=res://isle_town.tscn --out=<dir> [--wait=420] [--max-views=12]
#   python tools/check_zfight.py <dir>          the ratchet (tools/check_zfight_baseline.json)
#
# The fixed cameras are the town's own: `site_pois()` (the Esper composition's places of note, 20 towns) or `poi_list`
# (Skywatch, Girder, Mav's Refuge): an eye and a target, or a walk position and a yaw stood on `height_at`.
# Per view: three still renders (what moves by itself: water, wind, particles, crowds; dilated by a pixel) and two
# renders moved 0.3 mm; a pixel flips when it differs from the first still by more than 1/12 in any channel and is not
# one that moves by itself. The clock is stopped (Engine.time_scale 0) and TAA, FXAA and MSAA are off, so nothing
# temporal blurs a flip away. Writes <out>/zfight.json and, per view, <out>/<view>_flips.png (the shot dimmed, the
# flipped pixels red). Not headless: it needs the GPU.
extends SceneTree

const STEP := Vector3(0.0003, 0.0002, -0.0003)   # metres, in the camera's frame
const DIFF := 21                                  # of 255: a pixel differs by more than this in some channel

var scene_path := ""
var out_dir := ""
var wait_frames := 420
var max_views := 12
var town: Node = null
var cam: Camera3D = null
var views: Array = []
var results: Array = []
var _frame := 0
var _vi := -1
var _phase := 0
var _phase_frames := 0
var _shots: Array[Image] = []


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--scene="):
			scene_path = a.substr(8)
		elif a.begins_with("--out="):
			out_dir = a.substr(6).trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--wait="):
			wait_frames = int(a.substr(7))
		elif a.begins_with("--max-views="):
			max_views = int(a.substr(12))
	if scene_path == "" or out_dir == "":
		printerr("zfight_run: --scene=res://<town>.tscn and --out=<dir>, please")
		quit(2)
		return
	if DisplayServer.get_name() == "headless":
		printerr("zfight_run: needs the GPU; run it without --headless")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	var ps := load(scene_path) as PackedScene
	if ps == null:
		printerr("zfight_run: cannot load ", scene_path)
		quit(2)
		return
	town = ps.instantiate()
	root.add_child(town)
	current_scene = town


func town_name() -> String:
	return scene_path.get_file().get_basename()


func _views_of(t: Node) -> Array:
	var src: Array = []
	if t.has_method("site_pois"):
		src = t.call("site_pois")
	elif "poi_list" in t and t.get("poi_list") is Array:
		src = t.get("poi_list")
	var out: Array = []
	var used := {}
	for p_v: Variant in src:
		if not (p_v is Dictionary):
			continue
		var p: Dictionary = p_v
		var label := str(p.get("raw_name", p.get("label", "view")))
		var nm := ""   # a view name of a-z, 0-9 and _ only (no apostrophe or colon in a view name)
		for ch: String in label.to_lower().replace("&", "and"):
			nm += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
		while nm.contains("__"):
			nm = nm.replace("__", "_")
		nm = nm.trim_prefix("_").trim_suffix("_")
		while used.has(nm):
			nm += "_b"
		var eye := Vector3.ZERO
		var at := Vector3.ZERO
		if p.get("eye") is Vector3 and p.get("target") is Vector3:
			eye = p["eye"]
			at = p["target"]
		elif p.get("walk_pos") is Vector3 and t.has_method("height_at"):
			var w: Vector3 = p["walk_pos"]
			var gy := float(t.call("height_at", w.x, w.z))
			eye = Vector3(w.x, gy + 1.65, w.z)
			var yaw := deg_to_rad(float(p.get("yaw_deg", 0.0)))
			var pitch := deg_to_rad(float(p.get("pitch_deg", -4.0)))
			at = eye + Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)) * 10.0
		else:
			continue
		used[nm] = true
		out.append({"name": nm, "label": label, "eye": eye, "at": at})
		if out.size() >= max_views:
			break
	return out


func _still_settings() -> void:
	var vp := root.get_viewport()
	vp.use_taa = false
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	vp.msaa_3d = Viewport.MSAA_DISABLED
	Engine.time_scale = 0.0
	var town_cam := vp.get_camera_3d()
	cam = Camera3D.new()
	cam.name = "ZFightCamera"
	if town_cam != null:
		cam.fov = town_cam.fov
		cam.near = town_cam.near
		cam.far = town_cam.far
		cam.environment = town_cam.environment
		cam.attributes = town_cam.attributes
	root.add_child(cam)
	var env := cam.environment
	if env == null:
		for we_n: Node in root.find_children("*", "WorldEnvironment", true, false):
			env = (we_n as WorldEnvironment).environment
	if env != null:
		env.volumetric_fog_temporal_reprojection_enabled = false


func _process(_dt: float) -> bool:
	_frame += 1
	if town == null:
		return false
	if _vi < 0:
		if _frame < wait_frames:
			return false
		views = _views_of(town)
		print("zfight_run: %s, %d fixed cameras" % [town_name(), views.size()])
		if views.is_empty():
			_finish()
			return true
		_still_settings()
		_vi = 0
		_begin_view()
		return false
	_phase_frames += 1
	cam.current = true
	if _phase_frames < 4:
		return false
	_shots.append(root.get_viewport().get_texture().get_image())
	_phase += 1
	_phase_frames = 0
	var v: Dictionary = views[_vi]
	var base := Transform3D(Basis.looking_at((v["at"] as Vector3) - (v["eye"] as Vector3), Vector3.UP), v["eye"])
	if _phase == 3:
		cam.global_transform = base.translated_local(STEP)
	elif _phase == 4:
		cam.global_transform = base.translated_local(-STEP)
	elif _phase >= 5:
		_score_view()
		_vi += 1
		if _vi >= views.size():
			_finish()
			return true
		_begin_view()
	return false


func _begin_view() -> void:
	var v: Dictionary = views[_vi]
	cam.current = true
	cam.global_transform = Transform3D(Basis.looking_at((v["at"] as Vector3) - (v["eye"] as Vector3), Vector3.UP), v["eye"])
	_phase = 0
	_phase_frames = -8   # the first view after a jump settles longer (streaming, LOD)
	_shots.clear()


static func _differ(a: PackedByteArray, b: PackedByteArray, i: int) -> bool:
	return absi(a[i] - b[i]) > DIFF or absi(a[i + 1] - b[i + 1]) > DIFF or absi(a[i + 2] - b[i + 2]) > DIFF


func _score_view() -> void:
	var v: Dictionary = views[_vi]
	for im: Image in _shots:
		if im.get_format() != Image.FORMAT_RGB8:
			im.convert(Image.FORMAT_RGB8)
	var w := _shots[0].get_width()
	var h := _shots[0].get_height()
	var s0 := _shots[0].get_data()
	var s1 := _shots[1].get_data()
	var s2 := _shots[2].get_data()
	var m1 := _shots[3].get_data()
	var m2 := _shots[4].get_data()
	var n := w * h
	var moving := PackedByteArray()
	moving.resize(n)
	for p in n:
		var i := p * 3
		if _differ(s0, s1, i) or _differ(s0, s2, i):
			moving[p] = 1
	var flips := 0
	var mask := _shots[0].duplicate() as Image
	for y in h:
		for x in w:
			var p := y * w + x
			var i := p * 3
			if not (_differ(s0, m1, i) or _differ(s0, m2, i)):
				continue
			var still := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var q := (clampi(y + dy, 0, h - 1)) * w + clampi(x + dx, 0, w - 1)
					if moving[q] == 1:
						still = true
			if still:
				continue
			flips += 1
			mask.set_pixel(x, y, Color(1, 0, 0))
	for y in range(0, h):
		for x in range(0, w):
			var c := mask.get_pixel(x, y)
			if c != Color(1, 0, 0):
				mask.set_pixel(x, y, c * 0.35)
	var mpath := out_dir.path_join("%s_flips.png" % str(v["name"]))
	mask.save_png(mpath)
	var moved := 0
	for p in n:
		moved += moving[p]
	results.append({"name": v["name"], "label": v["label"], "pixels": n, "flips": flips, "moving": moved,
		"eye": [v["eye"].x, v["eye"].y, v["eye"].z], "at": [v["at"].x, v["at"].y, v["at"].z], "mask": mpath})
	print("zfight_run: %-36s %7d flips of %d px (%.3f%%), %d move by themselves" % [
		str(v["name"]), flips, n, 100.0 * flips / maxf(1.0, n), moved])


func _finish() -> void:
	var doc := {"town": town_name(), "scene": scene_path, "step_m": [STEP.x, STEP.y, STEP.z], "diff": DIFF,
		"renderer": RenderingServer.get_video_adapter_name(), "views": results}
	var f := FileAccess.open(out_dir.path_join("zfight.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(doc, " "))
	f.close()
	print("zfight_run: wrote %s (%d views)" % [out_dir.path_join("zfight.json"), results.size()])
	Engine.time_scale = 1.0
	quit(0)
