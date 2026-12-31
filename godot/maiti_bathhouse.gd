extends "res://xanadu/xa_scene_base.gd"
## THE MĀITI-PHĀUNTAN HERO BATHHOUSE & ARISTOCRATIC RETREAT — "HOUSE OF THE MIGHTY FOUNTAIN"
## Standalone playable Godot 4.7.2 landmark sized 1:1 to Lake Erehwon's east shorefront
## (hot-bath:19 & baths quarter; local X in [-44,+46], Z in [-52,+52]; 8 zones, 34 rooms, 43 links).
##
## Features:
##   - Stepped cream-ivory opaline sinter terraces rising from Lake Erehwon Noble Quay & Moored Launch
##     through the Mighty Fountain Geyser Court, 14.5 m Star-Oculus Grand Public Hammam, Order of the
##     White Lily Sulfurous Cure Annex, Aristocratic Retreat Suites, Panoramic Dulcimer & Sorbet Loggia,
##     +10.8 m Stargazing Roof Gallery, and -3.6 m Geothermal Hypocaust + Hidden Smugglers' Sea-Cave!
##   - Real MakeHuman MPFB2 KratorSimCrowd (68 citizens incl. 3 scheduled traveling aristocratic
##     delegations arriving by launch!) with sculpted Xanadui silk-robed fallback (`mb_folk.gd`).
##   - Opt-In Role Flags (`KQuestFlags` loading `core/quest/roles/maiti-phauntan-bathhouse.json`):
##     defaults to generic stranger mode (`flags = {}`), unlocking `maiti.aristocratic_retreat_pass`
##     and `maiti.heir_incognito_parley` ONLY when their registered flags are granted!
##   - All 19 physical-verb gadgets + 3 Cross-Zone Linkages (Diverter Manifold -> Fountain/Cure/Suites;
##     Mooring Bell -> Steward & Dulcimer Dais; Contraband Sulfur Sluice -> Sea-Cave & Shore Beacon!).
##
## Run:
##   godot --path godot res://maiti_bathhouse.tscn
##   ... -- --no-gi --day=5 --hour=16.5 [--role-flag=origin.xanadu_noble]
##   ... -- --shot-batch=<abs>.json

const Plan := preload("res://maiti_bathhouse/mb_plan.gd")
const MbMats := preload("res://maiti_bathhouse/mb_mats.gd")
const MbZone := preload("res://maiti_bathhouse/mb_zone.gd")
const MbAudio := preload("res://maiti_bathhouse/mb_audio.gd")
const MbTouch := preload("res://maiti_bathhouse/mb_touch.gd")
const MbWords := preload("res://maiti_bathhouse/mb_words.gd")
const MbWares := preload("res://maiti_bathhouse/mb_wares.gd")
const MbSimLayer := preload("res://maiti_bathhouse/mb_sim_layer.gd")
const MbFolk := preload("res://maiti_bathhouse/mb_folk.gd")
const MbBodies := preload("res://maiti_bathhouse/mb_sim_bodies.gd")
const Crowd := preload("res://krator/sim_crowd.gd")
const Mats := preload("res://sanctum/sn_mats.gd")
const Light := preload("res://sanctum/sn_light.gd")
const Things := preload("res://sanctum/sn_things.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")

const SITE_PX := Vector2(876.0, 1508.0)
const DAY_OF_YEAR := 152

const BUILDERS := {
	"ghat_launch_quay":    "res://maiti_bathhouse/mb_z_ghat_launch_quay.gd",
	"fountain_forecourt":  "res://maiti_bathhouse/mb_z_fountain_forecourt.gd",
	"grand_hammam":        "res://maiti_bathhouse/mb_z_grand_hammam.gd",
	"white_lily_annex":    "res://maiti_bathhouse/mb_z_white_lily_annex.gd",
	"retreat_lobby":       "res://maiti_bathhouse/mb_z_retreat_lobby.gd",
	"aristocratic_suites": "res://maiti_bathhouse/mb_z_aristocratic_suites.gd",
	"dulcimer_pavilion":   "res://maiti_bathhouse/mb_z_dulcimer_pavilion.gd",
	"sulfur_hypocaust":    "res://maiti_bathhouse/mb_z_sulfur_hypocaust.gd",
}
const ORDER := Plan.ORDER
const DULCIMER_MODES := ["Lake Calm", "Pleasure-Dome Reel", "Pilgrim Kora Hymn"]
const MANIFOLD_MODES := ["Mighty Fountain Geyser", "White Lily Sulfurous Cure Pool", "Aristocratic Rosewater Suites"]

var mats: RefCounted = null
var zones := {}
var active := ""
var rooms: Array = []
var frames := {}
var hud: CanvasLayer = null
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3(-16.0, 0.1, 34.0)
var flags := {}
var chests := {}
var sim: Node3D = null
var folk: Node3D = null
var audio: Node = null
var touch: Node3D = null
var _mpfb_active := false
var _opt := {"zones": "", "gi": true, "rebake": false, "day": 5, "hour": 16.5}
var _title: Label = null
var _subt: Label = null
var _clock_lbl: Label = null
var _title_t := 0.0
var _seen := {}
var _popup_layer: CanvasLayer = null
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
	_setup_sky_and_roots(SITE_PX, 0.96, float(_opt["hour"]), 280.0)
	if sky != null:
		sky.day = DAY_OF_YEAR
	_setup_environment()

	frames = Plan.zone_frames()
	rooms = Plan.all_rooms_runtime()
	Things.data = "res://maiti_bathhouse/things.json"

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

	audio = MbAudio.new()
	audio.name = "MbAudio"
	add_child(audio)

	touch = MbTouch.new()
	touch.name = "MbTouch"
	add_child(touch)
	touch.call("setup", self)
	picker.add("maiti_bathhouse", func(c: Dictionary) -> Array: return touch.call("offers", c))
	_register_week_shortcuts()

	var start_pos := Vector3(-16.0, 0.1, 34.0)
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

	var c_mode := "MPFB2 KratorSimCrowd" if _mpfb_active else "Xanadui fallback (pieces/ absent)"
	print("MAITI BATHHOUSE READY in %d ms (zones=%d, citizens=%d, %s)" % [
		Time.get_ticks_msec() - t0, zones.size(), (sim.get("citizens") as Array).size() if sim != null else 0, c_mode
	])


func height_at(_x: float, _z: float) -> float:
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
	MbMats.add_all(mats)
	MbWares.register(mats)
	var keys: Array = ["brass", "gilt", "iron", "wood", "parch"]
	for k: String in (mats.get("added") as Dictionary).keys():
		if not keys.has(k):
			keys.append(k)
	mats.call("load_all", keys)
	print("MAITI BATHHOUSE %d materials loaded; missing %s" % [keys.size(), str(mats.get("missing"))])
	for id: String in scripts:
		var z: Node3D = MbZone.new()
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
	# Set warm golden-subtropical Erehwon directional sun STRICTLY on open lakefront & loggia zones!
	if sky != null and sky.get("sun") is DirectionalLight3D:
		var sun: DirectionalLight3D = sky.get("sun")
		var open_mask := (
			(1 << (1 + ORDER.find("ghat_launch_quay")))
			| (1 << (1 + ORDER.find("fountain_forecourt")))
			| (1 << (1 + ORDER.find("dulcimer_pavilion")))
			| (1 << 19)
		)
		sun.light_cull_mask = open_mask
		sun.shadow_caster_mask = open_mask
		sun.light_energy = 2.60
		sun.light_color = Color(1.0, 0.92, 0.78)
		sun.rotation_degrees = Vector3(-36.0, -32.0, 0.0)


func _build_sim() -> void:
	sim = MbSimLayer.new()
	sim.name = "MbSim"
	add_child(sim)
	sim.call("init_sim", true)
	sim.call("jump_to", int(_opt["day"]), float(_opt["hour"]))
	if enable_crowd and MbBodies.pieces_present():
		crowd = Crowd.new()
		crowd.name = "MbCrowd"
		crowd.set("spawn_specs", MbBodies.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 8)
		crowd.set("cull_dist", 120.0)
		crowd.set("mid_mesh_dist", 9.0)
		crowd.set("far_mesh_dist", 18.0)
		add_child(crowd)
		_mpfb_active = true
	folk = MbFolk.new()
	folk.name = "MbFolk"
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
	env.glow_bloom = 0.12
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0020
	env.volumetric_fog_emission_energy = 0.0


func _pois() -> Array:
	var raw := [
		["Lake Erehwon Noble Quay & Moored Launch", Vector3(-16.0, 0.1, 34.0), 180.0],
		["Opaline Sinter Cascades & Mighty Fountain", Vector3(0.0, 1.3, 19.5), 180.0],
		["Public Samovar & Spiced-Tea Arbor", Vector3(21.0, 1.3, 19.0), 180.0],
		["14.5 m Grand Octagonal Public Hammam", Vector3(0.0, 2.5, -1.0), 180.0],
		["Order of the White Lily Cure Pool", Vector3(15.0, 2.5, -6.0), -90.0],
		["White Lily Herbal Infusion Alembic", Vector3(31.0, 2.5, -4.0), 180.0],
		["Retreat Lobby & Jade-Tally Registry Desk", Vector3(-17.0, 3.3, 2.0), 180.0],
		["Sultan/Vizier Emerald Salsabil Suite", Vector3(-24.0, 4.3, -12.0), 180.0],
		["Guildmaster Hammered Copper-Tub Suite", Vector3(-4.0, 4.3, -27.0), 180.0],
		["Veiled Envoy's Harem Lattice Suite", Vector3(15.0, 4.3, -29.5), -90.0],
		["Panoramic Dulcimer & Sorbet Loggia (+7.4 m)", Vector3(-23.0, 7.5, 4.0), -45.0],
		["Stargazing Roof Gallery (+10.8 m)", Vector3(-25.0, 10.9, -15.0), 0.0],
		["Under-Pool Glass Floor-Eye (-3.6 m)", Vector3(0.0, -3.5, -7.5), 0.0],
		["Geothermal Spring-Head Diverter Manifold (-3.6 m)", Vector3(1.0, -3.5, -24.5), 180.0],
		["Contraband Sulfur Sluice & Smugglers' Cave", Vector3(22.0, -3.5, -7.0), -90.0],
	]
	var out: Array = []
	for r: Array in raw:
		out.append({"label": r[0], "walk": true, "walk_pos": r[1], "yaw_deg": float(r[2]), "pitch_deg": -3.0})
	return out


func _register_week_shortcuts() -> void:
	if ui == null:
		return
	var jump_days := [
		["mb_d1", "Jump to Manḍē 08:30 (Pipe Descaling & Pilgrim Dawn Bath)", "1", 1, 8.5],
		["mb_d2", "Jump to Ṭyūsḍē 10:30 (Goldsmiths' Guild Launch Arrival!)", "2", 2, 10.5],
		["mb_d3", "Jump to Vensḍē 14:00 (White Lily Formal Petition)", "3", 3, 14.0],
		["mb_d4", "Jump to Tarsḍē 22:00 (Heir's Incognito Night Launch & Lattice Suite!)", "4", 4, 22.0],
		["mb_d5", "Jump to Firaiḍē 16:30 (Vizier & Pleasure-Dome Grand Salon!)", "5", 5, 16.5],
		["mb_d6", "Jump to Sa'arḍē 22:45 (Evening Salon & Contraband Sulfur Boat!)", "6", 6, 22.75],
		["mb_d0", "Jump to Sanḍē 09:30 (Departure Launches & Quiet Steam)", "7", 0, 9.5],
	]
	for q: Array in jump_days:
		var d_i := int(q[3]); var hr := float(q[4]); var lbl := str(q[1])
		ui.call("register_shortcut", str(q[0]), "7-Day Bathhouse Schedule", lbl, str(q[2]), KEY_NONE, func() -> void:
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
	_title.modulate = Color(0.96, 0.92, 0.80, 0.0)
	cl.add_child(_title)
	_subt = Label.new()
	_subt.position = Vector2(28, 108)
	_subt.add_theme_font_size_override("font_size", 14)
	_subt.modulate = Color(0.68, 0.92, 0.88, 0.0)
	cl.add_child(_subt)
	_clock_lbl = Label.new()
	_clock_lbl.position = Vector2(28, 22)
	_clock_lbl.add_theme_font_size_override("font_size", 15)
	_clock_lbl.modulate = Color(0.96, 0.90, 0.72, 0.92)
	cl.add_child(_clock_lbl)


func _init_chests() -> void:
	for cid: String in MbWares.CHESTS:
		var spec: Dictionary = MbWares.CHESTS[cid]
		var inv := KInventory.new(24.0)
		for it: Dictionary in (spec["items"] as Array):
			inv.call("add", str(it["id"]), int(it["n"]))
		chests[cid] = {"id": cid, "title": str(spec["title"]), "inv": inv}


func _zone_at(p: Vector3) -> String:
	for r: Dictionary in rooms:
		if (r["box"] as AABB).has_point(p):
			return str(r["zone"])
	return active if active != "" else "ghat_launch_quay"


func _enter(zid: String, instant := false) -> void:
	if zid == "" or (zid == active and not instant):
		return
	active = zid
	var spec: Dictionary = Plan.ZONES.get(zid, {})
	if sky != null and sky.env != null:
		var is_out := bool(spec.get("outside", false))
		var sk := float(spec.get("sky", 0.14))
		var hr := float(sim.get("hour")) if sim != null else 16.5
		var is_night := (hr >= 20.5 or hr < 5.5)
		sky.env.ambient_light_sky_contribution = (0.28 if is_night else 0.88) if is_out else minf(0.18, sk)
		sky.env.ambient_light_color = (spec.get("fog", Color(0.2, 0.2, 0.2)) as Color)
		sky.env.ambient_light_energy = (0.34 if is_night else 0.86) if is_out else (0.16 if sk < 0.12 else 0.26)
		if sky.get("sun") is DirectionalLight3D and is_out:
			var sun := sky.get("sun") as DirectionalLight3D
			sun.light_energy = 0.22 if is_night else (2.45 if hr < 17.5 else 1.75)
			sun.rotation_degrees = Vector3(-18.0 if hr >= 17.0 else -36.0, -32.0, 0.0)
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


func observe_msg(title_s: String, body_s: String) -> void:
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", title_s, body_s)


func note(id: String) -> void:
	var n: Dictionary = MbWords.note(id)
	observe_msg(str(n["title"]), str(n["body"]))


func open_chest(cid: String) -> void:
	if chests.has(cid) and touch != null and touch.get("bag") != null:
		var ch: Dictionary = chests[cid]
		sound("coin", eye_feet() + Vector3(0, 1.0, 0), 0.55)
		(touch.get("bag") as Node).call("open_store", {
			"id": cid, "inv": ch["inv"], "label": str(ch["title"]),
			"note": "Māiti-Phāuntan Bathhouse & Harbour stores.",
			"sealed": false,
		})


# ==============================================================================
# ALL 19 PHYSICAL-VERB GADGETS & 3 CROSS-ZONE LINKAGES!
# ==============================================================================

## Gadget #1 + Cross-Zone Link #2: Noble Launch Mooring Bell -> summons Steward & Dulcimer musicians!
func action_launch_bell() -> void:
	flags["launch_bell_rung"] = true
	sound("bell", Vector3(-15.6, 2.2, 35.6), 1.0)
	var steward := str(sim.call("summon_launch_welcome")) if sim != null else "the Retreat Steward"
	observe_msg("Noble Launch Mooring Bell — Welcome Signal Rung",
		"The Erehwon bronze bell rings across Lake Erehwon's cove. Along the Palanquin Ramp lanterns brighten, %s hastens to the Screening Gatehouse, and up on the +7.4 m Dulcimer Loggia the musicians strike up a welcoming suite!" % (steward if steward != "" else "the Retreat Steward"))


## Gadget #2: Ālph Bridgehead Toll & Corrosion Ledger
func action_bridge_ledger() -> void:
	flags["bridge_ledger_read"] = true
	sound("coin", Vector3(21.6, 1.2, 30.6), 0.65)
	note("bridge_toll_ledger")


## Gadget #3: Pilgrims' Lustral Bathing Steps
func action_lustral_steps() -> void:
	flags["lustral_blessed"] = true
	sound("water", Vector3(0.0, 0.2, 36.2), 0.85)
	observe_msg("Pilgrims' Lustral Bathing Steps (+15 Warmth & Cleanliness)",
		"Warm thirty-eight-degree mineral water sluices gently over your wrists and face before meeting Lake Erehwon's cool ripples — the traditional lustral wash of pilgrims bound east for the Flashing Eye sanctuary.")


## Gadget #4: Mighty Fountain Sinter Basin & Pressure Gauge
func action_fountain_gauge() -> void:
	flags["fountain_vented"] = true
	var mode_i := int(flags.get("manifold_mode", 0))
	sound("geyser", Vector3(0.0, 2.8, 13.4), 1.0)
	var extra := " Because the Hypocaust Diverter Manifold is locked to the Mighty Fountain, the geyser roars nine metres skyward in sunlit mist!" if mode_i == 0 else " Pressure is currently diverted toward %s in the Hypocaust below." % MANIFOLD_MODES[mode_i]
	var n := MbWords.note("fountain_gauge")
	observe_msg(str(n["title"]), str(n["body"]) + "\n\n" + extra)


## Gadget #5: Public Samovar & Spiced Ginger-Mint Tea Tap (4 qud via KMoney -> KInventory!)
func action_samovar_tea() -> void:
	flags["tea_poured"] = true
	sound("water", Vector3(21.0, 2.2, 10.6), 0.80)
	var paid := 0
	if sim != null and sim.get("money") != null:
		paid = int((sim.get("money") as RefCounted).call("pay", "player_purse", "maiti_bathhouse_treasury", 400, "Samovar ginger-mint tea"))
	if paid > 0 and touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "mb_ginger_tea", 1)
	observe_msg("Public Samovar — Hot Ginger-Mint Tea Poured (4 qud)",
		"Steam curls off a glazed celadon cup of sharp ginger, wild lake mint, and citrus peel. Added Lake-Shore Ginger-Mint Tea to your bag.")


## Gadget #6: Grand Hammam Heated Marble *Göbek Taşı*
func action_gobek_tasi() -> void:
	flags["gobek_rested"] = true
	sound("salsabil", Vector3(0.0, 3.2, -8.0), 0.85)
	observe_msg("Heated Marble Göbek Taşı (+25 Vigor Restored)",
		"You rest upon the warm gold-veined travertine navel-stone as twenty-four turquoise star-oculi pour slow slanted shafts of sunlight through fragrant mineral steam.")


## Gadget #7: Copper *Kurna* Hot & Cold Mixing Taps
func action_kurna_taps() -> void:
	flags["kurna_mixed"] = true
	sound("water", Vector3(-10.8, 3.3, -4.0), 0.90)
	note("kurna_taps")


## Gadget #8: Perfumed Cedar-Saffron Oil & Pumice Rubbing Bench (18 qud via KMoney!)
func action_oil_rub() -> void:
	flags["oil_bought"] = true
	sound("coin", Vector3(-7.6, 3.3, -20.6), 0.80)
	var paid := 0
	if sim != null and sim.get("money") != null:
		paid = int((sim.get("money") as RefCounted).call("pay", "player_purse", "maiti_bathhouse_treasury", 1800, "Cedar-saffron massage oil"))
	if paid > 0 and touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "mb_cedar_oil", 1)
	observe_msg("Cedar-Saffron Massage Oil Purchased (18 qud)",
		"The hammam attendant seals a warm glass phial of Māiti-Phāuntan cedarwood and saffron rubbing oil and hands it over beside a block of volcanic pumice.")


## Gadget #9: White Lily Sulfurous Cure Pool & Petition Scroll
func action_cure_petition() -> void:
	flags["petition_read"] = true
	sound("water", Vector3(20.0, 3.0, -6.0), 0.75)
	var boosted := int(flags.get("manifold_mode", 0)) == 1
	var extra := "\n\n[Cross-Zone Active] Extra mineral flow from the Hypocaust Diverter Manifold is raising rich therapeutic sage steam across the White Lily pool!" if boosted else ""
	var n := MbWords.note("cure_pool_petition")
	observe_msg(str(n["title"]), str(n["body"]) + extra)


## Gadget #10: White Lily Herbal Infusion Alembic (crafts mb_lily_salts!)
func action_herbal_alembic() -> void:
	flags["alembic_distilled"] = true
	sound("water", Vector3(31.8, 3.4, -9.8), 0.85)
	if touch != null and touch.get("inv") != null:
		(touch.get("inv") as RefCounted).call("add", "mb_lily_salts", 1)
	observe_msg("White Lily Herbal Alembic — Cure Bath-Salts Distilled",
		"Warm copper condensate trickles into the celadon receiver, crystallizing into pale sage sky-poppy and camomile cure salts. Added White Lily Cure Salts to your bag.")


## Gadget #11: Bath-Master's Jade-Tally & Guest Register Desk (consults KQuestFlags!)
func action_jade_tally_desk() -> void:
	flags["tally_checked"] = true
	sound("coin", Vector3(-16.8, 4.3, -3.8), 0.85)
	var sd: Dictionary = sim.call("resolve_steward_dialogue") if sim != null else {"unlocked": false, "text": MbWords.dialogue("steward_generic_bather")}
	if bool(sd["unlocked"]):
		flags["retreat_pass_held"] = true
		observe_msg("Bath-Master's Jade-Tally Desk — Aristocratic Standing Recognized", str(sd["text"]))
		return
	# Generic traveler mode: courteous bathhouse welcome + option to buy Jade Retreat Pass for 85 qud!
	if not bool(flags.get("retreat_pass_held", false)) and sim != null and sim.get("money") != null:
		var paid := int((sim.get("money") as RefCounted).call("pay", "player_purse", "maiti_retreat_till", 8500, "Jade Retreat Pass"))
		if paid > 0:
			flags["retreat_pass_held"] = true
			if touch != null and touch.get("inv") != null:
				(touch.get("inv") as RefCounted).call("add", "mb_jade_pass", 1)
	observe_msg("Bath-Master's Jade-Tally Desk — Guest Register",
		str(sd["text"]) + "\n\n[Jade Retreat Pass Purchased — 85 qud recorded in maiti_retreat_till; nephrite tally added to bag.]")


## Gadget #12: Aristocratic Perfume & Silk Hammam Robe Wardrobe
func action_silk_wardrobe() -> void:
	flags["wearing_silk_robe"] = not bool(flags.get("wearing_silk_robe", false))
	sound("salsabil", Vector3(-32.0, 4.4, 9.0), 0.55)
	var on := bool(flags["wearing_silk_robe"])
	observe_msg("Aristocratic Silk Hammam Wardrobe",
		"You wrap a gold-trimmed Xanadui silk lounge robe scented with Erehwon rosewater and sandalwood around your shoulders." if on else
		"You fold the gold-trimmed silk lounge robe neatly back into the cedar press.")


## Gadget #13: Sultan/Vizier Emerald Plunge *Salsabil* Valve
func action_salsabil_valve() -> void:
	flags["salsabil_open"] = not bool(flags.get("salsabil_open", false))
	sound("salsabil", Vector3(-25.0, 5.4, -20.8), 1.0)
	var on := bool(flags["salsabil_open"])
	var suite_boost := int(flags.get("manifold_mode", 0)) == 2
	var extra := " With the Hypocaust Manifold routed upstairs, rose-scented geothermal steam billows luxuriantly off the marble baffles!" if suite_boost else ""
	observe_msg("Emerald Suite Rosewater Salsabil Valve",
		("Hot spring water scented with rose attar cascades down the carved marble ripple-chute into the emerald plunge basin." + extra) if on else
		"You ease the brass rosewater valve down to a quiet trickle along the marble ripples.")


## Gadget #14: Veiled Envoy's *Harem* Lattice Eavesdrop Screen (consults KQuestFlags!)
func action_harem_lattice() -> void:
	flags["lattice_checked"] = true
	sound("salsabil", Vector3(19.4, 5.4, -30.8), 0.45)
	var ed: Dictionary = sim.call("resolve_envoy_dialogue") if sim != null else {"unlocked": false, "text": MbWords.dialogue("envoy_generic_dismissal")}
	var title_s := "Veiled Envoy's Lattice Suite — Private Heir Parley" if bool(ed["unlocked"]) else "Carved Rosewood Harem Lattice Screen"
	observe_msg(title_s, str(ed["text"]))


## Gadget #15: Hammered Dulcimer & Musicians' Dais (3 live Xanadui audio modes!)
func action_dulcimer_mode() -> void:
	var nxt := (int(flags.get("dulcimer_mode", -1)) + 1) % DULCIMER_MODES.size()
	flags["dulcimer_mode"] = nxt
	flags["dulcimer_played"] = true
	var snds := ["dulcimer_calm", "dulcimer_reel", "dulcimer_hymn"]
	sound(snds[nxt], Vector3(-29.2, 8.6, 2.2), 1.0)
	observe_msg("Hammered Dulcimer Dais — Mode: %s" % DULCIMER_MODES[nxt],
		"Felt-tipped hammers sweep the seventy-two brass strings, sending '%s' shimmering out across the turquoise domes and evening breeze of Lake Erehwon." % DULCIMER_MODES[nxt])


## Gadget #16: Inlaid *Nard* Backgammon & Mountain-Snow Sorbet Table (20 qud KMoney wager!)
func action_nard_wager() -> void:
	flags["nard_played"] = true
	sound("dice", Vector3(-19.0, 8.2, 5.2), 0.95)
	var rounds := int(flags.get("nard_rounds", 0)) + 1
	flags["nard_rounds"] = rounds
	var won := (rounds % 2 == 1)
	if sim != null and sim.get("money") != null:
		if won:
			(sim.get("money") as RefCounted).call("pay", "maiti_retreat_till", "player_purse", 2000, "Nard dice wager win")
		else:
			(sim.get("money") as RefCounted).call("pay", "player_purse", "maiti_retreat_till", 2000, "Nard dice wager stake")
	observe_msg("Inlaid Nard & Mountain-Snow Sorbet Table (%s)" % ("Won +20 qud!" if won else "Lost -20 qud"),
		"Ivory dice clatter across the mother-of-pearl board between spoons of pomegranate mountain-snow sorbet. " +
		("Double sixes! The Erehwon magnate laughs and slides twenty qud across the walnut rail." if won else "The syndic bears off his last stone cleanly and collects twenty qud with a courtly bow."))


## Gadget #17 + Cross-Zone Link #1: Geothermal Spring-Head Diverter Manifold!
func action_diverter_manifold() -> void:
	var nxt := (int(flags.get("manifold_mode", 0)) + 1) % MANIFOLD_MODES.size()
	flags["manifold_mode"] = nxt
	flags["manifold_turned"] = true
	sound("valve", Vector3(1.0, -2.0, -30.5), 1.0)
	observe_msg("Geothermal Diverter Manifold -> %s" % MANIFOLD_MODES[nxt],
		"The heavy cast-bronze wheel groans a quarter-turn, routing sixty-eight-degree volcanic spring pressure straight into the %s! Distant copper mains thrum up through the basalt piers." % MANIFOLD_MODES[nxt])


## Gadget #18: Under-Pool Turquoise Glass Floor-Eye & Dropped Gold Signet Ring!
func action_underpool_eye() -> void:
	flags["underpool_inspected"] = true
	if not bool(flags.get("found_signet_ring", false)):
		flags["found_signet_ring"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "mb_signet_ring", 1)
	sound("coin", Vector3(0.0, -3.4, -4.05), 0.90)
	observe_msg("Under-Pool Glass Floor-Eye — Gold Signet Ring Recovered!",
		"Sunlight ripples through the backlit turquoise pool lens directly overhead as silhouettes drift across the Grand Hammam above. Reaching into the bronze overflow grille at your feet frees a heavy Erehwon Guild Gold Signet Ring!")


## Gadget #19 + Cross-Zone Link #3: Contraband Sulfur Sluice Damper & Smuggler's Tally-Bit!
func action_contraband_sluice() -> void:
	flags["contraband_sluice_open"] = true
	if not bool(flags.get("found_smuggler_tally", false)):
		flags["found_smuggler_tally"] = true
		if touch != null and touch.get("inv") != null:
			(touch.get("inv") as RefCounted).call("add", "mb_smuggler_tally", 1)
	sound("sluice", Vector3(22.0, -2.2, -2.2), 1.0)
	observe_msg("Contraband Sulfur Sluice Opened — Tally-Bit Secured!",
		"Pulling the brass damper flushes lemon-yellow sublimed sulfur blooms down the off-ledger chute toward the Sea-Cave cask rack and triggers the shuttered green boat beacon out on the East Shore Rocks! You pocket a notched Sulfur-Smuggler's Tally-Bit as proof.")


func _unhandled_input(ev: InputEvent) -> void:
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
	var zid := str(j.get("zone", "ghat_launch_quay"))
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
		sky.env.tonemap_exposure = float(_cut["bright"])


var _batch_sync := false


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	var extra_hud := str(sim.call("clock_str")) if sim != null else ""
	_tick_shots_and_cam(dt, "Māiti-Phāuntan Hero Bathhouse", extra_hud)
	if _batch_sync:
		_batch_sync = false
		_enter(active, true)
		if not _cut.is_empty() and sky != null and sky.env != null:
			sky.env.volumetric_fog_enabled = false
			sky.env.glow_enabled = false
			sky.env.tonemap_exposure = float(_cut["bright"])
			sky.env.ambient_light_sky_contribution = 0.85
			sky.env.ambient_light_energy = 0.92
	if not _batch_jobs.is_empty() and ui != null:
		ui.set("visible", false)
		var pill: Variant = ui.get("show_pill")
		if pill is Control:
			(pill as Control).visible = false
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
	elif not _batch_lock.is_empty():
		cam.global_position = _batch_lock["eye"] as Vector3
		cam.look_at(_batch_lock["at"] as Vector3, Vector3.UP)
	var p := cam.global_position if not walk_mode else walker.global_position + Vector3(0, 1.0, 0)
	if _cut.is_empty():
		_enter(_zone_at(p))
	if sim != null:
		if _batch_jobs.is_empty():
			sim.call("step_minutes", dt * 0.35)
		if _clock_lbl != null:
			var bal := int((sim.get("money") as RefCounted).call("balance", "player_purse")) / 100
			_clock_lbl.text = "Māiti-Phāuntan Bathhouse · %s · %d qud  |  [E] Use  [Alt] All  [Ctrl] Loot  [I] Bag" % [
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
	_batch_sync = true
