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


# ---------------------------------------------------------------- Vothic (the redrawn 33 letters from Latin minuscules, 60 x 86)
const VOTHIC_ASH_WHITE := Color(0.92, 0.89, 0.84)
const VOTHIC_GOLD := Color(0.93, 0.73, 0.28)
const VOTHIC_PURPLE := Color(0.30, 0.10, 0.41)

const VOTHIC_GLYPHS: Dictionary = {
	"a":   ["M44 38 Q36 26 24 30 Q12 36 14 48 Q16 60 28 60 Q38 60 44 48 L44 30 Q44 20 52 20 Q58 22 54 28 M44 48 L44 56 Q46 64 56 62", ""],
	"b":   ["M14 22 L14 12 Q14 2 22 3 Q29 6 26 13 Q23 17 19 13 M14 22 L14 58 M14 40 L30 30 L44 44 L30 60 L14 56 M7 31 L21 21", ""],
	"ch":  ["M36 32 L22 30 L10 44 L22 60 L36 55 M40 22 L40 12 Q40 2 48 3 Q55 6 52 13 Q49 17 45 13 M40 22 L40 58 M40 42 L50 32 L56 42 L56 58 M56 58 Q58 66 67 63 M33 35 L47 25", ""],
	"chh": ["M36 32 L22 30 L10 44 L22 60 L36 55 M40 22 L40 12 Q40 2 48 3 Q55 6 52 13 Q49 17 45 13 M40 22 L40 58 M40 42 L50 32 L56 42 L56 58 M56 58 Q58 66 67 63 M33 35 L47 25", "M50 18 L57 7 L62 14"],
	"d":   ["M40 36 L26 30 L12 44 L26 60 L40 54 M40 22 L40 12 Q40 2 48 3 Q55 6 52 13 Q49 17 45 13 M40 22 L40 58 M40 58 Q42 66 51 63 M33 33 L47 23", ""],
	"dh":  ["M40 36 L26 30 L12 44 L26 60 L40 54 M40 22 L40 12 Q40 2 48 3 Q55 6 52 13 Q49 17 45 13 M40 22 L40 58 M40 58 Q42 66 51 63 M33 33 L47 23", "M30 20 L56 11"],
	"e":   ["M12 46 L46 42 Q44 26 28 29 Q12 33 14 48 Q18 62 32 60 Q42 58 46 52 Q50 48 54 52 M46 42 Q54 40 52 34 Q48 30 44 34", ""],
	"g":   ["M42 36 L28 30 L14 42 L26 56 L42 50 M42 30 L42 74 Q42 88 28 86 Q16 84 18 74 Q22 66 30 72 M35 69 L49 59", ""],
	"h":   ["M12 22 L12 12 Q12 2 20 3 Q27 6 24 13 Q21 17 17 13 M12 22 L12 58 M12 58 Q10 66 1 63 M12 44 L24 30 L38 34 L42 46 L42 58 M42 58 Q44 66 53 63 M5 35 L19 25", ""],
	"hl":  ["M24 22 L24 12 Q24 2 32 3 Q39 6 36 13 Q33 17 29 13 M24 22 L24 50 L34 60 L48 52 M17 41 L31 31", "M40 22 L47 11 L52 18"],
	"i":   ["M20 32 Q30 26 30 38 L30 52 Q30 62 40 58 M26 14 L31 8 L36 14 L31 20 Z", ""],
	"k":   ["M12 22 L12 12 Q12 2 20 3 Q27 6 24 13 Q21 17 17 13 M12 22 L12 58 M12 58 Q10 66 1 63 M46 26 L30 38 L14 46 L30 50 L44 62 M5 35 L19 25", ""],
	"kh":  ["M12 22 L12 12 Q12 2 20 3 Q27 6 24 13 Q21 17 17 13 M12 22 L12 58 M12 58 Q10 66 1 63 M46 26 L30 38 L14 46 L30 50 L44 62 M5 35 L19 25", "M28 22 L35 11 L40 18"],
	"l":   ["M24 22 L24 12 Q24 2 32 3 Q39 6 36 13 Q33 17 29 13 M24 22 L24 50 L34 60 L48 52 M17 41 L31 31", ""],
	"m":   ["M2 30 L8 34 L8 58 M8 58 Q6 66 -3 63 M8 42 L18 30 L28 36 L28 58 M28 42 L38 30 L48 36 L48 58 M48 58 Q50 66 59 63 M21 53 L35 43", ""],
	"n":   ["M6 30 L12 34 L12 58 M12 58 Q10 66 1 63 M12 42 L24 30 L38 34 L42 46 L42 58 M42 58 Q44 66 53 63 M35 51 L49 41", ""],
	"ng":  ["M6 30 L12 34 L12 58 M12 58 Q10 66 1 63 M12 42 L24 30 L38 34 L42 46 L42 58 M42 58 Q44 66 53 63 M35 51 L49 41", "M42 62 L42 76 Q42 88 32 86 Q26 84 28 78"],
	"o":   ["M30 29 Q12 30 14 46 Q16 60 30 60 Q44 60 46 46 Q48 30 30 29 M30 29 Q30 16 40 14 Q46 14 44 20", ""],
	"p":   ["M6 30 L14 34 L14 76 Q14 88 4 84 Q0 80 6 76 M14 40 L30 30 L44 44 L30 58 L14 52 M7 73 L21 63", ""],
	"ph":  ["M6 30 L14 34 L14 76 Q14 88 4 84 Q0 80 6 76 M14 40 L30 30 L44 44 L30 58 L14 52 M7 73 L21 63", "M44 20 L51 9 L56 16"],
	"r":   ["M6 30 L14 34 L14 58 M14 58 Q12 66 3 63 M14 44 L28 30 L44 34 L52 28 M7 51 L21 41", ""],
	"rh":  ["M6 30 L14 34 L14 58 M14 58 Q12 66 3 63 M14 44 L28 30 L44 34 L52 28 M7 51 L21 41", "M14 64 L14 76 Q14 88 24 86 Q30 84 28 78"],
	"s":   ["M46 32 L30 28 L16 38 L42 48 L30 60 L12 56 L6 60 M46 32 L52 26 M22 48 L36 38", ""],
	"sh":  ["M48 14 Q46 2 36 4 Q26 8 28 22 L30 74 Q30 88 18 86 Q10 84 12 78 Q16 72 22 78 M16 36 L44 36 L50 31", ""],
	"t":   ["M24 12 L24 52 L34 60 L48 54 M8 30 L44 30 L50 24 M8 30 L4 36 M17 49 L31 39", ""],
	"th":  ["M24 12 L24 52 L34 60 L48 54 M8 30 L44 30 L50 24 M8 30 L4 36 M17 49 L31 39", "M30 14 L37 3 L42 10"],
	"tz":  ["M16 12 L16 52 L24 60 M6 30 L46 30 L22 60 L50 60 L56 52 M6 30 L2 36 M30 45 L42 45", ""],
	"tzh": ["M16 12 L16 52 L24 60 M6 30 L46 30 L22 60 L50 60 L56 52 M6 30 L2 36 M30 45 L42 45", "M44 18 L51 7 L56 14"],
	"u":   ["M6 30 Q14 28 14 38 L14 48 Q16 60 28 60 Q40 60 40 48 L40 30 Q40 22 48 24 M40 48 L40 56 Q42 64 52 62", ""],
	"ï":   ["M20 32 Q30 26 30 38 L30 52 Q30 62 40 58 M20 20 L25 12 M40 20 L35 12", ""],
	"v":   ["M4 26 L10 32 L30 62 L50 32 Q54 24 46 22 Q40 22 42 30 M13 51 L27 41", ""],
	"y":   ["M4 26 L10 32 L30 56 M52 26 L48 32 L24 78 Q18 90 8 84 Q2 80 8 74", ""],
	"z":   ["M8 30 L46 30 L14 60 L52 60 M18 45 L42 45 M8 30 L4 36 M46 30 L52 24 M52 60 L56 66", ""],
}


static func parse_vothic(text: String) -> Array:
	var keys: Array = VOTHIC_GLYPHS.keys()
	keys.sort_custom(func(a, b): return String(a).length() > String(b).length())
	var s := text.to_lower().replace("ɨ", "ï").replace("’", "'").replace("‘", "'")
	var words: Array = []
	var cur: Array = []
	var i := 0
	while i < s.length():
		var c := s[i]
		if c in " \t\n-":
			if not cur.is_empty():
				words.append(cur)
				cur = []
			i += 1
			continue
		if c in "',.":
			cur.append({"p": c})
			i += 1
			continue
		var hit := ""
		for k in keys:
			if s.substr(i, String(k).length()) == k:
				hit = k
				break
		if hit != "":
			cur.append(hit)
			i += hit.length()
		else:
			cur.append({"u": c})
			i += 1
	if not cur.is_empty():
		words.append(cur)
	return words


static func _draw_svg_path_nib(img: Image, hgt: PackedFloat32Array, path_str: String, origin: Vector2, sc: float, col: Color, elev: float, use_nib: bool = true) -> void:
	if path_str.is_empty():
		return
	var norm := path_str.replace("M", " M ").replace("L", " L ").replace("Q", " Q ").replace("Z", " Z ")
	var toks := norm.split(" ", false)
	var nib_steps := [0, 3, 6] if use_nib else [0]
	for nib_i in nib_steps:
		var off := origin + Vector2(float(nib_i) * 0.62 * sc, -float(nib_i) * 0.62 * sc)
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
					_seg(img, hgt, cur, start_p, 1.5 * sc, col, elev)
					cur = start_p
				continue
			if cmd == "M" and idx + 1 < toks.size():
				cur = off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				start_p = cur
				cmd = "L"
				idx += 2
			elif cmd == "L" and idx + 1 < toks.size():
				var p := off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				_seg(img, hgt, cur, p, 1.5 * sc, col, elev)
				cur = p
				idx += 2
			elif cmd == "Q" and idx + 3 < toks.size():
				var qp := off + Vector2(float(toks[idx]), float(toks[idx + 1])) * sc
				var ep := off + Vector2(float(toks[idx + 2]), float(toks[idx + 3])) * sc
				var p0 := cur
				for st in range(1, 7):
					var u := float(st) / 6.0
					var om := 1.0 - u
					var pt := p0 * (om * om) + qp * (2.0 * om * u) + ep * (u * u)
					_seg(img, hgt, cur, pt, 1.5 * sc, col, elev)
					cur = pt
				idx += 4
			else:
				idx += 1


static func vothic_plaque_mat(text: String, scheme: String = "purple_gold") -> StandardMaterial3D:
	var key := "vothic::" + scheme + "::" + text
	if _cache.has(key):
		return _cache[key]
	var img := vothic_plaque_image(text, scheme)
	var sm := _finish(img, _last_hgt, -2.2 if scheme == "marble" else 2.2, 0.15 if scheme == "purple_gold" else 0.0, 0.55)
	_cache[key] = sm
	return sm


static func vothic_plaque_image(text: String, scheme: String = "purple_gold") -> Image:
	var words := parse_vothic(text)
	var sc := 1.5
	var gw := 62.0 * sc
	var pw := 26.0 * sc
	var gap := 28.0 * sc
	var body := 0.0
	for wi in range(words.size()):
		if wi > 0:
			body += gap
		for tok in words[wi]:
			body += pw if (tok is Dictionary and (tok as Dictionary).has("p")) else gw
	var img_w := clampi(int(body + 120), 384, 2048)
	var img_h := int(96.0 * sc + 70)
	var ground := VOTHIC_PURPLE if scheme == "purple_gold" else (Color(0.88, 0.85, 0.80) if scheme == "marble" else Color(0.20, 0.19, 0.18))
	var ink_col := VOTHIC_ASH_WHITE if scheme != "marble" else VOTHIC_PURPLE
	var mrk_col := VOTHIC_GOLD
	var img := Image.create(img_w, img_h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(img_w * img_h)
	for py in range(img_h):
		for px in range(img_w):
			var g := 0.94 + 0.08 * fposmod(sin(float(px) * 7.13 + float(py) * 53.7) * 19457.3, 1.0)
			img.set_pixel(px, py, Color(ground.r * g, ground.g * g, ground.b * g, 1.0))
	var x := (img_w - body) * 0.5
	var y := (img_h - 92.0 * sc) * 0.5
	for wi in range(words.size()):
		if wi > 0:
			x += gap
		for tok in words[wi]:
			if tok is String:
				var pair: Array = VOTHIC_GLYPHS[tok]
				_draw_svg_path_nib(img, hgt, String(pair[0]), Vector2(x, y), sc, ink_col, 0.85)
				if String(pair[1]) != "":
					_draw_svg_path_nib(img, hgt, String(pair[1]), Vector2(x, y), sc, mrk_col, 0.95)
				x += gw
			elif tok is Dictionary and (tok as Dictionary).has("p"):
				var pc := String((tok as Dictionary)["p"])
				if pc == ".":
					_draw_svg_path_nib(img, hgt, "M14 44 L22 52 L14 60 L6 52 Z", Vector2(x, y), sc, mrk_col, 0.95, false)
				elif pc == "'":
					_draw_svg_path_nib(img, hgt, "M10 52 L18 40", Vector2(x, y), sc, mrk_col, 0.90)
				else:
					_draw_svg_path_nib(img, hgt, "M12 50 L8 62", Vector2(x, y), sc, ink_col, 0.85)
				x += pw
			else:
				x += gw * 0.5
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


# ---------------------------------------------------------------- Eternian (72 signs + 10 numerals + 4 frames from core/script/eternian-signs.json)
const ET_INK_BLACK := Color(0.086, 0.086, 0.10)
const ET_INK_WHITE := Color(0.957, 0.945, 0.91)
const ET_SEAL_VERM := Color(0.722, 0.161, 0.118)
const ET_INK_GOLD := Color(0.875, 0.690, 0.220)
const ET_COBALT_BG := Color(0.122, 0.247, 0.478)
const ET_PORC_BG := Color(0.949, 0.937, 0.910)

static var _et_json: Dictionary = {}


static func _ensure_eternian_json() -> Dictionary:
	if not _et_json.is_empty():
		return _et_json
	for p in ["res://data/script/eternian-signs.json", ProjectSettings.globalize_path("res://../core/script/eternian-signs.json")]:
		if FileAccess.file_exists(p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary:
				_et_json = parsed as Dictionary
				return _et_json
	return _et_json


static func _fill_et_polys(img: Image, hgt: PackedFloat32Array, polys: Array, origin: Vector2, sc: float, col: Color, elev: float) -> void:
	var iw := img.get_width()
	var ih := img.get_height()
	for raw_poly in polys:
		var poly_arr: Array = raw_poly as Array
		if poly_arr.size() < 3:
			continue
		var pts := PackedVector2Array()
		var min_y := 1e9
		var max_y := -1e9
		for pt in poly_arr:
			var p2 := origin + Vector2(float(pt[0]), float(pt[1])) * sc
			pts.append(p2)
			min_y = minf(min_y, p2.y)
			max_y = maxf(max_y, p2.y)
		# Scanline fill + crisp edge anti-alias stroke
		for py in range(clampi(int(floorf(min_y)), 0, ih - 1), clampi(int(ceilf(max_y)), 0, ih - 1) + 1):
			var y_mid := float(py) + 0.5
			var xs: Array[float] = []
			var m := pts.size()
			for i in range(m):
				var a := pts[i]
				var b := pts[(i + 1) % m]
				if (a.y <= y_mid and b.y > y_mid) or (b.y <= y_mid and a.y > y_mid):
					xs.append(a.x + (y_mid - a.y) * (b.x - a.x) / (b.y - a.y))
			xs.sort()
			var k := 0
			while k + 1 < xs.size():
				for px in range(clampi(int(floorf(xs[k])), 0, iw - 1), clampi(int(ceilf(xs[k + 1])), 0, iw - 1) + 1):
					img.set_pixel(px, py, col)
					hgt[py * iw + px] = maxf(hgt[py * iw + px], elev)
				k += 2
		for i in range(pts.size()):
			_seg(img, hgt, pts[i], pts[(i + 1) % pts.size()], 0.7 * sc, col, elev)


static func eternian_plaque_mat(items: Array, dir: String = "h", scheme: String = "office") -> StandardMaterial3D:
	var key := "eternian::" + scheme + "::" + dir + "::" + "|".join(PackedStringArray(items))
	if _cache.has(key):
		return _cache[key]
	var img := eternian_plaque_image(items, dir, scheme)
	var sm := _finish(img, _last_hgt, -2.0 if scheme == "stone" else 2.2, 0.25 if scheme == "heir" else 0.0, 0.30 if scheme in ["office", "heir"] else 0.72)
	_cache[key] = sm
	return sm


static func eternian_plaque_image(items: Array, dir: String = "h", scheme: String = "office") -> Image:
	var db := _ensure_eternian_json()
	var signs: Dictionary = db.get("signs", {}) as Dictionary
	var frames: Dictionary = db.get("frames", {}) as Dictionary
	var expanded: Array = []
	var next_gold := false
	for raw_it in items:
		var it := String(raw_it)
		if it == "!gold":
			next_gold = true
			continue
		if it.begins_with("#"):
			for i in range(1, it.length()):
				var nk := "n" + it[i]
				if signs.has(nk):
					expanded.append({"k": "sign", "v": nk, "g": next_gold})
			next_gold = false
		elif it.contains(":"):
			expanded.append({"k": "framed", "v": it, "g": next_gold})
			next_gold = false
		elif signs.has(it):
			expanded.append({"k": "sign", "v": it, "g": next_gold})
			next_gold = false

	var sc := 3.2
	var cell := 40.0 * sc
	var gap := 8.0 * sc
	var cnt := maxi(1, expanded.size())
	var body_w := cell if dir == "v" else (cnt * cell + (cnt - 1) * gap)
	var body_h := (cnt * cell + (cnt - 1) * gap) if dir == "v" else cell
	var img_w := clampi(int(body_w + 80.0), 256, 2048)
	var img_h := clampi(int(body_h + 80.0), 256, 2048)

	var bg := ET_PORC_BG
	var ink := ET_INK_BLACK
	var seal := ET_SEAL_VERM
	if scheme == "shop":
		bg = ET_COBALT_BG; ink = ET_INK_WHITE; seal = ET_INK_WHITE
	elif scheme == "heir":
		bg = ET_INK_BLACK; ink = ET_INK_GOLD; seal = ET_INK_GOLD
	elif scheme == "stone":
		bg = Color(0.58, 0.57, 0.55); ink = Color(0.18, 0.18, 0.20); seal = ink

	var img := Image.create(img_w, img_h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(img_w * img_h)
	for py in range(img_h):
		for px in range(img_w):
			var g := 0.96 + 0.06 * fposmod(sin(float(px) * 9.31 + float(py) * 47.1) * 15731.9, 1.0)
			img.set_pixel(px, py, Color(bg.r * g, bg.g * g, bg.b * g, 1.0))

	var cur := Vector2((img_w - body_w) * 0.5, (img_h - body_h) * 0.5)
	for e in expanded:
		var ed: Dictionary = e as Dictionary
		var use_ink := ET_INK_GOLD if bool(ed["g"]) else ink
		if String(ed["k"]) == "sign":
			var sd: Dictionary = signs[String(ed["v"])] as Dictionary
			_fill_et_polys(img, hgt, sd["polys"] as Array, cur, sc, use_ink, 0.88)
		else:
			var parts := String(ed["v"]).split(":", false)
			if parts.size() == 2 and frames.has(parts[0]) and signs.has(parts[1]):
				var fr: Dictionary = frames[parts[0]] as Dictionary
				var sg: Dictionary = signs[parts[1]] as Dictionary
				var fr_col := ET_INK_GOLD if bool(ed["g"]) else (seal if String(fr.get("ink", "")) == "seal" else use_ink)
				var bx: Array = fr["box"] as Array
				var in_orig := cur + Vector2(float(bx[0]), float(bx[1])) * sc
				var in_sc := sc * float(bx[2])
				if not bool(fr.get("over", false)):
					_fill_et_polys(img, hgt, fr["polys"] as Array, cur, sc, fr_col, 0.90)
					_fill_et_polys(img, hgt, sg["polys"] as Array, in_orig, in_sc, use_ink, 0.88)
				else:
					_fill_et_polys(img, hgt, sg["polys"] as Array, in_orig, in_sc, use_ink, 0.88)
					_fill_et_polys(img, hgt, fr["polys"] as Array, cur, sc, fr_col, 0.95)
		if dir == "v":
			cur.y += cell + gap
		else:
			cur.x += cell + gap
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


# ---------------------------------------------------------------- the Order of History's door tablets (Longsong)
## settlements/longsong/src/63-ls-signs.js `sign()`, ported: a carved lacquered tablet (a ward, a hall) on a dark
## indigo-crimson ground in a gilt border and a red one, the Order's sigil (a wheel of eight spokes round an hourglass) at
## its left, a line of six large seal-script glyphs and one of seven small under it, each glyph drawn from a seeded stroke
## list (a ring, three to five strokes or arcs, sometimes a dot), so a glyph is the same wherever it is cut. The glyphs
## stand for the hall's name and its line (the seed is their text); no English is drawn. The strokes are raised gilt.
const ORDER_GOLD := Color(0.847, 0.690, 0.282)
const ORDER_BLUE := Color(0.180, 0.353, 0.612)
const ORDER_RED := Color(0.557, 0.184, 0.141)
const ORDER_PALE := Color(0.875, 0.831, 0.706)


static func order_sign_mat(title: String, line: String = "", bg := Color(0.149, 0.110, 0.114)) -> StandardMaterial3D:
	var key := "order::%s::%s::%s" % [title, line, bg.to_html()]
	if _cache.has(key):
		return _cache[key]
	var img := order_sign_image(title, line, bg)
	var sm := _finish(img, _last_hgt, 2.2, 0.35, 0.42)
	_cache[key] = sm
	return sm


static func _order_seed(s: String) -> int:
	var h := 2166136261
	for i in s.length():
		h = ((h ^ s.unicode_at(i)) * 16777619) & 0xffffffff
	return h


static func _order_glyph(img: Image, hgt: PackedFloat32Array, c: Vector2, s: float, seed: int, col: Color, lw: float) -> void:
	var R := RandomNumberGenerator.new()
	R.seed = seed
	_ring(img, hgt, c, s * 0.46, lw * 0.5, col, 1.0)
	var n := 3 + R.randi_range(0, 2)
	for i in n:
		var a := R.randf_range(0.0, TAU)
		var r := R.randf_range(0.05, 0.38) * s
		var b := a + R.randf_range(1.2, 3.2)
		if R.randf() < 0.5:
			_seg(img, hgt, c + Vector2(cos(a), sin(a)) * r, c + Vector2(cos(b), sin(b)) * s * 0.36, lw * 0.5, col, 1.0)
		else:
			var steps := 10
			var prev := c + Vector2(cos(a), sin(a)) * r
			for k in range(1, steps + 1):
				var t := a + (b - a) * float(k) / float(steps)
				var nxt := c + Vector2(cos(t), sin(t)) * r
				_seg(img, hgt, prev, nxt, lw * 0.5, col, 1.0)
				prev = nxt
	if R.randf() < 0.6:
		_dot(img, hgt, c, s * 0.06, col, 1.0)


static func _order_sigil(img: Image, hgt: PackedFloat32Array, c: Vector2, R: float, fg: Color, bg: Color) -> void:
	var iw := img.get_width()
	for py in range(int(c.y - R), int(c.y + R) + 1):
		for px in range(int(c.x - R), int(c.x + R) + 1):
			var al := clampf(R + 0.5 - Vector2(px + 0.5, py + 0.5).distance_to(c), 0.0, 1.0)
			if al > 0.0 and px >= 0 and py >= 0 and px < iw and py < img.get_height():
				img.set_pixel(px, py, img.get_pixel(px, py).lerp(bg, al))
	_ring(img, hgt, c, R * 0.86, R * 0.04, fg, 1.0)
	_ring(img, hgt, c, R * 0.62, R * 0.02, fg, 0.8)
	for i in 8:
		var a := float(i) / 8.0 * TAU
		var d := Vector2(cos(a), sin(a))
		_seg(img, hgt, c + d * R * 0.62, c + d * R * 0.86, R * 0.02, fg, 0.8)
		_dot(img, hgt, c + d * R * 0.74, R * 0.05, fg, 1.0)
	var hg := [Vector2(-0.3, -0.42), Vector2(0.3, -0.42), Vector2(0.04, 0.0), Vector2(0.3, 0.42), Vector2(-0.3, 0.42), Vector2(-0.04, 0.0)]
	for i in hg.size():
		_seg(img, hgt, c + (hg[i] as Vector2) * R, c + (hg[(i + 1) % hg.size()] as Vector2) * R, R * 0.025, fg, 1.0)
	for k in 6:
		var y := 0.14 + 0.22 * float(k) / 5.0
		_seg(img, hgt, c + Vector2(-0.18 * (y - 0.12) / 0.24, y) * R, c + Vector2(0.18 * (y - 0.12) / 0.24, y) * R, R * 0.02, fg, 0.9)


static func order_sign_image(title: String, line: String = "", bg := Color(0.149, 0.110, 0.114)) -> Image:
	var w := 512
	var h := 256
	var img := Image.create(w, h, true, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(w * h)
	for py in range(h):
		for px in range(w):
			var g := 0.93 + 0.07 * fposmod(sin(float(px) * 1.37 + float(py) * 17.9) * 4375.5, 1.0)
			img.set_pixel(px, py, Color(bg.r * g, bg.g * g, bg.b * g, 1.0))
	for e: Array in [[9.0, 4.5, ORDER_GOLD, 0.9], [20.0, 2.0, ORDER_RED, 0.5]]:
		var m := float(e[0])
		var corners := [Vector2(m, m), Vector2(w - m, m), Vector2(w - m, h - m), Vector2(m, h - m)]
		for i in 4:
			_seg(img, hgt, corners[i], corners[(i + 1) % 4], float(e[1]), e[2], float(e[3]))
	var sd := _order_seed(title + line)
	_order_sigil(img, hgt, Vector2(78, h * 0.5), 46.0, ORDER_GOLD, ORDER_BLUE)
	for i in 6:
		_order_glyph(img, hgt, Vector2(166 + i * 54, h * 0.5 - 34), 38.0, hash([sd, 2, i]), ORDER_GOLD, 3.4)
	for i in 7:
		_order_glyph(img, hgt, Vector2(162 + i * 46, h * 0.5 + 38), 30.0, hash([sd, 3, i]), ORDER_PALE, 2.4)
	for p: Vector2 in [Vector2(26, 26), Vector2(w - 26, 26), Vector2(26, h - 26), Vector2(w - 26, h - 26)]:
		_dot(img, hgt, p, 5.0, ORDER_GOLD, 1.0)
	_last_hgt = hgt
	return img
