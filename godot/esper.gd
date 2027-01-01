extends Node3D
## Godot-native Esper (`res://esper.tscn`; settlements/esper/PLAN.md): the walled town and caravan stop on the Bruk cedra at
## scale model px 1037,1085 (763 m), about 800 people, under raid by the Bani Qaht. Built in Godot from data made once in
## Python and node (godot/data/esper: ground.json, near.bin, mid.bin, esper-laid.json) and the packed kits; no HTML step.
## Skywatch's composition (godot/skywatch.gd): sky, ground, water, town, walker and avatar, CLI and --shot-batch.
##   Keys: W A S D walk (Shift run, Space jump), right mouse look, F walk/fly, Q/E fly down/up, [ ] clock, H HUD, E talk (Rigo at
##   his post, Kamal at the raiding camp 1.1 km NE) or search a body, L salt a body (two salt) so it keeps.
##   CLI (after '--'): --hour=  --day=  --eye=x,y,z --at=x,y,z  --walk=x,z  --yaw=deg  --fly  --hide-ui  --no-crowd
##                     --shot=<png>  --shot-batch=<json: [{out, wait, hour, clock_rate, eye, at, walk_pos, yaw_deg, pitch_deg, fly, hide_ui, carrier, carrier_dist, carrier_walking}]>

const SkyScript := preload("res://krator/sky.gd")
const EsperGround := preload("res://esper/es_ground.gd")
const EsperTown := preload("res://esper/es_town.gd")
const EsperSim := preload("res://esper/es_sim_layer.gd")
const EsperHost := preload("res://esper/es_host.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
const EsperInteriors := preload("res://esper/es_interiors.gd")
const KSeats := preload("res://krator/kseats.gd")
const EsperDesert := preload("res://esper/es_desert.gd")
const KParty := preload("res://krator/party/kparty.gd")
const KPartyLaw := preload("res://krator/party/kparty_law.gd")
const KCrime := preload("res://krator/crime.gd")
const KratorNpcTalk := preload("res://krator/npc_talk.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const EsperHeroes := preload("res://esper/es_heroes.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const CaptivePanel := preload("res://krator/party/captive_panel.gd")

const SITE_PX := Vector2(1037, 1085)

var repo_root := ""
var sky: Node3D = null
var ground: RefCounted = null
var town: RefCounted = null
var sim: Node3D = null
var crowd: Node3D = null
var interiors: RefCounted = null
var desert: Node3D = null
var _cli_no_desert := false
var _light_acc := 1.0
var _light_ms := -1.0       # a live scene's budget for the doors and lamps made in a tick (xanadu_open.gd); < 0: all at once
var _light_waiting := 0     # those left: the next frame goes on with them
var world_root: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var flora_root: Node3D = null
var town_root: Node3D = null
var wall_root: Node3D = null
var people_root: Node3D = null

var walker: CharacterBody3D = null
var hazard_world: KHazardWorld = null
var cam: Camera3D = null
var host: Node = null           # esper/es_host.gd (KratorHostUI)
var talk: CanvasLayer = null    # the shared talk window (krator/npc_talk.gd): E near a hero
var party: Node3D = null        # the player's party (krator/party/kparty.gd), made when a hero joins: the player walked by hand, the hero
var party_hud: CanvasLayer = null
var _trade_win: Control = null              # the trade screen at the market (krator/items/trade_window.gd)
var _trade_layer: CanvasLayer = null
var law: Node = null            # krator/party/kparty_law.gd: the fallen left as bodies to search, the town's law over them
var hero: Node3D = null         # the hero who joined (Rigo, or Kamal)
var captives: Node = null       # krator/party/kcaptives.gd: raiders taken out cold in Rigo's defence, held at the watch house
var captive_ui: PanelContainer = null
var heroes: Node3D = null       # esper/es_heroes.gd: Rigo and Kamal on their own figures, talked to, joining
var venture := ""               # what the party is out for: "defence" (Rigo's) or "raid" (Kamal's); "" none
const PARTY_WALK := 1.9         # m/s walked by hand in the party (the Party Yard's pace); shift runs
const PARTY_RUN := 4.4
var _lmb_down := Vector2(-1, -1)
var walk_mode := true
var first_person := true
var speed_mult := 1.0
var yaw := 0.0
var pitch := -0.08
var _vel_y := 0.0
var clock_rate := 0.0
var stats := {}
var metrics := {}
var enable_crowd := true
var _cli_no_shadows := false
var _cli_no_skirts := false
var _cli_ground_debug := 0
var _cli_no_ssao := false

var _cli_hour := -1.0
var _cli_raid_at := -1.0   # --raid-at=<hour>: the Bani Qaht come at the outer gardens at that hour of the start day (shots, demos)
var _cli_raid_outcome := ""   # --raid-outcome=broken|passed|tolled|mauled: fix that raid's outcome (demos)
var _cli_day := -1.0
var _cli_eye := Vector3.ZERO
var _cli_at := Vector3.ZERO
var _cli_has_eye := false
var _cli_walk := Vector2(INF, INF)
var _cli_yaw := INF
var _cli_fly := false
var _cli_hide_ui := false
var _shot_path := ""
var _batch_jobs: Array = []
var _batch_i := -1
var _batch_wait := 0
var _shot_frames := 0
var polities: KSimWorldPolities = null
var governance: KSimGovernance = null
var polity_hud: KSimPolityHud = null


## THE SITE (settlements/solta/PLAN.md section 3: Solta's scene extends this one and overrides these); Esper's by default
func _settlement_polity_id() -> String:
	return "esper"


func _site_px() -> Vector2:
	return SITE_PX


func _site_pressure() -> float:
	return 1.45


func _site_data_dir() -> String:
	return "res://data/esper/"


func _site_laid_file() -> String:
	return "esper-laid.json"


func site_title() -> String:
	return "Esper — the walled town and caravan stop on the Bruk cedra"


func site_subtitle() -> String:
	return "Esper, the walled town on the Bruk cedra · click a townsperson to see theirs"


func _ready() -> void:
	repo_root = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	_parse_cli_args()
	_setup_sky()
	_setup_world()
	_setup_walker_and_camera()
	_setup_desert()
	_setup_hud()
	_setup_talk()
	_setup_polity_governance()
	_apply_initial_view()


func _setup_polity_governance() -> void:
	polities = KSimWorldPolities.build_canonical_world()
	var pid := _settlement_polity_id()
	governance = polities.governances.get(pid) as KSimGovernance
	polities.step_world_day(1)
	polity_hud = KSimPolityHud.new()
	polity_hud.name = "PolityHud"
	add_child(polity_hud)
	polity_hud.setup(polities, pid, not _cli_hide_ui)


## the talk window over Esper's crowd and its heroes (es_heroes.gd): E near Rigo or Kamal talks; a yes to either makes
## the party and sets the raid going, on that hero's side
func _setup_talk() -> void:
	if crowd == null or sim == null:
		return
	talk = KratorNpcTalk.new()
	talk.name = "Talk"
	add_child(talk)
	talk.call("setup", crowd, cam, null)
	talk.set("sim_layer", sim)
	sim.connect("hero_recruited", _on_hero_recruited)
	sim.connect("body_made", _on_body_made)
	sim.connect("raid_struck", _on_raid_struck)
	sim.connect("trade_requested", func(_pid: String) -> void: open_esper_trade())
	heroes = EsperHeroes.new()
	people_root.add_child(heroes)
	heroes.call("setup", self, sim, talk)


func _on_hero_recruited(ci: int) -> void:
	if ci == int(sim.call("hero_index", "kamal")):
		start_raid_with_kamal()
	else:
		start_defence(ci)


## one who fell is a body now (es_dead.gd): what the party could search of him is searched there
func _on_body_made(fallen: Node3D, body: Node3D) -> void:
	if law != null:
		law.call("rebind_body", fallen, body)


## the player's party: the player walked by hand (first person, its own body), and the hero beside (hero_id "": the
## player alone, a game's start in a place without Esper's town sim: oidong.gd, krator/kgame.gd)
func _make_party(hero_id: String, who: Dictionary = {}) -> void:
	if party == null:
		party = KParty.new()
		party.name = "Party"
		party.set_meta("stepped_by_host", true)
		party.set("ground_y", Callable(self, "height_at"))
		people_root.add_child(party)
		var at: Vector3 = walker.global_position
		var me: Node3D = party.call("add_member", who if not who.is_empty() else PlayerAvatar.get_active_preset(), Vector3(at.x, height_at(at.x, at.z), at.z), yaw + PI)
		if me != null:
			me.set("manual", true)
		party.set("first_person", true)
		party.set("own_body", true)
		party_hud = PartyHud.new()
		party_hud.set("party", party)
		add_child(party_hud)
		# (the Party Yard's key hints would sit on Esper's own top bar, and its keys are not Esper's)
		var ph_hint := party_hud.get("hint") as Label
		if ph_hint != null:
			ph_hint.visible = false
		if sim != null:
			sim.set("fight_party", party)
	if heroes != null and hero_id != "":
		hero = heroes.call("join", hero_id, party)
	var dl: Node = sim.get("dead_layer") if sim != null else null
	if dl != null:
		dl.set("party", party)


## whose side the party fights on: the town's (Rigo) or the band's (Kamal); each hero is cold after to the other's friend
func _set_side(side: String) -> void:
	sim.set("sided", side)
	sim.set("fight_side", side)
	if sim.get("fight") != null:
		(sim.get("fight") as Node).set("party", party)
		(sim.get("fight") as Node).set("party_side", side)


## Rigo joins the player in a party, and the raiders are called on the fields: the two walk out to meet them and fight
## beside the lancers (esper/es_fight.gd takes the party in). -> the raid, or {} if none could be made
func start_defence(_ci: int) -> Dictionary:
	_make_party("rigo")
	venture = "defence"
	_set_side("town")
	# the raid: the Bani Qaht at the outer gardens within the quarter hour (the clock set going if it was held)
	if clock_rate <= 0.0:
		clock_rate = _one_x()
	var r: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + 16.0)
	if party_hud != null:
		party_hud.call("say", "Rigo joins you. The raiders come for the outer gardens: follow him out.")
	return r


## the clock's 1x, game seconds a real second: KGamePace's day (a game day in 60 real minutes), at which the town walks at
## its drawn speed. "]" starts the clock there, then fourfold steps to look ahead; "[" steps back to 1x, then holds it
static func _one_x() -> float:
	return KGamePace.game_min_per_s() * 60.0


## Kamal joins the player, and the band rides on the gardens now, from the raiding camp: the party runs in with them and
## fights on the raiders' side. The clock goes at real time (the riders and the party keep the same pace), the contact
## timed for a party that runs straight there
func start_raid_with_kamal() -> Dictionary:
	_make_party("kamal")
	venture = "raid"
	_set_side("raiders")
	clock_rate = _one_x()
	var rc: Vector2 = sim.get("raid_camp")
	# (the fields they go for are the ones nearest the camp: the distance is known before the raid is made)
	var probe: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + 60.0, rc)
	if probe.is_empty():
		return probe
	sim.set("raid", {})
	(sim.get("raids") as Array).pop_back()
	var dist: float = rc.distance_to(probe["target_pt"] as Vector2)
	# (in game minutes at the game's pace: the band's canter to where it dismounts and its run in from there, or the party's run.
	# The old figures were for a game minute a real minute: at the 72-minute day the band was at the gardens as it set out)
	var dsm: float = EsperSim.DISMOUNT_M
	var lead_min: float = maxf(dist / PARTY_RUN * KGamePace.game_min_per_s() + 2.0, (dist - dsm) / EsperSim.RIDE_M_MIN + dsm / EsperSim.RUN_M_MIN + 0.5)
	var r: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + lead_min, rc)
	r["with_player"] = true
	if party_hud != null:
		party_hud.call("say", "Kamal rides with you: the band goes for the outer gardens now. Run with them (shift).")
	return r


## a raid struck with the player among the raiders: Kamal pays the cut out of the take, into the player's pack
## the trade screen at the market: its stock, its till and your purse on the sim's accounts, every trade booked in the
## town's ledger (es_sim_layer.gd shop_record, book_player_trade)
func open_esper_trade() -> void:
	if sim == null:
		return
	var shop: Dictionary = sim.call("shop_record")
	if shop.is_empty():
		return
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, n: int, _r: Dictionary) -> void:
			sim.call("book_player_trade", kind, good, n))
	_trade_win.call("bind", sim.get("kmoney"), shop, sim.call("get_player_inv"), "player")
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))


func _on_raid_struck(r: Dictionary) -> void:
	if venture != "raid" or not bool(r.get("with_player", false)) or party == null:
		return
	var take: Dictionary = r.get("take", {})
	var riders: float = maxf(1.0, float(r.get("riders", 30)))
	var ms: Array = party.get("members")
	var me: Node3D = ms[0] if not ms.is_empty() else null
	var got: Array = []
	if me != null:
		var inv: RefCounted = me.get("inv")
		for g: String in take:
			var q: float = float(take[g]) / riders * float(sim.get("cut_shares"))
			if q < 0.05:
				continue
			var gid := "esper_%s" % g
			if not KItems.has_item(gid):
				KItems.register_goods({gid: {"label": g.capitalize(), "unit_kg": 1.0, "food": g in ["grain", "dates", "bread"], "stack": 50}})
			inv.call("add_bulk", gid, snappedf(q, 0.1))
			got.append("%.1f %s" % [q, g])
	var line := "The raid is %s. " % str(r.get("outcome", ""))
	if got.is_empty():
		line += "Nothing taken: there is no cut."
	else:
		line += "Kamal gives you your cut: %s." % ", ".join(got)
	r["cut"] = got
	if party_hud != null:
		party_hud.call("say", line)


## the raid gone home: the hero leaves the party and goes back to his post (the player walks on alone)
func _end_venture() -> void:
	if heroes != null and party != null:
		heroes.call("release", party)
	hero = null
	venture = ""
	if party_hud != null:
		party_hud.call("say", "The raid is over: you are on your own again.")


## P beside a body: salt it (two salt from the pack), and it keeps: it will not rot in three days
func preserve_nearest_body() -> bool:
	var dl: Node = sim.get("dead_layer") if sim != null else null
	if dl == null:
		return false
	var at: Vector3 = walker.global_position
	if party != null and party.call("leader") != null:
		at = (party.call("leader") as Node3D).call("feet")
	var id := str(dl.call("nearest", at, 2.6))
	var say := func(t: String) -> void:
		if party_hud != null:
			party_hud.call("say", t)
		elif host != null and host.has_method("toast"):
			host.call("toast", t)
	if id == "":
		say.call("No body near enough to salt")
		return false
	var inv: RefCounted = null
	if party != null and not (party.get("members") as Array).is_empty():
		inv = ((party.get("members") as Array)[0] as Node3D).get("inv")
	var have := 0.0
	if inv != null:
		have = float(inv.call("amount", "esper_salt"))
	if have < 2.0:
		say.call("Salting a body takes two salt (in the pack): you have %.1f" % have)
		return false
	inv.call("remove_bulk", "esper_salt", 2.0)
	dl.call("preserve", id, "salted")
	say.call("The body is salted: it will keep")
	return true


## the party walked by hand: the player's body goes where the keys say, the eye rides in its head, the hero keeps close
## (or leads out to the raid's fields) until the fight takes him
func _step_party(dt: float, wish: Vector3, run: float) -> void:
	var lead: Node3D = party.call("leader")
	if lead == null:
		return
	var combat: Node = (sim.get("fight") as Node).get("combat") if sim != null and sim.get("fight") != null else null
	var vel: Vector3 = wish * (PARTY_RUN if run > 1.0 else PARTY_WALK)
	lead.set("look_yaw", yaw + PI)
	if combat != null and combat.has_method("can_walk") and not bool(combat.call("can_walk", lead)):
		vel = Vector3.ZERO
	party.call("step", dt, vel)
	if law == null and combat != null:
		law = KPartyLaw.new()
		law.name = "Law"
		add_child(law)
		law.call("setup", party, combat, KCrime.new(20261202, {}))  # (crime.arrest and crime.jail from the table: no scene's own reach or sentence, the Sim master's ruling 2026-12-04; a polity's written law may set a sentence)
		if party_hud != null:
			law.connect("said", func(text: String): party_hud.call("say", text))
		_make_captives(combat)
	if law != null:
		law.call("step", dt)
	if captives != null:
		captives.call("step", dt)
	if venture != "" and sim != null and (sim.get("raid") as Dictionary).is_empty():
		_end_venture()
	var feet: Vector3 = lead.call("feet")
	walker.global_position = feet + Vector3(0.0, 0.05, 0.0)
	walker.velocity = Vector3.ZERO
	cam.global_position = feet + Vector3(0.0, 1.62, 0.0)
	var hero_busy: bool = hero != null and is_instance_valid(hero) and (not (party.call("_haul_of", hero) as Dictionary).is_empty() or not (hero.get("then") as Dictionary).is_empty())
	if sim != null and hero != null and is_instance_valid(hero) and not hero_busy and (combat == null or not bool(combat.get("fighting"))):
		var r: Dictionary = sim.get("raid")
		var goal: Vector3 = feet
		var near_m := 3.0
		if not r.is_empty() and r.has("target_pt") and str(r.get("state", "")) in ["planned", "alarm", "fight"]:
			var tp: Vector2 = r["target_pt"]
			goal = Vector3(tp.x, height_at(tp.x, tp.y), tp.y)
			near_m = 12.0
		var hf: Vector3 = hero.call("feet")
		var path: Array = hero.get("path")
		if Vector2(hf.x - goal.x, hf.z - goal.z).length() > near_m + 1.5 and path.is_empty():
			var to := Vector2(goal.x - hf.x, goal.z - hf.z)
			var stop := goal - Vector3(to.normalized().x, 0.0, to.normalized().y) * near_m
			hero.call("go_to", [stop], {})


func height_at(x: float, z: float) -> float:
	return ground.height_at(x, z) if ground != null else 763.0


# ---------------------------------------------------------------------------------------------------------------- captives
## the captives (krator/party/kcaptives.gd), made with the law at the first fight the party is in. In Rigo's defence a
## raider put down out cold is not made a body: he lies where he fell (es_fight keeps his figure) for the party to carry
## to the prisoner pole or the cage at the watch house, to question, ransom to the Bani Qaht, take on, or let go. Rigo,
## the fight won, carries one off himself. E on a body picks it up (the player carries it as she walks), E on the pole
## with it puts him there, E on the pole without opens what is done with him.
func _make_captives(c: Node) -> void:
	if captives != null or party == null:
		return
	var fight: Node = sim.get("fight")
	captives = KCaptives.new()
	add_child(captives)
	captives.call("setup", party, c, law)
	captives.set("allies_take_captives", false)            # (the lancers are the crowd's, not the party's: they carry no one)
	captives.set("party_takes_captives", true)
	captives.set("recruit_fn", Callable(self, "_recruit_captive"))
	if party_hud != null:
		captives.connect("said", func(text: String): party_hud.call("say", text))
		captive_ui = CaptivePanel.new()
		captive_ui.set("captives", captives)
		captive_ui.set("party", party)
		party_hud.add_child(captive_ui)
		captives.connect("captive_opened", Callable(captive_ui, "open"))
	var spots := restraint_spots()
	for r: Array in spots:
		captives.call("add_restraint", str(r[0]), r[1] as Vector3, float(r[2]))
	if not spots.is_empty():
		# (those who leave, and the band's messenger, go by the way to the raiding camp)
		var at: Vector3 = spots[0][1]
		var rc: Vector2 = sim.get("raid_camp")
		var away := Vector2(rc.x - at.x, rc.y - at.z).normalized() * 70.0
		captives.set("exit_at", Vector3(at.x + away.x, height_at(at.x + away.x, at.z + away.y), at.z + away.y))
	if fight != null:
		fight.set("keep_out", func(b: Node3D) -> bool: return venture == "defence" and captives != null and bool(captives.call("is_out_cold", b)))
		fight.connect("combat_opened", _on_combat_opened)
		fight.connect("combat_closing", _on_combat_closing)
		captives.connect("gone", func(m: Node3D): fight.call("release_kept", m))


## the prisoner pole and the cage, before the watch house's door (its lot's front, out on the street): [[kind, at, yaw]]
func restraint_spots() -> Array:
	var out: Array = []
	if town == null:
		return out
	for L_v: Variant in town.call("_plan_lots") as Array:
		var L: Dictionary = L_v
		if str(L.get("key", "")) != "vern_watch_house":
			continue
		var ib: Array = EsperInteriors.interior_box(str(L.get("kit", "iziz-vernacular")), "vern_watch_house")
		if ib.size() < 6:
			continue
		var u0: float = (float(ib[0]) + float(ib[3])) * 0.5
		var v0: float = float(ib[5]) + 2.4
		var ry: float = float(L.get("ry", 0.0))
		for k: Array in [["pole", -1.8], ["cage", 1.9]]:
			var p: Vector2 = EsperInteriors._to_world(L, u0 + float(k[1]), v0)
			out.append([k[0], Vector3(p.x, height_at(p.x, p.y), p.y), ry])
		break
	return out


func _on_combat_opened(c: Node) -> void:
	if law != null:
		law.call("set_combat", c)
	if captives != null:
		captives.call("set_combat", c)


func _on_combat_closing(_c: Node) -> void:
	if captives != null:
		captives.call("set_combat", null)
	if law != null:
		law.call("set_combat", null)


## a raider who takes the offer: one of the party now, a Dasri of his build where he stood (his crowd figure goes back to
## the pool, and the member is his own figure)
func _recruit_captive(m: Node3D) -> void:
	var who := str(m.get("who"))
	var fig := m.get("fig") as KCharFigure
	var female := fig != null and fig.body.contains("female")
	var preset := PlayerAvatar.roll_random_preset(absi(hash(who)) % 100000, "dasri", "female" if female else "male", "recruit_" + who.to_lower().replace(" ", "_"), who)
	var at: Vector3 = m.call("feet")
	var yaw_m := float(m.get("yaw"))
	var fight: Node = sim.get("fight")
	if fight != null:
		fight.call("release_kept", m)
	if not preset.is_empty():
		var nm: Node3D = party.call("add_member", preset, at, yaw_m)
		if nm != null:
			nm.set_meta("faction", "bani_qaht")


func _parse_cli_args() -> void:
	var all_args := PackedStringArray()
	all_args.append_array(OS.get_cmdline_args())
	for ua: String in OS.get_cmdline_user_args():
		if not all_args.has(ua):
			all_args.append(ua)
	for a: String in all_args:
		var v: String = a.substr(a.find("=") + 1).strip_edges().trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'") if a.contains("=") else ""
		if a.begins_with("--hour="):
			_cli_hour = float(v)
		elif a.begins_with("--day="):
			_cli_day = float(v)
		elif a.begins_with("--eye="):
			var ep := v.split(",")
			if ep.size() >= 3:
				_cli_eye = Vector3(float(ep[0]), float(ep[1]), float(ep[2]))
				_cli_has_eye = true
		elif a.begins_with("--at="):
			var ap := v.split(",")
			if ap.size() >= 3:
				_cli_at = Vector3(float(ap[0]), float(ap[1]), float(ap[2]))
		elif a.begins_with("--walk="):
			var wp := v.split(",")
			if wp.size() >= 2:
				_cli_walk = Vector2(float(wp[0]), float(wp[1]))
		elif a.begins_with("--yaw="):
			_cli_yaw = deg_to_rad(float(v))
		elif a == "--fly":
			_cli_fly = true
		elif a == "--hide-ui":
			_cli_hide_ui = true
		elif a == "--no-shadows":
			_cli_no_shadows = true
		elif a.begins_with("--ground-debug="):
			_cli_ground_debug = int(v)
		elif a == "--no-ssao":
			_cli_no_ssao = true
		elif a == "--no-skirts":
			_cli_no_skirts = true
		elif a == "--no-crowd":
			enable_crowd = false
		elif a == "--no-desert":
			_cli_no_desert = true
		elif a == "--cutaway":
			cutaway_mode = true
			KratorMultikitCity.cutaway_active = true
		elif a.begins_with("--raid-at="):
			_cli_raid_at = float(a.get_slice("=", 1))
		elif a.begins_with("--raid-outcome="):
			_cli_raid_outcome = a.get_slice("=", 1)
		elif a.begins_with("--shot="):
			_shot_path = v
		elif a.begins_with("--shot-batch="):
			var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(v))
			if doc is Array:
				_batch_jobs = doc as Array


func _setup_sky() -> void:
	sky = SkyScript.new()
	sky.name = "KratorSky"
	sky.site_px = _site_px()
	sky.pressure = _site_pressure()
	sky.cover = 0.06
	sky.hour = 9.5
	sky.day = 30.0
	sky.running = false
	add_child(sky)
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000022   # dry air, long views down the valley
	sky._constants()
	sky._update()
	if sky.env != null:
		var env: Environment = sky.env
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_white = 6.0
		env.ssao_enabled = not _cli_no_ssao
		env.ssao_radius = 1.4
		env.ssao_intensity = 1.2
		env.glow_enabled = true
		env.glow_intensity = 0.35
		env.glow_bloom = 0.05
		env.glow_hdr_luminance_cap = 5.5   # pitfalls 14: no NaN fireflies
	if sky.sun != null and _cli_no_shadows:
		sky.sun.shadow_enabled = false
	if sky.sun != null:
		# the perf gate (E5): two cascades to 160 m (the street and the next blocks sharp; the far town lit, unshadowed).
		# ESPER_SHADOWS_FULL=1 restores the four to 600 m for comparison shots
		sky.sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if OS.get_environment("ESPER_SHADOWS_FULL") == "1" else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sky.sun.directional_shadow_max_distance = 600.0 if OS.get_environment("ESPER_SHADOWS_FULL") == "1" else 160.0
		sky.sun.shadow_bias = 0.03


func _make_town() -> RefCounted:
	return EsperTown.new()


func _make_ground() -> RefCounted:
	return EsperGround.new()


func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "EsperWorld"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "FloraRoot", "TownRoot", "WallRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	flora_root = world_root.get_node("FloraRoot")
	town_root = world_root.get_node("TownRoot")
	wall_root = world_root.get_node("WallRoot")
	people_root = world_root.get_node("PeopleRoot")
	ground = _make_ground()
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		# level pads under the lots a site names (its open pavilions): cut into the grid before the ground is drawn
		var pads := _ground_pads()
		if not pads.is_empty():
			ground.level_pads(pads)
		ground.build(terrain_root, water_root)
		if _cli_ground_debug > 0:
			(ground.get("mat_ground") as ShaderMaterial).set_shader_parameter("debug_mode", _cli_ground_debug)
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	for k: String in ground.stats.keys():
		stats[k] = ground.stats[k]
	var t1 := Time.get_ticks_msec()
	town = _make_town()
	town.repo_root = repo_root
	town.data_dir = _site_data_dir()
	town.laid_file = _site_laid_file()
	town.ground = ground
	metrics["town_loaded"] = town.load_data()
	if metrics["town_loaded"]:
		town.build_all(town_root, wall_root, flora_root, water_root)
	metrics["town_ms"] = Time.get_ticks_msec() - t1
	for k2: String in town.stats.keys():
		stats[k2] = town.stats[k2]
	_setup_sim()


## the level pads a site cuts into its ground before it is drawn (EsperGround.level_pads): none here; Erewhon levels
## under its open-sided lots
func _ground_pads() -> Array:
	return []


func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t2 := Time.get_ticks_msec()
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "EsperSimCrowd"
		crowd.mode = "esper"
		crowd.ground_fn = Callable(self, "height_at")
		# the perf gate (E5): one figure's full cloth costs ~7 ms on the RTX lane, and a market always has someone at arm's
		# length; near figures keep the near-IK pose (Gemini's crowd pass) without the cloth solve
		crowd.set("cloth_hero_dist", 0.0)
	sim = EsperSim.new()
	sim.name = "EsperSim"
	people_root.add_child(sim)
	var d0: float = _cli_day if _cli_day >= 0.0 else float(sky.day)
	var h0: float = _cli_hour if _cli_hour >= 0.0 else float(sky.hour)
	sim.setup_simulation(town, ground, d0, h0, crowd)
	if _cli_raid_at >= 0.0:
		var r: Dictionary = sim.call("make_raid", "fields", d0 * 1440.0 + _cli_raid_at * 60.0)
		if _cli_raid_outcome != "" and not r.is_empty():
			r["force_outcome"] = _cli_raid_outcome
	if crowd != null:
		people_root.add_child(crowd)
	metrics["sim_ms"] = Time.get_ticks_msec() - t2
	# the interiors: the reeve's house furnished, the khan's and the serai's bunks under the sim's beds (esper/es_interiors.gd)
	var t3 := Time.get_ticks_msec()
	interiors = EsperInteriors.new()
	interiors.build(town_root, town, sim)
	metrics["interiors_ms"] = Time.get_ticks_msec() - t3
	_make_seats()


## the furnished rooms' seats (krator/kseats.gd): every bench, diwan and stool the interiors placed, each seat's height
## read off its mesh, linked to its tables and hearths; the sim sits its eaters, drinkers and talkers on them
func _make_seats() -> void:
	var S := seats_for(interiors, sim)
	if S == null:
		return
	metrics["seated_at_start"] = sim.call("seat_present")
	metrics["seats"] = S.call("report")


## the seats of an interiors' records, given to its sim (the open world's Esper calls this too: xanadu/xa_placed_sites_mount.gd)
static func seats_for(p_interiors: RefCounted, p_sim: Node) -> RefCounted:
	if p_interiors == null or p_interiors.loader == null or not p_interiors.stats.has("records"):
		return null
	var S: RefCounted = KSeats.new()
	var heights := {}
	for r_v: Variant in (p_interiors.stats["records"] as Array):
		var r: Dictionary = r_v
		var key := str(r["key"])
		if KSeats.kind_of(key) == "" or not r.has("room"):
			continue
		var P: Dictionary = p_interiors.loader.get_proto(EsperInteriors.COL, key, 0)
		if P.is_empty():
			continue
		var m: Dictionary = P["meta"]
		if not heights.has(key):
			var arrs: Array = []
			for s_v: Variant in (P["surfaces"] as Array):
				arrs.append((s_v as Dictionary)["arrays"])
			heights[key] = KSeats.seat_height(arrs) if KSeats.kind_of(key) == "seat" else NAN
		S.call("add_piece", key, Vector3(float(r["x"]), float(r["y"]), float(r["z"])), float(r["ry"]),
			Vector3(float(m.get("w", 1.0)), float(m.get("h", 1.0)), float(m.get("d", 1.0))), str(r["room"]), float(heights[key]))
	S.call("link")
	p_sim.set("seats", S)
	return S


## the desert round the town: the region's boulders on the slopes, stone fields on the flats, scrub and the river's
## tamarisks (esper/es_desert.gd); --no-desert leaves the ground bare
func _setup_desert() -> void:
	if _cli_no_desert or not metrics.get("ground_loaded", false) or not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	desert = EsperDesert.new()
	desert.name = "Desert"
	flora_root.add_child(desert)
	desert.setup(self, ground, cam)
	metrics["desert_ms"] = Time.get_ticks_msec() - t0


func _setup_walker_and_camera() -> void:
	walker = CharacterBody3D.new()
	walker.name = "Walker"
	walker.floor_max_angle = deg_to_rad(54.0)
	walker.floor_snap_length = 0.55
	walker.floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	walker.add_child(col)
	add_child(walker)
	hazard_world = KHazardWorld.attach(self, self)     # (its own records, or none yet: KHazard.record + hazard_world.hazards.add)
	cam = Camera3D.new()
	cam.name = "MainCamera"
	cam.fov = 66.0
	cam.near = 0.15
	cam.far = 90000.0
	cam.current = true
	add_child(cam)


## Skywatch's host UI (esper/es_host.gd): the toolbar upper left, coordinates and the sim upper right, the status window
## (a clicked townsperson, or the walker, with body heat) lower left
func _setup_hud() -> void:
	host = EsperHost.new()
	host.name = "EsperHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## a walker more than 2 m under the ground is put back on it, unless the scene says it may be there (a vault, a cellar:
## godot/oidong.gd, the monastery's rooms under its rock). Off by default
func _under_ground_ok(_p: Vector3) -> bool:
	return false


func _place_walker(x: float, z: float) -> void:
	walker.global_position = Vector3(x, height_at(x, z) + 0.6, z)
	walker.velocity = Vector3.ZERO
	_vel_y = 0.0


## a site that opens with no hour given and no town clock running (no sim) opens once the sun is out: the Giant hides it for up
## to two hours of every mid-morning on this side of the world (krator/sky_model.gd eclipse), about 9:30, the hour above
func _open_past_eclipse() -> void:
	if _cli_hour >= 0.0:
		return
	if _cli_day >= 0.0:
		sky.day = _cli_day
	sky._update()
	while float((sky.state as Dictionary).get("eclipse", 0.0)) > 0.0 and sky.hour < 14.0:
		sky.hour += 0.25
		sky._update()


func _apply_initial_view() -> void:
	if _cli_hour >= 0.0:
		sky.hour = _cli_hour
	if _cli_day >= 0.0:
		sky.day = _cli_day
	sky._update()
	var wp: Vector2 = _cli_walk if _cli_walk.x != INF else Vector2(0.0, 60.0)
	_place_walker(wp.x, wp.y)
	if _cli_yaw != INF:
		yaw = _cli_yaw
	walk_mode = not (_cli_fly or _cli_has_eye)
	if _cli_has_eye:
		_look_from(_cli_eye, _cli_at)
	if _batch_jobs.size() > 0:
		_batch_i = -1
		_next_batch_job()


func _min_fly_y(x: float, z: float) -> float:
	return height_at(x, z) + 0.8


func _look_from(eye: Vector3, at: Vector3) -> void:
	cam.global_position = eye
	var d: Vector3 = at - eye
	if d.length() < 1e-3:
		d = Vector3(0, 0, -1)
	yaw = atan2(-d.x, -d.z)
	pitch = atan2(d.y, Vector2(d.x, d.z).length())
	_apply_cam_rotation()


func _apply_cam_rotation() -> void:
	cam.rotation = Vector3(pitch, yaw, 0.0)


var _drag_btn := 0                # the mouse button a drag on the view began with (0: none)
var _drag_moved := 0.0            # how far it has moved, pixels (a left press that hardly moves is a click)


## the mouse on the view, as Skywatch's host has it: a drag begins with a press on the view (not on a panel: that press
## goes to the panel and never gets here), and is followed in _input from then on, where a panel under the cursor
## cannot take the motion. Left or right drag looks; middle drag pans; the wheel moves the eye in and out.
## the town's whole ground on M (krator/region_map.gd finds this; null on another kind of ground: the minimap at full size)
var _town_map_src: RefCounted = null


func region_map_source() -> RefCounted:
	if _town_map_src == null and ground != null:
		_town_map_src = (load("res://krator/region_map_ground.gd") as GDScript).call("of_town", self)
	return _town_map_src


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE] and _drag_btn == 0:
			_drag_btn = mb.button_index
			_drag_moved = 0.0
			_lmb_down = mb.position
			var f := get_viewport().gui_get_focus_owner()
			if f != null:
				f.release_focus()
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and not walk_mode:
			var look := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
			cam.global_position += look * (4.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -4.0) * (3.0 if mb.shift_pressed else 1.0)
			cam.global_position.y = maxf(cam.global_position.y, _min_fly_y(cam.global_position.x, cam.global_position.z))
		return
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F:
			walk_mode = not walk_mode
			if walk_mode:
				_place_walker(cam.global_position.x, cam.global_position.z)
		elif k == KEY_BRACKETRIGHT:
			clock_rate = _one_x() if clock_rate <= 0.0 else minf(clock_rate * 4.0, 3840.0)
		elif k == KEY_BRACKETLEFT:
			clock_rate = 0.0 if clock_rate <= _one_x() + 0.01 else maxf(_one_x(), clock_rate / 4.0)
		elif k == KEY_H and host != null:
			host.toggle_chrome()
		elif k == KEY_L and walk_mode:
			preserve_nearest_body()
		elif k == KEY_E and (talk == null or not bool(talk.call("is_open"))):
			var fw: Vector3 = -cam.global_transform.basis.z
			var handled_e := false
			const RxShopSigns := preload("res://royal_xanadu/rx_shop_signs.gd")
			var sign_hit := RxShopSigns.try_read_any_in_tree(get_tree(), cam.global_position, fw)
			if not sign_hit.is_empty():
				var sign_msg := "« %s » — %s" % [str(sign_hit.get("shop_name", "Shop")), str(sign_hit.get("trade_title", ""))]
				if party_hud != null:
					party_hud.call("say", sign_msg)
				elif host != null and host.has_method("toast"):
					host.call("toast", sign_msg)
				handled_e = true
			elif walk_mode and talk != null and bool(talk.call("talk_to_nearest", walker.global_position, 3.2, fw, 0.42)):
				handled_e = true
			elif walk_mode and party != null:
				# in the party: E on what is in front (a body to search, a store) does what a click on it would
				var hit: Dictionary = party.call("pick", cam.global_position, fw)
				if not hit.is_empty() and str(hit.get("id", "")) != "":
					party.call("order_interact", str(hit["id"]))
					handled_e = true
			if not handled_e and walk_mode:
				toggle_nearest_door(4.8)
		elif k == KEY_P and polity_hud != null:
			polity_hud.toggle_panel()
		elif k == KEY_X:
			set_cutaway(not cutaway_mode)


func _input(ev: InputEvent) -> void:
	if _drag_btn == 0:
		return
	if ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		_drag_moved += mm.relative.length()
		if _drag_moved > 5.0 and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED      # (held while it drags: it can go on past the window's edge)
		if _drag_btn == MOUSE_BUTTON_MIDDLE:
			var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
			var up := Vector3(sin(yaw) * sin(pitch), cos(pitch), cos(yaw) * sin(pitch))
			var k := 0.02 if walk_mode else 0.06
			if not walk_mode:
				cam.global_position += (-rgt * mm.relative.x + up * mm.relative.y) * k
		else:
			yaw -= mm.relative.x * 0.004
			pitch = clampf(pitch - mm.relative.y * 0.004, -1.45, 1.45)
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseButton and not (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == _drag_btn:
		var was := _drag_btn
		_drag_btn = 0
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Input.warp_mouse(_lmb_down)
		# a short left click (no drag): in the party's fight, a strike at whoever is under the cursor; else it picks a
		# townsperson for the status window
		if was == MOUSE_BUTTON_LEFT and _drag_moved < 6.0:
			var struck := false
			var fcombat: Node = (sim.get("fight") as Node).get("combat") if (party != null and sim != null and sim.get("fight") != null) else null
			if fcombat != null:
				struck = bool(fcombat.call("click", cam.project_ray_origin(_lmb_down), cam.project_ray_normal(_lmb_down), false))
			if not struck:
				if party != null and party_hud != null:
					var icard := KratorWorldInspector.inspect_click(self, cam, _lmb_down, false)
					party_hud.call("set_inspected", icard)
				elif host != null:
					host.click(_lmb_down)
		get_viewport().set_input_as_handled()


func _physics_process(dt: float) -> void:
	var in_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		in_vec.y += 1.0
	if Input.is_key_pressed(KEY_S):
		in_vec.y -= 1.0
	if Input.is_key_pressed(KEY_A):
		in_vec.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		in_vec.x += 1.0
	if in_vec.length_squared() > 0.01:
		in_vec = in_vec.normalized()
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rgt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var wish: Vector3 = fwd * in_vec.y + rgt * in_vec.x
	var run: float = 1.85 if Input.is_key_pressed(KEY_SHIFT) else 1.0
	if not walk_mode:
		var fly_spd: float = 40.0 * speed_mult * run * (4.0 if Input.is_key_pressed(KEY_CTRL) else 1.0)
		var up := 0.0
		if Input.is_key_pressed(KEY_E):
			up += 1.0
		if Input.is_key_pressed(KEY_Q):
			up -= 1.0
		var look := Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		cam.global_position += (look * in_vec.y + rgt * in_vec.x + Vector3.UP * up) * fly_spd * dt
		var floor_y: float = _min_fly_y(cam.global_position.x, cam.global_position.z)
		if not _under_ground_ok(cam.global_position):
			cam.global_position.y = maxf(cam.global_position.y, floor_y)
		return
	if party != null:
		var lead_p: Node3D = party.call("leader")
		if lead_p != null:
			var rp_d := KratorMacroHighways.scene_road_at(self, lead_p.global_position)
			lead_p.set("road_pace", float(rp_d.get("speed_mult", 1.0)))
		_step_party(dt, wish, run)
		return
	var road_d := KratorMacroHighways.scene_road_at(self, walker.global_position)
	var spd: float = 6.0 * speed_mult * run * float(road_d.get("speed_mult", 1.0))
	if walker.is_on_floor():
		_vel_y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			_vel_y = 6.4
	else:
		_vel_y = maxf(_vel_y - 20.0 * dt, -42.0)
	var horiz: Vector3 = wish * spd * dt
	if walker.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = walker.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = walker.global_transform.translated(Vector3(0.0, 0.65, 0.0))
			if not walker.test_move(up_xf, horiz):
				walker.global_position.y += 0.42
	# the place's hazards, live for the walker (krator/hazard/khazard_world.gd): its statuses slow it, a moving one drags it
	var hz_pull := Vector3.ZERO
	if hazard_world != null:
		var hzd := hazard_world.step(dt, walker.global_position)
		spd *= float(hzd["speed"])
		hz_pull = hzd["pull"]
	walker.velocity = Vector3(wish.x * spd + hz_pull.x, _vel_y, wish.z * spd + hz_pull.z)
	walker.move_and_slide()
	# never fall through the world: a walker under the floor bound is put back on the ground
	var gy: float = height_at(walker.global_position.x, walker.global_position.z)
	var min_wy: float = _min_walker_y(walker.global_position.x, walker.global_position.z)
	if walker.global_position.y < min_wy and not _under_ground_ok(walker.global_position):
		_place_walker(walker.global_position.x, walker.global_position.z)
	var head_p: Vector3 = walker.global_position + Vector3(0.0, 1.62, 0.0)
	if first_person:
		cam.global_position = head_p
	else:
		var back_d := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized()
		cam.global_position = head_p + back_d * 3.8


func _min_walker_y(x: float, z: float) -> float:
	return height_at(x, z) - 2.0


func _sun_alt() -> float:
	if sky != null and sky.state is Dictionary and (sky.state as Dictionary).get("sunDir") is Vector3:
		return asin(clampf(((sky.state as Dictionary)["sunDir"] as Vector3).y, -1.0, 1.0))
	return 0.6


func _active_city_roots() -> Array:
	if town != null and town.get("city_root") != null:
		return [town.get("city_root")]
	return []


var cutaway_mode := OS.get_cmdline_user_args().has("--cutaway")


func set_cutaway(on: bool) -> void:
	cutaway_mode = on
	KratorMultikitCity.cutaway_active = on
	if host != null and host.get("ui") is KratorHostUI:
		var hui := host.get("ui") as KratorHostUI
		if hui.btn_cutaway != null:
			hui._syncing = true
			hui.btn_cutaway.button_pressed = on
			hui._syncing = false
	if cam != null:
		var vp := _viewer_points()
		KratorMultikitCity.active_viewers = vp
		for cr_v: Variant in _active_city_roots():
			var cr := cr_v as Node3D
			if cr != null and is_instance_valid(cr):
				KratorMultikitCity.update_interiors(cr, cam.global_position, vp, on)
				KratorCutawayMat.sync(cr, cam.global_position, on)


func _viewer_points() -> PackedVector3Array:
	var pts := PackedVector3Array()
	if not walk_mode:
		if cam != null:
			pts.append(cam.global_position)
		return pts
	if walker != null:
		pts.append(walker.global_position + Vector3(0.0, 1.0, 0.0))
	if first_person and cam != null:
		pts.append(cam.global_position)
	var p_obj: Variant = party
	var pm_obj: Variant = get("party_mode")
	if pm_obj != null and (pm_obj as Object).has_method("active") and bool((pm_obj as Object).call("active")):
		p_obj = (pm_obj as Object).get("party")
	if p_obj != null and (p_obj as Object).get("members") is Array:
		for m_v: Variant in ((p_obj as Object).get("members") as Array):
			if m_v is Node3D and is_instance_valid(m_v as Node3D):
				pts.append((m_v as Node3D).global_position + Vector3(0.0, 1.0, 0.0))
			elif m_v is Dictionary and ((m_v as Dictionary).get("node") is Node3D):
				var mnd := (m_v as Dictionary)["node"] as Node3D
				if is_instance_valid(mnd):
					pts.append(mnd.global_position + Vector3(0.0, 1.0, 0.0))
	if pts.is_empty() and cam != null:
		pts.append(cam.global_position)
	return pts


func toggle_nearest_door(max_dist: float = 4.8) -> Dictionary:
	var viewer_pos := (walker.global_position + Vector3(0.0, 1.0, 0.0)) if (walk_mode and walker != null) else cam.global_position
	var ro := cam.global_position if cam != null else viewer_pos
	var rd := (-cam.global_transform.basis.z) if cam != null else Vector3.FORWARD
	var best_entry: Dictionary = {}
	var best_d := INF
	for cr_v: Variant in _active_city_roots():
		var cr := cr_v as Node3D
		if cr == null or not is_instance_valid(cr) or not cr.has_meta("door_rig"):
			continue
		var rig: Dictionary = cr.get_meta("door_rig")
		var cand := KratorKitDoors.find_nearest(rig, viewer_pos, max_dist, ro, rd)
		if not cand.is_empty():
			var d := viewer_pos.distance_to(KratorKitDoors.door_world_pos(cand))
			if d < best_d:
				best_d = d
				best_entry = cand
	if not best_entry.is_empty():
		best_entry["pass_open"] = true
		KratorKitDoors.toggle_entry(best_entry, viewer_pos)
	return best_entry


var _light_prof := OS.get_cmdline_user_args().has("--light-prof")   # each city tick's parts printed (the perf gate's 4 Hz spikes)


func _process(dt: float) -> void:
	var u_top := Time.get_ticks_usec()
	_apply_cam_rotation()
	var vpts := _viewer_points()
	KratorMultikitCity.active_viewers = vpts
	KratorMultikitCity.cutaway_active = cutaway_mode
	var city_roots := _active_city_roots()
	if not city_roots.is_empty():
		var u0 := Time.get_ticks_usec()
		for cr_v: Variant in city_roots:
			var cr_d := cr_v as Node3D
			if cr_d != null and is_instance_valid(cr_d):
				KratorMultikitCity.update_doors(cr_d, dt)
				KratorMultikitCity.update_interiors(cr_d, cam.global_position, vpts, cutaway_mode)
				KratorCutawayMat.sync(cr_d, cam.global_position, cutaway_mode)
		var u1 := Time.get_ticks_usec()
		# the lamps follow the sun and the walker slowly: four times a second is enough (Skywatch's throttled lighting tick)
		_light_acc += dt
		if _light_acc >= 0.25 or _light_waiting > 0:
			_light_acc = 0.0
			_light_waiting = 0
			# a picture's frames are counted: everything stands at once for it
			var ms := _light_ms if _batch_i < 0 and _shot_path == "" else -1.0
			var now_s := Time.get_ticks_msec() / 1000.0
			var s_alt := _sun_alt()
			for cr_v2: Variant in city_roots:
				var cr_l := cr_v2 as Node3D
				if cr_l != null and is_instance_valid(cr_l):
					KratorMultikitCity.update_lighting(cr_l, cam.global_position, s_alt, "auto", now_s, ms)
					_light_waiting += KratorMultikitCity.last_waiting
					if _light_prof:
						print("light-prof %s %s" % [cr_l.name, JSON.stringify(KratorMultikitCity.last_us)])
		var u2 := Time.get_ticks_usec()
		# the perf gate (E5): no shadow pass after dark. The moonlight's shadows were 1,200 draw calls and 2.2 M primitives
		# in the night market for shadows nobody sees (Skywatch's shadowless night sun, 618265da3)
		var want_sh: bool = not _cli_no_shadows and _sun_alt() > -0.01
		for dl in sky.find_children("*", "DirectionalLight3D", true, false):
			if (dl as DirectionalLight3D).shadow_enabled != want_sh:
				(dl as DirectionalLight3D).shadow_enabled = want_sh
		metrics["us_doors"] = lerpf(float(metrics.get("us_doors", 0.0)), float(u1 - u0), 0.05)
		metrics["us_lights"] = lerpf(float(metrics.get("us_lights", 0.0)), float(u2 - u1), 0.05)
	if clock_rate > 0.0 and sky != null:
		# (a raid being fought before the player's eyes is fought in real time, whatever the clock was running at)
		sky.hour += dt * minf(clock_rate, float(sim.call("clock_cap")) if sim != null and sim.has_method("clock_cap") else INF) / 3600.0
		if sky.hour >= 24.0:
			sky.hour -= 24.0
			sky.day += 1.0
		sky._update()
	var u3 := Time.get_ticks_usec()
	if sim != null:
		sim.tick_frame(dt, float(sky.day), float(sky.hour), cam.global_position)
	var u4 := Time.get_ticks_usec()
	if heroes != null:
		heroes.call("frame", dt)
	var u5 := Time.get_ticks_usec()
	if host != null:
		host.tick(dt)
	var u6 := Time.get_ticks_usec()
	# the frame's script costs by part, for the perf gates (tests/*_perf.gd print them): a running mean, and this
	# frame's in last_us (the gates take its percentiles: a part that spikes now and then hides in a mean)
	var last: Dictionary = metrics.get_or_add("last_us", {})
	for part: Array in [["us_sim", u4 - u3], ["us_heroes", u5 - u4], ["us_host", u6 - u5], ["us_clock", u3 - u_top],
			["us_all", u6 - u_top]]:
		metrics[part[0]] = lerpf(float(metrics.get(part[0], 0.0)), float(part[1]), 0.05)
		last[part[0]] = part[1]
	if _batch_i >= 0 and _batch_i < _batch_jobs.size():
		_batch_wait -= 1
		if _batch_wait == 8 and host != null:
			var jb: Dictionary = _batch_jobs[_batch_i]
			if bool(jb.get("select_nearest", false)):
				host.select_nearest_drawn()
			if jb.has("inspect_at") and jb["inspect_at"] is Array and (jb["inspect_at"] as Array).size() >= 2:
				var ia: Array = jb["inspect_at"]
				var vs_i := get_viewport().get_visible_rect().size
				var sp_i := Vector2(float(ia[0]) * vs_i.x if float(ia[0]) <= 1.0 else float(ia[0]), float(ia[1]) * vs_i.y if float(ia[1]) <= 1.0 else float(ia[1]))
				var pm_node: Variant = get("party_mode")
				if pm_node is Node and bool((pm_node as Node).call("active")):
					var p_card := KratorWorldInspector.inspect_click(self, cam, sp_i, false)
					((pm_node as Node).get("party_hud") as Node).call("set_inspected", p_card)
				else:
					host.click(sp_i)
		if _batch_wait == 40 and (_batch_jobs[_batch_i] as Dictionary).has("carrier") and sim != null:
			clock_rate = minf(clock_rate, 1.0)
			_near_sim_carrier(str((_batch_jobs[_batch_i] as Dictionary)["carrier"]))
		if _batch_wait <= 6 and _batch_wait >= 1 and (_batch_jobs[_batch_i] as Dictionary).has("carrier"):
			_frame_carrier(_batch_jobs[_batch_i] as Dictionary, _batch_wait == 6)
		if _batch_wait <= 0:
			_capture((_batch_jobs[_batch_i] as Dictionary).get("out", "user://esper_shot.png"))
			_next_batch_job()
	elif _shot_path != "":
		_shot_frames += 1
		if _shot_frames == 20:
			_capture(_shot_path)
			get_tree().quit()


func _next_batch_job() -> void:
	_batch_i += 1
	if _batch_i >= _batch_jobs.size():
		get_tree().quit()
		return
	var j: Dictionary = _batch_jobs[_batch_i]
	if j.has("hour"):
		sky.hour = float(j["hour"])
	if j.has("day"):
		sky.day = float(j["day"])
	sky._update()
	# a job's clock (sim seconds a real second) while it waits: the crowd walks on to where the hour puts them, the
	# drinkers to their seats (a jump re-tasks everyone from where they stand); left out, the clock stays as it was
	if j.has("clock_rate"):
		clock_rate = float(j["clock_rate"])
	# a job's weather (the region's ids: deadheat, dust, gale, ...) for the heat shots
	if sim != null and sim.get("climate") != null:
		(sim.get("climate") as RefCounted).set("weather", str(j.get("weather", "clear")))
	if j.has("eye"):
		var e: Array = j["eye"]
		var t: Array = j.get("at", [0, 763, 0])
		walk_mode = false
		_look_from(Vector3(float(e[0]), float(e[1]), float(e[2])), Vector3(float(t[0]), float(t[1]), float(t[2])))
	elif j.has("walk_pos"):
		var w: Array = j["walk_pos"]
		walk_mode = true
		_place_walker(float(w[0]), float(w[1]))
		yaw = deg_to_rad(float(j.get("yaw_deg", 0.0)))
		pitch = deg_to_rad(float(j.get("pitch_deg", -4.0)))
		cam.global_position = walker.global_position + Vector3(0.0, 1.62, 0.0)
	if j.has("party_mode") and get("party_mode") is Node:
		var pm_n := get("party_mode") as Node
		var gm_n: Variant = pm_n.get("gm")
		if gm_n != null and gm_n.has_method("set_game"):
			gm_n.call("set_game", bool(j["party_mode"]))
		if j.has("eye"):
			var e2: Array = j["eye"]
			var t2: Array = j.get("at", [0, 763, 0])
			walk_mode = false
			_look_from(Vector3(float(e2[0]), float(e2[1]), float(e2[2])), Vector3(float(t2[0]), float(t2[1]), float(t2[2])))
	set_cutaway(bool(j.get("cutaway", OS.get_cmdline_user_args().has("--cutaway"))))
	if host != null:
		var pm_active_b := get("party_mode") is Node and bool((get("party_mode") as Node).call("active"))
		host.set_chrome(not bool(j.get("hide_ui", true)) and not pm_active_b)
		host.set("selected_ci", -1)
		# keep the "UI (H)" restore pill hidden during batch captures so it never overlaps top-left chrome or clean shots
		var hui: Variant = host.get("ui")
		if hui is KratorHostUI and (hui as KratorHostUI).show_pill != null:
			(hui as KratorHostUI).show_pill.visible = false
	_batch_wait = int(j.get("wait", 16))


## a carrier job, forty frames before its capture (the clock slowed to real time): the camera over the sim's citizen nearest it whose bag is drawn as the job's prop (the pool draws
## only those within 75 m of the viewer); _frame_carrier then picks the figure drawn for her or another carrier near
func _near_sim_carrier(want: String) -> void:
	var best := Vector2.INF
	var best_d := INF
	var here := Vector2(cam.global_position.x, cam.global_position.z)
	for c_v: Variant in (sim.get("citizens") as Array):
		var c: Dictionary = c_v
		var prop: String = sim.call("carry_prop", c.get("bag", {}))
		if prop == "" or (want != "any" and prop != want) or c.has("hero") or bool(c.get("in_party", false)):
			continue
		var cp: Dictionary = sim.call("citizen_pos", c)
		if not bool(cp["outdoor"]) or not bool(cp.get("moving", false)):
			continue
		var d: float = (cp["pos"] as Vector2).distance_to(here)
		if d < best_d:
			best_d = d
			best = cp["pos"]
	if best_d < INF:
		walk_mode = false
		var gy: float = height_at(best.x, best.y)
		_look_from(Vector3(best.x + 6.0, gy + 7.0, best.y + 6.0), Vector3(best.x, gy, best.y))
	print("Esper shot: the sim's nearest walking carrier of %s %s" % [want, ("at %.0f, %.0f (%.0f m away)" % [best.x, best.y, best_d]) if best_d < INF else ": none"])


## a shot job's "carrier" (a prop id, or "any"): the camera moved, a few frames before the capture, to the drawn figure
## nearest it whose hand holds its load (the crowd's carry_props, es_sim_layer.gd carry_prop), seen from its front quarter
## at "carrier_dist" metres (3.2). Picked six frames before the capture (pick), when the clock is slowed to real time, then
## followed each frame to the capture (at a job's clock a carrier walks out of the frame in four). No such figure: the view
## stays and the log says so
var _carrier_id := ""


func _frame_carrier(j: Dictionary, pick: bool) -> void:
	if crowd == null:
		return
	if pick:
		_carrier_id = ""
		clock_rate = minf(clock_rate, 1.0)
	elif _carrier_id == "":
		return
	var want := str(j["carrier"])
	var best: Dictionary = {}
	var best_d := INF
	for e_v: Variant in (crowd.get("npcs") as Array):
		var e: Dictionary = e_v
		var a := e.get("actor") as Node3D
		var shown := str(e.get("carry_shown", ""))
		if not pick:
			if str(e.get("id", "")) == _carrier_id:
				best = e
				break
			continue
		if a == null or not a.visible or shown == "" or (want != "any" and shown != want) or (not bool(e.get("moving", false)) and bool(j.get("carrier_walking", true))):
			continue
		var d := a.global_position.distance_to(cam.global_position)
		if d < best_d:
			best_d = d
			best = e
	if best.is_empty():
		if not pick:
			return
		var n_vis := 0
		var n_carry := 0
		var n_shown := 0
		for e_v2: Variant in (crowd.get("npcs") as Array):
			var e2: Dictionary = e_v2
			if e2.get("actor") != null and (e2["actor"] as Node3D).visible:
				n_vis += 1
			if str(e2.get("carry", "")) != "":
				n_carry += 1
			if str(e2.get("carry_shown", "")) != "":
				n_shown += 1
		print("Esper shot: no drawn carrier with %s in hand (%d drawn, %d with a load, %d shown; clock %.1f, rate %.1f)" % [want, n_vis, n_carry, n_shown,
			float(sim.get("clock_min")) if sim != null else -1.0, clock_rate])
		return
	_carrier_id = str(best.get("id", ""))
	var act := best["actor"] as Node3D
	var p := act.global_position
	# the figure faces its actor's +Z; the camera stands "carrier_deg" (35) round from its front towards its left hand
	var fwd := act.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var ang := deg_to_rad(float(j.get("carrier_deg", 35.0)))
	var dir := fwd.rotated(Vector3.UP, ang)
	var dist := float(j.get("carrier_dist", 3.2))
	walk_mode = false
	_look_from(p + dir * dist + Vector3(0.0, 1.55, 0.0), p + Vector3(0.0, 0.95, 0.0))
	if pick or _batch_wait == 1:
		print("Esper shot: carrier %s holding %s (%s) at %.1f m%s" % [str(best.get("id", "")), str(best.get("carry_shown", "")), JSON.stringify((best["fig"] as Object).get("held")), dist,
			"" if pick else " (at the capture)"])


func _capture(out: String) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = out
	if path.begins_with("res://") or path.begins_with("user://"):
		path = ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	img.save_png(path)
	print("Saved Esper GPU screenshot: ", path, "  draw calls ",
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
