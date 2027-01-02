extends "res://xanadu/xa_scene_base.gd"
## SUMMIT OF MT. ABORA PILGRIMAGE SHRINE —
## "THE DAMSEL'S DULCIMER SANCTUARY, THE EIGHT-SPOKED CALDERA KORA & THE MIRROR OF THE DOME IN AIR"
## Scene: godot/mt_abora_shrine.tscn (site_px = (840.25, 1498.4), +2,480 m ASL 1:1, 1.174 atm dense air!)
##
## Features:
##   - 8 Zones · 31 Rooms · 45 Links across vertical levels -8.4 m to +5.6 m
##   - Live KratorSky Station Ephemeris (2.4689 h orbital period): Dormant / Sunlit Cyan Pass / Shadow Amber Pass
##     driving +5.6 m Brass Armillary, 4 Glazier Moonglass Prism Pylons, Z5 Cantilevered Dulcimer Rotunda
##     volumetric refraction beam, Z3 Broken-Wheel Sundial, Z4 16 Brass Prayer Drums, and Z8 Crater Mirror!
##   - All 19 Physical-Verb Gadgets & 3 Cross-Zone Mechanical Linkages
##   - 54 Embodied MPFB2 Citizens (KratorSimCrowd verified xanadu + 0.94x symmetric glaziers + ab_folk.gd fallback)
##   - Strict Opt-In Role-Flag Contract (KQuestFlags site "mt-abora-summit-shrine"):
##     defaults strictly to generic pilgrim mode (flags = {}); clockwise 8-spoke Kora grants event.abora_rim_witness!

const Plan := preload("res://mt_abora/ab_plan.gd")
const AbMats := preload("res://mt_abora/ab_mats.gd")
const AbZone := preload("res://mt_abora/ab_zone.gd")
const AbAudio := preload("res://mt_abora/ab_audio.gd")
const AbTouch := preload("res://mt_abora/ab_touch.gd")
const AbWords := preload("res://mt_abora/ab_words.gd")
const AbWares := preload("res://mt_abora/ab_wares.gd")
const AbSimLayer := preload("res://mt_abora/ab_sim_layer.gd")
const AbFolk := preload("res://mt_abora/ab_folk.gd")
const AbBodies := preload("res://mt_abora/ab_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(840.25, 1498.4)
const DAY_SUNLIT_PASS := 50.0
const HOUR_SUNLIT_PASS := 11.60   # Real sky_model sunlit transit: alt=66.2 deg, sun=47.9 deg, lit=1.00!
const HOUR_DORMANT_DAY := 12.90   # Real sky_model quiescent alpine midday: alt=-85.4 deg, sun=47.0 deg!
const HOUR_DUSK_VIGIL  := 20.60   # Real sky_model crisp sapphire twilight: sun=-2.8 deg!
const DAY_SHADOW_PASS  := 270.0
const HOUR_SHADOW_PASS := 22.50   # Real sky_model umbra shadow pass: alt=66.8 deg, sun=-50.4 deg, lit=0.00!

const BUILDERS := {
	"ab_meridian_gate":    "res://mt_abora/ab_z_meridian_gate.gd",
	"ab_refuge":           "res://mt_abora/ab_z_refuge.gd",
	"ab_kora_court":       "res://mt_abora/ab_z_kora_court.gd",
	"ab_wheel_tunnel":     "res://mt_abora/ab_z_wheel_tunnel.gd",
	"ab_dulcimer_rotunda": "res://mt_abora/ab_z_dulcimer_rotunda.gd",
	"ab_armillary_spire":  "res://mt_abora/ab_z_armillary_spire.gd",
	"ab_cloister":         "res://mt_abora/ab_z_cloister.gd",
	"ab_mirror_terrace":   "res://mt_abora/ab_z_mirror_terrace.gd",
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
var safe := Vector3(0.0, -3.1, 49.5)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 3, "hour": HOUR_SUNLIT_PASS, "station_pass": ""}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _wheel_burst_t := 0.0
var _dulcimer_ring_t := 0.0
var _hoist_phase := 0.0
var _lotus_released := false
var _alidade_idx := 0
var _pass_k := 0.0
var _is_shadow := false
var _st_alt_deg := 0.0
var _st_az_deg := 0.0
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
		elif a.begins_with("--station-pass="):
			_opt["station_pass"] = a.get_slice("=", 1).to_lower()

	process_priority = 10
	get_viewport().positional_shadow_atlas_16_bits = false
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	# Canon summit pressure: 1.174 atm dense air!
	_setup_sky_and_roots(SITE_PX, 1.174, float(_opt["hour"]), 380.0)
	if sky != null:
		sky.day = DAY_SUNLIT_PASS
		if str(_opt["station_pass"]) != "":
			_apply_station_pass_preset(str(_opt["station_pass"]))
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://mt_abora/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	_update_station_ignition(0.05, true)

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = AbAudio.new()
	audio.name = "AbAudio"
	add_child(audio)

	touch = AbTouch.new()
	touch.name = "AbTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("mt_abora", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, -3.1, 49.5)
	var start_yaw := 0.0
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Mt. Abora sculpted fallback (pieces/ absent)"
	print("MT. ABORA SUMMIT SHRINE READY in %d ms (zones=%d, citizens=%d, station_alt=%.1fdeg, pass_k=%.2f, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0,
		_st_alt_deg, _pass_k, c_mode
	])


func height_at(x: float, z: float) -> float:
	if z >= 40.0:
		return -3.2
	if z <= -56.0:
		return -8.4
	if x <= -38.0 and z >= -2.0 and z <= 16.0:
		return -2.4
	if x <= -24.0 and z >= -12.0 and z <= 16.0:
		return -0.8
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
	AbMats.add_all(mats)
	AbWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("MT. ABORA %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = AbZone.new()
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
	# Directional alpine sunlight strictly on open-sky zones (never washing out Refuge, Tunnel, or Cloister!)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("ab_meridian_gate"))) \
			| (1 << (1 + ORDER.find("ab_kora_court"))) \
			| (1 << (1 + ORDER.find("ab_dulcimer_rotunda"))) \
			| (1 << (1 + ORDER.find("ab_armillary_spire"))) \
			| (1 << (1 + ORDER.find("ab_mirror_terrace"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _build_sim() -> void:
	sim = AbSimLayer.new()
	sim.name = "AbSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and AbBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "AbCrowd"
		crowd.set("spawn_specs", AbBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 130.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 20.0)
		add_child(crowd)
		_mpfb_active = true
	folk = AbFolk.new()
	folk.name = "AbFolk"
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
	env.ssao_intensity = 1.28
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.14
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0012
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["South Switchback Landing & Meridian Arch (-3.2 m)", Vector3(0.0, -3.1, 49.5), 0.0],
		["SE Pack-Mule Supply Hoist Davit Deck", Vector3(17.5, 0.1, 29.0), 0.0],
		["Pilgrims' Butter-Tea & Warm-Milk Refuge (-0.8 m)", Vector3(-31.0, -0.7, 12.0), 180.0],
		["Volcanic Geothermal Warm-Vent Cistern (-2.4 m)", Vector3(-42.0, -2.3, 10.0), 180.0],
		["Eight-Spoked Pan-Prismarchy Kora Court & Sundial", Vector3(0.0, 0.1, 13.5), 0.0],
		["Rock-Cut 16-Drum Brass Prayer-Wheel Tunnel (-2.4 m)", Vector3(-5.5, -2.3, -24.0), -90.0],
		["Cantilevered Parabolic Dulcimer Rotunda & Crater Drop", Vector3(0.0, 0.1, -39.5), 0.0],
		["Station-Watch Brass Armillary Spire (+5.6 m)", Vector3(0.0, 5.7, -17.5), 0.0],
		["Azure-Dream Steward's Parlor & Cantors' Workshop", Vector3(31.0, 0.1, 15.0), -90.0],
		["Crater-Edge Mirror Terrace & Blue-Lotus Vigil Pier (-8.4 m)", Vector3(0.0, -8.3, -62.0), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	var passes := [
		["ab_p_sun", "Jump to Sunlit Cyan Station Pass (Alt 66.2°)", "1", "overhead"],
		["ab_p_shd", "Jump to Umbra Shadow Amber Pass (Alt 66.8°)", "2", "shadow"],
		["ab_p_drk", "Jump to Crisp Alpine Daylight (Dormant)", "3", "dark"],
		["ab_p_dsk", "Jump to Dusk Blue-Lotus Crater Vigil", "4", "dusk"],
	]
	for p: Array in passes:
		var mode_s := str(p[3]); var lbl := str(p[1])
		ui.call("register_shortcut", str(p[0]), "Station Orbital Ephemeris", lbl, str(p[2]), KEY_NONE, func() -> void:
			_apply_station_pass_preset(mode_s)
			_update_station_ignition(0.05, true)
			toast("Mount Abora Ephemeris", lbl, 4.5), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new()
	_title.position = Vector2(28, 76)
	_title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.92, 0.82, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.68, 0.92, 0.98, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.78, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in AbWares.CHESTS:
		var spec: Dictionary = AbWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "ab_meridian_gate"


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
		var sk := float(spec.get("sky", 0.12))
		var rid := _room_at(cam.global_position if cam != null else safe)
		if rid == "stave_wind_shelter":
			is_out = false; sk = 0.24
		var hr_now: float = float(sky.get("hour"))
		var is_dark_sky: bool = _is_shadow or (hr_now >= 19.8 or hr_now <= 5.2)
		var night_k := 1.0 if is_dark_sky else 0.0
		var cyan_pass_out := (_pass_k > 0.25 and not _is_shadow and is_out and not is_dark_sky)
		sky.env.ambient_light_sky_contribution = lerpf(0.86 if is_out else minf(0.14, sk * 0.72), 0.16, night_k)
		var base_amb := (spec.get("fog", Color(0.18, 0.18, 0.24)) as Color).lerp(Color(0.10, 0.12, 0.18), 0.42 + night_k * 0.42)
		if cyan_pass_out:
			base_amb = base_amb.lerp(Color(0.18, 0.72, 0.84), 0.48 * _pass_k)
		sky.env.ambient_light_color = base_amb
		sky.env.ambient_light_energy = lerpf(0.98 if cyan_pass_out else (0.86 if is_out else (0.14 if sk < 0.15 else 0.22)), 0.26, night_k)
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
	var n: Dictionary = AbWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.60)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Mount Abora Summit Sanctuary stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE STATION ORBITAL EPHEMERIS (2.4689 h) -> ARMILLARY, ROTUNDA, TUNNEL & MIRROR!
# ==============================================================================

func _apply_station_pass_preset(preset: String) -> void:
	if sky == null:
		return
	match preset:
		"overhead", "sunlit", "cyan":
			sky.day = DAY_SUNLIT_PASS
			sky.hour = HOUR_SUNLIT_PASS
		"shadow", "umbra", "amber":
			sky.day = DAY_SHADOW_PASS
			sky.hour = HOUR_SHADOW_PASS
		"dusk", "vigil":
			sky.day = DAY_SUNLIT_PASS
			sky.hour = HOUR_DUSK_VIGIL
		"dark", "dormant", "quiescent":
			sky.day = DAY_SUNLIT_PASS
			sky.hour = HOUR_DORMANT_DAY
	sky.call("_update")


func _update_station_ignition(dt: float, force_sim_sync := false) -> void:
	if sky == null:
		return
	var st_all: Variant = sky.get("state")
	if not (st_all is Dictionary) or not (st_all as Dictionary).has("station"):
		return
	var st: Dictionary = (st_all as Dictionary)["station"]
	var sdir: Vector3 = st.get("dir", Vector3(0, -1, 0))
	var lit := float(st.get("lit", 0.0))
	var up := int(st.get("up", 0))
	_st_alt_deg = rad_to_deg(asin(clampf(sdir.y, -1.0, 1.0)))
	_st_az_deg = fposmod(rad_to_deg(atan2(sdir.x, -sdir.z)), 360.0)
	_pass_k = smoothstep(14.0, 52.0, _st_alt_deg) if up == 1 else 0.0
	_is_shadow = (up == 1 and lit < 0.25 and _pass_k > 0.15)
	var hr_cur: float = float(sky.get("hour"))
	var is_dusk: bool = (hr_cur >= 19.6 or hr_cur <= 5.5)
	var sun_y := 0.5
	var sd_v: Variant = (st_all as Dictionary).get("sunDir", null)
	if sd_v is Vector3:
		sun_y = (sd_v as Vector3).y
	# Sky-coupled water daylight / dusk factors: strictly 0.0 at midnight/Shadow Pass!
	var day_k := smoothstep(-0.04, 0.18, sun_y)
	var dusk_k := clampf(1.0 - absf(sun_y + 0.04) / 0.14, 0.0, 1.0)
	if _is_shadow and sun_y < -0.20:
		day_k = 0.0
		dusk_k = 0.0

	var glow_v := Vector3(1.00, 0.62, 0.16) if _is_shadow else Vector3(0.20, 0.90, 0.96)
	var glow_c := Color(glow_v.x, glow_v.y, glow_v.z)

	# 1. Zone VI: +5.6 m Station-Watch Brass Armillary & 4 Latticed Glazier Moonglass Prism Pylons
	if zones.has("ab_armillary_spire"):
		var az_z: Node3D = zones["ab_armillary_spire"]
		if az_z.has_meta("armillary_rig"):
			var arig: Dictionary = az_z.get_meta("armillary_rig")
			(arig["az"] as Node3D).rotation.y = atan2(sdir.x, sdir.z)
			(arig["el"] as Node3D).rotation.x = -deg_to_rad(clampf(_st_alt_deg, -15.0, 85.0))
			var vmat: StandardMaterial3D = arig["vane_mat"]
			vmat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, lerpf(0.60, 0.86, _pass_k))
			vmat.emission = glow_c
			vmat.emission_energy_multiplier = lerpf(0.20, 1.48, _pass_k)
			var pl: OmniLight3D = arig["pass_light"]
			pl.light_color = glow_c
			pl.light_energy = lerpf(0.35, 4.80 if _is_shadow else 3.80, _pass_k)

	# 2. Zone V: Cantilevered Dulcimer Rotunda Open Glazier Roof Oculus, Capless Beam & Grand Dulcimer Strings
	_dulcimer_ring_t = maxf(0.0, _dulcimer_ring_t - dt)
	if zones.has("ab_dulcimer_rotunda"):
		var rz: Node3D = zones["ab_dulcimer_rotunda"]
		if rz.has_meta("rotunda_rig"):
			var rrig: Dictionary = rz.get_meta("rotunda_rig")
			var bmat: ShaderMaterial = rrig["beam_mat"]
			bmat.set_shader_parameter("u_color", glow_v)
			bmat.set_shader_parameter("u_strength", lerpf(0.0, 1.28 if _is_shadow else 1.15, _pass_k))
			(rrig["beam"] as MeshInstance3D).visible = (_pass_k > 0.14)
			if rrig.has("oculus_mat"):
				var omat: StandardMaterial3D = rrig["oculus_mat"]
				omat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, lerpf(0.50, 0.88, _pass_k))
				omat.emission = glow_c
				omat.emission_energy_multiplier = lerpf(0.25, 1.85, _pass_k)
			var pl_arr: Array = rrig["pass_lights"]
			for li in pl_arr.size():
				var l: OmniLight3D = pl_arr[li]
				l.light_color = glow_c
				l.light_energy = lerpf(0.45, 5.00 if _is_shadow else 4.20, _pass_k) if li == 0 else lerpf(0.40, 3.00, _pass_k)
			var drig: Dictionary = rrig["dulcimer"]
			var smat: StandardMaterial3D = drig["string_mat"]
			smat.emission = glow_c if _pass_k > 0.15 else Color(1.0, 0.80, 0.32)
			smat.emission_energy_multiplier = lerpf(0.14, 1.85, _pass_k) + (1.40 if _dulcimer_ring_t > 0.0 else 0.0)

	# 3. Zone III: Broken-Wheel Sundial, Glowing Radial Spokes, Volumetric Prism Relay Shafts & 8 Chorten Wheels
	if zones.has("ab_kora_court"):
		var kz: Node3D = zones["ab_kora_court"]
		if kz.has_meta("sundial_rig"):
			var srig: Dictionary = kz.get_meta("sundial_rig")
			var gmat: StandardMaterial3D = srig["gnom_mat"]
			gmat.emission = glow_c
			gmat.emission_energy_multiplier = lerpf(0.08, 2.05, _pass_k)
			if srig.has("spoke_mat"):
				var spm: StandardMaterial3D = srig["spoke_mat"]
				spm.emission = glow_c
				spm.emission_energy_multiplier = lerpf(0.0, 2.20, _pass_k)
			var show_kbeams := (_pass_k > 0.25 and not _is_shadow and not is_dusk and _cut.is_empty())
			if srig.has("kb_mat"):
				var kbm: ShaderMaterial = srig["kb_mat"]
				kbm.set_shader_parameter("u_color", glow_v)
				kbm.set_shader_parameter("u_strength", 1.55 * _pass_k)
			if srig.has("kora_beams"):
				for kb_v: Variant in (srig["kora_beams"] as Array):
					if kb_v is MeshInstance3D:
						var kmi := kb_v as MeshInstance3D
						kmi.visible = show_kbeams
						if kmi.material_override is ShaderMaterial:
							(kmi.material_override as ShaderMaterial).set_shader_parameter("u_color", glow_v)
							(kmi.material_override as ShaderMaterial).set_shader_parameter("u_strength", 1.45 * _pass_k)
		if kz.has_meta("chorten_wheels"):
			var cw_spd := 0.55 + 1.45 * _pass_k
			for w_v: Variant in (kz.get_meta("chorten_wheels") as Array):
				if w_v is Node3D:
					(w_v as Node3D).rotation.y += dt * cw_spd
		if kz.has_meta("kora_lamps"):
			for kl_v: Variant in (kz.get_meta("kora_lamps") as Array):
				if kl_v is OmniLight3D:
					var kl := kl_v as OmniLight3D
					if _pass_k > 0.25 and not _is_shadow and not is_dusk:
						kl.light_color = Color(0.18, 0.94, 1.00)
						kl.light_energy = 5.4
						kl.omni_range = 26.0
					else:
						kl.light_color = Color(1.00, 0.72, 0.36)
						kl.light_energy = 3.6 if is_dusk else 1.4
						kl.omni_range = 20.0

	# 4. Zone IV: 16 Brass Prayer Drums + Great Prayer Wheel
	_wheel_burst_t = maxf(0.0, _wheel_burst_t - dt)
	if zones.has("ab_wheel_tunnel"):
		var tz: Node3D = zones["ab_wheel_tunnel"]
		if tz.has_meta("prayer_wheels"):
			var w_spd := (0.60 + 1.50 * _pass_k) + (4.2 if (_wheel_burst_t > 0.0 or _dulcimer_ring_t > 0.0) else 0.0)
			for w_v: Variant in (tz.get_meta("prayer_wheels") as Array):
				if w_v is Node3D:
					(w_v as Node3D).rotation.y += dt * w_spd

	# 5. Zone VIII & Far Crater Lake: Sky-Coupled Reflective Mirror Shader + Illuminated Cantilever Undercroft!
	var lake_mats: Array[ShaderMaterial] = []
	if zones.has("ab_mirror_terrace"):
		var mz: Node3D = zones["ab_mirror_terrace"]
		if mz.has_meta("mirror_rig"):
			var mrig: Dictionary = mz.get_meta("mirror_rig")
			if mrig.get("water_mat") is ShaderMaterial:
				lake_mats.append(mrig["water_mat"] as ShaderMaterial)
			var u_l: OmniLight3D = mrig["undercroft_light"]
			var l_l: OmniLight3D = mrig["lib_light"]
			var p_l: OmniLight3D = mrig["pier_light"]
			u_l.light_color = Color(1.00, 0.72, 0.36).lerp(glow_c, 0.22 * _pass_k)
			u_l.light_energy = lerpf(4.6, 5.4, _pass_k)
			l_l.light_energy = 5.4 if (is_dusk or _lotus_released) else 3.8
			p_l.light_energy = 4.8 if (is_dusk or _lotus_released) else 3.2
			for ln_v: Variant in (mrig["extra_lotus"] as Array):
				if ln_v is Node3D:
					(ln_v as Node3D).visible = (_lotus_released or is_dusk)
	if zones.has("ab_meridian_gate") and (zones["ab_meridian_gate"] as Node3D).has_meta("far_lake_mat"):
		var f_v: Variant = (zones["ab_meridian_gate"] as Node3D).get_meta("far_lake_mat")
		if f_v is ShaderMaterial:
			lake_mats.append(f_v as ShaderMaterial)
	for lm: ShaderMaterial in lake_mats:
		lm.set_shader_parameter("u_day_k", day_k)
		lm.set_shader_parameter("u_dusk_k", dusk_k)
		lm.set_shader_parameter("u_pass_k", _pass_k)
		lm.set_shader_parameter("u_shadow_k", 1.0 if _is_shadow else 0.0)
		lm.set_shader_parameter("u_ring_k", 1.0 if _dulcimer_ring_t > 0.0 else 0.0)
		lm.set_shader_parameter("u_glow_col", glow_v)

	if sim != null:
		sim.call("set_station_state", _pass_k, _is_shadow, force_sim_sync)


# ==============================================================================
# ALL 19 PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKS & ROLE-GATED INTERACTIONS!
# ==============================================================================

func action_stave_barometer() -> void:
	flags["stave_claimed"] = true
	sound("coin", Vector3(-6.2, 1.1, 29.5), 0.70)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "ab_pilgrim_stave", 1)
	note("stave_barometer")


func action_crank_hoist() -> void:
	flags["hoist_cranked"] = true
	_hoist_phase = fposmod(_hoist_phase + 1.0, 2.0)
	sound("hoist", Vector3(18.6, 1.4, 38.2), 0.95)
	if zones.has("ab_meridian_gate") and (zones["ab_meridian_gate"] as Node3D).has_meta("hoist_rig"):
		var hr: Dictionary = (zones["ab_meridian_gate"] as Node3D).get_meta("hoist_rig")
		(hr["drum"] as Node3D).rotation.x += 1.4
		(hr["basket"] as Node3D).position.y = float(hr["base_y"]) + (0.68 if _hoist_phase > 0.5 else 0.0)
	note("supply_hoist")


func action_butter_tea() -> void:
	flags["butter_tea_poured"] = true
	sound("pour", Vector3(-31.0, 0.5, 7.0), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "ab_butter_tea_cup", 1)
	note("butter_tea_kettle")


func action_geothermal_vent() -> void:
	flags["vent_warmed"] = true
	sound("pour", Vector3(-42.0, -1.6, 6.2), 0.65)
	note("geothermal_vent")


func action_provisions_table() -> void:
	flags["provisions_traded"] = true
	if sim != null and sim.get("money") != null:
		(sim.get("money") as RefCounted).call("exchange", "player_purse", "abora_refuge_hearth", 150, "Refuge honey cakes & prayer ribbon")
	sound("coin", Vector3(-27.2, 0.2, 12.0), 0.80)
	open_chest("provisions_store")
	note("provisions_table")


## CROSS-ZONE LINK #3: Clockwise 8-Spoke Chorten Circuit grants event.abora_rim_witness!
func action_touch_chorten(idx: int) -> void:
	flags["touched_chorten"] = true
	sound("chime", (Plan.CHORTEN_SPECS[idx % 8]["pos"] as Vector3) + Vector3(0, 1.4, 0), 0.82)
	var granted := false
	if sim != null:
		granted = bool(sim.call("record_kora_spoke", idx))
	var cnt := (sim.get("kora_spokes_touched") as Dictionary).size() if sim != null else 1
	var cname := str(Plan.CHORTEN_SPECS[idx % 8]["name"])
	if touch != null and touch.get("rd") != null:
		var msg := "You rest your palm against the %s enamel medallion and turn its copper prayer cylinder (%d of 8 Prismarchy spokes witnessed)." % [cname, cnt]
		if granted or (sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("has_flag", "event.abora_rim_witness"))):
			msg += "\n\nAll eight spokes of Mount Abora's caldera kora have answered your footsteps! Down in the Cantilevered Rotunda, the Lead Damsel Cantor beckons you to sound the bare eighth string-peg in antiphonal song."
		(touch.get("rd") as Node).call("observe", "Eight-Spoked Kora — %s" % cname, msg)


## CROSS-ZONE LINK #1: Broken-Wheel Meridian Sundial (shows Erehwon meridian & next Station transit!)
func action_meridian_sundial() -> void:
	flags["sundial_sighted"] = true
	sound("chime", Vector3(0.0, 1.2, 3.0), 0.78)
	var n := AbWords.note("meridian_sundial")
	var state_s := "\n\n[Summit Ephemeris · Station %.1f° Az %.0f°] The broken wheel awaits the next 2.4689-hour orbital rise." % [_st_alt_deg, _st_az_deg]
	if _is_shadow:
		state_s = "\n\n[SHADOW AMBER PASS · Station %.1f°] Haunting amber refraction pulses up on the +5.6 m Armillary Spire and reflects across the Crater Mirror!" % _st_alt_deg
	elif _pass_k > 0.20:
		state_s = "\n\n[SUNLIT CYAN PASS · Station %.1f°] Crystalline cyan light floods the +5.6 m Glazier prisms and pours down into the Dulcimer Rotunda!" % _st_alt_deg
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + state_s)


func action_great_prayer_wheel() -> void:
	flags["great_wheel_spun"] = true
	_wheel_burst_t = 5.0
	sound("wheels", Vector3(0.0, -1.2, -24.0), 1.0)
	note("great_prayer_wheel")


func action_tunnel_wheels() -> void:
	flags["tunnel_wheels_spun"] = true
	_wheel_burst_t = 4.5
	sound("wheels", eye_feet() + Vector3(0, 1.1, 0), 0.90)
	note("tunnel_wheel_row")


## CROSS-ZONE LINK #2 + ROLE-FLAG GATED abora_shrine.cantor_verse_circle!
func action_grand_dulcimer() -> void:
	flags["dulcimer_struck"] = true
	_dulcimer_ring_t = 6.5
	_wheel_burst_t = 5.0
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "abora_shrine.cantor_verse_circle"))
	sound("dulcimer_eighth" if unlocked else "dulcimer", Vector3(0.0, 1.4, -47.0), 1.0)
	var n := AbWords.note("grand_dulcimer")
	var extra := "\n\n[Antiphonal Circle Unlocked] Answering the Lead Damsel Cantor's invitation, your voice supplies the missing eighth-spoke note! The harmonic swells across the 640-metre crater lake, sets all sixteen brass prayer drums humming in the basalt tunnel behind you, and sends concentric ripples gleaming across the Mirror Basin below." if unlocked else "\n\nA crystalline chord rolls out across the crater bowl, setting the sixteen brass prayer drums humming softly in the rock-cut tunnel behind you and rippling the Mirror Basin below. The eighth peg remains bare until you witness the full clockwise caldera kora."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_soundboard_hatch() -> void:
	flags["soundboard_inspected"] = true
	sound("chime", Vector3(5.2, 0.5, -46.0), 0.70)
	note("soundboard_hatch")


func action_strike_gong(gx: float) -> void:
	_dulcimer_ring_t = maxf(_dulcimer_ring_t, 3.2)
	_wheel_burst_t = maxf(_wheel_burst_t, 2.5)
	sound("chime", Vector3(gx, 1.3, -49.2), 0.95)
	note("rotunda_gong")


func action_read_lectern() -> void:
	sound("coin", Vector3(8.6, 1.1, -44.2), 0.55)
	note("cantors_lectern")


## CROSS-ZONE LINK #1: Station-Watch Brass Armillary & Glazier Moonglass Vanes (3-mode transit switch!)
func action_station_armillary() -> void:
	flags["armillary_turned"] = true
	sound("armillary", Vector3(0.0, 7.0, -22.0), 0.95)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		_apply_station_pass_preset("overhead")
		_update_station_ignition(0.05, true)
		note("station_armillary")
		return
	_open_modal("Station-Watch Brass Armillary & Glazier Moonglass Vanes (2.4689 h Orbit)", func(box: VBoxContainer) -> void:
		var st_lbl := Label.new()
		var mode_txt := "SHADOW AMBER PASS" if _is_shadow else ("SUNLIT CYAN PASS" if _pass_k > 0.2 else "Dormant Alpine Sky")
		st_lbl.text = "Live Ephemeris: Alt %.1f° · Az %.0f° · %s" % [_st_alt_deg, _st_az_deg, mode_txt]
		box.add_child(st_lbl)
		for choice: Array in [
			["Sight Sunlit Cyan Station Pass (Day 50 · 11:36 · Alt 66.2°)", "overhead"],
			["Sight Umbra Shadow Amber Pass (Day 270 · 22:30 · Alt 66.8°)", "shadow"],
			["Sight Crisp Dormant Alpine Midday (Day 50 · 12:54)", "dark"],
			["Wait for Dusk Blue-Lotus Crater Vigil (Day 50 · 20:36)", "dusk"],
		]:
			var btn := Button.new(); btn.text = str(choice[0]); var pk := str(choice[1])
			btn.pressed.connect(func() -> void:
				_apply_station_pass_preset(pk)
				_update_station_ignition(0.05, true)
				sound("shadow_pass" if pk == "shadow" else "cyan_pass", Vector3(0.0, 7.0, -22.0), 0.95)
				_close_modal()
			)
			box.add_child(btn)
	)


## ROLE-FLAG GATED: abora_shrine.station_ephemeris_sync (8th Brass Calibration Vane!)
func action_ephemeris_desk() -> void:
	flags["ephemeris_inspected"] = true
	sound("armillary", Vector3(-4.8, 6.8, -30.0), 0.78)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "abora_shrine.station_ephemeris_sync"))
	if unlocked:
		flags["eighth_vane_unlocked"] = true
		open_chest("ephemeris_desk_case")
	var n := AbWords.note("ephemeris_desk")
	var extra := "\n\n[8th Calibration Vane Unlocked] Recognizing your Station-Watcher credentials, the History Monk unlatches the brass case: inside rests the removable eighth calibration vane synchronized straight across Lake Erehwon to Gārdans-Brāit's Three Watchers!" if unlocked else "\n\nThe brass calibration case remains latched for sworn Station Watchers and Glazier keepers; the open transit ledger beside it calmly explains the Station's 2.4689-hour orbital sweep for ordinary pilgrims."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_horizon_alidade() -> void:
	flags["alidade_aimed"] = true
	_alidade_idx = (_alidade_idx + 1) % 4
	var headings := [0.0, PI, PI * 0.5, PI * 0.75]
	if zones.has("ab_armillary_spire") and (zones["ab_armillary_spire"] as Node3D).has_meta("armillary_rig"):
		var ar: Dictionary = (zones["ab_armillary_spire"] as Node3D).get_meta("armillary_rig")
		if ar.has("alidade"):
			(ar["alidade"] as Node3D).rotation.y = headings[_alidade_idx]
	sound("armillary", Vector3(5.2, 6.9, -30.0), 0.75)
	note("horizon_alidade")


func action_stringing_bench() -> void:
	flags["stringing_bench_used"] = true
	sound("dulcimer", Vector3(34.0, 1.1, 0.0), 0.72)
	open_chest("luthier_bench_chest")
	note("stringing_bench")


## ROLE-FLAG GATED: abora_shrine.patron_libation_rite!
func action_lotus_herbarium() -> void:
	flags["herbarium_opened"] = true
	sound("coin", Vector3(41.4, 1.2, 11.4), 0.72)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "abora_shrine.patron_libation_rite"))
	open_chest("lotus_herbarium_chest")
	var n := AbWords.note("lotus_herbarium")
	var extra := "\n\n[Patron & Boatman Rite Active] The Azure-Dream Steward sets aside a cobalt-glazed ceremonial honey-milk ewer and shares old south-shore storm-shelter charts for your descent to the Crater Mirror." if unlocked else "\n\nFragrant blue lotus petals rest beside simple glazed jars; the Azure-Dream Steward bids you welcome to hot butter-tea from the public Refuge kettle."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_geothermal_bath() -> void:
	sound("pour", Vector3(-42.0, -1.6, 0.6), 0.75)
	note("geothermal_bath_cistern")


func action_council_table() -> void:
	sound("pour", Vector3(33.1, 0.8, 16.5), 0.68)
	note("council_tea_table")


func action_guest_register() -> void:
	flags["guest_register_read"] = true
	sound("coin", Vector3(28.5, 1.0, 13.5), 0.65)
	note("guest_register")


func action_libation_basin() -> void:
	flags["libation_poured"] = true
	sound("libation", Vector3(-6.2, -7.2, -64.0), 0.90)
	if zones.has("ab_mirror_terrace") and (zones["ab_mirror_terrace"] as Node3D).has_meta("mirror_rig"):
		var lm: StandardMaterial3D = ((zones["ab_mirror_terrace"] as Node3D).get_meta("mirror_rig") as Dictionary)["libation_mat"]
		lm.emission_energy_multiplier = 0.85
	note("libation_basin")


func action_release_lotus() -> void:
	flags["lotus_released"] = true
	_lotus_released = true
	sound("chime", Vector3(0.0, -7.3, -74.5), 0.88)
	_update_station_ignition(0.05, false)
	note("lotus_lantern_cradle")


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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -10.5:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("ab_meridian_gate") and (zones["ab_meridian_gate"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["ab_meridian_gate"] as Node3D).get_meta("exterior_scenery") as Node3D
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
		get_tree().call_group("ab_cut_only", "set_visible", false)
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
	get_tree().call_group("ab_cut_only", "set_visible", true)
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "ab_kora_court"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"kind": str(j["cut"]), "at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 72.0))
	if sky != null and sky.env != null:
		sky.env.fog_enabled = false
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Summit of Mt. Abora Pilgrimage Shrine", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
		if sky != null and sky.env != null:
			sky.env.fog_enabled = false
			sky.env.volumetric_fog_enabled = false
			sky.env.glow_enabled = false
			sky.env.tonemap_exposure = float(_cut["bright"])
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
		if sim != null and _batch_jobs.is_empty():
			if bool(sim.call("check_player_kora_position", eye_feet())):
				toast("Eight-Spoked Kora Witnessed", "Your footsteps answered all eight spokes — the Lead Damsel Cantor awaits you at the Grand Dulcimer.", 5.0)
	_update_station_ignition(dt, false)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var st_s := "SHADOW AMBER" if _is_shadow else ("CYAN PASS %.0f°" % _st_alt_deg if _pass_k > 0.2 else "1.174 atm · +7.4°C")
			_clock_lbl.text = "Summit of Mt. Abora · %s · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), st_s
			]
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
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
	if _cut.is_empty() and job.has("eye") and job.has("at"):
		var e_a: Array = job["eye"]; var t_a: Array = job["at"]
		var ev := Vector3(float(e_a[0]), float(e_a[1]), float(e_a[2]))
		var tv := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
		_batch_lock = {"eye": ev, "at": tv}
		cam.global_position = ev
		cam.look_at(tv, Vector3.UP)
	else:
		_batch_lock = {}
	if job.has("station_pass"):
		_apply_station_pass_preset(str(job["station_pass"]))
	elif job.has("sky_day") or job.has("hour"):
		if sky != null:
			if job.has("sky_day"):
				sky.day = float(job["sky_day"])
			if job.has("hour"):
				sky.hour = float(job["hour"])
			sky.call("_update")
	if job.has("release_lotus"):
		_lotus_released = bool(job["release_lotus"])
	if job.has("day") or job.has("sim_hour") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("sim_hour", job.get("hour", _opt["hour"])))
		if sim != null:
			sim.call("jump_to", d_i, hr)
	_update_station_ignition(0.05, true)
	if folk != null:
		folk.call("draw", 2.0, cam.global_position, zones)
	if job.has("zone"):
		_enter(str(job["zone"]), true)
	elif job.has("eye"):
		var e: Array = job["eye"]
		_enter(_zone_at(Vector3(float(e[0]), float(e[1]), float(e[2]))), true)
	if not _cut.is_empty() and sky != null and sky.env != null:
		sky.env.fog_enabled = false
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])
		sky.env.ambient_light_color = Color(0.32, 0.30, 0.28)
		sky.env.ambient_light_energy = 0.28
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
