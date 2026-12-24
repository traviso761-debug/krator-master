extends RefCounted
# The hero on another build: his skin, joints, eyes and hair, and his clothes taken in, let out, shortened and lengthened to fit.
#   var f := HeroFit.of({"body": "mpfb_female", "morph": {"height": -0.6, "weight": 1.0}}, pack)     # a character record of
#       krator/character/kchar.gd (its body, morph and ancestry); null: it is his own build, or fit.bin is not here
#   f.metre, f.size, f.rest_t                          # for hero_motion.gd: one of his metres on that body; its joints
#   f.cloth("tunica")                                  # three rows of a matrix a point, for the pass that poses the cloth
#   f.places("skin"), f.places("belt"), f.places("crop")        # points and normals (of hair: points alone)
# Each of these is begun by of() on the pool's threads, and waited for when it is asked for.
# A build is a way the skin went (the sliders' tables, tools/hero_cloth/fit.py); each point worn goes the way of the skin round it, and
# turns and grows as that does. Nothing is simulated: the folds and their play are those he was dressed with. A garment costs one
# matrix a point, laid on its rest shape before the bones carry it (shaders/hero/cloth_pose.gdshaderinc).
#   f.folds(pack)                                      # the pack to read the clothes from when this build has folds of its own, else null
# A build that is met often can be given folds of its own (tools/hero_cloth/regrade.py, data/hero/char/folds/): the same clothes let out or
# taken in and let fall again on it. They are differences from this refit, so everything above still holds; without the file it is as it was.

const Pack := preload("res://krator/hero/hero_pack.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const FILE := "res://data/hero/char/fit.bin"
const FOLDS := "res://data/hero/char/folds/"
const FEELS := ["age", "muscle", "weight", "height", "proportions", "cupsize", "firmness", "measure-neck-circ-decr-incr"]      # the sliders the clothes feel
const BODIES := {"mpfb_male": ["mpfb_male", 1.0], "mpfb_female": ["mpfb_female", 1.0], "mpfb_giant": ["mpfb_male", 2.0]}      # whose sliders, and how large

var build := ""                            # which build it is, in one line
var woman := false
var size := 1.0
var metre := 1.0                           # one of his metres on this body: its legs to his
var lift := 0.0                            # how much higher its soles are than his, before it is set down
var tall := 1.0                            # its height to his
var room := 0.0                            # how much farther its skirt is from its hand than his from his, his arms hanging as they do (metres; less than 0: nearer)
var wide := 0.0                            # so how much farther from its sides it holds its arms (radians)
var rest_t := PackedVector3Array()         # its joints, each in its parent's frame, metres
var eye_at := PackedVector3Array()
var eye_k := 1.0
var _p: RefCounted
var _h: RefCounted
var _kit := ""
var _w := PackedFloat32Array()             # how much of each row of its tables
var _cage := PackedVector3Array()          # which way each of the skin's few points went
var _skin := PackedVector3Array()          # and each point of the skin that shows
var _made := {}
var _jobs := PackedInt64Array()
var _todo: Array[Callable] = []
var _lock := Mutex.new()


static func of(rec: Dictionary, hero: RefCounted) -> RefCounted:
	var b: Array = BODIES.get(str(rec.get("body", "mpfb_male")), [])
	if b.is_empty() or not FileAccess.file_exists(FILE):
		return null
	var p: RefCounted = Pack.open(FILE)
	if p == null:
		return null
	var kit: Dictionary = p.head["kits"][b[0]]
	var by := KChar.morph_weights(rec, kit)
	var w := PackedFloat32Array()
	var any := float(b[1]) != 1.0
	for t in kit["rows"]:                  # -1: the whole way from the man to this body
		w.append(1.0 if int(t) < 0 else by[int(t)])
		any = any or w[-1] != 0.0
	if not any:
		return null
	var f := new()
	f._p = p
	f._h = hero
	f._kit = b[0]
	f._w = w
	f.size = b[1]
	f.woman = b[0] == "mpfb_female"
	f.build = name_of(rec)
	f._measure()
	f._begin()
	return f


# a build in one line, to a hundredth of each slider the clothes feel: name_of of tools/hero_cloth/regrade.py, word for word
static func name_of(rec: Dictionary) -> String:
	var out := PackedStringArray([str(rec.get("body", "mpfb_male"))])
	var m: Dictionary = rec["morph"] if rec.get("morph") is Dictionary else {}
	for k: String in FEELS:
		var v := int(floorf(float(m.get(k, 0.0)) * 100.0 + 0.5))
		if v != 0:
			out.append("%s %d" % [k, v])
	if rec.get("ancestry") is Dictionary:
		var a: Dictionary = rec["ancestry"]
		var sum := 0.0
		for r: String in KChar.RACES:
			sum += maxf(0.0, float(a.get(r, 0.0)))
		if sum > 0.0:
			for r: String in KChar.RACES:
				out.append("%s %d" % [r, int(floorf(maxf(0.0, float(a.get(r, 0.0))) / sum * 100.0 + 0.5))])
	return ", ".join(out)


static func file_of(name: String) -> String:
	return FOLDS + name.sha1_text().left(16) + ".bin"


# hero: the pack his clothes are read from. A file that was made for another build, or from another hero.bin, is left alone
func folds(hero: RefCounted, path := file_of(build)) -> RefCounted:
	if not FileAccess.file_exists(path):
		return null
	var p: RefCounted = Pack.open(path)
	if p == null:
		return null
	if p.head.get("build", "") != build:
		push_warning("hero_fit: %s holds the folds of %s, not of %s" % [path, p.head.get("build", "?"), build])
		return null
	for n: String in p.head["cloth"]:
		var a: Dictionary = p.head["cloth"][n]
		var b: Dictionary = hero.head["cloth"].get(n, {})
		if b.is_empty() or int(a["n"]) != int(b["n"]) or int(a["k"]) != int(b["k"]) or int(a["from"][0]) != int(hero.head["arrays"][n + ".mean"]["z"]) or int(a["from"][1]) != int(hero.head["arrays"][n + ".shapes"]["z"]):
			push_warning("hero_fit: %s was made with other clothes: run tools/hero_cloth/regrade.py again" % path)
			return null
	return Folds.new(hero, p)


# the tables' rows by their weights, added up
func _sum(n: String) -> PackedFloat32Array:
	var a: PackedFloat32Array = _p.floats("%s.%s" % [_kit, n])
	var z := a.size() / _w.size()
	var out := PackedFloat32Array()
	out.resize(z)
	for r in _w.size():
		var k := _w[r]
		if k != 0.0:
			for i in z:
				out[i] += a[r * z + i] * k
	return out


# the same of a table of whole numbers, three a point
func _ways(n: String, count: int) -> PackedVector3Array:
	var a: PackedByteArray = _p.raw("%s.%s" % [_kit, n])
	var unit := float(_p.head["unit"])
	var out := PackedVector3Array()
	out.resize(count)
	out.fill(Vector3(0.0, -lift, 0.0))
	for r in _w.size():
		var k := _w[r] * unit
		if k == 0.0:
			continue
		var at := r * count * 6
		for i in count:
			out[i] += Vector3(a.decode_s16(at), a.decode_s16(at + 2), a.decode_s16(at + 4)) * k
			at += 6
	return out


func _measure() -> void:
	# the ground: he stands on his lowest points, and other ones may be this body's
	var low: PackedFloat32Array = _p.floats("low")
	var down := _sum("low")
	var was := INF
	var now := INF
	for i in low.size():
		was = minf(was, low[i])
		now = minf(now, low[i] + down[i])
	lift = now - was
	# its joints
	var rest: PackedFloat32Array = _h.floats("rest")
	var names: Array = _h.head["bones"]
	var up: Array = _h.head["parent"]
	var d := _sum("joints")
	var at := PackedVector3Array()
	var old := PackedVector3Array()
	for i in names.size():
		var o := Vector3(rest[i * 12 + 3], rest[i * 12 + 7], rest[i * 12 + 11])
		old.append(o)
		at.append((o + Vector3(d[i * 3], d[i * 3 + 1] - lift, d[i * 3 + 2])) * size)
		var u := int(up[i])
		if u < 0:
			rest_t.append(at[i])
		else:                              # into the parent's frame: its turn at rest is his
			var r := Basis(Vector3(rest[u * 12], rest[u * 12 + 4], rest[u * 12 + 8]), Vector3(rest[u * 12 + 1], rest[u * 12 + 5], rest[u * 12 + 9]), Vector3(rest[u * 12 + 2], rest[u * 12 + 6], rest[u * 12 + 10]))
			rest_t.append(r.transposed() * (at[i] - at[u]))
	var a := names.find("LeftUpLeg")
	var b := names.find("LeftLeg")
	var c := names.find("LeftFoot")
	metre = (at[a].distance_to(at[b]) + at[b].distance_to(at[c])) / (old[a].distance_to(old[b]) + old[b].distance_to(old[c]))
	var s := names.find("LeftArm")
	var h := names.find("LeftForeArm")
	var w := names.find("LeftHand")
	room = _sum("room")[0]
	wide = clampf(-room * size * 1.3 / (at[s].distance_to(at[h]) + at[h].distance_to(at[w]) * 1.3), 0.0, 0.3)
	var top := names.find("Head")
	tall = at[top].y / old[top].y
	var e := _sum("eyes")
	eye_k = 0.0
	for i in 2:
		var x: Array = _h.head["eyes"][i]["at"]
		var r: float = _h.head["eyes"][i]["r"]
		eye_at.append(Vector3(x[0] + e[i * 4], x[1] + e[i * 4 + 1] - lift, x[2] + e[i * 4 + 2]) * size)
		eye_k += 0.5 * (r + e[i * 4 + 3]) / r * size


# ---------------------------------------------------------------------------------------------------------- by the pool's threads
func _begin() -> void:
	_cage = _ways("cage", int(_p.head["cage"]))
	for n: String in _h.head["cloth"]:
		_give(_cloth.bind(n), n)
	for n: String in ["bootLeft", "bootRight", "belt"]:
		_give(_solid.bind(n), n)
	_give(_face, "skin")


func _give(job: Callable, n: String) -> void:
	_jobs.append(KWorkers.track(WorkerThreadPool.add_task(job, true, "hero_fit " + n), "hero_fit " + n))


func _keep(n: String, what: Variant) -> void:
	_lock.lock()
	_made[n] = what
	_lock.unlock()


func _take(n: String) -> Variant:
	for id in _jobs:
		KWorkers.join(id, "hero_fit")
	_jobs.clear()
	return _made[n]


# half floats, four at a time, by way of a picture: the engine turns those over far quicker than a script can
func _fours(n: String) -> PackedVector4Array:
	var s: Array = _p.shape(n)
	var im := Image.create_from_data(int(s[1]), int(s[0]), false, Image.FORMAT_RGBAH, _p.raw(n))
	im.convert(Image.FORMAT_RGBAF)
	return im.get_data().to_vector4_array()


# for every point (or strand's root) the map that takes the rest shape near it to this body: rows of three, four numbers each.
# d: which way the skin went; x: the points at rest, `skip` floats from one to the next
func _maps(n: String, d: PackedVector3Array, x: PackedFloat32Array, skip: int) -> PackedVector4Array:
	var at: PackedInt32Array = _p.ints(n + ".at")
	var by := _fours(n + ".by")
	var near := int(_p.shape(n + ".at")[1])
	var count := at.size() / near
	var out := PackedVector4Array()
	out.resize(count * 3)
	var o := 0
	for i in count:
		var rx := Vector4.ZERO
		var ry := Vector4.ZERO
		var rz := Vector4.ZERO
		for k in near:
			var v := d[at[o]]
			var b := by[o]
			rx += b * v.x
			ry += b * v.y
			rz += b * v.z
			o += 1
		# in w is where the point itself goes: the map about it, written about the origin
		var p := Vector3(x[i * skip], x[i * skip + 1], x[i * skip + 2])
		rx.w += p.x - (1.0 + rx.x) * p.x - rx.y * p.y - rx.z * p.z
		ry.w += p.y - ry.x * p.x - (1.0 + ry.y) * p.y - ry.z * p.z
		rz.w += p.z - rz.x * p.x - rz.y * p.y - (1.0 + rz.z) * p.z
		rx.x += 1.0
		ry.y += 1.0
		rz.z += 1.0
		out[i * 3] = rx * size
		out[i * 3 + 1] = ry * size
		out[i * 3 + 2] = rz * size
	return out


func _cloth(n: String) -> void:
	_keep(n, _maps(n, _cage, _h.floats(n + ".mean"), 12))


func _solid(n: String) -> void:
	var x: PackedFloat32Array = _h.floats(n + ".v")
	var m := _maps(n, _cage, x, 3)
	var v := PackedVector3Array()
	var nn: PackedVector3Array = _h.vec3s(n + ".n")
	v.resize(nn.size())
	for i in nn.size():
		var a := m[i * 3]
		var b := m[i * 3 + 1]
		var c := m[i * 3 + 2]
		var q := Vector4(x[i * 3], x[i * 3 + 1], x[i * 3 + 2], 1.0)
		v[i] = Vector3(a.dot(q), b.dot(q), c.dot(q))
		# what is square to a surface stays square to it: by the rows' cross products
		var ra := Vector3(a.x, a.y, a.z)
		var rb := Vector3(b.x, b.y, b.z)
		var rc := Vector3(c.x, c.y, c.z)
		var was := nn[i]
		nn[i] = Vector3(rb.cross(rc).dot(was), rc.cross(ra).dot(was), ra.cross(rb).dot(was)).normalized()
	_keep(n, [v, nn])


# the skin that shows, its normals turned as the surface turned; then the hair that stands on it
func _face() -> void:
	_skin = _ways("skin", int(_p.head["skin"]))
	var src: PackedInt32Array = _p.ints("skin.src")
	var v: PackedVector3Array = _h.vec3s("skin.v")
	var n: PackedVector3Array = _h.vec3s("skin.n")
	var ix: PackedInt32Array = _h.ints("skin.i")
	var one := {}                          # points that lie together, where the map is cut, turn together
	var of := PackedInt32Array()
	of.resize(v.size())
	var to := PackedVector3Array()
	to.resize(v.size())
	for i in v.size():
		var a := src[i * 2]
		var b := src[i * 2 + 1]
		to[i] = (v[i] + (_skin[a] + _skin[b]) * 0.5) * size
		var key := mini(a, b) * 65536 + maxi(a, b)
		if not one.has(key):
			one[key] = one.size()
		of[i] = one[key]
	var turn := PackedVector3Array()
	turn.resize(one.size())
	var was := PackedVector3Array()
	was.resize(one.size())
	for f in range(0, ix.size(), 3):
		var a := ix[f]
		var b := ix[f + 1]
		var c := ix[f + 2]
		var x := (v[c] - v[a]).cross(v[b] - v[a])
		var y := (to[c] - to[a]).cross(to[b] - to[a])
		for k: int in [of[a], of[b], of[c]]:
			was[k] += x
			turn[k] += y
	for i in v.size():
		n[i] = (n[i] + turn[of[i]].normalized() - was[of[i]].normalized()).normalized()
	_keep("skin", [to, n])
	for h: String in ["crop", "beard", "brow", "lash"]:
		var x: PackedFloat32Array = _h.floats(h + ".v")
		var each := int(_h.head["meshes"][h]["joints"]) * 2
		var m := _maps(h, _skin, x, each * 3)
		var out := PackedVector3Array()
		out.resize(x.size() / 3)
		for i in m.size() / 3:
			var t := Transform3D(Vector3(m[i * 3].x, m[i * 3 + 1].x, m[i * 3 + 2].x), Vector3(m[i * 3].y, m[i * 3 + 1].y, m[i * 3 + 2].y), Vector3(m[i * 3].z, m[i * 3 + 1].z, m[i * 3 + 2].z), Vector3(m[i * 3].w, m[i * 3 + 1].w, m[i * 3 + 2].w))
			for k in range(i * each, (i + 1) * each):
				out[k] = t * Vector3(x[k * 3], x[k * 3 + 1], x[k * 3 + 2])
		_keep(h, [out])


# ------------------------------------------------------------------------------------------------------------------ what is made
func cloth(n: String) -> PackedVector4Array:        # three rows a point
	return _take(n)


func places(n: String) -> Array:                    # [points, normals], or for hair [points]
	return _take(n)


# The first man's pack with a body's own folds let in: each garment's average is its own, and to its shapes are added a few more, with their
# amounts to every point of the stride. Read as a hero_pack.gd is.
class Folds extends RefCounted:
	var head: Dictionary
	var _his: RefCounted
	var _own: RefCounted


	func _init(his: RefCounted, own: RefCounted) -> void:
		_his = his
		_own = own
		head = his.head.duplicate()
		var c := {}
		for n: String in his.head["cloth"]:
			var h: Dictionary = (his.head["cloth"][n] as Dictionary).duplicate()
			if own.head["cloth"].has(n):
				h["k"] = int(h["k"]) + int(own.head["cloth"][n]["more"])
			c[n] = h
		head["cloth"] = c


	func has(n: String) -> bool:
		return _his.has(n)


	func shape(n: String) -> Array:
		return _his.shape(n)


	func raw(n: String) -> PackedByteArray:
		var g := n.get_slice(".", 0)
		var what := n.trim_prefix(g + ".")
		if not _own.head["cloth"].has(g):
			return _his.raw(n)
		if what == "mean":
			return _own.raw(n)
		if what == "shapes":
			return _side_by_side(_his.raw(n), _own.raw(g + ".more"), int(head["cloth"][g]["n"]))
		if what.begins_with("a."):
			return _side_by_side(_his.raw(n), _own.raw(n), int(shape(n)[0]))
		if what == "lo" or what == "hi":
			return _side_by_side(_his.raw(n), _own.raw(n), 1)
		if what == "wind":                 # what the wind does to him it does to them: their own shapes stay out of it
			var calm := PackedByteArray()
			calm.resize(16 * int(_own.head["cloth"][g]["more"]))
			return _side_by_side(_his.raw(n), calm, 4)
		return _his.raw(n)


	# two tables of as many rows, each row of the second after the same row of the first
	static func _side_by_side(a: PackedByteArray, b: PackedByteArray, rows: int) -> PackedByteArray:
		var x := a.size() / rows
		var y := b.size() / rows
		var out := PackedByteArray()
		for i in rows:
			out.append_array(a.slice(i * x, (i + 1) * x))
			out.append_array(b.slice(i * y, (i + 1) * y))
		return out


	func floats(n: String) -> PackedFloat32Array:
		return raw(n).to_float32_array()


	func ints(n: String) -> PackedInt32Array:
		return raw(n).to_int32_array()


	func vec2s(n: String) -> PackedVector2Array:
		return raw(n).to_vector2_array()


	func vec3s(n: String) -> PackedVector3Array:
		return raw(n).to_vector3_array()


	func vec4s(n: String) -> PackedVector4Array:
		return raw(n).to_vector4_array()
