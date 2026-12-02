class_name KRuin
extends Node3D
## An Ancient ruin that can come down (biomes/ancientsvalley/PLAN.md section 15, "Weak floors"; the owner: "some will collapse
## under too much force", "the more wrecked ones might have a collapsing floor hazard"). A building of storeys: each storey's
## floor in pieces (convex polygons at a height), flights between them (sloped strips), and the route up (the points a walker
## takes from the door to each floor). Some pieces are weak: cracked, sagging, darker. A walker standing on one for half a
## second brings it down (the page's rule): the piece falls, and the walker drops to the storey below. The whole building has
## an integrity: blasts wear it down by distance, and at none it comes down, the floors from the top, the columns toppling,
## the walls falling out, crushing whoever is under the debris. What comes down stays as rubble (a `rubble` hazard record:
## hard going, KHazardSet.path).
##
## Two ways to make one:
##   build(spec, hazards)        a small ruin of its own: a grid of pieces each storey on columns, broken ground walls, ramps
##                               switching up the outside (spec: at, w, d, storeys, storey_h, seed, weak, hp, nx, nz)
##   from_climb(rec, hazards)    one of the Ancient's Valley's open towers as the page made it: AV.climb's floors, plates
##                               (each piece's polygon and weak flag), landings, flights and route, the door's approach
##                               (biomes/ancientsvalley/src/41c-av-lobbies.js; godot/tools/valley_climbs.js writes them to
##                               godot/data/valley/climbs.json). Its skin is drawn as a ring of columns (the metropolis kit's
##                               shells are not ported)
##
## Each weak piece is a hazard record (kind `collapse`, subtle: KHazardSet.notice spots it by perception; known, a path
## steps round it), so a side that has seen the cracks walks round them.
##
##   r.floor_at(x, z, feet_y)       the highest standing surface under the feet (a step up of STEP at most), -INF for none
##   r.load_at(feet, dt, mass)      a walker's weight on a piece this step (a weak one gives way after its give_s)
##   r.way(from, to_y)              the route's points from a point to another height (the door, the stair, the floors)
##   r.damage(at, radius, force), r.collapse(from), r.step(dt)
##   signal piece_fell(piece), crushed(at: Vector3, radius: float, damage: float), collapsed()

signal piece_fell(piece: Dictionary)
signal crushed(at: Vector3, radius: float, damage: float)
signal collapsed()

const STEP := 0.7              # the highest step up a walker takes (core/host's stand)
const GIVE_S := 0.5            # the page's half a second: a weak piece of three cracks; give_s(n) for n cracks
const SAG := 0.12              # how far a weak piece sags
const CRACK_C := Color(0.05, 0.045, 0.04)


## how long a weak piece of n cracks holds a walker: 1.4 s at one crack, 0.5 at three, 0.35 at six
static func give_s(n: int) -> float:
	return clampf(1.4 / (1.0 + 0.9 * float(maxi(n, 1) - 1)), 0.3, 1.4)


## how hidden a weak piece of n cracks is (KHazardSet.subtlety): the more it is cracked, the plainer it is to see
static func subtle_of(n: int) -> float:
	return clampf(0.55 - 0.06 * float(n), 0.15, 0.55)
const THICK := 0.28            # a floor's thickness
const RAMP_W := 2.0
const GRAVITY := 9.8
const KRandT := preload("res://tests/rand/krand.gd")

var id := "ruin"
var w := 12.0                  # the footprint's extent (a climb's: the skin's diameter at the ground)
var d := 9.0
var storeys := 2
var storey_h := 3.4
var floor_ys: Array = []       # each storey's floor height (local), the ground's first
var seed_v := 1
var hp := 100.0
var hp_max := 100.0
var down := false
var pieces: Array = []         # [{id, pts (PackedVector2Array, local x z), y, weak, storey, state (intact, falling, rubble), load_t, node, c, x0, x1, z0, z1}]
var ramps: Array = []          # flights: [{a, b (local Vector3: the strip's centre line, foot to head), w, node, x0, x1, z0, z1}]
var route: Array = []          # the way up, local Vector3s, from the door (or the ground) to the top floor, rising
var columns: Array = []        # [MeshInstance3D]
var walls: Array = []          # [MeshInstance3D]
var hazards: KHazardSet = null
var _falling: Array = []       # [{node, vel, spin, land_y, piece?}]
var _mat: StandardMaterial3D = null
var _weak_mat: StandardMaterial3D = null
var _rubble_id := ""


func _h(i: int, salt: int) -> float:
	return KRandT.unit(KRandT.hash_ints(KRandT.child(seed_v, "ruin:" + id), [i, salt]))


static func _concrete(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var nt := NoiseTexture2D.new()
	var n := FastNoiseLite.new()
	n.frequency = 0.08
	nt.noise = n
	nt.seamless = true
	nt.width = 256
	nt.height = 256
	var g := Gradient.new()
	g.set_color(0, tint.darkened(0.25))
	g.set_color(1, tint.lightened(0.1))
	nt.color_ramp = g
	m.albedo_texture = nt
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(0.35, 0.35, 0.35)
	m.roughness = 0.95
	return m


func _materials() -> void:
	_mat = _concrete(Color(0.56, 0.53, 0.48))
	_weak_mat = _concrete(Color(0.36, 0.33, 0.3))


# ---- making one ------------------------------------------------------------------------------------------------------

func build(spec: Dictionary, hz: KHazardSet = null) -> KRuin:
	id = String(spec.get("id", "ruin"))
	position = spec.get("at", Vector3.ZERO)
	w = float(spec.get("w", 12.0))
	d = float(spec.get("d", 9.0))
	storeys = int(spec.get("storeys", 2))
	storey_h = float(spec.get("storey_h", 3.4))
	seed_v = int(spec.get("seed", 1))
	hp_max = float(spec.get("hp", 100.0))
	hp = hp_max
	hazards = hz
	_materials()
	var weak_share := float(spec.get("weak", 0.25))
	var nx := int(spec.get("nx", 3))
	var nz := int(spec.get("nz", 2))
	floor_ys = []
	for k in storeys + 1:
		floor_ys.append(float(k) * storey_h)
	# the ramps: along the front (-z) face to the first floor, along the back (+z) face to the second, and so on, each from
	# the floor below's edge to the next floor's (they switch back)
	route = []
	for k in storeys:
		var y0 := float(k) * storey_h
		var y1 := float(k + 1) * storey_h
		var run := minf((y1 - y0) / 0.42, w - 1.0)
		var front := k % 2 == 0
		var zm := -d * 0.5 - RAMP_W * 0.5 if front else d * 0.5 + RAMP_W * 0.5
		var xa := -w * 0.5 + 0.5 if front else w * 0.5 - 0.5
		var xb := xa + run if front else xa - run
		var fl := _flight(Vector3(xa, y0, zm), Vector3(xb, y1, zm), RAMP_W)
		var into := Vector3(0.0, 0.0, 1.0 if front else -1.0) * (RAMP_W * 0.5 + 0.8)
		if k == 0:
			route.append(fl["a"] - Vector3(1.0 if front else -1.0, 0.0, 0.0))
		route.append_array([fl["a"] + Vector3(0.3 if front else -0.3, 0.0, 0.0), fl["b"] - Vector3(0.3 if front else -0.3, 0.0, 0.0), fl["b"] + into])
	# the floors: a grid of pieces each storey (the ground storey's is the ground itself)
	var n_id := 0
	for k in range(1, storeys + 1):
		var y := float(k) * storey_h
		for i in nx:
			for j in nz:
				var x0 := -w * 0.5 + w * float(i) / nx
				var x1 := -w * 0.5 + w * float(i + 1) / nx
				var z0 := -d * 0.5 + d * float(j) / nz
				var z1 := -d * 0.5 + d * float(j + 1) / nz
				var pts := PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])
				# (where a ramp meets or leaves this floor is never weak: the way up survives a fall)
				var landing := false
				for fl2: Dictionary in ramps:
					for e: Vector3 in [fl2["a"], fl2["b"]]:
						if absf(e.y - y) < 0.01 and e.x >= x0 - 1.0 and e.x <= x1 + 1.0 and clampf(e.z, -d * 0.5, d * 0.5) >= z0 - 1.5 and clampf(e.z, -d * 0.5, d * 0.5) <= z1 + 1.5:
							landing = true
				_add_piece("%s:f%d:%d" % [id, k, n_id], pts, y, not landing and _h(n_id, 7) < weak_share, k)
				n_id += 1
	# the columns: at the corners and between the floor pieces, ground to the top
	var top := float(storeys) * storey_h
	for i in nx + 1:
		for j in nz + 1:
			var cx := -w * 0.5 + w * float(i) / nx
			var cz := -d * 0.5 + d * float(j) / nz
			var hgt := top * (0.55 + 0.45 * _h(i * 31 + j, 11)) if (i == 0 or j == 0 or i == nx or j == nz) else top
			columns.append(_box(Vector3(cx, hgt * 0.5, cz), Vector3(0.5, hgt, 0.5), _mat))
	# walls: the ground storey's sides, broken (a gap by hash in a bay, torn tops; the front's middle bay is the way in)
	for side in 4:
		var along_x := side < 2
		var L := w if along_x else d
		var n := nx if along_x else nz
		for b in n:
			if _h(side * 17 + b, 13) < 0.35 or (along_x and side == 0 and b == n / 2):
				continue
			var a0 := -L * 0.5 + L * float(b) / n + 0.35
			var a1 := -L * 0.5 + L * float(b + 1) / n - 0.35
			var hh := storey_h * (0.45 + 0.5 * _h(side * 17 + b, 19))
			var mid := (a0 + a1) * 0.5
			var off := (d * 0.5 if side == 1 else -d * 0.5) if along_x else (w * 0.5 if side == 3 else -w * 0.5)
			var pos := Vector3(mid, hh * 0.5, off) if along_x else Vector3(off, hh * 0.5, mid)
			var size := Vector3(a1 - a0, hh, 0.35) if along_x else Vector3(0.35, hh, a1 - a0)
			walls.append(_box(pos, size, _mat))
	return self


## one of the Valley's open towers, from a climbs.json record
func from_climb(rec: Dictionary, hz: KHazardSet = null, o: Dictionary = {}) -> KRuin:
	id = String(rec.get("id", "valley"))
	var T: Dictionary = rec["tower"]
	position = Vector3(float(T["x"]), float(T["y"]), float(T["z"])) + o.get("offset", Vector3.ZERO)
	# (the plan's frame: world = (x + u cos yaw - v sin yaw, z + u sin yaw + v cos yaw), Godot's turn about +y by -yaw)
	rotation.y = -float(T.get("yaw", 0.0))
	seed_v = int(o.get("seed", 401))
	hazards = hz
	hp_max = float(o.get("hp", 260.0))
	hp = hp_max
	_materials()
	var C: Dictionary = rec["climb"]
	floor_ys = []
	for f_v: Variant in C["floors"]:
		floor_ys.append(float(f_v["y"]))
	storeys = floor_ys.size() - 1
	storey_h = (floor_ys[floor_ys.size() - 1] - floor_ys[0]) / maxf(1.0, float(storeys))
	var sk0: Dictionary = (rec["skin"] as Array)[0]
	w = 2.0 * (float(sk0["r"]) if sk0.get("r") != null else float(sk0["hw"]))
	d = 2.0 * (float(sk0["r"]) if sk0.get("r") != null else float(sk0["hd"]))
	# the plates' pieces (the ground floor's too: the lobby, on the plinth), and the landings as pieces that never give way
	var n_id := 0
	for k in (C["plates"] as Array).size():
		for p_v: Variant in C["plates"][k]:
			var pts := PackedVector2Array()
			for q: Variant in p_v["pts"]:
				pts.append(Vector2(float(q[0]), float(q[1])))
			_add_piece("%s:f%d:%d" % [id, k, n_id], pts, float(p_v["y"]), bool(p_v.get("weak", false)), k)
			n_id += 1
	for l_v: Variant in C["landings"]:
		var pts2 := PackedVector2Array()
		for q2: Variant in l_v["pts"]:
			pts2.append(Vector2(float(q2[0]), float(q2[1])))
		_add_piece("%s:land%d" % [id, n_id], pts2, float(l_v["y"]), false, int(l_v["k"]), true)
		n_id += 1
	for fl_v: Variant in C["flights"]:
		var a: Array = fl_v["a"]
		var b: Array = fl_v["b"]
		_flight(Vector3(float(a[0]), float(a[2]), float(a[1])), Vector3(float(b[0]), float(b[2]), float(b[1])), float(fl_v["w"]))
	# the route: the door's approach (foot, head), the door, then the climb's own route up the stair
	route = []
	var ap: Dictionary = rec.get("approach", {})
	var inv := Transform3D(Basis(Vector3.UP, rotation.y), position).affine_inverse()
	if ap.get("a") is Array:
		for e: Variant in [ap["a"], ap["b"]]:
			route.append(inv * Vector3(float(e[0]), float(e[2]) + float(T["y"]), float(e[1])))
	var door: Dictionary = rec.get("door", {})
	if not door.is_empty():
		var dl := inv * Vector3(float(door["x"]), float(door["y"]), float(door["z"]))
		route.append(dl)
		route.append(dl * 0.8)                                   # (a few metres in, toward the stair)
	for q3: Variant in C["route"]:
		route.append(Vector3(float(q3[0]), float(q3[2]), float(q3[1])))
	# the skin as a ring of columns, ground to the ruin's top (the shell itself is the metropolis kit's, not ported)
	var top := float(C.get("skinTop", floor_ys[floor_ys.size() - 1]))
	var rr := w * 0.5 * 0.92
	var nc := clampi(int(TAU * rr / 7.0), 8, 28)
	for i in nc:
		var ang := TAU * float(i) / float(nc)
		var hgt := maxf(3.0, top * (0.5 + 0.5 * _h(i, 11)))
		columns.append(_box(Vector3(cos(ang) * rr, hgt * 0.5, sin(ang) * rr), Vector3(0.9, hgt, 0.9), _mat))
	return self


func _add_piece(pid: String, pts: PackedVector2Array, y: float, weak: bool, storey: int, landing: bool = false) -> Dictionary:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var c := Vector2.ZERO
	for q: Vector2 in pts:
		lo = lo.min(q)
		hi = hi.max(q)
		c += q
	c /= maxf(1.0, float(pts.size()))
	var pc := {"id": pid, "pts": pts, "y": y, "weak": weak, "storey": storey, "state": "intact", "load_t": 0.0, "landing": landing,
		"c": Vector3(c.x, y, c.y), "x0": lo.x, "x1": hi.x, "z0": lo.y, "z1": hi.y}
	# a weak piece's cracks: one to six, by hash; they set how long it holds and how plain it is to see
	var nc := 1 + int(_h(pieces.size(), 61) * 6.0) if weak else 0
	pc["cracks"] = mini(nc, 6)
	pc["give_s"] = give_s(int(pc["cracks"]))
	pc["node"] = _slab(pts, y, _weak_mat if weak else _mat, weak, int(pc["cracks"]))
	pieces.append(pc)
	if weak and hazards != null:
		var at := to_global(Vector3(c.x, y, c.y)) if is_inside_tree() else transform * Vector3(c.x, y, c.y)
		var shape := {"type": "poly", "pts": [], "h": 2.3, "y0": -0.4, "y1": 2.3}
		for q2: Vector2 in pts:
			(shape["pts"] as Array).append([q2.x - c.x, q2.y - c.y])
		hazards.add(KHazard.record(pid, at, {"kind": "collapse", "floor": true, "shape": shape,
			"tell": {"subtle": subtle_of(int(pc["cracks"])), "sign": "the floor is cracked and sags, darker than the rest"}}, -rotation.y))
	return pc


func _flight(a: Vector3, b: Vector3, fw: float) -> Dictionary:
	var fl := {"a": a, "b": b, "w": fw, "x0": minf(a.x, b.x) - fw * 0.5, "x1": maxf(a.x, b.x) + fw * 0.5, "z0": minf(a.z, b.z) - fw * 0.5, "z1": maxf(a.z, b.z) + fw * 0.5}
	var mi := MeshInstance3D.new()
	var dir := b - a
	var flat := Vector2(dir.x, dir.z)
	var bm := BoxMesh.new()
	bm.size = Vector3(dir.length(), THICK, fw)
	mi.mesh = bm
	mi.material_override = _mat
	mi.position = (a + b) * 0.5 - Vector3(0.0, THICK * 0.5, 0.0)
	mi.basis = Basis(Vector3.UP, -atan2(flat.y, flat.x)) * Basis(Vector3.BACK, atan2(dir.y, flat.length()))
	add_child(mi)
	fl["node"] = mi
	ramps.append(fl)
	return fl


func _box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


## a floor piece: its polygon extruded THICK down from y (a weak one sagging a little and leaning), its node at the
## polygon's centre so it can fall and turn about it
func _slab(pts: PackedVector2Array, y: float, mat: Material, weak: bool, cracks: int = 0) -> MeshInstance3D:
	var c := Vector2.ZERO
	for q: Vector2 in pts:
		c += q
	c /= maxf(1.0, float(pts.size()))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	var ccw := 0.0
	for i in n:
		ccw += pts[i].cross(pts[(i + 1) % n])
	var top := func(i: int) -> Vector3: return Vector3(pts[i].x - c.x, 0.0, pts[i].y - c.y)
	var bot := func(i: int) -> Vector3: return Vector3(pts[i].x - c.x, -THICK, pts[i].y - c.y)
	# (Godot's front faces wind clockwise seen from outside)
	for i in range(1, n - 1):
		var tri := [0, i, i + 1] if ccw > 0.0 else [0, i + 1, i]
		st.set_normal(Vector3.UP)
		for k: int in [tri[0], tri[1], tri[2]]:
			st.add_vertex(top.call(k))
		st.set_normal(Vector3.DOWN)
		for k: int in [tri[0], tri[2], tri[1]]:
			st.add_vertex(bot.call(k))
	for i in n:
		var j := (i + 1) % n
		var e := pts[j] - pts[i]
		var nrm := Vector3(e.y, 0.0, -e.x).normalized() * (1.0 if ccw > 0.0 else -1.0)
		st.set_normal(nrm)
		var quad := [top.call(i), top.call(j), bot.call(j), bot.call(i)] if ccw > 0.0 else [top.call(j), top.call(i), bot.call(i), bot.call(j)]
		for k2: int in [0, 2, 1, 0, 3, 2]:
			st.add_vertex(quad[k2])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.position = Vector3(c.x, y - (SAG if weak else 0.0), c.y)
	if weak:
		mi.rotation = Vector3(0.025 * (_h(pieces.size(), 3) - 0.5), 0.0, 0.03 * (_h(pieces.size(), 5) - 0.5))
	if weak and cracks > 0:
		var pts_c := PackedVector2Array()
		for q2: Vector2 in pts:
			pts_c.append(q2 - c)
		mi.add_child(_cracks(pts_c, cracks, pieces.size()))
	add_child(mi)
	return mi


# ---- standing on it ----------------------------------------------------------------------------------------------------

## the world to the ruin's frame, cached (a ruin does not move once built; `moved()` after moving one)
var _inv := Transform3D()
var _inv_ok := false
var _base_y := 0.0
var _grid: Dictionary = {}      # cell key -> [piece index]: the pieces whose bounds touch a GRID-metre cell
const GRID := 4.0


func moved() -> void:
	_inv_ok = false


func _xf_inv() -> Transform3D:
	# (in the tree it is cached; out of it, the node's own transform each time: a test builds ruins before the tree runs)
	if not is_inside_tree():
		_base_y = position.y
		return transform.affine_inverse()
	if not _inv_ok:
		_inv = global_transform.affine_inverse()
		_base_y = global_transform.origin.y
		_inv_ok = true
	return _inv


var _grid_n := -1


func _ensure_grid() -> void:
	if _grid_n == pieces.size():
		return
	_grid_n = pieces.size()
	_grid.clear()
	for i in pieces.size():
		var pc: Dictionary = pieces[i]
		for gx in range(int(floor(float(pc["x0"]) / GRID)), int(floor(float(pc["x1"]) / GRID)) + 1):
			for gz in range(int(floor(float(pc["z0"]) / GRID)), int(floor(float(pc["z1"]) / GRID)) + 1):
				var k := Vector2i(gx, gz)
				if not _grid.has(k):
					_grid[k] = []
				(_grid[k] as Array).append(i)
	# (each cell's pieces by height, lowest first, with their heights packed: a lookup finds the first storey under the
	# feet by a binary search and walks down from there, stopping at the first piece that holds the point)
	for k2: Variant in _grid:
		var ids: Array = _grid[k2]
		ids.sort_custom(func(a: int, b: int) -> bool: return _eff_y(pieces[a]) < _eff_y(pieces[b]))
		var ys := PackedFloat32Array()
		var ii := PackedInt32Array()
		for i2: int in ids:
			ys.append(_eff_y(pieces[i2]))
			ii.append(i2)
		_grid[k2] = [ys, ii]


static func _eff_y(pc: Dictionary) -> float:
	return float(pc["y"]) - (SAG if bool(pc["weak"]) else 0.0)


func _local(x: float, z: float, y: float = 0.0) -> Vector3:
	return _xf_inv() * Vector3(x, y, z)


func _world_y(ly: float) -> float:
	_xf_inv()
	return ly + _base_y


## the pieces whose bounds may hold local (x, z)
func _near_pieces(lx: float, lz: float) -> Array:
	_ensure_grid()
	var cell: Array = _grid.get(Vector2i(int(floor(lx / GRID)), int(floor(lz / GRID))), [])
	return Array(cell[1]) if not cell.is_empty() else []


static func _in_poly(P: PackedVector2Array, x: float, z: float) -> bool:
	var c := false
	var j := P.size() - 1
	for i in P.size():
		if (P[i].y > z) != (P[j].y > z) and x < (P[j].x - P[i].x) * (z - P[i].y) / (P[j].y - P[i].y) + P[i].x:
			c = not c
		j = i
	return c


## a flight's height at local (x, z), NAN off it
func _flight_y(fl: Dictionary, x: float, z: float) -> float:
	var a: Vector3 = fl["a"]
	var b: Vector3 = fl["b"]
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var L2 := ab.length_squared()
	if L2 < 1e-6:
		return NAN
	var t := Vector2(x - a.x, z - a.z).dot(ab) / L2
	if t < -0.02 or t > 1.02:
		return NAN
	var q := Vector2(a.x, a.z) + ab * clampf(t, 0.0, 1.0)
	if q.distance_to(Vector2(x, z)) > float(fl["w"]) * 0.5:
		return NAN
	return lerpf(a.y, b.y, clampf(t, 0.0, 1.0))


## the highest standing surface at world (x, z) at or under the feet (a step up of STEP at most); -INF where nothing of
## the ruin is under them
func floor_at(x: float, z: float, feet_y: float) -> float:
	var l := _local(x, z)
	var best := -INF
	var lim := feet_y + STEP - _world_y(0.0)
	_ensure_grid()
	var cell: Array = _grid.get(Vector2i(int(floor(l.x / GRID)), int(floor(l.z / GRID))), [])
	var ys: PackedFloat32Array = cell[0] if not cell.is_empty() else PackedFloat32Array()
	var ii: PackedInt32Array = cell[1] if not cell.is_empty() else PackedInt32Array()
	var j := ys.bsearch(lim + 1e-4, true) - 1
	while j >= 0:
		var pc: Dictionary = pieces[ii[j]]
		var py := ys[j]
		j -= 1
		if String(pc["state"]) != "intact":
			continue
		if l.x < float(pc["x0"]) or l.x > float(pc["x1"]) or l.z < float(pc["z0"]) or l.z > float(pc["z1"]) or not _in_poly(pc["pts"], l.x, l.z):
			continue
		best = _world_y(py)
		break                                                      # (highest first: the first that holds it is the one)
	if not down:
		var best_l := best - _world_y(0.0)
		for fl: Dictionary in ramps:
			# (a flight wholly above the feet, or wholly under the floor already found, is not the one)
			var ya := float((fl["a"] as Vector3).y)
			var yb := float((fl["b"] as Vector3).y)
			if minf(ya, yb) > lim or maxf(ya, yb) <= best_l:
				continue
			var fy := _flight_y(fl, l.x, l.z)
			if not is_nan(fy):
				var wy := _world_y(fy)
				if wy <= feet_y + STEP and wy > best:
					best = wy
	return best


## a walker's weight on the ruin this step: on a weak piece, after GIVE_S it gives way (returns the piece, or {})
func load_at(feet: Vector3, dt: float, _mass: float = 80.0) -> Dictionary:
	var l := _local(feet.x, feet.z)
	for pi: int in _near_pieces(l.x, l.z):
		var pc: Dictionary = pieces[pi]
		if String(pc["state"]) != "intact" or not bool(pc["weak"]):
			continue
		if l.x < float(pc["x0"]) or l.x > float(pc["x1"]) or l.z < float(pc["z0"]) or l.z > float(pc["z1"]) or not _in_poly(pc["pts"], l.x, l.z):
			continue
		if absf(feet.y - _world_y(float(pc["y"]))) > 0.35:
			continue
		pc["load_t"] = float(pc["load_t"]) + dt
		if float(pc["load_t"]) >= float(pc.get("give_s", GIVE_S)):
			_drop_piece(pc, 0.0)
			return pc
	return {}


## the storey a world height is on (0 the ground)
func level_of(y: float) -> int:
	var ly := y - _world_y(0.0)
	var best := 0
	for k in floor_ys.size():
		if absf(float(floor_ys[k]) - ly) < absf(float(floor_ys[best]) - ly):
			best = k
	return best


## true when world (x, z) is within the footprint, its ramps and its door's approach
func covers(x: float, z: float) -> bool:
	var l := _local(x, z)
	var m := RAMP_W + 0.5
	if absf(l.x) <= w * 0.5 + m and absf(l.z) <= d * 0.5 + m:
		return true
	for p: Vector3 in route.slice(0, 3):
		if Vector2(l.x - p.x, l.z - p.z).length() < 4.0:
			return true
	return false


## the way from a point to another height by the route (the door, the stair's flights, the floors), as world points; a
## walker already part way up goes on from the route's point nearest it
func way(from: Vector3, to_y: float) -> Array:
	var out: Array = []
	if down or route.is_empty():
		return out
	var l := _local(from.x, from.z, from.y)
	var gy := to_y - _world_y(0.0)
	# where along the route it is now: the nearest point at about its height
	var at := 0
	var best := INF
	for i in route.size():
		var p: Vector3 = route[i]
		var dd := Vector2(p.x - l.x, p.z - l.z).length() + absf(p.y - l.y) * 4.0
		if dd < best:
			best = dd
			at = i
	var up := gy > l.y
	var i2 := at
	while i2 >= 0 and i2 < route.size():
		var q: Vector3 = route[i2]
		if (up and q.y > gy + 0.3) or (not up and q.y < gy - 0.3):
			break
		out.append(to_global(q) if is_inside_tree() else transform * q)
		i2 += 1 if up else -1
	return out


# ---- coming down -------------------------------------------------------------------------------------------------------

## a piece comes down: it falls, tumbling a little, to what is under it (the floor below, or the ground)
func _drop_piece(pc: Dictionary, delay: float) -> void:
	if String(pc["state"]) != "intact":
		return
	pc["state"] = "falling"
	var c: Vector3 = pc["c"]
	var below: float = float(floor_ys[0]) if not floor_ys.is_empty() else 0.0
	for o: Dictionary in pieces:
		if o != pc and String(o["state"]) == "intact" and float(o["y"]) < float(pc["y"]) - 0.5 and _in_poly(o["pts"], c.x, c.z):
			below = maxf(below, float(o["y"]))
	var i := pieces.find(pc)
	_falling.append({"node": pc["node"], "vel": Vector3.ZERO, "spin": Vector3((_h(i, 23) - 0.5) * 1.6, 0.0, (_h(i, 29) - 0.5) * 1.6),
		"land_y": below + THICK * 0.5 + 0.05, "delay": delay, "piece": pc, "crush": true})
	if hazards != null and hazards.by_id.has(String(pc["id"])):
		hazards.remove(String(pc["id"]))


## a blast's force on the building: its integrity falls by the force at the building (1 - d/r)^2, a near blast shaking a
## weak piece or two down; at none it comes down
func damage(at: Vector3, radius: float, force: float) -> void:
	if down:
		return
	var l := _local(at.x, at.z)
	var dist := maxf(0.0, Vector2(l.x, l.z).length() - maxf(w, d) * 0.4)
	if dist >= radius:
		return
	var k := pow(1.0 - dist / radius, 2.0)
	hp -= force * k
	for pc: Dictionary in pieces:
		if bool(pc["weak"]) and String(pc["state"]) == "intact" and _h(pieces.find(pc), int(hp * 10.0) + 31) < 0.5 * k:
			_drop_piece(pc, 0.15)
	if hp <= 0.0:
		collapse(at)


## the whole building comes down: the floors from the top, each a little after the one above; the columns topple away from
## the blast; the walls fall outward. Rubble is left (a `rubble` hazard record over the footprint)
func collapse(from: Vector3 = Vector3.ZERO) -> void:
	if down:
		return
	down = true
	var away := Vector3(global_position.x - from.x, 0.0, global_position.z - from.z) if is_inside_tree() else Vector3(position.x - from.x, 0.0, position.z - from.z)
	away = (global_transform.basis.inverse() * away).normalized() if is_inside_tree() and away.length() > 0.1 else Vector3(1.0, 0.0, 0.0)
	var top_k := 0
	for pc: Dictionary in pieces:
		top_k = maxi(top_k, int(pc["storey"]))
	for pc: Dictionary in pieces:
		if String(pc["state"]) == "intact" and float(pc["y"]) > (floor_ys[0] if not floor_ys.is_empty() else 0.0) + 0.5:
			_drop_piece(pc, 0.08 * float(top_k + 1 - int(pc["storey"])) + 0.1 * _h(pieces.find(pc), 41))
	for fl: Dictionary in ramps:
		_falling.append({"node": fl["node"], "vel": Vector3.ZERO, "spin": Vector3(0.0, 0.0, (_h(ramps.find(fl), 43) - 0.5) * 2.0), "land_y": THICK, "delay": 0.25})
	var all: Array = columns + walls
	for i in all.size():
		var mi := all[i] as MeshInstance3D
		var axis := Vector3.UP.cross(away).normalized()
		_falling.append({"node": mi, "vel": away * (0.6 + _h(i, 47)), "spin": axis * (1.4 + _h(i, 53) * 1.2), "land_y": 0.3, "delay": 0.05 * _h(i, 59), "topple": true})
	if hazards != null:
		_rubble_id = id + ":rubble"
		var at := global_position if is_inside_tree() else position
		hazards.add(KHazard.record(_rubble_id, at, {"kind": "rubble", "shape": {"type": "box", "w": w + 3.0, "d": d + 3.0, "h": 2.0}}, -rotation.y))
	collapsed.emit()


func step(dt: float) -> void:
	for i in range(_falling.size() - 1, -1, -1):
		var f: Dictionary = _falling[i]
		if float(f["delay"]) > 0.0:
			f["delay"] = float(f["delay"]) - dt
			continue
		var mi := f["node"] as MeshInstance3D
		if mi == null or not is_instance_valid(mi):
			_falling.remove_at(i)
			continue
		if bool(f.get("topple", false)):
			# a column or a wall topples about its foot until it lies
			var ang := mi.rotation.length()
			if ang < 1.45:
				mi.rotate(Vector3(f["spin"]).normalized(), Vector3(f["spin"]).length() * dt * (1.0 + ang * 2.0))
				mi.position += Vector3(f["vel"]) * dt
				mi.position.y = maxf(float(f["land_y"]), mi.position.y - dt * ang * 2.0)
			else:
				_falling.remove_at(i)
			continue
		f["vel"] = Vector3(f["vel"]) + Vector3(0.0, -GRAVITY * dt, 0.0)
		mi.position += Vector3(f["vel"]) * dt
		mi.rotation += Vector3(f["spin"]) * dt
		if mi.position.y <= float(f["land_y"]):
			mi.position.y = float(f["land_y"])
			var speed := absf(Vector3(f["vel"]).y)
			if bool(f.get("crush", false)) and speed > 2.0:
				var pc: Dictionary = f.get("piece", {})
				var r := 0.5 * Vector2(float(pc.get("x1", 1.0)) - float(pc.get("x0", 0.0)), float(pc.get("z1", 1.0)) - float(pc.get("z0", 0.0))).length()
				crushed.emit(to_global(mi.position) if is_inside_tree() else transform * mi.position, r, 10.0 + speed * 4.0)
				if not pc.is_empty():
					pc["state"] = "rubble"
					piece_fell.emit(pc)
			_falling.remove_at(i)


## a cutaway: everything above world height `y` hidden (the storeys over a walker inside, so the camera sees the floor
## it is on); INF shows it all
var cut_y := INF


func set_cutaway(y: float) -> void:
	if y == cut_y:
		return
	cut_y = y
	var ly := y - _world_y(0.0)
	for pc: Dictionary in pieces:
		var n := pc.get("node") as Node3D
		if n != null and is_instance_valid(n) and String(pc["state"]) == "intact":
			n.visible = float(pc["y"]) <= ly + 0.3
	for fl: Dictionary in ramps:
		var n2 := fl.get("node") as Node3D
		if n2 != null and is_instance_valid(n2) and not down:
			n2.visible = minf(float((fl["a"] as Vector3).y), float((fl["b"] as Vector3).y)) <= ly


func is_settled() -> bool:
	return _falling.is_empty()



## a weak piece's cracks: from a weak spot near its middle, n fissures run out, wandering, branching, tapering, until
## they reach the edge; dark ribbons just over the slab's top (local to the slab, so they fall with it)
func _cracks(pts: PackedVector2Array, n: int, salt: int) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for q: Vector2 in pts:
		lo = lo.min(q)
		hi = hi.max(q)
	var size := (hi - lo).length()
	var o := Vector2((_h(salt, 71) - 0.5) * (hi.x - lo.x) * 0.3, (_h(salt, 73) - 0.5) * (hi.y - lo.y) * 0.3)
	var k := 0
	var queue: Array = []
	for i in n:
		queue.append([o, TAU * (float(i) + _h(salt * 7 + i, 79) * 0.6) / float(n), 0.09, 0])
	while not queue.is_empty() and k < 400:
		var cr: Array = queue.pop_front()
		var at: Vector2 = cr[0]
		var ang := float(cr[1])
		var wid := float(cr[2])
		var gen := int(cr[3])
		for s_i in 40:
			k += 1
			var seg := clampf(size * 0.06, 0.25, 0.9) * (0.6 + 0.8 * _h(salt * 131 + k, 83))
			ang += (_h(salt * 137 + k, 89) - 0.5) * 0.9
			var nxt := at + Vector2(cos(ang), sin(ang)) * seg
			if not _in_poly(pts, nxt.x, nxt.y):
				break
			var side := Vector2(-sin(ang), cos(ang))
			var w2 := wid * 0.8
			var quad := [Vector3(at.x + side.x * wid, 0.012, at.y + side.y * wid), Vector3(nxt.x + side.x * w2, 0.012, nxt.y + side.y * w2),
				Vector3(nxt.x - side.x * w2, 0.012, nxt.y - side.y * w2), Vector3(at.x - side.x * wid, 0.012, at.y - side.y * wid)]
			for idx: int in [0, 2, 1, 0, 3, 2]:
				st.add_vertex(quad[idx])
			at = nxt
			wid = maxf(0.018, w2)
			# (a branch now and then, thinner, off at an angle)
			if gen < 2 and _h(salt * 151 + k, 97) < 0.16:
				queue.append([at, ang + (0.6 + _h(salt * 157 + k, 101) * 0.6) * (1.0 if _h(k, 103) < 0.5 else -1.0), wid * 0.7, gen + 1])
	var mi := MeshInstance3D.new()
	mi.name = "Cracks"
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_color = CRACK_C
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
