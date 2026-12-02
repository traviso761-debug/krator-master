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

var t := 0.0
var records: Array = []                 # [rec]
var by_id: Dictionary = {}
var areas: Dictionary = {}              # id -> Area3D
var overlay := false                    # draw each record's shape in its tell colour (KTAGS.hazardLayer's look)
var looks := DisplayServer.get_name() != "headless"    # draw each record as it looks in the world (KHazardLook)
var _looks: Dictionary = {}             # id -> Node3D (null: its kind has no look)
var _marks: Dictionary = {}             # id -> MeshInstance3D
var _n := 0
var fields: Dictionary = {}             # ambient field -> Callable(p: Vector3, t: float) -> float (KHAZ.provide)


static func from_import(node: Node3D) -> KHazardSet:
	var s := KHazardSet.new()
	s.name = "HazardSet"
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
				var lk := KHazardLook.build(rec)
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


## a body steps at p with `mass` kg: triggers and mines whose shape holds it go off. Returns what went off
func step_on(p: Vector3, mass: float = 70.0) -> Array:
	var fired: Array = []
	for rec_v: Variant in near(p):
		var rec: Dictionary = rec_v
		var h := KHazard.of(rec)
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
