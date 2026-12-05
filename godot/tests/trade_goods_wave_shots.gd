extends SceneTree
## Pictures of the trade goods wave (godot/tools/build_trade_goods_wave.py), drawn the way the game draws them: each by
## its good's id through KratorItemCatalog (CANONICAL_TRADE_GOOD_MAP), windowed on Vulkan, from the repo root:
##   $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900
##       --script res://tests/trade_goods_wave_shots.gd '--' --out=<folder>
## row_a, row_b   the wave's goods in two rows of seven, three-quarters front, a 1.75 m post at the row's end for scale
## oils           cooking oil and petroleum side by side: the jar crate and the naphtha drum
## close_<n>      each good alone, close, three-quarters front
const ROW_A := ["cookingoil", "ship-timber", "coal", "fireclay", "alkali", "timber", "peat"]
const ROW_B := ["copper", "zinc", "gunpowder", "silica-sand", "clay", "brick", "tin"]
const STEP := 0.85
var out_dir := "user://trade_goods_wave_shots"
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
	sun.rotation_degrees = Vector3(-46.0, -30.0, 0.0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 20.0
	w.add_child(sun)
	# a packed-earth yard
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 30.0)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	var gt := KProcMesh.tex("ground.floor.packed", "albedo")
	gm.albedo_color = Color(0.8, 0.78, 0.74) if gt != null else Color(0.42, 0.38, 0.33)
	if gt != null:
		gm.albedo_texture = gt
		gm.uv1_triplanar = true
		gm.uv1_world_triplanar = true
		gm.uv1_scale = Vector3.ONE / 2.0
	gm.roughness = 0.95
	g.material_override = gm
	w.add_child(g)
	var cat := KratorItemCatalog.shared()
	var rows := [ROW_A, ROW_B]
	for r in rows.size():
		var row: Array = rows[r]
		for k in row.size():
			var n := cat.instantiate_good(String(row[k]))
			if n == null:
				push_error("no prop for " + String(row[k]))
				continue
			n.position = Vector3((float(k) - 3.0) * STEP, 0.0, float(r) * 3.0)
			w.add_child(n)
	# the oils, side by side, apart from the rows
	for pair: Array in [["cookingoil", -0.35], ["petroleum", 0.35]]:
		var o := cat.instantiate_good(String(pair[0]))
		if o != null:
			o.position = Vector3(float(pair[1]), 0.0, -4.0)
			w.add_child(o)
	for zr: float in [0.0, 3.0]:
		var post := MeshInstance3D.new()
		var cm := CapsuleMesh.new()
		cm.radius = 0.16
		cm.height = 1.75
		post.mesh = cm
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = Color(0.45, 0.4, 0.36)
		post.material_override = pmat
		post.position = Vector3(3.6 * STEP, 0.875, zr)
		w.add_child(post)
	cam = Camera3D.new()
	cam.fov = 38.0
	w.add_child(cam)
	cam.current = true
	views = [
		["row_a", Vector3(-1.2, 1.7, 1.9), Vector3(0.2, 0.2, 0.0)],
		["row_b", Vector3(-1.2, 1.7, 3.0 + 1.9), Vector3(0.2, 0.2, 3.0)],
		["oils", Vector3(0.9, 0.75, -2.7), Vector3(0.0, 0.2, -4.0)],
	]
	var all := ROW_A + ROW_B
	for i in all.size():
		var r2 := 0 if i < ROW_A.size() else 1
		var k2 := i if i < ROW_A.size() else i - ROW_A.size()
		var at := Vector3((float(k2) - 3.0) * STEP, 0.17, float(r2) * 3.0)
		views.append(["close_%02d_%s" % [i + 1, String(all[i])], at + Vector3(0.55, 0.55, 0.85), at])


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
