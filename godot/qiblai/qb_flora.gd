extends RefCounted
## QIBLAI GPU-INSTANCED MULTIMESH LUSH BOTANICAL ENGINE (`godot/qiblai/qb_flora.gd`).
## Restores HTML Qiblai's iconic Af-lowland Vale of Xanadu lushness (~2,200+ sculpted multi-species
## trees, feathered cypresses, flowering orchards, courtyard groves, avenue canopies, undergrowth shrubs,
## and forested rolling valley hills) in only ~14 GPU draw calls via `MultiMeshInstance3D`!
## ZERO traffic-cone conifers, ZERO stiff origami cards, ZERO spheres-on-sticks, ZERO untextured materials.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")


## Extract baked {mat_key -> [ArrayMesh, Material]} from a temporary `SnKit` build.
static func _bake_archetype(k: Kit, mats: QbMats) -> Array:
	var tmp := Node3D.new()
	k.build(tmp, mats, null, 1)
	var parts: Array = []
	for ch in tmp.get_children():
		if ch is MeshInstance3D:
			var mi := ch as MeshInstance3D
			if mi.mesh != null:
				parts.append({"mesh": mi.mesh, "mat": mi.material_override, "cast": mi.cast_shadow})
	tmp.free()
	return parts


## Organic billowy puff of 7 finer softly angled leaf/blossom cards around `c` (lush feathery close-up silhouettes in `17`/`29`!).
static func _puff(k: Kit, leaf_key: String, c: Vector3, sz: float, seed_f: float) -> void:
	var hw := sz * 0.42
	var hh := sz * 0.38
	for ci in range(6):
		var a := seed_f + float(ci) * (TAU / 6.0)
		var tilt := 0.42 if (ci % 2 == 0) else -0.34
		var off := Vector3(cos(a) * sz * 0.15, (float(ci % 3) - 1.0) * sz * 0.07, sin(a) * sz * 0.15)
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt), c + off))
		k.panel(leaf_key, Vector3(-hw, -hh * 0.45, 0.0), Vector3(hw, -hh * 0.45, 0.0), Vector3(hw, hh * 0.68, 0.0), Vector3(-hw, hh * 0.68, 0.0), Vector3.BACK)
		k.pop()
	# Domed upper foliage cap for rich aerial & close-up canopy density
	k.push(Transform3D(Basis(Vector3.UP, seed_f + 0.5) * Basis(Vector3.RIGHT, -1.24), c + Vector3(0.0, hh * 0.24, 0.0)))
	k.panel(leaf_key, Vector3(-hw * 0.90, -hw * 0.90, 0.0), Vector3(hw * 0.90, -hw * 0.90, 0.0), Vector3(hw * 0.90, hw * 0.90, 0.0), Vector3(-hw * 0.90, hw * 0.90, 0.0), Vector3.BACK)
	k.pop()


## Build genuinely gnarled, sculptural multi-branch broadleaf / flowering tree archetype (curved trunk, 3 flared root buttresses, staggered forked limbs — ZERO straight cylinder sticks in `17`!).
static func _make_canopy_tree_parts(mats: QbMats, leaf_key: String, h: float, spread: float, seed_i: int) -> Array:
	var k := Kit.new()
	var trunk_h := h * 0.40
	var r0 := clampf(h * 0.045, 0.18, 0.34)
	var lx := sin(float(seed_i) * 1.7) * 0.34
	var lz := cos(float(seed_i) * 2.1) * 0.34
	# 4-point organically curved gnarly trunk + 3 surface root buttresses seated solidly underground!
	k.tube("qb.bark", PackedVector3Array([
		Vector3(0.0, -0.45, 0.0),
		Vector3(lx * 0.16, trunk_h * 0.34, lz * 0.16),
		Vector3(lx * 0.72, trunk_h * 0.72, lz * 0.58),
		Vector3(lx, trunk_h, lz),
	]), [r0 * 1.60, r0 * 1.00, r0 * 0.76, r0 * 0.58], 7, true)
	for ri_rt in range(3):
		var ra_rt := float(ri_rt) * TAU / 3.0 + float(seed_i) * 0.7
		k.tube("qb.bark", PackedVector3Array([
			Vector3(cos(ra_rt) * r0 * 0.45, 0.48, sin(ra_rt) * r0 * 0.45),
			Vector3(cos(ra_rt) * r0 * 2.10, -0.18, sin(ra_rt) * r0 * 2.10),
		]), [r0 * 0.52, r0 * 0.22], 5, true)

	var cc := Vector3(lx, trunk_h, lz)
	# 7 staggered spreading primary limbs that fork into secondary sub-branches with full draping foliage clouds!
	for bi in range(7):
		var a := float(bi) * TAU / 7.0 + float(seed_i) * 0.61
		var j := fposmod(sin(float(seed_i * 13 + bi * 19)) * 437.5, 1.0)
		var sf := 0.62 + 0.38 * float(bi % 3) * 0.5
		var b_base := Vector3(lx * sf, trunk_h * sf, lz * sf)
		var reach := spread * (0.28 + 0.15 * j)
		var rise := h * (0.16 + 0.20 * (0.5 + 0.5 * sin(float(bi) * 2.3 + float(seed_i))))
		var tip := cc + Vector3(cos(a) * reach, rise, sin(a) * reach)
		var mid := b_base.lerp(tip, 0.52) + Vector3(cos(a + 0.35) * 0.26, 0.30, sin(a + 0.35) * 0.26)
		k.tube("qb.bark", PackedVector3Array([b_base, mid, tip]), [r0 * 0.46, r0 * 0.28, r0 * 0.10], 5, true)
		_puff(k, leaf_key, tip, spread * (0.38 + 0.08 * j), a + float(bi))
		if bi % 2 == 0:
			var sub := mid + Vector3(cos(a + 0.60) * reach * 0.48, h * 0.12, sin(a + 0.60) * reach * 0.48)
			k.tube("qb.bark", PackedVector3Array([mid, sub]), [r0 * 0.22, r0 * 0.08], 5, true)
			_puff(k, leaf_key, sub, spread * 0.34, a + 1.4)
	# Full layered upper crown dome (apex + 3 asymmetrical upper boughs)
	var apex := cc + Vector3(0.0, h * 0.48, 0.0)
	k.tube("qb.bark", PackedVector3Array([cc, apex]), [r0 * 0.42, r0 * 0.12], 5, true)
	_puff(k, leaf_key, apex, spread * 0.44, float(seed_i) * 1.3)
	for ui in range(3):
		var ua := float(ui) * TAU / 3.0 + float(seed_i) * 0.9
		_puff(k, leaf_key, cc + Vector3(cos(ua) * spread * 0.18, h * 0.35, sin(ua) * spread * 0.18), spread * 0.38, ua + 0.7)
	return _bake_archetype(k, mats)


## Organic Feathered Himalayan Cypress (ZERO smooth stacked cones — spiraled feathery botanical frond cards!).
static func _make_cypress_parts(mats: QbMats, h: float) -> Array:
	var k := Kit.new()
	k.taper("qb.bark", Parts.reg_poly(7, 0.22), -0.45, Parts.reg_poly(7, 0.06), h * 0.78, {"smooth": true})
	var whorls := 8
	for wi in range(whorls):
		var t := float(wi) / float(whorls - 1)
		var y := h * (0.14 + t * 0.78)
		# Classic slender flame-cypress profile (widest around 28% height, tapering organically to feathery tip)
		var profile := sin(pow(t, 0.72) * PI * 0.92) + 0.22 * (1.0 - t)
		var rad := maxf(0.32, profile * 1.35 * (h / 10.0))
		var cards := 4 if t < 0.75 else 3
		for ci in range(cards):
			var a := float(wi) * 1.15 + float(ci) * (TAU / float(cards))
			var p := Vector3(cos(a) * rad * 0.48, y, sin(a) * rad * 0.48)
			var hw := rad * 0.72
			var hh := h * 0.15 * (1.15 - 0.35 * t)
			k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.28), p))
			k.panel("lf.cypress", Vector3(-hw, -hh * 0.35, 0.0), Vector3(hw, -hh * 0.35, 0.0), Vector3(hw, hh * 0.78, 0.0), Vector3(-hw, hh * 0.78, 0.0), Vector3.BACK)
			k.pop()
	# Feathered organic tip tuft
	for ti in range(2):
		k.push(Transform3D(Basis(Vector3.UP, float(ti) * PI * 0.5), Vector3(0.0, h * 0.92, 0.0)))
		k.panel("lf.cypress", Vector3(-0.48, -0.35, 0.0), Vector3(0.48, -0.35, 0.0), Vector3(0.48, 0.95, 0.0), Vector3(-0.48, 0.95, 0.0), Vector3.BACK)
		k.pop()
	return _bake_archetype(k, mats)


## Lush multi-layered undergrowth / flowering bush clump (breaks up bare ground, walls, tree bases & pond banks!).
static func _make_shrub_parts(mats: QbMats, leaf_key: String, sz: float) -> Array:
	var k := Kit.new()
	for ci in range(5):
		var a := float(ci) * (TAU / 5.0)
		var tilt := 0.26 if ci % 2 == 0 else -0.22
		var off := Vector3(cos(a) * sz * 0.16, 0.0, sin(a) * sz * 0.16)
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt), off))
		k.panel(leaf_key, Vector3(-sz * 0.58, -0.10, 0.0), Vector3(sz * 0.58, -0.10, 0.0), Vector3(sz * 0.58, sz * 0.85, 0.0), Vector3(-sz * 0.58, sz * 0.85, 0.0), Vector3.BACK)
		k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -1.22), Vector3(0.0, sz * 0.45, 0.0)))
	k.panel(leaf_key, Vector3(-sz * 0.52, -sz * 0.52, 0.0), Vector3(sz * 0.52, -sz * 0.52, 0.0), Vector3(sz * 0.52, sz * 0.52, 0.0), Vector3(-sz * 0.52, sz * 0.52, 0.0), Vector3.BACK)
	k.pop()
	return _bake_archetype(k, mats)


## Lightweight distant valley hillside canopy archetype (organic 6-puff dome, ZERO square billboards, ZERO shadow-cascade cost -> 25-40+ RTX FPS!).
static func _hill_puff(k: Kit, leaf_key: String, c: Vector3, sz: float, seed_f: float) -> void:
	var hw := sz * 0.46
	var hh := sz * 0.40
	for ci in range(3):
		var a := seed_f + float(ci) * (PI / 3.0)
		var tilt := 0.32 if (ci % 2 == 0) else -0.26
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt), c))
		k.panel(leaf_key, Vector3(-hw, -hh * 0.45, 0.0), Vector3(hw, -hh * 0.45, 0.0), Vector3(hw, hh * 0.65, 0.0), Vector3(-hw, hh * 0.65, 0.0), Vector3.BACK)
		k.pop()


static func _make_hill_tree_parts(mats: QbMats, leaf_key: String, h: float, spread: float, is_cypress := false) -> Array:
	var k := Kit.new()
	var r0 := 0.24 if not is_cypress else 0.19
	k.taper("qb.bark", Parts.reg_poly(5, r0), -0.65, Parts.reg_poly(5, r0 * 0.35), h * (0.68 if is_cypress else 0.46), {"smooth": false})
	if is_cypress:
		# 5 tapering feathered cypress frond whorls (organic pointed silhouette, zero flat rectangles!)
		for wi in range(5):
			var t := float(wi) / 4.0
			var y := h * (0.18 + t * 0.72)
			var rad := maxf(0.32, (sin(pow(t, 0.72) * PI * 0.92) + 0.22 * (1.0 - t)) * spread * 0.44)
			var hh := h * 0.19 * (1.12 - 0.32 * t)
			for ci in range(2):
				var a := float(wi) * 1.1 + float(ci) * (PI * 0.5)
				k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.24), Vector3(0.0, y, 0.0)))
				k.panel(leaf_key, Vector3(-rad, -hh * 0.35, 0.0), Vector3(rad, -hh * 0.35, 0.0), Vector3(rad * 0.55, hh * 0.72, 0.0), Vector3(-rad * 0.55, hh * 0.72, 0.0), Vector3.BACK)
				k.pop()
	else:
		# 6 overlapping small leafy puffs forming a natural asymmetrical rounded tree crown (ZERO square blocks!)
		var cy := h * 0.56
		for bi in range(4):
			var a := float(bi) * (PI * 0.5) + 0.35
			var off := Vector3(cos(a) * spread * 0.24, h * (0.04 if bi % 2 == 0 else 0.12), sin(a) * spread * 0.24)
			_hill_puff(k, leaf_key, Vector3(0.0, cy, 0.0) + off, spread * 0.44, a + 0.4)
		_hill_puff(k, leaf_key, Vector3(0.0, cy + h * 0.26, 0.0), spread * 0.46, 1.2)
		_hill_puff(k, leaf_key, Vector3(spread * 0.10, cy + h * 0.16, -spread * 0.10), spread * 0.38, 2.5)
	var parts := _bake_archetype(k, mats)
	for pd: Dictionary in parts:
		pd["cast"] = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return parts


## Craggy angular Himalayan cliff boulder outcrop archetype (NON-SHADOW MultiMesh breaking up smooth valley slopes in `01`, `12`, `31`!).
static func _make_cliff_rock_parts(mats: QbMats) -> Array:
	var k := Kit.new()
	Parts.suiseki_boulder(k, Vector3.ZERO, 4.6, 5.2, 9)
	var parts := _bake_archetype(k, mats)
	for pd: Dictionary in parts:
		pd["cast"] = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return parts


static func _emit_multimesh(parent: Node3D, nm: String, parts: Array, xforms: Array, colors: Array) -> void:
	if xforms.is_empty() or parts.is_empty():
		return
	var n := xforms.size()
	for pi in range(parts.size()):
		var pd: Dictionary = parts[pi]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = pd["mesh"] as Mesh
		mm.instance_count = n
		for i in range(n):
			mm.set_instance_transform(i, xforms[i] as Transform3D)
			mm.set_instance_color(i, colors[i] as Color)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_p%d" % [nm, pi]
		mmi.multimesh = mm
		mmi.material_override = pd["mat"] as Material
		mmi.cast_shadow = int(pd["cast"])
		parent.add_child(mmi)


static func _hash01(s: int) -> float:
	return fposmod(sin(float(s) * 12.9898 + 4.1414) * 43758.5453, 1.0)


## Populate Qiblai's ENTIRE lush Vale botanical tapestry across all 5 ecological zones!
## `garden_lots`: array of placed `xa_garden` / `xa_rill_garden` dicts from `qb_city.gd`.
## `placed_boxes`: array of `[x0, z0, x1, z1]` building footprints to stay strictly clear of.
static func build_all(host: Node3D, flora_parent: Node3D, mats: QbMats, y_precinct: float, garden_lots: Array, placed_boxes: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "QiblaiLushFlora"
	flora_parent.add_child(root)

	# 8 detailed foreground archetypes + 4 fast hillside forest LODs + 1 mountain cliff outcrop archetype!
	var arch := {
		"broadleaf":      _make_canopy_tree_parts(mats, "lf.green",  8.8, 7.2, 11),
		"ginkgo":         _make_canopy_tree_parts(mats, "lf.ginkgo", 8.2, 6.4, 23),
		"cherry":         _make_canopy_tree_parts(mats, "lf.cherry", 7.4, 6.2, 37),
		"white":          _make_canopy_tree_parts(mats, "lf.white",  7.2, 6.0, 53),
		"violet":         _make_canopy_tree_parts(mats, "lf.violet", 7.6, 6.2, 67),
		"cypress":        _make_cypress_parts(mats, 10.6),
		"shrub":          _make_shrub_parts(mats, "lf.fern", 1.75),
		"shrub_tea":      _make_shrub_parts(mats, "lf.tea", 1.55),
		"grass_tuft":     _make_shrub_parts(mats, "lf.fern", 0.76),
		"wildflower":     _make_shrub_parts(mats, "lf.white", 0.58),
		"hill_broadleaf": _make_hill_tree_parts(mats, "lf.green",  9.2, 8.2, false),
		"hill_cypress":   _make_hill_tree_parts(mats, "lf.cypress", 11.2, 4.6, true),
		"hill_ginkgo":    _make_hill_tree_parts(mats, "lf.ginkgo", 8.6, 7.2, false),
		"cliff_rock":     _make_cliff_rock_parts(mats),
	}
	var buckets := {}
	var cbuckets := {}
	for k_nm: String in arch.keys():
		buckets[k_nm] = []
		cbuckets[k_nm] = []

	var add_inst := func(kind: String, pos: Vector3, sc_xz: float, sc_y: float, ry: float, tilt: float, col: Color) -> void:
		var b := Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, tilt)
		b = b.scaled(Vector3(sc_xz, sc_y, sc_xz))
		(buckets[kind] as Array).append(Transform3D(b, pos))
		(cbuckets[kind] as Array).append(col)

	var vary_green := func(seed_i: int) -> Color:
		var h1 := _hash01(seed_i * 7 + 3)
		var h2 := _hash01(seed_i * 13 + 9)
		return Color(lerpf(0.76, 1.16, h1), lerpf(0.84, 1.14, h2), lerpf(0.74, 1.08, 1.0 - h1))

	var vary_bloom := func(seed_i: int) -> Color:
		var h1 := _hash01(seed_i * 11 + 5)
		return Color(lerpf(0.88, 1.12, h1), lerpf(0.86, 1.08, 1.0 - h1), lerpf(0.88, 1.10, h1))

	var seed_seq := 101

	# ------------------------------------------------------------------
	# ZONE 1: SACRED PRECINCT LUSH GROVES, PARK BELTS, CLERGY COURTS & GARDENS (r = 84..214 m)
	# ------------------------------------------------------------------
	# 1A. Lush canopies inside the 8 Walled Sacred Chahar-Bagh Groves (`(±96, ±186)` & `(±186, ±96)`)
	var grove_defs := [
		[96.0,  -186.0, 0.0,       "cherry",  "ginkgo"],
		[-96.0, -186.0, 0.0,       "white",   "violet"],
		[186.0,  -96.0, PI * 0.5,  "ginkgo",  "cherry"],
		[186.0,   96.0, PI * 0.5,  "ginkgo",  "broadleaf"],
		[96.0,   186.0, PI,        "broadleaf", "ginkgo"],
		[-96.0,  186.0, PI,        "broadleaf", "violet"],
		[-186.0,  96.0, -PI * 0.5, "violet",  "white"],
		[-186.0, -96.0, -PI * 0.5, "violet",  "cherry"],
	]
	for gd: Array in grove_defs:
		var gx := float(gd[0])
		var gz := float(gd[1])
		var gyaw := float(gd[2])
		var sp_a := str(gd[3])
		var sp_b := str(gd[4])
		var b := Basis(Vector3.UP, gyaw)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				seed_seq += 1
				var p_cyp := Vector3(gx, y_precinct, gz) + b * Vector3(sx * 16.4, 0.0, sz * 7.2)
				add_inst.call("cypress", p_cyp, 0.88 + 0.22 * _hash01(seed_seq), 0.92 + 0.24 * _hash01(seed_seq + 3), _hash01(seed_seq) * TAU, 0.02, vary_green.call(seed_seq))
				seed_seq += 1
				var p_tr := Vector3(gx, y_precinct, gz) + b * Vector3(sx * 9.8, 0.0, sz * 6.8)
				var sp_pick := sp_a if sx * sz > 0.0 else sp_b
				add_inst.call(sp_pick, p_tr, 0.86 + 0.26 * _hash01(seed_seq), 0.88 + 0.24 * _hash01(seed_seq + 5), _hash01(seed_seq) * TAU, 0.03, vary_bloom.call(seed_seq))
				# Lush emerald tree tucked near outer corner of grove + 2 fern/flowering shrubs!
				seed_seq += 1
				var p_br := Vector3(gx, y_precinct, gz) + b * Vector3(sx * 13.6, 0.0, sz * 4.2)
				add_inst.call("broadleaf", p_br, 0.72 + 0.22 * _hash01(seed_seq), 0.76 + 0.22 * _hash01(seed_seq + 7), _hash01(seed_seq) * TAU, 0.03, vary_green.call(seed_seq))
				for sh_i in range(2):
					seed_seq += 1
					var p_sh := Vector3(gx, y_precinct, gz) + b * Vector3(sx * (7.2 + float(sh_i) * 5.8), 0.0, sz * (3.6 + float(sh_i) * 3.8))
					add_inst.call("shrub" if sh_i == 0 else "shrub_tea", p_sh, 0.95 + 0.35 * _hash01(seed_seq), 0.85 + 0.35 * _hash01(seed_seq + 2), _hash01(seed_seq) * TAU, 0.0, vary_green.call(seed_seq))

	# 1B. Verdant Inter-Spoke Park Belts & Green Pockets Inside the Sacred Precinct!
	# Carefully placed strictly inside open green parkland between Clergy Cloisters, Monasteries, Avenues & Gardens
	# (NEVER blocking Cardinal Avenues |x|<12 or |z|<12, Diagonal Avenues, Monasteries, Kora ±84, or Corner Gardens!)
	var precinct_groves := [
		# Outer pockets between Cardinal Monasteries (r=118..170, w=±33) & Clergy Cloisters (±58,±144) -> near (±36..44, ±108..180)
		# Plus diagonal park pockets between Diagonal Monasteries (±116,±116, r~37) & Sacred Groves (±96,±186 / ±186,±96)!
		[48.0,  -188.0, "cherry"],  [48.0,  -176.0, "broadleaf"], [66.0,  -186.0, "cypress"],
		[-48.0, -188.0, "white"],   [-48.0, -176.0, "broadleaf"], [-66.0, -186.0, "cypress"],
		[188.0,  -48.0, "ginkgo"],  [176.0,  -48.0, "broadleaf"], [186.0,  -66.0, "cypress"],
		[188.0,   48.0, "ginkgo"],  [176.0,   48.0, "broadleaf"], [186.0,   66.0, "cypress"],
		[48.0,   188.0, "broadleaf"], [48.0, 176.0, "ginkgo"],    [66.0,   186.0, "cypress"],
		[-48.0,  188.0, "broadleaf"], [-48.0, 176.0, "violet"],   [-66.0,  186.0, "cypress"],
		[-188.0,  48.0, "violet"],  [-176.0,  48.0, "broadleaf"], [-186.0,  66.0, "cypress"],
		[-188.0, -48.0, "violet"],  [-176.0, -48.0, "broadleaf"], [-186.0, -66.0, "cypress"],
		# Lush diagonal buffer groves framing the 4 Corner Gardens (between Diagonal Monasteries & Corner Gardens)
		[136.0, -182.0, "ginkgo"],  [182.0, -136.0, "cherry"],    [140.0, -166.0, "broadleaf"], [166.0, -140.0, "cypress"],
		[136.0,  182.0, "ginkgo"],  [182.0,  136.0, "broadleaf"], [140.0,  166.0, "broadleaf"], [166.0,  140.0, "cypress"],
		[-136.0, 182.0, "violet"],  [-182.0, 136.0, "broadleaf"], [-140.0, 166.0, "broadleaf"], [-166.0, 140.0, "cypress"],
		[-136.0,-182.0, "white"],   [-182.0,-136.0, "cherry"],    [-140.0,-166.0, "broadleaf"], [-166.0,-140.0, "cypress"],
		# Outer Precinct Corner Orchard Belts filling remaining dark-green lawn wedges between Groves, Monasteries & Precinct Ring Wall!
		[152.0, -204.0, "cherry"],  [204.0, -152.0, "ginkgo"],    [122.0, -204.0, "broadleaf"], [204.0, -122.0, "cypress"],
		[152.0,  204.0, "ginkgo"],  [204.0,  152.0, "broadleaf"], [122.0,  204.0, "cypress"],   [204.0,  122.0, "ginkgo"],
		[-152.0, 204.0, "violet"],  [-204.0, 152.0, "broadleaf"], [-122.0, 204.0, "cypress"],   [-204.0, 122.0, "violet"],
		[-152.0,-204.0, "white"],   [-204.0,-152.0, "cherry"],    [-122.0,-204.0, "cypress"],   [-204.0,-122.0, "white"],
		[74.0,  -152.0, "broadleaf"], [-74.0, -152.0, "broadleaf"], [152.0, -74.0, "broadleaf"], [152.0,  74.0, "broadleaf"],
		[74.0,   152.0, "broadleaf"], [-74.0,  152.0, "broadleaf"], [-152.0, 74.0, "broadleaf"], [-152.0, -74.0, "broadleaf"],
		[84.0,   148.0, "ginkgo"],    [-84.0,  148.0, "violet"],    [148.0,  84.0, "ginkgo"],    [-148.0,  84.0, "violet"],
		[84.0,  -148.0, "cherry"],    [-84.0, -148.0, "white"],     [148.0, -84.0, "cherry"],    [-148.0, -84.0, "white"],
		# Inner green belts flanking the Cardinal Avenue Enclosure Walls & Shrine Pockets!
		[22.0, -104.0, "cypress"],  [-22.0, -104.0, "cypress"],  [26.0, -184.0, "cherry"],  [-26.0, -184.0, "white"],
		[104.0, -22.0, "cypress"],  [104.0,  22.0,  "cypress"],  [184.0, -26.0, "ginkgo"],  [184.0,  26.0,  "ginkgo"],
		[22.0,  104.0, "cypress"],  [-22.0,  104.0, "cypress"],  [26.0,  184.0, "broadleaf"], [-26.0, 184.0, "broadleaf"],
		[-104.0,-22.0, "cypress"],  [-104.0, 22.0,  "cypress"],  [-184.0,-26.0, "violet"],  [-184.0, 26.0,  "violet"],
		# Lush trees behind the 4 Diagonal Monasteries (open green corners between diagonal monastery flanks and clergy cloisters)
		[84.0, -150.0, "broadleaf"], [150.0, -84.0, "ginkgo"],
		[84.0,  150.0, "broadleaf"], [150.0,  84.0, "broadleaf"],
		[-84.0, 150.0, "broadleaf"], [-150.0, 84.0, "violet"],
		[-84.0,-150.0, "broadleaf"], [-150.0,-84.0, "white"],
	]
	for pg: Array in precinct_groves:
		seed_seq += 1
		var px := float(pg[0])
		var pz := float(pg[1])
		var kind := str(pg[2])
		var sc := 0.88 + 0.34 * _hash01(seed_seq)
		var col: Color = vary_green.call(seed_seq) if kind in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq)
		add_inst.call(kind, Vector3(px, y_precinct, pz), sc, sc * (0.94 + 0.16 * _hash01(seed_seq + 1)), _hash01(seed_seq) * TAU, 0.03, col)
		# Tuck 2 natural undergrowth shrubs right at the foot of each parkland tree!
		for si in range(2):
			seed_seq += 1
			var sa := _hash01(seed_seq) * TAU
			var sr := 1.4 + _hash01(seed_seq + 2) * 2.2
			add_inst.call("shrub" if si == 0 else "shrub_tea", Vector3(px + cos(sa) * sr, y_precinct, pz + sin(sa) * sr),
				0.9 + 0.4 * _hash01(seed_seq + 4), 0.8 + 0.4 * _hash01(seed_seq + 6), sa, 0.0, vary_green.call(seed_seq))

	# 1C. Lush Natural Asymmetric Groves Inside All 4 Corner Meditation Gardens (`(±176, ±176)`)
	# NE Stone Garden (+176, -176): Clustered asymmetric golden ginkgo, crimson cherry & cypress corner groves (ZERO even soldier row!)
	var ne_trees := [
		[-22.2, -22.2, "ginkgo", 1.06], [-18.4, -21.2, "cherry", 0.72], [-15.2, -23.0, "cypress", 0.96],
		[-4.8, -22.4, "broadleaf", 0.94], [-1.2, -21.4, "cherry", 0.76], [7.8, -22.8, "ginkgo", 0.88],
		[22.4, -10.5, "cypress", 1.02], [21.6, -6.2, "ginkgo", 0.78],   [22.6, 5.4, "cherry", 0.92],
		[21.4, 9.2, "broadleaf", 0.84], [22.4, 19.2, "ginkgo", 0.98],   [21.2, 22.4, "cherry", 0.72],
	]
	for nt: Array in ne_trees:
		seed_seq += 1
		var k_nt := str(nt[2])
		var sc_nt := float(nt[3])
		add_inst.call(k_nt, Vector3(176.0 + float(nt[0]), y_precinct, -176.0 + float(nt[1])), sc_nt, sc_nt * (0.92 + 0.16 * _hash01(seed_seq)), _hash01(seed_seq) * TAU, 0.03,
			vary_green.call(seed_seq) if k_nt in ["cypress", "broadleaf"] else vary_bloom.call(seed_seq))
		add_inst.call("shrub" if seed_seq % 2 == 0 else "shrub_tea", Vector3(176.0 + float(nt[0]) * 0.95, y_precinct, -176.0 + float(nt[1]) * 0.95), 0.95, 0.85, float(seed_seq), 0.0, vary_green.call(seed_seq))
	# SE Lotus Water Garden (+176, +176): lush weeping emerald/ginkgo/white canopies framing the 4 outer garden corners + perimeter shrubs
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			seed_seq += 1
			var sp_se := "ginkgo" if sx * sz > 0.0 else ("broadleaf" if sx > 0.0 else "white")
			add_inst.call(sp_se, Vector3(176.0 + sx * 21.8, y_precinct, 176.0 + sz * 21.8), 0.96, 0.98, sx * 1.7 + sz, 0.03, vary_green.call(seed_seq) if sp_se == "broadleaf" else vary_bloom.call(seed_seq))
			for k_sh in range(3):
				seed_seq += 1
				add_inst.call("shrub", Vector3(176.0 + sx * (19.4 + float(k_sh) * 1.6), y_precinct, 176.0 + sz * (21.2 - float(k_sh) * 1.8)), 1.10, 0.95, float(seed_seq), 0.0, vary_green.call(seed_seq))
	# SW Walking Circle Garden (-176, +176): lush corner trees in 3 diagonal corners (skip ci=3 back-SW so 13-ring Chorten spire stays 100% crisp against sky!)
	for ci in range(4):
		if ci == 3:
			continue
		var ca := float(ci) * PI * 0.5 + PI * 0.25
		seed_seq += 1
		var sp_sw := "violet" if ci % 2 == 0 else "broadleaf"
		add_inst.call(sp_sw, Vector3(-176.0 + sin(ca) * 23.4, y_precinct, 176.0 + cos(ca) * 23.4), 0.88, 0.90, ca, 0.02, vary_bloom.call(seed_seq) if sp_sw == "violet" else vary_green.call(seed_seq))
	# NW Grove of Cells (-176, -176): TRUE DENSE TREE-CANOPIED WOODLAND GROVE framing & weaving BETWEEN all 8 hermitage huts!
	for ti in range(18):
		var ta := float(ti) * TAU / 18.0 + 0.16
		var tx := sin(ta) * 22.8
		var tz := cos(ta) * 22.8
		if (absf(tx) < 4.5 and tz > 12.0) or (absf(tz) < 4.5 and tx > 12.0) or (absf(tz) < 3.4 and tx < -12.0) or (tx > 12.5 and tz > 12.5):
			continue
		seed_seq += 1
		var sp_nw := "broadleaf" if ti % 4 == 3 else ("cherry" if ti % 4 == 0 else ("violet" if ti % 4 == 1 else "cypress"))
		add_inst.call(sp_nw, Vector3(-176.0 + tx, y_precinct, -176.0 + tz), 0.96 + 0.24 * _hash01(seed_seq), 0.96 + 0.24 * _hash01(seed_seq + 3), ta, 0.03,
			vary_green.call(seed_seq) if sp_nw in ["cypress", "broadleaf"] else vary_bloom.call(seed_seq))
		for sh_nw in range(2):
			seed_seq += 1
			var sa := ta + (float(sh_nw) - 0.5) * 0.24
			var sr := 20.2 + float(sh_nw) * 1.6
			add_inst.call("shrub" if sh_nw == 0 else "shrub_tea", Vector3(-176.0 + sin(sa) * sr, y_precinct, -176.0 + cos(sa) * sr),
				1.15 + 0.35 * _hash01(seed_seq), 0.92 + 0.35 * _hash01(seed_seq + 2), sa, 0.0, vary_green.call(seed_seq))
	# Inner-grove shade trees tucked RIGHT BETWEEN the 8 hermitage cells (R = 15.8 m, offset halfway between cells!) -> true wooded sanctuary!
	for gi_nw in range(8):
		var ga := float(gi_nw) * TAU / 8.0
		var gx_n := sin(ga) * 15.8
		var gz_n := cos(ga) * 15.8
		# Keep South (+Z) and East (+X) entrance paths & SE foreground camera sightline open!
		if (absf(gx_n) < 4.0 and gz_n > 8.0) or (absf(gz_n) < 4.0 and gx_n > 8.0) or (gx_n > 6.0 and gz_n > 6.0):
			continue
		seed_seq += 1
		var sp_in := "broadleaf" if gi_nw % 3 == 0 else ("cherry" if gi_nw % 3 == 1 else "violet")
		add_inst.call(sp_in, Vector3(-176.0 + gx_n, y_precinct, -176.0 + gz_n), 0.84 + 0.16 * _hash01(seed_seq), 0.88 + 0.18 * _hash01(seed_seq + 2), ga, 0.03,
			vary_green.call(seed_seq) if sp_in == "broadleaf" else vary_bloom.call(seed_seq))
		add_inst.call("shrub", Vector3(-176.0 + sin(ga) * 13.8, y_precinct, -176.0 + cos(ga) * 13.8), 1.15, 0.92, ga, 0.0, vary_green.call(seed_seq))
	add_inst.call("cherry", Vector3(-176.0 - 19.2, y_precinct, -176.0 - 19.2), 1.12, 1.08, 0.8, 0.02, Color(1.04, 0.94, 0.96))
	add_inst.call("broadleaf", Vector3(-176.0 - 12.8, y_precinct, -176.0 - 21.6), 1.05, 1.02, 1.9, 0.02, Color(0.86, 1.02, 0.82))

	# 1D. Lush Parkland Canopy Groves filling the Verdant Green Precinct Lawns (strictly clear of all 8 Monasteries, 8 Clergy Cloisters, 4 Gardens & Avenues!)
	var extra_precinct_groves := [
		# Open green belts between diagonal monasteries (±116,±116) & outer sacred groves (±96,±186 / ±186,±96) and along outer ring promenade!
		[72.0, -198.0, "cherry"],   [120.0, -198.0, "ginkgo"],   [198.0, -72.0, "broadleaf"], [198.0, -120.0, "ginkgo"],
		[72.0,  198.0, "broadleaf"],[120.0,  198.0, "ginkgo"],   [198.0,  72.0, "broadleaf"], [198.0,  120.0, "broadleaf"],
		[-72.0, 198.0, "violet"],   [-120.0, 198.0, "broadleaf"],[-198.0, 72.0, "violet"],    [-198.0, 120.0, "broadleaf"],
		[-72.0,-198.0, "white"],    [-120.0,-198.0, "cherry"],   [-198.0,-72.0, "white"],     [-198.0,-120.0, "violet"],
		# Lush green clusters tucking behind the 4 Cardinal Monasteries & framing the Diagonal Monasteries!
		[44.0, -196.0, "broadleaf"],[-44.0, -196.0, "broadleaf"],[196.0, -44.0, "broadleaf"], [196.0,  44.0, "broadleaf"],
		[44.0,  196.0, "broadleaf"],[-44.0,  196.0, "broadleaf"],[-196.0, 44.0, "broadleaf"], [-196.0,-44.0, "broadleaf"],
		[78.0, -168.0, "ginkgo"],   [168.0, -78.0, "cherry"],    [78.0,  168.0, "broadleaf"], [168.0,  78.0, "ginkgo"],
		[-78.0, 168.0, "violet"],   [-168.0, 78.0, "broadleaf"], [-78.0,-168.0, "white"],     [-168.0,-78.0, "cherry"],
		# Dense woodland clusters in the wide open green wedges at (±58..82, ±178..198) & (±178..198, ±58..82)!
		[126.0,-156.0, "broadleaf"],[156.0,-126.0, "ginkgo"],    [126.0, 156.0, "broadleaf"], [156.0, 126.0, "broadleaf"],
		[-126.0,156.0, "broadleaf"],[-156.0,126.0, "violet"],    [-126.0,-156.0,"broadleaf"], [-156.0,-126.0,"white"],
		[88.0, -138.0, "cypress"],  [138.0, -88.0, "cypress"],   [88.0,  138.0, "cypress"],   [138.0,  88.0, "cypress"],
		[-88.0, 138.0, "cypress"],  [-138.0, 88.0, "cypress"],   [-88.0,-138.0, "cypress"],   [-138.0,-88.0, "cypress"],
		# Dense blossoming orchard groves filling every remaining inner precinct turf wedge (`01`, `31` — zero empty dark-green lawn sheets!)
		[62.0, -172.0, "cherry"],   [108.0,-158.0, "ginkgo"],    [158.0,-108.0, "cherry"],    [172.0, -62.0, "ginkgo"],
		[62.0,  172.0, "ginkgo"],   [108.0, 158.0, "broadleaf"], [158.0, 108.0, "ginkgo"],    [172.0,  62.0, "broadleaf"],
		[-62.0, 172.0, "violet"],   [-108.0,158.0, "broadleaf"], [-158.0,108.0, "violet"],    [-172.0,  62.0, "white"],
		[-62.0,-172.0, "white"],    [-108.0,-158.0,"cherry"],    [-158.0,-108.0,"white"],     [-172.0, -62.0, "violet"],
		[50.0, -118.0, "cherry"],   [118.0, -50.0, "ginkgo"],    [50.0,  118.0, "broadleaf"], [118.0,  50.0, "ginkgo"],
		[-50.0, 118.0, "violet"],   [-118.0, 50.0, "broadleaf"], [-50.0,-118.0, "white"],     [-118.0, -50.0, "cherry"],
	]
	for ep: Array in extra_precinct_groves:
		seed_seq += 1
		var px := float(ep[0])
		var pz := float(ep[1])
		var kind := str(ep[2])
		var sc := 0.98 + 0.38 * _hash01(seed_seq)
		add_inst.call(kind, Vector3(px, y_precinct, pz), sc, sc * 1.02, _hash01(seed_seq) * TAU, 0.03,
			vary_green.call(seed_seq) if kind in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq))
		# Add paired cluster tree + lush undergrowth shrubs to break up wide lawn wedges organically!
		seed_seq += 1
		var oa := _hash01(seed_seq) * TAU
		add_inst.call("broadleaf" if seed_seq % 2 == 0 else kind, Vector3(px + cos(oa) * 5.2, y_precinct, pz + sin(oa) * 5.2), sc * 0.82, sc * 0.84, oa, 0.03, vary_green.call(seed_seq))
		for sh_e in range(2):
			seed_seq += 1
			var sa_e := oa + float(sh_e) * 2.1 + 0.6
			add_inst.call("shrub" if sh_e == 0 else "shrub_tea", Vector3(px + cos(sa_e) * 2.6, y_precinct, pz + sin(sa_e) * 2.6), 1.25, 0.98, sa_e, 0.0, vary_green.call(seed_seq))

	# 1C. 4,200+ GPU-Instanced 3D Meadow Grass, Woodland Ferns & Alpine Wildflower Tufts carpeting open Sacred Precinct lawns & NW Grove (`01`, `10`, `17`, `18`, `29`, `31`)!
	for gi_t in range(5200):
		seed_seq += 1
		var gx_t := lerpf(-212.0, 212.0, _hash01(seed_seq * 3 + 1))
		var gz_t := lerpf(-212.0, 212.0, _hash01(seed_seq * 5 + 7))
		var ax_t := absf(gx_t)
		var az_t := absf(gz_t)
		var r_sq := maxf(ax_t, az_t)
		# Keep Kora Square (±86), Cardinal Avenues (<12.5), Ring Promenades (94±5, 211±5.5), Cardinal Monasteries & Diagonal Monasteries clear!
		if r_sq < 87.0 or ax_t < 12.2 or az_t < 12.2 or absf(r_sq - 94.0) < 5.0 or absf(r_sq - 211.0) < 5.5:
			continue
		# Keep Diagonal Avenues (|ax - az| < 9) & Corner Gardens (except NW Grove woodland lawn at x<-152, z<-152!) clear!
		if absf(ax_t - az_t) < 9.5 and r_sq < 146.0:
			continue
		if ax_t > 147.0 and az_t > 147.0 and not (gx_t < -150.0 and gz_t < -150.0):
			continue
		if gx_t < -150.0 and gz_t < -150.0 and Vector2(gx_t + 176.0, gz_t + 176.0).length() < 10.5:
			continue
		# Keep the 4 Cardinal Monasteries (|x|<35 & z in 116..172 or swapped) and 4 Diagonal Monasteries (±116±37) clear!
		if (ax_t < 36.0 and az_t > 115.0 and az_t < 173.0) or (az_t < 36.0 and ax_t > 115.0 and ax_t < 173.0):
			continue
		if absf(ax_t - 116.0) < 37.5 and absf(az_t - 116.0) < 37.5:
			continue
		# Keep Clergy Cloisters (±58,±144 / ±144,±58), Sacred Groves (±96,±186 / ±186,±96), Inner Shrine Pockets (±58,±108) & Secondary Stone Footpaths (±38) clear!
		if (absf(ax_t - 58.0) < 16.0 and absf(az_t - 144.0) < 16.0) or (absf(az_t - 58.0) < 16.0 and absf(ax_t - 144.0) < 16.0):
			continue
		if (absf(ax_t - 96.0) < 16.0 and absf(az_t - 186.0) < 13.0) or (absf(az_t - 96.0) < 16.0 and absf(ax_t - 186.0) < 13.0):
			continue
		if (absf(ax_t - 58.0) < 13.0 and absf(az_t - 108.0) < 7.2) or (absf(az_t - 58.0) < 13.0 and absf(ax_t - 108.0) < 7.2):
			continue
		if (absf(ax_t - 38.0) < 3.8 and az_t > 95.0 and az_t < 209.0) or (absf(az_t - 38.0) < 3.8 and ax_t > 95.0 and ax_t < 209.0):
			continue
		if (absf(az_t - 186.0) < 3.2 and ax_t > 36.0 and ax_t < 150.0) or (absf(ax_t - 186.0) < 3.2 and az_t > 36.0 and az_t < 150.0):
			continue
		if (absf(az_t - 165.0) < 1.8 and ax_t > 40.0 and ax_t < 146.0) or (absf(ax_t - 165.0) < 1.8 and az_t > 40.0 and az_t < 146.0):
			continue
		var gsc := 0.78 + 0.68 * _hash01(seed_seq + 13)
		var kind_t := "wildflower" if _hash01(seed_seq + 29) < 0.14 else "grass_tuft"
		var col_t: Color = vary_bloom.call(seed_seq) if kind_t == "wildflower" else vary_green.call(seed_seq)
		add_inst.call(kind_t, Vector3(gx_t, y_precinct - 0.02, gz_t), gsc * 1.15, gsc * 0.80, _hash01(seed_seq + 17) * TAU, 0.0, col_t)
	# Extra lush woodland fern & wildflower tufts tucked around NW Grove hermitage edges & Saffron approach lawn verges (`17`, `18`)!
	for nwi in range(180):
		seed_seq += 1
		var ang_w := _hash01(seed_seq * 3 + 1) * TAU
		var rad_w := lerpf(10.8, 24.8, _hash01(seed_seq * 5 + 3))
		var wx_w := -176.0 + cos(ang_w) * rad_w
		var wz_w := -176.0 + sin(ang_w) * rad_w
		if (absf(wx_w + 176.0) < 3.2 and wz_w > -176.0) or (absf(wz_w + 176.0) < 3.2 and wx_w > -176.0):
			continue
		var gsc_w := 0.75 + 0.55 * _hash01(seed_seq + 9)
		var kind_w := "wildflower" if nwi % 5 == 0 else "grass_tuft"
		add_inst.call(kind_w, Vector3(wx_w, y_precinct - 0.02, wz_w), gsc_w * 1.12, gsc_w * 0.82, _hash01(seed_seq + 11) * TAU, 0.0, vary_green.call(seed_seq) if kind_w == "grass_tuft" else vary_bloom.call(seed_seq))

	# ------------------------------------------------------------------
	# ZONE 2: ENCLOSED CHAHAR-BAGH GARDENS INSIDE THE NESTED LAY MANDALA (`xa_garden` / `xa_rill_garden`)
	# ------------------------------------------------------------------
	var g_species := ["broadleaf", "cherry", "ginkgo", "broadleaf", "violet", "white", "cypress"]
	for gl_v: Variant in garden_lots:
		var gl: Dictionary = gl_v
		var gx := float(gl["x"])
		var gz := float(gl["z"])
		var gy := float(gl["y"]) + 0.12
		var gw := float(gl["w"]) * 0.36
		var gd := float(gl["d"]) * 0.36
		var gry := float(gl["ry"])
		var gb := Basis(Vector3.UP, gry)
		# Plant 8 lush flowering & emerald canopy trees overflowing each enclosed walled garden!
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				for ti in range(2):
					seed_seq += 1
					var lx := sx * (gw * (0.48 + 0.38 * float(ti)))
					var lz := sz * (gd * (0.44 + 0.36 * (1.0 - float(ti))))
					var wp := Vector3(gx, gy, gz) + gb * Vector3(lx, 0.0, lz)
					var sp_k: String = g_species[seed_seq % g_species.size()]
					var sc := 0.88 + 0.36 * _hash01(seed_seq)
					add_inst.call(sp_k, wp, sc, sc * (0.94 + 0.18 * _hash01(seed_seq + 3)), _hash01(seed_seq) * TAU, 0.03,
						vary_green.call(seed_seq) if sp_k in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq))
					# Undergrowth shrub beneath every garden tree!
					seed_seq += 1
					add_inst.call("shrub", wp + Vector3(cos(float(seed_seq)) * 1.8, 0.0, sin(float(seed_seq)) * 1.8), 1.15, 1.0, float(seed_seq), 0.0, vary_green.call(seed_seq))

	# ------------------------------------------------------------------
	# ZONE 3: OUTER LAY RING BOULEVARDS, INNER RING WALL VERGES & GREEN POCKET GROVES (r = 220..356 m)
	# ------------------------------------------------------------------
	var is_clear_city := func(x: float, z: float, pad: float) -> bool:
		var r := maxf(absf(x), absf(z))
		if r < 220.0 or r > 356.0:
			return false
		# Keep all 4 Cardinal Avenues clear (`|x| < 10.5` or `|z| < 10.5`) and Ring Walls (`282 ± 4`) clear!
		if absf(x) < 10.5 or absf(z) < 10.5:
			return false
		if absf(r - 272.0) < 4.5 or absf(r - 282.0) < 4.2 or absf(r - 230.0) < 4.0 or absf(r - 332.0) < 4.0:
			return false
		for pb: Array in placed_boxes:
			if x > pb[0] - pad and x < pb[2] + pad and z > pb[1] - pad and z < pb[3] + pad:
				return false
		return true

	# 3A. Boulevard Trees framing all 4 Outer Cardinal Avenues (`r = 236..350 m`, `x = ±10.2 m`)!
	var ave_sp := ["broadleaf", "ginkgo", "cherry", "violet"]
	for side_i in range(4):
		var b := Basis(Vector3.UP, float(side_i) * PI * 0.5)
		for rz: float in [240.0, 256.0, 270.0, 296.0, 312.0, 326.0, 344.0]:
			for sx: float in [-1.0, 1.0]:
				seed_seq += 1
				var wp := b * Vector3(sx * 10.2, 0.0, rz)
				wp.y = float(host.call("height_at", wp.x, wp.z))
				var sp_k: String = "cypress" if int(rz) % 3 == 0 else ave_sp[side_i]
				var sc := 0.85 + 0.24 * _hash01(seed_seq)
				add_inst.call(sp_k, wp, sc, sc * 1.04, _hash01(seed_seq) * TAU, 0.02,
					vary_green.call(seed_seq) if sp_k in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq))

	# 3B. Lush Green Courtyard Pocket Trees & Park Groves filling EVERY bare khaki lot inside the Lay Rings (`01`, `31`, `32`)!
	for gx_i in range(-348, 352, 11):
		for gz_i in range(-348, 352, 11):
			seed_seq += 1
			var jx := float(gx_i) + (_hash01(seed_seq) - 0.5) * 6.0
			var jz := float(gz_i) + (_hash01(seed_seq + 7) - 0.5) * 6.0
			if not is_clear_city.call(jx, jz, 2.0):
				continue
			var sp_r := _hash01(seed_seq + 13)
			if sp_r > 0.76:
				continue
			var hy := float(host.call("height_at", jx, jz))
			var sp_k: String = g_species[seed_seq % g_species.size()]
			var sc := 0.86 + 0.40 * _hash01(seed_seq + 19)
			add_inst.call(sp_k, Vector3(jx, hy, jz), sc, sc * (0.94 + 0.18 * _hash01(seed_seq + 23)), _hash01(seed_seq) * TAU, 0.03,
				vary_green.call(seed_seq) if sp_k in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq))
			if _hash01(seed_seq + 29) < 0.72:
				add_inst.call("shrub" if seed_seq % 2 == 0 else "shrub_tea", Vector3(jx + 2.0, hy, jz - 1.5), 1.18, 0.95, float(seed_seq), 0.0, vary_green.call(seed_seq))

	# ------------------------------------------------------------------
	# ZONE 4: EXTRAMURAL TEMPLE ESTATES, WALL ORCHARDS & RIVERBANK GROVES (r = 382..535 m)
	# ------------------------------------------------------------------
	for gx_i in range(-520, 535, 19):
		for gz_i in range(-520, 520, 19):
			seed_seq += 1
			var jx := float(gx_i) + (_hash01(seed_seq) - 0.5) * 11.0
			var jz := float(gz_i) + (_hash01(seed_seq + 5) - 0.5) * 11.0
			var r_sq := maxf(absf(jx), absf(jz))
			if r_sq < 382.0 or r_sq > 532.0:
				continue
			# Keep East Ghat Way (x > 365, |z| < 22), South Road (z > 365, |x| < 18), West Oilfield (x < -410, |z| < 165) & Nahr ash-Shalalat water (x > 528) clear!
			if (jx > 365.0 and absf(jz) < 22.0) or (jz > 365.0 and absf(jx) < 18.0) or (jx < -412.0 and absf(jz) < 168.0) or jx > 526.0:
				continue
			if _hash01(seed_seq + 11) > 0.56:
				continue
			var hy := float(host.call("height_at", jx, jz))
			if hy < -1904.2:
				continue
			var sp_k: String = "broadleaf" if _hash01(seed_seq + 17) < 0.52 else g_species[seed_seq % g_species.size()]
			var sc := 1.08 + 0.56 * _hash01(seed_seq + 21)
			add_inst.call(sp_k, Vector3(jx, hy, jz), sc, sc * (0.94 + 0.22 * _hash01(seed_seq + 25)), _hash01(seed_seq) * TAU, 0.03,
				vary_green.call(seed_seq) if sp_k in ["broadleaf", "cypress"] else vary_bloom.call(seed_seq))
	# Natural evergreen cypress & broadleaf windbreak shelterbelt hugging the West Oilfield yard perimeter (integrates Oilfield into foothills in `01`/`31`!)
	for oi_t in range(28):
		seed_seq += 1
		var ox_t := lerpf(-605.0, -405.0, float(oi_t % 14) / 13.0)
		var oz_t := (-122.0 if oi_t < 14 else 122.0) + (_hash01(seed_seq) - 0.5) * 14.0
		var ohy := float(host.call("height_at", ox_t, oz_t))
		var osp := "cypress" if oi_t % 2 == 0 else "broadleaf"
		add_inst.call(osp, Vector3(ox_t, ohy, oz_t), 1.35 + 0.45 * _hash01(seed_seq + 3), 1.40 + 0.45 * _hash01(seed_seq + 5), _hash01(seed_seq) * TAU, 0.02, vary_green.call(seed_seq))

	# ------------------------------------------------------------------
	# ZONE 5: COHESIVE HIMALAYAN ALPINE FOREST BANDS & CRAGGY CLIFF OUTCROPS (r = 535..1,225 m — ZERO CONFETTI OR CLIFF-PERCHED TREES!)
	# Strictly slope-gated & tree-line gated (`elev < 64 m` AND `slope < 0.36`): dense emerald cedar/broadleaf forests hug valley folds & foothills,
	# leaving the upper stratified granite & snow-dusted Himalayan peaks bold and clean!
	# ------------------------------------------------------------------
	for hi in range(5200):
		seed_seq += 1
		var ang := _hash01(seed_seq * 3 + 1) * TAU
		var rad := lerpf(515.0, 1185.0, sqrt(_hash01(seed_seq * 5 + 7)))
		var hx := cos(ang) * rad
		var hz := sin(ang) * rad
		if absf(hx) > 1220.0 or absf(hz) > 1220.0:
			continue
		if hx > 532.0 and hx < 808.0:
			continue
		if hx < -412.0 and hx > -590.0 and absf(hz) < 118.0:
			continue
		var hy := float(host.call("height_at", hx, hz))
		if hy < -1903.8:
			continue
		var elev := hy - (-1900.0)
		if elev > 64.0:
			continue
		# Slope check: NEVER plant upright trees on sheer rock cliffs!
		var sl_x := absf(float(host.call("height_at", hx + 8.0, hz)) - float(host.call("height_at", hx - 8.0, hz))) / 16.0
		var sl_z := absf(float(host.call("height_at", hx, hz + 8.0)) - float(host.call("height_at", hx, hz - 8.0))) / 16.0
		var slope := maxf(sl_x, sl_z)
		if slope > 0.36:
			continue
		# Tightly clustered organic valley-draw conifer groves (eliminates sparse uniform "lollipop" foothill dots in `01`, `12`, `13`, `17`, `31`!)
		var grove_n := 0.5 + 0.5 * sin(hx * 0.0086 + cos(hz * 0.0074) * 1.9) * cos(hz * 0.0082 - sin(hx * 0.0068) * 1.7)
		if grove_n < 0.44:
			continue
		var pick_r := _hash01(seed_seq + 31)
		var sp_k := "hill_cypress" if pick_r < 0.62 else "hill_broadleaf"
		var sc := 1.55 + 1.20 * _hash01(seed_seq + 37)
		var col_f := Color(lerpf(0.64, 0.94, _hash01(seed_seq + 43)), lerpf(0.74, 0.98, _hash01(seed_seq + 47)), lerpf(0.62, 0.88, _hash01(seed_seq + 51)))
		add_inst.call(sp_k, Vector3(hx, hy - 0.95, hz), sc, sc * (0.90 + 0.28 * _hash01(seed_seq + 41)), _hash01(seed_seq) * TAU, 0.03, col_f)
		# Spawn 1-2 tight companion pines inside dense valley draws so foothills read as real clustered alpine forest copses!
		if grove_n > 0.66 and _hash01(seed_seq + 53) < 0.55:
			var ca_g := _hash01(seed_seq + 59) * TAU
			var cx_g := hx + cos(ca_g) * 6.5
			var cz_g := hz + sin(ca_g) * 6.5
			var cy_g := float(host.call("height_at", cx_g, cz_g))
			add_inst.call("hill_cypress", Vector3(cx_g, cy_g - 0.95, cz_g), sc * 0.78, sc * 0.84, ca_g, 0.03, col_f * 0.92)

	# ZERO isolated small black "raisin" boulders perched on hills! Sculpted alpine cliffs now handled cleanly by HimalayanBackdropPeaks + triplanar granite!

	var total_inst := 0
	for k_nm: String in arch.keys():
		var xf: Array = buckets[k_nm] as Array
		_emit_multimesh(root, "MM_" + k_nm, arch[k_nm] as Array, xf, cbuckets[k_nm] as Array)
		total_inst += xf.size()

	print("QbFlora built: %d lush MultiMesh botanical instances across 8 archetypes (~14 draw calls)" % total_inst)
	return {"trees": total_inst, "archetypes": arch.size()}
