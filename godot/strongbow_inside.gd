extends "res://sanctum.gd"
## STRONGBOW ARCOLOGY INTERIOR — STANDALONE WALKABLE HOST (2026-12-30).
## Built on sanctum.gd & black_ninth.gd's proven grand-interior machinery:
##   - SbiPlan pure-data plan matching measured SHELL-AS-BUILT.md (scale K = 0.6919444)
##   - SbiMats Scrap Xanadu + Ancient + 800-year Burned Run PBR table + canonical Xanadui abugida signs
##   - bn_bounce.gd 6-GI VRAM cap active from day 1
##   - SbiDelve live weight-breaking floor crust (70 + inv.gross_kg() vs 95 kg span) & bad-air pocket
##   - Hour-driven frost-tide shader, morning 9-mirror sunbeam, afternoon west front sun, night flame lanterns
##   - Rope / ladder haul mechanics (`haul`, `haul_in`) for Burned Run shafts and Lobby stair gap
##
## Run standalone:
##   godot --path godot res://strongbow_inside.tscn -- [--zones=t3,burned] [--hour=9.5] [--no-gi] [--with-shell]

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const SbiDelve := preload("res://strongbow/inside/sbi_delve.gd")
const SbiFolk := preload("res://strongbow/inside/sbi_folk.gd")
const CliffLiftScript := preload("res://krator/cliff_lift.gd")
const Bounce := preload("res://black_ninth/bn_bounce.gd")
const Things := preload("res://sanctum/sn_things.gd")
const DIR := "res://strongbow/inside/"
const QUEST_GIHON_MESSENGER := "quest.gihon_messenger"

var delve: RefCounted = null           # SbiDelve live runtime controller
var haul_now := {}                     # active rope/ladder/fall ride
var dark := 0.0
var _dark_to := 0.0
var _lit_t := 0.0
var _lit_h := -1.0
var _near_t := 0.0
var _bounce: RefCounted = null         # bn_bounce.gd 6-GI cap
var _hand_lamp: OmniLight3D = null     # player's carried oil lantern / cold moonglass lamp in dark delves
var _batch_hand_lamp := false          # set per-shot in views.json for dark Burned Run / Crushed End delve views
var _cut_amb := 0.0                    # optional architectural cut ambient fill (only active for --shot-batch "cut" jobs)
var _cut_dir := 0.0                    # optional architectural cut key-light fill (only active for "cut" jobs)
var _cut_show: Array = []              # optional explicit zone list shown during architectural cut shots
var _cut_light: DirectionalLight3D = null
var standalone_lifts: Array = []


func _init() -> void:
	its_plan = SbiPlan
	Light.clear_of = 0.38 if KFxSwitch.on("bn_burnt") else 0.0
	its_builders = {}
	for id: String in SbiPlan.ORDER:
		var path := DIR + "sbi_z_%s.gd" % id
		if ResourceLoader.exists(path):
			its_builders[id] = path
	its_order = SbiPlan.ORDER
	its_layer = {}
	its_zone = load(DIR + "sbi_zone.gd")
	its_touch = load(DIR + "sbi_touch.gd")
	its_audio = load(DIR + "sbi_audio.gd")
	its_map = null
	its_name = "strongbow"
	its_caption = "STRONGBOW ARCOLOGY · Terrace Three & The Burned Run"
	its_pressure = 1.02
	sim_day = float(SbiPlan.DAY)
	sim_hour = SbiPlan.HOUR
	delve = SbiDelve.new()


func _ready() -> void:
	delve.call("setup", self)
	super._ready()
	_setup_hand_lamp()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--flag="):
			var fl := a.get_slice("=", 1).strip_edges()
			if fl == QUEST_GIHON_MESSENGER:
				set_gihon_messenger(true)
			elif fl != "":
				set_flag(fl, true)
	if "--with-shell" in OS.get_cmdline_user_args():
		_load_optional_shell()
	if not ("world" in self):
		_build_standalone_lifts()
		picker.add("lifts", _lift_offers)


## Opt-in quest flag controlling whether the player is treated as a messenger from Gihon (default false).
## Designed to be toggled by a future quest system or via `--flag=quest.gihon_messenger`.
func is_gihon_messenger() -> bool:
	return has(QUEST_GIHON_MESSENGER)


func set_gihon_messenger(enabled: bool) -> void:
	set_flag(QUEST_GIHON_MESSENGER, enabled)
	var inv: RefCounted = touch.get("inv") if touch != null else null
	if inv == null:
		return
	if enabled and not has("quest.gihon_messenger.delivered"):
		if int(inv.call("count", "sb_gihon_dispatch")) <= 0:
			inv.call("add", "sb_gihon_dispatch", 1)
	elif not enabled:
		inv.call("remove", "sb_gihon_dispatch", 99)


func _exit_tree() -> void:
	super._exit_tree()
	Light.clear_of = 0.0
	Things.data = Things.OURS
	Things.foliage = "l."


func _setup_hand_lamp() -> void:
	_hand_lamp = OmniLight3D.new()
	_hand_lamp.name = "PlayerHandLamp"
	_hand_lamp.omni_range = 13.5
	_hand_lamp.omni_attenuation = 1.45
	_hand_lamp.shadow_enabled = false
	_hand_lamp.light_cull_mask = 0xFFFFF
	_hand_lamp.light_energy = 0.0
	_hand_lamp.visible = false
	add_child(_hand_lamp)
	_cut_light = DirectionalLight3D.new()
	_cut_light.name = "CutPlanFillLight"
	_cut_light.light_color = Color(1.0, 0.96, 0.90)
	_cut_light.light_energy = 0.0
	_cut_light.shadow_enabled = false
	_cut_light.rotation_degrees = Vector3(-66.0, 28.0, 0.0)
	_cut_light.visible = false
	add_child(_cut_light)


## Optional `--with-shell` backdrop: loads Strongbow's measured design export behind the interior.
func _load_optional_shell() -> void:
	var glb_path := "res://data/xanadu/sfgtxw10kr-arcology/world.glb"
	if not ResourceLoader.exists(glb_path):
		return
	var packed: PackedScene = load(glb_path)
	if packed == null:
		return
	var root: Node3D = packed.instantiate() as Node3D
	if root == null:
		return
	root.name = "StrongbowShell"
	var k := SbiPlan.K_DEFAULT
	var lip_over_foot := 900.0 * k
	var dz := SbiPlan.FACE_OUT - 31.876 * k
	root.scale = Vector3(k, k, k)
	root.position = Vector3(0.0, lip_over_foot - 900.0 * k, dz + 31.876 * k)
	town_root.add_child(root)


func _build_sim() -> void:
	if _cli_day >= 0.0:
		sim_day = floorf(_cli_day)
	if _cli_hour >= 0.0:
		sim_hour = _cli_hour
	if not ResourceLoader.exists(DIR + "sbi_sim_layer.gd"):
		return
	var t := Time.get_ticks_msec()
	if sim == null:
		sim = (load(DIR + "sbi_sim_layer.gd") as GDScript).new()
		sim.name = "Sim"
		sim.call("setup_simulation", (load(DIR + "sbi_sim_plan.gd") as GDScript).call("make"), sim_day, sim_hour, null)
	if sim.get_parent() == null:
		add_child(sim)
	if enable_crowd and SbiFolk.pieces_present():
		crowd = KratorSimCrowd.new()
		crowd.name = "StrongbowInteriorCrowd"
		crowd.light_layers = 0xFFFFF
		crowd.set("spawn_specs", SbiFolk.spawn_specs_for(sim.get("citizens") as Array))
		crowd.set("external_sim_driven", true)
		crowd.set("spawn_batch_per_frame", 12)
		crowd.set("cull_dist", 125.0)
		town_root.add_child(crowd)
		if not _batch_jobs.is_empty() or _shot_path != "":
			crowd.flush_spawns()
	folk = SbiFolk.new()
	folk.name = "StrongbowInteriorFolk"
	add_child(folk)
	folk.call("setup", sim, self, crowd, 0xFFFFF)
	sim.set("folk_ref", folk)
	var eye_l := call("eye_at") as Vector3 if has_method("eye_at") else (cam.global_position if cam != null else Vector3.ZERO)
	folk.call("draw", 0.2, eye_l, _shown_at)
	print("STRONGBOW %d embodied residents in %d ms%s" % [(sim.get("citizens") as Array).size(), Time.get_ticks_msec() - t, " (MPFB2 + fallback)" if crowd != null else " (articulated Scrap-Xanadu figures)"])


func _speak(who: Dictionary) -> void:
	var c: Dictionary = who.get("c", {})
	var desc: Array = sim.call("describe", c) if sim != null else [str(who.get("says", "Resident")), ""]
	if touch != null and touch.get("rd") != null:
		(touch.get("rd") as Node).call("observe", str(desc[0]), str(desc[1]))
	else:
		toast(str(desc[0]), str(desc[1]), 5.5)


func open_strongbow_trade() -> bool:
	if "world" in self and get("world") != null and (get("world") as Node).has_method("open_nearest_town_trade"):
		return bool((get("world") as Node).call("open_nearest_town_trade", sim))
	if sim == null or not sim.has_method("shop_record"):
		return false
	var shop: Dictionary = sim.call("shop_record")
	if shop.is_empty():
		return false
	if _trade_win == null:
		_trade_layer = CanvasLayer.new()
		_trade_layer.layer = 20
		add_child(_trade_layer)
		_trade_win = TradeWindow.new()
		_trade_layer.add_child(_trade_win)
		_trade_win.connect("traded", func(kind: String, good: String, qty: float, _amt: int) -> void:
			if sim != null and sim.has_method("book_player_trade"):
				sim.call("book_player_trade", kind, good, qty))
	_trade_win.call("bind", sim.get("kmoney"), shop, sim.call("get_player_inv"), "player")
	_trade_win.visible = true
	var vp: Vector2 = get_viewport().get_visible_rect().size
	_trade_win.position = Vector2(maxf(12.0, (vp.x - 660.0) * 0.5), maxf(12.0, (vp.y - 460.0) * 0.5))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return true


## Build working Core Lift L1 (Lobby -> T1 Transfer Deck) & Lift L2 (T1 -> T3 Wedge 0 Apron) in standalone strongbow_inside.tscn!
func _build_standalone_lifts() -> void:
	if not zones.has("lobby") or not zones.has("t3") or town_root == null:
		return
	var mats_pbr := XaPbrMaterials.get_palette()
	var lob_o := (frames["lobby"] as Transform3D).origin
	var t3_o := (frames["t3"] as Transform3D).origin
	var y_t1 := 75.84
	var y_t2 := 118.74
	var y_t3 := t3_o.y

	# L1 inside the hollow Lobby Core (`lob_o`), open gate facing +Z straight out the Core Portal!
	var l1 := CliffLiftScript.new()
	l1.name = "Lift_L1"
	l1.position = Vector3(lob_o.x, lob_o.y, lob_o.z)
	town_root.add_child(l1)
	l1.setup({
		"id": "L1",
		"stops": [
			{"y": 0.0, "label": "Grand Lobby Core"},
			{"y": 28.9, "label": "Drum 6.1"},
			{"y": 51.7, "label": "Drum 6.0"},
			{"y": y_t1 - lob_o.y, "label": "Terrace One (T1 Transfer)"},
		],
		"deck_size": Vector3(3.8, 0.36, 3.8),
		"speed_mps": 16.0,
		"dwell_s": 4.0,
		"gate_side": 1,
		"shaft": true,
		"cage_h": 3.4,
	}, mats_pbr)
	standalone_lifts.append(l1)

	# L2 positioned just south of T3 Wedge 0 South Lift Apron (`r = 55.4 m` at `0.66 deg`), open gate facing -X onto T3!
	var w0_rad := deg_to_rad(SbiPlan.T3_WEDGE_0)
	var l2_xz := Vector2(t3_o.x, t3_o.z) + Vector2(cos(w0_rad), sin(w0_rad)) * 55.4
	var l2 := CliffLiftScript.new()
	l2.name = "Lift_L2"
	l2.position = Vector3(l2_xz.x, y_t1, l2_xz.y)
	l2.rotation.y = -PI * 0.5 - w0_rad
	town_root.add_child(l2)
	l2.setup({
		"id": "L2",
		"stops": [
			{"y": 0.0, "label": "Terrace One (T1 Transfer)"},
			{"y": y_t2 - y_t1, "label": "Terrace Two (T2)"},
			{"y": y_t3 - y_t1, "label": "Terrace Three (Rare Devisers)"},
		],
		"deck_size": Vector3(3.4, 0.36, 3.4),
		"speed_mps": 16.0,
		"dwell_s": 4.0,
		"gate_side": 1,
		"shaft": true,
		"cage_h": 3.4,
	}, mats_pbr)
	standalone_lifts.append(l2)

	# Walkable T1 Transfer Sky-Bridge connecting L1's T1 apron `(lob_o.x, y_t1, lob_o.z + 5.0)` straight to L2's T1 apron!
	var xfer := Node3D.new()
	xfer.name = "T1_TransferWalkway"
	town_root.add_child(xfer)
	var xbody := StaticBody3D.new()
	xbody.name = "T1_TransferCollider"
	xfer.add_child(xbody)
	var p_a := Vector3(lob_o.x, y_t1, lob_o.z + 4.8)
	var p_b := l2.transform * Vector3(0.0, 0.0, 4.6)
	var bridge_vec := p_b - p_a
	var bridge_len := Vector2(bridge_vec.x, bridge_vec.z).length() + 3.2
	var bridge_mid := (p_a + p_b) * 0.5 - Vector3(0.0, 0.18, 0.0)
	var bridge_yaw := atan2(bridge_vec.x, bridge_vec.z)
	var bm := BoxMesh.new()
	bm.size = Vector3(4.2, 0.36, bridge_len)
	var bmi := MeshInstance3D.new()
	bmi.mesh = bm
	bmi.material_override = mats_pbr.get("flagstone") as Material
	bmi.position = bridge_mid
	bmi.rotation.y = bridge_yaw
	xfer.add_child(bmi)
	var bcs := CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	bsh.size = bm.size
	bcs.shape = bsh
	bcs.position = bridge_mid
	bcs.rotation.y = bridge_yaw
	xbody.add_child(bcs)
	for sx: float in [-2.0, 2.0]:
		var rm := BoxMesh.new()
		rm.size = Vector3(0.14, 1.08, bridge_len - 3.6)
		var rmi := MeshInstance3D.new()
		rmi.mesh = rm
		rmi.material_override = mats_pbr.get("bronze_trim") as Material
		var off_x := Vector3(cos(bridge_yaw) * sx, 0.72, -sin(bridge_yaw) * sx)
		rmi.position = bridge_mid + off_x
		rmi.rotation.y = bridge_yaw
		xfer.add_child(rmi)
		var rcs := CollisionShape3D.new()
		var rsh := BoxShape3D.new()
		rsh.size = rm.size
		rcs.shape = rsh
		rcs.position = rmi.position
		rcs.rotation.y = bridge_yaw
		xbody.add_child(rcs)


func _lift_offers(_c: Dictionary) -> Array:
	var out: Array = []
	if cam == null:
		return out
	var eye_w := cam.global_position
	var fwd_w := -cam.global_transform.basis.z
	for l_v: Variant in standalone_lifts:
		var l := l_v as Node3D
		if l == null or not is_instance_valid(l):
			continue
		var off: Dictionary = l.call("offer_interact", eye_w, fwd_w)
		if not off.is_empty():
			var l_ref := l
			out.append(KInteract.cand("use", float(off.get("dist", 1.5)) * 0.4, str(off["prompt"]), str(off["sub"]), func(_ctx: Variant = null) -> bool:
				var res: Dictionary = l_ref.call("try_interact", cam.global_position, -cam.global_transform.basis.z)
				if bool(res.get("ok", false)):
					toast(str(res.get("title", "Cliff Lift")), str(res.get("body", "")), 4.0)
					return true
				return false, {"hl": "lift/" + str(l.name)}))
	return out


## Xanadu celebrates vermilion & maroon: never strip red from Strongbow's props!
func _lawful(_n: Node3D) -> void:
	pass


func _hour_for(_sp: Dictionary) -> float:
	return sim_hour


func day_k(h := -1.0) -> float:
	var t := sim_hour if h < 0.0 else h
	return smoothstep(5.4, 7.2, t) * (1.0 - smoothstep(17.8, 19.4, t))


func _tick_clock(dt: float) -> void:
	_lit_t -= dt
	if _lit_t > 0.0 and absf(sim_hour - _lit_h) < 0.02:
		return
	_lit_t = 0.25
	_lit_h = sim_hour
	var d := day_k()
	SbiMats.update_hour(sim_hour, has("mirror.tenth"))
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			(zones[id] as Node3D).call("at_hour", d, sim_hour)
	if sky != null and sky.env != null and sky.env.background_mode == Environment.BG_SKY:
		if _cli_hour < 0.0:
			sky.hour = sim_hour
			sky._update()
		# True night discipline: when sun is down (d -> 0), drop exterior sky ambient & sun cleanly so flame lanterns lead!
		sky.env.ambient_light_energy = lerpf(0.05, 0.78, d)
		if sky.sun != null:
			sky.sun.visible = (d > 0.05) and (active == "t3" or active == "lobby")
		if sky.shine != null:
			sky.shine.visible = false


func _enter(id: String, now := false) -> void:
	super._enter(id, now)
	_lit_t = 0.0


func _show_neighbours(_y: float) -> void:
	if active == "" or not zones.has(active):
		for l_v: Variant in standalone_lifts:
			if l_v is Node3D and is_instance_valid(l_v) and bool((l_v as Node3D).call("is_world_point_in_car", cam.global_position - Vector3(0, 1.0, 0), 1.5)):
				for zn_id: String in ["lobby", "t3"]:
					if zones.has(zn_id):
						(zones[zn_id] as Node3D).visible = true
		return
	if not _cut.is_empty() and not _cut_show.is_empty():
		for o: String in zones:
			var zn: Node3D = zones[o]
			var on := o in _cut_show
			if zn.visible != on:
				zn.visible = on
				if on:
					_sort = SORT_AFTER
					_lit_t = 0.0
		return
	var own: Node3D = zones[active]
	var sees: Array = (own.get("spec") as Dictionary).get("sees", [])
	var eye: Vector3 = _cut["at"] if not _cut.is_empty() else cam.global_position
	for o: String in zones:
		var zn: Node3D = zones[o]
		var on := o == active
		if not on:
			var j := SbiPlan.joint(active, o)
			if j.is_empty():
				on = o in sees
			else:
				var r := float(j[2]) + (2.0 if zn.visible else 0.0)
				for p: Vector3 in j[3]:
					on = on or eye.distance_squared_to(p) < r * r
		if zn.visible != on:
			zn.visible = on
			if on:
				_sort = SORT_AFTER
				_lit_t = 0.0


# ------------------------------------------------------------------ rope / ladder / fall haul
func haul(path: PackedVector3Array, secs: float, o := {}) -> void:
	if not haul_now.is_empty() or path.size() < 2 or not walk_mode:
		return
	var L := PackedFloat32Array([0.0])
	for j in range(1, path.size()):
		L.append(L[j - 1] + path[j].distance_to(path[j - 1]))
	if touch != null and not bool(touch.get("acting")):
		(touch.get("rd") as Object).call("close")
	haul_now = {"path": path, "L": L, "secs": maxf(secs, 0.05), "t": 0.0, "half": false}.merged(o, true)
	walker.velocity = Vector3.ZERO


func haul_in(zone: String, path: Array, secs: float, o := {}) -> void:
	var w := PackedVector3Array()
	for p: Vector3 in path:
		w.append(_to_world(zone, p))
	if o.has("look"):
		o["look"] = _to_world(zone, o["look"])
	haul(w, secs, o)


func _tick_haul(dt: float) -> void:
	var h := haul_now
	h["t"] = float(h["t"]) + dt
	var t := clampf(float(h["t"]) / float(h["secs"]), 0.0, 1.0)
	var s := t * t if bool(h.get("fall", false)) else smoothstep(0.0, 1.0, t)
	var L: PackedFloat32Array = h["L"]
	var P: PackedVector3Array = h["path"]
	var at := s * L[L.size() - 1]
	var j := 1
	while j < L.size() - 1 and L[j] < at:
		j += 1
	var u := inverse_lerp(L[j - 1], L[j], at) if L[j] > L[j - 1] else 1.0
	walker.global_position = P[j - 1].lerp(P[j], clampf(u, 0.0, 1.0))
	walker.velocity = Vector3.ZERO
	if h.has("look"):
		var d := (h["look"] as Vector3) - (walker.global_position + Vector3(0, 1.62, 0))
		yaw = lerp_angle(yaw, atan2(-d.x, -d.z), clampf(dt * 3.0, 0.0, 1.0))
		pitch = lerpf(pitch, clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2), clampf(dt * 3.0, 0.0, 1.0))
	if h.has("dark"):
		_dark_to = float(h["dark"]) * smoothstep(0.35, 0.75, t)
	if t >= 0.5 and not bool(h["half"]):
		h["half"] = true
		if h.has("mid") and (h["mid"] as Callable).is_valid():
			(h["mid"] as Callable).call()
	if t >= 1.0:
		haul_now = {}
		_dark_to = 0.0
		safe = walker.global_position
		if h.has("then") and (h["then"] as Callable).is_valid():
			(h["then"] as Callable).call()


func _physics_process(dt: float) -> void:
	if haul_now.is_empty():
		super._physics_process(dt)
		if delve != null and walk_mode and active != "" and _batch_jobs.is_empty():
			delve.call("step", dt, active, walker.global_position)
		return
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			for c: Callable in (z.get("pticks") as Array):
				c.call(dt)
	_tick_haul(dt)
	cam.global_position = walker.global_position + Vector3(0, 1.62, 0)


func _process(dt: float) -> void:
	_tick_clock(dt)
	_near_t -= dt
	if active != "" and (_near_t <= 0.0 or not _batch_jobs.is_empty()):
		_near_t = 0.2
		_show_neighbours(cam.global_position.y)
	super._process(dt)
	if not _cut.is_empty() and _cut_amb > 0.0 and sky != null and sky.env != null:
		sky.env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		sky.env.ambient_light_color = Color(0.88, 0.85, 0.80)
		sky.env.ambient_light_energy = _cut_amb
		if _cut_light != null:
			_cut_light.visible = _cut_dir > 0.001
			_cut_light.light_energy = _cut_dir
	elif _cut_light != null and _cut_light.visible:
		_cut_light.visible = false
	# bn_bounce.gd 6-GI VRAM cap active from day 1!
	if active != "" and KFxSwitch.on("bn_boxes"):
		if _bounce == null:
			_bounce = Bounce.new(zones, rooms)
		_bounce.call("tick", cam.global_position, -cam.global_basis.z, active)
	_tick_hand_lamp()


func _tick_hand_lamp() -> void:
	if _hand_lamp == null or cam == null:
		return
	if not _cut.is_empty():
		_hand_lamp.visible = false
		return
	var in_dark := ((active == "burned" or active == "terminus") and _batch_jobs.is_empty()) or _batch_hand_lamp
	_hand_lamp.visible = in_dark
	if not in_dark:
		return
	_hand_lamp.global_position = cam.global_position + cam.global_basis.x * 0.35 - Vector3(0, 0.22, 0) - cam.global_basis.z * 0.45
	var cold := delve != null and bool(delve.call("using_cold_lamp"))
	var fk := float(delve.get("lamp_flame_k")) if delve != null else 1.0
	if cold:
		_hand_lamp.light_color = Color(0.68, 0.90, 1.0)
		_hand_lamp.light_energy = 1.9
	else:
		var flick := 1.0 if _batch_hand_lamp else (0.92 + 0.08 * sin(float(Time.get_ticks_msec()) * 0.014))
		_hand_lamp.light_color = Color(1.0, 0.68, 0.32).lerp(Color(0.45, 0.56, 0.85), clampf(1.0 - fk, 0.0, 0.75))
		_hand_lamp.omni_range = 22.0 if _batch_hand_lamp else 14.0
		_hand_lamp.light_energy = (4.2 if _batch_hand_lamp else 1.85) * fk * flick


func _tick_body(dt: float) -> void:
	super._tick_body(dt)
	dark = move_toward(dark, _dark_to, dt * 1.8)
	if _view != null and dark > 0.004:
		_view.set_shader_parameter("fade", maxf(dark, 0.0))
		_view_rect.visible = true


func _tick_prompt(dt: float) -> void:
	if hud == null or touch == null:
		return
	hud.set("suppressed", not _batch_jobs.is_empty() or _shot_path != "")
	ctx_now = KInteract.ctx(cam.global_position - Vector3(0, 1.62, 0), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
	touch.call("step", dt, ctx_now, walk_mode and not _ride.has("t") and haul_now.is_empty(), hud)


func _on_batch_hook(j: Dictionary) -> void:
	var zid := str(j.get("zone", ""))
	if zid != "" and frames.has(zid) and not bool(j.get("_world_xf", false)):
		var f: Transform3D = frames[zid]
		if j.has("eye"):
			var e: Array = j["eye"]
			var ew := f * Vector3(float(e[0]), float(e[1]), float(e[2]))
			j["eye"] = [ew.x, ew.y, ew.z]
		if j.has("at"):
			var a: Array = j["at"]
			var aw := f * Vector3(float(a[0]), float(a[1]), float(a[2]))
			j["at"] = [aw.x, aw.y, aw.z]
		j["_world_xf"] = true
	_batch_hand_lamp = bool(j.get("hand_lamp", false))
	_cut_amb = float(j.get("cut_amb", 0.0)) if j.has("cut") else 0.0
	_cut_dir = float(j.get("cut_dir", 0.0)) if j.has("cut") else 0.0
	_cut_show = Array(j.get("show", [])) if j.has("cut") else []
	if j.has("hour"):
		sim_hour = float(j["hour"])
		_cli_hour = -1.0
	for d: String in (j.get("do", []) as Array):
		if not has_method("do_" + d.get_slice("=", 0)):
			set_flag(d)
	super._on_batch_hook(j)
	if zid != "" and zones.has(zid):
		_enter(zid, true)
	for _i in 3:
		_lit_t = 0.0
		_tick_clock(0.0)
	if j.has("hour") and sky != null:
		sky.hour = float(j["hour"])
		sky._update()
		var dk := day_k(float(j["hour"]))
		if sky.env != null and sky.env.background_mode == Environment.BG_SKY:
			sky.env.ambient_light_energy = lerpf(0.05, 0.78, dk)
			if sky.sun != null:
				sky.sun.visible = (dk > 0.05) and (zid == "t3" or zid == "lobby")
			if sky.shine != null:
				sky.shine.visible = false
	_tick_hand_lamp()
