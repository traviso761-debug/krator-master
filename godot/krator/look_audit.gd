extends RefCounted
## WHAT NOBODY SHOULD SEE: the back of a face, or out of the house through a crack. walk_audit.gd knows every place where a person can stand in a
## built place; from each of them this looks round, with rays, at the very triangles that are drawn:
##   back       a face is drawn from its one side only. Whoever meets it from behind looks into a thing: it is wound inside out, or it lacks a side
##              (a box without its end, a beam without its underside, a cloth in two skins open at the edge), or the wall was drawn for the next room
##   nothing    no face in that direction, and no glass either: a slit, a corner nobody closed. It is told by what stands at its rim
##   inside     one stands in a drawn thing: a pier, a cistern, a statue's base that nobody made solid
##   through    ... or in a low one, a bench or a desk, up to the waist: stands()
##   held       and the other way about: one is stopped, and nothing is drawn there. A wall's box straight across its own reveal: held()
##   across     ... or goes from one place to the next through something upright: a wall that was drawn over a doorway: across()
## and of the light: which lamps shine into a room through its wall: shines()
## and of the things themselves: which of them nobody can see at all, from anywhere: unseen()
## No picture shows the first (it reads as a slightly odd version of the thing), and a picture shows the second only from where one thought of
## standing. This stands everywhere, needs no renderer (--headless) and names the part, the stuff and the place.
##
##   var a := preload("res://krator/look_audit.gd").new()
##   a.add("hall", hall_node)                                       (every zone once: its triangles in the world's axes)
##   var got: Array = a.look(["hall", "court"], eyes, 60)           (what is drawn together; from where; rays from each)
##   for q: Dictionary in a.gathered(got): print(q)
##   for q: Dictionary in a.gathered(a.stands(["hall"], feet)): print(q)
##
## What is meant to be seen from both sides (cull_disabled, or a cloth drawn as two skins in one place) has no back; what is cut out of a card or is
## glass (ALPHA, discard, blend_) is looked through; a door (whatever hangs on an AnimatableBody3D, or on a node with the meta "moves") is not where
## it is drawn while somebody stands beside it. The rays are drawn from a seed: the same building gives the same list. Used by tests/sanctum_walk_test.gd (--part=look).

const HAND := 0.12          # a back with a front this close behind it is two rooms' walls standing back to back, and the one a finger through the other
const NOSE := 0.3            # nearer than this one's face is in it: a leaf of a door that stands open in the plan, a curtain one walks through
const CHUNK := 256          # eyes to a task
const DOOR := 2.6           # a door is open for whoever is this near to it
const SHADE := 0.9          # what is nearer than this to a lamp is its own: its shade, its chain, the bracket, the stone it hangs from
const DIM := 0.003          # light that is no more than this on a white wall is not seen
const RIM: Array[float] = [0.004, 0.012, 0.035, 0.09, 0.2, 0.45]      # how wide a hole is, in radians: the nearest thing round it
const TEN: Array[Vector3] = [Vector3(1, 0.02, 0), Vector3(0.7071, 0.02, 0.7071), Vector3(0, 0.02, 1), Vector3(-0.7071, 0.02, 0.7071), Vector3(-1, 0.02, 0),
	Vector3(-0.7071, 0.02, -0.7071), Vector3(0, 0.02, -1), Vector3(0.7071, 0.02, -0.7071), Vector3(0.80, 0.52, 0.30), Vector3(-0.80, 0.52, -0.30)]

var names: Array = []       # [part, stuff, does it move]
var tris := 0
var rays := 0
var _g := {}                # id -> {tm, gl, f, end, who, two}
var _ids: Array = []
var _eyes := PackedVector3Array()
var _ways := PackedVector3Array()
var _each := 0
var _salt := 0
var _holes := true
var _lo := 0.3
var _hi := 1.6
var _lamps: Array = []
var _to := PackedVector3Array()
var _got: Array = []
var _sees := {}
var _from := {}             # place -> [its eyes, {a cube of three metres: the eyes in it}]
var _what: Array = []
var _least := 0.0
var _lock := Mutex.new()


## keep(node) -> bool: left out where false. stuff(material) -> String: what to call it
func add(id: String, root: Node3D, keep := Callable(), stuff := Callable()) -> int:
	var f := PackedVector3Array()
	var gl := PackedVector3Array()
	var end := PackedInt32Array()      # (a run of faces from one surface of one piece ends here: whose they are is looked up when a ray asks)
	var who := PackedInt32Array()
	var two := PackedByteArray()
	var one := PackedInt32Array()      # (how many faces of it are one standing of the piece)
	var flat := {}
	for n: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY or not _shown(n, root) or (keep.is_valid() and not bool(keep.call(n))):
			continue
		var mesh: Mesh = null
		var xfs: Array = []
		var turned := false
		if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
			var mm := (n as MultiMeshInstance3D).multimesh
			mesh = mm.mesh
			var own: Array = n.get_meta("xfs", [])      # (headless, a MultiMesh forgets its places: whoever made it says them)
			if own.is_empty():
				for i in mm.instance_count:
					own.append(mm.get_instance_transform(i))
			if mm.visible_instance_count >= 0:      # (goods: as many are drawn as the sim has)
				own = own.slice(0, mm.visible_instance_count)
			for x: Transform3D in own:
				xfs.append(gi.global_transform * x)
		elif n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
			xfs.append(gi.global_transform)
			turned = gi.global_transform.basis.determinant() < 0.0      # (the renderer turns a mirrored piece the right way out; a MultiMesh's places it does not)
		if mesh == null or xfs.is_empty():
			continue
		for s in mesh.get_surface_count():
			if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var m: Material = gi.material_override if gi.material_override != null else (n as MeshInstance3D).get_active_material(s) if n is MeshInstance3D else mesh.surface_get_material(s)
			var key := [mesh, s]
			if not flat.has(key):
				flat[key] = _faces(mesh, s, turned)
			var fs: PackedVector3Array = flat[key]
			if fs.is_empty():
				continue
			var how := sides(m)
			if how == 2:
				for x: Transform3D in xfs:
					gl.append_array(x * fs)
				continue
			for x: Transform3D in xfs:
				f.append_array(x * fs)
			end.append(f.size() / 3)
			who.append(names.size())
			two.append(how)
			one.append(fs.size() / 3)
			names.append([String(n.name), str(stuff.call(m)) if stuff.is_valid() else (m.resource_name if m != null else ""), _moves(n, root)])
	var q := {"f": f, "end": end, "who": who, "two": two, "one": one, "tm": null, "gl": null}
	for w: Array in [["tm", f], ["gl", gl]]:
		if not (w[1] as PackedVector3Array).is_empty():
			var t := TriangleMesh.new()
			t.create_from_faces(w[1])
			q[w[0]] = t
	_g[id] = q
	tris += f.size() / 3
	return f.size() / 3


static func _faces(mesh: Mesh, s: int, turned: bool) -> PackedVector3Array:
	var a := mesh.surface_get_arrays(s)
	if a.is_empty() or a[Mesh.ARRAY_VERTEX] == null:
		return PackedVector3Array()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var out := v
	if not ix.is_empty():
		out = PackedVector3Array()
		out.resize(ix.size())
		for i in ix.size():
			out[i] = v[ix[i]]
	if turned:
		out = out.duplicate()
		for i in range(0, out.size() - 2, 3):
			var b := out[i + 1]
			out[i + 1] = out[i + 2]
			out[i + 2] = b
	return out


## 0: drawn from its front only; 1: from both sides; 2: looked through
static func sides(m: Material) -> int:
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		var c := (m as ShaderMaterial).shader.code
		return 2 if c.contains("ALPHA") or c.contains("discard") or c.contains("blend_") else (1 if c.contains("cull_disabled") else 0)
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		return 2 if b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED else (1 if b.cull_mode == BaseMaterial3D.CULL_DISABLED else 0)
	return 0


static func _moves(g: Node, top: Node) -> bool:
	while g != top and g != null:
		if g is AnimatableBody3D or g.has_meta("moves"):
			return true
		g = g.get_parent()
	return false


static func _shown(g: Node, top: Node) -> bool:
	while g != top and g != null:
		if g is Node3D and not (g as Node3D).visible:
			return false
		g = g.get_parent()
	return true


## `each` rays from every eye, in every direction alike; what is drawn while one stands there is in `ids`. holes = false under the open sky.
## Returns {what: back | nothing | inside, p (where), eye, d (which way), who (an index into names; of a hole: what stands at its rim),
## wide (of a hole: radians)}
func look(ids: Array, eyes: PackedVector3Array, each: int, salt := 0, holes := true) -> Array:
	_each = each
	_salt = salt
	_holes = holes
	rays += eyes.size() * each
	return _one_skinned(_ask(_task, ids, eyes))


## whoever stands at `feet` stands in something drawn, up to the knee or to the chest: a look straight down inside the body, along its middle
## and a hand's breadth to every side, meets a top between lo and hi over the floor. {what: through, p, eye (the feet), who}
func stands(ids: Array, feet: PackedVector3Array, lo := 0.3, hi := 1.6) -> Array:
	_lo = lo
	_hi = hi
	rays += feet.size() * 5
	return _ask(_down, ids, feet)


## WHAT STOPS ONE AND IS NOT DRAWN. feet: where a body on its way was stopped; ways: which way it was going, for each. Something must be drawn within `slack` of
## its skin there, before it or to a side, at some height between its feet and the top of its head; glass will do. r, tall: the body.
## {what: held, p and eye (the feet), d (the way it went), who: -1, wide (how far off its skin the nearest drawn thing is, 3 m at the most)}
func held(ids: Array, feet: PackedVector3Array, ways: PackedVector3Array, slack := 0.3, r := 0.36, tall := 1.74) -> Array:
	_ways = ways
	_least = r
	_lo = r + slack
	_hi = tall
	rays += feet.size() * 126
	return _ask(_felt, ids, feet)


## whoever goes from one place (`from`) to the one beside it (`to`, the same index) goes through something drawn: a line from the one to the other at the height
## of a knee, a belt and a chin meets a face. stands() looks down and cannot see this: a wall is a line from above, and a wall of another part of the house that was
## drawn over a door has no body to stop anybody. What moves, and what is drawn from both sides (a curtain, a hanging), is let by. {what: across, p, eye, who}
func across(ids: Array, from: PackedVector3Array, to: PackedVector3Array) -> Array:
	_to = to
	rays += from.size() * 3
	return _ask(_over, ids, from)


## LIGHT THAT COMES THROUGH A WALL. A lamp without a shadow lights whatever is in its reach, the room next door too, and there a wall stands in a
## warm light that nobody can explain. Looks round from `eyes` as look() does, and asks of every face it meets what each lamp gives it, by the engine's
## own rule, and whether something stands between the two. lamps: [{p, r (its reach), att, e (how strong), and of a spot d (which way), ang
## (radians), edge; by: another of these, that holds only what this lamp's shadow knows}]. Returns for each lamp {free, lost (the light that came straight and the light that came through something, over all the faces
## asked), n (how many it reached through something), most, p, eye (where that is worst)}: a lamp that has next to no `free` here belongs to
## another room
func shines(ids: Array, eyes: PackedVector3Array, each: int, lamps: Array, salt := 0) -> Array:
	_each = each
	_salt = salt
	_lamps = lamps
	rays += eyes.size() * each
	var out: Array = lamps.map(func(_l: Dictionary) -> Dictionary: return {"free": 0.0, "lost": 0.0, "n": 0, "most": 0.0, "p": Vector3.ZERO, "eye": Vector3.ZERO})
	for q: Array in _ask(_lit, ids, eyes):
		var o: Dictionary = out[q[0]]
		o["free"] += float(q[1])
		o["lost"] += float(q[2])
		o["n"] += int(q[3])
		if float(q[4]) > float(o["most"]):
			o["most"] = q[4]
			o["p"] = q[5]
			o["eye"] = q[6]
	return out


## WHAT IS DRAWN AND CANNOT BE SEEN. A thing laid into the wall it was to stand on is in no picture, and no other test misses it: forty-two little lamps were
## built inside their own board, and for two drafts whoever stood before it was told that nine of them were lit. Every thing (faces of one stuff in one piece
## that hang together at their corners) is asked whether anybody, anywhere, has it before him: from a place on its front to an eye, near ones first, and
## whether anything drawn stands between. eyes: place -> where one stands in it; sees: place -> what else is drawn while one is there. What stands in many
## places is seen when one of them is. least: the smallest worth asking. Returns [{who, p (its middle, of the first), size, n (faces), of (standings), asked (sight
## lines), sunk (those that met the BACK of a face first, or a face right on it: nearly all, and it is IN something; few, and it only stands behind), by (who
## stopped them: index into names -> how often)}], the largest first
func unseen(eyes: Dictionary, sees: Dictionary, least := 0.02) -> Array:
	_least = least
	_sees = {}
	_from = {}
	for id: String in eyes:
		var near := {}
		for p: Vector3 in (eyes[id] as PackedVector3Array):
			var c := Vector3i((p / 3.0).floor())
			if not near.has(c):
				near[c] = PackedVector3Array()
			near[c].append(p)
		_from[id] = [eyes[id], near]
		_sees[id] = [id] + (sees.get(id, []) as Array).filter(func(o: String) -> bool: return _g.has(o))
	_what = []
	for id: String in _g:
		var g: Dictionary = _g[id]
		for run in (g["end"] as PackedInt32Array).size():
			if not names[(g["who"] as PackedInt32Array)[run]][2]:
				_what.append([id, run])
	_what.sort_custom(func(x: Array, y: Array) -> bool: return (_g[x[0]]["one"] as PackedInt32Array)[x[1]] > (_g[y[0]]["one"] as PackedInt32Array)[y[1]])
	var things: Array = []
	for step: Array in [[_apart, _what.size()], [_sought, 0]]:
		var many: int = step[1]
		if many == 0:
			_what = things
			many = (things.size() + CHUNK - 1) / CHUNK
		_got = []
		_got.resize(many)
		if many > 0:
			WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(step[0], many, -1, true, "look_audit"))
		things = []
		for q: Variant in _got:
			if q != null:
				things.append_array(q)
	things.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["size"]) > float(y["size"]))
	return things


## what `unseen` gave, gathered by the piece it belongs to: the pieces of which nothing, or nearly nothing, can be seen from anywhere. Somebody made each of them, and it stands in
## a wall, in the rock or behind a cloth. [{id, name, p, size, n (its faces), of (in how many places)}], the largest first. (What is laid straight into a room's own mesh has no name.)
func whole(got: Array, share := 0.9) -> Array:
	var all := {}
	for id: String in _g:
		var g: Dictionary = _g[id]
		for run in (g["end"] as PackedInt32Array).size():
			var nm: Array = names[(g["who"] as PackedInt32Array)[run]]
			if not nm[2] and not str(nm[0]).begins_with("M_"):
				var k := "%s/%s" % [id, nm[0]]
				all[k] = int(all.get(k, 0)) + int((g["one"] as PackedInt32Array)[run])
	var gone := {}
	for q: Dictionary in got:
		var k := "%s/%s" % [q["id"], names[q["who"]][0]]
		if not all.has(k):
			continue
		if not gone.has(k):
			gone[k] = {"id": q["id"], "name": names[q["who"]][0], "n": 0, "of": q["of"], "p": q["p"], "size": q["size"]}
		gone[k]["n"] += int(q["n"])
	var out: Array = []
	for k: String in gone:
		if int(gone[k]["n"]) >= share * int(all[k]):
			out.append(gone[k])
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["size"]) > float(y["size"]))
	return out


## one surface of one piece, taken apart into what hangs together
func _apart(i: int) -> void:
	var id: String = _what[i][0]
	var run: int = _what[i][1]
	var g: Dictionary = _g[id]
	var f: PackedVector3Array = g["f"]
	var end: PackedInt32Array = g["end"]
	var was := 0 if run == 0 else end[run - 1]
	var m: int = (g["one"] as PackedInt32Array)[run]
	var at := {}
	var up := PackedInt32Array()
	var c := PackedInt32Array()
	c.resize(m)
	for j in m:
		var r := -1
		for q in 3:
			var k := Vector3i((f[(was + j) * 3 + q] * 4000.0).round())
			var v: int = at.get(k, -1)
			if v < 0:
				v = up.size()
				at[k] = v
				up.append(v)
			while up[v] != v:
				up[v] = up[up[v]]
				v = up[v]
			if r < 0:
				r = v
			elif v != r:
				up[v] = r
		c[j] = r
	var by := {}
	for j in m:
		var v := c[j]
		while up[v] != v:
			v = up[v]
		if not by.has(v):
			by[v] = PackedInt32Array()
		by[v].append(j)      # (not `as PackedInt32Array`: that is a copy)
	var out: Array = []
	for v: int in by:
		var js: PackedInt32Array = by[v]
		var box := AABB(f[(was + js[0]) * 3], Vector3.ZERO)
		for j: int in js:
			for q in 3:
				box = box.expand(f[(was + j) * 3 + q])
		if box.size.length() >= _least:
			out.append({"id": id, "run": run, "was": was, "one": m, "of": (end[run] - was) / m, "js": js, "who": (g["who"] as PackedInt32Array)[run], "n": js.size(), "p": box.get_center(), "size": box.size.length(),
				"asked": 0, "sunk": 0, "by": {}})
	_lock.lock()
	_got[i] = out
	_lock.unlock()


func _sought(i: int) -> void:
	var rng := RandomNumberGenerator.new()
	var out: Array = []
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _what.size())):
		rng.seed = hash([e, 0x5EE])
		if not _is_seen(_what[e], rng):
			out.append(_what[e])
	_lock.lock()
	_got[i] = out
	_lock.unlock()


func _is_seen(q: Dictionary, rng: RandomNumberGenerator) -> bool:
	var id: String = q["id"]
	var stands: Array = range(int(q["of"]))
	var from: Array = [id] + _sees.keys().filter(func(o: String) -> bool: return o != id and (_sees[o] as Array).has(id))
	for turn in 3:      # (what stands in many places is asked for in three of them)
		var at: int = stands[0] if stands.size() == 1 else rng.randi() % stands.size()
		var c := Vector3i(((q["p"] as Vector3) / 3.0).floor())
		if at > 0:
			var f: PackedVector3Array = _g[id]["f"]
			c = Vector3i((f[(int(q["was"]) + int(q["one"]) * at + (q["js"] as PackedInt32Array)[0]) * 3] / 3.0).floor())
		for zn: String in from:
			if not _from.has(zn):
				continue
			var near: Dictionary = _from[zn][1]
			for r in 4:      # the eyes in this cube of three metres, then those in the cubes round it
				var some: Array = []
				for x in range(-r, r + 1):
					for y in range(-r, r + 1):
						for z in range(-r, r + 1):
							if maxi(absi(x), maxi(absi(y), absi(z))) == r and near.has(c + Vector3i(x, y, z)):
								some.append(c + Vector3i(x, y, z))
				for j in (0 if some.is_empty() else 7):
					var there: PackedVector3Array = near[some[rng.randi() % some.size()]]
					if _meets(q, at, zn, there[rng.randi() % there.size()], rng):
						return true
			var all: PackedVector3Array = _from[zn][0]
			for j in (0 if all.is_empty() else 16):
				if _meets(q, at, zn, all[rng.randi() % all.size()], rng):
					return true
		if stands.size() == 1 and turn == 1:
			break
	return false


## does an eye at e have a face of this thing before it? (doors stand open for the question)
func _meets(q: Dictionary, at: int, zn: String, e: Vector3, rng: RandomNumberGenerator) -> bool:
	var g: Dictionary = _g[q["id"]]
	var f: PackedVector3Array = g["f"]
	var js: PackedInt32Array = q["js"]
	var two: bool = (g["two"] as PackedByteArray)[q["run"]] == 1
	for k in 6:
		var j: int = (int(q["was"]) + int(q["one"]) * at + js[rng.randi() % js.size()]) * 3
		var u := rng.randf_range(0.05, 0.9)
		var v := rng.randf_range(0.05, 0.95 - u) if u < 0.9 else 0.05
		var p := f[j] + (f[j + 1] - f[j]) * u + (f[j + 2] - f[j]) * v
		var n := -(f[j + 1] - f[j]).cross(f[j + 2] - f[j]).normalized()
		var d := e - p
		if two and n.dot(d) < 0.0:
			n = -n
		if n.dot(d) < 0.03 * d.length():
			continue
		var from := p + n * 0.0015
		var far := (e - from).length()
		d = (e - from) / far
		for w in 4:
			var best := INF
			var who := -1
			var back := false
			for id: String in _sees[zn]:
				if _g[id]["tm"] == null:
					continue
				var hit: Dictionary = (_g[id]["tm"] as TriangleMesh).intersect_ray(from, d)
				if not hit.is_empty():
					var t := ((hit["position"] as Vector3) - from).dot(d)
					if t < best:
						best = t
						var i := int(hit["face_index"])
						var hf: PackedVector3Array = _g[id]["f"]
						who = (_g[id]["who"] as PackedInt32Array)[_run(id, i)]
						back = (hf[i * 3 + 1] - hf[i * 3]).cross(hf[i * 3 + 2] - hf[i * 3]).dot(d) < 0.0 and (_g[id]["two"] as PackedByteArray)[_run(id, i)] == 0
			if best > far - 0.02:
				return true
			if not names[who][2]:
				q["asked"] += 1
				q["sunk"] += int(back or best < 0.02)
				q["by"][who] = int((q["by"] as Dictionary).get(who, 0)) + 1
				break
			from += d * (best + 0.002)
			far -= best + 0.002
		return false
	return false


## what a lamp gives a face at p that looks along n (the engine's falling off with distance, and with the angle in a spot's cone)
static func gives(l: Dictionary, p: Vector3, n: Vector3) -> float:
	var v: Vector3 = (l["p"] as Vector3) - p
	var s := v.length()
	if s >= float(l["r"]) or s < 0.02:
		return 0.0
	var c := n.dot(v) / s
	if c <= 0.0:
		return 0.0
	var q := pow(s / float(l["r"]), 4.0)
	var k := float(l["e"]) * c * (1.0 - q) * (1.0 - q) * pow(s, -float(l["att"]))
	if l.has("ang"):
		var cone := cos(float(l["ang"]))
		var a := maxf(-(l["d"] as Vector3).dot(v) / s, cone)
		k *= 1.0 - pow(maxf(0.0001, (1.0 - a) / (1.0 - cone)), float(l["edge"]))
	return k


func _lit(i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([_salt, i, 0x11D3])
	var sums: Array = _lamps.map(func(_l: Dictionary) -> Array: return [0.0, 0.0, 0, 0.0, Vector3.ZERO, Vector3.ZERO])
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _eyes.size())):
		for q in _each:
			var y := rng.randf_range(-1.0, 1.0)
			var a := rng.randf() * TAU
			var s := sqrt(1.0 - y * y)
			var d := Vector3(cos(a) * s, y, sin(a) * s)
			var hit := _first(_eyes[e], d)
			if hit.is_empty():
				continue
			var f: PackedVector3Array = _g[hit[1]]["f"]
			var j: int = hit[2]
			var n := (f[j * 3 + 1] - f[j * 3]).cross(f[j * 3 + 2] - f[j * 3]).normalized()
			if n.dot(d) > 0.0:
				n = -n
			var p := _eyes[e] + d * float(hit[0])
			for m in _lamps.size():
				var l: Dictionary = _lamps[m]
				var k := gives(l, p, n)
				if k < DIM:
					continue
				var v: Vector3 = (l["p"] as Vector3) - p
				var there := _first(p + n * 0.02, v.normalized())
				var o: Array = sums[m]
				if there.is_empty() or float(there[0]) > v.length() - SHADE:
					o[0] += k
					continue
				if l.has("by") and (l["by"] as RefCounted).stops(p + n * 0.02, v):      # (its shadow knows of what stands there)
					continue
				o[1] += k
				o[2] += 1
				if k > float(o[3]):
					o[3] = k
					o[4] = p
					o[5] = _eyes[e]
	var out: Array = []
	for m in sums.size():
		if float(sums[m][0]) + float(sums[m][1]) > 0.0:
			out.append([m] + (sums[m] as Array))
	_lock.lock()
	_got[i] = out
	_lock.unlock()


## whether something that was added here stands between p and p + v
func stops(p: Vector3, v: Vector3) -> bool:
	var d := v.normalized()
	for id: String in _g:
		var tm: TriangleMesh = _g[id]["tm"]
		if tm == null:
			continue
		var hit := tm.intersect_ray(p, d)
		if not hit.is_empty() and ((hit["position"] as Vector3) - p).dot(d) < v.length() - 0.05:
			return true
	return false


func _ask(what: Callable, ids: Array, eyes: PackedVector3Array) -> Array:
	_ids = ids.filter(func(i: String) -> bool: return _g.has(i) and _g[i]["tm"] != null)
	_eyes = eyes
	if eyes.is_empty() or _ids.is_empty():
		return []
	var many := (eyes.size() + CHUNK - 1) / CHUNK
	_got = []
	_got.resize(many)
	var t := WorkerThreadPool.add_group_task(what, many, -1, true, "look_audit")
	WorkerThreadPool.wait_for_group_task_completion(t)
	var out: Array = []
	for q: Variant in _got:
		if q != null:
			out.append_array(q)
	return out


func _down(i: int) -> void:
	var out: Array = []
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _eyes.size())):
		var p := _eyes[e]
		for o: Vector3 in [Vector3.ZERO, Vector3(0.2, 0, 0), Vector3(-0.2, 0, 0), Vector3(0, 0, 0.2), Vector3(0, 0, -0.2)]:
			var hit := _first(p + o + Vector3(0, _hi, 0), Vector3.DOWN)
			if hit.is_empty() or hit[0] > _hi - _lo:
				continue
			var run := _run(hit[1], hit[2])
			var nm: int = (_g[hit[1]]["who"] as PackedInt32Array)[run]
			if not names[nm][2]:
				out.append({"what": "through", "p": p + o + Vector3(0, _hi - float(hit[0]), 0), "eye": p, "d": Vector3.DOWN, "who": nm, "wide": 0.0})
				break
	_lock.lock()
	_got[i] = out
	_lock.unlock()


## nine ways over the half circle before it, at fourteen heights: each a little aside of the one below and over the one beside. Where none of them meets
## anything it looks again, every two degrees and every six centimetres: a rod as thick as a finger is something one sees
func _felt(i: int) -> void:
	var out: Array = []
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _eyes.size())):
		var best := 3.0 + _least
		for j in 126:
			var a := float(j % 9)
			var h := float(j / 9)
			var way := _ways[e].rotated(Vector3.UP, deg_to_rad(-90.0 + 20.0 * a + 20.0 * h / 14.0))
			best = _near(_eyes[e] + Vector3(0, _hi * (h + 0.3 + a / 9.0) / 15.0, 0), way, best)
			if best < _lo:
				break
		if best >= _lo:
			for j in 91 * 29:
				best = _near(_eyes[e] + Vector3(0, _hi * (float(j / 91) + 0.5) / 29.0, 0), _ways[e].rotated(Vector3.UP, deg_to_rad(-90.0 + 2.0 * (j % 91))), best)
				if best < _lo:
					break
		if best >= _lo:
			out.append({"what": "held", "p": _eyes[e], "eye": _eyes[e], "d": _ways[e], "who": -1, "wide": best - _least})
	_lock.lock()
	_got[i] = out
	_lock.unlock()


func _over(i: int) -> void:
	var out: Array = []
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _eyes.size())):
		for h: float in [0.5, 0.95, 1.45]:
			var p := _eyes[e] + Vector3(0, h, 0)
			var v := _to[e] - _eyes[e]
			var long := v.length()
			var hit := _first(p, v / long)
			if hit.is_empty() or float(hit[0]) > long:
				continue
			var run := _run(hit[1], hit[2])
			var nm: int = (_g[hit[1]]["who"] as PackedInt32Array)[run]
			if not names[nm][2] and (_g[hit[1]]["two"] as PackedByteArray)[run] != 1:
				out.append({"what": "across", "p": p + v / long * float(hit[0]), "eye": _eyes[e], "d": v / long, "who": nm, "wide": 0.0})
				break
	_lock.lock()
	_got[i] = out
	_lock.unlock()


## how far it is to the first drawn thing, glass and all: `far` where there is none nearer
func _near(from: Vector3, d: Vector3, far: float) -> float:
	for id: String in _ids:
		for k: String in ["tm", "gl"]:
			if _g[id][k] != null:
				var hit: Dictionary = (_g[id][k] as TriangleMesh).intersect_ray(from, d)
				if not hit.is_empty():
					far = minf(far, ((hit["position"] as Vector3) - from).dot(d))
	return far


## the first face on the way: [how far, in which place, its index], or []
func _first(from: Vector3, d: Vector3) -> Array:
	var best := INF
	var out: Array = []
	for id: String in _ids:
		var hit: Dictionary = (_g[id]["tm"] as TriangleMesh).intersect_ray(from, d)
		if not hit.is_empty():
			var t := ((hit["position"] as Vector3) - from).dot(d)
			if t < best:
				best = t
				out = [t, id, int(hit["face_index"])]
	return out


## which surface of which piece a face belongs to
func _run(id: String, face: int) -> int:
	return (_g[id]["end"] as PackedInt32Array).bsearch(face, false)


## without the backs that are the fronts of their own twins: a cloth drawn as two skins in one place, of which a ray meets whichever it likes
func _one_skinned(list: Array) -> Array:
	var by := {}      # [place, run] -> {cell: [normals of the faces whose middles lie there]}
	for q: Dictionary in list:
		if q["what"] == "back":
			var k := [q["id"], _run(q["id"], q["face"])]
			if not by.has(k):
				by[k] = {}
			var c := _middle(q["id"], q["face"])
			for x in range(-1, 2):
				for y in range(-1, 2):
					for z in range(-1, 2):
						by[k][c + Vector3i(x, y, z)] = null
	for k: Array in by:
		var f: PackedVector3Array = _g[k[0]]["f"]
		var end: PackedInt32Array = _g[k[0]]["end"]
		var cells: Dictionary = by[k]
		for i in range(0 if k[1] == 0 else end[k[1] - 1], end[k[1]]):
			var c := _middle(k[0], i)
			if cells.has(c):
				if cells[c] == null:
					cells[c] = PackedVector3Array()
				cells[c].append((f[i * 3 + 1] - f[i * 3]).cross(f[i * 3 + 2] - f[i * 3]).normalized())
	var asked := {}
	return list.filter(func(q: Dictionary) -> bool:
		if q["what"] != "back":
			return true
		var me := [q["id"], q["face"]]
		if not asked.has(me):
			asked[me] = _twin(q)
		if asked[me]:
			return false
		var f: PackedVector3Array = _g[q["id"]]["f"]
		var i: int = q["face"]
		var n := (f[i * 3 + 1] - f[i * 3]).cross(f[i * 3 + 2] - f[i * 3]).normalized()
		var cells: Dictionary = by[[q["id"], _run(q["id"], i)]]
		var c := _middle(q["id"], i)
		for x in range(-1, 2):
			for y in range(-1, 2):
				for z in range(-1, 2):
					var there: Variant = cells.get(c + Vector3i(x, y, z))
					if there != null:
						for v: Vector3 in there:
							if v.dot(n) < -0.95:
								return false
		return true)


## is there a face of the same thing in the same place that looks this way? (Two skins cut along different diagonals have no middles in common, and
## a statue's stone and its dark lining are two materials on one triangle)
func _twin(q: Dictionary) -> bool:
	var f: PackedVector3Array = _g[q["id"]]["f"]
	var end: PackedInt32Array = _g[q["id"]]["end"]
	var who: PackedInt32Array = _g[q["id"]]["who"]
	var i: int = q["face"]
	var me := _run(q["id"], i)
	var p: Vector3 = q["p"]
	var n := (f[i * 3 + 1] - f[i * 3]).cross(f[i * 3 + 2] - f[i * 3]).normalized()
	for run in end.size():
		if run == me or names[who[run]][0] == names[who[me]][0]:
			if _lies(f, 0 if run == 0 else end[run - 1], end[run], p, n):
				return true
	return false


static func _lies(f: PackedVector3Array, from: int, to: int, p: Vector3, n: Vector3) -> bool:
	for j in range(from, to):
		var a := f[j * 3]
		if absf((a - p).dot(n)) > 0.004:
			continue
		var u := f[j * 3 + 1] - a
		var v := f[j * 3 + 2] - a
		var m := u.cross(v)
		if m.dot(n) > -0.95 * m.length() or m.is_zero_approx():
			continue
		var w := p - a
		var l := m.length_squared()
		var s := w.cross(v).dot(m) / l
		var t := u.cross(w).dot(m) / l
		if s > -0.01 and t > -0.01 and s + t < 1.01:
			return true
	return false


func _middle(id: String, i: int) -> Vector3i:
	var f: PackedVector3Array = _g[id]["f"]
	return Vector3i(((f[i * 3] + f[i * 3 + 1] + f[i * 3 + 2]) * 16.6667).round())      # (cells of two centimetres)


func _task(i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([_salt, i, 0x5A17])
	var out: Array = []
	for e in range(i * CHUNK, mini((i + 1) * CHUNK, _eyes.size())):
		var p := _eyes[e]
		var asked := false
		for q in _each:
			var y := rng.randf_range(-1.0, 1.0)
			var a := rng.randf() * TAU
			var s := sqrt(1.0 - y * y)
			var d := Vector3(cos(a) * s, y, sin(a) * s)
			var r := _see(p, d)
			if r.is_empty():
				continue
			if r[0] > 0:
				if names[r[2]][2] and (r[1] as Vector3).distance_to(p) < DOOR:
					continue
				if not asked:      # (backs to every side: one stands in the thing. That is said once, and nothing else is asked from there)
					asked = true
					var shut := 0
					for v: Vector3 in TEN:
						var o := _see(p, v.normalized())
						shut += int(not o.is_empty() and o[0] > 0 and not names[o[2]][2])
					if shut >= 7:
						out.append({"what": "inside", "p": r[1], "eye": p, "d": d, "who": r[2], "wide": 0.0})
						break
				if r[0] == 2:
					continue
			# (a ray may slip between two faces that share an edge. What is really there is there for its neighbours too)
			var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized() * 0.0012
			var up := side.cross(d)
			var same := 0
			for o: Vector3 in [side, -side, up, -up]:
				same += int(not _see(p, (d + o).normalized()).is_empty())
			if same < 2:
				continue
			if r[0] == 1:
				out.append({"what": "back", "p": r[1], "eye": p, "d": d, "who": r[2], "wide": 0.0, "id": r[3], "face": r[4]})
			else:
				var rim := _rim(p, d)
				if not rim.is_empty():
					out.append({"what": "nothing", "p": rim[0], "eye": p, "d": d, "who": rim[1], "wide": rim[2]})
	_lock.lock()
	_got[i] = out
	_lock.unlock()


## [] when what this ray meets first is as it should be; [1, where, who, in which place, its index]: a back; [2, ...]: one right before the nose;
## [0]: nothing at all
func _see(p: Vector3, d: Vector3) -> Array:
	var from := p
	var first: Array = []      # the back that was met
	for k in 5:
		var hit := _first(from, d)
		if hit.is_empty():
			if not first.is_empty():
				return first
			if not _holes:
				return []
			for id: String in _ids:
				if _g[id]["gl"] != null and not (_g[id]["gl"] as TriangleMesh).intersect_ray(p, d).is_empty():
					return []
			return [0]
		var best: float = hit[0]
		var bf: int = hit[2]
		if not first.is_empty() and (from - (first[1] as Vector3)).length() + best > HAND:
			return first
		var g: Dictionary = _g[hit[1]]
		var run := _run(hit[1], bf)
		if (g["two"] as PackedByteArray)[run] == 1:
			return []
		var f: PackedVector3Array = g["f"]
		var a := f[bf * 3]
		if (f[bf * 3 + 1] - a).cross(f[bf * 3 + 2] - a).dot(d) >= 0.0:      # (clockwise from in front: the outward normal is the other way round)
			return []
		if first.is_empty():
			first = [2 if best < NOSE else 1, from + d * best, (g["who"] as PackedInt32Array)[run], hit[1], bf]
		from += d * (best + 0.0015)
	return first


## what stands nearest round a direction in which there is nothing: [where, who, how wide the hole is about this ray]
func _rim(p: Vector3, d: Vector3) -> Array:
	var side := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var up := side.cross(d)
	for w: float in RIM:
		var best := INF
		var got: Array = []
		for i in 12:
			var a := TAU * i / 12.0
			var v := (d + (side * cos(a) + up * sin(a)) * tan(w)).normalized()
			for id: String in _ids:
				var hit: Dictionary = (_g[id]["tm"] as TriangleMesh).intersect_ray(p, v)
				if hit.is_empty():
					continue
				var t := ((hit["position"] as Vector3) - p).dot(v)
				if t < best:
					best = t
					var g: Dictionary = _g[id]
					got = [hit["position"], (g["who"] as PackedInt32Array)[_run(id, int(hit["face_index"]))], w]
		if not got.is_empty():
			return got
	return []


## finds by the thing alone: {what, who, n (how often), at: [where, and from where, the first few that lie apart]}, the most met first
func things(list: Array, few := 6, apart := 2.0) -> Array:
	var by := {}
	for q: Dictionary in list:
		var nm: Array = names[q["who"]]
		var k := [q["what"], nm[0], nm[1]]
		if not by.has(k):
			by[k] = {"what": q["what"], "who": q["who"], "n": 0, "at": []}
		var o: Dictionary = by[k]
		o["n"] += 1
		if (o["at"] as Array).size() < few and (o["at"] as Array).all(func(e: Array) -> bool: return (e[0] as Vector3).distance_to(q["p"]) > apart):
			o["at"].append([q["p"], q["eye"]])
	var out: Array = by.values()
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["n"]) > int(y["n"]))
	return out


## the finds that belong together: {what, who, p, n (rays), eyes (places it is seen from), near (the closest, in metres), eye, d, wide}, most seen first
func gathered(list: Array, cell := 1.0) -> Array:
	var by := {}
	for q: Dictionary in list:
		var nm: Array = names[q["who"]]
		var k := [q["what"], nm[0], nm[1], Vector3i(((q["p"] as Vector3) / cell).round())]
		var t: float = (q["p"] as Vector3).distance_to(q["eye"])
		if not by.has(k):
			by[k] = {"what": q["what"], "who": q["who"], "p": q["p"], "n": 0, "at": {}, "near": INF, "eye": q["eye"], "d": q["d"], "wide": 0.0}
		var o: Dictionary = by[k]
		o["n"] += 1
		o["at"][Vector3i(q["eye"])] = true
		o["wide"] = maxf(o["wide"], q["wide"])
		if t < float(o["near"]):
			o.merge({"near": t, "eye": q["eye"], "d": q["d"], "p": q["p"]}, true)
	var out: Array = by.values()
	for o: Dictionary in out:
		o["eyes"] = (o["at"] as Dictionary).size()
		o.erase("at")
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["n"]) > int(y["n"]))
	return out
