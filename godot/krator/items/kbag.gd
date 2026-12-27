extends CanvasLayer
## ONE WALKER'S BAG (2026-12-24): the party yard's inventory (krator/party/party_hud.gd) for a host with one person in it and no party. The same
## window, the same places and weights (KInventory), the same pictures; a chest opened beside it, things dragged or double-clicked across, and what
## is dragged off the page and let go over the world is put down there.
##   const KBag := preload("res://krator/items/kbag.gd")
##   var bag := KBag.new(); add_child(bag); bag.setup(inv, "The Second Secretary")
##   bag.put = func(id: String, n: int) -> bool: ...        # the host lays it in the world; true, and it has left the bag
##   bag.on_use = func(id: String) -> bool: ...             # a double click: a letter is read; true, and no more is done with it
##   bag.toggle()                                           # KInput "k_bag"
##   bag.open_store({"id", "inv", "label", "note", "sealed"})    # sealed: looked into, nothing taken
##   if bag.close(): (something was open: Esc has done its work)
## A host's own things: KItems.register(id, {...}), and KItemModels.register(id, func() -> Node3D: ...) for how they look.

const KInventory := preload("res://krator/items/kinventory.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const InventoryWindow := preload("res://krator/items/inventory_window.gd")


class DropCatcher extends Control:
	## the world behind the windows: a thing dragged off them and let go over it
	var on_drop: Callable = Callable()

	func _can_drop_data(_at: Vector2, data: Variant) -> bool:
		return data is Dictionary and bool((data as Dictionary).get("krator_item", false))

	func _drop_data(_at: Vector2, data: Variant) -> void:
		if on_drop.is_valid():
			on_drop.call(data as Dictionary)


signal said(text: String)                  # why something was refused
signal store_closed(st: Dictionary)

var inv: RefCounted = null
var who := ""
var put: Callable = Callable()
var on_use: Callable = Callable()
var thumbs: Node = null
var win: PanelContainer = null
var store_win: PanelContainer = null
var store := {}
var catcher: Control = null


func _init() -> void:
	layer = 20
	name = "KBag"


func setup(p_inv: RefCounted, p_who: String) -> void:
	inv = p_inv
	who = p_who
	thumbs = KItemThumbs.new()
	add_child(thumbs)
	catcher = DropCatcher.new()
	catcher.name = "World"
	catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_PASS      # (clicks go on to the world)
	catcher.set("on_drop", let_go)
	catcher.visible = false
	add_child(catcher)
	win = _window("BagWindow")
	win.set("wears", false)
	win.call("bind", inv, who)
	store_win = _window("StoreWindow")
	store_win.set("wears", false)
	store_win.set("weighs", false)
	win.set("other_inv", func() -> RefCounted: return (store_win.get("inv") as RefCounted) if store_win.visible and not bool(store.get("sealed", false)) else null)
	store_win.set("other_inv", func() -> RefCounted: return inv if win.visible else null)
	var use := func(id: String) -> bool: return on_use.is_valid() and bool(on_use.call(id))
	win.set("on_use", use)
	store_win.set("on_use", func(id: String) -> bool: return bool(store.get("sealed", false)) and use.call(id))      # (in a chest a double click takes it)


func _window(nm: String) -> PanelContainer:
	var w := InventoryWindow.new()
	w.name = nm
	w.set("thumbs", thumbs)
	w.visible = false
	add_child(w)
	w.connect("refused", func(why: String) -> void: said.emit(why))
	w.connect("closed", func() -> void:
		if w == store_win:
			_store_gone()
		_place())
	return w


func windows_open() -> bool:
	return win != null and (win.visible or store_win.visible)


func toggle(on: Variant = null) -> void:
	win.visible = (not win.visible) if on == null else bool(on)
	if win.visible:
		win.call("refresh")
	elif store_win.visible:
		close_store()
	_place()


## what one looks into: a chest's own KInventory, as many places as it has. With one open already, that one is closed
func open_store(st: Dictionary) -> void:
	if store_win.visible and str(store.get("id", "")) != str(st.get("id", "")):
		_store_gone()
	store = st
	store_win.set("read_only", bool(st.get("sealed", false)))
	store_win.set("heading", str(st.get("label", "")))
	store_win.set("note", str(st.get("note", "")))
	store_win.call("bind", st["inv"], str(st.get("label", "")))
	store_win.visible = true
	win.visible = true
	win.call("refresh")
	_place()


func close_store() -> bool:
	if store_win == null or not store_win.visible:
		return false
	store_win.visible = false
	_store_gone()
	_place()
	return true


func _store_gone() -> void:
	var was := store
	store = {}
	if not was.is_empty():
		store_closed.emit(was)


## everything shut; false when nothing was open
func close() -> bool:
	if not windows_open():
		return false
	close_store()
	win.visible = false
	_place()
	return true


## let go over the world: out of one's own bag it is put down; out of a chest it has to be taken first
func let_go(d: Dictionary) -> bool:
	if d["inv"] != inv or str(d["where"]) == "worn":
		said.emit("Take it first.")
		return false
	var st: Dictionary = inv.call("take_at", str(d["where"]), int(d["index"]))
	if st.is_empty():
		return false
	if put.is_valid() and bool(put.call(str(st["id"]), int(st["n"]))):
		return true
	inv.call("add", str(st["id"]), int(st["n"]))
	said.emit("There is no room for it here.")
	return false


func _place() -> void:
	catcher.visible = windows_open()
	if not windows_open() or not is_inside_tree():
		return
	var vs := get_viewport().get_visible_rect().size
	for w: Control in [win, store_win]:
		w.reset_size()
	win.position = Vector2(vs.x - 16.0 - win.size.x, maxf(70.0, vs.y - 190.0 - win.size.y - (store_win.size.y + 10.0 if store_win.visible else 0.0)) if vs.y > 700.0 else 40.0)
	store_win.position = Vector2(vs.x - 16.0 - store_win.size.x, win.position.y + win.size.y + 10.0) if win.visible else Vector2(vs.x - 16.0 - store_win.size.x, 90.0)


func _process(_dt: float) -> void:
	if windows_open():
		_place()
