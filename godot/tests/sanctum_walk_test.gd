extends SceneTree
## The Sanctum walked: the whole building is built without its light, its floors are flooded from the gate (krator/walk_audit.gd), and
## then a visitor goes the visitor's way with the host's own keys and a real body: gate, petition, threshold after threshold, the Roll,
## the Forum, a gold house, the last rites, the Quiet, the roof.
##   godot --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tests/sanctum_walk_test.gd [-- --part=names|things|doors|map|reach|held|look|lamps|unseen|walk]
## `--part=reach`: every room, prompt and resident's spot can be walked to; no unguarded drop, no leak, nobody's way through a wall.
## `--part=reach --prompts=<folder>`: and writes <folder>/<zone>.json, a batch of pictures: from every [E] prompt, where the body that presses it stands. The
## standard views are the ones somebody chose; these are the places the building sends people to (views: sanctum.gd `--shot-batch=`).
## `--part=names`: only that every zone draws with materials of its own (tools/key_clash.gd); in the reach part too.
## `--part=look`: from wherever one can stand, nobody sees the back of a face or out of the house through a crack (krator/look_audit.gd, a
##   million rays a zone). `--in=a,b`: only from these zones; `--rays=0.3`: fewer; `--verbose`: the small finds as well.
## `--part=held`: whatever stops a visitor can be seen: from wherever one can stand one goes on in eight directions, and where one is stopped
##   something must be drawn (the same audit; `--in=`, `--verbose` as above).
## `--part=lamps`: no lamp lights a room through its wall (the same audit; `--in=`, `--rays=` as above).
## `--part=unseen`: what is drawn and can be seen from nowhere one can stand, by part and stuff, and which of it lies IN something: a knob in its own
##   wall, a line of gold in the plaster. Fails on light and gilding that is buried so; the rest is to be read (`--in=`, `--verbose` as above).
## `--part=things`: what can be used, read, taken or opened (sn_touch.gd): each has a shape to outline, what lies about lies on something, what is
##   opened holds what it is said to hold, a hand takes, lays down and leaves things, the residents' stores are looked into and lose nothing.
## `--part=doors`: every door that wants something is walked up to from either side with nothing on and nothing done: it opens, or there is a prompt at it
##   that says what it wants. And the mask that is to be taken is one, and stands apart from those on the wall.
## `--part=map`: the plans in the corner of the screen (sn_map.gd) show the building as it stands: the residents' ways lie on open floor in them and the
##   doors where their brass is, every zone's first place has a storey and a name, and a click puts one down on that storey's floor.
## `--part=walk`: the way itself, its doors and what they ask. `--from=<name>`, `--to=<name>`: only from one named step to another (gate,
##   petitions, register, undercroft, throat, roll, forum, house, kept, held, gallery, lastlight, quiet, ring, roof, down).
const Plan := preload("res://sanctum/sn_plan.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")
const Kit := preload("res://sanctum/sn_kit.gd")
const Well := preload("res://sanctum/sn_z_well.gd")
const Throat := preload("res://sanctum/sn_z_throat.gd")
const Register := preload("res://sanctum/sn_z_register.gd")
const Roof := preload("res://sanctum/sn_z_roof.gd")
const Audit := preload("res://krator/walk_audit.gd")
const Look := preload("res://krator/look_audit.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Clash := preload("res://sanctum/tools/key_clash.gd")
const Lore := preload("res://sanctum/sn_lore.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Things := preload("res://sanctum/sn_things.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")

## another house on this machinery (tests/black_ninth_walk_test.gd extends this one) says its own in _init, and overrides `_flood`, `_to_the_sky`, `_own_things`, `_people`, `_route`
var its_name := "sanctum_walk"
var its_scene := "res://sanctum.tscn"
var its_plan: GDScript = Plan
var its_sim_plan: GDScript = SimPlan
var its_step := 0.5                           # (the flood's cells)
var its_not_said := "you|your|yours|player|click|quest|inventory|npc|spawn|level up|save game"
var its_views := "res://sanctum/views.json"
var its_notes: Dictionary = Lore.NOTES
var its_goods: GDScript = Goods
var its_lies: Array = Goods.LIES.keys()
var its_reach: Dictionary = REACH
var its_out: Array = OUT                      # (the zones from which one sees the house from outside)
var its_skin: Array = SKIN
var its_loose: Array = []                     # (zones that have no rooms: what is drawn there stands beside none)
var its_patience := 40                        # (steps for which one waits before a thing until it is offered)
var its_casts := 0                            # (the layer of what some lamps' shadows know, and nothing else: those lamps are asked too, for the walls are not on it)
var its_across := false                       # (the looking test asks as well what one goes through sideways: a wall drawn over a doorway)
var least := {"gaze": 250, "words": 5000, "shapes": 200, "pieces": 12, "chests": 6, "lies": 15, "parts": 15}      # (a test that has found next to nothing has not looked)

var host: Node3D = null
var a: RefCounted = null
var passed := 0
var failed := 0
var part := ""
var from := ""
var to := ""
var frame := 0
var t0 := 0
var done := false
var verbose := false
var since := 0
var trace := false
var sweeps: Array = []
var look_in: PackedStringArray = []
var look_rays := 1.0
var cards := ""


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--part="):
			part = q.get_slice("=", 1)
		elif q.begins_with("--from="):
			from = q.get_slice("=", 1)
		elif q.begins_with("--to="):
			to = q.get_slice("=", 1)
		elif q.begins_with("--in="):
			look_in = q.get_slice("=", 1).split(",", false)
		elif q.begins_with("--prompts="):
			cards = q.get_slice("=", 1)
		elif q.begins_with("--rays="):
			look_rays = float(q.get_slice("=", 1))
		elif q == "--trace":         # (every tenth of a second of being held up: where, looking where, touching what)
			trace = true
		elif q == "--verbose":
			verbose = true
		elif q.begins_with("--sweep="):      # zone,x,y,z,x,y,z: what stands on that straight way (to find out why a place is not reached)
			sweeps.append(q.get_slice("=", 1).split(","))
	t0 = Time.get_ticks_msec()
	host = (load(its_scene) as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	if part == "doors" and not look_in.is_empty():      # (`--in=` here: only these zones are built)
		(host.get("_opt") as Dictionary)["zones"] = ",".join(look_in)
	host.set("enable_crowd", false)
	root.add_child(host)


func _physics_process(_dt: float) -> bool:
	if done:
		return true
	frame += 1
	if frame < 4:        # (the bodies are in the space from the second step on)
		return false
	if frame == 4 and part == "names":
		_names()
		_end()
		return false
	if part == "doors":
		if _doors(1.0 / 60.0):
			_end()
		return false
	if part == "map":
		if frame == 4:
			_map()
		if _clicks():
			_end()
		return false
	if frame == 4 and part == "things":
		_things()      # (it waits for frames of its own, and ends the run)
	if part == "things":
		if frame == 4:
			since = Time.get_ticks_msec()
		if Time.get_ticks_msec() - since > 180000:      # (a script error ends a function that waits, and nothing says so)
			ok("the test of the things comes to its end", false, "it has said nothing more for three minutes: look for a SCRIPT ERROR above")
			_end()
		return false
	if frame == 4:
		_flood()
		if part == "unseen" or part == "eyes":      # (eyes: all three that look, one load for them all)
			if part == "eyes":
				_look(1.0)
				_lamps(1.0)
			_unseen()
			_end()
			return false
		if part not in ["walk", "look", "lamps", "held"]:
			_reach()
		if part == "held" or part == "":
			_held()
		if part == "look" or part == "":
			_look(1.0 if part == "look" else 0.15)      # (on the way through everything a short look, on its own a long one)
		if part == "lamps" or part == "":
			_lamps(1.0)      # (with a third of its rays it calls a lamp a leak that is none)
		if part == "":
			_things(false)
		if part in ["reach", "held", "look", "lamps"]:
			_end()
		else:
			_route()
		return false
	if _walk(1.0 / 60.0):
		_end()
	return false


## the doors that want something, one after another and from both sides: [zone, door, side, where one stands (the zone's own axes), which way one looks]
var gates: Array = []
var gate_t := -1.0
var gate_w := 0.0
var gate_n := 0
func _doors(dt: float) -> bool:
	var zones: Dictionary = host.get("zones")
	if gate_t < 0.0:
		gate_t = 0.0
		var space := host.get_world_3d().direct_space_state
		for id: String in zones:
			for d: Dictionary in (zones[id].get("doors") as Array):
				if not (d["when"] as Callable).is_valid():
					continue
				for side: float in [1.0, -1.0]:
					var at: Vector3 = (d["xf"] as Transform3D) * Vector3(0.12, 0.05, side * 1.25)
					var g := (zones[id] as Node3D).transform * at
					var q := PhysicsRayQueryParameters3D.create(g + Vector3(0, 1.0, 0), g - Vector3(0, 0.6, 0))
					if space.intersect_ray(q).is_empty():      # (behind the trunk's doors there is a shaft, and nobody)
						continue
					var to := (d["xf"] as Transform3D) * Vector3(0.12, 0.05, 0.0) - at
					gates.append([id, d, side, at, rad_to_deg(atan2(-to.x, -to.z))])
		gates.sort_custom(func(x: Array, y: Array) -> bool: return x[2] > y[2] if x[2] != y[2] else str(x[0]) + str(x[1]["name"]) < str(y[0]) + str(y[1]["name"]))      # (first all of them from before, then all from behind: each has time to shut)
		ok("there are doors that want something (%d places before them)" % gates.size(), gates.size() > (12 if look_in.is_empty() else 0))
	if gate_n >= gates.size():
		if zones.has("throat"):      # (with `--in=` it may not be built)
			_one_mask()
		return true
	var q: Array = gates[gate_n]
	var d: Dictionary = q[1]
	if gate_t == 0.0:
		if float(d["open"]) > 0.01 and gate_w < 9.0:      # (it still stands open for the one who was before it)
			gate_w += dt
			return false
		host.call("stand", q[0], q[3], q[4])
	gate_t += dt
	if float(d["open"]) < 0.5 and gate_t < 4.0:
		return false
	var says: Array = []
	if float(d["open"]) < 0.5:
		var cam: Node3D = host.get("cam")
		cam.global_position = w(q[0], q[3]) + Vector3(0, 1.62, 0)
		cam.global_transform.basis = (host.get("frames") as Dictionary)[q[0]].basis * Basis(Vector3.UP, deg_to_rad(q[4]))
		var c := KInteract.ctx(cam.global_position - Vector3(0, 1.62, 0), -cam.global_transform.basis.z, {}, {"host": host})
		for o: Dictionary in ((host.get("touch") as Node).call("offers", c) as Array):
			var u: Dictionary = o.get("u", {})
			if u.is_empty() or str(u.get("door", d["name"])) != str(d["name"]) or ((d["xf"] as Transform3D).affine_inverse() * (u["p"] as Vector3)).length() > 3.4:
				continue
			says.append(str(u["prompt"]))
	ok("%s, %s, from %s: %s" % [q[0], d["name"], "before it" if q[2] > 0.0 else "behind it", "it opens" if float(d["open"]) >= 0.5 else (says[0] if not says.is_empty() else "shut")],
		float(d["open"]) >= 0.5 or not says.is_empty(), "it stays shut, and nothing says why")
	gate_n += 1
	gate_t = 0.0
	gate_w = 0.0
	return false


# ------------------------------------------------------------------ the map
var spots: Array = []            # [sheet, where one clicked, where that puts one]
var spot := {}
var fell: Array = []
var stood := 0

## what a sheet shows at a place
func _shows(chart: Node, s: Dictionary, p: Vector3) -> String:
	var c: Color = chart.call("ink", s, Vector2(p.x, p.z))
	if c.a < 0.5:
		return "nothing"
	var best := ""
	var bv := INF
	for q: Array in [["floor", 88, 80, 64], ["floor", 138, 122, 90], ["floor", 56, 53, 46], ["drop", 27, 34, 41], ["stone", 226, 211, 174], ["water", 46, 100, 112], ["door", 240, 176, 62]]:
		var v := Vector3(c.r8 - q[1], c.g8 - q[2], c.b8 - q[3]).length()
		if v < bv:
			bv = v
			best = q[0]
	return best


## the zone in one of whose rooms a point is, "" for none
func _in_room(p: Vector3) -> String:
	for r: Dictionary in host.get("rooms"):
		if p.y > float(r["y0"]) - 0.5 and p.y < float(r["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			return r["zone"]
	return ""


func _map() -> void:
	var chart: Node = host.get("chart")
	var mm: KratorMinimap = chart.get("mm")
	var sheets: Array = chart.get("sheets")
	ok("a plan of every storey (%d)" % sheets.size(), sheets.size() >= 14 and (chart.get("pictures") as Dictionary).size() == sheets.size())
	# who walks, walks on open floor; and three metres beside his way he often would not: the check can tell a plan that lies wrong
	var ways: PackedVector3Array = (((host.get("sim") as Node).get("plan") as Object).get("walk") as Object).get("pos")
	var count := func(off: Vector3) -> Array:
		var bad: Array = []
		var n := 0
		for p: Vector3 in ways:
			if _in_room(p) == "":      # (their own ways behind the walls are on no visitor's plan)
				continue
			var s: Dictionary = chart.call("sheet_at", p, _in_room(p))
			if s.is_empty():
				bad.append("%s on no sheet" % l(p))
			elif absf(p.y - float(chart.call("level", Vector2(p.x, p.z), s))) < 1.0:      # (a stair that goes on up through the hall's height is over its plan)
				n += 1
				if _shows(chart, s, p + off) not in ["floor", "water", "door"]:
					bad.append("%s %s: %s" % [s["id"], l(p), _shows(chart, s, p + off)])
		return [n, bad]
	var good: Array = count.call(Vector3.ZERO)
	if verbose:
		print("\n".join(good[1]))
	var wrong: Array = count.call(Vector3(3, 0, 0))
	ok("the residents' ways lie on its open floor (%d places, %d not; three metres beside them %d are not)" % [good[0], (good[1] as Array).size(), (wrong[1] as Array).size()],
		(good[1] as Array).size() <= int(good[0]) / 50 and (wrong[1] as Array).size() > (good[1] as Array).size() * 3, "draw the plans again (tools/floor_maps.py): " + _list(good[1], 12))
	var off: Array = []
	var n := 0
	for id: String in (host.get("zones") as Dictionary):
		var z: Node3D = (host.get("zones") as Dictionary)[id]
		for d: Dictionary in (z.get("doors") as Array):
			var p := z.transform * (d["xf"] as Transform3D).origin
			var s: Dictionary = chart.call("sheet_at", p + Vector3(0, 0.1, 0), id)
			n += 1
			if s.is_empty() or _shows(chart, s, p) != "door":
				off.append("%s %s" % [id, d["name"]])
	ok("its doors are where the doors are (%d)" % n, off.is_empty() and n > 20, _list(off))
	# every place one can be put down at has its storey, its name, and a room's width round it
	off = []
	for id: String in host.get("ORDER"):
		if not (host.get("zones") as Dictionary).has(id) or not Plan.ZONES.has(id):
			continue
		var s: Array = ((host.get("zones") as Dictionary)[id] as Node3D).get_meta("start", [Vector3(0, 0.2, -2), 0.0])
		host.call("stand", id, s[0], s[1])
		chart.call("tick")
		var af := mm.active_frame()
		print("       %-11s %-10s %-28s %.0f m across, %d names" % [id, (chart.get("sheet") as Dictionary)["id"], chart.get("room"), float(af[1]) - float(af[0]), mm.records.filter(func(r: Dictionary) -> bool: return r["kind"] == "label").size()])
		if mm.relief_tex == null or not ((chart.get("sheet") as Dictionary)["zones"] as Array).has(id) or str(chart.get("room")) == "" or _shows(chart, chart.get("sheet"), host.call("eye_feet")) not in ["floor", "water"] \
				or absf(float(af[1]) - float(af[0]) - 64.0) > 1.0:
			off.append(id)
	ok("from every zone's first place one sees the storey one is on, and what it is called", off.is_empty(), _list(off))
	# clicks: on open floor, on a drop, beside the building
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var bad: Array = []
	var asked := 0
	var none := 0
	for s: Dictionary in sheets:
		chart.call("_show", s)
		var f: Array = s["frame"]
		var on := 0
		var over := 0
		for i in 4000:
			if on >= 30 and over >= 10:
				break
			var at := Vector2(rng.randf_range(f[0], f[1]), rng.randf_range(f[2], f[3]))
			var what := _shows(chart, s, Vector3(at.x, 0, at.y))
			if what == "floor" and on < 30:
				on += 1
				asked += 1
				var q: Vector3 = chart.call("floor_at", at)
				if not q.is_finite():
					none += 1
				elif absf(q.y - float(chart.call("level", Vector2(q.x, q.z)))) > 3.2 or Vector2(q.x, q.z).distance_to(at) > 1.05:
					bad.append("%s %s -> %s" % [s["id"], at, q])
				elif on % 10 == 0:
					spots.append([s, at, q])
			elif what in ["drop", "nothing"] and over < 10:
				over += 1
				var q: Vector3 = chart.call("floor_at", at)
				if q.is_finite() and (what == "nothing" or Vector2(q.x, q.z).distance_to(at) < 0.4):
					bad.append("%s %s: %s, and one stands at %s" % [s["id"], at, what, q])
	ok("a click on open floor finds a floor there (%d of %d), and none on a drop or beside the house" % [asked - none, asked], bad.is_empty() and none * 12 < asked, "%d found none; %s" % [none, _list(bad, 8)])


## three clicks a storey made for good: one comes down there and stays, the telemetry has that floor, and so has who lets himself down from the air
func _clicks() -> bool:
	var chart: Node = host.get("chart")
	var body: CharacterBody3D = host.get("walker")
	if spot.is_empty():
		if spots.is_empty():
			ok("one stands where one clicked (%d times), and the ground under one is that floor" % stood, fell.is_empty() and stood > 20, _list(fell, 8))
			return true
		var q: Array = spots.pop_back()
		chart.call("_show", q[0])
		host.set("walk_mode", true)
		host.call("_map_picked", q[1], true)
		spot = {"q": q, "n": 0, "up": false}
		return false
	spot["n"] += 1
	if spot["n"] < 30:
		return false
	var q: Array = spot["q"]
	var at: Vector3 = q[2]
	var under: float = host.call("ground_under", (host.get("cam") as Camera3D).global_position)
	if not body.is_on_floor() or absf(body.global_position.y - at.y) > 0.4 or absf(under - body.global_position.y) > 0.25:
		fell.append("%s %s%s: at %.2f on a floor of %.2f, ground %.2f" % [q[0]["id"], q[1], " let down" if spot["up"] else "", body.global_position.y, at.y, under])
	if not spot["up"]:
		host.set("walk_mode", false)
		(host.get("cam") as Camera3D).global_position = at + Vector3(0, 1.9, 0)
		host.set("walk_mode", true)
		host.call("_drop_walker")
		spot["up"] = true
		spot["n"] = 0
		return false
	stood += 1
	spot = {}
	return false


## the one that is to be taken: one prompt, one shape of its own, a good way from every other mask, near the door that wants it, and gone once it is worn
func _one_mask() -> void:
	var z: Node3D = (host.get("zones") as Dictionary)["throat"]
	var takes: Array = (z.get("uses") as Array).filter(func(u: Dictionary) -> bool: return "mask" in str(u["prompt"]).to_lower() and Things.kind_of(u) == "use")
	ok("one mask is to be taken in the Throat, and one only", takes.size() == 1, str(takes.size()))
	if takes.is_empty():
		return
	var u: Dictionary = takes[0]
	var own: AABB = (host.get("touch") as Node).call("box_of", z, u)
	var near := INF
	for c: Node in z.get_children():
		if c is MultiMeshInstance3D and str(c.name).begins_with("P_mask"):
			var mm := (c as MultiMeshInstance3D).multimesh
			var xs: Array = c.get_meta("xfs", [])
			for j in mm.instance_count:
				var t: Transform3D = (c as Node3D).global_transform * (xs[j] if j < xs.size() else mm.get_instance_transform(j))
				near = minf(near, t.origin.distance_to(own.get_center()))
	ok("... it is no part of the wall of masks (the next of them %.1f m off)" % near, near > 2.5 and near < 1e6)
	var d: Dictionary = (z.get("doors") as Array).filter(func(q: Dictionary) -> bool: return q["name"] == "Robing")[0]
	var far := (z.transform * (d["xf"] as Transform3D).origin).distance_to(own.get_center() - Vector3(0, 1.4, 0))
	ok("... it is held out beside the door that wants it (%.1f m)" % far, far < 3.2)
	ok("... it stands out of the wall behind it (%.2f m across)" % own.size.length(), own.size.length() > 0.5 and own.size.length() < 1.6)
	(u["act"] as Callable).call({})
	ok("... and worn, it is offered no more", host.call("has", "mask") and bool((u["until"] as Callable).call()))


func _end() -> void:
	done = true
	print("%s: %d passed, %d failed (%.0f s)" % [its_name, passed, failed, (Time.get_ticks_msec() - t0) / 1000.0])
	print("KTEST-END code=%d" % (1 if failed > 0 else 0))
	quit(1 if failed > 0 else 0)


func w(zone: String, p: Vector3) -> Vector3:
	return (host.get("frames") as Dictionary)[zone] * p


func l(p: Vector3) -> String:      # a world point as its zone and the zone's own axes, for finding it in the code
	var z: String = host.call("zone_of", p)
	if z == "":
		return "outside (%.1f, %.1f, %.1f)" % [p.x, p.y, p.z]
	var q := ((host.get("frames") as Dictionary)[z] as Transform3D).affine_inverse() * p
	return "%s (%.2f, %.2f, %.2f)" % [z, q.x, q.y, q.z]


## v in the axes of the zone p is in
func _in(p: Vector3, v: Vector3) -> Vector3:
	var z: String = host.call("zone_of", p)
	return v if z == "" else ((host.get("frames") as Dictionary)[z] as Transform3D).affine_inverse() * v


# ------------------------------------------------------------------ what can be walked to
var rides: Array = []
var fine: Array = []        # the suites' own, on a finer grid


func _flood() -> void:
	a = Audit.new()
	a.call("setup", root.get_world_3d().direct_space_state)
	a.call("skip_moving", root, func(n: Node) -> bool: return "Landing" in str(n.get_path()) or "Cage" in str(n.get_path()))
	var rooms: Array = host.get("rooms")
	for q: Dictionary in rooms:
		q["_wp"] = q["wp"]
		q["more"] = Plan.behind(q).map(func(e: Array) -> PackedVector2Array: return e[0])
	var inside: Callable = Audit.in_plan(rooms, Plan.LINKS)
	a.set("inside", inside)
	var lift := Kit.radial(Well.LIFT_A, 0.0, Well.LIFT_R)
	rides = [["the trunk car", w("throat", Vector3(cos(Throat.car()) * 16.4, 75.1, sin(Throat.car()) * 16.4)), w("roll", Vector3(0, 0.1, 1.6))],
		["the Withdrawal", w("lastlight", Vector3(0, 0.1, -45.3)), w("quiet", Vector3(0, 0.1, 12.0))]]
	for i in Well.STOPS.size():
		if i != 2:
			rides.append(["the lift to " + str(Well.STOPS[i][1]), w("well", lift * Vector3(float(Well.STOPS[2][2]) * 2.7, 135.1, 0)), w("well", lift * Vector3(float(Well.STOPS[i][2]) * 2.7, float(Well.STOPS[i][0]) + 0.1, 0))])
	var t := Time.get_ticks_msec()
	a.call("flood", [w("gate", Vector3(0, -0.3, 92.0))])
	var open := rides.duplicate()
	var again := true
	while again:
		again = false
		for q: Array in open.duplicate():
			if int(a.call("near", q[1], 1.6, 1.0)) >= 0:
				open.erase(q)
				a.call("flood", [q[2]])
				again = true
	for q: Array in open:
		ok("%s can be got to" % q[0], false, l(q[1]))
	# (the Register's two winding stairs are 1.15 m from post to rail: a body goes up them, as `walk` shows, and a grid of half a metre does not)
	a.call("flood", [w("register", Vector3(-(Register.HX - Register.GD * 0.5), Register.GY + 0.1, -20.0))])
	# (a door a metre wide leaves a body 28 cm to pass in, and that falls between cells half a metre apart: the suites, whose servitors have
	# such doors, once more on a grid four times as fine)
	for id: String in ["suite_kept", "suite_held"]:
		var f: RefCounted = Audit.new()
		f.call("setup", root.get_world_3d().direct_space_state, {"step": 0.125})
		f.call("skip_moving", root)
		var own := Audit.in_plan(rooms.filter(func(q: Dictionary) -> bool: return str(q["zone"]) == id), Plan.LINKS)
		f.set("inside", own)
		f.call("flood", [w(id, Vector3(0, 0.1, -3.0))])
		f.set("leaks", (f.get("leaks") as Array).filter(func(q: Dictionary) -> bool: return not inside.call(q["p"])))      # (out at its front door is not out of the house)
		if verbose:
			var s := 1.0 if id == "suite_kept" else -1.0
			print("       %s on the fine grid: %d cells" % [id, (f.get("pos") as PackedVector3Array).size()], [-4.0, -4.6, -5.0, -5.4, -5.8, -6.2, -6.6, -7.0].map(func(x: float) -> int: return int(f.call("near", w(id, Vector3(x * s, 0, -1.25)), 0.2, 0.5))), (f.get("leaks") as Array).size())
		fine.append(f)
	print("  %d cells of floor (%d m2) in %.1f s, %d questions" % [(a.get("pos") as PackedVector3Array).size(), (a.get("pos") as PackedVector3Array).size() / 4, (Time.get_ticks_msec() - t) / 1000.0, a.get("asked")])


func _list(what: Array, n := 24) -> String:
	if verbose:
		n = 400
	return "\n         " + "\n         ".join(what.slice(0, n)) + ("" if what.size() <= n else "\n         ... %d more" % (what.size() - n)) if not what.is_empty() else ""


func _reach() -> void:
	for q: PackedStringArray in sweeps:
		var p0 := w(q[0], Vector3(float(q[1]), float(q[2]), float(q[3])))
		var p1 := w(q[0], Vector3(float(q[4]), float(q[5]), float(q[6])))
		var s: Dictionary = a.call("sweep", p0, p1, 0.34, 0.36, 1.74)
		print("       sweep %s: %s; floors %s, %s" % [",".join(q), "clear" if s.is_empty() else "%s at %s" % [_thing(s["what"]), l(s["p"])], a.call("floor_at", p0.x, p0.z, p0.y), a.call("floor_at", p1.x, p1.z, p1.y)])
	var rooms: Array = host.get("rooms")
	var n := {}
	for p: Vector3 in (a.get("pos") as PackedVector3Array):
		for q: Dictionary in rooms:
			if p.y > float(q["y0"]) - 0.6 and p.y < float(q["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), q["wp"]):
				n[q["id"]] = int(n.get(q["id"], 0)) + 1
	for f: RefCounted in fine:
		for q: Dictionary in rooms:
			if not str(q["id"]).begins_with("suite_"):
				continue
			var m := 0
			for p: Vector3 in (f.get("pos") as PackedVector3Array):
				if p.y > float(q["y0"]) - 0.6 and p.y < float(q["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), q["wp"]):
					m += 1
			n[q["id"]] = maxi(int(n.get(q["id"], 0)), m / 16)
	var none: Array = []
	var per := roundi(1.0 / (its_step * its_step))
	for q: Dictionary in rooms:
		if verbose:
			print("       %-18s %5d m2 of %5d" % [q["id"], int(n.get(q["id"], 0)) / per, int(its_plan.call("area", q["wp"]))])
		if not n.has(q["id"]) or float(n[q["id"]]) / per < minf(6.0, float(its_plan.call("area", q["wp"])) * 0.15):
			none.append("%s: %d m2 of %d" % [q["id"], int(n.get(q["id"], 0)) / per, int(its_plan.call("area", q["wp"]))])
	ok("every room (%d) is walked into" % rooms.size(), none.is_empty(), _list(none))
	# what can be pressed
	var bad: Array = []
	var many := 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			if str(u["prompt"]) in ["Up", "Down"]:
				continue
			many += 1
			var p: Vector3 = (zones[id] as Node3D).transform * (u["p"] as Vector3)
			var met := false
			for f: RefCounted in [a] + fine:      # (a room behind a hidden door is on the fine grid only)
				met = met or int(f.call("near", p - Vector3(0, 1.1, 0), float(u["reach"]) * 0.92, 1.9)) >= 0
			if not met:
				bad.append("%s \"%s\" at %s" % [id, u["prompt"], l(p)])
	ok("every prompt (%d) is within reach of somewhere one can stand" % many, bad.is_empty(), _list(bad))
	# ... and there is something there. (Not a fault by itself, a view has a prompt too; but read the list: one asked to lay a hand on what stood a metre further on)
	var ball := SphereShape3D.new()
	ball.radius = 0.75
	var loose: Array = []
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = ball
			q.transform = Transform3D(Basis.IDENTITY, (zones[id] as Node3D).transform * (u["p"] as Vector3))
			if host.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty():
				loose.append("%s \"%s\"" % [id, u["prompt"]])
	print("       nothing solid within 0.75 m of %d prompts: %s" % [loose.size(), ", ".join(loose)])
	# ... and with nothing between: the host offers none through a wall (sees()), and none may be lost by that
	var lost: Array = []
	var through := 0
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			if str(u["prompt"]) in ["Up", "Down"]:
				continue
			var p: Vector3 = (zones[id] as Node3D).transform * (u["p"] as Vector3)
			var all := 0
			var seen := 0
			for f: RefCounted in [a] + fine:
				for i: int in (f.call("around", p - Vector3(0, 1.1, 0), float(u["reach"]), 1.9) as PackedInt32Array):
					all += 1
					seen += int(host.call("sees", (f.get("pos") as PackedVector3Array)[i] + Vector3(0, 1.62, 0), p, u.get("wide", 1.0)))
			if all > 0 and seen == 0:
				lost.append("%s \"%s\"" % [id, u["prompt"]])
			elif all > 0 and seen < all:
				through += 1
				if verbose or seen < all * 0.8:
					print("       through a wall: %s \"%s\", from %d of %d places" % [id, u["prompt"], all - seen, all])
	ok("every prompt can be seen from where it is pressed", lost.is_empty(), _list(lost))
	print("       %d of %d prompts have places beside them with a wall between: nothing is offered there" % [through, many])
	_gaze()
	if cards != "":
		_cards()
	# the pictures the house is judged by. (The square was looked at for two drafts from a storey where no lift stopped: two critics wrote about
	# that view, and nobody could ever have had it. "free" in views.json says why one of them may be from somewhere else)
	var off: Array = []
	var taken := 0
	for v: Dictionary in ((JSON.parse_string(FileAccess.get_file_as_string(its_views)) as Array) if FileAccess.file_exists(its_views) else []):
		if v.has("free") or not zones.has(v.get("zone", zones.keys()[0])):      # (with --zones: only those of the zones that are built)
			continue
		taken += 1
		var e := Vector3(v["eye"][0], v["eye"][1], v["eye"][2])
		var stood := false
		for f: RefCounted in [a] + fine:
			stood = stood or int(f.call("near", e - Vector3(0, 1.62, 0), 0.85, 0.95)) >= 0
		for id: String in zones:      # (or got to by leaning out over a rail, from where one stands)
			for q: Vector3 in ((zones[id] as Node3D).get("leans") as Array):
				stood = stood or ((zones[id] as Node3D).transform * q).distance_to(e) < 0.15
		if not stood:
			off.append("%s: %s" % [v["name"], l(e)])
	ok("every standard view (%d) is from where one can stand" % taken, off.is_empty(), _list(off))
	# edges and holes
	var dr: Array = Audit.gathered((a.get("drops") as Array).filter(func(q: Dictionary) -> bool: return not _caught(q)), 1.6)
	dr.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["n"]) > int(y["n"]))
	ok("no edge to walk off", dr.is_empty(), _list(dr.map(func(q: Dictionary) -> String: return "%s: %s m down, %d cells, on %s" % [l(q["p"]), "a bottomless way" if is_inf(q["fall"]) else "%.1f" % float(q["fall"]), q["n"], _thing(a.call("under", q["p"]))])))
	if verbose:
		for q: Dictionary in dr:
			print("       drop %s fall %.1f: %s" % [l(q["p"]), q["fall"], " ".join((q["last"] as Array).map(func(v: Vector3) -> String: return "%.1f,%.1f" % [_in(q["p"], v).x, _in(q["p"], v).z]))])
	# (the fine grid's too: a body goes where cells half a metre apart do not, and it had walked out of both suites)
	var lk: Array = Audit.gathered([a].reduce(func(l2: Array, f: RefCounted) -> Array: return l2 + (f.get("leaks") as Array), []) + fine.reduce(func(l2: Array, f: RefCounted) -> Array: return l2 + (f.get("leaks") as Array), []), 2.0)
	ok("no floor that runs out of the plan", lk.is_empty(), _list(lk.map(func(q: Dictionary) -> String: return "%s, %d cells, on %s" % [l(q["p"]), q["n"], _thing(a.call("under", q["p"]))])))
	_strays()
	_drawn()
	_names()
	_bounce()
	_people()


## where one looks who wants to use it: at the part of it that is nearest to its point
func _aim(z: Node3D, u: Dictionary) -> Vector3:
	var p: Vector3 = z.transform * (u["p"] as Vector3)
	var best := Vector3.INF
	for b: AABB in ((host.get("touch") as Node).call("_parts", z, u) as Array):
		var q := p.clamp(b.position, b.end)
		if q.distance_squared_to(p) < best.distance_squared_to(p):
			best = q
	return best


## whoever looks straight at a thing is offered that thing, and not what happens to lie nearer to the hand: from up to a dozen of the places where
## one can stand and reach it. (A finger on the sheet had taken over the prompt of the hands it was cut for, and a brush that of the letter beside it)
func _gaze() -> void:
	var touch: Node = host.get("touch")
	var zones: Dictionary = host.get("zones")
	var was := {}
	for id: String in zones:
		was[id] = (zones[id] as Node3D).visible
		(zones[id] as Node3D).visible = false
	var bad: Array = []
	var hid: Array = []
	var many := 0
	var looks := 0
	for id: String in zones:
		var z: Node3D = zones[id]
		z.visible = true
		for u: Dictionary in (z.get("uses") as Array):
			if str(u["prompt"]) in ["Up", "Down"] or bool(touch.call("_gone", u)):
				continue
			var p: Vector3 = z.transform * (u["p"] as Vector3)
			var aim := _aim(z, u)
			var from: Array = []
			for f: RefCounted in [a] + fine:
				for i: int in (f.call("around", p - Vector3(0, 1.1, 0), float(u["reach"]) * 0.92, 1.9) as PackedInt32Array):
					from.append((f.get("pos") as PackedVector3Array)[i])
				if not from.is_empty():
					break
			var n := 0
			var good := 0
			var own := 0
			var with := ""
			var instead := {}
			for j in mini(from.size(), 12):
				var feet: Vector3 = from[j * from.size() / mini(from.size(), 12)]
				var eye := feet + Vector3(0, 1.62, 0)
				if eye.distance_to(aim) < 0.05 or not bool(touch.call("_sees", eye, p, float(u.get("wide", 1.0)))):
					continue
				var best := {}
				for q: Dictionary in (touch.call("offers", KInteract.ctx(feet, (aim - eye).normalized(), {}, {"eye": eye})) as Array):
					if best.is_empty() or float(q["score"]) < float(best["score"]):
						best = q
				n += 1
				if not best.is_empty() and str(best["hl"]) == str(touch.call("hl_id", z, u)):
					good += 1
					own += int(is_same(best["u"], u))
					with = str(best["prompt"])
				else:
					var other := str(best.get("prompt", "nothing"))
					if other == str(u["prompt"]):
						other = str(best["hl"])
					instead[other] = int(instead.get(other, 0)) + 1
			if n > 0:
				many += 1
				looks += n
				if own == 0 and good * 2 >= n:      # (two can be done with one thing, and one of them never gets a word in)
					hid.append("%s \"%s\" at %s, by \"%s\"" % [id, u["prompt"], l(p), with])
				if good * 2 < n:
					bad.append("%s \"%s\" (%s) from %d of %d places, else %s" % [id, u["prompt"], touch.call("hl_id", z, u), good, n, instead])
				elif verbose and good < n:
					print("       %s \"%s\" from %d of %d places, else %s" % [id, u["prompt"], good, n, instead])
		z.visible = false
	for id: String in zones:
		(zones[id] as Node3D).visible = was[id]
	ok("whoever looks straight at a thing (%d, %d looks) is offered that, and not its neighbour" % [many, looks], bad.is_empty() and many > int(least["gaze"]), _list(bad))
	ok("and of two things to do with one thing each is offered from somewhere", hid.is_empty(), _list(hid))


## how far from the rooms of its own zone a part may stand, [out, down, up]: what is drawn beyond them is scenery, and named (the Gate's own
## front runs on past the forecourt's corner, down the street one sees there)
const REACH := {"gate": [97.0, 3.0, 12.0], "well": [17.0, 62.0, 192.0], "roof": [270.0, 14.0, 70.0], "shell": [400.0, 400.0, 400.0]}

## every part stands in or beside its own zone's rooms. (A part put with a frame that was pushed already lands at twice the distance, in the
## dark outside the walls, and no picture shows that it is missing: the Throat's masks were lost so, and the arcade's lamps.)
func _strays() -> void:
	var by := {}
	for r: Dictionary in (its_plan.call("rooms") as Array):
		if not by.has(r["zone"]):
			by[r["zone"]] = []
		(by[r["zone"]] as Array).append(r)
	var bad: Array = []
	var n := 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		if not (zones[id] as Node).has_meta("where") or id in its_loose:
			continue
		var lim: Array = its_reach.get(id, [3.0, 2.0, 0.6])
		var where: Dictionary = (zones[id] as Node).get_meta("where")
		for nm: String in where:
			if nm.begins_with("far"):      # (the city beyond the forecourt)
				continue
			var out := 0
			var one := Vector3.ZERO
			for p: Vector3 in where[nm]:
				n += 1
				var near := false
				for r: Dictionary in by.get(id, []):
					if p.y < float(r["y"]) - float(lim[1]) or p.y > float(r["y"]) + float(r["h"]) + float(lim[2]):
						continue
					var q := Vector2(p.x, p.z)
					var poly: PackedVector2Array = r["poly"]
					if Geometry2D.is_point_in_polygon(q, poly):
						near = true
						break
					for i in poly.size():
						if q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % poly.size()])) <= float(lim[0]):
							near = true
							break
					if near:
						break
				if not near:
					out += 1
					one = p
			if out > 0:
				bad.append("%s: %d of %d \"%s\", one at (%.1f, %.1f, %.1f)" % [id, out, (where[nm] as PackedVector3Array).size(), nm, one.x, one.y, one.z])
	ok("every part (%d) stands beside its own zone's rooms" % n, bad.is_empty(), _list(bad))


## what has a viewing distance is drawn for whoever stands three metres from it. (The engine measures to the middle of a whole MultiMesh and
## hides all of it at once: a part strewn over a long zone was never seen, in any draft, the palms on the Well's walks among them.)
func _drawn() -> void:
	var bad: Array = []
	var n := 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		for g: Node in (zones[id] as Node).find_children("*", "MultiMeshInstance3D", true, false):
			var m := g as MultiMeshInstance3D
			if m.visibility_range_end <= 0.0 or not m.has_meta("xfs"):
				continue
			var one: AABB = m.multimesh.mesh.get_aabb()
			var all := AABB()
			var mids: Array = []
			for x: Transform3D in (m.get_meta("xfs") as Array):
				var b: AABB = x * one
				all = b if mids.is_empty() else all.merge(b)
				mids.append(b.get_center())
			n += mids.size()
			var gone := mids.filter(func(q: Vector3) -> bool: return all.get_center().distance_to(q) + 3.0 > m.visibility_range_end)
			if not gone.is_empty():
				bad.append("%s: %d of %d \"%s\", one at (%.1f, %.1f, %.1f)" % [id, gone.size(), mids.size(), m.name, gone[0].x, gone[0].y, gone[0].z])
	ok("every repeated part with a viewing distance (%d) is drawn for whoever stands beside it" % n, bad.is_empty(), _list(bad))


## one table of materials serves every zone, and each adds its own by name (tools/key_clash.gd). The Long Quiet drew a ring with the Last Light's
## material: right in every picture that had both, magenta in the one that had not; and its felt was everybody's felt, once it was loaded
func _names() -> void:
	var mats: Object = host.get("mats")
	var zones: Dictionary = host.get("zones")
	var half: Array = its_zones().filter(func(id: String) -> bool:
		return not zones.has(id) or int(((zones[id] as Node).get("stats") as Dictionary).get("tris", 0)) == 0)
	ok("every zone was built to its end (%d)" % zones.size(), half.is_empty(), _list(half))      # (a script error in one stops it there and goes on)
	var two := Clash.clashes(mats, its_plan != Plan)
	ok("no name of a material (%d given by the zones) stands for two" % (mats.get("gave") as Dictionary).size(), two.is_empty(), _list(two))
	var not_own := Clash.borrowed(mats)
	ok("every zone is drawn with materials of its own or the common ones (%d names)" % (mats.get("asked") as Dictionary).size(), not_own.is_empty(), _list(not_own))
	_told()


## what there is to read and to look at stands in its rooms. (An error while a room takes its notes in ends that quietly, and the building is mute)
func _told() -> void:
	var zones: Dictionary = host.get("zones")
	var bad: Array = []
	var n := 0
	for id: String in its_notes:
		var want := 0
		for q: Dictionary in its_notes[id]:
			want += (q["at"] as Array).size() if q.has("at") else 1
		var have := (zones[id].get("uses") as Array).filter(func(u: Dictionary) -> bool: return u.has("note")).size()
		n += have
		if have != want:
			bad.append("%s: %d of %d" % [id, have, want])
	ok("every note stands in its room (%d in %d rooms)" % [n, its_notes.size()], bad.is_empty() and n > 0, _list(bad))
	# (what the visitor says is said by somebody of that State, to nobody: what others say to one, in quotation marks, may be anything)
	var out := RegEx.create_from_string("(?i)\\b(%s)\\b" % its_not_said)
	var said := RegEx.create_from_string("“[^”]*”")
	var words := 0
	bad.clear()
	var items: Dictionary = its_goods.get("ITEMS")
	for id: String in its_notes:
		for q: Dictionary in its_notes[id]:
			for f: String in ["text", "note"]:
				var t := said.sub(str(q.get(f, "")), "", true)
				words += t.split(" ", false).size()
				if out.search(t) != null:
					bad.append("%s %s: “%s”" % [id, q["id"], out.search(t).get_string()])
			if str(q.get("text", q.get("note", ""))).length() < 40:
				bad.append("%s %s: nothing is said of it" % [id, q["id"]])
	for id: String in items:
		var t := said.sub(str((items[id] as Dictionary).get("say", "")), "", true)
		words += t.split(" ", false).size()
		if out.search(t) != null:
			bad.append("%s: “%s”" % [id, out.search(t).get_string()])
	ok("nothing in them is said to whoever sits before the screen (%d words)" % words, bad.is_empty() and words > int(least["words"]), _list(bad))


# ------------------------------------------------------------------ what a hand can do
## what lies under a point of a zone, that is drawn: how far the first of it is below, metres (INF: nothing within a quarter)
func _under(tm: TriangleMesh, p: Vector3) -> float:
	var hit := tm.intersect_segment(p + Vector3(0, 0.05, 0), p - Vector3(0, 0.25, 0))
	return p.y - (hit["position"] as Vector3).y if not hit.is_empty() else INF


func _find(zone: String, what: String) -> Dictionary:
	for u: Dictionary in ((host.get("zones") as Dictionary)[zone].get("uses") as Array):
		if str(u.get("id", "")) == what or str(u["prompt"]) == what:
			return u
	return {}


## the zones that were to be built
func its_zones() -> Array:
	return host.get("its_order")


## an edge that is meant to be walked off: what lies under it catches one
func _caught(_drop: Dictionary) -> bool:
	return false


func _pre() -> String:
	return str(its_goods.get("PRE"))


## the thing itself, as a hand holds it (whoever asks frees it)
func _model(item: String) -> Node3D:
	return its_goods.call("model", item) if its_goods == Goods else its_goods.call("model", item, host.get("mats"))


func _laid(item: String) -> Array:
	var out: Array = []
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			if str(u.get("item", "")) == _pre() + item:
				out.append([zones[id], u])
	return out


func _things(ends := true) -> void:
	var zones: Dictionary = host.get("zones")
	var touch: Node = host.get("touch")
	var inv: RefCounted = touch.get("inv")
	var bag: Node = touch.get("bag")
	var sim: Node = host.get("sim")
	# --- the outlines, and the words
	var bad: Array = []
	var n := 0
	var kinds := {}
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			n += 1
			kinds[Things.kind_of(u)] = int(kinds.get(Things.kind_of(u), 0)) + 1
			if u.has("stands") or bool(u.get("view", false)):
				continue
			if Things.more(zones[id], Things.id_of(u)).is_valid():      # (its builder gives the shape itself: something that moves)
				continue
			if (u["shapes"] as Array).is_empty() if u.has("shapes") else (Things.boxes(id).get(Things.id_of(u), []) as Array).is_empty():
				bad.append("%s %s" % [id, Things.id_of(u)])
	ok("everything a hand can do something with has a shape to outline (%d: %s)" % [n, ", ".join(kinds.keys().map(func(k: String) -> String: return "%d to %s" % [kinds[k], k]))], bad.is_empty(), _list(bad))
	bad = []
	n = 0
	for id: String in zones:
		var views := {}      # (a prospect: its box is for the eye to be turned to, and nothing is outlined)
		for u: Dictionary in (zones[id].get("uses") as Array):
			if bool(u.get("view", false)):
				views[Things.id_of(u)] = true
		for q: String in Things.boxes(id):
			n += 1
			if not views.has(q) and Things.shapes(zones[id], q).is_empty():
				bad.append("%s %s" % [id, q])
	ok("and in every shape (%d) there is something to draw a line round" % n, bad.is_empty() and n > int(least["shapes"]), _list(bad))
	bad = []
	n = 0
	for id: String in zones:
		var whole := {}                    # a piece of furniture, and where: its meshes, one a stuff (as the room has them, not as sn_things.gd thinks)
		for c: Node in zones[id].get_children():
			if c is MultiMeshInstance3D and c.has_meta("piece"):
				for t: Transform3D in (c.get_meta("xfs", []) as Array):
					(whole.get_or_add("%s at %s" % [c.get_meta("piece"), (zones[id].transform * t).origin.snappedf(0.01)], []) as Array).append((c as MultiMeshInstance3D).multimesh.mesh)
		for q: String in Things.boxes(id):
			var got: Array = Things.shapes(zones[id], q)
			for w: String in whole:
				var has := (whole[w] as Array).filter(func(m: Mesh) -> bool: return got.any(func(g: Variant) -> bool: return g is Array and g[0] == m and w.ends_with(" at %s" % (g[1] as Transform3D).origin.snappedf(0.01))))
				n += int(not has.is_empty())
				if not has.is_empty() and has.size() < (whole[w] as Array).size():
					bad.append("%s %s: %d of the %d meshes of %s" % [id, q, has.size(), (whole[w] as Array).size(), w])
	ok("a piece of furniture is outlined whole, whatever it is made of (%d)" % n, bad.is_empty() and n > int(least["pieces"]), _list(bad))
	bad = []
	n = 0
	for id: String in zones:
		for r: Dictionary in (touch.call("_records", zones[id]) as Array):
			if r["kind"] == "store" and str(r["name"]) == "":
				n += 1
				if ((r["shapes"] as Callable).call() as Array).is_empty():
					bad.append(str(r["id"]))
	ok("a chest of drawers (%d) has a line round the whole of it, for whoever sees it from the side" % n, bad.is_empty() and n == int(least["chests"]), _list(bad))
	bad = []
	var items: Dictionary = its_goods.get("ITEMS")
	for it: String in items:
		var m := _model(it)
		var b := KItemThumbs.bounds(m)
		if str(items[it]["say"]).length() < 24 or b.size.length() < 0.02 or b.size[b.size.max_axis_index()] > 0.6 or absf(b.position.y) > 0.002:
			bad.append("%s: says %d letters, is %s, its foot at %.4f" % [it, str(items[it]["say"]).length(), b.size, b.position.y])
		m.free()
	ok("everything that can be carried (%d) is drawn, stands on its own foot and has something said about it" % items.size(), bad.is_empty(), _list(bad))
	# --- what lies about lies on something, with all four corners
	bad = []
	n = 0
	for id: String in its_lies:
		var L := Look.new()
		L.add(id, zones[id], func(g: Node) -> bool: return not str((zones[id] as Node).get_path_to(g)).contains("Lies_"))
		var tm: TriangleMesh = (L.get("_g") as Dictionary)[id]["tm"]
		for u: Dictionary in (zones[id].get("uses") as Array):
			if not u.has("on") or str(u["kind"]) != "take":
				continue
			n += 1
			var m: Node3D = u["shapes"][0]
			var b := KItemThumbs.bounds(m)
			var most := 0.0
			for q: Vector2 in [Vector2(0, 0), Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(0.4, 0.4), Vector2(-0.4, 0.4)]:
				var d := _under(tm, m.global_transform * (b.get_center() * Vector3(1, 0, 1) + Vector3(q.x * b.size.x, b.position.y, q.y * b.size.z)))
				most = d if absf(d) > absf(most) else most
			if absf(most) > 0.005:
				bad.append("%s %s at %s: %.0f mm" % [id, u["name"], u["on"], most * 1000.0])
	ok("what lies about (%d) lies on something, corner by corner" % n, bad.is_empty() and n > int(least["lies"]), _list(bad))
	# --- every drawer, lid and door: what is in it is in it, and seen in it
	bad = []
	n = 0
	for id: String in zones:
		for u: Dictionary in (zones[id].get("uses") as Array):
			if not u.has("part"):
				continue
			n += 1
			if not u.has("comp") or not u.has("inv"):
				bad.append("%s %s: nobody opens it" % [id, u["id"]])
				continue
			var want := 0
			var seen := 0
			for q: Variant in (u["with"] as Array):
				var k := int(q[1]) if q is Array else 1
				want += k
				seen += mini(k, 4)
				if not items.has(_pre() + str(q[0] if q is Array else q)):
					bad.append("%s %s: no such thing as %s" % [id, u["id"], q])
			var have := 0
			for st: Variant in (u["inv"].body as Array):
				have += int(st["n"]) if st != null else 0
			if have != want or (u.get("inside", []) as Array).size() != seen:
				bad.append("%s %s: %d of %d in it, %d of %d seen in it" % [id, u["id"], have, want, (u.get("inside", []) as Array).size(), seen])
			for m: Node3D in u.get("inside", []):
				var b := m.transform * KItemThumbs.bounds(m)
				var held := false
				for f: Array in (u["floors"] as Array):
					var c: AABB = f[1]
					held = held or (m.get_parent() == f[0] and b.position.x > c.position.x - 0.004 and b.end.x < c.end.x + 0.004 and b.position.z > c.position.z - 0.004 and b.end.z < c.end.z + 0.004 and b.end.y < c.end.y + 0.004 and absf(b.position.y - c.position.y) < 0.004)
				if not held:
					bad.append("%s %s: %s sticks out of it" % [id, u["id"], m.name])
			if not bool(touch.call("open", zones[id], u)) or str((touch.get("wood").call("active_compartment") as Dictionary).get("id", "")) != str(u["comp"]) or not (bag.get("store_win") as Control).visible:
				bad.append("%s %s: does not open" % [id, u["id"]])
			bag.call("close_store")
			if str((touch.get("wood").call("active_compartment") as Dictionary).get("id", "")) != "":
				bad.append("%s %s: does not shut" % [id, u["id"]])
	bag.call("close")
	ok("every drawer, lid and door (%d) opens, shuts, and holds what it is said to hold" % n, bad.is_empty() and n > int(least["parts"]), _list(bad))
	# --- taken, and laid down
	bad = []
	n = 0
	for id: String in its_lies:
		for u: Dictionary in (zones[id].get("uses") as Array).duplicate():
			if not u.has("item"):
				continue
			n += 1
			var had := int(inv.call("count", u["item"]))
			if not bool(touch.call("take", zones[id], u)) or int(inv.call("count", u["item"])) != had + int(u["n"]) or u in (zones[id].get("uses") as Array):
				bad.append("%s %s" % [id, u["name"]])
			inv.call("remove", u["item"], int(u["n"]))
	ok("what lies about (%d) can be taken, and is gone from where it lay" % n, bad.is_empty() and n > int(least["lies"]), _list(bad))
	inv.call("add", _pre() + "cup", 1)
	inv.call("remove", _pre() + "cup", 1)
	var before := _laid("cup").size()
	ok("a cup laid down is on the floor before one's feet, and can be taken again", bool(touch.call("put_down", _pre() + "cup", 1)) and _laid("cup").size() == before + 1
		and absf(((_laid("cup")[-1][0] as Node3D).transform * (_laid("cup")[-1][1]["on"] as Vector3)).y - (host.call("eye_feet") as Vector3).y) < 0.4)
	_own_things()
	# --- the keys themselves, as a hand presses them
	if ends:
		for q: Array in [[KEY_I, "[I] opens the bag, and shuts it"]]:
			await process_frame
			_tap(q[0])
			await process_frame
			var up: bool = (bag.get("win") as Control).visible
			_tap(q[0])
			await process_frame
			ok(q[1], up and not (bag.get("win") as Control).visible)
		_tap(KEY_I)
		await process_frame
		_tap(KEY_ESCAPE)
		await process_frame
		ok("Escape shuts it too", not (bag.get("win") as Control).visible)
		var hl: Node = touch.get("hl")
		for q: Array in [[KEY_ALT, "all", "Alt"], [KEY_CTRL, "goods", "Ctrl"]]:
			_key(q[0], true)
			for j in 30:
				await process_frame
			var got: Array = hl.call("shown")
			var other := got.filter(func(r: Array) -> bool: return not str(r[1]) in ["store", "take"]).size()
			ok("%s held outlines %d things (%d of them neither hold anything nor can be taken), and lets them go" % [q[2], got.size(), other], str(hl.get("showing")) == q[1] and got.size() > 0 and (other > 0) == (q[1] == "all"), str(got.slice(0, 6)))
			_key(q[0], false)
			for j in 40:
				await process_frame
			if str(hl.get("showing")) != "":
				ok("%s let go: nothing is outlined" % q[2], false)
		_end()


## what only this house has: the petition, the proxy with a voice, the residents' stores
func _own_things() -> void:
	var zones: Dictionary = host.get("zones")
	var touch: Node = host.get("touch")
	var bag: Node = touch.get("bag")
	var sim: Node = host.get("sim")
	var bad: Array = []
	var n := 0
	# --- the petition the visitor carries: three places to leave it, one after the other
	bad = []
	for q: Array in [["petitions", "Lay my own in the middle one", true], ["quiet", "Lay my own on the heap", true], ["roof", "Leave mine beside it", false]]:
		if not _offered(q[0], q[1]):
			bad.append("%s: not offered" % q[0])
			continue
		(_find(q[0], q[1])["act"] as Callable).call({})
		var there := _laid("petition")
		if bool(host.call("carries", "petition")) or _offered(q[0], q[1]) or there.size() != (1 if q[2] else 0):
			bad.append("%s: still carried, or not there" % q[0])
		elif q[2] and (not bool(touch.call("take", there[0][0], there[0][1])) or not bool(host.call("carries", "petition"))):
			bad.append("%s: cannot be taken back" % q[0])
	ok("the petition can be left in three places, and on two of them taken back", bad.is_empty(), _list(bad))
	# --- one of the proxies is somebody
	var folk: Array = (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return str(c["role"]) == "proxy" and str(c["act"]) in ["WORK", "SOCIALIZE"])
	if folk.size() >= 5:
		var said: Array = folk.slice(0, 5).map(func(c: Dictionary) -> String: return str(host.call("_known", c)))
		ok("the third proxy one speaks to is known by her voice, and stays the one", said[0] == "" and said[1] == "" and str(said[2]).contains("No. %s." % str(folk[2]["number"])) and said[3] == "" and said[4] == ""
			and str(host.call("_known", folk[2])).begins_with("It is speaking") and str((sim.call("describe", folk[2]) as Array)[0]).begins_with("No. "), str(said))
	else:
		ok("there are proxies to speak to", false, "%d at work" % folk.size())
	# --- the residents' stores
	bad = []
	n = 0
	var some_places := 0
	for pid: String in Goods.Text.STORES:
		if not (sim.get("places") as Dictionary).has(pid):      # ("near.dock.bales": what is said of one kind of thing in a place)
			continue
		some_places += 1
		var stock: Dictionary = (sim.get("places") as Dictionary)[pid]["stock"]
		var was := stock.duplicate()
		var some := false
		for id: String in zones:
			for u: Dictionary in (zones[id].get("uses") as Array):
				if str(u.get("place", "")) != pid:
					continue
				some = true
				n += 1
				(u["act"] as Callable).call({})
				var kg := 0.0
				var real := 0.0
				for st: Variant in (u["inv"].body as Array):
					kg += float(st["n"]) if st != null else 0.0
				for g: String in stock:
					real += float(stock[g])
				if not (bag.get("store_win") as Control).visible or not bool((bag.get("store_win") as Object).get("read_only")) or absf(kg - real) > 3.0 or ((bag.get("win") as Object).get("other_inv") as Callable).call() != null:
					bad.append("%s: %.0f kg of %.0f, or not sealed" % [u["id"], kg, real])
				bag.call("close")
		if not some:
			bad.append("%s: nothing of it can be looked into" % pid)
		if stock.hash() != was.hash():
			bad.append("%s: looking into it changed it" % pid)
	ok("the residents' stores (%d sorts of sack, crate, jar and bale in %d places) are looked into, and nothing leaves them" % [n, some_places], bad.is_empty(), _list(bad))


## the engine takes 32 lamps into a room's bounced light, the neighbours' that reach in from next door among them (sn_light.gd): of more than
## that it is chance which ones count, and a room is one brightness on one day and another on the next
func _bounce() -> void:
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		Light.choose(zones[id])
	var bad: Array = []
	var most := 0
	for id: String in zones:
		for q: Array in Light.places(zones, id):
			most = maxi(most, int(q[1]))
			if int(q[1]) > Light.PLACES:
				bad.append("%s while one stands in %s: %d" % [q[0], id, q[1]])
	ok("no room's bounced light has more than %d lamps to take in, its neighbours' among them (the most: %d)" % [Light.PLACES, most], bad.is_empty(), _list(bad))


## the tower's own skin hangs before the great windows of the House, the suites and the Last Light, turned outward: from inside it is not there
const SKIN := ["M_fac_prow", "M_fac_star"]
const OUT := ["gate", "petitions", "roof", "shell"]      # (from these one sees it from outside)

## the look audit with every zone's triangles in it
func _all_drawn() -> RefCounted:
	var t := Time.get_ticks_msec()
	var L := Look.new()
	var zones: Dictionary = host.get("zones")
	var names := {}
	for d: String in ["_m", "_two"]:
		var made: Dictionary = (host.get("mats") as Object).get(d)
		for k: String in made:
			if made[k] is Material:
				names[(made[k] as Material).get_instance_id()] = k
	var stuff := func(m: Material) -> String: return "" if m == null else str(names.get(m.get_instance_id(), m.resource_name))
	for id: String in zones:
		L.add(id, zones[id], func(n: Node) -> bool: return not str((zones[id] as Node).get_path_to(n)).contains("Blind_") and not String(n.name) in its_skin, stuff)
	if not its_skin.is_empty():
		L.add("skin", zones["shell"], func(n: Node) -> bool: return String(n.name) in its_skin, stuff)
	print("  %d triangles in %.1f s" % [L.tris, (Time.get_ticks_msec() - t) / 1000.0])
	return L


## whoever stands somewhere stands in a room, or between two (a walkway, a sill): room -> [zone, where one stands in it, how many square metres that is]
func _by_room() -> Dictionary:
	var rooms: Array = host.get("rooms")
	var by := {}
	for f: RefCounted in [a] + fine:
		var one: float = pow(float(f.get("step")), 2.0)
		for p: Vector3 in (f.get("pos") as PackedVector3Array):
			var at := ""
			var zn := ""
			for r: Dictionary in rooms:
				if p.y > float(r["y0"]) - 0.6 and p.y < float(r["y1"]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
					at = r["id"]
					zn = str(r.get("built", r["zone"]))
					break
			if at == "":
				var near := INF
				for r: Dictionary in rooms:
					if p.y > float(r["y0"]) - 2.2 and p.y < float(r["y1"]):
						for j in (r["wp"] as PackedVector2Array).size():
							var c := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), r["wp"][j], r["wp"][(j + 1) % (r["wp"] as PackedVector2Array).size()])
							var ds := c.distance_to(Vector2(p.x, p.z))
							if ds < near:
								near = ds
								zn = str(r.get("built", r["zone"]))
				at = zn + ", between"
			if not by.has(at):
				by[at] = [zn, PackedVector3Array(), 0.0]
			by[at][1].append(p)      # (not `as PackedVector3Array`: that is a copy, and the cell is lost)
			by[at][2] += one
	return by


## whatever stops one can be seen. The body is let go on from every place at the edge of the floor: from half a hand over the step it can climb
func _held() -> void:
	var t := Time.get_ticks_msec()
	var L := _all_drawn()
	var zones: Dictionary = host.get("zones")
	var space := host.get_world_3d().direct_space_state
	var body := CylinderShape3D.new()
	body.radius = 0.34
	body.height = 1.28
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = body
	q.exclude = [(host.get("walker") as CollisionObject3D).get_rid()]
	var asked := 0
	var bad: Array = []
	var by := _by_room()
	for at: String in by:
		var zn: String = by[at][0]
		if not zones.has(zn) or not look_in.is_empty() and not look_in.has(zn):
			continue
		var feet := PackedVector3Array()
		var ways := PackedVector3Array()
		for p: Vector3 in (by[at][1] as PackedVector3Array):
			q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 1.10, 0))
			for k in 8:
				var d := Vector3(cos(TAU * k / 8.0), 0, sin(TAU * k / 8.0))
				q.motion = d * 0.6
				var far := space.cast_motion(q)
				if far[1] < 1.0 and far[0] > 0.0:
					feet.append(p + d * 0.6 * far[0])
					ways.append(d)
		asked += feet.size()
		var ids: Array = [zn] + ((zones[zn].get("spec") as Dictionary).get("sees", []) as Array) + (["skin"] if zn in OUT else [])
		var by_body := {}      # (one body, one line: how often, and where it is worst)
		for g: Dictionary in L.held(ids, feet, ways, 0.3):
			q.transform = Transform3D(Basis.IDENTITY, (g["p"] as Vector3) + Vector3(0, 1.10, 0) + (g["d"] as Vector3) * 0.08)
			var hits := space.intersect_shape(q, 1)
			if hits.is_empty():      # (it had only brushed what it was leaving: from here it goes on)
				continue
			var who := _thing(a.call("_what", hits[0]))
			if not by_body.has(who):
				by_body[who] = [0, g["p"], g["d"], who, 0.0]
			by_body[who][0] += 1
			if float(g["wide"]) > float(by_body[who][4]):
				by_body[who] = [by_body[who][0], g["p"], g["d"], who, g["wide"]]
		var inv: Transform3D = ((host.get("frames") as Dictionary)[zn] as Transform3D).affine_inverse()
		for c: String in by_body:
			var o: Array = by_body[c]
			var d3: Vector3 = inv.basis * (o[2] as Vector3)
			var line := "%s: stopped %.2f m before anything one sees, at %s going (%.1f, %.1f), %d times, by %s" % [at, o[4], l(o[1]), d3.x, d3.z, o[0], o[3]]
			if int(o[0]) >= 3:
				bad.append([o[4], line])
			elif verbose:
				print("       small, ", line)
	bad.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	print("  stopped %d times, %.1f million rays, in %.1f s" % [asked, L.rays / 1e6, (Time.get_ticks_msec() - t) / 1000.0])
	ok("whatever stops a visitor can be seen", bad.is_empty() and asked > 0, _list(bad.map(func(x: Array) -> String: return x[1]), 200))


## no lamp lights a room through its wall. Most lamps here throw no shadow, for the sake of the frame: they light what is in their reach, whatever stands
## between, and the servants' passage had one amber wall by the light of the room beside it. A lamp none of whose light can come to a room by itself
## gets a shadow, or a shorter reach
func _lamps(share: float) -> void:
	var t := Time.get_ticks_msec()
	var L := _all_drawn()
	var zones: Dictionary = host.get("zones")
	var by := _by_room()
	var bad: Array = []
	var n := 0
	var asked := {}
	var stand := {}
	var few: RefCounted = null
	var some_know := 0
	if its_casts != 0:
		few = Look.new()
		for id: String in zones:
			few.add(id, zones[id], func(q: Node) -> bool: return (q as VisualInstance3D).layers & its_casts != 0 and not str((zones[id] as Node).get_path_to(q)).contains("Blind_"))
	for at: String in by:
		var zn: String = by[at][0]
		if not zones.has(zn) or not look_in.is_empty() and not look_in.has(zn):
			continue
		var inv: Transform3D = ((host.get("frames") as Dictionary)[zn] as Transform3D).affine_inverse()
		var cells: PackedVector3Array = by[at][1]
		var box := AABB(cells[0], Vector3.ZERO)
		for p: Vector3 in cells:
			box = box.expand(p)
		box = box.grow(6.0)
		var own: Array = []
		var list: Array = []
		var lamps: Array = (zones[zn].get("lamps") as Array).duplicate()
		var bit: int = (zones[zn] as Node).call("layers")
		var whose := {}
		for o: String in zones:      # (and those of a neighbour that have been told to light what stands here: bn_zone.gd, lights_too)
			if o != zn and int((zones[o] as Node).call("layers")) != bit:
				for l: Light3D in (zones[o].get("lamps") as Array):
					if l.light_cull_mask & bit != 0:
						lamps.append(l)
						whose[l] = o + "'s "
		for l: Light3D in lamps:
			var e := l.light_energy * l.light_color.srgb_to_linear().get_luminance()
			var half := l.shadow_enabled and its_casts != 0 and l.shadow_caster_mask == its_casts
			if (l.shadow_enabled and not half) or not l.visible or e <= 0.0 or not (l is OmniLight3D or l is SpotLight3D):
				continue
			if l.has_meta("stands"):
				stand[l.get_meta("stands")] = true
				continue
			var spot := l is SpotLight3D
			var r: float = (l as SpotLight3D).spot_range if spot else (l as OmniLight3D).omni_range
			if not box.grow(r).has_point(l.global_position):
				continue
			var q := {"p": l.global_position, "r": r, "e": e, "att": (l as SpotLight3D).spot_attenuation if spot else (l as OmniLight3D).omni_attenuation}
			if spot:
				q.merge({"d": -l.global_basis.z, "ang": deg_to_rad((l as SpotLight3D).spot_angle), "edge": (l as SpotLight3D).spot_angle_attenuation})
			if half:
				q["by"] = few
				some_know += 0 if asked.has(l) else 1
			own.append(l)
			list.append(q)
			asked[l] = true
		if list.is_empty():
			continue
		var want := clampf(2500.0 + 90.0 * float(by[at][2]), 4000.0, 40000.0) * look_rays * share
		var eyes := PackedVector3Array()
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([at, 11])
		for i in maxi(1, ceili(want / 24.0)):
			var p := cells[rng.randi() % cells.size()]
			eyes.append(p + Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(1.3, 1.72), rng.randf_range(-0.1, 0.1)))
		var got: Array = []
		for g: Array in _together(zn, eyes):
			var some: Array = L.shines(g[0], g[1], 24, list, hash(at))
			if got.is_empty():
				got = some
				continue
			for j in some.size():      # (the same lamps, asked with other rooms open to one: it adds up)
				if float(some[j]["most"]) > float(got[j]["most"]):
					got[j]["most"] = some[j]["most"]
					got[j]["p"] = some[j]["p"]
				for q: String in ["lost", "free", "n"]:
					got[j][q] += some[j][q]
		n += eyes.size() * 24
		for j in got.size():
			var o: Dictionary = got[j]
			var mean := float(o["lost"]) / (eyes.size() * 24)
			if float(o["lost"]) < 9.0 * float(o["free"]) or int(o["n"]) < 6 or (mean < 0.001 and (float(o["most"]) < 0.04 or mean < 0.00005)):
				if verbose and float(o["lost"]) > 9.0 * float(o["free"]) and float(o["most"]) > 0.012:
					print("       small, %s: %s%s, %.5f on the average, %.3f at most" % [at, whose.get(own[j], ""), (own[j] as Node).name, mean, o["most"]])
				continue
			var a3: Vector3 = inv * (list[j]["p"] as Vector3)
			var b3: Vector3 = inv * (o["p"] as Vector3)
			bad.append([mean, "%s: %s%s at (%.2f, %.2f, %.2f), e %.2f, reach %.1f: %.4f on the average, %.3f at (%.2f, %.2f, %.2f)" % [at, whose.get(own[j], ""), (own[j] as Node).name, a3.x, a3.y, a3.z,
				(own[j] as Light3D).light_energy, list[j]["r"], mean, o["most"], b3.x, b3.y, b3.z]])
	bad.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	print("  %.1f million rays for %d lamps without a shadow%s in %.1f s" % [n / 1e6, asked.size() - some_know, " and %d whose shadow knows only some things" % some_know if some_know > 0 else "", (Time.get_ticks_msec() - t) / 1000.0])
	print("       not asked, they stand for a whole surface: %s" % ", ".join(stand.keys()))
	ok("no lamp lights a room through its wall", bad.is_empty(), _list(bad.map(func(q: Array) -> String: return q[1]), 200))


## what is drawn together for whoever stands in this zone: [[the zones, those places from which it is these], ...]. Another house may show some of its
## neighbours near a door only
func _together(zn: String, eyes: PackedVector3Array) -> Array:
	return [[[zn] + ((((host.get("zones") as Dictionary)[zn] as Node).get("spec") as Dictionary).get("sees", []) as Array), eyes]]


func _look(share: float) -> void:
	var t := Time.get_ticks_msec()
	var L := _all_drawn()
	var zones: Dictionary = host.get("zones")
	var rooms: Array = host.get("rooms")
	var by := _by_room()
	var open := {}
	for r: Dictionary in rooms:
		if r.get("open", false):
			open[r["id"]] = r
	var bad: Array = []
	var thin: Array = []
	var n := 0
	var on := {}      # each place -> those beside it to which one can go (each two once)
	if its_across:
		for f: RefCounted in [a] + fine:
			var star: AStar3D = f.get("star")
			var pos: PackedVector3Array = f.get("pos")
			for i: int in star.get_point_ids():
				var to := PackedVector3Array()
				for j: int in star.get_point_connections(i):
					if j > i and pos[i].distance_to(pos[j]) < 1.2:
						to.append(pos[j])
				if not to.is_empty():
					on[pos[i]] = to
	for at: String in by:
		var zn: String = by[at][0]
		if not zones.has(zn) or not look_in.is_empty() and not look_in.has(zn):
			continue
		var cells: PackedVector3Array = by[at][1]
		var want := clampf(80000.0 + 3000.0 * float(by[at][2]), 80000.0, 600000.0) * look_rays * share
		var again := maxi(1, ceili(want / (cells.size() * 64.0)))
		var eyes := PackedVector3Array()
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([at, 7])
		for i in again:
			for p: Vector3 in cells:
				eyes.append(p + Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(1.5, 1.72), rng.randf_range(-0.1, 0.1)))
		var skin: Array = ["skin"] if zn in its_out and not its_skin.is_empty() else []
		var got: Array = []
		for g: Array in _together(zn, eyes):
			got.append_array(L.look((g[0] as Array) + skin, g[1], clampi(ceili(want / eyes.size()), 3, 64), hash(at), not open.has(at) and zn not in ["shell"]))
		got = got.filter(func(q: Dictionary) -> bool: return q["what"] != "nothing" or not _to_the_sky(zn, q["eye"], q["d"], open))
		var solid: Array = got.filter(func(q: Dictionary) -> bool: return q["what"] == "inside" and not _soft(L.names[q["who"]]))
		for g: Array in _together(zn, cells):
			solid.append_array(L.stands((g[0] as Array) + skin, g[1]).filter(func(q: Dictionary) -> bool: return not _soft(L.names[q["who"]]) and not _is_solid(q["p"])))
		if its_across:      # (from each place to the ones beside it)
			for g2: Array in _together(zn, cells):
				var fr := PackedVector3Array()
				var to := PackedVector3Array()
				for p: Vector3 in (g2[1] as PackedVector3Array):
					for q2: Vector3 in (on.get(p, PackedVector3Array()) as PackedVector3Array):
						fr.append(p)
						to.append(q2)
				solid.append_array(L.across((g2[0] as Array) + skin, fr, to).filter(func(q: Dictionary) -> bool: return not _soft(L.names[q["who"]])))
		var g: Array = L.gathered(got.filter(func(q: Dictionary) -> bool: return q["what"] != "inside"))
		var inv: Transform3D = ((host.get("frames") as Dictionary)[zn] as Transform3D).affine_inverse()      # (places are said in the axes of the zone one looks from)
		n += eyes.size()
		for q: Dictionary in g:
			var nm: Array = L.names[q["who"]]
			var part_of := float(q["n"]) / (eyes.size() * clampi(ceili(want / eyes.size()), 3, 64)) * 1e6
			var p3: Vector3 = inv * (q["p"] as Vector3)
			var e3: Vector3 = inv * (q["eye"] as Vector3)
			var line := "%s %s/%s at (%.2f, %.2f, %.2f): %d rays (%.0f in a million) from %d places, the nearest %.1f m off at (%.2f, %.2f, %.2f)" % ["the back of" if q["what"] == "back" else "NOTHING beside",
				nm[0], nm[1], p3.x, p3.y, p3.z, q["n"], part_of, q["eyes"], q["near"], e3.x, e3.y, e3.z]
			if part_of >= 12.0 and int(q["n"]) >= 3:
				bad.append("%s: %s" % [at, line])
			elif verbose and int(q["n"]) >= 2:
				print("       small, %s: %s" % [at, line])
		for q: Dictionary in L.things(solid):
			var where: Array = (q["at"] as Array).map(func(e: Array) -> String:
				var p4: Vector3 = inv * (e[0] as Vector3)
				return "(%.2f, %.2f, %.2f)" % [p4.x, p4.y, p4.z])
			thin.append("%s: one %s %s/%s, %d times: %s" % [at, {"inside": "stands inside", "across": "goes across"}.get(q["what"], "walks through"), L.names[q["who"]][0], L.names[q["who"]][1], q["n"], " ".join(where)])
	print("  %.1f million rays from %d places in %.1f s" % [L.rays / 1e6, n, (Time.get_ticks_msec() - t) / 1000.0])
	ok("what looks solid is solid", thin.is_empty(), _list(thin, 200))
	ok("nobody sees the back of a face, or out of the house through a crack", bad.is_empty(), _list(bad, 200))


## what is drawn and cannot be seen from anywhere. Much of that is honest work (the end of a beam in its wall); a lamp is not
func _unseen() -> void:
	var t := Time.get_ticks_msec()
	var L := _all_drawn()
	var zones: Dictionary = host.get("zones")
	var by := _by_room()
	var eyes := {}
	var sees := {} if its_skin.is_empty() else {"skin": ["shell"]}
	for at: String in by:
		var zn: String = by[at][0]
		if not zones.has(zn):
			continue
		if not eyes.has(zn):
			eyes[zn] = PackedVector3Array()
			sees[zn] = (["skin"] if zn in its_out and not its_skin.is_empty() else [])
			for g: Array in _together(zn, by[at][1]):
				for o: String in g[0]:
					if o != zn and o not in sees[zn]:
						(sees[zn] as Array).append(o)
		for p: Vector3 in (by[at][1] as PackedVector3Array):
			eyes[zn].append(p + Vector3(0, 1.62, 0))
	var got: Array = L.unseen(eyes, sees)
	var kinds := {}
	var lost: Array = []
	var sunk: Array = []
	for q: Dictionary in got:
		var nm: Array = L.names[q["who"]]
		var zn: String = q["id"]
		if not (host.get("frames") as Dictionary).has(zn) or not look_in.is_empty() and not look_in.has(zn):
			continue
		var p3: Vector3 = ((host.get("frames") as Dictionary)[zn] as Transform3D).affine_inverse() * (q["p"] as Vector3)
		var k := "%s %s/%s" % [zn, nm[0], nm[1]]
		if int(q["asked"]) >= 8 and float(q["sunk"]) > 0.9 * float(q["asked"]):
			var over: Array = (q["by"] as Dictionary).keys()
			over.sort_custom(func(x: int, y: int) -> bool: return int(q["by"][x]) > int(q["by"][y]))
			var lid: Array = L.names[over[0]]
			sunk.append("%s at (%.2f, %.2f, %.2f), %.2f m across, %d faces, in %d places, under %s/%s" % [k, p3.x, p3.y, p3.z, q["size"], q["n"], q["of"], lid[0], lid[1]])
			# (a sill with a floor laid over it is two to six faces, and honest; so is what a thing hides in itself, a clock its works, and gold let into gold: a joint)
			if (str(nm[1]).begins_with("g.") or nm[1] in ["gilt", "gilt.m", "gold.cast"]) and int(q["n"]) > 8 and nm[0] != lid[0] and nm[1] != lid[1] and not str(lid[0]).begins_with("C_"):
				lost.append(sunk[sunk.size() - 1])
		if not kinds.has(k):
			kinds[k] = [0, 0, []]
		kinds[k][0] += 1
		kinds[k][1] += int(q["n"]) * int(q["of"])
		if (kinds[k][2] as Array).size() < (24 if verbose else 5):
			kinds[k][2].append("(%.2f, %.2f, %.2f) %.2f m" % [p3.x, p3.y, p3.z, q["size"]])
	var keys: Array = kinds.keys()
	keys.sort_custom(func(x: String, y: String) -> bool: return int(kinds[x][0]) > int(kinds[y][0]))
	var faces := 0
	for k: String in keys:
		faces += int(kinds[k][1])
		print("       %4d things, %6d faces: %s: %s" % [kinds[k][0], kinds[k][1], k, "; ".join(kinds[k][2])])
	print("  %d things that nobody can see, %d faces of %d, in %.1f s; %d of them are IN something:" % [got.size(), faces, L.tris, (Time.get_ticks_msec() - t) / 1000.0, sunk.size()])
	for s: String in sunk:
		print("       in: ", s)
	# and the things of which nothing at all is seen: somebody made them (a hidden board for a lamp's shadow is one, and rightly)
	for q: Dictionary in L.whole(got):
		var zn: String = q["id"]
		if (host.get("frames") as Dictionary).has(zn) and (look_in.is_empty() or look_in.has(zn)):
			var p3: Vector3 = ((host.get("frames") as Dictionary)[zn] as Transform3D).affine_inverse() * (q["p"] as Vector3)
			print("       whole: %s %s at (%.2f, %.2f, %.2f), %.2f m, %d faces, in %d places" % [zn, q["name"], p3.x, p3.y, p3.z, q["size"], q["n"], q["of"]])
	ok("no light and no gilding lies buried in something", lost.is_empty(), _list(lost, 80))


## what one may walk through: water (one wades), snow, a sheet of paper, a cloth hung in a door
func _soft(nm: Array) -> bool:
	for s: String in ["water", "snow", "parch", "packet", "musl", "curtain"]:
		if str(nm[1]).begins_with(s) or str(nm[0]).contains(s):
			return true
	return false


## is there a body where a drawn top is? (The flood tries a body from a step's height up, so it stands with its middle over the edge of a kerb or
## a bench that is solid all the same: the visitor's own foot does not)
func _is_solid(p: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(0.1, 0.3, 0.1)      # (not a ray: that one goes down between two boxes that meet)
	q.shape = b
	q.transform = Transform3D(Basis.IDENTITY, p)
	return not root.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## out through what is open to the sky: the well's mouth, and the portal
func _to_the_sky(zn: String, p: Vector3, d: Vector3, open: Dictionary) -> bool:
	var well: Vector3 = (host.get("frames") as Dictionary)["well"].origin
	if d.y > 0.0 and p.y < 344.5:
		var q := p + d * ((344.5 - p.y) / d.y)
		if Vector2(q.x - well.x, q.z - well.z).length() < 28.5:
			return true
	if zn in ["gate", "petitions"]:
		for s in range(1, 120):
			var q := p + d * float(s)
			for id: String in open:
				if str(open[id]["zone"]) == "gate" and q.y > float(open[id]["y0"]) - 0.5 and Geometry2D.is_point_in_polygon(Vector2(q.x, q.z), open[id]["wp"]):
					return true
	return false


func _people() -> void:
	var sp: RefCounted = its_sim_plan.call("make")
	var walk: RefCounted = sp.get("walk")
	var tag: PackedStringArray = walk.get("tag")      # ("in": behind a curtained door, where nothing is drawn and nobody is seen)
	var pos: PackedVector3Array = walk.get("pos")
	var key: PackedStringArray = walk.get("key_of")
	var stand: Array = []
	var no_floor: Array = []
	var away: Array = []
	var ways: Array = []
	var n := 0
	var high := 0
	for pid: String in (sp.get("places") as Dictionary):
		var p: Dictionary = sp.get("places")[pid]
		if tag[int(p["node"])] == "in" or str(p["kind"]) == "home":
			continue
		# the galleries over the Forum: their people are seen from the square, the lift does not stop there and they have no collider
		if pid.begins_with("rail."):
			high += (p["spots"] as Array).size()
			continue
		for i in (p["spots"] as Array).size():
			var q: Vector3 = p["spots"][i]
			if tag[int(p["spot_node"][i])] == "in" or not _asked(q):
				continue
			n += 1
			var f: Dictionary = a.call("floor_at", q.x, q.z, q.y, 0.35, 0.5)
			if f.is_empty() or absf(float(f["y"]) - q.y) > 0.14:
				no_floor.append("%s spot %d at %s: %s" % [pid, i, l(q), "no floor" if f.is_empty() else "the floor is %.2f off" % (float(f["y"]) - q.y)])
			var s: Dictionary = a.call("stands", q, 0.18, 0.45, 1.6)
			if not s.is_empty():
				stand.append({"p": q, "t": "%s spot %d at %s: in %s" % [pid, i, l(q), _thing(s["what"])]})
			elif int(a.call("near", q, 1.1, 0.5)) < 0:
				away.append("%s spot %d at %s" % [pid, i, l(q)])
			var g: Dictionary = a.call("sweep", pos[int(p["spot_node"][i])], q, 0.16, 0.45, 1.6)
			if not g.is_empty() and s.is_empty():
				ways.append({"p": g["p"], "t": "%s: node %s to spot %d, at %s: %s" % [pid, key[int(p["spot_node"][i])], i, l(g["p"]), _thing(g["what"])]})
	print("       %d spots on the galleries over the Forum left out: a visitor cannot go there" % high)
	ok("nobody stands in a wall, a desk or a statue (%d spots)" % n, stand.is_empty(), _list(stand.map(func(q: Dictionary) -> String: return q["t"]), 40))
	ok("... and each has a floor under it", no_floor.is_empty(), _list(no_floor))
	ok("... and can be walked up to", away.is_empty(), _list(away))
	var links := 0
	var kinds := {}
	for i in pos.size():
		for e: Array in (walk.get("adj") as Array)[i]:
			if int(e[0]) < i or tag[i] == "in" or tag[int(e[0])] == "in" or not _asked(pos[i]) or not _asked(pos[int(e[0])]):
				continue
			kinds[e[2]] = int(kinds.get(e[2], 0)) + 1
			if str(e[2]) != "walk" and str(e[2]) != "stair":
				continue
			links += 1
			var g: Dictionary = a.call("sweep", pos[i], pos[int(e[0])], 0.16, 0.45, 1.6)
			if not g.is_empty():
				ways.append({"p": g["p"], "t": "%s to %s, at %s: %s" % [key[i], key[int(e[0])], l(g["p"]), _thing(g["what"])]})
	ok("nobody's way (%d of them) goes through one" % links, ways.is_empty(), "%s%s" % [str(kinds), _list(ways.map(func(q: Dictionary) -> String: return q["t"]), 60)])


## (another house's test: is this place in a part of it that is there?)
func _asked(_p: Vector3) -> bool:
	return true


func _thing(q: Dictionary) -> String:
	if q.is_empty():
		return "something"
	return "%s, a shape %.2f x %.2f x %.2f round %s" % [str(q["body"]).get_file(), q["size"].x, q["size"].y, q["size"].z, l(q["at"])]


# ------------------------------------------------------------------ the visitor
var steps: Array = []
var at := 0
var run := {}


func _lift() -> Dictionary:
	return (host.get("zones") as Dictionary)["well"].get_meta("lift")


func _cage(dx: float, stop: int) -> Vector3:
	return Kit.radial(Well.LIFT_A, 0.0, Well.LIFT_R) * Vector3(dx, float(Well.STOPS[stop][0]) + 0.05, 0)


## the walker in the undercroft's own axes
func _und() -> Vector3:
	return ((host.get("frames") as Dictionary)["undercroft"] as Transform3D).affine_inverse() * (host.get("walker") as Node3D).global_position


func _boat() -> Dictionary:
	return ((host.get("zones") as Dictionary)["undercroft"] as Node).get_meta("boat")


## call the lift at stop i, ride to stop j, step out
func _ride(i: int, j: int) -> Array:
	var out: Array = [["call", i], ["until", "the lift comes to %s" % Well.STOPS[i][1], func() -> bool: return int(_lift()["at"]) == i, 70.0], ["wait", 0.8],
		["go", "well", _cage(float(Well.STOPS[i][2]) * 2.3, i)], ["line", "well", _cage(0.0, i)]]
	var s := signi(j - i)
	var q := i
	while q != j:
		q += s
		var k := q
		out.append(["use", "well", "Up" if s > 0 else "Down", 0])
		out.append(["until", "it stops at %s" % Well.STOPS[k][1], func() -> bool: return int(_lift()["at"]) == k, 70.0])
	out.append(["wait", 0.8])
	out.append(["line", "well", _cage(float(Well.STOPS[j][2]) * 2.7, j)])
	return out


func _route() -> void:
	var th := func(a0: float, y: float, zz: float) -> Vector3: return Kit.radial(a0, y, 0.0) * Vector3(16.7, 0.0, zz)
	var past := func(i: int, deg: float) -> Vector3:      # so many degrees up from the start of the i-th landing with a name
		return th.call(float(Throat.gate(i)["a1"]) - deg_to_rad(deg), Throat.gate(i)["y1"], 0.0)
	var has := func(f: String) -> Callable: return func() -> bool: return host.call("has", f)
	var act := func(z: String) -> Callable: return func() -> bool: return str(host.get("active")) == z
	var door := func(z: String, k: String) -> Dictionary: return (host.get("zones") as Dictionary)[z].get_meta(k)
	steps = [
		["name", "gate"],
		["use", "gate", "Step off the white stone", 0], ["use", "gate", "Bow", 0],
		["name", "petitions"],
		["use", "petitions", "Fill in a petition", 3], ["ok", "a petition is in one's hand", func() -> bool: return host.call("flag", "petition") == 3],
		["use", "petitions", "Give it up", 0], ["ok", "a tally is given for it", has.call("tally")],
		["use", "petitions", "Nod its head for it", 0],
		["name", "register"],
		["use", "register", "Ask the ancestor", 0], ["use", "register", "Read the top capsule", 0]]
	steps.append_array(_spiral())
	steps.append_array([
		["name", "undercroft"],
		["go", "undercroft", Vector3(3.4, 0, -28.0)], ["line", "undercroft", Vector3(6.05, -0.8, -28.0)], ["line", "undercroft", Vector3(5.9, -1.6, -24.6)],
		["ok", "one can go down into the water", func() -> bool: return _und().y < -1.45],
		["line", "undercroft", Vector3(5.95, -0.8, -27.4)], ["line", "undercroft", Vector3(3.4, 0, -28.0)],
		["ok", "... and up out of it", func() -> bool: return _und().y > -0.1],
		["use", "undercroft", "Look at the Sleeper", 0],
		["go", "undercroft", Vector3(-3.4, 0, -70.0)], ["line", "undercroft", Vector3(-6.0, -0.8, -70.0)],
		["until", "the boat lies at its stage", func() -> bool: return float(_boat()["hold"]) > 1.0, 180.0], ["line", "undercroft", Vector3(-6.94, -0.8, -70.3)], ["wait", 0.5],
		["ok", "... and one can step on", func() -> bool: return bool(_boat()["aboard"])],
		["do", func() -> void: _boat().merge({"called": true, "yaw0": host.get("yaw"), "p0": _und()}, true)], ["wait", 14.0],
		["ok", "... and is taken along", func() -> bool: return bool(_boat()["aboard"]) and _und().distance_to(_boat()["p0"]) > 9.0],
		["until", "... and brought back", func() -> bool: return float(_boat()["hold"]) > 1.0, 90.0],
		["ok", "... to where one stepped on, and facing the way one faced", func() -> bool: return bool(_boat()["aboard"]) and _und().distance_to(_boat()["p0"]) < 0.5 and absf(wrapf(float(host.get("yaw")) - float(_boat()["yaw0"]), -PI, PI)) < 0.1],
		["line", "undercroft", Vector3(-5.9, -0.8, -70.0)], ["line", "undercroft", Vector3(-3.4, 0, -70.0)],
		["use", "undercroft", "Touch the line in the wall", 0],
		["name", "throat"],
		["use", "throat", "Drink", 0], ["use", "throat", "Look at what is left here", 0],
		["go", "throat", past.call(0, 4.0)], ["do", func() -> void: host.set("pitch", 0.0)], ["wait", 1.6],
		["ok", "the Closed Eye stays shut to a face that looks at it", func() -> bool: return float(door.call("throat", "eye_door")["open"]) < 0.02],
		["use", "throat", "Lower the eyes", 0], ["until", "... and opens to a bowed one", func() -> bool: return float(door.call("throat", "eye_door")["open"]) > 0.6, 8.0],
		["go", "throat", past.call(0, 20.0)],
		["go", "throat", past.call(1, 6.0)], ["use", "throat", "Put on the mask", 0], ["ok", "one has a mask on", has.call("mask")],
		["go", "throat", past.call(1, 47.0)],
		["go", "throat", past.call(2, 9.0)], ["until", "the Visor reads one", has.call("read"), 9.0], ["go", "throat", past.call(2, 23.0)], ["use", "throat", "Look at the mask", 0],
		["use", "throat", "Call the trunk car", 0], ["until", "the trunk car comes up in the Roll", func() -> bool: return str(host.get("active")) == "roll" and not (host.get("_ride") as Dictionary).has("t"), 8.0],
		["name", "roll"],
		["use", "roll", "Read the open page", 0],
		["name", "forum"],
		["use", "well", "Look at the masks", 0], ["use", "well", "Read the water", 0], ["use", "well", "Take a bowl of tea", 0]])
	steps.append_array(_ride(2, 3))
	steps.append_array([
		["name", "balconies"],
		["go", "well", Kit.facing_in(deg_to_rad(Well.FACES[4]), Well.BALC + 0.05, Well.AP) * Vector3(0.4, 0, 1.3)],
		["ok", "one stands out over the square", func() -> bool: return Vector2(_well_at().x, _well_at().z).length() < Well.AP - 0.9 and absf(_well_at().y - Well.BALC) < 0.2],
		["use", "well", "Fold one and let it go", 0], ["ok", "... and a paper bird is in the air", func() -> bool: return host.call("has", "bird_let_go") and _fliers() > 0],
		["wait", 1.0]])
	steps.append_array(_ride(3, 4))
	steps.append_array([
		["use", "well", "Pick it up", 0],
		["name", "house"],
		["use", "house", "Put a hand in the water", 0], ["use", "house", "Look out", 0], ["use", "house", "Pour a cup", 0],
		["name", "kept"],
		["use", "suite_kept", "Look along the faces", 0], ["use", "suite_kept", "Address the Heir", 0], ["use", "suite_kept", "Push the screen", 0], ["wait", 2.0],
		["line", "suite_kept", Vector3(-2.1, 0, -15.5)], ["line", "suite_kept", Vector3(-2.1, 0, -18.4)],
		["use", "suite_kept", "Look at the giant", 0], ["use", "suite_kept", "Look through the visor", 0], ["use", "suite_kept", "Read the letter", 0],
		["use", "suite_kept", "Look at the robe", 0], ["use", "suite_kept", "Lay a hand on it", 0], ["wait", 1.0],
		["use", "suite_kept", "Push the screen", 0], ["wait", 2.0], ["line", "suite_kept", Vector3(-2.1, 0, -17.5)], ["line", "suite_kept", Vector3(-2.1, 0, -14.6)],
		["name", "held"],
		["use", "suite_held", "Ring for the steward", 0], ["wait", 4.0], ["use", "suite_held", "Address the Heir", 0],
		["line", "suite_held", Vector3(2.1, 0, -15.4)], ["line", "suite_held", Vector3(2.1, 0, -18.4)],
		["use", "suite_held", "Look through the keyhole", 0], ["use", "suite_held", "Look at the stand", 0], ["use", "suite_held", "Read the letter", 0],
		["until", "the woken suite draws its screen shut behind one", func() -> bool: return float((((host.get("zones") as Dictionary)["suite_held"] as Node).get_meta("wake") as Dictionary)["t"]) > 29.0, 34.0],
		["use", "suite_held", "Push the screen", 0], ["wait", 2.0], ["line", "suite_held", Vector3(2.1, 0, -17.5)], ["line", "suite_held", Vector3(2.1, 0, -14.6)],
		["go", "house", Vector3(3.1, 0, -5.2)]])
	steps.append(["name", "gallery"])
	steps.append_array(_ride(4, 5))
	steps.append_array([
		["use", "gallery", "Look up", 0], ["use", "gallery", "Bow", 0], ["use", "gallery", "Read the plate", 0],
		["name", "lastlight"],
		["use", "lastlight", "Turn round", 0], ["use", "lastlight", "Leave the shoes here", 0], ["use", "lastlight", "Dip both hands in", 0], ["use", "lastlight", "Look behind the cloth", 0],
		["until", "the living's door has shut behind one", func() -> bool: return _open("lastlight", "Unrobe") < 0.05, 6.0],
		["use", "lastlight", "Look into the slot", 0], ["use", "lastlight", "Look at the stone", 0], ["use", "lastlight", "Lie down", 0],
		["until", "one wakes in the Quiet", func() -> bool: return str(host.get("active")) == "quiet" and not (host.get("_ride") as Dictionary).has("t"), 20.0],
		["name", "quiet"],
		["use", "quiet", "Listen", 0], ["use", "quiet", "Look through the letters", 0], ["ok", "... and one's petition is there, unopened", func() -> bool: return host.call("has", "found_petition") or not host.call("has", "tally")],
		["use", "quiet", "Read what is on the desk", 0], ["use", "quiet", "Listen at the door", 0],
		["use", "quiet", "Push", 0], ["wait", 2.0], ["ok", "the last door does not open to the one it keeps", func() -> bool: return _open("quiet", "Inward") < 0.02 or host.call("has", "proxy")],
		["use", "quiet", "Put on the proxy's face", 0], ["use", "quiet", "Push", 0], ["until", "... and opens to a proxy", func() -> bool: return _open("quiet", "Inward") > 0.8, 8.0],
		["name", "ring"]])
	steps.append_array(_ride(6, 7))
	steps.append_array([
		["name", "roof"],
		["use", "roof", "Turn the wheel", 0], ["until", "... and the square two hundred metres down goes dark", func() -> bool: return _noon().y < 0.05, 8.0],
		["use", "roof", "Read the table", 0], ["use", "roof", "Take a leaf of the tea", 0], ["use", "roof", "Look down", 0],
		["until", "... the eye goes out over the rail and looks down the well", func() -> bool: return _over() < 0.05 and float(host.get("pitch")) < -0.8, 4.0],
		["go", "roof", Vector3(-31.5, 0.05, 0.0)], ["ok", "... and comes back when one walks on", func() -> bool: return _over() > 5.0 and (host.get("_lean") as Dictionary).is_empty()],
		["go", "roof", _stairhead(52.0, 0.05)], ["line", "roof", _stairhead(58.0, Roof.TER)], ["ok", "the stair behind the choir goes up to its terrace", func() -> bool: return absf(_at_in("roof").y - Roof.TER) < 0.15],
		["use", "roof", "Lay a hand on its back", 0], ["line", "roof", _stairhead(58.0, Roof.TER)], ["line", "roof", _stairhead(52.0, 0.05)],
		["until", "the mirrors come to rest, and one may be seen", func() -> bool: return _offered("roof", "Stand where it ends"), 30.0],
		["ok", "... and it is noon in the square again, to the last lamp", func() -> bool: return _noon().x > 0.999], ["use", "roof", "Stand where it ends", 0],
		["name", "down"]])
	steps.append_array(_ride(7, 1))
	steps.append_array([["use", "refuge", "Touch one of the hands", 0], ["use", "refuge", "Look at the one in the chair", 0], ["use", "refuge", "Look up", 0]])
	steps.append_array(_ride(1, 0))
	steps.append(["go", "well", _far(75.0)])
	at = 0
	if from != "":
		for i in steps.size():
			if steps[i][0] == "name" and steps[i][1] == from:
				at = i
		for f: Array in [["petition", 3, "petitions"], ["tally", true, "petitions"], ["mask", true, "throat"], ["read", true, "throat"]]:      # what one has by then
			if steps.find(["name", f[2]]) < at:
				host.call("set_flag", f[0], f[1])
		var z: Dictionary = {"forum": "well", "balconies": "well", "spiral": "register", "kept": "suite_kept", "held": "suite_held", "gallery": "house", "ring": "well", "down": "roof"}
		var id: String = z.get(from, from)
		var st: Array = (host.get("zones") as Dictionary)[id].get_meta("start")
		if from == "gallery":
			st = [Vector3(0, 0.1, -3.0), 180.0]
		if from == "balconies":
			st = [_cage(float(Well.STOPS[3][2]) * 2.7, 3), 0.0]
		if from == "ring":
			st = [_cage(float(Well.STOPS[6][2]) * 2.7, 6), 0.0]
		host.call("stand", id, st[0], st[1])
	print("  the way: %d steps" % steps.size())


## up one of the Register's two winding stairs to its gallery, to the far end of that, and down again
func _spiral() -> Array:
	var c := Vector2(-(Register.HX - 1.55), -1.85)
	var out: Array = [["name", "spiral"], ["go", "register", Vector3(c.x + 1.7, 0.05, c.y + 0.62)]]
	var up: Array = []
	for j in 19:
		var a := PI * 0.5 + TAU * 1.5 * j / 18.0
		up.append(["line", "register", Vector3(c.x + cos(a) * 0.68, Register.GY * j / 18.0, c.y + sin(a) * 0.68)])
	out.append_array(up)
	out.append_array([["line", "register", Vector3(c.x, Register.GY, -4.2)], ["ok", "the Register's winding stair goes up to its gallery", func() -> bool: return absf(_at_in("register").y - Register.GY) < 0.15],
		["line", "register", Vector3(-12.8, Register.GY, -32.5)], ["ok", "... and the gallery to its far end", func() -> bool: return _at_in("register").distance_to(Vector3(-12.8, Register.GY, -32.5)) < 0.6],
		["line", "register", Vector3(c.x, Register.GY, -4.2)]])
	up.reverse()
	out.append_array(up)
	out.append_array([["line", "register", Vector3(c.x + 1.7, 0.05, c.y + 0.62)], ["ok", "... and down again", func() -> bool: return absf(_at_in("register").y) < 0.15]])
	return out


## r from the middle of the well, on the middle of the way up behind the choir: in the roof's axes
func _stairhead(r: float, y: float) -> Vector3:
	var away: float = ((host.get("zones") as Dictionary)["roof"] as Node3D).get_meta("away")
	return Vector3(cos(away) * r, y, sin(away) * r)


## how far the eye is from the nearest place one gets to by leaning out
func _over() -> float:
	var d := INF
	for z: Node3D in (host.get("zones") as Dictionary).values():
		for q: Vector3 in (z.get("leans") as Array):
			d = minf(d, (z.transform * q).distance_to((host.get("cam") as Camera3D).global_position))
	return d


func _at_in(zone: String) -> Vector3:
	return ((host.get("frames") as Dictionary)[zone] as Transform3D).affine_inverse() * (host.get("walker") as Node3D).global_position


## a picture from every prompt: where one stands to press it, two good steps off if there is room and nothing is in the way
func _cards() -> void:
	DirAccess.make_dir_recursive_absolute(cards)
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		var out: Array = []
		for u: Dictionary in (zones[id].get("uses") as Array):
			if str(u["prompt"]) in ["Up", "Down"]:
				continue
			var p: Vector3 = (zones[id] as Node3D).transform * (u["p"] as Vector3)
			var eye := Vector3.INF
			for least: float in [2.0, 1.5, 1.0, 0.45]:
				var bd := INF
				for f: RefCounted in [a] + fine:
					for i: int in (f.call("around", p - Vector3(0, 1.1, 0), float(u["reach"]) * 0.92, 1.9) as PackedInt32Array):
						var e := (f.get("pos") as PackedVector3Array)[i] + Vector3(0, 1.62, 0)
						var d := Vector2(e.x - p.x, e.z - p.z).length()
						if d >= least and d < bd and bool(host.call("sees", e, p, u.get("wide", 1.0))):
							bd = d
							eye = e
				if eye != Vector3.INF:
					break
			if eye == Vector3.INF:
				continue
			var nm := "%s_%02d_%s" % [id, out.size(), str(u["prompt"]).to_lower().replace(" ", "_").replace("'", "").left(28)]
			out.append({"zone": id, "name": nm, "eye": [eye.x, eye.y, eye.z], "at": [p.x, p.y, p.z], "fov": 70, "hide_ui": true, "out": cards.path_join(nm + ".png")})
		if not out.is_empty():
			var fl := FileAccess.open(cards.path_join(id + ".json"), FileAccess.WRITE)
			fl.store_string(JSON.stringify(out, " "))
			print("       %s: %d prompts to look from" % [id, out.size()])


## what is left of the noon in the Forum: the least and the most, over every lamp that has its light from the mirrors on the roof
func _noon() -> Vector2:
	var r := Vector2(INF, -INF)
	var n := 0
	for l: Light3D in (((host.get("zones") as Dictionary)["well"] as Node).get("lamps") as Array):
		if l.has_meta("noon"):
			var k := l.light_energy / float(l.get_meta("noon"))
			r = Vector2(minf(r.x, k), maxf(r.y, k))
			n += 1
	return r if n > 9 else Vector2(-1, 2)


## where one is, on the well's own axes; and how many paper birds are out
func _well_at() -> Vector3:
	return _at_in("well")


func _fliers() -> int:
	var n := 0
	for c: Node in ((host.get("zones") as Dictionary)["well"] as Node).get_children():
		if str(c.name).begins_with("Flier") and (c as Node3D).visible:
			n += 1
	return n


## across the ring from the lift, at the height y
func _far(y: float) -> Vector3:
	var p := Kit.radial(Well.LIFT_A + PI, y + 0.05, 25.9) * Vector3.ZERO
	var i: int = a.call("near", w("well", p), 6.0, 1.0)
	return p if i < 0 else ((host.get("frames") as Dictionary)["well"] as Transform3D).affine_inverse() * (a.get("pos") as PackedVector3Array)[i]


func _open(zone: String, name: String) -> float:
	for d: Dictionary in ((host.get("zones") as Dictionary)[zone].get("doors") as Array):
		if str(d.get("name", "")) == name:
			return float(d["open"])
	return -1.0


## whether a prompt is there to be had just now (some wait for what they set going to be over)
func _offered(zone: String, prompt: String) -> bool:
	for u: Dictionary in ((host.get("zones") as Dictionary)[zone].get("uses") as Array):
		if str(u["prompt"]) == prompt:
			var gone: Callable = u.get("until", Callable())
			return not gone.is_valid() or not bool(gone.call())
	return false


func _key(code: Key, down: bool) -> void:
	if bool(run.get("k%d" % code, false)) == down:
		return
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	run["k%d" % code] = down


func _tap(code: Key) -> void:
	_key(code, true)
	_key(code, false)


func _face(p: Vector3, level := true) -> void:
	var e: Vector3 = (host.get("walker") as Node3D).global_position
	var d := p - e
	if Vector2(d.x, d.z).length() > 0.05:
		host.set("yaw", atan2(-d.x, -d.z))
	if not level:      # (whoever wants to use a thing on a table looks down at it)
		host.set("pitch", clampf(atan2(d.y - 1.62, maxf(Vector2(d.x, d.z).length(), 0.05)), -1.2, 1.2))


## the key belongs to what is open (the line at the foot of the screen says so): one shuts that first, as anybody would. True: it has been pressed for that
func _shut_first() -> bool:
	var t: Object = host.get("touch")
	if t == null or not t.has_method("_over") or not bool(t.call("_over")) or int(run.get("shut", 0)) > 20:
		return false
	run["shut"] = int(run.get("shut", 0)) + 1
	run["look"] = 0
	_tap(KEY_E)
	return true


## one step's worth: true when the way is done
func _walk(dt: float) -> bool:
	if at >= steps.size() or (to != "" and str(steps[at][0]) == "name" and str(steps[at][1]) == to):
		_key(KEY_W, false)
		_key(KEY_SHIFT, false)
		return true
	var s: Array = steps[at]
	var b := host.get("walker") as CharacterBody3D
	if not run.has("t"):
		run["t"] = 0.0
		run["way"] = PackedVector3Array()
		run["i"] = 0
		run["best"] = INF
		run["still"] = 0.0
		run["said"] = false
	run["t"] = float(run["t"]) + dt
	match str(s[0]):
		"name":
			if verbose:
				print("       %s: at %s, %.0f s" % [s[1], l(b.global_position), frame / 60.0])
			_next()
		"do":
			(s[1] as Callable).call()
			_next()
		"wait":
			if float(run["t"]) >= float(s[1]):
				_next()
		"ok":
			ok(s[1], (s[2] as Callable).call(), "at %s" % l(b.global_position))
			_next()
		"until":
			if (s[2] as Callable).call():
				ok(s[1], true)
				_next()
			elif float(run["t"]) > float(s[3]):
				ok(s[1], false, "not in %.0f s; at %s" % [s[3], l(b.global_position)])
				_next()
		"line":
			if _toward(PackedVector3Array([w(s[1], s[2])]), dt, "in a straight line"):
				_next()
		"go":
			if (run["way"] as PackedVector3Array).is_empty():
				run["way"] = a.call("path", b.global_position, w(s[1], s[2]))
				if (run["way"] as PackedVector3Array).is_empty():
					ok("a way from %s to %s" % [l(b.global_position), l(w(s[1], s[2]))], false)
					_next()
					return false
			if _toward(run["way"], dt, "to %s" % l(w(s[1], s[2]))):
				_next()
		"call":      # (it may be standing there already)
			if int(_lift()["at"]) == int(s[1]) or bool(run.get("called", false)):
				if not run.has("called"):
					run["way"] = a.call("path", b.global_position, w("well", _cage(float(Well.STOPS[s[1]][2]) * 2.7, s[1]))) if (run["way"] as PackedVector3Array).is_empty() else run["way"]
					if not _toward(run["way"], dt, "to the lift at %s" % Well.STOPS[s[1]][1]):
						return false
				_next()
			else:
				steps[at] = ["use", "well", "Call the lift", s[1]]
				run = {}
		"use":
			return _press(s, dt)
	return false


func _next() -> void:
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	run = {}
	at += 1


## walk along the points: true when there, or given up
func _toward(way: PackedVector3Array, dt: float, what: String) -> bool:
	var b := host.get("walker") as CharacterBody3D
	var p := b.global_position
	var i: int = run["i"]
	var tight: bool = float(run["still"]) > 0.35      # (held up: it has cut a corner, and goes from cell to cell)
	while i < way.size() and Vector2(way[i].x - p.x, way[i].z - p.z).length() < (0.3 if tight or i >= way.size() - 1 else 0.62):
		i += 1
	run["i"] = i
	if i >= way.size():
		return true
	_face(way[mini(i + 1, way.size() - 1)] if way.size() > 1 and not tight else way[i])
	_key(KEY_W, true)
	_key(KEY_SHIFT, way.size() - i > 8 and not tight)
	var left := float(way.size() - i) * 0.5 + Vector2(way[i].x - p.x, way[i].z - p.z).length()
	if left < float(run["best"]) - 0.25:
		run["best"] = left
		run["still"] = 0.0
	else:
		run["still"] = float(run["still"]) + dt
	if trace and float(run["still"]) > 0.0 and float(run["still"]) < 4.0 and frame % 6 == 0:
		var hits := ""
		for j in b.get_slide_collision_count():
			hits += " %s %s" % [str((b.get_slide_collision(j).get_collider() as Node).name), b.get_slide_collision(j).get_normal().snapped(Vector3.ONE * 0.01)]
		print("       still %.2f at %s, looks %.0f, moved %s, touches%s" % [float(run["still"]), l(p), rad_to_deg(float(host.get("yaw"))), b.get_last_motion().snapped(Vector3.ONE * 0.001), hits])
	# held up: somebody stands there (the residents near one are solid), so one goes round them, now by the left, now by the right
	if float(run["still"]) > 1.2:
		host.set("yaw", float(host.get("yaw")) + (0.95 if int(float(run["still"]) / 0.8) % 2 == 0 else -0.95))
	# (a door on the way takes its time)
	if float(run["still"]) > 9.0:
		var by := ""
		for j in b.get_slide_collision_count():
			var c := b.get_slide_collision(j)
			if c.get_normal().y < 0.6:
				by += " %s at %s;" % [str((c.get_collider() as Node).name), l(c.get_position())]
		if by == "":      # (nothing in the way: then it is the walker, the keys or the point it was sent to)
			by = " nothing it touches: it wants to go to %s, looks %.0f degrees, W is %s, its speed is %s, %s the floor, active %s" % [l(way[i]), rad_to_deg(float(host.get("yaw"))),
				"down" if Input.is_key_pressed(KEY_W) else "UP", b.velocity, "on" if b.is_on_floor() else "off", str(host.get("active"))]
			var q := PhysicsShapeQueryParameters3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.40
			cap.height = 1.74
			q.shape = cap
			q.transform = Transform3D(Basis.IDENTITY, p + Vector3(0, 0.90, 0))
			q.exclude = [b.get_rid()]
			for h: Dictionary in b.get_world_3d().direct_space_state.intersect_shape(q, 8):
				var o: Node3D = h["collider"]
				by += "; it is in %s/%s (its place %s, shape %d)" % [str(o.get_parent().name), str(o.name), l(o.global_position), int(h["shape"])]
		ok("the way %s" % what, false, "held up at %s, %.1f m short, by%s" % [l(p), left, by])
		return true
	return false


func _press(s: Array, dt: float) -> bool:
	var zone: String = s[1]
	var b := host.get("walker") as CharacterBody3D
	if not run.has("u"):
		var n := 0
		for u: Dictionary in ((host.get("zones") as Dictionary)[zone].get("uses") as Array):
			if str(u["prompt"]) == str(s[2]):
				if n == int(s[3]):
					run["u"] = u
				n += 1
		if not run.has("u"):
			ok("%s: \"%s\"" % [zone, s[2]], false, "no such prompt")
			_next()
			return false
	var u: Dictionary = run["u"]
	var p: Vector3 = (((host.get("zones") as Dictionary)[zone]) as Node3D).transform * (u["p"] as Vector3)
	var d := Vector2(p.x - b.global_position.x, p.z - b.global_position.z).length()
	if not run.has("there") and str(s[2]) not in ["Up", "Down"]:
		if (run["way"] as PackedVector3Array).is_empty():
			var where := ""
			for f: RefCounted in [a] + fine:      # (a room behind a hidden door is on the fine grid only)
				var here: Array = []
				for i: int in (f.call("around", p - Vector3(0, 1.1, 0), float(u["reach"]) * 0.9, 1.9) as PackedInt32Array):
					var c: Vector3 = (f.get("pos") as PackedVector3Array)[i]
					var e := Vector2(c.x - p.x, c.z - p.z).length()
					if e >= (0.45 if f == a else 0.30):
						here.append([e, c])
				here.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
				var no: Array = []      # (the nearest place may be the top of the thing itself, which nobody walks to: then the next one that is not of the same piece)
				for q: Array in here:
					var c: Vector3 = q[1]
					if no.size() > 11:
						break
					if no.any(func(v: Vector3) -> bool: return absf(v.y - c.y) < 0.03 and Vector2(v.x - c.x, v.z - c.z).length() < 0.8):
						continue
					run["way"] = f.call("path", b.global_position, c)
					if not (run["way"] as PackedVector3Array).is_empty():
						break
					no.append(c)
				if not here.is_empty():
					where = ", to be done from %s, and one stands by %s" % [l(here[0][1]), l((f.get("pos") as PackedVector3Array)[maxi(0, int(f.call("near", b.global_position, 2.0, 1.2)))])]
				if not (run["way"] as PackedVector3Array).is_empty():
					break
			if (run["way"] as PackedVector3Array).is_empty():
				ok("%s: a way to \"%s\"" % [zone, s[2]], false, "from %s to %s%s" % [l(b.global_position), l(p), where])
				_next()
				return false
		if d > float(u["reach"]) * 0.55 or absf(p.y - b.global_position.y) > 2.4:
			if _toward(run["way"], dt, "to \"%s\" in the %s" % [s[2], zone]):
				run["there"] = true
				if float(run["still"]) > 9.0:
					_next()
			return false
	run["there"] = true
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_face(_aim((host.get("zones") as Dictionary)[zone], u), false)
	run["look"] = int(run.get("look", 0)) + 1
	if int(run["look"]) < 4:
		return false
	var got: Dictionary = (host.get("picker") as RefCounted).get("last")
	if str(got.get("prompt", "")) != str(s[2]):
		if int(run["look"]) > its_patience:
			var t: Object = host.get("touch")
			var seen: bool = t == null or not t.has_method("_sees") or bool(t.call("_sees", (host.get("cam") as Node3D).global_position, p, float(u.get("wide", 1.0))))
			ok("%s: \"%s\"" % [zone, s[2]], false, "at %s one is offered \"%s\"; the thing is %s, %.2f m off with a reach of %.2f, and %s from there" % [l(b.global_position), str(got.get("prompt", "")),
				"gone for now" if u.has("until") and bool((u["until"] as Callable).call()) else "there", d, float(u["reach"]), "seen" if seen else "not seen"])
			host.set("pitch", 0.0)
			_next()
		return false
	if _shut_first():
		return false
	_tap(KEY_E)
	host.set("pitch", 0.0)
	ok("%s: \"%s\"" % [zone, s[2]], true)
	_next()
	return false
