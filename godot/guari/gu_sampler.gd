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


## the buildings' ground (the ground's meta "keep_outs": [cx, cz, hx, hz, yaw] boxes, krator/kbuild.gd's keep_out), each with
## its bounding radius: read once here, never written after (the modules sample on worker threads)
var keep: Array = []
## the puna's exclusion grid (guari/gu_puna.gd: the town's zone, the pieces), when the scene has one: the sward keeps off it too
var excl: Object = null


func _init(p_ground: RefCounted) -> void:
	ground = p_ground
	for k_v: Variant in (ground.get_meta("keep_outs", []) as Array):
		var k: Array = k_v
		keep.append([float(k[0]), float(k[1]), float(k[2]), float(k[3]), cos(float(k[4])), sin(float(k[4])), Vector2(float(k[2]), float(k[3])).length()])


func terrain_h(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


## inside a building's footprint (its keep-out box)
func kept_out(x: float, z: float) -> bool:
	for k: Array in keep:
		var dx: float = x - float(k[0])
		var dz: float = z - float(k[1])
		if absf(dx) > float(k[6]) or absf(dz) > float(k[6]):
			continue
		if absf(dx * float(k[4]) - dz * float(k[5])) <= float(k[2]) and absf(dx * float(k[5]) + dz * float(k[4])) <= float(k[3]):
			return true
	return false


## a laguna's level where its water covers the point, else far below (no water); over a building's footprint a level above
## the ground, which every module that reads it takes as "nothing grows here" (the sward, the plumes, the crags, the talus)
func water_h(x: float, z: float) -> float:
	if (not keep.is_empty() and kept_out(x, z)) or (excl != null and bool(excl.call("_ex_at", x, z))):
		return terrain_h(x, z) + 1.0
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
