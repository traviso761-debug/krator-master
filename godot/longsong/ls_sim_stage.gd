extends RefCounted
## WHAT THE ROOMS SHOW OF WHO IS OUT OF THEM (last of the residents' files; the people themselves are drawn by ls_folk.gd). Three things, each of them out of the sim:
##   the Assembly   a felt cloak stands upright on the cushion of whoever has gone to work and left it there, and is gone when they sit in it: five hundred of them in an
##                  empty hall, all looking at the glass
##   the road       the carts of a Manḍē, with as many sacks on them as there are still on them, up the road, in the line before the scales and beside the wall where they
##                  are put; and the beasts before them, and the caravan's and the Sultan's, two to a drover, where the project's rigged yak is really there
##                  (data/vehicles/fauna_rigged.glb: a checkout without its large files has a pointer in its place, and then the shafts are held by the two who lead)
##   the doors      which of the Sleeping House's hundred and eight have somebody awake behind them: left as the zone's meta "lit", a byte a door, for its lamps to ask
## ... and what is heard: the clapper, the horns, the gong and the reader's bell, when somebody stands there and sounds them.
## The host makes one, calls setup(sim, host) once and tick(dt) every frame. Nothing here is asked by the sim, and nothing is done for a zone that is not shown.
const Kit := preload("res://sanctum/sn_kit.gd")
const YAK := "res://data/vehicles/fauna_rigged.glb"
const SPAWNER := "res://krator/caravan_spawner.gd"
const SACK := 50.0
const LAYERS := 12                 # sacks a cart holds, four to a layer
const WHEEL_R := 0.62
const YOKE := 2.3                  # metres from the middle of a cart to the middle of the beast before it

var sim: Node
var host: Node
var mats: Object
var plan: RefCounted
var G: RefCounted
var _t := 0.0
var _cloaks: Array = []            # [MultiMesh, seats, owners, places, what was shown last]
var _body: MultiMesh
var _wheels: MultiMesh
var _sacks: MultiMesh
var _rolled := {}                  # cart -> [where it was, how far it has rolled, radians]
var _herd: Node3D
var _beasts := {}                  # "cart:3" or "drover-7:0" -> the spawner's record
var _spawner: Node3D
var _doors: Array = []             # door of the Sleeping House -> who sleeps behind it
var _all: Array = []               # the same doors as their builder has them (ls_z_cells.gd, doors())
var _cells: GDScript
var _heard := {}                   # who has sounded what they stand there for, "person|from which minute"
var _due: Array = []               # [in how many seconds, cue, where, how loud]
var _min := -1.0                   # the minute it was
var _bells := 0


func setup(p_sim: Node, p_host: Node) -> void:
	sim = p_sim
	host = p_host
	if sim == null or host == null:
		return
	mats = host.get("mats")
	plan = sim.get("P")
	G = sim.get("G")
	var zones: Dictionary = host.get("zones")
	if mats == null or plan == null:
		return
	if zones.has("assembly"):
		_hall(zones["assembly"])
	if zones.has("front") and G != null:
		_road(zones["front"])
	if zones.has("cells"):
		_sleepers()
	tick(1.0)


func tick(dt: float) -> void:
	if sim == null or host == null:
		return
	_t -= dt
	var now := _t <= 0.0
	if now:
		_t = 0.4
		var seen := {}
		for id: String in host.get("zones"):
			if _shown(id):
				seen[id] = true
		sim.set("shown", seen)      # (who is in one of these is moved every frame, though the eye is in another)
		if _shown("assembly"):
			_lay_cloaks()
		if _shown("cells"):
			_light_doors()
		_calls()
	for j in range(_due.size() - 1, -1, -1):
		var q: Array = _due[j]
		q[0] = float(q[0]) - dt
		if float(q[0]) <= 0.0:
			if q[1] == "":
				_wake_the_lamps()
			else:
				host.call("sound", q[1], q[2], q[3])
			_due.remove_at(j)
	if _body != null and _shown("front"):
		_drive(dt)


func _shown(id: String) -> bool:
	var z: Node3D = (host.get("zones") as Dictionary).get(id)
	return z != null and z.visible


# ------------------------------------------------------------------ drawing many of a thing
func _mesh(k: Kit, name_: String) -> ArrayMesh:
	var p: Kit = k.parts[name_]
	return Kit._mesh(p, mats, p.bufs.keys(), true)


func _many(z: Node3D, nm: String, mesh: Mesh, n: int, box: AABB) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = n
	mm.visible_instance_count = 0
	mm.custom_aabb = box
	var mi := MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.set_meta("moves", true)
	mi.transform = z.transform.affine_inverse()      # (all of this is reckoned in the house's own metres)
	z.add_child(mi)
	return mm


# ------------------------------------------------------------------ the cloaks
## a cloak of felt that stands by itself on the cushion it was taken off on (part): its hem at y 0, its opening to +z, and dark inside
static func cloak(k: Kit, key: String) -> String:
	var nm := "cloak_" + key
	var p := k.part(nm)
	const N := 20
	var rows: Array = []
	for q: Array in [[0.0, 0.315, 0.250, 0.10], [0.14, 0.290, 0.225, 0.12], [0.30, 0.255, 0.185, 0.09], [0.42, 0.205, 0.135, 0.04], [0.485, 0.130, 0.095, 0.0], [0.520, 0.098, 0.082, 0.0]]:
		rows.append(_ring(N, q))
	p.sheet(key, rows, true, -1.0, false, true)
	var lining: Array = []
	for q: Array in [[0.520, 0.098, 0.082, 0.0], [0.508, 0.080, 0.066, 0.0], [0.400, 0.052, 0.044, 0.0]]:
		lining.append(_ring(N, q))
	p.sheet("c.dark", lining, true, -1.0, false, true)
	# the two edges it closes with, one over the other
	var edge := PackedVector3Array()
	for q: Array in [[0.004, 0.250], [0.14, 0.225], [0.30, 0.185], [0.42, 0.135], [0.485, 0.095], [0.518, 0.080]]:
		edge.append(Vector3(0.02 + 0.03 * float(q[0]), q[0], float(q[1]) - 0.07 * float(q[0]) + 0.004))
	p.tube("c.dark", edge, 0.007, 4)
	return nm


## q: [height, half its width, half its depth, how deep its folds are]
static func _ring(n: int, q: Array) -> PackedVector3Array:
	var row := PackedVector3Array()
	for j in n + 1:
		var a := TAU * j / n
		var f := 1.0 + float(q[3]) * sin(a * 5.0 + float(q[0]) * 2.0 + 0.4)
		row.append(Vector3(cos(a) * float(q[1]) * f, q[0], sin(a) * float(q[2]) * f - 0.07 * float(q[0])))
	return row


func _hall(z: Node3D) -> void:
	var k := Kit.new()
	var places: Dictionary = plan.get("places")
	var at: PackedVector3Array = plan.get("s_at")
	var hh: PackedFloat32Array = plan.get("s_h")
	var had := {}
	var rows := {}      # stuff -> [seats, owners]
	for c: Dictionary in sim.get("citizens"):
		var row: String = c.get("row", "")
		var n: int = c["cushion"]
		if n < 0 or not row in ["cushion", "cushion.n", "bench.e"] or not places.has(row):
			continue
		var ss: PackedInt32Array = places[row]["seats"]
		if n >= ss.size() or had.has(ss[n]) or float(sim.call("_h", c["i"], 91)) > 0.72:      # (the others have theirs on, or never had one)
			continue
		had[ss[n]] = true
		var key: String = "c.saff" if row == "cushion.n" else ("c.wool" if float(sim.call("_h", c["i"], 92)) < 0.10 else "c.maro")
		if not rows.has(key):
			rows[key] = [PackedInt32Array(), PackedInt32Array()]
		var q: Array = rows[key]
		var s: PackedInt32Array = q[0]
		var w: PackedInt32Array = q[1]
		s.append(ss[n])
		w.append(int(c["i"]))
		q[0] = s
		q[1] = w
	for key: String in rows:
		var s: PackedInt32Array = rows[key][0]
		var w: PackedInt32Array = rows[key][1]
		var xf: Array = []
		var box := AABB(at[s[0]], Vector3.ZERO)
		for j in s.size():
			var h := func(q: int) -> float: return float(sim.call("_h", w[j], q))
			var b := Basis(Vector3.UP, float((plan.get("s_yaw") as PackedFloat32Array)[s[j]]) + 0.5 * (float(h.call(93)) - 0.5)) * Basis(Vector3.RIGHT, 0.10 * (float(h.call(94)) - 0.6)) * Basis(Vector3.BACK, 0.12 * (float(h.call(95)) - 0.5))
			var p := at[s[j]] + Vector3(0, hh[s[j]] + 0.004, 0)
			xf.append(Transform3D(b.scaled(Vector3(0.92 + 0.16 * float(h.call(96)), 0.84 + 0.26 * float(h.call(97)), 0.92 + 0.16 * float(h.call(98)))), p))
			box = box.expand(p)
		_cloaks.append([_many(z, "Cloaks_" + key.replace(".", "_"), _mesh(k, cloak(k, key)), s.size(), box.grow(0.8)), s, w, xf, -1])


func _lay_cloaks() -> void:
	var taken: PackedInt32Array = sim.get("_taken")
	var people: Array = sim.get("citizens")
	for q: Array in _cloaks:
		var s: PackedInt32Array = q[1]
		var w: PackedInt32Array = q[2]
		var there := PackedInt32Array()
		var sum := 17
		for j in s.size():
			var o := taken[s[j]]
			if (o >= 0 and int(people[o]["st"]) == 0) or bool(people[w[j]]["away"]):
				continue
			there.append(j)
			sum = (sum * 31 + j) & 0x7FFFFFFF
		if sum == int(q[4]):
			continue
		q[4] = sum
		var mm: MultiMesh = q[0]
		for n in there.size():
			mm.set_instance_transform(n, (q[3] as Array)[there[n]])
		mm.visible_instance_count = there.size()


# ------------------------------------------------------------------ the road
## a hill cart of two wheels (part): the ground at y 0, the axle over the origin, the beast to +z
static func cart(k: Kit) -> String:
	var p := k.part("hill_cart")
	for j in 5:
		var x := -0.50 + 0.2 * j
		p.bx("m.plank", x + 0.004, 0.760, -0.98 - 0.02 * (j % 2), x + 0.196, 0.794, 0.88, 0.004)
	for z: float in [-0.80, 0.0, 0.70]:
		p.bx("m.timb", -0.53, 0.700, z - 0.045, 0.53, 0.760, z + 0.045, 0.006)
	for s: float in [-1.0, 1.0]:
		p.tube("m.timb", Kit.bend(PackedVector3Array([Vector3(s * 0.44, 0.672, -0.98), Vector3(s * 0.44, 0.672, 0.95), Vector3(s * 0.41, 0.82, 1.80), Vector3(s * 0.37, 0.98, 2.72)]), 0.25, 4), 0.034, 8, true)
		for z: float in [-0.92, -0.34, 0.26, 0.80]:
			p.bx("m.timb", s * 0.505 - 0.02, 0.70, z - 0.024, s * 0.505 + 0.02, 1.20, z + 0.024, 0.004)
		for y: float in [0.90, 1.08]:
			p.bx("m.plank", minf(s * 0.525, s * 0.547), y, -0.98, maxf(s * 0.525, s * 0.547), y + 0.09, 0.86, 0.003)
		p.lathe_z("m.rope", Vector3(s * 0.37, 0.98, 2.64), 0.050, 0.06, 10, true)
	for z: float in [-0.965, 0.845]:
		p.bx("m.plank", -0.50, 0.84, z - 0.011, 0.50, 0.93, z + 0.011, 0.003)
	p.tube("m.timb", Kit.bend(PackedVector3Array([Vector3(-0.58, 0.97, 2.72), Vector3(-0.22, 1.07, 2.72), Vector3(0.22, 1.07, 2.72), Vector3(0.58, 0.97, 2.72)]), 0.12, 4), 0.042, 8, true)
	p.tube("m.iron", PackedVector3Array([Vector3(-0.82, WHEEL_R, 0), Vector3(0.82, WHEEL_R, 0)]), 0.026, 8, true)
	p.bx("m.timb", -0.62, WHEEL_R - 0.05, -0.05, 0.62, WHEEL_R + 0.05, 0.05, 0.008)
	p.tube("m.timb", PackedVector3Array([Vector3(0.30, 0.80, 1.70), Vector3(0.30, 0.22, 1.46)]), 0.020, 6, true)      # (the leg it is propped on; it hangs while they go)
	return "hill_cart"


## ... and its wheel (part): the axle along x, ten spokes, an iron tyre
static func wheel(k: Kit) -> String:
	var p := k.part("hill_wheel")
	var on := Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO)
	p.push(on)
	p.lathe("m.timb", PackedVector2Array([Vector2(0.535, -0.034), Vector2(0.608, -0.034), Vector2(0.608, 0.034), Vector2(0.535, 0.034), Vector2(0.535, -0.034)]), 30)
	p.lathe("m.iron", PackedVector2Array([Vector2(0.606, -0.031), Vector2(WHEEL_R, -0.031), Vector2(WHEEL_R, 0.031), Vector2(0.606, 0.031)]), 30)
	p.lathe("m.timb", PackedVector2Array([Vector2(0.0, -0.105), Vector2(0.058, -0.105), Vector2(0.088, -0.035), Vector2(0.088, 0.035), Vector2(0.058, 0.105), Vector2(0.0, 0.105)]), 12)
	for j in 10:
		p.push(Transform3D(Basis(Vector3.UP, TAU * j / 10.0), Vector3.ZERO))
		p.bx("m.timb", 0.075, -0.016, -0.021, 0.545, 0.016, 0.021, 0.004)
		p.pop()
	p.pop()
	return "hill_wheel"


## a sack of fifty kilograms that lies on its side, across a cart (part): its underside at y 0
static func sack(k: Kit) -> String:
	var p := k.part("hill_sack")
	var rows: Array = []
	for q: Array in [[-0.47, 0.030, 0.026], [-0.43, 0.070, 0.045], [-0.38, 0.150, 0.078], [-0.24, 0.208, 0.102], [0.0, 0.214, 0.108], [0.24, 0.206, 0.102], [0.38, 0.150, 0.078], [0.44, 0.040, 0.026]]:
		var row := PackedVector3Array()
		for j in 13:
			var a := TAU * j / 12.0
			row.append(Vector3(q[0], 0.108 + maxf(-0.100, sin(a) * float(q[2])), cos(a) * float(q[1])))
		rows.append(row)
	p.sheet("c.wool", rows, true, -1.0, false, true)
	return "hill_sack"


func _road(z: Node3D) -> void:
	var k := Kit.new()
	var box := AABB(Vector3(-90, -12, -270), Vector3(180, 20, 300))
	var n := maxi(12, (G.get("carts") as Array).size())
	_body = _many(z, "Carts", _mesh(k, cart(k)), n, box)
	_wheels = _many(z, "CartWheels", _mesh(k, wheel(k)), n * 2, box)
	_sacks = _many(z, "CartSacks", _mesh(k, sack(k)), n * LAYERS, box)
	if _is_there(YAK) and ResourceLoader.exists(SPAWNER):
		_herd = Node3D.new()
		_herd.name = "Beasts"
		_herd.transform = z.transform.affine_inverse()
		z.add_child(_herd)
		_spawner = (load(SPAWNER) as GDScript).call("make")
		_herd.add_child(_spawner)


## a large file that is only a pointer to one is a hundred and thirty bytes
static func _is_there(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	return f != null and f.get_length() > 4096


func _drive(dt: float) -> void:
	var eye: Vector3 = sim.get("eye")
	var n := 0
	var ns := 0
	var led := {}
	for t: Dictionary in G.get("carts"):
		if t["state"] in ["home", "gone"]:
			continue
		var at: Array = G.call("cart_at", t)
		var p: Vector3 = at[0]
		var yaw: float = at[1]
		var id: String = t["id"]
		var was: Array = _rolled.get(id, [p, 0.0, yaw])
		var d := (was[0] as Vector3).distance_to(p)
		var turn := wrapf(yaw - float(was[2]), -PI, PI)
		if d < 3.0:      # (it comes round a corner as a cart does, not all at once)
			yaw = float(was[2]) + clampf(turn, -dt * 1.6, dt * 1.6)
		_rolled[id] = [p, fposmod(float(was[1]) + (d / WHEEL_R if d < 3.0 else 0.0), TAU), yaw]
		var x := Transform3D(Basis(Vector3.UP, yaw), p)
		_body.set_instance_transform(n, x)
		for s: float in [-1.0, 1.0]:
			_wheels.set_instance_transform(n * 2 + (0 if s < 0.0 else 1), x * Transform3D(Basis(Vector3.RIGHT, float((_rolled[id] as Array)[1])), Vector3(s * 0.70, WHEEL_R, 0)))
		n += 1
		var kg := 0.0
		var st: Dictionary = (G.get("stores") as Dictionary).get(id, {}).get("stock", {})
		for g: String in st:
			kg += float(st[g])
		for j in mini(LAYERS, ceili(kg / SACK - 0.02)):
			var h: float = sim.call("_h", j + 7, int(t["n"]))
			_sacks.set_instance_transform(ns, x * Transform3D(Basis(Vector3.UP, 0.10 * (h - 0.5) + (PI if h > 0.5 else 0.0)), Vector3(0.05 * (h - 0.5), 0.796 + 0.196 * (j / 4), -0.73 + 0.44 * (j % 4) + 0.08 * ((j / 4) % 2))))
			ns += 1
		if _spawner != null:
			led[id] = [x * Vector3(0, 0, YOKE), yaw, d / maxf(dt, 0.001) if d < 3.0 else 0.0, "Slot_Tack_Oidong"]
	_body.visible_instance_count = n
	_wheels.visible_instance_count = n * 2
	_sacks.visible_instance_count = ns
	if _spawner == null:
		return
	for c: Dictionary in sim.get("citizens"):
		if not c["calling"] in ["drover", "beast leader"] or int(c["st"]) != 1 or bool(c["hid"]) or not bool(c["in_file"]):
			continue
		for e in 2:
			var q: Array = sim.call("trail", c, 3.2 + 5.8 * e, c["at"])
			var id := "%s:%d" % [c["id"], e]
			var was: Array = _rolled.get(id, [q[0], 0.0, q[1]])
			var d := (was[0] as Vector3).distance_to(q[0])
			_rolled[id] = [q[0], 0.0, q[1]]
			led[id] = [q[0], q[1], d / maxf(dt, 0.001) if d < 3.0 else 0.0, "Slot_Tack_XanaduSilkTea" if c["calling"] == "beast leader" else "Slot_Tack_Oidong"]
	for id: String in _beasts.keys():
		if not led.has(id):
			((_beasts[id] as Dictionary)["root"] as Node3D).queue_free()
			_beasts.erase(id)
	for id: String in led:
		var q: Array = led[id]
		if not _beasts.has(id):
			if _beasts.size() - led.size() > 60:
				continue
			var b: Dictionary = _spawner.call("spawn_fauna", "yak", [q[3]])
			if b.is_empty():
				_spawner.queue_free()
				_spawner = null
				return
			_herd.add_child(b["root"])
			_beasts[id] = b
		var b2: Dictionary = _beasts[id]
		(b2["root"] as Node3D).transform = Transform3D(Basis(Vector3.UP, float(q[1])), q[0])
		if not eye.is_finite() or eye.distance_to(q[0]) < 140.0:
			_spawner.call("_advance_beast_anim", b2, q[2], dt)


# ------------------------------------------------------------------ the doors
func _sleepers() -> void:
	_cells = load("res://longsong/ls_z_cells.gd") as GDScript
	var all: Array = _cells.call("doors")
	_all = all
	var of := {}
	for j in all.size():
		var d: Dictionary = all[j]
		of["%d|%d|%d" % [int(d["t"]), int(d["s"]), int(d["n"])]] = j
		_doors.append(PackedInt32Array())
	var mine: Array = plan.get("doors")
	for c: Dictionary in sim.get("citizens"):
		if int(c.get("door", -1)) < 0 or int(c["door"]) >= mine.size():
			continue
		var q: Dictionary = mine[int(c["door"])]
		var j: int = of.get("%d|%d|%d" % [int(q["tier"]), int(q["side"]), int(q["n"])], -1)
		if j >= 0:
			var row: PackedInt32Array = _doors[j]
			row.append(int(c["i"]))
			_doors[j] = row


## a door is awake while somebody is behind it who has not lain down yet, or is getting up
func _light_doors() -> void:
	var z: Node3D = (host.get("zones") as Dictionary)["cells"]
	var m: float = sim.get("clock_min")
	var people: Array = sim.get("citizens")
	var lit := PackedByteArray()
	lit.resize(_doors.size())
	var dark: bool = host.call("in_the_dark")
	for j in _doors.size():
		if _all[j]["id"] == "c2" or (dark and bool(_cells.call("awake", _all[j], fposmod(m, 1440.0) / 60.0, true))):      # (one never goes out; and in the Dark there are more)
			lit[j] = 1
			continue
		for i: int in _doors[j]:
			var c: Dictionary = people[i]
			if int(c["st"]) != 0 or not bool(c["hid"]) or bool(c["away"]) or bool(c["ward"]):
				continue
			var b: Array = c["cur"]
			var late := 6.0 + 30.0 * pow(float(sim.call("_h", i, int(m) / 1440, 41)), 2.0)
			if c["act"] != "SLEEP" or m - float(c["t1"]) < late or float(b[1]) - m < 9.0:
				lit[j] = 1
				break
	z.set_meta("lit", lit)


# ------------------------------------------------------------------ what is heard
## Nothing here goes by a clock: the clapper is heard where whoever has it that week stands, wood on wood, three and three, first on the board in the lobby (after the last
## stroke the lamps over the doors go on, one after another along the street) and then going along; on Tarsḍē there is a cloth round the mallet; the horns when there are two at them (one,
## and then, after some thought, the other); the gong when somebody has gone up to it. A house without ls_audio.gd says nothing
const BOARD := Vector3(28.22, 41.39, 89.33)                # (ls_z_cells.gd, BOARD and HIT)
const BEAT := [0.40, 0.95, 1.50, 2.70, 3.25, 3.80]         # (the same, BEAT)
const SOUNDS := {
	"the clapper": ["clack", [0.0, 0.34, 0.68, 1.7, 2.04, 2.38], 0.8],
	"the horns": ["horn", [0.0], 1.0],
	"the gong": ["gong", [0.0], 1.0],
}

func _calls() -> void:
	var m: float = sim.get("clock_min")
	var on := _min >= 0.0 and m >= _min and m - _min < 6.0
	_min = m
	var rung := int((sim.get("metrics") as Dictionary).get("bells", 0))
	if not on:      # (a skip: what was about to be heard was heard by somebody else)
		_due.clear()
		_heard.clear()
		_bells = rung
		return
	if rung > _bells:
		_bells = rung
		var r: PackedInt32Array = ((plan.get("places") as Dictionary)["table.read"] as Dictionary)["seats"]
		_due.append([0.0, "bell", (plan.get("s_at") as PackedVector3Array)[r[0]] + Vector3(0, 1.1, 0), 0.7])
	var h := fposmod(m, 1440.0)
	_drum(m, h)
	if h < 258.0 or (h > 306.0 and h < 700.0) or (h > 726.0 and h < 812.0) or (h > 876.0 and h < 1120.0) or h > 1148.0:
		return
	var people: Array = sim.get("citizens")
	for calling: String in ["sweeper", "horn player"]:
		for i: int in (plan.get("by_calling") as Dictionary).get(calling, []):
			var c: Dictionary = people[i]
			var b: Array = c["cur"]
			if int(c["st"]) != 0 or not SOUNDS.has(b[8]):
				continue
			var id := "%d|%d" % [i, int(b[0])]
			if _heard.has(id) or m < float(b[0]) + _after(b, c):
				continue
			_heard[id] = true
			var q: Array = SOUNDS[b[8]]
			var soft: bool = b[8] == "the clapper" and int(m / 1440.0) % 7 == 3
			if b[2] == "cel.board":
				for t: float in BEAT:
					_due.append([t, "cloth" if soft else "wood", BOARD, 0.3 if soft else 1.0])
				_due.append([float(BEAT[5]) + 0.01, "", BOARD, 0.0])
				continue
			if soft:
				q = ["cloth", q[1], 0.2]
			for t: float in q[1]:
				_due.append([t, q[0], (c["at"] as Vector3) + Vector3(0, 1.2, 0), q[2]])


## Vensḍē, two until four: while one of the masters stands at the drum it goes slowly, and three strokes close together say that something else begins (ls_avenue.gd draws it)
const DRUM := Vector3(-79.5, 1.25, -57.1)
var _stroke := -1
func _drum(m: float, h: float) -> void:
	if h < 840.0 or h > 958.0 or int(m / 1440.0) % 7 != 2:
		return
	var n := int((h - 840.0) / 1.5)
	if n == _stroke:
		return
	_stroke = n
	for i: int in (plan.get("by_role") as Dictionary)["master"]:
		var c: Dictionary = (sim.get("citizens") as Array)[i]
		if int(c["st"]) == 0 and (c["cur"] as Array)[8] == "the drum":
			for t: float in ([0.0, 0.42, 0.84] if n % 10 == 0 else [0.0]):
				_due.append([t, "drum", DRUM, 0.9])


## the wave the builder of the Sleeping House starts when somebody strikes the board
func _wake_the_lamps() -> void:
	var z: Node3D = (host.get("zones") as Dictionary).get("cells")
	if z != null and z.has_meta("wave"):
		(z.get_meta("wave") as Dictionary)["t"] = 0.0


## how long somebody stands there before it is time: the gong at noon to the minute, the horns two minutes before an office begins, and the second a little after the first
func _after(b: Array, c: Dictionary) -> float:
	match b[8]:
		"the gong":
			return 720.0 - fposmod(float(b[0]), 1440.0)
		"the clapper":      # (half past four at the first of its three stops)
			return 7.0 if fposmod(float(b[0]), 1440.0) < 268.0 else 0.5
		"the horns":
			var second: float = 1.3 if int(b[7]) == 1 else 0.0
			return (13.0 if b[2] == "horns" else 2.0) + second
	return 0.0
