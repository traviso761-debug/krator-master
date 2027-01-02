extends "res://xanadu/xa_scene_base.gd"
## CUSTOM IZIZ EMBASSY & TRADE MISSION FOR EREWHON (`godot/erewhon_iziz_embassy.tscn`)
## "The Copper-Domed House of the Sun and Orb, Rare-Earth Strongroom & Mech-Parts Fondaco"
##
## Sized 1:1 to Erehwon District D7 East (local X in [-44, +44], Z in [-38, +38]; Lake Erehwon
## datum -520.0 m, 1.71 atm, 26.9 C, SITE_PX = (841.0, 1507.9)):
##   - 8 zones, 32 strictly non-overlapping rooms, 49 links across -3.6 m to +22.0 m!
##   - Warm desert-sandstone render (#e9cb8c / #f1ece0), vivid Iziz Orange (#e07a2a / #c4641e),
##     Ribbed Verdigris Copper Dome (#4e8d7e), Dark Oiled Hardwood Jettied Galleries (#4a2e1c),
##     Teal Niche Bands (#2f8f8a), Gilt Sun-and-Orb Finials (#d2a84a) & Warm Electric Filament Sconces (#ffcf8a)!
##   - Twins 3.5x3.2 m Choke-Gauge painted orange on Mech Bay shipping arch; hound-sized `iz_catulus`
##     drone on service cradle + cream-and-orange `iz_six_wheeler` Courier (strictly ZERO 13 m siege mechs!).
##   - 19 Physical-Verb [E] Gadgets + 4 Lootable Chests + 3 Cross-Zone Mechanical Links!
##   - 66 Embodied Named MPFB2 NPCs (KratorSimCrowd verified incl. 2 green-skin Dalab attachés + sculpted fallback).
##   - Strict Opt-In Role-Flag Contract (KQuestFlags on `core/quest/roles/erewhon-iziz-embassy.json`)!

const Plan := preload("res://erewhon_iziz/iz_plan.gd")
const IzMats := preload("res://erewhon_iziz/iz_mats.gd")
const IzZone := preload("res://erewhon_iziz/iz_zone.gd")
const IzAudio := preload("res://erewhon_iziz/iz_audio.gd")
const IzTouch := preload("res://erewhon_iziz/iz_touch.gd")
const IzWords := preload("res://erewhon_iziz/iz_words.gd")
const IzWares := preload("res://erewhon_iziz/iz_wares.gd")
const IzSimLayer := preload("res://erewhon_iziz/iz_sim_layer.gd")
const IzFolk := preload("res://erewhon_iziz/iz_folk.gd")
const IzBodies := preload("res://erewhon_iziz/iz_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(841.0, 1507.9)
const PRESSURE_ATM := 1.71
const DAY_OF_YEAR := 112

const BUILDERS := {
	"iz_forecourt":    "res://erewhon_iziz/iz_z_forecourt.gd",
	"iz_mech_bay":     "res://erewhon_iziz/iz_z_mech_bay.gd",
	"iz_audience":     "res://erewhon_iziz/iz_z_audience.gd",
	"iz_bourse":       "res://erewhon_iziz/iz_z_bourse.gd",
	"iz_solar_chapel": "res://erewhon_iziz/iz_z_solar_chapel.gd",
	"iz_chancery":     "res://erewhon_iziz/iz_z_chancery.gd",
	"iz_badgir_tower": "res://erewhon_iziz/iz_z_badgir_tower.gd",
	"iz_pouch_vault":  "res://erewhon_iziz/iz_z_pouch_vault.gd",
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
var safe := Vector3(-2.0, 0.1, 35.0)
var flags := {
	"municipal_power": true,     # Cross-Zone Link #1: municipal xa_generator electric mode (vs backup amber)
	"catulus_ping": false,       # Cross-Zone Link #2: Catulus optical calibration -> Map Table beacon
	"radio_locked": false,       # Cross-Zone Link #3: Ancient Radio tuned -> Quiet-Copy ticker strip
	"fan_screen_wide": false,
	"badgir_open": true,
	"mast_hoisted": false,
}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 4, "hour": 10.5}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _anim_t := 0.0
var _catulus_sweep_t := 0.0
var _helio_flash_t := 0.0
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

	process_priority = 10
	get_viewport().positional_shadow_atlas_16_bits = false
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	_setup_sky_and_roots(SITE_PX, PRESSURE_ATM, float(_opt["hour"]), 340.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://erewhon_iziz/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = IzAudio.new()
	audio.name = "IzAudio"
	add_child(audio)

	touch = IzTouch.new()
	touch.name = "IzTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("erewhon_iziz", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_week_shortcuts()

	var start_pos := Vector3(-2.0, 0.1, 35.0)
	var start_yaw := 0.0    # Faces North (-Z) straight through South Fondaco Gate into Courier Bay & Verdigris Dome!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Iziz/Xanadu sculpted fallback (pieces/ absent)"
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	print("EREWHON IZIZ EMBASSY READY in %d ms (zones=%d, rooms=%d, citizens=%d, flags=%s, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), rooms.size(),
		(sim.get("citizens") as Array).size() if sim != null else 0,
		str(qf.active_flags()) if qf != null else "[]",
		c_mode
	])


func height_at(x: float, z: float) -> float:
	if x >= -18.0 and x <= 18.0 and z >= -18.0 and z <= 4.0:
		return 0.6
	return 0.0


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
	IzMats.add_all(mats)
	IzWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("EREWHON IZIZ EMBASSY %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = IzZone.new()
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
	# Warm Erehwon Waterfront sunlight illuminates open-sky zones, Audience Dome oculus, Solar Chapel cupola,
	# Jettied Lake Gallery & Heliograph Deck — NEVER washing out subterranean Z8 Strongroom!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (
			(1 << (1 + ORDER.find("iz_forecourt")))
			| (1 << (1 + ORDER.find("iz_mech_bay")))
			| (1 << (1 + ORDER.find("iz_audience")))
			| (1 << (1 + ORDER.find("iz_bourse")))
			| (1 << (1 + ORDER.find("iz_solar_chapel")))
			| (1 << (1 + ORDER.find("iz_chancery")))
			| (1 << (1 + ORDER.find("iz_badgir_tower")))
			| (1 << 19)
		)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = 0xFFFFF
		sun.shadow_bias = 0.015
		sun.shadow_normal_bias = 0.6


func _build_sim() -> void:
	sim = IzSimLayer.new()
	sim.name = "IzSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and IzBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "IzCrowd"
		crowd.set("spawn_specs", IzBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 130.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 20.0)
		add_child(crowd)
		_mpfb_active = true
	folk = IzFolk.new()
	folk.name = "IzFolk"
	add_child(folk)
	folk.call("setup", sim, self, crowd)
	folk.call("draw", 2.0, safe)


func _setup_environment() -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 1.10
	env.ssao_intensity = 1.25
	env.glow_enabled = true
	env.glow_intensity = 0.30
	env.glow_bloom = 0.10
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0016
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["South Fondaco Gate & Treaty Boundary Stele", Vector3(-2.0, 0.1, 35.0), 0.0],
		["Embassy Forecourt & Six-Wheeler Courier Bay", Vector3(-3.0, 0.1, 22.0), 30.0],
		["Twins 3.5x3.2 m Choke-Gauge & Catulus Drone Bay", Vector3(24.0, 0.1, 26.0), -90.0],
		["Octagonal Verdigris-Copper Audience Dome (+0.6 m)", Vector3(0.0, 0.7, -3.5), 0.0],
		["Twin-House Factors' Bourse (Getmastarz vs. Goldanda)", Vector3(-29.0, 0.1, -6.0), 90.0],
		["Whitewashed Imperial Solar Flamen Chapel", Vector3(26.0, 0.1, -13.0), -90.0],
		["Jettied Hardwood Lake-View Gallery (+4.4 m)", Vector3(2.0, 4.5, -33.0), 0.0],
		["Imperial Legate's Crater-Map Salon (+4.4 m)", Vector3(-6.0, 4.5, -24.0), -90.0],
		["Watch Intelligence Quiet-Copy Cipher Attic (+4.4 m)", Vector3(12.2, 4.5, -20.0), -160.0],
		["Repaired Ancient-Radio Relay Room (+11.0 m)", Vector3(31.5, 11.1, -30.0), -90.0],
		["Optical Heliograph Roof Deck (+22.0 m)", Vector3(28.0, 22.1, -26.0), 0.0],
		["Subterranean Rare-Earth Assay & 0.5 t Pouch Cage (-3.6 m)", Vector3(-6.0, -3.5, -13.0), 180.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_week_shortcuts() -> void:
	if ui == null:
		return
	var jump_days := [
		["iz_d1", "Jump to Manḍē 14:00 (Getmastarz vs. Goldanda Rare-Earth Auction)", "1", 1, 14.0],
		["iz_d2", "Jump to Ṭyūsḍē 11:00 (Xanadu Treasury & Mercenary Parley)", "2", 2, 11.0],
		["iz_d3", "Jump to Vensḍē 15:00 (Courier Split-Tally & Dalab Attaché Tea)", "3", 3, 15.0],
		["iz_d4", "Jump to Tarsḍē 11:30 (0.5 t Diplomatic Pouch Sealing Day)", "4", 4, 11.5],
		["iz_d5", "Jump to Firaiḍē 16:30 (Ancient-Radio Strongbow Carrier Window)", "5", 5, 16.5],
		["iz_d6", "Jump to Sa'arḍē 19:45 (Dusk Electric Banquet & Chandelier Salon)", "6", 6, 19.75],
		["iz_d0", "Jump to Sanḍē 10:30 (Quiet Solar Chapel & Legate War-Map)", "7", 0, 10.5],
	]
	for q: Array in jump_days:
		var d_i := int(q[3]); var hr := float(q[4]); var lbl := str(q[1])
		ui.call("register_shortcut", str(q[0]), "7-Day Iziz Embassy Schedule", lbl, str(q[2]), KEY_NONE, func() -> void:
			sim.call("jump_to", d_i, hr)
			if sky != null:
				sky.hour = hr
			toast(str(sim.call("clock_str")), lbl, 4.5), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new()
	_title.position = Vector2(28, 76)
	_title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.88, 0.70, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.94, 0.56, 0.24, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.90, 0.72, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in IzWares.CHESTS:
		var spec: Dictionary = IzWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "iz_forecourt"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	if not _seen.has(zid) and _batch_jobs.is_empty():
		_seen[zid] = true
		var spec: Dictionary = Plan.ZONES.get(zid, {})
		if _title != null:
			_title.text = str(spec.get("title", zid))
			_subt.text = str(spec.get("sub", ""))
			_title_t = 3.2


func _enforce_lighting(is_cut: bool) -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	var hr := float(sky.hour)
	var dusk_k := clampf((hr - 17.5) / 2.2, 0.0, 1.0) if hr >= 17.5 else (1.0 if hr < 5.5 else 0.0)
	if sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		if is_cut:
			sun.rotation_degrees = Vector3(-38.0, -32.0, 0.0)
			sun.light_color = Color(1.00, 0.94, 0.84)
			sun.light_energy = 2.30
		else:
			# Warm sunlit waterfront day -> deep cooling Erehwon dusk so electric #ffcf8a lamps POP dramatically!
			sun.rotation_degrees = Vector3(lerpf(-42.0, -14.0, dusk_k), lerpf(-34.0, -68.0, dusk_k), 0.0)
			sun.light_color = Color(1.00, 0.94, 0.84).lerp(Color(0.92, 0.50, 0.34), dusk_k)
			sun.light_energy = lerpf(2.85, 0.36, dusk_k)
	if is_cut:
		env.fog_enabled = false
		env.volumetric_fog_enabled = false
		env.glow_enabled = false
		env.ambient_light_sky_contribution = 0.72
		env.ambient_light_color = Color(0.64, 0.58, 0.50)
		env.ambient_light_energy = 0.72
		env.tonemap_exposure = float(_cut.get("bright", 1.15))
		return
	env.fog_enabled = true
	var spec: Dictionary = Plan.ZONES.get(active, {})
	var is_out := bool(spec.get("outside", false))
	var sk := float(spec.get("sky", 0.20))
	var base_amb_e := 0.80 if is_out else (0.14 if sk < 0.10 else 0.21)
	var dusk_amb_e := 0.16 if is_out else 0.11
	env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.18, sk * 0.65), 0.12 if is_out else 0.06, dusk_k)
	env.ambient_light_color = (spec.get("fog", Color(0.42, 0.36, 0.28)) as Color).lerp(Color(0.10, 0.16, 0.30), dusk_k * 0.82)
	env.ambient_light_energy = lerpf(base_amb_e, dusk_amb_e, dusk_k)
	env.tonemap_exposure = lerpf(1.06 if is_out else 1.10, 1.14, dusk_k)

	# Boost electric filament lamps warmly at dusk & apply Cross-Zone Link #1 (Municipal Electric vs Backup Amber)!
	var muni_on := bool(flags.get("municipal_power", true))
	var power_mul := (1.0 + dusk_k * 1.45) * (1.0 if muni_on else 0.62)
	var tint_col := Color(1.00, 0.80, 0.46) if muni_on else Color(1.00, 0.54, 0.18)
	for zid: String in zones:
		var z: Node3D = zones[zid]
		if z.has_meta("elec_lights"):
			for lv: Variant in (z.get_meta("elec_lights") as Array):
				if lv is OmniLight3D:
					var l: OmniLight3D = lv as OmniLight3D
					if not l.has_meta("base_e"):
						l.set_meta("base_e", l.light_energy)
						l.set_meta("base_c", l.light_color)
					var zid_dusk_extra := 1.45 if (zid == "iz_forecourt" and dusk_k > 0.3) else 1.0
					l.light_energy = float(l.get_meta("base_e")) * power_mul * zid_dusk_extra
					var bc: Color = l.get_meta("base_c")
					l.light_color = bc if muni_on else bc.lerp(tint_col, 0.72)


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
	var n: Dictionary = IzWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("vault", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Erehwon Iziz Embassy trade mission stores.",
			"sealed": false,
		})


# ==============================================================================
# ALL 19 PHYSICAL-VERB GADGETS & 3 CROSS-ZONE MECHANICAL LINKS!
# ==============================================================================

func action_stele_and_mast() -> void:
	flags["mast_hoisted"] = not bool(flags.get("mast_hoisted", false))
	sound("latch", Vector3(-7.4, 1.4, 34.8), 0.85)
	note("fondaco_limit_stele")


func action_courier_truck() -> void:
	flags["courier_inspected"] = true
	sound("servo", Vector3(-10.8, 1.4, 19.2), 0.78)
	note("courier_six_wheeler")


## Cross-Zone Link #2: `iz_catulus` Drone Calibration (Z2) -> Legate's Map Table Beacon (Z6 +4.4 m)!
func action_catulus_drone() -> void:
	flags["catulus_ping"] = true
	_catulus_sweep_t = 6.0
	sound("servo", Vector3(32.0, 1.4, 26.5), 1.0)
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var extra := ""
	if qf != null and qf.can_trigger("iziz_embassy.deviser_salvage_parley"):
		extra = "\n\n[Rare Devisers Ally Recognized] The Forgemaster unhooks the gantry cord so you can inspect the optical servo linkages up close — noting an amber telemetry ping flashing live onto the Crater-Map Table upstairs!"
	else:
		extra = "\n\n[Telemetry Linked] The Catulus cycles its optical head smoothly and beams an amber calibration pulse directly onto the Legate's Crater-Map Table upstairs!"
	if touch != null and touch.get("rd") != null:
		var n := IzWords.note("catulus_survey_drone")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_actuator_bench() -> void:
	if not bool(flags.get("took_clockwork_curio", false)):
		flags["took_clockwork_curio"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "iz_clockwork_curio", 1)
	sound("scale", Vector3(13.2, 1.2, 7.2), 0.85)
	note("actuator_caliper_bench")


func action_vinzenda_lararium() -> void:
	flags["lararium_inspected"] = true
	sound("latch", Vector3(-5.8, 2.0, -15.4), 0.72)
	note("vinzenda_bust_lararium")


func action_sun_ray_lectern() -> void:
	flags["treaty_read"] = true
	sound("latch", Vector3(3.4, 1.6, -9.8), 0.68)
	note("sun_ray_lectern")


## Cross-Zone Link #1: Municipal Power Breaker (Z5) <-> Audience Chandelier (Z3), Radio (Z7) & Vault Bulbs (Z8)!
func action_electric_breaker(where: String) -> void:
	flags["municipal_power"] = not bool(flags.get("municipal_power", true))
	flags["breaker_thrown"] = true
	sound("breaker", eye_feet() + Vector3(0, 1.2, 0), 1.0)
	var mode_s := "CRISP MUNICIPAL ELECTRIC (#ffcf8a from Erehwon's powerhouse across Fondaco Ave)" if bool(flags["municipal_power"]) else "WARM EMERGENCY BATTERY AMBER (isolated from municipal grid)"
	if touch != null and touch.get("rd") != null:
		var nid := "dome_chandelier_switch" if where == "audience" else "municipal_transformer"
		var n := IzWords.note(nid)
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + "\n\n[Embassy Circuit Now On] " + mode_s)


func action_bourse_exchange() -> void:
	flags["bourse_traded"] = true
	sound("coin", Vector3(-35.0, 1.2, -1.0), 0.90)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		if sim != null:
			sim.call("exchange_qud_to_talent", 1)
		note("factors_exchange_scale")
		return
	_open_modal("Twin-House Factors' Bourse — 20 Gold Quds = 1 Izani Talent", func(box: VBoxContainer) -> void:
		var qbal := int((sim.get("money") as RefCounted).call("balance", "player_purse_qud")) / 100
		var tbal := int((sim.get("money") as RefCounted).call("balance", "player_purse_talent")) / 100
		var hdr := Label.new(); hdr.text = "Purse: %d Quds  |  %d Izani Talents  (Official Par: 20 Quds = 1 Talent)" % [qbal, tbal]
		box.add_child(hdr)
		var btn_ex := Button.new(); btn_ex.text = "Exchange 20 Gold Quds -> 1 Izani Talent"
		btn_ex.pressed.connect(func() -> void:
			sim.call("exchange_qud_to_talent", 1)
			sound("coin", Vector3(-35.0, 1.2, -1.0), 0.95)
			_close_modal(); action_bourse_exchange())
		box.add_child(btn_ex)
		for g: Dictionary in IzWares.BOURSE_SHOP:
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.text = "%s — %d quds" % [str(g["name"]), int(g["price_qud"])]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var btn := Button.new(); btn.text = "Buy"
			btn.pressed.connect(func() -> void:
				var paid := int((sim.get("money") as RefCounted).call("exchange", "player_purse_qud", "house_getmastarz_till", int(g["price_qud"]) * 100, "Bourse Purchase"))
				if paid > 0 and touch != null and touch.get("inv") != null:
					(touch.get("inv") as RefCounted).call("add", str(g["id"]), 1)
					sound("coin", Vector3(-35.0, 1.2, -1.0), 0.90)
					_close_modal(); action_bourse_exchange())
			row.add_child(btn)
			box.add_child(row)
	)


func action_musketeer_ledger() -> void:
	flags["musketeer_ledger_read"] = true
	sound("latch", Vector3(-22.0, 1.2, -31.0), 0.72)
	note("musketeer_contract_desk")


func action_solar_altar() -> void:
	flags["solar_taper_lit"] = true
	sound("scale", Vector3(39.0, 1.4, -13.0), 0.78)
	note("solar_chapel_altar")


func action_crater_map() -> void:
	flags["crater_map_studied"] = true
	sound("latch", Vector3(0.0, 5.4, -24.0), 0.78)
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var admitted := qf != null and qf.can_trigger("iziz_embassy.legate_salon_audience")
	var extra := ""
	if bool(flags.get("catulus_ping", false)):
		extra += "\n\n[Cross-Zone Link #2 Active] The amber telemetry lamp beside the Crater rim pulses steadily in sync with the calibrated Catulus survey drone downstairs!"
	if admitted:
		extra += "\n\n[Legate Salon Audience Active] " + IzWords.talk("legate_crater_map_audience")
	else:
		extra += "\n\n[Default Courtesy Mode] " + IzWords.talk("legate_watch_generic_courtesy")
	if touch != null and touch.get("rd") != null:
		var n := IzWords.note("crater_map_table")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_legate_armillary() -> void:
	flags["armillary_spun"] = true
	sound("scale", Vector3(-6.4, 5.6, -20.2), 0.80)
	note("legate_armillary_shelves")


func action_quiet_copy_bench() -> void:
	flags["fan_screen_wide"] = not bool(flags.get("fan_screen_wide", false))
	flags["quiet_copy_found"] = true
	if touch != null and touch.get("inv") != null and not bool(flags.get("has_seal_rubbing", false)):
		flags["has_seal_rubbing"] = true
		(touch.get("inv") as RefCounted).call("add", "iz_crescent_seal_rubbing", 1)
	sound("latch", Vector3(14.8, 5.4, -15.0), 0.90)
	var extra := ""
	if bool(flags.get("radio_locked", false)):
		extra += "\n\n[Cross-Zone Link #3 Active] The cipher ticker beside the green lamp has just printed a crisp Strongbow-Talia carrier strip relayed straight from the +11 m Ancient-Radio Console!"
	if touch != null and touch.get("rd") != null:
		var n := IzWords.note("quiet_copy_fan_latch")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Cross-Zone Link #3: Ancient-Radio Console (Z7 +11 m) -> Quiet-Copy Cipher Ticker (Z6 +4.4 m)!
func action_ancient_radio() -> void:
	flags["radio_locked"] = true
	if sim != null:
		var st: Dictionary = sim.get("stocks")
		st["radio_strips_printed"] = int(st.get("radio_strips_printed", 1)) + 1
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "iz_cipher_strip", 1)
	sound("radio", Vector3(35.0, 12.2, -30.0), 1.0)
	if touch != null and touch.get("rd") != null:
		var n := IzWords.note("ancient_radio_console")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + "\n\n[Carrier Locked] Strongbow-Talia relay locked! A fresh cipher pulse strip is printing right now inside the Watch Intelligence Quiet-Copy Attic downstairs.")


func action_badgir_wheel() -> void:
	flags["badgir_open"] = not bool(flags.get("badgir_open", true))
	flags["badgir_turned"] = true
	sound("vault", Vector3(34.0, 12.4, -25.0), 0.88)
	note("badgir_louver_wheel")


func action_heliograph_sight() -> void:
	flags["heliograph_flashed"] = true
	_helio_flash_t = 4.5
	sound("scale", Vector3(31.2, 23.4, -30.0), 0.90)
	note("roof_heliograph_sight")


func action_spectral_assay() -> void:
	flags["ore_assayed"] = true
	sound("radio", Vector3(-6.2, -2.5, -18.2), 0.85)
	note("spectral_assay_bench")


func action_pouch_weigh_cage() -> void:
	flags["pouch_weighed"] = true
	sound("vault", Vector3(-1.6, -2.4, -1.8), 0.95)
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var pouch_ok := qf != null and qf.can_trigger("iziz_embassy.strongbow_caravan_pouch")
	var extra := ""
	if pouch_ok:
		extra = "\n\n[Strongbow / Two Horns Access Active] " + IzWords.talk("factor_pouch_weigh_access")
	else:
		extra = "\n\n[Weigh-Cage Reading: 498.0 / 500.0 kg] " + IzWords.talk("factor_generic_bourse_trade")
	if touch != null and touch.get("rd") != null:
		var n := IzWords.note("pouch_weigh_cage")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func _open_modal(title_s: String, fill_fn: Callable) -> void:
	_close_modal()
	_popup_layer = CanvasLayer.new()
	_popup_layer.layer = 35
	add_child(_popup_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(160, 90)
	panel.custom_minimum_size = Vector2(640, 380)
	_popup_layer.add_child(panel)
	var vb := VBoxContainer.new(); panel.add_child(vb)
	var tl := Label.new(); tl.text = title_s; vb.add_child(tl)
	var sc := ScrollContainer.new(); sc.size_flags_vertical = Control.SIZE_EXPAND_FILL; vb.add_child(sc)
	_popup_box = VBoxContainer.new(); sc.add_child(_popup_box)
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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -5.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	if not j.has("cut"):
		if was:
			_cut = {}
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = float(_cam0[0])
			cam.far = float(_cam0[1])
			if sky != null and sky.env != null:
				sky.env.volumetric_fog_enabled = true
				sky.env.glow_enabled = true
				sky.env.tonemap_exposure = 1.05
		return
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "iz_forecourt"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 95.0))


func _step_rigs(dt: float) -> void:
	_anim_t += dt
	# 1. Protecting-Power Mast Pennant wave & halyard hoist
	if zones.has("iz_forecourt") and (zones["iz_forecourt"] as Node3D).has_meta("mast_rig"):
		var mr: Dictionary = (zones["iz_forecourt"] as Node3D).get_meta("mast_rig")
		var fn: Node3D = mr["flag"] as Node3D
		fn.rotation.y = sin(_anim_t * 2.1) * 0.16
		fn.position.y = lerpf(fn.position.y, float(mr["base_y"]) + (0.65 if bool(flags.get("mast_hoisted", false)) else 0.0), minf(1.0, dt * 3.0))
	# 2. Catulus Survey Drone optical sweep & amber lens pulse (Cross-Zone Link #2!)
	if zones.has("iz_mech_bay") and (zones["iz_mech_bay"] as Node3D).has_meta("catulus_rig"):
		var cr: Dictionary = (zones["iz_mech_bay"] as Node3D).get_meta("catulus_rig")
		var hp: Node3D = cr["head"] as Node3D
		var lm: StandardMaterial3D = cr["lens_mat"] as StandardMaterial3D
		var spd := 3.6 if _catulus_sweep_t > 0.0 else 0.9
		_catulus_sweep_t = maxf(0.0, _catulus_sweep_t - dt)
		hp.rotation.y = float(cr["base_yaw"]) + sin(_anim_t * spd) * 0.42
		lm.emission_energy_multiplier = 4.2 if _catulus_sweep_t > 0.0 else 2.2
	# 3. Municipal Transformer Master Knife-Switch (Cross-Zone Link #1!)
	if zones.has("iz_solar_chapel") and (zones["iz_solar_chapel"] as Node3D).has_meta("breaker_rig"):
		var br: Dictionary = (zones["iz_solar_chapel"] as Node3D).get_meta("breaker_rig")
		(br["handle"] as Node3D).rotation.x = -0.38 if bool(flags.get("municipal_power", true)) else 0.55
	# 4. Legate Map Table Catulus Beacon + Art Deco Fan-Screen + Quiet-Copy Ticker (Cross-Zone Links #2 & #3!)
	if zones.has("iz_chancery"):
		var cz: Node3D = zones["iz_chancery"]
		if cz.has_meta("map_rig"):
			var bm: StandardMaterial3D = ((cz.get_meta("map_rig") as Dictionary)["beacon_mat"]) as StandardMaterial3D
			var ping := bool(flags.get("catulus_ping", false))
			bm.emission_energy_multiplier = (2.6 + 1.8 * sin(_anim_t * 6.0)) if ping else 0.75
		if cz.has_meta("fan_screen_rig"):
			var fp: Node3D = ((cz.get_meta("fan_screen_rig") as Dictionary)["pivot"]) as Node3D
			var tgt_r := -1.35 if bool(flags.get("fan_screen_wide", false)) else -0.78
			fp.rotation.y = lerpf(fp.rotation.y, tgt_r, minf(1.0, dt * 4.0))
		if cz.has_meta("quiet_copy_rig"):
			var qr: Dictionary = cz.get_meta("quiet_copy_rig")
			var locked := bool(flags.get("radio_locked", false))
			(qr["ticker_mat"] as StandardMaterial3D).emission_energy_multiplier = 1.65 if locked else 0.22
	# 5. Ancient-Radio CRT Glow, Badgir Louver Wheel & Roof Heliograph Flash!
	if zones.has("iz_badgir_tower"):
		var bz: Node3D = zones["iz_badgir_tower"]
		if bz.has_meta("radio_rig"):
			var cm: StandardMaterial3D = ((bz.get_meta("radio_rig") as Dictionary)["crt_mat"]) as StandardMaterial3D
			cm.emission_energy_multiplier = 1.85 if bool(flags.get("radio_locked", false)) else 0.95
		if bz.has_meta("louver_rig"):
			var wn: Node3D = ((bz.get_meta("louver_rig") as Dictionary)["wheel"]) as Node3D
			wn.rotation.z = lerpf(wn.rotation.z, 1.2 if bool(flags.get("badgir_open", true)) else 0.0, minf(1.0, dt * 3.0))
		if bz.has_meta("helio_rig"):
			var hr: Dictionary = bz.get_meta("helio_rig")
			_helio_flash_t = maxf(0.0, _helio_flash_t - dt)
			(hr["mirror_mat"] as StandardMaterial3D).emission_energy_multiplier = 4.6 if _helio_flash_t > 0.0 else 0.55


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Custom Iziz Embassy & Trade Mission — Erewhon D7 East", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
		_enforce_lighting(false)
	else:
		_enforce_lighting(true)
	_step_rigs(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var qbal := int((sim.get("money") as RefCounted).call("balance", "player_purse_qud")) / 100
			var tbal := int((sim.get("money") as RefCounted).call("balance", "player_purse_talent")) / 100
			_clock_lbl.text = "Iziz Embassy (Erewhon) · %s · %d Quds / %d T  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), qbal, tbal
			]
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
	if not _batch_jobs.is_empty() and ui != null:
		var job_now: Dictionary = _batch_jobs[_batch_i] if (_batch_i >= 0 and _batch_i < _batch_jobs.size()) else {}
		if bool(job_now.get("hide_ui", true)):
			ui.set("visible", false)
			var pill: Variant = ui.get("show_pill")
			if pill is Control:
				(pill as Control).visible = false
	if folk != null:
		folk.call("draw", dt, cam.global_position, zones)
	if touch != null:
		ctx_now = KInteract.ctx(eye_feet(), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
		touch.call("step", dt, ctx_now, walk_mode, hud)
	if _title_t > 0.0 and _title != null:
		_title_t = maxf(0.0, _title_t - dt)
		var a := minf(1.0, _title_t * 1.2)
		_title.modulate.a = a
		_subt.modulate.a = a


## Batch screenshot hook invoked by xa_scene_base._next_batch_job!
func _on_batch_hook(job: Dictionary) -> void:
	cam.fov = float(job.get("fov", 68.0))
	_set_cut(job)
	if _cut.is_empty() and job.has("eye") and job.has("at"):
		var e_a: Array = job["eye"]; var t_a: Array = job["at"]
		var ev := Vector3(float(e_a[0]), float(e_a[1]), float(e_a[2]))
		var tv := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
		_batch_lock = {"eye": ev, "at": tv}
		cam.global_position = ev
		cam.look_at(tv, Vector3.UP)
	else:
		_batch_lock = {}
	if job.has("day") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("hour", _opt["hour"]))
		if sim != null:
			sim.call("jump_to", d_i, hr)
		if sky != null:
			sky.hour = hr
			sky.call("_update")
		if folk != null:
			folk.call("draw", 2.0, cam.global_position, zones)
	if job.has("power"):
		flags["municipal_power"] = bool(job["power"])
	if job.has("catulus_ping"):
		flags["catulus_ping"] = bool(job["catulus_ping"])
	if job.has("radio_locked"):
		flags["radio_locked"] = bool(job["radio_locked"])
	if _cut.is_empty():
		if job.has("zone"):
			_enter(str(job["zone"]), true)
		elif job.has("eye"):
			var e: Array = job["eye"]
			_enter(_zone_at(Vector3(float(e[0]), float(e[1]), float(e[2]))), true)
	if touch != null:
		var tjob := job.duplicate()
		if str(tjob.get("hold", "")) == "alt":
			tjob["hold"] = "all"
		touch.call("batch", tjob, active)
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
