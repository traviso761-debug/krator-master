extends RefCounted
## The puna's sampler: Guari's ground (esper/es_ground.gd) as the biome testbed's grass and landform modules read a station
## (krator/biome_testbed_grass.gd: the sward, the plumes and the underfoot; krator/biome_testbed_landforms.gd: the outcrops, the
## cliff buttresses and ribs, the talus at the slopes' toes). Called from their worker threads: every read is of the ground's
## baked arrays, which nothing writes after load.
##   biome_id "godstep"   the grass module's golden-steppe mode (eco 2): the ichu's tawny bunchgrass
##   grass_density 0.36   under 0.42: tussocks in clumped patches with bare ground between, as the puna grows
##   landform_kind        "breccia": the megabreccia's crags (biome_testbed_landforms' breccia_crag family)

var ground: RefCounted = null
var grass_density := 0.36
var grass_tint := Vector3(0.66, 0.50, 0.22)
var stand_mode := "open"
var biome_id := "godstep"
var station_id := "guari"
var landform_kind := "breccia"
## the megabreccia's clasts: blocky and sparse, wider than tall (biome_testbed_landforms' outcrops are pillars by default)
var outcrop_density := 0.4
var outcrop_height := 0.5
var outcrop_width := 1.5


func _init(p_ground: RefCounted) -> void:
	ground = p_ground


func terrain_h(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


## a laguna's level where its water covers the point, else far below (no water)
func water_h(x: float, z: float) -> float:
	var L: Dictionary = ground.call("lake_at", x, z)
	return float(L["level"]) if not L.is_empty() else -1e9


func terrain_normal(x: float, z: float, eps: float = 1.5) -> Vector3:
	var hl := terrain_h(x - eps, z)
	var hr := terrain_h(x + eps, z)
	var hu := terrain_h(x, z - eps)
	var hd := terrain_h(x, z + eps)
	return Vector3(hl - hr, 2.0 * eps, hu - hd).normalized()


func slope(x: float, z: float) -> float:
	return 1.0 - terrain_normal(x, z, 1.5).y


## the bofedales: the bake's wet field (over 0.35 the grass module grows sedge)
func shore_moisture(x: float, z: float) -> float:
	return float(ground.call("wet_at", x, z))


## the ground under the grass, linear: the puna's gold, greener where it is wet, paler and greyer up in the cold
func ground_color_linear(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var wet := float(ground.call("wet_at", x, z))
	var gold := Color(0.40, 0.25, 0.07)
	if c.x >= 0.0:
		var cold := 1.0 - smoothstep(-2.0, 6.0, c.y)
		gold = gold.lerp(Color(0.34, 0.29, 0.20), cold * 0.6)
	return gold.lerp(Color(0.10, 0.17, 0.05), smoothstep(0.3, 0.8, wet))


func canopy_cover(_x: float, _z: float) -> float:
	return 0.0
