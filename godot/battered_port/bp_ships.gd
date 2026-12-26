extends Node3D
## Bè-tõ-pò's moving craft, drawn from the sim (bp_sim_layer.gd): the four trade lines' ships in the Kettle and the
## vault (the Ring Sea kit's hulls, data/vehicles ringsea), the Censorate's cutter while a landing is on, and the six
## carters' hand carts on the rim (krator/wheeled.gd trailers hitched behind their carters; the cart meshes are the
## carts-sleds collection's, drawn only when that pack is present: a fresh worktree has it as an LFS pointer).
## Headless: nothing is drawn, the carts' wheeled states are still stepped (the tests read them).

const VehiclesLoader := preload("res://krator/vehicles_loader.gd")
const KWheeled := preload("res://krator/wheeled.gd")
const SHIP_COL := "ringsea"
const CART_COL := "carts-sleds"
const CUTTER_KEY := "vothJunk"
const CART_KEYS := ["handcart", "hand_cart", "barrow", "cart"]

var sim: Node3D = null
var loader: RefCounted = null
var drawing := false
var hulls := {}                # ship id -> Node3D
var cutter: Node3D = null
var cart_nodes := {}           # cart index -> Node3D
var cart_states := {}          # cart index -> KWheeled trailer state
var cart_key := ""
var missing: Array = []


func setup(p_sim: Node3D) -> void:
	sim = p_sim
	name = "BpShips"
	drawing = DisplayServer.get_name() != "headless" and sim.get("crowd") != null
	for ct_v: Variant in (sim.get("carts") as Array):
		cart_states[int((ct_v as Dictionary)["i"])] = KWheeled.new_trailer(2.2, 0.45, 1.1)
	if not drawing:
		return
	loader = VehiclesLoader.new()
	if not bool(loader.call("ensure_collection", SHIP_COL)):
		missing.append(SHIP_COL)
	if bool(loader.call("ensure_collection", CART_COL)):
		for k: String in CART_KEYS:
			if not (loader.call("get_proto", CART_COL, k) as Dictionary).is_empty():
				cart_key = k
				break
	if cart_key == "":
		missing.append(CART_COL)


func _node_for(col: String, key: String) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	if loader == null:
		return root
	var proto: Dictionary = loader.call("get_proto", col, key)
	for s_v: Variant in (proto.get("surfaces", []) as Array):
		var s: Dictionary = s_v
		var mi := MeshInstance3D.new()
		mi.mesh = s.get("array_mesh")
		if s.get("material") != null:
			mi.material_override = s["material"]
		root.add_child(mi)
	return root


func _sea_y() -> float:
	return 0.0


func frame(dt: float) -> void:
	var t: float = float(sim.get("clock_min"))
	# the carts: their trailers follow the pose the sim gives (the hitch at the carter's hands)
	for ct_v: Variant in (sim.get("carts") as Array):
		var ct: Dictionary = ct_v
		var i: int = int(ct["i"])
		var cp: Dictionary = sim.call("cart_pose", ct, t)
		var p2: Vector2 = cp["pos"]
		var h2: Vector2 = (cp["hand"] as Vector2).move_toward(p2, 0.6)
		var hitch := Vector3(h2.x, float(sim.call("height_at", p2.x, p2.y)), h2.y)
		var st: Dictionary = cart_states[i]
		if KWheeled.needs_seat(st, hitch):
			KWheeled.seat(st, hitch, float(cp["yaw"]))
		else:
			KWheeled.step(st, hitch, dt, float(cp["yaw"]))
		if drawing and cart_key != "":
			if not cart_nodes.has(i):
				cart_nodes[i] = _node_for(CART_COL, cart_key)
			KWheeled.pose_node(st, cart_nodes[i], {}, Callable(sim, "height_at"))
	if not drawing:
		return
	var seen := {}
	for sh_v: Variant in (sim.get("ships") as Array):
		var sh: Dictionary = sh_v
		var po: Dictionary = sim.call("_ship_pos", sh, t)
		var id := str(sh["id"])
		if not bool(po.get("on", false)):
			continue
		seen[id] = true
		if not hulls.has(id):
			hulls[id] = _node_for(SHIP_COL, str(sh["rs_key"]))
		var n: Node3D = hulls[id]
		var p: Vector2 = po["pos"]
		n.position = Vector3(p.x, _sea_y(), p.y)
		n.rotation = Vector3(0.0, float(po["yaw"]), 0.0)
		n.visible = true
	for id2: String in hulls.keys():
		if not seen.has(id2):
			(hulls[id2] as Node3D).queue_free()
			hulls.erase(id2)
	var cp2: Dictionary = sim.call("cutter_pose")
	if bool(cp2.get("on", false)):
		if cutter == null:
			cutter = _node_for(SHIP_COL, CUTTER_KEY)
		var q: Vector2 = cp2["pos"]
		cutter.position = Vector3(q.x, _sea_y(), q.y)
		cutter.rotation = Vector3(0.0, float(cp2["yaw"]), 0.0)
		cutter.visible = true
	elif cutter != null:
		cutter.visible = false


func report() -> Dictionary:
	return {"drawing": drawing, "hulls": hulls.size(), "cutter": cutter != null and cutter.visible, "carts": cart_states.size(), "cart_mesh": cart_key, "missing": missing}
