extends Node3D
## A GATE OF THE THUNDERDOME: the Cauldron's portcullis rig (hero_station_rig.gd, drum_cauldron_arena_portcullis_rig) at the
## size of what goes through it here. The rig is 1.56 m clear between its piers, and stays so in The Drum; a set's widest
## sledge is 3 m. So this scene cuts its own two gates at load out of the rig's parts (PARTS): the same stone, steel and iron
## at the same scale, longer where the gate is wider or higher. The sizes are the plan's (KArenaPlan: GATEWAY to BARS_TOP).
##   the stone    two piers, each on a foot of its own, so that the road between them is the floor; on them a lintel of two
##                girders with a slot between them
##   the bars     the rig's grate, wider, in two leaves that run in guides on the piers: the lower one goes up on two cables, and
##                on its way takes the upper one off its stops and up with it (draw_bars). Up, both stand in a frame on the
##                lintel. (One leaf as high as the gate would stand in the way of the seats: BARS_TOP)
##   the gong, which the rig rings, and the windlass, which turns with the bars, are both on the south pier: the crowd goes by
##   on the north, between the pier and the corridor's wall
## In the rig's own space: +x across the road, +z to the pit, the floor at 0.

const Plan := preload("res://arena/arena_plan.gd")
const STATION := "drum_cauldron_arena_portcullis_rig"

## the parts: [which of the rig's meshes, its material, the box the part's triangles lie in]. (The fire bowls on the rig's piers
## are inside its lintel, where nobody sees them: left out)
const PARTS := {
	"stone": ["rig", "mat_voth_basalt", AABB(Vector3(-1.32, 0.17, -0.5), Vector3(0.56, 2.9, 0.84))],         # a pier
	"collar": ["rig", "mat_drum_crimson_plate", AABB(Vector3(-1.34, 2.8, -0.51), Vector3(0.6, 0.28, 0.86))],
	"steel": ["rig", "mat_drum_riveted_steel", AABB(Vector3(-1.4, 3.02, -0.53), Vector3(2.8, 0.36, 0.9))],   # the lintel
	"plaque": ["rig", "mat_plaque_drum_cauldron", AABB(Vector3(-0.6, 3.04, 0.32), Vector3(1.2, 0.32, 0.1))],
	"arm": ["rig", "mat_drum_forged_iron", AABB(Vector3(1.2, 2.2, 0.0), Vector3(0.42, 0.36, 0.5))],          # the gong's
	"axle": ["rig", "mat_drum_forged_iron", AABB(Vector3(-1.1, 1.3, 0.28), Vector3(0.12, 0.12, 0.28))],      # the windlass's
	"iron": ["grate", "mat_drum_forged_iron", AABB(Vector3(-0.64, -0.05, -0.05), Vector3(1.28, 0.1, 0.1))],  # a rail
	"bar": ["grate", "mat_drum_forged_iron", AABB(Vector3(0.22, -0.78, -0.04), Vector3(0.1, 1.68, 0.08))],
	"point": ["grate", "mat_voth_bronze", AABB(Vector3(0.22, -0.96, -0.04), Vector3(0.1, 0.22, 0.08))],
}

const LINTEL_H := 0.4
const SLOT := [-0.2, 0.06]        # the lintel's slot (z), and the planes of the two leaves in it
const LOWER_Z := -0.01
const UPPER_Z := -0.13
const BARS_W := 1.57              # a leaf's rails, each side of the middle
const N_BARS := 12                # as close as the rig's: 0.27 m apart
const LUG := 0.34                 # the lower leaf's lugs meet the upper leaf's foot, which is this high over the floor and
const UPPER_FOOT := 1.82          # this, the bars down
const FALL_X := 1.0               # the two cables' sheaves, each side of the middle
const SHEAVE := Vector2(5.36, 0.08)  # their middles over the floor, and their radius
const WHEEL := Vector3(1.93, 1.15, 0.32)  # the windlass's wheel, clear of the opening and under the gong: its middle (x, y), its radius

var rig: Node3D = null            # the station: its gong, its glow and its sound
var _lower: MeshInstance3D = null
var _upper: MeshInstance3D = null
var _falls: MeshInstance3D = null # the cables from the sheaves to the lower leaf, a metre long
var _crank: Node3D = null
var _src := {}
var _part := {}


## a gate that faces the pit with +z; `south` is +1 if +x is its south side, -1 if it is its north
static func make(south: float) -> Node3D:
	var gate := new()
	gate.rig = KratorHeroStationRig.make(STATION)
	gate.add_child(gate.rig)
	var model := gate.rig.find_child(STATION, true, false) as MeshInstance3D
	if model != null:
		gate._build(model, south)
	return gate


## the bars, drawn up this far: the upper leaf stands on its stops until the lower one's lugs come up to it
func draw_bars(up: float) -> void:
	if _lower == null:
		return
	_lower.position.y = up
	_upper.position.y = maxf(0.0, up - (UPPER_FOOT - LUG))
	_falls.scale.y = SHEAVE.x - 1.78 - up
	_crank.rotation.z = -up / WHEEL.z


func _build(model: MeshInstance3D, south: float) -> void:
	_crank = rig.call("take_pivot", "Pivot_WindlassCrank")
	_lower = rig.call("take_pivot", "Pivot_BasaltSlab") as MeshInstance3D
	_src = {"rig": model.mesh, "grate": _lower.mesh}
	var top := Plan.LINTEL + LINTEL_H
	var side := (Plan.PIER_IN + Plan.PIER_OUT) * 0.5
	var end := Plan.PIER_OUT + 0.06
	var m := {}
	for sx: float in [-1.0, 1.0]:
		_cut(m, "stone", _span(sx * Plan.PIER_IN, sx * Plan.PIER_OUT, 0.0, 0.18, -0.75, 0.59))
		_cut(m, "stone", _span(sx * Plan.PIER_IN, sx * Plan.PIER_OUT, 0.18, Plan.LINTEL, -0.47, 0.31))
		_cut(m, "collar", _span(sx * (Plan.PIER_IN - 0.02), sx * (Plan.PIER_OUT + 0.02), Plan.LINTEL - 0.22, Plan.LINTEL + 0.02, -0.49, 0.33))
		# the guides the leaves run in, one before the lower and one behind the upper, and the stop the upper one stands on
		for z0: float in [LOWER_Z + 0.045, UPPER_Z - 0.085]:
			_cut(m, "iron", _span(sx * (Plan.PIER_IN - 0.02), sx * (Plan.PIER_IN + 0.02), 0.0, Plan.LINTEL - 0.21, z0, z0 + 0.04))
		_cut(m, "iron", _span(sx * (Plan.PIER_IN - 0.05), sx * (Plan.PIER_IN + 0.02), UPPER_FOOT - 0.1, UPPER_FOOT, UPPER_Z - 0.04, UPPER_Z + 0.04))
		_cut(m, "steel", _span(sx * (BARS_W + 0.05), sx * end, Plan.LINTEL, top, SLOT[0], SLOT[1]))
		# the frame's posts, each stayed fore and aft
		_cut(m, "iron", _span(sx * (BARS_W + 0.05), sx * (BARS_W + 0.13), top, 5.39, SLOT[0] + 0.01, SLOT[1] - 0.01))
		for z: Array in [[SLOT[1] - 0.03, 0.29], [SLOT[0] + 0.03, -0.45]]:
			_beam(m, Vector3(sx * (BARS_W + 0.09), 4.9, z[0]), Vector3(sx * (BARS_W + 0.09), top - 0.01, z[1]), 0.06)
	_cut(m, "steel", _span(-end, end, Plan.LINTEL, top, SLOT[1], 0.35))
	_cut(m, "steel", _span(-end, end, Plan.LINTEL, top, -0.51, SLOT[0]))
	_move(m, "plaque", Vector3(0, top - 3.36 - 0.04, 0))
	# the frame's head: two rails, and between them a sheave over each cable and one that turns both down to the windlass
	for z2: float in [SLOT[1] - 0.01, SLOT[0] - 0.03]:
		_cut(m, "iron", _span(-south * (BARS_W + 0.15), south * (side + 0.12), 5.27, 5.39, z2, z2 + 0.04))
	for x: float in [-south * FALL_X, south * FALL_X, south * side]:
		_cut(m, "axle", _part_of("axle")["box"], Transform3D(Basis.from_scale(Vector3(SHEAVE.y / 0.046, SHEAVE.y / 0.046, 0.24)), Vector3(x, SHEAVE.x, LOWER_Z)) * Transform3D(Basis.IDENTITY, -(_part_of("axle")["box"] as AABB).get_center()))
	_beam(m, Vector3(-south * FALL_X, SHEAVE.x + SHEAVE.y, LOWER_Z), Vector3(south * side, SHEAVE.x + SHEAVE.y, LOWER_Z), 0.024)
	_beam(m, Vector3(south * (side + SHEAVE.y), SHEAVE.x, LOWER_Z), Vector3(south * (side + SHEAVE.y), top - 0.01, LOWER_Z), 0.024)
	# the south pier's: the windlass on its pit side, the gong on its outer one
	_move(m, "axle", Vector3(south * WHEEL.x + 1.04, WHEEL.y - 1.36, 0))
	_crank.position = Vector3(south * WHEEL.x, WHEEL.y, 0.58)
	var out := Plan.PIER_OUT - 1.3
	_move(m, "arm", Vector3(out, 0, 0), south < 0.0)
	var bell := rig.find_child("Pivot_BellYoke", true, false) as Node3D
	var arm := Node3D.new()
	arm.transform = Transform3D(Basis(Vector3.UP, 0.0 if south > 0.0 else PI), Vector3(south * (bell.position.x + out), bell.position.y, bell.position.z))
	bell.position = Vector3.ZERO
	bell.get_parent().remove_child(bell)
	arm.add_child(bell)
	model.add_child(arm)
	(rig.find_child("Socket_EmberGlow", true, false) as Node3D).position.y = top
	model.mesh = _finish(m)
	# the leaves
	var low := {}
	var high := {}
	for y: float in [0.3, 1.02, 1.74]:
		_cut(low, "iron", _span(-BARS_W, BARS_W, y - 0.04, y + 0.04, LOWER_Z - 0.04, LOWER_Z + 0.04))
		_cut(high, "iron", _span(-BARS_W, BARS_W, y + UPPER_FOOT - 0.3, y + UPPER_FOOT - 0.22, UPPER_Z - 0.04, UPPER_Z + 0.04))
	for k in range(N_BARS):
		var bx := (BARS_W - 0.04) * (2.0 * float(k) / float(N_BARS - 1) - 1.0)
		_cut(low, "bar", _span(bx - 0.024, bx + 0.024, 0.26, 1.9, LOWER_Z - 0.024, LOWER_Z + 0.024))
		_cut(high, "bar", _span(bx - 0.024, bx + 0.024, UPPER_FOOT, Plan.LINTEL + 0.02, UPPER_Z - 0.024, UPPER_Z + 0.024))
		# (the rig's points are wide end down: turned over)
		_cut(low, "point", _span(-0.032, 0.032, -0.09, 0.09, -0.032, 0.032), Transform3D(Basis(Vector3.BACK, PI), Vector3(bx, Plan.BARS_POINT + 0.09, LOWER_Z)))
	for sx2: float in [-1.0, 1.0]:
		_cut(low, "iron", _span(sx2 * 1.3, sx2 * 1.4, LUG - 0.08, LUG, UPPER_Z - 0.04, LOWER_Z - 0.03))
	_lower.mesh = _finish(low)
	_lower.position = Vector3.ZERO
	_upper = MeshInstance3D.new()
	_upper.name = "UpperLeaf"
	_upper.mesh = _finish(high)
	model.add_child(_upper)
	var rope := {}
	for x2: float in [-FALL_X, FALL_X]:
		_beam(rope, Vector3(x2 - south * SHEAVE.y, 0, 0), Vector3(x2 - south * SHEAVE.y, -1, 0), 0.024)
	_falls = MeshInstance3D.new()
	_falls.name = "Cables"
	_falls.mesh = _finish(rope)
	_falls.position = Vector3(0, SHEAVE.x, LOWER_Z)
	model.add_child(_falls)
	# (the rig's collider is one block, which fills the gateway: here each pier, the lintel and each leaf has its own)
	for b: Node in rig.find_children("*", "StaticBody3D", true, false):
		b.free()
	_solid(model, [_span(-Plan.PIER_OUT, -Plan.PIER_IN, 0.0, Plan.LINTEL, -0.47, 0.31), _span(Plan.PIER_IN, Plan.PIER_OUT, 0.0, Plan.LINTEL, -0.47, 0.31),
		_span(-end, end, Plan.LINTEL, top, -0.51, 0.35)])
	_solid(_lower, [_lower.mesh.get_aabb()])
	_solid(_upper, [_upper.mesh.get_aabb()])
	draw_bars(0.0)
	_src.clear()
	_part.clear()


static func _span(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> AABB:
	return AABB(Vector3(minf(x0, x1), y0, z0), Vector3(absf(x1 - x0), y1 - y0, z1 - z0))


static func _solid(host: Node3D, boxes: Array) -> void:
	var body := StaticBody3D.new()
	for b: AABB in boxes:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = b.size
		cs.shape = shape
		cs.position = b.get_center()
		body.add_child(cs)
	host.add_child(body)


# ---------------------------------------------------------------------------- cutting the rig's parts

## a part's triangles, three corners each, and the box they fill: {mat, box, v, n, t, uv}
func _part_of(nm: String) -> Dictionary:
	if _part.has(nm):
		return _part[nm]
	var mesh: Mesh = _src[PARTS[nm][0]]
	var inside: AABB = PARTS[nm][2]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t: Array[Plane] = []
	var uv := PackedVector2Array()
	var mat: Material = null
	for si in range(mesh.get_surface_count()):
		if mesh.surface_get_material(si).resource_name != String(PARTS[nm][1]):
			continue
		mat = mesh.surface_get_material(si)
		var a := mesh.surface_get_arrays(si)
		var av: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var at: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for k in range(0, ix.size(), 3):
			if not (inside.has_point(av[ix[k]]) and inside.has_point(av[ix[k + 1]]) and inside.has_point(av[ix[k + 2]])):
				continue
			for i: int in [ix[k], ix[k + 1], ix[k + 2]]:
				v.append(av[i])
				n.append((a[Mesh.ARRAY_NORMAL] as PackedVector3Array)[i])
				t.append(Plane(at[i * 4], at[i * 4 + 1], at[i * 4 + 2], at[i * 4 + 3]))
				uv.append((a[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[i])
	assert(not v.is_empty(), "arena_gate: the rig has no part '%s'" % nm)
	var box := AABB(v[0], Vector3.ZERO)
	for p: Vector3 in v:
		box = box.expand(p)
	_part[nm] = {"mat": mat, "box": box, "v": v, "n": n, "t": t, "uv": uv}
	return _part[nm]


## a part cut to the box `to` (then placed by `xf`) and added to `m`. Each corner keeps its distance from the end of the part it
## is at: the bevels stay as they are, only the length between the ends changes, and the map runs on along it at its scale.
## `flip`: turned over, left to right
func _cut(m: Dictionary, nm: String, to: AABB, xf: Transform3D = Transform3D.IDENTITY, flip: bool = false) -> void:
	var p := _part_of(nm)
	var from: AABB = p["box"]
	var more := to.size - from.size
	if not m.has(p["mat"]):
		m[p["mat"]] = SurfaceTool.new()
		(m[p["mat"]] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	var st: SurfaceTool = m[p["mat"]]
	var over := Vector3(-1, 1, 1) if flip else Vector3.ONE
	var turn := xf.basis.inverse().transposed()
	var v: PackedVector3Array = p["v"]
	var uv: PackedVector2Array = p["uv"]
	for k in range(0, v.size(), 3):
		# how the map runs over this triangle: its u and v a metre
		var a := v[k + 1] - v[k]
		var b := v[k + 2] - v[k]
		var nn := a.cross(b)
		var ga := b.cross(nn) / nn.length_squared()
		var gb := nn.cross(a) / nn.length_squared()
		var da := uv[k + 1] - uv[k]
		var db := uv[k + 2] - uv[k]
		for i: int in ([k, k + 2, k + 1] if flip else [k, k + 1, k + 2]):
			var grown := Vector3.ZERO
			for ax in range(3):
				if v[i][ax] - from.position[ax] > from.size[ax] * 0.5:
					grown[ax] = more[ax]
			var ta: Plane = p["t"][i]
			var tn := xf.basis * (ta.normal * over)
			st.set_normal((turn * ((p["n"][i] as Vector3) * over)).normalized())
			st.set_tangent(Plane(tn.normalized(), -ta.d if flip else ta.d))
			st.set_uv(uv[i] + da * ga.dot(grown) + db * gb.dot(grown))
			st.add_vertex(xf * ((v[i] - from.position + to.position + grown) * over))


## a part as it is, moved
func _move(m: Dictionary, nm: String, by: Vector3, flip: bool = false) -> void:
	var box: AABB = _part_of(nm)["box"]
	_cut(m, nm, AABB(box.position + by, box.size), Transform3D.IDENTITY, flip)


## a square iron bar from a to b
func _beam(m: Dictionary, a: Vector3, b: Vector3, thick: float) -> void:
	var y := (b - a).normalized()
	var z := Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT
	var x := y.cross(z).normalized()
	_cut(m, "iron", AABB(Vector3(-thick, 0, -thick) * 0.5 - Vector3(0, a.distance_to(b) * 0.5, 0), Vector3(thick, a.distance_to(b), thick)),
		Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5))


static func _finish(m: Dictionary) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for mat: Material in m:
		(m[mat] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)
	return mesh
