extends SceneTree
## The RGB layer audit for a wave of outfits (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md, every tier at the short,
## neutral and tall ends of both sexes): each tier's outfit on a figure in KCharFigure's debug view 1 (one flat colour
## per slot, skin magenta), in four views (front, right, left, back) on black, at a few frames of a few clips. One
## launch draws a whole wave; godot/tools/outlaw_layer_audit.py reads the pictures. Windowed, on the GPU lane:
##   python tools/harness.py lock --lane rtx --stall 120 -- <godot> --path godot --resolution 1600x800 --script res://tests/character/outlaw_layer_audit.gd
## OLA_PEOPLE (bandits); OLA_TIERS: tier ids or id prefixes ending in "_" (bf04_,pf07_), comma separated;
## OLA_BODIES (mpfb_male,mpfb_female); OLA_HEIGHTS (-1,0,1: the height slider); OLA_SHOTS clip@seconds pairs
## (idle@0.2,idle@1.4,walk@0.25,walk@0.65; rest is the bind pose, the bones reset); OLA_OUT the folder for the pictures
## (<tier>__<body>__h<height>__<clip>@<t>.png); OLA_W / OLA_H the picture size (1600 x 800).
## The figure is the tier's own look: the outfit's skin, ancestry and morph, the height slider over them, no hold.

var figs: Dictionary = {}
var cases: Array = []
var vps: Array = []
var ci := -1
var wait := 0
var people_id := "bandits"
var out_dir := ""
var outfits: Dictionary = {}
var shaded := false  # OLA_SHADED=1: a look sheet (own PBR, a sun, holds in hand) instead of the slot-colour audit


func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d


func _initialize() -> void:
	people_id = _env("OLA_PEOPLE", "bandits")
	out_dir = _env("OLA_OUT", "user://outlaw_layer_audit")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var nat_kits: GDScript = load("res://krator/character/kchar_native_kits.gd")
	for p_v: Variant in nat_kits.call("load_merged_peoples_array", "res://data/characters"):
		if p_v is Dictionary and (p_v as Dictionary).get("id", "") == people_id:
			outfits = (p_v as Dictionary).get("outfits", {})
	var want := _env("OLA_TIERS", "").split(",", false)
	var bodies := _env("OLA_BODIES", "mpfb_male,mpfb_female").split(",", false)
	var heights := _env("OLA_HEIGHTS", "-1,0,1").split(",", false)
	var shots := _env("OLA_SHOTS", "idle@0.2,idle@1.4,walk@0.25,walk@0.65").split(",", false)
	for body in bodies:
		var sex := body.trim_prefix("mpfb_")
		var tiers: Dictionary = outfits.get(sex, {})
		var ids: Array = tiers.keys()
		ids.sort()
		for tid_v: Variant in ids:
			var tid := String(tid_v)
			var ok := want.is_empty()
			for w in want:
				if tid == w or (w.ends_with("_") and tid.begins_with(w)):
					ok = true
			if not ok:
				continue
			for h in heights:
				for sh in shots:
					var pt := sh.split("@")
					cases.append({"body": body, "tier": tid, "h": float(h), "clip": pt[0], "t": float(pt[1]) if pt.size() > 1 else 0.0})
	print("outlaw_layer_audit: %d cases" % cases.size())
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.0, 0.0, 0.0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.0, 0.0, 0.0)
	e.ambient_light_energy = 0.0
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	shaded = _env("OLA_SHADED", "0") == "1"
	if shaded:
		# a look sheet, not an audit: the pieces' own PBR under a sun and a grey sky, the holds in hand
		e.background_color = Color(0.32, 0.33, 0.35)
		e.ambient_light_color = Color(0.62, 0.64, 0.68)
		e.ambient_light_energy = 0.55
		e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-42.0, 150.0, 0.0)
		sun.light_energy = 1.6
		root.add_child(sun)
	env.environment = e
	root.add_child(env)
	var size := Vector2i(int(_env("OLA_W", "1600")), int(_env("OLA_H", "800")))
	DisplayServer.window_set_size(size)
	root.size = size
	var w := int(size.x / 4)
	for k in 4:
		var vp := SubViewport.new()
		vp.size = Vector2i(w, size.y)
		vp.world_3d = root.world_3d
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.msaa_3d = Viewport.MSAA_DISABLED
		root.add_child(vp)
		var cam := Camera3D.new()
		vp.add_child(cam)
		cam.current = true
		var yaw: float = [180.0, 90.0, -90.0, 0.0][k]
		var a := deg_to_rad(yaw)
		cam.fov = 24.0
		cam.look_at_from_position(Vector3(sin(a) * -5.6, 1.0, cos(a) * -5.6), Vector3(0.0, 1.0, 0.0))
		vps.append(vp)


func _fig(body: String) -> KCharFigure:
	if not figs.has(body):
		var fg := KCharFigure.new()
		fg.load_body("res://data/characters", body)
		root.add_child(fg)
		figs[body] = fg
	for b in figs:
		(figs[b] as Node3D).visible = (b == body)
	return figs[body]


func _record(fg: KCharFigure, c: Dictionary) -> Dictionary:
	var body: String = c["body"]
	var tid: String = c["tier"]
	var rec := KratorSimCrowd.build_cultural_record(4242, fg.get("kit"), people_id, tid)
	var outfit: Dictionary = (outfits.get(body.trim_prefix("mpfb_"), {}) as Dictionary).get(tid, {})
	if outfit.get("skin") is Array and not (outfit["skin"] as Array).is_empty():
		rec["skin"] = outfit["skin"][0]
	if outfit.get("ancestry") is Dictionary:
		rec["ancestry"] = (outfit["ancestry"] as Dictionary).duplicate()
	var m: Dictionary = {}
	for k in ["age", "muscle", "weight", "height", "proportions", "cupsize", "firmness"]:
		m[k] = 0.0
	if outfit.get("morph") is Dictionary:
		for k2 in (outfit["morph"] as Dictionary):
			m[k2] = (outfit["morph"] as Dictionary)[k2]
	m["height"] = float(c["h"])
	rec["morph"] = m
	rec["scale"] = 1.0
	if not shaded:
		rec["hold"] = {}
	return rec


func _process(_dt: float) -> bool:
	if ci >= cases.size():
		return false
	if ci < 0 or wait <= 0:
		if ci >= 0:
			_save(cases[ci])
		ci += 1
		if ci >= cases.size():
			print("outlaw_layer_audit: done")
			quit(0)
			return false
		var c: Dictionary = cases[ci]
		var fg := _fig(c["body"])
		var prev: Dictionary = cases[ci - 1] if ci > 0 else {}
		if prev.is_empty() or prev["body"] != c["body"] or prev["tier"] != c["tier"] or prev["h"] != c["h"]:
			fg.apply(_record(fg, c))
			if not shaded:
				fg.call("set_debug_mode", 1)
			wait = 8
		else:
			wait = 4
		var pl: AnimationPlayer = fg.get("player")
		if String(c["clip"]) != "rest":
			fg.play(c["clip"])
		else:
			if pl != null:
				pl.stop()
			for sk_v: Variant in fg.find_children("*", "Skeleton3D", true, false):
				(sk_v as Skeleton3D).reset_bone_poses()
		return false
	var c2: Dictionary = cases[ci]
	var fg2: KCharFigure = figs[c2["body"]]
	var pl2: AnimationPlayer = fg2.get("player")
	if pl2 != null and String(c2["clip"]) != "rest" and pl2.has_animation(c2["clip"]):
		pl2.seek(float(c2["t"]), true)
	wait -= 1
	return false


func _save(c: Dictionary) -> void:
	var w := int((vps[0] as SubViewport).size.x)
	var hh := int((vps[0] as SubViewport).size.y)
	var out := Image.create(w * 4, hh, false, Image.FORMAT_RGB8)
	for k in 4:
		var img: Image = (vps[k] as SubViewport).get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		out.blit_rect(img, Rect2i(0, 0, w, hh), Vector2i(k * w, 0))
	var name := "%s__%s__h%d__%s@%.2f.png" % [c["tier"], c["body"], int(c["h"]), c["clip"], float(c["t"])]
	out.save_png(out_dir.path_join(name))
