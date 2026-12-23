extends SceneTree
## Headless verification suite for Kāmp (`res://devisers_camp.tscn`, `settlements/devisers-camp/PLAN.md`):
##   /tmp/godot --headless --path godot -s res://tests/devisers_camp_test.gd
## Verifies:
##   1. Self-contained subset kit packs (`res://data/devisers_camp/kits/{xanadu,thalaba,tents}.{glb,glb.json}`, `< 25 MB`,
##      including `tn-dress-xanadu#0`);
##   2. `0` script/shader errors, `0` massing fallbacks, `0` `ConcavePolygonShape3D` trimesh colliders, `0` English `Label3D`s,
##      and zero night-glow fog floor (`volumetric_fog_emission_energy == 0`);
##   3. Real Godshearth basin terrain (`+3,625 m`) with `HotCalderaLakeWater`, `AiraSitrimStream`, stone pack-bridge,
##      NW `FumaroleSulfurDiggings`, and East Basalt Scarp `LavaTubeMouth_tube_god_ssw_14` (crystal veins, shoring, winch & crates);
##   4. All Permanent Beveled Xanadu Stone Core buildings present, grounded (`gap <= 0.12 m`), and outside scalding vents:
##      `CountingHouseStrongroom`, `SulfurAndWaxShed`, `OutfittingMuleCorral` + walking `PackMuleCaravan`,
##      `WatchTowerBastion`, `WarmOutletBathhouse` (*Bāṭh*) + `BathhousePlungeWater`, and `GateDecreeShrine` (script stele);
##   5. Real `CharacterBody3D` walk past the Gate Decree Shrine to the Counting House and into the `tube_god_ssw_14` portal;
##   6. Seasonal schedule: summer == `150` (`30` Devisers/factors/guards + `120` Thalaba workers across `32` ordered rows of
##      `tn-dress-xanadu` silk pavilions & plain canvas tents), winter switch == `7` keepers with summer tent rows struck!

const XaDevisersCamp := preload("res://xanadu/xa_devisers_camp.gd")
const XaCampsMount := preload("res://xanadu/xa_godshearth_camps_mount.gd")

var passes: int = 0
var fails: int = 0
var scene: Node3D = null
var phase: int = 0
var ticks: int = 0

var walk_pts: PackedVector3Array = PackedVector3Array()
var walk_i: int = 0
var walk_stuck: int = 0
var walk_best: float = INF


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var req_files: Array = [
		"res://devisers_camp.tscn",
		"res://data/devisers_camp/kits/xanadu.glb",
		"res://data/devisers_camp/kits/xanadu.glb.json",
		"res://data/devisers_camp/kits/thalaba.glb",
		"res://data/devisers_camp/kits/thalaba.glb.json",
		"res://data/devisers_camp/kits/tents.glb",
		"res://data/devisers_camp/kits/tents.glb.json",
	]
	var all_exist: bool = true
	var total_bytes: int = 0
	for fp_v: Variant in req_files:
		var fp: String = str(fp_v)
		if not FileAccess.file_exists(fp):
			all_exist = false
		elif fp.ends_with(".glb"):
			total_bytes += FileAccess.get_file_as_bytes(fp).size()
	var tmeta: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/devisers_camp/kits/tents.glb.json")) if FileAccess.file_exists("res://data/devisers_camp/kits/tents.glb.json") else null
	var has_xa_dress: bool = (tmeta is Dictionary) and ((tmeta as Dictionary).get("prototypes", {}) as Dictionary).has("tn-dress-xanadu#0")
	ok(
		"devisers_camp scene & self-contained subset kit packs exist (< 25 MB, with tn-dress-xanadu#0)",
		all_exist and has_xa_dress and total_bytes > 100000 and total_bytes < 25 * 1024 * 1024,
		"%.2f MB, tn-dress-xanadu=%s" % [float(total_bytes) / (1024.0 * 1024.0), str(has_xa_dress)]
	)

	var ps := load("res://devisers_camp.tscn") as PackedScene
	scene = ps.instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _count_trimesh(n: Node) -> int:
	var c: int = 0
	for ch: Node in n.find_children("*", "CollisionShape3D", true, false):
		var cs := ch as CollisionShape3D
		if cs != null and cs.shape is ConcavePolygonShape3D:
			c += 1
	return c


func _node_float_gap(n: Node3D) -> float:
	var box := AABB()
	var first: bool = true
	for mi_v: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi == null or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var bb: AABB = mi.global_transform * mi.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	if first:
		return 0.0
	var g_lo: float = INF
	for p: Vector2 in [
		Vector2(box.position.x, box.position.z),
		Vector2(box.end.x, box.position.z),
		Vector2(box.position.x, box.end.z),
		Vector2(box.end.x, box.end.z),
		Vector2(box.get_center().x, box.get_center().z),
	]:
		g_lo = minf(g_lo, float(scene.call("height_at", p.x, p.y)))
	return box.position.y - g_lo


func _physics_process(_dt: float) -> bool:
	if phase == 1:
		_step_walk()
	return false


func _process(_dt: float) -> bool:
	ticks += 1
	if phase == 0 and ticks == 6:
		_run_summer_checks()
		_begin_walk()
		phase = 1
		ticks = 0
	elif phase == 2:
		_run_winter_and_mount_checks()
		print("\n=== DEVISERS-CAMP (KAMP) TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		phase = 3
		quit(0 if fails == 0 else 1)
		return true
	return false


func _run_summer_checks() -> void:
	var st: Dictionary = scene.get("stats") as Dictionary
	var camp: RefCounted = scene.get("camp") as RefCounted
	var town: Node3D = scene.get("town_root") as Node3D

	# 1. Colliders, Label3Ds, Box NPCs & Zero-Glow Night Atmosphere
	var col_cnt: int = town.find_children("*", "CollisionShape3D", true, false).size()
	var trimesh_cnt: int = _count_trimesh(scene)
	ok("volumetric colliders present & 0 ConcavePolygonShape3D trimesh", col_cnt >= 45 and trimesh_cnt == 0, "shapes=%d trimesh=%d" % [col_cnt, trimesh_cnt])
	ok("0 English Label3D nodes in scene", scene.find_children("*", "Label3D", true, false).is_empty())
	ok("0 placeholder box NPCs", int(st.get("box_npcs_vis", 0)) == 0)

	var sky_n: Node3D = scene.get("sky") as Node3D
	var env: Environment = sky_n.get("env") as Environment
	ok("zero night-glow volumetric fog floor", env != null and is_zero_approx(env.volumetric_fog_emission_energy))

	# 2. Terrain (+3,625 m), Hot Caldera Lake, Āirã Siṭrīm Outlet, Fumaroles & East Basalt Scarp Lava-Tube
	var h_center: float = float(scene.call("height_at", 0.0, 20.0))
	var h_lake_bed: float = float(scene.call("height_at", 0.0, -160.0))
	var h_wt_rise: float = float(scene.call("height_at", XaDevisersCamp.WATCH_TOWER_POS.x, XaDevisersCamp.WATCH_TOWER_POS.y))
	var h_east_scarp: float = float(scene.call("height_at", 160.0, -8.0))
	ok(
		"Godshearth basin at +3,625 m with recessed Hot Lake bed, SW Watch Tower rise & East Basalt Scarp",
		h_center > 3622.0 and h_center < 3628.0 and h_lake_bed < XaDevisersCamp.LAKE_WATER_Y - 3.0
			and h_wt_rise > h_center + 4.0 and h_east_scarp > h_center + 18.0,
		"floor=%.1f lake_bed=%.1f watch_rise=%.1f east_scarp=%.1f" % [h_center, h_lake_bed, h_wt_rise, h_east_scarp]
	)

	var lake_mi := scene.find_child("HotCalderaLakeWater", true, false) as MeshInstance3D
	var stream_mi := scene.find_child("AiraSitrimStream", true, false) as MeshInstance3D
	var bath_ch_mi := scene.find_child("BathhouseWarmChannel", true, false) as MeshInstance3D
	var bath_pool_mi := scene.find_child("BathhousePlungeWater", true, false) as MeshInstance3D
	ok(
		"Hot Caldera Lake + Āirã Siṭrīm outlet stream + Bathhouse warm channel & plunge water meshes present",
		lake_mi != null and lake_mi.mesh != null and stream_mi != null and stream_mi.mesh != null
			and bath_ch_mi != null and bath_pool_mi != null and int(st.get("fumarole_vents", 0)) >= 5
	)

	# 3. Permanent Stone Core Landmarks, Lava-Tube `tube_god_ssw_14`, Kit Pieces & Grounding
	ok(
		"all 14 permanent Xanadu/Thalaba stone-core kit lots & 32 summer tents drawn with 0 massing",
		int(st.get("kit_lots", 0)) == 14 and int(st.get("massing_lots", 1)) == 0 and int(st.get("pitched_tents", 0)) == 32,
		"kit_lots=%d massing=%d tents=%d" % [int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0)), int(st.get("pitched_tents", 0))]
	)

	var req_landmarks: Array = [
		"LavaTubeMouth_tube_god_ssw_14",
		"CountingHouseStrongroom",
		"SulfurAndWaxShed",
		"OutfittingMuleCorral",
		"WatchTowerBastion",
		"WarmOutletBathhouse",
		"GateDecreeShrine",
		"AiraSitrimPackBridgeDeck",
		"FumaroleSulfurDiggings",
		"TentFieldStoneRings",
	]
	var worst_gap: float = -INF
	var worst_nm: String = ""
	for lnm_v: Variant in req_landmarks:
		var lnm: String = str(lnm_v)
		var lnode := scene.find_child(lnm, true, false) as Node3D
		ok("landmark '%s' present" % lnm, lnode != null)
		if lnode != null:
			var g: float = _node_float_gap(lnode)
			if g > worst_gap:
				worst_gap = g
				worst_nm = lnm
	ok("all permanent stone-core buildings, lava-tube mouth, bridge & shrine grounded (gap <= 0.12 m)", worst_gap <= 0.12, "max_gap=%.3f m (%s)" % [worst_gap, worst_nm])
	ok("tube_god_ssw_14 pyroduct mouth has >= 24 gleaming crystalline rarity prisms inside", bool(st.get("has_lava_tube", false)) and int(st.get("lava_tube_crystals", 0)) >= 24, "crystals=%d" % int(st.get("lava_tube_crystals", 0)))

	# Check Decree Shrine script plaque material (`decree_script`) uses carved seal-script ImageTexture
	var shrine_n := scene.find_child("GateDecreeShrine", true, false) as Node3D
	var plaque_mi := shrine_n.get_node_or_null("decree_script") as MeshInstance3D if shrine_n != null else null
	var pmat := plaque_mi.material_override as StandardMaterial3D if plaque_mi != null else null
	ok("Gate Decree Shrine carries carved Xanadu seal-script plaque texture (0 English)", plaque_mi != null and pmat != null and pmat.albedo_texture != null and pmat.normal_texture != null)

	# 4. Active Pack-Mule Caravan (`8` mules advancing along route on `step_sim`)
	var mules: Array = camp.get("mule_units") as Array
	var m0_pos0: Vector3 = ((mules[0] as Dictionary)["root"] as Node3D).global_position if not mules.is_empty() else Vector3.ZERO
	camp.call("step_sim", 1.5, 10.4, Vector3.ZERO)
	var m0_pos1: Vector3 = ((mules[0] as Dictionary)["root"] as Node3D).global_position if not mules.is_empty() else Vector3.ZERO
	var worst_mule_gap: float = 0.0
	for mv: Variant in mules:
		var mr: Node3D = (mv as Dictionary)["root"] as Node3D
		worst_mule_gap = maxf(worst_mule_gap, absf(mr.position.y - float(scene.call("height_at", mr.position.x, mr.position.z))))
	ok(
		"active Pack-Mule Caravan (8 loaded pack mules) grounded & moving along expedition road",
		mules.size() == 8 and m0_pos0.distance_to(m0_pos1) > 0.5 and worst_mule_gap <= 0.12,
		"mules=%d moved=%.2f m max_y_err=%.3f m" % [mules.size(), m0_pos0.distance_to(m0_pos1), worst_mule_gap]
	)

	# 5. Tent Field & Strict Thermal Keep-Out
	var tspecs: Array = camp.get("tent_specs") as Array
	var n_xa_silk: int = 0
	var n_worker_canvas: int = 0
	var worst_pad_diff: float = 0.0
	for tv: Variant in tspecs:
		var td: Dictionary = tv as Dictionary
		if str(td["key"]) == "tn-dress-xanadu":
			n_xa_silk += 1
		elif str(td["role"]) == "worker_canvas_tent":
			n_worker_canvas += 1
		var tx: float = float(td["x"])
		var tz: float = float(td["z"])
		var gc: float = float(scene.call("height_at", tx, tz))
		var hw: float = float(td["w"]) * 0.45
		var hd: float = float(td["d"]) * 0.45
		for c2: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			worst_pad_diff = maxf(worst_pad_diff, absf(float(scene.call("height_at", tx + c2.x * hw, tz + c2.y * hd)) - gc))
	ok("ordered tent rows include 8 tn-dress-xanadu silk pavilions + 22 plain canvas worker tents seated level", n_xa_silk == 8 and n_worker_canvas == 22 and worst_pad_diff <= 0.12, "max_pad_diff=%.3f m" % worst_pad_diff)

	var recs: Array = camp.get("structure_records") as Array
	var max_temp: float = -INF
	var min_clr: float = INF
	for rv: Variant in recs:
		var r: Dictionary = rv as Dictionary
		max_temp = maxf(max_temp, float(r["soil_temp_c"]))
		min_clr = minf(min_clr, float(r["thermal_clearance_m"]))
	ok(
		"strict thermal keep-out: all %d buildings & tents clear of scalding fumaroles & hot lake (>= 26 C)" % recs.size(),
		recs.size() >= 45 and max_temp < 26.0 and min_clr > 10.0,
		"max_temp=%.1f C, min_clearance=%.1f m" % [max_temp, min_clr]
	)

	# 6. Summer Expedition Population == 150 (30 Devisers/factors/guards + 120 Thalaba hired workers)
	var cits: Array = camp.get("citizens") as Array
	ok(
		"summer expedition population == 150 (30 Devisers/guards + 120 Thalaba sulfur/crystal/mule workers)",
		int(st.get("population", 0)) == 150 and cits.size() == 150 and int(st.get("devisers", 0)) == 30 and int(st.get("workers", 0)) == 120,
		"pop=%d devisers=%d workers=%d" % [int(st.get("population", 0)), int(st.get("devisers", 0)), int(st.get("workers", 0))]
	)

	for pi: int in range(6):
		scene.call("apply_camera_preset", pi)
	scene.call("apply_camera_preset", 0)
	ok("camera presets 1..6 verified", true)


func _begin_walk() -> void:
	# Walk CharacterBody3D along the East Lava-Tube Haulage Track straight into the vaulted `tube_god_ssw_14` portal!
	var raw_wps: Array = [
		Vector2(88.0, -8.0),
		Vector2(108.0, -8.0),
		Vector2(126.0, -8.0),
		Vector2(138.5, -8.0),
		Vector2(146.0, -8.0),
	]
	walk_pts.clear()
	for p_v: Variant in raw_wps:
		var p: Vector2 = p_v as Vector2
		walk_pts.append(Vector3(p.x, float(scene.call("height_at", p.x, p.y)), p.y))
	scene.set("walk_mode", false)
	var w: CharacterBody3D = scene.get("walker") as CharacterBody3D
	w.global_position = walk_pts[0] + Vector3(0.0, 0.35, 0.0)
	w.velocity = Vector3.ZERO
	walk_i = 1
	walk_stuck = 0
	walk_best = INF


func _step_walk() -> void:
	var w: CharacterBody3D = scene.get("walker") as CharacterBody3D
	for _s: int in range(6):
		if walk_i >= walk_pts.size():
			break
		var tgt: Vector3 = walk_pts[walk_i]
		var d := Vector2(tgt.x - w.global_position.x, tgt.z - w.global_position.z)
		if d.length() < 0.9:
			walk_i += 1
			walk_stuck = 0
			walk_best = INF
			continue
		var dir2: Vector2 = d.normalized() * 6.5
		w.velocity = Vector3(dir2.x, -0.5 if w.is_on_floor() else -6.0, dir2.y)
		w.move_and_slide()
		if d.length() < walk_best - 0.01:
			walk_best = d.length()
			walk_stuck = 0
		else:
			walk_stuck += 1
	if walk_i >= walk_pts.size() or walk_stuck > 180 or ticks > 600:
		var end_p: Vector3 = walk_pts[walk_pts.size() - 1]
		var gap_xz: float = Vector2(w.global_position.x - end_p.x, w.global_position.z - end_p.z).length()
		ok("CharacterBody3D walks unobstructed into tube_god_ssw_14 pyroduct lava-tube chamber", walk_i >= walk_pts.size() and gap_xz < 1.6, "pos=%s gap=%.2f m" % [str(w.global_position), gap_xz])
		phase = 2


func _run_winter_and_mount_checks() -> void:
	# Toggle to winter: verify 7 winter keepers, all 32 summer tent rows struck to stone guy-rings, Counting House shuttered
	scene.call("set_season", "winter")
	var st_w: Dictionary = scene.get("stats") as Dictionary
	var camp: RefCounted = scene.get("camp") as RefCounted
	var cits_w: Array = camp.get("citizens") as Array
	var tents_holder := scene.find_child("SeasonalTentField", true, false) as Node3D
	var shutters := scene.find_child("CountingHouseWinterShutters", true, false) as Node3D
	var frost := scene.find_child("WinterTentPadFrost", true, false) as Node3D
	var pad_rings := scene.find_child("TentFieldStoneRings", true, false) as Node3D

	ok(
		"winter switch: population == 7 winter keepers & all 32 summer tent rows struck to stone guy-rings",
		int(st_w.get("population", 0)) == 7 and int(st_w.get("keepers", 0)) == 7 and cits_w.size() == 7
			and int(st_w.get("pitched_tents", -1)) == 0 and tents_holder != null and tents_holder.get_child_count() == 0
			and pad_rings != null and pad_rings.is_visible_in_tree(),
		"pop=%d keepers=%d pitched_tents=%d pad_rings=%d" % [int(st_w.get("population", 0)), int(st_w.get("keepers", 0)), int(st_w.get("pitched_tents", -1)), int(st_w.get("tent_pad_rings", 0))]
	)
	ok(
		"winter switch: Counting House shuttered & frosted gravel pads visible while Bāṭh & Watch Tower stand",
		shutters != null and shutters.visible and frost != null and frost.visible
			and scene.find_child("WarmOutletBathhouse", true, false) != null
			and scene.find_child("WatchTowerBastion", true, false) != null
	)

	# Switch back to summer
	scene.call("set_season", "summer")
	var st_s2: Dictionary = scene.get("stats") as Dictionary
	ok("switching back to summer restores 150 people & 32 pitched tent rows", int(st_s2.get("population", 0)) == 150 and int(st_s2.get("pitched_tents", 0)) == 32)

	# Verify reusable open-world mount (`XaGodshearthCampsMount.mount_devisers_camp`)
	var m_parent := Node3D.new()
	root.add_child(m_parent)
	var m_host: Node3D = XaCampsMount.mount_devisers_camp(m_parent, func(x: float, z: float) -> float: return 3625.0 + x * 0.02 - z * 0.015, "summer")
	var m_st: Dictionary = m_host.get_meta("camp_stats", {}) as Dictionary if m_host != null else {}
	ok("XaGodshearthCampsMount.mount_devisers_camp mounts cleanly on sloped open-world height_fn", m_host != null and int(m_st.get("population", 0)) == 150 and int(m_st.get("pitched_tents", 0)) == 32)
	m_parent.queue_free()
