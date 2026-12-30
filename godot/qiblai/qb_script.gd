extends RefCounted
## Canonical Xanadui Sound-Grid Syllabary Renderer (`godot/qiblai/qb_script.gd`).
## Faithful GDScript port of `kits/qiblai/src/89q0x-qb-xanadui.js` & `89q0y-qb-script.js`
## (origin: `lore/tongues-of-krator.html`), rendering crisp normal-mapped plaques, Decree steles,
## horizontal frieze bands, and prayer-wheel mantra bands with ZERO English/Latin letters.

const ASP := "M44 62 Q58 60 56 72 Q53 82 43 76"
const RET := "M14 22 Q4 16 8 8 L16 6"

const CONSONANT_PATHS := {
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

const CONS_TABLE := {
	"k": ["k", ""], "kh": ["k", ASP], "g": ["g", ""], "gh": ["g", ASP], "ṅ": ["ṅ", ""],
	"c": ["c", ""], "ch": ["c", ASP], "j": ["j", ""], "jh": ["j", ASP], "ñ": ["ñ", ""],
	"ṭ": ["t", RET], "ṭh": ["t", RET + " " + ASP], "ḍ": ["d", RET], "ḍh": ["d", RET + " " + ASP], "ṇ": ["n", RET],
	"t": ["t", ""], "th": ["t", ASP], "d": ["d", ""], "dh": ["d", ASP], "n": ["n", ""],
	"p": ["p", ""], "ph": ["p", ASP], "b": ["b", ""], "bh": ["b", ASP], "m": ["m", ""],
	"y": ["y", ""], "r": ["r", ""], "l": ["l", ""], "w": ["w", ""],
	"ś": ["ś", ""], "s": ["s", ""], "q": ["q", ""], "x": ["x", ""],
}

const CONS_KEYS := [
	"ṭh", "ḍh", "kh", "gh", "ch", "jh", "th", "dh", "ph", "bh",
	"k", "g", "ṅ", "c", "j", "ñ", "ṭ", "ḍ", "ṇ", "t", "d", "n", "p", "b", "m", "y", "r", "l", "w", "ś", "s", "q", "x",
]

const IND_VOWELS := {
	"a": "M8 30 L28 20 L50 30 M28 20 L28 62 M12 46 L44 46 L44 62",
	"i": "M16 28 L21 36 M38 28 L43 36 M27 50 L32 58",
	"u": "M14 22 L14 62 L48 62 M14 22 L22 16",
	"e": "M12 22 L48 42 L12 62 Z",
	"o": "M28 20 L48 42 L28 64 L8 42 Z",
}

const VOWEL_SIGNS := {
	"ā": {"d": "M50 22 L58 22 L58 38", "below": false},
	"i": {"d": "M24 18 Q28 4 42 10", "below": false},
	"ī": {"d": "M14 16 Q26 0 44 8 L48 16", "below": false},
	"u": {"d": "M28 66 L28 78 L38 78", "below": true},
	"ū": {"d": "M22 66 L22 78 M34 66 L34 78", "below": true},
	"e": {"d": "M20 18 L12 8", "below": false},
	"ai": {"d": "M20 18 L12 8 M30 18 L22 8", "below": false},
	"o": {"d": "M20 18 L12 8 M50 22 L58 22 L58 38", "below": false},
	"au": {"d": "M20 18 L12 8 M30 18 L22 8 M50 22 L58 22 L58 38", "below": false},
}

const VOWEL_KEYS := ["ai", "au", "ā", "ī", "ū", "a", "i", "u", "e", "o"]

# Canonical Decree, Qiblai & 8-Order Sacred Syllabary Verses (ZERO English, ZERO 8x copy-pasted panels!)
const TEXT_SONG := "Ĩ Xānadu did Qublā Xān, a satetlī peleshā-dhom dikrī. We Ālph, da sekrid riwa, rã."
const TEXT_GATE := "Qiblai."
const TEXT_HALL := "Ḍikrī."
const TEXT_WHEEL := "Qublā Xān Ḍikrī Gīt."
const TEXT_HEAL := "Ĩ Xānadu śānti-līlā qāma-kṣema padma-gīt, prāṇa-rakṣa ḍikrī."
const ORDER_VERSES := [
	"Agni Cakṣu Ḍikrī, Jwālā Rakṣa.",      # 0 Crimson — Flashing Eye Vigil
	"Lōṅsōṅ Kāla Gīt, Smṛti Xānadu.",      # 1 Saffron — History Monks Chronicle
	"Swarṇa Dīpa Cakra, Qublā Nāda.",      # 2 Gold — Order of the Beacon
	"Harita Parṇa Dhyāna, Śānti Vana.",    # 3 Green — Viridian Thought
	"Nīla Jala Sūtra, Ālph Pravāha.",      # 4 Turquoise — Iridescent Hydraulic
	"Ākāśa Swapna Tārā, Grēṭ Āil.",        # 5 Blue — Azure Dream Observatory
	"Vajra Vāyu Kavaca, Dharma Sēnā.",     # 6 Violet — Violet Storm Protectors
	"Śweta Padma Karuṇā, Ārogya Seva.",    # 7 White — White Lily Mercy & Healing
]

static var _mat_cache := {}


static func parse(text: String) -> Array:
	var s := text.to_lower()
	s = s.replace("ã", "aṃ").replace("ĩ", "iṃ").replace("ũ", "uṃ").replace("õ", "oṃ").replace("ẽ", "eṃ")
	s = s.replace("sh", "ś").replace("ny", "ñ").replace("aa", "ā").replace("ii", "ī").replace("uu", "ū")
	var words: Array = []
	var cur: Array = []
	var cl: Array = []
	var i := 0
	var n := s.length()
	while i < n:
		var ch := s[i]
		if ch == " " or ch == "\t" or ch == "\n":
			if not cl.is_empty():
				cur.append({"c": cl.duplicate(), "v": ""})
				cl.clear()
			if not cur.is_empty():
				words.append(cur.duplicate())
				cur.clear()
			i += 1
			continue
		if ch == "." or ch == "!" or ch == "?":
			if not cl.is_empty():
				cur.append({"c": cl.duplicate(), "v": ""})
				cl.clear()
			cur.append({"p": "wheel"})
			i += 1
			continue
		if ch == "," or ch == ";":
			if not cl.is_empty():
				cur.append({"c": cl.duplicate(), "v": ""})
				cl.clear()
			cur.append({"p": "bar"})
			i += 1
			continue
		if ch == "-" or ch == "'":
			i += 1
			continue
		if ch == "ṃ":
			if not cur.is_empty() and cl.is_empty():
				(cur[cur.size() - 1] as Dictionary)["n"] = true
			i += 1
			continue
		var matched := false
		for ck: String in CONS_KEYS:
			if s.substr(i, ck.length()) == ck:
				cl.append(ck)
				i += ck.length()
				matched = true
				break
		if matched:
			continue
		for vk: String in VOWEL_KEYS:
			if s.substr(i, vk.length()) == vk:
				cur.append({"c": cl.duplicate(), "v": vk})
				cl.clear()
				i += vk.length()
				matched = true
				break
		if matched:
			continue
		i += 1
	if not cl.is_empty():
		cur.append({"c": cl.duplicate(), "v": ""})
	if not cur.is_empty():
		words.append(cur)
	return words


static func _plot_disk(img: Image, hgt: PackedFloat32Array, w: int, h: int, cx: float, cy: float, r: float, col: Color, hv: float) -> void:
	var x0 := maxi(0, int(floor(cx - r - 1.0)))
	var x1 := mini(w - 1, int(ceil(cx + r + 1.0)))
	var y0 := maxi(0, int(floor(cy - r - 1.0)))
	var y1 := mini(h - 1, int(ceil(cy + r + 1.0)))
	var r2 := r * r
	for py in range(y0, y1 + 1):
		var dy := float(py) - cy
		for px in range(x0, x1 + 1):
			var dx := float(px) - cx
			var d2 := dx * dx + dy * dy
			if d2 <= r2:
				var k := clampf(1.0 - sqrt(d2) / maxf(r, 0.5), 0.0, 1.0)
				var a := smoothstep(0.0, 0.45, k)
				var prev := img.get_pixel(px, py)
				img.set_pixel(px, py, prev.lerp(col, a))
				var idx := py * w + px
				hgt[idx] = maxf(hgt[idx], hv * a)


static func _stroke_seg(img: Image, hgt: PackedFloat32Array, w: int, h: int, a: Vector2, b: Vector2, rad: float, col: Color, hv: float) -> void:
	var dist := a.distance_to(b)
	var steps := maxi(1, int(ceil(dist / maxf(0.45, rad * 0.45))))
	for s in range(steps + 1):
		var p := a.lerp(b, float(s) / float(steps))
		_plot_disk(img, hgt, w, h, p.x, p.y, rad, col, hv)


static func _stroke_quad(img: Image, hgt: PackedFloat32Array, w: int, h: int, p0: Vector2, p1: Vector2, p2: Vector2, rad: float, col: Color, hv: float) -> void:
	var approx := p0.distance_to(p1) + p1.distance_to(p2)
	var steps := maxi(4, int(ceil(approx / maxf(0.6, rad * 0.55))))
	var prev := p0
	for s in range(1, steps + 1):
		var t := float(s) / float(steps)
		var q := p0.lerp(p1, t).lerp(p1.lerp(p2, t), t)
		_stroke_seg(img, hgt, w, h, prev, q, rad, col, hv)
		prev = q


static func _draw_svg_path(img: Image, hgt: PackedFloat32Array, w: int, h: int, d: String, ox: float, oy: float, sc: float, rad: float, col: Color, hv: float) -> void:
	var spaced := d.replace("M", " M ").replace("L", " L ").replace("Q", " Q ").replace("Z", " Z ")
	var toks := spaced.split(" ", false)
	var i := 0
	var cur := Vector2.ZERO
	var start := Vector2.ZERO
	var cmd := ""
	while i < toks.size():
		var tk := toks[i]
		if tk in ["M", "L", "Q", "Z"]:
			cmd = tk
			i += 1
			if cmd == "Z":
				_stroke_seg(img, hgt, w, h, cur, start, rad, col, hv)
				cur = start
			continue
		if cmd == "M" and i + 1 < toks.size():
			cur = Vector2(ox + float(toks[i]) * sc, oy + float(toks[i + 1]) * sc)
			start = cur
			cmd = "L"
			i += 2
		elif cmd == "L" and i + 1 < toks.size():
			var nxt := Vector2(ox + float(toks[i]) * sc, oy + float(toks[i + 1]) * sc)
			_stroke_seg(img, hgt, w, h, cur, nxt, rad, col, hv)
			cur = nxt
			i += 2
		elif cmd == "Q" and i + 3 < toks.size():
			var ctrl := Vector2(ox + float(toks[i]) * sc, oy + float(toks[i + 1]) * sc)
			var nxt := Vector2(ox + float(toks[i + 2]) * sc, oy + float(toks[i + 3]) * sc)
			_stroke_quad(img, hgt, w, h, cur, ctrl, nxt, rad, col, hv)
			cur = nxt
			i += 4
		else:
			i += 1


static func _draw_nib(img: Image, hgt: PackedFloat32Array, w: int, h: int, d: String, ox: float, oy: float, sc: float, col: Color, hv: float) -> void:
	# Broad calligraphic nib stroke (chisel angled 45 deg, 3 offset passes for crisp weight)
	var rad := maxf(1.0, 1.55 * sc)
	for pass_i in range(3):
		var off := float(pass_i) * 1.15 * sc
		_draw_svg_path(img, hgt, w, h, d, ox + off, oy - off * 0.7, sc, rad, col, hv)


static func _draw_wheel_punct(img: Image, hgt: PackedFloat32Array, w: int, h: int, ox: float, oy: float, sc: float, col: Color) -> void:
	var c := Vector2(ox + 20.0 * sc, oy + 42.0 * sc)
	var r_out := 12.0 * sc
	var r_in := 3.2 * sc
	var rad := maxf(1.0, 1.3 * sc)
	var segs := 24
	for j in range(segs):
		# Canonical fractured upper-right rim gap (Broken Station in the sky!)
		if j == 2 or j == 3:
			continue
		var a0 := TAU * float(j) / float(segs)
		var a1 := TAU * float(j + 1) / float(segs)
		_stroke_seg(img, hgt, w, h, c + Vector2(cos(a0), sin(a0)) * r_out, c + Vector2(cos(a1), sin(a1)) * r_out, rad, col, 0.9)
	for j in range(segs):
		var a0 := TAU * float(j) / float(segs)
		var a1 := TAU * float(j + 1) / float(segs)
		_stroke_seg(img, hgt, w, h, c + Vector2(cos(a0), sin(a0)) * r_in, c + Vector2(cos(a1), sin(a1)) * r_in, rad * 0.85, col, 0.9)
	for sp in range(8):
		var a := float(sp) * PI * 0.25
		_stroke_seg(img, hgt, w, h, c + Vector2(cos(a), sin(a)) * r_in, c + Vector2(cos(a), sin(a)) * r_out, rad * 0.85, col, 0.85)


static func _measure_line(words: Array, sc: float) -> float:
	var x := 0.0
	var gap := 20.0 * sc
	for wd_v: Variant in words:
		for tok_v: Variant in (wd_v as Array):
			var tok: Dictionary = tok_v
			if tok.has("p"):
				x += (40.0 if str(tok["p"]) == "wheel" else 24.0) * sc
			else:
				x += 66.0 * sc
		x += gap
	return maxf(0.0, x - gap)


static func _draw_line(img: Image, hgt: PackedFloat32Array, w: int, h: int, words: Array, x0: float, y0: float, sc: float, ink: Color, mk: Color, wh: Color) -> float:
	var cx := x0
	var gap := 20.0 * sc
	for wd_v: Variant in words:
		for tok_v: Variant in (wd_v as Array):
			var tok: Dictionary = tok_v
			if tok.has("p"):
				if str(tok["p"]) == "wheel":
					_draw_wheel_punct(img, hgt, w, h, cx, y0, sc, wh)
					cx += 40.0 * sc
				else:
					_draw_nib(img, hgt, w, h, "M12 22 L12 62", cx, y0, sc, ink, 0.85)
					cx += 24.0 * sc
				continue
			var cons: Array = tok.get("c", [])
			var v := str(tok.get("v", ""))
			if cons.is_empty():
				var base := "a"
				if v.begins_with("i") or v.begins_with("ī"):
					base = "i"
				elif v.begins_with("u") or v.begins_with("ū"):
					base = "u"
				elif v.begins_with("e"):
					base = "e"
				elif v.begins_with("o"):
					base = "o"
				_draw_nib(img, hgt, w, h, IND_VOWELS[base], cx, y0, sc, ink, 0.85)
				if v in ["ā", "ī", "ū"]:
					_draw_nib(img, hgt, w, h, VOWEL_SIGNS["ā"]["d"], cx, y0, sc, ink, 0.85)
				elif v in ["ai", "au"]:
					_draw_nib(img, hgt, w, h, VOWEL_SIGNS[v]["d"], cx, y0, sc, ink, 0.85)
			else:
				var c0: Array = CONS_TABLE[str(cons[0])]
				_draw_nib(img, hgt, w, h, CONSONANT_PATHS[str(c0[0])], cx, y0, sc, ink, 0.85)
				if str(c0[1]) != "":
					_draw_nib(img, hgt, w, h, str(c0[1]), cx, y0, sc, mk, 0.85)
				for ci in range(1, cons.size()):
					var ck: Array = CONS_TABLE[str(cons[ci])]
					var sx := cx + 13.0 * sc
					var sy := y0 + (52.0 + 24.0 * float(ci - 1)) * sc
					_draw_nib(img, hgt, w, h, CONSONANT_PATHS[str(ck[0])], sx, sy, sc * 0.55, ink, 0.8)
					if str(ck[1]) != "":
						_draw_nib(img, hgt, w, h, str(ck[1]), sx, sy, sc * 0.55, mk, 0.8)
				if v != "" and v != "a" and VOWEL_SIGNS.has(v):
					var vs: Dictionary = VOWEL_SIGNS[v]
					var dy := (24.0 * float(cons.size() - 1) * sc) if (bool(vs["below"]) and cons.size() > 1) else 0.0
					_draw_nib(img, hgt, w, h, str(vs["d"]), cx, y0 + dy, sc, ink, 0.85)
				elif v == "":
					var dy := (24.0 * float(cons.size() - 1) * sc) if cons.size() > 1 else 0.0
					_draw_nib(img, hgt, w, h, "M46 68 L56 80", cx, y0 + dy, sc, ink, 0.85)
			if bool(tok.get("n", false)):
				_plot_disk(img, hgt, w, h, cx + 36.0 * sc, y0 + 8.0 * sc, 3.2 * sc, ink, 0.9)
			cx += 66.0 * sc
		cx += gap
	return cx - gap - x0


static func _make_normal_map(hgt: PackedFloat32Array, w: int, h: int, strength: float) -> Image:
	var nm := Image.create(w, h, false, Image.FORMAT_RGB8)
	for py in range(h):
		var ym := maxi(0, py - 1)
		var yp := mini(h - 1, py + 1)
		for px in range(w):
			var xm := maxi(0, px - 1)
			var xp := mini(w - 1, px + 1)
			var gx := (hgt[py * w + xp] - hgt[py * w + xm]) * strength
			var gy := (hgt[yp * w + px] - hgt[ym * w + px]) * strength
			var n := Vector3(-gx, -gy, 1.0).normalized()
			nm.set_pixel(px, py, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	nm.generate_mipmaps(true)
	return nm


## Returns a textured, normal-mapped StandardMaterial3D for a centered Xanadui script plaque (gate / hall / stele).
## scheme: "maroon_gold" (gate/hall lintel), "stone_gold" (carved stele), "copper_mantra" (prayer wheel drum)
static func plaque_material(text: String, scheme := "maroon_gold", w := 768, h := 256) -> StandardMaterial3D:
	var key := "%s::%s::%dx%d" % [scheme, text, w, h]
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var img := Image.create(w, h, false, Image.FORMAT_RGB8)
	var hgt := PackedFloat32Array()
	hgt.resize(w * h)
	var bg := Color(0.32, 0.09, 0.09)
	var border := Color(0.84, 0.65, 0.22)
	var ink := Color(0.95, 0.78, 0.34)
	var mk := Color(0.98, 0.86, 0.48)
	var wh := Color(0.96, 0.80, 0.36)
	var rough := 0.46
	var metal := 0.22
	if scheme == "stone_gold":
		bg = Color(0.24, 0.22, 0.20)
		border = Color(0.82, 0.64, 0.24)
		ink = Color(0.92, 0.76, 0.36)
		mk = Color(0.88, 0.44, 0.20)
		wh = Color(0.95, 0.78, 0.32)
		rough = 0.62
		metal = 0.14
	elif scheme == "parchment_ink":
		bg = Color(0.88, 0.83, 0.71)
		border = Color(0.42, 0.14, 0.12)
		ink = Color(0.14, 0.08, 0.06)
		mk = Color(0.56, 0.14, 0.12)
		wh = Color(0.68, 0.46, 0.14)
		rough = 0.82
		metal = 0.0
	elif scheme == "copper_mantra":
		bg = Color(0.64, 0.42, 0.22)
		border = Color(0.88, 0.70, 0.28)
		ink = Color(0.18, 0.08, 0.05)
		mk = Color(0.36, 0.10, 0.08)
		wh = Color(0.94, 0.78, 0.38)
		rough = 0.38
		metal = 0.58

	for py in range(h):
		var yk := float(py) / float(h)
		for px in range(w):
			var grain := 0.94 + 0.11 * fposmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
			var grad := 1.0 + (0.12 * cos((yk - 0.5) * PI) if scheme == "copper_mantra" else 0.0)
			var c := Color(bg.r * grain * grad, bg.g * grain * grad, bg.b * grain * grad)
			var is_b := (px >= 10 and px <= 18) or (px >= w - 19 and px <= w - 11) or (py >= 10 and py <= 18) or (py >= h - 19 and py <= h - 11)
			if is_b and px >= 10 and px <= w - 11 and py >= 10 and py <= h - 11:
				c = border * grain
				hgt[py * w + px] = 0.75
			img.set_pixel(px, py, c)

	var words := parse(text)
	if scheme == "copper_mantra":
		var rows := 4
		var rh := float(h - 44) / float(rows)
		var sc := rh * 0.74 / 104.0
		for r in range(rows):
			var ry := 22.0 + float(r) * rh
			if r > 0:
				for px in range(18, w - 18):
					for dy in range(-2, 3):
						var py2 := clampi(int(ry) + dy, 0, h - 1)
						img.set_pixel(px, py2, border)
						hgt[py2 * w + px] = 0.7
			var x := 28.0 + float(r * 63 % 110)
			while x < float(w - 64):
				x += _draw_line(img, hgt, w, h, words, x, ry + rh * 0.08, sc, ink, mk, wh) + 32.0 * sc
	else:
		var sc := float(h) * 0.62 / 108.0
		var tw := _measure_line(words, sc)
		if tw > float(w - 68):
			sc *= float(w - 68) / tw
			tw = _measure_line(words, sc)
		var x0 := (float(w) - tw) * 0.5
		var y0 := (float(h) - 96.0 * sc) * 0.5
		_draw_line(img, hgt, w, h, words, x0, y0, sc, ink, mk, wh)

	img.generate_mipmaps()
	var nm := _make_normal_map(hgt, w, h, 2.2)
	var sm := StandardMaterial3D.new()
	sm.resource_name = "qb_script_" + scheme
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nm)
	sm.normal_scale = 0.85
	sm.roughness = rough
	sm.metallic = metal
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_mat_cache[key] = sm
	return sm
