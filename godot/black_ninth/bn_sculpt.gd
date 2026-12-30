extends RefCounted
## THE CARVED FIGURES of the House of the Ninth Spoke (tools/make_sculpts.py), as parts of the mason's kit: `part(k, "idol", {"skin": "s.violet", ...})` lays each
## shell of a figure in the stuff that is named for it (a shell that is not named is left out) and gives the part's name. Each is as large as a person, looks to
## +z and stands on y 0; `at` and a scale put it up. Their stuffs are `s.*` (bn_mats.gd, SCULPT): a texture laid on by the figure's own axes.

const Kit := preload("res://sanctum/sn_kit.gd")
const DIR := "res://black_ninth/tex/sculpt/"
const HEAD := "res://black_ninth/tex/abbot/"      # (what tools/take_abbot.py took off the Shadow Abbot; with the tailor's own atlas, and a tangent to each corner)

static var _read := {}


## {shell: [positions, normals, uv, corners, and tangents if it has any]}
static func shells(name: String) -> Dictionary:
	if _read.has(name):
		return _read[name]
	var out := {}
	var f := FileAccess.get_file_as_bytes((HEAD if name == "head" else DIR) + name + ".bin.gz")
	if f.is_empty():
		push_error("bn_sculpt: no figure " + name)
		return out
	var b := f.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var e := b.find(10)
	var head: Dictionary = JSON.parse_string(b.slice(0, e).get_string_from_ascii())
	var at := e + 1
	at += (4 - at % 4) % 4
	for s: Array in head["shells"]:
		var n := int(s[1])
		var m := int(s[2])
		var v := b.slice(at, at + n * 12).to_vector3_array()
		at += n * 12
		var nn := b.slice(at, at + n * 12).to_vector3_array()
		at += n * 12
		var u := b.slice(at, at + n * 8).to_vector2_array()
		at += n * 8
		var i := b.slice(at, at + m * 12).to_int32_array()
		at += m * 12
		out[s[0]] = [v, nn, u, i]
		if s.size() > 3:
			out[s[0]].append(b.slice(at, at + n * 16).to_float32_array())
			at += n * 16
	_read[name] = out
	return out


static func part(k: Kit, name: String, keys: Dictionary, far := 0.0, suffix := "") -> String:
	var nm := "sc_" + name + suffix
	if not k.has_part(nm):
		lay(k.part(nm, far), name, keys)
	return nm


## a figure laid straight into a kit (one that is no part of anything: a face in somebody's bag)
static func lay(p: Kit, name: String, keys: Dictionary, xf := Transform3D.IDENTITY) -> void:
	var sh := shells(name)
	var turned := xf != Transform3D.IDENTITY
	var flat := xf.basis.orthonormalized()
	for s: String in keys:
		if not sh.has(s):
			push_error("bn_sculpt: %s has no %s" % [name, s])
			continue
		var q: Array = sh[s]
		var bf: Variant = p.buf(keys[s])
		var base: int = bf.v.size()
		bf.v.append_array(xf * (q[0] as PackedVector3Array) if turned else q[0])
		bf.n.append_array(Transform3D(flat, Vector3.ZERO) * (q[1] as PackedVector3Array) if turned else q[1])
		bf.u.append_array(q[2])
		var t := PackedFloat32Array()
		if q.size() > 4:
			t = (q[4] as PackedFloat32Array).duplicate()
			if turned:
				for j in (t.size() >> 2):
					var g := flat * Vector3(t[j * 4], t[j * 4 + 1], t[j * 4 + 2])
					t[j * 4] = g.x
					t[j * 4 + 1] = g.y
					t[j * 4 + 2] = g.z
		else:
			t.resize((q[0] as PackedVector3Array).size() * 4)
			t.fill(0.5)
		bf.t.append_array(t)
		if base == 0:
			bf.i.append_array(q[3])
		else:
			var i := (q[3] as PackedInt32Array).duplicate()
			for j in i.size():
				i[j] += base
			bf.i.append_array(i)


static func at(p: Vector3, yaw := 0.0, s := 1.0, tip := 0.0) -> Transform3D:
	return Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tip)).scaled(Vector3.ONE * s), p)


# ------------------------------------------------------------------ the figures in their usual dress
static func idol(k: Kit) -> String:
	return part(k, "idol", {"skin": "s.violet", "robe": "s.robe", "gilt": "s.gilt", "hair": "s.hair", "iron": "s.iron", "crown": "s.gilt", "rim": "s.gilt", "plait": "s.hair"})


static func giant(k: Kit, kind: int) -> String:
	return part(k, "giant%d" % kind, {"stone": "s.giant"})


static func sconce(k: Kit, skin := "s.violet") -> String:
	return part(k, "sconce", {"skin": skin, "robe": "s.robe", "gilt": "s.gilt"}, 40.0, skin)


static func lion(k: Kit) -> String:
	return part(k, "lion", {"body": "s.basalt", "mane": "s.giltd"})


static func deer(k: Kit, stag: bool) -> String:
	return part(k, "stag" if stag else "hind", {"gilt": "s.giltd"})


static func sitter(k: Kit) -> String:
	return part(k, "sitter", {"robe": "s.black", "turban": "s.turban"})


## asleep in a net: the man is carved, the net is knotted here round the same curve (length along x, hanging from y 0)
static func sleeper(k: Kit, kind: int) -> String:
	var nm := "sleeper%d" % kind
	if not k.has_part("sc_" + nm):
		part(k, nm, {"body": "s.raw"})
		var p: Kit = k.part("sc_" + nm)
		var on := func(x: float, a: float) -> Vector3:
			var r := 0.228 * clampf(1.04 - pow(absf(x) / 1.26, 3.0), 0.05, 1.0)
			return Vector3(x, 0.19 - cos(a) * r - 0.42 * (1.0 - x * x / 1.1), sin(a) * r * 1.12)
		for s: float in [-1.0, 1.0]:
			for j in 11:      # the strings go round it as they go along it, and those of the two hands cross
				var l := PackedVector3Array()
				for i in 25:
					var x := lerpf(-1.18, 1.18, i / 24.0)
					var a := wrapf(s * (x * 2.6) + (j + 0.5) / 11.0 * 3.4, 0.0, 3.4) - 1.7
					if l.size() > 0 and absf(l[l.size() - 1].z - (on.call(x, a) as Vector3).z) > 0.24:
						if l.size() > 1:
							p.tube("s.net", l, 0.0055, 4)
						l = PackedVector3Array()
					l.append(on.call(x, a))
				if l.size() > 1:
					p.tube("s.net", l, 0.0055, 4)
			var e := PackedVector3Array()
			for i in 17:
				e.append(on.call(lerpf(-1.18, 1.18, i / 16.0), s * 1.7))
			p.tube("s.net", e, 0.011, 5)
			p.tube("s.net", PackedVector3Array([on.call(s * 1.18, 0.0) + Vector3(0, 0.02, 0), Vector3(s * 1.30, 0.394, 0), Vector3(s * 1.50, 0.598, 0)]), PackedFloat32Array([0.030, 0.021, 0.014]), 6, true)      # (gathered, and on to the hook in one line: it has a man's weight on it)
	return "sc_" + nm


static func skull(k: Kit) -> String:
	return part(k, "skull", {"bone": "s.bone", "horn": "s.horn"}, 50.0)


static func damsel(k: Kit) -> String:
	return part(k, "damsel", {"stone": "s.marble", "scar": "s.marbled"})


## all of them in a row, for the turntable
static func row(k: Kit) -> void:
	k.put(idol(k), at(Vector3(0, 0.1, 0), PI, 1.6))
	k.put(lion(k), at(Vector3(-2.4, 0, 0.4), 0.5))
	k.put(damsel(k), at(Vector3(2.2, 0, 0.4), -0.3))
	k.put(sitter(k), at(Vector3(3.4, 0, 0.6), -0.3))
	k.put(skull(k), at(Vector3(-3.7, 1.4, 0.2), 0.4))
	k.put(sconce(k), at(Vector3(-3.7, 0.55, 0.3), 0.5, 1.4))


static func row2(k: Kit) -> void:
	for j in 3:
		k.put(giant(k, j), at(Vector3(-1.7 + 1.5 * j, 0, 0), 0.0))
	k.put(deer(k, true), at(Vector3(2.6, 0, 0.3), -0.8))
	k.put(deer(k, false), at(Vector3(3.6, 0, 0.9), -0.4))
	k.put(sleeper(k, 0), at(Vector3(3.0, 2.0, 0.2), 0.2))
