extends SceneTree
## THE SANCTUM'S INTERFACE IN ANOTHER HOUSE (2026-12-25; krator/interact/README.md, "A building with tables of its own"), headless:
##   python3 tools/harness.py lock --desc "the interface in another house" --lane auto --stall 5 -- godot --headless --path godot --script res://tests/touch_host_test.gd
## One room of the Sanctum's kit in a host that has no residents, no sim, no panel and no answer to what its walls hide, with somebody else's words,
## somebody else's things and a file of its own for the shapes. sn_touch.gd is extended by eight lines (House) and nothing in godot/sanctum knows of it:
##  - E looks at, reads, opens, takes and turns; what is said is the house's own, and so is the name on the bag
##  - every thing has a shape out of the house's own file; Alt has all of them, Ctrl only what holds things and what can be taken
##  - a kind nobody has heard of (a seat) is offered and outlined like whatever is used

const Touch := preload("res://sanctum/sn_touch.gd")
const Zone := preload("res://sanctum/sn_zone.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KHighlight := preload("res://krator/interact/khighlight.gd")
const FILE := "user://touch_host_things.json"


class Words:
	const WHO := "The Clerk of Kettles"
	static func of(zone: String) -> Array:
		return [] if zone != "hall" else [
			{"kind": "look", "id": "maker", "name": "The kettle-maker", "say": "Look at the kettle-maker", "p": Vector3(2.3, 1.2, -2.0), "text": "Bronze, and slightly dented."},
			{"kind": "read", "id": "book", "name": "The book of kettles", "say": "Read the book", "p": Vector3(0.0, 0.85, -2.1), "pages": ["One kettle.", "Two kettles."]}]

	static func hint(_zone: String, prompt: String, _at := Vector3.INF) -> Dictionary:
		return {"name": "The wheel"} if prompt == "Turn the wheel" else {}


class Wares:
	const PRE := "kettle_"
	const BROUGHT := ["kettle_list"]
	const ITEMS := {"kettle_list": {"n": "list of kettles", "kg": 0.01, "say": "It is a short list."}, "kettle_cup": {"n": "tin cup", "kg": 0.1, "stack": 4, "say": "It holds a cup."}}

	static func register(_mats: Object) -> void:
		for id: String in ITEMS:
			KItems.register(id, {"n": ITEMS[id]["n"], "kg": ITEMS[id]["kg"], "cat": "goods", "mat": "metal", "stack": ITEMS[id].get("stack", 1), "say": ITEMS[id]["say"]})
			KItemModels.register(id, _model.bind(id))

	static func _model(id: String) -> Node3D:
		var n := Node3D.new()
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.08, 0.09, 0.08) if id == "kettle_cup" else Vector3(0.12, 0.004, 0.2)
		m.mesh = b
		m.position.y = b.size.y * 0.5
		n.add_child(m)
		return n

	static func furnish(z: Node3D) -> void:
		Goods.furnish_list(z, [{"is": "case", "id": "chest", "p": [-2.4, 0.0, 2.2], "yaw": 180.0, "name": "The chest", "in": [{"name": "The upper drawer", "with": [["cup", 2]]}, {"name": "The lower drawer", "with": []}]}])
		lay(z, "kettle_cup", 1, Vector3(0.4, 0.78, -2.1), 0.0)

	static func open_up(zones: Dictionary, wood: Node) -> void:
		Goods.open_up(zones, wood, PRE)

	static func lay(z: Node3D, item: String, n: int, at: Vector3, yaw: float, sub := "", up := Vector3.UP) -> Dictionary:
		return Goods.lay(z, item, n, at, yaw, sub, up)


class House extends "res://sanctum/sn_touch.gd":
	func _init() -> void:
		words = Words
		wares = Wares


class SkyStub extends Node3D:
	var env := Environment.new()


class Hud extends CanvasLayer:
	var p := ""
	func set_prompt(a: String, _b := "", _c := "") -> void:
		p = a


class Host extends Node3D:
	var zones := {}
	var mats: Object = null
	var cam := Camera3D.new()
	var walker := CharacterBody3D.new()
	var picker := KInteract.Picker.new()
	var ctx_now := {}
	var sky := SkyStub.new()
	var hud := Hud.new()
	var yaw := 0.0
	var walk_mode := true
	var touch: Node3D = null
	var said: Array = []
	func toast(a: String, b := "", _s := 6.0) -> void:
		said.append([a, b])
	func sound(_what: String, _at: Vector3, _k: float) -> void:
		pass
	func eye_feet() -> Vector3:
		return walker.global_position
	func _zone_at(_p: Vector3) -> String:
		return "hall"


var host: Host = null
var z: Node3D = null
var turned := [0]
var fails := 0
var n := 0


func _ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if not c:
		fails += 1


func _initialize() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"hall": {"maker": [[2.0, 0, -2.3, 2.6, 1.8, -1.7]], "book": [[-0.15, 0.78, -2.2, 0.15, 0.82, -2.0]], "wheel": [[-2.4, 0, -2.2, -2.2, 1.2, -1.8]], "seat": [[2.0, 0, 1.6, 3.0, 0.45, 2.2]]}}))
	f.close()
	Things.data = FILE
	host = Host.new()
	root.add_child(host)
	for c: Node in [host.cam, host.walker, host.sky, host.hud]:
		host.add_child(c)
	host.mats = Mats.new()
	var keys: Array = ["cal", "wood", "brz", "velv"]
	for q: String in Goods.KEYS:
		if not keys.has(q):
			keys.append(q)
	host.mats.call("load_all", keys)
	host.mats.call("common")
	Goods.materials(host.mats)
	host.mats.call("load_all", keys)
	z = Zone.new()
	z.call("setup", "hall", Transform3D(), host.mats, host, 1)
	host.add_child(z)
	host.zones["hall"] = z
	var k: RefCounted = z.get("k")
	for q: Array in [["cal", -4.0, -0.2, -4.0, 4.0, 0.0, 4.0], ["wood", -0.8, 0.7, -2.4, 0.8, 0.78, -1.8], ["brz", 2.0, 0.0, -2.3, 2.6, 1.8, -1.7], ["brz", -2.4, 0.0, -2.2, -2.2, 1.2, -1.8], ["wood", 2.0, 0.0, 1.6, 3.0, 0.45, 2.2]]:
		k.call("sb", q[0], q[1], q[2], q[3], q[4], q[5], q[6])
	k.call("bx", "velv", -0.15, 0.78, -2.2, 0.15, 0.82, -2.0)
	z.call("use", Vector3(-2.3, 1.1, -2.0), "Turn the wheel", func(_c: Dictionary) -> bool:
		turned[0] += 1
		return true, {"id": "wheel"})
	z.call("use", Vector3(2.5, 0.45, 1.9), "Sit down", func(_c: Dictionary) -> bool: return true, {"id": "seat", "kind": "sit"})
	Touch.furnish(z, Words, Wares)
	z.call("finish", host)
	host.touch = House.new()
	host.add_child(host.touch)
	host.touch.call("setup", host)
	host.picker.add("house", func(c: Dictionary) -> Array: return host.touch.call("offers", c))


## the visitor stands there and looks at that: a frame goes by
func _at(x: float, d: float, to: Vector3) -> String:
	host.walker.global_position = Vector3(x, 0.0, d)
	host.cam.global_position = Vector3(x, 1.62, d)
	host.cam.look_at(to)
	host.yaw = host.cam.global_rotation.y
	host.ctx_now = KInteract.ctx(host.walker.global_position, -host.cam.global_transform.basis.z, {}, {"hud": host.hud, "host": host})
	host.touch.call("step", 0.1, host.ctx_now, true, host.hud)
	return host.hud.p


func _process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	var t: Node3D = host.touch
	var rd: Node = t.get("rd")
	var inv: RefCounted = t.get("inv")
	_ok(str((t.get("bag") as Node).get("who")) == Words.WHO and int(inv.call("count", "kettle_list")) == 1, "the bag is the clerk's, and the list the clerk came with is in it")
	_ok(_at(2.3, -0.6, Vector3(2.3, 1.2, -2.0)) == "Look at the kettle-maker", "one is asked to look at what the house has a note on")
	t.call("use")
	_ok(bool(rd.call("open")) and not bool(rd.get("is_page")), "a caption, in the house's own words")
	rd.call("close")
	_ok(_at(0.0, -1.0, Vector3(0.0, 0.8, -2.1)) == "Read the book", "a book is offered to be read")
	t.call("use")
	_ok(bool(rd.get("is_page")), "and opens as a page")
	rd.call("close")
	_ok(_at(-2.3, -0.9, Vector3(-2.3, 0.9, -2.0)) == "Turn the wheel", "a builder's own use needs no table")
	t.call("use")
	_ok(turned[0] == 1 and _at(-3.6, 3.6, Vector3(-3.6, 1.6, 9.0)) == "", "it turns, once; and where nothing is near nothing is asked")
	_ok(_at(2.5, 0.9, Vector3(2.5, 0.4, 1.9)) == "Sit down", "a kind of the house's own (a seat) is offered")
	# what is taken, and what is opened
	_ok(_at(0.45, -1.0, Vector3(0.4, 0.8, -2.1)) == "Take the tin cup", "the cup on the table can be taken, by its name")
	t.call("use")
	_ok(int(inv.call("count", "kettle_cup")) == 1 and bool(t.call("has", "cup")), "and is in the bag")
	_at(0.0, 0.5, Vector3(0.0, 1.0, 2.0))
	_ok(bool(t.call("put_down", "kettle_cup", 1)), "put down where there is a floor (without the host's leave to ask its walls)")
	var chest: Dictionary = (z.get("uses") as Array).filter(func(u: Dictionary) -> bool: return str(u.get("id", "")) == "chest.0")[0]
	_ok(int((chest["inv"] as RefCounted).call("count", "kettle_cup")) == 2 and (chest.get("inside", []) as Array).size() == 2, "two of the house's cups are in the upper drawer, and are seen in it")
	_ok(bool((chest["act"] as Callable).call({})) and bool((t.get("bag") as Node).call("windows_open")), "it opens beside the bag")
	(t.get("bag") as Node).call("close")
	# the shapes, and what each key shows
	var bare: Array = []
	for u: Dictionary in (z.get("uses") as Array):
		if not u.has("shapes") and Things.shapes(z, Things.id_of(u)).is_empty():
			bare.append(Things.id_of(u))
	_ok(bare.is_empty(), "every thing has a shape, from the house's own file %s" % [bare])
	var all: Array = t.call("_things", {})
	var kinds := all.map(func(r: Dictionary) -> String: return r["kind"])
	kinds.sort()
	_ok(kinds == ["look", "read", "sit", "store", "store", "store", "take", "use"], "Alt has all seven, and a line round the drawers' case: %s" % [kinds])
	_ok(all.filter(func(r: Dictionary) -> bool: return r["kind"] in KHighlight.GOODS).size() == 4, "Ctrl the two drawers, their case and the cup")
	_ok(all.any(func(r: Dictionary) -> bool: return r["name"] == "The wheel"), "and the wheel goes by the name the house's hint gave it")
	print("%d failed" % fails)
	quit(1 if fails > 0 else 0)
	return true
