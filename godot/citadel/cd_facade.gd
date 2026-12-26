extends RefCounted
## FRONTS OF BRICK AND TILE (2026-12-24, PLAN.md 2a). What the citadel's great doors have in common: the portal as the masons of the south build it, a frame of brick taller
## than whatever stands behind it; round it one line of writing that climbs its left side, crosses over and comes down its right; in it a deep arch, and under the arch a hood
## of cells where it is dark even at noon. And what goes with it: the lettered drum and its ribbed dome.
## Drawn in a frame of their own: x along the front (0 its middle), y up from the pavement, z out of the front toward whoever comes. The front's face is z 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
## how wide the figures of tools/make_bricks.py are, in metres
const WIDE := {"net": 1.0672, "loz": 3.2016, "strap": 3.7352, "star": 2.4012, "zig": 2.1344, "ribbon": 2.1344, "chain": 1.0672, "step": 2.4012, "plain": 0.5336, "reed": 1.8676, "rug": 1.6008}
## a portal's bands from its outer edge inward: [breadth, stuff, how far it stands out]; "song" is the line of writing
const FRAMES := [[0.20, "bk.w", 0.07], [0.44, "bk.chain", 0.0], [0.14, "bk.t", 0.06], [1.34, "song", 0.02], [0.14, "bk.t", 0.06], [0.44, "bk.chain", 0.0], [0.14, "bk.w", 0.07]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## o: hw half its breadth, h its height under the cornice; aw, ah the arch's breadth and height (head: persian); t how thick the face is; deep: how far the recess goes back
## from the face (0: none, the arch is the gate's own), bw half the breadth of its back; frames; ids [up, over, down], each a list of lines; span (the spandrels' tile), foot
## (the stone it stands on), walls (the recess's bands), back [openings in its back wall], niches (in its slanting sides), cells, edge, tiers, m (cells in the lowest tier);
## side: how far back its flanks go, flank (their figure), rear: from what height its back is seen; rose [x, y, r] two round lights in the spandrels; rope: the arch's cord,
## bead: the thread of brick beside it; jamb: a function that draws what the arch stands on
static func portal(k: Cd, o: Dictionary) -> void:
	var hw: float = o["hw"]
	var h: float = o["h"]
	var aw: float = o["aw"]
	var ah: float = o["ah"]
	var head: String = o.get("head", "persian")
	var t: float = o.get("t", 0.8)
	var deep: float = o.get("deep", 0.0)
	var foot: float = o.get("foot", 1.1)
	var stone: String = o.get("stone", "cu.cm")
	var rise := Cd.rise_of(head, aw)
	var spring := ah - rise
	var arch := Cd.outline(head, aw, ah, 18)
	var side: float = o.get("side", maxf(deep, t))
	# the bands, each inside the last
	var d := 0.0
	for f: Array in o.get("frames", FRAMES):
		var w: float = f[0]
		var key: String = f[1]
		var zz: float = f[2]
		if key == "song":
			_run(k, o.get("ids", [["xanadu"], ["decree"], ["alph"]]), hw - d - w, h - d - w, w, foot, zz)
		elif zz > 0.0:
			for s: float in [-1.0, 1.0]:
				k.bx(key, minf(s * (hw - d), s * (hw - d - w)), foot, 0.0, maxf(s * (hw - d), s * (hw - d - w)), h - d - w, zz, 0.0, "nbt")
			k.bx(key, -hw + d, h - d - w, 0.0, hw - d, h - d, zz, 0.0, "n")
		else:
			for s: float in [-1.0, 1.0]:
				k.skin(key, minf(s * (hw - d), s * (hw - d - w)), maxf(s * (hw - d), s * (hw - d - w)), foot, h - d - w)
			k.skin(key, -hw + d, hw - d, h - d - w, h - d)
		d += w
	# the spandrels, all one tile, and the cord that goes round the arch
	var a := hw - d
	k.skin(str(o.get("span", "haft")), -a, a, foot, h - d, [arch], 0.0)
	var cord: float = o.get("cord", 0.15)
	rope(k, str(o.get("rope", "gz.tq")), Cd.up3(_over(Cd.grow(arch, cord * 1.15, false), foot), 0.02), cord)      # (both from the top of the stone it stands on)
	k.mould(str(o.get("bead", "bk.w")), _over(Cd.grow(arch, cord * 2.3, false), foot), Cd.prof_flat(0.0, 0.07, 0.03, 0.0), false)
	if str(o.get("rev", "bk.t")) != "":      # ("": whoever calls has lined the arch already)
		k.rule(str(o.get("rev", "bk.t")), Cd.up3(arch, -t), Cd.up3(arch, 0.0), 1.0, false, 0.8)
	# what it stands on; at the cord's feet two turned vases
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * (hw + 0.08), s * (aw * 0.5 - 0.02))      # (it stands a thumb's breadth into the way, before the arch's lining and the tile above it)
		var x1 := maxf(s * (hw + 0.08), s * (aw * 0.5 - 0.02))
		if o.has("jamb"):      # (it stands on stones of its own: jamb(kit, side, x within, x without, height, depth))
			(o["jamb"] as Callable).call(k, s, aw * 0.5, hw + 0.08, foot, side)
		else:
			k.bx(stone, x0, 0.0, -side, x1, foot, 0.10, 0.025, "nb")
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * (aw * 0.5 + cord * 1.15), foot, 0.02)))
		var c := cord / 0.15
		k.lathe(str(o.get("vase", "cal")), PackedVector2Array([v2(0.20 * c, 0.0), v2(0.21 * c, 0.05 * c), v2(0.12 * c, 0.11 * c), v2(0.11 * c, 0.16 * c), v2(0.22 * c, 0.36 * c), v2(0.25 * c, 0.52 * c), v2(0.20 * c, 0.68 * c), v2(0.17 * c, 0.74 * c), v2(0.20 * c, 0.80 * c), v2(0.10 * c, 0.84 * c)]), 24)
		k.pop()
		if o.get("solid", true):
			k.sol_box(minf(s * hw, s * aw * 0.5), 0.0, -maxf(deep, t), maxf(s * hw, s * aw * 0.5), h, 0.0)
	# two round lights
	if o.has("rose"):
		var q: Array = o["rose"]
		for s: float in [-1.0, 1.0]:
			_rose(k, Vector3(s * float(q[0]), q[1], 0.0), q[2], str(q[3]) if q.size() > 3 else "ln.wh")
	if deep > 0.0:
		_recess(k, o, deep, t, aw, ah, rise, spring, head)
	_head(k, hw, h, side, str(o.get("cells_out", "kash")), bool(o.get("crest", true)))
	# its flanks, and its back where that stands over the roofs
	var flank: String = o.get("flank", "bk.strap")
	if side > 0.01:
		for s: float in [-1.0, 1.0]:
			k.wall2(v2(s * hw, 0.0), v2(s * hw, -side), v2(s * 1000.0, -side * 0.5), 0.0, h, [], [[foot, foot + 0.2, "bk.w", 0.04], [foot + 0.2, h - 2.4, flank], [h - 2.4, h - 2.2, "bk.w", 0.04], [h - 2.2, h - 0.2, "bk.chain"], [h - 0.2, h, "bk.w", 0.04]], {"solid": false})
	if o.has("rear"):
		var y0: float = o["rear"]
		k.wall2(v2(-hw, -side), v2(hw, -side), v2(0.0, -1000.0), y0, h, [], [[y0, h - 0.9, "bk.net"], [h - 0.9, h - 0.7, "bk.w", 0.04], [h - 0.7, h, "bk.plain"]], {"solid": false})


## the part of an arch's line above a height
static func _over(l: PackedVector2Array, y: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in l.size():
		if l[j].y > y + 0.01:
			if out.is_empty():
				out.append(v2(l[j].x, y))
			out.append(l[j])
	out.append(v2(out[out.size() - 1].x, y))
	return out


## the line of writing: up the left side, over, down the right; the letters' heads are always outward. xi, yi: the band's inner edge
static func _run(k: Cd, ids: Array, xi: float, yi: float, w: float, foot: float, zz: float) -> void:
	var hh := w * 0.80
	var e := (w - hh) * 0.5
	var L := yi - foot
	for q: Array in [[Transform3D(Basis(Vector3.UP, Vector3.LEFT, Vector3.BACK), Vector3(-xi, foot, zz)), L, ids[0]], [Transform3D(Basis.IDENTITY, Vector3(-xi, yi, zz)), xi * 2.0, ids[1]],
		[Transform3D(Basis(Vector3.DOWN, Vector3.RIGHT, Vector3.BACK), Vector3(xi, yi, zz)), L, ids[2]]]:
		k.push(q[0])
		k.skin("bk.l", 0.0, q[1], 0.0, w)
		k.frieze("ink.n", q[2], 0.0, q[1], e, hh, 0.008, {"gold": "bk.w"})
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.skin("bk.l", minf(s * xi, s * (xi + w)), maxf(s * xi, s * (xi + w)), yi, yi + w, [], zz)
		k.put(k.wheel_part("bk.w", 8), Transform3D(Basis.from_scale(Vector3(w * 0.36, w * 0.36, 0.10)), Vector3(s * (xi + w * 0.5), yi + w * 0.5, zz)))


## a round light: a pane of alabaster behind a tracery of white stone, a cord of tile round it
static func _rose(k: Cd, at: Vector3, r: float, glass: String) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe_z(glass, Vector3(0, 0, 0.0), r, 0.03, 40)
	var nm := "rose_%d" % int(r * 100.0)
	if not k.has_part(nm):
		var p := k.piece(nm, 500.0)
		for j in 8:      # two squares turned on one another, and a ring in them
			p.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
			p.bx("cal", -r * 0.42, r * 0.66, 0.02, r * 0.42, r * 0.74, 0.10, 0.012, "n")
			p.bx("cal", -0.035 * r, r * 0.30, 0.02, 0.035 * r, r * 0.99, 0.09, 0.010, "n")
			p.pop()
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.02)))
		p.lathe("cal", PackedVector2Array([v2(r * 0.34, 0.0), v2(r * 0.34, 0.09), v2(r * 0.34, 0.09), v2(r * 0.26, 0.09), v2(r * 0.26, 0.09), v2(r * 0.26, 0.0)]), 32)
		p.lathe("cal", PackedVector2Array([v2(r * 1.02, 0.0), v2(r * 1.02, 0.12), v2(r * 1.02, 0.12), v2(r * 0.92, 0.12), v2(r * 0.92, 0.12), v2(r * 0.92, 0.0)]), 48)
		p.pop()
	k.put(nm, Transform3D.IDENTITY)
	var ring := PackedVector3Array()
	for j in 49:
		ring.append(Vector3(cos(TAU * j / 48.0) * r * 1.12, sin(TAU * j / 48.0) * r * 1.12, 0.02))
	rope(k, "gz.tq", ring, r * 0.10, {"closed": true})
	k.pop()


## the recess: half an octagon in plan, a dado of tile, brick above it with a niche in each slanting side, one more line of the Song under the hood; then the hood itself, half a
## dome of cells whose face is the arch
static func _recess(k: Cd, o: Dictionary, deep: float, t: float, aw: float, _ah: float, rise: float, spring: float, head: String) -> void:
	var D := deep - t
	var bw: float = o.get("bw", aw * 0.3)
	var P := PackedVector2Array([v2(-aw * 0.5, -t), v2(-aw * 0.5, -t - 0.28 * D), v2(-bw, -deep), v2(bw, -deep), v2(aw * 0.5, -t - 0.28 * D), v2(aw * 0.5, -t)])
	var at := v2(0.0, -t - 0.3 * D)
	var lh: float = o.get("line_h", 0.74)
	var y2 := spring - lh - 0.34
	var walls: Array = o.get("walls", [[0.0, 0.5, "cu.cm", 0.05], [0.5, 2.24, "kash"], [2.24, 2.36, "bk.w", 0.03], [2.36, y2, "bk.rug"], [y2, y2 + 0.10, "bk.w", 0.04], [y2 + 0.10, spring - 0.10, "bk.l"], [spring - 0.10, spring + 0.02, "bk.w", 0.05]])
	for j in 5:
		var L := P[j].distance_to(P[j + 1])
		var ops: Array = o.get("back", []) if j == 2 else []
		if (j == 1 or j == 3) and o.get("niches", true):
			var w := minf(1.7, L - 1.1)
			ops = []
			for q: Array in [[0.5, minf(3.7, y2 * 0.40)], [minf(5.1, y2 * 0.55), minf(3.2, y2 * 0.36)]]:
				ops.append({"s": L * 0.5, "y": q[0], "w": w, "h": q[1], "head": head, "n": 8, "orders": [[0.09, -0.04, "bk.w"], [0.18, 0.08, "bk.t"]], "rev": "bk.plain", "deep": 0.5, "fill": "haft", "fill_d": 0.5, "shut": true, "sill": "cal"})
		k.wall2(P[j], P[j + 1], at, 0.0, spring, ops, walls, {"t": 0.4, "solid": j == 2})
		k.on_wall(P[j], P[j + 1], at, 0.0)
		k.frieze("ink.n", [o.get("line", "decree")] if L > 6.0 else ["damsel" if L > 3.0 else "xanadu"], 0.0, L, y2 + 0.13, lh, 0.012, {"gold": "bk.w"})
		k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_hull(_prism(PackedVector2Array([v2(s * aw * 0.5, -t - 0.28 * D), v2(s * bw, -deep), v2(s * aw * 0.5, -deep)]), 0.0, spring))
	# the hood
	var n: int = o.get("tiers", 10)
	var rs := PackedFloat32Array()
	for j in n + 1:
		rs.append(maxf(0.02, Cd.half_at(head, aw * 0.5, rise * j / n)))
	k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, D / (aw * 0.5))), Vector3(0, 0, -t)))
	k.honey_ring(o.get("cells", ["pt.cm", "pt.cm", "kash"]), str(o.get("edge", "cal")), Vector2.ZERO, rs, spring, rise / n, o.get("m", 20), -PI, 0.0, {"span": o.get("span_in", ["tl.nv", "pt.cm", "pt.cm"])})
	k.pop()
	var E := PackedVector2Array()
	for j in 64:
		E.append(v2(cos(TAU * j / 64.0) * aw * 0.5, -t + sin(TAU * j / 64.0) * D))
	for q: PackedVector2Array in Geometry2D.clip_polygons(P, E):
		if absf(Cd.area2(q)) > 1e-4:
			k.flat("pt.cm", q, spring + 0.005, false)


static func _prism(p: PackedVector2Array, y0: float, y1: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q in p:
		out.append(Vector3(q.x, y0, q.y))
		out.append(Vector3(q.x, y1, q.y))
	return out


## a front's head: two tiers of cells, a coping, brick merlons
static func _head(k: Cd, hw: float, h: float, side: float, cells: String, crest: bool) -> void:
	var path := PackedVector2Array([v2(-hw, -side), v2(-hw, 0.0), v2(hw, 0.0), v2(hw, -side)]) if side > 0.6 else PackedVector2Array([v2(-hw, 0.0), v2(hw, 0.0)])
	var at := v2(-1000.0, -side * 0.5) if side > 0.6 else v2(0.0, 1000.0)
	k.honey(["pt.cm", cells], "cal", path, h, 2, 0.62, 0.40, 0.21, {"closed": false, "at": at})
	var y := h + 0.78
	k.bx("cal", -hw - 0.48, y, -side, hw + 0.48, y + 0.20, 0.48, 0.03)
	k.flat("terr", Cd.rect2(-hw, -side, hw, 0.0), y + 0.205)
	if crest:
		var c := Cd.moved(path, Vector2.ZERO)
		for j in c.size():
			c[j] = v2(clampf(c[j].x, -hw + 0.1, hw - 0.1) + (0.22 if c[j].x > 0.0 else -0.22), c[j].y + (0.12 if c[j].y > -0.01 else 0.0))
		k.crest("bk.plain", c, y + 0.20, 1.05, 0.95, {"kind": "step", "t": 0.36, "far": 700.0})


## a twisted cord of tile along a line: r its thickness, lobes how many strands
static func rope(k: Cd, key: String, line: PackedVector3Array, r: float, o := {}) -> void:
	var lobes: int = o.get("lobes", 3)
	var pitch: float = o.get("pitch", r * 9.0)
	var up: Vector3 = o.get("up", Vector3.BACK)
	var at := PackedFloat32Array([0.0])
	for j in range(1, line.size()):
		at.append(at[j - 1] + line[j - 1].distance_to(line[j]))
	var L := at[at.size() - 1]
	var n := maxi(4, ceili(L / (r * 0.75)))
	var pts := PackedVector3Array()
	var i := 0
	for j in n + 1:
		var s := L * j / n
		while i < line.size() - 2 and at[i + 1] < s:
			i += 1
		pts.append(line[i].lerp(line[i + 1], clampf((s - at[i]) / maxf(1e-5, at[i + 1] - at[i]), 0.0, 1.0)))
	if o.get("closed", false):
		pitch = L / roundf(L / pitch)
	var rows: Array = []
	for j in n + 1:
		var d := (pts[mini(j + 1, n)] - pts[maxi(j - 1, 0)]).normalized()
		var side := d.cross(up).normalized()
		var row := PackedVector3Array()
		for q in 15:
			var a := lerpf(-0.25, PI + 0.25, q / 14.0)
			var rr := r * (0.84 + 0.16 * absf(cos(0.5 * lobes * (a - TAU * L * j / n / pitch))) * 1.6 - 0.10)
			row.append(pts[j] + (side * cos(a) + up * sin(a)) * rr)
		rows.append(row)
	k.sheet(key, rows, false, -1.0)


## A DRUM AND ITS DOME, foot at the frame's origin. R the drum's radius; o: shaft (its height under the line), fig (the brick's figure), n windows, glass, ids (lines of the Song),
## dome (the glaze), gores, rise (the dome's height), fin. Drawn into a part: whoever calls ends with settle()
static func drum(p: Cd, R: float, o := {}) -> void:
	var u := R / 3.5
	var y1: float = o.get("shaft", R * 0.8)
	var fig: String = o.get("fig", "star")
	var seg: int = 64 if R > 4.0 else 48
	p.lathe_fit("bk." + fig, PackedVector2Array([v2(R * 1.012, 0.0), v2(R, y1)]), seg, WIDE[fig])
	var n: int = o.get("n", 8)
	for j in n:
		var a := TAU * (j + float(o.get("turn", 0.0))) / n
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * R * 0.998, y1 * 0.13, sin(a) * R * 0.998)))
		var l := Cd.outline("persian", 0.95 * u, y1 * 0.68, 6)
		p.plate(str(o.get("glass", "win")) if j % 2 == 0 or o.get("all", true) else "cu.bk", l, 0.08 * u)
		p.mould("cal", l, Cd.prof_flat(0.0, 0.15 * u, 0.13 * u, 0.02), false)
		p.pop()
	var r0 := R * 1.017
	var lh := 0.80 * u
	for y: float in [y1 - 0.04, y1 + lh + 0.17 * u]:
		p.lathe("bk.w", PackedVector2Array([v2(R * 0.97, y), v2(r0 + 0.05, y), v2(r0 + 0.05, y), v2(r0 + 0.05, y + 0.12 * u), v2(r0 + 0.05, y + 0.12 * u), v2(R * 0.97, y + 0.12 * u)]), seg)
	p.lathe("bk.l", PackedVector2Array([v2(r0 - 0.02, y1), v2(r0 - 0.02, y1 + lh + 0.2 * u)]), seg)
	var ids: Array = o.get("ids", ["girdled"])
	var one := 0.0
	for id: String in ids:
		one += Cd.song_long(id, lh)
	var times := maxi(1, int(TAU * r0 / (one + 0.5 * ids.size())))
	var all: Array = []
	for j in times:
		all.append_array(ids)
	p.song_along("ink.n", all, lh, func(s: float) -> Array:
		var a := -s / r0
		return [Vector3(cos(a) * r0, y1 + 0.12 * u, sin(a) * r0), Vector3.UP], func(s: float) -> Vector3: return Vector3(cos(-s / r0), 0, sin(-s / r0)), 0.0, maxf(0.05, (TAU * r0 - one * times) / all.size()), 0.3)
	var y2 := y1 + lh + 0.28 * u
	p.honey_ring(["pt.cm", "kash"], "cal", Vector2.ZERO, PackedFloat32Array([R * 1.017, R * 1.07, R * 1.137]), y2, 0.24 * u, 28)
	p.lathe("bk.w", PackedVector2Array([v2(R * 1.137, y2 + 0.46 * u), v2(R * 1.149, y2 + 0.52 * u), v2(R * 1.149, y2 + 0.60 * u), v2(R * 0.9, y2 + 0.68 * u)]), seg)
	var rise: float = o.get("rise", R * 1.49)
	p.dome([str(o.get("dome", "bk.t"))], Vector3(0, y2 + 0.62 * u, 0), Cd.dome_prof(str(o.get("form", "onion")), R * 0.977, rise, 18), o.get("gores", 40), {"lobe": 0.075, "per": 4})
	var f := Cd.new()
	p.put_flat(Parts.finial(f, float(o.get("fin", 2.4 * u)), "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, y2 + 0.62 * u + rise - 0.10, 0)), f)


## a tall blind panel with a pointed head, for a pier between two openings: y 0 its foot
static func reed(k: Cd, w: float, h: float, key := "bk.reed", rim := "bk.w") -> String:
	var nm := "panel_%s_%d_%d" % [key, int(w * 100), int(h * 100)]
	if not k.has_part(nm):
		var p := k.piece(nm, 900.0)
		var l := Cd.outline("persian", w, h, 8)
		p.plate(key, l, 0.012)
		p.mould(rim, l, Cd.prof_flat(0.0, 0.10, 0.05, 0.01), false)
		p.bx(rim, -w * 0.5 - 0.10, -0.10, 0.0, w * 0.5 + 0.10, 0.0, 0.05, 0.0, "n")
	return nm
