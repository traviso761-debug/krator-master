extends "res://xanadu/xa_scene_base.gd"
## THE FAIRGROUND AT PHĒR — "THE NORTH-SHORE GREAT FAIR, CACAO-PRESS YARDS & STRAND OF SWĪṬ SIṬRĪM"
## Standalone playable Godot 4.7.2 grand architectural precinct & live fairground (`godot/pher_fairground.tscn`)
## anchored 1:1 on Phēr's Lower Fair Square Oval (-8.0, +5.5, -158.0) on the north shore of Lake Erehwon
## (8 zones, 35 rooms, 50 links across 6 vertical levels: -1.40 / +0.80 / +2.40 / +5.20 / +5.80 / +6.80 / +9.20 m).
##
## Features:
##   - Live Twice-Weekly Fair-Day Cycle (T.fairDays = [3, 6] Vensḍē & Sa'arḍē): unfurls/folds all 32
##     striped bazaar stalls & surges spectators into the bleachers, Patrons' Tea-Box & Roast-Pit Court!
##   - Live 15% Sultan Oil-Licence Dynamo & Main Copper Knife-Switch (CROSS-ZONE LINK #2): toggles ALL 115
##     municipal electric streetlamp globes across the Fair Oval & Quays in real time!
##   - Twin Wired Hydraulic Cacao Press Rigs (auto-loads xg_cacao_press_rig.glb if LFS binary present,
##     else museum-grade articulated sculptural screw-press; CROSS-ZONE LINK #1 dispatches Two Horns crate carrier!).
##   - Subterranean Bonded Spirits Vault (-1.40 m) & Hidden Cask-Chute Lever (CROSS-ZONE LINK #3) linking
##     directly into the reed-screened Swīṭ Siṭrīm Smuggler's Boathouse & Contraband Longtail Skiff!
##   - Real MakeHuman MPFB2 KratorSimCrowd (68 citizens, 100% post-override outfits & clips, with sculpted
##     fallback puppets incl. hinged seated skirts when gitignored pieces/ is absent) + KMover + KTownWalk + KMoney.
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/pher-fairground.json): defaults to generic
##     fairgoer mode (flags = {}) unless --role-flag= or live in-world qualifying trial grants event.pher_champion_badge!

const Plan := preload("res://pher_fairground/pf_plan.gd")
const PfMats := preload("res://pher_fairground/pf_mats.gd")
const PfZone := preload("res://pher_fairground/pf_zone.gd")
const PfAudio := preload("res://pher_fairground/pf_audio.gd")
const PfTouch := preload("res://pher_fairground/pf_touch.gd")
const PfWords := preload("res://pher_fairground/pf_words.gd")
const PfWares := preload("res://pher_fairground/pf_wares.gd")
const PfSimLayer := preload("res://pher_fairground/pf_sim_layer.gd")
const PfFolk := preload("res://pher_fairground/pf_folk.gd")
const PfBodies := preload("res://pher_fairground/pf_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(855.0, 1468.0)   # Phēr North Shore of Lake Erehwon (warm humid Cfa, 1.692 atm!)

const BUILDERS := {
	"lake_quays":      "res://pher_fairground/pf_z_lake_quays.gd",
	"customs_horns":   "res://pher_fairground/pf_z_customs_horns.gd",
	"fair_oval":       "res://pher_fairground/pf_z_fair_oval.gd",
	"cacao_yards":     "res://pher_fairground/pf_z_cacao_yards.gd",
	"oil_dynamo":      "res://pher_fairground/pf_z_oil_dynamo.gd",
	"caravan_corral":  "res://pher_fairground/pf_z_caravan_corral.gd",
	"azure_cloister":  "res://pher_fairground/pf_z_azure_cloister.gd",
	"bonded_smuggler": "res://pher_fairground/pf_z_bonded_smuggler.gd",
}
const ORDER := Plan.ORDER

var mats: RefCounted = null
var zones := {}
var active := ""
var rooms: Array = []
var frames := {}
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3(0.0, 0.90, 41.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 3, "hour": 14.5}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _electric_bulb_mat: StandardMaterial3D = null
var _dynamo_on := true
var _press_burst_t := 0.0
var _roast_burst_t := 0.0
var _crane_hoisted := false
var _chute_dropped := false
var _cut := {}
var _batch_lock := {}
var _batch_hide_hud := false
var _cam0 := []


func get_electric_bulb_mat() -> StandardMaterial3D:
	if _electric_bulb_mat == null:
		_electric_bulb_mat = StandardMaterial3D.new()
		_electric_bulb_mat.albedo_color = Color(1.00, 0.94, 0.78)
		_electric_bulb_mat.roughness = 0.24
		_electric_bulb_mat.emission_enabled = true
		_electric_bulb_mat.emission = Color(1.00, 0.86, 0.54)
		_electric_bulb_mat.emission_energy_multiplier = 2.80
	return _electric_bulb_mat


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

	process_priority = 10
	get_viewport().positional_shadow_atlas_16_bits = false
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	_setup_sky_and_roots(SITE_PX, 1.69, float(_opt["hour"]), 420.0)
	if sky != null:
		sky.day = 140.0
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://pher_fairground/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	_apply_fair_day_visuals()
	_apply_dynamo_lamp_visuals()
	_apply_chute_visuals()
	_apply_role_gate_visuals()

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = PfAudio.new()
	audio.name = "PfAudio"
	add_child(audio)

	touch = PfTouch.new()
	touch.name = "PfTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("pher_fairground", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, 0.90, 41.0)
	var start_yaw := 0.0   # Faces North (-Z) straight from the Lake Erehwon Ferry Quay through the Customs Arch into the Fair Oval!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Xanadu Fairground fallback (pieces/ absent)"
	var g_cnt := int((zones["fair_oval"] as Node3D).get_meta("electric_globe_count", 0)) if zones.has("fair_oval") else 0
	print("PHER FAIRGROUND READY in %d ms (zones=%d, citizens=%d, globes=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, g_cnt, c_mode
	])


func height_at(x: float, z: float) -> float:
	if z >= 34.0:
		return 0.80
	if z >= 18.0:
		return 2.40
	if z <= -22.0:
		return 5.80
	return 5.20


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
	PfMats.add_all(mats)
	PfWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("PHER FAIRGROUND %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = PfZone.new()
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
	# Confine directional sun cleanly to open-sky lakeside zones (never washing out Bonded Vault, Dynamo or Cacao interiors!)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("lake_quays"))) \
			| (1 << (1 + ORDER.find("customs_horns"))) \
			| (1 << (1 + ORDER.find("fair_oval"))) \
			| (1 << (1 + ORDER.find("caravan_corral"))) \
			| (1 << (1 + ORDER.find("azure_cloister"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _build_sim() -> void:
	sim = PfSimLayer.new()
	sim.name = "PfSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and PfBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "PfCrowd"
		crowd.set("spawn_specs", PfBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 120.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = PfFolk.new()
	folk.name = "PfFolk"
	add_child(folk)
	folk.call("setup", sim, self, crowd)
	folk.call("draw", 2.0, safe)


func _setup_environment() -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.04
	env.ssao_enabled = true
	env.ssao_radius = 1.15
	env.ssao_intensity = 1.28
	env.glow_enabled = true
	env.glow_intensity = 0.36
	env.glow_bloom = 0.16
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0016
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Lake Erehwon Ferry Quay & Wharf Jib Crane", Vector3(0.0, 0.90, 41.0), 0.0],
		["Ceremonial Xanadui Dragon-Boat Slipway", Vector3(19.5, 0.90, 41.5), -90.0],
		["Customs Verification Arcade & Excise Bench", Vector3(0.0, 2.50, 25.0), 0.0],
		["Two Horns Waterfront Factor House (horns.pher)", Vector3(19.5, 2.50, 26.0), -90.0],
		["Lower Fair Square Oval & Grand Exhibition Arena", Vector3(0.0, 5.30, 10.5), 0.0],
		["Vice-Regal & Patrons' Tea-Box Wager Pavilion (+6.8 m)", Vector3(0.0, 6.90, 24.5), 0.0],
		["Fairground Roast-Pit Tavern & Cacao-Tea Court", Vector3(-19.5, 5.30, 14.8), 90.0],
		["Twin Cacao Roasting & Hydraulic Pressing Houses", Vector3(33.5, 5.30, 6.5), -90.0],
		["15% Sultan Oil-Licence Dynamo & Main Knife-Switch", Vector3(-33.5, 5.30, 1.5), 90.0],
		["North Valley Caravan Gate & Glyptodont Assay Yards", Vector3(-12.0, 5.90, -29.0), 55.0],
		["Azure Dream Pilgrims' Cloister & Grēṭ-Āil Overlook (+9.2 m)", Vector3(26.0, 9.30, 24.0), 180.0],
		["Subterranean Bonded Spirits Vault (-1.4 m) & Smuggler's Cove", Vector3(-8.0, -1.30, 24.0), -90.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	ui.call("register_shortcut", "pf_fair_day", "Fairground Schedule", "Jump to Vensḍē Great Fair Midday (32 Stalls Unfurled)", "1", KEY_NONE, func() -> void:
		if sim != null:
			sim.call("jump_to", 3, 14.0)
		if sky != null:
			sky.hour = 14.0; sky.call("_update")
		_apply_fair_day_visuals()
		toast("Vensḍē Great Fair", "All 32 striped stalls unfurled · Bleachers & Tea-Box full!", 4.0), false, false)
	ui.call("register_shortcut", "pf_night_market", "Fairground Schedule", "Jump to Sa'arḍē Dusk Night Market (115 Electric Lamps!)", "2", KEY_NONE, func() -> void:
		if sim != null:
			sim.call("jump_to", 6, 19.6)
		if sky != null:
			sky.hour = 19.6; sky.call("_update")
		_dynamo_on = true
		_apply_fair_day_visuals()
		_apply_dynamo_lamp_visuals()
		toast("Sa'arḍē Dusk Night Market", "115 municipal electric globes blazing over the striped oval!", 4.0), false, false)
	ui.call("register_shortcut", "pf_off_day", "Fairground Schedule", "Jump to Manḍē Off-Day (Stalls Folded · Ferry Unloading)", "3", KEY_NONE, func() -> void:
		if sim != null:
			sim.call("jump_to", 1, 9.5)
		if sky != null:
			sky.hour = 9.5; sky.call("_update")
		_apply_fair_day_visuals()
		toast("Manḍē Wharf Day", "All 32 fair stalls folded down into lashed bundles · Erehwon ferry unloading!", 4.0), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new()
	_title.position = Vector2(28, 76)
	_title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.92, 0.80, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.86, 0.92, 0.96, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.98, 0.92, 0.76, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in PfWares.CHESTS:
		var spec: Dictionary = PfWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "lake_quays"


func _room_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["id"])
	return ""


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.14))
		var p_eye := cam.global_position if cam != null else safe
		var rid := _room_at(p_eye)
		if rid == "patron_tea_pavilion":
			is_out = true; sk = 0.86
		elif rid in ["dragon_boathouse", "azure_meditation_hall"]:
			is_out = false; sk = 0.28
		var hr := float(sky.hour) if sky != null else 14.0
		var dusk_k := clampf((hr - 17.5) / 2.0, 0.0, 1.0) if hr >= 17.5 else (clampf((6.2 - hr) / 1.8, 0.0, 1.0) if hr < 6.2 else 0.0)
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.18, sk * 0.72), 0.10, dusk_k)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.18, 0.18, 0.20)) as Color).lerp(Color(0.10, 0.12, 0.22), 0.42 + dusk_k * 0.50)
		sky.env.ambient_light_energy = lerpf(0.82 if is_out else (0.14 if sk < 0.15 else 0.22), 0.22, dusk_k)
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
	var n: Dictionary = PfWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.60)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Phēr Fairground stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE FAIR-DAY STALL SURGE, 115-GLOBE DYNAMO SWITCH, CASK CHUTE & ROLE VISUALS!
# ==============================================================================

func _apply_fair_day_visuals() -> void:
	var is_fair := bool(sim.call("is_fair_day")) if sim != null else true
	if zones.has("fair_oval"):
		var fz: Node3D = zones["fair_oval"]
		if fz.has_meta("stall_awnings"):
			var awnings: Array = fz.get_meta("stall_awnings")
			for aw: Node3D in awnings:
				# On Vensḍē & Sa'arḍē Fair Days all 32 awnings unfurl; on Off-Days ALL 32 fold neatly into lashed bundles!
				aw.visible = is_fair
				if aw.has_meta("folded_node"):
					(aw.get_meta("folded_node") as Node3D).visible = not is_fair
		if fz.has_meta("fair_pennants"):
			(fz.get_meta("fair_pennants") as Node3D).visible = is_fair
		if fz.has_meta("fair_exhibition_show"):
			(fz.get_meta("fair_exhibition_show") as Node3D).visible = is_fair


func _apply_dynamo_lamp_visuals() -> void:
	if sim != null:
		sim.set("dynamo_lamps_on", _dynamo_on)
	var bm := get_electric_bulb_mat()
	var hr := float(sky.hour) if sky != null else 14.0
	var is_dusk := (hr >= 17.5 or hr < 6.5)
	var lamps_lit := _dynamo_on and is_dusk
	if lamps_lit:
		bm.albedo_color = Color(1.00, 0.96, 0.82)
		bm.emission = Color(1.00, 0.82, 0.42)
		bm.emission_energy_multiplier = 5.40
	elif _dynamo_on:
		# Bright daytime: globes rest as cool frosted milk-glass (municipal oil saved until dusk!)
		bm.albedo_color = Color(0.86, 0.88, 0.90)
		bm.emission = Color(0.0, 0.0, 0.0)
		bm.emission_energy_multiplier = 0.0
	else:
		bm.albedo_color = Color(0.28, 0.30, 0.32)
		bm.emission = Color(0.0, 0.0, 0.0)
		bm.emission_energy_multiplier = 0.0
	if zones.has("fair_oval") and (zones["fair_oval"] as Node3D).has_meta("oval_electric_lights"):
		for l: OmniLight3D in ((zones["fair_oval"] as Node3D).get_meta("oval_electric_lights") as Array):
			l.light_energy = 14.5 if lamps_lit else 0.0
			l.omni_range = 38.0 if lamps_lit else 24.0
	if zones.has("lake_quays") and (zones["lake_quays"] as Node3D).has_meta("quay_electric_lights"):
		var ql: Array = (zones["lake_quays"] as Node3D).get_meta("quay_electric_lights")
		for i in mini(2, ql.size()):
			(ql[i] as OmniLight3D).light_energy = 10.5 if lamps_lit else 0.0
	if zones.has("oil_dynamo"):
		var oz: Node3D = zones["oil_dynamo"]
		if oz.has_meta("dynamo_rig"):
			var dr: Dictionary = oz.get_meta("dynamo_rig")
			(dr["lever"] as Node3D).rotation.x = -0.52 if _dynamo_on else 0.58
			var amat: StandardMaterial3D = dr["arc_mat"]
			amat.emission_energy_multiplier = 3.40 if _dynamo_on else 0.05
		if oz.has_meta("dynamo_arc_light"):
			(oz.get_meta("dynamo_arc_light") as OmniLight3D).light_energy = 10.5 if _dynamo_on else 0.35


func _apply_chute_visuals() -> void:
	if sim != null:
		sim.set("cask_chute_open", _chute_dropped)
	if zones.has("bonded_smuggler") and (zones["bonded_smuggler"] as Node3D).has_meta("chute_rig"):
		var cr: Dictionary = (zones["bonded_smuggler"] as Node3D).get_meta("chute_rig")
		(cr["lever"] as Node3D).rotation.z = -0.68 if _chute_dropped else 0.45
		(cr["chute"] as Node3D).rotation.z = 0.28 if _chute_dropped else -0.05


func _apply_role_gate_visuals() -> void:
	var patron_ok := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "pher.patron_pavilion_wagers"))
	if zones.has("customs_horns") and (zones["customs_horns"] as Node3D).has_meta("patron_curtains"):
		for bay: Node3D in ((zones["customs_horns"] as Node3D).get_meta("patron_curtains") as Array):
			bay.scale.y = 0.65 if patron_ok else 1.00


# ==============================================================================
# ALL 18 PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKAGES & ROLE-GATED ACTIVITIES!
# ==============================================================================

func action_crank_wharf_crane() -> void:
	flags["crane_cranked"] = true
	_crane_hoisted = not _crane_hoisted
	if zones.has("lake_quays") and (zones["lake_quays"] as Node3D).has_meta("crane_rig"):
		var cr: Dictionary = (zones["lake_quays"] as Node3D).get_meta("crane_rig")
		(cr["crate"] as Node3D).position.y = 3.20 if _crane_hoisted else 1.75
		(cr["pivot"] as Node3D).rotation_degrees.y = 34.0 if _crane_hoisted else 18.0
	sound("crane", Vector3(-7.4, 2.2, 45.8), 0.95)
	note("wharf_crane")


func action_strike_dragon_drum() -> void:
	flags["drum_struck"] = true
	sound("drum", Vector3(28.5, 2.2, 42.2), 1.0)
	note("dragon_boat")


func action_fishing_tally() -> void:
	flags["fishing_tallied"] = true
	sound("coin", Vector3(-23.0, 1.8, 43.8), 0.70)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "pf_smoked_perch", 1)
	open_chest("quays_tally_basket")
	note("fishing_basket")


func action_two_horns_trade() -> void:
	flags["two_horns_visited"] = true
	sound("coin", Vector3(24.0, 3.4, 26.0), 0.80)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		if sim != null:
			sim.call("buy_two_horns_item", "pf_cacao_cake", 3400)
		return
	var disc := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "pher.two_horns_backstage_tally"))
	_open_modal("Two Horns Waterfront Factor House (horns.pher)" + (" — Guild Broker 15% Discount!" if disc else ""), func(box: VBoxContainer) -> void:
		var purse := int((sim.get("money") as RefCounted).call("balance", "player_purse")) if sim != null else 0
		var lbl := Label.new()
		lbl.text = "Purse: %.2f qud · Factor Till settles cacao, wax, sulfur, silk & lake salt." % (float(purse) / 100.0)
		box.add_child(lbl)
		for row: Dictionary in PfWares.TWO_HORNS_SHOP:
			var iid := str(row["id"])
			var pr := int(row["price"])
			var eff_pr := int(round(float(pr) * (0.85 if disc else 1.0)))
			var item_d: Dictionary = PfWares.item(iid)
			var btn := Button.new()
			btn.text = "Buy %s — %.2f qud" % [str(item_d.get("n", iid)), float(eff_pr) / 100.0]
			btn.pressed.connect(func() -> void:
				if sim != null and bool(sim.call("buy_two_horns_item", iid, pr)):
					sound("coin", Vector3(24.0, 3.4, 26.0), 0.85)
					toast("horns.pher Trade", "Purchased " + str(item_d.get("n", iid)), 3.2)
					_close_modal()
			)
			box.add_child(btn)
	)


func action_customs_stamp() -> void:
	flags["customs_compared"] = true
	sound("stamp", Vector3(-9.6, 3.4, 20.8), 0.85)
	note("customs_bench")


func action_warehouse_plank() -> void:
	flags["found_warehouse_brandy"] = true
	sound("glass", Vector3(-26.0, 3.0, 27.2), 0.90)
	open_chest("warehouse_loose_plank_stash")
	note("warehouse_plank")


## ROLE-FLAG GATED: pher.patron_pavilion_wagers!
func action_patron_wager() -> void:
	flags["patron_ledger_inspected"] = true
	sound("coin", Vector3(0.0, 7.8, 22.0), 0.75)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "pher.patron_pavilion_wagers"))
	if sim != null:
		sim.call("place_fair_wager", unlocked)
	if touch != null and touch.get("rd") != null:
		if unlocked:
			(touch.get("rd") as Node).call("observe", "Patrons' Tea-Box — High-Stakes Wager Ledger Unlocked!",
				"Recognizing your standing, the Steward draws back the saffron curtain and lays the silver-clasped Patron Wager Ledger before your tea cup. You enter a 50-qud mark on the afternoon exhibition parade while spiced cacao tea steams beside the rail.")
		else:
			(touch.get("rd") as Node).call("observe", "Public Fairground Spectator Rail & Wager Tally",
				"The cushioned Judges' Tea-Box behind the saffron silk curtain stays reserved for Xanadui nobles and caravan-master champions. At the public timber rail you place an ordinary 10-qud wager with cheering fairgoers.")


func action_ring_fair_bell() -> void:
	flags["fair_bell_rung"] = true
	sound("bell", Vector3(6.2, 7.2, 8.4), 1.0)
	if sim != null:
		sim.set("fair_day_override", 0 if bool(sim.call("is_fair_day")) else 1)
		_apply_fair_day_visuals()
	note("fair_bell")


func action_shrine_incense() -> void:
	flags["shrine_incense_lit"] = true
	sound("azure_bell", Vector3(0.0, 6.6, 7.6), 0.80)
	note("wayside_shrine")


## ROLE-FLAG GATED: pher.ringmaster_exhibition_entry!
func action_ringmaster_podium() -> void:
	flags["visited_ringmaster"] = true
	sound("bell", Vector3(0.0, 6.5, -10.0), 0.85)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "pher.ringmaster_exhibition_entry"))
	var line := str(sim.call("dialogue_for_role", "fair_ringmaster")) if sim != null else ""
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe",
			"Grand Exhibition Ringmaster's Summons!" if unlocked else "Grand Exhibition Arena Podium", line)


func action_roast_pit() -> void:
	flags["visited_roast_pit"] = true
	sound("roaster", Vector3(-18.4, 6.4, 15.8), 0.85)
	note("roast_pit")


func action_cacao_roaster() -> void:
	flags["cacao_roasted"] = true
	_roast_burst_t = 8.0
	sound("roaster", Vector3(41.2, 6.4, -10.8), 0.95)
	note("cacao_roaster")


## CROSS-ZONE LINK #1: Hydraulic Cacao Press Lever -> animates twin rigs, fills moulds & dispatches Two Horns crate carrier!
func action_cacao_press() -> void:
	flags["cacao_pressed"] = true
	_press_burst_t = 6.0
	if sim != null:
		sim.call("dispatch_cacao_carrier")
	sound("press", Vector3(37.6, 6.8, 6.9), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Twin Hydraulic Cacao Press Rigs Cycling!",
			"You haul down the copper hydraulic valve lever. Both massive brass capstan wheels spin tight, driving the heated platens down into the roasted cacao baskets — golden cacao butter spills down the copper settling flumes while a warehouse porter lifts a stamped batch crate bound straight for Two Horns Factor House!")


func action_cacao_moulds() -> void:
	flags["took_cacao_cake"] = true
	sound("coin", Vector3(33.0, 6.3, 12.2), 0.70)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "pf_cacao_cake", 1)
	open_chest("cacao_mould_rack")
	note("cacao_moulds")


## CROSS-ZONE LINK #2: Main Fairground Lamp Knife-Switch -> toggles ALL 115 Electric Fairground Streetlamps LIVE!
func action_toggle_dynamo_lamps() -> void:
	flags["dynamo_switch_thrown"] = true
	_dynamo_on = not _dynamo_on
	_apply_dynamo_lamp_visuals()
	sound("dynamo", Vector3(-34.2, 6.6, 3.0), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe",
			"Main Fairground Lamp Knife-Switch — 115 Lamps BLAZING!" if _dynamo_on else "Main Fairground Lamp Knife-Switch — Circuit Cut!",
			"With a crisp arc across the heavy copper busbars, you throw the municipal switch. Across the entire Lower Fair Square Oval and Lake Erehwon stone quays, all one hundred and fifteen frosted-glass electric globes %s!" % ("flare warm white in unison" if _dynamo_on else "dim together to cool smoked glass"))


## IN-WORLD QUALIFYING TRIAL -> confers event.pher_champion_badge (unlocks pher.ringmaster_exhibition_entry!)
func action_qualifying_trial() -> void:
	flags["completed_qualifying_trial"] = true
	if sim != null:
		sim.call("grant_champion_badge")
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "pf_champion_rosette", 1)
	sound("bell", Vector3(6.8, 7.2, -32.4), 0.95)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Open Qualifying Caravan & Assay Trial Passed!",
			"You balance the sulfur tare weights cleanly, tighten a pack-glyptodont's saddle cinch without startling the beast, and log the exact Dalab road tally. The yard marshal pins a saffron-and-cobalt Phēr Contender's Rosette to your coat — the Ringmaster in the Exhibition Arena will now summon you onto the sand!")


## ROLE-FLAG GATED: pher.two_horns_backstage_tally!
func action_livestock_assay() -> void:
	flags["inspected_assay_yard"] = true
	sound("coin", Vector3(-19.2, 6.9, -25.2), 0.75)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "pher.two_horns_backstage_tally"))
	var line := str(sim.call("dialogue_for_role", "livestock_factor")) if sim != null else ""
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe",
			"Two Horns Backstage Livestock Assay Ledger" if unlocked else "Public Livestock Corral & Drover Rail", line)


func action_azure_bell() -> void:
	flags["azure_bell_rung"] = true
	sound("azure_bell", Vector3(26.0, 10.8, 32.4), 0.95)
	note("azure_bell")


func action_azure_meditate() -> void:
	flags["azure_meditated"] = true
	sound("azure_bell", Vector3(44.2, 10.4, 30.0), 0.80)
	note("azure_bell")


func action_bonded_ledger() -> void:
	flags["bonded_ledger_read"] = true
	open_chest("bonded_tally_chest")
	note("bonded_ledger")


## CROSS-ZONE LINK #3: Concealed Iron Bolt -> Drops Greased-Timber Cask Chute into Smuggler's Sluice Tunnel!
func action_drop_cask_chute() -> void:
	flags["cask_chute_dropped"] = true
	_chute_dropped = not _chute_dropped
	_apply_chute_visuals()
	sound("chute", Vector3(-11.2, -0.25, 27.8), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Hidden Cask-Chute Bolt Sprung!",
			"Sliding the greased iron bolt inside the Bonded Spirits Vault releases a counterweighted timber chute straight through the basalt seawall into the western Sluice Tunnel — revealing the exact illicit slide carrying twenty missing plum-brandy casks down to the Swīṭ Siṭrīm reed boathouse!")


func action_smuggler_stamp() -> void:
	flags["smuggler_stamp_found"] = true
	sound("glass", Vector3(-33.4, 1.90, 32.8), 0.95)
	open_chest("smuggler_skiff_stash")
	note("smuggler_stamp")


func _open_modal(title_s: String, fill_fn: Callable) -> void:
	_close_modal()
	_popup_layer = CanvasLayer.new()
	_popup_layer.layer = 35
	add_child(_popup_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(150, 96)
	panel.custom_minimum_size = Vector2(660, 320)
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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -4.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("lake_quays") and (zones["lake_quays"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["lake_quays"] as Node3D).get_meta("exterior_scenery") as Node3D
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
		if was:
			_cut = {}
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = float(_cam0[0])
			cam.far = float(_cam0[1])
			if sky != null and sky.env != null:
				sky.env.fog_enabled = true
				sky.env.volumetric_fog_enabled = true
				sky.env.glow_enabled = true
		return
	if sc_node != null:
		sc_node.visible = false
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "fair_oval"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 88.0))
	if sky != null and sky.env != null:
		sky.env.fog_enabled = false
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _step_machinery(dt: float) -> void:
	# 1. Spin Oil-Licence Dynamo Flywheel
	if zones.has("oil_dynamo") and (zones["oil_dynamo"] as Node3D).has_meta("dynamo_rig"):
		var dr: Dictionary = (zones["oil_dynamo"] as Node3D).get_meta("dynamo_rig")
		var fw: Node3D = dr["flywheel"]
		fw.rotation.x += dt * (2.6 if _dynamo_on else 0.25)
	# 2. Rotate Bronze Cacao Roasting Drums & Cycle Twin Hydraulic Cacao Press Rigs!
	if zones.has("cacao_yards") and (zones["cacao_yards"] as Node3D).has_meta("cacao_rig"):
		var cr: Dictionary = (zones["cacao_yards"] as Node3D).get_meta("cacao_rig")
		_roast_burst_t = maxf(0.0, _roast_burst_t - dt)
		_press_burst_t = maxf(0.0, _press_burst_t - dt)
		var r_spd := 1.8 if _roast_burst_t > 0.0 else 0.72
		for dm: Node3D in (cr["drums"] as Array):
			dm.rotation.x += dt * r_spd
		var p_spd := 2.4 if _press_burst_t > 0.0 else 0.48
		for pr: Dictionary in (cr["presses"] as Array):
			if not bool(pr.get("glb", false)):
				var wh: Node3D = pr["wheel"]
				wh.rotation.y += dt * p_spd
				var pl: Node3D = pr["platen"]
				pl.position.y = 2.18 + 0.24 * sin(Time.get_ticks_msec() * 0.001 * p_spd)
		(cr["lever"] as Node3D).rotation.z = -0.55 if _press_burst_t > 0.0 else 0.32
	if zones.has("cacao_yards") and (zones["cacao_yards"] as Node3D).has_meta("roast_light"):
		(zones["cacao_yards"] as Node3D).get_meta("roast_light").light_energy = 8.4 if _roast_burst_t > 0.0 else 6.4


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "The Fairground at Phēr", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	_step_machinery(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var lamp_s := "115 Lamps ON" if _dynamo_on else "115 Lamps OFF"
			_clock_lbl.text = "Phēr Fairground · %s · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), lamp_s
			]
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
	if folk != null:
		folk.call("draw", dt, cam.global_position, zones)
	if touch != null and _cut.is_empty():
		if hud != null:
			hud.visible = not _batch_hide_hud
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
	_batch_hide_hud = bool(job.get("hide_ui", true)) and str(job.get("hold", "")) == ""
	if _cut.is_empty() and job.has("eye") and job.has("at"):
		var e_a: Array = job["eye"]; var t_a: Array = job["at"]
		var ev := Vector3(float(e_a[0]), float(e_a[1]), float(e_a[2]))
		var tv := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
		_batch_lock = {"eye": ev, "at": tv}
		cam.global_position = ev
		cam.look_at(tv, Vector3.UP)
	else:
		_batch_lock = {}
	if job.has("hour") and sky != null:
		sky.hour = float(job["hour"])
		sky.call("_update")
	if job.has("dynamo_on"):
		_dynamo_on = bool(job["dynamo_on"])
	if job.has("chute_dropped"):
		_chute_dropped = bool(job["chute_dropped"])
		_apply_chute_visuals()
	if job.has("day") or job.has("sim_hour") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("sim_hour", job.get("hour", _opt["hour"])))
		if sim != null:
			sim.set("fair_day_override", -1)
			sim.call("jump_to", d_i, hr)
	_apply_fair_day_visuals()
	_apply_dynamo_lamp_visuals()
	_apply_role_gate_visuals()
	if folk != null:
		folk.call("draw", 2.0, cam.global_position, zones)
	if job.has("zone"):
		_enter(str(job["zone"]), true)
	elif job.has("eye"):
		var e: Array = job["eye"]
		_enter(_zone_at(Vector3(float(e[0]), float(e[1]), float(e[2]))), true)
	if touch != null:
		var tjob := job.duplicate()
		if not _cut.is_empty():
			tjob["hold"] = ""
		elif str(tjob.get("hold", "")) == "alt":
			tjob["hold"] = "all"
		touch.call("batch", tjob, active)
		if (not _cut.is_empty() or _batch_hide_hud) and touch.get("hl") != null:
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
