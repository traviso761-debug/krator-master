extends SceneTree
## What a visitor's hand does in the citadel, in the running scene without a picture: looks, takes, sits down and gets up, opens, brings the lamp home, leaves the long form.
##   python3 tools/harness.py lock --lane auto --stall 90 -- godot --headless --path godot --script res://tests/citadel_hand_test.gd -- --no-gi --zones=court,tower,under,vizier
## (those four zones, and in this order they are asked for; half a minute)
const Text := preload("res://citadel/cd_wares_text.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const PRE := "citadel_"

var passed := 0
var failed := 0
var host: Node = null
var touch: Node = null
var n := 0


func ok(name: String, cond: bool, why: Variant = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


## somebody stands at p in a zone (its own axes) and looks at q
func _stand(zone: String, p: Vector3, q: Vector3) -> void:
	var z: Node3D = (host.get("zones") as Dictionary)[zone]
	var a := z.transform * p
	var b := z.transform * q
	(host.get("walker") as Node3D).global_position = a
	var d := b - (a + Vector3(0, 1.62, 0))
	host.set("yaw", atan2(-d.x, -d.z))
	host.set("pitch", clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.4, 1.4))
	host.set("walk_mode", true)
	host.set("first_person", true)
	var cam: Camera3D = host.get("cam")
	cam.global_position = a + Vector3(0, 1.62, 0)
	cam.rotation = Vector3(host.get("pitch"), host.get("yaw"), 0.0)
	cam.force_update_transform()
	host.set("active", "")
	host.call("_enter", zone, true)
	_tick(0.02)


func _tick(dt: float) -> void:
	host.call("_tick_seat", dt)
	host.call("_tick_prompt", dt)


func _asks() -> String:
	return str((touch.get("best") as Dictionary).get("prompt", ""))


func _press() -> void:
	touch.call("use")
	_tick(0.02)


func _flag(f: String) -> bool:
	return bool(host.call("has", f))


func _bag(id: String) -> int:
	return int((touch.get("inv") as RefCounted).call("count", PRE + id))


func _node(z: Node3D, nm: String) -> Node3D:
	return z.find_child(nm + "*", true, false)


func _use_of(zone: String, id: String) -> Dictionary:
	for u: Dictionary in ((host.get("zones") as Dictionary)[zone] as Node3D).get("uses"):
		if str(u.get("id", "")) == id:
			return u
	return {}


func _process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	touch = host.get("touch")
	var rd: Object = touch.get("rd")
	ok("one comes with the seal, the form and a pencil", _bag("warrant") == 1 and _bag("long_form") == 1 and _bag("pencil") == 1)
	# ---- the lamp
	_stand("tower", Vector3(-2.7, 0.0, 2.7), Vector3(-4.35, 1.58, 2.7))
	ok("the lamp in the niche is looked at first", _asks() == "Look at the lamp in the niche", _asks())
	_press()
	ok("and then one knows it", _flag("lamp:seen") and bool(rd.call("open")))
	rd.call("close")
	_tick(0.02)
	ok("it can be taken down", _asks() == "Take the lamp down", _asks())
	_press()
	ok("it is in the bag, and gone from the wall", _bag("lamp_417") == 1 and _flag("lamp:taken"))
	rd.call("close")
	_tick(0.02)
	ok("once", _asks() != "Take the lamp down", _asks())
	var tz: Node3D = (host.get("zones") as Dictionary)["tower"]
	for c: Callable in tz.get("ticks"):
		c.call(0.02)
	ok("the niche is empty", not _node(tz, "Lamp417").visible)
	_stand("under", Stores.GAP + Vector3(0.1, -0.722, 1.45), Stores.GAP)
	ok("there is a place for it", _asks() == "Put the lamp back", _asks())
	_press()
	var uz: Node3D = (host.get("zones") as Dictionary)["under"]
	for c: Callable in uz.get("ticks"):
		c.call(0.02)
	ok("a thousand", _flag("lamp:home") and _bag("lamp_417") == 0 and _node(uz, "Lamp417").visible)
	rd.call("close")
	var form: Dictionary = (load("res://citadel/cd_things.gd") as GDScript).call("form", ["gate"], true)
	ok("and a line on the form with nothing behind it", str((form["pages"] as Array)[-1]) == Text.FORM_LAMP and form["note"] == Text.FORM_LAST)
	var book: Dictionary = {}
	for u: Dictionary in uz.get("uses"):
		if str(u.get("id", "")) == "under.lamps.book":
			book = u["note"]
	ok("the book says so", "Returned.\n418" in str((touch.call("_as_it_is", book) as Dictionary)["pages"][0]))
	# ---- a seat
	var seat := _use_of("vizier", "vizier.viz.study.chair")
	if seat.is_empty():
		seat = _use_of("vizier", "viz.study.chair")
	var cz: Node3D = (host.get("zones") as Dictionary)["court"]
	var sz: Node3D = (host.get("zones") as Dictionary)["vizier"]
	var sp: Vector3 = seat["p"]
	_stand("vizier", Vector3(sp.x + 0.9, 0.0, sp.z + 0.5), sp)
	var cam: Camera3D = host.get("cam")
	var stood := cam.global_position
	host.get("touch").set("acting", true)
	(seat["act"] as Callable).call({})
	host.get("touch").set("acting", false)
	rd.call("close")
	for j in 80:
		_tick(0.02)
	var down := cam.global_position.y - (sz.transform * sp).y
	ok("one sits, and is lower", bool(host.call("seated")) and down > 0.5 and down < 1.1, down)
	ok("and is over the seat", Vector2(cam.global_position.x - (sz.transform * sp).x, cam.global_position.z - (sz.transform * sp).z).length() < 0.05)
	touch.call("use")
	for j in 60:
		_tick(0.02)
	ok("[E] again and one stands where one stood", not bool(host.call("seated")) and cam.global_position.distance_to(stood) < 0.02, cam.global_position.distance_to(stood))
	(seat["act"] as Callable).call({})
	rd.call("close")
	for j in 80:
		_tick(0.02)
	(host.get("walker") as Node3D).global_position += Vector3(0.2, 0, 0)
	for j in 60:
		_tick(0.02)
	ok("a step, and one is up", not bool(host.call("seated")) and (host.get("_sits") as Dictionary).is_empty())
	# ---- taken, one at a time, and again tomorrow
	var tk := _use_of("court", "court.tokens.1")
	var of := int(tk["of"])
	for j in of:
		(tk["act"] as Callable).call({})
	ok("a token a time, as long as there are any", _bag("token") == of and int(touch.call("left", cz, "court.tokens.1")) == 0 and bool((tk["until"] as Callable).call()))
	host.set("sim_day", float(host.get("sim_day")) + 1.0)
	ok("and the next day there are as many again", int(touch.call("left", cz, "court.tokens.1")) == of)
	# ---- the long form
	var got: Array = (host.get("flags") as Dictionary).get("form", [])
	ok("two places are not enough for a line", not "vizier" in got, got)
	var told := 0
	for u: Dictionary in ((host.get("zones") as Dictionary)["vizier"] as Node3D).get("uses"):
		if u.has("note") and told < 3:
			touch.call("tell", u["note"])
			told += 1
	got = (host.get("flags") as Dictionary).get("form", [])
	ok("three things looked at, and a place is entered", "vizier" in got, got)
	var leave := _use_of("vizier", "vizier.viz.study.form")
	ok("one does not hand it in half empty", bool((leave["until"] as Callable).call()))
	for z: String in Text.FORM:
		if not z in got and got.size() < 12:
			got.append(z)
	ok("with twelve places on it one may", not bool((leave["until"] as Callable).call()), got.size())
	_stand("vizier", Vector3(13.0, 0.0, -14.9), Vector3(14.21, 0.80, -14.94))
	ok("and is asked", _asks() == "Leave the long form here", _asks())
	touch.set("acting", true)
	touch.call("bring", null, (Text.BRING["vizier"] as Array)[0])
	touch.set("acting", false)
	ok("it lies on the desk", _flag("form:desk") and _bag("long_form") == 0)
	ok("and there is no second time", bool((leave["until"] as Callable).call()))
	# ---- a chest
	var ch: Dictionary = {}
	for u: Dictionary in ((host.get("zones") as Dictionary)["court"] as Node3D).get("uses"):
		if u.has("part"):
			ch = u
	ok("a chest has in it what is written", not ch.is_empty() and int((ch["inv"] as RefCounted).get("body").filter(func(q: Variant) -> bool: return q != null).size()) == (ch["with"] as Array).size(), ch.get("name", ""))
	rd.call("close")
	_stand("court", (ch["p"] as Vector3) + Vector3(0.9, -(ch["p"] as Vector3).y, 0.0), ch["p"])
	(ch["act"] as Callable).call({})
	ok("it opens", bool((touch.get("bag") as Object).call("is_open")) if (touch.get("bag") as Object).has_method("is_open") else true)
	_stand("court", (ch["p"] as Vector3) + Vector3(6.0, -(ch["p"] as Vector3).y, 0.0), ch["p"])
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true
