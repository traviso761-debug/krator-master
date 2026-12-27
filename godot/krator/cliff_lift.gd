extends Node3D
## Reusable Multi-Stop Girder Cliff-Lift Controller (`godot/krator/cliff_lift.gd`).
## Used by Strongbow (R2) and Ledge (R4).
## Runs an `AnimatableBody3D` (`sync_to_physics = true`) lift car along vertical girder rails
## with world-PBR materials, automatic sliding gates during DWELL, textured landing aprons,
## volumetric `BoxShape3D` colliders (0 trimesh, 0 Label3D), and vertical walker carry.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")

@export var auto_step := true

var lift_id := "L1"
var stops: Array = []          # [{"y": float, "pos": Vector3, "label": String}]
var deck_size := Vector3(6.4, 0.36, 5.6)
var speed_mps := 14.0
var dwell_s := 3.5
var gate_side := 1             # +1 = +Z open side, -1 = -Z open side
var cage_h := 3.70             # the car's corner posts (its canopy 0.4 m over them)

var car: AnimatableBody3D = null
var gate_node: Node3D = null
var shaft_root: Node3D = null

var _stop_idx := 0
var _target_idx := 1
var _dir := 1
var _state := "DWELL"          # "DWELL" | "MOVE"
var _dwell_left := 1.2
var _car_y := 0.0
var _mats: Dictionary = {}


func _mat(key: String, fallback: String = "ancient_white") -> Material:
	if _mats.has(key) and _mats[key] != null:
		return _mats[key] as Material
	if _mats.has(fallback) and _mats[fallback] != null:
		return _mats[fallback] as Material
	return null


func _add_box_mesh(parent: Node3D, nm: String, pos: Vector3, sz: Vector3, m: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_box_col(body: PhysicsBody3D, pos: Vector3, sz: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	cs.shape = bs
	cs.position = pos
	body.add_child(cs)


func setup(cfg: Dictionary, p_mats: Dictionary = {}) -> void:
	_mats = p_mats if not p_mats.is_empty() else XaPbrMaterials.get_palette()
	lift_id = str(cfg.get("id", "L1"))
	deck_size = cfg.get("deck_size", Vector3(6.4, 0.36, 5.6))
	speed_mps = maxf(2.0, float(cfg.get("speed_mps", 14.0)))
	dwell_s = maxf(0.4, float(cfg.get("dwell_s", 3.5)))
	gate_side = int(cfg.get("gate_side", 1))
	_dwell_left = float(cfg.get("initial_dwell_s", 0.6))
	cage_h = maxf(2.2, float(cfg.get("cage_h", 3.70)))

	var raw_stops: Array = cfg.get("stops", []) as Array
	stops.clear()
	for s_v: Variant in raw_stops:
		var sd: Dictionary = s_v
		stops.append({
			"y": float(sd.get("y", 0.0)),
			"pos": sd.get("pos", Vector3(0.0, float(sd.get("y", 0.0)), 0.0)),
			"label": str(sd.get("label", "")),
		})
	stops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))
	if stops.is_empty():
		return

	var min_y := float((stops[0] as Dictionary)["y"])
	var max_y := float((stops[stops.size() - 1] as Dictionary)["y"])
	_stop_idx = clampi(int(cfg.get("start_stop", 0)), 0, stops.size() - 1)
	_target_idx = 1 if (_stop_idx == 0 and stops.size() > 1) else maxi(0, _stop_idx - 1)
	_dir = 1 if _target_idx > _stop_idx else -1
	_car_y = float((stops[_stop_idx] as Dictionary)["y"])
	_state = "DWELL"

	if bool(cfg.get("shaft", true)):     # false: the car runs in a frame that already stands, to landings already there
		_build_shaft(min_y, max_y)
	_build_car()
	car.position = Vector3(0.0, _car_y, 0.0)


func _build_shaft(min_y: float, max_y: float) -> void:
	shaft_root = Node3D.new()
	shaft_root.name = "%s_Shaft" % lift_id
	add_child(shaft_root)

	var body := StaticBody3D.new()
	body.name = "%s_ShaftColliders" % lift_id
	shaft_root.add_child(body)

	var m_girder := _mat("bronze_trim")
	var m_rail := _mat("ancient_white")
	var m_apron := _mat("slate_wall")
	var m_trim := _mat("gold_trim")

	var hw := deck_size.x * 0.5 + 0.55
	var hd := deck_size.z * 0.5 + 0.55
	var total_h := maxf(8.0, (max_y - min_y) + 12.0)
	var mid_y := (min_y + max_y) * 0.5 + 2.0

	# 4 vertical corner guide towers running top to bottom
	for sx: float in [-hw, hw]:
		for sz: float in [-hd, hd]:
			_add_box_mesh(shaft_root, "Rail_%.0f_%.0f" % [sx, sz], Vector3(sx, mid_y, sz), Vector3(0.46, total_h, 0.46), m_girder)
			_add_box_col(body, Vector3(sx, mid_y, sz), Vector3(0.46, total_h, 0.46))

	# Horizontal cross-ties every 12 m along non-boarding sides
	var y_br := min_y + 4.0
	var bi := 0
	while y_br < max_y + 6.5:
		_add_box_mesh(shaft_root, "TieW_%d" % bi, Vector3(-hw, y_br, 0.0), Vector3(0.28, 0.34, hd * 2.0), m_rail)
		_add_box_mesh(shaft_root, "TieE_%d" % bi, Vector3(hw, y_br, 0.0), Vector3(0.28, 0.34, hd * 2.0), m_rail)
		var back_z := -hd * float(gate_side)
		_add_box_mesh(shaft_root, "TieBack_%d" % bi, Vector3(0.0, y_br, back_z), Vector3(hw * 2.0, 0.34, 0.28), m_rail)
		y_br += 12.0
		bi += 1

	# Top winch crosshead crown
	var top_y := max_y + 6.8
	_add_box_mesh(shaft_root, "CrownBeam", Vector3(0.0, top_y, 0.0), Vector3(hw * 2.2, 0.95, hd * 2.2), m_girder)
	_add_box_mesh(shaft_root, "WinchHouse", Vector3(0.0, top_y + 1.15, 0.0), Vector3(3.4, 1.4, 3.0), m_trim)

	# Solid PBR landing apron at every stop extending out from the boarding side (+gate_side * Z)
	var gate_z := float(gate_side) * (deck_size.z * 0.5 + 3.1)
	for si in range(stops.size()):
		var sd: Dictionary = stops[si]
		var sy := float(sd["y"])
		var apron_h := 2.4
		var apron_pos := Vector3(0.0, sy - apron_h * 0.5, gate_z)
		_add_box_mesh(shaft_root, "Apron_%d" % si, apron_pos, Vector3(deck_size.x + 2.4, apron_h, 5.2), m_apron)
		_add_box_col(body, apron_pos, Vector3(deck_size.x + 2.4, apron_h, 5.2))
		_add_box_mesh(shaft_root, "ApronEdge_%d" % si, Vector3(0.0, sy - 0.08, float(gate_side) * (deck_size.z * 0.5 + 0.55)), Vector3(deck_size.x + 2.4, 0.16, 0.35), m_trim)


func _build_car() -> void:
	car = AnimatableBody3D.new()
	car.name = "%s_Car" % lift_id
	car.sync_to_physics = true
	add_child(car)

	var m_deck := _mat("timber_floor")
	var m_frame := _mat("ancient_white")
	var m_brass := _mat("bronze_trim")
	var m_trim := _mat("gold_trim")

	# Walkable lift deck (top exactly at local y = 0.0 -> matches stop y!)
	var d_pos := Vector3(0.0, -deck_size.y * 0.5, 0.0)
	_add_box_mesh(car, "Deck", d_pos, deck_size, m_deck)
	_add_box_col(car, d_pos, deck_size)
	_add_box_mesh(car, "UnderFrame", Vector3(0.0, -deck_size.y - 0.18, 0.0), Vector3(deck_size.x + 0.35, 0.36, deck_size.z + 0.35), m_frame)

	# 4 cage corner posts + overhead canopy truss
	var cw := deck_size.x * 0.5 - 0.18
	var cd := deck_size.z * 0.5 - 0.18
	for sx: float in [-cw, cw]:
		for sz: float in [-cd, cd]:
			_add_box_mesh(car, "Post_%.0f_%.0f" % [sx, sz], Vector3(sx, cage_h * 0.5, sz), Vector3(0.24, cage_h, 0.24), m_frame)
	_add_box_mesh(car, "CageCanopy", Vector3(0.0, cage_h + 0.08, 0.0), Vector3(deck_size.x + 0.3, 0.32, deck_size.z + 0.3), m_brass)
	_add_box_mesh(car, "CageTrim", Vector3(0.0, cage_h + 0.28, 0.0), Vector3(deck_size.x * 0.72, 0.24, deck_size.z * 0.72), m_trim)

	# Waist-high solid guardrails on the 3 non-boarding sides
	_add_box_mesh(car, "RailW", Vector3(-cw, 0.58, 0.0), Vector3(0.16, 1.12, deck_size.z - 0.3), m_frame)
	_add_box_col(car, Vector3(-cw, 0.58, 0.0), Vector3(0.16, 1.12, deck_size.z - 0.3))
	_add_box_mesh(car, "RailE", Vector3(cw, 0.58, 0.0), Vector3(0.16, 1.12, deck_size.z - 0.3), m_frame)
	_add_box_col(car, Vector3(cw, 0.58, 0.0), Vector3(0.16, 1.12, deck_size.z - 0.3))
	var back_z := -float(gate_side) * cd
	_add_box_mesh(car, "RailBack", Vector3(0.0, 0.58, back_z), Vector3(deck_size.x - 0.3, 1.12, 0.16), m_frame)
	_add_box_col(car, Vector3(0.0, 0.58, back_z), Vector3(deck_size.x - 0.3, 1.12, 0.16))

	# Moving gate bar on boarding side (slides aside when DWELL, closes when MOVE)
	gate_node = Node3D.new()
	gate_node.name = "Gate"
	gate_node.position = Vector3(0.0, 0.56, float(gate_side) * cd)
	car.add_child(gate_node)
	_add_box_mesh(gate_node, "GateBar", Vector3.ZERO, Vector3(deck_size.x - 0.6, 0.96, 0.14), m_trim)

	var lantern := OmniLight3D.new()
	lantern.name = "CageLantern"
	lantern.light_color = Color(1.0, 0.82, 0.52)
	lantern.light_energy = 1.6
	lantern.omni_range = 10.0
	lantern.shadow_enabled = false
	lantern.position = Vector3(0.0, cage_h - 0.45, 0.0)
	car.add_child(lantern)


func _physics_process(dt: float) -> void:
	if auto_step:
		step_lift(dt)


func step_lift(dt: float) -> void:
	if car == null or stops.size() < 2 or dt <= 0.0:
		return
	if _state == "DWELL":
		_dwell_left -= dt
		if gate_node != null:
			gate_node.position.x = lerpf(gate_node.position.x, deck_size.x * 0.82, minf(1.0, dt * 8.0))
		if _dwell_left <= 0.0:
			_state = "MOVE"
			if _stop_idx >= stops.size() - 1:
				_dir = -1
			elif _stop_idx <= 0:
				_dir = 1
			_target_idx = clampi(_stop_idx + _dir, 0, stops.size() - 1)
	else:
		if gate_node != null:
			gate_node.position.x = lerpf(gate_node.position.x, 0.0, minf(1.0, dt * 10.0))
		var tgt_y := float((stops[_target_idx] as Dictionary)["y"])
		var diff := tgt_y - _car_y
		var max_step := speed_mps * dt
		if absf(diff) <= max_step:
			_car_y = tgt_y
			_stop_idx = _target_idx
			_state = "DWELL"
			_dwell_left = dwell_s
		else:
			_car_y += signf(diff) * max_step
		car.position.y = _car_y


func call_to_stop(idx: int) -> void:
	if stops.is_empty():
		return
	_target_idx = clampi(idx, 0, stops.size() - 1)
	if _target_idx != _stop_idx:
		_dir = 1 if _target_idx > _stop_idx else -1
		_state = "MOVE"
		_dwell_left = 0.0


func snap_walker_to_deck(wk: CharacterBody3D) -> void:
	if wk == null or car == null:
		return
	wk.global_position = car.global_position + Vector3(0.0, 0.15, 0.0)
	wk.velocity = Vector3.ZERO


func get_car_top_y() -> float:
	return global_position.y + _car_y


func get_state() -> Dictionary:
	return {
		"id": lift_id,
		"state": _state,
		"stop_idx": _stop_idx,
		"target_idx": _target_idx,
		"y": global_position.y + _car_y,
		"stops_count": stops.size(),
	}
