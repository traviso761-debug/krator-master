extends RefCounted
## CANONICAL XANADUI ABUGIDA PLAQUE RENDERER (ported verbatim from lore/tongues-of-krator.html).
## Renders normal-mapped carved/painted Xanadui signs (lacquer, plaster, or cast bronze) with ZERO Latin/English letters.
## Used throughout Strongbow's re-occupied Sultanate levels (Rare Devisers Guildhouse, Licence Gate, Register, Lobby Bazaar).

const ASP := "M44 62 Q58 60 56 72 Q53 82 43 76"
const RET := "M14 22 Q4 16 8 8 L16 6"

const BASE_C := {
	"k": "M30 14 L30 60 Q30 68 22 66 M8 38 Q30 30 50 38 Q56 41 52 46",
	"g": "M6 64 L26 22 L50 64 M18 22 L36 22",
	"ṅ": "M8 22 L46 22 M26 22 Q12 38 26 44 Q42 50 38 60 L26 64",
	"q": "M12 22 L12 62 L46 62 L46 36 Q46 24 34 28 L22 40",
	"x": "M8 22 L48 64 M48 22 Q20 34 16 62",
	"c": "M48 22 L20 22 Q10 22 10 34 L10 50 Q10 62 22 62 L48 62 M30 62 L30 38",
	"j": "M46 22 L12 22 L12 42 L40 42 M12 42 L12 62 L46 62",
	"ñ": "M8 22 L8 62 M8 42 Q30 20 50 42 L50 62",
	"t": "M10 22 L46 22 M28 22 L28 50 Q28 62 40 62 Q50 60 48 50",
	"d": "M12 22 L12 62 M12 22 Q50 22 50 42 Q50 62 12 62",
	"n": "M6 62 L50 62 M28 62 L28 22 L16 22",
	"p": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22",
	"b": "M12 22 L48 22 L48 62 L12 62 Z M12 22 L4 14",
	"m": "M8 22 Q28 70 50 22 M28 48 L28 62 M12 62 L44 62",
	"y": "M8 22 Q8 44 28 44 Q48 44 48 22 M28 22 L28 62",
	"r": "M38 16 Q14 30 28 42 Q42 54 22 66",
	"l": "M10 22 L10 50 Q10 62 22 62 L48 62 L48 40",
	"w": "M28 22 Q8 22 8 42 Q8 62 28 62 Q48 62 48 42 Q48 22 28 22 M28 22 L20 14",
	"ś": "M6 62 L26 22 L48 62 M14 46 L40 46 M26 22 L26 12",
	"s": "M10 22 L10 46 Q10 62 28 62 Q46 62 46 46 L46 22 M46 40 L18 40",
}

const CONS := {
	"k": ["k", ""], "kh": ["k", ASP], "g": ["g", ""], "gh": ["g", ASP], "ṅ": ["ṅ", ""],
	"c": ["c", ""], "ch": ["c", ASP], "j": ["j", ""], "jh": ["j", ASP], "ñ": ["ñ", ""],
	"ṭ": ["t", RET], "ṭh": ["t", RET + " " + ASP], "ḍ": ["d", RET], "ḍh": ["d", RET + " " + ASP], "ṇ": ["n", RET],
	"t": ["t", ""], "th": ["t", ASP], "d": ["d", ""], "dh": ["d", ASP], "n": ["n", ""],
	"p": ["p", ""], "ph": ["p", ASP], "b": ["b", ""], "bh": ["b", ASP], "m": ["m", ""],
	"y": ["y", ""], "r": ["r", ""], "l": ["l", ""], "w": ["w", ""],
	"ś": ["ś", ""], "s": ["s", ""], "q": ["q", ""], "x": ["x", ""],
}

const IV := {
	"a": "M8 30 L28 20 L50 30 M28 20 L28 62 M12 46 L44 46 L44 62",
	"i": "M16 28 L21 36 M38 28 L43 36 M27 50 L32 58",
	"u": "M14 22 L14 62 L48 62 M14 22 L22 16",
	"e": "M12 22 L48 42 L12 62 Z",
	"o": "M28 20 L48 42 L28 64 L8 42 Z",
}

const VS := {
	"ā": ["M50 22 L58 22 L58 38", false],
	"i": ["M24 18 Q28 4 42 10", false],
	"ī": ["M14 16 Q26 0 44 8 L48 16", false],
	"u": ["M28 66 L28 78 L38 78", true],
	"ū": ["M22 66 L22 78 M34 66 L34 78", true],
	"e": ["M20 18 L12 8", false],
	"ai": ["M20 18 L12 8 M30 18 L22 8", false],
	"o": ["M20 18 L12 8 M50 22 L58 22 L58 38", false],
	"au": ["M20 18 L12 8 M30 18 L22 8 M50 22 L58 22 L58 38", false],
}

const VK := ["ai", "au", "ā", "ī", "ū", "a", "i", "u", "e", "o"]
static var _cache: Dictionary = {}


static func parse_xanadui(text: String) -> Array:
	var ck: Array = CONS.keys()
	ck.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
	var s := text.to_lower().replace("sh", "ś").replace("ny", "ñ").replace("aa", "ā").replace("ii", "ī").replace("uu", "ū").replace("v", "w").replace("f", "ph").replace("z", "j").replace("h", "x")
	var words: Array = []
	var cur: Array = []
	var cl: Array = []
	var i := 0
	while i < s.length():
		var ch := s[i]
		if ch in " \t\n":
			if not cl.is_empty():
				cur.append({"c": cl.duplicate(), "v": ""})
				cl.clear()
			if not cur.is_empty():
				words.append(cur)
				cur = []
			i += 1
			continue
		if ch in ",;·":
			if not cl.is_empty():
				cur.append({"c": cl.duplicate(), "v": ""})
				cl.clear()
			cur.append({"p": "bar"})
			i += 1
			continue
		if ch in "-'.!?":
			i += 1
			continue
		if ch == "ṃ":
			if not cur.is_empty() and cl.is_empty():
				(cur[cur.size() - 1] as Dictionary)["n"] = true
			i += 1
			continue
		var hit_c := ""
		for k: String in ck:
			if s.substr(i, k.length()) == k:
				hit_c = k
				break
		if hit_c != "":
			cl.append(hit_c)
			i += hit_c.length()
			continue
		var hit_v := ""
		for v: String in VK:
			if s.substr(i, v.length()) == v:
				hit_v = v
				break
		if hit_v != "":
			cur.append({"c": cl.duplicate(), "v": hit_v})
			cl.clear()
			i += hit_v.length()
			continue
		i += 1
	if not cl.is_empty():
		cur.append({"c": cl.duplicate(), "v": ""})
	if not cur.is_empty():
		words.append(cur)
	return words


static func _seg(img: Image, hgt: PackedFloat32Array, a: Vector2, b: Vector2, rad: float, col: Color, elev: float) -> void:
	var iw := img.get_width()
	var ih := img.get_height()
	var pad := rad + 1.2
	var ab := b - a
	var ab2 := ab.length_squared()
	for py in range(clampi(int(floorf(minf(a.y, b.y) - pad)), 0, ih - 1), clampi(int(ceilf(maxf(a.y, b.y) + pad)), 0, ih - 1) + 1):
		for px in range(clampi(int(floorf(minf(a.x, b.x) - pad)), 0, iw - 1), clampi(int(ceilf(maxf(a.x, b.x) + pad)), 0, iw - 1) + 1):
			var p := Vector2(px + 0.5, py + 0.5)
			var t := clampf((p - a).dot(ab) / ab2, 0.0, 1.0) if ab2 > 1e-5 else 0.0
			var al := clampf(rad + 0.6 - p.distance_to(a + ab * t), 0.0, 1.0)
			if al > 0.01:
				img.set_pixel(px, py, img.get_pixel(px, py).lerp(col, al))
				hgt[py * iw + px] = maxf(hgt[py * iw + px], elev * al)


static func _draw_path(img: Image, hgt: PackedFloat32Array, path_str: String, origin: Vector2, sc: float, col: Color, elev: float) -> void:
	if path_str.is_empty():
		return
	var norm := path_str.replace("M", " M ").replace("L", " L ").replace("Q", " Q ").replace("Z", " Z ")
	var toks := norm.split(" ", false)
	for nib_i: int in [0, 2, 4]:
		var off := origin + Vector2(float(nib_i) * 0.55 * sc, -float(nib_i) * 0.55 * sc)
		var cur := Vector2.ZERO
		var start_p := Vector2.ZERO
		var cmd := "M"
		var idx := 0
		while idx < toks.size():
			var t := toks[idx]
			if t in ["M", "L", "Q", "Z"]:
				cmd = t
				idx += 1
				if cmd == "Z":
					_seg(img, hgt, cur, start_p, 1.6 * sc, col, elev)
					cur = start_p
				continue
			if cmd == "M" and idx + 1 < toks.size():
				cur = off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				start_p = cur
				cmd = "L"
				idx += 2
			elif cmd == "L" and idx + 1 < toks.size():
				var p := off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				_seg(img, hgt, cur, p, 2.2 * sc, col, elev)
				cur = p
				idx += 2
			elif cmd == "Q" and idx + 3 < toks.size():
				var qp := off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				var ep := off + Vector2(float(toks[idx + 2]), float(toks[idx + 3])) * sc
				var p0 := cur
				for st in range(1, 6):
					var u := float(st) / 5.0
					var om := 1.0 - u
					var pt := p0 * (om * om) + qp * (2.0 * om * u) + ep * (u * u)
					_seg(img, hgt, cur, pt, 2.2 * sc, col, elev)
					cur = pt
				idx += 4
			else:
				idx += 1


static func _draw_line(img: Image, hgt: PackedFloat32Array, text: String, cy: float, sc: float, ink: Color, accent: Color) -> void:
	var words := parse_xanadui(text)
	var cw := 64.0 * sc
	var bw := 24.0 * sc
	var gap := 32.0 * sc
	var body := 0.0
	for wi in words.size():
		if wi > 0:
			body += gap
		for tok: Dictionary in words[wi]:
			body += bw if tok.has("p") else cw
	var x := (float(img.get_width()) - body) * 0.5
	var y := cy - 42.0 * sc
	for wi in words.size():
		if wi > 0:
			x += gap
		for tok: Dictionary in words[wi]:
			if tok.has("p"):
				_draw_path(img, hgt, "M12 22 L12 62", Vector2(x, y), sc, accent, 0.9)
				x += bw
				continue
			var cl: Array = tok["c"]
			var v: String = tok["v"]
			if cl.is_empty():
				var base := "a" if v.begins_with("a") or v.begins_with("ā") else ("i" if v.begins_with("i") or v.begins_with("ī") else ("u" if v.begins_with("u") or v.begins_with("ū") else v.substr(0, 1)))
				_draw_path(img, hgt, str(IV.get(base, IV["a"])), Vector2(x, y), sc, ink, 0.92)
				if v in ["ā", "ī", "ū"]:
					_draw_path(img, hgt, str((VS["ā"] as Array)[0]), Vector2(x, y), sc, ink, 0.92)
				elif v in ["ai", "au"]:
					_draw_path(img, hgt, str((VS[v] as Array)[0]), Vector2(x, y), sc, ink, 0.92)
			else:
				var c0: Array = CONS[str(cl[0])]
				_draw_path(img, hgt, str(BASE_C[str(c0[0])]), Vector2(x, y), sc, ink, 0.92)
				if str(c0[1]) != "":
					_draw_path(img, hgt, str(c0[1]), Vector2(x, y), sc, accent, 0.96)
				for ci in range(1, mini(cl.size(), 3)):
					var ck: Array = CONS[str(cl[ci])]
					var sub_o := Vector2(x + 13.0 * sc, y + (48.0 + 22.0 * float(ci - 1)) * sc)
					_draw_path(img, hgt, str(BASE_C[str(ck[0])]), sub_o, sc * 0.55, ink, 0.88)
					if str(ck[1]) != "":
						_draw_path(img, hgt, str(ck[1]), sub_o, sc * 0.55, accent, 0.94)
				if v != "" and v != "a" and VS.has(v):
					var vs: Array = VS[v]
					var dy := (22.0 * float(cl.size() - 1) * sc) if (bool(vs[1]) and cl.size() > 1) else 0.0
					_draw_path(img, hgt, str(vs[0]), Vector2(x, y + dy), sc, accent, 0.94)
				elif v == "":
					var dy := (22.0 * float(cl.size() - 1) * sc) if cl.size() > 1 else 0.0
					_draw_path(img, hgt, "M46 68 L56 80", Vector2(x, y + dy), sc, ink, 0.9)
			if bool(tok.get("n", false)):
				_seg(img, hgt, Vector2(x + 36.0 * sc, y + 8.0 * sc), Vector2(x + 36.0 * sc, y + 8.0 * sc), 3.0 * sc, accent, 0.96)
			x += cw


## Build a normal-mapped Xanadui abugida sign material (zero English/Latin glyphs).
## scheme: "lacquer" (deep indigo/maroon with gilt & ochre), "bronze" (patinated bronze), "plaster" (warm limewash with cinnabar).
static func xanadui_sign_mat(line1: String, line2 := "", scheme := "lacquer") -> StandardMaterial3D:
	var key := "xanadui::%s::%s::%s" % [scheme, line1, line2]
	if _cache.has(key):
		return _cache[key]
	var w := 768
	var h := 320 if line2 != "" else 224
	var bg := Color(0.11, 0.14, 0.22)
	var border := Color(0.90, 0.72, 0.34)
	var ink := Color(0.98, 0.92, 0.72)
	var accent := Color(0.94, 0.66, 0.26)
	var metal := 0.24
	var rough := 0.42
	if scheme == "bronze":
		bg = Color(0.13, 0.20, 0.18)
		border = Color(0.92, 0.76, 0.42)
		ink = Color(0.98, 0.88, 0.56)
		accent = Color(0.76, 0.92, 0.84)
		metal = 0.52
		rough = 0.36
	elif scheme == "plaster":
		bg = Color(0.88, 0.82, 0.70)
		border = Color(0.58, 0.18, 0.14)
		ink = Color(0.14, 0.08, 0.07)
		accent = Color(0.70, 0.20, 0.12)
		metal = 0.0
		rough = 0.78
	var img := Image.create(w, h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(w * h)
	for py in h:
		for px in w:
			var g := 0.93 + 0.08 * fposmod(sin(float(px) * 4.31 + float(py) * 29.7) * 14321.7, 1.0)
			img.set_pixel(px, py, Color(bg.r * g, bg.g * g, bg.b * g, 1.0))
	# Clean double frame (no cross/sunburst corners!)
	for e: Array in [[12.0, 4.0, border, 0.9], [24.0, 1.8, accent, 0.5]]:
		var m := float(e[0])
		var cs := [Vector2(m, m), Vector2(w - m, m), Vector2(w - m, h - m), Vector2(m, h - m)]
		for q in 4:
			_seg(img, hgt, cs[q], cs[(q + 1) % 4], float(e[1]), e[2], float(e[3]))
	if line2 == "":
		_draw_line(img, hgt, line1, float(h) * 0.5, 1.05, ink, accent)
	else:
		_draw_line(img, hgt, line1, float(h) * 0.35, 1.02, ink, accent)
		_draw_line(img, hgt, line2, float(h) * 0.72, 0.68, accent, ink)
	# Build normal map
	var nimg := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for py in h:
		for px in w:
			var dx := (hgt[py * w + mini(w - 1, px + 1)] - hgt[py * w + maxi(0, px - 1)]) * 2.2
			var dy := (hgt[mini(h - 1, py + 1) * w + px] - hgt[maxi(0, py - 1) * w + px]) * 2.2
			var n := Vector3(-dx, -dy, 1.0).normalized()
			nimg.set_pixel(px, py, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	# Flip Y so k.panel's UV (v=0 at bottom, v=1 at top) renders Xanadui script 100% right-side up!
	img.flip_y()
	nimg.flip_y()
	img.generate_mipmaps()
	nimg.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nimg)
	sm.metallic = metal
	sm.roughness = rough
	_cache[key] = sm
	return sm
