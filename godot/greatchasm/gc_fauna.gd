extends RefCounted
## Great Chasm ~50% Terrestrial / ~50% Native 6-Limbed Hexapod Fauna Guild (`0` Bioluminescence,
## High-Poly Catmull-Rom `OrganicLoft.loft_organic_body` + `build_continuous_limb`, Matte
## Roughness >= 0.60, `clearcoat == false`, `KCombatBestiary._spec` Metadata):
##   Native 6-Limbed Hexapods (strictly 6 rooted legs!):
##     1. `halite_sifter`      — Colossal 5.7 m, 2.2 t armoured salt-pan grazer on `deep`
##     2. `cable_stryder`      — Long-limbed graben cliff & dike hexapod (`bench`, `eastrim`, `sill`)
##     3. `stalker_hexapod`    — Ambush boulder predator (`headwall`, `bench`, `deep`)
##   Terrestrial / Caravan Guild:
##     4. `yuni_draught_beast` — Heavy 4-legged Yuni caravan pack beast (`sill`, `bench`)
##     5. `ostrich`            — Coyote saddle/plume ratite (`sill`, `headwall`)
##     6. `runnerbird`         — Swift graben road bird (`sill`, `bench`, `headwall`)
##     7. `goldbird`           — Soaring rim totem bird (`sill`, `headwall`)
## (`godot/greatchasm/gc_fauna.gd`).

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
	_mats["sifter_carapace"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tf, Color(0.56, 0.52, 0.44), 0.66, 0.04, Vector3(1.8, 1.8, 1.8), false)
	_mats["hex_dark"] = OhSereneFauna.make_pbr(lib + "organic.chitin", tf, Color(0.24, 0.22, 0.20), 0.64, 0.04, Vector3(2.2, 2.2, 2.2), false)
	_mats["draught_hide"] = OhSereneFauna.make_pbr(lib + "fur.yak", tf, Color(0.48, 0.36, 0.24), 0.82, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["ostrich_plume"] = OhSereneFauna.make_pbr(lib + "fur.wolf", tf, Color(0.22, 0.21, 0.23), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["runner_tan"] = OhSereneFauna.make_pbr(lib + "fur.boar", tf, Color(0.56, 0.43, 0.28), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["sacred_gold"] = OhSereneFauna.make_pbr(lib + "cloth.silk", tf, Color(0.88, 0.66, 0.16), 0.64, 0.04, Vector3(2.6, 2.6, 2.6), false)

	for mk: String in _mats.keys():
		var sm := _mats[mk] as StandardMaterial3D
		if sm != null:
			sm.vertex_color_use_as_albedo = true
			sm.roughness = maxf(sm.roughness, 0.60)
			sm.emission_enabled = false
			sm.clearcoat_enabled = false

	_build_prototypes()


func _bestiary_for(sp: String) -> Dictionary:
	match sp:
		"halite_sifter":
			return KCombatBestiary._spec("halite_sifter", "fauna", "crab", [2.65, 2.35, 5.70])
		"cable_stryder":
			return KCombatBestiary._spec("cable_stryder", "fauna", "crab", [1.35, 1.55, 2.15])
		"stalker_hexapod":
			return KCombatBestiary._spec("stalker_hexapod", "fauna", "cat", [1.25, 1.15, 2.35])
		"yuni_draught_beast":
			return KCombatBestiary._spec("yuni_draught_beast", "fauna", "grazer", [1.35, 1.95, 2.75])
		"ostrich":
			return KCombatBestiary._spec("ostrich", "fauna", "grazer", [0.95, 2.25, 1.75])
		"runnerbird":
			return KCombatBestiary._spec("runnerbird", "fauna", "lizard", [0.55, 1.05, 1.15])
		_:
			return KCombatBestiary._spec("goldbird", "fauna", "cat", [1.65, 0.45, 0.95])


func _build_prototypes() -> void:
	var cw := Color.WHITE
	var cv := Color(0.84, 0.82, 0.78)

	# 1. Native 6-Limbed Hexapods (`halite_sifter` 5.7 m armoured giant, `cable_stryder`, `stalker_hexapod`) — STRICTLY 6 LEGS!
	for h_sp: Array in [
		["halite_sifter", 2.85, 1.35, "sifter_carapace", true],
		["cable_stryder", 1.22, 1.45, "hex_dark", false],
		["stalker_hexapod", 1.35, 0.92, "hex_dark", false],
	]:
		var sp := str(h_sp[0])
		var len_sc := float(h_sp[1])
		var leg_h := float(h_sp[2])
		var hmat := _mats[str(h_sp[3])] as Material
		var is_sifter := bool(h_sp[4])
		var hroot := Node3D.new()
		hroot.name = "Proto_" + sp

		var by := leg_h
		var wid := (0.62 if is_sifter else 0.28) * len_sc * 0.55
		var body_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by - 0.08 * len_sc, -0.95 * len_sc), 0.12 * wid, 0.10 * wid, 0.08 * wid, cw, cv],
			[Vector3(0.0, by + 0.06 * len_sc, -0.52 * len_sc), 0.92 * wid, 0.76 * wid, 0.46 * wid, cw, cv],
			[Vector3(0.0, by + 0.12 * len_sc, 0.0), 1.08 * wid, 0.88 * wid, 0.52 * wid, cw, cv],
			[Vector3(0.0, by + 0.08 * len_sc, 0.52 * len_sc), 0.88 * wid, 0.72 * wid, 0.45 * wid, cw, cv],
			[Vector3(0.0, by - 0.06 * len_sc, 0.88 * len_sc), 0.52 * wid, 0.42 * wid, 0.34 * wid, cw, cv],
			[Vector3(0.0, by - 0.20 * len_sc, 1.05 * len_sc), (0.48 if is_sifter else 0.18) * wid, 0.18 * wid, 0.14 * wid, cw, cv],
		], hmat, 24, 3)
		hroot.add_child(body_mi)

		# 6 continuously lofted articulated hexapod limbs (`Leg_0..Leg_5`) rooted deep inside carapace!
		var z_stations := [0.44 * len_sc, 0.0, -0.44 * len_sc]
		var leg_idx := 0
		for pair_i: int in range(3):
			var lz := float(z_stations[pair_i])
			for sgn: float in [-1.0, 1.0]:
				var lp := Node3D.new()
				lp.name = "Leg_%d" % leg_idx
				lp.position = Vector3(sgn * wid * 0.72, by - 0.04 * len_sc, lz)
				var reach := (0.68 if is_sifter else 0.82) * leg_h
				var pts_h: Array[Vector3] = [
					Vector3(-sgn * 0.12 * wid, 0.08, 0.0),
					Vector3(sgn * reach * 0.72, 0.18 * leg_h, 0.06 * float(1 - pair_i)),
					Vector3(sgn * reach, -by + 0.02, 0.10 * float(1 - pair_i)),
				]
				var r0 := (0.20 if is_sifter else 0.09)
				var rads_h: Array[float] = [r0, r0 * 0.68, r0 * 0.36]
				var cols_h: Array[Color] = [cw, cw, cv]
				OrganicLoft.build_continuous_limb(lp, pts_h, rads_h, cols_h, hmat, 12, 3)
				hroot.add_child(lp)
				leg_idx += 1
		_protos[sp] = hroot

	# 2. Yuni Caravan Draught Beast (4-legged heavy terrestrial pack mammal)
	var droot := Node3D.new()
	droot.name = "Proto_yuni_draught_beast"
	var dmat := _mats["draught_hide"] as Material
	var dby := 1.18
	var dbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, dby - 0.10, -1.05), 0.10, 0.10, 0.10, cw, cv],
		[Vector3(0.0, dby + 0.06, -0.56), 0.48, 0.52, 0.44, cw, cv],
		[Vector3(0.0, dby + 0.16, 0.12), 0.54, 0.62, 0.48, cw, cv],
		[Vector3(0.0, dby + 0.34, 0.68), 0.26, 0.28, 0.26, cw, cv],
		[Vector3(0.0, dby + 0.42, 0.98), 0.20, 0.20, 0.18, cw, cv],
		[Vector3(0.0, dby + 0.30, 1.22), 0.12, 0.11, 0.10, cw, cv],
	], dmat, 24, 3)
	droot.add_child(dbody)
	var dlegs := [Vector2(-0.32, 0.42), Vector2(0.32, 0.42), Vector2(-0.32, -0.48), Vector2(0.32, -0.48)]
	for di: int in range(4):
		var dl: Vector2 = dlegs[di]
		var dlp := Node3D.new()
		dlp.name = "Leg_%d" % di
		dlp.position = Vector3(dl.x, dby - 0.14, dl.y)
		var pts_d: Array[Vector3] = [Vector3(0.0, 0.18, 0.0), Vector3(0.0, -0.48, -0.05), Vector3(0.0, -1.04, 0.03)]
		var rads_d: Array[float] = [0.16, 0.11, 0.095]
		var cols_d: Array[Color] = [cw, cw, cv]
		OrganicLoft.build_continuous_limb(dlp, pts_d, rads_d, cols_d, dmat, 12, 3)
		droot.add_child(dlp)
	_protos["yuni_draught_beast"] = droot

	# 3. Terrestrial Birds (`ostrich`, `runnerbird`, `goldbird`)
	for b_sp2: Array in [
		["ostrich", 1.85, "ostrich_plume", false],
		["runnerbird", 0.95, "runner_tan", false],
		["goldbird", 0.88, "sacred_gold", true],
	]:
		var sp2 := str(b_sp2[0])
		var sc2 := float(b_sp2[1])
		var bmat2 := _mats[str(b_sp2[2])] as Material
		var is_fly := bool(b_sp2[3])
		var broot := Node3D.new()
		broot.name = "Proto_" + sp2
		var by2 := (0.42 if is_fly else 0.96) * sc2
		var bmi2 := OrganicLoft.loft_organic_body([
			[Vector3(0.0, by2 + 0.04 * sc2, -0.46 * sc2), 0.05 * sc2, 0.04 * sc2, 0.04 * sc2, cw, cv],
			[Vector3(0.0, by2, -0.18 * sc2), 0.23 * sc2, 0.21 * sc2, 0.20 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.04 * sc2, 0.14 * sc2), 0.25 * sc2, 0.23 * sc2, 0.22 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.34 * sc2, 0.34 * sc2), 0.08 * sc2, 0.08 * sc2, 0.08 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.62 * sc2, 0.42 * sc2), 0.08 * sc2, 0.07 * sc2, 0.07 * sc2, cw, cv],
			[Vector3(0.0, by2 + 0.60 * sc2, 0.56 * sc2), 0.025 * sc2, 0.02 * sc2, 0.02 * sc2, cw, cv],
		], bmat2, 22, 3)
		broot.add_child(bmi2)
		if is_fly:
			for sgn2: float in [-1.0, 1.0]:
				var wp2 := Node3D.new()
				wp2.name = "WingL" if sgn2 < 0.0 else "WingR"
				wp2.position = Vector3(sgn2 * 0.15 * sc2, by2 + 0.05 * sc2, 0.06 * sc2)
				var pts_w2: Array[Vector3] = [
					Vector3(-sgn2 * 0.06 * sc2, 0.0, 0.0),
					Vector3(sgn2 * 0.56 * sc2, 0.07 * sc2, -0.06 * sc2),
					Vector3(sgn2 * 1.18 * sc2, 0.02 * sc2, -0.22 * sc2),
				]
				var rads_w2: Array[float] = [0.11 * sc2, 0.08 * sc2, 0.024 * sc2]
				var cols_w2: Array[Color] = [cw, cw, cv]
				var wmi2 := OrganicLoft.build_continuous_limb(wp2, pts_w2, rads_w2, cols_w2, bmat2, 12, 3)
				wmi2.scale.y = 0.28
				broot.add_child(wp2)
		else:
			for li3: int in range(2):
				var sgn3 := -1.0 if li3 == 0 else 1.0
				var lp3 := Node3D.new()
				lp3.name = "Leg_%d" % li3
				lp3.position = Vector3(sgn3 * 0.14 * sc2, by2 - 0.08 * sc2, 0.02 * sc2)
				var pts_l3: Array[Vector3] = [Vector3(0.0, 0.10 * sc2, 0.0), Vector3(0.0, -0.44 * sc2, -0.07 * sc2), Vector3(0.0, -0.88 * sc2, 0.05 * sc2)]
				var rads_l3: Array[float] = [0.08 * sc2, 0.044 * sc2, 0.036 * sc2]
				var cols_l3: Array[Color] = [cw, cw, cw]
				OrganicLoft.build_continuous_limb(lp3, pts_l3, rads_l3, cols_l3, _mats["hex_dark"] as Material, 12, 3)
				broot.add_child(lp3)
		_protos[sp2] = broot


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_all()
	var grp := Node3D.new()
	grp.name = "GreatChasmFauna"
	parent.add_child(grp)

	var roster: Array = []
	if station_id == "sill":
		roster = [["yuni_draught_beast", 4], ["ostrich", 3], ["runnerbird", 3], ["goldbird", 2], ["cable_stryder", 3]]
	elif station_id == "bench":
		roster = [["yuni_draught_beast", 3], ["cable_stryder", 4], ["stalker_hexapod", 2], ["runnerbird", 3]]
	elif station_id == "deep":
		# Prominent 5.7 m 6-limbed `halite_sifter` grazers across the -1,180 m salt-and-komatiite floor!
		roster = [["halite_sifter", 5], ["stalker_hexapod", 3]]
	elif station_id == "headwall":
		roster = [["stalker_hexapod", 4], ["cable_stryder", 3], ["ostrich", 3], ["runnerbird", 3], ["goldbird", 2]]
	else:
		roster = [["cable_stryder", 5]]

	var rng := KRand.Stream.new(0x4743464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hex_count := 0

	# Guarantee 2 hero `halite_sifter` giants right in view on `deep`!
	var fixed_sifters := [Vector2(-24.0, -14.0), Vector2(18.0, -32.0)]

	for pair: Array in roster:
		var sp := str(pair[0])
		var n_sp := int(pair[1])
		var proto := _protos.get(sp) as Node3D
		if proto == null:
			continue
		var is_hex := sp in ["halite_sifter", "cable_stryder", "stalker_hexapod"]
		var is_flyer := (sp == "goldbird")
		var bspec := _bestiary_for(sp)
		var placed := 0
		for try_i: int in range(n_sp * 12):
			if placed >= n_sp:
				break
			var px := (rng.next() * 2.0 - 1.0) * 165.0
			var pz := (rng.next() * 2.0 - 1.0) * 165.0
			if sp == "halite_sifter" and placed < fixed_sifters.size() and try_i < 4:
				px = fixed_sifters[placed].x
				pz = fixed_sifters[placed].y
			if station_id == "eastrim" and px < -20.0:
				continue
			var py := float(sampler.call("terrain_h", px, pz))
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
			if not is_flyer and nrm.y < 0.70:
				continue

			var inst := proto.duplicate() as Node3D
			inst.name = "GcFauna_%s_%d" % [sp, placed]
			var base_y := (py + 9.0 + 6.0 * rng.next()) if is_flyer else py
			inst.position = Vector3(px, base_y, pz)
			inst.rotation.y = rng.next() * TAU
			inst.set_meta("species", sp)
			inst.set_meta("lineage", "hexapod" if is_hex else "terrestrial")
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
				"hex": is_hex,
				"home": Vector2(px, pz),
				"rad": (8.0 if sp == "halite_sifter" else 14.0) + 10.0 * rng.next(),
				"spd": (0.22 if sp == "halite_sifter" else (0.85 if is_flyer else 0.44)) + 0.18 * rng.next(),
				"ph": rng.next() * TAU,
				"agl": base_y - py,
				"legs": legs,
				"sampler": sampler,
			})
			placed += 1
			total += 1
			if is_hex:
				hex_count += 1
		counts[sp] = placed

	return {
		"total_fauna": total,
		"species_counts": counts,
		"hexapod_count": hex_count,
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
		if bool(rec["flyer"]):
			nd.position = Vector3(nx, gy + float(rec["agl"]) + sin(_time_s * 1.8 + ph) * 0.9, nz)
			nd.rotation.y = atan2(-sin(ang) * rad, cos(ang * 0.85) * rad * 0.85)
			var wings: Array = rec["legs"]
			for wi: int in range(wings.size()):
				var wp := wings[wi] as Node3D
				var sgn := -1.0 if wi == 0 else 1.0
				wp.rotation.z = sgn * sin(_time_s * 5.8 + ph) * 0.42
		else:
			var prev := Vector2(nd.position.x, nd.position.z)
			nd.position = Vector3(nx, gy, nz)
			var dv := Vector2(nx, nz) - prev
			if dv.length_squared() > 1e-6:
				nd.rotation.y = atan2(dv.x, dv.y)
			var legs: Array = rec["legs"]
			for li: int in range(legs.size()):
				var lp := legs[li] as Node3D
				# Alternating tripod gait on 6-limbed hexapods!
				var lph := float(li % 2) * PI + float(li / 2) * 0.55
				lp.rotation.x = sin(_time_s * 3.8 + ph + lph) * 0.22
