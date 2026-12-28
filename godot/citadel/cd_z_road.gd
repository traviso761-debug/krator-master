extends RefCounted
## THE LAND, AS FAR AS IT IS THE CITADEL'S OWN (2026-12-26): in the open world the bluff, the lake, the river and the town are there already (what cd_z_land.gd draws for the
## standalone scene). Of all that only the last stretch of the Golden Way is ours: the steps from the town's road up to the porch (cd_steps.gd).
const Steps := preload("res://citadel/cd_steps.gd")


static func build(z: Node3D) -> void:
	Steps.draw(z, z.k)
