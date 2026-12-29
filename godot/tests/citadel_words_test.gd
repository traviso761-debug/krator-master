extends SceneTree
## What a hand can do in the citadel: every thing the builders have marked has its words in the shape its kind asks for, every line of the tables belongs to something that is there, every
## chest stands where the texts say and holds what they say, and the voice keeps to its rules (cd_words.gd, at its head).
##   godot --headless --path godot --script res://tests/citadel_words_test.gd [-- <zone> ...]      (builds each zone it is asked for, or all of them: some two minutes; draws nothing)
const Zone := preload("res://citadel/cd_zone.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Mats := preload("res://citadel/cd_mats.gd")
const Shapes := preload("res://citadel/cd_shapes.gd")
const Words := preload("res://citadel/cd_words.gd")
const Wares := preload("res://citadel/cd_wares.gd")
const Text := preload("res://citadel/cd_wares_text.gd")
const Things := preload("res://citadel/cd_things.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")

var passed := 0
var failed := 0
var todo: Array = []
var ids: Array = []
var mats: RefCounted
var t0 := 0


func ok(name: String, faults: Array) -> void:
	if faults.is_empty():
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL %s (%d)" % [name, faults.size()])
		for f: String in faults.slice(0, 24):
			print("         ", f)


func _initialize() -> void:
	t0 = Time.get_ticks_msec()
	var a := Array(OS.get_cmdline_user_args())
	ids = a if not a.is_empty() else (load("res://citadel.gd") as GDScript).get_script_constant_map()["ORDER"].duplicate()
	todo = ids.duplicate()
	mats = Mats.new()
	Goods.materials(mats)
	_tables()


# ------------------------------------------------------------------ the tables by themselves
func _strings(v: Variant) -> Array:
	if v is String:
		return [v]
	var out: Array = []
	if v is Array:
		for q: Variant in v:
			out.append_array(_strings(q))
	return out


## what the voice itself says in an entry: not its name, its prompt, what stands on a page, or what an item is called
func _voice(e: Array) -> Array:
	var out: Array = []
	for j in range(1, e.size()):
		if e[j] is String and str(e[j]).length() > 40:
			out.append(e[j])
		elif e[j] is Dictionary and (e[j] as Dictionary).has("dark"):
			out.append(e[j]["dark"])
	return out


func _outside_quotes(s: String) -> String:
	var out := ""
	var deep := 0
	for c: String in s:
		if c == "“":
			deep += 1
		elif c == "”":
			deep -= 1
		elif deep <= 0:
			out += c
	return out


func _tables() -> void:
	print("the tables")
	var you: Array = []
	var keys: Array = []
	var quotes: Array = []
	var re := RegEx.create_from_string("(?i)\\b(you|your|yours|yourself)\\b")
	var rk := RegEx.create_from_string("\\[E\\]|\\bAlt\\b|\\bCtrl\\b|\\b[Pp]ress (E|the key)\\b|\\binventory\\b|\\bNPC\\b|\\bplayer\\b|\\bclick\\b|\\bminutes? on my watch\\b")
	var own: Array = []
	for z: String in ids:
		for k: String in Words.table(z):
			for s: String in _voice(Words.table(z)[k]):
				own.append(["%s.%s" % [z, k], s])
	for id: String in Wares.ITEMS:
		own.append([id, str(Wares.ITEMS[id].get("say", ""))])
	for z: String in Text.HOLDS:
		for h: Dictionary in Text.HOLDS[z]:
			for q: Dictionary in ([h] + (h.get("in", []) as Array)):
				if q.has("says"):
					own.append(["%s: %s" % [z, q["name"]], q["says"]])
	for q: Array in own:
		if re.search(_outside_quotes(q[1])) != null:
			you.append("%s: %s" % [q[0], q[1]])
		if rk.search(q[1]) != null:
			keys.append("%s: %s" % [q[0], q[1]])
		if str(q[1]).count("“") != str(q[1]).count("”") or str(q[1]).contains("\""):
			quotes.append("%s: %s" % [q[0], q[1]])
	ok("nobody is addressed but in what somebody says", you)
	ok("nothing of keys and games", keys)
	ok("quotation marks come in pairs", quotes)
	var twice: Array = []
	var seen := {}
	for q: Array in own:
		if str(q[1]) != "" and seen.has(q[1]):
			twice.append("%s = %s" % [q[0], seen[q[1]]])
		seen[q[1]] = q[0]
	ok("nothing is said twice", twice)
	var lost: Array = []
	for z: String in Text.HOLDS:
		for h: Dictionary in Text.HOLDS[z]:
			for q: Dictionary in ([h] + (h.get("in", []) as Array)):
				for w: Variant in (q.get("with", []) as Array):
					var id: String = Wares.PRE + str(w[0] if w is Array else w)
					if not Wares.ITEMS.has(id):
						lost.append("%s: %s" % [z, id])
	for id: String in Wares.BROUGHT:
		if not Wares.ITEMS.has(id):
			lost.append("brought: " + id)
	for z: String in Text.BRING:
		for q: Dictionary in Text.BRING[z]:
			for w: String in [q.get("needs", ""), q.get("gives", ""), (q.get("without", [""]) as Array)[0]]:
				if w != "" and not Wares.ITEMS.has(Wares.PRE + w):
					lost.append("%s: %s" % [q["id"], w])
	ok("whatever is in a chest, brought or taken is a thing", lost)
	var form: Array = []
	for z: String in Plan.ZONES:
		if not Words.table(z).is_empty() and not Text.FORM.has(z) and z != "shells":
			form.append("no line on the long form for " + z)
	for z: String in Text.FORM:
		if not Plan.ZONES.has(z):
			form.append("the long form has a line for no place: " + z)
	ok("the long form has a line for every place", form)
	# the lamps: a thousand places, one of them empty, in the second row, where a hand gets to it
	var places: Array = Stores.places()
	var gap := places.filter(func(p: Vector3) -> bool: return p.distance_to(Stores.GAP) < 0.05)
	var crowd: Array = []
	for j in places.size() - 1:      # (neighbours in a row stand one behind the other in the list)
		if (places[j] as Vector3).distance_to(places[j + 1]) < 0.17:
			crowd.append("two lamps in one place: %s" % places[j])
	if places.size() != 1000:
		crowd.append("%d places for lamps" % places.size())
	if gap.size() != 1 or absf(float((gap[0] as Vector3).y) - 0.722) > 0.01:
		crowd.append("the empty place is not one of them, or not in the second row")
	ok("nine hundred and ninety-nine lamps, and one place", crowd)
	var pale: Array = []
	for key: String in Mats.CD:
		var q: Dictionary = Mats.CD[key]
		if q.has("gain") and not (q.has("tint") or q.has("cs") or q.has("s")):
			pale.append(key + ": a gain that does nothing without a tint")
	ok("no stuff has a gain that does nothing", pale)


# ------------------------------------------------------------------ and what the builders have put there
var bad := {"words": [], "shape": [], "thing": [], "prompt": [], "id": [], "item": [], "three": [], "name": [], "hold": [], "hint": [], "stuff": []}
var n := {"look": 0, "read": 0, "sit": 0, "take": 0, "use": 0, "open": 0, "uses": 0, "store": 0}


func _zone(id: String) -> void:
	var z: Node3D = Zone.new()
	z.call("setup", id, Plan.frame(id), mats, null, 1)
	root.add_child(z)
	(load("res://citadel/cd_z_%s.gd" % id) as GDScript).call("build", z)
	var own: Array = (z.get("uses") as Array).map(func(u: Dictionary) -> String: return u["prompt"])
	var bare: Array = (z.get("things") as Array).map(func(t: Dictionary) -> String: return t["id"])
	var before := (z.get("props") as Array).filter(func(q: Dictionary) -> bool: return Wares.SWAP.has(q["key"])).size()
	Things.dress(z)
	var stores := (z.get("uses") as Array).filter(func(u: Dictionary) -> bool: return u.has("part")).size()
	var due := 0
	for h: Dictionary in Text.HOLDS.get(id, []):
		due += maxi(1, (h.get("real", []) as Array).size())
	if stores != due:
		bad["hold"].append("%s: %d lids and drawers open, %d are written (%d of the catalogue's stood there)" % [id, stores, due, before])
	var stuffs := {}      # (whatever it is drawn with: a stuff or a colour nobody has heard of is a loud magenta)
	for kit: Object in (z.call("kits") as Array) + (z.get("stands") as Dictionary).values():
		for key: String in (kit.get("bufs") as Dictionary):
			stuffs[key] = ""
		for nm: String in (kit.get("parts") as Dictionary):
			for key: String in (((kit.get("parts") as Dictionary)[nm] as Object).get("bufs") as Dictionary):
				stuffs[key] = nm
	for u: Dictionary in z.get("uses"):
		if u.get("part") is Dictionary and (u["part"] as Dictionary).get("node") is Node:
			for m: Node in ((u["part"] as Dictionary)["node"] as Node).find_children("*", "MeshInstance3D", true, false):
				if m.has_meta("key"):
					stuffs[str(m.get_meta("key"))] = u["name"]
	for key: String in stuffs:
		if (mats.call("spec", key) as Dictionary).is_empty():
			bad["stuff"].append("%s: “%s” (%s)" % [id, key, stuffs[key]])
	var t := Words.table(id)
	var met := {}
	var told := 0
	for th: Dictionary in z.get("things"):
		var kind := str(th["kind"])
		n[kind] = int(n.get(kind, 0)) + 1
		var e := Words.entry(id, str(th["id"]))
		if e.is_empty():
			bad["words"].append("%s (%s)" % [th["id"], kind])
			continue
		for k: String in t:
			if is_same(t[k], e):
				met[k] = true
		var good := e.size() > 1 and e[0] is String
		match kind:
			"look": good = good and e[1] is String and (e.size() == 2 or e[2] is Dictionary)
			"read": good = good and (e[1] is String or (e[1] is Array and (e.size() == 2 or e[2] is String or e[2] is Dictionary)))
			"sit": good = good and e.size() > 2 and str(e[2]) in ["Sit down", "Lie down"]
			"take": good = good and e.size() > 3 and Wares.ITEMS.has(Wares.PRE + str(e[1]).replace(" ", "_")) and int(e[2]) > 0 and e[3] is String
			"use": good = good and e.size() > 2 and e[2] is String
			"open": good = good and e.size() > 2 and e[2] is Array and (e[2] as Array).all(func(w: Array) -> bool: return Wares.ITEMS.has(Wares.PRE + str(w[0]).replace(" ", "_")))
			_: good = false
		if not good:
			bad["shape"].append("%s (%s): %s" % [th["id"], kind, str(e).left(150)])
		if kind in ["look", "read", "sit"] or (kind == "use" and str(e[1]) != ""):
			told += 1
	for k: String in t:
		if k.begins_with("@"):
			if not k.substr(1) in own:
				bad["prompt"].append("%s: nothing here asks to “%s”" % [id, k.substr(1)])
			else:
				told += 1
		elif not met.has(k):
			bad["thing"].append("%s: there is no “%s”" % [id, k])
	var asked := {}
	for th: Dictionary in z.get("things"):
		asked[Shapes.key(id, str(th["id"]))] = true
	for q: String in own:
		asked[Shapes.key(id, "@" + q)] = true
	for q: Dictionary in Text.BRING.get(id, []):
		asked[Shapes.key(id, str(q["id"]))] = true
	for q: String in (Shapes.H.get(id, {}) as Dictionary).keys() + Shapes.bare(id):
		if not asked.has(q):
			bad["hint"].append("%s: whose shape is “%s”?" % [id, q])
	if Text.FORM.has(id) and told < Things.ENTERED_AT:
		bad["three"].append("%s: only %d things to look at" % [id, told])
	var had := {}
	for u: Dictionary in z.get("uses"):
		n["uses"] += 1
		if u.get("kind", "") == "store":
			n["store"] += 1
		if str(u["prompt"]) == "" or (not u.has("name") and not u.has("note")):
			bad["name"].append("%s: “%s” at %s has no name" % [id, u["prompt"], u["p"]])
		var q := str(u.get("id", ""))
		if q != "":
			if had.has(q) and not str(u["prompt"]) in own:
				bad["id"].append("%s: %s, twice (%s and %s)" % [id, q, had[q], u["prompt"]])
			had[q] = u["prompt"]
		if u.has("part") and ((u["floors"] as Array).is_empty() or (u["shapes"] as Array).is_empty()):
			bad["hold"].append("%s: %s has no floor to lay things on" % [id, u["name"]])
	print("  %-8s %3d things, %3d uses, %2d that open" % [id, bare.size(), (z.get("uses") as Array).size(), stores])
	root.remove_child(z)
	z.free()


func _process(_d: float) -> bool:
	if not todo.is_empty():
		var id: String = todo.pop_front()
		if ResourceLoader.exists("res://citadel/cd_z_%s.gd" % id):
			_zone(id)
		return false
	print("the rooms: %s" % str(n))
	ok("every thing has its words", bad["words"])
	ok("and they are of the shape its kind asks for", bad["shape"])
	ok("every line of the tables belongs to a thing", bad["thing"])
	ok("and every remark to an act that is offered", bad["prompt"])
	ok("no two things of a place have one name", bad["id"])
	ok("whatever can be done is called something", bad["name"])
	ok("every place has three things that can be looked at", bad["three"])
	ok("every chest stands where it is written, and opens", bad["hold"])
	ok("every hint for a shape is some thing's", bad["hint"])
	ok("every stuff has been heard of", bad["stuff"])
	ok("no door is higher than the wall it is cut in", Array(Rooms.tall))
	if ids.has("sultan"):      # (a number in a text is the number that stands there)
		var house: GDScript = load("res://citadel/cd_z_sultan.gd")
		var e := str(Words.entry("sultan", "sultan.cups"))
		ok("he owes as many cups as the text counts", [] if int(house.get("cups")) == 455 and e.to_lower().contains("four hundred and fifty-five") else ["%d cups stand there; the text says: %s" % [house.get("cups"), e.left(200)]])
	for q: Array in [["walls", "fore.boats", "cd_lake_porch.gd", "boats", 38, "thirty-eight", "as many boats lie on the water over the porch as the text counts"],
			["gate", "cords", "cd_gate_names.gd", "knots", 117, "a hundred and seventeen", "the brown cord has as many knots as the text counts"],
			["talar", "turned", "cd_evening.gd", "people", 87, "of the eighty-seven", "as many people wait on the wall as the text counts"],
			["waiting", "cocoons", "cd_mulberry.gd", "lamps", 72, "there are seventy-two.", "there are as many cocoons in the tree as the text counts"],
			["waiting", "robes", "cd_ushers.gd", "hung", 79, "seventy-nine of them", "as many robes hang over the ushers as the text counts"],
			["waiting", "coats", "cd_ushers.gd", "bare", 9, "nine rods with nothing on them", "and as many rods are empty as coats hang on the pegs"],
			["waiting", "quilts", "cd_ushers.gd", "winters", 56, "fifty-six winters", "the bedding is as many winters deep as the text counts"],
			["waiting", "quilts", "cd_ushers.gd", "golds", 4, "four times there is gold", "with gold in it as often as the text says"],
			["sultan", "mirrors", "cd_sultan_ante.gd", "mirrors", 1625, "one thousand six hundred and twenty-five", "there are as many mirrors over the antechamber as the text counts"],
			["envoys", "horns", "cd_envoys_pass.gd", "count", 381, "three hundred and eighty-one", "as many horns come out of the envoys wall as the text counts"],
			["land", "flights", "cd_andenes.gd", "flights", 20, "twenty flights", "the gardeners' stair has as many flights as the text counts"],
			["wheel", "opal", "cd_wheel_opal.gd", "stones", 1104, "eleven hundred and four", "there are as many niches for opals as the text counts"]]:
		if ids.has(q[0]):
			var n: int = (load("res://citadel/" + str(q[2])) as GDScript).get(str(q[3]))
			var e := str(Words.entry(str(q[0]), "%s.%s" % [q[0], q[1]]))
			ok(str(q[6]), [] if n == int(q[4]) and e.to_lower().contains(str(q[5])) else ["%d stand there; the text says: %s" % [n, e.left(200)]])
	if ids.has("waiting"):
		var rows: Array = (load("res://citadel/cd_silver.gd") as GDScript).get_script_constant_map()["SPOONS"]
		var e := str(Words.entry("waiting", "waiting.silver"))
		var beds: Array = (load("res://citadel/cd_ushers.gd") as GDScript).get_script_constant_map()["WINTERS"]
		var hall: Array = (load("res://citadel/cd_z_decree.gd") as GDScript).get_script_constant_map()["REIGNS"]
		var wrong: Array = []
		var j := hall.size() - 1      # (the last of them is where the wall ends: a hundred and ninety-four years)
		for i in beds.size():
			if beds[i][0] == "bed.gold":
				j -= 1
				var years := (float(hall[-1][0]) - float(hall[j][0])) * 194.0 / float(hall[-1][0])
				if absf(years - (i + 1)) > 0.6:
					wrong.append("gold lies %d winters down, and that reign began %.1f years ago" % [i + 1, years])
				if i + 1 < beds.size() and not str(beds[i + 1][0]).begins_with("da.#1") and not str(beds[i + 1][0]).begins_with("da.#2"):
					wrong.append("no black under the gold %d winters down" % (i + 1))
		ok("in the bedding the reigns are as long as in the hall", wrong)
		ok("the silver book has as many spoons as hang there", [] if int(rows[0]) * int(rows[1]) * 2 == 4242 and e.contains("4,242") else ["%s hang there; the book says: %s" % [rows, e.left(200)]])
	print("%d passed, %d failed (%.1f s)" % [passed, failed, (Time.get_ticks_msec() - t0) * 0.001])
	Words.here.clear()
	Wares._mats = null
	Goods._mats = null
	mats = null
	quit(1 if failed > 0 else 0)
	return true
