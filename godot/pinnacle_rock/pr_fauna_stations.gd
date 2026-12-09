extends "res://girder/gi_fauna_stations.gd"
## Live Rigged Beast-Rider Fauna & `10` Interactive `[E]` `KratorHeroStationRig` Mechanical Stations
## for Godot-Native Pinnacle Rock (`Tsé-Íí'áh`):
##   - `4` Longcrawler Lift Capstan Rigs (`br_mav_baobab_crawler_capstan_rig`) + `4` Yoked Draught Millipedes
##   - `4` Pinnacle Rock Flyer Cliff-Roost Crane Hoists (`br_pinnacle_cliff_roost_hoist_rig`) on the N/E/W Fin Roost Rings!
##   - `1` Twin-Bellows Hearth Rig (`valapo_twin_bellows_iron_hearth_rig`) + `1` Ropewalk Rig (`fg_blakhed_ropewalk_twister_jack_rig`)
##   - `40` Grounded & Soaring Flying Mounts across the Wingclaw, Quetzal & Nightwing Fin Roosts (`+1.45 m` bat perch lift!)
##   - `6` Silk-Grove / Cliff Spiders + Mountable Flying & Ground Steeds on BOTH Main Mesa (`+250 m`) and Fair Ground (`+28.4 m`)!


func _spawn_hero_stations(layout: RefCounted, stations_root: Node3D) -> void:
	stations.clear()
	var placements: Array[Dictionary] = []

	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var cap: Vector3 = lf["capstan"]
		placements.append({
			"id": "br_mav_baobab_crawler_capstan_rig",
			"pos": cap,
			"yaw": atan2(-float(lf["ox"]), -float(lf["oz"])),
			"landmark": "%s Capstan Yard" % str(lf["name"]),
		})

	var plats_arr: Array = layout.get("plats")
	for pi: int in range(mini(4, plats_arr.size())):
		var dp: Dictionary = plats_arr[pi]
		placements.append({
			"id": "br_pinnacle_cliff_roost_hoist_rig",
			"pos": Vector3(float(dp["x"]), float(dp["y"]), float(dp["z"]) - 16.5),
			"yaw": PI,
			"landmark": "%s Cliff-Roost Crane Hoist" % str(dp["name"]),
		})

	placements.append({
		"id": "valapo_twin_bellows_iron_hearth_rig",
		"pos": Vector3(184.0, 250.0, -118.0),
		"yaw": -PI * 0.5,
		"landmark": "Tsé-Íí'áh East Trades Twin-Bellows Forge",
	})
	placements.append({
		"id": "fg_blakhed_ropewalk_twister_jack_rig",
		"pos": Vector3(204.0, 250.0, 118.0),
		"yaw": -PI * 0.5,
		"landmark": "Tsé-Íí'áh Cliff-Hawser Ropewalk",
	})

	for pd: Dictionary in placements:
		var xf := Transform3D(Basis(Vector3.UP, float(pd["yaw"])), pd["pos"] as Vector3)
		var rig: Node3D = KratorHeroStationRig.make(str(pd["id"]), xf)
		if rig != null:
			rig.set_meta("landmark", str(pd["landmark"]))
			stations_root.add_child(rig)
			stations.append(rig)
	stats["hero_stations_spawned"] = stations.size()


func _spawn_tower_spiders(layout: RefCounted, fauna_root: Node3D) -> void:
	climbing_spiders.clear()
	var spider_grp := Node3D.new()
	spider_grp.name = "CliffAndSilkGroveSpiders"
	fauna_root.add_child(spider_grp)

	var fins_arr: Array = layout.get("rim_fins")
	for si: int in range(mini(6, fins_arr.size())):
		var fn: Dictionary = fins_arr[si]
		var tack: Array = ["Slot_Tack_SilkWeaver"] if (si % 2 == 0) else ["Slot_Tack_VenomPack"]
		var rec: Dictionary = spawner.spawn_fauna("br_giant_spider", tack)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		spider_grp.add_child(root)
		var sg_face: float = 1.0 if float(fn["x"]) >= 0.0 else -1.0
		climbing_spiders.append({
			"rec": rec,
			"root": root,
			"x": float(fn["x"]) + sg_face * 5.8,
			"z": float(fn["z"]),
			"out_x": sg_face,
			"y_min": 254.0,
			"y_max": 250.0 + float(fn["H"]) * 0.85,
			"u": fposmod(float(si) * 0.27 + 0.15, 1.0),
			"dir": 1.0 if (si % 2 == 0) else -1.0,
			"pause_t": 0.0,
		})
	stats["spiders_spawned"] = climbing_spiders.size()


func _spawn_town_beasts(layout: RefCounted, fauna_root: Node3D) -> void:
	ground_beasts.clear()
	mountable_beasts.clear()
	var grp := Node3D.new()
	grp.name = "PinnacleTownAndMesaBeasts"
	fauna_root.add_child(grp)

	var specs: Array[Dictionary] = []
	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var cap: Vector3 = lf["capstan"]
		specs.append({"sp": "br_draught_millipede", "tack": ["Slot_Tack_CapstanYoke"], "x": cap.x + 4.5, "y_fixed": cap.y + 0.02, "z": cap.z, "yaw": 0.0, "mountable": false, "flying": false})

	# Mountable Flying & Ground Steeds on Main Mesa (`+250 m`: Crown, Wingclaw, Quetzal, Nightwing & Caravan Market)
	specs.append({"sp": "br_quetzalcoatlus",         "tack": ["Slot_Tack_MavParamount"],  "x":  34.0, "y_fixed": 250.02, "z": -242.0, "yaw": PI,    "mountable": true, "flying": true})
	specs.append({"sp": "br_wingclaw_archaeopteryx", "tack": ["Slot_Tack_PinnacleLance"], "x":  18.0, "y_fixed": 250.02, "z": -372.0, "yaw": 0.0,   "mountable": true, "flying": true})
	specs.append({"sp": "br_quetzalcoatlus",         "tack": ["Slot_Tack_SkyScout"],      "x": 228.0, "y_fixed": 250.02, "z":  -10.0, "yaw": -1.57, "mountable": true, "flying": true})
	specs.append({"sp": "br_nightwing_bat",          "tack": ["Slot_Tack_CaveHarness"],   "x":-228.0, "y_fixed": 251.45, "z":   42.0, "yaw": 1.57,  "mountable": true, "flying": true})
	specs.append({"sp": "br_ridge_raptor",           "tack": ["Slot_Tack_ThreeClawWar"],  "x":  78.0, "y_fixed": 250.02, "z":  348.0, "yaw": PI,    "mountable": true, "flying": false})
	specs.append({"sp": "br_threehorn_tricorn",      "tack": ["Slot_Tack_BatteringProw"], "x":  36.0, "y_fixed": 250.02, "z":  348.0, "yaw": PI,    "mountable": true, "flying": false})

	# Mountable Flying & Ground Steeds at the South Stair Fair Ground (`(0, 28.4, 622)`) & Dragonfly Pond!
	specs.append({"sp": "br_wingclaw_archaeopteryx", "tack": ["Slot_Tack_PinnacleLance"], "x":  16.0, "z": 626.0, "yaw": PI,   "mountable": true, "flying": true})
	specs.append({"sp": "br_giant_dragonfly",        "tack": ["Slot_Tack_ReedSkimmer"],   "x": -16.0, "z": 626.0, "yaw": PI,   "mountable": true, "flying": true})
	specs.append({"sp": "br_ridge_raptor",           "tack": ["Slot_Tack_ThreeClawWar"],  "x":  24.0, "z": 634.0, "yaw": PI,   "mountable": true, "flying": false})
	specs.append({"sp": "br_staghorn_beetle",        "tack": ["Slot_Tack_ChitinSaddle"],  "x": -24.0, "z": 634.0, "yaw": PI,   "mountable": true, "flying": false})

	for si_g: int in range(specs.size()):
		var sd: Dictionary = specs[si_g]
		var rec: Dictionary = spawner.spawn_fauna(str(sd["sp"]), sd["tack"] as Array)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		var bx: float = float(sd["x"])
		var bz: float = float(sd["z"])
		var is_fixed_deck: bool = sd.has("y_fixed")
		var by: float = float(sd["y_fixed"]) if is_fixed_deck else float(layout.call("terrain_h", bx, bz))
		root.position = Vector3(bx, by, bz)
		root.rotation = _aligned_ground_rot(layout, bx, bz, float(sd["yaw"])) if not is_fixed_deck else Vector3(0.0, float(sd["yaw"]), 0.0)
		grp.add_child(root)

		var entry := {
			"rec": rec,
			"root": root,
			"species": str(sd["sp"]),
			"flying": bool(sd.get("flying", false)),
			"fixed_deck": is_fixed_deck,
			"home_pos": root.position,
			"home_yaw": float(sd["yaw"]),
			"phase": float(si_g) * 1.73,
			"mountable": bool(sd["mountable"]),
			"ridden": false,
		}
		ground_beasts.append(entry)
		if bool(sd["mountable"]):
			mountable_beasts.append(entry)
	stats["ground_beasts_spawned"] = ground_beasts.size()
	_layout_ref = layout
