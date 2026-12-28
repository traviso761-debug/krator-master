extends RefCounted
## KDelveSite: draws one core/delve site record (KDELVE, `godot/data/delve/*.json`, format 'krator-delve') in Godot.
## The record decides; this draws it (CLAUDE.md: a builder draws a record, it does not decide where things go).
##
## What it draws, from the record alone:
##   - every inside cell a room: floor, four walls with a real opening cut for each link that reaches it, roof intact or
##     fallen (a third of the roofs, by a hash of the site and the cell; a cell under rock, `buried`, keeps its roof), the
##     light strips the cell's `light` names (and a lamp where they still burn);
##   - a covered passage between two rooms whose facing walls do not meet, its floor sloping when they stand at different
##     heights (the Nest's decks), so every inside link can be walked;
##   - every opening as its kind (door, blast-door, pressure-door, shutter, grille, gate, hatch, ladder, breach, cage): a
##     frame and a leaf, bars or rubble, never a void (owner, 2026-12-10);
##   - outside cells by kind (yard paving, platform decks, cuts, a mast's ladder, a gate's fence);
##   - each hazard's tell on the floor in its colour (the outline of its shape) and an emitter post;
##   - each guardian as its Mechs-kit walker (KratorVehiclesLoader, collection "mechs", `an_*`), with the record's dress
##     drawn on it (foam-drone, hull-crawler, track-crawler, crane);
##   - each find as crates sized by their mass (the edge goes as the cube root of kg / 300).
## Cells deeper than 1 m under grade are drawn at grade (as the HTML guarded ruins did): a sunk level is owed.
## A site's own set pieces (silos, tanks, pens, the carrier, the tower, the rail) come from `specials`
## (`kdelve_world_specials.gd`), which may also take a cell off the generic drawer (`skip_cells`).

const KBuild := preload("res://krator/kbuild.gd")

## frame width and height of each opening kind (metres), the cut in the wall it stands in
const OPEN := {
	"door": Vector2(1.3, 2.3), "pressure-door": Vector2(2.1, 2.5), "blast-door": Vector2(4.2, 3.8),
	"shutter": Vector2(3.0, 3.1), "grille": Vector2(2.0, 2.3), "gate": Vector2(3.0, 2.3), "hatch": Vector2(1.2, 1.9),
	"ladder": Vector2(1.2, 2.2), "breach": Vector2(2.6, 2.8), "cage": Vector2(2.8, 3.2), "stair": Vector2(1.8, 2.4),
	"ramp": Vector2(3.0, 3.0),
}
const LIGHT := {"day": 0.0, "dark": 0.0, "dim": 0.35, "strips": 1.0, "glow": 1.4}
const WALL_T := 0.5

var site: Dictionary = {}
var origin := Vector3.ZERO
var cells := {}            # id -> cell record
var rooms := {}            # id -> {"x","z","w","d","y0","H","fell","top"}
var tops := {}             # outside cell id -> height of what stands there
var openings: Array = []   # every opening drawn: {"link", "cell", "kind", "state", "p": Vector3, "n": Vector2, "w", "h"}
var passages: Array = []   # every passage drawn: {"a", "b", "pts": Array[Vector3], "w"}
var guardians: Array = []  # {"id", "key", "node": Node3D, "ok": bool}
var finds: Array = []      # {"id", "kg", "crates": int, "pos": Vector3}
var hazards: Array = []    # {"id", "pos": Vector3, "colour": Color}
var dress: Array = []      # {"id", "node": Node3D, "record"}: the rooms' furniture and fittings
var skip_cells := {}       # cell id -> true: the specials draw it
var buried := false        # every room keeps its roof (under rock)
var wall_key := "wall"
var stats := {"rooms": 0, "fallen": 0, "openings": 0, "passages": 0, "guardians": 0, "guardians_missing": 0, "finds": 0, "crates": 0, "tells": 0, "lamps": 0}

var B: KBuild = null
var root: Node3D = null
var _tell_mats := {}


func _init(p_site: Dictionary, p_origin: Vector3) -> void:
	site = p_site
	origin = p_origin
	for c_v: Variant in (site.get("cells", []) as Array):
		var c: Dictionary = c_v
		cells[str(c["id"])] = c


static func hash01(s: String, salt: int) -> float:
	var h := hash(s + "#" + str(salt))
	return float(absi(h) % 100003) / 100003.0


func cell_at(c: Dictionary) -> Vector3:
	var a: Array = c["at"]
	var y := float(a[1])
	if y < -1.0:
		y = 0.0
	return origin + Vector3(float(a[0]), y, float(a[2]))


func cell_size(c: Dictionary) -> Vector3:
	var s: Array = c["size"]
	return Vector3(float(s[0]), float(s[1]), float(s[2]))


func is_room(c: Dictionary) -> bool:
	return bool(c.get("inside", false))


## the point on cell A's edge that faces cell B and the normal there (toward B), local to the site (x, z); the point is held
## 1.6 m in from the corners (the HTML builder's grFace)
func face(A: Dictionary, Bc: Dictionary) -> Dictionary:
	var a: Array = A["at"]
	var b: Array = Bc["at"]
	var w := float((A["size"] as Array)[0])
	var dp := float((A["size"] as Array)[2])
	var dx := float(b[0]) - float(a[0])
	var dz := float(b[2]) - float(a[2])
	if absf(dx) < 0.001 and absf(dz) < 0.001:
		dx = 1.0
	var m := 1.6 + 0.0
	if absf(dx) * dp >= absf(dz) * w:
		var s := signf(dx)
		var zc := clampf(float(b[2]), float(a[2]) - dp * 0.5 + m, float(a[2]) + dp * 0.5 - m)
		return {"p": Vector2(float(a[0]) + s * w * 0.5, zc), "n": Vector2(s, 0.0)}
	var s2 := signf(dz)
	var xc := clampf(float(b[0]), float(a[0]) - w * 0.5 + m, float(a[0]) + w * 0.5 - m)
	return {"p": Vector2(xc, float(a[2]) + s2 * dp * 0.5), "n": Vector2(0.0, s2)}


func open_size(kind: String) -> Vector2:
	return OPEN.get(kind, Vector2(1.4, 2.3))


# ------------------------------------------------------------------------------------------------ the drawing

func build(parent: Node3D, mats: Dictionary, loader: RefCounted, specials: RefCounted) -> Node3D:
	B = KBuild.new()
	root = Node3D.new()
	root.name = "Site_" + str(site.get("id", "site"))
	root.position = Vector3.ZERO
	parent.add_child(root)
	if specials != null:
		specials.call("prepare", self)
	_plan_rooms()
	_plan_openings()
	for id: String in rooms.keys():
		_draw_room(id)
	_draw_passages()
	for o_v: Variant in openings:
		_draw_opening(o_v)
	_draw_outside()
	_draw_hazards()
	_draw_finds()
	if specials != null:
		specials.call("draw", self, mats)
	for k: String in _tell_mats.keys():
		mats[k] = _tell_mats[k]
	B.commit(root, mats, "Build")
	_place_dress()
	_place_guardians(loader, mats)
	return root


func _plan_rooms() -> void:
	for id: String in cells.keys():
		var c: Dictionary = cells[id]
		if not is_room(c) or skip_cells.has(id):
			continue
		var p := cell_at(c)
		var s := cell_size(c)
		var H := maxf(3.0, s.y)
		var kept := buried or bool(c.get("kept", false))
		var fell := not kept and float(site.get("danger", 0.5)) > 0.0 and hash01(str(site["id"]) + ":" + id, 1) < 0.34
		rooms[id] = {"x": p.x, "z": p.z, "w": s.x, "d": s.z, "y0": p.y, "H": H, "fell": fell, "top": p.y + (0.7 if fell else H + 0.5)}
		stats["rooms"] = int(stats["rooms"]) + 1
		if fell:
			stats["fallen"] = int(stats["fallen"]) + 1


## every link's openings: on each room's wall facing the other cell; a passage where two rooms' openings do not meet
func _plan_openings() -> void:
	var li := 0
	for l_v: Variant in (site.get("links", []) as Array):
		var L: Dictionary = l_v
		li += 1
		var op: Variant = L.get("opening")
		var kind := str((op as Dictionary).get("kind", "door")) if op is Dictionary else str(op)
		var state := str((op as Dictionary).get("state", "shut")) if op is Dictionary else "shut"
		if kind == "open-air":
			continue
		var a := str(L["a"])
		var b := str(L["b"])
		var A: Dictionary = cells.get(a, {})
		var Bc: Dictionary = cells.get(b, {})
		if A.is_empty() or Bc.is_empty():
			continue
		var ra := rooms.has(a)
		var rb := rooms.has(b)
		var sz := open_size(kind)
		if ra:
			_add_opening(li, a, b, kind, state, sz)
		if rb:
			_add_opening(li, b, a, kind, state, sz)
		if ra and rb:
			var oa: Dictionary = openings[openings.size() - 2]
			var ob: Dictionary = openings[openings.size() - 1]
			var pa: Vector3 = oa["p"] + Vector3((oa["n"] as Vector2).x, 0.0, (oa["n"] as Vector2).y) * (WALL_T * 0.5)
			var pb: Vector3 = ob["p"] + Vector3((ob["n"] as Vector2).x, 0.0, (ob["n"] as Vector2).y) * (WALL_T * 0.5)
			if pa.distance_to(pb) > 0.3:
				passages.append({"a": a, "b": b, "pts": _route(pa, oa["n"], pb, ob["n"]), "w": maxf(sz.x + 0.9, 2.4),
					"h": maxf(sz.y + 0.5, 3.0), "fell": bool(rooms[a]["fell"]) and bool(rooms[b]["fell"])})
		elif not ra and not rb:
			openings.append({"link": li, "cell": "", "a": a, "b": b, "kind": kind, "state": state, "outside": true, "w": sz.x, "h": sz.y})


func _add_opening(li: int, a: String, b: String, kind: String, state: String, sz: Vector2) -> void:
	var F := face(cells[a], cells[b])
	var R: Dictionary = rooms[a]
	var p2: Vector2 = F["p"]
	openings.append({"link": li, "cell": a, "other": b, "kind": kind, "state": state, "outside": false,
		"p": Vector3(origin.x + p2.x, float(R["y0"]), origin.z + p2.y), "n": F["n"], "w": sz.x, "h": minf(sz.y, float(R["H"]) - 0.4)})


## a passage's centre line from pa (leaving along na) to pb (arriving against nb): one leg, an L, or a dog-leg
func _route(pa: Vector3, na: Vector2, pb: Vector3, nb: Vector2) -> Array:
	var A := Vector2(pa.x, pa.z)
	var Bv := Vector2(pb.x, pb.z)
	var pts: Array = [pa]
	if absf(na.dot(nb)) < 0.01:
		# perpendicular: the corner where the two leaving lines cross
		var m := Vector2(Bv.x, A.y) if absf(na.x) > 0.5 else Vector2(A.x, Bv.y)
		if (m - A).dot(na) >= -0.01 and (m - Bv).dot(nb) >= -0.01:
			pts.append(Vector3(m.x, lerpf(pa.y, pb.y, 0.5), m.y))
		else:
			pts.append_array(_dogleg(A, na, Bv, pa.y, pb.y))
	elif na.dot(nb) < -0.5:
		var d := (Bv - A).dot(na)
		var off := (Bv - A) - na * d
		if off.length() > 0.05:
			pts.append_array(_dogleg(A, na, Bv, pa.y, pb.y))
	else:
		# both walls face the same way: out, across, back in
		var out := maxf(3.0, (Bv - A).dot(na) + 3.0)
		var a1 := A + na * out
		var b1 := a1 + (Bv - A) - na * (Bv - A).dot(na)
		pts.append(Vector3(a1.x, pa.y, a1.y))
		pts.append(Vector3(b1.x, pb.y, b1.y))
	pts.append(pb)
	return pts


func _dogleg(A: Vector2, na: Vector2, Bv: Vector2, ya: float, yb: float) -> Array:
	var d := maxf((Bv - A).dot(na) * 0.5, 1.5)
	var a1 := A + na * d
	var b1 := Bv - na * ((Bv - A).dot(na) - d)
	return [Vector3(a1.x, ya, a1.y), Vector3(b1.x, yb, b1.y)]


func _edge_openings(id: String) -> Dictionary:
	var R: Dictionary = rooms[id]
	var x0 := float(R["x"]) - float(R["w"]) * 0.5
	var z0 := float(R["z"]) - float(R["d"]) * 0.5
	var E := {"-z": [], "+z": [], "-x": [], "+x": []}
	for o_v: Variant in openings:
		var o: Dictionary = o_v
		if str(o.get("cell", "")) != id:
			continue
		var n: Vector2 = o["n"]
		var p: Vector3 = o["p"]
		var w := float(o["w"])
		var e := ("+x" if n.x > 0.0 else "-x") if absf(n.x) > 0.5 else ("+z" if n.y > 0.0 else "-z")
		var u := (p.z - z0) if e.ends_with("x") else (p.x - x0)
		(E[e] as Array).append([u + WALL_T * 0.5 - w * 0.5, u + WALL_T * 0.5 + w * 0.5, 0.0, float(o["h"])])
	return E


func _draw_room(id: String) -> void:
	var R: Dictionary = rooms[id]
	var c: Dictionary = cells[id]
	var X := float(R["x"])
	var Z := float(R["z"])
	var w := float(R["w"])
	var dp := float(R["d"])
	var y0 := float(R["y0"])
	var H := float(R["H"])
	var fell := bool(R["fell"])
	var sid := str(site["id"]) + ":" + id
	var t := WALL_T
	# the floor (a deck aloft: thicker, a slab under it)
	B.box("floor", Vector3(X, y0 + 0.075, Z), Vector3(w + t, 0.15 if y0 < 0.5 else 0.6, dp + t))
	var E := _edge_openings(id)
	var x0 := X - w * 0.5
	var x1 := X + w * 0.5
	var z0 := Z - dp * 0.5
	var z1 := Z + dp * 0.5
	var edges := {"-z": [Vector2(x0 - t * 0.5, z0), Vector2(x1 + t * 0.5, z0)], "+z": [Vector2(x0 - t * 0.5, z1), Vector2(x1 + t * 0.5, z1)],
		"-x": [Vector2(x0, z0), Vector2(x0, z1)], "+x": [Vector2(x1, z0), Vector2(x1, z1)]}
	var ei := 0
	for e: String in edges.keys():
		ei += 1
		var a: Vector2 = edges[e][0]
		var b: Vector2 = edges[e][1]
		var ops: Array = E[e]
		if not fell:
			B.wall_openings(wall_key, a, b, y0, y0 + H, t, ops)
			continue
		# a fallen roof leaves the walls ragged: spans of different heights, each cut where an opening falls in it
		var L := a.distance_to(b)
		var n := maxi(2, int(L / 7.0))
		for i in range(n):
			var u0 := L * float(i) / float(n)
			var u1 := L * float(i + 1) / float(n)
			var top := H * (0.5 + 0.5 * hash01(sid, 10 + ei * 20 + i))
			var clipped: Array = []
			for o: Array in ops:
				var s0 := maxf(float(o[0]), u0)
				var s1 := minf(float(o[1]), u1)
				if s1 > s0 + 0.01:
					clipped.append([s0 - u0, s1 - u0, 0.0, minf(float(o[3]), top)])
			var dir := (b - a) / L
			B.wall_openings(wall_key, a + dir * u0, a + dir * u1, y0, y0 + top, t, clipped)
	# a plinth course round the foot (cut where the openings are) and, on a standing roof, a cornice and the roof's plant
	for e2: String in edges.keys():
		var a2: Vector2 = edges[e2][0]
		var b2: Vector2 = edges[e2][1]
		var nrm := Vector2(0, -1) if e2 == "-z" else (Vector2(0, 1) if e2 == "+z" else (Vector2(-1, 0) if e2 == "-x" else Vector2(1, 0)))
		var off := nrm * (t * 0.5 + 0.08)
		var cut: Array = []
		for o2: Array in (E[e2] as Array):
			cut.append([float(o2[0]) + 0.06, float(o2[1]) + 0.26, 0.0, 0.8])
		var ext := nrm.orthogonal().abs() * 0.16
		B.wall_openings("roof", a2 + off - ext, b2 + off + ext, y0, y0 + 0.7, 0.16, cut, false)
	if not fell:
		B.box("roof", Vector3(X, y0 + H + 0.25, Z), Vector3(w + t, 0.5, dp + t))
		B.box("roof", Vector3(X, y0 + H + 0.62, Z - dp * 0.5 - t * 0.5 + 0.12), Vector3(w + t + 0.3, 0.3, 0.3), 0.0, false)
		B.box("roof", Vector3(X, y0 + H + 0.62, Z + dp * 0.5 + t * 0.5 - 0.12), Vector3(w + t + 0.3, 0.3, 0.3), 0.0, false)
		B.box("roof", Vector3(X - w * 0.5 - t * 0.5 + 0.12, y0 + H + 0.62, Z), Vector3(0.3, 0.3, dp + t), 0.0, false)
		B.box("roof", Vector3(X + w * 0.5 + t * 0.5 - 0.12, y0 + H + 0.62, Z), Vector3(0.3, 0.3, dp + t), 0.0, false)
		var nplant := 1 + int(hash01(sid, 90) * 3.0)
		for q in range(nplant):
			var qx := X + (hash01(sid, 91 + q) - 0.5) * (w - 3.0)
			var qz := Z + (hash01(sid, 95 + q) - 0.5) * (dp - 3.0)
			var qs := 0.9 + hash01(sid, 99 + q) * 1.3
			B.box("steel", Vector3(qx, y0 + H + 0.5 + qs * 0.35, qz), Vector3(qs * 1.4, qs * 0.7, qs), 0.0, false)
			B.box("frame", Vector3(qx, y0 + H + 0.5 + qs * 0.72, qz), Vector3(qs * 0.6, 0.06, qs * 0.6), 0.0, false)
	else:
		# the roof lies inside in two slabs, one leaning on a wall, and rubble
		var yaw := (hash01(sid, 3) - 0.5) * 0.5
		B.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, 0.0), Vector3(X - w * 0.24, y0 + 0.3, Z)))
		B.box("roof", Vector3.ZERO, Vector3(w * 0.42, 0.3, dp * 0.6))
		B.pop()
		var lean := atan2(H * 0.55, w * 0.4)
		B.push(Transform3D(Basis(Vector3.FORWARD, lean), Vector3(X + w * 0.22, y0 + H * 0.28, Z + dp * 0.05)))
		B.box("roof", Vector3.ZERO, Vector3(w * 0.42, 0.3, dp * 0.55))
		B.pop()
		for i in range(5):
			var rx := X + (hash01(sid, 40 + i) - 0.5) * w * 0.7
			var rz := Z + (hash01(sid, 50 + i) - 0.5) * dp * 0.7
			var rs := 0.4 + hash01(sid, 60 + i) * 0.7
			B.box("rubble", Vector3(rx, y0 + rs * 0.4, rz), Vector3(rs * 1.3, rs * 0.8, rs), hash01(sid, 70 + i) * TAU, false)
	# the light strips along the long walls, lit or dead by the record's light
	var Lv := float(LIGHT.get(str(c.get("light", "dark")), 0.0))
	var sk := "strip_lit" if Lv >= 0.9 else ("strip_dim" if Lv > 0.0 else "strip_dead")
	var ly := y0 + minf(H - 0.5, 3.2)
	if w >= dp:
		B.box(sk, Vector3(X, ly, z0 + t * 0.5 + 0.08), Vector3(maxf(w - 1.2, 0.5), 0.12, 0.08), 0.0, false)
		B.box(sk, Vector3(X, ly, z1 - t * 0.5 - 0.08), Vector3(maxf(w - 1.2, 0.5), 0.12, 0.08), 0.0, false)
	else:
		B.box(sk, Vector3(x0 + t * 0.5 + 0.08, ly, Z), Vector3(0.08, 0.12, maxf(dp - 1.2, 0.5)), 0.0, false)
		B.box(sk, Vector3(x1 - t * 0.5 - 0.08, ly, Z), Vector3(0.08, 0.12, maxf(dp - 1.2, 0.5)), 0.0, false)
	# a roofed room is an interior: its ambient is the room's own, not the sky's (the sky's blue lit the floors from nowhere)
	if not fell:
		var probe := ReflectionProbe.new()
		probe.name = "Interior_" + id
		probe.interior = true
		probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
		probe.ambient_color = Color(0.32, 0.31, 0.29) if Lv <= 0.0 else Color(0.42, 0.44, 0.45)
		probe.ambient_color_energy = 0.55 if Lv <= 0.0 else 0.9
		probe.size = Vector3(w, H, dp)
		probe.position = Vector3(X, y0 + H * 0.5, Z)
		probe.max_distance = maxf(w, dp)
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		root.add_child(probe)
		stats["interiors"] = int(stats.get("interiors", 0)) + 1
	if Lv > 0.0 and not fell:
		var lamp := OmniLight3D.new()
		lamp.name = "Lamp_" + id
		lamp.light_color = Color(0.86, 0.95, 1.0)
		lamp.light_energy = 1.6 * Lv
		lamp.omni_range = maxf(w, dp) * 0.75
		lamp.shadow_enabled = false
		lamp.position = Vector3(X, y0 + H - 0.7, Z)
		root.add_child(lamp)
		stats["lamps"] = int(stats["lamps"]) + 1


func _draw_passages() -> void:
	for p_v: Variant in passages:
		var P: Dictionary = p_v
		var pts: Array = P["pts"]
		var w := float(P["w"])
		var h := float(P["h"])
		var t := WALL_T
		stats["passages"] = int(stats["passages"]) + 1
		# floor and roof leg by leg (sloping where the ends stand at different heights)
		for i in range(pts.size() - 1):
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var d := b - a
			var hz := Vector2(d.x, d.z)
			var L := hz.length()
			if L < 0.05:
				continue
			var yaw := atan2(-hz.y, hz.x)
			var pitch := atan2(d.y, L)
			var ext := w * 0.5 if (i > 0 or i < pts.size() - 2) else 0.0
			var len := sqrt(L * L + d.y * d.y) + (ext if i > 0 else 0.0) + (ext if i < pts.size() - 2 else 0.0)
			var mid := (a + b) * 0.5
			var shift := ((ext if i < pts.size() - 2 else 0.0) - (ext if i > 0 else 0.0)) * 0.5
			var dir := d.normalized()
			mid += dir * shift
			var bas := Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, -pitch)
			B.push(Transform3D(bas, mid))
			B.box("floor", Vector3(0.0, 0.075, 0.0), Vector3(len, 0.15, w + t))
			if not bool(P["fell"]):
				B.box("roof", Vector3(0.0, h + 0.2, 0.0), Vector3(len, 0.4, w + t))
			B.pop()
		# the side walls along the offset lines (mitred at the corners), each leg a sloped wall when the floor slopes
		for side: float in [-1.0, 1.0]:
			var off := _offset_line(pts, side * w * 0.5)
			for i in range(off.size() - 1):
				var a: Vector3 = off[i]
				var b: Vector3 = off[i + 1]
				_sloped_wall(Vector2(a.x, a.z), a.y, Vector2(b.x, b.z), b.y, h + (0.0 if not bool(P["fell"]) else -0.8), t)


func _offset_line(pts: Array, d: float) -> Array:
	var out: Array = []
	var n := pts.size()
	for i in range(n):
		var p: Vector3 = pts[i]
		var l1 := Vector2.ZERO
		var l2 := Vector2.ZERO
		if i > 0:
			var s: Vector3 = p - (pts[i - 1] as Vector3)
			l1 = Vector2(-s.z, s.x).normalized()
		if i < n - 1:
			var s2: Vector3 = (pts[i + 1] as Vector3) - p
			l2 = Vector2(-s2.z, s2.x).normalized()
		var m: Vector2
		if i == 0:
			m = l2
		elif i == n - 1:
			m = l1
		else:
			m = (l1 + l2) / maxf(1.0 + l1.dot(l2), 0.2)
		out.append(Vector3(p.x + m.x * d, p.y, p.z + m.y * d))
	return out


func _sloped_wall(a: Vector2, ya: float, b: Vector2, yb: float, h: float, t: float) -> void:
	var L := a.distance_to(b)
	if L < 0.05:
		return
	if absf(yb - ya) < 0.05:
		B.wall(wall_key, a, b, ya, ya + h, t)
		return
	var yaw := atan2(-(b - a).y, (b - a).x)
	var pitch := atan2(yb - ya, L)
	var len := sqrt(L * L + (yb - ya) * (yb - ya))
	var mid := Vector3((a.x + b.x) * 0.5, (ya + yb) * 0.5, (a.y + b.y) * 0.5)
	B.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.FORWARD, -pitch), mid))
	B.box(wall_key, Vector3(0.0, h * 0.5, 0.0), Vector3(len, h, t))
	B.pop()


# ------------------------------------------------------------------------------------------------ the openings

func _draw_opening(o: Dictionary) -> void:
	if bool(o.get("outside", false)):
		_draw_outside_link(o)
		return
	stats["openings"] = int(stats["openings"]) + 1
	var n: Vector2 = o["n"]
	var P: Vector3 = o["p"]
	var kind := str(o["kind"])
	var state := str(o["state"])
	var w := float(o["w"])
	var h := float(o["h"])
	# the frame stands in the cut; the leaf in it (set back a little toward the room: inside the wall's thickness)
	var yaw := atan2(n.x, n.y)
	var bas := Basis(Vector3.UP, yaw)
	B.push(Transform3D(bas, P))
	# local: x along the wall, z out (toward the other cell), y up
	var fw := 0.22
	if kind != "breach":
		B.box("frame", Vector3(-w * 0.5 + fw * 0.5, h * 0.5, 0.0), Vector3(fw, h, WALL_T + 0.12))
		B.box("frame", Vector3(w * 0.5 - fw * 0.5, h * 0.5, 0.0), Vector3(fw, h, WALL_T + 0.12))
		B.box("frame", Vector3(0.0, h - fw * 0.5, 0.0), Vector3(w, fw, WALL_T + 0.12))
	var lw := w - 2.0 * fw
	var lh := h - fw
	match kind:
		"door":
			if state == "open":
				B.box("leaf", Vector3(-lw * 0.5 + 0.05, lh * 0.5, lw * 0.5), Vector3(0.08, lh, lw), 0.0, false)
			else:
				B.box("leaf", Vector3(0.0, lh * 0.5, 0.0), Vector3(lw, lh, 0.1))
		"blast-door":
			var up := lh - 0.4 if state == "open" else (lh * 0.45 if state == "cycling" else 0.0)
			B.box("leaf", Vector3(0.0, up + lh * 0.5, 0.0), Vector3(lw, lh, 0.5), 0.0, up < 1.9)
			if up > 0.0:
				B.box("strip_amber", Vector3(0.0, 0.04, WALL_T * 0.5 + 0.2), Vector3(lw, 0.06, 0.25), 0.0, false)
		"pressure-door":
			var up2 := lh * 0.4 if state == "cycling" else (lh - 0.2 if state == "open" else 0.0)
			B.box("leaf", Vector3(0.0, up2 + lh * 0.5, 0.0), Vector3(lw, lh, 0.28), 0.0, up2 < 1.9)
			B.cone("frame", 0.0, 0.25, up2 + lh * 0.5 - 0.06, up2 + lh * 0.5 + 0.06, 0.35, 0.35, 12, true, true, false)
		"shutter":
			var hh := lh * (0.7 if state == "cycling" else (0.1 if state == "open" else 1.0))
			var k := 0
			var y := lh - 0.22
			while k < 12 and lh - y <= hh:
				B.box("leaf", Vector3(0.0, y, 0.0), Vector3(lw, 0.4, 0.08), 0.0, false)
				y -= 0.44
				k += 1
			if state != "open":
				var bs := BoxShape3D.new()
				bs.size = Vector3(lw, hh, 0.1)
				B.add_shape(bs, Transform3D(Basis.IDENTITY, Vector3(0.0, lh - hh * 0.5, 0.0)))
		"grille", "gate":
			var nb := int(lw / 0.22)
			for i in range(nb + 1):
				B.box("frame", Vector3(-lw * 0.5 + float(i) * lw / float(nb), lh * 0.5, 0.0), Vector3(0.05, lh, 0.05), 0.0, false)
			B.box("frame", Vector3(0.0, 0.12, 0.0), Vector3(lw, 0.08, 0.08), 0.0, false)
			B.box("frame", Vector3(0.0, lh * 0.55, 0.0), Vector3(lw, 0.06, 0.06), 0.0, false)
			if state != "open":
				var gs := BoxShape3D.new()
				gs.size = Vector3(lw, lh, 0.1)
				B.add_shape(gs, Transform3D(Basis.IDENTITY, Vector3(0.0, lh * 0.5, 0.0)))
		"hatch":
			if state == "open":
				B.box("leaf", Vector3(-lw * 0.5 + 0.06, lh * 0.5, lw * 0.5), Vector3(0.1, lh, lw), 0.0, false)
			else:
				B.box("leaf", Vector3(0.0, lh * 0.5, 0.0), Vector3(lw, lh, 0.14))
		"ladder":
			_ladder(Vector3(lw * 0.5 + 0.5, 0.0, WALL_T * 0.5 + 0.25), 0.0, h + 0.8)
		"breach":
			for i in range(6):
				var rs := 0.35 + hash01(str(o["link"]) + str(site["id"]), i) * 0.5
				B.box("rubble", Vector3((float(i) - 2.5) * 0.55, rs * 0.3, (hash01(str(o["link"]), 20 + i) - 0.5) * 2.0), Vector3(rs, rs * 0.6, rs * 0.9), float(i), false)
		_:
			pass
	B.pop()


func _ladder(p: Vector3, yaw: float, h: float) -> void:
	B.push(Transform3D(Basis(Vector3.UP, yaw), p))
	for s: float in [-0.25, 0.25]:
		B.box("frame", Vector3(s, h * 0.5, 0.0), Vector3(0.06, h, 0.06), 0.0, false)
	var y := 0.3
	while y < h:
		B.box("frame", Vector3(0.0, y, 0.0), Vector3(0.5, 0.04, 0.04), 0.0, false)
		y += 0.3
	B.pop()
	stats["openings"] = int(stats["openings"])


## outside to outside: a ladder up the taller one, a gate with its fence, or the opening on the edge
func _draw_outside_link(o: Dictionary) -> void:
	var A: Dictionary = cells[o["a"]]
	var Bc: Dictionary = cells[o["b"]]
	var ta := float(tops.get(str(o["a"]), cell_at(A).y))
	var tb := float(tops.get(str(o["b"]), cell_at(Bc).y))
	var T := Bc if tb >= ta else A
	var other := A if T == Bc else Bc
	var top := maxf(ta, tb)
	var F := face(T, other)
	var p2: Vector2 = F["p"]
	var n: Vector2 = F["n"]
	var kind := str(o["kind"])
	stats["openings"] = int(stats["openings"]) + 1
	var base := minf(cell_at(T).y, cell_at(other).y)
	if kind == "ladder":
		if str(T.get("kind", "")) == "mast":
			var r := cell_size(T).x * 0.5
			var c := cell_at(T)
			var dd := (Vector2(cell_at(other).x, cell_at(other).z) - Vector2(c.x, c.z)).normalized()
			if dd.length() < 0.5:
				dd = Vector2(1, 0)
			_ladder(Vector3(c.x + dd.x * (r + 0.3), base, c.z + dd.y * (r + 0.3)), atan2(dd.x, dd.y), top - base)
		else:
			_ladder(Vector3(origin.x + p2.x + n.x * 0.3, base, origin.z + p2.y + n.y * 0.3), atan2(n.x, n.y), maxf(2.0, top - base + 1.0))
		return
	var P := Vector3(origin.x + p2.x, base, origin.z + p2.y)
	var yaw := atan2(n.x, n.y)
	if kind == "gate":
		var across := cell_size(T).z if absf(n.x) > 0.5 else cell_size(T).x
		B.push(Transform3D(Basis(Vector3.UP, yaw), P))
		B.box("frame", Vector3(-1.7, 1.25, 0.0), Vector3(0.25, 2.5, 0.25))
		B.box("frame", Vector3(1.7, 1.25, 0.0), Vector3(0.25, 2.5, 0.25))
		var gate_open := str(o["state"]) == "open"
		for i in range(13):
			var gx := -1.5 + float(i) * 0.25
			B.box("frame", Vector3(gx if not gate_open else -1.5, 1.1, 0.0 if not gate_open else gx + 1.5), Vector3(0.05, 2.0, 0.05), 0.0, false)
		var u := -across * 0.5
		while u <= across * 0.5:
			if absf(u) > 2.2:
				B.box("frame", Vector3(u, 1.0, 0.0), Vector3(0.14, 2.0, 0.14))
				B.box("frame", Vector3(u + 1.5, 1.6, 0.0), Vector3(3.0, 0.05, 0.05), 0.0, false)
				B.box("frame", Vector3(u + 1.5, 0.9, 0.0), Vector3(3.0, 0.05, 0.05), 0.0, false)
			u += 3.0
		B.pop()
		return
	# any other kind on an outside edge: a free-standing frame and leaf (a hatch in a deck, a shutter in a fence)
	var fake := {"n": n, "p": P, "kind": kind, "state": o["state"], "w": o["w"], "h": o["h"], "link": o["link"], "outside": false}
	B.box(wall_key, P + Vector3(0.0, float(o["h"]) * 0.5 + 0.3, 0.0), Vector3(float(o["w"]) + 1.0 if absf(n.y) > 0.5 else WALL_T, float(o["h"]) + 0.6, WALL_T if absf(n.y) > 0.5 else float(o["w"]) + 1.0), 0.0, false)
	_draw_opening(fake)
	stats["openings"] = int(stats["openings"]) - 1


# ------------------------------------------------------------------------------------------------ outside cells

func _draw_outside() -> void:
	for id: String in cells.keys():
		var c: Dictionary = cells[id]
		if is_room(c) or skip_cells.has(id):
			continue
		var p := cell_at(c)
		var s := cell_size(c)
		var kind := str(c.get("kind", "yard"))
		var sid := str(site["id"]) + ":" + id
		match kind:
			"yard":
				B.box("paving", Vector3(p.x, p.y + 0.04, p.z), Vector3(s.x, 0.08, s.z), 0.0, false)
				for i in range(4):
					var rs := 0.4 + hash01(sid, i) * 0.8
					B.box("rubble", Vector3(p.x + (hash01(sid, 10 + i) - 0.5) * s.x * 0.8, p.y + rs * 0.3, p.z + (hash01(sid, 20 + i) - 0.5) * s.z * 0.8), Vector3(rs * 1.4, rs * 0.6, rs), float(i), false)
				tops[id] = p.y + 0.08
			"platform":
				var y := p.y
				if y > 0.5:
					B.box("floor", Vector3(p.x, y - 0.3, p.z), Vector3(s.x, 0.6, s.z))
					for e: int in range(4):
						var ex := s.x * 0.5 * (1.0 if e == 0 else (-1.0 if e == 1 else 0.0))
						var ez := s.z * 0.5 * (1.0 if e == 2 else (-1.0 if e == 3 else 0.0))
						var len := s.z if e < 2 else s.x
						B.box("frame", Vector3(p.x + ex, y + 0.55, p.z + ez), Vector3(0.08 if e < 2 else len, 0.08, len if e < 2 else 0.08), 0.0, false)
						B.box("frame", Vector3(p.x + ex, y + 1.05, p.z + ez), Vector3(0.08 if e < 2 else len, 0.08, len if e < 2 else 0.08))
				else:
					B.box("floor", Vector3(p.x, 0.25, p.z), Vector3(s.x, 0.5, s.z))
					y = 0.5
				tops[id] = y
			"cut":
				var along_x := s.x >= s.z
				var L := s.x if along_x else s.z
				var W := s.z if along_x else s.x
				for sd: float in [-1.0, 1.0]:
					var off := Vector3(0.0, 0.0, sd * (W * 0.5 + 0.3)) if along_x else Vector3(sd * (W * 0.5 + 0.3), 0.0, 0.0)
					B.box("concrete", p + off + Vector3(0.0, 1.2, 0.0), Vector3(L, 2.4, 0.6) if along_x else Vector3(0.6, 2.4, L))
				B.box("paving", Vector3(p.x, 0.04, p.z), Vector3(L, 0.08, W) if along_x else Vector3(W, 0.08, L), 0.0, false)
				tops[id] = 0.08
			"mast":
				B.cone(wall_key, p.x, p.z, 0.0, s.y, s.x * 0.5, s.x * 0.42, 16, true, false, true)
				tops[id] = s.y
			_:
				tops[id] = p.y


# ------------------------------------------------------------------------------------------------ hazards, finds, guardians

func tell_key(col: String) -> String:
	var k := "tell_" + col.trim_prefix("#")
	if not _tell_mats.has(k):
		var m := StandardMaterial3D.new()
		var cc := Color.from_string(col, Color(1, 0.6, 0.2))
		m.albedo_color = cc
		m.emission_enabled = true
		m.emission = cc
		m.emission_energy_multiplier = 2.2
		m.roughness = 0.6
		_tell_mats[k] = m
	return k


func _draw_hazards() -> void:
	for h_v: Variant in (site.get("hazards", []) as Array):
		var Hr: Dictionary = h_v
		var hz: Dictionary = Hr.get("hazard", {})
		var c: Dictionary = cells.get(str(Hr.get("cell", "")), {})
		var p: Vector3
		if Hr.get("at") is Array:
			var a: Array = Hr["at"]
			p = origin + Vector3(float(a[0]), maxf(float(a[1]), 0.0), float(a[2]))
		elif not c.is_empty():
			p = cell_at(c)
		else:
			continue
		if not c.is_empty() and rooms.has(str(c["id"])):
			p.y = float(rooms[str(c["id"])]["y0"])
		elif not c.is_empty() and tops.has(str(c["id"])):
			p.y = float(tops[str(c["id"])])
		var tell: Dictionary = hz.get("tell", {}) if hz.get("tell") is Dictionary else {}
		var col := str(tell.get("colour", "#ff9030"))
		var k := tell_key(col)
		var sh: Dictionary = hz.get("shape", {}) if hz.get("shape") is Dictionary else {}
		var cs := cell_size(c) if not c.is_empty() else Vector3(8, 3, 8)
		var y := p.y + 0.17
		if str(sh.get("type", "cyl")) == "box":
			var w := minf(float(sh.get("w", 4.0)), (cs.x if cs.x > 0.0 else 8.0) - 0.8)
			var d := minf(float(sh.get("d", 4.0)), (cs.z if cs.z > 0.0 else 8.0) - 0.8)
			w = maxf(w, 1.0)
			d = maxf(d, 1.0)
			for sd: float in [-1.0, 1.0]:
				B.box(k, Vector3(p.x, y, p.z + sd * d * 0.5), Vector3(w, 0.04, 0.12), 0.0, false)
				B.box(k, Vector3(p.x + sd * w * 0.5, y, p.z), Vector3(0.12, 0.04, d), 0.0, false)
		else:
			var r := clampf(float(sh.get("r", 3.0)), 0.8, maxf(minf(cs.x, cs.z) * 0.5 - 0.4, 0.8))
			B.shell(k, p.x, p.z, y - 0.02, y + 0.02, r, r, r - 0.12, r - 0.12, 32, 0.0, 0.0, false)
		# the emitter: at a hazard's own point a post beside it (inside the stand the dressing keeps clear); a hazard of the
		# whole cell hangs its emitter from the ceiling, its head lit in the tell's colour
		if Hr.get("at") is Array or not rooms.has(str(c.get("id", ""))):
			B.box("frame", Vector3(p.x + 0.6, p.y + 0.6, p.z + 0.6), Vector3(0.12, 1.2, 0.12), 0.0, false)
			B.box(k, Vector3(p.x + 0.6, p.y + 1.28, p.z + 0.6), Vector3(0.22, 0.16, 0.22), 0.0, false)
		else:
			var R2: Dictionary = rooms[str(c["id"])]
			var cy := float(R2["y0"]) + (float(R2["H"]) if not bool(R2["fell"]) else 2.6)
			B.box("frame", Vector3(p.x, cy - 0.35, p.z), Vector3(0.08, 0.7, 0.08), 0.0, false)
			B.box(k, Vector3(p.x, cy - 0.8, p.z), Vector3(0.3, 0.2, 0.3), 0.0, false)
		hazards.append({"id": str(Hr["id"]), "pos": p, "colour": Color.from_string(col, Color.ORANGE)})
		stats["tells"] = int(stats["tells"]) + 1


func floor_y(cid: String) -> float:
	if rooms.has(cid):
		return float(rooms[cid]["y0"]) + 0.15
	if tops.has(cid):
		return float(tops[cid])
	var c: Dictionary = cells.get(cid, {})
	return cell_at(c).y if not c.is_empty() else origin.y


## the finds as crates in their rows, as the record lays them (core/delve/22-core-delve-dress.js findRows, which the dressing keeps
## clear): a row of up to four, centred on the find's point (or the cell's), a quarter of the cell's depth toward +z inside
func _draw_finds() -> void:
	var held: Dictionary = site.get("held", {}) if site.get("held") is Dictionary else {}
	for f_v: Variant in (site.get("finds", []) as Array):
		var F: Dictionary = f_v
		var cid := str(F.get("cell", ""))
		var c: Dictionary = cells.get(cid, {})
		if c.is_empty():
			continue
		var count := int(F.get("count", 1))
		if int(held.get(str(F["id"]), 0)) >= count:
			continue
		var kg := float(F.get("kg", 10.0))
		var n := mini(4, maxi(count, 1))
		var step := 2.2 if kg > 1000.0 else 1.2
		var edge := clampf(pow(kg / 300.0, 1.0 / 3.0), 0.4, 1.8)
		var pa: Array = F["at"] if F.get("at") is Array else c["at"]
		var s3 := cell_size(c)
		var px := origin.x + float(pa[0])
		var pz := origin.z + float(pa[2]) + (s3.z * 0.25 if is_room(c) else 3.0)
		var y := floor_y(cid)
		var sid := str(site["id"]) + ":" + str(F["id"])
		for k in range(n):
			var yaw := (hash01(sid, k) - 0.5) * 0.5
			var pos := Vector3(px - float(n - 1) * 0.5 * step + float(k) * step, y + edge * 0.4, pz)
			B.box("crate", pos, Vector3(edge, edge * 0.8, edge * 0.8), yaw, true)
			B.box("frame", pos + Vector3(0.0, edge * 0.4 + 0.01, 0.0), Vector3(edge * 1.02, 0.03, edge * 0.82), yaw, false)
			B.box("strip_amber" if kg > 1000.0 else "frame", pos + Vector3(0.0, 0.0, edge * 0.41), Vector3(edge * 0.5, 0.05, 0.02), yaw, false)
			stats["crates"] = int(stats["crates"]) + 1
		finds.append({"id": str(F["id"]), "kg": kg, "crates": n, "pos": Vector3(px, y, pz)})
		stats["finds"] = int(stats["finds"]) + 1


## what the rooms hold (KDELVE.dress records, laid and audited in core/delve/sites/33-delve-world-dress.js): each a piece of the
## ruins' prop kit (KratorRuinProps), at its point and turn, on its cell's floor; a piece the kit lacks is counted missing
func _place_dress() -> void:
	for d_v: Variant in (site.get("dress", []) as Array):
		var Dr: Dictionary = d_v
		var rn := "%s__v%d" % [str(Dr["key"]), int(Dr.get("v", 0))]
		var inst: Node3D = KratorRuinProps.instantiate(rn) if KratorRuinProps.has_root(rn) else null
		if inst == null:
			rn = "%s__v0" % str(Dr["key"])
			inst = KratorRuinProps.instantiate(rn) if KratorRuinProps.has_root(rn) else null
		if inst == null:
			stats["dress_missing"] = int(stats.get("dress_missing", 0)) + 1
			continue
		var a: Array = Dr["at"]
		inst.name = str(Dr["id"]).replace(":", "_").validate_node_name()
		inst.position = Vector3(origin.x + float(a[0]), floor_y(str(Dr["cell"])), origin.z + float(a[2]))
		inst.rotation.y = float(Dr.get("ry", 0.0))
		inst.set_meta("krator_delve_dress", Dr)
		root.add_child(inst)
		dress.append({"id": str(Dr["id"]), "node": inst, "record": Dr})
		stats["dress"] = int(stats.get("dress", 0)) + 1


func _place_guardians(loader: RefCounted, mats: Dictionary) -> void:
	var per := {}
	var GB := KBuild.new()
	for g_v: Variant in (site.get("guardians", []) as Array):
		var G: Dictionary = g_v
		var cid := str(G.get("cell", ""))
		var c: Dictionary = cells.get(cid, {})
		if c.is_empty():
			continue
		var i := int(per.get(cid, 0))
		per[cid] = i + 1
		var p := cell_at(c)
		var s := cell_size(c)
		var r := minf(s.x, s.z) * 0.28 if s.x > 0.0 else 3.0
		var j := i + 1
		var a := float(j) * 2.4
		if G.get("at") is Array:
			var ga: Array = G["at"]
			p = origin + Vector3(float(ga[0]), p.y, float(ga[2]))
			j = 1
		var pos := Vector3(p.x + (r * cos(a) if j > 1 else 0.0), floor_y(cid), p.z + (r * sin(a) if j > 1 else 0.0))
		var key := str(G.get("key", "an_watcher"))
		var variant := int(G.get("variant", 0))
		var yaw := hash01(str(site["id"]) + str(G["id"]), 1) * TAU
		var node := Node3D.new()
		node.name = ("Guardian_" + str(G["id"])).validate_node_name()
		node.position = pos
		node.rotation.y = yaw
		root.add_child(node)
		var ok := false
		var bounds := [-0.6, 0.0, -0.6, 0.6, 1.6, 0.6]
		if loader != null:
			var P: Dictionary = loader.call("get_proto", "mechs", key, variant)
			if not P.is_empty():
				var meta: Dictionary = P["meta"]
				bounds = meta.get("bounds", bounds)
				var hover := float(bounds[1]) > 0.5
				var off := Vector3(-(float(bounds[0]) + float(bounds[3])) * 0.5, 0.0 if hover else -float(bounds[1]), -(float(bounds[2]) + float(bounds[5])) * 0.5)
				for s_v: Variant in (P["surfaces"] as Array):
					var mi := MeshInstance3D.new()
					mi.mesh = (s_v as Dictionary)["array_mesh"]
					mi.position = off
					node.add_child(mi)
				ok = true
		if not ok:
			stats["guardians_missing"] = int(stats["guardians_missing"]) + 1
		node.set_meta("krator_delve_guardian", G)
		# the dress the record names, drawn on the walker (in its frame)
		var dress := str(G.get("dress", "")) if G.get("dress") != null else ""
		var top := float(bounds[4])
		var hx := (float(bounds[3]) - float(bounds[0])) * 0.5
		var hz := (float(bounds[5]) - float(bounds[2])) * 0.5
		GB.push(Transform3D(Basis(Vector3.UP, yaw), pos))
		match dress:
			"foam-drone":
				for sd: float in [-1.0, 1.0]:
					GB.push(Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, top + 0.45, sd * 0.5)))
					GB.cone("crate", 0.0, 0.0, -hx * 0.7, hx * 0.7, 0.4, 0.4, 14, true, true, false)
					GB.pop()
				GB.box("strip_amber", Vector3(hx * 0.75, top + 0.45, 0.0), Vector3(0.1, 0.18, 0.9), 0.0, false)
			"hull-crawler":
				for sx: float in [-1.0, 1.0]:
					for sz: float in [-1.0, 1.0]:
						GB.cone("rust", sx * hx * 0.8, sz * hz * 0.8, 0.0, 0.12, 0.42, 0.42, 14, true, false, false)
				GB.box("frame", Vector3(hx + 0.4, top * 0.6, 0.0), Vector3(0.9, 0.14, 0.14), 0.0, false)
				GB.box("tell_ff6020", Vector3(hx + 0.9, top * 0.6, 0.0), Vector3(0.12, 0.12, 0.12), 0.0, false)
			"track-crawler":
				for sd: float in [-1.0, 1.0]:
					GB.box("rust", Vector3(0.0, 0.55, sd * (hz + 0.35)), Vector3(hx * 2.2, 1.1, 0.6), 0.0, false)
			"crane":
				var boom := 9.0
				GB.push(Transform3D(Basis(Vector3.FORWARD, -0.9), Vector3(0.0, top, 0.0)))
				GB.box("rust", Vector3(boom * 0.5, 0.0, 0.0), Vector3(boom, 0.45, 0.45), 0.0, false)
				GB.pop()
				GB.box("frame", Vector3(boom * cos(0.9), top + boom * sin(0.9) - 2.0, 0.0), Vector3(0.05, 4.0, 0.05), 0.0, false)
			_:
				pass
		GB.pop()
		if dress == "hull-crawler" and not _tell_mats.has("tell_ff6020"):
			tell_key("#ff6020")
			mats["tell_ff6020"] = _tell_mats["tell_ff6020"]
		guardians.append({"id": str(G["id"]), "key": key, "node": node, "ok": ok, "dress": dress})
		stats["guardians"] = int(stats["guardians"]) + 1
	GB.commit(root, mats, "Dress", true)
