extends RefCounted
## Godot-Native 100%-Terrestrial Thule & Boreal Fauna for NW Outer Wall (`0` Hexapods,
## `0` Bioluminescence, `roughness >= 0.62`, `clearcoat == false`):
##   1. `reindeer` — Khaayken riding & pack caribou (`Rangifer`) with palmate brow/main antlers
##   2. `musk_ox` — Shaggy qiviut-skirted `Ovibos` with curved bossed horns
##   3. `cache_vole` — Plump subarctic root-caching tundra vole (`sweetroot` hoarder)
##   4. `grey_highland_wolf` — Heavy-coated Outer Wall timber wolf
##   5. `ridge_ibex` — Granite-tor & fellfield scimitar-horned ibex
##   6. `crag_eagle` — Soaring golden Outer Wall crag eagle (`godot/nwouterwall/no_fauna.gd`)

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

var _tex_cache: Dictionary = {}
var _mats: Dictionary = {}
var _walkers: Array[Dictionary] = []
var _flyers: Array[Dictionary] = []


func clear_state() -> void:
	_walkers.clear()
	_flyers.clear()


func ensure_materials(repo: String, tf: Callable) -> void:
	if not _mats.is_empty():
		return
	var lib := repo + "/core/materials/library/"
	_mats["caribou_fur"] = _make_matte_hide(lib + "fur.camel", Color(0.54, 0.47, 0.39), 0.86, tf)
	_mats["qiviut_fur"] = _make_matte_hide(lib + "fur.wolf", Color(0.24, 0.19, 0.15), 0.90, tf)
	_mats["vole_fur"] = _make_matte_hide(lib + "fur.boar", Color(0.46, 0.36, 0.27), 0.86, tf)
	_mats["wolf_fur"] = _make_matte_hide(lib + "fur.wolf", Color(0.48, 0.47, 0.45), 0.85, tf)
	_mats["ibex_fur"] = _make_matte_hide(lib + "fur.camel", Color(0.50, 0.43, 0.34), 0.84, tf)
	_mats["eagle_plumage"] = _make_matte_hide(lib + "fur.boar", Color(0.32, 0.23, 0.16), 0.80, tf)
	_mats["antler_bone"] = _make_matte_hide(lib + "bone.horn", Color(0.76, 0.71, 0.62), 0.72, tf)


static func _make_matte_hide(lib_dir: String, tint: Color, rgh: float, tf: Callable) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(lib_dir, tf, tint, maxf(rgh, 0.68), 0.0, Vector3(2.4, 2.4, 2.4), false)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = maxf(m.roughness, 0.66)
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


static func _build_reindeer(fur_m: Material, antler_m: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", "reindeer")
	root.set_meta("is_hexapod", false)

	var cd := Color(0.48, 0.41, 0.34)
	var cv := Color(0.80, 0.77, 0.72)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 1.02, -0.82), 0.18, 0.20, 0.18, cd, cv],
		[Vector3(0.0, 1.08, -0.35), 0.27, 0.30, 0.28, cd, cv],
		[Vector3(0.0, 1.12, 0.26), 0.30, 0.34, 0.32, cd, cv],
		[Vector3(0.0, 1.28, 0.66), 0.20, 0.24, 0.26, cv, cv],
		[Vector3(0.0, 1.48, 0.96), 0.14, 0.16, 0.15, cd, cv],
		[Vector3(0.0, 1.44, 1.22), 0.09, 0.10, 0.09, cd.darkened(0.15), cv],
	], fur_m, 20, 3)
	root.add_child(body)

	# 4 Continuous Quadruped Legs (`0` hexapods!)
	for lp: Array in [
		[-0.19, 0.96, 0.36, -0.18, 0.48, 0.38, -0.18, 0.0, 0.36],
		[0.19, 0.96, 0.36, 0.18, 0.48, 0.38, 0.18, 0.0, 0.36],
		[-0.19, 0.96, -0.58, -0.20, 0.50, -0.64, -0.18, 0.0, -0.60],
		[0.19, 0.96, -0.58, 0.20, 0.50, -0.64, 0.18, 0.0, -0.60],
	]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(lp[0], lp[1], lp[2]), Vector3(lp[3], lp[4], lp[5]), Vector3(lp[6], lp[7], lp[8])],
			[0.10, 0.065, 0.052],
			[cd, cd, Color(0.22, 0.20, 0.18)],
			fur_m, 10, 2
		)

	# Sweeping Palmate Caribou Antler Beams & Brow Shovels
	var cw := Color.WHITE
	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			root,
			[
				Vector3(sgn * 0.07, 1.54, 0.96),
				Vector3(sgn * 0.26, 1.76, 0.72),
				Vector3(sgn * 0.34, 2.02, 0.84),
				Vector3(sgn * 0.24, 2.16, 1.06),
			],
			[0.036, 0.030, 0.026, 0.016],
			[cw, cw, cw, cw],
			antler_m, 8, 2
		)
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(sgn * 0.12, 1.60, 0.94), Vector3(sgn * 0.09, 1.64, 1.24)],
			[0.026, 0.038],
			[cw, cw],
			antler_m, 7, 1
		)
	return root


static func _build_musk_ox(qiv_m: Material, horn_m: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", "musk_ox")
	root.set_meta("is_hexapod", false)

	var cd := Color(0.24, 0.19, 0.15)
	var cv := Color(0.16, 0.12, 0.10)
	var saddle := Color(0.46, 0.40, 0.32)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.78, -0.92), 0.30, 0.34, 0.56, cd, cv],
		[Vector3(0.0, 0.88, -0.32), 0.48, 0.46, 0.68, saddle, cv],
		[Vector3(0.0, 0.98, 0.34), 0.52, 0.58, 0.74, cd, cv],
		[Vector3(0.0, 0.92, 0.84), 0.38, 0.42, 0.52, cd, cv],
		[Vector3(0.0, 0.80, 1.16), 0.22, 0.24, 0.24, cd, cv],
	], qiv_m, 22, 3)
	root.add_child(body)

	for lp: Array in [
		[-0.26, 0.52, 0.44], [0.26, 0.52, 0.44], [-0.26, 0.52, -0.52], [0.26, 0.52, -0.52]
	]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(lp[0], lp[1], lp[2]), Vector3(lp[0], 0.0, lp[2])],
			[0.12, 0.08],
			[cv, Color(0.68, 0.65, 0.58)],
			qiv_m, 10, 2
		)

	var cw := Color.WHITE
	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			root,
			[
				Vector3(sgn * 0.04, 1.02, 1.00),
				Vector3(sgn * 0.28, 0.88, 1.02),
				Vector3(sgn * 0.36, 0.74, 1.12),
				Vector3(sgn * 0.32, 0.90, 1.24),
			],
			[0.085, 0.055, 0.036, 0.016],
			[cw, cw, cw, cw],
			horn_m, 8, 2
		)
	return root


static func _build_quadruped(sp: String, fur_m: Material, horn_m: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", false)

	if sp == "cache_vole":
		var vc := Color(0.46, 0.36, 0.26)
		var vv := Color(0.68, 0.62, 0.54)
		var vb := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.10, -0.14), 0.05, 0.05, 0.05, vc, vv],
			[Vector3(0.0, 0.12, 0.0), 0.08, 0.08, 0.07, vc, vv],
			[Vector3(0.0, 0.11, 0.12), 0.06, 0.06, 0.05, vc, vv],
			[Vector3(0.0, 0.10, 0.19), 0.03, 0.03, 0.03, vc.darkened(0.2), vv],
		], fur_m, 14, 2)
		root.add_child(vb)
		for lp: Array in [[-0.05, 0.06], [0.05, 0.06], [-0.05, -0.08], [0.05, -0.08]]:
			OrganicLoft.build_continuous_limb(
				root, [Vector3(lp[0], 0.08, lp[1]), Vector3(lp[0], 0.0, lp[1])],
				[0.022, 0.014], [vc, vc], fur_m, 6, 1
			)
		return root

	var is_ibex := (sp == "ridge_ibex")
	var cd := Color(0.50, 0.43, 0.34) if is_ibex else Color(0.45, 0.44, 0.42)
	var cv := Color(0.74, 0.70, 0.64)
	var h0 := 0.86 if is_ibex else 0.72
	var ln := 0.68 if is_ibex else 0.74
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, h0 * 0.94, -ln), 0.15, 0.17, 0.16, cd, cv],
		[Vector3(0.0, h0, 0.0), 0.21, 0.24, 0.22, cd, cv],
		[Vector3(0.0, h0 * 1.05, ln * 0.72), 0.19, 0.22, 0.21, cd, cv],
		[Vector3(0.0, h0 * 1.28, ln * 1.05), 0.12, 0.14, 0.13, cd, cv],
		[Vector3(0.0, h0 * 1.24, ln * 1.32), 0.07, 0.08, 0.07, cd.darkened(0.18), cv],
	], fur_m, 18, 3)
	root.add_child(body)

	for lp2: Array in [[-0.14, ln * 0.55], [0.14, ln * 0.55], [-0.14, -ln * 0.72], [0.14, -ln * 0.72]]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(lp2[0], h0 * 0.86, lp2[1]), Vector3(lp2[0], h0 * 0.42, lp2[1] - 0.03), Vector3(lp2[0], 0.0, lp2[1])],
			[0.08, 0.05, 0.038],
			[cd, cd, cd.darkened(0.25)],
			fur_m, 8, 2
		)

	if is_ibex:
		var cw := Color.WHITE
		for sgn2: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(
				root,
				[
					Vector3(sgn2 * 0.05, h0 * 1.36, ln * 1.04),
					Vector3(sgn2 * 0.18, h0 * 1.72, ln * 0.76),
					Vector3(sgn2 * 0.24, h0 * 1.58, ln * 0.34),
				],
				[0.045, 0.032, 0.015],
				[cw, cw, cw],
				horn_m, 8, 2
			)
	else:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(0.0, h0 * 0.92, -ln), Vector3(0.0, h0 * 0.62, -ln - 0.42)],
			[0.07, 0.04],
			[cd, cd.darkened(0.2)],
			fur_m, 8, 2
		)
	return root


static func _build_crag_eagle(plum_m: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", "crag_eagle")
	root.set_meta("is_hexapod", false)

	var cd := Color(0.30, 0.21, 0.14)
	var cg := Color(0.62, 0.46, 0.24)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.0, -0.52), 0.09, 0.05, 0.04, cd, cd],
		[Vector3(0.0, 0.02, 0.0), 0.16, 0.13, 0.12, cd, cd],
		[Vector3(0.0, 0.05, 0.36), 0.10, 0.09, 0.09, cg, cd],
		[Vector3(0.0, 0.03, 0.52), 0.04, 0.04, 0.04, Color(0.84, 0.72, 0.22), cd],
	], plum_m, 16, 2)
	root.add_child(body)

	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(sgn * 0.10, 0.04, 0.08), Vector3(sgn * 0.68, 0.12, 0.04), Vector3(sgn * 1.28, 0.06, -0.14)],
			[0.14, 0.11, 0.04],
			[cd, cd, cd.darkened(0.18)],
			plum_m, 8, 2
		)
	return root


func spawn_station_fauna(parent: Node3D, station_id: String, sampler: RefCounted) -> Dictionary:
	clear_state()
	var grp := Node3D.new()
	grp.name = "NwOuterWallTerrestrialFauna"
	parent.add_child(grp)

	var roster: Dictionary = {}
	match station_id:
		"steppe":
			roster = {"reindeer": 6, "musk_ox": 4, "cache_vole": 6, "grey_highland_wolf": 3, "ridge_ibex": 4, "crag_eagle": 3}
		"taiga":
			roster = {"reindeer": 8, "musk_ox": 4, "cache_vole": 5, "grey_highland_wolf": 4, "crag_eagle": 3}
		_:
			roster = {"musk_ox": 6, "reindeer": 5, "ridge_ibex": 6, "cache_vole": 4, "grey_highland_wolf": 2, "crag_eagle": 4}

	var rng := KRand.Stream.new(0x4E4F464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0

	for sp: String in roster.keys():
		var cnt := int(roster[sp])
		counts[sp] = 0
		for ii: int in range(cnt):
			if sp == "crag_eagle":
				var cx := (rng.next() * 2.0 - 1.0) * 140.0
				var cz := (rng.next() * 2.0 - 1.0) * 140.0
				var gy := float(sampler.call("terrain_h", cx, cz))
				var eg := _build_crag_eagle(_mats["eagle_plumage"] as Material, "NoFauna_crag_eagle_%d" % ii)
				var alt := gy + 26.0 + 18.0 * rng.next()
				eg.position = Vector3(cx, alt, cz)
				grp.add_child(eg)
				_flyers.append({"node": eg, "center": Vector2(cx, cz), "rad": 28.0 + 18.0 * rng.next(), "alt": alt, "phase": rng.next() * TAU, "spd": 0.28 + 0.12 * rng.next()})
				counts[sp] = int(counts[sp]) + 1
				total += 1
				continue

			var placed := false
			for _tr: int in range(28):
				var px := (rng.next() * 2.0 - 1.0) * 185.0
				var pz := (rng.next() * 2.0 - 1.0) * 185.0
				var py := float(sampler.call("terrain_h", px, pz))
				if float(sampler.call("water_h", px, pz)) > py - 0.20:
					continue
				var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
				if nrm.y < 0.72:
					continue
				var inst: Node3D = null
				if sp == "reindeer":
					inst = _build_reindeer(_mats["caribou_fur"] as Material, _mats["antler_bone"] as Material, "NoFauna_reindeer_%d" % ii)
				elif sp == "musk_ox":
					inst = _build_musk_ox(_mats["qiviut_fur"] as Material, _mats["antler_bone"] as Material, "NoFauna_musk_ox_%d" % ii)
				elif sp == "cache_vole":
					inst = _build_quadruped(sp, _mats["vole_fur"] as Material, _mats["antler_bone"] as Material, "NoFauna_cache_vole_%d" % ii)
				elif sp == "grey_highland_wolf":
					inst = _build_quadruped(sp, _mats["wolf_fur"] as Material, _mats["antler_bone"] as Material, "NoFauna_wolf_%d" % ii)
				else:
					inst = _build_quadruped(sp, _mats["ibex_fur"] as Material, _mats["antler_bone"] as Material, "NoFauna_ibex_%d" % ii)
				var yaw := rng.next() * TAU
				inst.position = Vector3(px, py, pz)
				inst.rotation.y = yaw
				grp.add_child(inst)
				_walkers.append({"node": inst, "home": Vector2(px, pz), "yaw": yaw, "phase": rng.next() * TAU, "spd": 0.85 if sp != "cache_vole" else 0.45})
				counts[sp] = int(counts[sp]) + 1
				total += 1
				placed = true
				break
			if not placed:
				pass

	return {
		"total_fauna": total,
		"species_counts": counts,
		"hexapod_count": 0,
	}


func step_fauna(delta: float, sampler: RefCounted) -> void:
	for rec: Dictionary in _walkers:
		var nd := rec["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var ph := float(rec["phase"]) + delta * 0.42
		rec["phase"] = ph
		var yaw := float(rec["yaw"]) + sin(ph * 0.7) * delta * 0.25
		rec["yaw"] = yaw
		var spd := float(rec["spd"]) * (0.5 + 0.5 * sin(ph * 1.3))
		var nx := clampf(nd.position.x + sin(yaw) * spd * delta, -225.0, 225.0)
		var nz := clampf(nd.position.z + cos(yaw) * spd * delta, -225.0, 225.0)
		var ny := float(sampler.call("terrain_h", nx, nz))
		if float(sampler.call("water_h", nx, nz)) > ny - 0.15:
			rec["yaw"] = yaw + PI * 0.75
			continue
		nd.position = Vector3(nx, ny, nz)
		nd.rotation.y = yaw

	for fl: Dictionary in _flyers:
		var fn := fl["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var fph := float(fl["phase"]) + delta * float(fl["spd"])
		fl["phase"] = fph
		var ctr: Vector2 = fl["center"]
		var rad := float(fl["rad"])
		var fx := ctr.x + cos(fph) * rad
		var fz := ctr.y + sin(fph) * rad
		fn.position = Vector3(fx, float(fl["alt"]) + 1.8 * sin(fph * 2.0), fz)
		fn.rotation.y = atan2(-sin(fph), cos(fph))
