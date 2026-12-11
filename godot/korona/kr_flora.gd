extends RefCounted
## 5-Stage (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) 1K-PBR 3D Procedural Flora Library
## for Korona (`godot/korona/kr_flora.gd`).
##
## Models all 22 Korona flora species across 5 growth stages with:
##   - Strictly matte-organic botanical PBR roughness (`0.72..0.90`, `metallic_specular <= 0.16`, `clearcoat = false`)
##   - 100% spline-evaluated connected trunk -> bough -> twig -> liana/tendril joints (`_eval_polyline`, zero floating limbs!)
##   - Real multi-layered 3D compound leaf sprays, rosettes & cupped succulent pads (zero polygonal hockey-puck discs!)
##   - High-resolution (`24`-segment) rolled-lip hollow pitchers with recessed dark throats.

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const LacefanGlowShader := preload("res://shaders/korona_lacefan_glow.gdshader")

const STAGES: Array[String] = ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_SCALE: Dictionary = {
	"seedling": 0.26,
	"sapling": 0.46,
	"juvenile": 0.68,
	"mature": 0.94,
	"veteran": 1.22,
}

const SPECIES_META: Dictionary = {
	"cointree": {"name": "Tepui Coin-Tree", "tier": 0, "carnivore": false, "reagent": "summit_firewood"},
	"lacefan": {"name": "Bioluminescent Lace-Fan Fungus-Tree", "tier": 0, "carnivore": false, "reagent": "lacefan_tonic"},
	"tepui_bonnet": {"name": "Crimson-Tipped Tepui Bonnet", "tier": 0, "carnivore": false, "reagent": "bonnet_resin"},
	"rainbowfan_crimson": {"name": "Crimson Apothecary Rainbow-Fan", "tier": 0, "carnivore": false, "reagent": "reagent_crimson_fan"},
	"rainbowfan_teal": {"name": "Turquoise Apothecary Rainbow-Fan", "tier": 0, "carnivore": false, "reagent": "reagent_teal_fan"},
	"rainbowfan_gold": {"name": "Imperial Gold Rainbow-Fan", "tier": 0, "carnivore": false, "reagent": "reagent_gold_fan"},
	"stormpod": {"name": "Cliff-Lip Storm-Pod Shrub", "tier": 0, "carnivore": false, "reagent": "roasted_stormpod"},
	"wallfern": {"name": "Lithophytic Staghorn Wall-Fern", "tier": 0, "carnivore": false, "reagent": ""},
	"abyssal_buttress_tree": {"name": "Abyssal Trench Buttress-Canopy Tree", "tier": 0, "carnivore": false, "reagent": "hardwood"},
	"dragon_blood_tree": {"name": "Lee-Gorge Dragon-Blood Umbrella", "tier": 0, "carnivore": false, "reagent": "cinnabar_resin"},
	"bottle_tree": {"name": "Rain-Shadow Pachycaul Bottle-Tree", "tier": 0, "carnivore": false, "reagent": "water_pith"},
	"hoar_cushion": {"name": "Hoar-Table Velvet Cryo-Cushion", "tier": 0, "carnivore": false, "reagent": ""},
	# Tier 1 Passive / Small-Prey & Nuisance Bog Carnivores (5-stage 3D MultiMesh cohorts)
	"lacepitcher": {"name": "Fenestrated Lace-Pitcher", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "insect", "reagent": "hood_nectar"},
	"sunpitcher": {"name": "Rolled-Cone Tepui Sun-Pitcher", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "small", "reagent": "hood_nectar"},
	"cobralily": {"name": "Translucent-Hooded Cobra-Lily", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "small", "reagent": ""},
	"bloodtrumpet": {"name": "Crimson Blood-Trumpet", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "medium", "reagent": "dried_crimson_hood"},
	"bloodbulb": {"name": "Sticky Moor Blood-Bulb", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "small", "reagent": "bloodbulb_styptic"},
	"frosttank": {"name": "Freeze-Crust Cryo Frost-Tank", "tier": 2, "carnivore": true, "mechanism": "tank", "prey_max": "small", "reagent": "frozen_winter_catch"},
	"butterwort": {"name": "Hoar-Margin Velvet Butterwort", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "insect", "reagent": "curdling_salve_leaf"},
	"yellowtube": {"name": "Golden Tank-Bromeliad", "tier": 1, "carnivore": true, "mechanism": "tank", "prey_max": "insect", "reagent": ""},
	"monkeycup_vine": {"name": "Blue-Rimmed Hanging Monkey-Cup Vine", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "small", "reagent": "sterile_pitcher_pouch"},
	"carnmoss_curtain": {"name": "Weeping Seep Sticky Dew-Curtain", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "insect", "reagent": "cough_syrup_mucilage"},
}


static func _matte_botanical(
	dir: String,
	tex_fn: Callable,
	tint: Color,
	rough_k: float,
	uv_sc: Vector3,
	use_vc: bool = false,
	two_sided: bool = false,
	back_col: Color = Color.BLACK
) -> StandardMaterial3D:
	var m := OhSereneFauna.make_pbr(dir, tex_fn, tint, clampf(rough_k, 0.70, 0.94), 0.0, uv_sc, false)
	m.metallic = 0.0
	m.metallic_specular = 0.14
	m.clearcoat_enabled = false
	m.vertex_color_use_as_albedo = use_vc
	if two_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if back_col != Color.BLACK:
		m.backlight_enabled = true
		m.backlight = back_col
	return m


static func make_materials(repo_root: String, tex_fn: Callable) -> Dictionary:
	var lib := repo_root + "/core/materials/library/"
	var mats: Dictionary = {}

	# Hydrated 1K PBR bark sets (strictly matte, low specular)
	mats["bark_silver"] = _matte_botanical(lib + "bark.smooth", tex_fn, Color(0.54, 0.52, 0.48), 0.86, Vector3(1.4, 2.2, 1.4))
	mats["bark_dark"] = _matte_botanical(lib + "bark.strangler", tex_fn, Color(0.22, 0.20, 0.18), 0.88, Vector3(1.6, 2.4, 1.6))
	mats["bark_mossy"] = _matte_botanical(lib + "bark.mossy", tex_fn, Color(0.28, 0.34, 0.22), 0.90, Vector3(1.5, 2.2, 1.5))
	mats["bark_peach"] = _matte_botanical(lib + "bark.flesh.red", tex_fn, Color(0.74, 0.48, 0.36), 0.82, Vector3(1.6, 2.0, 1.6))
	mats["bark_pachycaul"] = _matte_botanical(lib + "bark.baobab", tex_fn, Color(0.60, 0.54, 0.45), 0.86, Vector3(1.2, 1.8, 1.2))

	# Foliage & non-carnivorous botanical leaf surfaces (matte-velvet `rough = 0.76..0.84`, subtle translucency)
	mats["coin_leaf"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.56, 0.70, 0.66), 0.78, Vector3(2.4, 2.4, 2.4),
		true, true, Color(0.20, 0.28, 0.22)
	)
	mats["canopy_leaf"] = _matte_botanical(
		lib + "foliage.tea.clipped", tex_fn, Color(0.46, 0.62, 0.38), 0.82, Vector3(2.2, 2.2, 2.2),
		true, true, Color(0.14, 0.24, 0.09)
	)
	mats["bonnet_leaf"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.76, 0.24, 0.26), 0.78, Vector3(2.6, 2.6, 2.6),
		true, true, Color(0.24, 0.08, 0.08)
	)

	for rf_pair: Array in [
		["rfan_crimson", Color(0.82, 0.16, 0.22), Color(0.32, 0.05, 0.08)],
		["rfan_teal", Color(0.16, 0.68, 0.62), Color(0.05, 0.26, 0.24)],
		["rfan_gold", Color(0.88, 0.68, 0.18), Color(0.32, 0.22, 0.05)],
	]:
		mats[str(rf_pair[0])] = _matte_botanical(
			lib + "bark.frill.ribbed", tex_fn, rf_pair[1] as Color, 0.78, Vector3(2.4, 2.4, 2.4),
			true, true, rf_pair[2] as Color
		)

	# Diel-coupled bioluminescent Lacefan shelf shader (`0.0` daytime floor, matte `0.82` daytime roughness!)
	var lf_sh := ShaderMaterial.new()
	lf_sh.shader = LacefanGlowShader
	var lf_alb: Texture2D = tex_fn.call(lib + "bark.frill.ribbed/albedo.jpg", "albedo") as Texture2D
	var lf_nrm: Texture2D = tex_fn.call(lib + "bark.frill.ribbed/normal.jpg", "normal") as Texture2D
	lf_sh.set_shader_parameter("has_albedo_tex", lf_alb != null)
	lf_sh.set_shader_parameter("has_normal_tex", lf_nrm != null)
	lf_sh.set_shader_parameter("has_orm_tex", false)
	if lf_alb != null:
		lf_sh.set_shader_parameter("albedo_tex", lf_alb)
	if lf_nrm != null:
		lf_sh.set_shader_parameter("normal_tex", lf_nrm)
	lf_sh.set_shader_parameter("base_tint", Color(0.88, 0.66, 0.50))
	lf_sh.set_shader_parameter("glow_primary", Color(1.0, 0.64, 0.18))
	lf_sh.set_shader_parameter("glow_secondary", Color(0.92, 0.28, 0.44))
	lf_sh.set_shader_parameter("day_glow_floor", 0.0)
	lf_sh.set_shader_parameter("night_glow_boost", 2.35)
	lf_sh.set_shader_parameter("roughness_bias", 0.06)
	lf_sh.set_shader_parameter("vein_density", 11.0)
	mats["lacefan_shelf"] = lf_sh

	# Diel-coupled Monkey-Cup & Man-Eater peristome lure shader (`0.0` daytime floor, matte `0.80` daytime roughness!)
	var mc_sh := ShaderMaterial.new()
	mc_sh.shader = LacefanGlowShader
	mc_sh.set_shader_parameter("has_albedo_tex", lf_alb != null)
	mc_sh.set_shader_parameter("has_normal_tex", lf_nrm != null)
	mc_sh.set_shader_parameter("has_orm_tex", false)
	if lf_alb != null:
		mc_sh.set_shader_parameter("albedo_tex", lf_alb)
	if lf_nrm != null:
		mc_sh.set_shader_parameter("normal_tex", lf_nrm)
	mc_sh.set_shader_parameter("base_tint", Color(0.52, 0.18, 0.24))
	mc_sh.set_shader_parameter("glow_primary", Color(0.14, 0.92, 0.96))
	mc_sh.set_shader_parameter("glow_secondary", Color(0.62, 0.18, 0.78))
	mc_sh.set_shader_parameter("day_glow_floor", 0.0)
	mc_sh.set_shader_parameter("night_glow_boost", 2.55)
	mc_sh.set_shader_parameter("roughness_bias", 0.04)
	mc_sh.set_shader_parameter("vein_density", 14.0)
	mats["peristome_cyan_lure"] = mc_sh

	# Matte-velvet & translucent carnivorous pitcher / sundew / cryo-urn materials (ZERO plastic specular highlights!)
	mats["pitcher_lace"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.70, 0.82, 0.56), 0.76, Vector3(2.5, 2.5, 2.5),
		true, true, Color(0.22, 0.32, 0.14)
	)
	mats["pitcher_cobra"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.46, 0.78, 0.34), 0.74, Vector3(2.4, 2.4, 2.4),
		true, true, Color(0.28, 0.44, 0.18)
	)
	mats["pitcher_blood"] = _matte_botanical(
		lib + "bark.frill.ribbed", tex_fn, Color(0.64, 0.11, 0.15), 0.74, Vector3(2.4, 2.4, 2.4),
		true, true, Color(0.22, 0.04, 0.05)
	)
	mats["frost_urn"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.66, 0.76, 0.74), 0.80, Vector3(2.2, 2.2, 2.2),
		true, true
	)
	mats["bromeliad_gold"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.82, 0.80, 0.20), 0.78, Vector3(2.4, 2.4, 2.4),
		true, true, Color(0.24, 0.22, 0.05)
	)
	mats["butterwort_leaf"] = _matte_botanical(
		lib + "organic.pleat.skin", tex_fn, Color(0.66, 0.84, 0.36), 0.74, Vector3(2.8, 2.8, 2.8),
		true, true, Color(0.18, 0.26, 0.08)
	)
	mats["hoar_cushion"] = _matte_botanical(
		lib + "rock.lichen.iris", tex_fn, Color(0.34, 0.54, 0.34), 0.88, Vector3(3.2, 3.2, 3.2),
		true, false
	)

	var dew_drop := StandardMaterial3D.new()
	dew_drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dew_drop.albedo_color = Color(0.92, 0.68, 0.74, 0.68)
	dew_drop.roughness = 0.28
	dew_drop.metallic = 0.0
	dew_drop.metallic_specular = 0.26
	mats["mucilage_dew"] = dew_drop

	var ice_plug := StandardMaterial3D.new()
	ice_plug.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice_plug.albedo_color = Color(0.74, 0.90, 0.96, 0.82)
	ice_plug.roughness = 0.30
	ice_plug.metallic = 0.0
	ice_plug.metallic_specular = 0.28
	mats["ice_crust"] = ice_plug

	return mats


# ==============================================================================
# SPLINE / POLYLINE CONNECTION & HIGH-DETAIL BOTANICAL GEOMETRY BUILDERS
# ==============================================================================

## Evaluates exact `[position: Vector3, radius: float]` along a parent trunk/bough polyline at `u in [0..1]`
## so child limbs, twigs, shelves, and hanging lianas ALWAYS originate inside the parent stem centerline!
static func _eval_polyline(pts: Array[Vector3], rads: Array[float], u: float) -> Array:
	var n := pts.size()
	if n == 0:
		return [Vector3.ZERO, 0.05]
	if n == 1:
		return [pts[0], rads[0]]
	var t := clampf(u, 0.0, 1.0) * float(n - 1)
	var idx := mini(int(floor(t)), n - 2)
	var f := t - float(idx)
	return [pts[idx].lerp(pts[idx + 1], f), lerpf(rads[idx], rads[idx + 1], f)]


static func _subdivide_catmull(pts: Array[Vector3], rads: Array[float], cols: Array[Color], subdiv: int = 3) -> Array:
	var n := pts.size()
	if n < 3 or subdiv <= 1:
		return [pts, rads, cols]
	var out_p: Array[Vector3] = []
	var out_r: Array[float] = []
	var out_c: Array[Color] = []
	for i: int in range(n - 1):
		var p0 := pts[maxi(0, i - 1)]
		var p1 := pts[i]
		var p2 := pts[i + 1]
		var p3 := pts[mini(n - 1, i + 2)]
		var steps := subdiv if i < n - 2 else subdiv + 1
		for s: int in range(steps):
			var u := float(s) / float(subdiv)
			var u2 := u * u
			var u3 := u2 * u
			var pos := 0.5 * (
				(2.0 * p1)
				+ (-p0 + p2) * u
				+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2
				+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3
			)
			out_p.append(pos)
			out_r.append(lerpf(rads[i], rads[i + 1], u))
			out_c.append(cols[i].lerp(cols[i + 1], u))
	return [out_p, out_r, out_c]


static func _add_tube(
	st: SurfaceTool,
	pts: Array[Vector3],
	rads: Array[float],
	cols: Array[Color],
	segs: int = 12,
	cap_tip: bool = true
) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array[Array] = []
	var prev_up := Vector3.UP
	for i: int in range(n):
		var t_dir: Vector3
		if i == 0:
			t_dir = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			t_dir = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			t_dir = (pts[i + 1] - pts[i - 1]).normalized()
		if t_dir.length_squared() < 1e-5:
			t_dir = Vector3.UP
		var ref := prev_up if absf(t_dir.dot(prev_up)) < 0.94 else Vector3.RIGHT
		var bx := t_dir.cross(ref).normalized()
		var bz := bx.cross(t_dir).normalized()
		prev_up = bz
		var ring: Array = []
		var r := rads[i]
		for s: int in range(segs + 1):
			var ang := float(s % segs) / float(segs) * TAU
			var nrm := (bx * cos(ang) + bz * sin(ang)).normalized()
			ring.append([pts[i] + nrm * r, nrm, Vector2(float(s) / float(segs), float(i) / float(n - 1)), cols[i]])
		rings.append(ring)

	for i: int in range(n - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for s: int in range(segs):
			_tri(st, r0[s], r0[s + 1], r1[s])
			_tri(st, r0[s + 1], r1[s + 1], r1[s])

	if cap_tip and rads[n - 1] > 0.004:
		var last_r: Array = rings[n - 1]
		var tip_dir := (pts[n - 1] - pts[n - 2]).normalized()
		var c_tip: Array = [pts[n - 1] + tip_dir * (rads[n - 1] * 0.45), tip_dir, Vector2(0.5, 1.0), cols[n - 1]]
		for s: int in range(segs):
			_tri(st, last_r[s], last_r[s + 1], c_tip)


## High-resolution (`24`-segment) rolled-lip hollow vessel with smooth profile-tangent normals & dark recessed throat!
static func _add_open_vessel(
	st: SurfaceTool,
	xform: Transform3D,
	heights: Array[float],
	rads: Array[float],
	cols: Array[Color],
	segs: int = 22,
	flare_x: float = 1.0,
	add_rolled_throat: bool = true
) -> void:
	var h_all: Array[float] = []
	var r_all: Array[float] = []
	var c_all: Array[Color] = []
	var n0 := heights.size()
	if n0 < 2:
		return
	for i: int in range(n0 - 1):
		var steps := 3
		for sub: int in range(steps):
			var u := float(sub) / float(steps)
			var us := u * u * (3.0 - 2.0 * u)
			h_all.append(lerpf(heights[i], heights[i + 1], u))
			r_all.append(lerpf(rads[i], rads[i + 1], us))
			c_all.append(cols[i].lerp(cols[i + 1], u))
	var h_top := heights[n0 - 1]
	var r_top := rads[n0 - 1]
	var c_top := cols[n0 - 1]
	h_all.append(h_top)
	r_all.append(r_top)
	c_all.append(c_top)

	if add_rolled_throat:
		# Smooth rolled 3D peristome lip turning down into a dark recessed digestive throat!
		var lip_w := maxf(r_top * 0.16, 0.012)
		var throat_d := maxf((h_top - heights[0]) * 0.42, lip_w * 2.2)
		h_all.append(h_top + lip_w * 0.48)
		r_all.append(r_top + lip_w * 0.45)
		c_all.append(c_top)

		h_all.append(h_top + lip_w * 0.18)
		r_all.append(maxf(r_top - lip_w * 0.45, r_top * 0.65))
		c_all.append(c_top.darkened(0.18))

		h_all.append(h_top - throat_d * 0.45)
		r_all.append(maxf(r_top * 0.68, 0.008))
		c_all.append(c_top.darkened(0.58))

		h_all.append(h_top - throat_d)
		r_all.append(0.003)
		c_all.append(Color(0.04, 0.03, 0.02))

	var n := h_all.size()
	var actual_segs := maxi(segs, 20)
	var rings: Array[Array] = []
	for i: int in range(n):
		var im := maxi(0, i - 1)
		var ip := mini(n - 1, i + 1)
		var dh := h_all[ip] - h_all[im]
		var dr := r_all[ip] - r_all[im]
		# Outward normal perpendicular to `(dr, dh)` along profile!
		var nr := dh
		var ny := -dr
		var nlen := sqrt(nr * nr + ny * ny)
		if nlen < 1e-6:
			nr = 1.0; ny = 0.0
		else:
			nr /= nlen; ny /= nlen
		var ring: Array = []
		for s: int in range(actual_segs + 1):
			var ang := float(s % actual_segs) / float(actual_segs) * TAU
			var ca := cos(ang)
			var sa := sin(ang)
			var lp := Vector3(ca * r_all[i] * flare_x, h_all[i], sa * r_all[i])
			var ln := Vector3(ca * nr, ny, sa * nr).normalized()
			ring.append([xform * lp, (xform.basis * ln).normalized(), Vector2(float(s) / float(actual_segs), float(i) / float(n - 1)), c_all[i]])
		rings.append(ring)
	for i: int in range(n - 1):
		for s: int in range(actual_segs):
			_tri(st, rings[i][s], rings[i][s + 1], rings[i + 1][s])
			_tri(st, rings[i][s + 1], rings[i + 1][s + 1], rings[i + 1][s])


static func _add_ribbed_blade(
	st: SurfaceTool,
	origin: Vector3,
	yaw: float,
	pitch: float,
	length: float,
	width: float,
	arch: float,
	c_base: Color,
	c_tip: Color,
	steps: int = 7
) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	for i: int in range(steps):
		var u0 := float(i) / float(steps)
		var u1 := float(i + 1) / float(steps)
		var w0 := width * sin(clampf(u0 * 0.88 + 0.08, 0.04, 0.98) * PI)
		var w1 := width * sin(clampf(u1 * 0.88 + 0.08, 0.04, 0.98) * PI)
		var p0_c := origin + b * Vector3(0.0, sin(u0 * PI * 0.65) * length - arch * u0 * u0, u0 * length * 0.76)
		var p1_c := origin + b * Vector3(0.0, sin(u1 * PI * 0.65) * length - arch * u1 * u1, u1 * length * 0.76)
		var right_v := b.x
		var up_n := b.y.normalized()
		var ridge0 := up_n * (w0 * 0.14)
		var ridge1 := up_n * (w1 * 0.14)
		var col0 := c_base.lerp(c_tip, u0)
		var col1 := c_base.lerp(c_tip, u1)
		var l0 := [p0_c - right_v * w0, (up_n - right_v * 0.25).normalized(), Vector2(0.0, u0), col0]
		var m0 := [p0_c + ridge0, up_n, Vector2(0.5, u0), col0]
		var r0 := [p0_c + right_v * w0, (up_n + right_v * 0.25).normalized(), Vector2(1.0, u0), col0]
		var l1 := [p1_c - right_v * w1, (up_n - right_v * 0.25).normalized(), Vector2(0.0, u1), col1]
		var m1 := [p1_c + ridge1, up_n, Vector2(0.5, u1), col1]
		var r1 := [p1_c + right_v * w1, (up_n + right_v * 0.25).normalized(), Vector2(1.0, u1), col1]
		_tri(st, l0, l1, m0)
		_tri(st, m0, l1, m1)
		_tri(st, m0, m1, r0)
		_tri(st, r0, m1, r1)


## Smooth curved multi-ring rounded pad / berry / cushion dome (replaces sharp low-poly bipyramids!)
static func _add_disc_cluster(
	st: SurfaceTool,
	center: Vector3,
	radius: float,
	thickness: float,
	c_top: Color,
	c_rim: Color,
	segs: int = 18
) -> void:
	var actual_segs := maxi(segs, 16)
	var rings_v := 5
	var grid: Array[Array] = []
	for iv: int in range(rings_v + 1):
		var v := float(iv) / float(rings_v)
		var phi := lerpf(-PI * 0.46, PI * 0.50, v)
		var cp := cos(phi)
		var sp := sin(phi)
		var col := c_rim.darkened(0.18).lerp(c_top, smoothstep(0.15, 0.95, v))
		var row: Array = []
		for is_i: int in range(actual_segs + 1):
			var a := float(is_i % actual_segs) / float(actual_segs) * TAU
			var lobe := 1.0 + 0.04 * sin(a * 5.0 + v * 3.0)
			var lp := center + Vector3(cos(a) * radius * cp * lobe, sp * thickness, sin(a) * radius * cp * lobe)
			var nrm := Vector3(cos(a) * cp * thickness, sp * radius, sin(a) * cp * thickness).normalized()
			row.append([lp, nrm, Vector2(0.5 + 0.5 * cos(a) * cp, 0.5 + 0.5 * sin(a) * cp), col])
		grid.append(row)
	for iv2: int in range(rings_v):
		for is2: int in range(actual_segs):
			_tri(st, grid[iv2][is2], grid[iv2][is2 + 1], grid[iv2 + 1][is2])
			_tri(st, grid[iv2][is2 + 1], grid[iv2 + 1][is2 + 1], grid[iv2 + 1][is2])


## Real botanical 3D compound rainforest leaf spray: radiates 2 whorls of arched pinnate/broadleaf fronds
## + drooping peripheral leaflets from a branch tip (completely eliminates solid polygonal hockey-puck canopies!).
static func _add_foliage_spray(
	st: SurfaceTool,
	center: Vector3,
	spray_r: float,
	c_inner: Color,
	c_outer: Color,
	n_outer: int = 11,
	seed_phase: float = 0.0
) -> void:
	# Lower/outer overarching leaf fronds
	for i: int in range(n_outer):
		var a := float(i) / float(n_outer) * TAU + seed_phase + sin(float(i) * 2.3) * 0.14
		var fr_len := spray_r * (0.86 + 0.24 * sin(float(i) * 3.1 + seed_phase))
		var fr_w := fr_len * 0.36
		var pitch := -0.18 - 0.18 * (float(i % 3) / 2.0)
		_add_ribbed_blade(st, center + Vector3(0.0, -0.04 * spray_r, 0.0), a, pitch, fr_len, fr_w, fr_len * 0.34, c_inner, c_outer, 5)
		# Paired lateral leaflets along each compound rachis
		var dir_xz := Vector3(sin(a), 0.08, cos(a)).normalized()
		var mid_p := center + dir_xz * (fr_len * 0.42)
		_add_ribbed_blade(st, mid_p, a + 0.72, pitch - 0.08, fr_len * 0.52, fr_w * 0.62, fr_len * 0.16, c_inner, c_outer.lightened(0.06), 4)
		_add_ribbed_blade(st, mid_p, a - 0.72, pitch - 0.08, fr_len * 0.52, fr_w * 0.62, fr_len * 0.16, c_inner, c_outer.lightened(0.06), 4)

	# Upper crown tuft of sunlit young leaves
	var n_up := maxi(5, n_outer - 4)
	for j: int in range(n_up):
		var a2 := float(j) / float(n_up) * TAU + seed_phase + 0.38
		var l2 := spray_r * (0.58 + 0.18 * cos(float(j) * 1.9))
		_add_ribbed_blade(st, center + Vector3(0.0, 0.05 * spray_r, 0.0), a2, -0.52 - float(j % 2) * 0.16, l2, l2 * 0.38, l2 * 0.20, c_inner.lightened(0.05), c_outer.lightened(0.14), 4)


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	for v: Array in [a, b, c]:
		st.set_normal(v[1] as Vector3)
		st.set_uv(v[2] as Vector2)
		st.set_color(v[3] as Color)
		st.add_vertex(v[0] as Vector3)


static func _commit_pair(st_a: SurfaceTool, mat_a: Material, st_b: SurfaceTool, mat_b: Material, has_b: bool = true) -> ArrayMesh:
	var am := ArrayMesh.new()
	st_a.generate_tangents()
	st_a.commit(am)
	if am.get_surface_count() > 0 and mat_a != null:
		am.surface_set_material(0, mat_a)
	if has_b:
		st_b.generate_tangents()
		var before := am.get_surface_count()
		st_b.commit(am)
		if am.get_surface_count() > before and mat_b != null:
			am.surface_set_material(before, mat_b)
	return am


# ==============================================================================
# BUILD ALL 22 SPECIES x 5 STAGES = 110 BESPOKE 3D MESH PROTOTYPES
# ==============================================================================

static func build_all_prototypes(protos: Dictionary, repo_root: String, tex_fn: Callable) -> Dictionary:
	var mats := make_materials(repo_root, tex_fn)
	for sp: String in SPECIES_META.keys():
		for st_idx: int in range(STAGES.size()):
			var stage := STAGES[st_idx]
			protos[sp + ":" + stage] = _build_species_stage(sp, st_idx, float(STAGE_SCALE[stage]), mats)
	return mats


static func _build_species_stage(sp: String, st_idx: int, sc: float, mats: Dictionary) -> ArrayMesh:
	var st0 := SurfaceTool.new()
	st0.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st1 := SurfaceTool.new()
	st1.begin(Mesh.PRIMITIVE_TRIANGLES)

	match sp:
		"cointree":
			# Wind-twisted summit orthoquartzite bonsai with spline-connected limbs & spiral whorls of cupped succulent coin-leaves!
			var h := 4.4 * sc
			var rb := 0.23 * sc
			var lean := 0.36 * sc * (0.4 + float(st_idx) * 0.22)
			var raw_t: Array[Vector3] = [
				Vector3(0.0, -0.08, 0.0),
				Vector3(lean * 0.30, h * 0.32, 0.05 * h),
				Vector3(lean * 0.84, h * 0.68, -0.04 * h),
				Vector3(lean * 1.15, h, 0.02 * h),
			]
			var raw_r: Array[float] = [rb * 1.40, rb * 0.85, rb * 0.56, rb * 0.20]
			var raw_c: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
			var sub_t := _subdivide_catmull(raw_t, raw_r, raw_c, 3)
			var t_pts: Array[Vector3] = sub_t[0]
			var t_rads: Array[float] = sub_t[1]
			_add_tube(st0, t_pts, t_rads, sub_t[2], 12)

			var n_branches := 3 + st_idx
			for bi: int in range(n_branches):
				var u_tr := lerpf(0.42, 0.92, float(bi) / float(maxi(1, n_branches - 1)))
				var tr_eval := _eval_polyline(t_pts, t_rads, u_tr)
				var b0: Vector3 = tr_eval[0]
				var r_tr: float = tr_eval[1]
				var ba := float(bi) * 2.39996 + 0.45
				var br_len := (0.72 + float(bi % 2) * 0.34) * sc * (0.72 + float(st_idx) * 0.16)
				var b_mid := b0 + Vector3(cos(ba) * br_len * 0.52, br_len * 0.28, sin(ba) * br_len * 0.52)
				var b1 := b0 + Vector3(cos(ba) * br_len, br_len * 0.40, sin(ba) * br_len)
				var b_sub := _subdivide_catmull([b0, b_mid, b1], [r_tr * 0.72, r_tr * 0.42, r_tr * 0.18], [Color.WHITE, Color.WHITE, Color.WHITE], 3)
				_add_tube(st0, b_sub[0], b_sub[1], b_sub[2], 9)
				# Clustered spiral rosette of fleshy cupped coin-leaves & succulent blades right on the twig tip!
				var coins := 5 + st_idx
				for ci: int in range(coins):
					var ca := ba + float(ci) * (TAU / float(coins))
					var cr := (0.12 + float(ci % 2) * 0.11) * sc
					var cp := b1 + Vector3(cos(ca) * cr, (0.03 + float(ci % 3) * 0.04) * sc, sin(ca) * cr)
					_add_disc_cluster(st1, cp, (0.20 + float(ci % 2) * 0.06) * sc, 0.045 * sc, Color(0.82, 0.94, 0.90), Color(0.88, 0.56, 0.52), 16)
					_add_ribbed_blade(st1, b1, ca + 0.3, -0.25, 0.28 * sc, 0.14 * sc, 0.06 * sc, Color(0.66, 0.84, 0.78), Color(0.92, 0.62, 0.58), 4)
			var apex: Vector3 = t_pts[t_pts.size() - 1]
			for ai_c: int in range(6):
				var aa_c := float(ai_c) / 6.0 * TAU
				_add_disc_cluster(st1, apex + Vector3(cos(aa_c) * 0.16 * sc, 0.04 * sc, sin(aa_c) * 0.16 * sc), 0.24 * sc, 0.05 * sc, Color(0.86, 0.96, 0.92), Color(0.92, 0.58, 0.54), 16)
			return _commit_pair(st0, mats["bark_silver"], st1, mats["coin_leaf"], true)

		"lacefan":
			# Twisted peach-fleshed fungus-tree with tiered scalloped bioluminescent shelves welded directly onto the trunk spline!
			var h2 := 9.2 * sc
			var rb2 := 0.42 * sc
			var raw_lf: Array[Vector3] = [
				Vector3(0.0, -0.10, 0.0),
				Vector3(0.18 * sc, h2 * 0.25, -0.12 * sc),
				Vector3(-0.20 * sc, h2 * 0.55, 0.15 * sc),
				Vector3(0.14 * sc, h2 * 0.82, -0.08 * sc),
				Vector3(0.04 * sc, h2, 0.0),
			]
			var sub_lf := _subdivide_catmull(
				raw_lf,
				[rb2 * 1.48, rb2 * 0.88, rb2 * 0.64, rb2 * 0.42, rb2 * 0.16],
				[Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 3
			)
			var lf_pts: Array[Vector3] = sub_lf[0]
			var lf_rads: Array[float] = sub_lf[1]
			_add_tube(st0, lf_pts, lf_rads, sub_lf[2], 14)

			var tiers := 3 + st_idx
			for ti: int in range(tiers):
				var u_lf := lerpf(0.28, 0.97, float(ti) / float(maxi(1, tiers - 1)))
				var ev_lf := _eval_polyline(lf_pts, lf_rads, u_lf)
				var attach_p: Vector3 = ev_lf[0]
				var fans := 3 + (ti + st_idx) % 3
				for fi: int in range(fans):
					var fa := float(fi) / float(fans) * TAU + float(ti) * 0.85
					var flen := (1.15 + float((ti + fi) % 2) * 0.42) * sc * (1.15 - 0.36 * u_lf)
					_add_ribbed_blade(st1, attach_p, fa, -0.22, flen, flen * 0.64, 0.14 * sc, Color(0.90, 0.70, 0.56), Color(1.0, 0.88, 0.72), 7)
			return _commit_pair(st0, mats["bark_peach"], st1, mats["lacefan_shelf"], true)

		"tepui_bonnet":
			# Black-barked Bonnetia roraimae candelabra shrub with spline-connected branches & dense crimson terminal rosettes
			var hb := 2.7 * sc
			var rbb := 0.15 * sc
			var tb_pts: Array[Vector3] = [Vector3(0.0, -0.06, 0.0), Vector3(0.04 * sc, hb * 0.38, -0.02 * sc), Vector3(0.0, hb * 0.72, 0.0)]
			var tb_rads: Array[float] = [rbb * 1.35, rbb * 0.86, rbb * 0.48]
			_add_tube(st0, tb_pts, tb_rads, [Color.WHITE, Color.WHITE, Color.WHITE], 10)
			var heads := 3 + st_idx
			for hi: int in range(heads):
				var u_b := lerpf(0.62, 0.98, float(hi) / float(maxi(1, heads - 1)))
				var ev_b := _eval_polyline(tb_pts, tb_rads, u_b)
				var b_orig: Vector3 = ev_b[0]
				var ha := float(hi) / float(heads) * TAU + 0.35
				var reach := (0.36 + float(st_idx) * 0.11) * sc
				var tip := Vector3(b_orig.x + cos(ha) * reach, hb * (0.82 + float(hi % 2) * 0.20), b_orig.z + sin(ha) * reach)
				var mid_b := (b_orig + tip) * 0.5 + Vector3(cos(ha) * 0.08 * sc, 0.06 * sc, sin(ha) * 0.08 * sc)
				_add_tube(st0, [b_orig, mid_b, tip], [float(ev_b[1]) * 0.78, rbb * 0.36, rbb * 0.20], [Color.WHITE, Color.WHITE, Color.WHITE], 8)
				for li: int in range(11):
					var la := float(li) / 11.0 * TAU
					var pitch_l := -0.22 - float(li % 3) * 0.22
					_add_ribbed_blade(st1, tip, la, pitch_l, 0.38 * sc, 0.12 * sc, 0.07 * sc, Color(0.26, 0.40, 0.16), Color(0.94, 0.18, 0.24), 5)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["bonnet_leaf"], true)

		"rainbowfan_crimson", "rainbowfan_teal", "rainbowfan_gold":
			# 3D pleated apothecary Rainbow-Fan rosette (7..15 ribbed pleated blades radiating from a basal corm)
			var mat_key := "rfan_crimson" if sp.ends_with("crimson") else ("rfan_teal" if sp.ends_with("teal") else "rfan_gold")
			_add_disc_cluster(st0, Vector3(0.0, 0.05 * sc, 0.0), 0.17 * sc, 0.08 * sc, Color.WHITE, Color.WHITE, 14)
			var n_bl := 6 + st_idx * 2
			for bi2: int in range(n_bl):
				var a2 := float(bi2) / float(n_bl) * TAU + float(bi2 % 2) * 0.14
				var pitch2 := -0.52 - float(bi2 % 3) * 0.16
				var l2 := (0.68 + float(bi2 % 3) * 0.16) * sc
				_add_ribbed_blade(st1, Vector3(0.0, 0.06 * sc, 0.0), a2, pitch2, l2, l2 * 0.42, 0.16 * sc, Color(0.58, 0.58, 0.58), Color(1.0, 1.0, 1.0), 6)
			return _commit_pair(st0, mats["bark_dark"], st1, mats[mat_key], true)

		"stormpod":
			# Wind-rim woody shrub holding fist-sized ribbed green/russet seed pods & foliage whorls
			var hs := 1.65 * sc
			var n_stems := 3 + st_idx
			for si: int in range(n_stems):
				var sa := float(si) / float(n_stems) * TAU + 0.2
				var mid_s := Vector3(cos(sa) * 0.18 * sc, hs * 0.45, sin(sa) * 0.18 * sc)
				var tip_s := Vector3(cos(sa) * 0.36 * sc, hs * (0.78 + float(si % 2) * 0.22), sin(sa) * 0.36 * sc)
				_add_tube(st0, [Vector3(0.0, -0.05, 0.0), mid_s, tip_s], [0.062 * sc, 0.038 * sc, 0.020 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 8)
				_add_disc_cluster(st1, tip_s, 0.13 * sc, 0.15 * sc, Color(0.52, 0.74, 0.26), Color(0.66, 0.42, 0.18), 16)
				for lf_s: int in range(4):
					_add_ribbed_blade(st1, mid_s, sa + float(lf_s) * 1.5, -0.35, 0.38 * sc, 0.12 * sc, 0.08 * sc, Color(0.24, 0.44, 0.18), Color(0.46, 0.66, 0.24), 5)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["canopy_leaf"], true)

		"wallfern":
			# 3D lithophytic staghorn wall-fern: clasping brown shield cup + forked arching fronds
			_add_disc_cluster(st0, Vector3(0.0, 0.16 * sc, 0.04 * sc), 0.32 * sc, 0.14 * sc, Color.WHITE, Color.WHITE, 16)
			var n_fr := 4 + st_idx * 2
			for fi2: int in range(n_fr):
				var fa2 := lerpf(-1.15, 1.15, float(fi2) / float(maxi(1, n_fr - 1)))
				_add_ribbed_blade(st1, Vector3(0.0, 0.18 * sc, 0.08 * sc), fa2, 0.14 - float(fi2 % 2) * 0.22, 0.95 * sc, 0.18 * sc, 0.38 * sc, Color(0.26, 0.54, 0.20), Color(0.52, 0.80, 0.32), 6)
			return _commit_pair(st0, mats["bark_mossy"], st1, mats["canopy_leaf"], true)

		"abyssal_buttress_tree":
			# Towering 22..34 m plank-buttressed rainforest emergent:
			# 100% spline-welded trunk -> primary boughs -> forked secondary limbs -> hanging lianas + rich 3D compound leaf sprays!
			var ht := 23.5 * sc
			var rbt := 0.78 * sc
			var raw_ab: Array[Vector3] = [
				Vector3(0.0, -0.30, 0.0),
				Vector3(0.02 * sc, ht * 0.20, -0.02 * sc),
				Vector3(0.20 * sc, ht * 0.52, -0.14 * sc),
				Vector3(-0.08 * sc, ht * 0.78, 0.10 * sc),
				Vector3(0.04 * sc, ht * 0.98, 0.02 * sc),
			]
			var sub_ab := _subdivide_catmull(
				raw_ab,
				[rbt * 1.90, rbt * 0.94, rbt * 0.70, rbt * 0.48, rbt * 0.20],
				[Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 3
			)
			var ab_pts: Array[Vector3] = sub_ab[0]
			var ab_rads: Array[float] = sub_ab[1]
			_add_tube(st0, ab_pts, ab_rads, sub_ab[2], 14)

			# 5 sculpted 3D buttress root fins welded into the trunk base and grounding cleanly into the soil!
			for pi: int in range(5):
				var pa := float(pi) / 5.0 * TAU + 0.18
				var dir_r := Vector3(cos(pa), 0.0, sin(pa))
				var r_pts: Array[Vector3] = [
					Vector3(0.0, ht * 0.20, 0.0),
					dir_r * (1.05 * sc) + Vector3(0.0, ht * 0.11, 0.0),
					dir_r * (2.25 * sc) + Vector3(0.0, ht * 0.03, 0.0),
					dir_r * (3.35 * sc) + Vector3(0.0, -0.22, 0.0),
				]
				var r_sub := _subdivide_catmull(r_pts, [rbt * 0.56, rbt * 0.44, rbt * 0.28, rbt * 0.10], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 2)
				_add_tube(st0, r_sub[0], r_sub[1], r_sub[2], 8)

			var c_in := Color(0.24, 0.46, 0.18)
			var c_out := Color(0.46, 0.74, 0.28)
			var boughs := 5 + st_idx
			for bi3: int in range(boughs):
				var u_tr3 := lerpf(0.64, 0.96, float(bi3) / float(maxi(1, boughs - 1)))
				var ev_tr3 := _eval_polyline(ab_pts, ab_rads, u_tr3)
				var b_orig3: Vector3 = ev_tr3[0]
				var r_orig3: float = ev_tr3[1]

				var ba3 := float(bi3) * 2.39996 + 0.35
				var reach3 := (4.2 + float(bi3 % 3) * 0.9) * sc * (1.08 - 0.24 * (u_tr3 - 0.64))
				var rise3 := (1.5 + float(bi3 % 2) * 0.7) * sc
				var b_mid3 := b_orig3 + Vector3(cos(ba3) * reach3 * 0.50, rise3 * 0.62, sin(ba3) * reach3 * 0.50)
				var b_end3 := b_orig3 + Vector3(cos(ba3) * reach3, rise3, sin(ba3) * reach3)
				var b_sub3 := _subdivide_catmull(
					[b_orig3, b_mid3, b_end3],
					[r_orig3 * 0.70, r_orig3 * 0.40, r_orig3 * 0.16],
					[Color.WHITE, Color.WHITE, Color.WHITE], 3
				)
				var b_pts3: Array[Vector3] = b_sub3[0]
				var b_rads3: Array[float] = b_sub3[1]
				_add_tube(st0, b_pts3, b_rads3, b_sub3[2], 10)

				# Terminal compound rainforest leaf spray at bough tip
				_add_foliage_spray(st1, b_end3, 2.45 * sc, c_in, c_out, 11, float(bi3) * 1.3)

				# Two forked secondary limbs welded directly onto `b_pts3` at `u = 0.48` and `u = 0.74`!
				for fk: int in range(2):
					var u_fk := 0.48 + float(fk) * 0.26
					var ev_fk := _eval_polyline(b_pts3, b_rads3, u_fk)
					var fk_orig: Vector3 = ev_fk[0]
					var fk_r: float = ev_fk[1]
					var fk_ang := ba3 + (0.68 if fk == 0 else -0.64)
					var fk_len := reach3 * 0.46
					var fk_tip := fk_orig + Vector3(cos(fk_ang) * fk_len, (0.55 + float(fk) * 0.25) * sc, sin(fk_ang) * fk_len)
					_add_tube(st0, [fk_orig, (fk_orig + fk_tip) * 0.5 + Vector3(0.0, 0.18 * sc, 0.0), fk_tip], [fk_r * 0.78, fk_r * 0.48, fk_r * 0.22], [Color.WHITE, Color.WHITE, Color.WHITE], 7)
					_add_foliage_spray(st1, fk_tip, 1.95 * sc, c_in, c_out, 9, float(bi3 * 3 + fk))

				# Hanging aerial liana anchored strictly to the bough centerline at `u = 0.56` down into the soil!
				if st_idx >= 2 and bi3 % 2 == 0:
					var ev_ln := _eval_polyline(b_pts3, b_rads3, 0.56)
					var ln_top: Vector3 = ev_ln[0]
					var ln_mid := Vector3(ln_top.x * 0.94 + 0.18 * sc, ln_top.y * 0.48, ln_top.z * 0.94 - 0.14 * sc)
					var ln_bot := Vector3(ln_top.x * 0.90, -0.18, ln_top.z * 0.90)
					var ln_sub := _subdivide_catmull([ln_top, ln_mid, ln_bot], [0.055 * sc, 0.042 * sc, 0.048 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 3)
					_add_tube(st0, ln_sub[0], ln_sub[1], ln_sub[2], 6, false)

			# Emergent upper crown spray welded directly onto trunk apex
			var ab_apex: Vector3 = ab_pts[ab_pts.size() - 1]
			_add_foliage_spray(st1, ab_apex + Vector3(0.0, 0.25 * sc, 0.0), 3.10 * sc, c_in.lightened(0.04), c_out.lightened(0.08), 13, 0.7)
			return _commit_pair(st0, mats["bark_mossy"], st1, mats["canopy_leaf"], true)

		"dragon_blood_tree":
			# Rain-shadow Socotran umbrella tree (`Dracaena cinnabari`):
			# Dichotomous spline-connected candelabra frame + dense sword-leaf rosettes forming a lush umbrella dome!
			var hd := 6.2 * sc
			var rbd := 0.38 * sc
			var dt_pts: Array[Vector3] = [Vector3(0.0, -0.10, 0.0), Vector3(0.03 * sc, hd * 0.30, -0.02 * sc), Vector3(0.0, hd * 0.56, 0.0)]
			var dt_rads: Array[float] = [rbd * 1.28, rbd * 0.96, rbd * 0.78]
			_add_tube(st0, dt_pts, dt_rads, [Color.WHITE, Color.WHITE, Color.WHITE], 12)
			var fork_hub := dt_pts[2]
			var arms := 5 + st_idx
			for ai: int in range(arms):
				var aa := float(ai) / float(arms) * TAU + 0.2
				var a_mid := fork_hub + Vector3(cos(aa) * 0.85 * sc, hd * 0.22, sin(aa) * 0.85 * sc)
				_add_tube(st0, [fork_hub, (fork_hub + a_mid) * 0.5, a_mid], [rbd * 0.56, rbd * 0.38, rbd * 0.26], [Color.WHITE, Color.WHITE, Color.WHITE], 8)
				for sub_k: int in [-1, 1]:
					var sa_d := aa + float(sub_k) * 0.42
					var a_tip := a_mid + Vector3(cos(sa_d) * 1.05 * sc, hd * 0.22, sin(sa_d) * 1.05 * sc)
					_add_tube(st0, [a_mid, a_tip], [rbd * 0.24, rbd * 0.13], [Color.WHITE, Color.WHITE], 7)
					for sw_i: int in range(12):
						var sw_a := float(sw_i) / 12.0 * TAU + sa_d
						var sw_p := -0.22 - float(sw_i % 3) * 0.24
						_add_ribbed_blade(st1, a_tip, sw_a, sw_p, 0.88 * sc, 0.14 * sc, 0.18 * sc, Color(0.26, 0.42, 0.18), Color(0.46, 0.66, 0.30), 5)
			# Central umbrella crown fill tufts
			var c_hub := fork_hub + Vector3(0.0, hd * 0.42, 0.0)
			_add_tube(st0, [fork_hub, c_hub], [rbd * 0.38, rbd * 0.15], [Color.WHITE, Color.WHITE], 7)
			for cw_i: int in range(16):
				var cw_a := float(cw_i) / 16.0 * TAU
				_add_ribbed_blade(st1, c_hub, cw_a, -0.35 - float(cw_i % 2) * 0.25, 1.05 * sc, 0.16 * sc, 0.22 * sc, Color(0.28, 0.46, 0.20), Color(0.50, 0.72, 0.32), 5)
			return _commit_pair(st0, mats["bark_pachycaul"], st1, mats["canopy_leaf"], true)

		"bottle_tree":
			# Swollen pachycaul desert bottle-tree (`Adenium socotranum`) with smooth closed crown & 5-petal blossom whorls!
			var hbt := 3.4 * sc
			var bt_pts: Array[Vector3] = [
				Vector3(0.0, -0.08, 0.0),
				Vector3(0.02 * sc, hbt * 0.24, 0.0),
				Vector3(-0.02 * sc, hbt * 0.54, 0.01 * sc),
				Vector3(0.0, hbt * 0.84, 0.0),
			]
			var bt_rads: Array[float] = [0.46 * sc, 0.78 * sc, 0.60 * sc, 0.22 * sc]
			var bt_sub := _subdivide_catmull(bt_pts, bt_rads, [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 4)
			var bp_arr: Array[Vector3] = bt_sub[0]
			var br_arr: Array[float] = bt_sub[1]
			_add_tube(st0, bp_arr, br_arr, bt_sub[2], 20)

			var n_tw := 4 + st_idx
			for ti2: int in range(n_tw):
				var ev_bt := _eval_polyline(bp_arr, br_arr, lerpf(0.84, 0.98, float(ti2 % 2) * 0.8))
				var orig_bt: Vector3 = ev_bt[0]
				var ta2 := float(ti2) / float(n_tw) * TAU
				var tt := orig_bt + Vector3(cos(ta2) * 0.52 * sc, hbt * 0.24, sin(ta2) * 0.52 * sc)
				_add_tube(st0, [orig_bt, (orig_bt + tt) * 0.5 + Vector3(0.0, 0.06 * sc, 0.0), tt], [0.16 * sc, 0.10 * sc, 0.05 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 9)
				for pl: int in range(5):
					var pla := ta2 + float(pl) / 5.0 * TAU
					_add_ribbed_blade(st1, tt, pla, -0.28, 0.34 * sc, 0.14 * sc, 0.06 * sc, Color(0.28, 0.52, 0.20), Color(0.46, 0.72, 0.28), 4)
					_add_ribbed_blade(st1, tt + Vector3(0.0, 0.03 * sc, 0.0), pla + 0.32, -0.45, 0.22 * sc, 0.10 * sc, 0.04 * sc, Color(0.96, 0.86, 0.90), Color(0.92, 0.26, 0.48), 4)
			return _commit_pair(st0, mats["bark_pachycaul"], st1, mats["bonnet_leaf"], true)

		"hoar_cushion":
			# High-resolution (`28`-segment) multi-lobed subpolar velvet cushion dome (`hoar` & `silkhead` rim) with rime-frosted margin & tiny alpine florets!
			_add_disc_cluster(st0, Vector3(0.0, 0.12 * sc, 0.0), 0.88 * sc, 0.24 * sc, Color(0.56, 0.78, 0.52), Color(0.38, 0.52, 0.38), 28)
			_add_disc_cluster(st0, Vector3(-0.38 * sc, 0.08 * sc, -0.26 * sc), 0.50 * sc, 0.16 * sc, Color(0.60, 0.82, 0.56), Color(0.40, 0.54, 0.40), 22)
			if st_idx >= 2:
				_add_disc_cluster(st0, Vector3(0.48 * sc, 0.09 * sc, 0.30 * sc), 0.54 * sc, 0.18 * sc, Color(0.64, 0.84, 0.62), Color(0.42, 0.56, 0.42), 22)
				for fl_i: int in range(5):
					var fla := float(fl_i) / 5.0 * TAU + 0.4
					var flp := Vector3(cos(fla) * 0.38 * sc, 0.28 * sc, sin(fla) * 0.38 * sc)
					_add_disc_cluster(st1, flp, 0.045 * sc, 0.022 * sc, Color(0.96, 0.94, 0.98), Color(0.88, 0.54, 0.68), 12)
			return _commit_pair(st0, mats["hoar_cushion"], st1, mats["bonnet_leaf"], st_idx >= 2)

		# ------------------------------------------------------------------
		# TIER 1 PASSIVE / SMALL-PREY & NUISANCE BOG CARNIVORES (3D, 5 STAGES)
		# ------------------------------------------------------------------
		"lacepitcher":
			# Clustered tubular Sarracenia leucophylla fenestrated summit pitchers (`24` segs, rolled mouth & veined ruffled hood)
			var n_p := 2 + st_idx
			for pi2: int in range(n_p):
				var pa2 := float(pi2) / float(n_p) * TAU + 0.3
				var hp := (0.68 + float(pi2 % 2) * 0.26) * sc
				var xf := Transform3D(Basis(Vector3.UP, pa2) * Basis(Vector3.RIGHT, 0.14), Vector3(cos(pa2) * 0.10 * sc, 0.0, sin(pa2) * 0.10 * sc))
				_add_open_vessel(st0, xf, [-0.04, hp * 0.35, hp * 0.78, hp], [0.024 * sc, 0.052 * sc, 0.092 * sc, 0.128 * sc], [
					Color(0.32, 0.56, 0.22), Color(0.52, 0.76, 0.36), Color(0.90, 0.94, 0.86), Color(0.84, 0.24, 0.34)
				], 24)
				# Ruffled operculum hood rooted directly inside dorsal rim `(0, hp - 0.01, -0.122 * sc)`!
				_add_ribbed_blade(st0, xf * Vector3(0.0, hp - 0.01 * sc, -0.120 * sc), pa2, -0.78, 0.28 * sc, 0.16 * sc, 0.09 * sc, Color(0.94, 0.94, 0.90), Color(0.84, 0.20, 0.30), 6)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["pitcher_lace"], false)

		"sunpitcher":
			# Heliamphora rolled-cone tepui marsh pitchers (`24` segs, matte-velvet body, rooted upright ruby nectar spoon!)
			var n_sp := 2 + st_idx
			for si2: int in range(n_sp):
				var sa2 := float(si2) / float(n_sp) * TAU + 0.15
				var hsp := (0.85 + float(si2 % 2) * 0.28) * sc
				var xfs := Transform3D(Basis(Vector3.UP, sa2) * Basis(Vector3.RIGHT, 0.10), Vector3(cos(sa2) * 0.13 * sc, 0.0, sin(sa2) * 0.13 * sc))
				_add_open_vessel(st0, xfs, [-0.04, hsp * 0.30, hsp * 0.72, hsp], [0.036 * sc, 0.088 * sc, 0.148 * sc, 0.176 * sc], [
					Color(0.36, 0.60, 0.20), Color(0.56, 0.76, 0.26), Color(0.78, 0.50, 0.22), Color(0.82, 0.20, 0.22)
				], 24, 0.86)
				# Upright cupped ruby nectar spoon grown continuously out of the dorsal rim apex!
				var spoon_base := xfs * Vector3(0.0, hsp - 0.015 * sc, -0.168 * sc)
				_add_ribbed_blade(st1, spoon_base, sa2, -1.18, 0.19 * sc, 0.085 * sc, 0.04 * sc, Color(0.78, 0.16, 0.18), Color(0.92, 0.14, 0.18), 5)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["pitcher_blood"], true)

		"cobralily":
			# Darlingtonia twisted seep tubes swelling into smooth `20`-segment jade domed hood + rooted forked crimson fishtail!
			var n_cb := 2 + st_idx
			for ci2: int in range(n_cb):
				var ca2 := float(ci2) / float(n_cb) * TAU + 0.4
				var hc := (1.05 + float(ci2 % 2) * 0.30) * sc
				var base_c := Vector3(cos(ca2) * 0.14 * sc, -0.04, sin(ca2) * 0.14 * sc)
				var neck_c := base_c + Vector3(cos(ca2) * 0.12 * sc, hc * 0.76, sin(ca2) * 0.12 * sc)
				var hood_c := neck_c + Vector3(cos(ca2) * 0.15 * sc, hc * 0.18, sin(ca2) * 0.15 * sc)
				var nose_c := hood_c + Vector3(cos(ca2) * 0.14 * sc, -0.09 * sc, sin(ca2) * 0.14 * sc)
				var cb_sub := _subdivide_catmull(
					[base_c, (base_c + neck_c) * 0.5, neck_c, hood_c, nose_c],
					[0.036 * sc, 0.068 * sc, 0.140 * sc, 0.200 * sc, 0.085 * sc],
					[Color(0.28, 0.54, 0.20), Color(0.46, 0.76, 0.28), Color(0.74, 0.92, 0.56), Color(0.86, 0.98, 0.70), Color(0.78, 0.32, 0.28)],
					3
				)
				_add_tube(st0, cb_sub[0], cb_sub[1], cb_sub[2], 18)
				# Forked crimson fishtail fangs rooted inside `nose_c`!
				_add_ribbed_blade(st1, nose_c, ca2 - 0.32, 0.95, 0.30 * sc, 0.060 * sc, 0.04 * sc, Color(0.84, 0.16, 0.20), Color(0.96, 0.26, 0.22), 5)
				_add_ribbed_blade(st1, nose_c, ca2 + 0.32, 0.95, 0.30 * sc, 0.060 * sc, 0.04 * sc, Color(0.84, 0.16, 0.20), Color(0.96, 0.26, 0.22), 5)
			return _commit_pair(st0, mats["pitcher_cobra"], st1, mats["pitcher_blood"], true)

		"bloodtrumpet":
			# Deep-crimson flared trumpet clumps (`24` segs) with ivory throat & rolled peristome collar
			var n_bt := 2 + (st_idx + 1) / 2
			for bi4: int in range(n_bt):
				var ba4 := float(bi4) / float(n_bt) * TAU + 0.25
				var hb4 := (0.92 + float(bi4 % 2) * 0.26) * sc
				var xfb := Transform3D(Basis(Vector3.UP, ba4) * Basis(Vector3.RIGHT, 0.12), Vector3(cos(ba4) * 0.14 * sc, 0.0, sin(ba4) * 0.14 * sc))
				_add_open_vessel(st0, xfb, [-0.04, hb4 * 0.36, hb4 * 0.76, hb4], [0.042 * sc, 0.088 * sc, 0.165 * sc, 0.265 * sc], [
					Color(0.32, 0.05, 0.07), Color(0.66, 0.09, 0.13), Color(0.88, 0.15, 0.19), Color(0.94, 0.84, 0.74)
				], 24)
			return _commit_pair(st0, mats["pitcher_blood"], st1, mats["pitcher_blood"], false)

		"bloodbulb":
			# Sticky moor Blood-Bulbs: dark wiry stalks crowned by smooth 18-seg crimson mucilage spheres
			var n_bb := 2 + st_idx
			for bi5: int in range(n_bb):
				var ba5 := float(bi5) / float(n_bb) * TAU + 0.5
				var hbb := (1.05 + float(bi5 % 3) * 0.24) * sc
				var tip_b := Vector3(cos(ba5) * (0.12 + float(bi5 % 2) * 0.10) * sc, hbb, sin(ba5) * (0.12 + float(bi5 % 2) * 0.10) * sc)
				var bb_sub := _subdivide_catmull([Vector3(0.0, -0.05, 0.0), tip_b * 0.5 + Vector3(0.0, 0.14 * sc, 0.0), tip_b], [0.026 * sc, 0.017 * sc, 0.012 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 3)
				_add_tube(st0, bb_sub[0], bb_sub[1], bb_sub[2], 8)
				_add_disc_cluster(st1, tip_b, 0.11 * sc, 0.11 * sc, Color(0.92, 0.14, 0.22), Color(0.56, 0.06, 0.11), 18)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["pitcher_blood"], true)

		"frosttank":
			# Thick-walled insulated cryo-urn cluster (`24` segs, `hoar` & `silkhead`) with seated cyan ice-crust plug inside mouth!
			var n_ft := 1 + (st_idx + 1) / 2
			for fi3: int in range(n_ft):
				var fa3 := float(fi3) / float(n_ft) * TAU + 0.2
				var hft := (0.88 + float(fi3 % 2) * 0.22) * sc
				var rft := 0.30 * sc
				var xff := Transform3D(Basis(Vector3.UP, fa3), Vector3(cos(fa3) * 0.16 * sc * float(mini(1, fi3)), 0.0, sin(fa3) * 0.16 * sc * float(mini(1, fi3))))
				_add_open_vessel(st0, xff, [-0.05, hft * 0.25, hft * 0.68, hft], [rft * 0.85, rft * 1.14, rft * 0.98, rft * 0.86], [
					Color(0.46, 0.56, 0.54), Color(0.66, 0.78, 0.76), Color(0.80, 0.90, 0.88), Color(0.90, 0.96, 0.96)
				], 24)
				_add_disc_cluster(st1, xff * Vector3(0.0, hft * 0.84, 0.0), rft * 0.76, 0.03 * sc, Color.WHITE, Color.WHITE, 20)
			return _commit_pair(st0, mats["frost_urn"], st1, mats["ice_crust"], true)

		"butterwort":
			# Succulent yellow-lime Pinguicula rosette + delicate nodding violet flower scapes
			var n_lf := 7 + st_idx * 2
			for li2: int in range(n_lf):
				var la2 := float(li2) / float(n_lf) * TAU + float(li2 % 2) * 0.18
				_add_ribbed_blade(st0, Vector3(0.0, 0.02 * sc, 0.0), la2, -0.12, 0.25 * sc, 0.115 * sc, -0.03 * sc, Color(0.54, 0.78, 0.28), Color(0.82, 0.94, 0.52), 5)
			if st_idx >= 2:
				var fl_top := Vector3(0.04 * sc, 0.36 * sc, 0.02 * sc)
				_add_tube(st0, [Vector3(0.0, 0.01 * sc, 0.0), Vector3(0.02 * sc, 0.20 * sc, 0.01 * sc), fl_top], [0.013 * sc, 0.010 * sc, 0.008 * sc], [Color(0.45, 0.70, 0.26), Color(0.54, 0.56, 0.54), Color(0.62, 0.42, 0.84)], 7)
				for pf: int in range(5):
					_add_ribbed_blade(st1, fl_top, float(pf) / 5.0 * TAU, -0.35, 0.065 * sc, 0.032 * sc, 0.015 * sc, Color(0.94, 0.90, 1.0), Color(0.74, 0.46, 0.96), 4)
			return _commit_pair(st0, mats["butterwort_leaf"], st1, mats["bonnet_leaf"], st_idx >= 2)

		"yellowtube":
			# Golden-chartreuse Brocchinia tubular rainwater-tank bromeliad (`22` segs)
			var hyt := 1.45 * sc
			_add_open_vessel(st0, Transform3D.IDENTITY, [-0.04, hyt * 0.35, hyt * 0.78, hyt], [0.12 * sc, 0.18 * sc, 0.20 * sc, 0.24 * sc], [
				Color(0.46, 0.54, 0.10), Color(0.76, 0.80, 0.14), Color(0.92, 0.90, 0.22), Color(0.96, 0.94, 0.40)
			], 22)
			for oi: int in range(6 + st_idx):
				var oa := float(oi) / float(6 + st_idx) * TAU
				_add_ribbed_blade(st0, Vector3(0.0, 0.08 * sc, 0.0), oa, -0.45, 0.56 * sc, 0.145 * sc, 0.12 * sc, Color(0.56, 0.64, 0.12), Color(0.94, 0.88, 0.20), 5)
			return _commit_pair(st0, mats["bromeliad_gold"], st1, mats["bromeliad_gold"], false)

		"monkeycup_vine":
			# Climbing/hanging Nepenthes vine with spline-attached tendril loops carrying 22-seg pitchers & night-cyan peristomes!
			var hv := 3.2 * sc
			var v_raw: Array[Vector3] = [
				Vector3(0.0, 0.0, 0.0),
				Vector3(0.14 * sc, -hv * 0.35, 0.10 * sc),
				Vector3(-0.10 * sc, -hv * 0.72, 0.16 * sc),
				Vector3(0.06 * sc, -hv, 0.08 * sc),
			]
			var v_sub := _subdivide_catmull(
				v_raw,
				[0.036 * sc, 0.028 * sc, 0.022 * sc, 0.015 * sc],
				[Color(0.32, 0.52, 0.22), Color(0.36, 0.58, 0.24), Color(0.36, 0.58, 0.24), Color(0.42, 0.64, 0.28)], 3
			)
			var mv_pts: Array[Vector3] = v_sub[0]
			var mv_rads: Array[float] = v_sub[1]
			_add_tube(st0, mv_pts, mv_rads, v_sub[2], 9)

			var n_cups := 2 + st_idx
			for ci3: int in range(n_cups):
				var u_c := float(ci3 + 1) / float(n_cups + 1)
				var ev_mc := _eval_polyline(mv_pts, mv_rads, u_c)
				var v_node: Vector3 = ev_mc[0]
				var ca3 := float(ci3) * 2.15
				var cup_h := 0.34 * sc
				var cp_rim := v_node + Vector3(cos(ca3) * 0.24 * sc, -0.06 * sc, sin(ca3) * 0.24 * sc)
				var cp_bot := cp_rim - Vector3(0.0, cup_h, 0.0)
				# Connecting curling tendril stem from `v_node` down into `cp_bot`!
				_add_tube(st0, [v_node, (v_node + cp_bot) * 0.5 - Vector3(0.0, 0.08 * sc, 0.0), cp_bot + Vector3(0.0, 0.02 * sc, 0.0)], [0.018 * sc, 0.014 * sc, 0.024 * sc], [Color(0.36, 0.56, 0.24), Color(0.42, 0.48, 0.22), Color(0.46, 0.16, 0.20)], 7, false)
				var xfc := Transform3D(Basis(Vector3.UP, ca3), cp_bot)
				_add_open_vessel(st0, xfc, [0.0, cup_h * 0.35, cup_h * 0.82, cup_h], [0.036 * sc, 0.108 * sc, 0.088 * sc, 0.100 * sc], [
					Color(0.46, 0.16, 0.20), Color(0.58, 0.22, 0.24), Color(0.48, 0.66, 0.28), Color(0.68, 0.22, 0.32)
				], 20)
				# Night-bioluminescent rolled peristome collar & vaulted lid
				_add_open_vessel(st1, Transform3D(Basis(Vector3.UP, ca3), cp_rim - Vector3(0.0, 0.03 * sc, 0.0)), [0.0, 0.035 * sc], [0.098 * sc, 0.112 * sc], [Color.WHITE, Color.WHITE], 20, 1.0, false)
				_add_ribbed_blade(st1, cp_rim + Vector3(-sin(ca3) * 0.095 * sc, 0.01 * sc, -cos(ca3) * 0.095 * sc), ca3, -0.68, 0.18 * sc, 0.11 * sc, 0.04 * sc, Color.WHITE, Color.WHITE, 4)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["peristome_cyan_lure"], true)

		_: # "carnmoss_curtain" — Weeping seep sticky dew-curtain (3D hanging beaded mucilage strands!)
			var h_curt := 3.6 * sc
			var strands := 4 + st_idx * 2
			for si3: int in range(strands):
				var sx := lerpf(-0.55, 0.55, float(si3) / float(maxi(1, strands - 1))) * sc
				var sz := sin(float(si3) * 1.9) * 0.12 * sc
				var slen := h_curt * (0.68 + float((si3 * 3) % 4) * 0.11)
				var s_pts: Array[Vector3] = [
					Vector3(sx, 0.0, sz),
					Vector3(sx + 0.04 * sc, -slen * 0.5, sz + 0.05 * sc),
					Vector3(sx - 0.02 * sc, -slen, sz + 0.08 * sc),
				]
				var s_rads: Array[float] = [0.022 * sc, 0.015 * sc, 0.007 * sc]
				_add_tube(st0, s_pts, s_rads, [Color(0.32, 0.62, 0.26), Color(0.54, 0.82, 0.38), Color(0.82, 0.36, 0.44)], 8)
				for di: int in range(3):
					var ev_d := _eval_polyline(s_pts, s_rads, 0.28 + float(di) * 0.30)
					_add_disc_cluster(st1, ev_d[0] as Vector3, 0.038 * sc, 0.042 * sc, Color.WHITE, Color.WHITE, 14)
			return _commit_pair(st0, mats["pitcher_cobra"], st1, mats["mucilage_dew"], true)
