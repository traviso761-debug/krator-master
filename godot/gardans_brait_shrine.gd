extends "res://xanadu/xa_scene_base.gd"
## THE GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE — "THE TERRACE OF THE THREE WATCHERS" (Sēh-Sang-e Charkh)
## Standalone playable Godot 4.7.2 landmark mounted onto Gārdans-Brāit's elevated temple bluff
## (+48 m above Lake Erehwon, 10 km west of Erehwon; X in [-42, +44], Z in [-46, +48];
## 8 zones, 31 rooms, 42 links across 5 vertical levels: -3.6 / 0.0 / +1.2 / +2.4 / +2.8 / +6.8 m).
##
## Features:
##   - Live KratorSky Station Ephemeris (2.4689 h orbital period at site_px=(836.0, 1506.91)):
##     drives 3 identical KMegalith monoliths, 3 crown light-arcs, 64 copper Kora prayer wheels,
##     Water-Mirror Dish reflections, Brass Meridian Ring + Astrolabe pointer, 12 Shadow-Pass
##     Choir braziers, Sub-Megalith Inductive Roots + Galvanometer needle, and live crowd Kora!
##   - Full MakeHuman MPFB2 KratorSimCrowd (60 citizens, 100% post-override outfits & clips,
##     with sculpted Xanadu lakeside fallback puppets when gitignored pieces/ is absent).
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/gardans-brait-megalith.json):
##     defaults to generic stranger mode (flags = {}) unless --role-flag= or live in-world events fire!
##   - All 18 Physical-Verb Gadgets & 3 Cross-Zone Linkages (Astrolabe -> Shrine/Crypt;
##     Bronze Rill Water-Weir -> Villa Rills / Poor Terraces / Mirror Dish + event.gardans_water_arbitrator;
##     Parabolic Acoustic Baffle -> Crypt Resonance-Locked Historian's Field Chest!).
##
## Run:
##   godot --path godot res://gardans_brait_shrine.tscn
##   ... -- --no-gi --station-pass=overhead|shadow|dark --role-flag=quest.gardans_station_watcher
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://gardans_brait/gb_plan.gd")
const GbMats := preload("res://gardans_brait/gb_mats.gd")
const GbZone := preload("res://gardans_brait/gb_zone.gd")
const GbAudio := preload("res://gardans_brait/gb_audio.gd")
const GbTouch := preload("res://gardans_brait/gb_touch.gd")
const GbWords := preload("res://gardans_brait/gb_words.gd")
const GbWares := preload("res://gardans_brait/gb_wares.gd")
const GbSimLayer := preload("res://gardans_brait/gb_sim_layer.gd")
const GbFolk := preload("res://gardans_brait/gb_folk.gd")
const GbBodies := preload("res://gardans_brait/gb_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(836.0, 1506.91)
const DAY_SUNLIT_PASS := 50.0
const HOUR_SUNLIT_PASS := 11.60   # Real sky_model peak sunlit transit: alt=65.6 deg, az=18.2 NNE, lit=1.00!
const HOUR_DORMANT_DAY := 10.20   # Real sky_model quiescent midday sun: alt=-80.4 deg, sunAlt=43.6 deg!
const DAY_SHADOW_PASS := 270.0
const HOUR_SHADOW_PASS := 22.52   # Real sky_model peak umbra shadow pass: alt=66.8 deg, az=6.3 N, lit=0.00!

const BUILDERS := {
	"orchard_gate_rills":   "res://gardans_brait/gb_z_orchard_gate_rills.gd",
	"kora_cloister":        "res://gardans_brait/gb_z_kora_cloister.gd",
	"triplet_sanctum":      "res://gardans_brait/gb_z_triplet_sanctum.gd",
	"ephemeris_gallery":    "res://gardans_brait/gb_z_ephemeris_gallery.gd",
	"singers_amphitheater": "res://gardans_brait/gb_z_singers_amphitheater.gd",
	"grammarians_house":    "res://gardans_brait/gb_z_grammarians_house.gd",
	"villa_pavilion_annex": "res://gardans_brait/gb_z_villa_pavilion_annex.gd",
	"resonator_crypt":      "res://gardans_brait/gb_z_resonator_crypt.gd",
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
var safe := Vector3(0.0, 0.1, 41.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 2, "hour": HOUR_SUNLIT_PASS, "station_pass": ""}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _popup_box: VBoxContainer = null
var _wheel_burst_t := 0.0
var _brazier_stoked_t := 0.0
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
	_setup_sky_and_roots(SITE_PX, 1.68, float(_opt["hour"]), 380.0)
	if sky != null:
		sky.day = DAY_SUNLIT_PASS
		if str(_opt["station_pass"]) != "":
			_apply_station_pass_preset(str(_opt["station_pass"]))
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://gardans_brait/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	_apply_weir_visuals()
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

	audio = GbAudio.new()
	audio.name = "GbAudio"
	add_child(audio)

	touch = GbTouch.new()
	touch.name = "GbTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("gardans_brait", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, 0.1, 41.0)
	var start_yaw := 0.0   # Faces North (-Z) straight up the Apricot Stair toward the Three Megaliths!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Xanadu Lakeside fallback (pieces/ absent)"
	print("GARDANS-BRAIT SHRINE READY in %d ms (zones=%d, citizens=%d, station_alt=%.1fdeg, pass_k=%.2f, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0,
		_st_alt_deg, _pass_k, c_mode
	])


func height_at(x: float, z: float) -> float:
	if z >= 20.0:
		return 0.0
	if x >= 24.0:
		return 1.2
	return 2.4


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
	GbMats.add_all(mats)
	GbWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("GARDANS-BRAIT %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = GbZone.new()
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
	# Set directional lakeside sunlight strictly on open-sky zones (never washing out subterranean Crypt or warm indoor study!)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("orchard_gate_rills"))) \
			| (1 << (1 + ORDER.find("triplet_sanctum"))) \
			| (1 << (1 + ORDER.find("ephemeris_gallery"))) \
			| (1 << (1 + ORDER.find("villa_pavilion_annex"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _build_sim() -> void:
	sim = GbSimLayer.new()
	sim.name = "GbSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and GbBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "GbCrowd"
		crowd.set("spawn_specs", GbBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 115.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = GbFolk.new()
	folk.name = "GbFolk"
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
	env.ssao_intensity = 1.30
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.14
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0018
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Apricot Orchard Gate & Forecourt", Vector3(0.0, 0.1, 41.0), 0.0],
		["Spring-Head Bronze Rill Water-Weir Gatehouse", Vector3(-17.5, 0.1, 29.0), 0.0],
		["South Covered Kora Cloister & 64 Prayer Wheels", Vector3(-7.0, 2.5, 17.0), 90.0],
		["Open-Sky Triplet Sanctum & Three Megaliths", Vector3(0.0, 2.9, 8.8), 0.0],
		["Ephemeris Watch Balcony & Live Brass Astrolabe (+6.8 m)", Vector3(0.0, 6.9, 17.8), 0.0],
		["Transit Chart Room & Erehwon Skyline Spyglass (+6.8 m)", Vector3(14.8, 6.9, -0.5), -90.0],
		["The Singers' Acoustic Amphitheater & Parabolic Baffle", Vector3(-24.5, 2.5, -4.5), 90.0],
		["Temple Grammarians' 400-Year Ephemeris Study", Vector3(0.0, 2.5, -24.0), 0.0],
		["Merchant Summer-Villa Rill-Garden Tea Pavilion (+1.2 m)", Vector3(28.5, 1.3, 22.8), -90.0],
		["Sub-Megalith Resonator Crypt & Inductive Roots (-3.6 m)", Vector3(0.0, -3.5, 9.5), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	var passes := [
		["gb_p_sun", "Jump to Live Sunlit Station Pass (Blazing Cyan · 65.6°)", "1", "overhead"],
		["gb_p_shd", "Jump to Live Umbra Shadow Pass (Urgent Amber · 66.8°)", "2", "shadow"],
		["gb_p_drk", "Jump to Quiescent Midday Sky (Dormant Stones)", "3", "dark"],
	]
	for p: Array in passes:
		var mode_s := str(p[3]); var lbl := str(p[1])
		ui.call("register_shortcut", str(p[0]), "Station Orbital Ephemeris", lbl, str(p[2]), KEY_NONE, func() -> void:
			_apply_station_pass_preset(mode_s)
			_update_station_ignition(0.05, true)
			toast("Station Ephemeris", lbl, 4.5), false, false)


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
	_subt.modulate = Color(0.68, 0.92, 0.96, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.76, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in GbWares.CHESTS:
		var spec: Dictionary = GbWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "orchard_gate_rills"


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
		var p_eye := cam.global_position if cam != null else safe
		var rid := _room_at(p_eye)
		if rid in ["weir_gatehouse", "emissary_parley_room", "transit_chart_room"]:
			is_out = false
			sk = 0.08 if rid != "transit_chart_room" else 0.18
		elif rid == "villa_tea_pavilion":
			is_out = false
			sk = 0.22
		var night_k := 1.0 if _is_shadow else 0.0
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.14, sk * 0.72), 0.14, night_k)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.15, 0.16, 0.20)) as Color).lerp(Color(0.12, 0.10, 0.12), 0.45 + night_k * 0.40)
		sky.env.ambient_light_energy = lerpf(0.84 if is_out else (0.11 if sk < 0.15 else 0.19), 0.24, night_k)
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
	var n: Dictionary = GbWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.60)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Gārdans-Brāit Sanctuary stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE STATION ORBITAL EPHEMERIS -> MEGALITHS, WHEELS, MIRROR, ASTROLABE & CRYPT!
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

	# Color signature: Blazing Cyan-Turquoise on Sunlit Pass vs Urgent Saffron-Amber on Umbra Shadow Pass!
	var glow_v := Vector3(1.00, 0.62, 0.16) if _is_shadow else Vector3(0.24, 0.94, 0.98)
	var glow_c := Color(glow_v.x, glow_v.y, glow_v.z)
	var active_phase := clampf(0.04 + 0.96 * _pass_k, 0.04, 1.0)

	# 1. Update Zone III Triplet Sanctum (3 KMegalith shaders, crown light-arcs, 4 dynamic lights, Water-Mirror, Sky Ring, Choir Braziers!)
	if zones.has("triplet_sanctum"):
		var ts: Node3D = zones["triplet_sanctum"]
		if ts.has_meta("sanctum_rig"):
			var rig: Dictionary = ts.get_meta("sanctum_rig")
			var smat: ShaderMaterial = rig["stone_mat"]
			var slmat: ShaderMaterial = rig["slit_mat"]
			smat.set_shader_parameter("lunar_phase", active_phase)
			smat.set_shader_parameter("glow_col", glow_v)
			smat.set_shader_parameter("glow_strength", lerpf(0.20, 1.45, _pass_k))
			slmat.set_shader_parameter("lunar_phase", active_phase)
			slmat.set_shader_parameter("glow_col", glow_v)
			slmat.set_shader_parameter("glow_strength", lerpf(0.22, 3.20, _pass_k))

			# Harmonic light-arcs bridging the 3 monolith crowns during high passes (slender luminous plasma + soft outer halo!)
			var amat: StandardMaterial3D = rig["arc_mat"]
			amat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, _pass_k * 0.92)
			amat.emission = glow_c
			amat.emission_energy_multiplier = _pass_k * 3.20
			if rig.has("arc_halo_mat"):
				var hmat: StandardMaterial3D = rig["arc_halo_mat"]
				hmat.albedo_color = Color(glow_c.r, glow_c.g, glow_c.b, _pass_k * 0.26)
				hmat.emission = glow_c
				hmat.emission_energy_multiplier = _pass_k * 1.40
			for am: Variant in (rig["arc_meshes"] as Array):
				if am is MeshInstance3D:
					(am as MeshInstance3D).visible = (_pass_k > 0.12)

			# Dynamic Station-pass spotlights washing travertine colonnade in electric Cyan or haunting Amber!
			var lights: Array = rig["pass_lights"]
			for li in lights.size():
				var l: OmniLight3D = lights[li]
				l.light_color = glow_c
				l.light_energy = lerpf(0.18, 5.80 if _is_shadow else 4.80, _pass_k) if li < 3 else lerpf(0.25, 3.60, _pass_k)

			# Overhead 14 m Brass Meridian Ring pointer locked live onto sky.state["station"]["dir"]!
			var ring: Dictionary = rig["ring"]
			var ptr: Node3D = ring["pointer"]
			ptr.rotation.y = atan2(sdir.x, sdir.z)
			var rglow: StandardMaterial3D = ring["glow_mat"]
			rglow.emission = glow_c
			rglow.emission_energy_multiplier = lerpf(0.12, 2.20, _pass_k)

			# Water-Mirror Dish luminous sky/Station reflection!
			var mirror: Dictionary = rig["mirror"]
			var wmat: StandardMaterial3D = mirror["mat"]
			wmat.emission = glow_c if _pass_k > 0.15 else Color(0.10, 0.34, 0.46)
			wmat.emission_energy_multiplier = lerpf(0.22, 1.95, _pass_k)

			# 12 Shadow-Pass Saffron Choir Braziers (roaring amber flames & glowing ember beds during Umbra Shadow Pass!)
			var bmat: StandardMaterial3D = rig["brazier_mat"]
			_brazier_stoked_t = maxf(0.0, _brazier_stoked_t - dt)
			var flare := 4.40 if _is_shadow else (3.10 if _brazier_stoked_t > 0.0 else 1.55)
			bmat.emission_energy_multiplier = flare
			if rig.has("flame_nodes"):
				var fscale := 1.45 if _is_shadow else (1.20 if _brazier_stoked_t > 0.0 else 0.72)
				for fn: Variant in (rig["flame_nodes"] as Array):
					if fn is Node3D:
						(fn as Node3D).scale = Vector3(1.0, fscale, 1.0)

	# 2. Update Zone IV Live Station-Tracking Brass Astrolabe!
	if zones.has("ephemeris_gallery"):
		var eg: Node3D = zones["ephemeris_gallery"]
		if eg.has_meta("astrolabe_rig"):
			var arig: Dictionary = eg.get_meta("astrolabe_rig")
			(arig["az"] as Node3D).rotation.y = atan2(sdir.x, sdir.z)
			(arig["el"] as Node3D).rotation.x = -deg_to_rad(clampf(_st_alt_deg, -15.0, 85.0))
			var omat: StandardMaterial3D = arig["orb_mat"]
			omat.emission = glow_c
			omat.emission_energy_multiplier = lerpf(0.30, 2.40, _pass_k)

	# 3. Spin all 64 Copper Kora Prayer Wheels + Great Wheel (2.5x faster during passes + player [E] burst!)
	if zones.has("kora_cloister"):
		var kc: Node3D = zones["kora_cloister"]
		if kc.has_meta("prayer_wheels"):
			_wheel_burst_t = maxf(0.0, _wheel_burst_t - dt)
			var w_spd := (0.65 + 1.65 * _pass_k) + (4.5 if _wheel_burst_t > 0.0 else 0.0)
			for w_v: Variant in (kc.get_meta("prayer_wheels") as Array):
				if w_v is Node3D:
					(w_v as Node3D).rotation.y += dt * w_spd

	# 4. Update Zone VIII Sub-Megalith Resonator Crypt (3 Inductive Root Coils + 3 lights + Galvanometer needle!)
	if zones.has("resonator_crypt"):
		var rc: Node3D = zones["resonator_crypt"]
		if rc.has_meta("crypt_rig"):
			var crig: Dictionary = rc.get_meta("crypt_rig")
			var pmat: StandardMaterial3D = crig["pulse_mat"]
			pmat.emission = glow_c
			pmat.emission_energy_multiplier = lerpf(0.32, 3.10, _pass_k)
			for cl_v: Variant in (crig["lights"] as Array):
				if cl_v is OmniLight3D:
					var cl := cl_v as OmniLight3D
					cl.light_color = glow_c
					cl.light_energy = lerpf(0.95, 4.40, _pass_k)
			var needle: Node3D = crig["needle"]
			needle.rotation.z = lerpf(0.62, -0.68, _pass_k)

	# 5. Notify Simulation for live clockwise Kora procession / Umbra Shadow Choir interrupt!
	if sim != null:
		sim.call("set_station_state", _pass_k, _is_shadow, force_sim_sync)


func _apply_weir_visuals() -> void:
	var wm := int(sim.get("weir_mode")) if sim != null else 0
	# Mode 0: Villa Rills bias (paddle angled left blocking west channel; Villa brimming, Mirror low)
	# Mode 1: Balanced Split (paddle centered; all three running steadily)
	# Mode 2: Poor Terraces & Mirror Dish (paddle angled right; Poor Terrace & Mirror brimming, Villa shallow!)
	if zones.has("orchard_gate_rills"):
		var oz: Node3D = zones["orchard_gate_rills"]
		if oz.has_meta("weir_rig"):
			var wr: Dictionary = oz.get_meta("weir_rig")
			var piv: Node3D = wr["pivot"]
			piv.rotation.y = 0.96 if wm == 0 else (0.0 if wm == 1 else -0.68)
			var set_ch := func(key_s: String, active_k: float) -> void:
				if not wr.has(key_s):
					return
				var mi: MeshInstance3D = wr[key_s]
				mi.position.y = lerpf(0.055, 0.165, active_k)
				var mat: StandardMaterial3D = mi.material_override as StandardMaterial3D
				if mat != null:
					mat.albedo_color = Color(0.04, 0.10, 0.14, 0.72).lerp(Color(0.08, 0.42, 0.54, 0.88), active_k)
					mat.emission_energy_multiplier = lerpf(0.05, 0.78, active_k)
			set_ch.call("villa_ch",  1.0 if wm == 0 else (0.55 if wm == 1 else 0.08))
			set_ch.call("poor_ch",   0.08 if wm == 0 else (0.55 if wm == 1 else 1.0))
			set_ch.call("mirror_ch", 0.12 if wm == 0 else (0.55 if wm == 1 else 1.0))
			if wr.has("poor_water"):
				(wr["poor_water"] as Node3D).position.y  = 0.04 if wm == 0 else (0.07 if wm == 1 else 0.10)
			if wr.has("villa_water"):
				(wr["villa_water"] as Node3D).position.y = 0.10 if wm == 0 else (0.07 if wm == 1 else 0.04)
	if zones.has("villa_pavilion_annex"):
		var vz: Node3D = zones["villa_pavilion_annex"]
		if vz.has_meta("villa_rill_water"):
			var vrw: Node3D = vz.get_meta("villa_rill_water")
			vrw.position.y = 1.32 if wm == 0 else (1.29 if wm == 1 else 1.25)
	if zones.has("triplet_sanctum"):
		var ts: Node3D = zones["triplet_sanctum"]
		if ts.has_meta("sanctum_rig"):
			var mir: Dictionary = (ts.get_meta("sanctum_rig") as Dictionary)["mirror"]
			var mmesh: Node3D = mir["mesh"]
			var by := float(mir["base_y"])
			mmesh.position.y = by + (0.20 if wm == 0 else (0.31 if wm == 1 else 0.38))


# ==============================================================================
# ALL 18 PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKAGES & ROLE-GATED INTERACTIONS!
# ==============================================================================

func action_pick_apricots() -> void:
	flags["picked_apricots"] = true
	sound("coin", Vector3(8.5, 0.9, 38.5), 0.70)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "gb_gardans_apricots", 2)
	note("apricot_basket")


## CROSS-ZONE LINK #2 + ROLE FLAG event.gardans_water_arbitrator!
func action_shift_water_weir() -> void:
	var next_m := (int(sim.get("weir_mode")) + 1) % 3 if sim != null else 1
	if sim != null:
		sim.call("set_weir_mode", next_m)
	flags["weir_shifted"] = true
	flags["weir_mode"] = next_m
	_apply_weir_visuals()
	sound("weir", Vector3(-17.5, 1.2, 26.0), 1.0)
	var names := [
		"Villa Rills Bias (Merchant Summer Villas brimming; poor ditches dry)",
		"Balanced Three-Way Split (Steady flow to Villas, Mirror Dish & Terraces)",
		"Poor Terraces & Sanctum Water-Mirror Dish (Mirror brims crystalline; Villa rills drop!)",
	]
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Spring-Head Bronze Rill Water-Weir Gate",
			"You haul the heavy bronze sluice paddle across its notched quadrant to: %s.\n\nCold mountain spring water surges into the newly opened troughs, physically shifting the water height inside the Villa Garden Rill east of the stair and refilling the Sanctum's Black-Basalt Water-Mirror Dish above." % names[next_m])


func action_spin_prayer_wheels() -> void:
	flags["wheels_spun"] = true
	_wheel_burst_t = 4.0
	sound("wheels", eye_feet() + Vector3(0, 1.2, 0), 0.95)
	note("prayer_wheels")


func action_take_honey_milk() -> void:
	flags["took_honey_milk"] = true
	sound("pour", Vector3(-8.0, 3.4, 13.4), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "gb_honey_milk_cup", 1)
	note("honey_milk_pitcher")


func action_touch_megalith(idx: int) -> void:
	flags["touched_megalith"] = true
	var ids := ["megalith_north", "megalith_sw", "megalith_se"]
	var base_n: Dictionary = GbWords.note(ids[idx % 3])
	sound("shadow_chord" if _is_shadow else "stone_chord", Vector3(0.0, 4.5, 0.0), 0.95 if _pass_k > 0.2 else 0.45)
	var state_s := "\n\n[Quiescent Sky · Station %.1f°] Cold, mute ancient metal-stone — only the faintest residual hum sleeps beneath your palm." % _st_alt_deg
	if _is_shadow:
		state_s = "\n\n[UMBRA SHADOW PASS · Station %.1f° inside Krator's Shadow] Fierce urgent saffron-amber vibration thrums through the monolith while the Sanctuary choir chants louder across the court!" % _st_alt_deg
	elif _pass_k > 0.20:
		state_s = "\n\n[SUNLIT STATION PASS · Station %.1f° Az %.0f°] Warm blazing cyan-turquoise harmonic resonance sings through the fluted stone in a crisp third-chord!" % [_st_alt_deg, _st_az_deg]
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(base_n["title"]), str(base_n["body"]) + state_s)


func action_gaze_mirror() -> void:
	flags["gazed_mirror"] = true
	sound("water", Vector3(0.0, 3.1, 0.0), 0.70)
	var wm := int(sim.get("weir_mode")) if sim != null else 0
	var extra := "\n\nThe pool stands shallow while the Villa stewards hoard the mountain weir." if wm == 0 else "\n\nBrimming clear from the shifted mountain weir, the black stone mirrors the open sky dome and the three monolith crowns like polished glass."
	var n := GbWords.note("water_mirror")
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_stoke_braziers() -> void:
	flags["stoked_braziers"] = true
	_brazier_stoked_t = 12.0
	sound("chime", Vector3(-2.6, 3.5, 10.2), 0.80)
	note("choir_braziers")


## CROSS-ZONE LINK #1: Live Station-Tracking Brass Astrolabe (+ Meditate to Sunlit / Shadow / Quiescent Sky!)
func action_use_astrolabe() -> void:
	flags["astrolabe_used"] = true
	sound("astrolabe", Vector3(0.0, 8.2, 16.2), 0.95)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		_apply_station_pass_preset("overhead")
		_update_station_ignition(0.05, true)
		note("astrolabe")
		return
	_open_modal("Live Station-Tracking Brass Meridian Astrolabe (2.4689 h Orbit)", func(box: VBoxContainer) -> void:
		var st_lbl := Label.new()
		var mode_txt := "UMBRA SHADOW PASS (Amber Choir)" if _is_shadow else ("SUNLIT OVERHEAD PASS (Blazing Cyan)" if _pass_k > 0.2 else "Quiescent / Below Horizon")
		st_lbl.text = "Live Ephemeris: Alt %.1f° · Az %.0f° · Resonance %.0f%% · %s" % [_st_alt_deg, _st_az_deg, _pass_k * 100.0, mode_txt]
		box.add_child(st_lbl)
		for choice: Array in [
			["Meditate to High Sunlit Pass (Day 50 · 11:36 · Alt 65.6° · Blazing Cyan)", "overhead"],
			["Meditate to Umbra Shadow Pass (Day 270 · 22:31 · Alt 66.8° · Urgent Amber Choir)", "shadow"],
			["Wait for Quiescent Midday Sky (Day 50 · 10:12 · Dormant Monoliths)", "dark"],
		]:
			var btn := Button.new()
			btn.text = str(choice[0])
			var p_key := str(choice[1])
			btn.pressed.connect(func() -> void:
				_apply_station_pass_preset(p_key)
				_update_station_ignition(0.05, true)
				sound("shadow_chord" if p_key == "shadow" else "stone_chord", Vector3(0.0, 6.8, 16.2), 0.95)
				_close_modal()
			)
			box.add_child(btn)
	)


## ROLE-FLAG GATED: gardans.station_ephemeris_gloss!
func action_use_alidade() -> void:
	sound("astrolabe", Vector3(-6.5, 8.2, 16.2), 0.75)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "gardans.station_ephemeris_gloss"))
	var base_n := GbWords.note("meridian_alidade")
	var extra := "\n\n[Watcher's Calibration Active] Through the vernier slit, you measure the Broken Station's real-time transit at Alt %.1f° Az %.0f° — confirming the Grammarians' -1.57°/day westward nodal precession." % [_st_alt_deg, _st_az_deg] if unlocked else "\n\nThe Senior Keeper's vernier scale stays brass-locked for private temple astronomers; ordinary travelers may still sight the northern sky freely above the three monoliths."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(base_n["title"]), str(base_n["body"]) + extra)


func action_read_transit_charts() -> void:
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "gardans.station_ephemeris_gloss"))
	var n := GbWords.note("transit_charts")
	var extra := "\n\n[Senior Keeper's Transit Gloss] Marginal notes tabulate six daily rises (26–40 min each, peaking at 66.8° North) and circle the autumn umbra season when the choir sings through dark transits." if unlocked else ""
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_read_ephemeris_ledger() -> void:
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "gardans.station_ephemeris_gloss"))
	var n := GbWords.note("ephemeris_ledger")
	var extra := "\n\n[Astronomer's Margin Key] You cross-check the last decade's nodal entries: every eclipse-season umbra transit raises the underground ceramic roots' measured deflection by nearly a third." if unlocked else ""
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## CROSS-ZONE LINK #3: Brass Parabolic Acoustic Focus Baffle -> Unlocks Crypt Historian's Field Chest!
func action_tune_acoustic_baffle() -> void:
	flags["baffle_tuned"] = true
	flags["crypt_chest_unlocked"] = true
	if zones.has("singers_amphitheater"):
		var sz: Node3D = zones["singers_amphitheater"]
		if sz.has_meta("baffle_rig"):
			var piv: Node3D = (sz.get_meta("baffle_rig") as Dictionary)["pivot"]
			piv.rotation.y = 0.08
	sound("baffle", Vector3(-37.2, 3.8, -4.0), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Brass Parabolic Acoustic Focus Baffle Tuned!",
			"You wind the geared bronze reflector squarely onto the Three Megaliths across the cloister arches. A pure, singing third-chord gathers in the curved dish and rings straight down through the basalt slab — unlatching the acoustic bronze reed on the Oidong Historian's Field Chest down in the -3.6 m Resonator Crypt!")


func action_open_singers_locker() -> void:
	flags["opened_singers_locker"] = true
	open_chest("singers_locker_store")
	note("singers_locker")


## ROLE-FLAG GATED: gardans.villa_coded_letter!
func action_inspect_villa_samovar() -> void:
	flags["inspected_samovar"] = true
	sound("pour", Vector3(33.0, 2.2, 22.7), 0.70)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "gardans.villa_coded_letter"))
	var n := GbWords.note("villa_samovar")
	var extra := "\n\n[Sealed Court Dispatch Unlocked] Recognizing your standing, the steward slips the jade-wax sheet from beneath the tray: 'Three winter guests from the Heir's faction land at the iron postern on Sa'arde dusk; keep the shrine priests' eyes turned skyward during the dark shadow pass.'" if unlocked else "\n\nA villa gardener bows politely with a cup of apricot-scented tea, chatting about orchard bees and dry-season irrigation; the folded parchment beneath the silver tray remains tightly sealed."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_read_coil_meter() -> void:
	flags["read_coil_meter"] = true
	sound("astrolabe", Vector3(-5.37, -2.3, 5.45), 0.75)
	var n := GbWords.note("coil_meter")
	var reading := "\n\n[Live Deflection] Needle pinned hard right at %.0f%% scale — pulsing directly in phase with the Station overhead!" % (_pass_k * 100.0) if _pass_k > 0.15 else "\n\n[Live Deflection] Needle rests quietly at 4% baseline idle current while the Station sits below the horizon."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + reading)


func action_open_historian_chest() -> void:
	if bool(flags.get("crypt_chest_unlocked", false)):
		flags["opened_historian_chest"] = true
		open_chest("historian_field_chest")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Oidong Historian's Field Chest — Resonance Latch Sprung!",
				"The acoustic bronze reed-latch clicked open cleanly when you focused the western Parabolic Baffle! Inside rests the Saffron-Order's annotated Pre-Cataclysm Orbital Plate linking all three buried roots to the Broken Station.")
	else:
		sound("stone", Vector3(7.8, -2.7, -7.8), 0.70)
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Resonance-Locked Oidong Historian's Field Chest",
				"No keyhole breaks its bronze clasp — only a tiny tuned brass acoustic reed vibrating faintly with the monolith roots. Aiming the Singers' Brass Parabolic Acoustic Focus Baffle in the western amphitheater would ring this latch straight open.")


func action_touch_conduit() -> void:
	flags["touched_conduit"] = true
	sound("shadow_chord" if _is_shadow else "stone_chord", Vector3(0.0, -2.6, 0.0), 0.85)
	note("ceramic_conduit")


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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -6.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("orchard_gate_rills") and (zones["orchard_gate_rills"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["orchard_gate_rills"] as Node3D).get_meta("exterior_scenery") as Node3D
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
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
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(1, 0, 0),  Vector3(0, 1, 0), Vector3(0, 0, 1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "triplet_sanctum"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 72.0))
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Gārdans-Brāit Trio-Megalith Shrine", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	_update_station_ignition(dt, false)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var st_s := "UMBRA SHADOW" if _is_shadow else ("CYAN PASS %.0f°" % _st_alt_deg if _pass_k > 0.2 else "Station %.0f°" % _st_alt_deg)
			_clock_lbl.text = "Gārdans-Brāit · %s · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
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
	if job.has("weir_mode") and sim != null:
		sim.call("set_weir_mode", int(job["weir_mode"]))
		_apply_weir_visuals()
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
