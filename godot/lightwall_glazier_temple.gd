extends "res://xanadu/xa_scene_base.gd"
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE & MEETING HALL (2026-12-30)
## "The Count-Wall Hall of the Train That Never Comes" (godot/lightwall_glazier_temple.tscn)
##
## Carved half-inside Band 1 of Lightwall's 4-Band Opal Fault Cliff (slaitwal0001, SITE_PX=(1028, 1653),
## X in [-36, +34], Z in [-48, +32], Y in [-10.2 m Stair Foot -> 0.0 m Band 1 -> +10.2 m Band 2 Lookout
## -> -1.8 m Potch Vein Gallery -> -3.6 m Unshored Dark Adit!]; 8 zones, 27 rooms, 36 links).
##
## Features:
##   - Tungang × Xanadu × Oidong synthesis: battered Potala lime-whitewash, alecap-purple parapets (#5a3a5e),
##     stepped-lozenge cholet bands, glowing trapezoid moonglass windows, cusped cedar arches, acoustic click-ribs,
##     Order-blue Register of the Veins, strict 5-Color Lamp Code, and STRICT Zero-English-in-3D!
##   - All 6 Animated Glazier Hero Stations + Both Trailside Setpieces + 19 Physical-Verb Gadgets + 3 Cross-Zone Links!
##   - Live Sa'arḍē Shadow-Vote Assembly (8 Wax Count-Lamps + 2 low shadow-casting spots throwing raised-hand voting
##     shadows across the Indigo-Ruled White Count Wall!), Firaiḍē Timetable Liturgy & Sanḍē Samovar Tea Morning!
##   - Real MakeHuman MPFB2 KratorSimCrowd (66 citizens: 38 Glaziers at symmetric 0.94x + 10 Oidong Monks +
##     18 Xanadui, 100% verified post-override outfits & clips) + sculpted Glazier fallback on cloud VMs!
##   - Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/lightwall-glazier-temple.json):
##     defaults to generic visitor/balcony mode (flags = {}) unless --role-flag= is granted!
##
## Run:
##   godot --path godot res://lightwall_glazier_temple.tscn
##   ... -- --no-gi --day=6 --hour=19.5 --shadow-vote --role-flag=origin.glazier_apprentice
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://lightwall_temple/lw_plan.gd")
const LwMats := preload("res://lightwall_temple/lw_mats.gd")
const LwZone := preload("res://lightwall_temple/lw_zone.gd")
const LwAudio := preload("res://lightwall_temple/lw_audio.gd")
const LwTouch := preload("res://lightwall_temple/lw_touch.gd")
const LwWords := preload("res://lightwall_temple/lw_words.gd")
const LwWares := preload("res://lightwall_temple/lw_wares.gd")
const LwSimLayer := preload("res://lightwall_temple/lw_sim_layer.gd")
const LwFolk := preload("res://lightwall_temple/lw_folk.gd")
const LwBodies := preload("res://lightwall_temple/lw_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(1028.0, 1653.0)

const BUILDERS := {
	"stair_foot_treaty":    "res://lightwall_temple/lw_z_stair_foot_treaty.gd",
	"wheel_walk_terrace":   "res://lightwall_temple/lw_z_wheel_walk_terrace.gd",
	"glaziers_tea_hall":    "res://lightwall_temple/lw_z_glaziers_tea_hall.gd",
	"count_wall_temple":    "res://lightwall_temple/lw_z_count_wall_temple.gd",
	"register_monks":       "res://lightwall_temple/lw_z_register_monks.gd",
	"moonglass_glassworks": "res://lightwall_temple/lw_z_moonglass_glassworks.gd",
	"potch_vein_gallery":   "res://lightwall_temple/lw_z_potch_vein_gallery.gd",
	"dark_adit_face":       "res://lightwall_temple/lw_z_dark_adit_face.gd",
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
var safe := Vector3(0.0, -10.1, 28.5)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 1, "hour": 10.5, "shadow_vote": false}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _anim_t := 0.0
var _wheel_burst_t := 0.0
var _bell_swing_t := 0.0
var _mill_burst_t := 0.0
var _gangsaw_burst_t := 0.0
var _gloryhole_burst_t := 0.0
var _balance_tilt_t := 0.0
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
		elif a == "--shadow-vote":
			_opt["shadow_vote"] = true

	process_priority = 10
	get_viewport().positional_shadow_atlas_16_bits = false
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	_setup_sky_and_roots(SITE_PX, 1.35, float(_opt["hour"]), 380.0)
	if sky != null:
		sky.day = 90.0
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://lightwall_temple/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	if bool(_opt["shadow_vote"]) and sim != null:
		sim.call("call_shadow_vote", true, true)
	_apply_temple_lighting()
	_apply_mirror_beam()
	_apply_lamp_code_visuals()
	_apply_dark_adit_visuals()

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = LwAudio.new()
	audio.name = "LwAudio"
	add_child(audio)

	touch = LwTouch.new()
	touch.name = "LwTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("lightwall_temple", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, -10.1, 28.5)
	var start_yaw := 0.0   # Faces North (-Z) straight up Stair Foot Plaza & Cliff Switchback to Band 1!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Glazier/Xanadu sculpted fallback (pieces/ absent)"
	print("LIGHTWALL GLAZIER TEMPLE READY in %d ms (zones=%d, citizens=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, c_mode
	])


func height_at(_x: float, z: float) -> float:
	if z >= 18.0:
		return -10.2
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
	LwMats.add_all(mats)
	LwWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("LIGHTWALL TEMPLE %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = LwZone.new()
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
	# Restrict directional sunlight strictly to outdoor cliff zones (never washing out rock-cut galleries or Count-Wall shadows!)
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("stair_foot_treaty"))) \
			| (1 << (1 + ORDER.find("wheel_walk_terrace"))) \
			| (1 << (1 + ORDER.find("glaziers_tea_hall"))) \
			| (1 << (1 + ORDER.find("count_wall_temple"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _build_sim() -> void:
	sim = LwSimLayer.new()
	sim.name = "LwSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and LwBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "LwCrowd"
		crowd.set("spawn_specs", LwBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 120.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = LwFolk.new()
	folk.name = "LwFolk"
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
	env.ssao_radius = 1.05
	env.ssao_intensity = 1.25
	env.glow_enabled = true
	env.glow_intensity = 0.34
	env.glow_bloom = 0.14
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0016
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Stair Foot Bazaar & Fifth Treaty Stele (-10.2 m)", Vector3(0.0, -10.1, 28.5), 0.0],
		["Band 1 Eight-Spoked Gilt Click-Wheel Walk (0.0 m)", Vector3(-20.0, 0.1, 4.6), 90.0],
		["Glaziers' Tea Hall & Brass Samovar Hearth (0.0 m)", Vector3(14.5, 0.1, 0.8), -45.0],
		["Count-Wall Temple & Indigo Shadow-Vote Wall (0.0 m)", Vector3(3.5, 0.1, -6.5), 40.0],
		["Upper Visitor Balcony Overlooking Count Wall (+5.2 m)", Vector3(0.0, 5.3, 0.2), 0.0],
		["Band 2 Fault-Scarp Heliograph Lookout (+10.2 m)", Vector3(19.0, 10.3, -7.5), 0.0],
		["Oidong Monks' Register of the Veins (+0.4 m)", Vector3(15.0, 0.5, -13.0), -90.0],
		["Moonglass Glassworks, Gloryhole & Wet Gangsaw (0.0 m)", Vector3(-22.0, 0.1, -5.5), 0.0],
		["Great Potch Vein Gallery & Glow-Cap Lamps (-1.8 m)", Vector3(-16.0, -1.7, -35.0), -90.0],
		["Unshored Dark Adit & Buried Signal Rail (-3.6 m)", Vector3(-4.0, -3.5, -44.6), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	var modes := [
		["lw_m_day",  "Manḍē Midday Craft Shift (10:30 · Full Glassworks)", "1", 1, 10.5, false],
		["lw_m_dusk", "Firaiḍē Dusk Timetable Liturgy (18:15 · Glowing Moonglass)", "2", 5, 18.25, false],
		["lw_m_vote", "Sa'arḍē Shadow-Vote Assembly (19:30 · 8 Count-Lamps!)", "3", 6, 19.50, true],
	]
	for m: Array in modes:
		var dd := int(m[3]); var hh := float(m[4]); var sv := bool(m[5]); var lbl := str(m[1])
		ui.call("register_shortcut", str(m[0]), "Lightwall Temple Rhythm", lbl, str(m[2]), KEY_NONE, func() -> void:
			if sky != null:
				sky.hour = hh
				sky.call("_update")
			if sim != null:
				sim.call("jump_to", dd, hh)
				sim.call("call_shadow_vote", sv, true)
			_apply_temple_lighting()
			toast("Lightwall Temple", lbl, 4.5), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new(); cl.layer = 12; add_child(cl)
	_title = Label.new(); _title.position = Vector2(28, 76); _title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.92, 0.84, 0.0); cl.add_child(_title)
	_subt = Label.new(); _subt.position = Vector2(28, 108); _subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.76, 0.88, 0.96, 0.0); cl.add_child(_subt)
	_clock_lbl = Label.new(); _clock_lbl.position = Vector2(28, 22); _clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.78, 0.92); cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in LwWares.CHESTS:
		var spec: Dictionary = LwWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "stair_foot_treaty"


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
		if rid in ["upper_visitor_balcony", "temple_ascent_stair", "band2_east_stair"]:
			is_out = false; sk = 0.10
		var vote_dark := 1.0 if (sim != null and bool(sim.call("is_shadow_vote_time")) and (zid == "count_wall_temple" or rid == "upper_visitor_balcony")) else 0.0
		var dusk_k := clampf((float(sky.hour) - 18.0) / 2.2, 0.0, 1.0) if float(sky.hour) >= 18.0 else 0.0
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.10, sk * 0.55), 0.0, maxf(vote_dark, dusk_k * 0.85))
		sky.env.ambient_light_color = (spec.get("fog", Color(0.16, 0.16, 0.20)) as Color).lerp(Color(0.03, 0.02, 0.05), 0.42 + vote_dark * 0.56)
		sky.env.ambient_light_energy = lerpf(0.80 if is_out else (0.045 if sk < 0.08 else 0.12), 0.020, vote_dark)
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
	var n: Dictionary = LwWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.60)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Lightwall Glaziers' Temple stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE VISUAL STATES: SHADOW-VOTE COUNT WALL, DUSK MOONGLASS, MIRROR BEAM, LAMP CODE & DARK ADIT!
# ==============================================================================

func _apply_temple_lighting() -> void:
	var is_vote := sim != null and bool(sim.call("is_shadow_vote_time"))
	var hr := float(sky.hour) if sky != null else 10.5
	var dusk_k := clampf((hr - 18.2) / 1.8, 0.0, 1.0) if hr >= 18.2 or hr < 5.5 else 0.0
	if zones.has("count_wall_temple"):
		var tz: Node3D = zones["count_wall_temple"]
		if tz.has_meta("temple_rig"):
			var rig: Dictionary = tz.get_meta("temple_rig")
			# During Shadow-Vote: switch upper fill to subtle warm candle-bounce (prevents flat black ceiling bays while keeping voting shadows crisp!)
			for sl: Variant in (rig["sky_lights"] as Array):
				if sl is OmniLight3D:
					var sl_o := sl as OmniLight3D
					sl_o.light_color = Color(1.00, 0.62, 0.28) if is_vote else Color(0.84, 0.90, 1.00)
					sl_o.light_energy = 0.65 if is_vote else lerpf(2.2, 0.8, dusk_k)
			if rig.has("daylight_spot") and rig["daylight_spot"] is SpotLight3D:
				(rig["daylight_spot"] as SpotLight3D).light_energy = 0.0 if is_vote else lerpf(11.5, 1.6, dusk_k)
			if rig.has("daylight_beam") and rig["daylight_beam"] is Node3D:
				(rig["daylight_beam"] as Node3D).visible = _cut.is_empty() and (not is_vote) and (dusk_k < 0.45)
			if rig.has("shrine_light") and rig["shrine_light"] is OmniLight3D:
				(rig["shrine_light"] as OmniLight3D).light_energy = 2.4 if is_vote else 5.4
			for sp: Variant in (rig["vote_spots"] as Array):
				if sp is SpotLight3D:
					(sp as SpotLight3D).light_energy = 10.6 if is_vote else 0.9
					(sp as SpotLight3D).light_color = Color(1.00, 0.65, 0.22) if is_vote else Color(1.00, 0.78, 0.44)
			var fmat: StandardMaterial3D = rig["flame_mat"]
			fmat.emission_energy_multiplier = 7.4 if is_vote else 2.2
			var gmat: StandardMaterial3D = rig["glass_mat"]
			gmat.albedo_color = Color(0.94, 0.72, 0.36) if dusk_k > 0.25 else Color(0.46, 0.60, 0.72)
			gmat.roughness = 0.12
			gmat.metallic = 0.32 if dusk_k < 0.25 else 0.08
			gmat.emission = Color(0.96, 0.62, 0.20) if dusk_k > 0.25 else Color(0.48, 0.62, 0.74)
			gmat.emission_energy_multiplier = 0.14 if is_vote else lerpf(0.55, 2.05, dusk_k)
	for sync_spec: Array in [
		["glaziers_tea_hall", "tea_moonglass_mat"],
		["wheel_walk_terrace", "tower_moonglass_mat"],
		["moonglass_glassworks", "gw_moonglass_mat"],
	]:
		var zname := str(sync_spec[0]); var mkey := str(sync_spec[1])
		if zones.has(zname):
			var sz_n: Node3D = zones[zname]
			if sz_n.has_meta(mkey):
				var smat: StandardMaterial3D = sz_n.get_meta(mkey)
				if mkey == "gw_moonglass_mat":
					smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					smat.albedo_color = Color(0.96, 0.72, 0.34, 0.88) if dusk_k > 0.25 else Color(0.76, 0.88, 0.96, 0.22)
					smat.roughness = 0.08
					smat.metallic = 0.34 if dusk_k < 0.25 else 0.08
					smat.emission = Color(0.96, 0.62, 0.20) if dusk_k > 0.25 else Color(0.62, 0.78, 0.90)
					smat.emission_energy_multiplier = lerpf(0.14, 2.05, dusk_k)
				else:
					smat.albedo_color = Color(0.94, 0.72, 0.36) if dusk_k > 0.25 else Color(0.52, 0.64, 0.74)
					smat.roughness = 0.12
					smat.metallic = 0.28 if dusk_k < 0.25 else 0.08
					smat.emission = Color(0.96, 0.62, 0.20) if dusk_k > 0.25 else Color(0.54, 0.66, 0.76)
					smat.emission_energy_multiplier = lerpf(0.52, 2.05, dusk_k)


func _apply_mirror_beam() -> void:
	var on := sim != null and bool(sim.get("mirror_beam_active"))
	if zones.has("moonglass_glassworks"):
		var gz: Node3D = zones["moonglass_glassworks"]
		if gz.has_meta("glassworks_rigs"):
			var r: Dictionary = gz.get_meta("glassworks_rigs")
			(r["beam"] as Node3D).visible = on
			var mir: Dictionary = r["mirror"]
			(mir["mirror_pivot"] as Node3D).rotation.x = -0.74 if on else -0.22
		if gz.has_meta("mirror_light"):
			var ml: Variant = gz.get_meta("mirror_light")
			if ml is Light3D:
				(ml as Light3D).light_energy = 15.0 if on else 1.6
	if zones.has("potch_vein_gallery"):
		var vz: Node3D = zones["potch_vein_gallery"]
		if vz.has_meta("vein_rig"):
			var vr: Dictionary = vz.get_meta("vein_rig")
			(vr["mirror_pool"] as MeshInstance3D).visible = on


func _apply_lamp_code_visuals() -> void:
	var mode := int(sim.get("lamp_code_mode")) if sim != null else 0
	if zones.has("potch_vein_gallery"):
		var vz: Node3D = zones["potch_vein_gallery"]
		if vz.has_meta("vein_rig"):
			var vr: Dictionary = vz.get_meta("vein_rig")
			var gl: OmniLight3D = vr["green_light"]
			var cols := [Color(0.22, 0.92, 0.44), Color(1.00, 0.64, 0.16), Color(0.26, 0.92, 0.60)]
			gl.light_color = cols[mode % 3]
			if vr.has("amber_light") and vr["amber_light"] is OmniLight3D:
				(vr["amber_light"] as OmniLight3D).light_color = Color(1.00, 0.62, 0.22) if mode != 2 else Color(0.26, 0.92, 0.62)
			for fl: Variant in (vr["glow_lights"] as Array):
				if fl is OmniLight3D:
					(fl as OmniLight3D).light_color = Color(0.24, 0.94, 0.64) if mode != 1 else Color(1.00, 0.68, 0.24)


func _apply_dark_adit_visuals() -> void:
	var open := sim != null and bool(sim.get("dark_adit_unshuttered"))
	if zones.has("dark_adit_face"):
		var dz: Node3D = zones["dark_adit_face"]
		if dz.has_meta("dark_adit_rig"):
			var dr: Dictionary = dz.get_meta("dark_adit_rig")
			(dr["white_spot"] as SpotLight3D).light_energy = 12.5 if open else 3.6
			(dr["opal_light"] as OmniLight3D).light_energy = 5.2 if open else 1.8
			(dr["opal_mat"] as StandardMaterial3D).emission_energy_multiplier = 0.22 if open else 0.08
			if dr.has("white_beam") and dr["white_beam"] is Node3D:
				(dr["white_beam"] as Node3D).visible = open and _cut.is_empty()


# ==============================================================================
# ALL 19 PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKS & ROLE-GATED INTERACTIONS!
# ==============================================================================

func action_weigh_fifth_balance() -> void:
	flags["weighed_fifth"] = true
	_balance_tilt_t = 3.6
	sound("coin", Vector3(5.5, -9.0, 23.2), 0.90)
	note("fifth_assay_balance")


func action_read_treaty_stele() -> void:
	flags["read_treaty_stele"] = true
	sound("station_bell", Vector3(-6.5, -8.8, 23.2), 0.55)
	note("fifth_treaty_stele")


func action_open_bazaar_crate() -> void:
	flags["opened_bazaar_crate"] = true
	open_chest("bazaar_moonglass_crate")
	note("bazaar_moonglass_stall")


## CROSS-ZONE LINK #1: Spinning Band 1 Eight-Spoked Gilt Click-Wheels echoes inside Tea Hall & Temple!
func action_spin_click_wheels() -> void:
	flags["click_wheels_spun"] = true
	_wheel_burst_t = 4.5
	sound("click_wheel", Vector3(-24.0, 1.4, 6.2), 1.0)
	note("click_wheel_row")


## ROLE-FLAG GATED (lightwall.syncretic_council_floor): Balcony vs Floor invitation!
func action_watch_balcony() -> void:
	flags["watched_balcony"] = true
	sound("count_lamps", Vector3(0.0, 6.0, -1.5), 0.60)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "lightwall.syncretic_council_floor"))
	var n := LwWords.note("visitor_balcony_rail")
	var extra := "\n\n[Syncretic Council Floor Granted] The Count-Wall Elder nods up toward you: your kiln-seal entitles you to descend onto the assembly floor beside the eight wax lamps and cast a prism-vote token yourself." if unlocked else "\n\nAs a public visitor from the Bench, you keep respectful silence behind the carved cedar rail while the shadows of Glazier hands move across the Indigo Count Wall below."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## ROLE-FLAG GATED (lightwall.fault_rift_watch): Ordinary weather vs Heliograph code!
func action_use_heliograph() -> void:
	flags["used_heliograph"] = true
	sound("mirror_beam", Vector3(19.0, 11.4, -2.0), 0.85)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "lightwall.fault_rift_watch"))
	var n := LwWords.note("heliograph_lookout")
	var extra := "\n\n[Fault-Rift Watch Dispatch Active] The scarp watchman unlatches the twin silvered shutters and keys today's three-flash Strongbow border cipher straight across the eastern opal scarp." if unlocked else "\n\nThe brass shutter stay remains pinned closed; the watchman smiles over the cool breeze off Sinter Lake Cove and points out the ferry wakes far below."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_pour_samovar_tea() -> void:
	flags["poured_tea"] = true
	sound("pour", Vector3(19.0, 1.2, -2.4), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "lw_samovar_tea_cup", 1)
	note("tea_hall_samovar")


## CROSS-ZONE LINK #2: Ignite the 8 Low Wax Count-Lamps & Call the Shadow-Vote Assembly!
func action_toggle_count_lamps() -> void:
	var nxt := not (sim != null and bool(sim.get("shadow_vote_called")))
	flags["count_lamps_lit"] = true
	flags["shadow_vote_called"] = nxt
	if sim != null:
		sim.call("call_shadow_vote", nxt, false)
	_apply_temple_lighting()
	sound("count_lamps", Vector3(-2.2, 0.8, -11.4), 1.0)
	var msg := "You kindle all eight low bronze-hooded wax count-lamps and draw the upper moonglass shutters dark! Warm floor beams slice straight west onto the Indigo-Ruled White Count Wall as Glazier delegates stream in from the Tea Hall and Glassworks to raise their hands in the Shadow-Vote." if nxt else "You draw the moonglass shutters open once more, flooding the Count-Wall Temple with cool highland mountain light."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "The Eight Low Wax Count-Lamps — Shadow-Vote Called!", msg)


## Opens the Closed Pages of the Book (ONLY place English text exists — strictly inside [E] modal!).
func action_read_the_book() -> void:
	flags["read_the_book"] = true
	sound("count_lamps", Vector3(0.0, 1.35, -18.5), 0.65)
	note("the_book_lectern")


func action_ring_timetable_bell() -> void:
	flags["rang_timetable_bell"] = true
	_bell_swing_t = 3.8
	sound("station_bell", Vector3(0.0, 4.8, -20.6), 1.0)
	note("timetable_shrine")


func action_open_temple_chest() -> void:
	flags["opened_temple_chest"] = true
	open_chest("temple_offering_chest")
	note("count_wall_screen")


func action_turn_pigment_mill() -> void:
	flags["turned_pigment_mill"] = true
	_mill_burst_t = 4.5
	sound("mill", Vector3(19.0, 1.5, -21.0), 0.90)
	note("pigment_mill")


func action_inspect_flawed_opal() -> void:
	flags["inspected_flawed_opal"] = true
	sound("coin", Vector3(18.8, 1.5, -13.2), 0.65)
	note("flawed_opal_slab")


func action_open_register_chest() -> void:
	flags["opened_register_chest"] = true
	open_chest("register_enamel_chest")
	note("register_veins_wall")


func action_stoke_gloryhole() -> void:
	flags["stoked_gloryhole"] = true
	_gloryhole_burst_t = 4.5
	sound("gloryhole", Vector3(-28.0, 1.3, -10.5), 0.95)
	note("gloryhole_furnace")


func action_run_wet_gangsaw() -> void:
	flags["ran_wet_gangsaw"] = true
	_gangsaw_burst_t = 4.8
	sound("gangsaw", Vector3(-16.0, 1.3, -10.5), 0.95)
	note("wet_gangsaw")


## ROLE-FLAG GATED (lightwall.prism_lens_apprenticeship): Secret cobalt-celadon melt & calibration vs generic artisan!
func action_grind_opal_lens() -> void:
	flags["ground_opal_lens"] = true
	sound("lapidary", Vector3(-28.0, 1.25, -4.2), 0.90)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "lightwall.prism_lens_apprenticeship"))
	var n := LwWords.note("opal_lapidary")
	var extra := "\n\n[Prism-Lens Apprenticeship Unlocked] Under the Master Glazier's eye, you mix the secret cobalt-celadon melt flux and finish a calibrated fire-opal optical prism blank." if unlocked else "\n\nYou spin the wet copper lap briefly; the Master Glazier keeps the optical calibration weights and cobalt-celadon melt formula locked for initiated kiln-hands."
	if unlocked and touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "lw_crystal_opal_lens", 1)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## CROSS-ZONE LINK #3: Tilt Silvered Seeing-Mirror -> Bounces sunlit beam straight down West Adit into Potch Vein Gallery!
func action_tilt_seeing_mirror() -> void:
	var nxt := not (sim != null and bool(sim.get("mirror_beam_active")))
	flags["mirror_tilted"] = true
	flags["mirror_beam_active"] = nxt
	if sim != null:
		sim.set("mirror_beam_active", nxt)
	_apply_mirror_beam()
	sound("mirror_beam", Vector3(-19.0, 1.5, -18.2), 1.0)
	var msg := "You crank the brass vernier worm-gear, tilting the freshly silvered octagonal speculum disc cleanly onto Band 1's mountain sun. A dazzling shaft of cold daylight shoots straight north down the Green-Lamp Rail Adit and floods the basalt floor of the Great Potch Vein Gallery below!" if nxt else "You level the silvered speculum mirror back over its slate amalgam trough, returning the deep adit to green-and-glow-cap lantern light."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Seeing-Mirror Silvering Tilt Table — Adit Beam Aligned!", msg)


func action_open_goggle_locker() -> void:
	flags["opened_goggle_locker"] = true
	open_chest("glassworks_goggle_locker")
	note("opal_goggles_pegboard")


func action_cycle_lamp_code() -> void:
	flags["cycled_lamp_code"] = true
	if sim != null:
		sim.set("lamp_code_mode", (int(sim.get("lamp_code_mode")) + 1) % 3)
	_apply_lamp_code_visuals()
	sound("shutter", Vector3(-4.0, -0.5, -31.1), 0.85)
	note("lamp_code_rack")


func action_unshutter_dark_adit() -> void:
	var nxt := not (sim != null and bool(sim.get("dark_adit_unshuttered")))
	flags["dark_adit_unshuttered"] = true
	if sim != null:
		sim.set("dark_adit_unshuttered", nxt)
	_apply_dark_adit_visuals()
	sound("shutter", Vector3(-4.0, -2.3, -45.2), 1.0)
	note("dark_adit_lantern")


func action_open_dark_adit_box() -> void:
	flags["opened_dark_adit_box"] = true
	open_chest("dark_adit_survey_box")
	note("dark_adit_lantern")


func _animate_rigs(dt: float) -> void:
	_anim_t += dt
	# 1. Stair Foot Fifth Assay Balance gentle sway
	_balance_tilt_t = maxf(0.0, _balance_tilt_t - dt)
	if zones.has("stair_foot_treaty") and (zones["stair_foot_treaty"] as Node3D).has_meta("assay_balance_rig"):
		var br: Dictionary = (zones["stair_foot_treaty"] as Node3D).get_meta("assay_balance_rig")
		var amp := 0.16 if _balance_tilt_t > 0.0 else 0.04
		var tilt := sin(_anim_t * (3.2 if _balance_tilt_t > 0.0 else 1.1)) * amp
		(br["beam"] as Node3D).rotation.z = tilt
		(br["pan_l"] as Node3D).position.y = 1.42 - sin(tilt) * 0.56
		(br["pan_r"] as Node3D).position.y = 1.42 + sin(tilt) * 0.56
	# 2. Band 1 Eight-Spoked Gilt Click-Wheels spinning in highland breeze!
	_wheel_burst_t = maxf(0.0, _wheel_burst_t - dt)
	if zones.has("wheel_walk_terrace") and (zones["wheel_walk_terrace"] as Node3D).has_meta("click_wheels"):
		var wspd := 1.15 + (4.2 if _wheel_burst_t > 0.0 else 0.0)
		for w: Variant in ((zones["wheel_walk_terrace"] as Node3D).get_meta("click_wheels") as Array):
			if w is Node3D:
				(w as Node3D).rotation.y += dt * wspd
	# 3. Timetable Bronze Station-Bell swing
	_bell_swing_t = maxf(0.0, _bell_swing_t - dt)
	if zones.has("count_wall_temple") and (zones["count_wall_temple"] as Node3D).has_meta("temple_rig"):
		var tr: Dictionary = (zones["count_wall_temple"] as Node3D).get_meta("temple_rig")
		(tr["bell"] as Node3D).rotation.z = sin(_anim_t * 6.5) * 0.28 * minf(1.0, _bell_swing_t * 0.4)
	# 4. Oidong Edge-Runner Pigment Mill
	_mill_burst_t = maxf(0.0, _mill_burst_t - dt)
	if zones.has("register_monks") and (zones["register_monks"] as Node3D).has_meta("pigment_mill_rig"):
		var mr: Dictionary = (zones["register_monks"] as Node3D).get_meta("pigment_mill_rig")
		var mspd := 0.42 + (1.4 if _mill_burst_t > 0.0 else 0.0)
		(mr["arm"] as Node3D).rotation.y += dt * mspd
		(mr["wheel"] as Node3D).rotation.x += dt * mspd * 1.8
	# 5. All 4 Moonglass Glassworks animated stations!
	_gloryhole_burst_t = maxf(0.0, _gloryhole_burst_t - dt)
	_gangsaw_burst_t = maxf(0.0, _gangsaw_burst_t - dt)
	if zones.has("moonglass_glassworks") and (zones["moonglass_glassworks"] as Node3D).has_meta("glassworks_rigs"):
		var gwr: Dictionary = (zones["moonglass_glassworks"] as Node3D).get_meta("glassworks_rigs")
		var lap: Dictionary = gwr["lapidary"]
		(lap["lap_wheel"] as Node3D).rotation.y += dt * 3.8
		(lap["flywheel"] as Node3D).rotation.x += dt * 4.5
		var gl: Dictionary = gwr["gloryhole"]
		(gl["bellows"] as Node3D).rotation.x = sin(_anim_t * (4.0 if _gloryhole_burst_t > 0.0 else 1.8)) * 0.22
		(gl["gather"] as Node3D).rotation.x += dt * 2.2
		var gs: Dictionary = gwr["gangsaw"]
		var gspd := 4.4 if _gangsaw_burst_t > 0.0 else 2.2
		(gs["carriage"] as Node3D).position.x = float(gs["base_x"]) + sin(_anim_t * gspd) * 0.26
		(gs["flywheel"] as Node3D).rotation.x += dt * gspd


func _unhandled_input(ev: InputEvent) -> void:
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	var modal := false
	if touch != null and touch.get("bag") != null:
		var bw: Variant = (touch.get("bag") as Node).get("win")
		if bw is Control and (bw as Control).visible:
			modal = true
	if not modal:
		_physics_step_walker(dt)
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -12.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("stair_foot_treaty") and (zones["stair_foot_treaty"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["stair_foot_treaty"] as Node3D).get_meta("exterior_scenery") as Node3D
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
				sky.env.tonemap_exposure = 1.05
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
	var zid := str(j.get("zone", "count_wall_temple"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.18))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 84.0))
	if sky != null and sky.env != null:
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Lightwall Half-Underground Glaziers' Temple", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	_animate_rigs(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var mode_s := "SHADOW-VOTE ASSEMBLY" if bool(sim.call("is_shadow_vote_time")) else ("TIMETABLE LITURGY" if bool(sim.call("is_liturgy_time")) else "Band 1 Opal Cliff")
			_clock_lbl.text = "Lightwall Temple · %s · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str")), mode_s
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
	if job.has("hour") and sky != null:
		sky.hour = float(job["hour"])
		sky.call("_update")
	if sim != null:
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("sim_hour", job.get("hour", _opt["hour"])))
		sim.call("jump_to", d_i, hr)
		sim.call("call_shadow_vote", bool(job.get("shadow_vote", false)), true)
		sim.set("mirror_beam_active", bool(job.get("mirror_beam", false)))
		sim.set("dark_adit_unshuttered", bool(job.get("dark_adit_open", false)))
		if job.has("lamp_code_mode"):
			sim.set("lamp_code_mode", int(job["lamp_code_mode"]))
	_apply_temple_lighting()
	_apply_mirror_beam()
	_apply_lamp_code_visuals()
	_apply_dark_adit_visuals()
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
		elif str(tjob.get("hold", "")) in ["all", "goods"] and touch.get("hl") != null:
			# Synchronously warm up KHighlight so ALL nearby gadgets, chests, readables & citizens outline crisply under software llvmpipe!
			var hl_on: Node = touch.get("hl")
			var ctx_hl := KInteract.ctx(eye_feet(), -cam.global_transform.basis.z, {}, {"eye": cam.global_position, "hud": hud, "host": self})
			for _wi in 24:
				hl_on.call("step", 0.08, ctx_hl, str(tjob["hold"]))
	if _title != null:
		_title_t = 0.0; _title.modulate.a = 0.0; _subt.modulate.a = 0.0
	if _clock_lbl != null and bool(job.get("hide_ui", true)):
		_clock_lbl.visible = false
	if ui != null and bool(job.get("hide_ui", true)):
		ui.set("visible", false)
		var pill: Variant = ui.get("show_pill")
		if pill is Control:
			(pill as Control).visible = false
