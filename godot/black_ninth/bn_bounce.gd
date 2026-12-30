extends RefCounted
## WHICH BOXES OF BOUNCED LIGHT ARE LIT (2026-12-29). The engine gives a mesh the light of two VoxelGIs and no more, those that were shown first, and asks only whether the mesh's
## bounds touch them (4.7.2). With nineteen zones and thirty boxes, five or six of them in view at once, a room got its own light, or its neighbour's in its stead, or half of each, by
## the order in which they had been built: the critic of the first draft called it the house's second illness. So:
##   - a box is written as large as the engine makes it, and lies in the rooms it is for and in no other (sn_light.gd `true_box`; sanctum/tools/cut_rooms.gd asks each);
##   - a zone of many rooms is cut into meshes by its rooms (sn_kit.gd `apart`), so that each touches its own box and a neighbour's;
##   - and here, before every picture: of all the boxes of the zones that are drawn the nearest to the eye come first, the own zone's before the others', what is wholly behind one last;
##     and a box is lit if no mesh that it touches has two already. One that reaches into the room one stands in, where another is at home, stays dark; and one that is marked
##     `alone` (a shaft inside a pier of the hall, whose light no eye in the hall can see and whose box would take the place of the hall's own) is lit for whoever stands at its door.
## `say()` names the lots of meshes that touch more than two: what is to be cut finer, or a box to be drawn closer. `--part=bounce` of tests/black_ninth_walk_test.gd stands in every
## room and asks whether its own light is lit there.

const Light := preload("res://sanctum/sn_light.gd")
const MOST := 2               # to a mesh
const MANY := 6               # at once (the engine has room for eight, and takes no notice of the ninth)
const OWN := 3.0              # metres: a box of another zone counts as so much farther off
const BEHIND := 40.0          # ... and one that lies wholly at one's back as so much
const STAYS := 1.2            # ... and one that is lit already as so much nearer, that two of them do not change places at every step
const REACH := 0.07           # a room of which a box holds less than this is not reached into
const DEEP := 1.5             # ... if it does not reach farther into it than this (metres, on every side)
const HOME := 0.5             # ... and one of which it holds as much as this has it for its own
const DOOR := 4.5             # metres: how near one must be to a box that is `alone`

var boxes: Array = []         # [{id, zone, node, is (its bounds in the world), home: [rooms], into: [rooms where another one is at home], lots: [numbers]}]
var lots: Array = []          # [{zone, of: the boxes' numbers, names}]
var rooms: Array = []
var zones := {}
var _stream := false          # drop inactive boxes' VoxelGIData off the card when the house holds more than MANY (an 8 GB card spills with 35+ resident boxes)
var _eye := Vector3.INF
var _to := Vector3.ZERO
var _seen := -1


func _init(p_zones: Dictionary, p_rooms: Array) -> void:
	zones = p_zones
	rooms = p_rooms
	for id: String in zones:
		var z: Node3D = zones[id]
		var gs: Array = [z.get("gi_spec")] + (z.get("gi_more") as Array)
		for j in gs.size():
			if not (gs[j] as Dictionary).is_empty():
				var v: VoxelGI = z.get_node_or_null("GI" if j == 0 else "GI%d" % (j + 1))
				var p := Light.DIR + Light.key_of(z, gs[j], j) + ".res"
				boxes.append({"id": "%s%s" % [id, "" if j == 0 else " %d" % (j + 1)], "zone": id, "node": v,
					"is": Light.true_bounds(z, gs[j]), "alone": bool((gs[j] as Dictionary).get("alone", false)),
					"spec": gs[j], "path": p if v != null and v.data != null and FileAccess.file_exists(p) else "",
					"home": [], "into": [], "lots": []})
	_stream = boxes.size() > MANY
	if _stream:
		for b: Dictionary in boxes:
			if b["path"] != "":
				var v: VoxelGI = b["node"]
				v.visible = false
				v.data = null
	var has := {}
	for b: Dictionary in boxes:
		has[b["zone"]] = true
	for r: Dictionary in rooms:
		var a := bounds(r)
		var some: Array = boxes.filter(func(b: Dictionary) -> bool: return b["zone"] == r["zone"] and a.intersection(b["is"]).get_volume() > HOME * a.get_volume())
		for b: Dictionary in some:
			(b["home"] as Array).append(r["id"])
		if not some.is_empty():
			for b: Dictionary in boxes:
				var both := a.intersection(b["is"])
				if b["zone"] != r["zone"] and (both.get_volume() > REACH * a.get_volume() or both.get_shortest_axis_size() > DEEP):
					(b["into"] as Array).append(r["id"])
	var all: Array[AABB] = []
	for b: Dictionary in boxes:
		all.append(b["is"])
	for id: String in zones:
		if not has.has(id):
			continue      # (a zone without a box is out of doors: no box lies on anything of it)
		var by := {}
		for c: Node in (zones[id] as Node3D).get_children():
			var g := c as GeometryInstance3D
			if g == null or not (g is MeshInstance3D or g is MultiMeshInstance3D) or g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
				continue
			var a := g.global_transform * g.get_aabb()
			var of := PackedInt32Array()
			for j in all.size():
				if a.intersects(all[j]):
					of.append(j)
			if of.size() > MOST:
				((by.get_or_add(str(of), {"zone": id, "of": of, "names": []}) as Dictionary)["names"] as Array).append(str(g.name))
		for q: Dictionary in by.values():
			for j: int in q["of"]:
				(boxes[j]["lots"] as Array).append(lots.size())
			lots.append(q)


static func bounds(r: Dictionary) -> AABB:
	var p: PackedVector2Array = r["wp"]
	var a := AABB(Vector3(p[0].x, r["y0"], p[0].y), Vector3.ZERO)
	for q: Vector2 in p:
		a = a.expand(Vector3(q.x, r["y0"], q.y))
	return a.expand(Vector3(p[0].x, r["y1"], p[0].y))


func _room_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if p.y > float(r["y0"]) - 0.4 and p.y < float(r["y1"]) + 0.4 and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			return r["id"]
	return ""


static func _behind(a: AABB, eye: Vector3, to: Vector3) -> bool:
	for j in 8:
		if (a.get_endpoint(j) - eye).dot(to) > 0.0:
			return false
	return true


## before every picture; it does its work again when the eye has moved, or something was shown or put away
func tick(eye: Vector3, to: Vector3, here: String) -> void:
	var seen := 0
	var j := 0
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			seen |= 1 << j
		j += 1
	if seen == _seen and eye.distance_squared_to(_eye) < 0.04 and to.dot(_to) > 0.992:
		return
	_seen = seen
	_eye = eye
	_to = to
	for q: Array in order(eye, to, here):
		var b: Dictionary = q[1]
		var v: VoxelGI = b["node"]
		if v == null:
			continue
		var on := bool(q[2])
		if _stream and b["path"] != "":
			if on and v.data == null:
				var d: VoxelGIData = ResourceLoader.load(str(b["path"]), "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE)
				if d != null:
					var g: Dictionary = b["spec"]
					d.interior = g["interior"]
					d.energy = g["energy"]
					d.propagation = g["prop"]
					d.bias = g["bias"]
					d.normal_bias = g["nbias"]
					d.dynamic_range = g["range"]
					d.use_two_bounces = true
					v.data = d
			elif not on and v.data != null:
				v.visible = false
				v.data = null
		if v.visible != on:
			v.visible = on


## [[how far, the box, is it lit], ...], the first first
func order(eye: Vector3, to: Vector3, here: String) -> Array:
	var room := _room_at(eye)
	var out: Array = []
	var no: Array = []
	for b: Dictionary in boxes:
		if not (zones[b["zone"]] as Node3D).visible or (b["into"] as Array).has(room):
			no.append([INF, b, false])
			continue
		var a: AABB = b["is"]
		var d := eye.distance_to(eye.clamp(a.position, a.end))
		if b["alone"] and (b["zone"] != here or d > DOOR):
			no.append([INF, b, false])
			continue
		if d > 0.0 and _behind(a, eye, to):
			d += BEHIND
		if b["zone"] != here:
			d += OWN
		if b["node"] != null and (b["node"] as VoxelGI).visible:
			d -= STAYS
		out.append([d, b, true])
	out.sort_custom(func(p: Array, q: Array) -> bool: return float(p[0]) < float(q[0]))
	var n := {}
	var many := 0
	for q: Array in out:
		var on := many < MANY
		for l: int in (q[1]["lots"] as Array):
			if (zones[lots[l]["zone"]] as Node3D).visible and int(n.get(l, 0)) >= MOST:
				on = false
		q[2] = on
		if on:
			many += 1
			for l: int in (q[1]["lots"] as Array):
				n[l] = int(n.get(l, 0)) + 1
	return out + no


func say() -> PackedStringArray:
	var out := PackedStringArray()
	for q: Dictionary in lots:
		var nm: Array = q["names"]
		out.append("%-9s %3d meshes touch %d: %s   %s%s" % [q["zone"], nm.size(), (q["of"] as Array).size(), ", ".join((q["of"] as Array).map(func(j: int) -> String: return boxes[j]["id"])),
			" ".join(nm.slice(0, 7)), " ..." if nm.size() > 7 else ""])
	for b: Dictionary in boxes:
		if not (b["into"] as Array).is_empty():
			out.append("%-9s reaches into %s" % [b["id"], ", ".join(b["into"])])
	return out
