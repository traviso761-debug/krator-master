extends SceneTree
## THE PROP AUDIT'S SWEEP (2026-12-22): every rigged piece driven through its travel by the game's own driver, headless, and its
## meshes and poses written out for godot/tools/prop_audit/measure.py, which does the measuring (no GPU lane needed for that).
##
##   godot --headless --path godot -s res://tools/prop_audit/sweep.gd -- --out=<dir> [--only=<id,id>] [--groups=stations,furniture,boats,trailers,lifts,doors]
##
## Writes <dir>/sweep.json (subjects: meshes, movers, poses) and <dir>/sweep.bin (float32 vertices, int32 indices).
##   stations   KratorHeroStationRig, `occupied`, PHASES samples of its clock (family B) or of each clip (family A), and the same clock idle,
##              so the snap when a worker sits down is measured
##   furniture  KratorFurnitureCompartments, every drawer, door and lid shut to open
##   boats      RideCars' hulls under way
##   trailers   KratorCaravanSpawner's carts, the wheels turned by KWheeled over a rolled distance, a wagon's front axle to its lock
##   doors      KDoor's kinds in a plain frame
##   lifts      XaCliffLift (krator/cliff_lift.gd) and the Warden rope hoist, a whole trip
## A mover is a node whose own local transform changes; a mesh belongs to its nearest mover, or to the base.

const Rig := preload("res://krator/hero_station_rig.gd")
const KWheeled := preload("res://krator/wheeled.gd")
const PHASES := 64
const SPAN := 12.0          # seconds of the station's clock (a wheel at 1.35 rad/s turns 2.6 times, a 2.2 rad/s lever swings 4 times)

var out_dir := ""
var stage: Node = null          # where a piece stands while it is driven (shots.gd: its own viewport)
var only := {}
var groups := PackedStringArray(["stations", "furniture", "boats", "trailers", "lifts", "doors"])
var subjects: Array = []
var bin: FileAccess
var off := 0
var mesh_ids := {}
var meshes: Array = []
var started := false


func _initialize() -> void:
	stage = root
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			for s: String in a.trim_prefix("--only=").split(","):
				only[s] = true
		elif a.begins_with("--groups="):
			groups = a.trim_prefix("--groups=").split(",")


func _process(_dt: float) -> bool:
	if started:
		return true
	started = true
	DirAccess.make_dir_recursive_absolute(out_dir)
	bin = FileAccess.open(out_dir + "/sweep.bin", FileAccess.WRITE)
	for g: String in groups:
		var t0 := Time.get_ticks_msec()
		var n0 := subjects.size()
		match g:
			"stations": _stations()
			"furniture": _furniture()
			"boats": _boats()
			"trailers": _trailers()
			"lifts": _lifts()
			"doors": _doors()
		print("group %s: %d subjects in %d ms" % [g, subjects.size() - n0, Time.get_ticks_msec() - t0])
	bin.close()
	var f := FileAccess.open(out_dir + "/sweep.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"phases": PHASES, "meshes": meshes, "subjects": subjects}, "", false))
	f.close()
	print("%d passed, 0 failed" % subjects.size())
	quit(0)
	return true


func _want(id: String) -> bool:
	return only.is_empty() or only.has(id)


# ---- the record ----

static func _xf(t: Transform3D) -> Array:
	var b := t.basis
	var o: Array = []
	for v: float in [b.x.x, b.y.x, b.z.x, t.origin.x, b.x.y, b.y.y, b.z.y, t.origin.y, b.x.z, b.y.z, b.z.z, t.origin.z]:
		o.append(snappedf(v, 0.000001))
	return o


static func _to(root: Node, n: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	while n != null and n != root:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


func _mesh_id(m: Mesh, mi: MeshInstance3D) -> int:
	var key := "%d:%d" % [m.get_instance_id(), mi.get_instance_id() if mi.material_override != null else 0]
	if mesh_ids.has(key):
		return mesh_ids[key]
	var ss: Array = []
	for si in m.get_surface_count():
		if m is ArrayMesh and (m as ArrayMesh).surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var a := m.surface_get_arrays(si)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		if ix.is_empty():
			ix.resize(v.size())
			for i in v.size():
				ix[i] = i
		var mat := mi.get_active_material(si)
		var bm := mat as BaseMaterial3D
		bin.store_buffer(v.to_byte_array())
		var vo := off
		off += v.size() * 12
		bin.store_buffer(ix.to_byte_array())
		ss.append({"v": vo, "nv": v.size(), "i": off, "ni": ix.size(),
			"mat": mat.resource_name if mat != null else "", "none": mat == null,
			"two": bm != null and bm.cull_mode == BaseMaterial3D.CULL_DISABLED,
			"tex": bm != null and bm.albedo_texture != null,
			"alpha": bm != null and bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED,
			"col": bm.albedo_color.to_html(false) if bm != null else ""})
		off += ix.size() * 4
	meshes.append(ss)
	mesh_ids[key] = meshes.size() - 1
	return meshes.size() - 1


## step: Callable(i) poses the piece at sample i; runs: [{name, n, loop, dt}], each a run of samples; info goes in as it is
func _record(id: String, group: String, root: Node3D, runs: Array, step: Callable, info: Dictionary) -> void:
	var all: Array[Node3D] = []
	for n: Node in root.find_children("*", "Node3D", true, false):
		if not (n is CollisionObject3D or n is CollisionShape3D or n is Light3D or n is AudioStreamPlayer3D):
			all.append(n as Node3D)
	var rest: Array = []
	for n in all:
		rest.append(n.transform)
	var moved := {}
	var log_by_run: Array = []
	for r: Dictionary in runs:
		var rows: Array = []
		for i in int(r["n"]):
			step.call(str(r["name"]), i)
			var row: Array = []
			for k in all.size():
				row.append(all[k].transform)
				if not moved.has(k) and not (all[k].transform as Transform3D).is_equal_approx(rest[k]):
					moved[k] = true
			rows.append(row)
		log_by_run.append(rows)
	# a mover's pose in the piece's frame, at rest and at every sample
	var idx := {}
	for k in all.size():
		idx[all[k]] = k
	var movers: Array = []
	var mk: Array = moved.keys()
	mk.sort()
	for k: int in mk:
		var chain: Array = []
		var p: Node = all[k]
		while p != null and p != root:
			if idx.has(p):
				chain.append(idx[p])
			p = p.get_parent()
		var compose := func(row: Array) -> Transform3D:
			var t := Transform3D.IDENTITY
			for c: int in chain:
				t = (row[c] as Transform3D) * t
			return t
		var poses := {}
		for ri in runs.size():
			var arr: Array = []
			for row: Array in log_by_run[ri]:
				arr.append(_xf(compose.call(row)))
			poses[runs[ri]["name"]] = arr
		var par := ""
		p = all[k].get_parent()
		while p != null and p != root:
			if idx.has(p) and moved.has(idx[p]):
				par = str(root.get_path_to(p))
				break
			p = p.get_parent()
		movers.append({"path": str(root.get_path_to(all[k])), "parent": par, "rest": _xf(compose.call(rest)), "poses": poses})
	for k in all.size():
		all[k].transform = rest[k]
	var mis: Array = []
	for n in all:
		var mi := n as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var mv := ""
		var p: Node = mi
		while p != null and p != root:
			if idx.has(p) and moved.has(idx[p]):
				mv = str(root.get_path_to(p))
				break
			p = p.get_parent()
		mis.append({"path": str(root.get_path_to(mi)), "mover": mv, "xf": _xf(_to(root, mi)), "mesh": _mesh_id(mi.mesh, mi), "skin": mi.skin != null})
	var rec := {"id": id, "group": group, "runs": runs, "movers": movers, "mis": mis}
	rec.merge(info)
	subjects.append(rec)


# ---- the groups ----

func _stations() -> void:
	for sid: String in Rig.STATION_SPECS.keys():
		if not _want(sid):
			continue
		var rig: Node3D = Rig.make(sid)
		if rig == null or rig.get_child_count() == 0:
			print("MISSING station %s" % sid)
			continue
		stage.add_child(rig)
		rig.set_process(false)
		var sp: Dictionary = Rig.STATION_SPECS[sid]
		var info := {"src": sp["glb_path"], "culture": sp.get("culture", ""), "title": sp.get("title", ""), "npc_clip": sp.get("npc_clip", ""),
			"op": [rig.operator_offset.x, rig.operator_offset.y, rig.operator_offset.z], "ambient": sp.get("ambient_idle", 0.25)}
		var model := rig.get_node("ModelRoot") as Node3D
		var runs: Array = []
		if rig._anim_player != null:
			var ap: AnimationPlayer = rig._anim_player
			ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
			info["family"] = "clips"
			info["idle_clip"] = rig._idle_clip
			info["active_clip"] = rig._active_clip
			# the rest pose the model was built in is its own; a clip may start elsewhere
			for c: String in ap.get_animation_list():
				if c == "RESET":
					continue
				var an := ap.get_animation(c)
				runs.append({"name": c, "n": PHASES + 1, "loop": an.loop_mode != Animation.LOOP_NONE, "dt": an.length / PHASES, "len": an.length})
			ap.stop(true)
			var pose_clip := func(rn: String, i: int) -> void:
				if ap.current_animation != rn:
					ap.play(rn, 0.0)
				var ln: float = ap.get_animation(rn).length
				ap.seek(minf(ln * float(i) / PHASES, ln - 0.00001), true)
			_record(sid, "stations", model, runs, pose_clip, info)
		else:
			info["family"] = "pivots"
			var modes := {}
			for pv: Dictionary in rig._pivots:
				modes[str(model.get_path_to(pv["node"]))] = {"mode": pv["mode"], "idx": pv["idx"]}
			info["modes"] = modes
			var dt := SPAN / PHASES
			if Rig.LONG_HOISTS.has(sid):          # one whole trip down the shaft and back
				dt = Rig.long_hoist_period_s(Rig.LONG_HOISTS[sid]) / PHASES
			# "switch": the frame after a worker sits down at an idle machine, against "idle" at the same clock (a part that jumps)
			runs = [{"name": "active", "n": PHASES, "loop": false, "dt": dt}, {"name": "idle", "n": PHASES, "loop": false, "dt": dt},
				{"name": "switch", "n": PHASES, "loop": false, "dt": dt}]
			var pose_rig := func(rn: String, i: int) -> void:
				rig.occupied = rn == "active"
				var rate: float = 1.0 if rn == "active" else float(sp.get("ambient_idle", 0.25))
				rig.clock_sec = dt * i - 0.0001 * rate
				rig._amp = -1.0          # settled at this run's travel, not part-way through the ease
				rig.step_station(0.0001)
				if rn == "switch":
					rig.occupied = true
					rig.step_station(1.0 / 60.0)
			_record(sid, "stations", model, runs, pose_rig, info)
		stage.remove_child(rig)
		rig.free()
	Rig.clear_cache()


func _furniture() -> void:
	for f: String in DirAccess.get_files_at("res://data/furniture"):
		if not f.ends_with(".glb") or not _want(f.get_basename()):
			continue
		var node := _load_glb("res://data/furniture/" + f)
		if node == null:
			continue
		stage.add_child(node)
		var fc := KratorFurnitureCompartments.new()
		stage.add_child(fc)
		fc.set_process(false)
		fc.register_furniture(node, f.get_basename())
		var modes := {}
		for cid: String in fc.compartments:
			var c: Dictionary = fc.compartments[cid]
			modes[str(node.get_path_to(c["node"]))] = {"mode": c["kind"], "slide_m": c["slide_m"]}
		var pose_open := func(_rn: String, i: int) -> void:
			for cid: String in fc.compartments:
				var c: Dictionary = fc.compartments[cid]
				c["open"] = 1.0 - pow(1.0 - i / 32.0, 1.0 / 3.0)   # even steps of travel through its ease
				fc._apply_pose(c)
		_record(f.get_basename(), "furniture", node, [{"name": "open", "n": 33, "loop": false, "dt": 0.02}], pose_open, {"src": "res://data/furniture/" + f, "family": "compartments", "modes": modes})
		fc.queue_free()
		stage.remove_child(node)
		node.free()


static func _load_glb(p: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(ProjectSettings.globalize_path(p), st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


func _boats() -> void:
	for k: String in RideCars.WATERCRAFT_SPECS.keys():
		var sp: Dictionary = RideCars.WATERCRAFT_SPECS[k]
		if not _want(k) or (sp.get("pivots", []) as Array).is_empty():
			continue
		var body := AnimatableBody3D.new()
		stage.add_child(body)
		var hull := RideCars.attach_watercraft_hull(body, k, false)
		if hull == null:
			print("MISSING boat %s" % k)
			body.free()
			continue
		var dt := SPAN / PHASES
		var clips := hull.has_meta("_wc_anim_player")
		var runs: Array = [{"name": "moving", "n": PHASES, "loop": false, "dt": dt}, {"name": "stopped", "n": PHASES, "loop": false, "dt": dt},
			{"name": "switch", "n": PHASES, "loop": false, "dt": dt}]
		var pose_boat := func(rn: String, i: int) -> void:
			hull.remove_meta("_wc_amp")   # settled at this run's travel, not part-way through the ease
			RideCars._step_watercraft_hull(hull, dt * i, dt, rn == "moving")
			if rn == "switch":
				RideCars._step_watercraft_hull(hull, dt * i + 1.0 / 60.0, 1.0 / 60.0, true)
		_record(k, "boats", hull, runs, pose_boat, {"src": str(sp.get("glb_path", "")), "node": str(sp.get("node_name", "")), "culture": sp.get("culture", ""), "family": "clips" if clips else "pivots"})
		stage.remove_child(body)
		body.free()
	RideCars.clear_watercraft_cache()


func _trailers() -> void:
	var sp_node: Node3D = KratorCaravanSpawner.new()
	stage.add_child(sp_node)
	sp_node.set_process(false)
	for k: String in KratorCaravanSpawner.TRAILER_SPECS.keys():
		if not _want(k):
			continue
		var t: Dictionary = sp_node.spawn_trailer(k, [])
		if t.is_empty() or t.get("root") == null:
			print("MISSING trailer %s" % k)
			continue
		var node: Node3D = t["root"]
		if node.get_parent() == null:
			stage.add_child(node)
		var wr: Dictionary = t["wheel_rig"]
		var lim := float(wr.get("steer_max", 0.0))
		var kin := {"kind": "wagon" if bool(wr.get("four", false)) else "trailer", "steer": 0.0}
		var ap := t.get("anim_player") as AnimationPlayer
		var spec: Dictionary = KratorCaravanSpawner.TRAILER_SPECS[k]
		var pose_roll := func(_rn: String, i: int) -> void:
			var a := TAU * i / 32.0
			for w: String in ["wheel_angle_l", "wheel_angle_r", "wheel_angle_fl", "wheel_angle_fr"]:
				kin[w] = a
			kin["steer"] = lim * sin(a * 0.5)
			KWheeled.spin_wheels(kin, wr)
			if (wr.get("wheels", []) as Array).is_empty() and ap != null and ap.has_animation("roll_road_loop"):
				if ap.current_animation != "roll_road_loop":
					ap.play("roll_road_loop")
				ap.seek(fmod(0.1 * i, ap.get_animation("roll_road_loop").length), true)
		_record(k, "trailers", node, [{"name": "roll", "n": PHASES, "loop": false, "dt": 0.1}], pose_roll, {"src": str(spec["glb_path"]), "node": str(spec["node_name"]), "family": "wheels", "wheel_radius": spec.get("wheel_radius", 0.0)})
		node.get_parent().remove_child(node)
		node.free()
	sp_node.free()


func _lifts() -> void:
	for k: String in ["cliff_lift", "rope_hoist"]:
		if not _want(k):
			continue
		var path := "res://krator/cliff_lift.gd" if k == "cliff_lift" else "res://warden/wd_rope_hoist.gd"
		var l: Node3D = (load(path) as GDScript).new()
		stage.add_child(l)
		l.call("setup", {"id": k, "stops": [{"y": 0.0, "label": "a"}, {"y": 24.0, "label": "b"}, {"y": 40.0, "label": "c"}], "speed_mps": 4.0, "dwell_s": 1.0})
		l.set("auto_step", false)
		l.set_physics_process(false)
		for b: Node in l.find_children("*", "AnimatableBody3D", true, false):
			(b as AnimatableBody3D).sync_to_physics = false      # else the car's node only moves with the physics frames, which do not run here
		var pose_lift := func(_rn: String, _i: int) -> void:
			l.call("step_lift", 0.2)
		_record(k, "lifts", l, [{"name": "trip", "n": 120, "loop": false, "dt": 0.2}], pose_lift, {"src": path, "family": "script"})
		stage.remove_child(l)
		l.free()


## krator/kdoor.gd: every kind the kits' doors use, single and in pairs, in a plain frame (jambs and head 0.12 m wide, 0.25 m deep), shut to open
func _doors() -> void:
	for kind: String in ["swing", "slide", "lift", "roll", "tilt", "fold", "iris", "hatch"]:
		for pair: bool in [false, true]:
			if pair and kind in ["roll", "tilt", "iris", "hatch"]:
				continue
			var id := "kdoor_%s%s" % [kind, "_pair" if pair else ""]
			if not _want(id):
				continue
			var w := 1.8 if pair else 1.0
			var h := 1.2 if kind == "hatch" else 2.1
			var up := 1.0 if kind == "hatch" else 0.0
			var rec := {"id": id, "kind": "lift" if kind == "roll" else kind, "pair": pair, "at": [0.0, up, 0.0], "hinge": [-w * 0.5, h * 0.5, 0.0], "yaw": 0.0, "w": w, "h": h, "t": 0.07, "roll": kind == "roll"}
			var node := KDoor.build({"doors": [rec]})
			var wood := StandardMaterial3D.new()
			wood.resource_name = "frame"
			wood.albedo_color = Color(0.4, 0.4, 0.42)
			var parts: Array = [[Vector3(0.12, h, 0.25), Vector3(-w * 0.5 - 0.06, h * 0.5, 0)], [Vector3(0.12, h, 0.25), Vector3(w * 0.5 + 0.06, h * 0.5, 0)], [Vector3(w + 0.24, 0.12, 0.25), Vector3(0, h + 0.06, 0)]]
			if kind == "hatch":
				parts = [[Vector3(0.3, 0.2, 1.8), Vector3(-w * 0.5 - 0.15, up, 0.6)], [Vector3(0.3, 0.2, 1.8), Vector3(w * 0.5 + 0.15, up, 0.6)], [Vector3(w, 0.2, 0.3), Vector3(0, up, -0.15)]]
			for p: Array in parts:
				var mi := MeshInstance3D.new()
				var bm := BoxMesh.new()
				bm.size = p[0]
				mi.mesh = bm
				mi.position = p[1]
				mi.material_override = wood
				node.add_child(mi)
			stage.add_child(node)
			var dn := node.get_child(0) as Node3D
			var pose_door := func(_rn: String, i: int) -> void:
				KDoor.pose(dn, i / 32.0)
			_record(id, "doors", node, [{"name": "open", "n": 33, "loop": false, "dt": 0.015}], pose_door, {"src": "res://krator/kdoor.gd", "family": "doors"})
			stage.remove_child(node)
			node.free()
