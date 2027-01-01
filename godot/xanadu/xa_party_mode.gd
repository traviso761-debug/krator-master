extends Node3D
## PARTY MODE IN THE OPEN XANADU (the owner, 2026-12-29: "we can add the party mode toggle to greater xanadu as well"): F9, or
## the switch over the menus' Worlds page (krator/game_mode.gd). The party (krator/party/kparty.gd) walks the drawn ground in the
## scene's local frame, the scene's own camera goes round it (so the ground, the towns and the sky follow it as they follow the
## fly camera), and the world's clock runs. It comes up where the eye is the first time, waits where it stands while dev mode has
## the world, and is gone back to after.
##
## Right click: go there. M: the region map, a click on it the way there (map_go: round the lakes, along the roads where they
## serve, planned on a coarse grid). In a town the walls stop it (xa_party_solids.gd) and it goes round them (_route_local).
## F a door, I the packs, E the clothes, K what they know, Tab the next of them, Shift+M in and out of the saddle.
##
## A GAME begun or loaded here (krator/kgame.gd; the origins of data/origins/origins.json whose place is this world) opens in
## party mode with the player alone, KGameSession on this node as its host (`third_person`: she is seen, not looked out of).
## An origin's spots here are {"town": "erehwon", "at": [x, y, z], "face": [x, y, z]} in the city plan's metres (y the floor
## stood on), or {"monastery": [x, y, z], ...} in Longsong's page frame. A save keeps the scene's metres, not the floating frame's.

const KParty := preload("res://krator/party/kparty.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const KWorkers := preload("res://krator/kworkers.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KPartyLaw := preload("res://krator/party/kparty_law.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const KCrime := preload("res://krator/crime.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KOrigins := preload("res://krator/korigins.gd")
const KGameSession := preload("res://krator/kgame_session.gd")
const Solids := preload("res://xanadu/xa_party_solids.gd")
const COMPANIONS := ["pc_samyu"]
const GUARD_SEED := 61017
const LEG_NEAR := 3.0              # a leg of a march ends this near its point
const DEEP := 1.1                  # metres of a lake's water a party does not wade
const SEAT_S := 30.0               # a floor she was stood on is waited for this long (its town streams in), then the land
const FAR_BACK := 1500.0           # the eye farther than this from the party: the world is brought back to it
const TACK := {"yak": "Slot_Tack_XanaduSilkTea", "horse": "Slot_Tack_XanaduRiding"}

## what KGameSession reads of its host
var third_person := true
var walk_mode := true
var party: Node3D = null
var party_hud: CanvasLayer = null
var monastery: RefCounted = null    # Longsong's page frame in the local one (Page), where the world has it
var yaw := 0.0
var talk: Variant = null
var sky: Node = null
var cam: Camera3D = null

var scene: Node3D = null
var region: RefCounted = null
var gm: KGameMode = null
var solids: KTownSolids = null
var combat: Node = null
var law: Node = null
var captives: Node = null
var session: CanvasLayer = null
var game: Dictionary = {}
var mounts: Array = []              # KMount
var march: Array = []               # Vector2 (scene metres): the way still to go
var march_name := ""
var line_lbl: Label = null
var discovered_camps := {}          # camp_id -> true (persisted in game["discovered_camps"])
const CAMP_DISCOVER_HQ_M := 220.0
const CAMP_DISCOVER_SUB_M := 160.0

var _spawner: Node = null
var _mount_n := 0
var _cam_yaw := 0.6
var _cam_pitch := -0.38
var _cam_dist := 9.0
var _focus := Vector3.ZERO
var _orbiting := false
var _dev_rate := 0.0
var _stuck := {}                    # member -> [where, for how long, how many times]
var _lbl_t := 0.0
var _grid: AStarGrid2D = null       # the last way planned in a town, kept a moment (each of the party asks for the same one)
var _grid_box := Rect2()
var _grid_cell := 1.0
var _grid_t := -INF
var _dojo_tried := false
var _ears: Node3D = null            # where the talk window takes the player to stand: by the leader, not at the camera


## Longsong's page frame, for the session's people and its dojo: to_world and to_page in the scene's local frame
class Page extends RefCounted:
	var mode: Node3D = null
	var mount: RefCounted = null

	func _xf() -> Transform3D:
		var o: Vector2 = (mode.get("region") as RefCounted).get("origin")
		var x: Transform3D = mount.get("xf")
		return Transform3D(x.basis, x.origin - Vector3(o.x, 0.0, o.y))

	func to_world(p: Vector3) -> Vector3:
		return _xf() * p

	func to_page(p: Vector3) -> Vector3:
		return _xf().affine_inverse() * p


func setup(p_scene: Node3D) -> void:
	name = "PartyMode"
	scene = p_scene
	region = scene.get("region")
	cam = scene.get("cam")
	sky = scene.get("sky")
	var s := Solids.new()
	s.setup(scene)
	solids = s
	if scene.get("longsong_mount") != null:
		var pg := Page.new()
		pg.mode = self
		pg.mount = scene.get("longsong_mount")
		monastery = pg
	party_hud = PartyHud.new()
	party_hud.name = "PartyHud"
	add_child(party_hud)
	var h := party_hud.get("hint") as Label
	if h != null:
		h.text = "Right click: go there  ·  Left click: select or inspect  ·  Middle drag or Q, R: look round  ·  Wheel: near, far  ·  M: the map\n" \
			+ "I packs  ·  E clothes  ·  K skills  ·  F door  ·  X cutaway  ·  Shift+M ride  ·  Tab next  ·  Space pause, - and = speed  ·  F9 dev mode"
	line_lbl = Label.new()
	line_lbl.name = "WorldLine"
	line_lbl.position = Vector2(14.0, 50.0)
	line_lbl.add_theme_font_size_override("font_size", 15)
	line_lbl.add_theme_color_override("font_color", Color(0.97, 0.94, 0.86))
	line_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	line_lbl.add_theme_constant_override("outline_size", 5)
	line_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	party_hud.add_child(line_lbl)
	region.connect("rebased", shift)


## the toggle on the scene: what dev mode draws, and the clock. `start`: "dev", or "game" for a game's place
func attach_mode(dev_nodes: Array, start: String) -> void:
	gm = KGameMode.attach(scene, {"dev": dev_nodes, "game": [party_hud], "start": start, "clock": {}, "on_change": _on_mode})
	if gm.clock != null:
		gm.clock.cap_fn = func() -> float: return gm.clock.fight_cap if fighting() else INF
	if gm.is_game() and party == null:
		_on_mode(true)


func active() -> bool:
	return gm != null and gm.is_game() and party != null


func fighting() -> bool:
	return combat != null and bool(combat.get("fighting"))


func _on_mode(on: bool) -> void:
	if session != null:
		session.set_process_unhandled_input(on)      # (its E and K are the party's keys)
	var host_ui: Variant = (scene.get("host") as Node).get("ui") if scene != null and scene.get("host") is Node else null
	if on:
		_dev_rate = float(scene.get("clock_rate"))
		scene.set("_drag_btn", 0)
		if party == null:
			_make_party("")
		_come_back()
		scene.set("walk_mode", true)         # (the walker's place is the party's: the colliders and the rocks come up round it)
		_focus = _want_focus()
		_view(1.0)
		if host_ui is Control or host_ui is CanvasLayer:
			var mmp: Control = (host_ui as Node).get("minimap_panel") as Control
			if mmp != null and party_hud != null and mmp.get_parent() != party_hud:
				mmp.reparent(party_hud, false)
				mmp.visible = bool((host_ui as Node).get("minimap_open"))
				(host_ui as Node).call_deferred("_place_minimap")
	else:
		scene.set("clock_rate", _dev_rate)
		scene.set("walk_mode", false)
		_orbiting = false
		if host_ui is Node:
			if (host_ui as Node).get("btn_walk") is BaseButton:
				((host_ui as Node).get("btn_walk") as BaseButton).set_pressed_no_signal(false)
			var mmp2: Control = (host_ui as Node).get("minimap_panel") as Control
			if mmp2 != null and mmp2.get_parent() != (host_ui as Node):
				mmp2.reparent(host_ui as Node, false)
				mmp2.visible = bool((host_ui as Node).get("chrome_visible")) and bool((host_ui as Node).get("minimap_open"))
				(host_ui as Node).call_deferred("_place_minimap")
	_refresh_maps_visibility()


func is_camp_discovered(camp_id: String) -> bool:
	return bool(discovered_camps.get(camp_id, false))


func discover_camp(camp_id: String, camp_name: String = "", quiet: bool = false) -> bool:
	if camp_id == "" or bool(discovered_camps.get(camp_id, false)):
		return false
	discovered_camps[camp_id] = true
	if game is Dictionary:
		game["discovered_camps"] = discovered_camps.keys()
	if not quiet and camp_name != "":
		say("Discovered %s" % camp_name)
	_refresh_maps_visibility()
	return true


func _refresh_maps_visibility() -> void:
	if scene == null:
		return
	var mp: Variant = scene.get("map_pins")
	if mp is Node and (mp as Node).get("mm") != null:
		(mp as Node).set("_labels_at", (mp as Node).call("eye_scene_xz") if (mp as Node).has_method("eye_scene_xz") else Vector2((mp as Node).call("eye_scene").x, (mp as Node).call("eye_scene").z))
		(mp as Node).call("_relabel")
		((mp as Node).get("mm") as Control).queue_redraw()
	var rm: Variant = scene.get("region_map")
	if rm == null:
		rm = scene.find_child("RegionMap*", true, false)
	if rm is Node and bool((rm as Node).get("is_open")):
		var src: Variant = (rm as Node).get("src")
		if src is RefCounted:
			(rm as Node).set("_places", (src as RefCounted).call("places"))
			(rm as Node).set("_plans", (src as RefCounted).call("plans"))
			var cv: Variant = (rm as Node).get("_canvas")
			if cv == null:
				cv = (rm as Node).get("canvas")
			if cv is Control:
				(cv as Control).queue_redraw()


func _check_bandit_discovery() -> void:
	if not active() or scene == null or not scene.has_method("all_bandit_camps"):
		return
	var lpos := leader_scene()
	if not lpos.is_finite():
		return
	for bc_v: Variant in (scene.call("all_bandit_camps") as Array):
		var bc: Dictionary = bc_v
		var cid := str(bc.get("id", ""))
		if cid == "" or is_camp_discovered(cid):
			continue
		var cp: Vector2 = bc.get("p", Vector2.INF)
		var rad := CAMP_DISCOVER_HQ_M if bool(bc.get("is_hq", false)) else CAMP_DISCOVER_SUB_M
		if cp.is_finite() and lpos.distance_to(cp) <= rad:
			discover_camp(cid, str(bc.get("full_name", bc.get("name", cid))))


## the world brought back to the party where dev mode took the eye far from it
func _come_back() -> void:
	var lead: Node3D = party.call("leader")
	if lead == null or lead.position.distance_to(cam.global_position) < FAR_BACK:
		return
	var s := to_scene(lead.position)
	scene.call("jump_to", s.x, s.z, 3.0, false)


# ------------------------------------------------------------------------------------------------------------- the frame
func to_scene(p: Vector3) -> Vector3:
	return region.call("local_to_scene", p)


func to_local2(s: Vector2) -> Vector3:
	var o: Vector2 = region.get("origin")
	return Vector3(s.x - o.x, height_at(s.x - o.x, s.y - o.y), s.y - o.y)


func height_at(x: float, z: float) -> float:
	return float(scene.call("height_at", x, z))


## the ground for the party's own things and its clicks: the land, or a floor a little over or under the leader
func ground_near(x: float, z: float) -> float:
	var h := height_at(x, z)
	var lead: Node3D = party.call("leader") if party != null else null
	if lead != null and Vector2(lead.position.x - x, lead.position.z - z).length() < 60.0:
		var f := solids.call("floor_at", x, lead.position.y, z, 2.4, 3.0) as float
		if not is_nan(f) and (f > h or h > lead.position.y + 2.4):
			return f
	return h


## where a member stands at (x, z): the land, or the floor, stair or bridge under its feet
func foot_y(x: float, z: float, m: Node3D) -> float:
	var h := height_at(x, z)
	var y := m.position.y
	if m.has_meta("seat"):
		var seat: Array = m.get_meta("seat")          # [the floor's height, until when]
		var on := solids.call("floor_at", x, float(seat[0]), z, 0.9, 0.9) as float
		if is_nan(on) and Time.get_ticks_msec() < int(seat[1]):
			return float(seat[0])
		m.remove_meta("seat")
		if not is_nan(on):
			return on
	if not (absf(m.position.x - x) < 3.0 and absf(m.position.z - z) < 3.0 and absf(y - h) < 60.0):
		y = h + 1.2                       # (set down here, not walked: what is built on this ground, else the ground)
	var f := solids.call("floor_at", x, y, z, 1.0, 3.5) as float
	if is_nan(f):
		return h
	return h if h > f and h <= y + 1.0 else f


## stood on a floor that may not be there yet (a town's, streaming in): kept at its height till it is
func seat(m: Node3D, y: float) -> void:
	m.set_meta("seat", [y, Time.get_ticks_msec() + int(SEAT_S * 1000.0)])
	m.position.y = y


## the floating origin moved: all that is the party's goes with it (the region's `rebased`)
func shift(d: Vector3) -> void:
	if party == null:
		return
	for c: Node in party.get_children():
		if c is Node3D:
			(c as Node3D).position += d
	for id: String in party.get("things") as Dictionary:
		var t: Dictionary = (party.get("things") as Dictionary)[id]
		if t.has("pos"):
			t["pos"] = (t["pos"] as Vector3) + d
	for m_v: Variant in party.get("members") as Array:
		_shift_path(m_v, d)
	for k_v: Variant in mounts:
		var k: KMount = k_v
		if k._last.x != INF:
			k._last += d
	for id2: Variant in _stuck:
		(_stuck[id2] as Array)[0] = ((_stuck[id2] as Array)[0] as Vector3) + d
	_grid_t = -INF
	_focus += d
	for lw_n: Node in get_tree().get_nodes_in_group("krator_living_world"):
		if lw_n != null and is_instance_valid(lw_n) and lw_n.has_method("shift_party_origin"):
			lw_n.call("shift_party_origin", d)
	if session != null:
		session.call("shift", d)


static func _shift_path(m: Object, d: Vector3) -> void:
	var p: Array = m.get("path")
	for i in range(p.size()):
		p[i] = (p[i] as Vector3) + d


# ------------------------------------------------------------------------------------------------------------- the party
func _presets() -> Array:
	var by_id := {}
	for p_v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		by_id[str((p_v as Dictionary).get("id", ""))] = p_v
	var out: Array = []
	var me: Dictionary = PlayerAvatar.get_active_preset()
	out.append(me if not me.is_empty() else PlayerAvatar.roll_random_preset(GUARD_SEED + 1, "xanadu", "female", "xs_traveller"))
	for id: String in COMPANIONS:
		if by_id.has(id):
			out.append(by_id[id])
	out.append(PlayerAvatar.roll_random_preset(GUARD_SEED, "xanadu", "female", "xs_caravan_guard", "", "idle"))
	return out


## the party made where the walker or the eye is, on dry open ground. `who`: the player of a game, alone (KGameSession)
func _make_party(_hero: String, who: Dictionary = {}) -> void:
	if party != null:
		return
	var at: Vector3 = (scene.get("walker") as Node3D).global_position if bool(scene.get("walk_mode")) else cam.global_position
	var s := to_scene(at)
	var p := to_local2(open_near(dry_near(Vector2(s.x, s.z))) if who.is_empty() else Vector2(s.x, s.z))
	KCombatUses.ensure_items()
	party = KParty.new()
	party.name = "Party"
	party.set_meta("stepped_by_host", true)
	party.set("ground_y", ground_near)
	party.set("path_fn", _route_local)
	add_child(party)
	var face: float = float(scene.get("yaw")) + PI
	var fwd := Vector3(sin(face), 0.0, cos(face))
	var side := Vector3(fwd.z, 0.0, -fwd.x)
	var i := 0
	for pr_v: Variant in ([who] if not who.is_empty() else _presets()):
		var off := side * (1.5 * float((i + 1) / 2) * (1.0 if i % 2 == 1 else -1.0)) - fwd * (0.9 * float(i))
		var m: Node3D = party.call("add_member", pr_v, p + off, face)
		if m == null:
			continue
		m.set("ground_y", foot_y.bind(m))
		m.set("solids", solids)               # (KPartyCombat gives them only to those it has in a fight)
		m.call("place", p + off, face)
		if who.is_empty() and m.get("inv") != null:
			var inv: RefCounted = m.get("inv")
			inv.call("add", "bandage", 3)
			inv.call("add", "ration", 3)
			inv.call("add", "waterskin", 1)
		i += 1
	combat = KPartyCombat.new()
	combat.name = "Combat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")
	combat.call("use_solids", solids)
	combat.connect("said", say)
	party_hud.set("party", party)
	party_hud.call("set_combat", combat)
	law = KPartyLaw.new()
	law.name = "Law"
	add_child(law)
	law.call("setup", party, combat, KCrime.new(20261229, {}))
	law.connect("said", say)
	captives = KCaptives.new()
	captives.name = "Captives"
	add_child(captives)
	captives.call("setup", party, combat, law)
	captives.connect("said", say)
	_cam_yaw = float(scene.get("yaw"))
	_focus = _want_focus()


func say(t: String) -> void:
	if party_hud != null and party != null and t != "":
		party_hud.call("say", t)


func leader_scene() -> Vector2:
	var lead: Node3D = party.call("leader")
	var s := to_scene(lead.position)
	return Vector2(s.x, s.z)


## a beast for a member: ridden with Shift+M, led behind her else
func add_beast(species: String, who: Node3D) -> KMount:
	if _spawner == null:
		_spawner = KratorCaravanSpawner.new()
		_spawner.name = "MountSpawner"
		add_child(_spawner)
	var k := KMount.make(_spawner, species, ground_near, party)
	if k == null:
		return null
	if TACK.has(species) and k.creature.rig != null:
		KratorCaravanSpawner.apply_slot_visibility(k.creature.rig, [TACK[species]])
	_mount_n += 1
	k.id = "mount.%d" % _mount_n
	k.keeper = who
	k.creature.ground_y = foot_y.bind(k.creature)
	var y := float(who.get("yaw"))
	var at := who.position + Vector3(cos(y), 0.0, -sin(y)) * 1.8
	k.creature.position = Vector3(at.x, ground_near(at.x, at.z), at.z)
	if who.has_meta("seat"):
		seat(k.creature, float((who.get_meta("seat") as Array)[0]))
	k.creature.yaw = y
	mounts.append(k)
	return k


func toggle_ride() -> void:
	var who: Array = (party.get("selected") as Array).duplicate()
	if who.is_empty():
		who = [party.call("leader")]
	var n := 0
	for m_v: Variant in who:
		var m: Node3D = m_v
		if m.get("mount") != null:
			(m.get("mount") as KMount).dismount()
			n += 1
			continue
		for k_v: Variant in mounts:
			var k: KMount = k_v
			if not k.is_ridden() and k.ride(m):
				n += 1
				break
	if n == 0:
		say("There is no beast to ride")


# ------------------------------------------------------------------------------------------------------------- the frame step
## once a frame, before the scene's own (its camera's yaw and pitch are set from here, and everything it streams goes by the eye)
func frame(dt: float) -> void:
	if gm.clock != null:
		gm.clock.advance(dt, step)
		scene.set("clock_rate", KGamePace.one_x() * gm.clock.scale())
	else:
		step(dt)
	var turn := 1.7 * dt
	if get_viewport().gui_get_focus_owner() == null:
		if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_LEFT):
			_cam_yaw += turn
		if Input.is_key_pressed(KEY_R) or Input.is_key_pressed(KEY_RIGHT):
			_cam_yaw -= turn
		if Input.is_key_pressed(KEY_UP):
			_cam_pitch = clampf(_cam_pitch - turn * 0.7, -1.45, 0.05)
		if Input.is_key_pressed(KEY_DOWN):
			_cam_pitch = clampf(_cam_pitch + turn * 0.7, -1.45, 0.05)
	_view(1.0 - exp(-dt * 8.0))
	yaw = float(scene.get("yaw"))
	if session != null and session.get("talk") is CanvasLayer:
		if _ears == null:
			_ears = Node3D.new()
			_ears.name = "Ears"
			add_child(_ears)
		_ears.position = _want_focus()
		(session.get("talk") as CanvasLayer).set("walker_hide_node", _ears)    # (a talk is left by walking off, not by looking from afar)
	if session != null and not _dojo_tried and monastery != null:
		var mo: Variant = (scene.get("longsong_mount") as RefCounted).get("monastery")
		if mo != null:
			_dojo_tried = true                # (the monastery is up: its drill hall)
			if (monastery.call("to_world", Vector3.ZERO) as Vector3).distance_to(cam.global_position) < 2000.0:
				session.call("start_dojo")
	_lbl_t -= dt
	if _lbl_t <= 0.0:
		_lbl_t = 0.25
		if session != null:
			for p_v: Variant in session.get("people") as Array:
				var who: Node3D = (p_v as Dictionary)["member"]        # (a floor come up under them as the town streams in)
				who.position.y = foot_y(who.position.x, who.position.z, who)
		_check_bandit_discovery()
		line_lbl.text = _world_line()


func step(dt: float) -> void:
	for m_v: Variant in party.get("members") as Array:
		var m := m_v as Node3D
		if m != null:
			var rd := KratorMacroHighways.scene_road_at(scene, m.position)
			m.set("road_pace", float(rd.get("speed_mult", 1.0)))
	party.call("step", dt, Vector3.ZERO)
	for k_v: Variant in mounts:
		(k_v as KMount).follow(dt)
	combat.call("step", dt)
	law.call("step", dt)
	captives.call("step", dt)
	var lead_lw: Node3D = party.call("leader")
	if lead_lw != null:
		for lw_s: Node in get_tree().get_nodes_in_group("krator_living_world"):
			if lw_s != null and is_instance_valid(lw_s):
				lw_s.call("sync_party_things", party, law, self, lead_lw.position)
				lw_s.call("step_party_seats", dt)
	_step_march()
	_step_stuck(dt)


func _want_focus() -> Vector3:
	var lead: Node3D = party.call("leader")
	if lead == null:
		return _focus
	return lead.position + Vector3(0.0, 1.35 if lead.get("mount") == null else 2.1, 0.0)


func _view(k: float) -> void:
	var lead: Node3D = party.call("leader")
	if lead == null:
		return
	var w := _want_focus()
	_focus = _focus.lerp(w, k) if _focus.distance_to(w) < 40.0 else w
	var dir := Vector3(sin(_cam_yaw) * cos(_cam_pitch), -sin(_cam_pitch), cos(_cam_yaw) * cos(_cam_pitch))
	var d := _cam_dist * float(solids.call("clear_to", _focus, _focus + dir * (_cam_dist + 0.3)))   # (a wall behind: before it)
	var p := _focus + dir * maxf(0.7, d - 0.25 if d < _cam_dist else d)
	if not bool(scene.call("_under_ground_ok", p)):
		p.y = maxf(p.y, height_at(p.x, p.z) + 0.5)
	scene.call("_look_from", p, _focus)
	var wk: CharacterBody3D = scene.get("walker")
	wk.global_position = lead.position + Vector3(0.0, 0.05, 0.0)
	wk.velocity = Vector3.ZERO


## a picture's or a test's view of the party: from yaw and pitch (radians), `dist` metres off
func frame_shot(p_yaw: float, p_pitch: float, dist: float) -> void:
	_cam_yaw = p_yaw
	_cam_pitch = p_pitch
	_cam_dist = dist
	_view(1.0)


func _world_line() -> String:
	var h := float(sky.get("hour"))
	var t := "Day %d  ·  %02d:%02d" % [int(floorf(float(sky.get("day")))) + 1, int(h), int(fposmod(h, 1.0) * 60.0)]
	var here := leader_scene()
	var best := ""
	var bd := 3000.0
	for r_v: Variant in scene.get("towns_table") as Array:
		var r: Dictionary = r_v
		var d := Vector2(float(r["sx"]), float(r["sz"])).distance_to(here)
		if d < bd:
			bd = d
			best = str(r["name"])
	if best != "":
		t += "  ·  " + best
	var lead_m: Node3D = party.call("leader") if party != null else null
	if lead_m != null:
		var rd_here := KratorMacroHighways.scene_road_at(scene, lead_m.position)
		if bool(rd_here.get("on_road", false)):
			var pct := int(round((float(rd_here.get("speed_mult", 1.0)) - 1.0) * 100.0))
			var rnm := str(rd_here.get("name", ""))
			t += "  ·  %s (+%d%%)" % [rnm if rnm != "" else str(rd_here.get("label", "Road")), pct]
	if not march.is_empty():
		t += "  ·  %.1f km to go" % (march_len() / 1000.0)
	return t


# ------------------------------------------------------------------------------------------------------------- the ways
## whether a scene point is under more of a lake than a party wades
func deep_at(s: Vector2, h: float = NAN) -> bool:
	if is_nan(h):
		h = float(region.call("height_at", s.x, s.y))
	var L: Dictionary = region.call("lake_at", s.x, s.y, null, h)
	return not L.is_empty() and float(L["level"]) - h > DEEP


func dry_near(s: Vector2) -> Vector2:
	if not deep_at(s):
		return s
	for ring in range(1, 60):
		for k in range(16):
			var q := s + Vector2.from_angle(TAU * float(k) / 16.0) * float(ring) * 40.0
			if not deep_at(q):
				return q
	return s


## the nearest place clear of walls (the first time in party mode over a roof or a house)
func open_near(s: Vector2) -> Vector2:
	for ring in range(0, 24):
		for k in range(1 if ring == 0 else 12):
			var q := s + Vector2.from_angle(TAU * float(k) / 12.0) * float(ring) * 2.0
			var p := to_local2(q)
			if not bool(solids.call("blocked", p)) and (ring == 0 or not deep_at(q)):
				return q
	return s


func _roads() -> Array:
	var out: Array = []
	var idx: Variant = region.get("idx")
	var off: Vector2 = region.get("off")
	if idx is Dictionary:
		for t_v: Variant in (idx as Dictionary).get("trails", []) as Array:
			var line := PackedVector2Array()
			for p_v: Variant in (t_v as Dictionary).get("pts", []) as Array:
				line.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])) - off)
			if line.size() > 1:
				out.append({"pts": line, "w": 1.0})
	if scene != null and scene.get("highways") is KratorMacroHighways:
		for rec_v: Variant in (scene.get("highways") as KratorMacroHighways).roads:
			var rec: Dictionary = rec_v
			var hpts: PackedVector2Array = rec["pts"]
			if hpts.size() > 1:
				var tier := int(rec.get("tier", 3))
				out.append({"pts": hpts, "w": 0.72 if tier == 1 else (0.86 if tier == 2 else 1.0)})
	return out


const WAY_N := 84                  # cells along the longer side of a way's grid

## the way on foot from a to b (scene metres), [] when there is none: straight when that is easy, else over a grid of the land
## between, the lakes shut, the steep dear and the roads cheap. It ends at b
func way(a: Vector2, b: Vector2) -> Array:
	var dist := a.distance_to(b)
	if dist < 400.0 and _easy(a, b):
		return [b]
	var box := Rect2(a, Vector2.ZERO).expand(b).grow(maxf(80.0, dist * 0.3))
	var cell := maxf(6.0, maxf(box.size.x, box.size.y) / float(WAY_N))
	var nx := int(ceil(box.size.x / cell)) + 1
	var nz := int(ceil(box.size.y / cell)) + 1
	var H := PackedFloat32Array()
	H.resize(nx * nz)
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, nx, nz)
	g.cell_size = Vector2(cell, cell)
	g.offset = box.position
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update()
	for j in nz:
		for i in nx:
			var s := box.position + Vector2(float(i), float(j)) * cell
			var h := float(region.call("height_at", s.x, s.y))
			H[j * nx + i] = h
			if deep_at(s, h):
				g.set_point_solid(Vector2i(i, j))
	for j in nz:
		for i in nx:
			var h := H[j * nx + i]
			var up := maxf(absf(H[j * nx + mini(i + 1, nx - 1)] - H[j * nx + maxi(i - 1, 0)]), absf(H[mini(j + 1, nz - 1) * nx + i] - H[maxi(j - 1, 0) * nx + i])) / (2.0 * cell)
			g.set_point_weight_scale(Vector2i(i, j), 2.0 + 24.0 * up * up)
			if h != h:
				g.set_point_solid(Vector2i(i, j))
	for r_entry: Dictionary in _roads():
		var line: PackedVector2Array = r_entry["pts"]
		var rw: float = float(r_entry["w"])
		for k in range(line.size() - 1):
			if not box.grow(cell).intersects(Rect2(line[k], Vector2.ZERO).expand(line[k + 1]).grow(1.0)):
				continue
			var n := maxi(1, int(ceil(line[k].distance_to(line[k + 1]) / (cell * 0.5))))
			for q in range(n + 1):
				var c := Vector2i(((line[k].lerp(line[k + 1], float(q) / float(n)) - box.position) / cell).round())
				if g.region.has_point(c):
					g.set_point_solid(c, false)
					g.set_point_weight_scale(c, minf(g.get_point_weight_scale(c), rw))
	var ca := Vector2i(((a - box.position) / cell).round())
	var cb := Vector2i(((b - box.position) / cell).round())
	g.set_point_solid(ca, false)
	g.set_point_solid(cb, false)
	var pts := g.get_point_path(ca, cb)
	if pts.is_empty():
		return []
	var out: Array = []
	for i in range(1, pts.size() - 1):          # (the corners only: a straight run is one leg)
		if (pts[i] - pts[i - 1]).normalized().dot((pts[i + 1] - pts[i]).normalized()) < 0.999:
			out.append(pts[i])
	out.append(b)
	return out


## no deep water and nothing steep on the straight line
func _easy(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, int(ceil(a.distance_to(b) / 8.0)))
	var was := float(region.call("height_at", a.x, a.y))
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / float(n))
		var h := float(region.call("height_at", q.x, q.y))
		if deep_at(q, h) or absf(h - was) > a.distance_to(b) / float(n) * 0.8:
			return false
		was = h
	return true


## THE REGION MAP'S CLICK (M; xanadu/xa_region_map.gd): the party sent to a scene point. Returns what to tell
func map_go(s: Vector2) -> String:
	if party == null:
		return "There is no party yet"
	if fighting():
		return "Not while the party is fighting"
	if deep_at(s):
		return "That is water: the party goes on foot"
	var w := way(leader_scene(), s)
	if w.is_empty():
		return "There is no way there on foot"
	march = w
	_next_leg()
	var t := "On the way, %.1f km" % (march_len() / 1000.0)
	say(t)
	return t


func map_viewer() -> Array:
	var lead: Node3D = party.call("leader") if party != null else null
	if lead == null:
		return []
	return [leader_scene(), Vector2(sin(float(lead.get("yaw"))), cos(float(lead.get("yaw"))))]


func map_route() -> PackedVector2Array:
	var out := PackedVector2Array()
	if party != null and not march.is_empty():
		out.append(leader_scene())
		out.append_array(PackedVector2Array(march))
	return out


func march_len() -> float:
	var p := leader_scene()
	var s := 0.0
	for q: Vector2 in march:
		s += p.distance_to(q)
		p = q
	return s


func _next_leg() -> void:
	if march.is_empty():
		return
	party.call("order_move", to_local2(march[0]), party.get("members"))


func _step_march() -> void:
	if march.is_empty() or fighting():
		return
	if leader_scene().distance_to(march[0]) <= LEG_NEAR:
		march.pop_front()
		if march.is_empty():
			say("The party is there")
			if gm.clock != null:
				gm.clock.event("arrived")
			return
		_next_leg()
		return
	var lead: Node3D = party.call("leader")
	if (lead.get("path") as Array).is_empty() and not bool(lead.get("slaved")):
		_next_leg()                           # (stopped short: a fight, a wall)


## one held by something she cannot slide round is given another way; one there is no way for stands
func _step_stuck(dt: float) -> void:
	for m_v: Variant in party.get("members") as Array:
		var m: Node3D = m_v
		var p: Array = m.get("path")
		if p.is_empty() or fighting():
			_stuck.erase(m)
			continue
		var r: Array = _stuck.get_or_add(m, [m.position, 0.0, 0])
		if Vector2(m.position.x - (r[0] as Vector3).x, m.position.z - (r[0] as Vector3).z).length() > 0.6:
			r[0] = m.position
			r[1] = 0.0
			continue
		r[1] = float(r[1]) + dt
		if float(r[1]) < 1.0:
			continue
		r[1] = 0.0
		r[2] = int(r[2]) + 1
		_grid_t = -INF
		var last: Vector3 = p[p.size() - 1]
		var w := _plan_local(m.position, last if m.position.distance_to(last) < LOCAL_R else m.position + (last - m.position).normalized() * LOCAL_R)
		if int(r[2]) > 4 or w.is_empty():
			m.call("stop")
			_stuck.erase(m)
			if m == party.call("leader") and not march.is_empty():
				march.clear()
				say("There is no way on from here")
		else:
			if m.position.distance_to(last) >= LOCAL_R:
				w.append(last)
			m.set("path", w)


## A WAY IN A TOWN (KParty.path_fn, local frame): straight when a body can walk it, else over a grid of what stands there
const LOCAL_R := 90.0
const LOCAL_N := 120


func _route_local(from: Vector3, to: Vector3) -> Array:
	if Vector2(from.x - to.x, from.z - to.z).length() > LOCAL_R or _walkable(from, to):
		return [to]
	var w := _plan_local(from, to)
	return w if not w.is_empty() else [to]


func _walkable(from: Vector3, to: Vector3) -> bool:
	var d := Vector3(to.x - from.x, 0.0, to.z - from.z)
	var n := maxi(1, int(ceil(d.length() / 0.8)))
	var p := from
	for _i in range(n):
		var want := p + d / float(n)
		var got: Vector3 = solids.step_out(p, want)
		if Vector2(got.x - want.x, got.z - want.z).length() > 0.05:
			return false
		p = Vector3(want.x, _floor_or_land(want.x, want.z, p.y), want.z)
	return true


func _floor_or_land(x: float, z: float, y: float) -> float:
	var h := height_at(x, z)
	var f := solids.call("floor_at", x, y, z, 1.0, 3.5) as float
	return h if is_nan(f) or (h > f and h <= y + 1.0) else f


func _plan_local(from: Vector3, to: Vector3) -> Array:
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	var now := Time.get_ticks_msec() / 1000.0
	if now - _grid_t > 2.0 or not _grid_box.grow(-2.0).has_point(a) or not _grid_box.grow(-2.0).has_point(b):
		_grid_box = Rect2(a, Vector2.ZERO).expand(b).grow(16.0)
		_grid_cell = maxf(0.7, maxf(_grid_box.size.x, _grid_box.size.y) / float(LOCAL_N))
		_grid = AStarGrid2D.new()
		_grid.region = Rect2i(0, 0, int(ceil(_grid_box.size.x / _grid_cell)) + 1, int(ceil(_grid_box.size.y / _grid_cell)) + 1)
		_grid.cell_size = Vector2(_grid_cell, _grid_cell)
		_grid.offset = _grid_box.position
		_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_grid.update()
		_grid_t = now
		_fill_grid(from, Vector2i(((b - _grid_box.position) / _grid_cell).round()))
	var ca := _free_cell(Vector2i(((a - _grid_box.position) / _grid_cell).round()))
	var cb := _free_cell(Vector2i(((b - _grid_box.position) / _grid_cell).round()))
	if ca.x < 0 or cb.x < 0:
		return []
	var pts := _grid.get_point_path(ca, cb)
	var out: Array = []
	for i in range(1, pts.size()):
		if i == pts.size() - 1 or (pts[i] - pts[i - 1]).normalized().dot((pts[i + 1] - pts[i]).normalized()) < 0.999:
			out.append(Vector3(pts[i].x, height_at(pts[i].x, pts[i].y), pts[i].y))
	return out


## the cells one can walk to from `from`, each floor found from the one beside it (so a stair is climbed and a terrace wall is
## not), out to a little past `goal`; every other cell shut
const STEP_UP := 0.65
const FILL_PAST := 500             # cells looked at after the goal was reached

func _fill_grid(from: Vector3, goal: Vector2i) -> void:
	var n := _grid.region.size
	var H := PackedFloat32Array()
	H.resize(n.x * n.y)
	H.fill(NAN)
	var open: Array[Vector2i] = [Vector2i(((Vector2(from.x, from.z) - _grid_box.position) / _grid_cell).round())]
	H[open[0].y * n.x + open[0].x] = from.y
	var head := 0
	var left := -1
	while head < open.size() and left != 0:
		var c := open[head]
		head += 1
		left -= 1 if left > 0 else 0
		if left < 0 and maxi(absi(c.x - goal.x), absi(c.y - goal.y)) <= 1:
			left = FILL_PAST
		var y := H[c.y * n.x + c.x]
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var e := c + d
			if e.x < 0 or e.y < 0 or e.x >= n.x or e.y >= n.y or not is_nan(H[e.y * n.x + e.x]):
				continue
			var q := _grid_box.position + Vector2(e) * _grid_cell
			var f := _floor_or_land(q.x, q.y, y)
			if f - y > STEP_UP or bool(solids.call("blocked", Vector3(q.x, f, q.y))):
				continue                      # (it may yet be come to from another side)
			H[e.y * n.x + e.x] = f
			open.append(e)
	for j in n.y:
		for i in n.x:
			if is_nan(H[j * n.x + i]):
				_grid.set_point_solid(Vector2i(i, j))


## the nearest open cell within three of one, (-1, -1) if none
func _free_cell(c: Vector2i) -> Vector2i:
	for r in range(0, 4):
		for dz in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dz)) != r:
					continue
				var q := c + Vector2i(dx, dz)
				if _grid.region.has_point(q) and not _grid.is_point_solid(q):
					return q
	return Vector2i(-1, -1)


# ------------------------------------------------------------------------------------------------------------- the keys
func handle_input(ev: InputEvent) -> bool:
	var mm := ev as InputEventMouseMotion
	if mm != null:
		if _orbiting:
			_cam_yaw -= mm.relative.x * 0.006
			_cam_pitch = clampf(_cam_pitch - mm.relative.y * 0.005, -1.45, 0.05)
		else:
			var o := cam.project_ray_origin(mm.position)
			var d := cam.project_ray_normal(mm.position)
			var tip := str(combat.call("hover", o, d))
			if tip == "":
				tip = str(party.call("hover", o, d))
			party_hud.call("set_hover", tip, mm.position)
		return true
	var mb := ev as InputEventMouseButton
	if mb != null:
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cam_dist = maxf(2.2, _cam_dist * 0.9)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cam_dist = minf(160.0, _cam_dist * 1.1)
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			var o2 := cam.project_ray_origin(mb.position)
			var d2 := cam.project_ray_normal(mb.position)
			var right := mb.button_index == MOUSE_BUTTON_RIGHT
			if right and (party.get("selected") as Array).is_empty():
				party.call("select", party.call("leader"))
			if not bool(combat.call("click", o2, d2, right, mb.shift_pressed)):
				var on: Dictionary = party.call("click", o2, d2, right, mb.shift_pressed, mb.ctrl_pressed)
				if right and str(on.get("kind", "")) == "ground":
					march.clear()              # (an order given by hand ends the way the map set)
				elif not right:
					var okind := str(on.get("kind", ""))
					if okind == "member":
						party_hud.call("clear_inspected")
					else:
						var icard := KratorWorldInspector.inspect_click(scene, cam, mb.position, false)
						party_hud.call("set_inspected", icard)
		return true
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return false
	match k.keycode:
		KEY_M:
			if not k.shift_pressed:
				return false
			toggle_ride()
		KEY_I:
			party_hud.call("toggle_inventory")
		KEY_E:
			var lead_s: Node3D = party.call("leader")
			var s_eye := (lead_s.global_position + Vector3(0.0, 1.5, 0.0)) if lead_s != null else cam.global_position
			var s_fwd := (-cam.global_transform.basis.z) if cam != null else Vector3.ZERO
			if scene != null and scene.has_method("try_interact_or_read_at") and bool(scene.call("try_interact_or_read_at", s_eye, s_fwd)):
				pass
			elif scene != null and scene.has_method("try_read_nearest_shop_sign") and bool(scene.call("try_read_nearest_shop_sign", s_eye, s_fwd)):
				pass
			else:
				party_hud.call("toggle_equipment")
		KEY_F:
			var lead_n: Node3D = party.call("leader")
			var l_eye := (lead_n.global_position + Vector3(0.0, 1.5, 0.0)) if lead_n != null else cam.global_position
			if scene.has_method("try_interact_nearest_lift") and bool(scene.call("try_interact_nearest_lift", l_eye, Vector3.ZERO)):
				pass
			elif (scene.call("toggle_nearest_door", 4.8) as Dictionary).is_empty():
				say("There is no door here")
		KEY_ESCAPE:
			if not bool(party_hud.call("clear_inspected")):
				return false
		KEY_X:
			if scene != null and scene.has_method("set_cutaway"):
				scene.call("set_cutaway", not bool(scene.get("cutaway_mode")))
		KEY_TAB:
			party_hud.call("clear_inspected")
			var ms: Array = party.get("members")
			party.call("select_index", (ms.find(party.call("leader")) + 1) % maxi(1, ms.size()))
		_:
			return false
	return true


# ------------------------------------------------------------------------------------------------------------- a game here
## where a game opens (scene metres): the save's place, else its origin's spot. {} when it has neither -> {at, face}
static func game_spot(p_scene: Node, rec: Dictionary) -> Dictionary:
	var loc: Dictionary = rec.get("location", {})
	if loc.get("pos") is Array and (loc["pos"] as Array).size() == 3:
		return {"at": Vector2(float(loc["pos"][0]), float(loc["pos"][2])), "y": float(loc["pos"][1]), "yaw": float(loc.get("yaw", 0.0))}
	var sp: Dictionary = (KOrigins.get_origin(str(rec.get("origin", ""))).get("location", {}) as Dictionary).get("spot", {})
	var a := spot_scene(p_scene, sp, "at")
	var b := spot_scene(p_scene, sp, "face")
	if a == Vector2.INF:
		return {}
	return {"at": a, "y": spot_floor(p_scene, sp), "yaw": atan2(-(b.x - a.x), -(b.y - a.y)) if b != Vector2.INF else 0.0}


## the floor a spot stands on (scene height), NAN where it says none: the land
static func spot_floor(p_scene: Node, sp: Dictionary) -> float:
	if sp.get("monastery") is Array and p_scene.get("longsong_mount") is RefCounted:
		var p: Array = sp["monastery"]
		return (((p_scene.get("longsong_mount") as RefCounted).get("xf") as Transform3D) * Vector3(float(p[0]), float(p[1]), float(p[2]))).y
	if sp.get("at") is Array and (sp["at"] as Array).size() == 3 and str(sp.get("town", "")) == "erehwon" and p_scene.get("erehwon_mount") is RefCounted:
		return float(((p_scene.get("erehwon_mount") as RefCounted).get("laid") as Dictionary).get("frame", {}).get("datum_m", 0.0)) + float((sp["at"] as Array)[1])
	return NAN


## a spot's point (`key` "at" or "face") in scene metres, INF when this world has not its town
static func spot_scene(p_scene: Node, sp: Dictionary, key: String) -> Vector2:
	var xf := Transform3D.IDENTITY
	var v: Variant = sp.get(key)
	var mount: Variant = null
	if sp.get("monastery") is Array:
		mount = p_scene.get("longsong_mount")
		if key == "at":
			v = sp["monastery"]
	elif str(sp.get("town", "")) == "erehwon":
		mount = p_scene.get("erehwon_mount")
	if not (mount is RefCounted) or not (v is Array):
		return Vector2.INF
	xf = (mount as RefCounted).get("xf")
	var p: Array = v
	var w := xf * (Vector3(float(p[0]), float(p[1]), float(p[2])) if p.size() == 3 else Vector3(float(p[0]), 0.0, float(p[1])))
	return Vector2(w.x, w.z)


## the session's people's spots in the local frame: [where, to face], [] when this world has not the town
func spot_world(sp: Dictionary) -> Array:
	var a := spot_scene(scene, sp, "at")
	if a == Vector2.INF:
		return []
	var b := spot_scene(scene, sp, "face")
	var at := to_local2(a)
	var fl := spot_floor(scene, sp)
	if not is_nan(fl):
		at.y = fl
	return [at, to_local2(b) if b != Vector2.INF else at]


## the game opened: the player and her kit (KGameSession), and the beasts she has
func start_game(rec: Dictionary) -> void:
	game = rec
	discovered_camps.clear()
	var saved_dc: Variant = rec.get("discovered_camps", [])
	if saved_dc is Array:
		for cid_v: Variant in (saved_dc as Array):
			discovered_camps[str(cid_v)] = true
	elif saved_dc is Dictionary:
		for cid_k: Variant in (saved_dc as Dictionary).keys():
			if bool((saved_dc as Dictionary)[cid_k]):
				discovered_camps[str(cid_k)] = true
	# the town she is in is up before she is stood in it (else it would come up round her)
	KWorkers.settle_headless()
	for k: String in ["erehwon_mount", "longsong_mount", "gihon_mount", "qiblai_mount", "lightwall_mount", "strongbow"]:
		var mt: Variant = scene.get(k)
		if mt is Object and (mt as Object).has_method("distance_to") and (mt as Object).has_method("mount_now") and float((mt as Object).call("distance_to", (scene.get("walker") as Node3D).global_position)) < 900.0:
			(mt as Object).call("mount_now")
	session = KGameSession.new()
	add_child(session)
	if not bool(session.call("setup", self, rec)):
		push_warning("xa_party_mode: the game could not stand the player in a party")
		return
	gm.register_game(session)
	var y := float((scene.get("_game_at") as Dictionary).get("y", NAN))
	if not is_nan(y):
		seat(party.call("leader"), y)
	for p_v: Variant in session.get("people") as Array:
		var who: Node3D = (p_v as Dictionary)["member"]
		var fl := spot_floor(scene, ((p_v as Dictionary)["rec"] as Dictionary).get("spot", {}))
		who.set("ground_y", foot_y.bind(who))
		if not is_nan(fl):
			seat(who, fl)
	var beasts: Variant = rec.get("beasts")
	if not (beasts is Array):
		beasts = KOrigins.get_origin(str(rec.get("origin", ""))).get("beasts", [])
	for b_v: Variant in beasts as Array:
		add_beast(str(b_v), party.call("leader"))


## what the world adds to a save: where she stands in the scene's metres, and her beasts
func game_save(rec: Dictionary) -> void:
	var lead: Node3D = party.call("leader")
	var s := to_scene(lead.position)
	var loc: Dictionary = rec.get("location", {})
	loc["pos"] = [snappedf(s.x, 0.01), snappedf(s.y, 0.01), snappedf(s.z, 0.01)]
	loc["yaw"] = snappedf(float(lead.get("yaw")) - PI, 0.001)
	rec["location"] = loc
	var out: Array = []
	for k_v: Variant in mounts:
		out.append((k_v as KMount).species)
	rec["beasts"] = out
	rec["discovered_camps"] = discovered_camps.keys()


## the towns Traveling Phil may be in here (krator/kphil.gd), in the local frame: the two the origins start from
func game_towns() -> Array:
	var out: Array = []
	if monastery != null:
		var c: Vector3 = monastery.call("to_world", Vector3.ZERO)
		out.append({"id": "longsong", "name": "Longsong", "kind": "monastery", "pin": Vector2(c.x, c.z), "mount_r": 900.0})
	var e := spot_scene(scene, {"town": "erehwon", "at": [-819.0, 84.0]}, "at")        # (the caravanserai's court)
	if e != Vector2.INF:
		var o: Vector2 = region.get("origin")
		out.append({"id": "erehwon", "name": "Erehwon", "kind": "city", "pin": e - o, "mount_r": 2500.0})
	return out
