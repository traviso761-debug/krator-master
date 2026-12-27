extends RefCounted
## The governor's house's collision, in its lot's frame ([centre, size] a box), one for every town that draws it: Erewhon
## (erewhon/er_town.gd) and the lake towns, in their own scene and in the open world (xsphere/xs_lake_town_build.gd)


## the governor's house (kits/xanadu 88k buildXaGovernor): the house and its office are solid, their doors shut; the forecourt before
## them is walked, in by its open gate (4.1 m) and up on to the portico
static func boxes() -> Array:
	var parts: Array = [
		[Vector3(0.0, 4.25, -6.75), Vector3(20.0, 8.5, 11.7)],         # the house, its front wall 0.3 m of it:
		[Vector3(0.0, 5.6, -0.75), Vector3(1.7, 5.8, 0.3)],            # over the doorway, which is that deep
		[Vector3(10.0, 1.9, 4.5), Vector3(7.0, 3.8, 7.0)],             # the office wing
		[Vector3(0.0, -0.1125, 5.95), Vector3(26.0, 0.375, 12.9)],     # the paving
		[Vector3(0.0, 0.16, 0.8), Vector3(10.0, 0.32, 2.8)],           # the portico's plinth
		[Vector3(0.0, 3.76, 0.8), Vector3(10.4, 0.28, 3.0)],           # and its roof
		[Vector3(0.0, 3.9, 12.2), Vector3(6.4, 1.0, 1.2)],             # the gate's lintel
		[Vector3(-10.5, 4.5, 9.5), Vector3(0.14, 9.0, 0.14)],          # the flagpole
	]
	for s: float in [-1.0, 1.0]:
		parts.append([Vector3(5.425 * s, 4.25, -0.75), Vector3(9.15, 8.5, 0.3)])    # and either side of it
		parts.append([Vector3(14.4 * s, 1.3, 0.0), Vector3(0.6, 2.6, 24.6)])       # the court's side walls
		parts.append([Vector3(8.4 * s, 1.3, 12.2), Vector3(11.8, 2.6, 0.6)])       # its front, either side of the gate
		parts.append([Vector3(2.6 * s, 1.7, 12.2), Vector3(1.1, 3.4, 1.1)])         # the gate's posts
		parts.append([Vector3(6.0 * s, 0.4, 3.6), Vector3(0.8, 0.8, 0.8)])          # a pot
		for x: float in [1.5, 4.4]:
			parts.append([Vector3(x * s, 1.97, 1.9), Vector3(0.28, 3.3, 0.28)])     # the portico's posts
		parts.append([Vector3(4.9 * s, 1.5, 3.4), Vector3(0.1, 3.0, 0.1)])          # the awning's poles
	return parts
