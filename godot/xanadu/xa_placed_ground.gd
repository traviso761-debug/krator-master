extends "res://esper/es_ground.gd"
## A placed town's ground in the open world (xanadu/xa_placed_sites_mount.gd): the town's own ground record (its tracks, its
## water, its pans) with the heights of the region's drawn ground, in the town's own frame and datum. The town's page ground was
## stamped into the region as a cut, so both agree on the town's footprint, and past it the town's roads, camels and camps
## stand on the open world. Draws nothing and collides with nothing: the region's ground does both.

var region: RefCounted = null
var off := Vector2.ZERO          # the town's zero in the scene frame
var lift := 0.0                  # the drawn height of the town's zero datum


func height_at(x: float, z: float) -> float:
	return float(region.call("height_at", x + off.x, z + off.y)) - lift
