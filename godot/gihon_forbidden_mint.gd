extends "res://xanadu/xa_scene_base.gd"
## THE GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE (`godot/gihon_forbidden_mint.tscn`)
## "The Moated Slate Citadel of the Fifth, the Qud-Press & the Heir's Chahar-Bagh"
##
## Sized 1:1 to Gihon's SE Forbidden City plateau (fc_box_uv 300 x 300 m at y_rel = +52.0 m
## above Lake Qiblai datum -780.48 m; SITE_PX = (955, 1607); tropical Af +31 C, 1.98 atm).
## 8 concentric zones, 32 rooms, 41 links across 6 vertical levels (-4.2 / -3.4 / 0.0 / +0.4 / +2.4 / +4.4 / +7.6 m).
##
## Features:
##   - Concentric Moated Slate Fortress: Crimson Pishtaq Outer Gate, Public Assay Court &
##     Magistrate's Tribunal, 5-Stage Royal Qud Mint & 8% Oil-Licence Dynamo, Deep Subterranean
##     Bullion & Lightwall Fire-Opal Vault (-4.2 m), Ceremonial Carved-Cedar Inner Screen & Domed
##     Heir's Throne Audience Hall (+2.4 m), Privy Council Dual-Desk Study & Sovereign Sky-Bridge (+7.6 m),
##     Chahar-Bagh Lotus Water-Court & Monastic Envoys' Pavilion, Golden Tears HQ & Guarded Rampart Walk!
##   - Real MakeHuman MPFB2 KratorSimCrowd (76 citizens, external_sim_driven = true) + sculpted fallback
##   - Opt-In Role Flags (KQuestFlags on core/quest/roles/gihon-forbidden-mint.json): generic stranger default!
##   - 3+ Cross-Zone Linkages (Smeltery Bellows -> Striking Press -> Bullion Vault Chute; Assay Scales +
##     Countermark Seal -> grants event.gihon_mint_seal_verified & opens Heir's Inner Screen; Vault Alarm
##     Bell -> Askari Garrison Muster; Mint Loose Gorget Tooth -> Golden Tears Missing-Tooth Gorget!).
##
## Run:
##   godot --path godot res://gihon_forbidden_mint.tscn
##   ... -- --no-gi --day=2 --hour=10.5 --role-flag=quest.gihon_heir_summons
##   ... -- --shot-batch=<abs>.json   [{"zone", "eye", "at", "fov", "day", "hour", "hold", "out", "cut"}]

const Plan := preload("res://gihon_mint/gm_plan.gd")
const GmMats := preload("res://gihon_mint/gm_mats.gd")
const GmZone := preload("res://gihon_mint/gm_zone.gd")
const GmAudio := preload("res://gihon_mint/gm_audio.gd")
const GmTouch := preload("res://gihon_mint/gm_touch.gd")
const GmWords := preload("res://gihon_mint/gm_words.gd")
const GmWares := preload("res://gihon_mint/gm_wares.gd")
const GmSimLayer := preload("res://gihon_mint/gm_sim_layer.gd")
const GmFolk := preload("res://gihon_mint/gm_folk.gd")
const GmBodies := preload("res://gihon_mint/gm_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(955.0, 1607.0)
const PRESSURE_ATM := 1.98
const DAY_OF_YEAR := 152

const BUILDERS := {
	"outer_gate_court":      "res://gihon_mint/gm_z_outer_gate_court.gd",
	"assay_court":           "res://gihon_mint/gm_z_assay_court.gd",
	"royal_mint":            "res://gihon_mint/gm_z_royal_mint.gd",
	"bullion_treasury":      "res://gihon_mint/gm_z_bullion_treasury.gd",
	"heirs_throne_hall":     "res://gihon_mint/gm_z_heirs_throne_hall.gd",
	"privy_map_gallery":     "res://gihon_mint/gm_z_privy_map_gallery.gd",
	"heirs_garden_pavilion": "res://gihon_mint/gm_z_heirs_garden_pavilion.gd",
	"rampart_tears_bastion": "res://gihon_mint/gm_z_rampart_tears_bastion.gd",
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
var safe := Vector3(0.0, 0.1, -46.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 2, "hour": 10.5}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _press_anim_t := 0.0
var _bellows_boost_t := 0.0
var _anim_t := 0.0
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
	_setup_sky_and_roots(SITE_PX, PRESSURE_ATM, float(_opt["hour"]), 280.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://gihon_mint/things.json"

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

	audio = GmAudio.new()
	audio.name = "GmAudio"
	add_child(audio)

	touch = GmTouch.new()
	touch.name = "GmTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("gihon_mint", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_week_shortcuts()

	var start_pos := Vector3(0.0, 0.1, -46.0)
	var start_yaw := PI
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Xanadui sculpted fallback (pieces/ absent)"
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	print("GIHON FORBIDDEN MINT READY in %d ms (zones=%d, rooms=%d, citizens=%d, flags=%s, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), rooms.size(),
		(sim.get("citizens") as Array).size() if sim != null else 0,
		str(qf.active_flags()) if qf != null else "[]",
		c_mode
	])


func height_at(x: float, z: float) -> float:
	if x >= 18.0 and x <= 44.0 and z >= -34.0 and z <= 36.0:
		return 2.4
	if x <= -18.0 and x >= -44.0 and z >= -34.0 and z <= 36.0:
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
	GmMats.add_all(mats)
	GmWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("GIHON MINT %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = GmZone.new()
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
	# Equatorial tropical sun on open courtyard, Chahar-Bagh garden, Ramparts, plus sealed Palace exterior dome & Sky-Bridge!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (
			(1 << (1 + ORDER.find("outer_gate_court")))
			| (1 << (1 + ORDER.find("heirs_garden_pavilion")))
			| (1 << (1 + ORDER.find("rampart_tears_bastion")))
			| (1 << (1 + ORDER.find("heirs_throne_hall")))
			| (1 << (1 + ORDER.find("privy_map_gallery")))
			| (1 << 19)
		)
		sun.light_cull_mask = open_mask
		# ALL 8 zones cast solid shadows so enclosed halls (Privy Study, Mint Overlook) NEVER leak exterior sunlight!
		sun.shadow_caster_mask = 0xFFFFF
		sun.shadow_bias = 0.015
		sun.shadow_normal_bias = 0.6
		sun.light_color = Color(1.00, 0.95, 0.86)
		sun.light_energy = 2.95
		# NW afternoon equatorial sun lights the North-facing Crimson Pishtaq, West Heir's Palace, Sky-Bridge & Garden!
		sun.rotation_degrees = Vector3(-40.0, -142.0, 0.0)


func _build_sim() -> void:
	sim = GmSimLayer.new()
	sim.name = "GmSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and GmBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "GmCrowd"
		crowd.set("spawn_specs", GmBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 125.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = GmFolk.new()
	folk.name = "GmFolk"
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
	env.ssao_intensity = 1.30
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.glow_bloom = 0.08
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0018
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["North Drawbridge & Crimson Pishtaq Gate", Vector3(0.0, 0.1, -46.0), 180.0],
		["Askari Garrison Muster Court & Sky-Bridge", Vector3(0.0, 0.1, -18.0), 180.0],
		["Public Mint Assay Court & Fifth (20%) Scale", Vector3(-30.0, 0.5, -24.0), 120.0],
		["Mint Magistrate's PL-07 Sentencing Tribunal", Vector3(-31.0, 0.5, -17.0), 90.0],
		["5-Stage Royal Qud Mint & Screw-Press Foundry", Vector3(-26.0, 0.5, 4.0), 105.0],
		["8% Oil-Licence Dynamo & Power-Shaft Bay", Vector3(-28.0, 0.5, 19.0), 90.0],
		["Subterranean Gold Bullion Vault (-4.2 m)", Vector3(-27.0, -4.1, -3.5), 90.0],
		["Lightwall Fire-Opal & Imperial Pyx Strongroom", Vector3(-32.0, -4.1, 14.0), 180.0],
		["Ceremonial Carved-Cedar Inner Screen Loggia", Vector3(20.5, 2.5, 0.0), -90.0],
		["Sultan's Heir's Sovereign Throne Audience Hall", Vector3(28.0, 2.5, 0.0), -90.0],
		["Heir's Privy Council, Relief Map & Dual Desks", Vector3(28.0, 2.5, -24.0), -90.0],
		["Sovereign Sky-Bridge & Louvered Mint Overlook (+7.6 m)", Vector3(-16.0, 7.7, -7.0), 90.0],
		["Heir's Chahar-Bagh Water-Court & Lotus Fountain", Vector3(22.0, 2.5, 19.0), -135.0],
		["White Lily & Violet Storm Envoys' Tea Pavilion", Vector3(34.5, 2.5, 25.0), -90.0],
		["Golden Tears HQ Cipher Room & Goldclaw Gorget", Vector3(-28.5, 0.5, 31.5), 90.0],
		["Guarded Treasury Rampart Walk (+7.6 m)", Vector3(0.0, 7.7, 39.0), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -3.0})
	return out


func _register_week_shortcuts() -> void:
	if ui == null:
		return
	var jump_days := [
		["gm_d1", "Jump to Manḍē 10:00 (Strongwall Gold & Opal Intake)", "1", 1, 10.0],
		["gm_d2", "Jump to Ṭyūsḍē 10:30 (Full 5-Stage Qud Coining Shift & Heir at Overlook)", "2", 2, 10.5],
		["gm_d3", "Jump to Vensḍē 12:00 (Heir's Sovereign Throne Audience & Monastic Council)", "3", 3, 12.0],
		["gm_d4", "Jump to Tarsḍē 14:30 (Trial of the Pyx & Magistrate Tribunal)", "4", 4, 14.5],
		["gm_d5", "Jump to Firaiḍē 09:00 (Armed Bullion Convoy Dispatch)", "5", 5, 9.0],
		["gm_d6", "Jump to Sa'arḍē 19:30 (Evening Chahar-Bagh Reception & Cipher Shift)", "6", 6, 19.5],
		["gm_d0", "Jump to Sanḍē 11:00 (Quiet Dual-Desk Study & Vault Tally)", "7", 0, 11.0],
	]
	for q: Array in jump_days:
		var d_i := int(q[3]); var hr := float(q[4]); var lbl := str(q[1])
		ui.call("register_shortcut", str(q[0]), "7-Day Gihon Mint Schedule", lbl, str(q[2]), KEY_NONE, func() -> void:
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
	_title.modulate = Color(0.96, 0.90, 0.72, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.46, 0.90, 0.92, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.90, 0.70, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in GmWares.CHESTS:
		var spec: Dictionary = GmWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "outer_gate_court"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.12))
		sky.env.ambient_light_sky_contribution = 0.86 if is_out else minf(0.16, sk)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.24, 0.22, 0.18)) as Color)
		sky.env.ambient_light_energy = 0.82 if is_out else (0.16 if sk < 0.12 else 0.28)
		if sky.get("sun") is DirectionalLight3D and is_out:
			(sky.get("sun") as DirectionalLight3D).rotation_degrees = Vector3(-48.0, 28.0, 0.0)
	if not _seen.has(zid) and _batch_jobs.is_empty():
		_seen[zid] = true
		if _title != null:
			_title.text = str(spec.get("title", zid))
			_subt.text = str(spec.get("sub", ""))
			_title_t = 3.2


func _enforce_lighting(is_cut: bool) -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	if sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		sun.rotation_degrees = Vector3(-40.0, -142.0, 0.0)
		sun.light_color = Color(1.00, 0.95, 0.86)
		sun.light_energy = 2.95 if not is_cut else 2.25
	if is_cut:
		env.fog_enabled = false
		env.volumetric_fog_enabled = false
		env.glow_enabled = false
		env.ambient_light_sky_contribution = 0.72
		env.ambient_light_color = Color(0.62, 0.58, 0.52)
		env.ambient_light_energy = 0.72
		env.tonemap_exposure = float(_cut.get("bright", 1.15))
		return
	env.fog_enabled = true
	var spec: Dictionary = Plan.ZONES.get(active, {})
	var is_out := bool(spec.get("outside", false))
	var sk := float(spec.get("sky", 0.12))
	env.ambient_light_sky_contribution = 0.88 if is_out else minf(0.18, sk)
	env.ambient_light_color = (spec.get("fog", Color(0.24, 0.22, 0.18)) as Color)
	env.ambient_light_energy = 0.86 if is_out else (0.20 if sk < 0.12 else 0.30)
	env.tonemap_exposure = 1.06 if is_out else 1.08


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
	var n: Dictionary = GmWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("vault", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Gihon Forbidden City stores — inspected under public assay tally.",
			"sealed": false,
		})


# ==============================================================================
# BESPOKE GADGETS, 3+ CROSS-ZONE LINKAGES & OPT-IN ROLE-FLAG INTERACTIONS!
# ==============================================================================

func action_barbican_winch() -> void:
	flags["barbican_checked"] = true
	sound("chains", Vector3(-5.4, 1.5, -33.2), 0.90)
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var extra := ""
	if qf != null and qf.can_trigger("gihon.askari_garrison_dispatch"):
		extra = "\n\n[Strongbow Dispatch Recognized] The Askari Captain salutes your unbroken wax seal and logs your frontier timing directly into the Commandant's road ledger!"
	if touch != null and touch.get("rd") != null:
		var n := GmWords.note("north_barbican_winch")
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Cross-Zone Link #2 Step 1: Weigh & Balance 4.00 g Reference Weight on Sultan's Fifth Assay Scale!
func action_fifth_scale() -> void:
	flags["assay_balanced"] = true
	sound("scale", Vector3(-34.0, 1.8, -27.0), 1.0)
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var audit_ok := qf != null and qf.can_trigger("gihon.mint_bullion_audit")
	if touch != null and touch.get("rd") != null:
		var msg := "You place your calibrated 4.00 g brass weight onto the agate knife-edge pan. The beam settles dead level against a fresh Gihon qud, chiming the bronze Pyx bell clearly across the Mint and Palace!"
		if audit_ok:
			msg += "\n\n[Mint Auditor Warrant Active] The Master Assayer opens the subterranean vault ledger and invites you to strike and countermark a Trial-of-the-Pyx planchet."
		else:
			msg += "\n\nStrike a test planchet at the Screw-Press in the Foundry and stamp it at the Vault Countermark Anvil to earn an official Assayer's Countermark Seal."
		(touch.get("rd") as Node).call("observe", "Sultan's Fifth (20%) Assay Balance — 4.00 g Verified", msg)


func action_rolling_mill() -> void:
	flags["strip_rolled"] = true
	sound("dynamo", Vector3(-38.0, 1.5, -9.5), 0.80)
	note("rolling_mill")


## Cross-Zone Link #4 Step 1: Blank Cutter discovers loose Goldclaw bronze gorget tooth & 3.7g clipped blank!
func action_blank_cutter() -> void:
	if not bool(flags.get("found_gorget_tooth", false)):
		flags["found_gorget_tooth"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "gm_gorget_tooth", 1)
			(touch.get("inv") as RefCounted).call("add", "gm_clipped_blank", 1)
	sound("coin", Vector3(-38.0, 1.5, -2.5), 0.85)
	note("blank_cutter")


## Cross-Zone Link #1 Step 1: Smeltery Bellows superheat Annealing Furnace -> heats planchets for Screw-Press!
func action_annealing_bellows() -> void:
	flags["furnace_stoked"] = true
	_bellows_boost_t = 5.0
	sound("bellows", Vector3(-40.0, 1.5, 5.5), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Clean-Smelt Crucible & Annealing Furnace Stoked",
			"You heave the leather bellows: hard charcoal flares molten white-amber, softening a tray of pure alluvial gold planchets to cherry glow (zero quicksilver!). Fresh annealed planchets are ready for the Sovereign Qud Screw-Press!")


## Cross-Zone Link #1 Step 2: Sovereign Qud Screw-Press strikes 4 g gold quds -> KMoney ledger -> drops down Vault Chute!
func action_strike_qud() -> void:
	flags["qud_struck"] = true
	_press_anim_t = 2.6
	sound("press", Vector3(-30.5, 1.8, 0.0), 1.0)
	var batch := {"ok": false, "quds": 0, "fifth": 0, "vault_drops": 0}
	if sim != null:
		batch = sim.call("mint_qud_batch", 0.20, true)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "gm_struck_qud", 1)
	var stoked := bool(flags.get("furnace_stoked", false))
	if touch != null and touch.get("rd") != null:
		var body := "THUNK-CLINK! The lead-weighted bronze fly-bars whip down the triple-start screw, stamping %d gleaming 4.00 g sovereign gold quds (%d severed for the Sultan's Fifth) and sending the sealed sack rattling down the armored floor chute straight into the Bullion Vault below (total chute drops: %d)!" % [
			int(batch.get("quds", 50)), int(batch.get("fifth", 10)), int(batch.get("vault_drops", 1))
		]
		if stoked:
			body += "\n\n[Cross-Zone Link Active] Annealed hot from the stoked furnace bellows, every rim milled razor-sharp to 4.00 g exact!"
		(touch.get("rd") as Node).call("observe", "Sovereign Gold Qud Screw-Press Struck!", body)


func action_oil_dynamo() -> void:
	flags["dynamo_boost"] = not bool(flags.get("dynamo_boost", false))
	sound("dynamo", Vector3(-34.0, 1.5, 19.5), 0.95)
	note("oil_dynamo")


func action_audit_bullion_chute() -> void:
	var drops := int((sim.get("stocks") as Dictionary).get("vault_chute_drops", 0)) if sim != null else 0
	var struck := int((sim.get("stocks") as Dictionary).get("struck_qud_coins", 0)) if sim != null else 0
	sound("coin", Vector3(-30.5, -3.2, 0.0), 0.85)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Subterranean Bullion Hopper & Gold Cages",
			"Freshly dropped coin sacks from the Mint Screw-Press overhead sit warm inside the iron hopper (%d chute drops logged; %d sovereign 4 g gold quds tallied in the Imperial Treasury)." % [drops, struck])


## Cross-Zone Link #2 Step 2: Countermark Anvil verifies & stamps test planchet -> grants `event.gihon_mint_seal_verified`!
func action_countermark_seal() -> void:
	sound("press", Vector3(-28.0, -3.0, 5.2), 0.95)
	var ready := bool(flags.get("assay_balanced", false)) or bool(flags.get("qud_struck", false))
	if ready:
		flags["seal_verified"] = true
		var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
		if qf != null:
			qf.grant_event("event.gihon_mint_seal_verified")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Assayer's Countermark Verified!",
				"One crisp blow stamps Gihon's Solar-Fifth countermark onto your verified 4.00 g test planchet. Upstairs in the Heir's Palace, the Chamberlain will now recognize your verified Mint Seal and slide open the Ceremonial Carved-Cedar Inner Screen!")
	else:
		note("countermark_anvil")


## Cross-Zone Link #3: Subterranean Vault Alarm Bell -> Dispatches live Askari & Musketeers!
func action_vault_alarm() -> void:
	flags["vault_alarm_rung"] = true
	sound("alarm", Vector3(-25.5, -2.6, -3.0), 1.0)
	var n := 0
	if sim != null:
		n = int(sim.call("trigger_vault_alarm"))
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Subterranean Vault Alarm Bell Rung!",
			"Heavy bronze strokes echo straight up the slate chase into the Muster Court! %d citadel askari and hired northern musketeers break formation and double-time toward the Vault Stairwell!" % n)


## Opt-In Role-Flag Interaction at Heir's Ceremonial Inner Screen (`gihon.heir_private_audience`)!
func action_heir_inner_screen() -> void:
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var allowed := qf != null and qf.can_trigger("gihon.heir_private_audience")
	var fugitive := qf != null and qf.has_flag("event.gihon_mint_fugitive")
	sound("cipher", Vector3(23.4, 3.6, 0.0), 0.75)
	if touch != null and touch.get("rd") != null:
		if fugitive:
			(touch.get("rd") as Node).call("observe", "Heir's Chamberlain — Precinct Seal Revoked", GmWords.talk("fugitive_warning"))
		elif allowed:
			flags["heir_screen_opened"] = true
			(touch.get("rd") as Node).call("observe", "Heir's Chamberlain — Audience Granted", GmWords.talk("chamberlain_audience_grant"))
		else:
			(touch.get("rd") as Node).call("observe", "Heir's Chamberlain — Ceremonial Dismissal", GmWords.talk("chamberlain_generic_traveler"))


func action_heir_audience() -> void:
	var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
	var allowed := qf != null and qf.can_trigger("gihon.heir_private_audience")
	if touch != null and touch.get("rd") != null:
		var n := GmWords.note("heir_throne_diwan")
		var extra := ("\n\n[Audience Active] The Sultan's Heir nods from the crimson silk diwan: \"" + GmWords.talk("heir") + "\"") if allowed else "\n\n(Ordinary visitors admire the domed diwan from the ceremonial approach; present noble status, a royal summons, or a verified Mint countermark to the Chamberlain for private audience.)"
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_chahar_sluice() -> void:
	flags["sluice_opened"] = not bool(flags.get("sluice_opened", false))
	sound("fountain", Vector3(26.0, 3.0, 25.0), 0.95)
	note("chahar_bagh_fountain")


## Cross-Zone Link #4 Step 2: Match loose Goldclaw bronze gorget tooth from Mint onto Golden Tears tray!
func action_match_gorget() -> void:
	sound("cipher", Vector3(-35.0, 1.5, 33.2), 0.90)
	if bool(flags.get("found_gorget_tooth", false)):
		flags["gorget_matched"] = true
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Goldclaw Gorget Tooth Matched — Mint Insider Unmasked!",
				"You set the serrated bronze tooth recovered from the Mint's Blank-Cutter waste tray into the missing notch of the captured Goldclaw gorget. The jagged fracture aligns to the hairline — proving the Recurrent Interdictor has a paid confederate right inside Gihon's foundry!")
	else:
		note("tears_cipher_tray")


## Public Coin-Exchange Counter (open to ALL travelers, including generic strangers!)
func open_coin_exchange() -> void:
	sound("coin", Vector3(-21.0, 1.4, -30.5), 0.85)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		note("coin_exchange_counter")
		return
	_open_modal("Gihon Public Coin-Exchange Cloister (4.00 g Gold Qud)", func(box: VBoxContainer) -> void:
		var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
		var hdr := Label.new(); hdr.text = "Traveler's Purse: %d qud" % bal; box.add_child(hdr)
		for g: Dictionary in GmWares.EXCHANGE_SHOP:
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.text = "%s — %d qud" % [str(g["name"]), int(g["price"])]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			var btn := Button.new(); btn.text = "Exchange"
			btn.pressed.connect(func() -> void:
				var paid := int((sim.get("money") as RefCounted).call("pay", "player_purse", "gihon_mint_operating", int(g["price"]) * 100, "Public Coin Exchange"))
				if paid > 0 and touch != null and touch.get("inv") != null:
					(touch.get("inv") as RefCounted).call("add", str(g["id"]), 1)
					sound("coin", Vector3(-21.0, 1.4, -30.5), 0.90)
					_close_modal()
					open_coin_exchange()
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
	panel.custom_minimum_size = Vector2(600, 380)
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
				sky.env.tonemap_exposure = 1.04
		return
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "outer_gate_court"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 95.0))
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.ambient_light_sky_contribution = 0.65
		sky.env.ambient_light_color = Color(0.55, 0.52, 0.46)
		sky.env.ambient_light_energy = 0.68
		sky.env.tonemap_exposure = float(_cut["bright"])


func _step_machinery(dt: float) -> void:
	_anim_t += dt
	# Live animated 5-stage Mint machinery (Rolling Mill, Bellows, Screw-Press & 8% Oil Dynamo!)
	if zones.has("royal_mint"):
		var rm: Node3D = zones["royal_mint"]
		if rm.has_meta("mint_rigs"):
			var mr: Dictionary = rm.get_meta("mint_rigs")
			var dyn_spd := 4.5 if bool(flags.get("dynamo_boost", false)) else 2.4
			if mr.get("wheel") is Node3D: (mr["wheel"] as Node3D).rotation.x += dt * dyn_spd
			if mr.get("roll") is Node3D:  (mr["roll"] as Node3D).rotation.x  -= dt * dyn_spd * 1.4
			if mr.get("dynamo_fly") is Node3D: (mr["dynamo_fly"] as Node3D).rotation.x += dt * dyn_spd * 1.8
			if mr.get("bellows") is Node3D:
				var bf := 5.5 if _bellows_boost_t > 0.0 else 1.8
				_bellows_boost_t = maxf(0.0, _bellows_boost_t - dt)
				(mr["bellows"] as Node3D).rotation.z = sin(_anim_t * bf) * 0.14
			if mr.get("fly") is Node3D:
				var fly: Node3D = mr["fly"]
				var by := float(mr.get("fly_base_y", 4.25))
				if _press_anim_t > 0.0:
					_press_anim_t = maxf(0.0, _press_anim_t - dt)
					fly.rotation.y += dt * 7.5
					fly.position.y = by - sin(minf(1.0, (2.6 - _press_anim_t) * 1.2) * PI) * 0.36
				else:
					fly.rotation.y = sin(_anim_t * 1.1) * 0.55
					fly.position.y = by - absf(sin(_anim_t * 1.1)) * 0.10
	# Gentle Fifth Assay Balance oscillation
	if zones.has("assay_court"):
		var ac: Node3D = zones["assay_court"]
		if ac.has_meta("scale_rig"):
			var sr: Dictionary = ac.get_meta("scale_rig")
			if sr.get("beam") is Node3D:
				var amp := 0.015 if bool(flags.get("assay_balanced", false)) else 0.08
				(sr["beam"] as Node3D).rotation.z = sin(_anim_t * 1.6) * amp
	# Ceremonial Carved-Cedar Inner Screen sliding leaves (wider when gihon.heir_private_audience is active!)
	if zones.has("heirs_throne_hall"):
		var th: Node3D = zones["heirs_throne_hall"]
		if th.has_meta("screen_rig"):
			var sc: Dictionary = th.get_meta("screen_rig")
			var qf: KQuestFlags = sim.get("quest_flags") if sim != null else null
			var wide := (qf != null and qf.can_trigger("gihon.heir_private_audience")) or bool(flags.get("heir_screen_opened", false))
			var want_off := 1.72 if wide else 1.28
			var zc := float(sc.get("z_center", 0.0))
			if sc.get("leaf_n") is Node3D:
				(sc["leaf_n"] as Node3D).position.z = lerpf((sc["leaf_n"] as Node3D).position.z, zc - want_off, minf(1.0, dt * 4.0))
			if sc.get("leaf_s") is Node3D:
				(sc["leaf_s"] as Node3D).position.z = lerpf((sc["leaf_s"] as Node3D).position.z, zc + want_off, minf(1.0, dt * 4.0))


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Gihon Forbidden City, Imperial Mint & Heir's Palace", extra_hud)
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
	_step_machinery(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
			var quds := int((sim.get("stocks") as Dictionary).get("struck_qud_coins", 0))
			_clock_lbl.text = "Gihon Forbidden Mint · %s · %d qud · %d Struck  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), bal, quds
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
		if folk != null:
			folk.call("draw", 2.0, cam.global_position, zones)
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
