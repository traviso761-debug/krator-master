extends CanvasLayer
## Searching the wreckage on foot: what is in reach, the prompt, the time it takes, and the two windows (what lies there, what is carried). The key is the
## shared one (krator/interact: E, or X on a pad); I shows what is carried; Esc or walking off closes the windows. kf_salvage.gd has what there is to find.

const KInput := preload("res://krator/interact/kinput.gd")
const KInteract := preload("res://krator/interact/kinteract.gd")
const Prompt := preload("res://krator/interact_prompt.gd")
const Pane := preload("res://krator/items/inventory_window.gd")
const Thumbs := preload("res://krator/items/item_thumbs.gd")
const KItems := preload("res://krator/items/kitems.gd")
const Salvage := preload("res://kyrene_fall/kf_salvage.gd")
const REACH := 1.5                          # metres from the walker's middle


## what lies at a piece, in the shared window: a place, not a person
class Lying extends Pane:
	func refresh() -> void:
		super()
		if inv != null:
			_title.text = owner_name
			_load_lbl.text = "%.1f kg lies here" % inv.gross_kg()
			_load_bar.visible = false
			_tab_body.visible = false


var h: Node3D                               # kf_sites
var foot: CharacterBody3D                   # kf_walk
var salvage := Salvage.new()
var picker := KInteract.Picker.new()
var hud := Prompt.new()
var there := Lying.new()
var mine := Pane.new()
var at := {}                                # the search under way: {k, q, left, all, from}
var _open_at := Vector3.ZERO
var _held := false                          # the mouse was the walker's before a window opened
var _t := 0.0


func _ready() -> void:
	layer = 17
	KInput.ensure()
	add_child(hud)
	var thumbs := Thumbs.new()
	add_child(thumbs)
	for w: Control in [there, mine]:
		w.thumbs = thumbs
		w.visible = false
		add_child(w)
		w.refused.connect(func(why: String) -> void: hud.show_toast("Not possible", why, 2.5))
		w.closed.connect(close)
	there.other_inv = func() -> RefCounted: return mine.inv if mine.visible else null
	mine.other_inv = func() -> RefCounted: return there.inv if there.visible else null
	mine.bind(salvage.inv, "You")
	picker.add("nodes", KInteract.nodes_provider(get_tree()))
	picker.add("salvage", _offers)


func _ctx() -> Dictionary:
	var eye: Vector3 = foot.position + Vector3(0, foot.EYE, 0)
	var ray: Vector3 = Basis(Vector3.UP, foot.yaw) * Basis(Vector3.RIGHT, foot.pitch) * Vector3.FORWARD
	var r := PhysicsRayQueryParameters3D.create(eye, eye + ray * 3.2, 0xffffffff, [foot.get_rid()])
	r.hit_back_faces = true
	var hit := foot.get_world_3d().direct_space_state.intersect_ray(r)
	if not hit.is_empty():
		hit.dist = eye.distance_to(hit.position)
	return KInteract.ctx(foot.position, ray, hit, {"inv": salvage.inv, "hud": hud})


## how thoroughly people have been over the place p: 0 far from the towns, 1 in one
func worked(p: Vector2) -> float:
	var best := 0.0
	for q: Array in h._fall.trail.picked:
		best = maxf(best, 1.0 - (p / 2000.0 + h._px).distance_to(Vector2(q[0], q[1])) * 2.0 / q[2])
	return best


## the pieces in reach that can be searched
func _offers(c: Dictionary) -> Array:
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = SphereShape3D.new()
	ask.shape.radius = REACH
	ask.transform.origin = foot.position + Vector3(0, 0.9, 0)
	ask.exclude = [foot.get_rid()]
	var seen := {}
	var out := []
	for r: Dictionary in foot.get_world_3d().direct_space_state.intersect_shape(ask, 32) + [{"collider": c.center_col}]:
		var b: Object = r.collider
		if b == null or seen.has(b) or not b.has_meta("piece") or not Salvage.holds(b.get_meta("piece")):
			continue
		seen[b] = true
		var x := _offer(b.get_meta("piece"), c, b == c.center_col)
		if not x.is_empty():
			out.append(x)
	return out


func _sees(q: Array, c: Dictionary) -> bool:
	var a: Vector3 = c.viewer + Vector3(0, 1.0, 0)
	var hit := foot.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, Vector3(q[3].x, a.y, q[3].y), 0xffffffff, [foot.get_rid()]))
	return hit.is_empty() or hit.collider.has_meta("piece") and hit.collider.get_meta("piece")[3] == q[3]


func _offer(q: Array, c: Dictionary, looked_at: bool) -> Dictionary:
	if Salvage.fitted(q[0]) and not looked_at and not _sees(q, c):                # not through a wall
		return {}
	var i := Salvage.side(q, Vector2(c.viewer.x, c.viewer.z))
	var k := Salvage.key(h.site, q, i)
	var what: String = Salvage.HOLDS[q[0]][0]
	var n := Salvage.count(q)
	var f: Vector2 = KInteract.facing(c, Vector3(q[3].x, 0, q[3].y))
	if not looked_at and f.y < 0.3 and f.x > q[2] * 0.35:                        # behind one's back, unless one stands in the midst of it
		return {}
	var score: float = (-10.0 if looked_at else 0.0) + 1.0 - f.y + 0.01 * q[2]
	var left := 0
	for j in n:
		left += 0 if salvage.sides.has(Salvage.key(h.site, q, j)) else 1
	if salvage.sides.has(k):
		if Salvage.empty(salvage.sides[k]):
			return KInteract.cand("spent", score + 5.0, "Nothing left here", "%d of %d sides not yet searched: go round" % [left, n], Callable()) if left > 0 else {}
		return KInteract.cand("left", score, "Take from the " + what, _list(salvage.sides[k]), func(_c: Dictionary) -> bool: return open(k))
	if Salvage.stripped(k, worked(q[3])):
		return KInteract.cand("stripped", score + 5.0, "Stripped long ago", "The %s: cut marks, and nothing behind them" % what, Callable())
	return KInteract.cand("search", score, "Search the " + what, Salvage.HOLDS[q[0]][1] + ("" if n == 1 else "  ·  %d of %d sides not yet searched" % [left, n]), func(_c: Dictionary) -> bool:
		at = {"k": k, "q": q, "left": Salvage.takes(q), "all": Salvage.takes(q), "from": foot.position}
		return true)


static func _list(s: RefCounted) -> String:
	var out := PackedStringArray()
	for g: Variant in s.body:
		if g != null:
			out.append("%d × %s" % [g.n, KItems.label(g.id)])
	return ", ".join(out)


## the walker calls this each physics frame
func step(dt: float) -> void:
	if not at.is_empty():
		at.left -= dt
		if foot.position.distance_to(at.from) > 0.7:
			at = {}
		elif at.left <= 0.0:
			var q: Array = at.q
			var k: String = at.k
			at = {}
			var none: bool = Salvage.empty(salvage.search(k, q))
			h.save.keep()
			if none:
				hud.show_toast("Nothing", "Nothing here worth carrying.", 2.5)
			else:
				open(k)
		else:
			hud.set_prompt("Searching…  %d %%" % int(100.0 * (1.0 - at.left / at.all)), "Walk off to stop", "…")
			return
	if (there.visible or mine.visible) and foot.position.distance_to(_open_at) > 1.5:
		close()
	_t -= dt
	if _t > 0.0:
		return
	_t = 0.1
	if there.visible:
		hud.set_prompt("Take it all", "As much as you can carry at a full pace", KInput.glyph("k_interact"))
		return
	var c := picker.pick(_ctx())
	hud.set_prompt(c.get("prompt", ""), c.get("sub", ""), KInput.glyph("k_interact") if c.get("act", Callable()).is_valid() else "–")


## the walker has left the ground for the free eye
func rest() -> void:
	at = {}
	close()
	visible = false
	hud.visible = false
	foot.hurt.visible = false


## what the key does where the walker stands
func use() -> bool:
	if not at.is_empty():
		return false
	if there.visible:
		var n: int = salvage.take(there.inv)
		if Salvage.empty(there.inv):
			close()
			hud.show_toast("Taken", "Carrying %.0f of %.0f kg" % [salvage.inv.load_kg(), salvage.inv.cap_kg()], 2.5)
		else:
			hud.show_toast("Too much to carry" if n == 0 else "Took what you could", "Left here: %s. Double click takes it anyway, and slows you." % _list(there.inv), 4.0)
		return n > 0
	return picker.interact(_ctx())


func open(k: String) -> bool:
	there.bind(salvage.sides[k], "Found here")
	there.visible = true
	_show()
	return true


func _show() -> void:
	mine.visible = true
	mine.refresh()
	if there.visible:
		there.refresh()                                                         # each knows the other is open
	_open_at = foot.position
	_t = 0.0
	_held = _held or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_place.call_deferred()


## side by side over the middle of the screen
func _place() -> void:
	if not is_inside_tree():
		return
	var v := get_viewport().get_visible_rect().size
	there.position = Vector2(v.x * 0.5 - there.size.x - 12.0, (v.y - there.size.y) * 0.4)
	mine.position = Vector2(v.x * 0.5 + 12.0 if there.visible else (v.x - mine.size.x) * 0.5, (v.y - mine.size.y) * 0.4)


func close() -> void:
	if there.visible or mine.visible:                                           # things may have changed hands
		h.save.keep()
	there.visible = false
	mine.visible = false
	if _held:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_held = false
	_t = 0.0


func _input(e: InputEvent) -> void:
	if not h.on_foot():
		return
	KInput.note(e)
	if not foot.hurt.up():                                                      # out cold, or dead: then the key goes back to the last save
		if foot.hurt.dead and e.is_action_pressed("k_interact"):
			h.back()
			get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("k_interact"):
		use()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_I:
		if mine.visible:
			close()
		else:
			_show()
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F5:
		if h.save.save():
			hud.show_toast("Saved", "Kept: what you carry, what you searched, where you stand.", 2.5)
		else:
			hud.show_toast("Not saved", h.save.why if h.save.why != "" else "The file could not be written.", 5.0)
	elif e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_H:
		var no: String = foot.hurt.mend(salvage.inv)
		if no == "":
			hud.show_toast("Splinted", "It bears weight, and will knit. Slower until it has.", 3.5)
			h.save.keep()
		else:
			hud.show_toast("Not possible", no, 3.5)
	elif e.is_action_pressed("k_cancel") and mine.visible:
		close()
	else:
		return
	get_viewport().set_input_as_handled()
