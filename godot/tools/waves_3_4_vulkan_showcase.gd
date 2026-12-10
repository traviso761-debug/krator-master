extends SceneTree
## Vulkan Forward+ grid showcase for Waves 3 & 4, Talovolci/Vrivolci, Glaziers,
## South Rim/Kraghoul and Extraplanar: stations, trailside setpiece kits, cargo, fauna.
## xvfb-run -a -s "-screen 0 1920x1200x24" godot --path godot --audio-driver Dummy \
##   --script res://tools/waves_3_4_vulkan_showcase.gd -- --out-dir=/abs/dir [--only=label]

var GROUPS := [
	{"label": "w34_1a_wave3_iziz_vassals_stations", "dirs": ["res://data/stations/iziz_vassals"], "part": 0},
	{"label": "w34_1b_wave3_iziz_vassals_stations", "dirs": ["res://data/stations/iziz_vassals"], "part": 1},
	{"label": "w34_2a_wave4_hykkousoi_scyvoi_stations", "dirs": ["res://data/stations/hykkousoi_scyvoi"], "part": 0},
	{"label": "w34_2b_wave4_hykkousoi_scyvoi_stations", "dirs": ["res://data/stations/hykkousoi_scyvoi"], "part": 1},
	{"label": "w34_3a_giants_stations", "dirs": ["res://data/stations/giants"], "part": 0},
	{"label": "w34_3b_glaziers_stations", "dirs": ["res://data/stations/glaziers"], "part": 0},
	{"label": "w34_4a_southrim_stations", "dirs": ["res://data/stations/south_rim"], "part": 0},
	{"label": "w34_4b_extraplanar_stations", "dirs": ["res://data/stations/extraplanar"], "part": 0},
	{"label": "w34_5a_setpieces_iziz_vassals", "kits": ["res://data/props/world/iziz_vassals_trailside_kit.glb"], "part": 0},
	{"label": "w34_5b_setpieces_hykkousoi_scyvoi", "kits": ["res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb"], "part": 0},
	{"label": "w34_5c_setpieces_hykkousoi_scyvoi", "kits": ["res://data/props/world/hykkousoi_scyvoi_trailside_kit.glb"], "part": 1},
	{"label": "w34_6a_setpieces_giants_glaziers", "kits": ["res://data/props/world/giants_glaziers_trailside_kit.glb"], "part": 0},
	{"label": "w34_6b_setpieces_giants_glaziers", "kits": ["res://data/props/world/giants_glaziers_trailside_kit.glb"], "part": 1},
	{"label": "w34_6c_setpieces_southrim_extraplanar", "kits": ["res://data/props/world/south_rim_extraplanar_trailside_kit.glb"], "part": 0},
	{"label": "w34_6d_setpieces_southrim_extraplanar", "kits": ["res://data/props/world/south_rim_extraplanar_trailside_kit.glb"], "part": 1},
	{"label": "w34_7a_cargo_and_salamander", "cargo": true, "part": 0},
	{"label": "w34_7b_cargo_and_salamander", "cargo": true, "part": 1},
]

var out_dir := ""
var only := ""
var stage: Node3D
var cam: Camera3D
var cur: Node3D
var gi := 0
var wait := 0


func _initialize() -> void:
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--out-dir="):
			out_dir = a.trim_prefix("--out-dir=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=")
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("user://w34_shots")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_size(Vector2i(1920, 1200))
	root.content_scale_size = Vector2i(1920, 1200)
	stage = Node3D.new()
	root.add_child(stage)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.20, 0.26, 0.38)
	psm.sky_horizon_color = Color(0.52, 0.50, 0.46)
	sky.sky_material = psm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.11, 0.12, 0.15)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	we.environment = env
	stage.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, 36.0, 0.0)
	key.light_energy = 1.9
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 200.0
	stage.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-22.0, -140.0, 0.0)
	rim.light_color = Color(0.78, 0.88, 1.0)
	rim.light_energy = 0.8
	stage.add_child(rim)
	var fl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400.0, 400.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.30, 0.29, 0.27)
	fm.roughness = 0.95
	pm.material = fm
	fl.mesh = pm
	fl.position.y = -0.005
	stage.add_child(fl)
	cam = Camera3D.new()
	cam.fov = 32.0
	cam.far = 1000.0
	cam.current = true
	stage.add_child(cam)


func _load_glb(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


func _strip_colliders(n: Node) -> void:
	for c in n.get_children():
		var nm := String(c.name).to_lower()
		if nm.ends_with("-convcolonly") or nm.contains("collider") or nm.ends_with("-colonly"):
			c.get_parent().remove_child(c)
			c.free()
		else:
			_strip_colliders(c)


func _aabb(n: Node3D) -> AABB:
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := -bmin
	var stack: Array = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			var mi := c as MeshInstance3D
			var ab := mi.mesh.get_aabb()
			var xf := mi.global_transform
			for i in 8:
				var p := xf * (ab.position + ab.size * Vector3(i & 1, (i >> 1) & 1, (i >> 2) & 1))
				bmin = bmin.min(p)
				bmax = bmax.max(p)
		for ch in c.get_children():
			stack.append(ch)
	return AABB(bmin, bmax - bmin)


func _items_for(g: Dictionary) -> Array:
	var items: Array = []
	for d in g.get("dirs", []):
		var files := DirAccess.get_files_at(d)
		files.sort()
		for f in files:
			if f.ends_with(".glb"):
				var n := _load_glb(d + "/" + f)
				if n != null:
					n.name = f.trim_suffix(".glb").trim_suffix("_rig")
					items.append(n)
	for k in g.get("kits", []):
		var kn := _load_glb(k)
		if kn == null:
			continue
		for c in kn.get_children():
			if c is Node3D:
				kn.remove_child(c)
				(c as Node3D).transform = Transform3D.IDENTITY
				items.append(c)
		kn.free()
	if g.get("cargo", false):
		var cdir := "res://data/props/trade"
		for f in ["dilihan_potash_salt_cask", "eidolon_sky_poppy_ampoule_crate", "glazier_leaded_moonglass_crate",
				"hykkousoi_murex_nacre_amphora_crate", "kraghoul_melinbru_and_obsidian_cask", "marr_rrom_puncheon_cask",
				"scyvoi_myrrh_and_felt_bale", "talovolci_scinropos_hawser_coil", "vrivolci_nitre_saltpeter_cask",
				"warden_mist_tea_and_saffron_pannier"]:
			var n := _load_glb(cdir + "/" + f + ".glb")
			if n != null:
				n.name = f
				items.append(n)
		var sal := _load_glb("res://data/vehicles/scyvoi_salamander_fauna_rigged.glb")
		if sal != null:
			sal.name = "scyvoi_salamander"
			items.append(sal)
	return items


var items: Array = []
var ii := 0
var sheet: Image
var tw := 0
var th := 0
var cols := 0


func _start_group(g: Dictionary) -> void:
	if cur != null:
		cur.free()
	cur = Node3D.new()
	stage.add_child(cur)
	var all_items := _items_for(g)
	var part := int(g.get("part", 0))
	items = []
	for j in all_items.size():
		if j >= part * 8 and j < part * 8 + 8:
			items.append(all_items[j])
		else:
			(all_items[j] as Node).free()
	for it in items:
		_strip_colliders(it)
	ii = 0
	var n := items.size()
	if n == 0:
		return
	cols = mini(n, int(ceil(sqrt(float(n) * 1.6))))
	var rows := int(ceil(float(n) / float(cols)))
	tw = 1920 / cols
	th = 1200 / rows
	sheet = Image.create(1920, 1200, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.11, 0.12, 0.15))
	print("=== %s items=%d grid=%dx%d" % [g["label"], n, cols, rows])


func _show_item(i: int) -> void:
	for c in cur.get_children():
		cur.remove_child(c)
	var it: Node3D = items[i]
	cur.add_child(it)
	it.position = Vector3.ZERO
	var ab := _aabb(it)
	it.position = Vector3(-ab.get_center().x, -ab.position.y, -ab.get_center().z)
	ab = _aabb(it)
	var ctr := ab.get_center()
	var aspect := float(tw) / float(th)
	var vp := Vector2(root.get_texture().get_size())
	var vf := tan(deg_to_rad(cam.fov * 0.5)) * 0.9
	if aspect > vp.x / vp.y:
		vf *= (vp.x / vp.y) / aspect
	var hf := vf * aspect
	var dir := Vector3(0.62, 0.52, 0.78).normalized()
	var right := Vector3.UP.cross(dir).normalized()
	var up := dir.cross(right).normalized()
	var dist := 0.5
	for k in 8:
		var q := ab.position + ab.size * Vector3(k & 1, (k >> 1) & 1, (k >> 2) & 1) - ctr
		dist = maxf(dist, q.dot(dir) + absf(q.dot(right)) / hf)
		dist = maxf(dist, q.dot(dir) + absf(q.dot(up)) / vf)
	cam.look_at_from_position(ctr + dir * dist, ctr, Vector3.UP)


func _process(_d: float) -> bool:
	if gi >= GROUPS.size():
		return true
	var g: Dictionary = GROUPS[gi]
	if only != "" and String(g["label"]) != only:
		gi += 1
		return false
	if wait == 0:
		if ii == 0:
			_start_group(g)
			if items.is_empty():
				print("skip empty ", g["label"])
				gi += 1
				return false
		if ii >= items.size():
			var p := out_dir.path_join(String(g["label"]) + ".png")
			sheet.save_png(p)
			print("saved ", p)
			for it in items:
				if is_instance_valid(it):
					if it.get_parent() != null:
						it.get_parent().remove_child(it)
					it.free()
			items = []
			ii = 0
			gi += 1
			return false
		_show_item(ii)
	wait += 1
	if wait >= 8:
		var img := root.get_texture().get_image()
		var W := img.get_width()
		var H := img.get_height()
		var cw := W
		var ch := H
		if float(tw) / float(th) < float(W) / float(H):
			cw = int(round(float(H) * float(tw) / float(th)))
		else:
			ch = int(round(float(W) * float(th) / float(tw)))
		img = img.get_region(Rect2i((W - cw) / 2, (H - ch) / 2, cw, ch))
		img.resize(tw, th, Image.INTERPOLATE_LANCZOS)
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		sheet.blit_rect(img, Rect2i(0, 0, tw, th), Vector2i((ii % cols) * tw, int(ii / cols) * th))
		print("  ", items[ii].name)
		ii += 1
		wait = 0
		if ii >= items.size():
			pass
	return false
