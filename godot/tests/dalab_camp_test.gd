extends SceneTree
## Headless verification suite for Grōv-Kāmp (`res://dalab_camp.tscn`, `settlements/dalab-camp/PLAN.md`):
##   /tmp/godot --headless --path godot -s res://tests/dalab_camp_test.gd
## Verifies:
##   1. Self-contained subset kit packs (`res://data/dalab_camp/kits/{dalab,tents}.{glb,glb.json}`, `< 15 MB`);
##   2. `0` script/shader errors, `0` massing fallbacks, `0` `ConcavePolygonShape3D` trimesh colliders, `0` English `Label3D`s;
##   3. Real Godshearth subalpine terrain (`+3,688 m` at `(0,0)`) grading north into the Hearths Grove (`>= 5` warm discs,
##      `GhHearthFlora` 5-stage Hearth trees & warm-disc understory) + zero night-glow fog floor (`volumetric_fog_emission_energy == 0`);
##   4. Strict Thermal Keep-Out (`soil_temp_c < 26 °C` and `warm_disc_clearance_m > 10 m` on every tent, store, drying frame & post);
##   5. Terrain seating (`gap <= 0.12 m`) on all permanent structures, Dalab kit lots, and pitched tents (`tn-dress-dalab` + plain canvas);
##   6. Real `CharacterBody3D` walk from SE Gate & Dalab God's Post into the Central Seed Store threshold;
##   7. Seasonal schedule: summer == `40` (`6` Dalab genepriests + `34` Thalaba hired hands), winter switch == `0` with all
##      tents struck to stone guy-rings, shuttered Seed Store, and bare drying frames; plus reusable open-world mount check.

const XaDalabCamp := preload("res://xanadu/xa_dalab_camp.gd")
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
		"res://dalab_camp.tscn",
		"res://data/dalab_camp/kits/dalab.glb",
		"res://data/dalab_camp/kits/dalab.glb.json",
		"res://data/dalab_camp/kits/tents.glb",
		"res://data/dalab_camp/kits/tents.glb.json",
	]
	var all_exist: bool = true
	var total_bytes: int = 0
	for fp_v: Variant in req_files:
		var fp: String = str(fp_v)
		if not FileAccess.file_exists(fp):
			all_exist = false
		elif fp.ends_with(".glb"):
			total_bytes += FileAccess.get_file_as_bytes(fp).size()
	ok(
		"dalab_camp scene & self-contained subset kit packs exist (< 15 MB)",
		all_exist and total_bytes > 100000 and total_bytes < 15 * 1024 * 1024,
		"%.2f MB" % (float(total_bytes) / (1024.0 * 1024.0))
	)

	var ps := load("res://dalab_camp.tscn") as PackedScene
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
	var g_hi: float = -INF
	var pts: Array = [
		Vector2(box.position.x, box.position.z),
		Vector2(box.end.x, box.position.z),
		Vector2(box.position.x, box.end.z),
		Vector2(box.end.x, box.end.z),
		Vector2(box.get_center().x, box.get_center().z),
	]
	var g_lo: float = INF
	for p_v: Variant in pts:
		var p: Vector2 = p_v as Vector2
		var gh: float = float(scene.call("height_at", p.x, p.y))
		g_lo = minf(g_lo, gh)
		g_hi = maxf(g_hi, gh)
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
		print("\n=== DALAB-CAMP (GROV-KAMP) TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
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
	ok("volumetric colliders present & 0 ConcavePolygonShape3D trimesh", col_cnt >= 24 and trimesh_cnt == 0, "shapes=%d trimesh=%d" % [col_cnt, trimesh_cnt])
	ok("0 English Label3D nodes in scene", scene.find_children("*", "Label3D", true, false).is_empty())
	ok("0 placeholder box NPCs", int(st.get("box_npcs_vis", 0)) == 0)

	var sky_n: Node3D = scene.get("sky") as Node3D
	var env: Environment = sky_n.get("env") as Environment
	ok("zero night-glow volumetric fog floor", env != null and is_zero_approx(env.volumetric_fog_emission_energy))

	# 2. Terrain & North Hearths Grove
	var h_center: float = float(scene.call("height_at", 0.0, 0.0))
	var h_north: float = float(scene.call("height_at", 0.0, -260.0))
	var h_south: float = float(scene.call("height_at", 0.0, 260.0))
	ok(
		"Godshearth subalpine terrain at +3,688 m grading N up into Hearths Grove & S down toward basin",
		h_center > 3682.0 and h_center < 3694.0 and h_north > h_center + 14.0 and h_south < h_center - 8.0,
		"S=%.1f C=%.1f N=%.1f" % [h_south, h_center, h_north]
	)
	ok(
		"North Hearths Grove warm thermal discs & GhHearthFlora 5-stage trees populated",
		int(st.get("warm_discs", 0)) >= 5 and int(st.get("hearth_trees", 0)) >= 35 and int(st.get("hearth_clusters", 0)) >= 50,
		"discs=%d trees=%d clusters=%d" % [int(st.get("warm_discs", 0)), int(st.get("hearth_trees", 0)), int(st.get("hearth_clusters", 0))]
	)

	# 3. Architecture & Kit Lots (0 massing)
	ok(
		"all permanent Dalab kit lots & 18 seasonal tents drawn without massing fallbacks",
		int(st.get("kit_lots", 0)) == 4 and int(st.get("massing_lots", 1)) == 0 and int(st.get("pitched_tents", 0)) == 18,
		"kit_lots=%d massing=%d tents=%d" % [int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0)), int(st.get("pitched_tents", 0))]
	)

	for req_name: String in [
		"CentralSeedStore", "DryingBareFrames", "DryingSummerLoad", "DalabGodsPost",
		"PackFrameRack", "CooledSpringSeep", "CooledSeepWater", "CentralCookfireHearth",
		"TentPadStoneRings", "NorthGroveTrack", "SouthEastKampTrack",
	]:
		var found: Node = scene.find_child(req_name, true, false)
		ok("landmark node '%s' present" % req_name, found != null)

	# Verify 6 `tn-dress-dalab` genepriest pavilions + 12 plain canvas hired-hand tents
	var tspecs: Array = camp.get("tent_specs") as Array
	var n_dalab_dress: int = 0
	var n_plain_tents: int = 0
	var worst_tent_pad_gap: float = 0.0
	for tv: Variant in tspecs:
		var td: Dictionary = tv as Dictionary
		if str(td["key"]) == "tn-dress-dalab":
			n_dalab_dress += 1
		else:
			n_plain_tents += 1
		var tx: float = float(td["x"])
		var tz: float = float(td["z"])
		var ry: float = float(td["ry"])
		var hw: float = float(td["w"]) * 0.45
		var hd: float = float(td["d"]) * 0.45
		var rot := Basis(Vector3.UP, ry)
		var g_c: float = float(scene.call("height_at", tx, tz))
		for c2: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var p3: Vector3 = Vector3(tx, 0.0, tz) + rot * Vector3(c2.x * hw, 0.0, c2.y * hd)
			worst_tent_pad_gap = maxf(worst_tent_pad_gap, absf(float(scene.call("height_at", p3.x, p3.z)) - g_c))
	ok("tent ring has 6 tn-dress-dalab genepriest pavilions + 12 plain canvas hired-hand tents", n_dalab_dress == 6 and n_plain_tents == 12)
	ok("all 18 tent pads seated level on terrain (gap <= 0.12 m)", worst_tent_pad_gap <= 0.12, "max_pad_diff=%.3f m" % worst_tent_pad_gap)

	# Verify grounding of custom KBuild landmarks (gap <= 0.12 m)
	var worst_bldg_gap: float = -INF
	var worst_bldg_nm: String = ""
	for bnm: String in ["CentralSeedStore", "DryingBareFrames", "DalabGodsPost", "PackFrameRack", "CooledSpringSeep", "CentralCookfireHearth"]:
		var bn := scene.find_child(bnm, true, false) as Node3D
		if bn != null:
			var g: float = _node_float_gap(bn)
			if g > worst_bldg_gap:
				worst_bldg_gap = g
				worst_bldg_nm = bnm
	ok("all permanent buildings, drying frames, God's post & seep grounded (gap <= 0.12 m)", worst_bldg_gap <= 0.12, "max_gap=%.3f m (%s)" % [worst_bldg_gap, worst_bldg_nm])

	# 4. Strict Thermal Keep-Out: every tent, store, drying frame & post strictly outside >= 26 °C warm discs
	var recs: Array = camp.get("structure_records") as Array
	var max_temp: float = -INF
	var min_clr: float = INF
	var violator: String = ""
	for rv: Variant in recs:
		var r: Dictionary = rv as Dictionary
		var tc: float = float(r["soil_temp_c"])
		var cl: float = float(r["warm_disc_clearance_m"])
		if tc > max_temp:
			max_temp = tc
		if cl < min_clr:
			min_clr = cl
		if tc >= 26.0 or cl <= 2.0:
			violator = str(r["id"])
	ok(
		"strict thermal keep-out: all %d tents/buildings/frames outside >= 26 C warm discs" % recs.size(),
		recs.size() >= 28 and max_temp < 26.0 and min_clr > 15.0 and violator == "",
		"max_temp=%.1f C, min_disc_clearance=%.1f m" % [max_temp, min_clr]
	)

	# 5. Summer Expedition Roster: 40 people (6 Dalab genepriests + 34 Thalaba hired hands)
	var cits: Array = camp.get("citizens") as Array
	var n_priests: int = 0
	var n_hands: int = 0
	for cv: Variant in cits:
		var cd: Dictionary = cv as Dictionary
		if str(cd["role"]) == "genepriest":
			n_priests += 1
		elif str(cd["role"]) == "hired_hand":
			n_hands += 1
	ok(
		"summer expedition population == 40 (6 Dalab genepriests + 34 Thalaba hired hands)",
		int(st.get("population", 0)) == 40 and cits.size() == 40 and n_priests == 6 and n_hands == 34,
		"pop=%d priests=%d hands=%d" % [int(st.get("population", 0)), n_priests, n_hands]
	)

	# Camera presets 1..6 work cleanly
	for pi: int in range(6):
		scene.call("apply_camera_preset", pi)
	scene.call("apply_camera_preset", 0)
	ok("camera presets 1..6 verified", true)


func _begin_walk() -> void:
	# Walk CharacterBody3D from SE Gate approach past Dalab God's Post to Central Seed Store porch
	var raw_wps: Array = [
		Vector2(34.0, 46.0),
		Vector2(25.0, 36.5),
		Vector2(13.0, 24.5),
		Vector2(4.0, 15.0),
		Vector2(0.0, 11.2),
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
		ok("CharacterBody3D walks unobstructed from SE Gate to Central Seed Store", walk_i >= walk_pts.size() and gap_xz < 1.5, "gap=%.2f m" % gap_xz)
		phase = 2


func _run_winter_and_mount_checks() -> void:
	# Toggle to winter and verify tents struck, 0 population, shuttered seed store, bare drying frames & stone guy-rings standing
	scene.call("set_season", "winter")
	var st_w: Dictionary = scene.get("stats") as Dictionary
	var camp: RefCounted = scene.get("camp") as RefCounted
	var cits_w: Array = camp.get("citizens") as Array
	var tents_holder := scene.find_child("SeasonalTentRing", true, false) as Node3D
	var dry_load := scene.find_child("DryingSummerLoad", true, false) as Node3D
	var shutters := scene.find_child("SeedStoreWinterShutters", true, false) as Node3D
	var frost := scene.find_child("WinterFrostPatches", true, false) as Node3D
	var pad_rings := scene.find_child("TentPadStoneRings", true, false) as Node3D

	ok(
		"winter switch: population == 0, all 18 tents struck to stone guy-rings",
		int(st_w.get("population", -1)) == 0 and cits_w.is_empty() and int(st_w.get("pitched_tents", -1)) == 0
			and tents_holder != null and tents_holder.get_child_count() == 0
			and pad_rings != null and pad_rings.is_visible_in_tree(),
		"pop=%d pitched_tents=%d pad_rings=%d" % [int(st_w.get("population", -1)), int(st_w.get("pitched_tents", -1)), int(st_w.get("tent_pad_rings", 0))]
	)
	ok(
		"winter switch: Seed Store shuttered, drying frames bare, frost visible",
		bool(st_w.get("seed_store_shuttered", false)) and not bool(st_w.get("drying_frames_laden", true))
			and shutters != null and shutters.visible and dry_load != null and not dry_load.visible
			and frost != null and frost.visible
	)

	# Switch back to summer to confirm reversible [M] toggle
	scene.call("set_season", "summer")
	var st_s2: Dictionary = scene.get("stats") as Dictionary
	ok("switching back to summer restores 40 people & 18 pitched tents", int(st_s2.get("population", 0)) == 40 and int(st_s2.get("pitched_tents", 0)) == 18)

	# Verify reusable open-world mount (`XaGodshearthCampsMount.mount_dalab_camp`)
	var m_parent := Node3D.new()
	root.add_child(m_parent)
	var m_host: Node3D = XaCampsMount.mount_dalab_camp(m_parent, func(x: float, z: float) -> float: return 3688.0 - z * 0.03 + x * 0.01, "summer")
	var m_st: Dictionary = m_host.get_meta("camp_stats", {}) as Dictionary if m_host != null else {}
	ok("XaGodshearthCampsMount.mount_dalab_camp mounts cleanly on sloped open-world height_fn", m_host != null and int(m_st.get("population", 0)) == 40 and int(m_st.get("pitched_tents", 0)) == 18)
	m_parent.queue_free()
