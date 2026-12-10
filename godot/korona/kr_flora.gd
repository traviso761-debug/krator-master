extends RefCounted
## 5-Stage (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) 1K-PBR 3D Procedural Flora Library
## for Korona (`godot/korona/kr_flora.gd`).
##
## Replaces all legacy 2D crossed-quad (`G.tuft`) and flat-disc (`G.pad`) cards with true 3D botanical
## geometry across both:
##   A. Non-Carnivorous Tepui, Gorge, Rain-Shadow & Hoar-Table Endemics (`cointree`, `lacefan`,
##      `tepui_bonnet`, `rainbowfan_crimson/teal/gold`, `stormpod`, `wallfern`, `abyssal_buttress_tree`,
##      `dragon_blood_tree`, `bottle_tree`, `hoar_cushion`)
##   B. Tier 0-1 Passive, Small-Prey & Nuisance Bog Carnivorous Flora (`lacepitcher`, `sunpitcher`,
##      `cobralily`, `bloodtrumpet`, `bloodbulb`, `frosttank`, `butterwort`, `yellowtube`,
##      `monkeycup_vine`, `carnmoss_curtain`)
## (Tier 2-4 active articulated predatory traps live in `godot/korona/kr_carnivore_fauna.gd`.)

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
	"bloodtrumpet": {"name": "Glossy Crimson Blood-Trumpet", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "medium", "reagent": "dried_crimson_hood"},
	"bloodbulb": {"name": "Sticky Moor Blood-Bulb", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "small", "reagent": "bloodbulb_styptic"},
	"frosttank": {"name": "Freeze-Crust Cryo Frost-Tank", "tier": 2, "carnivore": true, "mechanism": "tank", "prey_max": "small", "reagent": "frozen_winter_catch"},
	"butterwort": {"name": "Hoar-Margin Greasy Butterwort", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "insect", "reagent": "curdling_salve_leaf"},
	"yellowtube": {"name": "Golden Tank-Bromeliad", "tier": 1, "carnivore": true, "mechanism": "tank", "prey_max": "insect", "reagent": ""},
	"monkeycup_vine": {"name": "Blue-Rimmed Hanging Monkey-Cup Vine", "tier": 1, "carnivore": true, "mechanism": "pitfall", "prey_max": "small", "reagent": "sterile_pitcher_pouch"},
	"carnmoss_curtain": {"name": "Weeping Seep Sticky Dew-Curtain", "tier": 1, "carnivore": true, "mechanism": "flypaper", "prey_max": "insect", "reagent": "cough_syrup_mucilage"},
}


static func make_materials(repo_root: String, tex_fn: Callable) -> Dictionary:
	var lib := repo_root + "/core/materials/library/"
	var mats: Dictionary = {}

	# Hydrated 1K PBR bark, chitin & organic sets (with automatic micro-grain fallback in OhSereneFauna.make_pbr)
	mats["bark_silver"] = OhSereneFauna.make_pbr(lib + "bark.smooth", tex_fn, Color(0.56, 0.54, 0.50), 0.78, 0.0, Vector3(1.4, 2.2, 1.4), false)
	mats["bark_dark"] = OhSereneFauna.make_pbr(lib + "bark.strangler", tex_fn, Color(0.22, 0.20, 0.18), 0.86, 0.0, Vector3(1.6, 2.4, 1.6), false)
	mats["bark_mossy"] = OhSereneFauna.make_pbr(lib + "bark.mossy", tex_fn, Color(0.28, 0.34, 0.22), 0.88, 0.0, Vector3(1.5, 2.2, 1.5), false)
	mats["bark_peach"] = OhSereneFauna.make_pbr(lib + "bark.flesh.red", tex_fn, Color(0.76, 0.48, 0.36), 0.68, 0.02, Vector3(1.6, 2.0, 1.6), false)
	mats["bark_pachycaul"] = OhSereneFauna.make_pbr(lib + "bark.smooth", tex_fn, Color(0.62, 0.56, 0.46), 0.80, 0.0, Vector3(1.2, 1.8, 1.2), false)

	# Foliage & non-carnivorous botanical surfaces (`vertex_color_use_as_albedo = true` for natural tip gradients)
	var coin_leaf := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.54, 0.68, 0.66), 0.54, 0.04, Vector3(2.4, 2.4, 2.4), false)
	coin_leaf.vertex_color_use_as_albedo = true
	coin_leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	coin_leaf.backlight_enabled = true
	coin_leaf.backlight = Color(0.28, 0.36, 0.30)
	mats["coin_leaf"] = coin_leaf

	var canopy_leaf := OhSereneFauna.make_pbr(lib + "foliage.thorn.cut", tex_fn, Color(0.18, 0.38, 0.16), 0.62, 0.0, Vector3(2.2, 2.2, 2.2), false)
	canopy_leaf.vertex_color_use_as_albedo = true
	canopy_leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	canopy_leaf.backlight_enabled = true
	canopy_leaf.backlight = Color(0.14, 0.28, 0.10)
	mats["canopy_leaf"] = canopy_leaf

	var bonnet_leaf := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.76, 0.22, 0.24), 0.46, 0.04, Vector3(2.6, 2.6, 2.6), false)
	bonnet_leaf.vertex_color_use_as_albedo = true
	bonnet_leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["bonnet_leaf"] = bonnet_leaf

	for rf_pair: Array in [
		["rfan_crimson", Color(0.84, 0.14, 0.22), Color(0.42, 0.06, 0.10)],
		["rfan_teal", Color(0.14, 0.72, 0.66), Color(0.06, 0.34, 0.32)],
		["rfan_gold", Color(0.92, 0.70, 0.16), Color(0.44, 0.30, 0.06)],
	]:
		var rfm := OhSereneFauna.make_pbr(lib + "bark.frill.ribbed", tex_fn, rf_pair[1] as Color, 0.42, 0.05, Vector3(2.4, 2.4, 2.4), false)
		rfm.vertex_color_use_as_albedo = true
		rfm.cull_mode = BaseMaterial3D.CULL_DISABLED
		rfm.backlight_enabled = true
		rfm.backlight = rf_pair[2] as Color
		mats[str(rf_pair[0])] = rfm

	# Diel-coupled bioluminescent Lacefan shelf shader (`0.0` daytime floor -> warm amber night glow!)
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
	lf_sh.set_shader_parameter("base_tint", Color(0.92, 0.68, 0.52))
	lf_sh.set_shader_parameter("glow_primary", Color(1.0, 0.64, 0.18))
	lf_sh.set_shader_parameter("glow_secondary", Color(0.92, 0.28, 0.44))
	lf_sh.set_shader_parameter("day_glow_floor", 0.0)
	lf_sh.set_shader_parameter("night_glow_boost", 2.35)
	lf_sh.set_shader_parameter("vein_density", 11.0)
	mats["lacefan_shelf"] = lf_sh

	# Diel-coupled electric-cyan Monkey-Cup & Man-Eater peristome lure shader (`0.0` daytime floor!)
	var mc_sh := ShaderMaterial.new()
	mc_sh.shader = LacefanGlowShader
	mc_sh.set_shader_parameter("has_albedo_tex", lf_alb != null)
	mc_sh.set_shader_parameter("has_normal_tex", lf_nrm != null)
	mc_sh.set_shader_parameter("has_orm_tex", false)
	if lf_alb != null:
		mc_sh.set_shader_parameter("albedo_tex", lf_alb)
	if lf_nrm != null:
		mc_sh.set_shader_parameter("normal_tex", lf_nrm)
	mc_sh.set_shader_parameter("base_tint", Color(0.56, 0.16, 0.24))
	mc_sh.set_shader_parameter("glow_primary", Color(0.14, 0.92, 0.96))
	mc_sh.set_shader_parameter("glow_secondary", Color(0.62, 0.18, 0.78))
	mc_sh.set_shader_parameter("day_glow_floor", 0.0)
	mc_sh.set_shader_parameter("night_glow_boost", 2.55)
	mc_sh.set_shader_parameter("vein_density", 14.0)
	mats["peristome_cyan_lure"] = mc_sh

	# Wet waxy & translucent carnivorous pitcher / sundew / cryo-urn materials
	var p_lace := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.72, 0.84, 0.58), 0.26, 0.02, Vector3(2.5, 2.5, 2.5), false)
	p_lace.vertex_color_use_as_albedo = true
	p_lace.cull_mode = BaseMaterial3D.CULL_DISABLED
	p_lace.backlight_enabled = true
	p_lace.backlight = Color(0.32, 0.44, 0.22)
	mats["pitcher_lace"] = p_lace

	var p_cobra := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.46, 0.80, 0.34), 0.22, 0.02, Vector3(2.4, 2.4, 2.4), false)
	p_cobra.vertex_color_use_as_albedo = true
	p_cobra.cull_mode = BaseMaterial3D.CULL_DISABLED
	p_cobra.backlight_enabled = true
	p_cobra.backlight = Color(0.44, 0.68, 0.32)
	mats["pitcher_cobra"] = p_cobra

	var p_blood := OhSereneFauna.make_pbr(lib + "organic.chitin", tex_fn, Color(0.64, 0.09, 0.14), 0.16, 0.04, Vector3(2.4, 2.4, 2.4), false)
	p_blood.vertex_color_use_as_albedo = true
	p_blood.cull_mode = BaseMaterial3D.CULL_DISABLED
	p_blood.clearcoat_enabled = true
	p_blood.clearcoat_roughness = 0.08
	mats["pitcher_blood"] = p_blood

	var dew_drop := StandardMaterial3D.new()
	dew_drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dew_drop.albedo_color = Color(0.96, 0.72, 0.78, 0.74)
	dew_drop.roughness = 0.03
	dew_drop.metallic = 0.08
	dew_drop.clearcoat_enabled = true
	dew_drop.clearcoat_roughness = 0.02
	mats["mucilage_dew"] = dew_drop

	var cryo_urn := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.68, 0.78, 0.76), 0.44, 0.04, Vector3(2.2, 2.2, 2.2), false)
	cryo_urn.vertex_color_use_as_albedo = true
	cryo_urn.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["frost_urn"] = cryo_urn

	var ice_plug := StandardMaterial3D.new()
	ice_plug.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice_plug.albedo_color = Color(0.76, 0.92, 0.98, 0.84)
	ice_plug.roughness = 0.08
	ice_plug.clearcoat_enabled = true
	ice_plug.clearcoat_roughness = 0.04
	mats["ice_crust"] = ice_plug

	var brom_gold := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.84, 0.82, 0.18), 0.38, 0.02, Vector3(2.4, 2.4, 2.4), false)
	brom_gold.vertex_color_use_as_albedo = true
	brom_gold.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["bromeliad_gold"] = brom_gold

	var butter_mat := OhSereneFauna.make_pbr(lib + "organic.pleat.skin", tex_fn, Color(0.68, 0.86, 0.36), 0.18, 0.02, Vector3(2.8, 2.8, 2.8), false)
	butter_mat.vertex_color_use_as_albedo = true
	butter_mat.clearcoat_enabled = true
	butter_mat.clearcoat_roughness = 0.09
	mats["butterwort_leaf"] = butter_mat

	var cushion_mat := OhSereneFauna.make_pbr(lib + "rock.lichen.iris", tex_fn, Color(0.32, 0.56, 0.34), 0.84, 0.0, Vector3(3.2, 3.2, 3.2), false)
	cushion_mat.vertex_color_use_as_albedo = true
	mats["hoar_cushion"] = cushion_mat

	return mats


# ==============================================================================
# LOW-LEVEL MULTI-SURFACE `ArrayMesh` GEOMETRY ACCUMULATORS
# ==============================================================================

static func _add_tube(
	st: SurfaceTool,
	pts: Array[Vector3],
	rads: Array[float],
	cols: Array[Color],
	segs: int = 8,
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
			var ang := float(s) / float(segs) * TAU
			var nrm := (bx * cos(ang) + bz * sin(ang)).normalized()
			ring.append([pts[i] + nrm * r, nrm, Vector2(float(s) / float(segs), float(i) / float(n - 1)), cols[i]])
		rings.append(ring)

	for i: int in range(n - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for s: int in range(segs):
			var a0: Array = r0[s]
			var a1: Array = r0[s + 1]
			var b0: Array = r1[s]
			var b1: Array = r1[s + 1]
			_tri(st, a0, a1, b0)
			_tri(st, a1, b1, b0)

	if cap_tip and rads[n - 1] > 0.004:
		var last_r: Array = rings[n - 1]
		var tip_dir := (pts[n - 1] - pts[n - 2]).normalized()
		var c_tip: Array = [pts[n - 1] + tip_dir * (rads[n - 1] * 0.35), tip_dir, Vector2(0.5, 1.0), cols[n - 1]]
		for s: int in range(segs):
			_tri(st, last_r[s], last_r[s + 1], c_tip)


static func _add_open_vessel(
	st: SurfaceTool,
	xform: Transform3D,
	heights: Array[float],
	rads: Array[float],
	cols: Array[Color],
	segs: int = 12,
	flare_x: float = 1.0
) -> void:
	var n := heights.size()
	var rings: Array[Array] = []
	for i: int in range(n):
		var ring: Array = []
		for s: int in range(segs + 1):
			var ang := float(s) / float(segs) * TAU
			var lx := cos(ang) * rads[i] * flare_x
			var lz := sin(ang) * rads[i]
			var lp := Vector3(lx, heights[i], lz)
			var ln := Vector3(cos(ang), 0.18, sin(ang)).normalized()
			ring.append([xform * lp, (xform.basis * ln).normalized(), Vector2(float(s) / float(segs), float(i) / float(n - 1)), cols[i]])
		rings.append(ring)
	for i: int in range(n - 1):
		for s: int in range(segs):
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
	steps: int = 5
) -> void:
	var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	for i: int in range(steps):
		var u0 := float(i) / float(steps)
		var u1 := float(i + 1) / float(steps)
		var w0 := width * sin(clampf(u0 * 0.85 + 0.12, 0.05, 0.98) * PI)
		var w1 := width * sin(clampf(u1 * 0.85 + 0.12, 0.05, 0.98) * PI)
		var p0_c := origin + b * Vector3(0.0, sin(u0 * PI * 0.65) * length - arch * u0 * u0, u0 * length * 0.72)
		var p1_c := origin + b * Vector3(0.0, sin(u1 * PI * 0.65) * length - arch * u1 * u1, u1 * length * 0.72)
		var right_v := b.x
		var up_n := b.y.normalized()
		var ridge0 := up_n * (w0 * 0.16)
		var ridge1 := up_n * (w1 * 0.16)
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


static func _add_disc_cluster(
	st: SurfaceTool,
	center: Vector3,
	radius: float,
	thickness: float,
	c_top: Color,
	c_rim: Color,
	segs: int = 10
) -> void:
	var top_p := [center + Vector3(0.0, thickness, 0.0), Vector3.UP, Vector2(0.5, 0.5), c_top]
	var bot_p := [center - Vector3(0.0, thickness * 0.55, 0.0), Vector3.DOWN, Vector2(0.5, 0.5), c_rim.darkened(0.22)]
	var ring: Array = []
	for s: int in range(segs + 1):
		var a := float(s) / float(segs) * TAU
		var nrm := Vector3(cos(a), 0.15, sin(a)).normalized()
		ring.append([center + Vector3(cos(a) * radius, 0.0, sin(a) * radius), nrm, Vector2(0.5 + 0.5 * cos(a), 0.5 + 0.5 * sin(a)), c_rim])
	for s: int in range(segs):
		_tri(st, top_p, ring[s], ring[s + 1])
		_tri(st, bot_p, ring[s + 1], ring[s])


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
			# Wind-twisted summit orthoquartzite bonsai with crooked limbs & round silver-coral coin pads
			var h := 4.4 * sc
			var rb := 0.22 * sc
			var lean := 0.35 * sc * (0.4 + float(st_idx) * 0.22)
			_add_tube(st0, [
				Vector3(0.0, -0.06, 0.0),
				Vector3(lean * 0.3, h * 0.32, 0.05 * h),
				Vector3(lean * 0.85, h * 0.68, -0.04 * h),
				Vector3(lean * 1.15, h, 0.02 * h),
			], [rb * 1.35, rb * 0.82, rb * 0.54, rb * 0.22], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 8)
			var n_branches := 2 + st_idx
			for bi: int in range(n_branches):
				var ba := float(bi) / float(n_branches) * TAU + 0.45
				var by := h * lerpf(0.45, 0.94, float(bi) / float(maxi(1, n_branches - 1)))
				var br_len := (0.65 + float(bi % 2) * 0.32) * sc * (0.7 + float(st_idx) * 0.16)
				var b0 := Vector3(lean * (by / h), by, 0.0)
				var b1 := b0 + Vector3(cos(ba) * br_len, br_len * 0.38, sin(ba) * br_len)
				_add_tube(st0, [b0, (b0 + b1) * 0.5 + Vector3(0.0, 0.12 * sc, 0.0), b1], [rb * 0.42, rb * 0.26, rb * 0.10], [Color.WHITE, Color.WHITE, Color.WHITE], 6)
				var coins := 3 + st_idx
				for ci: int in range(coins):
					var ca := ba + float(ci) * 1.35
					var cp := b1 + Vector3(cos(ca) * 0.26 * sc, float(ci % 2) * 0.12 * sc, sin(ca) * 0.26 * sc)
					_add_disc_cluster(st1, cp, (0.34 + float(ci % 2) * 0.10) * sc, 0.08 * sc, Color(0.86, 0.96, 0.94), Color(0.94, 0.62, 0.58), 9)
			_add_disc_cluster(st1, Vector3(lean * 1.15, h + 0.06 * sc, 0.02 * h), 0.48 * sc, 0.11 * sc, Color(0.90, 0.98, 0.96), Color(0.96, 0.64, 0.58), 10)
			return _commit_pair(st0, mats["bark_silver"], st1, mats["coin_leaf"], true)

		"lacefan":
			# Twisted peach-fleshed fungus-tree with tiered scalloped bioluminescent shelves (`korona_lacefan_glow.gdshader`)
			var h2 := 9.2 * sc
			var rb2 := 0.42 * sc
			_add_tube(st0, [
				Vector3(0.0, -0.08, 0.0),
				Vector3(0.18 * sc, h2 * 0.25, -0.12 * sc),
				Vector3(-0.22 * sc, h2 * 0.55, 0.16 * sc),
				Vector3(0.14 * sc, h2 * 0.82, -0.08 * sc),
				Vector3(0.05 * sc, h2, 0.0),
			], [rb2 * 1.45, rb2 * 0.88, rb2 * 0.64, rb2 * 0.42, rb2 * 0.18], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 10)
			var tiers := 2 + st_idx
			for ti: int in range(tiers):
				var ty := h2 * lerpf(0.32, 0.96, float(ti) / float(maxi(1, tiers - 1)))
				var fans := 3 + (ti + st_idx) % 3
				for fi: int in range(fans):
					var fa := float(fi) / float(fans) * TAU + float(ti) * 0.72
					var flen := (1.15 + float((ti + fi) % 2) * 0.45) * sc * (1.15 - 0.35 * (ty / h2))
					_add_ribbed_blade(st1, Vector3(0.0, ty, 0.0), fa, -0.24, flen, flen * 0.62, 0.14 * sc, Color(0.92, 0.72, 0.58), Color(1.0, 0.88, 0.72), 5)
			return _commit_pair(st0, mats["bark_peach"], st1, mats["lacefan_shelf"], true)

		"tepui_bonnet":
			# Black-barked Bonnetia roraimae candelabra shrub with tight crimson terminal leaf rosettes
			var hb := 2.6 * sc
			var rbb := 0.14 * sc
			_add_tube(st0, [Vector3(0.0, -0.05, 0.0), Vector3(0.04 * sc, hb * 0.45, 0.0), Vector3(0.0, hb * 0.75, 0.0)], [rbb * 1.3, rbb * 0.85, rbb * 0.55], [Color.WHITE, Color.WHITE, Color.WHITE], 7)
			var heads := 2 + st_idx
			for hi: int in range(heads):
				var ha := float(hi) / float(heads) * TAU + 0.3
				var tip := Vector3(cos(ha) * (0.35 + float(st_idx) * 0.10) * sc, hb * (0.78 + float(hi % 2) * 0.22), sin(ha) * (0.35 + float(st_idx) * 0.10) * sc)
				_add_tube(st0, [Vector3(0.0, hb * 0.52, 0.0), tip], [rbb * 0.48, rbb * 0.24], [Color.WHITE, Color.WHITE], 6)
				for li: int in range(7):
					var la := float(li) / 7.0 * TAU
					_add_ribbed_blade(st1, tip, la, -0.35, 0.36 * sc, 0.12 * sc, 0.06 * sc, Color(0.28, 0.42, 0.18), Color(0.96, 0.18, 0.24), 4)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["bonnet_leaf"], true)

		"rainbowfan_crimson", "rainbowfan_teal", "rainbowfan_gold":
			# 3D pleated apothecary Rainbow-Fan rosette (7..13 ribbed pleated blades radiating from a basal corm)
			var mat_key := "rfan_crimson" if sp.ends_with("crimson") else ("rfan_teal" if sp.ends_with("teal") else "rfan_gold")
			_add_disc_cluster(st0, Vector3(0.0, 0.05 * sc, 0.0), 0.16 * sc, 0.08 * sc, Color.WHITE, Color.WHITE, 7)
			var n_bl := 5 + st_idx * 2
			for bi2: int in range(n_bl):
				var a2 := float(bi2) / float(n_bl) * TAU + float(bi2 % 2) * 0.14
				var pitch2 := -0.58 - float(bi2 % 2) * 0.22
				var l2 := (0.68 + float(bi2 % 3) * 0.16) * sc
				_add_ribbed_blade(st1, Vector3(0.0, 0.06 * sc, 0.0), a2, pitch2, l2, l2 * 0.42, 0.16 * sc, Color(0.55, 0.55, 0.55), Color(1.0, 1.0, 1.0), 5)
			return _commit_pair(st0, mats["bark_dark"], st1, mats[mat_key], true)

		"stormpod":
			# Wind-rim woody shrub holding fist-sized ribbed green/russet seed pods
			var hs := 1.65 * sc
			var n_stems := 2 + st_idx
			for si: int in range(n_stems):
				var sa := float(si) / float(n_stems) * TAU + 0.2
				var tip_s := Vector3(cos(sa) * 0.34 * sc, hs * (0.78 + float(si % 2) * 0.22), sin(sa) * 0.34 * sc)
				_add_tube(st0, [Vector3(0.0, -0.04, 0.0), tip_s * 0.55 + Vector3(0.0, 0.2 * sc, 0.0), tip_s], [0.055 * sc, 0.036 * sc, 0.020 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 6)
				_add_disc_cluster(st1, tip_s, 0.13 * sc, 0.16 * sc, Color(0.52, 0.78, 0.26), Color(0.68, 0.44, 0.18), 8)
				_add_ribbed_blade(st1, tip_s * 0.6, sa + 0.5, -0.4, 0.38 * sc, 0.11 * sc, 0.08 * sc, Color(0.24, 0.46, 0.18), Color(0.46, 0.68, 0.24), 4)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["canopy_leaf"], true)

		"wallfern":
			# 3D lithophytic staghorn wall-fern: clasping brown shield cup + forked antler fronds
			_add_disc_cluster(st0, Vector3(0.0, 0.16 * sc, 0.04 * sc), 0.32 * sc, 0.14 * sc, Color.WHITE, Color.WHITE, 8)
			var n_fr := 3 + st_idx
			for fi2: int in range(n_fr):
				var fa2 := lerpf(-0.95, 0.95, float(fi2) / float(maxi(1, n_fr - 1)))
				_add_ribbed_blade(st1, Vector3(0.0, 0.18 * sc, 0.08 * sc), fa2, 0.18, 0.95 * sc, 0.18 * sc, 0.38 * sc, Color(0.28, 0.58, 0.22), Color(0.54, 0.84, 0.34), 5)
			return _commit_pair(st0, mats["bark_mossy"], st1, mats["canopy_leaf"], true)

		"abyssal_buttress_tree":
			# Towering 22..34 m plank-buttressed rainforest emergent roofing Plant Hell & Fertile Basin!
			var ht := 24.5 * sc
			var rbt := 0.78 * sc
			_add_tube(st0, [
				Vector3(0.0, -0.25, 0.0),
				Vector3(0.0, ht * 0.18, 0.0),
				Vector3(0.22 * sc, ht * 0.58, -0.16 * sc),
				Vector3(0.0, ht * 0.86, 0.0),
			], [rbt * 1.85, rbt * 0.92, rbt * 0.68, rbt * 0.36], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 10)
			# 5 plank root buttresses + hanging liana cords
			for pi: int in range(5):
				var pa := float(pi) / 5.0 * TAU + 0.15
				_add_ribbed_blade(st0, Vector3(0.0, ht * 0.16, 0.0), pa, 0.92, 3.2 * sc, 0.55 * sc, -0.15 * sc, Color.WHITE, Color.WHITE, 4)
			var boughs := 4 + st_idx
			for bi3: int in range(boughs):
				var ba3 := float(bi3) / float(boughs) * TAU + 0.35
				var by3 := ht * lerpf(0.72, 0.96, float(bi3) / float(maxi(1, boughs - 1)))
				var b_end := Vector3(cos(ba3) * 4.8 * sc, by3 + 1.8 * sc, sin(ba3) * 4.8 * sc)
				_add_tube(st0, [Vector3(0.0, by3, 0.0), b_end], [rbt * 0.34, rbt * 0.12], [Color.WHITE, Color.WHITE], 6)
				_add_disc_cluster(st1, b_end, 3.4 * sc, 0.85 * sc, Color(0.32, 0.64, 0.24), Color(0.16, 0.38, 0.14), 10)
				if st_idx >= 2 and bi3 % 2 == 0:
					_add_tube(st0, [b_end * 0.65, Vector3(b_end.x * 0.58, -0.1, b_end.z * 0.58)], [0.05 * sc, 0.04 * sc], [Color.WHITE, Color.WHITE], 5)
			_add_disc_cluster(st1, Vector3(0.0, ht + 1.9 * sc, 0.0), 4.4 * sc, 1.05 * sc, Color(0.38, 0.72, 0.28), Color(0.18, 0.42, 0.16), 12)
			return _commit_pair(st0, mats["bark_mossy"], st1, mats["canopy_leaf"], true)

		"dragon_blood_tree":
			# Rain-shadow lee-gorge Socotran umbrella dragon-blood tree
			var hd := 6.2 * sc
			var rbd := 0.38 * sc
			_add_tube(st0, [Vector3(0.0, -0.08, 0.0), Vector3(0.0, hd * 0.56, 0.0)], [rbd * 1.25, rbd * 0.82], [Color.WHITE, Color.WHITE], 9)
			var arms := 4 + st_idx
			for ai: int in range(arms):
				var aa := float(ai) / float(arms) * TAU
				var a_tip := Vector3(cos(aa) * 1.85 * sc, hd, sin(aa) * 1.85 * sc)
				_add_tube(st0, [Vector3(0.0, hd * 0.54, 0.0), a_tip], [rbd * 0.48, rbd * 0.20], [Color.WHITE, Color.WHITE], 6)
			_add_disc_cluster(st1, Vector3(0.0, hd + 0.28 * sc, 0.0), 2.85 * sc, 0.52 * sc, Color(0.38, 0.58, 0.26), Color(0.24, 0.36, 0.18), 14)
			return _commit_pair(st0, mats["bark_pachycaul"], st1, mats["canopy_leaf"], true)

		"bottle_tree":
			# Swollen pachycaul desert bottle-tree (`Adenium socotranum`)
			var hbt := 3.4 * sc
			_add_open_vessel(st0, Transform3D.IDENTITY, [-0.06, hbt * 0.24, hbt * 0.56, hbt * 0.86], [0.42 * sc, 0.76 * sc, 0.58 * sc, 0.18 * sc], [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE], 12)
			for ti2: int in range(3 + st_idx):
				var ta2 := float(ti2) / float(3 + st_idx) * TAU
				var tt := Vector3(cos(ta2) * 0.46 * sc, hbt * 1.05, sin(ta2) * 0.46 * sc)
				_add_tube(st0, [Vector3(0.0, hbt * 0.80, 0.0), tt], [0.14 * sc, 0.05 * sc], [Color.WHITE, Color.WHITE], 6)
				_add_disc_cluster(st1, tt, 0.34 * sc, 0.12 * sc, Color(0.92, 0.38, 0.54), Color(0.36, 0.62, 0.26), 8)
			return _commit_pair(st0, mats["bark_pachycaul"], st1, mats["bonnet_leaf"], true)

		"hoar_cushion":
			# Poured subpolar velvet dome cushion (`hoar` & `silkhead` rim)
			_add_disc_cluster(st0, Vector3(0.0, 0.18 * sc, 0.0), 0.95 * sc, 0.28 * sc, Color(0.68, 0.92, 0.64), Color(0.32, 0.54, 0.30), 14)
			if st_idx >= 2:
				_add_disc_cluster(st0, Vector3(0.55 * sc, 0.12 * sc, 0.32 * sc), 0.52 * sc, 0.18 * sc, Color(0.74, 0.96, 0.72), Color(0.34, 0.56, 0.32), 10)
			return _commit_pair(st0, mats["hoar_cushion"], st1, mats["hoar_cushion"], false)

		# ------------------------------------------------------------------
		# TIER 1 PASSIVE / SMALL-PREY & NUISANCE BOG CARNIVORES (3D, 5 STAGES)
		# ------------------------------------------------------------------
		"lacepitcher":
			# Clustered tubular Sarracenia leucophylla fenestrated summit pitchers with ruffled hoods
			var n_p := 2 + st_idx
			for pi2: int in range(n_p):
				var pa2 := float(pi2) / float(n_p) * TAU + 0.3
				var hp := (0.68 + float(pi2 % 2) * 0.26) * sc
				var xf := Transform3D(Basis(Vector3.UP, pa2) * Basis(Vector3.RIGHT, 0.14), Vector3(cos(pa2) * 0.10 * sc, 0.0, sin(pa2) * 0.10 * sc))
				_add_open_vessel(st0, xf, [-0.03, hp * 0.35, hp * 0.78, hp], [0.022 * sc, 0.048 * sc, 0.088 * sc, 0.125 * sc], [
					Color(0.32, 0.58, 0.22), Color(0.52, 0.78, 0.36), Color(0.92, 0.96, 0.88), Color(0.88, 0.24, 0.34)
				], 10)
				# Ruffled operculum hood arching over the mouth
				_add_ribbed_blade(st0, xf * Vector3(0.0, hp, -0.09 * sc), pa2, -0.78, 0.26 * sc, 0.15 * sc, 0.08 * sc, Color(0.96, 0.96, 0.92), Color(0.86, 0.18, 0.28), 4)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["pitcher_lace"], false)

		"sunpitcher":
			# Heliamphora rolled-cone tepui marsh pitchers with upright ruby nectar spoon
			var n_sp := 2 + st_idx
			for si2: int in range(n_sp):
				var sa2 := float(si2) / float(n_sp) * TAU + 0.15
				var hsp := (0.85 + float(si2 % 2) * 0.28) * sc
				var xfs := Transform3D(Basis(Vector3.UP, sa2) * Basis(Vector3.RIGHT, 0.10), Vector3(cos(sa2) * 0.13 * sc, 0.0, sin(sa2) * 0.13 * sc))
				_add_open_vessel(st0, xfs, [-0.03, hsp * 0.30, hsp * 0.72, hsp], [0.035 * sc, 0.085 * sc, 0.145 * sc, 0.175 * sc], [
					Color(0.36, 0.62, 0.20), Color(0.58, 0.78, 0.26), Color(0.82, 0.52, 0.22), Color(0.86, 0.16, 0.20)
				], 10, 0.84)
				# Upright ruby nectar spoon at rim apex
				_add_disc_cluster(st1, xfs * Vector3(0.0, hsp + 0.10 * sc, -0.14 * sc), 0.065 * sc, 0.055 * sc, Color(0.92, 0.12, 0.16), Color(0.62, 0.06, 0.10), 8)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["pitcher_blood"], true)

		"cobralily":
			# Darlingtonia twisted seep tubes swelling into translucent jade domed hood + forked crimson fishtail!
			var n_cb := 2 + st_idx
			for ci2: int in range(n_cb):
				var ca2 := float(ci2) / float(n_cb) * TAU + 0.4
				var hc := (1.05 + float(ci2 % 2) * 0.30) * sc
				var base_c := Vector3(cos(ca2) * 0.14 * sc, -0.03, sin(ca2) * 0.14 * sc)
				var neck_c := base_c + Vector3(cos(ca2) * 0.12 * sc, hc * 0.78, sin(ca2) * 0.12 * sc)
				var hood_c := neck_c + Vector3(cos(ca2) * 0.14 * sc, hc * 0.16, sin(ca2) * 0.14 * sc)
				_add_tube(st0, [base_c, (base_c + neck_c) * 0.5, neck_c, hood_c], [0.035 * sc, 0.065 * sc, 0.135 * sc, 0.195 * sc], [
					Color(0.28, 0.56, 0.20), Color(0.46, 0.78, 0.28), Color(0.76, 0.96, 0.58), Color(0.88, 1.0, 0.72)
				], 10)
				# Forked crimson fishtail fangs hanging from downward mouth
				var mouth_c := hood_c + Vector3(cos(ca2) * 0.14 * sc, -0.10 * sc, sin(ca2) * 0.14 * sc)
				_add_ribbed_blade(st1, mouth_c, ca2 - 0.32, 0.95, 0.28 * sc, 0.055 * sc, 0.04 * sc, Color(0.86, 0.14, 0.18), Color(0.98, 0.26, 0.22), 3)
				_add_ribbed_blade(st1, mouth_c, ca2 + 0.32, 0.95, 0.28 * sc, 0.055 * sc, 0.04 * sc, Color(0.86, 0.14, 0.18), Color(0.98, 0.26, 0.22), 3)
			return _commit_pair(st0, mats["pitcher_cobra"], st1, mats["pitcher_blood"], true)

		"bloodtrumpet":
			# Glossy deep-crimson flared trumpet clumps with ivory throat & rolled peristome collar
			var n_bt := 2 + (st_idx + 1) / 2
			for bi4: int in range(n_bt):
				var ba4 := float(bi4) / float(n_bt) * TAU + 0.25
				var hb4 := (0.92 + float(bi4 % 2) * 0.26) * sc
				var xfb := Transform3D(Basis(Vector3.UP, ba4) * Basis(Vector3.RIGHT, 0.12), Vector3(cos(ba4) * 0.14 * sc, 0.0, sin(ba4) * 0.14 * sc))
				_add_open_vessel(st0, xfb, [-0.03, hb4 * 0.36, hb4 * 0.76, hb4], [0.04 * sc, 0.085 * sc, 0.16 * sc, 0.26 * sc], [
					Color(0.32, 0.04, 0.06), Color(0.68, 0.08, 0.12), Color(0.92, 0.14, 0.18), Color(0.98, 0.88, 0.78)
				], 12)
			return _commit_pair(st0, mats["pitcher_blood"], st1, mats["pitcher_blood"], false)

		"bloodbulb":
			# Sticky moor Blood-Bulbs: dark wiry stalks crowned by crimson mucilage spheres & glistening dew globes
			var n_bb := 2 + st_idx
			for bi5: int in range(n_bb):
				var ba5 := float(bi5) / float(n_bb) * TAU + 0.5
				var hbb := (1.05 + float(bi5 % 3) * 0.24) * sc
				var tip_b := Vector3(cos(ba5) * (0.12 + float(bi5 % 2) * 0.10) * sc, hbb, sin(ba5) * (0.12 + float(bi5 % 2) * 0.10) * sc)
				_add_tube(st0, [Vector3(0.0, -0.04, 0.0), tip_b * 0.5 + Vector3(0.0, 0.15 * sc, 0.0), tip_b], [0.024 * sc, 0.016 * sc, 0.012 * sc], [Color.WHITE, Color.WHITE, Color.WHITE], 5)
				_add_disc_cluster(st1, tip_b, 0.11 * sc, 0.11 * sc, Color(0.96, 0.14, 0.22), Color(0.58, 0.05, 0.10), 9)
			return _commit_pair(st0, mats["bark_dark"], st1, mats["pitcher_blood"], true)

		"frosttank":
			# Thick-walled insulated cryo-urn cluster (`hoar` & `silkhead`) with cracked cyan ice-crust plug inside mouth!
			var n_ft := 1 + (st_idx + 1) / 2
			for fi3: int in range(n_ft):
				var fa3 := float(fi3) / float(n_ft) * TAU + 0.2
				var hft := (0.88 + float(fi3 % 2) * 0.22) * sc
				var rft := 0.30 * sc
				var xff := Transform3D(Basis(Vector3.UP, fa3), Vector3(cos(fa3) * 0.16 * sc * float(mini(1, fi3)), 0.0, sin(fa3) * 0.16 * sc * float(mini(1, fi3))))
				_add_open_vessel(st0, xff, [-0.04, hft * 0.25, hft * 0.68, hft], [rft * 0.85, rft * 1.12, rft * 0.98, rft * 0.86], [
					Color(0.46, 0.56, 0.54), Color(0.68, 0.80, 0.78), Color(0.82, 0.92, 0.90), Color(0.92, 0.98, 0.98)
				], 12)
				# Refractive night-frozen ice crust disc seated 10 cm below the rim
				_add_disc_cluster(st1, xff * Vector3(0.0, hft * 0.86, 0.0), rft * 0.80, 0.03 * sc, Color.WHITE, Color.WHITE, 10)
			return _commit_pair(st0, mats["frost_urn"], st1, mats["ice_crust"], true)

		"butterwort":
			# Succulent yellow-lime Pinguicula rosette + delicate nodding violet flower scapes
			var n_lf := 6 + st_idx * 2
			for li2: int in range(n_lf):
				var la2 := float(li2) / float(n_lf) * TAU + float(li2 % 2) * 0.18
				_add_ribbed_blade(st0, Vector3(0.0, 0.02 * sc, 0.0), la2, -0.12, 0.24 * sc, 0.11 * sc, -0.03 * sc, Color(0.56, 0.82, 0.28), Color(0.86, 0.98, 0.54), 4)
			if st_idx >= 2:
				var fl_top := Vector3(0.04 * sc, 0.36 * sc, 0.02 * sc)
				_add_tube(st0, [Vector3.ZERO, fl_top], [0.012 * sc, 0.008 * sc], [Color(0.45, 0.70, 0.26), Color(0.62, 0.42, 0.84)], 5)
				_add_disc_cluster(st1, fl_top, 0.045 * sc, 0.03 * sc, Color(0.76, 0.48, 0.98), Color(0.96, 0.92, 1.0), 7)
			return _commit_pair(st0, mats["butterwort_leaf"], st1, mats["bonnet_leaf"], st_idx >= 2)

		"yellowtube":
			# Golden-chartreuse Brocchinia tubular rainwater-tank bromeliad
			var hyt := 1.45 * sc
			_add_open_vessel(st0, Transform3D.IDENTITY, [-0.03, hyt * 0.35, hyt * 0.78, hyt], [0.12 * sc, 0.18 * sc, 0.20 * sc, 0.24 * sc], [
				Color(0.46, 0.56, 0.10), Color(0.78, 0.82, 0.14), Color(0.96, 0.94, 0.22), Color(1.0, 0.98, 0.42)
			], 10)
			for oi: int in range(5 + st_idx):
				var oa := float(oi) / float(5 + st_idx) * TAU
				_add_ribbed_blade(st0, Vector3(0.0, 0.08 * sc, 0.0), oa, -0.45, 0.55 * sc, 0.14 * sc, 0.12 * sc, Color(0.58, 0.66, 0.12), Color(0.98, 0.92, 0.20), 4)
			return _commit_pair(st0, mats["bromeliad_gold"], st1, mats["bromeliad_gold"], false)

		"monkeycup_vine":
			# Climbing/hanging Nepenthes vine carrying 3D pitchers with night-glowing electric-cyan peristome rims!
			var hv := 3.2 * sc
			_add_tube(st0, [
				Vector3(0.0, 0.0, 0.0),
				Vector3(0.14 * sc, -hv * 0.35, 0.10 * sc),
				Vector3(-0.10 * sc, -hv * 0.72, 0.16 * sc),
				Vector3(0.06 * sc, -hv, 0.08 * sc),
			], [0.035 * sc, 0.028 * sc, 0.022 * sc, 0.015 * sc], [Color(0.32, 0.52, 0.22), Color(0.36, 0.58, 0.24), Color(0.36, 0.58, 0.24), Color(0.42, 0.64, 0.28)], 6)
			var n_cups := 2 + st_idx
			for ci3: int in range(n_cups):
				var u_c := float(ci3 + 1) / float(n_cups + 1)
				var ca3 := float(ci3) * 2.1
				var cp3 := Vector3(cos(ca3) * 0.22 * sc, -hv * u_c, 0.12 * sc + sin(ca3) * 0.18 * sc)
				var cup_h := 0.34 * sc
				var xfc := Transform3D(Basis(Vector3.UP, ca3), cp3 - Vector3(0.0, cup_h, 0.0))
				_add_open_vessel(st0, xfc, [0.0, cup_h * 0.35, cup_h * 0.82, cup_h], [0.035 * sc, 0.105 * sc, 0.088 * sc, 0.098 * sc], [
					Color(0.46, 0.16, 0.20), Color(0.58, 0.22, 0.24), Color(0.48, 0.66, 0.28), Color(0.68, 0.22, 0.32)
				], 10)
				# Night-bioluminescent cyan peristome collar + lid
				_add_disc_cluster(st1, cp3, 0.11 * sc, 0.028 * sc, Color.WHITE, Color.WHITE, 10)
			return _commit_pair(st0, mats["pitcher_lace"], st1, mats["peristome_cyan_lure"], true)

		_: # "carnmoss_curtain" — Weeping seep sticky dew-curtain (3D hanging beaded mucilage strands!)
			var h_curt := 3.6 * sc
			var strands := 4 + st_idx * 2
			for si3: int in range(strands):
				var sx := lerpf(-0.55, 0.55, float(si3) / float(maxi(1, strands - 1))) * sc
				var sz := sin(float(si3) * 1.9) * 0.12 * sc
				var slen := h_curt * (0.68 + float((si3 * 3) % 4) * 0.11)
				_add_tube(st0, [
					Vector3(sx, 0.0, sz),
					Vector3(sx + 0.04 * sc, -slen * 0.5, sz + 0.05 * sc),
					Vector3(sx - 0.02 * sc, -slen, sz + 0.08 * sc),
				], [0.022 * sc, 0.015 * sc, 0.007 * sc], [Color(0.32, 0.62, 0.26), Color(0.54, 0.84, 0.38), Color(0.84, 0.36, 0.44)], 5)
				for di: int in range(3):
					var dy := -slen * (0.28 + float(di) * 0.30)
					_add_disc_cluster(st1, Vector3(sx, dy, sz + 0.06 * sc), 0.042 * sc, 0.045 * sc, Color.WHITE, Color.WHITE, 7)
			return _commit_pair(st0, mats["pitcher_cobra"], st1, mats["mucilage_dew"], true)
