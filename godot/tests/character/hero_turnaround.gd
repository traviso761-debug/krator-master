extends SceneTree
## A hero in four views (front, right side, left side, back) in the rest pose, on grey, as a reference sheet is drawn,
## to compare a hero build with its sheet. Windowed, on the GPU lane:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1776x888 --script res://tests/character/hero_turnaround.gd
## HERO_PEOPLE, HERO_TIER (islanders / pc_bus_wizard), HERO_BODY (mpfb_male), HERO_SHOT (the png path),
## HERO_CLIP (a clip to hold at HERO_T seconds; none: the rest pose), HERO_ZOOM (1: the whole figure; 2.2: the head),
## HERO_SET (JSON merged over the record, e.g. {"beard": "...", "morph": {...}}).
## The record: the people's tier outfit, and the outfit's skin, ancestry, morph, beard and hair, not a stranger's.

var fig: KCharFigure = null
var cams: Array = []
var vps: Array = []
var f := 0


func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d


func _initialize() -> void:
	var body := _env("HERO_BODY", "mpfb_male")
	var people_id := _env("HERO_PEOPLE", "islanders")
	var tier := _env("HERO_TIER", "pc_bus_wizard")
	var kit_v = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s/kit.json" % body))
	fig = KCharFigure.new()
	fig.load_body("res://data/characters", body)
	var kit: Dictionary = fig.get("kit")
	var rec := KratorSimCrowd.build_cultural_record(4242, kit, people_id, tier)
	# the tier's own look, not the stranger's
	var outfit: Dictionary = {}
	for p_v: Variant in (JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/godot_native_peoples.json")) as Dictionary).get("peoples", []):
		if (p_v as Dictionary).get("id") == people_id:
			outfit = ((p_v as Dictionary).get("outfits", {}) as Dictionary).get(body.trim_prefix("mpfb_"), {}).get(tier, {})
	if outfit.get("skin") is Array and not (outfit["skin"] as Array).is_empty():
		rec["skin"] = outfit["skin"][0]
	if outfit.get("hair_colors") is Array and not (outfit["hair_colors"] as Array).is_empty():
		rec["hair_color"] = outfit["hair_colors"][0]
	if outfit.get("ancestry") is Dictionary:
		rec["ancestry"] = (outfit["ancestry"] as Dictionary).duplicate()
	var m: Dictionary = {}
	for k in ["age", "muscle", "weight", "height", "proportions", "cupsize", "firmness"]:
		m[k] = 0.0
	if outfit.get("morph") is Dictionary:
		for k2 in (outfit["morph"] as Dictionary):
			m[k2] = (outfit["morph"] as Dictionary)[k2]
	rec["morph"] = m
	rec["scale"] = 1.0
	rec["hold"] = {}
	if OS.get_environment("HERO_SET") != "":
		var over = JSON.parse_string(OS.get_environment("HERO_SET"))
		if over is Dictionary:
			for k3 in (over as Dictionary):
				rec[k3] = over[k3]
	print("hero: ", rec)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.72, 0.71, 0.72)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.86, 0.90)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38.0, 28.0, 0.0)
	key.light_energy = 1.25
	key.shadow_enabled = true
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 205.0, 0.0)
	fill.light_energy = 0.55
	root.add_child(fill)
	root.add_child(fig)
	fig.apply(rec)
	# apply() leaves props alone: a HERO_SET hold ({"R": id, "L": id, "both": bool}) goes through hold(), as the crowd does
	if rec.get("hold") is Dictionary and not (rec["hold"] as Dictionary).is_empty():
		fig.hold(rec["hold"])
	var clip := _env("HERO_CLIP", "")
	if clip != "":
		fig.play(clip)
	# HERO_TALK "<opening 0..1>:<vowel 0 open, 1 round, 2 wide>": the mouth held as a syllable (KCharFigure talk_hold)
	if _env("HERO_TALK", "") != "":
		var tv := _env("HERO_TALK", "").split(":")
		fig.talk_hold = float(tv[0])
		fig.talk_vowel = int(tv[1]) if tv.size() > 1 else 0
	# four cameras, one per quarter of the window
	var size := Vector2i(int(_env("HERO_W", "1776")), int(_env("HERO_H", "888")))
	DisplayServer.window_set_size(size)
	root.size = size
	var w := int(size.x / 4)
	var zoom := float(_env("HERO_ZOOM", "1.0"))
	for k in 4:
		var vp := SubViewport.new()
		vp.size = Vector2i(w, size.y)
		vp.world_3d = root.world_3d
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.msaa_3d = Viewport.MSAA_4X
		root.add_child(vp)
		var cam := Camera3D.new()
		vp.add_child(cam)
		cam.current = true
		# the figure faces +z: the front first, then its right side, its left side, its back (as the sheet)
		var yaw: float = [180.0, 90.0, -90.0, 0.0][k]
		var a := deg_to_rad(yaw)
		var aim_y := float(_env("HERO_AIM", "0.93" if zoom <= 1.01 else "1.62"))
		var dist := 5.6 / zoom
		cam.fov = 21.0
		cam.look_at_from_position(Vector3(sin(a) * -dist, aim_y, cos(a) * -dist), Vector3(0.0, aim_y, 0.0))
		vps.append(vp)
		cams.append(cam)


func _process(dt: float) -> bool:
	f += 1
	var clip := _env("HERO_CLIP", "")
	if clip != "" and f < 6:
		var t := float(_env("HERO_T", "0.4"))
		var pl: AnimationPlayer = fig.get("player")
		if pl != null and pl.has_animation(clip):
			pl.seek(t, true)
	if f == 12:
		var size := Vector2i(int(_env("HERO_W", "1776")), int(_env("HERO_H", "888")))
		var w := int(size.x / 4)
		var out := Image.create(w * 4, size.y, false, Image.FORMAT_RGB8)
		for k in 4:
			var img: Image = (vps[k] as SubViewport).get_texture().get_image()
			img.convert(Image.FORMAT_RGB8)
			out.blit_rect(img, Rect2i(0, 0, w, size.y), Vector2i(k * w, 0))
		var path := _env("HERO_SHOT", "user://hero_turnaround.png")
		out.save_png(path)
		print("saved ", path)
		quit(0)
	return false
