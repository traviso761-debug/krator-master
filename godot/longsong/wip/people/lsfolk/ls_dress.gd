extends RefCounted
## WHO WEARS WHAT IN THE HOUSE, and in the valley below it. The dress of the History Monks as the owner approved it (core/charactermodels, people `historians`), cut anew
## as cloth (tools/folk): saffron is the house's own colour and is worn by nobody else, and the more of it is on somebody the shorter he has been here. A novice is
## saffron down to the belt; a monk all of him; an elder gives it back, all but the cuffs and what lies over one shoulder.
##   look("monk", 3)           the third monk: {"b", "cut", "parts", "head", "feet", "bare", "dye", "size", "girth", ...} for ls_bodies.gd add()
const SAFF := "wool bd6c12"
const SAFFS := ["wool bd6c12", "wool b86714", "wool c4761a", "wool b06016"]
const MARO := "wool 5e1f27"
const MAROS := ["wool 5e1f27", "wool 672630", "wool 561c26"]
const UNDYED := "wool c9b48c"
const EARTHS := ["wool 6b4a30", "wool 7a5a3a", "wool 5a4a3a", "wool 4a4038", "wool 7c4a2c", "wool 5c5a48", "wool 6e3a2a"]
const VALLEY := ["wool 7a3426", "wool a0733c", "wool 4c613a", "wool 5c3450", "wool 6a5a3c", "wool 8a5030", "wool 5a4a38", "wool 3f4a3a"]

# robe, belt and sash, trims: `up` above the belt, `low` below it (left out: the same); `band` [ground, figure, pattern, gold]; hem, cuff: how wide a woven band is there
const KINDS := {
	"novice": {"cut": "robe", "up": SAFFS, "low": MAROS, "band": [MARO, SAFF, 7, 0.0], "girdle": MAROS, "sleeve": 0.73, "bare": true, "hem": 0.0, "cuff": 0.020, "inner": UNDYED, "size": 0.97, "old": 0.0},
	"monk": {"cut": "robe", "up": SAFFS, "band": [MARO, SAFF, 2, 0.0], "girdle": MAROS, "hem": 0.036, "cuff": 0.030, "inner": UNDYED, "old": 0.25},
	"elder": {"cut": "robe", "hat": ["crest"], "up": MAROS, "band": ["wool bb6d18", MARO, 4, 0.25], "girdle": ["wool 8a5a2a"], "sash": SAFFS, "hem": 0.040, "cuff": 0.062, "inner": "wool c9a05a", "old": 1.0, "beard": 0.3},
	"abbot": {"cut": "robe", "up": ["damask ab6516"], "band": ["wool c9952e", MARO, 4, 0.8], "girdle": ["wool cbb98e"], "sash": ["brocade 7a2028"], "hem": 0.062, "cuff": 0.062, "inner": UNDYED, "old": 1.0},
	"keeper": {"cut": "robe", "cape": ["leather 3c3a39"], "up": MAROS, "band": ["wool 4a4038", "wool c8951e", 5, 0.0], "girdle": ["leather 33251c"], "apron": ["leather 4b4a49"], "hem": 0.0, "cuff": 0.030, "inner": "wool c9a05a", "old": 0.6},
	"scholar": {"cut": "robe", "up": ["wool 6b5440", "wool 5a4a3a", "wool 4a4038"], "band": ["wool 3a2a24", "wool a07a4a", 3, 0.0], "girdle": ["wool 4a2a24"], "hem": 0.026, "cuff": 0.030, "inner": "linen cbb892", "old": 0.4, "beard": 0.5, "hat": ["cap", ""]},
	"master": {"cut": "tunic", "up": SAFFS, "band": [MARO, SAFF, 5, 0.0], "girdle": MAROS, "hem": 0.044, "cuff": 0.040, "trousers": MARO, "inner": UNDYED, "old": 0.5},
	"drill": {"cut": "tunic", "up": SAFFS, "band": [MARO, SAFF, 7, 0.0], "girdle": MAROS, "hem": 0.0, "cuff": 0.0, "trousers": MARO, "inner": UNDYED, "old": 0.1},
	"warden": {"cut": "tunic", "plates": "metal 3a3634", "up": SAFFS, "band": [MARO, SAFF, 5, 0.0], "girdle": ["leather 3a271b"], "hem": 0.052, "cuff": 0.040, "trousers": MARO, "inner": UNDYED, "hat": ["helmet"], "old": 0.3, "beard": 0.4},
	"traveller": {"cut": "tunic", "cape": ["felt 5a3324", "felt 4a4034", "felt 6b4a2e"], "up": ["wool 6a3a24", "wool 5c4630", "wool 4c4a3c", "wool 6e4a2c"], "band": ["wool 3c2a22", "wool a8742c", 6, 0.0], "girdle": ["leather 33251c", "leather 4a3524"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 3a3028", "inner": "linen a89a7e", "hat": ["", "brim", "fur"], "old": 0.3, "beard": 0.6},
	"servant": {"cut": "tunic", "up": ["wool 6b4c34", "wool 5e4430", "wool 74543a"], "band": ["wool 4a3226", "wool b08a4a", 7, 0.0], "girdle": ["wool 6a2a26", "wool 8a5a2a"], "apron": ["reedmadder ffffff", "linen b9ad94", "linen a89a7e"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 4a3c30", "inner": "linen cfc4a8", "hat": ["", "", "kerchief"], "old": 0.3, "beard": 0.2},
	"artisan": {"cut": "tunic", "up": ["wool 7a5230", "wool 6a4a34", "wool 84643e"], "band": ["wool 4a3226", "wool b08a4a", 1, 0.0], "girdle": ["leather 3a271b"], "apron": ["leather 5a4030", "leather 4a3424"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 40362e", "inner": "linen cfc4a8", "hat": ["cap", "", "kerchief"], "old": 0.4, "beard": 0.5},
	"trader": {"cut": "robe", "up": ["damask 7a4a2a", "wool 6a2f3a", "wool 4c5a3c"], "band": ["wool 3a2a24", "wool c89a3a", 1, 0.4], "girdle": ["silk b8742a", "silk 8a3a2a"], "hem": 0.040, "cuff": 0.034, "inner": "linen d8cdb4", "hat": ["fur", "cap", "turban"], "old": 0.4, "beard": 0.7},
	"envoy": {"cut": "robe", "up": ["scrolls ffffff", "damask 7a2a30", "damask 6a4a7a"], "band": ["silk b8862c", "silk 6a1a2a", 1, 0.9], "girdle": ["silk c8922a"], "sash": ["silk e0c890"], "hem": 0.060, "cuff": 0.052, "inner": "silk ddd2bc", "hat": ["turban", "cap"], "old": 0.5, "beard": 0.6},
	"pilgrim": {"cut": "tunic", "up": VALLEY, "band": ["wool 4a3226", "wool c08a3a", 1, 0.0], "girdle": ["wool 8a5a2a", "wool 7a2a26", "wool 5c6a48"], "hem": 0.030, "cuff": 0.0, "trousers": "wool 4a4036", "inner": "linen bfb08c", "hat": ["fur", "brim", "kerchief", ""], "old": 0.5, "beard": 0.5},
	"pilgrim2": {"cut": "robe", "up": VALLEY, "band": ["wool 4a3226", "wool c08a3a", 3, 0.0], "girdle": ["wool 8a5a2a", "wool 7a2a26"], "apron": ["awayo ffffff", "kilim ffffff", "reedplum ffffff"], "hem": 0.030, "cuff": 0.026, "inner": "linen bfb08c", "hat": ["kerchief", "brim", ""], "old": 0.5, "sex": "f"},
	"villager": {"cut": "tunic", "up": VALLEY, "band": ["wool 4a3226", "wool b8863a", 7, 0.0], "girdle": ["wool 7a2a26", "wool 8a6a3a"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 463c32", "inner": "linen b8a984", "hat": ["", "fur", "brim"], "old": 0.4, "beard": 0.5},
	"carter": {"cut": "tunic", "up": ["felt 5a4a3a", "felt 6b553c", "wool 4a4238"], "band": ["leather 3a2a1e", "wool 8a6a3a", 7, 0.0], "girdle": ["leather 33251c"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 3c342c", "inner": "linen a89a7e", "hat": ["fur", "brim"], "old": 0.3, "beard": 0.8, "sex": "m"},
	"lay": {"cut": "tunic", "up": EARTHS, "band": ["wool 3c2a22", "wool a8803a", 7, 0.0], "girdle": ["wool 5c2a26", "leather 3a2a1e"], "hem": 0.0, "cuff": 0.0, "trousers": "wool 40362c", "inner": "linen bfb08c", "hat": ["", "", "cap"], "old": 0.3, "beard": 0.4},
	"lay2": {"cut": "robe", "up": EARTHS, "band": ["wool 3c2a22", "wool a8803a", 1, 0.0], "girdle": ["wool 5c2a26", "wool 8a5a2a"], "apron": ["reedmadder ffffff", "linen b9ad94"], "hem": 0.0, "cuff": 0.022, "inner": "linen bfb08c", "hat": ["", "kerchief"], "old": 0.3, "sex": "f"},
}
const SKIN := ["d7ae88", "bf9470", "a87650", "946a48", "7c5636", "6a4630"]
const HAIR := ["110e0c", "1d1713", "2a1d15", "3b2a1e"]
const OLD := ["8a847c", "6a645d", "a9a39a", "c8c2b8"]
const SLOTS := ["skin", "face", "hair", "robe", "trim", "under", "shirt", "lining", "sash", "coat", "fur", "apron", "edge", "mantle", "plate", "leather", "boots", "trousers", "hat", "band", "mail", "metal", "veil", "wood", "iron", "brass", "copper", "clay", "paper",
		"straw", "linen", "sacking", "food", "hairy", "glow", "quilt"]
const STUFFS := ["wool", "felt", "muslin", "linen", "silk", "velvet", "ribbed", "damask", "brocade", "figured", "wheels", "scrolls", "awayo", "kilim", "quilted", "sable", "astrakhan", "mail", "lamellar", "mirrored", "leather", "hair", "straw", "wood", "plain", "metal", "steel",
		"cloudred", "cloudgold", "cloudblue", "cloudgreen", "reedplum", "reedmadder", "reedsea", "mosaic"]
const COMMON := {
	"under": "linen 5e4c3a", "lining": "linen b0662e", "leather": "leather 38271b", "wood": "wood 5a4028", "iron": "metal 6d6a66", "brass": "metal a07a3c", "copper": "metal 9a5a3a", "clay": "plain b9a98c", "paper": "plain d9ceb4", "straw": "straw a08a58",
	"linen": "linen b9ad94", "sacking": "linen 8a7350", "food": "felt a87a3e", "hairy": "hair 3a2c20", "glow": "plain ffb869", "metal": "metal a8894e", "mail": "mail 6b6966", "plate": "lamellar 6b6863", "band": "ribbed 8a5a2c", "edge": "wool 4a3a2c",
	"fur": "sable 3a2a1f", "veil": "muslin c9b48c", "coat": "wool 5a4030", "mantle": "wool 6a3a2a",
}
const HATS := {"fur": ["felt 6a4a30", "felt 7a3a20"], "brim": ["felt 5a4430", "felt 4a3a2c", "straw a08a58"], "kerchief": ["linen c8b48c", "linen 8a3a2a", "linen b58c44"], "cap": ["felt 3a2c26", "felt 5a2a24", "felt 6a5a44"], "turban": ["muslin d8c8a4", "muslin b8742c", "muslin 7a8a6a"], "helmet": ["steel 6a6660"], "crest": ["felt c8781e"]}
## what a movement puts into one's hands
const HELD := {"spear": "spear", "sweep": "broom", "stir": "ladle", "lamp": "lamp", "water": "jug", "read": "book", "write": "pen", "scribe": "pen", "rub": "ewer", "sitdrink": "cup", "tray": "tray", "bear": "tray", "sup": "cup", "sack": "sack", "basket": "basket", "kora": "wheel", "give": "scroll", "beat": "beater", "paint": "brush"}


static func _pick(v: Variant, r: float) -> Variant:
	return (v as Array)[int(r * (v as Array).size()) % (v as Array).size()] if v is Array else v


## "wool 7a3426" as a colour whose fourth number says the stuff; k: how this one's piece came out of the dye bath
static func dyed(s: String, k := 0.0) -> Color:
	var c := Color(s.get_slice(" ", 1)).srgb_to_linear()
	var l := c.get_luminance()
	c = Color(l, l * 0.94, l * 0.84).lerp(c, 0.94)
	return Color(c.r * (1.0 + k), c.g * (1.0 + k * 1.3), c.b * (1.0 + k * 1.1), float(STUFFS.find(s.get_slice(" ", 0))))


static func look(kind: String, n := 0, sex := "", age := "") -> Dictionary:
	var K: Dictionary = KINDS.get(kind, KINDS["lay"])
	var g := RandomNumberGenerator.new()
	g.seed = hash([kind, n, 11])
	for i in 3:
		g.randf()
	var b: String = K.get("sex", "")
	if b == "":
		b = sex if sex != "" else ("m" if g.randf() < 0.55 else "f")
	var f := b == "f"
	var old: bool = age == "elder" or age == "" and g.randf() < float(K.get("old", 0.0))
	var o := {"kind": kind, "n": n, "b": b, "cut": K["cut"], "old": old}
	# ---- the head: the house keeps its hair short, and the men's off
	var ours: bool = kind in ["novice", "monk", "elder", "abbot", "keeper", "master", "warden", "drill"]
	var faces: Array = ["f_scout", "f_bronze", "f_bone"] if f else (["base_m", "scout", "base_m", "bronze", "base_m"] if ours else ["bronze", "scout", "bone", "base_m"])
	var hat: String = _pick(K.get("hat", ""), g.randf())
	var head := ["head_%s_%d" % [faces[(n * 2 + int(g.randf() * 2.0)) % faces.size()], 1 if hat != "" else 0]]
	if not f and g.randf() < float(K.get("beard", 0.0)):
		head.append("beard" if old or g.randf() < 0.4 else "short_beard")
	if hat != "":
		head.append(hat)
	o["head"] = head
	o["feet"] = "boots" if K["cut"] == "tunic" else "slippers"
	o["bare"] = K.get("bare", false)
	o["parts"] = (7 if K.has("plates") or K.has("apron") and K["cut"] == "robe" else 31) | (32 if K.has("sash") else 0) | (64 if K.has("apron") else 0) | (128 if K.has("cape") else 0) | (1792 if K.has("plates") else 2048)
	o["size"] = float(K.get("size", 1.0)) * (1.0 + (g.randf() - 0.5) * 0.07)
	o["girth"] = clampf(1.0 + (g.randf() + g.randf() - 1.0) * 0.09, 0.94, 1.09)
	# ---- the dyes
	var d := {}
	for s: String in COMMON:
		d[SLOTS.find(s)] = dyed(COMMON[s], (g.randf() - 0.5) * 0.10)
	var sk := Color(SKIN[int(pow(g.randf(), 1.2) * SKIN.size()) % SKIN.size()]).lerp(Color(SKIN[2]), g.randf() * 0.4).srgb_to_linear()
	sk.a = float(STUFFS.find("plain"))
	d[0] = sk
	d[1] = sk
	var hr := Color((_pick(OLD, g.randf()) if not f else "57514a") if old else _pick(HAIR, g.randf())).srgb_to_linear()
	hr.a = float(STUFFS.find("hair"))
	d[2] = hr
	d[6] = dyed(K["inner"], (g.randf() - 0.5) * 0.12)
	d[16] = dyed(_pick(["leather 3d2b1e", "leather 2e221a", "leather 4a3424"], g.randf()))
	d[17] = dyed(K.get("trousers", "wool 40362c"), (g.randf() - 0.5) * 0.2)
	d[18] = dyed(_pick(HATS.get(hat, ["felt 5a4430"]), g.randf()), (g.randf() - 0.5) * 0.1)
	var same := g.randf()
	var k := (g.randf() - 0.5) * 0.16
	var up := dyed(_pick(K["up"], same), k)
	d[36] = up
	d[37] = dyed(_pick(K["low"], g.randf()), k) if K.has("low") else up
	var w: Array = K["band"]
	var t := dyed(w[0], k)
	d[38] = Color(t.r, t.g, t.b, float(w[2]))
	t = dyed(w[1], k)
	d[39] = Color(t.r, t.g, t.b, float(w[3]))
	d[40] = Color(float(K["hem"]), float(K["cuff"]), float(K.get("sleeve", 0.0)), 0.25 + 0.6 * g.randf() * (1.0 if K["cut"] == "tunic" else 0.6))
	d[41] = dyed(_pick(K["girdle"], g.randf()), k)
	d[42] = dyed(_pick(K.get("sash", MARO), g.randf()), k)
	d[43] = dyed(_pick(K.get("apron", MARO), g.randf()), k)
	d[44] = dyed(_pick(K.get("cape", MARO), g.randf()), k)
	d[45] = dyed(K.get("plates", "metal 2c2a2a"), k * 0.5)
	o["dye"] = d
	return o


static func held(L: Dictionary, move: String) -> String:
	return HELD.get(move, "")
