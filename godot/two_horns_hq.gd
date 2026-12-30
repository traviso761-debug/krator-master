extends "res://xanadu/xa_scene_base.gd"
## BROTHERHOOD OF THE TWO HORNS — GRAND FONDACO & PASS-MASTER'S HOUSE (`godot/two_horns_hq.tscn`)
## Standalone playable Godot 4.7.2 landmark sized 1:1 to Erehwon City District D7 (`X:-735..-667, Z:-48..+44`).

const Plan := preload("res://two_horns/th_plan.gd")
const ThMats := preload("res://two_horns/th_mats.gd")
const ThZone := preload("res://two_horns/th_zone.gd")
const ThBuild := preload("res://two_horns/th_build.gd")
const ThSimLayer := preload("res://two_horns/th_sim_layer.gd")
const ThTouch := preload("res://two_horns/th_touch.gd")
const WordsWares := preload("res://two_horns/th_words_wares.gd")
const LandmarkKit := preload("res://krator/landmark_kit.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(841.0, 1508.0)
const DAY_OF_YEAR := 162

var mats: RefCounted = null
var zones := {}
var active := ""
var rooms: Array = []
var frames := {}
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3(-4.0, 3.7, 32.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var polities: KSimWorldPolities = null
var polity_hud: KSimPolityHud = null
var _opt := {"day": 4, "hour": 12.0}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
var _batch_lock := {}


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	enable_crowd = true
	_parse_base_cli()
	for a: String in OS.get_cmdline_user_args():
		if a == "--no-crowd":
			enable_crowd = false
		elif a.begins_with("--day="):
			_opt["day"] = int(a.get_slice("=", 1))
		elif a.begins_with("--hour="):
			_opt["hour"] = float(a.get_slice("=", 1))

	process_priority = 10
	_setup_sky_and_roots(SITE_PX, 1.70, float(_opt["hour"]), 260.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
	if sky != null and sky.env != null:
		sky.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		sky.env.tonemap_exposure = 1.04
		sky.env.ssao_enabled = true
		sky.env.volumetric_fog_enabled = true
		sky.env.volumetric_fog_density = 0.0018
		sky.env.volumetric_fog_emission_energy = 0.0

	polities = KSimWorldPolities.build_xanadu_world()
	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://two_horns/things.json"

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
	hud = PROMPT.new(); add_child(hud)
	_setup_overlays()
	_setup_org_hud()

	audio = LandmarkKit.SynthAudio.new(); audio.name = "ThAudio"; add_child(audio)
	touch = ThTouch.new(); touch.name = "ThTouch"; add_child(touch); touch.call("setup", self)
	picker.add("two_horns", func(c: Dictionary) -> Array: return touch.call("offers", c))

	var start_pos := Vector3(-4.0, 3.7, 32.0)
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
	print("TWO HORNS HQ READY in %d ms (zones=%d, citizens=%d, org=two_horns)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size()
	])


func height_at(x: float, z: float) -> float:
	if z >= 20.0:
		return 3.6
	if z < -22.0 and x >= -28.0 and x <= 28.0:
		return -4.0
	return 0.0


func _build_zones() -> void:
	mats.call("common")
	ThMats.add_all(mats)
	WordsWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("TWO HORNS %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	var builders := {
		"gate_court":  Callable(ThBuild, "build_gate_court"),
		"corral":      Callable(ThBuild, "build_corral"),
		"tally_hall":  Callable(ThBuild, "build_tally_hall"),
		"undercroft":  Callable(ThBuild, "build_undercroft"),
		"apothecary":  Callable(ThBuild, "build_apothecary"),
		"guides_loft": Callable(ThBuild, "build_guides_loft"),
		"cartography": Callable(ThBuild, "build_cartography"),
		"sanctuary":   Callable(ThBuild, "build_sanctuary"),
	}
	for id: String in Plan.ORDER:
		var z := ThZone.new()
		mats.set("who", id)
		z.call("setup", id, frames[id] as Transform3D, mats, self, 1 + Plan.ORDER.find(id))
		interiors_root.add_child(z)
		(builders[id] as Callable).call(z)
		z.call("finish", town_root)
		zones[id] = z
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (1 << (1 + Plan.ORDER.find("gate_court"))) | (1 << (1 + Plan.ORDER.find("corral"))) | (1 << (1 + Plan.ORDER.find("sanctuary"))) | (1 << 19)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask
		sun.light_energy = 2.55


func _build_sim() -> void:
	sim = ThSimLayer.new(); sim.name = "ThSim"; add_child(sim)
	sim.call("init_sim", polities)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and ThSimLayer.pieces_present():
		crowd = Crowd.new(); crowd.name = "ThCrowd"
		crowd.set("spawn_specs", ThSimLayer.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 120.0)
		add_child(crowd)
	folk = LandmarkKit.FolkRenderer.new(); folk.name = "ThFolk"; add_child(folk)
	folk.call("setup", sim, self, mats, ThSimLayer, crowd)
	folk.call("draw", 2.0, safe)


func _setup_org_hud() -> void:
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	polity_hud.world = polities
	polity_hud.settlement_id = "erewhon"
	polity_hud.governance = polities.governances.get("two_horns") as KSimGovernance
	add_child(polity_hud)
	polity_hud.focus_organization("two_horns")
	if ui != null:
		ui.call("register_shortcut", "th_org_hud", "Organizations & Governance", "Toggle Two Horns Brotherhood Ledger", "P", KEY_P, func() -> void:
			polity_hud.toggle_visible(), false, false)


func _pois() -> Array:
	var raw := [
		["Split-Horn Gatehouse & Muster Cloister (+3.6 m)", Vector3(-4.0, 3.7, 32.0), 180.0],
		["3.50 x 3.20 m Choke-Gauge Arch & Pack-Glyptodonts", Vector3(-16.0, 0.1, 0.0), 180.0],
		["14.8 m Great Split-Tally Hall & Clearinghouse", Vector3(3.0, 0.1, 8.0), 180.0],
		["Basalt Dark-Tube Mockup (-4.0 m)", Vector3(-18.0, -3.9, -32.0), -90.0],
		["Cinder-Viper Apothecary & Lakeside Night-Postern (-4.0 m)", Vector3(14.0, -3.9, -32.0), 180.0],
		["Guides' Sinter-Kang Dormitory & Tea Loft (+5.6 m)", Vector3(-16.0, 5.7, 6.0), 180.0],
		["Shifting-Pass Cartography Balcony & Tally-Chute (+5.6 m)", Vector3(20.0, 5.7, -4.0), -90.0],
		["Grand Pass-Master's Twins Sanctuary (+10.2 m)", Vector3(18.0, 10.3, -2.0), 180.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -4.0})
	return out


func _setup_overlays() -> void:
	var cl := CanvasLayer.new(); cl.layer = 12; add_child(cl)
	_title = Label.new(); _title.position = Vector2(28, 76); _title.add_theme_font_size_override("font_size", 24); _title.modulate = Color(0.96, 0.90, 0.76, 0.0); cl.add_child(_title)
	_subt = Label.new(); _subt.position = Vector2(28, 108); _subt.add_theme_font_size_override("font_size", 14); _subt.modulate = Color(0.68, 0.88, 0.84, 0.0); cl.add_child(_subt)
	_clock_lbl = Label.new(); _clock_lbl.position = Vector2(28, 22); _clock_lbl.add_theme_font_size_override("font_size", 15); _clock_lbl.modulate = Color(0.95, 0.90, 0.72, 0.92); cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in WordsWares.CHESTS:
		var spec: Dictionary = WordsWares.CHESTS[cid]
		var inv := KInventory.new(18.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "gate_court"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant): return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		sky.env.ambient_light_sky_contribution = 0.88 if is_out else minf(0.18, float(spec.get("sky", 0.12)))
		sky.env.ambient_light_color = (spec.get("fog", Color(0.2, 0.2, 0.2)) as Color)
		sky.env.ambient_light_energy = 0.85 if is_out else 0.24
	if not _seen.has(zid) and _batch_jobs.is_empty():
		_seen[zid] = true
		if _title != null:
			_title.text = str(spec.get("title", zid)); _subt.text = str(spec.get("sub", "")); _title_t = 3.2


func eye_feet() -> Vector3:
	if walker != null and is_instance_valid(walker) and walk_mode: return walker.global_position
	if cam != null and is_instance_valid(cam): return cam.global_position - Vector3(0, 1.6, 0)
	return safe

func sound(kind: String, pos: Vector3, vol := 1.0) -> void:
	if audio != null: audio.call("play", kind, pos, vol)

func toast(title_s: String, body_s: String, dur := 4.0) -> void:
	if _title != null and _subt != null and _batch_jobs.is_empty():
		_title.text = title_s; _subt.text = body_s; _title_t = dur

func note(id: String) -> void:
	var n: Dictionary = WordsWares.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))

func _speak(who: Dictionary) -> void:
	sound("stone", eye_feet() + Vector3(0, 1.2, 0), 0.45)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(who.get("says", "")), str(who.get("body", "")))

func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("stone", eye_feet(), 0.65)
		(touch.get("bag") as Node).call("open_store", {"id": cid, "inv": ch["inv"], "label": str(ch["title"]), "note": "Two Horns Chartered Fondaco chest.", "sealed": false})

func action_ring_gong() -> void:
	flags["gong_rung"] = true; sound("gong", Vector3(-12.5, 5.2, 35.5), 1.0); toast("Split-Horn Arrival Gong", "Bronze chime echoes down the Muster Cloister", 3.5)

func action_choke_gauge() -> void:
	flags["choke_tested"] = true; sound("bell", Vector3(-15.0, 3.2, -10.0), 0.9); note("choke_gauge")

func action_split_tally() -> void:
	flags["tally_split"] = true; sound("stone", Vector3(3.0, 1.2, 5.5), 0.9)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "th_fresh_counterfoil", 1)
	toast("Split-Tally Cleaver Block", "Fresh Erewhon Juniper Counterfoil added to bag [I]", 3.8)

func action_match_tally_114() -> void:
	flags["tally_114_matched"] = true; sound("coin", Vector3(2.38, 1.65, -21.0), 0.85); note("unclaimed_wall")

func action_trip_trap() -> void:
	flags["trap_tripped"] = true; sound("gate", Vector3(-12.0, -3.9, -32.0), 1.0); note("false_tally_trap")

func action_flue_damper() -> void:
	flags["kang_warm"] = not bool(flags.get("kang_warm", false)); sound("steam", Vector3(21.0, -2.6, -28.0), 0.9)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Sinter-Boiler Flue Damper (Cross-Zone Link -> Guides' Loft)",
			"Opening the coal flue damper sends hot draught roaring up the east masonry riser — warming all six travertine sinter-kang beds in the Guides' Dormitory two floors above!" if bool(flags["kang_warm"]) else
			"You bank the sinter-boiler damper back to steady night embers.")

func action_brew_viper() -> void:
	flags["viper_brewed"] = true; sound("coin", Vector3(11.0, -2.8, -28.0), 0.75)
	if touch != null and touch.get("inv") != null and int((touch.get("inv") as RefCounted).call("count", "th_viper_balm")) == 0:
		(touch.get("inv") as RefCounted).call("add", "th_viper_balm", 1)
	toast("Cinder-Viper Alembic", "Cinder-Viper Anti-Coagulant Phial drawn into bag [I]", 3.5)

func action_drop_chute() -> void:
	flags["chute_dropped"] = true; sound("chute", Vector3(18.8, 1.3, -7.5), 1.0)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", "Brass Tally-Chute (Cross-Zone Link -> Great Tally Hall)",
			"You drop the brass clearance cylinder into the polished funnel; two seconds later it clacks loudly into the bronze catch-basket on the Great Split-Tally Hall desk five-point-six metres below!")

func action_toggle_twins_model() -> void:
	flags["route_b_lit"] = not bool(flags.get("route_b_lit", false)); sound("coin", Vector3(18.0, 11.4, -10.0), 0.8); note("twins_model")

func action_sound_horns() -> void:
	flags["horns_sounded"] = true; sound("horn", Vector3(19.0, 16.4, -12.8), 1.2)
	toast("Twin Badgir Brass Signal Horns (+14.8 m)", "Deep double-horn blast rolls across Lake Erehwon!", 4.2)

func open_two_horns_trade() -> void:
	sound("coin", eye_feet(), 0.85)
	if not _batch_jobs.is_empty() or DisplayServer.get_name() == "headless":
		if sim != null:
			sim.call("buy_clearing_good", WordsWares.CLEARINGHOUSE_SHOP[0])
		return
	_close_modal()
	_popup_layer = CanvasLayer.new(); _popup_layer.layer = 35; add_child(_popup_layer)
	var panel := PanelContainer.new(); panel.position = Vector2(180, 90); panel.custom_minimum_size = Vector2(620, 380); _popup_layer.add_child(panel)
	var vb := VBoxContainer.new(); panel.add_child(vb)
	var tl := Label.new(); tl.text = "Two-Horns Bimetallic Clearinghouse (1 Talent = 12 qud · two_horns)"; vb.add_child(tl)
	var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
	var org: KSimOrganization = polities.get_org("two_horns") if polities != null else null
	var hdr := Label.new(); hdr.text = "Clerk Purse: %d qud  |  Brotherhood Treasury: %.1f Talents" % [bal, org.treasury_talents if org != null else 0.0]; vb.add_child(hdr)
	for g: Dictionary in WordsWares.CLEARINGHOUSE_SHOP:
		var row := HBoxContainer.new()
		var lbl := Label.new(); lbl.text = "%s — %d qud" % [str(g["name"]), int(g["price"])]; lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; row.add_child(lbl)
		var btn := Button.new(); btn.text = "Buy"
		btn.pressed.connect(func() -> void:
			if bool(sim.call("buy_clearing_good", g)):
				open_two_horns_trade()
		)
		row.add_child(btn); vb.add_child(row)
	var cb := Button.new(); cb.text = "Close [Esc]"; cb.pressed.connect(_close_modal); vb.add_child(cb)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _close_modal() -> void:
	if _popup_layer != null and is_instance_valid(_popup_layer): _popup_layer.queue_free()
	_popup_layer = null

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var kc := (ev as InputEventKey).keycode
		if _popup_layer != null and kc == KEY_ESCAPE:
			_close_modal(); get_viewport().set_input_as_handled(); return
		if kc == KEY_P and polity_hud != null:
			polity_hud.toggle_visible(); get_viewport().set_input_as_handled(); return
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled(); return
	super._unhandled_input(ev)

func _physics_process(dt: float) -> void:
	if _popup_layer == null:
		_physics_step_walker(dt)
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -6.0:
			safe = walker.global_position

func _process(dt: float) -> void:
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Brotherhood of the Two Horns HQ", extra_hud)
	if not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	_enter(_zone_at(p))
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
			_clock_lbl.text = "Two-Horns Grand Fondaco (Erehwon D7) · %s · %d qud  |  [E] Use  [Alt] All  [I] Bag  [P] Orgs" % [str(sim.call("clock_str")), bal]
			_clock_lbl.visible = (ui == null or (ui.visible and bool(ui.get("chrome_visible")))) and _batch_jobs.is_empty()
	if folk != null:
		folk.call("draw", dt, cam.global_position, zones)
	if touch != null:
		ctx_now = KInteract.ctx(eye_feet(), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
		touch.call("step", dt, ctx_now, walk_mode, hud)
	if _title_t > 0.0 and _title != null:
		_title_t = maxf(0.0, _title_t - dt)
		var a := minf(1.0, _title_t * 1.2)
		_title.modulate.a = a; _subt.modulate.a = a

func _on_batch_hook(job: Dictionary) -> void:
	cam.fov = float(job.get("fov", 68.0))
	if job.has("eye") and job.has("at"):
		var e_a: Array = job["eye"]; var t_a: Array = job["at"]
		var ev := Vector3(float(e_a[0]), float(e_a[1]), float(e_a[2]))
		var tv := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
		_batch_lock = {"eye": ev, "at": tv}
		cam.global_position = ev; cam.look_at(tv, Vector3.UP)
	else:
		_batch_lock = {}
	if job.has("day") or job.has("hour"):
		var d_i := int(job.get("day", _opt["day"])); var hr := float(job.get("hour", _opt["hour"]))
		if sim != null: sim.call("jump_to", d_i, hr)
		if sky != null: sky.hour = hr
		if folk != null: folk.call("draw", 2.0, cam.global_position, zones)
	if job.has("zone"): _enter(str(job["zone"]), true)
	if _title != null: _title_t = 0.0; _title.modulate.a = 0.0; _subt.modulate.a = 0.0
	if _clock_lbl != null and bool(job.get("hide_ui", true)): _clock_lbl.visible = false
	if ui != null and bool(job.get("hide_ui", true)):
		ui.set("visible", false)
		var pill: Variant = ui.get("show_pill")
		if pill is Control: (pill as Control).visible = false
