extends RefCounted
## THE UNDERCROFT (the podium, sector S) and THE CUT: what the star stands on. A forest of piers five metres through, their heads
## stepping out till they meet, in a sheet of black water; one causeway; the paper mains running over it; and where the only shaft
## of day comes down, the thing the State keeps under itself: a face ten metres long, lying in the water, asleep. The path goes round it.
## One comes in three metres up, on a landing with a prow: all of it lies in front of one, on the axis. Then a flight goes down along
## the wall to one side, with the forest going by across it, and one has to walk back to the axis at the level of the water. Past the
## stalk's wall the Cut climbs those three metres again, without a step in it: whoever made it had no need of steps.
##   the light: one shaft (cold), a low lamp every seven metres (warm), the sparks in the mains, the gauges of the plant.
##   and one that moves: how the plant in the side aisles is kept. A flight goes down through each kerb to a stage at the water; at the
##   wardens' lies a punt, at the servitors' a boat puts in that has gone its round, with a lamp and one who holds it, since before the
##   causeway was laid. It takes whoever steps on. (The flights are also the way out for one who has jumped in.)

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")

const HX := 45.5
const HZ := -92.0
const TOP := 26.0
const WY := -1.0
const GRID := 14.0
const PLZ := -42.0        # the middle of the island
const STEPS := [[1.0, -28.0], [-1.0, -70.0]]      # the water steps: on which side of the causeway, and where
const STAGE := -0.80      # their stage over the water, and the deck of the boat
const TURN := -34.2       # how far up the boat goes before it comes about
const UP := 3.0           # the level of the hall before it, which is the landing's
const CUT0 := -93.6       # the Cut climbs from here ...
const CUT1 := -131.2      # ... to here, one in twelve and a half
const GRADE := UP / (CUT0 - CUT1)
const CUT_W := [2.2, 1.92, 1.52, 1.22]                    # half as wide as it is, from frame to frame (the frames themselves stand 12 cm inside) ...
const CUT_H := [7.0, 5.72, 4.32, 3.12]                    # ... and as high ...
const CUT_Z := [-93.6, -96.0, -102.0, -108.0, -130.563]   # ... and where each begins
const KEYS := ["cream", "gilt", "dark", "ash", "ashd", "bas", "blk", "brz", "brzb", "brass", "verd", "iron", "f.flag", "f.court", "g.warm", "g.neph", "g.cyan", "g.day", "anc", "ancd", "conc", "moss", "cab", "woods", "cel", "dam", "velv", "mask", "obs", "blkc", "g.lamp", "parch"]


static func materials(mats: Object) -> void:
	var w := (((mats.call("spec", "water") as Dictionary)["mat"]) as ShaderMaterial).duplicate() as ShaderMaterial
	w.set_shader_parameter("drop", Vector4(2.6, 150.0 + PLZ + 4.2, 5.0, 0.10))
	# the Sleeper's stone: the light on it is the hall's own, and no lamp of its own to turn down. In the walls' cream it was burnt white from brow to chin
	mats.call("add", "sleep", {"lib": "stone.marble.ashlar", "tile": 5.0, "tint": "b59f7e", "macro_k": 0.5, "rough_add": 0.10, "calm": 0.8, "nscale": 0.12, "gain": 0.62})
	mats.call("add", "sleepw", {"mat": w, "gi": Color(0.02, 0.03, 0.03), "cast": false})
	mats.call("add", "sign.post", {"mat": preload("res://krator/kscript_plaques.gd").eternian_plaque_mat(["letter", "up"], "h", "heir"), "gi": Color(0.10, 0.09, 0.06), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, UP + 0.1, -1.4), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	sp.merge({"amb": 0.055, "ambc": Color(0.46, 0.70, 0.86)}, true)      # (what the shaft leaves in the dark: cold, and enough to see the next pier by)
	z.set("spec", sp)
	_forest(k)
	_landing(k, z)
	_way(k, z)
	_water_steps(k, z)
	_plant(k, z)
	_foot(k, z)
	_waterline(k, z)
	_boat(z)
	_stalk(k)
	_light(z)
	var host: Node = z.get("host")
	z.call("use", Vector3(0, 0.9, PLZ + 6.4), "Look at the Sleeper", func(_c: Dictionary) -> bool:
		host.call("toast", "It was carved asleep", "The first who came down here, with lamps, found the water already lit from above. They cut a face to lie in the light, and shut its eyes, so that nobody should have to be the one who woke it. It stands in no list of mine. The wardens do not know who it is either. They say so in a whisper, and ten paces off.", 12.0)
		return true, {"sub": "Seven metres from chin to crown, and it is lying in the State's drinking water", "reach": 3.4})
	z.call("use", Vector3(-1.96, 1.5 + rise(HZ - 10.6), HZ - 10.6), "Touch the line in the wall", func(_c: Dictionary) -> bool:
		host.call("toast", "It is not warm", "One in five of them is still lit. The Heirs have measured it: whatever it carries, it has carried the same amount, to eleven places, since they began to measure. Every other light in this house is in my books, with its oil, its wick and its hours. This one has a line to itself, and the line says: none required. I have never liked that line.", 11.0)
		return true, {"sub": "The wall is older than everybody", "reach": 1.9})


## how high the Cut's floor is at z
static func rise(z: float) -> float:
	return clampf((CUT0 - z) * GRADE, 0.0, UP)


## where one comes in: a landing on the wall, its middle carried forward on two short piers so that one can lean out over the axis; a
## flight down along the wall on either hand; and a quay at its foot by which one comes back. Under the landing, out of the drip, a seat
static func _landing(k: Kit, z: Node3D) -> void:
	var am := Color(1.0, 0.77, 0.48)
	var p := PackedVector2Array([Vector2(-4.5, 0), Vector2(4.5, 0), Vector2(4.5, -2.55), Vector2(2.4, -2.55), Vector2(2.4, -4.4), Vector2(-2.4, -4.4), Vector2(-2.4, -2.55), Vector2(-4.5, -2.55)])
	var q := PackedVector2Array([Vector2(-4.5, 0), Vector2(4.5, 0), Vector2(4.5, -2.35), Vector2(2.2, -2.35), Vector2(2.2, -4.2), Vector2(-2.2, -4.2), Vector2(-2.2, -2.35), Vector2(-4.5, -2.35)])
	k.flat("f.flag", p, UP)
	k.prism("bas", p, UP - 0.32, UP, {"top": false, "bot": true})
	k.prism("dark", q, UP - 0.62, UP - 0.32, {"top": false, "bot": true})
	k.bx("g.warm", -2.1, UP - 0.38, -4.27, 2.1, UP - 0.34, -4.22, 0.0, "t")      # (the same line of light as under the Throat's stair)
	k.sol_box(-4.5, UP - 0.62, -2.55, 4.5, UP, 0.0)
	k.sol_box(-2.4, UP - 0.62, -4.4, 2.4, UP, -2.55)
	Parts.rails(k, Vector2(-2.32, -4.32), Vector2(2.32, -4.32), UP, 2.32)
	# ... under whose hand rail runs a line of light, for the floor one is about to stand on; behind a lip, so that one sees the floor and
	# not the lamp (bare, it ruled a white line under the face at the end of the causeway, the one thing there is to look at from here)
	k.bx("g.warm", -2.24, UP + 0.968, -4.294, 2.24, UP + 0.990, -4.262, 0.0, "tn")
	k.bx("brz", -2.24, UP + 0.950, -4.261, 2.24, UP + 1.0, -4.253, 0.0, "t")
	z.call("area", Vector3(0, UP + 0.95, -4.25), Vector3(0, -1.0, 0.42), 4.4, 0.05, am, 5.0, 4.2, {"att": 1.0, "fog": 0.2, "spec": 0.4, "far": 40.0, "nogi": true, "name": "RailLight"})
	for s: float in [-1.0, 1.0]:
		k.pier("bas", Vector2(s * 1.95, -3.95), 0.0, UP - 0.62, 0.26, 0.26, 2, 0.07, {"base": 2, "bs": 0.06, "bh": 0.10, "head": 3, "hs": 0.09, "hh": 0.12})
		k.sol_box(s * 1.95 - 0.30, 0.0, -4.25, s * 1.95 + 0.30, UP, -3.65)
		Parts.rails(k, Vector2(s * 4.42, -2.47), Vector2(s * 2.32, -2.47), UP, 2.1)
		Parts.rails(k, Vector2(s * 2.32, -2.47), Vector2(s * 2.32, -4.32), UP, 1.85)
		k.bx("g.warm", s * 3.37 - 0.98, UP + 0.968, -2.444, s * 3.37 + 0.98, UP + 0.990, -2.412, 0.0, "tn")
		k.bx("brz", s * 3.37 - 0.98, UP + 0.950, -2.411, s * 3.37 + 0.98, UP + 1.0, -2.403, 0.0, "t")
		z.call("area", Vector3(s * 3.37, UP + 0.95, -2.40), Vector3(0, -1.0, 0.42), 2.0, 0.05, am, 5.0, 3.6, {"att": 1.0, "fog": 0.2, "spec": 0.4, "far": 40.0, "nogi": true, "name": "RailLight"})
		# the flight, eighteen risers, and its cheek, that comes down in six
		k.push(k.at(Vector3(s * 9.9, 0, -1.15), s * PI * 0.5))
		k.stair("ashd", 0.0, 0.0, 0.0, 2.3, UP / 18.0, 0.30, 18, {"nose": "brz"})
		k.pop()
		for j in 6:
			var x0 := 9.9 - 0.9 * j
			k.sb("bas", minf(s * x0, s * (x0 - 0.9)), 0.0, -2.60, maxf(s * x0, s * (x0 - 0.9)), 0.5 * (j + 1) + 0.92, -2.30, 0.02, "b" if j == 0 else "b")
			k.bx("brz", minf(s * x0, s * (x0 - 0.9)) + 0.03, 0.5 * (j + 1) + 0.92, -2.58, maxf(s * x0, s * (x0 - 0.9)) - 0.03, 0.5 * (j + 1) + 0.935, -2.32, 0.0, "b")
		k.quad("bas", Vector3(s * 4.5, 0, 0), Vector3(s * 4.5, 0, -2.6), Vector3(s * 4.5, UP - 0.3, -2.6), Vector3(s * 4.5, UP - 0.3, 0), Vector3(-s, 0, 0))
		k.sol_box(minf(s * 4.5, s * 4.9), 0.0, -2.6, maxf(s * 4.5, s * 4.9), UP, 0.0)
		# the quay, a kerb to the water, a lamp on it at each corner
		k.flat("f.flag", Plan.rect(minf(s * 4.5, s * 13.4), -4.2, maxf(s * 4.5, s * 13.4), 0.0), 0.0)
		k.sol_box(minf(s * 4.5, s * 13.4), -2.0, -4.2, maxf(s * 4.5, s * 13.4), 0.0, 0.0)
		k.quad("bas", Vector3(s * 4.5, -1.8, -4.2), Vector3(s * 13.4, -1.8, -4.2), Vector3(s * 13.4, 0, -4.2), Vector3(s * 4.5, 0, -4.2), Vector3(0, 0, -1))
		k.quad("bas", Vector3(s * 13.4, -1.8, 0), Vector3(s * 13.4, -1.8, -4.2), Vector3(s * 13.4, 0, -4.2), Vector3(s * 13.4, 0, 0), Vector3(s, 0, 0))
		k.sb("bas", minf(s * 4.1, s * 13.4), 0.0, -4.2, maxf(s * 4.1, s * 13.4), 0.34, -3.85, 0.03, "b")
		k.sb("bas", minf(s * 13.05, s * 13.4), 0.0, -3.85, maxf(s * 13.05, s * 13.4), 0.34, 0.0, 0.03, "b")
		for x: float in [4.3, 13.2]:
			k.put("bollard", k.at(Vector3(s * x, 0.34, -4.02)))
		z.call("omni", Vector3(s * 4.3, 1.5, -4.0), am, 1.0, 10.0, {"att": 1.2, "fog": 0.9, "far": 80.0})
		z.call("omni", Vector3(s * 13.0, 1.5, -3.7), am, 0.7, 8.0, {"att": 1.2, "fog": 0.9, "far": 80.0})
		# lamps on the wall: over the head of the flight, over its foot
		for v: Array in [[5.4, UP + 1.95], [10.9, 2.1]]:
			k.put(Parts.sconce(k), k.at(Vector3(s * float(v[0]), v[1], 0.0), PI))
			z.call("omni", Vector3(s * float(v[0]), float(v[1]) + 0.25, -0.55), am, 0.75, 7.0, {"att": 1.2, "fog": 0.5, "far": 60.0})
	k.put(Parts.bench(k, 2.2, "blk", "bas"), k.at(Vector3(0, 0, 0.45), PI))
	k.bx("g.warm", -0.8, 1.66, 0.55, 0.8, 1.69, 0.62, 0.0, "t")
	z.call("omni", Vector3(0, 1.5, -0.1), am, 0.42, 5.0, {"att": 1.1, "fog": 0.4, "far": 40.0})


static func _forest(k: Kit) -> void:
	k.flat("water", Plan.rect(-HX, HZ, HX, 0), WY)
	k.sol_box(-HX, -4.0, HZ, HX, WY - 0.6, 0.0)
	# the pier: a stepped shaft out of the water, a head of eight steps that meets its neighbours' over one's own head
	var p := k.part("croft_pier", 0.0)
	p.prism("bas", Kit.cruci(2.7, 2.7, 3, 0.4), -1.6, -0.2)
	p.prism("bas", Kit.cruci(2.4, 2.4, 3, 0.4), -0.2, 0.5)
	p.prism("dark", Kit.cruci(2.05, 2.05, 3, 0.4), 0.5, 12.2, {"top": false})
	for y: float in [4.2, 8.2]:
		p.prism("verd", Kit.cruci(2.11, 2.11, 3, 0.4), y, y + 0.22, {"bot": true})
	for j in 8:
		var hw := 2.05 + 0.615 * (j + 1)      # (the last step of one pier stops a hand short of the next one's: a joint, not two stones in one place)
		p.prism("dark", Kit.cruci(hw, hw, 3, 0.4 - 0.03 * j), 12.2 + 1.5 * j, 12.2 + 1.5 * (j + 1), {"top": false, "bot": true})
	p.sol_prism(Kit.cruci(2.4, 2.4, 3, 0.4), -2.0, 6.0)
	for i in 6:
		for x: float in [-38.5, -24.5, -10.5, 10.5, 24.5, 38.5]:
			k.put("croft_pier", k.at(Vector3(x, 0, -7.0 - GRID * i)))
	# over the piers, and the slots between: a dark lid, open where the shaft comes down
	# (its mouth steps in three times, in the dark stone: a bare hole's lit far wall ended in a ruled line across the light)
	for r: Array in [[-HX, HZ, -4.55, 0.0], [4.55, HZ, HX, 0.0], [-4.55, PLZ + 4.55, 4.55, 0.0], [-4.55, HZ, 4.55, PLZ - 4.55]]:
		k.flat("dark", Plan.rect(r[0], r[1], r[2], r[3]), TOP - 1.8, false)
	for j in 3:
		var e := 4.55 - 0.35 * j
		var y := TOP - 1.8 + 0.9 * j
		for q: Array in [[Vector2(-e, PLZ + e), Vector2(e, PLZ + e)], [Vector2(-e, PLZ - e), Vector2(e, PLZ - e)], [Vector2(-e, PLZ + e), Vector2(-e, PLZ - e)], [Vector2(e, PLZ + e), Vector2(e, PLZ - e)]]:
			k.wall("dark", q[0], q[1], 0.5, y, y + 0.9, [], {"at": Vector2(0, PLZ), "solid": false})
		var i2 := e - 0.35
		k.band("dark", PackedVector2Array([Vector2(-e, PLZ - e), Vector2(e, PLZ - e), Vector2(e, PLZ + e), Vector2(-e, PLZ + e)]), PackedVector2Array([Vector2(-i2, PLZ - i2), Vector2(i2, PLZ - i2), Vector2(i2, PLZ + i2), Vector2(-i2, PLZ + i2)]), y + 0.9, false)
	var a := PLZ + 3.5
	var b := PLZ - 3.5
	for q: Array in [[Vector2(-3.5, a), Vector2(3.5, a)], [Vector2(-3.5, b), Vector2(3.5, b)], [Vector2(-3.5, a), Vector2(-3.5, b)], [Vector2(3.5, a), Vector2(3.5, b)]]:
		k.wall("ash", q[0], q[1], 0.6, TOP + 0.9, 58.0, [], {"at": Vector2(0, PLZ), "solid": false, "back": true})
	k.flat("g.day", Plan.rect(-3.5, b, 3.5, a), 57.9, false)
	# its walls: south, where one comes in, and the two sides
	k.wall("dark", Vector2(-HX, 0), Vector2(HX, 0), 1.0, -2.0, TOP, [{"s": HX, "w": 5.0, "y": UP, "h": 5.0}, {"s": HX, "w": 3.2, "y": 0.0, "h": 1.7, "shut": true, "nosill": true, "fill": "bas", "fill_d": 0.95, "metres": true}],
		{"at": Vector2(0, -40), "orders": 2, "od": 0.3, "os": 0.3, "back": false, "sillkey": "bas"})
	for s: float in [-1.0, 1.0]:
		k.wall("dark", Vector2(s * HX, 0), Vector2(s * HX, HZ), 1.0, -2.0, TOP, [], {"at": Vector2(0, -40)})


static func _way(k: Kit, z: Node3D) -> void:
	# the causeway, a kerb, and the island round the head
	var isl := Plan.ngon(6, 9.6, 0.0, Vector2(0, PLZ))
	k.prism("bas", isl, -1.8, 0.0, {"top": false})      # (up to the paving: four centimetres short of it, and from across the water one saw into the island)
	k.flat("f.flag", isl, 0.0)
	k.sol_floor(isl, 0.0, 2.0)
	var za := PLZ + 9.6 * 0.866
	var zb := PLZ - 9.6 * 0.866
	for r: Array in [[0.0, za], [zb, HZ]]:
		var z0: float = r[0]
		var z1: float = r[1]
		k.flat("f.flag", Plan.rect(-4.5, z1, 4.5, z0), 0.0)
		k.sol_box(-4.5, -2.0, z1, 4.5, 0.0, z0)
		for s: float in [-1.0, 1.0]:
			k.quad("bas", Vector3(s * 4.5, -1.8, z0), Vector3(s * 4.5, -1.8, z1), Vector3(s * 4.5, 0.0, z1), Vector3(s * 4.5, 0.0, z0), Vector3(s, 0, 0))
			var zz := z0 if z0 < -1.0 else -4.2      # (the quays come in at the head of it)
			for q: Array in STEPS:
				if float(q[0]) == s and float(q[1]) < z0 and float(q[1]) > z1:
					k.sb("bas", minf(s * 4.5, s * 4.1), 0.0, float(q[1]) + 1.2, maxf(s * 4.5, s * 4.1), 0.34, zz, 0.03, "b")
					zz = float(q[1]) - 1.2
			k.sb("bas", minf(s * 4.5, s * 4.1), 0.0, z1, maxf(s * 4.5, s * 4.1), 0.34, zz, 0.03, "b")
	for j in 6:   # the island's own kerb, open at the two ends
		if j == 1 or j == 4:
			for s: float in [-1.0, 1.0]:
				var e := PLZ + (9.6 * 0.866 - 0.2) * (1.0 if j == 1 else -1.0)
				k.sb("bas", minf(s * 4.1, s * 4.75), 0.0, e - 0.2, maxf(s * 4.1, s * 4.75), 0.34, e + 0.2, 0.03, "b")
			continue
		var a := isl[j]
		var b := isl[(j + 1) % 6]
		var c3 := Vector2(0, PLZ)      # (mitred, so that two meet at a corner and neither overhangs the water)
		var ring := PackedVector2Array([a, b, c3 + (b - c3) * 0.952, c3 + (a - c3) * 0.952])
		k.prism("bas", ring, 0.0, 0.34)
		k.sol_floor(ring, 0.34, 0.34)
	# the sleeper: a face of pale stone lying in its own water, looking up the shaft with its eyes shut, a stepped crown behind it
	var pool := Plan.ngon(6, 7.0, 0.0, Vector2(0, PLZ))
	for j in 6:
		var a := pool[j]
		var b := pool[(j + 1) % 6]
		var c2 := Vector2(0, PLZ)
		k.quad("bas", Vector3(a.x, -1.8, a.y), Vector3(b.x, -1.8, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(c2.x - a.x - b.x, 0, 2.0 * c2.y - a.y - b.y))
		var d2 := (b - a).normalized()
		k.push(Transform3D(Basis(Vector3.UP, atan2(-d2.y, d2.x)), Vector3((a.x + b.x) * 0.5, 0, (a.y + b.y) * 0.5)))
		k.sb("bas", -3.62, 0.0, -0.10, 3.62, 0.40, 0.30, 0.03, "b")
		k.sol_box(-3.6, 0.0, -0.1, 3.6, 1.1, 0.2)
		k.pop()
	k.flat("sleepw", pool, -0.55)
	k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-54.0)), Vector3(0, 1.05, PLZ + 1.0)))
	Parts.face(k, "sleep", 3.35, 3.3, 56, 80)
	for s: float in [-1.0, 1.0]:   # the cap that frames it, in three steps each side (cut away under the water, or its corner came out under the causeway)
		k.bx("verd", minf(s * 2.75, s * 3.5), -0.9, -2.75, maxf(s * 2.75, s * 3.5), 4.3, 0.35, 0.05, "")
		k.bx("verd", minf(s * 2.75, s * 3.5), -2.6, -1.5, maxf(s * 2.75, s * 3.5), -0.9, 0.35, 0.05, "")
		k.bx("verd", minf(s * 3.5, s * 4.0), -0.9, -2.70, maxf(s * 3.5, s * 4.0), 3.6, -0.35, 0.05, "")
		k.bx("verd", minf(s * 3.5, s * 4.0), -1.7, -1.9, maxf(s * 3.5, s * 4.0), -0.9, -0.35, 0.05, "")
		# an ear on either side of the cap, as long as such ears are: from the water it was a pile of steps and not a head
		k.push(Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(s * 4.0, 0.60, -1.25)))      # (x: toward the back of the head, times s)
		k.bx("sleep", minf(-s * 0.36, s * 0.58), -1.35, -0.06, maxf(-s * 0.36, s * 0.58), 1.05, 0.06, 0.05, "n")
		k.tube("sleep", Kit.bend(PackedVector3Array([Vector3(-s * 0.30, -0.35, 0.12), Vector3(-s * 0.34, 0.75, 0.14), Vector3(s * 0.10, 1.12, 0.18), Vector3(s * 0.62, 0.92, 0.16), Vector3(s * 0.66, 0.10, 0.14), Vector3(s * 0.36, -0.72, 0.12)]), 0.34, 5), 0.155, 9, true)
		k.tube("sleep", Kit.bend(PackedVector3Array([Vector3(s * 0.05, 0.62, 0.10), Vector3(s * 0.36, 0.50, 0.12), Vector3(s * 0.34, -0.10, 0.12), Vector3(s * 0.02, -0.42, 0.10)]), 0.22, 5), 0.085, 8, true)
		k.tube("sleep", PackedVector3Array([Vector3(s * 0.16, -0.60, 0.10), Vector3(s * 0.20, -1.10, 0.14), Vector3(s * 0.16, -1.52, 0.12)]), [0.17, 0.25, 0.16], 10, true)
		k.pop()
	k.bx("verd", -2.76, -0.5, -2.70, 2.76, 3.8, -2.45, 0.0, "")      # (and its back, which the way home looks at)
	for q: Array in [[2.9, 3.75, 4.9, 0.95], [2.3, 4.9, 5.9, 0.55], [1.6, 5.9, 6.8, 0.15], [0.8, 6.8, 7.6, -0.25]]:
		k.bx("verd", -float(q[0]), q[1], -2.8, q[0], q[2], q[3], 0.06, "")
		k.bx("gilt", -float(q[0]) - 0.02, float(q[1]) + 0.12, -2.0, float(q[0]) + 0.02, float(q[1]) + 0.24, float(q[3]) + 0.03, 0.0, "")
	k.pop()
	k.sol_cyl(Vector3(0, -1, PLZ), 6.0, 5.0)
	# low lamps on the kerb, one side and then the other
	var bl := k.part("bollard", 90.0)
	bl.prism("bas", Kit.cruci(0.20, 0.20, 2, 0.04), 0.0, 0.62)
	bl.prism("brz", Kit.cruci(0.22, 0.22, 2, 0.04), 0.62, 0.66, {"bot": true})
	bl.prism("g.warm", Kit.cruci(0.15, 0.15, 2, 0.03), 0.66, 0.86, {"top": false})
	bl.prism("brz", Kit.cruci(0.23, 0.23, 2, 0.04), 0.86, 0.93, {"bot": true})
	bl.prism("brz", Kit.cruci(0.14, 0.14, 2, 0.03), 0.93, 0.98)
	bl.sol_cyl(Vector3.ZERO, 0.18, 1.0)
	for i in range(1, 13):
		var zz := -3.5 - GRID * 0.5 * i
		if absf(zz - PLZ) < 9.0:
			continue
		for s: float in [-1.0, 1.0]:
			k.put("bollard", k.at(Vector3(s * 4.3, 0.34, zz)))
	# ... and a chain from each to the next, open where the steps go down
	var ch := k.part("chain", 0.0)
	for j in 44:
		var a := Vector3(0, _sag(j / 44.0), 6.9 * (j / 44.0 - 0.5))
		var b := Vector3(0, _sag((j + 1) / 44.0), 6.9 * ((j + 1) / 44.0 - 0.5))
		ch.tube("brass", PackedVector3Array([a.lerp(b, 0.10), b.lerp(a, 0.10)]), 0.010, 4)
		ch.tube("brass", PackedVector3Array([a.lerp(b, -0.09), a.lerp(b, 0.12)]), 0.019, 5, true)
	for i in range(0, 12):
		var z0 := -3.5 - GRID * 0.5 * i
		var z1 := z0 - GRID * 0.5
		if absf(z0 - PLZ) < 9.0 or absf(z1 - PLZ) < 9.0:
			continue
		for s: float in [-1.0, 1.0]:
			if STEPS.any(func(q: Array) -> bool: return float(q[0]) == s and float(q[1]) < z0 and float(q[1]) > z1):
				continue
			k.put("chain", k.at(Vector3(s * 4.3, 1.19, (z0 + z1) * 0.5)))
	# the mains: three a side over the causeway's edge, yoked to the piers
	for s: float in [-1.0, 1.0]:
		for j in 3:
			var y := 7.2 + 0.86 * j
			k.tube("main", PackedVector3Array([Vector3(s * 7.4, y, 0.0), Vector3(s * 7.4, y, HZ)]), 0.31, 14)
		k.tube("brass", PackedVector3Array([Vector3(s * 6.7, 6.6, 0.0), Vector3(s * 6.7, 6.6, HZ)]), 0.10, 8)
		k.tube("verd", PackedVector3Array([Vector3(s * 8.0, 6.5, 0.0), Vector3(s * 8.0, 6.5, HZ)]), 0.16, 10)
		for i in 6:
			var zz := -7.0 - GRID * i
			for dz: float in [-1.5, 1.5]:
				k.bx("iron", minf(s * 6.5, s * 9.3), 6.15, zz + dz - 0.12, maxf(s * 6.5, s * 9.3), 6.35, zz + dz + 0.12, 0.02)
				k.bx("iron", minf(s * 6.5, s * 6.72), 6.35, zz + dz - 0.12, maxf(s * 6.5, s * 6.72), 9.7, zz + dz + 0.12, 0.02)
				k.bx("iron", minf(s * 6.5, s * 9.3), 9.7, zz + dz - 0.12, maxf(s * 6.5, s * 9.3), 9.9, zz + dz + 0.12, 0.02)
				for y: float in [6.25, 9.8]:      # (they ended two feet short of the pier, and held up six pipes from there)
					k.bx("iron", minf(s * 9.12, s * 9.26), y - 0.30, zz + dz - 0.26, maxf(s * 9.12, s * 9.26), y + 0.30, zz + dz + 0.26, 0.02, "e" if s > 0.0 else "w")


static func _sag(t: float) -> float:
	return -0.24 * 4.0 * t * (1.0 - t)


## a flight through the kerb down to a stage a hand over the water, and from the stage's end another down into it
static func _water_steps(k: Kit, z: Node3D) -> void:
	for q: Array in STEPS:
		var s: float = q[0]
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(s * 4.5, 0.0, q[1])))      # (x is out over the water)
		for j in 4:
			k.bx("bas", 0.30 * j, -1.9, -1.2, 0.30 * (j + 1), -0.16 * (j + 1), 1.2, 0.0, "bwn" if j == 3 else "bwns")
			k.bx("brz", 0.30 * (j + 1) - 0.045, -0.16 * (j + 1) - 0.02, -1.2, 0.30 * (j + 1) + 0.004, -0.16 * (j + 1) + 0.003, 1.2, 0.0, "bw")
		k.bx("bas", 1.2, -1.9, -1.2, 1.86, STAGE, 1.2, 0.0, "bwn")
		k.bx("brz", 1.82, STAGE - 0.05, -1.2, 1.864, STAGE + 0.003, 1.2, 0.0, "bw")
		for j in 4:
			k.bx("bas", 0.90, -1.9, 1.2 + 0.28 * j, 1.86, STAGE - 0.16 * (j + 1), 1.2 + 0.28 * (j + 1), 0.0, "bn")
		k.sol_hull(PackedVector3Array([Vector3(0, 0, -1.2), Vector3(0, 0, 1.2), Vector3(1.4, STAGE, -1.2), Vector3(1.4, STAGE, 1.2),
			Vector3(0, -1.9, -1.2), Vector3(0, -1.9, 1.2), Vector3(1.4, -1.9, -1.2), Vector3(1.4, -1.9, 1.2)]))
		k.sol_box(1.4, -1.9, -1.2, 1.86, STAGE, 1.2)
		k.sol_hull(PackedVector3Array([Vector3(0.9, STAGE, 1.2), Vector3(1.86, STAGE, 1.2), Vector3(0.9, WY - 0.6, 2.6), Vector3(1.86, WY - 0.6, 2.6),
			Vector3(0.9, -1.9, 1.2), Vector3(1.86, -1.9, 1.2), Vector3(0.9, -1.9, 2.6), Vector3(1.86, -1.9, 2.6)]))
		# the cheeks, a lamp on each, the post one moors to; and how deep it is, cut in the causeway's side
		k.sb("bas", 0.0, -1.9, 1.2, 0.86, 0.34, 1.66, 0.03, "bw")
		k.sb("bas", 0.0, -1.9, -1.66, 0.86, 0.34, -1.2, 0.03, "bw")
		k.sb("bas", 0.86, -1.9, -1.66, 1.86, -0.30, -1.2, 0.03, "bw")
		for e: float in [-1.0, 1.0]:
			k.put("bollard", k.at(Vector3(0.42, 0.34, e * 1.43)))
		k.lathe_at("brz", Vector2(1.55, -1.43), PackedVector2Array([Vector2(0.10, -0.30), Vector2(0.10, -0.27), Vector2(0.055, -0.24), Vector2(0.055, 0.02), Vector2(0.10, 0.05), Vector2(0.10, 0.09), Vector2(0.0, 0.11)]), 14)
		for j in 11:
			k.bx("gilt" if j % 5 == 0 else "ashd", 0.0, -1.0 + 0.09 * j, 2.6, 0.012, -0.985 + 0.09 * j, 2.6 + (0.34 if j % 5 == 0 else 0.20), 0.0, "w")
		k.pop()
		z.call("omni", Vector3(s * 5.6, 0.9, float(q[1]) + s * 1.1), Color(1.0, 0.72, 0.42), 0.7, 5.5, {"att": 1.2, "fog": 0.8, "far": 60.0})
	# the wardens' punt: flat, tarred, swim-ended; a pole, a pail for the measure, a lamp
	var p := Kit.new()
	_hull(p, "cab", "brz", "woods", 1.70, 2.30, 0.40, 0.52, -0.14, 0.34)
	for x: float in [-1.05, 0.55]:
		p.bx("woods", -0.49, 0.22, x - 0.11, 0.49, 0.255, x + 0.11, 0.006)
	p.bx("woods", -0.44, 0.28, 1.50, 0.44, 0.32, 2.12, 0.006)
	p.tube("woods", PackedVector3Array([Vector3(0.30, 0.385, -2.45), Vector3(0.22, 0.365, 2.60)]), 0.022, 7, true)
	p.tube("iron", PackedVector3Array([Vector3(0.302, 0.386, -2.55), Vector3(0.298, 0.384, -2.38)]), 0.027, 7, true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.17, 0.04, -0.35)))
	p.lathe("verd", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.12, 0.0), Vector2(0.155, 0.27), Vector2(0.165, 0.27), Vector2(0.165, 0.29), Vector2(0.145, 0.29), Vector2(0.115, 0.02), Vector2(0.0, 0.02)]), 18)
	p.tube("brz", Kit.bend(PackedVector3Array([Vector3(-0.155, 0.28, 0), Vector3(-0.13, 0.50, 0), Vector3(0.13, 0.50, 0), Vector3(0.155, 0.28, 0)]), 0.10), 0.007, 6)
	p.pop()
	p.tube("brz", PackedVector3Array([Vector3(0, 0.32, 1.95), Vector3(0, 0.62, 1.95)]), 0.014, 7)
	p.prism("brz", Kit.cruci(0.085, 0.085, 2, 0.02), 0.62, 0.64, {"bot": true})
	p.prism("g.lamp", Kit.cruci(0.065, 0.065, 2, 0.015), 0.64, 0.80, {"top": false})
	p.prism("brz", Kit.cruci(0.09, 0.09, 2, 0.02), 0.80, 0.83, {"bot": true})
	p.sol_box(-0.5, -0.14, -2.2, 0.5, 0.34, 2.2)
	var t := Transform3D(Basis.IDENTITY, Vector3(4.5 + 1.34, WY, float(STEPS[0][1]) + 6.7))
	var punt: Node3D = z.call("mover", "Punt", p, t, true)
	k.tube("parch", PackedVector3Array([Vector3(4.92, 0.42, float(STEPS[0][1]) + 1.62), Vector3(5.12, -0.10, float(STEPS[0][1]) + 2.4), Vector3(5.45, -0.55, float(STEPS[0][1]) + 3.4), Vector3(5.72, -0.66, float(STEPS[0][1]) + 4.1), Vector3(5.84, -0.64, float(STEPS[0][1]) + 4.45)]), 0.013, 6)
	var ph := [0.0]
	z.call("tick", func(dt: float) -> void:
		ph[0] = float(ph[0]) + dt
		punt.transform = t * Transform3D(Basis.from_euler(Vector3(0.004 * sin(float(ph[0]) * 0.71), 0.006 * sin(float(ph[0]) * 0.23), 0.011 * sin(float(ph[0]) * 0.93))), Vector3(0, 0.008 * sin(float(ph[0]) * 0.8), 0)))


## a flat boat about the origin, its length along z: half its length at the bottom and at the rim, half its breadth, the same; hollow
static func _hull(p: Kit, key: String, rim: String, floor_: String, l0: float, l1: float, b0: float, b1: float, y0: float, y1: float) -> void:
	var T := 0.045
	for s: float in [-1.0, 1.0]:
		p.quad(key, Vector3(s * b0, y0, -l0), Vector3(s * b0, y0, l0), Vector3(s * b1, y1, l1), Vector3(s * b1, y1, -l1), Vector3(s, 0, 0))
		p.quad(key, Vector3(-b0, y0, s * l0), Vector3(b0, y0, s * l0), Vector3(b1, y1, s * l1), Vector3(-b1, y1, s * l1), Vector3(0, -0.4, s))
		p.quad(key, Vector3(s * (b0 - T), y0 + 0.16, -l0), Vector3(s * (b0 - T), y0 + 0.16, l0), Vector3(s * (b1 - T), y1, l1 - T), Vector3(s * (b1 - T), y1, -l1 + T), Vector3(-s, 0, 0))
		p.quad(key, Vector3(-b0 + T, y0 + 0.16, s * l0), Vector3(b0 - T, y0 + 0.16, s * l0), Vector3(b1 - T, y1, s * (l1 - T)), Vector3(-b1 + T, y1, s * (l1 - T)), Vector3(0, 0.4, -s))
		p.bx(rim, minf(s * b1, s * (b1 - T)) - 0.006, y1 - 0.004, -l1, maxf(s * b1, s * (b1 - T)) + 0.006, y1 + 0.016, l1, 0.0)
		p.bx(rim, -b1 + T, y1 - 0.004, minf(s * l1, s * (l1 - T)), b1 - T, y1 + 0.016, maxf(s * l1, s * (l1 - T)), 0.0, "ew")
	p.quad(floor_, Vector3(-b0, y0 + 0.16, -l0), Vector3(b0, y0 + 0.16, -l0), Vector3(b0, y0 + 0.16, l0), Vector3(-b0, y0 + 0.16, l0), Vector3.UP)


## the boat that goes round: up the water between two rows of piers as far as the wheel, and back nearer in, past the Sleeper twice, the second
## time at fifteen metres with the face before one. (On a shorter round it was only ever seen from behind, as a pile of steps.) It waits at its
## stage, and whoever stands on it goes with it.
static func _boat(z: Node3D) -> void:
	var host: Node = z.get("host")
	var X := -6.94
	var zs: float = STEPS[1][1]
	var way := PackedVector3Array()
	way.append(Vector3(X, 0, zs))
	way.append_array(Kit.bend(PackedVector3Array([Vector3(X, 0, zs), Vector3(X, 0, zs - 14.0), Vector3(-19.8, 0, zs - 14.0), Vector3(-19.8, 0, TURN), Vector3(-15.0, 0, TURN),
		Vector3(-15.0, 0, zs + 14.0), Vector3(X, 0, zs + 14.0), Vector3(X, 0, zs)]), 3.4, 12))
	var run := PackedFloat32Array([0.0])
	for j in range(1, way.size()):
		run.append(run[j - 1] + way[j].distance_to(way[j - 1]))
	var L := run[run.size() - 1]
	var pos := func(d: float) -> Vector3:
		d = fposmod(d, L)
		var j := 0
		while j < run.size() - 2 and d > run[j + 1]:
			j += 1
		return way[j].lerp(way[j + 1], clampf((d - run[j]) / maxf(run[j + 1] - run[j], 1e-4), 0.0, 1.0))
	var deck := STAGE - WY
	var b := Kit.new()      # (it faces +z)
	var lo := PackedVector2Array([Vector2(-0.42, -1.6), Vector2(-0.22, -2.1), Vector2(0.22, -2.1), Vector2(0.42, -1.6), Vector2(0.42, 1.6), Vector2(0.22, 2.1), Vector2(-0.22, 2.1), Vector2(-0.42, 1.6)])
	var hi := PackedVector2Array([Vector2(-0.55, -1.7), Vector2(-0.30, -2.35), Vector2(0.30, -2.35), Vector2(0.55, -1.7), Vector2(0.55, 1.7), Vector2(0.30, 2.35), Vector2(-0.30, 2.35), Vector2(-0.55, 1.7)])
	b.taper("anc", lo, -0.28, hi, deck - 0.05, {"top": false})
	b.prism("brz", hi, deck - 0.05, deck - 0.004)
	b.flat("woods", Kit.inset(hi, 0.05), deck)
	b.bx("g.cyan", -0.551, deck - 0.12, -1.2, -0.549, deck - 0.105, 1.2, 0.0, "e")
	b.bx("g.cyan", 0.549, deck - 0.12, -1.2, 0.551, deck - 0.105, 1.2, 0.0, "w")
	for s: float in [-1.0, 1.0]:      # a hoop at either end, and three jars of the water it has fetched
		b.tube("brz", Kit.bend(PackedVector3Array([Vector3(-0.36, deck, s * 1.98), Vector3(-0.36, deck + 0.62, s * 1.98), Vector3(0.36, deck + 0.62, s * 1.98), Vector3(0.36, deck, s * 1.98)]), 0.16), 0.016, 8)
		b.sol_box(-0.4, deck, s * 1.98 - 0.04, 0.4, deck + 0.7, s * 1.98 + 0.04)
	for j in 3:
		b.push(Transform3D(Basis.IDENTITY, Vector3(-0.27 + 0.27 * j, deck, -1.62)))
		b.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.065, 0.0), Vector2(0.112, 0.12), Vector2(0.115, 0.22), Vector2(0.07, 0.33), Vector2(0.052, 0.36), Vector2(0.065, 0.385), Vector2(0.0, 0.385)]), 18)
		b.pop()
	b.sol_box(-0.40, deck, -1.76, 0.40, deck + 0.4, -1.48)
	b.sol_box(-0.55, -0.28, -2.1, 0.55, deck, 2.1)
	b.sol_cyl(Vector3(0, deck, 1.35), 0.36, 2.0)
	var boat: Node3D = z.call("mover", "Boat", b, Transform3D(Basis.IDENTITY, Vector3(X, WY, zs)), true)
	var a: Dictionary = Servant.steward(z, "Boatman", Transform3D.IDENTITY, {"cloth": "blkc", "sash": "velv", "holds": "lamp", "glow": "g.lamp"})
	var lamp: Light3D = z.call("omni", Vector3(X, WY + 1.7, zs + 1.9), Color(1.0, 0.76, 0.46), 1.6, 12.0, {"nogi": true, "fog": 2.2, "att": 1.1, "name": "BoatLamp"})
	var st := {"d": 0.0, "v": 0.0, "hold": 14.0, "yaw": PI, "called": false, "aboard": false, "t": 0.0, "told": false, "wet": false, "by": false}
	var glass: Array = (a["arms"] as Node).find_children("*", "GeometryInstance3D", true, false)
	z.set_meta("boat", st)
	z.call("use", Vector3(-4.5 - 1.55, STAGE + 1.0, zs + 1.43), "Ring for the boat", func(_c: Dictionary) -> bool:
		st["called"] = true
		host.call("sound", "bell", (z as Node3D).transform * Vector3(-6.0, 0.4, zs + 1.4), 0.6)
		host.call("toast", "A small clear note", "Out between the piers the lamp stops, thinks about it, and comes on a little faster. It has gone that round since before there was a causeway. Until somebody thought of a bell, I suppose, it was simply waiting to be asked.", 7.0)
		return true, {"sub": "It has a round to go. It will come when it comes", "reach": 2.4, "until": func() -> bool: return bool(st["called"]) or float(st["hold"]) > 0.0})
	(z.get("pticks") as Array).append(func(dt: float) -> void:
		var w: CharacterBody3D = host.get("walker")
		var was: Transform3D = boat.transform
		var here: Vector3 = (z as Node3D).transform.affine_inverse() * w.global_position
		var lp: Vector3 = was.affine_inverse() * here
		var aboard: bool = absf(lp.x) < 0.75 and absf(lp.z) < 2.3 and lp.y > deck - 0.15 and lp.y < deck + 0.5
		if aboard and not bool(st["told"]):
			st["told"] = true
			host.call("toast", "It takes my weight", "One does not look round. The lamp dips by the breadth of a finger, and comes level again.", 8.0)
		if aboard and not bool(st["aboard"]) and float(st["hold"]) > 2.5:
			st["hold"] = 2.5
		if aboard != bool(st["aboard"]):      # (aboard, one is carried here to the millimetre; the body's own reckoning of a floor that turns slips)
			w.platform_floor_layers = 0 if aboard else 0xFFFFFFFF
		st["aboard"] = aboard
		st["t"] = float(st["t"]) + dt
		var d: float = st["d"]
		if float(st["hold"]) > 0.0:
			st["hold"] = float(st["hold"]) - dt
		else:
			var left := L - d
			var top := (1.9 if aboard else 2.6) if bool(st["called"]) else 0.95
			st["v"] = move_toward(float(st["v"]), minf(top, sqrt(2.0 * 0.28 * left) + 0.02), dt * 0.35)
			d += float(st["v"]) * dt
			if d >= L - 0.004:
				d = 0.0
				st["v"] = 0.0
				st["hold"] = 14.0
				st["called"] = false
			st["d"] = d
		var p: Vector3 = pos.call(d)
		var to: Vector3 = (pos.call(d + 0.9) as Vector3) - (pos.call(d - 0.9) as Vector3)
		var yaw := atan2(to.x, to.z)
		var turn := wrapf(yaw - float(st["yaw"]), -PI, PI)
		st["yaw"] = yaw
		boat.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_euler(Vector3(0.0, 0.0, 0.006 * sin(float(st["t"]) * 0.9))), p + Vector3(0, WY + 0.006 * sin(float(st["t"]) * 0.7), 0))
		if aboard:
			w.global_position = (z as Node3D).transform * (boat.transform * lp)
			host.set("yaw", float(host.get("yaw")) + turn)
		(a["root"] as Node3D).transform = boat.transform * Transform3D(Basis.IDENTITY, Vector3(0, deck, 1.35))
		lamp.position = boat.transform * Vector3(0, deck + 1.35, 1.95)
		# by the Sleeper the lamp goes down: the light that comes to that face is kept for it
		var off := smoothstep(13.5, 21.0, Vector2(p.x, p.z - PLZ).length())
		lamp.light_energy = 1.6 * lerpf(0.16, 1.0, off)
		for g: Node in glass:
			(g as GeometryInstance3D).set_instance_shader_parameter("dim", lerpf(0.22, 1.0, off))
		if aboard and off < 0.35 and not bool(st["by"]):
			st["by"] = true
			host.call("toast", "The lamp is turned down", "As one does in a house where somebody is asleep. When the crown is behind us it comes up again.", 9.0)
		# one who has got into the water is told what it is
		if here.y < WY - 0.35 and absf(here.x) < HX and here.z < 0.0 and here.z > HZ and not bool(st["wet"]):
			st["wet"] = true
			host.call("sound", "water", w.global_position, 0.8)
			host.call("toast", "It comes to the thigh, and it is cold", "This is what the capital drinks. Somebody will have to write down that I stood in it, and I know on which form. There are steps, on either side of the causeway.", 10.0))
	Servant.stand(z, a)


## what tells one how far it goes: a lamp on the ledge of every pier, a hand above the high-water mark, on the side that faces the way.
## The wardens fill them from the punt. Seen from the causeway they stand in rows behind one another until the dark has them all
static func _waterline(k: Kit, z: Node3D) -> void:
	var am := Color(1.0, 0.80, 0.52)
	for i in 6:
		var zz := -7.0 - GRID * i
		for s: float in [-1.0, 1.0]:
			for q: Array in [[24.5, -1.0, 1.15, 10.0], [38.5, -1.0, 0.95 if i % 2 == 0 else 0.0, 10.0], [10.5, 1.0, 0.85 if i % 2 == 1 else 0.0, 8.5]]:
				var x := s * (float(q[0]) + float(q[1]) * 2.23)
				if float(q[0]) < 11.0 and i % 2 == 0:
					continue
				k.put("bollard", k.at(Vector3(x, 0.5, zz)))
				if float(q[2]) > 0.0:
					z.call("omni", Vector3(x + s * float(q[1]) * 0.55, 0.95, zz), am, q[2], q[3], {"att": 1.0, "fog": 1.2, "far": 70.0, "spec": 1.0})


## the foot of the great main: where what has been written is put into the tubes that go up through the stalk. A breech of bronze lying
## along the causeway's edge, three throats rising from it to the mains, a door of glass at each, and the rack the capsules wait in
static func _foot(k: Kit, z: Node3D) -> void:
	k.sb("bas", -4.08, 0.0, -90.7, -3.18, 0.46, -86.3, 0.03, "b")
	k.sol_box(-4.0, 0.0, -90.6, -3.24, 1.7, -86.4)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-3.62, 1.08, -86.55)))      # (its length up the lathe's axis: away along the edge)
	var pr := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.18, 0.02), Vector2(0.29, 0.10), Vector2(0.31, 0.16), Vector2(0.31, 3.74), Vector2(0.29, 3.80), Vector2(0.18, 3.88), Vector2(0.0, 3.90)])
	k.lathe("brzb", pr, 26)
	for y: float in [0.20, 1.02, 1.36, 2.18, 2.52, 3.34, 3.66]:
		k.lathe("brass", PackedVector2Array([Vector2(0.31, y), Vector2(0.345, y + 0.01), Vector2(0.345, y + 0.05), Vector2(0.31, y + 0.06)]), 26)
	k.pop()
	for zz: float in [-87.2, -89.8]:      # what it lies in
		k.sb("brz", -3.92, 0.46, zz - 0.09, -3.32, 0.84, zz + 0.09, 0.02, "b")
	for j in 3:
		var zc := -87.24 - 1.24 * j
		var ym := 7.2 + 0.86 * j
		k.tube("main", Kit.bend(PackedVector3Array([Vector3(-3.62, 1.72, zc), Vector3(-3.62, ym - 1.2 + 0.25 * j, zc), Vector3(-7.4, ym, zc - 0.8)]), 1.1, 8), 0.17, 14)
		for y: float in [1.38, 1.70, 2.9, 4.1]:
			k.push(k.at(Vector3(-3.62, y, zc)))
			k.lathe("brass", PackedVector2Array([Vector2(0.17, 0.0), Vector2(0.225, 0.01), Vector2(0.225, 0.06), Vector2(0.17, 0.07)]), 18)
			k.pop()
		k.push(k.at(Vector3(-3.62, 1.36, zc)))
		k.lathe("brz", PackedVector2Array([Vector2(0.24, -0.02), Vector2(0.20, 0.10), Vector2(0.19, 0.34)]), 18)
		k.pop()
		# the door: a ring of brass on the side one stands at, frosted glass in it, a lever; and over it a dial
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(-3.30, 1.08, zc)))
		k.lathe("brass", PackedVector2Array([Vector2(0.20, -0.02), Vector2(0.20, 0.05), Vector2(0.155, 0.05), Vector2(0.150, 0.02)]), 22)
		k.lathe("g.dim", PackedVector2Array([Vector2(0.150, 0.020), Vector2(0.0, 0.028)]), 22)
		k.pop()
		k.tube("brass", PackedVector3Array([Vector3(-3.27, 1.08, zc + 0.17), Vector3(-3.20, 1.06, zc + 0.30), Vector3(-3.17, 0.90, zc + 0.33)]), 0.013, 6, true)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5 - 0.5), Vector3(-3.36, 1.50, zc + 0.62)))
		k.lathe("brass", PackedVector2Array([Vector2(0.095, -0.06), Vector2(0.095, 0.02), Vector2(0.080, 0.02)]), 18)
		k.lathe("g.neph", PackedVector2Array([Vector2(0.080, 0.012), Vector2(0.0, 0.014)]), 18)
		k.pop()
		k.tube("brass", PackedVector3Array([Vector3(-3.40, 1.46, zc + 0.62), Vector3(-3.55, 1.30, zc + 0.62)]), 0.014, 6)
	z.call("prop", "eternian_common_tube_rack", Vector3(-3.80, 0, -85.1), PI * 0.5)
	z.set_meta("bare", ["eternian_common_tube_rack"])
	# (the rack's label over it, where no capsule stands in front: letters, up)
	k.push(k.at(Vector3(-3.86, 1.80, -85.1), PI * 0.5))
	k.bx("brz", -0.36, 0.05, -0.05, 0.36, 0.33, -0.015, 0.008, "")
	for s: float in [-1.0, 1.0]:
		k.bx("brz", s * 0.24 - 0.02, -0.02, -0.045, s * 0.24 + 0.02, 0.06, -0.02, 0.0, "tb")
	k.panel("sign.post", Vector3(-0.325, 0.078, -0.010), Vector3(0.325, 0.078, -0.010), Vector3(0.325, 0.302, -0.010), Vector3(-0.325, 0.302, -0.010), Vector3.BACK)
	k.pop()
	z.call("omni", Vector3(-2.7, 2.3, -88.4), Color(1.0, 0.80, 0.52), 0.55, 4.5, {"att": 1.1, "fog": 0.5, "far": 60.0})


static func _plant(k: Kit, z: Node3D) -> void:
	# the plant in the side aisles: cisterns of verdigrised bronze, a pump with its wheel, the pipes that join them
	# (each joined to something: the two rows by the causeway come over and down into the mains, the outer ones out of the side walls)
	for q: Array in [["tank", PackedVector3Array([Vector3(0, 8.8, 0), Vector3(0, 11.2, 0), Vector3(10.1, 11.2, 0), Vector3(10.1, 9.0, 0)])],
		["tank_w", PackedVector3Array([Vector3(0, 8.8, 0), Vector3(0, 11.2, 0), Vector3(14.1, 11.2, 0)])]]:
		var t := k.part(q[0], 0.0)
		t.prism("bas", Plan.ngon(8, 3.3, 22.5), -1.6, 0.5)
		t.lathe("verd", PackedVector2Array([Vector2(2.7, 0.5), Vector2(2.7, 7.2), Vector2(2.7, 7.2), Vector2(2.5, 7.9), Vector2(1.9, 8.5), Vector2(1.0, 8.8), Vector2(0.0, 8.9)]), 32)
		for y: float in [0.6, 2.2, 3.8, 5.4, 7.0]:
			t.lathe("brz", PackedVector2Array([Vector2(2.7, y), Vector2(2.86, y), Vector2(2.86, y), Vector2(2.86, y + 0.2), Vector2(2.86, y + 0.2), Vector2(2.7, y + 0.2)]), 32)
		for j in 12:
			var a := TAU * j / 12.0
			t.push(Transform3D(Basis(Vector3.UP, -a), Vector3.ZERO))
			t.bx("brz", 2.64, 0.8, -0.05, 2.79, 7.0, 0.05, 0.0, "tbw")
			t.pop()
		t.tube("verd", Kit.bend(q[1], 0.9, 6), 0.34, 12)
		var e: Vector3 = (q[1] as PackedVector3Array)[-1]
		if q[0] == "tank":      # a saddle where it comes down on the main
			t.lathe_at("brz", Vector2(e.x, e.z), PackedVector2Array([Vector2(0.34, 8.86), Vector2(0.46, 9.0), Vector2(0.46, 9.0), Vector2(0.46, 9.50), Vector2(0.46, 9.50), Vector2(0.34, 9.50)]), 16)
		else:                   # a collar where it goes into the wall
			t.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(13.84, e.y, 0)))
			t.lathe("brz", PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.54, 0.0), Vector2(0.54, 0.0), Vector2(0.54, 0.18), Vector2(0.54, 0.18), Vector2(0.34, 0.26)]), 16)
			t.pop()
		t.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.9, 2.8)))
		t.bx("brzb", -0.45, 0.0, -0.1, 0.45, 1.0, 0.12, 0.02)
		for x: float in [-0.24, 0.0, 0.24]:
			t.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 0.66, 0.12)))
			t.lathe("brass", PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.10, 0.03), Vector2(0.085, 0.03)]), 14)
			t.lathe("g.neph", PackedVector2Array([Vector2(0.085, 0.025), Vector2(0.0, 0.026)]), 14)
			t.pop()
		t.pop()
	for i: Array in [[-17.5, -14.0], [17.5, -28.0], [17.5, -70.0], [-31.5, -56.0], [31.5, -14.0], [-31.5, -42.0], [31.5, -56.0], [-31.5, -70.0]]:
		var inner := absf(float(i[0])) < 20.0
		k.put("tank" if inner else "tank_w", k.at(Vector3(i[0], 0, i[1]), 0.0 if inner == (float(i[0]) < 0.0) else PI))
		k.sol_cyl(Vector3(i[0], -1.8, i[1]), 3.2, 9.0)
	for w: Array in [[17.5, -42.0], [-17.5, -28.0]]:
		var s := signf(w[0])
		k.sb("bas", float(w[0]) - 2.6, -1.8, float(w[1]) - 3.0, float(w[0]) + 2.6, 0.6, float(w[1]) + 3.0, 0.05, "b")
		for dz: float in [-1.9, 1.9]:
			k.bx("iron", float(w[0]) - 0.5, 0.6, float(w[1]) + dz - 0.25, float(w[0]) + 0.5, 3.4, float(w[1]) + dz + 0.25, 0.04, "b")
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(float(w[0]) + 1.6 * s, 1.5, float(w[1]) - 0.0)))
		k.pop()
		k.tube("verd", Kit.bend(PackedVector3Array([Vector3(float(w[0]) + 1.4 * s, -1.0, float(w[1])), Vector3(float(w[0]) + 1.4 * s, 4.4, float(w[1])), Vector3(float(w[0]) + 1.4 * s, 4.4, float(w[1]) + 12.0)]), 0.9, 6), 0.42, 12)      # (into the cistern next to it)
		var g := Kit.new()
		g.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		g.lathe("iron", PackedVector2Array([Vector2(2.3, -0.16), Vector2(2.7, -0.16), Vector2(2.7, -0.16), Vector2(2.7, 0.16), Vector2(2.7, 0.16), Vector2(2.3, 0.16), Vector2(2.3, 0.16), Vector2(2.3, -0.16)]), 40)
		g.lathe("brz", PackedVector2Array([Vector2(0.0, -0.3), Vector2(0.4, -0.3), Vector2(0.4, -0.3), Vector2(0.4, 0.3), Vector2(0.4, 0.3), Vector2(0.0, 0.3)]), 20)
		g.pop()
		for j in 8:
			g.push(Transform3D(Basis(Vector3.BACK, TAU * j / 8.0), Vector3.ZERO))
			g.taper("iron", PackedVector2Array([Vector2(-0.14, -0.06), Vector2(0.14, -0.06), Vector2(0.14, 0.06), Vector2(-0.14, 0.06)]), 0.35, PackedVector2Array([Vector2(-0.08, -0.05), Vector2(0.08, -0.05), Vector2(0.08, 0.05), Vector2(-0.08, 0.05)]), 2.35)
			g.pop()
		g.tube("iron", PackedVector3Array([Vector3(0, 0, -2.2), Vector3(0, 0, 2.2)]), 0.16, 12, true)
		var wh: Node3D = z.call("mover", "Wheel", g, Transform3D(Basis.IDENTITY, Vector3(w[0], 3.1, w[1])))
		var sp := 0.55 * s
		z.call("tick", func(dt: float) -> void: wh.rotate_object_local(Vector3.BACK, sp * dt))


static func _stalk(k: Kit) -> void:
	# the stalk: the old fabric, white, bare of the Heirs' stone; a slot cut through it for the way in; a fifth of its lines alive
	k.wall("anc", Vector2(-HX, HZ), Vector2(HX, HZ), 1.6, -2.0, TOP, [{"s": HX, "w": 4.4, "y": 0.0, "h": 7.0}], {"at": Vector2(0, -40), "orders": 3, "od": 0.5, "os": 0.7, "sillkey": "bas", "revkey": "anc"})
	for i in 13:
		var x := -42.0 + 7.0 * i
		if absf(x) < 4.0:
			continue
		k.bx("anc", x - 1.1, -1.8, HZ, x + 1.1, TOP, HZ + 0.7, 0.12, "nb")
		k.bx("anc", x - 0.7, -1.8, HZ + 0.7, x + 0.7, 17.0 + 3.0 * (i % 3), HZ + 1.2, 0.12, "nb")
		k.sol_box(x - 1.1, -1.8, HZ, x + 1.1, 8.0, HZ + 0.7)
		k.sol_box(x - 0.7, -1.8, HZ + 0.6, x + 0.7, 8.0, HZ + 1.2)
		var live := i in [3, 9, 10]
		k.bx("g.cyan" if live else "ancd", x - 0.05, 1.0, HZ + 1.2, x + 0.05, 15.0 + 3.0 * (i % 3), HZ + 1.23, 0.0, "n")
	# THE CUT: everything in it leans with its floor. It comes in as high and as wide as the way through the stalk, and three frames, one inside
	# the other, bring it down to a door's measure: 2.2 m by 3 for its last 22, so that what comes after it is high. (It was a comfortable
	# corridor 4.4 m by 7 all the way, and the shaft at its end was one more large room)
	k.sol_box(-2.4, -1.0, CUT0, 2.4, 0.0, HZ + 1.0)
	k.sol_hull(PackedVector3Array([Vector3(-2.4, 0, CUT0), Vector3(2.4, 0, CUT0), Vector3(-2.4, UP, CUT1), Vector3(2.4, UP, CUT1), Vector3(-2.4, -1, CUT0), Vector3(2.4, -1, CUT0), Vector3(-2.4, -1, CUT1), Vector3(2.4, -1, CUT1)]))
	for j in 4:      # (what stops one: the frames' own inner line, all along)
		var w: float = CUT_W[j] - (0.12 if j > 0 else 0.0)
		var h: float = CUT_H[j] - (0.12 if j > 0 else 0.0)
		var z0: float = CUT_Z[j]
		var z1: float = CUT_Z[j + 1]
		for s: float in [-1.0, 1.0]:
			k.sol_box(minf(s * w, s * 2.8), -1.0, z1, maxf(s * w, s * 2.8), 10.6, z0)
		k.sol_hull(PackedVector3Array([Vector3(-2.8, h + rise(z0), z0), Vector3(2.8, h + rise(z0), z0), Vector3(-2.8, h + rise(z1), z1), Vector3(2.8, h + rise(z1), z1),
			Vector3(-2.8, 10.7, z0), Vector3(2.8, 10.7, z0), Vector3(-2.8, 10.7, z1), Vector3(2.8, 10.7, z1)]))
	k.push(Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, -GRADE, 1)), Vector3(0, GRADE * CUT0, 0)))
	k.flat("f.flag", Plan.rect(-2.2, CUT_Z[3], 2.2, CUT0), 0.0)
	k.flat("f.flag", Plan.rect(-1.24, CUT1, 1.24, CUT_Z[3]), 0.0)
	for j in 4:
		var w: float = CUT_W[j]
		var h: float = CUT_H[j]
		var z0: float = CUT_Z[j]
		var z1: float = CUT_Z[j + 1]
		k.flat("anc", Plan.rect(-w, z1, w, z0), h, false)
		for s: float in [-1.0, 1.0]:
			k.wall("anc", Vector2(s * w, z0), Vector2(s * w, z1), 0.6, 0.0, h, [], {"at": Vector2(0, -110), "solid": false})      # (where the Throat's wall begins)
			k.bx("ancd", minf(s * w, s * (w - 0.10)), 0.0, z1, maxf(s * w, s * (w - 0.10)), 0.30, z0, 0.0, ("bn" if j == 0 else "bns") + ("e" if s > 0.0 else "w"))      # (two centimetres behind the ribs' own face; the first has an end, seen from the corner of the way in)
		if j == 0:
			for s: float in [-1.0, 1.0]:
				k.bx("g.warm", minf(s * 2.2, s * 2.12), 6.75, z1, maxf(s * 2.2, s * 2.12), 6.85, z0, 0.0, "ns" + ("e" if s > 0.0 else "w"))
			continue
		# the front of the next frame, with a dark line let into it round the way through; in the last, the line is alive
		var u := w - 0.12
		var v := h - 0.12
		var pw: float = CUT_W[j - 1]
		var ph: float = CUT_H[j - 1]
		for s: float in [-1.0, 1.0]:
			k.quad("anc", Vector3(minf(s * u, s * pw), 0, z0), Vector3(maxf(s * u, s * pw), 0, z0), Vector3(maxf(s * u, s * pw), ph, z0), Vector3(minf(s * u, s * pw), ph, z0), Vector3.BACK)
			k.bx("g.cyan" if j == 3 else "obs", minf(s * (u + 0.12), s * (u + 0.15)), 0.34, z0, maxf(s * (u + 0.12), s * (u + 0.15)), v + 0.15, z0 + 0.012, 0.0, "n")
		k.quad("anc", Vector3(-u, v, z0), Vector3(u, v, z0), Vector3(u, ph, z0), Vector3(-u, ph, z0), Vector3.BACK)
		k.bx("g.cyan" if j == 3 else "obs", -u - 0.12, v + 0.12, z0, u + 0.12, v + 0.15, z0 + 0.012, 0.0, "nwe")
	# where it meets the Throat's wall: the opening there is as wide as the frames, and a hand narrower than the walls between them
	var eu: float = CUT_W[3] - 0.12
	var ev: float = CUT_H[3] - 0.12 + 0.056      # (the floor still climbs here, five centimetres to go: the opening's head is level)
	for s: float in [-1.0, 1.0]:
		k.quad("anc", Vector3(minf(s * eu, s * CUT_W[3]), 0, CUT_Z[4] + 0.002), Vector3(maxf(s * eu, s * CUT_W[3]), 0, CUT_Z[4] + 0.002), Vector3(maxf(s * eu, s * CUT_W[3]), CUT_H[3], CUT_Z[4] + 0.002), Vector3(minf(s * eu, s * CUT_W[3]), CUT_H[3], CUT_Z[4] + 0.002), Vector3.BACK)
	k.quad("anc", Vector3(-eu, ev, CUT_Z[4] + 0.002), Vector3(eu, ev, CUT_Z[4] + 0.002), Vector3(eu, CUT_H[3], CUT_Z[4] + 0.002), Vector3(-eu, CUT_H[3], CUT_Z[4] + 0.002), Vector3.BACK)
	for i in 6:      # a band of basalt from side to side, for the foot; and over it a rib, with a lamp at each foot: a slope in the dark, and one looks where one treads
		var zz := HZ - 4.6 - 6.0 * i
		var j := mini(i + 1, 3)
		var u: float = CUT_W[j] - 0.12
		var v: float = CUT_H[j] - 0.12
		k.bx("bas", -u, 0.0, zz - 0.22, u, 0.008, zz + 0.22, 0.0, "bew")
		k.bx("anc", -u, v, zz - 0.6, u, CUT_H[j], zz + 0.6, 0.0, "tew" + ("s" if i < 3 else ""))
		for s: float in [-1.0, 1.0]:
			var bk := "e" if s > 0.0 else "w"
			k.bx("anc", minf(s * CUT_W[j], s * u), 0.0, zz - 0.6, maxf(s * CUT_W[j], s * u), v, zz + 0.6, 0.0, "tb" + bk + ("s" if i < 3 else ""))
			k.bx("g.cyan" if i == 4 and s > 0.0 else "obs", minf(s * u, s * (u - 0.012)), 0.9, zz - 0.02, maxf(s * u, s * (u - 0.012)), v - 0.3, zz + 0.02, 0.0, bk)
			k.bx("ancd", minf(s * u, s * (u - 0.08)), 0.40, zz - 0.42, maxf(s * u, s * (u - 0.08)), 0.46, zz + 0.42, 0.01, bk)
			k.bx("g.warm", minf(s * u, s * (u - 0.015)), 0.33, zz - 0.36, maxf(s * u, s * (u - 0.015)), 0.395, zz + 0.36, 0.0, "tns" + bk)
	k.pop()


static func _light(z: Node3D) -> void:
	var am := Color(1.0, 0.77, 0.48)
	z.call("spot", Vector3(0, 56.0, PLZ), Vector3(0, 0, PLZ), Color(0.80, 0.90, 1.0), 24.0, 74.0, 8.0, {"shadow": true, "fog": 5.0, "size": 0.4, "att": 0.35, "edge": 0.5, "gi": 1.6, "name": "Shaft"})
	for i in range(1, 13):
		var zz := -3.5 - GRID * 0.5 * i
		if absf(zz - PLZ) < 9.0:
			continue
		var s := 1.0 if i % 2 == 0 else -1.0
		z.call("omni", Vector3(s * 4.3, 1.5, zz), am, 1.0, 11.0, {"att": 1.2, "fog": 1.0, "far": 80.0})
	# the forest: a cold lamp at the water line behind each pair of piers, thrown up into the stepped heads
	var cold := Color(0.42, 0.72, 0.80)
	for i in 6:
		var zz := -7.0 - GRID * i
		for s: float in [-1.0, 1.0]:
			z.call("spot", Vector3(s * 14.2, -0.6, zz + 6.6), Vector3(s * 11.5, 17.0, zz), cold, 9.5 if i < 3 else 7.0, 30.0, 42.0, {"fog": 0.12, "att": 0.9, "far": 90.0})
			if i % 2 == 0:
				z.call("omni", Vector3(s * 31.5, 3.0, zz - 7.0), cold, 2.0, 26.0, {"att": 0.9, "fog": 0.4, "stands": "the cold lamps at the water line behind the far piers"})
	for q: Array in [[-17.5, -11.0], [17.5, -25.0], [-31.5, -53.0], [17.5, -67.0], [31.5, -11.0]]:
		z.call("omni", Vector3(q[0], 2.6, float(q[1]) + 1.0), Color(0.45, 1.0, 0.66), 0.5, 7.0, {"att": 1.2, "fog": 1.0})
	for x: float in [-21.0, 21.0, 28.0]:
		z.call("omni", Vector3(x, 8.0, HZ + 2.4), Color(0.15, 0.82, 0.95), 0.9, 13.0, {"att": 1.1, "fog": 1.0})
	for q: Array in [[-94.6, 5.4, 0.5, 9.0], [-105.0, 3.2, 0.22, 7.0], [-118.0, 2.4, 0.16, 7.0]]:
		z.call("omni", Vector3(0, float(q[1]) + rise(q[0]), q[0]), am, q[2], q[3], {"fog": 0.4, "spec": 0.0})
	for i in 6:
		var zz := HZ - 4.6 - 6.0 * i
		for s: float in [-1.0, 1.0]:
			z.call("omni", Vector3(s * (float(CUT_W[mini(i + 1, 3)]) - 0.44), 0.34 + rise(zz), zz), am, 0.55 if i < 2 else 0.40, 3.8, {"att": 1.1, "spec": 0.25, "fog": 0.3, "far": 60.0, "nogi": true, "name": "RibFoot"})
	# the sparks in the mains: four lamps that run with them
	var run: Array = []
	for i in 4:
		run.append(z.call("omni", Vector3(-6.4 if i % 2 == 0 else 6.4, 7.6, -20.0 * i), am, 0.8, 8.0, {"nogi": true, "fog": 1.5, "att": 1.2}))
	var t := [0.0]
	z.call("tick", func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		for i in 4:
			var q := fposmod(float(t[0]) * 14.0 + 27.0 * i, 124.0)
			(run[i] as Node3D).position.z = -q if i < 2 else -92.0 + q
			(run[i] as Light3D).light_energy = 0.8 if q < 90.0 else 0.0)
	z.call("bounce", Vector3(0, 11.5, -46.0), Vector3(92.0, 29.0, 94.0), {"interior": true, "energy": 0.85, "prop": 0.6})
	z.call("probe", Vector3(0, 11.0, -46.0), Vector3(91.0, 26.0, 92.0), {"off": Vector3(0, -8.0, 24.0)})
	z.call("dust", Vector3(0, 11.0, PLZ), Vector3(7, 24, 7), 500, Color(0.85, 0.94, 1.0), 0.022)
