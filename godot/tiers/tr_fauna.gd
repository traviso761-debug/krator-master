extends RefCounted
## The Tiers 100%-Terrestrial Fauna Guild (`0` Hexapods, `0` Bioluminescence, High-Poly
## Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte Hide/Plumage
## Roughness >= 0.62, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   1. `ostrich`           — Coyote Kingdom saddle/plume ratite (`lake`, `canyon`, `tread`)
##   2. `runnerbird`        — Swift road-courier cursorial bird (`lake`, `canyon`, `lip`)
##   3. `goldbird`          — Sacred taboo golden-plumaged Coyote totem bird (`lake`, `canyon`, `lip`)
##   4. `riser_ibex`        — Swept-horn `stepcut` cliff-ledge caprid (`canyon`, `lip`, `tread`)
##   5. `tread_marmot`      — High White/Grey-Step rock-bench sentinel rodent (`tread`)
##   6. `fat_tailed_sheep`  — Terracette-grazing Coyote pastoral flock (`lake`, `tread`)
##   7. `goat`              — Canyon-ledge & highland browse herd (`canyon`, `tread`)
## (`godot/tiers/tr_fauna.gd`).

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
	_mats["ostrich_plume"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.22, 0.21, 0.23), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["runner_tan"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.56, 0.43, 0.28), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["sacred_gold"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tf, Color(0.88, 0.66, 0.16), 0.64, 0.04, Vector3(2.6, 2.6, 2.6), false)
	_mats["ibex_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.44, 0.36, 0.28), 0.80, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["sheep_wool"] = OhSereneFauna.make_pbr(lib + "fur.sheep", tf, Color(0.76, 0.72, 0.64), 0.88, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["horn_keratin"] = OhSereneFauna.make_pbr(lib + "bark.char", tf, Color(0.24, 0.20, 0.16), 0.68, 0.0, Vector3(2.4, 2.4, 2.4), false)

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
		"ostrich":
			return KCombatBestiary._spec("ostrich", "fauna", "grazer", [0.95, 2.25, 1.75])
		"runnerbird":
			return KCombatBestiary._spec("runnerbird", "fauna", "lizard", [0.55, 1.05, 1.15])
		"goldbird":
			return KCombatBestiary._spec("goldbird", "fauna", "cat", [1.65, 0.45, 0.95])
		"riser_ibex":
			return KCombatBestiary._spec("riser_ibex", "fauna", "grazer", [0.68, 1.35, 1.55])
		"tread_marmot":
			return KCombatBestiary._spec("tread_marmot", "fauna", "lizard", [0.34, 0.36, 0.62])
		"fat_tailed_sheep":
			return KCombatBestiary._spec("fat_tailed_sheep", "fauna", "grazer", [0.68, 1.05, 1.38])
		_:
			return KCombatBestiary._spec("goat", "fauna", "grazer", [0.60, 1.02, 1.32])


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.86, 0.84, 0.80)

	# 1. Bipedal cursorial birds (`ostrich`, `runnerbird`) & soaring sacred `goldbird`
	for b_sp: Array in [
		["ostrich", 1.85, "ostrich_plume", false],
		["runnerbird", 0.95, "runner_tan", false],
		["goldbird", 0.88, "sacred_gold", true],
	]:
		var sp := str(b_sp[0])
		var sc := float(b_sp[1])
		var bmat := _mats[str(b_sp[2])] as Material
		var kmat := _mats["horn_keratin"] as Material
		var is_flyer := bool(b_sp[3])
		var root := Node3D.new()
		root.name = "Proto_" + sp

		var body_y := (0.42 if is_flyer else 0.96) * sc
		var body_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, body_y + 0.04 * sc, -0.46 * sc), 0.05 * sc, 0.04 * sc, 0.04 * sc, cw, cv],
			[Vector3(0.0, body_y, -0.18 * sc), 0.23 * sc, 0.21 * sc, 0.20 * sc, cw, cv],
			[Vector3(0.0, body_y + 0.04 * sc, 0.14 * sc), 0.25 * sc, 0.23 * sc, 0.22 * sc, cw, cv],
			[Vector3(0.0, body_y + 0.34 * sc, 0.34 * sc), 0.08 * sc, 0.08 * sc, 0.08 * sc, cw, cv],
			[Vector3(0.0, body_y + 0.62 * sc, 0.42 * sc), 0.08 * sc, 0.07 * sc, 0.07 * sc, cw, cv],
			[Vector3(0.0, body_y + 0.60 * sc, 0.56 * sc), 0.025 * sc, 0.02 * sc, 0.02 * sc, cw, cv],
		], bmat, 22, 3)
		root.add_child(body_mi)

		if is_flyer:
			for sgn: float in [-1.0, 1.0]:
				var w_piv := Node3D.new()
				w_piv.name = "WingL" if sgn < 0.0 else "WingR"
				w_piv.position = Vector3(sgn * 0.15 * sc, body_y + 0.05 * sc, 0.06 * sc)
				var pts_w: Array[Vector3] = [
					Vector3(-sgn * 0.06 * sc, 0.0, 0.0),
					Vector3(sgn * 0.56 * sc, 0.07 * sc, -0.06 * sc),
					Vector3(sgn * 1.18 * sc, 0.02 * sc, -0.22 * sc),
				]
				var rads_w: Array[float] = [0.11 * sc, 0.08 * sc, 0.024 * sc]
				var cols_w: Array[Color] = [cw, cw, cv]
				var wmi := OrganicLoft.build_continuous_limb(w_piv, pts_w, rads_w, cols_w, bmat, 12, 3)
				wmi.scale.y = 0.28
				root.add_child(w_piv)
		else:
			for li: int in range(2):
				var sgn2 := -1.0 if li == 0 else 1.0
				var lp := Node3D.new()
				lp.name = "Leg_%d" % li
				lp.position = Vector3(sgn2 * 0.14 * sc, body_y - 0.08 * sc, 0.02 * sc)
				var pts_l: Array[Vector3] = [
					Vector3(0.0, 0.10 * sc, 0.0),
					Vector3(0.0, -0.44 * sc, -0.07 * sc),
					Vector3(0.0, -0.88 * sc, 0.05 * sc),
				]
				var rads_l: Array[float] = [0.08 * sc, 0.044 * sc, 0.036 * sc]
				var cols_l: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(lp, pts_l, rads_l, cols_l, kmat, 12, 3)
				root.add_child(lp)
		_protos[sp] = root

	# 2. Terrestrial quadrupeds (`riser_ibex`, `tread_marmot`, `fat_tailed_sheep`, `goat`) — strictly 4 legs (`0` hexapods!)
	for q_sp: Array in [
		["riser_ibex", 1.12, "ibex_hide", true],
		["tread_marmot", 0.48, "runner_tan", false],
		["fat_tailed_sheep", 1.02, "sheep_wool", false],
		["goat", 0.94, "ibex_hide", true],
	]:
		var sp2 := str(q_sp[0])
		var sc2 := float(q_sp[1])
		var qmat := _mats[str(q_sp[2])] as Material
		var hmat := _mats["horn_keratin"] as Material
		var has_horns := bool(q_sp[3])
		var qroot := Node3D.new()
		qroot.name = "Proto_" + sp2
		var by2 := 0.70 * sc2
		var tail_r := (0.17 if sp2 == "fat_tailed_sheep" else 0.06) * sc2
		var qbody := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 - 0.05 * sc2, -0.60 * sc2), tail_r, tail_r, tail_r, cw, cv],
			[Vector3(0.0, by2 + 0.02 * sc2, -0.34 * sc2), 0.24 * sc2, 0.25 * sc2, 0.23 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.04 * sc2, 0.16 * sc2), 0.26 * sc2, 0.28 * sc2, 0.25 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.23 * sc2, 0.44 * sc2), 0.14 * sc2, 0.15 * sc2, 0.14 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.33 * sc2, 0.62 * sc2), 0.11 * sc2, 0.11 * sc2, 0.10 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.27 * sc2, 0.77 * sc2), 0.055 * sc2, 0.05 * sc2, 0.05 * sc2, cw, cv],
		], qmat, 22, 3)
		qroot.add_child(qbody)

		if has_horns:
			var h_scale := 1.0 if sp2 == "riser_ibex" else 0.55
			for hs: float in [-1.0, 1.0]:
				var pts_h: Array[Vector3] = [
					Vector3(hs * 0.06 * sc2, by2 + 0.36 * sc2, 0.58 * sc2),
					Vector3(hs * 0.16 * sc2, by2 + (0.66 * h_scale + 0.22) * sc2, 0.42 * sc2),
					Vector3(hs * 0.22 * sc2, by2 + (0.54 * h_scale + 0.18) * sc2, 0.14 * sc2),
				]
				var rads_h: Array[float] = [0.046 * sc2, 0.030 * sc2, 0.012 * sc2]
				var cols_h: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(qroot, pts_h, rads_h, cols_h, hmat, 10, 3)

		var leg_xz := [
			Vector2(-0.17, 0.23), Vector2(0.17, 0.23),
			Vector2(-0.17, -0.27), Vector2(0.17, -0.27),
		]
		for li2: int in range(4):
			var lpos: Vector2 = leg_xz[li2]
			var lp2 := Node3D.new()
			lp2.name = "Leg_%d" % li2
			lp2.position = Vector3(lpos.x * sc2, by2 - 0.08 * sc2, lpos.y * sc2)
			var pts_q: Array[Vector3] = [
				Vector3(0.0, 0.12 * sc2, 0.0),
				Vector3(0.0, -0.28 * sc2, -0.04 * sc2 if li2 >= 2 else 0.03 * sc2),
				Vector3(0.0, -0.62 * sc2, 0.02 * sc2),
			]
			var rads_q: Array[float] = [0.082 * sc2, 0.050 * sc2, 0.040 * sc2]
			var cols_q: Array[Color] = [cw, cw, cv]
			OrganicLoft.build_continuous_limb(lp2, pts_q, rads_q, cols_q, qmat, 12, 3)
			qroot.add_child(lp2)
		_protos[sp2] = qroot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "TiersTerrestrialFauna"
	parent.add_child(grp)

	var roster: Array = []
	if station_id == "lake":
		roster = [["ostrich", 4], ["runnerbird", 3], ["goldbird", 4], ["fat_tailed_sheep", 4]]
	elif station_id == "canyon":
		roster = [["riser_ibex", 4], ["runnerbird", 3], ["goldbird", 3], ["goat", 4], ["ostrich", 2]]
	elif station_id == "lip":
		roster = [["goldbird", 5], ["runnerbird", 3], ["riser_ibex", 3]]
	else:
		roster = [["tread_marmot", 5], ["riser_ibex", 4], ["fat_tailed_sheep", 4], ["ostrich", 3], ["goat", 3]]

	var rng := KRand.Stream.new(0x5452464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_flyer := (sp == "goldbird")
		var bspec := _bestiary_for(sp)
		var placed := 0
		for _try_i: int in range(n_sp * 12):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * 185.0
			var pz := (rng.next() * 2.0 - 1.0) * 185.0
			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if not is_flyer and wy > py - 0.15:
				continue
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if not is_flyer and nrm.y < 0.72:
				continue

			var inst := proto.duplicate() as Node3D
			inst.name = "TrFauna_%s_%d" % [sp, placed]
			var base_y := (maxf(py, wy) + 8.0 + 7.0 * rng.next()) if is_flyer else py
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = rng.next() * TAU
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "terrestrial")
			inst.set_meta("hexapod", false)
			inst.set_meta("taboo_sacred", sp == "goldbird")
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
				"spd": (0.85 if is_flyer else 0.42) + 0.25 * rng.next(),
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
		var ang := _time_s * spd * 0.25 + ph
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
				wp.rotation.z = sgn * sin(_time_s * 5.8 + ph) * 0.42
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
				lp.rotation.x = sin(_time_s * 4.4 + ph + lph) * 0.26
