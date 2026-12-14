extends RefCounted
## Greenstep Mixed Native-Hexapod & Terrestrial Fauna Guild (`0` Bioluminescence, High-Poly
## Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte Carapace/Hide
## Roughness >= 0.62, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   1. `veil_swift`        — Curtain-waterfall swift darting across spray veils (`tallwalls`, `gatestep`, `loamstep`)
##   2. `mosshorn`          — 6-limbed mossy basalt-boulder-mimicking hexapod browser (`cloudstep`, `tallwalls`, `headvent`)
##   3. `draught_millipede` — Segmented Vrivolci forge/quay haulage myriapod (`rilleforge`, `loamstep`, `tallwalls`)
##   4. `cypress_glider`    — 6-limbed chiral-canopy gliding hexapod (`cloudstep`, `tallwalls`)
##   5. `burden_beast`      — 6-limbed terrace haulage hexapod (`tallwalls`, `gatestep`, `headvent`)
##   6. `giant_hellbender`  — 1.6 m wrinkled lava-tube rille & paddy salamander (`loamstep`, `rilleforge`, `gatestep`)
##   7. `argali`            — Spiral-horned high-paramo terrace sheep (`headvent`, `cloudstep`)
##   8. `mountain_lion`     — Tawny basalt-riser puma (`cloudstep`, `headvent`, `gatestep`)
## (`godot/greenstep/gs_fauna.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

const HEXAPOD_SPECIES: Array[String] = ["mosshorn", "cypress_glider", "burden_beast"]

var _mats: Dictionary = {}
var _protos: Dictionary = {}
var _active: Array[Dictionary] = []
var _time_s: float = 0.0


func clear_all() -> void:
	_active.clear()


func ensure_materials(repo: String, tf: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo + "/core/materials/library/"
	_mats["moss_carapace"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tf, Color(0.28, 0.44, 0.22), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["chitin_bronze"] = OhSereneFauna.make_pbr(lib + "rock.slate", tf, Color(0.26, 0.23, 0.19), 0.68, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["glider_membrane"] = OhSereneFauna.make_pbr(lib + "bark.lichen", tf, Color(0.36, 0.50, 0.34), 0.76, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["swift_slate"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.20, 0.24, 0.28), 0.72, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["hellbender_skin"] = OhSereneFauna.make_pbr(lib + "rock.tuff", tf, Color(0.30, 0.26, 0.22), 0.64, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["argali_coat"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.50, 0.43, 0.35), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["puma_coat"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.64, 0.49, 0.33), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["horn_keratin"] = OhSereneFauna.make_pbr(lib + "bark.char", tf, Color(0.25, 0.21, 0.17), 0.68, 0.0, Vector3(2.2, 2.2, 2.2), false)

	for mk: String in _mats.keys():
		var sm := _mats[mk] as StandardMaterial3D
		if sm != null:
			sm.vertex_color_use_as_albedo = true
			sm.roughness = maxf(sm.roughness, 0.62)
			sm.emission_enabled = false
			sm.clearcoat_enabled = false

	_build_prototypes()


func _bestiary_for(sp: String) -> Dictionary:
	match sp:
		"veil_swift":
			return KCombatBestiary._spec("veil_swift", "fauna", "lizard", [0.85, 0.24, 0.46])
		"mosshorn":
			return KCombatBestiary._spec("mosshorn", "fauna", "crab", [1.55, 1.38, 2.25])
		"draught_millipede":
			return KCombatBestiary._spec("draught_millipede", "fauna", "crab", [0.95, 0.68, 3.15])
		"cypress_glider":
			return KCombatBestiary._spec("cypress_glider", "fauna", "lizard", [1.25, 0.42, 0.96])
		"burden_beast":
			return KCombatBestiary._spec("burden_beast", "fauna", "grazer", [1.35, 1.65, 2.35])
		"giant_hellbender":
			return KCombatBestiary._spec("giant_hellbender", "fauna", "lizard", [0.54, 0.32, 1.62])
		"argali":
			return KCombatBestiary._spec("argali", "fauna", "grazer", [0.76, 1.32, 1.68])
		_:
			return KCombatBestiary._spec("mountain_lion", "fauna", "cat", [0.56, 0.86, 1.64])


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.84, 0.82, 0.78)

	# 1. 6-Limbed Native Hexapods (`mosshorn`, `burden_beast`, `cypress_glider`)
	for hx_rec: Array in [
		["mosshorn", 1.35, "moss_carapace", true, false],
		["burden_beast", 1.48, "chitin_bronze", false, false],
		["cypress_glider", 0.72, "glider_membrane", false, true],
	]:
		var sp := str(hx_rec[0])
		var sc := float(hx_rec[1])
		var bmat := _mats[str(hx_rec[2])] as Material
		var lmat := _mats["chitin_bronze"] as Material
		var is_boulder := bool(hx_rec[3])
		var is_glider := bool(hx_rec[4])
		var root := Node3D.new()
		root.name = "Proto_" + sp
		var by := (0.58 if is_boulder else 0.72) * sc
		var rx_mid := (0.46 if is_boulder else 0.32) * sc
		var ry_up := (0.42 if is_boulder else 0.30) * sc
		var body_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.08 * sc, -0.72 * sc), 0.08 * sc, 0.07 * sc, 0.06 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, -0.38 * sc), rx_mid * 0.88, ry_up * 0.88, 0.20 * sc, cw, cv],
			[Vector3(0.0, by + 0.06 * sc, 0.04 * sc), rx_mid, ry_up, 0.22 * sc, cw, cv],
			[Vector3(0.0, by + 0.04 * sc, 0.42 * sc), rx_mid * 0.78, ry_up * 0.76, 0.19 * sc, cw, cv],
			[Vector3(0.0, by + 0.10 * sc, 0.68 * sc), 0.15 * sc, 0.14 * sc, 0.12 * sc, cw, cv],
			[Vector3(0.0, by + 0.06 * sc, 0.84 * sc), 0.06 * sc, 0.06 * sc, 0.05 * sc, cw, cv],
		], bmat, 24, 3)
		root.add_child(body_mi)

		if is_boulder:
			# Spiral mossy horn-bosses matching Greenstep's right-handed chiral cloud forest!
			for sgn_h: float in [-1.0, 1.0]:
				var pts_mh: Array[Vector3] = [
					Vector3(sgn_h * 0.12 * sc, by + 0.16 * sc, 0.66 * sc),
					Vector3(sgn_h * 0.28 * sc, by + 0.34 * sc, 0.78 * sc),
					Vector3(sgn_h * 0.20 * sc, by + 0.44 * sc, 0.92 * sc),
				]
				var rads_mh: Array[float] = [0.065 * sc, 0.042 * sc, 0.016 * sc]
				var cols_mh: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(root, pts_mh, rads_mh, cols_mh, bmat, 10, 3)

		if is_glider:
			for sgn_g: float in [-1.0, 1.0]:
				var gp := Node3D.new()
				gp.name = "WingL" if sgn_g < 0.0 else "WingR"
				gp.position = Vector3(sgn_g * 0.22 * sc, by + 0.04 * sc, 0.04 * sc)
				var pts_gw: Array[Vector3] = [
					Vector3(-sgn_g * 0.05 * sc, 0.0, 0.0),
					Vector3(sgn_g * 0.48 * sc, 0.03 * sc, -0.04 * sc),
					Vector3(sgn_g * 0.88 * sc, -0.02 * sc, -0.18 * sc),
				]
				var rads_gw: Array[float] = [0.22 * sc, 0.18 * sc, 0.05 * sc]
				var cols_gw: Array[Color] = [cw, cw, cv]
				var gmi := OrganicLoft.build_continuous_limb(gp, pts_gw, rads_gw, cols_gw, bmat, 12, 3)
				gmi.scale.y = 0.18
				root.add_child(gp)

		# 6 continuous articulated hexapod limbs (3 pairs)
		var z_pairs := [0.36, 0.02, -0.34]
		for pi: int in range(3):
			for sgn_l: float in [-1.0, 1.0]:
				var idx := pi * 2 + (0 if sgn_l < 0.0 else 1)
				var lp := Node3D.new()
				lp.name = "Leg_%d" % idx
				lp.position = Vector3(sgn_l * rx_mid * 0.76, by - 0.06 * sc, float(z_pairs[pi]) * sc)
				var pts_hx: Array[Vector3] = [
					Vector3(-sgn_l * 0.04 * sc, 0.06 * sc, 0.0),
					Vector3(sgn_l * 0.22 * sc, 0.04 * sc, 0.02 * sc),
					Vector3(sgn_l * 0.28 * sc, -by + 0.02 * sc, 0.0),
				]
				var rads_hx: Array[float] = [0.072 * sc, 0.054 * sc, 0.036 * sc]
				var cols_hx: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(lp, pts_hx, rads_hx, cols_hx, lmat, 10, 3)
				root.add_child(lp)
		_protos[sp] = root

	# 2. `draught_millipede` — Segmented bronze-chitin Vrivolci haulage myriapod (`3.1 m` long!)
	var droot := Node3D.new()
	droot.name = "Proto_draught_millipede"
	var cmat := _mats["chitin_bronze"] as Material
	var dm_stations: Array = []
	for si: int in range(11):
		var u := float(si) / 10.0
		var pz := lerpf(-1.45, 1.45, u)
		var tap := sin(clampf(u * PI, 0.14, PI - 0.14))
		var rx := 0.12 + 0.28 * tap
		var ry := 0.10 + 0.24 * tap
		dm_stations.append([Vector3(0.0, 0.34 + 0.03 * sin(u * 18.0), pz), rx, ry, 0.14, cw, cv])
	droot.add_child(OrganicLoft.loft_organic_body(dm_stations, cmat, 22, 3))
	for pair_i: int in range(8):
		var lz := lerpf(-1.12, 1.12, float(pair_i) / 7.0)
		for sgn_d: float in [-1.0, 1.0]:
			var dlp := Node3D.new()
			dlp.name = "Leg_%d" % (pair_i * 2 + (0 if sgn_d < 0.0 else 1))
			dlp.position = Vector3(sgn_d * 0.28, 0.26, lz)
			var pts_dl: Array[Vector3] = [
				Vector3(-sgn_d * 0.04, 0.04, 0.0),
				Vector3(sgn_d * 0.16, -0.06, 0.0),
				Vector3(sgn_d * 0.20, -0.26, 0.0),
			]
			var rads_dl: Array[float] = [0.045, 0.034, 0.022]
			var cols_dl: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(dlp, pts_dl, rads_dl, cols_dl, cmat, 8, 2)
			droot.add_child(dlp)
	_protos["draught_millipede"] = droot

	# 3. `giant_hellbender` — 1.6 m flattened rille-stream & paddy salamander
	var hroot := Node3D.new()
	hroot.name = "Proto_giant_hellbender"
	var hmat := _mats["hellbender_skin"] as Material
	hroot.add_child(OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.12, -0.82), 0.03, 0.09, 0.06, cw, cv],
		[Vector3(0.0, 0.13, -0.42), 0.10, 0.11, 0.07, cw, cv],
		[Vector3(0.0, 0.15, 0.04), 0.23, 0.11, 0.08, cw, cv],
		[Vector3(0.0, 0.15, 0.44), 0.22, 0.10, 0.08, cw, cv],
		[Vector3(0.0, 0.14, 0.72), 0.18, 0.08, 0.06, cw, cv],
		[Vector3(0.0, 0.13, 0.84), 0.10, 0.05, 0.04, cw, cv],
	], hmat, 20, 3))
	for li_h: int in range(4):
		var sgn_hb := -1.0 if (li_h % 2 == 0) else 1.0
		var hz := 0.34 if li_h < 2 else -0.24
		var hlp := Node3D.new()
		hlp.name = "Leg_%d" % li_h
		hlp.position = Vector3(sgn_hb * 0.18, 0.12, hz)
		var pts_hb: Array[Vector3] = [
			Vector3(-sgn_hb * 0.03, 0.02, 0.0),
			Vector3(sgn_hb * 0.14, -0.04, 0.04),
			Vector3(sgn_hb * 0.20, -0.12, 0.06),
		]
		var rads_hb: Array[float] = [0.052, 0.040, 0.030]
		var cols_hb: Array[Color] = [cw, cw, cv]
		OrganicLoft.build_continuous_limb(hlp, pts_hb, rads_hb, cols_hb, hmat, 8, 2)
		hroot.add_child(hlp)
	_protos["giant_hellbender"] = hroot

	# 4. `veil_swift` — Scythe-winged waterfall swift
	var sroot := Node3D.new()
	sroot.name = "Proto_veil_swift"
	var smat := _mats["swift_slate"] as Material
	sroot.add_child(OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.24, -0.26), 0.06, 0.02, 0.02, cw, cv],
		[Vector3(0.0, 0.24, -0.06), 0.09, 0.08, 0.07, cw, cv],
		[Vector3(0.0, 0.25, 0.10), 0.10, 0.09, 0.08, cw, cv],
		[Vector3(0.0, 0.26, 0.24), 0.04, 0.04, 0.04, cw, cv],
	], smat, 18, 3))
	for sgn_s: float in [-1.0, 1.0]:
		var swp := Node3D.new()
		swp.name = "WingL" if sgn_s < 0.0 else "WingR"
		swp.position = Vector3(sgn_s * 0.08, 0.25, 0.06)
		var pts_sw: Array[Vector3] = [
			Vector3(-sgn_s * 0.03, 0.0, 0.0),
			Vector3(sgn_s * 0.34, 0.04, -0.06),
			Vector3(sgn_s * 0.72, 0.01, -0.26),
		]
		var rads_sw: Array[float] = [0.075, 0.052, 0.015]
		var cols_sw: Array[Color] = [cw, cw, cv]
		var swmi := OrganicLoft.build_continuous_limb(swp, pts_sw, rads_sw, cols_sw, smat, 10, 3)
		swmi.scale.y = 0.22
		sroot.add_child(swp)
	_protos["veil_swift"] = sroot

	# 5. Terrestrial Quadrupeds (`argali`, `mountain_lion`)
	for tq_rec: Array in [
		["argali", 1.16, "argali_coat", true],
		["mountain_lion", 1.04, "puma_coat", false],
	]:
		var sp2 := str(tq_rec[0])
		var sc2 := float(tq_rec[1])
		var qmat := _mats[str(tq_rec[2])] as Material
		var kmat := _mats["horn_keratin"] as Material
		var qroot := Node3D.new()
		qroot.name = "Proto_" + sp2
		var by2 := 0.70 * sc2
		var tail_z := (-0.88 if sp2 == "mountain_lion" else -0.58) * sc2
		qroot.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 - 0.14 * sc2, tail_z), 0.04 * sc2, 0.04 * sc2, 0.04 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.02 * sc2, -0.34 * sc2), 0.22 * sc2, 0.24 * sc2, 0.22 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.05 * sc2, 0.18 * sc2), 0.24 * sc2, 0.27 * sc2, 0.24 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.22 * sc2, 0.44 * sc2), 0.13 * sc2, 0.14 * sc2, 0.13 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.30 * sc2, 0.62 * sc2), 0.11 * sc2, 0.11 * sc2, 0.10 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.25 * sc2, 0.76 * sc2), 0.06 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
		], qmat, 22, 3))
		if bool(tq_rec[3]):
			for hs: float in [-1.0, 1.0]:
				var pts_ah: Array[Vector3] = [
					Vector3(hs * 0.06 * sc2, by2 + 0.34 * sc2, 0.58 * sc2),
					Vector3(hs * 0.24 * sc2, by2 + 0.48 * sc2, 0.42 * sc2),
					Vector3(hs * 0.28 * sc2, by2 + 0.24 * sc2, 0.56 * sc2),
				]
				var rads_ah: Array[float] = [0.055 * sc2, 0.040 * sc2, 0.018 * sc2]
				var cols_ah: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(qroot, pts_ah, rads_ah, cols_ah, kmat, 10, 3)
		var lxz := [Vector2(-0.16, 0.22), Vector2(0.16, 0.22), Vector2(-0.16, -0.26), Vector2(0.16, -0.26)]
		for li2: int in range(4):
			var lv2: Vector2 = lxz[li2]
			var lp2 := Node3D.new()
			lp2.name = "Leg_%d" % li2
			lp2.position = Vector3(lv2.x * sc2, by2 - 0.08 * sc2, lv2.y * sc2)
			var pts_ql: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc2, 0.0),
				Vector3(0.0, -0.28 * sc2, -0.04 * sc2 if li2 >= 2 else 0.03 * sc2),
				Vector3(0.0, -0.62 * sc2, 0.02 * sc2),
			]
			var rads_ql: Array[float] = [0.078 * sc2, 0.048 * sc2, 0.038 * sc2]
			var cols_ql: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp2, pts_ql, rads_ql, cols_ql, qmat, 12, 3)
			qroot.add_child(lp2)
		_protos[sp2] = qroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "GreenstepFauna"
	parent.add_child(grp)

	var roster: Array = []
	match station_id:
		"tallwalls":
			roster = [["veil_swift", 6], ["mosshorn", 3], ["burden_beast", 2], ["cypress_glider", 3], ["draught_millipede", 2]]
		"gatestep":
			roster = [["veil_swift", 6], ["burden_beast", 3], ["giant_hellbender", 3], ["mountain_lion", 2]]
		"loamstep":
			roster = [["draught_millipede", 3], ["giant_hellbender", 4], ["veil_swift", 4]]
		"rilleforge":
			roster = [["draught_millipede", 4], ["giant_hellbender", 4]]
		"cloudstep":
			roster = [["mosshorn", 5], ["cypress_glider", 5], ["argali", 3], ["mountain_lion", 2]]
		_:
			roster = [["argali", 5], ["mosshorn", 3], ["burden_beast", 2], ["mountain_lion", 2]]

	var rng := KRand.Stream.new(0x4753464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hexapods := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := sp in ["veil_swift", "cypress_glider"]
		var is_hex := HEXAPOD_SPECIES.has(sp)
		var bspec := _bestiary_for(sp)
		var placed := 0
		var box_r := 52.0 if station_id == "rilleforge" else 170.0
		for _try_i: int in range(n_sp * 16):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * box_r
			var pz := (rng.next() * 2.0 - 1.0) * box_r
			if station_id == "rilleforge":
				px = clampf(px, -13.0, 13.0)
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if not is_flyer and sp != "giant_hellbender":
				if wy > py - 0.12:
					continue
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
				if nrm.y < 0.72:
					continue

			var inst := proto.duplicate() as Node3D
			inst.name = "GsFauna_%s_%d" % [sp, placed]
			var base_y := (maxf(py, wy) + 6.5 + 8.0 * rng.next()) if is_flyer else py
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = rng.next() * TAU
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "native_hexapod" if is_hex else ("native_myriapod" if sp == "draught_millipede" else "terrestrial"))
			inst.set_meta("hexapod", is_hex)
			inst.set_meta("bestiary_spec", bspec)
			grp.add_child(inst)

			var legs: Array[Node3D] = []
			for ch: Node in inst.get_children():
				if ch is Node3D and (ch.name.begins_with("Leg_") or ch.name.begins_with("Wing")):
					legs.append(ch as Node3D)

			_active.append({
				"node": inst,
				"sp": sp,
				"flyer": is_flyer,
				"home": Vector2(px, pz),
				"rad": (4.0 if station_id == "rilleforge" else 13.0) + 9.0 * rng.next(),
				"spd": (1.15 if sp == "veil_swift" else 0.38) + 0.22 * rng.next(),
				"ph": rng.next() * TAU,
				"agl": base_y - maxf(py, wy),
				"legs": legs,
				"sampler": sampler,
			})
			placed += 1
			total += 1
			if is_hex:
				hexapods += 1
		counts[sp] = placed

	return {
		"total_fauna": total,
		"species_counts": counts,
		"hexapod_count": hexapods,
	}


func tick(dt: float) -> void:
	_time_s += dt
	for rec: Dictionary in _active:
		var nd := rec["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var sampler: RefCounted = rec["sampler"]
		var hm: Vector2 = rec["home"]
		var rad := float(rec["rad"])
		var spd := float(rec["spd"])
		var ph := float(rec["ph"])
		var ang := _time_s * spd * 0.24 + ph
		var nx := hm.x + cos(ang) * rad
		var nz := hm.y + sin(ang * 0.85) * rad
		var gy := float(sampler.call("terrain_h", nx, nz))
		var wy := float(sampler.call("water_h", nx, nz))
		if bool(rec["flyer"]):
			nd.position = Vector3(nx, maxf(gy, wy) + float(rec["agl"]) + sin(_time_s * 2.1 + ph) * 0.8, nz)
			nd.rotation.y = atan2(-sin(ang) * rad, cos(ang * 0.85) * rad * 0.85)
			var wings: Array = rec["legs"]
			for wi: int in range(wings.size()):
				var wp := wings[wi] as Node3D
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sgn * sin(_time_s * 6.8 + ph) * 0.36
		else:
			if wy <= gy - 0.10 or str(rec["sp"]) == "giant_hellbender":
				var prev := Vector2(nd.position.x, nd.position.z)
				nd.position = Vector3(nx, gy, nz)
				var dv := Vector2(nx, nz) - prev
				if dv.length_squared() > 1e-6:
					nd.rotation.y = atan2(dv.x, dv.y)
			var legs: Array = rec["legs"]
			for li: int in range(legs.size()):
				var lp := legs[li] as Node3D
				var lph := float(li % 3) * (TAU / 3.0)
				lp.rotation.x = sin(_time_s * 4.4 + ph + lph) * 0.22
