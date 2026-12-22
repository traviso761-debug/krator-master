extends RefCounted
## THE SIPHON PITS' AND THE SLABFIELDS' LANDFORMS, CUT AND FILLED INTO THE DRAWN GROUND (openworld/se-basins/PLAN.md, open
## issues 12 and 14; the owner's references of 2026-12-22). The stations' own pages are 700 m boxes, most of them flat or
## gently rolling (pitfloor, terraces, polynya, foot, halves, leaner), and the scale model's ground under them is smooth: the
## shots showed settlements on plains. Each station here takes a landform at the open world's scale, laid round its pin as a
## shape (xa_region_ground.gd add_shape: a grid of target heights and weights) before its own builder runs, so the builder
## seats everything on it through the sampler (godot/CLAUDE.md rule 8):
##   slab    Io's tilted crustal blocks (Hi'iaka, Shamshu, the Zal Montes): a plate raised on one edge, a long straight scarp
##           with fluted faces and a talus apron at its foot, a moat beyond, wrinkle ridges on the back slope, its ends
##           lowering into the plain. "mesa" holds its top flat (a fault step; Monument Valley's fluted walls)
##   maar    a crater lake's pit (Al Wahbah, Ubehebe, Alchichica, the San Bernardino ring): a tuff ring above the plain,
##           steep inner walls cut by radial gullies, a flat floor (a salt pan, or the lake the region already holds there,
##           which keeps its own bed), a breach where a wall gave way, a cinder cone inside. "steps" benches the wall
##           (travertine terraces)
## Heights are offsets on the drawn ground under each node (so the form rides whatever the model does there), except a
## maar's floor, which is level. Nodes under a region lake keep the drawn ground (weight 0). Pure records: plan() returns
## the add_shape dictionary and a summary; the caller adds it

const CELL := 14.0


## the station's landform, from its recipe, round the scene point c (the station's centre). region: height_at, lake_at
static func plan(region: RefCounted, sid: String, c: Vector2, rec: Dictionary) -> Dictionary:
	var a := deg_to_rad(float(rec.get("deg", 0.0)))
	var ax := Vector2(cos(a), sin(a))
	var az := Vector2(-sin(a), cos(a))
	var parts: Array = rec["parts"]
	# the footprint, in the frame (u along ax, v along az)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for P: Dictionary in parts:
		var e: Rect2 = _extent(P)
		lo = lo.min(e.position)
		hi = hi.max(e.end)
	var nx := int(ceil((hi.x - lo.x) / CELL)) + 1
	var nz := int(ceil((hi.y - lo.y) / CELL)) + 1
	var H := PackedFloat32Array()
	var W := PackedFloat32Array()
	H.resize(nx * nz)
	W.resize(nx * nz)
	# each maar's floor, level: the region's lake there (its level, a little over), else the drawn ground at its centre less depth
	var floors: Array = []
	for P: Dictionary in parts:
		var f := NAN
		if P["kind"] == "maar":
			var mc: Vector2 = c + ax * float(P["at"][0]) + az * float(P["at"][1])
			var hc := float(region.call("height_at", mc.x, mc.y))
			# the highest lake anywhere on the floor, not only at its centre (the owner's polynya shot, 2026-12-22: a lake off
			# the centre was left standing in the dug floor as a raised block)
			var lv := -INF
			for si: int in 33:
				var sp := mc
				if si > 0:
					var sa := TAU * float(si % 16) / 16.0
					sp += Vector2(cos(sa), sin(sa)) * float(P["floor"]) * (0.5 if si <= 16 else 0.95)
				var L: Dictionary = region.call("lake_at", sp.x, sp.y)
				if not L.is_empty():
					lv = maxf(lv, float(L["level"]))
			f = lv + 0.8 if lv > -INF else hc - float(P["depth"])
		floors.append(f)
	var lifted := 0.0
	var cut := 0.0
	var lake_nodes := 0
	var box_kept := 0
	# the kept floor under a box (its level, a little over) and the drawn ground, node by node: the second pass slopes it
	var KEEP := PackedFloat32Array()
	KEEP.resize(nx * nz)
	KEEP.fill(-INF)
	var HDA := PackedFloat32Array()
	HDA.resize(nx * nz)
	for j: int in nz:
		var v := lo.y + float(j) * CELL
		for i: int in nx:
			var u := lo.x + float(i) * CELL
			var k := j * nx + i
			var q := c + ax * u + az * v
			var hd := float(region.call("height_at", q.x, q.y))
			var h := hd
			var touched := false
			for pi: int in parts.size():
				var P: Dictionary = parts[pi]
				var r := Vector2.ZERO
				if P["kind"] == "slab":
					r = _slab(P, u, v)
					if r.y > 0.0:
						h += r.x
				else:
					r = _maar(P, u, v, hd, floors[pi])
					if r.y > 0.0:
						h = lerpf(h, r.x, r.y)
				touched = touched or r.y > 0.0
			# under a region lake the cut stops at the lake's level (its sheet hidden, the shape carried on), never the whole
			# drawn bed kept: that stood as a block in polynya's floor
			var LQ: Dictionary = region.call("lake_at", q.x, q.y) if touched else {}
			if not LQ.is_empty():
				lake_nodes += 1
				var ll := float(LQ["level"]) + 0.6
				if h < ll:
					h = ll
					KEEP[k] = h
			# a lake's sheet is its box at its level, hidden by the ground above it: a cut never takes dry ground under a box's level
			# (the siphon-breach shot, 2026-12-22: the breach channel bared a rectangle of a neighbour's water)
			if touched and h < hd:
				var bl := _box_level(region, q)
				if bl > -INF and hd >= bl and h < bl + 0.6:
					h = minf(hd, bl + 0.6)
					KEEP[k] = h
					box_kept += 1
			HDA[k] = hd
			H[k] = h if touched else hd
			W[k] = 1.0 if touched else 0.0
			if touched:
				lifted = maxf(lifted, h - hd)
				cut = maxf(cut, hd - h)
	# THE KEPT GROUND SLOPED, NOT STEPPED (the shots of 2026-12-22: siphon-breach and polynya). Kept node by node, the
	# ground under a box stood as a one-cell cliff where the cut met it, stepped along the cells. The kept heights now
	# spread out of the box falling at a talus slope (~38 degrees), a chamfer distance pass each way, and no cut node
	# goes under them (nor over the drawn ground): the lake's shore runs down into the pit as a bank
	# (the lake's own bed seeds it too: siphon-breach's shot 15 kept 650 lake nodes at the drawn bed beside a cut 120 m deep)
	if box_kept + lake_nodes > 0:
		var drop := CELL * 0.78
		var dd := drop * 1.41421
		for pass_i: int in 2:
			var j0 := 0 if pass_i == 0 else nz - 1
			var dj := 1 if pass_i == 0 else -1
			var i0 := 0 if pass_i == 0 else nx - 1
			var di := 1 if pass_i == 0 else -1
			var j := j0
			while j >= 0 and j < nz:
				var i := i0
				while i >= 0 and i < nx:
					var k := j * nx + i
					var best := KEEP[k]
					if i - di >= 0 and i - di < nx:
						best = maxf(best, KEEP[k - di] - drop)
					if j - dj >= 0 and j - dj < nz:
						best = maxf(best, KEEP[k - dj * nx] - drop)
						if i - di >= 0 and i - di < nx:
							best = maxf(best, KEEP[k - dj * nx - di] - dd)
						if i + di >= 0 and i + di < nx:
							best = maxf(best, KEEP[k - dj * nx + di] - dd)
					KEEP[k] = best
					i += di
				j += dj
		for k: int in nx * nz:
			if W[k] > 0.0 and H[k] < KEEP[k]:
				H[k] = minf(HDA[k], KEEP[k])
	var R := {"c": c, "ax": ax, "az": az, "gx0": lo.x, "gz0": lo.y, "cell": CELL, "nx": nx, "nz": nz, "H": H, "W": W,
		"id": "se." + sid + ".landform"}
	return {"shape": R, "summary": {"recipe": rec.get("name", ""), "nodes": nx * nz, "highest_lift": lifted, "deepest_cut": cut,
		"lake_nodes": lake_nodes, "box_kept": box_kept, "frame_deg": float(rec.get("deg", 0.0))}}


## the highest level of the region's lake boxes round q (dry or not: the box is where a sheet may draw), -INF where none
static func _box_level(region: RefCounted, q: Vector2) -> float:
	var lakes: Variant = region.get("region_lakes")
	var hash: Variant = region.get("_lake_hash")
	if not (lakes is Array) or not (hash is Dictionary):
		return -INF
	var lst: Variant = (hash as Dictionary).get(int(floor(q.x / 2000.0)) * 100003 + int(floor(q.y / 2000.0)))
	if lst == null:
		return -INF
	var best := -INF
	for li_v: Variant in (lst as Array):
		var L: Dictionary = (lakes as Array)[int(li_v)]
		var b: Array = L["box"]
		if q.x >= float(b[0]) and q.x <= float(b[2]) and q.y >= float(b[1]) and q.y <= float(b[3]):
			best = maxf(best, float(L["level"]))
	return best


## the part's reach in the frame
static func _extent(P: Dictionary) -> Rect2:
	if P["kind"] == "slab":
		var L: float = P["len"]
		var u0: float = P["at"][0]
		var e: float = P["at"][1]
		var s: float = P.get("dir", 1.0)
		var near_m: float = float(P["face"]) + float(P.get("moat_w", 0.0)) + 160.0
		var a := e - s * float(P["back"])
		var b := e + s * near_m
		return Rect2(u0 - 0.5 * L - 40.0, minf(a, b), L + 80.0, absf(b - a))
	var R: float = float(P["rim"]) * 1.6
	if P.has("breach"):
		R = float(P["rim"]) * 1.9
	return Rect2(float(P["at"][0]) - R, float(P["at"][1]) - R, 2.0 * R, 2.0 * R)


## a slab: (the lift over the drawn ground, 1 where it reaches). P: at [u0, e: the raised edge's v], len, back (the back
## slope's width), lift, face (the scarp's width), dir (+1: the scarp faces +v), moat, moat_w, talus, mesa (bool), seed
static func _slab(P: Dictionary, u: float, v: float) -> Vector2:
	var s: float = P.get("dir", 1.0)
	var u0: float = P["at"][0]
	var L: float = P["len"]
	var sd: float = P.get("seed", 1.0)
	var lift: float = P["lift"]
	var du := u - u0
	# its ends lower into the plain, raggedly
	var end_t := (0.5 * L - absf(du) + 170.0 * _n1(du * 0.0025 + v * 0.003, sd + 3.0)) / 320.0
	if end_t <= 0.0:
		return Vector2.ZERO
	var fe := smoothstep(0.0, 1.0, end_t)
	# the edge: straight overall, wandering a little, and fluted (vertical gullies down the face)
	var e: float = float(P["at"][1]) + 30.0 * _n1(du * 0.004, sd) + 9.0 * _n1(du * 0.03, sd + 7.0)
	var w := (v - e) * s                 # > 0: beyond the edge, off the slab
	var back: float = float(P["back"]) * (1.0 + 0.28 * _n1(du * 0.0022, sd + 17.0))
	var face: float = P["face"]
	var d := 0.0
	if w <= 0.0:
		var t := clampf(1.0 + w / back, 0.0, 1.0)
		if t <= 0.0:
			return Vector2.ZERO
		if P.get("mesa", false):
			d = lift * smoothstep(0.0, 0.3, t)
		else:
			d = lift * pow(t, 1.1)
		# wrinkle ridges across the back slope, and a rough lip
		d += 7.0 * t * (1.0 - t) * 4.0 * _ridge(du * 0.008 + w * 0.002, w * 0.012, sd)
		d += 4.0 * smoothstep(-40.0, 0.0, w) * _n1(du * 0.05, sd + 11.0)
	elif w < face:
		var f := w / face
		var fl := 0.5 + 0.5 * _n1(du * 0.045, sd + 5.0)
		d = lerpf(lift, -float(P.get("moat", 0.0)), smoothstep(0.0, 1.0, pow(f, 0.7 + 0.5 * fl)))
	else:
		# the foot: a talus apron against the face, a moat beyond it, both gone by the footprint's edge
		var x := w - face
		var mw: float = P.get("moat_w", 0.0)
		var tal: float = float(P.get("talus", 0.12)) * lift * exp(-x / 45.0)
		var m := -float(P.get("moat", 0.0)) * (1.0 - smoothstep(0.5 * mw, mw + 100.0, x)) if mw > 0.0 else 0.0
		d = (m + tal) * (1.0 - smoothstep(mw + 100.0, mw + 158.0, x))
	return Vector2(d * fe, 1.0)


## a maar: (the target height, its weight). P: at [u, v], floor (the floor's radius), rim (the crest's), rim_h, depth,
## gullies (count), gully (their depth), steps (benches, 0 none), breach [deg, half-width deg], cone [u, v, r, h], seed
static func _maar(P: Dictionary, u: float, v: float, hd: float, F: float) -> Vector2:
	var p := Vector2(u, v) - Vector2(float(P["at"][0]), float(P["at"][1]))
	var r := p.length()
	var th := atan2(p.y, p.x)
	var sd: float = P.get("seed", 2.0)
	var Rc: float = float(P["rim"]) * (1.0 + 0.07 * _n1(cos(th) * 1.3 + 4.0, sd) + 0.05 * _n1(sin(th) * 2.1 - 3.0, sd + 1.0))
	var Rf: float = float(P["floor"]) * Rc / float(P["rim"])
	var rim_h: float = P["rim_h"]
	var outer := Rc * 1.55
	if r >= outer and not P.has("breach"):
		return Vector2.ZERO
	var crest := hd + rim_h
	var h := hd
	if r <= Rf:
		h = F + 1.2 * _n1(u * 0.02, sd + 9.0)
	elif r < Rc:
		var s := (r - Rf) / (Rc - Rf)
		var n_st: int = P.get("steps", 0)
		if n_st > 0:
			var sq := s * float(n_st)
			s = (floor(sq) + smoothstep(0.78, 1.0, sq - floor(sq))) / float(n_st)
		h = lerpf(F, crest, pow(s, 1.8))
		var g := pow(0.5 + 0.5 * cos(th * float(P.get("gullies", 24)) + 3.0 * _n1(th * 2.0, sd + 2.0)), 3.0)
		h -= float(P.get("gully", 10.0)) * g * sin(PI * s) * (0.6 + 0.4 * _n1(r * 0.02, sd + 4.0))
	elif r < outer:
		h = hd + rim_h * (1.0 - smoothstep(0.0, 1.0, (r - Rc) / (outer - Rc)))
	var w := 1.0
	if P.has("breach"):
		var bd := deg_to_rad(float(P["breach"][0]))
		var bw := deg_to_rad(float(P["breach"][1]))
		var off := absf(wrapf(th - bd, -PI, PI))
		var wb := 1.0 - smoothstep(bw, bw + 0.18, off)
		var reach := Rc * 1.9
		if r >= reach:
			return Vector2.ZERO
		if wb > 0.0 and r > Rf:
			var ch := lerpf(F, hd, smoothstep(0.0, 1.0, (r - Rf) / (reach - Rf)))
			h = lerpf(h, minf(h, ch), wb)
		elif r >= outer:
			return Vector2.ZERO
	if P.has("cone"):
		var cn: Array = P["cone"]
		var rc := (Vector2(u, v) - Vector2(float(cn[0]), float(cn[1]))).length()
		if rc < float(cn[2]):
			var x := rc / float(cn[2])
			var top := F + float(cn[3]) * (1.0 - x)
			if x < 0.22:
				top = F + float(cn[3]) * 0.78 - 0.4 * float(cn[3]) * (1.0 - x / 0.22)
			h = maxf(h, top)
	return Vector2(h, w)


## smooth value noise in [-1, 1], one dimension and two
static func _n1(x: float, seed: float) -> float:
	var i := floorf(x)
	var f := x - i
	var a := _hash(i, seed)
	var b := _hash(i + 1.0, seed)
	return lerpf(a, b, f * f * f * (f * (f * 6.0 - 15.0) + 10.0)) * 2.0 - 1.0


static func _ridge(x: float, z: float, seed: float) -> float:
	var n := 0.5 * (_n1(x + 0.37 * z, seed) + _n1(z - 0.21 * x, seed + 13.0))
	return 1.0 - absf(n) * 2.0


static func _hash(i: float, seed: float) -> float:
	var s := sin(i * 127.1 + seed * 311.7) * 43758.5453
	return s - floorf(s)
