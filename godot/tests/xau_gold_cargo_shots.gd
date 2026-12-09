extends SceneTree
## Pictures of the gold cargo (godot/tools/trade_goods_t7.py; settlements/xanadu/GOLD-PROPS-SCOPE.md 8), drawn the way the
## game draws them, windowed:
##   <godot> --path godot --resolution 1200x750 -s res://tests/xau_gold_cargo_shots.gd -- --out=<folder>
## row          the five props by id (bar tray, sealed chest, concentrate sack, leaf crate, thread case) and the older placer
##              pouch and raw ore sack for comparison, a 1.75 m post for scale
## close_<id>   each alone, close, three-quarters front
## amounts      gold by amount on a cart bed (7 kg: seven bars on one tray; 80 kg: two full trays and eight bars) and 120 kg
##              of goldore as whole concentrate sacks
const PROPS := ["xau_bullion_bar_stack", "xau_bullion_chest_sealed", "xau_concentrate_sack_sealed", "xau_gold_leaf_packet_crate",
	"xau_gold_thread_spool_case", "placer_gold_pouch", "gold_ore_sack"]
var out_dir := "user://xau_gold_cargo_shots"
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
	cam = Camera3D.new()
	cam.fov = 38.0
	w.add_child(cam)
	cam.current = true
	var cat := KratorItemCatalog.shared()
	var x := 0.0
	var centres: Array = []
	for id: String in PROPS:
		var n := cat.instantiate_item_prop(id, 1.0, "xanadu")
		if n == null:
			push_error("no prop " + id)
			continue
		w.add_child(n)
		var bb := _aabb(n)
		n.position = Vector3(x - bb.position.x, 0.0, 0.0)
		centres.append([id, Vector3(x + bb.size.x * 0.5, bb.size.y * 0.45, 0.0), bb.size])
		print("%s  %.3f x %.3f x %.3f m" % [id, bb.size.x, bb.size.z, bb.size.y])
		x += bb.size.x + 0.22
	var post := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.16
	cm.height = 1.75
	post.mesh = cm
	post.position = Vector3(x + 0.2, 0.875, 0.0)
	w.add_child(post)
	var mid := Vector3(x * 0.5, 0.2, 0.0)
	views.append(["row", mid + Vector3(0.0, 1.5, 2.9), mid])
	for c: Array in centres:
		var sz: Vector3 = c[2]
		var d := maxf(0.75, 1.7 * maxf(sz.x, maxf(sz.y, sz.z)))
		views.append(["close_" + str(c[0]), (c[1] as Vector3) + Vector3(0.45, 0.55, 0.75).normalized() * d, c[1]])
	# amounts on a cart bed's floor (1.1 x 0.9 m), each on a plank to show the bed
	var amounts := [["gold", 7.0, -1.4], ["gold", 80.0, 0.0], ["goldore", 120.0, 1.4]]
	for a: Array in amounts:
		var bed := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.1, 0.04, 0.9)
		bed.mesh = bm
		bed.position = Vector3(float(a[2]), 0.02, 3.0)
		w.add_child(bed)
		var cargo := cat.instantiate_cargo(str(a[0]), float(a[1]), "xanadu", {"bed": Vector2(1.1, 0.9), "height": 0.5})
		cargo.position = Vector3(float(a[2]), 0.04, 3.0)
		w.add_child(cargo)
		print("%s %.0f kg: %d units, unit %.2f kg, overflow %.1f" % [a[0], a[1], int(cargo.get_meta("cargo_units", 0)), float(cargo.get_meta("cargo_unit_kg", 0.0)), float(cargo.get_meta("cargo_overflow_kg", 0.0))])
	views.append(["amounts", Vector3(0.0, 1.9, 5.4), Vector3(0.0, 0.1, 3.0)])
	views.append(["amounts_gold_close", Vector3(-1.0, 1.1, 4.3), Vector3(-1.0, 0.05, 2.9)])


func _aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var p: Node = m
		while p != n and p is Node3D:
			xf = (p as Node3D).transform * xf
			p = p.get_parent()
		var b: AABB = xf * m.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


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
