extends Node3D
## The Party Yard: the test bed for several characters under the player's hand (krator/party) and for items, the
## inventory and equipment screens, strength, and hauling (krator/items). The twin Spear-Queen sisters Kira and Kiri in
## a walled yard with things to pick up, chests to open and loads to lift.
##   <godot> --path godot res://party_yard.tscn
## The actions panel (top right, krator/party/yard_actions_panel.gd) has every key below as a button and every demo in a
## list: Run opens the yard again with it staged live (no picture, no quitting).
##   ... -- --demo=<select|inventory|haul|cart|heavy|first|body|fight|aim|guard|spawn|loot|blast|hazards|storm|ruin|houses|heap|valley|cracks|artifacts|reach|abilities|uses|ko|wounds|stealth|wizard|morale|needs|wave|carry|pair|captive|seats|train> --shot=<png>     a staged view, pictured, then quit (GPU lane)
## Left click a sister to select her (shift adds; Tab the next; the portraits at the foot of the screen do the same).
## Right click the ground to send the selected there. Left click a thing to send them to it (the tooltip says what they
## will do); right click a crate, a barrel or a chest to haul it, and again to put it down. F: walk the selected by
## hand, from her own eyes (WASD, the mouse to look). I and E: her inventory and her equipment.
## H: three fell-gang raiders come in at the gate (krator/party/kparty_combat.gd). The sisters fight for themselves;
## right click a raider to send the selected at him, the ground to have them hold a place, Space to stop the clock,
## Z to tell the selected what part to go for. From her own eyes (F) the fight is by hand: look at a part of a raider
## and strike it, left a light blow, right a heavy one; Q parries and C dodges a blow as it comes.
## The ability bar (bottom right, krator/party/ability_bar.gd) is the selected one's guards, strikes, arms and uses as
## icons, shown before any fight too (pressing one joins her to it): hover for the name, click to do it, right click an
## arm for its next load; a higher skill, a new arm or a supply carried adds icons (bandages: Tend; a medkit: Splint; a
## repair kit: Repair; throwing knives, gene shots, a purgative; a cyber mod: Overclock, Targeting; anyone: a stone).
## The sisters carry bandages, Kiri a medkit. The Bus Wizard (the third portrait) has every power: every style's
## strikes, every arm, which fire only from the bar, every supply and a cyber eye, and icons to bring raiders, a
## Stalker, and to make the party whole. Space stops the clock anywhere.
## The eating corner in the north east (krator/kseats.gd, krator/party/kparty_seats.gd): left click a place on a bench
## or the diwan to send the selected to sit; at the table with food in her pack she eats it; any new order gets her up.
## The fallen are dead or out cold (krator/party/kcaptives.gd). Right click a body to carry it (one over the shoulder,
## two between them; G or a right click puts it down); with one out cold in hand, left click the prisoner pole, the
## cage or the cell (west and north walls) to tie or lock him in. Left click where a captive is held to deal with him:
## question or threaten him, ask a ransom, offer him a place, search him, let him go.

const KParty := preload("res://krator/party/kparty.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const SpawnPanel := preload("res://krator/party/spawn_panel.gd")
const KPartyLaw := preload("res://krator/party/kparty_law.gd")
const KCrime := preload("res://krator/crime.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const CaptivePanel := preload("res://krator/party/captive_panel.gd")
const KSeats := preload("res://krator/kseats.gd")
const KPartySeats := preload("res://krator/party/kparty_seats.gd")
const KTraining := preload("res://krator/ktraining.gd")
const KProgress := preload("res://krator/kprogress.gd")
const TRADE := "res://data/props/trade/"
const BUS_WIZARD_COAT := "res://data/characters/pieces/mpfb_male/bwz_m_star_coat.glb"
const SISTERS := ["pc_kira", "pc_kiri"]
const YARD := 22.0                         # half the yard, metres

var party: Node3D
var combat: Node
var hud: CanvasLayer
var cam: Camera3D
var focus := Vector3.ZERO
var cam_yaw := 0.6
var cam_pitch := -0.62
var cam_dist := 11.0
var fp_yaw := 0.0
var fp_pitch := 0.0
var ids: Dictionary = {}                   # a name for each thing the demos and the test ask for
var _orbiting := false
var law: Node                              # whose things are, the fallen as bodies to search, and what comes of taking (kparty_law.gd)
var spawn_ui: CanvasLayer                  # bring someone into the yard: who, what they hold, their state, their stance
var spawned: Array = []
var captives: Node                         # the fallen dead or out cold, carried, and held (kcaptives.gd)
var captive_ui: PanelContainer
var seats: RefCounted                      # the yard's seats (krator/kseats.gd): an eating corner in the north east
var training: Node                         # the training ground along the north wall (krator/ktraining.gd): a station for each skill
var party_seats: Node                      # ... sat on by the party (kparty_seats.gd): to rest, to eat at the table
var waves: Array = []                      # [{members: [Node3D], band: bool, stance}]: each wave brought in at once (spawn, count > 1)
var _press_at := Vector2(-1.0, -1.0)       # where the left button went down (x < 0: it is up)
var _boxing := false                       # the drag has gone far enough to be a selection box
var _cross: Control
var _aim_i := 0
const AIM_CYCLE := ["", "head", "chest", "stomach", "right_arm", "left_arm", "right_leg", "left_leg"]
var _demo := ""
var _shot := ""
var _t := 0.0
var _step := 0
var _shot_at := -1.0
var _blast_t := 0.28                        # --blast-t=<s>: how long after the blast its picture is taken
var game_mode: KGameMode                    # dev mode / game mode (F9): krator/game_mode.gd
static var _trade_cache: Dictionary = {}
var houses_dw: KDestructWorld = null       # the yard's destructible houses (houses(): krator/destruct), stepped each frame
var rockets: KDestructRockets = null       # the launcher's rockets in flight (_arm_launcher)
var launcher: KDestructLauncherArm = null  # the rocket launcher as a carried weapon
var house_doors: Dictionary = {}           # their kit doors (KratorKitDoors), which fall with their walls
var _focus_fixed := Vector3.INF            # a demo's camera focus, held (INF: the leader's)
var _heap: Dictionary = {}                 # the heap demo's raider, his trail and its drawing
## every staged view (--demo=<name>), as the actions panel's list offers them ("select" is the default one)
const DEMOS := ["select", "inventory", "haul", "cart", "heavy", "first", "body", "fight", "aim", "guard", "spawn", "loot",
	"blast", "hazards", "storm", "ruin", "houses", "heap", "valley", "cracks", "artifacts", "reach", "abilities", "uses",
	"ko", "wounds", "stealth", "wizard", "morale", "needs", "wave", "carry", "pair", "captive", "seats", "train"]
static var _live_next := ""                # a demo asked for from the actions panel: the yard reloads and stages it live
var _live := false                         # this demo runs live (from the panel): no picture, no quitting, the yard stays
var houses_missing: Array = []             # the houses' prototypes not found in the packs (the HUD says so)
var actions_ui: CanvasLayer                # the actions panel (krator/party/yard_actions_panel.gd): every key as a button, the demos
var furniture_compartments: KratorFurnitureCompartments = null


func _ready() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges()
		if a.begins_with("--demo="):
			_demo = a.trim_prefix("--demo=")
		elif a.begins_with("--blast-t="):
			_blast_t = float(a.trim_prefix("--blast-t="))
		elif a.begins_with("--shot="):
			_shot = a.trim_prefix("--shot=").trim_prefix("\"").trim_suffix("\"")
	if _live_next != "":
		_demo = _live_next
		_live = true
		_shot = ""
		_live_next = ""
	_build_yard()
	party = KParty.new()
	party.name = "Party"
	party.set_meta("stepped_by_host", true)
	add_child(party)
	# the sisters as the roster defines them (a copy saved before their arms were made would hold nothing)
	var presets := {}
	for p_v: Variant in PlayerAvatar.get_presets():
		presets[str((p_v as Dictionary).get("id", ""))] = p_v
	for p_v2: Variant in PlayerAvatar.make_recruitable_pc_presets():
		presets[str((p_v2 as Dictionary).get("id", ""))] = p_v2
	var i := 0
	for sid: String in SISTERS:
		if presets.has(sid):
			party.call("add_member", presets[sid], Vector3(-1.2 + 2.4 * float(i), 0.0, 2.0), PI)
			i += 1
	# the Bus Wizard (pc_bus_wizard, Hook's Islanders), the yard's test wizard: he claims every power there is, and here
	# he has them, by the ability bar's hand (his arms fire only when their icon is pressed). His own preset, face and
	# portrait; Ogadei stands in for his body in a checkout without his pieces (git-ignored: build them with
	# tools/godot_native_garments/heroes_bus_wizard_native.py)
	var wiz_base := "pc_bus_wizard" if presets.has("pc_bus_wizard") and FileAccess.file_exists(BUS_WIZARD_COAT) else "pc_ogadei"
	if presets.has(wiz_base):
		var wiz: Dictionary = (presets[wiz_base] as Dictionary).duplicate(true)
		wiz["name"] = "The Bus Wizard"
		wiz["subtitle"] = "Bus Wizard · Hook · every power, for testing" if wiz_base == "pc_bus_wizard" else "Bus Wizard (Ogadei standing in: no pieces) · every power"
		var wm: Node3D = party.call("add_member", wiz, Vector3(0.0, 0.0, 4.2), PI)
		if wm != null:
			make_bus_wizard(wm)
	_stock()
	# the sisters' kit: bandages each, and Kiri a medkit (the bar's Tend and Splint)
	KCombatUses.ensure_items()
	for j: int in party.get("members").size():
		var pm: Node3D = party.get("members")[j]
		if pm.has_meta("all_moves") or pm.get("inv") == null:
			continue
		(pm.get("inv") as RefCounted).call("add", "bandage", 3)
		# and food and water for the road (the sim's needs: KCombatNeeds; the bar's Eat and Drink)
		(pm.get("inv") as RefCounted).call("add", "ration", 3)
		(pm.get("inv") as RefCounted).call("add", "waterskin", 1)
		if j == 1:
			(pm.get("inv") as RefCounted).call("add", "medkit", 1)
	hud = PartyHud.new()
	hud.set("party", party)
	add_child(hud)
	combat = KPartyCombat.new()
	combat.name = "Combat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")
	combat.connect("said", func(text: String): hud.call("say", text))
	hud.call("set_combat", combat)
	party.connect("selection_changed", _on_selection_tools)
	_on_selection_tools()
	# the law of the yard: the isle demo's crime and punishment, the guard's reach the yard's own size
	law = KPartyLaw.new()
	law.name = "Law"
	add_child(law)
	law.call("setup", party, combat, KCrime.new(20261201, {}))  # (crime.arrest and crime.jail from the table: no scene's own reach or sentence, the Sim master's ruling 2026-12-04; a polity's written law may set a sentence)
	law.connect("said", func(text: String): hud.call("say", text))
	for key: String in ["strongbox", "keepers_sword"]:
		if ids.has(key):
			law.call("own", str(ids[key]), "jimjam")
	# the fallen, carried and held: a prisoner pole and a cage by the west wall, a cell against the north wall
	captives = KCaptives.new()
	add_child(captives)
	captives.call("setup", party, combat, law)
	captives.set("exit_at", Vector3(0.0, 0.0, YARD + 6.0))
	captives.connect("said", func(text: String): hud.call("say", text))
	captives.connect("gone", func(m: Node3D): spawned.erase(m))
	ids["pole"] = captives.call("add_restraint", "pole", Vector3(-15.0, 0.0, -8.0), PI * 0.5)
	ids["cage"] = captives.call("add_restraint", "cage", Vector3(-18.6, 0.0, -1.5), PI * 0.5)
	ids["cell"] = captives.call("add_restraint", "cell", Vector3(13.0, 0.0, -19.9), 0.0)
	# the crosshair of the one walked by hand: a small open cross, dark-edged so it reads on anything
	_cross = Control.new()
	_cross.name = "Crosshair"
	_cross.set_anchors_preset(Control.PRESET_CENTER)
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for bar: Array in [[Vector2(-11, -1.5), Vector2(7, 3)], [Vector2(4, -1.5), Vector2(7, 3)], [Vector2(-1.5, -11), Vector2(3, 7)], [Vector2(-1.5, 4), Vector2(3, 7)]]:
		for layer: Array in [[Color(0, 0, 0, 0.75), 1.0], [Color(1, 1, 1, 0.95), 0.0]]:
			var cr := ColorRect.new()
			cr.color = layer[0]
			cr.position = (bar[0] as Vector2) - Vector2(float(layer[1]), float(layer[1]))
			cr.size = (bar[1] as Vector2) + Vector2(float(layer[1]), float(layer[1])) * 2.0
			cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_cross.add_child(cr)
	_cross.visible = false
	hud.add_child(_cross)
	spawn_ui = SpawnPanel.new()
	spawn_ui.name = "SpawnPanel"
	add_child(spawn_ui)
	captive_ui = CaptivePanel.new()
	captive_ui.set("captives", captives)
	captive_ui.set("party", party)
	hud.add_child(captive_ui)
	captives.connect("captive_opened", Callable(captive_ui, "open"))
	_furnish()
	_setup_furniture_compartments()
	_training_ground()
	cam = Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.08
	add_child(cam)
	cam.make_current()
	_place_cam(1.0)
	# dev mode / game mode (krator/game_mode.gd, F9): the spawn panel is a dev tool, gone in game mode with whatever it
	# had armed; the party, its HUD and the fight are the same in both, and nothing is stepped differently
	# (the shared clock control, krator/game_clock.gd: its speeds in game mode; Space stays the yard's tactical pause,
	# a fight with foes standing caps the speed)
	game_mode = KGameMode.attach(self, {"dev": [spawn_ui], "on_change": func(g: bool) -> void:
		if g:
			spawn_ui.set("armed", ""),
		"clock": {"pause_key": KEY_NONE}})
	game_mode.clock.cap_fn = func() -> float:
		return game_mode.clock.fight_cap if not (combat.call("standing", "foe") as Array).is_empty() else INF
	_arm_launcher()
	# the three destructible kit houses in the south (houses()), standing from the start when the yard is the scene
	# opened (Krator.exe --party, the demos): something for the launcher to break (the owner, 2026-12-05). A test that
	# builds the yard as its fixture gets the open yard its raids were timed in, and calls houses() when it wants them
	if get_tree().current_scene == self:
		houses()
	# every key's action as a button and every staged view in a list (the owner, 2026-12-06: nothing behind a hidden key)
	actions_ui = preload("res://krator/party/yard_actions_panel.gd").new()
	actions_ui.name = "ActionsPanel"
	actions_ui.set("yard", self)
	add_child(actions_ui)
	if _live:
		hud.call("say", "Demo: %s" % _demo)


## the rocket launcher (krator/destruct: KDestructLauncherArm): an item in Kira's and the Bus Wizard's kit, equipped in
## the equipment screen (E) like any weapon. In her own eyes (F) a left click fires at what the crosshair is on, X turns
## the warhead between hole and heavy (the heavy brings a house down). Its rockets strike the yard's kit houses (houses():
## --demo=houses, heap, launcher) and the ground; their blast hurts whoever is near, by the director's explosion
func _arm_launcher() -> void:
	KDestructLauncherArm.register_item()
	rockets = KDestructRockets.new()
	rockets.name = "Rockets"
	add_child(rockets)
	rockets.fx = combat.get("fx") as KCombatFx
	var g: Variant = party.get("ground_y")
	rockets.ground_y = 0.0 if not (g is float) else float(g)
	rockets.struck.connect(_on_rocket)
	launcher = KDestructLauncherArm.new()
	launcher.name = "Launcher"
	add_child(launcher)
	launcher.rockets = rockets
	for m_v: Variant in party.get("members"):
		var m := m_v as Node3D
		if m.get("inv") != null and (m.has_meta("all_moves") or m == party.get("members")[0]):
			(m.get("inv") as RefCounted).call("add", KDestructLauncherArm.ITEM, 1)


## a rocket's blast on the people near it (the buildings it broke, KDestructRockets did): the director's explosion
func _on_rocket(at: Vector3, building_id: String, _broke: Array) -> void:
	var r: Dictionary = (rockets.strikes.back() as Dictionary) if not rockets.strikes.is_empty() else {}
	var heavy := str(r.get("kind", "hole")) == "heavy"
	var c: Vector3 = r.get("burst", at)
	(combat.get("director") as KCombatDirector).explode(c, 9.0 if heavy else 3.0, 90.0 if heavy else 45.0, "fire", 12.0 if heavy else 7.0, {})
	if building_id != "":
		hud.call("say", "%s round: %s %s" % ["Heavy" if heavy else "Hole", building_id, "down" if (ids.get("house_" + building_id) as KDestructible) != null and (ids["house_" + building_id] as KDestructible).down else "struck"])


## the one walked by hand fires the launcher at what she looks at: true if she holds it (fired or not: the HUD says why)
func fire_launcher() -> bool:
	var lead: Node3D = party.call("leader")
	if lead == null or launcher == null or not KDestructLauncherArm.held(lead.get("inv")):
		return false
	var c := get_viewport().get_visible_rect().size * 0.5
	var r := _ray(c)
	var res := launcher.fire(lead.get("inv"), r[0], r[1])
	if not bool(res["ok"]):
		hud.call("say", str(res["why"]))
	return true


## what the yard is now, for the game-mode test: every member where she stands, facing, doing, carrying; every thing
## where it lies; the fight's sides. Two equal states give equal KGameMode.digest
func game_state() -> Dictionary:
	var ms: Array = []
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		var inv: RefCounted = m.get("inv")
		ms.append({"id": str(m.get("pid")), "at": m.global_position, "yaw": float(m.get("yaw")), "act": str(m.get("activity")),
			"inv": inv.call("to_dict") if inv != null else {}})
	var th := {}
	for id: String in (party.get("things") as Dictionary):
		var t: Dictionary = (party.get("things") as Dictionary)[id]
		var n := t.get("node") as Node3D
		th[id] = n.global_position if n != null else Vector3.ZERO
	return {"members": ms, "things": th, "party": (combat.call("standing", "party") as Array).size(),
		"foe": (combat.call("standing", "foe") as Array).size()}


## a member made the Bus Wizard, the yard's test wizard: the top of every skill, every style's strikes, every arm (each
## load of each), his arms fired by hand only
static func make_bus_wizard(m: Node3D) -> void:
	var top := {}
	for k: String in ["martial_arts", "melee_atk", "melee_def", "dodge", "toughness", "strength", "dexterity", "perception", "ranged", "medicine", "mechanics", "athletics", "stealth", "leadership"]:
		top[k] = 100.0
	m.set_meta("combat_stats", top)
	m.set("athletics", 100.0)
	m.set("stealth", 100.0)
	var winv: RefCounted = m.get("inv")
	if winv != null:
		winv.set("athletics", 100.0)
	var powers: Array = []
	for id: String in KCombatArms.ARMS.keys():
		powers.append([id, String((KCombatArms.ARMS[id] as Dictionary).get("default", ""))])
	m.set_meta("powers", powers)
	m.set_meta("manual_arms", true)
	m.set_meta("all_moves", true)
	# every use: the supplies in its pack, a cyber mod in its body (KCombatUses)
	m.set_meta("body_mods", ["cyber_eye"])
	KCombatUses.ensure_items()
	var inv: RefCounted = m.get("inv")
	if inv != null:
		for it: Array in [["bandage", 10], ["medkit", 3], ["repair_kit", 3], ["throwing_knife", 8], ["gene_regen", 5], ["gene_adrenal", 5], ["purgative", 5], ["ration", 6], ["waterskin", 1]]:
			inv.call("add", String(it[0]), int(it[1]))


## the Bus Wizard's own icons on the bar: raiders to try things on, a Stalker, the party made whole
func _on_selection_tools() -> void:
	var bar: Node = hud.get("abilities")
	if bar == null:
		return
	var lead: Node3D = party.call("leader")
	if lead == null or not lead.has_meta("all_moves"):
		bar.set("host_abilities", [])
		return
	bar.set("host_abilities", [
		{"id": "host:raiders", "label": "Bring raiders", "glyph": "raiders", "tip": "Three raiders come through the gate (H)",
			"call": func() -> String: return "%d raiders at the gate" % raid(3).size()},
		{"id": "host:stalker", "label": "Bring a Stalker", "glyph": "stalker", "tip": "A plated Stalker walks in: swords barely mark it; try AP rounds, the arc caster, a blast",
			"call": _bring_stalker},
		{"id": "host:stalker_ambush", "label": "Sand Ambush", "glyph": "stalker", "tip": "Buries a Stalker in the sand ahead (alternates Blade and Harpooner): walk close to trigger its sand breakout",
			"call": _bring_ambush_stalker},
		{"id": "host:hours", "label": "Pass six hours", "glyph": "hourglass", "tip": "Six hours on the road go by for the party: hunger, thirst, weariness (and the cold, in cold air) rise; open wounds fester (fever, then the blood poisoned), dressed ones heal, the healed scar",
			"call": _pass_hours},
		{"id": "host:camp", "label": "Make camp", "glyph": "campfire", "tip": "Eight hours asleep by a fire and water: weariness and the cold gone, hunger and thirst risen a little, every waterskin filled; wounds go on festering or healing",
			"call": _make_camp},
		{"id": "host:heal", "label": "Make the party whole", "glyph": "heal", "tip": "Every limb, the blood and the poise back, every status gone",
			"call": _heal_party},
	])


func _bring_stalker() -> String:
	var lead: Node3D = party.call("leader")
	var stn := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
	var body := KMechBody.new().take(stn, "Stalker", party.get("ground_y"))
	party.add_child(body)
	body.position = (lead.call("feet") as Vector3) + Vector3(0.0, 0.0, 12.0)
	combat.call("enlist_mech", body, "foe")
	return "A Stalker comes on"


func _bring_ambush_stalker() -> String:
	var lead: Node3D = party.call("leader")
	var ambs: Array = combat.get("ambushes")
	var variant := "st_harpooner" if (ambs.size() % 2 == 1) else "st_blade"
	var at: Vector3 = (lead.call("feet") as Vector3) + Vector3(0.0, 0.0, 11.5)
	combat.call("add_ambush", variant, at, "foe")
	return "A %s lies buried in the sand ahead" % ("Harpooner Stalker" if variant == "st_harpooner" else "Blade Stalker")


func _heal_party() -> String:
	for m_v: Variant in party.get("members"):
		var f: Dictionary = combat.call("fighter", m_v)
		if f.is_empty():
			continue
		var st := f["stats"] as KCombatStats
		for z: String in KCombatStats.LIMBS:
			st.limbs[z]["hp"] = st.limbs[z]["max_hp"]
			st.limbs[z]["bleed_rate"] = 0.0
			st.limbs[z]["crippled"] = false
		st.blood_pool = st.max_blood_pool
		st.poise = st.max_poise
		st.status.clear()
		st.needs = KCombatNeeds.INIT.duplicate()
		KCombatNeeds.sync(st)
		st.wounds.clear()
		st.scars.clear()
		st.pain = 0.0
	return "The party is whole"


func _make_camp() -> String:
	for m_v: Variant in party.get("members"):
		combat.call("ready_member", m_v)
	var r: Dictionary = combat.call("camp", 8.0)
	return "The party camps eight hours" + _hours_said(r)


func _hours_said(r: Dictionary) -> String:
	var bits := PackedStringArray()
	for m_v: Variant in r:
		var x: Dictionary = r[m_v]
		var who := String((m_v as Node3D).get("who"))
		if float(x["fever"]) > 0.0:
			bits.append("%s fevered%s" % [who, " (septic)" if bool(x["septic"]) else ""])
		if not (x["scarred"] as Array).is_empty():
			bits.append("%s scarred" % who)
		var nd: Dictionary = x.get("needs", {})
		if not (nd.get("crossed", []) as Array).is_empty():
			bits.append("%s %s" % [who, ", ".join(nd["crossed"])])
	return (": " + ", ".join(bits)) if not bits.is_empty() else ""


func _pass_hours() -> String:
	for m_v: Variant in party.get("members"):
		combat.call("ready_member", m_v)
	var r: Dictionary = combat.call("pass_hours", 6.0)
	return "Six hours on the road" + _hours_said(r)


static func ground(_x: float, _z: float) -> float:
	return 0.0


func _build_yard() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.30, 0.46, 0.68)
	psm.sky_horizon_color = Color(0.78, 0.74, 0.66)
	psm.ground_horizon_color = Color(0.62, 0.56, 0.46)
	psm.ground_bottom_color = Color(0.36, 0.31, 0.25)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46.0, 38.0, 0.0)
	sun.light_energy = 1.5
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)
	# the ground: packed earth, a little uneven in colour so a walking figure reads against it
	var gm := MeshInstance3D.new()
	gm.name = "Ground"
	var pm := PlaneMesh.new()
	pm.size = Vector2(YARD * 2.0 + 30.0, YARD * 2.0 + 30.0)
	gm.mesh = pm
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nvarying vec3 wp;\nfloat h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }\nfloat n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }\nvoid vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n\tfloat a = n(wp.xz * 0.35) * 0.6 + n(wp.xz * 1.9) * 0.3 + n(wp.xz * 9.0) * 0.1;\n\tvec3 earth = mix(vec3(0.115, 0.078, 0.046), vec3(0.215, 0.158, 0.098), a);\n\tfloat flag = step(0.94, max(abs(fract(wp.x / 3.0) - 0.5), abs(fract(wp.z / 3.0) - 0.5)) * 2.0);\n\tALBEDO = mix(earth, earth * 0.72, flag * 0.5);\n\tROUGHNESS = 0.95;\n}\n"
	var smat := ShaderMaterial.new()
	smat.shader = sh
	gm.material_override = smat
	add_child(gm)
	# the yard's wall: rammed earth, a gate gap to the south
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.30, 0.215, 0.135)
	wall_mat.roughness = 0.95
	for spec: Array in [[Vector3(0, 1.3, -YARD), Vector3(YARD * 2.0, 2.6, 0.7)], [Vector3(-YARD, 1.3, 0), Vector3(0.7, 2.6, YARD * 2.0)], [Vector3(YARD, 1.3, 0), Vector3(0.7, 2.6, YARD * 2.0)],
			[Vector3(-YARD * 0.55, 1.3, YARD), Vector3(YARD * 0.9, 2.6, 0.7)], [Vector3(YARD * 0.55, 1.3, YARD), Vector3(YARD * 0.9, 2.6, 0.7)]]:
		var w := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = spec[1]
		w.mesh = bm
		w.position = spec[0]
		w.material_override = wall_mat
		add_child(w)


## the eating corner (north east): a tavern table between two log benches, a diwan against the east wall and a brazier
## by it, catalog pieces (Esper's pack); every place on them a seat the party can be sent to (right click: sit, eat)
const CORNER := [["yuni_common_tavern_table", Vector3(15.0, 0.0, -12.0), 0.0], ["hl_rus_log_bench", Vector3(15.0, 0.0, -13.35), 0.0],
	["hl_rus_log_bench", Vector3(15.0, 0.0, -10.65), 0.0], ["dasri_mafraj_diwan", Vector3(20.9, 0.0, -13.0), -PI * 0.5],
	["dasri_qishr_brazier_hearth", Vector3(18.2, 0.0, -10.0), 0.0]]


func _furnish() -> void:
	seats = KSeats.new()
	var col := "catalog-props"
	# Esper's subset pack (git-ignored, settlements/esper/PLAN.md) when it is there, else the full tracked pack, as
	# es_interiors.gd does: a fresh checkout has no esper/props, and the corner came up empty (seats_test failed and hung)
	var dir := "res://data/esper/props" if FileAccess.file_exists("res://data/esper/props/catalog-props.glb") else "res://data/vehicles"
	var loader := KratorVehiclesLoader.new(dir)
	for p: Array in CORNER:
		loader.only_protos["%s:%s#0" % [col, str(p[0])]] = true
	var have := FileAccess.file_exists(dir + "/catalog-props.glb") and loader.ensure_collection(col)
	var body := StaticBody3D.new()
	body.name = "Corner"
	add_child(body)
	for p: Array in CORNER:
		var P: Dictionary = loader.get_proto(col, str(p[0]), 0) if have else {}
		if P.is_empty():
			continue
		var m: Dictionary = P["meta"]
		var dims := Vector3(float(m.get("w", 1.0)), float(m.get("h", 1.0)), float(m.get("d", 1.0)))
		var arrs: Array = []
		for s_v: Variant in (P["surfaces"] as Array):
			arrs.append((s_v as Dictionary)["arrays"])
			var mi := MeshInstance3D.new()
			mi.mesh = (s_v as Dictionary)["array_mesh"]
			mi.position = p[1]
			mi.rotation.y = float(p[2])
			body.add_child(mi)
		seats.call("add_piece", str(p[0]), p[1], float(p[2]), dims, "corner", KSeats.seat_height(arrs))
	seats.call("link")
	party_seats = KPartySeats.new()
	add_child(party_seats)
	party_seats.call("setup", party, seats)
	party_seats.connect("said", func(text: String): hud.call("say", text))
	ids["table_seat"] = ""
	for s_v2: Variant in (seats.get("seats") as Array):
		var s2: Dictionary = s_v2
		if str(s2["table"]) != "" and str(ids["table_seat"]) == "":
			ids["table_seat"] = str((party_seats.get("thing_by_seat") as Dictionary)[str(s2["id"])])
		if bool(s2["backed"]) and not ids.has("diwan_seat"):
			ids["diwan_seat"] = str((party_seats.get("thing_by_seat") as Dictionary)[str(s2["id"])])


## a trade prop's model (data/props/trade), a fresh copy
## the training ground: a station for each skill a character grows (krator/ktraining.gd), along the north wall,
## the two lanes before them and the archery butt by the cell, shot at from its mark 8 m south
const TRAIN_GROUND := [["lifting_stones", Vector3(-19.0, 0, -19.4)], ["conditioning_post", Vector3(-16.2, 0, -19.4)],
	["wooden_man", Vector3(-13.6, 0, -19.4)], ["pell", Vector3(-11.0, 0, -19.4)], ["quintain", Vector3(-8.2, 0, -19.4)],
	["speed_bag", Vector3(-5.4, 0, -19.4)], ["drill_gong", Vector3(-2.4, 0, -19.4)],
	["swing_bags", Vector3(-17.6, 0, -15.0)], ["sand_table", Vector3(-13.8, 0, -15.0)],
	["mechanism_bench", Vector3(-7.2, 0, -15.0)], ["running_lane", Vector3(-13.0, 0, -11.2)], ["gravel_walk", Vector3(-3.4, 0, -11.2)],
	["archery_butt", Vector3(6.0, 0, -20.4)]]


func _training_ground() -> void:
	training = KTraining.new()
	add_child(training)
	training.call("setup", party, self)
	training.connect("said", func(text: String): hud.call("say", text))
	for st: Array in TRAIN_GROUND:
		ids["train_" + str(st[0])] = training.call("add", str(st[0]), st[1] as Vector3, 0.0)


static func trade_model(key: String) -> Node3D:
	if not _trade_cache.has(key):
		var node: Node3D = null
		var path := TRADE + key + ".glb"
		if FileAccess.file_exists(path):
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			preload("res://krator/glb_mips.gd").want(st)
			if doc.append_from_file(path, st) == OK:
				node = doc.generate_scene(st) as Node3D
		_trade_cache[key] = node
	var tpl: Node3D = _trade_cache[key]
	return (tpl.duplicate() as Node3D) if tpl != null else Node3D.new()


## a trade prop stood in the yard as a thing to haul: its weight is its box's volume, filled as it is (`solid`), in
## its material
func _load(key: String, label: String, mat: String, solid: float, at: Vector3, yaw: float = 0.0, store_places: int = 0, copies: int = 1) -> String:
	var holder := Node3D.new()
	holder.name = key
	var bb := AABB()
	for c in range(copies):
		var model := trade_model(key)
		bb = KItemThumbs.bounds(model)
		if bb.size.length() < 0.01:
			bb = AABB(Vector3(-0.4, 0.0, -0.3), Vector3(0.8, 0.6, 0.6))
		# several of a thing stand side by side as one load
		model.position = Vector3(-bb.get_center().x + (float(c) - float(copies - 1) * 0.5) * (bb.size.x + 0.04), -bb.position.y, -bb.get_center().z)
		holder.add_child(model)
	var half := Vector3(bb.size.x * float(copies), bb.size.y, bb.size.z) * 0.5
	var mass := bb.size.x * bb.size.y * bb.size.z * solid * KItems.density(mat) * float(copies)
	if store_places > 0:
		return party.call("add_store", holder, at, label, store_places, mass, half, yaw)
	return party.call("add_haulable", holder, at, label, mass, half, yaw)


func _first(key: String, value: String, also: String = "") -> String:
	for id_v: Variant in KItems.ids_where(key, value):
		if also == "" or str(id_v).contains(also):
			return str(id_v)
	return ""


func _stock() -> void:
	# loose things by the gate: arms, a shield, tools, food, arrows, something to wear, two packs
	var loose: Array = [["spear", 1], ["sword", 1], ["shield", 1], ["hammer", 1], ["pickaxe", 1], ["bread", 3], ["bucket", 1], ["lantern", 1]]
	var arrow := _first("kind", "arrow")
	if arrow != "":
		loose.append([arrow, 24])
	var x := -6.0
	for row: Array in loose:
		if KItems.has_item(str(row[0])):
			ids[str(row[0])] = party.call("add_item", str(row[0]), int(row[1]), Vector3(x, 0.0, 5.5), 0.5 + x)
			x += 1.4
	var packs: Array = KItems.ids_where("cat", "pack")
	var small := ""
	var large := ""
	for p_v: Variant in packs:
		var it := KItems.get_item(str(p_v))
		if not str(p_v).contains("_f_") or it.has("est"):
			continue                          # the sisters' body's cut, and a model that is here
		var n := int((it["pack"] as Dictionary).get("slots", 0))
		if n <= 12 and small == "":
			small = str(p_v)
		if n >= 32 and large == "":
			large = str(p_v)
	if small != "":
		ids["small_pack"] = party.call("add_item", small, 1, Vector3(-5.0, 0.0, 7.6), 0.3)
	if large != "":
		ids["large_pack"] = party.call("add_item", large, 1, Vector3(-3.0, 0.0, 7.6), -0.4)
	var plate := ""
	for a_v: Variant in KItems.ids_where("slot", "torso"):
		var it2 := KItems.get_item(str(a_v))
		if str(a_v).contains("_f_") and str(it2.get("mat", "")) == "steel" and not it2.has("est"):
			plate = str(a_v)
			break
	if plate != "":
		ids["plate"] = party.call("add_item", plate, 1, Vector3(-1.0, 0.0, 7.6), 0.0)
	# chests: opened like any inventory
	ids["larder"] = _load("container_larder_chest", "Larder chest", "hardwood", 0.22, Vector3(5.0, 0.0, 4.0), -0.5, 24)
	ids["tools"] = _load("guild_tool_chest", "Guild tool chest", "hardwood", 0.25, Vector3(7.2, 0.0, 2.6), 0.3, 16)
	var larder: RefCounted = (party.get("things") as Dictionary)[ids["larder"]]["inv"]
	for row2: Array in [["bread", 6], ["cup", 2], ["bowl", 2], ["ladle", 1]]:
		if KItems.has_item(str(row2[0])):
			larder.call("add", str(row2[0]), int(row2[1]))
	var tools: RefCounted = (party.get("things") as Dictionary)[ids["tools"]]["inv"]
	for tid: String in ["hammer", "saw", "smith_tongs", "sickle", "hoe"]:
		if KItems.has_item(tid):
			tools.call("add", tid, 1)
	# the Jimjam keeper's own, by the east wall: a strongbox and a sword laid by it (taking them is theft: the law's)
	ids["strongbox"] = _load("guild_tool_chest", "The keeper's strongbox", "hardwood", 0.25, Vector3(10.5, 0.0, 7.0), -1.1, 12)
	var strong: RefCounted = (party.get("things") as Dictionary)[ids["strongbox"]]["inv"]
	for row3: Array in [["lantern", 1], ["cup", 3], ["bread", 2], ["hammer", 1]]:
		if KItems.has_item(str(row3[0])):
			strong.call("add", str(row3[0]), int(row3[1]))
	if KItems.has_item("sword"):
		ids["keepers_sword"] = party.call("add_item", "sword", 1, Vector3(9.4, 0.0, 8.3), 1.9)
	# loads: what one can lift, what takes both, what the two of them cannot shift
	ids["crate"] = _load("container_slatted_crate", "Slatted crate", "wood", 0.35, Vector3(-7.0, 0.0, -2.0), 0.2)
	ids["barrel"] = _load("container_banded_barrel", "Full barrel", "water", 0.70, Vector3(-4.0, 0.0, -4.5))
	ids["bale"] = _load("cotton_bale", "Cotton bale", "cotton", 0.9, Vector3(-9.5, 0.0, -5.0), 0.7)
	ids["salt"] = _load("salt_block", "Salt block", "stone", 0.82, Vector3(0.5, 0.0, -6.0), 0.1)
	# the coffer is the two-handed lift: ~290 kg on the current model, over one sister's 199 and under the pair's 338 (0.17 made
	# it 377 once the trade model grew, and the pair could not lift it)
	ids["coffer"] = _load("container_treasury_coffer", "Iron-bound coffer, full", "iron", 0.13, Vector3(4.5, 0.0, -5.0), -0.3)
	ids["ingots"] = _load("bronze_ingot_stack", "Pallet of bronze ingots", "bronze", 0.62, Vector3(8.5, 0.0, -7.5), 0.4, 0, 4)
	# a cart: its bed is a store, and it is pulled on its wheels by one strong enough for it and its load
	var sp := KratorCaravanSpawner.new()
	var tr: Dictionary = sp.spawn_trailer("fc_narrow_wynd_cask_dray")
	sp.free()
	if not tr.is_empty():
		var cart_root := tr["root"] as Node3D
		var cb := KItemThumbs.bounds(cart_root)
		var tare := cb.size.x * cb.size.y * cb.size.z * 0.07 * KItems.density("hardwood")
		ids["cart"] = party.call("add_cart", cart_root, Vector3(11.0, 0.0, 7.0), "Cask dray", 16, tare, float(tr["wheelbase_m"]), float(tr["wheel_radius"]), tr["wheel_rig"], -2.0, cb.size * 0.5)


func _load_furniture_glb(res_path: String) -> Node3D:
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p):
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


## Attach articulated lids to all yard chests AND stage multi-compartment furniture (Apothecary Cabinet &
## Strongbox Desk) whose individual drawers/doors/lids open with [E] alongside their own KInventory.
func _setup_furniture_compartments() -> void:
	furniture_compartments = KratorFurnitureCompartments.new()
	furniture_compartments.name = "FurnitureCompartments"
	add_child(furniture_compartments)
	var th: Dictionary = party.get("things")
	for k: String in ["larder", "tools", "strongbox"]:
		var tid := str(ids.get(k, ""))
		if tid != "" and th.has(tid):
			furniture_compartments.attach_party_store(tid, th[tid] as Dictionary)
	party.connect("store_opened", func(t: Dictionary, m: Node3D) -> void:
		furniture_compartments.sync_party_store(t, true, m))
	hud.connect("store_closed", func(_t: Dictionary) -> void:
		furniture_compartments.close_compartment())
	# Multi-compartment Xanadu Rosewood Apothecary Cabinet (2 sliding drawers + 2 pierced-jali doors)
	var cab := _load_furniture_glb("res://data/furniture/xanadu_rosewood_apothecary_cabinet.glb")
	if cab != null:
		cab.position = Vector3(6.2, 0.0, 5.6)
		cab.rotation.y = -0.55
		add_child(cab)
		var cids: Array = furniture_compartments.register_furniture(cab, "Rosewood Apothecary Cabinet")
		ids["apothecary_cabinet_compartments"] = cids
		var stocks: Array = [["bread", 4], ["cup", 2], ["lantern", 1], ["bowl", 3]]
		for i in range(mini(cids.size(), stocks.size())):
			var inv: RefCounted = (furniture_compartments.compartments[str(cids[i])] as Dictionary)["inv"]
			var row: Array = stocks[i]
			if KItems.has_item(str(row[0])):
				inv.call("add", str(row[0]), int(row[1]))
	# Multi-compartment Voth Brass Strongbox Desk (hinged writing lid + sliding cash drawer)
	var desk := _load_furniture_glb("res://data/furniture/voth_arcology_brass_strongbox_desk.glb")
	if desk != null:
		desk.position = Vector3(8.4, 0.0, 4.4)
		desk.rotation.y = -0.85
		add_child(desk)
		var dids: Array = furniture_compartments.register_furniture(desk, "Voth Brass Strongbox Desk")
		ids["strongbox_desk_compartments"] = dids
		var dstocks: Array = [["hammer", 1], ["lantern", 2]]
		for i in range(mini(dids.size(), dstocks.size())):
			var inv2: RefCounted = (furniture_compartments.compartments[str(dids[i])] as Dictionary)["inv"]
			var row2: Array = dstocks[i]
			if KItems.has_item(str(row2[0])):
				inv2.call("add", str(row2[0]), int(row2[1]))


## raiders at the gate: `n` of the fell gangs, each sent at one of the party, from `z` south
var _raids := 0
var _demo_band: Array = []


func raid(n: int = 3, z: float = YARD - 3.0, skill: float = 0.6) -> Array:
	var out: Array = []
	_raids += 1                                   # (each raid a band of its own: it breaks as one)
	var mine: Array = party.get("members")
	for i in range(n):
		var k := (combat.get("foes") as Array).size()
		var preset := PlayerAvatar.roll_random_preset(4100 + 37 * k, "fellgangs", "male", "raider_%d" % (k + 1))
		var foe: Node3D = combat.call("add_foe", preset, Vector3((float(i) - float(n - 1) * 0.5) * 1.8, 0.0, z), PI, skill, "raid%d" % _raids)
		if foe == null:
			continue
		out.append(foe)
		if not mine.is_empty():
			combat.call("order_attack", [foe], mine[i % mine.size()])
	if not out.is_empty():
		hud.call("say", "%d raiders at the gate" % out.size())
	return out


## three kit houses in the south of the yard between the gate and the sisters, set out as a settlement sets out its lots
## (KratorMultikitCity.build_plan, MultiMesh batches), each then swapped for a KDestructible (KDestructWorld.swap_lot)
## and given to the fight as a ruin: its walls are in the fight's paths, a blast or burning ground hurts it, its debris
## crushes and is walked on; its doors fall with their walls. Returns the KDestructWorld (null when the packs are missing)
const HOUSES := [["islanders", "ie-shelter-long", Vector3(-11.0, 0.0, 11.0), 0.0, "shelter"], ["yuni", "poor_mud_house", Vector3(2.0, 0.0, 12.0), 0.0, "mud"],
	["highlands-rustic", "hl_rus_wynd_house_a", Vector3(13.5, 0.0, 11.0), 0.0, "stone"]]


func houses() -> KDestructWorld:
	if houses_dw != null:
		return houses_dw
	KDestructParams.on = true            # (the yard opts in to destruction)
	var city := KratorMultikitCity.new()
	city.enable_lighting = false
	var lots: Array = []
	for h: Array in HOUSES:
		city.only_protos["%s:%s#0" % [h[0], h[1]]] = true
		var at: Vector3 = h[2]
		lots.append({"id": h[4], "kit": h[0], "key": h[1], "v": 0, "x": at.x, "y": at.y, "z": at.z, "ry": h[3]})
	var town := city.build_plan({"lots": lots})
	town.name = "Houses"
	add_child(town)
	houses_dw = KDestructWorld.new()
	houses_dw.name = "Destruct"
	add_child(houses_dw)
	houses_dw.hazards = combat.get("hazards") as KHazardSet
	house_doors = KratorKitDoors.create_rig(self, "HouseDoors")
	var g: Variant = party.get("ground_y")
	for L: Dictionary in lots:
		var pid := "%s:%s#0" % [L["kit"], L["key"]]
		var xf := KratorMultikitCity._lot_transform(L)
		var b := houses_dw.swap_lot(city, town.get_node("Buildings"), pid, xf, String(L["id"]),
			{"collide": true, "ground_fn": g if g is Callable else Callable()})
		if b == null:
			push_warning("party_yard: %s not in the packs (link godot/data/kits)" % pid)
			houses_missing.append(pid)
			continue
		combat.call("add_ruin", b)
		var meta: Dictionary = b.cut["meta"]
		var doors := KratorKitDoors.add_building_doors(house_doors, {"id": b.id, "transform": xf, "lighting": meta.get("lighting", {}),
			"kit_id": String(L["kit"])}, true)
		b.attach_doors(house_doors, doors)
		ids["house_" + b.id] = b
	if not houses_missing.is_empty() and hud != null:
		hud.call("say", "No house for %s: not in the packs (link godot/data/kits)" % ", ".join(houses_missing))
	if actions_ui != null:
		actions_ui.call("refresh")
	return houses_dw


## why the yard has fewer houses than HOUSES, for the HUD ("" when all three stand or none were asked for)
func houses_note() -> String:
	if houses_dw == null:
		return ""
	if houses_missing.is_empty():
		return "%d houses stand" % HOUSES.size()
	return "Missing from the packs: %s\n(link or export godot/data/kits/<kit>.glb)" % ", ".join(houses_missing)


## the heap demo's drawing on the ground: the raider's trail (yellow) and every house's nav blocks (red), flat ribbons
func _draw_heap() -> void:
	var mi := _heap.get("draw") as MeshInstance3D
	if mi == null:
		return
	var im := mi.mesh as ImmediateMesh
	im.clear_surfaces()
	var lines: Array = []
	var tr: PackedVector3Array = _heap["trail"]
	for k in range(1, tr.size()):
		lines.append([tr[k - 1] + Vector3(0.0, 0.06, 0.0), tr[k] + Vector3(0.0, 0.06, 0.0), Color(1.0, 0.82, 0.1), 0.16])
	for b_v: Variant in houses_dw.buildings:
		for nb: Array in (b_v as KDestructible).nav_blocks():
			var pts: PackedVector3Array = nb[0]
			for k2 in pts.size():
				var a := pts[k2] + Vector3(0.0, 0.08, 0.0)
				var c := pts[(k2 + 1) % pts.size()] + Vector3(0.0, 0.08, 0.0)
				lines.append([a, c, Color(0.95, 0.18, 0.12), 0.1])
	if lines.is_empty():
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mat)
	for l: Array in lines:
		var a2: Vector3 = l[0]
		var b2: Vector3 = l[1]
		var d := b2 - a2
		d.y = 0.0
		if d.length() < 1e-3:
			continue
		var s := Vector3(-d.z, 0.0, d.x).normalized() * float(l[3]) * 0.5
		im.surface_set_color(l[2])
		for v: Vector3 in [a2 - s, b2 - s, b2 + s, a2 - s, b2 + s, a2 + s]:
			im.surface_add_vertex(v)
	im.surface_end()


static func _trail_len(tr: PackedVector3Array) -> float:
	var n := 0.0
	for k in range(1, tr.size()):
		n += tr[k - 1].distance_to(tr[k])
	return n


func _place_cam(k: float) -> void:
	var lead: Node3D = party.call("leader")
	# a ruin the leader stands in is cut away above its storey, so the camera sees the floor it is on
	if combat != null and lead != null:
		var lf: Vector3 = lead.call("feet")
		for r_v: Variant in combat.get("ruins"):
			var r := r_v as KRuin
			if r == null or not is_instance_valid(r):
				continue
			var inside := r.covers(lf.x, lf.z) and not r.down
			r.set_cutaway(lf.y + r.storey_h * 0.85 if inside else INF)
	if bool(party.get("first_person")) and lead != null:
		cam.global_position = party.call("eye")
		cam.rotation = Vector3(fp_pitch, fp_yaw + PI, 0.0)
		return
	if _focus_fixed != Vector3.INF:
		focus = _focus_fixed                  # (a demo's own view: the heap)
	elif lead != null:
		focus = focus.lerp((lead.call("feet") as Vector3) + Vector3(0.0, 1.0, 0.0), k)
	var dir := Vector3(sin(cam_yaw) * cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch))
	cam.global_position = focus + dir * cam_dist
	cam.look_at(focus, Vector3.UP)


func _ray(at: Vector2) -> Array:
	return [cam.project_ray_origin(at), cam.project_ray_normal(at)]


## Space stops and starts the clock wherever the mouse or focus is: it is taken before any button could take it
func _input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_SPACE:
		toggle_clock()
		get_viewport().set_input_as_handled()


func toggle_clock() -> bool:
	var dir := combat.get("director") as KCombatDirector
	var p := dir.toggle_tactical_pause()
	hud.call("say", "The clock is stopped: orders wait (Space)" if p else "The clock runs")
	var bar: Node = hud.get("abilities")
	if bar != null:
		bar.set("paused", p)
	return p


## where a ray meets the yard's ground (null when it looks up, or past the yard)
func _ground_at(o: Vector3, d: Vector3) -> Variant:
	if d.y > -1e-4:
		return null
	var p := o + d * ((ground(o.x, o.z) - o.y) / d.y)
	if absf(p.x) > YARD or absf(p.z) > YARD:
		return null
	return Vector3(p.x, ground(p.x, p.z), p.z)


## one brought into the yard (the spawn panel's spec: {people, sex, hold, skill, status, stance, guard, thief, count,
## packs, band}), standing at `at` facing the party. With count > 1 a wave: that many at once in a wedge behind the first,
## each with the pack the spec says, kept together as one party when `band` (the rest follow the first; of the player's
## stance, all of them the player's). Returns the first one's node (null if no figure could be made)
func spawn(spec: Dictionary, at: Vector3) -> Node3D:
	var count := clampi(int(spec.get("count", 1)), 1, 12)
	var face := Vector3.ZERO
	var ms0: Array = party.get("members")
	if not ms0.is_empty():
		face = (ms0[0] as Node3D).global_position
	var fwd := Vector3(face.x - at.x, 0.0, face.z - at.z)
	fwd = fwd.normalized() if fwd.length() > 0.1 else Vector3(0.0, 0.0, -1.0)
	var side := Vector3(fwd.z, 0.0, -fwd.x)
	var wave: Array = []
	for i in range(count):
		var row := (i + 1) / 2
		var off := -fwd * 1.5 * float(row) + side * 1.1 * float(row) * (1.0 if i % 2 == 1 else -1.0)
		var p := at + off
		p.x = clampf(p.x, -YARD + 0.8, YARD - 0.8)
		p.z = clampf(p.z, -YARD + 0.8, YARD - 0.8)
		p.y = ground(p.x, p.z)
		var m := _spawn_one(spec, p, count > 1)
		if m == null:
			continue
		_fill_pack(m, str(spec.get("packs", "")), spawned.size())
		wave.append(m)
	if count > 1 and not wave.is_empty():
		waves.append({"members": wave, "band": bool(spec.get("band", true)), "stance": str(spec.get("stance", "hostile"))})
		for m2: Node3D in wave:
			m2.set_meta("wave", waves.size() - 1)
		var what := str(spec.get("packs", ""))
		hud.call("say", "A wave of %d comes in%s%s" % [wave.size(), (", led by " + str(wave[0].get("who"))) if bool(spec.get("band", true)) else "",
			(" (packs: %s)" % what) if what != "" else ""])
	return wave[0] if not wave.is_empty() else null


## what each of a wave carries in a pack on the back: provisions, trade goods, plunder or spare arms ("" nothing)
func _fill_pack(m: Node3D, kind: String, k: int) -> void:
	if kind == "":
		return
	var inv: RefCounted = m.get("inv")
	if inv == null:
		return
	var preset: Dictionary = m.get("preset")
	var cut := "_f_" if str(preset.get("gender", "male")) == "female" else "_m_"
	var packs: Array = KItems.ids_where("cat", "pack")
	var pack_id := ""
	for p_v: Variant in packs:
		var it := KItems.get_item(str(p_v))
		var slots := int((it.get("pack", {}) as Dictionary).get("slots", 0))
		if str(p_v).contains(cut) and not it.has("est") and slots >= 12 and slots <= 24:
			pack_id = str(p_v)
			if (hash(str(p_v)) + k) % 3 == 0:
				break
	if pack_id != "" and not (inv.get("worn") as Dictionary).has("back"):
		inv.call("add", pack_id, 1, "body")
		var body: Array = inv.get("body")
		for i in range(body.size()):
			if body[i] != null and str((body[i] as Dictionary)["id"]) == pack_id:
				inv.call("equip_from", "body", i, "back")
				break
	var rows: Array = []
	match kind:
		"provisions":
			rows = [["bread", 3]]
			var food: Array = KItems.ids_where("cat", "food")
			for j in range(2):
				if not food.is_empty():
					rows.append([str(food[(k * 7 + j * 13) % food.size()]), 1])
		"trade":
			var gear: Array = KItems.ids_where("cat", "gear")
			var tools: Array = KItems.ids_where("cat", "tool")
			for j in range(3):
				var pool: Array = gear if j % 2 == 0 else tools
				if not pool.is_empty():
					rows.append([str(pool[(k * 11 + j * 29) % pool.size()]), 1])
		"plunder":
			var dear: Array = []
			for id_v: Variant in KItems.ids_where("cat", "gear") + KItems.ids_where("cat", "tool"):
				if str(KItems.get_item(str(id_v)).get("mat", "")) in ["gold", "silver", "brass", "bronze", "copper"]:
					dear.append(id_v)
			for j in range(3):
				if not dear.is_empty():
					rows.append([str(dear[(k * 5 + j * 17) % dear.size()]), 1])
		"arms":
			for w: String in ["sword", "dagger", "shield"]:
				if KItems.has_item(w):
					rows.append([w, 1])
			var arrow := _first("kind", "arrow")
			if arrow != "":
				rows.append([arrow, 12])
	for r: Array in rows:
		if KItems.has_item(str(r[0])):
			inv.call("add", str(r[0]), int(r[1]), "pack")
	m.set_meta("packs", kind)


## a wave kept together: the rest go where the first is (in the wedge behind him); an allied wave's first keeps by the
## party's leader. Not while a fight is on (then each fights), and not the player's own (the party's orders move them)
## one in the yard put out of the fight at once, by a blow to the head: out cold, or (`dead`) dead (tests and demos)
func knock_out(m: Node3D, dead: bool = false) -> void:
	var f: Dictionary = combat.call("fighter", m)
	if f.is_empty():
		return
	var head: Dictionary = (f["stats"] as KCombatStats).limbs["head"]
	head["hp"] = -float(head["max_hp"]) * (0.9 if dead else 0.05)
	combat.call("_down", f, {}, "head")


func _step_waves() -> void:
	if bool(combat.get("fighting")):
		return
	for w_v: Variant in waves:
		var w: Dictionary = w_v
		if not bool(w["band"]) or str(w["stance"]) in ["player", "hostile"]:
			continue
		var alive: Array = []
		for m_v: Variant in w["members"]:
			var m := m_v as Node3D
			if m == null or not is_instance_valid(m):
				continue
			var f: Dictionary = combat.call("fighter", m)
			if not f.is_empty() and (f["ai"] as KCombatAI).out:
				continue
			if str(m.get_meta("stance", w["stance"])) != str(w["stance"]):
				continue                            # (its stance was set apart from the wave's: its own now)
			alive.append(m)
		if alive.size() < 1:
			continue
		var lead := alive[0] as Node3D
		var lf: Vector3 = lead.call("feet")
		if str(w["stance"]) == "ally":
			var pl: Node3D = party.call("leader")
			if pl != null:
				var pf: Vector3 = pl.call("feet")
				if lf.distance_to(pf) > 5.0 and (lead.get("path") as Array).is_empty():
					var to := (lf - pf).normalized()
					lead.call("go_to", [pf + to * 3.5], {})
		var ly := float(lead.get("yaw"))
		var fwd := Vector3(sin(ly), 0.0, cos(ly))
		var side := Vector3(fwd.z, 0.0, -fwd.x)
		for i in range(1, alive.size()):
			var m3 := alive[i] as Node3D
			var row := (i + 1) / 2
			var slot := lf - fwd * 1.5 * float(row) + side * 1.1 * float(row) * (1.0 if i % 2 == 1 else -1.0)
			var mf: Vector3 = m3.call("feet")
			var path: Array = m3.get("path")
			if Vector2(mf.x - slot.x, mf.z - slot.z).length() > 1.2 and (path.is_empty() or (path[path.size() - 1] as Vector3).distance_to(slot) > 1.5):
				m3.call("go_to", [Vector3(slot.x, ground(slot.x, slot.z), slot.z)], {"yaw": ly})


func _spawn_one(spec: Dictionary, at: Vector3, quiet: bool = false) -> Node3D:
	var n := spawned.size() + 1
	var sex := str(spec.get("sex", ""))
	if sex == "":
		sex = "female" if n % 2 == 1 else "male"
	var people := str(spec.get("people", "jimjam"))
	var preset := PlayerAvatar.roll_random_preset(7000 + 53 * n, people, sex, "spawn_%d" % n)
	preset["hold"] = (spec.get("hold", {}) as Dictionary).duplicate()
	var face := Vector3.ZERO
	var ms: Array = party.get("members")
	if not ms.is_empty():
		face = (ms[0] as Node3D).global_position
	var to := face - at
	var yaw := atan2(to.x, to.z) if Vector2(to.x, to.z).length() > 0.1 else PI
	var stance := str(spec.get("stance", "hostile"))
	var status: Array = spec.get("status", [])
	var skill := float(spec.get("skill", 0.75))
	var m: Node3D = null
	if stance == "player":
		m = party.call("add_member", preset, at, yaw)
		m.set_meta("skill", skill)
		if not status.is_empty():
			m.set_meta("status", status.duplicate())
		m.set_meta("stance", "player")
		if not (combat.call("standing", "foe") as Array).is_empty():
			combat.call("enlist", m, "party")
	else:
		m = combat.call("add_npc", preset, at, yaw, stance, skill, status)
		if m != null:
			m.set_meta("skill", skill)
	if m != null:
		m.set_meta("faction", people)
		if bool(spec.get("guard", false)):
			m.set_meta("guard", true)
		spawned.append(m)
		if bool(spec.get("thief", false)) and law != null and stance != "player":
			var tgt := str(law.call("add_thief", m))
			if tgt != "":
				hud.call("say", "%s has an eye on the %s" % [str(m.get("who")), str(((party.get("things") as Dictionary)[tgt] as Dictionary).get("label", "store"))])
		if not quiet:
			hud.call("say", "%s comes in: %s" % [str(m.get("who")), {"player": "one of yours", "ally": "allied", "neutral": "neutral", "hostile": "hostile"}.get(stance, stance)])
	return m


## the one under a ray: a party member, or another in the world
func _someone_at(o: Vector3, d: Vector3) -> Node3D:
	var other: Node3D = combat.call("foe_at", o, d)
	if other != null:
		return other
	var p: Dictionary = party.call("pick", o, d)
	if str(p.get("kind", "")) == "member":
		return p.get("member") as Node3D
	return null


## a left click while the spawn panel waits for one: true if it took it
func _spawn_click(at: Vector2) -> bool:
	var mode := str(spawn_ui.get("armed"))
	if mode == "":
		return false
	var r := _ray(at)
	if mode == "place":
		var g: Variant = _ground_at(r[0], r[1])
		if g == null:
			hud.call("say", "Click the yard's ground")
			return true
		spawn(spawn_ui.call("spec"), g as Vector3)
		return true
	var who := _someone_at(r[0], r[1])
	if who == null:
		hud.call("say", "Click someone")
		return true
	if not bool(combat.call("set_stance", who, str(spawn_ui.call("stance")))):
		hud.call("say", "%s cannot be made that (the last of the party stays; the fallen lie)" % str(who.get("who")))
	return true


func _unhandled_input(ev: InputEvent) -> void:
	var fp: bool = party.get("first_person")
	var mm := ev as InputEventMouseMotion
	if mm != null:
		if fp:
			fp_yaw -= mm.relative.x * 0.0032
			fp_pitch = clampf(fp_pitch - mm.relative.y * 0.0032, -1.3, 1.3)
		elif _orbiting:
			cam_yaw -= mm.relative.x * 0.006
			cam_pitch = clampf(cam_pitch - mm.relative.y * 0.005, -1.45, -0.12)
		elif _press_at.x >= 0.0 and (_boxing or mm.position.distance_to(_press_at) > 7.0):
			# the left button held and dragged: a box to select by
			_boxing = true
			hud.call("set_box", Rect2(_press_at, mm.position - _press_at))
			hud.call("set_hover", "", mm.position)
		else:
			var r := _ray(mm.position)
			var on_foe := str(combat.call("hover", r[0], r[1]))
			var tip := on_foe
			if on_foe != "":
				var note_p := str(law.call("person_note", combat.call("foe_at", r[0], r[1])))
				tip += ("\n" + note_p) if note_p != "" else ""
			else:
				tip = str(party.call("hover", r[0], r[1]))
				var note_t := str(law.call("thing_note", str(party.get("hover_id")))) if str(party.get("hover_id")) != "" else ""
				tip += ("\n" + note_t) if note_t != "" and tip != "" else ""
			hud.call("set_hover", tip, mm.position)
		return
	var mb := ev as InputEventMouseButton
	if mb != null:
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			cam_dist = maxf(3.0, cam_dist * 0.9)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			cam_dist = minf(40.0, cam_dist * 1.1)
		elif mb.button_index == MOUSE_BUTTON_LEFT and not fp:
			# the left button acts when it comes up: a drag in between was a box (everyone in it is selected; shift
			# or ctrl adds them to those selected), no drag a click (a character selects, a thing sends the selected)
			if mb.pressed:
				_press_at = mb.position
				_boxing = false
			elif _press_at.x >= 0.0:
				if _boxing:
					party.call("select_in_rect", Rect2(_press_at, mb.position - _press_at), Callable(cam, "unproject_position"),
						func(p: Vector3) -> bool: return not cam.is_position_behind(p), mb.shift_pressed or mb.ctrl_pressed)
					hud.call("set_box", Rect2())
				elif _spawn_click(mb.position):
					pass
				else:
					var r1 := _ray(mb.position)
					if not bool(combat.call("click", r1[0], r1[1], false, mb.shift_pressed)):
						party.call("click", r1[0], r1[1], false, mb.shift_pressed, mb.ctrl_pressed)
				_press_at = Vector2(-1.0, -1.0)
				_boxing = false
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			# from her own eyes the click is on what she looks at
			var at := get_viewport().get_visible_rect().size * 0.5 if fp else mb.position
			var r2 := _ray(at)
			var right := mb.button_index == MOUSE_BUTTON_RIGHT
			if fp and not right and fire_launcher():
				pass                             # (the launcher in her hands: a rocket at what she looks at)
			elif fp and strike_at(r2[0], r2[1], right):
				pass                             # (a blow by hand at what she looks at)
			elif not bool(combat.call("click", r2[0], r2[1], right, mb.shift_pressed)):
				var on: Dictionary = party.call("click", r2[0], r2[1], right, mb.shift_pressed, mb.ctrl_pressed)
				if right and str(on.get("kind", "")) == "ground":
					combat.call("note_move", party.get("selected"))
		return
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.keycode:
		KEY_ESCAPE:
			act_back()
		KEY_F:
			act_first_person()
		KEY_H:
			raid()
		KEY_X:
			act_next_warhead()
		KEY_Q:
			if fp:                                   # (third person, Q turns the camera: the panel's Parry acts anywhere)
				act_defend("parry")
		KEY_C:
			if fp:
				act_defend("dodge")
		KEY_Z:
			act_cycle_aim()
		KEY_I:
			act_inventory()
		KEY_E:
			act_interact_or_equipment()
		KEY_TAB:
			act_next_member()
		KEY_G:
			act_put_down()
		_:
			if k.keycode >= KEY_1 and k.keycode <= KEY_9:
				party.call("select_index", int(k.keycode - KEY_1), k.shift_pressed)


# ---------------------------------------------------------------------------
# the keys' actions, each one function the key and the actions panel's button both call
# ---------------------------------------------------------------------------

## Esc: close what is open (a captive's panel, an armed spawn, first person, a window), else back to the gallery
func act_back() -> void:
	if captive_ui.visible:
		captive_ui.visible = false
	elif str(spawn_ui.get("armed")) != "":
		spawn_ui.call("disarm")
	elif bool(party.get("first_person")):
		_first_person(false)
	elif not bool(hud.call("close_all")):
		KratorGalleryNav.return_to_gallery(get_tree())


## F: walk the selected by hand, from her own eyes (and back)
func act_first_person() -> void:
	_first_person(not bool(party.get("first_person")))


## X: the launcher's next warhead
func act_next_warhead() -> void:
	if launcher != null:
		hud.call("say", "Warhead: %s" % launcher.next_warhead())
	else:
		hud.call("say", "No launcher in the yard")


## Q / C: the leader parries or dodges the blow coming
func act_defend(kind: String) -> void:
	combat.call("defend", party.call("leader"), kind)


## Z: what part the selected go for, the next in the cycle
func act_cycle_aim() -> void:
	_aim_i = (_aim_i + 1) % AIM_CYCLE.size()
	combat.call("order_aim", party.get("selected"), AIM_CYCLE[_aim_i])
	hud.call("say", "Go for the %s" % str(AIM_CYCLE[_aim_i]).replace("_", " ") if AIM_CYCLE[_aim_i] != "" else "Strike where you can")


## I: the leader's inventory
func act_inventory() -> void:
	hud.call("toggle_inventory")


## E: the leader's equipment
func act_equipment() -> void:
	hud.call("toggle_equipment")


## E: open/close aimed or nearby furniture compartment (drawer/door/lid) with inventory sync, else toggle equipment
func act_interact_or_equipment() -> void:
	var leader: Node3D = party.call("leader")
	if furniture_compartments != null and leader != null:
		var feet: Vector3 = leader.call("feet")
		var ro := Vector3.ZERO
		var rd := Vector3.ZERO
		if cam != null:
			if bool(party.get("first_person")):
				ro = cam.global_position
				rd = -cam.global_transform.basis.z
			else:
				var mpos := get_viewport().get_mouse_position()
				ro = cam.project_ray_origin(mpos)
				rd = cam.project_ray_normal(mpos)
		var res: Dictionary = furniture_compartments.interact_e(feet, leader, ro, rd)
		if bool(res.get("handled", false)):
			var comp: Dictionary = res.get("comp", {})
			if bool(res.get("opened", false)):
				hud.call("open_store", comp, leader)
				hud.call("say", "Opened %s" % str(comp.get("label", "Container")))
			else:
				hud.call("close_store")
				hud.call("say", "Closed %s" % str(comp.get("label", "Container")))
			return
	act_equipment()


## Tab: the next member
func act_next_member() -> void:
	var ms: Array = party.get("members")
	var at_i := ms.find(party.call("leader"))
	party.call("select_index", (at_i + 1) % maxi(1, ms.size()))


## G: the leader puts down what she hauls or carries
func act_put_down() -> void:
	for h_v: Variant in (party.get("hauls") as Array).duplicate():
		if ((h_v as Dictionary)["members"] as Array).has(party.call("leader")):
			party.call("put_down", str((h_v as Dictionary)["thing"]))


## the staged views' names, for the actions panel's list
func demo_names() -> Array:
	return DEMOS


## a staged view (DEMOS) run live: the yard is opened again with it, as --demo=<name> would open it, and stays open
func run_demo_live(name_: String) -> void:
	if not DEMOS.has(name_):
		return
	_live_next = name_
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if get_tree().current_scene == self:
		get_tree().reload_current_scene()
	else:
		_live_next = ""
		hud.call("say", "Demos run only when the yard is the scene opened")


## a staged view's end: from the command line the program quits with `code` (1: it could not be staged); live, the
## yard stays as the demo left it
func _demo_end(code: int) -> void:
	if not _live:
		get_tree().quit(code)
		return
	hud.call("say", ("Demo %s staged" % _demo) if code == 0 else ("Demo %s could not be staged" % _demo))
	_demo = ""
	_shot_at = -1.0


## the one walked by hand strikes at what a look is on: true if it was on a foe (struck or not: the HUD says why not)
func strike_at(o: Vector3, d: Vector3, heavy: bool) -> bool:
	var on: Dictionary = combat.call("aim", o, d)
	if on.is_empty():
		return false
	var res: Dictionary = combat.call("strike", party.call("leader"), on["foe"], str(on["zone"]), heavy)
	if bool(res.get("ok", false)):
		hud.call("say", "%s  ·  %s" % [str(res["label"]), str(on["zone"]).replace("_", " ")])
	elif str(res.get("why", "")) != "":
		hud.call("say", str(res["why"]))
	return true


func _first_person(on: bool) -> void:
	party.call("set_first_person", on)
	var lead: Node3D = party.call("leader")
	if on and lead != null:
		fp_yaw = float(lead.get("yaw")) - PI
		fp_pitch = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if bool(party.get("first_person")) else Input.MOUSE_MODE_VISIBLE
	hud.call("set_hover", "", Vector2.ZERO)


func _process(dt: float) -> void:
	var vel := Vector3.ZERO
	if bool(party.get("first_person")):
		var f := Input.get_axis("ui_down", "ui_up") + (1.0 if Input.is_key_pressed(KEY_W) else 0.0) - (1.0 if Input.is_key_pressed(KEY_S) else 0.0)
		var s := (1.0 if Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_A) else 0.0)
		var fwd := Vector3(-sin(fp_yaw + PI), 0.0, -cos(fp_yaw + PI))
		var right := Vector3(fwd.z, 0.0, -fwd.x) * -1.0
		vel = (fwd * clampf(f, -1.0, 1.0) + right * s)
		if vel.length() > 1.0:
			vel = vel.normalized()
		vel *= 4.4 if Input.is_key_pressed(KEY_SHIFT) else 1.9
		var lead: Node3D = party.call("leader")
		# her body faces the way she looks, whichever way she steps (mid blow it stays as the blow has it)
		if lead != null:
			lead.set("look_yaw", fp_yaw if bool(combat.call("can_walk", lead)) else NAN)
		# what she looks at, and what a click would do with it
		var c := get_viewport().get_visible_rect().size * 0.5
		var rc := _ray(c)
		var on_foe := str(combat.call("aim_text", rc[0], rc[1], lead))
		hud.call("set_hover", on_foe if on_foe != "" else str(party.call("hover", rc[0], rc[1])), c + Vector2(8.0, 8.0))
		# mid strike or guard her feet stay where they are
		if lead != null and not bool(combat.call("can_walk", lead)):
			vel = Vector3.ZERO
	else:
		cam_yaw += ((1.0 if Input.is_key_pressed(KEY_Q) else 0.0) - (1.0 if Input.is_key_pressed(KEY_R) else 0.0)) * dt * 1.6
	# (the clock stopped, nobody moves; orders are still taken, and wait)
	if not (combat.get("director") as KCombatDirector).tactical_paused:
		var step := func(d: float) -> void:
			party.call("step", d, vel)
			combat.call("step", d)
			law.call("step", d)
			captives.call("step", d)
			training.call("step", d)
			if rockets != null:
				rockets.dw = houses_dw
				rockets.step(d)
			if houses_dw != null:
				houses_dw.step(d)
				KratorKitDoors.tick(house_doors, d)
			if party_seats != null:
				party_seats.call("step", d, vel)
		if game_mode != null and game_mode.clock != null:
			game_mode.clock.advance(dt, step)
		else:
			step.call(dt)
		_step_waves()
	_cross.visible = bool(party.get("first_person"))
	_place_cam(1.0 - exp(-dt * 6.0))
	if launcher != null:
		var ld: Node3D = party.call("leader")
		if ld != null:
			var look := -cam.global_transform.basis.z
			if not bool(party.get("first_person")):
				var yw := float(ld.get("yaw"))
				look = Vector3(sin(yw), 0.0, cos(yw))     # (a fallback only: the launcher seats by her shoulders)
			# (anyone else who holds one has it laid on her shoulder too, not left a rifle at the hip)
			var others: Array = []
			for m_v: Variant in party.get("members"):
				var m := m_v as Node3D
				if m != ld and m.get("inv") != null and KDestructLauncherArm.held(m.get("inv")) and m.get("fig") != null:
					others.append(m.get("fig"))
			launcher.step(dt, cam, bool(party.get("first_person")), ld.get("inv"), party.call("eye") if bool(party.get("first_person")) else (ld.call("feet") as Vector3) + Vector3(0.0, 1.55, 0.0), look, ld.get("fig"), others)
	if _demo != "" or _shot != "":
		_run_demo(dt)


## the staged views: each a few orders given as the player would give them, then the picture
func _run_demo(dt: float) -> void:
	_t += dt
	var ms: Array = party.get("members")
	if ms.size() < 2:
		if _t > 2.0:
			print("party_yard: the sisters are not here (no character pieces in this checkout)")
			_demo_end(1)
		return
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	match _demo:
		"inventory":
			if _step == 0 and _t > 0.5:
				_step = 1
				for key: String in ["spear", "bread", "shield", "hammer", "large_pack", "plate"]:
					if ids.has(key) and (party.get("things") as Dictionary).has(ids[key]):
						var t: Dictionary = (party.get("things") as Dictionary)[ids[key]]
						(kira.get("inv") as RefCounted).call("add", str(t["item_id"]), int(t["n"]))
						party.call("remove_thing", str(ids[key]))
				var inv: RefCounted = kira.get("inv")
				for i in range((inv.get("body") as Array).size()):
					var st: Variant = (inv.get("body") as Array)[i]
					if st != null and KItems.is_pack(str((st as Dictionary)["id"])):
						inv.call("equip_from", "body", i)
						break
				inv.call("add", "bread", 4, "pack")
				inv.call("add", "lantern", 1, "pack")
				hud.call("toggle_equipment", true)
				cam_dist = 6.5
				cam_yaw = 2.6
			if _step == 1 and _t > 0.9 and int(hud.get("thumbs").call("pending")) == 0:
				_shot_at = _t + 0.5
				_step = 2
		"haul":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				party.call("select", kiri, true)
				party.call("order_interact", str(ids["coffer"]), [], true)
			if _step == 1 and bool(((party.get("things") as Dictionary)[ids["coffer"]] as Dictionary).get("carried", false)):
				_step = 2
				party.call("order_move", Vector3(-2.0, 0.0, 1.5))
				_shot_at = _t + 2.6
				cam_dist = 8.0
				cam_yaw = 0.9
		"cart":
			if _step == 0 and _t > 0.5 and ids.has("cart"):
				_step = 1
				party.call("select", kiri)
				party.call("order_interact", str(ids["cart"]), [], true)
			if _step == 1 and bool(((party.get("things") as Dictionary)[ids["cart"]] as Dictionary).get("carried", false)):
				_step = 2
				party.call("order_move", Vector3(2.0, 0.0, 9.0))
				_t = 10.0
			if _step == 2 and _t > 13.0:
				_step = 3
				party.call("order_move", Vector3(-4.0, 0.0, 2.0))
				_shot_at = _t + 2.4
				cam_dist = 9.0
				cam_yaw = 2.4
		"heavy":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var res: Dictionary = party.call("order_interact", str(ids["ingots"]), [], true)
				hud.call("say", str(res.get("why", "")))
				var r := _ray(cam.unproject_position(((party.get("things") as Dictionary)[ids["ingots"]] as Dictionary)["pos"] as Vector3))
				hud.call("set_hover", str(party.call("interaction_text", str(ids["ingots"]))), Vector2(900, 380))
				focus = ((party.get("things") as Dictionary)[ids["ingots"]] as Dictionary)["pos"] as Vector3
				_shot_at = _t + 0.8
		"spawn":
			# the spawn panel set and three brought in: an ally (sword and shield, wounded), a neutral, a hostile (axe)
			if _step == 0 and _t > 0.5:
				_step = 1
				spawn_ui.call("set_spec", {"people": "izani", "sex": "male", "right": "msh_izani_legion_gladius", "left": "iziz_ornate_shield", "skill": 1.0, "status": ["wounded", "bleeding"], "stance": "ally"})
				spawn(spawn_ui.call("spec"), Vector3(2.6, 0.0, -0.6))
				spawn({"people": "jimjam", "sex": "female", "hold": {}, "skill": 0.75, "status": ["exhausted"], "stance": "neutral"}, Vector3(-3.4, 0.0, -1.2))
				spawn({"people": "fellgangs", "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.6, "status": [], "stance": "hostile"}, Vector3(0.6, 0.0, -6.5))
				spawn_ui.call("_arm", "place")
				cam_dist = 10.5
				cam_yaw = 0.35
				cam_pitch = -0.55
				focus = Vector3(0.0, 0.0, -1.5)
				_shot_at = _t + 2.4
		"wave":
			# a wave of six Dasri caravaneers, packs of trade goods on their backs, kept together as one party; the
			# panel open on what made them
			if _step == 0 and _t > 0.5:
				_step = 1
				spawn_ui.call("set_spec", {"people": "dasri", "sex": "male", "right": "own", "left": "own", "skill": 0.75, "status": [], "stance": "neutral", "count": 6, "packs": "trade", "band": true})
				var lead: Node3D = spawn(spawn_ui.call("spec"), Vector3(1.0, 0.0, -4.0))
				cam_dist = 10.0
				cam_yaw = 0.55
				cam_pitch = -0.42
				focus = Vector3(0.6, 0.0, -6.0)
				if lead != null:
					hud.call("say", "%s leads a wave of %d, packs of trade goods" % [str(lead.get("who")), 6])
				_shot_at = _t + 3.0
		"carry", "pair", "captive":
			# carry: four fell-gang raiders put down by the west wall (three out cold, one dead); a Jimjam ally carries
			# one off, Kira takes another over her shoulder to the prisoner pole. captive: three already held (the pole,
			# the cage, the cell), two of them awake; Kira at the pole questions hers, the panel open
			if _step == 0 and _t > 0.5:
				_step = 1
				spawn_ui.visible = false
				captives.set("allies_take_captives", _demo != "captive")
				var ally: Node3D = spawn({"people": "jimjam", "sex": "male", "skill": 0.8, "status": [], "stance": "ally"}, Vector3(-9.0, 0.0, -1.0))
				if ally != null:
					ally.set("strength", 40.0)
				var foes: Array = []
				for i_f in range(4):
					var fm: Node3D = spawn({"people": "fellgangs", "sex": "male", "skill": 0.3, "status": [], "stance": "hostile"}, Vector3(-11.0 + 1.6 * float(i_f), 0.0, -6.0 + 0.9 * float(i_f % 2)))
					if fm != null:
						foes.append(fm)
				set_meta("demo_foes", foes)
				party.call("select", kira)
			if _step == 1 and _t > 1.2:
				_step = 2
				var foes2: Array = get_meta("demo_foes")
				for i_k in range(foes2.size()):
					knock_out(foes2[i_k] as Node3D, i_k == 3)
				_t = 0.0
			if _step == 2 and _t > 2.4:
				_step = 3
				_t = 0.0
				var foes3: Array = get_meta("demo_foes")
				if _demo == "captive":
					for i_c in range(mini(3, foes3.size())):
						var fc: Node3D = foes3[i_c]
						captives.call("bind", fc, str(ids[["pole", "cage", "cell"][i_c]]))
						if i_c != 1:
							((captives.get("fallen") as Dictionary)[fc] as Dictionary)["wake_at"] = 0.0
					kira.call("place", Vector3(-12.6, 0.0, -7.6), -PI * 0.5)
					kiri.call("place", Vector3(-12.2, 0.0, -9.6), -PI * 0.6)
				else:
					# (carry: Kira strong enough for him alone; pair: the sisters weak enough to need each other)
					kira.set("strength", 25.0 if _demo == "carry" else 8.0)
					kiri.set("strength", 8.0)
					var bid := str(captives.call("body_thing", foes3[0]))
					var res: Dictionary = party.call("order_interact", bid, [kira] if _demo == "carry" else [kira, kiri], true)
					if not bool(res.get("ok", false)):
						hud.call("say", str(res.get("why", "")))
			if _step == 3 and _demo == "captive" and _t > 1.0:
				_step = 4
				_t = 0.0
				party.call("order_interact", str(ids["pole"]), [kira], false)
			if _step == 4 and _demo == "captive" and captive_ui.visible and _t > 0.5:
				_step = 5
				var held: Node3D = (((captives.get("restraints") as Dictionary)[str(ids["pole"])] as Dictionary)["held"] as Array)[0]
				captives.call("question", held, kira, false)
				captives.call("question", held, kira, true)
				cam_dist = 7.5
				cam_yaw = -1.25
				cam_pitch = -0.36
				_shot_at = _t + 1.2
			if _step == 3 and _demo != "captive":
				var h_k: Dictionary = {}
				for h_v: Variant in party.get("hauls") as Array:
					if ((h_v as Dictionary)["members"] as Array).has(kira):
						h_k = h_v
				if not h_k.is_empty() and str(h_k["state"]) == "carried" and _t > 1.0:
					_step = 4
					_t = 0.0
					party.call("order_interact", str(ids["cage"]), [kira], false)
				elif _t > 30.0:
					print("party_yard: Kira never took him up")
					_demo_end(1)
			if _step == 4 and _demo != "captive" and _t > 1.6:
				_step = 5
				cam_dist = 5.0
				cam_yaw = float(kira.get("yaw")) - PI * 0.5 + 0.5
				cam_pitch = -0.22
				_shot_at = _t + 0.6
		"seats":
			# Kira, bread in her pack, sent to eat at the table; Kiri to rest on the diwan by the brazier
			if _step == 0 and _t > 0.5:
				_step = 1
				spawn_ui.visible = false
				(kira.get("inv") as RefCounted).call("add", "bread", 2)
				kira.call("place", Vector3(12.0, 0.0, -8.0), PI)
				kiri.call("place", Vector3(16.5, 0.0, -7.5), PI)
				var r1: Dictionary = party.call("order_interact", str(ids.get("table_seat", "")), [kira], false)
				var r2: Dictionary = party.call("order_interact", str(ids.get("diwan_seat", "")), [kiri], false)
				if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
					print("party_yard: seats refused: %s / %s" % [str(r1.get("why", "")), str(r2.get("why", ""))])
				focus = Vector3(17.0, 0.6, -12.0)
				cam_dist = 8.0
				cam_yaw = -1.05
				cam_pitch = -0.34
				party.call("select", kiri)
			if _step == 1 and bool(party_seats.call("seated", kira)) and bool(party_seats.call("seated", kiri)):
				_step = 2
				_t = 0.0
			if _step == 2 and _t > 3.5:
				_step = 3
				_shot_at = _t + 0.2
			if _step == 1 and _t > 40.0:
				print("party_yard: the sisters never sat down")
				_demo_end(1)
		"loot":
			# a raider falls; one of his own looks on while Kira searches the body and takes his axe
			if _step == 0 and _t > 0.5:
				_step = 1
				spawn({"people": "fellgangs", "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.4, "status": ["badly_wounded", "bleeding"], "stance": "hostile"}, Vector3(0.8, 0.0, -2.2))
				var on: Node3D = spawn({"people": "fellgangs", "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.6, "status": [], "stance": "neutral"}, Vector3(-3.6, 0.0, -6.5))
				cam_dist = 9.5
				cam_yaw = 0.5
				cam_pitch = -0.5
				focus = Vector3(0.0, 0.0, -2.5)
				set_meta("demo_onlooker", on)
			if _step == 1 and (not (law.get("bodies") as Dictionary).is_empty() or _t > 45.0):
				_step = 2
				_t = 0.0
			if _step == 2 and _t > 2.2:
				_step = 3
				var bodies_d: Dictionary = law.get("bodies")
				if bodies_d.is_empty():
					print("party_yard: the raider never fell")
					_demo_end(1)
					return
				var bid := str(bodies_d.values()[0])
				var bt: Dictionary = (party.get("things") as Dictionary)[bid]
				var onl := get_meta("demo_onlooker") as Node3D
				var at_b: Vector3 = bt["pos"]
				onl.set("yaw", atan2(at_b.x - onl.global_position.x, at_b.z - onl.global_position.z))
				kira.call("place", at_b + Vector3(0.9, 0.0, 0.3), -1.9)
				bt["opened_by"] = kira
				party.emit_signal("store_opened", bt, kira)
				var binv: RefCounted = bt["inv"]
				for i_b in range((binv.get("body") as Array).size()):
					var e_b: Variant = (binv.get("body") as Array)[i_b]
					if e_b is Dictionary and str(e_b["id"]) == "msh_dalab_axe":
						var got_b: Dictionary = binv.call("take_at", "body", i_b)
						(kira.get("inv") as RefCounted).call("add", str(got_b["id"]), int(got_b["n"]))
						break
				focus = at_b
				_shot_at = _t + 1.2
		"fight":
			if _step == 0 and _t > 0.5:
				_step = 1
				raid(3, 9.5)
				cam_dist = 9.5
				cam_yaw = 1.15
				cam_pitch = -0.42
			if _step == 1 and int(combat.get("exchanges")) >= 3:
				_step = 2
				_shot_at = _t + 0.45
			if _step == 1 and _t > 40.0:
				print("party_yard: no exchange in 40 s")
				_demo_end(1)
		"blast":
			# an incendiary among the raiders as they come on: the fireball, the near thrown down, the rest burning
			if _step == 0 and _t > 0.5:
				_step = 1
				ids["blast_foes"] = raid(3, 8.0)
				cam_dist = 11.0
				cam_yaw = 1.0
				cam_pitch = -0.32
			if _step == 1 and _t > 1.3:
				_step = 2
				var foes: Array = ids["blast_foes"]
				var mid := Vector3.ZERO
				for r_v: Variant in foes:
					mid += (r_v as Node3D).call("feet") as Vector3
				mid /= maxf(1.0, float(foes.size()))
				combat.call("incendiary", mid + Vector3(0.4, 0.0, 0.3))
				_shot_at = _t + _blast_t
		"hazards":
			# the yard's own hazards as they look (KHazardLook; --overlay adds the debug shapes): a lava pool and a gas cloud off to the side, and a cryo and a frag
			# mine in the raiders' road (exposed, so the overlay shows them); the picture when the first goes off
			if _step == 0 and _t > 0.5:
				_step = 1
				var hz := combat.get("hazards") as KHazardSet
				hz.set_overlay(OS.get_cmdline_user_args().has("--overlay"))
				var k0: Vector3 = kira.call("feet")
				hz.add(KHazard.record("yard-lava", k0 + Vector3(-5.0, 0.0, 4.0), {"kind": "lava", "shape": {"type": "cyl", "r": 1.6, "h": 0.6}}))
				hz.add(KHazard.record("yard-gas", k0 + Vector3(5.0, 0.0, 5.0), {"kind": "gas", "shape": {"type": "sphere", "r": 2.2, "y0": 1.0}}))
				hz.lay_mine("cryo", k0 + Vector3(-0.8, 0.0, 4.2), {"exposed": true})
				hz.lay_mine("frag", k0 + Vector3(1.2, 0.0, 5.0), {"exposed": true})
				hz.detonated.connect(func(_r: Dictionary, _a: Vector3, _l: String, _left: Dictionary):
					if _shot_at < 0.0:
						_shot_at = _t + _blast_t)
				raid(3, 8.0)
				cam_dist = 11.0
				cam_yaw = 1.0
				cam_pitch = -0.36
			if _step == 1 and _t > 40.0:
				print("party_yard: no mine went off in 40 s")
				_demo_end(1)
		"storm":
			# a hot dust storm over the yard (core/hazard's ambient air): the fog by the sight it leaves, the dust blowing,
			# and the fighters short of breath and overheating as they close
			if _step == 0 and _t > 0.5:
				_step = 1
				var hz := combat.get("hazards") as KHazardSet
				hz.provide("dust", func(_p: Vector3, _tt: float) -> float: return 600.0)
				hz.provide("temperature", func(_p: Vector3, _tt: float) -> float: return 56.0)
				var air := KHazardAir.new()
				air.name = "Air"
				add_child(air)
				ids["air"] = air
				raid(3, 9.0)
				cam_dist = 9.5
				cam_yaw = 1.0
				cam_pitch = -0.3
				_shot_at = _t + 6.0
			if ids.has("air"):
				var we: WorldEnvironment = null
				for c_v: Variant in get_children():
					if c_v is WorldEnvironment:
						we = c_v
				if we != null:
					(ids["air"] as KHazardAir).step(combat.get("hazards") as KHazardSet, cam, we.environment)
		"ruin":
			# an Ancient ruin beside the yard: the sisters on its first floor (Kiri on a weak piece), raiders coming up the
			# ramp after them, and at 7 s two incendiaries inside bring it down. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var r := KRuin.new()
				r.name = "Ruin"
				add_child(r)
				r.build({"id": "yard-ruin", "at": k0 + Vector3(0.0, 0.0, 9.0), "w": 12.0, "d": 9.0, "storeys": 2, "seed": 3, "weak": 0.3, "hp": 100.0},
					combat.get("hazards"))
				combat.call("add_ruin", r)
				ids["ruin"] = r
				var spots: Array = []
				for pc: Dictionary in r.pieces:
					if int(pc["storey"]) == 1:
						spots.append([bool(pc["weak"]), r.position + Vector3((float(pc["x0"]) + float(pc["x1"])) * 0.5, float(pc["y"]), (float(pc["z0"]) + float(pc["z1"])) * 0.5)])
				spots.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
				raid(3, 4.0)
				for pair: Array in [[kira, spots[0][1]], [kiri, spots[spots.size() - 1][1]]]:
					(pair[0] as Node3D).position = pair[1]
					var fd: Dictionary = combat.call("fighter", pair[0])
					if not fd.is_empty():
						fd["y"] = (pair[1] as Vector3).y
				cam_dist = 17.0
				cam_yaw = 0.7
				cam_pitch = -0.28
				_shot_at = _t + _blast_t
			if _step == 1 and _t > 7.0 and ids.has("ruin"):
				_step = 2
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(2.0, 0.0, 0.0))
			if _step == 2 and _t > 7.4:
				_step = 3
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(-2.0, 0.0, 0.0))
		"houses":
			# three kit houses between the gate and the sisters (houses(): krator/destruct), raiders coming in round them; at
			# 3 s an incendiary at the timber shelter's north wall, at 4 s a frag at the mud house's. --blast-t: the
			# picture's second (the shelter's thatch catches in a few seconds, its timber burns through at about a minute)
			if _step == 0 and _t > 0.5:
				_step = 1
				houses()
				raid(3, YARD - 2.0)
				cam_dist = 21.0
				cam_yaw = PI - 0.3
				cam_pitch = -0.36
				_shot_at = _t + _blast_t
			if _step == 1 and _t > 3.0 and ids.has("house_shelter"):
				_step = 2
				var sh := ids["house_shelter"] as KDestructible
				combat.call("incendiary", sh.global_position + Vector3(0.0, 0.0, -sh.d * 0.5 - 1.2))
			if _step == 2 and _t > 4.0 and ids.has("house_mud"):
				_step = 3
				var sn := ids["house_mud"] as KDestructible
				combat.call("explode_load", "frag", sn.global_position + Vector3(0.0, 0.5, -sn.d * 0.5 - 1.0))
		"launcher", "launcher-heavy", "launcher-3p":
			# the rocket launcher in hand (KDestructLauncherArm): the yard's kit houses, the launcher taken from her kit
			# and equipped as the equipment screen would, her own eyes on the stone house from 16 m, and at 2 s a round
			# under the crosshair (launcher-heavy: the heavy warhead, which brings the house down). Then play on by hand;
			# with --shot, the picture --blast-t after the round leaves the tube
			if _step == 0 and _t > 0.5:
				_step = 1
				houses()
				var lead_l: Node3D = party.call("leader")
				var st_l := ids.get("house_stone") as KDestructible
				var inv_l: RefCounted = lead_l.get("inv")
				var body_l: Array = inv_l.get("body")
				for i_l in body_l.size():
					if body_l[i_l] != null and str((body_l[i_l] as Dictionary)["id"]) == KDestructLauncherArm.ITEM:
						print("party_yard: launcher: equip %s" % str(inv_l.call("equip_from", "body", i_l)))
						break
				lead_l.call("redress")
				if _demo == "launcher-heavy":
					launcher.kind = "heavy"
				if _demo == "launcher-3p":
					# (the launcher on her shoulder in third person: the camera close on her right, the shot 1.5 s on)
					lead_l.position = Vector3(0.0, 0.0, 2.0)
					lead_l.set("yaw", PI)
					for o_v: Variant in party.get("members"):
						if o_v != lead_l:
							(o_v as Node3D).position = Vector3(-4.0, 0.0, 2.0 + 2.0 * float((party.get("members") as Array).find(o_v)))
					cam_dist = 2.6
					cam_yaw = 1.99                     # (her right side, a little ahead; --cam-yaw=<rad> for another: she faces -Z)
					cam_pitch = -0.18
					var fy := 1.35
					# (--cam-dist=<m>, --cam-pitch=<rad>, --focus-y=<m>: a close view of her hands)
					for raw_y: String in OS.get_cmdline_user_args():
						if raw_y.begins_with("--cam-yaw="):
							cam_yaw = float(raw_y.trim_prefix("--cam-yaw="))
						elif raw_y.begins_with("--cam-dist="):
							cam_dist = float(raw_y.trim_prefix("--cam-dist="))
						elif raw_y.begins_with("--cam-pitch="):
							cam_pitch = float(raw_y.trim_prefix("--cam-pitch="))
						elif raw_y.begins_with("--focus-y="):
							fy = float(raw_y.trim_prefix("--focus-y="))
					_focus_fixed = Vector3(0.0, fy, 2.0)
					_step = 9
					_shot_at = _t + 1.5
				elif st_l != null:
					lead_l.position = st_l.global_position + Vector3(-4.0, 0.0, -st_l.d * 0.5 - 16.0)
					_first_person(true)
					var eye_l: Vector3 = party.call("eye")
					var at_l := st_l.global_position + Vector3(0.0, 1.6, 0.0)
					fp_yaw = atan2(at_l.x - eye_l.x, at_l.z - eye_l.z)
					fp_pitch = atan2(at_l.y - eye_l.y, Vector2(at_l.x - eye_l.x, at_l.z - eye_l.z).length())
			if _step == 1 and _t > 2.0:
				_step = 2
				var lead_f: Node3D = party.call("leader")
				var r_f := _ray(get_viewport().get_visible_rect().size * 0.5)
				var res_f := launcher.fire(lead_f.get("inv"), r_f[0], r_f[1])
				print("party_yard: launcher: %s" % str(res_f))
				_shot_at = _t + _blast_t
			if _step == 2 and rockets.flying.is_empty() and not rockets.strikes.is_empty():
				_step = 3
				var s_f: Dictionary = rockets.strikes.back()
				var st_f := ids.get("house_stone") as KDestructible
				print("party_yard: launcher: %s round struck %s at %s, broke %d; the stone house %s, %d standing" % [str(s_f["kind"]), str(s_f["building"]),
					str(s_f["at"]), (s_f["broke"] as Array).size(), "down" if st_f.down else "standing", st_f.standing_count()])
		"heap":
			# the stone house brought down into a heap toward the gate (houses(): krator/destruct); Kira north of it and a
			# raider sent at her from the gate straight across it: he goes round the heap (its pieces taller than a step are
			# the fight's nav blocks; lower ones he would walk over). His trail is drawn yellow, the blocks' outlines red
			if _step == 0 and _t > 0.5:
				_step = 1
				houses()
				var st := ids.get("house_stone") as KDestructible
				if st != null:
					st.collapse(st.global_position + Vector3(0.0, 0.0, -st.d))
				cam_dist = 25.0
				cam_yaw = PI - 0.55
				cam_pitch = -0.95
			if _step == 1 and _t > 5.0 and ids.has("house_stone"):
				_step = 2
				var st2 := ids["house_stone"] as KDestructible
				_focus_fixed = st2.global_position + Vector3(0.0, 0.0, 3.0)
				kira.position = Vector3(st2.global_position.x, 0.0, st2.global_position.z - st2.d * 0.5 - 6.0)
				kiri.position = kira.position + Vector3(-1.6, 0.0, -0.6)
				var preset := PlayerAvatar.roll_random_preset(4977, "fellgangs", "male", "raider_heap")
				var foe: Node3D = combat.call("add_foe", preset, Vector3(st2.global_position.x, 0.0, YARD - 1.0), PI, 0.6, "heap")
				if foe != null:
					combat.call("order_attack", [foe], kira)
					_heap = {"foe": foe, "trail": PackedVector3Array(), "z_end": st2.global_position.z - st2.d * 0.5 - 1.5, "t0": _t}
					var mi := MeshInstance3D.new()
					mi.name = "HeapTrail"
					mi.mesh = ImmediateMesh.new()
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					add_child(mi)
					_heap["draw"] = mi
			if _step == 2 and _heap.has("foe"):
				var fp: Vector3 = (_heap["foe"] as Node3D).call("feet")
				var tr: PackedVector3Array = _heap["trail"]
				if tr.is_empty() or tr[tr.size() - 1].distance_to(fp) > 0.25:
					tr.append(fp)
				_heap["trail"] = tr
				_draw_heap()
				if fp.z < float(_heap["z_end"]) or _t - float(_heap["t0"]) > 14.0:
					_step = 3
					var blocks := 0
					for b_v: Variant in houses_dw.buildings:
						blocks += ((b_v as KDestructible).nav_blocks()).size()
					print("party_yard: heap: the raider went %d m round %d blocks in %.1f s" % [int(_trail_len(tr)), blocks, _t - float(_heap["t0"])])
					_shot_at = _t + 0.1
		"valley":
			# one of the Ancient's Valley's open towers as the page made it (godot/data/valley/climbs.json: the reed skeleton,
			# weak floors on its second and third storeys), set down south of the yard: the sisters on its second storey (Kiri
			# on a weak piece), raiders up the stair after them, and at 9 s two incendiaries in its lobby. --blast-t: the
			# picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/valley/climbs.json"))
				var rec: Dictionary = (g["climbs"] as Array).filter(func(c): return String(c["family"]) == "reed" and int(c["climb"].get("weak", 0)) > 0)[0]
				var k0: Vector3 = kira.call("feet")
				var T: Dictionary = rec["tower"]
				var r := KRuin.new()
				r.name = "Tower"
				add_child(r)
				r.from_climb(rec, combat.get("hazards"), {"offset": Vector3(k0.x - float(T["x"]), 0.0, k0.z + 24.0 - float(T["z"])), "hp": 100.0})
				combat.call("add_ruin", r)
				ids["ruin"] = r
				var spots: Array = []
				for pc: Dictionary in r.pieces:
					if int(pc["storey"]) == 2 and not bool(pc.get("landing", false)):
						spots.append([bool(pc["weak"]), r.to_global(pc["c"] as Vector3)])
				spots.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
				raid(3, 4.0)
				for pair: Array in [[kira, spots[0][1]], [kiri, spots[spots.size() - 1][1]]]:
					(pair[0] as Node3D).position = pair[1]
					var fd: Dictionary = combat.call("fighter", pair[0])
					if not fd.is_empty():
						fd["y"] = (pair[1] as Vector3).y
				cam_dist = 46.0
				cam_yaw = 0.55
				cam_pitch = -0.22
				_shot_at = _t + _blast_t
			if _step == 1 and _t > 9.0 and ids.has("ruin"):
				_step = 2
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(3.0, 0.0, 0.0))
			if _step == 2 and _t > 9.4:
				_step = 3
				combat.call("incendiary", (ids["ruin"] as Node3D).global_position + Vector3(-3.0, 0.0, 0.0))
		"cracks":
			# a one-storey ruin seen from above: its weak slabs sag, darker, cracked (one to six cracks each)
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var r := KRuin.new()
				r.name = "Ruin"
				add_child(r)
				r.build({"id": "crack-ruin", "at": k0 + Vector3(0.0, 0.0, 0.0), "w": 14.0, "d": 10.0, "storeys": 1, "seed": 9, "weak": 0.55, "hp": 100.0, "nx": 4, "nz": 3},
					combat.get("hazards"))
				cam_dist = 13.0
				cam_yaw = 0.3
				cam_pitch = -1.05
				_shot_at = _t + 0.6
		"artifacts":
			# the Ancients' artifacts against a Stalker: Kira with a laser lance and a shield, Kiri a heat ray, a freeze ray and
			# gravity grenades; the Stalker comes on through it. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				var k0: Vector3 = kira.call("feet")
				var stn := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
				var body := KMechBody.new().take(stn, "Stalker", party.get("ground_y"))
				party.add_child(body)
				body.position = k0 + Vector3(2.0, 0.0, 10.0)
				combat.call("enlist_mech", body, "foe")
				for m: Node3D in [kira, kiri]:
					combat.call("enlist", m, "party")
				combat.call("arm", kira, "laser")
				combat.call("arm", kira, "shield")
				combat.call("arm", kiri, "heat_ray")
				combat.call("arm", kiri, "freeze_ray")
				combat.call("arm", kiri, "grenade", "gravity")
				cam_dist = 11.0
				cam_yaw = 0.9
				cam_pitch = -0.3
				_shot_at = _t + _blast_t
		"abilities":
			# the Bus Wizard selected, raiders come, his bar's arc caster pressed: the bar, scrolled to its arms
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				raid(3, 11.0, 0.6)
				cam_dist = 12.0
				cam_yaw = 0.7
				cam_pitch = -0.36
			if _step == 1 and _t > 2.2:
				_step = 2
				var bar: Node = hud.get("abilities")
				for ab_v: Variant in KCombatAbilities.of(combat, party.call("leader")):
					if String((ab_v as Dictionary)["id"]) in ["arm:arc_caster", "guard:block"]:
						bar.call("use", ab_v, false)
				(bar.get("_scroll") as ScrollContainer).scroll_vertical = int(OS.get_environment("KRATOR_BAR_SCROLL")) if OS.get_environment("KRATOR_BAR_SCROLL") != "" else 700
				_shot_at = _t + _blast_t
		"wizard":
			# the Bus Wizard selected, close
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				cam_dist = 3.6
				cam_yaw = PI
				cam_pitch = -0.12
				_shot_at = _t + 1.5
		"ko":
			# a fight; Kira bleeding out on the ground, selected: the status window's Dying count, Stamina and Pain; the
			# bar's Revive (Kiri's) next to her
			if _step == 0 and _t > 0.5:
				_step = 1
				raid(2, 12.0, 0.6)
				cam_dist = 8.0
				cam_yaw = 0.6
				cam_pitch = -0.4
			if _step == 1 and _t > 2.5:
				_step = 2
				var kf: Dictionary = combat.call("ready_member", kira)
				var kst := kf["stats"] as KCombatStats
				kst.blood_pool = 0.22 * kst.max_blood_pool
				kst.pain = 70.0
				kst.limbs["chest"]["bleed_rate"] = 0.8
				var jf: Dictionary = combat.call("ready_member", kiri)
				(jf["stats"] as KCombatStats).stamina = 0.18 * (jf["stats"] as KCombatStats).max_stamina
				party.call("select", kira)
				_shot_at = _t + maxf(_blast_t, 1.5)
		"morale":
			# a raid of three; two struck down, the band breaks and runs; Kira, shaken, selected: the Morale bar and row,
			# the Shaken pill, the bar's Rally
			if _step == 0 and _t > 0.5:
				_step = 1
				_demo_band = raid(3, 9.0, 0.5)
				cam_dist = 9.0
				cam_yaw = 0.5
				cam_pitch = -0.42
			if _step == 1 and _t > 1.3:
				_step = 2
				var kf: Dictionary = combat.call("ready_member", kira)
				for i in 2:
					var bf: Dictionary = combat.call("fighter", _demo_band[i])
					if not bf.is_empty():
						combat.call("_down", bf, kf, "chest")
				var kst := kf["stats"] as KCombatStats
				kst.morale = 28.0                      # (after the falls she felt: shaken still)
				KCombatMorale.sync(kst)
				party.call("select", kira)
				_shot_at = _t + 1.2
		"needs":
			# eighteen hours on the road in cold air (2 °C): hungry, thirsty, weary and cold; Kira eats and drinks from
			# what she carries, then is selected: the status window's Needs row and pills, the bar's Eat and Drink
			if _step == 0 and _t > 0.5:
				_step = 1
				for m_v: Variant in ms:
					combat.call("ready_member", m_v)
				combat.set("ambient_c", 2.0)
				combat.call("pass_hours", 18.0)
				combat.call("use_tool", kira, "eat")
				party.call("select", kira)
				cam_dist = 7.0
				cam_yaw = 0.5
				cam_pitch = -0.3
				var bar3: Node = hud.get("abilities")
				(bar3.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				_shot_at = _t + 1.2
		"stealth":
			# by dusk, Kira sneaking up behind a raider who stands with his back to her; selected: the status window's Sneaking
			# and Stealth row, athletics in Body; the bar scrolled to its uses (Sneak among them)
			if _step == 0 and _t > 0.5:
				_step = 1
				var rr: Array = raid(1, 9.0, 0.6)
				if not rr.is_empty():
					var rd: Node3D = rr[0]
					var rfd: Dictionary = combat.call("fighter", rd)
					(rfd["ai"] as KCombatAI).no_orders()
					(rfd["ai"] as KCombatAI).target = null
					rd.set("yaw", 0.0)
					rd.rotation = Vector3.ZERO
					combat.call("use_tool", kira, "sneak")
					kira.call("go_to", [(rd.call("feet") as Vector3) - Vector3(0.0, 0.0, 1.4)])
				cam_dist = 7.5
				cam_yaw = 2.4
				cam_pitch = -0.32
				party.call("select", kira)
			if _step == 1 and _t > 6.0:
				_step = 2
				var bar3: Node = hud.get("abilities")
				(bar3.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				_shot_at = _t + 0.8
		"wounds":
			# Kira after a fight: a cut arm, a stab, a burn, a broken leg; a day untended (the fever, a wound infected), one
			# dressed; selected, so the status window lists her wounds, the fractured leg and a scar from an old one
			if _step == 0 and _t > 0.5:
				_step = 1
				cam_dist = 7.0
				cam_yaw = 0.6
				cam_pitch = -0.35
				var wf: Dictionary = combat.call("ready_member", kira)
				var wst := wf["stats"] as KCombatStats
				for z: String in KCombatStats.LIMBS:
					for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
						wst.limbs[z][key] = 0.0
				wst.apply_limb_damage("left_arm", 16.0, "cut", true)
				wst.apply_limb_damage("chest", 14.0, "pierce", true)
				wst.apply_limb_damage("right_leg", 12.0, "fire", true)
				wst.limbs["left_leg"]["hp"] = 5.0
				wst.apply_limb_damage("left_leg", 30.0, "blunt", true)
				wst.scars.append({"limb": "head", "kind": "cut"})
				combat.call("pass_hours", 14.0)
				KCombatWounds.treat(wst, 1)
				wst.pain = minf(wst.pain, 50.0)
				party.call("select", kira)
				_shot_at = _t + 1.5
		"uses":
			# the Bus Wizard before any fight: his bar shown all the same, scrolled to its uses (tend, splint, repair,
			# throws, gene shots, cyber mods), and the status window's Crafts and Can rows once a tend joins it to the yard
			if _step == 0 and _t > 0.5 and ms.size() >= 3:
				_step = 1
				party.call("select_index", 2)
				cam_dist = 7.0
				cam_yaw = 0.5
				cam_pitch = -0.3
			if _step == 1 and _t > 1.6:
				_step = 2
				var bar2: Node = hud.get("abilities")
				(bar2.get("_scroll") as ScrollContainer).scroll_vertical = 100000
				if OS.get_environment("KRATOR_USES_ENLIST") != "":
					combat.call("ready_member", party.call("leader"))
				_shot_at = _t + maxf(_blast_t, 0.8)
		"reach":
			# the arc caster, the grappling claw and the mine launcher on a raid: Kira's lightning jumps foe to foe, Kiri
			# reels one in and lobs mines where the rest are running. --blast-t: the picture's second
			if _step == 0 and _t > 0.5:
				_step = 1
				for m: Node3D in [kira, kiri]:
					combat.call("enlist", m, "party")
				raid(4, 13.0, 0.6)
				combat.call("arm", kira, "arc_caster")
				combat.call("arm", kiri, "grapple")
				combat.call("arm", kiri, "mine_launcher", "incendiary")
				cam_dist = 12.0
				cam_yaw = 0.7
				cam_pitch = -0.32
				# (the picture is taken as the first bolt after --blast-t crackles, a few frames in)
				var after := _t + _blast_t
				_shot_at = after + 6.0
				combat.connect("fired", func(_s: Node3D, _tg: Node3D, id: String, _h: bool, _d: float):
					if id == "arc_caster" and _t >= after and _shot_at > _t + 0.1:
						(combat.get("fx") as KCombatFx).hold_flashes = true
						_shot_at = _t + 0.15)
		"aim":
			# from her own eyes, a raider come up to her: the look on his head, then a blow at it
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var came: Array = raid(1, 5.2, 0.5)
				if came.is_empty():
					_demo_end(1)
					return
				ids["aim_foe"] = came[0]
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if _step >= 1 and ids.has("aim_foe"):
				var foe := ids["aim_foe"] as Node3D
				var eye: Vector3 = party.call("eye")
				var at: Vector3 = (foe.call("feet") as Vector3) + Vector3(0.0, 1.52, 0.0)
				fp_yaw = atan2(at.x - eye.x, at.z - eye.z)
				fp_pitch = atan2(at.y - eye.y, Vector2(at.x - eye.x, at.z - eye.z).length())
				var gap := ((foe.call("feet") as Vector3) - (kira.call("feet") as Vector3)).length()
				if _step == 1 and _t > 1.2 and gap < 1.75:
					var rc2 := _ray(get_viewport().get_visible_rect().size * 0.5)
					var hit: Dictionary = combat.call("aim", rc2[0], rc2[1])
					if not hit.is_empty() and bool((combat.call("strike", kira, hit["foe"], str(hit["zone"]), false) as Dictionary).get("ok", false)):
						hud.call("say", "A blow at his %s" % str(hit["zone"]).replace("_", " "))
						_step = 2
						_shot_at = _t + 0.34
				if _step == 1 and _t > 30.0:
					print("party_yard: the raider never came within reach")
					_demo_end(1)
		"first":
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				fp_yaw = PI
				fp_pitch = -0.25
				_shot_at = _t + 0.8
		"body":
			# from her own eyes, looking down at herself: her arms, what she holds, her feet
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				fp_yaw = PI
				fp_pitch = -0.85
				_shot_at = _t + 1.0
		"guard":
			# from her own eyes with a raider before her: her guard up, his head under the crosshair
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				var came2: Array = raid(1, 5.2, 0.5)
				if came2.is_empty():
					_demo_end(1)
					return
				ids["aim_foe"] = came2[0]
				_first_person(true)
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			if _step >= 1 and ids.has("aim_foe"):
				var foe2 := ids["aim_foe"] as Node3D
				var eye2: Vector3 = party.call("eye")
				var at2: Vector3 = (foe2.call("feet") as Vector3) + Vector3(0.0, 1.25, 0.0)
				fp_yaw = atan2(at2.x - eye2.x, at2.z - eye2.z)
				fp_pitch = atan2(at2.y - eye2.y, Vector2(at2.x - eye2.x, at2.z - eye2.z).length())
				if _step == 1 and _t > 1.2 and Vector2(at2.x - eye2.x, at2.z - eye2.z).length() < 2.2:
					_step = 2
					_shot_at = _t + 0.5
				if _step == 1 and _t > 30.0:
					_demo_end(1)
		"train":
			# the training ground worked: Kira at the wooden man, Kiri dodging the swinging bags, the wizard on the
			# running lane, each sent as the player sends them (a click on the station)
			if _step == 0 and _t > 0.5:
				_step = 1
				var wiz: Node3D = ms[2] if ms.size() > 2 else null
				# (the sisters are past what a dummy teaches: put back to novices for the picture)
				for who: Node3D in ms:
					for k: String in ["martial_arts", "dodge", "athletics"]:
						(KProgress.of(who).get("skills") as Dictionary)[k] = 15.0
				party.call("order_interact", str(ids["train_wooden_man"]), [kira])
				party.call("order_interact", str(ids["train_swing_bags"]), [kiri])
				if wiz != null:
					party.call("order_interact", str(ids["train_running_lane"]), [wiz])
				party.call("select", kira)
			if _step == 1 and _t > 14.0:
				_step = 2
				focus = Vector3(-11.0, 1.0, -15.0)
				cam_yaw = 0.35
				cam_pitch = -0.5
				cam_dist = 15.0
				_shot_at = _t + 4.0
				print("party_yard train: ", (kira.get_meta("progress") as RefCounted).call("skill", "martial_arts") if kira.has_meta("progress") else -1.0, " ", kira.get("activity"), " / ", kiri.get("activity"))
		_:
			if _step == 0 and _t > 0.5:
				_step = 1
				party.call("select", kira)
				party.call("select", kiri, true)
				party.call("order_move", Vector3(-3.0, 0.0, 4.0))
				_shot_at = _t + 1.6
	if _shot_at > 0.0 and _t >= _shot_at:
		if _shot != "":
			get_viewport().get_texture().get_image().save_png(_shot)
		_demo_end(0)
