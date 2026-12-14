## The isle towns' houses one can walk into: near the walker a lot's one solid footprint box (es_town.gd build_colliders,
## kept per lot by is_town.gd `walk_lots`) is switched off and the piece's own boxes put in its place
## (krator/kit_walk_boxes.gd: its floors, porches, steps and walls from its mesh, its doorways open, the kit's door
## leaves colliding by themselves). Away again, the solid box comes back. Only the lots round the walker carry their
## boxes: 1,857 houses of a few hundred boxes each would be half a million shapes.
extends Node

const R_IN := 55.0                  # a lot this near the walker takes its walk-in boxes
const R_OUT := 75.0                 # and gives them back past this
const CELL := 40.0
const TICK_S := 0.35

var host: Node = null
var town: RefCounted = null
const KitWalkBoxes := preload("res://krator/kit_walk_boxes.gd")
var wb: RefCounted = KitWalkBoxes.new()
var _grid := {}                     # Vector2i -> [lot index]
var _active := {}                   # lot index -> StaticBody3D
var _t := 0.0
var stats := {"swapped": 0, "boxes": 0, "lots": 0}


func setup(h: Node, t: RefCounted) -> void:
	host = h
	town = t
	var lots: Array = town.get("walk_lots")
	for i in lots.size():
		var L: Dictionary = (lots[i] as Dictionary)["L"]
		var k := Vector2i(int(floor(float(L["x"]) / CELL)), int(floor(float(L["z"]) / CELL)))
		if not _grid.has(k):
			_grid[k] = []
		(_grid[k] as Array).append(i)
	stats["lots"] = lots.size()


func _process(dt: float) -> void:
	_t += dt
	if _t < TICK_S or host == null:
		return
	_t = 0.0
	var w: Node3D = host.get("walker")
	if w == null:
		return
	update_at(w.global_position)


## put the walk-in boxes on every lot within R_IN of p (once its piece's boxes are worked out), give them back past R_OUT
func update_at(p: Vector3) -> void:
	var lots: Array = town.get("walk_lots")
	var city: Object = town.get("city")
	var protos: Dictionary = city.get("protos") if city != null else {}
	var c := Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))
	var reach := int(ceil(R_IN / CELL))
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			for i: int in (_grid.get(c + Vector2i(dx, dz), []) as Array):
				if _active.has(i):
					continue
				var e: Dictionary = lots[i]
				var L: Dictionary = e["L"]
				if Vector2(float(L["x"]) - p.x, float(L["z"]) - p.z).length() > R_IN:
					continue
				var pid: String = str(e["pid"])
				if not protos.has(pid):
					continue
				wb.request(pid, protos[pid])
				if not wb.ready(pid):
					continue
				_swap_in(i, e, wb.boxes(pid))
	for i2: int in _active.keys():
		var L2: Dictionary = (lots[i2] as Dictionary)["L"]
		if Vector2(float(L2["x"]) - p.x, float(L2["z"]) - p.z).length() > R_OUT:
			(_active[i2] as Node).queue_free()
			_active.erase(i2)
			((lots[i2] as Dictionary)["cs"] as CollisionShape3D).disabled = false


## everything ready now (tests: no worker to wait on): the lots round p swapped at once
func update_now(p: Vector3) -> void:
	for _k in 400:
		update_at(p)
		var lots: Array = town.get("walk_lots")
		var pending := false
		for i in lots.size():
			var L: Dictionary = (lots[i] as Dictionary)["L"]
			if Vector2(float(L["x"]) - p.x, float(L["z"]) - p.z).length() <= R_IN and not _active.has(i) \
					and (town.get("city").get("protos") as Dictionary).has(str((lots[i] as Dictionary)["pid"])):
				pending = true
				break
		if not pending:
			return
		OS.delay_msec(25)


func _swap_in(i: int, e: Dictionary, boxes: Array) -> void:
	var L: Dictionary = e["L"]
	var body := StaticBody3D.new()
	body.name = "WalkIn_%d" % i
	body.transform = Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
	for b: AABB in boxes:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = b.size
		cs.shape = bs
		cs.position = b.get_center()
		body.add_child(cs)
	add_child(body)
	(e["cs"] as CollisionShape3D).disabled = true
	_active[i] = body
	stats["swapped"] = int(stats["swapped"]) + 1
	stats["boxes"] = int(stats["boxes"]) + boxes.size()


func is_walk_in(i: int) -> bool:
	return _active.has(i)
