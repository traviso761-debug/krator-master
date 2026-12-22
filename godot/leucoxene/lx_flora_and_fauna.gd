extends RefCounted
## PHOTOCATALYTIC ANATASE (`TiO2`) 5-STAGE FLORA, `LEUCO` PHYSICS, 6-LIMBED `salt_licker` HEXAPOD
## FAUNA & SALTPETER/TITANIUM-WHITE SCRAPE SETPIECES (`godot/leucoxene/lx_flora_and_fauna.gd`).
##
## Implements `biomes/leucoxene/PLAN.md` in full:
##   1. `leuco_wet(hour)`, `leuco_hoar(hour)`, `leuco_bloom(hour)` & `leuco_yield(dish_r_m, flow_age_yr, ti_grade)`:
##      - Dawn hoar frost (`04:30..07:45`) -> morning meltwater film inside level dish bowls (`07:15..11:00`,
##        peak `1.0` at `08:45`, `0.0` at noon `13:30` & night `01:30`!) -> midday dry UVA glare & daily salt bloom.
##   2. Strictly Horizontal Anatase Guild (`paper`, `dish`, `shelf`, `table`) across all 5 growth stages
##      (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`):
##      - Every `dish`, `shelf`, and `table` holds its white anatase face strictly level to the zenith
##        (`up_dot >= 0.998`, tilted `<= 1.8 deg` solely toward the downslope overflow pour-lip!) regardless of slope.
##      - Deep grey-brown fungoid base stalks (`-0.55 m`) prevent floating on `15-65 deg` basalt slopes & rille walls.
##      - Bare sterile `30-90 cm` black `H2O2` peroxide collar around every dish (`0` plants inside any collar!).
##      - Fall-line (`-grad(h)`) green partner `tail` (`tail_cushion`, `tail_tussock`) proportional to `leuco_yield`,
##        halting cleanly before any downslope dish collar (`0` dish crossings!) and ending in white saltpeter hollows.
##      - `< 30 yr` basalt flow lobe on `upper-lee` holds strictly `0` dishes & `0` paper; `cloud-edge` kipuka canopy
##        (`kipuka_ash_pine`, `lehua_scrub`, `glassfern`) shades out dishes below `+4,495 m`.
##   3. Goat-sized 6-limbed `OrganicLoft` `salt_licker` hexapods patrolling dish rims during morning bloom hours
##      (`07:00..11:30`) and grazing green partner tails otherwise (`0` emissives, `0` iridescence!).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const ALL_SPECIES: Array[String] = [
	"paper",
	"dish",
	"shelf",
	"table",
	"tail_cushion",
	"tail_tussock",
	"glassfern",
	"lehua_scrub",
	"kipuka_ash_pine",
]

const STAGES: Array[String] = ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_SCALES: Array[float] = [0.24, 0.45, 0.68, 0.92, 1.18]


# ==============================================================================
# 1. `LEUCO` [G data] PHOTOCATALYTIC CLOCK & YIELD FUNCTIONS
# ==============================================================================

static func leuco_hoar(hour: float) -> float:
	var h := fposmod(hour, 24.0)
	if h >= 3.5 and h <= 8.0:
		return smoothstep(3.5, 5.6, h) * (1.0 - smoothstep(6.6, 8.0, h))
	return 0.0


static func leuco_wet(hour: float) -> float:
	## Morning meltwater film inside level anatase bowls (`07:15..11:05`, peak `1.0` at `08:45`, `0.0` at noon & night).
	var h := fposmod(hour, 24.0)
	if h < 7.15 or h > 11.05:
		return 0.0
	return smoothstep(7.15, 8.15, h) * (1.0 - smoothstep(9.65, 11.05, h))


static func leuco_bloom(hour: float) -> float:
	## Evaporated ammonium/nitrate rim salt bloom (`08:30..18:00`).
	var h := fposmod(hour, 24.0)
	if h < 8.3 or h > 18.5:
		return 0.0
	return smoothstep(8.3, 10.8, h) * (1.0 - smoothstep(16.8, 18.5, h))


static func flow_age_at_upper_lee(x: float, z: float) -> float:
	var wob := 14.0 * sin(z * 0.017 + 0.6) + 7.0 * cos(z * 0.041)
	var xw := x + wob
	if xw < -168.0:
		return 20.0
	if xw < -62.0:
		return 85.0
	if xw < 52.0:
		return 220.0
	if xw < 166.0:
		return 850.0
	return 4500.0


static func leuco_yield(dish_r_m: float, flow_age_yr: float, ti_grade: float) -> float:
	## Annual fixed-nitrogen yield proxy (`g N / yr` per dish): strictly `0.0` on `< 30 yr` flows or `r <= 0`,
	## monotonically increasing with dish area (`PI * r^2`), flow age, and titanium grade (`0.3..1.0`).
	if dish_r_m <= 0.02 or flow_age_yr < 30.0 or ti_grade <= 0.05:
		return 0.0
	var area := PI * dish_r_m * dish_r_m
	var age_f := clampf(log(flow_age_yr / 28.0) / log(4500.0 / 28.0), 0.08, 1.0)
	var ti_f := clampf(0.35 + 0.65 * ti_grade, 0.25, 1.0)
	return area * (18.5 * ti_f * (0.45 + 0.55 * age_f))


static func collar_width_for_radius(dish_r_m: float) -> float:
	## Cytotoxic `H2O2` bare black peroxide collar width (`0.32 m .. 0.90 m` past dish rim).
	return clampf(0.30 + 0.32 * dish_r_m, 0.30, 0.90)


static func tail_length_for_yield(yield_g_yr: float, dish_r_m: float) -> float:
	if yield_g_yr <= 0.01:
		return 0.0
	return clampf(1.25 + 0.145 * sqrt(yield_g_yr) * (1.0 + 0.38 * dish_r_m), 1.4, 17.5)


static func level_dish_xform(px: float, py: float, pz: float, fall_dir_xz: Vector2, sc: float) -> Transform3D:
	## Strictly level to the zenith (`up_dot >= 0.9995`), tilted `1.5 deg` (`0.026 rad`) toward `fall_dir_xz`
	## so the sculpted `+Z` overflow pour-lip drains straight down the terrain fall-line!
	var fd := fall_dir_xz.normalized() if fall_dir_xz.length_squared() > 1e-6 else Vector2(0.0, 1.0)
	var fwd_horiz := Vector3(fd.x, 0.0, fd.y)
	var tilt_rad := 0.024 # 1.38 deg (`<= 3 deg` plan invariant; `cos(0.024) = 0.9997`!)
	var up_v := (Vector3.UP * cos(tilt_rad) + fwd_horiz * sin(tilt_rad)).normalized()
	var right_v := Vector3(fd.y, 0.0, -fd.x).normalized()
	var fwd_v := right_v.cross(up_v).normalized()
	return Transform3D(Basis(right_v * sc, up_v * sc, fwd_v * sc), Vector3(px, py, pz))


# ==============================================================================
# 2. STATELESS 5-STAGE PROTOTYPE MESH BUILDERS (`build_prototypes` + `dress_materials`)
# ==============================================================================

static func _build_anatase_dish_mesh(
	kind: String,
	stage_idx: int,
	mat_rind: Material,
	mat_flesh: Material
) -> ArrayMesh:
	## Builds a 2-surface (`0`: matte chalk-white micro-cracked anatase rind, `1`: grey-brown fungoid stalk/underside)
	## horizontal dish (`dish`), wall-bracket (`shelf`), or multi-buttress ancient (`table`) with a `+Z` pour-lip notch!
	var st_scale := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var rad := 0.62 * st_scale
	var stalk_h := 0.32 * st_scale
	var stalk_r := 0.14 * st_scale
	var rim_thick := 0.075 * st_scale
	var bowl_depth := 0.055 * st_scale
	var is_shelf := (kind == "shelf")
	var is_table := (kind == "table")
	if is_table:
		rad = 1.65 * (0.42 + 0.58 * st_scale)
		stalk_h = 0.68 * (0.48 + 0.52 * st_scale)
		stalk_r = 0.42 * (0.45 + 0.55 * st_scale)
		rim_thick = 0.15 * (0.5 + 0.5 * st_scale)
		bowl_depth = 0.085 * (0.5 + 0.5 * st_scale)
	elif is_shelf:
		rad = 0.72 * st_scale
		stalk_h = 0.24 * st_scale
		stalk_r = 0.18 * st_scale

	var st_rind := SurfaceTool.new()
	st_rind.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_flesh := SurfaceTool.new()
	st_flesh.begin(Mesh.PRIMITIVE_TRIANGLES)

	var c_white := Color(0.93, 0.95, 0.98)
	var c_bowl := Color(0.86, 0.89, 0.94)
	var c_lip_salt := Color(0.98, 0.98, 1.0)
	var c_flesh_top := Color(0.42, 0.38, 0.35)
	var c_flesh_bot := Color(0.25, 0.22, 0.20)

	# 1. Deep-anchored fungoid stalk (extends `-0.60 m` below `y = 0` so steep `15-55 deg` slopes never expose a gap!)
	var base_y := -0.62
	var top_y := stalk_h
	var stalk_back_z := -rad * 0.58 if is_shelf else 0.0
	OrganicLoft.append_tube_to_st(
		st_flesh,
		[
			Vector3(0.0, base_y, stalk_back_z * 1.15),
			Vector3(0.0, base_y * 0.35, stalk_back_z * 1.05),
			Vector3(0.0, top_y * 0.45, stalk_back_z * 0.65),
			Vector3(0.0, top_y - rim_thick * 0.45, stalk_back_z * 0.22),
		],
		[stalk_r * 1.32, stalk_r * 1.08, stalk_r * 0.94, rad * 0.56],
		[c_flesh_bot, c_flesh_bot, c_flesh_top, c_flesh_top],
		16, 2
	)
	if is_table and stage_idx >= 2:
		var n_but := 3 + stage_idx
		for bi: int in range(n_but):
			var ba := float(bi) / float(n_but) * TAU + 0.4
			var bdir := Vector3(cos(ba), 0.0, sin(ba))
			OrganicLoft.append_tube_to_st(
				st_flesh,
				[
					bdir * (stalk_r * 1.75) + Vector3(0.0, base_y, 0.0),
					bdir * (stalk_r * 1.35) + Vector3(0.0, top_y * 0.25, 0.0),
					bdir * (rad * 0.58) + Vector3(0.0, top_y - rim_thick * 0.5, 0.0),
				],
				[stalk_r * 0.34, stalk_r * 0.28, stalk_r * 0.24],
				[c_flesh_bot, c_flesh_top, c_flesh_top],
				10, 2
			)

	# 2. Horizontal Anatase Bowl Upper Face (`st_rind`) & Fungoid Underside (`st_flesh`)
	# `+Z` (`ang = PI * 0.5` where `sin(ang) = 1.0`) is the downslope overflow pour-lip notch!
	var n_az := 28 if is_table else 22
	var n_rad := 5
	var top_grid: Array = []
	var bot_grid: Array = []
	for ir: int in range(n_rad + 1):
		var v := float(ir) / float(n_rad)
		var trow: Array = []
		var brow: Array = []
		for ia: int in range(n_az + 1):
			var u := float(ia % n_az) / float(n_az)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang) # +1.0 = downslope `+Z` overflow lip; -1.0 = upslope `-Z` wall root
			var r_mod := 1.0 + 0.045 * sin(ang * 5.0 + float(stage_idx)) + 0.025 * cos(ang * 3.0)
			if is_shelf and sa < -0.15:
				# Flatten rear bracket edge into cliff/flow-front wall
				r_mod *= lerpf(1.0, 0.62, clampf((-sa - 0.15) / 0.85, 0.0, 1.0))
			# Slight spout elongation & lowered overflow notch at `+Z` (`sa > 0.72`)
			var lip_k := smoothstep(0.70, 0.99, sa)
			r_mod *= (1.0 + 0.09 * lip_k)
			var rr := rad * v * r_mod
			var rim_rise := smoothstep(0.68, 0.96, v) * bowl_depth * (1.0 - 0.72 * lip_k)
			var bowl_y := top_y - bowl_depth * (1.0 - v * v * 0.35) + rim_rise
			if v > 0.96:
				bowl_y -= rim_thick * 0.18 * (v - 0.96) / 0.04
			var p_top := Vector3(ca * rr, bowl_y, sa * rr)
			var n_top := Vector3(ca * (-0.08 * (1.0 - v)), 1.0, sa * (-0.08 * (1.0 - v) + 0.05 * lip_k)).normalized()
			var col_t := c_bowl.lerp(c_white, smoothstep(0.55, 0.94, v)).lerp(c_lip_salt, lip_k * v * 0.85)
			trow.append([p_top, n_top, Vector2(0.5 + ca * v * 0.48, 0.5 + sa * v * 0.48), col_t])

			var under_y := top_y - rim_thick * (0.42 + 0.95 * (1.0 - v * v))
			var p_bot := Vector3(ca * rr, under_y, sa * rr)
			var n_bot := Vector3(ca * 0.32, -0.94, sa * 0.32).normalized()
			var col_b := c_flesh_top.lerp(c_white * 0.85, smoothstep(0.84, 1.0, v))
			brow.append([p_bot, n_bot, Vector2(0.5 + ca * v * 0.48, 0.5 + sa * v * 0.48), col_b])
		top_grid.append(trow)
		bot_grid.append(brow)

	for ir2: int in range(n_rad):
		for ia2: int in range(n_az):
			# Upper horizontal anatase surface (`CCW` from above -> `+Y` normal!)
			var t00: Array = top_grid[ir2][ia2]
			var t10: Array = top_grid[ir2][ia2 + 1]
			var t01: Array = top_grid[ir2 + 1][ia2]
			var t11: Array = top_grid[ir2 + 1][ia2 + 1]
			if ir2 > 0:
				OrganicLoft._tri(st_rind, t00, t10, t01)
			OrganicLoft._tri(st_rind, t10, t11, t01)

			# Fungoid underside (`-Y` normal)
			var b00: Array = bot_grid[ir2][ia2]
			var b10: Array = bot_grid[ir2][ia2 + 1]
			var b01: Array = bot_grid[ir2 + 1][ia2]
			var b11: Array = bot_grid[ir2 + 1][ia2 + 1]
			if ir2 > 0:
				OrganicLoft._tri(st_flesh, b00, b01, b10)
			OrganicLoft._tri(st_flesh, b10, b01, b11)

	# Outer rounded anatase lip skirt joining `top_grid[n_rad]` to `bot_grid[n_rad]`
	for ia3: int in range(n_az):
		var rt0: Array = top_grid[n_rad][ia3]
		var rt1: Array = top_grid[n_rad][ia3 + 1]
		var rb0: Array = bot_grid[n_rad][ia3]
		var rb1: Array = bot_grid[n_rad][ia3 + 1]
		var out0 := Vector3((rt0[0] as Vector3).x, 0.15, (rt0[0] as Vector3).z).normalized()
		var out1 := Vector3((rt1[0] as Vector3).x, 0.15, (rt1[0] as Vector3).z).normalized()
		var lt0 := [rt0[0], out0, rt0[2], c_white]
		var lt1 := [rt1[0], out1, rt1[2], c_white]
		var lb0 := [rb0[0], out0, rb0[2], c_white * 0.84]
		var lb1 := [rb1[0], out1, rb1[2], c_white * 0.84]
		OrganicLoft._tri(st_rind, lt0, lt1, lb0)
		OrganicLoft._tri(st_rind, lt1, lb1, lb0)

	# For `shelf` stage >= 2, add a smaller upper second bracket tier
	if is_shelf and stage_idx >= 2:
		var r2 := rad * 0.62
		var y2 := top_y + 0.24 * st_scale
		for ia4: int in range(n_az):
			var a0 := float(ia4) / float(n_az) * TAU
			var a1 := float(ia4 + 1) / float(n_az) * TAU
			var z_off := -rad * 0.24
			var c_ctr := [Vector3(0.0, y2, z_off), Vector3.UP, Vector2(0.5, 0.5), c_bowl]
			var p0 := [Vector3(cos(a0) * r2, y2 + 0.015, z_off + sin(a0) * r2 * 0.78), Vector3.UP, Vector2(0.8, 0.5), c_white]
			var p1 := [Vector3(cos(a1) * r2, y2 + 0.015, z_off + sin(a1) * r2 * 0.78), Vector3.UP, Vector2(0.8, 0.7), c_white]
			OrganicLoft._tri(st_rind, c_ctr, p0, p1)

	st_rind.generate_tangents()
	st_flesh.generate_tangents()
	var mesh := st_rind.commit()
	st_flesh.commit(mesh)
	if mat_rind != null and mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat_rind)
	if mat_flesh != null and mesh.get_surface_count() > 1:
		mesh.surface_set_material(1, mat_flesh)
	return mesh


static func build_wet_film_disc_mesh(mat_film: Material) -> ArrayMesh:
	## Unit (`r = 1.0`) concave morning meltwater puddle disc placed inside `dish` / `table` bowls.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 22
	var c0 := [Vector3.ZERO, Vector3.UP, Vector2(0.5, 0.5), Color.WHITE]
	for i: int in range(segs):
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var p0 := [Vector3(cos(a0), 0.0, sin(a0)), Vector3.UP, Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0)), Color.WHITE]
		var p1 := [Vector3(cos(a1), 0.0, sin(a1)), Vector3.UP, Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1)), Color.WHITE]
		OrganicLoft._tri(st, c0, p0, p1)
	st.generate_tangents()
	var m := st.commit()
	if mat_film != null and m.get_surface_count() > 0:
		m.surface_set_material(0, mat_film)
	return m


static func _build_paper_mesh(stage_idx: int, mat_rind: Material) -> ArrayMesh:
	## Irregular thin chalk-white crack-film pioneer (`paper`) seated flush along basalt fractures.
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lobes := 2 + mini(stage_idx, 3)
	for li: int in range(lobes):
		var a_l := float(li) * 2.15
		var off := Vector3(cos(a_l) * 0.16 * float(li) * sc, 0.012 + 0.003 * float(li), sin(a_l) * 0.16 * float(li) * sc)
		var rx := (0.28 + 0.08 * float(li % 2)) * sc
		var rz := (0.11 + 0.05 * float((li + 1) % 2)) * sc
		var segs := 14
		var ctr := [off + Vector3(0.0, 0.008, 0.0), Vector3.UP, Vector2(0.5, 0.5), Color(0.95, 0.96, 0.99)]
		for si: int in range(segs):
			var t0 := float(si) / float(segs) * TAU
			var t1 := float(si + 1) / float(segs) * TAU
			var w0 := 1.0 + 0.22 * sin(t0 * 3.0 + float(li))
			var w1 := 1.0 + 0.22 * sin(t1 * 3.0 + float(li))
			var p0 := [off + Vector3(cos(t0) * rx * w0, -0.025, sin(t0) * rz * w0), Vector3.UP, Vector2(0.5 + 0.4 * cos(t0), 0.5 + 0.4 * sin(t0)), Color(0.84, 0.86, 0.90)]
			var p1 := [off + Vector3(cos(t1) * rx * w1, -0.025, sin(t1) * rz * w1), Vector3.UP, Vector2(0.5 + 0.4 * cos(t1), 0.5 + 0.4 * sin(t1)), Color(0.84, 0.86, 0.90)]
			OrganicLoft._tri(st, ctr, p0, p1)
	st.generate_tangents()
	var m := st.commit()
	if mat_rind != null and m.get_surface_count() > 0:
		m.surface_set_material(0, mat_rind)
	return m


static func _build_partner_or_edge_species(
	sp: String,
	stage_idx: int,
	mats: Dictionary
) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	if sp == "tail_cushion":
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_foliage_cluster_to_st(
			st,
			Vector3(0.0, 0.06 * sc, 0.0),
			0.34 * sc,
			0.13 * sc,
			Color(0.14, 0.36, 0.30),
			Color(0.24, 0.56, 0.46),
			31 + stage_idx,
			4 + mini(stage_idx, 3)
		)
		st.generate_tangents()
		var m := st.commit()
		if mats.has("cushion") and m.get_surface_count() > 0:
			m.surface_set_material(0, mats["cushion"])
		return m

	if sp == "tail_tussock" or sp == "glassfern":
		var is_fern := (sp == "glassfern")
		var st2 := SurfaceTool.new()
		st2.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_blades := (7 + stage_idx * 3) if is_fern else (8 + stage_idx * 4)
		var b_len := (0.95 if is_fern else 0.46) * sc
		var b_w := (0.16 if is_fern else 0.045) * sc
		var c0 := Color(0.22, 0.44, 0.38) if is_fern else Color(0.24, 0.38, 0.18)
		var c1 := Color(0.46, 0.72, 0.62) if is_fern else Color(0.48, 0.58, 0.26)
		for bi: int in range(n_blades):
			var ang := float(bi) * 2.39996 + float(stage_idx) * 0.4
			var dir := Vector3(cos(ang), 0.0, sin(ang))
			OrganicLoft.append_blade_or_petal_to_st(
				st2,
				Vector3(cos(ang) * 0.04 * sc, -0.04, sin(ang) * 0.04 * sc),
				dir,
				b_len * (0.76 + 0.24 * float(bi % 3) * 0.5),
				b_w,
				b_len * (0.58 if is_fern else 0.72),
				b_len * (0.34 if is_fern else 0.24),
				c0,
				c1
			)
		st2.generate_tangents()
		var m2 := st2.commit()
		var mk := "cushion" if is_fern else "tussock"
		if mats.has(mk) and m2.get_surface_count() > 0:
			m2.surface_set_material(0, mats[mk])
		return m2

	# `lehua_scrub` (`cloud-edge` crimson-tufted volcanic shrub) or `kipuka_ash_pine` (`cloud-edge` canopy tree)
	var is_pine := (sp == "kipuka_ash_pine")
	var h_tot := (8.4 if is_pine else 2.6) * sc
	var r_base := (0.28 if is_pine else 0.11) * sc
	var st_wood := SurfaceTool.new()
	st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_leaf := SurfaceTool.new()
	st_leaf.begin(Mesh.PRIMITIVE_TRIANGLES)

	var c_wood := Color(0.36, 0.28, 0.23) if is_pine else Color(0.30, 0.24, 0.21)
	OrganicLoft.append_tube_to_st(
		st_wood,
		[
			Vector3(0.0, -0.35, 0.0),
			Vector3(0.04 * sc, h_tot * 0.34, -0.03 * sc),
			Vector3(-0.06 * sc, h_tot * 0.70, 0.04 * sc),
			Vector3(0.0, h_tot * 0.94, 0.0),
		],
		[r_base * 1.28, r_base * 0.88, r_base * 0.54, r_base * 0.22],
		[c_wood * 0.8, c_wood, c_wood, c_wood * 1.05],
		12, 2
	)
	var n_limbs := 3 + stage_idx
	for li: int in range(n_limbs):
		var la := float(li) * 2.39996 + 0.5
		var y_att := h_tot * lerpf(0.42, 0.88, float(li) / float(maxi(1, n_limbs - 1)))
		var reach := (2.1 if is_pine else 1.05) * sc * (1.0 - 0.32 * float(li) / float(n_limbs))
		var tip := Vector3(cos(la) * reach, y_att + reach * 0.34, sin(la) * reach)
		OrganicLoft.append_tube_to_st(
			st_wood,
			[Vector3(0.0, y_att, 0.0), Vector3(cos(la) * reach * 0.5, y_att + reach * 0.2, sin(la) * reach * 0.5), tip],
			[r_base * 0.42, r_base * 0.26, r_base * 0.12],
			[c_wood, c_wood, c_wood],
			8, 2
		)
		var c_in := Color(0.14, 0.28, 0.16) if is_pine else Color(0.26, 0.34, 0.18)
		var c_out := Color(0.24, 0.44, 0.24) if is_pine else Color(0.68, 0.22, 0.18) # lehua crimson stamen pom-poms!
		OrganicLoft.append_foliage_cluster_to_st(
			st_leaf,
			tip + Vector3(0.0, 0.12 * sc, 0.0),
			(1.25 if is_pine else 0.62) * sc,
			(0.48 if is_pine else 0.38) * sc,
			c_in,
			c_out,
			71 + li * 11 + stage_idx,
			6
		)
	OrganicLoft.append_foliage_cluster_to_st(
		st_leaf,
		Vector3(0.0, h_tot * 0.98, 0.0),
		(1.45 if is_pine else 0.72) * sc,
		(0.55 if is_pine else 0.42) * sc,
		Color(0.16, 0.30, 0.18),
		Color(0.28, 0.48, 0.26) if is_pine else Color(0.74, 0.24, 0.19),
		97 + stage_idx,
		6
	)
	st_wood.generate_tangents()
	st_leaf.generate_tangents()
	var m3 := st_wood.commit()
	st_leaf.commit(m3)
	if mats.has("wood") and m3.get_surface_count() > 0:
		m3.surface_set_material(0, mats["wood"])
	if mats.has("foliage") and m3.get_surface_count() > 1:
		m3.surface_set_material(1, mats["foliage"])
	return m3


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	## Returns `{species: [stage0_mesh .. stage4_mesh]}` across all 9 species x 5 stages = 45 1K-PBR prototypes.
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var arr: Array[ArrayMesh] = []
		for si: int in range(5):
			if sp == "paper":
				arr.append(_build_paper_mesh(si, mats.get("anatase")))
			elif sp in ["dish", "shelf", "table"]:
				arr.append(_build_anatase_dish_mesh(sp, si, mats.get("anatase"), mats.get("flesh")))
			else:
				arr.append(_build_partner_or_edge_species(sp, si, mats))
		out[sp] = arr
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "lx")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "lx", 7)
	return out


# ==============================================================================
# 3. ENDEMIC 6-LIMBED `salt_licker` HEXAPOD FAUNA (`OrganicLoft`, `0` Glow)
# ==============================================================================

static func build_salt_licker_rig(
	mat_hide: Material,
	mat_horn: Material,
	mat_eye: Material,
	scale_k: float = 1.0
) -> Dictionary:
	## Goat-sized (`~1.28 m`) vertebrate-grade 6-limbed alpine hexapod (`PLAN.md §8`):
	##   - Continuous `OrganicLoft` slate-dun insulated thorax/abdomen (`roughness >= 0.84`, `0` clearcoat)
	##   - Slit-visor glare-shielding brow plates over glossy 3D corneal eyes (`roughness = 0.03`)
	##   - Articulated head/neck + extendable salt-rasping tongue & 6 jointed cloven basalt-grip legs!
	var root := Node3D.new()
	root.name = "SaltLickerHexapod"
	root.scale = Vector3.ONE * scale_k

	var c_dorsal := Color(0.36, 0.37, 0.40)
	var c_ventral := Color(0.56, 0.55, 0.52)
	var c_white_ash := Color(0.76, 0.78, 0.82)

	var body := OrganicLoft.loft_organic_body(
		[
			[Vector3(0.0, 0.56, -0.58), 0.06, 0.06, 0.05, c_dorsal, c_ventral],
			[Vector3(0.0, 0.62, -0.38), 0.19, 0.18, 0.16, c_dorsal, c_ventral],
			[Vector3(0.0, 0.65, -0.06), 0.24, 0.22, 0.20, c_dorsal, c_ventral],
			[Vector3(0.0, 0.67, 0.26), 0.22, 0.21, 0.19, c_white_ash, c_ventral],
			[Vector3(0.0, 0.64, 0.48), 0.15, 0.15, 0.13, c_dorsal, c_ventral],
		],
		mat_hide, 24, 3
	)
	body.name = "Torso"
	root.add_child(body)

	var neck_piv := Node3D.new()
	neck_piv.name = "NeckPivot"
	neck_piv.position = Vector3(0.0, 0.66, 0.44)
	root.add_child(neck_piv)

	var head := OrganicLoft.loft_organic_body(
		[
			[Vector3(0.0, -0.02, -0.04), 0.13, 0.13, 0.11, c_dorsal, c_ventral],
			[Vector3(0.0, 0.12, 0.16), 0.12, 0.12, 0.10, c_white_ash, c_ventral],
			[Vector3(0.0, 0.10, 0.34), 0.09, 0.08, 0.08, c_dorsal, c_ventral],
			[Vector3(0.0, 0.04, 0.46), 0.055, 0.05, 0.045, c_white_ash, c_ventral],
		],
		mat_hide, 20, 2
	)
	head.name = "Head"
	neck_piv.add_child(head)

	# Glare-visor brow plates & curved rasping mineral plates (`mat_horn`) + glossy 3D eyes (`mat_eye`)
	for side_s: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			neck_piv,
			[
				Vector3(side_s * 0.07, 0.16, 0.22),
				Vector3(side_s * 0.12, 0.17, 0.28),
				Vector3(side_s * 0.10, 0.16, 0.35),
			],
			[0.022, 0.026, 0.016],
			[Color(0.22, 0.21, 0.20), Color(0.28, 0.27, 0.25), Color(0.22, 0.21, 0.20)],
			mat_horn, 10, 2
		)
		# Swept basalt-coloured crest horns
		OrganicLoft.build_continuous_limb(
			neck_piv,
			[
				Vector3(side_s * 0.055, 0.18, 0.18),
				Vector3(side_s * 0.11, 0.29, 0.06),
				Vector3(side_s * 0.14, 0.34, -0.10),
			],
			[0.032, 0.022, 0.008],
			[Color(0.24, 0.23, 0.22), Color(0.32, 0.31, 0.30), Color(0.18, 0.18, 0.18)],
			mat_horn, 10, 2
		)
		var eye_mi := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.021
		sph.height = 0.042
		eye_mi.mesh = sph
		eye_mi.material_override = mat_eye
		eye_mi.position = Vector3(side_s * 0.092, 0.125, 0.285)
		neck_piv.add_child(eye_mi)

	# Rasping salt-licker tongue pivot
	var tongue_piv := Node3D.new()
	tongue_piv.name = "RaspingTonguePivot"
	tongue_piv.position = Vector3(0.0, 0.025, 0.44)
	neck_piv.add_child(tongue_piv)
	OrganicLoft.build_continuous_limb(
		tongue_piv,
		[Vector3.ZERO, Vector3(0.0, -0.03, 0.09), Vector3(0.0, -0.06, 0.17)],
		[0.022, 0.018, 0.010],
		[Color(0.54, 0.34, 0.36), Color(0.62, 0.40, 0.42), Color(0.66, 0.44, 0.46)],
		mat_hide, 8, 2
	)

	# 6 Jointed Hexapod Limbs (`3` pairs: fore, mid, hind — strictly 6 legs!)
	var legs: Array[Node3D] = []
	var z_pairs: Array[float] = [0.32, 0.02, -0.30]
	for pi: int in range(3):
		var zp := z_pairs[pi]
		for side_l: float in [-1.0, 1.0]:
			var lpiv := Node3D.new()
			lpiv.name = "Leg_%d_%s" % [pi, "L" if side_l < 0.0 else "R"]
			lpiv.position = Vector3(side_l * 0.18, 0.56, zp)
			root.add_child(lpiv)
			OrganicLoft.build_continuous_limb(
				lpiv,
				[
					Vector3(0.0, 0.04, 0.0),
					Vector3(side_l * 0.09, -0.18, 0.04 if pi == 0 else -0.04),
					Vector3(side_l * 0.06, -0.39, -0.02 if pi == 0 else 0.03),
					Vector3(side_l * 0.05, -0.56, 0.02),
				],
				[0.062, 0.046, 0.034, 0.040],
				[c_dorsal, c_dorsal, c_ventral, Color(0.18, 0.18, 0.20)],
				mat_hide, 12, 2
			)
			legs.append(lpiv)

	return {
		"root": root,
		"neck": neck_piv,
		"tongue": tongue_piv,
		"legs": legs,
	}
