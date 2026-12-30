extends Node3D
## Esper's dead (krator/kcorpses.gd's records, drawn and seen to by the town).
##
## One who falls in a fight for real (es_fight.gd) is left as a body: a still figure, a copy of his own as he fell, and
## his crowd slot goes back to the pool. A body lies three days of game time and is gone, unless it is preserved
## (salted: esper.gd, P with two salt in the pack) or taken away first.
##
## The town takes away the bodies on its own ground (within TOWN_REACH of the centre) once the bell is down and in
## daylight: two bearers (adults who are not on a task that cannot wait) walk out to the body, lift it on a litter and
## carry it off. Its own dead and the neutral go to the burial ground outside the River Gate: laid out, and a funeral
## within the hour (the household and friends of the dead, the bearers), then a grave. An enemy goes in the pit north-
## east of the walls, which takes him (the mass grave).
##
## The sim's side is in its tasks (es_sim_layer._choose_task asks task(c) first): FETCH (to the body), BEAR (with it),
## MOURN (at the grave). tick() is called each slice; frame() each drawn frame.

const KCorpses := preload("res://krator/kcorpses.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KCharLie := preload("res://krator/character/kchar_lie.gd")

const TOWN_REACH := 520.0         # metres from the centre: the town's own ground (the walls, the fields, the halt)
static var BEAR_M_MIN: float = 0.9 / KGamePace.game_min_per_s()   # two carrying a litter, metres a game minute (0.9 m/s)
const WAIT_MIN := 40.0            # a bearer waits this long for the other before carrying alone (dragging)
const FUNERAL_AFTER := 20.0       # minutes after the body is laid out, at the least: it waits for its mourners to walk there
const FUNERAL_WAIT_MAX := 180.0   # ... and no longer than this for the farthest of them
const FUNERAL_MIN := 45.0
const MOURNERS_MAX := 10
const LITTER_Y := 0.73            # the litter, and the body on it, above the ground while borne (at the bearers' hands)

class Body extends Node3D:
	## a body as the world sees it: the party's search (kparty_law) reads fig and feet(), as of any member
	var fig: KCharFigure = null
	var who := ""
	var cid := ""                  # the corpse record's id
	var axis_yaw := 0.0            # which way the body lies (hips to head), at the fall
	var litter: Node3D = null
	func feet() -> Vector3:
		return global_position


var sim: Node = null
var reg: RefCounted = null        # KCorpses
var party: Node3D = null          # the player's party when there is one: its body things go when a body is taken away
var bodies := {}                  # corpse id -> Body
var jobs := {}                    # corpse id -> {bearers: [cit ids], arrived: {cid: t}, place, dest, t_open}
var funerals := {}                # corpse id -> {t0, t1, mourners: {cid: minutes to walk there}, place}
var graves: Array = []            # [{pos, yaw}] drawn mounds
var burial := Vector2.ZERO
var pit := Vector2.ZERO
var _grave_root: Node3D
var _mat_earth: StandardMaterial3D
var _mat_stone: StandardMaterial3D
var _mat_wood: StandardMaterial3D
var _mat_cloth: StandardMaterial3D
var _plots := 0
var said: Array = []              # what the town did, newest last (the host shows it)
var stats := {"fell": 0, "buried": 0, "dumped": 0, "rotted": 0, "preserved": 0, "funerals": 0}


func setup(p_sim: Node) -> void:
	sim = p_sim
	name = "EsDead"
	reg = KCorpses.new()
	_mat_earth = _mat(Color(0.42, 0.33, 0.24), 0.95)
	_mat_stone = _mat(Color(0.62, 0.57, 0.50), 0.85)
	_mat_wood = _mat(Color(0.36, 0.25, 0.15), 0.8)
	_mat_cloth = _mat(Color(0.78, 0.74, 0.66), 0.9)
	var laid: Dictionary = sim.get("laid")
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var band: Dictionary = sim.get("band")
	var camp_dir := Vector2(0.65, -0.76)
	if not band.is_empty():
		camp_dir = ((band["camp_v"] as Vector2) - cen).normalized()
	# the burial ground outside the River Gate (the valley side, away from the raiders), the pit toward their hills
	var river := cen + Vector2(-0.6, 0.8)
	for g_v: Variant in (laid.get("gates", []) as Array):
		if str((g_v as Dictionary).get("role", "")) == "river":
			river = Vector2(float((g_v as Dictionary)["x"]), float((g_v as Dictionary)["z"]))
	burial = _clear_spot(cen, (river - cen).normalized(), 330.0)
	pit = _clear_spot(cen, camp_dir.rotated(-0.7), 380.0)
	var b: Dictionary = sim.call("_add_place", "es.burial", {"kind": "burial", "acts": [], "hours": [0, 24], "outdoor": true})
	b["door"] = burial
	b["centre"] = burial
	var p: Dictionary = sim.call("_add_place", "es.pit", {"kind": "pit", "acts": [], "hours": [0, 24], "outdoor": true})
	p["door"] = pit + (cen - pit).normalized() * 4.0
	p["centre"] = p["door"]
	p["spots"] = [p["door"] + (cen - pit).normalized().orthogonal() * 0.9, p["door"] - (cen - pit).normalized().orthogonal() * 0.9]
	_grave_root = Node3D.new()
	_grave_root.name = "Graves"
	add_child(_grave_root)
	_draw_grounds()


func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c.srgb_to_linear()
	m.roughness = rough
	return m


func _h(x: float, z: float) -> float:
	var g: RefCounted = sim.get("ground")
	return float(g.call("height_at", x, z)) if g != null else 0.0


## the ground under a point of the world, in the world (KCharFigure.ground): the town's own, wherever it stands (Greater
## Xanadu has it at its pin)
func _ground_under(p: Vector3) -> float:
	var at := to_local(p)
	return to_global(Vector3(at.x, _h(at.x, at.z), at.z)).y


## a spot `r` from the centre roughly along `dir`, clear of every field (45 m from a field's middle) and the tracks' camps
func _clear_spot(cen: Vector2, dir: Vector2, r: float) -> Vector2:
	var fields: Array = (sim.get("laid") as Dictionary).get("fields", [])
	var best := cen + dir * r
	var best_d := -1.0
	for k in range(25):
		var ang := (float(k) - 12.0) * 0.06
		for rr: float in [r, r + 40.0, r + 80.0]:
			var q := cen + dir.rotated(ang) * rr
			var dmin := 1e9
			for f_v: Variant in fields:
				var f: Dictionary = f_v
				dmin = minf(dmin, q.distance_to(Vector2(float(f["x"]), float(f["z"]))) - 0.5 * maxf(float(f.get("w", 30.0)), float(f.get("d", 30.0))))
			if dmin > best_d:
				best_d = dmin
				best = q
			if dmin > 30.0:
				return q
	return best


## the burial ground's low wall of field stones and its gate gap; the pit and its spoil
func _draw_grounds() -> void:
	var root := Node3D.new()
	root.name = "BurialGround"
	add_child(root)
	var n := 28
	for i in range(n):
		if i == 0 or i == 1:
			continue                              # the way in, facing the town
		var a0 := float(i) / float(n) * TAU + (burial - Vector2.ZERO).angle_to(Vector2.ZERO - burial)
		var q := burial + Vector2(cos(a0), sin(a0)) * 14.0
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(3.0, 0.7, 0.55)
		mi.mesh = bm
		mi.material_override = _mat_stone
		mi.position = Vector3(q.x, _h(q.x, q.y) + 0.25, q.y)
		mi.rotation.y = -a0 + PI * 0.5
		root.add_child(mi)
	var pr := Node3D.new()
	pr.name = "Pit"
	add_child(pr)
	var hole := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 4.2
	cm.bottom_radius = 3.4
	cm.height = 0.08
	hole.mesh = cm
	hole.material_override = _mat(Color(0.16, 0.12, 0.09), 1.0)
	hole.position = Vector3(pit.x, _h(pit.x, pit.y) + 0.03, pit.y)
	pr.add_child(hole)
	var spoil := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 3.0
	sm.height = 2.2
	spoil.mesh = sm
	spoil.material_override = _mat_earth
	spoil.scale = Vector3(1.6, 0.55, 1.0)
	var away := (pit - Vector2.ZERO).normalized()
	var sp := pit + away * 7.0
	spoil.position = Vector3(sp.x, _h(sp.x, sp.y) - 0.2, sp.y)
	pr.add_child(spoil)


# ------------------------------------------------------------------------------------------------------------ bodies
## one who fell in a fight: a still copy of his figure as it lies (the original goes back to the crowd's pool)
## side: friend, neutral or enemy from the town's view; of: whose (a citizen's id, a raider's). -> the Body
func from_fallen(src: KCharFigure, holder: Node3D, who: String, side: String, of: String = "") -> Node3D:
	if src == null or src.skeleton == null:
		return null
	var copy: KCharFigure = KratorSimCrowdScript.create_cached_figure(src.body)
	if copy == null:
		return null
	var hips_w := holder.global_position
	var head_w := holder.global_position + Vector3(0.0, 0.0, 1.0)
	var hb := src.skeleton.find_bone("Hips")
	var hd := src.skeleton.find_bone("Head")
	if hb >= 0 and hd >= 0:
		hips_w = src.skeleton.global_transform * src.skeleton.get_bone_global_pose(hb).origin
		head_w = src.skeleton.global_transform * src.skeleton.get_bone_global_pose(hd).origin
	var b := Body.new()
	b.name = "Body_%d" % (bodies.size() + 1)
	add_child(b)
	b.global_position = Vector3(hips_w.x, _h(hips_w.x, hips_w.z), hips_w.z)
	var mount := Node3D.new()
	mount.name = "Mount"
	b.add_child(mount)
	mount.add_child(copy)
	copy.apply(src.record)
	copy.set_process(false)
	if src.held.get("R") != null or src.held.get("L") != null:
		copy.hold(src.held.duplicate())
	mount.global_transform = src.global_transform
	for i in range(mini(src.skeleton.get_bone_count(), copy.skeleton.get_bone_count())):
		copy.skeleton.set_bone_pose(i, src.skeleton.get_bone_pose(i))
	copy.skeleton.basis = src.skeleton.basis     # (it leans with the ground it lies on)
	if not src.lying:                            # (taken over before it had come to rest)
		KCharLie.settle(copy, _ground_under)
	b.fig = copy
	b.who = who
	b.axis_yaw = atan2(head_w.x - hips_w.x, head_w.z - hips_w.z)
	var died: float = float(sim.get("clock_min"))
	b.cid = reg.call("add", who, side, b.global_position, b.axis_yaw, died, of)
	bodies[b.cid] = b
	stats["fell"] += 1
	return b


## one left lying by a fight that was not drawn (a raid rolled far from the player): a body without a figure, still a
## record for the town to see to (a figure is made for it the first time it is near enough to be seen)
func unseen(who: String, side: String, at: Vector2, of: String = "") -> String:
	return str(reg.call("add", who, side, Vector3(at.x, _h(at.x, at.y), at.y), 0.0, float(sim.get("clock_min")), of))


## salted, or otherwise kept: it will not rot
func preserve(cid: String, how: String) -> bool:
	var ok := bool(reg.call("preserve", cid, how))
	if ok:
		stats["preserved"] += 1
		said.append("The body of %s is %s: it will keep" % [str((reg.call("get_rec", cid) as Dictionary)["who"]), str(KCorpses.PRESERVE.get(how, how))])
	return ok


## the body nearest `at` within `r` (lying), or ""
func nearest(at: Vector3, r: float = 2.5) -> String:
	var best := ""
	var bd := r
	for id: String in bodies:
		var rec: Dictionary = reg.call("get_rec", id)
		if str(rec.get("state", "")) != "lying":
			continue
		var d := (bodies[id] as Node3D).global_position.distance_to(at)
		if d < bd:
			bd = d
			best = id
	return best


# ------------------------------------------------------------------------------------------------------------ the sim
## each sim slice: rot, open jobs for the bodies on the town's ground, close funerals
func tick() -> void:
	var now: float = float(sim.get("clock_min"))
	for id: Variant in reg.call("tick", now):
		stats["rotted"] += 1
		_drop(str(id))
		jobs.erase(str(id))
	for id: String in funerals.keys():
		var fu: Dictionary = funerals[id]
		if now >= float(fu["t1"]):
			_bury(id)
	# a body whose bearers were called away (the bell) is put down where they were: it is fetched again later
	for id: String in bodies.keys():
		var rec: Dictionary = reg.call("get_rec", id)
		if str(rec.get("state", "")) != "borne":
			continue
		var carrying := false
		for b_v: Variant in (rec.get("by", []) as Array):
			var c: Dictionary = sim.call("_cit", str(b_v))
			if not c.is_empty() and str(c["act"]) == "BEAR" and str(c.get("undertake", "")) == id:
				carrying = true
		if not carrying:
			var p3: Vector3 = rec["pos"]
			rec["pos"] = Vector3(p3.x, _h(p3.x, p3.z), p3.z)
			reg.call("set_state", id, "lying", now)
			var bd: Body = bodies[id]
			bd.position = rec["pos"]
			rec["yaw"] = bd.rotation.y + bd.axis_yaw
			jobs.erase(id)
	if bool(sim.get("alarm")):
		return
	var h := fmod(now / 60.0, 24.0)
	if h < 6.0 or h > 19.0:
		return
	var laid: Dictionary = sim.get("laid")
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	for id_v: Variant in reg.call("lying_near", cen, TOWN_REACH):
		var id := str(id_v)
		if jobs.has(id):
			continue
		var rec: Dictionary = reg.call("get_rec", id)
		var p3: Vector3 = rec["pos"]
		var at := Vector2(p3.x, p3.z)
		var side := Vector2(sin(float(rec["yaw"])), cos(float(rec["yaw"]))).orthogonal()
		var pl: Dictionary = sim.call("_add_place", "es.dead.%s" % id, {"kind": "dead", "acts": [], "hours": [0, 24], "outdoor": true})
		pl["door"] = at
		pl["centre"] = at
		pl["spots"] = [at + side * 0.85, at - side * 0.85]
		jobs[id] = {"bearers": [], "arrived": {}, "place": pl["id"], "dest": "es.pit" if str(rec["side"]) == "enemy" else "es.burial", "t_open": now}


## a citizen's task, asked before any other once the bell is down (true when handled)
func task(c: Dictionary) -> bool:
	if bool(sim.get("alarm")) or bool(c.get("dead", false)):
		return false
	var now: float = float(sim.get("clock_min"))
	var cid: String = str(c["id"])
	# a mourner, while the funeral is on
	for id: String in funerals:
		var fu: Dictionary = funerals[id]
		if (fu["mourners"] as Dictionary).has(cid) and now >= float(fu["t0"]) - maxf(25.0, float((fu["mourners"] as Dictionary)[cid])) and now < float(fu["t1"]) - 1.0:
			if str(c["act"]) == "MOURN" and str(c["place"]) == str(fu["place"]):
				return false                      # (its mourning is done: back to its day)
			sim.call("_assign", c, str(fu["place"]), "MOURN",
				maxf(1.0, float(fu["t1"]) - now - 1.0 - float(sim.call("_walk_min", str(c["place"]), str(fu["place"])))))
			return true
	var job_id := str(c.get("undertake", ""))
	if job_id != "" and not jobs.has(job_id):
		c.erase("undertake")
		job_id = ""
	if job_id != "":
		return _bearer(c, job_id, now)
	# one more pair of hands wanted? (adults with no post that cannot be left: not the lancers or militia on watch)
	if str(c["age"]) != "adult" or bool(c.get("in_party", false)) or str(c["role"]) in ["lancer", "militia"]:
		return false
	var h := fmod(now / 60.0, 24.0)
	if h < 6.0 or h > 19.0:
		return false
	var here: Vector2 = c["pos"]
	for id: String in jobs:
		var j: Dictionary = jobs[id]
		if (j["bearers"] as Array).size() >= 2:
			continue
		var pl: Dictionary = (sim.get("places") as Dictionary)[j["place"]]
		if (pl["door"] as Vector2).distance_to(here) > 360.0:
			continue
		(j["bearers"] as Array).append(cid)
		c["undertake"] = id
		sim.call("_assign", c, str(j["place"]), "FETCH", 1.0)
		return true
	return false


func _bearer(c: Dictionary, id: String, now: float) -> bool:
	var j: Dictionary = jobs[id]
	var rec: Dictionary = reg.call("get_rec", id)
	var cid: String = str(c["id"])
	var st := str(rec.get("state", ""))
	if st == "gone" or rec.is_empty():
		c.erase("undertake")
		jobs.erase(id)
		return false
	if st == "lying" and str(c["act"]) not in ["FETCH", "WAIT"]:
		# (called away on the way, by the bell: back out to the body)
		(j["arrived"] as Dictionary).erase(cid)
		sim.call("_assign", c, str(j["place"]), "FETCH", 1.0)
		return true
	if st == "lying":
		(j["arrived"] as Dictionary)[cid] = now
		var bearers: Array = j["bearers"]
		var all_in: bool = bearers.size() >= 2 and (j["arrived"] as Dictionary).size() >= bearers.size()
		var first_t: float = now
		for t_v: Variant in (j["arrived"] as Dictionary).values():
			first_t = minf(first_t, float(t_v))
		if all_in or now - first_t >= WAIT_MIN:
			_lift(id, j, now)
			return true
		sim.call("_assign", c, str(j["place"]), "WAIT", 3.0)
		return true
	if str(c["act"]) == "BEAR":
		c.erase("undertake")
		if st == "borne":
			_set_down(id, j, now)
		return false
	return false


## both bearers there: the body on the litter, and off to the burial ground or the pit
func _lift(id: String, j: Dictionary, now: float) -> void:
	var by: Array = []
	for b_v: Variant in j["bearers"]:
		var c: Dictionary = sim.call("_cit", str(b_v))
		if c.is_empty() or not (j["arrived"] as Dictionary).has(str(b_v)):
			continue
		by.append(str(b_v))
	reg.call("set_state", id, "borne", now)
	var rec: Dictionary = reg.call("get_rec", id)
	rec["by"] = by
	rec["dest"] = j["dest"]
	var plot := _plot_spot() if str(j["dest"]) == "es.burial" else pit
	rec["plot"] = plot
	var dp: Dictionary = (sim.get("places") as Dictionary)[j["dest"]]
	# the two walk side by side, the body between them (the litter's width), to its plot or the pit's lip
	var dir := (plot - ((sim.get("places") as Dictionary)[j["place"]]["door"] as Vector2)).normalized()
	var side := dir.orthogonal()
	dp["spots"] = [plot + side * 0.85 - dir * 1.2, plot - side * 0.85 - dir * 1.2]
	dp["taken"] = {}
	for b_id: String in by:
		var c: Dictionary = sim.call("_cit", b_id)
		sim.call("_assign", c, str(j["dest"]), "BEAR", 2.0, BEAR_M_MIN)
	_unthing(id)
	var b: Body = bodies.get(id)
	if b != null:
		_litter(b)
	said.append("%s's body is borne to the %s" % [str(rec["who"]), "burial ground" if str(j["dest"]) == "es.burial" else "pit"])


## at the grave, or the pit
func _set_down(id: String, j: Dictionary, now: float) -> void:
	var rec: Dictionary = reg.call("get_rec", id)
	var plot: Vector2 = rec.get("plot", burial)
	var b: Body = bodies.get(id)
	if str(j["dest"]) == "es.pit":
		reg.call("set_state", id, "dumped", now)
		stats["dumped"] += 1
		said.append("%s is thrown in the pit" % str(rec["who"]))
		_drop(id)
		jobs.erase(id)
		return
	reg.call("set_state", id, "laid_out", now)
	rec["pos"] = Vector3(plot.x, _h(plot.x, plot.y), plot.y)
	if b != null:
		b.position = rec["pos"]
		b.rotation.y = 0.0
		if b.litter != null:
			b.litter.position.y = -LITTER_Y + 0.05
		if b.fig != null:
			KCharLie.settle(b.fig, _ground_under)
	# the funeral: those of the house, the friends (of the people, living near), the bearers
	var mourners := {}
	for b_v: Variant in (rec.get("by", []) as Array):
		mourners[str(b_v)] = true
	var of := str(rec.get("of", ""))
	var dc: Dictionary = sim.call("_cit", of) if of != "" else {}
	var people: String = str(dc.get("people", ""))
	if not dc.is_empty():
		for c_v: Variant in (sim.get("citizens") as Array):
			var c: Dictionary = c_v
			if mourners.size() >= MOURNERS_MAX:
				break
			if str(c["hh"]) == str(dc["hh"]) and not bool(c.get("dead", false)):
				mourners[str(c["id"])] = true
		var k := 0
		for c_v: Variant in (sim.get("citizens") as Array):
			var c: Dictionary = c_v
			if mourners.size() >= MOURNERS_MAX:
				break
			k += 1
			if str(c["age"]) == "adult" and str(c.get("people", "")) == people and not bool(c.get("dead", false)) and float(sim.call("_h", int(c["seed"]), int(id.get_slice(".", 1)))) < 0.04:
				mourners[str(c["id"])] = true
	var fp := "es.funeral.%s" % id
	var pl: Dictionary = sim.call("_add_place", fp, {"kind": "funeral", "acts": [], "hours": [0, 24], "outdoor": true})
	pl["door"] = plot
	pl["centre"] = plot
	var spots: Array = []
	for i in range(14):
		var a := float(i) / 14.0 * TAU
		spots.append(plot + Vector2(cos(a) * 2.6, sin(a) * 1.9))
	pl["spots"] = spots
	# (each mourner's walk there from where they are, in game minutes, and a little over: they set out in time for it)
	var wait := FUNERAL_AFTER
	for cid_v: Variant in mourners:
		var mc: Dictionary = sim.call("_cit", str(cid_v))
		var walk := 5.0
		if not mc.is_empty() and not (rec.get("by", []) as Array).has(str(cid_v)):
			walk += float(sim.call("_walk_min", str(mc["place"]), fp))
		mourners[cid_v] = walk
		wait = maxf(wait, walk)
	var t0 := now + minf(wait, FUNERAL_WAIT_MAX)
	funerals[id] = {"t0": t0, "t1": t0 + FUNERAL_MIN, "mourners": mourners, "place": fp}
	stats["funerals"] += 1
	said.append("%s is laid out at the burial ground; the funeral is in %d minutes (%d to mourn)" % [str(rec["who"]), roundi(t0 - now), mourners.size()])
	jobs.erase(id)


func _bury(id: String) -> void:
	var rec: Dictionary = reg.call("get_rec", id)
	funerals.erase(id)
	reg.call("set_state", id, "buried", float(sim.get("clock_min")))
	stats["buried"] += 1
	var plot: Vector2 = rec.get("plot", burial)
	_mound(plot, float(rec.get("yaw", 0.0)))
	said.append("%s is buried" % str(rec["who"]))
	_drop(id)


func _plot_spot() -> Vector2:
	# rows of graves inside the wall, head to the west
	var row := _plots / 6
	var col := _plots % 6
	_plots += 1
	return burial + Vector2((float(col) - 2.5) * 2.4, (float(row) - 2.0) * 3.2)


func _mound(at: Vector2, _yaw: float) -> void:
	var y := _h(at.x, at.y)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.6
	sm.height = 0.5
	mi.mesh = sm
	mi.material_override = _mat_earth
	mi.scale = Vector3(1.0, 1.0, 3.2)
	mi.position = Vector3(at.x, y + 0.02, at.y)
	_grave_root.add_child(mi)
	var st := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.42, 0.7, 0.12)
	st.mesh = bm
	st.material_override = _mat_stone
	st.position = Vector3(at.x, y + 0.33, at.y - 1.05)
	_grave_root.add_child(st)
	graves.append({"pos": Vector3(at.x, y, at.y)})


func _litter(b: Body) -> void:
	if b.litter != null:
		return
	var l := Node3D.new()
	l.name = "Litter"
	b.add_child(l)
	for s: float in [-0.32, 0.32]:
		var pole := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.05, 0.05, 2.6)
		pole.mesh = pm
		pole.material_override = _mat_wood
		pole.position = Vector3(s, 0.0, 0.0)
		l.add_child(pole)
	var cloth := MeshInstance3D.new()
	var cm := BoxMesh.new()
	cm.size = Vector3(0.62, 0.02, 1.9)
	cloth.mesh = cm
	cloth.material_override = _mat_cloth
	cloth.position = Vector3(0.0, -0.01, 0.0)
	l.add_child(cloth)
	l.rotation.y = b.axis_yaw
	b.litter = l
	if b.fig != null:                            # (flat on the cloth, however the ground sloped where it fell)
		KCharLie.settle(b.fig, func(_p: Vector3) -> float: return b.global_position.y)


## a body no longer there to be searched (borne away, buried, rotted): out of the party's things
func _unthing(id: String) -> void:
	var b: Body = bodies.get(id)
	if party == null or b == null or not is_instance_valid(party):
		return
	var things: Dictionary = party.get("things")
	for t_id: Variant in things.keys():
		if (things[t_id] as Dictionary).get("body_of") == b:
			party.call("remove_thing", str(t_id))


func _drop(id: String) -> void:
	_unthing(id)
	var b: Body = bodies.get(id)
	if b != null:
		b.queue_free()
	bodies.erase(id)


# ------------------------------------------------------------------------------------------------------------ drawing
## a figure for a body that had none (left by a raid rolled out of sight), once the viewer comes near it: a raider of
## the band (or a townsman) as he fell, the knock-down's last frame
func _ensure_figs() -> void:
	var v: Vector3 = sim.get("_viewer")
	if not is_finite(v.x):
		return
	var made := 0
	for id: String in reg.get("order"):
		if bodies.has(id) or made >= 2:
			continue
		var rec: Dictionary = reg.call("get_rec", id)
		if not bool(reg.call("present", rec)):
			continue
		var p3: Vector3 = rec["pos"]
		if Vector2(p3.x, p3.z).distance_to(Vector2(v.x, v.z)) > 140.0:
			continue
		var n := int(id.get_slice(".", 1))
		var look: Dictionary = sim.call("_look_of", str(rec["of"])) if str(rec.get("of", "")) != "" else {}      # (as he was)
		var body_id := str(look["body"]) if not look.is_empty() else ("mpfb_male" if n % 4 != 3 else "mpfb_female")
		var fig: KCharFigure = KratorSimCrowdScript.create_cached_figure(body_id)
		if fig == null:
			continue
		var b := Body.new()
		b.name = "Body_u%d" % n
		add_child(b)
		b.position = p3
		b.add_child(fig)
		var enemy := str(rec["side"]) == "enemy"
		fig.apply(KratorSimCrowdScript._record_of(look, n, fig.kit) if not look.is_empty()
			else KratorSimCrowdScript.build_cultural_record(9100 + n * 17, fig.kit, "dasri", "dune_raider" if enemy else "peasant"))
		fig.set_process(false)
		b.rotation.y = float(rec["yaw"])
		if fig.player.has_animation("knock_down"):
			fig.play("knock_down")
			fig.stay_at_end()
			fig._process(0.02)
			# (the hips over its place and the head the record's way, as from_fallen has them: the clip throws the body
			# 1.7 m back, and it was carried beside its litter)
			var hips := fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Hips")).origin * fig.size
			var head := fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Head")).origin * fig.size
			b.axis_yaw = atan2(head.x - hips.x, head.z - hips.z)
			b.rotation.y -= b.axis_yaw
			fig.position = Vector3(-hips.x, 0.0, -hips.z)
			fig.ground = _ground_under
			fig._process(0.02)
		b.fig = fig
		b.who = str(rec["who"])
		b.cid = id
		bodies[id] = b
		if str(rec["state"]) == "borne":
			_litter(b)
		made += 1


## each drawn frame: a borne body goes between its bearers, at litter height, head first
func frame() -> void:
	_ensure_figs()
	for id: String in bodies:
		var rec: Dictionary = reg.call("get_rec", id)
		if str(rec.get("state", "")) != "borne":
			continue
		var b: Body = bodies[id]
		var by: Array = rec.get("by", [])
		var pts: Array = []
		var yaw := 0.0
		for b_v: Variant in by:
			var c: Dictionary = sim.call("_cit", str(b_v))
			if c.is_empty():
				continue
			var cp: Dictionary = sim.call("citizen_pos", c)
			pts.append(cp["pos"])
			yaw = float(cp["yaw"])
		if pts.is_empty():
			continue
		var mid := Vector2.ZERO
		for p: Vector2 in pts:
			mid += p
		mid /= float(pts.size())
		if pts.size() == 1:
			mid -= Vector2(sin(yaw), cos(yaw)) * 1.3        # dragged behind one
		b.position = Vector3(mid.x, _h(mid.x, mid.y) + (LITTER_Y if pts.size() > 1 else 0.05), mid.y)
		b.rotation.y = yaw - b.axis_yaw
		rec["pos"] = b.position


func report() -> Dictionary:
	var out := stats.duplicate()
	out["records"] = reg.call("counts")
	out["jobs"] = jobs.size()
	out["funerals_on"] = funerals.size()
	out["graves"] = graves.size()
	return out
