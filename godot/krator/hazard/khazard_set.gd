class_name KHazardSet
extends Node3D
## The hazards of a place, live (core/hazard/GODOT.md): records (KHazard's shape), each with its Area3D, on one clock.
## Walkers ask it what reaches them (KHazardExposure steps one walker); it trips triggers and mines walked onto, and adds
## what a mine leaves (gone again at its `until`). Built empty, or from the importer's Hazards node (KratorWorld.hazards:
## each Area3D's `krator_hazard` meta is the export's record).
##
##   var hz := KHazardSet.new(); add_child(hz)          or KHazardSet.from_import(world_hazards_node)
##   hz.add(KHazard.record("lava-1", at, {kind: "lava", shape: {type: "cyl", r: 3, h: 1}}))
##   hz.step(dt)                                          its clock; Areas' monitoring follows each record's state
##   hz.near(p)  hz.time_scale(p)  hz.lay_mine(load, at, by)
##   signal detonated(rec, at, load, left)                a mine went off (the host blasts the bodies round it)

signal detonated(rec: Dictionary, at: Vector3, load: String, left: Dictionary)
signal tripped(rec: Dictionary, at: Vector3)
signal crust_broke(rec: Dictionary, at: Vector3)        # a crust gave way under a body (KHazardEnv.load_on)

var t := 0.0
var records: Array = []                 # [rec]
var by_id: Dictionary = {}
var areas: Dictionary = {}              # id -> Area3D
var overlay := false                    # draw each record's shape in its tell colour (KTAGS.hazardLayer's look)
var looks := DisplayServer.get_name() != "headless"    # draw each record as it looks in the world (KHazardLook)
var _looks: Dictionary = {}             # id -> Node3D (null: its kind has no look)
var _marks: Dictionary = {}             # id -> MeshInstance3D
var _n := 0
var taboos: Array = []                  # the taboo areas: [{id, at, ry, taboo: {of, why}, shape}] (KHAZ.export's `areas`)
var fields: Dictionary = {}             # ambient field -> Callable(p: Vector3, t: float) -> float (KHAZ.provide)


static func from_import(node: Node3D) -> KHazardSet:
	var s := KHazardSet.new()
	s.name = "HazardSet"
	# the export's taboo areas (KHAZ.export's `areas`, present only on a page that has any)
	if node.has_meta("areas"):
		for a_v: Variant in node.get_meta("areas"):
			s.taboos.append((a_v as Dictionary).duplicate(true))
	for a_v: Variant in node.get_children():
		var a := a_v as Area3D
		if a != null and a.has_meta("krator_hazard"):
			var rec: Dictionary = (a.get_meta("krator_hazard") as Dictionary).duplicate(true)
			s.records.append(rec)
			s.by_id[String(rec["id"])] = rec
			s.areas[String(rec["id"])] = a
	return s


## add a record (an Area3D is made for it, so physics bodies and the debug draw see it)
func add(rec: Dictionary) -> Dictionary:
	var id := String(rec.get("id", ""))
	if id == "":
		_n += 1
		id = "hz-%d" % _n
		rec["id"] = id
	if by_id.has(id):
		remove(id)
	records.append(rec)
	by_id[id] = rec
	var a := _area(rec)
	add_child(a)
	areas[id] = a
	return rec


func remove(id: String) -> void:
	var rec: Dictionary = by_id.get(id, {})
	if rec.is_empty():
		return
	records.erase(rec)
	by_id.erase(id)
	_marks.erase(id)
	_looks.erase(id)
	if areas.has(id):
		var a := areas[id] as Area3D
		if is_instance_valid(a) and a.get_parent() == self:
			a.queue_free()
		areas.erase(id)


static func _area(rec: Dictionary) -> Area3D:
	var s := KHazard.shape(rec)
	var at := KHazard._at(rec)
	var a := Area3D.new()
	a.name = ("hazard_" + String(rec["id"])).validate_node_name()
	a.position = at
	a.rotation.y = float(KHazard._d(rec.get("ry"), 0.0))
	a.monitorable = false
	a.set_meta("krator_hazard", rec)
	var h := float(KHazard._d(s.get("h"), 2.0))
	var y0 := float(KHazard._d(s.get("y0"), 0.0))
	var y1 := float(KHazard._d(s.get("y1"), h))
	var cs := CollisionShape3D.new()
	match String(s["type"]):
		"sphere":
			var q := SphereShape3D.new()
			q.radius = float(s["r"])
			cs.shape = q
			cs.position.y = y0
		"box":
			var b := BoxShape3D.new()
			b.size = Vector3(float(s["w"]), y1 - y0, float(s["d"]))
			cs.shape = b
			cs.position.y = (y0 + y1) * 0.5
		"poly":
			var pts := PackedVector3Array()
			for p_v: Variant in s["pts"]:
				pts.append(Vector3(float(p_v[0]), y0, float(p_v[1])))
				pts.append(Vector3(float(p_v[0]), y1, float(p_v[1])))
			var cv := ConvexPolygonShape3D.new()
			cv.points = pts
			cs.shape = cv
		_:
			var c := CylinderShape3D.new()
			c.radius = float(s["r"])
			c.height = y1 - y0
			cs.shape = c
			cs.position.y = (y0 + y1) * 0.5
	a.add_child(cs)
	return a


static var _live := 0


func _enter_tree() -> void:
	_live += 1
	# the night's air reads the world's hour: the Atmos autoload's, when the host has not bound one
	KHazard.load_states()
	var atmos := get_tree().root.get_node_or_null("Atmos") if get_tree() != null else null
	if atmos != null and not KHazardEnv.hour_fn.is_valid() and is_nan(KHazardEnv.hour):
		KHazardEnv.hour_fn = func(_t: float) -> float: return float(atmos.get("hour"))


func _exit_tree() -> void:
	_live -= 1
	if _live <= 0:
		KHazard.shutdown()


func set_overlay(on: bool) -> void:
	overlay = on
	for id: Variant in _marks.keys():
		if not on:
			(_marks[id] as Node).queue_free()
	if not on:
		_marks.clear()


## the overlay's mark for a record: its shape, unshaded and added, the tell colour x (.1 + .25 danger) x k now
func _mark(rec: Dictionary) -> MeshInstance3D:
	var id := String(rec["id"])
	if _marks.has(id) and is_instance_valid(_marks[id]):
		return _marks[id]
	var s := KHazard.shape(rec)
	var mi := MeshInstance3D.new()
	var h := float(KHazard._d(s.get("h"), 2.0))
	var y0 := float(KHazard._d(s.get("y0"), 0.0))
	var y1 := float(KHazard._d(s.get("y1"), h))
	match String(s["type"]):
		"sphere":
			var sm := SphereMesh.new()
			sm.radius = float(s["r"])
			sm.height = 2.0 * float(s["r"])
			mi.mesh = sm
			mi.position.y = y0
		"box":
			var bm := BoxMesh.new()
			bm.size = Vector3(float(s["w"]), y1 - y0, float(s["d"]))
			mi.mesh = bm
			mi.position.y = (y0 + y1) * 0.5
		"poly":
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var P: Array = s["pts"]
			for i in range(1, P.size() - 1):
				for q: Array in [P[0], P[i + 1], P[i]]:
					st.add_vertex(Vector3(float(q[0]), y0 + 0.05, float(q[1])))
			mi.mesh = st.commit()
		_:
			var cm := CylinderMesh.new()
			cm.top_radius = float(s["r"])
			cm.bottom_radius = float(s["r"])
			cm.height = y1 - y0
			mi.mesh = cm
			mi.position.y = (y0 + y1) * 0.5
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_BACK          # (from inside a sphere or a cylinder the camera sees none of it)
	m.no_depth_test = false
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var a := areas.get(id) as Node3D
	if a != null:
		a.add_child(mi)
	_marks[id] = mi
	return mi


func step(dt: float) -> void:
	t += dt
	for i in range(records.size() - 1, -1, -1):
		var rec: Dictionary = records[i]
		var st := KHazard.state(rec, t)
		if String(st["state"]) in ["gone", "spent"]:            # (a spent mine is gone: what it left is its own record)
			remove(String(rec["id"]))
			continue
		var a := areas.get(String(rec["id"])) as Area3D
		if a != null and is_instance_valid(a):
			a.monitoring = bool(st["on"]) or KHazard.of(rec).has("radiant")
		if looks and a != null and is_instance_valid(a):
			var id := String(rec["id"])
			if not _looks.has(id):
				# (a record whose host draws it itself says look: false: a fire front's cells, KFireFX)
				var lk := KHazardLook.build(rec, _drape(a)) if rec.get("look", true) != false else null
				if lk != null:
					a.add_child(lk)
				_looks[id] = lk
			if _looks[id] != null:
				KHazardLook.update(_looks[id], float(st["k"]))
		if overlay:
			var h := KHazard.of(rec)
			var c := Color(String(h.get("colour", "#ffffff")))
			var mine_hidden := h.has("mine") and bool(st.get("hidden", false))
			c.a = 0.0 if mine_hidden else (0.1 + 0.25 * float(h["danger"])) * maxf(0.25, float(st["k"]))
			((_mark(rec).material_override) as StandardMaterial3D).albedo_color = c


## the ground under an area's local x, z, in its local y (ground_fn's, through the area's transform), or none
func _drape(a: Area3D) -> Callable:
	if not ground_fn.is_valid():
		return Callable()
	return func(x: float, z: float) -> float:
		var w := a.global_transform * Vector3(x, 0.0, z)
		return a.to_local(Vector3(w.x, float(ground_fn.call(w)), w.z)).y


## the records whose reach holds p (a cheap cull before the doses)
func near(p: Vector3) -> Array:
	var out: Array = []
	for r_v: Variant in records:
		var rec: Dictionary = r_v
		var at := KHazard._at(rec)
		var R := KHazard.reach(rec)
		if absf(p.x - at.x) <= R and absf(p.z - at.z) <= R:
			out.append(rec)
	return out


## [{rec, id, kind, danger, dose, state}] the hazards that reach p now, the worst (danger x k) first (KHAZ.at)
func at(p: Vector3, t_ins: Dictionary = {}) -> Array:
	var out: Array = []
	for rec_v: Variant in near(p):
		var rec: Dictionary = rec_v
		var o := KHazard.hit(rec, p, t, float(t_ins.get(rec["id"], 0.0)))
		if o.is_empty():
			continue
		out.append({"rec": rec, "id": rec["id"], "kind": KHazard.of(rec)["kind"], "danger": float(o["danger"]), "dose": float(o["dose"]), "state": o["state"]})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var wa := float(a["danger"]) * float(a["state"]["k"])
		var wb := float(b["danger"]) * float(b["state"]["k"])
		return wa > wb if wa != wb else String(a["id"]) < String(b["id"]))
	return out


## every time field's scale at p, multiplied (KHAZ.timeScale)
func time_scale(p: Vector3) -> float:
	var s := 1.0
	for rec_v: Variant in near(p):
		s *= KHazard.time_of(rec_v, p, t)
	return s


## every move at p summed (KHAZ.drift): {speed (the product), sink (sum), slip (max), pull (Vector3, sum), by: [ids]}
func drift(p: Vector3) -> Dictionary:
	var o := {"speed": 1.0, "sink": 0.0, "slip": 0.0, "pull": Vector3.ZERO, "by": []}
	for rec_v: Variant in near(p):
		var m := KHazard.move_at(rec_v, p, t)
		if m.is_empty() or not (float(m["k"]) > 0.0):
			continue
		o["speed"] = float(o["speed"]) * float(m["speed"])
		o["sink"] = float(o["sink"]) + float(m["sink"])
		o["slip"] = maxf(float(o["slip"]), float(m["slip"]))
		o["pull"] = (o["pull"] as Vector3) + (m["pull"] as Vector3)
		(o["by"] as Array).append((rec_v as Dictionary)["id"])
	return o


## a body steps at p with `mass` kg: triggers and mines whose shape holds it go off. Returns what went off
func step_on(p: Vector3, mass: float = 70.0) -> Array:
	var fired: Array = []
	for rec_v: Variant in near(p):
		var rec: Dictionary = rec_v
		var h := KHazard.of(rec)
		# a crust takes the body's weight, and may give way (it stays broken, or heals in its own time)
		if String(KHazard._d(h.get("stateFn"), "")) == "KHAZ.crust":
			if KHazard.inside(rec, p, false) >= 0.0 and KHazardEnv.load_on(rec, mass, t):
				fired.append(rec)
				crust_broke.emit(rec, p)
			continue
		if not (h.get("trigger") is Dictionary) and not h.has("mine"):
			continue
		var tg: Dictionary = h["trigger"] if h.get("trigger") is Dictionary else {}
		if tg.get("mass") != null and mass < float(tg["mass"]):
			continue
		if KHazard.inside(rec, p, false) < 0.0:
			continue
		if not KHazard.trip(rec, t):
			continue
		fired.append(rec)
		var at := KHazard._at(rec)
		if h.has("mine"):
			var left := KHazard.leaves(rec, t)
			if not left.is_empty():
				add(left)
			detonated.emit(rec, at, String(KHazard._d(h["mine"].get("load"), "frag")), left)
		else:
			tripped.emit(rec, at)
	return fired


## lay a mine of a load at `at` now (armed after `arm` s)
func lay_mine(load: String, at: Vector3, o: Dictionary = {}) -> Dictionary:
	_n += 1
	return add(KHazard.mine(String(o.get("id", "mine-%d" % _n)), at, load, t, o))


## set a mine off where it lies (a shot, a chain): as step_on for that one record
func detonate(rec: Dictionary) -> bool:
	if not KHazard.trip(rec, t):
		return false
	preload("res://krator/feel/kcam_feel.gd").add_trauma(0.6, KHazard._at(rec), 30.0)
	var left := KHazard.leaves(rec, t)
	if not left.is_empty():
		add(left)
	detonated.emit(rec, KHazard._at(rec), String(KHazard._d(KHazard.of(rec)["mine"].get("load"), "frag")), left)
	return true



# ---- the ambient air (KHAZ.provide, ambient, sight, aim) ----

## a field of the place's air by name (KHazard.AMBIENT_FIELDS): fn(p: Vector3, t: float) -> its value there now; an
## invalid Callable removes it. A place with none has no ambient harm
func provide(field: String, fn: Callable) -> void:
	if not KHazard.AMBIENT_FIELDS.has(field):
		push_error("KHazardSet.provide: unknown field %s" % field)
		return
	if fn.is_valid():
		fields[field] = fn
	else:
		fields.erase(field)


## every provided field's value at p now
func fields_at(p: Vector3) -> Dictionary:
	var vals := {}
	for f: Variant in fields:
		vals[f] = float((fields[f] as Callable).call(p, t))
	return vals


## the ambient hits at p (KHAZ.ambient): guard {kind: 0..1}
func ambient(p: Vector3, guard: Dictionary = {}) -> Array:
	return KHazard.ambient(fields_at(p), guard) if not fields.is_empty() else []


func sight(p: Vector3) -> Dictionary:
	return KHazard.sight(fields_at(p)) if not fields.is_empty() else {"range": INF, "by": null}


## a shot or a spotting from a to b: {k (the contrast left, a to-hit factor), d, range (the worst of the two ends and
## the middle)}
func aim(a: Vector3, b: Vector3) -> Dictionary:
	var R := minf(float(sight(a)["range"]), minf(float(sight((a + b) * 0.5)["range"]), float(sight(b)["range"])))
	var d := a.distance_to(b)
	return {"k": KHazard.seen(d, R), "d": d, "range": R}



# ---- what walkers know, and paths round what they know (core/hazard/GODOT.md "Navigation"; KHAZ.knows, find) ----

## a walker at p looks about (perception 0..100, as the other skills): what it notices goes into `known` (id -> true: a
## side shares one). Returns the ids it learned now.
##   the obvious (lava, fire, a gas cloud, an exposed mine; a cycling one while it warns or is on): seen within its sight,
##     no further than NOTICE_M
##   the subtle (a trap, a hidden mine, a crust that rings hollow, a weak floor, a pit or a lair: SUBTLE by kind, or the
##     record's tell.subtle 0..1): spotted by chance, a rate a second that grows with perception and falls with how hidden
##     it is and how far ((1 - d/R)^1.5 within the spotting range R: 1.5 + 12 m x perception, less for the better hidden, no
##     further than its sight, shorter in the dark by `light` 0..1); standing beside it (PROBE_M), feeling for it, adds a rate
##     of its own. Seeded by the record, the side and the twentieth of a second, so a run spots the same things at the same
##     times. A found mine is no longer hidden to anyone (KHAZ.find); a side's own mines it knows from anywhere
const NOTICE_M := 30.0
const PROBE_M := 1.4
const ELITE_S := 0.9                  # a record hidden at least this well (tell.subtle) ...
const ELITE_Q := 0.75                 # ... only a perception of 75 or more can spot at all
const SUBTLE := {"trap": 0.7, "mine": 0.85, "pit": 0.6, "grab": 0.55, "hunter": 0.65, "collapse": 0.45, "sink": 0.4, "slip": 0.3, "thorn": 0.2}
var ground_fn: Callable = Callable()    # (p: Vector3 global) -> the ground's global y there: a look's footprint is laid on it (none: flat)
var light_fn: Callable = Callable()     # (p: Vector3, t) -> 0..1, how lit a point is (the Atmos night by default)


## how lit p is now: the host's light_fn, else the Atmos autoload's night (1 noon .. ~.15 a moonless night)
func light_at(p: Vector3) -> float:
	if light_fn.is_valid():
		return clampf(float(light_fn.call(p, t)), 0.0, 1.0)
	var atmos := get_tree().root.get_node_or_null("Atmos") if is_inside_tree() else null
	if atmos != null and atmos.has_method("night"):
		return clampf(1.0 - 0.85 * float(atmos.call("night", float(atmos.get("hour")))), 0.0, 1.0)
	return 1.0


## how hidden a record is (0 obvious .. 1 near invisible), or -1 when it is obvious
static func subtlety(rec: Dictionary, st: Dictionary) -> float:
	var h := KHazard.of(rec)
	var tl: Variant = h.get("tell")
	if tl is Dictionary and (tl as Dictionary).get("subtle") != null:
		return clampf(float(tl["subtle"]), 0.0, 1.0)
	if h.has("mine"):
		return float(SUBTLE["mine"]) if bool(st.get("hidden", false)) else -1.0
	if String(KHazard._d(h.get("stateFn"), "")) == "KHAZ.crust":
		return 0.6
	return float(SUBTLE.get(String(h.get("kind", "")), -1.0))


func notice(p: Vector3, sight_m: float, known: Dictionary, dt: float, perception: float = 50.0, faction: String = "", light: float = 1.0) -> Array:
	var learned: Array = []
	var q := clampf(perception / 100.0, 0.0, 1.0)
	var reach := minf(NOTICE_M, sight_m)
	for rec_v: Variant in records:
		var rec: Dictionary = rec_v
		var id := String(rec["id"])
		if known.has(id):
			continue
		var h := KHazard.of(rec)
		var st := KHazard.state(rec, t, p)
		var d := maxf(0.0, Vector2(p.x - float(rec["at"][0]), p.z - float(rec["at"][2])).length() - KHazard.reach(rec) * 0.5)
		var seen := false
		var s := subtlety(rec, st)
		if h.has("mine") and faction != "" and (String(KHazard._d(h["mine"].get("owner"), "")) == faction or (h["mine"].get("known", []) as Array).has(faction)):
			seen = true                                        # (its own side laid it, or was told)
		elif s < 0.0:
			seen = d <= reach and (bool(st["on"]) or bool(st.get("warn", false)) or not (h.get("cycle") is Dictionary))
		elif s >= ELITE_S and q < ELITE_Q:
			pass                                               # (hidden past what any but a keen eye sees: a buried Stalker)
		elif not (String(st["state"]) in ["spent", "gone", "fallen", "broken", "disarmed", "dud"]):
			# (past the elite bar the eye reads what others cannot: the deeper hidden, the more it is ahead of them)
			var elite := s >= ELITE_S
			if elite:
				s = clampf(s - (q - ELITE_Q) * 2.4, 0.2, s)
			var R := minf(sight_m, (1.5 + 12.0 * q) * (1.0 - 0.5 * s) * (0.35 + 0.65 * clampf(light, 0.0, 1.0)))
			var rate := 0.0
			if d < R:
				rate += (0.3 + 3.0 * q * q) * (1.0 - s) * pow(1.0 - d / R, 1.5) * (2.5 if elite else 1.0)
			if d <= PROBE_M:
				rate += 0.12 + 0.5 * q                          # (feeling for it underfoot, prodding ahead)
			if rate > 0.0:
				var roll := KHazard.KRandT.unit(KHazard.KRandT.hash_ints(KHazard.KRandT.child(0x464e44, id + "|" + faction), [int(floor(t * 20.0))]))
				if roll < 1.0 - exp(-rate * maxf(dt, 0.0)):
					seen = true
					if h.has("mine"):
						KHazard.found[id] = true
		if seen:
			known[id] = true
			learned.append(id)
	return learned


## the cost of standing at a point for a walker who knows `known`: INF where a known record says avoid, else 1 plus each
## known record's travel cost there (a known heat's radiant reach costs too)
func cost_at(p: Vector3, known: Dictionary) -> float:
	var c := 1.0
	for rec_v: Variant in near(p):
		var rec: Dictionary = rec_v
		if not known.has(String(rec["id"])):
			continue
		# (a floor record, a ruin's weak piece, is only in the way at its own height: the storey under it walks on)
		var f := KHazard.inside(rec, p, bool(KHazard.of(rec).get("floor", false)))
		if f >= 0.0:
			var n := KHazard.nav(rec)
			if bool(n["avoid"]):
				return INF
			c += float(n["travel"]) - 1.0 + float(n["enter"]) * 0.1
		elif KHazard.of(rec).has("radiant"):
			var e := KHazard.beyond(rec, p, false)
			var R := float(KHazard.of(rec)["radiant"]["reach"])
			if e < R:
				c += 4.0 * (1.0 - e / R) * (1.0 - e / R)
	return c


## a path from `from` to `to` round the hazards `known` (A* on a CELL grid over the box round both ends, padded by PAD),
## pulled tight where a straight line costs no more than the grid's: [points ...] ending at `to`. A straight line when
## nothing known is near it; the straight line too when no way round exists (the caller's own path stands)
const CELL := 0.5
const PAD := 8.0


func path(from: Vector3, to: Vector3, known: Dictionary) -> Array:
	if known.is_empty() or _line_cost(from, to, known) <= from.distance_to(to) / CELL * 1.0001 + 1.0:
		return [to]
	var x0 := minf(from.x, to.x) - PAD
	var z0 := minf(from.z, to.z) - PAD
	var nx := int(ceil((maxf(from.x, to.x) + PAD - x0) / CELL)) + 1
	var nz := int(ceil((maxf(from.z, to.z) + PAD - z0) / CELL)) + 1
	if nx * nz > 40000:
		return [to]
	var y := from.y
	var cell_cost := PackedFloat32Array()
	cell_cost.resize(nx * nz)
	for j in nz:
		for i in nx:
			cell_cost[j * nx + i] = cost_at(Vector3(x0 + i * CELL, y, z0 + j * CELL), known)
	var si := clampi(int(round((from.x - x0) / CELL)), 0, nx - 1)
	var sj := clampi(int(round((from.z - z0) / CELL)), 0, nz - 1)
	var ti := clampi(int(round((to.x - x0) / CELL)), 0, nx - 1)
	var tj := clampi(int(round((to.z - z0) / CELL)), 0, nz - 1)
	var start := sj * nx + si
	var goal := tj * nx + ti
	cell_cost[start] = minf(cell_cost[start], 1.0)          # (it may already stand in one: it walks out)
	cell_cost[goal] = minf(cell_cost[goal], 1.0)
	var g := PackedFloat32Array()
	g.resize(nx * nz)
	g.fill(INF)
	var came := PackedInt32Array()
	came.resize(nx * nz)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(nx * nz)
	g[start] = 0.0
	var open: Array = [[0.0, start]]
	var steps := [[1, 0, 1.0], [-1, 0, 1.0], [0, 1, 1.0], [0, -1, 1.0], [1, 1, 1.4142], [1, -1, 1.4142], [-1, 1, 1.4142], [-1, -1, 1.4142]]
	while not open.is_empty():
		var best := 0
		for k in range(1, open.size()):
			if float(open[k][0]) < float(open[best][0]):
				best = k
		var cur := int(open[best][1])
		open.remove_at(best)
		if closed[cur] == 1:
			continue
		closed[cur] = 1
		if cur == goal:
			break
		var ci := cur % nx
		var cj := cur / nx
		for s: Array in steps:
			var ni := ci + int(s[0])
			var nj := cj + int(s[1])
			if ni < 0 or nj < 0 or ni >= nx or nj >= nz:
				continue
			var n := nj * nx + ni
			if closed[n] == 1 or is_inf(cell_cost[n]):
				continue
			var ng := g[cur] + float(s[2]) * 0.5 * (cell_cost[cur] + cell_cost[n])
			if ng < g[n]:
				g[n] = ng
				came[n] = cur
				var h := Vector2(float(ni - ti), float(nj - tj)).length()
				open.append([ng + h, n])
	if is_inf(g[goal]):
		return [to]
	var cells: Array = []
	var c := goal
	while c != -1:
		cells.push_front(Vector3(x0 + (c % nx) * CELL, y, z0 + (c / nx) * CELL))
		c = came[c]
	cells[0] = from
	cells[cells.size() - 1] = to
	# pulled tight: from each kept point, the farthest point a straight line reaches at no more cost than the grid's way
	var out: Array = []
	var a := 0
	while a < cells.size() - 1:
		var b := cells.size() - 1
		while b > a + 1:
			var lc := _line_cost(cells[a], cells[b], known)
			if lc < INF and lc <= (g[_idx(cells[b], x0, z0, nx)] - g[_idx(cells[a], x0, z0, nx)]) * 1.05 + 0.5:
				break
			b -= 1
		out.append(cells[b])
		a = b
	return out


func _idx(p: Vector3, x0: float, z0: float, nx: int) -> int:
	return int(round((p.z - z0) / CELL)) * nx + int(round((p.x - x0) / CELL))


## a straight line's cost in CELL steps (INF through anything known to be avoided)
func _line_cost(a: Vector3, b: Vector3, known: Dictionary) -> float:
	var L := Vector2(b.x - a.x, b.z - a.z).length()
	var n := maxi(1, int(ceil(L / 0.15)))          # (fine enough not to step between a small mine's trigger disc)
	var c := 0.0
	for i in n + 1:
		var q := a.lerp(b, float(i) / float(n))
		var k := cost_at(q, known)
		if is_inf(k):
			return INF
		c += k
	return c * (L / CELL) / float(n + 1)



# ---- taboo areas (KHAZ.taboo, forbids, tabooOk, tabooAudit: biomes/outlands/PLAN.md C6) ----
# An area a people will not build in, nor walk through if it can help it: {of: null (every people) | [culture or faction],
# why, shape (a hazard's, from its `at`)}. A record of a people the area names is barred; a record of no people is not.

## an area: `at` a Vector3 or [x, y, z], shape as a hazard's (cyl, sphere, box, poly; from `at`), of: [] for every people
func add_taboo(tid: String, at: Variant, shape: Dictionary, of: Array = [], why: String = "", ry: float = 0.0) -> Dictionary:
	var a: Array = [at.x, at.y, at.z] if at is Vector3 else at
	var rec := {"id": tid, "at": a, "ry": ry, "taboo": {"of": null if of.is_empty() else of.duplicate(), "why": why}, "shape": shape.duplicate(true)}
	taboos.append(rec)
	return rec


## who a record or a name is, as a taboo reads it: a string as given; a record's tags.faction, else tags.culture; null
static func who_of(who: Variant) -> Variant:
	if who == null:
		return null
	if who is String:
		return null if String(who) == "" else who
	var d: Dictionary = who
	var t: Dictionary = d.get("tags", d) if d.get("tags") is Dictionary else d
	return t.get("faction") if t.get("faction") != null else t.get("culture")


## the taboo areas barring `who` at (x, z): their ids; [] for no people
func forbids(x: float, z: float, who: Variant) -> Array:
	var c: Variant = who_of(who)
	var out: Array = []
	if c == null:
		return out
	for r_v: Variant in taboos:
		var r: Dictionary = r_v
		var of: Variant = r["taboo"].get("of")
		if of is Array and not (of as Array).has(c):
			continue
		if KHazard.inside(r, Vector3(x, 0.0, z), false) >= 0.0:
			out.append(r["id"])
	return out


## a placement predicate (KHAZ.tabooOk): fn(o) false where a taboo bars `who`. o: [x, z], {x, z, r} (a disc: its middle and
## eight points on its rim), or core/city's footprint {c: [x, z], u, v, hw, hd} (its middle, corners and edges' middles; a
## taboo whose middle falls inside the footprint bars it too)
func taboo_ok(who: Variant) -> Callable:
	return func(o: Variant) -> bool:
		var P: Array = []
		var foot := o is Dictionary and (o as Dictionary).has("c") and (o as Dictionary).has("u")
		if o is Array:
			P.append([float(o[0]), float(o[1])])
		elif foot:
			var c: Array = o["c"]
			var u: Array = o["u"]
			var v: Array = o["v"]
			var A := [float(u[0]) * float(o["hw"]), float(u[1]) * float(o["hw"])]
			var B := [float(v[0]) * float(o["hd"]), float(v[1]) * float(o["hd"])]
			P.append([float(c[0]), float(c[1])])
			for k: Array in [[1, 1], [-1, 1], [-1, -1], [1, -1]]:
				P.append([float(c[0]) + k[0] * A[0] + k[1] * B[0], float(c[1]) + k[0] * A[1] + k[1] * B[1]])
			for i in 4:
				P.append([(P[1 + i][0] + P[1 + (i + 1) % 4][0]) / 2.0, (P[1 + i][1] + P[1 + (i + 1) % 4][1]) / 2.0])
		else:
			var rr := float(o.get("r", 0.0))
			P.append([float(o["x"]), float(o["z"])])
			if rr > 0.0:
				for i in 8:
					P.append([float(o["x"]) + rr * cos(i * PI / 4.0), float(o["z"]) + rr * sin(i * PI / 4.0)])
		for q: Array in P:
			if not forbids(q[0], q[1], who).is_empty():
				return false
		if foot:
			var cw: Variant = who_of(who)
			if cw != null:
				for r_v: Variant in taboos:
					var r: Dictionary = r_v
					var of: Variant = r["taboo"].get("of")
					if of is Array and not (of as Array).has(cw):
						continue
					var dx := float(r["at"][0]) - float(o["c"][0])
					var dz := float(r["at"][2]) - float(o["c"][1])
					if absf(dx * float(o["u"][0]) + dz * float(o["u"][1])) <= float(o["hw"]) and absf(dx * float(o["v"][0]) + dz * float(o["v"][1])) <= float(o["hd"]):
						return false
		return true


## the check after placement (KHAZ.tabooAudit): every record of a people ({id, at, tags}) standing inside a taboo that
## bars it: [{id, taboo, who}]
func taboo_audit(recs: Array) -> Array:
	var out: Array = []
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if not (r.get("at") is Array) or (r.get("tags") is Dictionary and (r["tags"] as Dictionary).has("taboo")):
			continue
		var F := forbids(float(r["at"][0]), float(r["at"][2]), r)
		if not F.is_empty():
			out.append({"id": r["id"], "taboo": F[0], "who": who_of(r)})
	return out
