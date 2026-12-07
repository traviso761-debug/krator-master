extends "res://girder/gi_nomad_camp.gd"
## Reconciled Full-Embodied `18`-Band Seasonal Beast-Rider & Aerial Flyer-Wing Simulation
## for Godot-Native Pinnacle Rock (`Tsé-Íí'áh` — Northern Confederacy Seat & War-Muster Benchmark!):
##   - **`9` Upper Mesa Band Berths (`+250 m`)**:
##       - `3` Aerial Flyer-Only Wings (`Wingclaw` N, `Quetzal` E, `Nightwing` W) gliding in with
##         **visible seated 3D riders**, landing at cliff roost hangar bays, dismounting, and walking
##         to their mesa camp for **staged setup (`brazier -> main tent -> side tent -> cargo`)** & takedown!
##       - `6` Upper Clan Moots (`Threehorn`, `Hardshell`, `Staghorn`, `Longcrawler`, `Raptor`, `Tiger`)
##   - **`9` Lower Thorn-Hedged Pasture Berths (`+28 m` valley floor)**:
##       - `6` Lower Clan Pasture Bands + `Mammoth` South Paddock + `Silk-Spider` NE Grove + `Dragonfly` SE Pond Wing!
##   - Mix of **Rooted** Pinnacle clan bands and **Inter-Hub** dry-season venture bands (`Mav's Refuge`, `Girder`,
##     `Talon`, `Fort Kreia`, `Shade/Dasri`, `Coyote Canyon`, `Port Goto` & `Nusidi`).
##   - `[U]` Confederacy War-Muster recalls all `18/18` bands simultaneously; `[N]` opens Band Diplomacy & Barter HUD!


func _build_migratory_band_berths(_nc: Dictionary) -> void:
	slots.clear()
	var tent_city := KratorMultikitCity.new("res://data/kits", "tents")
	var berths: Array = layout.get("nomad_berths")

	var tack_by_sp := {
		"br_wingclaw_archaeopteryx": ["Slot_Tack_PinnacleLance"],
		"br_quetzalcoatlus":         ["Slot_Tack_SkyScout"],
		"br_nightwing_bat":          ["Slot_Tack_CaveHarness"],
		"br_giant_dragonfly":        ["Slot_Tack_ReedSkimmer"],
		"br_threehorn_tricorn":      ["Slot_Tack_BatteringProw"],
		"br_hardshell_glyptodont":   ["Slot_Tack_BreakerBarding"],
		"br_staghorn_beetle":        ["Slot_Tack_ChitinSaddle"],
		"br_draught_millipede":      ["Slot_Tack_LongcrawlerPanniers"],
		"br_ridge_raptor":           ["Slot_Tack_ThreeClawWar"],
		"br_arena_tiger":            ["Slot_Tack_SabreProwler"],
		"br_jungle_mammoth":         ["Slot_Tack_TimberHaul"],
	}
	var offer_goods: Array[String] = ["roasted_meat", "cured_hides", "silk_cloth", "leather_tack", "glow_fungus", "grain", "dried_fish", "cordage", "lamp_oil"]
	var want_goods: Array[String] = ["bone_spears", "scrap_iron", "grain", "cordage", "leather_tack", "fungus_ale"]

	for i: int in range(berths.size()):
		var nb: Dictionary = berths[i]
		var is_flyer: bool = bool(nb["is_flyer"])
		var is_upper: bool = str(nb["tier"]) == "upper"
		var p_pos: Vector3 = nb["pos"]
		var p_yaw: float = atan2(-p_pos.x, -p_pos.z)
		var sp_s: String = str(nb["beast"])
		var tack_a: Array = tack_by_sp.get(sp_s, ["Slot_Tack_ChitinSaddle"])

		var bspec := {
			"id": str(nb["id"]),
			"name": str(nb["name"]),
			"archetype": str(nb["archetype"]),
			"home_hub": "pinnacle_rock" if str(nb["archetype"]) == "rooted" else "beast_rider_confederacy",
			"range_target": str(nb["range_target"]),
			"faction_id": "beast_rider_confederacy",
			"culture_pack": "beast_riders",
			"tent_main": "tents:tn-yurt-l" if (i % 3 == 0) else ("tents:tn-cone-l" if not is_flyer else "tents:tn-cone-m"),
			"tent_side": "tents:tn-cone-s" if (i % 2 == 0) else "tents:tn-bell-s",
			"beast": sp_s,
			"tack": tack_a,
			"offer_good": offer_goods[i % offer_goods.size()],
			"want_good": want_goods[i % want_goods.size()],
			"envoy_title": "Band-Chieftain %s" % str(nb["tribe"]).capitalize(),
			"berth_kind": "canopy_flyer" if is_flyer else "moot_ground",
		}

		var sroot := Node3D.new()
		sroot.name = "PinnacleBandBerth_%02d" % i
		add_child(sroot)

		var th := Node3D.new(); th.name = "BandPitchedTents"; sroot.add_child(th)
		var brazier_n: Node3D = _make_camp_brazier(th, p_pos + Vector3(sin(p_yaw) * 3.1, 0.02, cos(p_yaw) * 3.1))
		var ch := Node3D.new(); ch.name = "BandCargoStack"
		ch.position = p_pos + Vector3(cos(p_yaw) * 4.2 + sin(p_yaw) * 2.0, 0.03, -sin(p_yaw) * 4.2 + cos(p_yaw) * 2.0)
		ch.rotation.y = p_yaw
		sroot.add_child(ch)

		var frec: Dictionary = fauna_stations.call("spawn_convoy_beast", sp_s, tack_a) if fauna_stations != null else {}
		var broot: Node3D = frec.get("root", null) as Node3D
		var rider_list: Array = []
		if broot != null:
			sroot.add_child(broot)
			if is_flyer:
				var r_fig: Node3D = MavsRefugeNomadCamp._attach_flyer_rider_fig(broot, sp_s, "beast_riders", 120 + i)
				if r_fig != null:
					rider_list.append(r_fig)

		# Mix of pitched (`12`), arriving in sky/trail (`3` -> triggers live disembark + staged camp setup!), and away (`3`)!
		var init_st: String = "pitched"
		var init_pr: float = 1.0
		if i in [1, 2, 12]:
			init_st = "arriving"
			init_pr = 0.86 if is_flyer else 0.65
		elif i in [7, 14, 16]:
			init_st = "away"
			init_pr = 0.0

		var mkt_p: Vector3 = _market_dest(i)
		if is_flyer:
			var bay_p: Vector3 = nb["hangar_pos"]
			var out_v := Vector3(bay_p.x, 0.0, bay_p.z).normalized()
			if out_v.length_squared() < 0.01:
				out_v = Vector3(1.0, 0.0, 0.0)
			var lip_p: Vector3 = bay_p + out_v * 6.5
			var sky_entry: Vector3 = lip_p + out_v * 420.0 + Vector3(0.0, 56.0, 45.0)
			var sd_f := {
				"pad_idx": slots.size(),
				"berth_kind": "canopy_flyer",
				"berth_label": "%s (%s)" % [str(nb["name"]), "+250 m Mesa Wing" if is_upper else "Floor Pond Wing"],
				"pad_pos": p_pos,
				"pad_yaw": p_yaw,
				"mount_tether_pos": bay_p,
				"hangar_bay_pos": bay_p,
				"hangar_lip_pos": lip_p,
				"hangar_out_v": out_v,
				"sky_entry_pos": sky_entry,
				"market_pos": mkt_p,
				"approach_len": sky_entry.distance_to(lip_p),
				"band": bspec,
				"state": init_st,
				"progress": init_pr,
				"stay_min_left": 240.0 + float(i) * 18.0,
				"away_min_left": 95.0,
				"trade_cd_min": 35.0 + float(i) * 6.0,
				"offer_stock_kg": 34.0,
				"slot_root": sroot,
				"tent_holder": th,
				"brazier_node": brazier_n,
				"main_tent_node": null,
				"side_tent_node": null,
				"cargo_holder": ch,
				"tent_city": tent_city,
				"beast_recs": [frec] if not frec.is_empty() else [],
				"beast_roots": [broot] if broot != null else [],
				"rider_nodes": rider_list,
				"envoy_npc_idx": -1,
			}
			slots.append(sd_f)
			_rebuild_slot_tents_and_cargo(sd_f)
			if sim_layer != null:
				sim_layer.call("register_nomad_band_unit", int(sd_f["pad_idx"]), bspec, p_pos, p_yaw, bay_p, mkt_p, init_st == "pitched")
		else:
			var tether_p: Vector3 = nb["hangar_pos"] if is_upper else Vector3(p_pos.x - 7.5, p_pos.y, p_pos.z + 4.5)
			var edge_dir: Vector2 = Vector2(p_pos.x, p_pos.z).normalized()
			if edge_dir.length_squared() < 0.01:
				edge_dir = Vector2(0.0, 1.0)
			var start_2d: Vector2 = (Vector2(tether_p.x, tether_p.z) - edge_dir * 32.0) if is_upper else (Vector2(p_pos.x, p_pos.z) + edge_dir * 320.0)
			var mid_2d: Vector2 = start_2d.lerp(Vector2(p_pos.x, p_pos.z), 0.5)
			var app_poly := PackedVector2Array([start_2d, mid_2d, Vector2(p_pos.x, p_pos.z)])
			var app_cum := PackedFloat32Array([0.0, start_2d.distance_to(mid_2d), start_2d.distance_to(mid_2d) + mid_2d.distance_to(Vector2(p_pos.x, p_pos.z))])
			var sd_g := {
				"pad_idx": slots.size(),
				"berth_kind": "moot_ground",
				"berth_label": "%s (%s)" % [str(nb["name"]), "+250 m Mesa Ground" if is_upper else "Thorn-Hedged Pasture"],
				"pad_pos": p_pos,
				"pad_yaw": p_yaw,
				"mount_tether_pos": tether_p,
				"hangar_bay_pos": tether_p,
				"hangar_lip_pos": tether_p + Vector3(edge_dir.x, 0.0, edge_dir.y) * 4.0,
				"hangar_out_v": Vector3(edge_dir.x, 0.0, edge_dir.y),
				"sky_entry_pos": tether_p + Vector3(edge_dir.x * 38.0, 0.0, edge_dir.y * 38.0),
				"market_pos": mkt_p,
				"approach_poly": app_poly,
				"approach_cum": app_cum,
				"approach_len": maxf(12.0, app_cum[app_cum.size() - 1]),
				"band": bspec,
				"state": init_st,
				"progress": init_pr,
				"stay_min_left": 250.0 + float(i) * 16.0,
				"away_min_left": 100.0,
				"trade_cd_min": 32.0 + float(i) * 7.0,
				"offer_stock_kg": 38.0,
				"slot_root": sroot,
				"tent_holder": th,
				"brazier_node": brazier_n,
				"main_tent_node": null,
				"side_tent_node": null,
				"cargo_holder": ch,
				"tent_city": tent_city,
				"beast_recs": [frec] if not frec.is_empty() else [],
				"beast_roots": [broot] if broot != null else [],
				"rider_nodes": [],
				"envoy_npc_idx": -1,
			}
			slots.append(sd_g)
			_rebuild_slot_tents_and_cargo(sd_g)
			if sim_layer != null:
				sim_layer.call("register_nomad_band_unit", int(sd_g["pad_idx"]), bspec, p_pos, p_yaw, tether_p, mkt_p, init_st == "pitched")

	if sim_layer != null:
		var named_arr: Array = sim_layer.get("named_npcs")
		for ni: int in range(named_arr.size()):
			var nd: Dictionary = named_arr[ni]
			if str(nd.get("id", "")).begins_with("named_nomad_envoy_"):
				var pidx: int = int(str(nd["id"]).trim_prefix("named_nomad_envoy_"))
				if pidx >= 0 and pidx < slots.size():
					slots[pidx]["envoy_npc_idx"] = ni
		_update_band_positions_and_poses(0.0)
