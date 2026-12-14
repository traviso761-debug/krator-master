extends RefCounted
## Dam Basins Mixed Native-Hexapod & Terrestrial Salvage Fauna Guild (`0` Bioluminescence,
## High-Poly Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte
## Hide/Chitin Roughness >= 0.62, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   1. `rust_crab`      — 6-limbed iron-oxide-carapaced ship-hold hexapod scavenger (`port`, `graveyard`, `east`, + `DbOverlayPass`!)
##   2. `bilge_skitter`  — 6-limbed hull-crevice hexapod (`graveyard`, `east`)
##   3. `salvage_goat`   — Agile dry-quay & wreck-climbing caprid (`port`, `graveyard`)
##   4. `steppe_jackal`  — Drained-basin carrion canid (`port`, `graveyard`)
##   5. `crane_kestrel`  — Gantry-crane-roosting raptor (`port`, `graveyard`, `east`)
##   6. `pack_mule`      — Salvager haulage equid (`port`, `graveyard`, `east`)
## (`godot/dambasins/db_fauna.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")

const HEXAPOD_SPECIES: Array[String] = ["rust_crab", "bilge_skitter"]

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
	_mats["rust_chitin"] = OhSereneFauna.make_pbr(lib + "rock.laterite", tf, Color(0.56, 0.26, 0.16), 0.72, 0.06, Vector3(2.2, 2.2, 2.2), false)
	_mats["bilge_chitin"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tf, Color(0.28, 0.24, 0.20), 0.68, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["goat_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.52, 0.44, 0.35), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["jackal_coat"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.58, 0.46, 0.30), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["kestrel_wing"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.54, 0.36, 0.24), 0.74, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["mule_coat"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.42, 0.33, 0.25), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)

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
		"rust_crab":
			return KCombatBestiary._spec("rust_crab", "fauna", "crab", [0.95, 0.56, 0.88])
		"bilge_skitter":
			return KCombatBestiary._spec("bilge_skitter", "fauna", "crab", [0.62, 0.42, 0.78])
		"salvage_goat":
			return KCombatBestiary._spec("salvage_goat", "fauna", "grazer", [0.60, 1.05, 1.34])
		"steppe_jackal":
			return KCombatBestiary._spec("steppe_jackal", "fauna", "cat", [0.46, 0.74, 1.24])
		"crane_kestrel":
			return KCombatBestiary._spec("crane_kestrel", "fauna", "lizard", [1.05, 0.30, 0.56])
		_:
			return KCombatBestiary._spec("pack_mule", "fauna", "grazer", [0.76, 1.46, 1.86])


func make_rust_crab_instance(nm: String) -> Node3D:
	var proto := _protos.get("rust_crab") as Node3D
	if proto == null:
		return null
	var inst := proto.duplicate() as Node3D
	inst.name = nm
	inst.set_meta("species", "rust_crab")
	inst.set_meta("lineage", "native_hexapod")
	inst.set_meta("hexapod", true)
	inst.set_meta("bestiary_spec", _bestiary_for("rust_crab"))
	return inst


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.84, 0.80, 0.76)

	# 1. 6-Limbed Iron-Shelled Hexapods (`rust_crab`, `bilge_skitter`)
	for hx_rec: Array in [["rust_crab", 0.92, "rust_chitin"], ["bilge_skitter", 0.64, "bilge_chitin"]]:
		var sp := str(hx_rec[0])
		var sc := float(hx_rec[1])
		var bmat := _mats[str(hx_rec[2])] as Material
		var root := Node3D.new()
		root.name = "Proto_" + sp
		var by := 0.34 * sc
		root.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.04 * sc, -0.44 * sc), 0.14 * sc, 0.08 * sc, 0.06 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, -0.18 * sc), 0.38 * sc, 0.20 * sc, 0.12 * sc, cw, cv],
			[Vector3(0.0, by + 0.04 * sc, 0.08 * sc), 0.44 * sc, 0.22 * sc, 0.14 * sc, cw, cv],
			[Vector3(0.0, by + 0.02 * sc, 0.34 * sc), 0.28 * sc, 0.15 * sc, 0.10 * sc, cw, cv],
			[Vector3(0.0, by, 0.46 * sc), 0.10 * sc, 0.07 * sc, 0.05 * sc, cw, cv],
		], bmat, 22, 3))
		var z_pairs := [0.24, 0.0, -0.24]
		for pi: int in range(3):
			for sgn: float in [-1.0, 1.0]:
				var idx := pi * 2 + (0 if sgn < 0.0 else 1)
				var lp := Node3D.new()
				lp.name = "Leg_%d" % idx
				lp.position = Vector3(sgn * 0.32 * sc, by - 0.04 * sc, float(z_pairs[pi]) * sc)
				var pts_l: Array[Vector3] = [
					Vector3(-sgn * 0.04 * sc, 0.03 * sc, 0.0),
					Vector3(sgn * 0.26 * sc, 0.12 * sc, 0.04 * sc),
					Vector3(sgn * 0.36 * sc, -by + 0.02 * sc, 0.0),
				]
				var rads_l: Array[float] = [0.058 * sc, 0.044 * sc, 0.024 * sc]
				var cols_l: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(lp, pts_l, rads_l, cols_l, bmat, 9, 3)
				root.add_child(lp)
		_protos[sp] = root

	# 2. `crane_kestrel`
	var kroot := Node3D.new()
	kroot.name = "Proto_crane_kestrel"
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
	_protos["crane_kestrel"] = kroot

	# 3. Terrestrial Quadrupeds (`salvage_goat`, `steppe_jackal`, `pack_mule`)
	for q_rec: Array in [["salvage_goat", 0.94, "goat_hide"], ["steppe_jackal", 0.80, "jackal_coat"], ["pack_mule", 1.18, "mule_coat"]]:
		var sp2 := str(q_rec[0])
		var sc2 := float(q_rec[1])
		var qmat := _mats[str(q_rec[2])] as Material
		var qroot := Node3D.new()
		qroot.name = "Proto_" + sp2
		var by2 := 0.68 * sc2
		qroot.add_child(OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 - 0.10 * sc2, -0.62 * sc2), 0.05 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.02 * sc2, -0.32 * sc2), 0.22 * sc2, 0.24 * sc2, 0.22 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.05 * sc2, 0.18 * sc2), 0.24 * sc2, 0.26 * sc2, 0.23 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.22 * sc2, 0.44 * sc2), 0.13 * sc2, 0.14 * sc2, 0.12 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.30 * sc2, 0.62 * sc2), 0.10 * sc2, 0.10 * sc2, 0.09 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.24 * sc2, 0.76 * sc2), 0.055 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
		], qmat, 22, 3))
		var lxz := [Vector2(-0.16, 0.22), Vector2(0.16, 0.22), Vector2(-0.16, -0.26), Vector2(0.16, -0.26)]
		for li2: int in range(4):
			var lv2: Vector2 = lxz[li2]
			var lp2 := Node3D.new()
			lp2.name = "Leg_%d" % li2
			lp2.position = Vector3(lv2.x * sc2, by2 - 0.08 * sc2, lv2.y * sc2)
			var pts_ql: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc2, 0.0),
				Vector3(0.0, -0.28 * sc2, -0.04 * sc2 if li2 >= 2 else 0.03 * sc2),
				Vector3(0.0, -0.60 * sc2, 0.02 * sc2),
			]
			var rads_ql: Array[float] = [0.076 * sc2, 0.046 * sc2, 0.036 * sc2]
			var cols_ql: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp2, pts_ql, rads_ql, cols_ql, qmat, 10, 3)
			qroot.add_child(lp2)
		_protos[sp2] = qroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "DamBasinsFauna"
	parent.add_child(grp)

	var roster: Array = []
	match station_id:
		"port":
			roster = [["rust_crab", 6], ["salvage_goat", 4], ["crane_kestrel", 4], ["steppe_jackal", 2], ["pack_mule", 2]]
		"graveyard":
			roster = [["rust_crab", 8], ["bilge_skitter", 5], ["salvage_goat", 3], ["crane_kestrel", 4], ["steppe_jackal", 3], ["pack_mule", 2]]
		_:
			roster = [["rust_crab", 7], ["bilge_skitter", 5], ["crane_kestrel", 3], ["pack_mule", 2]]

	var rng := KRand.Stream.new(0x4442464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hexapods := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := (sp == "crane_kestrel")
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
			inst.name = "DbFauna_%s_%d" % [sp, placed]
			var base_y := (maxf(py, wy) + 11.0 + 7.0 * rng.next()) if is_flyer else py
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
				"rad": 11.0 + 10.0 * rng.next(),
				"spd": (0.85 if is_flyer else 0.36) + 0.22 * rng.next(),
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
			nd.position = Vector3(nx, maxf(gy, wy) + float(rec["agl"]) + sin(_time_s * 1.9 + ph) * 0.8, nz)
			nd.rotation.y = atan2(-sin(ang) * rad, cos(ang * 0.85) * rad * 0.85)
			var wings: Array = rec["legs"]
			for wi: int in range(wings.size()):
				var wp := wings[wi] as Node3D
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sgn * sin(_time_s * 5.6 + ph) * 0.38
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
				lp.rotation.x = sin(_time_s * 4.4 + ph + lph) * 0.22
