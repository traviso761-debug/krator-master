extends RefCounted
## WHAT CAN BE TAKEN in the House of the Ninth Spoke, what one arrives with, and how each thing looks in the hand. Where they lie and what the chests hold
## stands with the rooms (each zone's builder: LIES, HOLDS). A thing marked `hot` is the house's: the balance in the Counting House knows (PLAN.md, T6).
## The chests, the drawers and the hands that lay things out are the Sanctum's (sanctum/sn_goods.gd), in this house's black.

const Kit := preload("res://sanctum/sn_kit.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Words := preload("res://black_ninth/bn_words.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")

const PRE := "bn_"
const KEYS := ["wood", "woods", "blk.h", "obs", "brass", "brz", "gilt", "iron", "parch", "musl", "velv", "felt", "dam", "page.f", "page.h", "page.d", "brzb"]
const BROUGHT := ["bn_strip", "bn_cord", "bn_bowl"]
static var ITEMS := _items()

## [id, name, kg, category, stuff, how many to a place, what is said of it, hot, {title, pages, note}]
const LIST := [
	["strip", "strip of black yak hair", 0.02, "goods", "cloth", 1, "It is worn on the left sleeve. It says that the Sixth has been paid. It does not say by whom.", false],
	["cord", "cord of eight threads", 0.01, "goods", "cloth", 1, "Eight colours and a black core. Each storey of the tower has a hook for one of them. It is cheaper than a leg.", false],
	["bowl", "pilgrim's bowl", 0.15, "goods", "wood", 1, "Birch, turned the usual way. One holds it out. Here it is the bowl that gives.", false],
	["qud", "qud", 0.004, "goods", "metal", 60, "Four grams, from the Mint at Gihon. Fifty-four of them are a day's work, or were until the last issue.", false],
	["tally", "black tally, split", 0.03, "goods", "wood", 4, "Half of it. The other half hangs at the gate, and they fit. Nobody who carries one is touched.", true],
	["tea", "brick of black tea", 1.0, "goods", "food", 4, "The Viridian Order's, from the spring carts. Somebody has shaved off the stamp, and somebody else has stamped it again.", true],
	["salt", "cake of salt", 0.5, "goods", "food", 6, "Sixty to a yak. The yaks were given back.", true],
	["powder", "horn of powder", 0.4, "goods", "bone", 3, "Coarse grain. It is kept away from the lamps by a rule that is broken every evening.", true],
	["gunlock", "gunlock", 0.6, "goods", "metal", 2, "Oiled, wrapped, never fitted to anything. In this valley the iron is worth more than whoever carries it.", true],
	["caltrop", "caltrop", 0.05, "goods", "metal", 12, "However it falls there is a point up. The novices are made to string them for beads.", true],
	["smoke", "smoke pot", 0.5, "goods", "clay", 3, "Dung, resin, saltpetre. It is thrown behind one, and one does not look round.", true],
	["hook", "hook and line", 1.8, "goods", "metal", 1, "Forty metres of black yak hair. It has been let down every wall in Strongbow at one time or another.", true],
	["needles", "paper of needles", 0.01, "goods", "metal", 4, "Nine, and one is always missing.", true],
	["face", "porcelain face", 0.35, "goods", "clay", 1, "Number 61. It is nobody. That is much harder to make than somebody.", true],
	["beard", "false beard", 0.04, "goods", "cloth", 1, "Yak, dressed and curled. The Third Secretary of the Mint wore this one for two years. His wife never said a word.", true],
	["kohl", "pot of kohl", 0.05, "goods", "clay", 2, "Soot and fat. The same soot falls on people at the gate.", true],
	["pass", "pass to Kirstabal", 0.01, "goods", "paper", 2, "The seal is better than the real one. They have been asked to make it worse.", true, {"title": "A pass", "pages": ["LET THE BEARER GO BY.\n\nHe is a seller of tin spoons, he has one bad eye, and he has paid at every gate from here to the river.\n\nGiven at the Turquoise Hall, under the Seal."], "note": "The bad eye is a kindness. Whoever wears this pass has to remember only one thing."}],
	["die", "half of a die", 0.9, "goods", "metal", 1, "The reverse of a qud, in steel, cracked at the rim. Gihon wrote to say that it could not be missing.", true],
	["glass", "reading glass", 0.08, "goods", "metal", 1, "It belonged to a History Monk. He could tell a true page from a false one by its smell, so he did not mind.", true],
	["ink", "stick of ink", 0.04, "goods", "stone", 4, "Pine soot, eleven years old. They age it. A new ink on an old page is what hanged the last one.", true],
	["leaf", "leaf cut from a book", 0.01, "goods", "paper", 3, "Cut with a warm knife. The book does not know.", true, {"title": "From “The Lives of the Eight”", "pages": ["…and when he had gathered the eight lights he laid them one upon another, and there was one light, and it was white, and everyone was satisfied.\n\nBut the Ninth was a dyer's daughter, and she said: “Now do it with dyes.”"], "note": "They cut this out of every copy they could reach. I do not know why one should burn it. It is the only joke in the book."}],
	["sleep", "vial, blue wax", 0.06, "goods", "glass", 2, "Two drops and one sleeps. Four, and one is said to have slept.", true],
	["cure", "vial, white wax", 0.06, "goods", "glass", 2, "It undoes the green one. It is not kept beside the green one, and nobody will mention it.", true],
	["bane", "vial, green wax", 0.06, "goods", "glass", 2, "It tastes of nothing at all. The tea was chosen because it does not.", true],
	["cup", "tea cup", 0.12, "goods", "clay", 2, "One of eight. The ninth has a hair in the glaze, and is the host's.", true],
	["dumpling", "dumpling", 0.06, "goods", "food", 6, "Yak and onion. The cook has never been asked what he did before.", false],
	["apricots", "dried apricots", 0.1, "goods", "food", 4, "From Longsong, by way of somebody.", false],
	["candle", "tallow candle", 0.08, "goods", "wood", 6, "It smells of sheep, and so does the wall behind it.", false],
	["lamp", "butter lamp", 0.3, "goods", "metal", 1, "One of a thousand and eight. They are counted on *Sanḍē*, and it is always a thousand and seven.", true],
	["incense", "cone of incense", 0.02, "goods", "wood", 8, "Juniper, and something that is not juniper.", false],
	["bell", "camel's bell", 0.4, "goods", "metal", 1, "Its camel was called Patience. That is all that is known of the caravan.", true],
	["keys", "ring of keys", 0.35, "goods", "metal", 1, "Eleven keys, to doors that are not in this house. People do lock up before they are robbed.", true],
	["cellkey", "key to the Charity", 0.06, "goods", "metal", 1, "It opens all eight cells. The ninth has no door.", true],
	["pin", "black pin", 0.01, "goods", "metal", 9, "There are forty on his table. Each is somebody who does not know that he is one.", true],
	["unworn", "unworn qud", 0.004, "goods", "metal", 1, "Struck in the year he was put out of his Order. It has never been paid to anybody.", true],
	["splinter", "splinter of glass", 0.02, "goods", "glass", 1, "It fell from the crystal. It still does it.", true],
	["shoe", "left shoe", 0.3, "goods", "leather", 1, "He went home in the right one.", false],
	["camel", "felt camel", 0.1, "goods", "cloth", 1, "Not in the book. It was in the pocket of a coat, and I have not found the right column for it.", true],
	["letter", "letter, not sent", 0.01, "goods", "paper", 1, "Written on the back of a bill for salt.", true, {"title": "To the Prior of the House of Annals, Erewhon", "pages": ["Reverend Father,\n\nI am the novice who went with the second cart. I am well. I am given ink.\n\nI understand from the state of the seal that my first eleven letters have arrived.\n\nPlease do not trouble about the ransom. It has gone up every year with the price of paper, and I set the price of paper."], "note": "It was not to be read. But then nothing here is."}],
	["dice", "pair of dice", 0.02, "goods", "bone", 1, "They are perfectly honest. It was thought a better joke.", true],
	["scarf", "turquoise scarf", 0.05, "goods", "cloth", 2, "Silk of the Iridescent. It is another colour to whoever sees one leave.", true],
	["weight", "brass weight", 0.2, "goods", "metal", 3, "It says a fifth. It is a sixth.", true],
	["handwheel", "hand wheel", 0.3, "goods", "wood", 1, "It goes round the other way. It is the same prayer. It arrives from behind.", true],
	["nail", "square nail", 0.01, "goods", "metal", 1, "Out of the black sand. There are eight in the scabbard over the north door, and a ninth hole.", true],
	["belt", "belt, black", 0.2, "goods", "cloth", 1, "It was undyed when it was given out. Nobody has dyed it.", false],
	["badge", "badge of the Road", 0.12, "goods", "metal", 1, "Brass, and polished on both sides. Whoever wears it may stop a cart. It does not say what he is to do then.", false],
	["quill", "black thorn", 0.04, "goods", "bone", 9, "It has been shed, not broken. It is as long as a finger and has never been blunt. One has met it upstairs, in the map, and in the beads.", false],
	["ninth", "phial of the ninth", 0.06, "goods", "glass", 3, "A black that nothing comes back from. It stands a little higher on the side that one is not looking at.", true],
	["prism", "prism of the Rainbow Temple", 14.0, "goods", "glass", 1, "Three sides, as long as a child, and it weighs as much as the child and not as much as the glass. Warm. It hums on one note, and the note is lower the farther down one carries it.", true],
	["twigs", "bundle of twigs", 0.25, "goods", "wood", 1, "For the broom. He cuts them himself.", false],
]


static func _items() -> Dictionary:
	var out := {}
	for q: Array in LIST:
		out[PRE + str(q[0])] = {"n": q[1], "kg": q[2], "cat": q[3], "mat": q[4], "stack": q[5], "say": q[6], "hot": q[7]}
		if q.size() > 8:
			out[PRE + str(q[0])]["read"] = q[8]
	return out


static func hot(inv: RefCounted) -> int:
	var n := 0
	for id: String in ITEMS:
		if bool(ITEMS[id]["hot"]):
			n += int(inv.call("count", id))
	return n


static func materials(mats: Object) -> void:
	Goods.materials(mats)
	BnMats.materials(mats)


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
		holds.append(q.merged({"p": [p.x, p.y, p.z]}, true))      # (the Sanctum's own table has its places as lists)
	Goods.furnish_list(z, holds)
	for q: Array in Words.table(id, "LIES", []):      # [what, x, y, z, yaw, what is under its name, how many]
		lay(z, PRE + str(q[0]), int(q[6]) if q.size() > 6 else 1, Vector3(q[1], q[2], q[3]), deg_to_rad(float(q[4])), str(q[5]) if q.size() > 5 else "")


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


static func _vial(k: Kit, wax: String) -> void:
	k.lathe("obs", PackedVector2Array([V(0, 0), V(0.016, 0), V(0.019, 0.004), V(0.019, 0.046), V(0.012, 0.058), V(0.007, 0.064), V(0.007, 0.078)]), 14)
	k.lathe(wax, PackedVector2Array([V(0.010, 0.070), V(0.011, 0.080), V(0.008, 0.087), V(0, 0.088)]), 10)
	k.lathe("parch", PackedVector2Array([V(0.0196, 0.014), V(0.0196, 0.036)]), 14)


static func _page(k: Kit, key: String, w: float, d: float, n := 1) -> void:
	for j in n:
		k.push(k.at(Vector3(0.002 * j, 0.0015 * j, 0.001 * j), 0.05 * j))
		k.panel(key, Vector3(-w * 0.5, 0.001, d * 0.5), Vector3(w * 0.5, 0.001, d * 0.5), Vector3(w * 0.5, 0.001, -d * 0.5), Vector3(-w * 0.5, 0.001, -d * 0.5), Vector3.UP)
		k.quad("parch", Vector3(-w * 0.5, 0, d * 0.5), Vector3(w * 0.5, 0, d * 0.5), Vector3(w * 0.5, 0, -d * 0.5), Vector3(-w * 0.5, 0, -d * 0.5), Vector3.DOWN)
		k.pop()


static func _coin(k: Kit, y := 0.0, x := 0.0, z := 0.0, key := "n.gilt") -> void:
	k.push(k.at(Vector3(x, y, z)))
	k.lathe(key, PackedVector2Array([V(0, 0), V(0.0115, 0), V(0.0125, 0.0004), V(0.0125, 0.0016), V(0.0115, 0.002), V(0.0105, 0.0016), V(0.004, 0.0016), V(0.003, 0.0022), V(0, 0.0022)]), 18)
	k.pop()


static func draw(id: String, k: Kit) -> void:
	match id:
		"strip":
			var a := PackedVector3Array()
			for j in 9:
				a.append(Vector3(-0.09 + 0.0225 * j, 0.004 + 0.003 * sin(j * 1.3), 0.012 * sin(j * 0.9)))
			for s: float in [-0.007, 0.0, 0.007]:
				var b := PackedVector3Array()
				for p: Vector3 in a:
					b.append(p + Vector3(0, 0.001 * sin(p.x * 90.0 + s * 300.0), s))
				k.tube("c.fur", b, 0.0045, 5, true)
		"cord":
			for j in 9:
				var h: String = (["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"] + ["black"])[j]
				var p := PackedVector3Array()
				for q in 25:
					var t := q / 24.0
					var a := t * TAU * 1.35
					var r := 0.036 - 0.010 * t
					var w := TAU * j / 9.0 + t * 26.0
					p.append(Vector3(cos(a) * (r + 0.0032 * cos(w)), 0.0045 + 0.004 * t + 0.0032 * sin(w), sin(a) * (r + 0.0032 * cos(w))))
				k.tube("c." + h, p, 0.0017, 4)
		"bowl":
			k.lathe("n.pale", PackedVector2Array([V(0, 0), V(0.034, 0), V(0.036, 0.006), V(0.060, 0.020), V(0.074, 0.052), V(0.074, 0.052), V(0.069, 0.052), V(0.056, 0.024), V(0.030, 0.012), V(0, 0.010)]), 24)
		"qud": _coin(k)
		"unworn": _coin(k, 0, 0, 0, "gilt.t")
		"tally":
			k.bx("n.tar", -0.055, 0, -0.012, 0.055, 0.008, 0.010, 0.0015)
			for j in 7:
				k.bx("n.pale", -0.044 + 0.014 * j, 0.006, 0.002, -0.041 + 0.014 * j, 0.0084, 0.0101, 0.0)
			k.tube("c.fur", PackedVector3Array([Vector3(0.050, 0.005, 0), Vector3(0.066, 0.004, 0.006), Vector3(0.078, 0.002, 0.0)]), 0.0022, 5)
		"tea":
			k.bx("n.cinder", -0.095, 0, -0.065, 0.095, 0.034, 0.065, 0.005)
			k.lathe_at("n.cinder", V(0, 0), PackedVector2Array([V(0.040, 0.034), V(0.040, 0.037), V(0.034, 0.037), V(0.034, 0.0352), V(0, 0.0352)]), 20)
			k.bx("c.crimson", -0.012, -0.001, -0.066, 0.012, 0.0355, 0.066)
		"salt":
			k.lathe("n.white", PackedVector2Array([V(0, 0), V(0.058, 0), V(0.066, 0.010), V(0.066, 0.038), V(0.056, 0.050), V(0, 0.052)]), 11)
		"powder":
			var p := PackedVector3Array()
			var r := PackedFloat32Array()
			for j in 11:
				var t := j / 10.0
				p.append(Vector3(-0.10 + 0.20 * t, 0.034 + 0.030 * sin(t * PI), 0.020 * cos(t * PI)))
				r.append(lerpf(0.034, 0.011, t))
			k.tube("n.tooth", p, r, 12, true)
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(-0.098, 0.034, 0.020)))
			k.lathe("n.gilt2", PackedVector2Array([V(0.036, -0.004), V(0.036, 0.006), V(0.0, 0.010)]), 14)
			k.pop()
			k.ball("n.gilt", Vector3(0.106, 0.034, -0.020), 0.013, 9)
		"gunlock":
			k.bx("n.iron", -0.070, 0, -0.014, 0.060, 0.008, 0.016, 0.003)
			k.tube("n.iron", PackedVector3Array([Vector3(0.020, 0.008, 0.0), Vector3(0.024, 0.030, -0.004), Vector3(0.006, 0.046, -0.010), Vector3(-0.012, 0.040, -0.012)]), PackedFloat32Array([0.006, 0.005, 0.005, 0.006]), 7, true)
			k.tube("n.gilt", PackedVector3Array([Vector3(-0.040, 0.008, 0), Vector3(-0.044, 0.022, 0), Vector3(-0.034, 0.034, 0)]), 0.004, 6, true)
			k.lathe_at("n.brz", V(0.020, 0.0), PackedVector2Array([V(0.011, 0.008), V(0.011, 0.013), V(0, 0.014)]), 12)
			k.bx("c.sack", -0.078, -0.002, -0.022, -0.030, 0.003, 0.024, 0.001)
		"caltrop":
			for d: Vector3 in [Vector3(0, 1, 0), Vector3(0.94, -0.33, 0), Vector3(-0.47, -0.33, 0.82), Vector3(-0.47, -0.33, -0.82)]:
				k.tube("n.iron", PackedVector3Array([Vector3.ZERO, d * 0.020, d * 0.040]), PackedFloat32Array([0.006, 0.0045, 0.0006]), 6)
		"smoke":
			k.lathe("n.bas", PackedVector2Array([V(0, 0), V(0.030, 0), V(0.052, 0.022), V(0.055, 0.048), V(0.040, 0.076), V(0.020, 0.086), V(0.022, 0.096), V(0.022, 0.096), V(0.012, 0.096), V(0, 0.094)]), 18)
			k.tube("n.rope", PackedVector3Array([Vector3(0, 0.092, 0), Vector3(0.010, 0.112, 0.004), Vector3(0.030, 0.116, 0.010)]), 0.004, 6, true)
			_ringed(k, "n.ropek", Vector3(0, 0.060, 0), 0.052, 0.004)
		"hook":
			for j in 5:
				_ringed(k, "n.ropek", Vector3(0.004 * (j % 2), 0.012 + 0.016 * (j / 2), 0.0), 0.115 - 0.012 * (j % 3), 0.009, 24)
			for j in 3:
				var a := TAU * j / 3.0
				var d := Vector3(cos(a), 0, sin(a))
				k.tube("n.iron", Kit.bend(PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 0.13, 0), d * 0.065 + Vector3(0, 0.135, 0), d * 0.075 + Vector3(0, 0.085, 0)]), 0.025, 4), 0.006, 7, true)
			_ringed(k, "n.iron", Vector3(0, 0.040, 0), 0.014, 0.004, 14, true)
		"needles":
			_page(k, "parch", 0.050, 0.074)
			for j in 8:
				k.tube("n.blade2", PackedVector3Array([Vector3(-0.018 + 0.005 * j, 0.0024, -0.026), Vector3(-0.018 + 0.005 * j, 0.0024, 0.024)]), 0.0007, 4)
		"face":
			(load("res://black_ninth/bn_sculpt.gd") as Script).call("lay", k, "face", {"skin": "s.porc", "tie": "s.black"}, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.01, 0)))      # (on its back; as large as a face)
		"beard":
			for j in 24:
				var x := (j - 11.5) * 0.0075
				var l := 0.115 - 7.0 * x * x
				k.tube("c.fur", PackedVector3Array([Vector3(x, 0.006, -0.030 + 3.0 * x * x), Vector3(x * 0.86, 0.012, 0.020), Vector3(x * 0.45, 0.004, -0.02 + l)]), PackedFloat32Array([0.0060, 0.0065, 0.001]), 5)
		"kohl":
			k.lathe("n.gilt2", PackedVector2Array([V(0, 0), V(0.020, 0), V(0.024, 0.010), V(0.021, 0.028), V(0.021, 0.028), V(0.018, 0.028), V(0.018, 0.022), V(0, 0.022)]), 16)
			k.lathe("blk", PackedVector2Array([V(0.018, 0.0235), V(0, 0.0245)]), 12)
			k.tube("n.tooth", PackedVector3Array([Vector3(0, 0.024, 0), Vector3(0.022, 0.050, 0.006)]), 0.0016, 5)
		"pass", "leaf", "letter":
			_page(k, {"pass": "page.f", "leaf": "page.b", "letter": "page.h"}[id], 0.115, 0.165)
			if id == "pass":
				k.push(k.at(Vector3(0.032, 0.001, 0.055)))
				k.lathe("l.crimson", PackedVector2Array([V(0.014, 0), V(0.013, 0.004), V(0.008, 0.005), V(0, 0.004)]), 14)
				k.pop()
		"die":
			k.lathe("n.blade2", PackedVector2Array([V(0, 0), V(0.020, 0), V(0.022, 0.006), V(0.022, 0.056), V(0.018, 0.062), V(0.0135, 0.062), V(0.0135, 0.062), V(0.0125, 0.0608), V(0, 0.0608)]), 20)
		"glass":
			_ringed(k, "n.gilt", Vector3(0, 0.005, -0.020), 0.032, 0.0036, 28)
			k.push(k.at(Vector3(0, 0.004, -0.020)))
			k.lathe("frost", PackedVector2Array([V(0.031, 0), V(0.016, 0.0035), V(0, 0.0045)]), 24)
			k.pop()
			k.tube("n.lac", PackedVector3Array([Vector3(0, 0.005, 0.014), Vector3(0, 0.005, 0.080)]), 0.0056, 8, true)
		"ink":
			k.bx("blk.h", -0.045, 0, -0.011, 0.045, 0.012, 0.011, 0.002)
			k.bx("n.giltb", -0.030, 0.0118, -0.006, 0.026, 0.0126, 0.006)
		"sleep": _vial(k, "l.blue")
		"cure": _vial(k, "n.white")
		"bane": _vial(k, "l.green")
		"cup":
			k.lathe("t.green", PackedVector2Array([V(0, 0), V(0.018, 0), V(0.018, 0.005), V(0.030, 0.014), V(0.040, 0.044), V(0.040, 0.044), V(0.037, 0.044), V(0.027, 0.016), V(0, 0.010)]), 22)
		"dumpling":
			k.lathe("n.wax", PackedVector2Array([V(0, 0), V(0.024, 0.002), V(0.030, 0.012), V(0.024, 0.026), V(0.010, 0.034), V(0.006, 0.040), V(0, 0.038)]), 9)
		"apricots":
			for j in 7:
				var a := j * 2.4
				k.ball("l.saffron", Vector3(cos(a) * 0.022 * (j % 3), 0.007 + 0.008 * float(j > 4), sin(a) * 0.022 * (j % 3)), 0.013, 8, 0.55)
		"candle":
			k.lathe("n.wax", PackedVector2Array([V(0, 0), V(0.014, 0), V(0.013, 0.10), V(0.010, 0.106), V(0, 0.102)]), 11)
			k.tube("blk", PackedVector3Array([Vector3(0, 0.10, 0), Vector3(0.002, 0.116, 0)]), 0.0012, 4)
		"lamp":
			k.lathe("n.gilt2", PackedVector2Array([V(0, 0), V(0.034, 0), V(0.034, 0.008), V(0.012, 0.022), V(0.010, 0.040), V(0.020, 0.046), V(0.040, 0.066), V(0.046, 0.090), V(0.046, 0.090), V(0.041, 0.090), V(0.036, 0.074), V(0, 0.070)]), 18)
			k.lathe("n.wax", PackedVector2Array([V(0.040, 0.080), V(0, 0.083)]), 14)
		"incense":
			k.lathe("n.straw", PackedVector2Array([V(0, 0), V(0.010, 0), V(0.001, 0.030), V(0, 0.030)]), 10)
		"bell":
			k.lathe("n.brz", PackedVector2Array([V(0.042, 0), V(0.044, 0.006), V(0.036, 0.018), V(0.030, 0.060), V(0.016, 0.078), V(0, 0.082)]), 20)
			_ringed(k, "n.brz", Vector3(0, 0.094, 0), 0.012, 0.003, 14, true)
			k.tube("c.crimson", PackedVector3Array([Vector3(0, 0.104, 0), Vector3(0.020, 0.112, 0.010), Vector3(0.048, 0.080, 0.018), Vector3(0.060, 0.010, 0.020)]), 0.005, 6)
		"keys", "cellkey":
			_ringed(k, "n.iron", Vector3(0, 0.004, 0), 0.034 if id == "keys" else 0.014, 0.0028, 22)
			for j in (11 if id == "keys" else 1):
				var a := 0.42 * j + 0.5
				k.push(k.at(Vector3(cos(a) * 0.036, 0.002 + 0.0012 * j, sin(a) * 0.036), -a))
				k.tube("n.iron" if j % 3 else "n.gilt", PackedVector3Array([Vector3(0, 0, 0), Vector3(0.050 + 0.004 * (j % 4), 0, 0)]), 0.0024, 6, true)
				k.bx("n.iron" if j % 3 else "n.gilt", 0.040, -0.002, 0.0, 0.052, 0.002, 0.012, 0.0005)
				k.pop()
		"pin":
			k.tube("n.iron", PackedVector3Array([Vector3(-0.030, 0.003, 0), Vector3(0.018, 0.0045, 0)]), PackedFloat32Array([0.0004, 0.0012]), 5)
			k.ball("obs", Vector3(0.021, 0.005, 0), 0.005, 9)
		"splinter":
			k.prism("frost", PackedVector2Array([V(-0.034, -0.006), V(0.026, -0.008), V(0.036, 0.002), V(-0.010, 0.011)]), 0.0, 0.010, {"bot": true})
		"shoe":
			(load("res://black_ninth/bn_props.gd") as Script).call("shoe", k, 0, "n.hide")
		"camel":
			k.ball("c.wool", Vector3(0, 0.050, 0), 0.030, 10, 0.72)
			for x: float in [-0.014, 0.014]:
				k.ball("c.wool", Vector3(x, 0.072, 0), 0.012, 8)
				for z: float in [-0.010, 0.010]:
					k.tube("c.wool", PackedVector3Array([Vector3(x * 1.3, 0.042, z), Vector3(x * 1.4, 0.0, z)]), 0.0056, 6, true)
			k.tube("c.wool", PackedVector3Array([Vector3(0.024, 0.052, 0), Vector3(0.042, 0.060, 0), Vector3(0.044, 0.086, 0), Vector3(0.060, 0.090, 0)]), PackedFloat32Array([0.010, 0.008, 0.007, 0.008]), 7, true)
			k.bx("c.crimson", -0.010, 0.050, -0.0285, 0.010, 0.074, 0.0285, 0.002)
		"dice":
			for q: Array in [[-0.012, 0.0, 0.3], [0.012, 0.006, -0.5]]:
				k.push(k.at(Vector3(q[0], 0, q[1]), q[2]))
				k.bx("n.tooth", -0.0075, 0, -0.0075, 0.0075, 0.015, 0.0075, 0.0015)
				for e: Array in [[0.0, 0.0], [-0.004, -0.004], [0.004, 0.004]]:
					k.lathe_at("blk", V(e[0], e[1]), PackedVector2Array([V(0.0012, 0.0148), V(0, 0.0154)]), 6)
				k.pop()
		"nail":
			k.push(Transform3D(Basis(Vector3.BACK, 0.10), Vector3(-0.026, 0.004, 0)))
			k.bx("n.iron", 0.0, -0.0020, -0.0020, 0.030, 0.0020, 0.0020, 0.0004)
			k.bx("n.iron", 0.030, -0.0013, -0.0013, 0.056, 0.0013, 0.0013, 0.0004)
			k.bx("n.iron", -0.004, -0.0062, -0.0062, 0.0, 0.0062, 0.0062, 0.0014)
			k.pop()
		"belt":
			for j in 7:
				var r := 0.052 - 0.0062 * j
				k.lathe("c.black", PackedVector2Array([V(r, 0.0), V(r + 0.0052, 0.002), V(r + 0.0052, 0.038), V(r, 0.040), V(r, 0.0)]), 26)
			k.bx("c.black", 0.052, 0.001, -0.004, 0.128, 0.039, 0.003, 0.002)
			for j in 9:
				k.tube("c.black", PackedVector3Array([Vector3(0.127, 0.004 + 0.004 * j, 0), Vector3(0.144, 0.003 + 0.0042 * j, 0.004 * sin(j * 2.0))]), 0.0012, 4)
		"badge":      # a milestone, and a dot for each of the eight one has to stand by
			k.lathe("n.brz", PackedVector2Array([V(0.0, 0.0), V(0.040, 0.0), V(0.043, 0.002), V(0.043, 0.005), V(0.040, 0.0062), V(0.0365, 0.0045), V(0.0, 0.0045)]), 30)
			k.prism("n.brz", PackedVector2Array([V(-0.0085, 0.016), V(-0.0085, -0.010), V(-0.0055, -0.0155), V(0.0, -0.0175), V(0.0055, -0.0155), V(0.0085, -0.010), V(0.0085, 0.016)]), 0.0045, 0.0072, {"top": true})
			for j in 8:
				var a := TAU * (j + 0.5) / 8.0
				k.lathe_at("n.brz", V(sin(a) * 0.029, cos(a) * 0.029), PackedVector2Array([V(0.0022, 0.0045), V(0.0016, 0.0058), V(0.0, 0.0062)]), 7)
		"scarf":
			for j in 4:
				k.bx("c.turquoise", -0.07 + 0.004 * j, 0.006 * j, -0.045 + 0.003 * j, 0.07 - 0.003 * j, 0.006 * j + 0.0056, 0.045 - 0.002 * j, 0.0024)
		"weight":
			k.lathe("n.gilt", PackedVector2Array([V(0, 0), V(0.019, 0), V(0.021, 0.004), V(0.017, 0.030), V(0.009, 0.036), V(0.012, 0.042), V(0.008, 0.050), V(0, 0.051)]), 16)
		"handwheel":
			k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 0.034, 0)))
			k.lathe("n.pale", PackedVector2Array([V(0, 0.0), V(0.009, 0.0), V(0.008, 0.10), V(0, 0.10)]), 10)
			k.lathe("n.mantra", PackedVector2Array([V(0.033, -0.062), V(0.033, -0.004)]), 20)
			k.lathe("n.gilt2", PackedVector2Array([V(0.033, -0.006), V(0.036, -0.006), V(0.036, 0.002), V(0.0, 0.002)]), 20)
			k.lathe("n.gilt2", PackedVector2Array([V(0, -0.090), V(0.010, -0.078), V(0.036, -0.068), V(0.036, -0.060), V(0.033, -0.060)]), 20)
			k.pop()
		"quill":
			var p := PackedVector3Array()
			var r := PackedFloat32Array()
			for j in 11:
				var t := j / 10.0
				p.append(Vector3(-0.062 + 0.124 * t, 0.0042 + 0.010 * t * t, 0.013 * t * t))
				r.append(0.0042 * pow(1.0 - t, 0.8) * (1.0 + 0.10 * float(j % 2)) + 0.0002)
			k.tube("obs", p, r, 7, true)
			k.ball("obs", Vector3(-0.0625, 0.0042, 0), 0.0050, 7, 0.8)
		"ninth":
			k.lathe("glass", PackedVector2Array([V(0, 0), V(0.022, 0), V(0.027, 0.006), V(0.027, 0.070), V(0.016, 0.088), V(0.010, 0.094), V(0.010, 0.108)]), 16)
			k.lathe("obs", PackedVector2Array([V(0, 0.002), V(0.020, 0.002), V(0.0245, 0.007), V(0.0245, 0.054), V(0.0225, 0.060), V(0.012, 0.0545), V(0, 0.052)]), 16)
			k.lathe("n.wax", PackedVector2Array([V(0.013, 0.102), V(0.0145, 0.116), V(0.010, 0.123), V(0, 0.124)]), 12)
		"prism":
			k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)).orthonormalized(), Vector3(0, 0.0755, 0)))
			var c := PackedVector2Array()
			for j in 3:
				c.append(V(cos(TAU * j / 3.0 + PI * 0.5), sin(TAU * j / 3.0 + PI * 0.5)) * 0.150)
			k.prism("glass", c, -0.28, 0.28, {"top": true, "bot": true})
			k.prism("glass", Kit.scaled(c, 0.55), -0.28, 0.28, {})
			k.pop()
		"twigs":
			for j in 22:
				var a := j * 2.399
				var r := 0.0035 * sqrt(float(j))
				k.tube("n.tar", PackedVector3Array([Vector3(-0.17 + 0.01 * (j % 3), 0.018 + cos(a) * r, sin(a) * r), Vector3(0.02, 0.018 + cos(a) * r * 1.1, sin(a) * r * 1.1), Vector3(0.18 - 0.012 * (j % 5), 0.018 + cos(a) * r * 2.4, sin(a) * r * 2.6)]), PackedFloat32Array([0.0028, 0.0022, 0.0009]), 4)
			_ringed(k, "n.rope", Vector3(0, 0, 0), 0.001, 0.001, 6)
			for x: float in [-0.06, 0.03]:
				k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0.018, 0)))
				k.lathe("n.rope", PackedVector2Array([V(0.0185, -0.006), V(0.0205, 0.0), V(0.0185, 0.006)]), 12)
				k.pop()
