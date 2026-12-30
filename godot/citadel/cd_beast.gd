extends RefCounted
## THE STABLE'S BEASTS, WHAT IS HIDE OF THEM (2026-12-28): heads and feet out of tools/make_glyptodont.py, and lather. Laid into whatever kit one gives, where its frame stands, in a
## stuff of the family `pach` (cd_pachy.gdshader). The shells are cd_guard_stable.gd's.
##   head shut calf calfshut   from the neck forward along +z (eyes open, eyes shut, and the calf's, which has less nose)       fore hind   on the ground, its toes to +z
##   hair hairc                the bristles that go with a head
const Cd := preload("res://citadel/cd_kit.gd")
const FILE := "res://citadel/data/art/glyptodont.bin"
const CARVED := "res://citadel/data/art/carved.bin"      # (chairs, by the same hand: tools/make_carved.py, cd_thrones.gd)
const REALM := "res://citadel/data/art/realm.bin"        # (the council's map in slabs of stone: tools/make_realm.py, cd_craft.gd realm)
const EYE := Vector3(0.238, 0.082, 0.372)
static var part := {}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func _read(file: String) -> void:
	var f := FileAccess.open(file, FileAccess.READ)
	assert(f != null and f.get_buffer(4).get_string_from_ascii() == "KGLY", file)
	for _q in f.get_32():
		var nm := f.get_buffer(8).get_string_from_ascii()
		var n := f.get_32()
		var t := f.get_32()
		var lo := Vector3(f.get_float(), f.get_float(), f.get_float())
		var size := Vector3(f.get_float(), f.get_float(), f.get_float())
		var a := f.get_buffer(n * 6)
		var b := f.get_buffer(n * 4)
		var c := f.get_buffer(n * 2)
		var d := f.get_buffer(t * 6)
		f.seek((f.get_position() + 3) & ~3)
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var u := PackedVector2Array()
		var ix := PackedInt32Array()
		v.resize(n)
		nn.resize(n)
		u.resize(n)
		ix.resize(t * 3)
		for i in n:
			v[i] = lo + Vector3(a.decode_u16(i * 6), a.decode_u16(i * 6 + 2), a.decode_u16(i * 6 + 4)) / 65535.0 * size
			nn[i] = Vector3(b.decode_s8(i * 4), b.decode_s8(i * 4 + 1), b.decode_s8(i * 4 + 2)).normalized()
			u[i] = Vector2(c.decode_s8(i * 2), c.decode_s8(i * 2 + 1)) / 127.0
		for i in t * 3:
			ix[i] = d.decode_u16(i * 2)
		part[nm] = {"v": v, "n": nn, "u": u, "i": ix}


static func lay(w: Cd, nm: String, key: String) -> void:
	if not part.has(nm):
		_read(CARVED if nm.begins_with("carved") or nm == "drape" else (REALM if nm.begins_with("realm.") else FILE))
	var q: Dictionary = part[nm]
	var b := w.buf(key)
	var from := b.v.size()
	var m := w.xf.basis.inverse().transposed()
	for i in (q["v"] as PackedVector3Array).size():
		var n: Vector3 = (m * (q["n"] as PackedVector3Array)[i]).normalized()
		var t := n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
		b.v.append(w.xf * (q["v"] as PackedVector3Array)[i])
		b.n.append(n)
		b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
	b.u.append_array(q["u"])
	for i in (q["i"] as PackedInt32Array):
		b.i.append(from + i)


## whatever else is made of the same hide by turning and rolling: it has no folds of its own
static func plain(w: Cd, key: String, from: int, open := 0.80) -> void:
	var b := w.buf(key)
	for i in range(from, b.u.size()):
		b.u[i] = v2(open, 0.0)


## the head whole: with its eyes, its bristles, and what is tied round its neck
static func head(w: Cd, skin: String, collar: String, asleep: bool, calf := false) -> void:
	w.push(Transform3D(Basis(Vector3.RIGHT, 0.0 if asleep else 0.20), Vector3.ZERO))      # (it carries it low)
	lay(w, ("calf" if calf else "head") if not asleep else ("calfshut" if calf else "shut"), skin)
	lay(w, "hairc" if calf else "hair", "hair.br")
	if not asleep:
		for s: float in [-1.0, 1.0]:
			var out := Vector3(s * 0.88, 0.10, 0.46).normalized()
			var e := Vector3(s * EYE.x, EYE.y * (1.0 if not calf else 1.0), EYE.z if not calf else 0.22 + (EYE.z - 0.22) * 0.83)
			var up := (Vector3.UP - out * out.y).normalized()
			w.push(Transform3D(Basis(up.cross(out), up, out), e))
			var r := 0.0272 * (1.16 if calf else 1.0)
			w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (the eye looks along its axis: a ring of brown, and black in the middle)
			var rows := [0.0, 0.20, 0.40, 0.56, 0.62, 0.74, 0.94, 1.2]
			var black := PackedVector2Array()
			var brown := PackedVector2Array()
			for i in 4:
				black.append(v2(r * sin(float(rows[i])), r * cos(float(rows[i]))))
			for i in range(3, 8):
				brown.append(v2(r * sin(float(rows[i])), r * cos(float(rows[i]))))
			black.reverse()
			brown.reverse()
			w.lathe("obs", black, 20)
			w.lathe("eye.br", brown, 20)
			w.pop()
			w.pop()
	if collar != "":
		var ring := PackedVector3Array()
		for i in 41:
			var a := TAU * i / 40.0
			ring.append(Vector3(cos(a) * 0.330, sin(a) * 0.372 - 0.022, -0.075 + 0.02 * sin(a)))
		w.tube(collar, ring, 0.021, 8)
		for i in 5:
			var a := PI * 1.5 + (i - 2) * 0.24
			w.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.345, sin(a) * 0.392 - 0.052, -0.080)))
			w.lathe("brass", PackedVector2Array([v2(0.030, -0.034), v2(0.031, -0.024), v2(0.022, 0.004), v2(0.013, 0.020), v2(0.0, 0.024)]), 12)
			w.pop()
	w.pop()


## LATHER, or anything else that lies on something in clots: `on(u, v)` gives a point and the way out of it; it is as high as `high` where it is thickest, and where there is
## none of it there is nothing. `long`: how many times longer the clots are along v than along u.
static func lather(w: Cd, on: Callable, n: int, m: int, seed_: int, share: float, high: float, clot: Vector2, sunk := 0.012, key := "foam") -> void:
	var fn := FastNoiseLite.new()
	fn.seed = seed_
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.fractal_octaves = 3
	fn.frequency = 1.0
	var fine := FastNoiseLite.new()
	fine.seed = seed_ + 5
	fine.noise_type = FastNoiseLite.TYPE_CELLULAR
	fine.frequency = 1.0
	var P := PackedVector3Array()
	var T := PackedFloat32Array()
	var H := PackedFloat32Array()
	for j in m + 1:
		for i in n + 1:
			var u := float(i) / n
			var v := float(j) / m
			var q: Transform3D = on.call(u, v)
			var edge := smoothstep(0.0, 0.16, u) * smoothstep(0.0, 0.16, 1.0 - u) * smoothstep(0.0, 0.12, v) * smoothstep(0.0, 0.12, 1.0 - v)
			var t := fn.get_noise_2d(u / clot.x, v / clot.y) * 0.5 + 0.5 - (1.0 - share) - 0.6 * (1.0 - edge)
			var h := high * clampf(pow(maxf(0.0, t) * 3.2, 0.80), 0.0, 1.0) * (0.78 + 0.34 * absf(fine.get_noise_2d(u / clot.x * 6.0, v / clot.y * 6.0)))
			T.append(t)
			H.append(h)
			P.append(q.origin + q.basis.y * (h - sunk))
	var b := w.buf(key)
	var from := b.v.size()
	for j in m + 1:
		for i in n + 1:
			var c := j * (n + 1) + i
			var du := P[j * (n + 1) + mini(i + 1, n)] - P[j * (n + 1) + maxi(i - 1, 0)]
			var dv := P[mini(j + 1, m) * (n + 1) + i] - P[maxi(j - 1, 0) * (n + 1) + i]
			var q: Transform3D = on.call(float(i) / n, float(j) / m)
			var nn := du.cross(dv)
			if nn.dot(q.basis.y) < 0.0:
				nn = -nn
			nn = (w.xf.basis * nn).normalized()
			var t := (w.xf.basis * du).normalized()
			b.v.append(w.xf * P[c])
			b.n.append(nn)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(v2(T[c], H[c]))      # (how much of it there is: cd_foam opens it into bubbles where that is little)
	for j in m:
		for i in n:
			var c := [j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i]
			if maxf(maxf(T[c[0]], T[c[1]]), maxf(T[c[2]], T[c[3]])) < -0.24:
				continue
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				var a0: int = from + int(c[tri[0]])
				var a1: int = from + int(c[tri[1]])
				var a2: int = from + int(c[tri[2]])
				if (b.v[a1] - b.v[a0]).cross(b.v[a2] - b.v[a0]).dot(b.n[a0]) < 0.0:
					b.i.append_array(PackedInt32Array([a0, a1, a2]))
				else:
					b.i.append_array(PackedInt32Array([a0, a2, a1]))
