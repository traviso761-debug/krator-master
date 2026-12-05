extends Node
## Training equipment (the owner, 2026-12-04: "training equipment for each stat ... tested in the party yard", then a gym
## by Longsong's dojo): one station per skill a character grows (krator/kprogress.gd), as data/game/training.json lists
## them, each drawn here Godot-native from core/materials library sets on the vessel triplanar shader (object space: a
## turning arm's grain turns with it), and worked by the party as a thing of kind "train" (KParty.kind_hooks).
## A click on a station sends the first selected to it; there she works it a rep at a time (rep_s), each rep a use of its
## skill at KProgress.use (the Kenshi rule against her own skill), none past its cap: she is told when it has nothing
## more to teach her. A 'place' station is worked where she stands, facing it (its clips in turn); a 'lane' is walked
## (sneaking) or run end to end. Any other order takes her off it.
##   var tr := KTraining.new(); add_child(tr); tr.setup(party, root3d)
##   tr.add(station_id, at, yaw, on_floor) -> the party's thing id (on_floor: `at.y` is the floor, not the ground)
##   tr.step(dt) (the host's frame)          tr.begin(m, id) (one walked by hand, by E: a lane walks her, a key stops it)
##   KTraining.build(form) -> Node3D (a station's model alone: the dojo's gym, a sheet)
## Station frame: metres, the origin on the ground at its middle, the trainee on its +z side facing -z.

const KProgress := preload("res://krator/kprogress.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const Ferry := preload("res://krator/xa_longtail_ferry.gd")      # its library texture loader (_lib_tex, _mean_of)
const SHADER := preload("res://shaders/vessel_triplanar.gdshader")
const DATA := "res://data/game/training.json"

## name -> [library set, tile metres, tint (hex, -1 none), tint weight, metallic]
const MATS := {
	"timber": ["wood.timber", 1.2, -1, 0.0, 0.0],
	"beam": ["wood.beam", 1.4, -1, 0.0, 0.0],
	"endgrain": ["wood.endgrain", 0.5, -1, 0.0, 0.0],
	"rope": ["fibre.rope", 0.35, -1, 0.0, 0.0],
	"straw": ["straw.plaited", 0.6, 0xd2b46a, 0.9, 0.0],   # the set is grey (154,154,154): tinted to straw
	"bedding": ["straw.bedding", 0.8, -1, 0.0, 0.0],
	"leather": ["hide.leather009", 0.6, -1, 0.0, 0.0],
	"canvas": ["cloth.canvas", 0.8, 0xd8ccb0, 0.8, 0.0],
	"canvas_white": ["cloth.canvas", 0.8, 0xf2ede2, 1.0, 0.0],
	"canvas_black": ["cloth.canvas", 0.8, 0x1c1a18, 1.0, 0.0],
	"canvas_gold": ["cloth.canvas", 0.8, 0xe0b040, 1.0, 0.0],
	"red": ["wood.lacquer.crimson", 0.8, -1, 0.0, 0.0],
	"felt_red": ["cloth.felt", 0.5, 0x8a2a20, 1.0, 0.0],
	"granite": ["rock.granite.tor", 0.8, -1, 0.0, 0.0],
	"stone": ["stone.cut", 1.4, -1, 0.0, 0.0],
	"iron": ["metal.iron.pitted", 0.6, -1, 0.0, 0.6],
	"bronze": ["metal.bronze", 0.5, -1, 0.0, 0.8],
	"gravel": ["ground.gravel042", 1.2, -1, 0.0, 0.0],
	"sand": ["ground.park_sand", 0.8, -1, 0.0, 0.0],
	"earth": ["ground.dirt", 2.0, -1, 0.0, 0.0],
}

signal trained(m: Node3D, skill: String, points: float, value: float)
signal said(text: String)

static var _mats := {}
static var _stations: Dictionary = {}

var party: Node3D = null
var root3d: Node3D = null
var things := {}                     # the party's thing id -> {station, node}
var trainees := {}                   # member -> {id, t, rep, clip, leg}
var time := 0.0
var hand_moving: Callable = Callable()  # one walked by hand pressing to move (stops a lane she was walked along)


## the registry's growth.training (the Sim master cd64f8077, the owner's ruling 2026-12-04: training is 0.2-0.4 of real use,
## k 0.3; capped at half the max skill, 50, tapered 1 - (skill/cap)^2 before it): a station's points a rep are per_s x its
## rep_s, x the taper (KProgress.train); its cap the registry's (caps by station: the gong 35)
static var TR: Dictionary = KGamePace.read("growth.training", {"k": 0.3, "ref_skill": 10.0, "per_s": 0.0001776, "cap": 50.0, "taper": "1 - (skill/cap)^2", "caps": {"drill_gong": 35.0}})


static func base_of(s: Dictionary) -> float:
	return float(TR.get("per_s", 0.0001776)) * float(s.get("rep_s", 3.0))


static func cap_of(s: Dictionary) -> float:
	var caps: Dictionary = TR.get("caps", {})
	return float(caps.get(str(s.get("id", "")), TR.get("cap", 50.0)))


static func stations() -> Dictionary:
	if _stations.is_empty() and FileAccess.file_exists(DATA):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		if d is Dictionary:
			for s_v: Variant in ((d as Dictionary).get("stations", []) as Array):
				_stations[str((s_v as Dictionary)["id"])] = s_v
	return _stations


static func station(id: String) -> Dictionary:
	return stations().get(id, {})


## the station for a skill (the first that trains it)
static func for_skill(skill: String) -> String:
	for id: String in stations():
		if str((stations()[id] as Dictionary).get("skill", "")) == skill:
			return id
	return ""


# ------------------------------------------------------------------------------------------------------------ the party side
func setup(p_party: Node3D, p_root: Node3D) -> void:
	party = p_party
	root3d = p_root
	name = "Training"
	var hooks: Dictionary = party.get("kind_hooks")
	hooks["train"] = {"order": Callable(self, "order"), "text": Callable(self, "text"), "arrive": Callable(self, "_arrive")}


func add(station_id: String, at: Vector3, yaw: float = 0.0, on_floor: bool = false) -> String:
	var s := station(station_id)
	if s.is_empty():
		return ""
	var node := build(str(s.get("form", station_id)))
	node.name = "Train_" + station_id
	root3d.add_child(node)
	var gy: Callable = party.get("ground_y")
	node.position = at if on_floor or not gy.is_valid() else Vector3(at.x, float(gy.call(at.x, at.z)), at.z)
	node.rotation.y = yaw
	var id: String = party.call("_new_id", "train")
	var half: Vector3 = node.get_meta("half", Vector3(0.8, 1.0, 0.6))
	(party.get("things") as Dictionary)[id] = {"id": id, "kind": "train", "node": node, "pos": node.position, "yaw": yaw,
		"h": half.y, "r": maxf(half.x, half.z), "label": "the " + str(s["name"]).to_lower(), "station": station_id}
	things[id] = {"station": station_id, "node": node}
	return id


## where one stands to work it, and which way she faces (the station's +z side, facing it)
func stand_of(id: String) -> Array:
	var node: Node3D = things[id]["node"]
	var s := station(str(things[id]["station"]))
	var at := node.global_transform * Vector3(0.0, 0.0, float(s.get("stand_m", 1.0)))
	var fwd := node.global_transform.basis * Vector3(0.0, 0.0, -1.0)
	if str(s.get("mode", "place")) == "lane":
		at = node.global_transform * Vector3(-float(s.get("lane_m", 5.0)) * 0.5, 0.0, 0.0)
		fwd = node.global_transform.basis * Vector3(1.0, 0.0, 0.0)
	return [at, atan2(fwd.x, fwd.z)]


func _lane_end(id: String, leg: int) -> Vector3:
	var node: Node3D = things[id]["node"]
	var s := station(str(things[id]["station"]))
	return node.global_transform * Vector3(float(s.get("lane_m", 5.0)) * (0.5 if leg % 2 == 1 else -0.5), 0.0, 0.0)


func text(id: String, who: Array) -> String:
	var s := station(str(things[id]["station"]))
	var sk := str(s.get("skill", ""))
	var m: Node3D = who[0] if not who.is_empty() else null
	var cur: float = float(KProgress.of(m).call("skill", sk)) if m != null else 0.0
	return "Train %s at %s (%s %.0f; it teaches to %.0f)" % [sk.replace("_", " "), str((party.get("things") as Dictionary)[id]["label"]), str(m.get("who")) if m != null else "", float(cur), cap_of(s)]


func order(id: String, who: Array, _haul: bool) -> Dictionary:
	if not things.has(id):
		return {"ok": false, "why": "Nothing there."}
	var m: Node3D = who[0]
	var s := station(str(things[id]["station"]))
	if float(KProgress.of(m).call("skill", str(s["skill"]))) >= cap_of(s) - 0.001:
		return {"ok": false, "why": "%s has nothing more to learn at %s (%s %.0f): only real use teaches the rest." % [str(m.get("who")), str((party.get("things") as Dictionary)[id]["label"]), str(s["skill"]).replace("_", " "), float(KProgress.of(m).call("skill", str(s["skill"])))]}
	for o_v: Variant in trainees:
		if str((trainees[o_v] as Dictionary)["id"]) == id and o_v != m:
			return {"ok": false, "why": "%s is at it already." % str((o_v as Node3D).get("who"))}
	stop(m)
	var sw := stand_of(id)
	m.call("go_to", party.call("_route", m.call("feet") as Vector3, sw[0]), {"do": "hook", "id": id, "yaw": float(sw[1])})
	m.set("activity", "Going to %s" % str((party.get("things") as Dictionary)[id]["label"]))
	return {"ok": true, "why": ""}


func _arrive(m: Node3D, id: String) -> void:
	if not things.has(id):
		return
	begin(m, id)


## she starts on it where she stands (a test, or one already at it)
func begin(m: Node3D, id: String) -> void:
	var s := station(str(things[id]["station"]))
	var sw := stand_of(id)
	m.set("yaw", float(sw[1]))
	m.rotation.y = float(sw[1])
	trainees[m] = {"id": id, "t": 0.0, "rep": 0, "clip": 0, "leg": 0, "was_manual": false}
	m.set("activity", "Training: %s" % str(s["name"]))
	if str(s.get("mode", "place")) == "lane":
		# one walked by hand is walked along it (orders do not move her while she is): handed back when she stops
		if bool(m.get("manual")):
			m.set("manual", false)
			trainees[m]["was_manual"] = true
		m.set("sneaking", bool(s.get("sneak", false)))
		_next_leg(m)
	else:
		_play(m, s)
	KProgress.of(m).call("apply", m)


func _next_leg(m: Node3D) -> void:
	var r: Dictionary = trainees[m]
	r["leg"] = int(r["leg"]) + 1
	var s := station(str(things[str(r["id"])]["station"]))
	m.call("go_to", [_lane_end(str(r["id"]), int(r["leg"]))], {"do": "train_leg", "id": str(r["id"])})
	m.set("_run", bool(s.get("run", false)))
	m.set("activity", "Training: %s" % str(s["name"]))


func _play(m: Node3D, s: Dictionary) -> void:
	var r: Dictionary = trainees[m]
	var fig: Variant = m.get("fig")
	var clips: Array = s.get("clips", [])
	if fig == null or (fig as Object).get("player") == null:
		return
	var player: AnimationPlayer = (fig as Object).get("player")
	for i: int in clips.size():
		var c := str(clips[(int(r["clip"]) + i) % clips.size()])
		if player.has_animation(c):
			m.call("play_once", c, float(s.get("rep_s", 3.0)))
			r["clip"] = int(r["clip"]) + i + 1
			return


func stop(m: Node3D, why: String = "") -> void:
	if not trainees.has(m):
		return
	if bool((trainees[m] as Dictionary).get("was_manual", false)):
		m.call("stop")
		m.set("manual", true)
	trainees.erase(m)
	m.set("sneaking", false)
	m.set("activity", "Idle")
	if why != "":
		said.emit(why)


## one at a station: is she still at it (no order of another's has taken her off)?
func _still_at(m: Node3D, r: Dictionary, s: Dictionary) -> bool:
	if not is_instance_valid(m) or bool(m.get("slaved")):
		return false
	var then: Dictionary = m.get("then") if m.get("then") is Dictionary else {}
	var path: Array = m.get("path")
	if str(s.get("mode", "place")) == "lane":
		if bool(r.get("was_manual", false)) and hand_moving.is_valid() and bool(hand_moving.call()):
			return false
		return path.is_empty() or str(then.get("do", "")) == "train_leg"
	if bool(m.get("manual")) and bool(m.get("moving")):
		return false
	return path.is_empty()


func step(dt: float) -> void:
	time += dt
	for m_v: Variant in trainees.keys():
		var m: Node3D = m_v
		var r: Dictionary = trainees[m]
		var s := station(str(things[str(r["id"])]["station"]))
		if not _still_at(m, r, s):
			stop(m)
			continue
		if str(s.get("mode", "place")) == "lane" and (m.get("path") as Array).is_empty():
			_next_leg(m)
		r["t"] = float(r["t"]) + dt
		if float(r["t"]) < float(s.get("rep_s", 3.0)):
			continue
		r["t"] = 0.0
		r["rep"] = int(r["rep"]) + 1
		var prog: RefCounted = KProgress.of(m)
		var sk := str(s["skill"])
		var cap := cap_of(s)
		var got := float(prog.call("train", sk, base_of(s), -1.0, cap))
		prog.call("apply", m)
		trained.emit(m, sk, got, float(prog.call("skill", sk)))
		if float(prog.call("skill", sk)) >= cap - 0.001:
			stop(m, "%s has learned all %s can teach (%s %.0f): only real use teaches the rest." % [str(m.get("who")), str((party.get("things") as Dictionary)[str(r["id"])]["label"]), sk.replace("_", " "), cap])
			continue
		if str(s.get("mode", "place")) == "place":
			_play(m, s)
			_struck(str(r["id"]))
	_animate(dt)


## a rep at a station with a moving part: the quintain's arm comes round, the speed bag is set dancing
func _struck(id: String) -> void:
	var node: Node3D = things[id]["node"]
	node.set_meta("struck_t", time)


func _animate(_dt: float) -> void:
	for id: String in things:
		var node: Node3D = things[id]["node"]
		var busy := false
		for r_v: Variant in trainees.values():
			busy = busy or str((r_v as Dictionary)["id"]) == id
		var since := time - float(node.get_meta("struck_t", -99.0))
		var spin := node.get_node_or_null("Spin") as Node3D
		if spin != null:
			spin.rotation.y = lerp_angle(spin.rotation.y, spin.rotation.y + (2.4 if since < 0.6 else 0.0), 0.08)
		var bob := node.get_node_or_null("Bob") as Node3D
		if bob != null:
			bob.rotation.x = sin(time * 17.0) * 0.5 * exp(-since * 1.5) if busy else bob.rotation.x * 0.9
		for i: int in 3:
			var sw := node.get_node_or_null("Swing_%d" % i) as Node3D
			if sw != null:
				sw.rotation.x = sin(time * (1.9 if busy else 0.9) + float(i) * 2.1) * (0.42 if busy else 0.08)


# ------------------------------------------------------------------------------------------------------------ the models
static func material(nm: String) -> ShaderMaterial:
	if _mats.has(nm):
		return _mats[nm]
	var M: Array = MATS[nm]
	var set_name := str(M[0])
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("albedo_tex", Ferry._lib_tex(set_name, "albedo.jpg"))
	m.set_shader_parameter("normal_tex", Ferry._lib_tex(set_name, "normal.jpg", true))
	m.set_shader_parameter("rough_tex", Ferry._lib_tex(set_name, "roughness.png"))
	m.set_shader_parameter("tile_m", float(M[1]))
	if int(M[2]) >= 0:
		var c := Color.hex((int(M[2]) << 8) | 0xff).srgb_to_linear()
		var k := 1.0 / maxf(Ferry._mean_of(set_name), 0.05)
		m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b) * k)
		m.set_shader_parameter("tint_k", float(M[3]))
	m.set_shader_parameter("metallic_k", float(M[4]))
	if float(M[4]) > 0.0:
		m.set_shader_parameter("rough_bias", -0.2)
	m.set_shader_parameter("grain_z", 1.0)
	_mats[nm] = m
	return m


static func _mi(p: Node3D, mesh: Mesh, mat: String, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material(mat)
	mi.position = pos
	mi.rotation = rot
	p.add_child(mi)
	return mi


static func box(p: Node3D, mat: String, pos: Vector3, size: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return _mi(p, bm, mat, pos, rot)


static func cyl(p: Node3D, mat: String, pos: Vector3, r: float, h: float, rot := Vector3.ZERO, r_top := -1.0, sides := 18) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r if r_top < 0.0 else r_top
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = sides
	cm.rings = 1
	return _mi(p, cm, mat, pos, rot)


static func ball(p: Node3D, mat: String, pos: Vector3, r: float, squash := Vector3.ONE) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 10
	var mi := _mi(p, sm, mat, pos)
	mi.scale = squash
	return mi


## a rod between two points
static func rod(p: Node3D, mat: String, a: Vector3, b: Vector3, r: float) -> MeshInstance3D:
	var d := b - a
	var mi := cyl(p, mat, (a + b) * 0.5, r, d.length(), Vector3.ZERO, -1.0, 10)
	var up := d.normalized()
	var ax := Vector3.UP.cross(up)
	if ax.length() > 1e-4:
		mi.basis = Basis(ax.normalized(), Vector3.UP.angle_to(up))
	elif up.y < 0.0:
		mi.basis = Basis(Vector3.RIGHT, PI)
	return mi


static func _body(n: Node3D, half: Vector3, centre := Vector3.ZERO) -> void:
	var sb := StaticBody3D.new()
	sb.name = "Body"
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = half * 2.0
	cs.shape = bs
	cs.position = centre + Vector3(0.0, half.y, 0.0)
	sb.add_child(cs)
	n.add_child(sb)
	n.set_meta("half", half)


## a station's model (the frame above)
static func build(form: String) -> Node3D:
	var n := Node3D.new()
	match form:
		"lifting_stones":
			box(n, "beam", Vector3(0, 0.03, 0), Vector3(2.0, 0.06, 1.2))
			for x: float in [-0.75, 0.75]:
				box(n, "timber", Vector3(x, 0.48, -0.4), Vector3(0.12, 0.9, 0.12))
			box(n, "beam", Vector3(0, 0.88, -0.4), Vector3(1.7, 0.14, 0.18))
			for st: Array in [[-0.55, 0.17], [0.0, 0.23], [0.58, 0.29]]:
				ball(n, "granite", Vector3(float(st[0]), 0.06 + float(st[1]) * 0.82, 0.12), float(st[1]), Vector3(1.0, 0.82, 1.0))
			_body(n, Vector3(1.0, 0.5, 0.6))
		"running_lane":
			box(n, "earth", Vector3(0, 0.01, 0), Vector3(7.6, 0.02, 1.1))
			for sx: float in [-1.0, 1.0]:
				box(n, "stone", Vector3(sx * 4.3, 0.13, 0), Vector3(0.9, 0.26, 1.1))
				box(n, "stone", Vector3(sx * 4.5, 0.39, 0), Vector3(0.5, 0.26, 1.1))
				for sz: float in [-1.0, 1.0]:
					cyl(n, "timber", Vector3(sx * 3.75, 0.4, sz * 0.7), 0.05, 0.8)
			n.set_meta("half", Vector3(4.8, 0.4, 0.75))
		"conditioning_post":
			box(n, "stone", Vector3(0, 0.1, 0), Vector3(0.55, 0.2, 0.55))
			cyl(n, "timber", Vector3(0, 1.0, 0), 0.09, 1.6)
			cyl(n, "rope", Vector3(0, 1.28, 0), 0.135, 0.56)
			cyl(n, "rope", Vector3(0, 0.62, 0), 0.125, 0.3)
			cyl(n, "iron", Vector3(0, 1.82, 0), 0.1, 0.04)
			_body(n, Vector3(0.28, 0.9, 0.28))
		"wooden_man":
			for x: float in [-0.65, 0.65]:
				box(n, "timber", Vector3(x, 0.95, -0.32), Vector3(0.1, 1.9, 0.1))
			for y: float in [0.38, 1.6]:
				box(n, "beam", Vector3(0, y, -0.32), Vector3(1.4, 0.09, 0.09))
			cyl(n, "endgrain", Vector3(0, 0.98, -0.12), 0.15, 1.45)
			for a: Array in [[Vector3(-0.07, 1.34, -0.0), Vector3(-0.2, 1.36, 0.42)], [Vector3(0.07, 1.34, -0.0), Vector3(0.2, 1.36, 0.42)], [Vector3(0, 1.08, 0.0), Vector3(0, 1.0, 0.46)]]:
				rod(n, "timber", a[0], a[1], 0.03)
			rod(n, "timber", Vector3(0, 0.5, 0.0), Vector3(0.05, 0.48, 0.38), 0.04)
			rod(n, "timber", Vector3(0.05, 0.48, 0.38), Vector3(0.08, 0.14, 0.42), 0.035)
			_body(n, Vector3(0.72, 0.95, 0.3), Vector3(0, 0, -0.15))
		"pell":
			box(n, "stone", Vector3(0, 0.1, 0), Vector3(0.5, 0.2, 0.5))
			cyl(n, "timber", Vector3(0, 1.05, 0), 0.1, 1.7)
			cyl(n, "leather", Vector3(0, 1.12, 0), 0.13, 0.9)
			cyl(n, "straw", Vector3(0, 1.62, 0), 0.14, 0.12)
			cyl(n, "straw", Vector3(0, 0.62, 0), 0.14, 0.1)
			rod(n, "timber", Vector3(0.42, 0.02, -0.05), Vector3(0.2, 1.38, -0.12), 0.022)
			_body(n, Vector3(0.28, 0.95, 0.28))
		"quintain":
			box(n, "stone", Vector3(0, 0.12, 0), Vector3(0.6, 0.24, 0.6))
			cyl(n, "timber", Vector3(0, 1.0, -0.0), 0.1, 1.55)
			cyl(n, "iron", Vector3(0, 1.8, 0), 0.07, 0.1)
			var spin := Node3D.new()
			spin.name = "Spin"
			spin.position = Vector3(0, 1.85, 0)
			n.add_child(spin)
			box(spin, "beam", Vector3(0, 0, 0), Vector3(2.0, 0.08, 0.08))
			box(spin, "felt_red", Vector3(0.95, -0.28, 0), Vector3(0.36, 0.46, 0.07))
			rod(spin, "rope", Vector3(-0.95, 0, 0), Vector3(-0.95, -0.55, 0), 0.012)
			cyl(spin, "canvas", Vector3(-0.95, -0.75, 0), 0.15, 0.38)
			_body(n, Vector3(0.3, 0.95, 0.3))
		"swing_bags":
			for x: float in [-1.45, 1.45]:
				box(n, "timber", Vector3(x, 1.3, 0), Vector3(0.14, 2.6, 0.14))
				rod(n, "timber", Vector3(x, 0.0, -0.6), Vector3(x, 1.4, 0.0), 0.04)
			box(n, "beam", Vector3(0, 2.6, 0), Vector3(3.1, 0.14, 0.16))
			for i: int in 3:
				var sw := Node3D.new()
				sw.name = "Swing_%d" % i
				sw.position = Vector3(-0.9 + 0.9 * float(i), 2.53, 0)
				n.add_child(sw)
				rod(sw, "rope", Vector3.ZERO, Vector3(0, -1.05, 0), 0.012)
				cyl(sw, "canvas", Vector3(0, -1.35, 0), 0.17, 0.62)
				cyl(sw, "rope", Vector3(0, -1.05, 0), 0.06, 0.04)
			n.set_meta("half", Vector3(1.55, 1.3, 0.7))
		"speed_bag":
			for x: float in [-0.42, 0.42]:
				box(n, "timber", Vector3(x, 1.0, -0.25), Vector3(0.09, 2.0, 0.09))
			box(n, "beam", Vector3(0, 1.55, -0.23), Vector3(0.9, 0.7, 0.05))
			box(n, "beam", Vector3(0, 1.98, -0.02), Vector3(0.7, 0.05, 0.5))
			var bob := Node3D.new()
			bob.name = "Bob"
			bob.position = Vector3(0, 1.95, 0.08)
			n.add_child(bob)
			rod(bob, "iron", Vector3.ZERO, Vector3(0, -0.06, 0), 0.01)
			ball(bob, "leather", Vector3(0, -0.2, 0), 0.1, Vector3(1.0, 1.45, 1.0))
			_body(n, Vector3(0.48, 1.0, 0.3), Vector3(0, 0, -0.1))
		"gravel_walk":
			box(n, "gravel", Vector3(0, 0.02, 0), Vector3(4.8, 0.04, 0.95))
			for sz: float in [-1.0, 1.0]:
				box(n, "timber", Vector3(0, 0.05, sz * 0.5), Vector3(4.9, 0.1, 0.06))
				for sx: float in [-1.0, 1.0]:
					cyl(n, "timber", Vector3(sx * 2.4, 0.5, sz * 0.62), 0.045, 1.0)
				rod(n, "rope", Vector3(-2.4, 0.95, sz * 0.62), Vector3(2.4, 0.95, sz * 0.62), 0.008)
				for b: int in 6:
					var bx := -2.0 + 0.8 * float(b)
					rod(n, "rope", Vector3(bx, 0.95, sz * 0.62), Vector3(bx, 0.85, sz * 0.62), 0.004)
					ball(n, "bronze", Vector3(bx, 0.82, sz * 0.62), 0.025)
			n.set_meta("half", Vector3(2.5, 0.5, 0.7))
		"sand_table":
			box(n, "timber", Vector3(0, 0.78, 0), Vector3(1.2, 0.06, 0.8))
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					box(n, "timber", Vector3(sx * 0.54, 0.38, sz * 0.34), Vector3(0.06, 0.76, 0.06))
			box(n, "timber", Vector3(0, 0.84, 0.37), Vector3(1.2, 0.08, 0.04))
			box(n, "timber", Vector3(0, 0.84, -0.37), Vector3(1.2, 0.08, 0.04))
			box(n, "sand", Vector3(0, 0.825, 0), Vector3(1.12, 0.03, 0.7))
			for st: Array in [[-0.32, -0.12, 0.05], [0.1, 0.18, 0.035], [0.35, -0.2, 0.045], [-0.05, 0.02, 0.03], [0.22, 0.05, 0.025]]:
				ball(n, "granite", Vector3(float(st[0]), 0.84 + float(st[2]) * 0.5, float(st[1])), float(st[2]), Vector3(1.0, 0.7, 1.0))
			rod(n, "timber", Vector3(0.75, 0.0, -0.25), Vector3(0.62, 1.2, -0.3), 0.015)
			box(n, "timber", Vector3(0.77, 0.06, -0.24), Vector3(0.3, 0.05, 0.04))
			_body(n, Vector3(0.62, 0.45, 0.42))
		"practice_cot":
			box(n, "canvas", Vector3(0, 0.46, 0), Vector3(1.9, 0.04, 0.68))
			for sz: float in [-1.0, 1.0]:
				box(n, "timber", Vector3(0, 0.47, sz * 0.35), Vector3(2.0, 0.06, 0.05))
				for sx: float in [-1.0, 1.0]:
					box(n, "timber", Vector3(sx * 0.9, 0.23, sz * 0.35), Vector3(0.05, 0.46, 0.05))
			cyl(n, "bedding", Vector3(0.05, 0.62, 0), 0.15, 0.7, Vector3(0, 0, PI * 0.5))
			ball(n, "canvas", Vector3(0.55, 0.62, 0), 0.11)
			for sz: float in [-1.0, 1.0]:
				cyl(n, "canvas", Vector3(-0.62, 0.56, sz * 0.09), 0.065, 0.7, Vector3(0, 0, PI * 0.5))
				cyl(n, "canvas", Vector3(0.1, 0.56, sz * 0.21), 0.045, 0.55, Vector3(0, 0, PI * 0.5))
			cyl(n, "canvas_white", Vector3(0.05, 0.62, 0), 0.155, 0.14, Vector3(0, 0, PI * 0.5))
			for i: int in 3:
				cyl(n, "canvas_white", Vector3(-0.85 + 0.12 * float(i), 0.52, 0.22), 0.035, 0.06, Vector3(PI * 0.5, 0, 0))
			_body(n, Vector3(1.0, 0.36, 0.38))
		"mechanism_bench":
			box(n, "beam", Vector3(0, 0.84, 0), Vector3(1.4, 0.08, 0.7))
			for sx: float in [-1.0, 1.0]:
				for sz: float in [-1.0, 1.0]:
					box(n, "timber", Vector3(sx * 0.62, 0.4, sz * 0.28), Vector3(0.08, 0.8, 0.08))
			box(n, "timber", Vector3(0, 0.2, 0), Vector3(1.24, 0.05, 0.56))
			box(n, "bronze", Vector3(-0.35, 0.97, 0.05), Vector3(0.22, 0.18, 0.13))
			box(n, "iron", Vector3(-0.35, 0.97, 0.12), Vector3(0.05, 0.08, 0.02))
			for g: Array in [[0.05, 0.12], [0.24, 0.08], [0.38, 0.06]]:
				cyl(n, "bronze", Vector3(float(g[0]), 0.9 + float(g[1]), -0.12), float(g[1]), 0.025, Vector3(PI * 0.5, 0, 0), -1.0, 24)
				cyl(n, "iron", Vector3(float(g[0]), 0.9 + float(g[1]), -0.12), 0.012, 0.08, Vector3(PI * 0.5, 0, 0))
			box(n, "iron", Vector3(0.55, 0.93, 0.18), Vector3(0.16, 0.1, 0.12))
			_body(n, Vector3(0.72, 0.45, 0.38))
		"drill_gong":
			box(n, "stone", Vector3(0, 0.1, 0), Vector3(1.7, 0.2, 1.3))
			for x: float in [-0.6, 0.6]:
				box(n, "red", Vector3(x, 1.1, -0.35), Vector3(0.1, 1.8, 0.1))
			box(n, "red", Vector3(0, 2.0, -0.35), Vector3(1.4, 0.12, 0.12))
			for x: float in [-0.25, 0.25]:
				rod(n, "rope", Vector3(x, 1.94, -0.35), Vector3(x * 0.6, 1.62, -0.35), 0.01)
			cyl(n, "bronze", Vector3(0, 1.22, -0.35), 0.42, 0.04, Vector3(PI * 0.5, 0, 0), -1.0, 40)
			cyl(n, "bronze", Vector3(0, 1.22, -0.32), 0.12, 0.03, Vector3(PI * 0.5, 0, 0), -1.0, 24)
			rod(n, "timber", Vector3(0.75, 0.2, -0.1), Vector3(0.68, 0.95, -0.28), 0.02)
			ball(n, "leather", Vector3(0.68, 0.98, -0.29), 0.06)
			_body(n, Vector3(0.85, 1.0, 0.65))
		"archery_butt":
			rod(n, "timber", Vector3(-0.55, 0, 0.35), Vector3(-0.3, 1.65, -0.05), 0.045)
			rod(n, "timber", Vector3(0.55, 0, 0.35), Vector3(0.3, 1.65, -0.05), 0.045)
			rod(n, "timber", Vector3(0, 0, -0.6), Vector3(0, 1.6, -0.12), 0.045)
			var tgt := Node3D.new()
			tgt.position = Vector3(0, 1.12, 0.12)
			tgt.rotation.x = PI * 0.5 - 0.17
			n.add_child(tgt)
			cyl(tgt, "straw", Vector3.ZERO, 0.62, 0.32, Vector3.ZERO, -1.0, 36)
			for ring: Array in [["canvas_white", 0.52, 0.17], ["canvas_black", 0.39, 0.172], ["red", 0.26, 0.174], ["canvas_gold", 0.13, 0.176]]:
				cyl(tgt, str(ring[0]), Vector3(0, float(ring[2]), 0), float(ring[1]), 0.004, Vector3.ZERO, -1.0, 36)
			box(n, "stone", Vector3(0, 0.04, 8.0), Vector3(0.5, 0.08, 0.3))
			_body(n, Vector3(0.65, 0.95, 0.45))
		_:
			box(n, "timber", Vector3(0, 0.5, 0), Vector3(0.6, 1.0, 0.6))
			_body(n, Vector3(0.3, 0.5, 0.3))
	return n
