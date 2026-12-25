extends RefCounted
## THE QUAY AT ITS WATER (kits/xanadu xa_quay; 2026-12-25). The piece is modelled at its own water: its origin is the lake's
## level, its paving 1.18 m over it, its mooring posts' feet, its block's face and its three boats in it. The Xanadu towns
## seated it by a deck they took to be at its origin, 1.85 to 2.2 m over their lakes, and its boats hung in the air. A town
## seats it with quay_y and gives it add_quay_colliders, in place of one box over its whole frontage as high as its derrick.

const QUAY := "xa_quay"
const DECK := 1.18              # its paving over the water


## the height a quay's lot is set at, for a lake at `level`
static func quay_y(level: float) -> float:
	return level


## its stone block, its landward step, and what stands on it, measured on the pack's mesh (kits/xanadu.glb xa_quay__v0);
## the boats are walked onto from its edge: their decks lie 0.7 m under it
static func add_quay_colliders(L: Dictionary, body: StaticBody3D) -> int:
	var xf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	var n0 := body.get_child_count()
	var s := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		var cs := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(x1 - x0, y1 - y0, z1 - z0)
		cs.shape = b
		cs.transform = xf * Transform3D(Basis.IDENTITY, Vector3(x0 + x1, y0 + y1, z0 + z1) * 0.5)
		body.add_child(cs)
	s.call(-12.1, 12.1, -4.0, DECK - 0.03, -3.6, 3.6)
	for x: float in [-10.0, -6.0, -2.0, 2.0, 6.0, 10.0]:
		s.call(x - 0.16, x + 0.16, DECK - 0.1, 1.7, 2.74, 3.06)          # a bollard
		s.call(x - 0.14, x + 0.14, -1.0, 2.2, 3.76, 4.04)                # a mooring post
	s.call(-8.2, -7.8, DECK - 0.1, 8.1, -1.7, -1.3)                      # the derrick's mast, and the bale on its hook
	s.call(-6.05, -4.95, 1.8, 2.85, 2.95, 4.05)
	s.call(-4.36, -0.34, DECK - 0.1, 2.0, -2.16, -1.44)                  # the barrels, the sacks, the crates
	s.call(1.05, 2.95, DECK - 0.1, 2.0, -2.33, -0.66)
	s.call(5.4, 6.6, DECK - 0.1, 2.9, -1.8, -0.6)
	s.call(7.9, 10.9, DECK - 0.1, 1.5, -2.1, -1.5)                       # the step at its back
	for x: float in [-7.0, 0.0, 7.0]:
		s.call(x - 0.95, x + 0.95, -0.35, 0.46, 3.6, 8.2)                # a boat, from its bow at the quay
	return body.get_child_count() - n0
