extends SceneTree
## What a fall does (kf_hurt.gd): the pump hall's kills and gives back the last save; lesser ones break legs, which are splinted and knit.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_fall_hurt_test.gd      Each check with a negative that must fail.

const Core := preload("res://kyrene_fall/kf_core.gd")
const Save := preload("res://kyrene_fall/kf_save.gd")
const MINE := "user://test_kyrene_hurt.json"

var bad := 0
var s: Node3D
var f: CharacterBody3D
var sc: CanvasLayer


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	for x in ["", ".tmp"]:
		_drop(MINE + x)
	Save.path = MINE
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	root.add_child(s)
	await _frames(3)
	await s.walk(-1420.0, 352.0, -1180.0, 304.0)
	f = s._foot
	sc = f.scavenge
	var core: RefCounted = s._core
	# --- drops onto the core's own floor
	var seen := {}
	for m: float in [3.0, 6.0, 10.0, 20.0, 40.0]:
		f.hurt.from_dict({})
		seen[m] = await _fall(core.at(1580.0, 0.0, 0.0), m)
	print("     ", seen)
	ok("3 m is a jump down, 6 m a bruise", seen[3.0].wounds == 0 and seen[6.0].wounds > 0 and seen[6.0].broken == "" and seen[6.0].pace == 1.0, seen[10.0].wounds == 0)
	ok("10 m breaks a leg and puts one out, 20 m both and more", seen[10.0].broken != "" and seen[10.0].out and not seen[10.0].dead and not seen[20.0].dead and seen[20.0].wounds > seen[10.0].wounds, seen[6.0].out)
	ok("40 m kills", seen[40.0].dead, seen[20.0].dead)
	# --- a broken leg: slow, splinted with scrap, and in days whole
	f.hurt.from_dict({})
	await _fall(core.at(1580.0, 0.0, 0.0), 10.0)
	var still: Vector3 = f.position
	f.go = PackedVector2Array([Vector2(core.at(1570.0, 0.0, 0.0).x, core.at(1570.0, 0.0, 0.0).z)])
	await _frames(60)
	var lay: bool = f.position.distance_to(still) < 0.05
	await _frames(int(f.hurt.OUT * 60.0))
	ok("out cold one lies still, then comes to and crawls on", lay and f.hurt.up() and f.position.distance_to(still) > 0.3, f.hurt.pace() > 0.5)
	f.go = PackedVector2Array()
	_key(KEY_H)
	var without: bool = f.hurt.broken() == ""
	sc.salvage.inv.add("scrapgoods", 1)
	_key(KEY_H)
	ok("a length of scrap splints it, and is used up; nothing does not", f.hurt.broken() == "" and sc.salvage.inv.count("scrapgoods") == 0 and f.hurt.pace() == 0.75, without)
	var early: float = f.hurt.pace()
	KCombatWounds.advance(f.hurt.st, 60.0)
	ok("in two and a half days it is knit", f.hurt.pace() == 1.0, early == 1.0)
	# --- the way everyone goes is safe, and the edge is where one walks off it
	f.hurt.from_dict({})
	sc.salvage.inv.add("relics", 1)
	f.position = core.at(1517.0, 8.0, 0.1)
	f.velocity = Vector3.ZERO
	await _frames(10)
	s.save.save()
	sc.salvage.inv.add("relics", 1)                                              # found since, and lost
	var e: Vector3 = core.at(1517.0, 24.0, 0.0)
	f.go = PackedVector2Array([Vector2(core.at(1511.0, 11.0, 0.0).x, core.at(1511.0, 11.0, 0.0).z), Vector2(core.at(1511.0, 24.0, 0.0).x, core.at(1511.0, 24.0, 0.0).z)])
	var n := 0
	while not f.hurt.dead and n < 60 * 40:
		n += 1
		await physics_frame
	print("     off the edge at %.1f m, dead after %.0f m and %.1f s" % [f.stood.y - e.y, f.hurt.drop, n / 60.0])
	ok("walking into the pump hall's hole is a fall of over 600 m, and death", f.hurt.dead and f.hurt.drop > 600.0, f.hurt.up())
	var edge: Vector2 = Vector2(f.stood.x, f.stood.z)
	var was: String = FileAccess.get_file_as_string(MINE)
	ok("the dead save nothing", not s.save.save() and FileAccess.get_file_as_string(MINE) == was, was == "")
	f.go = PackedVector2Array()
	var low: float = f.position.y
	_key(KEY_E)
	await _frames(90)
	ok("E goes back to the last save: whole, on the floor, with what one had then", f.hurt.up() and f.hurt.st.wounds.is_empty() and absf(f.position.y - e.y) < 0.3 and sc.salvage.inv.count("relics") == 1 and f.is_on_floor(), absf(low - e.y) < 0.3)
	# --- saved at the very edge, one is not given back to the air
	f.position = Vector3(edge.x, e.y + 0.05, edge.y)
	f.velocity = Vector3.ZERO
	await _frames(120)
	ok("set down again at the edge one fell from, one stands", absf(f.position.y - e.y) < 0.3 and f.is_on_floor(), false)
	# --- a break is kept too
	f.hurt.from_dict({})
	await _fall(core.at(1580.0, 0.0, 0.0), 10.0)
	await _frames(int(f.hurt.OUT * 60.0) + 5)
	var limb: String = f.hurt.broken()
	s.save.save()
	s.queue_free()
	await _frames(3)
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	root.add_child(s)
	await _frames(6)
	ok("a broken leg is still broken when the scene is opened again", limb != "" and s._foot.hurt.broken() == limb and s._foot.hurt.pace() < 0.5, s._foot.hurt.dead)
	s.queue_free()
	await _frames(2)
	for x in ["", ".tmp"]:
		_drop(MINE + x)
	print("KYRENE HURT: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


## land on the floor at p with the speed a drop of m metres gives (the rooms are lower than some of these)
func _fall(p: Vector3, m: float) -> Dictionary:
	f.position = p + Vector3(0, 2.0, 0)                                          # clear of the floor snap
	f.stood = p + Vector3(0, m, 0)
	f.velocity = Vector3(0, -sqrt(2.0 * 7.4 * maxf(m - 2.0, 0.0)), 0)
	await _frames(30)
	return {"wounds": f.hurt.st.wounds.size(), "broken": f.hurt.broken(), "out": f.hurt.out > 0.0, "dead": f.hurt.dead, "pace": f.hurt.pace()}


func _key(k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	sc._input(e)


func _drop(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _frames(n: int) -> void:
	for k in n:
		await physics_frame
