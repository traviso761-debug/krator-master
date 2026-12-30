extends Node3D
## WHAT A HAND CAN DO HERE (2026-12-24): the interface of the Sanctum, for one visitor. The key the host's map calls k_interact ([E]) does the nearest
## thing one faces (KInteract); with k_reveal ([Alt]) held everything it works on is outlined, with k_goods ([Ctrl]) held only what holds things and
## what can be taken (krator/interact/khighlight.gd); what is looked at or read stays until one is done with it (krator/interact/kreading.gd); what is
## taken goes into a bag like the party yard's, [I] (krator/items/kbag.gd), and the chests and drawers are the yard's (furniture_compartments.gd).
## Everything a hand can do is a `use` of its zone (sn_zone.gd): the builders' own, and those this adds before the zones are finished:
##   sn_lore.gd    what is looked at and read, and what the visitor makes of it
##   sn_goods.gd   what can be taken, where it lies, and what stands here to be opened
##   sn_things.gd  the shape of each, for its outline
## A use may say: kind (use, read, look, talk, store, take; else from its first word), id, name (what it is called while Alt is held), shapes.
## ANOTHER BUILDING takes the whole of it with tables of its own: a script that extends this one and sets `words` and `wares` in its _init(). What its
## host must have, and what the tables must have: krator/interact/README.md, "A building with tables of its own"; tests/touch_host_test.gd is one.

const Things := preload("res://sanctum/sn_things.gd")
const Lore := preload("res://sanctum/sn_lore.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Folk := preload("res://sanctum/sn_folk.gd")
const KHighlight := preload("res://krator/interact/khighlight.gd")
const KReading := preload("res://krator/interact/kreading.gd")
const KBag := preload("res://krator/items/kbag.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")

## of two things equally near, this much sooner (metres): what one has to look for goes before what one cannot miss
const BIAS := {"take": -0.10, "store": -0.05, "use": 0.0, "read": 0.10, "talk": 0.0, "look": 0.40}
const PROSPECT := 0.62                 # a whole prospect is offered to whoever looks at it, give or take this, radians
const TALK_M := 11.0                   # as far off as people are outlined
const TAKE_M := 22.0                   # and what can be taken
const FIRST := ["use", "store", "take", "talk", "read", "look"]
const VIEW_M := 95.0                   # a whole wall, a mirror of the choir: as far off as one looks at it from
const GLIM := 0.10                     # the light in what is open, at an exposure of one
const LEAVE_M := 2.6                   # from an open drawer it shuts itself
const SHAPE := ["plate", "mark", "r", "max", "only", "seek", "box", "boxes", "flat", "like", "along", "top", "lift", "bare"]      # how tools/outline_boxes.gd finds a thing

var words: GDScript = Lore             # WHO, of(zone) -> notes, hint(zone, prompt, at) -> options
var wares: GDScript = Goods            # PRE, ITEMS, BROUGHT, STORES, register(mats), furnish(zone), open_up(zones, wood), lay(zone, item, n, at, yaw, sub, up)
var host: Node = null
var hl: Node3D = null
var rd: CanvasLayer = null
var bag: CanvasLayer = null
var inv: RefCounted = null
var wood: Node = null                  # the drawers, lids and doors
var acting := false                    # the key's own act is running: what it says is a caption, and stays
var forced := ""                       # a picture's: "all" or "goods" as if that key were held
var best := {}                         # what the key would do now
var _by := ""                          # what opened the caption that is up
var _glim: OmniLight3D = null
var _open := {}                        # the use whose drawer is open
var _boxes := {}                       # use id -> its box in the world
var _flash := 0.0
var _flash_what := ""
var _ghosts := 0                       # frames since the zone was entered: its outlines are drawn ahead of the key
var _ahead: Array = []


# ------------------------------------------------------------------ before the zones are finished
## a zone's notes, its chests and what lies about in it, as uses
static func furnish(z: Node3D, p_words: GDScript = Lore, p_wares: GDScript = Goods) -> void:
	_know(p_wares, z.get("mats"))
	var zid := str(z.get("id"))
	for q: Dictionary in (p_words.call("of", zid) as Array):
		var o := {"kind": q["kind"], "id": q["id"], "name": q["name"], "reach": float(q.get("reach", 3.0)), "sub": str(q.get("sub", "")), "note": q}
		for s: String in ["wide", "until", "view", "toward", "first"] + SHAPE:
			if q.has(s):
				o[s] = q[s]
		if q.has("till") or q.has("after"):      # (a note that is true only until something has happened, or one of several; or only from then on; or between the two)
			var till: Array = [] if not q.has("till") else (q["till"] if q["till"] is Array else [q["till"]])
			var since: String = q.get("after", "")
			o["until"] = func() -> bool:
				var h: Node = z.get("host")
				return till.any(func(f: String) -> bool: return bool(h.call("has", f))) or since != "" and not bool(h.call("has", since))
		z.call("use", q["p"], str(q["say"]), func(_c: Dictionary) -> bool:
			((z.get("host") as Node).get("touch") as Node).call("tell", q)
			return true, o)
	for u: Dictionary in (z.get("uses") as Array):      # (and what the builders' own are called, and where their shapes are looked for)
		var h: Dictionary = {} if u.has("note") else p_words.call("hint", zid, str(u["prompt"]), u["p"])
		for s: String in h:
			if s != "near" and not u.has(s):
				u[s] = Vector3(h[s][0], h[s][1], h[s][2]) if s in ["seek", "along", "mark"] else h[s]
		if h.has("round"):      # ([how far to every side, from how far under its own place, to how far over it])
			var p: Vector3 = u["p"]
			var a: Array = h["round"]
			u["box"] = [p.x - a[0], p.y - a[1], p.z - a[0], p.x + a[0], p.y + a[2], p.z + a[0]]
	p_wares.call("furnish", z)


## a building's things are known by name and by shape before the first of them is laid out
static var _known: Array = []
static func _know(p_wares: GDScript, mats: Object) -> void:
	if not _known.has(p_wares):
		_known.append(p_wares)
		p_wares.call("register", mats)


func setup(p_host: Node) -> void:
	host = p_host
	name = "Touch"
	KInput.ensure()
	_know(wares, host.get("mats"))
	rd = KReading.new()
	add_child(rd)
	rd.connect("opened", func(_t: String) -> void:
		if rd.get("is_page"):
			_sound("paper"))
	var sim: Node = host.get("sim")
	inv = sim.call("get_player_inv") if sim != null else KInventory.new(15.0)
	for id: String in (wares.get("BROUGHT") as Array):
		if int(inv.call("count", id)) == 0:
			inv.call("add", id, 1)
	bag = KBag.new()
	add_child(bag)
	bag.call("setup", inv, words.get("WHO"))
	bag.set("put", put_down)
	bag.set("on_use", look_at_own)
	bag.connect("said", func(why: String) -> void: host.call("toast", why, "", 3.0))
	bag.connect("store_closed", func(_st: Dictionary) -> void: _shut())
	wood = KratorFurnitureCompartments.new()
	add_child(wood)
	wares.call("open_up", host.get("zones"), wood)
	_stores()
	hl = KHighlight.new()
	hl.top_level = true      # (what it draws is laid out in the world, wherever the host itself stands)
	add_child(hl)
	hl.call("family", "robe", load("res://sanctum/shaders/sn_hl_fill.gdshader"), load("res://sanctum/shaders/sn_hl_line.gdshader"))
	hl.set("gain", func() -> float: return 1.0 / maxf(float(((host.get("sky") as Node).get("env") as Environment).tonemap_exposure), 0.01))
	hl.set("sees", func(eye: Vector3, at: Vector3) -> bool: return _sees(eye, at, 1.4))
	hl.call("add", "things", _things)
	hl.call("add", "people", _people)
	var ui: Node = host.get("ui")
	if ui != null:
		for q: Array in [["sn_use", "Use, Read, Look At or Take What Is Before You", "k_interact", func() -> void: use()],
			["sn_reveal", "Show What Can Be Used, Read or Spoken To (hold)", "k_reveal", func() -> void: flash("all")],
			["sn_goods", "Show What Holds Things and What Can Be Taken (hold)", "k_goods", func() -> void: flash("goods")],
			["sn_bag", "What You Carry", "k_bag", func() -> void: bag.call("toggle")]]:
			ui.call("register_shortcut", q[0], "Settlement & Simulation", q[1], KInput.glyph(q[2], false), KEY_NONE, q[3], false, false)


## the residents' own stores, in the sacks, crates, jars and bales that are drawn for them (sn_sim_plan.gd): looked into, and nothing is taken.
## One use for each kind of piece that stands in a place; what is outlined is as many of them as the sim has filled
const PIECES := {"generic_sack": ["sacks", "Look into the sacks", 0.45], "container_slatted_crate": ["crates", "Look into the crate", 0.5], "generic_storage_jar": ["jars", "Look into the jars", 0.45],
	"eternian_mulberry_paper_ream_bale": ["bales", "Look at the bales", 0.3]}
func _stores() -> void:
	var sim: Node = host.get("sim")
	var says: Variant = wares.get("STORES")
	if sim == null or not says is Dictionary or not sim.get("places") is Dictionary:
		return
	var places: Dictionary = sim.get("places")
	for g: String in SimPlan.BOX:          # (in the window each of them is pictured by what it is kept in)
		var glb := "res://data/props/trade/%s.glb" % SimPlan.BOX[g]
		if FileAccess.file_exists(glb):
			KItems.register("sn_" + g, KItems.get_item("sn_" + g).merged({"glb": glb}))
		else:
			KItemModels.register("sn_" + g, _picture.bind(str(SimPlan.BOX[g])))
	for pid: String in (says as Dictionary):      # (a row for one kind of thing in a place is no place)
		for e: Dictionary in ((places.get(pid, {}) as Dictionary).get("containers", []) as Array):
			if not bool(e.get("drawn", false)) or not PIECES.has(e["prop"]):
				continue
			var stands: Array = SimPlan.stand_of(e)
			var mid := Vector3.ZERO
			for t: Transform3D in stands:
				mid += t.origin / stands.size()
			var far := 0.0
			for t: Transform3D in stands:
				far = maxf(far, Vector2(t.origin.x - mid.x, t.origin.z - mid.z).length())
			var q: Array = PIECES[e["prop"]]
			var z: Node3D = (host.get("zones") as Dictionary).get(str(places[pid]["zone"]))
			if z == null:
				continue
			z.call("use", z.transform.affine_inverse() * (mid + Vector3(0, q[2], 0)), str(q[1]), open_store.bind(z, "%s.%s" % [pid, q[0]]), {"kind": "store", "id": "%s.%s" % [pid, q[0]], "sealed": true, "place": pid,
				"name": _first(str(places[pid]["name"])), "sub": _first(str(places[pid]["name"])), "says": (says as Dictionary).get("%s.%s" % [pid, q[0]], says[pid]), "reach": 1.9 + far, "wide": 0.9 + far, "piece": e["prop"], "stands": stands,
				"until": func() -> bool: return _filled(pid, e["prop"], stands.size()) == 0})


func _picture(piece: String) -> Node3D:
	var n := Node3D.new()
	var meshes: Dictionary = (host.get("shape_of") as Dictionary).get(piece, {})
	for si: int in meshes:
		var mi := MeshInstance3D.new()
		mi.mesh = meshes[si]
		n.add_child(mi)
	return n


static func _first(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


## (the act) the bag's window on what is in there now
func open_store(_c: Variant, z: Node3D, id: String) -> bool:
	for u: Dictionary in (z.get("uses") as Array):
		if str(u.get("id", "")) == id:
			var had := KInventory.new(1.0e9)
			var stock: Dictionary = (((host.get("sim") as Node).get("places") as Dictionary)[u["place"]] as Dictionary)["stock"]
			var kinds := stock.keys().filter(func(g: String) -> bool: return float(stock[g]) >= 0.5)
			had.body.resize(maxi(8, kinds.size()))
			had.body.fill(null)
			for j in kinds.size():
				had.body[j] = {"id": "sn_" + str(kinds[j]), "n": int(round(float(stock[kinds[j]])))}
			u["inv"] = had
			return open(z, u)
	return false


## how many of its pieces stand there now (sn_zone.gd, stores(): sacks and bales come and go with what is in them, crates and jars stay)
func _filled(pid: String, piece: String, most: int) -> int:
	return mini(most, int((host.get("sim") as Node).call("pieces_at", pid, piece))) if (host.get("_counted") as Dictionary).has("%s|%s" % [pid, piece]) else most


## and those pieces themselves: [mesh, its place in the world], or the node
func _pieces(z: Node3D, u: Dictionary) -> Array:
	var out: Array = []
	var n := _filled(u["place"], u["piece"], (u["stands"] as Array).size())
	var meshes: Dictionary = (host.get("shape_of") as Dictionary).get(u["piece"], {})
	for j in n:
		var t: Transform3D = u["stands"][j]
		for si: int in meshes:
			out.append([meshes[si], t])
		if meshes.is_empty():
			for f: Dictionary in (z.get("figures") as Array):
				if f.get("node") is Node3D and str(f["glb"]).ends_with("/%s.glb" % u["piece"]) and (z.transform * (f["p"] as Vector3)).distance_to(t.origin) < 0.05:
					out.append(f["node"])
	return out


# ------------------------------------------------------------------ each frame, and the keys
func step(dt: float, ctx: Dictionary, walking: bool, hud: CanvasLayer) -> void:
	best = (host.get("picker") as RefCounted).call("pick", ctx) if walking else {}
	var feet: Vector3 = ctx["viewer"]
	rd.call("step", dt, feet)
	if not _open.is_empty() and (_open["at"] as Vector3).distance_to(feet + Vector3(0, 1.0, 0)) > LEAVE_M:
		bag.call("close_store")
	_look_in(dt)
	var shown := {"p": "", "s": ""}
	if _over():
		shown = {"p": rd.call("prompt"), "s": ""}
	elif not best.is_empty():
		var u: Dictionary = best.get("u", {})
		var open: bool = not _open.is_empty() and u.get("id", "-") == _open["id"]
		shown = {"p": "Close" if open else str(best["prompt"]), "s": "" if open else str(best["sub"])}
	hud.call("set_prompt", shown["p"], shown["s"], KInput.glyph("k_interact"))
	_flash = maxf(0.0, _flash - dt)
	var what: String = forced if forced != "" else (KHighlight.asked() if _flash <= 0.0 else _flash_what)
	hl.set("focus", str(best.get("hl", "")))
	hl.call("step", dt, ctx.merged({"eye": (host.get("cam") as Node3D).global_position}, true), what)
	if not _ahead.is_empty():
		if not bool(hl.call("prepare", _ahead)):
			_ahead = []


## the key belongs to what is open: a page always, a caption as long as one still faces what it is about (or nothing else)
func _over() -> bool:
	return bool(rd.call("open")) and (bool(rd.get("is_page")) or best.is_empty() or str(best.get("hl", "")) == _by)


## what the key does
func use() -> bool:
	if _over():
		return bool(rd.call("advance"))
	if best.is_empty():
		return false
	rd.call("close")
	_by = str(best.get("hl", ""))
	acting = true
	var did: bool = (host.get("picker") as RefCounted).call("interact", host.get("ctx_now"))
	acting = false
	return did


## an event of the host's that nobody has taken. True: it was one of ours
func input(ev: InputEvent, walking: bool) -> bool:
	KInput.note(ev)
	if ev.is_action_pressed("k_interact") and walking:
		use()
		return true
	if ev.is_action_pressed("k_bag"):
		bag.call("toggle")
		return true
	return false


## before the panel sees it: Escape shuts what is open here first
func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("k_cancel") and (bool(rd.call("close")) or bool(bag.call("close"))):
		get_viewport().set_input_as_handled()


## the panel's own button for a key that is held: four seconds of it
func flash(what: String) -> void:
	_flash = 4.0
	_flash_what = what


## the zone one has come into: its outlines are made now, a few a frame, and not when the key goes down
func entered(id: String) -> void:
	var z: Node3D = (host.get("zones") as Dictionary).get(id)
	if z == null or DisplayServer.get_name() == "headless":
		return
	_ahead = _records(z)


func _sound(n: String, at := Vector3.INF, k := 0.7) -> void:
	host.call("sound", n, (host.call("eye_feet") as Vector3) + Vector3(0, 1.2, 0) if at == Vector3.INF else at, k)


# ------------------------------------------------------------------ what the key could do
static func _gone(u: Dictionary) -> bool:
	return bool(u.get("off", false)) or (u.has("until") and bool((u["until"] as Callable).call()))


## (of two things in one shape, the same: there is one outline for both)
func hl_id(z: Node3D, u: Dictionary) -> String:
	if not u.has("hl"):
		u["hl"] = "%s/%s" % [z.get("id"), Things.canon(str(z.get("id")), Things.id_of(u))]
	return u["hl"]


## (for the host's picker) what is within reach, by how near it is and how nearly one looks at it
func offers(c: Dictionary) -> Array:
	var out: Array = []
	var v: Vector3 = c["viewer"]
	var eye: Vector3 = c.get("eye", (host.get("cam") as Node3D).global_position)
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		if not z.visible:
			continue
		for u: Dictionary in (z.get("uses") as Array):
			var p := z.transform * (u["p"] as Vector3)
			if absf(p.y - v.y) > 3.0:
				continue
			if u.has("front") and (z.transform.basis * (u["front"] as Vector3)).dot(eye - p) < -0.05:      # (a leaf has two sides and a word for each: open, one sees both of them)
				continue
			var f := KInteract.facing(c, p)
			var off := INF
			for b in _parts(z, u):
				off = minf(off, _off(eye, c["ray_dir"], b))
			if u.has("toward") or off < 0.12:      # (a prospect: one stands where it is seen from, and looks there. And whoever has a thing before their eyes faces it)
				f.y = cos(off)
			if f.x > float(u["reach"]) or (f.y < 0.1 and f.x > 1.2) or _gone(u) or not _sees(eye, p, float(u.get("wide", 1.0))):
				continue
			if u.has("toward") and off > PROSPECT:
				continue
			var kind := Things.kind_of(u)
			# what one looks straight at goes before what only lies nearer, and of two of them the smaller: the cup, and not the bench it stands on.
			# (`first`: by so many metres a use goes before what stands about it: one needle among forty, the only way out of a trap)
			var gaze := clampf(1.0 - off / 0.12, 0.0, 1.0)
			var small := clampf(1.0 - box_of(z, u).size.length() / 3.0, 0.0, 1.0)
			out.append(KInteract.cand(kind, KInteract.score(f.x, f.y, 1.15, float(BIAS.get(kind, 0.0)) - float(u.get("first", 0.0))) + 0.7 * off - (0.5 + 1.1 * small) * gaze, str(u["prompt"]), str(u["sub"]), u["act"], {"u": u, "hl": hl_id(z, u)}))
	var folk: Node = host.get("folk")
	if folk != null and out.is_empty():
		var who: Dictionary = folk.call("facing", eye, c["ray_dir"])
		if not who.is_empty():
			out.append(KInteract.cand("talk", 0.6, "Speak", str(who["says"]), func(_c: Variant = null) -> bool:
				host.call("_speak", who)
				return true, {"hl": "folk/" + str(who["id"])}))
	return out


## A host may stand somewhere in a larger world (the citadel does): its feet, its zones and all that is reckoned here are then in its own metres, and only the engine's rays and
## what is drawn are in the world's. From the one to the other, and back; for a host that stands at the world's zero they are the same
func _out(p: Vector3) -> Vector3:
	return host.call("there", p) if host.has_method("there") else p


func _in(p: Vector3) -> Vector3:
	return host.call("here", p) if host.has_method("here") else p


## (a host that has no such question to ask of its walls sees everything within reach)
func _sees(eye: Vector3, at: Vector3, wide: float) -> bool:
	return not host.has_method("sees") or bool(host.call("sees", eye, at, wide))


## by how much one looks past it, radians
static func _off(eye: Vector3, fwd: Vector3, b: AABB) -> float:
	var q := (eye + fwd * maxf((b.get_center() - eye).dot(fwd), 0.1)).clamp(b.position, b.end)
	return minf(fwd.angle_to(q - eye), 1.2) if q.distance_squared_to(eye) > 1e-4 else 0.0


## a thing's box in the world: round all of it, and of its parts, each (between two rows of bales there is nothing to look at)
func box_of(z: Node3D, u: Dictionary) -> AABB:
	var l := _parts(z, u)
	var out := l[0]
	for b in l:
		out = out.merge(b)
	return out


func _parts(z: Node3D, u: Dictionary) -> Array[AABB]:
	var id := hl_id(z, u)
	if not _boxes.has(id):
		var l: Array[AABB] = []
		if u.has("stands"):
			var own := AABB()
			for m: Mesh in ((host.get("shape_of") as Dictionary).get(u["piece"], {}) as Dictionary).values():
				own = m.get_aabb() if own.size == Vector3.ZERO else own.merge(m.get_aabb())
			for t: Transform3D in (u["stands"] as Array):
				l.append(t * own if own.size != Vector3.ZERO else AABB(t.origin, Vector3(0, 0.6, 0)).grow(0.2))
		elif u.has("shapes"):
			for n: Node3D in (u["shapes"] as Array):
				l.append(z.transform * Things.node_box(n, z.global_transform.affine_inverse()))
		else:
			for q: Array in (Things.boxes(str(z.get("id"))).get(Things.id_of(u), []) as Array):
				l.append(z.transform * Things.box(q))
		if l.is_empty():
			l.append(z.transform * AABB(u.get("toward", u.get("mark", u["p"])), Vector3.ZERO).grow(0.12))
		_boxes[id] = l
	return _boxes[id]


# ------------------------------------------------------------------ what is outlined
func _record(z: Node3D, u: Dictionary) -> Dictionary:
	var kind := Things.kind_of(u)
	var id := hl_id(z, u)
	var shapes: Variant = u.get("shapes", null)
	if u.has("stands"):      # (a sack that has been eaten is not outlined: as many as there are now, and drawn anew when that changes)
		var n := _filled(u["place"], u["piece"], (u["stands"] as Array).size())
		if int(u.get("were", n)) != n:
			hl.call("forget", id)
		u["were"] = n
		shapes = _pieces.bind(z, u)
	elif shapes == null:
		var l: Array = u.get("lift", [0.0, 0.0, 0.0])      # (a pane that lies deep in its reveal: the line would run behind the jambs)
		shapes = func() -> Array: return Things.shapes(z, Things.id_of(u), Vector3(l[0], l[1], l[2]))
	return {"id": id, "kind": kind, "at": _out(box_of(z, u).get_center()), "name": str(u.get("name", u["prompt"])), "far": TAKE_M if kind == "take" else (VIEW_M if u.get("view", false) else 48.0), "shapes": shapes}


func _records(z: Node3D) -> Array:
	var by := {}                       # an outline's id -> what it is drawn as: what [E] would do now, or else what a hand does before what an eye does
	for u: Dictionary in (z.get("uses") as Array):
		if _gone(u):
			continue
		var id := hl_id(z, u)
		if not by.has(id) or is_same(best.get("u"), u) or (not is_same(best.get("u"), by[id]) and FIRST.find(Things.kind_of(u)) < FIRST.find(Things.kind_of(by[id]))):
			by[id] = u
	var out: Array = by.values().map(func(u: Dictionary) -> Dictionary: return _record(z, u))
	var cases := {}                    # (of a chest of drawers each drawer is a front, and from the side there is none to be seen: its case has a line too)
	for u: Dictionary in by.values():
		if u.has("part") and u.get("root") is Node3D and is_same((u.get("shapes", []) as Array)[0], u["part"]) and not cases.has(u["root"]):
			cases[u["root"]] = true
			var root: Node3D = u["root"]
			out.append({"id": "%s.%s" % [z.get("id"), str(u["id"]).get_slice(".", 0)], "kind": "store", "at": _out(box_of(z, u).get_center()), "name": "", "far": 48.0,
				"shapes": func() -> Array: return root.get_children().filter(func(c: Node) -> bool: return c is GeometryInstance3D)})
	return out


func _things(_c: Dictionary) -> Array:
	var out: Array = []
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			out.append_array(_records(zones[id]))
	return out


## whoever is near enough to be spoken to in a step or two: the same robe, posed as it is posed, or the dressed body itself
func _people(c: Dictionary) -> Array:
	var out: Array = []
	var folk: Node = host.get("folk")
	if folk == null:
		return out
	var st: Dictionary = folk.get("_st")
	for id: String in st:
		var s: Dictionary = st[id]
		var at: Vector3 = s["at"]
		if not bool(s.get("on", false)) or at.distance_to(c["viewer"]) > TALK_M:
			continue
		var sim: Node = host.get("sim")
		var cit: Dictionary = sim.call("_cit", id)
		var r := {"id": "folk/" + id, "kind": "talk", "at": at + Vector3(0, 1.2, 0), "name": str((sim.call("describe", cit) as Array)[0]), "far": TALK_M + 2.0}
		var fig: Variant = (sim.call("body_of", cit) as Dictionary).get("fig")
		if fig is Node3D:
			r["shapes"] = [fig]
		else:
			r["make"] = _figure.bind(cit)
			r["pose"] = _pose.bind(id)
		out.append(r)
	return out


func _figure(h: Node3D, ref: int, cit: Dictionary) -> Node3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = Folk.shape(str(cit["look"]), int(cit["i"]) % Folk.CUTS, 1, host.get("mats"))
	mm.instance_count = 1
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	h.call("dress", n, ref, "robe")
	return n


func _pose(n: Node3D, id: String) -> void:
	var s: Dictionary = ((host.get("folk") as Node).get("_st") as Dictionary).get(id, {})
	if s.is_empty():
		return
	var mm := (n as MultiMeshInstance3D).multimesh
	mm.set_instance_transform(0, Transform3D(Basis(Vector3.UP, float(s["yaw"])) * float(s["tall"]), s["at"]))
	mm.set_instance_custom_data(0, Color(s["walk"], fposmod(float(s["stride"]), TAU), s["bow"], s["pose"]))


# ------------------------------------------------------------------ looked at, and read
func tell(q: Dictionary) -> void:
	if q["kind"] == "read" and (q.has("pages") or q.has("page")):
		rd.call("read", {"title": q.get("title", q["name"]), "pages": q.get("pages", [q.get("page", "")]), "note": q.get("note", ""), "hand": q.get("hand", false)})
	else:
		rd.call("observe", str(q.get("title", q["name"])), str(q["text"]))


## a double click on what one carries: a letter is read, anything else is looked at
func look_at_own(id: String) -> bool:
	var q: Dictionary = (wares.get("ITEMS") as Dictionary).get(id, {})
	if q.has("read"):
		rd.call("read", (q["read"] as Dictionary).merged({"x": 0.32}))
	elif q.has("say"):
		rd.call("observe", str(q["n"]), str(q["say"]))
	else:
		return false
	_by = ""
	return true


# ------------------------------------------------------------------ taken, put down, opened
## what somebody's act puts into one's hand (a check for a cloak, a bun): false when there is no room for it
func receive(item: String, n := 1) -> bool:
	return int(inv.call("add", str(wares.get("PRE")) + item, n)) == 0


func has(item: String) -> bool:
	return inv != null and int(inv.call("count", str(wares.get("PRE")) + item)) > 0


## out of the bag onto a place in a zone (its own axes; `up`: what it lies on is not level), where it can be taken back
func leave(item: String, z: Node3D, at: Vector3, yaw: float, sub: String, up := Vector3.UP) -> bool:
	if not has(item):
		return false
	inv.call("remove", str(wares.get("PRE")) + item, 1)
	wares.call("lay", z, str(wares.get("PRE")) + item, 1, at, yaw, sub, up)
	return true


## (the act of a thing that lies here) into the bag, or it stays where it is
func take(z: Node3D, u: Dictionary) -> bool:
	var left := int(inv.call("add", u["item"], int(u["n"])))
	if left > 0:
		if left < int(u["n"]):
			u["n"] = left
		host.call("toast", "There is no room for it", "I have to put something down first.", 4.0)
		return false
	_sound("take", z.transform * (u["p"] as Vector3))
	(z.get("uses") as Array).erase(u)
	hl.call("forget", hl_id(z, u))
	_boxes.erase(hl_id(z, u))
	for n: Node3D in (u["shapes"] as Array):
		n.queue_free()
	host.call("toast", KItems.label(u["item"]).capitalize() if int(u["n"]) == 1 else "%s, %d" % [KItems.label(u["item"]).capitalize(), int(u["n"])], str(((wares.get("ITEMS") as Dictionary).get(u["item"], {}) as Dictionary).get("say", "")), 6.0)
	return true


## out of the bag onto the floor, an arm's length ahead: false when there is no floor to lay it on
func put_down(id: String, n: int) -> bool:
	if not bool(host.get("walk_mode")):
		return false
	var feet: Vector3 = host.call("eye_feet")
	var yaw: float = host.get("yaw")
	var ahead := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var space := (host as Node3D).get_world_3d().direct_space_state
	for d: float in [0.8, 0.6, 1.0, 0.45]:
		for side: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
			var to := feet + ahead.rotated(Vector3.UP, side) * d
			var over := PhysicsRayQueryParameters3D.create(_out(feet) + Vector3(0, 0.5, 0), _out(to) + Vector3(0, 0.5, 0))
			over.exclude = [(host.get("walker") as CollisionObject3D).get_rid()]
			if not space.intersect_ray(over).is_empty():
				continue
			var down := PhysicsRayQueryParameters3D.create(_out(to) + Vector3(0, 0.5, 0), _out(to) + Vector3(0, -0.5, 0))
			down.exclude = over.exclude
			var hit := space.intersect_ray(down)
			if hit.is_empty() or (hit["normal"] as Vector3).y < 0.9:
				continue
			var at := _in(hit["position"])
			var zid: String = host.call("zone_of" if host.has_method("zone_of") else "_zone_at", at + Vector3(0, 0.8, 0))
			if not (host.get("zones") as Dictionary).has(zid) or _crowded(at):
				continue
			var z: Node3D = (host.get("zones") as Dictionary)[zid]
			wares.call("lay", z, id, n, z.transform.affine_inverse() * at, yaw - z.transform.basis.get_euler().y)
			_sound("take", at, 0.5)
			return true
	return false


func _crowded(at: Vector3) -> bool:
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		if z.visible:
			for u: Dictionary in (z.get("uses") as Array):
				if u.has("item") and (z.transform * (u["p"] as Vector3)).distance_to(at) < 0.22:
					return true
	return false


## (the act of a chest, a drawer, a cupboard) opened, or shut if it is the one that is open
func open(z: Node3D, u: Dictionary) -> bool:
	if not _open.is_empty() and _open["id"] == u["id"]:
		bag.call("close_store")
		return true
	if u.has("comp"):
		wood.call("open_compartment", u["comp"])
		_sound("wood", z.transform * (u["p"] as Vector3))
	bag.call("open_store", {"id": u["id"], "inv": u["inv"], "label": str(u["name"]), "note": str(u.get("says", "")), "sealed": bool(u.get("sealed", false))})
	_open = {"id": u["id"], "at": z.transform * (u["p"] as Vector3), "floors": u.get("floors", [])}
	return true


## who bends over an open drawer in a dark hall gets used to it: a breath of light in it, as much in every room as its exposure lets one see,
## and gone when it is shut (--fx-off=sn_glim: some of these rooms are lamplit, and a drawer's floor in them is black)
func _look_in(dt: float) -> void:
	var fl: Array = _open.get("floors", [])
	if fl.is_empty() and _glim == null:
		return
	if _glim == null:
		if not KFxSwitch.on("sn_glim"):
			return
		_glim = OmniLight3D.new()
		_glim.shadow_enabled = false
		_glim.light_specular = 0.25
		_glim.light_color = Color(1.0, 0.93, 0.82)
		_glim.light_bake_mode = Light3D.BAKE_DISABLED
		_glim.light_energy = 0.0
		add_child(_glim)
	var want := 0.0
	if not fl.is_empty():
		var b: AABB = fl[0][1]
		for f: Array in fl:
			b = b.merge(f[1])
		var at := Vector3(b.get_center().x, b.position.y + 0.32, b.get_center().z) if fl.size() == 1 else Vector3(b.get_center().x, b.get_center().y + 0.25, b.end.z + 0.40)
		_glim.omni_range = 0.30 + 0.36 * maxf(b.size.x, b.size.z) if fl.size() == 1 else 1.0      # (no farther than the thing itself: the floor round it stays as dark as it was)
		_glim.global_position = (fl[0][0] as Node3D).global_transform * at
		var env: Environment = (host.get("sky") as Object).get("env") if host.get("sky") != null else null
		want = GLIM / maxf(env.tonemap_exposure if env != null else 1.0, 0.05)
	_glim.light_energy = move_toward(_glim.light_energy, want, dt * GLIM * 8.0)
	_glim.visible = _glim.light_energy > 0.0


func _shut() -> void:
	if _open.is_empty():
		return
	if str((wood.call("active_compartment") as Dictionary).get("id", "")) != "":
		_sound("wood", _open["at"], 0.6)
	wood.call("close_compartment")
	_open = {}


# ------------------------------------------------------------------ for a picture (a line of a batch)
## "hold": "all" | "goods" as if the key were down; "act": the id of one of the room's things, as if [E] had been pressed at it; "bag": true: open
func batch(j: Dictionary, zone: String) -> void:
	forced = str(j.get("hold", ""))
	rd.call("close")
	bag.call("close")
	rd.set("suppressed", not (j.has("act") or j.has("bag")))
	if j.has("act"):
		var z: Node3D = (host.get("zones") as Dictionary)[zone]
		for u: Dictionary in (z.get("uses") as Array):
			if Things.id_of(u) == str(j["act"]):
				acting = true
				(u["act"] as Callable).call({})
				acting = false
				break
	if j.has("bag"):
		bag.call("toggle", true)
