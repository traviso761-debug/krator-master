extends RefCounted
## GODSTEP ENDEMIC & HIGHLAND/PLAYA FAUNA GUILD (`godot/godstep/gp_fauna.gd`):
##   - Endemic *Triops* `playa_shrimp` swimming in `redlands` *Saltomagos* storm sheet-water (`856.18 m`)
##   - Roosting & wheeling `giant_bat` at `rille` `tube_god_07` lava-tube skylight/mouth
##   - `salt_beetle` around `redlands` halophyte playa margins
##   - Highland & hot-steppe vertebrates (`argali`, `chamois`, `mountain_lion`, `mountain_condor`,
##     `desert_oryx`, `coyote`, plus Talovolci domestic `goat` & `sheep`) sculpted via `OrganicLoft`
##     with glossy 3D corneal eyes (`roughness = 0.03`) and matte hides (`roughness >= 0.82`, `0` glow).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

var _mats: Dictionary = {}
var _ready_mats: bool = false
var _agents: Array[Dictionary] = []
var species_counts: Dictionary = {}


func clear_state() -> void:
	_agents.clear()
	species_counts.clear()


func _ensure_mats(tex_cache: Dictionary) -> void:
	if _ready_mats:
		return
	var repo := KitPbrHydrator.repo_root()
	var tex_fn := func(p: String, _kind: String = "") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(p, tex_cache)

	var m_fur := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/ground.scoria", tex_fn,
		Color(0.84, 0.82, 0.78), 0.86, 0.0, Vector3(1.2, 1.2, 1.2), true
	)
	m_fur.vertex_color_use_as_albedo = true
	m_fur.emission_enabled = false
	m_fur.clearcoat_enabled = false
	_mats["fur"] = m_fur

	var m_chitin := OhSereneFauna.make_pbr(
		repo + "/core/materials/library/rock.basalt.vesicular", tex_fn,
		Color(0.84, 0.80, 0.76), 0.78, 0.0, Vector3(1.4, 1.4, 1.4), true
	)
	m_chitin.vertex_color_use_as_albedo = true
	m_chitin.emission_enabled = false
	m_chitin.clearcoat_enabled = false
	_mats["chitin"] = m_chitin

	var m_eye := StandardMaterial3D.new()
	m_eye.albedo_color = Color(0.025, 0.03, 0.035)
	m_eye.roughness = 0.03
	m_eye.metallic = 0.05
	m_eye.emission_enabled = false
	_mats["eye"] = m_eye
	_ready_mats = true


func _build_fauna_node(sp: String) -> Node3D:
	var root := Node3D.new()
	root.name = sp

	if sp == "playa_shrimp":
		# Endemic *Triops* tadpole shrimp (`0.38 m` horseshoe dorsal shield + segmented tail + twin caudal furcae!)
		var c_sh := Color(0.56, 0.34, 0.24)
		var c_vn := Color(0.74, 0.56, 0.44)
		var shield := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.02, -0.18), 0.025, 0.02, 0.015, c_sh, c_vn],
			[Vector3(0.0, 0.03, -0.06), 0.055, 0.035, 0.02, c_sh, c_vn],
			[Vector3(0.0, 0.04, 0.06), 0.125, 0.055, 0.02, c_sh, c_vn],
			[Vector3(0.0, 0.035, 0.18), 0.11, 0.045, 0.018, c_sh, c_vn],
			[Vector3(0.0, 0.02, 0.25), 0.045, 0.02, 0.01, c_sh, c_vn],
		], _mats["chitin"], 18, 2)
		root.add_child(shield)
		for s: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(s * 0.015, 0.02, -0.17),
				Vector3(s * 0.05, 0.015, -0.34),
			], [0.010, 0.003], [c_sh, c_sh], _mats["chitin"], 6, 1)
			var eye := MeshInstance3D.new()
			var es := SphereMesh.new()
			es.radius = 0.008; es.height = 0.016
			eye.mesh = es; eye.material_override = _mats["eye"]
			eye.position = Vector3(s * 0.018, 0.072, 0.14)
			root.add_child(eye)
		return root

	if sp == "salt_beetle":
		var cb := Color(0.24, 0.21, 0.19)
		var b_body := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.04, -0.14), 0.03, 0.02, 0.02, cb, cb],
			[Vector3(0.0, 0.06, 0.0), 0.085, 0.06, 0.04, Color(0.68, 0.64, 0.58), cb],
			[Vector3(0.0, 0.05, 0.12), 0.055, 0.04, 0.03, cb, cb],
		], _mats["chitin"], 14, 2)
		root.add_child(b_body)
		return root

	if sp in ["giant_bat", "mountain_condor"]:
		var is_bat := (sp == "giant_bat")
		var span := 0.85 if is_bat else 1.45
		var cf := Color(0.18, 0.15, 0.14) if is_bat else Color(0.14, 0.14, 0.16)
		var cw := Color(0.26, 0.20, 0.18) if is_bat else Color(0.82, 0.82, 0.84)
		var fbody := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.0, -0.26 * span), 0.04, 0.04, 0.03, cf, cf],
			[Vector3(0.0, 0.02, 0.0), 0.11 * span, 0.10 * span, 0.09 * span, cf, cw],
			[Vector3(0.0, 0.04, 0.24 * span), 0.06 * span, 0.06 * span, 0.05 * span, cw, cf],
		], _mats["fur"], 16, 2)
		root.add_child(fbody)
		for ws: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(ws * 0.08 * span, 0.03, 0.04),
				Vector3(ws * 0.52 * span, 0.09, 0.08),
				Vector3(ws * 0.98 * span, -0.02, -0.10),
			], [0.06 * span, 0.08 * span, 0.02 * span], [cf, cf, cf], _mats["fur"], 10, 2)
		return root

	# Quadruped mammals (`argali`, `chamois`, `desert_oryx`, `mountain_lion`, `coyote`, `goat`, `sheep`)
	var sc_q := 1.0
	var cd := Color(0.46, 0.38, 0.29)
	var cv := Color(0.74, 0.70, 0.62)
	if sp == "sheep":
		sc_q = 0.78; cd = Color(0.82, 0.80, 0.74); cv = Color(0.76, 0.74, 0.68)
	elif sp == "goat" or sp == "chamois":
		sc_q = 0.82; cd = Color(0.38, 0.30, 0.23); cv = Color(0.68, 0.62, 0.52)
	elif sp == "desert_oryx":
		sc_q = 1.12; cd = Color(0.74, 0.68, 0.56); cv = Color(0.86, 0.84, 0.78)
	elif sp == "mountain_lion":
		sc_q = 0.92; cd = Color(0.58, 0.44, 0.28); cv = Color(0.78, 0.70, 0.56)
	elif sp == "coyote":
		sc_q = 0.72; cd = Color(0.48, 0.42, 0.33); cv = Color(0.68, 0.64, 0.56)

	root.scale = Vector3.ONE * sc_q
	var qbody := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.62, -0.60), 0.05, 0.05, 0.04, cd, cv],
		[Vector3(0.0, 0.68, -0.36), 0.19, 0.19, 0.17, cd, cv],
		[Vector3(0.0, 0.70, 0.0), 0.22, 0.22, 0.20, cd, cv],
		[Vector3(0.0, 0.73, 0.34), 0.20, 0.21, 0.19, cd, cv],
		[Vector3(0.0, 0.92, 0.54), 0.11, 0.12, 0.10, cd, cv],
		[Vector3(0.0, 0.90, 0.74), 0.065, 0.065, 0.055, cd, cv],
	], _mats["fur"], 20, 2)
	root.add_child(qbody)

	for zp: float in [0.30, -0.34]:
		for ls: float in [-1.0, 1.0]:
			OrganicLoft.build_continuous_limb(root, [
				Vector3(ls * 0.15, 0.60, zp),
				Vector3(ls * 0.14, 0.30, zp - 0.03),
				Vector3(ls * 0.13, 0.0, zp + 0.02),
			], [0.065, 0.042, 0.038], [cd, cd, Color(0.18, 0.17, 0.16)], _mats["fur"], 10, 2)

	if sp in ["argali", "chamois", "desert_oryx", "goat"]:
		for hs: float in [-1.0, 1.0]:
			var h_tip := Vector3(hs * 0.24, 1.12, 0.26) if sp == "argali" else (Vector3(hs * 0.12, 1.38, 0.22) if sp == "desert_oryx" else Vector3(hs * 0.14, 1.14, 0.42))
			OrganicLoft.build_continuous_limb(root, [
				Vector3(hs * 0.05, 0.98, 0.58),
				Vector3(hs * 0.15, 1.18, 0.46),
				h_tip,
			], [0.036, 0.024, 0.008], [Color(0.28, 0.25, 0.22), Color(0.24, 0.22, 0.20), Color(0.18, 0.16, 0.15)], _mats["chitin"], 8, 2)

	for es2: float in [-1.0, 1.0]:
		var qeye := MeshInstance3D.new()
		var qsph := SphereMesh.new()
		qsph.radius = 0.018; qsph.height = 0.036
		qeye.mesh = qsph; qeye.material_override = _mats["eye"]
		qeye.position = Vector3(es2 * 0.072, 0.94, 0.63)
		root.add_child(qeye)
	return root


func spawn_station_fauna(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	tex_cache: Dictionary,
	cave_mouth_pos: Vector3,
	pan_center: Vector2
) -> int:
	clear_state()
	_ensure_mats(tex_cache)
	var holder := Node3D.new()
	holder.name = "GodstepFauna"
	parent.add_child(holder)

	var cb: Vector4 = sampler.get("core_box")
	var seed_g := KRand.hash_ints(0x47534641, [station_id.hash(), 41])

	var roster: Array[String] = []
	if station_id == "redlands":
		roster = [
			"playa_shrimp", "playa_shrimp", "playa_shrimp", "playa_shrimp", "playa_shrimp",
			"salt_beetle", "salt_beetle", "desert_oryx", "desert_oryx", "coyote",
		]
	elif station_id == "rille":
		roster = [
			"giant_bat", "giant_bat", "giant_bat", "giant_bat",
			"chamois", "chamois", "argali", "mountain_condor", "goat",
		]
	elif station_id == "wall":
		roster = ["chamois", "chamois", "sheep", "sheep", "goat", "mountain_lion", "mountain_condor"]
	elif station_id == "hearths":
		roster = ["argali", "argali", "chamois", "goat", "sheep", "mountain_condor"]
	else:
		roster = ["argali", "argali", "chamois", "chamois", "goat", "sheep", "mountain_lion", "mountain_condor"]

	var placed := 0
	for i: int in range(roster.size()):
		var sp := roster[i]
		var inst := _build_fauna_node(sp)
		var pos := Vector3.ZERO
		var is_flyer := sp in ["giant_bat", "mountain_condor"]
		var is_shrimp := (sp == "playa_shrimp")

		if is_shrimp:
			# Place strictly inside `redlands` *Saltomagos* storm sheet-water (`y ~ 856.14 m`)!
			var ang_s := float(i) * 1.45
			var rad_s := 18.0 + 28.0 * float(i % 3)
			var sx := pan_center.x + cos(ang_s) * rad_s
			var sz := pan_center.y + sin(ang_s) * rad_s
			var sy := maxf(float(sampler.call("terrain_h", sx, sz)), 856.08)
			pos = Vector3(sx, sy + 0.02, sz)
		elif sp == "giant_bat":
			pos = cave_mouth_pos + Vector3(cos(float(i) * 1.6) * 8.5, 4.2 + 1.5 * float(i % 2), sin(float(i) * 1.6) * 8.5)
		else:
			var px := lerpf(cb.x + 36.0, cb.z - 36.0, KRand.unit(KRand.hash_ints(seed_g, [i, 1])))
			var pz := lerpf(cb.y + 36.0, cb.w - 36.0, KRand.unit(KRand.hash_ints(seed_g, [i, 2])))
			if station_id == "redlands":
				# Keep terrestrial mammals outside salt-pan core!
				var dir_out := (Vector2(px, pz) - pan_center).normalized()
				if dir_out.length_squared() < 1e-4:
					dir_out = Vector2(1.0, 0.0)
				var p_m := pan_center + dir_out * 148.0
				px = clampf(p_m.x, cb.x + 20.0, cb.z - 20.0)
				pz = clampf(p_m.y, cb.y + 20.0, cb.w - 20.0)
			var py := float(sampler.call("terrain_h", px, pz))
			pos = Vector3(px, py + (18.0 if is_flyer else 0.0), pz)

		holder.add_child(inst)
		inst.position = pos
		inst.rotation.y = KRand.unit(KRand.hash_ints(seed_g, [i, 7])) * TAU
		species_counts[sp] = int(species_counts.get(sp, 0)) + 1
		_agents.append({
			"node": inst,
			"species": sp,
			"anchor": pos,
			"flyer": is_flyer,
			"shrimp": is_shrimp,
			"phase": float(i) * 1.31,
		})
		placed += 1
	return placed


func step_fauna(clock: float) -> void:
	for ag: Dictionary in _agents:
		var n: Node3D = ag["node"]
		if n == null or not is_instance_valid(n):
			continue
		var anc: Vector3 = ag["anchor"]
		var ph := float(ag["phase"])
		if bool(ag["flyer"]):
			var r := 9.5 if str(ag["species"]) == "giant_bat" else 22.0
			var spd := 0.85 if str(ag["species"]) == "giant_bat" else 0.28
			var a := clock * spd + ph
			n.position = anc + Vector3(cos(a) * r, 1.1 * sin(clock * 1.4 + ph), sin(a) * r)
			n.rotation.y = a + PI * 0.5
		elif bool(ag["shrimp"]):
			var a2 := clock * 0.55 + ph
			n.position = anc + Vector3(cos(a2) * 2.2, 0.0, sin(a2) * 2.2)
			n.rotation.y = a2 + PI * 0.5
