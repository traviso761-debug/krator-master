class_name MavsRefugePartyMode
extends Node3D
## High Council Governance (`KSimWorldPolities` + `KSimGovernance`), Word-of-Mouth `KNews`,
## Confederacy `KCrime` Law, and `KGameMode` (`F9`) Party + Beast Rider Mount Riding (`KMount`)
## for Godot-Native Mav's Refuge (`Maabin Erepyuj`).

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
	"br_loyalist_land_crab",
]

var layout: MavsRefugeLayout = null
var terrain_trees: MavsRefugeTerrainTrees = null
var arch_builder: MavsRefugeArchBuilder = null
var sim_layer: MavsRefugeSimLayer = null
var fauna_stations: MavsRefugeFaunaStations = null

# Society & Politics (`Xanadu 04` stack)
var polities: KSimWorldPolities = null
var governance: KSimGovernance = null
var news: RefCounted = null
var crime: RefCounted = null
var unrest_bowl: RefCounted = null
var unrest: float = 0.06
var _last_gov_day: int = -1
var _last_unrest_hour: int = -1

# Party, Combat, Training, Progress & Riding (`Xanadu 06` stack)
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

var _cam_yaw: float = 0.45
var _cam_pitch: float = -0.46
var _cam_dist: float = 12.5
var _orbiting: bool = false
var _rmb_down: bool = false
var _rmb_dragged: bool = false
var _rmb_press_pos: Vector2 = Vector2.ZERO
var _mount_seq: int = 0
var _pc_presets_by_id: Dictionary = {}


func setup_all(
	p_layout: MavsRefugeLayout,
	p_sim: MavsRefugeSimLayer,
	p_fauna: MavsRefugeFaunaStations
) -> void:
	layout = p_layout
	sim_layer = p_sim
	fauna_stations = p_fauna

	_init_polities_news_and_crime()
	_init_party_and_mounts()


# ---------------------------------------------------------------------------
# 1. Quetzal High Council Polities, `KNews` Propagation & `KCrime` Law
# ---------------------------------------------------------------------------
func _init_polities_news_and_crime() -> void:
	polities = KSimWorldPolities.build_canonical_world()
	governance = KSimWorldPolities.register_mavs_refuge(polities)

	news = KNewsScript.new()
	news.call("load_data")

	var n0: String = str(news.call("add", {
		"kind": "council",
		"about": "mavs_refuge",
		"where": "mavs_refuge",
		"born": 0.0,
		"weight": 0.85,
		"tone": 0.65,
		"official": true,
		"topic": "council_peace",
		"text": "The Quetzal High Council renews the Peace of the Boughs across all twelve Beast Rider clans.",
	}))
	var n1: String = str(news.call("add", {
		"kind": "treaty",
		"about": "yuni_geomancers",
		"where": "yuni_oil_mavs",
		"born": 10.0,
		"weight": 0.75,
		"tone": 0.40,
		"official": true,
		"topic": "oil_lease_iv",
		"text": "Yuni Oil Lease IV remits its 10% lamp-kerosene royalty to the Confederacy treasury while keeping dynamos outside the sacred trees.",
	}))
	var n2: String = str(news.call("add", {
		"kind": "frontier",
		"about": "shell_goto_tribes",
		"where": "west_cataract",
		"born": 25.0,
		"weight": 0.70,
		"tone": -0.60,
		"urgent": true,
		"topic": "shell_goto_watch",
		"text": "Wingclaw scouts sighted Shell and Goto outriders beyond the West Cataract gorge.",
	}))

	var n3: String = str(news.call("add", {
		"kind": "trade",
		"about": "mavs_refuge",
		"where": "coterie_quay",
		"born": 15.0,
		"weight": 0.80,
		"tone": 0.55,
		"official": true,
		"topic": "coterie_canoe_port",
		"text": "Mav's Coterie Quay lands fresh Béesh Baatar river-catch while assimilated Quetzal-Izani orchardists send fruit up to the Crown Market.",
	}))

	# Seed initial holders & propagate across Council Elders, Coterie Leaders and Gate Wardens
	news.call("learn", "named_queen_regent", n0, 30.0)
	news.call("learn", "named_yuni_factor", n1, 30.0)
	news.call("learn", "named_wing_marshal", n2, 30.0)
	news.call("learn", "named_quay_harbormaster", n3, 30.0)
	news.call("learn", "named_coterie_headwoman", n3, 30.0)
	news.call("exchange", "named_queen_regent", "named_elder_quetzal", 35.0, 2)
	news.call("exchange", "named_yuni_factor", "named_gate_warden_0", 35.0, 2)

	# Canonical `KCrime` without overriding `params.json`'s `35 m` arrest reach (`godot-crime-reach`)!
	crime = KCrimeScript.new(20261205, {})
	unrest_bowl = KUnrestScript.new()
	unrest_bowl.set("pushback", 1.35)
	unrest_bowl.set("goodwill", 0.18)

	if sim_layer != null:
		sim_layer.party_mode_ref = self
		if not sim_layer.royalty_remitted.is_connected(_on_oil_royalty):
			sim_layer.royalty_remitted.connect(_on_oil_royalty)
		if not sim_layer.container_theft_attempted.is_connected(_on_container_theft):
			sim_layer.container_theft_attempted.connect(_on_container_theft)


func _on_oil_royalty(amount_talents: float, _oil_kg: float) -> void:
	if polities == null or not polities.factions.has("yuni_geomancers") or not polities.factions.has("mavs_refuge"):
		return
	var yuni_f: KSimFaction = polities.factions["yuni_geomancers"]
	var mavs_f: KSimFaction = polities.factions["mavs_refuge"]
	var pay_t: float = minf(yuni_f.treasury_talents * 0.05, amount_talents)
	if pay_t > 0.001:
		KSimFaction.transfer_talents(yuni_f, mavs_f, pay_t, "oil_lease_iv_royalty", maxi(0, _last_gov_day), 0.25)


func _on_container_theft(_hold_id: String, good: String, _kg: float, pos: Vector3) -> void:
	if crime == null or sim_layer == null:
		return
	var witnesses: int = 0
	var guards: int = 0
	for nd: Dictionary in sim_layer.named_npcs:
		if bool(nd["outdoor"]) and (nd["pos"] as Vector3).distance_to(pos) < 28.0:
			witnesses += 1
			if str(nd.get("tier", "")) in ["cataphract", "lancer", "noble"]:
				guards += 1
	for ci_w: int in range(0, sim_layer.citizens.size(), 8):
		var c: Dictionary = sim_layer.citizens[ci_w]
		if bool(c["outdoor"]) and (c["pos"] as Vector3).distance_to(pos) < 24.0:
			witnesses += 1
	var hr_now: float = fposmod(sim_layer.clock_min / 60.0, 24.0)
	var seen_p: float = float(crime.call("seen_odds", witnesses, guards, hr_now))
	var seen: bool = witnesses > 0 and seen_p >= 0.30
	crime.call("offence", "theft", "player", "mavs_refuge", seen, sim_layer.clock_min, 1)
	if seen and news != null:
		var nid: String = str(news.call("add", {
			"kind": "crime",
			"about": "player",
			"where": "mavs_refuge",
			"born": sim_layer.clock_min,
			"weight": 0.65,
			"tone": -0.50,
			"urgent": true,
			"topic": "theft_" + good,
			"text": "Confederacy wardens raised the horn after %s was pilfered from a storehouse chest!" % good.replace("_", " "),
		}))
		news.call("learn", "named_gate_warden_0", nid, sim_layer.clock_min)


func step_politics(sim_minutes: float) -> void:
	var hour_i: int = int(floorf(sim_minutes / 60.0))
	if hour_i > _last_unrest_hour and unrest_bowl != null:
		_last_unrest_hour = hour_i
		if sim_layer != null:
			var grain_p: float = sim_layer.get_unit_price("grain")
			if grain_p > 0.56:
				unrest_bowl.call("press", "dear:grain", (grain_p - 0.52) * 0.45, "grain dear in the Crown Market", "relief")
			else:
				unrest_bowl.call("lift", "dear:grain")
		if governance != null and governance.get("tribute_rate") != null and float(governance.get("tribute_rate")) > 0.14:
			unrest_bowl.call("press", "tax:tribute", (float(governance.get("tribute_rate")) - 0.12) * 0.8, "heavy clan tribute levy", "pay")
		else:
			unrest_bowl.call("lift", "tax:tribute")
		unrest_bowl.call("step", 60.0, sim_minutes)
		for ev_u: Variant in unrest_bowl.call("take_events") as Array:
			if ev_u is Dictionary and news != null:
				var eu: Dictionary = ev_u
				var nid_u: String = str(news.call("add", {
					"kind": "politics",
					"about": "mavs_refuge",
					"where": "mavs_refuge",
					"born": sim_minutes,
					"weight": 0.72,
					"tone": -0.35 if str(eu.get("kind", "")) == "stage" else 0.35,
					"topic": "unrest_" + str(unrest_bowl.call("stage")),
					"text": "Public Canopy Auditorium Moot: Confederacy mood shifts to '%s'." % str(unrest_bowl.call("stage")),
				}))
				news.call("learn", "named_queen_regent", nid_u, sim_minutes)
		unrest = clampf(0.04 + float(unrest_bowl.call("level")) * 0.85, 0.01, 0.95)

	var day_i: int = int(floorf(sim_minutes / 1440.0))
	if day_i > _last_gov_day and polities != null:
		_last_gov_day = day_i
		polities.step_world_day(day_i)
		if news != null and sim_layer != null and sim_layer.named_npcs.size() >= 4:
			var a_id: String = str(sim_layer.named_npcs[day_i % sim_layer.named_npcs.size()]["id"])
			var b_id: String = str(sim_layer.named_npcs[(day_i * 5 + 3) % sim_layer.named_npcs.size()]["id"])
			news.call("exchange", a_id, b_id, sim_minutes, 2)


# ---------------------------------------------------------------------------
# 2. `KParty`, Recruitable Beast Rider PCs & Beast Mounts (`KMount`)
# ---------------------------------------------------------------------------
func ground_height_at(x: float, z: float) -> float:
	if terrain_trees != null and layout != null:
		return terrain_trees.height_at(layout, x, z)
	if layout == null:
		return 0.0
	return layout.terrain_h(x, z)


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
	party.name = "MavsRefugeParty"
	party.set_meta("stepped_by_host", true)
	party.set("ground_y", Callable(self, "ground_height_at"))
	add_child(party)

	KCombatUses.ensure_items()

	# Spawn at the South-Root Mount Yard (`(65, y, 442)`), facing North toward `Béesh Baatar` & the Great Hypertrees!
	var start_xz := Vector2(65.0, 442.0)
	var start_y: float = ground_height_at(start_xz.x, start_xz.y)

	var starter_presets: Array[Dictionary] = []
	var active_p: Dictionary = PlayerAvatar.get_active_preset()
	if active_p.is_empty():
		active_p = PlayerAvatar.roll_random_preset(60211, "beast_riders", "female", "mr_rider_captain")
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

	# Canonical `KTraining` stations at South-Root Mount Yard + `KProgressPanel` (`[K]` key)!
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
		var tx: float = 54.0 + float(ti_s) * 5.2
		var tz: float = 434.0
		training.call("add", sid, Vector3(tx, ground_height_at(tx, tz), tz), 0.0, false)

	progress_panel = KProgressPanelScript.new()
	progress_panel.name = "ProgressPanel"
	hud.add_child(progress_panel)

	# Provide ready Beast Rider flying & ground steeds (`br_quetzalcoatlus`, `br_ridge_raptor` & `br_staghorn_beetle`) at the South-Root Mount Yard!
	hire_beast_mount("br_quetzalcoatlus", false)
	hire_beast_mount("br_ridge_raptor", false)
	hire_beast_mount("br_staghorn_beetle", false)

	spawned = true
	_place_party_camera(1.0)


func recruit_companion(pc_id: String) -> Dictionary:
	if party == null or not _pc_presets_by_id.has(pc_id):
		return {"ok": false, "reason": "Unknown companion"}
	if recruited_ids.has(pc_id):
		return {"ok": false, "reason": "Already in party"}
	var lead: Node3D = party.call("leader")
	var base_p: Vector3 = lead.position if lead != null else Vector3(65.0, ground_height_at(65.0, 442.0), 442.0)
	var pos := Vector3(base_p.x + 2.2, ground_height_at(base_p.x + 2.2, base_p.z + 1.4), base_p.z + 1.4)
	var m: Node3D = party.call("add_member", _pc_presets_by_id[pc_id], pos, PI)
	if m == null:
		return {"ok": false, "reason": "Spawn failed"}
	recruited_ids.append(pc_id)
	return {"ok": true, "id": pc_id, "member": m}


func hire_beast_mount(species: String, ride_immediately: bool = true) -> KMount:
	if party == null or fauna_stations == null or fauna_stations.spawner == null:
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

	var km_new: KMount = KMount.make(fauna_stations.spawner, species, Callable(self, "ground_height_at"), party)
	if km_new == null:
		return null
	_mount_seq += 1
	km_new.id = "mr_mount_%d" % _mount_seq
	km_new.hired = true
	km_new.from_town = "mavs_refuge"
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
	var desired: Vector3 = target_focus + offset
	party_cam.global_position = party_cam.global_position.lerp(desired, clampf(alpha, 0.0, 1.0))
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
			KEY_G:
				if _try_use_nearest_lift_for_party():
					return true
			KEY_H:
				# Recruit Landcrab Trapper if not yet in party, else hire a Threehorn Tricorn!
				if not recruited_ids.has("pc_landcrab_trapper"):
					recruit_companion("pc_landcrab_trapper")
				else:
					hire_beast_mount("br_threehorn_tricorn", true)
				return true
			KEY_TAB:
				var ms: Array = party.get("members")
				party.call("select_index", (ms.find(party.call("leader")) + 1) % maxi(1, ms.size()))
				return true
	return false


## Deterministic state snapshot for `KGameMode.digest(game_state())` double-toggle invariance test!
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


func _try_use_nearest_lift_for_party() -> bool:
	if arch_builder == null or party == null:
		return false
	var ld: Node3D = party.call("leader")
	if ld == null:
		return false
	var ppos: Vector3 = ld.global_position
	var best_li: int = -1
	var best_d: float = 10.0
	for li: int in range(arch_builder.lifts_runtime.size()):
		var lr: Dictionary = arch_builder.lifts_runtime[li]
		var d_xz: float = Vector2(ppos.x - float(lr["x"]), ppos.z - float(lr["z"])).length()
		if d_xz < best_d:
			best_d = d_xz
			best_li = li
	if best_li < 0:
		return false
	var lr_use: Dictionary = arch_builder.lifts_runtime[best_li]
	var stops: Array = lr_use["stops"]
	var cage_dy: float = absf(float(lr_use["cur_y"]) - ppos.y)
	if cage_dy > 2.8:
		var best_si: int = 0
		var bdy: float = 1e9
		for si: int in range(stops.size()):
			var dy_s: float = absf(float((stops[si] as Dictionary)["y"]) - ppos.y)
			if dy_s < bdy:
				bdy = dy_s
				best_si = si
		lr_use["target_idx"] = best_si
	else:
		var go_up: bool = ppos.y < float(lr_use["y0"]) + 8.0
		var dest_idx: int = (stops.size() - 1) if go_up else 0
		var idx_m: int = 0
		for m_v: Variant in party.get("members") as Array:
			var m_n: Node3D = m_v
			if m_n != null and m_n.get("mount") == null:
				m_n.global_position = Vector3(float(lr_use["x"]) + float((idx_m % 2) - 0.5) * 1.1, float(lr_use["cur_y"]) + 0.15, float(lr_use["z"]) + float(idx_m / 2 - 0.5) * 1.1)
				idx_m += 1
		lr_use["target_idx"] = dest_idx
	lr_use["state"] = "moving"
	lr_use["dwell_t"] = 0.0
	lr_use["player_dispatch"] = true
	return true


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
