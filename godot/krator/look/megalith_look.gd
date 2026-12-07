extends SceneTree
## Scratch look-sheet for krator/kmegalith.gd (not part of any build): one render per numbered cell, through the generator's
## own build(). Run from the repo root, then compose the sheets:
##   python tools/harness.py lock --lane rtx -- <godot_console.exe> --path godot --script res://krator/look/megalith_look.gd '--' <out dir>
##   python godot/krator/look/compose.py <out dir>
## With --headless it only builds the cells and writes cells.json (a script check, no images).

const KMega := preload("res://krator/kmegalith.gd")
const W := 600
const H := 780

var out_dir := ""
var vp: SubViewport
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var base_mats := {}
var cells: Array = []
var night_now := false
var foot_at := Vector3.INF   # where the figure stands in a close view of the foot


func _flat(_x: float, _z: float) -> float:
	return 0.0


func _slope(x: float, z: float) -> float:
	return 0.28 * x + 0.10 * z


func _cell(section: String, title: String, rec: Dictionary, opt := {}) -> void:
	var c := {"section": section, "title": title, "rec": rec}
	c.merge(opt)
	c["n"] = cells.size() + 1
	cells.append(c)


func _plan() -> void:
	# A: every silhouette, three design seeds each (the same three seeds for every kind)
	for sil: String in KMega.SILHOUETTES:
		for seed_v: int in [11, 204, 3779]:
			_cell("kinds", sil, {"sil": sil, "design_seed": seed_v})
	# B: size (the generator clamps scale to 0.35..2.2); one fixed camera
	for sc: float in [0.35, 0.7, 1.0, 1.5, 2.2]:
		_cell("size", "scale %.2f" % sc, {"sil": "winged_totem", "design_seed": 204, "scale": sc}, {"frame": "size"})
	# C: state of ruin, on two kinds
	for pair: Array in [["spomenik_fin", 11], ["cast_pillar", 3779]]:
		for st: String in ["intact", "semi", "ruined", "buried"]:
			_cell("state", "%s %s" % [pair[0], st], {"sil": pair[0], "design_seed": pair[1], "state": st})
	# D: formations, flat and on a 29% side slope
	for slope: bool in [false, true]:
		for f: String in ["solo", "twins", "triplets", "circle"]:
			var rec := {"sil": "oculus_dish", "design_seed": 3, "formation": f}
			if f == "circle":
				rec["count"] = 7
				rec["radius"] = 19.0
			_cell("formation", f + (" on slope" if slope else ""), rec, {"slope": slope})
	# E: surface, close to the foot and the mid height
	for pair: Array in [["cast_pillar", 11, "pale"], ["gouged_chevron", 204, "dark"], ["kerf_grid", 11, "kerf"], ["organ_pipes", 3779, "pipes"]]:
		_cell("surface", "close %s" % pair[0], {"sil": pair[0], "design_seed": pair[1]}, {"near": true})
	# F: glow materials by night. "full" = activity_duty 0 and flicker 0 on a copy of the materials, so the still shows the
	# shader lit; the cycle itself is in section G
	for kind: String in ["flared_beacon", "stacked_core", "wafer_caged", "kerf_grid"]:
		for mode: Array in [["none", "intact", "random"], ["cyan", "intact", "random"], ["amber", "intact", "random"],
				["cyan", "semi", "random"], ["cyan", "intact", "lunar"]]:
			var label := "%s %s" % [kind, "inert" if mode[0] == "none" else mode[0]]
			if mode[1] == "semi":
				label += " ruined-flicker mat"
			if mode[2] == "lunar":
				label += " lunar 1.0"
			_cell("glow", label, {"sil": kind, "design_seed": 11, "glow": mode[0], "state": mode[1], "cycle": mode[2]},
				{"night": true, "full": true, "phase": 1.0})
	# G: the shader as shipped: lunar phase, then the random cycle at four moments
	for ph: float in [0.1, 0.5, 1.0]:
		_cell("cycle", "lunar phase %.1f" % ph, {"sil": "tuning_fork", "design_seed": 204, "glow": "cyan", "cycle": "lunar"},
			{"night": true, "phase": ph})
	for k in range(4):
		_cell("cycle", "as shipped, t+%d s" % (k * 12), {"sil": "tuning_fork", "design_seed": 204, "glow": "cyan"},
			{"night": true, "wait_s": 0.0 if k == 0 else 12.0})
	# H: body stone x metal. The seed is the first that rolls the pair (neither can be asked for in the record)
	for body: String in ["dark", "pale", "cast"]:
		for metal: String in ["mega_bronze", "mega_copper", "mega_iron", "mega_gold"]:
			var s := 1
			while true:
				var dna: Dictionary = KMega.design_dna(s, "winged_totem")
				if dna["body_style"] == body and dna["metal_style"] == metal:
					break
				s += 1
			_cell("material", "%s stone, %s" % [body, metal.trim_prefix("mega_")], {"sil": "winged_totem", "design_seed": s})
	# I: the two carved bodies (never with gold) on each dark metal and close to; then the relief's four tints
	for body: String in ["carved", "relief"]:
		for metal: String in ["mega_bronze", "mega_copper", "mega_iron"]:
			var s := 1
			while KMega.design_dna(s, "winged_totem")["body_style"] != body or KMega.design_dna(s, "winged_totem")["metal_style"] != metal:
				s += 1
			_cell("material", "%s stone, %s" % [body, metal.trim_prefix("mega_")], {"sil": "winged_totem", "design_seed": s})
		var c := 1
		while KMega.design_dna(c, "gouged_chevron")["body_style"] != body:
			c += 1
		_cell("material", "close %s" % body, {"sil": "gouged_chevron", "design_seed": c}, {"near": true})
	var r := 1
	while KMega.design_dna(r, "cast_pillar")["body_style"] != "relief" or KMega.design_dna(r, "cast_pillar")["metal_style"] != "mega_iron":
		r += 1
	for tint: String in KMega.RELIEF_TINT:
		_cell("material", "relief tinted %s" % tint, {"sil": "cast_pillar", "design_seed": r, "tint": tint})
	# J: black outlines, one seed and one camera, to judge the shapes apart
	for sil: String in KMega.SILHOUETTES:
		_cell("outline", sil, {"sil": sil, "design_seed": 3779}, {"outline": true, "frame": "outline"})
	# K, L: every kind broken: ruined, then semi
	for st: String in ["ruined", "semi"]:
		for sil: String in KMega.SILHOUETTES:
			_cell(st, "%s %s" % [sil, st], {"sil": sil, "design_seed": 3779, "state": st})
	# M: weathering, close to: the record's "wear" at none, the intact default and full
	for pair: Array in [["kerf_grid", 11], ["gouged_chevron", 204], ["organ_pipes", 3779], ["cast_pillar", 11]]:
		for wr: float in [0.0, 0.55, 1.0]:
			_cell("wear", "%s wear %.2f" % [pair[0], wr], {"sil": pair[0], "design_seed": pair[1], "wear": wr}, {"near": true})
	# N: the inlay: every pattern, then layouts, sizes and metals, on one face
	var face := {"sil": "kerf_grid", "design_seed": 11, "wear": 0.3, "inlay": "spirals", "inlay_size": 1.0,
		"inlay_layout": "full", "inlay_tone": "bronze"}
	for pair: Array in [["inlay", ["spirals", "rings", "fret", "traces", "chevrons", "tallies", "lozenges", "bare"]],
			["inlay_layout", ["registers", "panels"]], ["inlay_size", [0.65, 1.6]], ["inlay_tone", ["copper", "pewter"]]]:
		for value: Variant in pair[1]:
			var rec := face.duplicate()
			rec[pair[0]] = value
			_cell("inlay", "%s %s" % [str(pair[0]).trim_prefix("inlay_"), value], rec, {"near": true})
	for name: String in ["spirals", "rings", "fret", "traces", "chevrons", "tallies", "lozenges", "bare"]:
		var lit := face.duplicate()
		lit.merge({"inlay": name, "glow": "cyan"}, true)
		_cell("inlaynight", "lit %s" % name, lit, {"near": true, "night": true, "full": true, "phase": 1.0})
	# O: the foot, close to: on flat ground, then footings stepping down a slope (front downhill)
	for spec: Array in [["kerf_grid", 204, 1.0], ["cast_pillar", 3779, 1.0], ["gouged_chevron", 204, 1.0], ["kerf_grid", 204, 2.2]]:
		_cell("foot", "%s x%.1f" % [spec[0], spec[2]], {"sil": spec[0], "design_seed": spec[1], "scale": spec[2]}, {"foot_m": 40.0 if spec[2] < 2.0 else 62.0})
	for spec: Array in [["kerf_grid", 204, 1.0], ["cast_pillar", 3779, 1.4], ["gouged_chevron", 204, 1.0], ["labyrinth_cubes", 11, 1.0]]:
		_cell("foot", "%s on slope" % spec[0], {"sil": spec[0], "design_seed": spec[1], "scale": spec[2],
			"yaw": -PI * 0.5}, {"slope": true, "foot_m": 44.0, "az": -62.0})


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	out_dir = args[0] if args.size() > 0 else OS.get_user_data_dir()
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("cells"))
	_run.call_deferred()


func _run() -> void:
	var repo_root := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	KMega.build_materials(repo_root, base_mats)
	_plan()
	_stage()
	var headless := DisplayServer.get_name() == "headless"
	var meta: Array = []
	var first := true
	var args := OS.get_cmdline_user_args()
	var only: PackedStringArray = args[1].split(",") if args.size() > 1 else PackedStringArray()
	for c: Dictionary in cells:
		var holder := Node3D.new()
		vp.add_child(holder)
		var ground: Callable = _slope if bool(c.get("slope", false)) else _flat
		var mats := _mats_for(c)
		var node: Node3D = KMega.build(c["rec"], mats, holder, ground)
		var box := _bounds(node)
		var dna: Dictionary = KMega.design_dna(int(c["rec"]["design_seed"]), str(c["rec"]["sil"]))
		meta.append({"n": c["n"], "section": c["section"], "title": c["title"], "rec": c["rec"], "dna": dna,
			"height_m": snappedf(box.end.y, 0.1), "width_m": snappedf(maxf(box.size.x, box.size.z), 0.1)})
		if not headless and (only.is_empty() or only.has(c["section"])):
			var switched := night_now != bool(c.get("night", false))
			_set_night(bool(c.get("night", false)))
			holder.add_child(_ground_mesh(ground, box))
			foot_at = Vector3.INF
			if c.has("foot_m"):
				var off := float(c["rec"].get("scale", 1.0)) * 5.5 + 2.0
				foot_at = Basis(Vector3.UP, float(c["rec"].get("yaw", 0.0))) * Vector3(2.4, 0.0, off + (3.0 if bool(c.get("slope", false)) else 0.0))
			holder.add_child(_figure(ground, box))
			_aim(c, box)
			var wait_s := float(c.get("wait_s", 0.0))
			if wait_s > 0.0:
				await create_timer(wait_s).timeout
			# the sky's ambient light takes a while to follow a day/night switch
			for i in range(60 if first or switched else 5):
				await RenderingServer.frame_post_draw
			first = false
			vp.get_texture().get_image().save_png(out_dir.path_join("cells/%03d.png" % int(c["n"])))
			print("cell %d/%d %s" % [c["n"], cells.size(), c["title"]])
		holder.free()
	var f := FileAccess.open(out_dir.path_join("cells.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(meta, " "))
	f.close()
	print("done: %d cells" % cells.size())
	quit()


func _mats_for(c: Dictionary) -> Dictionary:
	if bool(c.get("outline", false)):
		var black := StandardMaterial3D.new()
		black.albedo_color = Color.BLACK
		black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var flat := {}
		for k: String in base_mats.keys():
			flat[k] = black
		return flat
	if not bool(c.get("night", false)):
		return base_mats
	var out := base_mats.duplicate()
	for k: String in out.keys():
		if out[k] is ShaderMaterial:
			var sm := (out[k] as ShaderMaterial).duplicate() as ShaderMaterial
			if bool(c.get("full", false)):
				sm.set_shader_parameter("activity_duty", 0.0)
				sm.set_shader_parameter("flicker_amt", 0.0)
			sm.set_shader_parameter("lunar_phase", float(c.get("phase", 0.65)))
			out[k] = sm
	return out


func _stage() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(W, H)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 400.0
	vp.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 30.0
	cam.far = 2000.0
	vp.add_child(cam)
	cam.current = true
	_set_night(false)


func _set_night(night: bool) -> void:
	night_now = night
	sun.rotation_degrees = Vector3(-38.0, -22.0, 0.0)
	sun.light_energy = 0.45 if night else 1.5
	sun.light_color = Color(0.55, 0.66, 0.95) if night else Color(1.0, 0.95, 0.86)
	sky_mat.sky_top_color = Color(0.040, 0.060, 0.130) if night else Color(0.30, 0.47, 0.70)
	sky_mat.sky_horizon_color = Color(0.130, 0.170, 0.280) if night else Color(0.70, 0.74, 0.78)
	sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
	sky_mat.ground_bottom_color = Color(0.01, 0.01, 0.012) if night else Color(0.22, 0.19, 0.15)
	env.ambient_light_energy = 1.0


func _bounds(node: Node3D) -> AABB:
	var out := AABB()
	var got := false
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		if n is MeshInstance3D:
			var b: AABB = (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
			out = b if not got else out.merge(b)
			got = true
	return out


func _ground_mesh(ground: Callable, box: AABB) -> MeshInstance3D:
	var half := maxf(260.0, maxf(box.size.x, box.size.z) * 4.0)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 40
	var step := half * 2.0 / float(seg)
	for i in range(seg):
		for j in range(seg):
			var x0 := -half + step * i
			var z0 := -half + step * j
			var q: Array = []
			for p: Vector2 in [Vector2(x0, z0), Vector2(x0 + step, z0), Vector2(x0 + step, z0 + step), Vector2(x0, z0 + step)]:
				q.append(Vector3(p.x, float(ground.call(p.x, p.y)), p.y))
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[k])
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.30, 0.27, 0.19)
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	return mi


## a 1.8 m person for scale, in front of the left edge
func _figure(ground: Callable, box: AABB) -> Node3D:
	var n := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.16, 0.08)
	var body := CapsuleMesh.new()
	body.radius = 0.24
	body.height = 1.5
	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.34
	for pair: Array in [[body, 0.75], [head, 1.63]]:
		var mi := MeshInstance3D.new()
		mi.mesh = pair[0]
		mi.material_override = m
		mi.position.y = pair[1]
		n.add_child(mi)
	var x := box.position.x - 0.6
	var z := box.end.z + 0.6
	if foot_at != Vector3.INF:
		x = foot_at.x
		z = foot_at.z
	n.position = Vector3(x, float(ground.call(x, z)), z)
	return n


func _aim(c: Dictionary, box: AABB) -> void:
	var b := box
	var low := maxf(b.position.y, -1.0)
	if bool(c.get("slope", false)):
		low = b.position.y
	b.size.y = b.end.y - low
	b.position.y = low
	var fig := Vector3(b.position.x - 1.0, 0.0, b.end.z + 0.8)
	b = b.expand(fig)
	if str(c.get("frame", "")) == "size":
		b = AABB(Vector3(-20.0, -0.5, -7.0), Vector3(40.0, 40.0, 14.0))
		var s := float(c["rec"].get("scale", 1.0))
		if s <= 0.0:
			b.size.y = 40.0
	var outline := str(c.get("frame", "")) == "outline"
	if outline:
		b = AABB(Vector3(-15.0, -0.5, -3.0), Vector3(30.0, 36.0, 6.0))
	var az := deg_to_rad(float(c.get("az", 0.0 if outline else 28.0)))
	var el := deg_to_rad(42.0 if str(c["rec"].get("formation", "")) == "circle" else (24.0 if bool(c.get("slope", false)) else 9.0))
	var dir := Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el))
	var centre := b.get_center()
	var basis := Basis.looking_at(-dir, Vector3.UP)
	var tv := tan(deg_to_rad(cam.fov * 0.5))
	var th := tv * float(W) / float(H)
	var dist := 4.0
	for i in range(8):
		var rel := b.get_endpoint(i) - centre
		var rx := absf(rel.dot(basis.x))
		var ry := absf(rel.dot(basis.y))
		var rz := rel.dot(basis.z)
		dist = maxf(dist, rz + maxf(rx / th, ry / tv))
	dist *= 1.08
	if bool(c.get("near", false)):
		centre = Vector3(0.0, 4.2, 0.0)
		dist = 17.0
	if c.has("foot_m"):
		dist = float(c["foot_m"])
		centre = Vector3(0.0, dist * 0.14 - (2.5 if bool(c.get("slope", false)) else 0.0), 0.0)
	cam.global_transform = Transform3D(basis, centre + dir * dist)
