extends "res://xanadu/xa_scene_base.gd"
## SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE — "THE PRIORY OF THE UNCLOSING EYE"
## (Dayr-e Chashm-e Sekriḍ, godot/sekrid_crimson_monastery.tscn)
##
## Standalone playable Godot 4.7.2 landmark mounted onto Sekriḍ's gentle +4.0 m shore apron
## on the north shore of Lower Lake Qiblai (-780.48 m datum, 25 km north of Kirstabal at the
## mouth of Sekriḍ Ḍrāi; 8 zones, 32 rooms, 46 links across 6 vertical levels:
## -3.4 / 0.0 / +1.8 / +2.4 / +7.2 / +14.8 m).
##
## Features:
##   - Strict Unarmed Crimson Order Precinct + Askari Garrison Dispatch Post outside boundary stone!
##   - Strict 800 BP Lizardman Trophy Canon in Zone IV (ZERO iron/steel, ZERO cloth/banners,
##     ZERO drums — ONLY Shang bronze ding/halberds/bianzhong/scale-plates, nephrite bi-discs,
##     carved basalt/obsidian blades & steles, crimson/black lacquered wood & bone/carapace!)
##   - All 19+ Interactive Physical-Verb Gadgets & 3 Cross-Zone Physical Linkages:
##       Link #1: Belfry Speculum Heliograph -> Distant East Volcano Return-Flash Glint, Watch-Bell,
##                KMover Scout-Runner Dispatch & Live Goldclaw Raid Pins in -3.4 m Bearing Vault!
##       Link #2: Great Victory Prayer Wheel -> Opens High South Clerestory Louvers & Crimson
##                Sun-Shaft Beams raking straight onto the Battlefield Oath-Stone & Four-Armed Statue!
##       Link #3: Mirror-Polishing Bench -> Burnish Speculum Mirror Disc -> Seat on Cracked Rare
##                Deviser Acoustic Horn -> Golden Light-Chute Beam unlocks -3.4 m Proof Vault Compact!
##   - Real MakeHuman MPFB2 KratorSimCrowd (64 citizens, 100% verified post-override outfits & clips)
##     + sculpted sk_folk.gd fallback rigs + KQuestFlags (core/quest/roles/sekrid-crimson-monastery.json)
##     defaulting strictly to generic pilgrim mode (flags = {}) + in-world clockwise Kora completion!
##
## Run:
##   godot --path godot res://sekrid_crimson_monastery.tscn
##   ... -- --no-gi --hour=15.8 --role-flag=event.devisers_proven_ally
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://sekrid_monastery/sk_plan.gd")
const SkMats := preload("res://sekrid_monastery/sk_mats.gd")
const SkZone := preload("res://sekrid_monastery/sk_zone.gd")
const SkAudio := preload("res://sekrid_monastery/sk_audio.gd")
const SkTouch := preload("res://sekrid_monastery/sk_touch.gd")
const SkWords := preload("res://sekrid_monastery/sk_words.gd")
const SkWares := preload("res://sekrid_monastery/sk_wares.gd")
const SkSimLayer := preload("res://sekrid_monastery/sk_sim_layer.gd")
const SkFolk := preload("res://sekrid_monastery/sk_folk.gd")
const SkBodies := preload("res://sekrid_monastery/sk_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(986.0, 1588.0)
const HOUR_GOLDEN_SUN := 15.60
const HOUR_DUSK_VIGIL := 22.80
const HOUR_SUNSET_FLASH := 20.65

const BUILDERS := {
	"wadi_pilgrim_gate":     "res://sekrid_monastery/sk_z_wadi_pilgrim_gate.gd",
	"open_kora_court":       "res://sekrid_monastery/sk_z_open_kora_court.gd",
	"victory_dukhang":       "res://sekrid_monastery/sk_z_victory_dukhang.gd",
	"trophy_reliquary":      "res://sekrid_monastery/sk_z_trophy_reliquary.gd",
	"scriptorium_monastery": "res://sekrid_monastery/sk_z_scriptorium_monastery.gd",
	"heliograph_belfry":     "res://sekrid_monastery/sk_z_heliograph_belfry.gd",
	"rift_bearing_vault":    "res://sekrid_monastery/sk_z_rift_bearing_vault.gd",
	"wadi_memorial_crypt":   "res://sekrid_monastery/sk_z_wadi_memorial_crypt.gd",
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
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 5, "hour": HOUR_GOLDEN_SUN}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _wheel_burst_t := 0.0
var _louvers_open := true
var _heliograph_flash_t := 0.0
var _mirror_polished := false
var _mirror_seated := false
var _dusk_vigil := false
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
	_setup_sky_and_roots(SITE_PX, 1.76, float(_opt["hour"]), 380.0)
	if sky != null:
		sky.day = 80.0
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://sekrid_monastery/things.json"

	mats = Mats.new()
	_build_zones()
	_build_sim()
	_init_chests()
	_apply_dynamic_rig_states(0.05)

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = SkAudio.new()
	audio.name = "SkAudio"
	add_child(audio)

	touch = SkTouch.new()
	touch.name = "SkTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("sekrid_monastery", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, 0.1, 41.0)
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

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Sekriḍ Crimson fallback (pieces/ absent)"
	print("SEKRID CRIMSON MONASTERY READY in %d ms (zones=%d, citizens=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, c_mode
	])


func height_at(x: float, z: float) -> float:
	if z >= 18.0:
		return 0.0
	if z >= -12.0 and absf(x) <= 18.0:
		return 1.8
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
	SkMats.add_all(mats)
	SkWares.register(mats)
	var keys: Array = ["brass", "gilt", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("SEKRID %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = SkZone.new()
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
	# Keep tropical directional sun lighting strictly on open-sky zones, while interior wings cast real shadows onto outdoor courts!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("wadi_pilgrim_gate"))) \
			| (1 << (1 + ORDER.find("open_kora_court"))) \
			| (1 << (1 + ORDER.find("heliograph_belfry"))) \
			| (1 << 19)
		var shadow_mask := open_mask \
			| (1 << (1 + ORDER.find("victory_dukhang"))) \
			| (1 << (1 + ORDER.find("trophy_reliquary"))) \
			| (1 << (1 + ORDER.find("scriptorium_monastery")))
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = shadow_mask


func _build_sim() -> void:
	sim = SkSimLayer.new()
	sim.name = "SkSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and SkBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "SkCrowd"
		crowd.set("spawn_specs", SkBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 120.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = SkFolk.new()
	folk.name = "SkFolk"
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
	env.volumetric_fog_density = 0.0018
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Lower Lake Approach, Wadi Chorten & Crimson Pishtaq", Vector3(0.0, 0.1, 41.0), 0.0],
		["Askari Garrison Dispatch Post (Outside Unarmed Precinct)", Vector3(-20.0, 0.1, 29.0), 0.0],
		["Sunlit 16 m Rayed-Eye Open-Kora Quadrangle (+1.8 m)", Vector3(0.0, 1.9, 9.8), 0.0],
		["Great Eight-Spoked Victory Prayer Wheel (+1.8 m)", Vector3(-8.0, 1.9, -9.8), 0.0],
		["Crimson-Ochre Victory Dukhang & Battlefield Oath-Stone (+2.4 m)", Vector3(0.0, 2.5, -17.5), 0.0],
		["Victory Trophy Shrine & Shang-Bronze Reliquary (+2.4 m)", Vector3(-18.5, 2.5, -22.0), 90.0],
		["Locked Acoustic-Resonance Archive (+2.4 m)", Vector3(-24.0, 2.5, -25.0), 0.0],
		["Abbot's Tea Cloister & Speculum Mirror Workshop (+2.4 m)", Vector3(25.0, 2.5, -9.0), 0.0],
		["Monastic Kitchen & Butter-Tea Refectory (+2.4 m)", Vector3(22.0, 2.5, -31.0), 0.0],
		["Open +14.8 m Speculum Heliograph Belfry Deck", Vector3(22.0, 14.9, 11.0), -90.0],
		["Sub-Shrine Rift-Watch Scout Bearing Vault (-3.4 m)", Vector3(0.0, -3.3, 6.2), 0.0],
		["Crypt of the Fallen & Resonant Chime Cistern (-3.4 m)", Vector3(0.0, -3.3, -15.2), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	for p: Array in [
		["sk_t_gold", "Jump to Golden Monsoon Sun (Firaiḍē 15:36)", "1", 5, HOUR_GOLDEN_SUN],
		["sk_t_suns", "Jump to Sunset Heliograph Hand-Off (Sa'arḍē 20:33)", "2", 6, 20.55],
		["sk_t_dusk", "Jump to Dusk Eyes-Open Candle Vigil (Firaiḍē 22:48)", "3", 5, 22.80],
	]:
		var di := int(p[3]); var hr := float(p[4]); var lbl := str(p[1])
		ui.call("register_shortcut", str(p[0]), "Sekriḍ Monastery Watch", lbl, str(p[2]), KEY_NONE, func() -> void:
			if sky != null:
				sky.hour = hr
				sky.call("_update")
			if sim != null:
				sim.call("jump_to", di, hr)
			_apply_dynamic_rig_states(0.05)
			toast("Sekriḍ Watch", lbl, 4.0), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new()
	_title.position = Vector2(28, 76)
	_title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.98, 0.90, 0.78, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.96, 0.76, 0.42, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.98, 0.90, 0.74, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in SkWares.CHESTS:
		var spec: Dictionary = SkWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "wadi_pilgrim_gate"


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
		if rid in ["askari_dispatch_post", "badgir_rest_hospice", "belfry_signal_landing", "oxblood_narthex", "mirror_polishing_workshop", "kitchen_refectory"]:
			is_out = false
			sk = 0.06 if rid in ["askari_dispatch_post", "mirror_polishing_workshop", "kitchen_refectory"] else 0.10
		elif rid in ["kora_south_walk", "kora_west_walk", "kora_east_walk", "great_wheel_pavilion", "oath_forecourt_porch"]:
			is_out = false
			sk = 0.30
		var night_k := 1.0 if _dusk_vigil else 0.0
		var is_sub := zid in ["rift_bearing_vault", "wadi_memorial_crypt"]
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else (0.06 if is_sub else minf(0.12, sk * 0.55)), 0.0, night_k)
		var base_amb := (spec.get("fog", Color(0.18, 0.14, 0.12)) as Color)
		if is_sub:
			base_amb = Color(0.32, 0.25, 0.19)
		sky.env.ambient_light_color = base_amb.lerp(Color(0.055, 0.016, 0.014), 0.28 + night_k * 0.68)
		sky.env.ambient_light_energy = lerpf(0.82 if is_out else (0.28 if is_sub else (0.075 if sk < 0.08 else (0.11 if sk < 0.15 else 0.20))), 0.012, night_k)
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
	var n: Dictionary = SkWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.60)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Sekriḍ Crimson Monastery stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE ANIMATED RIGS & CROSS-ZONE PHYSICAL STATE SYNC
# ==============================================================================

func _apply_dynamic_rig_states(dt: float) -> void:
	var cur_h := float(sky.hour) if sky != null else float(_opt["hour"])
	_dusk_vigil = (cur_h >= 21.6 or cur_h < 6.0)

	# 1. Spin all Kora Prayer Wheels & Great Victory Wheel
	if zones.has("open_kora_court"):
		var okc: Node3D = zones["open_kora_court"]
		if okc.has_meta("prayer_wheels"):
			_wheel_burst_t = maxf(0.0, _wheel_burst_t - dt)
			var w_spd := 0.55 + (4.2 if _wheel_burst_t > 0.0 else 0.0)
			for w_v: Variant in (okc.get_meta("prayer_wheels") as Array):
				if w_v is Node3D:
					(w_v as Node3D).rotation.y += dt * w_spd

	# 2. Cross-Zone Link #2: Dukhang South Clerestory Louvers, Additive Sun-Shafts & Dusk Candlelit Chiaroscuro!
	var in_cross_cut := (not _cut.is_empty()) and str(_cut.get("kind", "")) == "cross"
	if zones.has("victory_dukhang"):
		var vd: Node3D = zones["victory_dukhang"]
		if vd.has_meta("dukhang_rig"):
			var rig: Dictionary = vd.get_meta("dukhang_rig")
			var open_sun := _louvers_open and not _dusk_vigil
			for luv: Variant in (rig["louvers"] as Array):
				if luv is Node3D:
					for ch: Node in (luv as Node3D).get_children():
						if ch is Node3D:
							(ch as Node3D).rotation.x = 1.25 if open_sun else 0.08
			var bmat: Variant = rig["beam_mat"]
			if bmat is ShaderMaterial:
				(bmat as ShaderMaterial).set_shader_parameter("u_strength", 0.42 if open_sun else 0.0)
			for bm: Variant in (rig["beams"] as Array):
				if bm is MeshInstance3D:
					var bmi := bm as MeshInstance3D
					var hide_x := in_cross_cut and bool(bmi.get_meta("hide_in_cross_cut", false))
					bmi.visible = open_sun and (not hide_x)
			var cl: OmniLight3D = rig["clerestory_lamp"]
			cl.light_color = Color(1.00, 0.72, 0.36) if open_sun else Color(1.00, 0.36, 0.12)
			cl.light_energy = 7.8 if open_sun else (0.0 if _dusk_vigil else 3.2)
			var al: OmniLight3D = rig["altar_lamp"]
			al.light_color = Color(1.00, 0.78, 0.40) if not _dusk_vigil else Color(1.00, 0.56, 0.18)
			al.light_energy = 7.6 if open_sun else (5.8 if _dusk_vigil else 5.0)
			al.omni_range = 14.0 if _dusk_vigil else 22.0
			if rig.has("narthex_lamp") and rig["narthex_lamp"] is OmniLight3D:
				var nl: OmniLight3D = rig["narthex_lamp"]
				nl.light_color = Color(1.00, 0.64, 0.26) if not _dusk_vigil else Color(1.00, 0.46, 0.14)
				nl.light_energy = 4.4 if not _dusk_vigil else 3.2
			if rig.has("oath_lamp") and rig["oath_lamp"] is OmniLight3D:
				var ol_c: OmniLight3D = rig["oath_lamp"]
				ol_c.light_color = Color(1.00, 0.78, 0.36) if open_sun else Color(1.00, 0.46, 0.14)
				ol_c.light_energy = 5.2 if open_sun else 3.4
			for vl: Variant in (rig["vigil_lamps"] as Array):
				if vl is OmniLight3D:
					var ol := vl as OmniLight3D
					ol.light_color = Color(1.00, 0.44, 0.12) if _dusk_vigil else Color(1.00, 0.58, 0.24)
					ol.light_energy = 5.8 if _dusk_vigil else 5.2
					ol.omni_range = 16.0 if _dusk_vigil else 22.0

	# 3. Cross-Zone Link #3 & Role-Flag Archive Grille (Zone IV trophy_reliquary & Zone VIII wadi_memorial_crypt!)
	var archive_unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "sekrid.deviser_acoustic_archive"))
	if zones.has("trophy_reliquary"):
		var tr: Node3D = zones["trophy_reliquary"]
		if tr.has_meta("reliquary_rig"):
			var rrig: Dictionary = tr.get_meta("reliquary_rig")
			var horn: Dictionary = rrig["horn"]
			(horn["mirror"] as Node3D).visible = _mirror_seated
			(horn["beam"] as Node3D).visible = _mirror_seated
			var grille: AnimatableBody3D = rrig["grille"]
			# Closed at x = -24.0; slides smoothly aside into reveal at x = -21.2 when proven Deviser ally!
			grille.position.x = -21.2 if archive_unlocked else -24.0
	if zones.has("wadi_memorial_crypt"):
		var wc: Node3D = zones["wadi_memorial_crypt"]
		if wc.has_meta("crypt_rig"):
			var crig: Dictionary = wc.get_meta("crypt_rig")
			(crig["vault_beam"] as Node3D).visible = _mirror_seated
			var ch_l: OmniLight3D = crig["chute_lamp"]
			ch_l.light_energy = 10.5 if _mirror_seated else 2.2

	# 4. Cross-Zone Link #1: Belfry Heliograph Shutter Flash, Horizon Volcano Optical Glint & Bearing Vault Pins!
	# Strictly visible ONLY when flashing (fixes P0-5 stray daylight flash beam in Shot 01!)
	_heliograph_flash_t = maxf(0.0, _heliograph_flash_t - dt)
	var flashing := (_heliograph_flash_t > 0.0) or (not _batch_jobs.is_empty() and bool(flags.get("heliograph_flashed", false)))
	if zones.has("heliograph_belfry"):
		var hb: Node3D = zones["heliograph_belfry"]
		if hb.has_meta("belfry_rig"):
			var brig: Dictionary = hb.get_meta("belfry_rig")
			var r1: Dictionary = brig["rig1"]
			var f1: MeshInstance3D = r1["flash"]
			var fm1: Variant = r1["flash_mat"]
			f1.visible = flashing
			if fm1 is ShaderMaterial:
				(fm1 as ShaderMaterial).set_shader_parameter("u_strength", 1.85 if flashing else 0.0)
			if r1.has("mir_mat") and r1["mir_mat"] is StandardMaterial3D:
				(r1["mir_mat"] as StandardMaterial3D).emission_energy_multiplier = 2.6 if flashing else 0.35
			var r2: Dictionary = brig["rig2"]
			(r2["flash"] as MeshInstance3D).visible = false
	if zones.has("wadi_pilgrim_gate"):
		var wg: Node3D = zones["wadi_pilgrim_gate"]
		if wg.has_meta("volcano_return_glint"):
			var vg: Dictionary = wg.get_meta("volcano_return_glint")
			(vg["mesh"] as Node3D).visible = flashing
			var vm: Variant = vg["mat"]
			if vm is ShaderMaterial:
				(vm as ShaderMaterial).set_shader_parameter("u_strength", 2.4 if flashing else 0.0)
			elif vm is StandardMaterial3D:
				(vm as StandardMaterial3D).emission_energy_multiplier = 6.8 if flashing else 0.0
	if zones.has("rift_bearing_vault"):
		var rb: Node3D = zones["rift_bearing_vault"]
		if rb.has_meta("bearing_rig"):
			var br: Dictionary = rb.get_meta("bearing_rig")
			var pmat: StandardMaterial3D = br["pin_mat"]
			pmat.emission_energy_multiplier = 3.2 if bool(flags.get("heliograph_flashed", false)) else 1.2

	# 5. Spin Mirror-Polishing Bench Wheel gently
	if zones.has("scriptorium_monastery"):
		var sm: Node3D = zones["scriptorium_monastery"]
		if sm.has_meta("polish_wheel"):
			(sm.get_meta("polish_wheel") as Node3D).rotation.y += dt * (4.5 if _mirror_polished else 1.2)


# ==============================================================================
# ALL 19+ INTERACTIVE PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKAGES & ROLE GATES!
# ==============================================================================

func action_draw_wadi_water() -> void:
	flags["drew_wadi_water"] = true
	sound("pour", Vector3(-10.2, 1.2, 39.0), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sk_cataract_water", 1)
	note("wadi_chorten")


## ROLE-FLAG GATED: sekrid.garrison_messenger_exchange (quest.strongbow_messenger)!
func action_inspect_askari_post() -> void:
	flags["inspected_askari_post"] = true
	sound("coin", Vector3(-20.0, 1.1, 22.4), 0.65)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "sekrid.garrison_messenger_exchange"))
	var n := SkWords.note("askari_post")
	var extra := "\n\n[Strongbow Sworn Messenger Seal Verified] The garrison riders spread their border tally across the lectern: Goldclaw raiding bands are striking bullion trains during the four-hour twilight gap after Sekriḍ's final sunset mirror flash." if unlocked else "\n\nThe two Gihon and Kirstabal askari riders incline their heads respectfully beside the boundary stone — no steel crosses into the monastery precinct."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## CROSS-ZONE LINK #2: Great Eight-Spoked Victory Prayer Wheel -> Opens Dukhang South Clerestory Louvers!
func action_turn_great_wheel() -> void:
	flags["great_wheel_turned"] = true
	_louvers_open = not _louvers_open if bool(flags.get("_wheel_toggled_once", false)) else true
	flags["_wheel_toggled_once"] = true
	_wheel_burst_t = 4.5
	_apply_dynamic_rig_states(0.05)
	sound("wheel", Vector3(-8.0, 3.2, -14.0), 1.0)
	var state_s := "High above the Victory Dukhang, the heavy monsoon-teak clerestory louvers crank wide open — pouring blazing shafts of crimson-tinted tropical sunlight straight across the split Battlefield Oath-Stone and the Four-Armed Flashing Eye Statue's raised mirrors!" if _louvers_open else "The bronze drum slows and the overhead south clerestory louvers settle back into cool monsoon shade."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Great Eight-Spoked Victory Prayer Wheel", state_s)


func action_use_ablution_fountain() -> void:
	flags["used_ablution"] = true
	sound("water", Vector3(0.0, 2.4, 0.0), 0.78)
	note("ablution_fountain")


func action_spin_kora_wheels() -> void:
	flags["spun_kora_wheels"] = true
	_wheel_burst_t = 3.5
	sound("wheel", eye_feet() + Vector3(0, 1.2, 0), 0.85)
	note("rayed_eye_mandala")


## Grants event.sekrid_kora_completed when player completes the unarmed clockwise Rayed-Eye Kora!
func action_advance_kora_circuit() -> void:
	flags["walked_kora_court"] = true
	if sim != null:
		sim.call("complete_kora_circuit")
	sound("chime", Vector3(0.0, 2.6, 0.0), 0.85)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Unarmed Eyes-Open Kora Circuit Completed",
			"You complete the full clockwise pilgrimage around the sixteen-metre Rayed-Eye Mandala without weapons, keeping your eyes open toward the Strongbow Scarp as the Order of the Flashing Eye teaches. The Prior-Abbot will now welcome you into the dawn-to-dusk Oath-Stone Vigil.")


func action_touch_oath_stone() -> void:
	flags["touched_oath_stone"] = true
	sound("longhorn", Vector3(0.0, 3.6, -22.0), 0.95)
	note("oath_stone")


func action_offer_eye_disc() -> void:
	flags["offered_eye_disc"] = true
	sound("coin", Vector3(0.0, 3.6, -32.4), 0.80)
	if sim != null and sim.get("money") != null:
		(sim.get("money") as RefCounted).call("exchange", "player_purse", "sekrid_pilgrim_alms", 1000, "Copper eye-disc alms offering before Four-Armed Statue")
	note("flashing_eye_statue")


func action_read_fallen_wall() -> void:
	flags["read_fallen_wall"] = true
	sound("chime", Vector3(-12.2, 3.8, -27.2), 0.65)
	note("wall_of_the_fallen")


func action_inspect_shang_bronze() -> void:
	flags["inspected_shang_bronze"] = true
	sound("chime", Vector3(-29.5, 3.6, -22.0), 0.85)
	note("shang_bronze_case")


func action_inspect_lacquer_nephrite() -> void:
	flags["inspected_lacquer_nephrite"] = true
	sound("chime", Vector3(-26.0, 3.6, -25.8), 0.72)
	note("lacquer_nephrite_case")


## ROLE-FLAG GATED: sekrid.deviser_acoustic_archive (event.devisers_proven_ally)!
func action_use_archive_grille() -> void:
	flags["inspected_archive_grille"] = true
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "sekrid.deviser_acoustic_archive"))
	sound("chime", Vector3(-24.0, 3.6, -28.0), 0.80)
	if unlocked:
		flags["archive_entered"] = true
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Acoustic-Resonance Archive Unsealed (Rare Devisers Ally)",
				"The cast-bronze lattice slides cleanly aside for a proven ally of the Rare Devisers. Inside, engraved Shang-bronze fragments rest beside 800-year-old sonic calibration folios proving how three tuned ancient acoustic horns broke the Lizardman advance along Sekriḍ Ḍrāi.")
	else:
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Locked Cast-Bronze Acoustic-Resonance Archive",
				"The heavy bronze lattice stays shut before unsworn pilgrims. The Crimson Archivist opens these 800-year acoustic invasion annals only to proven allies of the Rare Devisers.")


## CROSS-ZONE LINK #3 (Step 1): Burnish a fresh Silver-Tin Speculum Mirror Disc on Zone V Bench!
func action_polish_speculum_mirror() -> void:
	flags["mirror_polished"] = true
	_mirror_polished = true
	sound("polish", Vector3(21.5, 3.5, -22.0), 0.92)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sk_speculum_mirror", 1)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Speculum Mirror-Polishing Bench",
			"You treadle the hardwood flywheel and burnish a freshly cast silver-tin mirror disc with crimson rouge until it shines like noon lake water. It matches the circular mirror cradle atop the Cracked Rare Deviser Brass Acoustic Horn in the Trophy Reliquary across the Dukhang.")


## CROSS-ZONE LINK #3 (Step 2): Seat Polished Speculum Mirror onto Deviser Horn -> Fires Light-Chute Beam into Zone VIII!
func action_use_deviser_horn() -> void:
	flags["inspected_deviser_horn"] = true
	if _mirror_polished or (touch != null and touch.get("inv") != null and int((touch.get("inv") as RefCounted).call("count", "sk_speculum_mirror")) > 0):
		_mirror_seated = true
		flags["mirror_seated"] = true
		flags["compact_vault_unlocked"] = true
		_apply_dynamic_rig_states(0.05)
		sound("acoustic_horn", Vector3(-21.5, 3.8, -22.0), 1.0)
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Speculum Mirror Seated — Crypt Light-Chute Awakened!",
				"The freshly burnished silver-tin disc clicks cleanly into the tarnished bronze gimbal atop the Cracked Deviser Acoustic Horn! A crisp golden sun-shaft catches the mirror and plunges straight down through the recessed floor light-chute into the -3.4 m Proof Vault below — springing the thermal bronze latch on the Abbot's Sealed 800-Year Battle & Deviser Compact!")
	else:
		sound("chime", Vector3(-21.5, 3.6, -22.0), 0.65)
		note("deviser_acoustic_horn")


func action_open_abbot_trade_chest() -> void:
	flags["opened_abbot_trade"] = true
	open_chest("abbot_dispatch_chest")


func action_drink_butter_tea() -> void:
	flags["drank_butter_tea"] = true
	sound("pour", Vector3(25.0, 3.3, -5.0), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "sk_butter_tea", 1)
	note("abbot_tea_table")


## CROSS-ZONE LINK #1: Flash 3-Pulse Speculum Heliograph -> Horizon Volcano Return Flash + Bearing Vault Update + KMover Runner!
func action_flash_volcano_heliograph() -> void:
	flags["heliograph_flashed"] = true
	_heliograph_flash_t = 10.0
	if sim != null:
		sim.call("trigger_heliograph_runner")
	_apply_dynamic_rig_states(0.05)
	sound("heliograph", Vector3(28.5, 16.2, 7.8), 1.0)
	sound("belfry_bell", Vector3(25.0, 18.2, 11.0), 0.85)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "East Volcano Head-House Speculum Heliograph Flash Sent!",
			"Three brisk shutter-clacks throw dazzling silvered sun-pulses east across the tropical basin toward the Crimson Order's volcano head house. Twelve heartbeats later, a glittering golden return flash winks unmistakably back off the caldera rim! The belfry watch-bell rings once, and a barefoot scout-runner darts downstairs to update the Goldclaw raid pins on the -3.4 m Rift-Watch Bearing Table.")


func action_flash_beacon_heliograph() -> void:
	flags["beacon_heliograph_used"] = true
	sound("heliograph", Vector3(23.0, 16.2, 15.2), 0.90)
	note("heliograph_beacon")


func action_use_spyglass() -> void:
	flags["used_spyglass"] = true
	sound("coin", Vector3(28.8, 16.2, 15.5), 0.60)
	note("crimson_spyglass")


func action_study_bearing_table() -> void:
	flags["studied_bearing_table"] = true
	sound("chime", Vector3(0.0, -2.2, 0.0), 0.72)
	var extra := "\n\n[Live Belfry Relay Logged] Fresh crimson pins glow along the eastern Strongwall bullion road following your rooftop return-flash from the East Volcano Head House!" if bool(flags.get("heliograph_flashed", false)) else ""
	var n := SkWords.note("scout_bearing_table")
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_ring_cistern_chimes() -> void:
	flags["rang_cistern_chimes"] = true
	sound("chime", Vector3(0.0, -1.6, -22.0), 0.95)
	note("chime_cistern")


func action_light_ossuary_candle() -> void:
	flags["lit_ossuary_candle"] = true
	sound("longhorn", Vector3(11.6, -2.2, -22.0), 0.70)
	note("ossuary_wall")


## CROSS-ZONE LINK #3 (Step 3): Open Abbot's Sealed 800-Year Battle & Deviser Compact Chest in Zone VIII!
func action_open_deviser_compact() -> void:
	if bool(flags.get("compact_vault_unlocked", false)) or _mirror_seated:
		flags["opened_deviser_compact"] = true
		open_chest("deviser_compact_vault")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Abbot's Sealed 800-Year Battle & Deviser Compact — Unlatched!",
				"Warmed by the crisp golden beam pouring straight down from the speculum mirror you seated on the Deviser Acoustic Horn upstairs, the bronze clasp springs open cleanly — revealing the unspoken 800-year Compact between the unarmed Crimson Order and the Rare Devisers!")
	else:
		sound("chime", Vector3(-21.5, -2.5, -22.0), 0.60)
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Sealed 800-Year Battle & Deviser Compact Chest",
				"No keyhole breaks its dark-bronze lid — only a dark bimetallic sun-latch centered directly beneath the narrow ceiling light-chute. Polishing a silver-tin mirror disc in the east workshop and seating it atop the Cracked Deviser Acoustic Horn in the Trophy Reliquary above would send a sun-beam straight down onto this clasp.")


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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -6.0:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("wadi_pilgrim_gate") and (zones["wadi_pilgrim_gate"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["wadi_pilgrim_gate"] as Node3D).get_meta("exterior_scenery") as Node3D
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
	var zid := str(j.get("zone", "victory_dukhang"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"kind": str(j["cut"]), "at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.10))}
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
	_tick_shots_and_cam(dt, "Sekriḍ Crimson Monastery & Victory Shrine", extra_hud)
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
				toast("Eyes-Open Kora Completed", "You walked the full clockwise Rayed-Eye circuit — the Abbot welcomes you to the Oath-Stone Vigil.", 5.0)
	_apply_dynamic_rig_states(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			_clock_lbl.text = "Sekriḍ Crimson Monastery · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % str(sim.call("clock_str"))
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
	if job.has("louvers_open"):
		_louvers_open = bool(job["louvers_open"])
	if job.has("mirror_seated"):
		_mirror_seated = bool(job["mirror_seated"])
		_mirror_polished = _mirror_seated
	if job.has("heliograph_flash"):
		flags["heliograph_flashed"] = bool(job["heliograph_flash"])
		_heliograph_flash_t = 10.0 if bool(job["heliograph_flash"]) else 0.0
	if job.has("archive_open") and sim != null and sim.get("quest_flags") != null:
		var qf: RefCounted = sim.get("quest_flags")
		if bool(job["archive_open"]):
			qf.call("grant_event", "event.devisers_proven_ally")
		else:
			qf.call("revoke_event", "event.devisers_proven_ally")
	if job.has("day") or job.has("sim_hour") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("sim_hour", job.get("hour", _opt["hour"])))
		if sim != null:
			sim.call("jump_to", d_i, hr)
	_apply_dynamic_rig_states(0.05)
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
		sky.env.ambient_light_color = Color(0.32, 0.28, 0.25)
		sky.env.ambient_light_energy = 0.26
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
