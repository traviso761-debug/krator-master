extends Node3D
## The player's party in the world: several characters, one or more selected, ordered about by the mouse or walked by
## hand, picking things up, wearing and wielding them, and hauling what is too big to carry.
##   const KParty := preload("res://krator/party/kparty.gd")
##   var party := KParty.new(); party.ground_y = func(x, z): return 0.0; add_child(party)
##   party.add_member(preset, Vector3(...))
## A host gives it the ground (`ground_y`), and feeds it the mouse as a ray (`click`, `hover`); everything it does is
## also a plain call (`select`, `order_move`, `order_interact`, `put_down`), which is what the tests use. It knows
## nothing of any one scene, so it is off for every host that does not make one.
##
## Things in the world it can act on are records in `things` (plain data plus the node that draws each):
##   item   a loose thing on the ground: picked up into the inventory
##   store  a chest or a pack beast: its own KInventory, opened beside the character's
##   haul   furniture or anything too big for the inventory: lifted by as many as it takes, hands freed, and walked
##   cart   pulled on its wheels by whoever is strong enough for it and its load

const Member := preload("res://krator/party/kparty_member.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KWheeled := preload("res://krator/wheeled.gd")
const KPortrait := preload("res://krator/kportrait.gd")

const REACH := 1.25                         # how near a hand must be
const GRIP_H := 1.02                        # how high off the ground a carried thing's handholds ride: at the waist, where her arms reach them
const STAND_OFF := [0.38, 0.30]             # how far from its end a carrier stands, with it before her and behind her: her legs clear of it as she walks (a load can have its own, `stand_off`)
const LIFT_S := 0.6                         # seconds a load takes to come up, or go down
const HAUL_PACE := 1.25                     # m/s with a load between them, before the load slows them
const ROLLING := 0.07                       # a cart's drag on level ground, of its weight
const SHAFT := 0.55                         # how far behind the puller her hands hold the shafts

signal selection_changed()
signal message(text: String)
signal store_opened(thing: Dictionary, member: Node3D)
signal thing_changed(id: String)
signal picked(member: Node3D, thing: Dictionary, n: int)     # an item taken up off the ground (the thing as it was)
signal portrait_made(member: Node3D)                          # a member with no portrait drawn got one (krator/kportrait.gd)

var ground_y: Callable = func(_x: float, _z: float) -> float: return 0.0
var path_fn: Callable = Callable()          # (from: Vector3, to: Vector3) -> Array[Vector3]; none: a straight line
var members: Array = []
var selected: Array = []
var things: Dictionary = {}
var hauls: Array = []                       # [{thing, members, offsets, path, yaw, state}]
var first_person := false
var own_body := true                        # from her own eyes her body is drawn (her arms, what she holds), her head's pieces not
const EYE_UP := 0.105                       # the eyes over the head's joint, metres (of a figure of size 1)
const EYE_FWD := 0.165                      # ... and before it: just off the nose, so nothing of her own face is before the eye
var hover_text := ""
var hover_id := ""
## other modules' kinds of thing and their say over bodies (krator/party/kcaptives.gd: restraints, carrying the fallen)
##   kind_hooks[kind] = {order: Callable(id, who, haul) -> {ok, why}, text: Callable(id, who) -> String, arrive: Callable(m, id)}
##   body_hooks = {order: Callable(id, who) -> {ok, why}, text: Callable(id, who) -> String}: a right click on a body
var kind_hooks: Dictionary = {}
var body_hooks: Dictionary = {}
var _seq := 0
var _marker: MeshInstance3D
var _marker_t := 0.0


func _ready() -> void:
	_marker = MeshInstance3D.new()
	_marker.name = "OrderMarker"
	var tm := TorusMesh.new()
	tm.inner_radius = 0.26
	tm.outer_radius = 0.34
	_marker.mesh = tm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1, 1, 1)
	_marker.material_override = m
	_marker.scale = Vector3(1.0, 0.25, 1.0)
	_marker.visible = false
	add_child(_marker)


# ---------------------------------------------------------------------------
# the members
# ---------------------------------------------------------------------------

func add_member(preset: Dictionary, at: Vector3, yaw: float = 0.0) -> Node3D:
	var m := Member.new()
	add_child(m)
	m.setup(preset, ground_y)
	m.place(at, yaw)
	m.arrived.connect(_on_arrived)
	members.append(m)
	_ensure_portrait(m)
	if selected.is_empty():
		select(m)
	return m


## one already in the world taken into the party (its node as it is: the party steps it and gives it orders from now on)
func adopt(m: Node3D) -> void:
	if m == null or members.has(m):
		return
	if m.get_parent() != self:
		m.reparent(self)
	if not m.arrived.is_connected(_on_arrived):
		m.arrived.connect(_on_arrived)
	m.set("manual", false)
	members.append(m)
	_ensure_portrait(m)
	if selected.is_empty():
		select(m)
	else:
		selection_changed.emit()


## drive a party member's (or the active leader's) mouth & lip visemes for a spoken line
func say_member(m: Node3D, text: String, opts: Dictionary = {}) -> float:
	if m != null and is_instance_valid(m) and m.has_method("say"):
		return float(m.call("say", text, opts))
	return 0.0


func say_leader(text: String, opts: Dictionary = {}) -> float:
	var m: Node3D = selected[0] if not selected.is_empty() else (members[0] if not members.is_empty() else null)
	return say_member(m, text, opts)


## a member new to the party (a new character, one recruited) whose preset has no portrait drawn gets one made
## (krator/kportrait.gd; nothing headless): its button shows the silhouette card until then
func _ensure_portrait(m: Node3D) -> void:
	var pr: Variant = m.get("preset")
	if not (pr is Dictionary) or (pr as Dictionary).is_empty():
		return
	KPortrait.ensure(self, pr as Dictionary, func(_id: String, tex: Texture2D) -> void:
		if is_instance_valid(m):
			m.set("portrait", tex)
			portrait_made.emit(m))


## one of the party let go: it stays where it is, out of the selection and the party's orders, and puts down what it
## was carrying with others. The last member is never let go (there is always someone to give orders to)
func release(m: Node3D) -> bool:
	if m == null or not members.has(m) or members.size() <= 1:
		return false
	for h_v: Variant in hauls.duplicate():
		if ((h_v as Dictionary)["members"] as Array).has(m):
			put_down(str((h_v as Dictionary)["thing"]))
	m.call("stop")
	m.set("manual", false)
	if m.arrived.is_connected(_on_arrived):
		m.arrived.disconnect(_on_arrived)
	members.erase(m)
	if selected.has(m):
		selected.erase(m)
		m.call("set_selected", false)
		if selected.is_empty():
			select(members[0])
			return true
	selection_changed.emit()
	return true


func leader() -> Node3D:
	return selected[0] if not selected.is_empty() else null


func select(m: Node3D, add: bool = false) -> void:
	if not add:
		for o_v: Variant in selected:
			(o_v as Node3D).call("set_selected", false)
		selected.clear()
	if m != null and not selected.has(m):
		if add:
			selected.append(m)
		else:
			selected.insert(0, m)
		m.call("set_selected", true)
	if first_person and m != null:
		_set_manual(m)
	selection_changed.emit()


## in or out of the selection, the others as they were (a ctrl click). The last one selected is never dropped: there is
## always someone to give orders to.
func toggle(m: Node3D) -> void:
	if m == null:
		return
	if not selected.has(m):
		select(m, true)
		return
	if selected.size() <= 1:
		return
	selected.erase(m)
	m.call("set_selected", false)
	if first_person:
		_set_manual(leader())
	selection_changed.emit()


## everyone whose place on the screen is inside a box dragged over it. `to_screen`: a world point's place on the screen
## (Camera3D.unproject_position), `in_front`: whether a world point is before the camera. add: with those already
## selected; else in their place (an empty box leaves the selection as it was). -> how many the box held
func select_in_rect(rect: Rect2, to_screen: Callable, in_front: Callable = Callable(), add: bool = false) -> int:
	var hit: Array = []
	var box := rect.abs()
	for m_v: Variant in members:
		var m: Node3D = m_v
		var hits := false
		# any of her feet, middle and head inside the box picks her
		for h: float in [0.1, 0.9, 1.7]:
			var p: Vector3 = (m.call("feet") as Vector3) + Vector3(0.0, h, 0.0)
			if in_front.is_valid() and not bool(in_front.call(p)):
				continue
			if box.has_point(to_screen.call(p) as Vector2):
				hits = true
		if hits:
			hit.append(m)
	if hit.is_empty():
		return 0
	if not add:
		for o_v: Variant in selected:
			(o_v as Node3D).call("set_selected", false)
		selected.clear()
	for m2: Node3D in hit:
		if not selected.has(m2):
			selected.append(m2)
			m2.call("set_selected", true)
	if first_person:
		_set_manual(leader())
	selection_changed.emit()
	return hit.size()


func select_index(i: int, add: bool = false) -> void:
	if i >= 0 and i < members.size():
		select(members[i], add)


func select_all() -> void:
	for m_v: Variant in members:
		select(m_v as Node3D, true)


func _set_manual(who: Node3D) -> void:
	for m_v: Variant in members:
		var mine: bool = first_person and m_v == who
		(m_v as Node3D).set("manual", mine)
		if not mine:
			(m_v as Node3D).set("look_yaw", NAN)
		if (m_v as Node3D).get("fig") != null:
			# seen from her own eyes a character's body is drawn and her head's pieces are not (own_body); or none of her
			((m_v as Node3D).get("fig") as Node3D).visible = own_body or not mine
			own_eyes((m_v as Node3D).get("fig") as KCharFigure, mine and own_body)


## a figure seen from its own eyes (`on`), or as others see it: its hair, beard, headgear, eyes, brows, lashes and teeth
## are not drawn (they would hang before the eye), though hair and headgear still cast their shadow. Its body, clothes,
## arms and what it holds are drawn as ever. Safe to call every frame (a figure dressed again gets new pieces)
static func own_eyes(fig: KCharFigure, on: bool) -> void:
	if fig == null:
		return
	for id: Variant in fig._live:
		var mi := fig._live[id] as MeshInstance3D
		if mi == null or not mi.has_meta("part"):
			continue
		var part: Dictionary = mi.get_meta("part")
		var of_head := String(part.get("role", "")) in ["eyes", "eyebrows", "lashes", "teeth", "hair", "beard"] or String(part.get("slot", "")) == "head"
		# (the body's own face pieces are meshes of the base, known by their surfaces: brows, lashes, the eyes, teeth, tongue)
		if not of_head and String(part.get("role", "")) == "base" and mi.mesh != null:
			for si in range(mi.mesh.get_surface_count()):
				var sn: String = String(mi.mesh.surface_get_name(si)).to_lower()
				for w: String in ["eyebrow", "eyelash", "low-poly", "teeth", "tongue", "eyes"]:
					if sn.contains(w):
						of_head = true
		if not of_head:
			continue
		if on and not mi.has_meta("own_eyes"):
			mi.set_meta("own_eyes", mi.cast_shadow)
			if String(part.get("role", "")) in ["hair", "beard"] or String(part.get("slot", "")) == "head":
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			else:
				mi.visible = false
		elif not on and mi.has_meta("own_eyes"):
			mi.cast_shadow = int(mi.get_meta("own_eyes")) as GeometryInstance3D.ShadowCastingSetting
			mi.visible = true
			mi.remove_meta("own_eyes")


## walk the leader by hand, seeing from its eyes (and back)
func set_first_person(on: bool) -> void:
	first_person = on and leader() != null
	if first_person:
		leader().call("stop")
	_set_manual(leader())


# ---------------------------------------------------------------------------
# the things
# ---------------------------------------------------------------------------

func _new_id(prefix: String) -> String:
	_seq += 1
	return "%s-%d" % [prefix, _seq]


func _seat(node: Node3D, at: Vector3, yaw: float) -> void:
	if node != null:
		if node.get_parent() == null:
			add_child(node)
		node.position = Vector3(at.x, float(ground_y.call(at.x, at.z)), at.z)
		node.rotation.y = yaw


## n of an item lying on the ground (its own model, laid down)
func add_item(item_id: String, n: int, at: Vector3, yaw: float = 0.0) -> String:
	var id := _new_id("item")
	var node := Node3D.new()
	node.name = id
	var model := KItemThumbs.model(item_id)
	var r := 0.3
	if model != null:
		# laid flat on its broadest side, its lowest point on the ground
		var bb := KItemThumbs.bounds(model)
		if bb.size.y > bb.size.x * 1.6 and bb.size.y > bb.size.z * 1.6:
			model.rotation.x = PI * 0.5
			var bb2 := Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO) * bb
			model.position = Vector3(-bb2.get_center().x, -bb2.position.y, -bb2.get_center().z)
			r = maxf(0.25, maxf(bb2.size.x, bb2.size.z) * 0.5)
		else:
			model.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z)
			r = maxf(0.25, maxf(bb.size.x, bb.size.z) * 0.5)
		node.add_child(model)
	_seat(node, at, yaw)
	things[id] = {"id": id, "kind": "item", "node": node, "pos": node.position, "h": 0.15, "r": minf(r, 0.9), "item_id": item_id, "n": n, "label": KItems.label(item_id)}
	return id


## a thing too big for an inventory: furniture, a crate, a full barrel. Lifted and walked by as many as it takes.
func add_haulable(node: Node3D, at: Vector3, label: String, mass_kg: float, half: Vector3 = Vector3(0.5, 0.5, 0.35), yaw: float = 0.0) -> String:
	var id := _new_id("haul")
	_seat(node, at, yaw)
	things[id] = {"id": id, "kind": "haul", "node": node, "pos": node.position, "yaw": yaw, "h": half.y, "r": maxf(half.x, half.z) + 0.1, "half": half,
		"label": label, "mass_kg": mass_kg, "carried": false}
	return id


## a chest or the like: its own inventory, opened beside the character's. It can be hauled as well (its weight then
## counts what is in it).
func add_store(node: Node3D, at: Vector3, label: String, places: int, tare_kg: float, half: Vector3 = Vector3(0.5, 0.35, 0.3), yaw: float = 0.0) -> String:
	var id := add_haulable(node, at, label, tare_kg, half, yaw)
	var inv := KInventory.new(0.0)
	inv.body.resize(places)
	(things[id] as Dictionary).merge({"kind": "store", "inv": inv, "tare_kg": tare_kg}, true)
	return id


## the body of one who fell, as a thing opened where it lies (its node is its keeper's and is not moved, nor carried):
## `inv` is what is on it
func add_body(m: Node3D, label: String, inv: KInventory) -> String:
	var id := _new_id("body")
	var at: Vector3 = m.call("feet")
	things[id] = {"id": id, "kind": "store", "node": null, "pos": Vector3(at.x, float(ground_y.call(at.x, at.z)), at.z), "yaw": 0.0, "h": 0.3, "r": 0.75, "half": Vector3(0.9, 0.3, 0.4),
		"label": label, "mass_kg": 75.0, "tare_kg": 75.0, "inv": inv, "carried": false, "body_of": m, "fixed": true}
	return id


## a cart: its bed is a store, and it is pulled on its wheels (krator/wheeled.gd) by whoever is strong enough for it
## and what is in it. drawbar_m: from the puller's hands to the axle. rig: KWheeled.rig_of(node), for its wheels.
func add_cart(node: Node3D, at: Vector3, label: String, places: int, tare_kg: float, drawbar_m: float, wheel_radius: float, rig: Dictionary = {}, yaw: float = 0.0, half: Vector3 = Vector3(0.7, 0.6, 1.3)) -> String:
	var id := add_store(node, at, label, places, tare_kg, half, yaw)
	var kin := KWheeled.new_trailer(drawbar_m, wheel_radius, float(rig.get("track", 1.2)))
	var axle := Vector3(at.x, float(ground_y.call(at.x, at.z)), at.z)
	KWheeled.seat(kin, axle + KWheeled.forward(yaw) * drawbar_m, yaw)
	KWheeled.pose_node(kin, node, rig, ground_y)
	(things[id] as Dictionary).merge({"kind": "cart", "kin": kin, "rig": rig, "drawbar": drawbar_m, "pos": axle}, true)
	return id


## put a thing out of a character's inventory (a place of a page, or what a slot of the body holds) on the ground at
## her feet. -> the id of the thing it becomes, or ""
func drop_item(m: Node3D, where: String, index: int, slot: String = "") -> String:
	var inv: RefCounted = m.get("inv")
	var st: Dictionary = {}
	if where == "worn":
		if not (inv.get("worn") as Dictionary).has(slot):
			return ""
		var wid := str((inv.get("worn") as Dictionary)[slot])
		if slot == "back" and KItems.is_pack(wid) and (inv.get("pack") as Array).size() != int(inv.call("free_places", "pack")):
			message.emit("The pack still holds things: empty it first.")
			return ""
		(inv.get("worn") as Dictionary).erase(slot)
		if slot == "back":
			inv.set("pack", [])
		inv.emit_signal("changed")
		st = {"id": wid, "n": 1}
	else:
		st = inv.call("take_at", where, index)
	if st.is_empty():
		return ""
	var yaw := float(m.get("yaw"))
	var at: Vector3 = (m.call("feet") as Vector3) + Vector3(sin(yaw), 0.0, cos(yaw)) * 0.7
	var id := add_item(str(st["id"]), int(st["n"]), at, yaw + 0.6)
	message.emit("%s puts down %s%s." % [str(m.get("who")), KItems.label(str(st["id"])), (" × %d" % int(st["n"])) if int(st["n"]) > 1 else ""])
	return id


## what a thing weighs to lift between `n`: a body over one shoulder (its `ease`) weighs less to its carrier than a load
## in the arms
func lift_mass(t: Dictionary, n: int) -> float:
	return thing_mass(t) / (maxf(0.1, float(t.get("ease", 1.0))) if n == 1 else 1.0)


func thing_mass(t: Dictionary) -> float:
	if t.has("inv"):
		return float(t.get("tare_kg", 0.0)) + float((t["inv"] as RefCounted).call("gross_kg"))
	return float(t.get("mass_kg", 0.0))


func remove_thing(id: String) -> void:
	if things.has(id):
		var n: Node3D = (things[id] as Dictionary).get("node")
		if n != null and is_instance_valid(n):
			n.queue_free()
		things.erase(id)
		thing_changed.emit(id)


# ---------------------------------------------------------------------------
# what the mouse is on
# ---------------------------------------------------------------------------

static func _ray_seg_dist(o: Vector3, d: Vector3, a: Vector3, b: Vector3) -> Array:
	# the nearest approach of a ray to a segment: [distance, how far along the ray]
	var u := d
	var v := b - a
	var w := o - a
	var uu := u.dot(u)
	var uv := u.dot(v)
	var vv := v.dot(v)
	var uw := u.dot(w)
	var vw := v.dot(w)
	var den := uu * vv - uv * uv
	var s := 0.0
	var t := 0.0
	if den > 1e-9:
		s = (uv * vw - vv * uw) / den
		t = (uu * vw - uv * uw) / den
	t = clampf(t, 0.0, 1.0)
	s = maxf(0.0, (t * uv - uw) / uu)
	return [((o + u * s) - (a + v * t)).length(), s]


## where a ray meets the ground (NAN vector if it never does)
func ground_hit(o: Vector3, d: Vector3, far: float = 400.0) -> Vector3:
	var t := 0.0
	var prev := 0.0
	var step := 0.5
	while t < far:
		var p := o + d * t
		if p.y <= float(ground_y.call(p.x, p.z)):
			var lo := prev
			var hi := t
			for k in range(18):
				var mid := (lo + hi) * 0.5
				var q := o + d * mid
				if q.y <= float(ground_y.call(q.x, q.z)):
					hi = mid
				else:
					lo = mid
			return o + d * hi
		prev = t
		t += step
		step = minf(step * 1.08, 4.0)
	return Vector3(NAN, NAN, NAN)


## what a ray is on, the nearest first: {kind: "member", member} | {kind: "thing", id} | {kind: "ground", pos} | {}
func pick(o: Vector3, d: Vector3) -> Dictionary:
	d = d.normalized()
	var best := {}
	var best_s := 1e9
	for m_v: Variant in members:
		var m: Node3D = m_v
		if bool(m.get("manual")):
			continue
		var f: Vector3 = m.call("feet")
		var hit := _ray_seg_dist(o, d, f + Vector3(0, 0.25, 0), f + Vector3(0, 1.65, 0))
		if float(hit[0]) < 0.36 and float(hit[1]) < best_s:
			best_s = float(hit[1])
			best = {"kind": "member", "member": m}
	for id: String in things:
		var t: Dictionary = things[id]
		if bool(t.get("nopick", false)):
			continue
		var c: Vector3 = (t["pos"] as Vector3) + Vector3(0, float(t["h"]), 0)
		var s := (c - o).dot(d)
		if s <= 0.0:
			continue
		var miss := ((o + d * s) - c).length()
		if miss < float(t["r"]) + 0.12 and s < best_s:
			best_s = s
			best = {"kind": "thing", "id": id}
	var g := ground_hit(o, d)
	if not is_nan(g.x) and (g - o).length() < best_s - 0.3:
		return {"kind": "ground", "pos": g}
	if best.is_empty() and not is_nan(g.x):
		return {"kind": "ground", "pos": g}
	return best


## what the selected would do with a thing, as the tooltip says it; "" if nothing
func interaction_text(id: String, who: Array = []) -> String:
	if not things.has(id):
		return ""
	if who.is_empty():
		who = selected
	var t: Dictionary = things[id]
	if kind_hooks.has(str(t["kind"])):
		return str(((kind_hooks[str(t["kind"])] as Dictionary)["text"] as Callable).call(id, who))
	match str(t["kind"]):
		"item":
			var kg := KItems.kg(str(t["item_id"])) * float(t["n"])
			return "Pick up %s%s  ·  %s kg" % [str(t["label"]), ("  × %d" % int(t["n"])) if int(t["n"]) > 1 else "", KItems._kg_text(kg)]
		"cart":
			var c_mass := thing_mass(t)
			var c_lines := PackedStringArray(["Open %s  ·  %d things, %.0f kg all up" % [str(t["label"]), (t["inv"] as RefCounted).body.size() - int((t["inv"] as RefCounted).call("free_places", "body")), c_mass]])
			if bool(t.get("carried", false)):
				c_lines.append("Right click: let go of %s" % str(t["label"]))
			elif not who.is_empty():
				var pull := KInventory.pull_cap_kg(float((who[0] as Node3D).get("strength")), ROLLING)
				c_lines.append(("Right click: pull %s  ·  %s pulls up to %.0f kg" if pull >= c_mass else "%s is too heavy to pull  ·  %s pulls up to %.0f kg") % [str(t["label"]), str((who[0] as Node3D).get("who")), pull])
			return "\n".join(c_lines)
		"store", "haul":
			var mass := lift_mass(t, who.size())
			var lines := PackedStringArray()
			if bool(t.get("fixed", false)):
				var inv_f := t["inv"] as RefCounted
				var fl := PackedStringArray()
				if not bool(t.get("no_search", false)):
					fl.append("Search %s  ·  %d things" % [str(t["label"]), inv_f.body.size() - int(inv_f.call("free_places", "body"))])
				if t.has("body_of") and body_hooks.has("text"):
					var bt := str((body_hooks["text"] as Callable).call(id, who))
					if bt != "":
						fl.append(bt)
				return "\n".join(fl)
			if str(t["kind"]) == "store":
				lines.append("Open %s  ·  %d things, %.0f kg" % [str(t["label"]), (t["inv"] as RefCounted).body.size() - int((t["inv"] as RefCounted).call("free_places", "body")), mass])
			if bool(t.get("carried", false)):
				lines.append("Put down %s" % str(t["label"]))
			else:
				var strengths: Array = []
				for m_v: Variant in who:
					strengths.append(float((m_v as Node3D).get("strength")))
				var cl := KInventory.can_lift(mass, strengths)
				if bool(cl["ok"]):
					lines.append("%s %s  ·  %.0f kg  ·  %d to lift it (they lift %.0f)" % ["Right click: haul" if str(t["kind"]) == "store" else "Haul", str(t["label"]), mass, who.size(), float(cl["have"])])
				else:
					lines.append("%s is too heavy to haul: %.0f kg, %s %.0f%s" % [str(t["label"]), mass, "one lifts" if who.size() == 1 else "%d lift" % who.size(), float(cl["have"]),
						("  ·  %d more needed" % int(cl["short"])) if int(cl["short"]) > 0 else ""])
			return "\n".join(lines)
	return ""


func hover(o: Vector3, d: Vector3) -> String:
	var p := pick(o, d)
	hover_id = ""
	hover_text = ""
	if str(p.get("kind", "")) == "thing":
		hover_id = str(p["id"])
		hover_text = interaction_text(hover_id)
	elif str(p.get("kind", "")) == "member":
		var m: Node3D = p["member"]
		hover_text = "Select %s" % str(m.get("who")) if not selected.has(m) else str(m.get("who"))
	return hover_text


## a mouse button on the world. Left: a character selects it (shift adds her, ctrl puts her in or takes her out), a
## thing sends the selected to it. Right: the ground sends them there; a thing is hauled (or put down).
func click(o: Vector3, d: Vector3, right: bool, shift: bool = false, ctrl: bool = false) -> Dictionary:
	var p := pick(o, d)
	match str(p.get("kind", "")):
		"member":
			if not right:
				# plain: her alone. shift: her as well. ctrl: her in or out of the selection
				if ctrl and not shift:
					toggle(p["member"] as Node3D)
				else:
					select(p["member"] as Node3D, shift)
		"thing":
			var res := order_interact(str(p["id"]), selected, right)
			if not bool(res.get("ok", true)):
				message.emit(str(res.get("why", "")))
		"ground":
			if right:
				order_move(p["pos"] as Vector3)
	return p


# ---------------------------------------------------------------------------
# orders
# ---------------------------------------------------------------------------

func _route(from: Vector3, to: Vector3) -> Array:
	if path_fn.is_valid():
		var pts: Array = path_fn.call(from, to)
		if not pts.is_empty():
			return pts
	return [to]


func _haul_of(m: Node3D) -> Dictionary:
	for h_v: Variant in hauls:
		if ((h_v as Dictionary)["members"] as Array).has(m):
			return h_v
	return {}


## send characters to a spot (the selected, side by side when there are several). Those with a load between them take it
## there together.
func order_move(pos: Vector3, who: Array = []) -> void:
	if who.is_empty():
		who = selected
	_marker.position = Vector3(pos.x, float(ground_y.call(pos.x, pos.z)) + 0.05, pos.z)
	_marker.visible = true
	_marker_t = 1.2
	var free: Array = []
	var seen: Array = []
	for m_v: Variant in who:
		var h := _haul_of(m_v as Node3D)
		if h.is_empty() or str(h["state"]) == "pulled":
			# (one between a cart's shafts walks as she is sent, and the cart follows on its wheels)
			if not bool((m_v as Node3D).get("manual")):
				free.append(m_v)
		elif not seen.has(h) and str(h["state"]) == "carried":
			seen.append(h)
			h["path"] = _route((things[str(h["thing"])] as Dictionary)["pos"] as Vector3, pos)
	var n := free.size()
	for i in range(n):
		var m: Node3D = free[i]
		var from: Vector3 = m.call("feet")
		var side := Vector3.ZERO
		if n > 1:
			var along := (pos - from).normalized()
			side = Vector3(along.z, 0.0, -along.x) * (float(i) - float(n - 1) * 0.5) * 0.9
		m.call("go_to", _route(from, pos + side), {})


## send characters to a thing to do what is done with it. haul: lift it rather than open it (a store).
## -> {ok, why}
func order_interact(id: String, who: Array = [], haul: bool = false) -> Dictionary:
	if not things.has(id):
		return {"ok": false, "why": "Nothing there."}
	if who.is_empty():
		who = selected
	if who.is_empty():
		return {"ok": false, "why": "No one is selected."}
	var t: Dictionary = things[id]
	var kind := str(t["kind"])
	if bool(t.get("carried", false)):
		return put_down(id)
	if kind_hooks.has(kind):
		return ((kind_hooks[kind] as Dictionary)["order"] as Callable).call(id, who, haul)
	if haul and t.has("body_of") and bool(t.get("fixed", false)) and body_hooks.has("order"):
		return (body_hooks["order"] as Callable).call(id, who)
	if bool(t.get("no_search", false)) and bool(t.get("fixed", false)):
		return {"ok": false, "why": "Right click to carry %s." % str(t["label"])}
	if haul and bool(t.get("fixed", false)):
		haul = false                              # (what is not carried is opened: the fallen lie where they fell)
	if kind == "cart" and haul:
		# one puller between the shafts, if she is strong enough for it and its load
		var pm: Node3D = who[0]
		if not _haul_of(pm).is_empty():
			return {"ok": false, "why": "%s has both hands on a load already." % str(pm.get("who"))}
		var all_up := thing_mass(t)
		var cp := KInventory.can_pull(all_up, [float(pm.get("strength"))], ROLLING)
		if not bool(cp["ok"]):
			return {"ok": false, "why": "%s is too heavy to pull: %.0f kg all up, and %s pulls %.0f." % [str(t["label"]), all_up, str(pm.get("who")), float(cp["have"])]}
		var kin: Dictionary = t["kin"]
		var c_fwd := KWheeled.forward(float(kin["yaw"]))
		var stand_at: Vector3 = (kin["hitch"] as Vector3) + c_fwd * SHAFT
		hauls.append({"thing": id, "members": [pm], "offsets": [], "path": [], "yaw": float(kin["yaw"]), "state": "gathering", "need": all_up, "have": float(cp["have"]), "at": 0})
		pm.call("go_to", _route(pm.call("feet") as Vector3, stand_at), {"do": "shafts", "id": id, "yaw": float(kin["yaw"])})
		pm.set("activity", "Going to the shafts of %s" % str(t["label"]))
		return {"ok": true, "why": ""}
	if kind == "item" or ((kind == "store" or kind == "cart") and not haul):
		# one goes: the first selected
		var m: Node3D = who[0]
		if not _haul_of(m).is_empty():
			return {"ok": false, "why": "%s has both hands on a load." % str(m.get("who"))}
		var from: Vector3 = m.call("feet")
		var to: Vector3 = t["pos"]
		var gap := Vector3(from.x - to.x, 0.0, from.z - to.z)
		var stand := to + (gap.normalized() if gap.length() > 0.01 else Vector3.BACK) * (float(t["r"]) + 0.45)
		m.set("activity", "Going to %s" % str(t["label"]))
		if kind == "cart":
			# at its side, not in front of its wheels
			var side := Vector3(cos(float((t["kin"] as Dictionary)["yaw"])), 0.0, -sin(float((t["kin"] as Dictionary)["yaw"])))
			stand = to + side * ((1.0 if gap.dot(side) >= 0.0 else -1.0) * (float((t.get("half", Vector3(0.7, 0.6, 1.3)) as Vector3).x) + 0.5))
		m.call("go_to", _route(from, stand), {"do": "pick" if kind == "item" else "open", "id": id, "yaw": atan2(to.x - stand.x, to.z - stand.z)})
		m.set("activity", "Going to %s" % str(t["label"]))
		return {"ok": true, "why": ""}
	# a haul: can they lift it between them?
	var strengths: Array = []
	for m_v: Variant in who:
		if not _haul_of(m_v as Node3D).is_empty():
			return {"ok": false, "why": "%s has both hands on a load already." % str((m_v as Node3D).get("who"))}
		strengths.append(float((m_v as Node3D).get("strength")))
	var mass := lift_mass(t, who.size())
	var cl := KInventory.can_lift(mass, strengths)
	if not bool(cl["ok"]):
		return {"ok": false, "why": "%s is too heavy: it weighs %.0f kg and %s %.0f.%s" % [str(t["label"]), mass, "one lifts" if who.size() == 1 else "%d lift" % who.size(), float(cl["have"]),
			(" It needs %d more." % int(cl["short"])) if int(cl["short"]) > 0 else ""]}
	# It is carried end on, as a litter is: its long side along the way they go, one carrier at the rear end with it
	# before her, a second at the front end with it behind her, any more along its sides; all face the way they go.
	# Each has handholds on it (`grips`, in the load's own carrying frame: +Z the way they go) for the hands the
	# figure reaches out (KCharFigure.hands_on).
	var half: Vector3 = t.get("half", Vector3(0.5, 0.5, 0.35))
	var long_x := half.x > half.z
	var L := half.x if long_x else half.z            # half its length along the way
	var W := half.z if long_x else half.x            # half its width
	var rest_yaw := float(t.get("yaw", 0.0))
	# the heading its long side lies on now; `turn` is what the node is turned by against that heading
	var lie := rest_yaw + (PI * 0.5 if long_x else 0.0)
	var grip_y := minf(half.y * 2.0, 0.78) * 0.86    # the handholds' height on the load itself
	var gw := minf(W, 0.24)
	var offsets: Array = []
	var grips: Array = []
	var n := who.size()
	var ride := 0.0                                  # the handholds' height over the ground
	var apart: Array = t.get("stand_off", STAND_OFF)
	for i in range(n):
		# (both are for somebody of the body's plain size: by as much more for somebody taller)
		var fig := (who[i] as Node3D).get("fig") as KCharFigure
		var tall := fig.size * fig.legs_k if fig != null else 1.0
		ride += GRIP_H * tall / n
		if i == 0:
			offsets.append(Vector3(0.0, 0.0, -(L + float(apart[0]) * tall)))
			grips.append({"L": Vector3(gw, grip_y, -L + 0.02), "R": Vector3(-gw, grip_y, -L + 0.02)})
		elif i == 1:
			offsets.append(Vector3(0.0, 0.0, L + float(apart[1]) * tall))
			grips.append({"L": Vector3(gw, grip_y, L - 0.02), "R": Vector3(-gw, grip_y, L - 0.02)})
		else:
			# along the sides, left and right by turns, spaced down its length: the hand next to it holds it
			var k := i - 2
			var sx := 1.0 if k % 2 == 0 else -1.0
			var z := L * (0.0 if n <= 4 else lerpf(-0.6, 0.6, float(k / 2) / maxf(1.0, float((n - 3) / 2))))
			offsets.append(Vector3(sx * (W + float(apart[1]) * tall + 0.05), 0.0, z))
			grips.append({("R" if sx > 0.0 else "L"): Vector3(sx * (W - 0.02), grip_y, z + 0.12)})
	var front := (who[1] as Node3D).get("fig") as KCharFigure if n > 1 else null
	if front != null:                                # (she has it behind her, and holds it where her arms hang back to it)
		for side: String in grips[1]:
			grips[1][side].y = clampf(grip_y + front.holds_behind() - ride, minf(0.05, grip_y), grip_y)
	var h := {"thing": id, "members": who.duplicate(), "offsets": offsets, "grips": grips, "path": [], "yaw": lie, "turn": rest_yaw - lie, "state": "gathering",
		"need": mass, "have": float(cl["have"]), "at": 0, "lift": maxf(ride - grip_y, 0.05), "up": 0.0}
	hauls.append(h)
	var basis := Basis(Vector3.UP, lie)
	for i in range(n):
		var m2: Node3D = who[i]
		var stand: Vector3 = (t["pos"] as Vector3) + basis * (offsets[i] as Vector3)
		m2.call("go_to", _route(m2.call("feet") as Vector3, stand), {"do": "grip", "id": id, "yaw": lie})
		m2.set("activity", "Going to lift %s" % str(t["label"]))
	return {"ok": true, "why": ""}


## set a carried thing down where it is, and give its carriers their hands back
func put_down(id: String) -> Dictionary:
	for h_v: Variant in hauls:
		var h: Dictionary = h_v
		if str(h["thing"]) == id:
			_end_haul(h)
			return {"ok": true, "why": ""}
	return {"ok": false, "why": "It is not being carried."}


func _end_haul(h: Dictionary) -> void:
	var t: Dictionary = things.get(str(h["thing"]), {})
	if not t.is_empty() and str(t["kind"]) == "cart":
		t["carried"] = false                 # a cart stays where its wheels are
	elif not t.is_empty():
		var p: Vector3 = t["pos"]
		p.y = float(ground_y.call(p.x, p.z))
		t["pos"] = p
		t["carried"] = false
		(t["node"] as Node3D).position = p
	for m_v: Variant in (h["members"] as Array):
		var m: Node3D = m_v
		m.set("slaved", false)
		m.set("carry_clip", false)
		m.set("carry_walk", "")
		if m.get("fig") != null:
			(m.get("fig") as Object).set("hands_on", {})
		m.set("pull_clip", false)
		m.set("pace", 1.0)
		m.set("moving", false)
		m.set("activity", "Idle")
		m.call("stop")
		(m.get("inv") as RefCounted).call("end_haul")
	hauls.erase(h)
	thing_changed.emit(str(h["thing"]))


func _on_arrived(m: Node3D, then: Dictionary) -> void:
	var what := str(then.get("do", ""))
	var id := str(then.get("id", ""))
	if what == "" or not things.has(id):
		return
	var t: Dictionary = things[id]
	match what:
		"pick":
			var inv: RefCounted = m.get("inv")
			var left: int = inv.call("add", str(t["item_id"]), int(t["n"]))
			var got := int(t["n"]) - left
			if got > 0:
				picked.emit(m, t.duplicate(), got)
				m.call("play_once", "pick_up", 1.1)
				message.emit("%s picks up %s%s (%s kg)." % [str(m.get("who")), str(t["label"]), (" × %d" % got) if got > 1 else "", KItems._kg_text(KItems.kg(str(t["item_id"])) * float(got))])
			if left <= 0:
				remove_thing(id)
			else:
				t["n"] = left
				message.emit("%s has no place for %s." % [str(m.get("who")), ("%d more of them" % left) if got > 0 else str(t["label"])])
		"hook":
			var kh: Dictionary = kind_hooks.get(str(t["kind"]), {})
			if kh.has("arrive"):
				(kh["arrive"] as Callable).call(m, id)
		"open":
			m.set("activity", "At %s" % str(t["label"]))
			t["opened_by"] = m
			store_opened.emit(t, m)
		"shafts":
			var hs := _haul_of(m)
			if hs.is_empty():
				return
			hs["state"] = "pulled"
			t["carried"] = true
			(m.get("inv") as RefCounted).call("begin_haul", str(t["label"]))
			m.set("pull_clip", true)
			m.set("activity", "Pulling %s" % str(t["label"]))
			thing_changed.emit(id)
		"grip":
			var h := _haul_of(m)
			if h.is_empty():
				return
			h["at"] = int(h["at"]) + 1
			m.set("activity", "Ready to lift %s" % str(t["label"]))
			if int(h["at"]) >= (h["members"] as Array).size():
				# all hands on: what they held is slung, and up it comes
				h["state"] = "carried"
				t["carried"] = true
				for m_v: Variant in (h["members"] as Array):
					var hm: Node3D = m_v
					(hm.get("inv") as RefCounted).call("begin_haul", str(t["label"]))
					hm.set("slaved", true)
					hm.set("carry_clip", true)
					hm.set("activity", "Hauling %s" % str(t["label"]))
				thing_changed.emit(id)


# ---------------------------------------------------------------------------
# the frame
# ---------------------------------------------------------------------------

## the pace of a haul: the slowest carrier's, and slower the nearer the load is to all they can lift
func haul_speed(h: Dictionary) -> float:
	var slow := 1.0
	for m_v: Variant in (h["members"] as Array):
		slow = minf(slow, float(((m_v as Node3D).get("inv") as RefCounted).call("speed")))
	var strain := clampf(float(h["need"]) / maxf(1.0, float(h["have"])), 0.0, 1.0)
	return HAUL_PACE * slow * lerpf(1.0, 0.55, strain)


## the one of a haul's carriers who is walked by hand, or null
func _hand_carrier(h: Dictionary) -> Node3D:
	for m_v: Variant in (h["members"] as Array):
		if bool((m_v as Node3D).get("manual")):
			return m_v
	return null


func step(dt: float, manual_vel: Vector3 = Vector3.ZERO) -> void:
	# a body whose figure is gone (a raider taken back by the crowd once the raid is away) is no longer there to search
	for id_b: Variant in things.keys():
		var tb: Dictionary = things[id_b]
		if tb.has("body_of") and not is_instance_valid(tb["body_of"]):
			remove_thing(str(id_b))
	if _marker_t > 0.0:
		_marker_t -= dt
		_marker.visible = _marker_t > 0.0
		_marker.scale = Vector3.ONE * (0.6 + _marker_t * 0.5) * Vector3(1.0, 0.25, 1.0)
	for h_v: Variant in hauls:
		var h: Dictionary = h_v
		if str(h["state"]) != "carried" or not things.has(str(h["thing"])):
			continue
		var t: Dictionary = things[str(h["thing"])]
		var pos: Vector3 = t["pos"]
		var going := false
		var path: Array = h["path"]
		var hand := _hand_carrier(h) if path.is_empty() else null
		if hand != null:
			# (one of them walked by hand: the load goes where the keys take her, turned as she looks)
			var hi := (h["members"] as Array).find(hand)
			var off: Vector3 = (h["offsets"] as Array)[hi]
			var at_h: Vector3 = pos + Basis(Vector3.UP, float(h["yaw"])) * off
			var ly := float(hand.get("look_yaw"))
			if not is_nan(ly):
				h["yaw"] = lerp_angle(float(h["yaw"]), ly, clampf(dt * 6.0, 0.0, 1.0))
			var mv := Vector3(manual_vel.x, 0.0, manual_vel.z)
			if mv.length() > 0.05:
				at_h += mv.normalized() * minf(mv.length(), haul_speed(h)) * dt
				going = true
			pos = at_h - Basis(Vector3.UP, float(h["yaw"])) * off
		elif not path.is_empty():
			var goal: Vector3 = path[0]
			var to := Vector3(goal.x - pos.x, 0.0, goal.z - pos.z)
			var dd := to.length()
			var stride := haul_speed(h) * dt
			if dd <= maxf(stride, 0.06):
				pos.x = goal.x
				pos.z = goal.z
				path.pop_front()
				going = not path.is_empty()          # (past a point of the way they go on in their stride)
			else:
				pos += to / dd * stride
				h["yaw"] = lerp_angle(float(h["yaw"]), atan2(to.x, to.z), clampf(dt * 2.2, 0.0, 1.0))
				going = true
		# it comes up off the ground over a moment, to where its handholds ride at the carriers' waists
		h["up"] = minf(1.0, float(h["up"]) + dt / LIFT_S)
		var base_y := float(ground_y.call(pos.x, pos.z)) + float(h["lift"]) * smoothstep(0.0, 1.0, float(h["up"]))
		pos.y = base_y
		t["pos"] = pos
		t["yaw"] = float(h["yaw"]) + float(h["turn"])
		var node: Node3D = t["node"]
		node.position = pos
		node.rotation.y = float(t["yaw"])
		var basis := Basis(Vector3.UP, float(h["yaw"]))
		var hm_list: Array = h["members"]
		for i in range(hm_list.size()):
			var hm: Node3D = hm_list[i]
			var at: Vector3 = pos + basis * ((h["offsets"] as Array)[i] as Vector3)
			hm.position = Vector3(at.x, float(ground_y.call(at.x, at.z)), at.z)
			hm.set("yaw", float(h["yaw"]))
			hm.set("moving", going)
			# her hands on its handholds: the wrists a little short of them, toward her
			var fig: Object = hm.get("fig")
			if fig != null:
				var goals := {}
				var mine: Dictionary = (h["grips"] as Array)[i]
				var toward := ((h["offsets"] as Array)[i] as Vector3)
				toward.y = 0.0
				toward = toward.normalized() * 0.07
				for side: String in mine:
					goals[side] = pos + basis * ((mine[side] as Vector3) + toward)
				fig.set("hands_on", goals)
	for m_v: Variant in members:
		var m: Node3D = m_v
		m.call("step", dt, manual_vel if bool(m.get("manual")) else Vector3.ZERO)
	if first_person and own_body and leader() != null:
		own_eyes(leader().get("fig") as KCharFigure, true)
	# the carts being pulled: each follows the hands on its shafts, rolling only the way its wheels point
	for h_v2: Variant in hauls:
		var hp: Dictionary = h_v2
		if str(hp["state"]) != "pulled" or not things.has(str(hp["thing"])):
			continue
		var ct: Dictionary = things[str(hp["thing"])]
		var puller: Node3D = (hp["members"] as Array)[0]
		var kin: Dictionary = ct["kin"]
		var pyaw := float(puller.get("yaw"))
		var hands: Vector3 = (puller.call("feet") as Vector3) - KWheeled.forward(pyaw) * SHAFT
		# (no heading is given for the puller: a person between the shafts turns the cart with her, she is not a
		# tractor it can jack-knife against)
		KWheeled.step(kin, hands, dt)
		KWheeled.pose_node(kin, ct["node"] as Node3D, ct["rig"] as Dictionary, ground_y)
		var axle: Vector3 = kin["pos"]
		ct["pos"] = Vector3(axle.x, float(ground_y.call(axle.x, axle.z)), axle.z)
		ct["yaw"] = float(kin["yaw"])
		# the nearer the cart and its load are to all she can pull, the slower she goes
		var all_up := thing_mass(ct)
		var can := KInventory.pull_cap_kg(float(puller.get("strength")), ROLLING)
		puller.set("pace", lerpf(1.0, 0.5, clampf(all_up / maxf(1.0, can), 0.0, 1.0)) if all_up <= can else 0.12)


func _process(dt: float) -> void:
	if get_meta("stepped_by_host", false):
		return
	step(dt)


## the eyes of the one walked by hand (world), for a host's first-person camera. With her body drawn (own_body) the
## eye rides her head's joint as her pose has it, rigidly: a lunge carries it forward, a cut turns it, and an eye that
## lagged a blow's quick head was left inside her own face
func eye() -> Vector3:
	var m := leader()
	if m == null:
		return Vector3.ZERO
	if own_body and first_person:
		return _eye_of(m)                       # (as her pose is this instant: a fight poses her after the party's step)
	return (m.call("feet") as Vector3) + Vector3(0.0, 1.62, 0.0)


## where a member's eyes are now: over and before her head's joint as her pose has it, before her the way she faces
func _eye_of(m: Node3D) -> Vector3:
	var fig := m.get("fig") as KCharFigure
	var feet: Vector3 = m.call("feet")
	if fig == null or fig.skeleton == null or fig._head < 0:
		return feet + Vector3(0.0, 1.62, 0.0)
	var sk := fig.skeleton
	var xf := sk.global_transform if sk.is_inside_tree() else (m.transform * fig.transform * sk.transform)
	# (over and before the joint in the head's own frame, as it is turned now: before her face wherever the face is)
	var pose := sk.get_bone_global_pose(fig._head)
	var rest := sk.get_bone_global_rest(fig._head)
	return xf * (pose.origin + pose.basis * (rest.basis.inverse() * Vector3(0.0, EYE_UP, EYE_FWD)))
