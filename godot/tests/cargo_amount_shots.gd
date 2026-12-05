extends SceneTree
## Pictures of how an amount is drawn (KratorItemCatalog.instantiate_cargo, godot/krator/CARGO.md), windowed, from the
## repo root:
##   $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900
##       --script res://tests/cargo_amount_shots.gd '--' --out=<folder>
## Each good on three cart beds (1.1 x 0.9 m boards, a load 0.86 m deep): 12%, 45% and all of what the bed takes, in kg
## (cargo_bed_kg), the kilograms printed: <good>.png, and all of them: all.png
const GOODS := ["cookingoil", "copper", "brick", "timber", "peat", "tin", "ship-timber", "coal"]
const FILLS := [0.12, 0.45, 1.0]
const BED := Vector2(1.1, 0.9)
const DEPTH := 0.86
const ROW := 2.0
var out_dir := "user://cargo_amount_shots"
var cam: Camera3D
var views: Array = []
var f := 0


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var w := Node3D.new()
	root.add_child(w)
	var env := Environment.new()
	var sky := Sky.new()
	var ps := ProceduralSkyMaterial.new()
	ps.sky_top_color = Color(0.32, 0.45, 0.62)
	ps.sky_horizon_color = Color(0.7, 0.68, 0.64)
	ps.ground_horizon_color = Color(0.5, 0.47, 0.43)
	ps.ground_bottom_color = Color(0.25, 0.23, 0.2)
	sky.sky_material = ps
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	w.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	w.add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(40.0, 40.0)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.38, 0.33)
	gm.roughness = 0.95
	g.material_override = gm
	w.add_child(g)
	var bed_mat := StandardMaterial3D.new()
	bed_mat.albedo_color = Color(0.36, 0.25, 0.16)
	bed_mat.roughness = 0.85
	var cat := KratorItemCatalog.shared()
	for r in GOODS.size():
		for c in FILLS.size():
			var at := Vector3((float(c) - 1.0) * 1.5, 0.0, float(r) * ROW)
			var board := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(BED.x, 0.04, BED.y)
			board.mesh = bm
			board.material_override = bed_mat
			board.position = at + Vector3(0.0, 0.02, 0.0)
			w.add_child(board)
			var full_kg := cat.cargo_bed_kg(String(GOODS[r]), BED, 1, DEPTH)
			var kg := full_kg * float(FILLS[c])
			var n := cat.instantiate_cargo(String(GOODS[r]), kg, "", {"bed": BED, "height": DEPTH})
			print("%s: %.1f kg of a bed's %.1f kg, %d units" % [GOODS[r], kg, full_kg, int(n.get_meta("cargo_units", 0))])
			n.position = at + Vector3(0.0, 0.04, 0.0)
			w.add_child(n)
	cam = Camera3D.new()
	cam.fov = 40.0
	w.add_child(cam)
	cam.current = true
	for r in GOODS.size():
		var z := float(r) * ROW
		views.append([String(GOODS[r]), Vector3(0.6, 1.9, z + 2.6), Vector3(0.0, 0.25, z)])
	views.append(["all", Vector3(6.0, 7.0, -3.0), Vector3(0.0, 0.0, float(GOODS.size() - 1) * ROW * 0.5)])


func _process(_dt: float) -> bool:
	f += 1
	if views.is_empty():
		quit(0)
		return true
	var v: Array = views[0]
	if f == 1:
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
	if f == 10:
		var img := root.get_texture().get_image()
		var p := out_dir.path_join(String(v[0]) + ".png")
		img.save_png(p)
		print("shot ", p)
		views.pop_front()
		f = 0
	return false
