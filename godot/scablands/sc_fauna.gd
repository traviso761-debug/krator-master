extends RefCounted
## Channeled Scablands & Floodlands Mixed Native-Hexapod & Terrestrial Fauna Guild (`0` Glow,
## High-Poly Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte
## Hide/Chitin Roughness >= 0.62, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   1. `coulee_hexapika` — 6-limbed plucked-basalt-column talus hexapod (`coulee`, `highline-nw`, + `ScOverlayPass`; disambiguated from High Rift's terrestrial mammal `colonnade_pika`!)
##   2. `rust_crab`       — 6-limbed flood-wrack steel scavenger (`highline`, `highline-nw`)
##   3. `swift_pronghorn` — Loess-island & rhythmite-bench cursorial grazer (`coulee`, `highline`)
##   4. `crag_kestrel`    — Dry Falls cataract cliff & wreck-mast raptor (`coulee`, `highline`, `highline-nw`)
##   5. `red_dire_fox`    — Pioneer-birch & coulee talus canid (`coulee`, `highline-nw`)
##   6. `bactrian_camel`  — Geode-cutter & wrack-salvager caravan camelid (`coulee`, `highline`)
## (`godot/scablands/sc_fauna.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

const HEXAPOD_SPECIES: Array[String] = ["coulee_hexapika", "rust_crab"]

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
	_mats["pika_hide"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.38, 0.36, 0.34), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["rust_chitin"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.26, 0.16), 0.72, 0.06, Vector3(2.2, 2.2, 2.2), false)
	_mats["prong_coat"] = OhSereneFauna.make_pbr(lib + "fur.camel", tf, Color(0.64, 0.48, 0.30), 0.78, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["kestrel_wing"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.52, 0.36, 0.24), 0.74, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["fox_coat"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.58, 0.30, 0.16), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["camel_coat"] = OhSereneFauna.make_pbr(lib + "fur.camel", tf, Color(0.54, 0.42, 0.28), 0.82, 0.0, Vector3(1.8, 1.8, 1.8), false)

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
		"coulee_hexapika", "colonnade_pika":
			return KCombatBestiary._spec("coulee_hexapika", "fauna", "lizard", [0.42, 0.32, 0.56])
		"rust_crab":
			return KCombatBestiary._spec("rust_crab", "fauna", "crab", [0.95, 0.56, 0.88])
		"swift_pronghorn":
			return KCombatBestiary._spec("swift_pronghorn", "fauna", "grazer", [0.62, 1.18, 1.54])
		"crag_kestrel":
			return KCombatBestiary._spec("crag_kestrel", "fauna", "lizard", [1.05, 0.30, 0.56])
		"red_dire_fox":
			return KCombatBestiary._spec("red_dire_fox", "fauna", "cat", [0.44, 0.68, 1.22])
		_:
			return KCombatBestiary._spec("bactrian_camel", "fauna", "grazer", [0.95, 2.05, 2.45])


func make_colonnade_pika_instance(nm: String) -> Node3D:
	var proto := _protos.get("coulee_hexapika") as Node3D
	if proto == null:
		return null
	var inst := proto.duplicate() as Node3D
	inst.name = nm
	inst.set_meta("species", "coulee_hexapika")
	inst.set_meta("species_alias", "colonnade_pika")
	inst.set_meta("lineage", "native_hexapod")
	inst.set_meta("hexapod", true)
	inst.set_meta("bestiary_spec", _bestiary_for("coulee_hexapika"))
	return inst


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.84, 0.80, 0.76)

	# 1. 6-Limbed Hexapods (`coulee_hexapika`, `rust_crab`)
	for hx_rec: Array in [["coulee_hexapika", 0.56, "pika_hide"], ["rust_crab", 0.90, "rust_chitin"]]:
		var sp := str(hx_rec[0])
		var sc := float(hx_rec[1])
		var bmat := _mats[str(hx_rec[2])] as Material
		var root := Node3D.new()
		root.name = "Proto_" + sp
		var by := 0.34 * sc
		root.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.03 * sc, -0.42 * sc), 0.12 * sc, 0.10 * sc, 0.08 * sc, cw, cv],
			[Vector3(0.0, by + 0.03 * sc, -0.16 * sc), 0.32 * sc, 0.24 * sc, 0.18 * sc, cw, cv],
			[Vector3(0.0, by + 0.05 * sc, 0.10 * sc), 0.36 * sc, 0.26 * sc, 0.20 * sc, cw, cv],
			[Vector3(0.0, by + 0.04 * sc, 0.32 * sc), 0.22 * sc, 0.18 * sc, 0.14 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, 0.46 * sc), 0.10 * sc, 0.09 * sc, 0.07 * sc, cw, cv],
		], bmat, 22, 3))
		var z_pairs := [0.22, 0.0, -0.22]
		for pi: int in range(3):
			for sgn: float in [-1.0, 1.0]:
				var idx := pi * 2 + (0 if sgn < 0.0 else 1)
				var lp := Node3D.new()
				lp.name = "Leg_%d" % idx
				lp.position = Vector3(sgn * 0.26 * sc, by - 0.04 * sc, float(z_pairs[pi]) * sc)
				var pts_l: Array[Vector3] = [
					Vector3(-sgn * 0.04 * sc, 0.03 * sc, 0.0),
					Vector3(sgn * 0.22 * sc, 0.10 * sc, 0.03 * sc),
					Vector3(sgn * 0.30 * sc, -by + 0.02 * sc, 0.0),
				]
				var rads_l: Array[float] = [0.056 * sc, 0.042 * sc, 0.024 * sc]
				var cols_l: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(lp, pts_l, rads_l, cols_l, bmat, 9, 3)
				root.add_child(lp)
		_protos[sp] = root

	# 2. `crag_kestrel`
	var kroot := Node3D.new()
	kroot.name = "Proto_crag_kestrel"
	var kmat := _mats["kestrel_wing"] as Material
	kroot.add_child(OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.28, -0.28), 0.07, 0.02, 0.02, cw, cv],
		[Vector3(0.0, 0.28, -0.08), 0.11, 0.10, 0.09, cw, cv],
		[Vector3(0.0, 0.30, 0.12), 0.12, 0.11, 0.10, cw, cv],
		[Vector3(0.0, 0.32, 0.26), 0.05, 0.05, 0.04, cw, cv],
	], kmat, 18, 3))
	for sgn_k: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.name = "WingL" if sgn_k < 0.0 else "WingR"
		wp.position = Vector3(sgn_k * 0.09, 0.31, 0.06)
		var pts_kw: Array[Vector3] = [
			Vector3(-sgn_k * 0.03, 0.0, 0.0),
			Vector3(sgn_k * 0.38, 0.04, -0.04),
			Vector3(sgn_k * 0.78, 0.01, -0.18),
		]
		var rads_kw: Array[float] = [0.08, 0.056, 0.018]
		var cols_kw: Array[Color] = [cw, cw, cv]
		var wmi := OrganicLoft.build_continuous_limb(wp, pts_kw, rads_kw, cols_kw, kmat, 10, 3)
		wmi.scale.y = 0.24
		kroot.add_child(wp)
	_protos["crag_kestrel"] = kroot

	# 3. Terrestrial Quadrupeds (`swift_pronghorn`, `red_dire_fox`, `bactrian_camel`)
	for q_rec: Array in [["swift_pronghorn", 0.98, "prong_coat"], ["red_dire_fox", 0.72, "fox_coat"], ["bactrian_camel", 1.48, "camel_coat"]]:
		var sp2 := str(q_rec[0])
		var sc2 := float(q_rec[1])
		var qmat := _mats[str(q_rec[2])] as Material
		var qroot := Node3D.new()
		qroot.name = "Proto_" + sp2
		var by2 := 0.72 * sc2
		var hump := 0.16 * sc2 if sp2 == "bactrian_camel" else 0.0
		qroot.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 - 0.10 * sc2, -0.64 * sc2), 0.05 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.02 * sc2 + hump, -0.28 * sc2), 0.22 * sc2, 0.25 * sc2 + hump * 0.6, 0.22 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.04 * sc2 + hump, 0.16 * sc2), 0.24 * sc2, 0.26 * sc2 + hump * 0.6, 0.23 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.24 * sc2, 0.44 * sc2), 0.12 * sc2, 0.13 * sc2, 0.12 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.34 * sc2, 0.64 * sc2), 0.10 * sc2, 0.10 * sc2, 0.09 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.28 * sc2, 0.78 * sc2), 0.055 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
		], qmat, 22, 3))
		var lxz := [Vector2(-0.16, 0.22), Vector2(0.16, 0.22), Vector2(-0.16, -0.26), Vector2(0.16, -0.26)]
		for li2: int in range(4):
			var lv2: Vector2 = lxz[li2]
			var lp2 := Node3D.new()
			lp2.name = "Leg_%d" % li2
			lp2.position = Vector3(lv2.x * sc2, by2 - 0.08 * sc2, lv2.y * sc2)
			var pts_ql: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc2, 0.0),
				Vector3(0.0, -0.30 * sc2, -0.04 * sc2 if li2 >= 2 else 0.03 * sc2),
				Vector3(0.0, -0.64 * sc2, 0.02 * sc2),
			]
			var rads_ql: Array[float] = [0.076 * sc2, 0.046 * sc2, 0.034 * sc2]
			var cols_ql: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp2, pts_ql, rads_ql, cols_ql, qmat, 10, 3)
			qroot.add_child(lp2)
		_protos[sp2] = qroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "ScablandsFauna"
	parent.add_child(grp)

	var roster: Array = []
	match station_id:
		"coulee":
			roster = [["coulee_hexapika", 7], ["swift_pronghorn", 4], ["crag_kestrel", 4], ["red_dire_fox", 2], ["bactrian_camel", 2]]
		"highline":
			roster = [["rust_crab", 6], ["coulee_hexapika", 3], ["swift_pronghorn", 5], ["crag_kestrel", 3], ["bactrian_camel", 3]]
		_:
			roster = [["coulee_hexapika", 6], ["rust_crab", 4], ["crag_kestrel", 3], ["red_dire_fox", 3]]

	var rng := KRand.Stream.new(0x5343464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hexapods := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := (sp == "crag_kestrel")
		var is_hex := HEXAPOD_SPECIES.has(sp)
		var bspec := _bestiary_for(sp)
		var placed := 0
		for _try_i: int in range(n_sp * 14):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * 165.0
			var pz := (rng.next() * 2.0 - 1.0) * 165.0
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if not is_flyer:
				if wy > py - 0.12:
					continue
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
				if nrm.y < 0.70:
					continue

			var inst := proto.duplicate() as Node3D
			inst.name = "ScFauna_%s_%d" % [sp, placed]
			var yaw := rng.next() * TAU
			var base_y := (maxf(py, wy) + 12.0 + 9.0 * rng.next()) if is_flyer else py
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = yaw
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "native_hexapod" if is_hex else "terrestrial")
			inst.set_meta("hexapod", is_hex)
			inst.set_meta("bestiary_spec", bspec)
			grp.add_child(inst)

			_active.append({
				"node": inst,
				"species": sp,
				"is_flyer": is_flyer,
				"is_hex": is_hex,
				"home": Vector2(px, pz),
				"alt": base_y - maxf(py, wy),
				"phase": rng.next() * TAU,
				"speed": (0.85 if is_flyer else 0.35) + 0.25 * rng.next(),
				"rad": (16.0 if is_flyer else 5.5) + 4.5 * rng.next(),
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


func step_fauna(delta: float, sampler: RefCounted) -> void:
	if _active.is_empty() or sampler == null:
		return
	_time_s += delta
	for rec: Dictionary in _active:
		var nd := rec["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var ph := float(rec["phase"]) + _time_s * float(rec["speed"])
		var hm: Vector2 = rec["home"]
		var rad := float(rec["rad"])
		var nx := hm.x + cos(ph) * rad
		var nz := hm.y + sin(ph * 0.85) * rad
		var ty := float(sampler.call("terrain_h", nx, nz))
		var wy := float(sampler.call("water_h", nx, nz))
		if bool(rec["is_flyer"]):
			nd.position = Vector3(nx, maxf(ty, wy) + float(rec["alt"]) + 1.2 * sin(ph * 1.7), nz)
			nd.rotation.y = atan2(-sin(ph), 0.85 * cos(ph * 0.85))
			var wl := nd.get_node_or_null("WingL") as Node3D
			var wr := nd.get_node_or_null("WingR") as Node3D
			var flap := 0.28 * sin(_time_s * 5.2 + ph)
			if wl != null:
				wl.rotation.z = flap
			if wr != null:
				wr.rotation.z = -flap
		else:
			if wy > ty - 0.08:
				continue
			var dx := nx - nd.position.x
			var dz := nz - nd.position.z
			if dx * dx + dz * dz > 1e-6:
				nd.rotation.y = atan2(dx, dz)
			nd.position = Vector3(nx, ty, nz)
			var n_legs := 6 if bool(rec["is_hex"]) else 4
			for li: int in range(n_legs):
				var leg := nd.get_node_or_null("Leg_%d" % li) as Node3D
				if leg != null:
					leg.rotation.x = 0.22 * sin(_time_s * 5.6 + float(li) * 1.55)
