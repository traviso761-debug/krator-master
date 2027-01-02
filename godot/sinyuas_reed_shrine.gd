extends "res://xanadu/xa_scene_base.gd"
## THE SINYUAS-RILZ MOVING REED SHRINE — "THE DRIFTING WHEEL OF THE RILLS" (Charkh-e Sinyuas)
## Standalone playable Godot 4.7.2 landmark mounted onto Sinyuas-Rilz's shallow marsh bay
## (43 km west of Erehwon; scale px=(822.46, 1500.90), Lake Erehwon datum -520.0 m, 1.707 atm;
## X in [-58, +58], Z in [-54, +54]; 8 zones, 32 rooms, 44 links across 4 seasonal berths +
## ONE unified rigid Moving Reed Shrine vessel on AnimatableBody3D!).
##
## Features:
##   - Genuine Moving Walkable Grand Interior: all 3 shrine vessel zones (Parabolic Mudhif Nave,
##     Stern Helm-Pin / Wave-Wheels / Wind-Organ Loft, and Under-Deck Cedar Pontoon Bilge Hold)
##     glide & rotate smoothly across the 52x52 m lagoon between Berths A, B, C, and D with
##     exact +/- 0.00 cm hinged gangplank alignment & articulated Berth Mooring Gates!
##   - Full MakeHuman MPFB2 KratorSimCrowd (58 citizens, 100% verified post-override outfits & clips,
##     with sculpted articulated Sinyuas-Rilz lakeside fallback figures when pieces/ is absent).
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/sinyuas-rilz-reed-shrine.json):
##     defaults to generic stranger mode (flags = {}); riding all 4 berths in-world confers
##     event.sinyuas_berth_witness -> unlocks sinyuas.sect_inner_liturgy; adding sect trust
##     (standing.sinyuas_sect_trusted) unlocks sinyuas.shrine_helm_stewardship (requires_all)!
##   - All 18+ Physical-Verb Gadgets & 3 Cross-Zone Linkages (Helm-Pin -> 4 Berths;
##     Qorī Rill-Mouth Weir Sluice -> 3x Wave-Wheels & Wind-Organ; Channel Blind -> Hermit Cove!).
##
## Run:
##   godot --path godot res://sinyuas_reed_shrine.tscn
##   ... -- --no-gi --berth=A|B|C|D|transit --day=6 --hour=20.0 --role-flag=quest.sinyuas_reed_pilgrim
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://sinyuas_shrine/sr_plan.gd")
const SrMats := preload("res://sinyuas_shrine/sr_mats.gd")
const SrZone := preload("res://sinyuas_shrine/sr_zone.gd")
const SrAudio := preload("res://sinyuas_shrine/sr_audio.gd")
const SrTouch := preload("res://sinyuas_shrine/sr_touch.gd")
const SrWords := preload("res://sinyuas_shrine/sr_words.gd")
const SrWares := preload("res://sinyuas_shrine/sr_wares.gd")
const SrSimLayer := preload("res://sinyuas_shrine/sr_sim_layer.gd")
const SrFolk := preload("res://sinyuas_shrine/sr_folk.gd")
const SrBodies := preload("res://sinyuas_shrine/sr_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(822.46, 1500.90)

const BUILDERS := {
	"knoll_ghat":          "res://sinyuas_shrine/sr_z_knoll_ghat.gd",
	"mat_weaving_sheds":   "res://sinyuas_shrine/sr_z_mat_weaving_sheds.gd",
	"blue_lotus_ponds":    "res://sinyuas_shrine/sr_z_blue_lotus_ponds.gd",
	"rill_mouth_berths":   "res://sinyuas_shrine/sr_z_rill_mouth_berths.gd",
	"shrine_mudhif_nave":  "res://sinyuas_shrine/sr_z_shrine_mudhif_nave.gd",
	"shrine_rudder_deck":  "res://sinyuas_shrine/sr_z_shrine_rudder_deck.gd",
	"shrine_pontoon_hold": "res://sinyuas_shrine/sr_z_shrine_pontoon_hold.gd",
	"azure_hermit_cove":   "res://sinyuas_shrine/sr_z_azure_hermit_cove.gd",
}
const ORDER := Plan.ORDER

var mats: RefCounted = null
var zones := {}
var active := ""
var rooms: Array = []
var frames := {}
var vessel_body: AnimatableBody3D = null
var vessel_xf: Transform3D = Transform3D.IDENTITY
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3(0.0, 4.6, 48.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 1, "hour": 10.5, "berth": "", "weir": -1, "blind": -1, "vigil": -1}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _organ_burst_t := 0.0
var _well_ripple_t := 0.0
var _bell_swing_t := 0.0
var _anim_t := 0.0
var _transit_mode := false
var _transit_u := 0.50
var _transit_from := "A"
var _transit_to := "B"
var _cut := {}
var _batch_lock := {}
var _cam0 := []


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	enable_crowd = true
	_parse_base_cli()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--zones="):
			_opt["zones"] = a.get_slice("=", 1)
		elif a == "--no-gi":
			_opt["gi"] = false
		elif a == "--no-crowd":
			enable_crowd = false
		elif a == "--rebake":
			_opt["rebake"] = true
		elif a.begins_with("--day="):
			_opt["day"] = int(a.get_slice("=", 1))
		elif a.begins_with("--hour="):
			_opt["hour"] = float(a.get_slice("=", 1))
		elif a.begins_with("--berth="):
			_opt["berth"] = a.get_slice("=", 1).to_upper()
		elif a.begins_with("--weir="):
			_opt["weir"] = int(a.get_slice("=", 1))
		elif a.begins_with("--blind="):
			_opt["blind"] = int(a.get_slice("=", 1))
		elif a.begins_with("--vigil="):
			_opt["vigil"] = int(a.get_slice("=", 1))

	process_priority = 10
	get_viewport().positional_shadow_atlas_16_bits = false
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	_setup_sky_and_roots(SITE_PX, 1.707, float(_opt["hour"]), 380.0)
	if sky != null:
		sky.day = 65.0
		sky.call("_update")
	_setup_environment()

	# Create single unified AnimatableBody3D for ALL 3 Moving Reed Shrine zones!
	vessel_body = AnimatableBody3D.new()
	vessel_body.name = "VesselBody"
	vessel_body.sync_to_physics = false
	town_root.add_child(vessel_body)

	var init_berth := str(_opt["berth"])
	if init_berth == "" or init_berth == "TRANSIT":
		init_berth = Plan.BERTH_ORDER[0]
	vessel_xf = Plan.berth_transform(init_berth)
	vessel_body.transform = vessel_xf
	frames = Plan.zone_frames(init_berth)
	rooms = Plan.all_rooms_runtime(vessel_xf)
	Things.data = "res://sinyuas_shrine/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	_apply_initial_cli_states()
	_sync_all_visuals(0.05)

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = SrAudio.new()
	audio.name = "SrAudio"
	add_child(audio)

	touch = SrTouch.new()
	touch.name = "SrTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("sinyuas_shrine", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, 4.6, 48.0)
	var start_yaw := 0.0    # Faces North (-Z) straight down the Ghat Stair across the bay & Moving Reed Shrine!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Sinyuas Lakeside fallback (pieces/ absent)"
	print("SINYUAS-RILZ REED SHRINE READY in %d ms (zones=%d, citizens=%d, berth=%s, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0,
		str(sim.get("berth_id")) if sim != null else "A", c_mode
	])


func height_at(_x: float, _z: float) -> float:
	return Plan.PIER_Y


func _want(id: String) -> bool:
	var s: String = _opt["zones"]
	return s == "" or (id in s.split(","))


func _build_zones() -> void:
	var scripts := {}
	for id: String in ORDER:
		if not BUILDERS.has(id) or not _want(id):
			continue
		scripts[id] = load(str(BUILDERS[id]))
	mats.call("common")
	SrMats.add_all(mats)
	SrWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("SINYUAS-RILZ %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = SrZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 1 + ORDER.find(id))
		interiors_root.add_child(z)
		scripts[id].call("build", z)
		z.call("finish", town_root)
		zones[id] = z
	if bool(_opt["gi"]):
		for id: String in zones:
			var z: Node3D = zones[id]
			if not (z.get("gi_spec") as Dictionary).is_empty():
				Light.choose(z)
				Light.bake(z, bool(_opt["rebake"]))
	# Directional Cfa sunlight lights open-sky zones + Mudhif Nave (sunlight through roof oculi!) + crowd,
	# NEVER washing out the subterranean Under-Deck Pontoon Bilge Hold!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("knoll_ghat"))) \
			| (1 << (1 + ORDER.find("mat_weaving_sheds"))) \
			| (1 << (1 + ORDER.find("blue_lotus_ponds"))) \
			| (1 << (1 + ORDER.find("rill_mouth_berths"))) \
			| (1 << (1 + ORDER.find("shrine_mudhif_nave"))) \
			| (1 << (1 + ORDER.find("shrine_rudder_deck"))) \
			| (1 << (1 + ORDER.find("azure_hermit_cove"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _build_sim() -> void:
	sim = SrSimLayer.new()
	sim.name = "SrSim"
	add_child(sim)
	sim.call("init_sim", true)
	var b_arg := str(_opt["berth"])
	var force_b := b_arg if b_arg in Plan.BERTH_ORDER else ""
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]), force_b)
	if enable_crowd and SrBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "SrCrowd"
		crowd.set("spawn_specs", SrBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 130.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 20.0)
		add_child(crowd)
		_mpfb_active = true
	folk = SrFolk.new()
	folk.name = "SrFolk"
	add_child(folk)
	folk.call("setup", sim, self, crowd)
	folk.call("draw", 2.0, safe)


func _apply_initial_cli_states() -> void:
	if sim == null:
		return
	if int(_opt["weir"]) >= 0:
		sim.set("weir_open", int(_opt["weir"]) > 0)
	if int(_opt["blind"]) >= 0:
		sim.set("blind_open", int(_opt["blind"]) > 0)
	if int(_opt["vigil"]) >= 0:
		sim.set("vigil_lit", int(_opt["vigil"]) > 0)
	if str(_opt["berth"]) == "TRANSIT":
		set_vessel_transit("A", "B", 0.50)
	else:
		set_vessel_berth(str(sim.get("berth_id")), false)


func _setup_environment() -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.06
	env.ssao_enabled = true
	env.ssao_radius = 1.05
	env.ssao_intensity = 1.25
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.14
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0018
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Weavers' Knoll Panoramic Overlook (+4.5 m)", Vector3(0.0, 4.6, 48.0), 0.0],
		["Berth A — Town Ghat Pier & Channel Bell Tower", Vector3(0.0, 1.0, 30.5), 0.0],
		["Stilt Mat-Weaving Loom Hall & Dye/Wax Workshop", Vector3(-42.0, 1.2, 20.0), 90.0],
		["Berth B — Walled Blue-Lotus Ponds & Triple-Gold Scales", Vector3(-30.5, 1.0, 0.0), -90.0],
		["Berth C — Rill-Mouth Current Race & Timber Weir Gate", Vector3(31.5, 1.0, -1.0), 90.0],
		["Berth D — Outer Mist-Reed Sanctuary & Vigil Ring", Vector3(0.0, 1.0, -31.5), 180.0],
		["Azure Dream Hermit Cove & Sleeping-Wheel Debate Bench", Vector3(-44.5, 1.0, -33.0), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	var shorts := [
		["sr_b_a", "Dock Moving Shrine at Berth A (Town Ghat)", "1", "A"],
		["sr_b_b", "Dock Moving Shrine at Berth B (Blue-Lotus Ponds)", "2", "B"],
		["sr_b_c", "Dock Moving Shrine at Berth C (Rill-Mouth Weir)", "3", "C"],
		["sr_b_d", "Dock Moving Shrine at Berth D (Outer Mist-Reed Vigil)", "4", "D"],
		["sr_b_t", "Sail Moving Shrine Mid-Lagoon (Transit A -> B)", "5", "TRANSIT"],
	]
	for s: Array in shorts:
		var bid := str(s[3]); var lbl := str(s[1])
		ui.call("register_shortcut", str(s[0]), "Moving Reed Shrine", lbl, str(s[2]), KEY_NONE, func() -> void:
			if bid == "TRANSIT":
				set_vessel_transit("A", "B", 0.50)
			else:
				set_vessel_berth(bid, true)
			toast("Moving Reed Shrine", lbl, 4.0), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new()
	_title.position = Vector2(28, 76)
	_title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.92, 0.78, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.46, 0.88, 0.92, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.76, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in SrWares.CHESTS:
		var spec: Dictionary = SrWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


# ==============================================================================
# MOVING REED SHRINE VESSEL TRANSFORM, 4-BERTH MOORING GATES & VISUAL RIGS!
# ==============================================================================

func set_vessel_transform(xf: Transform3D, instant := false, docked := true, dock_bid := "A") -> void:
	vessel_xf = xf
	if vessel_body != null:
		vessel_body.sync_to_physics = not instant
		vessel_body.transform = xf
	for zid: String in Plan.VESSEL_ZONES:
		frames[zid] = xf
		if zones.has(zid):
			(zones[zid] as Node3D).transform = xf
	for r: Dictionary in rooms:
		if bool(r.get("vessel", false)):
			r["box"] = xf * (r["local_box"] as AABB)
	_update_berth_gates(dock_bid, docked)
	if zones.has("knoll_ghat") and (zones["knoll_ghat"] as Node3D).has_meta("lagoon_water_mat"):
		var wm: ShaderMaterial = (zones["knoll_ghat"] as Node3D).get_meta("lagoon_water_mat") as ShaderMaterial
		wm.set_shader_parameter("vessel_inv", xf.affine_inverse())
	if touch != null and touch.has_method("invalidate_vessel_boxes"):
		touch.call("invalidate_vessel_boxes")


func set_vessel_berth(bid: String, witness := false) -> void:
	if not Plan.BERTHS.has(bid):
		return
	_transit_mode = false
	if sim != null:
		sim.call("snap_berth", bid, witness)
	set_vessel_transform(Plan.berth_transform(bid), true, true, bid)
	_sync_all_visuals(0.05)


func set_vessel_transit(from_b: String, to_b: String, u: float) -> void:
	_transit_mode = true
	_transit_from = from_b
	_transit_to = to_b
	_transit_u = clampf(u, 0.0, 1.0)
	var xf := Plan.transit_transform(from_b, to_b, _transit_u)
	if sim != null:
		sim.set("vessel_sailing", true)
		sim.set("sail_from", from_b)
		sim.set("sail_to", to_b)
		sim.set("sail_t", _transit_u)
		sim.set("vessel_xf", xf)
		sim.call("rebuild_walk_graph", from_b, false)
	set_vessel_transform(xf, true, false, "")
	_sync_all_visuals(0.05)


func _update_berth_gates(active_berth: String, docked: bool) -> void:
	var gate_map := {
		"A": ["knoll_ghat", "berth_gate_A"],
		"B": ["blue_lotus_ponds", "berth_gate_B"],
		"C": ["rill_mouth_berths", "berth_gate_C"],
		"D": ["rill_mouth_berths", "berth_gate_D"],
	}
	for bid: String in gate_map:
		var gm: Array = gate_map[bid]
		if not zones.has(gm[0]):
			continue
		var z: Node3D = zones[gm[0]]
		if not z.has_meta(gm[1]):
			continue
		var ab: AnimatableBody3D = z.get_meta(gm[1]) as AnimatableBody3D
		var is_open := docked and bid == active_berth
		ab.visible = not is_open
		ab.collision_layer = 0 if is_open else 1
		ab.collision_mask = 0 if is_open else 1
		ab.position.y = -4.5 if is_open else Plan.PIER_Y
	if zones.has("knoll_ghat") and (zones["knoll_ghat"] as Node3D).has_meta("berth_a_hawsers"):
		((zones["knoll_ghat"] as Node3D).get_meta("berth_a_hawsers") as Node3D).visible = (docked and active_berth == "A")


func _sync_all_visuals(dt: float) -> void:
	_anim_t += dt
	if zones.has("knoll_ghat") and (zones["knoll_ghat"] as Node3D).has_meta("lagoon_water_mat"):
		var wm: ShaderMaterial = (zones["knoll_ghat"] as Node3D).get_meta("lagoon_water_mat") as ShaderMaterial
		wm.set_shader_parameter("time_s", _anim_t)
		wm.set_shader_parameter("vessel_inv", vessel_xf.affine_inverse())
	var weir_on := bool(sim.get("weir_open")) if sim != null else false
	var blind_on := bool(sim.get("blind_open")) if sim != null else false
	var clutch_on := bool(sim.get("wave_clutch")) if sim != null else true
	var vigil_on := bool(sim.get("vigil_lit")) if sim != null else false
	var sailing := _transit_mode or (bool(sim.get("vessel_sailing")) if sim != null else false)
	if zones.has("shrine_mudhif_nave") and (zones["shrine_mudhif_nave"] as Node3D).has_meta("transit_wake"):
		((zones["shrine_mudhif_nave"] as Node3D).get_meta("transit_wake") as Node3D).visible = sailing

	# 1. Link #2: Qorī Rill-Mouth Timber Weir Sluice Board, Spoked Winch, Mill-Race Wave-Wheel & Foaming Surge Plume!
	if zones.has("rill_mouth_berths"):
		var rz: Node3D = zones["rill_mouth_berths"]
		if rz.has_meta("weir_rig"):
			var wr: Dictionary = rz.get_meta("weir_rig")
			(wr["board"] as Node3D).position.y = 2.05 if weir_on else 0.55
			var foam_n: Node3D = wr["foam"] as Node3D
			foam_n.visible = weir_on
			var fmat: StandardMaterial3D = wr["foam_mat"]
			fmat.albedo_color = Color(0.54, 0.92, 0.96, 0.78 if weir_on else 0.0)
			fmat.emission_energy_multiplier = 0.95 if weir_on else 0.0
			if wr.has("mill_wheel") and wr["mill_wheel"] is Node3D:
				(wr["mill_wheel"] as Node3D).rotation.z += dt * (3.8 if weir_on else 0.75)
			if wr.has("winch") and wr["winch"] is Node3D:
				(wr["winch"] as Node3D).rotation.z = 1.15 if weir_on else 0.0
		if rz.has_meta("vigil_rafts"):
			var vr: Dictionary = rz.get_meta("vigil_rafts")
			var fls: Array = vr["flames"]
			var fms: Array = vr["mats"]
			for i in fls.size():
				(fls[i] as MeshInstance3D).visible = vigil_on
				if i < fms.size():
					(fms[i] as StandardMaterial3D).emission_energy_multiplier = 5.2 if vigil_on else 0.2
		if rz.has_meta("vigil_lights"):
			for vl_v: Variant in (rz.get_meta("vigil_lights") as Array):
				if vl_v is OmniLight3D:
					(vl_v as OmniLight3D).light_energy = 6.6 if vigil_on else 2.2

	# 2. Link #3: Blue-Lotus Woven-Reed Channel Blind & Indigo Buoy!
	if zones.has("blue_lotus_ponds"):
		var bz: Node3D = zones["blue_lotus_ponds"]
		if bz.has_meta("channel_blind"):
			var cb: Dictionary = bz.get_meta("channel_blind")
			(cb["node"] as Node3D).position.x = float(cb["open_x"]) if blind_on else float(cb["closed_x"])

	# 3. Zone V Nave: Woven Inner Sanctum Curtain (parts when sinyuas.sect_inner_liturgy unlocked!) + Water-Well Glow!
	if zones.has("shrine_mudhif_nave"):
		var nz: Node3D = zones["shrine_mudhif_nave"]
		if nz.has_meta("nave_rig"):
			var nr: Dictionary = nz.get_meta("nave_rig")
			var lit_open := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "sinyuas.sect_inner_liturgy"))
			var cl: Node3D = nr["curt_l"] as Node3D
			var cr: Node3D = nr["curt_r"] as Node3D
			cl.position.x = -4.12 if lit_open else -3.68
			cr.position.x =  4.12 if lit_open else  3.68
			cl.scale.x = 0.55 if lit_open else 1.0
			cr.scale.x = 0.55 if lit_open else 1.0
			_well_ripple_t = maxf(0.0, _well_ripple_t - dt)
			var night_glow: bool = (sky != null and (float(sky.hour) >= 19.5 or float(sky.hour) < 5.5)) or vigil_on
			var w_e := 0.95 if _well_ripple_t > 0.0 else (0.58 if night_glow else 0.36)
			if nr["well_mat"] is ShaderMaterial:
				var wsm: ShaderMaterial = nr["well_mat"] as ShaderMaterial
				wsm.set_shader_parameter("time_s", _anim_t)
				wsm.set_shader_parameter("glow_k", w_e)
			elif nr["well_mat"] is StandardMaterial3D:
				(nr["well_mat"] as StandardMaterial3D).emission_energy_multiplier = w_e * 2.5
			(nr["well_light"] as OmniLight3D).light_energy = 4.6 if _well_ripple_t > 0.0 else (5.4 if night_glow else 3.8)
			if nr.has("nave_lights"):
				for nl_v: Variant in (nr["nave_lights"] as Array):
					if nl_v is OmniLight3D:
						(nl_v as OmniLight3D).light_energy = 7.4 if night_glow else 3.6
			if nr.has("oculus_mat") and nr["oculus_mat"] is StandardMaterial3D:
				(nr["oculus_mat"] as StandardMaterial3D).emission_energy_multiplier = 2.6 if night_glow else 0.16

	# 4. Zone VI Stern: Rotating ALL FOUR Submerged Wave-Wheels, Clutch, Organ Glow, Departure Bell & Swaying Lantern Spire!
	if zones.has("shrine_rudder_deck"):
		var sz: Node3D = zones["shrine_rudder_deck"]
		if sz.has_meta("rudder_rig"):
			var rr: Dictionary = sz.get_meta("rudder_rig")
			var rpm := 0.0 if not clutch_on else (3.6 if (weir_on or sailing) else 1.1)
			(rr["wheel_l"] as Node3D).rotation.x += dt * rpm
			(rr["wheel_r"] as Node3D).rotation.x += dt * rpm
			if rr.has("wheel_fl") and rr["wheel_fl"] is Node3D:
				(rr["wheel_fl"] as Node3D).rotation.x += dt * rpm
				(rr["wheel_fr"] as Node3D).rotation.x += dt * rpm
			(rr["clutch"] as Node3D).rotation.z = -0.35 if clutch_on else 0.42
			_organ_burst_t = maxf(0.0, _organ_burst_t - dt)
			(rr["organ_mat"] as StandardMaterial3D).emission_energy_multiplier = 0.48 if (_organ_burst_t > 0.0 or weir_on) else 0.12
			_bell_swing_t = maxf(0.0, _bell_swing_t - dt)
			(rr["bell"] as Node3D).rotation.z = sin(_anim_t * 9.0) * 0.28 * minf(_bell_swing_t, 1.0)
			# Gentle <= 0.9 deg cosmetic swell sway on the Lantern Spire (physics floor stays rock-solid level!)
			(rr["spire"] as Node3D).rotation.z = deg_to_rad(0.85 * sin(_anim_t * 0.9))
			var night_s: bool = (sky != null and (float(sky.hour) >= 19.5 or float(sky.hour) < 5.5)) or vigil_on
			if rr.has("stern_light") and rr["stern_light"] is OmniLight3D:
				(rr["stern_light"] as OmniLight3D).light_energy = 5.4 if night_s else 3.0
			if rr.has("spire_light") and rr["spire_light"] is OmniLight3D:
				(rr["spire_light"] as OmniLight3D).light_energy = 5.8 if night_s else 2.8


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "knoll_ghat"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.20))
		var dusk_k := 1.0 if (sky.hour >= 19.5 or sky.hour < 5.5) else 0.0
		var night_k := 1.0 if (sky.hour >= 20.6 or sky.hour < 5.0) else 0.0
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.22, sk * 0.85), 0.06 if night_k > 0.5 else 0.16, dusk_k)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.18, 0.22, 0.26)) as Color).lerp(Color(0.04, 0.08, 0.20), 0.42 + dusk_k * 0.52)
		sky.env.ambient_light_energy = lerpf(0.84 if is_out else (0.16 if sk < 0.12 else 0.24), 0.11 if night_k > 0.5 else 0.24, dusk_k)
	if not _seen.has(zid) and _batch_jobs.is_empty():
		_seen[zid] = true
		if _title != null:
			_title.text = str(spec.get("title", zid))
			_subt.text = str(spec.get("sub", ""))
			_title_t = 3.2


func eye_feet() -> Vector3:
	if walker != null and is_instance_valid(walker) and walk_mode:
		return walker.global_position
	if cam != null and is_instance_valid(cam):
		return cam.global_position - Vector3(0, 1.6, 0)
	return safe


func sound(kind: String, pos: Vector3, vol := 1.0) -> void:
	if audio != null:
		audio.call("play", kind, pos, vol)


func toast(title_s: String, body_s: String, dur := 4.0) -> void:
	if _title != null and _subt != null and _batch_jobs.is_empty():
		_title.text = title_s
		_subt.text = body_s
		_title_t = dur


func note(id: String) -> void:
	var n: Dictionary = SrWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Sinyuas-Rilz Moving Reed Shrine stores.",
			"sealed": false,
		})


# ==============================================================================
# ALL 18+ PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKAGES & ROLE-GATED INTERACTIONS!
# ==============================================================================

func action_ring_berth_bell(bid: String) -> void:
	flags["rang_berth_bell"] = true
	_bell_swing_t = 2.6
	sound("bell", eye_feet() + Vector3(0, 1.6, 0), 1.0)
	var cur_b := str(sim.get("berth_id")) if sim != null else "A"
	if cur_b != bid:
		set_vessel_berth(bid, false)
	note("berth_bell_" + bid.to_lower())


func action_board_punt_ferry() -> void:
	flags["boarded_punt"] = true
	sound("sail", eye_feet(), 0.90)
	var porch_world := vessel_xf * Vector3(0.0, Plan.DECK_Y + 0.15, 11.0)
	if walk_mode and walker != null:
		_place_walker(porch_world.x, porch_world.z, porch_world.y)
		safe = porch_world
	if sim != null:
		sim.call("record_berth_witness", str(sim.get("berth_id")))
	note("punt_ferry")


## Lets ANY traveler ride the pole-wardens' scheduled 4-berth circuit in-world (A->B->C->D->A).
## Riding all 4 berths grants event.sinyuas_berth_witness -> unlocks sinyuas.sect_inner_liturgy!
func action_ride_next_berth() -> void:
	flags["rode_berth_shift"] = true
	_bell_swing_t = 2.4
	sound("sail", vessel_xf.origin, 1.0)
	var cur_b := str(sim.get("berth_id")) if sim != null else "A"
	if sim != null:
		sim.call("record_berth_witness", cur_b)
	var idx := Plan.BERTH_ORDER.find(cur_b)
	var next_b := Plan.BERTH_ORDER[(idx + 1) % Plan.BERTH_ORDER.size()]
	var rel_p := vessel_xf.affine_inverse() * eye_feet()
	set_vessel_berth(next_b, true)
	if walk_mode and walker != null and absf(rel_p.x) <= 7.5 and rel_p.z >= -14.0 and rel_p.z <= 13.0:
		var new_w := vessel_xf * rel_p
		_place_walker(new_w.x, new_w.z, new_w.y + 0.08)
		safe = new_w
	var seen_n := (sim.get("berths_witnessed") as Dictionary).size() if sim != null else 1
	var extra := "\n\nYou have ridden the Moving Reed Shrine to %s (%d of 4 seasonal berths witnessed)." % [
		str((Plan.BERTHS[next_b] as Dictionary)["title"]), seen_n
	]
	if seen_n >= 4:
		extra += "\n\nHaving completed the full four-berth lake circuit, the Drift-Rill Keepers recognize you as a Four-Berth Witness and part the inner woven sanctum curtain!"
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Pole-Warden Berth Crossing",
			"Twin cedar sweeps bite Lake Erehwon while the braided reed arches swing smoothly across the turquoise lagoon." + extra)


## CROSS-ZONE LINK #1 + ROLE-FLAG GATE sinyuas.shrine_helm_stewardship (requires_all)!
func action_use_helm_pin() -> void:
	flags["inspected_helm_pin"] = true
	var qf: RefCounted = sim.get("quest_flags") if sim != null else null
	var unlocked := qf != null and bool(qf.call("can_trigger", "sinyuas.shrine_helm_stewardship"))
	if not unlocked:
		sound("rope", vessel_xf * Vector3(-1.2, 2.4, -11.4), 0.70)
		var msg := SrWords.gated_talk("helm_warden_generic_refusal")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Stern Steering Capstan & Helm-Pin", msg)
		return
	flags["helm_stewardship_used"] = true
	_bell_swing_t = 3.2
	sound("bell", vessel_xf * Vector3(-1.2, 3.6, -11.4), 1.0)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		action_ride_next_berth()
		return
	_open_modal("Sworn Pole-Warden Berth Command (Departure Bell & Helm-Pin)", func(box: VBoxContainer) -> void:
		var lbl := Label.new()
		lbl.text = SrWords.gated_talk("helm_warden_berth_command")
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(lbl)
		for bid: String in Plan.BERTH_ORDER:
			var btn := Button.new()
			btn.text = "Sail & Dock at " + str((Plan.BERTHS[bid] as Dictionary)["title"])
			var target_b := bid
			btn.pressed.connect(func() -> void:
				var rel := vessel_xf.affine_inverse() * eye_feet()
				set_vessel_berth(target_b, true)
				if walk_mode and walker != null:
					var nw := vessel_xf * rel
					_place_walker(nw.x, nw.z, nw.y + 0.08)
					safe = nw
				sound("bell", vessel_xf.origin, 1.0)
				_close_modal()
			)
			box.add_child(btn)
	)


func action_pour_honey_milk_well() -> void:
	flags["poured_honey_milk"] = true
	_well_ripple_t = 8.0
	sound("pour", vessel_xf * Vector3(0.0, 1.6, 2.2), 0.90)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sr_honey_milk_vial", 1)
	note("reflection_well")


## ROLE-FLAG GATED: sinyuas.sect_inner_liturgy (requires_any: quest.sinyuas_reed_pilgrim | event.sinyuas_berth_witness)!
func action_revere_damsel() -> void:
	flags["revered_damsel"] = true
	sound("organ", vessel_xf * Vector3(0.0, 2.6, -4.2), 0.85)
	var qf: RefCounted = sim.get("quest_flags") if sim != null else null
	var dk := str(qf.call("resolve_dialogue_key", "sinyuas.sect_inner_liturgy")) if qf != null else "keeper_generic_lakeside"
	var base_n := SrWords.note("damsel_niche")
	var extra := "\n\n" + SrWords.gated_talk(dk)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(base_n["title"]), str(base_n["body"]) + extra)


func action_drink_keeper_tea() -> void:
	flags["drank_keeper_tea"] = true
	sound("pour", vessel_xf * Vector3(-6.0, 2.0, 2.0), 0.75)
	note("keeper_tea_hearth")


func action_toggle_wave_clutch() -> void:
	flags["toggled_wave_clutch"] = true
	if sim != null:
		sim.set("wave_clutch", not bool(sim.get("wave_clutch")))
	sound("wheel", vessel_xf * Vector3(-5.8, 2.2, -7.2), 0.95)
	_sync_all_visuals(0.05)
	var mode_s := "Continuous Song (Wave-Wheels Engaged)" if (sim != null and bool(sim.get("wave_clutch"))) else "Silent Drift (Wave-Wheels Disengaged in Azure Dream Sympathy)"
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Submerged Wave-Wheel Clutch",
			"You throw the carved cedar dog-clutch: %s." % mode_s)


func action_play_wind_organ() -> void:
	flags["played_wind_organ"] = true
	_organ_burst_t = 6.0
	sound("organ", vessel_xf * Vector3(0.0, 5.6, -7.5), 1.0)
	_sync_all_visuals(0.05)
	note("wind_organ_bellows")


## CROSS-ZONE LINK #2: Qorī Rill-Mouth Timber Weir Sluice -> 3x Wave-Wheels & Wind-Organ!
func action_toggle_weir_gate() -> void:
	flags["weir_sluice_shifted"] = true
	if sim != null:
		sim.set("weir_open", not bool(sim.get("weir_open")))
	sound("weir", Vector3(44.0, 2.0, -1.0), 1.0)
	_sync_all_visuals(0.05)
	var open_now := sim != null and bool(sim.get("weir_open"))
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Qorī Rill-Mouth Timber Weir Sluice",
			"Heavy cedar sluice boards rise on bronze teeth, releasing a foaming turquoise rush straight into Berth C's channel — tripling the Moving Shrine's submerged Wave-Wheels and swelling the Reed Wind-Organ choir pipes!" if open_now else "You lower the timber weir boards, quieting Qorī's stream outflow back to a calm marsh eddy.")


func action_weave_mat() -> void:
	flags["wove_prayer_mat"] = true
	sound("loom", Vector3(-43.6, 2.2, 17.6), 0.90)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sr_prayer_mat", 1)
	note("mat_loom")


func action_dip_reeds_wax() -> void:
	flags["dipped_reeds_wax"] = true
	sound("pour", Vector3(-45.2, 2.0, 7.6), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sr_dyed_reeds", 1)
	note("dye_wax_vat")


func action_open_mat_chest() -> void:
	flags["opened_mat_chest"] = true
	open_chest("mat_bale_chest")
	note("curing_loft")


func action_gather_lotus() -> void:
	flags["gathered_blue_lotus"] = true
	sound("splash", Vector3(-45.0, 1.4, -0.8), 0.80)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sr_blue_lotus", 2)
	note("lotus_basket")


func action_inspect_triple_scales() -> void:
	flags["inspected_triple_scales"] = true
	sound("coin", Vector3(-45.0, 2.0, -14.8), 0.85)
	note("triple_scales")


## CROSS-ZONE LINK #3: Sliding Woven-Reed Channel Blind & Indigo Buoy!
func action_toggle_channel_blind() -> void:
	flags["channel_blind_slid"] = true
	if sim != null:
		sim.set("blind_open", not bool(sim.get("blind_open")))
		sim.call("add_sect_standing", 0.5)
	sound("rope", Vector3(-31.0, 2.2, -27.2), 0.95)
	_sync_all_visuals(0.05)
	note("channel_blind")


## Under-deck buoyancy stewardship: lashing fresh reed trusses raises standing with sinyuas_drift_sect!
func action_lash_reed_truss() -> void:
	flags["lashed_reed_truss"] = true
	if sim != null:
		sim.set("reed_lashed", true)
		sim.call("add_sect_standing", 0.6)
	sound("rope", vessel_xf * Vector3(-3.8, 0.0, 5.6), 0.95)
	note("reed_truss_lasher")


func action_open_seed_ark() -> void:
	flags["opened_seed_ark"] = true
	open_chest("seed_ark_store")
	note("seed_ark")


func action_peer_moonglass_port() -> void:
	flags["peered_moonglass_port"] = true
	sound("splash", vessel_xf * Vector3(-3.4, -0.4, 2.2), 0.75)
	note("moonglass_port")


func action_steep_dream_cup() -> void:
	flags["steeped_dream_cup"] = true
	sound("pour", Vector3(-44.0, 1.8, -36.8), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sr_dream_cup", 1)
	note("lotus_mortar_hearth")


func action_listen_debate() -> void:
	flags["listened_debate"] = true
	sound("chime", Vector3(-44.5, 1.8, -32.2), 0.75)
	note("debate_bench")


func action_light_vigil_rafts() -> void:
	flags["lit_vigil_rafts"] = true
	if sim != null:
		sim.set("vigil_lit", true)
	sound("chime", Vector3(2.8, 1.6, -27.2), 0.95)
	_sync_all_visuals(0.05)
	note("vigil_candle_rafts")


func action_open_skiff_locker() -> void:
	flags["opened_skiff_locker"] = true
	open_chest("skiff_locker_store")
	note("skiff_locker")


func _open_modal(title_s: String, fill_fn: Callable) -> void:
	_close_modal()
	_popup_layer = CanvasLayer.new()
	_popup_layer.layer = 35
	add_child(_popup_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(160, 110)
	panel.custom_minimum_size = Vector2(640, 290)
	_popup_layer.add_child(panel)
	var vb := VBoxContainer.new(); panel.add_child(vb)
	var tl := Label.new(); tl.text = title_s; vb.add_child(tl)
	_popup_box = VBoxContainer.new(); vb.add_child(_popup_box)
	fill_fn.call(_popup_box)
	var cb := Button.new(); cb.text = "Close [Esc]"; cb.pressed.connect(_close_modal); vb.add_child(cb)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_modal() -> void:
	if _popup_layer != null and is_instance_valid(_popup_layer):
		_popup_layer.queue_free()
	_popup_layer = null
	_popup_box = null


func _unhandled_input(ev: InputEvent) -> void:
	if _popup_layer != null and ev is InputEventKey and (ev as InputEventKey).pressed and (ev as InputEventKey).keycode == KEY_ESCAPE:
		_close_modal()
		get_viewport().set_input_as_handled()
		return
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	var modal := (_popup_layer != null)
	if touch != null and touch.get("bag") != null:
		var bw: Variant = (touch.get("bag") as Node).get("win")
		if bw is Control and (bw as Control).visible:
			modal = true
	if not modal:
		_physics_step_walker(dt)
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -2.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	var sw_node: Node3D = null
	if zones.has("knoll_ghat"):
		var kz: Node3D = zones["knoll_ghat"] as Node3D
		if kz.has_meta("exterior_scenery"):
			sc_node = kz.get_meta("exterior_scenery") as Node3D
		if kz.has_meta("section_water"):
			sw_node = kz.get_meta("section_water") as Node3D
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
		if sw_node != null:
			sw_node.visible = false
		if was:
			_cut = {}
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = float(_cam0[0])
			cam.far = float(_cam0[1])
			if sky != null and sky.env != null:
				sky.env.volumetric_fog_enabled = true
				sky.env.glow_enabled = true
		return
	if sc_node != null:
		sc_node.visible = false
	if sw_node != null:
		sw_node.visible = true
		var cut_k := str(j["cut"])
		var ns_m: Node3D = sw_node.get_node_or_null("SectionWaterNS") as Node3D
		var ew_m: Node3D = sw_node.get_node_or_null("SectionWaterEW") as Node3D
		if ns_m != null:
			ns_m.visible = (cut_k == "long")
		if ew_m != null:
			ew_m.visible = (cut_k == "cross")
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var at := Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 95.0))
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Sinyuas-Rilz Moving Reed Shrine", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
			if not _transit_mode:
				var s_xf: Transform3D = sim.get("vessel_xf")
				if s_xf.origin.distance_to(vessel_xf.origin) > 0.005 or absf(s_xf.basis.get_euler().y - vessel_xf.basis.get_euler().y) > 0.002:
					set_vessel_transform(s_xf, false, not bool(sim.get("vessel_sailing")), str(sim.get("berth_id")))
		if _clock_lbl != null:
			_clock_lbl.text = "Sinyuas-Rilz · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag  [1-5] Berths" % str(sim.call("clock_str"))
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
	_sync_all_visuals(dt)
	if folk != null:
		folk.call("draw", dt, cam.global_position, zones)
	if touch != null and _cut.is_empty():
		if hud != null:
			hud.visible = true
		ctx_now = KInteract.ctx(eye_feet(), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
		touch.call("step", dt, ctx_now, walk_mode, hud)
	elif not _cut.is_empty():
		if hud != null:
			hud.visible = false
		if touch != null and touch.get("hl") != null:
			var hl_off: Node = touch.get("hl")
			hl_off.set("focus", "")
			hl_off.call("step", maxf(dt, 0.25), KInteract.ctx(eye_feet(), Vector3.FORWARD, {}, {"eye": cam.global_position}), "")
	if _title_t > 0.0 and _title != null:
		_title_t = maxf(0.0, _title_t - dt)
		var a := minf(1.0, _title_t * 1.2)
		_title.modulate.a = a
		_subt.modulate.a = a


## Batch screenshot hook invoked by xa_scene_base._next_batch_job!
func _on_batch_hook(job: Dictionary) -> void:
	cam.fov = float(job.get("fov", 68.0))
	_set_cut(job)
	if job.has("day") or job.has("hour") or job.has("berth"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("hour", _opt["hour"]))
		var b_s := str(job.get("berth", "")).to_upper()
		if sky != null:
			sky.day = float(job.get("sky_day", 65.0))
			sky.hour = hr
			sky.call("_update")
		if sim != null:
			sim.call("jump_to", d_i, hr, b_s if b_s in Plan.BERTH_ORDER else "")
		if b_s == "TRANSIT":
			set_vessel_transit(str(job.get("from", "A")), str(job.get("to", "B")), float(job.get("u", 0.50)))
		elif b_s in Plan.BERTH_ORDER:
			set_vessel_berth(b_s, false)
		elif sim != null:
			set_vessel_berth(str(sim.get("berth_id")), false)
	if job.has("weir") and sim != null:
		sim.set("weir_open", bool(int(job["weir"]) > 0))
	if job.has("blind") and sim != null:
		sim.set("blind_open", bool(int(job["blind"]) > 0))
	if job.has("vigil") and sim != null:
		sim.set("vigil_lit", bool(int(job["vigil"]) > 0))
	_sync_all_visuals(0.05)
	if _cut.is_empty() and job.has("eye") and job.has("at"):
		var e_a: Array = job["eye"]; var t_a: Array = job["at"]
		var ev := Vector3(float(e_a[0]), float(e_a[1]), float(e_a[2]))
		var tv := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
		if bool(job.get("vessel_cam", false)):
			ev = vessel_xf * ev
			tv = vessel_xf * tv
		_batch_lock = {"eye": ev, "at": tv}
		cam.global_position = ev
		cam.look_at(tv, Vector3.UP)
	else:
		_batch_lock = {}
	if folk != null:
		folk.call("draw", 2.0, cam.global_position, zones)
	if job.has("zone"):
		_enter(str(job["zone"]), true)
	elif not _batch_lock.is_empty():
		_enter(_zone_at(_batch_lock["eye"] as Vector3), true)
	if touch != null:
		var tjob := job.duplicate()
		if not _cut.is_empty():
			tjob["hold"] = ""
		elif str(tjob.get("hold", "")) == "alt":
			tjob["hold"] = "all"
		touch.call("batch", tjob, active)
		if not _cut.is_empty() and touch.get("hl") != null:
			var hl_off: Node = touch.get("hl")
			hl_off.set("focus", "")
			hl_off.call("step", 1.0, KInteract.ctx(eye_feet(), Vector3.FORWARD, {}, {"eye": cam.global_position}), "")
	if _title != null:
		_title_t = 0.0
		_title.modulate.a = 0.0
		_subt.modulate.a = 0.0
	if _clock_lbl != null and bool(job.get("hide_ui", true)):
		_clock_lbl.visible = false
	if ui != null and bool(job.get("hide_ui", true)):
		ui.set("visible", false)
		var pill: Variant = ui.get("show_pill")
		if pill is Control:
			(pill as Control).visible = false
