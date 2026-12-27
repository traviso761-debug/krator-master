extends Node
## THE SE BASINS' AIR (openworld/se-basins/PLAN.md issues 7 and 9), each frame after the sky has set the region's haze:
##   1. Greater Xanadu's air (krator/kair.gd) and its look's frame (xanadu/xa_look.gd frame): the volumetric veil by the hour
##      and the eye's height. The SE set that look up and never ran its frame, so the veil stood at its set-up density at every
##      hour and height: 300 m of shadowed froxels before a camera 2 km up, a brown film on the near ground (issue 9). The
##      region shows what Greater Xanadu shows: that frame() reads the sun's height from the light's own direction, so by day
##      it takes the veil off and leaves it off (2026-12-24, to be put right there; the SE then follows, through the same call).
##   2. The nearest stations' own haze blended into the region's one environment by distance (issue 7). The values are the
##      builder's (tectonic_basin/tb_region_look.gd _sync_tb_env, run once a station on a scratch Environment), its hue and
##      density only: the brightness is the region's sky's, so nothing glows at night, and it thins as the day burns the
##      pools off (sb_sites.gd fog_now).

const REACH := 900.0                   # metres past a station's box its haze reaches
const AGL := Vector2(180.0, 620.0)     # it lies in the basin: gone as the eye climbs
const MIST := 0.15                     # the valley mist's strength: a dry continent's (the maars' fog is sb_inversion_fog.gd's)
const BURNT := 0.45                    # the share of a station's haze left when its pool has burnt off

var sky: Node = null
var xlook: RefCounted = null
var look: Dictionary = {}
var region: RefCounted = null
var sites: Node3D = null
var air: Node = null
var haze := {}                         # station -> {rect, col, density, aerial}
var now := {"w": 0.0, "station": ""}   # the blend as it stands (tests)
var _vfog := false                     # the look tier draws volumetric fog at all
var _veil := false                     # the veil as the look's frame left it
var _base := {}                        # the region's own colour and density, as the sky last set them
var _wrote := {}                       # what this wrote over them


func setup(p_sky: Node, p_xlook: RefCounted, p_look: Dictionary, p_region: RefCounted, p_sites: Node3D) -> void:
	sky = p_sky
	xlook = p_xlook
	look = p_look
	region = p_region
	sites = p_sites
	var env: Environment = sky.get("env")
	_vfog = env.volumetric_fog_enabled
	_veil = _vfog
	look["mist"] = MIST
	air = KratorAir.make(look)
	add_child(air)
	if sites == null:
		return
	var frames: Dictionary = sites.get("frames")
	for sid: String in (sites.get("looks") as Dictionary).keys():
		var lk: Node3D = sites.get("looks")[sid]
		if not lk.has_method("_sync_tb_env"):
			continue
		# the deck is the region's (sb_sites.gd tick_fog): kept out of the builder's hands while it is asked
		var deck: Variant = lk.get("_inversion_deck")
		lk.set("_inversion_deck", null)
		var e := Environment.new()
		lk.call("_sync_tb_env", e, str(lk.get("_active_biome")), sid, 0.0)
		lk.set("_inversion_deck", deck)
		var F: Dictionary = frames[sid]
		var b: Vector4 = F["box"]
		var o: Vector2 = F["origin"]
		haze[sid] = {"rect": Rect2(o.x + b.x, o.y + b.y, b.z - b.x, b.w - b.y), "col": e.fog_light_color, "density": e.fog_density,
			"aerial": e.fog_aerial_perspective}


## eye: the camera, the scene frame; cam_y and under: its height and the ground's or water's under it, world
func frame(dt: float, eye: Vector3, cam_pos: Vector3, under: float) -> void:
	var env: Environment = sky.get("env")
	# the sky writes the haze only when its clock moves: what is there and not this module's own is the region's
	if _wrote.is_empty() or env.fog_light_color != _wrote["col"]:
		_base["col"] = env.fog_light_color
	if _wrote.is_empty() or env.fog_density != _wrote["density"]:
		_base["density"] = env.fog_density
	env.fog_light_color = _base["col"]
	env.fog_density = _base["density"]
	env.volumetric_fog_enabled = _veil
	air.call("update", env, sky.get("sun"), sky.get("state"), float(sky.get("hour")), sky.get("weather"), null, cam_pos, dt, under)
	var agl := cam_pos.y - under
	xlook.call("frame", sky, agl)
	_veil = env.volumetric_fog_enabled
	if float((sky.get("state") as Dictionary).get("sunAlt", 45.0)) < 0.0:
		env.volumetric_fog_enabled = false      # nothing in the air glows at night
	# the maars' fog volumes are drawn by the same froxels: on where a pool stands near, the veil itself at nothing, lit as
	# the look set it up
	if _vfog and not env.volumetric_fog_enabled and _pool_near(eye):
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = 0.0
		(sky.get("sun") as DirectionalLight3D).light_volumetric_fog_energy = float(look.get("vfog_sun_energy", 1.0))
	_blend(env, eye, agl)


func _pool_near(eye: Vector3) -> bool:
	if sites == null or float((sites.get("fog_now") as Dictionary).get("fog", 0.0)) < 0.02:
		return false
	for d_v: Variant in (sites.get("decks") as Array):
		var lk := (d_v as Dictionary)["look"] as Node3D
		if is_instance_valid(lk) and Vector2(lk.position.x - eye.x, lk.position.z - eye.z).length() < 1500.0:
			return true
	return false


## a station's weight at an eye: 1 in its box, eased to 0 at REACH past it, and to 0 as the eye climbs
static func weight(r: Rect2, eye: Vector3, agl: float) -> float:
	var q := Vector2(clampf(eye.x, r.position.x, r.end.x), clampf(eye.z, r.position.y, r.end.y))
	return (1.0 - smoothstep(0.0, REACH, q.distance_to(Vector2(eye.x, eye.z)))) * (1.0 - smoothstep(AGL.x, AGL.y, agl))


static func _lum(c: Color) -> float:
	return maxf(0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b, 1e-5)


func _blend(env: Environment, eye: Vector3, agl: float) -> void:
	var sum := 0.0
	var top := 0.0
	var col := Vector3.ZERO
	var dens := 0.0
	var aer := 0.0
	now["station"] = ""
	for sid: String in haze.keys():
		var H: Dictionary = haze[sid]
		var w := weight(H["rect"], eye, agl)
		if w <= 0.0:
			continue
		sum += w
		var c: Color = H["col"]
		col += Vector3(c.r, c.g, c.b) * w
		dens += float(H["density"]) * w
		aer += float(H["aerial"]) * w
		if w > top:
			top = w
			now["station"] = sid
	now["w"] = top
	var aer0 := float(look.get("aerial", env.fog_aerial_perspective))
	var base: Color = _base["col"]
	var d0 := float(_base["density"])
	if sum > 0.0:
		var hue := Color(col.x / sum, col.y / sum, col.z / sum)
		var k := _lum(base) / _lum(hue)
		env.fog_light_color = base.lerp(Color(hue.r * k, hue.g * k, hue.b * k), top)
		var fog := float((sites.get("fog_now") as Dictionary).get("fog", 0.0))
		env.fog_density = lerpf(d0, maxf(d0, dens / sum * lerpf(BURNT, 1.0, fog)), top)
		env.fog_aerial_perspective = lerpf(aer0, aer / sum, top)
	else:
		env.fog_aerial_perspective = aer0
	_wrote = {"col": env.fog_light_color, "density": env.fog_density}
