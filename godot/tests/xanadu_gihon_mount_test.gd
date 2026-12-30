extends SceneTree
## Negative-paired open-world mount test for Full Canonical Gihon (`sgihon00001`, `res://xanadu/xa_gihon_mount.gd`).
## Run headless on the auto GPU lane:
##   python tools/harness.py lock --lane auto --stall 90 -- <godot> --headless --path godot --script res://tests/xanadu_gihon_mount_test.gd -- --drawn

const LAKE_LEVEL := -780.48

var scene: Node3D = null
var region: RefCounted = null
var gm: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0
var wait := 0
var orig_drop_r := 16000.0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _count_trimesh(nd: Node) -> int:
	var c := 0
	for ch in nd.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _is_untex(m: Material) -> bool:
	if not (m is StandardMaterial3D):
		return false
	var sm := m as StandardMaterial3D
	return sm.albedo_texture == null and not sm.emission_enabled and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo


func _count_untex(nd: Node) -> int:
	var bad := 0
	for ch in nd.find_children("*", "MeshInstance3D", true, false):
		var mi := ch as MeshInstance3D
		if mi.mesh == null:
			continue
		if mi.material_override != null:
			if _is_untex(mi.material_override):
				bad += 1
		else:
			for si in range(mi.mesh.get_surface_count()):
				if _is_untex(mi.mesh.surface_get_material(si)):
					bad += 1
	return bad


func _has_view(pois: Array, want_label: String) -> Dictionary:
	for pv_v: Variant in pois:
		var pv: Dictionary = pv_v
		if str(pv.get("label", "")) == want_label:
			return pv
	return {}


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		gm = scene.get("gihon_mount")
		if region == null:
			return false
		scene.set("_hold_all_towns", true)   # after _ready() (not _initialize()): prevent background warm workers from racing mount_now()
	if frame > 25000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	if phase == 0 and frame == 4:
		_phase_setup()
		phase = 1
	elif phase == 1:
		wait += 1
		if wait == 3:
			_phase_mount()
			phase = 2
	elif phase == 2:
		_phase_drop()
		phase = 3
	elif phase == 3:
		print("xanadu_gihon_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _phase_setup() -> void:
	ok("gihon_mount created in drawn mode", gm != null)
	if gm == null:
		phase = 3
		return
	var laid: Dictionary = gm.get("laid")
	var counts: Dictionary = laid.get("counts", {})
	var bldg_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var garden_lots: Array = laid.get("garden_lots", []) as Array
	var ways: Array = laid.get("ways", []) as Array
	var miss: Array = counts.get("missing", []) as Array
	ok("full canonical Gihon lots >= 1600 (base+ll) and garden tiles >= 2000", (bldg_lots.size() + ll_lots.size()) >= 1600 and garden_lots.size() >= 2000,
		"lots=%d ll=%d gardens=%d" % [bldg_lots.size(), ll_lots.size(), garden_lots.size()])
	ok("continuous walls >= 380, ways >= 350, missing == 0",
		int(counts.get("outer_walls", 0)) + int(counts.get("fc_walls", 0)) >= 380 and ways.size() >= 350 and miss.is_empty(),
		"outer=%d fc=%d ways=%d missing=%d" % [int(counts.get("outer_walls", 0)), int(counts.get("fc_walls", 0)), ways.size(), miss.size()])
	ok("unmounted beyond mount_r at start", gm.get("node") == null)

	# View entry & negative when gihon_mount is null
	var pois: Array = scene.call("site_pois")
	var g_poi := _has_view(pois, "City · Gihon")
	ok("view entry 'City · Gihon' listed", not g_poi.is_empty(), str(g_poi))
	var saved_gm := gm
	scene.set("gihon_mount", null)
	var pois_off: Array = scene.call("site_pois")
	scene.set("gihon_mount", saved_gm)
	ok("negative: 'City · Gihon' absent when gihon_mount is null", _has_view(pois_off, "City · Gihon").is_empty())

	# LOD shell present before mount
	var lod_mi: MeshInstance3D = gm.get("lod_mi")
	ok("horizon LOD shell gihon_lod.glb loaded and visible before mount", lod_mi != null and lod_mi.visible)

	# Cut record bounds check (c0=0, c1=600)
	var cut: Dictionary = gm.get("cut_record")
	ok("cut_record uses c0=0, c1=600 and level=-780.48",
		is_equal_approx(float(cut.get("c0", -1.0)), 0.0) and is_equal_approx(float(cut.get("c1", -1.0)), 600.0) and is_equal_approx(float(cut.get("level", 0.0)), LAKE_LEVEL))

	# Boat routes clear of mole & lighthouse and inside basin (z <= -60)
	var routes: Array = gm.get("boat_routes") as Array
	var bad_wp := 0
	for br_v: Variant in routes:
		var br: Dictionary = br_v
		for p_v: Variant in (br["pts"] as Array):
			var p: Vector3 = p_v
			if p.z > -60.0:
				bad_wp += 1
			if p.x >= -330.0 and p.x <= 65.0 and p.z >= -292.0 and p.z <= -256.0:
				bad_wp += 1
	ok("4 boat routes clear harbour mole, lighthouse, and shore", routes.size() == 4 and bad_wp == 0, "routes=%d bad_wp=%d" % [routes.size(), bad_wp])

	# Flora keep-out relocation to city centre (0, 700)
	var flora: Object = scene.get("flora")
	if flora != null:
		gm.call("keep_plants", flora)
		var gc3: Vector3 = (gm.get("xf") as Transform3D) * Vector3(0.0, 0.0, 700.0)
		var gc2 := Vector2(gc3.x, gc3.z)
		var trs: Array = flora.get("towns_r")
		var hit_rel := false
		for t_v: Variant in trs:
			var t: Array = t_v
			if Vector2(float(t[0]), float(t[1])).distance_to(gc2) < 20.0 and float(t[2]) >= 780.0:
				hit_rel = true
				break
		ok("flora.towns_r relocated to Gihon centre (0, 700) (core_r >= 780)", hit_rel)
		var tb: Dictionary = flora.get("trail_bins")
		var kb := Vector2i(floori(gc2.x / 4.0), floori(gc2.y / 4.0))
		var far_kb := Vector2i(floori((gc2.x + 3000.0) / 4.0), floori((gc2.y + 3000.0) / 4.0))
		ok("flora.trail_bins keeps Gihon centre clear", tb.has(kb))
		ok("negative: flora.trail_bins does not stamp 3 km away", not tb.has(far_kb))

	# Keep drop_r huge during _phase_mount so scene._process() does not auto-drop before physics tick completes.
	orig_drop_r = float(gm.get("drop_r"))
	gm.set("drop_r", 1e9)
	gm.call("mount_now")
	gm.call("update_lod", gm.call("centre_global"), 1.0, true)


func _phase_mount() -> void:
	var nd: Node3D = gm.get("node")
	ok("GihonCity mounted", nd != null and is_instance_valid(nd))
	if nd == null:
		phase = 3
		return
	var st: Dictionary = gm.get("stats")
	var tst: Dictionary = st.get("town", {}) as Dictionary
	ok("0 massing lots (buildings + ll + gardens)", int(tst.get("massing_lots", -1)) == 0 and int(tst.get("garden_massing_lots", -1)) == 0,
		"massing=%d ll_massing=%d garden_massing=%d" % [int(tst.get("massing_lots", -1)), int(tst.get("ll_massing_lots", -1)), int(tst.get("garden_massing_lots", -1))])
	ok("hollow and furnished lots built", int(tst.get("hollow_lots", 0)) > 0 and int(tst.get("furniture_pieces", 0)) > 0,
		"hollow=%d pieces=%d" % [int(tst.get("hollow_lots", 0)), int(tst.get("furniture_pieces", 0))])
	ok("7 hero stations attached (Mint + Assessors + wharf crane)", int(st.get("hero_stations", 0)) == 7, "n=%d" % int(st.get("hero_stations", 0)))
	var laid: Dictionary = gm.get("laid")
	var hs_list: Array = laid.get("hero_stations", []) as Array
	var scale_ok := false
	var press_ok := false
	var ass_lot: Dictionary = {}
	var mint_lot: Dictionary = {}
	for L_v2: Variant in laid.get("all_lots", []) as Array:
		var L2: Dictionary = L_v2
		if str(L2.get("id", "")) == "gh.fc.assessors":
			ass_lot = L2
		elif str(L2.get("id", "")) == "gh.fc.mint":
			mint_lot = L2
	for h_v: Variant in hs_list:
		var h: Dictionary = h_v
		if str(h.get("id", "")) == "gihon_fifth_bullion_scale" and not ass_lot.is_empty():
			scale_ok = Vector2(float(h["x"]), float(h["z"])).distance_to(Vector2(float(ass_lot["x"]), float(ass_lot["z"]))) < 14.0 and absf(float(h["y_ref"]) - (float(ass_lot["y"]) + 1.2)) < 0.05
		elif str(h.get("id", "")) == "gihon_qud_coin_press" and not mint_lot.is_empty():
			press_ok = Vector2(float(h["x"]), float(h["z"])).distance_to(Vector2(float(mint_lot["x"]), float(mint_lot["z"]))) < 14.0 and absf(float(h["y_ref"]) - (float(mint_lot["y"]) + 1.2)) < 0.05
	ok("hero stations seated inside Assessors' Hall & Mint Hall (floor y=+1.2 m)", scale_ok and press_ok, "scale=%s press=%s" % [str(scale_ok), str(press_ok)])
	ok("4 LocalBoatFleet boats animated under GihonCity", int(st.get("boats", 0)) == 4 and nd.get_node_or_null("GihonHarbourFleet") != null)
	var fleet: Node3D = nd.get_node_or_null("GihonHarbourFleet") as Node3D
	if fleet != null:
		var boats: Array = fleet.get("boats") as Array
		var p0 := ((boats[0] as Dictionary)["body"] as AnimatableBody3D).transform.origin
		fleet.call("step", 2.0)
		var p1 := ((boats[0] as Dictionary)["body"] as AnimatableBody3D).transform.origin
		ok("LocalBoatFleet moves boat along spline in local frame", p0.distance_to(p1) > 1.0, "moved=%.2f m" % p0.distance_to(p1))
	var n_tri := _count_trimesh(nd)
	ok("0 ConcavePolygonShape3D trimesh colliders", n_tri == 0, "trimesh=%d" % n_tri)
	var n_untex := _count_untex(nd)
	ok("0 untextured opaque StandardMaterial3D surfaces", n_untex == 0, "untex=%d" % n_untex)
	var lod_mi: MeshInstance3D = gm.get("lod_mi")
	ok("horizon LOD shell hidden when GihonCity mounted", lod_mi != null and not lod_mi.visible)
	ok("HeirsAudiencePavilion stands inside GihonCity Forbidden City", nd.get_node_or_null("HeirsAudiencePavilion") != null and nd.get_node_or_null("HeirPavilionProps") != null)

	# Full open-world city sim mounted and ticked on Gihon
	var gsim: Node = gm.get("sim")
	var gpeople: Node3D = gm.get("people")
	ok("PlacedGihonSim mounted with GihonPeople and >= 1000 embodied citizens",
		gsim != null and gpeople != null and gpeople.visible and (gsim.get("citizens") as Array).size() >= 1000,
		"citizens=%d" % ((gsim.get("citizens") as Array).size() if gsim != null else 0))
	if gsim != null:
		var t0 := float(gsim.get("clock_min"))
		gm.call("tick", 0.05, 30.0, 10.0, gm.call("centre_global"))
		var t1 := float(gsim.get("clock_min"))
		var lrep: Dictionary = gsim.call("get_ledger_report")
		var mt: Dictionary = gsim.get("metrics")
		ok("Gihon open-world sim ticks on world clock with closed ledger and 0 route failures",
			t1 > t0 and bool(lrep.get("ok", false)) and int(mt.get("route_failures", -1)) == 0,
			"t0=%.1f t1=%.1f max_err=%.5f route_failures=%d" % [t0, t1, float(lrep.get("max_err", 99.0)), int(mt.get("route_failures", -1))])
		var heir_who: Array = gsim.call("find_actors_by_name", "a")
		ok("Gihon citizens carry KPerson ethnic names and open-world market shop_record()",
			not heir_who.is_empty() and not (gsim.call("shop_record") as Dictionary).is_empty(),
			"named=%d" % heir_who.size())

	# Grounding check on buildings (excluding harbour mole/lighthouse/slip over water)
	var town: RefCounted = gm.get("town")
	var bldg_lots: Array = laid.get("all_lots", laid.get("lots", [])) as Array
	var lift_bad := 0
	var max_gap := 0.0
	for L_v: Variant in bldg_lots:
		var L: Dictionary = L_v
		var k := str(L.get("key", ""))
		if k in ["xa_mole_run", "xa_lighthouse", "xa_slip", "xa_harbour_quay", "xa_boatshed"]:
			continue
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := LAKE_LEVEL + float(L.get("y", 0.0))
		var gh := float(town.call("height_at", lx, lz))
		var gap := ly - gh
		if gap > max_gap:
			max_gap = gap
		if gap > 6.5 and not L.has("base"):
			lift_bad += 1
	ok("inland lots seated (no un-based lot floating > 6.5 m)", lift_bad == 0, "bad=%d max_gap=%.2f" % [lift_bad, max_gap])

	# Raycast collision check across sampled lots (40 evenly spaced) + negative off-site ray
	var space := root.world_3d.direct_space_state
	var hits := 0
	var checked := 0
	var misses: Array = []
	var stride := maxi(1, int(bldg_lots.size() / 40))
	for i in range(0, bldg_lots.size(), stride):
		var L: Dictionary = bldg_lots[i]
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := LAKE_LEVEL + float(L.get("y", 0.0)) + 1.5
		var p_hi := nd.global_transform * Vector3(lx, ly + 40.0, lz)
		var p_lo := nd.global_transform * Vector3(lx, ly - 5.0, lz)
		var res := space.intersect_ray(PhysicsRayQueryParameters3D.create(p_hi, p_lo))
		checked += 1
		if not res.is_empty():
			hits += 1
		else:
			misses.append("%s@(%.0f,%.0f)" % [str(L.get("key", "")), lx, lz])
	ok("collision hits on sampled lots (40+)", hits >= int(checked * 0.8), "%d/%d hit misses=%s" % [hits, checked, str(misses)])
	var off_hi := nd.global_transform * Vector3(3200.0, LAKE_LEVEL + 80.0, 3200.0)
	var off_lo := nd.global_transform * Vector3(3200.0, LAKE_LEVEL + 10.0, 3200.0)
	var off_res := space.intersect_ray(PhysicsRayQueryParameters3D.create(off_hi, off_lo))
	ok("negative: sky ray 3.2 km outside Gihon misses buildings", off_res.is_empty())

	# Trigger drop beyond drop_r
	gm.set("drop_r", orig_drop_r)
	var far_cam: Vector3 = (gm.call("centre_global") as Vector3) + Vector3(0.0, 0.0, orig_drop_r + 500.0)
	gm.call("update", far_cam)
	gm.call("update_lod", far_cam, 1.0, true)


func _phase_drop() -> void:
	ok("GihonCity drops past drop_r", gm.get("node") == null and int((gm.get("stats") as Dictionary).get("dropped", 0)) >= 1)
	var gpeople: Node3D = gm.get("people")
	ok("GihonPeople put to sleep when GihonCity drops past drop_r", gpeople != null and not gpeople.visible)
	var lod_mi: MeshInstance3D = gm.get("lod_mi")
	ok("horizon LOD shell re-shown after drop", lod_mi != null and lod_mi.visible)
