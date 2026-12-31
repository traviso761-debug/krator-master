extends "res://xanadu/xa_scene_base.gd"
## THE LANDING DOCKYARDS & QUAY — "THE CATARACT QUAYS, TWIN LIGHTHOUSE PIERS & PORTAGE HEAD OF LAKE QIBLAI"
## Standalone playable Godot 4.7.2 grand waterfront & dockyard landmark on Lower Xanadu Lake
## (Lake Qiblai, datum_m = -780.48 m, Province P5 Siqarp, Af tropical climate +31 C, 1.970 atm;
## 8 zones, 34 rooms, 47 links across 6 vertical levels: -1.80 / +0.20 / +2.40 / +3.60 / +7.20 / +18.50 m).
##
## Features:
##   - Hard open-world invariants preserved (>= 52 m Qiblai Outer Wall clearance; uncut xd.river.16 & Lake Qiblai!)
##   - Animated Opal & Bullion Wharf Crane (Cross-Zone Link #1), Rotating +18.5 m Fresnel Lighthouse Beacon
##     with KLampGlow optics (Cross-Zone Link #2), Graving Drydock Sluice & Capstan Bilge-Pump draining the
##     Pump-Cellar sump to uncover Smashed Gihon Fifth Coffer #3 + event.landing_drydock_assist (Cross-Zone Link #3)!
##   - Full MakeHuman MPFB2 KratorSimCrowd (64 harbor citizens, 100% post-override outfits & clips,
##     with sculpted tropical Xanadui fallback figures in ld_folk.gd when gitignored pieces/ is absent).
##   - Live KMoney + KTrade Bonded Warehouse TradeWindow, KInventory [I], [E]/[Alt]/[Ctrl] highlights,
##     and Strict Opt-In Role-Flag Contract (KQuestFlags, core/quest/roles/landing-dockyards.json).
##
## Run:
##   godot --path godot res://landing_dockyards.tscn
##   ... -- --no-gi --day=4 --hour=10.5 --role-flag=quest.landing_harbor_manifest
##   ... -- --hour=20.2    # Dusk/Night Fresnel Lighthouse Beacon & KLampGlow Harbor!
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://landing_dockyards/ld_plan.gd")
const LdMats := preload("res://landing_dockyards/ld_mats.gd")
const LdZone := preload("res://landing_dockyards/ld_zone.gd")
const LdAudio := preload("res://landing_dockyards/ld_audio.gd")
const LdTouch := preload("res://landing_dockyards/ld_touch.gd")
const LdWords := preload("res://landing_dockyards/ld_words.gd")
const LdWares := preload("res://landing_dockyards/ld_wares.gd")
const LdSimLayer := preload("res://landing_dockyards/ld_sim_layer.gd")
const LdFolk := preload("res://landing_dockyards/ld_folk.gd")
const LdBodies := preload("res://landing_dockyards/ld_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(890.0, 1535.0)   # Lower Xanadu Lake (Lake Qiblai) tropical Rift floor!
const PRESSURE_ATM := 1.970

const BUILDERS := {
	"south_pier":         "res://landing_dockyards/ld_z_south_pier.gd",
	"lighthouse_tower":   "res://landing_dockyards/ld_z_lighthouse_tower.gd",
	"customs_escrow":     "res://landing_dockyards/ld_z_customs_escrow.gd",
	"harbour_warehouses": "res://landing_dockyards/ld_z_harbour_warehouses.gd",
	"portage_serai":      "res://landing_dockyards/ld_z_portage_serai.gd",
	"graving_drydock":    "res://landing_dockyards/ld_z_graving_drydock.gd",
	"shipwright_yards":   "res://landing_dockyards/ld_z_shipwright_yards.gd",
	"sail_cordage_loft":  "res://landing_dockyards/ld_z_sail_cordage_loft.gd",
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
var safe := Vector3(13.0, 2.5, -1.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var lamp_glow: KLampGlow = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 4, "hour": 10.5}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _trade_layer: CanvasLayer = null
var _anim_t := 0.0
var _crane_swung := false
var _beacon_on := true
var _beacon_angle := 0.45
var _drydock_drained := false
var _badgir_open := false
var _steam_open := true
var _bell_swing_t := 0.0
var _rope_spin_t := 0.0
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
	_setup_sky_and_roots(SITE_PX, PRESSURE_ATM, float(_opt["hour"]), 420.0)
	if sky != null:
		sky.day = 48.0
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://landing_dockyards/things.json"

	mats = Mats.new()
	_build_zones()
	_attach_lamp_glow()
	_build_sim()
	_init_chests()
	_apply_harbor_states(0.05)

	_setup_player_and_camera()
	SnWalker.round_foot(walker)
	cam.near = 0.08
	cam.cull_mask = 0xFFFFF
	cam.fov = 68.0
	_setup_standard_hud(_pois())
	hud = PROMPT.new()
	add_child(hud)
	_setup_overlays()

	audio = LdAudio.new()
	audio.name = "LdAudio"
	add_child(audio)

	touch = LdTouch.new()
	touch.name = "LdTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("landing_dockyards", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(13.0, 2.5, -1.0)
	var start_yaw := -PI * 0.5   # Faces East (+X) straight down the Monumental South Pier toward Crane & Lighthouse!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Tropical Xanadu Dockyard fallback (pieces/ absent)"
	print("LANDING DOCKYARDS & QUAY READY in %d ms (zones=%d, citizens=%d, lamp_glow=%s, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0,
		str(lamp_glow != null), c_mode
	])


func height_at(x: float, z: float) -> float:
	if x >= 24.0 and z <= 4.0 and z >= -10.0:
		return 3.6
	if x >= -38.0 and x <= -20.0 and z >= -10.0 and z <= 14.0:
		return -1.8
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
	LdMats.add_all(mats)
	LdWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("LANDING DOCKYARDS %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = LdZone.new()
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
	# Set directional tropical Rift sunlight onto open-sky waterfront zones + exterior scenery + crowd!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + ORDER.find("south_pier"))) \
			| (1 << (1 + ORDER.find("lighthouse_tower"))) \
			| (1 << (1 + ORDER.find("portage_serai"))) \
			| (1 << (1 + ORDER.find("graving_drydock"))) \
			| (1 << (1 + ORDER.find("harbour_warehouses"))) \
			| (1 << (1 + ORDER.find("sail_cordage_loft"))) \
			| (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask


func _attach_lamp_glow() -> void:
	var heads := [
		Vector3(18.0,  6.2, -8.8), Vector3(25.5,  7.4,  2.8),
		Vector3(36.0,  7.4,  2.8), Vector3(46.5,  7.4,  2.8),
		Vector3(58.0, 21.2, -3.0), Vector3(58.0, 21.2, -54.0),
		Vector3(15.0,  6.1,  8.0), Vector3(32.0,  6.2, 24.0),
		Vector3(-16.0, 6.2,  2.0), Vector3(23.6,  1.4, -12.3),
	]
	lamp_glow = KLampGlow.attach(town_root, heads)


func _build_sim() -> void:
	sim = LdSimLayer.new()
	sim.name = "LdSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and LdBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "LdCrowd"
		crowd.set("spawn_specs", LdBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 135.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = LdFolk.new()
	folk.name = "LdFolk"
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
	env.glow_bloom = 0.14
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0020   # Tropical Af humid Rift-floor river mist!
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["South Breakwater Pier & Bullion Wharf Crane", Vector3(26.5, 3.7, -2.5), -90.0],
		["South Pierhead Lighthouse Fresnel Belfry (+18.5 m)", Vector3(54.2, 18.6, 1.4), -135.0],
		["Lower Quay Contraband Stair & Under-Pier Arches (+0.2 m)", Vector3(24.5, 0.3, -11.4), -90.0],
		["Badgir-Cooled Harbor Customs & Assay Balance", Vector3(15.0, 2.5, 13.5), 180.0],
		["Locked Manifest Vault & Gihon Strongroom", Vector3(20.0, 2.5, 30.2), 180.0],
		["Bonded Harbour Warehouses & Trade Counter", Vector3(1.0, 2.5, 8.5), 180.0],
		["Waterfront Serai & Boatmen's Taproom", Vector3(42.5, 2.5, 14.0), -90.0],
		["22 km Rift Portage Ox-Wagon Corrals & Forge", Vector3(36.0, 2.5, 36.2), -145.0],
		["Sunk Graving Drydock (-1.8 m) & 18 m Barge Hull", Vector3(-23.2, -1.7, 9.5), 18.0],
		["Shipwright Slipway, Pitch Kettle & Steam-Box", Vector3(-35.5, 2.5, 24.5), -65.0],
		["Upper Sail-Making Loft, 44 m Rope-Walk & Chart Room (+7.2 m)", Vector3(-25.5, 7.3, 33.0), -90.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	for p: Array in [
		["ld_t_day",  "Jump to Tarsde Bullion Arrival (10:30 · Tropical Sun)", "1", 4, 10.5],
		["ld_t_dusk", "Jump to Sa'arde Twilight Lighthouse Beacon (20:15)",    "2", 6, 20.25],
		["ld_t_morn", "Jump to Mande Timbar Timber Unloading (09:00)",         "3", 1,  9.0],
	]:
		var d_i := int(p[3]); var h_f := float(p[4]); var lbl := str(p[1])
		ui.call("register_shortcut", str(p[0]), "Harbour Schedule & Light", lbl, str(p[2]), KEY_NONE, func() -> void:
			if sky != null:
				sky.hour = h_f
				sky.call("_update")
			if sim != null:
				sim.call("jump_to", d_i, h_f)
			_apply_harbor_states(0.05)
			toast("Harbour Clock", lbl, 4.0), false, false)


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
	_subt.modulate = Color(0.72, 0.92, 0.96, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.78, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in LdWares.CHESTS:
		var spec: Dictionary = LdWares.CHESTS[cid]
		var inv := KInventory.new(28.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "south_pier"


func _room_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["id"])
	return ""


func _is_night_hour() -> bool:
	var h := float(sky.hour) if sky != null else float(_opt["hour"])
	return h >= 18.5 or h < 5.5


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.16))
		var p_eye := cam.global_position if cam != null else safe
		var rid := _room_at(p_eye)
		if rid in ["under_pier_arches", "pier_sluice_vault", "drydock_pump_cellar", "treasury_manifest_vault", "boatmens_taproom"]:
			is_out = false
			sk = 0.08
		elif rid == "lighthouse_lantern_belfry":
			is_out = true
			sk = 0.96
		var night_k := 1.0 if _is_night_hour() else 0.0
		sky.env.ambient_light_sky_contribution = lerpf(0.84 if is_out else minf(0.16, sk * 0.72), 0.14, night_k)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.18, 0.22, 0.24)) as Color).lerp(Color(0.08, 0.11, 0.16), 0.42 + night_k * 0.44)
		sky.env.ambient_light_energy = lerpf(0.86 if is_out else (0.14 if sk < 0.15 else 0.24), 0.22, night_k)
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
	var n: Dictionary = LdWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "The Landing Dockyards stores.",
			"sealed": false,
		})


# ==============================================================================
# LIVE ANIMATED HARBOR MECHANICS (CRANE, FRESNEL BEACON, DRYDOCK SUMP, BARGES!)
# ==============================================================================

func _apply_harbor_states(dt: float) -> void:
	_anim_t += dt
	# 1. Zone I: Animated Opal & Bullion Wharf Crane (Cross-Zone Link #1) + Sailing Lake Barges!
	if zones.has("south_pier"):
		var sp: Node3D = zones["south_pier"]
		if sp.has_meta("crane_rig"):
			var cr: Dictionary = sp.get_meta("crane_rig")
			var piv: Node3D = cr["pivot"]
			var tgt_yaw := -0.78 if _crane_swung else 0.0
			piv.rotation.y = lerpf(piv.rotation.y, tgt_yaw, minf(1.0, dt * 2.5))
			var load_n: Node3D = cr["load"]
			load_n.position.y = lerpf(load_n.position.y, -3.45 if _crane_swung else -4.85, minf(1.0, dt * 2.5))
			load_n.rotation.z = sin(_anim_t * 1.4) * 0.025
		if sp.has_meta("sailing_barges"):
			var sb: Array = sp.get_meta("sailing_barges")
			for bi in sb.size():
				var b: Node3D = sb[bi]
				b.position.y = sin(_anim_t * 1.3 + float(bi) * 2.1) * 0.06
		if sp.has_meta("flag_rig") and sim != null:
			var fr: Dictionary = sp.get_meta("flag_rig")
			var sm := int(sim.get("signal_mode"))
			var f_key := "ld.teal.flag" if sm == 0 else ("ld.saffron" if sm == 1 else "ld.crimson")
			(fr["flag"] as MeshInstance3D).material_override = mats.call("mat", f_key) as Material
		if sp.has_meta("north_beacon_glow"):
			var ng: MeshInstance3D = sp.get_meta("north_beacon_glow")
			ng.visible = _beacon_on

	# 1b. Night-time pier lamp boost so dusk/night quay glows warmly over dark Lake Qiblai!
	var true_night := (sky != null and (float(sky.hour) >= 19.6 or float(sky.hour) <= 5.2))
	if zones.has("south_pier"):
		var sp2: Node3D = zones["south_pier"]
		if sp2.has_meta("pier_lamps"):
			var pl_arr: Array = sp2.get_meta("pier_lamps")
			var mult := 2.05 if true_night else 1.0
			for pl_d: Dictionary in pl_arr:
				(pl_d["light"] as OmniLight3D).light_energy = float(pl_d["base"]) * mult

	# 2. Zone II: Rotating +18.5 m Fresnel Oil-Beacon Lens (Cross-Zone Link #2 — volumetric beam strictly night-only!)
	if zones.has("lighthouse_tower"):
		var lt: Node3D = zones["lighthouse_tower"]
		if lt.has_meta("beacon_rig"):
			var br: Dictionary = lt.get_meta("beacon_rig")
			if _beacon_on and _batch_jobs.is_empty():
				_beacon_angle += dt * 0.62
			elif not _batch_jobs.is_empty():
				_beacon_angle = 0.52   # Sweeping dramatically across Lake Qiblai & Twin North Pier!
			(br["rotor"] as Node3D).rotation.y = _beacon_angle
			var night_boost := 1.65 if true_night else 0.78
			var lmat: StandardMaterial3D = br["lens_mat"]
			lmat.emission_energy_multiplier = (4.8 * night_boost) if _beacon_on else 0.20
			var bmat: Variant = br["beam_mat"]
			if bmat is ShaderMaterial:
				(bmat as ShaderMaterial).set_shader_parameter("beam_alpha", 0.36 if (_beacon_on and true_night) else 0.0)
			for bm: MeshInstance3D in (br["beams"] as Array):
				bm.visible = _beacon_on and true_night

	# 3. Zone III: Badgir Louver Angle
	if zones.has("customs_escrow"):
		var ce: Node3D = zones["customs_escrow"]
		if ce.has_meta("badgir_louvers"):
			for lv: Node3D in (ce.get_meta("badgir_louvers") as Array):
				lv.rotation.x = 0.0 if _badgir_open else 0.22

	# 4. Zone V: Dispatch Bell Swing
	if _bell_swing_t > 0.0 and zones.has("portage_serai"):
		_bell_swing_t = maxf(0.0, _bell_swing_t - dt)
		var ps: Node3D = zones["portage_serai"]
		if ps.has_meta("dispatch_bell"):
			(ps.get_meta("dispatch_bell") as Node3D).rotation.z = sin(_bell_swing_t * 11.0) * 0.36 * minf(1.0, _bell_swing_t)

	# 5. Zone VI: Drydock Capstan & Sump Water Height (Cross-Zone Link #3!)
	if zones.has("graving_drydock"):
		var gd: Node3D = zones["graving_drydock"]
		if gd.has_meta("drydock_pump_rig"):
			var pr: Dictionary = gd.get_meta("drydock_pump_rig")
			var cap: Node3D = pr["capstan"]
			var sump_w: Node3D = pr["sump_water"]
			if _drydock_drained:
				cap.rotation.y += dt * 0.8
				sump_w.position.y = lerpf(sump_w.position.y, -1.792, minf(1.0, dt * 3.0))
			else:
				sump_w.position.y = lerpf(sump_w.position.y, -1.32, minf(1.0, dt * 3.0))

	# 6. Zone VII: Plank Steam-Box Steam Puffs
	if zones.has("shipwright_yards"):
		var sw: Node3D = zones["shipwright_yards"]
		if sw.has_meta("steam_box_rig"):
			var puffs: Node3D = (sw.get_meta("steam_box_rig") as Dictionary)["puffs"]
			puffs.visible = _steam_open
			if _steam_open:
				puffs.position.y = 4.25 + sin(_anim_t * 2.4) * 0.12

	# 7. Zone VIII: Rope-Walk Twisting Jack Spin
	if _rope_spin_t > 0.0 and zones.has("sail_cordage_loft"):
		_rope_spin_t = maxf(0.0, _rope_spin_t - dt)
		var sl: Node3D = zones["sail_cordage_loft"]
		if sl.has_meta("rope_walk_rig"):
			((sl.get_meta("rope_walk_rig") as Dictionary)["crank"] as Node3D).rotation.x += dt * 6.5


# ==============================================================================
# ALL 18+ PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKAGES & ROLE-GATED INTERACTIONS!
# ==============================================================================

## CROSS-ZONE LINK #1: Opal & Bullion Wharf Crane Winch -> swings Gihon Fifth Coffer #1 over pier hand-truck!
func action_operate_crane() -> void:
	_crane_swung = not _crane_swung
	flags["crane_operated"] = true
	if sim != null:
		sim.set("crane_active", _crane_swung)
	sound("crane", Vector3(34.0, 5.5, -6.4), 1.0)
	var state_s := "The iron-banded boom groans around on its bronze race, hoisting the strapped Sultan's Fifth coffer clean off the Gihon barge deck and suspending it over the Customs hand-truck as the musketeer escorts step forward!" if _crane_swung else "You ease the iron brake pawl, swinging the heavy timber derrick smoothly back out over Berth Two's moored Gihon bullion barge."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Opal & Bullion Wharf Derrick", state_s)


func action_haul_capstan() -> void:
	flags["capstan_hauled"] = true
	sound("capstan", Vector3(47.6, 4.5, -6.8), 0.90)
	note("mooring_capstan")


func action_cycle_signal_flags() -> void:
	flags["flags_hoisted"] = true
	if sim != null:
		sim.set("signal_mode", (int(sim.get("signal_mode")) + 1) % 3)
	_apply_harbor_states(0.05)
	sound("rope", Vector3(10.5, 4.5, -7.8), 0.85)
	var modes := [
		"Turquoise Clear-Berth Pennant (open harbour approach)",
		"Saffron Bullion-Escort Pennant (armed Gihon convoy priority)",
		"Crimson Monsoon-Surge Pennant (cataract flood warning)",
	]
	var sm := int(sim.get("signal_mode")) if sim != null else 0
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Harbour Entry Signal-Flag Mast",
			"You haul the braided halyard taut, raising the %s high above the South Pier root." % modes[sm])


## CROSS-ZONE LINK #2: South Pierhead Lighthouse Fresnel Oil-Beacon Lens -> sweeps Lake Qiblai & signals North Pier!
func action_toggle_beacon() -> void:
	_beacon_on = not _beacon_on
	flags["beacon_rotated"] = true
	if sim != null:
		sim.set("beacon_lit", _beacon_on)
	_apply_harbor_states(0.05)
	sound("beacon", Vector3(58.0, 20.5, -3.0), 1.0)
	var body := "You wind the clockwork brass drum and trim the Qiblai mineral-oil wicks. The concentric Tungang-glass Fresnel lens blazes golden-amber, sweeping its broad beam across Lake Qiblai and answering the twin North Pierhead Lighthouse across the cataract channel!" if _beacon_on else "You shutter the brass hoods around the Fresnel drum, banking the oil wicks low while the clockwork brake locks the mirror carriage."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "South Pierhead Fresnel Oil-Beacon Lens (+18.5 m)", body)


## ROLE-FLAG GATED: landing.contraband_quay_whisper!
func action_inspect_smuggler_lantern() -> void:
	flags["smuggler_lantern_seen"] = true
	sound("coin", Vector3(23.6, 1.1, -12.3), 0.70)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "landing.contraband_quay_whisper"))
	var n := LdWords.note("smuggler_lantern")
	var extra := "\n\n[Coded Lower-Quay Signal Recognized] Clicking the brass shutter twice behind the blue glass draws a low whistle from beneath the second stone arch — the covert crate handover and night skiff passage are ready whenever the lighthouse beam swings past the North Pier." if unlocked else "\n\nAn ordinary fisherman crouching beside the stone steps glances up briefly, remarks on the lake perch catch, and goes right back to knotting his damp nets."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_use_assay_balance() -> void:
	flags["assay_used"] = true
	sound("scale", Vector3(15.0, 3.6, 21.0), 0.90)
	note("assay_balance")


func action_turn_badgir_crank() -> void:
	_badgir_open = not _badgir_open
	flags["badgir_turned"] = true
	_apply_harbor_states(0.05)
	sound("crane", Vector3(22.6, 3.4, 15.2), 0.75)
	note("badgir_crank")


## ROLE-FLAG GATED: landing.harbormaster_sealed_manifest!
func action_inspect_manifest_vault() -> void:
	flags["manifest_vault_checked"] = true
	sound("scale", Vector3(19.6, 3.5, 35.6), 0.80)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "landing.harbormaster_sealed_manifest"))
	if unlocked:
		open_chest("customs_escrow_locker")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Locked Manifest Vault — Sealed Customs Warrant Honored",
				"The chief musketeer checks your sealed harbor manifest and unbars the inner iron lectern. Inside the assay strongbox rests the countersigned bullion waybill showing a four-ounce discrepancy on Tarsde's Strongwall ingot crate — and charter clearance for a private night launch.")
	else:
		var n := LdWords.note("manifest_vault")
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + "\n\nThe inner manifest strongbox stays iron-bolted; without a sealed harbor customs warrant, visitors may look only through the heavy treasury bars.")


func action_read_customs_desk() -> void:
	flags["customs_desk_read"] = true
	sound("coin", Vector3(10.6, 3.4, 14.4), 0.60)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "landing.harbormaster_sealed_manifest"))
	var n := LdWords.note("customs_desk")
	var extra := "\n\n[Sealed Manifest Audit Active] Beside the public ferry tallies lies the Harbormaster's private slipway audit sheet flagging unusual night departures from the west drydock cove." if unlocked else "\n\nPublic Lake Qiblai passenger schedules list daily departures for the Alph hamlets and Gihon at standard tariff."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## HERO GADGET #9: Live KMoney + KTrade Bonded Harbour Board Trade Window!
func action_open_harbour_trade() -> void:
	flags["harbour_trade_opened"] = true
	sound("coin", Vector3(2.8, 3.5, 14.6), 0.85)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		note("warehouse_trade")
		return
	_close_trade()
	_trade_layer = CanvasLayer.new()
	_trade_layer.layer = 36
	add_child(_trade_layer)
	var tw: PanelContainer = TradeWindow.new()
	tw.position = Vector2(140, 80)
	_trade_layer.add_child(tw)
	var pinv: RefCounted = touch.get("inv") if (touch != null and touch.get("inv") != null) else sim.call("get_player_inv")
	tw.call("bind", sim.get("money"), sim.get("harbour_shop"), pinv, "player_purse")
	tw.connect("closed", Callable(self, "_close_trade"))
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_trade() -> void:
	if _trade_layer != null and is_instance_valid(_trade_layer):
		_trade_layer.queue_free()
	_trade_layer = null


func action_inspect_oil_manifold() -> void:
	flags["oil_manifold_checked"] = true
	sound("sluice", Vector3(2.0, 3.4, 35.4), 0.70)
	note("oil_manifold")


func action_ring_dispatch_bell() -> void:
	flags["dispatch_bell_rung"] = true
	_bell_swing_t = 3.2
	sound("bell", Vector3(28.0, 4.6, 24.0), 1.0)
	note("dispatch_bell")


func action_inspect_wagon_forge() -> void:
	flags["wagon_forge_inspected"] = true
	sound("forge", Vector3(50.4, 3.4, 39.2), 0.90)
	note("wagon_forge")


## CROSS-ZONE LINK #3: Graving Drydock Capstan Bilge-Pump -> Drains Pump-Cellar Sump,
## exposes Smashed Gihon Fifth Coffer #3 AND grants event.landing_drydock_assist in KQuestFlags!
func action_pump_drydock() -> void:
	_drydock_drained = true
	flags["drydock_pumped"] = true
	if sim != null:
		sim.call("set_drydock_drained", true)
	_apply_harbor_states(0.1)
	sound("sluice", Vector3(-41.0, 3.4, 2.0), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Graving Drydock Sluice & Capstan Bilge-Pump",
			"You lean into the oak capstan bars, driving the twin copper bilge pistons round! Dark lake seepage gushes out the timber discharge chute while the sump floor inside the under-rim Pump-Cellar drops dry — uncovering a pried-open Sultan's Fifth coffer shoved behind fresh Timbar planks down below!")


func action_caulk_barge_hull() -> void:
	flags["barge_caulked"] = true
	sound("mallet", Vector3(-24.2, -0.5, 1.4), 0.95)
	note("barge_hull")


func action_inspect_sump_coffer() -> void:
	flags["sump_coffer_opened"] = true
	if _drydock_drained:
		open_chest("drydock_sump_coffer")
		note("sump_coffer")
	else:
		sound("sluice", Vector3(-41.8, -1.1, 0.8), 0.70)
		if touch != null and touch.get("rd") != null:
			(touch.get("rd") as Node).call("observe", "Flooded Bilge Sump Behind Timbar Planks",
				"Knee-deep dark bilge water fills the north end of the pump-cellar, half-hiding an iron-strapped wooden chest wedged behind fresh planking. Cranking the Capstan Bilge-Pump up on the West Rim above will drain this sump completely dry.")


func action_open_steam_box() -> void:
	_steam_open = not _steam_open
	flags["steam_box_used"] = true
	_apply_harbor_states(0.05)
	sound("steam", Vector3(-41.2, 3.6, 28.6), 0.95)
	note("steam_box")


func action_stir_pitch_kettle() -> void:
	flags["pitch_stirred"] = true
	sound("pitch", Vector3(-40.8, 3.6, 20.5), 0.90)
	note("pitch_kettle")


func action_inspect_slipway() -> void:
	flags["slipway_inspected"] = true
	open_chest("shipwright_tool_chest")
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "landing.shipwright_keel_council"))
	var n := LdWords.note("launch_slipway")
	var extra := "\n\n[Shipwright Keel Council Active] The Master Shipwright beckons you over the keel drawings, offering a full third off pine-pitch hull resin and confirming the pried-open Fifth Coffer's three-claw mark belongs to lake-edge informants." if unlocked else ""
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


func action_twist_rope() -> void:
	flags["rope_twisted"] = true
	_rope_spin_t = 3.5
	sound("rope", Vector3(-22.2, 8.6, 33.0), 0.90)
	note("rope_walk_jack")


func action_read_chart_table() -> void:
	flags["chart_table_read"] = true
	sound("scale", Vector3(-19.0, 8.4, 22.8), 0.70)
	note("chart_table")


func action_inspect_sail_loft() -> void:
	flags["sail_loft_inspected"] = true
	open_chest("sail_loft_locker")
	note("lateen_sail")


func _unhandled_input(ev: InputEvent) -> void:
	if _trade_layer != null and ev is InputEventKey and (ev as InputEventKey).pressed and (ev as InputEventKey).keycode == KEY_ESCAPE:
		_close_trade()
		get_viewport().set_input_as_handled()
		return
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	var modal := (_trade_layer != null)
	if touch != null and touch.get("bag") != null:
		var bw: Variant = (touch.get("bag") as Node).get("win")
		if bw is Control and (bw as Control).visible:
			modal = true
	if not modal:
		_physics_step_walker(dt)
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -4.0:
			safe = walker.global_position


## Orthographic architectural section-cut camera supporting:
##   - "ew_south": E-W Pier / Lighthouse / Drydock / Customs cut at z = c[2], looking South (+Z)!
##   - "ns_west":  N-S Drydock / Shipwright Yard / Upper Sail Loft cut at x = c[0], looking West (-X)!
##   - "cross":    E-W cut looking North (-Z), "long": N-S cut looking East (+X), "plan": top-down!
func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	if zones.has("south_pier") and (zones["south_pier"] as Node3D).has_meta("exterior_scenery"):
		sc_node = (zones["south_pier"] as Node3D).get_meta("exterior_scenery") as Node3D
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
		if was:
			var prev_fog := bool(_cut.get("fog0", true))
			_cut = {}
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = float(_cam0[0])
			cam.far = float(_cam0[1])
			if sky != null and sky.env != null:
				sky.env.fog_enabled = prev_fog
				sky.env.volumetric_fog_enabled = true
				sky.env.glow_enabled = true
		return
	if sc_node != null:
		sc_node.visible = false
	var fog0 := bool(_cut.get("fog0", sky.env.fog_enabled if (sky != null and sky.env != null) else true))
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	var b: Basis = {
		"plan":     Basis(Vector3( 0, 0, -1), Vector3(-1, 0, 0), Vector3( 0, 1,  0)),
		"long":     Basis(Vector3( 0, 0, -1), Vector3( 0, 1, 0), Vector3( 1, 0,  0)),
		"ns_west":  Basis(Vector3( 0, 0,  1), Vector3( 0, 1, 0), Vector3(-1, 0,  0)),
		"cross":    Basis(Vector3( 1, 0,  0), Vector3( 0, 1, 0), Vector3( 0, 0,  1)),
		"ew_south": Basis(Vector3(-1, 0,  0), Vector3( 0, 1, 0), Vector3( 0, 0, -1)),
	}[j["cut"]]
	var zid := str(j.get("zone", "south_pier"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := 4000.0 if str(j["cut"]) == "plan" else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15)), "fog0": fog0}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 68.0))
	if sky != null and sky.env != null:
		sky.env.fog_enabled = false
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "The Landing Dockyards & Quay", extra_hud)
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
	if not _batch_jobs.is_empty() and ui != null:
		ui.visible = false
		var pill_b: Variant = ui.get("show_pill")
		if pill_b is Control:
			(pill_b as Control).visible = false
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	_apply_harbor_states(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			_clock_lbl.text = "The Landing · Lake Qiblai · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
				str(sim.call("clock_str"))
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
	if job.has("crane_swung"):
		_crane_swung = bool(job["crane_swung"])
	if job.has("beacon_on"):
		_beacon_on = bool(job["beacon_on"])
	if job.has("drydock_drained"):
		_drydock_drained = bool(job["drydock_drained"])
	if job.has("day") or job.has("sim_hour") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"]))
		var hr := float(job.get("sim_hour", job.get("hour", _opt["hour"])))
		if sim != null:
			sim.call("jump_to", d_i, hr)
	_apply_harbor_states(2.0)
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
		if touch.get("hl") != null:
			var hl_n: Node = touch.get("hl")
			if not _cut.is_empty():
				hl_n.set("focus", "")
				hl_n.call("step", 1.0, KInteract.ctx(eye_feet(), Vector3.FORWARD, {}, {"eye": cam.global_position}), "")
			elif str(tjob.get("hold", "")) != "":
				var hctx := KInteract.ctx(cam.global_position, -cam.global_transform.basis.z, {}, {"eye": cam.global_position, "host": self})
				for _wi in 28:
					hl_n.call("step", 0.05, hctx, str(tjob["hold"]))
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
