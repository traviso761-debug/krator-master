extends SceneTree
## The gold stations (settlements/xanadu/GOLD-PROPS-SCOPE.md sections 2.2, 3.1, 4.1, 5.1, 6.1 and 7.1, 2026-12-07;
## godot/tools/build_xanadu_gold_stations.py): every station builds from its .glb with its pivots driven in the right modes,
## its colliders and sockets, no Label3D, its lowest point on its floor, steps without error; the placed ones (Strongwall's
## assay court, the South Watch Fort's placer pair, Gihon's Mint, Erehwon's goldbeaters and wire drawers, the gilder's
## scaffold at Qiblai's sanctum) stand on their floor (no corner floating) and clear of every other collider, and the
## scaffold's platform is level with the sanctum's roof. The Kold-Lod mine and mill stations are placed and tested by
## res://tests/koldlod_test.gd.
##   godot --headless --path godot -s res://tests/xanadu_gold_stations_test.gd

## sid: {pivot name: expected mode}
const STATIONS := {
	"xau_stamp_battery_rig": {"Pivot_CamShaft": "spin_x", "Pivot_Stamp_0": "cam_stamp", "Pivot_Stamp_3": "cam_stamp", "Pivot_Stamp_1": "cam_stamp", "Pivot_Stamp_4": "cam_stamp", "Pivot_Stamp_2": "cam_stamp", "Pivot_WaterWheel": "spin_z"},
	"xau_horse_whim_hoist": {"Pivot_WhimDrum": "spin_y", "Pivot_HeadSheave": "spin_x", "Pivot_Kibble": "hoist_y"},
	"xau_adit_ventilation_bellows": {"Pivot_BalanceBeam": "lever_osc_z", "Pivot_BellowsBoard_L": "lever_osc_x_tiny", "Pivot_BellowsBoard_R": "lever_osc_x_tiny"},
	"xau_rag_and_chain_pump": {"Pivot_CrankWheel": "spin_x", "Pivot_Chain": "hoist_y"},
	"xau_arrastra": {"Pivot_Sweep": "spin_y", "Pivot_HeadGate": "hoist_tiny_y"},
	"xau_rocker_cradle": {"Pivot_Rocker": "rock_z", "Pivot_Hopper": "rock_z"},
	"xau_long_tom": {"Pivot_HeadGate": "hoist_tiny_y", "Pivot_RiddleShaker": "slide_z"},
	"xau_crucible_tilting_furnace": {"Pivot_CrucibleCradle": "lever_osc_x", "Pivot_FireboxDoor": "door_osc_y"},
	"xau_parting_still": {"Pivot_HoodDamper": "lever_osc_x", "Pivot_FireboxDoor": "door_osc_y"},
	"xau_cementation_kiln": {"Pivot_KilnDoor": "lever_osc_x", "Pivot_FireboxDoor": "door_osc_y"},
	"xau_sultans_assay_balance_case": {"Pivot_BalanceBeam": "lever_osc_z", "Pivot_CaseDoor": "door_osc_y"},
	"xau_mint_rolling_mill": {"Pivot_Roller_Top": "spin_x", "Pivot_Roller_Bottom": "spin_x", "Pivot_CrankWheel": "spin_x"},
	"xau_mint_blank_cutter": {"Pivot_PressLever": "press_bar_y", "Pivot_Punch": "platen_drop_y"},
	"xau_mint_annealing_furnace": {"Pivot_Tray": "slide_z", "Pivot_FurnaceDoor": "door_osc_y"},
	"xau_mint_blanching_vats": {"Pivot_DipBasket_A": "hoist_y", "Pivot_DipBasket_B": "hoist_y"},
	"xau_goldbeaters_block": {"Pivot_Hammer": "lever_osc_x_tiny", "Pivot_Hammer_B": "lever_osc_x_tiny"},
	"xau_wire_draw_bench": {"Pivot_Windlass": "spin_x", "Pivot_DrawTongs": "slide_z"},
	"xau_gilders_roof_scaffold": {"Pivot_HoistPulley": "spin_x", "Pivot_Hoist": "hoist_y"},
}
const SOCKETS := {
	"xau_stamp_battery_rig": ["Socket_OreFeed", "Socket_PulpOut"], "xau_horse_whim_hoist": ["Socket_Draught"],
	"xau_arrastra": ["Socket_Draught"], "xau_crucible_tilting_furnace": ["Socket_EmberGlow"], "xau_parting_still": ["Socket_EmberGlow"],
	"xau_cementation_kiln": ["Socket_EmberGlow"], "xau_mint_annealing_furnace": ["Socket_EmberGlow"],
	"xau_gilders_roof_scaffold": ["Anchor_Platform"],
}
## where each is placed: scene -> {sid: footprint half-extents (local x, z) of its floor, round its origin}
const PLACED := {
	"erewhon": {"xau_goldbeaters_block": Vector2(0.80, 0.85), "xau_wire_draw_bench": Vector2(0.40, 1.30)},
	"qiblai": {"xau_gilders_roof_scaffold": Vector2(1.20, 0.80)},
	"gihon": {"xau_mint_rolling_mill": Vector2(0.60, 0.60), "xau_mint_blank_cutter": Vector2(0.35, 0.30),
		"xau_mint_annealing_furnace": Vector2(1.00, 0.50), "xau_mint_blanching_vats": Vector2(1.40, 0.70)},
	"strongwall": {"xau_parting_still": Vector2(1.20, 0.80), "xau_cementation_kiln": Vector2(1.30, 1.00),
		"xau_crucible_tilting_furnace": Vector2(1.30, 0.90), "xau_sultans_assay_balance_case": Vector2(0.50, 0.30)},
	"march-south": {"xau_rocker_cradle": Vector2(0.80, 1.30), "xau_long_tom": Vector2(0.45, 2.40)},
}
const SCENES := ["erewhon", "qiblai", "gihon", "strongwall", "march-south"]

var fails := 0
var phase := 0
var frame := 0
var scene: Node3D = null


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)
	else:
		print("ok   ", msg)


func _xf_to(top: Node3D, n: Node3D) -> Transform3D:
	## n's transform in top's frame, composed by hand (in _initialize the root is not in the tree yet: no global_transform)
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _initialize() -> void:
	for sid_v: Variant in STATIONS.keys():
		var sid := str(sid_v)
		var want: Dictionary = STATIONS[sid]
		_check(KratorHeroStationRig.STATION_SPECS.has(sid), "%s: in STATION_SPECS" % sid)
		var rig: Node3D = KratorHeroStationRig.make(sid)
		_check(rig != null, "%s: builds" % sid)
		if rig == null:
			continue
		root.add_child(rig)
		var n_piv := rig.find_children("Pivot_*", "Node3D", true, false).size()
		_check(n_piv == want.size(), "%s: %d pivots (want %d)" % [sid, n_piv, want.size()])
		var pivs: Array = rig.get("_pivots") as Array
		_check(pivs.size() == n_piv, "%s: rig drives %d of %d pivots" % [sid, pivs.size(), n_piv])
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var nm := str(pv["name"])
			_check(want.has(nm) and str(want[nm]) == str(pv["mode"]), "%s: %s drives as %s" % [sid, nm, str(pv["mode"])])
		for sk: String in SOCKETS.get(sid, []):
			_check(rig.find_child(sk, true, false) != null, "%s: has %s" % [sid, sk])
		_check(rig.find_child("Op_0", true, false) != null and rig.find_child("Anchor_Player", true, false) != null,
			"%s: has its operator and player anchors" % sid)
		var shapes := rig.find_children("*", "CollisionShape3D", true, false).size()
		_check(shapes >= 1, "%s: %d collision shapes" % [sid, shapes])
		var trimesh := 0
		for cs_n: Node in rig.find_children("*", "CollisionShape3D", true, false):
			if (cs_n as CollisionShape3D).shape is ConcavePolygonShape3D:
				trimesh += 1
		_check(trimesh == 0, "%s: volumetric colliders only (%d trimesh)" % [sid, trimesh])
		_check(rig.find_children("*", "Label3D", true, false).is_empty(), "%s: no Label3D" % sid)
		# grounded: the lowest vertex of the drawn piece (every vertex, not the loose AABB) sits on its floor
		var lo := 1e9
		var lo_name := ""
		for mi_n: Node in rig.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_n as MeshInstance3D
			if mi.mesh != null:
				var y := 1e9
				for si in range(mi.mesh.get_surface_count()):
					var verts: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
					for v: Vector3 in verts:
						y = minf(y, (_xf_to(rig, mi) * v).y)
				if y < lo:
					lo = y
					lo_name = str(rig.get_path_to(mi))
		_check(absf(lo) <= 0.01, "%s: grounded (lowest point %.3f m, %s)" % [sid, lo, lo_name])
		# a pivot moves when worked: off its rest pose at some step of the cycle (a stamp rests on its die half the turn)
		var moved_set := {}
		for i in range(60):
			rig.call("step_station", 0.05)
			if i == 30:
				rig.call("trigger_interaction")
			for pv_v: Variant in pivs:
				var pv: Dictionary = pv_v
				var n3 := pv["node"] as Node3D
				if n3.position.distance_to(pv["base_pos"] as Vector3) > 1e-4 or n3.rotation.distance_to(pv["base_rot"] as Vector3) > 1e-4:
					moved_set[str(pv["name"])] = true
		var moved := moved_set.size()
		_check(moved == pivs.size(), "%s: %d of %d pivots move when worked" % [sid, moved, pivs.size()])
		rig.free()
	# the five stamps drop out of phase: no two stamps trace the same lift over the cycle
	var bat: Node3D = KratorHeroStationRig.make("xau_stamp_battery_rig")
	root.add_child(bat)
	bat.call("trigger_interaction")
	var curves := {}
	for k in range(48):
		bat.call("step_station", 0.05)
		for pv_v: Variant in (bat.get("_pivots") as Array):
			var pv: Dictionary = pv_v
			if str(pv["mode"]) == "cam_stamp":
				if not curves.has(str(pv["name"])):
					curves[str(pv["name"])] = PackedFloat32Array()
				var c: PackedFloat32Array = curves[str(pv["name"])]
				c.append(((pv["node"] as Node3D).position - (pv["base_pos"] as Vector3)).y)
				curves[str(pv["name"])] = c   # a packed array is copied by value: store it back
	var same := 0
	var ks: Array = curves.keys()
	for a in range(ks.size()):
		for b in range(a + 1, ks.size()):
			var ca: PackedFloat32Array = curves[ks[a]]
			var cb: PackedFloat32Array = curves[ks[b]]
			var diff := 0.0
			for t in range(ca.size()):
				diff = maxf(diff, absf(ca[t] - cb[t]))
			if ca.size() < 48 or diff < 0.01:
				same += 1
	_check(ks.size() == 5 and same == 0, "xau_stamp_battery_rig: %d stamps, each on its own phase (%d pairs in step)" % [ks.size(), same])
	bat.free()
	for p: String in ["res://erewhon/er_works.gd", "res://qiblai/qb_city.gd", "res://gihon.gd", "res://xanadu_march_post.gd"]:
		_check(load(p) != null, "parses " + p)
	_load_scene(0)


func _load_scene(i: int) -> void:
	var key := str(SCENES[i])
	var path := {"erewhon": "res://erewhon.tscn", "qiblai": "res://qiblai.tscn", "gihon": "res://gihon.tscn"}.get(key, "res://xanadu_march_post.tscn") as String
	if scene != null and (i == 0 or path != "res://xanadu_march_post.tscn" or str(SCENES[i - 1]) not in ["strongwall", "march-south"]):
		scene.queue_free()
		scene = null
	if scene == null:
		scene = (load(path) as PackedScene).instantiate() as Node3D
		scene.set("enable_crowd", false)
		root.add_child(scene)
	phase = i
	frame = 0


func _floor_under(rig: Node3D, wp: Vector3) -> float:
	## the highest surface under wp (from 3 m above), skipping the station itself: a hall's floor, a kit's collider or the terrain
	var own: Array[RID] = []
	for b: Node in rig.find_children("*", "CollisionObject3D", true, false):
		own.append((b as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(wp + Vector3(0.0, 3.0, 0.0), wp + Vector3(0.0, -6.0, 0.0))
	q.exclude = own
	var hit: Dictionary = rig.get_world_3d().direct_space_state.intersect_ray(q)
	var ground: float = float(scene.call("height_at", wp.x, wp.z))
	if hit.is_empty():
		return ground
	return maxf(ground, (hit["position"] as Vector3).y)


func _check_placed(key: String) -> void:
	var want: Dictionary = PLACED[key]
	var found := {}
	for n: Node in scene.find_children("Station_*", "Node3D", true, false):
		var sid := str(n.get("station_id"))
		if want.has(sid):
			found[sid] = n
	for sid_v: Variant in want.keys():
		var sid := str(sid_v)
		_check(found.has(sid), "%s: %s placed" % [key, sid])
		if not found.has(sid):
			continue
		var rig := found[sid] as Node3D
		var xf := rig.global_transform
		var ext: Vector2 = want[sid]
		var lo := 1e9
		var hi := -1e9
		for i in range(5):
			for j in range(5):
				var lp := Vector3(lerpf(-ext.x, ext.x, float(i) / 4.0), 0.0, lerpf(-ext.y, ext.y, float(j) / 4.0))
				var wp := xf * lp
				var d: float = _floor_under(rig, wp) - wp.y
				lo = minf(lo, d)
				hi = maxf(hi, d)
		# lo < 0: the floor drops below the station there (a floating corner); hi: how deep the station is dug in uphill
		_check(lo >= -0.06 and hi <= 0.70, "%s: %s on its floor (floor-to-base %.2f .. %.2f m)" % [key, sid, lo, hi])
		# nothing else's collider inside the station's footprint, from knee height to 2 m
		var own: Array[RID] = []
		for b: Node in rig.find_children("*", "CollisionObject3D", true, false):
			own.append((b as CollisionObject3D).get_rid())
		var q := PhysicsShapeQueryParameters3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(ext.x * 2.0, 1.6, ext.y * 2.0)
		q.shape = bs
		q.transform = Transform3D(xf.basis, xf * Vector3(0.0, 1.2, 0.0))
		q.exclude = own
		q.collide_with_areas = false
		var hits: Array = rig.get_world_3d().direct_space_state.intersect_shape(q, 16)
		var names: Array = []
		for h_v: Variant in hits:
			var co: Object = (h_v as Dictionary).get("collider")
			names.append(str((co as Node).name) if co is Node else "?")
		_check(hits.is_empty(), "%s: %s clear of other colliders %s" % [key, sid, str(names)])
		if sid == "xau_gilders_roof_scaffold":
			var plat := (rig.find_child("Anchor_Platform", true, false) as Node3D).global_position.y
			var roof := float(rig.get_meta("roof_top_y", 1e9))
			_check(plat - roof <= 0.02 and plat - roof >= -0.30, "%s: the scaffold's platform level with the roof (platform - roof %.2f m)" % [key, plat - roof])


func _physics_process(_dt: float) -> bool:
	frame += 1
	var key := str(SCENES[phase])
	if key in ["strongwall", "march-south"]:
		if frame == 6:
			scene.call("load_post", key)
			return false
		if frame < 12:
			return false
	elif frame < 6:
		return false
	_check_placed(key)
	if phase + 1 < SCENES.size():
		_load_scene(phase + 1)
		return false
	print("XANADU_GOLD_STATIONS ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
	quit(1 if fails > 0 else 0)
	return true
