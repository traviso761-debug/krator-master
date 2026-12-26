extends RefCounted
## WHO WEARS WHAT (2026-12-26): the household's dress, by office. Pigments, not paints: madder, walnut, indigo, weld, soot, wool as it comes off the sheep. A house of
## five hundred dresses its people alike where it pays for the cloth (grey wool and a madder sash above stairs, undyed below them, black and white in the Dome) and
## leaves them alone where it does not. The cuts are tools/make_folk.py's COSTUMES, the stuffs its CLOTHS.
##   look("cook", 3)      the third cook: {"b", "wear", "face", "hat", "beard", "dye": {slot: [colour, stuff]}, "size", "does"}
## A line of KINDS: b (m, f, s; "" either), wear, hat, beard (share of the men), dye (slot: "stuff rrggbb"; several, one is drawn), old (share with grey in their hair)
const INK := "1f1d20"
const BONE := "cfc3ab"
const WOOL := "9c8b70"
const GREY := "6a645a"
const MADDER := "74301f"
const LAC := "64202a"
const INDIGO := "2a3350"
const WOAD := "52657a"
const WELD := "9a7638"
const SAFFRON := "93602a"
const RUST := "85482a"
const MOSS := "4b5038"
const WALNUT := "46331f"
const PLUM := "432a3c"
const TEAL := "234845"
const SLATE := "3c4347"
const ROSE := "8e6054"
const CELADON := "7d8f80"
const EARTHS := ["wool 6b4a30", "wool 7a6248", "wool 54452f", "wool 5d5a45", "wool 6a3b2a", "wool 3d4454", "wool 80694a", "felt 4a4038", "wool 6f5a5a", "linen 8f8265"]

const COMMON := {
	"shirt": ["linen a89a7e", "linen 9c8f76", "linen b0a48a"], "lining": ["linen 7c6a52"], "under": ["linen 5e4c3a"], "trousers": ["wool 3a3430", "wool 4a4238", "wool 2f333c"], "boots": ["leather 2e221a", "leather 3d2b1e", "leather 231d1b"],
	"leather": ["leather 38271b"], "wood": ["wood 5a4028"], "iron": ["metal 6d6a66"], "brass": ["metal a07a3c"], "copper": ["metal 9a5a3a"], "clay": ["plain b9a98c"], "paper": ["plain d9ceb4"],
	"straw": ["straw a08a58"], "linen": ["linen b9ad94"], "sacking": ["linen 8a7350"], "food": ["felt a87a3e"], "hairy": ["hair 3a2c20"], "glow": ["plain ffb869"], "metal": ["metal a8894e"],
	"mail": ["mail 6b6966"], "plate": ["lamellar 6b6863"], "quilt": ["quilted 5a4a40", "quilted 6a6257", "quilted 4a5058"], "band": ["ribbed 5a3a22"], "edge": ["wool 4a3a2c"], "fur": ["sable 3a2a1f"],
	"veil": ["muslin 8a7a68"], "hat": ["felt 5a5046"], "sash": ["wool 6a3426"], "mantle": ["wool 7a4a2c"], "apron": ["linen 6a6357"], "trim": ["ribbed 6a5034"], "robe": ["wool 6b5a48"], "coat": ["wool 4a4038"],
}

const KINDS := {
	"sultan": {"b": "s", "wear": "sultan", "hat": "great", "beard": 1.0, "face": ["bone"], "size": 1.09, "dye": {"robe": ["brocade c9bb9a"], "coat": ["brocade 5b1f1e"], "trim": ["brocade 8a6428"], "sash": ["silk a07a34"],
		"fur": ["sable 2a1d16"], "hat": ["muslin d8cdb6"], "band": ["brocade a07a34"], "shirt": ["silk ddd2bc"], "boots": ["leather 5a1f1a"]}},
	"vizier": {"b": "m", "wear": "coat", "hat": "tall", "beard": 1.0, "long": true, "face": ["bronze"], "old": 1.0, "dye": {"robe": ["damask 3c4347"], "coat": ["wool 1f1d20"], "trim": ["ribbed 2c2c30"], "sash": ["wool 4a4a4c"],
		"fur": ["sable 2a2320"], "hat": ["felt 24211f"], "veil": ["muslin a2957c"], "band": ["ribbed 8a6a34"]}},
	"officer": {"b": "", "wear": "coat", "hat": "turban", "beard": 0.9, "old": 0.6, "dye": {"robe": ["damask 4a4038", "damask 3b3a44"], "coat": ["wool 6d5530", "wool 57242a", "wool 3c4632", "wool 2c3448"], "trim": ["ribbed 5a4630"],
		"sash": ["silk 5a4630"], "fur": ["astrakhan 2a2522"], "hat": ["muslin a89c84", "muslin 9a8d74"], "band": ["felt 5a4a34", "felt 4a2024", "felt 303a28", "felt 232a3c"]}},
	"clerk": {"b": "", "wear": "robe", "hat": "cap", "beard": 0.35, "old": 0.25, "dye": {"robe": ["wool 262a3a", "wool 2b2a2c", "wool 303238"], "trim": ["ribbed 3a3c48"], "sash": ["linen 8d7f66"], "hat": ["felt 1f1d20"], "band": ["ribbed 4a4a50"]}},
	"usher": {"b": "", "wear": "vest", "hat": "cap", "beard": 0.3, "old": 0.3, "staff": true, "dye": {"robe": ["wool 6a645a"], "coat": ["wool 74301f"], "trim": ["ribbed 9a7638"], "sash": ["silk 9a7638"], "hat": ["felt 74301f"], "band": ["ribbed 9a7638"]}},
	"valet": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.2, "dye": {"robe": ["wool 6a645a"], "trim": ["ribbed 45413c"], "sash": ["wool 74301f"], "hat": ["felt 45413c"], "band": ["ribbed 74301f"], "trousers": ["wool 35332f"]}},
	"bearer": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.3, "dye": {"robe": ["wool 6a645a", "wool 625d55"], "trim": ["ribbed 45413c"], "sash": ["wool 74301f"], "hat": ["felt 45413c"], "band": ["ribbed 74301f"], "trousers": ["wool 35332f"]}},
	"domeman": {"b": "", "wear": "chuba", "hat": "cap", "beard": 0.1, "dye": {"robe": ["wool 1f1d20"], "trim": ["ribbed cfc3ab"], "sash": ["silk cfc3ab"], "hat": ["felt 1f1d20"], "band": ["ribbed cfc3ab"], "trousers": ["wool 1f1d20"]}},
	"cook": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.25, "old": 0.2, "dye": {"robe": ["wool 9c8b70", "linen a3957c", "wool 8a7b64"], "trim": ["ribbed 7a6248"], "under": ["linen 6b5a45"], "apron": ["linen 5e6266", "linen 6e6a60", "linen 545a64"],
		"hat": ["linen b9ad94", "linen a89a80"], "band": ["linen 9a8d74"], "sash": ["linen 6a6357"]}},
	"scullion": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.05, "size": 0.97, "dye": {"robe": ["linen 8a7b64", "wool 75684f"], "trim": ["ribbed 5e5240"], "apron": ["linen 55504a", "leather 3a2c20"], "hat": ["linen 7d725d"], "band": ["linen 6e6450"], "sash": ["linen 55504a"]}},
	"maid": {"b": "f", "wear": "maid", "hat": "kerchief", "old": 0.2, "dye": {"robe": ["wool 6a645a", "wool 5c5a58"], "trim": ["ribbed 45413c"], "apron": ["awayo ffffff", "kilim ffffff", "kilim d8d0c4"], "edge": ["wool 45413c"], "sash": ["wool 74301f"],
		"hat": ["linen a89a80", "linen 8a4636", "linen 9a8d74"], "band": ["linen 8a7b64"]}},
	"laundress": {"b": "f", "wear": "work", "hat": "kerchief", "old": 0.2, "dye": {"robe": ["linen 52657a", "linen 66727c", "linen 48566a"], "trim": ["ribbed 3a4656"], "apron": ["linen a3957c", "linen 8f8265"], "hat": ["linen b9ad94", "linen 52657a"], "band": ["linen 8f8265"], "sash": ["linen 6a6357"]}},
	"gardener": {"b": "", "wear": "work", "hat": "brim", "beard": 0.35, "old": 0.4, "dye": {"robe": ["wool 5c5a3c", "wool 6b5a40", "wool 4b5038", "linen 7f7455"], "trim": ["ribbed 4a4430"], "apron": ["leather 4a3420", "leather 3a2a1c", "linen 5e5a48"], "hat": ["felt 6b5a44", "felt 54483a", "felt 4a4636"],
		"band": ["ribbed 4a3a28"], "sash": ["leather 38271b"]}},
	"waterman": {"b": "", "wear": "work", "hat": "kerchief", "beard": 0.3, "old": 0.3, "dye": {"robe": ["wool 2a3350", "wool 33405a"], "trim": ["ribbed 232a40"], "apron": ["leather 211d1b"], "hat": ["wool 232a40"], "band": ["wool 1c2236"], "sash": ["leather 211d1b"]}},
	"keeper": {"b": "f", "wear": "work", "hat": "cap", "old": 1.0, "face": ["f_bronze"], "dye": {"robe": ["wool 2a3350"], "trim": ["ribbed 52657a"], "apron": ["leather 1d1a19"], "hat": ["felt 1c2236"], "band": ["ribbed 52657a"], "sash": ["leather 211d1b"]}},
	"lampman": {"b": "", "wear": "work", "hat": "cap", "beard": 0.2, "old": 0.3, "dye": {"robe": ["wool 4a4038", "wool 3f3833"], "trim": ["ribbed 302a26"], "apron": ["leather 2a211b"], "hat": ["felt 2c2623"], "band": ["ribbed 5a3a22"], "sash": ["leather 2a211b"]}},
	"stable": {"b": "", "wear": "work", "hat": "cap", "beard": 0.4, "old": 0.3, "dye": {"robe": ["wool 6b4a30", "wool 5a4632"], "trim": ["ribbed 45352a"], "apron": ["leather 4a3420"], "hat": ["felt 4a3a2c"], "band": ["ribbed 3a2a1c"], "sash": ["leather 38271b"]}},
	"guard": {"b": "", "wear": "guard", "hat": "helmet", "beard": 0.5, "old": 0.15, "dye": {"robe": ["quilted 5a2a20"], "trim": ["ribbed 8a6a34"], "plate": ["mirrored ffffff"], "sash": ["wool 74301f"], "hat": ["steel 6a6660"], "band": ["steel 8a6a3a"], "veil": ["mail 6b6966"], "mail": ["mail 6b6966"],
		"trousers": ["wool 3a2a26"], "leather": ["leather 2e2119"], "metal": ["metal 6c675e"]}},
	"groom": {"b": "m", "wear": "chuba", "hat": "fur", "beard": 0.5, "dye": {"robe": ["wool 6b4a30", "wool 7a6248"], "trim": ["ribbed 45352a"], "sash": ["leather 38271b"], "hat": ["felt 4a3a2c"], "band": ["astrakhan 2a2018"], "fur": ["astrakhan 2a2018"]}},
	"monk": {"b": "", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "facef": ["f_bone"], "old": 0.4, "dye": {"robe": ["wool 5a4a38", "wool 4f4334"], "mantle": ["wool 74301f", "wool 93602a", "wool 9a7638", "wool 4b5038", "wool 3e6462", "wool 3a4a6a", "wool 4a3558", "wool c2b69e"],
		"sash": ["wool 46331f"], "boots": ["leather 3d2b1e"]}},
	"abbot": {"b": "m", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "old": 1.0, "dye": {"robe": ["wool 8a6a34"], "mantle": ["damask 74301f"], "sash": ["wool 46331f"]}},
	"historian": {"b": "m", "wear": "monk", "hat": "", "beard": 0.0, "face": ["base_m"], "dye": {"robe": ["wool 5a3a20"], "mantle": ["wool 94602a"], "sash": ["wool 5a3a20"]}},
	"physician": {"b": "", "wear": "vest", "hat": "turban", "beard": 1.0, "old": 0.8, "dye": {"robe": ["wool b3a68c"], "coat": ["wool 4a5a50"], "trim": ["ribbed 6a7264"], "sash": ["linen 8d7f66"], "hat": ["muslin c9bda6"], "band": ["felt 4a5a50"]}},
	"astronomer": {"b": "m", "wear": "robe", "hat": "turban", "beard": 1.0, "long": true, "old": 1.0, "face": ["scout"], "dye": {"robe": ["figured 242a44"], "trim": ["ribbed 6a7a9a"], "sash": ["silk 8a8c96"], "hat": ["muslin 3a4260"], "band": ["felt 1c2030"]}},
	"iceward": {"b": "m", "wear": "coat", "hat": "fur", "beard": 1.0, "long": true, "old": 1.0, "face": ["bone"], "dye": {"robe": ["felt 5d5a55"], "coat": ["felt 4a4744"], "trim": ["ribbed 5a5650"], "fur": ["sable 6a5f55"], "sash": ["leather 38271b"], "hat": ["felt 4a4744"], "band": ["sable 6a5f55"]}},
	"envoy": {"b": "", "wear": "coat", "hat": "turban", "beard": 0.7, "old": 0.5, "dye": {"robe": ["scrolls ffffff"], "coat": ["velvet 33213a"], "trim": ["brocade 5a3a5a"], "fur": ["astrakhan 201a20"], "sash": ["silk 8a6a34"], "hat": ["silk 4a3050"], "band": ["brocade 5a3a5a"]}},
	"envoy.iron": {"b": "", "wear": "vest", "hat": "", "beard": 0.5, "old": 0.4, "dye": {"robe": ["wool 6d6f66"], "coat": ["wool 3c4340"], "trim": ["ribbed 2c302e"], "sash": ["leather 2a211b"]}},
	"envoy.yuni": {"b": "", "wear": "robe", "hat": "turban", "beard": 0.5, "old": 0.4, "dye": {"robe": ["damask 2c4a68", "damask 8a6a34"], "trim": ["ribbed c2a468"], "sash": ["silk 2c4a68"], "hat": ["muslin 34567a"], "band": ["felt 2c4a68"]}},
	"petitioner": {"b": "", "wear": ["chuba", "robe", "vest", "chuba"], "hat": ["fur", "cap", "turban", "brim", "kerchief", ""], "beard": 0.5, "old": 0.45, "dye": {"robe": EARTHS, "coat": EARTHS, "trim": ["ribbed 6a5034", "ribbed 5a3a2a", "ribbed 4a4a50"], "sash": ["wool 74301f", "linen 8d7f66", "wool 3a4a5a", "leather 38271b"],
		"hat": ["felt 5a5046", "felt 6b4a30", "felt 3a3834", "linen 9a8d74"], "band": ["astrakhan 2a2018", "ribbed 5a3a22", "ribbed 6a5034"]}},
	"countrywoman": {"b": "f", "wear": ["maid", "chuba", "robe"], "hat": ["kerchief", "brim", "long", ""], "old": 0.5, "dye": {"robe": EARTHS, "trim": ["ribbed 6a5034", "ribbed 74301f"], "apron": ["awayo ffffff", "kilim ffffff"], "edge": ["wool 45352a"], "sash": ["wool 74301f", "linen 8d7f66"],
		"hat": ["felt 5a5046", "linen 9a8d74", "felt 46331f"], "band": ["ribbed 5a3a22"], "veil": ["linen 7a6a5a", "linen 8a7a68"]}},
	"valide": {"b": "f", "wear": "robe", "hat": "long", "old": 1.0, "face": ["f_bronze"], "dye": {"robe": ["velvet 262028"], "trim": ["ribbed 5a4a50"], "sash": ["silk 5a4a50"], "veil": ["muslin b5aa96"], "band": ["ribbed cfc3ab"], "hat": ["muslin cfc6b4"]}},
	"consort": {"b": "f", "wear": ["gown", "vest"], "hat": ["cap", "veil"], "old": 0.0, "dye": {"robe": ["figured 6e2c24", "damask b3a68c", "figured 2c4040", "damask 432a3c"], "coat": ["velvet 4a1c1c", "velvet 3a4650", "velvet 1f3230", "velvet 2c1c28"], "trim": ["brocade 7a5a28", "ribbed 8a8478"],
		"sash": ["silk 9a7638"], "hat": ["velvet 3a2024", "velvet 2a3038"], "band": ["brocade 9a7638"], "veil": ["muslin b3a68c", "muslin 8a6a5a"], "fur": ["sable 2a1d16"]}},
	"lady": {"b": "f", "wear": ["gown", "robe", "vest"], "hat": ["veil", "cap", ""], "old": 0.25, "dye": {"robe": ["silk 6a5450", "damask 7d8f80", "damask 5a4650", "silk 8e7a5a", "damask 3a4650"], "coat": ["wool 45384a", "wool 39483f", "wool 5a3a2c"], "trim": ["ribbed 8a7a58", "ribbed 5a4a50"], "sash": ["silk 8a7a58", "silk 5a3a40"],
		"hat": ["velvet 45384a", "velvet 5a3a2c"], "band": ["ribbed 8a7a58"], "veil": ["muslin a89a84", "muslin 7a6a68"]}},
	"musician": {"b": "", "wear": "gown", "wearm": "robe", "hat": ["", "cap"], "old": 0.1, "beard": 0.2, "dye": {"robe": ["damask 2f3a55", "damask 5a4a50", "damask 6a5a3c", "damask 3e4a42"], "trim": ["ribbed b3a68c"], "sash": ["silk b3a68c"], "hat": ["velvet 2a2a34"], "band": ["ribbed b3a68c"]}},
	"prince": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.0, "face": ["bronze", "scout"], "size": [0.93, 0.87, 0.80], "dye": {"robe": ["damask 432a3c", "damask 2a3a44", "damask 5a3a26"], "trim": ["brocade 7a5a28"], "sash": ["silk 9a7638"], "hat": ["velvet 2a1c26"], "band": ["brocade 9a7638"]}},
	"litterman": {"b": "m", "wear": "chuba", "hat": "cap", "beard": 0.0, "size": 1.04, "dye": {"robe": ["wool 1f1d20"], "trim": ["ribbed cfc3ab"], "sash": ["wool 74301f"], "hat": ["felt 1f1d20"], "band": ["ribbed cfc3ab"], "trousers": ["wool 1f1d20"]}},
	"bather": {"b": "", "wear": "bath", "hat": "", "beard": 0.4, "old": 0.3, "dye": {"robe": ["linen b9ad94", "linen a3957c", "linen 8d9288"], "trim": ["ribbed 74301f", "ribbed 3a4a5a", "ribbed 8a6a34"], "mantle": ["linen b9ad94"], "boots": ["wood 5a4028"]}},
	"child": {"b": "", "wear": "chuba", "hat": ["cap", ""], "beard": 0.0, "size": [0.66, 0.72, 0.60, 0.78], "dye": {"robe": EARTHS, "trim": ["ribbed 6a5034"], "sash": ["wool 74301f"], "hat": ["felt 5a5046"], "band": ["ribbed 5a3a22"]}},
}

const SKIN := ["bf9470", "a87c58", "946a48", "7c5636"]
const HAIR := ["110e0c", "1d1713", "2d231b", "17120f"]
const OLD := ["8a847c", "6a645d", "a9a39a"]
## what a movement puts into one's hands
const HELD := {"spear": "spear", "sweep": "broom", "stir": "ladle", "lamp": "lamp", "water": "jug", "read": "book", "write": "pen", "sitdrink": "cup", "tray": "tray", "sack": "sack", "basket": "basket", "kora": "wheel", "give": "scroll", "beat": "beater", "sight": "astrolabe", "paint": "brush"}


static func _pick(v: Variant, r: float) -> Variant:
	return (v as Array)[int(r * (v as Array).size()) % (v as Array).size()] if v is Array else v


static func _dye(s: String, k: float) -> Array:
	# (a dye has gone into wool, and wool has a colour of its own)
	var c := Color(s.get_slice(" ", 1)).srgb_to_linear()
	var l := c.get_luminance()
	c = Color(l, l * 0.94, l * 0.84).lerp(c, 0.70)
	return [Color(c.r * (0.86 + k * 0.6), c.g * (0.86 + k), c.b * (0.86 + k * 0.8)), s.get_slice(" ", 0)]


## the n-th of a kind; sex "m"/"f" where the house's books say so
static func look(kind: String, n := 0, sex := "", age := -1.0) -> Dictionary:
	var K: Dictionary = KINDS.get(kind, KINDS["petitioner"])
	var g := RandomNumberGenerator.new()
	g.seed = hash([kind, n, 7])
	for i in 3:
		g.randf()
	var b: String = K["b"]
	if b == "":
		b = sex if sex != "" else ("m" if g.randf() < 0.55 else "f")
	var f := b == "f"
	var faces: Array = K.get("facef" if f else "face", ["f_scout", "f_bronze", "f_bone"] if f else ["bronze", "scout", "bone", "bronze", "scout"])
	var o := {"kind": kind, "n": n, "b": b, "face": faces[n % faces.size()] if faces.size() < 4 else faces[(n * 2 + int(g.randf() * 2.0)) % faces.size()]}
	o["wear"] = _pick(K.get("wearm", K["wear"]) if not f else K["wear"], g.randf())
	o["hat"] = _pick(K.get("hat", ""), g.randf())
	var grey: bool = g.randf() < float(K.get("old", 0.0)) if age < 0.0 else age > 52.0
	o["beard"] = ""
	if not f and g.randf() < float(K.get("beard", 0.0)):
		o["beard"] = "long_beard" if K.get("long", false) else ("beard" if grey or g.randf() < 0.4 else "short_beard")
	var z: Variant = K.get("size", 1.0)
	o["size"] = float((z as Array)[n % (z as Array).size()] if z is Array else z) * (1.0 + (g.randf() - 0.5) * (0.0 if kind == "sultan" else 0.07))
	var dye := {}
	for s: String in COMMON:
		dye[s] = _dye(_pick(COMMON[s], g.randf()), (g.randf() - 0.5) * 0.10)
	var same := g.randf()
	for s: String in K["dye"]:
		var c: Array = (K["dye"] as Dictionary)[s]
		# (a kind with its colours in order wears them in order: the four officers, the eight Orders, the two consorts)
		var in_order := kind in ["officer", "monk", "consort", "prince"] and s in ["coat", "mantle", "robe"] and c.size() > 2
		dye[s] = _dye(c[n % c.size()] if in_order else _pick(c, same if s in ["robe", "trim"] else g.randf()), (g.randf() - 0.5) * 0.12)
	# (a border is a shade of the coat it is on, not a line drawn round it; the linen has been washed with the rest)
	for q: Array in [["trim", "robe", 0.45], ["band", "hat", 0.40], ["shirt", "robe", 0.40], ["sash", "robe", 0.18]]:
		if (K["dye"] as Dictionary).has(q[1]):
			dye[q[0]][0] = (dye[q[0]][0] as Color).lerp(dye[q[1]][0], q[2])
	var sk := Color(SKIN[int(g.randf() * 3.4) % 4]).lerp(Color(SKIN[1]), g.randf() * 0.5).srgb_to_linear()
	dye["skin"] = [sk, "plain"]
	dye["face"] = [sk, "plain"]
	# (the women's faces that there are are none of them old: a little ash in their hair, no more)
	dye["hair"] = [Color((OLD[int(g.randf() * 3.0) % 3] if not f else "4a4540") if grey else HAIR[int(g.randf() * 4.0) % 4]).srgb_to_linear(), "hair"]
	o["dye"] = dye
	o["old"] = grey
	if K.get("staff", false):
		o["staff"] = true
	return o


static func held(look_: Dictionary, move: String) -> String:
	var h: String = HELD.get(move, "")
	return "staff" if h == "spear" and look_.get("staff", false) else h
