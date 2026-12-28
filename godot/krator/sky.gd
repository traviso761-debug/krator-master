# Krator's shared sky on a Godot world (core/atmos/SKY-PLAN.md): the twin of core/atmos/host/89-atmos-h-skyhost.js.
# Builds the WorldEnvironment's Sky from shaders/sky.gdshader, and each frame sets its uniforms from the sky model
# (sky_model.gd: the sun, the giant and its libration, the ring, six moons, the stars' sphere, the colour script) and
# drives the sun and giantshine DirectionalLight3Ds, the fog and the exposure from the same keys.
#   var sky = load("res://krator/sky.gd").new(); sky.site_px = Vector2(446, 690); add_child(sky)
# The noise volume is godot/data/sky/noise64.bin and the moon maps core/materials/library/sky.moon.*, both made by the
# JavaScript side (godot/tools/atmos_sky.js, the library); the clock is hour and day here until WorldClock drives it.
extends Node3D

const MOONS := ["companion", "week", "thirteen", "day", "two-day", "four-day"]   # the model's moon order
const SKY_FULL := preload("res://shaders/sky.gdshader")
const SKY_HALF := preload("res://shaders/sky_half.gdshader")
const SCREEN_CLOUDS := preload("res://krator/sky_screen_clouds.gd")

@export var site_px := Vector2(446, 690)       # the scale model's pixel (Voth, the reference site)
@export var hour := 6.0                        # game start: sunrise
@export var day := 0.0                         # days since game start
@export var running := false
## real seconds a game day at 1x: one game day for every scene, clock.day_real_min real minutes at 1x (the Sim master's ruling, 2026-12-04; KGamePace reads it). It was 4320 (a 72-minute day, core/clock)
@export var day_seconds: float = KGamePace.DAY_REAL_MIN * 60.0
@export var pressure := -1.0                   # atm; < 0 takes the preset's
@export var cover := -1.0                      # cloud cover 0..1; < 0 takes the preset's
@export var weather := {}                      # {cover, grey, fog}
@export var cloud_quality := "layers"           # "off", "layers" (the flat cumulus) or "volumes" (W6: the raymarched clouds)
@export var cloud_base := -1.0                 # m: the clouds' base (the preset's clouds.height); < 0 takes the preset's
## the volumes in screen space (krator/sky_screen_clouds.gd: a history for the sky's march, and the clouds in front of the
## scene); made in _ready where something renders, and drawing only while cloud_quality is "volumes"
@export var screen_clouds := true
## the clouds in front of the scene (the screen clouds' front pass): a host where one flies or where peaks rise into the
## clouds turns it on (Skyroost). Off by default: at Erehwon's city block it cost about 1.4 ms of GPU (12-17) for clouds
## seen only against far high ground; --cloud-front=1 or =0 overrides either way
@export var front_clouds := false
var screen: Node
# Desert storm / karaburan browning (89y-host-storm.js, driven by KratorAtmosFx; 0 leaves the sky untouched)
@export var ambient_sky_scale := 1.0           # scales the sky's share of the fill light (a scene of roofed rooms takes less)
@export var ambient_tint := Color(0, 0, 0, 0)    # rgb: a fill colour mixed into the hemisphere colour by its alpha (0 = off)
@export var storm_murk := 0.0                  # 0..1: horizon-first dust wall & optical extinction of giant/moons/stars
@export var storm_colour := Color(0.54, 0.39, 0.22)
@export var storm_sun_dim := 1.0               # 1 clear .. 0.22 black storm
# (the light behind --old-crown-light only: since 2026-12-25 a leaf takes the whole sun, by shaders/lib/crown_light.gdshaderinc)
# the share of the sun a KLPLANT leaf takes by day (shaders/realistic_tree.gdshader, atm_leaf_sun). Until 2026-12-23 the
# idle shine light wiped the sun off every leaf and the species' tints were judged so, lit by the sky alone (0 is that look);
# past 0.25 the violet crowns turn pink and the pale ones burn out (tests/lplant/tree_light_shots.gd --sweep)
@export var leaf_sun := 0.12
@export var storm_sky_lit := 1.0               # ceiling brightness in storm/deadheat
# the cloud layers in the sky's half-resolution pass (shaders/sky_half.gdshader; GODOT-LOOK-PLAN.md C9): the light rig's
# low tier sets it (krator/look.gd). The material keeps its uniforms across the swap. The Compatibility renderer has no
# such pass (checked on 4.7.2: the sky comes out wrong), so there the sky stays whole whatever is asked
@export var half_res_clouds := false:
	set(v):
		half_res_clouds = v and RenderingServer.get_current_rendering_method() != "gl_compatibility"
		if mat != null:
			mat.shader = SKY_HALF if half_res_clouds else SKY_FULL
			if aurora:
				KAurora.apply(mat)   # the swap dropped the spliced aurora; its uniforms stay on the material

## the aurora spliced into this sky (krator/fx/aurora.gd; night only): krator/weather_control.gd turns it on in cold and
## frozen climates (KFxSwitch "aurora")
var aurora := false:
	set(v):
		aurora = v
		if mat != null:
			if v:
				KAurora.apply(mat)
			else:
				KAurora.remove(mat)

var model
var preset: Dictionary
var mat: ShaderMaterial
var env: Environment
var sun: DirectionalLight3D
var shine: DirectionalLight3D
var state: Dictionary
var look_now: Dictionary
## called with this node at the end of every update: a region's own light laid over the shared sky's (xanadu/xa_look.gd)
var dress := Callable()
var _t := 0.0


func _ready() -> void:
	model = load("res://krator/sky_model.gd").new()
	preset = model.presets["standard"].duplicate(true)
	mat = ShaderMaterial.new()
	mat.shader = SKY_HALF if half_res_clouds else SKY_FULL
	if aurora:
		KAurora.apply(mat)
	var sky := Sky.new()
	sky.sky_material = mat
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_sky_affect = 0.0   # the sky draws its own horizon haze; Godot's fog would bury it (as stage.gd)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	add_child(sun)
	shine = DirectionalLight3D.new()
	add_child(shine)
	_textures()
	_constants()
	_update()
	if screen_clouds and SCREEN_CLOUDS.supported():
		screen = SCREEN_CLOUDS.new()
		screen.name = "ScreenClouds"
		screen.sky = self
		screen.set("front_on", front_clouds)
		add_child(screen)


# the noise volume and the moon atlas (a 2:1 row a moon, the model's order); the ridge texture (none in the standard preset)
func _textures() -> void:
	var bytes := FileAccess.get_file_as_bytes("res://data/sky/noise64.bin")
	var layers: Array[Image] = []
	for z in 64:
		layers.append(Image.create_from_data(64, 64, false, Image.FORMAT_RGBA8, bytes.slice(z * 64 * 64 * 4, (z + 1) * 64 * 64 * 4)))
	var vol := ImageTexture3D.new()
	vol.create(Image.FORMAT_RGBA8, 64, 64, 64, false, layers)
	mat.set_shader_parameter("uNoise", vol)
	RenderingServer.global_shader_parameter_set("atm_sky_noise", vol)   # the cloud shade on the ground (atmos_cloudshade.gdshaderinc)
	# the volumes' detail (core/atmos's ATMOS.skyDetailVolume(32), shipped as data/sky/detail32.bin by godot/tools/atmos_sky.js)
	var db := FileAccess.get_file_as_bytes("res://data/sky/detail32.bin")
	if db.size() == 32 * 32 * 32 * 4:
		var dl: Array[Image] = []
		for z in 32:
			dl.append(Image.create_from_data(32, 32, false, Image.FORMAT_RGBA8, db.slice(z * 32 * 32 * 4, (z + 1) * 32 * 32 * 4)))
		var dv := ImageTexture3D.new()
		dv.create(Image.FORMAT_RGBA8, 32, 32, 32, false, dl)
		mat.set_shader_parameter("uDetail", dv)
	var W := 512
	var atlas := Image.create(W, W / 2 * MOONS.size(), false, Image.FORMAT_RGB8)
	var ok := true
	for i in MOONS.size():
		var p := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/sky.moon.%s/albedo.jpg" % MOONS[i])
		var im := Image.load_from_file(p)
		if im == null or im.get_width() < 64:   # an LFS pointer, or missing: the procedural surfaces stay
			ok = false
			break
		im.convert(Image.FORMAT_RGB8)
		im.resize(W, W / 2, Image.INTERPOLATE_LANCZOS)
		atlas.blit_rect(im, Rect2i(0, 0, W, W / 2), Vector2i(0, W / 2 * i))
	if ok:
		atlas.flip_y()   # the shader reads rows the way three.js's flipped upload lays them out
		atlas.generate_mipmaps()
		mat.set_shader_parameter("uMoonMaps", ImageTexture.create_from_image(atlas))
	mat.set_shader_parameter("uMoonMapOn", 1.0 if ok else 0.0)
	var rid := Image.create(1024, model.S.get("maxRidges", 4), false, Image.FORMAT_RGBAF)
	mat.set_shader_parameter("uRidgeTex", ImageTexture.create_from_image(rid))
	mat.set_shader_parameter("uRidgeN", 0)


# what does not change with the hour: the bright stars, the giant's colours, the planetary nebula
func _constants() -> void:
	var stars: Array = model.S["stars"]
	var st := PackedVector4Array()
	var sc := PackedVector3Array()
	for s in stars:
		var ra: float = s[0] * model.D
		var dc: float = s[1] * model.D
		st.append(Vector4(cos(dc) * cos(ra), cos(dc) * sin(ra), sin(dc), s[2]))
		sc.append(Vector3(s[3], s[4], s[5]))
	mat.set_shader_parameter("uStar", st)
	mat.set_shader_parameter("uStarC", sc)
	var C: Dictionary = model.S["cluster"]
	mat.set_shader_parameter("uCluster", Vector3(cos(C["dec"] * model.D) * cos(C["ra"] * model.D), cos(C["dec"] * model.D) * sin(C["ra"] * model.D), sin(C["dec"] * model.D)))
	var pn: Array = C["pn"]
	mat.set_shader_parameter("uPN", Vector4(cos(pn[1] * model.D) * cos(pn[0] * model.D), cos(pn[1] * model.D) * sin(pn[0] * model.D), sin(pn[1] * model.D), pn[2] * model.D))
	var G: Dictionary = preset["giant"]
	for k in ["Deep", "Mid", "Pale", "Cloud", "Plank", "Haze", "Teal", "Rim", "Night", "Ring"]:
		mat.set_shader_parameter("uG" + k, _v(G[k.to_lower()]))
	var N: Dictionary = preset["night"]
	mat.set_shader_parameter("uNightK", Vector3(N["stars"], N["nebula"], N["galaxy"]))
	# the landmarks: plumes, ceilings, cloud seas and horizon bands (sky_model.landmarks)
	var LM: Dictionary = model.landmarks(preset.get("landmarks", []))
	mat.set_shader_parameter("uLm", PackedVector4Array(LM["v"]))
	mat.set_shader_parameter("uLmK", LM["kind"])
	mat.set_shader_parameter("uLmN", LM["n"])


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


static func _c(a: Array) -> Color:
	return Color(a[0], a[1], a[2]).srgb_to_linear()


## what is left of white sunlight after the air it has crossed, the strongest channel 1 (linear): molecules, ozone and the little haze of high dry
## land at 680, 550 and 440 nm, along Kasten and Young's path length for a sun `alt` degrees up
static func sunlight(alt: float) -> Vector3:
	var a := maxf(alt, 0.0)
	var m := 1.0 / (sin(deg_to_rad(a)) + 0.50572 * pow(a + 6.07995, -1.6364))
	return Vector3(1.0, exp(-0.075 * m), exp(-0.165 * m))


func _process(dt: float) -> void:
	_t += dt
	if running:
		hour += 24.0 * dt / day_seconds
		while hour >= 24.0:
			hour -= 24.0
			day += 1.0
	_update()


func _update() -> void:
	if model == null or mat == null:
		return
	if pressure >= 0.0:
		preset["air"]["pressure"] = pressure
	if cover >= 0.0:
		preset["clouds"]["cover"] = cover
	if cloud_base >= 0.0:
		preset["clouds"]["height"] = cloud_base
	var site: Dictionary = model.site_at(site_px.x, site_px.y)
	state = model.sky_state(site, hour, day)
	look_now = model.look(preset, state, weather)
	var s := state
	var L := look_now
	var m := mat
	m.set_shader_parameter("uSunDir", s["sunDir"])
	m.set_shader_parameter("uGiantDir", s["giantDir"])
	m.set_shader_parameter("uPole", s["giantAxis"])
	m.set_shader_parameter("uRingN", model.ring_normal(s))
	m.set_shader_parameter("uRingT", s["ringLine"])
	var W: Array = s["eq"]   # the shader's uEq takes the world to the stars' sphere: the transpose of W
	m.set_shader_parameter("uEq", Basis(W[0], W[1], W[2]).transposed())
	var murk := clampf(storm_murk, 0.0, 1.0)
	if murk <= 0.0001:
		for k in [["uZen", "zen"], ["uHor", "hor"], ["uSunHor", "sunHor"], ["uSunC", "sunC"], ["uShineC", "shineC"], ["uFogC", "fogC"]]:
			m.set_shader_parameter(k[0], _v(L[k[1]]))
		m.set_shader_parameter("uExt", _v(L["ext"]))
		m.set_shader_parameter("uSunI", L["sunI"])
		m.set_shader_parameter("uHazeFloor", L["hazeFloor"])
		m.set_shader_parameter("uFogD", L["fogD"])
		m.set_shader_parameter("uDustMurk", Vector4.ZERO)
	else:
		# Port of biomes/catch/src/89y-host-storm.js: horizon walls go brown first, airmass extinction swallows giant & moons
		var dc := Vector3(storm_colour.r, storm_colour.g, storm_colour.b)
		var dc_zen := dc * 0.78
		var lit_k := maxf(storm_sky_lit, 0.62)
		var zen_v := _v(L["zen"]).lerp(dc_zen, murk * 0.85) * lit_k
		var hor_v := _v(L["hor"]).lerp(dc, minf(1.0, murk * 1.55)) * lit_k
		var shor_v := _v(L["sunHor"]).lerp(dc * 1.08, minf(1.0, murk * 1.35)) * lit_k
		var fog_v := _v(L["fogC"]).lerp(dc, minf(1.0, murk * 1.55)) * lit_k
		m.set_shader_parameter("uZen", zen_v)
		m.set_shader_parameter("uHor", hor_v)
		m.set_shader_parameter("uSunHor", shor_v)
		m.set_shader_parameter("uSunC", _v(L["sunC"]).lerp(dc * 1.35, murk * 0.45))
		m.set_shader_parameter("uShineC", _v(L["shineC"]))
		m.set_shader_parameter("uFogC", fog_v)
		m.set_shader_parameter("uExt", _v(L["ext"]) * (1.0 + 18.0 * murk * murk + 4.0 * murk))
		m.set_shader_parameter("uSunI", float(L["sunI"]) * clampf(storm_sun_dim, 0.12, 1.5))
		m.set_shader_parameter("uHazeFloor", lerpf(float(L["hazeFloor"]), 0.96, murk))
		m.set_shader_parameter("uFogD", float(L["fogD"]) * (1.0 + 36.0 * murk))
		var aureole := sin(murk * PI * 0.82) * clampf(float(L["sunI"]), 0.0, 1.2)
		m.set_shader_parameter("uDustMurk", Vector4(murk, aureole, 1.0, lit_k))
		m.set_shader_parameter("uDustCol", dc)
	m.set_shader_parameter("uDayStars", L["dayStars"] * (1.0 - murk))
	m.set_shader_parameter("uNight", L["night"])
	m.set_shader_parameter("uEclipse", s["eclipse"])
	m.set_shader_parameter("uShineI", L["shineI"] * (1.0 - 0.85 * murk))
	m.set_shader_parameter("uSpin", s["spin"])
	m.set_shader_parameter("uTime", _t)
	var cam3 := get_viewport().get_camera_3d() if get_viewport() else null
	var cpos := cam3.global_position if cam3 else Vector3(0, 1.7, 0)
	m.set_shader_parameter("uCamPos", Vector3(cpos.x, maxf(cpos.y, 1.7), cpos.z))
	m.set_shader_parameter("uMoonT", s["t"] * 24.0)
	var md := PackedVector3Array(); var ml := PackedVector3Array(); var mv := PackedVector3Array(); var mg := PackedVector3Array(); var mc := PackedVector3Array()
	var mr := PackedFloat32Array(); var mk := PackedFloat32Array(); var mf := PackedFloat32Array(); var mlp := PackedFloat32Array()
	for mo in s["moons"]:
		md.append(mo["dir"]); ml.append(mo["light"]); mv.append(mo["lead"]); mg.append(mo["toGiant"]); mc.append(_v(mo["albedo"]))
		mr.append(mo["radiusDeg"] * model.D); mk.append(mo["kind"]); mf.append(mo["front"]); mlp.append(mo["lump"])
	for k in [["uMoonDir", md], ["uMoonL", ml], ["uMoonV", mv], ["uMoonG", mg], ["uMoonC", mc], ["uMoonR", mr], ["uMoonK", mk], ["uMoonLump", mlp], ["uMoonF", mf]]:
		m.set_shader_parameter(k[0], k[1])
	var st: Dictionary = s["station"]
	m.set_shader_parameter("uStaDir", st["dir"]); m.set_shader_parameter("uStaAx", st["axis"]); m.set_shader_parameter("uStaV", st["vel"])
	m.set_shader_parameter("uStaK", Vector4(st["radiusDeg"] * model.D, st["lit"], st["dist"], st["up"]))
	m.set_shader_parameter("uRealT", fmod(Time.get_ticks_msec() / 1000.0, 86400.0))   # the meteors keep wall-clock time
	m.set_shader_parameter("uMeteor", float(preset["night"].get("meteors", 1.0)))
	var Cl: Dictionary = preset["clouds"]
	m.set_shader_parameter("uCloud", Vector4(L["cover"], Cl["cumulus"], Cl["cirrus"], Cl["bank"]))
	m.set_shader_parameter("uCloudH", Vector4(Cl["height"], Cl["cirrusHeight"], Cl["scale"], Cl["drift"]))
	m.set_shader_parameter("uWind", Vector2(1.0, 0.3))
	RenderingServer.global_shader_parameter_set("atm_sun_dir", s["sunDir"])
	RenderingServer.global_shader_parameter_set("atm_hour", hour)
	RenderingServer.global_shader_parameter_set("atm_cloud", Vector4(L["cover"], Cl["cumulus"], Cl["cirrus"], Cl["bank"]))
	RenderingServer.global_shader_parameter_set("atm_cloud_h", Vector4(Cl["height"], Cl["cirrusHeight"], Cl["scale"], Cl["drift"]))
	RenderingServer.global_shader_parameter_set("atm_cloud_wind", Vector2(1.0, 0.3))
	RenderingServer.global_shader_parameter_set("atm_time", _t)
	RenderingServer.global_shader_parameter_set("atm_wet", float(weather.get("wet", 0.0)))
	# the volumetric clouds (W6): PRESETS.volclouds from data/sky/sky.json, as the pages' host sets them (host/89-atmos-m-volhost.js)
	var VC: Dictionary = model.volclouds
	var vol_on := cloud_quality == "volumes" and not VC.is_empty()
	m.set_shader_parameter("uVolOn", 1.0 if (vol_on or cloud_quality == "off") else 0.0)
	if vol_on:
		m.set_shader_parameter("uVolT", Vector4(VC["thin"], VC["thick"], VC["storm"], VC["density"]))
		m.set_shader_parameter("uVolS", Vector4(VC["base"], VC["detail"], VC["erode"], VC["steps"] + 100.0 * VC["lightSteps"]))
		# the march's dither offset walks with the frame only where frames are gathered (TAA, FSR 2): with nothing gathering
		# them, a new offset each frame is noise that never settles (the owner, 2026-12-01: "a sort of pixelated fizzing
		# effect" on the clouds' edges), so it holds still and the dither is a fixed pattern
		var vp := get_viewport()
		var gathers := vp != null and (vp.use_taa or vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2)
		m.set_shader_parameter("uVolP", Vector4(VC["maxDist"], fmod(Engine.get_frames_drawn() * 0.6180339887, 1.0) if gathers else 0.0, VC["ambient"], VC["forward"]))
		m.set_shader_parameter("uVolC", Vector4(VC["key"], VC["amb"], VC["haze"], VC["maxDist"]))
		m.set_shader_parameter("uBolt", Vector4(0, 0, 1800, 0))
		m.set_shader_parameter("uFlashC", Vector3(0.82, 0.86, 1.0))
	RenderingServer.global_shader_parameter_set("atm_vol_mid_h", 0.5 * (float(VC.get("thin", 0.0)) + float(VC.get("thick", 0.0))) * 0.5 if vol_on else 0.0)
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp else null
	var fov := deg_to_rad(cam.fov) if cam else deg_to_rad(62.0)
	var h := float(vp.get_visible_rect().size.y) if vp else 720.0
	m.set_shader_parameter("uPixAng", fov / maxf(1.0, h))
	# the lights, fog and exposure (the colour script is display-space; Godot's light colours are linear)
	sun.look_at_from_position(Vector3.ZERO, -s["sunDir"], Vector3.UP if absf(s["sunDir"].y) < 0.99 else Vector3.FORWARD)
	sun.light_color = _c(L["sunC"])
	sun.light_energy = L["sunI"] if s["sunAlt"] > -1.0 else 0.0
	var night_f := clampf(float(L["night"]), 0.0, 1.0) * (1.0 - 0.55 * murk)
	var g_dir: Vector3 = s["giantDir"]
	if night_f > 0.01 and g_dir.y < 0.36:
		g_dir = Vector3(g_dir.x, lerpf(g_dir.y, 0.42, night_f), g_dir.z).normalized()
	shine.look_at_from_position(Vector3.ZERO, -g_dir, Vector3.UP if absf(g_dir.y) < 0.99 else Vector3.FORWARD)
	shine.light_color = _c(L["shineC"])
	# With the 30-deg Gas Giant + 63-deg Ring System + 6 sibling moons overhead, nights have navigable full-moon illumination
	shine.light_energy = maxf(float(L["shineI"]), night_f * 0.36) * lerpf(1.0, 1.75, night_f)
	RenderingServer.global_shader_parameter_set("atm_leaf_sun", lerpf(leaf_sun, 1.0, night_f))
	var hemi_s := _c(L["hemiS"]) if L.has("hemiS") else Color(0.05, 0.07, 0.12)
	var giant_hemi_night := Color(0.16, 0.22, 0.33)
	env.ambient_light_color = hemi_s.lerp(giant_hemi_night, night_f).lerp(Color(ambient_tint.r, ambient_tint.g, ambient_tint.b), ambient_tint.a)
	env.ambient_light_sky_contribution = lerpf(0.88, 0.16, night_f) * ambient_sky_scale
	env.ambient_light_energy = lerpf(1.0, 0.96, night_f)
	env.tonemap_exposure = float(L["exp"]) * lerpf(1.0, 1.16, night_f)
	env.fog_light_color = _c(L["fogC"])
	env.fog_density = L["fogD"] * 0.8326   # one exponential matched to three's squared one (stage.gd)
	env.fog_sky_affect = 0.0
	env.volumetric_fog_sky_affect = 0.0
	env.fog_sun_scatter = clampf(0.26 * float(L["sunI"]), 0.0, 0.34)
	if dress.is_valid():
		dress.call(self)
