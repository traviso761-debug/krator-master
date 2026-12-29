extends RefCounted
## WHAT CAN BE TAKEN at Longsong, what one arrives with, and how each thing looks in the hand. Where they lie and what the chests hold stands with the rooms (each
## zone's builder: LIES, HOLDS). A thing marked `kept` is on somebody's list: the porter asks for it back (PLAN.md, section 2). The chests, the drawers and the hands that
## lay things out are the Sanctum's (sanctum/sn_goods.gd).

const Kit := preload("res://sanctum/sn_kit.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Words := preload("res://longsong/ls_words.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KReading := preload("res://krator/interact/kreading.gd")

const PRE := "ls_"
const KEYS := ["wood", "woods", "blk.h", "obs", "brass", "brz", "gilt", "iron", "parch", "musl", "velv", "felt", "dam", "page.f", "page.h", "page.d", "page.b", "brzb", "gd.leaf"]
const BROUGHT := ["ls_bowl", "ls_scarf", "ls_tsampa", "ls_pebble"]
static var ITEMS := _items()

## [id, name, kg, category, stuff, how many to a place, what is said of it, kept, {title, pages, note}]
const LIST := [
	# what one comes with
	["bowl", "wooden bowl", 0.14, "goods", "wood", 1, "Birch, turned thin. Whoever has one eats. It is the only rule about eating.", false],
	["scarf", "white scarf", 0.03, "goods", "cloth", 4, "One is given it to give away.", false],
	["tsampa", "bag of tsampa", 0.5, "food", "cloth", 2, "Barley, roasted and ground. With tea it is breakfast, without tea it is dust.", false],
	["pebble", "stone from home", 0.18, "goods", "stone", 1, "It lay beside the door. One hears on the road what it is for.", false],
	# the house's own small things
	["broom", "broom", 0.7, "goods", "wood", 1, "Birch twigs on an ash stave. Nobody is to hinder whoever is sweeping.", true],
	["slip", "request slip", 0.002, "goods", "paper", 40, "What one wishes to see, one's name, and why. There are four lines for why.", false],
	["card", "catalogue card", 0.004, "goods", "paper", 20, "Name of the thing, where it lies, who has asked for it. This one is blank.", false],
	["pen", "reed pen", 0.006, "goods", "wood", 6, "Cut on the left side. A pen keeps the habits of whoever cut it.", false],
	["ink", "stick of ink", 0.05, "goods", "stone", 4, "Pine soot and glue. The year is stamped on the end, by the watch it was made in.", false],
	["quire", "quire of paper", 0.12, "goods", "paper", 4, "Dar-ling mulberry, twenty-four leaves. It takes ink on one side only, and one is told which.", true],
	["bookling", "wrapped book", 1.1, "goods", "paper", 2, "Loose leaves between two boards, in yellow cloth, with a tongue of silk that says what it is.", true],
	["leaf", "gold leaf, a book of", 0.02, "goods", "metal", 2, "Twenty-five leaves between tissues. A breath is enough to lose one.", true],
	["seal", "seal of wood", 0.05, "goods", "wood", 1, "A wheel, and an hourglass in it. The print is of a wheel. The hourglass has to be known about.", true],
	["block", "printing block", 0.6, "goods", "wood", 2, "One page, backwards, in birch. The corner is worn where a thumb has turned it eleven thousand times.", true],
	["glasslet", "three-minute glass", 0.09, "goods", "glass", 1, "It is for eggs, and for arguments.", false],
	["watch", "pocket watch", 0.11, "goods", "metal", 1, "It is right. It will be looked after, and it will be wrong when one gets it back.", true],
	["lens", "lens", 0.06, "goods", "glass", 2, "Ground in the Restoration Halls, wrapped in chamois. There is one like it in the Sultan's telescope.", true],
	["gear", "gear wheel", 0.03, "goods", "metal", 6, "Forty-eight teeth. One of them has been put in by hand.", false],
	["valve", "radio valve", 0.04, "goods", "glass", 2, "Still warm.", true],
	["code", "folded slip", 0.002, "goods", "paper", 1, "Rows of five. It is not addressed to anybody.", true, {"title": "A folded slip", "pages": ["41402 11877 03316\n20941 20941 77120\n00000 58813 12004\n\nBread is dear again. Aunt has let the upper room to a quiet person."], "note": "The last line is in clear. It is the only part that is in code."}],
	["pass", "papers, somebody else's", 0.02, "goods", "paper", 1, "A seller of needles, born at Voth, brown eyes. He has never been born.", true],
	# from the table, the tea house, the barn
	["bun", "barley bun", 0.12, "food", "food", 6, "The Hands' bakery. It is better than the Refectory's, and everybody is too polite to say so.", false],
	["butter", "pat of butter", 0.2, "food", "food", 4, "From Dzo-ling, in a leaf. A third of it is for the lamps.", false],
	["tea", "brick of tea", 1.0, "food", "food", 4, "Viridian leaf, pressed. The stamp says what it is worth in salt.", true],
	["salt", "cake of salt", 0.5, "food", "food", 4, "It has come farther than the tea.", true],
	["apricots", "dried apricots", 0.1, "food", "food", 6, "Shingkha's. They dry them on the roofs, stones up.", false],
	["cheese", "string of dry cheese", 0.15, "food", "food", 4, "Cubes on a cord, as hard as dice. One keeps one in the cheek from here to Dongkar.", false],
	["honey", "pot of honey", 0.4, "food", "clay", 2, "The Abbot's bees are on the west roof. They are not told anything.", true],
	["herbs", "bundle of herbs", 0.05, "goods", "wood", 4, "Wormwood, yarrow, something for sleep. The label gives the dose and a warning, and the warning is longer.", false],
	# light, prayer
	["lamp", "butter lamp", 0.25, "goods", "metal", 2, "One of a thousand. One may take a lighted one from the Lamp Hall if one puts it down lighted.", true],
	["incense", "incense", 0.03, "goods", "wood", 12, "Juniper and patience.", false],
	["beads", "string of beads", 0.06, "goods", "wood", 1, "A hundred and eight. The hundred and ninth is for the one that was miscounted.", false],
	["handwheel", "hand wheel", 0.35, "goods", "metal", 1, "It goes round with the sun. There is a slip of paper in it, and one is not told what is on it. It is the date.", false],
	["flag", "wind flag", 0.04, "goods", "cloth", 6, "Printed at the press from the oldest block they have. The wind does the reading.", false],
	# out of the ground
	["grain", "grain of sand", 0.000001, "goods", "stone", 1, "It would not go through the sieve. It is a day old, or eight hundred years.", false],
	["vial", "vial of sand", 0.07, "goods", "glass", 2, "Five grams. A second.", true],
	["chip", "chip of white stone", 0.1, "goods", "stone", 6, "From the stair. There is a step that everybody trips on, and this is why.", false],
	["key", "key", 0.09, "goods", "metal", 1, "Brass, with a wheel for a bow. One of the eight teeth has been filed off.", true],
	["stave", "practice sword", 0.6, "goods", "wood", 1, "White oak. The grain has started to lift where it has been stopped.", true],
	["soap", "cake of soap", 0.1, "goods", "food", 4, "Ash and butter, with pine in it against the butter.", false],
]


static func _items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out[PRE + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6], "kept": q[7]}
		if q.size() > 8:
			out[PRE + str(q[0])]["read"] = q[8]
	return out


static func kept(inv: RefCounted) -> int:
	var n := 0
	for id: String in ITEMS:
		if bool(ITEMS[id]["kept"]):
			n += int(inv.call("count", id))
	return n


static func materials(mats: Object) -> void:
	Goods.materials(mats)
	for k: String in ["m.pale", "m.timb", "m.maho", "m.brass", "m.brass2", "m.gilt", "m.gilt2", "m.brz", "m.iron", "m.iron2", "m.rope", "m.parch", "m.chis", "m.bas", "m.tuff", "m.white", "m.days", "m.pot", "m.lack", "m.lacr", "c.saff", "c.maro", "c.white", "c.wool", "c.dark"]:
		LsMats.wanted[k] = true
	LsMats.materials(mats)


static func register(mats: Object) -> void:
	Goods._mats = mats
	for id: String in ITEMS:
		var q: Dictionary = ITEMS[id]
		KItems.register(id, {"n": q["n"], "kg": q["kg"], "cat": q["cat"], "mat": q["mat"], "stack": q["stack"], "say": q["say"]})
		KItemModels.register(id, model.bind(id, mats))


static func furnish(z: Node3D) -> void:
	var id: String = z.get("id")
	var holds: Array = []
	for q: Dictionary in Words.table(id, "HOLDS", []):
		var p: Vector3 = q["p"]
		var row := q.merged({"p": [p.x, p.y, p.z]}, true)      # (the Sanctum's own table has its places as lists)
		if row.has("says"):
			row["says"] = KReading.plain(str(row["says"]))      # (a chest's words stand in the bag's window, on a plain label)
		holds.append(row)
	Goods.furnish_list(z, holds)
	for q: Array in Words.table(id, "LIES", []):      # [what, x, y, z, yaw, what is under its name, how many]
		lay(z, PRE + str(q[0]), int(q[6]) if q.size() > 6 else 1, Vector3(q[1], q[2], q[3]), deg_to_rad(float(q[4])), KReading.plain(str(q[5])) if q.size() > 5 else "")


static func open_up(zones: Dictionary, wood: Node) -> void:
	Goods.open_up(zones, wood, PRE)


static func lay(z: Node3D, item: String, n: int, at: Vector3, yaw: float, sub := "", up := Vector3.UP) -> Dictionary:
	return Goods.lay(z, item, n, at, yaw, sub, up)


## one of them, on the ground, its footprint's middle at the origin, its front to +z
static func model(id: String, mats: Object) -> Node3D:
	var k := Kit.new()
	draw(id.trim_prefix(PRE), k)
	var n := Node3D.new()
	n.name = id
	k.build(n, mats, null, 1)
	var foot := KItemThumbs.bounds(n).position.y
	for c: Node in n.get_children():
		(c as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		(c as Node3D).position.y -= foot
	return n


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func _ringed(k: Kit, key: String, c: Vector3, R: float, r: float, n := 18, up := false) -> void:
	var p := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		p.append(c + (Vector3(cos(a) * R, sin(a) * R, 0) if up else Vector3(cos(a) * R, 0, sin(a) * R)))
	k.tube(key, p, r, 6)


static func _page(k: Kit, key: String, w: float, d: float, n := 1) -> void:
	for j in n:
		k.push(k.at(Vector3(0.002 * j, 0.0015 * j, 0.001 * j), 0.05 * j))
		k.panel(key, Vector3(-w * 0.5, 0.001, d * 0.5), Vector3(w * 0.5, 0.001, d * 0.5), Vector3(w * 0.5, 0.001, -d * 0.5), Vector3(-w * 0.5, 0.001, -d * 0.5), Vector3.UP)
		k.quad("m.parch", Vector3(-w * 0.5, 0, d * 0.5), Vector3(w * 0.5, 0, d * 0.5), Vector3(w * 0.5, 0, -d * 0.5), Vector3(-w * 0.5, 0, -d * 0.5), Vector3.DOWN)
		k.pop()


static func _folded(k: Kit, key: String, w: float, d: float, h: float) -> void:
	for j in 4:
		k.bx(key, -w * 0.5 + 0.001 * j, h * j / 4.0, -d * 0.5, w * 0.5 - 0.0015 * j, h * (j + 1) / 4.0 - 0.0008, d * 0.5 - 0.002 * (j % 2), h * 0.10)


static func draw(id: String, k: Kit) -> void:
	match id:
		"bowl":
			k.lathe("m.pale", PackedVector2Array([V(0, 0), V(0.034, 0), V(0.036, 0.006), V(0.060, 0.020), V(0.074, 0.052), V(0.074, 0.052), V(0.069, 0.052), V(0.056, 0.024), V(0.030, 0.012), V(0, 0.010)]), 24)
		"scarf": _folded(k, "c.white", 0.18, 0.11, 0.022)
		"pebble":
			k.ball("m.tuff", Vector3(0, 0.022, 0), 0.040, 12, 0.56)
			k.ball("m.white", Vector3(0.004, 0.0225, 0.0), 0.0402, 12, 0.10)
		"tsampa", "salt":
			k.lathe("c.wool" if id == "tsampa" else "m.white", PackedVector2Array([V(0, 0), V(0.058, 0.0), V(0.074, 0.030), V(0.066, 0.074), V(0.026, 0.104), V(0.020, 0.112), V(0.034, 0.134), V(0.024, 0.130), V(0, 0.120)]) if id == "tsampa"
				else PackedVector2Array([V(0, 0), V(0.058, 0), V(0.066, 0.010), V(0.066, 0.038), V(0.056, 0.050), V(0, 0.052)]), 14 if id == "tsampa" else 11)
			if id == "tsampa":
				_ringed(k, "m.rope", Vector3(0, 0.110, 0), 0.022, 0.0035, 12)
		"broom":
			k.tube("m.timb", PackedVector3Array([Vector3(-0.72, 0.030, 0), Vector3(0.0, 0.028, 0.006), Vector3(0.36, 0.030, 0)]), PackedFloat32Array([0.013, 0.014, 0.015]), 8, true)
			for j in 26:
				var a := TAU * 0.618 * j
				var r := 0.030 * sqrt((j + 0.5) / 26.0)
				var o := Vector3(0, cos(a), sin(a)) * r
				k.tube("m.beam", PackedVector3Array([Vector3(0.30, 0.030, 0) + o * 0.7, Vector3(0.44, 0.032, 0) + o, Vector3(0.74 + 0.05 * sin(j * 2.1), 0.036, 0) + o * 3.4]), PackedFloat32Array([0.004, 0.0035, 0.0012]), 4)
			for x: float in [0.345, 0.40]:
				var p := PackedVector3Array()
				for j in 13:
					p.append(Vector3(x, 0.030 + 0.033 * cos(TAU * j / 12.0), 0.033 * sin(TAU * j / 12.0)))
				k.tube("m.rope", p, 0.004, 5)
		"slip": _page(k, "page.f", 0.09, 0.14)
		"card": _page(k, "m.parch", 0.125, 0.075)
		"code": _page(k, "page.d", 0.06, 0.09)
		"pass": _page(k, "page.f", 0.10, 0.15, 3)
		"pen":
			k.tube("m.rope", PackedVector3Array([Vector3(-0.09, 0.004, 0), Vector3(0.07, 0.004, 0), Vector3(0.094, 0.003, 0)]), PackedFloat32Array([0.0042, 0.0042, 0.0006]), 7, true)
		"ink":
			k.bx("m.lack", -0.045, 0, -0.011, 0.045, 0.012, 0.011, 0.002)
			k.bx("m.gilt", -0.030, 0.0118, -0.005, 0.030, 0.0126, 0.005, 0.0)
		"quire": _folded(k, "m.parch", 0.21, 0.29, 0.010)
		"bookling":
			_folded(k, "m.parch", 0.44, 0.10, 0.046)
			k.bx("c.saff", -0.232, -0.004, -0.060, 0.232, 0.054, 0.060, 0.014)
			for x: float in [-0.09, 0.09]:
				k.bx("c.maro", x - 0.010, -0.006, -0.062, x + 0.010, 0.056, 0.062, 0.012)
			k.panel("c.white", Vector3(0.234, 0.006, 0.022), Vector3(0.234, 0.006, -0.022), Vector3(0.236, 0.046, -0.022), Vector3(0.236, 0.046, 0.022), Vector3.RIGHT)
		"leaf":
			k.bx("m.lacr", -0.045, 0, -0.045, 0.045, 0.008, 0.045, 0.001)
			k.bx("gd.leaf", -0.042, 0.007, -0.042, 0.042, 0.0088, 0.042, 0.0)
		"seal":
			k.bx("m.maho", -0.020, 0, -0.020, 0.020, 0.020, 0.020, 0.002)
			k.lathe("m.maho", PackedVector2Array([V(0.016, 0.020), V(0.009, 0.028), V(0.012, 0.046), V(0.007, 0.058), V(0, 0.060)]), 14)
		"block":
			k.bx("m.maho", -0.24, 0, -0.055, 0.24, 0.024, 0.055, 0.003)
			for r in 6:
				for j in 26:
					if (j * 7 + r * 3) % 11 != 0:
						k.bx("m.lack", -0.222 + 0.017 * j, 0.023, -0.044 + 0.0152 * r, -0.212 + 0.017 * j, 0.0262, -0.035 + 0.0152 * r, 0.0)
		"glasslet":
			k.lathe("glass", PackedVector2Array([V(0.020, 0.008), V(0.022, 0.024), V(0.013, 0.042), V(0.0025, 0.050), V(0.013, 0.058), V(0.022, 0.076), V(0.020, 0.092)]), 18)
			k.lathe("m.days", PackedVector2Array([V(0, 0.008), V(0.019, 0.008), V(0.020, 0.018), V(0, 0.030)]), 16)
			for y: float in [0.0, 0.092]:
				k.lathe("m.brass", PackedVector2Array([V(0, y), V(0.029, y), V(0.031, y + 0.004), V(0.029, y + 0.008), V(0, y + 0.008)]), 20)
			for j in 3:
				var a := TAU * j / 3.0
				k.tube("m.brass", PackedVector3Array([Vector3(cos(a) * 0.026, 0.006, sin(a) * 0.026), Vector3(cos(a) * 0.026, 0.094, sin(a) * 0.026)]), 0.002, 6)
		"watch":
			k.lathe("m.brass", PackedVector2Array([V(0, 0), V(0.018, 0), V(0.025, 0.004), V(0.026, 0.009), V(0.024, 0.013), V(0.024, 0.013), V(0.0225, 0.0125), V(0.0225, 0.0125), V(0, 0.0125)]), 28)
			k.lathe("m.parch", PackedVector2Array([V(0.0222, 0.0128), V(0, 0.0130)]), 24)
			k.bx("m.lack", -0.0007, 0.0131, -0.018, 0.0007, 0.0138, 0.002, 0.0)
			k.bx("m.lack", -0.002, 0.0131, -0.0007, 0.012, 0.0138, 0.0007, 0.0)
			_ringed(k, "m.brass", Vector3(0, 0.007, -0.034), 0.007, 0.0016, 14)
			k.tube("m.brass", PackedVector3Array([Vector3(0, 0.007, -0.024), Vector3(0, 0.007, -0.030)]), 0.003, 8, true)
		"lens":
			_folded(k, "c.wool", 0.13, 0.12, 0.006)
			k.push(k.at(Vector3(0, 0.006, 0)))
			k.lathe("glass", PackedVector2Array([V(0, 0), V(0.034, 0.002), V(0.036, 0.004), V(0.030, 0.007), V(0.016, 0.0098), V(0, 0.011)]), 28)
			_ringed(k, "m.brass", Vector3(0, 0.0035, 0), 0.036, 0.0018, 28)
			k.pop()
		"gear":
			var p := PackedVector2Array()
			for j in 48:
				var a := TAU * j / 48.0
				for q: Vector2 in [Vector2(0.0, 0.0195), Vector2(0.018, 0.0225), Vector2(0.060, 0.0225), Vector2(0.078, 0.0195)]:
					p.append(Vector2(cos(a + q.x), sin(a + q.x)) * q.y)
			k.prism("m.brass", p, 0.0, 0.0028, {})
			k.lathe("m.iron", PackedVector2Array([V(0.0, 0.0), V(0.004, 0.0), V(0.004, 0.007), V(0.0, 0.007)]), 10)
		"valve":
			k.lathe("glass", PackedVector2Array([V(0.017, 0.018), V(0.020, 0.040), V(0.019, 0.066), V(0.010, 0.080), V(0.003, 0.086), V(0, 0.092)]), 18)
			k.lathe("m.lack", PackedVector2Array([V(0, 0), V(0.017, 0), V(0.019, 0.004), V(0.019, 0.018), V(0, 0.020)]), 18)
			k.lathe("m.iron", PackedVector2Array([V(0.010, 0.022), V(0.010, 0.060)]), 12)
			for j in 4:
				var a := TAU * j / 4.0 + 0.4
				k.tube("m.brass", PackedVector3Array([Vector3(cos(a) * 0.010, -0.010, sin(a) * 0.010), Vector3(cos(a) * 0.010, 0.002, sin(a) * 0.010)]), 0.0016, 5)
		"bun":
			k.lathe("gd.crust", PackedVector2Array([V(0, 0), V(0.040, 0), V(0.052, 0.012), V(0.050, 0.030), V(0.034, 0.046), V(0, 0.052)]), 16)
		"butter":
			_folded(k, "gd.pear", 0.12, 0.10, 0.006)
			k.push(k.at(Vector3(0, 0.006, 0)))
			k.bx("m.days", -0.036, 0, -0.028, 0.036, 0.034, 0.028, 0.008)
			k.pop()
		"tea":
			k.bx("m.beam", -0.095, 0, -0.065, 0.095, 0.034, 0.065, 0.005)
			k.lathe("m.beam", PackedVector2Array([V(0.040, 0.034), V(0.040, 0.037), V(0.034, 0.037), V(0.034, 0.0352), V(0, 0.0352)]), 20)
			k.bx("c.maro", -0.012, -0.001, -0.066, 0.012, 0.0355, 0.066)
		"apricots":
			for j in 9:
				k.push(k.at(Vector3(0.026 * (j % 3 - 1) + 0.004 * sin(j * 2.0), 0.012 * (j / 5), 0.024 * (j / 3 - 1)), j * 1.7))
				k.ball("c.saff", Vector3(0, 0.009, 0), 0.016, 8, 0.55)
				k.pop()
		"cheese":
			var p := PackedVector3Array()
			for j in 13:
				var a := TAU * j / 12.0
				var c := Vector3(cos(a) * 0.052, 0.010, sin(a) * 0.044)
				p.append(c)
				if j < 12:
					k.push(k.at(c, -a))
					k.bx("m.white", -0.009, -0.010, -0.009, 0.009, 0.010, 0.009, 0.003)
					k.pop()
			k.tube("m.rope", p, 0.0016, 4)
		"honey":
			k.lathe("m.pot", PackedVector2Array([V(0, 0), V(0.036, 0), V(0.050, 0.024), V(0.050, 0.058), V(0.038, 0.076), V(0.040, 0.084)]), 20)
			k.lathe("c.white", PackedVector2Array([V(0.046, 0.070), V(0.043, 0.086), V(0.034, 0.092), V(0, 0.094)]), 16)
			_ringed(k, "m.rope", Vector3(0, 0.077, 0), 0.042, 0.0026, 18)
		"herbs":
			for j in 16:
				var a := j * 2.4
				var r := 0.012 * sqrt(j / 16.0)
				k.tube("m.reed", PackedVector3Array([Vector3(-0.10, 0.014 + r * cos(a), r * sin(a)), Vector3(0, 0.014 + r * cos(a), r * sin(a)), Vector3(0.12 + 0.02 * sin(j * 3.0), 0.016 + 2.2 * r * cos(a), 2.6 * r * sin(a))]), PackedFloat32Array([0.0018, 0.002, 0.006]), 5)
			var p := PackedVector3Array()
			for j in 11:
				p.append(Vector3(-0.02, 0.014 + 0.016 * cos(TAU * j / 10.0), 0.016 * sin(TAU * j / 10.0)))
			k.tube("m.rope", p, 0.0024, 5)
		"lamp":
			k.lathe("m.brass2", PackedVector2Array([V(0, 0), V(0.032, 0), V(0.033, 0.005), V(0.014, 0.012), V(0.009, 0.026), V(0.014, 0.036), V(0.034, 0.050), V(0.042, 0.072), V(0.042, 0.072), V(0.038, 0.072), V(0.030, 0.056), V(0, 0.050)]), 24)
			k.lathe("m.days", PackedVector2Array([V(0.037, 0.068), V(0, 0.070)]), 18)
			k.tube("c.dark", PackedVector3Array([Vector3(0, 0.066, 0), Vector3(0.001, 0.080, 0)]), 0.0018, 5)
		"incense":
			for j in 12:
				k.tube("m.beam", PackedVector3Array([Vector3(-0.12, 0.003 + 0.0035 * (j / 5), 0.0036 * (j % 5) - 0.007), Vector3(0.12, 0.003 + 0.0035 * (j / 5), 0.0036 * (j % 5) - 0.007)]), 0.0016, 4)
			k.bx("c.maro", -0.03, -0.001, -0.011, 0.03, 0.0125, 0.011, 0.003)
		"beads":
			for j in 54:
				var t := TAU * j / 54.0
				var c := Vector3(cos(t) * (0.058 + 0.012 * sin(t * 3.0)), 0.004, sin(t) * (0.044 + 0.010 * cos(t * 2.0)))
				k.ball("m.maho" if j % 27 else "m.gilt", c, 0.0042 if j % 27 else 0.0062, 6)
			k.tube("c.maro", PackedVector3Array([Vector3(0.060, 0.004, 0), Vector3(0.090, 0.003, 0.010), Vector3(0.110, 0.002, 0.004)]), 0.003, 5)
		"handwheel":
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0.02, 0.034, 0)))
			k.lathe("m.gilt2", PackedVector2Array([V(0, -0.012), V(0.010, -0.010), V(0.030, -0.004), V(0.034, 0.0), V(0.032, 0.004), V(0.032, 0.056), V(0.034, 0.060), V(0.030, 0.064), V(0.010, 0.072), V(0.005, 0.088), V(0, 0.092)]), 24)
			k.lathe("m.brass", PackedVector2Array([V(0.0325, 0.018), V(0.0345, 0.020), V(0.0325, 0.022)]), 24)
			k.lathe("m.brass", PackedVector2Array([V(0.0325, 0.038), V(0.0345, 0.040), V(0.0325, 0.042)]), 24)
			k.tube("m.maho", PackedVector3Array([Vector3(0, -0.010, 0), Vector3(0, -0.17, 0)]), PackedFloat32Array([0.008, 0.010]), 10, true)
			k.pop()
			k.tube("m.brass", PackedVector3Array([Vector3(-0.012, 0.066, 0.0), Vector3(-0.012, 0.050, 0.044), Vector3(-0.012, 0.010, 0.052)]), 0.0014, 4)
			k.ball("m.brass", Vector3(-0.012, 0.007, 0.052), 0.007, 8)
		"flag":
			_folded(k, "c.saff", 0.16, 0.14, 0.012)
			k.tube("m.rope", PackedVector3Array([Vector3(-0.08, 0.013, -0.06), Vector3(0.05, 0.015, -0.055), Vector3(0.10, 0.004, -0.03), Vector3(0.12, 0.003, 0.03)]), 0.0024, 5)
		"grain":
			_page(k, "m.parch", 0.05, 0.05)
			k.ball("m.days", Vector3(0, 0.0022, 0), 0.0012, 6)
		"vial":
			k.lathe("glass", PackedVector2Array([V(0, 0), V(0.012, 0), V(0.013, 0.003), V(0.013, 0.050), V(0.008, 0.058), V(0.008, 0.066)]), 16)
			k.lathe("m.days", PackedVector2Array([V(0, 0.002), V(0.0118, 0.002), V(0.0118, 0.028), V(0, 0.032)]), 14)
			k.lathe("m.rope", PackedVector2Array([V(0.0075, 0.060), V(0.009, 0.074), V(0, 0.075)]), 12)
		"chip":
			k.push(k.at(Vector3.ZERO, 0.6))
			k.taper("m.white", PackedVector2Array([V(-0.040, -0.020), V(0.030, -0.028), V(0.044, 0.010), V(-0.010, 0.030)]), 0.0, PackedVector2Array([V(-0.026, -0.010), V(0.018, -0.018), V(0.028, 0.004), V(-0.006, 0.018)]), 0.026, {})
			k.pop()
		"key":
			k.tube("m.brass", PackedVector3Array([Vector3(-0.030, 0.006, 0), Vector3(0.070, 0.006, 0)]), 0.0046, 8, true)
			_ringed(k, "m.brass", Vector3(-0.052, 0.006, 0), 0.022, 0.0038, 24)
			for j in 4:
				var a := PI * j / 4.0
				k.tube("m.brass", PackedVector3Array([Vector3(-0.052 + 0.021 * cos(a), 0.006, 0.021 * sin(a)), Vector3(-0.052 - 0.021 * cos(a), 0.006, -0.021 * sin(a))]), 0.0022, 5)
			for j in 7:
				var x := 0.030 + 0.0056 * j
				k.bx("m.brass", x, 0.003, 0.0, x + 0.003, 0.009, 0.012 + 0.004 * ((j * 5) % 3), 0.0005)
		"stave":
			k.tube("m.pale", PackedVector3Array([Vector3(-0.50, 0.016, 0.0), Vector3(-0.20, 0.014, 0.010), Vector3(0.20, 0.014, 0.010), Vector3(0.52, 0.016, -0.022)]), PackedFloat32Array([0.0145, 0.0145, 0.014, 0.010]), 8, true)
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-0.235, 0.015, 0.008)))
			k.lathe("m.timb", PackedVector2Array([V(0.014, -0.004), V(0.036, -0.004), V(0.038, 0.0), V(0.036, 0.004), V(0.014, 0.004)]), 20)
			k.pop()
		"soap":
			k.bx("m.days", -0.040, 0, -0.026, 0.040, 0.026, 0.026, 0.008)
			k.bx("m.rope", -0.044, 0.010, -0.004, 0.044, 0.014, 0.004, 0.001)
