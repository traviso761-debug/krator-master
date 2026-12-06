class_name GirderFaunaStations
extends RefCounted
## Live Rigged Beast-Rider Fauna & `10` Interactive `[E]` `KratorHeroStationRig` Mechanical Stations
## for Godot-Native Girder (`Gördar`):
##   - `4` Longcrawler Lift Capstan Rigs (`br_mav_baobab_crawler_capstan_rig`) + `4` Yoked Draught Millipedes at the 4 Tower Lifts
##   - `4` Sky-Roost Rim Salvage & Saddle Crane Hoists (`br_pinnacle_cliff_roost_hoist_rig`) on the 4 `+180.2 m` Sky-Roost Decks
##   - `1` Twin-Bellows Scrap-Iron Hearth Rig (`valapo_twin_bellows_iron_hearth_rig`) at Gördar Scrap-Iron Forge
##   - `1` Liana & Hawser Ropewalk Twister-Jack Rig (`fg_blakhed_ropewalk_twister_jack_rig`) at the Ropewalk
##   - `40` Roosting & Soaring Flying Mounts across the 4 Cantilevered Sky-Roost Decks (`Quetzalcoatlus`, `Archaeopteryx`,
##     `Nightwing Bat`, `Giant Dragonfly`) + `8` Tower-Overgrowth Climbing Giant Spiders + Town Mountable Steeds!

var spawner: KratorCaravanSpawner = null
var stations: Array[Node3D] = []
var flyers: Array[Dictionary] = []
var climbing_spiders: Array[Dictionary] = []
var ground_beasts: Array[Dictionary] = []
var mountable_beasts: Array[Dictionary] = []
var _anim_frame_ctr: int = 0

var stats: Dictionary = {
	"hero_stations_spawned": 0,
	"flyers_spawned": 0,
	"spiders_spawned": 0,
	"ground_beasts_spawned": 0,
}


func build_all(layout: RefCounted, fauna_root: Node3D, stations_root: Node3D) -> void:
	spawner = KratorCaravanSpawner.new()
	spawner.name = "GirderFaunaSpawner"
	fauna_root.add_child(spawner)

	_spawn_hero_stations(layout, stations_root)
	_spawn_sky_roost_flyers(layout, fauna_root)
	_spawn_tower_spiders(layout, fauna_root)
	_spawn_town_beasts(layout, fauna_root)


func spawn_convoy_beast(species_key: String, active_slots: Array) -> Dictionary:
	if spawner == null:
		return {}
	return spawner.spawn_fauna(species_key, active_slots)


func animate_external_beast(rec: Dictionary, dt: float, move_speed: float) -> void:
	if rec.is_empty():
		return
	var clip_nm: String = str(rec.get("move_clip", "")) if move_speed > 0.05 else str(rec.get("idle_clip", ""))
	if clip_nm != "":
		_advance_fauna_anim(rec, clip_nm, dt if dt > 0.0 else 0.016, 12.0)


func try_interact_station(viewer_pos: Vector3, forward_xz: Vector2, hud: Node = null) -> Dictionary:
	var rig: Node3D = KratorHeroStationRig.find_nearest_interactable(stations, viewer_pos, 4.8, forward_xz)
	if rig != null and rig.has_method("trigger_interaction"):
		return rig.call("trigger_interaction", hud) as Dictionary
	return {}


func nearest_station_prompt(viewer_pos: Vector3, forward_xz: Vector2) -> String:
	var rig: Node3D = KratorHeroStationRig.find_nearest_interactable(stations, viewer_pos, 4.8, forward_xz)
	if rig != null and "prompt" in rig:
		return "[E] " + str(rig.get("prompt"))
	return ""


func _spawn_hero_stations(layout: RefCounted, stations_root: Node3D) -> void:
	stations.clear()
	var placements: Array[Dictionary] = []

	# 4 Longcrawler Lift Capstan Rigs at the 4 Tower Capstan Yards
	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var cap: Vector3 = lf["capstan"]
		placements.append({
			"id": "br_mav_baobab_crawler_capstan_rig",
			"pos": cap,
			"yaw": atan2(-float(lf["ox"]), 0.0),
			"landmark": "%s Yard" % str(lf["name"]),
		})

	# 4 Sky-Roost Rim Salvage & Saddle Crane Hoists on the 4 `+180.2 m` Cantilevered Decks
	for dp_v: Variant in layout.get("plats"):
		var dp: Dictionary = dp_v
		var dx: float = float(dp["x"])
		var dy: float = float(dp["y"])
		var dz: float = float(dp["z"])
		var half_d: float = float(dp["half"]) - 2.4
		var sg_z: float = signf(dz) if absf(dz) > 1.0 else 1.0
		placements.append({
			"id": "br_pinnacle_cliff_roost_hoist_rig",
			"pos": Vector3(dx, dy, dz + sg_z * half_d),
			"yaw": 0.0 if sg_z > 0.0 else PI,
			"landmark": "%s Rim Hoist" % str(dp["name"]),
		})

	# Twin-Bellows Scrap-Iron Hearth Rig at `civic_smithy` (`(-124, 34.6, -32)`) + Ropewalk Twister Jack at `civic_ropewalk`
	placements.append({
		"id": "valapo_twin_bellows_iron_hearth_rig",
		"pos": Vector3(-116.5, 34.6, -32.0),
		"yaw": PI * 0.5,
		"landmark": "Gördar Scrap-Iron Twin-Bellows Forge",
	})
	placements.append({
		"id": "fg_blakhed_ropewalk_twister_jack_rig",
		"pos": Vector3(-111.5, 34.6, -106.0),
		"yaw": PI * 0.75,
		"landmark": "Gördar Liana & Hawser Ropewalk",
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


func _spawn_sky_roost_flyers(layout: RefCounted, fauna_root: Node3D) -> void:
	flyers.clear()
	var roosts_arr: Array = layout.get("roosts")
	var plats_arr: Array = layout.get("plats")
	if roosts_arr.is_empty():
		return

	var flyers_grp := Node3D.new()
	flyers_grp.name = "SkyRoostFlyingMounts"
	fauna_root.add_child(flyers_grp)

	var total_r: int = roosts_arr.size()
	var want_f: int = mini(40, total_r)
	var step_r: int = maxi(1, int(floorf(float(total_r) / float(want_f))))

	for fi: int in range(want_f):
		var rst: Dictionary = roosts_arr[(fi * step_r) % total_r]
		var pid: int = int(rst["plat_id"])
		var plat_d: Dictionary = plats_arr[pid]
		var r_tribe: String = str(plat_d.get("tribe", "wingclaw"))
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
		elif fi % 5 == 2:
			sp_key = "br_giant_dragonfly"
			tack = ["Slot_Tack_ReedSkimmer"]

		var rec: Dictionary = spawner.spawn_fauna(sp_key, tack)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		flyers_grp.add_child(root)

		var out_v := Vector3(float(rst["ox"]), 0.0, float(rst["oz"])).normalized()
		var bay_pos := Vector3(float(rst["x"]), float(rst["y"]) + 0.05, float(rst["z"]))
		var lip_pos: Vector3 = bay_pos + out_v * (float(rst["lip_l"]) - 0.35)
		var orbit_c := Vector3(float(plat_d["x"]), float(plat_d["y"]) + 34.0 + float(fi % 5) * 8.5, float(plat_d["z"]))
		var orbit_r: float = float(plat_d["half"]) + 42.0 + float(fi % 6) * 14.0

		var init_flying: bool = (not nocturnal) and (fi % 3 == 0)
		var perch_spot: Vector3 = (lip_pos - out_v * 0.45) if (fi % 2 == 0) else (bay_pos - out_v * 1.4)
		root.position = perch_spot
		root.rotation.y = atan2(out_v.x, out_v.z)

		flyers.append({
			"rec": rec,
			"root": root,
			"species": sp_key,
			"nocturnal": nocturnal,
			"bay_pos": perch_spot,
			"lip_pos": lip_pos,
			"out_v": out_v,
			"orbit_c": orbit_c,
			"orbit_r": orbit_r,
			"orbit_dir": 1.0 if (fi % 2 == 0) else -1.0,
			"orbit_ang": float(fi) * 0.87,
			"speed": 16.0 if sp_key == "br_giant_dragonfly" else (14.2 if sp_key == "br_quetzalcoatlus" else 12.6),
			"state": "soar" if init_flying else "perched",
			"state_t": (float(fi % 5) * 1.8) if init_flying else (-16.0 - float(fi % 8) * 3.2),
		})
	stats["flyers_spawned"] = flyers.size()


func _spawn_tower_spiders(layout: RefCounted, fauna_root: Node3D) -> void:
	climbing_spiders.clear()
	var spider_grp := Node3D.new()
	spider_grp.name = "TowerOvergrowthSpiders"
	fauna_root.add_child(spider_grp)

	var towers_arr: Array = layout.get("towers")
	for si: int in range(8):
		var tw: Dictionary = towers_arr[si % towers_arr.size()]
		var tack: Array = ["Slot_Tack_SilkWeaver"] if (si % 2 == 0) else ["Slot_Tack_VenomPack"]
		var rec: Dictionary = spawner.spawn_fauna("br_giant_spider", tack)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		spider_grp.add_child(root)
		var sg_face: float = 1.0 if (si < 4) else -1.0
		var col_x: float = float(tw["x"]) + sg_face * 24.15
		var col_z: float = float(tw["z"]) + (-8.0 if (si % 2 == 0) else 8.0)
		climbing_spiders.append({
			"rec": rec,
			"root": root,
			"x": col_x,
			"z": col_z,
			"out_x": sg_face,
			"y_min": 68.0,
			"y_max": 152.0,
			"u": fposmod(float(si) * 0.23 + 0.15, 1.0),
			"dir": 1.0 if (si % 2 == 0) else -1.0,
			"pause_t": 0.0,
		})
	stats["spiders_spawned"] = climbing_spiders.size()


func _spawn_town_beasts(layout: RefCounted, fauna_root: Node3D) -> void:
	ground_beasts.clear()
	mountable_beasts.clear()
	var grp := Node3D.new()
	grp.name = "TownRefugeBeasts"
	fauna_root.add_child(grp)

	var specs: Array[Dictionary] = []
	# 4 Capstan-Yoked Longcrawlers at the 4 Tower Lift Capstan Yards
	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var cap: Vector3 = lf["capstan"]
		specs.append({"sp": "br_draught_millipede", "tack": ["Slot_Tack_CapstanYoke"], "x": cap.x + float(lf["ox"]) * 4.5, "z": cap.z + 3.8, "yaw": atan2(0.0, float(lf["ox"])), "mountable": false})

	# Mountable Steeds outside Sky-Riders' Caravanserai Inn & South Gate Yard (`(34, 138)` .. `(18, 186)`)
	specs.append({"sp": "br_ridge_raptor",     "tack": ["Slot_Tack_ThreeClawWar"],   "x": 28.0,  "z": 140.0, "yaw": PI,   "mountable": true})
	specs.append({"sp": "br_ridge_raptor",     "tack": ["Slot_Tack_ThreeClawWar"],   "x": 34.0,  "z": 140.0, "yaw": PI,   "mountable": true})
	specs.append({"sp": "br_staghorn_beetle",  "tack": ["Slot_Tack_ChitinSaddle"],   "x": 40.0,  "z": 140.0, "yaw": PI,   "mountable": true})
	specs.append({"sp": "br_threehorn_tricorn","tack": ["Slot_Tack_BatteringProw"],  "x": -18.0, "z": 182.0, "yaw": 0.25, "mountable": true})
	specs.append({"sp": "br_jungle_mammoth",   "tack": ["Slot_Tack_TimberHaul"],     "x": -132.0,"z": -18.0, "yaw": 1.2,  "mountable": false})

	for sd: Dictionary in specs:
		var rec: Dictionary = spawner.spawn_fauna(str(sd["sp"]), sd["tack"] as Array)
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		var bx: float = float(sd["x"])
		var bz: float = float(sd["z"])
		var by: float = float(layout.call("terrain_h", bx, bz))
		root.position = Vector3(bx, by, bz)
		root.rotation.y = float(sd["yaw"])
		grp.add_child(root)

		var entry := {
			"rec": rec,
			"root": root,
			"species": str(sd["sp"]),
			"home_pos": root.position,
			"home_yaw": float(sd["yaw"]),
			"ridden": false,
		}
		ground_beasts.append(entry)
		if bool(sd["mountable"]):
			mountable_beasts.append(entry)
	stats["ground_beasts_spawned"] = ground_beasts.size()


func step_all(dt: float, cam_pos: Vector3, sun_alt_rad: float, eclipse_factor: float = 0.0) -> void:
	_anim_frame_ctr += 1
	var is_dark: bool = (sun_alt_rad < 0.08) or (eclipse_factor > 0.55)
	_step_flyers(dt, cam_pos, is_dark)
	_step_spiders(dt, cam_pos)
	for gb: Dictionary in ground_beasts:
		if bool(gb.get("ridden", false)):
			continue
		var root: Node3D = gb["root"]
		if root == null or not is_instance_valid(root):
			continue
		var rec: Dictionary = gb["rec"]
		_advance_fauna_anim(rec, str(rec["idle_clip"]), dt, root.position.distance_to(cam_pos))


func _advance_fauna_anim(rec: Dictionary, clip_want: String, dt: float, dist_m: float) -> void:
	if dist_m > 240.0:
		return
	var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
	if ap == null or not is_instance_valid(ap):
		return
	if str(rec.get("current_clip", "")) != clip_want and clip_want != "" and ap.has_animation(clip_want):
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
		var root: Node3D = fl["root"]
		if root == null or not is_instance_valid(root):
			continue
		var rec: Dictionary = fl["rec"]
		var nocturnal: bool = bool(fl["nocturnal"])
		var want_active: bool = is_dark if nocturnal else (not is_dark)
		var st_s: String = str(fl["state"])
		var st_t: float = float(fl["state_t"]) + dt
		fl["state_t"] = st_t

		var bay_p: Vector3 = fl["bay_pos"]
		var lip_p: Vector3 = fl["lip_pos"]
		var out_v: Vector3 = fl["out_v"]
		var clip_use: String = str(rec["idle_clip"])

		match st_s:
			"perched":
				root.position = bay_p
				root.rotation = Vector3(0.0, atan2(out_v.x, out_v.z), 0.0)
				if want_active and st_t > 8.0:
					fl["state"] = "walk_out"
					fl["state_t"] = 0.0
			"walk_out":
				clip_use = str(rec["move_clip"])
				var u_o: float = clampf(st_t / 1.8, 0.0, 1.0)
				root.position = bay_p.lerp(lip_p, u_o)
				root.rotation = Vector3(0.0, atan2(out_v.x, out_v.z), 0.0)
				if u_o >= 1.0:
					fl["state"] = "soar"
					fl["state_t"] = 0.0
					var oc: Vector3 = fl["orbit_c"]
					fl["orbit_ang"] = atan2(lip_p.z - oc.z, lip_p.x - oc.x)
			"soar":
				clip_use = str(rec["move_clip"])
				var oc2: Vector3 = fl["orbit_c"]
				var orad: float = float(fl["orbit_r"])
				var odir: float = float(fl["orbit_dir"])
				var spd: float = float(fl["speed"])
				var ang: float = float(fl["orbit_ang"]) + odir * (spd / maxf(25.0, orad)) * dt
				fl["orbit_ang"] = ang
				var bob_y: float = sin(ang * 2.0) * 5.0
				var target_p := Vector3(oc2.x + cos(ang) * orad, oc2.y + bob_y, oc2.z + sin(ang) * orad)
				var blend_k: float = clampf(st_t / 3.5, 0.0, 1.0)
				root.position = root.position.lerp(target_p, minf(1.0, dt * (1.5 + blend_k * 3.5)))
				var tang := Vector3(-sin(ang) * odir, cos(ang * 2.0) * 0.08, cos(ang) * odir).normalized()
				root.rotation = Vector3(-tang.y * 0.45, atan2(tang.x, tang.z), -odir * 0.24)
				if (not want_active and st_t > 6.0) or st_t > 44.0:
					fl["state"] = "approach"
					fl["state_t"] = 0.0
					fl["approach_from"] = root.position
			"approach":
				clip_use = str(rec["move_clip"])
				var from_p: Vector3 = fl.get("approach_from", lip_p + out_v * 30.0 + Vector3(0, 12, 0))
				var u_a: float = clampf(st_t / 4.2, 0.0, 1.0)
				var sm_u: float = u_a * u_a * (3.0 - 2.0 * u_a)
				var prev_p: Vector3 = root.position
				root.position = from_p.lerp(lip_p, sm_u) + Vector3(0.0, sin(u_a * PI) * 4.0, 0.0)
				var vel: Vector3 = root.position - prev_p
				if vel.length_squared() > 1e-5:
					root.rotation = Vector3(0.0, atan2(vel.x, vel.z), 0.0)
				if u_a >= 1.0:
					fl["state"] = "walk_in"
					fl["state_t"] = 0.0
			"walk_in":
				clip_use = str(rec["move_clip"])
				var u_i: float = clampf(st_t / 1.8, 0.0, 1.0)
				root.position = lip_p.lerp(bay_p, u_i)
				root.rotation = Vector3(0.0, atan2(-out_v.x, -out_v.z), 0.0)
				if u_i >= 1.0:
					fl["state"] = "perched"
					fl["state_t"] = 0.0

		_advance_fauna_anim(rec, clip_use, dt, root.position.distance_to(cam_pos))


func _step_spiders(dt: float, cam_pos: Vector3) -> void:
	for sp_d: Dictionary in climbing_spiders:
		var root: Node3D = sp_d["root"]
		if root == null or not is_instance_valid(root):
			continue
		var rec: Dictionary = sp_d["rec"]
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
			u += dir_f * (2.2 / maxf(10.0, y_max - y_min)) * dt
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
		var out_n := Vector3(float(sp_d["out_x"]), 0.0, 0.0)
		var fwd_v := Vector3(0.0, dir_f, 0.0)
		var side_x: Vector3 = out_n.cross(fwd_v).normalized()
		var pos := Vector3(float(sp_d["x"]), cur_y, float(sp_d["z"]))
		root.global_transform = Transform3D(Basis(side_x, out_n, fwd_v), pos)
		_advance_fauna_anim(rec, clip_use, dt, pos.distance_to(cam_pos))
