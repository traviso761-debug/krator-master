extends RefCounted
## THE HALL OF THE DECREE (third draft, 2026-12-27): *a stately pleasure-dome decree.* A hall strung like a loom, and one whole day long. Everything in it is a line: in
## the black floor seventy-two white strings run from the throne to the door and part round the place where somebody stands; in the aisles, behind
## the arches, hangs a red thread for every petition that was heard; over it all a net, and behind the net one day is painted, from its dawn over the door to its night
## over the throne; and from the stone to the crown of the vault and down to
## the Sultan's hand goes the one thread that is in use. The walls go with the day (HOUR): every bay has one colour for all that is in it, tile, carved plaster and painted lime,
## from the violet before sunrise to the violet after dusk; and the gold on them begins where the petitioner stands and is thickest by the throne (GILD). THE ONLY RED IN THE HALL IS
## THREAD: the walls have every colour but that.
## In the zone's axes: x east, z south, the floor at 0; the door at z -22, the throne at +18. The nave is 20 m wide, its piers 2.5 m deep, the aisles
## 3.5 m, galleries over them at 9 m.
const Plan := preload("res://citadel/cd_plan.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Water := preload("res://citadel/cd_water.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Gate := preload("res://citadel/cd_z_gate.gd")
const House := preload("res://citadel/cd_decree_house.gd")
const Kept := preload("res://citadel/cd_house.gd")
const Twin := preload("res://citadel/cd_twin.gd")

const B := 8.8                 # a bay
const Z0 := -22.0
const NAVE := 10.0
const AISLE := 12.5            # the piers' other face
const WALL := 16.0
const GAL := 9.0               # the galleries' floor
const FACE := 14.25            # where the nave's wall ends and the cornice begins
const SPRING := 14.83
const A := 9.65                # half the vault
const STONE := 7.0             # the petitioner's place (29 m from the door)
const IN := 2.2                # the round the strings part about (cd_river.gdshader has both)
const DAIS := 0.9
const DZ := 13.2               # the dais' edge
const AP := 18.8               # the apse's front
const WARM := Color(1.0, 0.77, 0.49)
const G := "goldm"             # behind the throne; on the walls it only begins at the stone
## the hours of the five bays, from the door to the throne: before sunrise, morning, noon, afternoon, night. No red
const HOUR := ["#664a6e", "#a8946a", "#3a6a62", "#3a598c", "#2c2a5c"]
const SHADE := ["#46304f", "#5e5338", "#234f49", "#223d6c", "#1d1c40"]      # the same in the shade: behind the trees
const EDGE := ["bo.turq", "bo.blue", "bo.plum", "bo.turq", "bo.blue"]      # the tiles that run round each arch
const GILD := [0.0, 0.0, 0.30, 0.75, 1.0]                                  # how much of the upper walls' straps is gold
const NIGHT := "ta.#0c4a5a"    # what is behind the ladies' screens
const PALE := {"lacquer": "wal", "gold": "brass", "cr": "bk", "tq": "bk", "gr": "bk", "bl": "bk", "sf": "bk", "cloth": "mu.cm", "wood": "wal", "stone": "blk", "tile": "blk", "ceramic": "cu.#2e2a26"}

# the threads (cd_warp.gdshader draws them, and has the same numbers)
const CUR := 15.54             # their first row
const KX := 15.22              # the kerb's front
const KERB := 0.36
const BEAM := 7.95             # the beam's underside
const BAYS := [0.0, 7.9, 15.8, 23.7, 32.05, 37.0, 44.9, 52.8, 60.7]      # metres along the wall where a bay begins
const PANES := [[-1.0, 12.75], [-1.0, 3.95], [-1.0, -4.85], [-1.0, -13.65], [1.0, -18.60], [1.0, -12.75], [1.0, -3.95], [1.0, 4.85]]      # which side, and z there
## seventeen reigns: where each begins, how close its threads hang, what share of them was cut
const REIGNS := [[0.0, 1.0, 0.0], [5.0, 0.12, 0.1], [5.8, 0.80, 0.42], [8.8, 0.86, 0.72], [12.4, 0.62, 0.20], [14.4, 0.92, 0.60], [18.8, 0.72, 0.10], [21.4, 0.84, 0.50], [25.0, 0.97, 0.975],
	[30.6, 0.46, 0.20], [31.6, 0.80, 0.66], [34.8, 0.90, 0.28], [38.6, 0.66, 0.78], [41.0, 0.86, 0.16], [44.4, 0.58, 0.55], [45.8, 0.90, 0.36], [50.0, 1.0, 0.0], [56.4, 0.0, 0.0]]
const WHITE := 37.9            # one thread is white


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_floor(z, k)
	_nave(z, k)
	_aisles(z, k)
	_threads(z, k)
	_galleries(z, k)
	_ends(z, k)
	_vault(z, k)
	_apse(z, k)
	_dais(z, k)
	_furniture(z, k)
	_house(z, k)
	_back(z, k)
	_light(z, k)
	_things(z)
	z.set_meta("start", [Vector3(1.2, 0.05, -19.5), 180.0])


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where metre m of the threads' wall is: which side, and z
static func metre(m: float) -> Array:
	var j := 0
	while j < 7 and m >= float(BAYS[j + 1]):
		j += 1
	return [float(PANES[j][0]), float(PANES[j][1]) + float(PANES[j][0]) * (m - float(BAYS[j]))]


# ------------------------------------------------------------------ the floor and the water in it
## the stream's lines: how far from the middle the line c runs, zz metres from the stone. It is the flow round a pillar, x (1 - IN2 / r2) = c
static func stream(c: float, zz: float) -> float:
	var lo := sqrt(maxf(0.0, IN * IN - zz * zz))
	var hi := 12.0
	for j in 44:
		var x := (lo + hi) * 0.5
		if x * (1.0 - IN * IN / maxf(1e-6, x * x + zz * zz)) < c:
			lo = x
		else:
			hi = x
	return hi


static func _floor(z: Node3D, k: Cd) -> void:
	var hall := Cd.rect2(-WALL, Z0, WALL, -Z0)
	# the water comes out from under the throne's steps, goes round whoever stands there and out under the door
	var zs := PackedFloat32Array()
	var at := -22.6
	while at < 12.6:
		zs.append(at)
		at += clampf(absf(absf(at - STONE) - IN) * 0.16, 0.012, 0.42)
	zs.append(12.6)
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var p := PackedVector2Array()
		var o := PackedVector2Array()
		for zz: float in zs:
			p.append(v2(s * (stream(0.004, zz - STONE) - 0.008), zz))
			o.append(v2(s * stream(0.20, zz - STONE), zz))
		o.reverse()
		p.append_array(o)
		arms.append(p)
	var polys: Array = [hall]
	for p: PackedVector2Array in arms:
		var nx: Array = []
		for q: PackedVector2Array in polys:
			nx.append_array(Geometry2D.clip_polygons(q, p))
		polys = nx
	for q: PackedVector2Array in polys:
		if absf(Cd.area2(q)) > 0.02:
			k.flat("strings", q, 0.0)
	for i in 2:      # the channel's sides, and a finger's breadth of its edges, in the white marble the strings are of (brass, here, caught every light in the hall)
		var s := -1.0 + 2.0 * i
		for e in 2:
			var runs: Array = [[]]
			for zz: float in zs:
				var x := stream([0.004, 0.20][e], zz - STONE)
				if e == 0 and x < 0.03:      # (the two arms run as one there: no side between them)
					if not (runs[-1] as Array).is_empty():
						runs.append([])
					continue
				(runs[-1] as Array).append(Vector3(s * x, 0.0, zz))
			for run: Array in runs:
				if run.size() < 2:
					continue
				var a := PackedVector3Array(run)
				var b := PackedVector3Array(run.map(func(q: Vector3) -> Vector3: return q - Vector3(0, 0.16, 0)))
				k.rule("cal", a, b, s * (1.0 if e == 1 else -1.0), false)
				for j in a.size() - 1:
					var u := Vector3(0, 0.0018, 0)
					var d := (a[j + 1] - a[j]).normalized()
					var n := Vector3(d.z, 0, -d.x) * s * (0.018 if e == 1 else -0.018)
					k.quad("cal", a[j] + u, a[j + 1] + u, a[j + 1] + n + u, a[j] + n + u, Vector3.UP)
		k.flat("wa.strand", arms[i], Water.y("rill") - 4.5, true)
	k.sol_floor(hall, 0.0)
	# the stone: a round of onyx, worn by those who stood on it. It is the one thing in the round
	k.lathe_at("ony", v2(0, STONE), PackedVector2Array([v2(0.46, 0.0), v2(0.45, 0.012), v2(0.0, 0.009)]), 48)
	k.band("brass", Cd.ring(48, 0.482, v2(0, STONE)), Cd.ring(48, 0.455, v2(0, STONE)), 0.0025)


# ------------------------------------------------------------------ the nave's two walls
## the carved plaster over the script: its straps go from lime to gold as one comes nearer the throne
static func _upper(z: Node3D, j: int) -> String:
	return z.mats.call("like", "hall.up%d" % j, "gg." + str(HOUR[j]), {"gild": GILD[j]})


static func _bands(z: Node3D, j: int) -> Array:
	return [[0.0, 1.12, "noir"], [1.12, 4.2, "sx." + str(HOUR[j])], [4.2, 8.46, "gn." + str(HOUR[j])], [8.46, 9.22, "net"], [9.22, 13.95, _upper(z, j)], [13.95, FACE, "net"]]


## where the arch of bay j stands, and half of how wide it is (the last is the dais' own way in from the aisle)
static func arch_at(j: int) -> float:
	return Z0 + B * (j + 0.5) if j < 4 else 16.1


static func _nave(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var a := v2(s * NAVE, Z0)
		var b := v2(s * NAVE, -Z0)
		var flip := -1.0 if s < 0.0 else 1.0      # (the wall's frame runs left to right as one faces it)
		for j in 5:
			var zz := arch_at(j)
			var mid := Z0 + B * (j + 0.5)
			var za := Z0 + B * j
			var paint := "fs." + str(HOUR[j])
			var at := B * 0.5 + flip * (zz - mid)
			var line: Array = [[0.030, -0.03, "net"], [0.36, 0.12, "net"], [0.030, 0.05, "net"]]
			var lo := {"s": at, "w": 6.2, "h": 7.85, "head": "persian", "n": 12, "deep": 2.5, "rev": paint, "sill": "", "orders": line}
			var hi := {"s": at, "y": 10.0, "w": 5.2, "h": 3.45, "head": "persian", "n": 10, "deep": 2.5, "rev": paint, "shut": true, "orders": [[0.20, -0.05, "net"], [0.03, 0.05, "net"]]}
			if j == 4:      # (and a box over it)
				lo.merge({"w": 3.3, "h": 6.2, "n": 10}, true)
				hi.merge({"w": 3.3, "h": 3.3}, true)
			k.wall2(v2(s * NAVE, za), v2(s * NAVE, za + B), Vector2.ZERO, 0.0, FACE, [lo, hi], _bands(z, j), {"t": 2.5})
			k.on_wall(v2(s * NAVE, za), v2(s * NAVE, za + B), Vector2.ZERO)
			_border(k, lo, str(EDGE[j]), 0.05, 0.37, -0.087, 1.12)
			for e: float in [-1.0, 1.0]:      # the black foot goes through under it, and a strip of white closes the tiles above and below
				var x := at + e * float(lo["w"]) * 0.5
				k.bx("noir", minf(x, x + e * 0.42), 0.0, -0.10, maxf(x, x + e * 0.42), 1.12, 0.036, 0.0, "nb")
				for y: float in [1.12, 4.17]:
					k.bx("net", 0.0 if e < 0.0 else x + 0.42, y, -0.01, x - 0.42 if e < 0.0 else B, y + 0.055, 0.022, 0.006, "new")
			k.pop()
			_jambs(k, s, zz, float(lo["w"]) * 0.5, j)
			# the ladies' screens before the gallery: pierced marble to the height of one who sits, a rail on it worn bright by hands
			var gw := float(hi["w"]) * 0.5
			var x := s * (NAVE + 0.42)
			for f: float in [-1.0, 1.0]:
				k.quad("ja.wh", Vector3(x + f * 0.02, 10.0, zz - gw), Vector3(x + f * 0.02, 10.0, zz + gw), Vector3(x + f * 0.02, 11.30, zz + gw), Vector3(x + f * 0.02, 11.30, zz - gw), Vector3(f, 0, 0))
			k.bx("wal", x - 0.045, 11.28, zz - gw, x + 0.045, 11.35, zz + gw, 0.012, "ns")
			k.bx("net", x - 0.05, 10.0, zz - gw, x + 0.05, 10.09, zz + gw, 0.0, "nsb")
			for q in 5:
				var zq := zz - gw + 2.0 * gw * (q + (0.02 if q == 0 else (-0.02 if q == 4 else 0.0))) / 4.0
				k.bx("net", x - 0.055, 10.0, zq - 0.05, x + 0.055, 11.30, zq + 0.05, 0.0, "tb")
			# the arches as the aisle and the gallery see them; and in the aisle, too, the tiles of that hour
			var back: Array = []
			for op: Dictionary in [lo, hi]:
				back.append(op.merged({"s": B - at, "orders": [], "deep": 0.0}, true))
			var tiles: Array = [[0.0, 1.12, "noir"], [1.12, 2.62, "sx." + str(HOUR[j])], [2.62, 2.66, "net", 0.012], [2.66, 8.5, "net"]]
			k.wall2(v2(s * AISLE, za), v2(s * AISLE, za + B), v2(s * 14.0, mid), 0.0, 8.5, [back[0]], tiles, {"solid": false})
			k.wall2(v2(s * AISLE, za), v2(s * AISLE, za + B), v2(s * 14.0, mid), GAL, GAL + 5.0, [(back[1] as Dictionary).merged({"y": 1.0}, true)], [[GAL, GAL + 5.0, NIGHT]], {"solid": false})
			# the cornice: in every bay its cells have the hour's colour
			k.honey(["lw." + str(HOUR[j]), "net"], G if j > 2 else "net", PackedVector2Array([v2(s * NAVE, za), v2(s * NAVE, za + B)]), FACE, 2, 0.44, (SPRING - FACE) * 0.5, 0.175, {"closed": false, "at": v2(0.0, mid)})
		# giant columns between the bays, on each a block that comes forward out of the cornice for the ribs to stand on; and the Song from one to the next
		for j in range(1, 5):
			var gold := G if j > 2 else "net"
			k.put(k.column("flute", FACE - 0.10, 0.33, {"key": "cal", "base": "noir", "gold": gold, "cap": 0.56, "bell": "leafg.v" if j > 2 else "net", "name": "nave%d" % int(j > 2)}), Transform3D(Basis.IDENTITY, Vector3(s * (NAVE - 0.10), 0.0, Z0 + B * j)))
			k.put(_impost(k, gold), Transform3D(Basis.IDENTITY, Vector3(s * (NAVE - 0.02), FACE - 0.10, Z0 + B * j)))
		var lines: Array = ["xanadu", "decree", "xanadu", "decree", "xanadu"] if s < 0.0 else ["circle", "thread", "circle", "thread", "circle"]
		k.on_wall(a, b, Vector2.ZERO)
		for j in 5:
			k.frieze("ink.k", [lines[j]], B * j + 0.42, B - 0.84, 8.56, 0.52, 0.03, {"gold": "bron"})
		k.pop()
		k.sweep("net", PackedVector2Array([a, b]) if s > 0.0 else PackedVector2Array([b, a]), PackedVector2Array([v2(0.0, -0.035), v2(0.022, -0.028), v2(0.022, -0.008), v2(0.0, 0.0)]), FACE, {"at": Vector2.ZERO})


## what the ribs come down on: eight-sided, in three steps, each a little wider than the one under it, a hair of gold between them (its foot at 0: the capital's head)
static func _impost(k: Cd, gold: String) -> String:
	var nm := "impost_" + gold
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var y := 0.0
	for q: Array in [[0.40, 0.46, 0.22], [0.50, 0.58, 0.24], [0.62, 0.68, 0.30]]:
		p.taper("net", Cd.ring(8, q[0], Vector2.ZERO, PI / 8), y, Cd.ring(8, q[1], Vector2.ZERO, PI / 8), y + float(q[2]), {"bot": true})
		p.prism(gold, Cd.ring(8, float(q[1]) + 0.012, Vector2.ZERO, PI / 8), y + float(q[2]) - 0.045, y + float(q[2]) - 0.015, {"bot": true, "top": true})
		y += float(q[2])
	return nm


## glazed tiles run round an arch (in its wall's frame), from g0 to g1 outside its line, z before the wall, beginning over `foot`: a row of the scroll and a row of squares, as a frame has
static func _border(k: Cd, op: Dictionary, key: String, g0: float, g1: float, z: float, foot: float) -> void:
	Rooms.border(k, op, key, g0, g1, z, foot)


## the two sides of an arch: the black foot goes through, and over it, on the lime of that hour, a cypress with an almond tree wound round it (tools/make_trees.py), two that are not alike
static func _jambs(k: Cd, s: float, zz: float, hw: float, j: int) -> void:
	for e: float in [-1.0, 1.0]:
		var L := k.on_wall(v2(s * (NAVE + 0.13), zz + e * hw), v2(s * AISLE, zz + e * hw), v2(s * 11.3, zz))
		k.bx("noir", 0.0, 0.0, -0.01, L, 1.12, 0.022, 0.0, "nb")
		var w := 2.04
		var h := w * 1688.0 / 1024.0
		var x := (L - w) * 0.5
		var half := 0.5 if (j + int(e > 0.0) + int(s > 0.0)) % 2 == 1 else 0.0
		var y := 1.24 if j == 4 else 1.33
		k.piece_of("ft." + str(SHADE[j]), Vector3(x, y, 0.005), Vector3(x + w, y, 0.005), Vector3(x + w, y + h, 0.005), Vector3(x, y + h, 0.005), Rect2(half, 0.0, 0.5, 1.0))
		k.pop()


# ------------------------------------------------------------------ the aisles
static func _aisles(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		for j in 5:
			var z0 := Z0 + B * j
			var z1 := z0 + B
			var a := v2(s * WALL, z0 + (0.45 if j > 0 else 0.0))
			var b := v2(s * WALL, z1 - (0.45 if j < 4 else 0.0))
			var at := v2(s * 14.0, (z0 + z1) * 0.5)
			# the ceiling: boards on beams, dark, for nobody is meant to look up here
			var r := {"poly": Cd.rect2(minf(s * AISLE, s * WALL), a.y, maxf(s * AISLE, s * WALL), b.y), "y": 0.0, "h": 8.5, "c": at}
			if j == 0 and s > 0.0:
				_stair_hole(z, k, r["poly"], "smok.w")
			else:
				Rooms.ceiling(z, r, r["poly"], 8.5, {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.55, "board": "smok.w", "h": 0.26, "w": 0.22})
			if j == 4:
				_side_way(z, k, s, a, b, at)
				continue
			# the white arch across the aisle to the next bay
			for e: float in [-1.0, 1.0]:
				var zz := z1 + e * 0.45
				var cr := {"s": 1.75, "w": 2.5, "h": 6.9, "head": "persian", "n": 10, "deep": 0.9 if e < 0.0 else 0.0, "rev": "net", "sill": "", "orders": []}
				k.wall2(v2(s * AISLE, zz), v2(s * WALL, zz), v2(s * 14.0, zz + e), 0.0, 8.5, [cr], [[0.0, 1.12, "noir"], [1.12, 2.62, "sx." + str(HOUR[j if e < 0.0 else j + 1])], [2.62, 2.66, "net", 0.012], [2.66, 8.5, "net"]], {"solid": e < 0.0, "t": 0.9})
	# (what keeps the sun out behind the threads)
	for s: float in [-1.0, 1.0]:
		(z.sh as Cd).quad("shade", Vector3(s * 17.2, -0.3, -22.6), Vector3(s * 17.2, -0.3, 13.2), Vector3(s * 17.2, 8.9, 13.2), Vector3(s * 17.2, 8.9, -22.6), Vector3(s, 0, 0))
	# the foot of the stair: a bit of plain white wall between the door and the first threads on that side
	k.wall2(v2(WALL, Z0), v2(WALL, -18.78), v2(14.0, -20.0), 0.0, 8.5, [], [[0.0, 1.12, "noir"], [1.12, 8.5, "net"]], {"t": 1.6})
	k.sb("net", 15.30, 0.0, -18.80, 16.02, 8.5, -18.60, 0.0, "tb")


## a door in one of these walls
static func _door(s: float, w: float, h: float, deep: float) -> Dictionary:
	return {"s": s, "w": w, "h": h, "deep": deep, "head": "persian", "n": 10, "rev": "net", "sill": "blk", "orders": [[0.15, 0.05, "noir"]]}


## the last bay on either side: the way up to the dais, a door, and on the wall between them the beginning of it all (west) or what is still to come (east)
static func _side_way(z: Node3D, k: Cd, s: float, a: Vector2, b: Vector2, at: Vector2) -> void:
	var fr := Cd.wall_frame(a, b, at)
	var X := Vector2(fr.basis.x.x, fr.basis.x.z)
	var along := func(zz: float) -> float: return (v2(s * WALL, zz) - v2(fr.origin.x, fr.origin.z)).dot(X)
	var L := a.distance_to(b)
	var ops: Array = [_door(along.call(20.4), 1.2, 2.4, 2.3 if s < 0.0 else 3.0)]
	if s < 0.0:      # the first thread of all has a niche to itself
		ops.append({"s": along.call(16.1), "y": 0.36, "w": 1.0, "h": 5.4, "head": "persian", "n": 10, "deep": 0.55, "rev": "blk", "fill": "void", "fill_d": 0.55, "pic": false, "shut": true, "sill": "blk", "orders": [[0.20, 0.05, "noir"]]})
	k.wall2(a, b, at, 0.0, 8.5, ops, [[0.0, 1.12, "noir"], [1.12, 8.5, "net"]], {"t": 1.6})
	_dark(z, fr, L, 8.5, ops)
	if s < 0.0:
		var c := fr * Vector3(along.call(16.1), 0.0, -0.30)
		k.tube("thread", PackedVector3Array([c + Vector3(0, 0.36, 0), c + Vector3(0.002, 2.6, 0), c + Vector3(0, 5.70, 0)]), 0.0042, 6)
		k.lathe_at("bron", v2(c.x, c.z), PackedVector2Array([v2(0.05, 0.36), v2(0.05, 0.372), v2(0.012, 0.39), v2(0.0, 0.40)]), 14)
		z.spot(c + Vector3(-s * 0.18, 5.1, 0.0), c + Vector3(0, 0.6, 0), WARM, 5.5, 7.0, 13.0, {"shadow": false, "spec": 0.4, "nogi": true, "size": 0.03, "att": 0.9})
		return
	# two rods of hanks, dyed, dried and not yet asked for
	for y: float in [1.72, 2.66]:
		k.push(fr)
		k.tube("bron", PackedVector3Array([Vector3(along.call(14.35), y, 0.26), Vector3(along.call(18.65), y, 0.26)]), 0.014, 8, true)
		for q: float in [14.6, 16.5, 18.4]:
			k.tube("bron", PackedVector3Array([Vector3(along.call(q), y + 0.10, 0.0), Vector3(along.call(q), y, 0.26)]), 0.010, 6)
		for q in 17:
			if (q * 7 + int(y * 10.0)) % 11 < 2:      # (some have gone)
				continue
			k.put(_hank(k, q % 3), Transform3D(Basis(Vector3.UP, 0.10 * sin(q * 2.7)), Vector3(along.call(14.62 + 0.235 * q), y + 0.014, 0.26)))
		k.pop()


## a hank of thread over a rod (at the origin; the rod runs along x)
static func _hank(k: Cd, j: int, long := 0.62) -> String:
	var nm := "hank_%d_%d" % [j, int(long * 100.0)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + j
	var L := long + 0.03 * j
	for i in 9:
		var x := (i - 4.0) * 0.0125
		var l := L + rng.randf_range(-0.03, 0.02)
		var pts := PackedVector3Array()
		for q in 13:      # down the front, round the foot, up at the back
			var t := q / 12.0
			var an := PI * clampf((t - 0.40) / 0.20, 0.0, 1.0)
			var y := -l * clampf(t / 0.42, 0.0, 1.0) if t < 0.5 else -l * clampf((1.0 - t) / 0.42, 0.0, 1.0)
			pts.append(Vector3(x * (1.0 - 0.35 * sin(PI * clampf(-y / l, 0.0, 1.0))) + rng.randf_range(-0.002, 0.002), y, 0.026 * cos(an) * (0.5 + 0.5 * clampf(-y / 0.10, 0.0, 1.0))))
		p.tube("thread.d", pts, 0.0095, 5)
	p.lathe("mu.cm", PackedVector2Array([v2(0.040, -L * 0.52), v2(0.046, -L * 0.49), v2(0.040, -L * 0.46)]), 10)
	return nm


# ------------------------------------------------------------------ THE THREADS
## One petition is heard in a week, and it is heard like this: whoever asks stands on the stone and holds up one end of a red thread, and the Sultan has the
## other for as long as it takes. If it is granted the thread is strung in the aisle from the beam to the bar. If not it is cut over the raised hand, and hangs.
## So the wall is the state's memory, and can be read from across the hall: under the height of a raised hand it is red or it is black
static func _threads(z: Node3D, k: Cd) -> void:
	var pins := k.piece("warp_pins")
	for j in 20:
		pins.tube("bron", PackedVector3Array([Vector3(0, 0.0, 0.05 * j), Vector3(0, -0.055, 0.05 * j)]), 0.0052, 5, true)
	for j in 8:
		var s: float = PANES[j][0]
		var m0: float = BAYS[j]
		var L := float(BAYS[j + 1]) - m0
		var za: float = PANES[j][1]
		var zb := za + s * L
		var x := s * CUR
		k.piece_of("warp", Vector3(x, KERB, za), Vector3(x, KERB, zb), Vector3(x, BEAM, zb), Vector3(x, BEAM, za), Rect2(m0, -BEAM, L, BEAM - KERB))
		var z0 := minf(za, zb)
		var z1 := maxf(za, zb)
		k.sb("noir", minf(s * KX, s * 16.02), 0.0, z0, maxf(s * KX, s * 16.02), KERB, z1, 0.008, "b")
		k.bx("beam.k", minf(s * 15.36, s * 16.02), BEAM, z0 - 0.02, maxf(s * 15.36, s * 16.02), 8.52, z1 + 0.02, 0.012, "t")
		k.sol_box(minf(s * CUR, s * 17.4), 0.0, z0, maxf(s * CUR, s * 17.4), 8.5, z1)
		for q in int(L):
			k.put("warp_pins", Transform3D(Basis.IDENTITY, Vector3(s * 15.49, BEAM + 0.004, z0 + (L - int(L)) * 0.5 + 0.025 + q)))
		k.tube("bron", PackedVector3Array([Vector3(s * 15.485, KERB + 0.075, z0 + 0.03), Vector3(s * 15.485, KERB + 0.075, z1 - 0.03)]), 0.019, 10, true)
		for q in 5:
			k.lathe_at("bron", v2(s * 15.485, z0 + 0.12 + (L - 0.24) * q / 4.0), PackedVector2Array([v2(0.036, KERB), v2(0.036, KERB + 0.008), v2(0.011, KERB + 0.020), v2(0.011, KERB + 0.06)]), 10)
		# a gutter of oil on the other side of the aisle: everybody knows what would happen
		var mid := (z0 + z1) * 0.5
		var hl := minf(3.3, L * 0.5 - 0.2)
		k.bx("bron", minf(s * 12.52, s * 12.74), 8.02, mid - hl, maxf(s * 12.52, s * 12.74), 8.11, mid + hl, 0.012, "")
		var n := int(hl * 2.0 / 0.44)
		for q in n:
			k.lathe_at("g.flame", v2(s * 12.63, mid - hl + (q + 0.5) * hl * 2.0 / n), PackedVector2Array([v2(0.0, 8.112), v2(0.011, 8.128), v2(0.010, 8.150), v2(0.0, 8.185)]), 8)
		z.area(Vector3(s * 12.90, 8.03, mid), Vector3(s * 2.64, -4.3, 0.0).normalized(), hl * 2.0, 0.22, WARM, 6.4, 13.0, {"role": "eve", "by": 0.60, "spec": 0.35, "fog": 0.0})
	for j in REIGNS.size():      # a rod of bronze between one reign and the next, and on it a tag of horn with as many nails in it as there have been reigns
		var c := metre(float(REIGNS[j][0]) + (0.03 if j == 0 else (0.0 if j < 17 else 0.012)))
		k.tube("bron", PackedVector3Array([Vector3(float(c[0]) * 15.505, KERB + 0.01, c[1]), Vector3(float(c[0]) * 15.505, BEAM + 0.02, c[1])]), 0.0075 if j < 17 else 0.004, 8)
		if j < 17:
			var h := metre(float(REIGNS[j][0]) + (0.09 if j == 0 else 0.06))
			k.put(House.tag(k, j + 1), Transform3D(Basis(Vector3.UP, -float(h[0]) * PI * 0.5) * Basis(Vector3.BACK, 0.05 * sin(j * 2.9)), Vector3(float(h[0]) * 15.468, 1.86, h[1])))
	# lamps on the floor against the piers, for the lower half
	for s: float in [-1.0, 1.0]:
		for j in 5:
			for e: float in [-1.0, 1.0]:
				var zz := Z0 + B * j + e * 0.86
				if zz < Z0 or zz > 13.2 or (s > 0.0 and j == 0):
					continue
				k.put(_stand(k), Transform3D(Basis(Vector3.UP, zz * 3.1), Vector3(s * 12.86, 0.0, zz)))
				z.omni(Vector3(s * 12.95, 1.16, zz), WARM, 1.3, 5.6, {"role": "eve", "by": 0.5, "spec": 0.4, "nogi": e > 0.0, "fog": 0.2})
				k.sol_cyl(Vector3(s * 12.86, 0, zz), 0.13, 1.1)
	# where they are stringing now: a ladder, a basket, a stool, and the end of the one that is going up
	var now := metre(56.4)
	var zn: float = now[1]
	k.put(Craft.ladder(k, 7.9, 1.55), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(13.92, 0.0, zn + 0.34)))
	k.sol_box(13.85, 0.0, zn + 0.06, 14.5, 2.2, zn + 0.62)
	var bk := Vector3(14.62, 0.0, zn + 1.10)
	k.put(Shed.basket(k, "wo.#4a0d12", 0.24), Transform3D(Basis.IDENTITY, bk))
	for q: Array in [[0.0, 0.36], [2.2, 0.35], [4.0, 0.37]]:      # (hanks thrown over its rim)
		k.put(_hank(k, int(float(q[0])) % 3, 0.42), Transform3D(Basis(Vector3.UP, q[0]), bk + Vector3(sin(q[0]) * 0.27, q[1], cos(q[0]) * 0.27)))
	k.tube("thread", PackedVector3Array([Vector3(15.50, BEAM - 0.01, zn + 0.03), Vector3(15.36, 5.2, zn + 0.10), Vector3(15.12, 1.7, zn + 0.42), Vector3(14.86, 0.62, zn + 0.86), Vector3(14.66, 0.34, zn + 1.08)]), 0.0030, 5)
	z.prop("xanadu_common_stool", Vector3(14.45, 0.0, zn + 1.95), 0.6, 1.0, PALE)


## a lamp on a stem: basalt foot, bronze dish, three wicks
static func _stand(k: Cd) -> String:
	var nm := "warp_lamp"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	k.shadeless(nm)
	p.lathe("noir", PackedVector2Array([v2(0.13, 0.0), v2(0.13, 0.05), v2(0.10, 0.07)]), 20)
	p.lathe("bron", PackedVector2Array([v2(0.10, 0.07), v2(0.035, 0.12), v2(0.014, 0.24), v2(0.012, 0.62), v2(0.022, 0.65), v2(0.012, 0.68), v2(0.012, 0.98), v2(0.05, 1.01), v2(0.115, 1.045), v2(0.120, 1.062), v2(0.108, 1.058), v2(0.0, 1.035)]), 20)
	for j in 3:
		var a := TAU * j / 3.0
		p.lathe_at("g.flame", v2(cos(a) * 0.098, sin(a) * 0.098), PackedVector2Array([v2(0.0, 1.060), v2(0.010, 1.075), v2(0.009, 1.098), v2(0.0, 1.132)]), 8)
	return nm


## what keeps the sun out behind a piece of the hall's wall
static func _dark(z: Node3D, fr: Transform3D, L: float, h: float, ops: Array) -> void:
	var s: Cd = z.sh
	var holes: Array = []
	for op: Dictionary in ops:
		if not op.has("fill") or op.get("open", false):
			holes.append(Cd.line_of(op))
	s.push(fr)
	s.skin("shade", -0.5, L + 0.5, -0.3, h + 0.4, holes, -1.2, {"back": true})
	s.pop()


const SC := Vector2(14.25, -20.42)      # the spiral stair's middle
const TURN := TAU * 3.0 / 50.0
static func _stair_hole(z: Node3D, k: Cd, poly: PackedVector2Array, key: String) -> void:
	var hole := _hole()
	Rooms.flat_hole(k, key, poly, hole, 8.5, false)
	k.sweep("iron", hole, PackedVector2Array([v2(0.04, 0.0), v2(0.04, -0.03), v2(0.0, -0.03)]), 8.5, {"closed": true, "flip": true})


## the hole over the stair: the round less the sector one steps off to
static func _hole() -> PackedVector2Array:
	var p := PackedVector2Array([SC + v2(0.0, 0.16)])
	for j in 31:
		var a := PI * 0.5 + 1.15 + (TAU - 1.15) * j / 30.0
		p.append(SC + v2(cos(a), sin(a)) * 1.46)
	return p


# ------------------------------------------------------------------ the galleries
static func _galleries(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var fl := Cd.rect2(minf(s * AISLE, s * WALL), Z0, maxf(s * AISLE, s * WALL), -Z0)
		if s > 0.0:
			Rooms.flat_hole(k, "floorw", fl, _hole(), GAL)
			for q: PackedVector2Array in Rooms.cut(Cd.rect2(AISLE, Z0, WALL, -18.0), [_hole()]):
				k.sol_floor(q, GAL)
			k.sol_floor(Cd.rect2(AISLE, -18.0, WALL, -Z0), GAL)
			_spiral(z, k)
		else:
			k.flat("floorw", fl, GAL)
			k.sol_floor(fl, GAL)
		var a := v2(s * WALL, Z0)
		var b := v2(s * WALL, -Z0)
		var ops: Array = []
		for j in 5:
			var zz := Z0 + B * (j + 0.5) + (0.8 if j == 0 else (-0.8 if j == 4 else 0.0))
			ops.append({"s": 22.0 + (-1.0 if s < 0.0 else 1.0) * zz, "y": 1.0, "w": 2.6, "h": 3.3, "head": "persian", "n": 8, "deep": 1.5, "rev": "net", "fill": "ja.wh", "fill_d": 0.55, "pic": false, "open": true, "shut": true, "day": true,
				"orders": [[0.18, 0.04, "net"]]})
		if s < 0.0:
			ops[4]["s"] = 22.0 - 16.6
			ops.append(_door(22.0 - 21.0, 1.2, 2.2, 2.3).merged({"sill": "floorw"}, true))
		var fr := Cd.wall_frame(a, b, Vector2.ZERO, GAL)
		k.wall2(a, b, Vector2.ZERO, GAL, GAL + 5.0, ops, [[GAL, GAL + 0.16, "wal"], [GAL + 0.16, GAL + 5.0, NIGHT]], {"t": 1.6})
		_dark(z, fr, 44.0, 5.0, ops)
		for op: Dictionary in ops:
			if op.get("day", false):
				z.area(fr * Vector3(op["s"], 2.7, 0.10), fr.basis.z, 2.3, 2.8, Color(0.93, 0.97, 1.0), 1.5, 26.0, {"role": "day", "spec": 0.0, "fog": 0.0})      # (its own gleam would be a white square on the black floor, and no window's)
		var r := {"poly": fl, "y": GAL, "h": 5.0, "c": v2(s * 14.0, 0)}
		Rooms.ceiling(z, r, fl, GAL + 5.0, {"k": "beams", "beam": "beam.k", "board": "wd.#743523", "gold": "iron", "bracket": "beam.k", "gap": 1.1, "w": 0.18, "h": 0.24})
		for e: float in [-1.0, 1.0]:      # the galleries' two ends
			k.wall2(v2(s * AISLE, e * 22.0), v2(s * WALL, e * 22.0), v2(s * 14.0, 0), GAL, GAL + 5.0, [], [[GAL, GAL + 0.16, "wal"], [GAL + 0.16, GAL + 5.0, NIGHT]])
		for j in 7:      # seven runners, one laid a little over the other
			k.put(Parts.rug(k, ["kl.awayo", "kl.sadu"][j % 2], 1.10, 4.70, "wo.#3a1d18", "mu.cm"), Transform3D(Basis(Vector3.UP, 0.010 * sin(j * 4.1 + s)) * Basis(Vector3.RIGHT, 0.0021), Vector3(s * 14.5 + 0.02 * sin(j * 2.7), GAL + 0.008, -13.5 + 4.5 * j)))
		# the ladies' places at the screens. There is no lamp up here: it was asked for once
		for j in 4:
			var mid := Z0 + B * (j + 0.5)
			for q: float in [-1.7, -0.55, 0.65, 1.75]:
				var zz := mid + q + 0.10 * sin(mid * 3.0 + q * 5.0)
				if s > 0.0 and zz < -18.2:
					continue
				k.put(Parts.cushion(k, ["br.suns", "br.horn", "br.opal", "br.purp", "br.arch"][absi(int(zz * 7.0)) % 5], 0.56, 0.56, 0.16, "wo.#3a332c"), Transform3D(Basis(Vector3.UP, s * PI * 0.5 + 0.2 * sin(zz * 9.0)), Vector3(s * 13.05, GAL + 0.004, zz)))
			if (j + (0 if s < 0.0 else 1)) % 2 == 1:
				k.put(_wager(k), Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 13.12, GAL, mid + 0.05)))


## what goes on behind the screens: a tray, a bowl of white beans, a bowl of black ones, and what has been staked
static func _wager(k: Cd) -> String:
	var nm := "wager"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	p.prism("wal", Cd.ring(24, 0.235), 0.0, 0.028, {})
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.105, 0.028, -0.055)))
		p.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.036, 0.0), v2(0.038, 0.006), v2(0.074, 0.040), v2(0.076, 0.043), v2(0.071, 0.041), v2(0.034, 0.010), v2(0.0, 0.009)]), 18)
		p.pop()
		for j in 26:
			var a := TAU * j * 0.382
			var r := 0.056 * sqrt((j + 0.5) / 26.0)
			p.ball("pt.#d9d2c0" if s < 0.0 else "pt.#1c1714", Vector3(s * 0.105 + cos(a) * r, 0.028 + 0.030 + 0.010 * (1.0 - r / 0.056), -0.055 + sin(a) * r), 0.0078, 6, 0.72)
	for j in 9:
		p.ball("pt.#d9d2c0" if j % 3 == 0 else "pt.#1c1714", Vector3(-0.11 + 0.028 * j, 0.034, 0.10 + 0.02 * sin(j * 2.2)), 0.0078, 6, 0.72)
	return nm


## up to the east gallery: three turns round a white newel
static func _spiral(z: Node3D, k: Cd) -> void:
	k.helix("cal", SC, 0.16, 1.40, 0.0, PI * 0.5, TURN, GAL / 50.0, 50, {"thick": 0.22, "nose": "cu.sl", "per": 3})
	k.push(Transform3D(Basis.IDENTITY, Vector3(SC.x, 0, SC.y)))
	k.lathe("net", PackedVector2Array([v2(0.17, 0), v2(0.17, GAL + 1.1), v2(0.22, GAL + 1.14), v2(0.20, GAL + 1.24), v2(0.0, GAL + 1.38)]), 24)
	k.sol_cyl(Vector3.ZERO, 0.17, GAL + 1.1)
	k.pop()
	var rail := PackedVector3Array()
	for j in 50 * 2 - 6:
		var th := PI * 0.5 + TURN * j * 0.5
		var p := Vector3(SC.x + cos(th) * 1.36, GAL / 50.0 * (j * 0.5 + 0.5) + 0.92, SC.y + sin(th) * 1.36)
		rail.append(p)
		if j % 2 == 0:
			k.tube("bron", PackedVector3Array([p - Vector3(0, 0.90, 0), p]), 0.009, 6)
	k.tube("wal", rail, 0.026, 8, true)
	k.helix_guard(SC, 1.40, 1.0, 0.0, PI * 0.5, TURN, GAL / 50.0, 3, 47)
	var g := PackedVector3Array()
	for j in 24:
		var a := PI * 0.5 + 1.15 + (TAU - 1.25) * j / 23.0
		g.append(Vector3(SC.x + cos(a) * 1.52, GAL, SC.y + sin(a) * 1.52))
	k.parapet("net", "ja.wh", g, 0.98, {"gold": "net", "bay": 0.42})
	var e := Vector2.from_angle(PI * 0.5 + 1.15)      # (and across the landing's end, from the newel to where that begins)
	k.handrail("bron", PackedVector3Array([Vector3(SC.x + e.x * 0.18, GAL, SC.y + e.y * 0.18), Vector3(SC.x + e.x * 1.52, GAL, SC.y + e.y * 1.52)]), 0.45)


# ------------------------------------------------------------------ the two ends of the nave
static func _ends(z: Node3D, k: Cd) -> void:
	# the north wall: the great door, and over it the wheel
	var a := v2(-NAVE, Z0)
	var b := v2(NAVE, Z0)
	var door := {"s": 10.0, "w": 4.4, "h": 8.0, "head": "persian", "n": 14, "deep": 1.32, "rev": "fs." + str(HOUR[0]), "sill": "blk", "orders": [[0.62, 0.12, "noir"], [0.26, 0.10, "zel.k"], [0.020, 0.04, "bron"]]}
	var W := Plan.WHEEL_WIN
	var wheel := {"s": 10.0, "y": W.x - W.y, "w": W.y * 2.0, "h": W.y * 2.0, "head": "circle", "n": 24, "deep": 1.15, "rev": "net", "shut": true, "fill": z.mats.call("pic", "gl.wheel", 10.0, 10.0), "fill_d": 0.72, "pic": true,
		"orders": [[0.50, 0.12, "noir"], [0.020, 0.06, "bron"]]}
	var holes := [Cd.hole(door), Cd.hole(wheel)]
	k.on_wall(a, b, Vector2.ZERO)
	k.opening(door)
	k.opening(wheel)
	for q: Array in _bands(z, 0):
		k.skin(q[2], 0.0, 20.0, q[0], q[1], holes, 0.0)
	k.skin(_upper(z, 0), 0.0, 20.0, FACE, SPRING, holes, 0.0)
	_lunette(k, _upper(z, 0), [holes[1]])
	var tp := Geometry2D.intersect_polygons(Cd.line_of(door), Cd.rect2(0.0, 5.92, 20.0, 9.0))
	for q: PackedVector2Array in tp:
		k.plate("ja.k", q, -0.95)
		k.plate("ja.k", q, -1.02, {"back": true})
	k.bx("wal", 7.8, 5.56, -1.15, 12.2, 5.92, -0.82, 0.0, "ew")
	# the wheel's stone: sixteen spokes before the glass, a hub
	k.push(Transform3D(Basis.IDENTITY, Vector3(10.0, W.x, -0.60)))
	k.put(k.wheel_part("bron", 16, 0.022), Transform3D(Basis.from_scale(Vector3(W.y, W.y, 2.2)), Vector3.ZERO))
	k.pop()
	k.walls_solid(20.0, 0.0, 24.5, [door], 1.3)
	for s: float in [-1.0, 1.0]:      # its two songs, over the door's shoulders
		k.frieze("ink.k", ["decree"] if s < 0 else ["thread"], 10.0 + (s * 6.4 - 3.0), 6.0, 8.56, 0.52, 0.02, {"gold": "bron"})
	k.pop()
	var f0 := Cd.wall_frame(a, b, Vector2.ZERO)
	z.wants.append_array(["wal", "bron", "iron"])
	z.leaves("Great", Transform3D(f0.basis, f0 * Vector3(10.0, 0.0, -1.02)), 4.4, 5.55, func(g: Cd, s: float) -> void:
		var x0 := 0.0 if s < 0.0 else -2.19
		g.bx("wal", x0, 0.015, -0.06, x0 + 2.19, 5.54, 0.06, 0.01)
		for e: float in [-1.0, 1.0]:      # five planks of walnut between two frames, a grid of bronze nails, no two rows of one hammer
			for q: Array in [[0.0, 0.015, 0.20, 5.54], [1.99, 0.015, 2.19, 5.54], [0.20, 0.015, 1.99, 0.30], [0.20, 5.24, 1.99, 5.54], [0.20, 2.62, 1.99, 2.86]]:
				g.bx("wal", x0 + q[0], q[1], e * 0.078 - 0.018, x0 + q[2], q[3], e * 0.078 + 0.018, 0.006)
			for y in 15:
				for i in 7:
					var yy := 0.50 + 0.335 * y
					if absf(yy - 2.74) < 0.20:
						continue
					g.ball("bron", Vector3(x0 + 0.32 + 0.258 * i, yy, e * 0.060), 0.026, 8, 1.0)
			var hx := (2.09 if s < 0.0 else 0.10) + x0
			g.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(hx, 1.32, e * 0.094)))
			g.lathe_z("bron", Vector3.ZERO, 0.085, 0.03, 20)
			g.pop()
			var rg := PackedVector3Array()
			for j in 25:
				rg.append(Vector3(hx + sin(TAU * j / 24.0) * 0.12, 1.20 - cos(TAU * j / 24.0) * 0.12, e * 0.132))
			g.tube("bron", rg, 0.012, 8), {"stay": true, "full": 1.50, "way": 1.0})
	var sh: Cd = z.sh
	sh.push(f0)
	sh.skin("shade", -7.0, 27.0, -0.3, 26.5, [Cd.line_of(door)], -1.25, {"back": true})
	sh.pop()
	# the south wall over the apse: the wheel again, in gold, with no light behind it
	k.on_wall(v2(-NAVE, -Z0), v2(NAVE, -Z0), Vector2.ZERO)
	k.skin(_upper(z, 4), 0.0, 20.0, 13.9, SPRING, [])
	_lunette(k, _upper(z, 4), [])
	k.lathe_z("noir", Vector3(10.0, 18.7, 0.010), 3.62, 0.03, 64)      # (on a disc of the floor's black)
	k.put(k.wheel_part(G, 16, 0.022), Transform3D(Basis.from_scale(Vector3(3.3, 3.3, 3.0)), Vector3(10.0, 18.7, 0.06)))
	k.pop()
	sh.push(Cd.wall_frame(v2(-NAVE, -Z0), v2(NAVE, -Z0), Vector2.ZERO))
	sh.skin("shade", -7.0, 27.0, -0.3, 26.5, [], -1.4, {"back": true})
	sh.pop()
	# the aisles' ends
	for s: float in [-1.0, 1.0]:
		for e: float in [-1.0, 1.0]:
			k.wall2(v2(s * AISLE, e * 22.0), v2(s * WALL, e * 22.0), v2(s * 14.0, 0), 0.0, 8.5, [], [[0.0, 1.12, "noir"], [1.12, 2.62, "sx." + str(HOUR[0 if e < 0.0 else 4])], [2.62, 2.66, "net", 0.012], [2.66, 8.5, "net"]])
	# two benches for those who open it
	for s: float in [-1.0, 1.0]:
		z.prop("xanadu_common_bench", Vector3(s * 6.6, 0.0, Z0 + 0.42), 0.0, 1.0, PALE)


## what is above the springing at an end of the nave, up to the vault, with round holes (in that wall's frame)
static func _lunette(k: Cd, key: String, holes: Array) -> void:
	var l := Cd._vault_line("persian", A + 0.02, SPRING, 16)
	for i in l.size():
		l[i] += v2(10.0, 0.0)
	for h in 2:
		var half := Geometry2D.intersect_polygons(l, Cd.rect2(-1.0 if h == 0 else 10.0, 0.0, 10.0 if h == 0 else 21.0, 40.0))
		for p: PackedVector2Array in half:
			var q: Array = [p]
			for c: PackedVector2Array in holes:
				var nx: Array = []
				for x: PackedVector2Array in q:
					nx.append_array(Geometry2D.clip_polygons(x, c))
				q = nx
			for x: PackedVector2Array in q:
				if absf(Cd.area2(x)) > 1e-3:
					k.plate(key, x, 0.0)


# ------------------------------------------------------------------ the net
static func _vault(z: Node3D, k: Cd) -> void:
	var l := Cd._vault_line("persian", A, SPRING, 14)
	var f := k.buf("vnet")      # (cd_net.gdshader finds the ribs again from x and z, and how steep it is from the way it faces: so that runs on from piece to piece)
	var nr_: Array = []
	for j in l.size():
		var n := Vector2.ZERO
		for i: int in [j - 1, j]:
			if i >= 0 and i < l.size() - 1 and not (j == l.size() / 2 and i == j):      # (but for the crease along the crown)
				n += Vector2(l[i + 1].y - l[i].y, -(l[i + 1].x - l[i].x)).normalized()
		nr_.append(n.normalized())
	for j in l.size() - 1:
		var base := f.v.size()
		var n0: Vector2 = nr_[j]
		var n1: Vector2 = nr_[j + 1]
		if j == l.size() / 2:
			n0 = Vector2(-(nr_[j] as Vector2).x, (nr_[j] as Vector2).y)
		for q: Array in [[l[j], Z0, n0], [l[j + 1], Z0, n1], [l[j + 1], -Z0, n1], [l[j], -Z0, n0]]:
			f.v.append(k.xf * Vector3(q[0].x, q[0].y, q[1]))
			f.n.append((k.xf.basis * Vector3(q[2].x, q[2].y, 0.0)).normalized())
			f.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
			f.u.append(v2(q[0].x + A, float(q[1]) - Z0))
		var cw := (f.v[base + 1] - f.v[base]).cross(f.v[base + 2] - f.v[base]).dot(f.n[base]) < 0.0
		f.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))
	var knot := {}
	for m: int in [-2, 2, -1, 1]:
		for i in range(-2, 8):
			var za := Z0 + B * i
			var zb := za + B * m
			var t0 := 0.0
			var t1 := 1.0
			var g := zb - za
			for lim: float in [Z0, -Z0]:
				var t := (lim - za) / g
				if (lim < 0.0) == (g > 0.0):
					t0 = maxf(t0, t)
				else:
					t1 = minf(t1, t)
			if t1 - t0 < 0.03:
				continue
			var p := v2(-A, za).lerp(v2(A, zb), t0)
			var q := v2(-A, za).lerp(v2(A, zb), t1)
			var e: Array = Cd.on_vault_line(l, p, q, maxi(6, roundi(p.distance_to(q) / 0.75)))
			var big := absi(m) == 2
			k.strap("net", e[0], e[1], 0.34 if big else 0.27, 0.30 if big else 0.22)
			for t: float in ([0.25, 0.5, 0.75, 1.0 / 3.0, 2.0 / 3.0] if big else [0.5, 1.0 / 3.0, 2.0 / 3.0]):
				var c := v2(-A, za).lerp(v2(A, zb), t)
				if absf(c.y) < 21.7:
					knot[c.snappedf(0.05)] = absf(c.x) < 0.1
	for c: Vector2 in knot:
		var q := Cd.on_vault(l, clampf(c.x, -A + 0.02, A - 0.02))
		var nr: Vector3 = Vector3.DOWN if knot[c] else q[1]
		var up := Vector3(0, 0, 1)
		var bas := Basis(up.cross(-nr).normalized(), -nr, up)
		k.put(_knot(k, knot[c]), Transform3D(bas, Vector3(c.x, q[0] - (0.12 if knot[c] else 0.0), c.y)))
	var roof: Cd = z.sh
	roof.push(Transform3D.IDENTITY)
	for s: float in [-1.0, 1.0]:
		roof.quad("shade", Vector3(s * 18.2, 13.4, -24), Vector3(s * 18.2, 13.4, 24), Vector3(0.0, 27.5, 24), Vector3(0.0, 27.5, -24), Vector3(s, 1.4, 0).normalized())
	roof.pop()


## what is set over a crossing of ribs: a star of stucco with a boss; along the crown a bigger one, with a bud under it (its y points into the vault)
static func _knot(k: Cd, crown: bool) -> String:
	var nm := "knot_%s" % crown
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var r := 0.56 if crown else 0.32
	var star := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16
		star.append(v2(cos(a), sin(a)) * r * (1.0 if j % 2 == 0 else 0.76))
	p.taper("net", Cd.scaled(star, 0.80), -0.42 if crown else -0.36, star, -0.20 if crown else -0.18, {"bot": true, "top": false})
	p.lathe("bron" if crown else "net", PackedVector2Array([v2(0.0, -0.70), v2(0.03, -0.64), v2(0.07, -0.56), v2(0.05, -0.49), v2(0.10, -0.43), v2(0.115, -0.41)] if crown else [v2(0.0, -0.40), v2(0.05, -0.385), v2(0.075, -0.355)]), 16)
	return nm


# ------------------------------------------------------------------ the peacock's apse
static func _apse(z: Node3D, k: Cd) -> void:
	var top := FACE - 0.05
	var w := 8.0
	var h := 11.3
	var arch := {"s": 6.1, "y": DAIS, "w": w, "h": h, "head": "persian", "n": 16, "deep": 0.62, "rev": "noir", "sill": "", "shut": true,
		"orders": [[0.025, -0.05, G], [0.44, 0.12, "zel.k"], [0.025, 0.10, G]]}
	# the front: black stone, 25 cm before the white wall, with the hall's strings let into it upright, in gold, as fine as they could be cut
	var a := v2(-6.1, AP - 0.25)
	var b := v2(6.1, AP - 0.25)
	k.on_wall(a, b, Vector2.ZERO)
	var door_like := arch.duplicate()
	door_like.erase("y")      # (its foot is the dais: no sill)
	door_like["h"] = h
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, DAIS, 0)))
	k.opening(door_like)
	var holes := [Cd.hole(door_like)]
	k.skin("noir", 0.0, 12.2, 0.0, top - DAIS, holes)
	var over := Cd.grow(Cd.line_of(door_like), 0.60, false)
	var last := top - DAIS - 1.30
	for q in 46:
		var x := 0.1375 + 0.265 * q
		var y0 := 0.0
		for j in over.size() - 1:
			var p := over[j]
			var r := over[j + 1]
			if (p.x - x) * (r.x - x) <= 0.0 and absf(p.x - r.x) > 1e-5:
				y0 = maxf(y0, lerpf(p.y, r.y, (x - p.x) / (r.x - p.x)))
		if y0 < last - 0.1:
			k.bx(G, x - 0.0055, y0, -0.01, x + 0.0055, last, 0.004, 0.0, "tbn")
	for y: float in [last, last + 0.90]:
		k.bx(G, 0.0, y, -0.01, 12.2, y + 0.014, 0.012, 0.0, "n")
	k.frieze("ink.k", ["decree"], 0.9, 10.4, last + 0.14, 0.62, 0.012, {"gold": G})
	k.walls_solid(12.2, 0.0, top - DAIS, [door_like.merged({"shut": false}, true)], 0.6)
	k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:      # its two edges, and the white wall beside it with its niches
		k.quad("noir", Vector3(s * 6.1, DAIS, AP - 0.25), Vector3(s * 6.1, DAIS, AP), Vector3(s * 6.1, top, AP), Vector3(s * 6.1, top, AP - 0.25), Vector3(s, 0, 0))
		var p := v2(s * 6.1, AP)
		var q := v2(s * NAVE, AP)
		var ops: Array = []
		for y: float in [DAIS + 0.9, DAIS + 5.4, DAIS + 9.4]:
			ops.append({"s": 1.95, "y": y, "w": 1.7, "h": 3.4 if y < 9.0 else 2.6, "head": "persian", "n": 8, "deep": 0.3, "rev": "net", "shut": true, "orders": [[0.03, -0.03, "net"], [0.16, 0.07, "noir"], [0.02, 0.02, G]],
				"niche": {"back": "leafg.v", "hood": ["leafg.v", "gz.#0d2c30"], "edge": G, "deep": 0.16, "tiers": 4, "cells": 7, "floor": "noir"}})
		k.wall2(p, q, Vector2.ZERO, 0.0, top, ops, [[DAIS, DAIS + 0.7, "noir"], [DAIS + 0.7, top, "gn." + str(HOUR[4])]], {"t": 3.0})
	k.crest("net", PackedVector2Array([v2(-NAVE, AP - 0.12), v2(NAVE, AP - 0.12)]), top, 0.42, 0.44, {"kind": "leaf", "t": 0.03})
	k.flat("net", Cd.rect2(-NAVE, AP - 0.25, NAVE, -Z0), top)
	# the hollow: the train, and old gold over it
	var c := Vector3(0.0, DAIS, AP - 0.25 + 0.62)
	var R := w * 0.5 + 0.03
	var up := Cd.rise_of("persian", w)
	var sp := h - up
	var dw := 0.36      # (half the way in from the dock behind the throne, in radians)
	var dh := 3.6
	k.push(Transform3D(Basis.IDENTITY, c))
	z.mats.mat("train").set_shader_parameter("size", v2(PI * R, sp))
	var half := PI * 0.5
	_curved(k, "train", R, half, 0.0, sp, dw, dh)
	for e: Array in [[0.0, 0.05], [sp - 0.03, 0.03]]:
		k.lathe(G, PackedVector2Array([v2(R, e[0]), v2(R - 0.03, e[0] + 0.005), v2(R - 0.03, float(e[0]) + float(e[1])), v2(R, float(e[0]) + float(e[1]) + 0.005)]), 36, 0.0 if e[0] > 1.0 else PI * 0.5 + dw, PI, true)
		if e[0] < 1.0:
			k.lathe(G, PackedVector2Array([v2(R, e[0]), v2(R - 0.03, e[0] + 0.005), v2(R - 0.03, float(e[0]) + float(e[1])), v2(R, float(e[0]) + float(e[1]) + 0.005)]), 36, 0.0, PI * 0.5 - dw, true)
	var tiers := 11
	var hi := up / (tiers - 1)
	var rs := PackedFloat32Array([R])
	for t in range(1, tiers + 1):
		rs.append(Cd.half_at("persian", w * 0.5, up * (t - 1) / float(tiers - 1)) + 0.03 if t < tiers else 0.02)
	k.honey_ring(["leafg.v", "leafg.v", "gz.#0d2c30", "leafg.v", "leafg.v", "blk", "leafg.v", "leafg.v", "gz.#0d2c30", "leafg.v"], G, Vector2.ZERO, rs, sp, hi, 32, 0.0, PI)
	for q in 9:      # (what is solid of the hollow: the wall behind, but for the way in)
		var a0 := PI * q / 9.0
		var a1 := PI * (q + 1) / 9.0
		if (a0 + a1) * 0.5 > PI * 0.5 - dw and (a0 + a1) * 0.5 < PI * 0.5 + dw:
			continue
		var pts := PackedVector3Array()
		for an: float in [a0, a1]:
			for rr: float in [R, R + 0.7]:
				pts.append(Vector3(cos(an) * rr, 0, sin(an) * rr))
				pts.append(Vector3(cos(an) * rr, 5.0, sin(an) * rr))
		k.sol_hull(pts)
	k.pop()
	# the two leaves behind the throne: they are part of the picture until he comes
	z.wants.append_array(["train", "beam", "plank"])
	z.leaves("Hidden", Transform3D(Basis.IDENTITY, c + Vector3(0, 0, cos(dw) * R)), sin(dw) * R * 2.0, dh, func(g: Cd, s: float) -> void:
		g.push(Transform3D(Basis.IDENTITY, Vector3(-s * sin(dw) * R, 0, -cos(dw) * R)))
		_curved(g, "train", R, half, 0.0, sp, dw, dh, s)
		g.pop()
		var x := -s * sin(dw) * R
		var x0 := minf(0.0, x)
		var x1 := maxf(0.0, x)
		g.bx("plank", x0, 0.02, 0.28, x1, dh - 0.02, 0.31, 0.0, "")
		for q: Array in [[x0, 0.02, x0 + 0.10, dh - 0.02], [x1 - 0.10, 0.02, x1, dh - 0.02], [x0, 0.02, x1, 0.16], [x0, 1.70, x1, 1.82], [x0, dh - 0.16, x1, dh - 0.02]]:
			g.bx("beam", q[0], q[1], 0.31, q[2], q[3], 0.37, 0.004, "n"), {"way": -1.0, "near": 2.4, "speed": 0.8})


## the picture on the hollow wall: `half` radians either side of its middle, from y0 to y1; the way in (dw, dh) left out, or (leaf: -1, 1) only that half of it
static func _curved(k: Cd, key: String, r: float, half: float, y0: float, y1: float, dw: float, dh: float, leaf := 0.0) -> void:
	var b := k.buf(key)
	var cols := 40
	var xs := PackedFloat32Array()
	for j in cols + 1:
		xs.append(-half + 2.0 * half * j / cols)
	xs.append_array([-dw, 0.0, dw])
	xs.sort()
	for i in xs.size() - 1:
		var t0 := xs[i]
		var t1 := xs[i + 1]
		if t1 - t0 < 1e-5:
			continue
		var m := (t0 + t1) * 0.5
		var inside := absf(m) < dw
		var lo := y0
		var hi := y1
		if leaf != 0.0:
			if not inside or signf(m) != signf(leaf):
				continue
			hi = dh
		elif inside:
			lo = dh
		var base := b.v.size()
		for q: Array in [[t0, lo], [t1, lo], [t1, hi], [t0, hi]]:
			var a: float = PI * 0.5 - q[0]
			b.v.append(k.xf * Vector3(cos(a) * r, q[1], sin(a) * r))
			b.n.append((k.xf.basis * Vector3(-cos(a), 0, -sin(a))).normalized())
			var T := (k.xf.basis * Vector3(-sin(a), 0, cos(a))).normalized()
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(v2(clampf(0.5 - q[0] / (2.0 * half), 0.0005, 0.9995), 1.0 - (float(q[1]) - y0) / (y1 - y0)))
		var N := b.n[base]
		var cw := (b.v[base + 1] - b.v[base]).cross(b.v[base + 2] - b.v[base]).dot(N) < 0.0
		b.i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3] if cw else [base, base + 2, base + 1, base, base + 3, base + 2]))


# ------------------------------------------------------------------ the dais
static func _dais(z: Node3D, k: Cd) -> void:
	var p := PackedVector2Array([v2(-NAVE, DZ), v2(NAVE, DZ), v2(NAVE, AP), v2(4.05, AP)])
	for j in 19:
		var a := PI * j / 18.0
		p.append(v2(cos(a) * 4.05, AP + 0.35 + sin(a) * 4.05))
	p.append_array([v2(-4.05, AP), v2(-NAVE, AP)])
	k.flat("noir", p, DAIS)      # (black, so that the train is seen twice)
	k.sol_box(-NAVE, -0.2, DZ, NAVE, DAIS, 24.0)
	# six risers of white marble, as sharp as on the day they were laid: he comes from behind, and nobody else may
	var n := 6
	var rise := DAIS / n
	for j in n:
		var zz := DZ - 0.36 * (n - 1 - j)
		var y := rise * (j + 1)
		var x := 4.4
		k.quad("cal", Vector3(-x, y - rise, zz), Vector3(x, y - rise, zz), Vector3(x, y, zz), Vector3(-x, y, zz), Vector3.FORWARD)
		if j < n - 1:
			k.quad("cal", Vector3(-x, y, zz), Vector3(x, y, zz), Vector3(x, y, zz + 0.36), Vector3(-x, y, zz + 0.36), Vector3.UP)
		k.bx(G, -x, y - 0.006, zz - 0.004, x, y + 0.0015, zz + 0.004, 0.0, "ews")
	k.sol_hull(PackedVector3Array([Vector3(-4.4, 0, DZ - 0.36 * n + 0.10), Vector3(4.4, 0, DZ - 0.36 * n + 0.10), Vector3(-4.4, DAIS, DZ + 0.1), Vector3(4.4, DAIS, DZ + 0.1), Vector3(-4.4, 0, DZ + 0.1), Vector3(4.4, 0, DZ + 0.1)]))
	for s: float in [-1.0, 1.0]:
		var x0 := s * 4.4
		var x1 := s * 6.5
		k.sb("noir", minf(x0, x1), 0.0, DZ - 1.95, maxf(x0, x1), 0.62, DZ + 0.02, 0.012, "bs")
		k.put(_tree(k, 2.3), Transform3D(Basis(Vector3.UP, 0.3), Vector3(s * 5.45, 0.62, DZ - 1.0)))
		k.sol_cyl(Vector3(s * 5.45, 0.62, DZ - 1.0), 0.30, 2.2)
		z.omni(Vector3(s * 5.45, 2.35, DZ - 1.0), WARM, 2.0, 8.0, {"role": "eve", "by": 0.45, "spec": 0.12})
		z.figure("res://data/citadel/props/cd_incense_censer_brazier.glb", Vector3(s * 7.65, 0.0, DZ - 1.15), s * 0.25, 1.50)
		k.sol_cyl(Vector3(s * 7.65, 0.0, DZ - 1.15), 0.50, 1.50)
		# the dais' front beside the steps, a low rail over it
		k.quad("cal", Vector3(x1, 0, DZ), Vector3(s * NAVE, 0, DZ), Vector3(s * NAVE, DAIS, DZ), Vector3(x1, DAIS, DZ), Vector3.FORWARD)
		k.quad("cal", Vector3(x0, 0.6, DZ), Vector3(x1, 0.6, DZ), Vector3(x1, DAIS, DZ), Vector3(x0, DAIS, DZ), Vector3.FORWARD)
		k.bx(G, minf(x0, s * NAVE), DAIS - 0.006, DZ - 0.004, maxf(x0, s * NAVE), DAIS + 0.0015, DZ + 0.004, 0.0, "ews")
		k.parapet("net", "ja.wh", PackedVector3Array([Vector3(s * 4.6, DAIS, DZ + 0.14), Vector3(s * 9.4, DAIS, DZ + 0.14)]), 0.72, {"gold": "bron", "bay": 1.2})
		# up to it from the aisle, within the arch
		for j in 6:
			var xx := s * (12.35 - 0.30 * j)
			var y := rise * (j + 1)
			var g := s * (12.35 - 0.30 * (j + 1)) if j < 5 else s * NAVE
			k.quad("cal", Vector3(xx, y - rise, 14.4), Vector3(xx, y - rise, 17.8), Vector3(xx, y, 17.8), Vector3(xx, y, 14.4), Vector3(s, 0, 0))
			k.quad("cal", Vector3(xx, y, 14.4), Vector3(xx, y, 17.8), Vector3(g, y, 17.8), Vector3(g, y, 14.4), Vector3.UP)
		k.sol_hull(PackedVector3Array([Vector3(s * 12.6, 0, 14.4), Vector3(s * 12.6, 0, 17.8), Vector3(s * 10.8, DAIS, 14.4), Vector3(s * 10.8, DAIS, 17.8), Vector3(s * NAVE, DAIS, 14.4), Vector3(s * NAVE, DAIS, 17.8), Vector3(s * NAVE, 0, 14.4), Vector3(s * NAVE, 0, 17.8)]))


## a lamp in five storeys, of brass that is rubbed with tamarind every new moon: dish over dish, a wick at every lip
static func _tree(k: Cd, h := 1.9, n := 5) -> String:
	var nm := "lamp_tree_%d_%d" % [int(h * 100), n]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 160.0)
	k.shadeless(nm)
	var q := h / 1.9
	p.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.25 * q, 0.0), v2(0.26 * q, 0.02), v2(0.24 * q, 0.045), v2(0.15 * q, 0.07), v2(0.10 * q, 0.14 * q), v2(0.045 * q, 0.20 * q), v2(0.030 * q, 0.30 * q), v2(0.048 * q, 0.335 * q), v2(0.026 * q, 0.37 * q), v2(0.021 * q, h * 0.97), v2(0.036 * q, h * 0.98), v2(0.020 * q, h), v2(0.0, h + 0.10 * q)]), 26)
	for t in n:
		var f := t / float(n - 1)
		var y := lerpf(h * 0.34, h * 0.92, f)
		var r := lerpf(0.30, 0.125, f) * q
		p.lathe("brass", PackedVector2Array([v2(0.020, y - 0.040), v2(r * 0.55, y - 0.030), v2(r, y), v2(r * 1.03, y + 0.013), v2(r * 0.975, y + 0.012), v2(r * 0.55, y - 0.012), v2(0.020, y - 0.018)]), 30)
		var m := maxi(5, roundi(r * 40.0))
		for j in m:
			var a := TAU * (j + 0.5 * (t % 2)) / m
			p.lathe_at("g.flame", v2(cos(a) * r * 0.955, sin(a) * r * 0.955), PackedVector2Array([v2(0.0, y + 0.010), v2(0.0085, y + 0.022), v2(0.0080, y + 0.040), v2(0.0, y + 0.068)]), 7)
	return nm


# ------------------------------------------------------------------ what stands in it
## the ring over the stone: two thin hoops of bronze, thirty-six dishes, six chains
static func _ring(k: Cd, r := 3.0) -> String:
	var nm := "hall_ring"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 300.0)
	k.shadeless(nm)
	for q: Array in [[r, 0.0], [r, 0.16]]:
		var c := PackedVector3Array()
		for j in 73:
			c.append(Vector3(cos(TAU * j / 72.0) * float(q[0]), q[1], sin(TAU * j / 72.0) * float(q[0])))
		p.tube("bron", c, 0.016, 8)
	for j in 36:
		var a := TAU * (j + 0.5) / 36.0
		var d := v2(cos(a), sin(a)) * r
		p.tube("bron", PackedVector3Array([Vector3(d.x, 0.0, d.y), Vector3(d.x, 0.20, d.y)]), 0.006, 5)
		p.lathe_at("bron", d, PackedVector2Array([v2(0.0, 0.195), v2(0.022, 0.20), v2(0.058, 0.232), v2(0.060, 0.240), v2(0.052, 0.238), v2(0.0, 0.215)]), 12)
		p.lathe_at("g.flame", d, PackedVector2Array([v2(0.0, 0.225), v2(0.014, 0.250), v2(0.012, 0.285), v2(0.0, 0.335)]), 8)
	for j in 6:
		var a := TAU * j / 6.0
		p.tube("bron", PackedVector3Array([Vector3(cos(a) * r, 0.16, sin(a) * r), Vector3(cos(a) * 0.05, 3.3, sin(a) * 0.05)]), 0.006, 5)
	p.lathe("bron", PackedVector2Array([v2(0.0, 3.24), v2(0.06, 3.27), v2(0.07, 3.30), v2(0.03, 3.36), v2(0.0, 3.40)]), 14)
	return nm


static func _furniture(z: Node3D, k: Cd) -> void:
	var up := Basis.IDENTITY
	# the ring of lamps over the stone, and THE THREAD: from the wrist to the crown of the vault and down to the Sultan's hand
	k.put(_ring(k), Transform3D(up, Vector3(0, 8.6, STONE)))
	k.tube("bron", PackedVector3Array([Vector3(0, 11.98, STONE), Vector3(0, 23.6, STONE)]), 0.009, 6)
	z.omni(Vector3(0, 9.1, STONE), WARM, 2.4, 17.0, {"role": "eve", "by": 0.25, "gi": 1.3, "spec": 0.08})
	z.spot(Vector3(0.7, 8.4, STONE - 1.1), Vector3(0.0, 0.0, STONE + 0.1), WARM, 6.0, 11.0, 26.0, {"shadow": true, "size": 0.30, "role": "eve", "by": 0.6, "spec": 0.15, "fog": 0.3, "nogi": true})      # (whoever stands there has a shadow)
	var st := Vector3(0.0, 0.0, STONE + 1.55)
	k.push(Transform3D(up, st))
	k.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.17, 0.0), v2(0.18, 0.025), v2(0.10, 0.05), v2(0.035, 0.11), v2(0.020, 0.26), v2(0.018, 0.86), v2(0.05, 0.89), v2(0.062, 0.905), v2(0.0, 0.91)]), 24)
	k.lathe("thread.d", PackedVector2Array([v2(0.018, 0.915), v2(0.040, 0.925), v2(0.060, 0.98), v2(0.062, 1.04), v2(0.042, 1.105), v2(0.018, 1.115)]), 20)
	k.lathe("bron", PackedVector2Array([v2(0.016, 1.11), v2(0.034, 1.12), v2(0.020, 1.14), v2(0.0, 1.17)]), 16)
	k.sol_cyl(Vector3.ZERO, 0.16, 1.2)
	k.pop()
	k.lathe_z("bron", Vector3(0, 23.15, STONE + 1.45), 0.13, 0.07, 20)
	k.tube("thread", PackedVector3Array([st + Vector3(0.05, 1.05, 0), Vector3(0.03, 23.2, STONE + 1.5)]), 0.0075, 6)
	k.tube("thread", PackedVector3Array([Vector3(-0.03, 23.2, STONE + 1.52), Vector3(-Regalia.GUIDE.x, DAIS + Regalia.GUIDE.y + 0.012, 18.55 - Regalia.GUIDE.z), Vector3(-1.40, DAIS + 1.12, 17.86), Vector3(-1.05, DAIS + 1.012, 18.05), Vector3(-0.62, DAIS + 1.010, 18.10)]), 0.0060, 6)
	k.tube("ony", PackedVector3Array([Vector3(-0.60, DAIS + 1.016, 18.06), Vector3(-0.60, DAIS + 1.016, 18.15)]), 0.011, 8, true)      # (his end of it: a pin of onyx on the felt)
	z.spot(Vector3(2.6, 9.2, STONE + 4.6), Vector3(0.0, 14.5, STONE + 1.5), Color(1.0, 0.86, 0.72), 7.0, 24.0, 24.0, {"shadow": false, "role": "eve", "by": 0.8, "spec": 0.3, "fog": 0.0, "nogi": true, "att": 0.3})
	# the scissors: on a stand of their own, where everybody can see them
	k.put(_scissors(k), Transform3D(Basis(Vector3.UP, -0.5), Vector3(1.35, 0.0, STONE + 1.75)))
	k.sol_cyl(Vector3(1.35, 0, STONE + 1.75), 0.15, 0.95)
	# the throne
	k.put(Regalia.throne(k), Transform3D(Basis(Vector3.UP, PI), Vector3(0, DAIS, 18.55)))
	k.put(Parts.rug(k, z.mats.call("pic", "rg.still", 2.6, 3.9), 2.6, 3.9, "rp.bk", "mu.cm"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, DAIS + 0.002, 15.78)))
	for s: float in [-1.0, 1.0]:      # (so far out that he can come round it from behind, where they set him down)
		k.put(_tree(k, 1.7, 4), Transform3D(Basis(Vector3.UP, s), Vector3(s * 4.25, DAIS, 18.1)))
		k.sol_cyl(Vector3(s * 4.25, DAIS, 18.1), 0.24, 1.7)
		z.omni(Vector3(s * 4.10, DAIS + 1.5, 17.8), WARM, 1.8, 7.0, {"role": "eve", "by": 0.6, "spec": 0.08})
		z.prop("xanadu_court_low_table", Vector3(s * 4.15, DAIS, 16.9), s * PI * 0.5, 1.0, PALE)
		for q in 4:      # the tails of the eight houses, one ring on the first's pole, eight on the last's: in the round's order from the west wall to the east
			var c := Vector3(s * (5.3 + 1.2 * q), DAIS, DZ + 0.72)
			k.put(Gate.hair(k, q % 2, 4.3, "hair"), Transform3D(Basis(Vector3.UP, 1.3 * q + s), c))
			var many := 4 - q if s < 0.0 else 5 + q
			for i in many:
				k.lathe_at("bron", v2(c.x, c.z), PackedVector2Array([v2(0.045, DAIS + 1.30 + 0.085 * i), v2(0.064, DAIS + 1.315 + 0.085 * i), v2(0.064, DAIS + 1.345 + 0.085 * i), v2(0.045, DAIS + 1.36 + 0.085 * i)]), 12)
			k.sol_cyl(c, 0.17, 3.0)
		# the court's places: white felt on black stone, as they sat on the high plain. Rank is the breadth of a cushion, a finger's a step
		for q in 2:
			k.put(Parts.rug(k, "felt.w", 1.7, 7.4, "felt.w", ""), Transform3D(up, Vector3(s * 7.7, 0.002, -8.75 + 8.4 * q)))
		for j in 13:
			var zz := -11.75 + 1.22 * j
			var w := 0.50 + 0.022 * j
			k.put(Parts.cushion(k, "felt.m", w, w, 0.15, "felt.m"), Transform3D(Basis(Vector3.UP, s * PI * 0.5 + 0.06 * sin(j * 2.3 + s)), Vector3(s * 7.75 + 0.03 * sin(j * 5.1), 0.020, zz)))
	# the clerk of the thread and the one who puts it into the envoy's tongue
	z.prop("xanadu_works_scribe_desk", Vector3(-5.6, 0, STONE + 0.6), PI * 0.5, 1.0, PALE)
	z.prop("xanadu_court_desk", Vector3(5.7, 0, STONE + 0.6), -PI * 0.5, 1.0, PALE)
	z.prop("xanadu_court_ledger_chest", Vector3(-9.35, 0, STONE + 1.75), PI * 0.5, 1.0, PALE)
	z.prop("xanadu_common_scroll_rack", Vector3(9.55, 0, STONE + 1.75), -PI * 0.5, 1.0, PALE)


## what the House of Kolariji keeps here (cd_decree_house.gd)
static func _house(z: Node3D, k: Cd) -> void:
	var up := Basis.IDENTITY
	z.mats.call("like", "ninth.a", "page.b", {"size": v2(0.275, 0.364), "edge": Vector4(0.022, 0.024, 0.018, 0.026), "pitch": 0.0158, "high": 0.0112})
	z.mats.call("like", "ninth.b", "page.c", {"size": v2(0.275, 0.364), "edge": Vector4(0.020, 0.024, 0.020, 0.026), "pitch": 0.0158, "high": 0.0112, "written": 0.30, "fresh": 1.0})
	House.stone(k, [-8.9, -7.7, -6.5, -5.3, 5.3, 6.5, 7.7, 8.9])
	k.put(House.chair(k), Transform3D(Basis(Vector3.UP, 0.02), House.CHAIR))
	for j in House.KINGS:      # in the order in which they were found: from the lowest on the west side up, and then up the east
		var s := -1.0 if j < 3 else 1.0
		var y: float = [0.9, 5.4, 9.4][j % 3]
		var size := 0.76 if j == 5 else 1.0
		k.put(House.king(k, j), Transform3D(Basis(Vector3.UP, -0.16 * s + 0.05 * sin(j * 1.9)) * Basis.from_scale(Vector3.ONE * size), Vector3(s * 8.05, DAIS + y + 0.004, AP + 0.44)))
	for s: float in [-1.0, 1.0]:      # (from the gallery's edge: what is in the niches can be seen from the stone)
		z.spot(Vector3(s * 5.2, 10.4, 8.4), Vector3(s * 8.05, 7.2, AP + 0.4), Color(1.0, 0.84, 0.62), 5.0, 15.0, 27.0, {"shadow": false, "role": "eve", "by": 0.7, "spec": 0.12, "fog": 0.0, "att": 0.4})
	k.put(House.record(k), Transform3D(up, Vector3(-14.25, 0.0, -21.71)))
	k.put(Parts.arm_lamp(k, "g.oil", "bron"), Transform3D(up, Vector3(-14.25, 1.56, -21.99)))
	z.omni(Vector3(-14.25, 1.92, -21.52), WARM, 0.60, 3.4, {"role": "eve", "by": 0.7, "spec": 0.3, "nogi": true, "fog": 0.0})


## a pair of shears on black velvet on a stem of walnut
static func _scissors(k: Cd) -> String:
	var nm := "scissors"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("wal", PackedVector2Array([v2(0.0, 0.0), v2(0.145, 0.0), v2(0.145, 0.03), v2(0.05, 0.07), v2(0.024, 0.16), v2(0.022, 0.70), v2(0.045, 0.78), v2(0.13, 0.84), v2(0.0, 0.842)]), 20)
	p.prism("wal", Cd.rect2(-0.17, -0.11, 0.17, 0.11), 0.84, 0.862, {})
	p.prism("vt.bk", Cd.rect2(-0.155, -0.095, 0.155, 0.095), 0.862, 0.872, {"bot": false})
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, s * 0.10), Vector3(-0.02, 0.8755 + 0.0025 * s, 0.0)))
		p.prism("steel", PackedVector2Array([v2(0.0, -0.009), v2(0.135, -0.001), v2(0.135, 0.001), v2(0.0, 0.007)]), 0.0, 0.003, {})
		p.prism("steel", PackedVector2Array([v2(-0.055, s * 0.010 - 0.004), v2(0.0, -0.008), v2(0.0, 0.007), v2(-0.055, s * 0.010 + 0.004)]) , 0.0, 0.003, {})
		var ring_ := PackedVector3Array()
		for j in 21:
			ring_.append(Vector3(-0.077 + cos(TAU * j / 20.0) * 0.024, 0.0015, s * 0.012 + sin(TAU * j / 20.0) * 0.017))
		p.tube("brass", ring_, 0.0032, 6)
		p.pop()
	p.lathe_at("brass", v2(-0.02, 0.0), PackedVector2Array([v2(0.0065, 0.873), v2(0.0065, 0.885), v2(0.0, 0.887)]), 10)
	return nm


# ------------------------------------------------------------------ behind the throne
## a dish of oil on three chains; hangs from its origin
static func _dish(k: Cd, drop: float) -> String:
	var nm := "hall_dish_%d" % int(drop * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 120.0)
	k.shadeless(nm)
	p.lathe("bron", PackedVector2Array([v2(0.0, -drop), v2(0.03, -drop + 0.005), v2(0.085, -drop + 0.045), v2(0.088, -drop + 0.054), v2(0.078, -drop + 0.050), v2(0.0, -drop + 0.020)]), 18)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, -drop + 0.030), v2(0.014, -drop + 0.055), v2(0.012, -drop + 0.090), v2(0.0, -drop + 0.140)]), 8)
	for j in 3:
		var a := TAU * j / 3.0
		p.tube("bron", PackedVector3Array([Vector3(cos(a) * 0.086, -drop + 0.052, sin(a) * 0.086), Vector3(0, -drop + 0.55, 0)]), 0.0028, 5)
	p.tube("bron", PackedVector3Array([Vector3(0, -drop + 0.55, 0), Vector3.ZERO]), 0.004, 5)
	return nm


static func _back(z: Node3D, k: Cd) -> void:
	var plain := {"head": "flat", "orders": [[0.12, -0.03, "beam"]], "rev": "beam", "sill": "floorw"}
	var doors := {"h": plain, "s": plain, "g": plain, "secret": {"head": "flat", "orders": [[0.04, -0.01, "beam"]], "rev": "beam", "sill": "floorw"}}
	# THE DOCK, where the gold is a hand deep: lime, trodden boards, beams black with a century's lamps, and the back of the peacock. Its floor
	# rises to the dais' height, for he is never seen to climb
	var bare := {"bands": [[0.0, 1.25, "pt.#6d6250"], [1.25, 99.0, "pt.#b3a992"]], "corn": {"mould": "beam.k", "h": 0.18, "d": 0.12}, "ceil": {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "iron", "gap": 1.0, "board": "smok.w", "h": 0.22, "w": 0.18}, "floor": {"key": "floorw"}, "door": doors}
	var r := Rooms.rec(z, "decree.dock")
	var way := 1.6
	for s: float in [-1.0, 1.0]:
		k.flat("floorw", Cd.rect2(minf(s * way, s * 5.0), 24.0, maxf(s * way, s * 5.0), 30.0), 0.0)
		k.quad("beam", Vector3(s * way, -0.01, 24.0), Vector3(s * way, -0.01, 30.0), Vector3(s * way, 0.0, 30.0), Vector3(s * way, DAIS, 24.0), Vector3(s, 0, 0))
		k.tube("wal.p", PackedVector3Array([Vector3(s * way, DAIS + 0.95, 24.1), Vector3(s * way, 0.95, 29.9)]), 0.026, 10, true)
		for j in 5:
			var t := (j + 0.5) / 5.0
			k.tube("wal.p", PackedVector3Array([Vector3(s * way, DAIS * (1.0 - t), 24.0 + 6.0 * t), Vector3(s * way, DAIS * (1.0 - t) + 0.95, 24.0 + 6.0 * t)]), 0.020, 8)
	k.sol_floor(Cd.rect2(-5, 24, 5, 30), 0.0)
	k.quad("felt.b", Vector3(-way, DAIS + 0.004, 23.0), Vector3(way, DAIS + 0.004, 23.0), Vector3(way, DAIS + 0.004, 24.0), Vector3(-way, DAIS + 0.004, 24.0), Vector3.UP)
	k.quad("felt.b", Vector3(-way, DAIS, 24.0), Vector3(way, DAIS, 24.0), Vector3(way, 0.0, 30.0), Vector3(-way, 0.0, 30.0), Vector3(0, 6.0, DAIS).normalized())
	k.sol_hull(PackedVector3Array([Vector3(-way, -0.2, 22.9), Vector3(way, -0.2, 22.9), Vector3(-way, DAIS, 22.9), Vector3(way, DAIS, 22.9), Vector3(-way, DAIS, 24.0), Vector3(way, DAIS, 24.0), Vector3(-way, 0.0, 30.1), Vector3(way, 0.0, 30.1), Vector3(-way, -0.2, 30.1), Vector3(way, -0.2, 30.1)]))
	r["walls"] = Rooms.walls(z, r, bare, {"more": {}, "win": {}})
	var top := Rooms.cornice(k, r["poly"], 4.6, bare["corn"])
	Rooms.ceiling(z, r, top, 4.6, bare["ceil"])
	Sets.on(z, r, 0, func(_L: float) -> void:      # the back of the throne's wall: studs, rails and braces, and here and there the edge of a board that is gold on its other side
		for s: float in [-1.0, 1.0]:
			for q in 4:
				var x := s * (1.92 + 0.96 * q)
				k.bx("beam", x - 0.07, 0.0, 0.0, x + 0.07, 4.34, 0.17, 0.006, "b")
			for y: float in [0.10, 1.55, 3.20]:
				k.bx("beam", minf(s * 1.99, s * 4.96), y, 0.0, maxf(s * 1.99, s * 4.96), y + 0.12, 0.12, 0.004, "")
			k.push(Transform3D(Basis(Vector3.BACK, s * 0.98), Vector3(s * 2.02, 1.70, 0.05)))
			k.bx("beam", -0.05, 0.0, -0.04, 0.05, 1.72, 0.04, 0.004, "")
			k.pop()
			k.bx("leafg.v", minf(s * 2.92, s * 3.80), 2.02, 0.004, maxf(s * 2.92, s * 3.80), 2.32, 0.016, 0.0, "n")
		# by the last of them a nail in the lime, and what hangs from it. (A person stood here to hang it there, and on the other side of the gold sat the Sultan.)
		k.tube("iron", PackedVector3Array([Vector3(-4.33, 2.090, 0.0), Vector3(-4.33, 2.098, 0.040)]), 0.0032, 6, true)
		k.put(Kept.hangs(k), Transform3D(Basis.IDENTITY, Vector3(-4.33, 2.090, 0.026))))
	z.thing({"id": "decree.hair", "p": Vector3(-4.33, 1.90, 24.20), "kind": "look", "reach": 2.2})
	k.put(_dish(k, 1.45), Transform3D(Basis.IDENTITY, Vector3(0, 4.55, 27.2)))
	z.omni(Vector3(0, 3.0, 27.2), WARM, 1.5, 7.0, {})
	for q: Array in [["xanadu_common_bench", 4.45, 25.4, -90.0], ["xanadu_common_bench", -4.45, 28.6, 90.0], ["xanadu_common_stool", 3.9, 29.2, 200.0]]:
		z.prop(q[0], Vector3(q[1], 0, q[2]), deg_to_rad(q[3]), 1.0, PALE)
	# THE ROBING ROOM: walnut and dark damask, and three glasses side by side, for one is not enough
	var rob := Rooms.dress(z, "decree.robing", {"floor": {"key": "floorw", "border": [[0.3, "wal"]]}, "bands": [[0.0, 0.95, "wal"], [0.95, 0.965, G, 0.010], [0.965, 99.0, "da.#1b3a3c"]], "corn": {"mould": "wal", "h": 0.22, "d": 0.16},
		"ceil": {"k": "coffer", "keys": ["wal", "beam.k", "smok.w"], "cell": 1.5, "deep": 0.26}, "door": doors})
	Rooms.furnish(z, rob, [["xanadu_court_dowry_chest", -1.6, -2.45, 0], ["xanadu_court_cabinet", 1.4, -2.45, 0], ["xanadu_common_stool", 0.4, 0.2, 30], ["xanadu_court_low_table", 2.3, 1.4, 0]], PALE)
	k.put(Parts.rug(k, z.mats.call("pic", "rg.still", 2.4, 3.6), 2.4, 3.6, "rp.bk"), Transform3D(Basis(Vector3.UP, PI * 0.5), Rooms.p3(rob, 0, 0.002, 0)))
	Sets.on(z, rob, 3, func(_L: float) -> void:
		for q in 3:
			var x := (q - 1.0) * 1.02
			k.push(Transform3D(Basis(Vector3.UP, 0.052 if q == 0 else 0.0), Vector3(x + 0.49, 0.0, 0.0)))      # (the one on the left stands out by a finger's breadth)
			k.bx("wal", -0.98, 0.30, 0.0, 0.0, 2.75, 0.045, 0.008, "" if q == 0 else "n")
			for e: Array in [[-0.945, 0.335, -0.915, 2.715], [-0.065, 0.335, -0.035, 2.715], [-0.915, 0.335, -0.065, 0.365], [-0.915, 2.685, -0.065, 2.715]]:
				k.bx("gilt.2", e[0], e[1], 0.040, e[2], e[3], 0.058, 0.003, "n")
			if q != 1:      # (he sees himself in them: the two that stand in one plane are one glass, with the frame before its middle)
				var wide := 0.87 if q == 0 else 1.89
				Twin.glass(z, "Glass%d" % q, k.xf * Transform3D(Basis.IDENTITY, Vector3(-0.06 - wide * 0.5, 1.525, 0.049)), wide, 2.33, AABB(Vector3(-16.0, -0.5, 24.0), Vector3(9.8, 5.0, 6.0)))
			else:
				k.bx("wal", -0.06, 0.30, 0.0, 0.10, 2.75, 0.056, 0.006, "n")
			k.pop())
	for s: float in [-1.0, 1.0]:      # (what lights a mirror stands beside it)
		Sets.stand(z, rob, -4.28, 2.16 * s, 1.62, 1.5, 6.5, {"key": "brass"})
	Sets.on(z, rob, 2, func(_L: float) -> void:      # two coats, each on four pegs
		for q in 2:
			var x := -2.1 + 4.0 * q
			k.bx("wal", x - 0.85, 1.93, 0.0, x + 0.85, 2.05, 0.03, 0.006, "n")
			for i in 4:
				k.tube("brass", PackedVector3Array([Vector3(x - 0.66 + 0.44 * i, 1.98, 0.03), Vector3(x - 0.66 + 0.44 * i, 2.01, 0.12)]), 0.009, 7, true)
			k.put(Craft.robe(k, ["da.#17393b", "da.#2a2622"][q], "da.#7d6a43", 1.42), Transform3D(Basis.from_scale(Vector3(1.75, 1.12, 1.3)), Vector3(x, 2.0, 0.17))))
	k.put(_dish(k, 1.45), Transform3D(Basis.IDENTITY, Rooms.p3(rob, 0, 4.30, 0)))
	z.omni(Rooms.p3(rob, 0, 2.95, 0), WARM, 2.1, 7.5, {})
	# THE CLOSET from which one listens: dark, a cushion, and in the wall towards the hall the small end of something
	var cl := Rooms.dress(z, "decree.closet", {"floor": {"key": "floorw"}, "bands": [[0.0, 99.0, "pt.#231d18"]], "ceil": {"k": "flat", "key": "pt.#17130f"}, "door": doors})
	k.put(Parts.cushion(k, "vt.#2a2622", 0.8, 0.8, 0.22, "vt.#2a2622"), Transform3D(Basis.IDENTITY, Rooms.p3(cl, -0.2, 0.01, -1.9)))
	k.put(Craft.ear(k), Transform3D(Basis.IDENTITY, Rooms.p3(cl, -0.2, 1.05, -2.98)))      # (its mouth in the wall, and the small end at the ear of whoever sits on the cushion)
	Rooms.furnish(z, cl, [["xanadu_court_low_table", 0.9, -1.8, 0], ["xanadu_common_stool", 1.2, 1.2, 0]], PALE)
	k.put(_stand(k), Transform3D(Basis.IDENTITY, Rooms.p3(cl, 1.5, 0.0, -0.4)))
	z.omni(Rooms.p3(cl, 1.30, 1.36, -0.6), WARM, 2.3, 6.0, {})
	# THE GONG and the hour
	var go := Rooms.dress(z, "decree.gongs", {"floor": {"key": "floorw"}, "bands": [[0.0, 1.25, "wal.p"], [1.25, 1.27, "beam.k", 0.010], [1.27, 99.0, "pt.#b3a992"]], "corn": {"mould": "beam.k", "h": 0.14, "d": 0.10}, "ceil": bare["ceil"], "door": doors})
	Rooms.furnish(z, go, [["xanadu_common_alarm_gong", 0.0, -2.0, 0], ["xanadu_common_water_clock", -1.5, 0.9, 90], ["xanadu_common_stool", 0.9, 0.2, 200], ["xanadu_common_wall_shelves", 1.95, 0.6, -90]], PALE)
	k.put(_dish(k, 1.45), Transform3D(Basis.IDENTITY, Rooms.p3(go, 0, 4.5, 0)))
	z.omni(Rooms.p3(go, 0, 3.0, 0), WARM, 1.5, 6.0, {})


# ------------------------------------------------------------------ light
static func _light(z: Node3D, _k: Cd) -> void:
	var W := Plan.WHEEL_WIN
	var fr := Transform3D(Basis.IDENTITY, Vector3(0, W.x, Z0 - 0.72))
	z.glass_sun("Noon", fr, 10.0, 10.0, "gl_wheel", 300.0, Vector3(-10, 0, Z0), Vector3(10, 24, 18.6), {"k": 0.00055, "round": true, "back": 2.6, "back_r": 20.0, "floor": 0.0})
	z.area(Vector3(0, W.x, Z0 + 0.12), Vector3(0, -0.10, 1.0).normalized(), 7.6, 7.6, Color(1.0, 0.90, 0.82), 0.62, 60.0, {"role": "day", "spec": 0.4, "fog": 0.0})
	z.area(Vector3(0, 3.9, Z0 + 0.10), Vector3(0, 0, 1), 4.2, 7.2, Color(0.84, 0.93, 1.0), 1.1, 44.0, {"role": "day", "spec": 0.4, "fog": 0.15})
	# the gold behind the throne has its own lamps, on the ledge where the train ends; and one from the gallery finds the throne
	for s: float in [-1.0, 0.0, 1.0]:
		z.omni(Vector3(s * 2.9, 8.9, AP + 1.0 + (1.6 if s == 0.0 else 0.0)), Color(1.0, 0.84, 0.62), 2.0, 9.0, {"role": "eve", "by": 0.85, "spec": 0.18})
	z.spot(Vector3(0, 12.6, 1.5), Vector3(0, 2.4, 18.6), Color(1.0, 0.86, 0.66), 9.0, 30.0, 15.0, {"shadow": true, "role": "eve", "by": 0.8, "size": 0.15, "att": 0.6, "fog": 0.4, "spec": 0.12})
	for s: float in [-1.0, 1.0]:      # after dark the vault is lit from its cornice
		for j in 2:
			z.area(Vector3(s * 9.2, SPRING + 0.1, -11.0 + 18.0 * j), Vector3(-s * 0.45, 1.0, 0).normalized(), 0.35, 14.0, WARM, 2.8, 13.0, {"role": "eve", "by": 0.0, "spec": 0.0, "fog": 0.2})
	z.bounce(Vector3(0, 11.9, 4.0), Vector3(36.4, 28.0, 54.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(0, 7.0, -8.0), Vector3(20.4, 28.0, 28.0), {"box": true, "interior": true, "off": Vector3(0, -4.0, 0)})
	z.probe(Vector3(0, 7.0, 12.0), Vector3(20.4, 28.0, 22.0), {"box": true, "interior": true, "off": Vector3(0, -4.0, 0)})


# ------------------------------------------------------------------ what can be looked at, and done
static func _things(z: Node3D) -> void:
	var thing := func(id: String, p: Vector3, kind := "look", reach := 3.0) -> void: z.thing({"id": "decree." + id, "p": p, "kind": kind, "reach": reach})
	thing.call("floor", Vector3(1.6, 0.05, -14.0), "look", 4.0)
	thing.call("stone", Vector3(0, 0.1, STONE), "look", 2.4)
	thing.call("thread", Vector3(0.05, 1.3, STONE + 1.55), "look", 2.6)
	thing.call("scissors", Vector3(1.35, 0.9, STONE + 1.75), "look", 2.2)
	thing.call("window", Vector3(0, 15.0, Z0 + 0.5), "look", 30.0)
	thing.call("net", Vector3(0, 21.0, -4.0), "look", 26.0)
	thing.call("vault", Vector3(0, 20.0, -17.0), "look", 18.0)
	thing.call("ring", Vector3(0, 8.6, STONE), "look", 9.0)
	thing.call("steps", Vector3(0, 0.4, 12.0), "look", 3.0)
	thing.call("tails", Vector3(-7.0, 3.0, DZ + 0.7), "look", 6.0)
	thing.call("ninth", Vector3(0.0, DAIS + 0.05, DZ + 0.72), "look", 3.4)
	thing.call("chair", House.CHAIR + Vector3(0, 0.6, 0), "look", 3.2)
	thing.call("kings", Vector3(-8.05, DAIS + 2.2, AP + 0.4), "look", 9.0)
	thing.call("kings.last", Vector3(8.05, DAIS + 10.2, AP + 0.4), "look", 14.0)
	thing.call("record", Vector3(-14.25, 1.05, -21.7), "read", 2.4)
	thing.call("bays", Vector3(NAVE - 0.1, 2.6, -13.2), "look", 5.0)
	thing.call("throne", Vector3(0, 1.9, 18.0), "look", 5.0)
	thing.call("train", Vector3(0, 6.0, 22.6), "look", 12.0)
	thing.call("back", Vector3(3.3, 2.2, 24.2), "look", 3.0)
	thing.call("places", Vector3(-7.75, 0.2, -4.0), "sit", 2.4)
	thing.call("places.e", Vector3(7.75, 0.2, -4.0), "sit", 2.4)
	thing.call("screens", Vector3(-10.4, 10.7, -4.4), "look", 14.0)
	thing.call("wager", Vector3(-13.12, GAL + 0.1, -8.75), "look", 2.4)
	thing.call("wager.e", Vector3(13.12, GAL + 0.1, 0.05), "look", 2.4)
	thing.call("clerk", Vector3(-5.6, 0.8, STONE + 0.6), "read", 2.4)
	thing.call("tongues", Vector3(5.7, 0.8, STONE + 0.6), "read", 2.4)
	thing.call("hanks", Vector3(15.6, 1.7, 16.4), "take", 2.6)
	thing.call("first", Vector3(-15.7, 1.6, 16.1), "look", 2.8)
	thing.call("ladder", Vector3(14.6, 1.4, float(metre(56.4)[1]) + 0.4), "look", 2.8)
	thing.call("mirrors", Vector3(-15.7, 1.6, 27.0), "look", 3.0)
	thing.call("coats", Vector3(-12.0, 1.5, 29.7), "look", 2.6)
	thing.call("clock", Vector3(12.2, 1.0, 27.9), "look", 2.4)
	for q: Array in [["one", 2.4], ["two", 5.4], ["six", 16.6], ["seven", 20.1], ["nine", 27.8], ["ten", 31.1], ["twelve", WHITE], ["tag", 50.06], ["now", 53.4], ["chalk", 58.6]]:
		var c := metre(q[1])
		thing.call("reign." + str(q[0]), Vector3(float(c[0]) * 15.4, 1.5, c[1]), "look", 3.2)
	# a finger drawn along the threads: they shiver one after the other, and it can be heard
	var st := {"t": 99.0, "m": -99.0}
	var m: ShaderMaterial = z.mats.mat("warp")
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 7.0:
			st["t"] = float(st["t"]) + dt
			m.set_shader_parameter("touch", Vector4(float(st["m"]), 1.3, float(st["t"]), 1.0)))
	for j in 8:
		var s: float = PANES[j][0]
		var L := float(BAYS[j + 1]) - float(BAYS[j])
		var mid := float(PANES[j][1]) + s * L * 0.5
		z.use(Vector3(s * 15.2, 1.3, mid), "Draw a finger along the threads", func() -> bool:
			var zz := mid
			if z.host != null:
				zz = z.to_local((z.host.cam as Node3D).global_position).z
				z.host.sound("harp", z.to_global(Vector3(s * 15.4, 1.3, zz)), 0.7)
			st["m"] = clampf(float(BAYS[j]) + s * (zz - float(PANES[j][1])) - 0.5, float(BAYS[j]) + 0.1, float(BAYS[j + 1]) - 0.4)
			st["t"] = 0.0
			return true, {"reach": 2.2})
	z.use(Vector3(0.05, 1.0, STONE + 1.55), "Take the end of the thread", func() -> bool:
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(Vector3(0, 23.0, STONE + 1.5)), 0.4)
		return true, {"reach": 2.0})
	z.use(Vector3(8.0, 1.1, 24.2), "Put an ear to it", func() -> bool:
		if z.host != null:
			var h: float = z.host.sim_hour
			var court: bool = int(z.host.sim_day) % 7 == 0 and h >= 10.0 and h < 13.0
			z.host.toast("Somebody is asking for a bridge." if court else ("Somebody is sweeping." if h < 10.0 else "One hears the water, and nobody."), "It is as loud as if they stood in here.", 6.0)
		return true, {"reach": 1.8})
	z.use(Vector3(13.7, 1.3, 25.1), "Strike the gong", func() -> bool:
		if z.host != null:
			z.host.sound("gong", z.to_global(Vector3(13.7, 1.4, 25.0)), 1.0)
		return true, {"reach": 1.9})
