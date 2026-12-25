extends "res://sanctum/sn_touch.gd"
## WHAT A HAND CAN DO IN THE CITADEL (PLAN.md 9). The interface is the Sanctum's, the whole of it (sanctum/sn_touch.gd): [E] does the nearest thing one faces; [Alt] held outlines all
## there is to use, to read and to look at, [Ctrl] held what can be opened and taken; [I] is the bag. What the citadel brings to it: its words (cd_words.gd and its three neighbours), its
## things and its chests (cd_wares.gd), and what its builders have marked (z.thing), made here into something one can do. By its kind:
##   look, read   the Sanctum's notes
##   sit          one sits or lies down, looks where one likes, and gets up again
##   take         one at a time, as long as there are any; the next day there are as many again
##   use          the builder's act, if it has one, and what comes of it, told
##   open         a case without a lid of its own
## and the long form, which fills itself in: of whatever place three things have been looked at, the sum is entered.

const CdWords := preload("res://citadel/cd_words.gd")
const CdShapes := preload("res://citadel/cd_shapes.gd")
const CdWares := preload("res://citadel/cd_wares.gd")
const CdText := preload("res://citadel/cd_wares_text.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const SIT := 0.78                      # the eye over the seat
const LIE := 0.30                      # ... and over the pillow
const ENTERED_AT := 3                  # so many things looked at make a place that can be valued
const ON_A_PAGE := 5

var spoke := false                     # the act that is running has said something itself (the host's toast sets it)
var _said := {}                        # what is told once: zone/id
var _gone_today := {}                  # what has been taken: zone/id -> [the day, how many]
var _rides: Array = []                 # what moves about, and is offered where it is now: [zone, use]
var _seat := ""                        # the outline of what one is sitting on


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
	z.call("use", t["p"], str(e[1]), func(_c: Variant = null) -> bool:
		var h := _touch(z)
		h.set("spoke", false)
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
	super(p_host)
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		for u: Dictionary in (z.get("uses") as Array):
			if u.has("rides"):
				_rides.append([z, u])


func _exit_tree() -> void:      # (what a script keeps would outlive the scene, and at the end the renderer)
	CdWords.here.clear()
	CdWares._mats = null
	Goods._mats = null
	_known.erase(CdWares)
	KItemThumbs.forget()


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
	host.call("toast", _first(str(q["name"])), _words_of(q))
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
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.2, 0), p + Vector3(0, -0.6, 0))      # (from just over the seat: a chair may be one box to the feet, back and all)
	if host.get("walker") is CollisionObject3D:
		q.exclude = [(host.get("walker") as CollisionObject3D).get_rid()]
	var hit := (host as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty() and absf((hit["position"] as Vector3).y - p.y) < 0.42:
		y = (hit["position"] as Vector3).y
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
	if _still_seated():
		hud.call("set_prompt", "Stand up", "", KInput.glyph("k_interact"))


## what one has come to do with what one has brought goes before what there is to do there every day
func offers(c: Dictionary) -> Array:
	var out := super(c)
	for q: Dictionary in out:
		if (q.get("u", {}) as Dictionary).get("first", false):
			q["score"] = float(q["score"]) - 1.5
	return out


func use() -> bool:
	if _still_seated():
		host.call("rise")
		return true
	return super()
