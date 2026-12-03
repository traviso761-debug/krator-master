class_name KMechCrew
extends Node
## The people aboard a Mechs kit walker (kits/mechs: no one is drawn aboard since 2026-12-02; each walker carries its
## places, KratorMechs.seats, exported by tools/vehicles_pack.py as the prototype's `seats`). A place is a pilot's seat
## (it drives the machine), a rider's post or a gunner's: a Marker3D on the walker's rig, so whoever is in it moves with
## the walker's strides and strikes. A person (a party member, a KFightBody: any Node3D with a figure) climbs on from the
## board spot on the ground beside the walker, sits (or stands) in the place, and climbs off again.
##
## The rule (the owner, 2026-12-02): a walker works only while a pilot sits in a pilot's seat who can act. A pilot
## killed or knocked out (KPartyCombat downs them), paralysed or held in stasis leaves the walker standing dead where it
## is, until another person climbs into the seat (the fallen pilot is taken off first: `unseat`).
##
##   var crew := KMechCrew.attach(creature, meta["seats"], off)     # (KCombatCreature.mech does it)
##   crew.board(person, "")          -> the seat's id, "" if none free (a pilot's seat first, for anyone)
##   crew.leave(person)              -> it climbs down to its board spot
##   crew.pilot()                    -> the person in the first pilot's seat, or null
##   crew.can_drive(able: Callable)  -> a pilot aboard for whom able(person) is true
##   each frame: crew.step(dt)       (the climbs)

signal boarded(person: Node3D, seat_id: String)
signal left(person: Node3D, seat_id: String)

const CLIMB_S := 1.1
## the hips of the figure's "sit" clip above its feet' origin: the figure's origin goes this far under the seat's top
const SIT_HIPS := 0.5

var mech: Node3D = null
var seats: Array = []            # [{id, role, pose, enclosed, marker: Marker3D, board: Vector3 (mech local), person}]
var _climbs: Array = []          # [{person, seat, t, up: bool, from: Transform3D (global)}]


static func attach(p_mech: Node3D, recs: Array, off: Vector3, on: Node3D = null) -> KMechCrew:
	var c := KMechCrew.new()
	c.name = "Crew"
	c.mech = p_mech
	var host: Node3D = on if on != null else p_mech
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var at: Array = r.get("at", [0, 0, 0])
		var bd: Array = r.get("board", [0, 0, 0])
		var mk := Marker3D.new()
		mk.name = ("Seat_" + String(r.get("id", "seat"))).validate_node_name()
		mk.position = Vector3(float(at[0]), float(at[1]), float(at[2])) + off
		mk.rotation.y = float(r.get("ry", 0.0))
		host.add_child(mk)
		c.seats.append({"id": String(r.get("id", "")), "role": String(r.get("role", "rider")), "pose": String(r.get("pose", "sit")),
			"enclosed": bool(r.get("enclosed", false)), "marker": mk,
			"board": Vector3(float(bd[0]) + off.x, 0.0, float(bd[2]) + off.z), "person": null})
	p_mech.add_child(c)
	return c


func seat(id: String) -> Dictionary:
	for s_v: Variant in seats:
		if String((s_v as Dictionary)["id"]) == id:
			return s_v
	return {}


func seat_of(person: Node3D) -> Dictionary:
	for s_v: Variant in seats:
		if (s_v as Dictionary)["person"] == person:
			return s_v
	return {}


func has_pilot_seat() -> bool:
	for s_v: Variant in seats:
		if String((s_v as Dictionary)["role"]) == "pilot":
			return true
	return false


## the person in the first occupied pilot's seat (not one still climbing in), or null
func pilot() -> Node3D:
	for s_v: Variant in seats:
		var s: Dictionary = s_v
		if String(s["role"]) == "pilot" and s["person"] != null and not _climbing(s["person"]):
			return s["person"]
	return null


## a pilot sits in a pilot's seat for whom able(person) is true (it lives, it is not out, it can act)
func can_drive(able: Callable = Callable()) -> bool:
	for s_v: Variant in seats:
		var s: Dictionary = s_v
		if String(s["role"]) != "pilot" or s["person"] == null or _climbing(s["person"]):
			continue
		if not able.is_valid() or bool(able.call(s["person"])):
			return true
	return false


func aboard() -> Array:
	var out: Array = []
	for s_v: Variant in seats:
		if (s_v as Dictionary)["person"] != null:
			out.append((s_v as Dictionary)["person"])
	return out


## where a person stands to climb on to a seat (world space)
func board_spot(id: String = "") -> Vector3:
	var s := seat(id) if id != "" else _free_seat()
	if s.is_empty() and not seats.is_empty():
		s = seats[0]
	if s.is_empty():
		return mech.global_position
	return mech.to_global(s["board"])


func _free_seat() -> Dictionary:
	for want: String in ["pilot", "gunner", "rider"]:
		for s_v: Variant in seats:
			var s: Dictionary = s_v
			if String(s["role"]) == want and s["person"] == null:
				return s
	return {}


## `person` climbs into a seat: `id`, or the first free one (a pilot's first). Returns the seat's id, "" if none
## (the seat is taken, or the walker has no place aboard). The climb takes CLIMB_S; the person is aboard at once
func board(person: Node3D, id: String = "") -> String:
	if person == null or not seat_of(person).is_empty():
		return String(seat_of(person).get("id", ""))
	var s := seat(id) if id != "" else _free_seat()
	if s.is_empty() or s["person"] != null:
		return ""
	s["person"] = person
	var from := person.global_transform if person.is_inside_tree() else Transform3D(Basis(), board_spot(String(s["id"])))
	if person.get_parent() != null:
		person.get_parent().remove_child(person)
	(s["marker"] as Node3D).add_child(person)
	person.global_transform = from
	for prop: String in ["slaved"]:
		if prop in person:
			person.set(prop, true)
	if person.has_method("stop"):
		person.call("stop")
	if "moving" in person:
		person.set("moving", false)
	person.set_meta("krator_aboard", mech)
	_climbs.append({"person": person, "seat": s, "t": 0.0, "up": true, "from": from})
	_play(person, "walk")
	boarded.emit(person, String(s["id"]))
	return String(s["id"])


## `person` climbs down to the seat's board spot and is put under `to` (the walker's parent if null), on the ground
## there. A fallen pilot is taken off this way too (unseat): it is laid on the ground, not walked down
func leave(person: Node3D, to: Node = null, fallen: bool = false) -> bool:
	var s := seat_of(person)
	if s.is_empty():
		return false
	for c_v: Variant in _climbs.duplicate():
		if (c_v as Dictionary)["person"] == person:
			_climbs.erase(c_v)
	var spot := mech.to_global(s["board"])
	var from := person.global_transform
	s["person"] = null
	person.remove_meta("krator_aboard")
	var dest: Node = to if to != null else mech.get_parent()
	person.get_parent().remove_child(person)
	dest.add_child(person)
	if fallen:
		person.global_position = spot
		person.rotation = Vector3(0.0, person.rotation.y, 0.0)
	else:
		person.global_transform = from
		_climbs.append({"person": person, "seat": s, "t": 0.0, "up": false, "from": from, "spot": spot})
	if "slaved" in person and fallen:
		person.set("slaved", true)
	elif "slaved" in person:
		person.set("slaved", true)          # (until the climb down is done)
	left.emit(person, String(s["id"]))
	return true


## a pilot (or anyone) who fell in their seat is taken off and laid beside the walker, so the seat is free again
func unseat(person: Node3D, to: Node = null) -> bool:
	return leave(person, to, true)


func _climbing(person: Node3D) -> bool:
	for c_v: Variant in _climbs:
		if (c_v as Dictionary)["person"] == person:
			return true
	return false


func step(dt: float) -> void:
	for c_v: Variant in _climbs.duplicate():
		var c: Dictionary = c_v
		var p := c["person"] as Node3D
		if not is_instance_valid(p):
			_climbs.erase(c)
			continue
		c["t"] = float(c["t"]) + dt
		var u := clampf(float(c["t"]) / CLIMB_S, 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var s: Dictionary = c["seat"]
		var mk := s["marker"] as Node3D
		var from: Transform3D = c["from"]
		var to_x: Transform3D
		if bool(c["up"]):
			to_x = mk.global_transform * Transform3D(Basis(), _seat_drop(s))
		else:
			to_x = Transform3D(Basis(Vector3.UP, from.basis.get_euler().y), c["spot"])
		var pos := from.origin.lerp(to_x.origin, e)
		# (up the leg and over: a rise that peaks above both ends)
		pos.y += sin(u * PI) * 0.6
		p.global_transform = Transform3D(from.basis.slerp(to_x.basis, e), pos)
		if u >= 1.0:
			_climbs.erase(c)
			if bool(c["up"]):
				p.transform = Transform3D(Basis(), _seat_drop(s))
				_play(p, "sit" if String(s["pose"]) == "sit" else "idle")
			else:
				if "slaved" in p:
					p.set("slaved", false)
				_play(p, "idle")


## the person's origin (its feet) below the seat's marker: under the hips for a seat, on the floor for a post
func _seat_drop(s: Dictionary) -> Vector3:
	return Vector3(0.0, -SIT_HIPS, 0.0) if String(s["pose"]) == "sit" else Vector3.ZERO


func _play(person: Node3D, clip: String) -> void:
	var fig: Variant = person.get("fig") if "fig" in person else null
	if fig == null or not (fig is Node):
		return
	var pl: AnimationPlayer = (fig as Node).get("player") as AnimationPlayer if "player" in fig else null
	if pl == null:
		return
	var want := clip if pl.has_animation(clip) else ("idle" if pl.has_animation("idle") else "")
	if want != "" and (fig as Node).has_method("play"):
		(fig as Node).call("play", want)
