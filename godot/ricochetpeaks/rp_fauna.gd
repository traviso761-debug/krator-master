extends RefCounted
## Ricochet Peaks 100%-Terrestrial Boreal Archipelago Fauna Guild (`0` Hexapods, `0` Bioluminescence,
## High-Poly Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte Hide/Plumage
## Roughness >= 0.62, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   1. `crater_caribou`   — Broad-antlered boreal herd (`ringlake`, `notch`, `glasssheet`)
##   2. `suevite_lynx`     — Tufted-ear silver-spotted crater felid (`ringlake`, `notch`, `glasssheet`)
##   3. `thermal_macaque`  — Snow-furred primate soaking around hydrothermal pools (`vents`, `ringlake`)
##   4. `moat_trout`       — Annular crater-lake salmonid swimming below `water_h` (`ringlake`, `notch`, `vents`)
##   5. `notch_raven`      — High-crater corvid soaring Venturi passes (`notch`, `ringlake`, `highbowl`)
##   6. `yuni_pack_mule`   — Boreal-Yuni homestead & Geomancer assay equid (`ringlake`, `vents`, `glasssheet`)
## (`godot/ricochetpeaks/rp_fauna.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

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
	_mats["caribou_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.46, 0.39, 0.32), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["lynx_pelt"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.62, 0.58, 0.52), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["macaque_coat"] = OhSereneFauna.make_pbr(lib + "fur.sheep", tf, Color(0.66, 0.58, 0.48), 0.84, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["macaque_face"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.74, 0.38, 0.34), 0.74, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["trout_scale"] = OhSereneFauna.make_pbr(lib + "rock.slate", tf, Color(0.32, 0.44, 0.42), 0.64, 0.04, Vector3(2.6, 2.6, 2.6), false)
	_mats["raven_feather"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.14, 0.15, 0.18), 0.70, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["mule_coat"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.42, 0.33, 0.25), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["antler_bone"] = OhSereneFauna.make_pbr(lib + "bark.birch", tf, Color(0.76, 0.71, 0.62), 0.72, 0.0, Vector3(2.2, 2.2, 2.2), false)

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
		"crater_caribou":
			return KCombatBestiary._spec("crater_caribou", "fauna", "grazer", [0.82, 1.55, 1.95])
		"suevite_lynx":
			return KCombatBestiary._spec("suevite_lynx", "fauna", "cat", [0.46, 0.72, 1.18])
		"thermal_macaque":
			return KCombatBestiary._spec("thermal_macaque", "fauna", "cat", [0.48, 0.78, 0.66])
		"moat_trout":
			return KCombatBestiary._spec("moat_trout", "fauna", "lizard", [0.22, 0.26, 0.68])
		"notch_raven":
			return KCombatBestiary._spec("notch_raven", "fauna", "lizard", [1.18, 0.34, 0.66])
		_:
			return KCombatBestiary._spec("yuni_pack_mule", "fauna", "grazer", [0.76, 1.48, 1.88])


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.86, 0.84, 0.80)

	# 1. Terrestrial Quadrupeds (`crater_caribou`, `suevite_lynx`, `yuni_pack_mule`) — 4 legs, 0 hexapods!
	for q_rec: Array in [
		["crater_caribou", 1.24, "caribou_hide", true],
		["suevite_lynx", 0.76, "lynx_pelt", false],
		["yuni_pack_mule", 1.20, "mule_coat", false],
	]:
		var sp := str(q_rec[0])
		var sc := float(q_rec[1])
		var bmat := _mats[str(q_rec[2])] as Material
		var amat := _mats["antler_bone"] as Material
		var has_antlers := bool(q_rec[3])
		var root := Node3D.new()
		root.name = "Proto_" + sp
		var by := 0.74 * sc
		var body_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.04 * sc, -0.62 * sc), 0.05 * sc, 0.05 * sc, 0.05 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, -0.34 * sc), 0.23 * sc, 0.25 * sc, 0.23 * sc, cw, cv],
			[Vector3(0.0, by + 0.05 * sc, 0.18 * sc), 0.25 * sc, 0.28 * sc, 0.25 * sc, cw, cv],
			[Vector3(0.0, by + 0.24 * sc, 0.44 * sc), 0.13 * sc, 0.15 * sc, 0.13 * sc, cw, cv],
			[Vector3(0.0, by + 0.34 * sc, 0.62 * sc), 0.11 * sc, 0.11 * sc, 0.10 * sc, cw, cv],
			[Vector3(0.0, by + 0.28 * sc, 0.78 * sc), 0.055 * sc, 0.05 * sc, 0.05 * sc, cw, cv],
		], bmat, 22, 3)
		root.add_child(body_mi)

		if has_antlers:
			for sgn: float in [-1.0, 1.0]:
				var pts_a: Array[Vector3] = [
					Vector3(sgn * 0.06 * sc, by + 0.36 * sc, 0.58 * sc),
					Vector3(sgn * 0.24 * sc, by + 0.66 * sc, 0.44 * sc),
					Vector3(sgn * 0.34 * sc, by + 0.84 * sc, 0.62 * sc),
				]
				var rads_a: Array[float] = [0.038 * sc, 0.028 * sc, 0.014 * sc]
				var cols_a: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(root, pts_a, rads_a, cols_a, amat, 10, 3)
				var pts_t: Array[Vector3] = [
					Vector3(sgn * 0.20 * sc, by + 0.58 * sc, 0.48 * sc),
					Vector3(sgn * 0.18 * sc, by + 0.64 * sc, 0.72 * sc),
				]
				var rads_t: Array[float] = [0.022 * sc, 0.010 * sc]
				var cols_t: Array[Color] = [cw, cw]
				OrganicLoft.build_continuous_limb(root, pts_t, rads_t, cols_t, amat, 8, 2)
		elif sp == "suevite_lynx":
			for sgn_e: float in [-1.0, 1.0]:
				var pts_e: Array[Vector3] = [
					Vector3(sgn_e * 0.07 * sc, by + 0.36 * sc, 0.60 * sc),
					Vector3(sgn_e * 0.10 * sc, by + 0.52 * sc, 0.62 * sc),
				]
				var rads_e: Array[float] = [0.035 * sc, 0.008 * sc]
				var cols_e: Array[Color] = [cw, Color(0.18, 0.18, 0.20)]
				OrganicLoft.build_continuous_limb(root, pts_e, rads_e, cols_e, bmat, 8, 2)

		var leg_xz := [
			Vector2(-0.16, 0.23), Vector2(0.16, 0.23),
			Vector2(-0.16, -0.28), Vector2(0.16, -0.28),
		]
		for li: int in range(4):
			var lv: Vector2 = leg_xz[li]
			var lp := Node3D.new()
			lp.name = "Leg_%d" % li
			lp.position = Vector3(lv.x * sc, by - 0.08 * sc, lv.y * sc)
			var pts_l: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc, 0.0),
				Vector3(0.0, -0.30 * sc, -0.04 * sc if li >= 2 else 0.03 * sc),
				Vector3(0.0, -0.66 * sc, 0.02 * sc),
			]
			var rads_l: Array[float] = [0.078 * sc, 0.048 * sc, 0.038 * sc]
			var cols_l: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp, pts_l, rads_l, cols_l, bmat, 12, 3)
			root.add_child(lp)
		_protos[sp] = root

	# 2. `thermal_macaque` — Seated/ambling snow monkey with rose-flushed face (`vents`, `ringlake`)
	var mroot := Node3D.new()
	mroot.name = "Proto_thermal_macaque"
	var mmat := _mats["macaque_coat"] as Material
	var mbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.12, -0.18), 0.11, 0.09, 0.08, cw, cv],
		[Vector3(0.0, 0.28, -0.04), 0.19, 0.20, 0.18, cw, cv],
		[Vector3(0.0, 0.50, 0.04), 0.18, 0.18, 0.17, cw, cv],
		[Vector3(0.0, 0.68, 0.10), 0.13, 0.13, 0.13, Color(0.95, 0.72, 0.68), cv],
		[Vector3(0.0, 0.72, 0.18), 0.07, 0.07, 0.06, Color(0.88, 0.48, 0.44), Color(0.88, 0.48, 0.44)],
	], mmat, 22, 3)
	mroot.add_child(mbody)
	for sgn_m: float in [-1.0, 1.0]:
		var ap := Node3D.new()
		ap.name = "Leg_%d" % (0 if sgn_m < 0.0 else 1)
		ap.position = Vector3(sgn_m * 0.16, 0.48, 0.04)
		var pts_ma: Array[Vector3] = [
			Vector3(0.0, 0.04, 0.0),
			Vector3(sgn_m * 0.06, -0.18, 0.12),
			Vector3(sgn_m * 0.03, -0.38, 0.18),
		]
		var rads_ma: Array[float] = [0.058, 0.044, 0.034]
		var cols_ma: Array[Color] = [cw, cw, cv]
		OrganicLoft.build_continuous_limb(ap, pts_ma, rads_ma, cols_ma, mmat, 10, 3)
		mroot.add_child(ap)

		var hp := Node3D.new()
		hp.name = "Leg_%d" % (2 if sgn_m < 0.0 else 3)
		hp.position = Vector3(sgn_m * 0.14, 0.22, -0.02)
		var pts_mh: Array[Vector3] = [
			Vector3(0.0, 0.04, 0.0),
			Vector3(sgn_m * 0.05, -0.08, 0.16),
			Vector3(sgn_m * 0.04, -0.22, 0.12),
		]
		var rads_mh: Array[float] = [0.068, 0.052, 0.040]
		OrganicLoft.build_continuous_limb(hp, pts_mh, rads_mh, cols_ma, mmat, 10, 3)
		mroot.add_child(hp)
	_protos["thermal_macaque"] = mroot

	# 3. `moat_trout` — Annular crater-lake salmonid
	var troot := Node3D.new()
	troot.name = "Proto_moat_trout"
	var tmat := _mats["trout_scale"] as Material
	var tbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.0, -0.36), 0.015, 0.09, 0.09, cw, cv],
		[Vector3(0.0, 0.0, -0.22), 0.035, 0.05, 0.05, cw, cv],
		[Vector3(0.0, 0.0, 0.02), 0.085, 0.11, 0.10, cw, Color(0.92, 0.84, 0.78)],
		[Vector3(0.0, 0.0, 0.22), 0.070, 0.085, 0.075, cw, cv],
		[Vector3(0.0, 0.0, 0.34), 0.022, 0.025, 0.022, cw, cv],
	], tmat, 20, 3)
	troot.add_child(tbody)
	_protos["moat_trout"] = troot

	# 4. `notch_raven` — High-crater soaring corvid
	var rroot := Node3D.new()
	rroot.name = "Proto_notch_raven"
	var rmat := _mats["raven_feather"] as Material
	var rbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.30, -0.34), 0.07, 0.025, 0.025, cw, cv],
		[Vector3(0.0, 0.30, -0.10), 0.13, 0.12, 0.11, cw, cv],
		[Vector3(0.0, 0.32, 0.12), 0.14, 0.13, 0.12, cw, cv],
		[Vector3(0.0, 0.36, 0.26), 0.08, 0.08, 0.07, cw, cv],
		[Vector3(0.0, 0.35, 0.38), 0.022, 0.024, 0.020, cw, cw],
	], rmat, 20, 3)
	rroot.add_child(rbody)
	for sgn_r: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.name = "WingL" if sgn_r < 0.0 else "WingR"
		wp.position = Vector3(sgn_r * 0.11, 0.33, 0.05)
		var pts_rw: Array[Vector3] = [
			Vector3(-sgn_r * 0.04, 0.0, 0.0),
			Vector3(sgn_r * 0.42, 0.05, -0.04),
			Vector3(sgn_r * 0.86, 0.01, -0.16),
		]
		var rads_rw: Array[float] = [0.09, 0.065, 0.020]
		var cols_rw: Array[Color] = [cw, cw, cv]
		var wmi := OrganicLoft.build_continuous_limb(wp, pts_rw, rads_rw, cols_rw, rmat, 10, 3)
		wmi.scale.y = 0.26
		rroot.add_child(wp)
	_protos["notch_raven"] = rroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "RicochetPeaksTerrestrialFauna"
	parent.add_child(grp)

	var roster: Array = []
	match station_id:
		"ringlake":
			roster = [["crater_caribou", 4], ["suevite_lynx", 2], ["moat_trout", 5], ["notch_raven", 3], ["yuni_pack_mule", 2]]
		"notch":
			roster = [["notch_raven", 5], ["crater_caribou", 3], ["suevite_lynx", 2], ["moat_trout", 3]]
		"vents":
			roster = [["thermal_macaque", 7], ["moat_trout", 4], ["yuni_pack_mule", 2], ["notch_raven", 2]]
		"glasssheet":
			roster = [["crater_caribou", 3], ["suevite_lynx", 2], ["yuni_pack_mule", 3], ["notch_raven", 3]]
		_:
			roster = [["notch_raven", 4], ["suevite_lynx", 2]]

	var rng := KRand.Stream.new(0x5250464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := (sp == "notch_raven")
		var is_swimmer := (sp == "moat_trout")
		var bspec := _bestiary_for(sp)
		var placed := 0
		for _try_i: int in range(n_sp * 18):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * 175.0
			var pz := (rng.next() * 2.0 - 1.0) * 175.0
			if sp == "thermal_macaque" and station_id == "vents":
				var pa := rng.next() * TAU
				var pr := 18.0 + 48.0 * rng.next()
				px = cos(pa) * pr
				pz = sin(pa) * pr
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if is_swimmer:
				if wy < py + 0.55:
					continue
			elif not is_flyer:
				if wy > py - 0.14:
					continue
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
				if nrm.y < 0.72:
					continue

			var inst := proto.duplicate() as Node3D
			inst.name = "RpFauna_%s_%d" % [sp, placed]
			var base_y := py
			if is_flyer:
				base_y = maxf(py, wy) + 8.5 + 7.5 * rng.next()
			elif is_swimmer:
				base_y = wy - 0.42 - 0.35 * rng.next()
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = rng.next() * TAU
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "terrestrial")
			inst.set_meta("hexapod", false)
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
				"swimmer": is_swimmer,
				"home": Vector2(px, pz),
				"rad": (6.0 if sp == "thermal_macaque" else 13.0) + 10.0 * rng.next(),
				"spd": (0.85 if is_flyer else (0.55 if is_swimmer else 0.36)) + 0.22 * rng.next(),
				"ph": rng.next() * TAU,
				"agl": base_y - maxf(py, wy),
				"legs": legs,
				"sampler": sampler,
			})
			placed += 1
			total += 1
		counts[sp] = placed

	return {
		"total_fauna": total,
		"species_counts": counts,
		"hexapod_count": 0,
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
		var nz := hm.y + sin(ang * 0.86) * rad
		var gy := float(sampler.call("terrain_h", nx, nz))
		var wy := float(sampler.call("water_h", nx, nz))
		if bool(rec["flyer"]):
			nd.position = Vector3(nx, maxf(gy, wy) + float(rec["agl"]) + sin(_time_s * 1.9 + ph) * 0.85, nz)
			nd.rotation.y = atan2(-sin(ang) * rad, cos(ang * 0.86) * rad * 0.86)
			var wings: Array = rec["legs"]
			for wi: int in range(wings.size()):
				var wp := wings[wi] as Node3D
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sgn * sin(_time_s * 5.6 + ph) * 0.40
		elif bool(rec["swimmer"]):
			if wy > gy + 0.45:
				var prev_s := Vector2(nd.position.x, nd.position.z)
				nd.position = Vector3(nx, wy - 0.45, nz)
				var dv_s := Vector2(nx, nz) - prev_s
				if dv_s.length_squared() > 1e-6:
					nd.rotation.y = atan2(dv_s.x, dv_s.y) + sin(_time_s * 6.2 + ph) * 0.08
		else:
			if wy <= gy - 0.12:
				var prev := Vector2(nd.position.x, nd.position.z)
				nd.position = Vector3(nx, gy, nz)
				var dv := Vector2(nx, nz) - prev
				if dv.length_squared() > 1e-6:
					nd.rotation.y = atan2(dv.x, dv.y)
			var legs: Array = rec["legs"]
			for li: int in range(legs.size()):
				var lp := legs[li] as Node3D
				var lph := 0.0 if (li % 2 == 0) else PI
				lp.rotation.x = sin(_time_s * 4.2 + ph + lph) * 0.24
