extends "res://arena/arena_kit_work.gd"
## THE CROWD'S WAYS IN. The kit's building has none to its seats: the walls of the E and W corridors run up to the tyres on the pit's
## wall and shut the ring corridor off on both sides, and the containers of the S tunnel stand 0.2 m from the tyres, with the leaf of the
## pit's S gate half open across the way. So the crowd walked through all three. This scene opens them at load (`open`), of the kit's own
## sheet, timber and iron; the kit, and whatever else is built of it, keep theirs.
##   a doorway    in the N wall of the E and of the W corridor, by the pit's wall: from the corridor to the foot of the podium's stairs
##   the tunnel   its containers, its roof and its floor 0.9 m further out, so that the ring corridor passes before their ends
##   the S gate   shut: the kit's leaf laid across it behind the posts, and its mirror image beside it. Nobody fights through it
## and it clears what was left of the kit's own stands by the corridors and the tunnel (the scene draws others: arena_plan.gd): ends of
## frames, treads and risers, some of them through the walls and one across the doorway.
## The openings are the plan's (KArenaPlan: DOORWAY, DOORWAY_TOP, TUNNEL_OUT), whose walk graph goes through them.

const Plan := preload("res://arena/arena_plan.gd")

const WALL := [2.68, 2.82]        # the sheet of the corridors' walls (|z|)
const JAMB := 0.12                # the doorway's frame: how wide its timbers are ...
const LAP := 0.06                 # ... and how much of that is over the wall's cut edge
## what is left of the kit's stands: whatever of these families lies wholly in one of these boxes (|x|, y, |z|)
const LEFT := [
	AABB(Vector3(12.4, 0.04, 2.6), Vector3(4.6, 2.4, 1.8)),        # by the corridors
	AABB(Vector3(4.4, 0.04, 12.3), Vector3(0.7, 1.0, 1.5)),        # beside the tunnel
]
const LEFT_OF := ["iron", "corr", "plank"]
const TUNNEL := AABB(Vector3(-3.75, -0.02, 12.2), Vector3(7.5, 2.87, 12.4))          # the tunnel, all of it ...
const TUNNEL_OF := ["cont", "iron", "sheet", "concC"]                                # ... and what it is of
const LEAF := AABB(Vector3(-1.9, -0.01, 11.36), Vector3(1.25, 2.54, 1.54))           # the S gate's leaf as the kit has it ...
const LEAF_LINE := [Vector2(-1.8445, 11.3995), Vector2(-0.6945, 12.849)]             # ... from its hinge to its end (x, z)
const SHUT := [Vector2(-1.9, 11.47), Vector2(-0.01, 11.47)]                          # and shut: behind the posts, a little over them


## the building's walls opened, and the rest put right. `fam` is material -> surface family, for the building's materials
static func open(building: Node3D, fam: Dictionary) -> void:
	var cuts: Array[AABB] = []
	for sx: float in [1.0, -1.0]:
		cuts.append(AABB(Vector3(sx * (Plan.DOORWAY[0] - LAP), -0.01, -2.9), Vector3.ZERO).expand(Vector3(sx * (Plan.DOORWAY[1] + LAP), Plan.DOORWAY_TOP + LAP, -2.6)))
	var leaf: Dictionary = _sift(building, fam, _opened.bind(cuts)).get("leaf", {})
	var ways := new()
	ways.name = "CrowdWays"
	building.add_child(ways)
	ways._build(fam.find_key("wood"), leaf)


## what becomes of one of the building's triangles (`_sift`)
static func _opened(of: String, a: Vector3, b: Vector3, c: Vector3, cuts: Array[AABB]) -> Variant:
	var box := AABB(a, Vector3.ZERO).expand(b).expand(c)
	if of in ["iron", "chain"] and LEAF.encloses(box):
		return "leaf"
	if of in TUNNEL_OF and TUNNEL.encloses(box):
		return Vector3(0, 0, Plan.TUNNEL_OUT)
	if not of in LEFT_OF:
		return null
	var side := AABB(a.abs(), Vector3.ZERO).expand(b.abs()).expand(c.abs())
	if of == "corr" and side.position.z >= WALL[0] and side.end.z <= WALL[1]:
		return _outside(PackedVector3Array([a, b, c]), cuts) if cuts.any(func(o: AABB) -> bool: return o.intersects(box)) else null
	return [] if LEFT.any(func(o: AABB) -> bool: return o.encloses(side)) else null


func _build(wood: Material, leaf: Dictionary) -> void:
	for sx: float in [1.0, -1.0]:
		for x: Array in [[Plan.DOORWAY[0] - JAMB, Plan.DOORWAY[0]], [Plan.DOORWAY[1], Plan.DOORWAY[1] + JAMB]]:
			_box(Vector3(sx * x[0], 0, -2.85), Vector3(sx * x[1], Plan.DOORWAY_TOP, -2.65), TIMBER)
		_box(Vector3(sx * (Plan.DOORWAY[0] - JAMB), Plan.DOORWAY_TOP, -2.87), Vector3(sx * (Plan.DOORWAY[1] + JAMB), Plan.DOORWAY_TOP + 0.14, -2.63), TIMBER)
	_add("Doorways", {wood: _arrays()})
	var was: Vector2 = LEAF_LINE[0]
	var now: Vector2 = SHUT[0]
	var along: Vector2 = LEAF_LINE[1] - was
	var turn := Basis(Vector3.UP, along.angle())
	var wide := Basis.from_scale(Vector3((SHUT[1].x - now.x) / along.length(), 1, 1))
	var shut := Transform3D(wide * turn, Vector3(now.x, 0, now.y)) * Transform3D(Basis.IDENTITY, Vector3(-was.x, 0, -was.y))
	var mirror := Basis.from_scale(Vector3(-1, 1, 1))
	for half: Array in [["LeafW", shut, turn], ["LeafE", Transform3D(mirror, Vector3.ZERO) * shut, mirror * turn]]:
		var parts := {}
		for mat: Material in leaf:
			parts[mat] = _moved(leaf[mat], half[1], half[2])
		_add(half[0], parts)
