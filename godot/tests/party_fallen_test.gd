extends "res://tests/character/lying_test.gd"
## Those a fight puts down (krator/party/kparty_combat.gd in party_yard.tscn, its ground a slope here), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "party fallen test" -- \
##     godot --headless --path godot --script res://tests/party_fallen_test.gd
## Struck down, or thrown off their feet, dead or out cold: they lie on the ground, at rest, and stay so while the others
## fight on. Woken in the fight, come to after it, or up and away: they get up from where they lie; nobody jumps, turns
## about, slides or goes down again. One bound from the slope is upright. And the dead of Esper (esper/es_dead.gd) lie on
## the ground as they are taken over from a fight, on the litter's cloth, and on the ground again where they are laid out,
## the town's own ground wherever it stands in the world.
const PUSH := Vector3(3.5, 1.5, 0.6)
const SLOPE := 15.0
const TURN := 15.0               # degrees the way from the hips to the head may turn in the step it begins to get up in

var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var cap: Node = null


## what esper/es_dead.gd asks of its town
class Town extends Node3D:
	class Hill extends RefCounted:
		func height_at(x: float, z: float) -> float:
			return 0.25 * x + 0.1 * z
	var clock_min := 0.0
	var laid := {"centre": [0.0, 0.0], "gates": [], "fields": []}
	var band := {}
	var ground := Hill.new()
	var places := {}
	var _viewer := Vector3.ZERO
	func _add_place(id: String, d: Dictionary) -> Dictionary:
		places[id] = d
		return d
	func _cit(_id: String) -> Dictionary:
		return {}


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:                            # (a script error ends _process: the count below was never reached)
		print("FAIL  the test stopped on an error")
		quit(1)
		return true
	party = yard.get("party")
	combat = yard.get("combat")
	cap = yard.get("captives")
	var land := func(x: float, z: float) -> float: return tan(deg_to_rad(SLOPE)) * (0.6 * x + 0.8 * z)
	party.set("ground_y", land)
	var mates: Array = party.get("members")
	var raiders: Array = yard.call("raid", 6, 9.0, 0.6)
	for m: Node3D in mates + raiders:
		m.set("ground_y", land)
		_strip(_fig(m))                  # (the skin under clothes is not there to be measured)
	_run(30)
	var under := func(p: Vector3) -> float: return land.call(p.x, p.z)
	var down: Array = raiders + [mates[1], mates[2]]
	var thrown := [raiders[1], raiders[4], mates[2]]
	var how := {}
	for i in down.size():
		var m: Node3D = down[i]
		var fo: Dictionary = combat.call("fighter", m)
		if m in thrown:
			combat.call("_on_knocked", fo["brain"], PUSH.rotated(Vector3.UP, 1.3 * i))
		combat.call("_down", fo, {}, "chest", "dead" if i == 0 else "ko")
		fo["ko_t"] = -1000.0             # (nobody comes to unasked here)
		how[m] = "%s, %s" % [m.get("who"), "thrown" if m in thrown else String(_fig(m)._clip)]
	_run(270)
	var good := true
	var at := {}
	for m: Node3D in down:
		at[m] = _joints(_fig(m))
	_run(60)
	var crept := 0.0
	for m: Node3D in down:
		_ground("%s: lies on the ground" % how[m], _fig(m), IN, ROUGH, under)
		good = good and _fig(m).get("lying") == true
		crept = maxf(crept, _apart(at[m], _joints(_fig(m))))
	ok("all of them at rest, and they stay as they lie", good and crept <= STILL, "%.1f mm in a second" % (crept * 1000.0))
	# one from a fall and one from a throw each: woken in the fight; of the party, come to after it; raiders, up and away
	for m: Node3D in [raiders[3], raiders[4]]:
		var was := _joints(_fig(m))
		combat.call("_wake", combat.call("fighter", m))
		_gets_up("%s: woken in the fight" % how[m], m, was, true)
	for m: Node3D in [mates[1], mates[2]]:
		var was := _joints(_fig(m))
		cap.call("_rise", m)
		_gets_up("%s: comes to" % how[m], m, was)
	for m: Node3D in [raiders[1], raiders[2]]:
		var was := _joints(_fig(m))
		cap.call("_take_from_fight", m)
		cap.call("_walk_off", m)
		_gets_up("%s: up and away" % how[m], m, was)
	# bound from where it lay
	var m: Node3D = raiders[5]
	cap.call("_take_from_fight", m)
	cap.call("bind", m, (cap.get("restraints") as Dictionary).keys()[0])
	_run(30)
	var lean := rad_to_deg(_fig(m).skeleton.basis.get_rotation_quaternion().get_angle())
	ok("%s: bound from the slope, it is upright" % how[m], lean < 0.1 and _joints(_fig(m))[0].y - m.global_position.y > 0.6,
		"it leans %.1f degrees, the head %.2f m up" % [lean, _joints(_fig(m))[0].y - m.global_position.y])
	_esper()
	print("party_fallen_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the dead a fight hands to Esper's bearers
func _esper() -> void:
	var town := Town.new()
	root.add_child(town)
	var dead: Node = load("res://esper/es_dead.gd").new()
	root.add_child(dead)
	dead.call("setup", town)
	var hill := func(p: Vector3) -> float: return town.ground.height_at(p.x, p.z)
	var holder := Node3D.new()
	root.add_child(holder)
	var fig := _figure("mpfb_male", true)
	fig.reparent(holder, false)
	holder.position = Vector3(4.0, town.ground.height_at(4.0, 3.0), 3.0)
	holder.rotation.y = 0.7
	fig.set("ground", hill)
	_stand(fig, true)
	_fall(fig, "knock_down")
	for k in 150:
		_step(fig, true)
	var body: Node3D = dead.call("from_fallen", fig, holder, "one", "friend", "the test")
	_ground("Esper's dead: taken over from a fight, it lies on the ground", body.get("fig"), IN, ROUGH, hill)
	dead.call("_lift", body.get("cid"), {"bearers": ["a", "b"], "arrived": {"a": 1, "b": 1}, "place": "es.pit", "dest": "es.burial"}, 1.0)
	dead.call("frame")
	var cloth: Node3D = (body.get("litter") as Node3D).get_child(2)
	_ground("... on the litter, it lies on the cloth", body.get("fig"), IN, ROUGH, func(_p: Vector3) -> float: return cloth.global_position.y + 0.01)
	var id: String = dead.call("unseen", "two", "enemy", Vector2(-3.0, 2.0))
	dead.call("frame")
	var unseen: KCharFigure = ((dead.get("bodies") as Dictionary)[id] as Node3D).get("fig")
	_strip(unseen)
	_ground("... and one the town never saw fall lies on the ground", unseen, IN, ROUGH, hill)
	# the town at its pin in the open world (xanadu/xa_placed_sites_mount.gd), far off and turned
	var pin := Node3D.new()
	pin.transform = Transform3D(Basis(Vector3.UP, 2.1), Vector3(300.0, 40.0, -200.0))
	root.add_child(pin)
	var there: Node = load("res://esper/es_dead.gd").new()
	pin.add_child(there)
	there.call("setup", town)
	var own := func(p: Vector3) -> float:
		var at := pin.to_local(p)
		return pin.to_global(Vector3(at.x, town.ground.height_at(at.x, at.z), at.z)).y
	id = there.call("unseen", "three", "enemy", Vector2(-3.0, 2.0))
	there.call("frame")
	var far: Node3D = (there.get("bodies") as Dictionary)[id]
	_strip(far.get("fig"))
	_ground("... and where the town stands at its pin in the open world", far.get("fig"), IN, ROUGH, own)
	var job := {"bearers": ["a", "b"], "arrived": {"a": 1, "b": 1}, "place": "es.pit", "dest": "es.burial"}
	there.call("_lift", id, job, 1.0)
	there.call("_set_down", id, job, 2.0)
	_ground("... laid out for its funeral there", far.get("fig"), IN, ROUGH, own)


func _strip(fig: KCharFigure) -> void:
	var rec: Dictionary = fig.record.duplicate(true)
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	fig.apply(rec)


func _fig(m: Node3D) -> KCharFigure:
	return m.get("fig")


func _run(steps: int) -> void:
	for k in steps:
		party.call("step", DT, Vector3.ZERO)
		combat.call("step", DT)
		cap.call("step", DT)


func _heading(at: PackedVector3Array) -> float:
	return atan2(at[0].x - at[1].x, at[0].z - at[1].z)


## up from where it lay (`was`): no joint jumps, it keeps its way round, its node stays where it stands until it is up (in
## a fight those who crowd each other are eased apart), and it does not go down again
func _gets_up(what: String, m: Node3D, was: PackedVector3Array, fights := false) -> void:
	var from := _heading(was)
	var node := Vector3.INF
	var first := 0.0
	var turned := 0.0
	var most := 0.0
	var slid := 0.0
	var again := ""
	var rising := true
	for k in 150:
		_run(1)
		var now := _joints(_fig(m))
		if k == 0:
			first = _apart(was, now)
			turned = absf(rad_to_deg(angle_difference(from, _heading(now))))
			node = m.global_position
		elif rising:
			most = maxf(most, _apart(was, now))
		if k < 60:
			slid = maxf(slid, Vector2(m.global_position.x - node.x, m.global_position.z - node.z).length())
		rising = rising and _fig(m)._clip == "ual_get_up"
		if not rising and _fig(m)._clip in FALLS:
			again = _fig(m)._clip
		was = now
	var up := _fig(m).skeleton.global_basis.y.angle_to(Vector3.UP) < 0.002 and was[0].y - m.global_position.y > 0.6
	ok(what + ", it gets up from where it lies", first <= JUMP and turned <= TURN and most <= SWING and (fights or slid <= 0.05) and again == "" and not rising and up,
		"a joint goes %.0f mm at most in the first step, %.0f in a later one; turned %.0f degrees in it; slid %.2f m; %s" % [
			first * 1000.0, most * 1000.0, turned, slid, "then into %s" % again if again != "" else ("it stays up" if up else "it does not stand")])
