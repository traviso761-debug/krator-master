extends RefCounted
## Godot-Native Eigenweapon-Aligned Fauna for The Cut (`8` Species, Strict `{0.7, 1.0, 1.4}`
## Discrete Eigenvalue Size Quantisation & Orthogonal `CUT.field` Resting/Flight Alignment on
## `floor` where `s > 0.5`, `0` Bioluminescence, `roughness >= 0.62`, `clearcoat == false`):
##   1. `chamber_climber` (6-limbed xeno hexapod endemic to The Cut, denning inside warp-bitten `hyperbamboo` chambers!)
##   2. `lodestar_moth` (large dusty-jade silk moth flying straight along `CUT.field(x, z)` radial/tangential lines!)
##   3. `marsh_strider` (6-limbed wading hexapod along Upper Salt Lake reed beds)
##   4. `lowland_aurochs` (heavy-horned salt-steppe grazer resting orthogonal to `CUT.field`)
##   5. `swift_pronghorn` (ranked salt-flat sprinter)
##   6. `ridge_ibex` (`+4,936 m` broken Outer Wall crest crag climber)
##   7. `red_dire_fox` (`wall` terrace & ravine hunter)
##   8. `giant_catfish` (endorheic Upper Salt Lake creek mouth swimmer) (`godot/cut/ct_fauna.gd`)

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const CtEigenFloraAndBowl := preload("res://cut/ct_eigen_flora_and_bowl.gd")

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
	_mats["jade_chitin"] = _make_matte_mat(lib + "organic.chitin", Color(0.24, 0.48, 0.28), 0.70, tf)
	_mats["strider_chitin"] = _make_matte_mat(lib + "organic.chitin", Color(0.38, 0.44, 0.34), 0.72, tf)
	_mats["moth_wing"] = _make_matte_mat(lib + "wool.fleece.soft", Color(0.58, 0.66, 0.56), 0.82, tf)
	_mats["aurochs_hide"] = _make_matte_mat(lib + "fur.boar", Color(0.28, 0.20, 0.15), 0.86, tf)
	_mats["pronghorn_hide"] = _make_matte_mat(lib + "fur.camel", Color(0.66, 0.50, 0.30), 0.84, tf)
	_mats["ibex_hide"] = _make_matte_mat(lib + "fur.camel", Color(0.50, 0.44, 0.36), 0.85, tf)
	_mats["fox_hide"] = _make_matte_mat(lib + "fur.wolf", Color(0.64, 0.30, 0.16), 0.84, tf)
	_mats["catfish_skin"] = _make_matte_mat(lib + "organic.chitin", Color(0.26, 0.30, 0.32), 0.68, tf)
	_mats["horn_mat"] = _make_matte_mat(lib + "bone.horn", Color(0.76, 0.72, 0.64), 0.72, tf)


static func _make_matte_mat(lib_dir: String, tint: Color, rgh: float, tf: Callable) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(lib_dir, tf, tint, maxf(rgh, 0.66), 0.0, Vector3(2.4, 2.4, 2.4), false)
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = maxf(m.roughness, 0.64)
	m.metallic = 0.0
	m.metallic_specular = 0.10
	m.clearcoat_enabled = false
	m.emission_enabled = false
	return m


static func _build_hexapod(sp: String, mat: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", true)

	var is_strider := (sp == "marsh_strider")
	var cd := Color(0.36, 0.44, 0.32) if is_strider else Color(0.20, 0.48, 0.26)
	var cv := Color(0.68, 0.66, 0.52)
	var h0 := 1.05 if is_strider else 0.28
	var ln := 0.46 if is_strider else 0.38

	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, h0, -ln), 0.08, 0.08, 0.07, cd, cv],
		[Vector3(0.0, h0 + 0.04, -ln * 0.3), 0.14, 0.13, 0.11, cd, cv],
		[Vector3(0.0, h0 + 0.05, ln * 0.35), 0.15, 0.14, 0.12, cd, cv],
		[Vector3(0.0, h0 + 0.08, ln * 0.85), 0.10, 0.10, 0.09, cd.lightened(0.12), cv],
		[Vector3(0.0, h0 + 0.06, ln * 1.15), 0.05, 0.05, 0.05, cd.darkened(0.18), cv],
	], mat, 18, 2)
	root.add_child(body)

	# 6 Continuous Articulated Hexapod Limbs (`3` pairs -> `6` limbs total!)
	for pair_z: float in [-ln * 0.48, 0.0, ln * 0.48]:
		for sgn: float in [-1.0, 1.0]:
			var span := 0.56 if is_strider else 0.32
			OrganicLoft.build_continuous_limb(
				root,
				[
					Vector3(sgn * 0.10, h0 + 0.02, pair_z),
					Vector3(sgn * span, h0 * 0.62 + 0.10, pair_z + 0.04),
					Vector3(sgn * (span * 0.85), 0.0, pair_z),
				],
				[0.036, 0.024, 0.015],
				[cd, cd, cd.darkened(0.24)],
				mat, 8, 2
			)
	return root


static func _build_lodestar_moth(mat: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", "lodestar_moth")
	root.set_meta("is_hexapod", true)

	var cd := Color(0.52, 0.62, 0.52)
	var cv := Color(0.76, 0.80, 0.74)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.0, -0.22), 0.05, 0.05, 0.04, cd, cv],
		[Vector3(0.0, 0.02, 0.0), 0.08, 0.07, 0.07, cd, cv],
		[Vector3(0.0, 0.03, 0.18), 0.05, 0.05, 0.05, cv, cv],
	], mat, 14, 2)
	root.add_child(body)

	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(sgn * 0.06, 0.03, 0.04), Vector3(sgn * 0.36, 0.08, 0.08), Vector3(sgn * 0.58, 0.04, -0.06)],
			[0.14, 0.16, 0.05],
			[cd, cv, cd.darkened(0.15)],
			mat, 8, 2
		)
	return root


static func _build_quadruped_or_fish(sp: String, mat: Material, horn_m: Material, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = tag
	root.set_meta("species", sp)
	root.set_meta("is_hexapod", false)

	if sp == "giant_catfish":
		var fc := Color(0.24, 0.28, 0.30)
		var fv := Color(0.58, 0.60, 0.56)
		var fb := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.0, -0.68), 0.04, 0.12, 0.10, fc, fv],
			[Vector3(0.0, 0.02, -0.20), 0.16, 0.14, 0.12, fc, fv],
			[Vector3(0.0, 0.04, 0.28), 0.24, 0.16, 0.14, fc, fv],
			[Vector3(0.0, 0.02, 0.62), 0.20, 0.10, 0.09, fc, fv],
		], mat, 16, 2)
		root.add_child(fb)
		for sgn: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(
				root, [Vector3(sgn * 0.16, 0.0, 0.58), Vector3(sgn * 0.42, -0.04, 0.72)],
				[0.018, 0.006], [fc, fc], mat, 6, 1
			)
		return root

	var is_aur := (sp == "lowland_aurochs")
	var h0 := 1.18 if is_aur else (0.92 if sp == "swift_pronghorn" else (0.86 if sp == "ridge_ibex" else 0.48))
	var ln := 0.96 if is_aur else (0.68 if sp != "red_dire_fox" else 0.52)
	var rb := 0.36 if is_aur else (0.21 if sp != "red_dire_fox" else 0.14)
	var cd := Color(0.28, 0.20, 0.15) if is_aur else (
		Color(0.66, 0.50, 0.30) if sp == "swift_pronghorn" else (
			Color(0.50, 0.44, 0.36) if sp == "ridge_ibex" else Color(0.64, 0.30, 0.16)
		)
	)
	var cv := Color(0.76, 0.72, 0.66)
	var body := OrganicLoft.loft_organic_body([
		[Vector3(0.0, h0 * 0.95, -ln), rb * 0.65, rb * 0.72, rb * 0.68, cd, cv],
		[Vector3(0.0, h0, 0.0), rb, rb * 1.10, rb * 1.05, cd, cv],
		[Vector3(0.0, h0 * 1.06, ln * 0.68), rb * 0.96, rb * 1.16, rb * 1.08, cd, cv],
		[Vector3(0.0, h0 * 1.24, ln * 1.02), rb * 0.55, rb * 0.62, rb * 0.58, cd, cv],
		[Vector3(0.0, h0 * 1.18, ln * 1.28), rb * 0.34, rb * 0.38, rb * 0.35, cd.darkened(0.18), cv],
	], mat, 18, 3)
	root.add_child(body)

	for lp: Array in [[-rb * 0.62, ln * 0.54], [rb * 0.62, ln * 0.54], [-rb * 0.62, -ln * 0.72], [rb * 0.62, -ln * 0.72]]:
		OrganicLoft.build_continuous_limb(
			root,
			[Vector3(lp[0], h0 * 0.86, lp[1]), Vector3(lp[0], h0 * 0.42, lp[1]), Vector3(lp[0], 0.0, lp[1])],
			[rb * 0.32, rb * 0.20, rb * 0.16],
			[cd, cd, cd.darkened(0.25)],
			mat, 8, 2
		)

	if sp in ["lowland_aurochs", "ridge_ibex", "swift_pronghorn"]:
		var cw := Color.WHITE
		for sgn2: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(
				root,
				[
					Vector3(sgn2 * rb * 0.30, h0 * 1.30, ln * 1.04),
					Vector3(sgn2 * rb * 1.15, h0 * 1.54, ln * (1.18 if is_aur else 0.82)),
				],
				[0.055 if is_aur else 0.036, 0.018],
				[cw, cw],
				horn_m, 8, 1
			)
	return root


func spawn_station_fauna(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	out_fauna_scales: Array
) -> Dictionary:
	clear_state()
	var grp := Node3D.new()
	grp.name = "CutEigenFauna"
	parent.add_child(grp)

	var s_warp := CtEigenFloraAndBowl.warp_strength(station_id)
	var enforce_quant := (s_warp > 0.5) # `floor` (`s = 0.80`) strictly quantises to `{0.7, 1.0, 1.4}`!

	var roster: Dictionary = {}
	match station_id:
		"floor":
			roster = {
				"chamber_climber": 7,
				"lodestar_moth": 8,
				"marsh_strider": 5,
				"lowland_aurochs": 5,
				"swift_pronghorn": 5,
				"giant_catfish": 4,
			}
		"wall":
			roster = {
				"chamber_climber": 4,
				"lodestar_moth": 5,
				"red_dire_fox": 4,
				"swift_pronghorn": 4,
				"ridge_ibex": 3,
			}
		_:
			roster = {
				"ridge_ibex": 7,
				"red_dire_fox": 3,
				"lodestar_moth": 3,
			}

	var rng := KRand.Stream.new(0x4354464E + station_id.hash())
	var counts: Dictionary = {}
	var total := 0
	var hexapods := 0

	for sp: String in roster.keys():
		var cnt := int(roster[sp])
		counts[sp] = 0
		for ii: int in range(cnt):
			var q_sc := CtEigenFloraAndBowl.quantize_eigen_scale(rng.next()) if enforce_quant else (0.88 + 0.24 * rng.next())

			if sp == "lodestar_moth":
				var mx := (rng.next() * 2.0 - 1.0) * 145.0
				var mz := 20.0 + (rng.next() * 2.0 - 1.0) * 95.0
				var gy := float(sampler.call("terrain_h", mx, mz))
				var fdir := CtEigenFloraAndBowl.cut_field_dir(mx, mz)
				var moth := _build_lodestar_moth(_mats["moth_wing"] as Material, "CutFauna_lodestar_moth_%d" % ii)
				moth.scale = Vector3.ONE * q_sc
				moth.set_meta("eigen_scale", q_sc)
				var alt := gy + 3.4 + 3.2 * rng.next()
				moth.position = Vector3(mx, alt, mz)
				moth.rotation.y = atan2(fdir.x, fdir.y)
				grp.add_child(moth)
				_flyers.append({"node": moth, "home": Vector2(mx, mz), "dir": fdir, "alt": alt, "phase": rng.next() * TAU})
				if enforce_quant:
					out_fauna_scales.append(q_sc)
				counts[sp] = int(counts[sp]) + 1
				total += 1
				hexapods += 1
				continue

			for _tr: int in range(32):
				var px := (rng.next() * 2.0 - 1.0) * 180.0
				var pz := (rng.next() * 2.0 - 1.0) * 180.0
				if station_id == "face" and pz < 22.0:
					continue
				var py := float(sampler.call("terrain_h", px, pz))
				var wy := float(sampler.call("water_h", px, pz))
				if sp == "giant_catfish":
					if wy < py + 0.35:
						continue
					py = wy - 0.22
				else:
					if wy > py - 0.18:
						continue
					var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
					if nrm.y < 0.70:
						continue

				var inst: Node3D = null
				if sp == "chamber_climber":
					inst = _build_hexapod(sp, _mats["jade_chitin"] as Material, "CutFauna_chamber_climber_%d" % ii)
				elif sp == "marsh_strider":
					inst = _build_hexapod(sp, _mats["strider_chitin"] as Material, "CutFauna_marsh_strider_%d" % ii)
				elif sp == "lowland_aurochs":
					inst = _build_quadruped_or_fish(sp, _mats["aurochs_hide"] as Material, _mats["horn_mat"] as Material, "CutFauna_aurochs_%d" % ii)
				elif sp == "swift_pronghorn":
					inst = _build_quadruped_or_fish(sp, _mats["pronghorn_hide"] as Material, _mats["horn_mat"] as Material, "CutFauna_pronghorn_%d" % ii)
				elif sp == "ridge_ibex":
					inst = _build_quadruped_or_fish(sp, _mats["ibex_hide"] as Material, _mats["horn_mat"] as Material, "CutFauna_ibex_%d" % ii)
				elif sp == "red_dire_fox":
					inst = _build_quadruped_or_fish(sp, _mats["fox_hide"] as Material, _mats["horn_mat"] as Material, "CutFauna_fox_%d" % ii)
				else:
					inst = _build_quadruped_or_fish(sp, _mats["catfish_skin"] as Material, _mats["horn_mat"] as Material, "CutFauna_catfish_%d" % ii)

				var fdir2 := CtEigenFloraAndBowl.cut_field_dir(px, pz)
				# Orthogonal resting axis alignment along or perpendicular to `CUT.field(x, z)` where `s > 0.5`!
				var yaw := (atan2(fdir2.x, fdir2.y) + float(ii % 2) * PI * 0.5) if enforce_quant else (rng.next() * TAU)
				inst.scale = Vector3.ONE * q_sc
				inst.set_meta("eigen_scale", q_sc)
				inst.position = Vector3(px, py, pz)
				inst.rotation.y = yaw
				grp.add_child(inst)
				_walkers.append({"node": inst, "yaw": yaw, "dir": fdir2, "phase": rng.next() * TAU, "is_fish": sp == "giant_catfish", "quant": enforce_quant})
				if enforce_quant:
					out_fauna_scales.append(q_sc)
				counts[sp] = int(counts[sp]) + 1
				total += 1
				if bool(inst.get_meta("is_hexapod", false)):
					hexapods += 1
				break

	return {
		"total_fauna": total,
		"species_counts": counts,
		"hexapod_count": hexapods,
	}


func step_fauna(delta: float, sampler: RefCounted) -> void:
	for rec: Dictionary in _walkers:
		var nd := rec["node"] as Node3D
		if nd == null or not is_instance_valid(nd):
			continue
		var ph := float(rec["phase"]) + delta * 0.55
		rec["phase"] = ph
		if bool(rec["is_fish"]):
			continue
		var yaw := float(rec["yaw"])
		if not bool(rec["quant"]):
			yaw += sin(ph * 0.7) * delta * 0.25
			rec["yaw"] = yaw
		var spd := 0.55 * sin(ph)
		var nx := clampf(nd.position.x + sin(yaw) * spd * delta, -225.0, 225.0)
		var nz := clampf(nd.position.z + cos(yaw) * spd * delta, -225.0, 225.0)
		var ny := float(sampler.call("terrain_h", nx, nz))
		if float(sampler.call("water_h", nx, nz)) > ny - 0.16:
			continue
		nd.position = Vector3(nx, ny, nz)
		nd.rotation.y = yaw

	for fl: Dictionary in _flyers:
		var fn := fl["node"] as Node3D
		if fn == null or not is_instance_valid(fn):
			continue
		var fph := float(fl["phase"]) + delta * 0.75
		fl["phase"] = fph
		var hm: Vector2 = fl["home"]
		var fd: Vector2 = fl["dir"]
		# `lodestar_moth` flies in straight segments along `CUT.field(x, z)`!
		var disp := sin(fph) * 16.0
		fn.position = Vector3(hm.x + fd.x * disp, float(fl["alt"]) + 0.35 * sin(fph * 3.0), hm.y + fd.y * disp)
		fn.rotation.y = atan2(fd.x * cos(fph), fd.y * cos(fph))
