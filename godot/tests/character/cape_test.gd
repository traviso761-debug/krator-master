extends SceneTree
## A cape as a sheet (krator/character/kchar_cape.gd), headless:
##   <godot> --headless --path godot --script res://tests/character/cape_test.gd
## A Yonni reef champion (a Godot-native cape: a grid in UV, no cloth joints) stepped in full. Standing, the sheet hangs
## on its animated place; run at 4.6 m/s it trails (the hem leaves its animated place) and never goes in behind it past
## the backstop; stopped, it settles back; with `cloth` off, or `cape_sim` off, the shader is not handed it.
var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 30.0)
	var specs: Array[Dictionary] = []
	specs.append({"id": "CAPE_00", "people": "yonni", "tier": "trident_reef_champion", "body": "mpfb_female", "seed": 7100, "group": "x",
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _run_for(frames: int, speed: float, pos: Vector3, clip: String) -> Vector3:
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	for k in frames:
		pos += Vector3(0.0, 0.0, speed / 60.0)
		en["world_pos"] = pos
		en["yaw"] = 0.0
		en["moving"] = false
		en["idle_clip"] = clip
		en["exact_y"] = true
		cam.global_position = pos + Vector3(0.0, 1.6, 3.0)       # in front of it, 3 m off: stepped in full, its cloth on
		cam.look_at(pos + Vector3(0.0, 1.0, 0.0))
		crowd.call("step_external_pool", 1.0 / 60.0, cam.global_position, {0: "c0"})
	return pos


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return true
	crowd.call("flush_spawns")
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	var fig: Node = en["fig"]
	var pos := _run_for(90, 0.0, Vector3.ZERO, "idle")
	var capes: Array = fig.get("_capes")
	ok("the reef champion's cape is made a sheet (a grid in UV, no cloth joints)", capes.size() == 1, "%d" % capes.size())
	if capes.is_empty():
		print("cape_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var cape: RefCounted = capes[0]
	var r0: Dictionary = cape.call("report")
	ok("standing, the hem hangs within 12 cm of its animated place (%.3f m) on a %d by %d sheet" % [float(r0["hem_m"]), int(r0["cols"]), int(r0["rows"])],
		float(r0["hem_m"]) < 0.12 and int(r0["cols"]) >= 6 and int(r0["rows"]) >= 8)
	var worst := 0.0
	var far := 0.0
	for k in 12:
		pos = _run_for(10, 4.6, pos, "run")
		var r: Dictionary = cape.call("report")
		worst = minf(worst, float(r["deepest_m"]))
		far = maxf(far, float(r["hem_m"]))
	ok("run at 4.6 m/s, the hem trails %.2f m from its animated place" % far, far > 0.10)
	ok("and no particle goes in behind its animated place past the backstop (the deepest %.1f mm)" % (worst * 1000.0), worst > -0.0065)
	var mat: ShaderMaterial = cape.get("mat")
	ok("the shader is handed the sheet", (mat.get_shader_parameter("kcape_wh") as Vector3).z > 0.5)
	pos = _run_for(150, 0.0, pos, "idle")
	var r2: Dictionary = cape.call("report")
	ok("stopped for 2.5 s, it has settled (the hem %.3f m from its animated place)" % float(r2["hem_m"]), float(r2["hem_m"]) < 0.14)
	print("  a step of the sheet: %.2f ms" % float(r2["ms"]))
	# the distance tier: stepped as a crowd figure (no cloth), the shader leans the cape with the figure's own air
	crowd.set("cloth_hero_dist", 0.5)
	pos = _run_for(60, 4.6, pos, "run")
	var wh: Vector3 = mat.get_shader_parameter("kcape_wh")
	var air: Vector4 = mat.get_shader_parameter("kcape_air")
	ok("stepped as a crowd figure and running, the cape is leaned by the shader (mode %d), the air on it %.1f m/s from the front" % [int(wh.z), Vector3(air.x, air.y, air.z).length()],
		wh.z > 2.5 and Vector3(air.x, air.y, air.z).length() > 3.5 and air.z < -3.0)
	pos = _run_for(90, 0.0, pos, "idle")
	air = mat.get_shader_parameter("kcape_air")
	ok("and stopped, the air dies away (%.2f m/s)" % Vector3(air.x, air.y, air.z).length(), Vector3(air.x, air.y, air.z).length() < 0.2)
	crowd.set("cloth_hero_dist", 30.0)
	pos = _run_for(6, 0.0, pos, "idle")
	ok("near again, the sheet is simulated again", (mat.get_shader_parameter("kcape_wh") as Vector3).z > 0.5 and (mat.get_shader_parameter("kcape_wh") as Vector3).z < 1.5)
	# rigid gear on the back (a strongbox, a pack, a rack: two parts or more on one bone) is never made a sheet
	var gear := KCharFigure.new()
	root.add_child(gear)
	gear.load_body("res://data/characters", "mpfb_female")
	var grec: Dictionary = (fig.get("record") as Dictionary).duplicate(true)
	(grec["armour"] as Dictionary)["back"] = "rsm_f_mira_strongbox"
	gear.apply(grec)
	gear.play("run")
	for k in 20:
		gear._process(1.0 / 60.0)
	ok("a strongbox worn on the back is not taken for a cape (%d sheets)" % (gear.get("_capes") as Array).size(), (gear.get("_capes") as Array).is_empty())
	gear.queue_free()
	fig.set("cape_sim", false)
	pos = _run_for(3, 0.0, pos, "idle")
	ok("with cape_sim off the cape is as it is skinned", (mat.get_shader_parameter("kcape_wh") as Vector3).z < 0.5)
	print("cape_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
