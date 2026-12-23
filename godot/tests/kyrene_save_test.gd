extends SceneTree
## Kyrene's fall kept between sessions (kf_save.gd): play, leave, open it again. Each check with a negative that must fail.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_save_test.gd

const Core := preload("res://kyrene_fall/kf_core.gd")
const Save := preload("res://kyrene_fall/kf_save.gd")
const KGame := preload("res://krator/kgame.gd")
const KItems := preload("res://krator/items/kitems.gd")
const MINE := "user://test_kyrene_save.json"
const GAMES := "user://test_kyrene_saves"

var bad := 0
var s: Node3D
var f: CharacterBody3D
var sc: CanvasLayer


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	# --- a script run leaves the player's own file alone
	await _open()
	ok("a test or a shot keeps nothing unless it names a file", not s.save.on and not s.save.save(), s._core == null)
	await _shut()
	for x in ["", ".tmp", ".bad", ".old"]:
		_drop(MINE + x)
	Save.path = MINE
	# --- a first session: the safe, the door, something left behind, a place to stand
	await _open()
	var new_walk: bool = s.on_foot()
	await s.walk(-1420.0, 352.0, -1180.0, 304.0)
	_take()
	var core: RefCounted = s._core
	var safe := _of("safe")
	_stand(core.at(1597.5, 0.0, 0.0), core.at(1600.0, 0.0, 1.5))
	await _frames(8)
	sc.salvage.search("kf-wreck/safe/test", safe)
	sc.salvage.take(sc.salvage.sides["kf-wreck/safe/test"])
	sc.use()                                                                     # the door, with the key
	await _frames(3)
	var wrote: Dictionary = _file()
	ok("opening the door is kept at once", wrote.get("open", []) == ["kyrene-memory"], wrote.is_empty())
	var rack := _of("memory")
	var k := "kf-wreck/memory/test"
	for i in 40:                                                                # one that holds more than one kind or number of things
		k = "kf-wreck/memory/test%d" % i
		if sc.salvage.search(k, rack).body.filter(func(g: Variant) -> bool: return g != null).size() > 1:
			break
	var there: RefCounted = sc.salvage.sides[k]
	var first: Dictionary = there.body.filter(func(g: Variant) -> bool: return g != null)[0]
	there.remove(first.id, 1)
	sc.salvage.inv.add(first.id, 1)
	_stand(core.at(1636.0, 3.0, -6.0), core.at(1646.0, 0.0, 0.0))
	await _frames(8)
	var was: String = JSON.stringify(sc.salvage.to_dict())
	var stood: Vector3 = f.stood
	var yaw: float = f.yaw
	await _shut()
	# --- the second: all of it there
	await _open()
	_take()
	await _frames(4)
	ok("opened again, one is on foot where one stood, in the memory", s.on_foot() and f.position.distance_to(stood) < 0.1 and absf(f.yaw - yaw) < 0.002 and s._core.dark(f.position) == 1.0, new_walk)
	ok("carrying the same, and every searched side as it was left", JSON.stringify(sc.salvage.to_dict()) == was, JSON.stringify(preload("res://kyrene_fall/kf_salvage.gd").new().to_dict()) == was)
	ok("the key is a key (%s, %.3f kg)" % [KItems.label(Core.KEY), KItems.kg(Core.KEY)], KItems.kg(Core.KEY) < 0.1, KItems.get_item("key:no-such").get("kg") < 0.1)
	ok("the door still stands open", not s._core.lock.locked and not is_instance_valid(s._core.door), wrote.open.has("no-such"))
	# --- on the way down one is kept where one last stood
	f.position = s._core.at(1517.0, 28.0, -40.0)
	await _frames(20)
	var y: float = s.save.state().pos[1]
	ok("falling, one is kept where one last had a floor", absf(y - stood.y) < 0.3, absf(f.position.y - stood.y) < 0.3)
	await _shut()
	# --- a file that is not ours, and one from a later version
	_put("{ torn")
	await _open()
	ok("a torn file is put by, not written over", not s.on_foot() and FileAccess.get_file_as_string(MINE + ".bad") == "{ torn", FileAccess.file_exists(MINE))
	await _shut()
	var later := JSON.stringify({"kind": "kyrene_fall", "version": 99, "site": "kf-wreck"})
	_put(later)
	await _open()
	await s.walk(-1420.0, 352.0, -1180.0, 304.0)
	ok("a later version's is left as it is", not s.save.save() and FileAccess.get_file_as_string(MINE) == later, s.save.why == "")
	await _shut()
	Save.put_by()
	ok("begun again, the old one is put by", not FileAccess.file_exists(MINE) and FileAccess.get_file_as_string(MINE + ".old") == later, FileAccess.file_exists(MINE))
	await _in_a_game()
	for x in ["", ".tmp", ".bad", ".old"]:
		_drop(MINE + x)
	print("KYRENE SAVE: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


## the same scene as a game's place: the game's record is the save, and F5 writes it
func _in_a_game() -> void:
	KGame.save_dir = GAMES
	var g := {"kind": "krator_game", "version": 1, "slot": "t_kyrene", "name": "Test", "origin": "history_monk_novice", "preset": {}, "inventory": {}, "location": {}}
	KGame.write(g)
	KGame.current = g
	KratorGalleryNav.pending_entry = KGame.entry_of(g)
	await _open()
	await s.walk(-1420.0, 352.0, -1180.0, 304.0)
	_take()
	await _frames(4)
	var kit: int = sc.salvage.inv.count("bandage")
	sc.salvage.inv.add("relics", 1)
	sc.salvage.search("kf-wreck/safe/test", _of("safe"))
	s.save.keep()
	var early: Dictionary = KGame.read("t_kyrene")
	var e := InputEventKey.new()
	e.keycode = KEY_F5
	e.pressed = true
	sc._input(e)
	var d: Dictionary = KGame.read("t_kyrene")
	ok("in a game: the origin's kit is carried (%d bandages), and F5 writes the game's record" % kit, kit > 0 and d.get("kyrene", {}).get("sides", {}).size() == 1 and d.location.scene == Save.SCENE and d.name == "Test", early.has("kyrene"))
	ok("    and the field's own file is not touched", not FileAccess.file_exists(MINE), false)
	await _shut()
	KGame.current = d
	KratorGalleryNav.pending_entry = KGame.entry_of(d)
	await _open()
	_take()
	ok("    and it opens again with what was carried, and no second kit", s.on_foot() and sc.salvage.inv.count("relics") == 1 and sc.salvage.inv.count("bandage") == kit, sc.salvage.inv.count("bandage") == kit * 2)
	await _shut()
	KGame.delete("t_kyrene")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GAMES))


func _open() -> void:
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	root.add_child(s)
	await _frames(3)


func _shut() -> void:
	s.queue_free()
	await process_frame
	await process_frame


func _take() -> void:
	f = s._foot
	sc = f.scavenge


func _of(kind: String) -> Array:
	for b: Node in s._piece.find_children("*", "StaticBody3D", true, false):
		if b.has_meta("piece") and b.get_meta("piece")[0] == kind:
			return b.get_meta("piece")
	return []


func _stand(p: Vector3, look: Vector3) -> void:
	f.position = p + Vector3(0, 0.1, 0)
	f.velocity = Vector3.ZERO
	var d := look - f.position
	f.yaw = atan2(-d.x, -d.z)
	f.pitch = 0.0


func _file() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(MINE)) if FileAccess.file_exists(MINE) else {}
	return d if d is Dictionary else {}


func _put(t: String) -> void:
	var o := FileAccess.open(MINE, FileAccess.WRITE)
	o.store_string(t)
	o.close()


func _drop(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _frames(n: int) -> void:
	for k in n:
		await physics_frame
