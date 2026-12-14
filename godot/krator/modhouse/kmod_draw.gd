class_name KModDraw
extends RefCounted
## THE MODULAR HOUSES, DRAWN NATIVELY (core/modhouse/PROPOSALS.md P7). A kit's modular house (KMODHOUSE record: a frame cut
## into slots, a part a slot) comes as a DRAW-LIST PACK (core/modhouse/70-modhouse-drawlist.js; tools/modhouse/
## export_drawlists.js writes res://data/modhouse/<kit>.json): the kit's own drawer, run once on a recording frame, kept as
## primitives in the house's frame (origin at the lot centre on the ground, +z the front, metres); its hollow walls as RUNS
## (a wall from a to b with its openings by slot); its rooms as kits/interiors planned them; and every edit its rules allow
## (a slot's part, a storey's windows, a style) as a delta. So any edited house draws here with no GDScript twin of any kit.
##
##   var packs := KModDraw.load_kit("yuni")                 # {kit, houses: [pack...]}, cached
##   var P: Dictionary = KModDraw.house(packs, "yu_mod_rich#3")
##   var r := KModDraw.apply(P, [{"slot": "F.1.0", "part": "balcony"}, {"style": "wall", "value": "white"}])
##   var node := KModDraw.new().draw(parent, P, edits)       # meshes by look, a StaticBody3D, lamps; meta "stale", "slots"
##
## apply() is the twin of the JS DL.apply (the same edits refused, the same primitives in the same order: kmod_draw_test.gd
## checks it against res://data/modhouse/<kit>.expect.json). The geometry: every primitive through KBuild (godot/krator/
## kbuild.gd: wound and checked, volumetric collision); a mesh a look (material family + colour), StandardMaterial3D unless
## opts.mats maps a family to a Material (the library's triplanar PBR), tinted by the colour.
## Doors: a closed leaf, no collision (the leaf swings in the page; a walker passes here). Windows: thin glass, no collision.

const DIR := "res://data/modhouse/"
const KB := preload("res://krator/kbuild.gd")
static var _cache := {}


## ---------------------------------------------------------------- loading
static func load_kit(kit: String) -> Dictionary:
	if _cache.has(kit):
		return _cache[kit]
	var text := ""
	if FileAccess.file_exists(DIR + kit + ".json.gz"):
		# a captured kit's pack (tools/modhouse/kit_capture.js): gzipped JSON, its shapes in d["lib"]
		var raw := FileAccess.get_file_as_bytes(DIR + kit + ".json.gz")
		text = raw.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8()
	else:
		var f := FileAccess.open(DIR + kit + ".json", FileAccess.READ)
		if f == null:
			push_error("KModDraw: no pack " + DIR + kit + ".json (node tools/modhouse/export_drawlists.js --kit " + kit + ")")
			return {}
		text = f.get_as_text()
	var d: Variant = JSON.parse_string(text)
	if not d is Dictionary:
		push_error("KModDraw: " + kit + ".json does not parse")
		return {}
	var by := {}
	for P: Dictionary in d["houses"]:
		by[String(P["id"])] = P
		P["lib"] = d.get("lib", {})   # the kit's shapes, shared by reference (a 'g' primitive names one)
	d["by_id"] = by
	_cache[kit] = d
	return d


static func house(packs: Dictionary, id: String) -> Dictionary:
	return (packs.get("by_id", {}) as Dictionary).get(id, {})


## the houses of one wealth (a builder's "pick a house" rerolls through these)
static func menu(packs: Dictionary, wealth: String) -> Array:
	var out: Array = []
	for P: Dictionary in packs.get("houses", []):
		if String(P["wealth"]) == wealth:
			out.append(String(P["id"]))
	return out


## ---------------------------------------------------------------- edits (the twin of DL.apply)
static func _ops_of(runs: Array, slot: String) -> Array:
	var out: Array = []
	for i in runs.size():
		for o: Dictionary in (runs[i] as Dictionary)["ops"]:
			if String(o["slot"]) == slot:
				var q := o.duplicate()
				q["run"] = i
				out.append(q)
	return out


## edits: [{slot, part} | {group, part} | {style, value}], in order. Returns {prims, runs, ix, slots, stale}.
static func apply(P: Dictionary, edits: Array) -> Dictionary:
	var runs: Array = (P["runs"] as Array).duplicate(true)
	var ix: Variant = P.get("ix")
	var groups: Dictionary = P.get("groups", {})
	var clash := {}
	for c: String in P.get("clash", []):
		clash[c] = true
	var bad: Array = []
	var slots_now: Dictionary = (P["slots"] as Dictionary).duplicate()
	var order: Array = []          # chosen ids in the order chosen (JS Map order: a re-chosen id moves to the end)
	var chosen := {}               # id -> {A, part, slots}
	var clashes := func(id: String, part: String) -> bool:
		for k: String in order:
			var a := id + "=" + part
			var b := k + "=" + String((chosen[k] as Dictionary)["part"])
			if clash.has(a + " " + b) or clash.has(b + " " + a):
				return true
		return false
	var drop := func(id: String) -> void:
		if chosen.has(id):
			chosen.erase(id)
			order.erase(id)
	var other_ix := func(id: String) -> bool:
		for k: String in order:
			if k != id and ((chosen[k] as Dictionary)["A"] as Dictionary).has("ix"):
				return true
		return false
	for e: Dictionary in edits:
		if e.has("slot") or e.has("group"):
			var id := String(e["group"]) if e.has("group") else String(e["slot"])
			if e.has("group") and not groups.has(id):
				bad.append(e)
				continue
			var sl: Array = groups[id] if groups.has(id) else [id]
			var in_group := false
			if e.has("slot"):
				for k: String in order:
					var v: Dictionary = chosen[k]
					if k != id and (v["slots"] as Array).size() > 1 and (v["slots"] as Array).has(id):
						in_group = true
			if in_group:
				bad.append(e)
				continue
			var part := String(e["part"])
			var same := true
			for x: String in sl:
				if String((P["slots"] as Dictionary).get(x, "")) != part:
					same = false
			var A: Variant = null
			if same:
				var ops: Array = []
				for x: String in sl:
					ops.append_array(_ops_of(P["runs"], x))
				A = {"del": [], "add": [], "ops": ops}
			elif (P["alts"] as Dictionary).has(id) and ((P["alts"] as Dictionary)[id] as Dictionary).has(part):
				A = ((P["alts"] as Dictionary)[id] as Dictionary)[part]
			if A == null:
				bad.append(e)
				continue
			drop.call(id)
			if e.has("group"):
				for x: String in sl:
					drop.call(x)
			if not same and clashes.call(id, part):
				bad.append(e)
				continue
			if not same and (A as Dictionary).has("ix") and other_ix.call(id):
				bad.append(e)
				continue
			if same:
				continue
			chosen[id] = {"A": A, "part": part, "slots": sl}
			order.append(id)
		elif e.has("style"):
			var k := "style:" + String(e["style"])
			var val := String(e["value"])
			if val == str((P["style"] as Dictionary).get(String(e["style"]), "")):
				drop.call(k)
				continue
			var SA: Dictionary = (P.get("styleAlts", {}) as Dictionary).get(String(e["style"]), {})
			if not SA.has(val) or (SA[val] as Dictionary).get("whole", false):
				bad.append(e)
				continue
			var A2: Dictionary = SA[val]
			if A2.has("ix") and other_ix.call(k):
				bad.append(e)
				continue
			drop.call(k)
			if clashes.call(k, val):
				bad.append(e)
				continue
			chosen[k] = {"A": A2, "part": val, "slots": []}
			order.append(k)
	for k: String in order:
		for x: String in (chosen[k] as Dictionary)["slots"]:
			slots_now[x] = (chosen[k] as Dictionary)["part"]
	var del := {}
	var adds: Array = []
	var cmap := {}
	for k: String in order:
		var v: Dictionary = chosen[k]
		var A: Dictionary = v["A"]
		for i: Variant in A["del"]:
			del[int(i)] = true
		for p: Dictionary in A["add"]:
			adds.append(p.duplicate(true))
		if A.has("map"):
			for c: String in A["map"]:
				cmap[c] = A["map"][c]
		if A.has("ix"):
			ix = A["ix"]
		if A.has("runs"):
			runs = (A["runs"] as Array).duplicate(true)
		elif A.has("ops") and not k.begins_with("style:"):
			for R: Dictionary in runs:
				var keep: Array = []
				for o: Dictionary in R["ops"]:
					if not (v["slots"] as Array).has(String(o["slot"])):
						keep.append(o)
				R["ops"] = keep
			for o: Dictionary in A["ops"]:
				var q := o.duplicate()
				var ri := int(q["run"])
				q.erase("run")
				((runs[ri] as Dictionary)["ops"] as Array).append(q)
	var prims: Array = []
	var base: Array = P["prims"]
	for i in base.size():
		if not del.has(i):
			prims.append((base[i] as Dictionary).duplicate(true))
	prims.append_array(adds)
	if not cmap.is_empty():
		for p: Dictionary in prims:
			var key := _look(p.get("c", 0), String(p.get("m", "")))
			if cmap.has(key):
				p["c"] = cmap[key][0]
				p["m"] = cmap[key][1]
		for R: Dictionary in runs:
			var key2 := _look(R.get("c", 0), String(R.get("m", "")))
			if cmap.has(key2):
				R["c"] = cmap[key2][0]
				R["m"] = cmap[key2][1]
	for R: Dictionary in runs:
		(R["ops"] as Array).sort_custom(func(a, b): return float(a["u"]) < float(b["u"]))
	return {"prims": prims, "runs": runs, "ix": ix, "slots": slots_now, "stale": bad}


## a look's key as JS writes it: the colour as an integer, then the family
static func _look(c: Variant, m: String) -> String:
	return str(int(c)) + "|" + m


## the bill of goods after edits: the base's plus every chosen alternative's delta (kg by good)
static func bill(P: Dictionary, edits: Array) -> Dictionary:
	var out: Dictionary = ((P["bill"] as Dictionary)["kg"] as Dictionary).duplicate()
	var r := apply(P, edits)
	var stale := {}
	for e: Dictionary in r["stale"]:
		stale[JSON.stringify(e)] = true
	var last := {}
	for e: Dictionary in edits:
		if stale.has(JSON.stringify(e)):
			continue
		var id := "style:" + String(e["style"]) if e.has("style") else (String(e["group"]) if e.has("group") else String(e["slot"]))
		last[id] = e
	for id: String in last:
		var e: Dictionary = last[id]
		var A: Variant = null
		if e.has("style"):
			A = ((P.get("styleAlts", {}) as Dictionary).get(String(e["style"]), {}) as Dictionary).get(String(e["value"]))
		else:
			A = ((P["alts"] as Dictionary).get(id, {}) as Dictionary).get(String(e["part"]))
		if A is Dictionary and (A as Dictionary).has("bill"):
			for g: String in A["bill"]:
				out[g] = float(out.get(g, 0.0)) + float(A["bill"][g])
	return out


## ---------------------------------------------------------------- drawing
var mats := {}          # look key -> Material, built as needed
var lib := {}           # family -> Material (opts.mats): tinted by duplicating
var lib_shapes := {}    # a captured kit's shapes (the pack's lib), for 'g' primitives


static func _v3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _col(c: Variant) -> Color:
	var n := int(c)
	return Color8((n >> 16) & 255, (n >> 8) & 255, n & 255)


func _key(p: Dictionary) -> String:
	var m := String(p.get("m", "x"))
	var k := m + "_" + "%06x" % int(p.get("c", 0))
	if not mats.has(k):
		var mat: Material
		if lib.has(m) and lib[m] is BaseMaterial3D:
			mat = (lib[m] as BaseMaterial3D).duplicate()
			(mat as BaseMaterial3D).albedo_color = _col(p.get("c", 0))
		else:
			var s := StandardMaterial3D.new()
			s.albedo_color = _col(p.get("c", 0))
			s.roughness = 0.9
			if m == "glass":
				s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				s.albedo_color.a = 0.45
				s.roughness = 0.1
				s.metallic = 0.2
			elif m == "lamp":
				s.emission_enabled = true
				s.emission = _col(p.get("c", 0))
			elif m in ["iron", "rust", "metal"]:
				s.metallic = 0.7
				s.roughness = 0.5
			mat = s
		mats[k] = mat
	return k


## the rotation of a primitive's r: a yaw, or [rx, ry, rz] Euler YXZ (three.js and Godot agree on this order)
static func _basis(r: Variant) -> Basis:
	if r is Array:
		return Basis.from_euler(Vector3(float(r[0]), float(r[1]), float(r[2])), EULER_ORDER_YXZ)
	return Basis(Vector3.UP, float(r))


## local +y along a -> b with local x horizontal (the page's beamQuat)
static func _along(a: Vector3, b: Vector3) -> Basis:
	var Y := (b - a).normalized()
	var X := Vector3.UP.cross(Y)
	if X.length_squared() < 1e-8:
		X = Vector3.RIGHT
	X = X.normalized()
	var Z := X.cross(Y)
	return Basis(X, Y, Z)


func _prim(B: KB, p: Dictionary) -> void:
	var k := _key(p)
	var kind := String(p["k"])
	match kind:
		"box":
			var s := _v3(p["s"])
			B.push(Transform3D(_basis(p.get("r", 0.0)), _v3(p["p"])))
			B.box(k, Vector3(0, s.y * 0.5, 0), s, 0.0, s.x > 0.05 and s.y > 0.05 and s.z > 0.05)
			B.pop()
		"frus":
			var s := _v3(p["s"])
			var t: Array = p.get("t", [1, 1])
			B.push(Transform3D(_basis(p.get("r", 0.0)), _v3(p["p"])))
			B.frustum(k, 0.0, 0.0, 0.0, s.y, s.x, s.z, s.x * float(t[0]), s.z * float(t[1]), true, true, true)
			B.pop()
		"cyl", "cone":
			var s := _v3(p["s"])
			var b := _basis(p.get("r", 0.0)) * Basis.from_scale(Vector3(1.0, 1.0, s.z / maxf(s.x, 1e-4)))
			B.push(Transform3D(b, _v3(p["p"])))
			B.cone(k, 0.0, 0.0, 0.0, s.y, s.x, s.x if kind == "cyl" else 0.0, 10, true, kind == "cyl")
			B.pop()
		"dome", "ball":
			var s := _v3(p["s"])
			B.push(Transform3D(_basis(p.get("r", 0.0)) * Basis.from_scale(s), _v3(p["p"])))
			_sphere(B, k, kind == "dome")
			B.pop()
		"beam", "rod":
			var a := _v3(p["a"])
			var b2 := _v3(p["b"])
			var L := a.distance_to(b2)
			B.push(Transform3D(_along(a, b2), a))
			if kind == "beam":
				B.box(k, Vector3(0, L * 0.5, 0), Vector3(float(p["w"]), L, float(p["d"])), 0.0, true)
			else:
				B.cone(k, 0.0, 0.0, 0.0, L, float(p["r"]), float(p["r"]), 5, false, false, false)
			B.pop()
		"pane":
			var n: Array = p["n"]
			B.push(Transform3D(Basis(Vector3.UP, atan2(float(n[0]), float(n[1]))), _v3(p["p"])))
			B.box(k, Vector3.ZERO, Vector3(float(p["w"]), float(p["h"]), 0.02), 0.0, false)
			B.pop()
		"door":
			var n: Array = p["n"]
			var w := float(p["w"])
			var t := 0.04 if String(p.get("m", "")) == "cloth" else 0.1
			B.push(Transform3D(Basis(Vector3.UP, atan2(float(n[0]), float(n[1]))), _v3(p["p"])))
			if int(p.get("leaves", 1)) == 2:
				for sd: float in [-1.0, 1.0]:
					B.box(k, Vector3(sd * w * 0.25, float(p["h"]) * 0.5, 0.04), Vector3(w * 0.5 - 0.02, float(p["h"]), t), 0.0, false)
			else:
				B.box(k, Vector3(0, float(p["h"]) * 0.5, 0.04), Vector3(w, float(p["h"]), t), 0.0, false)
			B.pop()
		"disc":
			var n: Array = p["n"]
			var at := _v3(p["p"])
			var dir := Vector3(float(n[0]), 0.0, float(n[1]))
			B.push(Transform3D(_along(at, at + dir), at))
			B.cone(k, 0.0, 0.0, 0.0, float(p["t"]), float(p["r"]), float(p["r"]), 12, true, true, false)
			B.pop()
		"arch":
			_arch(B, k, p)
		"quad", "tri":
			var v: Array = []
			for q: Array in p["v"]:
				v.append(_v3(q))
			var nn := ((v[1] as Vector3) - (v[0] as Vector3)).cross((v[2] as Vector3) - (v[0] as Vector3)).normalized()
			B.poly(k, v, nn)
			var rv := v.duplicate()
			rv.reverse()
			B.poly(k, rv, -nn)
		"g":
			_shape(B, k, p)
		"light":
			B.box(k, _v3(p["p"]) + Vector3(0, -0.12, 0), Vector3(0.2, 0.24, 0.2), 0.0, false)
		_:
			push_warning("KModDraw: unknown primitive " + kind)


## a 3x4 matrix by rows (the pack's M) as a Transform3D
static func m12(M: Array) -> Transform3D:
	return Transform3D(Basis(Vector3(float(M[0]), float(M[4]), float(M[8])), Vector3(float(M[1]), float(M[5]), float(M[9])),
		Vector3(float(M[2]), float(M[6]), float(M[10]))), Vector3(float(M[3]), float(M[7]), float(M[11])))


## a captured kit's shape: the library geometry (normalised to a unit box) through its matrix, normals through the inverse
## transpose; a solid one (it has volume) collides as the convex hull of its corners, a sheet does not
func _shape(B: KB, k: String, p: Dictionary) -> void:
	var L: Dictionary = (lib_shapes as Dictionary).get(String(p["g"]), {})
	if L.is_empty():
		push_warning("KModDraw: no shape " + String(p["g"]))
		return
	var t := m12(p["M"])
	var nb := t.basis.inverse().transposed()
	B.push(t)
	var v: Array = L["v"]
	var n: Array = L["n"]
	var I: Array = L["i"]
	var fix := t.basis.inverse() * nb
	for q in range(0, I.size() - 2, 3):
		var ia := int(I[q]) * 3
		var ib := int(I[q + 1]) * 3
		var ic := int(I[q + 2]) * 3
		var a := Vector3(float(v[ia]), float(v[ia + 1]), float(v[ia + 2]))
		var b := Vector3(float(v[ib]), float(v[ib + 1]), float(v[ib + 2]))
		var c := Vector3(float(v[ic]), float(v[ic + 1]), float(v[ic + 2]))
		# KBuild turns normals by the frame's basis; hand it the shape's own normal pre-corrected for a scale that is not even
		var na := fix * (Vector3(float(n[ia]), float(n[ia + 1]), float(n[ia + 2])))
		var nbv := fix * (Vector3(float(n[ib]), float(n[ib + 1]), float(n[ib + 2])))
		var nc := fix * (Vector3(float(n[ic]), float(n[ic + 1]), float(n[ic + 2])))
		B.tri(k, a, b, c, (na + nbv + nc), Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, na, nbv, nc)
	B.pop()
	# collision, the points baked through the shape's matrix (a collision shape must not take a scale that is not even): a small
	# solid as its convex hull, a bigger one (a merged wall or roof of a kit that draws without instances) as its triangles
	if float(L.get("vol", 0.0)) <= 0.05 or k.get_slice("_", 0) in ["glass", "lamp", "cloth", "leafy"]:
		return
	if v.size() <= 3 * 64:
		var cs := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for q in range(0, v.size(), 3):
			pts.append(t * Vector3(float(v[q]), float(v[q + 1]), float(v[q + 2])))
		cs.points = pts
		B.add_shape(cs, Transform3D.IDENTITY)
	elif I.size() <= 3 * 6000:
		var cc := ConcavePolygonShape3D.new()
		var faces := PackedVector3Array()
		for q in range(I.size()):
			var iv := int(I[q]) * 3
			faces.append(t * Vector3(float(v[iv]), float(v[iv + 1]), float(v[iv + 2])))
		cc.set_faces(faces)
		cc.backface_collision = true
		B.add_shape(cc, Transform3D.IDENTITY)


## a sphere of radius 1 about the origin (a hemisphere above y 0 for a dome), 12 x 6
func _sphere(B: KB, k: String, half: bool) -> void:
	var nu := 12
	var nv := 6 if half else 10
	var v0 := 0.0 if half else -PI * 0.5
	var pt := func(i: int, j: int) -> Vector3:
		var th := TAU * float(i) / float(nu)
		var ph := v0 + (PI * 0.5 - v0) * float(j) / float(nv)
		return Vector3(cos(ph) * cos(th), sin(ph), cos(ph) * sin(th))
	for j in nv:
		for i in nu:
			var a: Vector3 = pt.call(i, j)
			var b: Vector3 = pt.call(i + 1, j)
			var c: Vector3 = pt.call(i + 1, j + 1)
			var d: Vector3 = pt.call(i, j + 1)
			var n := (a + b + c + d).normalized()
			B.tri(k, a, b, c, n, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, a, b, c)
			if j < nv - 1 or half == false:
				B.tri(k, a, c, d, n, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, a, c, d)
	if half:
		var cs := ConvexPolygonShape3D.new()
		var pts := PackedVector3Array()
		for i in nu:
			pts.append(B.xf() * (pt.call(i, 0) as Vector3))
		pts.append(B.xf() * Vector3.UP)
		cs.points = pts
		B.shapes.append([cs, Transform3D.IDENTITY])


## the page's ARCHBAND: a parabolic band in the plane facing ry, from the springing at y0, opening ow x oh, band t, depth dep
func _arch(B: KB, k: String, p: Dictionary) -> void:
	var ex := float(p.get("ex", 2.0))
	var ow := float(p["ow"])
	var oh := float(p["oh"])
	var t := float(p["t"])
	var dep := float(p.get("dep", 0.0))
	var at := _v3(p["p"])
	var pt := func(s: float, w: float, h: float) -> Vector2:
		var q := 2.0 * s - 1.0
		return Vector2(w * 0.5 * q, h * (1.0 - pow(absf(q), ex)))
	B.push(Transform3D(Basis(Vector3.UP, float(p.get("ry", 0.0))), at))
	var N := 16
	for i in N:
		var s0 := 0.5 - 0.5 * cos(PI * float(i) / float(N))
		var s1 := 0.5 - 0.5 * cos(PI * float(i + 1) / float(N))
		var a: Vector2 = pt.call(s0, ow, oh)
		var b: Vector2 = pt.call(s1, ow, oh)
		var c: Vector2 = pt.call(s1, ow + 2.0 * t, oh + t)
		var d: Vector2 = pt.call(s0, ow + 2.0 * t, oh + t)
		B.poly(k, [Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(c.x, c.y, 0), Vector3(d.x, d.y, 0)], Vector3.BACK)
		if dep > 0.0:
			var dn := Vector3(d.x + c.x, (d.y + c.y) * 0.0 + 1.0, 0).normalized()
			B.poly(k, [Vector3(d.x, d.y, 0), Vector3(c.x, c.y, 0), Vector3(c.x, c.y, -dep), Vector3(d.x, d.y, -dep)], dn)
	B.pop()


## a run's wall split round its openings: the cut DL.wallBoxes makes (slivers under 6 cm dropped), each piece a box
static func run_boxes(R: Dictionary) -> Array:
	var a := Vector2(float(R["a"][0]), float(R["a"][1]))
	var b := Vector2(float(R["b"][0]), float(R["b"][1]))
	var L := a.distance_to(b)
	var out: Array = []
	if L < 1e-6:
		return out
	var u := (b - a) / L
	var ry := atan2(-u.y, u.x)
	var y := float(R["y"])
	var h := float(R["h"])
	var t := float(R["t"])
	var seg := func(u0: float, u1: float, ya: float, yb: float) -> void:
		if u1 - u0 < 0.06 or yb - ya < 0.06:
			return
		var um := (u0 + u1) * 0.5
		out.append({"k": "box", "p": [a.x + u.x * um, y + ya, a.y + u.y * um], "s": [u1 - u0, yb - ya, t], "r": ry, "c": R["c"], "m": R["m"]})
	var ops: Array = (R["ops"] as Array).duplicate()
	ops.sort_custom(func(p, q): return float(p["u"]) < float(q["u"]))
	var at := 0.0
	for o: Dictionary in ops:
		var s := maxf(0.0, float(o["u"]) - float(o["w"]) * 0.5)
		var e := minf(L, float(o["u"]) + float(o["w"]) * 0.5)
		seg.call(at, s, 0.0, h)
		seg.call(s, e, 0.0, float(o["y0"]))
		seg.call(s, e, float(o["y1"]), h)
		at = maxf(at, e)
	seg.call(at, L, 0.0, h)
	return out


static func _cut(p: Dictionary, cut: float) -> Dictionary:
	if cut == INF:
		return p
	if p.has("M"):   # a captured kit's shape (a unit box through M): dropped when its foot is at or above the cut, never cut
		var M: Array = p["M"]
		return {} if float(M[7]) - 0.5 * (absf(float(M[4])) + absf(float(M[5])) + absf(float(M[6]))) >= cut else p
	if not p.has("p"):
		return p
	var y0 := float(p["p"][1])
	if y0 >= cut:
		return {}
	if String(p.get("k", "")) == "box" and y0 + float(p["s"][1]) > cut:
		var q := p.duplicate(true)
		q["s"][1] = cut - y0
		return q if cut - y0 > 0.02 else {}
	return p


## draw a pack, edited: a Node3D at the origin (place it on the lot); opts: {mats: {family: Material}, interior: true,
## lights: true}. Meta: "stale" (the refused edits), "slots" (the slots as drawn), "house" (the pack's id), "stats" (KBuild's)
func draw(parent: Node3D, P: Dictionary, edits: Array = [], opts := {}) -> Node3D:
	lib = opts.get("mats", {})
	lib_shapes = P.get("lib", {})
	var r := apply(P, edits)
	var B := KB.new()
	# opts.cut_y: a storey cutaway (the furniture placer): nothing whose foot is at or above it is drawn, and a box that
	# rises through it is cut off there
	var cut := float(opts.get("cut_y", INF))
	var all: Array = (r["prims"] as Array).duplicate()
	for R: Dictionary in r["runs"]:
		all.append_array(run_boxes(R))
	if opts.get("interior", true) and r["ix"] is Dictionary:
		all.append_array((r["ix"] as Dictionary).get("prims", []))
	for p: Dictionary in all:
		var q := _cut(p, cut)
		if not q.is_empty():
			_prim(B, q)
	var node := B.commit(parent, mats, String(P["id"]).replace("#", "_"))
	if opts.get("lights", true):
		for p: Dictionary in r["prims"]:
			if String(p["k"]) == "light":
				var L := OmniLight3D.new()
				L.position = _v3(p["p"])
				L.omni_range = float(p.get("rad", 8.0))
				L.light_energy = float(p.get("amp", 1.0)) * 0.6
				L.light_color = _col(p.get("c", 0xffd59a))
				node.add_child(L)
	node.set_meta("stale", r["stale"])
	node.set_meta("slots", r["slots"])
	node.set_meta("house", P["id"])
	node.set_meta("stats", B.stats.duplicate())
	return node


## ---------------------------------------------------------------- picking (a builder's "which slot did I click")
## every slot that has alternatives, as an AABB in the house's frame: its openings in the walls, and the primitives it owns
static func slot_boxes(P: Dictionary, edits: Array = []) -> Dictionary:
	var r := apply(P, edits)
	var out := {}
	for R: Dictionary in r["runs"]:
		var a := Vector2(float(R["a"][0]), float(R["a"][1]))
		var b := Vector2(float(R["b"][0]), float(R["b"][1]))
		var u := (b - a).normalized()
		var n := Vector2(-u.y, u.x)
		for o: Dictionary in R["ops"]:
			var c := a + u * float(o["u"])
			var hw := float(o["w"]) * 0.5
			var p0 := c - u * hw - n * 0.4
			var p1 := c + u * hw + n * 0.4
			var bx := AABB(Vector3(minf(p0.x, p1.x), float(R["y"]) + float(o["y0"]), minf(p0.y, p1.y)),
				Vector3(absf(p1.x - p0.x), float(o["y1"]) - float(o["y0"]), absf(p1.y - p0.y)))
			var s := String(o["slot"])
			out[s] = (out[s] as AABB).merge(bx) if out.has(s) else bx
	var base: Array = P["prims"]
	for s: String in (P.get("own", {}) as Dictionary):
		for i: Variant in P["own"][s]:
			var p: Dictionary = base[int(i)]
			if p.has("M"):   # a captured shape: the unit box through its matrix
				var gb := m12(p["M"]) * AABB(Vector3(-0.5, -0.5, -0.5), Vector3.ONE)
				out[s] = (out[s] as AABB).merge(gb) if out.has(s) else gb
				continue
			var at: Vector3 = _v3(p["p"]) if p.has("p") else _v3(p["a"])
			var bx := AABB(at - Vector3(0.3, 0.0, 0.3), Vector3(0.6, 0.6, 0.6))
			if p.has("s"):
				var sz := _v3(p["s"])
				var hw := maxf(sz.x, sz.z) * 0.5
				bx = AABB(at - Vector3(hw, 0.0, hw), Vector3(hw * 2.0, sz.y, hw * 2.0))
			out[s] = (out[s] as AABB).merge(bx) if out.has(s) else bx
	return out


## the slot a ray (in the house's frame) meets first, or ""
static func pick(P: Dictionary, edits: Array, from: Vector3, dir: Vector3) -> String:
	var best := ""
	var bd := INF
	var boxes := slot_boxes(P, edits)
	for s: String in boxes:
		var hit: Variant = (boxes[s] as AABB).intersects_ray(from, dir)
		if hit is Vector3:
			var d := from.distance_to(hit)
			if d < bd and ((P["alts"] as Dictionary).has(s)):
				bd = d
				best = s
	return best
