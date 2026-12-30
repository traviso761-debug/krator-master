extends SceneTree
## WHERE EACH THING IS that a hand can touch: finds the boxes sn_things.gd cuts its shapes with, and writes things.json. For every use of every zone:
## from its point, the piece of the building nearest to it, and what stands on that or touches it, as far as an arm goes; never a floor, a wall or
## anything else longer than a tall man. A use can help (z.use's options): "r" how far from its point (1.1 m), "max" how long a piece may be (2.6 m),
## "only": the nearest piece and nothing else, "seek": the point to look from, if that is not the use's own, "box": [x0, y0, z0, x1, y1, z1]
## outright ("boxes": several), "like": every part so called (or by one of several names) within r of the seek (or of the line from there to
## "along"; "top": only so many metres of it from above, the hand's rail of a fretted one), "plate": [x0, y, z0, x1, z1], a place on a floor, "view": a prospect; with none of the others it has no outline, and its
## diamond stands at the "mark". Run it after a room has been rebuilt; --part=things in tests/sanctum_walk_test.gd says when that is due.
##   python3 tools/harness.py lock --lane auto --stall 5 -- godot --headless --path godot --script res://sanctum/tools/outline_boxes.gd -- --no-gi [--of=gate,roof] [--dump=<dir>]
## Another building of the same zones and kit: --scene=res://<it>.tscn; its host sets Things.data, the file that is written. --whole=<metres>: where an
## arm's reach finds nothing, the one part, statue or piece of furniture that stands at the very place, though it be as long as that (a column, a boat).
const Things := preload("res://sanctum/sn_things.gd")
var host: Node = null
var n := 0
var only: PackedStringArray = []
var dump := ""
var scene := "res://sanctum.tscn"
var big_to := 0.0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--of="):
			only = a.get_slice("=", 1).split(",")
		elif a.begins_with("--dump="):
			dump = a.get_slice("=", 1)
		elif a.begins_with("--scene="):
			scene = a.get_slice("=", 1)
		elif a.begins_with("--whole="):
			big_to = float(a.get_slice("=", 1))
	Things.keep = true
	host = (load(scene) as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 4:
		return false
	var fresh := {}
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		if not only.is_empty() and not id in only:
			continue
		var t0 := Time.get_ticks_msec()
		var got := _zone(zones[id])
		fresh[id] = got
		print("== %s: %d things in %d ms" % [id, got.size(), Time.get_ticks_msec() - t0])
	var all := {}      # (read only now: another run may have written its own rooms meanwhile)
	if FileAccess.file_exists(Things.data):
		all = JSON.parse_string(FileAccess.get_file_as_string(Things.data))
	all.merge(fresh, true)
	var f := FileAccess.open(Things.data, FileAccess.WRITE)
	var ks := all.keys()
	ks.erase("-")
	ks.sort()
	f.store_string("{\n")
	for i in ks.size():
		f.store_string("\"%s\": {\n" % ks[i])
		var ids := (all[ks[i]] as Dictionary).keys()
		ids.sort()
		for j in ids.size():
			f.store_string("\t%s: %s%s\n" % [JSON.stringify(ids[j]), JSON.stringify(all[ks[i]][ids[j]]).replace(".0,", ",").replace(".0]", "]"), "," if j < ids.size() - 1 else ""])
		f.store_string("}%s\n" % ("," if i < ks.size() - 1 else ""))
	f.store_string("}\n")
	f.close()
	return true


class Piece:
	var b: AABB
	var tris: PackedInt32Array = []      # (into the zone's near triangles)
	var what := ""


func _zone(z: Node3D) -> Dictionary:
	var out := {}
	var k: RefCounted = z.get("kept")
	var uses: Array = (z.get("uses") as Array).filter(func(u: Dictionary) -> bool: return not u.has("shapes") and not u.has("stands"))      # (what can be taken or opened brings its own)
	# every triangle that lies near one of them, once
	var cells := {}
	for ui in uses.size():
		var u: Dictionary = uses[ui]
		var p: Vector3 = u.get("seek", u["p"])
		var r := float(u.get("r", 1.1)) + float(u.get("max", 2.6))
		var lo := Vector3i((p - Vector3.ONE * r).floor())
		var hi := Vector3i((p + Vector3.ONE * r).floor())
		if u.has("box"):      # (for its picture on the contact sheet)
			var b := Things.box(u["box"]).grow(0.6)
			lo = Vector3i(b.position.floor())
			hi = Vector3i(b.end.floor())
		for x in range(lo.x, hi.x + 1):
			for y in range(lo.y, hi.y + 1):
				for w in range(lo.z, hi.z + 1):
					(cells.get_or_add(Vector3i(x, y, w), []) as Array).append(ui)
	var near: Array = []
	for ui in uses.size():
		near.append([])
	var kits: Array = z.get("kept_all") if z.get("kept_all") is Array else [k]      # (a zone may be drawn with several: a storey of its own)
	var T: Array = []                      # PackedVector3Array of corners, three a triangle
	var V := PackedVector3Array()
	for kit: RefCounted in kits:
		var bufs: Dictionary = kit.get("bufs")
		for key: String in bufs:
			if Things._air(key):
				continue
			var v: PackedVector3Array = bufs[key].v
			var ix: PackedInt32Array = bufs[key].i
			for j in range(0, ix.size(), 3):
				var l: Variant = cells.get(Vector3i(v[ix[j]].floor()))
				if l == null:
					continue
				for ui: int in l:
					(near[ui] as Array).append(V.size())
				V.append(v[ix[j]])
				V.append(v[ix[j + 1]])
				V.append(v[ix[j + 2]])
	T.append(V)
	var own: Array = []                    # the things that are things already
	for kit: RefCounted in kits:
		var parts: Dictionary = kit.get("parts")
		var puts: Dictionary = kit.get("puts")
		for nm: String in puts:
			var pb := Things.part_box(parts[nm])
			for t: Transform3D in puts[nm]:
				own.append([t * pb, "part " + nm, t, parts[nm]])
	var pieces := {}                        # (a piece of the catalogue is a mesh a stuff, and one thing to whoever looks for it)
	for s: Array in Things.standing(z):
		var o: Array = [s[0], str(s[2])]
		if s[1] is Array:
			var at := "%s %s" % [s[2], ((s[1] as Array)[1] as Transform3D).origin.snappedf(0.001)]
			if pieces.has(at):
				pieces[at][0] = (pieces[at][0] as AABB).merge(s[0])
				continue
			pieces[at] = o
		own.append(o)
	for ui in uses.size():
		var u: Dictionary = uses[ui]
		var id := Things.id_of(u)
		if u.get("bare", false):      # (a floor, a wall, the light: marked where it is, and that is all)
			print("   %s: left bare" % id)
			continue
		if u.get("view", false) and not ["box", "boxes", "like", "plate", "seek"].any(func(s: String) -> bool: return u.has(s)):
			print("   %s: a view; %s" % [id, _about({"p": u.get("toward", u["p"])}, own, 7)])
			continue
		var res := _one(u, V, near[ui], own)
		if (res[0] as Array).is_empty():
			print("   -- %s: NOTHING; %s" % [id, _about(u, own)])
			continue
		out[id] = res[0]
		print("   %s: %s" % [id, res[1]])
		if not Things.more(z, id).is_valid() and not _something(res[0], V, near[ui], own):      # (a box that was given by hand, and beside the thing)
			print("   -- %s: NOTHING IN IT %s; %s" % [id, str(res[0]).left(150), _about({"p": Things.box((res[0] as Array)[0]).get_center()}, own, 7)])
		if dump != "":
			_dump(z, id, u, V, near[ui], own, res[0])
	return out


## is there a triangle, a part or anything else in one of these boxes (sn_things.gd cut() and shapes(), in short)
static func _something(boxes: Array, V: PackedVector3Array, near: Array, own: Array) -> bool:
	for q: Array in boxes:
		if q.size() > 6:
			return true
		var b := Things.box(q)
		for t: int in near:
			if b.has_point(V[t]) and b.has_point(V[t + 1]) and b.has_point(V[t + 2]):
				return true
		for o: Array in own:
			if b.encloses(o[0]):
				return true
			if o.size() > 3 and (o[0] as AABB).has_point(b.get_center()):
				var c := Things.Cut.new()
				Things._cut_part(o[3], o[2], b, c)
				if not c.v.is_empty():
					return true
	return false


## (what stands nearest, by name, for writing the hint)
static func _about(u: Dictionary, own: Array, how_many := 4) -> String:
	var p: Vector3 = u.get("seek", u["p"])
	var l := own.map(func(o: Array) -> Array: return [_far(o[0], p), o])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return "; ".join(l.slice(0, how_many).map(func(a: Array) -> String:
		var b: AABB = a[1][0]
		return "%s %.1f m off, %.1f x %.1f x %.1f at %.2f,%.2f,%.2f" % [a[1][1], a[0], b.size.x, b.size.y, b.size.z, b.get_center().x, b.get_center().y, b.get_center().z]))


static func _nums(b: AABB) -> Array:
	return [_r3(b.position.x, false), _r3(b.position.y, false), _r3(b.position.z, false), _r3(b.end.x, true), _r3(b.end.y, true), _r3(b.end.z, true)]


static func _r3(v: float, up: bool) -> float:
	return (ceilf(v * 1000.0) if up else floorf(v * 1000.0)) / 1000.0


static func _far(b: AABB, p: Vector3) -> float:
	return p.distance_to(p.clamp(b.position, b.end))


func _one(u: Dictionary, V: PackedVector3Array, near: Array, own: Array) -> Array:
	var p: Vector3 = u.get("seek", u["p"])
	if u.has("box"):
		var q: Array = u["box"]
		return [[q], "as told, %.2f x %.2f x %.2f" % [q[3] - q[0], q[4] - q[1], q[5] - q[2]]]
	if u.has("boxes"):
		return [u["boxes"], "as told, %d boxes" % (u["boxes"] as Array).size()]
	if u.has("plate"):
		var q: Array = u["plate"]
		return [[[q[0], q[1], q[2], q[3], q[1], q[4], 1]], "a place on the floor"]
	var r := float(u.get("r", 1.1))
	var most := float(u.get("max", 2.6))
	if u.has("like"):
		var names: Array = u["like"] if u["like"] is Array else [u["like"]]
		var to: Vector3 = u.get("along", p)
		var ls: Array = []
		for o: Array in own:
			var c := (o[0] as AABB).get_center()
			if names.any(func(nm: String) -> bool: return str(o[1]).contains(nm)) and Geometry3D.get_closest_point_to_segment(c, p, to).distance_to(c) < r:
				var b: AABB = o[0]
				if u.has("top"):
					b.position.y = b.end.y - float(u["top"])
					b.size.y = float(u["top"])
				ls.append(_nums(b))
		return [ls, "%d of %s" % [ls.size(), u["like"]]]
	# pieces: triangles that share a corner
	var at := {}
	var up: Array = []
	var find := func(i: int) -> int:
		while int(up[i]) != i:
			up[i] = up[int(up[i])]
			i = up[i]
		return i
	for t: int in near:
		var ids: Array = []
		for j in 3:
			var c := V[t + j].snappedf(0.001)
			if not at.has(c):
				at[c] = up.size()
				up.append(up.size())
			ids.append(at[c])
		var a: int = find.call(ids[0])
		for j in [1, 2]:
			var b: int = find.call(ids[j])
			if a != b:
				up[b] = a
	var by := {}
	for t: int in near:
		var a: int = find.call(at[V[t].snappedf(0.001)])
		var pc: Piece = by.get(a)
		if pc == null:
			pc = Piece.new()
			pc.b = AABB(V[t], Vector3.ZERO)
			by[a] = pc
		for j in 3:
			pc.b = pc.b.expand(V[t + j])
		pc.tris.append(t)
	var ps: Array = by.values()
	for o: Array in own:
		if _far(o[0], p) < r + most:
			var pc := Piece.new()
			pc.b = o[0]
			pc.what = o[1]
			ps.append(pc)
	var fits := func(pc: Piece) -> bool:
		var s := pc.b.size
		return maxf(s.x, s.z) <= most and s.y <= maxf(most, 3.0) and not (s.y < 0.02 and maxf(s.x, s.z) > 0.45 and not u.get("flat", false))
	var good: Array = ps.filter(fits)
	var seed: Piece = null
	var sd := INF
	for pc: Piece in good:
		var d := _far(pc.b, p) + 0.02 * pc.b.get_center().distance_to(p) - 0.04 * minf(pc.b.size.length(), 1.0)
		if d < sd:
			sd = d
			seed = pc
	if seed == null or sd > r + 0.6:
		var big: Piece = null
		for pc: Piece in ps:
			var s := pc.b.size
			if pc.what == "" or pc.what.begins_with("Plants") or maxf(s.x, maxf(s.y, s.z)) > big_to or s[s.min_axis_index()] < 0.03 and s.y < 0.5 or _far(pc.b, p) > 0.7:
				continue
			if big == null or _far(pc.b, p) + 0.02 * s.length() < _far(big.b, p) + 0.02 * big.b.size.length():
				big = pc
		if big != null:
			return [[_nums(big.b)], "%.2f x %.2f x %.2f, whole: %s" % [big.b.size.x, big.b.size.y, big.b.size.z, big.what]]
		return [[], ""]
	var got: Array = [seed]
	if not u.get("only", false):
		var i := 0
		while i < got.size():
			var a: Piece = got[i]
			i += 1
			for pc: Piece in good:
				if got.has(pc) or not a.b.grow(0.012).intersects(pc.b):
					continue
				var c := pc.b.get_center()
				if Vector2(c.x - p.x, c.z - p.z).length() < r and absf(c.y - p.y) < r + 0.6:
					got.append(pc)
			if got.size() > 400:
				break
	# one box round all of it, if nothing else lies wholly in that; else a box a piece, those that lie in others left out
	var whole: AABB = got[0].b
	for pc: Piece in got:
		whole = whole.merge(pc.b)
	var alone := true
	for pc: Piece in ps:
		if not got.has(pc) and whole.grow(0.002).encloses(pc.b):
			alone = false
			break
	var bs: Array = []
	if alone:
		bs = [whole]
	else:
		var sorted := got.duplicate()
		sorted.sort_custom(func(a: Piece, b: Piece) -> bool: return a.b.get_volume() > b.b.get_volume())
		for pc: Piece in sorted:
			if not bs.any(func(b: AABB) -> bool: return b.grow(0.002).encloses(pc.b)):
				bs.append(pc.b)
		if bs.size() > 40 and big_to > 0.0:      # (a hundred small things in a frame: the frame, and whatever else is in it)
			bs = [whole]
	var tris := 0
	var names := {}
	for pc: Piece in got:
		tris += pc.tris.size()
		if pc.what != "":
			names[pc.what] = int(names.get(pc.what, 0)) + 1
	var arr: Array = bs.map(_nums)
	return [arr, "%.2f x %.2f x %.2f at %.2f,%.2f,%.2f; %d boxes, %d pieces, %d triangles %s" % [whole.size.x, whole.size.y, whole.size.z, whole.get_center().x, whole.get_center().y, whole.get_center().z,
		bs.size(), got.size(), tris, " ".join(names.keys().slice(0, 6)) if not names.is_empty() else ""]]


## for the contact sheet (tools/outline_sheet.py): the triangles round a thing, and which of them are its own
func _dump(z: Node3D, id: String, u: Dictionary, V: PackedVector3Array, near: Array, own: Array, boxes: Array) -> void:
	DirAccess.make_dir_recursive_absolute(dump)
	var f := FileAccess.open("%s/%s__%s.bin" % [dump, z.get("id"), id.validate_filename().replace(" ", "_").replace("/", "_")], FileAccess.WRITE)
	var bs: Array = boxes.map(func(q: Array) -> AABB: return Things.box(q))
	var p: Vector3 = u["p"]
	f.store_float(p.x)
	f.store_float(p.y)
	f.store_float(p.z)
	for t: int in near:
		var mine := 0.0
		for b: AABB in bs:
			if b.has_point(V[t]) and b.has_point(V[t + 1]) and b.has_point(V[t + 2]):
				mine = 1.0
				break
		f.store_float(mine)
		for j in 3:
			f.store_float(V[t + j].x)
			f.store_float(V[t + j].y)
			f.store_float(V[t + j].z)
	for o: Array in own:
		var b: AABB = o[0]
		for q: AABB in bs:      # (what is cut out of a part)
			if o.size() > 3 and b.has_point(q.get_center()) and not q.encloses(b):
				for key: String in (o[3].get("bufs") as Dictionary):
					var pv: PackedVector3Array = (o[3].get("bufs") as Dictionary)[key].v
					var ix: PackedInt32Array = (o[3].get("bufs") as Dictionary)[key].i
					for j in range(0, ix.size(), 3):
						var c: Array = [0, 1, 2].map(func(e: int) -> Vector3: return (o[2] as Transform3D) * pv[ix[j + e]])
						if not q.grow(0.7).has_point(c[0]) or Things._air(key):
							continue
						f.store_float(1.0 if q.has_point(c[0]) and q.has_point(c[1]) and q.has_point(c[2]) else 0.0)
						for e: Vector3 in c:
							f.store_float(e.x)
							f.store_float(e.y)
							f.store_float(e.z)
		if _far(b, bs[0].get_center()) < 3.0 or _far(b, p) < 3.0:
			var mine := 2.0
			for q: AABB in bs:
				if q.encloses(b):
					mine = 3.0
			f.store_float(mine)
			f.store_float(b.position.x)
			f.store_float(b.position.y)
			f.store_float(b.position.z)
			f.store_float(b.end.x)
			f.store_float(b.end.y)
			f.store_float(b.end.z)
			for j in 3:
				f.store_float(0.0)
	f.close()
