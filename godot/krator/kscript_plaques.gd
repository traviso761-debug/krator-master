extends RefCounted
## In-world writing for the eastern highlands' two peoples (kits/guari/PLAN.md, kits/hill-talei/PLAN.md): a GDScript port of
## their scripts on `lore/tongues-of-krator.html` (the Qori and Hill Talei tabs), drawn into normal-mapped plaque materials so
## no English stands in the world (godot/CLAUDE.md 4).
##   QORI       knotted cords, khipu-fashion: a pendant cord a syllable hung in order from a main cord; the knots on a cord its
##              consonant (single knots for the stops, long knots for s and ch, figure-eights for the nasals, loops for the
##              liquids, a branch cord for the glides), its dye the vowel (ochre a, cochineal i, teal u), a short undyed cord a
##              consonant with no vowel after it, a knot on the main cord between words. Painted on lime plaster (the Guari's
##              platform friezes) or burned on gourd
##   HILL TALEI the old hand: the Talei's cut capitals turned to face the left, read from the right, words parted by two dots;
##              cut into sandstone and painted red in the cuts (the warrior stones, the tomb doors)
## Usage: const KScript = preload("res://krator/kscript_plaques.gd"); var m := KScript.qori_plaque_mat("Qori pata")
## Self-contained (Image + a height field; the stroke and normal helpers follow godot/skywatch/sw_materials.gd's).

# ---------------------------------------------------------------- Qori (the page's KN table: a pendant cord 26 wide, hung at y 8)
const QORI_CONS: Array[String] = ["ch", "p", "t", "k", "q", "s", "m", "n", "l", "r", "w", "y"]
const QORI_KNOTS: Dictionary = {
	"p": ["S"], "t": ["S", "S"], "k": ["S", "S", "S"], "q": ["S", "S", "S", "S"], "s": ["L2"], "ch": ["L3"],
	"m": ["E"], "n": ["E", "E"], "l": ["O"], "r": ["O", "O"], "w": ["B"], "y": ["B", "B"],
}
const QORI_DYE: Dictionary = {"a": Color(0.72, 0.53, 0.18), "i": Color(0.64, 0.21, 0.12), "u": Color(0.24, 0.53, 0.51), "": Color(0.58, 0.52, 0.44)}
const QORI_INK := Color(0.16, 0.10, 0.08)
const TALEI_RED := Color(0.55, 0.16, 0.10)

static var _cache: Dictionary = {}
static var _last_hgt := PackedFloat32Array()


## words of syllables [{c, v, coda}] (the page's syl(): e and o are tied as i and u); a letter Qori lacks is {u}
static func parse_qori(text: String) -> Array:
	var words: Array = []
	for raw in text.to_lower().split(" ", false):
		var w := ""
		for ch in raw:
			if not ch in ",.;:!?":
				w += ch
		if w.is_empty():
			continue
		var ph: Array = []
		var i := 0
		while i < w.length():
			var hit := ""
			for c in QORI_CONS:
				if w.substr(i, c.length()) == c:
					hit = c
					break
			if hit != "":
				ph.append({"c": hit})
				i += hit.length()
				continue
			var ch2 := w[i]
			if ch2 in "aeiou":
				ph.append({"v": "i" if ch2 == "e" else ("u" if ch2 == "o" else ch2)})
			else:
				ph.append({"u": ch2})
			i += 1
		var syl: Array = []
		var k := 0
		while k < ph.size():
			var p: Dictionary = ph[k]
			if p.has("u"):
				syl.append({"u": p["u"]})
			elif p.has("v"):
				syl.append({"c": "", "v": p["v"], "coda": false})
			elif k + 1 < ph.size() and (ph[k + 1] as Dictionary).has("v"):
				syl.append({"c": p["c"], "v": (ph[k + 1] as Dictionary)["v"], "coda": false})
				k += 1
			else:
				syl.append({"c": p["c"], "v": "", "coda": true})
			k += 1
		words.append(syl)
	return words


## one pendant cord at x (its left edge), hung from the main cord at y0, scale sc
static func draw_cord(img: Image, hgt: PackedFloat32Array, syl: Dictionary, x: float, y0: float, sc: float) -> void:
	var coda: bool = syl.get("coda", false)
	var dye: Color = QORI_DYE.get("" if coda else String(syl.get("v", "a")), QORI_DYE["a"])
	var cx := x + 13.0 * sc
	_seg(img, hgt, Vector2(cx, y0), Vector2(cx, y0 + (44.0 if coda else 78.0) * sc), 2.1 * sc, dye, 0.55)
	var y := y0 + 14.0 * sc
	for kn in QORI_KNOTS.get(String(syl.get("c", "")), []):
		var k: String = kn
		if k == "S":
			_dot(img, hgt, Vector2(cx, y), 3.6 * sc, QORI_INK, 0.9)
		elif k.begins_with("L"):
			var n := int(k.substr(1))
			var h := (5.0 + 4.0 * n) * sc
			_seg(img, hgt, Vector2(cx, y - 3.0 * sc + 3.5 * sc), Vector2(cx, y - 3.0 * sc + h - 3.5 * sc), 3.6 * sc, QORI_INK, 0.9)
			for t in range(1, n + 1):
				var ty := y - 3.0 * sc + t * 4.0 * sc
				_seg(img, hgt, Vector2(cx - 3.5 * sc, ty), Vector2(cx + 3.5 * sc, ty), 0.8 * sc, dye, 0.95)
			y += h - 6.0 * sc
		elif k == "E":
			_ring(img, hgt, Vector2(cx, y - 2.5 * sc), 2.6 * sc, 1.1 * sc, QORI_INK, 0.9)
			_ring(img, hgt, Vector2(cx, y + 2.5 * sc), 2.6 * sc, 1.1 * sc, QORI_INK, 0.9)
		elif k == "O":
			_ring(img, hgt, Vector2(cx, y), 4.2 * sc, 1.1 * sc, QORI_INK, 0.9)
		elif k == "B":
			_seg(img, hgt, Vector2(cx, y - 3.0 * sc), Vector2(cx + 9.0 * sc, y + 9.0 * sc), 1.3 * sc, dye, 0.6)
		y += 11.0 * sc


## a panel with the text as a khipu (the Guari's platform friezes); scheme "plaster" (painted on lime) or "gourd" (burned)
static func qori_plaque_mat(text: String, scheme: String = "plaster") -> StandardMaterial3D:
	var key := "qori::" + scheme + "::" + text
	if _cache.has(key):
		return _cache[key]
	var img := qori_plaque_image(text, scheme)
	var sm := _finish(img, _last_hgt, 2.6, 0.0, 0.82 if scheme == "plaster" else 0.55)
	_cache[key] = sm
	return sm


static func qori_plaque_image(text: String, scheme: String = "plaster") -> Image:
	var words := parse_qori(text)
	var sc := 2.4
	var cw := 26.0 * sc
	var gap := 12.0 * sc
	var n := 0
	for w in words:
		n += (w as Array).size()
	var body := n * cw + maxi(0, words.size() - 1) * gap
	var img_w := clampi(int(body + 100), 320, 2048)
	var img_h := int(92.0 * sc + 60)
	var ground := Color(0.86, 0.80, 0.68) if scheme == "plaster" else Color(0.72, 0.55, 0.32)
	var img := Image.create(img_w, img_h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(img_w * img_h)
	for py in range(img_h):
		for px in range(img_w):
			var grain := 0.95 + 0.07 * fposmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
			img.set_pixel(px, py, Color(ground.r * grain, ground.g * grain, ground.b * grain, 1.0))
	var x0 := (img_w - body) * 0.5
	var y0 := 34.0
	_seg(img, hgt, Vector2(x0 - 16.0, y0), Vector2(x0 + body + 16.0, y0), 2.6 * sc, QORI_INK, 0.7)   # the main cord
	var x := x0
	for wi in range(words.size()):
		if wi > 0:
			_dot(img, hgt, Vector2(x - gap * 0.5, y0), 4.4 * sc, QORI_INK, 1.0)   # a knot on the main cord between words
		for s in words[wi]:
			if not (s as Dictionary).has("u"):
				draw_cord(img, hgt, s, x, y0, sc)
			x += cw
		x += gap
	_last_hgt = hgt
	return img


# ---------------------------------------------------------------- Hill Talei (the Izani capitals, 60 x 80, turned)
const TALEI_GLYPHS: Dictionary = {
	"a": "M10 70 L22 10 L38 10 L50 70 M16 44 L44 44", "e": "M46 10 L12 10 L12 70 L46 70 M12 40 L34 40",
	"f": "M12 70 L12 10 L46 10 M12 36 L36 36 L36 48", "i": "M22 10 L38 10 M30 10 L30 70 M22 70 L38 70",
	"k": "M12 10 L12 70 M46 10 L12 44 M24 34 L48 70", "l": "M12 10 L12 70 L48 70 L48 60", "m": "M8 70 L8 10 L30 40 L52 10 L52 70",
	"n": "M12 70 L12 10 L48 70 L48 10", "p": "M12 70 L12 10 L42 10 L50 18 L50 34 L42 42 L12 42",
	"r": "M12 70 L12 10 L42 10 L50 18 L50 32 L42 40 L12 40 M30 40 L50 70",
	"rr": "M12 70 L12 10 L42 10 L50 18 L50 32 L42 40 L12 40 M30 40 L50 70 M22 40 L22 70",
	"s": "M48 10 L18 10 L10 18 L10 32 L18 40 L42 40 L50 48 L50 62 L42 70 L10 70", "t": "M8 10 L52 10 M30 10 L30 70 M22 70 L38 70",
	"u": "M12 10 L12 58 L24 70 L36 70 L48 58 L48 10", "x": "M10 10 L50 70 M50 10 L10 70 M18 40 L42 40",
	"z": "M10 10 L50 10 L10 70 L50 70 M20 40 L40 40", "tx": "M48 10 L18 10 L10 18 L10 62 L18 70 L48 70 M28 26 L28 54 L42 54",
}


## words of glyph keys; a letter the old hand lacks (b d g o ...) is {u}
static func parse_talei(text: String) -> Array:
	var keys: Array = TALEI_GLYPHS.keys()
	keys.sort_custom(func(a, b): return String(a).length() > String(b).length())
	var words: Array = []
	for raw in text.to_lower().split(" ", false):
		var w: Array = []
		var i := 0
		while i < raw.length():
			if raw[i] in ",.;:!?":
				i += 1
				continue
			var hit := ""
			for k in keys:
				if raw.substr(i, String(k).length()) == k:
					hit = k
					break
			if hit != "":
				w.append(hit)
				i += hit.length()
			else:
				w.append({"u": raw[i]})
				i += 1
		if not w.is_empty():
			words.append(w)
	return words


static func _draw_talei_glyph(img: Image, hgt: PackedFloat32Array, key: String, origin: Vector2, sc: float, col: Color) -> void:
	# the capital turned to face the left: x mirrored inside its 60-wide cell
	var toks := String(TALEI_GLYPHS[key]).replace("M", " M ").replace("L", " L ").split(" ", false)
	var cur := Vector2.ZERO
	var i := 0
	while i < toks.size():
		var t := toks[i]
		if (t == "M" or t == "L") and i + 2 < toks.size():
			var p := origin + Vector2(60.0 - float(toks[i + 1]), float(toks[i + 2])) * sc
			if t == "L":
				_seg(img, hgt, cur, p, 2.6 * sc, col, 0.9)
			cur = p
			i += 3
		else:
			i += 1


## a sandstone panel with the text cut in the old hand and painted red in the cuts, read from the right (the warrior stones)
static func talei_plaque_mat(text: String) -> StandardMaterial3D:
	var key := "talei::" + text
	if _cache.has(key):
		return _cache[key]
	var img := talei_plaque_image(text)
	var sm := _finish(img, _last_hgt, -2.6, 0.0, 0.9)   # negative: the letters are cut in, not raised
	_cache[key] = sm
	return sm


static func talei_plaque_image(text: String) -> Image:
	var words := parse_talei(text)
	var sc := 1.6
	var cw := 64.0 * sc
	var div := 22.0 * sc
	var n := 0
	for w in words:
		n += (w as Array).size()
	var body := n * cw + maxi(0, words.size() - 1) * div
	var img_w := clampi(int(body + 120), 384, 2048)
	var img_h := int(80.0 * sc + 90)
	var stone := Color(0.62, 0.52, 0.42)
	var img := Image.create(img_w, img_h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(img_w * img_h)
	for py in range(img_h):
		for px in range(img_w):
			var g := 0.9 + 0.12 * fposmod(sin(float(px) * 3.17 + float(py) * 41.3) * 9871.2, 1.0) + 0.05 * sin(float(py) * 0.21)
			img.set_pixel(px, py, Color(stone.r * g, stone.g * g, stone.b * g, 1.0))
	var x := img_w - (img_w - body) * 0.5   # read from the right: the first word's first letter at the right edge
	var y := (img_h - 80.0 * sc) * 0.5
	for wi in range(words.size()):
		for g in words[wi]:
			x -= cw
			if g is String:
				_draw_talei_glyph(img, hgt, g, Vector2(x, y), sc, TALEI_RED)
		if wi < words.size() - 1:
			x -= div
			_dot(img, hgt, Vector2(x + div * 0.5, y + 30 * sc), 3.4 * sc, TALEI_RED, 0.9)
			_dot(img, hgt, Vector2(x + div * 0.5, y + 52 * sc), 3.4 * sc, TALEI_RED, 0.9)
	_last_hgt = hgt
	return img


# ---------------------------------------------------------------- strokes into an image and a height field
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
			var al := clampf(rad + 0.65 - p.distance_to(a + ab * t), 0.0, 1.0)
			if al > 0.01:
				img.set_pixel(px, py, img.get_pixel(px, py).lerp(col, al))
				hgt[py * iw + px] = maxf(hgt[py * iw + px], elev * al)


static func _dot(img: Image, hgt: PackedFloat32Array, c: Vector2, rad: float, col: Color, elev: float) -> void:
	_seg(img, hgt, c, c, rad, col, elev)


static func _ring(img: Image, hgt: PackedFloat32Array, c: Vector2, rad: float, half_w: float, col: Color, elev: float) -> void:
	var segs := clampi(int(rad * 2.0), 16, 48)
	var prev := c + Vector2(rad, 0.0)
	for i in range(1, segs + 1):
		var a := float(i) / float(segs) * TAU
		var nxt := c + Vector2(cos(a), sin(a)) * rad
		_seg(img, hgt, prev, nxt, half_w, col, elev)
		prev = nxt


static func _finish(img: Image, hgt: PackedFloat32Array, strength: float, metal: float, rough: float) -> StandardMaterial3D:
	var iw := img.get_width()
	var ih := img.get_height()
	var nimg := Image.create(iw, ih, false, Image.FORMAT_RGBA8)
	for py in range(ih):
		for px in range(iw):
			var dx := (hgt[py * iw + mini(iw - 1, px + 1)] - hgt[py * iw + maxi(0, px - 1)]) * strength
			var dy := (hgt[mini(ih - 1, py + 1) * iw + px] - hgt[maxi(0, py - 1) * iw + px]) * strength
			var n := Vector3(-dx, -dy, 1.0).normalized()
			nimg.set_pixel(px, py, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	img.generate_mipmaps()
	nimg.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nimg)
	sm.metallic = metal
	sm.roughness = rough
	return sm
