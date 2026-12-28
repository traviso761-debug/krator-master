class_name KTrampleFeed
extends Node
## The trample field's feeder (docs/FEATURE-GAP-2026-12-21.md, "grass interaction"): what walks on the grass, handed to
## the 64x64 field (KratorFlora.TrampleField) a few times a second, so the sward bends where feet, hooves and wheels go.
##
## WHO TRAMPLES. Anything in the node group `k_trampler` (KTrampleFeed.GROUP):
##   a Node3D             its global position is one trampler. Optional metas: `k_trample_r` (radius, m; 0.45) and
##                        `k_trample_s` (strength 0..1; 0.95). Hidden nodes (not visible in the tree) are skipped.
##   any node with a      `k_tramplers() -> Array` method: a crowd or herd whose members are not nodes of their own
##   k_tramplers method   returns [{pos: Vector3 (world), radius: float, strength: float}] (radius and strength optional).
## So a player avatar, a party member, a cart or a herd animal needs one line: add_to_group("k_trampler").
## `extra` holds tramplers given by hand: a Node3D, a Callable returning the same Array as k_tramplers, or one such record.
##
## WHAT IS FED. Sinks, each a field in its own frame:
##   add_grass(g)         a KratorWorldGrass: its update_trample, in the stream's region metres (world + the origin)
##   add_field(f, off)    a KratorFlora.TrampleField a lawn builder bound to its own materials: field.step, in world
##                        metres, or shifted by `off` (a Callable returning the Vector3 to add to a world point)
## The grass systems attach the feeder themselves (KratorWorldGrass._ready; KratorFlora.attach_trample): a host edits nothing.
##
## THE COST. One step is a 4096-cell pass and a 64x64 texture upload, so it runs at `rate_hz` (15), only for a sink that
## is switched on and drawn, and not at all while nothing stands in the field and the last dents have sprung back.

const GROUP := &"k_trampler"
const DEFAULT_R := 0.45
const DEFAULT_S := 0.95

var rate_hz := 15.0
var extra: Array = []
var centre_fn: Callable = Callable()      # the field's centre in world metres (a Vector3); else the viewport's camera
var sinks: Array = []
var last := {"tramplers": 0, "written": 0, "steps": 0}   # the last tick: tramplers found, records handed on, sinks stepped
var _acc := 0.0
var _prev := {}                            # instance id -> the trampler's last world xz (its heading, for the push)


func add_grass(grass: Node) -> void:
	for s in sinks:
		if s.get("grass") == grass:
			return
	sinks.append({"grass": grass, "live": false, "was_on": false})


func add_field(field: RefCounted, offset_fn := Callable()) -> void:
	for s in sinks:
		if s.get("field") == field:
			return
	sinks.append({"field": field, "offset": offset_fn, "live": false, "was_on": true})


func _process(delta: float) -> void:
	_acc += delta
	if _acc < 1.0 / maxf(rate_hz, 1.0):
		return
	var dt := _acc
	_acc = 0.0
	tick(dt)


## every trampler now, in world metres: [{pos_xz: Vector2, vel_xz: Vector2, radius: float, strength: float}]
func gather(dt := 0.0) -> Array:
	var out := []
	var seen := {}
	var nodes: Array = []
	if is_inside_tree():
		nodes = get_tree().get_nodes_in_group(GROUP)
	for e in extra:
		if e is Node:
			if not nodes.has(e):
				nodes.append(e)
		elif e is Callable:
			if (e as Callable).is_valid():
				_records((e as Callable).call(), out)
		elif e is Dictionary:
			_records([e], out)
	for n_v in nodes:
		if not is_instance_valid(n_v):
			continue
		var n: Node = n_v
		if n.has_method("k_tramplers"):
			_records(n.call("k_tramplers"), out)
			continue
		var n3 := n as Node3D
		if n3 == null or not n3.is_inside_tree() or not n3.is_visible_in_tree():
			continue
		var p := n3.global_position
		var xz := Vector2(p.x, p.z)
		var id := n3.get_instance_id()
		var vel := Vector2.ZERO
		if _prev.has(id) and dt > 1e-4:
			vel = (xz - (_prev[id] as Vector2)) / dt
			if vel.length_squared() > 400.0:   # a placing, not a step
				vel = Vector2.ZERO
		seen[id] = xz
		out.append({"pos_xz": xz, "vel_xz": vel,
			"radius": float(n3.get_meta("k_trample_r", DEFAULT_R)), "strength": float(n3.get_meta("k_trample_s", DEFAULT_S))})
	_prev = seen
	return out


static func _records(list: Variant, out: Array) -> void:
	if not (list is Array):
		return
	for r_v in (list as Array):
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		var p: Variant = r.get("pos")
		if not (p is Vector3):
			continue
		var v: Variant = r.get("vel", Vector3.ZERO)
		var v3: Vector3 = v if v is Vector3 else Vector3.ZERO
		out.append({"pos_xz": Vector2((p as Vector3).x, (p as Vector3).z), "vel_xz": Vector2(v3.x, v3.z),
			"radius": float(r.get("radius", DEFAULT_R)), "strength": float(r.get("strength", DEFAULT_S))})


## the field's centre in world metres: centre_fn, else the camera, else the first trampler; null when there is none
func centre(tramplers: Array) -> Variant:
	if centre_fn.is_valid():
		var c: Variant = centre_fn.call()
		if c is Vector3:
			return Vector2((c as Vector3).x, (c as Vector3).z)
		if c is Vector2:
			return c
	if is_inside_tree():
		var cam := get_viewport().get_camera_3d()
		if cam != null:
			return Vector2(cam.global_position.x, cam.global_position.z)
	if not tramplers.is_empty():
		return tramplers[0]["pos_xz"]
	return null


## the tramplers of `all` (world metres) that reach a field `half` metres to a side round `centre_xz`, moved by `off`
static func within(all: Array, centre_xz: Vector2, half: float, off: Vector2) -> Array:
	var out := []
	for a_v in all:
		var a: Dictionary = a_v
		var p: Vector2 = a["pos_xz"]
		var r := float(a["radius"])
		if absf(p.x - centre_xz.x) > half + r or absf(p.y - centre_xz.y) > half + r:
			continue
		var q := a.duplicate()
		q["pos_xz"] = p + off
		out.append(q)
	return out


## one feed (the tests call it; _process calls it at rate_hz). Returns `last`.
func tick(dt: float) -> Dictionary:
	var all := gather(dt)
	last = {"tramplers": all.size(), "written": 0, "steps": 0}
	var c: Variant = centre(all)
	if c == null:
		return last
	var c_xz: Vector2 = c
	var keep := []
	for s_v in sinks:
		var s: Dictionary = s_v
		var grass: Variant = s.get("grass")
		var field: Variant = s.get("field")
		if grass != null:
			if not is_instance_valid(grass):
				continue
			keep.append(s)
			var g: Node = grass
			var on: bool = g.call("trample_on")
			if not on:
				if bool(s["was_on"]):   # switched off: the box goes off once, the field forgets
					g.call("update_trample", c_xz, [], dt)
					s["was_on"] = false
					s["live"] = false
				continue
			s["was_on"] = true
			var o3: Vector3 = g.call("trample_offset")
			var off := Vector2(o3.x, o3.z)
			var ag := within(all, c_xz, 12.0, off)
			if ag.is_empty() and not bool(s["live"]):
				continue
			g.call("update_trample", c_xz + off, ag, dt)
			last["written"] = int(last["written"]) + ag.size()
			last["steps"] = int(last["steps"]) + 1
			var f: Variant = g.get("trample_field")
			s["live"] = not ag.is_empty() or (f != null and float((f as RefCounted).call("max_depression")) > 0.0)
		elif field != null:
			keep.append(s)
			var fr: RefCounted = field
			var off2 := Vector2.ZERO
			var ofn: Callable = s.get("offset", Callable())
			if ofn.is_valid():
				var o: Variant = ofn.call()
				if o is Vector3:
					off2 = Vector2((o as Vector3).x, (o as Vector3).z)
			var ag2 := within(all, c_xz, 0.5 * float(fr.get("world_size_m")), off2)
			if ag2.is_empty() and not bool(s["live"]):
				continue
			fr.call("step", c_xz + off2, ag2, dt)
			last["written"] = int(last["written"]) + ag2.size()
			last["steps"] = int(last["steps"]) + 1
			s["live"] = not ag2.is_empty() or float(fr.call("max_depression")) > 0.0
	sinks = keep
	return last
