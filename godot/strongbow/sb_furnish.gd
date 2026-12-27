extends Node3D
## WHAT STANDS IN THE HOUSES' ROOMS: Strongbow's town and its farms (the owner, 2026-12-23: "wire in town, hamlet and arcology
## interiors"; the hamlet: "Strongbow's farms"). sb_homes.gd stands the page's own kit, hollow: rooms, stairs, doors, floors. This
## furnishes them with the Xanadu furnisher (xanadu/xa_furnish.gd: a table a room kind, clear of its doors, flights and hearths),
## and lights them by the shared lamp pool (krator/lamp_pool.gd).
##   - A house is furnished as the eye comes within NEAR of its walls, a house a frame, and cleared past DROP: three thousand rooms
##     drawn at once would cost more than the town. The plan is by the house's id, so it comes back as it was.
##   - A lamp a lamp the plan lays, and a low glow a hearth, each in its own room: seen from in it, through its doors to the next,
##     and from the street only by a street door.
##   - By day each room has its windows' light, a soft white fill: the kit's windows let none in, and at noon the rooms were black.
##   - The bazaars, tanks, hulls, shacks, silos, the bath house and the tower have rooms the furnisher lays no lamp in, or (round and small) nothing:
##     a lantern hangs in each, over a low table in a bare one. The open sheds have no rooms.
## In the frame of the node it is added to (sb_homes.gd's own).

const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const SbRooms := preload("res://strongbow/sb_rooms.gd")
const NEAR := 30.0                    # from a house's walls, metres
const DROP := 46.0
const VIS := 40.0
## the arcology's rooms (sb_rooms.gd): a room at a time on the eye's own storey, a gallery on the storeys next to it too
const ROOM_NEAR := 14.0
const ROOM_DROP := 21.0
const ON_STOREY := Vector2(-0.8, 3.4)  # the eye over a room's floor
const BY_STOREY := Vector2(-4.6, 7.2)
const TICK := 0.2
## a room's daylight
const DAY := {"amp": 1.2, "color": "#f6f8ff", "reach": 1.1, "least": 4.5, "up": 0.6}      # reach: of the room's longer side; up: of its height
## its hours, morning and afternoon: the lamps' clock (krator/atmos.gd lit) runs from noon to noon
const DAY_HOURS := [[30.0, 36.5], [11.5, 18.8]]
## a hearth's glow, as XaFurnish.LAMPS: height over its base, strength, colour, reach, lit hours (0, 0: always), out in front
const HEARTHS := {"xanadu_common_hearth": [0.55, 0.75, "#ffd2a0", 5.0, [0.0, 0.0], 0.5], "xanadu_court_hearth": [0.6, 0.85, "#ffd2a0", 6.0, [0.0, 0.0], 0.6]}

var lots: Array = []                  # the hollow houses
var stood := {}                       # a lot's index -> its furniture's node
var pool: KratorLampPool = null
var stats := {"houses": 0, "shut": 0, "laid": 0, "cleared": 0, "worst_ms": 0.0}
var _plans := {}                      # the standing houses' plans, by index
var _fz: RefCounted = null
var _wait := 0.0


static func has_pack() -> bool:
	return FileAccess.file_exists(XaFurnish.PACK_DIR + "/catalog-props.glb") or FileAccess.file_exists("res://data/vehicles/catalog-props.glb")


## a house's furniture, lamps and lit rooms: {records, beds, dropped, lamps, rooms}, in the lot's own host frame; empty when shut
static func plan(L: Dictionary) -> Dictionary:
	if L.has("storey"):
		var p := SbRooms.plan(L)
		p["lamps"].append_array(lamps_of((p["records"] as Array).filter(func(r: Dictionary) -> bool: return str(r.get("layer", "")) != "ceiling")))
		if bool(L.get("window", false)):
			p["lamps"].append_array(daylight(p["rooms"]))
		return p
	var key := str(L["key"])
	if not XaRooms.walkable(key, int(L.get("v", 0))):
		return {}
	var out := XaFurnish.plan_lot(L)
	out["rooms"] = rooms_of(L)
	out["lamps"] = lamps_of(out["records"]) + daylight(out["rooms"])
	if XaRooms.SCRAP_OPEN.has(key):
		_lanterns(out)
	return out


## a lantern hung in each room without a lamp, the brighter the higher it hangs, a low table under it in one with nothing at all
static func _lanterns(p: Dictionary) -> void:
	for R: Dictionary in p["rooms"]:
		var id := str(R["id"])
		var P: Array = R["poly"]
		var y0 := float(R["y0"]) + 0.2       # (rooms_of's margins)
		var y1 := float(R["y1"]) - 0.1
		var at := func(y: float) -> Vector3:
			return (R["inv_xf"] as Transform3D).affine_inverse() * Vector3((float(P[0][0]) + float(P[2][0])) * 0.5, y, (float(P[0][1]) + float(P[2][1])) * 0.5)
		if not (p["records"] as Array).any(func(r: Dictionary) -> bool: return str(r["room"]).get_slice("~", 0) == id):
			var t: Vector3 = at.call(y0)
			p["records"].append({"key": "xanadu_common_low_table", "x": t.x, "y": t.y, "z": t.z, "ry": (R["inv_xf"] as Transform3D).affine_inverse().basis.get_euler().y, "q": 0, "room": id, "use": ""})
		if (p["lamps"] as Array).any(func(l: Dictionary) -> bool: return str(l["room"]) == id and l["key"] != "day"):
			continue
		var h: Vector3 = at.call(y1 - 0.55)
		p["records"].append(SbRooms._lantern("xaset_post_lantern", h, id))
		p["lamps"].append({"at": [h.x, h.y - 0.1, h.z], "amp": 0.6 * maxf(1.0, pow((y1 - y0) / 3.0, 2.0)), "color": "#ffeacb", "radius": maxf(5.5, (y1 - y0) * 2.0), "hours": [17.5, 31.0], "kind": "bulb", "room": id, "key": "lantern"})


static func lamps_of(records: Array) -> Array:
	var out := []
	for r: Dictionary in records:
		var key := str(r["key"])
		var e: Array = XaFurnish.LAMPS.get(key, HEARTHS.get(key, []))
		if e.is_empty():
			continue
		var ry := float(r["ry"])
		out.append({"at": [float(r["x"]) + float(e[5]) * sin(ry), float(r["y"]) + float(e[0]), float(r["z"]) + float(e[5]) * cos(ry)],
			"amp": float(e[1]), "color": str(e[2]), "radius": float(e[3]), "hours": e[4], "kind": "bulb",
			"room": str(r["room"]).get_slice("~", 0), "key": key})
	return out


## a room's daylight, from its middle (two lamps, one lit at a time)
static func daylight(rooms: Array) -> Array:
	var out := []
	for R: Dictionary in rooms:
		var P: Array = R["poly"]
		var at := (R["inv_xf"] as Transform3D).affine_inverse() * Vector3((float(P[0][0]) + float(P[2][0])) * 0.5,
			lerpf(float(R["y0"]) + 0.2, float(R["y1"]) - 0.1, float(DAY["up"])), (float(P[0][1]) + float(P[2][1])) * 0.5)
		var long := maxf(absf(float(P[2][0]) - float(P[0][0])), absf(float(P[2][1]) - float(P[0][1])))
		for h: Array in DAY_HOURS:
			out.append({"at": [at.x, at.y, at.z], "amp": DAY["amp"], "color": DAY["color"], "radius": maxf(float(DAY["least"]), long * float(DAY["reach"])),
				"hours": h, "kind": "bulb", "room": R["id"], "key": "day"})
	return out


## the lamp pool's records of a house's open rooms: each joined to the next by its doors, its street doors open to the street
static func rooms_of(L: Dictionary) -> Array:
	var out := []
	var xf := XaRooms._xf(L)
	var inv := xf.affine_inverse()
	for R: Dictionary in (XaRooms.item(str(L["key"]), int(L.get("v", 0))).get("rooms", []) as Array):
		if not bool(R.get("open", false)):
			continue
		var b: Array = R["box"]
		var y := float(R["y"])
		var doors := []
		var next := []
		for d: Dictionary in (R.get("doors", []) as Array):
			if str(d.get("to", "")) == "street":
				var p := xf * Vector3(float(d["at"][0]), y + 1.0, float(d["at"][1]))
				doors.append([p.x, p.y, p.z])
			else:
				next.append("%s.%s" % [L["id"], d.get("to", "")])
		out.append({"id": "%s.%s" % [L["id"], R["id"]], "poly": [[b[0], b[1]], [b[2], b[1]], [b[2], b[3]], [b[0], b[3]]],
			"y0": y - 0.2, "y1": y + float(R["h"]) + 0.1, "inv_xf": inv, "doors": doors, "portals": next,
			"center": xf * Vector3((float(b[0]) + float(b[2])) * 0.5, y + 1.0, (float(b[1]) + float(b[3])) * 0.5)})
	return out


## `all`: sb_homes.gd's lots. On any thread, out of the tree: the furniture's pack is read here, not at the first door
func setup(all: Array) -> void:
	for L: Dictionary in all:
		if XaRooms.walkable(str(L["key"]), int(L.get("v", 0))):
			lots.append(L)
		else:
			stats["shut"] = int(stats["shut"]) + 1
	stats["houses"] = lots.size()
	_fz = XaFurnish.new()
	var warm := Node3D.new()
	_fz.call("draw", warm, [], "Warm")
	warm.free()
	pool = KratorLampPool.new()
	pool.name = "RoomLamps"
	add_child(pool)


## the arcology's rooms, furnished with the houses'
func add_lots(more: Array) -> void:
	lots.append_array(more)


func _enter_tree() -> void:
	var n: Node = get_parent()
	while n != null and pool != null and pool.hour_node == null:
		var sk: Variant = n.get("sky")
		if sk is Node:
			pool.hour_node = sk
		n = n.get_parent()


## how far a point (this frame's) stands from a house's walls
static func off(L: Dictionary, p: Vector3) -> float:
	var q := XaRooms._xf(L).affine_inverse() * p
	var b: Array = L["bounds"]
	return Vector3(maxf(maxf(float(b[0]) - q.x, q.x - float(b[3])), 0.0), maxf(maxf(float(b[1]) - q.y, q.y - float(b[4])), 0.0),
		maxf(maxf(float(b[2]) - q.z, q.z - float(b[5])), 0.0)).length()


## whether a lot is within reach of the eye (this frame's): near metres of its walls, one of the arcology's on its own storey
static func in_reach(L: Dictionary, eye: Vector3, near: float, room_near: float) -> bool:
	if not L.has("storey"):
		return off(L, eye) <= near
	var dy := eye.y - float(L["y"])
	var on := BY_STOREY if L.has("hall") else ON_STOREY
	return dy > on.x and dy < on.y and off(L, Vector3(eye.x, float(L["y"]) + 1.0, eye.z)) <= room_near


## clears what the eye (this frame's) has left and furnishes up to `most` houses, the nearest first (0: all in reach)
func update(eye: Vector3, most := 1) -> int:
	var changed := false
	for i: int in stood.keys():
		if not in_reach(lots[i], eye, DROP, ROOM_DROP):
			(stood[i] as Node).queue_free()
			stood.erase(i)
			_plans.erase(i)
			stats["cleared"] = int(stats["cleared"]) + 1
			changed = true
	var want := []
	for i in lots.size():
		if stood.has(i) or Vector2(float(lots[i]["x"]) - eye.x, float(lots[i]["z"]) - eye.z).length_squared() > 4900.0:
			continue
		if in_reach(lots[i], eye, NEAR, ROOM_NEAR):
			want.append([off(lots[i], eye), i])
	want.sort()
	if most > 0:
		want = want.slice(0, most)
	for w: Array in want:
		var t0 := Time.get_ticks_usec()
		var i: int = w[1]
		var p := plan(lots[i])
		var n: Node3D = _fz.call("draw", self, p["records"], "In_" + str(lots[i]["id"]).validate_node_name(), false, VIS)
		if n == null:
			set_process(false)     # (no furniture pack: the rooms stand bare)
			return 0
		stood[i] = n
		_plans[i] = p
		stats["laid"] = int(stats["laid"]) + 1
		stats["worst_ms"] = maxf(float(stats["worst_ms"]), float(Time.get_ticks_usec() - t0) / 1000.0)
		changed = true
	if changed and pool != null:
		var lamps := []
		var rooms := []
		for p: Dictionary in _plans.values():
			lamps.append_array(p["lamps"])
			rooms.append_array(p["rooms"])
		pool.lamps = lamps
		pool.rooms = rooms
	return want.size()


func _process(dt: float) -> void:
	_wait -= dt
	if _wait > 0.0 or lots.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	# a house a frame until all in reach stand, then a look every TICK
	if cam == null or update(to_local(cam.global_position)) == 0:
		_wait = TICK
