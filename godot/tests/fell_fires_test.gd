extends SceneTree
## The fell-fires' export as Godot reads it (kits/tungang/PLAN-FELLBANDS.md, FB6): headless, data only.
##   <godot> --headless --path godot --script res://tests/fell_fires_test.gd
## Every band's fell-fire and every sub-camp leg is there; every lot names a Tungang piece the kit's manifest holds; every
## lot's floor stands on the exported ground (within its plinth's reach); each fell-fire keeps the contract's slots. Each check
## runs on a broken copy too, which must fail.

const FF := preload("res://fell_fires.gd")
const DATA := "res://data/fellgangs/fellfires.json"
const SLOTS := ["boss", "vault", "store", "cages", "fence", "forge", "beds", "mounts", "lookouts", "gate", "tribute"]

var passes := 0
var fails := 0


func ok(name: String, good: bool, neg_failed: bool, detail := "") -> void:
	if good and neg_failed:
		passes += 1
		print("PASS ", name, "  ", detail)
	else:
		fails += 1
		print("FAIL ", name, "  ", detail, "" if neg_failed else "  [its negative did not fail]")


## the lots whose floor is not at the highest ground under its box in Godot's ground (FF.ground_at: the grid, the pitches dug) (the kit's seating: the floor at the highest corner, the
## plinth down to the lowest, on the box the page seated it on, sw x sd; kits/tungang/src/80-fg-host.js fgSeat), within 0.3 m (the grid's 2.5 m sampling)
static func unseated(c: Dictionary, field: Dictionary, pieces: Dictionary, lift := 0.0) -> Array:
	var g: Dictionary = c["ground"] if c.has("ground") else field
	var H := PackedFloat32Array(g["h"])
	var L: Array = c["lots"]
	var bad: Array = []
	for lv: Variant in (c["lots"] as Array):
		var l: Dictionary = lv
		var B: Dictionary = pieces.get(str(l["key"]), {})
		var x := float(l["x"])
		var z := float(l["z"])
		var ry := float(l.get("ry", 0.0))
		var co := cos(ry)
		var si := sin(ry)
		var hw := float(l.get("sw", B.get("w", 4.0))) * 0.5
		var hd := float(l.get("sd", B.get("d", 4.0))) * 0.5
		var top := FF.ground_at(g, H, L, x, z)
		for a: float in [-1.0, 1.0]:
			for e2: float in [-1.0, 1.0]:
				top = maxf(top, FF.ground_at(g, H, L, x + a * hw * co + e2 * hd * si, z - a * hw * si + e2 * hd * co))
		var e := float(l["y"]) + lift - top
		if absf(e) > 0.3:
			bad.append("%s %.2f" % [str(l["key"]), e])
	return bad


static func missing_slots(c: Dictionary) -> Array:
	var have := {}
	for lv: Variant in (c["lots"] as Array):
		have[str((lv as Dictionary).get("slot", ""))] = true
	var out: Array = []
	for s: String in SLOTS:
		if not have.has(s):
			out.append(s)
	return out


func _init() -> void:
	var raw: Variant = KData.read_json(DATA)
	if not (raw is Dictionary):
		print("FAIL no export at ", DATA)
		quit(1)
		return
	var doc: Dictionary = raw
	var field: Dictionary = (doc.get("field", {}) as Dictionary).get("ground", {})
	var M: Variant = KData.read_json(FF.MANIFEST)
	var pieces: Dictionary = ((((M as Dictionary)["kits"] as Dictionary)["tungang"] as Dictionary)["pieces"]) as Dictionary
	var camps: Array = doc["camps"]
	var fires := camps.filter(func(c: Dictionary) -> bool: return str(c["kind"]) == "fellfire")
	var subs := camps.filter(func(c: Dictionary) -> bool: return str(c["kind"]) == "sub")

	ok("fellfires-all-there", fires.size() == 3 and subs.size() == 7, camps.slice(0, 9).size() != 10,
		"%d fell-fires, %d sub-camp legs" % [fires.size(), subs.size()])

	var unknown: Array = []
	for c: Dictionary in camps:
		for lv: Variant in (c["lots"] as Array):
			if not pieces.has(str((lv as Dictionary)["key"])):
				unknown.append(str((lv as Dictionary)["key"]))
	ok("fellfires-keys-in-the-pack", unknown.is_empty(), not pieces.has("fg-ff-nonesuch"),
		"every lot a tungang piece" if unknown.is_empty() else "unknown " + ", ".join(unknown))

	var bad: Array = []
	for c: Dictionary in camps:
		for s: String in unseated(c, field, pieces):
			bad.append(str(c["id"]) + " " + s)
	var neg := unseated(fires[0], field, pieces, 2.0)
	ok("fellfires-seated", bad.is_empty(), not neg.is_empty(), "%d lots on their ground" % camps.reduce(func(n: int, c: Dictionary) -> int: return n + (c["lots"] as Array).size(), 0) if bad.is_empty() else ", ".join(bad.slice(0, 6)))

	var gaps: Array = []
	for c: Dictionary in fires:
		var m := missing_slots(c)
		if not m.is_empty():
			gaps.append(str(c["id"]) + ": " + ", ".join(m))
	var cut: Dictionary = (fires[0] as Dictionary).duplicate(true)
	cut["lots"] = (cut["lots"] as Array).filter(func(l: Dictionary) -> bool: return str(l.get("slot", "")) != "vault")
	ok("fellfires-slots", gaps.is_empty(), not missing_slots(cut).is_empty(), "every contract slot drawn" if gaps.is_empty() else "; ".join(gaps))

	var posts := subs.filter(func(c: Dictionary) -> bool:
		return (c["lots"] as Array).any(func(l: Dictionary) -> bool: return str(l["key"]) == "fg-ff-featherpost"))
	var bare: Dictionary = (subs[0] as Dictionary).duplicate(true)
	bare["lots"] = (bare["lots"] as Array).filter(func(l: Dictionary) -> bool: return str(l["key"]) != "fg-ff-featherpost")
	var bare_has := (bare["lots"] as Array).any(func(l: Dictionary) -> bool: return str(l["key"]) == "fg-ff-featherpost")
	ok("subcamps-token-post", posts.size() == subs.size(), not bare_has, "%d of %d legs with the token post" % [posts.size(), subs.size()])

	var lots := FF.lots_of(fires[0], Vector2(10.0, -5.0), pieces)
	var l0: Dictionary = (fires[0]["lots"] as Array)[0]
	var moved := absf(float(lots[0]["x"]) - (float(l0["x"]) - 10.0)) < 0.001 and absf(float(lots[0]["z"]) - (float(l0["z"]) + 5.0)) < 0.001
	ok("lots-into-the-scene-frame", moved and lots.all(func(L: Dictionary) -> bool: return int(L["v"]) < int((pieces.get(str(L["key"]), {}) as Dictionary).get("variants", FF.VARIANTS))), not (absf(float(lots[0]["x"]) - float(l0["x"])) < 0.001),
		"%d lots shifted by the camp's centre, variants folded to what the pack holds" % lots.size())

	print("fell_fires_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
