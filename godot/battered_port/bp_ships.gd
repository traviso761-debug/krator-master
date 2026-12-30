extends Node3D
## Bè-tõ-pò's moving craft, drawn from the sim (bp_sim_layer.gd): the four trade lines' ships in the Kettle and the
## vault (the Ring Sea kit's hulls, data/vehicles ringsea), the Censorate's cutter while a landing is on, and the six
## carters' hand carts on the rim (the carts-sleds collection's, on krator/wheeled.gd). A pack that is only an LFS pointer,
## as in a fresh worktree, is named in report()["missing"], and what is in it is not drawn. Headless: nothing is drawn; how a
## cart is led and where it stands are static functions, for the tests and the bake (tools/bake_battered_port_legs.gd).

const VehiclesLoader := preload("res://krator/vehicles_loader.gd")
const KWheeled := preload("res://krator/wheeled.gd")
const SHIP_COL := "ringsea"
const CART_COL := "carts-sleds"
const CUTTER_KEY := "vothJunk"

## the hand cart as it is made, in metres: it faces -Z, its origin is on the ground under its middle, and its one axle is behind that
const CART_KEY := "hl_rep_hand_cart"
const CART_HUB := Vector3(0.58, 0.419, 0.755)     # a wheel's; the other wheel is across from it
const CART_BODY := 0.51                           # what is further out from its middle than this is wheel
const CART_GRIP := Vector3(0.0, 0.158, -1.282)    # between the hands of who pulls it, 7 cm from the ends of its shafts
const CART_DOWN := 0.037                          # how high that is when those ends are on the ground
const CART_ON := 0.03                             # (and so much is left between them and the ground: the town's floors are looked up to 2 cm)
const CART_BAR := 2.054                           # from there to the axle
const CART_DECK := Vector3(0.0, 0.629, 0.55)      # the middle of its deck
const CART_RIG := {"yaw_offset": PI, "axle_fwd": -CART_HUB.z, "track": CART_HUB.x * 2.0, "radius": CART_HUB.y,
	"hitch_fwd": -CART_GRIP.z, "hitch_y": CART_GRIP.y, "lean": true, "pitch_max": 1.2}
## its edges, two ends to a line, on its right: the wheel at its hub and higher up, the deck, a shaft (the left has the same across from
## them); and one end of each that goes from side to side: the tail, the front, the axle
const CART_SIDE := [Vector3(0.644, 0.419, 0.336), Vector3(0.644, 0.419, 1.174), Vector3(0.62, 0.719, 0.465), Vector3(0.62, 0.719, 1.045),
	Vector3(0.5, 0.59, -0.246), Vector3(0.5, 0.59, 1.355), Vector3(0.325, 0.6, -0.246), Vector3(0.325, 0.126, -1.355)]
const CART_ACROSS := [Vector3(0.5, 0.59, 1.355), Vector3(0.5, 0.59, -0.246), Vector3(0.644, 0.419, 0.755)]
const CART_RIM := [-0.36, -0.18, 0.0, 0.18, 0.36] # the lower half of a wheel is looked at so far behind and before its hub
const CART_KERB := 0.1                            # and may stand so deep in the edge of a step
const HANDS := Vector2(0.06, 0.93)                # between the fists in the clip `pull_handcart`: so far behind who walks, and so high (a man's 5 cm higher, a woman's lower)
const CART_LAID := 0.4                            # its shafts are laid down so far behind who pulled it, clear of their feet
const LIFT_S := 0.4                               # seconds to take them up or lay them down
const LAID_MIN := 0.2                             # game minutes, in which they are laid down at 1x (for `there_and_on`)
const CART_SEEN := 185.0                          # m (as Skywatch's are)

var sim: Node3D = null
var loader: RefCounted = null
var drawing := false
var hulls := {}                # ship id -> Node3D
var cutter: Node3D = null
var carts: Array = []          # {node, rig, trailer (its KWheeled state), up (how far its shafts are lifted, 0 to 1)}, one to each of the sim's
var missing: Array = []


func setup(p_sim: Node3D) -> void:
	sim = p_sim
	name = "BpShips"
	drawing = DisplayServer.get_name() != "headless" and sim.get("crowd") != null
	if not drawing:
		return
	loader = VehiclesLoader.new()
	if not bool(loader.call("ensure_collection", SHIP_COL)):
		missing.append(SHIP_COL)
	var proto := cart_proto()
	if proto.is_empty():
		missing.append(CART_COL)
		return
	var made := cart_node(proto)
	for ct: Dictionary in sim.get("carts"):
		var n: Node3D = made.duplicate()
		n.name = "Cart_%d" % int(ct["i"])
		add_child(n)
		var rig := CART_RIG.duplicate()
		rig["wheels"] = KWheeled.rig_of(n, PI)["wheels"]
		carts.append({"node": n, "rig": rig, "trailer": new_cart(), "up": 0.0})
	made.free()


## the hand cart out of its pack, {} where that is not here (nothing else of the pack is made ready)
static func cart_proto() -> Dictionary:
	var of := VehiclesLoader.new()
	of.only_protos = {"%s:%s#0" % [CART_COL, CART_KEY]: true}
	return of.get_proto(CART_COL, CART_KEY)


## the hand cart in the parts that move, each wheel about its hub, with the box on its deck that Skywatch's has for its load
static func cart_node(proto: Dictionary) -> Node3D:
	var root := Node3D.new()
	for part: String in ["Body", "Pivot_Wheel_L", "Pivot_Wheel_R"]:
		var n := Node3D.new()
		var side: float = {"Body": 0.0, "Pivot_Wheel_L": -1.0, "Pivot_Wheel_R": 1.0}[part]     # (it faces -Z: its right is +x)
		n.name = part
		n.position = CART_HUB * Vector3(side, absf(side), absf(side))
		root.add_child(n)
		for s: Dictionary in proto["surfaces"]:
			var A: Array = (s["arrays"] as Array).duplicate()
			var V := (A[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()     # (moved below; the pack's own stays as it is)
			var I: PackedInt32Array = A[Mesh.ARRAY_INDEX] if A[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array(range(V.size()))
			var its := PackedInt32Array()
			for t in range(0, I.size(), 3):
				var x := (V[I[t]].x + V[I[t + 1]].x + V[I[t + 2]].x) / 3.0
				if (signf(x) if absf(x) > CART_BODY else 0.0) == side:
					its.append_array(I.slice(t, t + 3))
			if its.is_empty():
				continue
			for i in V.size():
				V[i] -= n.position
			A[Mesh.ARRAY_VERTEX] = V
			A[Mesh.ARRAY_INDEX] = its
			var mi := MeshInstance3D.new()
			mi.mesh = ArrayMesh.new()
			(mi.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
			mi.material_override = s["material"]
			n.add_child(mi)
	load("res://skywatch/sw_sim_layer.gd").call("_add_handcart_box", root.get_node("Body"), CART_DECK, {})
	return root


static func new_cart() -> Dictionary:
	return KWheeled.new_trailer(sqrt(CART_BAR * CART_BAR - pow(HANDS.y - CART_HUB.y, 2.0)), CART_HUB.y, CART_HUB.x * 2.0)


## a cart after its carter, who is at `who` on the plan and looks along `yaw`: its shafts are in their hands, or only `up` of the way there from
## the ground (0 to 1), and the cart rolls back a step as they are laid down. `ground` is the floor's height at x and z. At first, and when they
## have jumped, it is set down along `heading`
static func lead_cart(trailer: Dictionary, who: Vector2, yaw: float, heading: float, up: float, ground: Callable, dt: float, fists := HANDS) -> void:
	var at := who - Vector2(sin(yaw), cos(yaw)) * lerpf(CART_LAID, fists.x, up)
	var under := float(ground.call(at.x, at.y))
	var hands := float(ground.call(who.x, who.y)) + fists.y
	var down := under + CART_DOWN
	var hitch := Vector3(at.x, lerpf(down, hands, up), at.y)
	if KWheeled.needs_seat(trailer, hitch):
		KWheeled.seat(trailer, hitch, heading)
	# how far behind the hands the axle is, on the plan: on a slope the shafts stand steeper, and reach less far
	var axle: Vector3 = trailer["pos"]
	var m := (under - float(ground.call(axle.x, axle.z))) / maxf(Vector2(axle.x, axle.z).distance_to(at), 0.1)
	var c := hands - under - CART_HUB.y
	trailer["length"] = (sqrt(maxf(CART_BAR * CART_BAR * (1.0 + m * m) - c * c, 0.0)) - m * c) / (1.0 + m * m)
	KWheeled.step(trailer, hitch, dt)
	if up < 1.0:
		# (one of its shafts lies on the ground, with its end or, over the edge of a step, further up, and neither is in it, however the cart
		# tips and leans where it stands now)
		trailer["hitch"] = Vector3(at.x, down, at.y)
		var pose := KWheeled.node_transform(trailer, CART_RIG, ground)
		var deep := -INF
		for side: float in [-1.0, 1.0]:
			for k in 13:
				var on: Vector3 = (CART_SIDE[-1] as Vector3).lerp(CART_SIDE[-2], k / 12.0) * Vector3(side, 1.0, 1.0)
				var q := pose * on
				deep = maxf(deep, (float(ground.call(q.x, q.z)) - q.y) * (CART_HUB.z - CART_GRIP.z) / (CART_HUB.z - on.z))
		trailer["hitch"] = Vector3(at.x, lerpf(down + deep + CART_ON, hands, up), at.y)


## a cart's legs from where it stands to one point and on to another, as a trip of the sim's has them (bp_sim_layer.gd `_cart_trip`) but with
## only LAID_MIN between them, [] when there is no way. For the tests and the bake, as what follows
static func there_and_on(sim: Node3D, from: Vector2, to: Vector2, on: Vector2) -> Array:
	var a: Dictionary = sim.call("_cart_leg", from, to, 0.0)
	var b: Dictionary = {} if a.is_empty() else sim.call("_cart_leg", a["end"], on, float(a["t1"]) + LAID_MIN)
	return [] if b.is_empty() else [a, sim.call("_turn_cart", {"bay": from, "legs": [a]}, b)]


## a cart led over some legs from t0 to t1 as it is drawn when the clock runs at 1x, `pace` metres of its carter's way at a time: `look` is
## given where it is (its node's transform) and its pose (`cart_pose`) at each, and says whether that is enough
static func walk_cart(sim: Node3D, legs: Array, t0: float, t1: float, pace: float, look: Callable) -> void:
	var ct := {"legs": legs, "bay": legs[0]["pts"][0]}
	var trailer := new_cart()
	var ground := Callable(sim, "rim_y")
	var up := 1.0 if sim.call("cart_pose", ct, t0)["led"] else 0.0
	var t := t0
	while t <= t1:
		var cp: Dictionary = sim.call("cart_pose", ct, t)
		cp["at"] = t
		var mins := pace / float(sim.CART_M_MIN if cp["moving"] else sim.CART_HAND * PI / sim.CART_TURN_MIN)
		var s := mins / KGamePace.game_min_per_s()
		up = move_toward(up, 1.0 if cp["led"] else 0.0, s / LIFT_S)
		lead_cart(trailer, cp["hand"], float(cp["face"]), float(cp["yaw"]), smoothstep(0.0, 1.0, up), ground, s)
		if look.call(KWheeled.node_transform(trailer, CART_RIG, ground), cp):
			return
		t += mins


## does a cart where it stands cut into what the town was built of (`footing`, a KTownFooting), or has it a wheel in water or on a step
static func cart_cuts(at: Transform3D, footing: RefCounted) -> bool:
	var over := Vector3(-1.0, 1.0, 1.0)
	for i in range(0, CART_SIDE.size(), 2):
		if footing.across(at * CART_SIDE[i], at * CART_SIDE[i + 1]) or footing.across(at * (CART_SIDE[i] * over), at * (CART_SIDE[i + 1] * over)):
			return true
	if CART_ACROSS.any(func(p: Vector3) -> bool: return footing.across(at * p, at * (p * over))):
		return true
	for z: float in CART_RIM:
		var rim := CART_HUB + Vector3(0.0, -sqrt(CART_HUB.y * CART_HUB.y - z * z), z)
		for p: Vector3 in [at * rim, at * (rim * over)]:
			if not footing.dry_at(Vector2(p.x, p.z)) < p.y + CART_KERB:         # (NAN in water)
				return true
	return false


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


# a hull at (p, yaw) on the sea: at _sea_y, or, where the FFT sea draws the open water (krator/water_fx/ksea_fft.gd, the
# licensed add-on, when bp_flora's KratorWorld.build made one), riding its waves, pitched and rolled to them
func _place_hull(n: Node3D, p: Vector2, yaw: float) -> void:
	n.position = Vector3(p.x, _sea_y(), p.y)
	n.rotation = Vector3(0.0, yaw, 0.0)
	if not n.is_inside_tree() or not KSeaFFT.any(n.get_tree()):
		return
	if not n.has_meta("k_half"):
		var box := AABB()
		var first := true
		for mi in n.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = (mi as MeshInstance3D).get_aabb()
			b = (n.global_transform.affine_inverse() * (mi as MeshInstance3D).global_transform) * b
			box = b if first else box.merge(b)
			first = false
		n.set_meta("k_half", Vector2(maxf(0.5, box.size.z * 0.4), maxf(0.4, box.size.x * 0.4)) if not first else Vector2(4.0, 1.2))
	var hf: Vector2 = n.get_meta("k_half")
	var g := n.global_transform
	n.global_transform = KSeaFFT.float_pose(n.get_tree(), g, g.origin.y, hf.x, hf.y)


func frame(dt: float) -> void:
	if not drawing:
		return
	var t: float = float(sim.get("clock_min"))
	_carts(t, dt)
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
		_place_hull(n, p, float(po["yaw"]))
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
		_place_hull(cutter, q, float(cp2["yaw"]))
		cutter.visible = true
	elif cutter != null:
		cutter.visible = false


## the carts that are near enough to be seen: each behind its carter where the sim has them, on the floor as it is drawn. A cart that is led is
## not drawn without its carter (there are bodies only for those near by); one that stands has its shafts on the ground
func _carts(t: float, dt: float) -> void:
	var viewer: Vector3 = sim.get("_viewer")
	var bodies: Dictionary = sim.get("_slot_to_cit")
	var npcs: Array = sim.get("crowd").get("npcs")
	var ground := Callable(sim, "rim_y")
	for i in carts.size():
		var ct: Dictionary = sim.get("carts")[i]
		var cp: Dictionary = sim.call("cart_pose", ct, t)
		var who: Vector2 = cp["hand"]
		var c: Dictionary = carts[i]
		var n: Node3D = c["node"]
		var slot: Variant = bodies.find_key(str(ct["carter"]))
		n.visible = who.distance_to(Vector2(viewer.x, viewer.z)) < CART_SEEN and (not bool(cp["led"]) or slot != null)
		if not n.visible:
			continue
		c["up"] = move_toward(float(c["up"]), 1.0 if bool(cp["led"]) and bool(sim.get("time_moves")) else 0.0, dt / LIFT_S)
		var up := smoothstep(0.0, 1.0, float(c["up"]))
		lead_cart(c["trailer"], who, float(cp["face"]), float(cp["yaw"]), up, ground, dt, HANDS.lerp(_fists(npcs[slot]["fig"]), up) if slot != null else HANDS)
		KWheeled.pose_node(c["trailer"], n, c["rig"], ground)


## between the fists of one of the crowd's people, as they are posed: so far behind them, and so high
static func _fists(fig: KCharFigure) -> Vector2:
	var at := Vector3.ZERO
	for side: String in ["Left", "Right"]:
		at += (fig.skeleton.transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(side + "Hand")) * fig._grip_t(side[0])).origin * 0.5
	return Vector2(-at.z, at.y)


func report() -> Dictionary:
	return {"drawing": drawing, "hulls": hulls.size(), "cutter": cutter != null and cutter.visible, "carts": carts.size(), "missing": missing}
