extends "res://xanadu/xa_scene_base.gd"
## GEOMANCER OIL CONCESSION (`LC-06`) & YUNI TRADE MISSION NEAR QIBLAI (`godot/qiblai_concession.tscn`)
## "The Black Bench & The Yellow Cloister" — Standalone Playable Godot 4.7.2 Landmark & Dual-Org Sim.
## Features:
##   - 8 walkable zones across 6 vertical levels (`-3.8 m` Blowout Cellar to `+18.0 m` 22 m Bell Tower)
##   - Independent `yuni_geomancers` & `yuni_merchants_guild` `KSimOrganization`s + `[P]` `KSimPolityHud`
##   - Live `TradeWindow` modals for BOTH the Geomancer Fuel Kiosk (20% charter discount) & Yuni A'yan Bourse
##   - 72 embodied citizens (`KMover` + `KTownWalk` + `KratorSimCrowd` MPFB2 / PBR fallback puppets).

const Plan := preload("res://qiblai_concession/qc_plan.gd")
const QcMats := preload("res://qiblai_concession/qc_mats.gd")
const QcZone := preload("res://qiblai_concession/qc_zone.gd")
const QcTouch := preload("res://qiblai_concession/qc_touch.gd")
const QcWords := preload("res://qiblai_concession/qc_words.gd")
const QcWares := preload("res://qiblai_concession/qc_wares.gd")
const QcSimLayer := preload("res://qiblai_concession/qc_sim_layer.gd")
const QcBodies := preload("res://qiblai_concession/qc_sim_bodies.gd")
const BuildGeo := preload("res://qiblai_concession/qc_build_geomancers.gd")
const BuildYuni := preload("res://qiblai_concession/qc_build_yuni.gd")
const LandmarkKit := preload("res://krator/landmark_kit.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(889.0, 1554.0)
const DAY_OF_YEAR := 162

var mats: RefCounted = null
var zones := {}
var active := ""
var rooms: Array = []
var frames := {}
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3(48.0, 4.1, 0.0)
var flags := {"pumpjack_on": true, "avenue_bus_on": true}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var polities: KSimWorldPolities = null
var polity_hud: KSimPolityHud = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": false, "day": 4, "hour": 12.0}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _batch_lock := {}
var _pump_t := 0.0


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	enable_crowd = true
	_parse_base_cli()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--zones="):
			_opt["zones"] = a.get_slice("=", 1)
		elif a == "--gi":
			_opt["gi"] = true
		elif a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--day="):
			_opt["day"] = int(a.get_slice("=", 1))
		elif a.begins_with("--hour="):
			_opt["hour"] = float(a.get_slice("=", 1))

	process_priority = 10
	_setup_sky_and_roots(SITE_PX, 2.02, float(_opt["hour"]), 320.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
	_setup_environment()

	polities = KSimWorldPolities.build_xanadu_world()
	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://qiblai_concession/things.json"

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
	_setup_org_hud()

	audio = LandmarkKit.SynthAudio.new()
	audio.name = "QcAudio"
	add_child(audio)

	touch = QcTouch.new()
	touch.name = "QcTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("qiblai_concession", func(c: Dictionary) -> Array: return touch.call("offers", c))

	var start_pos := Vector3(48.0, 4.1, 0.0)
	var start_yaw := PI * 0.5
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	print("QIBLAI CONCESSION READY in %d ms (zones=%d, citizens=%d, orgs=yuni_geomancers+yuni_merchants_guild)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0
	])


func height_at(x: float, z: float) -> float:
	if x >= 48.0 and z >= -26.0 and z <= 30.0:
		return 4.0
	if x >= -76.0 and x <= -24.0 and z >= 68.0 and z <= 100.0:
		return -3.8
	if x >= -82.0 and x <= 34.0 and z >= -100.0 and z <= -14.0:
		return -2.4
	if x >= -76.0 and x <= -24.0 and z >= 14.0 and z < 68.0:
		return 0.4
	return 0.0


func _build_zones() -> void:
	mats.call("common")
	QcMats.add_all(mats)
	QcWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("QIBLAI CONCESSION %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	var builders := {
		"threshold": Callable(BuildGeo, "build_threshold"),
		"pipeline_lane": Callable(BuildGeo, "build_pipeline_lane"),
		"refinery": Callable(BuildGeo, "build_refinery"),
		"chapterhouse": Callable(BuildGeo, "build_chapterhouse"),
		"deep_rig": Callable(BuildGeo, "build_deep_rig"),
		"yuni_cloister": Callable(BuildYuni, "build_yuni_cloister"),
		"yuni_school_bath": Callable(BuildYuni, "build_yuni_school_bath"),
		"bell_tower": Callable(BuildYuni, "build_bell_tower"),
	}
	for id: String in Plan.ORDER:
		var z := QcZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 1 + Plan.ORDER.find(id))
		interiors_root.add_child(z)
		(builders[id] as Callable).call(z)
		z.call("finish", town_root)
		zones[id] = z
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + Plan.ORDER.find("threshold"))) | (1 << (1 + Plan.ORDER.find("pipeline_lane"))) | (1 << (1 + Plan.ORDER.find("yuni_cloister"))) | (1 << (1 + Plan.ORDER.find("bell_tower"))) | (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask
		sun.light_energy = 2.55


func _build_sim() -> void:
	sim = QcSimLayer.new()
	sim.name = "QcSim"
	add_child(sim)
	sim.call("init_sim", polities)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and QcBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "QcCrowd"
		crowd.set("spawn_specs", QcBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 130.0)
		add_child(crowd)
		_mpfb_active = true
	folk = LandmarkKit.FolkRenderer.new()
	folk.name = "QcFolk"
	add_child(folk)
	folk.call("setup", sim, self, mats, QcBodies, crowd)
	folk.call("draw", 2.0, safe)


func _setup_org_hud() -> void:
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	polity_hud.world = polities
	polity_hud.settlement_id = "qiblai"
	polity_hud.governance = polities.governances.get("yuni_geomancers") as KSimGovernance
	add_child(polity_hud)
	polity_hud.focus_organization("yuni_geomancers")
	if ui != null:
		ui.call("register_shortcut", "qc_org_hud", "Organizations & Governance", "Toggle Geomancer / Yuni Mission Organization Ledger", "P", KEY_P, func() -> void:
			polity_hud.toggle_visible(), false, false)


func _setup_environment() -> void:
	if sky == null or sky.env == null:
		return
	var env: Environment = sky.env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.04
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.28
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0018
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Prismarchy Tithe Gate & Council Generator (+4.0 m)", Vector3(48.0, 4.1, 0.0), 90.0],
		["Boundary Road, Lease Obelisk & Nodding Pumpjack", Vector3(-16.0, 0.1, 0.0), 90.0],
		["Fireclay Cracking Still-House (14.5 m Retort)", Vector3(2.0, 0.1, 24.0), 180.0],
		["Geomancer Ley-Line Chapterhouse (16.0 m Oculus)", Vector3(-50.0, 0.5, 30.0), 180.0],
		["Sub-Surface Blowout Cellar & Core #47 (-3.8 m)", Vector3(-38.0, -3.7, 78.0), 90.0],
		["Yuni Parabolic Trencadis Cloister & Third Chair (-2.4 m)", Vector3(-8.0, -2.3, -32.0), 0.0],
		["Convocation Gate-Capital School & Oil-Free Dynamo", Vector3(-54.0, -2.3, -28.0), 90.0],
		["22 m Sankore-Gaudi Bell & Heliograph Belfry (+17.6 m)", Vector3(-6.8, 17.7, -83.0), 0.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -4.0})
	return out


func _setup_overlays() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 12
	add_child(cl)
	_title = Label.new(); _title.position = Vector2(28, 76); _title.add_theme_font_size_override("font_size", 24); _title.modulate = Color(0.96, 0.90, 0.76, 0.0); cl.add_child(_title)
	_subt = Label.new(); _subt.position = Vector2(28, 108); _subt.add_theme_font_size_override("font_size", 14); _subt.modulate = Color(0.68, 0.88, 0.84, 0.0); cl.add_child(_subt)
	_clock_lbl = Label.new(); _clock_lbl.position = Vector2(28, 22); _clock_lbl.add_theme_font_size_override("font_size", 15); _clock_lbl.modulate = Color(0.95, 0.90, 0.72, 0.92); cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in QcWares.CHESTS:
		var spec: Dictionary = QcWares.CHESTS[cid]
		var inv := KInventory.new(20.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "threshold"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.12))
		sky.env.ambient_light_sky_contribution = 0.88 if is_out else minf(0.18, sk)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.2, 0.2, 0.2)) as Color)
		sky.env.ambient_light_energy = 0.85 if is_out else 0.24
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
	var n: Dictionary = QcWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func _speak(who: Dictionary) -> void:
	sound("stone", eye_feet() + Vector3(0, 1.2, 0), 0.45)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(who.get("says", "")), str(who.get("body", "")))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("stone", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Inspected under Qiblai's LC-06 West-Bench warrant.", "sealed": false,
		})


func action_sound_tithe() -> void:
	flags["tithe_sounded"] = true
	sound("coin", Vector3(68.0, 5.2, -16.5), 0.9)
	if sim != null:
		sim.call("settle_weekly_oil_tithe")
	note("dipstick_meter")


func action_generator_bus() -> void:
	flags["avenue_bus_on"] = not bool(flags.get("avenue_bus_on", true))
	sound("arc", Vector3(61.5, 5.3, 21.5), 1.0)
	var on := bool(flags["avenue_bus_on"])
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Council Generator Main Avenue Bus-Switch",
			"You throw the heavy copper knife-switch closed! The Ancient dynamo core pitches up to a crisp sixty-cycle thrum, and the catenary arc-lamps marching east into Qiblai's West Gate flare bright blue-white!" if on else
			"You pull the avenue breaker open; the overhead arc-sconces dim to banked amber filaments.")


func action_toggle_pumpjack() -> void:
	flags["pumpjack_on"] = not bool(flags.get("pumpjack_on", true))
	sound("gate", Vector3(-68.0, 2.0, 6.5), 0.9)
	toast("Nodding Pumpjack Walking-Beam", "Engaged at 9 strokes/min" if bool(flags["pumpjack_on"]) else "Clutch brake locked", 3.5)


func action_shift_manifold() -> void:
	flags["naphtha_cut"] = not bool(flags.get("naphtha_cut", false))
	sound("valve", Vector3(6.8, 1.4, 34.4), 0.95)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "4-Cut Fractional Cracking Manifold",
			"Shifted to Naphtha Caravan-Cut (25% petrol / 45% kero): hot waste steam surges across the Boundary Trench into Yuni's Tadelakt Bathhouse heat-exchanger!" if bool(flags["naphtha_cut"]) else
			"Shifted to Qiblai Lamp-Kerosene Cut: clean first-fraction lamp oil flows toward the Council Generator surge drum.")


func action_inspect_burst_box() -> void:
	flags["burst_box_inspected"] = true
	if touch != null and touch.get("inv") != null and int((touch.get("inv") as RefCounted).call("count", "qc_core47_shell")) == 0:
		(touch.get("inv") as RefCounted).call("add", "qc_core47_shell", 1)
	sound("coin", Vector3(-42.0, 1.4, 56.0), 0.8)
	note("burst_box_315")


func action_clamp_bop() -> void:
	flags["bop_clamped"] = not bool(flags.get("bop_clamped", false))
	sound("valve", Vector3(-48.3, -2.4, 84.0), 1.0)
	toast("Sub-Surface Blowout Preventer", "Hydraulic rams clamped on Bore #47" if bool(flags["bop_clamped"]) else "Rotary kelly pressure released", 3.5)


func action_crank_dynamo() -> void:
	flags["dynamo_lit"] = true
	sound("arc", Vector3(-46.0, -1.1, -22.0), 0.9)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Prototype Yuni Oil-Free Copper Dynamo",
			"One brisk turn of the shellac-wound copper rotor lights all three clear arc-bulbs without burning a drop of Geomancer crude. A visiting Geomancer surveyor narrows his eyes from the Cloister arch.")


func action_bath_steam() -> void:
	flags["bath_steam"] = not bool(flags.get("bath_steam", false))
	sound("steam", Vector3(-46.0, -1.4, -66.0), 0.85)
	toast("Tadelakt Bathhouse Qanat & Waste-Steam Coil", "Warm eucalyptus & qanat steam floods the dome", 3.5)


func action_ring_bell() -> void:
	flags["bell_rung"] = true
	sound("bell", Vector3(-6.8, 20.8, -87.0), 1.1)
	toast("22 m Sankore-Gaudi Convocation Bell", "Bronze chime echoes across Qiblai's West Bench!", 4.0)


func open_geomancer_trade() -> void:
	_open_org_shop("Geomancer Technate Charter Fuel Kiosk (yuni_geomancers · 20% Off)", "yuni_geomancers", QcWares.GEOMANCER_FUEL_SHOP)


func open_yuni_trade() -> void:
	_open_org_shop("Yuni Merchants' Guild A'yan Syndic Bourse (yuni_merchants_guild)", "yuni_merchants_guild", QcWares.YUNI_BOURSE_SHOP)


func _open_org_shop(title_s: String, org_id: String, catalog: Array) -> void:
	sound("coin", eye_feet() + Vector3(0, 1.2, 0), 0.85)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		if sim != null and not catalog.is_empty():
			sim.call("buy_from_org", org_id, catalog[0])
		return
	_close_modal()
	_popup_layer = CanvasLayer.new(); _popup_layer.layer = 35; add_child(_popup_layer)
	var panel := PanelContainer.new(); panel.position = Vector2(180, 90); panel.custom_minimum_size = Vector2(620, 380); _popup_layer.add_child(panel)
	var vb := VBoxContainer.new(); panel.add_child(vb)
	var tl := Label.new(); tl.text = title_s; vb.add_child(tl)
	var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
	var org: KSimOrganization = polities.get_org(org_id) if polities != null else null
	var org_t := org.treasury_talents if org != null else 0.0
	var hdr := Label.new()
	hdr.text = "Auditor Purse: %d qud  |  Org Treasury (%s): %.1f Talents" % [bal, org_id, org_t]
	vb.add_child(hdr)
	for g: Dictionary in catalog:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s — %d qud" % [str(g["name"]), int(g["price"])]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new(); btn.text = "Buy"
		btn.pressed.connect(func() -> void:
			if bool(sim.call("buy_from_org", org_id, g)):
				sound("coin", eye_feet(), 0.9)
				_open_org_shop(title_s, org_id, catalog)
		)
		row.add_child(btn)
		vb.add_child(row)
	var cb := Button.new(); cb.text = "Close [Esc]"; cb.pressed.connect(_close_modal); vb.add_child(cb)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _close_modal() -> void:
	if _popup_layer != null and is_instance_valid(_popup_layer):
		_popup_layer.queue_free()
	_popup_layer = null


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var kc := (ev as InputEventKey).keycode
		if _popup_layer != null and kc == KEY_ESCAPE:
			_close_modal()
			get_viewport().set_input_as_handled()
			return
		if kc == KEY_P and polity_hud != null:
			polity_hud.toggle_visible()
			get_viewport().set_input_as_handled()
			return
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	if _popup_layer == null:
		_physics_step_walker(dt)
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -6.0:
			safe = walker.global_position


func _process(dt: float) -> void:
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Qiblai Oil Concession & Yuni Mission", extra_hud)
	if not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	_enter(_zone_at(p))
	if bool(flags.get("pumpjack_on", true)) and zones.has("pipeline_lane"):
		var pz: Node3D = zones["pipeline_lane"]
		if pz.has_meta("pumpjack_pivot"):
			_pump_t += dt
			(pz.get_meta("pumpjack_pivot") as Node3D).rotation.z = sin(_pump_t * TAU * 0.15) * 0.24
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
			_clock_lbl.text = "Qiblai Concession (LC-06 & Yuni A'yan) · %s · %d qud  |  [E] Use  [Alt] All  [I] Bag  [P] Orgs" % [
				str(sim.call("clock_str")), bal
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


func _on_batch_hook(job: Dictionary) -> void:
	cam.fov = float(job.get("fov", 68.0))
	if job.has("eye") and job.has("at"):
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
	if _title != null:
		_title_t = 0.0; _title.modulate.a = 0.0; _subt.modulate.a = 0.0
	if _clock_lbl != null and bool(job.get("hide_ui", true)):
		_clock_lbl.visible = false
	if ui != null and bool(job.get("hide_ui", true)):
		ui.set("visible", false)
		var pill: Variant = ui.get("show_pill")
		if pill is Control:
			(pill as Control).visible = false
