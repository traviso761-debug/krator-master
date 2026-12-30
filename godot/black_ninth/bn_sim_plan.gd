extends "res://sanctum/sn_sim_plan.gd"
## WHERE THE PEOPLE OF THE BLACK NINTH LIVE, WORK AND WALK (PLAN.md, sections 6 and 7): the walk graph from the far flank of the hill to the pallet in the ninth
## storey, the places with their standing, sitting, kneeling and lying spots, the beds, the beasts' stands and what holds what, as plain data in the frames of
## bn_plan.gd. No node is touched and nothing is drawn: the sim (bn_sim_layer.gd) runs and is audited headless on this alone.
##
## THE HOUSE'S OWN WAY. Nobody who lives here is ever met on the guests' stairs. From the kora or the cistern one goes into the hollow pillar, up its spiral, and
## from its head into the walls: a lane and a stair to each storey, and in each a panel to the room (bn_wallway.gd).
##
## A NODE tagged "in" is out of sight (the road beyond the last rise, a counting stall behind its curtain): a stretch between two of them is not drawn. `narrow` says
## where nobody walks beside anybody. A SPOT has a name (`S`), and with it what is done there, how one holds oneself, and how high what one sits on is.
## Every name and number here is *proposed*, not canon.

const BnPlan := preload("res://black_ninth/bn_plan.gd")
const Wallway := preload("res://black_ninth/bn_wallway.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const Course := preload("res://black_ninth/bn_z_course.gd")
const Dojo := preload("res://black_ninth/bn_z_dojo.gd")
const Under := preload("res://black_ninth/bn_z_under.gd")
const Quarters := preload("res://black_ninth/bn_z_quarters.gd")
const UnderRooms := preload("res://black_ninth/bn_under_rooms.gd")
const Deep := preload("res://black_ninth/bn_z_deep.gd")
const S2 := preload("res://black_ninth/bn_z_s2.gd")
const S3 := preload("res://black_ninth/bn_z_s3.gd")
const S4 := preload("res://black_ninth/bn_z_s4.gd")
const S5 := preload("res://black_ninth/bn_z_s5.gd")
const S6 := preload("res://black_ninth/bn_z_s6.gd")

## what a cubic metre of it weighs (kg). The zones' own stores say the same
const DENSITY := {"barley": 620.0, "butter": 910.0, "tea": 800.0, "salt": 1150.0, "water": 1000.0, "dung": 330.0, "iron": 7600.0, "ironwork": 2400.0, "cloth": 260.0, "gunlocks": 540.0, "powder": 920.0,
	"tallow": 890.0, "charcoal": 250.0, "gold": 9000.0, "wares": 300.0}
## a piece that anything may be put in: what it carries (kg, m3)
const PACK := [45.0, 0.095]             # a hide pack, two and a top one to a beast
const CHEST_ := [90.0, 0.18]            # a chest with a lid, .95 x .52 x .48 (drawn by bn_stores.gd, as all of these are, unless a zone has its own)
const KIST := [30.0, 0.055]             # a small one, .62 x .40 x .36
const JAR := [38.0, 0.05]               # a jar a man can just carry, half a metre high
const POT := [12.0, 0.02]               # and one that stands on a shelf
const GAL := 6.9                        # the vats' gallery, and the Comb's floor beyond it
const COMB := 7.3
const LOFT := 4.0
const SHELF := [0.22, 1.02, 1.82]       # the loft's three boards
const CELLS := [-4, -3, -2, -1, 1, 2, 3, 4]      # the ronin's eight
const STALLS_AT := [[-8.6, 19.4, 90.0], [-8.6, 23.4, 90.0], [-15.6, 31.0, 180.0], [-20.8, 31.0, 180.0], [8.6, 19.4, -90.0], [8.6, 23.4, -90.0], [8.6, 26.9, -90.0], [15.4, 31.2, 180.0], [-9.2, 7.4, 0.0]]
const SMUG_AT := [[8.6, 4.4, 38.0], [10.7, 4.0, 24.0], [12.7, 4.6, 30.0], [21.6, 4.9, -62.0]]

var S := {}                              # a spot by its name -> [place, its number]
var narrow := {}                         # node -> how much of the usual step aside there is room for
var zone_of := {}                        # node -> its zone
var posts := []                          # where a beast stands: {id, kind, tack, zone, at, yaw, use}
var _zn := {}                            # zone -> its nodes
var _lane := {}                          # the nodes inside the walls: never the nearest one to anything in a room


static func make() -> RefCounted:
	var s: RefCounted = (load("res://black_ninth/bn_sim_plan.gd") as Script).new()
	s.call("_make")
	return s


func _make() -> void:
	fr = BnPlan.frames()
	walk = KTownWalk.new(8.0, true)
	_road()
	_courts()
	_quarters()
	_dojo()
	_under()
	_temple()
	_walls()
	_storeys()
	_away()


# ------------------------------------------------------------------ the words of this file
static func V3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


## a node in a zone's own axes
func nd(zone: String, key: String, x: float, y: float, z: float, tag := "", tight := 1.0) -> int:
	var n := node(key, at(zone, Vector3(x, y, z)), tag)
	zone_of[n] = zone
	(_zn.get_or_add(zone, []) as Array).append(n)
	if tight < 1.0:
		narrow[n] = tight
	return n


## a way through a zone: [[key, x, z (, y)]...], one after the other
func way(zone: String, y: float, pts: Array, tight := 1.0, join := true) -> void:
	var was := ""
	for q: Array in pts:
		nd(zone, q[0], q[1], q[3] if q.size() > 3 else y, q[2], "", tight)
		if was != "" and join:
			link(was, q[0])
		was = q[0]


## a place of this house
func room(pid: String, name: String, zone: String, at_node: Variant, o := {}) -> Dictionary:
	var p := place(pid, str(o.get("kind", "room")), name, zone, at_node, o)
	p["site"] = "black_ninth"
	p["whats"] = []
	p["boxes"] = []
	return p


## a named spot of a place, in the zone's axes. yaw: the sim's (0 looks to +z). what: what is done there. o: pose ("stand", "sit", "kneel", "lie"), h (how high the seat is
## or the mat), node, who, path (the zone's axes: he goes up and down it), from: where he stands before it, when what he sits, kneels or lies on is in his way (the
## spot is then that place, with a floor under it, and `at` in its record is where he ends up)
func spt(pid: String, name: String, q: Vector3, yaw: float, what: String, o := {}) -> int:
	var p: Dictionary = places[pid]
	var w := at(str(p["zone"]), o["path"][0] if o.has("path") else o.get("from", q))
	var n: int = id(str(o["node"])) if o.has("node") else _near(str(p["zone"]), w)
	assert(n >= 0, "a spot with no node: " + name)
	assert(not S.has(name), "a spot twice: " + name)
	var i := spot(p, w, yaw_of(str(p["zone"]), yaw), n)
	var e := {"name": name, "do": what, "pose": o.get("pose", "stand"), "h": float(o.get("h", 0.0)), "who": o.get("who", "")}
	if o.has("from"):
		e["at"] = at(str(p["zone"]), q)
	if o.has("path"):
		var P := PackedVector3Array()
		for v: Vector3 in o["path"]:
			P.append(at(str(p["zone"]), v))
		e["path"] = P
		e["loop"] = bool(o.get("loop", false))
		e["rounds"] = int(o.get("rounds", 0))
	(p["whats"] as Array).append(e)
	S[name] = [pid, i]
	return i


func _near(zone: String, w: Vector3) -> int:
	var P: PackedVector3Array = walk.get("pos")
	var best := -1
	var bd := INF
	for n: int in _zn.get(zone, []):
		if _lane.has(n):
			continue
		var d := absf(P[n].y - w.y) * 3.0 + Vector2(P[n].x - w.x, P[n].z - w.z).length()
		if d < bd:
			bd = d
			best = n
	return best


## a bed. head: which way the sleeper's head lies from his feet (the sim's yaw); drawn: who draws the one in it ("us", "zone" the zone does, "none": nobody can see in)
func bed(pid: String, bid: String, q: Vector3, head: float, drawn := "us", at_node: Variant = null) -> void:
	var p: Dictionary = places[pid]
	var w := at(str(p["zone"]), q)
	beds.append({"id": bid, "home": pid, "at": w, "head": yaw_of(str(p["zone"]), head), "drawn": drawn, "node": _near(str(p["zone"]), w) if at_node == null else (at_node if at_node is int else id(str(at_node)))})
	if not homes.has(pid):
		homes.append(pid)


## what a place keeps its goods in: n pieces of a kind, each so many kg and m3, for one good ("" for anything)
func box(pid: String, prop: String, n: int, kg: float, m3: float, good := "") -> void:
	var p: Dictionary = places[pid]
	(p["boxes"] as Array).append({"prop": prop, "n": n, "kg": kg, "m3": m3, "good": good})
	p["cap_kg"] = float(p["cap_kg"]) + kg * n
	p["cap_m3"] = float(p["cap_m3"]) + m3 * n


## a zone's own mark (marks()): degrees, 0 looks to -z
static func myaw(d: Variant) -> float:
	return deg_to_rad(float(d)) + PI


static func pose_of(m: Dictionary) -> Dictionary:
	if not m.has("sit"):
		return {"pose": "lie", "h": 0.0} if str(m.get("do", "")) in ["lie", "sleep"] else {"pose": "stand", "h": 0.0}
	return {"pose": "sit" if float(m["sit"]) > 0.2 else "kneel", "h": float(m["sit"])}


# ------------------------------------------------------------------ the road, the stair of the eight, the gate
func _road() -> void:
	var was := ""
	for q: Array in [["rd.gone", 125.0, 345.0, "in"], ["rd.far", 110.0, 338.0, "in"], ["rd.7", 95.0, 330.0, ""], ["rd.6", 78.0, 316.0, ""], ["rd.5", 60.0, 300.0, ""], ["rd.4", 49.6, 285.0, ""], ["rd.3", 48.6, 274.0, ""]]:
		nd_w("gorge", q[0], V3(q[1], Land.ground(q[1], q[2], true), q[2]), q[3])
		if was != "":
			link(was, q[0])
		was = q[0]
	for z: float in [266.0, 262.0, 256.0, 250.0, 244.0, 238.0, 232.0, 226.0, 220.0]:
		var x := Land.stair_x(z) if z > 221.0 else 0.75      # (round the cairn at the foot of the stair, on the hand that one goes by here)
		var y := Land.stair_y(z) if z < 263.0 else Land.ground(x, z, true)
		nd_w("gorge", "rd.%d" % int(z), V3(x, y, z))
		link(was, "rd.%d" % int(z), "road" if z > 255.0 else "walk")      # (a visitor is kept from going back by a border nobody sees; the house's own go on)
		was = "rd.%d" % int(z)
	for j in 9:
		var zf := 215.8 - 8.5 * j
		var zh := zf - 5.4
		nd_w("gorge", "gs.f%d" % j, V3(Land.stair_x(zf), -34.0 + 15.0 * Land.RISE * j, zf))
		nd_w("gorge", "gs.h%d" % j, V3(Land.stair_x(zh), -34.0 + 15.0 * Land.RISE * (j + 1), zh))
		link(was, "gs.f%d" % j)
		link("gs.f%d" % j, "gs.h%d" % j, "stair")
		was = "gs.h%d" % j
	nd_w("gorge", "fo.s", V3(0.0, -12.0, 139.0))
	nd_w("gorge", "fo.m", V3(0.0, -12.0, 134.0))
	nd_w("gorge", "gt.out", V3(0.0, -12.0, 131.0))
	nd("court", "gt.s", 0.0, 0.0, 44.6)
	nd("court", "gt.m", 0.0, 0.0, 40.0)
	nd("court", "gt.n", 0.0, 0.0, 35.4)
	nd("court", "lo.g", 1.35, 0.0, 33.0)      # (round the lantern that stands inside the gate)
	chain([was, "fo.s", "fo.m", "gt.out", "gt.s", "gt.m", "gt.n", "lo.g"])
	nd("court", "gt.t", 2.6, 0.0, 40.1, "", 0.2)      # (the counting room: through its doorway, and along behind the window)
	nd("court", "gt.u", 5.4, 0.0, 40.1, "", 0.2)
	chain(["gt.m", "gt.t", "gt.u"])
	# the bar: two who count, and the six of the toll
	room("road.bar", "the bar on the road", "gorge", "rd.256")
	var bx := Land.stair_x(258.0)
	var dirx := Land.stair_x(259.0) - Land.stair_x(257.0)
	var out := atan2(dirx, 2.0)      # (along the road, away from the house)
	var side := V3(cos(out), 0, -sin(out))
	for j in 8:
		var s := -1.0 if j % 2 == 0 else 1.0
		var c: Vector3 = V3(bx, 0, 258.0) + side * s * (2.55 + 0.5 * float(j / 2 % 2)) + V3(sin(out), 0, cos(out)) * [0.9, -1.0, -3.4, -5.6][j / 2]
		c.y = Land.stair_y(c.z)
		spw("road.bar", "bar%d" % j, c, out + s * (0.9 if j < 4 else -1.35), "guard" if j < 4 else ["idle", "count", "idle", "lean"][j - 4], "rd.256")
	for j in 2:      # (the two mules of the toll, off the road and out of the wind)
		var m := V3(Land.stair_x(249.0), 0, 249.0) + side * (3.3 if j else -3.3) + V3(sin(out), 0, cos(out)) * (0.5 - 1.4 * j)
		m.y = Land.stair_y(m.z)
		posts.append({"id": "bar%d" % j, "kind": "mule", "at": m, "yaw": out, "zone": "gorge"})
	# the pilgrims' places on the landings: each stops where the one before has stopped, and looks at whichever of the eight it is
	room("gor.stair", "the stair of the eight", "gorge", "gs.h4")
	for j in range(0, 8):
		var z := 215.8 - 8.5 * j - 5.4 - 1.55
		var y := -34.0 + 15.0 * Land.RISE * (j + 1)
		spw("gor.stair", "land%d" % j, V3(Land.stair_x(z) + 1.7, y, z + 0.35), -PI * 0.5, "pray" if j % 3 != 1 else "rest", "gs.h%d" % j, {} if j % 3 != 1 else {"pose": "kneel"})
	room("gor.fore", "the ninth niche", "gorge", "fo.m")
	spw("gor.fore", "fore.sweep", V3(-6.4, -12.0, 131.6), 0.3, "sweep", "fo.m", {"path": [V3(-6.6, 0, 1.7), V3(4.2, 0, 2.4), V3(7.6, 0, 6.6), V3(-2.4, 0, 6.4)]})
	spw("gor.fore", "fore.w", V3(-3.2, -12.0, 131.3), 0.0, "guard", "gt.out")
	spw("gor.fore", "fore.e", V3(3.2, -12.0, 131.3), 0.0, "guard", "gt.out")
	for j in 4:
		spw("gor.fore", "fore.p%d" % j, V3(-8.0 + 1.3 * j, -12.0, 132.3 + 0.2 * (j % 2)), PI if j < 3 else -2.4, "pray", "fo.m", {"pose": "kneel"} if j < 2 else {})
	room("gate", "the Gate of Left Hands", "court", "gt.m")
	spt("gate", "clerk", V3(4.78, 0, 42.5), -PI * 0.5, "write", {"pose": "sit", "h": 0.72, "node": "gt.u"})
	bed("gate", "gate.bed", V3(9.75, 0.34, 42.4), 0.0, "us", "gt.u")
	for j in 2:      # where two stand who have to say goodbye: before the parapet, and what they look at is the road
		spt("gor.fore", "gate.%s" % "ab"[j], V3(3.9 + 0.85 * j, 0, 7.2 + 0.25 * j), 0.0, "part", {"node": "fo.m"})
	spt("gate", "gate.in", V3(2.05, 0, 36.4), -PI * 0.5, "guard", {"node": "gt.n"})
	spt("gate", "wheel.oil", V3(-5.2, 0, 42.3), -2.2, "work", {"node": "gt.m"})
	for j in 4:
		spt("gate", "wheel%d" % j, V3(-4.35 - 0.2 * j, 0, 38.2 + 1.15 * j), -PI * 0.5, "wheel", {"node": "gt.m"})


## a node, and a spot, that are given where they are in the world
func nd_w(zone: String, key: String, w: Vector3, tag := "") -> int:
	var n := node(key, w, tag)
	zone_of[n] = zone
	(_zn.get_or_add(zone, []) as Array).append(n)
	return n


func spw(pid: String, name: String, w: Vector3, yaw: float, what: String, n: String, o := {}) -> void:
	spt(pid, name, (fr[places[pid]["zone"]] as Transform3D).affine_inverse() * w, yaw, what, o.merged({"node": n}))


# ------------------------------------------------------------------ the two courts, the ronin, the mules and the loft
func _courts() -> void:
	way("court", 0.0, [["lo.s", 0.9, 30.0], ["lo.j", 1.9, 24.2], ["lo.c", 0.0, 19.8], ["lo.m", 0.0, 16.0], ["st.f", 0.0, 13.3]])
	link("lo.g", "lo.s")
	nd("court", "st.h", 0.0, 7.0, 0.5)
	nd("court", "st.a", 0.0, 3.5, 8.00)      # (a landing half way)
	nd("court", "st.b", 0.0, 3.5, 5.80)
	link("st.f", "st.a", "stair")
	link("st.a", "st.b")
	link("st.b", "st.h", "stair")
	way("court", 0.0, [["lo.w1", -14.6, 16.2], ["lo.w2", -24.0, 16.0], ["lo.w3", -36.9, 17.0], ["lo.wx", -38.85, 17.0], ["ro.d", -41.2, 17.0], ["ro.i", -44.0, 17.0], ["ro.c", -47.4, 17.0]])
	way("court", 0.0, [["lo.e1", 12.0, 16.0], ["lo.e2", 25.0, 15.4], ["lo.e3", 37.6, 16.6], ["mu.d", 41.2, 17.0], ["mu.i", 44.4, 17.0], ["mu.c", 47.0, 17.0]])
	way("court", 0.0, [["lo.n1", -17.0, 3.7], ["lo.nw", -24.6, 5.6]])
	way("court", 0.0, [["lo.ne", 17.0, 3.7], ["lo.ne2", 30.2, 5.6], ["lo.ne3", 30.6, 11.4]])
	way("court", 0.0, [["lo.sw", -24.0, 27.6]], 1.0)
	way("court", 0.0, [["lo.se", 24.0, 26.0]], 1.0)
	way("court", 0.0, [["lo.swc", -33.4, 26.6], ["lo.see", 33.0, 25.0]], 1.0, false)
	way("court", 0.0, [["lo.wy", -35.6, 18.6], ["lo.wz", -35.6, 24.3]], 0.6)
	way("court", 0.0, [["lo.h1", 16.4, 9.8], ["lo.h2", 20.2, 13.7]], 1.0, false)
	for q: Array in [["lo.sw", "lo.swc"], ["lo.w3", "lo.wy"], ["lo.wz", "lo.swc"], ["lo.se", "lo.see"], ["lo.e3", "lo.see"], ["lo.e1", "lo.h1"], ["lo.ne", "lo.h1"], ["lo.h1", "lo.h2"], ["lo.h2", "lo.e1"], ["lo.h2", "lo.e2"]]:
		link(q[0], q[1])
	# before the noses of the six that are led to the muster (one comes in to each from the front, along his flank); and behind the smugglers' four, whose tails are to the yard
	for j in 6:
		nd("court", "lo.p%d" % j, -35.5 + 3.3 * j, 0.0, 26.5, "", 0.4)
	for q: Array in [["lo.swc", "lo.p0"], ["lo.swc", "lo.p1"], ["lo.p1", "lo.p2"], ["lo.p2", "lo.p3"], ["lo.p3", "lo.sw"], ["lo.sw", "lo.p4"], ["lo.p4", "lo.p5"]]:
		link(q[0], q[1])
	way("court", 0.0, [["lo.u1", 12.8, 8.2], ["lo.u0", 8.4, 7.3]], 0.4)
	link("lo.u1", "lo.h1")
	way("court", 0.0, [["lo.sm", -12.4, 26.4], ["lo.sn", 11.8, 28.6]], 1.0, false)
	for q: Array in [["lo.m", "lo.w1"], ["lo.m", "lo.e1"], ["lo.w1", "lo.n1"], ["lo.nw", "lo.w2"], ["lo.e1", "lo.ne"], ["lo.ne3", "lo.e2"], ["lo.w2", "lo.sw"], ["lo.e2", "lo.se"], ["lo.sw", "lo.sm"], ["lo.se", "lo.sn"], ["lo.s", "lo.sn"], ["lo.w1", "lo.sm"], ["lo.e1", "lo.sn"]]:
		link(q[0], q[1])
	# at the tails of the beasts that are unloaded, two rows of nine (`home`, below): between every two of them somebody comes in, and there is a side for him
	for r in 2:
		way("court", 0.0, range(8).map(func(j: int) -> Array: return ["ho.%d" % (j + 8 * r), 14.25 + 2.5 * j, [24.4, 20.55][r]]), 0.2)
	way("court", 0.0, [["ho.w", 11.6, 20.9], ["ho.e", 34.6, 20.7]], 0.4, false)
	for q: Array in [["lo.sn", "ho.0"], ["lo.se", "ho.4"], ["ho.7", "lo.see"], ["lo.e1", "ho.w"], ["ho.w", "ho.8"], ["ho.15", "ho.e"], ["ho.e", "lo.e3"]]:
		link(q[0], q[1])
	# up the hall of the ronin, behind the partition
	way("court", 0.0, [["ro.n1", -47.4, 12.4], ["ro.n2", -47.4, 8.0], ["ro.n3", -47.4, 4.4]], 0.5)
	way("court", 0.0, [["ro.s1", -47.4, 21.2], ["ro.s2", -48.9, 24.4], ["ro.s3", -48.9, 27.6], ["ro.s4", -49.25, 28.7], ["ro.s5", -48.6, 31.4]], 0.5)
	way("court", 0.0, [["ro.t1", -49.7, 20.9], ["ro.t", -51.3, 19.9]], 0.3)      # (round the end of the long table)
	link("ro.s1", "ro.t1")
	way("court", 0.0, [["ro.v0", -51.3, 18.3], ["ro.v1", -51.3, 17.0], ["ro.v2", -51.3, 15.7], ["ro.tn", -51.3, 12.6]], 0.0)
	link("ro.t", "ro.v0")
	link("ro.c", "ro.n1")
	link("ro.tn", "ro.n1")
	link("ro.c", "ro.s1")
	# the mules' way, the stair, the shelves
	way("court", 0.0, [["mu.n", 47.2, 9.0], ["mu.nn", 47.0, 4.7]], 0.7)
	way("court", 0.0, [["mu.sm", 47.0, 21.3], ["mu.s", 47.0, 25.6]], 0.7)
	way("court", 0.0, [["mu.f", 47.7, 14.5], ["lf.f", 51.3, 14.4]], 0.0)
	way("court", LOFT, [["lf.h", 51.3, 7.95], ["lf.a", 49.8, 7.3], ["lf.b", 48.8, 10.4], ["lf.c", 48.8, 14.2], ["lf.d", 48.8, 18.6], ["lf.e", 48.8, 23.0], ["lf.g", 48.8, 27.4], ["lf.i", 48.8, 30.8]], 0.25)
	link("lf.f", "lf.h", "stair")
	for q: Array in [["mu.c", "mu.n"], ["mu.c", "mu.sm"], ["mu.c", "mu.f"]]:
		link(q[0], q[1])
	# the upper court: round the wheel that lies in it, never over
	way("court", 7.0, [["up.c", 0.0, -7.4], ["up.e1", 6.2, -13.8], ["up.e2", 6.6, -20.6], ["up.n", 2.4, -26.2], ["up.nn", 0.0, -31.0], ["te.f", 0.0, -35.85]])
	link("st.h", "up.c")
	way("court", 7.0, [["up.w0", -8.0, -6.4], ["up.w1", -21.0, -6.8], ["up.cd", -26.2, -13.0]])
	way("court", 7.0, [["up.nw", -13.0, -30.4], ["up.lb", -26.2, -31.0]])
	way("court", 7.0, [["up.d0", 12.0, -6.2], ["up.dd", 26.0, -6.2]])
	way("court", 7.0, [["up.wm", -9.6, -18.0], ["up.la", -14.6, -20.8]])
	way("court", 7.0, [["up.wa", -6.8, -12.4], ["up.wc", -6.8, -23.2]], 0.6, false)
	way("court", 7.0, [["up.f1", 11.0, -29.0], ["up.f2", 16.8, -29.0], ["up.f3", 20.6, -18.9]], 0.6)
	for q: Array in [["up.w0", "up.wa"], ["up.c", "up.wa"], ["up.wa", "up.wm"], ["up.wm", "up.wc"], ["up.wc", "up.n"], ["up.wc", "up.nw"], ["up.nn", "up.f1"], ["up.f3", "up.e2"], ["up.f3", "up.e1"]]:
		link(q[0], q[1])
	for q: Array in [["up.c", "up.w0"], ["up.c", "up.d0"], ["up.nn", "up.nw"], ["up.w0", "up.wm"], ["up.wm", "up.nw"], ["up.la", "up.cd"], ["up.cd", "up.lb"], ["up.la", "up.nw"]]:
		link(q[0], q[1])
	# ---- places
	room("low", "the lower court", "court", "lo.m")
	for j in 16:      # the drill: two ranks before the doors of the forge
		spt("low", "drill%d" % j, V3(-13.4 - 2.35 * (j % 8) - (1.1 if j > 7 else 0.0), 0, 7.2 if j < 8 else 12.9), PI if j < 8 else PI, "drill", {"node": ("lo.n1" if j < 8 else "lo.w1") if j % 8 < 3 else ("lo.nw" if j < 8 else "lo.w2")})
	spt("low", "drill.m", V3(-21.0, 0, 4.4), 0.0, "teach", {"node": "lo.nw"})
	spt("low", "sweep.a", V3(-12.0, 0, 19.8), 0.4, "sweep", {"node": "lo.w1", "path": [V3(-12.0, 0, 19.8), V3(-24.2, 0, 19.8), V3(-24.2, 0, 26.6), V3(-13.0, 0, 27.2)]})
	spt("low", "sweep.b", V3(14.0, 0, 21.0), 0.4, "sweep", {"node": "lo.e1", "path": [V3(14.0, 0, 21.0), V3(33.0, 0, 20.4), V3(33.0, 0, 27.6), V3(15.0, 0, 26.4)]})
	spt("low", "st.w", V3(-4.9, 0, 15.2), 0.0, "guard", {"node": "lo.m"})
	spt("low", "st.e", V3(4.9, 0, 15.2), 0.0, "guard", {"node": "lo.m"})
	for j in 3:      # dice, on the bench by the ronin's door
		spt("low", "dice%d" % j, V3(-39.40 if j < 2 else -38.75, 0, [23.75, 25.05, 24.5][j]), PI * 0.5 if j < 2 else -PI * 0.5, "dice", {"pose": "sit", "h": 0.46 if j < 2 else 0.26, "node": "lo.wz"}.merged({"from": V3(-38.92, 0, [23.70, 25.15][j])} if j < 2 else {}))
	for j in 3:      # and those who tell them how
		spt("low", "dice%d" % (j + 3), V3(-37.9, 0, 22.95 + 0.8 * j), -PI * 0.5 - 0.35 * (j - 1), "talk", {"node": "lo.wz"})
	for j in 4:      # on Manḍē the undyed throw a felt boot at a lantern
		spt("low", "play%d" % j, V3(5.6 + 0.9 * j, 0, 13.6 + 0.5 * (j % 2)), PI, "throw", {"node": "lo.e1"})
	spt("low", "juniper", V3(-10.75, 0, 15.2), myaw(28.0), "light", {"node": "lo.w1"})
	spt("low", "lamps", V3(-3.6, 0, 31.0), 0.0, "light", {"node": "lo.s", "path": [V3(-3.6, 0, 31.0), V3(-3.6, 0, 17.5), V3(3.6, 0, 17.5), V3(3.6, 0, 31.0)]})
	spt("low", "yard", V3(-6.0, 0, 27.0), 0.0, "sweep", {"node": "lo.s", "path": [V3(-6.0, 0, 27.0), V3(-6.0, 0, 16.0), V3(6.0, 0, 16.0), V3(6.0, 0, 27.0)]})
	for j in 10:      # who has nothing to do stands about: in twos, in the lee of the walls
		var c: Array = [[-34.4, 28.6], [-30.6, 30.4], [30.4, 30.2], [35.4, 23.4], [33.6, 10.2]][j / 2]
		var s := -1.0 if j % 2 == 0 else 1.0
		var a := 0.7 * float(j / 2)
		spt("low", "about%d" % j, V3(c[0] + s * 0.52 * sin(a + 0.4), 0, c[1] + s * 0.52 * cos(a + 0.4)), a + 0.4 + (PI if s > 0.0 else 0.0), "talk")
	# the muster: each beside his horse
	room("low.muster", "where they mount", "court", "lo.w2")
	for j in 12:
		var x := -15.0 - 3.9 * floorf(j / 2.0)
		var n := j % 2 == 0
		spt("low.muster", "ride%d" % j, V3(x + 1.02, 0, 11.3 if n else 22.5), PI + 0.9 if n else -0.9, "saddle", {"node": "lo.w1" if j < 4 else ("lo.w2" if j < 8 else "lo.w3")})
		posts.append({"id": "horse%d" % j, "kind": "horse", "at": at("court", V3(x, 0, 11.65 if n else 22.15)), "yaw": PI if n else 0.0, "zone": "court"})
	for j in 6:      # the led ones wait along the south wall
		spt("low.muster", "pack%d" % j, V3(-36.4 + 3.3 * j + 0.9, 0, 28.6), PI, "saddle", {"node": "lo.p%d" % j})
		posts.append({"id": "pack%d" % j, "kind": "mule", "at": at("court", V3(-36.4 + 3.3 * j, 0, 28.9)), "yaw": PI, "zone": "court"})
	for j in 6:
		spt("low.muster", "see%d" % j, V3(-6.4 - 0.9 * (j % 3), 0, 16.7 + 0.8 * float(j / 3)), -PI * 0.5, "watch", {"node": "lo.w1"})
	# what comes home is weighed here
	room("low.heap", "the steelyard", "court", "lo.ne")
	spt("low.heap", "scale.pole", V3(26.72, 0, 11.35), -2.6, "weigh", {"node": "lo.e2"})
	spt("low.heap", "scale.book", V3(23.4, 0, 12.4), 2.53, "write", {"node": "lo.e2"})
	spt("low.heap", "scale.see", V3(28.2, 0, 7.0), -1.22, "watch", {"node": "lo.ne2"})
	for j in 12:      # hands to it, from every side
		var a := TAU * (j + 0.5) / 12.0
		var q := V3(20.2 + cos(a) * 2.6, 0, 9.8 + sin(a) * 2.9)
		if j == 10:      # (the packs lie at this corner of the cloth: he goes round them)
			q = V3(22.45, 0, 7.6)
		elif j == 5:
			q = V3(17.35, 0, 10.75)
		spt("low.heap", "heap%d" % j, q, atan2(20.2 - q.x, 9.8 - q.z), "lift", {"node": "lo.h2" if j < 5 else ("lo.h1" if j < 7 else ("lo.ne" if j < 11 else "lo.ne2"))})
	box("low.heap", "wk_pack", 18, PACK[0], PACK[1])      # (three deep on the corner of the cloth)
	for j in 18:      # and where a beast is held while it is unloaded
		posts.append({"id": "home%d" % j, "kind": "any", "at": at("court", V3(13.0 + 2.5 * (j % 9), 0, 22.6 if j < 9 else 18.6)), "yaw": PI, "zone": "court"})
	# the smugglers' corner, with the lamps on the ground
	room("low.unload", "the foot of the store", "court", "lo.ne")
	for j in 9:
		var c: Array = [[14.1, 4.1, 2.6], [7.3, 5.2, 0.9], [9.6, 5.7, 2.9], [11.7, 6.2, 2.8], [15.4, 3.4, 3.6], [20.3, 3.3, 3.1], [22.9, 6.0, -2.4], [18.6, 4.9, 2.6], [13.9, 6.7, 2.9]][j]
		spt("low.unload", "smug%d" % j, V3(c[0], 0, c[1]), c[2], "lift" if j else "talk", {"node": ["lo.ne", "lo.u0", "lo.u0", "lo.u1", "lo.ne", "lo.ne", "lo.ne", "lo.ne", "lo.u1"][j]})
	for j in SMUG_AT.size():
		var q: Array = SMUG_AT[j]
		posts.append({"id": "smug%d" % j, "kind": "mule", "at": at("court", V3(q[0], 0, q[1])), "yaw": PI - deg_to_rad(q[2]), "zone": "court"})
	box("low.unload", "wk_pack", 5, PACK[0], PACK[1])      # (tea in hide, powder in kegs, and two long crates with nothing written on them)
	box("low.unload", "keg", 4, 36.0, 0.036, "powder")
	box("low.unload", "crate", 2, 60.0, 0.20, "gunlocks")
	spt("low.unload", "nobody", V3(17.0, 0, 5.4), 0.0, "talk", {"node": "lo.ne"})      # (the Purse, who is speaking to nobody)
	for j in 3:      # and the dealer, who comes when it is dark: he and his two
		spt("low.unload", "low.fence%d" % j, V3([20.2, 21.35, 23.25][j], 0, [27.6, 29.5, 29.5][j]), [0.4, PI * 0.5, -PI * 0.5][j], "talk" if j == 0 else "lift", {"node": "lo.se"})
	# the market of other people's things
	room("low.market", "the market of other people's things", "court", "lo.m")
	for q: Array in [["mk.2", -13.35, 32.3, "lo.sm"], ["mk.3", -23.1, 32.3, "lo.sw"], ["mk.7", 12.9, 32.5, "lo.sn"], ["mk.9", -15.5, 11.6, "lo.w1"], ["mk.8", -12.2, 9.6, "mk.9"], ["mk.1", -2.4, 24.2, "lo.c"]]:      # (round the end of a table; past the ninth lantern)
		nd("court", q[0], q[1], 0.0, q[2], "", 0.1)
		link(q[3], q[0])
	for j in STALLS_AT.size():
		var q: Array = STALLS_AT[j]
		var t := Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])), V3(q[0], 0, q[1]))
		var n: String = ["lo.w1", "lo.sm", "mk.2", "mk.3", "lo.e1", "lo.sn", "lo.sn", "mk.7", "lo.n1"][j]      # (who sells comes from behind, who buys from the avenue)
		var nb: String = ["lo.c", "mk.1", "lo.sm", "lo.sw", "lo.c", "lo.j", "lo.s", "lo.sn", "mk.8"][j]
		spt("low.market", "sell%d" % j, t * V3(0.0, 0, -0.95), deg_to_rad(q[2]), "sell", {"node": n} if j < 8 else {"node": n, "pose": "kneel", "h": 0.10})
		for i in 3:
			spt("low.market", "buy%d.%d" % [j, i], t * V3(-0.85 + 0.85 * i, 0, 1.25 + 0.12 * (i % 2)), deg_to_rad(q[2]) + PI, "look", {"node": nb})
	box("low.market", "tray", 45, 8.0, 0.03)      # (what lies on the nine tables, five heaps to a table)
	way("court", 0.0, range(10).map(func(j: int) -> Array: return ["pk.%d" % j, 21.35 + 1.9 * j, 28.9]), 0.2)      # (before their heads: between every two of them somebody comes in)
	for q: Array in [["lo.sn", "pk.0"], ["lo.se", "pk.1"], ["lo.see", "pk.6"]]:
		link(q[0], q[1])
	for j in 10:      # the beasts they came with, at the south wall
		posts.append({"id": "park%d" % j, "kind": "mule", "at": at("court", V3(20.4 + 1.9 * j, 0, 30.6)), "yaw": PI, "zone": "court"})
	# the ronin's hall and their eight rooms
	room("ron", "What They Are Owed", "court", "ro.c")
	for j in 12:
		var e := j % 2 == 0
		spt("ron", "bench%d" % j, V3(-49.7 + (0.90 if e else -0.90), 0, 15.35 + 0.66 * floorf(j / 2.0)), -PI * 0.5 if e else PI * 0.5, "table", {"pose": "sit", "h": 0.45, "node": "ro.c" if e else ["ro.v2", "ro.v1", "ro.v0"][j / 4]})
	for j in 4:
		spt("ron", "stove%d" % j, V3(-50.03, 0, 6.75 + 0.76 * j), -PI * 0.5, "warm", {"pose": "sit", "h": 0.44, "node": "ro.n2"})
	spt("ron", "mend0", V3(-48.3, 0, 3.4), -2.4, "mend", {"node": "ro.n3"})
	spt("ron", "mend1", V3(-48.0, 0, 25.4), 1.2, "mend", {"node": "ro.s2"})
	box("ron", "chest", 2, CHEST_[0], CHEST_[1])
	for j in 8:
		var c := 17.0 + 3.33333 * float(CELLS[j])
		var nk := "ce.%d" % j
		nd("court", nk, -45.5, 0.0, c + 1.05, "", 0.1)
		if j < 7:      # (the eighth has boards behind its curtain: beyond them is the room that is kept for the paymaster)
			nd("court", "cd.r%d" % j, -47.0, 0.0, c + 1.05, "", 0.1)      # (before the curtain)
			link(["ro.n3", "ro.n2", "ro.n1", "ro.n1", "ro.s1", "ro.s2", "ro.s3"][j], "cd.r%d" % j)
			link("cd.r%d" % j, nk)
		var nd2 := "cy.%d" % j      # and its own door, on the yard
		nd("court", nd2, -38.85, 0.0, c - 0.80, "", 0.1)
		nd("court", "cx.%d" % j, -41.7, 0.0, c - 0.80, "", 0.1)      # (the opening: from 1.30 to 0.30 north of the cell's middle)
		nd("court", "ci.%d" % j, -42.3, 0.0, c - 0.15, "", 0.1)
		chain([nk, "ci.%d" % j, "cx.%d" % j, nd2])
		if j > 0:
			link("cy.%d" % (j - 1), nd2)
		bed("ron", "ron.bed%d" % j, V3(-45.20, 0.44, c - 1.20), PI * 0.5, "us", nk)
	link("cy.3", "lo.wx")
	link("cy.4", "lo.wx")
	nd("court", "lo.wv", -38.4, 0.0, 23.3, "", 0.1)      # (between two posts of the gallery)
	link("lo.wz", "lo.wv")
	link("lo.wv", "cy.6")
	# the stable: who feeds them, who carries out what they leave
	room("mules", "the mules", "court", "mu.c")
	for j in 6:
		spt("mules", "feed%d" % j, V3(45.7, 0, [5.5, 8.8, 12.1, 21.9, 25.2, 28.5][j]), -PI * 0.5, "feed", {"node": "mu.n" if j < 3 else "mu.s"})
	spt("mules", "dung", V3(48.4, 0, 20.2), 0.0, "shovel", {"node": "mu.sm"})
	spt("mules", "groom", V3(44.9, 0, 21.4), -PI * 0.5, "brush", {"node": "mu.sm"})
	spt("mules", "trough", V3(46.6, 0, 3.75), PI, "pour", {"node": "mu.nn"})
	spt("mules", "tack", V3(50.4, 0, 21.4), PI * 0.5, "mend", {"node": "mu.sm"})
	box("mules", "dung", 80, 0.8, 0.0028, "dung")
	box("mules", "chest", 2, CHEST_[0], CHEST_[1], "barley")      # (the zone's own two)
	for j in 8:
		var c := 17.0 + 3.3 * (float(j) - 4.0 if j < 4 else float(j) - 3.0)
		posts.append({"id": "stall%d" % j, "kind": "stall", "at": at("court", V3(43.25, 0.03, c)), "yaw": -PI * 0.5, "zone": "court"})
	room("loft", "the shelves", "court", "lf.c")
	var W0 := [[0, 0, 5], [0, 1, 6], [0, 0, 8], [0, 1, 16], [0, 0, 18], [0, 0, 20], [1, 0, 6], [1, 1, 8], [1, 0, 10], [1, 0, 14], [1, 1, 17], [1, 0, 19]]
	for j in W0.size():      # [which rack, which board, how far along]: spread, so that nobody's feet are in anybody's reason to wake
		var q: Array = W0[j]
		var east: bool = q[0] == 1
		bed("loft", "loft%d" % j, V3(50.96 if east else 46.56, LOFT + float(SHELF[q[1]]), 13.5 + 0.72 * (float(q[2]) + 0.5)), -PI * 0.5 if east else PI * 0.5, "us", ["lf.c", "lf.d", "lf.e", "lf.g", "lf.i"][clampi(int((0.72 * (float(q[2]) + 0.5)) / 4.0), 0, 4)])
	for j in 4:
		spt("loft", "loft.sit%d" % j, V3(47.9 + 0.75 * (j % 2), LOFT, 11.0 + 1.0 * floorf(j / 2.0)), [0.9, -0.9, 2.2, -2.2][j], "talk", {"pose": "kneel", "node": "lf.b"})
	# the upper court
	room("up", "the upper court", "court", "up.c")
	spt("up", "up.w", V3(-4.6, 7.0, -1.7), 0.0, "guard", {"node": "st.h"})
	spt("up", "up.e", V3(4.6, 7.0, -1.7), 0.0, "guard", {"node": "st.h"})
	spt("up", "larch", V3(-15.6, 7.0, -21.2), -2.4, "sweep", {"node": "up.la", "path": [V3(-15.6, 7.0, -20.4), V3(-20.8, 7.0, -21.0), V3(-19.6, 7.0, -25.4), V3(-14.8, 7.0, -24.6)]})
	var tread: Array = []      # at first light somebody sweeps the wheel that lies in the paving, against the hand, and nobody but whoever stands at the top of the tower can see that it is one
	for i in 25:
		tread.append(V3(5.35 * cos(-0.4 - TAU * i / 24.0), 7.0, -18.0 + 5.35 * sin(-0.4 - TAU * i / 24.0)))
	spt("up", "wheel.sweep", tread[0], 0.0, "sweep", {"node": "up.e2", "path": tread, "loop": true})
	spt("up", "up.sweep", V3(14.0, 7.0, -14.0), 0.0, "sweep", {"node": "up.e1", "path": [V3(13.0, 7.0, -13.0), V3(24.0, 7.0, -14.0), V3(24.0, 7.0, -22.0), V3(12.0, 7.0, -21.0)]})
	spt("up", "mast", V3(-8.15, 7.0, -2.0), myaw(60.0), "work", {"node": "up.w0"})
	spt("up", "sweep", V3(-12.1, 7.0, -21.4), 0.0, "sweep", {"node": "up.la", "path": [V3(-12.1, 7.0, -21.4), V3(-13.0, 7.0, -18.7), V3(-15.2, 7.0, -16.8)]})
	for sx: float in [-1.0, 1.0]:      # two who are not there, on the temple's stair
		spt("up", "steps%d" % int(sx), V3(sx * 5.3, 7.0, -34.9), 0.0, "guard", {"node": "te.f"})
	for j in 8:      # at dusk eight of the novices turn the wheel that lies in it, with the left hand
		var a := TAU * j / 8.0
		var ring: Array = []
		for i in 25:
			ring.append(V3(5.6 * cos(a - TAU * i / 24.0), 7.0, -18.0 + 5.6 * sin(a - TAU * i / 24.0)))
		spt("up", "turn%d" % j, ring[0], -a, "turn", {"node": ["up.e2", "up.e1", "up.c", "up.wa", "up.wa", "up.wc", "up.n", "up.e2"][j], "path": ring, "loop": true})
	for j in 8:
		var c: Array = [[17.0, -30.6], [21.6, -17.6], [-20.4, -28.0], [10.6, -30.6]][j / 2]
		var s := -1.0 if j % 2 == 0 else 1.0
		var a := 1.1 * float(j / 2) + 0.2
		spt("up", "ups%d" % j, V3(c[0] + s * 0.52 * sin(a), 7.0, c[1] + s * 0.52 * cos(a)), a + (PI if s > 0.0 else 0.0), "talk", {"node": ["up.f2", "up.f3", "up.nw", "up.f1"][j / 2]})


# ------------------------------------------------------------------ the quarters: the chant hall, the Comb, the kitchen and the wash
func _quarters() -> void:
	const F := 0.3
	way("quarters", F, [["qc.d", 9.3, -11.0], ["qc.e", 5.6, -11.0], ["qc.m", 1.7, -11.0], ["qc.n", 1.8, -18.0], ["qc.p", 2.5, -20.3]], 0.6)
	way("quarters", F, [["qc.q", 2.3, -21.45], ["qc.o", 0.0, -21.6], ["qc.x", 0.0, -23.0]], 0.0)      # (a metre between the back of the altar and the wall: one behind the other)
	nd("quarters", "cb.n", 0.0, F, -24.7, "", 0.6)
	link("qc.p", "qc.q")
	link("qc.x", "cb.n")
	link("up.cd", "qc.d")
	way("quarters", F, [["qc.w", -1.9, -11.0], ["qc.v", -2.2, -7.2], ["qc.k", -5.4, -6.35], ["qc.kd", -6.1, -5.25], ["qk.a", -9.2, -5.2], ["qk.b", -11.3, -3.7], ["qk.c", -14.4, -3.4], ["qk.g", -17.9, -4.0], ["qk.h", -17.85, -8.3], ["qk.w", -17.2, -11.9], ["qw.a", -17.2, -13.9], ["qw.b", -17.2, -16.2], ["qw.c", -16.6, -19.7], ["qw.d", -13.0, -19.8], ["qw.e", -9.8, -19.4]], 0.5)
	link("qc.m", "qc.w")
	way("quarters", F, [["qc.v2", -2.2, -3.0]], 0.4)
	way("quarters", F, [["qc.w1", -2.0, -14.6], ["qc.w2", -2.0, -19.0]], 0.4)
	way("quarters", F, [["qc.u1", 2.1, -7.4], ["qc.u2", 2.1, -3.0]], 0.4)
	way("quarters", F, [["qc.n1", 2.0, -14.6], ["qc.n2", 2.4, -19.0]], 0.4)
	way("quarters", F, [["qc.w3", -2.0, -21.5]], 0.0)
	for q: Array in [["qc.v", "qc.v2"], ["qc.w", "qc.w1"], ["qc.m", "qc.u1"], ["qc.m", "qc.n1"], ["qc.n2", "qc.p"], ["qc.w2", "qc.w3"], ["qc.w3", "qc.o"]]:
		link(q[0], q[1])
	way("quarters", F, [["qk.f", -9.6, -8.5], ["qk.i", -13.4, -8.5]], 0.5)
	link("qk.a", "qk.f")
	link("qk.i", "qk.h")
	way("quarters", F, [["qk.s", -16.5, -1.15]], 0.2)      # (behind the block, where the wood is and the churns are)
	link("qk.g", "qk.s")
	way("quarters", F, [["qw.f", -9.35, -16.8], ["qc.h1", -7.7, -16.8], ["qc.h2", -6.1, -16.9], ["qc.h3", -4.4, -17.62], ["qc.h4", -2.0, -16.9]], 0.2)      # (from the wash house straight into the chant hall, round a post)
	link("qw.e", "qw.f")
	link("qc.h4", "qc.w1")
	link("qc.h4", "qc.w2")
	var was := "cb.n"
	for j in 8:
		var k := "cb.%d" % (7 - j)
		nd("quarters", k, 0.0, F, -45.72667 + 2.66667 * (7 - j), "", 0.8)
		link(was, k)
		was = k
	nd("quarters", "cb.x", 0.0, F, -46.9, "", 0.5)
	link(was, "cb.x")
	way("quarters", F, [["lb.a", 3.7, -24.73], ["lb.b", 7.3, -25.4], ["lb.c", 7.3, -29.0], ["lb.d", 10.4, -29.0]], 0.4)
	link("cb.n", "lb.a")
	link("lb.d", "up.lb")
	room("chant", "the chant hall", "quarters", "qc.m")
	room("comb", "the Comb", "quarters", "cb.4")
	room("kitchen", "the kitchen", "quarters", "qk.f")
	room("wash", "the wash house", "quarters", "qw.b")
	for m: Dictionary in Quarters.marks():
		var mid := str(m["id"])
		var pid: String = {"qua.chant": "chant", "qua.comb": "comb", "qua.kitchen": "kitchen", "qua.wash": "wash"}[str(m["room"])]
		if mid.begins_with("bed"):
			var c := int(m["column"])
			var s := float(m["side"])
			var q: Vector3 = m["p"]
			var mouth := "ho.%s" % mid
			nd("quarters", mouth, s * 2.72, q.y, q.z, "", 0.0)
			link("cb.%d" % c, mouth, "stair")
			if str((Quarters.WEST if s < 0.0 else Quarters.EAST)[3 - int(m["tier"])])[c] in ["o", "x", "v", "n", "d"]:      # (stands open, and nobody is at home)
				continue
			bed("comb", "comb.%s" % mid, V3(s * 4.30, q.y, q.z), -s * PI * 0.5, "zone" if m.has("drawn") else ("us" if bool(m["seen"]) else "none"), mouth)
			(beds[beds.size() - 1] as Dictionary)["who"] = str(m["who"])
			continue
		var o := pose_of(m).merged({"who": str(m["who"])})
		if m.has("path"):
			o["path"] = m["path"]
		if m.has("node"):
			o["node"] = m["node"]
		if pid == "chant":
			var at_: Vector3 = m["p"]
			var bay := clampi(int((-at_.z - 0.6) / 4.4), 0, 4)
			o["node"] = (["qc.u2", "qc.u1", "qc.m", "qc.n1", "qc.n2"] if at_.x > 0.0 else ["qc.v2", "qc.v", "qc.w", "qc.w1", "qc.w2"])[bay]
		if m["p"] is Vector3:
			var up: float = (m["p"] as Vector3).y
			spt(pid, "q." + mid, V3((m["p"] as Vector3).x, minf(up, 0.36) if o["pose"] == "sit" else up, (m["p"] as Vector3).z), myaw(m.get("yaw", 0.0)), str(m["do"]), o)
	for j in 9:      # the hatch: what each eats in a day is weighed out here, before the range, by hand
		spt("kitchen", "ration%d" % j, V3(-9.7 - 0.82 * j, F, -7.55), 0.0, "ration", {"node": "qk.f" if j < 3 else "qk.i"})
	for j in 5:      # round the low table by the wash house's door
		spt("kitchen", "eat%d" % j, V3(-16.12 if j < 3 else -14.88, F, [-10.83, -10.15, -9.47, -10.52, -9.78][j]), PI * 0.5 if j < 3 else -PI * 0.5, "table", {"pose": "kneel", "node": "qk.h" if j < 3 else "qk.i"})
	for j in 3:
		var q: Array = [[-13.35, -17.0], [-14.9, -17.7], [-14.0, -18.25]][j]
		spt("wash", "warm%d" % j, V3(q[0], F, q[1]), atan2(-14.1 - q[0], -17.3 - q[1]), "warm", {"pose": "sit", "h": 0.43, "node": "qw.b" if j < 2 else "qw.d"})
	for j in 6:
		spt("comb", "comb.sit%d" % j, V3(-1.1 + 2.2 * (j % 2), F, [-28.4, -33.6, -38.9][j / 2]), PI * 0.5 if j % 2 == 0 else -PI * 0.5, "talk", {"pose": "kneel"})
	for r: Dictionary in Quarters.stores():
		box("kitchen", str(r["in"]), int(r["n"]), float(r["cap_kg"]) / float(r["n"]), float(r["cap_m3"]) / float(r["n"]), str(r["good"]))


# ------------------------------------------------------------------ the dojo, and the gallery over the course
func _dojo() -> void:
	way("dojo", 0.0, [["dj.d", -9.7, -2.1], ["dj.a", -5.6, -1.7], ["dj.b", 0.0, -2.0], ["dj.b1", 2.6, -2.1], ["dj.1", 2.75, -5.4], ["dj.2", 2.75, -10.4], ["dj.3", 2.75, -17.0], ["dj.4", 2.75, -23.4], ["dj.5", 1.9, -28.2], ["dj.6", 0.0, -31.6]], 0.6)
	link("up.dd", "dj.d")
	way("dojo", 0.0, [["dj.w1", -1.9, -5.6], ["dj.w2", -1.9, -16.9], ["dj.w3", -1.9, -26.4]], 0.6)
	link("dj.b", "dj.w1")
	link("dj.w3", "dj.6")
	way("dojo", 0.0, [["dj.e", 6.2, -15.0], ["ar.d", 8.7, -15.0], ["ar.a", 11.3, -14.5], ["ar.b", 11.3, -9.0], ["ar.c", 11.3, -5.2], ["ar.f", 13.9, -5.2], ["ar.e", 13.9, -9.0], ["ar.g", 13.9, -14.4]], 0.5)
	link("ar.g", "ar.a")
	way("dojo", 0.0, [["dj.g", 6.2, -18.5], ["bo.d", 8.7, -18.5], ["bo.a", 10.4, -18.8], ["bo.b", 11.3, -20.4], ["bo.b2", 11.4, -23.3], ["bo.c", 12.6, -24.4], ["bo.e", 12.6, -31.0]], 0.5)
	way("dojo", 0.0, [["dj.p0", 7.2, -2.0], ["dj.p1", 7.1, -4.8], ["dj.p2", 6.6, -10.6]], 0.5)
	way("dojo", 0.0, [["dj.p3", 6.6, -23.0], ["dj.p4", 6.6, -29.0]], 0.5)
	for q: Array in [["dj.3", "dj.e"], ["dj.e", "dj.g"], ["dj.b1", "dj.p0"], ["dj.p2", "dj.e"], ["dj.g", "dj.p3"]]:
		link(q[0], q[1])
	room("dojo", "the dojo", "dojo", "dj.3")
	room("arms", "the room of arms", "dojo", "ar.b")
	room("bones", "the bonesetter's", "dojo", "bo.b")
	for m: Dictionary in Dojo.marks():
		if not m.get("p") is Vector3 or str(m["id"]) in ["nest", "lame", "drum"]:
			continue
		var pid: String = {"arms": "arms", "bones": "bones"}.get(str(m.get("room", "")), "dojo")
		var o := pose_of(m).merged({"who": str(m["who"])})
		if m.has("path"):
			o["path"] = m["path"]
		var q: Vector3 = m["p"]
		if str(m["do"]) == "sit" and pid == "dojo":      # (the masters, on the steps at the north end)
			o = {"pose": "kneel", "h": 0.0, "who": "master", "node": "dj.6", "from": V3(q.x, 0, -32.0)}
		elif str(m["do"]) == "form":
			o["node"] = "dj.w1" if q.z > -11.0 else ("dj.w2" if q.z > -21.0 else "dj.w3")
		elif str(m["do"]) == "lie":
			q.y = 0.55
			q.x += 0.82 if q.x < 12.7 else -0.82
			o["from"] = V3(12.0 if q.x < 12.7 else 13.3, 0, q.z)
		elif str(m["id"]) == "grind":
			o["from"] = V3(13.25, 0, -4.25)
		spt(pid, "d." + str(m["id"]), q, myaw(m.get("yaw", 0.0)), str(m["do"]), o)
	spt("bones", "d.visit", V3(12.0, 0, -28.2), -PI * 0.5, "talk", {"node": "bo.c"})
	# ---- the course: its start, the stair, the gallery, the way out to the kora
	way("course", 0.5, [["cs.a", 1.0, -1.7], ["cs.b", 0.2, -4.4], ["cs.b2", -1.3, -7.0], ["cs.f", -3.3, -6.95]], 0.6)
	nd("course", "cs.m", -3.4, 0.5 + 2.3276, -1.7, "", 0.2)
	nd("course", "cs.n", -4.4, 0.5 + 2.3276, -1.8, "", 0.2)
	nd("course", "cs.t", -4.4, 5.0, -6.7, "", 0.2)
	link("dj.6", "cs.a")
	link("cs.f", "cs.m", "stair")
	link("cs.m", "cs.n")
	link("cs.n", "cs.t", "stair")
	was_gallery()
	room("course", "the gallery over the course", "course", "ga.2")
	for m: Dictionary in Course.marks():
		if not m.get("p") is Vector3 or str(m["id"]) == "rail7":
			continue
		var q: Vector3 = m["p"]
		var o := pose_of(m)
		if m.has("feet"):      # (a seat: the feet are a hand before it)
			var up := q.y > 5.6
			o = {"pose": "sit", "h": 0.43, "from": V3(-7.45, 5.0, q.z + (0.36 if up else 0.0))}
			q = V3(q.x, q.y - 0.43, q.z)
		elif str(m["id"]).begins_with("listen"):
			o = {"pose": "sit", "h": 0.43}
			q.y = 5.0
		elif str(m["id"]) == "alone":
			o = {"pose": "kneel", "h": 0.0, "from": V3(-8.72, 5.0, -56.75), "node": "ga.q"}
			q.y = 5.16
		elif str(m["id"]) == "book":
			o["node"] = "ga.b"
		spt("course", "c." + str(m["id"]), q, myaw(m.get("yaw", 0.0)), str(m["do"]), o)


func was_gallery() -> void:
	var was := "cs.t"
	for j in 12:
		var k := "ga.%d" % j
		nd("course", k, -7.1, 5.0, -6.9 - 4.55 * j, "", 0.15)
		link(was, k)
		was = k
	nd("course", "ga.b", -8.62, 5.0, -16.9, "", 0.0)      # (round the end of the bookmaker's table)
	link("ga.2", "ga.b")
	nd("course", "ga.q", -8.75, 5.0, -57.1, "", 0.0)      # (and round the end of a screen)
	nd("course", "ga.y", -7.95, 5.0, -57.3, "", 0.1)
	link("ga.y", "ga.q")
	nd("course", "ga.x", -7.95, 5.0, -62.0, "", 0.1)
	nd("course", "cd.a", -7.95, 5.0, -63.0, "", 0.3)
	nd("course", "cd.b", -12.2, 5.0, -63.0, "", 0.3)
	link(was, "ga.y")
	link("ga.y", "ga.x")
	link("ga.x", "cd.a")
	link("cd.a", "cd.b")


# ------------------------------------------------------------------ under it: the store, the Charity, the cistern, the lane, the vats, the forge, and what is under that
func _under() -> void:
	way("under", 0.0, [["us.d", 17.0, 82.8], ["us.a", 17.0, 79.0], ["us.b", 16.7, 73.6]], 0.0)      # (between the first two of the six heaps' boards: one behind the other)
	way("under", 0.0, [["us.c", 15.9, 66.0], ["us.n", 16.0, 61.3], ["ch.0", 16.0, 57.6], ["ch.1", 16.0, 52.6], ["ch.2", 16.0, 47.2], ["ch.3", 16.0, 42.0], ["ch.4", 16.0, 36.4], ["ch.5", 16.0, 30.8], ["ch.6", 16.0, 25.4], ["uw.e", 16.0, 20.4], ["uw.3", 11.4, 20.3], ["uw.2", 1.5, 20.3], ["uw.1", -5.9, 20.1], ["ln.e", -9.0, 19.8], ["ln.w", -25.9, 19.8], ["va.e", -29.0, 19.6]], 0.6)
	link("us.b", "us.c")
	link("lo.ne", "us.d")
	way("under", 0.0, [["ch.h1", 18.35, 53.95], ["ch.h2", 21.00, 53.20]], 0.2)      # (round the end of the host's table)
	link("ch.0", "ch.h1")
	way("under", 0.0, [["uf.d", -17.0, 82.8], ["uf.a", -17.0, 79.2], ["uf.b", -13.0, 77.0], ["uf.c", -11.4, 71.6]], 0.7)
	way("under", 0.0, [["uf.e", -21.3, 75.6], ["uf.f", -21.45, 72.3], ["uf.h", -23.5, 70.4], ["uf.g", -23.6, 66.6]], 0.2)      # (through the middle one of the forge's three arches)
	link("lo.n1", "uf.d")
	link("uf.a", "uf.e")
	# the ledge along the west wall, which goes on to nothing
	way("under", 0.0, [["le.a", -6.15, 17.6], ["le.b", -6.15, 6.0], ["le.c", -6.0, -6.8], ["pp.a", -7.4, -6.85], ["pp.b", -9.9, -6.85]], 0.0)
	link("uw.1", "le.a")
	# round the vats
	way("under", 0.0, [["va.n1", -29.6, 15.0], ["va.n2", -37.5, 14.0], ["va.n3", -45.0, 15.2], ["va.f", -46.25, 17.3]], 0.6)
	link("va.e", "va.n1")
	nd("under", "va.h1", -46.25, GAL * 0.5, 24.3, "", 0.2)
	nd("under", "va.h2", -46.25, GAL * 0.5, 25.2, "", 0.2)
	nd("under", "va.g1", -46.25, GAL, 32.0, "", 0.2)
	nd("under", "va.g2", -45.8, GAL, 32.9, "", 0.2)
	nd("under", "va.g3", -39.0, GAL, 32.75, "", 0.2)
	nd("under", "va.g4", -39.0, COMB, 34.4, "", 0.2)
	link("va.f", "va.h1", "stair")
	link("va.h1", "va.h2")
	link("va.h2", "va.g1", "stair")
	chain(["va.g1", "va.g2", "va.g3", "va.g4", "cb.x"])
	nd("under", "va.o", -29.2, 0.0, 23.0)
	link("va.e", "va.o")
	for j in 8:
		var a := TAU * j / 8.0
		nd("under", "va.i%d" % j, -37.5 + cos(a) * 4.3, 0.0, 23.0 + sin(a) * 4.3)
		if j:
			link("va.i%d" % (j - 1), "va.i%d" % j)
	link("va.i7", "va.i0")
	link("va.o", "va.i0")
	nd("under", "va.s", -37.5, 0.0, 31.6)
	link("va.i2", "va.s")
	nd("under", "va.b", -40.6, 0.0, 31.4)
	link("va.s", "va.b")
	for j in 9:      # the cells: before the door, and inside it
		var cf := UnderRooms.frame(j)
		var o1 := cf * V3(UnderRooms.DOOR, 0, 1.5)
		var o2 := cf * V3(UnderRooms.DOOR, 0, -1.0)
		nd("under", "ch.o%d" % j, o1.x, 0.0, o1.z, "", 0.3)
		nd("under", "ch.i%d" % j, o2.x, 0.0, o2.z, "in" if j == 3 else "", 0.0)      # (the locksmith's has eight locks, and he is the only one who can open them)
		link("ch.o%d" % j, "ch.i%d" % j)
		var near := 1
		for i in range(2, 7):
			if absf(57.6 - 5.4 * i - o1.z) < absf(57.6 - 5.4 * near - o1.z):
				near = i
		link("ch.%d" % near, "ch.o%d" % j)
	link("va.i6", "va.n2")
	room("store", "What Is Left", "under", "us.b")
	room("charity", "the Charity", "under", "ch.3")
	room("cistern", "the cistern", "under", "uw.2")
	room("vats", "the Ninth Vat", "under", "va.i0")
	room("forge", "the forge", "under", "uf.b")
	for m: Dictionary in Under.marks():
		var mid := str(m["id"])
		if mid == "porter1":
			continue
		var pid: String = "vats"
		if mid.begins_with("cell") or mid in ["host", "supper"]:
			pid = "charity"
		elif mid in ["purse", "tally", "porter0", "porter1"]:
			pid = "store"
		elif mid in ["smith", "striker", "bellows"]:
			pid = "forge"
		elif mid in ["quay", "lane"]:
			pid = "cistern"
		var o := pose_of(m).merged({"who": str(m["who"])})
		if m.has("path"):
			o["path"] = m["path"]
		if m.has("node"):
			o["node"] = m["node"]
		if mid.begins_with("cell."):
			o["node"] = "ch.i%d" % int(m["cell"])
		if mid == "cell.brother":
			o["h"] = 0.0
		if mid == "host":
			o["node"] = "ch.0"
		spt(pid, "u." + mid, m["p"], myaw(m.get("yaw", 0.0)), str(m["do"]), o)
	for j in 6:      # at the water's edge with a yoke
		spt("cistern", "dip%d" % j, V3(-3.0 + 2.6 * j, 0, 19.6) if j > 2 else V3(-3.0 + 2.6 * j, -0.30, 17.98), PI, "dip", {"node": "uw.1" if j < 1 else ("uw.2" if j < 4 else "uw.3")})
	for j in 4:
		spt("store", "stow%d" % j, V3(14.6 if j % 2 == 0 else 19.4, 0, 64.8 if j < 2 else 79.0), -PI * 0.5 if j % 2 == 0 else PI * 0.5, "lift", {"node": "us.c" if j < 2 else "us.a"})
	for j in 4:      # one talks to them through the openwork
		var cf := UnderRooms.frame([5, 6, 3, 7][j])
		var q := cf * V3(UnderRooms.PANE, 0, 0.95)
		spt("charity", "ch.visit%d" % j, V3(q.x, 0, q.z), PI * 0.5 if q.x > 16.0 else -PI * 0.5, "talk")
	for j in 3:
		var x: float = [19.18, 19.25, 21.05][j]
		var z: float = [55.90, 54.30, 54.90][j]
		spt("charity", "ch.table%d" % j, V3(x, 0, z), PI * 0.5 if j < 2 else -PI * 0.5, "table", {"pose": "sit", "h": 0.43, "node": "ch.0" if j < 2 else "ch.h2", "from": V3([18.72, 18.70, 21.62][j], 0, z)})
	var CB := {0: V3(0, 0, 0), 2: V3(0.44, 0.18, -2.64), 4: V3(-0.2, 0.18, -2.64), 6: V3(-1.52, 0.18, -4.15), 3: V3(2.18, 0.18, -2.25), 7: V3(2.2, 0.18, -2.9), 8: V3(0.18, 0.18, -2.22)}
	var CZ := [[-1, 27.6], [1, 30.4], [-1, 33.2], [1, 36.0], [-1, 38.8], [1, 41.6], [-1, 44.4], [1, 47.2], [-1, 50.0]]
	for j: int in [2, 3, 4, 6, 7, 8]:
		var s: int = CZ[j][0]
		var f := Transform3D(Basis(Vector3.UP, -PI * 0.5 * s), V3(17.8 if s > 0 else 14.2, 0, CZ[j][1]))
		var along: bool = j in [2, 4, 6]
		bed("charity", "cell%d" % j, f * (CB[j] as Vector3), (0.0 if along else PI * 0.5) + PI * 0.5 - PI * 0.5 * s, "us", "ch.i%d" % j)
	bed("charity", "cell5", V3(21.78, 0.42, 40.7), PI * 0.5 + PI, "us", "ch.i5")
	for r: Dictionary in Under.stores():
		if str(r.get("room", "und.store")) == "und.store" and DENSITY.has(str(r["good"])):
			box("store", str(r["in"]), int(r["n"]), float(r["cap_kg"]), float(r["cap_m3"]), str(r["good"]))
		elif str(r.get("room", "")) == "und.forge" and DENSITY.has(str(r["good"])):
			box("forge", str(r["in"]), int(r.get("n", 1)), float(r["cap_kg"]), float(r["cap_m3"]), str(r["good"]))
	room("new", "what came in lately", "under", "us.c")      # (it lies by itself, in hide packs, between the pillars, and goes out again first: the drawn sacks are the house's)
	for j in 6:
		spt("new", "new%d" % j, V3(14.6 if j < 4 else 19.4, 0, [68.9, 70.3, 74.0, 75.4, 68.9, 70.3][j]), -PI * 0.5 if j < 4 else PI * 0.5, "lift", {"node": "us.b" if j in [2, 3] else "us.c"})
	box("new", "pack", 36, PACK[0], PACK[1])
	box("charity", "jar", 2, JAR[0], JAR[1])
	box("forge", "bin", 4, 30.0, 0.02, "iron")
	box("forge", "rack", 2, 24.0, 0.012, "ironwork")
	spt("forge", "fo.fetch", V3(-23.6, 0, 64.6), -PI * 0.5, "shovel", {"node": "uf.g"})
	spt("forge", "fo.put", V3(-23.6, 0, 63.2), -PI * 0.5, "lift", {"node": "uf.g"})
	# what lies under that: down by the ninth vat, and round to where two sit and hum
	nd("under", "vt.d", -34.9, 0.0, 23.05, "", 0.0)      # (between the vat's two posts, over its rim, and four times round)
	link("va.i0", "vt.d")
	var was := "vt.d"
	var th := TAU * 4.0 + 0.22
	var n := 0
	while th > Deep.FOOT_TH - 0.01:
		var on := Deep.on_stair(th)
		nd("deep", "vt.%d" % n, on.x, on.y, on.z, "", 0.0)
		link(was, "vt.%d" % n, "stair" if n > 1 else "walk")
		was = "vt.%d" % n
		n += 1
		th = maxf(th - 0.62, Deep.FOOT_TH) if th > Deep.FOOT_TH + 0.01 else -1.0
	nd("deep", "de.a", -35.2, 9.0, 22.95, "", 0.0)
	link(was, "de.a")
	nd("deep", "de.a1", -31.0, 7.62, 21.4, "", 0.2)
	nd("deep", "de.a2", -27.3, 5.9, 18.9, "", 0.2)
	nd("deep", "de.a3", -24.5, 4.24, 15.6, "", 0.2)
	nd("deep", "de.a4", -22.2, 2.82, 12.7, "", 0.2)
	nd("deep", "de.a5", -18.9, 1.12, 9.75, "", 0.2)
	nd("deep", "de.b", -16.4, 0.0, 7.9, "", 0.2)
	nd("deep", "de.c", -14.6, 0.0, 6.8, "", 0.4)
	nd("deep", "de.d", -11.55, 0.0, 7.75, "", 0.4)      # (round the south end of the carpet that hangs across the way, and past it on the side of the pit)
	nd("deep", "de.f", -10.0, 0.0, 6.4, "", 0.3)
	nd("deep", "de.e", -11.2, 0.0, 3.2)
	chain(["de.a", "de.a1", "de.a2", "de.a3", "de.a4", "de.a5", "de.b", "de.c", "de.d", "de.f", "de.e"])
	room("deep", "where two hum", "deep", "de.d")
	for j in 2:
		spt("deep", "hum%d" % j, Deep.HUM[j], Deep.HUM_YAW[j], "hum", {"pose": "sit", "h": 0.55, "node": "de.d"})
	spt("deep", "deep.see", V3(-13.6, 0, 1.4), PI * 0.5, "watch", {"node": "de.e"})


# ------------------------------------------------------------------ the temple and the way round it
func _temple() -> void:
	way("temple", 0.0, [["te.h", 0.0, 38.9], ["tp.p", 1.5, 35.5], ["tp.d", 0.0, 31.6], ["tp.a", 0.0, 29.0], ["tp.w0", -8.2, 28.9], ["tp.w1", -10.3, 27.2], ["tp.w2", -11.4, 25.5]], 0.8)
	link("te.f", "te.h", "stair")
	way("temple", 0.0, [["tp.b", 0.0, 20.0], ["tp.c", 0.0, 12.4], ["tp.e", 2.6, 8.2], ["tp.f", 1.9, 4.6]], 0.7)
	link("tp.a", "tp.b")
	way("temple", 0.0, [["tp.g", -2.6, 8.2], ["tp.h", -1.9, 4.6]], 0.7)
	link("tp.c", "tp.g")
	link("tp.h", "tp.f")
	way("temple", 0.0, [["tp.i", -8.6, 1.6], ["tp.j", 8.6, 1.6]], 0.8, false)
	link("tp.h", "tp.i")
	link("tp.f", "tp.j")
	way("temple", 0.0, [["tp.e0", 8.2, 28.9], ["tp.e1", 10.3, 27.2], ["tp.e2", 11.4, 25.5]], 0.8)
	link("tp.a", "tp.e0")
	way("kora", 0.0, [["kw.s", -18.9, 25.5], ["kw.a", -18.9, 14.0], ["kw.b", -18.9, 2.0], ["kw.n", -18.9, -9.9], ["kn.w", -18.9, -18.9], ["kn.a", -8.0, -18.9], ["kn.b", 8.0, -18.9], ["kn.e", 18.9, -18.9], ["ke.n", 18.9, -8.0], ["ke.a", 18.9, 4.0], ["ke.b", 18.9, 15.0], ["ke.s", 18.9, 25.5]])
	link("tp.w2", "kw.s")
	link("tp.e2", "ke.s")
	way("kora", 0.0, [["kb.d", -18.9, 28.8], ["kb.a", -18.9, 31.0], ["kb.b", -21.3, 32.8], ["kb.c", -21.3, 35.4]], 0.3)
	link("kw.s", "kb.d")
	nd("kora", "kd.e", 22.2, 0.0, -19.0)
	link("kn.e", "kd.e")
	link("kd.e", "cd.b")      # (out of the course's door, a storey's stair behind it: the corridor's own)
	way("kora", 0.0, [["kv.d", 18.9, 28.8], ["kv.a", 18.9, 31.0], ["kv.b", 20.8, 32.5], ["kv.c", 20.75, 34.8]], 0.2)
	link("ke.s", "kv.d")
	room("vault", "the Pledges", "kora", "kv.a")
	spt("vault", "pledges", V3(18.9, 0, 34.7), PI, "write", {"pose": "sit", "h": 0.44, "node": "kv.c"})
	spt("vault", "pledge.see", V3(18.2, 0, 31.4), 0.0, "look", {"node": "kv.a"})
	room("turning", "the mats before the idol", "temple", "tp.b", {"kind": "mats"})
	var n := 0
	for r in 15:
		for c in 6:
			var x: float = [-3.3, -2.25, -1.2, 1.2, 2.25, 3.3][c]
			spt("turning", "mat%d" % n, V3(x, 0, 11.6 + 1.12 * r), PI, "pray", {"pose": "kneel", "node": "tp.c" if r < 4 else ("tp.b" if r < 11 else "tp.a")})
			n += 1
	for j in 16:      # the sworn, in the half-dark on both sides of the floor
		var s := -1.0 if j < 8 else 1.0
		spt("turning", "mat%d" % n, V3(s * (4.6 + 1.15 * (j % 4)), 0, 3.0 + 1.25 * floorf((j % 8) / 4.0)), PI + s * 0.5, "pray", {"pose": "kneel", "node": "tp.i" if s < 0.0 else "tp.j"})
		n += 1
	for j in 3:      # (on four cushions, two and two, so that the hall sees who stands behind the fire; on the fourth nobody ever kneels)
		spt("turning", "three%d" % j, V3([-3.1, -1.8, 1.8][j], 0, 4.4), PI, "pray", {"pose": "kneel", "h": 0.10, "node": "tp.h" if j < 2 else "tp.f"})
	spt("turning", "before", V3(0.0, 0, 1.3), 0.0, "preside", {"node": "tp.h"})
	spt("turning", "drum", V3(-10.2, 0, 21.6), PI * 0.5, "drum", {"node": "tp.w1"})
	room("temple", "the Temple of the Turned Wheel", "temple", "tp.a")
	spt("temple", "porch.w", V3(-3.6, 0, 35.6), 0.0, "guard", {"node": "te.h"})
	spt("temple", "porch.e", V3(3.6, 0, 35.6), 0.0, "guard", {"node": "tp.p"})
	spt("temple", "lamps.a", V3(-8.8, 0, 2.6), PI, "light", {"node": "tp.i", "path": [V3(-8.8, 0, 2.6), V3(-9.4, 0, -4.6), V3(-9.0, 0, 5.4)]})
	spt("temple", "lamps.b", V3(8.8, 0, 2.6), PI, "light", {"node": "tp.j", "path": [V3(8.8, 0, 2.6), V3(9.4, 0, -4.6), V3(9.0, 0, 5.4)]})
	for j in 6:
		var s := -1.0 if j % 2 == 0 else 1.0
		spt("temple", "kneel%d" % j, V3(s * (1.3 + 1.1 * (j / 2)), 0, 5.6 + 0.5 * (j / 2)), PI, "pray", {"pose": "kneel", "node": "tp.h" if s < 0.0 else "tp.f"})
	room("kora", "the way round", "kora", "kw.b")
	spt("kora", "kora.w", V3(-20.6, 0, -6.0), PI * 0.5, "guard", {"node": "kw.n"})
	spt("kora", "kora.e", V3(20.6, 0, 10.0), -PI * 0.5, "guard", {"node": "ke.b"})
	spt("kora", "kora.sweep", V3(-17.2, 0, 22.0), PI, "sweep", {"node": "kw.s", "path": [V3(-17.4, 0, 23.0), V3(-20.2, 0, 14.0), V3(-17.6, 0, 6.0), V3(-20.0, 0, -4.0)]})
	spt("kora", "kora.oil", V3(-20.8, 0, 8.0), -PI * 0.5, "light", {"node": "kw.a", "path": [V3(-20.8, 0, 12.0), V3(-20.8, 0, -2.0)]})
	for j in 5:      # whoever walks it walks it on his left hand; here he has stopped
		var q: Array = [[-17.2, 10.4, 0.0], [-17.0, -13.4, 0.5], [0.0, -20.6, 0.0], [17.2, -3.0, 0.0], [17.2, 20.0, 0.0]][j]
		spt("kora", "kora.p%d" % j, V3(q[0], 0, q[1]), [PI * 0.5, 2.2, 0.0, -PI * 0.5, -PI * 0.5][j], "pray")
	room("bench", "the Maskmaker's", "kora", "kb.a")
	spt("bench", "mask", V3(-18.95, 0, 35.35), PI, "carve", {"pose": "sit", "h": 0.44, "node": "kb.c"})
	spt("bench", "bench.by", V3(-18.2, 0, 32.75), 0.0, "lift", {"node": "kb.a"})      # (whoever brings him something puts it down on this side)
	bed("bench", "bench.bed", V3(-20.9, 0.06, 30.75), -PI * 0.5, "us", "kb.a")
	box("bench", "jar", 1, POT[0], POT[1])


# ------------------------------------------------------------------ inside the pillar and the walls
func _walls() -> void:
	var c := Vector2(-9.9, -9.9)
	const R := 1.18
	nd("kora", "kw.p", -14.8, 0.0, -9.9, "", 0.2)
	link("kw.n", "kw.p")
	nd("kora", "pi.d0", -11.6, 0.0, -9.9, "", 0.0)
	link("kw.p", "pi.d0")
	nd("kora", "pi.d12", -9.9, -12.0, -8.3, "", 0.0)
	link("pp.b", "pi.d12")
	nd("kora", "pi.d15", -11.6, 15.0, -9.9, "", 0.0)
	var was := "pi.d12"
	var up: Array = BnPlan.pillar()      # (from y, to y, where it begins, the angle of one step, how many): each flight ends on the landing before a door
	for f in up.size():
		var q: Array = up[f]
		var n := int(q[4])
		for j in range(0, n + 1):
			if j % 4 != 0 and j != n:
				continue
			var a := float(q[2]) + float(q[3]) * j
			var k := "pi.%d.%d" % [f, j]
			nd("kora", k, c.x + cos(a) * R, lerpf(float(q[0]), float(q[1]), float(j) / n), c.y + sin(a) * R, "", 0.0)
			link(was, k)
			was = k
		link(was, "pi.d0" if f == 0 else "pi.d15")
		was = "pi.d0"
		if f == 0:      # (past the kora's door, along the landing to where the next one begins)
			for i in 2:
				var a := lerpf(PI - 0.2, float(BnPlan.LANDING[1]), 0.5 * i)
				var k := "pi.l%d" % i
				nd("kora", k, c.x + cos(a) * R, 0.0, c.y + sin(a) * R, "", 0.0)
				link(was, k)
				was = k
	# the lanes: corner, before the panel, foot, landing, head, end
	for n in range(2, 9):
		var z := "s%d" % n
		var m: Array = Wallway.marks(n)
		var names: Array = ["c", "p", "f", "l", "m", "h", "e"] if n < 8 else ["c", "f", "h", "e"]
		var prev := ""
		for j in names.size():
			_lane[nd(z, "w%d.%s" % [n, names[j]], m[j].x, m[j].y, m[j].z, "", 0.0)] = true
			if prev != "":
				link(prev, "w%d.%s" % [n, names[j]])
			prev = "w%d.%s" % [n, names[j]]
		if n > 2:
			link("w%d.e" % (n - 1), "w%d.c" % n)
	_lane[nd("s2", "w2.in", -12.28, 0.0, -9.9, "", 0.0)] = true
	link("pi.d15", "w2.in")
	link("w2.in", "w2.p")


# ------------------------------------------------------------------ the storeys, from the second
func _storeys() -> void:
	# II. the Left-hand Book
	way("s2", 0.0, [["s2.p", -9.5, -5.4], ["s2.a", -8.5, -1.2], ["s2.b", -8.5, 3.0], ["s2.c", -6.6, 8.6], ["s2.d", -1.7, 9.0], ["s2.e", 6.6, 9.0], ["s2.f", 6.8, 3.0], ["s2.g", 6.8, -3.4]], 0.7)
	way("s2", 0.0, [["s2.h", 0.0, -7.8]], 0.7)
	link("w2.p", "s2.p")
	way("s2", 0.0, [["s2.l", -2.6, -1.2]], 0.6)
	way("s2", 0.0, [["s2.r", 2.6, -1.2]], 0.6)
	link("s2.a", "s2.l")
	link("s2.g", "s2.r")
	way("s2", 0.0, [["s2.l1", -2.6, -7.0]], 0.6)
	way("s2", 0.0, [["s2.r1", 2.6, -7.0]], 0.6)
	way("s2", 0.0, [["s2.m", -2.4, 4.9]], 0.6)
	way("s2", 0.0, [["s2.q1", 7.15, -6.45], ["s2.q2", 9.1, -6.42], ["s2.q3", 9.25, -4.95]], 0.3)
	way("s2", 0.0, [["s2.k0", -9.6, 6.0], ["s2.k1", -9.6, 8.2, 0.5]], 0.1)
	for q: Array in [["s2.l", "s2.l1"], ["s2.l1", "s2.h"], ["s2.r", "s2.r1"], ["s2.r1", "s2.h"], ["s2.l", "s2.m"], ["s2.m", "s2.d"], ["s2.g", "s2.q1"], ["s2.b", "s2.k0"]]:
		link(q[0], q[1])
	room("s2", "the Left-hand Book", "s2", "s2.a")
	for j in 8:
		var q: Array = S2.SPOTS["forge"][j]
		spt("s2", "forge%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "write", {"pose": "sit", "h": 0.44, "node": "s2.l" if float(q[0]) < 0.0 else "s2.r"})
	var kp: Array = S2.SPOTS["keeper"]
	if kp[0] is Array:
		kp = kp[0]
	spt("s2", "keeper", V3(kp[0], kp[1], kp[2]), deg_to_rad(kp[3]), "write", {"pose": "kneel", "h": 0.0, "node": "s2.k1"})
	for j in (S2.SPOTS["read"] as Array).size():
		var q: Array = S2.SPOTS["read"][j]
		spt("s2", "read%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "read", {"node": ["s2.m", "s2.b", "s2.a", "s2.l1"][j]})
	for j in (S2.SPOTS["poles"] as Array).size():
		var q: Array = S2.SPOTS["poles"][j]
		spt("s2", "poles%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "dice", {"node": "s2.q3", "pose": "sit", "h": 0.42, "from": V3(8.95 + 0.62 * j, 0, -4.75)})
	for j in 8:
		var x: float = [-5.45, -3.05, 3.05, 5.45][j % 4]
		bed("s2", "s2.bed%d" % j, V3(x, 0.46 if j < 4 else 1.86, 11.0), PI * 0.5 if x > 0.0 else -PI * 0.5, "us", "s2.d" if x < 0.0 else "s2.e")
	bed("s2", "s2.keeper", V3(-8.9, 0.62, 9.95), PI * 0.5, "us", "s2.k1")
	box("s2", "kist", 2, KIST[0], KIST[1])
	# III. the Purse
	way("s3", 0.0, [["s3.p", -9.1, 9.0], ["s3.a", -8.3, 5.8], ["s3.b", -7.9, 0.2], ["s3.b1", -6.8, -2.7], ["s3.c", -6.2, -5.3], ["s3.d", 0.0, -5.4], ["s3.e", 7.3, -5.2]], 0.5)
	link("w3.p", "s3.p")
	way("s3", 0.0, [["s3.f", -4.7, 6.0], ["s3.g", 4.2, 5.8], ["s3.h", 8.6, 5.6], ["s3.h1", 8.75, 7.7]], 0.4)
	link("s3.a", "s3.f")
	nd("s3", "s3.k1", -4.75, 0.0, 7.4, "", 0.0)      # (up between the panels, on to where he sits, round the end of his table: behind the velvet nobody sees him go)
	nd("s3", "s3.k2", -4.95, 0.45, 8.35, "in", 0.0)
	nd("s3", "s3.k4", -5.55, 0.45, 8.85, "in", 0.0)
	link("s3.k1", "s3.k2")
	link("s3.k2", "s3.k4")
	nd("s3", "s3.k3", -5.5, 0.45, 9.45, "in", 0.0)      # (behind the veil, up steps of fifteen centimetres: no visitor gets there. He is seen all the same)
	link("s3.k4", "s3.k3")
	link("s3.f", "s3.k1")
	nd("s3", "s3.x", -8.6, 0.0, -7.4, "in", 0.0)
	link("s3.c", "s3.x")
	room("s3", "the Sixth of Everything", "s3", "s3.d")
	for j in 5:
		var q: Array = S3.SPOTS["count"][j]
		var k := "s3.y%d" % j
		nd("s3", k, float(q[0]) - 0.9, 0.262, -8.35, "in", 0.0)
		link("s3.x" if j == 0 else "s3.y%d" % (j - 1), k)
		spt("s3", "count%d" % j, V3(q[0], q[1], q[2]), 0.0, "count", {"pose": "kneel", "node": k})
	spt("s3", "purse", V3(-4.6, 0.45, 9.45), PI, "count", {"pose": "kneel", "node": "s3.k3"})
	for j in 2:      # what somebody has brought is put down before him
		spt("s3", "s3.see%d" % j, V3(-3.6 - 2.2 * j, 0, 6.75), PI * 0.02, "show", {"node": "s3.f"})
	for j in 2:
		var q: Array = S3.SPOTS["guard"][j]
		spt("s3", "s3.guard%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "guard")
	spt("s3", "s3.pledge", V3(-8.7, 0, -3.8), -PI * 0.5, "read")
	bed("s3", "s3.bed", V3(8.95, 0.06, 8.05), 0.0, "us", "s3.h1")
	box("s3", "chest", 3, CHEST_[0], CHEST_[1])
	# IV. the Kindnesses
	way("s4", 0.0, [["s4.p", 8.6, 8.3], ["s4.a", 5.1, 7.9], ["s4.a2", 4.5, 7.0], ["s4.b", 0.0, 6.95], ["s4.c", -6.3, 7.0], ["s4.d", -5.95, -0.4], ["s4.e", -6.4, -7.1], ["s4.f", 0.0, -7.1], ["s4.g", 7.0, -7.1], ["s4.h", 6.6, 0.0]], 0.7)
	link("w4.p", "s4.p")
	room("s4", "the Eight Kindnesses", "s4", "s4.d")
	for q: Array in [["s", 1.77], ["n", -1.77]]:      # up on the platform, by the three steps at either end of its front
		way("s4", 0.0, [["s4.%s0" % q[0], -6.55, q[1]]], 0.7)
		way("s4", S4.DECK, [["s4.%s1" % q[0], -7.42, q[1]]], 0.7)
		link("s4.d", "s4.%s0" % q[0])
		link("s4.%s0" % q[0], "s4.%s1" % q[0])
	spt("s4", "s4.host", V3(-8.30, S4.DECK, 1.28), PI, "pour", {"pose": "kneel", "node": "s4.s1"})
	for j in 2:
		var q: Array = S4.SPOTS["guests"][j]
		spt("s4", "s4.guest%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "drink", {"pose": "kneel", "node": "s4.n1"})
	spt("s4", "s4.still", V3(3.15, 0, 7.55), 0.0, "stir", {"node": "s4.b"})
	spt("s4", "s4.bench", V3(-0.4, 0, 8.15), 0.0, "grind", {"node": "s4.b"})
	for j in 4:
		var q: Array = S4.SPOTS["water"][j]
		spt("s4", "s4.water%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "pour")
	box("s4", "chest", 1, CHEST_[0], CHEST_[1])
	# V. the Borrowed Faces
	way("s5", 0.0, [["s5.p", 5.2, -8.1], ["s5.a", 0.0, -7.8], ["s5.b", -5.2, -7.5], ["s5.c", -5.0, 0.0], ["s5.d", -5.4, 6.9]], 0.6)
	way("s5", 0.0, [["s5.g", 5.2, 0.0], ["s5.f", 5.0, 7.2], ["s5.e", 0.6, 7.4]], 0.6)
	way("s5", 0.0, [["s5.q0", -7.3, -6.45], ["s5.q", -8.35, -7.1]], 0.0)
	link("s5.b", "s5.q0")
	link("w5.p", "s5.p")
	link("s5.p", "s5.g")
	link("s5.c", "s5.g")
	room("s5", "the Borrowed Faces", "s5", "s5.c")
	spt("s5", "tongue", V3(-7.6, 0, 7.05), 0.0, "work", {"node": "s5.d"})
	spt("s5", "s5.tailor", V3(-3.6, 0.45, 8.0), PI, "mend", {"pose": "kneel", "node": "s5.d"})      # (on his board, with his back to the wall)
	for j in 3:
		var q: Array = S5.SPOTS["glass"][j]
		spt("s5", "s5.glass%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "look", {"node": "s5.g"})
	for j in 2:
		var q: Array = S5.SPOTS["guests"][j]
		spt("s5", "s5.guest%d" % j, V3(q[0], q[1], q[2]), deg_to_rad(q[3]), "talk", {"node": "s5.q" if j == 0 else "s5.b"})      # (there is a screen between them: that is what it is for)
	spt("s5", "s5.beards", V3(0.8, 0, -8.05), PI, "work", {"node": "s5.a"})
	bed("s5", "s5.bed", V3(1.5, 0.06, 8.25), -PI * 0.5, "us", "s5.e")
	box("s5", "jar", 1, JAR[0], JAR[1])
	# VI. the twelve. They go round by the wall
	way("s6", 0.0, [["s6.p", -8.0, -7.95], ["s6.a", -3.6, -8.0], ["s6.b", 3.6, -8.0], ["s6.c", 7.6, -7.9]], 0.0)
	link("w6.p", "s6.p")
	way("s6", 0.0, [["s6.d", -8.0, 0.0], ["s6.e", -8.0, 7.95], ["s6.f", 0.0, 7.95], ["s6.g", 7.6, 7.95]], 0.0)
	link("s6.p", "s6.d")
	room("s6", "the Twelve", "s6", "s6.d")
	var sn := 0
	for q: Array in S6.SPOTS:
		spt("s6", "s6.%d" % sn, q[1], q[2], str(q[0]), {"pose": "kneel"} if str(q[0]) == "pray" else {})
		sn += 1
	for j in 12:
		var t: Transform3D = S6.man(j)
		var near: String = ["s6.c", "s6.b", "s6.a", "s6.p", "s6.d", "s6.d", "s6.g", "s6.g", "s6.e", "s6.f", "s6.f", "s6.g"][j]
		bed("s6", "net%d" % j, t.origin, t.basis.get_euler().y, "net", near)
	box("s6", "jar", 1, JAR[0], JAR[1])
	# VII. the one who has three voices
	way("s7", 0.0, [["s7.p", -7.5, 7.1], ["s7.a", -7.2, 3.6], ["s7.b", 0.0, 3.9], ["s7.c", 6.6, 3.7]], 0.6)
	link("w7.p", "s7.p")
	way("s7", 0.0, [["s7.d", -7.4, 0.2], ["s7.e", -7.4, -2.8], ["s7.e2", -6.8, -3.8], ["s7.f", -4.1, -3.85], ["s7.f2", -3.9, -5.9], ["s7.g", 3.0, -5.95], ["s7.h", 7.2, -5.95]], 0.2)
	link("s7.a", "s7.d")
	room("s7", "the Three Voices", "s7", "s7.b")
	nd("s7", "s7.f3", -4.05, 0.0, -3.24, "", 0.2)      # (along the veil: the book on its stand is in the straight way)
	link("s7.f", "s7.f3")
	spt("s7", "hand", V3(-2.7, 0, -3.28), PI, "speak", {"pose": "sit", "h": 0.47, "node": "s7.f3"})      # (on her stool, her back against the veil, three mouthpieces before her)
	spt("s7", "s7.ask", V3(0.0, 0.40, 2.4), PI, "bow", {"pose": "kneel", "node": "s7.b"})
	spt("s7", "s7.wait", V3(-5.7, 0, 6.4), 2.6, "watch", {"node": "s7.p"})
	bed("s7", "s7.bed", V3(4.0, 0.58, -7.55), -PI * 0.5, "us", "s7.g")
	box("s7", "jar", 1, JAR[0], JAR[1])
	# VIII. the white room
	way("s8", 0.0, [["s8.p", 7.0, 6.7], ["s8.a", 2.1, 6.75], ["s8.b", -2.1, 6.75], ["s8.c", -6.9, 6.7], ["s8.d", -7.0, 0.6], ["s8.e", -6.9, -6.2]], 0.3)
	_lane[nd("s7", "w7.o", 7.02, 7.5, 9.60, "", 0.0)] = true      # (their panels are in the lane's own wall, at the head of the flight)
	nd("s8", "s8.o", 7.02, 0.0, 8.10, "", 0.0)
	chain(["w7.h", "w7.o", "w7.e"])
	chain(["w7.o", "s8.o", "s8.p"])
	room("s8", "the white room", "s8", "s8.c")
	spt("s8", "s8.sweep", V3(-6.9, 0, 6.6), PI, "sweep", {"node": "s8.c", "path": [V3(-6.9, 0, 6.6), V3(-7.0, 0, 1.0), V3(-6.9, 0, -6.4), V3(-3.0, 0, -6.6)]})
	# IX. the table, and what is behind it
	nd("s9", "s9.p", 6.3, 0.0, -1.0, "", 0.0)
	_lane[nd("s8", "w8.o", 8.86, 5.5, -1.0, "", 0.0)] = true
	chain(["w8.h", "w8.o", "w8.e"])
	link("w8.o", "s9.p")
	way("s9", 0.0, [["s9.a", 4.3, -0.8], ["s9.a2", 4.6, -1.6], ["s9.b", 4.6, -3.0]], 0.0)      # (where the lacquer of the floor is worn through, and nowhere else)
	link("s9.p", "s9.a")
	way("s9", 0.0, [["s9.c", 4.3, 2.65], ["s9.c2", 4.3, 6.1], ["s9.d", -0.9, 6.1]], 0.0)
	link("s9.a", "s9.c")
	nd("s9", "s9.w", 5.6, 0.0, 2.65, "", 0.0)
	link("s9.c", "s9.w")
	room("s9", "the ninth storey", "s9", "s9.a")
	way("s9", 0.0, [["s9.e", -3.45, 6.05]], 0.0)
	link("s9.d", "s9.e")
	spt("s9", "s9.night", V3(-3.822, 0, 3.602), deg_to_rad(114.0), "preside", {"pose": "kneel", "h": 0.42, "node": "s9.e", "from": V3(-3.28, 0, 4.66)})      # (on the great seat, where by day there is a coat: bn_z_s9.gd, SEAT)
	spt("s9", "s9.round", V3(4.3, 0, -0.8), -PI * 0.5, "look", {"node": "s9.a", "rounds": 9, "path": [V3(4.3, 0, -0.8), V3(-4.3, 0, -0.8), V3(-5.72, 0, 1.1), V3(-5.76, 0, 4.5), V3(-4.7, 0, 6.1), V3(4.3, 0, 6.1), V3(4.3, 0, -0.8)]})      # (nine times, the left hand to the table; behind his own back)
	spt("s9", "s9.win", V3(5.9, 0, 2.65), PI * 0.5, "watch", {"node": "s9.w"})
	spt("s9", "s9.ask", V3(0.0, 0, 5.5), -2.02, "bow", {"node": "s9.d"})
	spt("s9", "s9.sit", V3(3.4, 0, -3.4), PI * 0.5, "think", {"pose": "kneel", "node": "s9.b"})
	bed("s9", "s9.bed", V3(4.87, 0.27, -5.75), PI, "us", "s9.b")
	box("s9", "jar", 1, POT[0], POT[1])


# ------------------------------------------------------------------ where they are when they are not here
func _away() -> void:
	var p := room("road.gone", "somewhere else", "gorge", "rd.gone", {"kind": "home", "outdoor": false})
	for j in 80:
		var i := spot(p, at("gorge", V3(125.0 + 1.2 * (j % 10), -24.0, 215.0 + 1.2 * floorf(j / 10.0))), 0.0, id("rd.gone"))
		(p["whats"] as Array).append({"name": "gone%d" % j, "do": "", "pose": "stand", "h": 0.0, "who": ""})
		S["gone%d" % j] = ["road.gone", i]


## faults of this file: a node nobody can come to, a spot on another, a bed twice. An empty list is a pass
func faults() -> Array:
	var out: Array = []
	var P: PackedVector3Array = walk.get("pos")
	var d: Dictionary = {}
	var adj: Array = walk.get("adj")
	var from := id("lo.m")
	var todo: Array = [from]
	d[from] = true
	while not todo.is_empty():
		var a: int = todo.pop_back()
		for e: Variant in adj[a]:
			var b: int = int(e["to"]) if e is Dictionary else (int(e[0]) if e is Array else int(e))
			if not d.has(b):
				d[b] = true
				todo.append(b)
	for n in P.size():
		if not d.has(n):
			out.append("no way to node %d %s %s" % [n, str(zone_of.get(n, "")), str(P[n].snappedf(0.1))])
	var all: Array = []
	for pid: String in order:
		var p: Dictionary = places[pid]
		for i in (p["spots"] as Array).size():
			if pid != "road.gone":
				var w: Dictionary = p["whats"][i]
				all.append([w.get("at", p["spots"][i]), str(w["name"])])      # (where he is in the end, not where he gets up from)
	for i in all.size():
		for j in range(i + 1, all.size()):
			if absf((all[i][0] as Vector3).y - (all[j][0] as Vector3).y) < 1.0 and (all[i][0] as Vector3).distance_to(all[j][0]) < 0.6:
				out.append("two in one place: %s, %s (%.2f m)" % [all[i][1], all[j][1], (all[i][0] as Vector3).distance_to(all[j][0])])
	for i in beds.size():
		for j in range(i + 1, beds.size()):
			if (beds[i]["at"] as Vector3).distance_to(beds[j]["at"]) < 0.55:
				out.append("two beds in one place: %s, %s" % [beds[i]["id"], beds[j]["id"]])
	return out
