extends SceneTree
## Headless Physics, Geomorphology, Tri-Biome Flora, SDF Architecture, Navigation & Sim Verification Suite
## for the Redesigned Ys Krabi-Lagoon Settlement (`res://ys.tscn`).
##
## Run:
##   KRATOR_VRAM=none KRATOR_COOK=0 godot --headless --audio-driver Dummy --path godot --script res://tests/ys_lagoon_test.gd

const DATA := "res://data/ys/"
const REQUIRED_FILES := ["ground.json", "near.bin", "mid.bin", "wide.bin", "ys-laid.json"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _walk_steps := 0
var _walk_done := false
var _walk_goal := Vector3.ZERO
var _walk_min_y := 999.0
var _walk_max_y := -999.0


func ok(name_s: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", name_s, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		printerr("FAIL  ", name_s, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_audit_venues()
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(DATA + f):
			missing.append(DATA + f)
	for f2: String in [
		"res://ys.tscn",
		"res://data/ys-region/height.f32",
		"res://data/kits/ys-ruins.glb",
		"res://data/kits/ys-landmarks.glb",
		"res://data/kits/hykkousoi.glb",
		"res://data/kits/ys-hyk-extra.glb",
		"res://data/kits/port.glb",
		"res://data/kits/iziz-vernacular.glb",
		"res://data/kits/highlands-republican.glb",
		"res://data/kits/voth.glb",
		"res://data/vehicles/ringsea.glb",
	]:
		if not FileAccess.file_exists(f2):
			missing.append(f2)
	ok("Ys Krabi-lagoon data, region, ruined-skyscrapers, original landmarks & vessel packs exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return

	var t0 := Time.get_ticks_msec()
	scene = (load("res://ys.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("ys.tscn ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(dt: float) -> bool:
	frame += 1
	if frame == 3:
		_audit_ground_and_karst()
		_audit_architecture_and_fleet()
		_audit_tribiome_flora()
		_audit_trimodal_nav_and_sim()
		_begin_drawbridge_walk()
	elif frame > 3 and not _walk_done:
		_step_drawbridge_walk(dt)
	elif _walk_done:
		_finish()
		return true
	return false


func _audit_ground_and_karst() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	ok("Scale Model 5.1 (788,741) 3-ring ground loads cleanly", bool(m.get("ground_loaded", false)))

	# Near/Mid ring seam check
	var hn := float(g.get("h_near"))
	var worst := 0.0
	for s: float in [-1.0, 1.0]:
		for t in range(-int(hn) + 80, int(hn) - 79, 160):
			var e := (hn - 6.0) * s
			worst = maxf(worst, absf(float(g.call("_near_at", e, float(t))) - float(g.call("_mid_at", e, float(t)))))
	ok("near & mid rings meet seamlessly (< 4.0 m)", worst < 4.0, "worst=%.2f m" % worst)

	# Bathymetry & open lagoon clearance checks
	var kr: Dictionary = (g.get("meta") as Dictionary).get("krabi", {})
	var mm_d: Dictionary = kr.get("main_market_hinge", {"x": 0.0, "z": -155.0})
	var amp_d: Dictionary = kr.get("amphitriton_island", {"x": 56.0, "z": 205.0})
	var h_mm := float(g.call("height_at", float(mm_d["x"]), float(mm_d["z"])))
	var h_amp := float(g.call("height_at", float(amp_d["x"]), float(amp_d["z"])))
	var h_chan := float(g.call("height_at", 160.0, 880.0))
	ok("Main Market hinge stands above sea level", h_mm >= 2.0 and h_mm <= 7.5, "y=%.2f m" % h_mm)
	ok("Amphitriton mole stands above sea level", h_amp >= 1.5 and h_amp <= 3.8, "y=%.2f m" % h_amp)
	ok("outer Pharos shipping channel deep enough for hexareme", h_chan <= -8.0, "y=%.2f m" % h_chan)

	# Open lagoon check: zero cluttering karst stacks inside central drowned grid (-500 < x < 750, 0 < z < 900)
	var inner_clutter := 0
	for ks_v: Variant in (kr.get("karst_stacks", []) as Array):
		var ks: Dictionary = ks_v
		var kx := float(ks["x"])
		var kz := float(ks["z"])
		if kx > -500.0 and kx < 750.0 and kz > 0.0 and kz < 900.0:
			inner_clutter += 1
	ok("wide-open Krabi lagoon free of cluttering inner sea-stacks", inner_clutter == 0, "inner_clutter=%d" % inner_clutter)

	# 3D Krabi karst, Hongs & Semuc-Champey travertine gorge
	var n_stacks := int(st.get("karst_stacks", 0))
	var n_hongs := int(st.get("karst_hongs", 0))
	var n_trav := int(st.get("karst_travertine_pools", 0))
	ok("3D overhanging sea-notch karst stacks built around bay perimeter (>= 45)", n_stacks >= 45, "stacks=%d" % n_stacks)
	ok("both enclosed Hong ring-lagoons built via KHykSdf", n_hongs == 2, "hongs=%d" % n_hongs)
	ok("10 stepped Semuc-Champey travertine sinter pools built", n_trav == 10, "pools=%d" % n_trav)


func _audit_architecture_and_fleet() -> void:
	var st: Dictionary = scene.get("stats")
	var town: RefCounted = scene.get("town")
	var laid: Dictionary = town.get("laid")
	var cen: Dictionary = laid.get("census", {})

	var n_hosts := int(st.get("town_hosts_placed", 0))
	var n_drowned := int(st.get("town_drowned_hosts", 0))
	var n_sunk := int(st.get("town_sunk_ruins", 0))
	var n_full := int(st.get("town_full_height_hosts", 0))
	var n_pristine := int(st.get("town_pristine_white_hosts", 0))
	var n_pods := int(st.get("town_accreted_pods", 0))
	var n_barn := int(st.get("town_barnacle_colonies", 0))
	var n_hyk := int(st.get("town_hyk_lots", 0))
	var n_for := int(st.get("town_foreign_lots", 0))
	var n_spans := int(st.get("town_spans", 0))
	var n_lm := int(st.get("lm_landmarks", 0))
	var n_orig_lm := int(st.get("lm_original_kit_landmarks", 0))
	var n_ships := int(st.get("lm_vessels", 0))

	ok(">= 38 drowned ruined & barnacled Ancient skyscrapers in open lagoon", n_drowned >= 38 and n_hosts >= 44, "drowned=%d total=%d" % [n_drowned, n_hosts])
	ok(">= 10 half-sunk un-podded Ancient civic ruins on seabed", n_sunk >= 10, "sunk_ruins=%d" % n_sunk)
	ok("zero pristine white d=0 skyscrapers (all hosts d>=1 ruined & weathered)", n_pristine == 0, "pristine_white=%d" % n_pristine)
	ok(">= 4 full-height ruined Ancient towers incl. The Pharos on ruined skyH", n_full >= 4, "full_height=%d" % n_full)
	ok("heavy climbing 3D barnacle colonies & SDF coral pods on skyscrapers", n_barn >= 600 and n_pods >= 180, "barnacles=%d pods=%d" % [n_barn, n_pods])
	ok("Hykkousoi vernacular, mole & harbour lots placed (>= 130)", n_hyk >= 130, "hyk_lots=%d" % n_hyk)
	ok("Foreign Quarter multi-kit lots placed (Iziz, Republic, Voth, Historians)", n_for >= 12, "foreign=%d" % n_for)
	ok("trabecular bone-rib skybridges & drawbridge built (>= 28)", n_spans >= 28, "spans=%d" % n_spans)
	ok("all 11 civic landmarks built using authentic original Hykkousoi landmarks", n_lm == 11 and n_orig_lm >= 9, "landmarks=%d orig_kit=%d" % [n_lm, n_orig_lm])
	ok("Ring Sea fleet vessels berthed (>= 10)", n_ships >= 10, "vessels=%d" % n_ships)

	var dr_share := float(cen.get("drowned_host_share", 0.0))
	ok("drowned quarter 75/25 Ancient-host/homegrown census within +-10%", dr_share >= 0.65 and dr_share <= 0.85, "share=%.1f%%" % (dr_share * 100.0))


func _audit_tribiome_flora() -> void:
	var flora: Node = scene.get("flora")
	ok("tri-biome 3D flora & reef node active", flora != null)
	if flora == null:
		return
	var fst: Dictionary = flora.get("stats")
	var by_b: Dictionary = fst.get("by_biome", {})
	var by_s: Dictionary = fst.get("by_stage", {})
	var by_e: Dictionary = fst.get("by_ecotone", {})

	ok("NW-Bay (nwbay) 3D flora populated", int(by_b.get("nwbay", 0)) >= 200, "nwbay=%d" % int(by_b.get("nwbay", 0)))
	ok("Ring Sea Isles (ringisles) flora & subsea corals populated", int(by_b.get("ringisles", 0)) >= 200, "ringisles=%d" % int(by_b.get("ringisles", 0)))
	ok("Hykkousoi Hinterland (k-guilin) karst/valley flora populated", int(by_b.get("kguilin", 0)) >= 200, "kguilin=%d" % int(by_b.get("kguilin", 0)))

	# All 6 plant growth stages must appear (`seedling`, `sapling`, `juvenile`, `mature`, `ancient`, `snag`)
	var missing_stages: Array = []
	for stg: String in ["seedling", "sapling", "juvenile", "mature", "ancient", "snag"]:
		if int(by_s.get(stg, 0)) <= 0:
			missing_stages.append(stg)
	ok("all 6 plant growth stages present (seedling..snag)", missing_stages.is_empty(), JSON.stringify(by_s))

	# All 4 Krabi ecotones must appear (`reef`, `strand_mangal`, `karst`, `valley_plain`)
	var missing_eco: Array = []
	for ec: String in ["reef", "strand_mangal", "karst", "valley_plain"]:
		if int(by_e.get(ec, 0)) <= 0:
			missing_eco.append(ec)
	ok("all 4 Krabi lagoon ecotones populated (reef, strand, karst, valley)", missing_eco.is_empty(), JSON.stringify(by_e))


func _audit_trimodal_nav_and_sim() -> void:
	var sim: Node = scene.get("sim")
	ok("YsSimLayer active", sim != null)
	if sim == null:
		return

	var box_vis := int(sim.get("box_npcs_vis"))
	var off_beds := int(sim.call("off_bed_sleepers"))
	var led_res := float(sim.call("ledger_residual"))
	var n_cit := (sim.get("citizens") as Array).size()

	ok("zero placeholder box/stick NPCs (box_npcs_vis == 0)", box_vis == 0, "box_npcs_vis=%d" % box_vis)
	ok("all citizens assigned real residence beds (off_bed_sleepers == 0)", off_beds == 0 and n_cit >= 500, "citizens=%d off=%d" % [n_cit, off_beds])
	ok("double-entry goods ledger conserved (ledger_res == 0.00000)", led_res < 1e-5, "res=%.6f" % led_res)

	# 1. Amphitriton reaches Main Market on foot via drawbridge
	var r_draw: Array = sim.call("find_route", "hub_amphitriton", "hub_main_market", ["foot", "drawbridge"], false, [])
	ok("Amphitriton reaches Main Market via drawbridge", r_draw.size() >= 3, "->".join(r_draw))

	# 2. Negative control: when drawbridge is raised/blocked, Amphitriton has ZERO foot routes to land!
	var r_blocked: Array = sim.call("find_route", "hub_amphitriton", "hub_main_market", ["foot", "drawbridge"], false, ["drawbridge"])
	ok("Amphitriton is unassailable on foot when drawbridge is raised", r_blocked.is_empty(), "routes_without_drawbridge=%d" % r_blocked.size())

	# 3. Wet doors reach Civilian Harbour by boat, including bridge-less Wet Cells
	var r_boat: Array = sim.call("find_route", "hub_wet_cells_dock", "hub_civilian_harbour", ["boat"], false, [])
	ok("bridge-less Wet Cells prison dock reaches Civilian Harbour by boat", r_boat.size() >= 2, "->".join(r_boat))

	# 4. Submerged KKARST Gill-Road Sump: rib-gilled Hykkousoi pass; air-breathers blocked (negative control!)
	var r_gill_ok: Array = sim.call("find_route", "hub_amphitriton_wet", "hub_sacred_hong", ["gill_swim"], true, [])
	var r_gill_air: Array = sim.call("find_route", "hub_amphitriton_wet", "hub_sacred_hong", ["gill_swim"], false, [])
	ok("submerged karst gill-sump connects Amphitriton to Sacred Hong for rib-gilled Hykkousoi", r_gill_ok.size() >= 4, "->".join(r_gill_ok))
	ok("submerged karst gill-sump blocks air-breathers without rib-gills", r_gill_air.is_empty())


func _begin_drawbridge_walk() -> void:
	var w: CharacterBody3D = scene.get("walker")
	scene.set("walk_mode", false)
	var p0 := Vector3(18.0, 5.2, -94.0)
	var p1 := Vector3(64.0, 4.4, 131.0)
	var town_ref: RefCounted = scene.get("town")
	if town_ref != null:
		for sp_v: Variant in ((town_ref.get("laid") as Dictionary).get("spans", []) as Array):
			var sp: Dictionary = sp_v
			if str(sp.get("id", "")) == "drawbridge_amphitriton":
				var aa: Array = sp["a"]
				var bb: Array = sp["b"]
				p0 = Vector3(float(aa[0]), float(aa[1]) + 1.6, float(aa[2]))
				p1 = Vector3(float(bb[0]), float(bb[1]), float(bb[2]))
				p0 += (p1 - p0).normalized() * 2.5
				break
	var dir := (p1 - p0).normalized()
	w.global_position = p0
	w.velocity = Vector3.ZERO
	_walk_goal = p0 + Vector3(dir.x, 0.0, dir.z).normalized() * 55.0
	_walk_steps = 0


func _step_drawbridge_walk(dt: float) -> void:
	var w: CharacterBody3D = scene.get("walker")
	_walk_steps += 1
	var pos := w.global_position
	_walk_min_y = minf(_walk_min_y, pos.y)
	_walk_max_y = maxf(_walk_max_y, pos.y)
	var to_g := Vector3(_walk_goal.x - pos.x, 0.0, _walk_goal.z - pos.z)
	if to_g.length() < 2.5 or _walk_steps >= 260:
		var crossed := to_g.length() < 3.5 and _walk_min_y > 2.5 and _walk_max_y > 5.4
		ok("CharacterBody3D walks up the arched Amphitriton Drawbridge over water without falling", crossed,
			"dist_left=%.2f m y_range=[%.2f..%.2f m]" % [to_g.length(), _walk_min_y, _walk_max_y])
		_walk_done = true
		return
	var h_dir := to_g.normalized()
	w.velocity.x = h_dir.x * 16.0
	w.velocity.z = h_dir.z * 16.0
	w.velocity.y = -4.5 if w.is_on_floor() else maxf(w.velocity.y - 22.0 * dt, -18.0)
	w.move_and_slide()


## the systemic venues (ys_town.gd VENUE_LOTS): each is a lot of the plan, its kit's pack is exported, it is a sim place
## of its archetype's role with a door on the nav graph, and its box clears every other lot and landmark and the ways. Read
## from the data alone (no scene), so it runs even when the ruin packs are missing. Negative: a plain foreign-quarter lot is
## not a venue place.
func _audit_venues() -> void:
	var YsTown := load("res://ys/ys_town.gd")
	var YsSim := load("res://ys/ys_sim_layer.gd")
	var town: RefCounted = YsTown.new()
	if not bool(town.call("load_data")):
		ok("venues: Ys laid plan loads", false)
		return
	var laid: Dictionary = town.get("laid")
	var sim: Node3D = YsSim.new()
	sim.call("setup_simulation", town, null, 1.0, 10.0, null)
	var places: Dictionary = sim.get("places")
	var nav: Dictionary = sim.get("nav_nodes")
	var role_of: Dictionary = YsSim.VENUE_ROLE
	var by_id := {}
	for l_v: Variant in (laid.get("lots", []) as Array):
		by_id[str((l_v as Dictionary)["id"])] = l_v
	var venues: Array = YsTown.VENUE_LOTS
	var bad: Array = []
	var kinds := {}
	for v_v: Variant in venues:
		var V: Dictionary = v_v
		var vid := str(V["id"])
		if not by_id.has(vid):
			bad.append(vid + ":no lot")
			continue
		if not FileAccess.file_exists("res://data/kits/%s.glb" % str(V["kit"])) or not FileAccess.file_exists("res://data/kits/%s.glb.json" % str(V["kit"])):
			bad.append(vid + ":no pack " + str(V["kit"]))
		var P: Dictionary = places.get(vid, {})
		if P.is_empty() or str(P.get("role", "")) != str(role_of.get(str(V["venue"]), "?")) or not nav.has(str(P.get("door", ""))):
			bad.append(vid + ":not a place")
		kinds[str(V["venue"])] = int(kinds.get(str(V["venue"]), 0)) + 1
	ok("venues: customs, bonded, court, smuggler hold, chapterhouse and >= 4 legations are lots and sim places", bad.is_empty() and kinds.size() == 6 and int(kinds.get("foreign_legation", 0)) >= 4, ", ".join(bad) + " " + JSON.stringify(kinds))
	ok("venues: a plain foreign-quarter lot is not a venue place (negative)", by_id.has("lot_foreign_00") and not places.has("lot_foreign_00") and places.size() == venues.size(), "places=%d" % places.size())
	var clash: Array = []
	var others: Array = []
	for l_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = l_v
		if str(L.get("venue", "")) == "":
			others.append([str(L["id"]), _box(L, float(L.get("w", 15.0)), float(L.get("d", 15.0)))])
	for lm_v: Variant in (laid.get("landmarks", []) as Array):
		var M: Dictionary = lm_v
		others.append([str(M["id"]), _box(M, float(M["w"]), float(M["d"]))])
	for i in venues.size():
		var V: Dictionary = venues[i]
		var bv := _box(V, float(V["w"]), float(V["d"]))
		for o: Array in others:
			if _sat(bv, o[1]):
				clash.append("%s/%s" % [V["id"], o[0]])
		for j in range(i + 1, venues.size()):
			if _sat(bv, _box(venues[j], float(venues[j]["w"]), float(venues[j]["d"]))):
				clash.append("%s/%s" % [V["id"], venues[j]["id"]])
		for w_v: Variant in (laid.get("ways", []) as Array):
			var pts: Array = (w_v as Dictionary)["pts"]
			for k in range(pts.size() - 1):
				var a := Vector2(float(pts[k][0]), float(pts[k][1]))
				var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
				for c: Vector2 in bv:
					if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < float((w_v as Dictionary)["w"]) * 0.5:
						clash.append("%s/%s" % [V["id"], (w_v as Dictionary)["id"]])
	print("venues: ", ", ".join(venues.map(func(V: Dictionary) -> String: return "%s %s:%s (%.1f, %.2f, %.1f)" % [V["id"], V["kit"], V["key"], V["x"], V["y"], V["z"]])))
	ok("venues: no venue box overlaps another lot, landmark, venue or way", clash.is_empty(), ", ".join(clash))
	sim.free()


static func _box(L: Dictionary, w: float, d: float) -> PackedVector2Array:
	var ry := float(L.get("ry", 0.0))
	var c := Vector2(float(L["x"]), float(L["z"]))
	var ax := Vector2(cos(ry), -sin(ry)) * w * 0.5
	var az := Vector2(sin(ry), cos(ry)) * d * 0.5
	return PackedVector2Array([c + ax + az, c - ax + az, c - ax - az, c + ax - az])


static func _sat(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	return not Geometry2D.intersect_polygons(a, b).is_empty()


func _finish() -> void:
	print("\nys_lagoon_test summary: %d passed, %d failed" % [passes, fails])
	var KHyk := preload("res://krator/khykkousoi.gd")
	KHyk.clear_caches()
	if scene != null:
		scene.free()
	quit(1 if fails > 0 else 0)
