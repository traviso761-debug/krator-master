extends RefCounted
## The valley's sampler: a station's ground (esper/es_ground.gd) as the biome testbed's grass module reads a station
## (krator/biome_testbed_grass.gd: the sward, its plumes and the underfoot). Called from its worker threads: every read is of
## the ground's baked arrays, which nothing writes after load.
##   biome_id "oidong"   the grass module's valley-lush mode (eco 0); sedge where the bake's wet field says so
##   grass_density 0.9   a meadow: the sward closed, thinning only on the slopes and the rock

var ground: RefCounted = null
var grass_density := 0.9
var grass_tint := Vector3(0.30, 0.52, 0.16)
var stand_mode := "open"
var biome_id := "oidong"
var station_id := "valley"
var landform_kind := "none"
## the hamlets' footprints (oidong/ov_village.gd): the sward keeps out of the houses (read as water by the grass module)
var keep_out: Array = []
var keep_out_near: Array = []       # [x, z, half, clearing, mask] a hamlet: its footprints as a mask (ov_village.gd mask), read only inside its square
var monastery: RefCounted = null
const Village := preload("res://oidong/ov_village.gd")


func _init(p_ground: RefCounted) -> void:
	ground = p_ground


func terrain_h(x: float, z: float) -> float:
	if monastery != null:
		var mh: float = monastery.call("terrain_h", x, z)
		if not is_nan(mh):
			return mh
	return float(ground.call("height_at", x, z))


## a lake's or a tarn's level where its water covers the point, else far below (no water)
func water_h(x: float, z: float) -> float:
	if monastery != null and float(monastery.call("inside", x, z)) >= 0.0:
		if not bool(monastery.call("is_meadow_world", x, z)):
			return terrain_h(x, z) + 1.0
		return -1e9
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		return float(L["level"])
	for c_v: Variant in keep_out_near:
		var c: Array = c_v
		if absf(x - float(c[0])) < float(c[2]) and absf(z - float(c[1])) < float(c[2]):
			if Village.masked(c[4] as Dictionary, x, z):
				return terrain_h(x, z) + 1.0
	# the river's channel (the bake's wet field is 1 across it): its water stands over its bed
	if float(ground.call("wet_at", x, z)) > 0.985:
		return terrain_h(x, z) + 1.3
	return -1e9


func terrain_normal(x: float, z: float, eps: float = 1.5) -> Vector3:
	var hl := terrain_h(x - eps, z)
	var hr := terrain_h(x + eps, z)
	var hu := terrain_h(x, z - eps)
	var hd := terrain_h(x, z + eps)
	return Vector3(hl - hr, 2.0 * eps, hu - hd).normalized()


func slope(x: float, z: float) -> float:
	return 1.0 - terrain_normal(x, z, 1.5).y


func shore_moisture(x: float, z: float) -> float:
	return float(ground.call("wet_at", x, z))


## the ground under the grass, linear: the meadow's green, deeper where it is wet, paler and greyer up in the cold
func ground_color_linear(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var wet := float(ground.call("wet_at", x, z))
	var green := Color(0.11, 0.20, 0.05)
	if c.x >= 0.0:
		green = green.lerp(Color(0.24, 0.25, 0.16), (1.0 - smoothstep(-1.0, 6.0, c.y)) * 0.7)
	return green.lerp(Color(0.06, 0.15, 0.04), smoothstep(0.3, 0.8, wet))


func canopy_cover(_x: float, _z: float) -> float:
	return 0.0
