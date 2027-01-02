extends "res://sanctum/sn_touch.gd"
## WHAT A HAND CAN DO IN THE CITADEL (PLAN.md 9). The interface is the Sanctum's, the whole of it (sanctum/sn_touch.gd): [E] does the nearest thing one faces; [Alt] held outlines all
## there is to use, to read and to look at, [Ctrl] held what can be opened and taken; [I] is the bag. What the citadel brings to it: its words (cd_words.gd and its three neighbours), its
## things and its chests (cd_wares.gd), and what its builders have marked (z.thing), made here into something one can do. By its kind:
##   look, read   the Sanctum's notes
##   sit          one sits or lies down, looks where one likes, and gets up again
##   take         one at a time, as long as there are any; the next day there are as many again
##   use          the builder's act, if it has one, and what comes of it, told
##   open         a case without a lid of its own
##   talk         whoever one stands before and looks at (cd_talk.gd has what they say); they stop, and turn, and go on again
## and the long form, which fills itself in: of whatever place three things have been looked at, the sum is entered.

const CdWords := preload("res://citadel/cd_words.gd")
const CdShapes := preload("res://citadel/cd_shapes.gd")
const CdWares := preload("res://citadel/cd_wares.gd")
const CdText := preload("res://citadel/cd_wares_text.gd")
const CdTalk := preload("res://citadel/cd_talk.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Audio := preload("res://citadel/cd_audio.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
const TEA := "street.counter.4"        # where something can really be bought: by the brick, out of the sim's own shop
const SIT := 0.78                      # the eye over the seat
const LIE := 0.30                      # ... and over the pillow
const ENTERED_AT := 3                  # so many things looked at make a place that can be valued
const ON_A_PAGE := 5
const PEOPLE_M := 11.0                 # as far off as people are outlined
const CAT_M := 14.0                    # ... and the palace cats
const CAT_REACH := 2.45                # arm's reach to pet a cat
const CAT_LINES := [
	"Warm fur, and an engine in the ribs like a small clock. It leans its ear into my thumb and does not open an eye.",
	"It arches its back an inch to meet my hand, settles again, and goes on purring. Not entered on the long form.",
	"One ear turns, the chin comes up for a scratch under the jaw, and the tail gives a single tap against the stone.",
	"A steady purr under the palm, thirty breaths to the minute. Whatever else in this house is owed, this one owes nothing.",
	"It butts its brow once against my knuckles, tucks a paw over its nose, and lets me stay.",
	"Soft behind the ears and warm from the sun. It blinks slowly at my cuff and returns to its own business.",
]
const LOAD := {"dish": "hot dishes", "greens": "greens", "roots": "snow roots", "tea": "tea", "wood": "firewood", "grain": "grain"}      # as whoever carries it calls it
const OF_RANK := ["sultan", "vizier", "valide", "consort.first", "consort.second", "prince"]      # one does not ask them for their names

var talk := CdTalk.new()
var spoke := false                     # the act that is running has said something itself (the host's toast sets it)
var _said := {}                        # what is told once: zone/id
var _gone_today := {}                  # what has been taken: zone/id -> [the day, how many]
var _rides: Array = []                 # what moves about, and is offered where it is now: [zone, use]
var _seat := ""                        # the outline of what one is sitting on
var _tea := {}                         # the clerk of the counter for tea
var _spoken := {}                      # who has been spoken to, and when
var _shop: Control = null              # its window, and where it is
var _shop_at := Vector3.INF
var _purrs: Array = []                 # active 3D =^_^= purr floaters: [{node, label, motes, head, age, dur}]
static var _purr_wav: AudioStreamWAV = null


func _init() -> void:
	words = CdWords
	wares = CdWares


# ------------------------------------------------------------------ before the zones are finished
static func dress(z: Node3D) -> void:
	var id := str(z.get("id"))
	var things: Array = z.get("things")
	_number(things)
	CdWords.here[id] = things
	var own: Array = (z.get("uses") as Array).duplicate()
	furnish(z, CdWords, CdWares)
	for u: Dictionary in own:
		if u.has("text"):
			_then(z, u)
	var kept: Array = []               # (what one of our own chests stands for has its words from there)
	for h: Dictionary in (CdText.HOLDS.get(id, []) as Array):
		if h.has("words"):
			kept.append(h["words"])
	for t: Dictionary in things:
		var e := CdWords.entry(id, str(t["id"]))
		if e.is_empty():
			continue
		match str(t["kind"]):
			"sit": _seat_here(z, t, e)
			"take": _lies_here(z, t, e)
			"use": _works(z, t, e)
			"open":
				if not str(t["id"]).trim_prefix(id + ".") in kept:
					_case(z, t, e)
	for q: Dictionary in (CdText.BRING.get(id, []) as Array):
		var o := {"kind": q.get("kind", "use"), "id": q["id"], "name": q["name"], "sub": str(q.get("sub", "")), "reach": float(q.get("reach", 2.2)), "first": true,
			"until": func() -> bool: return not bool(_touch(z).call("may", q))}
		o.merge(CdShapes.of(id, str(q["id"])))
		z.call("use", Vector3(q["p"][0], q["p"][1], q["p"][2]), str(q["say"]), func(_c: Variant = null) -> bool: return bool(_touch(z).call("bring", z, q)), o)
	for t: Dictionary in things:       # (its place is given in the axes of what it rides on)
		if t.has("rides"):
			for u: Dictionary in (z.get("uses") as Array):
				if str(u.get("id", "")) == str(t["id"]):
					u["rides"] = t["rides"]
					u["own"] = t["p"]
	for u: Dictionary in (z.get("uses") as Array):      # (the tables have them as they stand in a sentence; over a window and beside an outline they begin one)
		if u.has("name"):
			u["name"] = _first(str(u["name"]))


## several things with one name each get their number: they are outlined one by one
static func _number(l: Array) -> void:
	var n := {}
	for t: Dictionary in l:
		n[t["id"]] = int(n.get(t["id"], 0)) + 1
	var i := {}
	for t: Dictionary in l:
		var q := str(t["id"])
		if int(n[q]) > 1:
			i[q] = int(i.get(q, 0)) + 1
			t["id"] = "%s.%d" % [q, i[q]]


static func _options(z: Node3D, t: Dictionary, e: Array, kind: String, sub: String) -> Dictionary:
	var o := {"kind": kind, "id": t["id"], "name": e[0], "sub": sub, "reach": float(t.get("reach", 2.4))}
	o.merge(CdShapes.of(str(z.get("id")), str(t["id"])), true)
	o.merge(CdWords._placed(CdWords.more(e)), true)
	return o


static func _touch(z: Node3D) -> Node:
	return (z.get("host") as Node).get("touch")


## a builder's own act, and then what the visitor makes of it: the first time, and only if the act has not said something itself
static func _then(z: Node3D, u: Dictionary) -> void:
	var did: Callable = u["act"]
	var q := {"zone": str(z.get("id")), "id": str(u.get("id", u["prompt"])), "name": u["name"], "text": u["text"], "dark": u.get("dark", "")}
	u["act"] = func(c: Variant = null) -> Variant:
		var t := _touch(z)
		t.set("spoke", false)
		var r: Variant = did.call(c)
		if not bool(t.get("spoke")):
			t.call("say", q, true)
		return r


static func _seat_here(z: Node3D, t: Dictionary, e: Array) -> void:
	var id := str(t["id"])
	var o := _options(z, t, e, "use", e[0])
	o["text"] = e[1]
	z.call("use", t["p"], str(e[2]), func(_c: Variant = null) -> bool: return bool(_touch(z).call("sit", z, id)), o)


static func _lies_here(z: Node3D, t: Dictionary, e: Array) -> void:
	var id := str(t["id"])
	var o := _options(z, t, e, "take", "")
	o["what"] = CdWares.PRE + str(e[1]).replace(" ", "_")
	o["of"] = int(e[2])
	o["text"] = e[3] if e.size() > 3 and e[3] is String else ""
	o["until"] = func() -> bool: return int(_touch(z).call("left", z, id)) <= 0
	if t.has("nodes"):      # (drawn by itself: what one takes is gone from there until the next day)
		o["shapes"] = t["nodes"]
	z.call("use", t["p"], "Take " + str(e[0]), func(_c: Variant = null) -> bool: return bool(_touch(z).call("pick", z, id)), o)


static func _works(z: Node3D, t: Dictionary, e: Array) -> void:
	var act: Variant = t.get("act")
	if e.size() < 3 or str(e[1]) == "":
		return
	for u: Dictionary in (z.get("uses") as Array):      # (the builder's own act is offered already, under its own prompt)
		if str(u["prompt"]) == str(act) or str(u.get("id", "")) == str(t["id"]):
			return
	var does: Callable = act if act is Callable else Callable()
	var q := {"zone": str(z.get("id")), "id": str(t["id"]), "name": e[0], "text": e[2], "dark": CdWords.more(e).get("dark", "")}
	var noise: Array = []      # (what it sounds like: cd_audio.gd)
	for n: String in [str(t["id"]).trim_prefix(str(z.get("id")) + "."), str(t["id"])]:
		noise = Audio.HAND.get("%s/%s" % [z.get("id"), n], noise)
	z.call("use", t["p"], str(e[1]), func(_c: Variant = null) -> bool:
		var h := _touch(z)
		h.set("spoke", false)
		if not noise.is_empty():
			h.call("_sound", noise[0], z.to_global(t["p"]), noise[1])
		if does.is_valid():
			if does.get_argument_count() > 0:
				does.call({})
			else:
				does.call()
		if not bool(h.get("spoke")):
			h.call("say", q, does.is_valid())
		return true, _options(z, t, e, "use", e[0]))


static func _case(z: Node3D, t: Dictionary, e: Array) -> void:
	var id := str(t["id"])
	var o := _options(z, t, e, "store", "")
	o.merge({"says": e[1], "with": e[2], "places": 8, "sealed": false})
	z.call("use", t["p"], "Look through " + str(e[0]), func(_c: Variant = null) -> bool: return _touch(z).call("open", z, _of(z, id)), o)


static func _of(z: Node3D, id: String) -> Dictionary:
	for u: Dictionary in (z.get("uses") as Array):
		if str(u.get("id", "")) == id:
			return u
	return {}


func setup(p_host: Node) -> void:
	var back: Node = p_host.get("sim")      # (in the open world one can come back: then one's bag is as one left it, and nobody hands out a second long form)
	var none: Array = [] if back == null else (CdWares.BROUGHT as Array).filter(func(id: String) -> bool: return int((back.call("get_player_inv") as RefCounted).call("count", id)) == 0)
	super(p_host)
	for id: String in none:
		inv.call("remove", id, 1)
	hl.set("gain", func() -> float: return 1.0 / maxf((host.get("env") as Environment).tonemap_exposure, 0.01))      # (by what the eye sees with, which in the open world is not always the sky's)
	for b: String in ["m", "f", "s"]:      # (men, women and the Sultan move by a picture of their own)
		hl.call("family", "folk_" + b, load("res://citadel/shaders/cd_hl_fill.gdshader"), load("res://citadel/shaders/cd_hl_line.gdshader"))
	hl.call("add", "cats", _cats)
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		for u: Dictionary in (z.get("uses") as Array):
			if u.has("rides"):
				_rides.append([z, u])


static func forget_statics() -> void:
	_purr_wav = null
	Cats.forget()
	CdWords.here.clear()
	CdWares._mats = null
	Goods._mats = null
	_known.erase(CdWares)
	KItemThumbs.forget()


func _exit_tree() -> void:      # (what a script keeps would outlive the scene, and at the end the renderer)
	for q: Dictionary in _purrs:
		if is_instance_valid(q.get("node")):
			(q["node"] as Node).free()
	_purrs.clear()
	forget_statics()


# ------------------------------------------------------------------ said
func _dark() -> bool:
	return float((host.get("daylight") as Dictionary).get("dark", 0.0)) > 0.5


func _words_of(q: Dictionary) -> String:
	return str(q["dark"]) if _dark() and str(q.get("dark", "")) != "" else str(q["text"])


## what a note says now: at night, and after something has happened, it may be another
func _as_it_is(q: Dictionary) -> Dictionary:
	var n: Array = q.get("then", [])
	if not n.is_empty() and has_flag(n[0]):
		q = q.duplicate()
		q.erase("dark")
		if n[1] is Array:
			q["pages"] = n[1]
			q["note"] = str(n[2]) if n.size() > 2 else ""
		else:
			q["text"] = n[1]
			if n.size() > 2:
				q["dark"] = n[2]
	return q.merged({"text": _words_of(q)} if q.has("text") else {}, true).merged({"title": _first(str(q["name"]))})


func has_flag(f: String) -> bool:
	return bool(host.call("has", f))


## once: only the first time (what one has set going speaks for itself after that)
func say(q: Dictionary, once := false) -> void:
	var k := "%s/%s" % [q["zone"], q["id"]]
	if once and _said.has(k):
		return
	_said[k] = true
	host.call("toast", _first(str(q["name"])), _words_of(_as_it_is(q)))
	_value(q["zone"], q["id"])


func tell(q: Dictionary) -> void:
	super(_as_it_is(q))
	if q.has("sets"):
		host.call("set_flag", q["sets"])
	_value(str(q.get("zone", "")), str(q["id"]))


# ------------------------------------------------------------------ brought here from somewhere else, or taken away for good (cd_wares_text.gd BRING)
func may(q: Dictionary) -> bool:
	var f: Dictionary = host.get("flags")
	return not (has_flag(q["sets"]) or q.has("after") and not has_flag(q["after"]) or q.has("needs") and not has(q["needs"]) or (f.get("form", []) as Array).size() < int(q.get("form", 0)))


const TENS := ["", "", "twenty", "thirty", "forty"]
const ONES := ["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
static func spelt(n: int) -> String:
	return ONES[n] if n < 20 else TENS[n / 10] + ("-" + ONES[n % 10] if n % 10 > 0 else "")


func bring(_z: Node3D, q: Dictionary) -> bool:
	if q.has("gives") and not bool(host.call("give", q["gives"])):
		host.call("toast", "There is no room for it", "I have to put something down first.", 4.0)
		return false
	if q.has("needs") and not bool(host.call("hand_over", q["needs"])):
		return false
	host.call("set_flag", q["sets"])
	var text: String = q["text"]
	if q.has("without") and not has(q["without"][0]):
		text = q["without"][1]
	if text.contains("%s"):
		text = text % (_first(spelt(((host.get("flags") as Dictionary).get("form", []) as Array).size())) + " figures")
	host.call("toast", _first(str(q["name"])), text)
	return true


# ------------------------------------------------------------------ sat on
## (the act of a seat) down, or up again. What one thinks there is thought the first time
func sit(z: Node3D, id: String) -> bool:
	if bool(host.call("seated")):
		host.call("rise")
		return true
	var u := _of(z, id)
	var p := z.transform * (u["p"] as Vector3)
	var y := p.y - 0.05
	var q := PhysicsRayQueryParameters3D.create(_out(p) + Vector3(0, 0.2, 0), _out(p) + Vector3(0, -0.6, 0))      # (from just over the seat: a chair may be one box to the feet, back and all)
	if host.get("walker") is CollisionObject3D:
		q.exclude = [(host.get("walker") as CollisionObject3D).get_rid()]
	var hit := (host as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and absf(_in(hit["position"]).y - p.y) < 0.42:
		y = _in(hit["position"]).y
	var lie := str(u["prompt"]) == "Lie down"
	var eye := Vector3(p.x, y + (LIE if lie else SIT), p.z)
	var back := (host.call("eye_feet") as Vector3) - eye
	back.y = 0.0
	var at := eye + back.normalized() * 4.0 + Vector3(0, 6.5 if lie else -0.3, 0)
	if u.has("to"):
		at = z.transform * Vector3(u["to"][0], u["to"][1], u["to"][2])
	host.call("sit", eye, at)
	_seat = hl_id(z, u)
	say({"zone": str(z.get("id")), "id": id, "name": u["name"], "text": u["text"], "dark": u.get("dark", "")}, true)
	return true


func _still_seated() -> bool:
	return bool(host.call("seated")) and not _over() and (best.is_empty() or str(best.get("hl", "")) == _seat)


# ------------------------------------------------------------------ taken from where it always lies
func left(z: Node3D, id: String) -> int:
	var u := _of(z, id)
	var g: Array = _gone_today.get("%s/%s" % [z.get("id"), id], [-1.0, 0])
	return int(u.get("of", 0)) - (int(g[1]) if float(g[0]) == float(host.get("sim_day")) else 0)


## single things that lie there by themselves: as many of them as are left today
func _as_left(z: Node3D) -> void:
	for u: Dictionary in (z.get("uses") as Array):
		if u.has("of") and u.has("shapes"):
			for j in (u["shapes"] as Array).size():
				((u["shapes"] as Array)[j] as Node3D).visible = j >= int(u["of"]) - left(z, str(u["id"]))


func entered(id: String) -> void:
	super(id)
	var z: Node3D = (host.get("zones") as Dictionary).get(id)
	if z != null:
		_as_left(z)


func pick(z: Node3D, id: String) -> bool:
	var u := _of(z, id)
	if int(inv.call("add", u["what"], 1)) > 0:
		host.call("toast", "There is no room for it", "I have to put something down first.", 4.0)
		return false
	_sound("take", z.transform * (u["p"] as Vector3))
	_gone_today["%s/%s" % [z.get("id"), id]] = [float(host.get("sim_day")), int(u["of"]) - left(z, id) + 1]
	_as_left(z)
	var k := "%s/%s" % [z.get("id"), id]
	if str(u["text"]) != "" and not _said.has(k):
		say({"zone": str(z.get("id")), "id": id, "name": KItems.label(u["what"]), "text": u["text"]}, true)
	else:
		var n := int(inv.call("count", u["what"]))
		host.call("toast", _first(KItems.label(u["what"])), str(((CdWares.ITEMS as Dictionary)[u["what"]] as Dictionary).get("say", "")) if n == 1 else "That makes %d." % n, 4.0)
	return true


# ------------------------------------------------------------------ the long form
func _value(zone: String, id: String) -> void:
	var f: Dictionary = host.get("flags")
	var seen: Dictionary = (f.get_or_add("looked", {}) as Dictionary).get_or_add(zone, {})
	seen[id] = true
	var got: Array = f.get_or_add("form", [])
	if seen.size() < ENTERED_AT or zone in got or not CdText.FORM.has(zone) or not has("long_form"):
		return
	got.append(zone)
	var hud: Variant = host.get("hud")
	if hud != null:                    # (beside what one is reading, and not in its place)
		(hud as Node).call("show_toast", str(CdText.FORM[zone][0]), "Entered on the long form.", 4.0)


## what stands on it by now
static func form(got: Array, lamp: bool) -> Dictionary:
	var pages: Array = [CdText.FORM_HEAD]
	var rows: Array = got.map(func(id: String) -> String:
		var q: Array = CdText.FORM[id]
		return "%s\n%s%s" % [q[0], q[1], ".   " + str(q[2]) if str(q[2]) != "" else ""])
	for j in range(0, rows.size(), ON_A_PAGE):
		pages.append("\n\n".join(PackedStringArray(rows.slice(j, j + ON_A_PAGE))))
	if got.size() == CdText.FORM.size():
		pages.append("Total:\nto be added up by somebody else.")
	if lamp:
		pages.append(CdText.FORM_LAMP)
	return {"title": "The Long Form", "pages": pages, "note": CdText.FORM_LAST if lamp else CdText.FORM_NOTE, "hand": true}


func look_at_own(id: String) -> bool:
	if id != CdWares.PRE + "long_form":
		var q: Dictionary = (CdWares.ITEMS as Dictionary).get(id, {})
		if q.has("read") or not q.has("say"):
			return super(id)
		rd.call("observe", _first(str(q["n"])), str(q["say"]))
		_by = ""
		return true
	var f: Dictionary = host.get("flags")
	rd.call("read", form(f.get("form", []), bool(f.get("lamp:home", false))).merged({"x": 0.32}))
	_by = ""
	return true


# ------------------------------------------------------------------ each frame, and the key
func step(dt: float, ctx: Dictionary, walking: bool, hud: CanvasLayer) -> void:
	for q: Array in _rides:
		var u: Dictionary = q[1]
		u["p"] = ((u["rides"] as Node3D).transform * (u["own"] as Vector3))
		_boxes.erase(hl_id(q[0], u))
	super(dt, ctx, walking, hud)
	_step_purrs(dt)
	if trading() and ((ctx["viewer"] as Vector3).distance_to(_shop_at) > LEAVE_M or teaman().is_empty()):
		_shop.call("close")
	if _still_seated():
		hud.call("set_prompt", "Stand up", "", KInput.glyph("k_interact"))


## what one has come to do with what one has brought goes before what there is to do there every day
func offers(c: Dictionary) -> Array:
	var out := super(c).filter(func(q: Dictionary) -> bool: return str(q["kind"]) != "talk")      # (there a person is spoken to only where there is nothing else)
	for q: Dictionary in out:
		var u: Dictionary = q.get("u", {})
		if u.get("first", false):
			q["score"] = float(q["score"]) - 1.5
		if str(u.get("id", "")) == TEA and ((host.get("flags") as Dictionary).get("looked", {}) as Dictionary).get("street", {}).has(TEA) and not teaman().is_empty():
			q.merge({"kind": "use", "prompt": "Buy tea", "sub": "By the brick", "act": func(_c: Variant = null) -> bool: return trade(c["viewer"])}, true)
	var folk: Node = host.get("folk")
	if folk != null:
		var eye: Vector3 = c.get("eye", (host.get("cam") as Node3D).global_position)
		var who: Dictionary = folk.call("facing", eye, c["ray_dir"])
		if not who.is_empty():
			var at: Vector3 = folk.call("head", int(who["i"]))
			if _sees(eye, at, 0.8):
				var off: float = folk.get("off")
				var near := 0.35 + 0.25 * at.distance_to(eye) + 0.7 * off - 1.3 * clampf(1.0 - off / 0.10, 0.0, 1.0)
				var hl := {"hl": "folk/" + str(who["id"])}
				# (first a word, and then business)
				if str(who["id"]) == str(teaman().get("id", "")) and Time.get_ticks_msec() - int(_spoken.get(str(who["id"]), -100000)) < 90000:
					out.append(KInteract.cand("use", near, "Buy tea", "By the brick", func(_c: Variant = null) -> bool: return trade(c["viewer"]), hl))
				else:
					out.append(KInteract.cand("talk", near, "Speak", _first(called(who)), func(_c: Variant = null) -> bool:
						speak(who)
						return true, hl))
	_offer_cats(c, out)
	return out


# ------------------------------------------------------------------ the counter for tea
## who sells there, as long as somebody stands behind it
func teaman() -> Dictionary:
	var sim: Node = host.get("sim")
	if sim == null:
		return {}
	if _tea.is_empty():
		_tea = sim.call("who_is", "counter", 0)
	return _tea if str(_tea["place"]) == "street.counters" and str(_tea["act"]) == "WORK" and float(sim.get("clock_min")) >= float(_tea["t1"]) else {}


## the sim's shop, till and shelves, and one's own bag. (Coins one has picked up are the Treasury's: they go into the purse, and its books say so)
func trade(from: Vector3) -> bool:
	var sim: Node = host.get("sim")
	var km: RefCounted = sim.get("kmoney")
	var coins := int(inv.call("count", CdWares.PRE + "qud"))
	if coins > 0 and bool(sim.call("coins_found", coins)):
		inv.call("remove", CdWares.PRE + "qud", coins)
	if _shop == null:
		var layer := CanvasLayer.new()
		layer.layer = 20
		add_child(layer)
		_shop = TradeWindow.new()
		layer.add_child(_shop)
		_shop.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			sim.call("book_player_trade", kind, good, n)
			_sound("take"))
	var shop: Dictionary = sim.call("shop_record")
	shop["keeper"] = str(teaman().get("person_name", ""))
	_shop.call("bind", km, shop, inv, "player")
	var vp := get_viewport().get_visible_rect().size
	_shop.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 470.0) * 0.5))
	_shop_at = from
	return true


func trading() -> bool:
	return _shop != null and _shop.visible


func _input(ev: InputEvent) -> void:
	if trading() and ev.is_action_pressed("k_cancel"):
		_shop.call("close")
		get_viewport().set_input_as_handled()
		return
	super(ev)


# ------------------------------------------------------------------ people
## "of the palace guard" stands in a list; before somebody's face it is one of them
static func called(c: Dictionary) -> String:
	var s := str(c["says"])
	if s.begins_with("of ") or s.begins_with("who "):
		s = "one " + s
	elif s.begins_with("about "):
		s = "somebody here " + s
	return s


## how things stand with them, as cd_talk.gd asks for it
func facts(c: Dictionary) -> Dictionary:
	var sim: Node = host.get("sim")
	var t: float = sim.get("clock_min")
	var way: bool = str((sim.call("figure", c) as Dictionary)["kind"]) == "way"
	var steps: bool = str(c["place"]) == "town" and not (sim.call("on_the_steps", c) as Dictionary).is_empty()
	var name := str(((c["week"] as Array)[int(c["wk"])] as Array)[5])
	var job: Dictionary = c.get("job", {})
	return {"place": "steps" if steps else "" if way else str(c["place"]), "act": str(c["act"]), "way": way, "carry": str(LOAD.get(job.get("g", ""), "")) if way and str(c["act"]) == "DELIVER" else "",
		"day": posmod(int(floorf(t / 1440.0)), 7), "hour": fposmod(t / 60.0, 24.0), "affairs": [name] if name != "" else [], "flags": host.get("flags")}


## the room they are going to, as it is spoken of; "" where there is nothing to be said of it
var _rooms := {}
func bound(c: Dictionary) -> String:
	if str(c["place"]) in ["bed", ""] or not c.has("goal"):
		return ""
	if str(c["place"]) == "town":
		return "" if not ((host.get("sim") as Node).call("on_the_steps", c) as Dictionary).is_empty() else "the town"
	if _rooms.is_empty():
		for r: Dictionary in Plan.rooms():
			_rooms[str(r["id"])] = str(r["name"])
	var sim: Node = host.get("sim")
	var nm := str(_rooms.get(str((sim.get("rooms") as Array)[(sim.get("node_room") as PackedInt32Array)[int(c["goal"])]]), ""))
	return nm if nm.begins_with("the ") or nm in ["Counting Street", "Smoke Lane"] else ""


## [E] before somebody: they stand still for a moment, and turn, and say something
func speak(c: Dictionary) -> void:
	_spoken[str(c["id"])] = Time.get_ticks_msec()
	(host.get("sim") as Node).call("pause", c, 2.5)
	(((host.get("folk") as Node).get("turned")) as Dictionary)[int(c["i"])] = [host.call("eye_feet"), Time.get_ticks_msec() + 7000]
	var who := called(c)
	if not str(c["line"]) in OF_RANK and str(c.get("person_name", "")) != "":
		who = "%s, %s" % [c["person_name"], who]
	rd.call("observe", _first(who), str(talk.call("say", c, facts(c), bound(c))))


## (a picture for which somebody is to speak: act "talk.<who>", as "talk.vizier.0"; or "trade": the shop's window open)
func batch(j: Dictionary, zone: String) -> void:
	super(j, zone)
	if trading():
		_shop.call("close")
	if str(j.get("act", "")) == "trade":
		trade(host.call("eye_feet"))
	if str(j.get("act", "")).begins_with("talk."):
		for c: Dictionary in (host.get("sim") as Node).get("everybody"):
			if str(c["id"]) == "cd." + str(j["act"]).trim_prefix("talk."):
				speak(c)
	if str(j.get("act", "")) == "pet_cat":
		var cam_node: Node3D = host.get("cam")
		var from_pos: Vector3 = _in(cam_node.global_position) if cam_node != null else (host.call("eye_feet") as Vector3)
		var best_cat := _nearest_cat(from_pos, 6.0)
		if not best_cat.is_empty():
			pet_cat(best_cat[0], best_cat[1])
			_step_purrs(0.28)


var _made := {}
## whoever is near enough to be spoken to in a few steps
func _people(c: Dictionary) -> Array:
	var out: Array = []
	var folk: Node = host.get("folk")
	if folk == null:
		return out
	var all: Array = (host.get("sim") as Node).get("everybody")
	for i in (folk.get("who") as Array).size():
		var d: Dictionary = folk.get("who")[i]
		if not bool(d["seen"]) or str(d["move"]) in ["", "sleep"]:
			continue
		var at: Vector3 = folk.call("head", i)
		if at.distance_to(c["viewer"]) < PEOPLE_M:
			out.append({"id": "folk/" + str(all[i]["id"]), "kind": "talk", "at": _out(at - Vector3(0, 0.3, 0)), "name": _first(called(all[i])), "far": PEOPLE_M + 2.0, "make": _double.bind(i), "pose": _follow.bind(i)})
	return out


## the same figure once more, for its outline
func _double(h: Node3D, ref: int, i: int) -> Node3D:
	var folk: Node = host.get("folk")
	var b := str(((folk.get("who")[i] as Dictionary)["look"] as Dictionary)["b"])
	var own: ShaderMaterial = folk.call("material", b)
	var n := Node3D.new()
	for q: String in ["body", "head", "hold"]:
		var g := MeshInstance3D.new()
		g.name = q
		n.add_child(g)
		h.call("dress", g, ref, "folk_" + b)
		var m: Material = g.material_override
		if not _made.has(m):
			_made[m] = true
			for p: ShaderMaterial in [m, g.material_overlay, g.material_overlay.next_pass]:
				p.set_shader_parameter("moves", own.get_shader_parameter("moves"))
				p.set_shader_parameter("bind", own.get_shader_parameter("bind"))
	_follow(n, i)
	return n


func _follow(n: Node3D, i: int) -> void:
	var d: Dictionary = (host.get("folk") as Node).get("who")[i]
	n.transform = (d["node"] as Node3D).global_transform
	for q: String in ["body", "head", "hold"]:
		var g: MeshInstance3D = n.get_node(q)
		var o: MeshInstance3D = d[q]
		if g.mesh != o.mesh:
			g.mesh = o.mesh
		g.visible = o.mesh != null
		if o.mesh != null:
			g.set_instance_shader_parameter("now", o.get_instance_shader_parameter("now"))


func use() -> bool:
	if _still_seated():
		host.call("rise")
		return true
	return super()


# ------------------------------------------------------------------ the palace cats (=^_^=)
func _offer_cats(c: Dictionary, out: Array) -> void:
	var v: Vector3 = c["viewer"]
	var eye: Vector3 = c.get("eye", (host.get("cam") as Node3D).global_position)
	var ray: Vector3 = c["ray_dir"]
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		if not z.visible or not z.has_meta("cats"):
			continue
		for cat_rec: Dictionary in (z.get_meta("cats") as Array):
			var p: Vector3 = z.transform * (cat_rec["p"] as Vector3)
			if absf(p.y - v.y) > 2.6:
				continue
			var f := KInteract.facing(c, p)
			var b: AABB = z.transform * (cat_rec["box"] as AABB)
			var off := _off(eye, ray, b)
			if off < 0.14:
				f.y = cos(off)
			if f.x > CAT_REACH or (f.y < 0.08 and f.x > 1.15) or not _sees(eye, p, 0.55):
				continue
			var gaze := clampf(1.0 - off / 0.14, 0.0, 1.0)
			var sc := KInteract.score(f.x, f.y, 1.15, -0.18) + 0.65 * off - 1.45 * gaze
			var zr := z
			var cr := cat_rec
			out.append(KInteract.cand("use", sc, "Pet the cat", str(cat_rec["sub"]), func(_c: Variant = null) -> bool:
				return pet_cat(zr, cr), {"hl": str(cat_rec["id"]), "cat": cat_rec}))


func _cats(c: Dictionary) -> Array:
	var out: Array = []
	var v: Vector3 = c["viewer"]
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		if not z.visible or not z.has_meta("cats"):
			continue
		for cat_rec: Dictionary in (z.get_meta("cats") as Array):
			var p: Vector3 = z.transform * (cat_rec["p"] as Vector3)
			if p.distance_to(v) > CAT_M:
				continue
			var mesh: ArrayMesh = cat_rec.get("mesh")
			var rec := {
				"id": str(cat_rec["id"]),
				"kind": "use",
				"at": _out(p),
				"name": str(cat_rec["sub"]),
				"far": CAT_M + 2.0,
			}
			if mesh != null:
				rec["make"] = _cat_ghost.bind(mesh)
				rec["pose"] = _cat_pose.bind(z, cat_rec["xf"])
			out.append(rec)
	return out


func _cat_ghost(h: Node3D, ref: int, mesh: ArrayMesh) -> Node3D:
	var g := MeshInstance3D.new()
	g.mesh = mesh
	h.call("dress", g, ref, "", 0.48)
	return g


func _cat_pose(n: Node3D, z: Node3D, local_xf: Transform3D) -> void:
	if is_instance_valid(z):
		n.global_transform = z.global_transform * local_xf


func _nearest_cat(feet: Vector3, max_d: float) -> Array:
	var best_d := max_d
	var found: Array = []
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var z: Node3D = zones[id]
		if not z.visible or not z.has_meta("cats"):
			continue
		for cat_rec: Dictionary in (z.get_meta("cats") as Array):
			var p: Vector3 = z.transform * (cat_rec["p"] as Vector3)
			var d := p.distance_to(feet)
			if d < best_d:
				best_d = d
				found = [z, cat_rec]
	return found


func pet_cat(z: Node3D, cat_rec: Dictionary) -> bool:
	var flags: Dictionary = host.get("flags")
	var count := int(flags.get("cats_petted", 0)) + 1
	flags["cats_petted"] = count
	var seen_cats: Dictionary = flags.get_or_add("cats_petted_ids", {})
	var cid := str(cat_rec["id"])
	seen_cats[cid] = int(seen_cats.get(cid, 0)) + 1
	var line_idx := posmod(hash(cid) + int(seen_cats[cid]) - 1, CAT_LINES.size())
	var line: String = CAT_LINES[line_idx]
	spoke = true
	var hud: Variant = host.get("hud")
	if hud != null:
		(hud as Node).call("show_toast", "The cat purrs  =^_^=", line, 4.5)
	_spawn_purr_fx(z, cat_rec)
	_play_purr_sound(z, cat_rec)
	return true


func _spawn_purr_fx(z: Node3D, cat_rec: Dictionary) -> void:
	if not is_instance_valid(z):
		return
	var cid := str(cat_rec["id"])
	for i in range(_purrs.size() - 1, -1, -1):
		var old: Dictionary = _purrs[i]
		if str(old.get("id", "")) == cid:
			if is_instance_valid(old.get("node")):
				(old["node"] as Node).queue_free()
			_purrs.remove_at(i)
	var holder := Node3D.new()
	holder.name = "CatPurrFx"
	var head: Vector3 = cat_rec["head"]
	holder.position = head + Vector3(0.0, 0.04, 0.0)
	z.add_child(holder)
	var lbl := Label3D.new()
	lbl.text = "=^_^="
	lbl.font_size = 44
	lbl.outline_size = 10
	lbl.pixel_size = 0.0028
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.modulate = Color(1.0, 0.91, 0.64, 0.98)
	lbl.outline_modulate = Color(0.16, 0.10, 0.05, 0.92)
	lbl.shaded = false
	lbl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lbl.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	holder.add_child(lbl)
	var motes: Array = []
	for j in 3:
		var m := Label3D.new()
		m.text = "~"
		m.font_size = 30
		m.outline_size = 6
		m.pixel_size = 0.0022
		m.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		m.modulate = Color(1.0, 0.84, 0.48, 0.85)
		m.outline_modulate = Color(0.16, 0.10, 0.05, 0.75)
		m.shaded = false
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		var ang := -0.65 + 0.65 * j
		m.position = Vector3(sin(ang) * 0.13, -0.04 + 0.03 * (j % 2), cos(ang) * 0.05)
		holder.add_child(m)
		motes.append([m, m.position, 1.4 + 0.35 * j])
	_purrs.append({
		"id": cid,
		"node": holder,
		"label": lbl,
		"motes": motes,
		"base": head + Vector3(0.0, 0.04, 0.0),
		"age": 0.0,
		"dur": 1.85,
	})


func _step_purrs(dt: float) -> void:
	if _purrs.is_empty():
		return
	for i in range(_purrs.size() - 1, -1, -1):
		var q: Dictionary = _purrs[i]
		var holder: Node3D = q.get("node")
		if not is_instance_valid(holder):
			_purrs.remove_at(i)
			continue
		var age := float(q["age"]) + dt
		var dur := float(q["dur"])
		if age >= dur:
			holder.queue_free()
			_purrs.remove_at(i)
			continue
		q["age"] = age
		var t := clampf(age / dur, 0.0, 1.0)
		var fade := smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(0.62, 1.0, t))
		var base: Vector3 = q["base"]
		holder.position = base + Vector3(0.02 * sin(age * 4.2), 0.13 * (1.0 - pow(1.0 - t, 2.0)), 0.0)
		var lbl: Label3D = q["label"]
		lbl.modulate.a = 0.98 * fade
		lbl.outline_modulate.a = 0.92 * fade
		for entry: Array in (q["motes"] as Array):
			var m: Label3D = entry[0]
			var p0: Vector3 = entry[1]
			var spd: float = entry[2]
			m.position = p0 + Vector3(0.03 * sin(age * 5.0 + spd), 0.14 * t * spd * 0.6, 0.0)
			m.modulate.a = 0.85 * fade
			m.outline_modulate.a = 0.75 * fade


static func _ensure_purr_wav() -> AudioStreamWAV:
	if _purr_wav != null:
		return _purr_wav
	var rate := 22050
	var dur := 1.55
	var samples := int(rate * dur)
	var pcm := PackedByteArray()
	pcm.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2605
	var lp := 0.0
	for i in samples:
		var t := float(i) / float(rate)
		var env := smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(dur - 0.32, dur, t))
		var breath := 0.68 + 0.32 * sin(TAU * 0.72 * t)
		var pulse := pow(0.5 + 0.5 * sin(TAU * 25.5 * t + 0.35 * sin(TAU * 1.4 * t)), 1.7)
		var tone := 0.56 * sin(TAU * 25.5 * t) + 0.28 * sin(TAU * 51.0 * t + 0.4) + 0.14 * sin(TAU * 76.5 * t + 0.9)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.055)
		var sig := env * breath * (0.48 * tone * (0.45 + 0.55 * pulse) + 0.32 * lp * pulse)
		var s16 := clampi(int(sig * 15500.0), -32767, 32767)
		pcm.encode_s16(i * 2, s16)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = pcm
	_purr_wav = wav
	return wav


func _play_purr_sound(z: Node3D, cat_rec: Dictionary) -> void:
	if DisplayServer.get_name() == "headless" or AudioServer.get_driver_name() == "Dummy" or not KFxSwitch.on("cd_sound"):
		return
	if not is_instance_valid(z):
		return
	var pl := AudioStreamPlayer3D.new()
	pl.stream = _ensure_purr_wav()
	pl.position = cat_rec["head"]
	pl.unit_size = 2.2
	pl.max_distance = 12.0
	pl.volume_db = -7.5
	pl.max_db = -5.0
	pl.pitch_scale = 0.94 + 0.03 * float(int(cat_rec["coat"]) % 5)
	z.add_child(pl)
	pl.finished.connect(pl.queue_free)
	pl.play()

