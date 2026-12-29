class_name MavsRefugeFaunaStations
extends RefCounted
## Live Rigged Beast Rider Fauna (`13` Canon Species from `beast_riders_mounts_rigged.glb` via `KratorCaravanSpawner`),
## Roost-to-Soar Flyer State Machine (Diurnal Quetzal/Wingclaw/Dragonfly + Nocturnal/Eclipse Nightwing Bats),
## Trunk-Climbing Giant Spiders on `The Silk Loft`, Corralled/Caged Ground Beasts, and `9` Interactive `[E]`
## `KratorHeroStationRig` Mechanical Stations for Godot-Native Mav's Refuge.

const KBeast := preload("res://krator/kbeast.gd")

var spawner: KratorCaravanSpawner = null
var stations: Array[Node3D] = []
var flyers: Array[Dictionary] = []
var climbing_spiders: Array[Dictionary] = []
var ground_beasts: Array[Dictionary] = []
var mountable_beasts: Array[Dictionary] = [] # Exposed to `mr_party_mode.gd` for player/party mounting!

var stats: Dictionary = {
	"flyers_spawned": 0,
	"spiders_spawned": 0,
	"ground_beasts_spawned": 0,
	"hero_stations_spawned": 0,
}


func build_all(
	layout: MavsRefugeLayout,
	fauna_root: Node3D,
	stations_root: Node3D
) -> void:
	spawner = KratorCaravanSpawner.new()
	spawner.name = "FaunaSpawnerHelper"
	fauna_root.add_child(spawner)

	_spawn_hero_stations(layout, stations_root)
	_spawn_canopy_flyers(layout, fauna_root)
	_spawn_climbing_spiders(layout, fauna_root)
	_spawn_ground_beasts(layout, fauna_root)


func spawn_convoy_beast(species_key: String, active_slots: Array) -> Dictionary:
	if spawner == null:
		return {}
	return spawner.spawn_fauna(species_key, active_slots)


func animate_external_beast(rec: Dictionary, dt: float, move_speed: float) -> void:
	if rec.is_empty():
		return
	var clip_nm: String = str(rec.get("move_clip", "")) if move_speed > 0.05 else str(rec.get("idle_clip", ""))
	if clip_nm != "":
		_advance_fauna_anim(rec, clip_nm, dt if dt > 0.0 else 0.016, 10.0)


func try_interact_station(viewer_pos: Vector3, forward_xz: Vector2, hud: Node = null) -> Dictionary:
	var rig: Node3D = KratorHeroStationRig.find_nearest_interactable(stations, viewer_pos, 4.6, forward_xz)
	if rig != null and rig.has_method("trigger_interaction"):
		return rig.call("trigger_interaction", hud) as Dictionary
	return {}


func nearest_station_prompt(viewer_pos: Vector3, forward_xz: Vector2) -> String:
	var rig: Node3D = KratorHeroStationRig.find_nearest_interactable(stations, viewer_pos, 4.6, forward_xz)
	if rig != null and "prompt" in rig:
		return "[E] " + str(rig.get("prompt"))
	return ""


# ---------------------------------------------------------------------------
# 1. Nine Interactive `[E]` Hero Mechanical Stations (`KratorHeroStationRig`)
# ---------------------------------------------------------------------------
func _spawn_hero_stations(layout: MavsRefugeLayout, stations_root: Node3D) -> void:
	stations.clear()
	var placements: Array[Dictionary] = []

	# 3 Hollow-Baobab Longcrawler Capstan Rigs at the 3 Gate Yards
	for lf: Dictionary in layout.lifts:
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var la: float = float(lf["a"])
		var fwd := Vector2(cos(la), sin(la))
		var cp2: Vector2 = Vector2(lx, lz) + fwd * 11.5
		placements.append({
			"id": "br_mav_baobab_crawler_capstan_rig",
			"pos": Vector3(cp2.x, layout.terrain_h(cp2.x, cp2.y), cp2.y),
			"yaw": atan2(-fwd.x, -fwd.y),
			"landmark": "%s Capstan Yard" % str(lf["name"]),
		})

	# 2 Giant Spider-Silk Reeling Frames in `The Silk Loft` (Main Deck & Lower Web Vault L1)
	if layout.plat_by_name.has("The Silk Loft"):
		var sl: Dictionary = layout.plat_by_name["The Silk Loft"]
		var sl_x: float = float(sl["x"])
		var sl_z: float = float(sl["z"])
		var sl_y: float = float(sl["y"])
		var r_deck: float = float(sl["rt"]) + 6.5
		placements.append({
			"id": "br_silk_loft_giant_reel_rig",
			"pos": Vector3(sl_x + r_deck, sl_y, sl_z),
			"yaw": -PI * 0.5,
			"landmark": "Silk Loft Master Reeling Hall",
		})
		var lv1: Dictionary = (sl["levels"] as Array)[1]
		var r_v1: float = 0.5 * (float(lv1["Rin"]) + float(lv1["Rout"]) - float(lv1["gw"]))
		placements.append({
			"id": "br_silk_loft_giant_reel_rig",
			"pos": Vector3(sl_x, float(lv1["y"]), sl_z + r_v1),
			"yaw": PI,
			"landmark": "Silk Loft Web Reeling Vault",
		})

	# 2 Flyer Cliff-Roost Crane Hoists (`The Rookery` Top Deck Rim & `Mav's Crown` Hangar Lip)
	if layout.plat_by_name.has("The Rookery"):
		var rk: Dictionary = layout.plat_by_name["The Rookery"]
		var rk_r: float = float(rk["R"]) - 3.4
		placements.append({
			"id": "br_pinnacle_cliff_roost_hoist_rig",
			"pos": Vector3(float(rk["x"]), float(rk["y"]), float(rk["z"]) + rk_r),
			"yaw": 0.0,
			"landmark": "The Rookery Saddle & Prey Hoist",
		})
	var cr: Dictionary = layout.crown_plat
	var cr_levels: Array = cr["levels"]
	var cr_hangar: Dictionary = cr_levels[cr_levels.size() - 1]
	var h_r: float = float(cr_hangar["Rout"]) - 2.6
	placements.append({
		"id": "br_pinnacle_cliff_roost_hoist_rig",
		"pos": Vector3(float(cr["x"]) + h_r, float(cr_hangar["y"]), float(cr["z"])),
		"yaw": PI * 0.5,
		"landmark": "Mav's Crown Royal Hangar Hoist",
	})

	# 2 Yuni Geomancer Licensed Oil Rigs inside `yuni.oil.mavs` (`(-1060, -110)`)
	var ge: Dictionary = layout.geomancer_enclave
	if not ge.is_empty():
		var gp: Vector3 = ge["pos"]
		placements.append({
			"id": "locus_pumpjack_walking_beam_rig",
			"pos": Vector3(gp.x - 38.0, layout.terrain_h(gp.x - 38.0, gp.z - 16.0), gp.z - 16.0),
			"yaw": 0.35,
			"landmark": "Yuni Oil Lease IV Pumpjack",
		})
		placements.append({
			"id": "locus_fractional_cracking_retort_rig",
			"pos": Vector3(gp.x + 6.0, layout.terrain_h(gp.x + 6.0, gp.z + 8.0), gp.z + 8.0),
			"yaw": -0.25,
			"landmark": "Yuni Oil Lease IV Lamp-Kerosene Retort",
		})

	for pd: Dictionary in placements:
		var sid: String = str(pd["id"])
		var xf := Transform3D(Basis(Vector3.UP, float(pd["yaw"])), pd["pos"] as Vector3)
		var rig: Node3D = KratorHeroStationRig.make(sid, xf)
		if rig != null:
			rig.set_meta("landmark", str(pd["landmark"]))
			stations_root.add_child(rig)
			stations.append(rig)
	stats["hero_stations_spawned"] = stations.size()


# ---------------------------------------------------------------------------
# 2. Roosting & Soaring Flying Mounts (`48` Live Flyers Across `layout.roosts`)
# ---------------------------------------------------------------------------
func _spawn_canopy_flyers(layout: MavsRefugeLayout, fauna_root: Node3D) -> void:
	flyers.clear()
	if layout.roosts.is_empty():
		return

	var flyers_grp := Node3D.new()
	flyers_grp.name = "CanopyFlyingMounts"
	fauna_root.add_child(flyers_grp)

	var total_roosts: int = layout.roosts.size()
	var want_flyers: int = mini(48, total_roosts)
	var step_idx: int = maxi(1, int(floorf(float(total_roosts) / float(want_flyers))))

	for fi: int in range(want_flyers):
		var rst: Dictionary = layout.roosts[(fi * step_idx) % total_roosts]
		var r_tribe: String = str(rst.get("tribe", "wingclaw"))
		var is_big: bool = bool(rst.get("big", false))

		var sp_key: String = "br_wingclaw_archaeopteryx"
		var tack: Array = ["Slot_Tack_PinnacleLance"]
		var nocturnal: bool = false
		if fi == 0 or (is_big and fi % 3 == 0) or r_tribe == "quetzal":
			sp_key = "br_quetzalcoatlus"
			tack = ["Slot_Tack_MavParamount"] if fi == 0 else ["Slot_Tack_SkyScout"]
		elif r_tribe == "nightwing" or (fi % 6 == 4):
			sp_key = "br_nightwing_bat"
			tack = ["Slot_Tack_CaveHarness"]
			nocturnal = true
		elif r_tribe == "dragonfly" or (fi % 5 == 2):
			sp_key = "br_giant_dragonfly"
			tack = ["Slot_Tack_ReedSkimmer"]

		var rec: Dictionary = spawner.spawn_fauna(sp_key, tack)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		flyers_grp.add_child(root)

		var out_v := Vector3(float(rst["ox"]), 0.0, float(rst["oz"])).normalized()
		var bay_deck := Vector3(float(rst["x"]), float(rst["y"]) + 0.02, float(rst["z"])) - out_v * 1.45
		var perch_y_off: float = 1.45 if sp_key == "br_nightwing_bat" else 0.0
		var bay_pos: Vector3 = bay_deck + Vector3(0.0, perch_y_off, 0.0)
		var lip_pos: Vector3 = Vector3(float(rst["x"]), float(rst["y"]) + 0.06, float(rst["z"])) + out_v * (float(rst["lip_l"]) - 0.55)
		var plat_d: Dictionary = layout.plats[int(rst["plat_id"])]
		var is_rookery_plat: bool = str(plat_d.get("name", "")) == "The Rookery"
		var orbit_c := Vector3(float(plat_d["x"]), float(plat_d["y"]) + 42.0 + float(fi % 5) * 9.5, float(plat_d["z"]))
		if sp_key == "br_giant_dragonfly" and fi % 2 == 0 and not is_rookery_plat:
			orbit_c = Vector3(lerpf(-420.0, 540.0, float(fi) / float(want_flyers)), 26.0 + float(fi % 4) * 5.0, 0.0)
		var orbit_r: float = float(plat_d["R"]) + 48.0 + float(fi % 7) * 14.0

		var init_flying: bool = (not nocturnal) and ((fi % 3 == 0) if is_rookery_plat else (fi % 2 == 0))
		var init_state: String = "soar" if init_flying else "perched"
		root.position = bay_pos
		root.rotation = Vector3(0.0, atan2(out_v.x, out_v.z), 0.0)

		flyers.append({
			"rec": rec,
			"root": root,
			"species": sp_key,
			"nocturnal": nocturnal,
			"bay_pos": bay_pos,
			"lip_pos": lip_pos,
			"out_v": out_v,
			"orbit_c": orbit_c,
			"orbit_r": orbit_r,
			"orbit_dir": 1.0 if (fi % 2 == 0) else -1.0,
			"orbit_ang": float(fi) * 0.83,
			"speed": 16.5 if sp_key == "br_giant_dragonfly" else (14.5 if sp_key == "br_quetzalcoatlus" else 12.8),
			"state": init_state,
			"state_t": (float(fi % 5) * 1.8) if init_flying else (-18.0 - float(fi % 9) * 3.5),
			"call_phase": float(fi) * 1.97,
		})
	stats["flyers_spawned"] = flyers.size()


# ---------------------------------------------------------------------------
# 3. Trunk- & Bough-Climbing Giant Spiders (`14` on `The Silk Loft`)
# ---------------------------------------------------------------------------
func _spawn_climbing_spiders(layout: MavsRefugeLayout, fauna_root: Node3D) -> void:
	climbing_spiders.clear()
	var spider_grp := Node3D.new()
	spider_grp.name = "SilkLoftClimbingSpiders"
	fauna_root.add_child(spider_grp)

	var silk_tree: Dictionary = layout.trees[7] # Tree 7 = The Silk Loft Prism Gum
	var sl_plat: Dictionary = layout.plat_by_name["The Silk Loft"]
	var y_low_min: float = float(silk_tree["y0"]) + 8.0
	var y_low_max: float = float(sl_plat["yBottom"]) - 6.0
	var y_top_min: float = float(sl_plat["y"]) + 2.2
	var y_top_max: float = float(sl_plat["y"]) + 34.0

	for si: int in range(14):
		var tack: Array = ["Slot_Tack_SilkWeaver"] if (si % 2 == 0) else ["Slot_Tack_VenomPack"]
		var rec: Dictionary = spawner.spawn_fauna("br_giant_spider", tack)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		spider_grp.add_child(root)

		# First 6 spiders patrol the upper Prism Gum trunk & web canopy right above The Silk Loft deck!
		var upper_band: bool = si < 6
		var b_ang: float = (-0.25 + float(si) * 0.34) if upper_band else (float(si - 6) / 8.0 * TAU)
		climbing_spiders.append({
			"rec": rec,
			"root": root,
			"tree": silk_tree,
			"y_min": y_top_min if upper_band else y_low_min,
			"y_max": y_top_max if upper_band else y_low_max,
			"u": fposmod(float(si) * 0.17 + 0.12, 1.0),
			"dir": 1.0 if (si % 2 == 0) else -1.0,
			"base_ang": b_ang,
			"pause_t": 0.0,
		})
	stats["spiders_spawned"] = climbing_spiders.size()


# ---------------------------------------------------------------------------
# 4. Corralled, Tethered & Caged Ground Beasts (`26` Across Precincts & Camps)
# ---------------------------------------------------------------------------
func _spawn_ground_beasts(layout: MavsRefugeLayout, fauna_root: Node3D) -> void:
	ground_beasts.clear()
	mountable_beasts.clear()
	var grp := Node3D.new()
	grp.name = "GroundTribalBeasts"
	fauna_root.add_child(grp)

	var specs: Array[Dictionary] = []

	# 3 Capstan-Yoked Longcrawlers at the 3 Baobab Lift Yards
	for lf: Dictionary in layout.lifts:
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var la: float = float(lf["a"])
		var fwd := Vector2(cos(la), sin(la))
		var side := Vector2(-fwd.y, fwd.x)
		var p2: Vector2 = Vector2(lx, lz) + fwd * 14.5 + side * 5.2
		specs.append({"sp": "br_draught_millipede", "tack": ["Slot_Tack_CapstanYoke"], "x": p2.x, "z": p2.y, "yaw": la, "mountable": false})

	# South-Root Mount Yard (`(65, 450)`): Mountable Ground Steeds + Saddled Flying Mounts (`Quetzalcoatlus` & `Wingclaw`)!
	for ri: int in range(3):
		specs.append({"sp": "br_ridge_raptor", "tack": ["Slot_Tack_ThreeClawWar"], "x": 46.0 + float(ri) * 5.5, "z": 434.0, "yaw": 0.25, "mountable": true, "flying": false})
	for bi: int in range(3):
		specs.append({"sp": "br_staghorn_beetle", "tack": ["Slot_Tack_ChitinSaddle"], "x": 78.0 + float(bi) * 6.0, "z": 434.0, "yaw": -0.25, "mountable": true, "flying": false})
	specs.append({"sp": "br_threehorn_tricorn", "tack": ["Slot_Tack_BatteringProw"], "x": 65.0, "z": 456.0, "yaw": PI, "mountable": true, "flying": false})
	specs.append({"sp": "br_quetzalcoatlus", "tack": ["Slot_Tack_SkyScout"], "x": 54.0, "z": 448.0, "yaw": PI, "mountable": true, "flying": true})
	specs.append({"sp": "br_wingclaw_archaeopteryx", "tack": ["Slot_Tack_PinnacleLance"], "x": 76.0, "z": 448.0, "yaw": PI, "mountable": true, "flying": true})
	if layout.plat_by_name.has("The Rookery"):
		var rk_p: Dictionary = layout.plat_by_name["The Rookery"]
		specs.append({"sp": "br_quetzalcoatlus", "tack": ["Slot_Tack_MavParamount"], "x": float(rk_p["x"]) + 10.0, "y_fixed": float(rk_p["y"]) + 0.02, "z": float(rk_p["z"]) + 10.0, "yaw": 0.6, "mountable": true, "flying": true})
	if layout.plat_by_name.has("Mav's Crown"):
		var mc_p: Dictionary = layout.plat_by_name["Mav's Crown"]
		var mc_lv: Array = mc_p["levels"]
		var mc_hy: float = float((mc_lv[mc_lv.size() - 1] as Dictionary)["y"])
		specs.append({"sp": "br_quetzalcoatlus", "tack": ["Slot_Tack_MavParamount"], "x": float(mc_p["x"]) + 18.0, "y_fixed": mc_hy + 0.02, "z": float(mc_p["z"]), "yaw": PI * 0.5, "mountable": true, "flying": true})
		specs.append({"sp": "br_quetzalcoatlus", "tack": ["Slot_Tack_SkyScout"], "x": float(mc_p["x"]) + float(mc_p["rt"]) + 15.0, "y_fixed": float(mc_p["y"]) + 0.02, "z": float(mc_p["z"]) + 14.0, "yaw": PI * 0.75, "mountable": true, "flying": true})

	# River Landing (`x ~ 120`): Caged Arena Tigers (`Slot_Cage_CauldronWild`) + Loyalist Land Crabs!
	var nq: Vector2 = layout.ferry_crossing["north_quay"]
	specs.append({"sp": "br_arena_tiger", "tack": ["Slot_Cage_CauldronWild"], "x": nq.x - 10.0, "z": nq.y - 24.0, "yaw": 0.4, "mountable": false})
	specs.append({"sp": "br_arena_tiger", "tack": ["Slot_Cage_CauldronWild"], "x": nq.x - 4.0,  "z": nq.y - 24.0, "yaw": -0.3, "mountable": false})
	specs.append({"sp": "br_loyalist_land_crab", "tack": ["Slot_Tack_LoyalistShellSaddle"], "x": nq.x + 8.0, "z": nq.y - 8.0, "yaw": PI, "mountable": true})
	specs.append({"sp": "br_loyalist_land_crab", "tack": ["Slot_Tack_LoyalistShellSaddle"], "x": nq.x + 14.0,"z": nq.y - 9.0, "yaw": 2.6, "mountable": false})

	# Cataract East Works (`(440, -135)`): Hardshell Glyptodonts & Mill Mammoth
	specs.append({"sp": "br_hardshell_glyptodont", "tack": ["Slot_Tack_BreakerBarding"], "x": 424.0, "z": -122.0, "yaw": 0.6, "mountable": false})
	specs.append({"sp": "br_hardshell_glyptodont", "tack": ["Slot_Tack_BreakerBarding"], "x": 432.0, "z": -120.0, "yaw": 0.2, "mountable": false})
	specs.append({"sp": "br_jungle_mammoth", "tack": ["Slot_Tack_TimberHaul"], "x": 458.0, "z": -126.0, "yaw": -0.5, "mountable": false})

	# 4 Seasonal `KCAMP` Clan Grounds (`Lǫtł'oolar`, `Łiikhon`, `Araptar/Taagar`, `Mamuł`)
	for camp: Dictionary in layout.clan_camps:
		var cp: Vector3 = camp["pos"]
		var msp: String = str(camp["mount_species"])
		var mtack: Array = ["Slot_Tack_LongcrawlerPanniers"]
		if msp == "br_threehorn_tricorn":
			mtack = ["Slot_Tack_BatteringProw"]
		elif msp == "br_ridge_raptor":
			mtack = ["Slot_Tack_ThreeClawWar"]
		elif msp == "br_jungle_mammoth":
			mtack = ["Slot_Tack_WarHowdah"]
		for k_m: int in range(2):
			var ma: float = float(k_m) * 1.2 - 0.6
			specs.append({
				"sp": msp,
				"tack": mtack,
				"x": cp.x + cos(ma) * 12.5,
				"z": cp.z + sin(ma) * 12.5,
				"yaw": ma + PI,
				"mountable": msp in ["br_ridge_raptor", "br_threehorn_tricorn"],
			})
		if str(camp["id"]) == "camp_raptor_tiger_band":
			specs.append({"sp": "br_arena_tiger", "tack": ["Slot_Tack_SabreProwler"], "x": cp.x - 10.0, "z": cp.z + 8.0, "yaw": 0.8, "mountable": true})

	for si_g: int in range(specs.size()):
		var sd: Dictionary = specs[si_g]
		var rec: Dictionary = spawner.spawn_fauna(str(sd["sp"]), sd["tack"] as Array)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		var bx: float = float(sd["x"])
		var bz: float = float(sd["z"])
		var is_fixed_deck: bool = sd.has("y_fixed")
		var by: float = float(sd["y_fixed"]) if is_fixed_deck else layout.terrain_h(bx, bz)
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
			"phase": float(si_g) * 1.67,
			"mountable": bool(sd["mountable"]),
			"ridden": false,
		}
		ground_beasts.append(entry)
		if bool(sd["mountable"]):
			mountable_beasts.append(entry)

	stats["ground_beasts_spawned"] = ground_beasts.size()
	_layout_ref = layout


var _layout_ref: MavsRefugeLayout = null


static func _aligned_ground_rot(layout: MavsRefugeLayout, x: float, z: float, yaw_r: float) -> Vector3:
	if layout == null:
		return Vector3(0.0, yaw_r, 0.0)
	var fwd := Vector2(sin(yaw_r), cos(yaw_r))
	var rgt := Vector2(cos(yaw_r), -sin(yaw_r))
	var hf: float = layout.terrain_h(x + fwd.x * 1.1, z + fwd.y * 1.1)
	var hb: float = layout.terrain_h(x - fwd.x * 1.1, z - fwd.y * 1.1)
	var hr: float = layout.terrain_h(x + rgt.x * 0.8, z + rgt.y * 0.8)
	var hl: float = layout.terrain_h(x - rgt.x * 0.8, z - rgt.y * 0.8)
	return Vector3(clampf(-atan2(hf - hb, 2.2), -0.28, 0.28), yaw_r, clampf(atan2(hl - hr, 1.6), -0.22, 0.22))


# ---------------------------------------------------------------------------
# 5. Per-Frame Animation & Roost/Climb State Machines (Distance-Throttled!)
# ---------------------------------------------------------------------------
var _anim_frame_ctr: int = 0


func step_all(dt: float, cam_pos: Vector3, sun_alt_rad: float, eclipse_factor: float = 0.0) -> void:
	_anim_frame_ctr += 1
	var is_dark: bool = (sun_alt_rad < 0.08) or (eclipse_factor > 0.55)
	_step_flyers(dt, cam_pos, is_dark)
	_step_spiders(dt, cam_pos)
	_step_ground_beasts(dt, cam_pos)


func _advance_fauna_anim(rec: Dictionary, clip_want: String, dt: float, dist_m: float) -> void:
	if dist_m > 240.0:
		return
	var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
	if ap == null or not is_instance_valid(ap):
		return
	if str(rec.get("current_clip", "")) != clip_want and clip_want != "" and ap.has_animation(clip_want):
		ap.play(clip_want, 0.22)
		rec["current_clip"] = clip_want
	elif not ap.is_playing() and clip_want != "" and ap.has_animation(clip_want):
		ap.play(clip_want)
		rec["current_clip"] = clip_want
	if dist_m > 95.0:
		if (_anim_frame_ctr + (ap.get_instance_id() & 0x7FFF)) % 4 != 0:
			return
		ap.advance(dt * 4.0)
		return
	ap.advance(dt)


func _step_flyers(dt: float, cam_pos: Vector3, is_dark: bool) -> void:
	for fl: Dictionary in flyers:
		if bool(fl.get("ridden", false)):
			continue
		var root: Node3D = fl["root"]
		if root == null or not is_instance_valid(root):
			continue
		var rec: Dictionary = fl["rec"]
		var ap_fl: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
		var has_flap: bool = ap_fl != null and ap_fl.has_animation("fly_flap")
		var has_call: bool = ap_fl != null and ap_fl.has_animation("call")
		var nocturnal: bool = bool(fl["nocturnal"])
		var want_active: bool = is_dark if nocturnal else (not is_dark)
		var st_s: String = str(fl["state"])
		var st_t: float = float(fl["state_t"]) + dt
		fl["state_t"] = st_t
		var cph: float = float(fl.get("call_phase", 0.0)) + dt * 0.35
		fl["call_phase"] = cph

		var bay_p: Vector3 = fl["bay_pos"]
		var lip_p: Vector3 = fl["lip_pos"]
		var out_v: Vector3 = fl["out_v"]
		var clip_use: String = str(rec["idle_clip"])

		match st_s:
			"perched":
				root.position = bay_p
				var look_j: float = sin(cph * 0.7) * 0.16 if str(fl["species"]) != "br_nightwing_bat" else 0.0
				root.rotation = Vector3(0.0, atan2(out_v.x, out_v.z) + look_j, 0.0)
				if has_call and sin(cph * 0.9) > 0.87 and str(fl["species"]) != "br_nightwing_bat":
					clip_use = "call"
				if want_active and st_t > 8.0:
					fl["state"] = "walk_out"
					fl["state_t"] = 0.0
			"walk_out":
				clip_use = "fly_flap" if has_flap else str(rec["move_clip"])
				var u_o: float = clampf(st_t / 1.5, 0.0, 1.0)
				root.position = bay_p.lerp(lip_p, u_o) + Vector3(0.0, sin(u_o * PI * 0.5) * 1.4, 0.0)
				root.rotation = Vector3(-0.14 * u_o, atan2(out_v.x, out_v.z), 0.0)
				if u_o >= 1.0:
					fl["state"] = "soar"
					fl["state_t"] = 0.0
					var oc: Vector3 = fl["orbit_c"]
					fl["orbit_ang"] = atan2(lip_p.z - oc.z, lip_p.x - oc.x)
			"soar":
				var oc2: Vector3 = fl["orbit_c"]
				var orad: float = float(fl["orbit_r"])
				var odir: float = float(fl["orbit_dir"])
				var spd: float = float(fl["speed"])
				var ang: float = float(fl["orbit_ang"]) + odir * (spd / maxf(25.0, orad)) * dt
				fl["orbit_ang"] = ang
				var climb_v: float = cos(ang * 2.0)
				clip_use = ("fly_flap" if (has_flap and climb_v > 0.18) else str(rec["move_clip"]))
				var bob_y: float = sin(ang * 2.0) * 5.5
				var target_p := Vector3(oc2.x + cos(ang) * orad, oc2.y + bob_y, oc2.z + sin(ang) * orad)
				var blend_k: float = clampf(st_t / 3.5, 0.0, 1.0)
				root.position = root.position.lerp(target_p, minf(1.0, dt * (1.5 + blend_k * 3.5)))
				var tang := Vector3(-sin(ang) * odir, climb_v * 0.08, cos(ang) * odir).normalized()
				root.rotation = Vector3(-tang.y * 0.45, atan2(tang.x, tang.z), -odir * 0.24)
				if (not want_active and st_t > 6.0) or st_t > 44.0:
					fl["state"] = "approach"
					fl["state_t"] = 0.0
					fl["approach_from"] = root.position
			"approach":
				var from_p: Vector3 = fl.get("approach_from", lip_p + out_v * 30.0 + Vector3(0, 12, 0))
				var u_a: float = clampf(st_t / 4.2, 0.0, 1.0)
				clip_use = ("fly_flap" if (has_flap and u_a > 0.62) else str(rec["move_clip"]))
				var sm_u: float = u_a * u_a * (3.0 - 2.0 * u_a)
				var prev_p: Vector3 = root.position
				root.position = from_p.lerp(bay_p, sm_u) + Vector3(0.0, sin(u_a * PI) * 3.8, 0.0)
				var vel: Vector3 = root.position - prev_p
				if vel.length_squared() > 1e-5:
					var flare_pitch: float = lerpf(0.08, -0.18, clampf((u_a - 0.6) / 0.4, 0.0, 1.0))
					root.rotation = Vector3(flare_pitch, atan2(vel.x, vel.z), 0.0)
				if u_a >= 1.0:
					fl["state"] = "perched"
					fl["state_t"] = 0.0
					root.position = bay_p
					root.rotation = Vector3(0.0, atan2(out_v.x, out_v.z), 0.0)
			"walk_in":
				fl["state"] = "perched"
				fl["state_t"] = 0.0

		var d_cam: float = root.position.distance_to(cam_pos)
		_advance_fauna_anim(rec, clip_use, dt, d_cam)


func _step_spiders(dt: float, cam_pos: Vector3) -> void:
	for sp_d: Dictionary in climbing_spiders:
		var root: Node3D = sp_d["root"]
		if root == null or not is_instance_valid(root):
			continue
		var rec: Dictionary = sp_d["rec"]
		var tr: Dictionary = sp_d["tree"]
		var y_min: float = float(sp_d["y_min"])
		var y_max: float = float(sp_d["y_max"])
		var u: float = float(sp_d["u"])
		var dir_f: float = float(sp_d["dir"])
		var pause_t: float = float(sp_d["pause_t"])

		var clip_use: String = str(rec["move_clip"])
		if pause_t > 0.0:
			sp_d["pause_t"] = pause_t - dt
			clip_use = str(rec["idle_clip"])
		else:
			u += dir_f * (2.4 / maxf(10.0, y_max - y_min)) * dt
			if u >= 1.0:
				u = 1.0
				sp_d["dir"] = -1.0
				sp_d["pause_t"] = 3.0
			elif u <= 0.0:
				u = 0.0
				sp_d["dir"] = 1.0
				sp_d["pause_t"] = 3.0
			sp_d["u"] = u

		var cur_y: float = lerpf(y_min, y_max, u)
		var ang: float = float(sp_d["base_ang"]) + u * 1.8
		var rad: float = MavsRefugeLayout.trunk_r(tr, cur_y) + 0.12
		var radial_out := Vector3(cos(ang), 0.08, sin(ang)).normalized()
		var climb_fwd: Vector3 = (Vector3(0.0, dir_f, 0.0) + Vector3(-sin(ang), 0.0, cos(ang)) * (0.28 * dir_f)).normalized()
		var side_x: Vector3 = radial_out.cross(climb_fwd).normalized()
		climb_fwd = side_x.cross(radial_out).normalized()

		var pos := Vector3(float(tr["x"]) + cos(ang) * rad, cur_y, float(tr["z"]) + sin(ang) * rad)
		root.global_transform = Transform3D(Basis(side_x, radial_out, climb_fwd), pos)
		_advance_fauna_anim(rec, clip_use, dt, pos.distance_to(cam_pos))


func _step_ground_beasts(dt: float, cam_pos: Vector3) -> void:
	for gb: Dictionary in ground_beasts:
		if bool(gb.get("ridden", false)):
			continue
		var root: Node3D = gb["root"]
		if root == null or not is_instance_valid(root):
			continue
		var d_cam: float = root.position.distance_to(cam_pos)
		if d_cam > 240.0:
			continue
		var rec: Dictionary = gb["rec"]
		var ph: float = float(gb.get("phase", 0.0)) + dt * 0.28
		gb["phase"] = ph
		var is_fly_m: bool = bool(gb.get("flying", false))
		var is_mount: bool = bool(gb.get("mountable", false))
		var caged_tiger: bool = str(gb["species"]).contains("tiger") and not is_mount
		if is_fly_m or bool(gb.get("fixed_deck", false)) or caged_tiger:
			var clip_g: String = str(rec["idle_clip"])
			if is_fly_m:
				var ap_f: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
				if sin(ph * 0.85) > 0.86 and ap_f != null and ap_f.has_animation("call"):
					clip_g = "call"
				root.rotation.y = float(gb["home_yaw"]) + sin(ph * 0.6) * 0.12
			else:
				var hyaw: float = float(gb["home_yaw"]) + sin(ph * 0.55) * 0.14
				root.rotation = _aligned_ground_rot(_layout_ref, root.position.x, root.position.z, hyaw)
			_advance_fauna_anim(rec, clip_g, dt, d_cam)
			continue
		# Ground beasts amble & graze about their home pen via KBeast (clear of neighbouring beasts, sloped to terrain)
		var hp: Vector3 = gb["home_pos"]
		var here := Vector2(root.position.x, root.position.z)
		if not (gb.get("bm_p") is Vector2) or (gb["bm_p"] as Vector2).distance_to(here) > 1.5:
			KBeast.place(gb, here, root.rotation.y)
		var others: Array = []
		for gb2: Dictionary in ground_beasts:
			if gb2 != gb and not bool(gb2.get("fixed_deck", false)) and is_instance_valid(gb2["root"]):
				var p2_o: Vector3 = (gb2["root"] as Node3D).position
				if p2_o.distance_to(hp) < 28.0:
					others.append(Vector2(p2_o.x, p2_o.z))
		var blen: float = KBeast.length_of(str(gb["species"]))
		var hx: float = maxf(1.8, (3.2 if is_mount else 5.0) - blen * 0.25)
		var hz: float = maxf(1.6, (2.8 if is_mount else 4.2) - blen * 0.25)
		var r: Dictionary = KBeast.graze(gb, {"c": Vector2(hp.x, hp.z), "hx": hx, "hz": hz}, others, dt,
			KBeast.amble_ms(rec), {"id": "%s_%d" % [gb["species"], int(roundf(float(gb.get("home_yaw", 0.0)) * 100.0 + hp.x))], "len": blen})
		var bp: Vector2 = r["pos"]
		root.position = Vector3(bp.x, _layout_ref.terrain_h(bp.x, bp.y) if _layout_ref != null else root.position.y, bp.y)
		root.rotation = KBeast.lie(_layout_ref, bp, float(r["yaw"]), blen)
		var ap_g: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
		if not bool(r["moving"]) and sin(ph * 1.1) > 0.89 and ap_g != null and ap_g.has_animation("rear_roar"):
			_advance_fauna_anim(rec, "rear_roar", dt, d_cam)
		else:
			KBeast.legs(rec, float(r["v"]), dt)
