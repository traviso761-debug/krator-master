## THE WEATHER, DRAWN IN FULL (core/atmos/GODOT.md, "Weather cells": "Still owed: the strikes as bolts, the shafts and the
## splashes"; the owner, 2026-12-14: "full volumetric weather"). What the Atmos autoload's W holds, in the air round the eye:
##   rain      a GPUParticles3D box riding the camera (krator/weather_fx.gd's numbers: presets.rain), its density W.rain, its
##             slant the wind; a GPUParticlesCollisionHeightField3D over the box so drops stop on roofs, canopies and overhangs
##             (the rain occlusion map's Godot form, core/atmos/GODOT.md R10), each drop that lands a splash (a sub-emitter)
##   snow      flakes, slow and turbulent, the same heightfield; W.snow
##   dust, ash motes streaming down the wind (grit_fx.gd's shape); W.dust, W.ash
##   the veil  a FogVolume round the eye (Forward+ volumetric fog): the fog, the rain's and the snow's murk, the dust's ochre,
##             the ash's grey, lit by the sun and the flash. With no volumetric fog (Compatibility, the low tier) it is skipped
##   shafts    the rain shafts under the precipitating cells within 30 km (atmos_cells.gd shafts(): the page's
##             89-atmos-wx-host.js THE SHAFTS), a MultiMesh of open cylinders (shaders/wx_shafts.gdshader); virga fades
##   bolts     ATMOS.boltPath (fx/89-atmos-fx-lightning.js) line for line on KRand's mulberry32 stream, drawn as camera-facing
##             ribbons at the flash, an OmniLight3D pulse in the cloud; the cells' own strikes (atmos_cells.gd strikes()) when
##             live, the Atmos autoload's `strike` signal in a named storm. `thunder(dist, power)` fires at t + dist / 343
## Plain draw: it reads Atmos.W and the cells, and decides nothing (krator/weather_control.gd decides). Off is invisible and
## costs nothing: every emitter stops and every node hides while its amount is 0.
class_name KratorWeatherVolumes
extends Node3D

const KRand := preload("res://tests/rand/krand.gd")
const SHAFT_SHADER := preload("res://shaders/wx_shafts.gdshader")

signal thunder(dist: float, power: float)

## the page's PRESETS.lightning (fx/89-atmos-fx-lightning.js)
const LIGHTNING := {"depth": 6, "rough": 0.2, "fork": 0.32, "width": 2.6, "colour": Color8(0xe8, 0xec, 0xff), "ash_colour": Color8(0xff, 0xc8, 0xa0)}
const RAIN_BOX := 120.0          # presets.rain.box / 2 (weather_fx.gd)
const SNOW_BOX := 32.0
const GRIT_BOX := 70.0
const VEIL := Vector3(420.0, 220.0, 420.0)
const SHAFT_EVERY := 0.5         # s between the shafts' redraws (the page's hook)
const STRIKE_RANGE := 16000.0

var cam: Camera3D = null
var wx: Node = null              # krator/atmos_wx_host.gd, or null (then no shafts, and only the autoload's strikes)
var env: Environment = null      # for the veil's colour (the fog's) and to know whether volumetric fog is on
var ground_fn: Callable          # (x, z) -> ground y in this scene's frame; null: the camera's height less 200 m
var cloud_base := 1600.0         # m over the ground, where the shafts and bolts start (the sky's cloud height)
var tier := "high"               # "low": no collision, no splashes, a third of the drops, no veil
var reduce_motion := false       # no bolts, no flash (Atmos.reduce_motion too)

var rain: GPUParticles3D
var splash: GPUParticles3D
var _crowns := false               # the splashes drawn as crowns (KRainSplash)
var _kbolt := false                # the last strike drawn by KLightning, the ribbon bolt hidden
var _cover: KWeatherCover = null   # the ground cover round the eye (KWeatherCover), made when first wanted
var _cover_kind := ""
var snow: GPUParticles3D
var grit: GPUParticles3D
var collider: GPUParticlesCollisionHeightField3D
var veil: FogVolume
var veil_mat: FogMaterial
var shafts: MultiMeshInstance3D
var shaft_mat: ShaderMaterial
var bolt: MeshInstance3D
var bolt_mat: StandardMaterial3D
var bolt_light: OmniLight3D

var _rain_pm: ParticleProcessMaterial
var _snow_pm: ParticleProcessMaterial
var _grit_pm: ParticleProcessMaterial
var _grit_mat: StandardMaterial3D
var _shaft_t := -1e9
var _last_strike_t := -1.0
var _bolt_age := 1e9
var _thunders: Array = []        # [{at, dist, power}] on the Atmos clock
var stats := {"shafts": 0, "strikes": 0, "bolts": 0, "veil": 0.0}
var last_shafts: Array = []      # [{x, z, base, top, r, k, kind}] as last drawn (a headless renderer keeps no instance data)


func _ready() -> void:
	# a little wider and brighter than weather_fx.gd's 3 cm at 0.35: at 1600 px those streaks were under a pixel and read as
	# nothing in the shots (2026-12-14)
	rain = _box_emitter("Rain", 6000, 2.2, RAIN_BOX, Vector2(0.05, 2.6), Color(0.8, 0.84, 0.9, 0.5), true)
	_rain_pm = rain.process_material
	_rain_pm.initial_velocity_min = 55.0
	_rain_pm.initial_velocity_max = 65.0
	splash = GPUParticles3D.new()
	splash.name = "Splash"
	splash.amount = 3000
	splash.lifetime = 0.35
	splash.local_coords = false
	splash.visibility_aabb = AABB(Vector3(-RAIN_BOX, -RAIN_BOX * 2.0, -RAIN_BOX), Vector3(RAIN_BOX, RAIN_BOX * 2.0, RAIN_BOX) * 2.0)
	var spm := ParticleProcessMaterial.new()
	spm.direction = Vector3.UP
	spm.spread = 55.0
	spm.initial_velocity_min = 0.8
	spm.initial_velocity_max = 2.2
	spm.gravity = Vector3(0, -9.8, 0)
	spm.scale_min = 0.6
	spm.scale_max = 1.3
	var g := Gradient.new()
	g.set_color(0, Color(0.85, 0.88, 0.95, 0.55))
	g.set_color(1, Color(0.85, 0.88, 0.95, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	spm.color_ramp = gt
	splash.process_material = spm
	splash.draw_pass_1 = _quad(Vector2(0.09, 0.09), Color(1, 1, 1, 1), BaseMaterial3D.BILLBOARD_ENABLED, true)
	add_child(splash)
	# crowns and droplets in place of the discs (krator/fx/rain_splash.gd; KFxSwitch "rain_splash")
	_crowns = KFxSwitch.on("rain_splash")
	if _crowns:
		KRainSplash.apply(splash)
	# flakes born through the whole column round the eye (not only in a sheet above it), so snow is there the moment it is
	# asked for and near the camera, where flakes read (the first snow shot, 2026-12-14, showed none: all were still overhead)
	snow = _box_emitter("Snow", 14000, 14.0, SNOW_BOX, Vector2(0.075, 0.075), Color(0.97, 0.98, 1.0, 0.95), false)
	_snow_pm = snow.process_material
	_snow_pm.emission_box_extents = Vector3(SNOW_BOX, 12.0, SNOW_BOX)
	_snow_pm.initial_velocity_min = 1.0
	_snow_pm.initial_velocity_max = 1.8
	_snow_pm.turbulence_enabled = true
	_snow_pm.turbulence_noise_strength = 0.8
	_snow_pm.turbulence_noise_scale = 6.0
	_snow_pm.turbulence_influence_min = 0.05
	_snow_pm.turbulence_influence_max = 0.18
	_snow_pm.scale_min = 0.6
	_snow_pm.scale_max = 1.6
	grit = _box_emitter("Grit", 5000, 6.0, GRIT_BOX, Vector2(0.06, 0.06), Color(1, 1, 1, 1), false)
	_grit_pm = grit.process_material
	_grit_pm.emission_box_extents = Vector3(GRIT_BOX, GRIT_BOX * 0.5, GRIT_BOX)
	_grit_pm.initial_velocity_min = 6.0
	_grit_pm.initial_velocity_max = 14.0
	_grit_pm.spread = 12.0
	_grit_pm.turbulence_enabled = true
	_grit_pm.turbulence_noise_strength = 1.2
	_grit_mat = (grit.draw_pass_1 as QuadMesh).material
	collider = GPUParticlesCollisionHeightField3D.new()
	collider.name = "RainCover"
	collider.size = Vector3(RAIN_BOX * 2.0, 600.0, RAIN_BOX * 2.0)
	collider.resolution = GPUParticlesCollisionHeightField3D.RESOLUTION_512
	collider.update_mode = GPUParticlesCollisionHeightField3D.UPDATE_MODE_WHEN_MOVED
	collider.follow_camera_enabled = true
	add_child(collider)
	veil = FogVolume.new()
	veil.name = "Veil"
	veil.size = VEIL
	veil.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	veil_mat = FogMaterial.new()
	veil_mat.density = 0.0
	veil_mat.edge_fade = 0.35
	veil_mat.height_falloff = 0.004
	veil_mat.emission = Color.BLACK     # never self-lit (biomes-flora-and-atmosphere.md: zero night glow)
	veil.material = veil_mat
	veil.visible = false
	add_child(veil)
	shafts = MultiMeshInstance3D.new()
	shafts.name = "Shafts"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 1.0
	cyl.radial_segments = 20
	cyl.rings = 1
	cyl.cap_top = false
	cyl.cap_bottom = false
	mm.mesh = cyl
	mm.instance_count = 8
	mm.visible_instance_count = 0
	shafts.multimesh = mm
	shaft_mat = ShaderMaterial.new()
	shaft_mat.shader = SHAFT_SHADER
	shafts.material_override = shaft_mat
	shafts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shafts.custom_aabb = AABB(Vector3(-1e6, -1e5, -1e6), Vector3(2e6, 2e5, 2e6))
	add_child(shafts)
	bolt = MeshInstance3D.new()
	bolt.name = "Bolt"
	bolt_mat = StandardMaterial3D.new()
	bolt_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bolt_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bolt_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	bolt_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	bolt_mat.disable_fog = true
	bolt_mat.albedo_color = LIGHTNING["colour"]
	bolt.material_override = bolt_mat
	bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolt.visible = false
	add_child(bolt)
	bolt_light = OmniLight3D.new()
	bolt_light.name = "BoltLight"
	bolt_light.omni_range = 4000.0
	bolt_light.omni_attenuation = 1.2
	bolt_light.light_color = LIGHTNING["colour"]
	bolt_light.shadow_enabled = false
	bolt_light.light_energy = 0.0
	bolt_light.visible = false
	add_child(bolt_light)
	var A := _atmos()
	if A != null and A.has_signal("strike"):
		A.connect("strike", _on_atmos_strike)
	_apply_tier()


func _atmos() -> Node:
	return get_node_or_null("/root/Atmos")


static var _disc: GradientTexture2D = null


## a soft round flake (a bare quad reads as a square: the snow shot, 2026-12-14): white, alpha falling to 0 at the rim
static func disc() -> GradientTexture2D:
	if _disc == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.85))
		_disc = GradientTexture2D.new()
		_disc.gradient = g
		_disc.fill = GradientTexture2D.FILL_RADIAL
		_disc.fill_from = Vector2(0.5, 0.5)
		_disc.fill_to = Vector2(1.0, 0.5)
		_disc.width = 32
		_disc.height = 32
	return _disc


static func _quad(size: Vector2, col: Color, bb: int, keep_scale: bool) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = size
	var m := StandardMaterial3D.new()
	if bb == BaseMaterial3D.BILLBOARD_ENABLED:
		m.albedo_texture = disc()   # flakes, motes and splashes are round; the rain's streaks stay streaks
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = col
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = bb
	m.billboard_keep_scale = keep_scale
	q.material = m
	return q


func _box_emitter(nm: String, amount: int, life: float, box: float, size: Vector2, col: Color, streak: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = nm
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-box, -box * 2.0, -box), Vector3(box, box * 2.0, box) * 2.0)
	p.collision_base_size = 0.02
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(box, 2.0, box)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 2.0
	pm.gravity = Vector3.ZERO
	pm.particle_flag_align_y = streak
	pm.color = col
	p.process_material = pm
	p.draw_pass_1 = _quad(size, Color(1, 1, 1, 1), BaseMaterial3D.BILLBOARD_FIXED_Y if streak else BaseMaterial3D.BILLBOARD_ENABLED, true)
	p.emitting = false
	p.visible = false
	add_child(p)
	return p


## the rain and snow stop where the heightfield says (high tier): drops hide on contact, a landed drop throws a splash
func _apply_tier() -> void:
	var hi := tier != "low"
	for pm: ParticleProcessMaterial in [_rain_pm, _snow_pm]:
		pm.collision_mode = ParticleProcessMaterial.COLLISION_HIDE_ON_CONTACT if hi else ParticleProcessMaterial.COLLISION_DISABLED
	_rain_pm.sub_emitter_mode = ParticleProcessMaterial.SUB_EMITTER_AT_COLLISION if hi else ParticleProcessMaterial.SUB_EMITTER_DISABLED
	_rain_pm.sub_emitter_amount_at_collision = 1
	rain.sub_emitter = rain.get_path_to(splash) if hi else NodePath("")
	collider.visible = hi
	splash.visible = hi


func set_tier(t: String) -> void:
	tier = t
	if is_inside_tree():
		_apply_tier()


## the amounts in force: W as the Atmos autoload holds it (rain, snow, fog, dust, ash, wet, flash, storm)
func amounts() -> Dictionary:
	var A := _atmos()
	var W: Dictionary = A.get("W") if A != null else {}
	var on := A != null and bool(A.get("weather_on"))
	var L: Variant = W.get("live")
	var src: Dictionary = L if (on and str(W.get("mode", "")) == "live" and L is Dictionary) else W
	var g := func(k: String) -> float: return clampf(float(src.get(k, 0.0)), 0.0, 1.0) if on else 0.0
	return {"on": on, "rain": g.call("rain"), "snow": g.call("snow"), "fog": g.call("fog"), "dust": g.call("dust"), "ash": g.call("ash"),
		"storm": g.call("storm"), "wet": g.call("wet"), "flash": float(A.get("flash")) if (on and A != null) else 0.0}


## the veil's density, 1/m (a FogVolume adds to the scene's volumetric fog): fog thickest, then dust and ash, snow, rain
static func veil_density(a: Dictionary) -> float:
	return 0.032 * float(a.get("fog", 0.0)) + 0.04 * float(a.get("dust", 0.0)) + 0.03 * float(a.get("ash", 0.0)) \
		+ 0.012 * float(a.get("snow", 0.0)) + 0.006 * float(a.get("rain", 0.0))


## the veil's colour: grey-white fog, the dust's ochre, the ash's grey, weighted by each one's share of the density
static func veil_albedo(a: Dictionary) -> Color:
	var parts := [[0.032 * float(a.get("fog", 0.0)) + 0.012 * float(a.get("snow", 0.0)) + 0.006 * float(a.get("rain", 0.0)), Color(0.8, 0.83, 0.87)],
		[0.04 * float(a.get("dust", 0.0)), Color(0.66, 0.5, 0.32)], [0.03 * float(a.get("ash", 0.0)), Color(0.36, 0.35, 0.34)]]
	var s := 0.0
	var c := Color(0, 0, 0)
	for p in parts:
		s += float(p[0])
		c += (p[1] as Color) * float(p[0])
	return Color(0.8, 0.83, 0.87) if s <= 1e-9 else Color(c.r / s, c.g / s, c.b / s)


func _ground(x: float, z: float) -> float:
	if ground_fn.is_valid():
		var h: float = ground_fn.call(x, z)
		if is_finite(h):
			return h
	return (cam.global_position.y if cam != null else 0.0) - 200.0


func _process(dt: float) -> void:
	if cam == null:
		cam = get_viewport().get_camera_3d() if get_viewport() != null else null
		if cam == null:
			return
	var a := amounts()
	var cp := cam.global_position
	var A := _atmos()
	var w: Vector2 = A.call("wind_now") if (A != null and A.has_method("wind_now")) else Vector2(0.8, 0.35)
	var lo := tier == "low"
	# rain (and its splashes): the box rides the camera, its slant the wind
	var r: float = a["rain"]
	_start(rain, r > 0.01)
	rain.visible = rain.emitting
	if rain.emitting:
		rain.global_position = cp + Vector3(0, RAIN_BOX * 0.6, 0)
		rain.amount_ratio = r * (0.35 if lo else 1.0)
		if _crowns:
			KRainSplash.set_shown(splash, minf(1.0, r * 1.5))
		_rain_pm.direction = Vector3(w.x * 0.25, -1.0, w.y * 0.25).normalized()
	# snow: flakes drift with a third of the wind
	var s: float = a["snow"]
	_start(snow, s > 0.01)
	snow.visible = snow.emitting
	if snow.emitting:
		snow.global_position = cp + Vector3(0, 4.0, 0)
		snow.amount_ratio = s * (0.35 if lo else 1.0)
		_snow_pm.direction = Vector3(w.x * 0.35, -1.0, w.y * 0.35).normalized()
	# grit: dust or ash, down the wind
	var gd: float = maxf(a["dust"], a["ash"])
	_start(grit, gd > 0.02)
	grit.visible = grit.emitting
	if grit.emitting:
		grit.global_position = cp - Vector3(w.x, 0.0, w.y).normalized() * GRIT_BOX * 0.5
		grit.amount_ratio = gd * (0.35 if lo else 1.0)
		_grit_pm.direction = Vector3(w.x, -0.08, w.y).normalized()
		var ash_share: float = a["ash"] / maxf(1e-4, a["ash"] + a["dust"])
		_grit_mat.albedo_color = Color(0.66, 0.52, 0.34, 0.45).lerp(Color(0.33, 0.32, 0.31, 0.55), ash_share)
	collider.global_position = cp
	# the veil: only where the scene has volumetric fog
	var vd := veil_density(a)
	var vf := env != null and env.volumetric_fog_enabled and not lo
	veil.visible = vf and vd > 1e-5
	stats["veil"] = vd if veil.visible else 0.0
	if veil.visible:
		veil.global_position = cp + Vector3(0, VEIL.y * 0.25, 0)
		veil_mat.density = vd
		veil_mat.albedo = veil_albedo(a)
	# the shafts, twice a second
	if A != null and wx != null and bool(a["on"]):
		_cells_tick(float(A.get("t")), cp)
	elif shafts.multimesh.visible_instance_count != 0:
		shafts.multimesh.visible_instance_count = 0
		stats["shafts"] = 0
	if env != null:
		shaft_mat.set_shader_parameter("fog_tint", Vector3(env.fog_light_color.r, env.fog_light_color.g, env.fog_light_color.b))
	# the bolt fades with the autoload's flash; the thunder rolls in at the speed of sound
	var fl: float = a["flash"]
	_bolt_age += dt
	bolt.visible = _bolt_age < 1.2 and fl > 0.01 and not reduce_motion and not _kbolt
	_cover_step(a)
	bolt_mat.albedo_color.a = minf(1.0, fl * 1.5)
	bolt_light.visible = bolt.visible
	bolt_light.light_energy = 6.0 * fl if bolt.visible else 0.0
	if A != null and not _thunders.is_empty():
		var now := float(A.get("t"))
		while not _thunders.is_empty() and float(_thunders[0]["at"]) <= now:
			var th: Dictionary = _thunders.pop_front()
			thunder.emit(float(th["dist"]), float(th["power"]))
			var feel_k: float = preload("res://krator/feel/kcam_feel.gd").falloff(float(th["dist"]), 3000.0)
			preload("res://krator/feel/kcam_feel.gd").add_trauma(0.35 * float(th["power"]) * feel_k)
			preload("res://krator/feel/krumble.gd").play("thunder", feel_k)


## an emitter turned on starts full (its preprocess run again), so a weather asked for is in the air at once
func _start(p: GPUParticles3D, on: bool) -> void:
	if on and not p.emitting:
		p.emitting = true
		p.restart()
	elif not on:
		p.emitting = false


## the shafts (the page's hook): the cells' shafts() round the eye in the world's frame; each from the cloud base to the
## ground under it, radius r, its custom data (k, virga, snow, height). Now, on this thread (the tests); _cells_tick does it
## on a worker
func _draw_shafts(tt: float, cp: Vector3) -> void:
	var off: Vector2 = wx.get("frame_offset") if wx.get("frame_offset") != null else Vector2.ZERO
	var C: RefCounted = wx.get("C")
	var S: Dictionary = wx.get("S")
	if C == null or S.is_empty() or str(wx.get("mode")) != "live":
		_apply_shafts([], off)
		return
	_apply_shafts(C.call("shafts", S, cp.x + off.x, cp.z + off.y, tt), off)


func _apply_shafts(L: Array, off: Vector2) -> void:
	var mm := shafts.multimesh
	if mm.instance_count < L.size():
		mm.instance_count = L.size()
	last_shafts = []
	for i in L.size():
		var sh: Dictionary = L[i]
		var lx: float = float(sh["x"]) - off.x
		var lz: float = float(sh["z"]) - off.y
		var b := _ground(lx, lz)
		var top := maxf(b + cloud_base, b + 150.0)
		var hgt := top - b
		var rr := float(sh["r"])
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(rr, hgt, rr)), Vector3(lx, b + 0.5 * hgt, lz)))
		mm.set_instance_custom_data(i, Color(minf(1.0, float(sh["k"])), float(sh["virga"]), 1.0 if str(sh["kind"]) == "snow" else 0.0, hgt))
		last_shafts.append({"x": lx, "z": lz, "base": b, "top": top, "r": rr, "k": float(sh["k"]), "kind": str(sh["kind"])})
	mm.visible_instance_count = L.size()
	stats["shafts"] = L.size()


## THE CELLS' QUERIES OFF THE MAIN THREAD (the perf check, 2026-12-14: strikes() over 16 km cost ~1.5-3 ms and shafts() over
## 30 km ~2-4 ms on this container's CPU): every STRIKE_EVERY s one worker task asks for the strikes since the last ask (a bolt
## at most a quarter second late) and, every SHAFT_EVERY s, the shafts; the results are drawn when it is done
const STRIKE_EVERY := 0.25
var _task := -1
var _task_out := {}
var _task_off := Vector2.ZERO
var _q_t := -1e9


func _cells_tick(tt: float, cp: Vector3) -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		var o := _task_out
		if o.has("shafts"):
			_apply_shafts(o["shafts"], _task_off)
		for st in o.get("strikes", []):
			var lx: float = float(st["x"]) - _task_off.x
			var lz: float = float(st["z"]) - _task_off.y
			var d := maxf(1.0, Vector2(lx - cp.x, lz - cp.z).length())
			strike_at(lx, lz, int(st["seed"]), clampf(float(st["power"]) * clampf(2500.0 / d, 0.15, 1.0), 0.0, 1.0), bool(st["ash"]))
	if tt - _q_t < STRIKE_EVERY and tt >= _q_t:
		return
	_q_t = tt
	var C: RefCounted = wx.get("C")
	var S: Dictionary = wx.get("S")
	var live := str(wx.get("mode")) == "live"
	var off: Vector2 = wx.get("frame_offset") if wx.get("frame_offset") != null else Vector2.ZERO
	if C == null or S.is_empty():
		return
	var do_sh := tt - _shaft_t >= SHAFT_EVERY or tt < _shaft_t
	if do_sh:
		_shaft_t = tt
		if not live:
			_apply_shafts([], off)
			do_sh = false
	var W: Dictionary = _atmos().get("W")
	var do_st := live and str(W.get("mode", "")) == "live" and not reduce_motion and not bool(_atmos().get("reduce_motion")) \
		and _last_strike_t >= 0.0 and tt > _last_strike_t and tt - _last_strike_t < 5.0
	var t_from := _last_strike_t
	_last_strike_t = tt
	if not do_sh and not do_st:
		return
	var wx_x := cp.x + off.x
	var wx_z := cp.z + off.y
	_task_off = off
	_task_out = {}
	_task = WorkerThreadPool.add_task(func() -> void:
		var o := {}
		if do_sh:
			o["shafts"] = C.call("shafts", S, wx_x, wx_z, tt)
		if do_st:
			o["strikes"] = C.call("strikes", S, t_from, tt, wx_x, wx_z, STRIKE_RANGE)
		_task_out = o)


func _exit_tree() -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1


## what the weather leaves on the ground round the eye (krator/fx/weather_cover.gd; KFxSwitch "weather_cover"): snow, ash,
## sand or rain puddles as the amounts say, built over 20 s, taken away over 15; made the first time it is wanted
func _cover_step(a: Dictionary) -> void:
	var want := ""
	if bool(a.get("on", false)) and tier != "low" and KFxSwitch.on("weather_cover"):
		if float(a["snow"]) > 0.15:
			want = "snow"
		elif float(a["ash"]) > 0.15:
			want = "ash"
		elif float(a["dust"]) > 0.3:
			want = "sand"
		elif float(a["rain"]) > 0.1:
			want = "rain"
		elif float(a["wet"]) > 0.35:
			want = "wet"
	if want == _cover_kind:
		return
	if want == "":
		if _cover != null:
			_cover.unbuild(15.0)
	else:
		if _cover == null:
			_cover = KWeatherCover.spawn(self, cam.global_position if cam != null else Vector3.ZERO, Vector2(60, 60), want)
			_cover.follow = cam
		else:
			_cover.preset(want)
		_cover.build(0.0, 20.0)
	_cover_kind = want


## a named storm's strike (atmos.gd emits a bearing and a distance from the camera)
func _on_atmos_strike(bearing: float, dist: float) -> void:
	if cam == null:
		return
	var c := cam.global_position
	strike_at(c.x + cos(bearing) * dist, c.z + sin(bearing) * dist, int(Time.get_ticks_usec()) & 0x7FFFFFFF, 1.0, false)


## one strike at (x, z) in this scene's frame: the bolt, the flash, the thunder queued
func strike_at(x: float, z: float, seed_v: int, power: float, ash: bool) -> void:
	if reduce_motion:
		return
	var base := _ground(x, z)
	var top := maxf(base + cloud_base, base + 200.0)
	# the strike drawn by KLightning (krator/fx/lightning.gd; KFxSwitch "lightning"): its own channel, re-strikes and light;
	# the ribbon bolt and its light stay hidden. The flash and the thunder are the same either way
	_kbolt = KFxSwitch.on("lightning")
	if _kbolt:
		KLightning.strike(self, Vector3(x, top, z), Vector3(x, base, z), {"seed": seed_v, "color": LIGHTNING["ash_colour"] if ash else LIGHTNING["colour"]})
	var segs := bolt_path(seed_v, Vector3(x, top, z), Vector3(x, base, z))
	bolt.mesh = _bolt_mesh(segs)
	bolt_mat.albedo_color = LIGHTNING["ash_colour"] if ash else LIGHTNING["colour"]
	bolt_light.global_position = Vector3(x, top - 80.0, z)
	bolt_light.light_color = bolt_mat.albedo_color
	_bolt_age = 0.0
	var A := _atmos()
	if A != null:
		if A.has_method("flash_now"):
			A.call("flash_now")
		var d := 1.0 if cam == null else maxf(1.0, Vector2(x - cam.global_position.x, z - cam.global_position.z).length())
		_thunders.append({"at": float(A.get("t")) + d / 343.0, "dist": d, "power": power})
		_thunders.sort_custom(func(p, q): return float(p["at"]) < float(q["at"]))
	stats["strikes"] = int(stats["strikes"]) + 1


## the bolt's ribbons: each segment a quad facing the camera across its own axis
func _bolt_mesh(segs: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var eye := cam.global_position if cam != null else Vector3.ZERO
	for s in segs:
		var p: Vector3 = s["a"]
		var q: Vector3 = s["b"]
		var ax := (q - p).normalized()
		var side := ax.cross((eye - (p + q) * 0.5).normalized())
		if side.length_squared() < 1e-8:
			side = Vector3.RIGHT
		side = side.normalized() * float(s["w"]) * 0.5
		st.add_vertex(p - side)
		st.add_vertex(p + side)
		st.add_vertex(q + side)
		st.add_vertex(p - side)
		st.add_vertex(q + side)
		st.add_vertex(q - side)
	stats["bolts"] = int(stats["bolts"]) + 1
	return st.commit()


## ATMOS.boltPath(seed, from, to) (fx/89-atmos-fx-lightning.js), line for line: midpoint displacement `depth` times by
## `rough`, forks at `fork` x 0.6^level, on ATMOS.stream (mulberry32; a zero seed is 1). Returns [{a, b, w, level}]
static func bolt_path(seed_v: int, from: Vector3, to: Vector3, o := {}) -> Array:
	var depth := int(o.get("depth", LIGHTNING["depth"]))
	var rough := float(o.get("rough", LIGHTNING["rough"]))
	var fork := float(o.get("fork", LIGHTNING["fork"]))
	var sd := seed_v & 0xFFFFFFFF
	var rnd := KRand.Stream.new(sd if sd != 0 else 1)
	var out := []
	_chan(rnd, out, from, to, float(o.get("width", LIGHTNING["width"])), 0, depth, rough, fork)
	return out


static func _chan(rnd: KRand.Stream, out: Array, a: Vector3, b: Vector3, w: float, level: int, dep: int, rough: float, fork: float) -> void:
	var pts: Array[Vector3] = [a, b]
	for d in dep:
		var nx: Array[Vector3] = [pts[0]]
		for i in pts.size() - 1:
			var p := pts[i]
			var q := pts[i + 1]
			var s := p.distance_to(q) * rough
			var mx := (p.x + q.x) / 2.0 + (rnd.next() - 0.5) * 2.0 * s
			var my := (p.y + q.y) / 2.0 + (rnd.next() - 0.5) * s
			var mz := (p.z + q.z) / 2.0 + (rnd.next() - 0.5) * 2.0 * s
			nx.append(Vector3(mx, my, mz))
			nx.append(q)
		pts = nx
	for i in pts.size() - 1:
		var t := float(i) / float(pts.size() - 1)
		out.append({"a": pts[i], "b": pts[i + 1], "w": w * (1.0 - 0.55 * t), "level": level})
		if level < 3 and i > 0 and rnd.next() < fork * pow(0.6, level) * (0.35 if pts.size() > 8 else 1.0):
			var p := pts[i]
			var q := pts[i + 1]
			var dir := q - p
			var ln := dir.length() * float(pts.size() - 1 - i) * (0.25 + 0.35 * rnd.next())
			var ang := (rnd.next() - 0.5) * 2.2
			var c := cos(ang)
			var sn := sin(ang)
			var dx := dir.x * c - dir.z * sn
			var dz := dir.x * sn + dir.z * c
			var dl := sqrt(dx * dx + dir.y * dir.y + dz * dz)
			if dl == 0.0:
				dl = 1.0
			_chan(rnd, out, p, Vector3(p.x + dx / dl * ln, p.y + dir.y / dl * ln * (0.6 + 0.4 * rnd.next()), p.z + dz / dl * ln), w * 0.45, level + 1, maxi(2, dep - 2), rough, fork)

