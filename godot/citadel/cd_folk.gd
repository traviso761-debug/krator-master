extends Node3D
## THE PEOPLE, DRAWN (2026-12-26). Bodies, dress and movement come out of tools/make_folk.py (data/folk): real bodies really posed, skirts that were let hang once by
## a small cloth simulation and carry its result with them. Here they are put together and set down. Nobody has a skeleton: a movement is a picture, the shader
## (shaders/cd_folk.gdshader) reads the row the moment is at. One draw call for a costume, one for a head with what is on it, one for what is in the hands.
##   Folk.cut(body, [pieces], lod)            a mesh of these pieces, made once
##   dress(i, look)                           who person i is: see cd_folk_looks.gd
##   put(i, p, yaw, move, o)                  where they are and what they do now: {"phase" seconds into it, "went" metres walked, "prop": "tray", "size", "layers"}
##   draw(dt, eye)                            every frame: nearer ones finer
const DIR := "res://citadel/data/folk/"
const NEAR := [7.5, 24.0, 130.0]               # how far the finest cut is drawn, the middle one, the coarse one
const SHADOW := 40.0
const PEOPLE := 368
const SKULL := {"m": -0.0346, "f": -0.0401, "s": -0.0346, "c": -0.0420}      # where the axis of the skull stands, in the pose a body was made in
const BLEND := 0.35                               # seconds one takes to go over into another movement

static var J := {}
static var _raw := PackedByteArray()
static var _part := {}
static var _mesh := {}
static var _mat := {}
static var _tex := {}

var row: Image
var rows: ImageTexture
var who: Array = []                               # the persons: {node, body, head, hold, look, move, was, ...}
var sun := 1.0


# ------------------------------------------------------------------ what is read
static func read() -> bool:
	if not J.is_empty():
		return true
	var f := FileAccess.get_file_as_string(DIR + "folk.json")
	if f == "":
		push_error("folk: no data")
		return false
	J = JSON.parse_string(f)
	for q: String in ["moves", "bind"]:      # (a child, body "c", moves as the women do: tools/make_folk.py children)
		J[q]["c"] = J[q]["f"]
	_raw = FileAccess.get_file_as_bytes(DIR + "pieces.bin")
	return true


static func _picture(nm: String, h: int, srgb: bool) -> Texture2DArray:
	if _tex.has(nm):
		return _tex[nm]
	var im := Image.new()
	var b := FileAccess.get_file_as_bytes(DIR + nm + ".jpg")
	if b.size() < 1000 or im.load_jpg_from_buffer(b) != OK:
		push_error("folk: no picture " + nm)
		return null
	var out: Array[Image] = []
	for i in im.get_height() / h:
		var q := im.get_region(Rect2i(0, i * h, im.get_width(), h))
		q.convert(Image.FORMAT_RGBA8)
		q.generate_mipmaps(not srgb)
		out.append(q)
	var t := Texture2DArray.new()
	t.create_from_images(out)
	_tex[nm] = t
	return t


static func _moves(b: String) -> ImageTexture:
	var f := FileAccess.get_file_as_bytes(DIR + "moves_%s.bin" % b)
	var h := f.slice(0, 12).to_int32_array()
	var raw := f.slice(12).decompress(h[2], FileAccess.COMPRESSION_DEFLATE)
	return ImageTexture.create_from_image(Image.create_from_data(h[0], h[1], false, Image.FORMAT_RGBAH, raw))


func material(b: String) -> ShaderMaterial:
	if _mat.has(b):
		return _mat[b]
	var m := ShaderMaterial.new()
	m.shader = load("res://citadel/shaders/cd_folk.gdshader")
	m.set_shader_parameter("moves", _moves(b) if b != "c" else material("f").get_shader_parameter("moves"))
	m.set_shader_parameter("cloth", _picture("cloth", 512, true))
	m.set_shader_parameter("weave", _picture("weave", 512, false))
	m.set_shader_parameter("skins", _picture("skins", 512, true))
	var g := PackedVector3Array()
	for q: Array in J["bind"][b]:
		g.append(Vector3(q[0], q[1], q[2]))
	m.set_shader_parameter("bind", g)
	var s := PackedVector4Array()
	var r := PackedVector4Array()
	for q: Array in J["cloths"]:
		s.append(Vector4(q[1], q[2], q[3], q[4]))
		r.append(Vector4(q[5], q[6], q[7], 0))
	s.resize(48)
	r.resize(48)
	m.set_shader_parameter("stuff", s)
	m.set_shader_parameter("stuff2", r)
	m.set_shader_parameter("creased", float((J["cloths"] as Array).size()))      # (the creases lie behind the last of the cloths)
	var y := PackedVector4Array()
	for q: Array in (J.get("eyes", {}) as Dictionary).get(b, []):
		y.append(Vector4(q[0], q[1], q[2], q[3]))
	y.resize(18)
	m.set_shader_parameter("eyes", y)
	# (from where the bones of a face are told apart: how high the eyes are, how far from the middle, the skull's axis)
	var g3 := Vector3.ZERO
	var many := 0.0
	for q: Vector4 in y:
		if q.y > 0.5:
			g3 += Vector3(absf(q.x), q.y, 0.0)
			many += 1.0
	if many > 0.0:
		m.set_shader_parameter("gaze", Vector3(g3.y / many, g3.x / many, SKULL.get(b, 0.0)))
	m.set_shader_parameter("people", rows)
	_mat[b] = m
	return m


## the arrays of one piece as they lie in the file
static func part(key: String) -> Dictionary:
	if _part.has(key):
		return _part[key]
	var d := {}
	var q: Array = (J["pieces"] as Dictionary).get(key, [])
	if q.is_empty():
		push_error("folk: no piece " + key)
	else:
		var b := _raw.slice(int(q[0]), int(q[0]) + int(q[1])).decompress(int(q[2]), FileAccess.COMPRESSION_DEFLATE)
		var n := int(q[3])
		var at := [0]
		var take := func(s: int) -> PackedByteArray:
			var o: PackedByteArray = b.slice(at[0], at[0] + s)
			at[0] += s
			return o
		d["n"] = n
		d["v"] = (take.call(n * 12) as PackedByteArray).to_vector3_array()
		d["nr"] = (take.call(n * 12) as PackedByteArray).to_vector3_array()
		d["uv"] = (take.call(n * 8) as PackedByteArray).to_vector2_array()
		d["u2"] = (take.call(n * 8) as PackedByteArray).to_vector2_array()
		d["c"] = (take.call(n * 16) as PackedByteArray).to_color_array()
		d["j"] = take.call(n * 4)
		d["w"] = take.call(n * 4)
		d["a"] = (take.call(n * 16) as PackedByteArray).to_float32_array() if int(q[5]) == 1 else PackedFloat32Array()
		d["b"] = (take.call(n * 16) as PackedByteArray).to_float32_array() if int(q[5]) == 1 else PackedFloat32Array()
		d["t"] = (take.call(int(q[4]) * 4) as PackedByteArray).to_int32_array()
	_part[key] = d
	return d


## a mesh of several pieces of one body at one distance
static func cut(b: String, names: Array, lod: int) -> ArrayMesh:
	var key := "%s|%s|%d" % [b, "+".join(PackedStringArray(names)), lod]
	if _mesh.has(key):
		return _mesh[key]
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var uv := PackedVector2Array()
	var u2 := PackedVector2Array()
	var c := PackedColorArray()
	var j := PackedByteArray()
	var w := PackedByteArray()
	var a := PackedFloat32Array()
	var e := PackedFloat32Array()
	var t := PackedInt32Array()
	var skirt := false
	for nm: String in names:
		skirt = skirt or not (part(_file(b, nm, lod)).get("a", PackedFloat32Array()) as PackedFloat32Array).is_empty()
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
		if skirt:
			if (d["a"] as PackedFloat32Array).is_empty():
				var z := PackedFloat32Array()
				z.resize(int(d["n"]) * 4)
				z.fill(0.0)
				a.append_array(z)
				e.append_array(z)
			else:
				a.append_array(d["a"])
				e.append_array(d["b"])
		var i: PackedInt32Array = (d["t"] as PackedInt32Array).duplicate()
		if base > 0:
			for k in i.size():
				i[k] += base
		t.append_array(i)
	var s := []
	s.resize(Mesh.ARRAY_MAX)
	s[Mesh.ARRAY_VERTEX] = v
	s[Mesh.ARRAY_NORMAL] = nr
	s[Mesh.ARRAY_TEX_UV] = uv
	s[Mesh.ARRAY_TEX_UV2] = u2
	s[Mesh.ARRAY_COLOR] = c
	s[Mesh.ARRAY_CUSTOM0] = j
	s[Mesh.ARRAY_CUSTOM1] = w
	s[Mesh.ARRAY_INDEX] = t
	var fl := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	if skirt:
		s[Mesh.ARRAY_CUSTOM2] = a
		s[Mesh.ARRAY_CUSTOM3] = e
		fl |= (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT)
	var m := ArrayMesh.new()
	if v.size() > 0:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, fl)
	m.custom_aabb = AABB(Vector3(-1.0, -0.2, -1.2), Vector3(2.0, 2.6, 2.4))
	_mesh[key] = m
	return m


## (things in the hands have one cut only; the Sultan's borrowed pieces are the men's)
static func _file(b: String, nm: String, lod: int) -> String:
	var P: Dictionary = J["pieces"]
	for q: String in (["%s/%s/%d" % [b, nm, lod], "%s/%s/0" % [b, nm], "m/%s/%d" % [nm, lod], "m/%s/0" % nm] if b != "c" else ["c/%s/%d" % [nm, lod], "c/%s/0" % nm, "f/%s/%d" % [nm, lod], "f/%s/0" % nm]):
		if P.has(q):
			return q
	return "%s/%s/%d" % [b, nm, lod]


# ------------------------------------------------------------------ who is who
func setup() -> bool:
	if not read():
		return false
	row = Image.create(64, PEOPLE, false, Image.FORMAT_RGBAF)
	rows = ImageTexture.create_from_image(row)
	for b: String in _mat:
		(_mat[b] as ShaderMaterial).set_shader_parameter("people", rows)
	return true


## look: {"b": "m"|"f"|"s", "wear": a costume, "face", "hat", "beard", "dye": {slot: [Color (linear), stuff]}, "size"}
func dress(i: int, look: Dictionary) -> void:
	while who.size() <= i:
		who.append(null)
	var n := Node3D.new()
	n.name = "P%d" % i
	add_child(n)
	var b: String = look["b"]
	var m := material(b)
	var d := {"node": n, "look": look, "move": "", "at": 0.0, "row": 0.0, "was": 0.0, "mix": 0.0, "lod": -1, "seen": true, "prop": "", "led": false}
	for q: String in ["body", "head", "hold"]:
		var g := MeshInstance3D.new()
		g.name = q
		g.material_override = m
		g.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.add_child(g)
		d[q] = g
	var girth := float(look.get("girth", 1.0))
	n.scale = Vector3(girth, 1.0, girth) * float(look.get("size", 1.0))
	who[i] = d
	_dye(i, look)


## the same person in other clothes
func change(i: int, look: Dictionary) -> void:
	var d: Dictionary = who[i]
	d["look"] = look
	d["lod"] = -1
	for k in 64:
		row.set_pixel(k, i, Color(0, 0, 0, 0))
	_dye(i, look)


func _dye(i: int, look: Dictionary) -> void:
	var S: Array = J["slots"]
	var names := {}
	for k in (J["cloths"] as Array).size():
		names[J["cloths"][k][0]] = k
	for k in S.size():
		var e: Array = (look["dye"] as Dictionary).get(S[k], [])
		if e.is_empty():
			continue
		var c: Color = e[0]
		row.set_pixel(k, i, Color(c.r, c.g, c.b, float(names.get(e[1], 0)) + (0.4 * float(e[2]) if e.size() > 2 else 0.0)))      # (what comes after the point: how stained)
	_late = true


var _late := false
func wear(i: int, lod: int) -> void:
	var d: Dictionary = who[i]
	var L: Dictionary = d["look"]
	d["lod"] = lod
	var b: String = L["b"]
	var c: Array = [] if L.get("abed", false) or d.get("abed", false) else (J["costumes"][L["wear"]] as Array)
	(d["body"] as MeshInstance3D).mesh = null if d.get("under", false) else cut(b, ["quilt"] if c.is_empty() else c, lod)
	var hat: String = "" if c.is_empty() else str(L.get("hat", ""))
	var h: Array = ["head_%s_%d" % [L["face"], 0 if hat == "" else 1]]
	if hat != "":
		h.append(hat)
	if str(L.get("beard", "")) != "":
		h.append(L["beard"])
	(d["head"] as MeshInstance3D).mesh = cut(b, h, lod)
	# (the hands go with what they do, not with what one wears)
	var a: Array = [] if c.is_empty() else [("arms_" if L["wear"] in J["bare"] else "hands_") + str((J["holding"] as Dictionary).get(d["move"], "rest"))]
	var hold: String = d["prop"]
	if hold != "" and (lod < 2 or hold in ["tray", "sack", "basket", "spear", "staff", "broom"]):
		a.append(hold)
	(d["hold"] as MeshInstance3D).mesh = null if a.is_empty() else cut(b, a, lod)


func move_of(i: int, nm: String) -> Dictionary:
	var b: String = (who[i]["look"] as Dictionary)["b"]
	var M: Dictionary = J["moves"][b]
	return M.get(nm, M["stand"])


## where one is and what one does. o: at (seconds into the movement; without it, it runs by itself), went (metres walked: the feet keep to the ground), prop,
## under (asleep under a quilt that the room has already)
func put(i: int, p: Vector3, yaw: float, nm: String, o := {}) -> void:
	var d: Dictionary = who[i]
	var n: Node3D = d["node"]
	n.position = p
	n.rotation.y = yaw
	if d["move"] != nm:
		if (J["holding"] as Dictionary).get(d["move"], "rest") != (J["holding"] as Dictionary).get(nm, "rest"):
			d["lod"] = -1
		d["was"] = d["row"]
		d["over"] = float(o.get("blend", BLEND))
		d["mix"] = 1.0 if d["move"] != "" and not o.get("now", false) else 0.0
		d["move"] = nm
		d["at"] = float(o.get("at", _h(i) * float(move_of(i, nm)["secs"]) if move_of(i, nm)["loop"] else 0.0))
		var abed := nm == "sleep"
		var under: bool = abed and o.get("under", false)      # (under a quilt that is there already: of the sleeper there is only the head)
		if abed != d.get("abed", false) or under != d.get("under", false):
			d["abed"] = abed
			d["under"] = under
			d["lod"] = -1
	elif o.has("at"):
		d["at"] = o["at"]
	if o.has("went"):
		var w := move_of(i, nm)
		if float(w["went"]) > 0.0:
			d["at"] = float(o["went"]) / (float(w["went"]) * float((d["look"] as Dictionary).get("size", 1.0))) * float(w["secs"])
			d["led"] = true
	else:
		d["led"] = o.has("at")
	var hold: String = o.get("prop", "")
	if hold != d["prop"]:
		d["prop"] = hold
		d["lod"] = -1


static func _h(i: int) -> float:
	return fposmod(float(i) * 0.61803398875, 1.0)


func draw(dt: float, eye: Vector3) -> void:
	if _late:
		_late = false
		rows.update(row)
	for i in who.size():
		if who[i] == null or who[i]["move"] == "":
			continue
		var d: Dictionary = who[i]
		var n: Node3D = d["node"]
		var far := eye.distance_to(n.position)
		var on: bool = d["seen"] and far < NEAR[2]
		if n.visible != on:
			n.visible = on
		var w := move_of(i, d["move"])
		var secs: float = w["secs"]
		if not d["led"]:
			d["at"] = float(d["at"]) + dt
		var at: float = fposmod(d["at"], secs) if w["loop"] else minf(d["at"], secs - 0.001)
		var r := float(w["row"]) + clampf(at / secs, 0.0, 0.99999) * float(int(w["rows"]) - 1)
		d["row"] = r
		if float(d["mix"]) > 0.0:
			d["mix"] = maxf(0.0, float(d["mix"]) - dt / float(d.get("over", BLEND)))
		if not on:
			continue
		var lod := 0 if far < NEAR[0] else (1 if far < NEAR[1] else 2)
		var had: int = d["lod"]
		if lod != had and (had < 0 or lod < had or far > NEAR[had] + 1.0):
			wear(i, lod)
		var x: float = d["mix"]
		var u := Vector4(r, d["was"], x * x * (3.0 - 2.0 * x), i + (0.25 if d["move"] == "sleep" else 0.0))      # (a quarter over: whose eyes are shut)
		for q: String in ["body", "head", "hold"]:
			var g: MeshInstance3D = d[q]
			if g.mesh != null:
				g.set_instance_shader_parameter("now", u)
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if far < SHADOW else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func layers(i: int, bits: int) -> void:
	var d: Dictionary = who[i]
	for q: String in ["body", "head", "hold"]:
		(d[q] as MeshInstance3D).layers = bits


static func forget() -> void:
	_part.clear()
	_mesh.clear()
	_mat.clear()
	_tex.clear()
	J = {}
	_raw = PackedByteArray()
