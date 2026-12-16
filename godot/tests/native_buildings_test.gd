extends SceneTree
## Native building packs (godot/data/buildings/*.glb + .glb.json, written by godot/tools/_native_building_kit.py):
##   & <godot> --headless --path godot -s res://tests/native_buildings_test.gd [-- --pack=civic-law]
## Discovers every pack in res://data/buildings and checks them ONE AT A TIME: loads the pack alone through a fresh
## KratorMultikitCity (the kit loader towns use), lays every prototype as a lot, checks each piece, then frees the pack's
## nodes, its city and the shared maps before the next pack (memory, 2026-12-15: all 16 packs laid at once reached
## 24.7 GB). Each pack's peak is printed ("pack X done ... static MB"). Checks per piece:
##   1. format: native / culture / venue / source fields; io on workshops; lighting meta (interiorBox, fixtures, portals)
##   2. grounding: the lowest vertex of the laid piece sits at y = 0 (+-1 cm)
##   3. PBR: every surface's material is the library shader with albedo, normal and roughness textures (the pack's
##      families in its texDir, godot/data/buildings/tex, shared by every native pack)
##   4. walk-in: a CharacterBody3D (the esper walker: capsule r 0.36 h 1.74, 0.42 m step-up) walks through EVERY door
##      portal (doors open; a locked door is unlocked for its walk and reported as locked) from its walkFrom to its
##      walkTo, against KratorKitWalkBoxes boxes of the mesh (the surfaces towns' KratorKitWalkBoxes take: no
##      non-structural ornament, glass, thatch, medallions or roof tiles; _walk_soups) plus the door leaves' own
##      colliders; the main door's walk must end inside the lighting interiorBox
##   4b. upstairs: every recorded stair flight (meta 'stairs') is walked from its foot, via its head, to its landing
##   5. walls stop it: every wall probe (a walk straight at a solid wall) ends short of the wall
##   6. roofs closed: an upward ray from points in every enclosed room hits the piece's own triangles
##   7. no Label3D (no English text) under the city
##  Negatives: a door blocked by a box must fail its walk-in; the same piece lifted 0.6 m must fail grounding; a ray
##  from open ground must find no roof; a wall probe with no building present must go through; a door locked again (it
##  stays shut when every door is opened) must stop its walk-in.

const DIR := "res://data/buildings"
const SPACING := 80.0
const COLS := 5
const WALK_SPD := 4.0
const SUBSTEPS := 8

var passes := 0
var fails := 0
var city: KratorMultikitCity = null
var city_root: Node3D = null
var lots: Array = []          # {pid, kit, key, v, x, z, xf, meta}
var tick := 0
var running := false
var done := false
var pack_filter := ""
var packs: Array = []
var pack_nodes: Array = []   # every node one pack's checks added under root, freed before the next pack
var peak_static := 0
var locked_ids := {}          # door id -> true: the pack's locked doors, unlocked for their walk-ins


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  " + detail) if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pack="):
			pack_filter = a.substr(7)
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".glb.json"):
			var pk := f.trim_suffix(".glb.json")
			if pack_filter == "" or pk == pack_filter:
				packs.append(pk)
	packs.sort()
	ok("packs discovered in " + DIR, packs.size() > 0, "%d" % packs.size())


func _add(n: Node) -> void:
	root.add_child(n)
	pack_nodes.append(n)


## one pack alone: its city, its lots laid, the ground, the walk boxes, the doors opened
func _build_pack(pk: String) -> void:
	lots = []
	city = KratorMultikitCity.new(DIR)
	var loaded := city.ensure_kit(pk)
	ok("pack %s loads through KratorMultikitCity" % pk, loaded)
	var doc: Variant = KData.read_json(DIR + "/" + pk + ".glb.json")
	if not (doc is Dictionary):
		ok("pack %s meta parses" % pk, false)
		return
	ok("pack %s textures in the shared texDir" % pk, str((doc as Dictionary).get("texDir", "")) == "godot/data/buildings/tex",
		str((doc as Dictionary).get("texDir", "")))
	var i := 0
	var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
	var keys := protos.keys()
	keys.sort()
	for pkey in keys:
		var pm: Dictionary = protos[pkey]
		var x := float(i % COLS) * SPACING
		var z := float(i / COLS) * SPACING
		var L := {"kit": pk, "key": str(pm["key"]), "v": int(pm["v"]), "x": x, "z": z, "ry": 0.0, "tag": "%s_%d" % [pk, i]}
		lots.append({"pid": pk + ":" + str(pkey), "lot": L, "xf": Transform3D(Basis(), Vector3(x, 0, z)), "meta": pm, "pack": pk})
		i += 1
	var plan_lots: Array = []
	for R in lots:
		plan_lots.append(R["lot"])
	city_root = city.build_plan({"lots": plan_lots})
	_add(city_root)
	# the ground
	var gb := StaticBody3D.new()
	var gcs := CollisionShape3D.new()
	var gbox := BoxShape3D.new()
	gbox.size = Vector3(SPACING * COLS + 200.0, 1.0, SPACING * (ceil(float(lots.size()) / COLS) + 1.0) + 200.0)
	gcs.shape = gbox
	gb.add_child(gcs)
	gb.position = Vector3(SPACING * COLS * 0.5, -0.5, SPACING * ceil(float(lots.size()) / COLS) * 0.5)
	_add(gb)
	# walk boxes from each piece's mesh (as towns build them), placed on the lot
	for R in lots:
		var P: Dictionary = city.protos.get(R["pid"], {})
		ok("%s prototype indexed" % R["pid"], not P.is_empty())
		if P.is_empty():
			continue
		var soups: Array = _walk_soups(P)
		var portals: Array = ((R["meta"] as Dictionary)["lighting"] as Dictionary).get("portals", [])
		var boxes := KratorKitWalkBoxes.voxel_boxes(soups, portals)
		var sb := StaticBody3D.new()
		sb.name = "Walk_" + str(R["lot"]["tag"])
		for b: AABB in boxes:
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = b.size
			cs.shape = bs
			cs.position = b.position + b.size * 0.5
			sb.add_child(cs)
		sb.transform = R["xf"]
		_add(sb)
		R["boxes"] = boxes.size()
	var rig: Dictionary = city_root.get_meta("door_rig", {})
	var n_open := KratorKitDoors.set_all_open(rig, 1.0, true)
	ok("pack %s door leaves spawned and opened" % pk, n_open > 0, "%d doors" % n_open)
	# locked doors (set_all_open leaves them shut): unlocked and opened for their walk-ins, each reported as locked
	locked_ids = {}
	var dp := _door_portals(rig)
	for e_v in (rig.get("doors", []) as Array):
		var ent: Dictionary = e_v
		if KratorKitDoors.is_locked(ent):
			var RP0: Array = dp.get(str(ent.get("id", "")), [])
			locked_ids[str((RP0[1] as Dictionary).get("id", "")) if RP0.size() == 2 else str(ent.get("id", ""))] = true
			KratorKitDoors.set_locked(ent, false)
			ent["pass_open"] = true
	if not locked_ids.is_empty():
		KratorKitDoors.set_all_open(rig, 1.0, true)
		print("INFO  pack %s: %d locked doors unlocked for their walk-ins" % [pk, locked_ids.size()])


## each door-rig entry's portal, [lot, portal meta], by its entry id: KratorKitDoors names a lot's doors <lot>_d<n> (not
## by the portal's id), so an entry is matched by its record's "at" (the portal's pos through the lot's transform)
func _door_portals(rig: Dictionary) -> Dictionary:
	var pts: Array = []
	for R in lots:
		for pd_v in ((R["meta"] as Dictionary)["lighting"].get("portals", []) as Array):
			var pd: Dictionary = pd_v
			if str(pd.get("kind", "")) == "door" and pd.get("pos") is Array:
				pts.append([(R["xf"] as Transform3D) * _v3(pd["pos"]), R, pd])
	var out := {}
	for e_v in (rig.get("doors", []) as Array):
		var ent: Dictionary = e_v
		var at: Array = ((ent.get("rec", {}) as Dictionary).get("at", []) as Array)
		if at.size() < 3:
			continue
		var a := Vector3(float(at[0]), float(at[1]), float(at[2]))
		for q in pts:
			if (q[0] as Vector3).distance_to(a) < 0.05:
				out[str(ent.get("id", ""))] = [q[1], q[2]]
				break
	return out


## the surfaces towns' KratorKitWalkBoxes.request() builds walk boxes from (krator/kit_walk_boxes.gd): no
## non-structural ornament, no glass, no thatch / medallion fams, none of NO_COLLIDE_FAMS
func _walk_soups(P: Dictionary) -> Array:
	var soups: Array = []
	for s_v in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		if bool(s.get("non_structural", false)) or bool(s.get("glass", false)) or s.get("arrays") == null:
			continue
		var fam := str(s.get("fam", ""))
		if fam.begins_with("thatch") or fam.begins_with("med") or fam in KratorKitWalkBoxes.NO_COLLIDE_FAMS:
			continue
		var arr: Array = s["arrays"]
		soups.append([arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()])
	return soups


## everything one pack left: its nodes, its city (protos, arrays, materials) and the shared maps
func _free_pack() -> void:
	for n in pack_nodes:
		if is_instance_valid(n):
			(n as Node).queue_free()
	pack_nodes.clear()
	lots = []
	city_root = null
	city = null
	KratorKmat.clear_shared_maps()


func _run_all() -> void:
	var n_pieces := 0
	for pk in packs:
		_build_pack(pk)
		for _w in 4:
			await physics_frame
		if not lots.is_empty() and city_root != null:
			await _run()
		n_pieces += lots.size()
		var st := int(Performance.get_monitor(Performance.MEMORY_STATIC))
		peak_static = maxi(peak_static, st)
		print("pack %s done: %d pieces, static %d MB" % [pk, lots.size(), st / 1048576])
		_free_pack()
		for _w in 4:
			await physics_frame
	print("native_buildings_test: %d passed, %d failed (%d pieces, %d packs, peak static %d MB)" % [passes, fails, n_pieces, packs.size(), peak_static / 1048576])
	done = true


func _physics_process(_dt: float) -> bool:
	if done:
		quit(0 if fails == 0 else 1)
		return true
	tick += 1
	if tick < 8 or running:
		return false
	running = true
	_run_all()
	return false


# ---------------------------------------------------------------------------------------------------------------------
func _surface_min_y(P: Dictionary, lift := 0.0) -> float:
	var lo := INF
	for s_v in (P["surfaces"] as Array):
		var v: PackedVector3Array = (s_v as Dictionary)["arrays"][Mesh.ARRAY_VERTEX]
		for p in v:
			lo = minf(lo, p.y + lift)
	return lo


func _grounded(P: Dictionary, lift := 0.0) -> bool:
	return absf(_surface_min_y(P, lift)) <= 0.01


func _pbr_ok(P: Dictionary) -> Array:
	var bad: Array = []
	for s_v in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		var m: Variant = s.get("material")
		if not (m is ShaderMaterial):
			bad.append(str(s.get("fam", "?")) + ":not-shader")
			continue
		var sm := m as ShaderMaterial
		for par in ["albedo_tex", "normal_tex", "rough_tex"]:
			if not (sm.get_shader_parameter(par) is Texture2D):
				bad.append(str(s.get("fam", "?")) + ":" + par)
	return bad


## the first hit going up from `from_loc` against the piece's own triangles (local frame): its height, or INF
func _roof_over(P: Dictionary, from_loc: Vector3) -> float:
	var best := INF
	for s_v in (P["surfaces"] as Array):
		var arr: Array = (s_v as Dictionary)["arrays"]
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var nt := ix.size() / 3
		for t in nt:
			var a := v[ix[t * 3]]
			var b := v[ix[t * 3 + 1]]
			var c := v[ix[t * 3 + 2]]
			if maxf(a.y, maxf(b.y, c.y)) < from_loc.y:
				continue
			if minf(a.x, minf(b.x, c.x)) > from_loc.x or maxf(a.x, maxf(b.x, c.x)) < from_loc.x:
				continue
			if minf(a.z, minf(b.z, c.z)) > from_loc.z or maxf(a.z, maxf(b.z, c.z)) < from_loc.z:
				continue
			var hit: Variant = Geometry3D.ray_intersects_triangle(from_loc, Vector3.UP, a, b, c)
			if hit != null:
				best = minf(best, (hit as Vector3).y)
	return best


func _make_walker(pos: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	w.collision_layer = 0
	w.collision_mask = 1
	w.floor_max_angle = deg_to_rad(54.0)
	w.floor_snap_length = 0.55
	w.floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	w.add_child(col)
	root.add_child(w)
	w.global_position = pos
	return w


func _step(w: CharacterBody3D, S: Dictionary, target: Vector3, dt: float) -> void:
	var to_t := Vector3(target.x - w.global_position.x, 0.0, target.z - w.global_position.z)
	var wish := to_t.normalized() if to_t.length_squared() > 1e-4 else Vector3.ZERO
	var vel_y := float(S["vy"])
	if w.is_on_floor():
		vel_y = -0.5
	else:
		vel_y = maxf(vel_y - 20.0 * dt, -42.0)
	var horiz := wish * WALK_SPD * dt
	if w.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = w.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			# a step up (0.42): tried with 0.65 m clear over the walker, then 0.45 (the first treads of a flight under
			# the edge of the floor it climbs to: 2.3 m over the tread, but not the walker's 1.74 m + 0.65)
			for up_h: float in [0.65, 0.45]:
				var up_xf: Transform3D = w.global_transform.translated(Vector3(0.0, up_h, 0.0))
				if not w.test_move(up_xf, horiz):
					w.global_position.y += 0.42
					break
	w.velocity = Vector3(wish.x * WALK_SPD, vel_y, wish.z * WALK_SPD)
	w.move_and_slide()
	S["vy"] = vel_y


## walk every job ({from, to} global) in parallel; returns each walker's end position
func _walk(jobs: Array, ticks := 420) -> Array:
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var S: Array = []
	for J in jobs:
		var w := _make_walker((J["from"] as Vector3) + Vector3(0, 0.25, 0))
		var path: Array = (J.get("via", []) as Array).duplicate()
		path.append(J["to"])
		S.append({"w": w, "to": J["to"], "vy": 0.0, "path": path, "k": 0})
	for _s in 14:
		for st in S:
			_step(st["w"], st, (st["w"] as CharacterBody3D).global_position, dt)
	var n := 0
	while n < ticks:
		await physics_frame
		for _k in SUBSTEPS:
			for st in S:
				var path: Array = st["path"]
				var k := int(st["k"])
				var tgt: Vector3 = path[k]
				var wp: Vector3 = (st["w"] as CharacterBody3D).global_position
				if k < path.size() - 1 and Vector2(wp.x - tgt.x, wp.z - tgt.z).length() < 0.3:
					st["k"] = k + 1
					tgt = path[k + 1]
				_step(st["w"], st, tgt, dt)
			n += 1
	var out: Array = []
	for st in S:
		out.append((st["w"] as CharacterBody3D).global_position)
		(st["w"] as CharacterBody3D).queue_free()
	return out


func _v3(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


func _in_box(p: Vector3, b: Array, pad := 0.05) -> bool:
	return p.x >= float(b[0]) - pad and p.x <= float(b[3]) + pad and p.y >= float(b[1]) - 0.6 and p.y <= float(b[4]) + pad \
		and p.z >= float(b[2]) - pad and p.z <= float(b[5]) + pad


func _run() -> void:
	# ---- static checks ----
	for R in lots:
		var pm: Dictionary = R["meta"]
		var pid: String = R["pid"]
		var P: Dictionary = city.protos.get(pid, {})
		if P.is_empty():
			continue
		ok("%s fields native/culture/venue/source" % pid, bool(pm.get("native", false)) and str(pm.get("culture", "")) != ""
			and str(pm.get("venue", "")) != "" and str(pm.get("source", "")) != "")
		if str(pm.get("venue", "")) == "workshop":
			ok("%s workshop io" % pid, pm.get("io") is Dictionary and (pm["io"] as Dictionary).has("inputs") and (pm["io"] as Dictionary).has("outputs"))
		var Lm: Dictionary = pm.get("lighting", {})
		var ib: Array = Lm.get("interiorBox", [])
		var n_doors := 0
		for pd in (Lm.get("portals", []) as Array):
			if str((pd as Dictionary).get("kind", "")) == "door":
				n_doors += 1
		ok("%s lighting meta (interiorBox, fixtures, door portals)" % pid, ib.size() == 6 and (Lm.get("fixtures", []) as Array).size() > 0 and n_doors > 0,
			"ib %d fixtures %d doors %d" % [ib.size(), (Lm.get("fixtures", []) as Array).size(), n_doors])
		ok("%s grounded (min y 0)" % pid, _grounded(P), "min y %.4f" % _surface_min_y(P))
		var bad := _pbr_ok(P)
		ok("%s 100%% PBR library materials with textures" % pid, bad.is_empty(), str(bad))
		# roofs: 5 points in each enclosed room
		var open_pts: Array = []
		var n_pts := 0
		for r_v in (pm.get("rooms", []) as Array):
			var r: Dictionary = r_v
			if not bool(r.get("enclosed", true)):
				continue
			var b: Array = r["box"]
			var cx := (float(b[0]) + float(b[3])) * 0.5
			var cz := (float(b[2]) + float(b[5])) * 0.5
			var hx := (float(b[3]) - float(b[0])) * 0.3
			var hz := (float(b[5]) - float(b[2])) * 0.3
			for o in [Vector2(0, 0), Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(-hx, hz), Vector2(hx, hz)]:
				var fp := Vector3(cx + o.x, float(b[1]) + 1.2, cz + o.y)
				n_pts += 1
				if _roof_over(P, fp) == INF:
					open_pts.append("%s(%.1f,%.1f)" % [str(r["name"]), fp.x, fp.z])
		ok("%s roofs closed over every enclosed room" % pid, open_pts.is_empty(), "%d/%d open %s" % [open_pts.size(), n_pts, str(open_pts.slice(0, 6))])
	# no Label3D anywhere
	var labels := city_root.find_children("*", "Label3D", true, false)
	ok("no Label3D text under the laid buildings (%s)" % str(lots[0]["pack"]) if not lots.is_empty() else "no Label3D text", labels.is_empty(), "%d" % labels.size())

	# ---- negatives (static) ----
	if not lots.is_empty():
		var P0: Dictionary = city.protos.get(lots[0]["pid"], {})
		if not P0.is_empty():
			ok("NEGATIVE: a piece lifted 0.6 m fails grounding", not _grounded(P0, 0.6))
			var b0: Array = (lots[0]["meta"] as Dictionary)["lighting"]["bounds"]
			ok("NEGATIVE: open ground beside the piece has no roof", _roof_over(P0, Vector3(float(b0[3]) + 5.0, 1.0, float(b0[5]) + 5.0)) == INF)

	# ---- walk-ins (every door portal), wall probes, plus negatives ----
	var jobs: Array = []
	var info: Array = []
	for R in lots:
		var pm: Dictionary = R["meta"]
		var xf: Transform3D = R["xf"]
		var Lm: Dictionary = pm["lighting"]
		var k := 0
		for pd_v in (Lm.get("portals", []) as Array):
			var pd: Dictionary = pd_v
			if str(pd.get("kind", "")) != "door" or not pd.has("walkFrom"):
				continue
			jobs.append({"from": xf * _v3(pd["walkFrom"]), "to": xf * _v3(pd["walkTo"])})
			info.append({"kind": "door", "R": R, "pd": pd, "first": k == 0})
			k += 1
		for wp_v in (pm.get("wallProbes", []) as Array):
			var wp: Dictionary = wp_v
			jobs.append({"from": xf * _v3(wp["from"]), "to": xf * _v3(wp["to"])})
			info.append({"kind": "probe", "R": R, "wp": wp})
		for sr_v in (pm.get("stairs", []) as Array):
			var sr: Dictionary = sr_v
			var via: Array = []
			for v_v in (sr.get("via", []) as Array):
				via.append(xf * _v3(v_v))
			jobs.append({"from": xf * _v3(sr["from"]), "via": via, "to": xf * _v3(sr["to"])})
			info.append({"kind": "stairs", "R": R, "sr": sr, "xf_inv": xf.affine_inverse()})
	# negative 1: the first piece's first door blocked by a box in its opening
	var blocker: StaticBody3D = null
	if not lots.is_empty():
		var R0: Dictionary = lots[0]
		for pd_v in ((R0["meta"] as Dictionary)["lighting"]["portals"] as Array):
			var pd: Dictionary = pd_v
			if str(pd.get("kind", "")) != "door":
				continue
			var shift := Transform3D(Basis(), Vector3(0, 0, -SPACING * 40.0))   # a copy of the lot far away
			var xf0: Transform3D = shift * (R0["xf"] as Transform3D)
			# rebuild the copy's walk boxes and block the door
			var P0: Dictionary = city.protos[R0["pid"]]
			var soups: Array = _walk_soups(P0)
			var sb := StaticBody3D.new()
			for b: AABB in KratorKitWalkBoxes.voxel_boxes(soups, (R0["meta"] as Dictionary)["lighting"]["portals"]):
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = b.size
				cs.shape = bs
				cs.position = b.position + b.size * 0.5
				sb.add_child(cs)
			sb.transform = xf0
			_add(sb)
			blocker = StaticBody3D.new()
			var bcs := CollisionShape3D.new()
			var bb := BoxShape3D.new()
			bb.size = Vector3(float(pd["w"]) + 0.2, float(pd["h"]), 0.8)
			bcs.shape = bb
			blocker.add_child(bcs)
			var dp := _v3(pd["pos"])
			blocker.transform = xf0 * Transform3D(Basis(Vector3.UP, float(pd["yaw"])), dp + Vector3(0, float(pd["h"]) * 0.5, 0))
			_add(blocker)
			# the ground under the copy
			var g2 := StaticBody3D.new()
			var g2s := CollisionShape3D.new()
			var g2b := BoxShape3D.new()
			g2b.size = Vector3(200, 1, 200)
			g2s.shape = g2b
			g2.add_child(g2s)
			g2.position = xf0.origin + Vector3(0, -0.5, 0)
			_add(g2)
			jobs.append({"from": xf0 * _v3(pd["walkFrom"]), "to": xf0 * _v3(pd["walkTo"])})
			info.append({"kind": "neg_door", "pd": pd})
			# negative 2: a wall probe with no building there must go through
			if not ((R0["meta"] as Dictionary).get("wallProbes", []) as Array).is_empty():
				var wp: Dictionary = (R0["meta"] as Dictionary)["wallProbes"][0]
				var empty := Transform3D(Basis(), Vector3(-SPACING * 4.0, 0, -SPACING * 40.0))
				jobs.append({"from": empty * _v3(wp["from"]), "to": empty * _v3(wp["to"])})
				info.append({"kind": "neg_probe"})
				var g3 := StaticBody3D.new()
				var g3s := CollisionShape3D.new()
				var g3b := BoxShape3D.new()
				g3b.size = Vector3(200, 1, 200)
				g3s.shape = g3b
				g3.add_child(g3s)
				g3.position = empty.origin + Vector3(0, -0.5, 0)
				_add(g3)
			break
	for _w in 4:
		await physics_frame
	var ends: Array = await _walk(jobs)
	var per_piece := {}
	for i in ends.size():
		var I: Dictionary = info[i]
		var e: Vector3 = ends[i]
		var J: Dictionary = jobs[i]
		var to_v: Vector3 = J["to"]
		var dxz := Vector2(e.x - to_v.x, e.z - to_v.z).length()
		match str(I["kind"]):
			"door":
				var R: Dictionary = I["R"]
				var pd: Dictionary = I["pd"]
				var reached := dxz < 0.55 and absf(e.y - to_v.y) < 0.7
				var lk := " (locked, walked unlocked)" if locked_ids.has(str(pd.get("id", ""))) else ""
				ok("%s walk-in through %s%s" % [R["pid"], str(pd.get("id", "?")), lk], reached, "end %.2f m from target, dy %.2f" % [dxz, e.y - to_v.y])
				if bool(I["first"]):
					var loc: Vector3 = (R["xf"] as Transform3D).affine_inverse() * e
					ok("%s main door walk ends inside the interiorBox" % R["pid"], _in_box(loc, (R["meta"] as Dictionary)["lighting"]["interiorBox"]), str(loc))
			"probe":
				var R2: Dictionary = I["R"]
				var fr: Vector3 = J["from"]
				var dir := (to_v - fr)
				dir.y = 0.0
				var walked := Vector2(e.x - fr.x, e.z - fr.z).dot(Vector2(dir.x, dir.z).normalized())
				# the wall's centre is 2.2 m from the probe's start: a stopped walker ends ~0.36 m + half the wall short of it
				ok("%s wall stops the walker" % R2["pid"], walked < 2.05, "walked %.2f m" % walked)
			"stairs":
				var R3: Dictionary = I["R"]
				var sr: Dictionary = I["sr"]
				var up_ok := dxz < 0.55 and absf(e.y - to_v.y) < 0.7 and not bool(sr.get("noLanding", false))
				ok("%s upstairs walk %s" % [R3["pid"], str(sr.get("id", "?"))], up_ok,
					"end %.2f m from the landing, dy %.2f%s; ended at %s (piece frame)" % [dxz, e.y - to_v.y,
					" (no clear landing recorded)" if bool(sr.get("noLanding", false)) else "", str(I.get("xf_inv", Transform3D.IDENTITY) * e)])
			"neg_door":
				ok("NEGATIVE: a blocked door fails the walk-in", not (dxz < 0.55), "end %.2f m from target" % dxz)
			"neg_probe":
				ok("NEGATIVE: a wall probe with no building goes through", dxz < 0.55, "end %.2f m from target" % dxz)
	# negative 3: a door with a leaf, locked again, stays shut when every door is opened and stops its walk-in
	var rig: Dictionary = city_root.get_meta("door_rig", {})
	var by_id := _door_portals(rig)
	var ent0: Dictionary = {}
	for e_v in (rig.get("doors", []) as Array):
		var ent: Dictionary = e_v
		var RPe: Array = by_id.get(str(ent.get("id", "")), [])
		if RPe.size() == 2 and (RPe[1] as Dictionary).has("walkFrom") and not (ent.get("col_shapes", []) as Array).is_empty() \
				and not bool((RPe[1] as Dictionary).get("archway", false)):
			ent0 = ent
			break
	if ent0.is_empty():
		print("INFO  no door with a leaf in this pack: locked-door negative skipped")
	else:
		var RP: Array = by_id[str(ent0.get("id", ""))]
		var xf1: Transform3D = (RP[0] as Dictionary)["xf"]
		var pd1: Dictionary = RP[1]
		KratorKitDoors.set_locked(ent0, true)
		ent0["pass_open"] = false
		KratorKitDoors.set_all_open(rig, 0.0, true)
		KratorKitDoors.set_all_open(rig, 1.0, true)
		ok("NEGATIVE: a locked door stays shut when every door is opened", float(ent0.get("open", 1.0)) < 0.05,
			"%s open %.2f" % [str(ent0.get("id", "")), float(ent0.get("open", 1.0))])
		for _w in 4:
			await physics_frame
		var e3: Array = await _walk([{"from": xf1 * _v3(pd1["walkFrom"]), "to": xf1 * _v3(pd1["walkTo"])}])
		var t3: Vector3 = xf1 * _v3(pd1["walkTo"])
		var d3 := Vector2((e3[0] as Vector3).x - t3.x, (e3[0] as Vector3).z - t3.z).length()
		ok("NEGATIVE: a locked door stops its walk-in", d3 >= 0.55, "%s end %.2f m from target" % [str(ent0.get("id", "")), d3])
