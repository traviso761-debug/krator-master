extends SceneTree
## Whose body is whose among Darling's people (kyrene_fall/kf_people.gd `_draw`): their records and their rooms on flat ground, no town and no packs:
##   python3 tools/harness.py lock --desc "Darling's people and the bodies they get" --lane auto --stall 60 -- godot --headless --path godot -s res://tests/kyrene_crowd_test.gd
## Everyone near by, grown or a child, has a body of their own, stands at their own place, and is asked for once; nobody waits for a body.

const People := preload("res://kyrene_fall/kf_people.gd")
const Rooms := preload("res://kyrene_fall/kf_rooms.gd")

var bad := 0


## flat ground, for the town's
class Flat extends Node3D:
	var _base := 0.0

	func _xz(s: float, c: float) -> Vector2:
		return Vector2(s, c)

	func height(_x: float, _z: float) -> float:
		return 0.0


## the shared crowd without its figures: who was asked for how often, and who is bound to which body
class Crowd extends KratorSimCrowd:
	var asked := {}
	var bound := {}

	func _ready() -> void:
		pass

	func _process(_dt: float) -> void:
		pass

	func _instantiate_npc(spec: Dictionary) -> Dictionary:
		asked[spec.id] = int(asked.get(spec.id, 0)) + 1
		var e := {"id": spec.id, "actor": Node3D.new(), "idle_clip": "idle"}
		if spec.has("age"):
			e.age = spec.age
		npcs.append(e)
		return e

	func step_external_pool(_dt: float, _eye: Vector3, on: Dictionary) -> void:
		bound = on


func _init() -> void:
	var flat := Flat.new()
	var rooms := Rooms.new()
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/darling.json")).pieces:
		if not Rooms.room_of(p).is_empty():
			rooms.add(flat, p, p.s, 0.0, p.c, atan2(p.fs, p.fc))
	var all: Array = People.doc().people

	# a grown one with a child for their nearest neighbour, ten in the morning
	var town: Node3D = _town(flat, rooms)
	var out := {}
	for n in all.size():
		var w: Dictionary = town.where(n, town.hour)
		if w.seen:
			out[n] = w.pos
	var eye := Vector3.INF
	var child := -1
	for n: int in out:
		if int(all[n].age) >= 13 and eye == Vector3.INF:
			var by: Array = out.keys().filter(func(m: int) -> bool: return m != n)
			by.sort_custom(func(a: int, b: int) -> bool: return out[a].distance_squared_to(out[n]) < out[b].distance_squared_to(out[n]))
			if int(all[by[0]].age) < 13 and out[by[0]].distance_to(out[n]) > 0.5 and out[by[30]].distance_to(out[n]) < 60.0:
				eye = out[n]
				child = by[0]
	_ok(child >= 0, "somebody grown stands next to a child: %s, %d" % [all[child].id, int(all[child].age)])

	town.settle(eye)
	var got := _told(town)
	_ok(got.wrong.is_empty() and got.grown > 25 and got.children > 3, "everyone drawn is in their own body at their own place: %d grown, %d children, %s" % [got.grown, got.children, got.wrong.slice(0, 3)])
	_ok(got.short == 0 and got.asked == 1, "nobody near by waits for a body (%d), and each is asked for once (at the most %d times)" % [got.short, got.asked])
	# negative: a body bound to somebody else, and one that stands elsewhere, are seen
	var on: Array = town.crowd.bound.keys()
	town.crowd.bound[on[0]] = "somebody else"
	town.crowd.npcs[on[1]].world_pos += Vector3.RIGHT
	_ok(_told(town).wrong.size() == 2, "negative: one bound to somebody else and one moved a metre are told")
	print("KYRENE CROWD: %s" % ("PASS" if bad == 0 else "FAILED (%d)" % bad))
	quit(1 if bad > 0 else 0)


func _town(flat: Node3D, rooms: RefCounted) -> Node3D:
	var town: Node3D = People.new()
	town.h = flat
	town.rooms = rooms
	town.hour = 10.0
	town.time_moves = false
	town.crowd = Crowd.new()
	return town


## {wrong: bodies that are not at their own person's place or bound to someone else, grown, children: drawn; short: those among the
## nearest who have no body; asked: the most often one was asked for}
func _told(town: Node3D) -> Dictionary:
	var all: Array = People.doc().people
	var wrong := []
	var n := {true: 0, false: 0}
	var have := {}
	for i in town.crowd.npcs.size():
		var e: Dictionary = town.crowd.npcs[i]
		var p: Dictionary = all[int(e.who)]
		have[int(e.who)] = true
		n[KratorSimCrowd.is_child(e)] += 1
		if town.crowd.bound.has(i) and (town.crowd.bound[i] != e.id or e.id != p.id):
			wrong.append("%s bound as %s" % [e.id, town.crowd.bound[i]])
		elif town.crowd.bound.has(i) and e.world_pos.distance_to(town.where(int(e.who), town.hour).pos) > 0.01:
			wrong.append("%s is not at their own place" % e.id)
	var short := 0
	for q: Array in town._near:
		short += int(not have.has(q[1]))
	var most := 0
	for n_asked: int in town.crowd.asked.values():
		most = maxi(most, n_asked)
	return {"wrong": wrong, "grown": n[false], "children": n[true], "short": short, "asked": most}


func _ok(good: bool, what: String) -> void:
	print("%s %s" % ["ok  " if good else "FAIL", what])
	bad += int(not good)
