class_name KratorHamletRooms
extends RefCounted
## THE VILLAGE HOUSES' ROOMS (core/hamlet/rooms: README.md). The kit packs draw a village house's body (the Xanadu and Qiblai
## kits' pieces, krator/multikit_city.gd); its ground storey's room comes from res://data/hamlet-rooms/rooms.json, baked by
## core/hamlet/rooms/bake_rooms.js with kits/interiors' placer (furnishRoom) over the master catalog, so the web pages and Godot
## furnish the same room. This draws, for every lot whose key has a room:
##   the LINER: the room's floor, its four walls facing in (the street door's gap in one) and its ceiling, on the kit's
##     interior box, and the passage through the body's wall from the room's door to the door the kit draws on its face;
##   the FURNITURE: the layout the lot's id picks (layout_for), the catalog's pieces from godot/data/vehicles/catalog-props.glb
##     (krator/vehicles_loader.gd: only the pieces used prepared), one MultiMesh a piece and surface a 40 m cell;
##   a LAMP (an OmniLight3D at the ceiling, faded out past 45 m), and
##   the COLLISION (opts.collision): the walls between the liner and the body's outer face, gapped at the door and the passage,
##     the floor slab under the room, and a box a floor piece, so a walker comes in by the door and walks the room's floor.
## A lot is the kit packs' shape: {id, key, x, y, z, ry} (y the piece's origin: the ground under it). Every pose is
## Basis(UP, ry) about (x, y, z), the placer's frame (+z the front). `routes(lots)` gives the baked walk in the world: from the
## street door to every usable piece, on the room's floor (oidong_test checks it against what is drawn).
## THE SET FORM (a record with `set`: the Singing Gjar's chapel and chapter house, core/hamlet/rooms/kit_rooms.py): many rooms
## on several storeys, with the liner as quads, the solids (the kit's masses less every room, passage and stairwell) as boxes,
## the stairs' treads and a lamp a room, all in the lot's frame; its one-room fields (box, floor, door) are its main room's.

const PATH := "res://data/hamlet-rooms/rooms.json"
const COL := "catalog-props"
const CELL_M := 40.0
const FADE_M := 45.0
const WALL_LIB := ["plaster.white_stucco_02", 2.4, "efe6d6"]
const FLOOR_LIB := ["wood.plank.smoked", 1.6, "c8b8a0"]
const STEP_LIB := ["rock.old_stone_wall", 1.9, "ffffff"]
const PASSAGE_MIN := 0.06       # a door this far or less out of the room's face has no passage

static var _doc: Dictionary = {}
static var _loader: KratorVehiclesLoader = null
static var _prepared := false
static var _ready := false
static var _mats: Array = []


static func doc() -> Dictionary:
	if _doc.is_empty() and FileAccess.file_exists(PATH):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_doc = j
	return _doc


## a town's own rooms beside the villages' (the same records under keys of its own: Darling's, kyrene_fall/kf_rooms.gd), before
## anything is built, since prepare() loads only the furniture the layouts name
static func add_rooms(rooms: Dictionary) -> void:
	if doc().is_empty():
		_doc = {"rooms": {}}
	(_doc["rooms"] as Dictionary).merge(rooms)
	assert(not _prepared, "KratorHamletRooms.add_rooms after prepare()")


static func room_of(key: String) -> Dictionary:
	return ((doc().get("rooms", {}) as Dictionary).get(key, {}) as Dictionary)


static func has_room(key: String) -> bool:
	return not room_of(key).is_empty()


static func is_set(key: String) -> bool:
	return bool(room_of(key).get("set", false))


static func _v3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


## the layout a lot takes: one of its kind's, by FNV-1a of its id (the same house, the same room, every run and in both
## engines: core/hamlet/rooms/50-hamlet-rooms.js KHROOMS.layout)
static func layout_for(key: String, id: String) -> Dictionary:
	var L: Array = room_of(key).get("layouts", [])
	if L.is_empty():
		return {}
	return L[fnv(id) % L.size()]


static func fnv(s: String) -> int:
	var h := 2166136261
	for i in range(s.length()):
		h = ((h ^ s.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return h


## the room's floor over the lot's origin (NAN without a room): a host seats the lot so this stands over the ground
static func floor_of(key: String) -> float:
	var R := room_of(key)
	return float(R["floor"]) if not R.is_empty() else NAN


static func xf_of(lot: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(lot.get("ry", 0.0))), Vector3(float(lot["x"]), float(lot.get("y", 0.0)), float(lot["z"])))


## the room's box [x0, z0, x1, z1] grown by `m` as four world corners at the floor
static func box_world(lot: Dictionary, m: float = 0.0) -> PackedVector3Array:
	var R := room_of(str(lot["key"]))
	var out := PackedVector3Array()
	if R.is_empty():
		return out
	var b: Array = R["box"]
	var xf := xf_of(lot)
	var fy := float(R["floor"])
	for q: Vector2 in [Vector2(float(b[0]) - m, float(b[1]) - m), Vector2(float(b[2]) + m, float(b[1]) - m), Vector2(float(b[2]) + m, float(b[3]) + m), Vector2(float(b[0]) - m, float(b[3]) + m)]:
		out.append(xf * Vector3(q.x, fy, q.y))
	return out


## THE SEAT: where a lot must stand so its room's floor is over the ground everywhere under it (the ground does not come up
## through the floor). `lot` {key, x, z, ry, y: the host's own seat}; `height(x, z)` the drawn ground. The room's box and its
## passage are sampled on a grid of `cell` metres, edges and corners in. Returns {y: the host's seat or higher, high: the
## highest ground under the room, door_ground: the ground 1.2 m out of the door the kit draws (where the entry flight ends)}
static func seat(lot: Dictionary, height: Callable, cell: float = 1.0) -> Dictionary:
	var R := room_of(str(lot["key"]))
	var y0 := float(lot.get("y", 0.0))
	if R.is_empty():
		return {"y": y0, "high": NAN, "door_ground": NAN}
	var xf := Transform3D(Basis(Vector3.UP, float(lot.get("ry", 0.0))), Vector3(float(lot["x"]), 0.0, float(lot["z"])))
	if bool(R.get("set", false)):
		# every room over its ground; the door ground 1.2 m out of the foot of the kit's own flight
		var y := y0
		var hs := -INF
		for Rm_v: Variant in (R["rooms"] as Array):
			var bb: Array = (Rm_v as Dictionary)["box"]
			var mx := maxi(1, int(ceil((float(bb[2]) - float(bb[0])) / cell)))
			var mz := maxi(1, int(ceil((float(bb[3]) - float(bb[1])) / cell)))
			var h := -INF
			for j in range(mz + 1):
				for i in range(mx + 1):
					var q := xf * Vector3(lerpf(float(bb[0]), float(bb[2]), float(i) / float(mx)), 0.0, lerpf(float(bb[1]), float(bb[3]), float(j) / float(mz)))
					h = maxf(h, float(height.call(q.x, q.z)))
			hs = maxf(hs, h)
			y = maxf(y, h - float((Rm_v as Dictionary)["floor"]) + 0.03)
		var F: Dictionary = R["foot"]
		var fn: Vector2 = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(F["side"])]
		var fg := xf * Vector3(float(F["at"][0]) + fn.x * 1.2, 0.0, float(F["at"][1]) + fn.y * 1.2)
		return {"y": y, "high": hs, "door_ground": float(height.call(fg.x, fg.z))}
	var b: Array = R["box"]
	var D: Dictionary = R["door"]
	var o: Array = D.get("out", [D["x"], D["z"]])
	var hi := -INF
	var nx := maxi(1, int(ceil((float(b[2]) - float(b[0])) / cell)))
	var nz := maxi(1, int(ceil((float(b[3]) - float(b[1])) / cell)))
	for j in range(nz + 1):
		for i in range(nx + 1):
			var p := xf * Vector3(lerpf(float(b[0]), float(b[2]), float(i) / float(nx)), 0.0, lerpf(float(b[1]), float(b[3]), float(j) / float(nz)))
			hi = maxf(hi, float(height.call(p.x, p.z)))
	var od := xf * Vector3(float(o[0]), 0.0, float(o[1]))
	hi = maxf(hi, float(height.call(od.x, od.z)))
	var n: Vector2 = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(D["side"])]
	var g := xf * Vector3(float(o[0]) + n.x * 1.2, 0.0, float(o[1]) + n.y * 1.2)
	return {"y": maxf(y0, hi - float(R["floor"]) + 0.03), "high": hi, "door_ground": float(height.call(g.x, g.z))}


## the baked walk in the world: [{to, pts: PackedVector3Array}] a lot, every route from its street door on its floor
static func routes(lots: Array) -> Array:
	var out: Array = []
	for L_v: Variant in lots:
		var lot: Dictionary = L_v
		var key := str(lot["key"])
		var R := room_of(key)
		if R.is_empty():
			continue
		var xf := xf_of(lot)
		var fy := float(R["floor"])
		for rt_v: Variant in (layout_for(key, str(lot.get("id", key))).get("routes", []) as Array):
			var pts := PackedVector3Array()
			for p_v: Variant in ((rt_v as Dictionary)["pts"] as Array):
				var pa: Array = p_v
				pts.append(xf * (Vector3(float(pa[0]), float(pa[1]), float(pa[2])) if pa.size() > 2 else Vector3(float(pa[0]), fy, float(pa[1]))))
			out.append({"lot": str(lot.get("id", key)), "key": key, "to": str((rt_v as Dictionary)["to"]), "pts": pts})
	return out


## the pieces in the world: [{key, variant, xf, size, anchor}] (size the catalog's w, h, d)
static func pieces(lots: Array) -> Array:
	var out: Array = []
	for L_v: Variant in lots:
		var lot: Dictionary = L_v
		var key := str(lot["key"])
		if not has_room(key):
			continue
		var xf := xf_of(lot)
		for p_v: Variant in (layout_for(key, str(lot.get("id", key))).get("pieces", []) as Array):
			var p: Dictionary = p_v
			var lxf := Transform3D(Basis(Vector3.UP, float(p["ry"])), Vector3(float(p["x"]), float(p["y"]), float(p["z"])))
			out.append({"key": str(p["key"]), "variant": int(p.get("variant", 0)), "xf": xf * lxf, "size": Vector3(float(p["w"]), float(p["h"]), float(p["d"])),
				"anchor": str(p.get("anchor", "floor")), "lot": str(lot.get("id", key))})
	return out


# ------------------------------------------------------------------------------------------------ drawing
## a quad a..d wound for its normal n (Godot 4, Vulkan: a front face has ((b - a) x (c - a)) . n < 0)
static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t := b
		b = d
		d = t
	for v: Vector3 in [a, b, c, a, c, d]:
		st.set_normal(n)
		st.add_vertex(v)


## a wall's face from (u0, v) to (u1, v) along an axis, y0 to y1, its normal into the room
static func _wall(st: SurfaceTool, xf: Transform3D, p0: Vector2, p1: Vector2, y0: float, y1: float, n_local: Vector2) -> void:
	if p0.distance_to(p1) < 0.01 or y1 - y0 < 0.01:
		return
	var n := (xf.basis * Vector3(n_local.x, 0.0, n_local.y)).normalized()
	_quad(st, xf * Vector3(p0.x, y0, p0.y), xf * Vector3(p1.x, y0, p1.y), xf * Vector3(p1.x, y1, p1.y), xf * Vector3(p0.x, y1, p0.y), n)


## the side's ends, the inward normal and the axis it runs along: [a, b, n] in the room's frame
static func _side(b: Array, s: String) -> Array:
	var x0 := float(b[0])
	var z0 := float(b[1])
	var x1 := float(b[2])
	var z1 := float(b[3])
	match s:
		"+z": return [Vector2(x0, z1), Vector2(x1, z1), Vector2(0, -1)]
		"-z": return [Vector2(x0, z0), Vector2(x1, z0), Vector2(0, 1)]
		"+x": return [Vector2(x1, z0), Vector2(x1, z1), Vector2(-1, 0)]
	return [Vector2(x0, z0), Vector2(x0, z1), Vector2(1, 0)]


static func _liner(walls: SurfaceTool, floors: SurfaceTool, lot: Dictionary, R: Dictionary, origin: Vector3) -> void:
	var xf := Transform3D(Basis(Vector3.UP, float(lot.get("ry", 0.0))), Vector3(float(lot["x"]), float(lot.get("y", 0.0)), float(lot["z"])) - origin)
	if bool(R.get("set", false)):
		var Ln: Dictionary = R["liner"]
		for pair: Array in [[floors, Ln["floors"]], [walls, Ln["walls"]], [walls, Ln["ceils"]]]:
			for q_v: Variant in (pair[1] as Array):
				var q: Array = q_v
				_quad(pair[0], xf * _v3(q[0]), xf * _v3(q[1]), xf * _v3(q[2]), xf * _v3(q[3]), (xf.basis * _v3(q[4])).normalized())
		return
	var b: Array = R["box"]
	var fy := float(R["floor"])
	var cy := float(R["ceil"])
	var D: Dictionary = R["door"]
	var up := xf.basis * Vector3.UP
	# the floor (a hair over the kit's own) and the ceiling
	var f := [Vector3(float(b[0]), fy + 0.012, float(b[1])), Vector3(float(b[2]), fy + 0.012, float(b[1])), Vector3(float(b[2]), fy + 0.012, float(b[3])), Vector3(float(b[0]), fy + 0.012, float(b[3]))]
	_quad(floors, xf * (f[0] as Vector3), xf * (f[1] as Vector3), xf * (f[2] as Vector3), xf * (f[3] as Vector3), up)
	if bool(R.get("open", false)):
		return
	_quad(walls, xf * Vector3(float(b[0]), cy, float(b[1])), xf * Vector3(float(b[2]), cy, float(b[1])), xf * Vector3(float(b[2]), cy, float(b[3])), xf * Vector3(float(b[0]), cy, float(b[3])), -up)
	var dw := float(D["w"])
	var dh := fy + float(D["h"])
	var dp := Vector2(float(D["x"]), float(D["z"]))
	for s: String in ["+z", "-z", "+x", "-x"]:
		var S := _side(b, s)
		var a: Vector2 = S[0]
		var e: Vector2 = S[1]
		var n: Vector2 = S[2]
		if s != str(D["side"]):
			_wall(walls, xf, a, e, fy, cy, n)
			continue
		var t := (e - a).normalized()
		var u := (dp - a).dot(t)
		var g0 := a + t * (u - dw * 0.5)
		var g1 := a + t * (u + dw * 0.5)
		_wall(walls, xf, a, g0, fy, cy, n)
		_wall(walls, xf, g1, e, fy, cy, n)
		_wall(walls, xf, g0, g1, dh, cy, n)
		# the passage through the body's wall to the door the kit draws on its face
		var out: Array = D.get("out", [])
		if out.size() >= 2:
			var depth := (Vector2(float(out[0]), float(out[1])) - dp).dot(-n)
			if depth > PASSAGE_MIN:
				var o0 := g0 - n * depth
				var o1 := g1 - n * depth
				_wall(walls, xf, g0, o0, fy, dh, t)
				_wall(walls, xf, o1, g1, fy, dh, -t)
				_quad(walls, xf * Vector3(g0.x, dh, g0.y), xf * Vector3(g1.x, dh, g1.y), xf * Vector3(o1.x, dh, o1.y), xf * Vector3(o0.x, dh, o0.y), -up)
				_quad(floors, xf * Vector3(g0.x, fy + 0.012, g0.y), xf * Vector3(g1.x, fy + 0.012, g1.y), xf * Vector3(o1.x, fy + 0.012, o1.y), xf * Vector3(o0.x, fy + 0.012, o0.y), up)


## the collision of one room: the walls from the liner out to the body's outer face (the door's gap and its passage left
## open), the floor slab under the room, each as [Transform3D, size]
static func colliders(lot: Dictionary, origin: Vector3 = Vector3.ZERO, foot: float = 1.0) -> Array:
	var R := room_of(str(lot["key"]))
	var out: Array = []
	if R.is_empty():
		return out
	var xf := Transform3D(Basis(Vector3.UP, float(lot.get("ry", 0.0))), Vector3(float(lot["x"]), float(lot.get("y", 0.0)), float(lot["z"])) - origin)
	var b: Array = R["box"]
	var o: Array = R["outer"]
	var fy := float(R["floor"])
	var top := float(R["ceil"]) + 0.3
	var D: Dictionary = R["door"]
	# a lot raised over its lowest ground (`foot`, its host's) is solid down to it: no walking in under the house
	if lot.has("foot"):
		foot = maxf(foot, float(lot.get("y", 0.0)) - float(lot["foot"]) + 0.3)
	var add := func(x0: float, z0: float, x1: float, z1: float, y0: float, y1: float) -> void:
		if x1 - x0 < 0.02 or z1 - z0 < 0.02 or y1 - y0 < 0.02:
			return
		out.append([xf * Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)), Vector3(x1 - x0, y1 - y0, z1 - z0)])
	if bool(R.get("set", false)):
		# a set's solids: the kit's masses less its rooms, passages and wells (a footing's -99: down to the foot)
		for S_v: Variant in (R["solids"] as Array):
			var S: Array = S_v
			add.call(float(S[0]), float(S[1]), float(S[2]), float(S[3]), -foot if float(S[4]) < -50.0 else float(S[4]), float(S[5]))
		return out
	# the floor slab: the room's box (a hand wider: a walker on its door's sill, an open room's edge, still stands on it),
	# from under the lot's foot to the floor
	add.call(float(b[0]) - 0.1, float(b[1]) - 0.1, float(b[2]) + 0.1, float(b[3]) + 0.1, -foot, fy)
	if bool(R.get("open", false)):
		return out
	# the walls: between the box and the outer face (at least 0.3 m thick), the door's side cut at the door
	var T := 0.3
	var ox0 := minf(float(o[0]), float(b[0]) - T)
	var oz0 := minf(float(o[1]), float(b[1]) - T)
	var ox1 := maxf(float(o[2]), float(b[2]) + T)
	var oz1 := maxf(float(o[3]), float(b[3]) + T)
	var dw := float(D["w"]) * 0.5 + 0.02
	var dx := float(D["x"])
	var dz := float(D["z"])
	var dh := fy + float(D["h"])
	var side := str(D["side"])
	var x0 := float(b[0])
	var z0 := float(b[1])
	var x1 := float(b[2])
	var z1 := float(b[3])
	for s: String in ["+z", "-z", "+x", "-x"]:
		var rect: Array
		match s:
			"+z": rect = [ox0, z1, ox1, oz1]
			"-z": rect = [ox0, oz0, ox1, z0]
			"+x": rect = [x1, z0, ox1, z1]
			_: rect = [ox0, z0, x0, z1]
		if s != side:
			add.call(rect[0], rect[1], rect[2], rect[3], -foot, top)
			continue
		# the wall cut at the door, the lintel over it, and the passage's floor through it
		if s == "+z" or s == "-z":
			add.call(rect[0], rect[1], dx - dw, rect[3], -foot, top)
			add.call(dx + dw, rect[1], rect[2], rect[3], -foot, top)
			add.call(dx - dw, rect[1], dx + dw, rect[3], dh, top)
			add.call(dx - dw, rect[1], dx + dw, rect[3], -foot, fy)
		else:
			add.call(rect[0], rect[1], rect[2], dz - dw, -foot, top)
			add.call(rect[0], dz + dw, rect[2], rect[3], -foot, top)
			add.call(rect[0], dz - dw, rect[2], dz + dw, dh, top)
			add.call(rect[0], dz - dw, rect[2], dz + dw, -foot, fy)
	return out


## THE ENTRY FLIGHT: where the room's floor stands over the ground outside its door (a house seated on its highest ground,
## or on a plinth), steps down from the door the kit draws to the ground, each [Transform3D, size] in the lot's parent frame
## (origin subtracted). `ground(x, z)` is the drawn ground's height in the world. None when the rise is under 0.22 m.
static func steps(lot: Dictionary, ground: Callable, origin: Vector3 = Vector3.ZERO) -> Array:
	var R := room_of(str(lot["key"]))
	var out: Array = []
	if R.is_empty() or (not ground.is_valid() and not lot.has("door_ground")):
		return out
	var D: Dictionary = R["door"]
	var o: Array = D.get("out", [D["x"], D["z"]])
	var n: Vector2 = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(D["side"])]
	var xf := xf_of(lot)
	var fy := float(R["floor"])
	var w := float(D["w"]) + 0.5
	if bool(R.get("set", false)):
		# a set: its stairs' treads and the kit's missing decks always; the entry flight from the foot of the kit's own
		for t_v: Variant in (R["treads"] as Array):
			var t: Dictionary = t_v
			var tw := xf * Transform3D(Basis(Vector3.UP, float(t["ry"])), Vector3(float(t["u"]), float(t["y"]) - float(t["h"]) * 0.5, float(t["v"])))
			tw.origin -= origin
			out.append([tw, Vector3(float(t["w"]), float(t["h"]), float(t["d"]))])
		var F: Dictionary = R["foot"]
		o = F["at"]
		n = {"+z": Vector2(0, 1), "-z": Vector2(0, -1), "+x": Vector2(1, 0), "-x": Vector2(-1, 0)}[str(F["side"])]
		fy = float(F["y"])
		w = 4.0
	var sill := xf * Vector3(float(o[0]), fy, float(o[1]))
	var g := xf * Vector3(float(o[0]) + n.x * 1.2, 0.0, float(o[1]) + n.y * 1.2)
	# the lot's own `door_ground` (its host's seat() wrote it) else the ground asked now
	var rise := sill.y - (float(lot["door_ground"]) if lot.has("door_ground") else float(ground.call(g.x, g.z)))
	if rise < 0.22:
		return out
	var count := mini(14, int(ceil(rise / 0.2)))
	var r := rise / float(count)
	for i in range(count):
		# tread i (0: a landing at the sill), its top r under the one before, 0.3 m further out, its foot under the ground
		var top_y := fy - r * float(i)
		var c := Vector2(float(o[0]), float(o[1])) + n * (0.3 * float(i) + 0.15)
		var h := top_y - (fy - rise) + 0.4
		var lx := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(c.x, top_y - h * 0.5, c.y))
		var world := xf * lx
		world.origin -= origin
		out.append([world, Vector3(w, h, 0.3)])
	return out


## THE FOOTING: a lot raised over the ground's fall (seat()) stands on masonry from its lowest ground (`foot`, the host's)
## to its seat, under the body's outer face, the door side left to the entry flight. [Transform3D, size] in the parent's frame
static func footing(lot: Dictionary, origin: Vector3 = Vector3.ZERO) -> Array:
	var R := room_of(str(lot["key"]))
	if R.is_empty() or not lot.has("foot"):
		return []
	var y := float(lot.get("y", 0.0))
	var lo := float(lot["foot"]) - 0.3
	if y - lo < 0.45:
		return []
	var o: Array = R["outer"]
	var c := Vector3((float(o[0]) + float(o[2])) * 0.5, (lo - y) * 0.5 + 0.02, (float(o[1]) + float(o[3])) * 0.5)
	var xf := Transform3D(Basis(Vector3.UP, float(lot.get("ry", 0.0))), Vector3(float(lot["x"]), y, float(lot["z"])) - origin)
	return [[xf * Transform3D(Basis.IDENTITY, c), Vector3(float(o[2]) - float(o[0]) - 0.04, y - lo + 0.04, float(o[3]) - float(o[1]) - 0.04)]]


## the kit's door leaves (krator/kit_doors.gd, a rig the pack's build made: KratorKitDoors) of every lot with a room stand
## open, so a walker comes in, and an open leaf is no obstacle (`pass_open`: kit_doors.gd disables its collision while it
## stands open; shut, it stops a walker as before); the rest stay as the rig made them. Returns how many were opened
static func open_doors(rig: Dictionary, lots: Array) -> int:
	var ids := {}
	for L_v: Variant in lots:
		if has_room(str((L_v as Dictionary)["key"])):
			ids[str((L_v as Dictionary).get("tag", (L_v as Dictionary).get("id", "")))] = true
	var n := 0
	for e_v: Variant in (rig.get("doors", []) as Array):
		var ent: Dictionary = e_v
		var eid := str(ent.get("id", ""))
		if eid.rfind("_d") < 0 or not ids.has(eid.substr(0, eid.rfind("_d"))) or KratorKitDoors.is_locked(ent):
			continue
		ent["target"] = 1.0
		ent["open"] = 1.0
		ent["pass_open"] = true
		KratorKitDoors._pose_entry(ent)
		n += 1
	return n


static func loader() -> KratorVehiclesLoader:
	if _loader == null:
		_loader = KratorVehiclesLoader.new("res://data/vehicles")
	return _loader


## loads, once, what build() draws: rooms.json, every piece any layout uses from the catalog pack (a loader prepares only
## what was asked before its first load), and the liner's and the steps' materials. Call it on the main thread before a
## build on a worker (krator/stream_villages.gd ensure_kit_ready); build() calls it itself. false: no rooms or no pack
static func prepare() -> bool:
	if _prepared:
		return _ready
	_prepared = true
	var ld := loader()
	for R_v: Variant in (doc().get("rooms", {}) as Dictionary).values():
		for L_v: Variant in ((R_v as Dictionary).get("layouts", []) as Array):
			for p_v: Variant in ((L_v as Dictionary).get("pieces", []) as Array):
				ld.only_protos["%s:%s#0" % [COL, str((p_v as Dictionary)["key"])]] = true
	_mats = [KProcMesh.lib_mat(WALL_LIB[0], WALL_LIB[1], WALL_LIB[2], 0.0, 0.95), KProcMesh.lib_mat(FLOOR_LIB[0], FLOOR_LIB[1], FLOOR_LIB[2], 0.0, 0.9),
		KProcMesh.lib_mat(STEP_LIB[0], STEP_LIB[1], STEP_LIB[2], 0.0, 1.0)]
	_ready = not ld.only_protos.is_empty() and ld.ensure_collection(COL)
	return _ready


## draws every room of `lots` under a new node "Rooms". opts: origin (Vector3: world minus this is the parent's frame; a
## streamed chunk's), collision (true), lights (true), foot (how deep the floor slab goes under the lot: 1 m), ground
## (Callable(x, z) -> the drawn ground's height: the entry flights, `steps`, where a lot has no `door_ground`), footings (true:
## a lot with `foot` stands on masonry down to it; false where the host draws its own), shell (true; false: the piece's own mesh
## is the room, walls, floor and all, so only the furniture and the lamp are added), wall_mat, floor_mat, step_mat
static func build(parent: Node3D, lots: Array, opts: Dictionary = {}) -> Node3D:
	prepare()
	var origin: Vector3 = opts.get("origin", Vector3.ZERO)
	var with_col := bool(opts.get("collision", true))
	var with_lights := bool(opts.get("lights", true))
	var root := Node3D.new()
	root.name = "Rooms"
	parent.add_child(root)
	var walls := SurfaceTool.new()
	walls.begin(Mesh.PRIMITIVE_TRIANGLES)
	var floors := SurfaceTool.new()
	floors.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rooms := 0
	var body: StaticBody3D = null
	if with_col:
		body = StaticBody3D.new()
		body.name = "RoomColliders"
		root.add_child(body)
	var by_piece := {}
	var step_xfs: Array = []
	var stats := {"rooms": 0, "pieces": 0, "colliders": 0, "missing": [], "lights": 0, "steps": 0}
	for L_v: Variant in lots:
		var lot: Dictionary = L_v
		var key := str(lot["key"])
		var R := room_of(key)
		if R.is_empty():
			continue
		rooms += 1
		var shell := bool(opts.get("shell", true))
		if shell:
			_liner(walls, floors, lot, R, origin)
		if with_col and shell:
			for c_v: Variant in colliders(lot, origin, float(opts.get("foot", 1.0))):
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = (c_v as Array)[1]
				cs.shape = bs
				cs.transform = (c_v as Array)[0]
				body.add_child(cs)
				stats["colliders"] = int(stats["colliders"]) + 1
		for s_v: Variant in steps(lot, opts.get("ground", Callable()), origin) + (footing(lot, origin) if bool(opts.get("footings", true)) else []):
			var sx: Transform3D = (s_v as Array)[0]
			step_xfs.append(Transform3D(sx.basis.scaled_local((s_v as Array)[1]), sx.origin))
			if with_col:
				var cs3 := CollisionShape3D.new()
				var bs3 := BoxShape3D.new()
				bs3.size = (s_v as Array)[1]
				cs3.shape = bs3
				cs3.transform = (s_v as Array)[0]
				body.add_child(cs3)
				stats["colliders"] = int(stats["colliders"]) + 1
		var lamp_at: Array = []
		if bool(R.get("set", false)):
			for l_v: Variant in (R["lamps"] as Array):
				lamp_at.append([xf_of(lot) * _v3(l_v) - origin, float((l_v as Array)[3])])
		else:
			var b: Array = R["box"]
			lamp_at.append([xf_of(lot) * Vector3((float(b[0]) + float(b[2])) * 0.5, float(R["ceil"]) - 0.45, (float(b[1]) + float(b[3])) * 0.5) - origin,
				clampf(Vector2(float(b[2]) - float(b[0]), float(b[3]) - float(b[1])).length() * 0.75, 4.0, 14.0)])
		for li in range(lamp_at.size() if with_lights else 0):
			var lamp := OmniLight3D.new()
			lamp.name = "Lamp_" + str(lot.get("id", key)).validate_node_name() + ("_%d" % li if li > 0 else "")
			lamp.position = (lamp_at[li] as Array)[0]
			lamp.omni_range = float((lamp_at[li] as Array)[1])
			lamp.light_color = Color(1.0, 0.82, 0.62)
			lamp.light_energy = 1.4
			lamp.shadow_enabled = false
			lamp.distance_fade_enabled = true
			lamp.distance_fade_begin = FADE_M - 10.0
			lamp.distance_fade_length = 10.0
			root.add_child(lamp)
			stats["lights"] = int(stats["lights"]) + 1
	for P_v: Variant in pieces(lots):
		var P: Dictionary = P_v
		var xf: Transform3D = P["xf"]
		xf.origin -= origin
		var gk := "%s|%d@%d,%d" % [str(P["key"]), int(P["variant"]), int(floor(xf.origin.x / CELL_M)), int(floor(xf.origin.z / CELL_M))]
		if not by_piece.has(gk):
			by_piece[gk] = []
		(by_piece[gk] as Array).append([xf, P])
	stats["rooms"] = rooms
	if rooms > 0 and bool(opts.get("shell", true)):
		var mi := MeshInstance3D.new()
		mi.name = "Liner"
		var mesh := ArrayMesh.new()
		# (a village whose rooms are all open has no walls: its floors are then the only surface)
		for pair: Array in [[walls, opts.get("wall_mat", _mats[0])], [floors, opts.get("floor_mat", _mats[1])]]:
			var arr: Array = (pair[0] as SurfaceTool).commit_to_arrays()
			if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null or (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
				continue
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			mesh.surface_set_material(mesh.get_surface_count() - 1, pair[1])
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = FADE_M + 30.0
		root.add_child(mi)
	if not step_xfs.is_empty():
		var bm := BoxMesh.new()
		bm.material = opts.get("step_mat", _mats[2])
		var smm := MultiMesh.new()
		smm.transform_format = MultiMesh.TRANSFORM_3D
		smm.mesh = bm
		smm.instance_count = step_xfs.size()
		for i in range(step_xfs.size()):
			smm.set_instance_transform(i, step_xfs[i])
		var smi := MultiMeshInstance3D.new()
		smi.name = "Steps"
		smi.multimesh = smm
		root.add_child(smi)
		stats["steps"] = step_xfs.size()
	# the furniture, from the catalog pack (prepare(): every piece a layout uses)
	var ld := loader()
	if not by_piece.is_empty() and _ready:
		for gk: String in by_piece.keys():
			var key := gk.get_slice("|", 0)
			var v := int(gk.get_slice("|", 1).get_slice("@", 0))
			var PR: Dictionary = ld.get_proto(COL, key, v)
			if PR.is_empty():
				PR = ld.get_proto(COL, key, 0)
			var list: Array = by_piece[gk]
			if PR.is_empty():
				if not (stats["missing"] as Array).has(key):
					(stats["missing"] as Array).append(key)
				continue
			var si := 0
			for s_v: Variant in (PR["surfaces"] as Array):
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = (s_v as Dictionary)["array_mesh"]
				mm.instance_count = list.size()
				for i in range(list.size()):
					mm.set_instance_transform(i, (list[i] as Array)[0])
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "%s_s%d" % [gk.replace("|", "_").replace("@", "_").replace(",", "_"), si]
				mmi.multimesh = mm
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mmi.visibility_range_end = FADE_M + 15.0
				mmi.set_meta("hamlet_piece", key)
				root.add_child(mmi)
				si += 1
			stats["pieces"] = int(stats["pieces"]) + list.size()
			if with_col:
				for it_v: Variant in list:
					var P2: Dictionary = (it_v as Array)[1]
					if str(P2["anchor"]) != "floor":
						continue
					var x2: Transform3D = (it_v as Array)[0]
					var sz: Vector3 = P2["size"]
					var cs2 := CollisionShape3D.new()
					var bs2 := BoxShape3D.new()
					bs2.size = Vector3(maxf(0.2, sz.x), maxf(0.2, sz.y), maxf(0.2, sz.z))
					cs2.shape = bs2
					cs2.transform = Transform3D(x2.basis, x2.origin + Vector3(0.0, bs2.size.y * 0.5, 0.0))
					body.add_child(cs2)
					stats["colliders"] = int(stats["colliders"]) + 1
	elif not by_piece.is_empty():
		stats["error"] = "catalog-props not loaded"
	for k: String in stats.keys():
		root.set_meta(k, stats[k])
	return root
