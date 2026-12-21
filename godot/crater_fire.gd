extends Node3D
## The crater drylands in Godot, burning (krator/fire/BURN-CYCLE.md): the page's tile round its preset wildfire
## (data/world-crater-drylands: `tools/harness.py export ... --inject godot/tools/craterdry_fire_export.js`), the fire run on
## KFIRE's twin through the burn history's fuel (KFireFX), the bloom after it (KBurnCycle), and a camp of tents and nomad
## shelters on its path that the fire takes down (KBurnable).
##
##   <godot> --path godot res://crater_fire.tscn                            walk about: WASD, the mouse, F lights a fire at the
##                                                                           cursor, [ ] the fire's speed, Y a year passes
##   ... -- --fire-t=<s> --years=<y> --view=<front|camp|camp-near|above|bloom> --shot=<png>       a still, then quit (GPU lane)
##   ... --camp-fires=0 leaves out the camp's campfire, brazier and torches; --dusk=1 sets the sun on the horizon

const CASE := "res://data/world-crater-drylands/world.json"

var world: Node3D = null
var field = null
var grid: Dictionary = {}          # the export's sampled ground: x0, z0, step, nx, nz, h (PackedFloat32Array)
var hazards: KHazardSet = null
var fire: KFireFX = null
var cycle: KBurnCycle = null
var camp: Array = []            # [KBurnable]
var cam: Camera3D = null
var env: Environment = null
var sun: DirectionalLight3D = null
var rec: Dictionary = {}
var _args := {}
var _shot_frames := -1


func _arg(k: String, d: String = "") -> String:
	return String(_args.get(k, d))


## the ground the page reads: its baked field when the export carries one, else its sampled grid, bilinear
func height(x: float, z: float) -> float:
	if field != null:
		return float(field.h(x, z))
	if grid.is_empty():
		return 0.0
	var st := float(grid["step"])
	var nx := int(grid["nx"])
	var nz := int(grid["nz"])
	var u := clampf((x - float(grid["x0"])) / st, 0.0, nx - 1.001)
	var v := clampf((z - float(grid["z0"])) / st, 0.0, nz - 1.001)
	var i := int(u)
	var j := int(v)
	var fu := u - i
	var fv := v - j
	var H: PackedFloat32Array = grid["h"]
	var a := lerpf(H[j * nx + i], H[j * nx + i + 1], fu)
	var b := lerpf(H[(j + 1) * nx + i], H[(j + 1) * nx + i + 1], fu)
	return lerpf(a, b, fv)


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			_args[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	_build_stage()
	if not FileAccess.file_exists(CASE):
		push_error("crater_fire: no export at %s (godot/README.md, crater-drylands)" % CASE)
		return
	world = KratorWorld.build(CASE)
	add_child(world)
	# the ground: the export's own baked field (core/terrain), as the page samples it
	var wd: Variant = JSON.parse_string(FileAccess.get_file_as_string(CASE))
	if wd is Dictionary and (wd as Dictionary).get("terrain") is Dictionary and (wd["terrain"] as Dictionary).get("field") is Dictionary:
		field = KField.from_export(wd["terrain"]["field"])
	elif wd is Dictionary and (wd as Dictionary).get("terrain") is Dictionary and (wd["terrain"] as Dictionary).get("grid") is Dictionary:
		var gd: Dictionary = wd["terrain"]["grid"]
		grid = {"x0": float(gd["x0"]), "z0": float(gd["z0"]), "step": float(gd["step"]), "nx": int(gd["nx"]), "nz": int(gd["nz"]), "h": KData.floats(gd["heights"])}
	if world.has_meta("stage"):
		var sky0 := env.sky
		load("res://krator/stage.gd").apply(world.get_meta("stage"), env, sun, world)
		# (the page's sky panorama is not in this export: keep a sky of our own under its light and fog)
		if env.sky == null or env.background_mode != Environment.BG_SKY or not (env.sky.sky_material is ProceduralSkyMaterial or env.sky.sky_material is PanoramaSkyMaterial and (env.sky.sky_material as PanoramaSkyMaterial).panorama != null):
			env.background_mode = Environment.BG_SKY
			# (the stage may have swapped the material on our own Sky in place: a fresh one)
			var psm := ProceduralSkyMaterial.new()
			sky0 = Sky.new()
			sky0.sky_material = psm
			env.sky = sky0
			psm.sky_top_color = Color(0.55, 0.6, 0.68)
			psm.sky_horizon_color = Color(0.92, 0.9, 0.84)
			psm.ground_horizon_color = Color(0.85, 0.8, 0.7)
			psm.ground_bottom_color = Color(0.5, 0.42, 0.33)
	# the hazards the export carried (the fire record), live
	var hz_node: Node3D = world.find_child("Hazards", true, false)
	hazards = KHazardSet.from_import(hz_node) if hz_node != null else KHazardSet.new()
	add_child(hazards)
	for r_v: Variant in hazards.records:
		if String(KHazard.of(r_v).get("kind", "")) == "fire" and (r_v as Dictionary).has("front"):
			rec = r_v
	if rec.is_empty():
		push_error("crater_fire: the export holds no fire record")
		return
	fire = KFireFX.new()
	fire.name = "Fire"
	add_child(fire)
	fire.setup(rec, Callable(self, "height"), hazards)
	cycle = KBurnCycle.new()
	cycle.name = "Bloom"
	add_child(cycle)
	cycle.setup(world, fire)
	_build_camp()
	fire.light_front(rec)
	fire.speed = float(_arg("speed", "10"))
	_view(_arg("view", "front"))
	# a still: run the fire to --fire-t, the world on by --years, then the picture
	if _args.has("shot"):
		var ft := float(_arg("fire-t", "120"))
		var yrs := float(_arg("years", "0"))
		var sp := fire.speed
		fire.speed = 1.0
		var t := 0.0
		while t < ft:
			var d := minf(2.0, ft - t)
			fire.step(d)
			for b: KBurnable in camp:
				b.step(d, fire)
			t += d
		if yrs > 0.0:
			fire.years_per_s = 1.0
			var y := 0.0
			while y < yrs:
				var dy := minf(0.1, yrs - y)
				fire.step(dy)
				y += dy
			fire.years_per_s = 0.0
		cycle.step(1.0)
		for b: KBurnable in camp:
			for i in 30:
				b.step(0.1, fire)
		fire.speed = sp
		_view(_arg("view", "front"))
		_shot_frames = 8


func _build_stage() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.glow_enabled = true
	env.glow_intensity = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-0.9, 0.6, 0.0)
	sun.shadow_enabled = true
	if _arg("dusk") == "1":
		# the sun on the horizon, so the camp's fires read
		sun.rotation = Vector3(-0.06, 0.6, 0.0)
		sun.light_energy = 0.15
		sun.light_color = Color(1.0, 0.62, 0.42)
		(sky.sky_material as ProceduralSkyMaterial).energy_multiplier = 0.2
		env.ambient_light_energy = 0.3
	add_child(sun)
	cam = Camera3D.new()
	cam.far = 6000.0
	add_child(cam)
	cam.make_current()


## a camp on the fire's path: tents and nomad shelters a little downwind of the ignition, on ground the fire reaches
func _build_camp() -> void:
	var mk := KratorMultikitCity.new()
	var picks := [["tents", "tn-yurt-m#0", "fabric"], ["tents", "tn-ridge-l#0", "fabric"], ["desert-nomads", "tent-bayt-great#0", "hide"],
		["desert-nomads", "tent-smithy#0", "timber"], ["tents", "tn-bell-m#0", "fabric"], ["desert-nomads", "tent-supply#0", "hide"]]
	var P: Array = rec["front"]["preset"]
	var w := fire.wind
	var side := Vector2(-w.y, w.x)
	for i in picks.size():
		var p: Array = picks[i]
		if not mk.ensure_kit(String(p[0])):
			continue
		var proto: Dictionary = mk.protos.get(String(p[0]) + ":" + String(p[1]), {})
		if proto.is_empty():
			continue
		var holder := Node3D.new()
		holder.name = ("Camp_" + String(p[1])).validate_node_name()
		for s_v: Variant in proto["surfaces"]:
			# a proto's surface keeps its arrays (multikit_city.gd); the GPU mesh is made from them once and shared
			var sm := KratorMultikitCity._surface_mesh(s_v as Dictionary)
			if sm == null:
				continue
			var mi := MeshInstance3D.new()
			mi.mesh = sm
			mi.material_override = (s_v as Dictionary).get("material")
			holder.add_child(mi)
		# along a line across the wind, 60 to 90 m downwind of the ignition, 14 m apart
		var c := Vector2(float(P[0]), float(P[1])) + w * (70.0 + 10.0 * (i % 2)) + side * (float(i) - picks.size() * 0.5) * 14.0
		holder.position = Vector3(c.x, height(c.x, c.y), c.y)
		holder.rotation.y = float(i) * 0.9
		add_child(holder)
		var b := KBurnable.new()
		b.name = "Burnable_" + str(i)
		add_child(b)
		b.take(holder, {"material": String(p[2]), "id": "camp:" + str(i)}, hazards)
		camp.append(b)
	if _arg("camp-fires", "1") != "0":
		_build_camp_fires(P, w, side)


## the camp's own fires (krator/fx/fire_picks.gd, README "Fire candidates"): a campfire on the upwind side of the line,
## a brazier by the smithy (the fourth tent), torches on posts at the two ends of the line
func _build_camp_fires(P: Array, w: Vector2, side: Vector2) -> void:
	var o := Vector2(float(P[0]), float(P[1]))
	var n := 6.0
	var spots := [
		["campfire", o + w * 58.0 + side * -0.5 * 14.0, {}],
		["brazier", o + w * 72.0 + side * (3.0 - n * 0.5) * 14.0 + side * 5.0, {}],
		["torch", o + w * 62.0 + side * (0.0 - n * 0.5) * 14.0, {"post": 1.7}],
		["torch", o + w * 62.0 + side * (5.0 - n * 0.5) * 14.0, {"post": 1.7}],
	]
	for s: Array in spots:
		var c: Vector2 = s[1]
		var f := KFirePicks.place(self, String(s[0]), Vector3(c.x, height(c.x, c.y), c.y), s[2])
		if f != null:
			f.add_to_group("camp_fire")


func _view(v: String) -> void:
	if cam == null or rec.is_empty():
		return
	var P: Array = rec["front"]["preset"]
	var c := Vector3(float(P[0]), 0.0, float(P[1]))
	c.y = height(c.x, c.z)
	var w := Vector3(fire.wind.x, 0.0, fire.wind.y)
	match v:
		"camp":
			var cc := c + w * 75.0
			cc.y = height(cc.x, cc.z)
			cam.position = cc + Vector3(-w.z, 0.0, w.x) * 70.0 - w * 40.0 + Vector3(0.0, 22.0, 0.0)
			cam.look_at(cc + Vector3(0.0, 3.0, 0.0))
		"camp-near":
			# standing 9 m from the campfire on its upwind side, the tent line behind it
			var sd := Vector3(-w.z, 0.0, w.x)
			var cf := c + w * 58.0 - sd * 7.0
			cf.y = height(cf.x, cf.z)
			var eye := cf - w * 8.0 + sd * 4.0
			cam.position = Vector3(eye.x, height(eye.x, eye.z) + 1.7, eye.z)
			cam.look_at(cf + w * 6.0 + Vector3(0.0, 1.2, 0.0))
		"camp-torch":
			# 6 m from the torch at the line's first end
			var sd2 := Vector3(-w.z, 0.0, w.x)
			var tc := c + w * 62.0 - sd2 * 42.0
			tc.y = height(tc.x, tc.z)
			var e2 := tc - w * 6.0 + sd2 * 1.5
			cam.position = Vector3(e2.x, height(e2.x, e2.z) + 1.6, e2.z)
			cam.look_at(tc + Vector3(0.0, 1.3, 0.0))
		"above":
			cam.position = c + w * 120.0 + Vector3(0.0, 260.0, 0.0) - w * 160.0
			cam.look_at(c + w * 140.0)
		"bloom":
			var cb := c + w * 40.0
			cb.y = height(cb.x, cb.z)
			cam.position = cb + Vector3(-w.z, 0.0, w.x) * 25.0 + Vector3(0.0, 4.0, 0.0)
			cam.look_at(cb + w * 30.0 + Vector3(0.0, 1.0, 0.0))
		_:
			cam.position = c - w * 60.0 + Vector3(-w.z, 0.0, w.x) * 90.0 + Vector3(0.0, 40.0, 0.0)
			cam.look_at(c + w * 120.0)


func _process(dt: float) -> void:
	if fire == null:
		return
	if _shot_frames < 0:
		fire.step(dt)
		cycle.step(dt)
		for b: KBurnable in camp:
			b.step(dt, fire)
		hazards.step(0.0)
		return
	_shot_frames -= 1
	fire.step(1.0 / 60.0)
	if _shot_frames == 0:
		var img := get_viewport().get_texture().get_image()
		img.save_png(_arg("shot"))
		var tm: Variant = world.get_meta("ground", null)
		print("crater_fire: camera %s, ground under it %.1f, field %s, terrain aabb %s" % [str(cam.global_position), height(cam.global_position.x, cam.global_position.z),
			str(field != null), str((tm as VisualInstance3D).get_aabb()) if tm is VisualInstance3D else "-"])
		print("crater_fire: wrote %s (fire t %.0f s, year %.2f, %d cells burnt, %d bloom plants, camp %s)" % [_arg("shot"), fire.t, fire.year, fire._done,
			cycle.standing(), str(camp.map(func(b): return b.state))])
		KHazard.shutdown()
		get_tree().quit()
