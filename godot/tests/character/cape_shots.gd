extends SceneTree
## A cape in motion, for the eye (KCharCape, krator/character/kchar_cape.gd). Windowed, on the GPU, frame-exact:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --fixed-fps 60 --resolution 1600x900 --script res://tests/character/cape_shots.gd
## One figure (CAPE_PEOPLE / CAPE_TIER / CAPE_BODY: yonni / trident_reef_champion / mpfb_female) through a script of
## moves: stand, walk off, run, stop dead, turn on the spot, run again. A picture every CAPE_STEP seconds (0.25) from
## behind and to the side (CAPE_YAW degrees round the figure from its front, 150; CAPE_DIST metres, 4.6), the camera following and turning with it. CAPE_SHOT: the path stem.
## CAPE_VIEW 1: the RGB layer audit view. CAPE_OFF 1: the cape's simulation off (the skinned cape as it was).
## CAPE_LOOK: the height looked at (1.05; 0.75 for a kilt). SKIRT_OFF 1: the kilt's simulation off. CAPE_HERO: the
## distance within which the figure is stepped in full (30; 0.5 to see the distance tier up close).
## CAPE_ARMOUR slot=piece,...: the outfit changed (an empty piece takes the slot off).
## CAPE_FULL 1: the same person as a figure built in full (blend shapes), not the crowd's build.
var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
var t := 0.0
var nxt := 0.0
var step_s := 0.25
var pos := Vector3.ZERO
var yaw := 0.0
var shot := 0
var full: KCharFigure = null
var full_clip := ""
# [seconds, clip, speed m/s, turn deg/s]
const SCRIPT := [[1.0, "idle", 0.0, 0.0], [2.0, "walk", 1.5, 0.0], [2.0, "run", 4.6, 0.0], [1.0, "idle", 0.0, 0.0], [1.0, "idle", 0.0, 180.0], [2.0, "run", 4.6, 0.0], [1.0, "idle", 0.0, 0.0]]


func _initialize() -> void:
	if OS.get_environment("CAPE_STEP") != "":
		step_s = float(OS.get_environment("CAPE_STEP"))
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 150.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400.0, 400.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.36, 0.27)
	ground.material_override = gm
	root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 38.0
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", float(OS.get_environment("CAPE_HERO")) if OS.get_environment("CAPE_HERO") != "" else 30.0)
	var env_or := func(k: String, d: String) -> String: return OS.get_environment(k) if OS.get_environment(k) != "" else d
	var specs: Array[Dictionary] = []
	specs.append({"id": "CAPE_00", "people": env_or.call("CAPE_PEOPLE", "yonni"), "tier": env_or.call("CAPE_TIER", "trident_reef_champion"),
		"body": env_or.call("CAPE_BODY", "mpfb_female"), "seed": 7100, "group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f == 4:
		crowd.call("flush_spawns")
		var e0: Dictionary = (crowd.get("npcs") as Array)[0]
		var fig0: Node = e0["fig"]
		if OS.get_environment("CAPE_VIEW") != "" and fig0.has_method("set_debug_mode"):
			fig0.call("set_debug_mode", int(OS.get_environment("CAPE_VIEW")))
		if OS.get_environment("CAPE_OFF") != "" and "cape_sim" in fig0:
			fig0.set("cape_sim", false)
		if OS.get_environment("SKIRT_OFF") != "" and "skirt_sim" in fig0:
			fig0.set("skirt_sim", false)
		if OS.get_environment("CHAIN_OFF") != "" and "chain_sway" in fig0:
			fig0.set("chain_sway", false)
		if OS.get_environment("CAPE_ARMOUR") != "":
			# slot=piece,slot=piece (an empty piece takes the slot off)
			var arec: Dictionary = (fig0.get("record") as Dictionary).duplicate(true)
			for pair in OS.get_environment("CAPE_ARMOUR").split(","):
				var kv := pair.split("=")
				(arec["armour"] as Dictionary)[kv[0]] = kv[1] if kv.size() > 1 and kv[1] != "" else null
			fig0.call("apply", arec)
		print("figure: ", fig0.get("record") if "record" in fig0 else "?")
		if OS.get_environment("CAPE_FULL") != "":
			# the same person built in full (every body shape a blend shape: the Character Lab's build), in the crowd figure's place
			full = KCharFigure.new()
			root.add_child(full)
			full.load_body("res://data/characters", String((fig0.get("record") as Dictionary).get("body", "mpfb_female")))
			if OS.get_environment("SKIRT_OFF") != "":
				full.skirt_sim = false
			full.apply((fig0.get("record") as Dictionary).duplicate(true))
			if (fig0.get("record") as Dictionary).get("hold") is Dictionary:
				full.hold((fig0.get("record") as Dictionary)["hold"])       # its weapon (and the weapon's tassel) in hand
	if f < 30:
		t = 0.0
	else:
		t += dt
	# where the script is
	var acc := 0.0
	var seg: Array = SCRIPT[SCRIPT.size() - 1]
	var done := true
	for s: Array in SCRIPT:
		if t < acc + float(s[0]):
			seg = s
			done = false
			break
		acc += float(s[0])
	if f >= 30:
		yaw += deg_to_rad(float(seg[3])) * dt
		pos += Vector3(sin(yaw), 0.0, cos(yaw)) * float(seg[2]) * dt
	var npcs: Array = crowd.get("npcs")
	var en: Dictionary = npcs[0]
	en["world_pos"] = pos + (Vector3(0.0, -50.0, 0.0) if full != null else Vector3.ZERO)
	if full != null:
		full.global_position = pos
		full.rotation.y = yaw
		if full_clip != str(seg[1]):
			full_clip = str(seg[1])
			full.play(full_clip)
	en["yaw"] = yaw
	en["moving"] = str(seg[1]) == "walk"
	en["idle_clip"] = str(seg[1]) if str(seg[1]) != "walk" else "idle"
	en["exact_y"] = true
	var a := deg_to_rad(float(OS.get_environment("CAPE_YAW")) if OS.get_environment("CAPE_YAW") != "" else 150.0)
	var cd := float(OS.get_environment("CAPE_DIST")) if OS.get_environment("CAPE_DIST") != "" else 4.6
	var look_y := float(OS.get_environment("CAPE_LOOK")) if OS.get_environment("CAPE_LOOK") != "" else 1.05
	cam.look_at_from_position(pos + Vector3(sin(a + yaw), 0.0, cos(a + yaw)) * cd + Vector3(0.0, look_y + 0.35, 0.0), pos + Vector3(0.0, look_y, 0.0))
	crowd.call("step_external_pool", dt, cam.global_position, {0: "c0"})
	if f >= 30 and t >= nxt:
		root.get_texture().get_image().save_png("%s-%03d.png" % [OS.get_environment("CAPE_SHOT"), shot])
		shot += 1
		nxt += step_s
	if done and f > 40:
		var fg: Node = full if full != null else ((crowd.get("npcs") as Array)[0] as Dictionary)["fig"]
		for cp_v: Variant in (fg.get("_capes") as Array if "_capes" in fg else []):
			print("cape: ", (cp_v as RefCounted).call("report"))
		for sk_v: Variant in (fg.get("_skirts") as Array if "_skirts" in fg else []):
			print("kilt: ", (sk_v as RefCounted).call("report", fg.call("_skirt_caps")))
		quit(0)
	return false
