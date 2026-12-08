extends "res://oidong/ov_sampler.gd"
## THE XANADU SPHERE'S SWARD's sampler (01-FLORA-AIR-PLAN.md P2): the Oidong meadow's (oidong/ov_sampler.gd: the grass module's
## valley-lush mode, sedge where the wet field says so, the river's channel as water) on the drawn ground, in the scene frame
## (krator/biome_testbed_grass.gd with parent_frame, under xanadu_open's SceneAnchor), with the plants' keep-outs
## (xanadu/xa_flora.gd): a town's core and a trail's tread read as water, so no blade grows on them. Read from the grass
## module's worker: everything here is built once in _init and only read after.

const XaFlora := preload("res://xanadu/xa_flora.gd")
const BIN := 512.0                 # metres: the towns' cores binned, so a sample tests only the cores near it

var flora: Node = null
var core_bins := {}                 # Vector2i -> Array of [x, z, r]
var trail_bins := {}


func _init(p_ground: RefCounted, p_flora: Node = null) -> void:
	super._init(p_ground)
	biome_id = "xanadu"
	grass_density = 0.85
	grass_tint = Vector3(0.34, 0.56, 0.18)
	flora = p_flora
	if flora == null:
		return
	trail_bins = flora.get("trail_bins")
	for t_v: Variant in (flora.get("towns_r") as Array):
		var t: Array = t_v
		var r := float(t[2])
		var a := Vector2i(floori((float(t[0]) - r) / BIN), floori((float(t[1]) - r) / BIN))
		var b := Vector2i(floori((float(t[0]) + r) / BIN), floori((float(t[1]) + r) / BIN))
		for j in range(a.y, b.y + 1):
			for i in range(a.x, b.x + 1):
				(core_bins.get_or_add(Vector2i(i, j), []) as Array).append([float(t[0]), float(t[1]), r])


## the drawn world's slopes are about 3x the real ones (xanadu_open ground_look): the sward climbs what reads as a hill
var grass_slope_max := 0.42


## in a town's core or on a trail's tread (the trail's 4 m bin)
func kept_out(x: float, z: float) -> bool:
	if bool(ground.call("dam_keep", x, z)):
		return true
	if trail_bins.has(Vector2i(floori(x / XaFlora.TRAIL_BIN), floori(z / XaFlora.TRAIL_BIN))):
		return true
	for c_v: Variant in (core_bins.get(Vector2i(floori(x / BIN), floori(z / BIN)), []) as Array):
		var c: Array = c_v
		var dx := x - float(c[0])
		var dz := z - float(c[1])
		if dx * dx + dz * dz < float(c[2]) * float(c[2]):
			return true
	return false


func water_h(x: float, z: float) -> float:
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		return float(L["level"])
	if kept_out(x, z):
		return terrain_h(x, z) + 1.0
	if float(ground.call("wet_at", x, z)) > 0.985:
		return terrain_h(x, z) + 1.3
	return -1e9


## the meadow's green, painterly: a fresh spring green, olive in the swales, straw-pale up in the cold
func ground_color_linear(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var wet := float(ground.call("wet_at", x, z))
	var green := Color(0.13, 0.23, 0.06)
	if c.x >= 0.0:
		green = green.lerp(Color(0.26, 0.26, 0.14), (1.0 - smoothstep(-1.0, 6.0, c.y)) * 0.7)
	return green.lerp(Color(0.07, 0.16, 0.04), smoothstep(0.3, 0.8, wet))
