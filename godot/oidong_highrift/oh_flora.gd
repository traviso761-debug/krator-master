extends RefCounted
## OIDONG & HIGH RIFT COHESIVE 5-STAGE (`seedling`..`veteran`) 1K-PBR FLORA (`godot/oidong_highrift/oh_flora.gd`).
##
## Builds and dresses 5-stage (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) architectural trees,
## hydrothermal canes/spindles, floating giant lotuses, glass-bract snow lotuses, and geyserite/poppy
## understory uniting the Shangri-La lake valley of Oidong with the elevated axial High Rift:
##   Woody / Canopy & Thermal Tall Guilds:
##     - `rift_larch`          : Golden Rift Larch (`bark.larch` + golden-amber & chartreuse needle tiers)
##     - `shangri_cherry`      : Oidong Haze-Blossom Cherry (`bark.cherry` + rose-pink & lilac-pearl blossom tiers)
##     - `jade_bamboo`         : Oidong Jade Bamboo Clump (`bark.bamboo.jade` jointed culms + emerald sprays)
##     - `temple_cedar`        : Himalayan Pagoda Cedar (`bark.cedar.red` + sweeping dark-emerald pagoda boughs)
##     - `opal_cane`           : High Rift Opal Cane (`ground.sinter.opaline` translucent jointed canes + pale plumes)
##     - `cold_hearth_spindle` : Cold-Hearth Thermal Spindle (copper-ribbed stalk + dark radiator & amber thermal fins)
##   Understory / Aquatic / Alpine Guilds:
##     - `giant_lotus_cluster` : Floating Oidong Giant Lotus Pads & 3D Cupped Rose-Ivory Lotus Blooms
##     - `snow_lotus_rosette`  : High-Pass Glass-Bract Snow Lotus (`+4,200-5,050 m` cream-jade bract dome)
##     - `geyserite_beadcap`   : High Rift Bead-Cap Silica Clusters & Cinnabar-Amber Sinter Moss
##     - `himalayan_blue_poppy`: Shangri-La Sky-Blue Meconopsis Poppies & Alpine Cushion Turf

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

const CELL_MID := Rect2(0.335, 0.335, 0.330, 0.330)
const CELL_FULL := Rect2(0.04, 0.04, 0.92, 0.92)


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
	var ax1 := s1 * cos(rot_a) + s2 * sin(rot_a)
	var ax2 := -s1 * sin(rot_a) + s2 * cos(rot_a)
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	for ax: Vector3 in [ax1, ax2]:
		var base := V.size()
		var p0 := pos - ax * (w * 0.5)
		var p1 := pos + ax * (w * 0.5)
		var p2 := pos + up_d * h + ax * (w * 0.48)
		var p3 := pos + up_d * h - ax * (w * 0.48)
		var nrm := (up_d * 0.72 + ax.cross(up_d) * 0.28).normalized()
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


static func build_and_dress_prototypes(protos: Dictionary, repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var lib_dir := repo_root + "/core/materials/library/"
	var tex_fn := func(p: String, r: String) -> Texture2D:
		return RfGeo._tex(p, r, tex_cache)

	var mats := {}
	mats["bark_larch"] = OhFauna.make_pbr(lib_dir + "bark.larch", tex_fn, Color(0.70, 0.58, 0.48), 0.88, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_cherry"] = OhFauna.make_pbr(lib_dir + "bark.cherry", tex_fn, Color(0.58, 0.44, 0.40), 0.78, 0.0, Vector3(1.0, 2.2, 1.0), false)
	mats["bark_bamboo"] = OhFauna.make_pbr(lib_dir + "bark.bamboo.jade", tex_fn, Color(0.58, 0.78, 0.46), 0.46, 0.02, Vector3(1.0, 2.8, 1.0), false)
	mats["bark_cedar"] = OhFauna.make_pbr(lib_dir + "bark.cedar.red", tex_fn, Color(0.62, 0.46, 0.36), 0.88, 0.0, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_opal_cane"] = OhFauna.make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.84, 0.92, 0.88), 0.32, 0.06, Vector3(1.0, 2.4, 1.0), false)
	mats["bark_hearth"] = OhFauna.make_pbr(lib_dir + "stone.geyserite", tex_fn, Color(0.68, 0.46, 0.32), 0.76, 0.08, Vector3(1.2, 2.0, 1.2), false)

	# Rich 3D volumetric foliage dome & card materials with vertex-color shading & subsurface backlight
	var mk_foliage := func(folder: String, tint: Color, rough: float, back_col: Color, alpha_scissor: bool) -> StandardMaterial3D:
		var m := OhFauna.make_pbr(lib_dir + folder, tex_fn, tint, rough, 0.0, Vector3.ONE, false)
		m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.backlight_enabled = true
		m.backlight = back_col
		if alpha_scissor and m.albedo_texture != null:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.32
		return m

	mats["leaf_larch_gold"] = mk_foliage.call("foliage.tea.clipped", Color(0.96, 0.80, 0.34), 0.74, Color(0.55, 0.42, 0.12), false)
	mats["leaf_cherry_blossom"] = mk_foliage.call("foliage.tea.clipped", Color(1.0, 0.82, 0.88), 0.68, Color(0.58, 0.38, 0.46), false)
	mats["leaf_bamboo"] = mk_foliage.call("foliage.tea.clipped", Color(0.46, 0.76, 0.38), 0.66, Color(0.24, 0.46, 0.18), false)
	mats["leaf_cedar"] = mk_foliage.call("foliage.tea.clipped", Color(0.24, 0.46, 0.30), 0.78, Color(0.12, 0.26, 0.15), false)
	mats["leaf_opal_plume"] = mk_foliage.call("ground.sinter.opaline", Color(0.88, 0.94, 0.96), 0.38, Color(0.45, 0.56, 0.60), false)
	mats["leaf_hearth_fin"] = mk_foliage.call("rock.hematite.mirror", Color(0.32, 0.24, 0.22), 0.46, Color(0.28, 0.14, 0.06), false)
	mats["leaf_lotus_pad"] = mk_foliage.call("foliage.tea.clipped", Color(0.32, 0.62, 0.36), 0.56, Color(0.18, 0.38, 0.20), false)
	mats["leaf_lotus_bloom"] = mk_foliage.call("cloth.silk", Color(0.98, 0.86, 0.90), 0.48, Color(0.62, 0.42, 0.48), false)
	mats["leaf_snow_lotus"] = mk_foliage.call("cloth.silk", Color(0.90, 0.95, 0.86), 0.44, Color(0.52, 0.60, 0.48), false)

	for sp: String in WOODY_SPECIES + UNDERSTORY_SPECIES:
		for stg: String in STAGES:
			var sc := float(STAGE_SCALE[stg])
			var rng := KRand.Stream.new(0x4F484600 + (sp + ":" + stg).hash())
			protos[sp + ":" + stg] = _build_species_mesh(sp, stg, sc, rng, mats)
	return mats


static func _build_species_mesh(sp: String, stg: String, sc: float, rng: KRand.Stream, mats: Dictionary) -> ArrayMesh:
	var Bw: Dictionary = RfGeo._new_buf()
	var Bl: Dictionary = RfGeo._new_buf()
	var mat_w: Material = mats["bark_larch"]
	var mat_l: Material = mats["leaf_larch_gold"]

	match sp:
		"rift_larch":
			# Golden Rift Larch: slender Wind-swept trunk + tiered golden-amber & chartreuse horizontal bough pads
			mat_w = mats["bark_larch"]
			mat_l = mats["leaf_larch_gold"]
			var h := 10.5 * sc
			var r0 := 0.28 * sc
			var lean := 0.35 * sc
			_add_limb(Bw, [Vector3(0, -0.15, 0), Vector3(lean * 0.25, h * 0.35, 0), Vector3(lean * 0.7, h * 0.72, 0.08 * sc), Vector3(lean, h, 0.12 * sc)], [r0 * 1.25, r0 * 0.78, r0 * 0.42, r0 * 0.10], 8, Color.WHITE)
			var tiers := 4 if stg == "seedling" else (6 if stg in ["sapling", "juvenile"] else 9)
			for ti: int in range(tiers):
				var u := float(ti) / float(maxi(1, tiers - 1))
				var ty := h * lerpf(0.26, 0.96, u)
				var tx := lean * u
				var br_len := (2.6 * (1.0 - u * 0.68) + 0.35) * sc
				var ang := float(ti) * 2.399 + rng.next() * 0.4
				var btip := Vector3(tx + cos(ang) * br_len, ty - 0.18 * br_len, sin(ang) * br_len)
				_add_limb(Bw, [Vector3(tx, ty, 0), btip], [r0 * 0.28 * (1.0 - u * 0.5), r0 * 0.06], 5, Color.WHITE)
				var gold_c := Color(1.02, 0.88, 0.44) if (ti % 2 == 0) else Color(0.86, 0.92, 0.48)
				_add_dome_pad(Bl, btip + Vector3(0, 0.08 * sc, 0), br_len * 0.62, br_len * 0.26, 3, 8, gold_c, gold_c * 0.78, CELL_FULL)
			_add_dome_pad(Bl, Vector3(lean, h + 0.15 * sc, 0.12 * sc), 0.75 * sc, 0.55 * sc, 3, 8, Color(1.04, 0.92, 0.52), Color(0.88, 0.74, 0.34), CELL_FULL)

		"shangri_cherry":
			# Oidong Shangri-La Haze-Blossom Cherry: sculptural spreading dark cherry limbs & billowing rose-lilac blossom clouds
			mat_w = mats["bark_cherry"]
			mat_l = mats["leaf_cherry_blossom"]
			var hc := 7.6 * sc
			var rc := 0.32 * sc
			_add_limb(Bw, [Vector3(0, -0.15, 0), Vector3(0.08 * sc, hc * 0.36, -0.05 * sc), Vector3(0.18 * sc, hc * 0.56, 0)], [rc * 1.3, rc * 0.85, rc * 0.58], 8, Color.WHITE)
			var boughs := 3 if stg in ["seedling", "sapling"] else 5
			for bi: int in range(boughs):
				var ba := float(bi) / float(boughs) * TAU + 0.3
				var spread := (1.8 + 0.6 * float(bi % 2)) * sc
				var by := hc * (0.68 + 0.18 * float(bi % 3) * 0.5)
				var mid := Vector3(cos(ba) * spread * 0.52, hc * 0.54, sin(ba) * spread * 0.52)
				var tip := Vector3(cos(ba) * spread, by, sin(ba) * spread)
				_add_limb(Bw, [Vector3(0.14 * sc, hc * 0.48, 0), mid, tip], [rc * 0.48, rc * 0.26, rc * 0.09], 6, Color.WHITE)
				var c_in := Color(1.04, 0.90, 0.94) if (bi % 2 == 0) else Color(0.94, 0.84, 1.02)
				var c_out := Color(0.94, 0.66, 0.78)
				_add_dome_pad(Bl, tip, 1.45 * sc, 0.72 * sc, 4, 10, c_in, c_out, CELL_FULL)

		"jade_bamboo":
			# Oidong Jade Bamboo Clump: multi-culm arching emerald bamboo canes with nodal rings & feathery foliage sprays
			mat_w = mats["bark_bamboo"]
			mat_l = mats["leaf_bamboo"]
			var culms := 3 if stg in ["seedling", "sapling"] else 6
			var hb := 8.8 * sc
			for ci: int in range(culms):
				var ca := float(ci) / float(culms) * TAU + rng.next() * 0.4
				var off := (0.14 + 0.18 * float(ci % 2)) * sc
				var arch := (0.85 + 0.45 * rng.next()) * sc
				var ch := hb * (0.78 + 0.26 * rng.next())
				var p0 := Vector3(cos(ca) * off, -0.10, sin(ca) * off)
				var p1 := Vector3(cos(ca) * (off + arch * 0.25), ch * 0.42, sin(ca) * (off + arch * 0.25))
				var p2 := Vector3(cos(ca) * (off + arch * 0.68), ch * 0.78, sin(ca) * (off + arch * 0.68))
				var p3 := Vector3(cos(ca) * (off + arch), ch, sin(ca) * (off + arch))
				var rb := 0.065 * maxf(0.45, sc)
				_add_limb(Bw, [p0, p1, p2, p3], [rb, rb * 0.85, rb * 0.58, rb * 0.24], 6, Color.WHITE)
				_add_dome_pad(Bl, p2, 0.68 * sc, 0.34 * sc, 3, 7, Color(0.66, 0.92, 0.52), Color(0.42, 0.70, 0.34), CELL_FULL)
				_add_dome_pad(Bl, p3, 0.82 * sc, 0.38 * sc, 3, 7, Color(0.74, 0.96, 0.56), Color(0.46, 0.74, 0.36), CELL_FULL)

		"temple_cedar":
			# Himalayan Pagoda Cedar: tall straight red-barked trunk with horizontal layered emerald pagoda shelves
			mat_w = mats["bark_cedar"]
			mat_l = mats["leaf_cedar"]
			var ht := 12.8 * sc
			var rt := 0.36 * sc
			_add_limb(Bw, [Vector3(0, -0.18, 0), Vector3(0, ht * 0.45, 0), Vector3(0, ht, 0)], [rt * 1.35, rt * 0.75, rt * 0.12], 8, Color.WHITE)
			var shelves := 4 if stg in ["seedling", "sapling"] else 7
			for si: int in range(shelves):
				var u := float(si) / float(maxi(1, shelves - 1))
				var sy := ht * lerpf(0.24, 0.95, u)
				var sr := (2.9 * (1.0 - u * 0.70) + 0.45) * sc
				var sa := float(si) * 2.1
				var off_v := Vector3(cos(sa) * sr * 0.35, sy, sin(sa) * sr * 0.35)
				_add_limb(Bw, [Vector3(0, sy, 0), off_v * Vector3(1.8, 1.0, 1.8)], [rt * 0.28, rt * 0.06], 5, Color.WHITE)
				_add_dome_pad(Bl, off_v, sr * 0.82, sr * 0.24, 3, 9, Color(0.46, 0.72, 0.48), Color(0.24, 0.44, 0.28), CELL_FULL)

		"opal_cane":
			# High Rift Opal Cane: luminous opaline-silica jointed culms rising from hot sinter aprons with pale mineral plumes
			mat_w = mats["bark_opal_cane"]
			mat_l = mats["leaf_opal_plume"]
			var canes := 3 if stg in ["seedling", "sapling"] else 5
			var ho := 5.4 * sc
			for ci2: int in range(canes):
				var ca2 := float(ci2) / float(canes) * TAU + 0.5
				var ro := (0.12 + 0.16 * float(ci2 % 2)) * sc
				var lean2 := (0.42 + 0.25 * rng.next()) * sc
				var ch2 := ho * (0.76 + 0.28 * rng.next())
				var b0 := Vector3(cos(ca2) * ro, -0.10, sin(ca2) * ro)
				var b1 := Vector3(cos(ca2) * (ro + lean2 * 0.45), ch2 * 0.55, sin(ca2) * (ro + lean2 * 0.45))
				var b2 := Vector3(cos(ca2) * (ro + lean2), ch2, sin(ca2) * (ro + lean2))
				var rc2 := 0.075 * maxf(0.45, sc)
				_add_limb(Bw, [b0, b1, b2], [rc2 * 1.2, rc2 * 0.85, rc2 * 0.35], 7, Color(0.92, 0.98, 0.96))
				_add_crossed_sprig(Bl, b2 - Vector3(0, 0.15 * sc, 0), Vector3(cos(ca2) * 0.25, 1.0, sin(ca2) * 0.25), 0.75 * sc, 1.15 * sc, CELL_FULL, Color(0.84, 0.96, 0.94), Color(1.02, 0.94, 0.82), ca2)

		"cold_hearth_spindle":
			# Cold-Hearth Thermal Spindle (+4,330 m `oidong/hearths` & `highrift/valley` vent rims): geyserite foot + radiator fan crown
			mat_w = mats["bark_hearth"]
			mat_l = mats["leaf_hearth_fin"]
			var hs := 3.6 * sc
			var rs := 0.24 * sc
			_add_limb(Bw, [Vector3(0, -0.14, 0), Vector3(0, hs * 0.35, 0), Vector3(0, hs * 0.85, 0)], [rs * 1.65, rs * 0.95, rs * 0.45], 8, Color(0.94, 0.88, 0.78))
			_add_cup_bloom(Bl, Vector3(0, hs * 0.78, 0), 1.35 * sc, 0.65 * sc, 7, Color(0.88, 0.48, 0.22), Color(0.24, 0.20, 0.22))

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
			mat_w = mats["leaf_bamboo"]
			mat_l = mats["leaf_snow_lotus"]
			var sn_sc := maxf(0.45, sc)
			_add_dome_pad(Bw, Vector3(0, 0.02, 0), 0.34 * sn_sc, 0.08 * sn_sc, 2, 9, Color(0.44, 0.62, 0.42), Color(0.32, 0.48, 0.34), CELL_FULL)
			_add_cup_bloom(Bl, Vector3(0, 0.05, 0), 0.26 * sn_sc, 0.30 * sn_sc, 8, Color(0.56, 0.38, 0.62), Color(0.94, 0.98, 0.88))

		"geyserite_beadcap":
			# High Rift Bead-Cap Silica Clusters & Cinnabar-Amber Sinter Cushion
			mat_w = mats["bark_opal_cane"]
			mat_l = mats["leaf_larch_gold"]
			var gb_sc := maxf(0.45, sc)
			_add_dome_pad(Bl, Vector3(0, 0.02, 0), 0.48 * gb_sc, 0.14 * gb_sc, 3, 9, Color(0.92, 0.52, 0.24), Color(0.68, 0.34, 0.18), CELL_FULL)
			for bi2: int in range(4):
				var ba2 := float(bi2) * 1.57 + 0.3
				var bx2 := cos(ba2) * 0.16 * gb_sc
				var bz2 := sin(ba2) * 0.16 * gb_sc
				_add_dome_pad(Bw, Vector3(bx2, 0.14 * gb_sc, bz2), 0.11 * gb_sc, 0.14 * gb_sc, 3, 8, Color(0.96, 0.98, 0.96), Color(0.78, 0.86, 0.88), CELL_FULL)

		_:
			# `himalayan_blue_poppy`: Shangri-La Sky-Blue Meconopsis Poppies & Emerald Alpine Cushion
			mat_w = mats["leaf_bamboo"]
			mat_l = mats["leaf_snow_lotus"]
			var pp_sc := maxf(0.45, sc)
			_add_dome_pad(Bw, Vector3(0, 0.02, 0), 0.40 * pp_sc, 0.12 * pp_sc, 2, 8, Color(0.42, 0.70, 0.38), Color(0.28, 0.52, 0.28), CELL_FULL)
			for fi: int in range(3):
				var fa := float(fi) * 2.09 + 0.2
				var fx := cos(fa) * 0.14 * pp_sc
				var fz := sin(fa) * 0.14 * pp_sc
				var fh := (0.28 + 0.08 * float(fi % 2)) * pp_sc
				_add_limb(Bw, [Vector3(fx * 0.4, 0.02, fz * 0.4), Vector3(fx, fh, fz)], [0.012, 0.008], 4, Color(0.38, 0.62, 0.34))
				_add_cup_bloom(Bl, Vector3(fx, fh, fz), 0.11 * pp_sc, 0.08 * pp_sc, 5, Color(0.96, 0.88, 0.34), Color(0.28, 0.64, 0.98))

	return _finish_two_surface_mesh(Bw, mat_w, Bl, mat_l)
