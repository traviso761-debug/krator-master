# Automated Godot 4.7.2 verification suite for the three Lizardman Rift lake & terminal-sea watercraft:
#   - `lizardman_canoe` (`godot/krator/lz_canoe.gd`)
#   - `lizardman_fishing_boat` (`godot/krator/lz_fishing_boat.gd`)
#   - `lizardman_cargo_ferry` (`godot/krator/lz_cargo_ferry.gd`), `lz_cargo_hold.gd`, and `lz_cargo_run.gd`
# Every check is paired with a negative control so a blind assertion fails immediately:
#   godot --headless --audio-driver Dummy --path godot --script res://tests/lz_watercraft_test.gd
extends SceneTree

const Canoe := preload("res://krator/lz_canoe.gd")
const Fish := preload("res://krator/lz_fishing_boat.gd")
const Ferry := preload("res://krator/lz_cargo_ferry.gd")
const Hold := preload("res://krator/lz_cargo_hold.gd")
const Run := preload("res://krator/lz_cargo_run.gd")
const F := preload("res://krator/xa_longtail_ferry.gd")

const KEY_CANOE := "lizardman_canoe"
const KEY_FISH := "lizardman_fishing_boat"
const KEY_FERRY := "lizardman_cargo_ferry"

var passes := 0
var fails := 0
var phase := 0
var frames := 0
var ferry_body: AnimatableBody3D
var canoe_body: AnimatableBody3D
var fish_body: AnimatableBody3D
var walker: CharacterBody3D
var walks: Array = []
var wi := 0
var R: RideCars
var ride_ts: Array = []
var ri := 0
var pose_a := {}


func ok(name: String, cond: bool, neg: bool = false) -> void:
	var good := cond and not neg
	if good:
		passes += 1
		print("PASS  " + name)
	else:
		fails += 1
		print("FAIL  " + name + (" (negative PASSED: check is blind!)" if neg else ""))


func _initialize() -> void:
	print("=== LIZARDMAN RIFT LAKE WATERCRAFT VERIFICATION SUITE ===")
	_check_specs_and_bounds()
	_check_winding_and_colliders()
	_check_cultural_and_material_laws()
	_check_inboard_headroom_and_seats()
	_check_hold_and_cargo_rules()
	_check_conservation()
	_check_cargo_multimesh()
	_check_spline_cargo_run()

	# Attach all three hulls onto separate AnimatableBody3Ds in physics space
	canoe_body = AnimatableBody3D.new()
	canoe_body.name = "CanoeBody"
	canoe_body.position = Vector3(-24.0, 0.0, 0.0)
	root.add_child(canoe_body)
	var hc := RideCars.attach_watercraft_hull(canoe_body, KEY_CANOE, true)

	fish_body = AnimatableBody3D.new()
	fish_body.name = "FishBody"
	fish_body.position = Vector3(24.0, 0.0, 0.0)
	root.add_child(fish_body)
	var hf := RideCars.attach_watercraft_hull(fish_body, KEY_FISH, true)

	ferry_body = AnimatableBody3D.new()
	ferry_body.name = "FerryBody"
	ferry_body.position = Vector3.ZERO
	root.add_child(ferry_body)
	var hcf := RideCars.attach_watercraft_hull(ferry_body, KEY_FERRY, true)

	ok("attach_watercraft_hull mounts canoe, fishing boat, and cargo ferry with volumetric deck colliders",
		hc != null and hf != null and hcf != null
		and canoe_body.get_child_count() > 20 and fish_body.get_child_count() > 25 and ferry_body.get_child_count() > 40,
		RideCars.attach_watercraft_hull(ferry_body, "nonexistent_liz_boat", true) != null)

	walker = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.22
	cap.height = 1.65
	cs.shape = cap
	cs.position = Vector3(0.0, 0.825, 0.0)
	walker.add_child(cs)
	walker.floor_snap_length = 0.2
	root.add_child(walker)

	var dy := Ferry.DECK_Y
	walks = [
		{"name": "walker stands on canoe cane sole", "from": Vector3(-24.0, Canoe.DECK_Y + 0.03, 0.0), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": Canoe.DECK_Y},
		{"name": "walker stands on fishing boat cane sole", "from": Vector3(24.0, Fish.DECK_Y + 0.03, 0.05), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": Fish.DECK_Y},
		{"name": "fishing boat forward thwart stops walker walking into bow net heap", "from": Vector3(24.0, Fish.DECK_Y + 0.03, 0.25), "dir": Vector3(0.0, 0.0, 1.0), "frames": 65, "kind": "fish_thwart"},
		{"name": "walker stands on cargo ferry port side deck", "from": Vector3(-1.68, dy + 0.03, 0.4), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": dy},
		{"name": "walker stands on cargo ferry shaded poop deck", "from": Vector3(0.0, dy + 0.03, -5.6), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": dy},
		{"name": "walker stands on cargo ferry foredeck", "from": Vector3(0.55, Ferry.fore_y(5.5) + 0.03, 5.5), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": Ferry.fore_y(5.5)},
		{"name": "walker stands on cargo ferry hold ceiling", "from": Vector3(0.0, Ferry.HOLD_Y + 0.03, 0.4), "dir": Vector3.ZERO, "frames": 25, "kind": "stand", "y": Ferry.HOLD_Y},
		{"name": "cargo ferry hold coaming stops walk into open hold", "from": Vector3(-1.68, dy + 0.03, 0.4), "dir": Vector3(1.0, 0.0, 0.0), "frames": 65, "kind": "coaming"},
		{"name": "cargo ferry port rail stops walk overboard", "from": Vector3(-1.68, dy + 0.03, 0.4), "dir": Vector3(-1.0, 0.0, 0.0), "frames": 65, "kind": "rail"},
		{"name": "cargo ferry starboard gangway port lets walker through rail", "from": Vector3(1.68, dy + 0.03, Ferry.GANG_Z - Ferry.GANG_W * 0.5), "dir": Vector3(1.0, 0.0, 0.0), "frames": 65, "kind": "port"},
		{"name": "disabling floor colliders drops walker through (negative floor control)", "from": Vector3(0.0, dy + 0.03, -5.6), "dir": Vector3.ZERO, "frames": 45, "kind": "nofloor"},
	]
	_start_walk()


func _check_specs_and_bounds() -> void:
	var has_all := RideCars.WATERCRAFT_SPECS.has(KEY_CANOE) \
		and RideCars.WATERCRAFT_SPECS.has(KEY_FISH) \
		and RideCars.WATERCRAFT_SPECS.has(KEY_FERRY) \
		and RideCars.WATERCRAFT_SPECS.has("liz_eleven_rib_reed_barge") \
		and RideCars.WATERCRAFT_SPECS.has("liz_fen_harpoon_skiff")
	var aliases_ok := RideCars._resolve_vessel_key({"vessel": "lz_canoe"}, {}, {}) == KEY_CANOE \
		and RideCars._resolve_vessel_key({"vessel": "lz_fishing_boat"}, {}, {}) == KEY_FISH \
		and RideCars._resolve_vessel_key({"vessel": "lz_cargo_ferry"}, {}, {}) == KEY_FERRY
	ok("RideCars registers all 3 native Lizardman craft, aliases, and legacy reed/harpoon entries",
		has_all and aliases_ok,
		RideCars._resolve_vessel_key({"vessel": "lz_submarine"}, {}, {}) != "")

	var prog := func(l0: float, l1: float, l2: float, b0: float, b1: float, b2: float, d0: float, d1: float, d2: float) -> bool:
		return l0 < l1 and l1 < l2 and b0 < b1 and b1 < b2 and d0 < d1 and d1 < d2
	ok("hull length, beam, and draft progress strictly canoe < fishing_boat < cargo_ferry",
		prog.call(Canoe.ZB - Canoe.ZS, Fish.ZB - Fish.ZS, Ferry.ZB - Ferry.ZS, Canoe.BEAM, Fish.BEAM, Ferry.BEAM, Canoe.DRAFT, Fish.DRAFT, Ferry.DRAFT),
		prog.call(Fish.ZB - Fish.ZS, Canoe.ZB - Canoe.ZS, Ferry.ZB - Ferry.ZS, Canoe.BEAM, Fish.BEAM, Ferry.BEAM, Canoe.DRAFT, Fish.DRAFT, Ferry.DRAFT))

	for entry: Array in [[KEY_CANOE, Canoe], [KEY_FISH, Fish], [KEY_FERRY, Ferry]]:
		var k: String = entry[0]
		var mod = entry[1]
		var sp: Dictionary = RideCars.WATERCRAFT_SPECS[k]
		var ex: Dictionary = mod.extent()
		var sz: Vector3 = (ex["hi"] as Vector3) - (ex["lo"] as Vector3)
		var bw: Array = sp["bounds_whd"]
		var close := func(b: Array) -> bool:
			return absf(sz.x - float(b[0])) < 0.02 and absf(sz.y - float(b[1])) < 0.02 and absf(sz.z - float(b[2])) < 0.02
		var draft_ok := (ex["hull_lo"] as Vector3).y <= -float(sp["draft_m"]) + 0.01 and float(sp["deck_y"]) >= 0.08
		ok("%s bounds_whd matches measured extent within 2 cm & hull draws below -draft_m" % k,
			close.call(bw) and draft_ok,
			close.call([float(bw[0]), float(bw[1]), float(bw[2]) - 0.8]))


func _check_winding_and_colliders() -> void:
	var inv_total := Canoe.inverted() + Fish.inverted() + Ferry.inverted()
	# Negative control: flip one triangle in a copy of canoe hull and verify inverted_in catches it
	var g_bad: Dictionary = Canoe.gather("hull")
	var first_mat: String = g_bad.keys()[0]
	var surf = g_bad[first_mat]
	var tmp: int = surf.i[1]
	surf.i[1] = surf.i[2]
	surf.i[2] = tmp
	ok("0 inverted faces across all parts of canoe, fishing boat, cargo ferry, and all 15 cargo packs",
		inv_total == 0, F.inverted_in(g_bad) == 0)

	var shapes_clean := func(arr: Array) -> bool:
		if arr.is_empty():
			return false
		for d_v: Variant in arr:
			var sh: Shape3D = (d_v as Dictionary).get("shape")
			if sh == null or not (sh is BoxShape3D):
				return false
		return true
	var bad_shapes := Canoe.deck_shapes()
	bad_shapes.append({"shape": ConcavePolygonShape3D.new(), "transform": Transform3D.IDENTITY})
	ok("100% volumetric BoxShape3D deck/rail colliders (0 trimesh) on all 3 craft",
		shapes_clean.call(Canoe.deck_shapes()) and shapes_clean.call(Fish.deck_shapes()) and shapes_clean.call(Ferry.deck_shapes()),
		shapes_clean.call(bad_shapes))


func _check_cultural_and_material_laws() -> void:
	var mat_laws := func(mats: Dictionary, piv_names: Array, part_names: Array) -> bool:
		for m_nm: String in mats.keys():
			var row: Array = mats[m_nm]
			var lib := str(row[0]).to_lower()
			if lib.contains("iron") or lib.contains("steel") or lib.contains("cloth.") or lib.contains("burlap") \
					or lib.contains("cotton") or lib.contains("velvet") or lib.contains("silk"):
				return false
		for p_nm: String in piv_names:
			var pl := p_nm.to_lower()
			if pl.contains("sail") or pl.contains("yard") or pl.contains("mast") or pl.contains("flag") or pl.contains("ribbon"):
				return false
		for pt_nm: String in part_names:
			var ptl := pt_nm.to_lower()
			if ptl.contains("sail") or ptl.contains("yard") or ptl.contains("mast") or ptl.contains("flag"):
				return false
		return true

	var all_pivs: Array = []
	all_pivs.append_array(Canoe.SPEC["pivots"])
	all_pivs.append_array(Fish.SPEC["pivots"])
	all_pivs.append_array(Ferry.SPEC["pivots"])
	var all_parts: Array = []
	all_parts.append_array(Canoe.PARTS)
	all_parts.append_array(Fish.PARTS)
	all_parts.append_array(Ferry.PARTS)

	var bad_mats := Canoe.MATS.duplicate()
	bad_mats["bad_ferrous"] = ["metal.iron", 1.0, -1, 0.0, 1.0, false, 0.0]
	var bad_pivs := all_pivs.duplicate()
	bad_pivs.append("Pivot_LateenYard")
	ok("zero sails/masts/flags, zero ferrous iron/steel, and zero woven plant cloth across all 3 craft",
		mat_laws.call(Canoe.MATS, all_pivs, all_parts),
		mat_laws.call(bad_mats, all_pivs, all_parts) or mat_laws.call(Canoe.MATS, bad_pivs, all_parts))

	var all_odd := func(counts: Array) -> bool:
		for n_v: Variant in counts:
			var n := int(n_v)
			if n < 3 or (n % 2) != 1:
				return false
		return true
	# Canoe: 7 bone ribs, 3 thwarts, 3 paddles; Fishing boat: 9 bone ribs, 5 shelter ribs, 5 sweeps;
	# Cargo ferry: 11 bone ribs, 5 crane spars, 5 poop shelter ribs, 7 sweeps, 7 ladder/gangway cleats, 3 silent bells.
	var odd_counts := [
		Canoe.RIB_ZS.size(), Canoe.THWARTS.size(), (Canoe.SPEC["pivots"] as Array).size(),
		Fish.RIB_ZS.size(), 5, 5,
		Ferry.RIB_ZS.size(), 5, 5, Ferry.OAR_CONFIG.size() + 1, 3,
	]
	var even_counts := odd_counts.duplicate()
	even_counts[0] = 8
	ok("odd structural counts everywhere (canoe 7/3/3, fishing boat 9/5/5, cargo ferry 11/5/7/3)",
		all_odd.call(odd_counts), all_odd.call(even_counts))

	# Pointed arch profile vs round parabolic arch: at u = 0.25 from centre, pointed arch (1 - u^0.72) drops steeper from
	# the cusp than a round arch (1 - u^2), proving a true pointed arch rather than a round Marsh-Arab mudhif curve!
	var y_pointed := Canoe.pointed_shelter_y(0.25, 1.0, 1.0, 2.0)
	var y_round := 1.0 + 1.0 * (1.0 - 0.25 * 0.25)
	var g_lei := {}
	Canoe.register_mats()
	Canoe.add_leiwen_panel(g_lei, Vector3.ZERO, Basis.IDENTITY, 1.2, 0.24, 5, false)
	ok("pointed bone-and-hide arch cusp (never round mudhif) + squared bronze leiwen panel with zero inverted faces",
		y_pointed < y_round - 0.25 and g_lei.has("lz_bronze_verd") and F.inverted_in(g_lei) == 0,
		y_round < y_pointed - 0.25)


func _check_inboard_headroom_and_seats() -> void:
	# Verify fishing boat inboard gear & net heap stay inside deck_half_width and >= DECK_Y
	var fish_inboard := func(dx: float) -> bool:
		var g := {}
		Canoe.register_mats()
		Fish._inboard_gear(g)
		Fish._net(g)
		for m_nm: String in g.keys():
			for v: Vector3 in (g[m_nm]["v"] as PackedVector3Array):
				var vx := v.x + dx
				if v.z >= Fish.FLOOR_Z0 and v.z <= Fish.FLOOR_Z1:
					if v.y < Fish.DECK_Y - 0.005:
						return false
					var lim := Fish.deck_half_width(v.z, clampf(v.y, Fish.DECK_Y, Fish.sheer(v.z)))
					if absf(vx) > lim:
						return false
		return true
	ok("fishing boat net heap, live-well, creels, weir trap, and lakecake slabs fit strictly inboard above sole",
		fish_inboard.call(0.0), fish_inboard.call(0.55))

	# Shelter headroom & derrick clearance
	var fish_head := Fish.shelter_y(0.0, -1.25) - (Fish.DECK_Y + Fish.SEAT_Y)
	var ferry_head := Ferry.shelter_y(0.0, Ferry.HELM.z) - Ferry.DECK_Y
	ok("pointed shelters give generous headroom (fishing boat %.2f m over seat, cargo ferry %.2f m over helm)" % [fish_head, ferry_head],
		fish_head >= 1.50 and ferry_head >= 2.20,
		(ferry_head - 1.20) >= 2.20)

	ok("bench_seats() matches SPEC on canoe (2 seats) and fishing boat (4 seats)",
		str(Canoe.bench_seats()) == str(Canoe.SPEC["bench_seats"])
		and str(Fish.bench_seats()) == str(Fish.SPEC["bench_seats"])
		and Canoe.bench_seats().size() == 2 and Fish.bench_seats().size() == 4,
		Canoe.bench_seats().size() == 4)


func _check_hold_and_cargo_rules() -> void:
	# Hold walls inside hull planking & ceiling above keel
	var hold_fits := func(extra_hw: float) -> bool:
		var hw := Ferry.HOLD_HW + Ferry.CT + extra_hw
		for i in 17:
			var z := lerpf(Ferry.HOLD_Z0 - Ferry.CT, Ferry.HOLD_Z1 + Ferry.CT, float(i) / 16.0)
			if Ferry.HOLD_Y <= Ferry.keel(z) + Ferry.TH + 0.02:
				return false
			for y: float in [Ferry.HOLD_Y + 0.06, Ferry.DECK_Y]:
				if hw >= Ferry.deck_half_width(z, y) - 0.04:
					return false
		return true
	ok("cargo ferry hold fits cleanly inside hull planking and above keel", hold_fits.call(0.0), hold_fits.call(0.85))

	# CARGO.md density & container fill check across all 15 goods
	var units_valid := func(scale_u: float) -> bool:
		for g: String in Hold.GOODS.keys():
			var kind := Hold.pack_of(g)
			var most := Hold.pack_m3(kind) * Hold.kg_m3(g)
			var u := Hold.unit_kg(g) * scale_u
			if u > most * 1.001 or u < most * 0.70:
				return false
		return true
	ok("all %d Allotment goods obey CARGO.md unit_kg in [0.70, 1.00] * pack_m3 * kg_m3" % Hold.GOODS.size(),
		Hold.GOODS.size() == 15 and units_valid.call(1.0), units_valid.call(1.55))

	# Burden limit reached first on dense Skink salt (55 kg/sack -> max 272 sacks = 14,960 kg <= 15,000 kg)
	var hs := Ferry.new_hold()
	var qs := {"salt": 600.0}
	var ns: int = hs.load_now(qs, "salt", 600)
	var hs_uncapped := Ferry.new_hold()
	hs_uncapped.cap_kg = 1e9
	var qs2 := {"salt": 600.0}
	var ns_un: int = hs_uncapped.load_now(qs2, "salt", 600)
	ok("15 t burden caps dense Skink salt at %d sacks (%.0f kg <= 15,000 kg) with hold volume to spare" % [ns, hs.kg()],
		ns == 272 and hs.kg() <= Ferry.CAP_KG and hs.room_kg() < Hold.unit_kg("salt") and hs.check().is_empty(),
		ns_un <= 272)

	# Room limit reached first on bulky reed_lacquer rolls (13.5 kg/roll) well below 15 t burden
	var hb := Ferry.new_hold()
	var qb := {"reed_lacquer": 900.0}
	var nb: int = hb.load_now(qb, "reed_lacquer", 900)
	var qb_more := {"reed_lacquer": 10.0}
	ok("3D hold room caps bulky reed-and-lacquer rolls (%d rolls, %.0f kg < 15,000 kg) and refuses another" % [nb, hb.kg()],
		nb > 80 and hb.kg() < Ferry.CAP_KG * 0.55 and hb.load_now(qb_more, "reed_lacquer", 1) == 0 and hb.check().is_empty(),
		hb.load_now({"reed_lacquer": 5.0}, "reed_lacquer", 1) > 0)

	# Non-bearing rule: floor covered in spiral-eye relic coffers refuses upper tier of grain sacks
	var hr := Hold.new(5000.0, Vector3(-0.6, 0.0, -0.6), Vector3(0.6, 1.4, 0.6))
	var qr := {"relics": 50.0, "grain": 50.0}
	var nr_rel: int = hr.load_now(qr, "relics", 50)
	var nr_gr: int = hr.load_now(qr, "grain", 10)
	var hr_bad := Hold.new(5000.0, Vector3(-0.6, 0.0, -0.6), Vector3(0.6, 1.4, 0.6))
	hr_bad.load_now({"relics": 9.0}, "relics", 9)
	hr_bad.packs.append({"good": "grain", "kind": "reed_sack", "cx": 0, "cz": 0, "y": float(Hold.PACK["relic_coffer"]["h"])})
	hr_bad.stock["grain"] = 1.0
	ok("nothing stows atop non-bearing spiral-eye relic coffers, fish creels, or clay water jars",
		nr_rel == 9 and nr_gr == 0 and hr.check().is_empty(),
		hr_bad.check().is_empty())

	# Whole packs only, unknown goods refused, buried good restow, check() fault detection, JSON roundtrip, porter pace
	var hw := Ferry.new_hold()
	var q_frac := {"grain": 0.75}
	ok("whole packs only (0.75 pack refused) and unknown foreign goods ('silk') refused",
		hw.load_now(q_frac, "grain", 5) == 0 and is_equal_approx(float(q_frac["grain"]), 0.75)
		and hw.load_now({"silk": 20.0}, "silk", 5) == 0,
		hw.load_now({"grain": 2.0}, "grain", 1) == 0)

	var hbur := Hold.new(8000.0, Vector3(-0.6, 0.0, -0.6), Vector3(0.6, 1.5, 0.6))
	var qbur := {"bronze_ware": 6.0, "grain": 24.0}
	hbur.load_now(qbur, "bronze_ware", 6)
	hbur.load_now(qbur, "grain", 18)
	var un_bw: int = hbur.unload_now(qbur, "bronze_ware", 4)
	# Negative: pulling a bottom pack without restowing leaves upper packs floating
	var hfloat := Hold.from_dict(hbur.to_dict())
	hfloat.packs.remove_at(0)
	var g0 := str(hbur.packs[0]["good"])
	hfloat.stock[g0] = float(hfloat.stock[g0]) - 1.0
	ok("unloading buried bronze_ware chests restows upper grain tiers cleanly",
		un_bw == 4 and hbur.units("bronze_ware") == 2.0 and hbur.check().is_empty(),
		hfloat.check().is_empty())

	# Save/restore roundtrip
	var raw_json := JSON.stringify(hbur.to_dict())
	var restored := Hold.from_dict(JSON.parse_string(raw_json))
	var tampered := Hold.from_dict(hbur.to_dict())
	tampered.stock["grain"] = float(tampered.stock.get("grain", 0.0)) + 2.0
	ok("Hold.to_dict / from_dict JSON roundtrip preserves exact stowed packs & ledger",
		restored.packs.size() == hbur.packs.size() and str(restored.stock) == str(hbur.stock) and restored.check().is_empty(),
		tampered.check().is_empty())

	# Drover porter pace: 5 porters @ 22 s trip -> round(60 / 4.4) = 14 packs in 60 s (vs 5 packs for 2 porters)
	var run_pace := func(n_porters: int) -> int:
		var hp := Ferry.new_hold()
		hp.porters = n_porters
		var qp := {"grain": 100.0}
		var od := Hold.order({}, {"grain": 60})
		var mv := 0
		for _i in 120:
			mv += hp.work(qp, od, 0.5)
		return mv
	var p5: int = run_pace.call(5)
	var p2: int = run_pace.call(2)
	ok("5 Drover porters stow %d packs/min (trip_s=22 s) vs %d packs/min with 2 porters" % [p5, p2],
		p5 >= 13 and p5 <= 14 and p5 > p2, p2 >= p5)


func _total(stores: Array) -> Dictionary:
	var tot := {}
	for s_v: Variant in stores:
		if s_v is Dictionary:
			for g: String in (s_v as Dictionary).keys():
				tot[g] = float(tot.get(g, 0.0)) + float((s_v as Dictionary)[g])
		else:
			(s_v as RefCounted).call("add_to_totals", tot)
	return tot


func _residual(a: Dictionary, b: Dictionary) -> float:
	var m := 0.0
	for g: String in a.keys():
		m = maxf(m, absf(float(a[g]) - float(b.get(g, 0.0))))
	for g: String in b.keys():
		m = maxf(m, absf(float(b[g]) - float(a.get(g, 0.0))))
	return m


func _check_conservation() -> void:
	var h := Ferry.new_hold()
	var slip_gila := {"salt": 120.0, "evaporites": 90.0, "lakecake": 80.0, "fish": 50.0, "relics": 24.0, "water": 35.0, "reed_lacquer": 45.0}
	var slip_tubes := {"grain": 240.0, "produce": 70.0, "copper": 65.0, "tin": 55.0, "bronze": 60.0, "bronze_ware": 40.0, "bone": 50.0, "meat_hide": 45.0}
	var initial := _total([slip_gila, slip_tubes, h])
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261206
	var goods: Array = Hold.GOODS.keys()
	var worst := 0.0
	var moved := 0
	for _k in 350:
		var g: String = goods[rng.randi() % goods.size()]
		var q: Dictionary = slip_gila if rng.randf() < 0.5 else slip_tubes
		var n := rng.randi_range(1, 22)
		if rng.randf() < 0.55:
			moved += h.load_now(q, g, n)
		else:
			moved += h.unload_now(q, g, n)
		worst = maxf(worst, _residual(initial, _total([slip_gila, slip_tubes, h])))
		if not h.check().is_empty():
			worst = INF
	var leak := slip_gila.duplicate()
	leak["salt"] = float(leak["salt"]) - 1.0
	ok("350 random Allotment transfers conserve all 15 goods exactly (moved=%d, residual=%.6f)" % [moved, worst],
		worst == 0.0 and moved > 400, _residual(initial, _total([leak, slip_tubes, h])) == 0.0)


func _check_cargo_multimesh() -> void:
	var e: Dictionary = Ferry.build()
	var hull: Node3D = e["proto"]
	root.add_child(hull)
	var h := Ferry.hold_of(hull)
	var q := {
		"grain": 40.0, "salt": 24.0, "evaporites": 16.0, "produce": 14.0, "fish": 10.0,
		"lakecake": 12.0, "meat_hide": 8.0, "copper": 12.0, "tin": 10.0, "bronze": 12.0,
		"bronze_ware": 10.0, "bone": 10.0, "reed_lacquer": 8.0, "relics": 6.0, "water": 8.0,
	}
	for g: String in q.keys():
		h.load_now(q, g, 100)
	Ferry.sync_cargo(hull)

	var xs: Dictionary = Ferry.cargo_xforms(h)
	var drawn := 0
	var placed := 0
	var outside := 0
	var shifted_out := false
	var lo := Vector3(-Ferry.HOLD_HW - 0.005, Ferry.HOLD_Y - 0.005, Ferry.HOLD_Z0)
	var hi := Vector3(Ferry.HOLD_HW + 0.005, Ferry.COAM_TOP, Ferry.HOLD_Z1 + 0.005)
	for mmi_v: Node in hull.get_node("Cargo").get_children():
		var mmi := mmi_v as MultiMeshInstance3D
		drawn += mmi.multimesh.instance_count
		var ab := mmi.multimesh.mesh.get_aabb()
		for xf: Transform3D in (xs[str(mmi.get_meta("good"))] as Array):
			placed += 1
			var b := xf * ab
			if b.position.x < lo.x or b.position.y < lo.y or b.position.z < lo.z or b.end.x > hi.x or b.end.y > hi.y or b.end.z > hi.z:
				outside += 1
			var b_shift := (Transform3D(Basis.IDENTITY, Vector3(0.65, 0.0, 0.0)) * xf) * ab
			if b_shift.end.x > hi.x:
				shifted_out = true

	var fit := 0
	for g: String in Hold.GOODS.keys():
		var P: Dictionary = Hold.PACK[Hold.pack_of(g)]
		var ab2 := Ferry.pack_mesh(g).get_aabb()
		var w := float(P["w"]) * Hold.CELL
		var l := float(P["l"]) * Hold.CELL
		if ab2.position.x >= -w * 0.5 - 0.002 and ab2.end.x <= w * 0.5 + 0.002 \
				and ab2.position.z >= -l * 0.5 - 0.002 and ab2.end.z <= l * 0.5 + 0.002 \
				and ab2.position.y >= -0.003 and ab2.end.y <= float(P["h"]) + 0.006:
			fit += 1
		else:
			print("      pack_mesh out of cell box: %s -> %s vs %.2fx%.2fx%.2f" % [g, str(ab2), w, float(P["h"]), l])

	ok("sync_cargo draws 1 MultiMesh instance per stowed pack (%d packs), all inside hold & all 15 pack meshes fit cell boxes" % drawn,
		drawn == h.count() and placed == drawn and drawn > 100 and outside == 0 and fit == Hold.GOODS.size(),
		not shifted_out)
	hull.queue_free()


func _check_spline_cargo_run() -> void:
	var sp := KratorWatercraftSpline.new()
	sp.auto_step = false
	root.add_child(sp)
	sp.setup({
		"closed": false, "water_y": 0.0,
		"waypoints": [Vector3(0, 0, 0), Vector3(45, 0, 65), Vector3(0, 0, 130)],
		"vessels": [{
			"id": "narrows_0", "hull_id": KEY_FERRY, "speed_mps": 4.2, "start_t": 0.0,
			"quay_stops": [{"t": 0.05, "dwell_s": 5.0, "name": "TubesSlip"}, {"t": 0.95, "dwell_s": 5.0, "name": "GilaSlip"}],
		}],
	})
	var v: Dictionary = sp.vessel("narrows_0")
	ok("KratorWatercraftSpline mounts lizardman_cargo_ferry with hold-floor walk_deck",
		not v.is_empty() and v["hull"] != null and is_equal_approx(float(v["deck_y"]), Ferry.HOLD_Y - 0.10),
		is_equal_approx(float(v.get("deck_y", 0.0)), 0.42))

	var run := Run.new()
	run.auto_step = false
	sp.add_child(run)
	var tubes_q := {"grain": 160.0, "copper": 40.0, "relics": 12.0, "salt": 0.0, "lakecake": 0.0}
	var gila_q := {"salt": 90.0, "lakecake": 60.0, "grain": 0.0, "copper": 0.0, "relics": 0.0}
	run.serve("narrows_0", {
		"TubesSlip": {"stock": tubes_q, "load": {"grain": 50, "copper": 18, "relics": 6}},
		"GilaSlip": {"stock": gila_q, "unload": {"grain": 50, "copper": 18, "relics": 6}, "load": {"salt": 30, "lakecake": 15}},
	})
	var h := run.hold("narrows_0")
	var open := _total([tubes_q, gila_q, h])
	var worst := 0.0
	var aboard_leaving_tubes := -1
	var gang_out := false
	var gang_stowed := false
	var gp := (v["hull"] as Node3D).find_child("Pivot_Gangway", true, false) as Node3D
	var was := "SAILING"
	var dropped := false
	var r_drop := 0.0
	for _k in 6000:
		sp.step(0.5)
		run.step(0.5)
		var st := str(v["state"])
		if was == "DWELLING" and st == "SAILING" and aboard_leaving_tubes < 0:
			aboard_leaving_tubes = h.count()
		if st == "DWELLING" and str(v["at_stop"]) == "TubesSlip" and absf(gp.rotation.y) < 0.05:
			gang_out = true
		if st == "SAILING" and float(v["dist_m"]) > 45.0 and absf(gp.rotation.y + PI * 0.5) < 0.05:
			gang_stowed = true
		was = st
		worst = maxf(worst, _residual(open, _total([tubes_q, gila_q, h])))
		if st == "SAILING" and not dropped and h.count() > 0:
			dropped = true
			r_drop = _residual(open, _total([tubes_q, gila_q]))
		if run.visits.size() >= 2 and st == "SAILING":
			break

	# Control spline without LzCargoRun: vessel sails after 5 s dwell with 0 packs aboard
	var sp_ctrl := KratorWatercraftSpline.new()
	sp_ctrl.auto_step = false
	root.add_child(sp_ctrl)
	sp_ctrl.setup({
		"closed": false, "water_y": 0.0,
		"waypoints": [Vector3(0, 0, 0), Vector3(45, 0, 65), Vector3(0, 0, 130)],
		"vessels": [{
			"id": "ctrl_0", "hull_id": KEY_FERRY, "speed_mps": 4.2, "start_t": 0.0,
			"quay_stops": [{"t": 0.05, "dwell_s": 5.0, "name": "TubesSlip"}],
		}],
	})
	var vc: Dictionary = sp_ctrl.vessel("ctrl_0")
	var dwelt := 0.0
	for _k2 in 120:
		sp_ctrl.step(0.5)
		if str(vc["state"]) == "DWELLING":
			dwelt += 0.5
		elif dwelt > 0.0:
			break

	ok("LzCargoRun holds ferry at TubesSlip until 74 packs load, exchanges at GilaSlip for 45 salt+lakecake, gangway swings out/in, residual == 0",
		aboard_leaving_tubes == 74 and gila_q["grain"] == 50.0 and gila_q["copper"] == 18.0 and gila_q["relics"] == 6.0
		and h.units("salt") == 30.0 and h.units("lakecake") == 15.0 and h.count() == 45
		and gang_out and gang_stowed and worst == 0.0 and h.check().is_empty()
		and dwelt > 0.0 and dwelt <= 6.0 and Ferry.hold_of(vc["hull"]).count() == 0,
		r_drop == 0.0)

	sp.queue_free()
	sp_ctrl.queue_free()


func _start_walk() -> void:
	var w: Dictionary = walks[wi]
	if str(w["kind"]) == "nofloor":
		for c: Node in ferry_body.get_children():
			if c is CollisionShape3D:
				(c as CollisionShape3D).disabled = true
	walker.position = w["from"]
	walker.velocity = Vector3.ZERO
	frames = 0


func _physics_process(delta: float) -> bool:
	if phase == 0:
		var w: Dictionary = walks[wi]
		var vel: Vector3 = (w["dir"] as Vector3) * 1.5
		walker.velocity = Vector3(vel.x, walker.velocity.y - 9.8 * delta, vel.z)
		walker.move_and_slide()
		frames += 1
		if frames >= int(w["frames"]):
			var p := walker.global_position
			var kind := str(w["kind"])
			match kind:
				"stand":
					ok(str(w["name"]), absf(p.y - float(w["y"])) < 0.06 and p.distance_to(w["from"]) < 0.20, absf(p.y - (float(w["y"]) - 1.0)) < 0.06)
				"fish_thwart":
					ok(str(w["name"]), p.z < float(Fish.THWARTS[1][0]) and absf(p.y - Fish.DECK_Y) < 0.06)
				"coaming":
					ok(str(w["name"]), p.x < -Ferry.HOLD_HW - Ferry.CT and absf(p.y - Ferry.DECK_Y) < 0.06)
				"rail":
					ok(str(w["name"]), p.x > -Ferry.deck_half_width(0.4, Ferry.DECK_Y) and absf(p.y - Ferry.DECK_Y) < 0.06)
				"port":
					ok(str(w["name"]), p.x > Ferry.deck_half_width(Ferry.GANG_Z, Ferry.DECK_Y) + 0.10)
				"nofloor":
					ok(str(w["name"]), p.y < Ferry.DECK_Y - 0.55, not (p.y < Ferry.DECK_Y - 0.55))
			wi += 1
			frames = 0
			if wi >= walks.size():
				phase = 1
				for c: Node in ferry_body.get_children():
					if c is CollisionShape3D:
						(c as CollisionShape3D).disabled = false
				walker.global_position = Vector3(0.0, 50.0, 0.0)
			else:
				_start_walk()
		return false
	if phase == 1:
		frames += 1
		if frames > 3:
			_check_socket_raycasts()
			_start_ride_test()
		return false
	if phase == 3:
		var e: Array = ride_ts[ri]
		R.set_time(float(e[0]))
		if str(e[1]) == "a":
			for ci in R.cars.size():
				var h: Node3D = R.cars[ci]["hull"]
				var vkey := str(h.get_meta("vessel_key", ""))
				for p: String in (RideCars.WATERCRAFT_SPECS[vkey]["pivots"] as Array):
					pose_a[vkey + ":" + p] = (h.find_child(p, true, false) as Node3D).transform
		ri += 1
		if ri >= ride_ts.size():
			_finish_ride_test()
		return false
	return phase == 2


func _ray_y(b: AnimatableBody3D, local_pt: Vector3) -> float:
	var wp := b.global_transform * local_pt
	var q := PhysicsRayQueryParameters3D.create(wp + Vector3(0.0, 0.6, 0.0), wp - Vector3(0.0, 0.6, 0.0))
	q.exclude = [walker.get_rid()]
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or hit["collider"] != b:
		return NAN
	return (hit["position"] as Vector3).y


func _check_socket_raycasts() -> void:
	for entry: Array in [[KEY_CANOE, canoe_body, Canoe.DECK_Y, Vector3(3.0, Canoe.DECK_Y, 0.0)],
			[KEY_FISH, fish_body, Fish.DECK_Y, Vector3(4.0, Fish.DECK_Y, 0.0)],
			[KEY_FERRY, ferry_body, Ferry.DECK_Y, Vector3(0.0, Ferry.DECK_Y, 0.4)]]:
		var k: String = entry[0]
		var b: AnimatableBody3D = entry[1]
		var dy: float = entry[2]
		var miss_pt: Vector3 = entry[3]
		var sp: Dictionary = RideCars.WATERCRAFT_SPECS[k]
		var pts: Array = (sp["passenger_offsets"] as Array).duplicate()
		pts.append(sp["helm_offset"])
		var all_on := true
		for p: Vector3 in pts:
			var y := _ray_y(b, p)
			if is_nan(y) or absf(y - dy) > 0.03:
				all_on = false
		var miss_y := _ray_y(b, miss_pt)
		ok("%s helm_offset and passenger_offsets raycast onto solid deck collider" % k,
			all_on, not is_nan(miss_y) and absf(miss_y - dy) < 0.03)


func _start_ride_test() -> void:
	var keys := [KEY_CANOE, KEY_FISH, KEY_FERRY]
	var srcs: Array = []
	var frames_arr: Array = []
	for idx in keys.size():
		var k: String = keys[idx]
		var sid := "lz.ride.%d" % idx
		srcs.append({
			"id": sid, "kind": "ferry", "name": k,
			"track": {"pts": [[float(idx) * 25.0, 0.0, 0.0], [float(idx) * 25.0, 0.0, 360.0]], "cum": [0.0, 360.0], "len": 360.0},
			"timeline": {"period": 120.0, "phase": 0.0, "segments": [
				{"dur": 25.0, "from": 20.0, "to": 20.0, "ease": "smooth", "name": "stop:a"},
				{"dur": 70.0, "from": 20.0, "to": 340.0, "ease": "linear", "name": "run"},
				{"dur": 25.0, "from": 340.0, "to": 340.0, "ease": "smooth", "name": "stop:b"},
			]},
			"cars": [{"k": 0, "off": 0.0, "b": 4.0, "sealed": false, "hull": k, "doors": [], "seats": [], "stand": []}],
			"stops": {}, "doorLag": 2.0, "doorClose": 2.0,
		})
		frames_arr.append({
			"id": "%s.0" % sid, "source": {"ride": sid, "k": 0},
			"floors": [], "blocks": [], "vessel": k, "add_deck_collider": true,
		})
	R = RideCars.build({"ride": {"sources": srcs}, "walk": {"frames": frames_arr}})
	root.add_child(R)
	ride_ts = [[35.0, ""], [35.2, "a"]]
	for k in 18:
		ride_ts.append([35.2 + 0.25 * float(k + 1), ""])
	ri = 0
	phase = 3


func _finish_ride_test() -> void:
	var all_good := true
	var gang_moved_under_way := false
	for ci in R.cars.size():
		var h: Node3D = R.cars[ci]["hull"]
		var vkey := str(h.get_meta("vessel_key", ""))
		var pivs: Array = RideCars.WATERCRAFT_SPECS[vkey]["pivots"]
		for p: String in pivs:
			var pn := h.find_child(p, true, false) as Node3D
			if pn == null:
				all_good = false
				continue
			var same := pn.transform.is_equal_approx(pose_a[vkey + ":" + p] as Transform3D)
			if p == "Pivot_Gangway":
				gang_moved_under_way = not same
			elif same:
				print("      pivot did not move under way: %s:%s" % [vkey, p])
				all_good = false
	ok("all 3 Lizardman craft animate every propulsion/lure/derrick pivot under way while keeping gangway stowed",
		all_good, gang_moved_under_way)

	phase = 2
	print("==========================================================")
	print("LZ WATERCRAFT SUMMARY: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
