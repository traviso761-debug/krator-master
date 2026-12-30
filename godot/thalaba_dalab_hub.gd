extends "res://xanadu/xa_scene_base.gd"
## THE DALAB TRADE MISSION & BIO-HUB IN THALABA — "THE GREEN BENCH & HOUSE OF THE RADIATING EYE"
## Standalone playable Godot 4.7.2 landmark sized 1:1 to Thalaba's East Bench (X:358..469, Z:44..148;
## local origin = Thalaba (412.0, +9.0, 96.0); 8 zones, 30 rooms, 33 links, 5 vertical levels).
##
## Features:
##   - Dual-scale architecture: Giant-order (>= 4.8 m H) vs caste-boundary human doors (2.25..2.50 m H)
##   - Real MakeHuman MPFB2 KratorSimCrowd (60 citizens including 6 towering 3.8 m 2A/4A Dalab Giants!)
##   - Live KMods Flesh-Shaper Grafting Clinic (all 14 bio mods installable via KMoney & Dagod's Tokens!)
##   - 3 Cross-Zone Linkages (Sulfur Valve -> Gene-Garden + Clinic Drum; Hormone Bell -> Giant at Hatch;
##     God-Terminal Relay Shrine -> Tape Reels Spin & Specimen Wing Unlatches!)
##   - Strict 3-tier lighting law & canonical fixed-width English ONLY on the pre-Cataclysm God-Terminal.
##
## Run:
##   godot --path godot res://thalaba_dalab_hub.tscn
##   ... -- --no-gi --day=3 --hour=8.2
##   ... -- --shot-batch=<abs>.json   [{"zone", "eye", "at", "fov", "day", "hour", "hold", "out", "cut"}]

const Plan := preload("res://thalaba_dalab/td_plan.gd")
const TdMats := preload("res://thalaba_dalab/td_mats.gd")
const TdZone := preload("res://thalaba_dalab/td_zone.gd")
const TdAudio := preload("res://thalaba_dalab/td_audio.gd")
const TdTouch := preload("res://thalaba_dalab/td_touch.gd")
const TdWords := preload("res://thalaba_dalab/td_words.gd")
const TdWares := preload("res://thalaba_dalab/td_wares.gd")
const TdSimLayer := preload("res://thalaba_dalab/td_sim_layer.gd")
const TdFolk := preload("res://thalaba_dalab/td_folk.gd")
const TdBodies := preload("res://thalaba_dalab/td_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KMods := preload("res://krator/kmods.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(835.0, 1445.0)
const DAY_OF_YEAR := 162

const BUILDERS := {
	"bench_court":        "res://thalaba_dalab/td_z_bench_court.gd",
	"healers_trade":      "res://thalaba_dalab/td_z_healers_trade.gd",
	"reformation_clinic": "res://thalaba_dalab/td_z_reformation_clinic.gd",
	"biogel_vat":         "res://thalaba_dalab/td_z_biogel_vat.gd",
	"gene_garden":        "res://thalaba_dalab/td_z_gene_garden.gd",
	"giant_hall":         "res://thalaba_dalab/td_z_giant_hall.gd",
	"seed_vault":         "res://thalaba_dalab/td_z_seed_vault.gd",
	"specimen_wing":      "res://thalaba_dalab/td_z_specimen_wing.gd",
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
var safe := Vector3(-44.0, 0.1, 0.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 1, "hour": 11.4}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _reels_spin_t := 0.0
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
	_setup_sky_and_roots(SITE_PX, 0.96, float(_opt["hour"]), 260.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://thalaba_dalab/things.json"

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

	audio = TdAudio.new()
	audio.name = "TdAudio"
	add_child(audio)

	touch = TdTouch.new()
	touch.name = "TdTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("thalaba_dalab", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_week_shortcuts()

	var start_pos := Vector3(-44.0, 0.1, 0.0)
	var start_yaw := -PI * 0.5
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Dalabite/Giant fallback (pieces/ absent)"
	print("DALAB HUB READY in %d ms (zones=%d, citizens=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, c_mode
	])


func height_at(x: float, z: float) -> float:
	if x >= 26.0 and z >= -12.0 and z <= 14.0:
		return 0.6
	if x >= -34.0 and x <= -4.0 and z >= 12.0 and z <= 38.0:
		return 0.4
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
	TdMats.add_all(mats)
	TdWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("DALAB %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = TdZone.new()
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
	# Set directional highland sunlight STRICTLY on open courtyard & gene_garden (NEVER washing out indoor warm halls!)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("bench_court"))) | (1 << (1 + ORDER.find("gene_garden"))) | (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask
		sun.light_energy = 2.65
		# Southern highland sun azimuth so the south-facing sun-basking benches drench in direct warm midday sun!
		sun.rotation_degrees = Vector3(-42.0, 26.0, 0.0)


func _build_sim() -> void:
	sim = TdSimLayer.new()
	sim.name = "TdSim"
	add_child(sim)
	sim.call("init_sim")
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and TdBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "TdCrowd"
		crowd.set("spawn_specs", TdBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 115.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = TdFolk.new()
	folk.name = "TdFolk"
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
	env.ssao_intensity = 1.35
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.glow_bloom = 0.10
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0020
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Tiwanaku Toll Trilithon & Pack-Lizards", Vector3(-44.0, 0.1, 0.0), -90.0],
		["Sun-Basking Courtyard & Token Post", Vector3(-22.0, 0.1, 2.0), 0.0],
		["Healers' Hall & Patient Discharge Ledger", Vector3(-26.0, 0.1, -16.0), 0.0],
		["Great Caravan Counting-House & Tithe Scales", Vector3(-11.0, 0.1, -21.0), 0.0],
		["Flesh-Shaper's 13.5 m Grafting Rotunda (KMods)", Vector3(-20.0, 0.5, 21.0), 180.0],
		["Ceremonial Observation Gallery (+7.5 m)", Vector3(-32.0, 7.6, 28.0), -90.0],
		["Sulfur-Fed Vat-Biogel Hall (8 Tuns)", Vector3(7.0, 0.1, -12.0), 0.0],
		["Heated Godshearth Gene-Garden & Root Bridge", Vector3(7.0, 0.1, 13.0), 180.0],
		["Dalab Giant Guardhouse & #09 Hormone Hatch", Vector3(31.0, 0.7, 2.0), -90.0],
		["Highland Seed Bank & Jar #217 (-3.6 m)", Vector3(26.0, -3.5, -24.0), -45.0],
		["Pre-Cataclysm Relic Prompt-Shrine (-3.6 m)", Vector3(41.0, -3.5, -28.0), -90.0],
		["Hidden Specimen Wing & Boot Rack #11 (-3.6 m)", Vector3(-18.0, -3.5, 23.0), 90.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -3.0})
	return out


func _register_week_shortcuts() -> void:
	if ui == null:
		return
	var jump_days := [
		["td_d1", "Jump to Manḍē 10:30 (Sulfur & Barley Intake)", "1", 1, 10.5],
		["td_d2", "Jump to Ṭyūsḍē 12:00 (Highland Sun-Basking & Clinic Day)", "2", 2, 12.0],
		["td_d3", "Jump to Vensḍē 08:15 (Giant #09 Hormone-Ration Distribution!)", "3", 3, 8.25],
		["td_d4", "Jump to Tarsḍē 14:30 (Sultan's Tithe Tally & Botanical Assay)", "4", 4, 14.5],
		["td_d5", "Jump to Firaiḍē 10:30 (Grōv-Kāmp Gorge Expedition Muster)", "5", 5, 10.5],
		["td_d6", "Jump to Sa'arḍē 17:00 (Relic Prompt Communion in White Shrine)", "6", 6, 17.0],
		["td_d0", "Jump to Sanḍē 22:15 (Skinchanger Covert Descent!)", "7", 0, 22.25],
	]
	for q: Array in jump_days:
		var d_i := int(q[3]); var hr := float(q[4]); var lbl := str(q[1])
		ui.call("register_shortcut", str(q[0]), "7-Day Dalab Schedule", lbl, str(q[2]), KEY_NONE, func() -> void:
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
	_title.modulate = Color(0.94, 0.92, 0.80, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.68, 0.88, 0.84, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.94, 0.90, 0.72, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in TdWares.CHESTS:
		var spec: Dictionary = TdWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "bench_court"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.10))
		sky.env.ambient_light_sky_contribution = 0.88 if is_out else minf(0.16, sk)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.2, 0.2, 0.2)) as Color)
		sky.env.ambient_light_energy = 0.85 if is_out else (0.18 if sk < 0.15 else 0.28)
		if sky.get("sun") is DirectionalLight3D and is_out:
			(sky.get("sun") as DirectionalLight3D).rotation_degrees = Vector3(-42.0, 26.0, 0.0)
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
	var n: Dictionary = TdWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("stone", eye_feet() + Vector3(0, 1.0, 0), 0.55)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Dalab Trade Mission stores — inspected under Thalaba's tithe warrant.",
			"sealed": false,
		})


# ==============================================================================
# BESPOKE GADGETS, LIVE KMods FLESH-SHAPER, TOKEN TRADE & 3 CROSS-ZONE LINKAGES!
# ==============================================================================

func action_stamp_tithe() -> void:
	flags["tithe_stamped"] = true
	sound("coin", Vector3(-11.0, 1.2, -27.8), 0.90)
	note("tithe_scales")


func action_sulfur_valve() -> void:
	flags["sulfur_surge"] = not bool(flags.get("sulfur_surge", false))
	sound("valve", Vector3(7.0, 1.5, -28.4), 1.0)
	if sim != null:
		sim.call("_ferment_biogel_batch", 5.0)
	var on := bool(flags["sulfur_surge"])
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Sulfur-Dosing & Thermal Flue Valve",
			"The bronze wheel groans open: Salphar sulfur slurry surges into the eight celadon tuns, fresh mineral steam hisses down the flue into the Gene-Garden rill, and emerald biogel rises visibly inside the Clinic Reagent Drum across the avenue!" if on else
			"You throttle the sulfur-slurry manifold back to steady highland simmering; the bubbling inside the stoneware tuns deepens to a slow rhythmic hum.")


func action_check_reagent_drum() -> void:
	var surge := bool(flags.get("sulfur_surge", false))
	sound("bubble", Vector3(-10.8, 1.8, 14.8), 0.75)
	if touch != null and touch.get("rd") != null:
		var extra := "\n\n[Cross-Zone Active] Thanks to the opened Vat Hall sulfur valve, emerald inferior-biogel is brimming near the copper collar!" if surge else ""
		var n := TdWords.note("reagent_sightglass")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_coldchain_press() -> void:
	flags["carboy_sealed"] = true
	sound("stone", Vector3(19.6, 1.3, -14.0), 0.85)
	note("coldchain_press")


func action_flue_damper() -> void:
	flags["garden_hot"] = not bool(flags.get("garden_hot", false))
	sound("steam", Vector3(4.8, 1.2, 15.2), 0.85)
	var hot := bool(flags["garden_hot"])
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Heated Bed Thermal Flue Damper (44 °C)" if hot else "Heated Bed Thermal Flue Damper (22 °C)",
			"Hot charcoal draught surges beneath the volcanic planting beds: the Godshearth caldera_hearth saplings flare bright ember-orange along every leaf-vein!" if hot else
			"You ease the iron damper shut; the caldera saplings settle to a quiet banked ember glow.")


func action_take_hearthseed() -> void:
	if not bool(flags.get("took_hearthseed", false)):
		flags["took_hearthseed"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "td_hearthseed_pod", 1)
	sound("coin", Vector3(19.5, 1.2, 16.5), 0.65)
	note("hearthseed_rack")


func action_hormone_bell() -> void:
	flags["hormone_bell_rung"] = true
	sound("bell", Vector3(32.15, 2.0, -3.65), 1.0)
	var gname := ""
	if sim != null:
		gname = str(sim.call("summon_giant_to_hatch"))
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Priests' Hormone-Ration Hatch (#09)",
			"The small brass bell rings crisp off the cyclopean piers. Across the hall, %s pauses, sets down his spear, and walks with heavy dignity up to the iron-barred tray as cubby #09 slides forward." % (gname if gname != "" else "a 3.8-metre Patrol Giant"))


func action_find_phial_09() -> void:
	if not bool(flags.get("found_phial_09", false)):
		flags["found_phial_09"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "td_phial_09", 1)
	sound("stone", Vector3(36.0, 0.9, -3.55), 0.80)
	note("loose_telamon_stone")


func action_god_terminal() -> void:
	flags["terminal_queried"] = true
	flags["specimen_unlocked"] = true
	_reels_spin_t = 4.5
	sound("terminal", Vector3(47.2, -1.6, -28.0), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Pre-Cataclysm God-Terminal Relay Shrine",
			"PLEASE ANSWER CAREFULLY / MAKE NO MISTAKES\n\n" +
			"The twin magnetic tape reels spin up with eerie crisp clicks; the cold teal optical iris flashes once, printing a context-degraded relay slip:\n" +
			"  [LOG] SPECIMEN 11-B TRANSFERRED TO PHENOTYPE ARCHIVE // CLEAR BUFFER ERR 0x7F\n\n" +
			"A heavy pneumatic relay thuds open in the southern stone wall of the Seed Vault — unlocking the service tunnel into the Unmentioned Specimen Wing!")


func action_match_boot_buckle() -> void:
	flags["buckle_matched"] = true
	sound("coin", Vector3(-24.5, -2.5, 25.0), 0.85)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Confiscated Travelers' Boot Rack — Slot #11 Matched",
			"You lift the valley drover's brass double-crescent buckle from your pouch and set it against the torn strap of left boot #11. Every rivet hole aligns to the millimetre.\n\n" +
			"Upstairs, the Public Patient Discharge Ledger recorded him 'Discharged Recovered — Departed North'. Down here beneath the Grafting Rotunda, his boots sit tagged in brass beside six other travelers who never reached Pher.")


func open_flesh_shaper() -> void:
	sound("graft", Vector3(-20.0, 2.0, 28.0), 0.90)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		note("vat_couch_rig")
		return
	_open_modal("Flesh-Shaper's Grafting Rotunda (KMods · 14 Bio-Grafts)", func(box: VBoxContainer) -> void:
		var mods_list: Array = sim.call("available_bio_mods")
		var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
		var hdr := Label.new()
		hdr.text = "Purse: %d qud · Next graft fee: %.0f Talents (installed: %d)" % [
			bal, KMods.fee_next(sim.get("player_progress_host")), (sim.get("installed_bio_mods") as Array).size()
		]
		box.add_child(hdr)
		for md: Dictionary in mods_list:
			var mid := str(md["id"])
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.text = "%s (+10%% %s)" % [str(md.get("n", mid)), str(md.get("stat", ""))]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var btn := Button.new()
			btn.text = "Installed" if (sim.get("installed_bio_mods") as Array).has(mid) else "Graft"
			btn.disabled = (sim.get("installed_bio_mods") as Array).has(mid)
			btn.pressed.connect(func() -> void:
				var r: Dictionary = sim.call("install_bio_mod", mid)
				if bool(r.get("ok", false)):
					sound("graft", Vector3(-20.0, 2.0, 28.0), 1.0)
					_close_modal()
					open_flesh_shaper()
			)
			row.add_child(btn)
			box.add_child(row)
	)


func open_token_trade() -> void:
	sound("coin", Vector3(-9.5, 1.3, 7.6), 0.85)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		note("token_post")
		return
	_open_modal("Dagod's Token Exchange Post (Thalaba East Bench)", func(box: VBoxContainer) -> void:
		var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
		var hdr := Label.new(); hdr.text = "Assessor Purse: %d qud" % bal; box.add_child(hdr)
		for g: Dictionary in TdWares.TOKEN_SHOP:
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.text = "%s — %d qud" % [str(g["name"]), int(g["price"])]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var btn := Button.new(); btn.text = "Buy"
			btn.pressed.connect(func() -> void:
				var paid := int((sim.get("money") as RefCounted).call("pay", "player_purse", "dalab_token_till", int(g["price"]) * 100, "Token Post buy"))
				if paid > 0 and touch != null and touch.get("inv") != null:
					(touch.get("inv") as RefCounted).call("add", str(g["id"]), 1)
					sound("coin", Vector3(-9.5, 1.3, 7.6), 0.90)
					_close_modal()
					open_token_trade()
			)
			row.add_child(btn)
			box.add_child(row)
	)


func _open_modal(title_s: String, fill_fn: Callable) -> void:
	_close_modal()
	_popup_layer = CanvasLayer.new()
	_popup_layer.layer = 35
	add_child(_popup_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(180, 90)
	panel.custom_minimum_size = Vector2(600, 400)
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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -6.0:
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
		return
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "bench_court"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 70.0))
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Dalab Trade Mission & Bio-Hub", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	# Spin God-Terminal tape reels continuously
	if zones.has("seed_vault"):
		var sv: Node3D = zones["seed_vault"]
		if sv.has_meta("terminal_rig"):
			var rig: Dictionary = sv.get_meta("terminal_rig")
			var spd := 5.5 if _reels_spin_t > 0.0 else 0.75
			_reels_spin_t = maxf(0.0, _reels_spin_t - dt)
			for r_v: Variant in (rig.get("reels", []) as Array):
				if r_v is Node3D:
					(r_v as Node3D).rotation.x += dt * spd
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
			_clock_lbl.text = "Thalaba Dalab Mission · %s · %d qud · %d Bio-Mods  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), bal, (sim.get("installed_bio_mods") as Array).size()
			]
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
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
		if folk != null:
			folk.call("draw", 2.0, cam.global_position, zones)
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
