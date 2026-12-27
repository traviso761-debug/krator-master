extends Control
## One place on an inventory or equipment screen: it shows what is there and takes a drag.
##   where "body" or "pack" with `index`: a place of that page.   where "worn" with `slot`: a place on the body.
## A thing is dragged from any place to any other: place to place moves or stacks it (between two inventories it changes
## hands), a place to the body wears or wields it, the body to a place takes it off. A double click does the obvious:
## with another inventory open beside this one the thing goes across to it; otherwise it is worn (or taken off). A right
## click always wears or takes off. What the inventory refuses comes back through `on_refused` with the reason.

const KItems := preload("res://krator/items/kitems.gd")

const CELL := 56.0
const LABELS := {"head": "Head", "torso": "Body", "gloves": "Hands", "legs": "Legs", "feet": "Feet", "back": "Back", "hand_r": "Right hand", "hand_l": "Left hand"}

var inv: RefCounted = null                 # KInventory
var where := "body"
var index := -1
var slot := ""
var thumbs: Node = null                    # KItemThumbs
var on_refused: Callable = Callable()
var on_changed: Callable = Callable()
var read_only := false                     # looked at, not handled (another person's things)
var other: Callable = Callable()           # -> the KInventory open beside this one that things can go across to, or null
var on_use: Callable = Callable()          # (id) -> bool: what a host does with a thing here (a letter is read); true, and no more is done
var _hover := false


func _init() -> void:
	custom_minimum_size = Vector2(CELL, CELL)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(func():
		_hover = true
		queue_redraw())
	mouse_exited.connect(func():
		_hover = false
		queue_redraw())


## what is here: {id, n} or {}
func held() -> Dictionary:
	if inv == null:
		return {}
	if where == "worn":
		var id := str(inv.worn.get(slot, ""))
		if id == "":
			# the other hand of a two-handed thing shows it too
			id = str(inv.call("in_hand", slot)) if slot.begins_with("hand") else ""
			return {"id": id, "n": 1, "shadow": true} if id != "" else {}
		return {"id": id, "n": 1}
	var pg: Array = inv.call("page", where)
	if index < 0 or index >= pg.size() or pg[index] == null:
		return {}
	return pg[index] as Dictionary


func _get_tooltip(_at: Vector2) -> String:
	var h := held()
	if h.is_empty():
		return (LABELS.get(slot, "") as String) if where == "worn" else ""
	var n := float(h["n"])
	var whole := absf(n - roundf(n)) <= 0.01
	if whole:
		return KItems.describe(str(h["id"])) + (("\n× %d" % int(n)) if n > 1.0 else "")
	return KItems.describe(str(h["id"])) + ("\n× %.1f  ·  %.1f kg in all" % [n, n * KItems.kg(str(h["id"]))])


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var h := held()
	draw_rect(r, Color(0.07, 0.062, 0.05, 0.96), true)
	if not h.is_empty():
		var id := str(h["id"])
		var col := KItems.color(id)
		draw_rect(r.grow(-2.0), Color(col.r * 0.42, col.g * 0.42, col.b * 0.42, 0.9), true)
		var tex: Texture2D = thumbs.call("texture", id) if thumbs != null else null
		if tex != null:
			draw_texture_rect(tex, r.grow(-3.0), false, Color(1, 1, 1, 0.45 if bool(h.get("shadow", false)) else 1.0))
		if float(h["n"]) > 1.0 or absf(float(h["n"]) - roundf(float(h["n"]))) > 0.01:
			var fnt := ThemeDB.fallback_font
			var txt := str(int(h["n"])) if absf(float(h["n"]) - roundf(float(h["n"]))) <= 0.01 else "%.1f" % float(h["n"])
			var ts := fnt.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
			draw_string_outline(fnt, Vector2(size.x - ts.x - 4.0, size.y - 5.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, Color(0, 0, 0, 0.9))
			draw_string(fnt, Vector2(size.x - ts.x - 4.0, size.y - 5.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 0.96, 0.84))
	elif where == "worn":
		var fnt2 := ThemeDB.fallback_font
		var lab := str(LABELS.get(slot, slot))
		var ts2 := fnt2.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
		draw_string(fnt2, Vector2((size.x - ts2.x) * 0.5, size.y * 0.5 + 4.0), lab, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.62, 0.56, 0.44, 0.9))
	draw_rect(r, Color(0.95, 0.80, 0.42) if _hover else Color(0.40, 0.31, 0.19, 0.95), false, 2.0 if _hover else 1.0)


func _refuse(res: Dictionary) -> bool:
	if not bool(res.get("ok", false)) and on_refused.is_valid():
		on_refused.call(str(res.get("why", "")))
	if on_changed.is_valid():
		on_changed.call()
	return bool(res.get("ok", false))


func _get_drag_data(_at: Vector2) -> Variant:
	var h := held()
	if read_only or h.is_empty() or bool(h.get("shadow", false)):
		return null
	var pv := TextureRect.new()
	pv.texture = thumbs.call("texture", str(h["id"])) if thumbs != null else null
	pv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pv.custom_minimum_size = Vector2(CELL, CELL)
	pv.size = Vector2(CELL, CELL)
	pv.modulate.a = 0.85
	set_drag_preview(pv)
	return {"krator_item": true, "inv": inv, "where": where, "index": index, "slot": slot, "id": str(h["id"]), "n": int(h["n"])}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	if read_only or not (data is Dictionary) or not bool((data as Dictionary).get("krator_item", false)):
		return false
	var d: Dictionary = data
	if where == "worn":
		# only its own things go on a body, and only where they are worn
		return d["inv"] == inv and KItems.equip_slots(str(d["id"])).has(slot)
	return true


func _drop_data(_at: Vector2, data: Variant) -> void:
	take_drop(data as Dictionary)


## what a drop here does (also called by tests, with the dictionary `_get_drag_data` gives)
func take_drop(d: Dictionary) -> bool:
	var src: RefCounted = d["inv"]
	var from := str(d["where"])
	if where == "worn":
		if src != inv:
			return _refuse({"ok": false, "why": "Take it into the inventory first."})
		if from == "worn":
			# hand to hand
			var id := str(d["id"])
			var chk: Dictionary = inv.call("can_equip", id, slot)
			if not bool(chk["ok"]):
				return _refuse(chk)
			var other: Variant = inv.worn.get(slot, null)
			inv.worn.erase(str(d["slot"]))
			if other != null:
				inv.worn[str(d["slot"])] = other
			inv.worn[slot] = id
			inv.changed.emit()
			return _refuse({"ok": true})
		return _refuse(inv.call("equip_from", from, int(d["index"]), slot))
	# onto a place of a page
	if from == "worn":
		if src != inv:
			return _refuse({"ok": false, "why": "Take it off first."})
		return _refuse(inv.call("unequip", str(d["slot"]), where, index))
	if src == inv:
		return _refuse(inv.call("move", from, int(d["index"]), where, index))
	# between two inventories: the stack changes hands, to this place if it is free (or holds its like), else wherever
	# there is room; what finds no room stays where it was
	var st: Dictionary = src.call("take_at", from, int(d["index"]))
	if st.is_empty():
		return _refuse({"ok": false, "why": "Nothing there."})
	var pg: Array = inv.call("page", where)
	var left := int(st["n"])
	if index >= 0 and index < pg.size() and pg[index] == null:
		var cap := KItems.stack_max(str(st["id"]))
		pg[index] = {"id": st["id"], "n": mini(left, cap)}
		left -= mini(left, cap)
		inv.changed.emit()
	if left > 0:
		left = int(inv.call("add", str(st["id"]), left, where))
	if left > 0:
		src.call("add", str(st["id"]), left)
		return _refuse({"ok": false, "why": "No room for %d of them." % left})
	return _refuse({"ok": true})


func _gui_input(ev: InputEvent) -> void:
	var mb := ev as InputEventMouseButton
	if mb == null or not mb.pressed:
		return
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.double_click:
		quick()
		accept_event()
	elif mb.button_index == MOUSE_BUTTON_RIGHT:
		wear()
		accept_event()


## the other inventory a thing here can go across to, if one is open
func across() -> RefCounted:
	var to: RefCounted = (other.call() as RefCounted) if other.is_valid() else null
	return to if to != inv else null


## the obvious thing: with another inventory open, what is in a place goes across to it; otherwise it is used, if the host has
## a use for it, or as `wear`
func quick() -> bool:
	var to := across()
	if to != null and where != "worn":
		return hand_over(to)
	return wear()


## what is in this place goes to another inventory, wherever it has room; what finds no room stays
func hand_over(to: RefCounted) -> bool:
	var h := held()
	if read_only or h.is_empty() or inv == null or to == null or where == "worn":
		return false
	var st: Dictionary = inv.call("take_at", where, index)
	if st.is_empty():
		return false
	var n := int(st["n"])
	var left := int(to.call("add", str(st["id"]), n))
	if left > 0:
		var pg: Array = inv.call("page", where)
		if index >= 0 and index < pg.size() and pg[index] == null:
			pg[index] = {"id": st["id"], "n": left}
			inv.changed.emit()
		else:
			inv.call("add", str(st["id"]), left, where)
		return _refuse({"ok": false, "why": "No room for it there." if left == n else "No room for %d of them." % left})
	return _refuse({"ok": true})


## wear or wield what is in a place; take off what is on the body
func wear() -> bool:
	var h := held()
	if on_use.is_valid() and not h.is_empty() and bool(on_use.call(str(h["id"]))):
		return true
	if read_only or h.is_empty() or inv == null:
		return false
	if where == "worn":
		if bool(h.get("shadow", false)):
			return false
		return _refuse(inv.call("unequip", slot))
	if KItems.equip_slots(str(h["id"])).is_empty():
		return false
	return _refuse(inv.call("equip_from", where, index))
