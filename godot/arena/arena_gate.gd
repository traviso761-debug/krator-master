extends RefCounted
## The arena's ways in at the E and the W, drawn at the sizes arena_plan.gd keeps for them, so that every set's highest and widest piece
## goes through on its sledge (README.md, "The gates"). At each:
##   station(g)    the Cauldron's portcullis-and-gong rig (hero_station_rig.gd), with its frame and its grate redrawn to that opening:
##                 the model itself is as it was, for other places use it. The grate is in two leaves, the lower drawn up behind the
##                 upper and then the two together, so that raised it stands no higher than the seats' lines to the sand; two chains
##                 hold it, from a head beam
##   doorway(g)    before it the pit wall's own gate: its posts carried up past the cage's ring, a slim lintel over them, its leaf
##                 stood open
##   cut(...)      ... and out of the kit's building, whatever stood in that way

const Plan := preload("res://arena/arena_plan.gd")

const HALF := Plan.GATE_WIDE * 0.5
const PIER := 0.4                 # a pier's breadth (it is as deep as the rig's own)
const FACE := [-0.47, 0.31]       # ... its back, and its face to the pit
const SILL := 0.065               # flush with the kit's paving (0.06 m)
const SLOT := [-0.24, 0.08]       # what the grate goes up and down in: a groove in either pier, a gap between the lintel's two beams
const HEAD := 5.14                # the head beam's underside (the lowest of the seats' lines to the sand goes over here at 5.24 m)
const LEAF := 1.65                # a leaf of the grate, from its spikes' tips up
const LAP := 0.05                 # ... and how far the upper one hangs down over the lower
const DOWN := 0.08                # the spikes' tips over the ground when it is down
const UP := 3.4                   # how far it is drawn up: past the lintel's underside
const WHEEL := 0.26               # the rim of the wheel on the north pier: outside the opening, and short of the crowd that goes by there
const WHEEL_X := HALF + WHEEL + 0.01
const DRUM := 0.16                # ... and its drum: m of chain to a radian
const BAR_SP := 0.27
const RIG_LINTEL := 3.04          # the rig's own opening's height
const RIG_WHEEL := 0.32           # ... and its own wheel's rim
## the rig's materials, and how often each repeats to the metre on its model (these parts are drawn without uvs)
const PER_M := {"voth_basalt": 1.06, "drum_riveted_steel": 1.44, "drum_crimson_plate": 1.6, "drum_forged_iron": 2.12, "voth_bronze": 2.0,
	"voth_ember": 2.0}
## the pit wall's iron posts as the kit has them, and its cage's bottom ring, which runs through them
const POST_R := [10.8, 11.4]
const RING_R := [10.78, 11.82]
const RING_Y := [2.6, 3.2]


## which way the south lies along a rig's own x (it faces the pit)
static func south(g: String) -> float:
	return 1.0 if g == "E" else -1.0


static func _slab(m: KProcMesh, key: String, from: Vector3, to: Vector3) -> void:
	m.box(key, (to - from).abs(), Transform3D(Basis.IDENTITY, (from + to) * 0.5))


static func _rod(m: KProcMesh, key: String, from: Vector3, to: Vector3, r: float) -> void:
	m.sweep(key, [from, to], [r, r], 8)


## a gate's rig, in its place: {rig, bars and over (the grate's lower and upper leaf), chains, wheel, up (m it is drawn up)}
static func station(g: String) -> Dictionary:
	var s := south(g)
	var rig := KratorHeroStationRig.make("drum_cauldron_arena_portcullis_rig",
		Transform3D(Basis(Vector3.UP, -s * PI / 2), Vector3(s * Plan.GATE_X, 0, Plan.GATE_Z)))
	rig.name = "Portcullis" + g
	var bars := rig.find_child("Pivot_BasaltSlab", true, false) as MeshInstance3D
	var gate := {"rig": rig, "bars": bars, "up": 0.0}
	if bars == null:
		return gate
	var body := bars.get_parent() as MeshInstance3D
	var own := {}
	for mesh: Mesh in [body.mesh, bars.mesh]:
		for i in mesh.get_surface_count():
			own[mesh.surface_get_material(i).resource_name.trim_prefix("mat_")] = mesh.surface_get_material(i)
	var laid := {}
	var mat := func(key: String) -> Material:
		if not laid.has(key):
			var sm := own[key].duplicate() as StandardMaterial3D
			sm.uv1_triplanar = true
			sm.uv1_scale = Vector3.ONE * PER_M[key]
			laid[key] = sm
		return laid[key]
	body.mesh = _frame(s, body.mesh, mat)
	bars.mesh = _leaf(true, mat)
	bars.position = Vector3(0, DOWN, SLOT[0] + 0.1)
	var over := MeshInstance3D.new()
	over.name = "GrateOver"
	over.mesh = _leaf(false, mat)
	over.position = Vector3(0, 0, SLOT[1] - 0.1)
	body.add_child(over)
	var m := KProcMesh.new()
	for x: float in [-0.95, 0.95]:
		_rod(m, "drum_forged_iron", Vector3(x, 0, 0), Vector3(x, -1, 0), 0.016)
	var chains := m.finish("Chains", mat)
	chains.position = Vector3(0, HEAD, bars.position.z)
	body.add_child(chains)
	# the gong hangs off the south pier, the wheel is on the north one
	var wheel := rig.find_child("Pivot_WindlassCrank", true, false) as Node3D
	wheel.position.x = -s * WHEEL_X
	wheel.scale = Vector3(WHEEL / RIG_WHEEL, WHEEL / RIG_WHEEL, 1.0)
	(rig.find_child("Pivot_BellYoke", true, false) as Node3D).position.x = s * (HALF + PIER + 0.24)
	(rig.find_child("Socket_EmberGlow", true, false) as Node3D).position = Vector3(0, Plan.GATE_HIGH + 0.5, FACE[1])
	for solid: Node in rig.find_children("StationCollider*", "StaticBody3D", true, false):
		for old in solid.get_children():
			old.free()
		for part: AABB in [AABB(Vector3(-HALF - PIER, 0, FACE[0]), Vector3(PIER, Plan.GATE_HIGH, FACE[1] - FACE[0])),
				AABB(Vector3(HALF, 0, FACE[0]), Vector3(PIER, Plan.GATE_HIGH, FACE[1] - FACE[0])),
				AABB(Vector3(-HALF - PIER, Plan.GATE_HIGH, FACE[0]), Vector3(2.0 * (HALF + PIER), 0.32, FACE[1] - FACE[0]))]:
			var shape := CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			(shape.shape as BoxShape3D).size = part.size
			shape.position = part.get_center()
			solid.add_child(shape)
	gate.merge({"over": over, "chains": chains, "wheel": wheel})
	draw_up(gate, 0.0)
	return gate


## the grate drawn up by so much
static func draw_up(gate: Dictionary, up: float) -> void:
	gate["up"] = up
	(gate["bars"] as Node3D).position.y = DOWN + up
	(gate["over"] as Node3D).position.y = DOWN + maxf(up, LEAF - LAP)
	(gate["chains"] as Node3D).scale.y = HEAD - DOWN - LEAF - up
	(gate["wheel"] as Node3D).rotation.z = up / DRUM


## the frame, in the rig's own axes: x across the way, z to the pit
static func _frame(s: float, old: Mesh, mat: Callable) -> ArrayMesh:
	var m := KProcMesh.new()
	var top := Plan.GATE_HIGH
	var out := HALF + PIER
	_slab(m, "voth_basalt", Vector3(-out, 0, FACE[0]), Vector3(out, SILL, FACE[1]))
	for x: float in [-1.0, 1.0]:
		_slab(m, "voth_basalt", Vector3(x * HALF, 0, FACE[0]), Vector3(x * out, top - 0.24, FACE[1]))
		_slab(m, "drum_crimson_plate", Vector3(x * HALF, top - 0.24, FACE[0] - 0.02), Vector3(x * (out + 0.02), top, FACE[1] + 0.02))
		_slab(m, "drum_forged_iron", Vector3(x * (HALF - 0.012), SILL, SLOT[0]), Vector3(x * (HALF + 0.05), top, SLOT[1]))
		_slab(m, "drum_riveted_steel", Vector3(x * HALF, top, SLOT[0]), Vector3(x * (out + 0.06), top + 0.32, SLOT[1]))
		_slab(m, "drum_forged_iron", Vector3(x * HALF, top + 0.32, SLOT[0]), Vector3(x * (HALF + 0.1), HEAD, SLOT[1]))
		var bowl := Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(x * (HALF + 0.28), top + 0.32, (SLOT[0] + SLOT[1]) * 0.5))
		m.lathe("drum_riveted_steel", [Vector2(0.0, 0.0), Vector2(0.07, 0.0), Vector2(0.09, 0.03), Vector2(0.15, 0.17), Vector2(0.15, 0.17),
			Vector2(0.13, 0.17), Vector2(0.13, 0.17), Vector2(0.11, 0.12)], 14, bowl)
		m.lathe("voth_ember", [Vector2(0.12, 0.12), Vector2(0.08, 0.17), Vector2(0.0, 0.19)], 9, bowl)
	for deep: Array in [[FACE[0] - 0.04, SLOT[0]], [SLOT[1], FACE[1] + 0.04]]:
		_slab(m, "drum_riveted_steel", Vector3(-out - 0.06, top, deep[0]), Vector3(out + 0.06, top + 0.32, deep[1]))
	# the head beam reaches out over the wheel, whose chain comes down from its end
	var end := WHEEL_X + DRUM + 0.04
	_slab(m, "drum_forged_iron", Vector3(s * (HALF + 0.12), HEAD, SLOT[0]), Vector3(-s * end, HEAD + 0.08, SLOT[1]))
	_slab(m, "drum_forged_iron", Vector3(-s * (end - 0.12), HEAD, SLOT[1]), Vector3(-s * end, HEAD + 0.08, FACE[1] + 0.14))
	var hub := Vector3(-s * WHEEL_X, 1.36, FACE[1])
	_rod(m, "drum_forged_iron", hub, hub + Vector3(0, 0, 0.18), DRUM)
	_rod(m, "drum_forged_iron", hub + Vector3(0, 0, 0.18), hub + Vector3(0, 0, 0.27), 0.05)
	var chain := hub + Vector3(-s * DRUM, 0, 0.08)
	_rod(m, "drum_forged_iron", chain, Vector3(chain.x, HEAD, chain.z), 0.014)
	# the gong's bracket
	var arm := Vector3(s * (out + 0.24), 2.48, 0.42)
	_rod(m, "drum_forged_iron", Vector3(s * (out - 0.04), arm.y, 0.1), arm, 0.03)
	_slab(m, "drum_forged_iron", arm - Vector3(0.03, 0.2, 0.03), arm + Vector3(0.03, 0.03, 0.03))
	var frame := m.finish("Frame", mat)
	var mesh := frame.mesh as ArrayMesh
	frame.free()
	# its plaque off the model, uvs and all, as far over the opening as it was
	for i in old.get_surface_count():
		if old.surface_get_material(i).resource_name.contains("plaque"):
			var arr := old.surface_get_arrays(i)
			arr[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, Vector3(0, top - RIG_LINTEL, 0)) * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			mesh.surface_set_material(mesh.get_surface_count() - 1, old.surface_get_material(i))
	return mesh


## a leaf of the grate, standing on y 0: the lower one on its spikes
static func _leaf(lower: bool, mat: Callable) -> Mesh:
	var m := KProcMesh.new()
	var w := HALF - 0.02
	var foot := 0.2 if lower else 0.0
	for y: float in [foot, (LEAF + foot) * 0.5 - 0.035, LEAF - 0.07]:
		_slab(m, "drum_forged_iron", Vector3(-w, y, -0.035), Vector3(w, y + 0.07, 0.035))
	for x: float in [-1.0, 1.0]:
		_slab(m, "drum_forged_iron", Vector3(x * w, foot, -0.03), Vector3(x * (w - 0.07), LEAF, 0.03))
	var n := int(w / BAR_SP)
	for i in range(-n, n + 1):
		_rod(m, "drum_forged_iron", Vector3(i * BAR_SP, foot, 0), Vector3(i * BAR_SP, LEAF, 0), 0.024)
		if lower:
			var spike := Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(i * BAR_SP, foot, 0))
			m.lathe("voth_bronze", [Vector2(0.004, -foot), Vector2(0.034, 0.0)], 8, spike)
	var leaf := m.finish("Leaf", mat)
	var mesh := leaf.mesh
	leaf.free()
	return mesh


## the pit wall's own gate, whose leaf the house sees standing open against the corridor's south side
static func doorway(g: String, chain: Material) -> MeshInstance3D:
	var sx := south(g)
	var m := KProcMesh.new()
	var top: float = Plan.LINTEL_Y[1]
	for z: float in [-1.0, 1.0]:
		_slab(m, "iron", Vector3(sx * POST_R[0], RING_Y[0], z * Plan.GATEWAY), Vector3(sx * POST_R[1], top, z * Plan.GATEWAY_POST))
		# (a shoe round the post holds the ring's cut end)
		_slab(m, "iron", Vector3(sx * RING_R[0], RING_Y[0], z * (Plan.GATEWAY - 0.008)),
			Vector3(sx * RING_R[1], RING_Y[1], z * (Plan.GATEWAY_POST + 0.01)))
	_slab(m, "iron", Vector3(sx * Plan.LINTEL_X[0], Plan.LINTEL_Y[0], -Plan.GATEWAY), Vector3(sx * Plan.LINTEL_X[1], top, Plan.GATEWAY))
	# (a threshold, where the kit's paving ends short of the sand)
	_slab(m, "iron", Vector3(sx * Plan.LINTEL_X[0], 0, -Plan.GATEWAY), Vector3(sx * 11.45, SILL + 0.02, Plan.GATEWAY))
	var from := Vector3(sx * 11.45, 0.1, 1.9)
	var to := Vector3(sx * 13.2, Plan.LINTEL_Y[0] - 0.05, 1.96)
	for y: float in [from.y, 1.7, to.y - 0.06]:
		_slab(m, "iron", Vector3(from.x, y, from.z), Vector3(to.x, y + 0.06, to.z))
	for x: float in [from.x, to.x - sx * 0.06]:
		_slab(m, "iron", Vector3(x, from.y, from.z), Vector3(x + sx * 0.06, to.y, to.z))
	for y2: float in [0.6, 2.9]:
		_slab(m, "iron", Vector3(sx * POST_R[1], y2, from.z), Vector3(from.x, y2 + 0.14, to.z))
	var mid := (from.z + to.z) * 0.5
	var at := [Vector3(from.x, from.y, mid), Vector3(to.x, from.y, mid), Vector3(to.x, to.y, mid), Vector3(from.x, to.y, mid)]
	m.tri("chain", at[0], at[1], at[2], Vector3.BACK, Vector3.BACK, Vector3.BACK)
	m.tri("chain", at[0], at[2], at[3], Vector3.BACK, Vector3.BACK, Vector3.BACK)
	return m.finish("Doorway" + g, func(key: String) -> Material:
		return chain if key == "chain" else KProcMesh.lib_mat("metal.iron", 1.0, "3a3532", 0.4, 0.6))


## the way through the pit wall between its posts, up to the lintel's top
static func way(g: String) -> AABB:
	var w := Plan.GATEWAY - 0.001
	return AABB(Vector3(minf(south(g) * 10.6, south(g) * 13.0), -0.1, -w), Vector3(2.4, Plan.LINTEL_Y[1] + 0.1, 2.0 * w))


## a mesh's triangles without what of them lies in a box: a triangle that is partly in it gives way to its pieces outside, whose new corners
## are added to the mesh's arrays
static func cut(arr: Array, idx: PackedInt32Array, box: AABB) -> PackedInt32Array:
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var out := PackedInt32Array()
	for t in range(0, idx.size(), 3):
		var tri := idx.slice(t, t + 3)
		var a := v[tri[0]]
		var b := v[tri[1]]
		var c := v[tri[2]]
		var lo := a.min(b).min(c)
		if not box.intersects(AABB(lo, a.max(b).max(c) - lo)):
			out.append_array(tri)
			continue
		# (`left`: what of it is in the box, each corner by its shares of the three)
		var left := [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]
		var off: Array = []
		for side in 6:
			var ax := side / 2
			var beyond := left.map(func(w: Vector3) -> float:
				var p := a[ax] * w.x + b[ax] * w.y + c[ax] * w.z
				return box.position[ax] - p if side % 2 == 0 else p - box.end[ax])
			var inner: Array = []
			var outer: Array = []
			for i in left.size():
				var j := (i + 1) % left.size()
				if beyond[i] < 0.0:
					inner.append(left[i])
				else:
					outer.append(left[i])
				if beyond[i] * beyond[j] < 0.0:
					var x: Vector3 = (left[i] as Vector3).lerp(left[j], beyond[i] / (beyond[i] - beyond[j]))
					inner.append(x)
					outer.append(x)
			if outer.size() > 2:
				off.append(outer)
			left = inner
			if left.size() < 3:
				break
		if left.size() < 3:
			out.append_array(tri)
			continue
		for part: Array in off:
			var at := part.map(func(w: Vector3) -> int: return _mix(arr, tri, w))
			for i in range(1, at.size() - 1):
				out.append_array([at[0], at[i], at[i + 1]])
	return out


static func _mix(arr: Array, of: PackedInt32Array, w: Vector3) -> int:
	var n := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	for k in Mesh.ARRAY_INDEX:
		var each: int = arr[k].size() / n if arr[k] != null else 0          # (a tangent is four numbers)
		for q in each:
			arr[k].append(arr[k][of[0] * each + q] * w.x + arr[k][of[1] * each + q] * w.y + arr[k][of[2] * each + q] * w.z)
	return n
