extends RefCounted
## THE RIFT BY NIGHT, FROM NEAR AND FROM AFAR (the owner, 2026-12-24: "the rift flora is bioluminescent, so we may want some distant
## bioluminescent LOD at night"). The Rift's plants light themselves: gills, throats and slime in the hot country, lantern pods on the cool
## heights (rift/rf_alien_flora.gd biolum_gill, lantern_warm_pod). A station's look turns them up at night (rift/rf_station_look.gd), but only
## while one stands at it, and past 1.5 km the woods are painted on the ground, dark. This turns them up wherever one is, and lays the light of
## the trees that are not drawn over the ground's own pieces in the Rift (shaders/rift_glow.gdshader: each light a tree of the plants' lattice,
## where it would stand). The pieces have it by night only: by day nothing is drawn, set or paid for.
##   XaRiftGlow.make(region, west_sites) -> it, or null where there is no west expansion
##   step(hour, stood, haze)                 from the scene's frame, once a frame: stood the plants' lattice that stands (its middle in the
##                                           scene's frame, its reach; 0: none); haze the fog's density, 1/m
## Off: --no-rift-glow (the far light and the driving of the plants away from a station, both as they were).

const XaWest := preload("res://xanadu/xa_west.gd")
const SHADER := "res://shaders/rift_glow.gdshader"
# the plants' own light by day and by night, as the stations have it (rf_station_look.gd _process)
const GILL := Vector2(1.35, 3.90)
const LANTERN := Vector2(0.48, 2.15)
const STEP := 0.01                   # the light is set again when it has moved by this share (each set dirties the materials)

var region: Object = null
var mat: ShaderMaterial = null       # the light's own material, one for all the pieces
var gill: StandardMaterial3D = null  # the lent plants' two lights (null without a Rift station)
var lantern: StandardMaterial3D = null
var k := -1.0                        # how much of the night it is: 0..1
var laid := {}                       # the pieces that carry the light now: MeshInstance3D -> true
var stats := {"pieces": 0, "us": 0}
var _built := -1                     # the ground as it was looked over last (its triangles built so far: they only grow)
var _org := Vector2(INF, INF)
var _stood := Vector3(INF, 0.0, 0.0)
var _haze := -1.0
var _rift := {}                      # a piece's level and place -> whether the Rift's plants can grow on it


static func make(rg: Object, west_sites: Object) -> RefCounted:
	if rg == null or OS.get_cmdline_user_args().has("--no-rift-glow") or not (rg.get("idx") is Dictionary and XaWest.load_mask(rg.get("idx"))):
		return null
	var g: RefCounted = (load("res://xanadu/xa_rift_glow.gd") as GDScript).new()
	g.set("region", rg)
	var m := ShaderMaterial.new()
	m.shader = load(SHADER) as Shader
	m.render_priority = -1           # (a lake's sheet is drawn after it, and covers it)
	var box: Rect2 = XaWest.box()
	var o: Vector2 = (rg.call("sphere_to_scene", box.position.x, box.position.y) as Vector2)
	m.set_shader_parameter("codes", XaWest.codes_texture())
	m.set_shader_parameter("codes_box", Vector4(o.x, o.y, o.x + box.size.x, o.y + box.size.y))
	m.set_shader_parameter("morph_on", 1.0 if bool(rg.get("geomorph")) else 0.0)
	g.set("mat", m)
	var mats: Dictionary = (west_sites.call("rift_library") as Dictionary).get("mats", {}) if west_sites != null else {}
	g.set("gill", mats.get("biolum_gill") as StandardMaterial3D)
	g.set("lantern", mats.get("lantern_warm_pod") as StandardMaterial3D)
	return g


## how much of the night it is at an hour: from none at 17:24 to all at 20:24, and from all at 4:36 to none at 7:18 (rf_station_look.gd's)
static func night(hour: float) -> float:
	return maxf(smoothstep(17.4, 20.4, hour), 1.0 - smoothstep(4.6, 7.3, hour))


## a light seen from afar comes up from nothing with the dusk (the plants keep a little of theirs by day, which no one sees from there)
static func far(e: Vector2, night_k: float) -> float:
	return lerpf(e.x, e.y, night_k) * smoothstep(0.0, 0.25, night_k)


func step(hour: float, stood: Vector3, haze: float) -> void:
	var n := night(hour)
	if absf(n - k) >= STEP or (n != k and (n == 0.0 or n == 1.0)):
		var was := k
		k = n
		if gill != null:
			gill.emission_energy_multiplier = lerpf(GILL.x, GILL.y, n)
		if lantern != null:
			lantern.emission_energy_multiplier = lerpf(LANTERN.x, LANTERN.y, n)
		mat.set_shader_parameter("gill", far(GILL, n))
		mat.set_shader_parameter("lamp", far(LANTERN, n))
		if (was > 0.0) != (n > 0.0):
			_built = -1
	if k <= 0.0:
		if not laid.is_empty():
			clear()
		return
	var org: Vector2 = region.get("origin")
	if org != _org:
		_org = org
		mat.set_shader_parameter("noise_off", org)
	if stood != _stood:
		_stood = stood
		mat.set_shader_parameter("stood", stood)
	if absf(haze - _haze) > 1.0e-7:
		_haze = haze
		mat.set_shader_parameter("haze", haze)
	var built := int((region.get("stats") as Dictionary).get("ground_tris", 0))
	if built != _built:
		_built = built
		_lay()


## the light over every piece of the ground the Rift's plants can grow on
func _lay() -> void:
	var t0 := Time.get_ticks_usec()
	var now := {}
	for c_v: Variant in (region.get("chunks") as Dictionary).values():
		var c: Dictionary = c_v
		var mi := c.get("node") as MeshInstance3D
		if mi == null or not is_instance_valid(mi):
			continue
		if not grows(int(c["lv"]), int(c["i"]), int(c["j"])):
			continue
		now[mi] = true
		if mi.material_overlay != mat:
			mi.material_overlay = mat
	for mi_v: Variant in laid:
		if not now.has(mi_v) and is_instance_valid(mi_v):
			(mi_v as MeshInstance3D).material_overlay = null
	laid = now
	stats["pieces"] = now.size()
	stats["us"] = Time.get_ticks_usec() - t0


## whether the Rift or its rim comes within the wavering edge's reach (200 m) of a piece of the ground
func grows(lv: int, i: int, j: int) -> bool:
	var key := Vector3i(lv, i, j)
	if not _rift.has(key):
		var cm := float(region.call("chunk_m", lv))
		var a: Vector2 = region.call("scene_to_sphere", float(i) * cm, float(j) * cm)
		_rift[key] = XaWest.any_in(Rect2(a, Vector2(cm, cm)).grow(200.0), [XaWest.RIM, XaWest.RIFT])
	return _rift[key]


func clear() -> void:
	for mi_v: Variant in laid:
		if is_instance_valid(mi_v):
			(mi_v as MeshInstance3D).material_overlay = null
	laid = {}
	stats["pieces"] = 0
