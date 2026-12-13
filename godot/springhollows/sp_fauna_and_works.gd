extends RefCounted
## SPRINGHOLLOWS (*Sikwingi-Khaloyi*) 6 ENDEMIC FAUNA (`OrganicLoft`), HYDRATED `ria.glb` (`ra_east_*`) &
## `ancients.glb` RESERVE STRUCTURES, CUT-DOLOMITE & CALAMINE-BRASS `KScript` SPRING-GAUGE STELAE
## (`0` `Label3D`s!), BALD-CYPRESS PORTAGE ROLLERS, MOORED HIGH-RIA SKIFFS & 11 TRADE CARGO PROPS
## (`godot/springhollows/sp_fauna_and_works.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const HollowPhys := preload("res://krator/biome/hollow_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_FAUNA_SPECIES: Array[String] = [
	"alabastercraw",
	"springhellbender",
	"fenestregnat",
	"porphyrylizard",
	"shutinkingfisher",
	"chinkapingrouse",
]

const TRADE_GOOD_SPECS: Array[Array] = [
	["calamine_brass_spelter", "zinc_brass_spelter_bar_crate.glb"],
	["karst_saffron", "saffron_lichen_dye_bale.glb"],
	["whorl_olive_oil", "mepe_qvevri_wax_amphora.glb"],
	["karst_mist_tea", "tea_chest.glb"],
	["weeping_ria_amber", "north_rim_amber_strongbox.glb"],
	["karst_cave_alecap", "zeijani_alecap_fungal_crock_rack.glb"],
	["tupelo_spring_honey", "stone_honey_jar_crate.glb"],
	["celestine_polishing_silica", "washed_silica_cullet_sack.glb"],
	["imperial_porphyry_slab", "voth_obsidian_marble_slab_cradle.glb"],
	["tufabryum_phosphor_reagent", "theodiga_reagent_case.glb"],
	["spring_cypress_barge_timber", "naval_spar_ship_timber_cradle.glb"],
]

var _craws: Array[Dictionary] = []
var _hellbenders: Array[Dictionary] = []
var _gnat_swarms: Array[Dictionary] = []
var _lizards: Array[Dictionary] = []
var _kingfishers: Array[Dictionary] = []
var _grouse: Array[Dictionary] = []

var placed_fauna: Array[Dictionary] = []
var placed_structures: Array[Dictionary] = []
var placed_trade_goods: Array[String] = []


func clear_state() -> void:
	_craws.clear()
	_hellbenders.clear()
	_gnat_swarms.clear()
	_lizards.clear()
	_kingfishers.clear()
	_grouse.clear()
	placed_fauna.clear()
	placed_structures.clear()
	placed_trade_goods.clear()


static func _make_eye_mi(pos: Vector3, rad: float, eye_mat: Material, side_tag: String = "L") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "CorneaEye_" + side_tag
	var sph := SphereMesh.new()
	sph.radius = rad
	sph.height = rad * 2.0
	sph.radial_segments = 10
	sph.rings = 6
	mi.mesh = sph
	mi.material_override = eye_mat
	mi.position = pos
	return mi


static func _build_alabaster_craw(mats: Dictionary) -> Node3D:
	## Eyeless (`0` eyes!) translucent-ivory 6-limbed stygobitic sump hexapod (`0.88 m`) with long tactile antennae.
	var actor := Node3D.new()
	var cd := Color(0.90, 0.88, 0.85)
	var cv := Color(0.76, 0.78, 0.82)
	var torso := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.16, -0.44), 0.05, 0.04, 0.03, cd, cv],
		[Vector3(0.0, 0.19, -0.16), 0.17, 0.11, 0.09, cd, cv],
		[Vector3(0.0, 0.20, 0.14), 0.19, 0.12, 0.10, cd * 1.04, cv],
		[Vector3(0.0, 0.18, 0.40), 0.11, 0.08, 0.07, cd, cv],
	], mats["alabaster_chitin"], 16, 2)
	actor.add_child(torso)

	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	for li: int in range(3):
		var z_off := -0.18 + float(li) * 0.18
		for s: float in [-1.0, 1.0]:
			var hip := Vector3(s * 0.15, 0.18, z_off)
			var knee := Vector3(s * 0.34, 0.28, z_off + 0.05)
			var foot := Vector3(s * 0.48, 0.01, z_off + 0.10 * float(li - 1))
			OrganicLoft.append_tube_to_st(st_l, [hip, knee, foot], [0.026, 0.018, 0.011], [cv, cd, cd], 6, 1)
	# Long sweeping sensory antennae replacing eyes in pitch-dark phreatic sumps
	for sa: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(
			st_l,
			[Vector3(sa * 0.06, 0.19, 0.39), Vector3(sa * 0.22, 0.28, 0.68), Vector3(sa * 0.38, 0.22, 0.96)],
			[0.014, 0.009, 0.004], [cd, cd, cv], 5, 1
		)
	st_l.generate_tangents()
	var lmi := MeshInstance3D.new()
	var lm := st_l.commit()
	if lm.get_surface_count() > 0:
		lm.surface_set_material(0, mats["alabaster_chitin"])
	lmi.mesh = lm
	actor.add_child(lmi)
	return actor


static func _build_fenestre_gnat_swarm(mats: Dictionary) -> Node3D:
	## Hovering cluster of 7 6-winged native cave-brow gnats drawn to dusk 495 nm `tufabryum` curtains.
	var swarm := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cb := Color(0.22, 0.38, 0.36)
	var cw := Color(0.68, 0.86, 0.84)
	for gi: int in range(7):
		var ga := float(gi) * TAU / 7.0
		var gp := Vector3(cos(ga) * 0.55, sin(ga * 2.0) * 0.24, sin(ga) * 0.55)
		OrganicLoft.append_tube_to_st(st, [gp + Vector3(0, 0, -0.08), gp + Vector3(0, 0.01, 0.08)], [0.018, 0.024], [cb, cw], 5, 1)
		for ws: float in [-1.0, 1.0]:
			for wp_i: int in range(3):
				var wz_o := -0.03 + float(wp_i) * 0.03
				OrganicLoft.append_blade_or_petal_to_st(st, gp + Vector3(0, 0.02, wz_o), Vector3(ws, 0.25, 0.0), 0.11, 0.035, 0.01, 0.0, cw, cw)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	var m := st.commit()
	if m.get_surface_count() > 0:
		m.surface_set_material(0, mats["fauna_hide"])
	mi.mesh = m
	swarm.add_child(mi)
	return swarm


static func _build_spring_vertebrate(species: String, mats: Dictionary) -> Node3D:
	var actor := Node3D.new()
	var eye_mat: Material = mats["cornea_eye"]
	if species == "springhellbender":
		# 1.15 m broad-headed Ozark giant aquatic salamander with pleated lateral skin folds & paddle tail
		var cd := Color(0.32, 0.28, 0.22)
		var cv := Color(0.48, 0.44, 0.36)
		var body := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.06, -0.62), 0.016, 0.085, 0.035, cd, cv],
			[Vector3(0.0, 0.08, -0.22), 0.12, 0.075, 0.055, cd, cv],
			[Vector3(0.0, 0.09, 0.14), 0.18, 0.078, 0.060, cd * 1.08, cv],
			[Vector3(0.0, 0.09, 0.42), 0.17, 0.062, 0.052, cd, cv],
			[Vector3(0.0, 0.08, 0.56), 0.11, 0.042, 0.038, cd, cv],
		], mats["fauna_hide"], 18, 3)
		actor.add_child(body)
		var st_l := SurfaceTool.new()
		st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
		for z_leg: float in [-0.14, 0.24]:
			for s: float in [-1.0, 1.0]:
				OrganicLoft.append_tube_to_st(
					st_l,
					[Vector3(s * 0.14, 0.08, z_leg), Vector3(s * 0.25, 0.05, z_leg + 0.04), Vector3(s * 0.29, 0.01, z_leg + 0.08)],
					[0.036, 0.028, 0.022], [cd, cd, cv], 6, 1
				)
		st_l.generate_tangents()
		var lmi := MeshInstance3D.new()
		var lm := st_l.commit()
		if lm.get_surface_count() > 0:
			lm.surface_set_material(0, mats["fauna_hide"])
		lmi.mesh = lm
		actor.add_child(lmi)
		for se: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(se * 0.078, 0.122, 0.49), 0.014, eye_mat, "L" if se < 0.0 else "R"))
		return actor

	if species == "porphyrylizard":
		# 0.58 m turquoise-and-ochre collared St. Francois porphyry lizard
		var c_back := Color(0.18, 0.52, 0.48)
		var c_belly := Color(0.76, 0.62, 0.30)
		var body2 := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.05, -0.34), 0.012, 0.014, 0.012, c_back, c_belly],
			[Vector3(0.0, 0.07, -0.08), 0.065, 0.052, 0.042, c_back, c_belly],
			[Vector3(0.0, 0.09, 0.12), 0.072, 0.058, 0.048, Color(0.14, 0.14, 0.16), c_belly], # black-and-gold neck collar!
			[Vector3(0.0, 0.11, 0.25), 0.052, 0.046, 0.040, c_belly, c_belly],
		], mats["fauna_hide"], 16, 2)
		actor.add_child(body2)
		var st_l2 := SurfaceTool.new()
		st_l2.begin(Mesh.PRIMITIVE_TRIANGLES)
		for zl2: float in [-0.06, 0.11]:
			for s2: float in [-1.0, 1.0]:
				OrganicLoft.append_tube_to_st(
					st_l2,
					[Vector3(s2 * 0.055, 0.07, zl2), Vector3(s2 * 0.13, 0.05, zl2 + 0.02), Vector3(s2 * 0.16, 0.0, zl2 + 0.05)],
					[0.018, 0.013, 0.009], [c_back, c_back, c_belly], 5, 1
				)
		st_l2.generate_tangents()
		var lmi2 := MeshInstance3D.new()
		var lm2 := st_l2.commit()
		if lm2.get_surface_count() > 0:
			lm2.surface_set_material(0, mats["fauna_hide"])
		lmi2.mesh = lm2
		actor.add_child(lmi2)
		for se2: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(se2 * 0.036, 0.135, 0.22), 0.010, eye_mat, "L" if se2 < 0.0 else "R"))
		return actor

	# Avian builds: `shutinkingfisher` (sapphire-and-chestnut diving kingfisher) or `chinkapingrouse` (plump russet oak grouse)
	var is_kf := (species == "shutinkingfisher")
	var cb2 := Color(0.14, 0.38, 0.68) if is_kf else Color(0.46, 0.34, 0.24)
	var cv2 := Color(0.76, 0.44, 0.24) if is_kf else Color(0.72, 0.66, 0.54)
	var y_b := 0.22 if is_kf else 0.28
	var bird := OrganicLoft.loft_organic_body([
		[Vector3(0.0, y_b + 0.02, -0.22), 0.04, 0.02, 0.02, cb2, cv2],
		[Vector3(0.0, y_b, 0.0), 0.09 if is_kf else 0.15, 0.08 if is_kf else 0.14, 0.07 if is_kf else 0.12, cb2, cv2],
		[Vector3(0.0, y_b + 0.08, 0.14), 0.065 if is_kf else 0.085, 0.065, 0.06, cb2, cv2],
		[Vector3(0.0, y_b + 0.08, 0.28 if is_kf else 0.22), 0.018, 0.018, 0.016, Color(0.16, 0.16, 0.18), Color(0.16, 0.16, 0.18)],
	], mats["fauna_hide"], 16, 2)
	actor.add_child(bird)
	var st_bl := SurfaceTool.new()
	st_bl.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bs: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(
			st_bl,
			[Vector3(bs * 0.05, y_b - 0.04, 0.01), Vector3(bs * 0.05, 0.0, 0.03)],
			[0.014, 0.010], [Color(0.32, 0.26, 0.20), Color(0.32, 0.26, 0.20)], 5, 1
		)
		actor.add_child(_make_eye_mi(Vector3(bs * 0.044, y_b + 0.10, 0.16), 0.009, eye_mat, "L" if bs < 0.0 else "R"))
	st_bl.generate_tangents()
	var bl_mi := MeshInstance3D.new()
	var blm := st_bl.commit()
	if blm.get_surface_count() > 0:
		blm.surface_set_material(0, mats["fauna_hide"])
	bl_mi.mesh = blm
	actor.add_child(bl_mi)
	return actor


static func _build_spring_gauge_stela(mats: Dictionary, title_seed: String) -> Node3D:
	## High-Ria (Liwa-Toga) cut cream-dolomite spring-gauge stela on red-porphyry plinth with
	## Calamine Brass (Cu+Zn) `KScript` plaque (`0` English `Label3D`s!).
	var root := Node3D.new()
	var plinth := MeshInstance3D.new()
	var bx0 := BoxMesh.new()
	bx0.size = Vector3(1.18, 0.42, 1.18)
	plinth.mesh = bx0
	plinth.material_override = mats["rock_porphyry"]
	plinth.position = Vector3(0.0, 0.14, 0.0)
	root.add_child(plinth)

	var shaft := MeshInstance3D.new()
	shaft.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.68, 2.65, 0.52), 0.05, mats["stone_ashlar"], 749, 14, 10)
	shaft.position = Vector3(0.0, 0.30, 0.0)
	root.add_child(shaft)

	var plq := MeshInstance3D.new()
	var pbx := BoxMesh.new()
	pbx.size = Vector3(0.46, 1.08, 0.05)
	plq.mesh = pbx
	plq.material_override = KScript.qori_plaque_mat(title_seed)
	plq.position = Vector3(0.0, 1.72, 0.28)
	root.add_child(plq)
	return root


static func _build_portage_roller(mats: Dictionary) -> Node3D:
	## Bald-cypress & Calamine-Brass skiff portage roller cradle (`86-host-works.js`).
	var root := Node3D.new()
	for s: float in [-1.0, 1.0]:
		var str_mi := MeshInstance3D.new()
		var sbx := BoxMesh.new()
		sbx.size = Vector3(0.24, 0.28, 3.6)
		str_mi.mesh = sbx
		str_mi.material_override = mats["wood_cypress"]
		str_mi.position = Vector3(s * 0.95, 0.10, 0.0)
		root.add_child(str_mi)
	for ri: int in [-1, 0, 1]:
		var drum := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.11
		cyl.bottom_radius = 0.11
		cyl.height = 1.78
		drum.mesh = cyl
		drum.material_override = mats["wood_cypress"]
		drum.position = Vector3(0.0, 0.22, float(ri) * 1.1)
		drum.rotation.z = PI * 0.5
		root.add_child(drum)

		var col := MeshInstance3D.new()
		var ccyl := CylinderMesh.new()
		ccyl.top_radius = 0.128
		ccyl.bottom_radius = 0.128
		ccyl.height = 0.12
		col.mesh = ccyl
		col.material_override = mats["works_brass"]
		col.position = Vector3(0.0, 0.22, float(ri) * 1.1)
		col.rotation.z = PI * 0.5
		root.add_child(col)
	return root


static func _build_ria_spring_skiff(mats: Dictionary) -> Node3D:
	var skiff := Node3D.new()
	var cw := Color(0.56, 0.42, 0.28)
	var hull := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.34, -2.55), 0.08, 0.26, 0.08, cw, cw.darkened(0.18)],
		[Vector3(0.0, 0.14, -1.25), 0.62, 0.32, 0.24, cw, cw.darkened(0.18)],
		[Vector3(0.0, 0.08, 0.0), 0.78, 0.34, 0.26, cw, cw.darkened(0.18)],
		[Vector3(0.0, 0.14, 1.25), 0.62, 0.32, 0.24, cw, cw.darkened(0.18)],
		[Vector3(0.0, 0.38, 2.65), 0.08, 0.28, 0.08, cw, cw.darkened(0.18)],
	], mats["wood_cypress"], 16, 2)
	skiff.add_child(hull)
	var prow_fin := MeshInstance3D.new()
	var fbx := BoxMesh.new()
	fbx.size = Vector3(0.12, 0.36, 0.22)
	prow_fin.mesh = fbx
	prow_fin.material_override = mats["works_brass"]
	prow_fin.position = Vector3(0.0, 0.54, 2.58)
	skiff.add_child(prow_fin)
	return skiff


func populate_fauna_and_works(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	ria_protos: Dictionary,
	ancient_protos: Dictionary,
	mats: Dictionary,
	trade_cache: Dictionary
) -> Dictionary:
	clear_state()
	var sid := HollowPhys.resolve_station_id(station_id)
	var site := HollowPhys.site_for(sid)
	var root_fw := Node3D.new()
	root_fw.name = "SpringhollowsFaunaAndWorks"
	parent.add_child(root_fw)

	# 1. ALL 6 ENDEMIC FAUNA (`alabastercraw`, `springhellbender`, `fenestregnat`, `porphyrylizard`, `shutinkingfisher`, `chinkapingrouse`)
	var cv: Dictionary = site.get("cavern", {})
	if not cv.is_empty():
		var hall: Vector2 = cv["hall"]
		var portal: Vector2 = cv["portal"]
		# Eyeless `alabastercraw` patrolling dark subterranean sump margins (`spring`, `fenestre`, `glade`)
		for ci: int in range(5):
			var ca := (float(ci) / 5.0) * TAU + 0.3
			var cx := hall.x + cos(ca) * 14.0
			var cz := hall.y + sin(ca) * 11.0
			if sid == "spring":
				cx = -156.0 + float(ci) * 11.0
				cz = -16.5 if (ci % 2 == 0) else 16.5
			var cy := float(sampler.call("terrain_h", cx, cz))
			var craw := _build_alabaster_craw(mats)
			craw.name = "AlabasterSumpCraw_%d" % ci
			craw.position = Vector3(cx, cy, cz)
			craw.rotation.y = ca
			root_fw.add_child(craw)
			_craws.append({"node": craw, "ctr": Vector3(cx, cy, cz), "ph": float(ci) * 1.3})
			placed_fauna.append({"species": "alabastercraw", "pos": craw.position, "clade": "hexapod", "eyeless": true})

		# Dusk `fenestregnat` swarms hovering strictly below twilight `tufabryum` cave-brow curtains
		for gi: int in range(4):
			var ga := lerpf(-0.9, 0.9, float(gi) / 3.0) if sid == "spring" else (float(gi) / 4.0) * TAU
			var gr := 10.5 if sid == "spring" else (float(cv.get("skylight_diam_m", 18.0)) * 0.44)
			var gx := portal.x + cos(ga) * gr * (0.45 if sid == "spring" else 1.0)
			var gz := portal.y + sin(ga) * gr
			var gy := 8.5 if sid == "spring" else (float(sampler.call("terrain_h", portal.x + 18.0, portal.y + 18.0)) - 2.6)
			var swarm := _build_fenestre_gnat_swarm(mats)
			swarm.name = "FenestreGlowLureGnatSwarm_%d" % gi
			swarm.position = Vector3(gx, gy, gz)
			root_fw.add_child(swarm)
			_gnat_swarms.append({"node": swarm, "ctr": Vector3(gx, gy, gz), "ph": float(gi) * 1.7})
			placed_fauna.append({"species": "fenestregnat", "pos": swarm.position, "clade": "hexapod"})

	# `springhellbender` in `+18 C` artesian boils, shut-in plunge pools & contact tarns
	for hi: int in range(4):
		var hx := -28.0 + float(hi) * 24.0
		var hz := -6.0 + float(hi % 2) * 12.0
		if sid == "shutin":
			hx = (-110.0 + float(hi) * 18.0) if hi < 2 else (82.0 + float(hi) * 16.0)
			hz = -8.0 + float(hi % 2) * 16.0
		elif sid == "fenestre":
			hx = 24.0 + float(hi) * 4.5
			hz = 18.0 + float(hi % 2) * 6.0
		elif sid == "glade":
			hx = -42.0 + float(hi) * 3.5
			hz = -9.0 + float(hi % 2) * 5.0
		elif sid == "porphyryrelict":
			hx = -92.0 + float(hi) * 3.5
			hz = -26.0 + float(hi % 2) * 4.5
		var h_bed := float(sampler.call("terrain_h", hx, hz))
		var h_wat := float(sampler.call("water_h", hx, hz))
		var hy := minf(h_bed + 0.04, h_wat - 0.15) if h_wat > -1e5 else h_bed
		var hb := _build_spring_vertebrate("springhellbender", mats)
		hb.name = "SapphireBoilHellbender_%d" % hi
		hb.position = Vector3(hx, hy, hz)
		hb.rotation.y = float(hi) * 1.5
		root_fw.add_child(hb)
		_hellbenders.append({"node": hb, "ctr": hb.position, "ph": float(hi) * 1.2})
		placed_fauna.append({"species": "springhellbender", "pos": hb.position, "clade": "amphibia"})

	# `porphyrylizard` basking on purple-red rhyolite porphyry dikes & knobs
	var dikes: Array = site.get("dikes", [{"cx": 0.0, "cz": 0.0}])
	var dk0: Dictionary = dikes[0]
	for li2: int in range(5):
		var la := (float(li2) / 5.0) * TAU + 0.5
		var lx := float(dk0.get("cx", 0.0)) + cos(la) * 18.0
		var lz := float(dk0.get("cz", 0.0)) + sin(la) * (24.0 if sid == "shutin" else 16.0)
		if sid == "shutin" and absf(lz) < 18.0:
			lz = 26.0 if lz >= 0.0 else -26.0
		var ly := float(sampler.call("terrain_h", lx, lz))
		var liz := _build_spring_vertebrate("porphyrylizard", mats)
		liz.name = "CollaredPorphyryLizard_%d" % li2
		liz.position = Vector3(lx, ly, lz)
		liz.rotation.y = -la
		root_fw.add_child(liz)
		_lizards.append({"node": liz, "ctr": liz.position, "ph": float(li2) * 1.4})
		placed_fauna.append({"species": "porphyrylizard", "pos": liz.position, "clade": "reptilia"})

	# `shutinkingfisher` wheeling over spring boils, shut-in pools & tarns
	for ki: int in range(4):
		var kx := -18.0 + float(ki) * 28.0
		var kz := -14.0 + float(ki % 2) * 28.0
		if sid == "porphyryrelict":
			kx = -88.0 + cos(float(ki) * 1.5) * 12.0
			kz = -24.0 + sin(float(ki) * 1.5) * 12.0
		var kw := maxf(float(sampler.call("terrain_h", kx, kz)), float(sampler.call("water_h", kx, kz)))
		var kf := _build_spring_vertebrate("shutinkingfisher", mats)
		kf.name = "ShutInCrestedKingfisher_%d" % ki
		kf.position = Vector3(kx, kw + 3.2 + float(ki % 2) * 1.4, kz)
		root_fw.add_child(kf)
		_kingfishers.append({"node": kf, "ctr": Vector3(kx, kw + 3.4, kz), "rad": 9.5 + float(ki) * 2.2, "ph": float(ki) * 1.6})
		placed_fauna.append({"species": "shutinkingfisher", "pos": kf.position, "clade": "aves"})

	# `chinkapingrouse` foraging across cherty-dolomite oak/saffron benches
	for gri: int in range(5):
		var ga2 := (float(gri) / 5.0) * TAU + 0.8
		var gx2 := -95.0 + cos(ga2) * 28.0
		var gz2 := 86.0 + sin(ga2) * 26.0
		if sid == "glade":
			gx2 = 24.0 + cos(ga2) * 28.0
			gz2 = 92.0 + sin(ga2) * 24.0
		var gy2 := float(sampler.call("terrain_h", gx2, gz2))
		var gr_b := _build_spring_vertebrate("chinkapingrouse", mats)
		gr_b.name = "KarstChinkapinOakGrouse_%d" % gri
		gr_b.position = Vector3(gx2, gy2, gz2)
		gr_b.rotation.y = ga2
		root_fw.add_child(gr_b)
		_grouse.append({"node": gr_b, "ph": float(gri) * 1.3})
		placed_fauna.append({"species": "chinkapingrouse", "pos": gr_b.position, "clade": "aves"})

	# 2. HYDRATED HIGH-RIA (`ria.glb` `ra_east_*`) & ANCIENT (`ancients.glb`) RESERVE BUILDINGS!
	var b_specs: Array = []
	var cargo_spot := Vector2(76.0, -68.0)
	match sid:
		"spring":
			b_specs = [
				["ria", "ra_east_spring_castellum", "HighRiaSpringCastellum", 84.0, -74.0, -2.35, 0.96],
				["ria", "ra_east_karst_thermae", "HighRiaKarstThermae", 104.0, -86.0, -2.55, 0.94],
				["ria", "ra_east_skiff_boathouse", "HighRiaSkiffBoathouse", 70.0, -58.0, -2.15, 0.94],
			]
			cargo_spot = Vector2(74.0, -66.0)
		"shutin":
			b_specs = [
				["ria", "ra_east_boatlift_hall", "HighRiaCounterweightBoatLiftHall", 8.0, -104.0, 0.05, 0.96],
				["ria", "ra_east_counterweight_wharf", "HighRiaCounterweightWharf", -14.0, -96.0, 0.25, 0.94],
				["ria", "ra_east_terrace_depot", "HighRiaShutInTerraceDepot", 28.0, -116.0, -0.35, 0.92],
			]
			cargo_spot = Vector2(2.0, -88.0)
		"fenestre":
			b_specs = [
				["ria", "ra_east_zinc_foundry", "HighRiaCalamineZincFoundry", -116.0, -94.0, 0.68, 0.96],
				["ria", "ra_east_lapidary_shophouse", "HighRiaCelestineLapidaryShophouse", -132.0, -106.0, 0.52, 0.94],
			]
			cargo_spot = Vector2(-104.0, -86.0)
		"glade":
			b_specs = [
				["ria", "ra_east_saffron_press", "HighRiaSikwingiSaffronPress", 24.0, 94.0, -0.65, 0.94],
				["ria", "ra_east_terrace_depot", "HighRiaWhorlOliveTerraceDepot", 88.0, 76.0, -0.95, 0.92],
				["ancient", "an_vault_gate", "AncientKarstHydroArcologyVault", 156.0, -138.0, -2.35, 0.95],
			]
			cargo_spot = Vector2(18.0, 84.0)
		"porphyryrelict":
			b_specs = [
				["ria", "ra_east_stone_atelier", "HighRiaImperialPorphyryStoneAtelier", -122.0, -102.0, 0.65, 0.96],
				["ria", "ra_east_quarry_shack", "HighRiaPorphyryQuarryShack", -138.0, -92.0, 0.42, 0.94],
			]
			cargo_spot = Vector2(-110.0, -94.0)

	for bs: Array in b_specs:
		var kit_id := str(bs[0])
		var proto_key := str(bs[1])
		var inst_nm := str(bs[2])
		var bx := float(bs[3])
		var bz := float(bs[4])
		var byaw := float(bs[5])
		var bsc := float(bs[6])
		var dict_use := ancient_protos if kit_id == "ancient" else ria_protos
		var use_key := proto_key
		if not dict_use.has(use_key) and not dict_use.has(use_key + "#0") and not dict_use.is_empty():
			use_key = str(dict_use.keys()[0])
		var b_inst := KitPbrHydrator.spawn_seated_kit_proto(root_fw, dict_use, use_key, inst_nm, bx, bz, byaw, bsc, sampler, mats["stone_ashlar"], 0.16)
		if b_inst != null:
			placed_structures.append({"id": inst_nm, "proto": use_key, "class": "building", "pos": b_inst.position})
		elif kit_id == "ancient":
			# Architectural fallback monolithic Ancient hydro-arcology intake portal if `ancients.glb` lacks key
			var arch_fb := MeshInstance3D.new()
			arch_fb.name = inst_nm
			arch_fb.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(14.0, 9.5, 11.0), 0.06, mats["stone_ashlar"], 919, 16, 10)
			arch_fb.position = Vector3(bx, float(sampler.call("terrain_h", bx, bz)) - 0.35, bz)
			arch_fb.rotation.y = byaw
			root_fw.add_child(arch_fb)
			placed_structures.append({"id": inst_nm, "proto": "ancient_vault_fallback", "class": "building", "pos": arch_fb.position})

	# 3. CUT-DOLOMITE & CALAMINE-BRASS `KScript` SPRING-GAUGE STELAE, PORTAGE ROLLERS & MOORED SKIFFS (`86-host-works.js`)
	var stela_pts: Array = []
	var roller_pts: Array = []
	var skiff_pts: Array = []
	match sid:
		"spring":
			stela_pts = [[22.0, -28.0, 0.35], [-26.0, 32.0, 2.65]]
			roller_pts = [[36.0, -26.0, 0.18]]
			skiff_pts = [[24.0, 6.0, 0.12]]
		"shutin":
			stela_pts = [[-64.0, -44.0, 0.22], [68.0, -42.0, -0.25]]
			roller_pts = [[-56.0, -52.0, 0.08], [62.0, -50.0, -0.08]]
			skiff_pts = [[-96.0, -14.0, 0.08], [98.0, -12.0, -0.08]]
		"fenestre":
			stela_pts = [[-22.0, -16.0, 0.72], [18.0, -18.0, -0.65]]
		"glade":
			stela_pts = [[-18.0, -38.0, 0.45], [24.0, 62.0, -0.32]]
		"porphyryrelict":
			stela_pts = [[-76.0, -8.0, 0.42], [-42.0, -36.0, -0.35]]

	for si3: int in range(stela_pts.size()):
		var sp_r: Array = stela_pts[si3]
		var sx3 := float(sp_r[0])
		var sz3 := float(sp_r[1])
		var stela := _build_spring_gauge_stela(mats, "Sikwingi Khaloyi " + sid + " " + str(si3))
		stela.name = "HighRiaSpringGaugeStela_%d" % si3
		stela.position = Vector3(sx3, float(sampler.call("terrain_h", sx3, sz3)), sz3)
		stela.rotation.y = float(sp_r[2])
		root_fw.add_child(stela)
		placed_structures.append({"id": stela.name, "class": "furniture", "pos": stela.position})

	for ri3: int in range(roller_pts.size()):
		var rp_r: Array = roller_pts[ri3]
		var rx3 := float(rp_r[0])
		var rz3 := float(rp_r[1])
		var rol := _build_portage_roller(mats)
		rol.name = "CypressSkiffPortageRoller_%d" % ri3
		rol.position = Vector3(rx3, float(sampler.call("terrain_h", rx3, rz3)), rz3)
		rol.rotation.y = float(rp_r[2])
		root_fw.add_child(rol)
		placed_structures.append({"id": rol.name, "class": "furniture", "pos": rol.position})

	for ski: int in range(skiff_pts.size()):
		var sk_r: Array = skiff_pts[ski]
		var skx := float(sk_r[0])
		var skz := float(sk_r[1])
		var skw := maxf(float(sampler.call("terrain_h", skx, skz)), float(sampler.call("water_h", skx, skz)))
		var skiff := _build_ria_spring_skiff(mats)
		skiff.name = "MooredHighRiaSpringSkiff_%d" % ski
		skiff.position = Vector3(skx, skw, skz)
		skiff.rotation.y = float(sk_r[2])
		root_fw.add_child(skiff)
		placed_structures.append({"id": skiff.name, "class": "vessel", "pos": skiff.position})

	# 4. ALL 11 SPRINGHOLLOWS REGIONAL TRADE CARGO `.glb` PROPS!
	for gi2: int in range(TRADE_GOOD_SPECS.size()):
		var gs: Array = TRADE_GOOD_SPECS[gi2]
		var gid := str(gs[0])
		var gpath := "res://data/props/trade/" + str(gs[1])
		var g_inst := KitPbrHydrator.load_runtime_glb_cached(gpath, trade_cache)
		if g_inst == null:
			continue
		g_inst.name = "TradeGood_" + gid
		var ga3 := (float(gi2) / float(TRADE_GOOD_SPECS.size())) * TAU
		var gx3 := cargo_spot.x + cos(ga3) * 2.9
		var gz3 := cargo_spot.y + sin(ga3) * 2.9
		g_inst.position = Vector3(gx3, float(sampler.call("terrain_h", gx3, gz3)) - 0.02, gz3)
		g_inst.rotation.y = -ga3
		root_fw.add_child(g_inst)
		placed_trade_goods.append(gid)

	return {
		"fauna_count": placed_fauna.size(),
		"structures": placed_structures.size(),
		"trade_goods": placed_trade_goods.size(),
	}


func tick_fauna(_delta: float, clock: float, is_night: bool) -> void:
	for cr: Dictionary in _craws:
		var nd := cr.get("node") as Node3D
		if nd != null and is_instance_valid(nd):
			var a := clock * 0.35 + float(cr["ph"])
			var ctr: Vector3 = cr["ctr"]
			nd.position = ctr + Vector3(cos(a) * 1.8, 0.0, sin(a) * 1.2)
			nd.rotation.y = -a

	for hb: Dictionary in _hellbenders:
		var hnd := hb.get("node") as Node3D
		if hnd != null and is_instance_valid(hnd):
			var a2 := clock * (0.48 if is_night else 0.18) + float(hb["ph"])
			var ctr2: Vector3 = hb["ctr"]
			hnd.position = ctr2 + Vector3(cos(a2) * 1.6, 0.0, sin(a2) * 1.1)
			hnd.rotation.y = -a2

	for gs: Dictionary in _gnat_swarms:
		var gnd := gs.get("node") as Node3D
		if gnd != null and is_instance_valid(gnd):
			var a3 := clock * (1.85 if is_night else 0.85) + float(gs["ph"])
			var ctr3: Vector3 = gs["ctr"]
			gnd.position = ctr3 + Vector3(sin(a3) * 1.1, sin(a3 * 2.0) * 0.35, cos(a3) * 1.1)
			gnd.rotation.y = a3

	for lz: Dictionary in _lizards:
		var lnd := lz.get("node") as Node3D
		if lnd != null and is_instance_valid(lnd):
			lnd.visible = not is_night # Diurnal ectotherms shelter in porphyry crevices at night!
			if not is_night:
				lnd.rotation.x = 0.05 * sin(clock * 2.2 + float(lz["ph"]))

	for kf: Dictionary in _kingfishers:
		var knd := kf.get("node") as Node3D
		if knd != null and is_instance_valid(knd):
			var a4 := clock * (0.12 if is_night else 0.92) + float(kf["ph"])
			var ctr4: Vector3 = kf["ctr"]
			var r4 := 0.8 if is_night else float(kf["rad"])
			knd.position = ctr4 + Vector3(cos(a4) * r4, 0.45 * sin(a4 * 2.0) if not is_night else -1.8, sin(a4) * r4)
			knd.rotation.y = -a4

	for gr: Dictionary in _grouse:
		var grnd := gr.get("node") as Node3D
		if grnd != null and is_instance_valid(grnd):
			grnd.rotation.x = (0.02 if is_night else 0.12) * sin(clock * 2.6 + float(gr["ph"]))
