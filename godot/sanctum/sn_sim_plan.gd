extends RefCounted
## WHERE THE SANCTUM'S PEOPLE LIVE, WORK AND WALK (2026-12-23): the walk graph (krator/sim/town/ktown_walk.gd), the places, their
## standing spots and seats, the beds and the census, as plain data in the frames of sn_plan.gd. No node is touched and nothing is
## drawn, so the sim (sn_sim_layer.gd) runs and is audited headless, and the builders draw the doors this file puts people through.
##
## TWO PEOPLES WHO NEVER MEET: the near side (the hall, the Register, the undercroft: those who ask and those who write it down) and
## the far side (the well's floors, the Roll, the Refuge, the house). Nobody commutes through the Throat, so the two halves of the
## graph are not joined, and nothing carried on one side reaches the other: PLAN.md, "One way up".
##
## A NODE tagged "in" is behind a wall (a stair in the poche, a core, a passage, a ward): a stretch between two of them is not drawn.
## Stacked floors are plain `add` + `link` (KTownWalk merges on the flat only, so a merged gallery would fall into the Forum).
## Every name and number here is *proposed*, not canon.

const Plan := preload("res://sanctum/sn_plan.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")

const FACES := [30.0, 90.0, 150.0, 210.0, 270.0, 330.0]
const CORES := [0, 2, 5]                 # the faces of the well with a core behind them: a slow paternoster in a shaft
const CORE_X := -11.2                    # its place along the face (the arcade's second shop front), its middle 37.2 m out
const CORE_AP := 37.2
const PUBLIC := [145.0, 150.0, 155.0, 160.0]
const LEVELS := [75.0, 105.0, 135.0, 145.0, 150.0, 155.0, 160.0, 255.0, 285.0, 315.0, 345.0]
const WAY_AP := 25.75                    # the middle of a gallery's walk
const FY := 135.0

## what holds what: kg and m3 a piece (godot/data/props/trade/cargo_amounts.json), and the goods' bulk densities
const HOLDS := {"generic_sack": [60.0, 0.065], "container_slatted_crate": [380.0, 0.36], "generic_storage_jar": [60.0, 0.05],
	"snowpotato_basket": [20.0, 0.0177], "eternian_mulberry_paper_ream_bale": [52.0, 0.056], "lux_celadon_porcelain_jar_crate": [64.0, 0.058],
	"pantry_chest": [60.0, 0.14], "desk_tray": [4.0, 0.008], "tube_rack": [40.0, 0.12]}
const KG_M3 := {"grain": 720.0, "roots": 420.0, "greens": 260.0, "tea": 180.0, "paper": 700.0, "files": 480.0}
## which piece a good goes in, where a place has that piece (a chest, a tray or a rack takes whatever it is given): grain is not poured
## into the tea jars because there is room in them
const BOX := {"grain": "generic_sack", "roots": "generic_sack", "greens": "container_slatted_crate", "tea": "generic_storage_jar", "paper": "eternian_mulberry_paper_ream_bale"}
## how the pieces stand: how many in a row, how many high, their pitch along the wall, out from it, up
const LAY := {"generic_sack": [4, 1, 0.47, 0.44, 0.0], "container_slatted_crate": [2, 1, 1.15, 0.8, 0.0], "generic_storage_jar": [3, 1, 0.5, 0.5, 0.0],
	"eternian_mulberry_paper_ream_bale": [3, 2, 0.62, 0.5, 0.30]}

var walk: RefCounted = null
var places := {}
var order: Array = []
var seats: Array = []                    # [key, world place, world yaw, dims, room, seat height, node]
var _stood: Array[Vector3] = []             # every spot and seat so far: nobody is asked to stand where another does
var homes: Array = []                    # place ids
var beds: Array = []                     # {id, home, at, side}
var files := {"w": [], "e": []}          # the two files before the screen: world places, the head first
var file_nodes := {"w": [], "e": []}
var desks: Array = []                    # the clerks' stools: {at, node, seat}
var doors: Array = []                    # the curtained doors people leave the drawn world by: {zone, xf (world: its foot, +z out), w, h, kind}
var fr := {}


static func make() -> RefCounted:
	var s: RefCounted = (load("res://sanctum/sn_sim_plan.gd") as Script).new()
	s.call("_make")
	return s


func _make() -> void:
	fr = Plan.frames()
	walk = KTownWalk.new(8.0, true)
	_near_side()
	_far_side()


# ------------------------------------------------------------------ frames
func at(zone: String, p: Vector3) -> Vector3:
	return (fr[zone] as Transform3D) * p


func yaw_of(zone: String, y: float) -> float:
	return (fr[zone] as Transform3D).basis.get_euler().y + y


## a point of the well: along a face (x, left to right as one looks at it), at an apothem and a height
func w(face: int, x: float, ap: float, y: float) -> Vector3:
	return (fr["well"] as Transform3D) * (Kit.facing_in(deg_to_rad(FACES[face]), y, ap) * Vector3(x, 0, 0))


## the yaw of one who stands at a face and looks at the middle of the well (turn PI: at the wall)
func wyaw(face: int, turn := 0.0) -> float:
	var a := deg_to_rad(FACES[face])
	return (fr["well"] as Transform3D).basis.get_euler().y + atan2(-cos(a), -sin(a)) + turn


## the well's corner after a face, at an apothem's radius
func wc(face: int, ap: float, y: float) -> Vector3:
	var a := deg_to_rad(FACES[face] + 30.0)
	return (fr["well"] as Transform3D) * Vector3(cos(a) * ap / 0.8660254, y, sin(a) * ap / 0.8660254)


func node(key: String, p: Vector3, tag := "") -> int:
	assert(walk.call("id", key) < 0, "a node twice: " + key)
	return walk.call("add", p, tag, key)


func link(a: Variant, b: Variant, kind := "walk") -> void:
	var i: int = a if a is int else walk.call("id", str(a))
	var j: int = b if b is int else walk.call("id", str(b))
	assert(i >= 0 and j >= 0, "no such node: %s, %s" % [str(a), str(b)])
	walk.call("link", i, j, kind)


## a curtained door: what is behind it is not built. The builders hang it (sn_parts.gd portiere), so it stands where people use it
func door(zone: String, foot: Vector3, out_yaw: float, wide: float, high: float, kind := "ward") -> void:
	doors.append({"zone": zone, "xf": Transform3D(Basis(Vector3.UP, out_yaw), foot), "w": wide, "h": high, "kind": kind})


static func doors_of(zone: String) -> Array:
	return (make().get("doors") as Array).filter(func(d: Dictionary) -> bool: return str(d["zone"]) == zone)


func chain(keys: Array, kind := "walk") -> void:
	for i in keys.size() - 1:
		link(keys[i], keys[i + 1], kind)


func id(key: String) -> int:
	return walk.call("id", key)


# ------------------------------------------------------------------ places
## a place in the shape of the town sims' records (loj_twenny/lt_sim_layer.gd `_add_place`), and each spot's own node beside it
func place(pid: String, kind: String, name: String, zone: String, at_node: Variant, o := {}) -> Dictionary:
	var n: int = at_node if at_node is int else id(str(at_node))
	assert(n >= 0, "a place with no node: " + pid)
	var d: Vector3 = o.get("door3", (walk.get("pos") as PackedVector3Array)[n])
	var p := {"id": pid, "key": pid, "kind": kind, "name": name, "zone": zone, "node": n, "door": Vector2(d.x, d.z), "door3": d, "outdoor": o.get("outdoor", true),
		"side": o.get("side", "far"), "posts": o.get("posts", 0), "workers": [], "stock": {}, "containers": [], "till": "", "recipe": {}, "spots": [], "yaws": [], "spot_node": [], "taken": {},
		"keep": {}, "deck_y": d.y, "site": "sanctum", "cap_kg": 0.0, "cap_m3": 0.0, "acts": o.get("acts", ["WORK"]), "pairs": {}, "poses": {}}
	places[pid] = p
	order.append(pid)
	return p


func spot(p: Dictionary, q: Vector3, yaw: float, n: Variant = null) -> int:
	_stood.append(q)
	(p["spots"] as Array).append(q)
	(p["yaws"] as Array).append(yaw)
	(p["spot_node"] as Array).append(int(p["node"]) if n == null else (n if n is int else id(str(n))))
	return (p["spots"] as Array).size() - 1


## is there room to stand here: nobody else's spot or seat within arm's reach
func clear(q: Vector3, r := 0.74) -> bool:
	for o: Vector3 in _stood:
		if absf(o.y - q.y) < 1.0 and o.distance_to(q) < r:
			return false
	return true


## two who talk: a metre apart, face to face (each spot knows the other). Left out where there is no room for both
func pair(p: Dictionary, c: Vector3, yaw: float, n: Variant) -> void:
	var d := Vector3(sin(yaw), 0, cos(yaw)) * 0.52
	if not (clear(c - d) and clear(c + d)):
		return
	var a := spot(p, c - d, yaw, n)
	var b := spot(p, c + d, yaw + PI, n)
	p["pairs"][a] = b
	p["pairs"][b] = a


## a knot of n, all turned to its middle: each is said to talk with the one across
func knot(p: Dictionary, c: Vector3, r: float, n: int, yaw: float, at_node: Variant) -> void:
	var first := (p["spots"] as Array).size()
	if not clear(c, r + 0.8):
		return
	for j in n:
		var a := yaw + TAU * j / n + 0.16 * sin(float(j) * 5.1 + yaw * 3.0)
		spot(p, c + Vector3(sin(a), 0, cos(a)) * r * (1.0 + 0.10 * cos(float(j) * 2.7 + yaw)), a + PI, at_node)
	for j in n:
		p["pairs"][first + j] = first + (j + int(n / 2.0)) % n


## what holds the place's stock: pieces that are drawn there, and the limits they set. at0: the middle of the back row, yaw: the way out
## from the wall behind them
func holds(p: Dictionary, prop: String, n: int, at0: Vector3 = Vector3.INF, yaw := 0.0) -> void:
	(p["containers"] as Array).append({"prop": prop, "n": n, "at": at0 if at0 != Vector3.INF else p["door3"], "yaw": yaw, "drawn": at0 != Vector3.INF})
	p["cap_kg"] = float(p["cap_kg"]) + float(HOLDS[prop][0]) * n
	p["cap_m3"] = float(p["cap_m3"]) + float(HOLDS[prop][1]) * n


## where each piece of a `holds` stands, the first ones at the wall (world)
static func stand_of(e: Dictionary) -> Array:
	var out: Array = []
	var L: Array = LAY.get(e["prop"], [1, 1, 1.0, 1.0, 0.0])
	var n := int(e["n"])
	var cols := mini(int(L[0]), n)
	var t := Transform3D(Basis(Vector3.UP, float(e["yaw"])), e["at"])
	for i in n:
		var c := i % cols
		var h := int(i / float(cols)) % int(L[1])
		var r := int(i / float(cols * int(L[1])))
		var j := float(posmod(hash(Vector2i(i, cols)), 1000)) / 999.0 - 0.5
		out.append(t * Transform3D(Basis(Vector3.UP, 0.22 * j), Vector3((c - (cols - 1) * 0.5) * float(L[2]) + 0.03 * j, h * float(L[4]), r * float(L[3]))))
	return out


func seat(key: String, q: Vector3, yaw: float, dims: Vector3, room: String, h: float, n: Variant) -> void:
	seats.append([key, q, yaw, dims, room, h, n if n is int else id(str(n))])
	for j in maxi(1, int(dims.x / 0.6)):
		var x := (float(j) - (maxi(1, int(dims.x / 0.6)) - 1) * 0.5) * 0.6
		_stood.append(q + Basis(Vector3.UP, yaw) * Vector3(x, 0, 0.35))


## a ward: its people's beds, its pantry, a few places to stand at its table. Nobody sees into it
func home(pid: String, name: String, side: String, door: Variant, inner: Vector3, bed_at: Array, zone: String) -> void:
	var n := node(pid, inner, "in")
	link(door, n)
	var p := place(pid, "home", name, zone, n, {"outdoor": false, "side": side, "acts": ["SLEEP", "EAT", "REST"]})
	for j in bed_at.size():
		var b: Vector3 = bed_at[j]
		beds.append({"id": "%s.%d" % [pid, j], "home": pid, "at": b, "side": side})
		spot(p, b.lerp(inner, 0.55) + Vector3(0.35 * (j % 3 - 1), 0, 0.3 * (j % 2)), 0.0, n)
	holds(p, "pantry_chest", maxi(1, int(ceil(bed_at.size() / 4.0))))
	homes.append(pid)


# ------------------------------------------------------------------ the near side
func _near_side() -> void:
	var P := func(x: float, z: float, y := 0.0) -> Vector3: return at("petitions", Vector3(x, y, z))
	var R := func(x: float, z: float, y := 0.0) -> Vector3: return at("register", Vector3(x, y, z))
	var U := func(x: float, z: float, y := 0.0) -> Vector3: return at("undercroft", Vector3(x, y, z))
	# the gate and the portal
	node("gate.dock", at("gate", Vector3(7.5, 0, -16.0)))
	node("gate.n", P.call(1.2, 3.4))
	node("pet.in", P.call(0.6, -5.4))
	chain(["gate.dock", "gate.n", "pet.in"])
	# the hall: a lane each side of the files, an aisle behind the piers, a way across at each bay
	var bay := [-12.4, -22.4, -32.4, -42.4, -52.4]
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		node("nave.%s.0" % s, P.call(m * 4.6, -7.0))
		link("pet.in", "nave.%s.0" % s)
		node("aisle.%s.0" % s, P.call(m * 17.6, -7.0))
		for i in 5:
			var zz: float = maxf(bay[i], -49.6)
			node("nave.%s.%d" % [s, i + 1], P.call(m * 4.6, zz))
			node("aisle.%s.%d" % [s, i + 1], P.call(m * 17.6, bay[i]))
			link("nave.%s.%d" % [s, i], "nave.%s.%d" % [s, i + 1])
			link("aisle.%s.%d" % [s, i], "aisle.%s.%d" % [s, i + 1])
			if i < 4:
				link("nave.%s.%d" % [s, i + 1], "aisle.%s.%d" % [s, i + 1])
		node("aisle.%s.end" % s, P.call(m * 18.7, -57.2))
		node("lobby.%s" % s, P.call(m * 18.9, -61.0))
		node("lobby.%s.foot" % s, P.call(m * 18.4, -64.6))
		node("lobby.%s.head" % s, P.call(m * 14.9, -64.6, 1.6))
		node("side.%s" % s, P.call(m * 10.8, -64.5, 1.6))
		node("side.%s.in" % s, P.call(m * 1.7, -65.4, 1.6))
		chain(["aisle.%s.5" % s, "aisle.%s.end" % s, "lobby.%s" % s, "lobby.%s.foot" % s, "lobby.%s.head" % s, "side.%s" % s, "side.%s.in" % s])
	link("nave.w.5", "nave.e.5")
	node("paper.stair.head", P.call(0.0, -66.0, 1.6))
	node("paper.stair.foot", P.call(0.0, -68.4))
	chain(["side.w.in", "paper.stair.head", "paper.stair.foot"])
	link("side.e.in", "paper.stair.head")
	# the hostel over the aisles, up a stair in the front wall
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		node("host.%s.door" % s, P.call(m * 18.8, -5.7))
		link("host.%s.door" % s, "aisle.%s.0" % s)
		door("petitions", P.call(m * 18.8, -4.56), yaw_of("petitions", PI), 1.8, 3.2, "hostel")
		var way := [Vector3(18.8, 0.0, -3.3), Vector3(22.6, 3.9, -3.0), Vector3(15.2, 7.8, -2.6), Vector3(18.8, 11.6, -3.2), Vector3(18.8, 11.6, -8.2)]
		var last := "host.%s.door" % s
		for j in way.size():
			var v: Vector3 = way[j]
			node("host.%s.%d" % [s, j], P.call(m * v.x, v.z, v.y), "in")
			link(last, "host.%s.%d" % [s, j])
			last = "host.%s.%d" % [s, j]
		for h in 7:      # (four rows on the one deck, three on the deck over it)
			var b: Array = []
			var y := 11.6 if h < 4 else 14.8
			var q := h % 4
			for j in 11:
				b.append(P.call(m * (21.6 - 2.6 * int(q / 2.0)), -9.6 - 2.1 * (j + (q % 2) * 11.4), y))
			home("home.hostel.%s%d" % [s, h + 1], "the hostel over the %s aisle, %s row" % ["west" if s == "w" else "east", ["first", "second", "third", "fourth", "fifth", "sixth", "seventh"][h]], "near", last, P.call(m * (17.0 - 0.9 * int(q / 2.0)), -20.0 - 23.0 * (q % 2), y), b, "petitions")
	# the hall as a place: its two files (kept by the sim), its benches, its censors and ushers
	var hall := place("pet.hall", "hall", "the Hall of Petitions", "petitions", "nave.w.2", {"side": "near", "acts": ["ASK", "SIT", "READ", "PAIL"]})
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		for j in 15:
			var zz := -47.0 + 1.55 * j
			(files[s] as Array).append(P.call(m * 1.35, zz))
			var near := 5
			for i in 5:
				if absf(maxf(bay[i], -49.6) - zz) < absf(maxf(bay[near - 1], -49.6) - zz):
					near = i + 1
			(file_nodes[s] as Array).append(id("nave.%s.%d" % [s, near]))
		for i in 5:
			for dz: float in [-2.6, 2.6]:
				seat("sn_bench", P.call(m * 21.4, bay[i] + dz), yaw_of("petitions", -m * PI * 0.5), Vector3(2.2, 0.5, 0.52), "pet.hall", 0.5, "aisle.%s.%d" % [s, i + 1])
			spot(hall, P.call(m * 16.2, bay[i] + 2.4), yaw_of("petitions", PI), "aisle.%s.%d" % [s, i + 1])
			spot(hall, P.call(m * 16.2, bay[i] - 2.4), yaw_of("petitions", PI), "aisle.%s.%d" % [s, i + 1])
			spot(hall, P.call(m * 19.7, bay[i] + 0.55), yaw_of("petitions", m * PI * 0.5), "aisle.%s.%d" % [s, i + 1])      # (before the dead of the State)
	hall["spread"] = []      # (everybody taking the seat next to the way in filled one aisle and left the other empty)
	for m: float in [-1.0, 1.0]:
		for i in 5:
			(hall["spread"] as Array).append(P.call(m * 21.4, bay[i]))
	var cen := place("pet.screen", "post", "the censors before the screen", "petitions", "nave.w.5", {"side": "near", "posts": 2})
	spot(cen, P.call(-6.6, -50.4), yaw_of("petitions", 0.35), "nave.w.5")
	spot(cen, P.call(6.6, -50.4), yaw_of("petitions", -0.35), "nave.e.5")
	var ush := place("pet.round", "round", "the ushers' round", "petitions", "nave.w.3", {"side": "near", "posts": 2})
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		for i in 5:
			spot(ush, P.call(m * 5.6, maxf(bay[i], -49.0) + 1.3), yaw_of("petitions", -m * PI * 0.5), "nave.%s.%d" % [s, i + 1])
			spot(ush, P.call(m * 15.2, bay[i]), yaw_of("petitions", m * PI * 0.5), "aisle.%s.%d" % [s, i + 1])
	# ... and what their round is for: the trays on the desk before the screen, and the two mouths in the wall behind it. They take the
	# petitions in at the end of one aisle and come back by the other's (sn_sim_layer.gd `_usher`)
	var tr := place("pet.trays", "round", "the trays before the screen", "petitions", "nave.w.5", {"side": "near"})
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		node("dais.%s.foot" % s, P.call(m * 3.4, -51.62))
		node("dais.%s" % s, P.call(m * 3.2, -53.95, 1.6))
		chain(["nave.%s.5" % s, "dais.%s.foot" % s, "dais.%s" % s])
		spot(tr, P.call(m * 2.06, -54.12, 1.6), yaw_of("petitions", -m * PI * 0.5), "dais.%s" % s)
		var sl := place("near.slips.%s" % s, "round", "the mouth in the wall behind the screen", "petitions", "side.%s" % s, {"side": "near"})
		spot(sl, P.call(m * 8.2, -65.24, 1.6), yaw_of("petitions", PI), "side.%s" % s)
	# the store in the west lobby, the porters' room in the east one; the dock where the canal porters set down
	var st := place("near.store", "store", "the near side's store", "petitions", "lobby.w", {"side": "near", "posts": 2, "door3": P.call(-20.6, -61.6)})
	var out_e := yaw_of("petitions", PI * 0.5)
	holds(st, "generic_sack", 12, P.call(-22.5, -62.7), out_e)
	holds(st, "container_slatted_crate", 1, P.call(-21.9, -65.35), yaw_of("petitions", 0.0))
	holds(st, "generic_storage_jar", 2, P.call(-20.3, -65.5), yaw_of("petitions", 0.0))
	holds(st, "eternian_mulberry_paper_ream_bale", 6, P.call(-22.4, -60.5), out_e)
	for q: Vector2 in [Vector2(-20.2, -60.6), Vector2(-20.4, -62.2), Vector2(-20.2, -63.7), Vector2(-17.4, -60.6), Vector2(-17.0, -62.2), Vector2(-18.7, -63.2)]:
		spot(st, P.call(q.x, q.y), yaw_of("petitions", -PI * 0.5), "lobby.w")
	# ... and whoever makes the giant: at the bench, or behind the screen with a hand in each hand, trying them on the next one
	var bn := place("near.bench", "garden", "the bench where the giant is made", "petitions", "lobby.w", {"side": "near", "posts": 1})
	spot(bn, P.call(-16.10, -60.62), yaw_of("petitions", 0.0), "lobby.w")
	spot(bn, P.call(-9.95, -61.75, 1.6), yaw_of("petitions", -0.30), "side.w")
	var pr := place("near.porters", "room", "the porters' room", "petitions", "lobby.e", {"side": "near", "acts": ["REST", "SOCIALIZE"]})
	for q: Array in [[19.55, -62.0, 0.5], [19.55, -62.75, 0.5], [19.6, -63.5, 0.4], [20.6, -61.15, 1.0], [21.75, -61.75, -0.55], [16.6, -61.4, 0.5]]:      # (round the table, and one by himself)
		spot(pr, P.call(q[0], q[1]), yaw_of("petitions", PI * float(q[2])), "lobby.e")
	var dk := place("near.dock", "dock", "the porters' stone in the south atrium", "gate", "gate.dock", {"side": "near"})
	for j in 6:      # (at the stone, their faces to it)
		spot(dk, at("gate", Vector3(8.72, 0, -14.0 - 0.88 * j)), yaw_of("gate", PI * 0.5), "gate.dock")
	# (as much as the boat can bring when the store is bare: CANAL_RUN)
	holds(dk, "generic_sack", 10, at("gate", Vector3(9.58, 0.72, -14.72)), yaw_of("gate", PI * 0.5))
	holds(dk, "eternian_mulberry_paper_ream_bale", 4, at("gate", Vector3(9.56, 0.72, -16.55)), yaw_of("gate", -PI * 0.5))
	holds(dk, "generic_storage_jar", 2, at("gate", Vector3(9.56, 0.72, -18.0)), yaw_of("gate", PI * 0.5))
	# the atrium: a way round the pool; people out of the files for the air, by twos at its kerb and by threes and fours on the stones,
	# and none on the white ones
	for j in 6:
		var a := TAU * j / 6.0
		node("gate.a%d" % j, at("gate", Vector3(cos(a) * 14.2, 0, sin(a) * 14.2)))
	for j in 6:
		if j == 2 or j == 3:      # (behind the line's back, where it goes round the pool)
			var a := TAU * (j + 0.5) / 6.0
			node("gate.b%d" % j, at("gate", Vector3(cos(a) * 12.7, 0, sin(a) * 12.7)))
			chain(["gate.a%d" % j, "gate.b%d" % j, "gate.a%d" % ((j + 1) % 6)])
		else:
			link("gate.a%d" % j, "gate.a%d" % ((j + 1) % 6))
	link("gate.a5", "gate.dock")
	link("gate.a5", "gate.n")
	# the line at the door, along the white stone, and a lane outside it for those who are only passing
	node("gate.nw", at("gate", Vector3(-5.8, 0, -24.9)))
	node("gate.q0", at("gate", Vector3(-4.7, 0, -22.4)))
	node("gate.q1", at("gate", Vector3(-4.7, 0, -18.4)))
	node("gate.q2", at("gate", Vector3(-4.8, 0, -14.0)))
	chain(["gate.n", "gate.nw", "gate.q0", "gate.q1", "gate.q2", "gate.a4"])
	var Gate := preload("res://sanctum/sn_z_gate.gd")
	# the forecourt: out through the gate either side of the white stone, down the steps; benches under the lamps, the kerbs of the
	# nearest trees, a counter with an urn. On the west side the line has the stone next to the white one, and one passes behind it
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		node("fore.%s.court" % s, at("gate", Vector3(m * 5.3, 0, 20.0)))
		node("fore.%s.in" % s, at("gate", Vector3(m * 5.2, 0, 27.6)))
		node("fore.%s.mid" % s, at("gate", Vector3(m * 5.2, 0, 38.0)))
		node("fore.%s.out" % s, at("gate", Vector3(m * 5.2, 0, 51.0)))
		node("fore.%s.foot" % s, at("gate", Vector3(m * 5.4, -0.5, 55.8)))
		chain(["gate.a2" if s == "w" else "gate.a1", "fore.%s.court" % s, "fore.%s.in" % s, "fore.%s.mid" % s, "fore.%s.out" % s, "fore.%s.foot" % s])
		# two lanes a side, within the masts and without them, their nodes between one mast and the next; a third along the trees
		var prev := "fore.%s.foot" % s
		var prn := prev
		for i in 4:
			var nn := "fore.%s.%d" % [s, i]
			var zz: float = [57.6, 67.5, 82.5, 97.5][i]
			node(nn, at("gate", Vector3(m * 12.9, -0.5, zz)))
			node(nn + "n", at("gate", Vector3(m * 7.6, -0.5, zz)))
			node(nn + "g", at("gate", Vector3(m * 19.2, -0.5, 60.0 + 15.0 * i)))
			link(prev, nn)
			link(prn, nn + "n")
			prev = nn
			prn = nn + "n"
			if i > 0:
				link(nn, nn + "n")
				link("fore.%s.%dg" % [s, i - 1], nn + "g")
		link("fore.%s.1" % s, "fore.%s.1g" % s)      # (between the benches)
		link("fore.%s.2" % s, "fore.%s.2g" % s)      # (and none at the first pair of masts: there stand the tea and the letters)
	# the line itself (sn_z_gate.gd `line`), each to be reached from the nearest node of the lane behind it
	node("fore.w.la", at("gate", Vector3(-5.8, -0.5, 62.4)))
	node("fore.w.lb", at("gate", Vector3(-5.8, -0.5, 73.6)))
	node("fore.w.lc", at("gate", Vector3(-5.8, -0.5, 85.0)))
	node("fore.w.ld", at("gate", Vector3(-5.8, -0.5, 96.0)))
	chain(["fore.w.foot", "fore.w.la", "fore.w.lb", "fore.w.lc", "fore.w.ld"])
	link("fore.w.la", "fore.w.1n")
	link("fore.w.lb", "fore.w.1n")
	link("fore.w.lc", "fore.w.2n")
	link("fore.w.ld", "fore.w.3n")
	var lane := ["gate.q0", "gate.q1", "gate.q2", "gate.a4", "gate.b3", "gate.a3", "gate.b2", "gate.a2", "fore.w.court", "fore.w.in", "fore.w.mid", "fore.w.out", "fore.w.foot", "fore.w.la", "fore.w.lb", "fore.w.lc", "fore.w.ld"]
	var ln := place("near.line", "yard", "the line to the hall's door", "gate", "gate.q0", {"side": "near", "acts": ["ASK", "PAIL"], "door3": at("gate", Vector3(-3.35, 0, -25.2))})
	for q: Array in Gate.line():
		var v := at("gate", Vector3((q[0] as Vector2).x, Gate.ground((q[0] as Vector2).y), (q[0] as Vector2).y))
		var best := ""
		var bd := INF
		for nn: String in lane:
			var d := (walk.get("pos") as PackedVector3Array)[id(nn)].distance_to(v)
			if d < bd:
				bd = d
				best = nn
		# (from here to the one before: over the steps, if they lie between)
		var n: int = (ln["spots"] as Array).size()
		if n > 0 and (ln["spots"][n - 1] as Vector3).y > v.y + 0.2:
			ln["by"] = {n: [at("gate", Vector3(Gate.LINE_X, -0.5, 54.1)), at("gate", Vector3(Gate.LINE_X, 0.0, 52.8))]}
		spot(ln, v, yaw_of("gate", q[1]), best)
	var fc := place("near.fore", "yard", "the forecourt", "gate", "fore.w.0", {"side": "near", "acts": ["READ", "SOCIALIZE", "SIT", "PAIL"]})
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		for i in 4:
			seat("sn_bench", at("gate", Vector3(m * 16.5, -0.5, 67.5 + 15.0 * i)), yaw_of("gate", -m * PI * 0.5), Vector3(3.0, 0.5, 0.52), "near.fore", 0.5, "fore.%s.%d" % [s, mini(i + 1, 3)])
			seat("sn_kerb_bench", at("gate", Vector3(m * 21.71, -0.5, 63.5 + 7.5 * (i * 2 - (1 if i > 0 else 0)))), yaw_of("gate", -m * PI * 0.5), Vector3(2.6, 0.44, 0.42), "near.fore", 0.44, "fore.%s.%dg" % [s, mini(i, 3)])
	# (beside the lanes, never on them)
	for q: Array in [[-13.9, 58.5, -0.5, "w.0"], [-13.8, 59.9, -0.45, "w.0"], [-9.4, 66.0, 0.6, "w.1n"], [5.6, 79.0, -0.42, "e.2n"]]:
		spot(fc, at("gate", Vector3(q[0], -0.5, q[1])), yaw_of("gate", PI * float(q[2])), "fore." + str(q[3]))
	for q: Array in [[-14.9, 64.1, 0.3, "w.1"], [20.5, 67.3, 0.6, "e.0g"], [-20.5, 79.5, 0.2, "w.1g"], [9.4, 70.4, 0.45, "e.1n"], [-9.4, 79.4, 0.1, "w.2n"], [5.6, 62.4, 0.8, "e.1n"], [5.6, 94.0, 0.0, "e.3n"]]:
		pair(fc, at("gate", Vector3(q[0], -0.5, q[1])), yaw_of("gate", PI * float(q[2])), "fore." + str(q[3]))
	for q: Array in [[-20.6, 67.2, 3, "w.0g"], [15.6, 62.2, 4, "e.1"], [20.6, 93.6, 3, "e.2g"]]:
		knot(fc, at("gate", Vector3(q[0], -0.5, q[1])), 0.85, q[2], 1.3 * float(q[2]), "fore." + str(q[3]))
	# and on mats, round a brazier, those who have been here longest: they have it down to an art
	for q: Array in Gate.MATS:
		for j in 4:
			var a := float(q[2]) + TAU * (j + 0.5) / 4.0
			seat("sn_mat_seat", at("gate", Vector3(float(q[0]) + sin(a) * 1.02, -0.5, float(q[1]) + cos(a) * 1.02)), yaw_of("gate", a + PI), Vector3(0.8, 0.05, 0.6), "near.fore", 0.05, "fore." + str(q[3]))
	# bread at the second counter; and whoever writes for those who cannot, at a high desk of their own, two stools before it
	for q: Array in [[-13.95, 78.1, -0.5, "w.2"], [-13.9, 79.4, -0.44, "w.2"]]:
		spot(fc, at("gate", Vector3(q[0], -0.5, q[1])), yaw_of("gate", PI * float(q[2])), "fore." + str(q[3]))
	node("fore.let.a", at("gate", Vector3(13.7, -0.5, 56.1)))
	node("fore.let.b", at("gate", Vector3(16.06, -0.5, 56.1)))
	node("fore.let", at("gate", Vector3(16.06, -0.38, 58.4)))
	chain(["fore.e.0", "fore.let.a", "fore.let.b", "fore.let"])
	var lt := place("near.letters", "post", "the counter where letters are written", "gate", "fore.let", {"side": "near", "posts": 1})
	spot(lt, at("gate", Vector3(16.06, -0.38, 58.55)), yaw_of("gate", -PI * 0.5), "fore.let")
	for x: float in [-0.62, 0.62]:
		seat("sn_letter_stool", at("gate", Vector3(13.98, -0.5, 58.6 + x)), yaw_of("gate", PI * 0.5), Vector3(0.42, 0.45, 0.42), "near.fore", 0.45, "fore.e.0")
	var am := place("near.atrium", "yard", "the south atrium", "gate", "gate.a4", {"side": "near", "acts": ["READ", "SOCIALIZE"]})
	for j in 6:
		var a := TAU * (j + 0.5) / 6.0
		var out := Vector3(cos(a), 0, sin(a))
		var along := Vector3(-out.z, 0, out.x)
		var nn := "gate.a%d" % j
		var face := yaw_of("gate", atan2(-out.x, -out.z))
		if j in [0, 5]:                    # (not where the white way comes in, nor on the west, where the line goes round)
			pair(am, at("gate", out * 10.5 + along * (2.9 - 0.6 * (j % 3))), face + PI * 0.5, nn)
			pair(am, at("gate", out * 10.6 - along * (3.3 - 0.5 * (j % 2))), face + PI * 0.5, nn)
			spot(am, at("gate", out * 10.35 - along * (0.4 - 0.5 * (j % 2))), face, nn)
		if j in [0, 2, 3]:
			knot(am, at("gate", out * 18.6 + along * (3.0 - 2.0 * j)), 0.85, 3 + j % 2, 0.7 * j, nn)
	# the two rooms off it (sn_z_gate.gd `_room`): someone who keeps the cloaks, whoever is giving one up, whoever is at the water
	var f2: Transform3D = Gate.side_frame(2)
	var f3: Transform3D = Gate.side_frame(3)
	node("gate.cl.o", at("gate", f2 * Vector3(0.0, 0, 1.4)))
	node("gate.cl.i", at("gate", f2 * Vector3(0.55, 0, -3.1)))
	node("gate.cl.f", at("gate", f2 * Vector3(2.45, 0, -3.4)))
	node("gate.cl.g", at("gate", f2 * Vector3(2.45, 0, -5.02)))
	node("gate.cl.k", at("gate", f2 * Vector3(0.0, 0, -5.02)))
	chain(["gate.a2", "gate.cl.o", "gate.cl.i", "gate.cl.f", "gate.cl.g", "gate.cl.k"])
	node("gate.wa.o", at("gate", f3 * Vector3(0.0, 0, 1.4)))
	node("gate.wa.i", at("gate", f3 * Vector3(0.6, 0, -4.4)))
	chain(["gate.a4", "gate.wa.o", "gate.wa.i"])
	var ck := place("near.cloaks", "post", "the cloakroom", "gate", "gate.cl.k", {"side": "near", "posts": 1})
	spot(ck, at("gate", f2 * Vector3(-0.35, 0, -4.96)), yaw_of("gate", f2.basis.get_euler().y), "gate.cl.k")
	spot(am, at("gate", f2 * Vector3(0.55, 0, -3.44)), yaw_of("gate", f2.basis.get_euler().y + PI), "gate.cl.i")
	for x: float in [0.48, 2.34]:
		spot(am, at("gate", f3 * Vector3(x, 0, -6.02)), yaw_of("gate", f3.basis.get_euler().y + PI), "gate.wa.i")
	# the Register: an axis, a way between the desks, the stools; its wards over the near side, up two stairs in the entrance wall
	node("reg.in", R.call(0.0, -1.6))
	link("paper.stair.foot", "reg.in")
	var prev := "reg.in"
	node("reg.x", R.call(0.0, -4.4))
	link(prev, "reg.x")
	prev = "reg.x"
	var dsk := place("reg.desks", "office", "the Register's desks", "register", "reg.x", {"side": "near", "posts": 43})
	for j in 9:
		var zd := -7.0 - 2.7 * j
		var row := "reg.row.%d" % j
		node(row, R.call(0.0, zd - 1.7))
		link(prev, row)
		prev = row
		for s: float in [-1.0, 1.0]:
			var last := row
			for c in 3:
				var x := s * (4.0 + 2.55 * c)
				var kk := "reg.d.%d.%d.%d" % [j, int(s), c]
				node(kk, R.call(x, zd - (1.72 if j < 8 else 1.46)))      # (behind the last row stand the dispatch rigs)
				link(last, kk)
				last = kk
				if (j * 7 + c * 3 + (1 if s > 0 else 0)) % 5 != 0:
					desks.append({"at": R.call(x, zd - 0.90), "yaw": yaw_of("register", 0.06 * ((desks.size() * 5) % 7 - 3)), "node": id(kk), "row": j})
					seat("sn_desk_stool", R.call(x, zd - 0.90), yaw_of("register", 0.06 * (((desks.size() - 1) * 5) % 7 - 3)), Vector3(0.44, 0.46, 0.40), "reg.desks", 0.45, kk)
			spot(dsk, R.call(s * 2.55, zd - 0.9), yaw_of("register", s * PI * 0.5), row)
	holds(dsk, "desk_tray", 43)
	node("reg.end", R.call(0.0, -33.8))
	link(prev, "reg.end")
	for q: float in [-1.0, 1.0]:
		node("reg.n.%d" % int(q), R.call(q * 8.6, -4.9))
		node("reg.side.%d" % int(q), R.call(q * 12.9, -4.4))
		node("reg.back.%d" % int(q), R.call(q * 12.9, -33.8))
		chain(["reg.x", "reg.n.%d" % int(q), "reg.side.%d" % int(q)])
		link("reg.side.%d" % int(q), "reg.back.%d" % int(q))
		link("reg.back.%d" % int(q), "reg.end")
	var dis := place("reg.dispatch", "dispatch", "the dispatch bank", "register", "reg.end", {"side": "near"})
	holds(dis, "tube_rack", 2)
	for q: Vector3 in [Vector3(-3.5, 0, -31.0), Vector3(3.5, 0, -31.0), Vector3(-3.3, 0, -32.2), Vector3(3.3, 0, -32.2)]:
		spot(dis, R.call(q.x, q.z), yaw_of("register", signf(q.x) * PI * 0.5), "reg.end")
	var wy := place("reg.ways", "yard", "the Register's aisles", "register", "reg.x", {"side": "near", "acts": ["SOCIALIZE", "READ"]})
	for s: float in [-1.0, 1.0]:
		for j in 5:
			var n0 := "reg.side.%d" % int(s) if j < 3 else "reg.back.%d" % int(s)
			spot(wy, R.call(s * 13.6, -7.0 - 5.6 * j), yaw_of("register", s * PI * 0.5), n0)
		pair(wy, R.call(s * 9.0, -3.7), yaw_of("register", 0.7 * s), "reg.n.%d" % int(s))
	for s: float in [-1.0, 1.0]:
		var nm := "w" if s < 0.0 else "e"
		node("ward.%s.door" % nm, R.call(s * 10.0, -1.4))
		link("ward.%s.door" % nm, "reg.n.%d" % int(s))
		door("register", R.call(s * 10.0, 0.0), yaw_of("register", PI), 1.6, 2.8)
		var last := "ward.%s.door" % nm
		var flights := 7 if s < 0.0 else 8
		for j in flights:
			var yy := 21.4 / 6.0 * j if j < 7 else 24.6
			node("ward.%s.%d" % [nm, j], R.call(s * (10.0 if j % 2 == 0 else 4.0), 1.3, yy), "in")
			link(last, "ward.%s.%d" % [nm, j])
			last = "ward.%s.%d" % [nm, j]
		for h in 3:
			var b: Array = []
			var yb := 21.4 if s < 0.0 else 24.6
			for j in 11 + int(h == 2):      # (the last row has one more: whoever writes letters at the gate and whoever minds the cloaks live here as well)
				b.append(R.call(-10.5 + 2.1 * j - 1.05 * int(h == 2), 3.6 + 2.2 * h, yb))
			home("home.ward.%s%d" % [nm, h + 1], "the clerks' %s ward, %s row" % ["lower" if s < 0.0 else "upper", ["first", "second", "third"][h]], "near", last, R.call(s * 6.0, 2.7 + 2.2 * h, yb), b, "register")
	# the Paper Gate and the undercroft
	node("paper.a", R.call(0.0, -37.6))
	node("paper.b", R.call(0.0, -51.0))
	chain(["reg.end", "paper.a", "paper.b"])
	node("und.0", U.call(0.0, -1.2, 3.0))      # the landing; a flight down along the wall on either hand, and back by the quay
	for q: Array in [["und.1", 0.0, -14.0], ["und.2", 0.0, -25.0], ["und.3", 0.0, -34.2]]:
		node(q[0], U.call(q[1], q[2]))
	link("paper.b", "und.0")
	for s: float in [-1.0, 1.0]:
		var nm := "w" if s < 0.0 else "e"
		node("und.t." + nm, U.call(s * 4.65, -1.15, 3.0))
		node("und.f." + nm, U.call(s * 10.05, -1.15))
		node("und.q." + nm, U.call(s * 11.0, -3.2))
		node("und.r." + nm, U.call(s * 3.4, -3.25))
		chain(["und.0", "und.t." + nm, "und.f." + nm, "und.q." + nm, "und.r." + nm, "und.1"])
	chain(["und.1", "und.2", "und.3"])
	for s: float in [-1.0, 1.0]:
		var nm := "w" if s < 0.0 else "e"
		node("und.i.%s0" % nm, U.call(s * 4.0, -34.7))
		node("und.i.%s1" % nm, U.call(s * 8.3, -42.0 - 0.02 * s))
		node("und.i.%s2" % nm, U.call(s * 4.0, -49.3))
	node("und.4", U.call(0.0, -49.8))
	for s: String in ["w", "e"]:
		chain(["und.3", "und.i.%s0" % s, "und.i.%s1" % s, "und.i.%s2" % s, "und.4"])
	for q: Array in [["und.5", 0.0, -60.0], ["und.6", 0.0, -74.0], ["und.7", 0.0, -87.0]]:
		node(q[0], U.call(q[1], q[2]))
	chain(["und.4", "und.5", "und.6", "und.7"])
	var mn := place("und.mains", "dispatch", "the foot of the great main", "undercroft", "und.7", {"side": "near", "posts": 1})
	holds(mn, "tube_rack", 1)
	for q: Vector3 in [Vector3(-2.7, 0, -89.6), Vector3(-1.2, 0, -89.9), Vector3(-2.8, 0, -87.8), Vector3(1.6, 0, -89.6)]:
		spot(mn, U.call(q.x, q.z), yaw_of("undercroft", PI + 0.5 if q.x < 0.0 else PI - 0.5), "und.7")
	var wd := place("und.round", "round", "the wardens' round", "undercroft", "und.1", {"side": "near", "posts": 1})
	for q: Array in [[3.2, -9.0, 0.5, "und.1"], [-3.2, -19.0, -0.5, "und.1"], [3.3, -30.7, 0.5, "und.2"], [7.5, -40.0, -0.5, "und.i.e1"], [-7.5, -44.0, 0.5, "und.i.w1"], [3.2, -56.0, 0.5, "und.5"], [-3.2, -67.0, -0.5, "und.5"], [3.2, -80.0, 0.5, "und.6"]]:
		spot(wd, U.call(q[0], q[1]), yaw_of("undercroft", float(q[2]) * PI), q[3])
	var pool := place("und.pool", "yard", "the Sleeper's kerb", "undercroft", "und.3", {"side": "near", "acts": ["SOCIALIZE", "READ"]})
	for q: Array in [[2.6, -34.9, 0.0, "und.3"], [-2.6, -34.9, 0.0, "und.3"], [6.7, -37.8, -1.05, "und.i.e0"], [-6.7, -37.8, 1.05, "und.i.w0"], [6.7, -46.2, -2.1, "und.i.e2"], [-6.7, -46.2, 2.1, "und.i.w2"], [2.4, -49.0, PI, "und.4"], [-2.4, -49.0, PI, "und.4"]]:
		spot(pool, U.call(q[0], q[1]), yaw_of("undercroft", float(q[2]) + PI), q[3])


# ------------------------------------------------------------------ the far side
func _far_side() -> void:
	# the cores: a car's stop at every floor
	for c: int in CORES:
		var last := ""
		for y: float in LEVELS:
			var k := "core.%d.%d" % [c, int(y)]
			node(k, w(c, CORE_X, CORE_AP, y), "in")
			if last != "":
				link(last, k, "core")
			last = k
	_square()
	for y: float in PUBLIC:
		_gallery(y, true)
	for y: float in [105.0, 255.0, 285.0, 315.0]:
		_gallery(y, false)
	_farm()
	_roll()
	_refuge()
	_house()
	_top()
	_wards()


static func _porch_key(y: float, i: int, x: float) -> String:
	return "g%d.%d.d%d" % [int(y), i, int(roundf(x * 10.0))]


## where one stands before a door in a gallery's back wall, on the walk's nodes to either side of it
func _porch(y: float, i: int, x: float, kind := "ward") -> String:
	var k := _porch_key(y, i, x)
	if id(k) >= 0:
		return k
	node(k, w(i, x, 26.45 - 0.7 * Plan.jut(y, i), y))
	var a := clampi(int(floor(x / 4.0)) * 4, -12, 8)
	link(k, "g%d.%d.%d" % [int(y), i, a])
	link(k, "g%d.%d.%d" % [int(y), i, a + 4])
	door("well", w(i, x, 27.249 - Plan.jut(y, i), y), wyaw(i), 1.25 if kind == "ward" else (1.6 if kind == "core.g" else 1.7), 2.6 if kind == "ward" else 3.2, kind)
	return k


## a floor's ring behind its parapet, and the doors of the cores on it
func _gallery(y: float, public: bool) -> void:
	var L := "g%d" % int(y)
	for i in 6:
		for x: float in [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]:
			node("%s.%d.%d" % [L, i, int(x)], w(i, x, WAY_AP, y))
		node("%s.c%d" % [L, i], wc(i, WAY_AP, y))
		chain(["%s.%d.-12" % [L, i], "%s.%d.-8" % [L, i], "%s.%d.-4" % [L, i], "%s.%d.0" % [L, i], "%s.%d.4" % [L, i], "%s.%d.8" % [L, i], "%s.%d.12" % [L, i], "%s.c%d" % [L, i]])
	for i in 6:
		link("%s.c%d" % [L, i], "%s.%d.-12" % [L, (i + 1) % 6])
	for c: int in CORES:
		var x := -12.0 if public else -10.5
		_porch(y, c, x, "core.g" if public else "leaf")
		node("%s.core%d" % [L, c], w(c, x, 28.6, y), "in")
		link(_porch_key(y, c, x), "%s.core%d" % [L, c])
		link("%s.core%d" % [L, c], "core.%d.%d" % [c, int(y)])
	if public:
		var p := place("rail.%d" % int(y), "yard", "the parapet at %d m" % int(y), "well", "%s.0.0" % L, {"acts": ["WORK", "SOCIALIZE", "LEAN"], "posts": 0})
		# (in the middle of a bay, not behind a column: six of the seven, and which one is left out goes round with the side and the floor. On
		# the Balconies it is always the middle one; there two stand out on the balcony itself, on every other side)
		for i in 6:
			for j in 7:
				if j == (3 if y == 150.0 else (i * 2 + int(y / 5.0)) % 7):
					continue
				spot(p, w(i, -12.0 + 4.0 * j, 24.78, y), wyaw(i), "%s.%d.%d" % [L, i, -12 + 4 * j])
			if y == 150.0:
				node("%s.out%d" % [L, i], w(i, 0.0, 23.7, y))
				link("%s.%d.0" % [L, i], "%s.out%d" % [L, i])
				if i % 2 == 1:
					for x: float in [-0.75, 0.75]:
						spot(p, w(i, x, 22.72, y), wyaw(i), "%s.out%d" % [L, i])


func _square() -> void:
	var L := "sq"
	for i in 6:
		for x: float in [-7.0, 0.0, 7.0]:
			node("sq.i%d.%d" % [i, int(x)], w(i, x, 16.9, FY))
		node("sq.ic%d" % i, wc(i, 16.9, FY))
		for x: float in [-11.0, -6.0, 0.0, 6.0, 11.0]:
			var xo := x * 1.01
			if (i == 3 and x > 10.0) or (i == 4 and x < -10.0):
				xo = signf(x) * 9.2      # (the lift's shaft has its rail in that corner)
			node("sq.o%d.%d" % [i, int(x)], w(i, xo, 22.4, FY))
			node("sq.r%d.%d" % [i, int(x)], w(i, x * 1.01, 25.75, FY))
			node("sq.a%d.%d" % [i, int(x)], w(i, x * 1.01, 30.4, FY))
			chain(["sq.o%d.%d" % [i, int(x)], "sq.r%d.%d" % [i, int(x)], "sq.a%d.%d" % [i, int(x)]])
		node("sq.ac%d" % i, wc(i, 30.4, FY))
		chain(["sq.i%d.-7" % i, "sq.i%d.0" % i, "sq.i%d.7" % i, "sq.ic%d" % i])
		chain(["sq.o%d.-11" % i, "sq.o%d.-6" % i, "sq.o%d.0" % i, "sq.o%d.6" % i, "sq.o%d.11" % i])
		chain(["sq.a%d.-11" % i, "sq.a%d.-6" % i, "sq.a%d.0" % i, "sq.a%d.6" % i, "sq.a%d.11" % i, "sq.ac%d" % i])
		if i % 2 == 1:      # (on the other sides the middle is the tea stand's or the stones players')
			link("sq.i%d.0" % i, "sq.o%d.0" % i)
		link("sq.i%d.-7" % i, "sq.o%d.-6" % i)
		link("sq.i%d.7" % i, "sq.o%d.6" % i)
	for i in 6:
		link("sq.ic%d" % i, "sq.i%d.-7" % ((i + 1) % 6))
		link("sq.ac%d" % i, "sq.a%d.-11" % ((i + 1) % 6))
	for c: int in CORES:
		node("sq.core%d" % c, w(c, CORE_X, 34.0, FY))
		door("well", w(c, CORE_X, 35.04, FY), wyaw(c), 1.9, 3.4, "core")
		link("sq.a%d.-11" % c, "sq.core%d" % c)
		link("sq.core%d" % c, "core.%d.%d" % [c, int(FY)])
	# the three bridges and the platform round the clock
	for i in 6:
		node("sq.p%d" % i, w(i, 0.0, 5.06, FY))
		node("sq.pc%d" % i, wc(i, 5.06, FY))
	for i in 6:
		chain(["sq.p%d" % i, "sq.pc%d" % i, "sq.p%d" % ((i + 1) % 6)])
	for i: int in [1, 3, 5]:
		node("sq.b%d" % i, w(i, 0.0, 7.2, FY + 0.0))
		chain(["sq.i%d.0" % i, "sq.b%d" % i, "sq.p%d" % i])
	# the square as the place it is: the Exchange, where proxies stand in pairs and say what they were told to say
	var ex := place("forum.exchange", "exchange", "the Exchange", "well", "sq.i3.0", {"posts": 120, "acts": ["WORK", "SOCIALIZE"]})
	# benches by the hole, the kerb of the clock's pool, the stools of the stones game
	for i: int in [0, 2, 4]:
		for x: float in [-4.0, 4.0]:
			seat("sn_bench", w(i, x, 14.6, FY), wyaw(i, PI if x > 0.0 else 0.0), Vector3(2.4, 0.5, 0.52), "forum", 0.5, "sq.i%d.%d" % [i, 7 if x > 0.0 else -7])
	for i in 6:
		seat("sn_kerb_bench", w(i, 0.0, 3.9, FY), wyaw(i, PI), Vector3(3.2, 0.46, 0.5), "forum", 0.46, "sq.p%d" % i)
	for i: int in [0, 2]:
		for q in 3:
			var t := (fr["well"] as Transform3D) * Kit.facing_in(deg_to_rad(FACES[i]), FY, 19.4 + 0.5 * (q % 2)) * Transform3D(Basis(Vector3.UP, 0.3 * (q - 1)), Vector3(-5.0 + 5.0 * q, 0, 0))
			for s in 4:
				var u := t * Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3.ZERO)
				seat("sn_stones_stool", u * Vector3(0, 0, 0.98), u.basis.get_euler().y + PI, Vector3(0.42, 0.46, 0.42), "forum", 0.46, "sq.o%d.%d" % [i, [-6, 0, 6][q]])
	# at the foot of the lift, for whoever has an hour and wants to see who comes down
	var li := place("forum.lift", "yard", "the foot of the lift", "well", "sq.ic3", {"acts": ["SOCIALIZE"]})
	var la := deg_to_rad(FACES[3] + 30.0)
	for q: Array in [[22.80, -0.95, 0.0], [22.60, 0.80, 0.0], [21.70, -0.20, 0.3], [21.40, 1.25, -0.4]]:
		spot(li, (fr["well"] as Transform3D) * (Kit.radial(la, FY, q[0]) * Vector3(0, 0, q[1])), (fr["well"] as Transform3D).basis.get_euler().y + atan2(cos(la), sin(la)) + float(q[2]), "sq.ic3")
	var fo := place("forum", "yard", "the Forum", "well", "sq.i0.0", {"acts": ["SOCIALIZE", "SIT", "PAIL", "REST"]})
	for i in 6:
		for x: float in [-9.0, 0.6, 9.0]:
			spot(fo, w(i, x, 13.55, FY), wyaw(i), "sq.i%d.%d" % [i, 7 if x > 5.0 else (0 if x > 0.0 else -7)])
	for i in 6:                       # round the clock, faces up
		for x: float in [-1.7, 1.5]:
			spot(fo, w(i, x, 5.5, FY), wyaw(i, 0.06 * x), "sq.p%d" % i)
	# the knots, two a side between the hole and the trees and one under the arcade; then the pairs, wherever there is room left
	for i in 6:
		for q: Array in [[-7.6, 16.6, 4], [7.4, 17.0, 5]]:
			knot(ex, w(i, q[0], q[1], FY), 0.80 + 0.05 * (int(q[2]) - 4), q[2], 0.9 * i + float(q[0]), "sq.i%d.%d" % [i, 7 if float(q[0]) > 0.0 else -7])
		knot(ex, w(i, [-2.6, 2.4, 11.6][i % 3], 28.7, FY), 0.78, 3 + i % 2, 1.7 * i, "sq.a%d.%d" % [i, [0, 0, 11][i % 3]])
	for i in 6:
		var xs: Array = [-7.9, -3.9, 3.9, 7.9] if i in [1, 3, 5] else ([-7.7, 7.7] if i == 4 else [-7.9, 7.9])      # (at 9.4 begins the seat round the tree)
		for x: float in xs:
			pair(ex, w(i, x, 19.7 + 0.5 * fposmod(x + i, 1.7), FY), wyaw(i, 0.8 * x + i), "sq.o%d.%d" % [i, (6 if x > 0.0 else -6)])
		for x: float in [-8.4, 3.2, 8.7]:
			pair(ex, w(i, x, 29.0, FY), wyaw(i, 1.1 * x + 2.0 * i), "sq.a%d.%d" % [i, 6 if x > 5.0 else (0 if x > 0.0 else -6)])
	# the shops: a keeper at the door of each of six, two of which sell what the sim counts
	var names := {"shop.provisions": [2, -5.6, "the provisioner"], "shop.lamps": [0, 5.6, "the lamp mender"], "shop.masks": [1, 11.2, "the mask maker"], "shop.brushes": [3, -5.6, "the brush seller"],
		"shop.cloth": [4, 11.2, "the robe house"], "shop.clocks": [5, 5.6, "the clock man"]}
	for sid: String in names:
		var q: Array = names[sid]
		var f: int = q[0]
		var x: float = q[1]
		var near := "sq.a%d.%d" % [f, 11 if x > 8.5 else (6 if x > 3.0 else (-6 if x > -8.5 else -11))]
		var p := place(sid, "shop", q[2], "well", near, {"posts": 1, "door3": w(f, x, 34.0, FY)})
		spot(p, w(f, x + 0.35, 34.15, FY), wyaw(f), near)
		for j in 3:
			spot(p, w(f, x - 1.5 + 1.1 * j, 32.7, FY), wyaw(f, PI), near)
		if sid == "shop.provisions":
			for j in 4:        # (the one shop there is a crowd at)
				spot(p, w(f, x - 2.0 + 1.25 * j, 31.7 - 0.2 * (j % 2), FY), wyaw(f, PI), near)
			holds(p, "generic_sack", 4, w(f, x - 1.85, 34.55, FY), wyaw(f))
			holds(p, "container_slatted_crate", 1, w(f, x + 1.85, 34.42, FY), wyaw(f))
			holds(p, "generic_storage_jar", 1, w(f, x + 1.02, 34.5, FY), wyaw(f))
	var tea := place("forum.tea", "tea", "the tea stand", "well", "sq.i4.0", {"posts": 1, "door3": w(4, 0.0, 19.4, FY)})
	spot(tea, w(4, 0.94, 20.3, FY), wyaw(4, 0.2), "sq.o4.0")      # (beside the brazier, not in it)
	for j in 5:
		spot(tea, w(4, -1.7 + 0.85 * j, 18.3 - 0.25 * (j % 2), FY), wyaw(4, PI), "sq.i4.0")
	holds(tea, "generic_storage_jar", 2, w(4, -0.85, 20.95, FY), wyaw(4))


func _farm() -> void:
	var rings := [6.6, 10.45, 14.15, 17.85, 21.9]
	for i in 6:
		for r in rings.size():
			node("fm.%d.%d" % [r, i], w(i, 0.0, rings[r], 75.0))
			node("fc.%d.%d" % [r, i], wc(i, rings[r] if r < 4 or i != 3 else 19.2, 75.0))      # (in that corner stands the lift)
			if r == 4 and i == 3:      # (round the ends of the two short beds)
				node("fk.3", w(3, 9.0, 21.9, 75.0))
				node("fk.4", w(4, -9.0, 21.9, 75.0))
				chain(["fm.4.3", "fk.3", "fc.4.3", "fk.4"])
			else:
				link("fm.%d.%d" % [r, i], "fc.%d.%d" % [r, i])
			if r > 0:
				link("fc.%d.%d" % [r - 1, i], "fc.%d.%d" % [r, i])
	for i in 6:
		for r in rings.size():
			link("fc.%d.%d" % [r, i] if r != 4 or i != 3 else "fk.4", "fm.%d.%d" % [r, (i + 1) % 6])
	for c: int in CORES:
		node("fm.core%d" % c, w(c, CORE_X, 22.2, 75.0))
		door("well", w(c, CORE_X, 23.95, 75.0), wyaw(c), 1.6, 3.0, "core.f")
		node("fm.corein%d" % c, w(c, CORE_X, 27.0, 75.0), "in")
		link("fm.core%d" % c, "fm.4.%d" % c)
		link("fm.core%d" % c, "fc.4.%d" % ((c + 5) % 6))
		chain(["fm.core%d" % c, "fm.corein%d" % c, "core.%d.75" % c])
	var p := place("farm", "farm", "the farms under the square", "well", "fm.2.1", {"posts": 6, "door3": w(1, -3.0, 21.9, 75.0)})
	for i in 6:
		for r: int in [1, 2, 3]:
			var ap: float = rings[r]
			for x: float in [-0.5, 0.5]:
				spot(p, w(i, x * (ap * 0.577 - 1.6) * 2.0 * 0.62, ap + (0.45 if x < 0.0 else -0.45), 75.0), wyaw(i, PI if x < 0.0 else 0.0), "fm.%d.%d" % [r, i])
	holds(p, "container_slatted_crate", 2, w(1, -5.0, 23.45, 75.0), wyaw(1))
	p["recipe"] = {"out": "greens", "rate": 0.72}
	var st := place("far.store", "store", "the far side's store", "well", "fm.4.0", {"posts": 2, "door3": w(0, -3.0, 22.6, 75.0)})
	holds(st, "generic_sack", 10, w(0, -2.0, 23.7, 75.0), wyaw(0))
	holds(st, "generic_storage_jar", 3, w(0, 3.4, 23.65, 75.0), wyaw(0))
	for j in 5:
		spot(st, w(0, -5.0 + 1.6 * j, 21.95, 75.0), wyaw(0, PI), "fm.4.0")
	var dk := place("far.dock", "dock", "the trunk's freight landing", "well", "fm.core0", {"door3": w(0, -9.6, 22.4, 75.0)})
	for j in 4:
		spot(dk, w(0, -8.9 + 1.0 * j, 22.35, 75.0), wyaw(0, PI), "fm.core0")
	holds(dk, "generic_sack", 8, w(0, -7.0, 23.7, 75.0), wyaw(0))
	holds(dk, "generic_storage_jar", 2, w(0, -5.3, 23.65, 75.0), wyaw(0))


func _roll() -> void:
	var Q := func(x: float, z: float) -> Vector3: return at("roll", Vector3(x, 0, z))
	node("ro.0", Q.call(0.0, -57.6))
	link("sq.a1.0", "ro.0")
	var last := {"w": "ro.0", "e": "ro.0"}
	for j in 6:
		for s: String in ["w", "e"]:
			var k := "ro.%s%d" % [s, j]
			node(k, Q.call(-2.2 if s == "w" else 2.2, -54.0 + 9.4 * j))
			link(last[s], k)
			last[s] = k
	node("ro.lobby", Q.call(0.0, -2.2))
	link(last["w"], "ro.lobby")
	link(last["e"], "ro.lobby")
	var kp := place("roll.book", "post", "the keeper of the Roll", "roll", "ro.w3", {"posts": 1})
	spot(kp, Q.call(-1.35, -20.2), yaw_of("roll", PI * 0.5), "ro.w3")
	spot(kp, Q.call(1.35, -20.2), yaw_of("roll", -PI * 0.5), "ro.e3")
	var rd := place("roll.names", "yard", "the walls of names", "roll", "ro.w1", {"acts": ["READ", "SOCIALIZE"]})
	for s: float in [-1.0, 1.0]:
		for j in 11:
			spot(rd, Q.call(s * 4.75, -52.0 + 4.5 * j + (1.7 if s > 0.0 else 0.0)), yaw_of("roll", s * PI * 0.5), "ro.%s%d" % ["w" if s < 0.0 else "e", clampi(int(roundf((2.0 + 4.5 * j) / 9.4)), 0, 5)])
	for i in 5:
		if i != 1:
			seat("sn_bench", Q.call(0.0, -10.0 - 10.0 * i), yaw_of("roll", PI * 0.5), Vector3(2.2, 0.5, 0.52), "roll.names", 0.5, "ro.e%d" % clampi(int(roundf((44.0 - 10.0 * i) / 9.4)), 0, 5))


func _refuge() -> void:
	var F := func(x: float, z: float, y := 0.0) -> Vector3: return at("refuge", Vector3(x, y, z))
	node("ref.0", F.call(0.0, -1.2))
	node("ref.1", F.call(0.0, -6.2))
	node("ref.2", F.call(0.0, -10.4))
	node("ref.w", F.call(-3.3, -16.8, -0.34))
	node("ref.e", F.call(3.3, -16.8, -0.34))
	link("g105.5.0", "ref.0")
	chain(["ref.0", "ref.1", "ref.2", "ref.w"])
	link("ref.2", "ref.e")
	link("ref.w", "ref.e")
	var p := place("refuge.table", "clinic", "the first theatre", "refuge", "ref.2", {"posts": 3})
	for q: Array in [[-1.5, -19.5, 1.9, "ref.w"], [1.55, -19.8, -1.8, "ref.e"], [-4.6, -19.8, 2.3, "ref.w"], [4.6, -17.6, -2.4, "ref.e"], [2.9, -10.6, 3.4, "ref.2"], [-3.4, -10.9, 2.7, "ref.2"]]:
		spot(p, F.call(q[0], q[1], 0.0 if float(q[1]) > -12.0 else (-0.14 if absf(float(q[0])) < 1.6 else -0.34)), yaw_of("refuge", q[2]), q[3])
	# those who watch: up a stair behind the walkway's last door, to the dark rooms behind the glass
	node("kin.door", w(5, 10.5, 28.8, 105.0), "in")
	link(_porch(105.0, 5, 10.5, "leaf"), "kin.door")
	node("kin.1", F.call(12.4, -6.0, 2.6), "in")
	node("kin.2", F.call(13.6, -12.0, 5.0), "in")
	chain(["kin.door", "kin.1", "kin.2"])
	var kin := place("refuge.kin", "watch", "the families' glass", "refuge", "kin.2", {"posts": 6, "acts": ["WORK", "PAIL"], "outdoor": true})
	var last := "kin.2"
	for a: float in [330.0, 30.0, 150.0]:
		var th := deg_to_rad(a)
		var t := (fr["refuge"] as Transform3D) * Transform3D(Basis(Vector3.UP, atan2(-cos(th), -sin(th))), Vector3(0, 0, -20.0)) * Transform3D(Basis.IDENTITY, Vector3(0, 0, -12.99))
		var k := "kin.r%d" % int(a)
		node(k, t * Vector3(0, 5.4, -2.6), "in")
		link(last, k)
		last = k
		var fy := yaw_of("refuge", atan2(-cos(th), -sin(th)))
		for x: float in [-1.9, -0.6, 0.7, 2.0]:
			spot(kin, t * Vector3(x, 5.4, -0.42), fy + 0.12 * x, k)


func _house() -> void:
	var H := func(x: float, z: float) -> Vector3: return at("house", Vector3(x, 0, z))
	node("ho.0", H.call(0.0, -1.6))
	link("g255.4.0", "ho.0")
	for s: float in [-1.0, 1.0]:
		var nm := "w" if s < 0.0 else "e"
		for q: Array in [[0, 7.4, -4.2], [1, 7.4, -11.0], [2, 7.4, -17.6], [3, 8.4, -21.2]]:
			node("ho.%s%d" % [nm, q[0]], H.call(s * float(q[1]), q[2]))
		node("ho.%sx" % nm, H.call(s * 3.1, -5.2))
		chain(["ho.0", "ho.%sx" % nm, "ho.%s0" % nm, "ho.%s1" % nm, "ho.%s2" % nm, "ho.%s3" % nm])
	link("ho.w3", "ho.e3")
	var p := place("house.solar", "house", "the solar of the house", "house", "ho.w1", {"posts": 4})
	for s: float in [-1.0, 1.0]:
		var nm := "w" if s < 0.0 else "e"
		spot(p, H.call(s * 9.6, -19.4), yaw_of("house", -s * PI * 0.5), "ho.%s2" % nm)
		spot(p, H.call(s * 6.4, -9.4), yaw_of("house", -s * PI * 0.4), "ho.%s1" % nm)
		spot(p, H.call(s * 5.2, -21.6), yaw_of("house", PI), "ho.%s3" % nm)
		spot(p, H.call(s * 8.8, -3.6), yaw_of("house", -s * 2.2), "ho.%s0" % nm)


func _top() -> void:
	# the gallery of the dead: its keeper's walk; the quiet's one door; the garden on the roof
	var last := "g285.3.0"
	node("ga.w", at("gallery", Vector3(-4.2, 0, -39.4)))      # (one goes round the figure at the crossing, by either side)
	node("ga.e", at("gallery", Vector3(4.2, 0, -39.4)))
	for j in 6:
		node("ga.%d" % j, at("gallery", Vector3(0, 0, -1.8 - 15.0 * j)))
		if j == 3:
			chain(["ga.2", "ga.w", "ga.3"])
			chain(["ga.2", "ga.e", "ga.3"])
		else:
			link(last, "ga.%d" % j)
		last = "ga.%d" % j
	var g := place("gallery.lamps", "round", "the lamp keeper of the gallery", "gallery", "ga.1", {"posts": 1})
	for j in 5:
		if j == 2:
			spot(g, at("gallery", Vector3(4.9, 0, -39.4)), yaw_of("gallery", -PI * 0.5), "ga.e")
			continue
		spot(g, at("gallery", Vector3(2.7 if j % 2 == 0 else -2.7, 0, -9.0 - 15.0 * j)), yaw_of("gallery", PI * 0.5 if j % 2 == 0 else -PI * 0.5), "ga.%d" % j)
	var q := place("quiet.door", "post", "the door that opens inward", "well", "g315.3.-8", {"posts": 1})
	spot(q, w(3, -9.2, 25.3, 315.0), wyaw(3, 0.3), "g315.3.-8")
	spot(q, w(3, -5.6, 24.9, 315.0), wyaw(3), "g315.3.-4")
	for i in 6:
		node("rf.%d" % i, w(i, 0.0, 41.0, 345.0))
		node("rfc.%d" % i, wc(i, 41.0, 345.0))
	for i in 6:
		link("rf.%d" % i, "rfc.%d" % i)
		link("rfc.%d" % i, "rf.%d" % ((i + 1) % 6))
	for c: int in CORES:
		node("rfk.%d" % c, w(c, CORE_X, 41.0, 345.0))
		link("core.%d.345" % c, "rfk.%d" % c)
		link("rfk.%d" % c, "rf.%d" % c)
		link("rfk.%d" % c, "rfc.%d" % ((c + 5) % 6))
		door("roof", w(c, CORE_X, 39.33, 345.0), wyaw(c, PI), 1.7, 2.9, "core")
	var r := place("roof.garden", "garden", "the lantern garden", "roof", "rf.2", {"posts": 4, "acts": ["SIT", "WORK", "PAIL"]})
	for i in 6:
		if i != Plan.TEA_F:
			spot(r, w(i, 6.0, 36.4 if i != 4 else 39.9, 345.0), wyaw(i), "rf.%d" % i)      # (on the prow's side the water is there)
		spot(r, w(i, -4.2, 44.1, 345.0), wyaw(i, PI), "rf.%d" % i)      # before a bed of the tea
	# their room in the tea: in by the path, round the table on either hand, five cushions
	var T := Plan.TEA
	for t: Array in [["rt.a", T.x, 40.6], ["rt.b", T.x, 35.3], ["rt.w", T.x - 1.85, T.y], ["rt.e", T.x + 1.85, T.y]]:
		node(t[0], w(Plan.TEA_F, t[1], t[2], 345.0))
	chain(["rf.%d" % Plan.TEA_F, "rt.a", "rt.b", "rt.w"])
	link("rt.b", "rt.e")
	link("rt.a", "rfc.%d" % Plan.TEA_F)
	r["spread"] = [w(Plan.TEA_F, T.x, T.y, 345.0)]
	for a: float in Plan.TEA_SEATS:
		var v := Vector2(sin(deg_to_rad(a)), cos(deg_to_rad(a)))
		var p := w(Plan.TEA_F, T.x + v.x * Plan.TEA_R, T.y + v.y * Plan.TEA_R, 345.09)
		var to := w(Plan.TEA_F, T.x, T.y, 345.09) - p
		seat("sn_cushion_seat", p, atan2(to.x, to.z), Vector3(0.8, 0.06, 0.6), "roof.garden", 0.06, "rt.e" if a < 180.0 else "rt.w")
	# the glass: whoever keeps it stands before one of six of the front row, and looks for what the wind has left on it
	var ch := place("roof.choir", "garden", "the choir of mirrors", "roof", "rfc.0", {"posts": 1})
	for j in 6:
		var a := deg_to_rad(22.5 + 15.0 * j)
		var o := Vector3(cos(a), 0.0, sin(a))
		node("rm.%d" % j, at("roof", o * 50.6))
		spot(ch, at("roof", o * 50.6), yaw_of("roof", atan2(o.x, o.z)), "rm.%d" % j)
	node("rm.m", at("roof", Vector3(cos(PI / 3.0), 0.0, sin(PI / 3.0)) * 50.2))      # (in by the gap the hedges leave at the corner)
	node("rm.s", at("roof", Vector3(cos(deg_to_rad(75.0)), 0.0, sin(deg_to_rad(75.0))) * 51.5))      # (behind the steps, where they stand between two mirrors)
	chain(["rm.0", "rm.1", "rm.2", "rm.m", "rm.3", "rm.s", "rm.4", "rm.5"])
	link("rm.m", "rfc.0")
	# the last parapet: whoever has an hour comes up to look out, or to sit in the sun, or to hold his hands over the brazier
	var pr := place("roof.prow", "yard", "the last parapet", "roof", "rf.4", {"acts": ["SOCIALIZE", "READ", "SIT", "WORK"], "posts": 0})
	for s: String in ["w", "e"]:
		var m := -1.0 if s == "w" else 1.0
		var last2 := "rf.4"
		for j in 3:
			node("rp.%s%d" % [s, j], at("roof", Vector3(m * [5.6, 12.4, 18.8][j], 0, -45.1)))
			link(last2, "rp.%s%d" % [s, j])
			last2 = "rp.%s%d" % [s, j]
		for j in 2:
			seat("sn_bench", at("roof", Vector3(m * [9.0, 21.0][j], 0, -46.8)), yaw_of("roof", PI), Vector3(3.0, 0.5, 0.52), "roof.prow", 0.5, "rp.%s%d" % [s, j * 2])
		for x: float in [4.1, 7.3]:
			spot(pr, at("roof", Vector3(m * x, 0, -49.72)), yaw_of("roof", PI + m * 0.10), "rp.%s0" % s)
	for by: Array in [[-1.10, -0.10, 1], [1.10, -0.10, 2], [-0.70, 0.85, 1], [0.70, 0.85, 2]]:      # round the brazier, each from the side he comes from
		spot(pr, at("roof", Vector3(15.0 + float(by[0]), 0, -47.2 + float(by[1]))), yaw_of("roof", atan2(-float(by[0]), -float(by[1]))), "rp.e%d" % by[2])
	pair(pr, at("roof", Vector3(-12.6, 0, -44.0)), yaw_of("roof", 1.2), "rp.w1")
	pair(pr, at("roof", Vector3(9.4, 0, -44.0)), yaw_of("roof", 1.9), "rp.e0")
	spot(pr, at("roof", Vector3(-15.4, 0, -45.7)), yaw_of("roof", PI - 0.1), "rp.w1")      # (at the table)


## the wards behind the public floors (eight beds each, in two rows), and the houses of those who live where they serve
func _wards() -> void:
	var n := 0
	for l in PUBLIC.size():
		var y: float = PUBLIC[l]
		for m in 7:
			var f := (m + l * 2) % 6
			var x := [-6.0, -2.0, 2.0, 6.0, 10.0, -8.0 if f in CORES else -10.0][(m * 5 + l * 3) % 6] as float
			var b: Array = []
			for j in 8:
				b.append(w(f, x + (-1.05 if j % 2 == 0 else 1.05), 30.2 + 2.3 * int(j / 2.0), y))
			home("home.w%d" % n, "ward %d on the %d m floor" % [m + 1, int(y)], "far", _porch(y, f, x), w(f, x, 28.7, y), b, "well")
			n += 1
	var own := func(hid: String, nm: String, from: String, f: int, x: float, y: float, k: int) -> void:
		var b: Array = []
		for j in k:
			b.append(w(f, x + (-1.05 if j % 2 == 0 else 1.05), 30.2 + 2.3 * int(j / 2.0), y))
		home(hid, nm, "far", from if from != "" else _porch(y, f, x, "leaf"), w(f, x, 28.9, y), b, "well")
	own.call("home.stewards1", "the stewards' rooms", "", 2, 5.4, 255.0, 4)
	own.call("home.stewards2", "the stewards' rooms", "", 2, 10.5, 255.0, 4)
	own.call("home.surgeons1", "the surgeons' rooms", "", 0, 5.4, 105.0, 4)
	own.call("home.surgeons2", "the surgeons' rooms", "", 0, 10.5, 105.0, 4)
	own.call("home.kin", "the families' rooms", "", 4, 10.5, 105.0, 4)
	own.call("home.gardeners", "the gardeners' room", "fm.corein2", 2, -6.5, 75.0, 8)
	own.call("home.quiet", "the keepers' room", "", 2, 5.4, 315.0, 4)
	own.call("home.lantern", "the lanterners' room", "", 2, 10.5, 315.0, 6)
