extends RefCounted
## OIDONG & HIGH RIFT COHESIVE 5-STAGE (`seedling`..`veteran`) 1K-PBR FLORA (`godot/oidong_highrift/oh_flora.gd`).
##
## Builds and dresses 5-stage (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) architectural trees,
## hydrothermal opal canes, cold-hearth spindles, floating giant lotuses, glass-bract snow lotuses, and
## geyserite/poppy understory uniting the Shangri-La lake valley of Oidong with the elevated axial High Rift.
##
## Visual Quality Invariants:
##   - Zero solid octagonal `_add_dome_pad` canopy blobs on trees: all tree & bamboo crowns use multi-card
##     3D pitched bough rosettes (`_add_bough_rosette`) binding authentic 1K alpha-scissored botanical cards
##     (`card.larch`, `card.spruce`, `card.blossom.cherry`, `card.bamboo.leaf`, `card.crop.plume`).
##   - Zero shiny plastic foliage: botanical cards clear `roughness_texture = null` and enforce matte
##     botanical roughness (`0.78..0.86`) with `metallic_specular = 0.13`.

const KRand := preload("res://tests/rand/krand.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_SCALE := {
	"seedling": 0.24,
	"sapling": 0.46,
	"juvenile": 0.72,
	"mature": 1.00,
	"veteran": 1.32,
}

const WOODY_SPECIES := [
	"rift_larch",
	"shangri_cherry",
	"jade_bamboo",
	"temple_cedar",
	"opal_cane",
	"cold_hearth_spindle",
]

const UNDERSTORY_SPECIES := [
	"giant_lotus_cluster",
	"snow_lotus_rosette",
	"geyserite_beadcap",
	"himalayan_blue_poppy",
]

const CELL_FULL := Rect2(0.03, 0.03, 0.94, 0.94)
const LARCH_GOLD_CELLS := [
	Rect2(0.015, 0.672, 0.305, 0.315),
	Rect2(0.342, 0.672, 0.316, 0.315),
	Rect2(0.675, 0.672, 0.310, 0.315),
]
const LARCH_GREEN_CELL := Rect2(0.342, 0.340, 0.316, 0.318)
const SPRUCE_CELLS := [
	Rect2(0.342, 0.012, 0.316, 0.315),
	Rect2(0.342, 0.340, 0.316, 0.318),
]
const PLUME_CELLS := [
	Rect2(0.342, 0.012, 0.316, 0.316),
	Rect2(0.342, 0.340, 0.316, 0.318),
	Rect2(0.342, 0.672, 0.316, 0.316),
]
const FIN_CELL := Rect2(0.342, 0.340, 0.316, 0.318)


static func _add_limb(B: Dictionary, pts: Array, rads: Array, sides: int, col: Color) -> void:
	if pts.size() < 2 or pts.size() != rads.size():
		return
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var acc := 0.0
	for ri: int in range(pts.size()):
		var p: Vector3 = pts[ri]
		if ri > 0:
			acc += p.distance_to(pts[ri - 1])
		var tan_v: Vector3 = ((pts[mini(ri + 1, pts.size() - 1)] as Vector3) - (pts[maxi(ri - 1, 0)] as Vector3)).normalized()
		if tan_v.length_squared() < 0.05:
			tan_v = Vector3.UP
		var ref := Vector3.FORWARD if absf(tan_v.y) > 0.92 else Vector3.UP
		var ex := tan_v.cross(ref).normalized()
		var ez := tan_v.cross(ex).normalized()
		var rad := float(rads[ri])
		for si: int in range(sides + 1):
			var u := float(si) / float(sides)
			var ang := u * TAU
			var nrm := ex * cos(ang) + ez * sin(ang)
			V.append(p + nrm * rad)
			N.append(nrm)
			UV0.append(Vector2(u * 1.4, acc * 0.45))
			C.append(col)
	var stride := sides + 1
	for ri2: int in range(pts.size() - 1):
		for si2: int in range(sides):
			var i0 := base + ri2 * stride + si2
			var i1 := i0 + 1
			var i2 := i0 + stride
			var i3 := i2 + 1
			RfGeo._tri(B, i0, i2, i1, N[i0])
			RfGeo._tri(B, i1, i2, i3, N[i1])


static func _add_bough_rosette(
	B: Dictionary,
	anchor: Vector3,
	out_yaw: float,
	len_m: float,
	wid_m: float,
	droop_m: float,
	n_cards: int,
	cell: Rect2,
	stem_mode: int,
	col_base: Color,
	col_tip: Color
) -> void:
	## Multi-card 3D feathered bough spray with outward-domed normals (`stem_mode`: `0` = stem at TOP of cell,
	## `1` = stem at BOTTOM of cell, `2` = stem at LEFT of cell as in `card.blossom.cherry`).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var u0 := cell.position.x
	var v0 := cell.position.y
	var u1 := cell.position.x + cell.size.x
	var v1 := cell.position.y + cell.size.y

	for ci: int in range(n_cards):
		var spread := (float(ci) - float(n_cards - 1) * 0.5) * 0.62 if n_cards > 1 else 0.0
		var yaw := out_yaw + spread
		var roll := 0.24 * float((ci % 3) - 1)
		var fwd := Vector3(cos(yaw), 0.0, sin(yaw))
		var side := (Vector3(-sin(yaw), 0.0, cos(yaw)) * cos(roll) + Vector3.UP * sin(roll)).normalized()
		var mid := anchor + fwd * (len_m * 0.52) + Vector3(0.0, len_m * 0.08 - droop_m * 0.30, 0.0)
		var tip := anchor + fwd * len_m - Vector3(0.0, droop_m, 0.0)
		var hw0 := wid_m * 0.44
		var hw1 := wid_m * 0.54
		var hw2 := wid_m * 0.42
		var n_base := (Vector3.UP * 0.82 + fwd * 0.32).normalized()
		var n_tip := (Vector3.UP * 0.62 + fwd * 0.58).normalized()

		var uv_bl: Vector2; var uv_br: Vector2
		var uv_ml: Vector2; var uv_mr: Vector2
		var uv_tl: Vector2; var uv_tr: Vector2
		if stem_mode == 0: # stem at TOP (`v0`), tip at BOTTOM (`v1`)
			var vm := lerpf(v0, v1, 0.52)
			uv_bl = Vector2(u0, v0); uv_br = Vector2(u1, v0)
			uv_ml = Vector2(u0, vm); uv_mr = Vector2(u1, vm)
			uv_tl = Vector2(u0, v1); uv_tr = Vector2(u1, v1)
		elif stem_mode == 2: # stem at LEFT (`u0`), tip at RIGHT (`u1`)
			var um := lerpf(u0, u1, 0.52)
			uv_bl = Vector2(u0, v1); uv_br = Vector2(u0, v0)
			uv_ml = Vector2(um, v1); uv_mr = Vector2(um, v0)
			uv_tl = Vector2(u1, v1); uv_tr = Vector2(u1, v0)
		else: # stem at BOTTOM (`v1`), tip at TOP (`v0`)
			var vm2 := lerpf(v1, v0, 0.52)
			uv_bl = Vector2(u0, v1); uv_br = Vector2(u1, v1)
			uv_ml = Vector2(u0, vm2); uv_mr = Vector2(u1, vm2)
			uv_tl = Vector2(u0, v0); uv_tr = Vector2(u1, v0)

		var base := V.size()
		var c_mid := col_base.lerp(col_tip, 0.55)
		V.append(anchor - side * hw0); N.append(n_base); UV0.append(uv_bl); C.append(col_base)
		V.append(anchor + side * hw0); N.append(n_base); UV0.append(uv_br); C.append(col_base)
		V.append(mid - side * hw1); N.append(n_base.lerp(n_tip, 0.5).normalized()); UV0.append(uv_ml); C.append(c_mid)
		V.append(mid + side * hw1); N.append(n_base.lerp(n_tip, 0.5).normalized()); UV0.append(uv_mr); C.append(c_mid)
		V.append(tip - side * hw2); N.append(n_tip); UV0.append(uv_tl); C.append(col_tip)
		V.append(tip + side * hw2); N.append(n_tip); UV0.append(uv_tr); C.append(col_tip)
		RfGeo._tri(B, base + 0, base + 1, base + 3, n_base)
		RfGeo._tri(B, base + 0, base + 3, base + 2, n_base)
		RfGeo._tri(B, base + 2, base + 3, base + 5, n_tip)
		RfGeo._tri(B, base + 2, base + 5, base + 4, n_tip)


static func _add_dome_pad(B: Dictionary, ctr: Vector3, rxz: float, ry: float, rings: int, segs: int, col_in: Color, col_out: Color, uv_rect: Rect2) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for r: int in range(rings + 1):
		var v := float(r) / float(rings)
		var phi := v * PI * 0.58
		var sr := sin(phi) * rxz
		var cy := cos(phi) * ry
		var col := col_in.lerp(col_out, v)
		for s: int in range(segs + 1):
			var u := float(s) / float(segs)
			var ang := u * TAU
			var wob := 1.0 + 0.14 * sin(ang * 3.0 + ctr.x) + 0.08 * cos(ang * 5.0 + ctr.z)
			var pos := ctr + Vector3(cos(ang) * sr * wob, cy, sin(ang) * sr * wob)
			var nrm := Vector3(cos(ang) * sin(phi), maxf(0.25, cos(phi)), sin(ang) * sin(phi)).normalized()
			V.append(pos)
			N.append(nrm)
			UV0.append(Vector2(uv_rect.position.x + uv_rect.size.x * u, uv_rect.position.y + uv_rect.size.y * v))
			C.append(col)
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base + r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			RfGeo._tri(B, a, c, b, N[a])
			RfGeo._tri(B, b, c, d, N[b])


static func _add_crossed_sprig(B: Dictionary, pos: Vector3, dir: Vector3, w: float, h: float, cell: Rect2, col0: Color, col1: Color, rot_a: float) -> void:
	var up_d := dir.normalized() if dir.length_squared() > 1e-5 else Vector3.UP
	var ref := Vector3.FORWARD if absf(up_d.y) > 0.92 else Vector3.UP
	var s1 := up_d.cross(ref).normalized()
	var s2 := up_d.cross(s1).normalized()
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	# 3-plane 60-degree star rosette so upright plumes never collapse edge-on!
	for pi: int in range(3):
		var a := rot_a + float(pi) * (PI / 3.0)
		var ax := s1 * cos(a) + s2 * sin(a)
		var base := V.size()
		var p0 := pos - ax * (w * 0.5)
		var p1 := pos + ax * (w * 0.5)
		var p2 := pos + up_d * h + ax * (w * 0.48)
		var p3 := pos + up_d * h - ax * (w * 0.48)
		var nrm := (up_d * 0.76 + ax.cross(up_d) * 0.24).normalized()
		V.append(p0); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y + cell.size.y)); C.append(col0)
		V.append(p1); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y + cell.size.y)); C.append(col0)
		V.append(p2); N.append(nrm); UV0.append(Vector2(cell.position.x + cell.size.x, cell.position.y)); C.append(col1)
		V.append(p3); N.append(nrm); UV0.append(Vector2(cell.position.x, cell.position.y)); C.append(col1)
		RfGeo._tri(B, base, base + 1, base + 2, nrm)
		RfGeo._tri(B, base, base + 2, base + 3, nrm)


static func _add_cup_bloom(B: Dictionary, ctr: Vector3, rad: float, height: float, petals: int, col_in: Color, col_tip: Color) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	for whorl: int in range(2):
		var sc := 1.0 if whorl == 0 else 0.64
		var lift := 0.0 if whorl == 0 else height * 0.25
		var rot0 := 0.0 if whorl == 0 else (PI / float(petals))
		for pi: int in range(petals):
			var ang := rot0 + float(pi) / float(petals) * TAU
			var fwd := Vector3(cos(ang), 0.0, sin(ang))
			var side := Vector3(-sin(ang), 0.0, cos(ang))
			var base := V.size()
			var p0 := ctr + Vector3(0.0, lift, 0.0)
			var p1 := ctr + fwd * (rad * 0.55 * sc) + side * (rad * 0.28 * sc) + Vector3(0.0, lift + height * 0.45 * sc, 0.0)
			var p2 := ctr + fwd * (rad * sc) + Vector3(0.0, lift + height * sc, 0.0)
			var p3 := ctr + fwd * (rad * 0.55 * sc) - side * (rad * 0.28 * sc) + Vector3(0.0, lift + height * 0.45 * sc, 0.0)
			var nrm := (Vector3.UP * 0.75 - fwd * 0.25).normalized()
			V.append(p0); N.append(nrm); UV0.append(Vector2(0.5, 0.9)); C.append(col_in)
			V.append(p1); N.append(nrm); UV0.append(Vector2(0.85, 0.5)); C.append(col_in.lerp(col_tip, 0.6))
			V.append(p2); N.append(nrm); UV0.append(Vector2(0.5, 0.1)); C.append(col_tip)
			V.append(p3); N.append(nrm); UV0.append(Vector2(0.15, 0.5)); C.append(col_in.lerp(col_tip, 0.6))
			RfGeo._tri(B, base, base + 1, base + 2, nrm)
			RfGeo._tri(B, base, base + 2, base + 3, nrm)


static func _finish_two_surface_mesh(B_wood: Dictionary, mat_wood: Material, B_leaf: Dictionary, mat_leaf: Material) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for pair: Array in [[B_wood, mat_wood], [B_leaf, mat_leaf]]:
		var B: Dictionary = pair[0]
		var V: PackedVector3Array = B["v"]
		if V.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = B["n"]
		arr[Mesh.ARRAY_TEX_UV] = B["uv"]
		arr[Mesh.ARRAY_COLOR] = B["c"]
		arr[Mesh.ARRAY_INDEX] = B["idx"]
		var sidx := mesh.get_surface_count()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		if pair[1] != null:
			mesh.surface_set_material(sidx, pair[1] as Material)
	return mesh


static func build_and_dress_prototypes(protos: Dictionary, repo_root: String, tex_cache: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var lib_dir := repo_root + "/core/materials/library/"
	var tex_fn := func(p: String, r: String) -> Texture2D:
		return RfGeo._tex(p, r, tex_cache)

	var mats := {}
	mats["bark_larch"] = OhFauna.make_pbr(lib_dir + "bark.larch", tex_fn, Color(0.70, 0.58, 0.48), 0.90, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_cherry"] = OhFauna.make_pbr(lib_dir + "bark.cherry", tex_fn, Color(0.58, 0.44, 0.40), 0.84, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_bamboo"] = OhFauna.make_pbr(lib_dir + "bark.bamboo.jade", tex_fn, Color(0.58, 0.78, 0.46), 0.64, 0.0, Vector3(1.0, 2.8, 1.0), false)
	mats["bark_cedar"] = OhFauna.make_pbr(lib_dir + "bark.cedar.red", tex_fn, Color(0.62, 0.46, 0.36), 0.90, 0.0, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_opal_cane"] = OhFauna.make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.84, 0.92, 0.88), 0.62, 0.0, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_hearth"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tex_fn, Color(0.74, 0.72, 0.70), 0.84, 0.0, Vector3(1.2, 2.0, 1.2), false)

	var mk_foliage := func(folder: String, tint: Color, rough: float, back_col: Color, alpha_scissor: bool, scissor_th: float = 0.34) -> StandardMaterial3D:
		var m := OhFauna.make_pbr(lib_dir + folder, tex_fn, tint, rough, 0.0, Vector3.ONE, false)
		m.roughness_texture = null
		m.roughness = rough
		m.metallic = 0.0
		m.metallic_specular = 0.13
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = back_col
		if alpha_scissor and m.albedo_texture != null:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = scissor_th
		return m

	mats["leaf_larch_gold"] = mk_foliage.call("card.larch", Color(0.98, 0.92, 0.78), 0.84, Color(0.42, 0.32, 0.10), true, 0.36)
	mats["leaf_cherry_blossom"] = mk_foliage.call("card.blossom.cherry", Color(1.0, 0.92, 0.95), 0.80, Color(0.46, 0.30, 0.36), true, 0.34)
	mats["leaf_bamboo"] = mk_foliage.call("card.bamboo.leaf", Color(0.82, 0.96, 0.74), 0.78, Color(0.22, 0.42, 0.16), true, 0.34)
	mats["leaf_cedar"] = mk_foliage.call("card.spruce", Color(0.74, 0.88, 0.76), 0.86, Color(0.12, 0.24, 0.14), true, 0.36)
	mats["leaf_opal_plume"] = mk_foliage.call("card.crop.plume", Color(0.88, 0.95, 0.96), 0.82, Color(0.36, 0.44, 0.48), true, 0.34)
	mats["leaf_hearth_fin"] = mk_foliage.call("card.fin.membrane", Color(0.10, 0.10, 0.11), 0.88, Color(0.02, 0.02, 0.02), true, 0.34)
	mats["leaf_lotus_pad"] = mk_foliage.call("foliage.tea.clipped", Color(0.32, 0.62, 0.36), 0.76, Color(0.18, 0.36, 0.20), false)
	mats["leaf_lotus_bloom"] = mk_foliage.call("cloth.silk", Color(0.98, 0.86, 0.90), 0.74, Color(0.48, 0.32, 0.38), false)
	mats["leaf_snow_lotus"] = mk_foliage.call("cloth.silk", Color(0.90, 0.95, 0.86), 0.74, Color(0.42, 0.48, 0.38), false)
	mats["cushion_turf"] = mk_foliage.call("foliage.tea.clipped", Color(0.36, 0.58, 0.34), 0.84, Color(0.14, 0.24, 0.12), false)

	for sp: String in WOODY_SPECIES + UNDERSTORY_SPECIES:
		for stg: String in STAGES:
			var sc := float(STAGE_SCALE[stg])
			var rng := KRand.Stream.new(0x4F484600 + (sp + ":" + stg).hash())
			protos[sp + ":" + stg] = _build_species_mesh(sp, stg, sc, rng, mats)
	# KLPLANT replacement on main-thread station builds (on by default; KRATOR_LPLANT_OIDONG=0 keeps original; xa_oh.gd passes allow_lplant=false and swaps on worker)
	if allow_lplant:
		var lpo_env := OS.get_environment("KRATOR_LPLANT_OIDONG").strip_edges()
		if lpo_env != "0":
			var Swap := load("res://krator/lplant/lplant_swap.gd") as Script
			var KLPlantLib := load("res://krator/lplant/lplant_lib.gd") as Script
			var sp_list := PackedStringArray(["*"]) if (lpo_env == "" or lpo_env == "1") else lpo_env.split(",", false)
			var lp_keys: PackedStringArray = Swap.call("keys_for", sp_list, "oi.")
			for sp2: String in lp_keys:
				if not WOODY_SPECIES.has(sp2):
					continue
				for stg2: String in STAGES:
					var pname := "oi.%s@%s" % [sp2, stg2]
					var vs: Array = KLPlantLib.call("variants", pname, 7, 1, 3, true)
					if vs.is_empty():
						continue
					var v: Dictionary = vs[0]
					var lod := 0 if stg2 in ["seedling", "sapling"] else 1
					var meshes: Array = v["meshes"]
					var m := (meshes[mini(lod, meshes.size() - 1)] as ArrayMesh).duplicate() as ArrayMesh
					if m != null and m.get_surface_count() > 0:
						m.surface_set_material(0, v["material"] as Material)
						protos[sp2 + ":" + stg2] = m
	return mats


static func _build_species_mesh(sp: String, stg: String, sc: float, rng: KRand.Stream, mats: Dictionary) -> ArrayMesh:
	var Bw: Dictionary = RfGeo._new_buf()
	var Bl: Dictionary = RfGeo._new_buf()
	var mat_w: Material = mats["bark_larch"]
	var mat_l: Material = mats["leaf_larch_gold"]

	match sp:
		"rift_larch":
			# Golden Rift Larch: slender wind-swept trunk + drooping subalpine lateral limbs + feathered golden-larch needle sprays
			mat_w = mats["bark_larch"]
			mat_l = mats["leaf_larch_gold"]
			var h := 11.2 * sc
			var r0 := 0.26 * sc
			var lean := 0.38 * sc
			_add_limb(Bw, [Vector3(0, -0.18, 0), Vector3(lean * 0.25, h * 0.35, 0), Vector3(lean * 0.7, h * 0.72, 0.08 * sc), Vector3(lean, h, 0.12 * sc)], [r0 * 1.25, r0 * 0.78, r0 * 0.42, r0 * 0.08], 8, Color.WHITE)
			var whorls := 3 if stg == "seedling" else (5 if stg in ["sapling", "juvenile"] else 8)
			for wi: int in range(whorls):
				var u := float(wi) / float(maxi(1, whorls - 1))
				var ty := h * lerpf(0.24, 0.94, u)
				var tx := lean * u
				var tz := 0.12 * sc * u
				var n_br := 3 if stg == "seedling" else 4
				for bi: int in range(n_br):
					var ang := float(wi) * 1.18 + float(bi) / float(n_br) * TAU + rng.range_f(-0.18, 0.18)
					var br_len := (2.6 * (1.0 - u * 0.66) + 0.42) * sc * rng.range_f(0.88, 1.12)
					var p_root := Vector3(tx, ty, tz)
					var p_mid := p_root + Vector3(cos(ang) * br_len * 0.52, -0.14 * br_len, sin(ang) * br_len * 0.52)
					var p_tip := p_root + Vector3(cos(ang) * br_len, -0.22 * br_len, sin(ang) * br_len)
					_add_limb(Bw, [p_root, p_mid, p_tip], [r0 * 0.24 * (1.0 - u * 0.45), r0 * 0.13 * (1.0 - u * 0.45), r0 * 0.045], 5, Color.WHITE)
					var l_cell: Rect2 = LARCH_GREEN_CELL if ((wi + bi) % 4 == 0) else (LARCH_GOLD_CELLS[(wi + bi) % 3] as Rect2)
					var c0 := Color(0.96, 0.92, 0.80)
					var c1 := Color(1.02, 0.96, 0.72)
					_add_bough_rosette(Bl, p_mid, ang, br_len * 0.78, br_len * 0.68, br_len * 0.22, 3, l_cell, 0, c0, c1)
					_add_bough_rosette(Bl, p_tip * 0.82 + p_root * 0.18, ang, br_len * 0.62, br_len * 0.54, br_len * 0.18, 2, l_cell, 0, c0, c1)
			# Leader crown tuft
			for ti: int in range(4):
				var ta := float(ti) * PI * 0.5 + 0.3
				_add_bough_rosette(Bl, Vector3(lean, h * 0.96, 0.12 * sc), ta, 0.95 * sc, 0.75 * sc, 0.28 * sc, 2, LARCH_GOLD_CELLS[ti % 3], 0, Color(0.98, 0.94, 0.80), Color(1.04, 0.98, 0.76))

		"shangri_cherry":
			# Oidong Shangri-La Haze-Blossom Cherry: sculptural spreading dark cherry limbs & billowing alpha-cutout blossom sprays
			mat_w = mats["bark_cherry"]
			mat_l = mats["leaf_cherry_blossom"]
			var hc := 7.6 * sc
			var rc := 0.30 * sc
			_add_limb(Bw, [Vector3(0, -0.18, 0), Vector3(0.08 * sc, hc * 0.36, -0.05 * sc), Vector3(0.18 * sc, hc * 0.56, 0)], [rc * 1.3, rc * 0.85, rc * 0.55], 8, Color.WHITE)
			var boughs := 3 if stg in ["seedling", "sapling"] else 6
			for bi2: int in range(boughs):
				var ba := float(bi2) / float(boughs) * TAU + 0.3
				var spread := (1.85 + 0.55 * float(bi2 % 2)) * sc
				var by := hc * (0.68 + 0.18 * float(bi2 % 3) * 0.5)
				var mid := Vector3(cos(ba) * spread * 0.52, hc * 0.56, sin(ba) * spread * 0.52)
				var tip := Vector3(cos(ba) * spread, by, sin(ba) * spread)
				_add_limb(Bw, [Vector3(0.14 * sc, hc * 0.48, 0), mid, tip], [rc * 0.46, rc * 0.24, rc * 0.08], 6, Color.WHITE)
				var c_in := Color(1.02, 0.94, 0.96) if (bi2 % 2 == 0) else Color(0.95, 0.88, 1.02)
				var c_out := Color(0.98, 0.80, 0.88)
				_add_bough_rosette(Bl, mid.lerp(tip, 0.35), ba, 1.85 * sc, 1.35 * sc, 0.24 * sc, 4, CELL_FULL, 2, c_in, c_out)
				_add_bough_rosette(Bl, tip - Vector3(cos(ba), 0.0, sin(ba)) * (0.35 * sc), ba + 0.22, 1.45 * sc, 1.15 * sc, 0.28 * sc, 3, CELL_FULL, 2, c_in, c_out)

		"jade_bamboo":
			# Oidong Jade Bamboo Clump: multi-culm arching emerald bamboo canes + feathery alpha-cutout bamboo leaf sprays
			mat_w = mats["bark_bamboo"]
			mat_l = mats["leaf_bamboo"]
			var culms := 3 if stg in ["seedling", "sapling"] else 6
			var hb := 8.8 * sc
			for ci: int in range(culms):
				var ca := float(ci) / float(culms) * TAU + rng.next() * 0.4
				var off := (0.14 + 0.18 * float(ci % 2)) * sc
				var arch := (0.90 + 0.45 * rng.next()) * sc
				var ch := hb * (0.78 + 0.26 * rng.next())
				var p0 := Vector3(cos(ca) * off, -0.14, sin(ca) * off)
				var p1 := Vector3(cos(ca) * (off + arch * 0.25), ch * 0.42, sin(ca) * (off + arch * 0.25))
				var p2 := Vector3(cos(ca) * (off + arch * 0.68), ch * 0.76, sin(ca) * (off + arch * 0.68))
				var p3 := Vector3(cos(ca) * (off + arch), ch, sin(ca) * (off + arch))
				var rb := 0.062 * maxf(0.45, sc)
				_add_limb(Bw, [p0, p1, p2, p3], [rb, rb * 0.85, rb * 0.56, rb * 0.20], 6, Color.WHITE)
				_add_bough_rosette(Bl, p1.lerp(p2, 0.55), ca + 0.35, 1.15 * sc, 0.95 * sc, 0.38 * sc, 3, CELL_FULL, 0, Color(0.86, 0.96, 0.78), Color(0.76, 0.92, 0.68))
				_add_bough_rosette(Bl, p2, ca - 0.30, 1.35 * sc, 1.10 * sc, 0.46 * sc, 3, CELL_FULL, 0, Color(0.90, 0.98, 0.80), Color(0.80, 0.94, 0.70))
				_add_bough_rosette(Bl, p3, ca, 1.25 * sc, 1.05 * sc, 0.52 * sc, 3, CELL_FULL, 0, Color(0.94, 1.00, 0.82), Color(0.82, 0.96, 0.72))

		"temple_cedar":
			# Himalayan Pagoda Cedar: tall straight red-barked trunk with horizontal layered emerald pagoda bough sprays
			mat_w = mats["bark_cedar"]
			mat_l = mats["leaf_cedar"]
			var ht := 13.0 * sc
			var rt := 0.35 * sc
			_add_limb(Bw, [Vector3(0, -0.20, 0), Vector3(0, ht * 0.45, 0), Vector3(0, ht, 0)], [rt * 1.35, rt * 0.74, rt * 0.10], 8, Color.WHITE)
			var shelves := 3 if stg in ["seedling", "sapling"] else 7
			for si: int in range(shelves):
				var u := float(si) / float(maxi(1, shelves - 1))
				var sy := ht * lerpf(0.24, 0.94, u)
				var sr := (2.9 * (1.0 - u * 0.68) + 0.48) * sc
				var arms := 3 if stg == "seedling" else 4
				for ai: int in range(arms):
					var sa := float(si) * 0.95 + float(ai) / float(arms) * TAU
					var b_mid := Vector3(cos(sa) * sr * 0.52, sy - sr * 0.06, sin(sa) * sr * 0.52)
					var b_tip := Vector3(cos(sa) * sr, sy - sr * 0.02, sin(sa) * sr)
					_add_limb(Bw, [Vector3(0, sy, 0), b_mid, b_tip], [rt * 0.25 * (1.0 - u * 0.4), rt * 0.13 * (1.0 - u * 0.4), rt * 0.045], 5, Color.WHITE)
					var sp_cell: Rect2 = SPRUCE_CELLS[(si + ai) % 2]
					_add_bough_rosette(Bl, b_mid, sa, sr * 0.72, sr * 0.66, sr * 0.12, 3, sp_cell, 0, Color(0.82, 0.92, 0.84), Color(0.68, 0.84, 0.72))
					_add_bough_rosette(Bl, b_tip * 0.80 + Vector3(0, sy, 0) * 0.20, sa, sr * 0.58, sr * 0.54, sr * 0.10, 2, sp_cell, 0, Color(0.86, 0.95, 0.86), Color(0.72, 0.88, 0.74))

		"opal_cane":
			# High Rift Opal Cane: opaline-silica jointed culms rising from hot sinter aprons with alpha-cutout weeping mineral plumes (`0` white rectangles!)
			mat_w = mats["bark_opal_cane"]
			mat_l = mats["leaf_opal_plume"]
			var canes := 3 if stg in ["seedling", "sapling"] else 5
			var ho := 5.2 * sc
			for ci2: int in range(canes):
				var ca2 := float(ci2) / float(canes) * TAU + 0.5
				var ro := (0.12 + 0.16 * float(ci2 % 2)) * sc
				var lean2 := (0.38 + 0.24 * rng.next()) * sc
				var ch2 := ho * (0.76 + 0.28 * rng.next())
				var b0 := Vector3(cos(ca2) * ro, -0.14, sin(ca2) * ro)
				var b1 := Vector3(cos(ca2) * (ro + lean2 * 0.45), ch2 * 0.55, sin(ca2) * (ro + lean2 * 0.45))
				var b2 := Vector3(cos(ca2) * (ro + lean2), ch2, sin(ca2) * (ro + lean2))
				var rc2 := 0.068 * maxf(0.45, sc)
				_add_limb(Bw, [b0, b1, b2], [rc2 * 1.25, rc2 * 0.86, rc2 * 0.34], 7, Color(0.90, 0.96, 0.94))
				# Jointed silica nodes along culm
				for ni: int in range(1, 3):
					var np := b0.lerp(b2, float(ni) * 0.34)
					_add_dome_pad(Bw, np, rc2 * 1.48, rc2 * 0.55, 2, 7, Color(0.96, 0.98, 0.96), Color(0.82, 0.90, 0.88), CELL_FULL)
				var p_cell: Rect2 = PLUME_CELLS[ci2 % 3]
				_add_crossed_sprig(Bl, b2 - Vector3(0, 0.14 * sc, 0), Vector3(cos(ca2) * 0.18, 1.0, sin(ca2) * 0.18), 0.82 * sc, 1.18 * sc, p_cell, Color(0.84, 0.94, 0.94), Color(0.96, 0.94, 0.88), ca2)

		"cold_hearth_spindle":
			# Cold-Hearth Thermal Rosette (+4,330 m `oidong/hearths` & `highrift/valley` vent rims): limpet foot + short silvered heat-pipe stalk + matte-black ribbed radiator fans (`0` glow, `0` orange petals!)
			mat_w = mats["bark_hearth"]
			mat_l = mats["leaf_hearth_fin"]
			var hs := 2.4 * sc
			var rs := 0.22 * sc
			_add_dome_pad(Bw, Vector3(0, -0.04, 0), 0.85 * maxf(0.5, sc), 0.18 * maxf(0.5, sc), 2, 10, Color(0.24, 0.23, 0.22), Color(0.16, 0.16, 0.16), CELL_FULL)
			_add_limb(Bw, [Vector3(0, -0.10, 0), Vector3(0.05 * sc, hs * 0.45, 0.08 * sc), Vector3(0.10 * sc, hs * 0.88, 0.15 * sc)], [rs * 1.45, rs * 0.92, rs * 0.52], 8, Color(0.88, 0.90, 0.93))
			var n_fans := 10 if stg in ["seedling", "sapling"] else 14
			for fi: int in range(n_fans):
				var fa := float(fi) / float(n_fans) * TAU
				_add_bough_rosette(Bl, Vector3(0.10 * sc, hs * 0.84, 0.15 * sc), fa, 1.15 * maxf(0.45, sc), 0.42 * maxf(0.45, sc), -0.35 * maxf(0.45, sc), 1, FIN_CELL, 1, Color(0.75, 0.75, 0.78), Color(0.55, 0.55, 0.58))

		"giant_lotus_cluster":
			# Oidong Floating Giant Lotus Pads + 3D Cupped Rose-Ivory Lotus Bloom (sits right on water surface!)
			mat_w = mats["leaf_lotus_pad"]
			mat_l = mats["leaf_lotus_bloom"]
			var pads := 2 if stg in ["seedling", "sapling"] else 3
			for pi: int in range(pads):
				var pa := float(pi) / float(pads) * TAU + 0.4
				var pd := (0.45 + 0.35 * float(pi)) * sc if pi > 0 else 0.0
				var pr := (0.68 - 0.10 * float(pi)) * maxf(0.45, sc)
				_add_dome_pad(Bw, Vector3(cos(pa) * pd, 0.03 + 0.01 * float(pi), sin(pa) * pd), pr, 0.045, 2, 12, Color(0.46, 0.78, 0.44), Color(0.28, 0.56, 0.32), CELL_FULL)
			if stg not in ["seedling"]:
				_add_cup_bloom(Bl, Vector3(0.12 * sc, 0.08, 0.08 * sc), 0.34 * maxf(0.55, sc), 0.26 * maxf(0.55, sc), 8, Color(1.04, 0.96, 0.78), Color(1.0, 0.72, 0.84))

		"snow_lotus_rosette":
			# High-Pass Glass-Bract Snow Lotus (*Saussurea involucrata*-inspired cream-jade translucent bract dome)
			mat_w = mats["cushion_turf"]
			mat_l = mats["leaf_snow_lotus"]
			var sn_sc := maxf(0.45, sc)
			_add_dome_pad(Bw, Vector3(0, 0.02, 0), 0.34 * sn_sc, 0.08 * sn_sc, 2, 9, Color(0.44, 0.62, 0.42), Color(0.32, 0.48, 0.34), CELL_FULL)
			_add_cup_bloom(Bl, Vector3(0, 0.05, 0), 0.26 * sn_sc, 0.30 * sn_sc, 8, Color(0.56, 0.38, 0.62), Color(0.94, 0.98, 0.88))

		"geyserite_beadcap":
			# High Rift Bead-Cap Silica Clusters & Sinter Cushion
			mat_w = mats["bark_opal_cane"]
			mat_l = mats["cushion_turf"]
			var gb_sc := maxf(0.45, sc)
			_add_dome_pad(Bl, Vector3(0, 0.02, 0), 0.48 * gb_sc, 0.14 * gb_sc, 3, 9, Color(0.86, 0.56, 0.28), Color(0.64, 0.36, 0.20), CELL_FULL)
			for bi3: int in range(4):
				var ba2 := float(bi3) * 1.57 + 0.3
				var bx2 := cos(ba2) * 0.16 * gb_sc
				var bz2 := sin(ba2) * 0.16 * gb_sc
				_add_dome_pad(Bw, Vector3(bx2, 0.14 * gb_sc, bz2), 0.11 * gb_sc, 0.14 * gb_sc, 3, 8, Color(0.96, 0.98, 0.96), Color(0.78, 0.86, 0.88), CELL_FULL)

		_:
			# `himalayan_blue_poppy`: Shangri-La Sky-Blue Meconopsis Poppies & Emerald Alpine Cushion
			mat_w = mats["cushion_turf"]
			mat_l = mats["leaf_snow_lotus"]
			var pp_sc := maxf(0.45, sc)
			_add_dome_pad(Bw, Vector3(0, 0.02, 0), 0.40 * pp_sc, 0.12 * pp_sc, 2, 8, Color(0.42, 0.70, 0.38), Color(0.28, 0.52, 0.28), CELL_FULL)
			for fi2: int in range(3):
				var fa2 := float(fi2) * 2.09 + 0.2
				var fx := cos(fa2) * 0.14 * pp_sc
				var fz := sin(fa2) * 0.14 * pp_sc
				var fh := (0.28 + 0.08 * float(fi2 % 2)) * pp_sc
				_add_limb(Bw, [Vector3(fx * 0.4, 0.02, fz * 0.4), Vector3(fx, fh, fz)], [0.012, 0.008], 4, Color(0.38, 0.62, 0.34))
				_add_cup_bloom(Bl, Vector3(fx, fh, fz), 0.11 * pp_sc, 0.08 * pp_sc, 5, Color(0.96, 0.88, 0.34), Color(0.28, 0.64, 0.98))

	return _finish_two_surface_mesh(Bw, mat_w, Bl, mat_l)
