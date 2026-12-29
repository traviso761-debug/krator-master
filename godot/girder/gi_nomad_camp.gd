class_name GirderNomadCamp
extends Node3D
## Reconciled Full-Embodied Migratory Band & Sky-Roost Flyer Simulation (`Gördar Nda-Kamp` + `+180.2 m` Sky-Roost Berths):
##   - `8` Physical Band Berths (`4` Rooted Vale Bands + `4` Inter-Hub Caravans/Wings):
##       1. `6` Ground Grazing Commons Pads (`moot_ground`) at `(-385, +35)` (`4` Rooted Vale pastoralists/salvagers + `2` Inter-Hub Caravans)
##       2. `2` Cantilevered `+180.2 m` Sky-Roost Flyer-Band Berths (`canopy_flyer`) for Aerial Courier & Envoy Wings from Mav's Refuge & Pinnacle Rock.
##   - Full Embodied Band Households (`8 × 4 = 32` nomads in `gi_sim_layer.gd`): conserved `0.00000` rations, 2-food camp meals,
##     `KratorSimCrowd` 3D character embodiment, market barter walks across the West Brook Bridge, and `0` off-bed sleepers.
##   - `[R]` Refuge Bell or `[U]` Band Muster recalls all `8/8` bands simultaneously (`war_muster_active`).

const KBeast := preload("res://krator/kbeast.gd")
const MRTerrain := preload("res://mavs_refuge/mr_terrain_trees.gd")
const MRArch := preload("res://mavs_refuge/mr_arch_builder.gd")

const GROUND_BAND_ROSTER: Array[Dictionary] = [
	{
		"id": "gi_band_threehorn_vale",
		"name": "High-Vale Threehorn Grazing Band",
		"archetype": "rooted",
		"home_hub": "girder_freeport",
		"range_target": "South Brook Pastures & Cascade Vale",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-l",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_threehorn_tricorn",
		"tack": ["Slot_Tack_BatteringProw"],
		"offer_good": "cured_hides",
		"want_good": "bone_spears",
		"envoy_title": "Herd-Chieftain Łiikhon-Tarr",
	},
	{
		"id": "gi_band_mavs_silk_train",
		"name": "Mav's Refuge Sky-Silk Caravan",
		"archetype": "inter_hub",
		"home_hub": "mavs_refuge",
		"range_target": "Maabin Erepyuj <-> Gördar Trade Road",
		"faction_id": "mavs_refuge",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-l",
		"tent_side": "tents:tn-cone-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "silk_cloth",
		"want_good": "scrap_iron",
		"envoy_title": "Sky-Factor K'etsaal-Vaan",
	},
	{
		"id": "gi_band_rust_salvagers",
		"name": "Rust-Vale Longcrawler Salvage Band",
		"archetype": "rooted",
		"home_hub": "girder_freeport",
		"range_target": "Outer Ruin Foundations & North Scrap-Pits",
		"faction_id": "girder_freeport",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-ridge-l",
		"tent_side": "tents:tn-ridge-s",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "scrap_iron",
		"want_good": "grain",
		"envoy_title": "Rigger-Captain Vunn-Béesh",
	},
	{
		"id": "gi_band_pinnacle_caravan",
		"name": "Pinnacle Rock Dry-Season Trade Train",
		"archetype": "inter_hub",
		"home_hub": "pinnacle_rock",
		"range_target": "Tsé-Íí'áh <-> Gördar Caravan Wheel",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-yurt-l",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "roasted_meat",
		"want_good": "scrap_iron",
		"envoy_title": "Caravan-Speaker Tsé-Daragh",
	},
	{
		"id": "gi_band_staghorn_rangers",
		"name": "West-Spur Staghorn Forage Band",
		"archetype": "rooted",
		"home_hub": "girder_freeport",
		"range_target": "West Spur Spore-Woods & Kraal",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-l",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_staghorn_beetle",
		"tack": ["Slot_Tack_ChitinSaddle"],
		"offer_good": "glow_fungus",
		"want_good": "leather_tack",
		"envoy_title": "Forage-Leader Istag-Dessa",
	},
	{
		"id": "gi_band_shell_grazers",
		"name": "Shell & Goto Vale Truce-Grazers",
		"archetype": "rooted",
		"home_hub": "girder_freeport",
		"range_target": "Lower Vale Commons & Hardshell Drift",
		"faction_id": "shell_goto_tribes",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-ridge-l",
		"tent_side": "tents:tn-ridge-s",
		"beast": "br_hardshell_glyptodont",
		"tack": ["Slot_Tack_BreakerBarding"],
		"offer_good": "roasted_meat",
		"want_good": "cordage",
		"envoy_title": "Truce-Speaker Gorrakh-Shell",
	},
	{
		"id": "gi_band_talia_factors",
		"name": "Talia-Canal Izani Grain Factors",
		"archetype": "inter_hub",
		"home_hub": "iziz_republic",
		"range_target": "Iziz Republic <-> Talia-Ford <-> Gördar",
		"faction_id": "iziz_republic",
		"culture_pack": "izani",
		"tent_main": "tents:tn-bell-l",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_jungle_mammoth",
		"tack": ["Slot_Tack_TimberHaul"],
		"offer_good": "grain",
		"want_good": "scrap_iron",
		"envoy_title": "Syndic-Broker Tarek Valen",
	},
	{
		"id": "gi_band_yuni_oil",
		"name": "Shingkha Lamp-Oil Mule Train",
		"archetype": "inter_hub",
		"home_hub": "yuni_geomancers",
		"range_target": "Shingkha <-> Gördar Kerosene Circuit",
		"faction_id": "yuni_geomancers",
		"culture_pack": "geomancers",
		"tent_main": "tents:tn-black-l",
		"tent_side": "tents:tn-black-m",
		"beast": "br_draught_millipede",
		"tack": ["Slot_Tack_LongcrawlerPanniers"],
		"offer_good": "lamp_oil",
		"want_good": "scrap_iron",
		"envoy_title": "Survey-Factor Zuniga Korr",
	},
]

const ROOST_FLYER_ROSTER: Array[Dictionary] = [
	{
		"id": "gi_flyer_mavs_quetzal",
		"name": "Mav's Refuge Quetzal Sky-Envoy Wing",
		"archetype": "inter_hub",
		"home_hub": "mavs_refuge",
		"range_target": "Mav's Crown Hangars <-> Gördar F30 Roost",
		"faction_id": "mavs_refuge",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-m",
		"tent_side": "tents:tn-bell-s",
		"beast": "br_quetzalcoatlus",
		"tack": ["Slot_Tack_SkyScout"],
		"offer_good": "silk_cloth",
		"want_good": "scrap_iron",
		"envoy_title": "Sky-Envoy Maab-Arrun",
	},
	{
		"id": "gi_flyer_pinnacle_wingclaw",
		"name": "Pinnacle Mesa Wingclaw Dispatch Flight",
		"archetype": "inter_hub",
		"home_hub": "pinnacle_rock",
		"range_target": "Pinnacle Upper Mesa <-> Gördar Sky-Roost",
		"faction_id": "beast_rider_confederacy",
		"culture_pack": "beast_riders",
		"tent_main": "tents:tn-cone-m",
		"tent_side": "tents:tn-cone-s",
		"beast": "br_wingclaw_archaeopteryx",
		"tack": ["Slot_Tack_PinnacleLance"],
		"offer_good": "cured_hides",
		"want_good": "bone_spears",
		"envoy_title": "Wing-Courier Bįtł'aa-Kharr",
	},
]

var layout: RefCounted = null
var mat_lib: RefCounted = null
var interiors: RefCounted = null
var fauna_stations: RefCounted = null
var sim_layer: Node3D = null
var party_mode: Node3D = null

var camp_center := Vector3.ZERO
var envoy_pavilion_pos := Vector3.ZERO
var slots: Array[Dictionary] = []
var war_muster_active: bool = false
var _next_roster_idx: int = 6

var stats: Dictionary = {
	"total_berths": 0,
	"bands_pitched": 0,
	"rooted_pitched": 0,
	"inter_hub_pitched": 0,
	"flyer_bands_pitched": 0,
	"trades_completed": 0,
	"treaties_signed": 0,
	"feasts_hosted": 0,
	"tolls_collected_t": 0.0,
}

var ui_layer: CanvasLayer = null
var ui_panel: PanelContainer = null
var _btn_muster: Button = null
var _ui_rows_box: VBoxContainer = null
var _ui_header_lbl: Label = null
var _ui_status_lbl: Label = null
var _ui_refresh_acc: float = 0.0


func _exit_tree() -> void:
	slots.clear()


func setup_all(
	p_layout: RefCounted,
	p_mats: RefCounted,
	p_interiors: RefCounted,
	p_fauna: RefCounted,
	p_sim: Node3D,
	p_party: Node3D,
	suppressed_ui: bool = false
) -> void:
	layout = p_layout
	mat_lib = p_mats
	interiors = p_interiors
	fauna_stations = p_fauna
	sim_layer = p_sim
	party_mode = p_party

	var nc: Dictionary = layout.get("nomad_campground")
	if nc.is_empty():
		return
	camp_center = nc["pos"] as Vector3
	envoy_pavilion_pos = nc["envoy_pos"] as Vector3

	_build_permanent_moot_commons(nc)
	_build_migratory_band_berths(nc)
	if not suppressed_ui:
		_build_diplomacy_ui()
	_sync_stats()


func _market_dest(idx: int) -> Vector3:
	if interiors != null:
		var m_stalls: Array = interiors.get("market_stalls")
		if not m_stalls.is_empty():
			return (m_stalls[idx % m_stalls.size()]["pos"] as Vector3) + Vector3(1.2, 0.0, 1.2)
	return Vector3(0.0, 34.6, 24.0)


func _build_permanent_moot_commons(nc: Dictionary) -> void:
	var perm_grp := Node3D.new()
	perm_grp.name = "GirderMootCommons"
	add_child(perm_grp)

	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
	var ep: Vector3 = envoy_pavilion_pos
	var br_lots: Array = [
		{"id": "moot_council_tent", "key": "beast-riders:br_tent_council", "v": 0, "x": ep.x, "y": ep.y, "z": ep.z, "ry": atan2(camp_center.x - ep.x, camp_center.z - ep.z)},
		{"id": "moot_trader_tent",  "key": "beast-riders:br_tent_trader",  "v": 0, "x": ep.x + 12.0, "y": float(layout.call("terrain_h", ep.x + 12.0, ep.z - 2.0)), "z": ep.z - 2.0, "ry": atan2(camp_center.x - (ep.x + 12.0), camp_center.z - (ep.z - 2.0))},
	]
	var envoy_node: Node3D = br_city.build_plan({"lots": br_lots})
	envoy_node.name = "MootBrokerPavilions"
	perm_grp.add_child(envoy_node)
	if envoy_node.has_meta("door_rig"):
		var edr: Dictionary = envoy_node.get_meta("door_rig") as Dictionary
		if edr.get("root") != null:
			(edr["root"] as Node3D).visible = false
		KratorKitDoors.clear_rig(edr)
	MRArch._build_kit_lot_colliders(br_city, br_lots, envoy_node)

	var stone_st := SurfaceTool.new(); stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood_st := SurfaceTool.new();  wood_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new();  rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for si: int in range(14):
		var sa: float = float(si) / 14.0 * TAU
		var sp := camp_center + Vector3(cos(sa) * 2.35, 0.22, sin(sa) * 2.35)
		MRTerrain._add_oriented_box_mesh(stone_st, sp, Vector3(-sin(sa), 0.0, cos(sa)), Vector3(cos(sa), 0.0, sin(sa)), 0.95, 0.44, 0.58)
	for bi: int in range(8):
		var ba: float = float(bi) / 8.0 * TAU + 0.22
		var bp := camp_center + Vector3(cos(ba) * 5.6, 0.28, sin(ba) * 5.6)
		MRTerrain._add_oriented_box_mesh(wood_st, bp, Vector3(-sin(ba), 0.0, cos(ba)), Vector3(cos(ba), 0.0, sin(ba)), 2.4, 0.42, 0.54)

	var hitch_c := camp_center + Vector3(13.0, 0.0, -10.5)
	hitch_c.y = float(layout.call("terrain_h", hitch_c.x, hitch_c.z))
	for hx_o: float in [-3.4, 0.0, 3.4]:
		MRTerrain._add_oriented_box_mesh(wood_st, hitch_c + Vector3(hx_o, 0.65, 0.0), Vector3.UP, Vector3.RIGHT, 1.3, 0.18, 0.18)
	MRTerrain._add_oriented_box_mesh(wood_st, hitch_c + Vector3(0.0, 1.15, 0.0), Vector3.RIGHT, Vector3.BACK, 7.2, 0.14, 0.14)
	MRTerrain._add_oriented_box_mesh(stone_st, hitch_c + Vector3(0.0, 0.28, 1.8), Vector3.RIGHT, Vector3.BACK, 3.8, 0.52, 0.95)
	MRTerrain._add_oriented_box_mesh(rope_st, hitch_c + Vector3(-1.8, 1.15, 0.2), Vector3.UP, Vector3.RIGHT, 0.85, 0.06, 0.06)

	MRArch._commit_st(perm_grp, "MootHearthStones", stone_st, mat_lib.call("get_mat", "sandstone_hearth"), 1)
	MRArch._commit_st(perm_grp, "MootCouncilLogs", wood_st, mat_lib.call("get_mat", "timber_dark"), 1)
	MRArch._commit_st(perm_grp, "MootHitchRopes", rope_st, mat_lib.call("get_mat", "rope"), 1, false)

	var emb_m := CylinderMesh.new(); emb_m.top_radius = 0.75; emb_m.bottom_radius = 1.65; emb_m.height = 0.48
	var emb_mi := MeshInstance3D.new(); emb_mi.mesh = emb_m; emb_mi.position = camp_center + Vector3(0.0, 0.20, 0.0)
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

	MRArch._spawn_tlaai_totem_post(perm_grp, mat_lib, Vector3(camp_center.x, camp_center.y, camp_center.z - 7.8), str(nc.get("tlaai", "Gördar Nda-Kamp")), "quetzal")


func _make_camp_brazier(parent: Node3D, pos: Vector3) -> Node3D:
	var br_n := Node3D.new()
	br_n.name = "CampBrazier"
	br_n.position = pos
	parent.add_child(br_n)

	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.68
	bowl.bottom_radius = 0.52
	bowl.height = 0.34
	var bowl_mi := MeshInstance3D.new()
	bowl_mi.mesh = bowl
	bowl_mi.position = Vector3(0.0, 0.17, 0.0)
	bowl_mi.material_override = mat_lib.call("get_mat", "sandstone_hearth")
	br_n.add_child(bowl_mi)

	var coal := CylinderMesh.new()
	coal.top_radius = 0.46
	coal.bottom_radius = 0.56
	coal.height = 0.18
	var coal_mi := MeshInstance3D.new()
	coal_mi.mesh = coal
	coal_mi.position = Vector3(0.0, 0.32, 0.0)
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.96, 0.38, 0.08)
	cmat.emission_enabled = true
	cmat.emission = Color(1.0, 0.48, 0.14)
	cmat.emission_energy_multiplier = 2.1
	coal_mi.material_override = cmat
	br_n.add_child(coal_mi)
	return br_n


func _build_migratory_band_berths(nc: Dictionary) -> void:
	slots.clear()
	var pads: Array = nc.get("pads", [])
	var tent_city := KratorMultikitCity.new("res://data/kits", "tents")

	# 1. `6` Ground Grazing-Commons Berths (`4` Rooted + `2` Inter-Hub)
	for i: int in range(pads.size()):
		var pd: Dictionary = pads[i]
		var p_pos: Vector3 = pd["pos"]
		var p_yaw: float = float(pd["yaw"])
		var app_poly := PackedVector2Array([
			Vector2(-525.0, -210.0),
			Vector2(-445.0, -75.0),
			Vector2(camp_center.x, camp_center.z),
			Vector2(p_pos.x, p_pos.z),
		])
		var app_cum := PackedFloat32Array([0.0])
		var app_len: float = 0.0
		for k: int in range(1, app_poly.size()):
			app_len += app_poly[k].distance_to(app_poly[k - 1])
			app_cum.append(app_len)

		var bspec: Dictionary = GROUND_BAND_ROSTER[i % GROUND_BAND_ROSTER.size()].duplicate(true)
		bspec["berth_kind"] = "moot_ground"
		var sroot := Node3D.new()
		sroot.name = "MigratoryBandPad_%d" % i
		add_child(sroot)

		var th := Node3D.new(); th.name = "PitchedTents"; sroot.add_child(th)
		var brazier_g: Node3D = _make_camp_brazier(th, p_pos + Vector3(sin(p_yaw) * 3.4, 0.02, cos(p_yaw) * 3.4))
		var ch := Node3D.new(); ch.name = "PadCargoStack"
		ch.position = p_pos + Vector3(cos(p_yaw) * 4.6 + sin(p_yaw) * 2.2, 0.02, -sin(p_yaw) * 4.6 + cos(p_yaw) * 2.2)
		ch.rotation.y = p_yaw
		sroot.add_child(ch)

		var frec: Dictionary = fauna_stations.call("spawn_convoy_beast", str(bspec["beast"]), bspec["tack"] as Array) if fauna_stations != null else {}
		var broot: Node3D = frec.get("root", null) as Node3D
		if broot != null:
			sroot.add_child(broot)

		var init_st: String = "pitched" if i < 4 else ("arriving" if i == 4 else "away")
		var init_pr: float = 1.0 if i < 4 else (0.50 if i == 4 else 0.0)
		var mount_p := Vector3(p_pos.x + cos(p_yaw) * -6.4, float(layout.call("terrain_h", p_pos.x + cos(p_yaw) * -6.4, p_pos.z - sin(p_yaw) * -6.4)), p_pos.z - sin(p_yaw) * -6.4)
		var mkt_p: Vector3 = _market_dest(i)

		var sd := {
			"pad_idx": slots.size(),
			"berth_kind": "moot_ground",
			"berth_label": "Gördar Commons Pad #%d" % (i + 1),
			"pad_pos": p_pos,
			"pad_yaw": p_yaw,
			"mount_tether_pos": mount_p,
			"market_pos": mkt_p,
			"approach_poly": app_poly,
			"approach_cum": app_cum,
			"approach_len": maxf(1.0, app_len),
			"band": bspec,
			"state": init_st,
			"progress": init_pr,
			"stay_min_left": 210.0 + float(i) * 45.0,
			"away_min_left": 90.0,
			"trade_cd_min": 35.0 + float(i) * 12.0,
			"offer_stock_kg": 36.0,
			"slot_root": sroot,
			"tent_holder": th,
			"brazier_node": brazier_g,
			"main_tent_node": null,
			"side_tent_node": null,
			"cargo_holder": ch,
			"tent_city": tent_city,
			"beast_recs": [frec] if not frec.is_empty() else [],
			"beast_roots": [broot] if broot != null else [],
			"rider_nodes": [],
			"envoy_npc_idx": -1,
		}
		slots.append(sd)
		_rebuild_slot_tents_and_cargo(sd)
		if sim_layer != null:
			sim_layer.call("register_nomad_band_unit", int(sd["pad_idx"]), bspec, p_pos, p_yaw, mount_p, mkt_p, init_st == "pitched")

	# 2. `2` `+180.2 m` Tower Sky-Roost Flyer-Band Berths (`Inter-Hub` Sky Envoys)
	var f_berths: Array = nc.get("flyer_berths", [])
	for fi: int in range(f_berths.size()):
		var fb: Dictionary = f_berths[fi]
		var f_pos: Vector3 = fb["pos"]
		var f_yaw: float = float(fb["yaw"])
		var bay_p: Vector3 = fb["hangar_bay_pos"]
		var lip_p: Vector3 = fb["hangar_lip_pos"]
		var out_v: Vector3 = fb["hangar_out_v"]

		var bspec_f: Dictionary = ROOST_FLYER_ROSTER[fi % ROOST_FLYER_ROSTER.size()].duplicate(true)
		bspec_f["berth_kind"] = "canopy_flyer"
		var sroot_f := Node3D.new()
		sroot_f.name = "SkyRoostFlyerBerth_%d" % fi
		add_child(sroot_f)

		var th_f := Node3D.new(); th_f.name = "FlyerRoostTents"; sroot_f.add_child(th_f)
		var brazier_f: Node3D = _make_camp_brazier(th_f, f_pos + Vector3(sin(f_yaw) * 2.9, 0.02, cos(f_yaw) * 2.9))
		var ch_f := Node3D.new(); ch_f.name = "FlyerRoostCargo"
		ch_f.position = f_pos + Vector3(2.8, 0.04, -1.8)
		sroot_f.add_child(ch_f)

		var frec_f: Dictionary = fauna_stations.call("spawn_convoy_beast", str(bspec_f["beast"]), bspec_f["tack"] as Array) if fauna_stations != null else {}
		var broot_f: Node3D = frec_f.get("root", null) as Node3D
		var rider_list_f: Array = []
		if broot_f != null:
			sroot_f.add_child(broot_f)
			var r_fig_f: Node3D = MavsRefugeNomadCamp._attach_flyer_rider_fig(broot_f, str(bspec_f["beast"]), str(bspec_f.get("culture_pack", "beast_riders")), 60 + fi)
			if r_fig_f != null:
				rider_list_f.append(r_fig_f)

		var init_st_f: String = "pitched" if fi == 0 else "arriving"
		var init_pr_f: float = 1.0 if fi == 0 else 0.84
		var sky_entry: Vector3 = lip_p + out_v * 460.0 + Vector3(0.0, 52.0, 65.0)
		var mkt_p_f: Vector3 = _market_dest(6 + fi)

		var sd_f := {
			"pad_idx": slots.size(),
			"berth_kind": "canopy_flyer",
			"berth_label": "%s (+180 m Sky-Roost)" % str(fb["plat_name"]),
			"pad_pos": f_pos,
			"pad_yaw": f_yaw,
			"mount_tether_pos": bay_p,
			"hangar_bay_pos": bay_p,
			"hangar_lip_pos": lip_p,
			"hangar_out_v": out_v,
			"sky_entry_pos": sky_entry,
			"market_pos": mkt_p_f,
			"approach_len": sky_entry.distance_to(lip_p),
			"band": bspec_f,
			"state": init_st_f,
			"progress": init_pr_f,
			"stay_min_left": 230.0,
			"away_min_left": 110.0,
			"trade_cd_min": 40.0,
			"offer_stock_kg": 30.0,
			"slot_root": sroot_f,
			"tent_holder": th_f,
			"brazier_node": brazier_f,
			"main_tent_node": null,
			"side_tent_node": null,
			"cargo_holder": ch_f,
			"tent_city": tent_city,
			"beast_recs": [frec_f] if not frec_f.is_empty() else [],
			"beast_roots": [broot_f] if broot_f != null else [],
			"rider_nodes": rider_list_f,
			"envoy_npc_idx": -1,
		}
		slots.append(sd_f)
		_rebuild_slot_tents_and_cargo(sd_f)
		if sim_layer != null:
			sim_layer.call("register_nomad_band_unit", int(sd_f["pad_idx"]), bspec_f, f_pos, f_yaw, bay_p, mkt_p_f, init_st_f == "pitched")

	if sim_layer != null:
		var named_arr: Array = sim_layer.get("named_npcs")
		for ni: int in range(named_arr.size()):
			var nd: Dictionary = named_arr[ni]
			if str(nd.get("id", "")).begins_with("named_nomad_envoy_"):
				var pidx: int = int(str(nd["id"]).trim_prefix("named_nomad_envoy_"))
				if pidx >= 0 and pidx < slots.size():
					slots[pidx]["envoy_npc_idx"] = ni
		_update_band_positions_and_poses(0.0)


func _is_on_ground_state(st: String) -> bool:
	return st in ["claiming_setup", "pitched", "striking_boarding"]


func _sync_slot_visibility(slot_d: Dictionary) -> void:
	var st_s: String = str(slot_d["state"])
	var u: float = clampf(float(slot_d.get("progress", 0.0)), 0.0, 1.0)
	var camp_active: bool = _is_on_ground_state(st_s)
	var is_away: bool = (st_s == "away")

	var show_brazier: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.20) or (st_s == "striking_boarding" and u < 0.85)
	var show_main_t: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.50) or (st_s == "striking_boarding" and u < 0.72)
	var show_side_t: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.78) or (st_s == "striking_boarding" and u < 0.48)
	var show_cargo: bool = (st_s == "pitched") or (st_s == "claiming_setup" and u >= 0.92) or (st_s == "striking_boarding" and u < 0.22)

	var th: Node3D = slot_d["tent_holder"]
	th.visible = camp_active
	th.process_mode = Node.PROCESS_MODE_INHERIT if camp_active else Node.PROCESS_MODE_DISABLED
	var br_n: Node3D = slot_d.get("brazier_node") as Node3D
	if br_n != null and is_instance_valid(br_n):
		br_n.visible = show_brazier
	var mt_n: Node3D = slot_d.get("main_tent_node") as Node3D
	if mt_n != null and is_instance_valid(mt_n):
		mt_n.visible = show_main_t
		mt_n.process_mode = Node.PROCESS_MODE_INHERIT if show_main_t else Node.PROCESS_MODE_DISABLED
	var st_n: Node3D = slot_d.get("side_tent_node") as Node3D
	if st_n != null and is_instance_valid(st_n):
		st_n.visible = show_side_t
		st_n.process_mode = Node.PROCESS_MODE_INHERIT if show_side_t else Node.PROCESS_MODE_DISABLED
	(slot_d["cargo_holder"] as Node3D).visible = show_cargo

	var rider_mounted: bool = (st_s in ["arriving", "departing"]) or (st_s == "striking_boarding" and u >= 0.90)
	for rn_v: Variant in (slot_d.get("rider_nodes", []) as Array):
		var rn: Node3D = rn_v as Node3D
		if rn != null and is_instance_valid(rn):
			rn.visible = rider_mounted and (not is_away)

	for br_v: Variant in (slot_d["beast_roots"] as Array):
		var br: Node3D = br_v as Node3D
		if br != null and is_instance_valid(br):
			br.visible = not is_away


func _rebuild_slot_tents_and_cargo(slot_d: Dictionary) -> void:
	var th: Node3D = slot_d["tent_holder"]
	for ch: Node in th.get_children():
		if ch.name != "CampBrazier":
			ch.free()
	var ch_c: Node3D = slot_d["cargo_holder"]
	for cc: Node in ch_c.get_children():
		cc.free()

	var b: Dictionary = slot_d["band"]
	var p_pos: Vector3 = slot_d["pad_pos"]
	var p_yaw: float = float(slot_d["pad_yaw"])
	var bkind: String = str(slot_d["berth_kind"])
	var t_city: KratorMultikitCity = slot_d["tent_city"]

	var right_v := Vector3(cos(p_yaw), 0.0, -sin(p_yaw))
	var back_v := Vector3(-sin(p_yaw), 0.0, -cos(p_yaw))
	var surf_fn: String = "mesa_surface_y" if (layout != null and layout.has_method("mesa_surface_y")) else "terrain_h"
	var side_p: Vector3 = p_pos - right_v * (3.6 if bkind == "canopy_flyer" else 5.8) + back_v * 1.2
	side_p.y = p_pos.y if bkind == "canopy_flyer" else float(layout.call(surf_fn, side_p.x, side_p.z))

	var main_lots: Array = [
		{"id": "pad_main", "key": str(b["tent_main"]), "v": 0, "x": p_pos.x, "y": p_pos.y, "z": p_pos.z, "ry": p_yaw},
	]
	var built_main: Node3D = t_city.build_plan({"lots": main_lots})
	built_main.name = "MainTent"
	th.add_child(built_main)
	MRArch._build_kit_lot_colliders(t_city, main_lots, built_main)
	slot_d["main_tent_node"] = built_main

	var side_lots: Array = [
		{"id": "pad_side", "key": str(b["tent_side"]), "v": 0, "x": side_p.x, "y": side_p.y, "z": side_p.z, "ry": p_yaw + 0.35},
	]
	var built_side: Node3D = t_city.build_plan({"lots": side_lots})
	built_side.name = "SideTent"
	th.add_child(built_side)
	MRArch._build_kit_lot_colliders(t_city, side_lots, built_side)
	slot_d["side_tent_node"] = built_side

	var offer_kg: float = float(slot_d.get("offer_stock_kg", 0.0))
	if sim_layer != null and sim_layer.get("item_catalog") != null and offer_kg >= 2.0:
		var icat: KratorItemCatalog = sim_layer.get("item_catalog")
		var vis_g: String = str(sim_layer.call("_vis_good", str(b["offer_good"])))
		var c_node: Node3D = icat.instantiate_cargo(vis_g, minf(offer_kg, 36.0), str(b["culture_pack"]), {
			"bed": Vector2(1.6, 1.3), "height": 1.0, "packed": true,
		})
		if c_node != null:
			ch_c.add_child(c_node)

	_sync_slot_visibility(slot_d)


func _set_slot_state(slot_d: Dictionary, new_state: String) -> void:
	var prev_st: String = str(slot_d["state"])
	slot_d["state"] = new_state
	_sync_slot_visibility(slot_d)
	var prev_on: bool = _is_on_ground_state(prev_st)
	var new_on: bool = _is_on_ground_state(new_state)
	if sim_layer != null:
		if prev_on != new_on:
			sim_layer.call(
				"set_nomad_band_pitched",
				int(slot_d["pad_idx"]),
				new_on,
				slot_d["pad_pos"] as Vector3,
				float(slot_d["pad_yaw"]),
				slot_d["mount_tether_pos"] as Vector3,
				slot_d["market_pos"] as Vector3,
				slot_d["band"] as Dictionary
			)
		var landing_p: Vector3 = slot_d.get("hangar_bay_pos", slot_d["mount_tether_pos"]) as Vector3
		var pad_p: Vector3 = slot_d["pad_pos"] as Vector3
		var p_yaw: float = float(slot_d["pad_yaw"])
		if new_state == "claiming_setup":
			sim_layer.call("set_nomad_band_stage_override", int(slot_d["pad_idx"]), landing_p if prev_st == "arriving" else null, pad_p, p_yaw, "CLAIM")
		elif new_state == "striking_boarding":
			sim_layer.call("set_nomad_band_stage_override", int(slot_d["pad_idx"]), null, pad_p, p_yaw, "STRIKE")
		else:
			sim_layer.call("set_nomad_band_stage_override", int(slot_d["pad_idx"]), null, null, p_yaw, "")


func toggle_war_muster(force: Variant = null) -> bool:
	var want: bool = bool(force) if force is bool else (not war_muster_active)
	return set_war_muster(want, true)


func set_war_muster(active: bool, snap_pitched: bool = true) -> bool:
	war_muster_active = active
	if active:
		for sd: Dictionary in slots:
			sd["stay_min_left"] = maxf(float(sd["stay_min_left"]), 420.0)
			if snap_pitched:
				sd["progress"] = 1.0
				_set_slot_state(sd, "pitched")
				_rebuild_slot_tents_and_cargo(sd)
			elif str(sd["state"]) != "pitched":
				sd["progress"] = maxf(0.75, float(sd["progress"]))
				_set_slot_state(sd, "arriving")
		_post_camp_news({"name": "The Gördar Muster Bell", "faction_id": "girder_freeport"}, "recalled all 8 rooted vale & inter-hub sky bands to Gördar")
	_update_band_positions_and_poses(0.0)
	_sync_stats()
	if ui_panel != null and ui_panel.visible:
		_refresh_diplomacy_ui()
	return war_muster_active


static func _sample_poly(poly: PackedVector2Array, cum: PackedFloat32Array, dist: float) -> Dictionary:
	if poly.size() < 2:
		return {"pos": poly[0] if poly.size() == 1 else Vector2.ZERO, "dir": Vector2(0, 1)}
	var total: float = cum[cum.size() - 1]
	var s: float = clampf(dist, 0.0, total)
	var lo: int = 0
	var hi: int = cum.size() - 1
	while hi - lo > 1:
		var mid: int = (lo + hi) >> 1
		if cum[mid] <= s:
			lo = mid
		else:
			hi = mid
	var seg: float = maxf(0.01, cum[hi] - cum[lo])
	var t: float = clampf((s - cum[lo]) / seg, 0.0, 1.0)
	return {"pos": poly[lo].lerp(poly[hi], t), "dir": (poly[hi] - poly[lo]).normalized()}


func step_camp_sim(dt_min: float) -> void:
	if dt_min <= 0.0:
		return
	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		var b: Dictionary = slot_d["band"]
		var is_rooted: bool = str(b.get("archetype", "rooted")) == "rooted"
		var is_flyer: bool = str(slot_d["berth_kind"]) == "canopy_flyer"
		var spd_m: float = (18.0 if is_flyer else 3.0) * (3.5 if war_muster_active else 1.0)

		if st_s == "arriving":
			var prog: float = float(slot_d["progress"]) + (dt_min * spd_m) / maxf(25.0, float(slot_d["approach_len"]))
			if prog >= 1.0:
				slot_d["progress"] = 0.0
				_set_slot_state(slot_d, "claiming_setup")
				_post_camp_news(b, ("landed at Sky-Roost & disembarked to claim %s" if is_flyer else "arrived & began pitching camp at %s") % str(slot_d["berth_label"]))
			else:
				slot_d["progress"] = prog
		elif st_s == "claiming_setup":
			var setup_dur_m: float = 4.5 if war_muster_active else 14.0
			var prog_s: float = float(slot_d["progress"]) + dt_min / setup_dur_m
			if prog_s >= 1.0:
				slot_d["progress"] = 1.0
				slot_d["stay_min_left"] = 280.0 if is_rooted else 190.0
				slot_d["trade_cd_min"] = 30.0
				_set_slot_state(slot_d, "pitched")
			else:
				slot_d["progress"] = prog_s
				_sync_slot_visibility(slot_d)
				if sim_layer != null and prog_s >= 0.35:
					sim_layer.call("set_nomad_band_stage_override", int(slot_d["pad_idx"]), null, slot_d["pad_pos"] as Vector3, float(slot_d["pad_yaw"]), "SETUP")
		elif st_s == "pitched":
			var cd: float = float(slot_d["trade_cd_min"]) - dt_min
			if cd <= 0.0:
				cd = 55.0
				_execute_band_trade(slot_d, 6.0, false)
			slot_d["trade_cd_min"] = cd
			if not war_muster_active:
				var left_m: float = float(slot_d["stay_min_left"]) - dt_min
				slot_d["stay_min_left"] = left_m
				if left_m <= 0.0:
					slot_d["progress"] = 0.0
					_set_slot_state(slot_d, "striking_boarding")
		elif st_s == "striking_boarding":
			if war_muster_active:
				slot_d["progress"] = 1.0
				_set_slot_state(slot_d, "pitched")
				continue
			var strike_dur_m: float = 12.0
			var prog_k: float = float(slot_d["progress"]) + dt_min / strike_dur_m
			if prog_k >= 1.0:
				slot_d["progress"] = 1.0
				_set_slot_state(slot_d, "departing")
				if is_flyer:
					_post_camp_news(b, "struck camp on %s, embarked onto flyer mounts & took wing" % str(slot_d["berth_label"]))
			else:
				slot_d["progress"] = prog_k
				_sync_slot_visibility(slot_d)
				if sim_layer != null:
					var land_dest: Vector3 = slot_d.get("hangar_bay_pos", slot_d["mount_tether_pos"]) as Vector3
					var tgt_k: Vector3 = land_dest if prog_k >= 0.68 else (slot_d["pad_pos"] as Vector3)
					sim_layer.call("set_nomad_band_stage_override", int(slot_d["pad_idx"]), null, tgt_k, float(slot_d["pad_yaw"]), "CLAIM" if prog_k >= 0.68 else "STRIKE")
		elif st_s == "departing":
			if war_muster_active:
				_set_slot_state(slot_d, "arriving")
				continue
			var prog2: float = float(slot_d["progress"]) - (dt_min * spd_m) / maxf(25.0, float(slot_d["approach_len"]))
			if prog2 <= 0.0:
				slot_d["progress"] = 0.0
				slot_d["away_min_left"] = 70.0 if is_rooted else 155.0
				_set_slot_state(slot_d, "away")
			else:
				slot_d["progress"] = prog2
		elif st_s == "away":
			var away_l: float = float(slot_d["away_min_left"]) - dt_min
			slot_d["away_min_left"] = away_l
			if war_muster_active or away_l <= 0.0:
				if not is_rooted and not is_flyer:
					var cand_b: Dictionary = GROUND_BAND_ROSTER[_next_roster_idx % GROUND_BAND_ROSTER.size()].duplicate(true)
					_next_roster_idx += 1
					cand_b["berth_kind"] = "moot_ground"
					slot_d["band"] = cand_b
				slot_d["offer_stock_kg"] = 36.0
				slot_d["progress"] = 0.04
				_set_slot_state(slot_d, "arriving")
				_rebuild_slot_tents_and_cargo(slot_d)
	_sync_stats()


func step_camp_visual(dt: float, _viewer_pos: Vector3) -> void:
	_update_band_positions_and_poses(dt)
	if ui_panel != null and ui_panel.visible:
		_ui_refresh_acc += dt
		if _ui_refresh_acc >= 0.35:
			_ui_refresh_acc = 0.0
			_refresh_diplomacy_ui()


func _update_band_positions_and_poses(dt: float) -> void:
	var cmin: float = float(sim_layer.get("clock_min")) if sim_layer != null else 840.0
	var hr: float = fposmod(cmin / 60.0, 24.0)
	var asleep_hr: bool = (hr >= 23.0 or hr < 5.2)

	for slot_d: Dictionary in slots:
		var st_s: String = str(slot_d["state"])
		if st_s == "away":
			continue
		var bkind: String = str(slot_d["berth_kind"])
		var p_pos: Vector3 = slot_d["pad_pos"]
		var p_yaw: float = float(slot_d["pad_yaw"])
		var b_roots: Array = slot_d["beast_roots"]
		var b_recs: Array = slot_d["beast_recs"]

		if bkind == "canopy_flyer":
			var bay_p: Vector3 = slot_d["hangar_bay_pos"]
			var lip_p: Vector3 = slot_d["hangar_lip_pos"]
			var out_v: Vector3 = slot_d["hangar_out_v"]
			var sky_p: Vector3 = slot_d["sky_entry_pos"]
			var flying: bool = st_s in ["arriving", "departing"]
			var u_f: float = clampf(float(slot_d["progress"]), 0.0, 1.0)
			if not b_roots.is_empty():
				var froot: Node3D = b_roots[0] as Node3D
				var frec_f: Dictionary = b_recs[0] if not b_recs.is_empty() else {}
				if froot != null and is_instance_valid(froot):
					if flying:
						var p_mid: Vector3 = lip_p + out_v * 34.0 + Vector3(0.0, 10.0, 0.0)
						froot.position = sky_p.lerp(p_mid, minf(1.0, u_f * 1.35)).lerp(lip_p, u_f * u_f)
						var fwd_f: Vector3 = (lip_p - sky_p).normalized() * (1.0 if st_s == "arriving" else -1.0)
						froot.rotation = Vector3(0.0, atan2(fwd_f.x, fwd_f.z), sin(u_f * PI) * 0.16)
					else:
						var is_bat_r: bool = str((slot_d["band"] as Dictionary).get("beast", "")) == "br_nightwing_bat"
						froot.position = bay_p + Vector3(0.0, 1.45 if is_bat_r else 0.0, 0.0)
						froot.rotation = Vector3(0.0, atan2(out_v.x, out_v.z), 0.0)
					if fauna_stations != null and not frec_f.is_empty():
						fauna_stations.call("animate_external_beast", frec_f, dt, 12.0 if flying else 0.0)
		else:
			var cur_xz := Vector2(p_pos.x, p_pos.z)
			var cur_yaw: float = p_yaw
			var moving: bool = st_s in ["arriving", "departing"]
			if moving:
				var s_d: float = clampf(float(slot_d["progress"]), 0.0, 1.0) * float(slot_d["approach_len"])
				var smp: Dictionary = _sample_poly(slot_d["approach_poly"] as PackedVector2Array, slot_d["approach_cum"] as PackedFloat32Array, s_d)
				cur_xz = smp["pos"] as Vector2
				var d2: Vector2 = (smp["dir"] as Vector2) * (1.0 if st_s == "arriving" else -1.0)
				if d2.length_squared() > 1e-4:
					cur_yaw = atan2(d2.x, d2.y)
			else:
				var tp: Vector3 = slot_d["mount_tether_pos"]
				cur_xz = Vector2(tp.x, tp.z)

			if not b_roots.is_empty():
				var broot: Node3D = b_roots[0] as Node3D
				var frec_g: Dictionary = b_recs[0] if not b_recs.is_empty() else {}
				if broot != null and is_instance_valid(broot):
					var g_fn: String = "mesa_surface_y" if (layout != null and layout.has_method("mesa_surface_y")) else "terrain_h"
					# (KBeast: it walks beside its band's place on the road, and comes round to its tether)
					var dt_w: float = KBeast.world_s(cmin - float(slot_d.get("beast_at", cmin)))
					slot_d["beast_at"] = cmin
					var o_b := {"len": KBeast.length_of(str(frec_g.get("species", ""))), "seed": slots.find(slot_d), "yaw": cur_yaw}
					var r_b: Dictionary
					if moving:
						var dir_b := Vector2(sin(cur_yaw), cos(cur_yaw))
						r_b = KBeast.on_road(slot_d, cur_xz, cur_xz + dir_b * KBeast.AHEAD_M, dir_b, true, dt_w,
							3.0 * (3.5 if war_muster_active else 1.0) * KGamePace.game_min_per_s(), o_b)
					else:
						if not (slot_d.get("bm_p") is Vector2) or (slot_d["bm_p"] as Vector2).distance_to(cur_xz) > KBeast.LOST_M:
							KBeast.place(slot_d, cur_xz, cur_yaw)
						r_b = KBeast.go(slot_d, cur_xz, dt_w, KGamePace.TOWN_CARAVAN_MPS, o_b)
					var bp: Vector2 = r_b["pos"]
					broot.position = Vector3(bp.x, float(layout.call(g_fn, bp.x, bp.y)), bp.y)
					broot.rotation.y = float(r_b["yaw"])
					if not frec_g.is_empty():
						KBeast.legs(frec_g, float(r_b["v"]), dt_w)

			var nidx: int = int(slot_d.get("envoy_npc_idx", -1))
			if sim_layer != null:
				var named_arr: Array = sim_layer.get("named_npcs")
				if nidx >= 0 and nidx < named_arr.size():
					var nd: Dictionary = named_arr[nidx]
					var b_info: Dictionary = slot_d["band"]
					var p_nm_e: String = str(nd.get("person_name", ""))
					nd["name"] = ("%s · %s" % [p_nm_e, str(b_info["envoy_title"])]) if p_nm_e != "" else str(b_info["envoy_title"])
					var duty_xz: Vector2 = cur_xz + Vector2(sin(cur_yaw) * 3.2, cos(cur_yaw) * 3.2) if moving else Vector2(p_pos.x + sin(p_yaw) * 3.4, p_pos.z + cos(p_yaw) * 3.4)
					var duty_p := Vector3(duty_xz.x, float(layout.call("terrain_h", duty_xz.x, duty_xz.y)), duty_xz.y)
					nd["duty_pos"] = duty_p
					nd["duty_yaw"] = cur_yaw
					if not moving and sim_layer.get("needs_m") != null:
						# (pitched, the envoy is one of the town's people: its duty stands at the camp and it walks there)
						nd["work_pos"] = duty_p
					elif not asleep_hr:
						nd["pos"] = duty_p
						nd["yaw"] = cur_yaw
						nd["act"] = "WORK"


func _sync_stats() -> void:
	var n_p: int = 0
	var n_r: int = 0
	var n_i: int = 0
	var n_f: int = 0
	for s: Dictionary in slots:
		if _is_on_ground_state(str(s["state"])):
			n_p += 1
			if str((s["band"] as Dictionary).get("archetype", "rooted")) == "rooted":
				n_r += 1
			else:
				n_i += 1
			if str(s["berth_kind"]) == "canopy_flyer":
				n_f += 1
	stats["total_berths"] = slots.size()
	stats["bands_pitched"] = n_p
	stats["rooted_pitched"] = n_r
	stats["inter_hub_pitched"] = n_i
	stats["flyer_bands_pitched"] = n_f


func get_band_relation(faction_id: String) -> float:
	if party_mode == null or party_mode.get("polities") == null:
		return 0.0
	var pol: KSimWorldPolities = party_mode.get("polities")
	if not pol.factions.has("girder_freeport") or not pol.factions.has(faction_id):
		return 0.0
	var gf: KSimFaction = pol.factions["girder_freeport"]
	return float(gf.relations.get(faction_id, 0.0))


func trade_with_slot(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Migratory band is currently away or in transit."}
	return _execute_band_trade(slot_d, 8.0, true)


func _execute_band_trade(slot_d: Dictionary, lot_kg: float, player_triggered: bool) -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	var b: Dictionary = slot_d["band"]
	var g_in: String = str(b["offer_good"])
	var g_out: String = str(b["want_good"])
	var avail_offer: float = float(slot_d.get("offer_stock_kg", 0.0))
	if avail_offer < 2.0:
		return {"ok": false, "msg": "%s has sold out its current migratory pack." % str(b["name"])}

	var buy_kg: float = minf(lot_kg, avail_offer)
	var holds_dict: Dictionary = sim_layer.get("holds")
	var ledger_dict: Dictionary = sim_layer.get("ledger")
	var money_dict: Dictionary = sim_layer.get("money")
	var deposited: bool = false
	for hid_k: Variant in holds_dict.keys():
		var hd: Dictionary = holds_dict[hid_k]
		if bool(sim_layer.call("_can_deposit_into_hold", hd, g_in, buy_kg)):
			var st: Dictionary = hd["stocks"]
			st[g_in] = float(st.get(g_in, 0.0)) + buy_kg
			(ledger_dict[g_in] as Dictionary)["imported"] = float((ledger_dict[g_in] as Dictionary)["imported"]) + buy_kg
			hd["dirty"] = true
			deposited = true
			break
	if not deposited:
		return {"ok": false, "msg": "Girder storehouses have no free bin capacity for %s." % g_in}

	slot_d["offer_stock_kg"] = maxf(0.0, avail_offer - buy_kg)

	var exported_kg: float = 0.0
	var p_in: float = maxf(0.25, float(sim_layer.call("get_unit_price", g_in)))
	var p_out: float = maxf(0.25, float(sim_layer.call("get_unit_price", g_out)))
	var want_target: float = clampf(buy_kg * (p_in / p_out) * 0.85, 1.5, buy_kg * 1.25)
	for hid_k2: Variant in holds_dict.keys():
		var hd2: Dictionary = holds_dict[hid_k2]
		var st2: Dictionary = hd2["stocks"]
		var have_out: float = float(st2.get(g_out, 0.0))
		if have_out >= 1.0:
			var take_kg: float = minf(have_out, want_target)
			st2[g_out] = have_out - take_kg
			(ledger_dict[g_out] as Dictionary)["exported"] = float((ledger_dict[g_out] as Dictionary)["exported"]) + take_kg
			hd2["dirty"] = true
			exported_kg = take_kg
			break

	var toll_t: float = 3.5
	money_dict["treasury"] = float(money_dict["treasury"]) + toll_t
	money_dict["imported"] = float(money_dict["imported"]) + toll_t
	_transfer_polity_talents(str(b["faction_id"]), "girder_freeport", toll_t, "girder_moot_grazing_toll")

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
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band must be pitched at Gördar to seal a compact."}
	var money_dict: Dictionary = sim_layer.get("money")
	if sim_layer == null or float(money_dict["treasury"]) < 20.0:
		return {"ok": false, "msg": "Requires 20.0 Talents in Girder Refuge treasury for treaty gift."}

	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var gift_t: float = 20.0
	money_dict["treasury"] = float(money_dict["treasury"]) - gift_t
	money_dict["exported"] = float(money_dict["exported"]) + gift_t
	_transfer_polity_talents("girder_freeport", fid, gift_t, "girder_grazing_compact")

	if party_mode != null and party_mode.get("polities") != null:
		var pol: KSimWorldPolities = party_mode.get("polities")
		if pol.factions.has("girder_freeport") and pol.factions.has(fid):
			var gf: KSimFaction = pol.factions["girder_freeport"]
			var bf: KSimFaction = pol.factions[fid]
			KSimFaction.establish_treaty(gf, bf, "safe_conduct", 16.0)
			gf.shift_relation(fid, 15.0)
			bf.shift_relation("girder_freeport", 15.0)

	slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 120.0
	stats["treaties_signed"] = int(stats["treaties_signed"]) + 1
	_post_camp_news(b, "sealed a Grazing & Refuge Safe-Conduct Compact (+15 standing)")
	return {"ok": true, "msg": "Sealed Grazing Compact with %s (+15 relation, -20.0 T gift)." % str(b["name"])}


func sponsor_clan_moot_feast() -> Dictionary:
	if sim_layer == null:
		return {"ok": false, "msg": "Sim layer unavailable."}
	var meat_ok: bool = _consume_from_holds(["roasted_meat", "dried_fish"], 4.0)
	var ale_ok: bool = _consume_from_holds(["fungus_ale", "glow_fungus"], 4.0)
	if not meat_ok and not ale_ok:
		return {"ok": false, "msg": "Insufficient feast provisions in Girder holds."}

	for slot_d: Dictionary in slots:
		if str(slot_d["state"]) == "pitched":
			var b: Dictionary = slot_d["band"]
			_shift_band_relation(str(b["faction_id"]), 10.0)
			slot_d["stay_min_left"] = float(slot_d["stay_min_left"]) + 90.0
	if party_mode != null and party_mode.get("unrest_bowl") != null:
		(party_mode.get("unrest_bowl") as RefCounted).call("relieve", "relief", float(sim_layer.get("clock_min")))
	stats["feasts_hosted"] = int(stats["feasts_hosted"]) + 1
	_post_camp_news({"name": "The Gördar Assembly Hall", "faction_id": "girder_freeport"}, "kindled a Moot-Fire Feast for all local & visiting migratory bands (+10 standing)")
	return {"ok": true, "msg": "Moot-Fire Feast hosted! +10 standing with all pitched migratory bands."}


func levy_toll_and_expel(pad_idx: int) -> Dictionary:
	if pad_idx < 0 or pad_idx >= slots.size():
		return {"ok": false, "msg": "Invalid camp berth."}
	var slot_d: Dictionary = slots[pad_idx]
	if str(slot_d["state"]) != "pitched":
		return {"ok": false, "msg": "Band is not currently pitched."}
	var b: Dictionary = slot_d["band"]
	var fid: String = str(b["faction_id"])
	var fine_t: float = 25.0
	if sim_layer != null:
		var money_dict: Dictionary = sim_layer.get("money")
		money_dict["treasury"] = float(money_dict["treasury"]) + fine_t
		money_dict["imported"] = float(money_dict["imported"]) + fine_t
	_transfer_polity_talents(fid, "girder_freeport", fine_t, "girder_extraordinary_levy")
	_shift_band_relation(fid, -18.0)

	_set_slot_state(slot_d, "departing")
	stats["tolls_collected_t"] = float(stats["tolls_collected_t"]) + fine_t
	_post_camp_news(b, "struck camp after Gördar Scrap-Wardens levied a 25-Talent grazing fine (-18 standing)")
	return {"ok": true, "msg": "Levied +25.0 Talents & ordered %s to strike camp (-18 relation)." % str(b["name"])}


func _consume_from_holds(candidates: Array[String], need_kg: float) -> bool:
	var holds_dict: Dictionary = sim_layer.get("holds")
	var ledger_dict: Dictionary = sim_layer.get("ledger")
	for g: String in candidates:
		for hid_k: Variant in holds_dict.keys():
			var hd: Dictionary = holds_dict[hid_k]
			var st: Dictionary = hd["stocks"]
			var cur: float = float(st.get(g, 0.0))
			if cur >= need_kg:
				st[g] = cur - need_kg
				(ledger_dict[g] as Dictionary)["consumed"] = float((ledger_dict[g] as Dictionary)["consumed"]) + need_kg
				hd["dirty"] = true
				return true
	return false


func _transfer_polity_talents(from_id: String, to_id: String, amount_t: float, reason: String) -> void:
	if party_mode == null or party_mode.get("polities") == null:
		return
	var pol: KSimWorldPolities = party_mode.get("polities")
	if not pol.factions.has(from_id) or not pol.factions.has(to_id):
		return
	var fa: KSimFaction = pol.factions[from_id]
	var fb: KSimFaction = pol.factions[to_id]
	var amt: float = minf(fa.treasury_talents * 0.25, amount_t)
	if amt > 0.01:
		KSimFaction.transfer_talents(fa, fb, amt, reason, 0, 0.1)


func _shift_band_relation(fid: String, delta: float) -> void:
	if party_mode == null or party_mode.get("polities") == null:
		return
	var pol: KSimWorldPolities = party_mode.get("polities")
	if pol.factions.has("girder_freeport") and pol.factions.has(fid):
		(pol.factions["girder_freeport"] as KSimFaction).shift_relation(fid, delta)
		(pol.factions[fid] as KSimFaction).shift_relation("girder_freeport", delta)


func _post_camp_news(b: Dictionary, event_s: String) -> void:
	if party_mode == null or party_mode.get("news") == null or sim_layer == null:
		return
	var cmin: float = float(sim_layer.get("clock_min"))
	var news_obj: RefCounted = party_mode.get("news")
	var nid: String = str(news_obj.call("add", {
		"kind": "caravan",
		"about": str(b.get("faction_id", "girder_freeport")),
		"where": "girder_migratory_moot",
		"born": cmin,
		"weight": 0.72,
		"tone": 0.35,
		"official": false,
		"topic": "migratory_moot",
		"text": "%s %s." % [str(b.get("name", "Migratory band")), event_s],
	}))
	news_obj.call("learn", "named_scrap_warden", nid, cmin)


func is_viewer_in_campground(pos: Vector3, max_r: float = 54.0) -> bool:
	if camp_center != Vector3.ZERO and Vector2(pos.x - camp_center.x, pos.z - camp_center.z).length() <= max_r and absf(pos.y - camp_center.y) < 18.0:
		return true
	for sd: Dictionary in slots:
		if str(sd["state"]) == "pitched" and pos.distance_to(sd["pad_pos"] as Vector3) <= 18.0:
			return true
	return false


func toggle_diplomacy_panel(force: Variant = null) -> void:
	if ui_panel == null:
		_build_diplomacy_ui()
	var next_v: bool = bool(force) if force is bool else (not ui_panel.visible)
	ui_panel.visible = next_v
	if next_v:
		_refresh_diplomacy_ui()


func _build_diplomacy_ui() -> void:
	if ui_layer != null:
		return
	ui_layer = CanvasLayer.new()
	ui_layer.name = "GirderMigratoryMootLayer"
	ui_layer.layer = 18
	add_child(ui_layer)

	ui_panel = PanelContainer.new()
	ui_panel.name = "GirderMigratoryMootPanel"
	ui_panel.visible = false
	ui_panel.set_anchors_preset(Control.PRESET_CENTER)
	ui_panel.custom_minimum_size = Vector2(900.0, 510.0)
	ui_panel.offset_left = -450.0
	ui_panel.offset_right = 450.0
	ui_panel.offset_top = -255.0
	ui_panel.offset_bottom = 255.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.085, 0.068, 0.052, 0.96)
	sb.border_color = Color(0.84, 0.56, 0.26, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	ui_panel.add_theme_stylebox_override("panel", sb)
	ui_layer.add_child(ui_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	ui_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var ttl := Label.new()
	ttl.text = "GÖRDAR NDA-KAMP  ·  8-BERTH MIGRATORY BAND MOOT, SKY-ROOSTS & BROKER"
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.add_theme_font_size_override("font_size", 15)
	ttl.add_theme_color_override("font_color", Color(0.96, 0.80, 0.46))
	hdr.add_child(ttl)

	_btn_muster = Button.new()
	_btn_muster.text = "Recall All 8 Bands [U]"
	_btn_muster.pressed.connect(func() -> void:
		var wm := toggle_war_muster()
		if _ui_status_lbl != null:
			_ui_status_lbl.text = "Gördar Band Muster ACTIVE: all 8 vale & sky-roost bands converged!" if wm else "Band Muster stood down."
		_refresh_diplomacy_ui()
	)
	hdr.add_child(_btn_muster)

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
	_ui_status_lbl.text = "Rooted vale bands cycle local pastures & scrap-pits; Inter-Hub caravans & flyer wings link Mav's Refuge & Pinnacle Rock."
	_ui_status_lbl.add_theme_font_size_override("font_size", 12)
	_ui_status_lbl.add_theme_color_override("font_color", Color(0.58, 0.92, 0.66))
	vbox.add_child(_ui_status_lbl)


func _refresh_diplomacy_ui() -> void:
	if _ui_rows_box == null:
		return
	for ch: Node in _ui_rows_box.get_children():
		ch.queue_free()

	if _btn_muster != null:
		_btn_muster.text = "Stand Down Muster [U]" if war_muster_active else "Recall All 8 Bands [U]"

	var treas: float = float((sim_layer.get("money") as Dictionary).get("treasury", 0.0)) if sim_layer != null else 0.0
	if _ui_header_lbl != null:
		_ui_header_lbl.text = "Treasury: %.1f T  ·  Pitched: %d / %d (Rooted: %d · Inter-Hub: %d · Sky-Roost Flyers: %d)%s  ·  Trades: %d  ·  Tolls: %.1f T" % [
			treas, int(stats["bands_pitched"]), int(stats["total_berths"]),
			int(stats["rooted_pitched"]), int(stats["inter_hub_pitched"]), int(stats["flyer_bands_pitched"]),
			("  [MUSTER]" if war_muster_active else ""),
			int(stats["trades_completed"]), float(stats["tolls_collected_t"]),
		]

	for i: int in range(slots.size()):
		var sd: Dictionary = slots[i]
		var b: Dictionary = sd["band"]
		var st_s: String = str(sd["state"])
		var arch_tag: String = "ROOTED" if str(b.get("archetype", "rooted")) == "rooted" else "INTER-HUB"
		var bkind_tag: String = "SKY-ROOST FLYER" if str(sd["berth_kind"]) == "canopy_flyer" else "COMMONS PAD"
		var rel: float = get_band_relation(str(b["faction_id"]))

		var row_p := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.13, 0.11, 0.085, 0.94)
		rsb.border_color = Color(0.56, 0.44, 0.24, 0.90) if st_s == "pitched" else Color(0.32, 0.27, 0.20, 0.72)
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(5)
		rsb.set_content_margin_all(7)
		row_p.add_theme_stylebox_override("panel", rsb)
		_ui_rows_box.add_child(row_p)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		row_p.add_child(h)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(info)

		var l1 := Label.new()
		var state_lbl: String = "PITCHED (%.0fm)" % float(sd["stay_min_left"]) if st_s == "pitched" else (
			"AWAY — %s" % str(b.get("range_target", "Range")) if st_s == "away" else "%s (%.0f%%)" % [st_s.to_upper(), float(sd["progress"]) * 100.0]
		)
		l1.text = "#%d [%s · %s] %s  —  %s  (Standing %+.0f)" % [i + 1, bkind_tag, arch_tag, str(b["name"]), state_lbl, rel]
		l1.add_theme_font_size_override("font_size", 13)
		l1.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
		info.add_child(l1)

		var l2 := Label.new()
		l2.text = "%s  ·  %s  ·  Offers: %s (%.0f kg)  ·  Seeks: %s" % [
			str(sd["berth_label"]), str(b["envoy_title"]),
			str(b["offer_good"]).replace("_", " "), float(sd["offer_stock_kg"]), str(b["want_good"]).replace("_", " ")
		]
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.75, 0.72, 0.62))
		info.add_child(l2)

		var pitched_ok: bool = (st_s == "pitched")
		var b_tr := Button.new()
		b_tr.text = "Trade"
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
		b_ex.text = "Levy (+25 T)"
		b_ex.disabled = not pitched_ok
		b_ex.pressed.connect(func() -> void:
			var r := levy_toll_and_expel(i)
			_ui_status_lbl.text = str(r.get("msg", ""))
			_refresh_diplomacy_ui()
		)
		h.add_child(b_ex)
