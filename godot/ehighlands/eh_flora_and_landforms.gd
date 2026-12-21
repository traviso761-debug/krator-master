extends RefCounted
## East Highlands (`ehighlands`) 15-Species x 5-Stage NE Gas-Giant-Phototropic Botanical Builder,
## Sun-Backlit `glasstower` Chemistry (`wormwick` rings + overhang `tower-honey` combs),
## 3-Morph `combed_fir` Treeline Transect, `Mother Cushion` 1K Upgrade, Listric Scarp Waterfalls &
## `lesser` Hydrothermal Fumarole Oases (`godot/ehighlands/eh_flora_and_landforms.gd`).
##
## Enforces every botanical, phototropic & geological law from `biomes/ehighlands/NOTES.md` & `PLAN*.md`:
##   1. Universal NE Gas-Giant Phototropism (`azimuth 58-61 deg`, `G = Vector2(0.866025, -0.500000)`):
##      Every prototype leans / elongates its crown along local `+X`; placed with `yaw = PI / 6.0 +/- 0.22`,
##      so local `+X` maps to `(cos(PI/6), 0, -sin(PI/6)) = (+0.866, 0, -0.500)` (`<= 14 deg` of `+G`!).
##   2. Strictly `0.0` biological night glow across all 7 stations (`glasstower` creamy bracts use
##      daytime-only sun-forward-scattering translucency `day_sun_w`, dropping to `0.0` at night!).
##   3. `lesser` Caldera Law: `100%` barren ash/scoria/snow outside `lesser_warm_at(x, z) > 0.16`
##      around the 6 cone fumaroles (`CONE = (260, 140)`).
##   4. `glasstower` ecological triad: `wormwick` caterpillar-fungus fruiting bodies strictly `3-22 m`
##      from mature/veteran `eh_glasstower` stands, and golden D-shaped `tower-honey` combs welded
##      inside vesicular basalt tor overhangs (`r_embed` anchored, zero floating!).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const NaSharedFlora := preload("res://nw_arch_region/na_shared_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

# Gas-Giant horizontal bearing (`azimuth 60 deg` clockwise from North `-Z` -> `+0.866 X, -0.500 Z`)
const GIANT_DIR_XZ: Vector2 = Vector2(0.8660254, -0.5000000)
# `Basis(Vector3.UP, +PI / 6.0) * Vector3.RIGHT == Vector3(+0.8660254, 0.0, -0.5000000)`!
const GIANT_YAW_RAD: float = PI / 6.0

const STAGE_SCALES: Array[float] = [0.28, 0.50, 0.76, 1.04, 1.25]

const ALL_SPECIES: Array[String] = [
	"eh_poured_cushion",
	"eh_woolback",
	"eh_thorn_cushion",
	"eh_vigil_spike",
	"eh_glasstower",
	"eh_hoar_cereus",
	"eh_paramo_frailejon",
	"eh_highland_fungoid",
	"eh_ragbark",
	"eh_combed_laurel",
	"eh_cloud_treefern",
	"eh_combed_beech",
	"eh_combed_fir",
	"eh_scarp_wax_palm",
	"eh_wormwick",
]

const TREE_SPECIES: Array[String] = [
	"eh_vigil_spike",
	"eh_glasstower",
	"eh_paramo_frailejon",
	"eh_ragbark",
	"eh_combed_laurel",
	"eh_cloud_treefern",
	"eh_combed_beech",
	"eh_combed_fir",
	"eh_scarp_wax_palm",
]


static func sm01(e0: float, e1: float, x: float) -> float:
	if absf(e1 - e0) < 1e-9:
		return 1.0 if x >= e1 else 0.0
	var t := clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func lesser_vents() -> Array[Vector3]:
	## 6 cone fumaroles inside `lesser` `box = [48, -80, 528, 400]` (`CONE = (260, 140, cr=95)`): `(x, z, k)`.
	var out: Array[Vector3] = [Vector3(260.0, 140.0, 1.0)]
	for i: int in range(5):
		var a := float(i) * TAU / 5.0 + 0.32
		out.append(Vector3(260.0 + cos(a) * 76.0, 140.0 + sin(a) * 76.0, 0.62 + 0.08 * float(i % 2)))
	return out


static func lesser_warm_at(x: float, z: float) -> float:
	var best := 0.0
	var p := Vector2(x, z)
	for v: Vector3 in lesser_vents():
		var r0 := 42.0 + 68.0 * v.z
		var d := p.distance_to(Vector2(v.x, v.y))
		if d < r0:
			best = maxf(best, sm01(r0, r0 * 0.18, d))
	return best


static func giant_oriented_xform(px: float, py: float, pz: float, nrm: Vector3, yaw_jitter: float, sc: float, slope_align: float = 0.14) -> Dictionary:
	## Returns `{"xform": Transform3D, "lean_xz": Vector2}` aligned to the NE Gas-Giant bearing (`GIANT_YAW_RAD +/- yaw_jitter`).
	var yaw := GIANT_YAW_RAD + clampf(yaw_jitter, -0.24, 0.24)
	var up := Vector3.UP.lerp(nrm, clampf(slope_align, 0.0, 1.0)).normalized()
	# Local `+X` points toward `(cos(yaw), 0, -sin(yaw))` (~NE Gas Giant!)
	var x_raw := Vector3(cos(yaw), 0.0, -sin(yaw))
	var z_ax := x_raw.cross(up).normalized()
	var x_ax := up.cross(z_ax).normalized()
	return {
		"xform": Transform3D(Basis(x_ax * sc, up * sc, z_ax * sc), Vector3(px, py, pz)),
		"lean_xz": Vector2(x_ax.x, x_ax.z).normalized(),
	}


static func _mat(mats: Dictionary, key: String) -> Material:
	if mats.has(key) and mats[key] != null:
		return mats[key] as Material
	return mats.get("bark_gnarled", null) as Material


static func _commit_dual(st_b: SurfaceTool, mat_b: Material, has_b: bool, st_l: SurfaceTool, mat_l: Material, has_l: bool) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if has_b:
		st_b.index()
		st_b.commit(mesh)
		if mat_b != null and mesh.get_surface_count() > 0:
			mesh.surface_set_material(mesh.get_surface_count() - 1, mat_b)
	if has_l:
		st_l.index()
		st_l.commit(mesh)
		if mat_l != null and mesh.get_surface_count() > 0:
			mesh.surface_set_material(mesh.get_surface_count() - 1, mat_l)
	return mesh


static func _add_asymmetric_ne_cushion(
	st: SurfaceTool,
	rx: float,
	ry: float,
	rz: float,
	ne_shift: float,
	col_bot: Color,
	col_ne: Color,
	r_segs: int = 16,
	v_rings: int = 7,
	seed_salt: int = 11
) -> void:
	## Multi-lobed `Azorella` / `Raoulia` bolster dome whose apex shifts toward `+X` (NE Gas Giant!)
	## and whose `+X` sun/giant face blooms brighter!
	for iv: int in range(v_rings):
		var v0 := float(iv) / float(v_rings)
		var v1 := float(iv + 1) / float(v_rings)
		var p0 := v0 * PI * 0.5
		var p1 := v1 * PI * 0.5
		var sh0 := sin(p0) * ne_shift
		var sh1 := sin(p1) * ne_shift
		for ir: int in range(r_segs):
			var a0 := float(ir) * TAU / float(r_segs)
			var a1 := float(ir + 1) * TAU / float(r_segs)
			var lob0 := 1.0 + 0.12 * sin(a0 * 5.0 + float(seed_salt)) + 0.06 * cos(a0 * 3.0 + v0 * 4.0)
			var lob1 := 1.0 + 0.12 * sin(a1 * 5.0 + float(seed_salt)) + 0.06 * cos(a1 * 3.0 + v1 * 4.0)
			var q00 := Vector3(sh0 + cos(a0) * cos(p0) * rx * lob0, -0.14 * (1.0 - v0) + sin(p0) * ry, sin(a0) * cos(p0) * rz * lob0)
			var q10 := Vector3(sh0 + cos(a1) * cos(p0) * rx * lob1, -0.14 * (1.0 - v0) + sin(p0) * ry, sin(a1) * cos(p0) * rz * lob1)
			var q01 := Vector3(sh1 + cos(a0) * cos(p1) * rx * lob0, -0.14 * (1.0 - v1) + sin(p1) * ry, sin(a0) * cos(p1) * rz * lob0)
			var q11 := Vector3(sh1 + cos(a1) * cos(p1) * rx * lob1, -0.14 * (1.0 - v1) + sin(p1) * ry, sin(a1) * cos(p1) * rz * lob1)
			var ne_w0 := clampf(0.5 + 0.5 * cos(a0), 0.0, 1.0) * v0
			var ne_w1 := clampf(0.5 + 0.5 * cos(a1), 0.0, 1.0) * v1
			var c00 := col_bot.lerp(col_ne, clampf(v0 * 0.65 + ne_w0 * 0.45, 0.0, 1.0))
			var c11 := col_bot.lerp(col_ne, clampf(v1 * 0.65 + ne_w1 * 0.45, 0.0, 1.0))
			var fn := (q01 - q00).cross(q10 - q00).normalized()
			for tri: Array in [
				[q00, q01, q10, c00, c11, c00],
				[q10, q01, q11, c00, c11, c11],
			]:
				for k: int in range(3):
					var vp: Vector3 = tri[k]
					st.set_color(tri[3 + k] as Color)
					st.set_normal(fn)
					st.set_uv(Vector2(vp.x * 0.55, vp.z * 0.55))
					st.add_vertex(vp)


static func _add_ne_combed_tree(
	st_b: SurfaceTool,
	st_l: SurfaceTool,
	h_tot: float,
	r_base: float,
	sc: float,
	stage_idx: int,
	bark_c0: Color,
	bark_c1: Color,
	leaf_c0: Color,
	leaf_c1: Color,
	cols_n: int,
	rows_n: int,
	card_w: float,
	card_h: float,
	ne_bend_m: float,
	with_epiphytes: bool,
	seed_salt: int
) -> void:
	## Windward East Scarp combed tree (`eh_combed_laurel`, `eh_combed_beech`, `eh_ragbark`):
	## Trunk sweeps smoothly toward `+X` (NE Gas Giant), NE boughs extend `70%` longer than SW boughs,
	## and when `with_epiphytes == true`, NE-facing bromeliad rosettes & hanging moss beards anchor directly to bough vertices!
	var p0 := Vector3(0.0, -0.34, 0.0)
	var p1 := Vector3(ne_bend_m * 0.25, h_tot * 0.28, 0.0)
	var p2 := Vector3(ne_bend_m * 0.72, h_tot * 0.58, 0.04 * sc)
	var p3 := Vector3(ne_bend_m * 1.15, h_tot * 0.82, 0.0)
	NaSharedFlora.add_tube(
		st_b, [p0, p1, p2, p3],
		[r_base * 1.45, r_base * 0.96, r_base * 0.62, r_base * 0.28],
		[bark_c0.darkened(0.15), bark_c0, bark_c1, bark_c1], 8
	)
	var n_b := 6 + mini(stage_idx, 3)
	for bi: int in range(n_b):
		var raw_a := (float(bi) / float(n_b)) * TAU + 0.25
		# Bias azimuths toward `+X` (NE Gas Giant) and lengthen `+X` boughs 1.7x vs SW boughs!
		var ne_align := 0.5 + 0.5 * cos(raw_a)
		var dir_xz := Vector2(cos(raw_a) * 0.68 + 0.48, sin(raw_a) * 0.82).normalized()
		var uf := float(bi) / float(maxi(1, n_b - 1))
		var b_anc := p1.lerp(p3, uf)
		var len_b := h_tot * (0.24 + 0.18 * ne_align)
		var b_mid := b_anc + Vector3(dir_xz.x * len_b * 0.56, len_b * 0.22, dir_xz.y * len_b * 0.56)
		var b_tip := b_anc + Vector3(dir_xz.x * len_b, len_b * 0.34, dir_xz.y * len_b)
		NaSharedFlora.add_tube(st_b, [b_anc, b_mid, b_tip], [r_base * 0.36, r_base * 0.20, r_base * 0.06], [bark_c0, bark_c1, bark_c1], 5)

		NaSharedFlora._add_atlas_spray(
			st_l, b_mid.lerp(b_tip, 0.45), Vector3(dir_xz.x, 0.24, dir_xz.y),
			card_w * sc, card_h * sc, 3, 0.58, 0.12,
			leaf_c0, leaf_c1, cols_n, rows_n, bi, false, seed_salt + bi * 19, 0.18
		)
		NaSharedFlora._add_atlas_spray(
			st_l, b_tip, Vector3(dir_xz.x, 0.18, dir_xz.y),
			card_w * 0.92 * sc, card_h * 0.92 * sc, 3, 0.52, 0.14,
			leaf_c0, leaf_c1.lightened(0.05), cols_n, rows_n, bi + 1, false, seed_salt + bi * 31, 0.20
		)

		if with_epiphytes and stage_idx >= 2 and dir_xz.x > 0.15:
			# NE-facing bromeliad epiphyte rosette perched directly on `b_mid` + hanging cloud-moss beard!
			NaSharedFlora._add_mound_dome(
				st_b, b_mid + Vector3(0.0, 0.06 * sc, 0.0), 0.22 * sc, 0.18 * sc, 0.22 * sc,
				Color(0.32, 0.42, 0.22), Color(0.76, 0.28, 0.22), 7, 3
			)
			NaSharedFlora.add_tube(
				st_b,
				[b_mid, b_mid + Vector3(0.06 * sc, -0.65 * sc, 0.0), b_mid + Vector3(0.12 * sc, -1.35 * sc, 0.0)],
				[0.08 * sc, 0.05 * sc, 0.015 * sc],
				[Color(0.38, 0.48, 0.32), Color(0.46, 0.56, 0.38), Color(0.54, 0.64, 0.46)], 4
			)

	NaSharedFlora._add_atlas_spray(
		st_l, p3, Vector3(0.55, 0.84, 0.0),
		card_w * 1.12 * sc, card_h * 1.08 * sc, 4, 0.68, 0.10,
		leaf_c0, leaf_c1.lightened(0.06), cols_n, rows_n, stage_idx, false, seed_salt + 97, 0.16
	)


static func build_fir_morph_stage_mesh(morph: int, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	## 3-morph cold-gradient `eh_combed_fir`:
	##   `morph == 0`: Upright sheltered montane fir with subtle `+X` (NE) crown lean
	##   `morph == 1`: Wind-flagged treeline fir — bare weatherbeaten `-X` (SW) trunk, banner branches streaming `+X` (NE)!
	##   `morph == 2`: Prostrate `2:1` `+X` (NE)-stretched subalpine krummholz mat!
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat_b := _mat(mats, "bark_conifer")
	var mat_l := _mat(mats, "leaf_fir")

	if morph == 2:
		# Prostrate 2:1 NE-elongated krummholz cushion-shrub!
		var len_k := 3.4 * sc
		var h_k := 1.35 * sc
		NaSharedFlora.add_tube(
			st_b,
			[Vector3(-0.25 * sc, -0.24, 0.0), Vector3(len_k * 0.42, h_k * 0.52, 0.0), Vector3(len_k, h_k * 0.68, 0.0)],
			[0.24 * sc, 0.16 * sc, 0.05 * sc],
			[Color(0.32, 0.26, 0.22), Color(0.42, 0.34, 0.28), Color(0.48, 0.40, 0.34)], 6
		)
		for ki: int in range(6 + stage_idx):
			var uk := float(ki) / float(maxi(1, 5 + stage_idx))
			var za := (float(ki % 3) - 1.0) * 0.55 * sc
			var piv := Vector3(lerpf(0.0, len_k * 0.92, uk), h_k * lerpf(0.35, 0.68, uk), za * 0.4)
			NaSharedFlora._add_atlas_spray(
				st_l, piv, Vector3(0.88, 0.32, za * 0.35),
				1.65 * sc, 1.55 * sc, 3, 0.54, 0.08,
				Color(0.13, 0.30, 0.19), Color(0.22, 0.42, 0.26),
				3, 3, ki, false, 1200 + ki * 17, 0.14
			)
		return _commit_dual(st_b, mat_b, true, st_l, mat_l, true)

	var hf := (15.5 if morph == 0 else 10.2) * sc
	var rf := (0.40 if morph == 0 else 0.34) * sc
	var ne_lean := (0.95 if morph == 0 else 2.25) * sc
	NaSharedFlora.add_tube(
		st_b,
		[
			Vector3(0.0, -0.34, 0.0),
			Vector3(ne_lean * 0.22, hf * 0.32, 0.0),
			Vector3(ne_lean * 0.64, hf * 0.68, 0.0),
			Vector3(ne_lean, hf, 0.0),
		],
		[rf * 1.38, rf * 0.88, rf * 0.48, rf * 0.10],
		[Color(0.30, 0.24, 0.20), Color(0.40, 0.32, 0.27), Color(0.46, 0.38, 0.32), Color(0.50, 0.42, 0.36)], 8
	)
	var n_wh := 7 + stage_idx * 2
	for wi: int in range(n_wh):
		var uw := float(wi) / float(maxi(1, n_wh - 1))
		var wy := hf * lerpf(0.26 if morph == 0 else 0.38, 0.95, uw)
		var wx := ne_lean * pow(uw, 1.15)
		var n_arms := 4 if morph == 0 else 2
		for ai: int in range(n_arms):
			var aa: float
			if morph == 1:
				# Flagged morph: strictly streaming downwind/giant-ward (`+X` +/- 0.42 rad), bare SW trunk!
				aa = (-0.38 + float(ai) * 0.76) + 0.12 * sin(float(wi))
			else:
				aa = float(ai) * TAU / 4.0 + float(wi) * 0.65
			var ne_bonus := 1.35 if cos(aa) > 0.0 else 0.78
			var al := hf * lerpf(0.24, 0.07, uw) * ne_bonus
			var p_a := Vector3(wx, wy, 0.0)
			var p_b := p_a + Vector3(cos(aa) * al, -al * 0.12, sin(aa) * al)
			NaSharedFlora.add_tube(st_b, [p_a, p_b], [rf * 0.22 * (1.0 - 0.5 * uw), rf * 0.05], [Color(0.38, 0.30, 0.26), Color(0.44, 0.36, 0.30)], 4)
			NaSharedFlora._add_atlas_spray(
				st_l, p_a.lerp(p_b, 0.42), Vector3(cos(aa), 0.08, sin(aa)),
				2.35 * sc * (1.05 - 0.48 * uw), 2.15 * sc * (1.05 - 0.45 * uw),
				3, 0.52, 0.10, Color(0.12, 0.29, 0.18), Color(0.21, 0.41, 0.26),
				3, 3, wi + ai, false, 1300 + wi * 13 + ai, 0.14
			)
	return _commit_dual(st_b, mat_b, true, st_l, mat_l, true)


static func build_species_stage_mesh(species: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mat_b := _mat(mats, "bark_gnarled")
	var mat_l := _mat(mats, "leaf_laurel")
	var has_b := false
	var has_l := false

	match species:
		"eh_poured_cushion":
			# Vivid emerald Azorella bolster (`1.4..3.2 m` across) with peak shifted `+X` (NE) & tiny star-blossom stipple!
			mat_b = _mat(mats, "cushion_pbr")
			has_b = true
			_add_asymmetric_ne_cushion(
				st_b, 1.35 * sc, 0.58 * sc, 1.18 * sc, 0.36 * sc,
				Color(0.18, 0.38, 0.16), Color(0.34, 0.62, 0.24), 16, 7, 17 + stage_idx
			)

		"eh_woolback":
			# Silvery-cream Raoulia vegetable-sheep bolster dome shifted `+X` (NE)!
			mat_b = _mat(mats, "woolback_pbr")
			has_b = true
			_add_asymmetric_ne_cushion(
				st_b, 1.18 * sc, 0.54 * sc, 1.04 * sc, 0.32 * sc,
				Color(0.58, 0.56, 0.50), Color(0.86, 0.84, 0.78), 16, 7, 43 + stage_idx
			)

		"eh_thorn_cushion":
			# Amber-olive spiny Chuquiraga dome (`+X` NE-shifted) crowned with orange-gold flower tufts on its NE face!
			mat_b = _mat(mats, "cushion_pbr")
			mat_l = _mat(mats, "leaf_anemone")
			has_b = true
			has_l = true
			_add_asymmetric_ne_cushion(
				st_b, 0.96 * sc, 0.48 * sc, 0.88 * sc, 0.26 * sc,
				Color(0.32, 0.34, 0.16), Color(0.56, 0.46, 0.18), 14, 6, 71 + stage_idx
			)
			for ti: int in range(4):
				var ta := -0.8 + float(ti) * 0.52
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(0.34 * sc + cos(ta) * 0.28 * sc, 0.36 * sc, sin(ta) * 0.28 * sc),
					Vector3(0.55, 0.84, sin(ta) * 0.3), 0.36 * sc, 0.38 * sc, 2, 0.42, 0.06,
					Color(0.76, 0.42, 0.12), Color(0.96, 0.68, 0.18), 3, 3, ti, false, 200 + ti, 0.12
				)

		"eh_vigil_spike":
			# Monocarpic 6-10 m Puya raimondii giant rosette + `+X` (NE)-tilted flower spike!
			# Stages 0-1: vegetative spiked rosette; Stages 2-3: creamy-gold flowering panicle spire; Stage 4: weathered russet-umber dry seed-panicle spire!
			var is_torch := (stage_idx == 4)
			mat_b = _mat(mats, "bark_gnarled")
			mat_l = _mat(mats, "leaf_strap")
			has_b = true
			has_l = true
			var h_sp := 6.6 * sc
			var ne_tip := 1.28 * sc
			# Dense 20-leaf spiny basal bromeliad rosette (`edge_fade_k = 0`)
			var n_bl := 20
			for bi: int in range(n_bl):
				var ba := float(bi) * TAU / float(n_bl) + 0.14
				var el := 0.18 + 0.34 * float(bi % 3)
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(0.0, (0.22 + 0.10 * float(bi % 3)) * sc, 0.0), Vector3(cos(ba), el, sin(ba)),
					0.56 * sc, 2.05 * sc, 2, 0.24, 0.14,
					Color(0.30, 0.23, 0.16) if is_torch else Color(0.24, 0.38, 0.18),
					Color(0.46, 0.36, 0.24) if is_torch else Color(0.46, 0.56, 0.24),
					3, 3, bi, false, 310 + bi, 0.22
				)
			if stage_idx >= 1:
				NaSharedFlora.add_tube(
					st_b,
					[Vector3(0.0, -0.24, 0.0), Vector3(ne_tip * 0.42, h_sp * 0.46, 0.0), Vector3(ne_tip, h_sp, 0.0)],
					[0.14 * sc, 0.095 * sc, 0.035 * sc],
					[
						Color(0.28, 0.22, 0.16) if is_torch else Color(0.38, 0.34, 0.22),
						Color(0.36, 0.28, 0.20) if is_torch else Color(0.56, 0.54, 0.36),
						Color(0.44, 0.35, 0.24) if is_torch else Color(0.76, 0.72, 0.48),
					],
					8
				)
				if stage_idx >= 2:
					# Clothe upper 68% of the monocarpic spike with 16 spiralling floral panicle sprays (`card.puya`)!
					for fi: int in range(16):
						var uf := float(fi) / 15.0
						var fp := Vector3(ne_tip * lerpf(0.26, 0.98, uf), h_sp * lerpf(0.28, 0.97, uf), 0.0)
						var fa := float(fi) * 2.39996
						var fr := (0.92 * sin(PI * clampf(0.18 + 0.78 * uf, 0.12, 0.95))) * sc
						NaSharedFlora._add_atlas_spray(
							st_l, fp, Vector3(cos(fa) * 0.88 + 0.18, 0.26, sin(fa) * 0.88),
							0.44 * sc, maxf(0.38 * sc, fr), 2, 0.42, 0.08,
							Color(0.38, 0.28, 0.18) if is_torch else Color(0.58, 0.62, 0.34),
							Color(0.54, 0.42, 0.26) if is_torch else Color(0.88, 0.82, 0.52),
							3, 3, fi, false, 360 + fi, 0.18
						)

		"eh_glasstower":
			# Signature 2.4-4.8 m translucent Rheum nobile pagoda cone tilted `14 deg` toward `+X` (NE Gas Giant)!
			# Surface 0: basal rhubarb rosette & woody rootstock; Surface 1: overlapping daytime sun-backlit creamy-amber bracts (`0` night glow!)
			mat_b = _mat(mats, "leaf_rheum")
			mat_l = _mat(mats, "glasstower_bract")
			has_b = true
			has_l = true
			var ht := 3.65 * sc
			var ne_t := 0.88 * sc
			for ri: int in range(9):
				var ra := float(ri) * TAU / 9.0 + 0.2
				NaSharedFlora._add_atlas_spray(
					st_b, Vector3(0.0, 0.08, 0.0), Vector3(cos(ra) * 0.88, 0.32, sin(ra) * 0.88),
					0.92 * sc, 1.08 * sc, 2, 0.22, 0.12,
					Color(0.22, 0.38, 0.16), Color(0.52, 0.26, 0.18), 3, 3, ri, false, 410 + ri, 0.18
				)
			# Tiered pagoda cone of imbricated translucent cream-amber bracts (`st_l`)!
			var n_tiers := 9 + stage_idx
			for ti2: int in range(n_tiers):
				var ut := float(ti2) / float(maxi(1, n_tiers - 1))
				var ctr := Vector3(ne_t * pow(ut, 1.08), 0.22 * sc + ht * ut, 0.0)
				var r_tier := lerpf(0.68, 0.09, pow(ut, 0.86)) * sc
				var h_tier := (ht / float(n_tiers)) * 1.62
				var n_br := 8
				for bi2: int in range(n_br):
					var ba2 := float(bi2) * TAU / float(n_br) + float(ti2) * 0.45
					var b_out := Vector3(cos(ba2), 0.20, sin(ba2)).normalized()
					var p_top := ctr + Vector3(cos(ba2) * r_tier * 0.46, h_tier * 0.65, sin(ba2) * r_tier * 0.46)
					var p_l := ctr + Vector3(cos(ba2 - 0.48) * r_tier, -h_tier * 0.35, sin(ba2 - 0.48) * r_tier)
					var p_r := ctr + Vector3(cos(ba2 + 0.48) * r_tier, -h_tier * 0.35, sin(ba2 + 0.48) * r_tier)
					var c_br := Color(0.66, 0.68, 0.44).lerp(Color(0.92, 0.86, 0.62), ut)
					for k: int in range(3):
						var vp2: Vector3 = [p_top, p_l, p_r][k]
						st_l.set_color(c_br)
						st_l.set_normal(b_out)
						st_l.set_uv(Vector2(float(k) * 0.5, ut))
						st_l.add_vertex(vp2)

		"eh_hoar_cereus":
			# White-woolly ribbed high-puna columnar cactus cluster leaning `+X` (NE)!
			mat_b = _mat(mats, "woolback_pbr")
			has_b = true
			var n_col := 2 + mini(stage_idx, 3)
			for ci: int in range(n_col):
				var ca := float(ci) * TAU / float(n_col) + 0.4
				var cd := (0.0 if ci == 0 else 0.26) * sc
				var ch := (2.1 if ci == 0 else (1.35 + 0.35 * float(ci % 2))) * sc
				var bx := cos(ca) * cd
				var bz := sin(ca) * cd
				NaSharedFlora.add_tube(
					st_b,
					[Vector3(bx, -0.22, bz), Vector3(bx + 0.18 * sc, ch * 0.52, bz), Vector3(bx + 0.42 * sc, ch, bz)],
					[0.20 * sc, 0.22 * sc, 0.15 * sc],
					[Color(0.52, 0.56, 0.48), Color(0.76, 0.78, 0.72), Color(0.90, 0.90, 0.86)], 9
				)

		"eh_paramo_frailejon":
			# Espeletia furry golden-tan marcescent leaf-skirt stem + lush silvery-sage terminal rosette & golden corymbs tilted `+X` (NE)!
			mat_b = _mat(mats, "woolback_pbr")
			mat_l = _mat(mats, "leaf_strap")
			has_b = true
			has_l = true
			var hf2 := 2.45 * sc
			var ne_f := 0.48 * sc
			NaSharedFlora.add_tube(
				st_b,
				[Vector3(0.0, -0.22, 0.0), Vector3(ne_f * 0.45, hf2 * 0.52, 0.0), Vector3(ne_f, hf2, 0.0)],
				[0.14 * sc, 0.16 * sc, 0.12 * sc],
				[Color(0.54, 0.44, 0.28), Color(0.70, 0.58, 0.38), Color(0.82, 0.72, 0.50)], 8
			)
			# Shaggy marcescent dry-leaf skirt tiers along stem (`st_l`)
			for sk_i: int in range(6):
				var usk := float(sk_i) / 5.0
				var sp_sk := Vector3(ne_f * lerpf(0.18, 0.82, usk), hf2 * lerpf(0.22, 0.80, usk), 0.0)
				var ska := float(sk_i) * 2.1
				NaSharedFlora._add_atlas_spray(
					st_l, sp_sk, Vector3(cos(ska) * 0.65, -0.45, sin(ska) * 0.65),
					0.42 * sc, 0.68 * sc, 2, 0.48, 0.08,
					Color(0.48, 0.38, 0.24), Color(0.66, 0.54, 0.34), 3, 3, sk_i, false, 500 + sk_i, 0.14
				)
			for li: int in range(18):
				var la := float(li) * TAU / 18.0
				var el_l := 0.22 + 0.28 * float(li % 3)
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(ne_f, hf2 - 0.05 * sc, 0.0), Vector3(cos(la) + 0.22, el_l, sin(la)),
					0.54 * sc, 1.24 * sc, 2, 0.22, 0.12,
					Color(0.56, 0.64, 0.50), Color(0.82, 0.86, 0.72), 3, 3, li, false, 510 + li, 0.18
				)

		"eh_highland_fungoid":
			# Non-emissive matte pale-ochre pleated native fungoid bolster (`0.0` emission!)
			mat_b = _mat(mats, "woolback_pbr")
			has_b = true
			var n_fg := 3 + mini(stage_idx, 2)
			for fgi: int in range(n_fg):
				var fga := float(fgi) * TAU / float(n_fg) + 0.3
				var fgd := (0.0 if fgi == 0 else 0.24) * sc
				var fgh := (0.62 if fgi == 0 else 0.44) * sc
				var fgp := Vector3(cos(fga) * fgd + 0.10 * sc, 0.0, sin(fga) * fgd)
				NaSharedFlora.add_tube(
					st_b, [fgp + Vector3(0, -0.14, 0), fgp + Vector3(0.08 * sc, fgh, 0)],
					[0.14 * sc, 0.10 * sc], [Color(0.58, 0.52, 0.42), Color(0.76, 0.70, 0.58)], 7
				)
				NaSharedFlora._add_mound_dome(
					st_b, fgp + Vector3(0.08 * sc, fgh - 0.04 * sc, 0),
					0.32 * sc, 0.18 * sc, 0.30 * sc, Color(0.62, 0.54, 0.40), Color(0.84, 0.76, 0.60), 10, 4
				)

		"eh_wormwick":
			# Prized dark-amber club-shaped Ophiocordyceps caterpillar-fungus stroma clusters (`3-22 m` around mature `glasstower`!)
			mat_b = _mat(mats, "bark_amber")
			has_b = true
			for wi2: int in range(5 + stage_idx):
				var wa := float(wi2) * TAU / float(5 + stage_idx) + 0.2
				var wd := (0.08 + 0.09 * float(wi2 % 3)) * sc
				var wh := (0.28 + 0.12 * float(wi2 % 2)) * sc
				var wp := Vector3(cos(wa) * wd, 0.0, sin(wa) * wd)
				NaSharedFlora.add_tube(
					st_b,
					[wp + Vector3(0, -0.08, 0), wp + Vector3(0.04 * sc, wh * 0.65, 0), wp + Vector3(0.09 * sc, wh, 0)],
					[0.028 * sc, 0.022 * sc, 0.036 * sc],
					[Color(0.28, 0.16, 0.08), Color(0.58, 0.30, 0.10), Color(0.84, 0.48, 0.14)], 6
				)

		"eh_ragbark":
			# Cinnamon peeling-bark Polylepis twisted timberline tree leaning `+X` (NE)!
			mat_b = _mat(mats, "bark_polylepis")
			mat_l = _mat(mats, "leaf_orchard")
			has_b = true
			has_l = true
			_add_ne_combed_tree(
				st_b, st_l, 6.4 * sc, 0.28 * sc, sc, stage_idx,
				Color(0.58, 0.28, 0.16), Color(0.76, 0.42, 0.24),
				Color(0.24, 0.38, 0.22), Color(0.38, 0.52, 0.32),
				3, 3, 1.95, 2.05, 1.45 * sc, false, 610 + stage_idx
			)

		"eh_combed_laurel":
			# Windward cloud-forest laurel with `70%` longer `+X` (NE) boughs, NE epiphyte gardens & hanging moss beards!
			mat_b = _mat(mats, "bark_mossy")
			mat_l = _mat(mats, "leaf_broad")
			has_b = true
			has_l = true
			_add_ne_combed_tree(
				st_b, st_l, 14.8 * sc, 0.44 * sc, sc, stage_idx,
				Color(0.36, 0.42, 0.32), Color(0.48, 0.54, 0.42),
				Color(0.16, 0.38, 0.19), Color(0.30, 0.54, 0.28),
				3, 3, 2.85, 2.95, 3.10 * sc, true, 710 + stage_idx
			)

		"eh_combed_beech":
			# Cool rainforest Nothofagus with dense micro-leaved horizontal tiers swept `+X` (NE) + moss beards!
			mat_b = _mat(mats, "bark_gnarled")
			mat_l = _mat(mats, "leaf_beech")
			has_b = true
			has_l = true
			_add_ne_combed_tree(
				st_b, st_l, 16.4 * sc, 0.48 * sc, sc, stage_idx,
				Color(0.42, 0.40, 0.38), Color(0.54, 0.52, 0.48),
				Color(0.20, 0.40, 0.18), Color(0.36, 0.56, 0.24),
				3, 3, 2.75, 2.85, 3.35 * sc, true, 810 + stage_idx
			)

		"eh_cloud_treefern":
			# Fibrous Dicksonia trunk curved `+X` (NE) with longer, flatter NE-reaching fronds (`edge_fade_k = 0`)!
			mat_b = _mat(mats, "bark_mossy")
			mat_l = _mat(mats, "leaf_fern")
			has_b = true
			has_l = true
			var htf := 5.6 * sc
			var ne_tf := 1.15 * sc
			NaSharedFlora.add_tube(
				st_b,
				[Vector3(0.0, -0.28, 0.0), Vector3(ne_tf * 0.42, htf * 0.52, 0.0), Vector3(ne_tf, htf, 0.0)],
				[0.28 * sc, 0.22 * sc, 0.18 * sc],
				[Color(0.28, 0.22, 0.16), Color(0.38, 0.30, 0.22), Color(0.46, 0.36, 0.26)], 8
			)
			var n_fr := 9 + mini(stage_idx, 3)
			for fi2: int in range(n_fr):
				var fa2 := float(fi2) * TAU / float(n_fr)
				var is_ne := cos(fa2) > 0.0
				var flen := (2.65 if is_ne else 1.85) * sc
				var el_f := 0.22 if is_ne else 0.48
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(ne_tf, htf - 0.06 * sc, 0.0), Vector3(cos(fa2), el_f, sin(fa2)),
					1.05 * sc, flen, 1, 0.20, 0.18,
					Color(0.18, 0.42, 0.20), Color(0.34, 0.60, 0.28),
					1, 1, 0, false, 910 + fi2 * 13, 0.28
				)

		"eh_scarp_wax_palm":
			# Slender Ceroxylon wax-ringed cloud-forest palm emerging above the scarp canopy & curving `+X` (NE)!
			mat_b = _mat(mats, "bark_palm")
			mat_l = _mat(mats, "leaf_palm")
			has_b = true
			has_l = true
			var hp := 18.5 * sc
			var ne_p := 2.95 * sc
			NaSharedFlora.add_tube(
				st_b,
				[
					Vector3(0.0, -0.34, 0.0),
					Vector3(ne_p * 0.25, hp * 0.34, 0.0),
					Vector3(ne_p * 0.66, hp * 0.68, 0.0),
					Vector3(ne_p, hp, 0.0),
				],
				[0.30 * sc, 0.23 * sc, 0.19 * sc, 0.15 * sc],
				[Color(0.68, 0.66, 0.62), Color(0.78, 0.76, 0.72), Color(0.84, 0.82, 0.78), Color(0.52, 0.64, 0.42)], 8
			)
			var n_pf := 10
			for pfi: int in range(n_pf):
				var pfa := float(pfi) * TAU / float(n_pf) + 0.15
				var p_len := (3.4 if cos(pfa) > 0.0 else 2.5) * sc
				NaSharedFlora._add_atlas_spray(
					st_l, Vector3(ne_p, hp - 0.08 * sc, 0.0), Vector3(cos(pfa) + 0.18, 0.26, sin(pfa)),
					1.25 * sc, p_len, 1, 0.18, 0.22,
					Color(0.18, 0.38, 0.20), Color(0.32, 0.54, 0.28),
					3, 3, pfi, false, 1010 + pfi * 17, 0.32
				)

		"eh_combed_fir":
			return build_fir_morph_stage_mesh(0, stage_idx, mats)

	return _commit_dual(st_b, mat_b, has_b, st_l, mat_l, has_l)


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(build_species_stage_mesh(sp, st_i, mats))
		out[sp] = stages
	# Additional wind-flagged (`eh_combed_fir_flagged`) & prostrate krummholz (`eh_combed_fir_krummholz`) morph prototypes!
	var fl_stages: Array[ArrayMesh] = []
	var kr_stages: Array[ArrayMesh] = []
	for st_i2: int in range(5):
		fl_stages.append(build_fir_morph_stage_mesh(1, st_i2, mats))
		kr_stages.append(build_fir_morph_stage_mesh(2, st_i2, mats))
	out["eh_combed_fir_flagged"] = fl_stages
	out["eh_combed_fir_krummholz"] = kr_stages
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("eh")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(out, KLPlantSwap.keys_for(lp_keys, "eh."), "eh", 7)
	return out


static func _in_keep_out(keep_outs: Array, x: float, z: float, pad: float = 2.0) -> bool:
	for ko_v: Variant in keep_outs:
		var ko: Array = ko_v
		var dx := x - float(ko[0])
		var dz := z - float(ko[1])
		var yaw := float(ko[4])
		var ca := cos(-yaw)
		var sa := sin(-yaw)
		var lx := absf(dx * ca + dz * sa)
		var lz := absf(-dx * sa + dz * ca)
		if lx <= float(ko[2]) + pad and lz <= float(ko[3]) + pad:
			return true
	return false


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	keep_outs: Array,
	cam_pos: Vector3,
	placed_out: Array[Dictionary]
) -> Dictionary:
	var flora_root := Node3D.new()
	flora_root.name = "Eh5StagePhototropicFlora"
	parent.add_child(flora_root)

	var bx: Vector4 = sampler.get("core_box")
	var buckets: Dictionary = {} # "proto_key|stage" -> Array[Transform3D]
	var sp_counts: Dictionary = {}
	var stage_counts: Array[int] = [0, 0, 0, 0, 0]
	var acc := {"trees": 0, "understory": 0, "lean_sum": 0.0, "lean_n": 0}
	var mature_glasstowers: Array[Vector3] = []

	var add_inst := func(proto_key: String, canon_sp: String, st_i: int, xf: Transform3D, lean_xz: Vector2, meta: Dictionary) -> void:
		var st_c := clampi(st_i, 0, 4)
		var bkey := proto_key + "|" + str(st_c)
		if not buckets.has(bkey):
			buckets[bkey] = []
		(buckets[bkey] as Array).append(xf)
		sp_counts[canon_sp] = int(sp_counts.get(canon_sp, 0)) + 1
		stage_counts[st_c] += 1
		if TREE_SPECIES.has(canon_sp):
			acc["trees"] = int(acc["trees"]) + 1
		else:
			acc["understory"] = int(acc["understory"]) + 1
		acc["lean_sum"] = float(acc["lean_sum"]) + lean_xz.dot(GIANT_DIR_XZ)
		acc["lean_n"] = int(acc["lean_n"]) + 1
		var rec := {
			"species": canon_sp,
			"proto": proto_key,
			"stage": st_c,
			"pos": xf.origin,
			"lean_dot_giant": lean_xz.dot(GIANT_DIR_XZ),
		}
		for mk: Variant in meta.keys():
			rec[mk] = meta[mk]
		placed_out.append(rec)

	var seed_base := KRand.cell(61138, station_id.hash(), 29)
	var cell_m := 11.5 if station_id == "lesser" else 13.5
	var nx := int(ceil((bx.z - bx.x - 24.0) / cell_m))
	var nz := int(ceil((bx.w - bx.y - 24.0) / cell_m))

	for iz: int in range(nz):
		for ix: int in range(nx):
			var hc := KRand.cell(seed_base + 110, ix, iz)
			var u0 := KRand.unit(hc)
			var u1 := KRand.unit(KRand.cell(hc, 3, 7))
			var u_pick := KRand.unit(KRand.cell(hc, 11, 17))
			var px := bx.x + 12.0 + (float(ix) + 0.15 + 0.70 * u0) * cell_m
			var pz := bx.y + 12.0 + (float(iz) + 0.15 + 0.70 * u1) * cell_m
			if px >= bx.z - 12.0 or pz >= bx.w - 12.0:
				continue
			if Vector2(px - cam_pos.x, pz - cam_pos.z).length() < 7.5:
				continue
			if _in_keep_out(keep_outs, px, pz, 2.5):
				continue
			# Keep `plateau`'s `Mother Cushion` footprint clear in NE corner (`x > 255, z < -575`)!
			if station_id == "plateau" and px > 255.0 and pz < -575.0:
				continue

			var py := float(sampler.call("terrain_h", px, pz))
			var wy := float(sampler.call("water_h", px, pz))
			if wy > -8500.0 and py <= wy + 0.38:
				continue
			var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
			if nrm.y < 0.62:
				continue

			var st_i := posmod(int(hc >> 3), 5)
			var yaw_jit := (u0 - 0.5) * 0.36
			var sc_j := lerpf(0.86, 1.16, u1)
			var gx := giant_oriented_xform(px, py, pz, nrm, yaw_jit, sc_j, 0.14)
			var xf: Transform3D = gx["xform"]
			var lean_xz: Vector2 = gx["lean_xz"]

			if station_id == "lesser":
				# STRICT `lesser` CALDERA LAW: `0` plants on cold barren ash/scoria (`warm <= 0.16` or inner `> 0.76` sulfur scald)!
				var warm := lesser_warm_at(px, pz)
				if warm <= 0.16 or warm > 0.76:
					continue
				var sp_ls: String
				if warm > 0.50:
					sp_ls = "eh_poured_cushion" if u_pick < 0.58 else "eh_woolback"
				elif warm > 0.30:
					sp_ls = "eh_woolback" if u_pick < 0.42 else ("eh_thorn_cushion" if u_pick < 0.78 else "eh_glasstower")
				else:
					sp_ls = "eh_poured_cushion" if u_pick < 0.52 else ("eh_highland_fungoid" if u_pick < 0.80 else "eh_glasstower")
				add_inst.call(sp_ls, sp_ls, st_i, xf, lean_xz, {"warm_01": warm})
				if sp_ls == "eh_glasstower" and st_i >= 3:
					mature_glasstowers.append(Vector3(px, py, pz))

			elif station_id == "plateau":
				var sp_pl: String
				if py < 231.0:
					# Moist `bofedal` cushion hollow & `glasstower` apron
					if u_pick < 0.38:
						sp_pl = "eh_poured_cushion"
					elif u_pick < 0.66:
						sp_pl = "eh_glasstower"
					elif u_pick < 0.84:
						sp_pl = "eh_paramo_frailejon"
					else:
						sp_pl = "eh_highland_fungoid"
				else:
					if u_pick < 0.20:
						sp_pl = "eh_poured_cushion"
					elif u_pick < 0.36:
						sp_pl = "eh_woolback"
					elif u_pick < 0.50:
						sp_pl = "eh_thorn_cushion"
					elif u_pick < 0.64:
						sp_pl = "eh_glasstower"
					elif u_pick < 0.75:
						sp_pl = "eh_vigil_spike"
					elif u_pick < 0.85:
						sp_pl = "eh_hoar_cereus"
					elif u_pick < 0.93:
						sp_pl = "eh_highland_fungoid"
					else:
						sp_pl = "eh_ragbark"
				add_inst.call(sp_pl, sp_pl, st_i, xf, lean_xz, {})
				if sp_pl == "eh_glasstower" and st_i >= 3:
					mature_glasstowers.append(Vector3(px, py, pz))

			elif station_id == "tiguantin":
				# Exhumed lower carbonate terraces & gully floor (`py < 2482 m`): cloud-forest laurels, treeferns, wax palms & frailejon;
				# Upper `tibasalt` sheet (`py >= 2482 m`): combed beech, fir, glasstower & cushions; NE megabreccia spur: ragbark & hoar cereus!
				var on_spur := Vector2(px - 180.3, pz + 10.6).length() < 95.0
				var sp_tg: String
				var proto_tg: String
				if on_spur:
					sp_tg = "eh_ragbark" if u_pick < 0.46 else ("eh_thorn_cushion" if u_pick < 0.70 else ("eh_hoar_cereus" if u_pick < 0.86 else "eh_vigil_spike"))
					proto_tg = sp_tg
				elif py < 2482.0:
					if u_pick < 0.34:
						sp_tg = "eh_combed_laurel"
					elif u_pick < 0.60:
						sp_tg = "eh_cloud_treefern"
					elif u_pick < 0.78:
						sp_tg = "eh_scarp_wax_palm"
					elif u_pick < 0.90:
						sp_tg = "eh_paramo_frailejon"
					else:
						sp_tg = "eh_highland_fungoid"
					proto_tg = sp_tg
				else:
					if u_pick < 0.36:
						sp_tg = "eh_combed_beech"
						proto_tg = sp_tg
					elif u_pick < 0.62:
						sp_tg = "eh_combed_fir"
						proto_tg = "eh_combed_fir_flagged"
					elif u_pick < 0.78:
						sp_tg = "eh_glasstower"
						proto_tg = sp_tg
					elif u_pick < 0.90:
						sp_tg = "eh_poured_cushion"
						proto_tg = sp_tg
					else:
						sp_tg = "eh_ragbark"
						proto_tg = sp_tg
				add_inst.call(proto_tg, sp_tg, st_i, xf, lean_xz, {})
				if sp_tg == "eh_glasstower" and st_i >= 3:
					mature_glasstowers.append(Vector3(px, py, pz))

			elif station_id == "face":
				var sp_fc: String
				if u_pick < 0.40:
					sp_fc = "eh_combed_laurel"
				elif u_pick < 0.68:
					sp_fc = "eh_cloud_treefern"
				elif u_pick < 0.84:
					sp_fc = "eh_scarp_wax_palm"
				elif u_pick < 0.93:
					sp_fc = "eh_ragbark"
				else:
					sp_fc = "eh_highland_fungoid"
				add_inst.call(sp_fc, sp_fc, st_i, xf, lean_xz, {})

			elif station_id == "mixed":
				var sp_mx: String
				if u_pick < 0.36:
					sp_mx = "eh_combed_beech"
				elif u_pick < 0.60:
					sp_mx = "eh_combed_laurel"
				elif u_pick < 0.78:
					sp_mx = "eh_cloud_treefern"
				elif u_pick < 0.88:
					sp_mx = "eh_combed_fir"
				elif u_pick < 0.94:
					sp_mx = "eh_scarp_wax_palm"
				else:
					sp_mx = "eh_poured_cushion"
				add_inst.call(sp_mx, sp_mx, st_i, xf, lean_xz, {})

			elif station_id == "montane":
				var sp_mn: String
				var proto_mn: String
				if u_pick < 0.36:
					sp_mn = "eh_combed_fir"
					proto_mn = "eh_combed_fir" if py < 264.0 else "eh_combed_fir_flagged"
				elif u_pick < 0.66:
					sp_mn = "eh_combed_beech"
					proto_mn = sp_mn
				elif u_pick < 0.82:
					sp_mn = "eh_ragbark"
					proto_mn = sp_mn
				elif u_pick < 0.92:
					sp_mn = "eh_paramo_frailejon"
					proto_mn = sp_mn
				else:
					sp_mn = "eh_glasstower"
					proto_mn = sp_mn
				add_inst.call(proto_mn, sp_mn, st_i, xf, lean_xz, {})
				if sp_mn == "eh_glasstower" and st_i >= 3:
					mature_glasstowers.append(Vector3(px, py, pz))

			else:
				# `treeline` (`y = 231.6 .. 306.5 m`): full 3-morph `eh_combed_fir` elevation gradient into alpine puna!
				var sp_tl: String
				var proto_tl: String
				if py < 254.0:
					# Sheltered lower belt: upright fir + combed beech + ragbark
					if u_pick < 0.52:
						sp_tl = "eh_combed_fir"
						proto_tl = "eh_combed_fir"
					elif u_pick < 0.80:
						sp_tl = "eh_combed_beech"
						proto_tl = sp_tl
					else:
						sp_tl = "eh_ragbark"
						proto_tl = sp_tl
				elif py < 278.0:
					# Mid wind-sheared treeline: NE-flagged banner fir + krummholz + frailejon + glasstower
					if u_pick < 0.46:
						sp_tl = "eh_combed_fir"
						proto_tl = "eh_combed_fir_flagged"
					elif u_pick < 0.70:
						sp_tl = "eh_combed_fir"
						proto_tl = "eh_combed_fir_krummholz"
					elif u_pick < 0.86:
						sp_tl = "eh_paramo_frailejon"
						proto_tl = sp_tl
					else:
						sp_tl = "eh_glasstower"
						proto_tl = sp_tl
				else:
					# Upper alpine fell (> 278 m): prostrate krummholz giving way to cushions, woolbacks, glasstower & vigil spikes!
					if u_pick < 0.24:
						sp_tl = "eh_combed_fir"
						proto_tl = "eh_combed_fir_krummholz"
					elif u_pick < 0.50:
						sp_tl = "eh_poured_cushion"
						proto_tl = sp_tl
					elif u_pick < 0.70:
						sp_tl = "eh_woolback"
						proto_tl = sp_tl
					elif u_pick < 0.86:
						sp_tl = "eh_glasstower"
						proto_tl = sp_tl
					else:
						sp_tl = "eh_vigil_spike"
						proto_tl = sp_tl
				add_inst.call(proto_tl, sp_tl, st_i, xf, lean_xz, {})
				if sp_tl == "eh_glasstower" and st_i >= 3:
					mature_glasstowers.append(Vector3(px, py, pz))

	# `glasstower` Chemistry Law: `eh_wormwick` caterpillar-fungus clusters strictly `3.5 .. 18.0 m` (< 22 m!) around mature/veteran `eh_glasstower`!
	for gi: int in range(mini(24, mature_glasstowers.size())):
		var gt := mature_glasstowers[gi]
		for wi: int in range(2):
			var hw := KRand.cell(seed_base + 880, gi, wi)
			var wa := KRand.unit(hw) * TAU
			var wr := lerpf(4.0, 16.5, KRand.unit(KRand.cell(hw, 2, 5))) # Strictly 4..16.5 m (< 22 m!)
			var wx := gt.x + cos(wa) * wr
			var wz := gt.z + sin(wa) * wr
			if wx <= bx.x + 8.0 or wx >= bx.z - 8.0 or wz <= bx.y + 8.0 or wz >= bx.w - 8.0:
				continue
			if station_id == "lesser" and lesser_warm_at(wx, wz) <= 0.16:
				continue
			var wy_w := float(sampler.call("water_h", wx, wz))
			var py_w := float(sampler.call("terrain_h", wx, wz))
			if wy_w > -8500.0 and py_w <= wy_w + 0.25:
				continue
			var gxw := giant_oriented_xform(wx, py_w, wz, Vector3.UP, 0.0, 1.0, 0.10)
			add_inst.call("eh_wormwick", "eh_wormwick", 2 + (wi % 3), gxw["xform"], gxw["lean_xz"], {"glasstower_dist_m": wr})

	# Materialize MultiMeshInstance3D batches
	for bkey: String in buckets.keys():
		var parts := bkey.split("|")
		var p_key := parts[0]
		var st_k := int(parts[1])
		var xforms: Array = buckets[bkey]
		if xforms.is_empty() or not protos.has(p_key):
			continue
		var stages_arr: Array = protos[p_key]
		var mesh: ArrayMesh = stages_arr[st_k]
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xforms.size()
		for idx: int in range(xforms.size()):
			mm.set_instance_transform(idx, xforms[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_" + p_key + "_s" + str(st_k)
		mmi.multimesh = mm
		mmi.set_meta("species", p_key)
		mmi.set_meta("stage", st_k)
		flora_root.add_child(mmi)

	return {
		"species_counts": sp_counts,
		"stage_counts": stage_counts,
		"trees": int(acc["trees"]),
		"understory": int(acc["understory"]),
		"mean_lean_dot_giant": (float(acc["lean_sum"]) / float(maxi(1, int(acc["lean_n"])))),
		"mature_glasstowers": mature_glasstowers,
	}


static func build_station_landforms(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	keep_outs: Array
) -> Dictionary:
	var root := Node3D.new()
	root.name = "EhGeologicalLandforms"
	parent.add_child(root)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var landform_count := 0
	var honey_combs: Array[Vector3] = []

	var rock_meshes: Array[ArrayMesh] = []
	for ri: int in range(4):
		rock_meshes.append(OrganicLoft.build_bevelled_rock_mesh(Vector3(1.2, 0.85, 1.0), 0.22, null, 6201 + ri * 41, 18, 12))

	var mat_bas := _mat(mats, "rock_basalt")
	var mat_bre := _mat(mats, "rock_breccia")
	var mat_sin := _mat(mats, "rock_sinter")
	var mat_hon := _mat(mats, "honey_comb")

	# 1. `plateau`: Sculpted 3D `Mother Cushion` Continuation Lobe bridging `(340..-640) -> (465..-735)` onto `FarTerrain`
	#    + 16 Vesicular Basalt Tors with welded overhang `tower-honey` combs!
	if station_id == "plateau":
		# Terrain-draped 3D `Mother Cushion` Continuation Lobe bridging `(352..-658) -> (468..-728)` onto `FarTerrain`!
		var mc_st := SurfaceTool.new()
		mc_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var mc_ctr := Vector2(404.0, -688.0)
		var mc_b := Basis(Vector3.UP, GIANT_YAW_RAD)
		var mc_rings := 12
		var mc_segs := 32
		for iv_m: int in range(mc_rings):
			var v0m := float(iv_m) / float(mc_rings)
			var v1m := float(iv_m + 1) / float(mc_rings)
			var p0m := v0m * PI * 0.5
			var p1m := v1m * PI * 0.5
			for ir_m: int in range(mc_segs):
				var a0m := float(ir_m) * TAU / float(mc_segs)
				var a1m := float(ir_m + 1) * TAU / float(mc_segs)
				var pts_m: Array = []
				for pair_m: Array in [[a0m, p0m, v0m], [a1m, p0m, v0m], [a0m, p1m, v1m], [a1m, p1m, v1m]]:
					var am := float(pair_m[0])
					var pm := float(pair_m[1])
					var vm := float(pair_m[2])
					var lob_m := 1.0 + 0.08 * sin(am * 5.0 + 3.0)
					var loc_v := Vector3(sin(pm) * 12.0 + cos(am) * cos(pm) * 66.0 * lob_m, 0.0, sin(am) * cos(pm) * 32.0 * lob_m)
					var w_v := mc_b * loc_v
					var wx_m := mc_ctr.x + w_v.x
					var wz_m := mc_ctr.y + w_v.z
					var gy_m := float(sampler.call("terrain_h", wx_m, wz_m))
					pts_m.append(Vector3(wx_m, gy_m - 0.55 * (1.0 - vm) + sin(pm) * 6.2, wz_m))
				var q00m: Vector3 = pts_m[0]
				var q10m: Vector3 = pts_m[1]
				var q01m: Vector3 = pts_m[2]
				var q11m: Vector3 = pts_m[3]
				var fn_m := (q01m - q00m).cross(q10m - q00m).normalized()
				for tri_m: Array in [[q00m, q01m, q10m], [q10m, q01m, q11m]]:
					for vp_m: Vector3 in tri_m:
						mc_st.set_color(Color.WHITE)
						mc_st.set_normal(fn_m)
						mc_st.set_uv(Vector2(vp_m.x * 0.42, vp_m.z * 0.42))
						mc_st.add_vertex(vp_m)
		mc_st.index()
		var mc_mi := MeshInstance3D.new()
		mc_mi.name = "MotherCushionFarContinuation"
		mc_mi.mesh = mc_st.commit()
		mc_mi.material_override = _mat(mats, "mother_cushion_triplanar")
		root.add_child(mc_mi)
		landform_count += 1

	# 2. `lesser`: 6 Active Hydrothermal Cone Fumaroles (`CONE = (260, 140)`), Shaded Non-Emissive Steam Plumes & Warm Acid Tarn!
	if station_id == "lesser":
		var vents := lesser_vents()
		for vi: int in range(vents.size()):
			var v := vents[vi]
			var vy := float(sampler.call("terrain_h", v.x, v.y))
			var mound := MeshInstance3D.new()
			mound.name = "LesserFumaroleSinterCone_" + str(vi)
			mound.mesh = rock_meshes[vi % 4]
			mound.material_override = mat_sin
			var ms := Vector3(3.4 * v.z + 1.4, 1.8 * v.z + 0.9, 3.2 * v.z + 1.4)
			mound.transform = Transform3D(Basis(Vector3.UP, float(vi) * 1.1).scaled(ms), Vector3(v.x, vy - 0.35 * ms.y, v.y))
			root.add_child(mound)
			landform_count += 1

			if mats.has("fumarole_steam"):
				var gp := GPUParticles3D.new()
				gp.name = "LesserFumaroleSteam_" + str(vi)
				gp.position = Vector3(v.x, vy + 0.8 * ms.y, v.y)
				gp.amount = 22
				gp.lifetime = 3.6
				var pm := ParticleProcessMaterial.new()
				pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
				pm.emission_sphere_radius = 1.2 * v.z
				pm.direction = Vector3(0.42, 1.0, -0.25)
				pm.spread = 22.0
				pm.initial_velocity_min = 1.1
				pm.initial_velocity_max = 2.6
				pm.gravity = Vector3(0.18, 0.35, -0.10)
				pm.scale_min = 2.8 * v.z + 1.2
				pm.scale_max = 6.2 * v.z + 2.0
				gp.process_material = pm
				var qm := QuadMesh.new()
				qm.size = Vector2(1.0, 1.0)
				qm.material = mats["fumarole_steam"] as Material
				gp.draw_pass_1 = qm
				root.add_child(gp)

		# Warm emerald-ochre volcanic crater acid pool disc nestled inside the cone crater (`260, 140`)!
		if mats.has("acid_pool_water"):
			var cyl_p := CylinderMesh.new()
			cyl_p.top_radius = 18.5
			cyl_p.bottom_radius = 16.0
			cyl_p.height = 0.25
			cyl_p.radial_segments = 28
			var pool_mi := MeshInstance3D.new()
			pool_mi.name = "LesserCraterWarmAcidPool"
			pool_mi.mesh = cyl_p
			pool_mi.material_override = mats["acid_pool_water"] as Material
			var py_c := float(sampler.call("terrain_h", 260.0, 140.0))
			pool_mi.position = Vector3(260.0, py_c + 0.45, 140.0)
			root.add_child(pool_mi)
			landform_count += 1

	# 3. Bevelled Vesicular Basalt / Megabreccia Tors across all 7 stations + Overhang `tower-honey` Combs on Puna/Montane Tors!
	var comb_mesh := CylinderMesh.new()
	comb_mesh.top_radius = 0.42
	comb_mesh.bottom_radius = 0.26
	comb_mesh.height = 0.58
	comb_mesh.radial_segments = 10

	var n_tors := 16
	for ti: int in range(n_tors):
		var ht := KRand.cell(6311 + station_id.hash(), ti, 7)
		var u0 := KRand.unit(ht)
		var u1 := KRand.unit(KRand.cell(ht, 3, 9))
		var tx := lerpf(bx.x + 32.0, bx.z - 32.0, u0)
		var tz := lerpf(bx.y + 32.0, bx.w - 32.0, u1)
		if _in_keep_out(keep_outs, tx, tz, 6.0):
			continue
		var ty := float(sampler.call("terrain_h", tx, tz))
		var wy := float(sampler.call("water_h", tx, tz))
		if wy > -8500.0 and ty < wy + 0.6:
			continue
		var sx := lerpf(2.6, 6.2, u0)
		var sy := lerpf(2.0, 4.8, u1)
		var sz := lerpf(2.4, 5.6, KRand.unit(KRand.cell(ht, 5, 13)))
		var sb := StaticBody3D.new()
		sb.name = "EhBevelledTorBody_" + str(ti)
		var tilt := Basis(Vector3.UP, u0 * TAU) * Basis(Vector3.FORWARD, -0.18) # Overhanging `+X` lee lip!
		sb.transform = Transform3D(tilt, Vector3(tx, ty - 0.36 * sy, tz))
		root.add_child(sb)
		var tmi := MeshInstance3D.new()
		tmi.mesh = rock_meshes[ti % 4]
		tmi.scale = Vector3(sx, sy, sz)
		tmi.material_override = mat_bas if station_id in ["plateau", "lesser", "tiguantin"] else mat_bre
		sb.add_child(tmi)
		landform_count += 1

		# Weld golden D-shaped `pallidine_cliff_bee` `tower-honey` combs directly into the tor's lee overhang (`ti < 5`)!
		if ti < 5 and station_id in ["plateau", "tiguantin", "montane", "treeline"]:
			for ci2: int in range(2):
				var cmi := MeshInstance3D.new()
				cmi.name = "PallidineTowerHoneyComb_" + str(ci2)
				cmi.mesh = comb_mesh
				cmi.material_override = mat_hon
				# Embedded inside rock radius (`0.34 * sx < 0.50 * sx`!) so zero gap exists from any angle!
				cmi.position = Vector3(0.32 * sx, 0.56 * sy, (float(ci2) - 0.5) * 0.65)
				cmi.scale = Vector3(0.55, 1.0, 1.0)
				sb.add_child(cmi)
			honey_combs.append(Vector3(tx, ty + 0.5 * sy, tz))

	var wf_foot := Vector3.ZERO
	var has_wf := false
	# 4. Windward Listric Slump-Scarp Ribbon Waterfall & Mist (`face`, `mixed`, `tiguantin`)!
	if station_id in ["face", "mixed", "tiguantin"] and mats.has("waterfall_curtain"):
		# Locate the highest steep scarp step near `cx, cz` and drape an anchored multi-tier waterfall + plunge pool!
		var best_p := Vector2(cx - 48.0, cz - 36.0)
		var best_drop := -1.0
		for si: int in range(18):
			var sa := float(si) * TAU / 18.0
			var sp := Vector2(cx + cos(sa) * 78.0, cz + sin(sa) * 78.0)
			var h_hi := float(sampler.call("terrain_h", sp.x, sp.y))
			var h_lo := float(sampler.call("terrain_h", sp.x + 18.0, sp.y + 10.0))
			if h_hi - h_lo > best_drop and not _in_keep_out(keep_outs, sp.x + 9.0, sp.y + 5.0, 8.0):
				best_drop = h_hi - h_lo
				best_p = sp
		var y_top := float(sampler.call("terrain_h", best_p.x, best_p.y))
		var p_bot := best_p + Vector2(18.0, 10.0)
		var y_bot := float(sampler.call("terrain_h", p_bot.x, p_bot.y))
		if y_top - y_bot >= 2.8:
			wf_foot = Vector3(p_bot.x, y_bot, p_bot.y)
			has_wf = true
			# Seat a bevelled headwall sill rock directly over `best_p` so water never emerges from thin air!
			var sill := MeshInstance3D.new()
			sill.name = "ScarpWaterfallHeadwallSill"
			sill.mesh = rock_meshes[0]
			sill.material_override = mat_bre
			sill.transform = Transform3D(Basis(Vector3.UP, 0.5).scaled(Vector3(6.8, 2.6, 5.4)), Vector3(best_p.x, y_top - 1.1, best_p.y))
			root.add_child(sill)

			var wf_st := SurfaceTool.new()
			wf_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var dir_wf := Vector3(p_bot.x - best_p.x, 0.0, p_bot.y - best_p.y).normalized()
			var side_wf := Vector3.UP.cross(dir_wf).normalized()
			var n_seg := 10
			for wi2: int in range(n_seg):
				var u_a := float(wi2) / float(n_seg)
				var u_b := float(wi2 + 1) / float(n_seg)
				var pa := Vector3(lerpf(best_p.x, p_bot.x, u_a), lerpf(y_top + 0.15, y_bot - 0.25, u_a * u_a), lerpf(best_p.y, p_bot.y, u_a))
				var pb := Vector3(lerpf(best_p.x, p_bot.x, u_b), lerpf(y_top + 0.15, y_bot - 0.25, u_b * u_b), lerpf(best_p.y, p_bot.y, u_b))
				var hw_a := lerpf(1.6, 2.4, u_a)
				var hw_b := lerpf(1.6, 2.4, u_b)
				var q00 := pa - side_wf * hw_a
				var q10 := pa + side_wf * hw_a
				var q01 := pb - side_wf * hw_b
				var q11 := pb + side_wf * hw_b
				var fn_w := (q01 - q00).cross(q10 - q00).normalized()
				for tri_w: Array in [
					[q00, q01, q10, Vector2(0.0, u_a * 2.5), Vector2(0.0, u_b * 2.5), Vector2(1.0, u_a * 2.5)],
					[q10, q01, q11, Vector2(1.0, u_a * 2.5), Vector2(0.0, u_b * 2.5), Vector2(1.0, u_b * 2.5)],
				]:
					for kw: int in range(3):
						wf_st.set_normal(fn_w)
						wf_st.set_uv(tri_w[3 + kw] as Vector2)
						wf_st.add_vertex(tri_w[kw] as Vector3)
			wf_st.index()
			var wf_mi := MeshInstance3D.new()
			wf_mi.name = "ScarpSlumpRibbonWaterfall"
			wf_mi.mesh = wf_st.commit()
			wf_mi.material_override = mats["waterfall_curtain"] as Material
			root.add_child(wf_mi)
			landform_count += 2

	return {
		"landforms": landform_count,
		"honey_combs": honey_combs,
		"has_waterfall": has_wf,
		"waterfall_foot": wf_foot,
	}
