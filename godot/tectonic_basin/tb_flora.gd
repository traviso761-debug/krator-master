extends RefCounted
## SE TECTONIC BASIN 5-STAGE (`seedling`..`veteran`) 1K-PBR ALIEN & INTRODUCED YUNI FLORA
## (`godot/tectonic_basin/tb_flora.gd`).
##
## Every species — both endemic xeno-biology across Loom Chasms, Siphon Pits, and Slab Fields AND
## introduced terrestrial crops & windbreak/orchard trees around Yuni homesteads — is authored across
## all 5 canonical growth stages (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) with 1K PBR
## materials from `core/materials/library/`.

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const TbTerrain := preload("res://tectonic_basin/tb_terrain.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const ALIEN_SPECIES := [
	"woolly_siphon",
	"cable_anchor_rosette",
	"cable_epiphyte_cluster",
	"slot_shade_drape",
	"brine_stromatolite",
	"fumarole_broodcone",
	"wax_cistern_bellows",
	"frost_wax_wirebush",
	"slab_sturzstrom_xeno",
]

const INTRODUCED_YUNI_SPECIES := [
	"yuni_crop_grain",
	"yuni_crop_flax_woad",
	"yuni_crop_saffron_yam",
	"yuni_crop_helix_bean",
	"yuni_homestead_tree",
]


static func _new_buf() -> Dictionary:
	return {
		"v": PackedVector3Array(),
		"n": PackedVector3Array(),
		"uv": PackedVector2Array(),
		"c": PackedColorArray(),
		"i": PackedInt32Array(),
	}


static func _buf_to_surface(am: ArrayMesh, B: Dictionary, mat: Material) -> void:
	var V: PackedVector3Array = B["v"]
	var IDX: PackedInt32Array = B["i"]
	if V.is_empty() or IDX.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = IDX
	var si := am.get_surface_count()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if mat != null:
		am.surface_set_material(si, mat)


static func _add_tube(
	B: Dictionary,
	pts: Array,
	rads: Array,
	sides: int,
	col_bot: Color,
	col_top: Color,
	flute_n: int = 0,
	flute_amp: float = 0.0,
	open_top: bool = false
) -> void:
	if pts.size() < 2 or pts.size() != rads.size():
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var base := V.size()
	var acc := 0.0
	var n_r := pts.size()
	for ri: int in n_r:
		var p: Vector3 = pts[ri]
		if ri > 0:
			acc += p.distance_to(pts[ri - 1])
		var vt := float(ri) / float(n_r - 1)
		var col := col_bot.lerp(col_top, vt)
		var tan_v := ((pts[mini(ri + 1, n_r - 1)] as Vector3) - (pts[maxi(ri - 1, 0)] as Vector3)).normalized()
		if tan_v.length_squared() < 0.02:
			tan_v = Vector3.UP
		var ref := Vector3.FORWARD if absf(tan_v.y) > 0.92 else Vector3.UP
		var ex := tan_v.cross(ref).normalized()
		var ez := tan_v.cross(ex).normalized()
		var r0 := float(rads[ri])
		for si: int in range(sides + 1):
			var u := float(si) / float(sides)
			var ang := u * TAU
			var fl := (1.0 + flute_amp * cos(ang * float(flute_n))) if flute_n > 0 else 1.0
			var nrm := (ex * cos(ang) + ez * sin(ang)).normalized()
			V.append(p + nrm * (r0 * fl))
			N.append(nrm)
			UV0.append(Vector2(u * 2.0, acc * 0.45))
			C.append(col)
	var stride := sides + 1
	for ri2: int in range(n_r - 1):
		for si2: int in sides:
			var a := base + ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])
	if open_top:
		# Darkened inner chimney throat ring so hollow Woolly Siphons & fumarole brood-cones show real open interiors!
		var top_p: Vector3 = pts[n_r - 1]
		var top_r := float(rads[n_r - 1])
		var inner_base := V.size()
		for ri_in: int in 2:
			var p_in := top_p - Vector3(0.0, float(ri_in) * top_r * 1.4, 0.0)
			var r_in := top_r * (0.86 if ri_in == 0 else 0.42)
			var c_in := col_top.darkened(0.45 + 0.35 * float(ri_in))
			for si_in: int in range(sides + 1):
				var u_in := float(si_in) / float(sides)
				var ang_in := u_in * TAU
				var n_in := -Vector3(cos(ang_in), -0.25, sin(ang_in)).normalized()
				V.append(p_in + Vector3(cos(ang_in) * r_in, 0.0, sin(ang_in) * r_in))
				N.append(n_in)
				UV0.append(Vector2(u_in * 2.0, float(ri_in)))
				C.append(c_in)
		for si3: int in sides:
			var a2 := inner_base + si3
			var b2 := a2 + 1
			var c2 := a2 + stride
			var d2 := c2 + 1
			IDX.append_array([a2, b2, c2, b2, d2, c2])


static func _add_dome(
	B: Dictionary,
	ctr: Vector3,
	rxz: float,
	ry: float,
	rings: int,
	segs: int,
	col_base: Color,
	col_apex: Color,
	rib_n: int = 8,
	rib_amp: float = 0.10,
	full_sphere: bool = false
) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var base := V.size()
	var phi_max := PI if full_sphere else (PI * 0.54)
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * phi_max
		var sp := sin(phi)
		var cp := cos(phi)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var th := u * TAU
			var rib := (1.0 + rib_amp * cos(th * float(rib_n)) * sp) if rib_n > 0 else 1.0
			var lp := Vector3(cos(th) * sp * rxz * rib, cp * ry, sin(th) * sp * rxz * rib)
			var nrm := Vector3(cos(th) * sp / maxf(rxz, 0.02), cp / maxf(ry, 0.02), sin(th) * sp / maxf(rxz, 0.02)).normalized()
			V.append(ctr + lp)
			N.append(nrm)
			UV0.append(Vector2(u * 2.0, v * 1.4))
			C.append(col_apex.lerp(col_base, v))
	var stride := segs + 1
	for ri2: int in rings:
		for si2: int in segs:
			var a := base + ri2 * stride + si2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, c, b, b, c, d])


static func _add_crossed_card(
	B: Dictionary,
	base_pos: Vector3,
	w: float,
	h: float,
	yaw: float,
	col_bot: Color,
	col_top: Color,
	tilt: float = 0.0
) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	for k: int in 2:
		var ang := yaw + float(k) * (PI * 0.5)
		var ex := Vector3(cos(ang), 0.0, sin(ang)) * (w * 0.5)
		var lean := Vector3(-sin(ang), 0.0, cos(ang)) * (h * tilt)
		var nrm := Vector3(-sin(ang), 0.35, cos(ang)).normalized()
		var b0 := V.size()
		V.append_array([
			base_pos - ex,
			base_pos + ex,
			base_pos - ex * 0.92 + Vector3(0.0, h, 0.0) + lean,
			base_pos + ex * 0.92 + Vector3(0.0, h, 0.0) + lean,
		])
		N.append_array([nrm, nrm, Vector3.UP, Vector3.UP])
		# Godot UV origin top-left: bottom = v=0.98, top = v=0.02 so upright crop & reed cards never invert!
		UV0.append_array([Vector2(0.02, 0.98), Vector2(0.98, 0.98), Vector2(0.02, 0.02), Vector2(0.98, 0.02)])
		C.append_array([col_bot, col_bot, col_top, col_top])
		IDX.append_array([b0, b0 + 2, b0 + 1, b0 + 1, b0 + 2, b0 + 3])


static func _add_cup_blossom(
	B: Dictionary,
	ctr: Vector3,
	petals: int,
	rad: float,
	cup_h: float,
	col_center: Color,
	col_petal: Color,
	yaw0: float = 0.0
) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	for pi: int in petals:
		var ang := yaw0 + (float(pi) / float(petals)) * TAU
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-sin(ang), 0.0, cos(ang)) * (rad * 0.34)
		var b0 := V.size()
		V.append_array([
			ctr,
			ctr + dir * (rad * 0.55) - side + Vector3(0.0, cup_h * 0.45, 0.0),
			ctr + dir * (rad * 0.55) + side + Vector3(0.0, cup_h * 0.45, 0.0),
			ctr + dir * rad + Vector3(0.0, cup_h, 0.0),
		])
		var nrm := (Vector3.UP * 0.8 + dir * 0.25).normalized()
		N.append_array([Vector3.UP, nrm, nrm, nrm])
		UV0.append_array([Vector2(0.5, 0.5), Vector2(0.2, 0.2), Vector2(0.8, 0.2), Vector2(0.5, 0.05)])
		C.append_array([col_center, col_petal, col_petal, col_petal.lightened(0.12)])
		IDX.append_array([b0, b0 + 1, b0 + 2, b0 + 1, b0 + 3, b0 + 2])


const RECT_9CELL_MID := Rect2(0.338, 0.338, 0.324, 0.324)
const RECT_3X2_BOT_MID := Rect2(0.340, 0.510, 0.320, 0.470)
const RECT_WHOLE_CARD := Rect2(0.0, 0.0, 1.0, 1.0)


static func _make_card_mat(
	folder: String,
	tex_fn: Callable,
	tint: Color,
	rough: float = 0.72,
	uv_rect: Rect2 = RECT_9CELL_MID
) -> StandardMaterial3D:
	var m := OhFauna.make_pbr(folder, tex_fn, tint, maxf(rough, 0.76), 0.0, Vector3.ONE, false)
	m.roughness_texture = null
	m.roughness = maxf(rough, 0.76)
	m.metallic_specular = 0.13
	m.uv1_scale = Vector3(uv_rect.size.x, uv_rect.size.y, 1.0)
	m.uv1_offset = Vector3(uv_rect.position.x, uv_rect.position.y, 0.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.32
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled = true
	m.backlight = Color(0.28, 0.28, 0.22)
	return m


static func build_all_prototypes(protos: Dictionary, repo_root: String, tex_cache: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var lib := repo_root + "/core/materials/library/"
	var tf := func(p: String, role: String) -> Texture2D:
		return RfGeo._tex(p, role, tex_cache)

	var mats := {
		"flesh_pipe": OhFauna.make_pbr(lib + "bark.flesh", tf, Color(0.54, 0.40, 0.34), 0.76, 0.0, Vector3(1.0, 2.0, 1.0), false),
		"wax_fleece": OhFauna.make_pbr(lib + "surface.fleece.machinewax", tf, Color(0.92, 0.80, 0.52), 0.64, 0.0, Vector3(1.5, 1.5, 1.5), false),
		"wax_amber": OhFauna.make_pbr(lib + "wax.machine", tf, Color(0.90, 0.62, 0.24), 0.34, 0.04, Vector3(1.2, 1.2, 1.2), false),
		"wax_candle": OhFauna.make_pbr(lib + "wax.candle", tf, Color(0.94, 0.82, 0.56), 0.38, 0.02, Vector3(1.0, 1.5, 1.0), false),
		"siphon_felt": OhFauna.make_pbr(lib + "ground.feltturf.siphon", tf, Color(0.56, 0.62, 0.34), 0.88, 0.0, Vector3(1.8, 1.8, 1.8), false),
		"iron_cable": OhFauna.make_pbr(lib + "organic.cable.ironsilica", tf, Color(0.46, 0.42, 0.38), 0.52, 0.24, Vector3(1.0, 2.5, 1.0), false),
		"pleat_bladder": OhFauna.make_pbr(lib + "organic.pleat.skin", tf, Color(0.76, 0.68, 0.48), 0.44, 0.04, Vector3(1.4, 1.4, 1.4), false),
		"comb_chitin": OhFauna.make_pbr(lib + "organic.comb.throat", tf, Color(0.72, 0.54, 0.38), 0.48, 0.06, Vector3(1.5, 1.5, 1.5), false),
		"bracket_shelf": OhFauna.make_pbr(lib + "organic.fungus.bracket", tf, Color(0.64, 0.50, 0.62), 0.72, 0.0, Vector3(1.4, 1.4, 1.4), false),
		"mineral_weep": OhFauna.make_pbr(lib + "mineral.curtain", tf, Color(0.76, 0.58, 0.42), 0.46, 0.08, Vector3(1.2, 1.8, 1.2), false),
		"brine_strom": OhFauna.make_pbr(lib + "ground.playa.red", tf, Color(0.88, 0.38, 0.24), 0.62, 0.04, Vector3(1.6, 1.6, 1.6), false),
		"selenite_cush": OhFauna.make_pbr(lib + "mineral.selenite", tf, Color(0.92, 0.86, 0.76), 0.26, 0.08, Vector3(1.8, 1.8, 1.8), false),
		"sulfur_crust": OhFauna.make_pbr(lib + "ground.sulfur.crust", tf, Color(0.92, 0.80, 0.24), 0.68, 0.02, Vector3(1.6, 1.6, 1.6), false),
		"waxy_tube": OhFauna.make_pbr(lib + "organic.tube.waxy", tf, Color(0.84, 0.74, 0.52), 0.42, 0.04, Vector3(1.0, 1.8, 1.0), false),
		"sponge_lace": OhFauna.make_pbr(lib + "organic.sponge", tf, Color(0.76, 0.74, 0.64), 0.82, 0.0, Vector3(1.8, 1.8, 1.8), false),
		"slab_cushion": OhFauna.make_pbr(lib + "surface.cushion", tf, Color(0.54, 0.60, 0.36), 0.84, 0.0, Vector3(2.0, 2.0, 2.0), false),
		"bark_poplar": OhFauna.make_pbr(lib + "bark.birch", tf, Color(0.86, 0.82, 0.74), 0.78, 0.0, Vector3(1.0, 2.4, 1.0), false),
		"foliage_orchard": OhFauna.make_pbr(lib + "foliage.tea.clipped", tf, Color(0.46, 0.64, 0.30), 0.80, 0.0, Vector3(2.2, 2.2, 2.2), false),
		# Alpha-scissored botanical cards (single-plant vs 3x2 vs 3x3 sprite-sheet cell mapping!)
		"card_treefern": _make_card_mat(lib + "card.treefern", tf, Color(0.72, 0.66, 0.42), 0.72, RECT_WHOLE_CARD),
		"card_beard": _make_card_mat(lib + "card.beard", tf, Color(0.68, 0.72, 0.56), 0.82),
		"card_glasscane": _make_card_mat(lib + "card.glasscane", tf, Color(0.84, 0.92, 0.88), 0.36),
		"card_wirebush": _make_card_mat(lib + "card.dwarfbirch", tf, Color(0.70, 0.62, 0.44), 0.76, RECT_3X2_BOT_MID),
		"card_braidreed": _make_card_mat(lib + "card.reed", tf, Color(0.76, 0.72, 0.46), 0.64),
		"card_grain": _make_card_mat(lib + "card.crop.grainhead", tf, Color(0.94, 0.82, 0.44), 0.74),
		"card_bean": _make_card_mat(lib + "card.crop.bean", tf, Color(0.56, 0.76, 0.38), 0.74),
		"card_flax": _make_card_mat(lib + "card.crop.flax", tf, Color(0.62, 0.78, 0.52), 0.72),
		"card_saffron": _make_card_mat(lib + "card.crop.saffron", tf, Color(0.74, 0.58, 0.86), 0.68),
		"card_woad": _make_card_mat(lib + "card.crop.woad", tf, Color(0.76, 0.80, 0.36), 0.72),
	}

	for st_i: int in STAGES.size():
		var st_nm: String = STAGES[st_i]
		protos["woolly_siphon:" + st_nm] = _build_woolly_siphon(st_i, mats)
		protos["cable_anchor_rosette:" + st_nm] = _build_cable_anchor_rosette(st_i, mats)
		protos["cable_epiphyte_cluster:" + st_nm] = _build_cable_epiphyte_cluster(st_i, mats)
		protos["slot_shade_drape:" + st_nm] = _build_slot_shade_drape(st_i, mats)
		protos["brine_stromatolite:" + st_nm] = _build_brine_stromatolite(st_i, mats)
		protos["fumarole_broodcone:" + st_nm] = _build_fumarole_broodcone(st_i, mats)
		protos["wax_cistern_bellows:" + st_nm] = _build_wax_cistern_bellows(st_i, mats)
		protos["frost_wax_wirebush:" + st_nm] = _build_frost_wax_wirebush(st_i, mats)
		protos["slab_sturzstrom_xeno:" + st_nm] = _build_slab_sturzstrom_xeno(st_i, mats)

		protos["yuni_crop_grain:" + st_nm] = _build_yuni_crop_grain(st_i, mats)
		protos["yuni_crop_flax_woad:" + st_nm] = _build_yuni_crop_flax_woad(st_i, mats)
		protos["yuni_crop_saffron_yam:" + st_nm] = _build_yuni_crop_saffron_yam(st_i, mats)
		protos["yuni_crop_helix_bean:" + st_nm] = _build_yuni_crop_helix_bean(st_i, mats)
		protos["yuni_homestead_tree:" + st_nm] = _build_yuni_homestead_tree(st_i, mats)

	if allow_lplant:
		var lp_tb := KLPlantSwap.wanted("tb")
		if not lp_tb.is_empty():
			KLPlantSwap.swap_stage_meshes(protos, lp_tb, "tb", 7)
	return mats


static func _build_woolly_siphon(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Woolly Siphon (*Siphonostoma velosum*): 1.3 m steaming vent bud -> 28 m twin-flue machine-wax chimney tree!
	var am := ArrayMesh.new()
	var B_pipe := _new_buf()
	var B_fleece := _new_buf()
	var B_plume := _new_buf()

	var heights := [1.35, 5.2, 11.8, 21.5, 27.8]
	var base_rads := [0.28, 0.46, 0.72, 1.08, 1.38]
	var sleeve_counts := [1, 3, 5, 7, 9]
	var H: float = heights[st_i]
	var rb: float = base_rads[st_i]

	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for k: int in 9:
		var t := float(k) / 8.0
		var sway_x := 0.28 * sin(t * 2.3) * (float(st_i) * 0.35)
		var sway_z := 0.18 * cos(t * 1.9) * (float(st_i) * 0.28)
		var r_here := rb * (1.0 + 0.82 * TbTerrain.sm01(0.20, 0.0, t) + 0.46 * TbTerrain.sm01(0.80, 1.0, t))
		pts.append(Vector3(sway_x, t * H - 0.25, sway_z))
		rads.append(r_here)
	_add_tube(B_pipe, pts, rads, 12, Color(0.76, 0.64, 0.56), Color(0.96, 0.84, 0.68), 7, 0.12, true)

	# Veteran twin secondary steam-bell flue!
	if st_i == 4:
		var pts2: Array[Vector3] = []
		var rads2: Array[float] = []
		for k2: int in 6:
			var t2 := float(k2) / 5.0
			pts2.append(Vector3(rb * 0.75 + t2 * 1.45, H * (0.34 + 0.44 * t2), -0.35 * t2))
			rads2.append(rb * 0.52 * (1.0 + 0.38 * TbTerrain.sm01(0.72, 1.0, t2)))
		_add_tube(B_pipe, pts2, rads2, 10, Color(0.78, 0.66, 0.58), Color(0.96, 0.84, 0.68), 6, 0.10, true)

	# Stacked 15 cm pleated hydrocarbon machine-wax fleece pelts (`spfleece`)
	var n_sl: int = sleeve_counts[st_i]
	for si: int in n_sl:
		var ts := lerpf(0.14, 0.78, float(si) / float(maxi(1, n_sl - 1))) if n_sl > 1 else 0.38
		var idx_f := clampf(ts * 8.0, 0.0, 7.999)
		var i0 := int(floor(idx_f))
		var p_c: Vector3 = (pts[i0] as Vector3).lerp(pts[mini(i0 + 1, 8)] as Vector3, idx_f - float(i0))
		var r_sl := rb * 1.32 * (1.0 + 0.20 * sin(float(si) * 1.7))
		var h_sl := (H * 0.68 / float(maxi(2, n_sl))) * 0.72
		_add_dome(B_fleece, p_c, r_sl, h_sl, 7, 14, Color(0.86, 0.72, 0.44), Color(1.0, 0.92, 0.68), 14, 0.11, true)

	# Canonical hanging shaggy hydrocarbon machine-wax fleece fringes (`spfringe`, amber-ochre `0xd8a85a`, 0 green Earth ferns!)
	if st_i >= 1:
		var top_c: Vector3 = pts[8]
		var n_fr := 4 + st_i * 2
		for fi: int in n_fr:
			var ang := (float(fi) / float(n_fr)) * TAU
			var rim_p := top_c + Vector3(cos(ang) * rb * 1.16, -rb * 1.35, sin(ang) * rb * 1.16)
			_add_crossed_card(B_plume, rim_p, rb * 0.92, rb * 1.55, ang, Color(0.74, 0.52, 0.24), Color(0.92, 0.72, 0.40), 0.12)
		if st_i >= 3:
			var mid_c: Vector3 = pts[5]
			for fi2: int in n_fr:
				var ang2 := (float(fi2) / float(n_fr)) * TAU + 0.35
				var sl_p := mid_c + Vector3(cos(ang2) * rb * 1.24, -rb * 1.10, sin(ang2) * rb * 1.24)
				_add_crossed_card(B_plume, sl_p, rb * 0.84, rb * 1.25, ang2, Color(0.70, 0.48, 0.22), Color(0.88, 0.68, 0.36), 0.08)

	_buf_to_surface(am, B_pipe, mats["flesh_pipe"])
	_buf_to_surface(am, B_fleece, mats["wax_fleece"])
	_buf_to_surface(am, B_plume, mats["card_beard"])
	return am


static func _build_cable_anchor_rosette(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Cable-Spinner Holdfast (`anchorclaw` + `winchknot` + `balloonspore` H2 pioneer shoots).
	var am := ArrayMesh.new()
	var B_cord := _new_buf()
	var B_blad := _new_buf()
	var sc: float = float([0.34, 0.56, 0.80, 1.05, 1.38][st_i])
	# Oxalic basalt-etching rosette disc + radial root claws
	_add_dome(B_cord, Vector3(0.0, -0.05, 0.0), 0.82 * sc, 0.32 * sc, 6, 12, Color(0.56, 0.48, 0.42), Color(0.76, 0.68, 0.58), 9, 0.18, false)
	var n_claws := 3 + st_i
	for ci: int in n_claws:
		var ang := (float(ci) / float(n_claws)) * TAU
		var p0 := Vector3(cos(ang) * 0.35 * sc, 0.14 * sc, sin(ang) * 0.35 * sc)
		var p1 := Vector3(cos(ang) * 0.95 * sc, 0.04 * sc, sin(ang) * 0.95 * sc)
		var p2 := Vector3(cos(ang) * 1.35 * sc, -0.14 * sc, sin(ang) * 1.35 * sc)
		_add_tube(B_cord, [p0, p1, p2], [0.14 * sc, 0.09 * sc, 0.03 * sc], 6, Color(0.62, 0.54, 0.48), Color(0.42, 0.38, 0.34))

	# Spirally ribbed winch-knot callus & tethered H2 pioneer aerostat bladders!
	var n_shoots := clampi(st_i + 1, 1, 4)
	for si: int in n_shoots:
		var ang_s := float(si) * 1.65 + 0.4
		var h_sh := (0.95 + 0.55 * float(si % 2)) * sc * (0.7 + 0.25 * float(st_i))
		var tip := Vector3(cos(ang_s) * 0.48 * sc, h_sh, sin(ang_s) * 0.48 * sc)
		_add_tube(B_cord, [Vector3(0.0, 0.18 * sc, 0.0), tip * 0.55 + Vector3(0.0, 0.2 * sc, 0.0), tip], [0.16 * sc, 0.06 * sc, 0.035 * sc], 7, Color(0.58, 0.54, 0.50), Color(0.82, 0.78, 0.70), 5, 0.14)
		var bl_r := (0.22 + 0.07 * float(st_i)) * (0.85 + 0.15 * float(si % 2))
		_add_dome(B_blad, tip + Vector3(0.0, bl_r * 0.85, 0.0), bl_r, bl_r * 1.28, 8, 12, Color(0.46, 0.78, 0.72), Color(0.92, 0.74, 0.42), 10, 0.12, true)

	_buf_to_surface(am, B_cord, mats["iron_cable"])
	_buf_to_surface(am, B_blad, mats["pleat_bladder"])
	return am


static func _build_cable_epiphyte_cluster(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage `dewcomb` + `gallbladder` + `beardmoss` rim & cable epiphyte cluster.
	var am := ArrayMesh.new()
	var B_comb := _new_buf()
	var B_gall := _new_buf()
	var B_beard := _new_buf()
	var sc: float = float([0.32, 0.54, 0.78, 1.02, 1.34][st_i])
	var n_fans := 2 + st_i
	for fi: int in n_fans:
		var ang := (float(fi) / float(n_fans)) * TAU + 0.25
		var dir := Vector3(cos(ang), 0.0, sin(ang))
		# Paired chitinous mist-catching comb ribs
		for ti: int in range(3 + st_i):
			var u := float(ti) / float(2 + st_i)
			var base_p := dir * (0.12 + 0.42 * u) * sc
			var top_p := base_p + dir * (0.18 * sc) + Vector3(0.0, (0.48 + 0.36 * sin(u * PI)) * sc, 0.0)
			_add_tube(B_comb, [base_p - Vector3(0.0, 0.08, 0.0), top_p], [0.055 * sc, 0.016 * sc], 5, Color(0.76, 0.56, 0.38), Color(0.96, 0.84, 0.62))
	_add_dome(B_gall, Vector3(0.0, 0.20 * sc, 0.0), 0.34 * sc, 0.42 * sc, 7, 12, Color(0.84, 0.44, 0.18), Color(0.98, 0.72, 0.30), 8, 0.10, true)
	if st_i >= 1:
		_add_crossed_card(B_beard, Vector3(0.0, -0.05, 0.0), 0.95 * sc, 1.15 * sc, 0.3, Color(0.72, 0.76, 0.58), Color(0.88, 0.90, 0.74))
	_buf_to_surface(am, B_comb, mats["comb_chitin"])
	_buf_to_surface(am, B_gall, mats["wax_amber"])
	_buf_to_surface(am, B_beard, mats["card_beard"])
	return am


static func _build_slot_shade_drape(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Slot-Wall & Void Shade Guild (`slotshelf` tiered violet-ochre brackets, `cryptcup` funnels & `weepcurtain`).
	var am := ArrayMesh.new()
	var B_sh := _new_buf()
	var B_wp := _new_buf()
	var sc: float = float([0.35, 0.56, 0.80, 1.04, 1.36][st_i])
	var n_tiers := 2 + st_i
	for ti: int in n_tiers:
		var ang := float(ti) * 1.45
		var off := Vector3(cos(ang) * 0.26 * sc, float(ti) * 0.20 * sc, sin(ang) * 0.26 * sc)
		_add_dome(B_sh, off, (0.48 - 0.04 * float(ti)) * sc, 0.14 * sc, 5, 12, Color(0.52, 0.36, 0.58), Color(0.86, 0.74, 0.58), 10, 0.12, false)
	# Pale-violet bone-rimmed funnel crypt-cups
	for ci: int in range(1 + st_i / 2):
		var c_pos := Vector3((float(ci) - 0.5) * 0.52 * sc, 0.0, 0.28 * sc)
		_add_cup_blossom(B_sh, c_pos, 7, 0.34 * sc, 0.28 * sc, Color(0.46, 0.34, 0.54), Color(0.88, 0.84, 0.90), float(ci))
	# Mineral opal-iron stalactitic weep columns
	if st_i >= 1:
		for wi: int in range(2 + st_i):
			var wa := float(wi) * 1.9
			var wp := Vector3(cos(wa) * 0.38 * sc, 0.0, sin(wa) * 0.38 * sc)
			_add_tube(B_wp, [wp - Vector3(0.0, 0.1, 0.0), wp + Vector3(0.0, (0.45 + 0.18 * float(wi % 2)) * sc, 0.0)], [0.09 * sc, 0.025 * sc], 6, Color(0.74, 0.46, 0.26), Color(0.92, 0.86, 0.76), 5, 0.15)
	_buf_to_surface(am, B_sh, mats["bracket_shelf"])
	_buf_to_surface(am, B_wp, mats["mineral_weep"])
	return am


static func _build_brine_stromatolite(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage White Loom Hypersaline Guild (`brinemat` carmine/saffron stromatolite table + `glassreed` + `bladderwart`).
	var am := ArrayMesh.new()
	var B_mat := _new_buf()
	var B_cryst := _new_buf()
	var B_reed := _new_buf()
	var sc: float = float([0.34, 0.56, 0.80, 1.06, 1.42][st_i])
	var n_lobes := 2 + st_i
	for li: int in n_lobes:
		var ang := (float(li) / float(n_lobes)) * TAU
		var d := (0.0 if li == 0 else 0.52) * sc
		var c_in := Color(0.94, 0.30, 0.20) if (li % 2 == 0) else Color(0.96, 0.66, 0.18)
		_add_dome(B_mat, Vector3(cos(ang) * d, -0.04, sin(ang) * d), (0.68 - 0.06 * float(li % 3)) * sc, 0.24 * sc, 6, 14, Color(0.68, 0.20, 0.16), c_in, 12, 0.14, false)
	# Rose-amber gypsum dew-bladders & frosted mirabilite cushions
	for bi: int in range(1 + st_i):
		var ba := float(bi) * 2.1 + 0.6
		_add_dome(B_cryst, Vector3(cos(ba) * 0.62 * sc, 0.08 * sc, sin(ba) * 0.62 * sc), 0.20 * sc, 0.24 * sc, 6, 10, Color(0.90, 0.78, 0.72), Color(0.98, 0.90, 0.86), 7, 0.08, true)
	# Translucent silica-halite glass-reeds
	if st_i >= 1:
		_add_crossed_card(B_reed, Vector3(0.12 * sc, 0.04, -0.08 * sc), 0.82 * sc, (0.72 + 0.16 * float(st_i)) * sc, 0.5, Color(0.76, 0.86, 0.82), Color(0.96, 1.0, 0.98))
	_buf_to_surface(am, B_mat, mats["brine_strom"])
	_buf_to_surface(am, B_cryst, mats["selenite_cush"])
	_buf_to_surface(am, B_reed, mats["card_glasscane"])
	return am


static func _build_fumarole_broodcone(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Mount Caelum & Gjar Fumarole Guild (`broodcone` sulfur-lipped nursery chimneys + `silicacrust`).
	var am := ArrayMesh.new()
	var B_cone := _new_buf()
	var B_sulf := _new_buf()
	var sc: float = float([0.32, 0.54, 0.78, 1.04, 1.36][st_i])
	_add_dome(B_sulf, Vector3(0.0, -0.05, 0.0), 0.92 * sc, 0.18 * sc, 5, 12, Color(0.84, 0.82, 0.76), Color(0.96, 0.88, 0.30), 10, 0.12, false)
	var n_ch := 1 + (st_i + 1) / 2
	for ci: int in n_ch:
		var ang := float(ci) * 2.2
		var off := Vector3(cos(ang), 0.0, sin(ang)) * (0.0 if ci == 0 else 0.38 * sc)
		var hc := (0.68 + 0.24 * float(st_i) - 0.16 * float(ci)) * sc
		var rc := (0.24 - 0.03 * float(ci)) * sc
		_add_tube(B_cone, [off - Vector3(0.0, 0.1, 0.0), off + Vector3(0.0, hc * 0.55, 0.0), off + Vector3(0.0, hc, 0.0)], [rc * 1.35, rc * 0.92, rc * 1.12], 9, Color(0.46, 0.38, 0.34), Color(0.96, 0.86, 0.26), 7, 0.14, true)
	_buf_to_surface(am, B_cone, mats["flesh_pipe"])
	_buf_to_surface(am, B_sulf, mats["sulfur_crust"])
	return am


static func _build_wax_cistern_bellows(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Siphon Maar Floor Guild (`waxpot` amber condensate urn + `bellowsroot` CO2 pump + `chimneyspore` candle).
	var am := ArrayMesh.new()
	var B_urn := _new_buf()
	var B_bel := _new_buf()
	var B_cnd := _new_buf()
	var sc: float = float([0.34, 0.56, 0.80, 1.04, 1.36][st_i])
	# Fluted amber wax-pot condensate urn (`Ceramphora guttata`)
	var h_u := 0.78 * sc
	_add_tube(B_urn, [Vector3(0.0, -0.08, 0.0), Vector3(0.0, h_u * 0.38, 0.0), Vector3(0.0, h_u * 0.76, 0.0), Vector3(0.0, h_u, 0.0)], [0.28 * sc, 0.44 * sc, 0.32 * sc, 0.46 * sc], 11, Color(0.74, 0.46, 0.18), Color(0.98, 0.78, 0.38), 9, 0.11, true)
	# Pleated pneumatic bellows-root bladders (`Pneumatorhiza follis`)
	var n_bl := 1 + (st_i + 1) / 2
	for bi: int in n_bl:
		var ba := float(bi) * 2.15 + 0.5
		var bp := Vector3(cos(ba) * 0.56 * sc, 0.14 * sc, sin(ba) * 0.56 * sc)
		_add_dome(B_bel, bp, 0.30 * sc, 0.26 * sc, 7, 12, Color(0.64, 0.54, 0.40), Color(0.86, 0.72, 0.48), 10, 0.15, true)
	# Tall hollow wax spore-candles (`Ceratubea procera`) on sapling..veteran
	if st_i >= 1:
		for ki: int in range(1 + st_i / 2):
			var ka := float(ki) * 2.6 + 1.8
			var kp := Vector3(cos(ka) * 0.46 * sc, -0.05, sin(ka) * 0.46 * sc)
			var kh := (0.95 + 0.22 * float(st_i)) * sc
			_add_tube(B_cnd, [kp, kp + Vector3(0.02, kh, 0.0)], [0.085 * sc, 0.055 * sc], 8, Color(0.84, 0.70, 0.42), Color(0.98, 0.92, 0.68), 0, 0.0, true)
	_buf_to_surface(am, B_urn, mats["wax_amber"])
	_buf_to_surface(am, B_bel, mats["pleat_bladder"])
	_buf_to_surface(am, B_cnd, mats["wax_candle"])
	return am


static func _build_frost_wax_wirebush(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Subpolar Scarp/Arete & Polynya Guild (`frostsiphon` wax dome + `rimefeatherbush` + `braidstraw`).
	var am := ArrayMesh.new()
	var B_dome := _new_buf()
	var B_bush := _new_buf()
	var B_straw := _new_buf()
	var sc: float = float([0.35, 0.56, 0.78, 1.02, 1.30][st_i])
	_add_dome(B_dome, Vector3(0.0, -0.04, 0.0), 0.46 * sc, 0.34 * sc, 7, 12, Color(0.74, 0.66, 0.48), Color(0.96, 0.90, 0.74), 12, 0.10, false)
	_add_crossed_card(B_bush, Vector3(0.14 * sc, -0.02, 0.08 * sc), 0.88 * sc, 0.66 * sc, 0.4, Color(0.64, 0.56, 0.40), Color(0.90, 0.86, 0.72))
	if st_i >= 2:
		_add_crossed_card(B_straw, Vector3(-0.18 * sc, -0.02, -0.10 * sc), 0.74 * sc, 0.96 * sc, 1.2, Color(0.72, 0.68, 0.42), Color(0.94, 0.88, 0.62))
	_buf_to_surface(am, B_dome, mats["wax_fleece"])
	_buf_to_surface(am, B_bush, mats["card_wirebush"])
	_buf_to_surface(am, B_straw, mats["card_braidreed"])
	return am


static func _build_slab_sturzstrom_xeno(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Slabfields Guild (`tiltcush` terraced wind-planed cushion + `dusttube` CO2 chimney + `voidlung` + `scarspore`).
	var am := ArrayMesh.new()
	var B_cush := _new_buf()
	var B_tube := _new_buf()
	var B_lung := _new_buf()
	var sc: float = float([0.34, 0.56, 0.80, 1.04, 1.34][st_i])
	# Wind-planed terraced tilted-slab cushion + bright sulfur-ochre scar-spore satellites
	_add_dome(B_cush, Vector3(0.0, -0.05, 0.0), 0.66 * sc, 0.26 * sc, 6, 14, Color(0.46, 0.52, 0.30), Color(0.72, 0.76, 0.42), 10, 0.10, false)
	_add_dome(B_cush, Vector3(0.48 * sc, -0.04, 0.24 * sc), 0.26 * sc, 0.16 * sc, 5, 10, Color(0.78, 0.62, 0.16), Color(0.96, 0.84, 0.24), 8, 0.08, false)
	# Mineral-crusted sub-apron CO2 breather dust-chimneys (`sldusttube`)
	var n_tb := 1 + st_i / 2
	for ti: int in n_tb:
		var ta := float(ti) * 2.4 + 0.9
		var tp := Vector3(cos(ta) * 0.34 * sc, -0.04, sin(ta) * 0.34 * sc)
		var th := (0.46 + 0.14 * float(st_i)) * sc
		_add_tube(B_tube, [tp, tp + Vector3(0.0, th, 0.0)], [0.11 * sc, 0.065 * sc], 8, Color(0.58, 0.54, 0.48), Color(0.84, 0.78, 0.66), 6, 0.12, true)
	# Grey-violet pleated void-lung / bronze-olive CO2 bell bladder
	if st_i >= 1:
		_add_dome(B_lung, Vector3(-0.36 * sc, 0.12 * sc, 0.22 * sc), 0.24 * sc, 0.28 * sc, 7, 10, Color(0.54, 0.48, 0.60), Color(0.76, 0.70, 0.82), 9, 0.14, true)
	_buf_to_surface(am, B_cush, mats["slab_cushion"])
	_buf_to_surface(am, B_tube, mats["sponge_lace"])
	_buf_to_surface(am, B_lung, mats["pleat_bladder"])
	return am


# ==============================================================================
# INTRODUCED YUNI HOMESTEAD CROPS & WINDBREAK/ORCHARD TREES (ALL IN 5 STAGES!)
# ==============================================================================

static func _build_yuni_crop_grain(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Terraced Yuni Frostoat & Emmer (`seedling` emerald shoots -> `veteran` heavy golden harvest sheaves!).
	var am := ArrayMesh.new()
	var B_card := _new_buf()
	var B_culm := _new_buf()
	var hs := [0.24, 0.48, 0.76, 1.04, 1.18]
	var ws := [0.34, 0.54, 0.74, 0.92, 1.06]
	var cols_bot := [Color(0.32, 0.64, 0.24), Color(0.38, 0.68, 0.26), Color(0.54, 0.72, 0.30), Color(0.78, 0.68, 0.32), Color(0.84, 0.68, 0.28)]
	var cols_top := [Color(0.46, 0.78, 0.34), Color(0.56, 0.82, 0.36), Color(0.78, 0.86, 0.42), Color(0.98, 0.88, 0.46), Color(1.0, 0.84, 0.38)]
	var h: float = hs[st_i]
	var w: float = ws[st_i]
	for ci: int in 3:
		var ang := float(ci) * 1.05
		var off := Vector3(cos(ang), 0.0, sin(ang)) * (0.18 * w if ci > 0 else 0.0)
		_add_crossed_card(B_card, off, w, h, ang * 0.7, cols_bot[st_i], cols_top[st_i], 0.08 if st_i < 4 else 0.18)
	# 3D golden grainheads on juvenile..veteran for crisp silhouette depth!
	if st_i >= 2:
		for si: int in range(3 + st_i):
			var sa := float(si) * 1.37
			var sp := Vector3(cos(sa) * 0.22 * w, 0.0, sin(sa) * 0.22 * w)
			var lean := Vector3(cos(sa), 0.0, sin(sa)) * (0.14 * float(st_i - 1))
			_add_tube(B_culm, [sp, sp + Vector3(0.0, h * 0.72, 0.0) + lean * 0.4, sp + Vector3(0.0, h * 0.98, 0.0) + lean], [0.018, 0.022, 0.036], 5, cols_bot[st_i], cols_top[st_i])
	_buf_to_surface(am, B_card, mats["card_grain"])
	_buf_to_surface(am, B_culm, mats["waxy_tube"])
	return am


static func _build_yuni_crop_flax_woad(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Yuni Spinning Flax (sky-blue blossoms) & Dye Woad (golden-yellow panicles).
	var am := ArrayMesh.new()
	var B_flax := _new_buf()
	var B_woad := _new_buf()
	var B_blm := _new_buf()
	var hs := [0.22, 0.44, 0.68, 0.92, 1.04]
	var h: float = hs[st_i]
	_add_crossed_card(B_flax, Vector3(-0.18, 0.0, 0.0), 0.62, h, 0.35, Color(0.36, 0.64, 0.32), Color(0.58, 0.84, 0.56))
	_add_crossed_card(B_woad, Vector3(0.18, 0.0, 0.06), 0.64, h * 1.05, 1.15, Color(0.38, 0.62, 0.26), Color(0.92, 0.86, 0.28))
	if st_i >= 2:
		# 3D sky-blue flax flowers & bright golden woad florets!
		for fi: int in range(2 + st_i):
			var fp := Vector3(-0.18 + 0.14 * cos(float(fi) * 2.1), h * (0.78 + 0.05 * float(fi % 3)), 0.14 * sin(float(fi) * 2.1))
			_add_cup_blossom(B_blm, fp, 5, 0.085, 0.04, Color(0.96, 0.90, 0.32), Color(0.36, 0.68, 0.98), float(fi))
			var wp := Vector3(0.18 + 0.15 * cos(float(fi) * 1.7), h * (0.82 + 0.05 * float(fi % 2)), 0.06 + 0.15 * sin(float(fi) * 1.7))
			_add_cup_blossom(B_blm, wp, 4, 0.075, 0.035, Color(0.86, 0.56, 0.10), Color(0.98, 0.88, 0.18), float(fi) + 0.8)
	_buf_to_surface(am, B_flax, mats["card_flax"])
	_buf_to_surface(am, B_woad, mats["card_woad"])
	_buf_to_surface(am, B_blm, mats["foliage_orchard"])
	return am


static func _build_yuni_crop_saffron_yam(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Saffron Crocus & Maar-Yam Raised Bed (`card.crop.saffron` + 3D violet saffron cups & crimson stigmas + tuber mound!).
	var am := ArrayMesh.new()
	var B_mound := _new_buf()
	var B_card := _new_buf()
	var sc: float = float([0.42, 0.62, 0.82, 1.02, 1.22][st_i])
	# Heart-leaved maar-yam ridge foliage mound
	_add_dome(B_mound, Vector3(0.0, -0.04, 0.0), 0.52 * sc, 0.18 * sc, 5, 10, Color(0.26, 0.44, 0.20), Color(0.42, 0.66, 0.28), 7, 0.10, false)
	_add_crossed_card(B_card, Vector3(0.0, 0.02, 0.0), 0.54 * sc, 0.34 * sc, 0.6, Color(0.46, 0.64, 0.36), Color(0.86, 0.68, 0.96))
	if st_i >= 1:
		var n_cr := 2 + st_i
		for ci: int in n_cr:
			var ca := (float(ci) / float(n_cr)) * TAU + 0.3
			var cp := Vector3(cos(ca) * 0.28 * sc, 0.14 * sc, sin(ca) * 0.28 * sc)
			_add_cup_blossom(B_mound, cp, 6, 0.11 * sc, 0.09 * sc, Color(0.94, 0.16, 0.12), Color(0.66, 0.34, 0.92), ca)
	_buf_to_surface(am, B_mound, mats["foliage_orchard"])
	_buf_to_surface(am, B_card, mats["card_saffron"])
	return am


static func _build_yuni_crop_helix_bean(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Trellised Yuni Helix-Bean Tripod (3 lashed poles + climbing spiral vine cards!).
	var am := ArrayMesh.new()
	var B_pole := _new_buf()
	var B_vine := _new_buf()
	var pole_h: float = float([0.65, 1.05, 1.35, 1.58, 1.68][st_i])
	var vine_h: float = float([0.22, 0.56, 0.98, 1.42, 1.58][st_i])
	var apex := Vector3(0.0, pole_h, 0.0)
	for pi: int in 3:
		var pa := (float(pi) / 3.0) * TAU
		var foot := Vector3(cos(pa) * 0.38, -0.06, sin(pa) * 0.38)
		_add_tube(B_pole, [foot, apex + Vector3(cos(pa) * 0.05, 0.08, sin(pa) * 0.05)], [0.026, 0.018], 5, Color(0.58, 0.46, 0.32), Color(0.72, 0.60, 0.42))
	_add_crossed_card(B_vine, Vector3(0.0, 0.02, 0.0), 0.72, vine_h, 0.45, Color(0.34, 0.58, 0.24), Color(0.64, 0.84, 0.42) if st_i < 3 else Color(0.82, 0.78, 0.44))
	_buf_to_surface(am, B_pole, mats["bark_poplar"])
	_buf_to_surface(am, B_vine, mats["card_bean"])
	return am


static func _build_yuni_homestead_tree(st_i: int, mats: Dictionary) -> ArrayMesh:
	## 5-Stage Introduced Yuni Apricot, Olive & Willow Homestead Windbreak Tree (`seedling` 1.1 m -> `veteran` 11.5 m!).
	## Uses multi-tiered alpha-scissored botanical leaf-spray fans (never solid glossy spheres!) for organic lacy crowns.
	var am := ArrayMesh.new()
	var B_wood := _new_buf()
	var B_leaf := _new_buf()
	var hs := [1.15, 2.5, 4.6, 7.6, 10.6]
	var rs := [0.04, 0.085, 0.15, 0.24, 0.34]
	var H: float = hs[st_i]
	var rb: float = rs[st_i]

	_add_tube(B_wood, [Vector3(0.0, -0.18, 0.0), Vector3(0.05, H * 0.38, -0.03), Vector3(-0.04, H * 0.72, 0.04)], [rb * 1.25, rb * 0.78, rb * 0.24], 8, Color(0.62, 0.56, 0.48), Color(0.78, 0.74, 0.66))

	var n_boughs := 3 + st_i * 2
	for bi: int in n_boughs:
		var t_y := lerpf(0.36, 0.84, float(bi) / float(maxi(1, n_boughs - 1)))
		var ang := float(bi) * 2.399
		var reach := H * (0.20 + 0.16 * sin(t_y * PI))
		var p0 := Vector3(0.0, H * t_y, 0.0)
		var p1 := p0 + Vector3(cos(ang) * reach, reach * 0.42, sin(ang) * reach)
		_add_tube(B_wood, [p0, (p0 + p1) * 0.5 + Vector3(0.0, reach * 0.10, 0.0), p1], [rb * 0.44, rb * 0.24, rb * 0.09], 5, Color(0.66, 0.60, 0.52), Color(0.76, 0.70, 0.62))
		# Lacy multi-angle botanical leaf-spray clusters at each bough tip & mid-bough!
		var c_bot := Color(0.38, 0.52, 0.28)
		var c_top := Color(0.84, 0.76, 0.42) if (st_i >= 3 and bi % 3 == 0) else Color(0.62, 0.76, 0.42)
		var sp_w := reach * 1.05 + 0.55
		var sp_h := reach * 0.82 + 0.48
		_add_crossed_card(B_leaf, p1 - Vector3(0.0, sp_h * 0.35, 0.0), sp_w, sp_h, ang + 0.35, c_bot, c_top, 0.18)
		_add_crossed_card(B_leaf, p0.lerp(p1, 0.62) - Vector3(0.0, sp_h * 0.25, 0.0), sp_w * 0.82, sp_h * 0.78, ang + 1.15, c_bot, c_top, -0.14)
	# Apical lacy leaf crown
	var top_w := H * 0.30 + 0.52
	var top_h := H * 0.26 + 0.48
	_add_crossed_card(B_leaf, Vector3(0.0, H * 0.68, 0.0), top_w, top_h, 0.5, Color(0.40, 0.56, 0.30), Color(0.72, 0.82, 0.46), 0.10)

	_buf_to_surface(am, B_wood, mats["bark_poplar"])
	_buf_to_surface(am, B_leaf, mats["card_wirebush"])
	return am
