extends "res://guari/gu_sampler.gd"
## The cloud forest's sampler (settlements/tiguantin-viejo/PLAN.md stage V1): the puna's (guari/gu_sampler.gd) on Viejo's ground,
## read by the biome testbed's grass and landform modules, with the wet face's sward in place of the ichu:
##   biome_id "oidong"   the grass module's lush mode: green turf, forbs and ferns, as the cloud forest's clearings grow
##   grass_density 0.62  a closed sward in the clearings
##   canopy_cover        the forest's cover (tiguantin/tv_forest.gd cover_at): the grass thins under the crowns
##   landform_kind       still "breccia": the plateau's megabreccia shows on the face's crags
## The ground under the grass is the wet face's: a dark mossy green, browner on the drier ground.


func _init(p_ground: RefCounted) -> void:
	super._init(p_ground)
	grass_density = 0.62
	grass_tint = Vector3(0.30, 0.50, 0.20)
	biome_id = "oidong"
	station_id = "tiguantin-viejo"
	outcrop_density = 0.25


func ground_color_linear(x: float, z: float) -> Color:
	var wet := float(ground.call("wet_at", x, z))
	return Color(0.09, 0.11, 0.04).lerp(Color(0.05, 0.10, 0.03), smoothstep(0.3, 0.8, wet))


func canopy_cover(x: float, z: float) -> float:
	if excl != null and excl.has_method("cover_at"):
		return float(excl.call("cover_at", x, z))
	return 0.0
