class_name KRuin
extends Node3D
## An Ancient ruin that can come down (biomes/ancientsvalley/PLAN.md section 15, "Weak floors"; the owner: "some will collapse
## under too much force", "the more wrecked ones might have a collapsing floor hazard"). A building of storeys: each storey a
## floor of pieces (a grid over the footprint) on columns, broken walls on the ground storey, and ramps up the outside from
## the ground to each floor. Some pieces are weak (by KRAND hash, never a ramp's landing, never the ground's): cracked,
## sagging, darker. A walker standing on one for half a second brings it down (the page's rule): the piece falls, and the
## walker drops to the storey below. The whole building has an integrity: blasts wear it down by distance, and at none it
## comes down, the floors from the top, the columns toppling, the walls falling out, crushing whoever is under the debris.
## What comes down stays as rubble (a `rubble` hazard record: hard going, KHazardSet.path).
##
## Each weak piece is a hazard record (kind `collapse`, subtle: KHazardSet.notice spots it by perception; known, a path
## steps round it), so a side that has seen the cracks walks round them.
##
##   var r := KRuin.new(); add_child(r); r.build({at, w, d, storeys, storey_h, seed, weak, hp}, hazard_set)
##   r.floor_at(x, z, feet_y)       the highest standing surface under the feet (a step up of STEP at most), -INF for none
##   r.load_at(feet, dt, mass)      a walker's weight on a piece this step (a weak one gives way after GIVE_S)
##   r.damage(at, radius, force)    a blast's force on the building (collapse at hp 0)
##   r.step(dt)                     the falling pieces
##   signal piece_fell(piece), crushed(at: Vector3, radius: float, damage: float), collapsed()

signal piece_fell(piece: Dictionary)
signal crushed(at: Vector3, radius: float, damage: float)
signal collapsed()

const STEP := 0.7              # the highest step up a walker takes (core/host's stand)
const GIVE_S := 0.5            # how long a weak piece holds a walker (the page's half a second)
const THICK := 0.28            # a floor's thickness
const RAMP_W := 2.0
const GRAVITY := 9.8

var id := "ruin"
var w := 12.0
var d := 9.0
var storeys := 2
var storey_h := 3.4
var seed_v := 1
var hp := 100.0
var hp_max := 100.0
var down := false
var pieces: Array = []         # [{id, x0, z0, x1, z1, y, weak, state (intact, falling, rubble), load_t, node, vel, spin, land_y}]
var ramps: Array = []          # [{x0, z0, x1, z1, y0, y1, axis ("x" / "z"), dir (+1/-1)}] the rise along axis
var columns: Array = []        # [MeshInstance3D]
var walls: Array = []          # [MeshInstance3D]
var hazards: KHazardSet = null
var _falling: Array = []       # [{node, vel, spin, land_y, piece?}]
var _mat: StandardMaterial3D = null
var _weak_mat: StandardMaterial3D = null
var _rubble_id := ""

const KRandT := preload("res://tests/rand/krand.gd")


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


func build(spec: Dictionary, hz: KHazardSet = null) -> KRuin:
	id = String(spec.get("id", "ruin"))
	var at: Vector3 = spec.get("at", Vector3.ZERO)
	position = at
	w = float(spec.get("w", 12.0))
	d = float(spec.get("d", 9.0))
	storeys = int(spec.get("storeys", 2))
	storey_h = float(spec.get("storey_h", 3.4))
	seed_v = int(spec.get("seed", 1))
	hp_max = float(spec.get("hp", 100.0))
	hp = hp_max
	hazards = hz
	var weak_share := float(spec.get("weak", 0.25))
	_mat = _concrete(Color(0.56, 0.53, 0.48))
	_weak_mat = _concrete(Color(0.36, 0.33, 0.3))
	var nx := int(spec.get("nx", 3))
	var nz := int(spec.get("nz", 2))
	# the ramps: up the front (-z) face to the first floor, up the back (+z) face from the first to the second, and so on
	for k in storeys:
		var y0 := float(k) * storey_h
		var y1 := float(k + 1) * storey_h
		var run := (y1 - y0) / 0.42                    # a slope of 0.42 (about 23 degrees)
		var front := k % 2 == 0
		var zf := -d * 0.5 - RAMP_W if front else d * 0.5
		# it runs along its face: the front one climbs toward +x from the left corner, the back one toward -x from the right
		# corner (it starts at the floor below's edge and ends at the next floor's), so a storey's ramps switch back
		run = minf(run, w - 1.0)
		var x_lo := -w * 0.5 + 0.5 if front else w * 0.5 - 0.5 - run
		var x_hi := -w * 0.5 + 0.5 + run if front else w * 0.5 - 0.5
		ramps.append({"x0": x_lo, "x1": x_hi, "z0": zf, "z1": zf + RAMP_W, "y0": y0, "y1": y1, "axis": "x", "dir": 1.0 if front else -1.0})
		_ramp_mesh(ramps[ramps.size() - 1])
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
				# (the landings, where a ramp meets this floor or leaves it, are never weak: the way up survives a fall)
				var landing := false
				for r: Dictionary in ramps:
					var up := float(r["dir"]) > 0.0
					for end_y: float in [float(r["y0"]), float(r["y1"])]:
						if absf(end_y - y) > 0.01:
							continue
						var is_top := end_y == float(r["y1"])
						var end_x := (float(r["x1"]) if up else float(r["x0"])) if is_top else (float(r["x0"]) if up else float(r["x1"]))
						var end_z := clampf(float(r["z0"]) + RAMP_W * 0.5, -d * 0.5, d * 0.5)
						if end_x >= x0 - 1.0 and end_x <= x1 + 1.0 and end_z >= z0 - 1.5 and end_z <= z1 + 1.5:
							landing = true
				var weak := not landing and k < storeys + 1 and _h(n_id, 7) < weak_share
				var pc := {"id": "%s:f%d:%d" % [id, k, n_id], "x0": x0, "z0": z0, "x1": x1, "z1": z1, "y": y, "weak": weak, "state": "intact", "load_t": 0.0, "storey": k}
				pc["node"] = _piece_mesh(pc)
				pieces.append(pc)
				n_id += 1
				if weak and hazards != null:
					var c := to_global(Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5))
					hazards.add(KHazard.record(String(pc["id"]), c, {"kind": "collapse", "floor": true,
						"shape": {"type": "box", "w": x1 - x0, "d": z1 - z0, "h": 2.3, "y0": -0.4, "y1": 2.3},
						"tell": {"subtle": 0.45, "sign": "the floor is cracked and sags, darker than the rest"}}))
	# the columns: at the corners and between the floor pieces, ground to the top
	var top := float(storeys) * storey_h
	for i in nx + 1:
		for j in nz + 1:
			var cx := -w * 0.5 + w * float(i) / nx
			var cz := -d * 0.5 + d * float(j) / nz
			var hgt := top * (0.55 + 0.45 * _h(i * 31 + j, 11)) if (i == 0 or j == 0 or i == nx or j == nz) else top
			columns.append(_box(Vector3(cx, hgt * 0.5, cz), Vector3(0.5, hgt, 0.5), _mat))
	# walls: the ground storey's sides, broken (a gap by hash in each bay, and torn tops)
	for side in 4:
		var along_x := side < 2
		var L := w if along_x else d
		var n := nx if along_x else nz
		for b in n:
			if _h(side * 17 + b, 13) < 0.35:
				continue
			var a0 := -L * 0.5 + L * float(b) / n + 0.35
			var a1 := -L * 0.5 + L * float(b + 1) / n - 0.35
			var hh := storey_h * (0.45 + 0.5 * _h(side * 17 + b, 19))
			var mid := (a0 + a1) * 0.5
			var off := (d * 0.5 if side == 1 else -d * 0.5) if along_x else (w * 0.5 if side == 3 else -w * 0.5)
			# (the front face keeps its middle bay open: the way in)
			if along_x and side == 0 and b == n / 2:
				continue
			var pos := Vector3(mid, hh * 0.5, off) if along_x else Vector3(off, hh * 0.5, mid)
			var size := Vector3(a1 - a0, hh, 0.35) if along_x else Vector3(0.35, hh, a1 - a0)
			walls.append(_box(pos, size, _mat))
	return self


func _box(pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _piece_mesh(pc: Dictionary) -> MeshInstance3D:
	var x0 := float(pc["x0"]) + 0.03
	var x1 := float(pc["x1"]) - 0.03
	var z0 := float(pc["z0"]) + 0.03
	var z1 := float(pc["z1"]) - 0.03
	var mi := _box(Vector3((x0 + x1) * 0.5, float(pc["y"]) - THICK * 0.5, (z0 + z1) * 0.5), Vector3(x1 - x0, THICK, z1 - z0),
		_weak_mat if bool(pc["weak"]) else _mat)
	if bool(pc["weak"]):
		# a weak piece sags a little and leans, its cracks a darker concrete
		mi.position.y -= 0.06
		mi.rotation = Vector3(0.025 * (_h(pieces.size(), 3) - 0.5), 0.0, 0.03 * (_h(pieces.size(), 5) - 0.5))
	return mi


func _ramp_mesh(r: Dictionary) -> void:
	var L := float(r["x1"]) - float(r["x0"])
	var rise := float(r["y1"]) - float(r["y0"])
	var slope_len := sqrt(L * L + rise * rise)
	var mi := _box(Vector3((float(r["x0"]) + float(r["x1"])) * 0.5, (float(r["y0"]) + float(r["y1"])) * 0.5 - THICK * 0.5, (float(r["z0"]) + float(r["z1"])) * 0.5),
		Vector3(slope_len, THICK, RAMP_W), _mat)
	mi.rotation.z = atan2(rise, L) * float(r["dir"])
	r["node"] = mi


## the ramp's height at local (x, z), or NAN off it
func _ramp_y(r: Dictionary, x: float, z: float) -> float:
	if x < float(r["x0"]) or x > float(r["x1"]) or z < float(r["z0"]) or z > float(r["z1"]):
		return NAN
	var f := (x - float(r["x0"])) / (float(r["x1"]) - float(r["x0"]))
	if float(r["dir"]) < 0.0:
		f = 1.0 - f
	return lerpf(float(r["y0"]), float(r["y1"]), f) + position.y


## the highest standing surface at world (x, z) at or under the feet (a step up of STEP at most); -INF where nothing of
## the ruin is under them
func floor_at(x: float, z: float, feet_y: float) -> float:
	var lx := x - position.x
	var lz := z - position.z
	var best := -INF
	for pc: Dictionary in pieces:
		if String(pc["state"]) != "intact":
			continue
		if lx < float(pc["x0"]) or lx > float(pc["x1"]) or lz < float(pc["z0"]) or lz > float(pc["z1"]):
			continue
		var top := float(pc["y"]) + position.y - (0.06 if bool(pc["weak"]) else 0.0)
		if top <= feet_y + STEP and top > best:
			best = top
	if not down:
		for r: Dictionary in ramps:
			var ry := _ramp_y(r, lx, lz)
			if not is_nan(ry) and ry <= feet_y + STEP and ry > best:
				best = ry
	return best


## a walker's weight on the ruin this step: on a weak piece, after GIVE_S it gives way (returns the piece, or {})
func load_at(feet: Vector3, dt: float, _mass: float = 80.0) -> Dictionary:
	var lx := feet.x - position.x
	var lz := feet.z - position.z
	for pc: Dictionary in pieces:
		if String(pc["state"]) != "intact" or not bool(pc["weak"]):
			continue
		if lx < float(pc["x0"]) or lx > float(pc["x1"]) or lz < float(pc["z0"]) or lz > float(pc["z1"]):
			continue
		if absf(feet.y - (float(pc["y"]) + position.y)) > 0.35:
			continue
		pc["load_t"] = float(pc["load_t"]) + dt
		if float(pc["load_t"]) >= GIVE_S:
			_drop_piece(pc, 0.0)
			return pc
	return {}


## a piece comes down: it falls, tumbling a little, to what is under it (the floor below, or the ground)
func _drop_piece(pc: Dictionary, delay: float) -> void:
	if String(pc["state"]) != "intact":
		return
	pc["state"] = "falling"
	var cx := (float(pc["x0"]) + float(pc["x1"])) * 0.5
	var cz := (float(pc["z0"]) + float(pc["z1"])) * 0.5
	var below := -INF
	for o: Dictionary in pieces:
		if o != pc and String(o["state"]) == "intact" and float(o["y"]) < float(pc["y"]) - 0.5 and cx >= float(o["x0"]) and cx <= float(o["x1"]) and cz >= float(o["z0"]) and cz <= float(o["z1"]):
			below = maxf(below, float(o["y"]))
	var land := maxf(below, 0.0) + THICK * 0.5 + 0.05
	_falling.append({"node": pc["node"], "vel": Vector3(0.0, 0.0, 0.0), "spin": Vector3((_h(pieces.find(pc), 23) - 0.5) * 1.6, 0.0, (_h(pieces.find(pc), 29) - 0.5) * 1.6),
		"land_y": land, "delay": delay, "piece": pc, "crush": true})
	if hazards != null and hazards.by_id.has(String(pc["id"])):
		hazards.remove(String(pc["id"]))


## a blast's force on the building: its integrity falls by the force at the building's middle (1 - d/r)^2; at none it
## comes down
func damage(at: Vector3, radius: float, force: float) -> void:
	if down:
		return
	var c := position + Vector3(0.0, float(storeys) * storey_h * 0.5, 0.0)
	var dist := maxf(0.0, Vector2(at.x - c.x, at.z - c.z).length() - maxf(w, d) * 0.4)
	if dist >= radius:
		return
	var k := pow(1.0 - dist / radius, 2.0)
	hp -= force * k
	# (a hard knock shakes a weak piece or two down even when the building stands)
	for pc: Dictionary in pieces:
		if bool(pc["weak"]) and String(pc["state"]) == "intact" and _h(pieces.find(pc), int(hp * 10.0) + 31) < 0.5 * k:
			_drop_piece(pc, 0.15)
	if hp <= 0.0:
		collapse(at)


## the whole building comes down: the floors from the top, each piece a little after the one above; the columns topple
## away from the blast; the walls fall outward. Rubble is left (a `rubble` hazard record over the footprint)
func collapse(from: Vector3 = Vector3.ZERO) -> void:
	if down:
		return
	down = true
	var away := Vector3(position.x - from.x, 0.0, position.z - from.z)
	away = away.normalized() if away.length() > 0.1 else Vector3(1.0, 0.0, 0.0)
	for pc: Dictionary in pieces:
		if String(pc["state"]) == "intact":
			_drop_piece(pc, 0.08 * float(storeys + 1 - int(pc["storey"])) + 0.1 * _h(pieces.find(pc), 41))
	for r: Dictionary in ramps:
		_falling.append({"node": r["node"], "vel": Vector3.ZERO, "spin": Vector3(0.0, 0.0, (_h(ramps.find(r), 43) - 0.5) * 2.0), "land_y": THICK, "delay": 0.25})
	var all: Array = columns + walls
	for i in all.size():
		var mi := all[i] as MeshInstance3D
		var axis := Vector3.UP.cross(away).normalized()
		_falling.append({"node": mi, "vel": away * (0.6 + _h(i, 47)), "spin": axis * (1.4 + _h(i, 53) * 1.2), "land_y": 0.3, "delay": 0.05 * _h(i, 59), "topple": true})
	if hazards != null:
		_rubble_id = id + ":rubble"
		hazards.add(KHazard.record(_rubble_id, position, {"kind": "rubble", "shape": {"type": "box", "w": w + 3.0, "d": d + 3.0, "h": 2.0}}))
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
				crushed.emit(to_global(mi.position), r, 10.0 + speed * 4.0)
				if not pc.is_empty():
					pc["state"] = "rubble"
					piece_fell.emit(pc)
			_falling.remove_at(i)


## the storey a world height is on (0 the ground)
func level_of(y: float) -> int:
	return clampi(int(round((y - position.y) / storey_h)), 0, storeys)


## true when world (x, z) is within the footprint and its ramps
func covers(x: float, z: float) -> bool:
	var lx := x - position.x
	var lz := z - position.z
	return absf(lx) <= w * 0.5 + RAMP_W + 0.5 and absf(lz) <= d * 0.5 + RAMP_W + 0.5


## the way from a point to another height by the ramps: the foot and the head of each ramp climbed (or come down), as
## world points; a walker already on a ramp goes on from where it is (not back to the ramp's start)
func way(from: Vector3, to_y: float) -> Array:
	var from_y := from.y
	var lx := from.x - position.x
	var lz := from.z - position.z
	var on := -1
	for k in ramps.size():
		var ry := _ramp_y(ramps[k], lx, lz)
		if not is_nan(ry) and absf(ry - from_y) < 0.6:
			on = k
	var a := level_of(from_y) if on < 0 else on + (1 if to_y > from_y else 0)
	var b := level_of(to_y)
	var out: Array = []
	if down or a == b:
		return out
	var ks: Array = range(a, b) if b > a else range(a - 1, b - 1, -1)
	for k: int in ks:
		var r: Dictionary = ramps[k]
		var up := float(r["dir"]) > 0.0
		var zm := (float(r["z0"]) + float(r["z1"])) * 0.5
		var foot := to_global(Vector3(float(r["x0"]) + 0.3 if up else float(r["x1"]) - 0.3, float(r["y0"]), zm))
		var head := to_global(Vector3(float(r["x1"]) - 0.3 if up else float(r["x0"]) + 0.3, float(r["y1"]), zm))
		# (off the head, a step onto the floor it serves)
		var onto := head + Vector3(0.0, 0.0, (1.0 if zm < 0.0 else -1.0) * (RAMP_W * 0.5 + 0.8))
		var legs: Array = [foot, head, onto] if b > a else [onto, head, foot]
		if k == on:
			legs.remove_at(0)                                  # (on it already: on from here)
		out.append_array(legs)
	return out


## the dust a piece throws up where it lands (the host's fx draws it; the ruin emits where)
func is_settled() -> bool:
	return _falling.is_empty()
