class_name KratorDoorPeople
extends RefCounted
## A town's people open its doors (krator/kit_doors.gd) as they come to them, and the doors fall shut behind them. The host
## says who walks where, each time that is wanted (`due`, `look`); a door across the way of one of them is opened in time for its leaf to be out of
## the way, stays open while anybody is in it, and is shut a moment after. What the player has opened, or the host leaves open,
## is not touched, and a locked door stays shut.

const OPENS := 2.0              # metres before it: a leaf takes half a second, and may be as wide as one walks in another
const BEHIND := 0.7             # and so far past it one is out of its way
const BESIDE := 0.3             # metres past its jambs a way may go and still be meant for it
const STAYS := 0.6              # seconds it is open after that
const LOOKS := 0.05             # seconds between two looks at who comes (one who sets off beside a door is at it in half a second)
const CELL := 6.0

var _of := {}                   # cell -> [the doors in reach of it]
var _known := -1                # so many doors were in the rig when that was made
var _ours := {}                 # door's id -> [the door, the seconds until it is shut]
var _since := 0.0


## a frame has gone by: whether it is time to look at who comes
func due(rig: Dictionary, dt: float) -> bool:
	_since += dt
	if _since < LOOKS or rig.is_empty():
		return false
	for id: String in _ours.keys():
		_ours[id][1] -= _since
	_since = 0.0
	if (rig.get("doors", []) as Array).size() != _known:
		_look_up(rig)
	return true


## whether there is any door about a place (the host need not say where one goes who is by none)
func about(at: Vector3) -> bool:
	return _of.has(Vector2i(floori(at.x / CELL), floori(at.z / CELL)))


## `who`: [[where one is, where it will be some way on (OPENS metres; the same place: it stands)] ...], in the world
func look(who: Array) -> void:
	for w: Array in who:
		var at: Vector3 = w[0]
		for d: Dictionary in _of.get(Vector2i(floori(at.x / CELL), floori(at.z / CELL)), []):
			var e: Dictionary = d["e"]
			var mine := _ours.has(e["id"])
			if not mine and float(e["target"]) > 0.5 or KratorKitDoors.is_locked(e):
				continue
			if not _in_way(d, at, w[1], mine):
				continue
			_ours[e["id"]] = [e, STAYS]
			_aim(e, 1.0)
	for id: String in _ours.keys():
		var e: Dictionary = _ours[id][0]
		if float(e["target"]) < 0.5:         # (somebody else has shut it)
			_ours.erase(id)
		elif _ours[id][1] <= 0.0:
			_aim(e, 0.0)
			_ours.erase(id)


## the doors it has opened are the host's now (all of them opened, or shut, at once)
func let_go() -> void:
	_ours.clear()


func _look_up(rig: Dictionary) -> void:
	_of.clear()
	_known = (rig["doors"] as Array).size()
	for e: Dictionary in rig["doors"]:
		var rec: Dictionary = e["rec"]
		if str(rec.get("kind", "swing")) == "hatch":
			continue
		var yaw := float(rec.get("yaw", 0.0))
		var root: Variant = e.get("rig_root", e.get("node"))
		var turn := (root as Node3D).global_basis.get_euler().y if root is Node3D and (root as Node3D).is_inside_tree() else 0.0
		var d := {"e": e, "p": KratorKitDoors.door_world_pos(e), "n": Vector3(sin(yaw + turn), 0.0, cos(yaw + turn)), "half": float(rec["w"]) * 0.5, "h": float(rec["h"])}
		var reach := OPENS + float(d["half"])
		var p: Vector3 = d["p"]
		for i in range(floori((p.x - reach) / CELL), floori((p.x + reach) / CELL) + 1):
			for k in range(floori((p.z - reach) / CELL), floori((p.z + reach) / CELL) + 1):
				var c := Vector2i(i, k)
				if not _of.has(c):
					_of[c] = []
				_of[c].append(d)


## whether a door is across the way from here to there, or one is in it still
static func _in_way(d: Dictionary, at: Vector3, to: Vector3, open: bool) -> bool:
	var p: Vector3 = d["p"]
	if at.y > p.y + 0.3 or at.y < p.y - 0.5 * float(d["h"]) - 0.8:
		return false
	var n: Vector3 = d["n"]
	var u := Vector3(n.z, 0.0, -n.x)
	var a := (at - p).dot(n)
	var wide: float = d["half"] + BESIDE
	if absf(a) < BEHIND and open and absf((at - p).dot(u)) < wide:
		return true
	var b := (to - p).dot(n)
	if a * b > 0.0 or absf(a - b) < 0.05:
		return false
	return absf((at.lerp(to, a / (a - b)) - p).dot(u)) < wide


static func _aim(e: Dictionary, target: float) -> void:
	e["target"] = target
	if not bool(e.get("_in_active", false)) and e.get("active_list") is Array:
		e["_in_active"] = true
		(e["active_list"] as Array).append(e)
