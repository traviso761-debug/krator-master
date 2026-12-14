extends RefCounted
## An isle town's moored craft (settlements/isle-demo src/60 and 61): the plan's vessels at their harbours (the fishing
## fleet at the fish dock, the war canoes and the foreign hulls at the quays) and the trade landing's berths, drawn from
## the Ring Sea kit's hulls (godot/data/vehicles/ringsea.glb, krator/vehicles_loader.gd) on the sea at 0 m. A hull the
## pack lacks is counted, never drawn as a box. Each hull gets a box collider for its hull below the deck, so the walker
## stands on a moored canoe and does not walk through it. The sim's moving canoes (the line to Valapo) are its own.

const VehiclesLoader := preload("res://krator/vehicles_loader.gd")
const COL := "ringsea"

var loader: RefCounted = null
var root: Node3D = null
var stats := {"hulls": 0, "berths": 0, "missing": [], "colliders": 0}
var nodes := {}          # vessel id -> Node3D
var shapes := {}         # vessel id -> its hull's CollisionShape3D


func build(parent: Node3D, laid: Dictionary) -> void:
	root = Node3D.new()
	root.name = "Harbour"
	parent.add_child(root)
	loader = VehiclesLoader.new()
	if not bool(loader.call("ensure_collection", COL)):
		(stats["missing"] as Array).append(COL)
		return
	var body := StaticBody3D.new()
	body.name = "HullCollision"
	root.add_child(body)
	for v_v: Variant in (laid.get("vessels", []) as Array):
		var v: Dictionary = v_v
		if _place(v, body):
			stats["hulls"] += 1
	for L_v: Variant in (laid.get("landings", []) as Array):
		for b_v: Variant in ((L_v as Dictionary).get("berths", []) as Array):
			if _place(b_v as Dictionary, body):
				stats["berths"] += 1


func _place(v: Dictionary, body: StaticBody3D) -> bool:
	var key := str(v["key"])
	var proto: Dictionary = loader.call("get_proto", COL, key)
	if proto.is_empty():
		if not (stats["missing"] as Array).has(key):
			(stats["missing"] as Array).append(key)
		return false
	var n := Node3D.new()
	n.name = str(v.get("id", key)).replace(".", "_")
	for s_v: Variant in (proto.get("surfaces", []) as Array):
		var s: Dictionary = s_v
		var mi := MeshInstance3D.new()
		mi.mesh = s.get("array_mesh")
		if s.get("material") != null:
			mi.material_override = s["material"]
		mi.visibility_range_end = 1400.0
		n.add_child(mi)
	n.position = Vector3(float(v["x"]), 0.0, float(v["z"]))
	n.rotation = Vector3(0.0, float(v.get("heading", 0.0)), 0.0)
	root.add_child(n)
	nodes[str(v.get("id", key))] = n
	# the hull below the deck: its length and beam off the record (the plan's L and B), half a metre over the water
	var aabb := AABB()
	var first := true
	for c in n.get_children():
		var mi2 := c as MeshInstance3D
		if mi2 != null and mi2.mesh != null:
			aabb = mi2.mesh.get_aabb() if first else aabb.merge(mi2.mesh.get_aabb())
			first = false
	if not first:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		var deck: float = clampf(aabb.position.y + aabb.size.y * 0.22, 0.4, 2.2)
		bs.size = Vector3(aabb.size.x * 0.8, deck + 0.6, aabb.size.z * 0.8)
		cs.shape = bs
		var c0: Vector3 = aabb.get_center()
		cs.transform = Transform3D(Basis(Vector3.UP, float(v.get("heading", 0.0))), n.position + Vector3(c0.x, deck * 0.5 - 0.3, c0.z).rotated(Vector3.UP, float(v.get("heading", 0.0))))
		body.add_child(cs)
		shapes[str(v.get("id", key))] = cs
		stats["colliders"] += 1
	return true


## a berth's hull in or out (the sim's sea trade: a ship away is not moored; its collider goes with it)
func set_moored(id: String, on: bool) -> void:
	if nodes.has(id):
		(nodes[id] as Node3D).visible = on
	if shapes.has(id):
		(shapes[id] as CollisionShape3D).disabled = not on
