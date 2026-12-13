extends RefCounted
## DOUBLE DELTA 6 ENDEMIC FAUNA (`50%` HEXAPODS / `50%` VERTEBRATES), EPHEMERAL BAMBOO DELTA RIGS
## (`0` PERMANENT `class == "building"` STRUCTURES `< +45 m`!), ACOUSTIC DRAWDOWN FLOAT-CHIMES,
## MOORED `bp_delta_skiff` & `riaWestPalaceBarge`, SAFE-BLUFF `>= +76 m` `ria.glb` LANDMARKS,
## `+52.5 m` `shore-kin.glb` `sk_byssus_court` & 10 TRADE GOODS (`godot/doubledelta/dd_fauna_and_works.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const KDDeltaPhys := preload("res://krator/biome/ddelta_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_FAUNA_SPECIES: Array[String] = [
	"amberskimmer",
	"oscularcrab",
	"byssusray",
	"tarstrider",
	"mudfish",
	"riaheron",
]

const TRADE_GOOD_SPECS: Array[Array] = [
	["sea_byssus_cloth", "golden_sea_byssus_skein_bale.glb"],
	["ria_amber", "north_rim_amber_strongbox.glb"],
	["bitumen_pitch", "bitumen_pitch_keg.glb"],
	["bamboo_rice", "rice_sack.glb"],
	["ria_bluff_tea", "tea_chest.glb"],
	["bluff_citrus", "orchard_citrus_fruit_crate.glb"],
	["spicule_silica_cullet", "washed_silica_cullet_sack.glb"],
	["sponge_pearls_nacre", "pearl_nacre_ambergris_strongbox.glb"],
	["lip_pycnandra_bioash", "pycnandra_nickel_bioash_cask.glb"],
	["fault_cove_nephrite", "nephrite_weregild_crate.glb"],
]

var _skimmers: Array[Dictionary] = []
var _rays: Array[Dictionary] = []
var _herons: Array[Dictionary] = []
var floating_vessels: Array[Dictionary] = [] # [{node, base_y}]
var chime_floats: Array[Dictionary] = [] # [{node, base_y}]
var placed_fauna: Array[Dictionary] = []
var placed_structures: Array[Dictionary] = [] # [{id, class, elev_m, pos}]
var placed_trade_goods: Array[String] = []


func clear_state() -> void:
	_skimmers.clear()
	_rays.clear()
	_herons.clear()
	floating_vessels.clear()
	chime_floats.clear()
	placed_fauna.clear()
	placed_structures.clear()
	placed_trade_goods.clear()


static func _make_eye_mi(pos: Vector3, rad: float, eye_mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = rad
	sph.height = rad * 2.0
	sph.radial_segments = 10
	sph.rings = 6
	mi.mesh = sph
	mi.material_override = eye_mat
	mi.position = pos
	return mi


static func _build_delta_hexapod(species: String, mats: Dictionary) -> Node3D:
	## 6-limbed native Kratorian hexapod (`amberskimmer` 1.4 m stilt-skater, `tarstrider` 0.8 m seep scavenger, `oscularcrab` 0.5 m sponge-symbiote).
	var actor := Node3D.new()
	var is_skim := (species == "amberskimmer")
	var is_crab := (species == "oscularcrab")
	var body_y := 0.72 if is_skim else (0.14 if is_crab else 0.34)
	var bl := 0.62 if is_skim else (0.36 if is_crab else 0.46)
	var bw := 0.14 if is_skim else (0.20 if is_crab else 0.13)
	var cd := Color(0.56, 0.38, 0.16) if is_skim else (Color(0.68, 0.46, 0.32) if is_crab else Color(0.18, 0.16, 0.18))
	var cv := Color(0.28, 0.20, 0.10)

	var torso := OrganicLoft.loft_organic_body([
		[Vector3(0.0, body_y, -bl * 0.5), bw * 0.35, bw * 0.30, bw * 0.25, cd, cv],
		[Vector3(0.0, body_y + 0.03, -bl * 0.1), bw, bw * 0.72, bw * 0.58, cd * 1.1, cv],
		[Vector3(0.0, body_y + 0.02, bl * 0.28), bw * 0.82, bw * 0.65, bw * 0.52, cd, cv],
		[Vector3(0.0, body_y + 0.04, bl * 0.52), bw * 0.45, bw * 0.40, bw * 0.34, cd * 1.1, cv],
	], mats["chitin"], 16, 2)
	actor.add_child(torso)

	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leg_r := 0.82 if is_skim else (0.26 if is_crab else 0.44)
	for li: int in range(3):
		var z_off := (-0.28 + float(li) * 0.28) * bl
		var z_foot := (-0.55 + float(li) * 0.55) * leg_r
		for s: float in [-1.0, 1.0]:
			var hip := Vector3(s * bw * 0.8, body_y, z_off)
			var knee := Vector3(s * leg_r * 0.58, body_y + (0.20 if is_skim else 0.08), z_off + z_foot * 0.4)
			var foot := Vector3(s * leg_r, 0.01, z_foot)
			OrganicLoft.append_tube_to_st(st_l, [hip, knee, foot], [0.024, 0.016, 0.012], [cv, cd, cv], 6, 1)
			if is_skim:
				# Snowshoe hydrofuge tarsal skate pad for gliding over thixotropic blue-clay mires!
				OrganicLoft.append_blade_or_petal_to_st(st_l, foot, Vector3(0.0, 0.0, 1.0), 0.16, 0.09, 0.01, 0.0, cd, cd * 1.2)
	for se: float in [-1.0, 1.0]:
		actor.add_child(_make_eye_mi(Vector3(se * bw * 0.42, body_y + 0.06, bl * 0.50), 0.016, mats["cornea_eye"]))
	st_l.generate_tangents()
	var lmi := MeshInstance3D.new()
	var lm := st_l.commit()
	if lm.get_surface_count() > 0:
		lm.surface_set_material(0, mats["chitin"])
	lmi.mesh = lm
	actor.add_child(lmi)
	return actor


static func _build_delta_vertebrate(species: String, mats: Dictionary) -> Node3D:
	var actor := Node3D.new()
	if species == "byssusray":
		# 1.8 m winged Shell-Cracker Plume Ray
		var cd := Color(0.36, 0.32, 0.24)
		var cv := Color(0.78, 0.75, 0.68)
		var disc := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.06, -1.05), 0.018, 0.018, 0.014, cd, cv],
			[Vector3(0.0, 0.08, -0.38), 0.12, 0.06, 0.04, cd, cv],
			[Vector3(0.0, 0.10, 0.05), 0.86, 0.09, 0.05, cd, cv],
			[Vector3(0.0, 0.10, 0.48), 0.48, 0.07, 0.04, cd, cv],
			[Vector3(0.0, 0.09, 0.74), 0.12, 0.04, 0.03, cd, cv],
		], mats["fauna_hide"], 20, 3)
		actor.add_child(disc)
		for se: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(se * 0.14, 0.16, 0.44), 0.018, mats["cornea_eye"]))
		return actor

	if species == "mudfish":
		# 0.35 m pectoral-walking amphibious Delta Mudfish
		var mf := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.04, -0.20), 0.014, 0.035, 0.018, Color(0.28, 0.32, 0.24), Color(0.54, 0.52, 0.42)],
			[Vector3(0.0, 0.05, -0.02), 0.048, 0.046, 0.032, Color(0.32, 0.36, 0.26), Color(0.58, 0.56, 0.46)],
			[Vector3(0.0, 0.06, 0.14), 0.045, 0.042, 0.030, Color(0.34, 0.38, 0.28), Color(0.58, 0.56, 0.46)],
		], mats["fauna_hide"], 14, 2)
		actor.add_child(mf)
		for se2: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(se2 * 0.024, 0.10, 0.13), 0.011, mats["cornea_eye"]))
		return actor

	# `riaheron`: 1.1 m Plume-Stalker Spoonbill wading bird
	var cp := Color(0.88, 0.84, 0.82)
	var cw := Color(0.78, 0.54, 0.56)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.58, -0.26), 0.05, 0.04, 0.03, cw, cp],
		[Vector3(0.0, 0.62, 0.0), 0.14, 0.13, 0.11, cw, cp],
		[Vector3(0.0, 0.72, 0.20), 0.09, 0.09, 0.08, cp, cp],
		[Vector3(0.0, 0.98, 0.28), 0.055, 0.055, 0.05, cp, cp],
		[Vector3(0.0, 0.94, 0.56), 0.042, 0.014, 0.012, Color(0.24, 0.22, 0.20), Color(0.24, 0.22, 0.20)], # spatulate spoonbill!
	], mats["fauna_hide"], 16, 2)
	actor.add_child(body)
	var st_hl := SurfaceTool.new()
	st_hl.begin(Mesh.PRIMITIVE_TRIANGLES)
	for hs: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st_hl, [Vector3(hs * 0.07, 0.58, 0.02), Vector3(hs * 0.08, 0.30, -0.02), Vector3(hs * 0.08, 0.0, 0.04)], [0.022, 0.016, 0.012], [Color(0.26, 0.24, 0.24), Color(0.26, 0.24, 0.24), Color(0.22, 0.20, 0.20)], 6, 1)
		actor.add_child(_make_eye_mi(Vector3(hs * 0.045, 0.99, 0.30), 0.011, mats["cornea_eye"]))
	st_hl.generate_tangents()
	var hl_mi := MeshInstance3D.new()
	var hlm := st_hl.commit()
	if hlm.get_surface_count() > 0:
		hlm.surface_set_material(0, mats["fauna_hide"])
	hl_mi.mesh = hlm
	actor.add_child(hl_mi)
	return actor


static func _build_ephemeral_bamboo_rack(kind: String, mats: Dictionary) -> Node3D:
	## Sacrificial ephemeral bamboo sponge-drying rack (`sponge_rack`), `ria-amber` washing sluice (`amber_sluice`),
	## or acoustic tsunami-drawdown float-chime (`drawdown_chime`) — `class = "work_rig"` (NEVER a permanent building!).
	var rig := Node3D.new()
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cb := Color(0.62, 0.56, 0.34)
	if kind == "sponge_rack":
		for sx: float in [-1.8, 1.8]:
			OrganicLoft.append_tube_to_st(st_b, [Vector3(sx, -0.25, -0.7), Vector3(sx, 2.25, 0.0)], [0.065, 0.05], [cb * 0.8, cb], 7, 1)
			OrganicLoft.append_tube_to_st(st_b, [Vector3(sx, -0.25, 0.7), Vector3(sx, 2.25, 0.0)], [0.065, 0.05], [cb * 0.8, cb], 7, 1)
		for ry: float in [1.15, 1.75, 2.20]:
			OrganicLoft.append_tube_to_st(st_b, [Vector3(-2.1, ry, 0.0), Vector3(2.1, ry, 0.0)], [0.048, 0.048], [cb, cb], 7, 1)
		st_b.generate_tangents()
		var r_mi := MeshInstance3D.new()
		var rm := st_b.commit()
		if rm.get_surface_count() > 0:
			rm.surface_set_material(0, mats["bamboo"])
		r_mi.mesh = rm
		rig.add_child(r_mi)
		# Hung drying demosponges
		var st_sp := SurfaceTool.new()
		st_sp.begin(Mesh.PRIMITIVE_TRIANGLES)
		for hi: int in range(5):
			var hx := -1.4 + float(hi) * 0.7
			OrganicLoft.append_foliage_cluster_to_st(st_sp, Vector3(hx, 1.52, 0.0), 0.24, 0.28, Color(0.58, 0.38, 0.20), Color(0.80, 0.62, 0.34), 21 + hi, 3)
		st_sp.generate_tangents()
		var sp_mi := MeshInstance3D.new()
		var spm := st_sp.commit()
		if spm.get_surface_count() > 0:
			spm.surface_set_material(0, mats["sponge_chimney"])
		sp_mi.mesh = spm
		rig.add_child(sp_mi)
		return rig

	if kind == "amber_sluice":
		for lx: float in [-1.6, 1.6]:
			for lz: float in [-0.42, 0.42]:
				var top_h := 1.45 if lx < 0.0 else 0.95
				OrganicLoft.append_tube_to_st(st_b, [Vector3(lx, -0.25, lz), Vector3(lx, top_h, lz)], [0.055, 0.048], [cb * 0.8, cb], 7, 1)
		# Inclined riffle trough
		OrganicLoft.append_tube_to_st(st_b, [Vector3(-1.8, 1.42, 0.0), Vector3(1.8, 0.92, 0.0)], [0.38, 0.34], [cb * 0.9, cb], 8, 1)
		st_b.generate_tangents()
		var sl_mi := MeshInstance3D.new()
		var slm := st_b.commit()
		if slm.get_surface_count() > 0:
			slm.surface_set_material(0, mats["bamboo"])
		sl_mi.mesh = slm
		rig.add_child(sl_mi)
		return rig

	# `drawdown_chime`: Tripod bamboo tower suspending bronze & shell warning chimes + vertical float rod!
	for ai: int in range(3):
		var ang := float(ai) / 3.0 * TAU
		OrganicLoft.append_tube_to_st(st_b, [Vector3(cos(ang) * 1.15, -0.35, sin(ang) * 1.15), Vector3(0.0, 3.6, 0.0)], [0.065, 0.045], [cb * 0.8, cb], 7, 1)
	st_b.generate_tangents()
	var tr_mi := MeshInstance3D.new()
	var trm := st_b.commit()
	if trm.get_surface_count() > 0:
		trm.surface_set_material(0, mats["bamboo"])
	tr_mi.mesh = trm
	rig.add_child(tr_mi)

	var fl_rod := Node3D.new()
	fl_rod.name = "DrawdownWarningFloatRod"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.22
	cyl.bottom_radius = 0.22
	cyl.height = 0.95
	cyl.material = mats["bronze"]
	var c_mi := MeshInstance3D.new()
	c_mi.mesh = cyl
	c_mi.position.y = 2.2
	fl_rod.add_child(c_mi)
	rig.add_child(fl_rod)
	return rig


static func _build_delta_vessel(is_palace_barge: bool, mats: Dictionary) -> Node3D:
	## Moored `bp_delta_skiff` (`4.8 m` tarred bamboo/plank skiff) or `riaWestPalaceBarge` (`12.5 m` gilded/canopied Ria Sound barge).
	var boat := Node3D.new()
	var hl := 6.2 if is_palace_barge else 2.4
	var hw := 1.65 if is_palace_barge else 0.68
	var c_hull := Color(0.46, 0.24, 0.14) if is_palace_barge else Color(0.22, 0.18, 0.15)
	var hull_mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.55, -hl), 0.08, 0.26, 0.12, c_hull, c_hull * 0.7],
		[Vector3(0.0, 0.24, -hl * 0.55), hw * 0.82, 0.34, 0.22, c_hull, c_hull * 0.7],
		[Vector3(0.0, 0.20, 0.0), hw, 0.36, 0.24, c_hull, c_hull * 0.7],
		[Vector3(0.0, 0.24, hl * 0.55), hw * 0.80, 0.34, 0.22, c_hull, c_hull * 0.7],
		[Vector3(0.0, 0.62, hl), 0.08, 0.28, 0.12, c_hull, c_hull * 0.7],
	], mats["bark"], 18, 2)
	hull_mi.name = "VesselHull"
	boat.add_child(hull_mi)

	if is_palace_barge:
		var pav := MeshInstance3D.new()
		pav.name = "RiaPalaceBargeCanopy"
		var bm := BoxMesh.new()
		bm.size = Vector3(2.3, 1.85, 5.4)
		bm.material = mats["bamboo"]
		pav.mesh = bm
		pav.position.y = 1.25
		boat.add_child(pav)
		var roof := MeshInstance3D.new()
		var pry := PrismMesh.new()
		pry.size = Vector3(2.8, 1.05, 6.2)
		pry.material = mats["bronze"]
		roof.mesh = pry
		roof.position.y = 2.68
		boat.add_child(roof)
	return boat


func populate_fauna_and_works(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	sponge_positions: Array[Vector3],
	seep_centers: Array[Vector2],
	ria_protos: Dictionary,
	shorekin_protos: Dictionary,
	mats: Dictionary,
	trade_cache: Dictionary
) -> Dictionary:
	clear_state()
	var root_fw := Node3D.new()
	root_fw.name = "DoubleDeltaFaunaAndHumanWorks"
	parent.add_child(root_fw)

	var st_rng := KRand.Stream.new(0x5D1A00 + station_id.hash() % 997)

	# 1. All 6 Endemic Fauna (`amberskimmer`, `oscularcrab`, `byssusray`, `tarstrider`, `mudfish`, `riaheron`)
	for si: int in range(6):
		var sx := st_rng.range_f(-160.0, 140.0)
		var sz := st_rng.range_f(-150.0, 150.0)
		if station_id == "throat":
			sx = st_rng.range_f(-160.0, 8.0)
		elif station_id == "lip":
			sx = st_rng.range_f(48.0, 220.0)
		var sy := maxf(float(sampler.call("terrain_h", sx, sz)), float(sampler.call("water_h", sx, sz)))
		var skim := _build_delta_hexapod("amberskimmer", mats)
		skim.name = "StiltAmberSkimmer_%d" % si
		skim.position = Vector3(sx, sy, sz)
		root_fw.add_child(skim)
		_skimmers.append({"node": skim, "ctr": Vector3(sx, sy, sz), "rad": 6.5 + float(si) * 1.4, "ph": float(si) * 1.1})
		placed_fauna.append({"species": "amberskimmer", "pos": skim.position, "clade": "hexapod"})

	var n_crabs := mini(8, sponge_positions.size())
	for ci: int in range(maxi(3, n_crabs)):
		var cp := sponge_positions[ci] if ci < sponge_positions.size() else Vector3(24.0 + float(ci) * 8.0, float(sampler.call("terrain_h", 24.0 + float(ci) * 8.0, -18.0)), -18.0)
		var crab := _build_delta_hexapod("oscularcrab", mats)
		crab.name = "OscularSpongeCrab_%d" % ci
		crab.position = cp + Vector3(0.25, 0.38, 0.15)
		crab.rotation.y = float(ci) * 1.8
		root_fw.add_child(crab)
		placed_fauna.append({"species": "oscularcrab", "pos": crab.position, "clade": "hexapod"})

	for ri: int in range(4):
		var rx := -115.0 + float(ri) * 28.0
		var rz := -10.0 + float(ri) * 16.0
		if station_id == "lip":
			rz = -60.0 + float(ri) * 40.0
			rx = -18.0 + 0.12 * rz
		elif station_id == "bitumen":
			rx = -80.0 + float(ri) * 45.0
			rz = -0.30 * rx - 8.0
		var rw := float(sampler.call("water_h", rx, rz))
		var ry := (rw - 0.35) if rw > -1e8 else (float(sampler.call("terrain_h", rx, rz)) + 0.05)
		var ray := _build_delta_vertebrate("byssusray", mats)
		ray.name = "ShellCrackerPlumeRay_%d" % ri
		ray.position = Vector3(rx, ry, rz)
		root_fw.add_child(ray)
		_rays.append({"node": ray, "ctr": Vector3(rx, ry, rz), "ph": float(ri) * 1.6})
		placed_fauna.append({"species": "byssusray", "pos": ray.position, "clade": "chondrichthyes"})

	for ti: int in range(4):
		var tp2 := seep_centers[ti % seep_centers.size()] if not seep_centers.is_empty() else Vector2(-42.0 + float(ti) * 26.0, -24.0 + float(ti) * 14.0)
		var ta := float(ti) * 1.5
		var tx := tp2.x + cos(ta) * (23.5 if not seep_centers.is_empty() else 4.0)
		var tz := tp2.y + sin(ta) * (23.5 if not seep_centers.is_empty() else 4.0)
		var ts := _build_delta_hexapod("tarstrider", mats)
		ts.name = "BitumenSeepTarStrider_%d" % ti
		ts.position = Vector3(tx, float(sampler.call("terrain_h", tx, tz)), tz)
		ts.rotation.y = -ta
		root_fw.add_child(ts)
		placed_fauna.append({"species": "tarstrider", "pos": ts.position, "clade": "hexapod"})

	for mi: int in range(6):
		var mx := -48.0 + float(mi) * 22.0
		var mz := 28.0 - float(mi) * 12.0
		if station_id == "lip":
			mx = 68.0 + float(mi) * 14.0
		var mf := _build_delta_vertebrate("mudfish", mats)
		mf.name = "DeltaMudfish_%d" % mi
		mf.position = Vector3(mx, float(sampler.call("terrain_h", mx, mz)), mz)
		mf.rotation.y = float(mi) * 1.3
		root_fw.add_child(mf)
		placed_fauna.append({"species": "mudfish", "pos": mf.position, "clade": "osteichthyes"})

	for hi: int in range(5):
		var hx := -36.0 + float(hi) * 32.0
		var hz := -44.0 + float(hi) * 22.0
		if station_id == "throat" and hi >= 3:
			hx = 242.0 + float(hi) * 10.0
		elif station_id == "lip":
			hx = 62.0 + float(hi) * 18.0
		var hy := maxf(float(sampler.call("terrain_h", hx, hz)), float(sampler.call("water_h", hx, hz)))
		var heron := _build_delta_vertebrate("riaheron", mats)
		heron.name = "PlumeStalkerRiaHeron_%d" % hi
		heron.position = Vector3(hx, hy, hz)
		heron.rotation.y = float(hi) * 1.9
		root_fw.add_child(heron)
		_herons.append({"node": heron, "ph": float(hi) * 1.4})
		placed_fauna.append({"species": "riaheron", "pos": heron.position, "clade": "aves"})

	# 2. Ephemeral Delta Harvesting Rigs (`class = "work_rig"`, NEVER permanent buildings `< +45 m`!) + Moored Skiffs!
	var cargo_spot := Vector2(-58.0, -48.0)
	if station_id in ["bioherm", "bar", "lip"]:
		var rx0 := -62.0 if station_id == "bioherm" else (24.0 if station_id == "bar" else 98.0)
		var rz0 := -46.0 if station_id == "bioherm" else (32.0 if station_id == "bar" else -36.0)
		for ri2: int in range(2):
			var rpx := rx0 + float(ri2) * 8.5
			var rpz := rz0 + float(ri2) * 4.5
			var rpy := float(sampler.call("terrain_h", rpx, rpz))
			var rack := _build_ephemeral_bamboo_rack("sponge_rack", mats)
			rack.name = "EphemeralBambooSpongeRack_%d" % ri2
			rack.position = Vector3(rpx, rpy, rpz)
			rack.rotation.y = 0.4 + float(ri2) * 0.5
			root_fw.add_child(rack)
			placed_structures.append({"id": rack.name, "class": "work_rig", "elev_m": rpy, "pos": rack.position})

		var ch_x := rx0 - 9.0
		var ch_z := rz0 + 7.0
		var ch_y := float(sampler.call("terrain_h", ch_x, ch_z))
		var chime := _build_ephemeral_bamboo_rack("drawdown_chime", mats)
		chime.name = "AcousticTsunamiDrawdownFloatChime"
		chime.position = Vector3(ch_x, ch_y, ch_z)
		root_fw.add_child(chime)
		var fl_rod := chime.get_node_or_null("DrawdownWarningFloatRod") as Node3D
		if fl_rod != null:
			chime_floats.append({"node": fl_rod, "base_y": fl_rod.position.y})
		placed_structures.append({"id": chime.name, "class": "work_rig", "elev_m": ch_y, "pos": chime.position})
		cargo_spot = Vector2(rx0 + 3.0, rz0 - 4.0)

	elif station_id == "bitumen":
		for si2: int in range(2):
			var slx := -88.0 if si2 == 0 else 114.0
			var slz := 18.0 if si2 == 0 else -40.0
			var sly := float(sampler.call("terrain_h", slx, slz))
			var sluice := _build_ephemeral_bamboo_rack("amber_sluice", mats)
			sluice.name = "PortableBambooAmberSluice_%d" % si2
			sluice.position = Vector3(slx, sly, slz)
			sluice.rotation.y = 0.35
			root_fw.add_child(sluice)
			placed_structures.append({"id": sluice.name, "class": "work_rig", "elev_m": sly, "pos": sluice.position})
		cargo_spot = Vector2(-84.0, 22.0)

	# Moored `bp_delta_skiff`s on every station
	var sk_pos := Vector2(-132.0, -8.0)
	if station_id == "bitumen":
		sk_pos = Vector2(-24.0, -2.0)
	elif station_id == "throat":
		sk_pos = Vector2(-28.0, 184.0)
	elif station_id == "bar":
		sk_pos = Vector2(78.0, -48.0)
	elif station_id == "lip":
		sk_pos = Vector2(28.0, -18.0)
	var sk_w := maxf(0.0, float(sampler.call("water_h", sk_pos.x, sk_pos.y)))
	var skiff := _build_delta_vessel(false, mats)
	skiff.name = "MooredDeltaSkiff_bp_delta_skiff"
	skiff.position = Vector3(sk_pos.x, sk_w, sk_pos.y)
	skiff.rotation.y = 0.52
	root_fw.add_child(skiff)
	floating_vessels.append({"node": skiff, "base_y": sk_w})
	placed_structures.append({"id": skiff.name, "class": "vessel", "elev_m": sk_w, "pos": skiff.position})

	# 3. Permanent `class == "building"` Landmarks STRICTLY `>= +45.0 m` (`throat >= +76 m` Ria Sound Bluff & `lip` `+52.5 m` West Crest)!
	if station_id == "throat":
		# `+41.3 m` Slipway Capstan & Sea-Byssus Workyard (`class = "work_rig"`, zero dwellings `< +45 m`!)
		var sl_y := float(sampler.call("terrain_h", 118.0, -48.0))
		var hoist := _build_ephemeral_bamboo_rack("drawdown_chime", mats)
		hoist.name = "SlipwayCapstanAndByssusWheelWorkyard"
		hoist.position = Vector3(118.0, sl_y, -48.0)
		root_fw.add_child(hoist)
		placed_structures.append({"id": hoist.name, "class": "work_rig", "elev_m": sl_y, "pos": hoist.position})

		# Safe `>= +76.0 m` Loess-Capped Ria Sound Permanent Settlement Bluff (`ra_west_water_gate`, `ra_west_spiral_beacon`, `ra_west_lotus_pavilion`)!
		for b_spec: Array in [
			["ra_west_water_gate", "RiaSoundSafeBluffWaterGate", 254.0, -54.0, -1.57, 0.92],
			["ra_west_spiral_beacon", "RiaSoundSafeBluffSpiralBeacon", 284.0, 46.0, -1.35, 0.92],
			["ra_west_lotus_pavilion", "RiaSoundSafeBluffLotusPavilion", 266.0, -38.0, -1.57, 0.90],
		]:
			var bx := float(b_spec[2])
			var bz := float(b_spec[3])
			var by := float(sampler.call("terrain_h", bx, bz))
			if by >= 65.0:
				var b_inst := KitPbrHydrator.spawn_seated_kit_proto(root_fw, ria_protos, str(b_spec[0]), str(b_spec[1]), bx, bz, float(b_spec[4]), float(b_spec[5]), sampler, mats["limestone"], 0.14)
				if b_inst != null:
					placed_structures.append({"id": str(b_spec[1]), "class": "building", "elev_m": by, "pos": b_inst.position})
		cargo_spot = Vector2(250.0, -46.0)

		# Moored ornate `riaWestPalaceBarge` in the golden Riwa-Wata throat channel!
		var bg_w := maxf(0.0, float(sampler.call("water_h", 12.0, 188.0)))
		var barge := _build_delta_vessel(true, mats)
		barge.name = "MooredRiaWestPalaceBarge"
		barge.position = Vector3(12.0, bg_w, 188.0)
		barge.rotation.y = 1.48
		root_fw.add_child(barge)
		floating_vessels.append({"node": barge, "base_y": bg_w})
		placed_structures.append({"id": barge.name, "class": "vessel", "elev_m": bg_w, "pos": barge.position})

	elif station_id == "lip":
		# `+52.5 m` (`>= +45 m` tsunami-safe!) Shore-Kin `sk_byssus_court` on the West Ultramafic Serpentinite Crest!
		var wx := -258.0
		var wz := -74.0
		var wy := float(sampler.call("terrain_h", wx, wz))
		if wy >= 45.0:
			var sk_b := KitPbrHydrator.spawn_seated_kit_proto(root_fw, shorekin_protos, "sk_byssus_court", "ShoreKinSafeCrestByssusCourt", wx, wz, 0.45, 0.95, sampler, null, 0.14)
			if sk_b != null:
				placed_structures.append({"id": sk_b.name, "class": "building", "elev_m": wy, "pos": sk_b.position})

	# Non-ASCII `KScript` Tide-Trimline Stele (`0` English `Label3D`s!)
	var stele := MeshInstance3D.new()
	stele.name = "RiaDeltaKScriptTrimlineStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.50, 2.10, 0.26), 0.08, mats["limestone"], 881, 14, 10)
	stele.position = Vector3(cargo_spot.x + 2.4, float(sampler.call("terrain_h", cargo_spot.x + 2.4, cargo_spot.y)) - 0.12, cargo_spot.y)
	root_fw.add_child(stele)
	var plq := MeshInstance3D.new()
	var pbx := BoxMesh.new()
	pbx.size = Vector3(0.66, 0.28, 0.04)
	plq.mesh = pbx
	plq.material_override = KScript.qori_plaque_mat("Riwa Wata")
	plq.position = Vector3(0.0, 1.25, 0.28)
	stele.add_child(plq)

	# 4. Wire All 10 Double Delta Trade Goods!
	for gi: int in range(TRADE_GOOD_SPECS.size()):
		var gs: Array = TRADE_GOOD_SPECS[gi]
		var gid := str(gs[0])
		var gpath := "res://data/props/trade/" + str(gs[1])
		var g_inst := KitPbrHydrator.load_runtime_glb_cached(gpath, trade_cache)
		if g_inst == null:
			continue
		g_inst.name = "TradeGood_" + gid
		var ga := float(gi) / float(TRADE_GOOD_SPECS.size()) * TAU
		var gx := cargo_spot.x + cos(ga) * 2.6
		var gz := cargo_spot.y + sin(ga) * 2.6
		g_inst.position = Vector3(gx, float(sampler.call("terrain_h", gx, gz)) - 0.02, gz)
		g_inst.rotation.y = -ga
		root_fw.add_child(g_inst)
		placed_trade_goods.append(gid)

	return {
		"fauna_count": placed_fauna.size(),
		"structures": placed_structures.size(),
		"trade_goods": placed_trade_goods.size(),
	}


func tick_fauna(_delta: float, clock: float, water_offset_m: float) -> void:
	for s_rec: Dictionary in _skimmers:
		var nd := s_rec.get("node") as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var a := clock * 0.55 + float(s_rec["ph"])
		var ctr: Vector3 = s_rec["ctr"]
		var rad := float(s_rec["rad"])
		nd.position = Vector3(ctr.x + cos(a) * rad, maxf(ctr.y, ctr.y + water_offset_m * 0.2), ctr.z + sin(a) * rad)
		nd.rotation.y = -a

	for r_rec: Dictionary in _rays:
		var rnd := r_rec.get("node") as Node3D
		if rnd == null or not is_instance_valid(rnd):
			continue
		var a2 := clock * 0.42 + float(r_rec["ph"])
		var ctr2: Vector3 = r_rec["ctr"]
		rnd.position = ctr2 + Vector3(cos(a2) * 5.5, maxf(-0.8, water_offset_m * 0.5), sin(a2) * 3.5)
		rnd.rotation.y = -a2

	for h_rec: Dictionary in _herons:
		var hnd := h_rec.get("node") as Node3D
		if hnd != null and is_instance_valid(hnd):
			hnd.rotation.x = 0.08 * sin(clock * 1.8 + float(h_rec["ph"]))
