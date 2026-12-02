extends RefCounted
## Krator Ancient Megaliths (LORE.md section 4; kits/hill-talei/PLAN.md section 3): monumental mixed metal-stone
## relics scattered spottily across Krator and concentrated in the Hill Talei upland.
## Most stand inert (many semi-intact, fractured, or toppled across the countryside); a few faintly glow on occasion.
## Built cleanly via KBuild (volumetric collision, zero trimesh, zero Label3D).

const KBuild := preload("res://krator/kbuild.gd")
const KRand := preload("res://tests/rand/krand.gd")
const HtPatterns := preload("res://hill_talei/ht_patterns.gd")
const MEGA_SHADER := preload("res://krator/kmegalith.gdshader")


static func build_materials(repo_root: String, into: Dictionary) -> Dictionary:
	var inlay := HtPatterns.megalith_inlay_tex()
	var rock_alb: Texture2D = null
	var rock_nrm: Texture2D = null
	var ht_dir := repo_root + "/kits/hill-talei/tex"
	var doc: Variant = KData.read_json(ht_dir + "/pack.json")
	if doc is Dictionary:
		var fams: Dictionary = (doc as Dictionary).get("families", {}) as Dictionary
		var fe: Dictionary = fams.get("cyclopean", fams.get("drystone", {})) as Dictionary
		var files: Dictionary = fe.get("files", {}) as Dictionary
		var cache := {}
		var ap := ht_dir + "/" + str(files.get("map", ""))
		var np := ht_dir + "/" + str(files.get("normalMap", ""))
		if FileAccess.file_exists(ap):
			rock_alb = KratorKmat._tex(ap, cache)
		if FileAccess.file_exists(np):
			rock_nrm = KratorKmat._tex(np, cache)

	var make_mega := func(gcol: Vector3, gstr: float) -> ShaderMaterial:
		var sm := ShaderMaterial.new()
		sm.shader = MEGA_SHADER
		if rock_alb != null:
			sm.set_shader_parameter("rock_albedo", rock_alb)
		if rock_nrm != null:
			sm.set_shader_parameter("rock_normal", rock_nrm)
		sm.set_shader_parameter("inlay_tex", inlay)
		sm.set_shader_parameter("glow_col", gcol)
		sm.set_shader_parameter("glow_strength", gstr)
		return sm

	into["mega_inert"] = make_mega.call(Vector3(0.18, 0.90, 0.84), 0.0)
	into["mega_glow_cyan"] = make_mega.call(Vector3(0.20, 0.92, 0.86), 0.55)
	into["mega_glow_amber"] = make_mega.call(Vector3(0.96, 0.52, 0.14), 0.55)

	var br := StandardMaterial3D.new()
	br.albedo_color = Color(0.14, 0.25, 0.21)
	br.metallic = 0.72
	br.roughness = 0.36
	into["mega_bronze"] = br

	var sc := StandardMaterial3D.new()
	sc.albedo_color = Color(0.06, 0.22, 0.22)
	sc.emission_enabled = true
	sc.emission = Color(0.16, 0.82, 0.78)
	sc.emission_energy_multiplier = 1.15
	into["mega_slit_cyan"] = sc

	var sa := StandardMaterial3D.new()
	sa.albedo_color = Color(0.24, 0.12, 0.04)
	sa.emission_enabled = true
	sa.emission = Color(0.95, 0.48, 0.12)
	sa.emission_energy_multiplier = 1.15
	into["mega_slit_amber"] = sa
	return into


static func _stone_mat(mats: Dictionary, glow: String) -> String:
	var k := "mega_glow_cyan" if glow == "cyan" else ("mega_glow_amber" if glow == "amber" else "mega_inert")
	return k if mats.has(k) else "cyclopean"


static func _bronze_mat(mats: Dictionary) -> String:
	return "mega_bronze" if mats.has("mega_bronze") else "timber_black"


static func draw_into(rec: Dictionary, mats: Dictionary, _chunk: Node3D, ground: Callable, B: KBuild, origin: Vector3) -> void:
	var arch := str(rec.get("arch", "arch_pylon"))
	var state := str(rec.get("state", "intact"))
	var glow := str(rec.get("glow", "none"))
	var sc := clampf(float(rec.get("scale", 1.0)), 0.5, 2.2)
	var revered := bool(rec.get("revered", false))
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var hgt_span := KBuild.ground_span(ground, x, z, yaw, 7.5 * sc, 6.0 * sc)
	var y := hgt_span.y + 0.05
	var foot := y - hgt_span.x + 1.2
	var sm := _stone_mat(mats, glow)
	var bm := _bronze_mat(mats)
	var seed := KRand.hash_ints(8821, [int(round(x)), int(round(z))])

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z) - origin))
	match arch:
		"arch_pylon":
			_arch_pylon(B, sm, bm, state, sc, foot, seed)
		"split_blade":
			_split_blade(B, sm, bm, mats, glow, state, sc, foot, seed)
		"oculus_stele":
			_oculus_stele(B, sm, bm, state, sc, foot, seed)
		"spiral_spire":
			_spiral_spire(B, sm, bm, state, sc, foot, seed)
		"sunken_vault":
			_sunken_vault(B, sm, bm, state, sc, foot)
		"toppled_field":
			_toppled_field(B, sm, bm, ground, x, z, yaw, y, sc, seed)
		_:
			_arch_pylon(B, sm, bm, state, sc, foot, seed)

	if revered:
		_keeper_precinct(B, mats, sm, foot, 6.8 * sc)
	B.pop()


static func build(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Callable) -> Node3D:
	var B := KBuild.new()
	draw_into(rec, mats, parent, ground, B, Vector3.ZERO)
	return B.commit(parent, mats, "Megalith_" + str(rec.get("arch", "pylon")))


# -------------------------------------------------------------------------------------------------- 1. Twin Pylon Arch (Refs #1, #7, #12)
static func _arch_pylon(B: KBuild, sm: String, bm: String, state: String, sc: float, foot: float, seed: int) -> void:
	B.frustum(sm, 0.0, 0.0, -foot, 0.45, 11.4 * sc, 6.2 * sc, 10.6 * sc, 5.4 * sc, true, true, false, bm)
	var pw0 := 3.1 * sc
	var pd0 := 3.8 * sc
	var pw1 := 2.3 * sc
	var pd1 := 2.9 * sc
	var off := 3.3 * sc
	var h_left := (18.5 if state == "intact" else (11.2 if state == "semi" else 4.2)) * sc
	var h_right := (18.5 if state == "intact" else (17.5 if state == "semi" else 5.8)) * sc
	# Twin battered megalithic piers + outer bronze circuit ribs
	for side_pair: Array in [[-1.0, h_left], [1.0, h_right]]:
		var sgn: float = side_pair[0]
		var ph: float = side_pair[1]
		var px := sgn * off
		B.frustum(sm, px, 0.0, 0.0, ph, pw0, pd0, pw1, pd1, true, true, false)
		B.box(bm, Vector3(px + sgn * (pw1 * 0.48), ph * 0.48, 0.0), Vector3(0.32 * sc, ph * 0.90, 0.85 * sc), 0.0, false)
		B.box(bm, Vector3(px, ph * 0.48, pd1 * 0.48), Vector3(0.65 * sc, ph * 0.90, 0.28 * sc), 0.0, false)
	if state == "intact":
		# Segmented circular oculus collar bridging both piers + bronze upper lintel beam
		var cy := 13.8 * sc
		var rm := 3.1 * sc
		var n := 12
		for k in range(n):
			var a := TAU * float(k) / float(n)
			var ang := a + PI * 0.5
			var pos := Vector3(cos(a) * rm, cy + sin(a) * rm, 0.0)
			B.push(Transform3D(Basis(Vector3.BACK, ang), pos))
			B.box(sm, Vector3.ZERO, Vector3(1.85 * sc, 1.15 * sc, 2.5 * sc), 0.0, true)
			B.box(bm, Vector3(0.0, -0.58 * sc, 0.0), Vector3(1.65 * sc, 0.22 * sc, 2.65 * sc), 0.0, false)
			B.pop()
		B.box(bm, Vector3(0.0, 18.2 * sc, 0.0), Vector3(9.4 * sc, 0.85 * sc, 2.8 * sc), 0.0, true)
	elif state == "semi":
		# Half-arch springing from right pier + fallen arch segment on left ground
		var cy := 12.6 * sc
		var rm := 3.0 * sc
		for k in range(5):
			var a := -0.4 + float(k) * 0.36
			var pos := Vector3(cos(a) * rm, cy + sin(a) * rm, 0.0)
			B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), pos))
			B.box(sm, Vector3.ZERO, Vector3(1.65 * sc, 1.05 * sc, 2.3 * sc), 0.0, true)
			B.pop()
		B.push(Transform3D(Basis(Vector3.UP, 0.6) * Basis(Vector3.FORWARD, 1.32), Vector3(-5.8 * sc, 0.3 * sc, 2.2 * sc)))
		B.frustum(sm, 0.0, 0.0, 0.0, 6.2 * sc, 2.4 * sc, 2.9 * sc, 1.9 * sc, 2.4 * sc, true, true, false)
		B.pop()
	else:
		_fallen_blocks(B, sm, bm, seed, 5, 4.5 * sc, sc)


# -------------------------------------------------------------------------------------------------- 2. Split Blade Monoliths (Refs #8, #9, #10, #11)
static func _split_blade(B: KBuild, sm: String, bm: String, mats: Dictionary, glow: String, state: String, sc: float, foot: float, seed: int) -> void:
	B.frustum(bm, 0.0, 0.0, -foot, 0.35, 7.6 * sc, 5.2 * sc, 6.8 * sc, 4.4 * sc, true, true, false)
	if state == "ruined":
		B.frustum(sm, -1.6 * sc, 0.0, 0.0, 3.6 * sc, 2.4 * sc, 3.0 * sc, 1.8 * sc, 2.5 * sc, true, true, false)
		B.push(Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.BACK, 1.38), Vector3(1.8 * sc, -0.3 * sc, 0.6 * sc)))
		B.frustum(sm, 0.0, 0.0, 0.0, 14.5 * sc, 2.3 * sc, 3.2 * sc, 1.3 * sc, 2.2 * sc, true, true, false)
		B.pop()
		_fallen_blocks(B, sm, bm, seed, 4, 4.0 * sc, sc)
		return
	var h_main := (21.5 if state == "intact" else 13.0) * sc
	var h_twin := (20.2 if state == "intact" else 18.8) * sc
	var gap := 0.58 * sc
	for pair: Array in [[-1.0, h_main, 2.2 * sc], [1.0, h_twin, 1.65 * sc]]:
		var sgn: float = pair[0]
		var ph: float = pair[1]
		var pw: float = pair[2]
		var cx := sgn * (gap + pw * 0.5)
		B.frustum(sm, cx, 0.0, 0.0, ph, pw * 0.82, 3.6 * sc, pw * 0.65, 2.8 * sc, true, true, false)
		B.box(bm, Vector3(cx, ph * 0.5, 0.0), Vector3(pw * 0.25, ph * 0.94, 3.7 * sc), 0.0, false)
	# Vertical recessed energy core deep inside the slot (warm amber or faint cyan)
	if glow != "none":
		var slit_k := "mega_slit_amber" if glow == "amber" else "mega_slit_cyan"
		if mats.has(slit_k):
			B.box(slit_k, Vector3(0.0, h_main * 0.36, 0.0), Vector3(0.28 * sc, h_main * 0.55, 0.55 * sc), 0.0, false)
	if state == "semi":
		B.push(Transform3D(Basis(Vector3.UP, -0.45) * Basis(Vector3.FORWARD, 1.34), Vector3(-4.2 * sc, -0.2 * sc, 3.2 * sc)))
		B.frustum(sm, 0.0, 0.0, 0.0, 7.8 * sc, 2.1 * sc, 3.2 * sc, 1.4 * sc, 2.5 * sc, true, true, false)
		B.pop()


# -------------------------------------------------------------------------------------------------- 3. Oculus Stele (Refs #4, #7, #15)
static func _oculus_stele(B: KBuild, sm: String, bm: String, state: String, sc: float, foot: float, seed: int) -> void:
	if state == "ruined":
		B.frustum(bm, 0.0, 0.0, -foot, 0.25, 5.8 * sc, 3.8 * sc, 5.2 * sc, 3.2 * sc, true, true, false)
		B.push(Transform3D(Basis(Vector3.UP, 0.4) * Basis(Vector3.RIGHT, 1.24), Vector3(0.0, 0.1 * sc, 1.5 * sc)))
		_oculus_body(B, sm, bm, sc)
		B.pop()
		_fallen_blocks(B, sm, bm, seed, 3, 3.5 * sc, sc)
		return
	B.frustum(bm, 0.0, 0.0, -foot, 0.4, 6.2 * sc, 4.2 * sc, 5.5 * sc, 3.6 * sc, true, true, false)
	if state == "semi":
		B.push(Transform3D(Basis(Vector3.BACK, 0.14), Vector3.ZERO))
		_oculus_body(B, sm, bm, sc * 0.88)
		B.pop()
		_fallen_blocks(B, sm, bm, seed, 3, 3.2 * sc, sc)
	else:
		_oculus_body(B, sm, bm, sc)


static func _oculus_body(B: KBuild, sm: String, bm: String, sc: float) -> void:
	var w := 4.8 * sc
	var d := 1.65 * sc
	# Solid lower trunk up to y = 5.4 m
	B.frustum(sm, 0.0, 0.0, 0.0, 5.4 * sc, w, d * 1.15, w * 0.92, d, true, true, false)
	# Frame around pierced circular oculus from y = 5.4..9.4 m (open 2.6 m diameter portal!)
	B.box(sm, Vector3(-1.8 * sc, 7.4 * sc, 0.0), Vector3(1.1 * sc, 4.2 * sc, d), 0.0, true)
	B.box(sm, Vector3(1.8 * sc, 7.4 * sc, 0.0), Vector3(1.1 * sc, 4.2 * sc, d), 0.0, true)
	B.box(sm, Vector3(0.0, 10.2 * sc, 0.0), Vector3(4.5 * sc, 1.9 * sc, d * 0.95), 0.0, true)
	# Side fin projections & segmented bronze inner ring
	B.box(bm, Vector3(-2.45 * sc, 7.4 * sc, 0.0), Vector3(0.45 * sc, 3.2 * sc, d * 0.8), 0.0, false)
	B.box(bm, Vector3(2.45 * sc, 7.4 * sc, 0.0), Vector3(0.45 * sc, 3.2 * sc, d * 0.8), 0.0, false)
	for k in range(10):
		var a := TAU * float(k) / 10.0
		B.push(Transform3D(Basis(Vector3.BACK, a + PI * 0.5), Vector3(cos(a) * 1.45 * sc, 7.4 * sc + sin(a) * 1.45 * sc, 0.0)))
		B.box(bm, Vector3.ZERO, Vector3(0.95 * sc, 0.34 * sc, d * 1.08), 0.0, false)
		B.pop()


# -------------------------------------------------------------------------------------------------- 4. Spiral Spire (Refs #2, #11, #14)
static func _spiral_spire(B: KBuild, sm: String, bm: String, state: String, sc: float, foot: float, seed: int) -> void:
	B.frustum(bm, 0.0, 0.0, -foot, 0.5, 8.6 * sc, 8.6 * sc, 7.6 * sc, 7.6 * sc, true, true, false)
	var h := (24.0 if state == "intact" else (15.5 if state == "semi" else 4.8)) * sc
	B.frustum(sm, 0.0, 0.0, 0.3, h, 5.2 * sc, 5.2 * sc, 1.8 * sc, 1.8 * sc, true, true, false)
	for a_k in range(4):
		var a := float(a_k) * PI * 0.5
		B.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
		B.box(bm, Vector3(0.0, h * 0.45, 2.2 * sc), Vector3(0.55 * sc, h * 0.82, 0.65 * sc), 0.0, false)
		B.pop()
	# Recessed dark bronze threshold portal on +z face
	B.box(bm, Vector3(0.0, 2.1 * sc, 2.55 * sc), Vector3(2.4 * sc, 3.6 * sc, 0.7 * sc), 0.0, true)
	B.box(sm, Vector3(0.0, 3.9 * sc, 2.6 * sc), Vector3(2.9 * sc, 0.7 * sc, 0.9 * sc), 0.0, false)
	if state != "intact":
		B.push(Transform3D(Basis(Vector3.UP, 0.8) * Basis(Vector3.FORWARD, 1.36), Vector3(4.5 * sc, -0.2 * sc, 2.6 * sc)))
		B.frustum(sm, 0.0, 0.0, 0.0, 8.5 * sc, 2.8 * sc, 2.8 * sc, 0.9 * sc, 0.9 * sc, true, true, false)
		B.pop()
		_fallen_blocks(B, sm, bm, seed, 4, 4.2 * sc, sc)


# -------------------------------------------------------------------------------------------------- 5. Sunken Cruciform Vault (Refs #3, #5)
static func _sunken_vault(B: KBuild, sm: String, bm: String, state: String, sc: float, foot: float) -> void:
	B.frustum(bm, 0.0, 0.0, -foot, 0.6, 13.5 * sc, 13.5 * sc, 12.2 * sc, 12.2 * sc, true, true, false)
	B.frustum(sm, 0.0, 0.0, 0.6, 1.25, 11.2 * sc, 11.2 * sc, 10.6 * sc, 10.6 * sc, true, true, false)
	var h := (8.6 if state == "intact" else (5.8 if state == "semi" else 3.2)) * sc
	# Cruciform interlocking stone-metal arms
	B.box(sm, Vector3(0.0, 1.2 + h * 0.5, 0.0), Vector3(8.8 * sc, h, 4.6 * sc), 0.0, true)
	B.box(sm, Vector3(0.0, 1.2 + h * 0.5, 0.0), Vector3(4.6 * sc, h, 8.8 * sc), 0.0, true)
	# Bronze cornice bands & doorway portal
	B.box(bm, Vector3(0.0, 1.2 + h - 0.35 * sc, 0.0), Vector3(9.2 * sc, 0.65 * sc, 4.85 * sc), 0.0, false)
	B.box(bm, Vector3(0.0, 1.2 + h - 0.35 * sc, 0.0), Vector3(4.85 * sc, 0.65 * sc, 9.2 * sc), 0.0, false)
	B.box(bm, Vector3(0.0, 2.75 * sc, 4.55 * sc), Vector3(2.8 * sc, 3.1 * sc, 0.7 * sc), 0.0, true)


# -------------------------------------------------------------------------------------------------- 6. Shattered / Toppled Field (Refs #12, #13)
static func _toppled_field(B: KBuild, sm: String, bm: String, ground: Callable, x: float, z: float, yaw: float, y: float, sc: float, seed: int) -> void:
	var n := 5
	for k in range(n):
		var hk := KRand.hash_ints(seed, [k * 17 + 3])
		var a := float(k) * (TAU / float(n)) + KRand.unit(hk) * 0.6
		var dist := (1.5 + KRand.unit(KRand.mix32(hk + 1)) * 5.2) * sc
		var lx := cos(a) * dist
		var lz := sin(a) * dist
		var wp := Basis(Vector3.UP, yaw) * Vector3(lx, 0.0, lz)
		var gy := float(ground.call(x + wp.x, z + wp.z)) - y - 0.35
		var slab_h := (4.2 + KRand.unit(KRand.mix32(hk + 2)) * 6.5) * sc
		var slab_w := (1.5 + KRand.unit(KRand.mix32(hk + 3)) * 1.3) * sc
		var tilt := 0.75 + KRand.unit(KRand.mix32(hk + 4)) * 0.70   # mostly fallen / strongly canted
		var spin := KRand.unit(KRand.mix32(hk + 5)) * TAU
		B.push(Transform3D(Basis(Vector3.UP, spin) * Basis(Vector3.BACK, tilt), Vector3(lx, gy, lz)))
		B.frustum(sm, 0.0, 0.0, 0.0, slab_h, slab_w, slab_w * 0.72, slab_w * 0.78, slab_w * 0.56, true, true, false)
		B.box(bm, Vector3(slab_w * 0.42, slab_h * 0.48, 0.0), Vector3(0.24 * sc, slab_h * 0.85, 0.6 * sc), 0.0, false)
		B.pop()


static func _fallen_blocks(B: KBuild, sm: String, bm: String, seed: int, count: int, rad: float, sc: float) -> void:
	for k in range(count):
		var hk := KRand.hash_ints(seed, [k + 91])
		var a := float(k) * (TAU / float(count)) + KRand.unit(hk) * 0.5
		var r := rad + KRand.unit(KRand.mix32(hk + 1)) * 3.0 * sc
		var sz := (1.1 + KRand.unit(KRand.mix32(hk + 2)) * 1.4) * sc
		var yaw2 := KRand.unit(KRand.mix32(hk + 3)) * TAU
		B.push(Transform3D(Basis(Vector3.UP, yaw2) * Basis(Vector3.RIGHT, 0.35), Vector3(cos(a) * r, -0.15, sin(a) * r)))
		B.box(sm, Vector3(0.0, sz * 0.35, 0.0), Vector3(sz * 1.4, sz * 0.8, sz), 0.0, true)
		if k % 2 == 0:
			B.box(bm, Vector3(0.0, sz * 0.76, 0.0), Vector3(sz * 0.9, 0.25 * sc, sz * 0.9), 0.0, false)
		B.pop()


# Hill Talei keeper precinct around revered intact Megaliths near Airuna
static func _keeper_precinct(B: KBuild, mats: Dictionary, sm: String, foot: float, r: float) -> void:
	B.cone("flags", 0.0, 0.0, -foot, 0.2, r + 1.4, r + 1.1, 24, true, false, true)
	B.shell("drystone", 0.0, 0.0, 0.15, 0.85, r + 1.1, r + 1.0, r + 0.5, r + 0.45, 24, PI * 0.5, 0.22, true, true)
	# Offering altar slab & two flanking keeper stelae (geometry only; zero English)
	B.box("tombrock", Vector3(0.0, 0.65, r + 2.2), Vector3(1.8, 0.9, 1.1), 0.0, true)
	var cap_mat := "drystone_teal" if mats.has("drystone_teal") else sm
	for sgn: float in [-1.0, 1.0]:
		B.box("ashlar", Vector3(sgn * 2.4, 1.25, r + 1.6), Vector3(0.75, 2.2, 0.35), 0.0, true)
		B.box(cap_mat, Vector3(sgn * 2.4, 2.25, r + 1.6), Vector3(0.82, 0.35, 0.40), 0.0, false)
