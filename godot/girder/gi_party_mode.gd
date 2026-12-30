class_name GirderPartyMode
extends Node3D
## Gördar Tajug Assembly Governance (`KSimWorldPolities.register_girder_freeport` + `KSimGovernance`),
## Word-of-Mouth `KNews`, Canonical `params.json` `KCrime` Law (`35 m` arrest reach), `KUnrest`,
## `KTraining`, `KProgressPanel`, and `KGameMode` (`F9`) Party + Beast-Rider Mount Riding (`KMount`)
## for Godot-Native Girder (`Gördar`).

const KParty := preload("res://krator/party/kparty.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")
const KPartyLaw := preload("res://krator/party/kparty_law.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const KCrimeScript := preload("res://krator/crime.gd")
const KNewsScript := preload("res://krator/news.gd")
const KUnrestScript := preload("res://krator/unrest.gd")
const KTrainingScript := preload("res://krator/ktraining.gd")
const KProgressPanelScript := preload("res://krator/kprogress_panel.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")

const MOUNT_SPECIES: Array[String] = [
	"br_quetzalcoatlus",
	"br_wingclaw_archaeopteryx",
	"br_nightwing_bat",
	"br_giant_dragonfly",
	"br_ridge_raptor",
	"br_staghorn_beetle",
	"br_threehorn_tricorn",
]

var layout: RefCounted = null
var terrain_trees: RefCounted = null
var arch_builder: RefCounted = null
var sim_layer: Node3D = null
var fauna_stations: RefCounted = null

var polities: KSimWorldPolities = null
var governance: KSimGovernance = null
var news: RefCounted = null
var crime: RefCounted = null
var unrest_bowl: RefCounted = null
var unrest: float = 0.05
var _last_gov_day: int = -1
var _last_unrest_hour: int = -1

var party: Node3D = null
var combat: Node = null
var law_node: Node = null
var captives: Node = null
var training: Node = null
var progress_panel: PanelContainer = null
var hud: CanvasLayer = null
var party_cam: Camera3D = null
var mounts: Array[KMount] = []
var recruited_ids: Array[String] = []
var spawned: bool = false

var _cam_yaw: float = 0.35
var _cam_pitch: float = -0.44
var _cam_dist: float = 12.5
var _orbiting: bool = false
var _rmb_down: bool = false
var _rmb_dragged: bool = false
var _rmb_press_pos: Vector2 = Vector2.ZERO
var _mount_seq: int = 0
var _pc_presets_by_id: Dictionary = {}


func setup_all(p_layout: RefCounted, p_sim: Node3D, p_fauna: RefCounted) -> void:
	layout = p_layout
	sim_layer = p_sim
	fauna_stations = p_fauna
	_init_polities_news_and_crime()
	_init_party_and_mounts()


func _init_polities_news_and_crime() -> void:
	polities = KSimWorldPolities.build_canonical_world()
	governance = KSimWorldPolities.register_girder_freeport(polities)

	news = KNewsScript.new()
	news.call("load_data")

	var n0: String = str(news.call("add", {
		"kind": "council",
		"about": "girder_freeport",
		"where": "girder",
		"born": 0.0,
		"weight": 0.86,
		"tone": 0.62,
		"official": true,
		"topic": "girder_market_charter",
		"text": "The Gördar Tajug Assembly confirms open market weights for all four rural hamlets, six beast-ranches, and visiting migratory bands.",
	}))
	var n1: String = str(news.call("add", {
		"kind": "trade",
		"about": "mavs_refuge",
		"where": "north_mavs_road",
		"born": 12.0,
		"weight": 0.78,
		"tone": 0.50,
		"official": true,
		"topic": "scrap_for_silk",
		"text": "North-Road pack trains swap cold-chiseled Girder flange steel for Mav's Refuge spider-silk hawsers and Talia-Ford grain.",
	}))
	var n2: String = str(news.call("add", {
		"kind": "frontier",
		"about": "shell_goto_tribes",
		"where": "girder_palisade",
		"born": 24.0,
		"weight": 0.68,
		"tone": -0.52,
		"urgent": true,
		"topic": "refuge_bell_watch",
		"text": "Palisade watch-posts keep the Refuge Bell rigged so all two thousand rural homesteaders can muster inside Gördar's gates on warning.",
	}))

	news.call("learn", "named_scrap_warden", n0, 30.0)
	news.call("learn", "named_rigger_captain", n1, 30.0)
	news.call("learn", "named_forge_master", n2, 30.0)
	news.call("exchange", "named_scrap_warden", "named_moot_broker", 35.0, 2)

	# Canonical `KCrime` without overriding `params.json`'s `35 m` arrest reach!
	crime = KCrimeScript.new(20261206, {})
	unrest_bowl = KUnrestScript.new()
	unrest_bowl.set("pushback", 1.38)
	unrest_bowl.set("goodwill", 0.20)

	if sim_layer != null:
		sim_layer.set("party_mode_ref", self)
		if sim_layer.has_signal("container_theft_attempted") and not sim_layer.is_connected("container_theft_attempted", _on_container_theft):
			sim_layer.connect("container_theft_attempted", _on_container_theft)


func _on_container_theft(_hold_id: String, good: String, _kg: float, pos: Vector3) -> void:
	if crime == null or sim_layer == null:
		return
	var witnesses: int = 0
	var guards: int = 0
	for nd_v: Variant in sim_layer.get("named_npcs"):
		var nd: Dictionary = nd_v
		if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(pos) < 28.0:
			witnesses += 1
			if str(nd.get("tier", "")) in ["npc_girder_scrap_warden", "cataphract", "lancer", "noble"]:
				guards += 1
	var cits: Array = sim_layer.get("citizens")
	for ci_w: int in range(0, cits.size(), 8):
		var c: Dictionary = cits[ci_w]
		if bool(c["outdoor"]) and (c["pos"] as Vector3).distance_to(pos) < 24.0:
			witnesses += 1
	var cmin: float = float(sim_layer.get("clock_min"))
	var hr_now: float = fposmod(cmin / 60.0, 24.0)
	var seen_p: float = float(crime.call("seen_odds", witnesses, guards, hr_now))
	var seen: bool = witnesses > 0 and seen_p >= 0.30
	crime.call("offence", "theft", "player", "girder_freeport", seen, cmin, 1)
	if seen and news != null:
		var nid: String = str(news.call("add", {
			"kind": "crime",
			"about": "player",
			"where": "girder",
			"born": cmin,
			"weight": 0.65,
			"tone": -0.50,
			"urgent": true,
			"topic": "theft_" + good,
			"text": "Scrap-wardens sounded the iron gong after %s was pilfered from a Gördar storehouse!" % good.replace("_", " "),
		}))
		news.call("learn", "named_scrap_warden", nid, cmin)


func step_politics(sim_minutes: float) -> void:
	var hour_i: int = int(floorf(sim_minutes / 60.0))
	if hour_i > _last_unrest_hour and unrest_bowl != null:
		_last_unrest_hour = hour_i
		if sim_layer != null:
			var grain_p: float = float(sim_layer.call("get_unit_price", "grain"))
			if grain_p > 0.58:
				unrest_bowl.call("press", "dear:grain", (grain_p - 0.54) * 0.45, "grain dear in Gördar Market", "relief")
			else:
				unrest_bowl.call("lift", "dear:grain")
		unrest_bowl.call("step", 60.0, sim_minutes)
		unrest = clampf(0.04 + float(unrest_bowl.call("level")) * 0.85, 0.01, 0.95)

	var day_i: int = int(floorf(sim_minutes / 1440.0))
	if day_i > _last_gov_day and polities != null:
		_last_gov_day = day_i
		polities.step_world_day(day_i)
		if news != null and sim_layer != null:
			var named_a: Array = sim_layer.get("named_npcs")
			if named_a.size() >= 4:
				var a_id: String = str((named_a[day_i % named_a.size()] as Dictionary)["id"])
				var b_id: String = str((named_a[(day_i * 5 + 3) % named_a.size()] as Dictionary)["id"])
				news.call("exchange", a_id, b_id, sim_minutes, 2)


func ground_height_at(x: float, z: float) -> float:
	if terrain_trees != null and layout != null:
		return float(terrain_trees.call("height_at", layout, x, z))
	if layout == null:
		return 34.6
	return float(layout.call("terrain_h", x, z))


func _init_party_and_mounts() -> void:
	party_cam = Camera3D.new()
	party_cam.name = "PartyCamera"
	party_cam.fov = 58.0
	party_cam.far = 6500.0
	party_cam.cull_mask = 3
	add_child(party_cam)

	hud = PartyHud.new()
	hud.name = "PartyHud"
	hud.visible = false
	add_child(hud)

	for pr_v: Variant in PlayerAvatar.make_recruitable_pc_presets():
		var pr: Dictionary = pr_v
		_pc_presets_by_id[str(pr.get("id", ""))] = pr

	party = KParty.new()
	party.name = "GirderParty"
	party.set_meta("stepped_by_host", true)
	party.set("ground_y", Callable(self, "ground_height_at"))
	add_child(party)

	KCombatUses.ensure_items()

	# Spawn at the South Market & Caravanserai Avenue (`(0, 34.6, 148)`), facing North toward the Tajug Hall & 4 Rusted 30-Storey Towers!
	var start_xz := Vector2(0.0, 148.0)
	var start_y: float = ground_height_at(start_xz.x, start_xz.y)

	var starter_presets: Array[Dictionary] = []
	var active_p: Dictionary = PlayerAvatar.get_active_preset()
	if active_p.is_empty():
		active_p = PlayerAvatar.roll_random_preset(60311, "beast_riders", "male", "girder_ruin_rigger")
	starter_presets.append(active_p)

	for cid: String in ["pc_tiger_huntress", "pc_styv"]:
		if _pc_presets_by_id.has(cid):
			starter_presets.append(_pc_presets_by_id[cid] as Dictionary)
			recruited_ids.append(cid)

	for mi: int in range(starter_presets.size()):
		var p_pos := Vector3(start_xz.x + float(mi - 1) * 1.8, start_y, start_xz.y + float(mi % 2) * 1.2)
		var mem: Node3D = party.call("add_member", starter_presets[mi], p_pos, PI)
		if mem != null and mem.get("inv") != null:
			var inv: RefCounted = mem.get("inv")
			inv.call("add", "bandage", 3)
			inv.call("add", "ration", 3)
			inv.call("add", "waterskin", 1)

	combat = KPartyCombat.new()
	combat.name = "PartyCombat"
	add_child(combat)
	combat.call("setup", party, DisplayServer.get_name() != "headless")

	hud.set("party", party)
	hud.call("set_combat", combat)

	law_node = KPartyLaw.new()
	law_node.name = "PartyLaw"
	add_child(law_node)
	law_node.call("setup", party, combat, crime)

	captives = KCaptives.new()
	captives.name = "PartyCaptives"
	add_child(captives)
	captives.call("setup", party, combat, law_node)

	# Canonical `KTraining` stations outside Confederacy Wing Barracks (`(-26, 34.6, -154)`) + `KProgressPanel` (`[K]`)!
	training = KTrainingScript.new()
	training.name = "PartyTraining"
	add_child(training)
	var train_root := Node3D.new()
	train_root.name = "TrainingStationsRoot"
	add_child(train_root)
	training.call("setup", party, train_root)
	var st_tbl: Dictionary = KTrainingScript.stations()
	var st_keys: Array = st_tbl.keys()
	for ti_s: int in range(mini(3, st_keys.size())):
		var sid: String = str(st_keys[ti_s])
		var tx: float = -34.0 + float(ti_s) * 5.2
		var tz: float = -152.0
		training.call("add", sid, Vector3(tx, ground_height_at(tx, tz), tz), 0.0, false)

	progress_panel = KProgressPanelScript.new()
	progress_panel.name = "ProgressPanel"
	hud.add_child(progress_panel)

	hire_beast_mount("br_quetzalcoatlus", false)
	hire_beast_mount("br_ridge_raptor", false)
	hire_beast_mount("br_staghorn_beetle", false)

	spawned = true
	_place_party_camera(1.0)


func hire_beast_mount(species: String, ride_immediately: bool = true) -> KMount:
	if party == null or fauna_stations == null or fauna_stations.get("spawner") == null:
		return null
	if not (species in MOUNT_SPECIES):
		return null
	var members: Array = party.get("members")
	if members.is_empty():
		return null
	var keeper: Node3D = members[0]
	for m_v: Variant in members:
		var m_cand: Node3D = m_v
		var has_m: bool = false
		for km: KMount in mounts:
			if km.keeper == m_cand:
				has_m = true
				break
		if not has_m:
			keeper = m_cand
			break

	var spw: KratorCaravanSpawner = fauna_stations.get("spawner")
	var km_new: KMount = KMount.make(spw, species, Callable(self, "ground_height_at"), party)
	if km_new == null:
		return null
	_mount_seq += 1
	km_new.id = "gi_mount_%d" % _mount_seq
	km_new.hired = true
	km_new.from_town = "girder_freeport"
	km_new.keeper = keeper
	var at: Vector3 = keeper.position + Vector3(1.8, 0.0, 1.4)
	km_new.creature.position = Vector3(at.x, ground_height_at(at.x, at.z), at.z)
	km_new.creature.yaw = float(keeper.get("yaw"))
	mounts.append(km_new)
	if ride_immediately:
		km_new.ride(keeper)
	return km_new


func toggle_mount_selected() -> int:
	if party == null:
		return 0
	var sel: Array = (party.get("selected") as Array).duplicate() if party.get("selected") is Array else []
	if sel.is_empty():
		var ld: Node3D = party.call("leader")
		if ld != null:
			sel = [ld]
	var changed: int = 0
	for m_v: Variant in sel:
		var m: Node3D = m_v
		if m == null:
			continue
		var cur_m: Variant = m.get("mount")
		if cur_m != null:
			(cur_m as KMount).dismount()
			changed += 1
			continue
		for km: KMount in mounts:
			if not km.is_ridden():
				km.keeper = m
				if km.ride(m):
					changed += 1
					break
	return changed


func step(dt: float, sim_minutes: float) -> void:
	step_politics(sim_minutes)
	if not spawned or party == null:
		return
	party.call("step", dt, Vector3.ZERO)
	var climb_in: float = 0.0
	if Input.is_key_pressed(KEY_SPACE):
		climb_in += 14.0
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_C):
		climb_in -= 12.0
	for km: KMount in mounts:
		if km.is_ridden() and km.is_flying_mount() and absf(climb_in) > 0.01:
			km.adjust_flight_alt(climb_in * dt, dt)
		km.follow(dt)
	combat.call("step", dt)
	law_node.call("step", dt)
	captives.call("step", dt)
	if training != null:
		training.call("step", dt)


func update_game_camera(dt: float) -> void:
	if not spawned:
		return
	var rot_s: float = 1.65 * dt
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_LEFT):
		_cam_yaw += rot_s
	if Input.is_key_pressed(KEY_R) or Input.is_key_pressed(KEY_RIGHT):
		_cam_yaw -= rot_s
	if Input.is_key_pressed(KEY_UP):
		_cam_pitch = clampf(_cam_pitch + rot_s * 0.7, -1.25, -0.12)
	if Input.is_key_pressed(KEY_DOWN):
		_cam_pitch = clampf(_cam_pitch - rot_s * 0.7, -1.25, -0.12)
	_place_party_camera(1.0 - exp(-dt * 7.5))


func _place_party_camera(alpha: float) -> void:
	if party == null or party_cam == null:
		return
	var lead: Node3D = party.call("leader")
	if lead == null:
		return
	var target_focus: Vector3 = lead.global_position + Vector3(0.0, 1.35, 0.0)
	var offset := Vector3(
		sin(_cam_yaw) * cos(_cam_pitch) * _cam_dist,
		-sin(_cam_pitch) * _cam_dist,
		cos(_cam_yaw) * cos(_cam_pitch) * _cam_dist
	)
	party_cam.global_position = party_cam.global_position.lerp(target_focus + offset, clampf(alpha, 0.0, 1.0))
	party_cam.look_at(target_focus, Vector3.UP)


func handle_game_input(ev: InputEvent) -> bool:
	if not spawned or party == null or party_cam == null:
		return false
	if ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		if _rmb_down and not _rmb_dragged and mm.position.distance_to(_rmb_press_pos) > 5.0:
			_rmb_dragged = true
		if _orbiting or (_rmb_down and _rmb_dragged):
			_cam_yaw -= mm.relative.x * 0.005
			_cam_pitch = clampf(_cam_pitch - mm.relative.y * 0.005, -1.25, -0.12)
		return true
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_orbiting = mb.pressed
			return true
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_rmb_down = true
				_rmb_dragged = false
				_rmb_press_pos = mb.position
			else:
				var was_drag: bool = _rmb_dragged
				_rmb_down = false
				_rmb_dragged = false
				if not was_drag:
					var ro_r: Vector3 = party_cam.project_ray_origin(mb.position)
					var rd_r: Vector3 = party_cam.project_ray_normal(mb.position)
					if not bool(combat.call("click", ro_r, rd_r, true, mb.shift_pressed)):
						party.call("click", ro_r, rd_r, true, mb.shift_pressed, mb.ctrl_pressed)
			return true
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cam_dist = maxf(4.0, _cam_dist * 0.88)
			return true
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cam_dist = minf(65.0, _cam_dist * 1.12)
			return true
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var ro: Vector3 = party_cam.project_ray_origin(mb.position)
			var rd: Vector3 = party_cam.project_ray_normal(mb.position)
			if not bool(combat.call("click", ro, rd, false, mb.shift_pressed)):
				party.call("click", ro, rd, false, mb.shift_pressed, mb.ctrl_pressed)
			return true
	if ev is InputEventKey:
		var ke := ev as InputEventKey
		if not ke.pressed or ke.echo:
			return false
		match ke.keycode:
			KEY_M:
				if not ke.shift_pressed:
					return false               # (M is the region map's: krator/region_map.gd)
				toggle_mount_selected()
				return true
			KEY_I:
				hud.call("toggle_inventory")
				return true
			KEY_E:
				hud.call("toggle_equipment")
				return true
			KEY_K:
				if progress_panel != null:
					if progress_panel.visible:
						progress_panel.visible = false
					else:
						var ld_p: Node3D = party.call("leader")
						if ld_p != null:
							progress_panel.call("show_for", ld_p)
					return true
			KEY_TAB:
				var ms: Array = party.get("members")
				party.call("select_index", (ms.find(party.call("leader")) + 1) % maxi(1, ms.size()))
				return true
	return false


func get_state_snapshot() -> Dictionary:
	var mem_out: Array = []
	if party != null:
		for m_v: Variant in party.get("members") as Array:
			var m: Node3D = m_v
			mem_out.append({
				"id": str(m.get("pid")),
				"pos": m.position,
				"yaw": snappedf(float(m.get("yaw")), 0.0001),
				"mounted": m.get("mount") != null,
			})
	var mnt_out: Array = []
	for km: KMount in mounts:
		mnt_out.append(km.state())
	return {
		"members": mem_out,
		"mounts": mnt_out,
		"recruited": recruited_ids.duplicate(),
		"decree": governance.active_decree if governance != null else "",
		"unrest": snappedf(unrest, 0.0001),
	}


## THE REGION MAP'S CLICK in game mode (M: krator/region_map.gd): the selected, or everyone, sent to a spot of the site, as a right
## click on the ground there sends them. Returns what to tell
func map_go(xz: Vector2) -> String:
	if not spawned or party == null:
		return "There is no party yet"
	if (party.get("selected") as Array).is_empty():
		party.call("select_all")
	party.call("order_move", Vector3(xz.x, ground_height_at(xz.x, xz.y), xz.y))
	var lead: Node3D = party.call("leader")
	return "On the way, %.0f m" % Vector2(lead.global_position.x, lead.global_position.z).distance_to(xz)


## who the map's marker is: [where, heading]
func map_viewer() -> Array:
	var lead: Node3D = party.call("leader") if party != null else null
	if lead == null:
		return []
	return [Vector2(lead.global_position.x, lead.global_position.z), Vector2(sin(float(lead.get("yaw"))), cos(float(lead.get("yaw"))))]
