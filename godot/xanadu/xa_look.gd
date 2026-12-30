extends RefCounted
## THE XANADU SPHERE'S LOOK (openworld/xanadu-sphere/handoffs/01-FLORA-AIR-PLAN.md; the owner, 2026-12-07: "a slightly
## dream-like landscape ... painterly, clear with morning mist; whole xanadu sphere, we may tune it for subregions").
## One sphere-wide look, keyed overrides per subregion (REGIONS): the sky's cover and clouds, the haze, the morning mist, the
## volumetric light, the grade. Oidong (oidong.gd _setup_sky) and Mav's Refuge (main:godot/mavs_refuge.gd _setup_sky and its
## per-frame shafts) are the standards: their settings are taken and pushed one step toward a painting:
##   - air you can see: the far rim goes to a soft blue-gold haze (fogDensity on the preset's top level, which the sky model
##     reads: Esper's "air" key is never read), aerial perspective strong, the dawn's mist on the lake (krator/kair.gd);
##   - light with body: volumetric shafts, their energy rising as the sun falls (Mav's), off below the horizon; soft glow;
##   - a gentle palette: AgX at a softer contrast, a little less saturation, blacks lifted cool and highlights warmed (a
##     per-channel curve, Environment.adjustment_color_correction).
## setup() once after the sky is made, frame() each frame after KratorAir.update.

const KratorLookS := preload("res://krator/look.gd")
const SkyScript := preload("res://krator/sky.gd")
const HeroGrade := preload("res://krator/hero/hero_grade.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")

## THE SPHERE'S LOOK. Every key may be overridden per region (REGIONS[id]): the same keys
const SPHERE := {
	"cover": 0.20,               # fair-weather cumulus over the walls
	"clouds": "volumes",         # raymarched (krator/sky.gd): "layers" on the low tier
	"cumulus": 0.90, "cirrus": 0.62, "bank": 0.20,
	"vol_thin": 420.0, "vol_thick": 1100.0,      # the raymarched cumulus's depth, thin cover to full (sky.json: 600, 2000)
	"vol_storm": 900.0,          # the depth a dark cell adds (sky.json 6500: every darker cell of the map a 7 km tower)
	"cloud_base_over_floor": 1700.0,
	"fog_density": 0.000020,     # 1/m: 20 km keeps about two thirds of the light (Oidong 0.000016, the standard 0.00011; 0.000028 until 2026-12-07: the far woods read paler than the trees)
	"aerial": 0.55,              # the far land takes the sky's colour (Oidong 0.5; 0.72 until 2026-12-07, the owner: the far green lighter than the native trees)
	"mist": 0.85,                # the dawn's mist (kair.gd's k): on the lake and in the valley mouths, gone by mid-morning
	"mist_evening": 0.22,        # its share after noon (kair keys the evening at half the morning: a warm brown band over the basin)
	"vfog_day": 0.00050,         # the volumetric veil by day (Mav's clear 0.00045)
	"vfog_albedo": Color(0.86, 0.87, 0.80),
	"vfog_albedo_low": Color(1.0, 0.88, 0.72),    # toward the low sun (Mav's crepuscular warm, a little paler: brown from altitude)
	"vfog_anisotropy": 0.55,
	"vfog_length": 300.0,        # never past the shadows' reach (Mav's rule: unshadowed froxels glow as a wall)
	"vfog_agl": Vector2(160.0, 700.0),            # the veil fades out as the eye rises from the ground (from 3 km up a 300 m veil is a brown film)
	"shaft_energy": Vector2(0.22, 0.60),          # the sun's volumetric energy at noon, at a low sun
	"shadow_max": 320.0, "shadow_splits": Vector3(0.06, 0.18, 0.44),
	# the sun's atlas: 4096 (2048 a cascade; the first, 19 m, still 1 cm a texel). The high tier's 8192 filled the meadow's
	# leaf shadows past its frame (01-FLORA-AIR-PLAN.md P5, 2026-12-07); --atlas=<n> still sets it
	"shadow_atlas": 4096,
	# the sun's four splits meet at an edge, not blended (the owner, 2026-12-28; about 1.1 ms of GPU at Theodiga, noon);
	# --shadow-blend blends them again
	"shadow_blend": false,
	# the wild plants' own mesh LOD threshold (xa_flora.gd _tile_pool), a coarser step than the land's and the towns' lod_px
	# (the owner, 2026-12-28; about 1.1 ms at Theodiga); --plant-lod-px=<px> sets it, 0 the tier's lod_px as before
	"plant_lod_px": 4.0,
	# the high tier's 3D view drawn at this share of the window and rebuilt by FSR 2 from several frames, without MSAA (the
	# owner, 2026-12-28; 2.4 to 5.7 ms of GPU, 1600x900). 1.0, or --aa=none, draws it whole with MSAA as before; any of --aa=,
	# --scale=, --fsr1, --msaa= (KratorLook) wins
	"fsr2_scale": 0.77,
	"ssao_radius": 2.0, "ssao_intensity": 1.4, "ssao_light_affect": 0.22,
	"glow_intensity": 0.55, "glow_bloom": 0.10, "glow_strength": 1.05, "glow_threshold": 0.85,
	"agx_contrast": 1.08, "tonemap_white": 6.0,
	"saturation": 0.94, "contrast": 0.97, "brightness": 1.02,
	"lift": Color(0.030, 0.036, 0.062),            # the curve's foot per channel: shadows lifted, cool
	"gain": Color(1.0, 0.975, 0.925),              # its head: highlights warmed
	"fog_sun_scatter": 0.12,     # the haze glows round the sun
	"night_fill": Color(0.18, 0.22, 0.36),
}

## THE SUBREGIONS (keyed by the scene's region id): only what differs from SPHERE. Tuned later, one region at a time
const REGIONS := {
	"lake-erehwon": {},
}

## THE LIGHT BY DAY (2026-12-25; the owner: "wanting to get every place up to the quality of the hero slice"). The look above lifts the shade and
## holds the highlights down, and its sun is hardly stronger than its sky: humps, stones and grass had no shape in it. Over the biomes' ground
## (--soils) the day's sun is the stronger one, with the colour the air it crossed leaves it; its shade is the sky's, no longer milky; the far
## land lies in more air; and the hero slice's grade (krator/hero/hero_grade.gd) meters the frame, so that a valley in a mountain's shade and a
## white cliff at noon both keep their drawing. With the sun down, and in an eclipse, it is the look above and nothing else; `day` says how
## far one has gone over to the other. --old-light: the look above at every hour
const DAY := {
	"sun": Vector4(2.6, 1.7, 14.0, 36.0),        # times the shared sky's sun: .x to .z degrees up, .y from .w on
	"warm": 0.90,                # how far its colour goes to what the air leaves of sunlight at that height (sky.gd sunlight)
	"fill": 0.10,                # what lit ground all round throws back into the shade, as a share of the sun's light on the level (BOUNCE)
	"exposure": 1.0,             # times the shared sky's
	"fog": 2.0, "aerial": 0.75, "scatter": 0.12,
	"clouds": Vector2(0.80, 1.15),               # the volumetric clouds: the share of the sky's light that reaches their base, and its gain (the shared sky's: 0.45, 0.9)
	"agx_contrast": 1.0, "saturation": 1.0, "contrast": 1.0, "brightness": 1.0,
	"lift": Color(0.0, 0.0, 0.0), "gain": Color(1.0, 1.0, 1.0),
	# (hero_grade.gd says what each is. `most` is low: this one also goes into houses and caves. `guard` is under a half: at 1 a pale cliff in the
	# sun held a whole valley in the shade before it down to half its light, and `local` has to open that shade by itself)
	"grade": {"exposure": 0.95, "key": 0.21, "adapt": 0.62, "most": 2.8, "guard": 0.4, "burn": 0.25, "burn_open": 1.4, "local": 0.18, "contrast": 1.20, "toe": 0.12, "vignette": 0.10,
		"grain": 0.010, "balance": Vector4(0.0, 0.1, 0.5, 1.02)},
}
## the same where there is no grade: the low tier, and a renderer without compositor effects
const DAY_PLAIN := {
	"sun": Vector4(2.0, 1.45, 14.0, 36.0),
	"warm": 0.75,
	"fill": 0.10, "exposure": 0.80,
	"fog": 1.6, "aerial": 0.70, "scatter": 0.12,
	"clouds": Vector2(0.80, 1.15),
	"agx_contrast": 1.14, "saturation": 1.0, "contrast": 1.0, "brightness": 1.0,
	"lift": Color(0.006, 0.008, 0.014), "gain": Color(1.0, 0.985, 0.955),
}
const LUM := Vector3(0.2126, 0.7152, 0.0722)
## what straw, turf and soil in the sun make of its light (hero_light.gd has the hero slice's shade lit by the same). With the blue sky alone in it the
## shade of a hill was an emerald, and near black
const BOUNCE := Vector3(1.20, 0.96, 0.66)
## how bright a meadow in the sun stands after exposure, in every place and at every hour the meter's reach allows. Left to the meter alone the same turf under
## the same sun came out twice as bright beneath dark trees as in the open, and pale as mint
const MEADOW := 0.235
const DAWN := Vector2(-1.0, 7.0)                 # the sun's height, degrees, between which the one passes into the other

var spec: Dictionary = {}
var region_id := ""
var light: Dictionary = {}       # DAY or DAY_PLAIN; {} the look above at every hour
var day := 0.0                   # how much of it there is now, 0 to 1
var grade: CompositorEffect = null
var _was := {}                   # the environment's own settings, as the look above left them
var _feet: Gradient = null       # its curve, and the day's
var _day_feet: Gradient = null
var _curve: ImageTexture = null
var _curve_at := -1.0
var _ramp: Texture = null        # the lift and gain ramp, kept so it can go back when an hour band has no LUT
var _lut_band := ""


static func for_region(id: String) -> Dictionary:
	var s := SPHERE.duplicate(true)
	var o: Dictionary = REGIONS.get(id, {})
	for k: String in o.keys():
		s[k] = o[k]
	return s


## the wild plants' lod_bias on a tier whose meshes step at `lod_px`: plant_lod_px on screen, never finer than the tier's own
static func plant_lod_bias(id: String, lod_px: float) -> float:
	var px := float(for_region(id)["plant_lod_px"])
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--plant-lod-px="):
			px = float(a.get_slice("=", 1))
	return lod_px / maxf(px, lod_px) if lod_px > 0.0 else 1.0


## whether FSR 2 is this look's own: the high tier alone, unless the command line chose its own scale or edges
static func fsr2_auto(s: Dictionary, look: Dictionary, args: PackedStringArray) -> bool:
	for a: String in args:
		if a == "--fsr1" or a.begins_with("--aa=") or a.begins_with("--aa-mode=") or a.begins_with("--scale=") or a.begins_with("--msaa="):
			return false
	return str(look.get("tier", "")) == "high" and float(s["fsr2_scale"]) < 1.0


## whether FSR 2 draws it: not where the player's saved settings choose the edges or the scale (KratorLook.apply_settings)
static func use_fsr2(s: Dictionary, look: Dictionary, args: PackedStringArray) -> bool:
	return fsr2_auto(s, look, args) and not bool(look.get("player_view", false))


## the per-channel curve: each channel's foot lifted to `lift`, its head to `gain`, a gentle S between
static func grade_curve(lift: Color, gain: Color) -> GradientTexture1D:
	var t := GradientTexture1D.new()
	t.gradient = _curve_of(lift, gain)
	t.width = 256
	t.use_hdr = false
	return t


static func _curve_of(lift: Color, gain: Color) -> Gradient:
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC
	g.set_color(0, lift)
	g.set_offset(0, 0.0)
	g.set_color(1, gain)
	g.set_offset(1, 1.0)
	g.add_point(0.5, Color(0.5 * (lift.r + gain.r) + 0.012, 0.5 * (lift.g + gain.g) + 0.010, 0.5 * (lift.b + gain.b) + 0.004))
	return g


## after the sky is made (sky.gd, before its first frame): the preset, the clouds, the look tier and the environment.
## `look` is the scene's KratorLook spec (from_args): its tier is kept, the sphere's mist, aerial and vfog written into it.
## Returns the spec the scene keeps (`look`)
func setup(sky: Node, look: Dictionary, vp: Viewport, p_region_id := "", floor_y := -520.0, cloud_quality := "") -> Dictionary:
	region_id = p_region_id
	spec = for_region(region_id)
	sky.set("cover", float(spec["cover"]))
	# --cover=<0..1>: the sky's own cover in place of the region's (an overcast sky with no rain, for the clouds' shots)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--cover="):
			sky.set("cover", clampf(float(a.get_slice("=", 1)), 0.0, 1.0))
	var low_tier := str(look.get("tier", "")) == "low"
	sky.set("cloud_quality", cloud_quality if cloud_quality != "" else ("layers" if low_tier else str(spec["clouds"])))
	var P: Variant = sky.get("preset")
	if P is Dictionary:
		(P as Dictionary)["fogDensity"] = float(spec["fog_density"])
		if (P as Dictionary).get("clouds") is Dictionary:
			var C: Dictionary = (P as Dictionary)["clouds"]
			C["cumulus"] = float(spec["cumulus"])
			C["cirrus"] = float(spec["cirrus"])
			C["bank"] = float(spec["bank"])
			C["height"] = maxf(1600.0, floor_y + float(spec["cloud_base_over_floor"]))
			C["cirrusHeight"] = maxf(9000.0, floor_y + 9500.0)
	var M: Variant = sky.get("model")
	if M != null and (M.get("volclouds") as Dictionary).size() > 0:
		var VC: Dictionary = M.get("volclouds")
		VC["thin"] = float(spec["vol_thin"])
		VC["thick"] = float(spec["vol_thick"])
		VC["storm"] = float(spec["vol_storm"])
	sky.call("_constants")
	sky.call("_update")
	# the clouds' shadows on the ground, the plants and the towns (lib/klight; SHADER-PARITY.md row 1; the HTML pages'
	# ATMOS.cloudShade): on in the open world, --no-cloud-shade off (the before of a shot)
	# KratorLook.apply writes k_cloud_shade_on from the spec (below): on here in every tier, the low one too, as it was
	look["cloud_shade"] = not OS.get_cmdline_user_args().has("--no-cloud-shade")
	RenderingServer.global_shader_parameter_set("k_cloud_shade_on", 1.0 if bool(look["cloud_shade"]) else 0.0)   # (a scene with no env or sun skips apply)
	RenderingServer.global_shader_parameter_set("k_gao_on", 0.0 if OS.get_cmdline_user_args().has("--no-ground-ao") else 1.0)   # bark's trunk-foot contact shade
	var mist_set := false
	for a: String in OS.get_cmdline_user_args():
		mist_set = mist_set or a.begins_with("--mist=") or a == "--no-mist"
	if not mist_set:
		look["mist"] = float(spec["mist"])
	look["aerial"] = float(spec["aerial"])
	look["vfog_density"] = float(spec["vfog_day"])
	look["vfog_length"] = minf(float(spec["vfog_length"]), float(spec["shadow_max"]))
	look["vfog_anisotropy"] = float(spec["vfog_anisotropy"])
	look["agx_contrast"] = float(spec["agx_contrast"])
	if not low_tier:
		look["glow"] = true
		look["glow_intensity"] = float(spec["glow_intensity"])
		look["glow_bloom"] = float(spec["glow_bloom"])
		look["glow_threshold"] = float(spec["glow_threshold"])
		var shadow_set := false   # --shadow=<m> (KratorLook) wins over the region's reach, as --atlas does below
		for a: String in OS.get_cmdline_user_args():
			shadow_set = shadow_set or a.begins_with("--shadow=")
		if not shadow_set:
			look["shadow_max"] = float(spec["shadow_max"])
		look["shadow_blend"] = bool(spec["shadow_blend"]) or OS.get_cmdline_user_args().has("--shadow-blend")
		var sp: Vector3 = spec["shadow_splits"]
		look["shadow_splits"] = [sp.x, sp.y, sp.z]
		var atlas_set := false
		for a: String in OS.get_cmdline_user_args():
			atlas_set = atlas_set or a.begins_with("--atlas=")
		if not atlas_set:
			look["shadow_atlas"] = mini(int(look.get("shadow_atlas", 4096)), int(spec["shadow_atlas"]))
	# MSAA 2x in the open world (the owner, 2026-12-14, on the trial's shots: 4x cost the city block about 5 ms of GPU for a
	# little less stepping on roof edges and rails); --msaa=<n> (KratorLook) wins
	var msaa_set := false
	for a: String in OS.get_cmdline_user_args():
		msaa_set = msaa_set or a.begins_with("--msaa=")
	if not msaa_set:
		look["msaa"] = mini(int(look.get("msaa", 4)), 2)
	var fsr2 := use_fsr2(spec, look, OS.get_cmdline_user_args())
	# (aa_mode, not aa and msaa: MSAA is off under it, and is there again when the player asks for it in the settings menu, where
	# host_auto is what "auto" stands for here)
	if fsr2_auto(spec, look, OS.get_cmdline_user_args()):
		look["host_auto"] = {"aa_mode": "fsr2", "scale": float(spec["fsr2_scale"])}
	if fsr2:
		look.merge(look["host_auto"], true)
	var env: Environment = sky.get("env")
	var sun: DirectionalLight3D = sky.get("sun")
	if env != null and sun != null:
		KratorLookS.apply(look, env, sun, vp)
		KratorLookS.apply_sky(look, sky)
		if fsr2 and vp != null:   # the threshold counts drawn pixels: held at lod_px of the window's, so the meshes step where they did
			vp.mesh_lod_threshold = float(look["lod_px"]) * float(look["scale"])
	if env != null:
		env.fog_aerial_perspective = float(spec["aerial"])
		env.fog_sun_scatter = float(spec["fog_sun_scatter"])
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = float(spec["tonemap_white"])
		env.ssao_radius = float(spec["ssao_radius"])
		env.ssao_intensity = float(spec["ssao_intensity"])
		env.ssao_light_affect = float(spec["ssao_light_affect"])
		env.glow_hdr_luminance_cap = 5.5          # pitfalls 14: no NaN fireflies
		env.glow_strength = float(spec["glow_strength"])
		env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
		env.volumetric_fog_albedo = spec["vfog_albedo"]
		env.volumetric_fog_ambient_inject = 0.0
		env.volumetric_fog_sky_affect = 0.0
		env.volumetric_fog_temporal_reprojection_enabled = true
		env.volumetric_fog_temporal_reprojection_amount = 0.88
		env.adjustment_enabled = true
		env.adjustment_saturation = float(spec["saturation"])
		env.adjustment_contrast = float(spec["contrast"])
		env.adjustment_brightness = float(spec["brightness"])
		_ramp = grade_curve(spec["lift"], spec["gain"])
		env.adjustment_color_correction = _ramp
		_lut_band = ""
		_grade_lut(env, float(sky.get("hour")) if sky.get("hour") != null else 12.0)
		_light_up(sky, env, low_tier)
	return look


## whether the day has its own light here
static func lit() -> bool:
	return BiomeSoils.wanted() and not OS.get_cmdline_user_args().has("--old-light")


func _light_up(sky: Node, env: Environment, low_tier: bool) -> void:
	if not lit():
		return
	var we: WorldEnvironment = null
	for c in sky.get_children():
		if c is WorldEnvironment:
			we = c
	var can := not low_tier and we != null and DisplayServer.get_name() != "headless" and RenderingServer.get_current_rendering_method() == "forward_plus"
	# (a renderer that has no passes of our own gets the light that does without the grade. Headless nothing is drawn: there it is what would be)
	light = (DAY if can or (not low_tier and DisplayServer.get_name() == "headless") else DAY_PLAIN).duplicate(true)
	if can:
		grade = HeroGrade.attach(we)
		grade.enabled = false
		for k: String in light["grade"]:
			grade.set(k, light["grade"][k])
	_was = {"aerial": env.fog_aerial_perspective, "agx_contrast": env.tonemap_agx_contrast, "saturation": env.adjustment_saturation,
		"contrast": env.adjustment_contrast, "brightness": env.adjustment_brightness, "curve": env.adjustment_color_correction}
	_feet = _curve_of(spec["lift"], spec["gain"])
	_day_feet = _curve_of(light["lift"], light["gain"])
	sky.set("dress", _dress)
	sky.call("_update")


## for the grade (hero_grade.gd lit_at, lit_most): the least light, before exposure, that counts as standing in the sun, and how far up the meter may go
## where what one looks at does. sun: the sunlight's own strength; alt: its height, degrees; g: the grade's numbers
static func in_the_sun(sun: float, alt: float, g: Dictionary) -> Vector2:
	# (what a meadow in this sun gives back: its ground the less the lower the sun, its blades, which stand every way, as much at any hour)
	var meadow := maxf(0.14 * sun * (0.3 + 0.4 * maxf(sin(deg_to_rad(alt)), 0.0)), 1.0e-5)
	# (half of it counts: along its face and against the sun ground gives back some three quarters of it, in the shade a sixth. es_ground.gdshader's light())
	return Vector2(0.5 * meadow, 1.0 + (MEADOW / meadow / float(g["exposure"]) - 1.0) / float(g["adapt"]))


## at the end of each of the sky's updates, which have set the sun, the air and the exposure anew: the day's own light over them
func _dress(sky: Node) -> void:
	var env: Environment = sky.get("env")
	var sun: DirectionalLight3D = sky.get("sun")
	var s: Dictionary = sky.get("state")
	var alt := float(s["sunAlt"])
	var was_day := day
	day = smoothstep(DAWN.x, DAWN.y, alt) * (1.0 - clampf(float(s["eclipse"]), 0.0, 1.0))
	if grade != null:
		grade.enabled = day > 0.0
		grade.set("amount", day)
	if day <= 0.0:
		if was_day > 0.0:
			env.fog_aerial_perspective = _was["aerial"]
			env.tonemap_agx_contrast = _was["agx_contrast"]
			env.adjustment_saturation = _was["saturation"]
			env.adjustment_contrast = _was["contrast"]
			env.adjustment_brightness = _was["brightness"]
			env.adjustment_color_correction = _was["curve"]
		return
	var k: Vector4 = light["sun"]
	var c := sun.light_color.srgb_to_linear()
	var v := Vector3(c.r, c.g, c.b)
	var w := v.lerp(SkyScript.sunlight(alt), float(light["warm"]) * day)
	w *= v.dot(LUM) / maxf(w.dot(LUM), 1.0e-3)
	var top := maxf(w.x, maxf(w.y, w.z))
	if top > 1.0e-4:
		w /= top
		sun.light_color = Color(w.x, w.y, w.z).linear_to_srgb()
		sun.light_energy *= top * lerpf(1.0, lerpf(k.x, k.y, smoothstep(k.z, k.w, alt)), day)
	if grade != null:
		var q := in_the_sun(sun.light_energy * w.dot(LUM), alt, light["grade"])
		grade.set("lit_at", q.x)
		grade.set("lit_most", q.y)
	# (the ambient light is the sky's by most, ambient_light_sky_contribution of it, and the rest is this plain colour: the ground's own goes in there)
	var back := float(light["fill"]) * day * sun.light_energy * maxf(sin(deg_to_rad(alt)), 0.0) / maxf(1.0 - env.ambient_light_sky_contribution, 0.05)
	if back > 0.0:
		var p := env.ambient_light_color.srgb_to_linear()
		var f := Vector3(p.r, p.g, p.b) * env.ambient_light_energy + w * BOUNCE * back
		var most := maxf(f.x, maxf(f.y, f.z))
		env.ambient_light_color = Color(f.x / most, f.y / most, f.z / most).linear_to_srgb()
		env.ambient_light_energy = most
	env.tonemap_exposure *= lerpf(1.0, float(light["exposure"]), day)
	env.fog_density *= lerpf(1.0, float(light["fog"]), day)
	env.fog_sun_scatter = lerpf(env.fog_sun_scatter, float(light["scatter"]), day)
	env.fog_aerial_perspective = lerpf(_was["aerial"], light["aerial"], day)
	_clouds(sky)
	env.tonemap_agx_contrast = lerpf(_was["agx_contrast"], light["agx_contrast"], day)
	env.adjustment_saturation = lerpf(_was["saturation"], light["saturation"], day)
	env.adjustment_contrast = lerpf(_was["contrast"], light["contrast"], day)
	env.adjustment_brightness = lerpf(_was["brightness"], light["brightness"], day)
	if _was["curve"] != _ramp:
		return      # (the region's LUT holds the slot: _grade_lut)
	if absf(day - _curve_at) > 0.02 or (day == 1.0 and _curve_at != 1.0) or env.adjustment_color_correction != _curve:
		_curve_at = day
		var px := PackedByteArray()
		px.resize(1024)
		for i in 256:
			var q := _feet.sample(i / 255.0).lerp(_day_feet.sample(i / 255.0), day)
			px.encode_u32(4 * i, q.to_abgr32())
		var img := Image.create_from_data(256, 1, false, Image.FORMAT_RGBA8, px)
		# (a picture, not a GradientTexture1D: that one fills itself a frame late, and until then the whole frame is drawn in false colours)
		if _curve == null:
			_curve = ImageTexture.create_from_image(img)
		else:
			_curve.update(img)
		env.adjustment_color_correction = _curve


## A fair-weather cloud's underside is lit through the cloud and from the bright land below it. The shared sky gives it less than half of the blue sky's light and
## nothing else, and beside this day's bright sky that was a slab of slate. Under rain clouds stay as dark as the shared sky has them
func _clouds(sky: Node) -> void:
	var mat: ShaderMaterial = sky.get("mat")
	if mat == null or str(sky.get("cloud_quality")) != "volumes":
		return
	var p: Variant = mat.get_shader_parameter("uVolP")
	var c: Variant = mat.get_shader_parameter("uVolC")
	if not (p is Vector4 and c is Vector4):
		return
	var w: Dictionary = sky.get("weather")
	var fair := day * (1.0 - clampf(maxf(float(w.get("grey", 0.0)), float(w.get("wet", 0.0))), 0.0, 1.0))
	var to: Vector2 = light["clouds"]
	p.z = lerpf(p.z, to.x, fair)
	c.y = lerpf(c.y, to.y, fair)
	mat.set_shader_parameter("uVolP", p)
	mat.set_shader_parameter("uVolC", c)


## THE REGION'S 3D LUT (KratorLook.lut_for: res://luts/<region>_<band>.png and its fallbacks). Where a file exists for
## the region and the hour's band it takes the place of the lift and gain ramp (one slot, see KratorLook's note on
## precedence), and of the day's own curve over it (_dress); where none does, those stay. Checked when the band changes, not every frame
func _grade_lut(env: Environment, hour: float) -> void:
	var band := KratorLookS.hour_band(hour)
	if band == _lut_band:
		return
	_lut_band = band
	var L: Dictionary = KratorLookS.lut_for(region_id, hour)
	var to: Texture = _ramp if bool(L["neutral"]) else L["tex"]
	if _was.has("curve"):
		_was["curve"] = to
	env.adjustment_color_correction = _curve if to == _ramp and day > 0.0 and _curve != null else to


## each frame, after KratorAir.update (which sets the veil's density by the mist and the rain): the shafts' energy by the
## sun's height (Mav's crepuscular rule), the veil warmed toward a low sun and off below the horizon (night froxels glow as
## cut-outs), the haze's glow round the sun gone at night, a cool fill at night
func frame(sky: Node, agl := 0.0) -> void:
	var env: Environment = sky.get("env")
	var sun: DirectionalLight3D = sky.get("sun")
	if env == null or sun == null or spec.is_empty():
		return
	# toward the sun: sky.gd aims the light down -sunDir (look_at), so its +z is the sun's way. Until 2026-12-22 this read
	# -z, the light's travel, so the sun's height was negative by day: the veil and the shafts off all day, a noon "low sun"
	var sd: Vector3 = sun.global_transform.basis.z
	var sa := asin(clampf(sd.y, -1.0, 1.0))
	var night_k := clampf((0.10 - sa) / 0.22, 0.0, 1.0)
	var day_k := smoothstep(0.01, 0.14, sa)
	var crep_k := clampf(1.0 - smoothstep(0.10, 0.56, maxf(0.0, sa)), 0.0, 1.0)
	var se: Vector2 = spec["shaft_energy"]
	sun.light_volumetric_fog_energy = lerpf(se.x, se.y, crep_k) * day_k
	var va: Vector2 = spec["vfog_agl"]
	# KratorAir sets the veil's amount only while it is on, and this turns it off at night: wake it when the look wanted it,
	# at the day's base (KratorAir's own amount from the next frame), or it stays off from the first night on
	if _vfog_want < 0:
		_vfog_want = 1 if env.volumetric_fog_enabled else 0
	if _vfog_want == 1 and not env.volumetric_fog_enabled:
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = float(spec["vfog_day"])
	env.volumetric_fog_density = env.volumetric_fog_density * day_k * (1.0 - smoothstep(va.x, va.y, agl))
	env.volumetric_fog_enabled = env.volumetric_fog_enabled and env.volumetric_fog_density > 0.00002
	env.volumetric_fog_albedo = (spec["vfog_albedo"] as Color).lerp(spec["vfog_albedo_low"], crep_k * 0.62)
	env.fog_sun_scatter = float(spec["fog_sun_scatter"]) * (1.0 - night_k)
	_shafts(sky, env, agl, crep_k)
	if _ramp != null and sky.get("hour") != null:
		_grade_lut(env, float(sky.get("hour")))


## THE SHAFTS (Sierra Water's aerial.js, MIT; ADDON-EVAL-SIERRA-WATER.md S3, 2026-12-22). Sierra draws its shafts between
## the pines with a forward phase of sharp lobes (pow 5, 27, 98) and air that thickens near the ground. Godot's froxels already
## shadow the fog, so two settings do it here:
##   - the veil's anisotropy rises from the region's (0.55) toward 0.8 as the sun falls (crep_k): a sharper forward lobe,
##     still shadowed;
##   - the air near the ground: a world-wide FogVolume (shaders/air_ground_fog.gdshader) with Sierra's two-scale height
##     profile over the ground under the eye, scaled from the veil's own density (Sierra: 0.29 + 0.74 x the droplets, so at
##     the ground 1.6x and 0.9x the veil's density more, in its 11 m and 1.8 m layers).
## --no-shafts: neither (the veil as it was)
var _vfog_want := -1   # whether the look turned the veil on (read at the first frame; -1 not yet)
var _ground_fog: FogVolume
var _ground_fog_mat: ShaderMaterial
var _shafts_off := OS.get_cmdline_user_args().has("--no-shafts")
const GROUND_FOG := preload("res://shaders/air_ground_fog.gdshader")


func _shafts(sky: Node, env: Environment, agl: float, crep_k: float) -> void:
	if _shafts_off:
		return
	env.volumetric_fog_anisotropy = lerpf(float(spec["vfog_anisotropy"]), 0.8, crep_k)
	var cam := sky.get_viewport().get_camera_3d() if sky.is_inside_tree() else null
	if cam == null:
		return
	if _ground_fog == null:
		_ground_fog = FogVolume.new()
		_ground_fog.name = "GroundFog"
		_ground_fog.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD
		_ground_fog_mat = ShaderMaterial.new()
		_ground_fog_mat.shader = GROUND_FOG
		_ground_fog.material = _ground_fog_mat
		sky.add_child(_ground_fog)
	var d := env.volumetric_fog_density if env.volumetric_fog_enabled else 0.0
	_ground_fog.visible = d > 0.0
	_ground_fog_mat.set_shader_parameter("dens_a", d * 0.74 * 0.64 / 0.29)
	_ground_fog_mat.set_shader_parameter("dens_b", d * 0.74 * 0.36 / 0.29)
	_ground_fog_mat.set_shader_parameter("floor_y", cam.global_position.y - agl)
	_ground_fog_mat.set_shader_parameter("tint", env.volumetric_fog_albedo)


## the mist's k at an hour: the morning's whole, the evening's share (an explicit --mist= or --no-mist keeps the scene's own)
func mist_at(hour: float, base: float) -> float:
	if spec.is_empty():
		return base
	return base * (1.0 if hour < 12.0 else float(spec["mist_evening"]))
