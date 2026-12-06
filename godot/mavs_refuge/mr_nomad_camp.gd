class_name MavsRefugeNomadCamp
extends Node3D
## Great Nomadic Clan-Moot, Caravan Trade & Diplomatic Campground (`Maab-Nda Khaan-Kamp`).
## Sited on the leveled meadow bench along the South Cataract Trail:
##   - Permanent Confederacy Moot Fire-Ring, 9 Clan Seat-Logs, `Tł'aai` Truce-Totem, and Envoy Weigh-Pavilion
##   - 5 Horseshoe Camp Pads where 6 rotating Nomadic Bands (`Beast Riders`, `Girder`, `Iziz`, `Kautoa`, `Lizardmen`,
##     and truce-seeking `Shell & Goto` outriders) arrive along the trail, pitch cultural `kits/tents` pavilions,
##     tether rigged pack-beasts, stack physical 3D `KratorItemCatalog` cargo, trade at `0.00000` ledger residual,
##     manage treaties/relations in `KSimWorldPolities` + `KNews`, and strike camp to depart.
##   - Walk-up `[E]` interaction at the Campground OR `[N]` hotkey opens the live Caravan Trade & Diplomacy Panel.

const BAND_ROSTER: Array[Dictionary] = [
	{
		"id": "band_sky_outriders",
		"name": "K'etsaal Sky-Clan Outriders",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-l",
		"tent_side": "tents:tn-cone-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "cured_hides",
		"want_good": "bone_spears",
		"envoy_title": "Outrider-Chieftain K'etsaal-Vaan",
	},
	{
		"id": "band_girder_scavengers",
		"name": "Girder Scrap-Iron Caravan",
		"faction_id": "girder_freeport",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-ridge-l",
		"tent_side": "tents:tn-ridge-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "iron_scrap",
		"want_good": "raw_silk",
		"envoy_title": "Iron-Factor Brask of Girder",
	},
	{
		"id": "band_lizardman_reed",
		"name": "Gila Marsh Salt & Fish Train",
		"faction_id": "lizardmen_depths",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-marquee-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "dried_fish",
		"want_good": "prism_resin",
		"envoy_title": "Scale-Speaker Sszir of Gila",
	},
	{
		"id": "band_iziz_factors",
		"name": "Iziz Canal-Republic Silk Factors",
		"faction_id": "iziz_republic",
		"culture_pack": "izani",
		"tent_main": "tents:tn-bell-l",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "grain",
		"want_good": "dyed_silk",
		"envoy_title": "Syndic-Envoy Tarek Valen",
	},
	{
		"id": "band_yuni_survey",
		"name": "Shingkha Geomancer Field Train",
		"faction_id": "yuni_geomancers",
		"culture_pack": "geomancers",
		"tent_main": "tents:tn-black-l",
		"tent_side": "tents:tn-black-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "lamp_oil",
		"want_good": "silk_cloth",
		"envoy_title": "Survey-Adept Zuniga Korr",
	},
	{
		"id": "band_shell_truce",
		"name": "Shell & Goto Truce-Parley Band",
		"faction_id": "shell_goto_tribes",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-l",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "roasted_meat",
		"want_good": "cordage",
		"envoy_title": "Truce-Speaker Gorrakh-Shell",
	},
]

var layout: MavsRefugeLayout = null
var mat_lib: MavsRefugeMaterials = null
var interiors: MavsRefugeInteriors = null
var fauna_stations: MavsRefugeFaunaStations = null
var sim_layer: MavsRefugeSimLayer = null
var party_mode: MavsRefugePartyMode = null

var camp_center := Vector3.ZERO
var envoy_pavilion_pos := Vector3.ZERO
var slots: Array[Dictionary] = []
var _next_roster_idx: int = 5

var stats: Dictionary = {
	"bands_pitched": 0,
	"trades_completed": 0,
	"treaties_signed": 0,
	"feasts_hosted": 0,
	"tolls_collected_t": 0.0,
}

# Interactive Diplomacy & Caravan Trade HUD (`[N]` or `[E]` at Campground)
var ui_layer: CanvasLayer = null
var ui_panel: PanelContainer = null
var _ui_rows_box: VBoxContainer = null
var _ui_header_lbl: Label = null
var _ui_status_lbl: Label = null
var _ui_refresh_acc: float = 0.0


func _exit_tree() -> void:
	slots.clear()


func setup_all(
	p_layout: MavsRefugeLayout,
	p_mats: MavsRefugeMaterials,
	p_interiors: MavsRefugeInteriors,
	p_fauna: MavsRefugeFaunaStations,
	p_sim: MavsRefugeSimLayer,
	p_party: MavsRefugePartyMode,
	suppressed_ui: bool = false
) -> void:
	layout = p_layout
	mat_lib = p_mats
	interiors = p_interiors
	fauna_stations = p_fauna
	sim_layer = p_sim
	party_mode = p_party

	var nc: Dictionary = layout.nomad_campground
	if nc.is_empty():
		return
	camp_center = nc["pos"] as Vector3
	envoy_pavilion_pos = nc["envoy_pos"] as Vector3

	_build_permanent_moot_precinct(nc)
	_build_dynamic_band_pads(nc)
	if not suppressed_ui:
		_build_diplomacy_ui()
	_sync_stats()


func _build_permanent_moot_precinct(nc: Dictionary) -> void:
	var perm_grp := Node3D.new()
	perm_grp.name = "MootCouncilGrounds"
	add_child(perm_grp)

	# 1. Confederacy Envoy Pavilion & Weigh-Master Tent (`beast-riders` kit)
	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
	var ep: Vector3 = envoy_pavilion_pos
	var br_lots: Array = [
		{"id": "moot_envoy_hall", "key": "beast-riders:br_tent_council", "v": 0, "x": ep.x, "y": ep.y, "z": ep.z, "ry": atan2(camp_center.x - ep.x, camp_center.z - ep.z)},
		{"id": "moot_broker_tent", "key": "beast-riders:br_tent_trader", "v": 0, "x": ep.x + 12.5, "y": layout.terrain_h(ep.x + 12.5, ep.z - 2.0), "z": ep.z - 2.0, "ry": atan2(camp_center.x - (ep.x + 12.5), camp_center.z - (ep.z - 2.0))},
	]
	var envoy_node: Node3D = br_city.build_plan({"lots": br_lots})
	envoy_node.name = "ConfederacyEnvoyPavilion"
	perm_grp.add_child(envoy_node)
	if envoy_node.has_meta("door_rig"):
		var edr: Dictionary = envoy_node.get_meta("door_rig") as Dictionary
		if edr.get("root") != null:
			(edr["root"] as Node3D).visible = false
		KratorKitDoors.clear_rig(edr)
	MavsRefugeArchBuilder._build_kit_lot_colliders(br_city, br_lots, envoy_node)

	# 2. Central Moot Stone Fire-Ring, Glowing Embers, 9 Clan Seat-Logs, Hitching Rails & Carved `Tł'aai` Truce-Totem
	var stone_st := SurfaceTool.new(); stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood_st := SurfaceTool.new();  wood_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new();  rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for si: int in range(14):
		var sa: float = float(si) / 14.0 * TAU
		var sp := camp_center + Vector3(cos(sa) * 2.35, 0.22, sin(sa) * 2.35)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(stone_st, sp, Vector3(-sin(sa), 0.0, cos(sa)), Vector3(cos(sa), 0.0, sin(sa)), 0.95, 0.44, 0.58)

	# 9 Confederacy Clan Council Log-Benches arranged around the Moot Fire
	for bi: int in range(9):
		var ba: float = float(bi) / 9.0 * TAU + 0.18
		var bp := camp_center + Vector3(cos(ba) * 5.6, 0.28, sin(ba) * 5.6)
		var btan := Vector3(-sin(ba), 0.0, cos(ba))
		var bout := Vector3(cos(ba), 0.0, sin(ba))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, bp, btan, bout, 2.4, 0.42, 0.54)

	# Beast Hitching Rails & Watering Trough along the East Caravan Apron
	var hitch_c := camp_center + Vector3(13.5, 0.0, -10.5)
	hitch_c.y = layout.terrain_h(hitch_c.x, hitch_c.z)
	for hx_o: float in [-3.4, 0.0, 3.4]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, hitch_c + Vector3(hx_o, 0.65, 0.0), Vector3.UP, Vector3.RIGHT, 1.3, 0.18, 0.18)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(wood_st, hitch_c + Vector3(0.0, 1.15, 0.0), Vector3.RIGHT, Vector3.BACK, 7.2, 0.14, 0.14)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(stone_st, hitch_c + Vector3(0.0, 0.28, 1.8), Vector3.RIGHT, Vector3.BACK, 3.8, 0.52, 0.95)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, hitch_c + Vector3(-1.8, 1.15, 0.2), Vector3.UP, Vector3.RIGHT, 0.85, 0.06, 0.06)

	MavsRefugeArchBuilder._commit_st(perm_grp, "MootHearthStones", stone_st, mat_lib.get_mat("sandstone_hearth"), 1)
	MavsRefugeArchBuilder._commit_st(perm_grp, "MootCouncilLogs", wood_st, mat_lib.get_mat("timber_dark"), 1)
	MavsRefugeArchBuilder._commit_st(perm_grp, "MootHitchRopes", rope_st, mat_lib.get_mat("rope"), 1, false)

	# Glowing Ember Mound + Warm Campfire Light
	var emb_m := CylinderMesh.new()
	emb_m.top_radius = 0.75
	emb_m.bottom_radius = 1.65
	emb_m.height = 0.48
	var emb_mi := MeshInstance3D.new()
	emb_mi.mesh = emb_m
	emb_mi.position = camp_center + Vector3(0.0, 0.20, 0.0)
	var emb_mat := StandardMaterial3D.new()
	emb_mat.albedo_color = Color(0.95, 0.36, 0.08)
	emb_mat.emission_enabled = true
	emb_mat.emission = Color(1.0, 0.46, 0.12)
	emb_mat.emission_energy_multiplier = 2.2
	emb_mi.material_override = emb_mat
	perm_grp.add_child(emb_mi)

	var fire_l := OmniLight3D.new()
	fire_l.position = camp_center + Vector3(0.0, 1.85, 0.0)
	fire_l.light_color = Color(1.0, 0.66, 0.26)
	fire_l.light_energy = 1.85
	fire_l.omni_range = 28.0
	fire_l.shadow_enabled = false
	perm_grp.add_child(fire_l)

	MavsRefugeArchBuilder._spawn_tlaai_totem_post(
		perm_grp, mat_lib,
		Vector3(camp_center.x, camp_center.y, camp_center.z - 7.8),
		str(nc.get("tlaai", "Maab-Nda Khaan-Kamp")),
		"quetzal"
	)


func _build_dynamic_band_pads(nc: Dictionary) -> void:
	var pads: Array = nc.get("pads", [])
	var tent_city := KratorMultikitCity.new("res://data/kits", "tents")

	for i: int in range(pads.size()):
		var pd: Dictionary = pads[i]
		var p_pos: Vector3 = pd["pos"]
		var p_yaw: float = float(pd["yaw"])
		var app_poly: PackedVector2Array = pd["approach"]
		var app_cum := PackedFloat32Array([0.0])
		var app_len: float = 0.0
		for k: int in range(1, app_poly.size()):
			app_len += app_poly[k].distance_to(app_poly[k - 1])
			app_cum.append(app_len)

		var band_spec: Dictionary = BAND_ROSTER[i % BAND_ROSTER.size()].duplicate(true)
		var slot_root := Node3D.new()
		slot_root.name = "NomadBandPad_%d" % i
		add_child(slot_root)

		var tent_holder := Node3D.new()
		tent_holder.name = "PitchedTents"
		slot_root.add_child(tent_holder)

		var cargo_holder := Node3D.new()
		cargo_holder.name = "PadCargoStack"
		cargo_holder.position = p_pos + Vector3(cos(p_yaw) * 4.6 + sin(p_yaw) * 2.2, 0.02, -sin(p_yaw) * 4.6 + cos(p_yaw) * 2.2)
		cargo_holder.rotation.y = p_yaw
		slot_root.add_child(cargo_holder)

		# Pack-beast node (walks approach trail when arriving/departing, stands tethered beside pad when pitched!)
		var frec: Dictionary = fauna_stations.spawn_convoy_beast(str(band_spec["beast"]), band_spec["tack"] as Array) if fauna_stations != null else {}
		var beast_root: Node3D = frec.get("root", null) as Node3D
		if beast_root != null:
			slot_root.add_child(beast_root)

		# Initial staggered states: Pads 0..3 start `pitched` & actively trading; Pad 4 starts `arriving` along the jungle road!
		var init_state: String = "pitched" if i < 4 else "arriving"
		var init_prog: float = 1.0 if i < 4 else 0.42

		var slot_d: Dictionary = {
			"pad_idx": i,
			"pad_pos": p_pos,
			"pad_yaw": p_yaw,
			"approach_poly": app_poly,
			"approach_cum": app_cum,
			"approach_len": maxf(1.0, app_len),
			"band": band_spec,
			"state": init_state, # "arriving", "pitched", "departing"
			"progress": init_prog, # 0..1 along approach trail
			"stay_min_left": 180.0 + float(i) * 55.0,
			"trade_cd_min": 35.0 + float(i) * 12.0,
			"offer_stock_kg": 36.0,
			"slot_root": slot_root,
			"tent_holder": tent_holder,
			"cargo_holder": cargo_holder,
			"tent_city": tent_city,
			"beast_rec": frec,
			"beast_root": beast_root,
			"envoy_npc_idx": -1,
		}
		slots.append(slot_d)
		_rebuild_slot_tents_and_cargo(slot_d)

	# Bind the 5 Band Envoy NPCs in `sim_layer.named_npcs` if present so they walk/stand with their band!
	if sim_layer != null:
		for ni: int in range(sim_layer.named_npcs.size()):
			var nd: Dictionary = sim_layer.named_npcs[ni]
			if str(nd.get("id", "")).begins_with("named_nomad_envoy_"):
				var pidx: int = int(str(nd["id"]).trim_prefix("named_nomad_envoy_"))
				if pidx >= 0 and pidx < slots.size():
					slots[pidx]["envoy_npc_idx"] = ni
		_update_band_positions_and_poses(0.0)


func _rebuild_slot_tents_and_cargo(slot_d: Dictionary) -> void:
	var th: Node3D = slot_d["tent_holder"]
	for ch: Node in th.get_children():
		ch.free()
	var ch_c: Node3D = slot_d["cargo_holder"]
	for cc: Node in ch_c.get_children():
		cc.free()

	var b: Dictionary = slot_d["band"]
	var p_pos: Vector3 = slot_d["pad_pos"]
	var p_yaw: float = float(slot_d["pad_yaw"])
	var t_city: KratorMultikitCity = slot_d["tent_city"]

	var right_v := Vector3(cos(p_yaw), 0.0, -sin(p_yaw))
	var back_v := Vector3(-sin(p_yaw), 0.0, -cos(p_yaw))
	var side_p: Vector3 = p_pos - right_v * 5.8 + back_v * 1.5
	side_p.y = layout.terrain_h(side_p.x, side_p.z)

	var t_lots: Array = [
		{"id": "pad_main", "key": str(b["tent_main"]), "v": 0, "x": p_pos.x, "y": p_pos.y, "z": p_pos.z, "ry": p_yaw},
		{"id": "pad_side", "key": str(b["tent_side"]), "v": 0, "x": side_p.x, "y": side_p.y, "z": side_p.z, "ry": p_yaw + 0.35},
	]
	var built: Node3D = t_city.build_plan({"lots": t_lots})
	th.add_child(built)
	MavsRefugeArchBuilder._build_kit_lot_colliders(t_city, t_lots, built)

	# Stack physical 3D trade cargo parcels (`KratorItemCatalog`) matching the band's offered commodity!
	var offer_kg: float = float(slot_d.get("offer_stock_kg", 0.0))
	if sim_layer != null and sim_layer.item_catalog != null and offer_kg >= 2.0:
		var vis_g: String = sim_layer._vis_good(str(b["offer_good"]))
		var c_node: Node3D = sim_layer.item_catalog.instantiate_cargo(vis_g, minf(offer_kg, 40.0), str(b["culture_pack"]), {
			"bed": Vector2(1.8, 1.4), "height": 1.1, "packed": true,
		})
		if c_node != null:
			ch_c.add_child(c_node)

	var is_pitched: bool = str(slot_d["state"]) == "pitched"
	th.visible = is_pitched
	ch_c.visible = is_pitched


func step_camp_sim(dt_min: float) -> void:
	if dt_min <= 0.0:
		return
	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		if st_s == "arriving":
			var prog: float = float(slot_d["progress"]) + (dt_min * 2.8) / float(slot_d["approach_len"])
			if prog >= 1.0:
				slot_d["progress"] = 1.0
				slot_d["state"] = "pitched"
				slot_d["stay_min_left"] = 240.0
				slot_d["trade_cd_min"] = 30.0
				(slot_d["tent_holder"] as Node3D).visible = true
				(slot_d["cargo_holder"] as Node3D).visible = true
				_post_camp_news(slot_d["band"] as Dictionary, "pitched camp at the Confederacy Moot Grounds")
			else:
				slot_d["progress"] = prog
		elif st_s == "pitched":
			var left_m: float = float(slot_d["stay_min_left"]) - dt_min
			slot_d["stay_min_left"] = left_m
			var cd: float = float(slot_d["trade_cd_min"]) - dt_min
			if cd <= 0.0:
				cd = 55.0
				_execute_band_trade(slot_d, 6.0, false)
			slot_d["trade_cd_min"] = cd
			if left_m <= 0.0:
				slot_d["state"] = "departing"
				(slot_d["tent_holder"] as Node3D).visible = false
				(slot_d["cargo_holder"] as Node3D).visible = false
		elif st_s == "departing":
			var prog2: float = float(slot_d["progress"]) - (dt_min * 2.8) / float(slot_d["approach_len"])
			if prog2 <= 0.0:
				# Rotate next nomadic band from the 6-band regional roster onto this pad!
				slot_d["band"] = BAND_ROSTER[_next_roster_idx % BAND_ROSTER.size()].duplicate(true)
				_next_roster_idx += 1
				slot_d["state"] = "arriving"
				slot_d["progress"] = 0.02
				slot_d["offer_stock_kg"] = 38.0
				_rebuild_slot_tents_and_cargo(slot_d)
			else:
				slot_d["progress"] = prog2

	_sync_stats()


func step_camp_visual(dt: float, _viewer_pos: Vector3) -> void:
	_update_band_positions_and_poses(dt)
	if ui_panel != null and ui_panel.visible:
		_ui_refresh_acc += dt
		if _ui_refresh_acc >= 0.35:
			_ui_refresh_acc = 0.0
			_refresh_diplomacy_ui()


func _update_band_positions_and_poses(dt: float) -> void:
	var hr: float = fposmod(sim_layer.clock_min / 60.0, 24.0) if sim_layer != null else 14.0
	var asleep_hr: bool = (hr >= 23.0 or hr < 5.2)

	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		var p_pos: Vector3 = slot_d["pad_pos"]
		var p_yaw: float = float(slot_d["pad_yaw"])
		var broot: Node3D = slot_d["beast_root"]
		var frec: Dictionary = slot_d["beast_rec"]

		var cur_xz := Vector2(p_pos.x, p_pos.z)
		var cur_yaw: float = p_yaw
		var moving: bool = false

		if st_s in ["arriving", "departing"]:
			moving = true
			var s_d: float = clampf(float(slot_d["progress"]), 0.0, 1.0) * float(slot_d["approach_len"])
			var smp: Dictionary = MavsRefugeSimLayer._sample_poly(slot_d["approach_poly"] as PackedVector2Array, slot_d["approach_cum"] as PackedFloat32Array, s_d)
			cur_xz = smp["pos"] as Vector2
			var d2: Vector2 = (smp["dir"] as Vector2) * (1.0 if st_s == "arriving" else -1.0)
			if d2.length_squared() > 1e-4:
				cur_yaw = atan2(d2.x, d2.y)
		else:
			var tether_off := Vector2(cos(p_yaw) * -6.4, -sin(p_yaw) * -6.4)
			cur_xz = Vector2(p_pos.x, p_pos.z) + tether_off

		if broot != null and is_instance_valid(broot):
			var by: float = layout.terrain_h(cur_xz.x, cur_xz.y)
			broot.position = Vector3(cur_xz.x, by, cur_xz.y)
			broot.rotation.y = cur_yaw
			if fauna_stations != null and not frec.is_empty():
				fauna_stations.animate_external_beast(frec, dt if moving else 0.0, 1.15 if moving else 0.0)

		var nidx: int = int(slot_d.get("envoy_npc_idx", -1))
		if sim_layer != null and nidx >= 0 and nidx < sim_layer.named_npcs.size():
			var nd: Dictionary = sim_layer.named_npcs[nidx]
			var b_info: Dictionary = slot_d["band"]
			nd["name"] = str(b_info["envoy_title"])
			var duty_xz: Vector2 = cur_xz + Vector2(sin(cur_yaw) * 3.2, cos(cur_yaw) * 3.2) if moving else Vector2(p_pos.x + sin(p_yaw) * 3.4, p_pos.z + cos(p_yaw) * 3.4)
			var duty_p := Vector3(duty_xz.x, layout.terrain_h(duty_xz.x, duty_xz.y), duty_xz.y)
			nd["duty_pos"] = duty_p
			nd["duty_yaw"] = cur_yaw
			if not asleep_hr:
				nd["pos"] = duty_p
				nd["yaw"] = cur_yaw
				nd["act"] = "WORK"


func _sync_stats() -> void:
	var n_p: int = 0
	for s: Dictionary in slots:
		if str(s["state"]) == "pitched":
			n_p += 1
	stats["bands_pitched"] = n_p


# ---------------------------------------------------------------------------
# Zero-Residual Trade & Diplomatic Actions
# ---------------------------------------------------------------------------
func get_band_relation(faction_id: String) -> float:
	if party_mode == null or party_mode.polities == null:
		return 0.0
	var pol: KSimWorldPolities = party_mode.polities
	if not pol.factions.has("mavs_refuge") or not pol.factions.has(faction_id):
		return 0.0
	var mavs_f: KSimFaction = pol.factions["mavs_refuge"]
	return float(mavs_f.relations.get(faction_id, 0.0))


func trade_with_slot(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp pad."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band is currently in transit on the jungle road."}
	return _execute_band_trade(slot_d, 8.0, true)


func _execute_band_trade(slot_d: Dictionary, lot_kg: float, player_triggered: bool) -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	var b: Dictionary = slot_d["band"]
	var g_in: String = str(b["offer_good"])
	var g_out: String = str(b["want_good"])
	var avail_offer: float = float(slot_d.get("offer_stock_kg", 0.0))
	if avail_offer < 2.0:
		return {"ok": false, "msg": "%s has sold out its current caravan pack." % str(b["name"])}

	var buy_kg: float = minf(lot_kg, avail_offer)
	# Deposit imported caravan good into a ground/camp hold with space (`0.00000` ledger conservation!)
	var deposited: bool = false
	for hid_k: Variant in sim_layer.holds.keys():
		var hd: Dictionary = sim_layer.holds[hid_k]
		if sim_layer._can_deposit_into_hold(hd, g_in, buy_kg):
			var st: Dictionary = hd["stocks"]
			st[g_in] = float(st.get(g_in, 0.0)) + buy_kg
			(sim_layer.ledger[g_in] as Dictionary)["imported"] = float((sim_layer.ledger[g_in] as Dictionary)["imported"]) + buy_kg
			hd["dirty"] = true
			deposited = true
			break
	if not deposited:
		return {"ok": false, "msg": "Confederacy storehouses have no free bin capacity for %s." % g_in}

	slot_d["offer_stock_kg"] = maxf(0.0, avail_offer - buy_kg)

	# Export Mav's Refuge counter-cargo if available in holds
	var exported_kg: float = 0.0
	var want_target: float = buy_kg * 0.75
	for hid_k2: Variant in sim_layer.holds.keys():
		var hd2: Dictionary = sim_layer.holds[hid_k2]
		var st2: Dictionary = hd2["stocks"]
		var have_out: float = float(st2.get(g_out, 0.0))
		if have_out >= 1.0:
			var take_kg: float = minf(have_out, want_target)
			st2[g_out] = have_out - take_kg
			(sim_layer.ledger[g_out] as Dictionary)["exported"] = float((sim_layer.ledger[g_out] as Dictionary)["exported"]) + take_kg
			hd2["dirty"] = true
			exported_kg = take_kg
			break

	# Collect 3.5-Talent Confederacy Moot Camp-Toll (conserved in both local `sim_layer.money` & `polities`!)
	var toll_t: float = 3.5
	sim_layer.money["treasury"] = float(sim_layer.money["treasury"]) + toll_t
	sim_layer.money["imported"] = float(sim_layer.money["imported"]) + toll_t
	_transfer_polity_talents(str(b["faction_id"]), "mavs_refuge", toll_t, "nomad_moot_camp_toll")

	stats["trades_completed"] = int(stats["trades_completed"]) + 1
	stats["tolls_collected_t"] = float(stats["tolls_collected_t"]) + toll_t
	if player_triggered:
		_shift_band_relation(str(b["faction_id"]), 3.0)
		_rebuild_slot_tents_and_cargo(slot_d)
	return {
		"ok": true,
		"msg": "Traded with %s: imported %.1f kg %s, exported %.1f kg %s (+%.1f T toll)." % [
			str(b["name"]), buy_kg, g_in.replace("_", " "), exported_kg, g_out.replace("_", " "), toll_t
		],
	}


func sign_diplomatic_compact(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp pad."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band must be pitched at the Moot Grounds to seal a compact."}
	if sim_layer == null or float(sim_layer.money["treasury"]) < 20.0:
		return {"ok": false, "msg": "Requires 20.0 Talents in Confederacy treasury for treaty gift."}

	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var gift_t: float = 20.0
	sim_layer.money["treasury"] = float(sim_layer.money["treasury"]) - gift_t
	sim_layer.money["exported"] = float(sim_layer.money["exported"]) + gift_t
	_transfer_polity_talents("mavs_refuge", fid, gift_t, "nomad_safe_conduct_compact")

	if party_mode != null and party_mode.polities != null:
		var pol: KSimWorldPolities = party_mode.polities
		if pol.factions.has("mavs_refuge") and pol.factions.has(fid):
			var mf: KSimFaction = pol.factions["mavs_refuge"]
			var bf: KSimFaction = pol.factions[fid]
			KSimFaction.establish_treaty(mf, bf, "safe_conduct", 16.0)
			mf.shift_relation(fid, 15.0)
			bf.shift_relation("mavs_refuge", 15.0)

	slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 120.0
	stats["treaties_signed"] = int(stats["treaties_signed"]) + 1
	_post_camp_news(b, "sealed a Safe-Conduct & Grazing Compact (+15 standing)")
	return {"ok": true, "msg": "Sealed Safe-Conduct Compact with %s (+15 relation, -20.0 T gift)." % str(b["name"])}


func sponsor_clan_moot_feast() -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	# Deduct 4 kg `roasted_meat` (or `dried_fish`) + 4 kg `fungus_ale` from holds (`consumed` in ledger -> `0.00000` residual!)
	var meat_ok: bool = _consume_from_holds(["roasted_meat", "dried_fish"], 4.0)
	var ale_ok: bool = _consume_from_holds(["fungus_ale", "glow_fungus"], 4.0)
	if not meat_ok and not ale_ok:
		return {"ok": false, "msg": "Insufficient feast provisions in Confederacy holds."}

	for slot_d: Dictionary in slots:
		if str(slot_d["state"]) == "pitched":
			var b: Dictionary = slot_d["band"]
			_shift_band_relation(str(b["faction_id"]), 10.0)
			slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 90.0
	if party_mode != null:
		if party_mode.get("unrest_bowl") != null:
			(party_mode.get("unrest_bowl") as RefCounted).call("relieve", "relief", sim_layer.clock_min)
		party_mode.unrest = maxf(0.01, party_mode.unrest - 0.04)
		if party_mode.governance != null and party_mode.governance.faction != null:
			party_mode.governance.faction.legitimacy = clampf(party_mode.governance.faction.legitimacy + 0.05, 0.0, 1.0)
	stats["feasts_hosted"] = int(stats["feasts_hosted"]) + 1
	_post_camp_news({"name": "The Quetzal High Council", "faction_id": "mavs_refuge"}, "kindled the Great Moot-Fire Feast for all visiting nomad bands (+10 standing)")
	return {"ok": true, "msg": "Moot-Fire Feast hosted! +10 standing with all pitched bands & Council legitimacy boosted."}


func levy_toll_and_expel(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp pad."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band is not currently pitched."}
	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var fine_t: float = 25.0
	if sim_layer != null:
		sim_layer.money["treasury"] = float(sim_layer.money["treasury"]) + fine_t
		sim_layer.money["imported"] = float(sim_layer.money["imported"]) + fine_t
	_transfer_polity_talents(fid, "mavs_refuge", fine_t, "extraordinary_camp_levy")
	_shift_band_relation(fid, -18.0)

	slot_d["state"] = "departing"
	(slot_d["tent_holder"] as Node3D).visible = false
	(slot_d["cargo_holder"] as Node3D).visible = false
	stats["tolls_collected_t"] = float(stats["tolls_collected_t"]) + fine_t
	_post_camp_news(b, "struck tents after Wingclaw wardens levied a punitive 25-Talent toll (-18 standing)")
	return {"ok": true, "msg": "Levied +25.0 Talents & ordered %s to strike camp (-18 relation)." % str(b["name"])}


func _consume_from_holds(candidates: Array[String], need_kg: float) -> bool:
	for g: String in candidates:
		for hid_k: Variant in sim_layer.holds.keys():
			var hd: Dictionary = sim_layer.holds[hid_k]
			var st: Dictionary = hd["stocks"]
			var cur: float = float(st.get(g, 0.0))
			if cur >= need_kg:
				st[g] = cur - need_kg
				(sim_layer.ledger[g] as Dictionary)["consumed"] = float((sim_layer.ledger[g] as Dictionary)["consumed"]) + need_kg
				hd["dirty"] = true
				return true
	return false


func _transfer_polity_talents(from_id: String, to_id: String, amount_t: float, reason: String) -> void:
	if party_mode == null or party_mode.polities == null:
		return
	var pol: KSimWorldPolities = party_mode.polities
	if not pol.factions.has(from_id) or not pol.factions.has(to_id):
		return
	var fa: KSimFaction = pol.factions[from_id]
	var fb: KSimFaction = pol.factions[to_id]
	var amt: float = minf(fa.treasury_talents * 0.25, amount_t)
	if amt > 0.01:
		KSimFaction.transfer_talents(fa, fb, amt, reason, 0, 0.1)


func _shift_band_relation(fid: String, delta: float) -> void:
	if party_mode == null or party_mode.polities == null:
		return
	var pol: KSimWorldPolities = party_mode.polities
	if pol.factions.has("mavs_refuge") and pol.factions.has(fid):
		(pol.factions["mavs_refuge"] as KSimFaction).shift_relation(fid, delta)
		(pol.factions[fid] as KSimFaction).shift_relation("mavs_refuge", delta)


func _post_camp_news(b: Dictionary, event_s: String) -> void:
	if party_mode == null or party_mode.news == null or sim_layer == null:
		return
	var nid: String = str(party_mode.news.call("add", {
		"kind": "caravan",
		"about": str(b.get("faction_id", "mavs_refuge")),
		"where": "nomad_moot_campground",
		"born": sim_layer.clock_min,
		"weight": 0.72,
		"tone": 0.35,
		"official": false,
		"topic": "nomad_moot",
		"text": "%s %s." % [str(b.get("name", "Nomad band")), event_s],
	}))
	party_mode.news.call("learn", "named_queen_regent", nid, sim_layer.clock_min)


# ---------------------------------------------------------------------------
# Proximity & Interactive Diplomacy / Caravan Trade UI (`[N]` or `[E]`)
# ---------------------------------------------------------------------------
func is_viewer_in_campground(pos: Vector3, max_r: float = 52.0) -> bool:
	if camp_center == Vector3.ZERO:
		return false
	return Vector2(pos.x - camp_center.x, pos.z - camp_center.z).length() <= max_r and absf(pos.y - camp_center.y) < 18.0


func toggle_diplomacy_panel(force: Variant = null) -> void:
	if ui_panel == null:
		return
	var next_v: bool = bool(force) if force is bool else (not ui_panel.visible)
	ui_panel.visible = next_v
	if next_v:
		_refresh_diplomacy_ui()


func _build_diplomacy_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "NomadCampDiplomacyLayer"
	ui_layer.layer = 18
	add_child(ui_layer)

	ui_panel = PanelContainer.new()
	ui_panel.name = "NomadDiplomacyPanel"
	ui_panel.visible = false
	ui_panel.set_anchors_preset(Control.PRESET_CENTER)
	ui_panel.custom_minimum_size = Vector2(860.0, 500.0)
	ui_panel.offset_left = -430.0
	ui_panel.offset_right = 430.0
	ui_panel.offset_top = -250.0
	ui_panel.offset_bottom = 250.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.068, 0.052, 0.96)
	sb.border_color = Color(0.84, 0.66, 0.30, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	ui_panel.add_theme_stylebox_override("panel", sb)
	ui_layer.add_child(ui_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	ui_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vbox.add_child(hdr)

	var ttl := Label.new()
	ttl.text = "MAAB-NDA KHAAN-KAMP  ·  NOMADIC CLAN-MOOT, CARAVAN BROKER & DIPLOMACY"
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 16)
	ttl.add_theme_color_override("font_color", Color(0.96, 0.84, 0.50))
	hdr.add_child(ttl)

	var btn_feast := Button.new()
	btn_feast.text = "Kindle Moot Feast (-4 kg Meat & Ale)"
	btn_feast.pressed.connect(func() -> void:
		var r := sponsor_clan_moot_feast()
		if _ui_status_lbl != null:
			_ui_status_lbl.text = str(r.get("msg", ""))
		_refresh_diplomacy_ui()
	)
	hdr.add_child(btn_feast)

	var btn_close := Button.new()
	btn_close.text = "Close [N]"
	btn_close.pressed.connect(func() -> void: toggle_diplomacy_panel(false))
	hdr.add_child(btn_close)

	_ui_header_lbl = Label.new()
	_ui_header_lbl.add_theme_font_size_override("font_size", 12)
	_ui_header_lbl.add_theme_color_override("font_color", Color(0.78, 0.72, 0.58))
	vbox.add_child(_ui_header_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_ui_rows_box = VBoxContainer.new()
	_ui_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ui_rows_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_ui_rows_box)

	_ui_status_lbl = Label.new()
	_ui_status_lbl.text = "Select an action to trade caravan parcels, seal safe-conduct treaties, or manage camp tolls."
	_ui_status_lbl.add_theme_font_size_override("font_size", 13)
	_ui_status_lbl.add_theme_color_override("font_color", Color(0.58, 0.92, 0.66))
	vbox.add_child(_ui_status_lbl)


func _refresh_diplomacy_ui() -> void:
	if _ui_rows_box == null:
		return
	for ch: Node in _ui_rows_box.get_children():
		ch.queue_free()

	var treas: float = float(sim_layer.money.get("treasury", 0.0)) if sim_layer != null else 0.0
	if _ui_header_lbl != null:
		_ui_header_lbl.text = "Confederacy Treasury: %.1f Talents  ·  Pitched Bands: %d / 5  ·  Caravan Trades: %d  ·  Treaties: %d  ·  Tolls Collected: %.1f T" % [
			treas, int(stats["bands_pitched"]), int(stats["trades_completed"]), int(stats["treaties_signed"]), float(stats["tolls_collected_t"])
		]

	for i: int in range(slots.size()):
		var sd: Dictionary = slots[i]
		var b: Dictionary = sd["band"]
		var st_s: String = str(sd["state"])
		var rel: float = get_band_relation(str(b["faction_id"]))
		var rel_tag: String = "Allied" if rel >= 25.0 else ("Friendly" if rel >= 8.0 else ("Hostile" if rel <= -25.0 else "Neutral"))

		var row_p := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.13, 0.11, 0.085, 0.94)
		rsb.border_color = Color(0.45, 0.36, 0.22, 0.85)
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(5)
		rsb.set_content_margin_all(8)
		row_p.add_theme_stylebox_override("panel", rsb)
		_ui_rows_box.add_child(row_p)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row_p.add_child(h)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(info)

		var l1 := Label.new()
		var state_lbl: String = "PITCHED (%.0fm stay)" % float(sd["stay_min_left"]) if st_s == "pitched" else ("%s (%.0f%%)" % [st_s.to_upper(), float(sd["progress"]) * 100.0])
		l1.text = "Pad %d · %s  [%s]  —  Standing: %+.0f (%s)" % [i + 1, str(b["name"]), state_lbl, rel, rel_tag]
		l1.add_theme_font_size_override("font_size", 14)
		l1.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
		info.add_child(l1)

		var l2 := Label.new()
		l2.text = "Envoy: %s  ·  Offers: %s (%.0f kg left)  ·  Seeks: %s" % [
			str(b["envoy_title"]), str(b["offer_good"]).replace("_", " "), float(sd["offer_stock_kg"]), str(b["want_good"]).replace("_", " ")
		]
		l2.add_theme_font_size_override("font_size", 12)
		l2.add_theme_color_override("font_color", Color(0.75, 0.72, 0.62))
		info.add_child(l2)

		var pitched_ok: bool = (st_s == "pitched")
		var b_tr := Button.new()
		b_tr.text = "Trade Lot"
		b_tr.disabled = not pitched_ok
		b_tr.pressed.connect(func() -> void:
			var r := trade_with_slot(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_tr)

		var b_cp := Button.new()
		b_cp.text = "Compact (-20 T)"
		b_cp.disabled = not pitched_ok
		b_cp.pressed.connect(func() -> void:
			var r := sign_diplomatic_compact(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_cp)

		var b_ex := Button.new()
		b_ex.text = "Levy & Expel (+25 T)"
		b_ex.disabled = not pitched_ok
		b_ex.pressed.connect(func() -> void:
			var r := levy_toll_and_expel(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_ex)
