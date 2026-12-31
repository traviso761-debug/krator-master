extends RefCounted
## INDOOR LAYERS for a building piece that records its rooms (the native packs, godot/data/buildings: meta "rooms", each
## {name, box [x0,y0,z0,x1,y1,z1], enclosed}): each surface's triangles split into the faces that look into a room (the
## floors, the linings, the inner faces of the walls, the ceilings and an open roof's underside, everything standing in a
## room, a door's reveal and its threshold outside) and the faces that look out (the outer walls, the roofs, the yard).
## KratorMultikitCity draws the first on layers 1 + 2 (the sun's and the indoor lamps') and the second on layer 1 only;
## KratorKitLighting then gives a lamp standing in an enclosed room the indoor layer alone (INDOOR_LAYER), so its unshadowed
## light no longer reaches through a wall or a roof onto a lower block's roof or a neighbour's wall (2026-12-16: warm light
## on the roofs of the lower blocks beside a lit taller one). A face is cut where it runs across a room's box (a plinth's
## top running out into the yard, a tall block's wall rising past a lower block's roof), so each piece takes its own side.
##
##   ctx := plan(pmeta, box_room)          {} when the piece records no enclosed room (box_room: an enclosed JS kit
##                                         piece, which records none, takes its lighting interiorBox as one)
##   prepare(ctx, [arrays, ...])           every surface's arrays: each room's ceiling (the first face over it, read from
##                                         the downward faces: an open roof's underside and a vault count as the room's)
##   split(ctx, arrays) -> {in, ex, n_in, n_ex, cut}    the two parts' arrays (an empty Array for a part with no face)
##   in_room(ctx_or_pmeta_rooms, p, pad)   a point in an enclosed room's box (a lamp that may keep to the indoor layer)

const A_IN := 0.08        # a piece whose middle is this close to a room's box is in it (a lining, a floor, a ceiling)
const Q_STEP := 0.30      # the point a face looks at: its middle this far out along its normal
const Q_PAD := 0.10       # ... in a room's air: its footprint and floor this much wider, its ceiling this much higher
const CELL := 0.5         # the ceiling grid
const SPLIT_MIN := 0.45   # a triangle smaller than this across is taken whole
const EPS := 0.015        # a plane this close to a corner does not cut it
const DOOR_OUT := 1.8     # a door's threshold outside, from its centre line
const DOOR_PAD := 0.35    # either side of the opening
const WIN_OUT := 0.5
const WIN_ROOM_PAD_XZ := 0.95
const WIN_ROOM_PAD_Y := 0.25


static func plan(pmeta: Dictionary, box_room := false, extra_rooms: Array = []) -> Dictionary:
	var rooms := PackedFloat32Array()
	var room_win := PackedByteArray()
	var no_room_cull := OS.get_cmdline_user_args().has("--no-room-cull")
	var room_list: Array = pmeta.get("rooms", [])
	# Hollow Xanadu / Qiblai JS kit buildings expose per-room footprints through XaRooms (extra_rooms);
	# otherwise box_room takes lighting.interiorBox as one enclosed room.
	var lm0: Dictionary = pmeta.get("lighting", {})
	var is_box := false
	if room_list.is_empty() and not extra_rooms.is_empty():
		room_list = extra_rooms
	elif room_list.is_empty() and box_room and bool(lm0.get("enclosed", false)) and lm0.get("interiorBox") is Array:
		room_list = [{"box": lm0["interiorBox"], "enclosed": true}]
		is_box = true
	for r_v: Variant in room_list:
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		if not bool(r.get("enclosed", true)):
			continue
		var b: Array = r.get("box", [])
		if b.size() < 6:
			continue
		var x0 := minf(float(b[0]), float(b[3]))
		var x1 := maxf(float(b[0]), float(b[3]))
		var y0 := minf(float(b[1]), float(b[4]))
		var y1 := maxf(float(b[1]), float(b[4]))
		var z0 := minf(float(b[2]), float(b[5]))
		var z1 := maxf(float(b[2]), float(b[5]))
		if x1 - x0 < 0.3 or y1 - y0 < 0.3 or z1 - z0 < 0.3:
			continue
		rooms.append_array(PackedFloat32Array([x0, y0, z0, x1, y1, z1]))
		room_win.append(1 if (no_room_cull or bool(r.get("force_win", false))) else 0)
	if rooms.is_empty():
		return {}
	var nr := rooms.size() / 6
	# the portals: [px, py, pz, out_x, out_z, half_w, h, depth_out, is_door]
	var zones := PackedFloat32Array()
	var lmeta: Dictionary = pmeta.get("lighting", {})
	var raw_portals: Array = lmeta.get("portals", [])
	for pd_v: Variant in raw_portals:
		if not (pd_v is Dictionary):
			continue
		var pd: Dictionary = pd_v
		var kind := str(pd.get("kind", ""))
		if not (kind in ["door", "arch", "gate", "window"]):
			continue
		var pa: Array = pd.get("pos", [])
		if pa.size() < 3:
			continue
		var px := float(pa[0])
		var py := float(pa[1])
		var pz := float(pa[2])
		var ph := float(pd.get("h", 2.2))
		var yaw := float(pd.get("yaw", 0.0))
		var is_door := kind != "window"
		zones.append_array(PackedFloat32Array([px, py, pz, sin(yaw), cos(yaw),
			float(pd.get("w", 1.2)) * 0.5 + DOOR_PAD, ph, DOOR_OUT if is_door else WIN_OUT,
			1.0 if is_door else 0.0]))
		# Windows and open arches/gates expose a room to the outside; closed solid doors do not.
		if kind in ["window", "arch", "gate"]:
			for ri in nr:
				var o := ri * 6
				if px >= rooms[o] - WIN_ROOM_PAD_XZ and px <= rooms[o + 3] + WIN_ROOM_PAD_XZ \
						and pz >= rooms[o + 2] - WIN_ROOM_PAD_XZ and pz <= rooms[o + 5] + WIN_ROOM_PAD_XZ \
						and py + ph >= rooms[o + 1] - WIN_ROOM_PAD_Y and py <= rooms[o + 4] + WIN_ROOM_PAD_Y:
					room_win[ri] = 1
	if is_box and raw_portals.is_empty():
		room_win[0] = 1
	return {"rooms": rooms, "room_win": room_win, "zones": zones, "nr": nr, "box": is_box}


## each room's ceiling grid: the lowest downward face over each cell above (y1 - 0.3), else y1. A box room (a JS kit's
## interiorBox, which spans a whole building) gets a cover grid instead: the highest downward face over each cell, so
## a point is inside only under a roof (a roof terrace or a setback's walls in the box stay outside)
static func prepare(ctx: Dictionary, all_arrays: Array, glass_arrays: Array = []) -> void:
	if ctx.is_empty():
		return
	var rooms: PackedFloat32Array = ctx["rooms"]
	var nr := int(ctx["nr"])
	# every room's grid in one flat array (a Packed array held in an Array is copied on write): room ri's cells from
	# offs[ri], dims[ri] = (nx, nz), cell (i, j) at offs[ri] + i * nz + j
	var g := PackedFloat32Array()
	var offs := PackedInt32Array()
	var dims: Array = []
	var box := bool(ctx.get("box", false))
	var unset := -INF if box else INF
	for ri in nr:
		var o := ri * 6
		var nx := maxi(1, ceili((rooms[o + 3] - rooms[o]) / CELL))
		var nz := maxi(1, ceili((rooms[o + 5] - rooms[o + 2]) / CELL))
		offs.append(g.size())
		dims.append(Vector2i(nx, nz))
		var at := g.size()
		g.resize(at + nx * nz)
		for k in nx * nz:
			g[at + k] = unset
	for arr_v: Variant in all_arrays:
		var arr: Array = arr_v
		if arr.is_empty() or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
			continue
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
		var IX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var nt := IX.size() / 3 if IX.size() > 0 else V.size() / 3
		var has_n := N.size() == V.size()
		for t in nt:
			var i0 := IX[t * 3] if IX.size() > 0 else t * 3
			var i1 := IX[t * 3 + 1] if IX.size() > 0 else t * 3 + 1
			var i2 := IX[t * 3 + 2] if IX.size() > 0 else t * 3 + 2
			var a := V[i0]
			var b := V[i1]
			var c := V[i2]
			var n := (N[i0] + N[i1] + N[i2]) if has_n else (c - a).cross(b - a)
			if n.y > -0.2 * n.length():
				continue
			var mnx := minf(a.x, minf(b.x, c.x))
			var mxx := maxf(a.x, maxf(b.x, c.x))
			var mnz := minf(a.z, minf(b.z, c.z))
			var mxz := maxf(a.z, maxf(b.z, c.z))
			var mxy := maxf(a.y, maxf(b.y, c.y))
			var den := (b.x - a.x) * (c.z - a.z) - (c.x - a.x) * (b.z - a.z)
			if absf(den) < 1e-9:
				continue
			for ri in nr:
				var o := ri * 6
				if mxx < rooms[o] or mnx > rooms[o + 3] or mxz < rooms[o + 2] or mnz > rooms[o + 5] \
						or mxy < (rooms[o + 1] + 0.5 if box else rooms[o + 4] - 0.3):
					continue
				var dm: Vector2i = dims[ri]
				var go := offs[ri]
				var cx := (rooms[o + 3] - rooms[o]) / float(dm.x)
				var cz := (rooms[o + 5] - rooms[o + 2]) / float(dm.y)
				var ia := clampi(floori((mnx - rooms[o]) / cx), 0, dm.x - 1)
				var ib := clampi(floori((mxx - rooms[o]) / cx), 0, dm.x - 1)
				var ja := clampi(floori((mnz - rooms[o + 2]) / cz), 0, dm.y - 1)
				var jb := clampi(floori((mxz - rooms[o + 2]) / cz), 0, dm.y - 1)
				for ii in range(ia, ib + 1):
					var px := rooms[o] + (float(ii) + 0.5) * cx
					for jj in range(ja, jb + 1):
						var pz := rooms[o + 2] + (float(jj) + 0.5) * cz
						var u := ((px - a.x) * (c.z - a.z) - (c.x - a.x) * (pz - a.z)) / den
						var w := ((b.x - a.x) * (pz - a.z) - (px - a.x) * (b.z - a.z)) / den
						if u < -0.02 or w < -0.02 or u + w > 1.02:
							continue
						var hy := a.y + u * (b.y - a.y) + w * (c.y - a.y)
						if box:
							if hy > rooms[o + 1] + 0.5 and hy > g[go + ii * dm.y + jj]:
								g[go + ii * dm.y + jj] = hy
						elif hy > rooms[o + 4] - 0.3 and hy < g[go + ii * dm.y + jj]:
							g[go + ii * dm.y + jj] = hy
	for ri in nr:
		if box:
			continue   # a cell no roof covers stays -INF: nothing over it is inside
		var top := rooms[ri * 6 + 4]
		var dm2: Vector2i = dims[ri]
		for k in dm2.x * dm2.y:
			var v := g[offs[ri] + k]
			g[offs[ri] + k] = top if v == INF else maxf(top, v)
	ctx["ceil"] = g
	ctx["offs"] = offs
	ctx["dims"] = dims
	if not glass_arrays.is_empty() and ctx.has("room_win"):
		var rw: PackedByteArray = ctx["room_win"]
		for garr_v: Variant in glass_arrays:
			var garr: Array = garr_v
			if garr.is_empty() or not (garr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var GV: PackedVector3Array = garr[Mesh.ARRAY_VERTEX]
			for gv: Vector3 in GV:
				for ri in nr:
					if rw[ri] != 0:
						continue
					var o := ri * 6
					if gv.x >= rooms[o] - WIN_ROOM_PAD_XZ and gv.x <= rooms[o + 3] + WIN_ROOM_PAD_XZ \
							and gv.z >= rooms[o + 2] - WIN_ROOM_PAD_XZ and gv.z <= rooms[o + 5] + WIN_ROOM_PAD_XZ \
							and gv.y >= rooms[o + 1] - WIN_ROOM_PAD_Y and gv.y <= rooms[o + 4] + WIN_ROOM_PAD_Y:
						rw[ri] = 1
		ctx["room_win"] = rw


## classifies a face (middle c, normal n): 0 = exterior ("ex"), 1 = windowed interior or portal reveal ("in"),
## 2 = windowless enclosed interior ("blind")
static func _classify_in(ctx: Dictionary, c: Vector3, n: Vector3) -> int:
	var rooms: PackedFloat32Array = ctx["rooms"]
	var nr := int(ctx["nr"])
	var box := bool(ctx.get("box", false))
	var rw: PackedByteArray = ctx.get("room_win", PackedByteArray())
	var has_rw := rw.size() == nr
	var saw_blind := false
	var saw_win := false
	for ri in nr:
		if box:
			break   # a box room: by the point it looks at, under the cover (below)
		var o := ri * 6
		if c.x >= rooms[o] - A_IN and c.x <= rooms[o + 3] + A_IN and c.y >= rooms[o + 1] - A_IN and c.y <= rooms[o + 4] + A_IN \
				and c.z >= rooms[o + 2] - A_IN and c.z <= rooms[o + 5] + A_IN:
			if not has_rw or rw[ri] != 0:
				saw_win = true
			else:
				saw_blind = true
	if saw_win:
		return 1
	var q := c + n * Q_STEP
	var grid: PackedFloat32Array = ctx["ceil"]
	var offs: PackedInt32Array = ctx["offs"]
	var dims: Array = ctx["dims"]
	for ri in nr:
		var o := ri * 6
		if q.x < rooms[o] - Q_PAD or q.x > rooms[o + 3] + Q_PAD or q.z < rooms[o + 2] - Q_PAD or q.z > rooms[o + 5] + Q_PAD \
				or q.y < rooms[o + 1] - Q_PAD:
			continue
		var dm: Vector2i = dims[ri]
		var ii := clampi(floori((q.x - rooms[o]) / (rooms[o + 3] - rooms[o]) * dm.x), 0, dm.x - 1)
		var jj := clampi(floori((q.z - rooms[o + 2]) / (rooms[o + 5] - rooms[o + 2]) * dm.y), 0, dm.y - 1)
		var inside_r := false
		if box:
			if q.y <= rooms[o + 4] + Q_PAD and q.y < grid[offs[ri] + ii * dm.y + jj] + 0.05:
				inside_r = true
		elif q.y <= grid[offs[ri] + ii * dm.y + jj] + Q_PAD:
			inside_r = true
		if inside_r:
			if not has_rw or rw[ri] != 0:
				return 1
			saw_blind = true
	# Doorway thresholds, frames and window sills stay in "in" (1) so exterior thresholds never disappear when outside a blind room
	if in_opening(ctx, c, n):
		return 1
	if saw_blind:
		return 2
	return 0


## does a piece (its middle c, its normal n) look into a room?
static func _is_in(ctx: Dictionary, c: Vector3, n: Vector3) -> bool:
	return _classify_in(ctx, c, n) != 0


## does a piece (its middle c, its normal n) belong to an opening: a door's reveals, head and threshold out to its apron,
## a window's reveals and sill (kept with the inside: the lamps' light through the opening falls there)
static func in_opening(ctx: Dictionary, c: Vector3, n: Vector3) -> bool:
	var zones: PackedFloat32Array = ctx["zones"]
	for zi in zones.size() / 9:
		var o := zi * 9
		var ox := zones[o + 3]
		var oz := zones[o + 4]
		var dy := c.y - zones[o + 1]
		if dy < -0.6 or dy > zones[o + 6] + 0.5:
			continue
		var dx := c.x - zones[o]
		var dz := c.z - zones[o + 2]
		var zr := zones[o + 5] + zones[o + 7] + 1.0
		if absf(dx) > zr or absf(dz) > zr:
			continue
		if n.x * ox + n.z * oz > 0.7:
			continue   # the wall's own outer face round the opening
		var along := dx * ox + dz * oz
		var across := dx * oz - dz * ox
		if absf(across) > zones[o + 5] or along < -1.0 or along > zones[o + 7]:
			continue
		if n.y > 0.5:
			if dy >= -0.6 and dy <= (0.6 if zones[o + 8] > 0.5 else 0.3):
				return true   # the threshold, the steps, the apron, a sill
		elif dy >= -0.15 and dy <= zones[o + 6] + 0.5:
			return true       # the reveals, a head's soffit, the frame
	return false


## the planes that may cut a triangle (its bounds lo..hi, its normal n): each room's six faces near it, and the sides and
## the outer end of a door's threshold under an upward face; only those that cross the triangle (a, b, c). [normal,
## offset] pairs
static func _planes(ctx: Dictionary, a: Vector3, b: Vector3, c: Vector3, lo: Vector3, hi: Vector3, n: Vector3) -> Array:
	var out: Array = []
	var rooms: PackedFloat32Array = ctx["rooms"]
	for ri in int(ctx["nr"]):
		var o := ri * 6
		var m := Q_STEP + 0.2
		if hi.x < rooms[o] - m or lo.x > rooms[o + 3] + m or hi.y < rooms[o + 1] - m or lo.y > rooms[o + 4] + m \
				or hi.z < rooms[o + 2] - m or lo.z > rooms[o + 5] + m:
			continue
		for ax in 3:
			for side in 2:
				var d := rooms[o + ax + side * 3]
				if lo[ax] < d - EPS and hi[ax] > d + EPS:
					out.append([Vector3.RIGHT if ax == 0 else (Vector3.UP if ax == 1 else Vector3.BACK), d])
	if n.y > 0.5 and bool(ctx.get("box", false)):
		# a box room's floor slab that runs on out under the sky (a roof terrace round a setback): cut where the cover ends
		var grid: PackedFloat32Array = ctx["ceil"]
		var offs: PackedInt32Array = ctx["offs"]
		var dims: Array = ctx["dims"]
		var level := (lo.y + hi.y) * 0.5 + Q_STEP - 0.05
		for ri in int(ctx["nr"]):
			var o := ri * 6
			if hi.x < rooms[o] or lo.x > rooms[o + 3] or hi.z < rooms[o + 2] or lo.z > rooms[o + 5]:
				continue
			var dm: Vector2i = dims[ri]
			var go := offs[ri]
			var cx := (rooms[o + 3] - rooms[o]) / float(dm.x)
			var cz := (rooms[o + 5] - rooms[o + 2]) / float(dm.y)
			var ia := clampi(floori((lo.x - rooms[o]) / cx), 0, dm.x - 1)
			var ib := clampi(floori((hi.x - rooms[o]) / cx), 0, dm.x - 1)
			var ja := clampi(floori((lo.z - rooms[o + 2]) / cz), 0, dm.y - 1)
			var jb := clampi(floori((hi.z - rooms[o + 2]) / cz), 0, dm.y - 1)
			for ii in range(ia, ib):
				for jj in range(ja, jb + 1):
					if (grid[go + ii * dm.y + jj] > level) != (grid[go + (ii + 1) * dm.y + jj] > level):
						out.append([Vector3.RIGHT, rooms[o] + float(ii + 1) * cx])
						break
			for jj in range(ja, jb):
				for ii in range(ia, ib + 1):
					if (grid[go + ii * dm.y + jj] > level) != (grid[go + ii * dm.y + jj + 1] > level):
						out.append([Vector3.BACK, rooms[o + 2] + float(jj + 1) * cz])
						break
	if n.y > 0.5:
		var zones: PackedFloat32Array = ctx["zones"]
		for zi in zones.size() / 9:
			var o := zi * 9
			if zones[o + 8] < 0.5:
				continue
			var p := Vector3(zones[o], zones[o + 1], zones[o + 2])
			if hi.y < p.y - 0.6 or lo.y > p.y + 0.6:
				continue
			var reach := zones[o + 7] + zones[o + 5]
			if hi.x < p.x - reach or lo.x > p.x + reach or hi.z < p.z - reach or lo.z > p.z + reach:
				continue
			var ov := Vector3(zones[o + 3], 0.0, zones[o + 4])
			var sv := Vector3(zones[o + 4], 0.0, -zones[o + 3])
			for pl: Array in [[sv, sv.dot(p) - zones[o + 5]], [sv, sv.dot(p) + zones[o + 5]], [ov, ov.dot(p) + zones[o + 7]]]:
				var pn: Vector3 = pl[0]
				var sa := a.dot(pn) - float(pl[1])
				var sb := b.dot(pn) - float(pl[1])
				var sc := c.dot(pn) - float(pl[1])
				if minf(sa, minf(sb, sc)) < -EPS and maxf(sa, maxf(sb, sc)) > EPS:
					out.append(pl)
	return out


## a convex polygon (positions P, barycentrics B) cut by a plane: [front, back], each [P, B] or [] when nothing is there
static func _cut(P: PackedVector3Array, B: PackedVector3Array, pn: Vector3, pd: float) -> Array:
	var s := PackedFloat32Array()
	s.resize(P.size())
	var pos := false
	var neg := false
	for i in P.size():
		s[i] = P[i].dot(pn) - pd
		if s[i] > EPS:
			pos = true
		elif s[i] < -EPS:
			neg = true
	if not (pos and neg):
		return []
	var FP := PackedVector3Array()
	var FB := PackedVector3Array()
	var KP := PackedVector3Array()
	var KB := PackedVector3Array()
	for i in P.size():
		var j := (i + 1) % P.size()
		var si := s[i]
		var sj := s[j]
		if si >= 0.0:
			FP.append(P[i]); FB.append(B[i])
		if si <= 0.0:
			KP.append(P[i]); KB.append(B[i])
		if (si > 0.0 and sj < 0.0) or (si < 0.0 and sj > 0.0):
			var t := si / (si - sj)
			var ip := P[i].lerp(P[j], t)
			var ib := B[i].lerp(B[j], t)
			FP.append(ip); FB.append(ib)
			KP.append(ip); KB.append(ib)
	var out: Array = []
	out.append([FP, FB] if FP.size() >= 3 else [])
	out.append([KP, KB] if KP.size() >= 3 else [])
	return out


static func split(ctx: Dictionary, arrays: Array) -> Dictionary:
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var IX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var has_n := N.size() == V.size()
	var nt := IX.size() / 3 if IX.size() > 0 else V.size() / 3
	# the fast ways out (perf): a surface nowhere near a room or an opening looks out whole; one well inside a room (not a
	# box room's, which also asks for a roof over it) looks in whole
	if V.size() > 0:
		var slo := V[0]
		var shi := V[0]
		for v in V:
			slo = slo.min(v)
			shi = shi.max(v)
		var reach := Q_STEP + Q_PAD + A_IN + 0.25
		var near := false
		var near_zone := false
		var whole_in := false
		var whole_win := false
		var whole_blind := false
		var rooms: PackedFloat32Array = ctx["rooms"]
		var rw: PackedByteArray = ctx.get("room_win", PackedByteArray())
		var has_rw := rw.size() == int(ctx["nr"])
		for ri in int(ctx["nr"]):
			var o := ri * 6
			if not (shi.x < rooms[o] - reach or slo.x > rooms[o + 3] + reach or shi.y < rooms[o + 1] - reach \
					or slo.y > rooms[o + 4] + reach or shi.z < rooms[o + 2] - reach or slo.z > rooms[o + 5] + reach):
				near = true
				if not has_rw or rw[ri] != 0:
					whole_win = true
				else:
					whole_blind = true
			if not bool(ctx.get("box", false)) and slo.x >= rooms[o] and shi.x <= rooms[o + 3] and slo.y >= rooms[o + 1] \
					and shi.y <= rooms[o + 4] and slo.z >= rooms[o + 2] and shi.z <= rooms[o + 5]:
				whole_in = true
		var zones: PackedFloat32Array = ctx["zones"]
		for zi in zones.size() / 9:
			var o := zi * 9
			var zr := zones[o + 5] + zones[o + 7] + 1.0
			if not (shi.x < zones[o] - zr or slo.x > zones[o] + zr or shi.z < zones[o + 2] - zr or slo.z > zones[o + 2] + zr \
					or shi.y < zones[o + 1] - 1.0 or slo.y > zones[o + 1] + zones[o + 6] + 1.0):
				near = true
				near_zone = true
		if whole_in and not (whole_win and whole_blind) and not (whole_blind and near_zone):
			if whole_blind and not whole_win:
				return {"in": [], "ex": [], "blind": arrays, "n_in": 0, "n_ex": 0, "n_blind": nt, "cut": 0}
			return {"in": arrays, "ex": [], "blind": [], "n_in": nt, "n_ex": 0, "n_blind": 0, "cut": 0}
		if not near:
			return {"in": [], "ex": arrays, "blind": [], "n_in": 0, "n_ex": nt, "n_blind": 0, "cut": 0}
	# a surface whose vertices carry anything this does not interpolate is classed triangle by triangle, uncut
	var can_cut := true
	for k in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if k < arrays.size() and arrays[k] != null and _vsize(arrays[k]) != 0:
			can_cut = false
	# new vertices made by the cuts: [i0, i1, i2, barycentric]
	var nv_src: Array = []
	var idx_in := PackedInt32Array()
	var idx_ex := PackedInt32Array()
	var idx_blind := PackedInt32Array()
	var n_cut := 0
	var base_n := V.size()
	for t in nt:
		var i0 := IX[t * 3] if IX.size() > 0 else t * 3
		var i1 := IX[t * 3 + 1] if IX.size() > 0 else t * 3 + 1
		var i2 := IX[t * 3 + 2] if IX.size() > 0 else t * 3 + 2
		var a := V[i0]
		var b := V[i1]
		var c := V[i2]
		var n := (N[i0] + N[i1] + N[i2]) if has_n else (c - a).cross(b - a)
		n = n.normalized() if n.length_squared() > 1e-12 else Vector3.UP
		var lo := Vector3(minf(a.x, minf(b.x, c.x)), minf(a.y, minf(b.y, c.y)), minf(a.z, minf(b.z, c.z)))
		var hi := Vector3(maxf(a.x, maxf(b.x, c.x)), maxf(a.y, maxf(b.y, c.y)), maxf(a.z, maxf(b.z, c.z)))
		var ext := hi - lo
		var pieces: Array = []
		var pls: Array = _planes(ctx, a, b, c, lo, hi, n) if can_cut and maxf(ext.x, maxf(ext.y, ext.z)) >= SPLIT_MIN else []
		if not pls.is_empty():
			pieces = [[PackedVector3Array([a, b, c]), PackedVector3Array([Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)])]]
			for pl_v: Variant in pls:
				var pl: Array = pl_v
				var nxt: Array = []
				for pc_v: Variant in pieces:
					var pc: Array = pc_v
					var cut := _cut(pc[0], pc[1], pl[0], float(pl[1]))
					if cut.is_empty():
						nxt.append(pc)
					else:
						for half: Variant in cut:
							if not (half as Array).is_empty():
								nxt.append(half)
				pieces = nxt
		if pieces.size() <= 1:
			var cls := _classify_in(ctx, (a + b + c) / 3.0, n)
			if cls == 1:
				idx_in.append(i0); idx_in.append(i1); idx_in.append(i2)
			elif cls == 2:
				idx_blind.append(i0); idx_blind.append(i1); idx_blind.append(i2)
			else:
				idx_ex.append(i0); idx_ex.append(i1); idx_ex.append(i2)
			continue
		n_cut += 1
		for pc_v: Variant in pieces:
			var PP: PackedVector3Array = (pc_v as Array)[0]
			var BB: PackedVector3Array = (pc_v as Array)[1]
			var cen := Vector3.ZERO
			for p in PP:
				cen += p
			cen /= float(PP.size())
			var ids := PackedInt32Array()
			for k in PP.size():
				var bw := BB[k]
				if bw.x > 0.99999:
					ids.append(i0)
				elif bw.y > 0.99999:
					ids.append(i1)
				elif bw.z > 0.99999:
					ids.append(i2)
				else:
					ids.append(base_n + nv_src.size())
					nv_src.append([i0, i1, i2, bw])
			var cls2 := _classify_in(ctx, cen, n)
			for k in range(1, ids.size() - 1):
				if cls2 == 1:
					idx_in.append(ids[0]); idx_in.append(ids[k]); idx_in.append(ids[k + 1])
				elif cls2 == 2:
					idx_blind.append(ids[0]); idx_blind.append(ids[k]); idx_blind.append(ids[k + 1])
				else:
					idx_ex.append(ids[0]); idx_ex.append(ids[k]); idx_ex.append(ids[k + 1])
	var ext_arrays := arrays
	if not nv_src.is_empty():
		ext_arrays = _extend(arrays, nv_src)
	return {
		"in": _compact(ext_arrays, idx_in) if idx_in.size() > 0 else [],
		"ex": _compact(ext_arrays, idx_ex) if idx_ex.size() > 0 else [],
		"blind": _compact(ext_arrays, idx_blind) if idx_blind.size() > 0 else [],
		"n_in": idx_in.size() / 3, "n_ex": idx_ex.size() / 3, "n_blind": idx_blind.size() / 3, "cut": n_cut,
	}


## the arrays with the cuts' new vertices appended (each interpolated in its triangle)
static func _extend(arrays: Array, nv_src: Array) -> Array:
	var out := arrays.duplicate()
	var V: PackedVector3Array = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var has_n: bool = arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array and (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size() == (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var N: PackedVector3Array = (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if has_n else PackedVector3Array()
	var nv0 := V.size()
	var has_t: bool = arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv0 * 4
	var T: PackedFloat32Array = (arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate() if has_t else PackedFloat32Array()
	var has_c: bool = arrays[Mesh.ARRAY_COLOR] is PackedColorArray and (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).size() == nv0
	var C: PackedColorArray = (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate() if has_c else PackedColorArray()
	var has_u: bool = arrays[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == nv0
	var U: PackedVector2Array = (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate() if has_u else PackedVector2Array()
	var has_u2: bool = arrays[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == nv0
	var U2: PackedVector2Array = (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).duplicate() if has_u2 else PackedVector2Array()
	for s_v: Variant in nv_src:
		var s: Array = s_v
		var i0: int = s[0]
		var i1: int = s[1]
		var i2: int = s[2]
		var w: Vector3 = s[3]
		V.append(V[i0] * w.x + V[i1] * w.y + V[i2] * w.z)
		if has_n:
			var nn := N[i0] * w.x + N[i1] * w.y + N[i2] * w.z
			N.append(nn.normalized() if nn.length_squared() > 1e-12 else N[i0])
		if has_t:
			var tv := Vector3(T[i0 * 4], T[i0 * 4 + 1], T[i0 * 4 + 2]) * w.x + Vector3(T[i1 * 4], T[i1 * 4 + 1], T[i1 * 4 + 2]) * w.y \
				+ Vector3(T[i2 * 4], T[i2 * 4 + 1], T[i2 * 4 + 2]) * w.z
			tv = tv.normalized() if tv.length_squared() > 1e-12 else Vector3(T[i0 * 4], T[i0 * 4 + 1], T[i0 * 4 + 2])
			T.append_array(PackedFloat32Array([tv.x, tv.y, tv.z, T[i0 * 4 + 3]]))
		if has_c:
			C.append(C[i0] * w.x + C[i1] * w.y + C[i2] * w.z)
		if has_u:
			U.append(U[i0] * w.x + U[i1] * w.y + U[i2] * w.z)
		if has_u2:
			U2.append(U2[i0] * w.x + U2[i1] * w.y + U2[i2] * w.z)
	out[Mesh.ARRAY_VERTEX] = V
	if has_n:
		out[Mesh.ARRAY_NORMAL] = N
	if has_t:
		out[Mesh.ARRAY_TANGENT] = T
	if has_c:
		out[Mesh.ARRAY_COLOR] = C
	if has_u:
		out[Mesh.ARRAY_TEX_UV] = U
	if has_u2:
		out[Mesh.ARRAY_TEX_UV2] = U2
	return out


## the vertices one part uses, renumbered, with its index
static func _compact(arrays: Array, idx: PackedInt32Array) -> Array:
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nv := V.size()
	var remap := PackedInt32Array()
	remap.resize(nv)
	remap.fill(-1)
	var order := PackedInt32Array()
	var nidx := PackedInt32Array()
	nidx.resize(idx.size())
	for k in idx.size():
		var i := idx[k]
		if remap[i] < 0:
			remap[i] = order.size()
			order.append(i)
		nidx[k] = remap[i]
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	for a_i in Mesh.ARRAY_MAX:
		var src: Variant = arrays[a_i] if a_i < arrays.size() else null
		if a_i == Mesh.ARRAY_INDEX:
			out[a_i] = nidx
			continue
		if src == null:
			continue
		if src is PackedVector3Array and (src as PackedVector3Array).size() == nv:
			var s3: PackedVector3Array = src
			var d3 := PackedVector3Array()
			d3.resize(order.size())
			for k in order.size():
				d3[k] = s3[order[k]]
			out[a_i] = d3
		elif src is PackedVector2Array and (src as PackedVector2Array).size() == nv:
			var s2: PackedVector2Array = src
			var d2 := PackedVector2Array()
			d2.resize(order.size())
			for k in order.size():
				d2[k] = s2[order[k]]
			out[a_i] = d2
		elif src is PackedColorArray and (src as PackedColorArray).size() == nv:
			var sc: PackedColorArray = src
			var dc := PackedColorArray()
			dc.resize(order.size())
			for k in order.size():
				dc[k] = sc[order[k]]
			out[a_i] = dc
		elif src is PackedFloat32Array and (src as PackedFloat32Array).size() == nv * 4:
			var sf: PackedFloat32Array = src
			var df := PackedFloat32Array()
			df.resize(order.size() * 4)
			for k in order.size():
				for e in 4:
					df[k * 4 + e] = sf[order[k] * 4 + e]
			out[a_i] = df
		elif _vsize(src) == 0:
			continue
		else:
			# an array kind not renumbered here (never in the native packs): the part keeps the whole surface's arrays
			var whole := arrays.duplicate()
			whole[Mesh.ARRAY_INDEX] = idx
			return whole
	return out


## a Packed array's size (-1 for anything else)
static func _vsize(v: Variant) -> int:
	if v is PackedByteArray:
		return (v as PackedByteArray).size()
	if v is PackedFloat32Array:
		return (v as PackedFloat32Array).size()
	if v is PackedInt32Array:
		return (v as PackedInt32Array).size()
	if v is PackedVector3Array:
		return (v as PackedVector3Array).size()
	if v is PackedVector2Array:
		return (v as PackedVector2Array).size()
	if v is PackedColorArray:
		return (v as PackedColorArray).size()
	return -1


## a point in an enclosed room's box (pad m wider): `rooms` is plan()'s ctx or a piece's meta "rooms"
static func in_room(rooms_src: Variant, p: Vector3, pad := 0.35) -> bool:
	var rooms := PackedFloat32Array()
	if rooms_src is Dictionary:
		rooms = (rooms_src as Dictionary).get("rooms", PackedFloat32Array())
	elif rooms_src is PackedFloat32Array:
		rooms = rooms_src
	for ri in rooms.size() / 6:
		var o := ri * 6
		if p.x >= rooms[o] - pad and p.x <= rooms[o + 3] + pad and p.y >= rooms[o + 1] - pad and p.y <= rooms[o + 4] + pad \
				and p.z >= rooms[o + 2] - pad and p.z <= rooms[o + 5] + pad:
			return true
	return false
