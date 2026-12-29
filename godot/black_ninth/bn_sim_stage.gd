extends RefCounted
## WHAT THE HOUSE LOOKS LIKE WHILE SOMEBODY IS OUT OF IT. The rooms were built with everybody at home: twelve men in the nets of the sixth storey, all the hooks full,
## mules tied up in the yard at the hours of the week when there are some. Twice a second the sim is asked who is where, and what is not there is not shown:
##   the nets       a net whose man is up, or over the pass, hangs shut, with his blanket in it and his thread tied to it (bn_z_s6.gd made man and net in one piece:
##                  the net is drawn again without him); with more than half of them out the house says so (flag "nets.empty")
##   the wall       under each man's shelf his blacks and his sword, over it his face, on it a wick that he lights himself: gone, and out, while he is over the pass
##   the stools     the two with one leg by the pit, up while somebody hums on them, else on their sides
##   the hooks      what the raids have taken with them, great and small (the dojo's movers ArmsGreat and ArmsSmall)
##   the board      sixty-four tags, white for in and black for out (the Comb's, bn_z_quarters.gd: meta "out")
## And who has been stood in the way of for a while says so (`asked`); and what the house has to know of is called out: the horn, the drum, the gate's bell, the gong.

const Says := preload("res://black_ninth/bn_sim_says.gd")
const Week := preload("res://black_ninth/bn_sim_week.gd")
const S6 := preload("res://black_ninth/bn_z_s6.gd")

var sim: Node
var host: Node
var _t := 0.0
var _net := {}                           # i -> whether he is drawn in it
var _asked := -1000.0


func setup(p_sim: Node, p_host: Node) -> void:
	sim = p_sim
	host = p_host


func tick(dt: float) -> void:
	_ask()
	_t -= dt
	if _t > 0.0:
		return
	calls(0.5 - _t)
	_t = 0.5
	var out: Dictionary = sim.get("out")
	var zones: Dictionary = host.get("zones")
	if zones.has("dojo"):
		for q: Array in [["ArmsGreat", "great"], ["ArmsSmall", "small"]]:
			var n: Variant = (zones["dojo"] as Node3D).get_meta(q[0], null)
			if n is Node3D and (n as Node3D).visible == bool(out[q[1]]):
				(n as Node3D).visible = not bool(out[q[1]])
	if zones.has("quarters"):
		(zones["quarters"] as Node3D).set_meta("out", 24 if bool(out["great"]) else (8 if bool(out["small"]) else 0))
	if zones.has("deep") and (zones["deep"] as Node3D).has_meta("stools"):
		_stools((zones["deep"] as Node3D).get_meta("stools"))
	if zones.has("s9") and (zones["s9"] as Node3D).has_meta("lord"):
		_lord((zones["s9"] as Node3D).get_meta("lord"))
	if zones.has("s6") and (zones["s6"] as Node3D).has_meta("nets"):
		_nets(zones["s6"])


## the great seat of the ninth storey: a coat on a lath, but for an hour every night, when there is somebody in it
func _lord(coat: Node3D) -> void:
	var sits := false
	for c: Dictionary in sim.get("citizens"):
		sits = sits or (str(c["on"]) == "s9.night" and not bool(c["away"]) and float(sim.get("clock_min")) >= float(c["t1"]))
	if coat.visible == sits:
		coat.visible = not sits
		host.call("set_flag", "s9.sits", sits)


## the two who hum: whoever has come to his place has set his stool up and sits on it; when he goes he lays it down
func _stools(L: Array) -> void:
	var sits := [false, false]
	for c: Dictionary in sim.get("citizens"):
		var j: int = ["hum0", "hum1"].find(str(c["on"]))
		if j >= 0 and not bool(c["away"]) and float(sim.get("clock_min")) >= float(c["t1"]):
			sits[j] = true
	for j in L.size():
		var to: Transform3D = L[j][2] if sits[j] else L[j][1]
		if (L[j][0] as Node3D).transform != to:
			(L[j][0] as Node3D).transform = to


# ------------------------------------------------------------------ what one hears of it, from the bar to the ninth storey
## who is called out, by what, how many times, and how many seconds apart: when he comes to where the stair begins (z 216), or goes out through the gate (z 118).
## Nobody rings for whoever comes on Ṭyūsḍē night, for the Shadows, or on Sa'arḍē, when it is quiet
const STAIR_Z := 216.0
const GATE_Z := 118.0
const CALLS := [["rider", 0, "in", "horn", 2, 5.4], ["rider", 0, "out", "drum", 3, 1.6], ["smuggler", 0, "in", "bell", 1, 0.0], ["stranger", 0, "in", "bell", 1, 0.0], ["bashi", 0, "in", "bell", 1, 0.0]]
const FROM := {"horn": Vector3(-9.2, -11.4, 112.2), "bell": Vector3(4.5, -9.0, 126.0), "drum": Vector3(-20.0, -10.6, 101.0), "gong": Vector3(0.0, 4.0, 27.0)}
const DEAF := {"deep": 0.0, "s8": 0.12, "under": 0.35, "mouth": 0.5}      # how much of it comes through
const GONG_H := Week.TURN[0] - 0.25      # (the Turning: a quarter of an hour to be on one's mat)
var _ears: Array = []                    # [who is listened for, the row above, where he was]
var _then := -INF
var _due: Array = []                     # [seconds yet, what]


func calls(dt: float) -> void:
	var now: float = sim.get("clock_min")
	var on := now - _then < 4.0 and now >= _then      # (not when the clock was set)
	var turn := (floorf(now / 1440.0) * 24.0 + GONG_H) * 60.0
	if on and posmod(int(floorf(now / 1440.0)), 7) == 6 and now >= turn and _then < turn:
		_call("gong", 3, 4.0)
	_then = now
	if _ears.is_empty():
		for c: Dictionary in sim.get("citizens"):
			for q: Array in CALLS:
				if int(q[1]) == (Week.rider_no(str(c["role"]), int(c["k"])) if str(q[0]) == "rider" else (int(c["k"]) if str(q[0]) == str(c["role"]) else -1)):
					_ears.append([c, q, INF])
	for e: Array in _ears:
		var c: Dictionary = e[0]
		var q: Array = e[1]
		var z: float = INF if bool(c["away"]) else float(((c["cp"] as Dictionary)["pos3"] as Vector3).z)
		var was: float = e[2]
		if on and was != INF and z != INF and (was > STAIR_Z and z <= STAIR_Z if str(q[2]) == "in" else was < GATE_Z and z >= GATE_Z and bool((sim.get("out") as Dictionary)["great"])):
			_call(str(q[3]), int(q[4]), float(q[5]))
		e[2] = z
	for q: Array in _due.duplicate():
		q[0] = float(q[0]) - dt
		if float(q[0]) <= 0.0:
			_due.erase(q)
			_carry(str(q[1]))


func _call(cue: String, n: int, apart: float) -> void:
	for j in n:
		_due.append([apart * j, cue])


## (the players of the house's sound hear nothing that is ninety metres off: what is further than thirty is laid on the way to it, and is fainter)
func _carry(cue: String) -> void:
	var at: Vector3 = FROM[cue]
	var k := 1.0
	var eye: Vector3 = sim.get("viewer")
	if eye != Vector3.INF:
		var d := at - eye
		k = float(DEAF.get(str(host.call("zone_of", eye)), 1.0)) * clampf(60.0 / maxf(d.length(), 60.0), 0.35, 1.0)
		if d.length() > 30.0:
			at = eye + d.normalized() * 30.0
	if k > 0.02:
		host.call("sound", cue, at, k)


# ------------------------------------------------------------------ the sixth storey
func _nets(z: Node3D) -> void:
	var lies := {}
	var his: Array = z.get_meta("his", [])
	for c: Dictionary in sim.get("citizens"):
		if str(c["role"]) == "shadow":
			if int(c["k"]) < his.size() and bool((his[int(c["k"])] as Dictionary)["home"]) == bool(c["away"]):      # (his face, his blacks and his wick by the wall)
				S6.at_home(z, int(c["k"]), not bool(c["away"]))
			lies[int(c["k"])] = str(c["act"]) == "SLEEP" and not bool(c["away"]) and float(sim.get("clock_min")) >= float(c["t1"])
	var st: Dictionary = z.get_meta("nets")
	var few := lies.values().count(false) > 6
	if bool(host.call("has", "nets.empty")) != few:
		host.call("set_flag", "nets.empty", few)
	for q: Array in st["nets"]:
		var i: int = q[2]
		var there: bool = lies.get(i, true)
		if _net.get(i, true) == there:
			continue
		_net[i] = there
		(st["tie"] as Callable).call(i, there)
		for c: Node in (q[0] as Node3D).find_children("P_*", "MultiMeshInstance3D", true, false):
			var m := c as MultiMeshInstance3D
			if not str(m.name).begins_with("P_sc_sleeper"):
				m.visible = there != str(m.name).begins_with("P_slack6")
				continue
			if not m.has_meta("full"):
				m.set_meta("full", m.multimesh.mesh)
				m.set_meta("bare", bare(m.multimesh.mesh, z.get("mats")))
			var b: Variant = m.get_meta("bare")
			m.visible = there or b != null
			if there or b != null:
				m.multimesh.mesh = m.get_meta("full") if there else b
			m.transform = Transform3D.IDENTITY if there else S6.shut()


## of a man in a net, the net
static func bare(m: Mesh, mats: Object) -> ArrayMesh:
	var net: Material = mats.call("mat", "s.net")
	var out := ArrayMesh.new()
	for i in m.get_surface_count():
		if m.surface_get_material(i) != net:
			continue
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(i))
		out.surface_set_material(out.get_surface_count() - 1, net)
	return out if out.get_surface_count() > 0 else null


# ------------------------------------------------------------------ "if you would"
func _ask() -> void:
	var L: Array = sim.get("asked")
	if L.is_empty():
		return
	var c: Dictionary = L.pop_front()
	var t := Time.get_ticks_msec() * 0.001
	if t - _asked < 12.0 or bool(c["away"]):
		return
	_asked = t
	var a: Array = Says.ask(c)
	host.call("toast", a[0], a[1], 4.0)
