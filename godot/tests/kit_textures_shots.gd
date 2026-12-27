extends SceneTree
## Before and after pictures of the kits' texture wiring (tests/kit_textures_test.gd says what changed).
##   godot --path godot --script res://tests/kit_textures_shots.gd -- --out=<dir> [--hyd=yeti,coyote] [--fam=pylon:iron,jimjam:gold]
## --hyd: kits as the region scripts load them (the hydrator). --fam: kit:family, the pieces of a town kit with most of
## that family. --close=kit:family@piece#variant: that piece at its true size, seen from 5 m off its largest outward face of the family. --hall=qiblai,erewhon,gihon,bay: the temple halls (xanadu/xa_interior_builder.gd) with that town's cfg.
## --plant=bush,twigs,hazeblossom,braidcloud (KLPLANT). --tea: the estate's hedge block. Each writes <name>-before.png (KRATOR_TEXWIRE=0) and <name>-after.png, three pieces side by side.

const Hyd := preload("res://krator/kit_pbr_hydrator.gd")
const LP := preload("res://krator/lplant/lplant.gd")
const LPLib := preload("res://krator/lplant/lplant_lib.gd")
const LPXa := preload("res://krator/lplant/lplant_xanadu.gd")

var out := ""
var jobs: Array = []
var cam: Camera3D
var stage: Node3D
var wait := 0
var cur: Array = []


func _initialize() -> void:
	root.size = Vector2i(1500, 760)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--hyd="):
			for k in a.substr(6).split(",", false):
				jobs.append_array([["hyd", k, "", "0"], ["hyd", k, "", "1"]])
		elif a.begins_with("--hall=") or a.begins_with("--plant=") or a in ["--tea", "--dress"]:
			var mode := a.trim_prefix("--").get_slice("=", 0)
			for k in (a.get_slice("=", 1) if a.contains("=") else "row").split(",", false):
				jobs.append_array([[mode, k, "", "0"], [mode, k, "", "1"]])
		elif a.begins_with("--fam=") or a.begins_with("--close="):
			var fm := a.trim_prefix("--").get_slice("=", 0)
			for k in a.get_slice("=", 1).split(",", false):
				var kf := k.split(":", true, 1)
				jobs.append_array([[fm, kf[0], kf[1], "0"], [fm, kf[0], kf[1], "1"]])
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.56, 0.64, 0.72)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.70, 0.76, 0.86)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ssao_enabled = true
	we.environment = e
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 38, 0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.87)
	sun.shadow_enabled = true
	root.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 32
	root.add_child(cam)
	cam.make_current()


func _process(_d: float) -> bool:
	if wait > 0:
		wait -= 1
		if wait == 0:
			var f := "%s/%s%s-%s.png" % [out, str(cur[0]) + "-" + str(cur[1]), "-" + str(cur[2]).get_slice("@", 0).replace(":", "_") if cur[2] != "" else "", "after" if cur[3] == "1" else "before"]
			root.get_texture().get_image().save_png(f)
			print("SHOT ", f, "  vram ", int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0), " MB textures")
		return false
	if jobs.is_empty():
		quit(0)
		return true
	cur = jobs.pop_front()
	OS.set_environment("KRATOR_TEXWIRE", str(cur[3]))
	if stage != null:
		stage.free()
	KratorKmat.clear_shared_maps()
	stage = Node3D.new()
	root.add_child(stage)
	if cur[0] in ["hall", "plant", "tea", "dress"]:
		call("_" + str(cur[0]), str(cur[1]), str(cur[3]) == "1")
		wait = 12
		return false
	if cur[0] == "close":
		_close(cur[1], cur[2].get_slice("@", 0), cur[2].get_slice("@", 1))
		wait = 12
		return false
	var nodes: Array = _hyd(cur[1]) if cur[0] == "hyd" else _fam(cur[1], cur[2])
	var x := 0.0
	var h := 1.0
	for n: Node3D in nodes:
		stage.add_child(n)
		var bb := _box(n, Transform3D.IDENTITY)
		var k := 10.0 / maxf(bb.size.length(), 0.1)   # the same size in the picture, whatever the piece
		n.scale = Vector3.ONE * k
		n.position = Vector3(x + 0.0, 0.0, 0.0) - bb.get_center() * k
		x += 9.0
	cam.fov = 32
	cam.position = Vector3(x * 0.5 - 4.5, 3.6, 21.0)
	cam.look_at(Vector3(x * 0.5 - 4.5, -0.2, 0.0))
	wait = 12
	return false


func _box(n: Node, xf: Transform3D) -> AABB:
	var bb := AABB()
	var first := true
	var st: Array = [[n, Transform3D.IDENTITY]]
	while not st.is_empty():
		var p: Array = st.pop_back()
		var t: Transform3D = p[1]
		if p[0] is Node3D and p[0] != n:
			t = t * (p[0] as Node3D).transform
		if p[0] is MeshInstance3D and (p[0] as MeshInstance3D).mesh != null:
			var b := t * (p[0] as MeshInstance3D).mesh.get_aabb()
			bb = b if first else bb.merge(b)
			first = false
		for c in (p[0] as Node).get_children():
			st.append([c, t])
	return bb


func _pick(kit: String, fam: String) -> Array:
	var protos: Dictionary = KData.read_json("res://data/kits/%s.glb.json" % kit)["prototypes"]
	var rows: Array = []
	for p: String in protos:
		var tot := 0
		var hit := 0
		var fams := {}
		for s: Dictionary in protos[p].get("surfaces", []):
			var t := int(s.get("tris", 0))
			tot += t
			fams[str(s.get("fam", ""))] = true
			if str(s.get("fam", "")) == fam:
				hit += t
		if fam == "":
			if tot > 800 and tot < 60000:
				rows.append([float(fams.size()) + minf(tot / 60000.0, 0.9), p])
		elif hit > 60:
			rows.append([float(hit) / float(maxi(tot, 1)) * log(float(hit)), p])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var got: Array = []
	var bases := {}
	for r: Array in rows:
		var b := str(r[1]).split("#")[0]
		if not bases.has(b):
			bases[b] = true
			got.append(r[1])
		if got.size() == 3:
			break
	return got


func _hyd(kit: String) -> Array:
	var cache := {}
	var protos := Hyd.load_hydrated_kit(kit, Hyd.repo_root(), func(p: String, _r: String) -> Texture2D: return Hyd.load_tex_cached(p, cache), {})
	var res: Array = []
	for p in _pick(kit, ""):
		if protos.has(p):
			res.append((protos[p] as Node3D).duplicate())
	Hyd.free_kit_dict(protos)
	print("PICKED ", kit, " ", _pick(kit, ""))
	return res


func _fam(kit: String, fam: String) -> Array:
	var city := KratorMultikitCity.new(ProjectSettings.globalize_path("res://data/kits"), Hyd.repo_root())
	var want := _pick(kit, fam)
	print("PICKED ", kit, ":", fam, " ", want)
	for p in want:
		city.only_protos["%s:%s" % [kit, p]] = true
	city.ensure_kit(kit)
	var res: Array = []
	for p in want:
		if not city.protos.has("%s:%s" % [kit, p]):
			continue
		var am := ArrayMesh.new()
		for s: Dictionary in (city.protos["%s:%s" % [kit, p]] as Dictionary)["surfaces"]:
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s["arrays"])
			am.surface_set_material(am.get_surface_count() - 1, s["material"])
		var hold := Node3D.new()
		var mi := MeshInstance3D.new()
		mi.mesh = am
		hold.add_child(mi)
		res.append(hold)
	return res


const HALLS := {
	"qiblai": {"w": 22.0, "d": 16.0, "h": 6.8, "cols_x": 5, "dado_mat": "temple_tile_crimson", "was": "teal_tile", "carpet_mat": "crimson_carpet", "mural_mat": "temple_mural",
		"painting": "patterns/xanadu/damsel-mural", "saf_tint": Color(0.62, 0.25, 0.21)},
	"erewhon": {"w": 16.0, "d": 14.0, "h": 6.2, "dado_mat": "yeseria_trim", "was": "yeseria_trim", "carpet_mat": "crimson_carpet", "mural_mat": "temple_mural",
		"pillar_wrap": "patterns/xanadu/column-diaper"},
	"gihon": {"w": 22.0, "d": 16.0, "h": 6.4, "cols_x": 5, "dado_mat": "temple_tile_turquoise", "was": "teal_tile", "carpet_mat": "crimson_carpet", "mural_mat": "temple_mural"},
	"bay": {"w": 14.0, "d": 12.0, "h": 5.6, "dado_mat": "wave_mosaic", "was": "teal_tile", "mural_mat": "dream_mural", "soffit_mat": "ganch_plaster"},
}


## a hall as its town asks for it (the settings that changed on 2026-12-23), seen from its open side
func _hall(k: String, after: bool) -> void:
	var c := (HALLS[k] as Dictionary).duplicate()
	c["name"] = k
	c["wall_mat"] = "ganch_plaster"
	c["beam_mat"] = "carved_wood"
	c["soffit_mat"] = str(c.get("soffit_mat", "temple_coffer")) if after else "ganch_plaster"
	if not after:
		c["dado_mat"] = c["was"]
	(load("res://xanadu/xa_interior_builder.gd") as Script).call("build_hall", stage, null, c, (load("res://xanadu/xa_pbr_materials.gd") as Script).call("get_palette"))
	var l := OmniLight3D.new()
	l.position = Vector3(0, 3.6, 3.0)
	l.omni_range = 22.0
	l.light_energy = 3.0
	stage.add_child(l)
	cam.position = Vector3(3.4, 1.7, float(c["d"]) * 0.5 + 3.0)
	cam.look_at(Vector3(-1.2, 2.7, -float(c["d"]) * 0.5))
	cam.fov = 62


func _plant(k: String, after: bool) -> void:
	var pr: Dictionary = LPXa.preset(k) if k in ["hazeblossom", "braidcloud"] else LPLib.preset(k)
	if not after:   # the card and tint the preset had
		pr["leaf"] = "card.blossom" if k in ["hazeblossom", "braidcloud"] else "card.orchard.small"
		pr.erase("scatter")
		pr["tint"] = Color(0.36, 0.52, 0.24)
		if k in ["hazeblossom", "braidcloud"]:
			pr["leaf_cell_list"] = [0, 1, 2, 3, 4, 5]
			var S: Dictionary = LPXa.SPECIES[k]
			var sh: Dictionary = pr["shader"]
			sh["leaf_tint"] = LPXa._tint("card.blossom", S["leaf"], 0.10, 3.5)
			sh["leaf_alpha_scissors_threshold"] = 0.82
	var res: Dictionary = LP.new(pr).build(LPLib.variant_seed(7, k, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = (res["meshes"] as Array)[0]
	var bb := mi.mesh.get_aabb()
	mi.material_override = LPLib.material(pr, bb.get_center(), bb.size.length() * 0.35)
	stage.add_child(mi)
	var sz := bb.size.length()
	cam.fov = 32
	cam.position = bb.get_center() + Vector3(0.35, 0.05, 1.0).normalized() * sz * 1.15
	cam.look_at(bb.get_center())


func _tea(_k: String, _after: bool) -> void:
	var est: Object = (load("res://xanadu/xa_viridian_estate.gd") as Script).new()
	est.set("repo_root", Hyd.repo_root())
	var mat: Material = est.call("_tea_mat")
	for r in range(3):
		for i in range(5):
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.95, 0.85, 1.7)
			mi.mesh = bm
			mi.material_override = mat
			mi.position = Vector3(1.7 * r, 0.4, -1.6 * i)
			stage.add_child(mi)
	cam.fov = 40
	cam.position = Vector3(-1.6, 1.9, 3.0)
	cam.look_at(Vector3(2.0, 0.2, -2.5))
	if est is Node:
		(est as Node).free()


## flat colours given a library set (KTexWire.dress): colour, metal, roughness, set, metres a tile
const DRESSED := [[Color(0.36, 0.27, 0.19), 0.0, 0.86, "wood.weathered_brown_planks", 2.0], [Color(0.52, 0.48, 0.41), 0.0, 0.88, "stone.cut", 2.0],
	[Color(0.30, 0.28, 0.26), 0.0, 0.95, "ground.ballast.rail", 1.2], [Color(0.28, 0.14, 0.09), 0.0, 0.55, "wood.timber", 1.4],
	[Color(0.76, 0.58, 0.24), 0.85, 0.26, "metal.brass.burnished", 0.6], [Color(0.76, 0.44, 0.10), 0.0, 0.9, "cloth.wool", 1.0],
	[Color(0.86, 0.68, 0.22), 0.88, 0.24, "metal.gold.sheet.beaten", 1.2], [Color(0.80, 0.81, 0.79), 0.0, 0.88, "plaster.white_stucco_02", 2.4],
	[Color(0.58, 0.49, 0.36), 0.0, 0.94, "ground.gravelly_sand", 2.0], [Color(0.48, 0.12, 0.10), 0.0, 0.55, "wood.timber", 1.2]]


func _dress(_k: String, _after: bool) -> void:
	for i in DRESSED.size():
		var r: Array = DRESSED[i]
		var m := StandardMaterial3D.new()
		m.albedo_color = r[0]
		m.metallic = r[1]
		m.roughness = r[2]
		(load("res://krator/ktex_wire.gd") as Script).call("dress", m, r[3], r[4])
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.8, 1.8, 1.8)
		mi.mesh = bm
		mi.material_override = m
		mi.position = Vector3(2.4 * float(i % 5), 2.3 * float(1 - int(i / 5.0)), 0.0)
		mi.rotation.y = 0.4
		stage.add_child(mi)
	cam.fov = 32
	cam.position = Vector3(4.8, 2.4, 11.5)
	cam.look_at(Vector3(4.8, 1.1, 0.0))


func _close(kit: String, fam: String, piece: String) -> void:
	var city := KratorMultikitCity.new(ProjectSettings.globalize_path("res://data/kits"), Hyd.repo_root())
	city.only_protos["%s:%s" % [kit, piece]] = true
	city.ensure_kit(kit)
	var am := ArrayMesh.new()
	var best := 0.0
	var at := Vector3.ZERO
	var nrm := Vector3.BACK
	var surfs: Array = (city.protos["%s:%s" % [kit, piece]] as Dictionary)["surfaces"]
	for s: Dictionary in surfs:
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s["arrays"])
		am.surface_set_material(am.get_surface_count() - 1, s["material"])
	var mid := am.get_aabb().get_center()
	for s: Dictionary in surfs:
		if str(s["fam"]) != fam:
			continue
		var v: PackedVector3Array = s["arrays"][Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = s["arrays"][Mesh.ARRAY_NORMAL]
		var ix: PackedInt32Array = s["arrays"][Mesh.ARRAY_INDEX] if s["arrays"][Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(v.size()))
		for i in range(0, ix.size() - 2, 3):
			var c := (v[ix[i]] + v[ix[i + 1]] + v[ix[i + 2]]) / 3.0
			var m := n[ix[i]]
			var a := (v[ix[i + 1]] - v[ix[i]]).cross(v[ix[i + 2]] - v[ix[i]]).length() * maxf(m.dot((c - mid).normalized()), 0.05)
			if m.y > -0.3 and a > best:
				best = a
				at = c
				nrm = m
	var mi := MeshInstance3D.new()
	mi.mesh = am
	stage.add_child(mi)
	cam.fov = 45
	cam.position = at + (nrm + Vector3(0.35, 0.25, 0.2)).normalized() * 5.0
	cam.look_at(at, Vector3.UP if absf(nrm.y) < 0.95 else Vector3.FORWARD)
