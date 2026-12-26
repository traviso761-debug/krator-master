extends RefCounted
## THE LAND, AS FAR AS IT IS THE CITADEL'S OWN (2026-12-26): in the open world the bluff, the lake, the river and the town are there already (what cd_z_land.gd draws for the
## standalone scene). Of all that only the last stretch of the Golden Way is ours, the stair from the town's ramp up to the porch.
const Land := preload("res://citadel/cd_z_land.gd")


static func build(z: Node3D) -> void:
	Land._golden_way(z, z.k)
