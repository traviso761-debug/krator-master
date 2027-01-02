extends "res://xanadu/xa_scene_base.gd"
## BLAKHED MEETING GROUNDS — WEST RIFT RIM FELLGANG CIVIC PRECINCT (2027-01-02)
## "The Sixteen Truce Monoliths, the Peace Stone, the Double Meeting Hall & the Fairfell"
## (`godot/blakhed_meeting_grounds.tscn`)
##
## Scale Model 5.1 px (441.0, 1400.0), +3,653 m, 1.01 atm, Dsb +3 C, Autumn Fair Day 262, 09:36 sun.
## 8 zones, 31 non-overlapping rooms, 44 face-aligned links across -3.2 m to +4.2 m!
## Features:
##   - 16 Cable-Bound 3.5 m Truce Monoliths, 7.4 m Peace Ring, Peace Stone, Perpetual Hearth & Bronze Truce Bell
##   - Double Meeting Hall: 4 Sunken Peat Hearths, Bigun's Seat & Chained Rulebook, West 72-Peg Fowlers' Rope Wall
##     w/ chalk-circled Empty Peg #19, East 48-Slat Ice-Cutters' Tally Board w/ red-chalk Dalab 12% toll mark,
##     +4.2 m Cable-Tension Gallery, boulder-weighted turf roofs & braided steel gale-cables!
##   - Market Weigh-Hall, 38 m Ropewalk Twister-Jack Track (blade-nicked Peg #19 sample) & Salvage-Smithy Mine-Rail Anvil
##   - Town Head's House (+3.6 m Lookout Porch & 10% Blaktol Archive), Earth-Bermed -3.2 m Dugout Ice-House (ZERO flame,
##     strictly cold-blue lanternlobelia lamps!), Halting House & Kradz Vent-Tripod Alcove, Corbeled Slate Dome Cairn Hall
##     (+1.8 m w/ Tablet #19 & Wildcat's Feather), and Fairfell Judges' Stand (+2.4 m), Cob-Trotting Oval & Winterings Edge!
##   - 70 embodied MPFB2 NPCs (KratorSimCrowd + sculpted fallback; green-skin Dalab & 0.94x beardless Tungangs!)
##   - 19 physical-verb [E] gadgets, 3 cross-zone mechanical links & opt-in KQuestFlags (blakhed-meeting-grounds)!

const Plan := preload("res://blakhed_meeting/bm_plan.gd")
const BmMats := preload("res://blakhed_meeting/bm_mats.gd")
const BmZone := preload("res://blakhed_meeting/bm_zone.gd")
const BmAudio := preload("res://blakhed_meeting/bm_audio.gd")
const BmTouch := preload("res://blakhed_meeting/bm_touch.gd")
const BmWords := preload("res://blakhed_meeting/bm_words.gd")
const BmWares := preload("res://blakhed_meeting/bm_wares.gd")
const BmSimLayer := preload("res://blakhed_meeting/bm_sim_layer.gd")
const BmFolk := preload("res://blakhed_meeting/bm_folk.gd")
const BmBodies := preload("res://blakhed_meeting/bm_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(441.0, 1400.0)

const BUILDERS := {
	"bm_truce_square": "res://blakhed_meeting/bm_z_truce_square.gd",
	"bm_double_hall":  "res://blakhed_meeting/bm_z_double_hall.gd",
	"bm_market_hall":  "res://blakhed_meeting/bm_z_market_hall.gd",
	"bm_heads_house":  "res://blakhed_meeting/bm_z_heads_house.gd",
	"bm_icehouse":     "res://blakhed_meeting/bm_z_icehouse.gd",
	"bm_halting":      "res://blakhed_meeting/bm_z_halting.gd",
	"bm_cairn_hall":   "res://blakhed_meeting/bm_z_cairn_hall.gd",
	"bm_fairfell":     "res://blakhed_meeting/bm_z_fairfell.gd",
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
var safe := Vector3(0.0, 0.1, -31.5)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 6, "hour": 9.6}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _anim_t := 0.0
var _bell_swing_t := 0.0
var _weigh_burst_t := 0.0
var _rope_burst_t := 0.0
var _cob_burst_t := 0.0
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
	_setup_sky_and_roots(SITE_PX, 1.35, float(_opt["hour"]), 420.0)
	if sky != null:
		sky.day = 262.0
		sky.call("_update")
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://blakhed_meeting/things.json"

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

	audio = BmAudio.new()
	audio.name = "BmAudio"
	add_child(audio)

	touch = BmTouch.new()
	touch.name = "BmTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("blakhed_meeting", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_shortcuts()

	var start_pos := Vector3(0.0, 0.1, -31.5)
	var start_yaw := PI   # Faces South (+Z) straight across North Truce Threshold onto Peace Stone & Fairfell!
	_place_walker(start_pos.x, start_pos.z, start_pos.y)
	safe = start_pos
	if _cli_walk.x == INF:
		_cli_walk = Vector2(start_pos.x, start_pos.z)
	_apply_cli_view_or_batch(_cli_walk, rad_to_deg(start_yaw))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker(start_pos.x, start_pos.z, start_pos.y)
		yaw = start_yaw
	_enter(_zone_at(cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)), true)

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Fellgang/Dalab/Tungang sculpted fallback (pieces/ absent)"
	print("BLAKHED MEETING GROUNDS READY in %d ms (zones=%d, citizens=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, c_mode
	])


func height_at(_x: float, z: float) -> float:
	if z >= 68.0:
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
	BmMats.add_all(mats)
	BmWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("BLAKHED MEETING GROUNDS %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = BmZone.new()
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
	# Enable morning sun across all 8 zones so exterior drystone facades, boulder-weighted turf roofs & gale-cables
	# catch crisp 09:36 light; _enter() dynamically masks out the subterranean -3.2 m Ice-House Vault when inside!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		sun.light_cull_mask = 0xFFFFF
		sun.shadow_caster_mask = 0xFFFFF


func _build_sim() -> void:
	sim = BmSimLayer.new()
	sim.name = "BmSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and BmBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "BmCrowd"
		crowd.set("spawn_specs", BmBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 140.0)
		crowd.set("mid_mesh_dist", 10.0)
		crowd.set("far_mesh_dist", 22.0)
		add_child(crowd)
		_mpfb_active = true
	folk = BmFolk.new()
	folk.name = "BmFolk"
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
	env.volumetric_fog_density = 0.0014
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["North Truce Monoliths & Weapon-Binding Rail (0.0 m)", Vector3(0.0, 0.1, -31.5), 180.0],
		["Peace Ring, Peace Stone & Perpetual Hearth (0.0 m)", Vector3(-8.5, 0.1, 4.5), -110.0],
		["Double Meeting Hall — 4 Hearths & 72-Peg Rope Wall (0.0 m)", Vector3(-56.5, 0.1, 6.5), 25.0],
		["Double Hall Upper Cable-Tension Gallery (+4.2 m)", Vector3(-47.2, 4.3, 2.0), 90.0],
		["Market Weigh-Hall & Ropewalk Twister-Jack (0.0 m)", Vector3(48.0, 0.1, 2.5), -75.0],
		["Town Head's House & +3.6 m Lookout Porch (+3.6 m)", Vector3(0.0, 3.7, -40.0), 180.0],
		["Dugout Ice-House — Cold-Blue Lanternlobelia Vault (-3.2 m)", Vector3(0.0, -3.1, 51.5), 180.0],
		["Halting House, Coppersmith & Kradz Vent-Tripod (0.0 m)", Vector3(-54.0, 0.1, 58.0), 90.0],
		["Cairn Hall Corbeled Dome — Tablet #19 & Wildcat's Feather (+1.8 m)", Vector3(36.0, 1.9, 48.0), -90.0],
		["Fairfell Judges' Stand (+2.4 m) & Cob-Trotting Oval", Vector3(0.0, 2.5, 74.5), 180.0],
		["Winterings Traveller Vardo Wagon Edge (+0.6 m)", Vector3(-44.0, 0.7, 91.0), 90.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -2.0})
	return out


func _register_shortcuts() -> void:
	if ui == null:
		return
	var modes := [
		["bm_m_fair", "Sa'arḍē Autumn Fair Morning (09:36 · Day 262)", "1", 6, 9.6,  false, false, true],
		["bm_m_moot", "Vensḍē Weekly Truce Moot (11:30 · Peace Stone)", "2", 3, 11.5, true,  false, false],
		["bm_m_meet", "Sanḍē Double Meeting (17:30 · 4-Hearth Assembly)", "3", 0, 17.5, false, true,  false],
	]
	for m: Array in modes:
		var dd := int(m[3]); var hh := float(m[4]); var tm := bool(m[5]); var dm := bool(m[6]); var ch := bool(m[7]); var lbl := str(m[1])
		ui.call("register_shortcut", str(m[0]), "Blakhed Rhythm", lbl, str(m[2]), KEY_NONE, func() -> void:
			if sky != null:
				sky.hour = hh
				sky.call("_update")
			if sim != null:
				sim.call("jump_to", dd, hh)
				sim.call("trigger_truce_moot", tm, true)
				sim.call("trigger_double_meeting", dm, true)
				sim.call("trigger_cob_heat", ch, true)
			toast("Blakhed Meeting Grounds", lbl, 4.5), false, false)


func _setup_overlays() -> void:
	var cl := CanvasLayer.new(); cl.layer = 12; add_child(cl)
	_title = Label.new(); _title.position = Vector2(28, 76); _title.add_theme_font_size_override("font_size", 24)
	_title.modulate = Color(0.96, 0.92, 0.84, 0.0); cl.add_child(_title)
	_subt = Label.new(); _subt.position = Vector2(28, 108); _subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.76, 0.88, 0.96, 0.0); cl.add_child(_subt)
	_clock_lbl = Label.new(); _clock_lbl.position = Vector2(28, 22); _clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.92, 0.78, 0.92); cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in BmWares.CHESTS:
		var spec: Dictionary = BmWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "bm_truce_square"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	var cp := cam.global_position if cam != null else safe
	var is_ice_pit := (zid == "bm_icehouse" and cp.y < -0.4 and _cut.is_empty())
	var is_porch := (zid == "bm_heads_house" and cp.y > 3.15)
	var is_ice_bay := (zid == "bm_icehouse" and cp.y >= -0.4)
	var is_cairn_out := (zid == "bm_cairn_hall" and (cp.x < 31.8 or cp.x > 52.2))
	var is_out := bool(spec.get("outside", false)) or is_porch or is_ice_bay or is_cairn_out
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		if is_ice_pit:
			sun.light_cull_mask = 0xFFFFF & ~(1 << (1 + ORDER.find("bm_icehouse")))
		elif zid == "bm_double_hall" and cp.x < -44.2 and _cut.is_empty():
			sun.light_cull_mask = 0xFFFFF & ~(1 << (1 + ORDER.find("bm_double_hall")))
		elif zid == "bm_cairn_hall" and not is_cairn_out and _cut.is_empty():
			sun.light_cull_mask = 0xFFFFF & ~(1 << (1 + ORDER.find("bm_cairn_hall")))
		else:
			sun.light_cull_mask = 0xFFFFF
		if is_out and _cut.is_empty():
			sun.light_energy = maxf(sun.light_energy, 2.38)
	if sky != null and sky.env != null:
		if not _cut.is_empty():
			sky.env.fog_enabled = false
			sky.env.volumetric_fog_enabled = false
			sky.env.ambient_light_sky_contribution = 0.78
			sky.env.ambient_light_color = Color(0.54, 0.56, 0.60)
			sky.env.ambient_light_energy = 0.92
		else:
			var sk := float(spec.get("sky", 0.14))
			var is_dramatic := zid in ["bm_market_hall", "bm_halting"]
			var is_parlor := (zid == "bm_heads_house")
			sky.env.ambient_light_sky_contribution = 0.96 if is_out else (0.0 if is_ice_pit else (0.11 if is_dramatic else (0.22 if is_parlor else minf(0.18, sk * 0.8))))
			sky.env.ambient_light_color = Color(0.08, 0.28, 0.46) if is_ice_pit else (Color(0.56, 0.66, 0.78) if is_out else (spec.get("fog", Color(0.28, 0.26, 0.30)) as Color).lerp(Color(0.20, 0.17, 0.16), 0.32))
			sky.env.ambient_light_energy = 1.48 if is_out else (0.24 if is_ice_pit else (0.18 if is_dramatic else (0.28 if is_parlor else 0.24)))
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
	var n: Dictionary = BmWords.note(id)
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.65)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Blakhed Meeting Grounds stores.",
			"sealed": false,
		})


# ==============================================================================
# ALL 19 PHYSICAL-VERB GADGETS, 3 CROSS-ZONE LINKS & OPT-IN ROLE-FLAG GATES!
# ==============================================================================

## Gadget #1: Bind weapon with hemp peace-cord!
func action_bind_weapon() -> void:
	flags["in_truce_bound"] = true
	sound("cord", Vector3(-6.7, 1.15, -28.6), 0.90)
	note("truce_weapon_rail")


## Gadget #2: Drink water-and-salt hospitality!
func action_drink_water_salt() -> void:
	flags["drank_water_salt"] = true
	sound("pour", Vector3(6.6, 1.05, -28.6), 0.85)
	note("truce_salt_basin")


## Gadget #3: Lay palm on Peace Stone & swear truce! (If weapon bound -> grants quest.blakhed_truce_sworn!)
func action_swear_peace_stone() -> void:
	flags["swore_peace_stone"] = true
	sound("slate", Vector3(-1.8, 1.35, 0.0), 0.90)
	var extra := ""
	if bool(flags.get("in_truce_bound", false)) and sim != null and sim.get("quest_flags") != null:
		(sim.get("quest_flags") as RefCounted).call("grant_event", "quest.blakhed_truce_sworn")
		flags["truce_sworn_granted"] = true
		extra = "\n\n[Market Peace Oath Sworn] Your blade is bound in hemp and your hand rests on the braided cable: the Town Head recognizes your truce standing and grants you floor voice inside the Double Meeting Hall!"
	else:
		extra = "\n\nTie a hemp peace-cord at a cardinal Truce Monolith weapon rail first, then lay your palm on the Peace Stone to swear full floor standing."
	var n := BmWords.note("peace_stone")
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Gadget #4: Ladle Perpetual Hearth broth!
func action_ladle_broth() -> void:
	flags["ladled_broth"] = true
	sound("pour", Vector3(3.4, 1.25, 0.0), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "bm_hearth_broth", 1)
	note("perpetual_hearth")


## Gadget #5 — CROSS-ZONE LINK #1: Toll Bronze Truce Bell -> Square Peace Call & Fairfell Moot Alert!
func action_toll_truce_bell() -> void:
	var nxt := not (sim != null and bool(sim.get("truce_moot_called")))
	flags["truce_bell_tolled"] = true
	flags["truce_moot_called"] = nxt
	_bell_swing_t = 4.5
	if sim != null:
		sim.call("trigger_truce_moot", nxt, false)
	sound("truce_bell", Vector3(-4.4, 3.4, -4.8), 1.0)
	note("truce_bell")


func action_open_market_crate() -> void:
	flags["opened_market_crate"] = true
	open_chest("market_salt_crate")


## Gadget #6 (Role-Gated Floor Voice): Inspect Fowlers' 72-Peg Rope Wall & Empty Peg #19!
func action_inspect_rope_wall() -> void:
	flags["inspected_rope_wall"] = true
	sound("cord", Vector3(-72.0, 1.6, -1.5), 0.80)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "blakhed_meeting.double_hall_floor_voice"))
	var n := BmWords.note("fowlers_rope_wall")
	var extra := "\n\n[Floor Voice Active] With truce standing sworn, the Fowlers let you test Peg #19's chalk ring and hang a proxy coil to break the floor deadlock." if unlocked else "\n\nAs an unsworn visitor from the gallery, you trace the seventy-one hanging coils and the silent chalk ring around Empty Peg #19."
	if unlocked and sim != null:
		sim.set("fowler_votes", 72)
		sim.set("market_peace", mini(100, int(sim.get("market_peace")) + 3))
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Gadget #7: Flip Ice-Cutters' 48-Slat Tally Board!
func action_flip_ice_tally() -> void:
	flags["flipped_ice_tally"] = true
	if sim != null:
		var cur := int(sim.get("ice_slats_up"))
		sim.set("ice_slats_up", 47 if cur == 48 else 48)
		sim.set("market_peace", clampi(int(sim.get("market_peace")) + (2 if cur == 47 else -2), 0, 100))
	sound("slate", Vector3(-51.6, 1.6, -8.8), 0.85)
	note("ice_tally_board")


## Gadget #8: Read Chained Rulebook & Count Board!
func action_read_rulebook() -> void:
	flags["read_rulebook"] = true
	sound("slate", Vector3(-59.2, 1.4, -12.2), 0.70)
	var mp := int(sim.get("market_peace")) if sim != null else 78
	var n := BmWords.note("biguns_seat_rulebook")
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), "%s\n\nLive Market Peace Barometer: %d / 100 · Fowler Coils: %d/72 · Ice Slats: %d/48" % [
			str(n["body"]), mp, int(sim.get("fowler_votes")) if sim != null else 71, int(sim.get("ice_slats_up")) if sim != null else 48
		])


## Gadget #9 — CROSS-ZONE LINK #2: Double Hall War-Drum & Bellows -> Shifts Accord Ledger & Market Peace!
func action_strike_hall_drum() -> void:
	var nxt := not (sim != null and bool(sim.get("double_meeting_called")))
	flags["hall_drum_struck"] = true
	flags["double_meeting_called"] = nxt
	if sim != null:
		sim.call("trigger_double_meeting", nxt, false)
		sim.set("market_peace", clampi(int(sim.get("market_peace")) + 3, 0, 100))
	sound("war_drum", Vector3(-58.2, 1.2, -5.8), 1.0)
	note("double_hall_drum")


## Gadget #10: Balance Market Hall Hung Iron Weigh-Beam (KMoney broker!)
func action_weigh_market_beam() -> void:
	flags["weighed_market_beam"] = true
	_weigh_burst_t = 3.8
	if sim != null and sim.get("money") != null:
		(sim.get("money") as RefCounted).call("exchange", "player_purse", "blakhed_market_weigh_till", 45, "Market Weigh-Beam rock-salt & cheese clearing")
	sound("weigh_beam", Vector3(54.0, 2.0, 0.0), 0.95)
	note("market_weigh_beam")


## Gadget #11: Crank Ropewalk Twister-Jack & Inspect Blade-Nicked Peg #19 Sample!
func action_crank_ropewalk() -> void:
	flags["cranked_ropewalk"] = true
	_rope_burst_t = 4.5
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "bm_nicked_rope_sample", 1)
	sound("ropewalk", Vector3(73.0, 1.2, 0.0), 0.95)
	note("ropewalk_twister_jack")


## Gadget #12: Inspect Salvage-Smithy Mine-Rail Anvil & Salvage Chest!
func action_inspect_smithy() -> void:
	flags["inspected_smithy"] = true
	sound("anvil", Vector3(54.0, 1.0, -21.2), 0.90)
	open_chest("smithy_salvage_chest")
	note("smithy_rail_anvil")


## Gadget #13: Open Town Head's 10% Blaktol Peace-Accord Tally Box!
func action_open_accord_box() -> void:
	flags["opened_accord_box"] = true
	open_chest("heads_accord_box")
	note("heads_accord_box")


## Gadget #14: Saw Blue Pond-Ice Slab under Cold Lanternlobelia Lamps (ZERO flame!)
func action_saw_pond_ice() -> void:
	flags["sawed_pond_ice"] = true
	sound("ice_saw", Vector3(0.0, -2.2, 56.5), 0.95)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "bm_pond_ice_block", 1)
	note("icehouse_saw_block")


## Gadget #15: Trade Traveller Coppersmith Kettles (KMoney!) & Inspect Cant Tally!
func action_trade_coppersmith() -> void:
	flags["traded_coppersmith"] = true
	if sim != null and sim.get("money") != null:
		(sim.get("money") as RefCounted).call("exchange", "player_purse", "winterings_fair_purse", 54, "Traveller burnished copper kettle trade")
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "bm_copper_kettle", 1)
	sound("copper", Vector3(-56.5, 1.1, 43.5), 0.90)
	note("traveller_copper_anvil")


## Gadget #16 (Role-Gated Glazier/Tungang Kinship): Examine Kradz Vent-Tripod & Rim-Adit Maps!
func action_inspect_kradz_tripod() -> void:
	flags["inspected_kradz_tripod"] = true
	sound("slate", Vector3(-58.5, 1.4, 59.5), 0.80)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "blakhed_meeting.glazier_tungang_kinship"))
	var n := BmWords.note("kradz_vent_tripod")
	var extra := "\n\n[Mārā Loj Kinship Recognized] The Kradz Deep-Lamp Warden and visiting Tungang Fixer unroll their sealed depth-plates, tracing subterranean vent corridors linking western rim caves to the drowned Tungang railway adits." if unlocked else "\n\nThe Kradz warden keeps the deeper subterranean plates rolled shut, sharing only surface advice on fungus-lamps and wet boots."
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Gadget #17: Inspect Cairn Hall Dead-Tally Rack, Tablet #19 & Solitary Wildcat's Feather!
func action_inspect_cairn_tallies() -> void:
	flags["inspected_cairn_tallies"] = true
	sound("slate", Vector3(48.2, 3.0, 48.0), 0.75)
	note("cairn_dead_tallies")


## Gadget #18 — CROSS-ZONE LINK #3 (Role-Gated Arbitration): Strike Fair Judges' Drum -> Launch Cob-Trotting Heat!
func action_launch_cob_heat() -> void:
	var nxt := not (sim != null and bool(sim.get("cob_heat_active")))
	flags["cob_heat_launched"] = true
	flags["cob_heat_active"] = nxt
	_cob_burst_t = 8.0
	if sim != null:
		sim.call("trigger_cob_heat", nxt, false)
	sound("war_drum", Vector3(-3.8, 3.2, 74.2), 1.0)
	sound("hooves", Vector3(0.0, 1.2, 85.0), 0.85)
	var unlocked := sim != null and sim.get("quest_flags") != null and bool((sim.get("quest_flags") as RefCounted).call("can_trigger", "blakhed_meeting.fairfell_caravan_arbitration"))
	var n := BmWords.note("fairfell_judges_drum")
	var extra := "\n\n[Fairfell Arbitration Active] The Head Judge hands you the chalk slate to adjudicate the Connors-vs-Ward cob trial and broker Great Caravan terms!" if unlocked else "\n\nCheers erupt along the public hurdle rail as four Winterings cobs break into a brisk trot around the oval!"
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(n["title"]), str(n["body"]) + extra)


## Gadget #19: Trade at Winterings Vardo Wagon Board & Cob Rail!
func action_trade_winterings() -> void:
	flags["traded_winterings"] = true
	open_chest("winterings_vardo_chest")
	note("winterings_vardo_board")


## Bonus Interactable #20: Examine Blade-Nicked Peg #19 Severed Cliff-Rope Sample!
func action_inspect_peg19_sample() -> void:
	flags["inspected_peg19_sample"] = true
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "bm_nicked_rope_sample", 1)
	sound("cord", Vector3(71.4, 1.15, 4.4), 0.85)
	note("peg19_severed_rope_sample")


## Bonus Interactable #21: Read the 10-Notch Blaktol Compact Deeds Wall!
func action_read_blaktol_wall() -> void:
	flags["read_blaktol_wall"] = true
	sound("slate", Vector3(0.0, 2.0, -66.5), 0.80)
	note("blaktol_deeds_wall")


## Bonus Interactable #22: Inspect Dalab Pack-Lizards & Rim Herd Pens!
func action_inspect_fairfell_pens() -> void:
	flags["inspected_fairfell_pens"] = true
	sound("hooves", Vector3(41.5, 1.0, 86.0), 0.70)
	note("fairfell_caravan_pens")


## Bonus Interactable #23: Inspect Monorail Ice-Tongs & Lashed Glacier Sled!
func action_inspect_ice_sled() -> void:
	flags["inspected_ice_sled"] = true
	sound("ice_saw", Vector3(8.5, 1.0, 39.8), 0.75)
	note("icehouse_monorail_sled")


## Bonus Interactable #24: Trace Old-Compact Notches on Cairn Hall Reading Stone!
func action_read_cairn_stone() -> void:
	flags["read_cairn_stone"] = true
	sound("slate", Vector3(42.0, 2.9, 42.75), 0.75)
	note("cairn_reading_stone")


func _animate_rigs(dt: float) -> void:
	_anim_t += dt
	# 1. Bronze Truce Bell swing
	_bell_swing_t = maxf(0.0, _bell_swing_t - dt)
	if zones.has("bm_truce_square") and (zones["bm_truce_square"] as Node3D).has_meta("truce_bell_rig"):
		var br: Dictionary = (zones["bm_truce_square"] as Node3D).get_meta("truce_bell_rig")
		(br["pivot"] as Node3D).rotation.z = sin(_anim_t * 5.2) * (0.34 * minf(1.0, _bell_swing_t * 0.45) + 0.025)
	# 2. Market Hall Iron Weigh-Beam sway
	_weigh_burst_t = maxf(0.0, _weigh_burst_t - dt)
	if zones.has("bm_market_hall") and (zones["bm_market_hall"] as Node3D).has_meta("weigh_beam_rig"):
		var wr: Dictionary = (zones["bm_market_hall"] as Node3D).get_meta("weigh_beam_rig")
		var amp := 0.14 if _weigh_burst_t > 0.0 else 0.03
		var tilt := sin(_anim_t * (3.0 if _weigh_burst_t > 0.0 else 1.1)) * amp
		(wr["beam"] as Node3D).rotation.z = tilt
		(wr["pan_l"] as Node3D).position.y = float(wr["base_y"]) - sin(tilt) * 1.4
		(wr["pan_r"] as Node3D).position.y = float(wr["base_y"]) + sin(tilt) * 1.4
	# 3. Ropewalk Twister-Jack gear wheel rotation
	_rope_burst_t = maxf(0.0, _rope_burst_t - dt)
	if zones.has("bm_market_hall") and (zones["bm_market_hall"] as Node3D).has_meta("ropewalk_rig"):
		var rr: Dictionary = (zones["bm_market_hall"] as Node3D).get_meta("ropewalk_rig")
		var spd := 3.8 if _rope_burst_t > 0.0 else 0.85
		(rr["wheel"] as Node3D).rotation.z += dt * spd
	# 4. Fairfell Cob-Trotting Oval live animated cobs!
	_cob_burst_t = maxf(0.0, _cob_burst_t - dt)
	if zones.has("bm_fairfell") and (zones["bm_fairfell"] as Node3D).has_meta("fairfell_cobs"):
		var fast := (sim != null and bool(sim.call("is_fair_racing_time"))) or (_cob_burst_t > 0.0)
		var mult := 2.4 if fast else 0.65
		var oc := Vector3(0.0, 0.60, 97.0)
		for cb: Dictionary in ((zones["bm_fairfell"] as Node3D).get_meta("fairfell_cobs") as Array):
			var ang := float(cb["ang"]) + dt * float(cb["speed"]) * mult
			cb["ang"] = ang
			var rt: Node3D = cb["root"]
			var nx := oc.x + cos(ang) * 26.5
			var nz := oc.z + sin(ang) * 12.4
			var tx := -sin(ang) * 26.5
			var tz :=  cos(ang) * 12.4
			rt.position = Vector3(nx, 0.60 + absf(sin(_anim_t * 7.5 * mult)) * 0.06, nz)
			rt.rotation.y = atan2(tx, tz)
			var legs: Array = cb["legs"]
			var sw := sin(_anim_t * 8.0 * mult + ang) * (0.48 if fast else 0.22)
			(legs[0] as Node3D).rotation.x =  sw
			(legs[1] as Node3D).rotation.x = -sw
			(legs[2] as Node3D).rotation.x = -sw
			(legs[3] as Node3D).rotation.x =  sw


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
		if walk_mode and walker != null and walker.is_on_floor() and walker.global_position.y > -4.5:
			safe = walker.global_position


func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	var sc_node: Node3D = null
	var poche := {}
	if zones.has("bm_truce_square"):
		var zsq: Node3D = zones["bm_truce_square"]
		if zsq.has_meta("exterior_scenery"):
			sc_node = zsq.get_meta("exterior_scenery") as Node3D
		if zsq.has_meta("section_poche"):
			poche = zsq.get_meta("section_poche") as Dictionary
	if not j.has("cut"):
		if sc_node != null:
			sc_node.visible = true
		if poche.has("ew"):
			(poche["ew"] as Node3D).visible = false
		if poche.has("ns"):
			(poche["ns"] as Node3D).visible = false
		if was:
			_cut = {}
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = float(_cam0[0])
			cam.far = float(_cam0[1])
			if sky != null and sky.env != null:
				sky.env.background_mode = Environment.BG_SKY
				sky.env.fog_enabled = true
				sky.env.volumetric_fog_enabled = true
				sky.env.glow_enabled = true
				sky.env.tonemap_exposure = 1.05
		return
	if sc_node != null:
		sc_node.visible = false
	var ckind := str(j["cut"])
	if poche.has("ew"):
		(poche["ew"] as Node3D).visible = (ckind == "cross")
	if poche.has("ns"):
		(poche["ns"] as Node3D).visible = (ckind == "long")
	if not was:
		_cam0 = [cam.near, cam.far]
	var c: Array = j["c"]
	# "cross" = E-W Longitudinal Cut looking North (-Z) along Z = c[2] (Shot 19!)
	# "long"  = N-S Cross Cut looking East (+X) along X = c[0] (Shot 20! Right-handed: X=+Z, Y=+Y, Z=-X -> views X >= c[0]!)
	var b: Basis = {
		"plan":  Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)),
		"long":  Basis(Vector3(0, 0,  1), Vector3( 0, 1, 0), Vector3(-1, 0, 0)),
		"cross": Basis(Vector3(1, 0,  0), Vector3( 0, 1, 0), Vector3( 0, 0, 1)),
	}[ckind]
	var zid := str(j.get("zone", "bm_truce_square"))
	var at := (frames[zid] as Transform3D) * Transform3D(b, Vector3(float(c[0]), float(c[1]), float(c[2])))
	var off := maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.15))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.near = off
	cam.far = off + float(j.get("deep", 110.0))
	if sky != null and sky.env != null:
		# Clean neutral archival architectural drafting plate backdrop (kills horizon planet-ring bleed completely!)
		sky.env.background_mode = Environment.BG_COLOR
		sky.env.background_color = Color(0.88, 0.87, 0.83)
		sky.env.fog_enabled = false
		sky.env.fog_aerial_perspective = 0.0
		sky.env.volumetric_fog_enabled = false
		sky.env.glow_enabled = false
		sky.env.tonemap_exposure = float(_cut["bright"])


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Blakhed Meeting Grounds", extra_hud)
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p), not _batch_jobs.is_empty())
	elif not _batch_jobs.is_empty():
		_enter(active, true)
	_animate_rigs(dt)
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var mode_s := "DOUBLE MEETING" if bool(sim.call("is_double_meeting_time")) else ("TRUCE MOOT" if bool(sim.call("is_truce_moot_time")) else ("AUTUMN FAIR" if bool(sim.call("is_fair_racing_time")) else "Market Peace %d/100" % int(sim.get("market_peace"))))
			_clock_lbl.text = "Blakhed Meeting Grounds · %s · %s  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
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
		sim.call("trigger_truce_moot", bool(job.get("truce_moot", false)), true)
		sim.call("trigger_double_meeting", bool(job.get("double_meeting", false)), true)
		sim.call("trigger_cob_heat", bool(job.get("cob_heat", false)), true)
	# Snap racing cobs squarely onto the visible North/East straightaway for cob_heat showcase shots!
	if bool(job.get("cob_heat", false)) and zones.has("bm_fairfell") and (zones["bm_fairfell"] as Node3D).has_meta("fairfell_cobs"):
		var snap_angs: Array[float] = [-1.96, -1.42, -0.82, -0.18]
		var cobs_a: Array = (zones["bm_fairfell"] as Node3D).get_meta("fairfell_cobs")
		for ci in mini(cobs_a.size(), snap_angs.size()):
			(cobs_a[ci] as Dictionary)["ang"] = snap_angs[ci]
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
