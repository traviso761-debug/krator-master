extends "res://girder/gi_sim_layer.gd"
## Embodied `3,916`-Permanent-Resident + `18`-Band (`72` Embodied Nomads) Simulation Layer
## for Godot-Native Pinnacle Rock (`Tsé-Íí'áh` — Northern Confederacy Seat):
##   - **`3,000` Mesa & Floor-Terrace Town Residents** (`750` 4-kin households across The Crown,
##     West House Quarter, East Trades Quarter, 3 Wing Barracks, Garden's Mesa Great-Houses & 6-Terrace Farms)
##   - **`916` Clearing-Hamlet Rural Residents** (`229` 4-kin households = `4 × 229` across the
##     Threehorn West, Hardshell SW, Staghorn NW & Longcrawler South clearings + Yuni Geomancer Oil Seep)
##   - **`18` Embodied Seasonal Beast-Rider & Flyer Band Households** (`18 × 4 = 72` nomads)
##   - `100%` Ethnic Naming via `KSimNames` (`riders`, `dasri`, `yuni`, `izani`) + 4-kin household kinship
##   - `0.00000`-Residual Double-Entry Conservation Ledger across Pinnacle's 4 Food Streams + Talon/Fort Kreia Reserves
##   - Multi-point `work_pos <-> work_pos_b` work circuits w/ trade clips & held tools, `0` off-bed sleepers,
##     and warm (`~2600 K`) night occupancy window lighting!

const PR_POP_TOWN: int = 3000
const PR_POP_CLEARINGS: int = 916 # Exact `4 × 229` from `openworld/pinnacle/plan/sites.json`!
const PR_POP_TOTAL: int = PR_POP_TOWN + PR_POP_CLEARINGS # 3,916 permanent citizens


func _populate_named_citizens_and_households() -> void:
	named_npcs.clear()
	citizens.clear()
	households.clear()

	var all_beds: Array = interiors.get("bed_slots")
	var town_beds: Array[Dictionary] = []
	var rural_beds: Array[Dictionary] = []
	for bd_v: Variant in all_beds:
		var bd: Dictionary = bd_v
		if str(bd.get("zone", "town")) == "rural":
			rural_beds.append(bd)
		else:
			town_beds.append(bd)
	if town_beds.is_empty():
		town_beds.append({"pos": Vector3(-185.0, 250.2, 60.0), "yaw": 0.0, "zone": "town", "tribe": "wingclaw", "indoor": true})
	if rural_beds.is_empty():
		rural_beds.append({"pos": Vector3(-1060.0, 28.2, -320.0), "yaw": 0.0, "zone": "rural", "tribe": "threehorn", "indoor": true})

	var hall_d: Dictionary = layout.get("assembly_hall")
	var hall_p := Vector3(hall_d["x"], hall_d["y"], hall_d["z"])
	var named_defs: Array[Dictionary] = [
		{"id": "named_wingclaw_host_chief", "name": "Host-Chieftain · Wingclaw Seat of Tsé-Íí'áh", "people": "beast_riders", "tier": "noble", "body": "mpfb_male",
		 "pos": hall_p + Vector3(0.0, 0.56, -5.0), "yaw": 0.0, "barter_good": "leather_tack",
		 "lines": ["Welcome to Tsé-Íí'áh—Pinnacle Rock, northern seat of the twelve free Beast-Rider tribes!", "Three thousand townsfolk hold the three sandstone tiers and six floor terraces, while eighteen bands muster here every monsoon."]},
		{"id": "named_quetzal_wing_commander", "name": "Sky-Marshal · Posted Quetzal East Wing", "people": "beast_riders", "tier": "lancer", "body": "mpfb_female",
		 "pos": Vector3(234.0, 250.05, -14.0), "yaw": -1.57, "barter_good": "silk_cloth",
		 "lines": ["Our Quetzal Wing holds the three eastern sandstone fins overlooking the Dasri caravan trail to Shade.", "Mount any saddled Quetzalcoatlus or Wingclaw Archaeopteryx [E] and soar above the Heart's spires!"]},
		{"id": "named_nightwing_captain", "name": "Dusk-Captain · Posted Nightwing West Wing", "people": "beast_riders", "tier": "stalker", "body": "mpfb_male",
		 "pos": Vector3(-240.0, 250.05, 16.0), "yaw": 1.57, "barter_good": "bone_spears",
		 "lines": ["At sundown our Nightwing giant-bat riders launch off the west cliff roosts toward Port Goto and the Painted-Men march.", "Ride the West Seep Capstan Lift [E] straight down to the cliff spring or climb the Great South Stair."]},
		{"id": "named_deep_root_keeper", "name": "Sanctuary Speaker · The Deep Root Cavern", "people": "beast_riders", "tier": "noble", "body": "mpfb_female",
		 "pos": (layout.get("deep_root_cavern")["center"] as Vector3) + Vector3(0.0, 0.06, 0.0), "yaw": 1.57, "barter_good": "glow_fungus",
		 "lines": ["Beneath the twelve standing stones and stack-fig skylight lies the Deep Root—holiest sanctuary of all five Beast-Rider nature shrines.", "Every clan leaves offerings beside the subterranean rain pool before riding out on dry-season ventures."]},
		{"id": "named_shade_dasri_factor", "name": "Caravan Syndic · Shade Oasis & Dasri Factor", "people": "dasri", "tier": "trade", "body": "mpfb_male",
		 "pos": Vector3(64.0, 250.05, 366.0), "yaw": 3.14, "barter_good": "grain",
		 "lines": ["Our Dasri camel-and-crawler trains march one hundred fifty-six kilometres west from Shade Oasis to trade dates, salt, and grain at Tsé-Íí'áh's South Caravan Market."]},
		{"id": "named_yuni_seep_factor", "name": "Survey-Master · Yuni Seep Lease IV", "people": "yuni", "tier": "trade", "body": "mpfb_female",
		 "pos": (layout.get("geomancer_enclave")["pos"] as Vector3) + Vector3(3.0, 0.05, 3.0), "yaw": 0.0, "barter_good": "lamp_oil",
		 "lines": ["Under Lease IV with the Confederacy, our Shingkha geomancers refine northwest cliff-seep naphtha into clean lamp oil—ten percent royalty to the Crown Hall!"]},
	]

	var c_seats: Array = interiors.get("council_seats")
	for ei: int in range(mini(8, maxi(0, c_seats.size() - 1))):
		var cs_d: Dictionary = c_seats[ei + 1]
		var tk: String = str(cs_d.get("tribe", "wingclaw"))
		named_defs.append({
			"id": "named_council_elder_%d" % ei,
			"name": "Confederacy Speaker · %s Clan" % tk.capitalize(),
			"people": "beast_riders",
			"tier": "noble" if ei % 2 == 0 else "lancer",
			"body": "mpfb_female" if ei % 2 == 1 else "mpfb_male",
			"pos": cs_d["pos"] as Vector3,
			"yaw": float(cs_d["yaw"]),
			"lines": ["All twelve free Beast-Rider tribes keep seats in the Crown Tajug Hall and rock-cut strongrooms round the Garden's Mesa."],
		})

	var lifts_arr: Array = layout.get("lifts")
	for li: int in range(lifts_arr.size()):
		var lf: Dictionary = lifts_arr[li]
		named_defs.append({
			"id": "named_lift_master_%d" % li,
			"name": "Hoist-Master · %s" % str(lf["name"]),
			"people": "beast_riders",
			"tier": "girder_ruin_rigger",
			"body": "mpfb_male" if li % 2 == 0 else "mpfb_female",
			"pos": Vector3(float(lf["x"]) + float(lf["ox"]) * 4.8, float(lf["y0"]), float(lf["z"]) + float(lf["oz"]) * 4.8 + 2.5),
			"yaw": float(lf["a"]),
			"lines": ["Board the roofed capstan cage and press [E]—our counterweighted cliff rails haul riders and freight smoothly up to the +250 m and +305 m rims!"],
		})

	for hi: int in range(layout.get("hamlets").size()):
		var hm: Dictionary = (layout.get("hamlets") as Array)[hi]
		var hp: Vector3 = hm["pos"]
		named_defs.append({
			"id": "named_clearing_reeve_%d" % hi,
			"name": "Clearing Reeve · %s" % str(hm["name"]),
			"people": "beast_riders",
			"tier": "trade",
			"body": "mpfb_female" if hi % 2 == 0 else "mpfb_male",
			"pos": Vector3(hp.x + 3.5, ground_at.call(hp.x + 3.5, hp.z - 3.5), hp.z - 3.5),
			"yaw": 0.4,
			"barter_good": "grain",
			"lines": ["%s counts two hundred twenty-nine homesteaders sending fonio, millet, and dried fruit up the road to Tsé-Íí'áh." % str(hm["name"])],
		})

	var nc_d: Dictionary = layout.get("nomad_campground")
	if not nc_d.is_empty():
		var ep_d: Vector3 = nc_d["envoy_pos"]
		named_defs.append({
			"id": "named_moot_broker",
			"name": "Muster-Herald · Fair Ground & 18-Band Moot",
			"people": "beast_riders",
			"tier": "noble",
			"body": "mpfb_female",
			"pos": ep_d + Vector3(0.0, 0.0, 4.0),
			"yaw": 0.0,
			"barter_good": "cured_hides",
			"lines": ["Eighteen Beast-Rider and Sky-Wing bands hold grounds on the mesa and valley pastures—press [N] for Band Diplomacy or [U] to sound the Confederacy War-Muster!"],
		})

	var berths_arr: Array = layout.get("nomad_berths")
	for bi_e: int in range(mini(12, berths_arr.size())):
		var nb_e: Dictionary = berths_arr[bi_e]
		var inward := -Vector3(nb_e["pos"].x, 0.0, nb_e["pos"].z).normalized()           # (the way the tents look)
		var front: Vector3 = nb_e["pos"] + inward * 6.6
		front.y = ground_at.call(front.x, front.z)
		named_defs.append({
			"id": "named_nomad_envoy_%d" % bi_e,
			"name": "Band Chieftain · %s" % str(nb_e["name"]),
			"people": "beast_riders",
			"tier": "lancer" if bool(nb_e["is_flyer"]) else "trade",
			"body": "mpfb_male" if bi_e % 2 == 0 else "mpfb_female",
			"pos": front,
			"yaw": atan2(inward.x, inward.z),
			"barter_good": "roasted_meat" if not bool(nb_e["is_flyer"]) else "leather_tack",
			"lines": ["Our %s camps at Tsé-Íí'áh in the wet monsoon and ranges out to %s in the dry season!" % [str(nb_e["name"]), str(nb_e["range_target"])]],
		})

	var m_stalls: Array = interiors.get("market_stalls")
	var fill_i: int = 0
	while named_defs.size() < POOL_NAMED and not m_stalls.is_empty():
		var ms: Dictionary = m_stalls[(fill_i * 3) % m_stalls.size()]
		var sp_m: Vector3 = (ms["pos"] as Vector3) - Vector3(sin(float(ms["yaw"])), 0.0, cos(float(ms["yaw"]))) * 0.1   # (between the counter and the shelf)
		sp_m.y = ground_at.call(sp_m.x, sp_m.z)
		var factor_ppl: String = "izani" if fill_i % 4 == 0 else ("dasri" if fill_i % 5 == 1 else "beast_riders")
		named_defs.append({
			"id": "named_market_factor_%02d" % fill_i,
			"name": "Market Factor · Tsé-Íí'áh Crown & Caravan Stalls",
			"people": factor_ppl,
			"tier": "trade",
			"body": "mpfb_female" if fill_i % 2 == 0 else "mpfb_male",
			"pos": sp_m,
			"yaw": float(ms["yaw"]),
			"barter_good": str(ms["good"]),
			"lines": ["Fresh %s from the six irrigated floor terraces, four clearing hamlets, and eighteen ranging bands!" % str(ms["good"]).replace("_", " ")],
		})
		fill_i += 1

	for nd: Dictionary in named_defs:
		var nid_s: String = str(nd["id"])
		var nppl: String = str(nd["people"])
		var nbody: String = str(nd["body"])
		var nsex: String = KSimNames.sex_from_body(nbody)
		var nrank: String = "noble" if (str(nd["tier"]) == "noble" or nid_s.contains("elder") or nid_s.contains("chief") or nid_s.contains("marshal") or nid_s.contains("broker")) else "common"
		var kperson: Dictionary = KSimNames.draw_person("pinnacle_rock", nid_s, nppl, nsex, nrank)
		var raw_title: String = str(nd["name"])
		var role_suffix: String = raw_title.get_slice("·", 1).strip_edges() if raw_title.contains("·") else raw_title
		var full_named: String = "%s · %s" % [str(kperson["typed"]), role_suffix]
		var bed_ref: Dictionary = town_beds[named_npcs.size() % town_beds.size()]
		var ntrade: String = "market" if (nid_s.contains("market") or nid_s.contains("factor") or nid_s.contains("broker")) else ("craft" if nid_s.contains("lift") or nid_s.contains("seep") else "talk")
		var crowd_ppl: String = "izani" if nppl == "izani" else "beast_riders"
		named_npcs.append({
			"id": nid_s,
			"name": full_named,
			"person_name": str(kperson["typed"]),
			"given_name": str(kperson["given"]),
			"name_gloss": str(kperson["gloss"]),
			"name_culture": str(kperson["culture"]),
			"name_key": str(kperson["key"]),
			"people": crowd_ppl,
			"tier": str(nd["tier"]),
			"body": nbody,
			"sex": str(kperson["sex"]),
			"trade_key": ntrade,
			"duty_pos": nd["pos"] as Vector3,
			"duty_yaw": float(nd["yaw"]),
			"bed_pos": bed_ref["pos"] as Vector3,
			"bed_yaw": float(bed_ref["yaw"]),
			"lines": nd["lines"],
			"barter_good": str(nd.get("barter_good", "")),
			"disposition": 50.0,
			"act": "WORK",
			"pos": nd["pos"] as Vector3,
			"yaw": float(nd["yaw"]),
			"moving": false,
			"outdoor": true,
		})
	metrics["named_npcs"] = named_npcs.size()
	var places: KTownPlaces = interiors.get("places")
	_seat_claims = places.hold_posts(named_npcs, seats_reg)
	for beast: Dictionary in fauna_stations.get("mountable_beasts"):
		places.block(beast["home_pos"], beast["home_yaw"], Vector3(4.2, 3.0, 7.6))          # (one stands beside the hall)

	# Build Exact `979` 4-Kin Households (`750` Town = `3,000` pop + `229` Clearings = `916` pop -> `3,916` Total!)
	var ws_all: Array = interiors.get("workstation_slots")
	var town_ws: Array[Dictionary] = []
	var rural_ws_by_site: Dictionary = {}
	for w_v: Variant in ws_all:
		var wd: Dictionary = w_v
		if str(wd.get("zone", "town")) == "rural":
			var ws_sid: String = str(wd.get("site_id", ""))
			if ws_sid != "":
				if not rural_ws_by_site.has(ws_sid):
					rural_ws_by_site[ws_sid] = []
				(rural_ws_by_site[ws_sid] as Array).append(wd)
		else:
			town_ws.append(wd)
	if town_ws.is_empty():
		town_ws.append({"pos": Vector3(192.0, 250.0, -118.0), "trade": "scrap_smith"})

	var hh_size: int = 4
	var n_hh: int = PR_POP_TOTAL / hh_size # 979 households (`0..749` town, `750..978` clearing hamlets)
	var town_hh_cnt: int = 0
	var rural_hh_cnt: int = 0
	for hhi: int in range(n_hh):
		var is_town_hh: bool = (hhi * hh_size) < PR_POP_TOWN
		var b_src: Dictionary = town_beds[hhi % town_beds.size()] if is_town_hh else rural_beds[(hhi - 750) % rural_beds.size()]
		if is_town_hh:
			town_hh_cnt += 1
		else:
			rural_hh_cnt += 1
		households.append({
			"id": "pr_hh_%04d" % hhi,
			"zone": "town" if is_town_hh else "rural",
			"tribe": str(b_src.get("tribe", "wingclaw")),
			"home_pos": b_src["pos"] as Vector3,
			"members": [],
			"father_rec": {},
			"mother_rec": {},
			"pantry": {
				"grain": 1.65,
				"roasted_meat": 1.15,
				"glow_fungus": 0.80,
				"lamp_oil": 0.40,
			},
			"clothes_cond": 0.90,
			"tools_cond": 0.92,
		})

	var hamlets_arr: Array = layout.get("hamlets")
	var town_cnt: int = 0
	var rural_cnt: int = 0
	var izani_cnt: int = 0
	var site_idx: int = 0
	var site_used: int = 0

	for ci: int in range(PR_POP_TOTAL):
		var hhi_c: int = ci / hh_size
		var hh_mem_i: int = ci % hh_size
		var hh_d: Dictionary = households[hhi_c]
		(hh_d["members"] as Array).append(ci)
		var is_town: bool = ci < PR_POP_TOWN
		var shift: int = 2 if (hhi_c % 12 == 11) else (1 if (hhi_c % 4 == 3) else 0)

		var bed_d: Dictionary
		var work_pos: Vector3
		var work_pos_b: Vector3
		var social_pos: Vector3
		var refuge_pos := Vector3(cos(float(ci) * 0.41) * (45.0 + float(ci % 85)), 250.0, -240.0 + sin(float(ci) * 0.41) * 55.0)
		var role_s: String = "Mesa Artisan"
		var trade_key: String = "craft"
		var site_label: String = "Tsé-Íí'áh Mesa Town"
		var ethnic_key: String = "beast_riders"
		var tribe_s: String = "wingclaw"

		if is_town:
			town_cnt += 1
			bed_d = town_beds[ci % town_beds.size()]
			tribe_s = str(bed_d.get("tribe", "wingclaw"))
			# Visiting/assimilated Stranger's Quarter minorities: Dasri (`4%`), Izani (`4%`), Yuni (`2%`)
			if hhi_c % 25 == 0:
				ethnic_key = "dasri"
			elif hhi_c % 25 == 1:
				ethnic_key = "izani"
				izani_cnt += 1
			elif hhi_c % 50 == 2:
				ethnic_key = "yuni"

			if ci % 5 == 0 and not m_stalls.is_empty():
				var ms_c: Dictionary = m_stalls[ci % m_stalls.size()]
				var ma_t: float = float(ci) * 0.85
				work_pos = (ms_c["pos"] as Vector3) + Vector3(cos(ma_t) * 1.6, 0.0, sin(ma_t) * 1.5)
				var ms_b: Dictionary = m_stalls[(ci + 3) % m_stalls.size()]
				work_pos_b = (ms_b["pos"] as Vector3) + Vector3(-1.4, 0.0, 1.4)
				if absf(work_pos_b.y - work_pos.y) > 2.5:
					work_pos_b = work_pos + Vector3(3.2, 0.0, -2.6)
				role_s = "Crown & Caravan Trader"
				trade_key = "market"
			else:
				var tws: Dictionary = town_ws[ci % town_ws.size()]
				var tw_raw: String = str(tws.get("trade", "bough_farmer"))
				var ja: float = float(ci) * 1.17
				var jr: float = 1.4 + float(ci % 3) * 1.2
				work_pos = (tws["pos"] as Vector3) + Vector3(cos(ja) * jr, 0.0, sin(ja) * jr)
				var tws_b: Dictionary = town_ws[(ci + 2) % town_ws.size()]
				work_pos_b = (tws_b["pos"] as Vector3) + Vector3(sin(ja) * 2.0, 0.0, cos(ja) * 2.0)
				if absf(work_pos_b.y - work_pos.y) > 3.5:
					work_pos_b = work_pos + Vector3(cos(ja + 1.9) * 7.5, 0.0, sin(ja + 1.9) * 7.5)
				role_s = ("Terrace Farmer" if work_pos.y < 80.0 else "Mesa " + tw_raw.replace("_", " ").capitalize())
				site_label = "Floor Farm Ring" if work_pos.y < 80.0 else "Tsé-Íí'áh Mesa Town"
				trade_key = "smith" if tw_raw.contains("smith") else ("farm" if (tw_raw.contains("farm") or tw_raw.contains("orchard") or tw_raw.contains("fungus")) else "craft")
			if ci % 6 == 0 and not c_seats.is_empty():
				social_pos = (c_seats[ci % c_seats.size()] as Dictionary)["pos"]
			else:
				social_pos = hall_p + Vector3(cos(float(ci) * 0.63), 0.0, sin(float(ci) * 0.63)) * (24.0 + float(ci % 30))
			social_pos = places.stand(social_pos, _square_floor)
		else:
			rural_cnt += 1
			while site_idx < hamlets_arr.size() - 1 and site_used >= int((hamlets_arr[site_idx] as Dictionary)["pop"]):
				site_idx += 1
				site_used = 0
			site_used += 1
			var hm_s: Dictionary = hamlets_arr[site_idx]
			var hsid: String = str(hm_s["id"])
			site_label = str(hm_s["name"])
			tribe_s = str(hm_s["tribe"])
			if hhi_c >= n_hh - 3:
				ethnic_key = "yuni"
				site_label = "Yuni Geomancer Seep Lease IV"
			var sp_base: Vector3 = (layout.get("geomancer_enclave")["pos"] as Vector3) if ethnic_key == "yuni" else (hm_s["pos"] as Vector3)
			var site_ws_list: Array = rural_ws_by_site.get(hsid, []) as Array
			var h_task: int = site_used % 4
			if ethnic_key == "yuni":
				work_pos = sp_base + Vector3(-4.0, 0.0, 2.0)
				work_pos_b = sp_base + Vector3(5.0, 0.0, -2.0)
				role_s = "Yuni Seep Distiller"
				trade_key = "salvage"
			elif h_task <= 1:
				var side_f: float = -1.0 if (site_used % 2 == 0) else 1.0
				var row_z: float = -4.0 + float((site_used / 2) % 3) * 4.0
				var row_x0: float = lerpf(-5.8, 5.8, MRLayout.hash2_i(ci, 19))
				var row_x1: float = clampf(-row_x0 + 1.5, -6.0, 6.0)
				work_pos = Vector3(sp_base.x + side_f * 44.0 + row_x0, 0.0, sp_base.z - 8.0 + row_z)
				work_pos_b = Vector3(sp_base.x + side_f * 44.0 + row_x1, 0.0, sp_base.z - 8.0 + (-4.0 + float(((site_used / 2) + 1) % 3) * 4.0))
				role_s = "Clearing Fonio & Orchard Farmer"
				trade_key = "farm"
			elif h_task == 2 and not site_ws_list.is_empty():
				var sw_d: Dictionary = site_ws_list[site_used % site_ws_list.size()]
				var sw_tr: String = str(sw_d.get("trade", "granary"))
				work_pos = (sw_d["pos"] as Vector3) + Vector3(1.8, 0.0, 1.5)
				var sw_b: Dictionary = site_ws_list[(site_used + 1) % site_ws_list.size()]
				work_pos_b = (sw_b["pos"] as Vector3) + Vector3(-2.0, 0.0, 1.8)
				role_s = "Clearing " + sw_tr.replace("_", " ").capitalize()
				trade_key = "smith" if sw_tr.contains("smith") else "craft"
			else:
				var kraal_ref: Dictionary = (layout.get("ranches") as Array)[ci % maxi(1, (layout.get("ranches") as Array).size())]
				var kp_r: Vector3 = kraal_ref["pos"]
				work_pos = kp_r + Vector3(lerpf(-9.0, 9.0, MRLayout.hash2_i(ci, 29)), 0.0, 2.0)
				work_pos_b = kp_r + Vector3(lerpf(-7.0, 7.0, MRLayout.hash2_i(ci, 31)), 0.0, -14.0)
				role_s = "Pasture Kraal Herder"
				trade_key = "herd"
			bed_d = rural_beds[(ci - PR_POP_TOWN) % rural_beds.size()]
			work_pos.y = float(layout.call("terrain_h", work_pos.x, work_pos.z))
			work_pos_b.y = float(layout.call("terrain_h", work_pos_b.x, work_pos_b.z))
			social_pos = sp_base + Vector3(lerpf(-9.0, 9.0, MRLayout.hash2_i(ci, 47)), 0.0, lerpf(-8.0, 8.0, MRLayout.hash2_i(ci, 59)))
			social_pos = places.stand(social_pos, ground_at)

		var crowd_people: String = "izani" if ethnic_key == "izani" else "beast_riders"
		var cid_str: String = "pr_cit_%04d" % ci
		var sex_want: String = "m" if hh_mem_i == 0 else ("f" if hh_mem_i == 1 else ("m" if ci % 2 == 0 else "f"))
		var kin_d: Dictionary = {}
		if hh_mem_i >= 2:
			kin_d = KSimNames.make_household_kin(hh_d["father_rec"] as Dictionary, hh_d["mother_rec"] as Dictionary)
		var nrec_c: Dictionary = KSimNames.draw_person("pinnacle_rock", cid_str, ethnic_key, sex_want, "common", kin_d)
		if hh_mem_i == 0:
			hh_d["father_rec"] = nrec_c
		elif hh_mem_i == 1:
			hh_d["mother_rec"] = nrec_c

		citizens.append({
			"id": cid_str,
			"idx": ci,
			"name": str(nrec_c["typed"]),
			"given_name": str(nrec_c["given"]),
			"name_gloss": str(nrec_c["gloss"]),
			"name_culture": str(nrec_c["culture"]),
			"name_key": str(nrec_c["key"]),
			"sex": str(nrec_c["sex"]),
			"body": KSimNames.body_from_sex(str(nrec_c["sex"]), ci),
			"role": role_s,
			"trade_key": trade_key,
			"zone": "town" if is_town else "rural",
			"site_name": site_label,
			"hh_id": hhi_c,
			"people": crowd_people,
			"is_izani": ethnic_key == "izani",
			"tribe": tribe_s,
			"shift": shift,
			"bed_pos": bed_d["pos"] as Vector3,
			"bed_yaw": float(bed_d["yaw"]),
			"work_pos": work_pos,
			"work_pos_b": work_pos_b,
			"social_pos": social_pos,
			"refuge_pos": refuge_pos,
			"pos": work_pos,
			"yaw": atan2(work_pos_b.x - work_pos.x, work_pos_b.z - work_pos.z),
			"act": "WORK",
			"moving": false,
			"outdoor": true,
			"disposition": 38.0 + float(ci % 22),
			"loyalty": 0.86,
			"needs": {
				"eat": 80.0 + float(ci % 16),
				"drink": 82.0 + float(ci % 15),
				"sleep": 80.0 + float(ci % 16),
				"socialize": 76.0 + float(ci % 18),
				"relax": 78.0 + float(ci % 16),
				"contemplate": 75.0 + float(ci % 20),
				"material": 86.0,
			},
			"happiness": 84.0,
		})

	metrics["population"] = citizens.size()
	metrics["town_pop"] = town_cnt
	metrics["rural_pop"] = rural_cnt
	metrics["hamlets_pop"] = rural_cnt
	metrics["ranches_pop"] = 0
	metrics["izani_assimilated_count"] = izani_cnt
	metrics["households"] = households.size()
	metrics["town_households"] = town_hh_cnt
	metrics["rural_households"] = rural_hh_cnt


func build_citizen_selection_data(ci: int) -> Dictionary:
	var d: Dictionary = super.build_citizen_selection_data(ci)
	if d.is_empty():
		return d
	var c: Dictionary = citizens[ci]
	d["badge"] = "TSÉ-ÍÍ'ÁH MESA CITIZEN (3,000)" if str(c["zone"]) == "town" else "CLEARING HAMLET HOMESTEADER (916)"
	d["heat"] = {
		"value": 0.14,
		"label": "Savanna-Hyperjungle Mesa",
		"air_c": 29.0,
		"felt_c": 30.0,
		"where": "Tsé-Íí'áh (-1,287 m, 1.879 atm)",
	}
	return d


func build_selection_status_at(world_pos: Vector3) -> Dictionary:
	var d: Dictionary = super.build_selection_status_at(world_pos)
	if not d.is_empty() and str(d.get("badge", "")) == "GÖRDAR NOTABLE":
		d["badge"] = "TSÉ-ÍÍ'ÁH NOTABLE"
		d["subtitle"] = "Tsé-Íí'áh Northern Confederacy Seat & 18-Band Moot"
	return d
