extends RefCounted
## Painted Highlands Terrestrial, Avian & Superbloom Pollinator Fauna (`godot/paintedhighlands/ph_fauna.gd`).
##
## Implements all 7 100%-terrestrial Painted Highlands species (`0` hexapods, `0` bioluminescence):
##   1. `swift_pronghorn`        — Fleet tan-and-cream highland pronghorn antelope herds (`stripes`, `bloom`)
##   2. `badland_bighorn`        — Heavy curved-horn mountain sheep on `canyon` & `cliff` ledges
##   3. `carrion_condor`         — 3.0 m-wingspan dark thermal scavenger soaring over scarps & gorges
##   4. `badland_cougar`         — Tawny Danxia-fin ambush felid
##   5. `plateau_marmot`         — Talus-bench alarm whistler
##   6. `shaggy_highland_cattle` — Domesticated red-coated Painted Men stock near maloca yards
##   7. `superbloom_pollinator`  — Painted-lady butterfly & giant-honeybee bloom swarms (`u_bloom > 0.30`)

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")

const SPECIES_INFO: Dictionary = {
	"swift_pronghorn": {"family": "grazer", "box": [0.58, 1.32, 1.56]},
	"badland_bighorn": {"family": "grazer", "box": [0.68, 1.38, 1.64]},
	"carrion_condor": {"family": "cat", "box": [3.00, 0.58, 1.28]},
	"badland_cougar": {"family": "cat", "box": [0.56, 0.92, 1.88]},
	"plateau_marmot": {"family": "grazer", "box": [0.34, 0.36, 0.68]},
	"shaggy_highland_cattle": {"family": "grazer", "box": [0.95, 1.48, 2.25]},
	"superbloom_pollinator": {"family": "crab", "box": [0.26, 0.14, 0.22]},
}

var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _pollinator_nodes: Array[Node3D] = []
var _clock: float = 0.0
var _bloom_level: float = 0.85
var species_counts: Dictionary = {}


func clear_all() -> void:
	_actors.clear()
	_pollinator_nodes.clear()
	species_counts.clear()


func ensure_materials(repo_root: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	_mats["fur_tan"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.76, 0.56, 0.34), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fur_bighorn"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.56, 0.48, 0.40), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), true)
	_mats["fur_cougar"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.72, 0.54, 0.36), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), true)
	_mats["fur_cattle"] = OhSereneFauna.make_pbr(lib + "fur.yak", tex_fn, Color(0.58, 0.26, 0.16), 0.88, 0.0, Vector3(1.5, 1.5, 1.5), true)
	_mats["feather_dark"] = OhSereneFauna.make_pbr(lib + "wool.fleece.soft", tex_fn, Color(0.20, 0.19, 0.21), 0.82, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["horn"] = OhSereneFauna.make_pbr(lib + "bone.horn", tex_fn, Color(0.76, 0.70, 0.58), 0.70, 0.0, Vector3(2.2, 2.2, 2.2), true)
	_mats["wing_pollinator"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tex_fn, Color(0.88, 0.50, 0.20), 0.72, 0.0, Vector3(3.0, 3.0, 3.0), false)

	for mk: String in _mats.keys():
		var sm := _mats[mk] as StandardMaterial3D
		if sm != null:
			sm.vertex_color_use_as_albedo = true
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			sm.metallic_specular = 0.12

	var eye_m := StandardMaterial3D.new()
	eye_m.albedo_color = Color(0.12, 0.09, 0.06)
	eye_m.roughness = 0.22
	eye_m.metallic_specular = 0.32
	eye_m.emission_enabled = false
	eye_m.clearcoat_enabled = false
	_mats["eye_dark"] = eye_m


func set_bloom_level(b: float) -> void:
	_bloom_level = clampf(b, 0.0, 1.0)
	var vis := _bloom_level > 0.28
	for pn: Node3D in _pollinator_nodes:
		if is_instance_valid(pn):
			pn.visible = vis


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	for act: Dictionary in _actors:
		var node := act["node"] as Node3D
		if node == null or not is_instance_valid(node):
			continue
		var kind := str(act["kind"])
		var ph := float(act["phase"])
		var home: Vector3 = act["home"]
		if kind == "carrion_condor":
			var ang := _clock * 0.24 + ph
			var rad := float(act["radius"])
			var cx := home.x + cos(ang) * rad
			var cz := home.z + sin(ang) * rad
			var gy := float(sampler.call("terrain_h", cx, cz)) if sampler != null else home.y
			node.position = Vector3(cx, maxf(home.y, gy + float(act["alt"])) + 1.1 * sin(_clock * 0.7 + ph), cz)
			node.rotation = Vector3(0.0, atan2(-sin(ang), cos(ang)), -0.18)
		elif kind == "superbloom_pollinator":
			if not node.visible:
				continue
			var ang_p := _clock * 1.9 + ph
			node.position = home + Vector3(cos(ang_p) * 1.6, 0.25 + 0.18 * sin(_clock * 4.2 + ph), sin(ang_p * 1.3) * 1.6)
			node.rotation.y = atan2(-sin(ang_p), cos(ang_p))


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "PaintedHighlandsFauna"
	parent.add_child(grp)
	var rng := KRand.Stream.new(0x5048464E + station_id.hash())

	# 1. Swift Pronghorn herds on `stripes` & `bloom`
	if station_id in ["stripes", "bloom"]:
		var herd_pts := [Vector2(-12.0, -34.0), Vector2(-6.0, -28.0), Vector2(4.0, -32.0), Vector2(22.0, 14.0), Vector2(28.0, 20.0)]
		for hp: Vector2 in herd_pts:
			var py := float(sampler.call("terrain_h", hp.x, hp.y))
			if float(sampler.call("water_h", hp.x, hp.y)) > py - 0.15:
				continue
			var pr := _build_quadruped("swift_pronghorn", 0.94 + 0.14 * rng.next())
			pr.position = Vector3(hp.x, py - 0.02, hp.y)
			pr.rotation.y = rng.next() * TAU
			grp.add_child(pr)
			_reg("swift_pronghorn", pr, pr.position, rng.next() * TAU, {})

	# 2. Badland Bighorn sheep on `canyon`, `cliff`, & `stripes` hogback
	var bh_pts: Array = []
	if station_id == "canyon":
		bh_pts = [Vector2(-24.0, -98.0), Vector2(-16.0, -101.0), Vector2(18.0, 102.0)]
	elif station_id == "cliff":
		bh_pts = [Vector2(-44.0, -52.0), Vector2(-36.0, -50.0), Vector2(54.0, 56.0)]
	else:
		bh_pts = [Vector2(-46.0, -12.0), Vector2(-42.0, -4.0)]
	for bp: Vector2 in bh_pts:
		var by := float(sampler.call("terrain_h", bp.x, bp.y))
		var bh := _build_quadruped("badland_bighorn", 0.96 + 0.14 * rng.next())
		bh.position = Vector3(bp.x, by - 0.02, bp.y)
		bh.rotation.y = rng.next() * TAU
		grp.add_child(bh)
		_reg("badland_bighorn", bh, bh.position, rng.next() * TAU, {})

	# 3. Badland Cougar stalking fin/ledge shadow + Plateau Marmots on talus
	var cg_pt := Vector2(-28.0, 26.0) if station_id != "canyon" else Vector2(-46.0, -94.0)
	var cgy := float(sampler.call("terrain_h", cg_pt.x, cg_pt.y))
	var cg := _build_quadruped("badland_cougar", 1.0)
	cg.position = Vector3(cg_pt.x, cgy - 0.02, cg_pt.y)
	cg.rotation.y = 0.8
	grp.add_child(cg)
	_reg("badland_cougar", cg, cg.position, 0.5, {})

	for mi: int in range(3):
		var mp := Vector2(-22.0 + float(mi) * 19.0, -44.0 + float(mi) * 12.0)
		var my := float(sampler.call("terrain_h", mp.x, mp.y))
		if float(sampler.call("water_h", mp.x, mp.y)) > my - 0.1:
			continue
		var mm := _build_quadruped("plateau_marmot", 0.95 + 0.15 * rng.next())
		mm.position = Vector3(mp.x, my - 0.01, mp.y)
		mm.rotation.y = rng.next() * TAU
		grp.add_child(mm)
		_reg("plateau_marmot", mm, mm.position, rng.next() * TAU, {})

	# 4. Domestic Shaggy Red Highland Cattle near Painted Men maloca yards (`stripes` & `bloom`)
	if station_id in ["stripes", "bloom"]:
		var cat_base := Vector2(24.0, -76.0) if station_id == "stripes" else Vector2(-42.0, 32.0)
		for ki: int in range(2):
			var cp := cat_base + Vector2(float(ki) * 4.5, float(ki) * 2.5)
			var cy := float(sampler.call("terrain_h", cp.x, cp.y))
			var ct := _build_quadruped("shaggy_highland_cattle", 0.98 + 0.10 * float(ki))
			ct.position = Vector3(cp.x, cy - 0.02, cp.y)
			ct.rotation.y = 1.1 + float(ki) * 0.7
			grp.add_child(ct)
			_reg("shaggy_highland_cattle", ct, ct.position, float(ki), {})

	# 5. Soaring Carrion Condors (`3.0 m` span) across all 4 stations
	for ci: int in range(3):
		var cd := _build_condor(0.96 + 0.14 * rng.next())
		var chy := float(sampler.call("terrain_h", 0.0, 0.0)) + 26.0 + float(ci) * 7.0
		var chome := Vector3(-18.0 + float(ci) * 26.0, chy, -22.0)
		cd.position = chome
		grp.add_child(cd)
		_reg("carrion_condor", cd, chome, float(ci) * 2.1, {"radius": 32.0 + float(ci) * 11.0, "alt": 24.0 + float(ci) * 6.0})

	# 6. Superbloom Painted-Lady & Giant-Honeybee Pollinators (active when `u_bloom > 0.28`)
	var n_poll := 8 if station_id == "bloom" else 4
	for pi: int in range(n_poll):
		var px := -34.0 + float(pi) * 11.0
		var pz := -18.0 + sin(float(pi) * 1.7) * 24.0
		var py2 := float(sampler.call("terrain_h", px, pz)) + 0.65
		var pl := _build_pollinator()
		pl.position = Vector3(px, py2, pz)
		pl.visible = (_bloom_level > 0.28)
		grp.add_child(pl)
		_pollinator_nodes.append(pl)
		_reg("superbloom_pollinator", pl, pl.position, float(pi) * 1.3, {})

	return {
		"total_fauna": _actors.size(),
		"species_counts": species_counts.duplicate(),
	}


func _reg(kind: String, node: Node3D, home: Vector3, phase: float, extra: Dictionary) -> void:
	var info: Dictionary = SPECIES_INFO[kind]
	var bx: Array = info["box"]
	node.set_meta("species", kind)
	node.set_meta("combat_spec", KCombatBestiary._spec(kind, "fauna", str(info["family"]), bx))
	var rec := {"kind": kind, "node": node, "home": home, "phase": phase}
	for k: Variant in extra.keys():
		rec[k] = extra[k]
	_actors.append(rec)
	species_counts[kind] = int(species_counts.get(kind, 0)) + 1


func _build_quadruped(kind: String, sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "PhFauna_" + kind
	var mat_k := "fur_tan"
	var h_hip := 0.88
	var len_b := 1.25
	var rad_b := 0.24
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.94, 0.92, 0.86)
	if kind == "badland_bighorn":
		mat_k = "fur_bighorn"
		h_hip = 0.92
		rad_b = 0.29
	elif kind == "badland_cougar":
		mat_k = "fur_cougar"
		h_hip = 0.68
		len_b = 1.42
		rad_b = 0.22
	elif kind == "plateau_marmot":
		mat_k = "fur_bighorn"
		h_hip = 0.22
		len_b = 0.52
		rad_b = 0.14
	elif kind == "shaggy_highland_cattle":
		mat_k = "fur_cattle"
		h_hip = 1.06
		len_b = 1.72
		rad_b = 0.42

	var body_mat := _mats[mat_k] as Material
	var z_h := len_b * 0.5
	var stations := [
		[Vector3(0.0, h_hip * 0.88, -z_h * 1.15) * sc, rad_b * 0.18 * sc, rad_b * 0.18 * sc, rad_b * 0.16 * sc, cd, cv],
		[Vector3(0.0, h_hip * 0.98, -z_h * 0.78) * sc, rad_b * 0.78 * sc, rad_b * 0.74 * sc, rad_b * 0.66 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.00, 0.0) * sc, rad_b * 0.96 * sc, rad_b * 0.88 * sc, rad_b * 0.82 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.05, z_h * 0.68) * sc, rad_b * 0.92 * sc, rad_b * 0.92 * sc, rad_b * 0.76 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.32, z_h * 1.05) * sc, rad_b * 0.48 * sc, rad_b * 0.52 * sc, rad_b * 0.44 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.42, z_h * 1.34) * sc, rad_b * 0.36 * sc, rad_b * 0.36 * sc, rad_b * 0.30 * sc, cd, cv],
		[Vector3(0.0, h_hip * 1.34, z_h * 1.58) * sc, rad_b * 0.19 * sc, rad_b * 0.18 * sc, rad_b * 0.16 * sc, cd, cv],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, body_mat, 24, 3))

	# 4 grounded legs deeply socketed inside shoulders & hips (`y = 0.00` hoof/paw contact!)
	for z_leg: float in [-z_h * 0.68, z_h * 0.62]:
		for side: float in [-1.0, 1.0]:
			var lx := side * rad_b * 0.62 * sc
			OrganicLoft.build_continuous_limb(root, [
				Vector3(lx * 0.75, h_hip * 0.96 * sc, z_leg * sc),
				Vector3(lx * 1.02, h_hip * 0.52 * sc, (z_leg - 0.05) * sc),
				Vector3(lx * 0.96, h_hip * 0.14 * sc, (z_leg + 0.02) * sc),
				Vector3(lx * 0.96, 0.00, (z_leg + 0.06) * sc),
			], [rad_b * 0.34 * sc, rad_b * 0.22 * sc, rad_b * 0.14 * sc, rad_b * 0.15 * sc],
			[cd, cd, cd, cd * 0.72], body_mat, 12, 2)

	# Tail & species horns
	if kind == "badland_cougar":
		OrganicLoft.build_continuous_limb(root, [
			Vector3(0.0, h_hip * 0.92 * sc, -z_h * 0.92 * sc),
			Vector3(0.0, h_hip * 0.48 * sc, -z_h * 1.45 * sc),
			Vector3(0.06 * sc, h_hip * 0.34 * sc, -z_h * 1.85 * sc),
		], [0.06 * sc, 0.05 * sc, 0.04 * sc], [cd, cd, cd * 0.6], body_mat, 10, 2)

	var head_p := Vector3(0.0, h_hip * 1.42, z_h * 1.32) * sc
	if kind in ["swift_pronghorn", "badland_bighorn", "shaggy_highland_cattle"]:
		for side_h: float in [-1.0, 1.0]:
			var h_pts: Array[Vector3] = []
			if kind == "badland_bighorn":
				h_pts = [
					head_p + Vector3(side_h * 0.05, 0.04, 0.0) * sc,
					head_p + Vector3(side_h * 0.22, 0.24, -0.10) * sc,
					head_p + Vector3(side_h * 0.30, 0.04, -0.26) * sc,
					head_p + Vector3(side_h * 0.24, -0.10, -0.06) * sc,
				]
			elif kind == "shaggy_highland_cattle":
				h_pts = [
					head_p + Vector3(side_h * 0.08, 0.04, 0.0) * sc,
					head_p + Vector3(side_h * 0.42, 0.08, 0.08) * sc,
					head_p + Vector3(side_h * 0.56, 0.28, 0.18) * sc,
				]
			else:
				h_pts = [
					head_p + Vector3(side_h * 0.05, 0.04, 0.0) * sc,
					head_p + Vector3(side_h * 0.12, 0.26, 0.04) * sc,
					head_p + Vector3(side_h * 0.10, 0.36, -0.04) * sc,
				]
			var hrads: Array[float] = []
			var hcols: Array[Color] = []
			for hi: int in range(h_pts.size()):
				hrads.append(lerpf(0.055, 0.014, float(hi) / float(h_pts.size() - 1)) * sc)
				hcols.append(Color.WHITE)
			OrganicLoft.build_continuous_limb(root, h_pts, hrads, hcols, _mats["horn"] as Material, 10, 2)

	# Skull-socketed corneal eyes
	for side_e: float in [-1.0, 1.0]:
		var em := SphereMesh.new()
		em.radius = rad_b * 0.11 * sc
		em.height = em.radius * 2.0
		var emi := MeshInstance3D.new()
		emi.mesh = em
		emi.material_override = _mats["eye_dark"] as Material
		emi.position = head_p + Vector3(side_e * rad_b * 0.29 * sc, 0.02 * sc, 0.05 * sc)
		root.add_child(emi)
	return root


func _build_condor(sc: float) -> Node3D:
	var root := Node3D.new()
	root.name = "PhFauna_CarrionCondor"
	var cd := Color.WHITE
	var cv := OrganicLoft.srgb(0.76, 0.74, 0.72)
	var fmat := _mats["feather_dark"] as Material
	var stations := [
		[Vector3(0.0, 0.0, -0.62) * sc, 0.14 * sc, 0.04 * sc, 0.03 * sc, cd, cd],
		[Vector3(0.0, 0.0, -0.20) * sc, 0.20 * sc, 0.15 * sc, 0.14 * sc, cd, cv],
		[Vector3(0.0, 0.02, 0.22) * sc, 0.22 * sc, 0.17 * sc, 0.15 * sc, cd, cv],
		[Vector3(0.0, 0.04, 0.50) * sc, 0.10 * sc, 0.10 * sc, 0.09 * sc, cv, cv],
		[Vector3(0.0, 0.01, 0.68) * sc, 0.04 * sc, 0.05 * sc, 0.04 * sc, cd, cd],
	]
	root.add_child(OrganicLoft.loft_organic_body(stations, fmat, 18, 2))
	for side: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(root, [
			Vector3(side * 0.10, 0.04, 0.08) * sc,
			Vector3(side * 0.78, 0.10, 0.04) * sc,
			Vector3(side * 1.48, 0.14, -0.10) * sc,
		], [0.16 * sc, 0.13 * sc, 0.05 * sc], [cd, cd, cd], fmat, 10, 2)
	return root


func _build_pollinator() -> Node3D:
	var root := Node3D.new()
	root.name = "PhFauna_PaintedLadyPollinator"
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cb := OrganicLoft.srgb(0.18, 0.14, 0.11)
	var cw1 := OrganicLoft.srgb(0.92, 0.46, 0.14)
	var cw2 := OrganicLoft.srgb(0.96, 0.78, 0.34)
	OrganicLoft.append_tube_to_st(st, [Vector3(0.0, 0.0, -0.09), Vector3(0.0, 0.0, 0.09)], [0.022, 0.018], [cb, cb], 6, 1)
	for side: float in [-1.0, 1.0]:
		OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.01, 0.02), Vector3(side, 0.25, 0.15), 0.14, 0.11, 0.04, 0.01, cw1, cw2)
		OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.01, -0.03), Vector3(side, 0.18, -0.25), 0.11, 0.08, 0.03, 0.01, cw1, cb)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mats["wing_pollinator"] as Material
	root.add_child(mi)
	return root
