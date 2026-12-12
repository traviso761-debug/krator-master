extends RefCounted
## N Semiarid ("The Walking Steppe") Mixed Native-Hexapod & Terrestrial Steppe Fauna Guild
## (`0` Bioluminescence, High-Poly Catmull-Rom `OrganicLoft.loft_organic_body` +
## `build_continuous_limb`, Matte Hide/Chitin Roughness >= 0.62, `clearcoat == false`,
## `KCombatBestiary._spec` Metadata):
##   Native 6-Limbed Hexapods (3):
##     1. `burrcoat`        — Hitcher-burr-draped 6-limbed steppe browser (`steppe`, `strandlines`)
##     2. `gale_kite`       — 1.42 atm dense-air 6-limbed kite-soarer (`steppe`, `strandlines`, `high`)
##     3. `plains_hopper`   — Long-limbed saltatorial 6-limbed runner (`steppe`, `strandlines`)
##   Terrestrial Mammals (5):
##     4. `swift_pronghorn` — Cursorial steppe antelope (`steppe`, `strandlines`)
##     5. `lowland_aurochs` — Heavy-horned wild cattle (`steppe`)
##     6. `ridge_ibex`      — Swept-horn mountain crag caprid (`high`)
##     7. `red_dire_fox`    — Rufous steppe/crag canid (`steppe`, `high`)
##     8. `bactrian_camel`  — Twin-humped nomad caravan camel (`steppe`, `strandlines`, `high`)
## (`godot/nsemiarid/ns_fauna.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

const HEXAPOD_SPECIES: Array[String] = ["burrcoat", "gale_kite", "plains_hopper"]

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
	_mats["burr_chitin"] = OhSereneFauna.make_pbr(lib + "bark.coir", tf, Color(0.54, 0.44, 0.30), 0.86, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["kite_membrane"] = OhSereneFauna.make_pbr(lib + "bark.lichen", tf, Color(0.62, 0.54, 0.38), 0.76, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["hopper_shell"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tf, Color(0.46, 0.39, 0.26), 0.68, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["pronghorn_coat"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.72, 0.54, 0.34), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["aurochs_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.28, 0.21, 0.17), 0.82, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["ibex_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.48, 0.41, 0.33), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["fox_coat"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.70, 0.34, 0.18), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["camel_wool"] = OhSereneFauna.make_pbr(lib + "fur.sheep", tf, Color(0.60, 0.47, 0.32), 0.86, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["horn_bone"] = OhSereneFauna.make_pbr(lib + "bone.horn", tf, Color(0.74, 0.68, 0.58), 0.70, 0.0, Vector3(2.2, 2.2, 2.2), false)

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
		"burrcoat":
			return KCombatBestiary._spec("burrcoat", "fauna", "grazer", [1.15, 1.25, 1.85])
		"gale_kite":
			return KCombatBestiary._spec("gale_kite", "fauna", "lizard", [2.10, 0.45, 1.25])
		"plains_hopper":
			return KCombatBestiary._spec("plains_hopper", "fauna", "crab", [0.75, 0.95, 1.35])
		"swift_pronghorn":
			return KCombatBestiary._spec("swift_pronghorn", "fauna", "grazer", [0.62, 1.32, 1.58])
		"lowland_aurochs":
			return KCombatBestiary._spec("lowland_aurochs", "fauna", "grazer", [1.15, 1.82, 2.65])
		"ridge_ibex":
			return KCombatBestiary._spec("ridge_ibex", "fauna", "grazer", [0.68, 1.35, 1.55])
		"red_dire_fox":
			return KCombatBestiary._spec("red_dire_fox", "fauna", "cat", [0.46, 0.72, 1.28])
		_:
			return KCombatBestiary._spec("bactrian_camel", "fauna", "grazer", [0.96, 2.15, 2.55])


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.86, 0.84, 0.78)

	# 1. 6-Limbed Native Steppe Hexapods (`burrcoat`, `plains_hopper`, `gale_kite`)
	for hx_rec: Array in [
		["burrcoat", 1.18, "burr_chitin", false],
		["plains_hopper", 0.86, "hopper_shell", false],
		["gale_kite", 0.95, "kite_membrane", true],
	]:
		var sp := str(hx_rec[0])
		var sc := float(hx_rec[1])
		var bmat := _mats[str(hx_rec[2])] as Material
		var lmat := _mats["hopper_shell"] as Material
		var is_flyer := bool(hx_rec[3])
		var root := Node3D.new()
		root.name = "Proto_" + sp
		var by := (0.42 if is_flyer else 0.68) * sc
		root.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.05 * sc, -0.68 * sc), 0.06 * sc, 0.06 * sc, 0.05 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, -0.34 * sc), 0.28 * sc, 0.26 * sc, 0.20 * sc, cw, cv],
			[Vector3(0.0, by + 0.06 * sc, 0.06 * sc), 0.32 * sc, 0.30 * sc, 0.22 * sc, cw, cv],
			[Vector3(0.0, by + 0.05 * sc, 0.40 * sc), 0.24 * sc, 0.23 * sc, 0.18 * sc, cw, cv],
			[Vector3(0.0, by + 0.12 * sc, 0.66 * sc), 0.14 * sc, 0.13 * sc, 0.11 * sc, cw, cv],
			[Vector3(0.0, by + 0.08 * sc, 0.82 * sc), 0.06 * sc, 0.05 * sc, 0.05 * sc, cw, cv],
		], bmat, 22, 3))

		if is_flyer:
			for sgn_w: float in [-1.0, 1.0]:
				var wp := Node3D.new()
				wp.name = "WingL" if sgn_w < 0.0 else "WingR"
				wp.position = Vector3(sgn_w * 0.22 * sc, by + 0.06 * sc, 0.08 * sc)
				var pts_w: Array[Vector3] = [
					Vector3(-sgn_w * 0.05 * sc, 0.0, 0.0),
					Vector3(sgn_w * 0.68 * sc, 0.06 * sc, -0.05 * sc),
					Vector3(sgn_w * 1.36 * sc, 0.02 * sc, -0.24 * sc),
				]
				var rads_w: Array[float] = [0.22 * sc, 0.16 * sc, 0.035 * sc]
				var cols_w: Array[Color] = [cw, cw, cv]
				var wmi := OrganicLoft.build_continuous_limb(wp, pts_w, rads_w, cols_w, bmat, 12, 3)
				wmi.scale.y = 0.20
				root.add_child(wp)

		var z_pairs := [0.34, 0.02, -0.32]
		for pi: int in range(3):
			for sgn_l: float in [-1.0, 1.0]:
				var idx := pi * 2 + (0 if sgn_l < 0.0 else 1)
				var lp := Node3D.new()
				lp.name = "Leg_%d" % idx
				lp.position = Vector3(sgn_l * 0.22 * sc, by - 0.06 * sc, float(z_pairs[pi]) * sc)
				var knee_y := 0.28 * sc if (sp == "plains_hopper" and pi == 2) else 0.06 * sc
				var foot_y := (-0.18 if is_flyer else (-by + 0.02)) * sc
				var pts_l: Array[Vector3] = [
					Vector3(-sgn_l * 0.04 * sc, 0.05 * sc, 0.0),
					Vector3(sgn_l * 0.22 * sc, knee_y, -0.06 * sc if pi == 2 else 0.02 * sc),
					Vector3(sgn_l * 0.26 * sc, foot_y, 0.0),
				]
				var rads_l: Array[float] = [0.068 * sc, 0.048 * sc, 0.032 * sc]
				var cols_l: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(lp, pts_l, rads_l, cols_l, lmat, 10, 3)
				root.add_child(lp)
		_protos[sp] = root

	# 2. Terrestrial Quadrupeds (`swift_pronghorn`, `lowland_aurochs`, `ridge_ibex`, `red_dire_fox`, `bactrian_camel`)
	for q_rec: Array in [
		["swift_pronghorn", 1.04, "pronghorn_coat", true, false],
		["lowland_aurochs", 1.52, "aurochs_hide", true, false],
		["ridge_ibex", 1.10, "ibex_hide", true, false],
		["red_dire_fox", 0.78, "fox_coat", false, false],
		["bactrian_camel", 1.56, "camel_wool", false, true],
	]:
		var sp2 := str(q_rec[0])
		var sc2 := float(q_rec[1])
		var qmat := _mats[str(q_rec[2])] as Material
		var hmat := _mats["horn_bone"] as Material
		var has_horns := bool(q_rec[3])
		var is_camel := bool(q_rec[4])
		var qroot := Node3D.new()
		qroot.name = "Proto_" + sp2
		var by2 := (0.86 if is_camel else 0.70) * sc2
		var hump_u := (0.42 if is_camel else 0.27) * sc2
		qroot.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 - 0.12 * sc2, -0.68 * sc2), 0.05 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.04 * sc2, -0.32 * sc2), 0.24 * sc2, hump_u, 0.23 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.02 * sc2, -0.04 * sc2), 0.25 * sc2, 0.26 * sc2, 0.24 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.06 * sc2, 0.22 * sc2), 0.26 * sc2, hump_u, 0.25 * sc2, cw, cv],
			[Vector3(0.0, by2 + (0.36 if is_camel else 0.24) * sc2, 0.50 * sc2), 0.13 * sc2, 0.14 * sc2, 0.13 * sc2, cw, cv],
			[Vector3(0.0, by2 + (0.48 if is_camel else 0.32) * sc2, 0.68 * sc2), 0.11 * sc2, 0.11 * sc2, 0.10 * sc2, cw, cv],
			[Vector3(0.0, by2 + (0.42 if is_camel else 0.26) * sc2, 0.84 * sc2), 0.06 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
		], qmat, 22, 3))

		if has_horns:
			for hs: float in [-1.0, 1.0]:
				var spread := 0.34 if sp2 == "lowland_aurochs" else 0.18
				var pts_h: Array[Vector3] = [
					Vector3(hs * 0.06 * sc2, by2 + 0.34 * sc2, 0.64 * sc2),
					Vector3(hs * spread * sc2, by2 + 0.54 * sc2, 0.56 * sc2),
					Vector3(hs * (spread + 0.06) * sc2, by2 + 0.64 * sc2, (0.72 if sp2 == "lowland_aurochs" else 0.28) * sc2),
				]
				var rads_h: Array[float] = [0.050 * sc2, 0.034 * sc2, 0.014 * sc2]
				var cols_h: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(qroot, pts_h, rads_h, cols_h, hmat, 10, 3)

		var lxz := [Vector2(-0.16, 0.24), Vector2(0.16, 0.24), Vector2(-0.16, -0.28), Vector2(0.16, -0.28)]
		for li2: int in range(4):
			var lv2: Vector2 = lxz[li2]
			var lp2 := Node3D.new()
			lp2.name = "Leg_%d" % li2
			lp2.position = Vector3(lv2.x * sc2, by2 - 0.08 * sc2, lv2.y * sc2)
			var pts_ql: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc2, 0.0),
				Vector3(0.0, -0.34 * sc2, -0.04 * sc2 if li2 >= 2 else 0.03 * sc2),
				Vector3(0.0, -by2 + 0.08 * sc2, 0.02 * sc2),
			]
			var rads_ql: Array[float] = [0.078 * sc2, 0.048 * sc2, 0.038 * sc2]
			var cols_ql: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp2, pts_ql, rads_ql, cols_ql, qmat, 12, 3)
			qroot.add_child(lp2)
		_protos[sp2] = qroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "NSemiaridFauna"
	parent.add_child(grp)

	var roster: Array = []
	match station_id:
		"steppe":
			roster = [
				["burrcoat", 4], ["gale_kite", 4], ["plains_hopper", 4],
				["swift_pronghorn", 5], ["lowland_aurochs", 3], ["bactrian_camel", 3], ["red_dire_fox", 2],
			]
		"high":
			roster = [["ridge_ibex", 5], ["red_dire_fox", 3], ["bactrian_camel", 2], ["gale_kite", 3]]
		_:
			roster = [["bactrian_camel", 4], ["swift_pronghorn", 4], ["burrcoat", 3], ["plains_hopper", 4], ["gale_kite", 3]]

	var rng := KRand.Stream.new(0x4E53464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hexapods := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := (sp == "gale_kite")
		var is_hex := HEXAPOD_SPECIES.has(sp)
		var bspec := _bestiary_for(sp)
		var placed := 0
		for _try_i: int in range(n_sp * 14):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * 180.0
			var pz := (rng.next() * 2.0 - 1.0) * 180.0
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if not is_flyer:
				if wy > py - 0.14:
					continue
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
				if nrm.y < 0.72:
					continue

			var inst := proto.duplicate() as Node3D
			inst.name = "NsFauna_%s_%d" % [sp, placed]
			var base_y := (maxf(py, wy) + 9.0 + 7.5 * rng.next()) if is_flyer else py
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = rng.next() * TAU
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "native_hexapod" if is_hex else "terrestrial")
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
				"rad": 14.0 + 12.0 * rng.next(),
				"spd": (0.88 if is_flyer else 0.42) + 0.24 * rng.next(),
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
			nd.position = Vector3(nx, maxf(gy, wy) + float(rec["agl"]) + sin(_time_s * 1.8 + ph) * 0.9, nz)
			nd.rotation.y = atan2(-sin(ang) * rad, cos(ang * 0.85) * rad * 0.85)
			var wings: Array = rec["legs"]
			for wi: int in range(wings.size()):
				var wp := wings[wi] as Node3D
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sgn * sin(_time_s * 5.2 + ph) * 0.38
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
				var lph := float(li % 3) * (TAU / 3.0)
				lp.rotation.x = sin(_time_s * 4.6 + ph + lph) * 0.25
