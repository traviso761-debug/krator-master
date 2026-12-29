extends Node3D
## THE PEOPLE OF LONGSONG, DRAWN. Heads, hands, hair and movements are the palace's (tools/make_folk.py); the clothes are the house's own, cut and let hang by a cloth
## simulation through every movement and kept as pictures (longsong/tools/folk). Nobody has a skeleton and nobody costs a draw call: whoever wears the same thing at
## the same distance is one MultiMesh, and an instance knows by itself what comes next in its movement, so that seven hundred who sit and chant cost nothing but the picture.
##   Bodies.read()                     once
##   n = add(look)                     somebody; look: see ls_dress.gd
##   put(n, p, yaw, move, o)           where they are and what they do now. o: "row" 0..1 how far through it (then it is led from outside), "at" seconds into it, "prop", "blend"
##   hide_(n) / drop(n)
##   draw(dt, eye, shows)              every frame
const DIR := "res://longsong/data/folk/"
const NEAR := [6.5, 18.0, 48.0, 190.0]         # how far each of the four cuts is drawn
const BACK := 1.12                             # ... and how much further one goes away before the coarser one is taken
const SHADE := 26.0                            # whose shadow is drawn
const SHADES := 64
const BLEND := 0.45                            # seconds one takes to go over into another movement
const WIDE := 48                               # columns of `people`
const HUGE_ := AABB(Vector3(-900, -200, -900), Vector3(1800, 900, 1800))
const REACH := AABB(Vector3(-1.0, -0.2, -1.2), Vector3(2.0, 2.6, 2.4))

static var J := {}
static var _raw := PackedByteArray()
static var _part := {}
static var _mesh := {}
static var _tex := {}
static var _cuts := {}                         # "robe_f" -> {"v": [...], "i": [...]} as they lie in the file

var clock := 0.0
var bits := 0xFFFFF
var _mat := {}
var _row: Image
var _rows: ImageTexture
var _late := false
var _who: Array = []                           # {look, p, yaw, move, custom, was, lod, on, hold: [[pool, place]...]}
var _free: PackedInt32Array = []
var _pool := {}                                # the key of a mesh -> {mm, who: PackedInt32Array, n}
var _shade := {}                               # who -> [node, where, how, frame]
var _idle := {}
var _frame := 0
var drawn := 0
var only := -1                                 # (the studio: everybody at this distance's cut)


# ------------------------------------------------------------------ what is read
static func read() -> bool:
	if not J.is_empty():
		return true
	var f := FileAccess.get_file_as_string(DIR + "folk.json")
	if f == "":
		push_error("bodies: no data")
		return false
	J = JSON.parse_string(f)
	_raw = FileAccess.get_file_as_bytes(DIR + "pieces.bin")
	return true


static func _open(b: PackedByteArray, q: Array) -> PackedByteArray:
	return b.slice(int(q[0]), int(q[0]) + int(q[1])).decompress(int(q[2]), FileAccess.COMPRESSION_DEFLATE)


static func _picture(nm: String, h: int, srgb: bool) -> Texture2DArray:
	if _tex.has(nm):
		return _tex[nm]
	var im := Image.new()
	var b := FileAccess.get_file_as_bytes(DIR + nm)
	if b.size() < 1000 or (im.load_jpg_from_buffer(b) if nm.ends_with(".jpg") else im.load_png_from_buffer(b)) != OK:
		push_error("bodies: no picture " + nm)
		return null
	var out: Array[Image] = []
	for i in im.get_height() / h:
		var q := im.get_region(Rect2i(0, i * h, im.get_width(), h))
		q.convert(Image.FORMAT_RGBA8)
		q.generate_mipmaps(nm == "weave.jpg")      # (true: they are directions, and stay as long as they were)
		out.append(q)
	var t := Texture2DArray.new()
	t.create_from_images(out)
	_tex[nm] = t
	return t


static func _wool() -> ImageTexture:
	if not _tex.has("wool"):
		var im := Image.new()
		if im.load_webp_from_buffer(FileAccess.get_file_as_bytes(DIR + "wool.webp")) != OK:
			push_error("bodies: no wool")
			return null
		im.generate_mipmaps()
		_tex["wool"] = ImageTexture.create_from_image(im)
	return _tex["wool"]


static func _moves(sex: String) -> ImageTexture:
	if not _tex.has("moves_" + sex):
		var m: Dictionary = J["moves"][sex]
		var raw := FileAccess.get_file_as_bytes(DIR + str(m["file"])).decompress(int(m["raw"]), FileAccess.COMPRESSION_DEFLATE)
		_tex["moves_" + sex] = ImageTexture.create_from_image(Image.create_from_data(int(J["wide"]), int(m["rows"]), false, Image.FORMAT_RGBAH, raw))
	return _tex["moves_" + sex]


## the pictures and the meshes of one cut on one body
static func _cut(nm: String) -> Dictionary:
	if _cuts.has(nm):
		return _cuts[nm]
	var d := {}
	var c: Dictionary = (J["cloths"] as Dictionary).get(nm, {})
	if c.is_empty():
		push_error("bodies: no cloth " + nm)
	else:
		var b := FileAccess.get_file_as_bytes(DIR + str(c["file"]))
		var a: Array = c["mean"]
		d["mean"] = ImageTexture.create_from_image(Image.create_from_data(int(a[4]), int(a[3]), false, Image.FORMAT_RGBA16, _open(b, a)))
		a = c["shape"]
		d["shape"] = ImageTexture.create_from_image(Image.create_from_data(int(a[4]), int(a[3]), false, Image.FORMAT_RGBA8, _open(b, a)))
		d["v"] = []
		d["i"] = []
		for q: Array in c["levels"]:
			(d["v"] as Array).append(_open(b, q[0]).to_float32_array())
			(d["i"] as Array).append(_open(b, q[1]).to_int32_array())
	_cuts[nm] = d
	return d


# ------------------------------------------------------------------ how it is drawn
func _common(m: ShaderMaterial, sex: String) -> void:
	m.set_shader_parameter("moves", _moves(sex))
	m.set_shader_parameter("people", _rows)
	var g := PackedVector3Array()
	for q: Array in J["bind"][sex]:
		g.append(Vector3(q[0], q[1], q[2]))
	m.set_shader_parameter("bind", g)


func _stuffs(m: ShaderMaterial) -> void:
	var s := PackedVector4Array()
	var r := PackedVector4Array()
	for q: Array in J["stuffs"]:
		s.append(Vector4(q[1], q[2], q[3], q[4]))
		r.append(Vector4(q[5], q[6], q[7], 0))
	s.resize(48)
	r.resize(48)
	m.set_shader_parameter("stuff", s)
	m.set_shader_parameter("stuff2", r)
	m.set_shader_parameter("cloth", _picture("cloth.jpg", 512, true))


## what a mesh of this kind is drawn with: "skin_f", "robe_f_0" (a cut on a body at a distance), "robe_f_0_cut" (its sleeves cut off), "robe_f_shade"
func material(key: String) -> ShaderMaterial:
	if _mat.has(key):
		return _mat[key]
	var w := key.split("_")
	var m := ShaderMaterial.new()
	if w[0] == "skin":
		m.shader = load("res://longsong/shaders/ls_body_skin.gdshader")
		_common(m, w[1])
		_stuffs(m)
		m.set_shader_parameter("weave", _picture("weave.jpg", 512, false))
		m.set_shader_parameter("skins", _picture("skins.jpg", 512, true))
		m.set_shader_parameter("creased", float((J["stuffs"] as Array).size()))
		var y := PackedVector4Array()
		for q: Array in (J["eyes"] as Dictionary).get(w[1], []):
			y.append(Vector4(q[0], q[1], q[2], q[3]))
		y.resize(18)
		m.set_shader_parameter("eyes", y)
	else:
		var c := _cut(w[0] + "_" + w[1])
		var L: Dictionary = J["cloths"][w[0] + "_" + w[1]]["cut"]
		m.shader = load("res://longsong/shaders/ls_body_%s.gdshader" % ("shade" if w[2] == "shade" else ("cloth_cut" if w.size() > 3 else "cloth")))
		_common(m, w[1])
		m.set_shader_parameter("mean", c["mean"])
		m.set_shader_parameter("shape", c["shape"])
		m.set_shader_parameter("cut_at", 44 + 9 * ["robe", "tunic"].find(w[0]))
		m.set_shader_parameter("span", float(L["span"]))
		var lv := 2 if w[2] == "shade" else int(w[2])
		m.set_shader_parameter("most", [16, 8, 4, 2][lv])
		m.set_shader_parameter("bends", [16, 6, 2, 0][lv])
		if w[2] != "shade":
			_stuffs(m)
			m.set_shader_parameter("weave", _wool())
			m.set_shader_parameter("bands", _picture("bands.png", 64, false))
			m.set_shader_parameter("belt", float(L["belt"]))
			m.set_shader_parameter("proud", [1.0, 1.6, 3.0, 5.0][lv])
			m.set_shader_parameter("fine", 1.0 if lv < 2 else 0.0)
	m.set_shader_parameter("clock", clock)
	_mat[key] = m
	return m


## the arrays of one of the palace's pieces
static func part(key: String) -> Dictionary:
	if _part.has(key):
		return _part[key]
	var d := {}
	var q: Array = (J["pieces"] as Dictionary).get(key, [])
	if q.is_empty():
		push_error("bodies: no piece " + key)
	else:
		var b := _open(_raw, q)
		var n := int(q[3])
		d["n"] = n
		d["v"] = b.slice(0, n * 12).to_vector3_array()
		d["nr"] = b.slice(n * 12, n * 24).to_vector3_array()
		d["uv"] = b.slice(n * 24, n * 32).to_vector2_array()
		d["u2"] = b.slice(n * 32, n * 40).to_vector2_array()
		var c := PackedByteArray()
		for a: float in b.slice(n * 40, n * 56).to_float32_array():
			c.append(clampi(roundi(a * 255.0), 0, 255))
		d["c"] = c
		d["j"] = b.slice(n * 56, n * 60)
		d["w"] = b.slice(n * 60, n * 64)
		var at := n * 64 + (n * 32 if int(q[5]) == 1 else 0)
		d["t"] = b.slice(at, at + int(q[4]) * 4).to_int32_array()
	_part[key] = d
	return d


static func _file(b: String, nm: String, lod: int) -> String:
	var P: Dictionary = J["pieces"]
	for q: String in ["%s/%s/%d" % [b, nm, lod], "%s/%s/%d" % [b, nm, mini(lod, 2)], "%s/%s/0" % [b, nm], "m/%s/%d" % [nm, mini(lod, 2)], "m/%s/0" % nm]:
		if P.has(q):
			return q
	return "%s/%s/%d" % [b, nm, lod]


const SKIN_AS := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT)
const CLOTH_AS := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT) \
		| (Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT)
const SHADE_AS := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)


## a mesh of several of the palace's pieces
static func skin(b: String, names: PackedStringArray, lod: int) -> ArrayMesh:
	var key := "%s|%s|%d" % [b, "+".join(names), lod]
	if not _mesh.has(key):
		_mesh[key] = _made(_joined(b, names, lod), SKIN_AS)
	return _mesh[key]


static func _joined(b: String, names: PackedStringArray, lod: int) -> Array:
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	var u2 := PackedVector2Array()
	var c := PackedByteArray()
	var j := PackedByteArray()
	var w := PackedByteArray()
	var t := PackedInt32Array()
	for nm: String in names:
		var d := part(_file(b, nm, lod))
		if d.is_empty():
			continue
		var base := v.size()
		v.append_array(d["v"])
		nr.append_array(d["nr"])
		uv.append_array(d["uv"])
		u2.append_array(d["u2"])
		c.append_array(d["c"])
		j.append_array(d["j"])
		w.append_array(d["w"])
		for i: int in d["t"]:
			t.append(i + base)
	var s := []
	s.resize(Mesh.ARRAY_MAX)
	s[Mesh.ARRAY_VERTEX] = v
	s[Mesh.ARRAY_NORMAL] = nr
	s[Mesh.ARRAY_TEX_UV] = uv
	s[Mesh.ARRAY_TEX_UV2] = u2
	s[Mesh.ARRAY_CUSTOM0] = j
	s[Mesh.ARRAY_CUSTOM1] = w
	s[Mesh.ARRAY_CUSTOM2] = c
	s[Mesh.ARRAY_INDEX] = t
	return s


## the house's own cloth: these parts of one cut on one body (a bit a part: robe 1, band 2, girdle 4, its ends 8 and 16, sash 32, apron 64, cape 128, plates 256, their flaps 512, mirror 1024, and 2048 what
## of a robe lies under the plates of those who wear some)
const ROW := 19      # numbers a corner: point, u, v, side, part, four joints, four shares, four of the edges, how high, how far out
static func cloth(cut: String, sex: String, parts: int, lod: int) -> ArrayMesh:
	var key := "%s|%s|%d|%d" % [cut, sex, parts, lod]
	if not _mesh.has(key):
		_mesh[key] = _made(_woven(cut, sex, parts, lod), CLOTH_AS)
	return _mesh[key]


const TURNED := [0, 2, 1]      # (the tailor's triangles go the other way round than the engine's)
static func _woven(cut: String, sex: String, parts: int, lod: int) -> Array:
	var d := _cut(cut + "_" + sex)
	var a: PackedFloat32Array = d["v"][lod]
	var ix: PackedInt32Array = d["i"][lod]
	var at := PackedInt32Array()
	at.resize(a.size() / ROW)
	at.fill(-1)
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	var u2 := PackedVector2Array()
	var j := PackedByteArray()
	var w := PackedByteArray()
	var e := PackedFloat32Array()
	var r := PackedFloat32Array()
	var t := PackedInt32Array()
	for k in range(0, ix.size(), 4):
		if parts >> ix[k + 3] & 1 == 0:
			continue
		for i: int in TURNED:
			var q := ix[k + i]
			if at[q] < 0:
				at[q] = v.size()
				var o := q * ROW
				v.append(Vector3(a[o + 1], a[o + 2], 0.0))
				nr.append(Vector3(0, 0, 1))
				uv.append(Vector2(a[o + 1], a[o + 2]))
				u2.append(Vector2(a[o], a[o + 4]))
				for x in 4:
					j.append(int(a[o + 5 + x]))
					w.append(int(a[o + 9 + x]))
					e.append(a[o + 13 + x])
				r.append(a[o + 17])
				r.append(a[o + 18])
				r.append(a[o + 3])
			t.append(at[q])
	var s := []
	s.resize(Mesh.ARRAY_MAX)
	s[Mesh.ARRAY_VERTEX] = v
	s[Mesh.ARRAY_NORMAL] = nr
	s[Mesh.ARRAY_TEX_UV] = uv
	s[Mesh.ARRAY_TEX_UV2] = u2
	s[Mesh.ARRAY_CUSTOM0] = j
	s[Mesh.ARRAY_CUSTOM1] = w
	s[Mesh.ARRAY_CUSTOM2] = e
	s[Mesh.ARRAY_CUSTOM3] = r
	s[Mesh.ARRAY_INDEX] = t
	return s


static func _made(s: Array, how: int) -> ArrayMesh:
	var m := ArrayMesh.new()
	if not (s[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, how)
	m.custom_aabb = REACH
	return m


## robe, head and hands as one coarse thing for the lamps
static func shade_mesh(L: Dictionary) -> ArrayMesh:
	return whole(L, 2, "hands_rest", 2529)


## ... or as one a little finer, for a line to be drawn round it (ls_touch.gd)
static func whole(L: Dictionary, lod: int, hands: String, bits_ := 4095) -> ArrayMesh:
	var parts: int = int(L["parts"]) & bits_
	var key := "whole|%d|%s|%s|%s|%d|%s" % [lod, hands, L["cut"], L["b"], parts, "+".join(PackedStringArray(L["head"]))]
	if not _mesh.has(key):
		var a := _woven(L["cut"], L["b"], parts, lod)
		var h := PackedStringArray(L["head"])
		h.append(L.get("feet", "boots"))
		h.append(hands)
		if L["cut"] == "tunic":
			h.append("trousers")
		var b := _joined(L["b"], h, mini(lod, 2))
		var base: int = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		for q: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV]:
			var x: Variant = a[q]
			x.append_array(b[q])
			a[q] = x
		var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
		for i in (b[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			u.append(Vector2(-1, 0))
		a[Mesh.ARRAY_TEX_UV2] = u
		for q: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]:
			var x: PackedByteArray = a[q]
			x.append_array(b[q])
			a[q] = x
		var t: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i: int in b[Mesh.ARRAY_INDEX]:
			t.append(i + base)
		a[Mesh.ARRAY_INDEX] = t
		a[Mesh.ARRAY_CUSTOM2] = null
		a[Mesh.ARRAY_CUSTOM3] = null
		_mesh[key] = _made(a, SHADE_AS)
	return _mesh[key]


# ------------------------------------------------------------------ who is who
func setup(layers := 0xFFFFF, people := 256) -> bool:
	if not read():
		return false
	bits = layers
	_row = Image.create(WIDE, maxi(people, 8), false, Image.FORMAT_RGBAF)
	_rows = ImageTexture.create_from_image(_row)
	return true


## look: {"b": "m"|"f", "cut": "robe"|"tunic", "parts": bits, "head": [pieces], "feet": a piece, "bare": bool, "dye": {column: Color with its stuff in .a}, "size", "girth"}
func add(look: Dictionary) -> int:
	var n := _who.size()
	if not _free.is_empty():
		n = _free[_free.size() - 1]
		_free.resize(_free.size() - 1)
	else:
		_who.append(null)
	if n >= _row.get_height():      # (more people than there are lines: twice as many lines)
		var im := Image.create(WIDE, _row.get_height() * 2, false, Image.FORMAT_RGBAF)
		im.blit_rect(_row, Rect2i(0, 0, WIDE, _row.get_height()), Vector2i.ZERO)
		_row = im
		_rows = ImageTexture.create_from_image(_row)
		for k: String in _mat:
			(_mat[k] as ShaderMaterial).set_shader_parameter("people", _rows)
	_who[n] = {"look": look, "p": Vector3.ZERO, "yaw": 0.0, "move": "", "custom": Color(), "was": Color(0, 0, 0, 0), "lod": -1, "on": false, "prop": "", "hold": [], "new": true}
	dye(n, look["dye"])
	return n


func dye(n: int, d: Dictionary) -> void:
	for k in WIDE:
		_row.set_pixel(k, n, d.get(k, Color(0, 0, 0, 0)))
	var h: Color = d.get(40, Color(0, 0, 0, 0))
	if h.b > 0.0:      # (a sleeve cut off: said as a share of its length)
		var L: Dictionary = _who[n]["look"]
		h.b *= float(((J["cloths"] as Dictionary)[str(L["cut"]) + "_" + str(L["b"])]["cut"] as Dictionary)["L"])
		_row.set_pixel(40, n, h)
	_late = true


func drop(n: int) -> void:
	_leave(n)
	_who[n] = null
	_free.append(n)


func move_of(sex: String, nm: String) -> Array:
	var M: Dictionary = J["moves"][sex]["of"]
	return M.get(nm, M["stand"] if M.has("stand") else M["folded"])


func has(sex: String, nm: String) -> bool:
	return ((J["moves"][sex] as Dictionary)["of"] as Dictionary).has(nm)


## how somebody is drawn just now: [place, the numbers a shader poses them by]
func now(n: int) -> Array:
	var d: Dictionary = _who[n]
	return [d.get("xf", Transform3D(Basis(Vector3.UP, float(d["yaw"])), d["p"])), Color(_at(d["custom"]), 0.0, 0.0, n)]


## the row one is at now, of a movement that runs by itself or is led
func _at(c: Color) -> float:
	if c.g == 0.0:
		return c.r
	var t := (clock - c.b) * 20.0
	return c.r + (fposmod(t, c.g) if c.g > 0.0 else clampf(t, 0.0, -c.g))


func put(n: int, p: Vector3, yaw: float, nm: String, o := {}) -> void:
	var d: Dictionary = _who[n]
	var L: Dictionary = d["look"]
	var c: Color = d["custom"]
	var a: Color = c
	if d["move"] != nm:
		var m := move_of(L["b"], nm)
		if d["move"] != "" and float(o.get("blend", BLEND)) > 0.0:
			d["was"] = Color(_at(c), clock, float(o.get("blend", BLEND)), 0.0)
		else:
			d["was"] = Color(0, 0, 0, 0)
		var first := grip(L, d["move"])
		var was_: String = d["move"]
		d["move"] = nm
		var secs := float(o.get("at", _h(n) * (int(m[1]) - 1) / 20.0 if bool(m[2]) else 0.0))
		a = Color(float(m[0]), float(int(m[1]) - 1) * (1.0 if bool(m[2]) else -1.0), clock - secs, n + (0.25 if nm == "sleep" else 0.0))
		if first != grip(L, nm) or nm == "sleep" or was_ == "sleep":
			d["new"] = true
		d["touched"] = true
	if o.has("row"):
		var m := move_of(L["b"], nm)
		a = Color(float(m[0]) + clampf(o["row"], 0.0, 0.99999) * float(int(m[1]) - 1), 0.0, 0.0, a.a)
	elif a.g == 0.0 and nm != "":      # (led until now, and from here on by itself)
		var m := move_of(L["b"], nm)
		a = Color(float(m[0]), float(int(m[1]) - 1) * (1.0 if bool(m[2]) else -1.0), clock - (a.r - float(m[0])) / 20.0, a.a)
	if o.get("prop", "") != d["prop"]:
		d["prop"] = o.get("prop", "")
		d["new"] = true
	if a != c or d["p"] != p or d["yaw"] != yaw:
		d["custom"] = a
		d["p"] = p
		d["yaw"] = yaw
		d["touched"] = true
	d["on"] = true


func hide_(n: int) -> void:
	var d: Dictionary = _who[n]
	if d["on"]:
		d["on"] = false
		_leave(n)


static func _h(i: int) -> float:
	return fposmod(float(i) * 0.61803398875, 1.0)


## how the hands are held in a movement
static func grip(L: Dictionary, nm: String) -> String:
	return ("arms_" if bool(L.get("bare", false)) else "hands_") + str((J["holding"] as Dictionary).get(nm, "rest"))


# ------------------------------------------------------------------ who is drawn with whom
## a place among those who look alike
func _join(n: int, key: String, mesh: ArrayMesh, mat: String) -> Array:
	if not _pool.has(key):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = 16
		mm.visible_instance_count = 0
		mm.custom_aabb = HUGE_
		var mi := MultiMeshInstance3D.new()
		mi.name = key.replace("/", "_").replace("|", "_").replace("+", "_").left(60)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (their shadows are things by themselves: _shadow())
		mi.multimesh = mm
		mi.material_override = material(mat)
		mi.layers = bits
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		_pool[key] = {"mm": mm, "node": mi, "who": PackedInt32Array()}
	var q: Dictionary = _pool[key]
	var who: PackedInt32Array = q["who"]
	var mm: MultiMesh = q["mm"]
	if who.size() >= mm.instance_count:      # (a MultiMesh forgets all when it is made larger)
		mm.instance_count = who.size() * 2
		mm.visible_instance_count = who.size()
		for i in who.size():
			_lay_in(mm, i, _who[who[i]])
	who.append(n)
	q["who"] = who
	mm.visible_instance_count = who.size()
	return [key, who.size() - 1]


func _lay_in(mm: MultiMesh, i: int, d: Dictionary) -> void:
	mm.set_instance_transform(i, d["xf"])
	mm.set_instance_custom_data(i, d["custom"])
	mm.set_instance_color(i, d["was"])


func _leave(n: int) -> void:
	var d: Dictionary = _who[n]
	for h: Array in d["hold"]:
		var q: Dictionary = _pool[h[0]]
		var who: PackedInt32Array = q["who"]
		var last := who.size() - 1
		var i: int = h[1]
		if i != last:      # (the last one takes the place)
			var m := who[last]
			who[i] = m
			for g: Array in _who[m]["hold"]:
				if g[0] == h[0] and int(g[1]) == last:
					g[1] = i
					break
			_lay_in(q["mm"], i, _who[m])
		who.resize(last)
		q["who"] = who
		(q["mm"] as MultiMesh).visible_instance_count = last
	d["hold"] = []
	d["lod"] = -1
	if _shade.has(n):
		var s: Array = _shade[n]
		(s[0] as Node3D).visible = false
		(_idle.get_or_add(s[4], []) as Array).append(s[0])
		_shade.erase(n)


func _wear(n: int, lod: int) -> void:
	_leave(n)
	var d: Dictionary = _who[n]
	var L: Dictionary = d["look"]
	var b: String = L["b"]
	d["lod"] = lod
	d["new"] = false
	var low := mini(lod, 2)
	var parts: int = int(L["parts"]) & (4095 if lod < 2 else (3071 if lod < 3 else 2533))      # (from afar neither band nor ends, further off no mirror)
	var cut: String = L["cut"]
	if d["move"] == "sleep":      # (a shirt, a quilt, and nothing on one's head)
		var bed := PackedStringArray([str((L["head"] as Array)[0]).trim_suffix("_1").trim_suffix("_0") + "_0", "shift", "arms_flat", "quilt"])
		for q: String in L["head"]:
			if q.ends_with("beard"):
				bed.append(q)
		(d["hold"] as Array).append(_join(n, "%s|%s|%d" % [b, "+".join(bed), low], skin(b, bed, low), "skin_" + b))
		return
	var mat := "%s_%s_%d%s" % [cut, b, lod, "_cut" if float((L["dye"] as Dictionary).get(40, Color()).b) > 0.0 else ""]
	(d["hold"] as Array).append(_join(n, "%s|%d" % [mat, parts], cloth(cut, b, parts, lod), mat))
	var h := PackedStringArray(L["head"])
	h.append("throat")
	(d["hold"] as Array).append(_join(n, "%s|%s|%d" % [b, "+".join(h), low], skin(b, h, low), "skin_" + b))
	var e := PackedStringArray([grip(L, d["move"]), L.get("feet", "boots")])
	if cut == "tunic":
		e.append("trousers")
	(d["hold"] as Array).append(_join(n, "%s|%s|%d" % [b, "+".join(e), low], skin(b, e, low), "skin_" + b))
	var prop: String = d["prop"]
	if prop != "" and (lod < 2 or prop in ["tray", "sack", "basket", "spear", "staff", "broom"]):
		(d["hold"] as Array).append(_join(n, "%s|%s" % [b, prop], skin(b, PackedStringArray([prop]), 0), "skin_" + b))


# ------------------------------------------------------------------ every frame
func draw(dt: float, eye: Vector3, shows := Callable()) -> void:
	clock += dt
	_frame += 1
	if _late:
		_late = false
		_rows.update(_row)
	for k: String in _mat:
		(_mat[k] as ShaderMaterial).set_shader_parameter("clock", clock)
	drawn = 0
	var near: Array = []
	for n in _who.size():
		var d: Variant = _who[n]
		if d == null or not bool(d["on"]):
			continue
		var p: Vector3 = d["p"]
		var had: int = d["lod"]
		if had >= 0 and not d.has("touched") and not bool(d["new"]) and (_frame + n) % 8 != 0:
			drawn += 1      # (goes on by itself)
			if had < 2:
				near.append([p.distance_squared_to(eye), n])
			continue
		var far := p.distance_to(eye)
		var lod := 0 if far < NEAR[0] else (1 if far < NEAR[1] else (2 if far < NEAR[2] else 3))
		if had >= 0 and lod > had and far < float(NEAR[had]) * BACK:
			lod = had
		if far > NEAR[3] or (shows.is_valid() and not bool(shows.call(p))):
			if had >= 0:
				_leave(n)
			d["touched"] = true
			continue
		if only >= 0:
			lod = only
		var L: Dictionary = d["look"]
		var size := float(L.get("size", 1.0))
		var girth := float(L.get("girth", 1.0))
		d["xf"] = Transform3D(Basis(Vector3.UP, float(d["yaw"])) * Basis.from_scale(Vector3(girth, 1.0, girth) * size), p)
		if lod != had or bool(d["new"]):
			_wear(n, lod)
		for h: Array in d["hold"]:
			_lay_in((_pool[h[0]] as Dictionary)["mm"], h[1], d)
		d.erase("touched")
		drawn += 1
		if far < SHADE:
			near.append([far * far, n])
	_shadows(near)


## A SHADOW BY ITSELF, one body's: a lamp keeps its shadows from frame to frame until something in its light moves, and one great shadow of all would lie in every lamp's
## light all the time (sanctum/sn_folk.gd, shade()). So a box a body, and nothing said to the lamps until it has moved by more than anybody sees
func _shadows(near: Array) -> void:
	near.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var now := {}
	for i in mini(near.size(), SHADES):
		var far2: float = near[i][0]
		if far2 > SHADE * SHADE:
			break
		var n: int = near[i][1]
		now[n] = true
		var d: Dictionary = _who[n]
		var L: Dictionary = d["look"]
		var how := Color(_at(d["custom"]), 0.0, 0.0, n)
		if not _shade.has(n):
			var key := "%s|%s|%d|%s" % [L["cut"], L["b"], int(L["parts"]) & 2529, "+".join(PackedStringArray(L["head"]))]
			var idle: Array = _idle.get_or_add(key, [])
			if idle.is_empty():
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.use_custom_data = true
				mm.mesh = shade_mesh(L)
				mm.custom_aabb = REACH
				mm.instance_count = 1
				mm.set_instance_transform(0, Transform3D())
				var mi := MultiMeshInstance3D.new()
				mi.name = "Shade%d" % get_child_count()
				mi.multimesh = mm
				mi.material_override = material("%s_%s_shade" % [L["cut"], L["b"]])
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				mi.layers = bits
				mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				add_child(mi)
				idle.append(mi)
			var g: MultiMeshInstance3D = idle.pop_back()
			g.visible = true
			_shade[n] = [g, Transform3D(Basis(), Vector3(0, -9000, 0)), Color(), 0, key]
		var s: Array = _shade[n]
		var xf: Transform3D = d["xf"]
		var was: Transform3D = s[1]
		var wait := 2 if far2 < 60.0 else (6 if far2 < 250.0 else 15)      # (one who sits and breathes: a shadow a few times a second does)
		if was.origin.distance_squared_to(xf.origin) < 1.0e-5 and was.basis.z.distance_squared_to(xf.basis.z) < 2.0e-5 and (absf(how.r - (s[2] as Color).r) < 0.05 or _frame - int(s[3]) < wait):
			continue
		var mi: MultiMeshInstance3D = s[0]
		mi.multimesh.set_instance_custom_data(0, how)
		mi.transform = xf if mi.transform != xf else xf.translated(Vector3(0.0, 0.0002, 0.0))
		s[1] = xf
		s[2] = how
		s[3] = _frame
	for n: int in _shade.keys():
		if not now.has(n):
			var s: Array = _shade[n]
			(s[0] as Node3D).visible = false
			(_idle.get_or_add(s[4], []) as Array).append(s[0])
			_shade.erase(n)


static func forget() -> void:
	_part.clear()
	_mesh.clear()
	_tex.clear()
	_cuts.clear()
	J = {}
	_raw = PackedByteArray()
