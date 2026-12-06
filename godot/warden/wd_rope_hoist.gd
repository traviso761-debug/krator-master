extends Node3D
## Warden Tribe Counterweight Willow-Basket Derrick Hoist (`godot/warden/wd_rope_hoist.gd`).
## Implements `03-WARDEN-CLIFF-TOWNS-GODOT.md` §3.2:
##   - Heavy-cedar cliff derrick frame & landing aprons (`0` trimesh, `0` Label3D, volumetric `BoxShape3D` only).
##   - Dual-cable `AnimatableBody3D` (`sync_to_physics = true`) woven-willow passenger/cargo basket (`2.4 x 2.4 m`,
##     `1.05 m` parapet, automatic landing bar on open gate side).
##   - Opposing stone counterweight box moving in exact inverse phase (`y_counter = y_top + y_bot - y_car`).
##   - Twin rotating cedar `Pivot_SheaveWheel`s (`d_y / r`) and dynamic wallhemp suspension cables.
##   - Supports `set_raid_lock(true)` during lower-bench Lizardman raids (hauls up and locks at mid/upper stop).

const KmMaterials := preload("res://kimr/km_materials.gd")

@export var auto_step := true

var hoist_id := "WH1"
var stops: Array = []          # [{"y": float, "label": String}]
var basket_size := Vector3(2.4, 0.24, 2.4)
var speed_mps := 16.0
var dwell_s := 2.8
var gate_side := 1             # +1 = +Z cliff-outward side, -1 = -Z rock-ward landing side
var raid_locked := false
var safe_stop_idx := 1

var car: AnimatableBody3D = null
var counterweight: Node3D = null
var gate_bar: Node3D = null
var rope_car: MeshInstance3D = null
var rope_cw: MeshInstance3D = null
var sheave_a: Node3D = null
var sheave_b: Node3D = null

var _stop_idx := 0
var _target_idx := 1
var _dir := 1
var _state := "DWELL"
var _dwell_left := 1.0
var _car_y := 0.0
var _min_y := 0.0
var _max_y := 100.0
var _top_beam_y := 106.0
var _sheave_r := 0.55
var _mats: Dictionary = {}


func _mat(key: String, fallback: String = "timber") -> Material:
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
	if p_mats.is_empty():
		var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
		_mats = KmMaterials.build_all(repo_root)
	else:
		_mats = p_mats

	hoist_id = str(cfg.get("id", "WH1"))
	basket_size = cfg.get("basket_size", Vector3(2.4, 0.24, 2.4))
	speed_mps = maxf(3.0, float(cfg.get("speed_mps", 16.0)))
	dwell_s = maxf(0.4, float(cfg.get("dwell_s", 2.8)))
	gate_side = int(cfg.get("gate_side", -1))
	_dwell_left = float(cfg.get("initial_dwell_s", 0.5))

	stops.clear()
	for sv: Variant in (cfg.get("stops", []) as Array):
		var sd: Dictionary = sv
		stops.append({
			"y": float(sd.get("y", 0.0)),
			"label": str(sd.get("label", "")),
		})
	stops.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))
	if stops.is_empty():
		return

	_min_y = float((stops[0] as Dictionary)["y"])
	_max_y = float((stops[stops.size() - 1] as Dictionary)["y"])
	_top_beam_y = _max_y + 6.4
	safe_stop_idx = clampi(int(cfg.get("safe_stop", maxi(1, stops.size() - 1))), 0, stops.size() - 1)
	_stop_idx = clampi(int(cfg.get("start_stop", 0)), 0, stops.size() - 1)
	_target_idx = mini(stops.size() - 1, _stop_idx + 1) if _stop_idx == 0 else maxi(0, _stop_idx - 1)
	_dir = 1 if _target_idx > _stop_idx else -1
	_car_y = float((stops[_stop_idx] as Dictionary)["y"])
	_state = "DWELL"

	_build_derrick_and_landings()
	_build_basket_and_counterweight()
	_sync_transforms(0.0)


func _build_derrick_and_landings() -> void:
	var frame := Node3D.new()
	frame.name = "%s_Derrick" % hoist_id
	add_child(frame)

	var body := StaticBody3D.new()
	body.name = "%s_Static" % hoist_id
	frame.add_child(body)

	var m_cedar := _mat("timber")
	var m_stone := _mat("stone_course")
	var m_bone := _mat("bone_horn")

	var hw := basket_size.x * 0.5 + 0.42
	var hd := basket_size.z * 0.5 + 0.38
	var total_h := maxf(8.0, _top_beam_y - _min_y + 1.0)
	var mid_y := (_min_y + _top_beam_y) * 0.5

	# Twin heavy-cedar guide masts + counterweight guide rail
	for sx: float in [-hw, hw]:
		_add_box_mesh(frame, "Mast_%.1f" % sx, Vector3(sx, mid_y, 0.0), Vector3(0.28, total_h, 0.28), m_cedar)
		_add_box_col(body, Vector3(sx, mid_y, 0.0), Vector3(0.28, total_h, 0.28))

	# Headhouse timber A-frame & crossbeam at top bench
	_add_box_mesh(frame, "HeadCrossbeam", Vector3(0.0, _top_beam_y, 0.0), Vector3(hw * 2.0 + 2.2, 0.36, 0.55), m_cedar)
	_add_box_mesh(frame, "HeadRoof", Vector3(0.0, _top_beam_y + 0.95, 0.0), Vector3(hw * 2.0 + 2.8, 0.18, 3.2), m_cedar)
	for sx2: float in [-hw, hw]:
		_add_box_mesh(frame, "HeadPost_%.1f" % sx2, Vector3(sx2, _max_y + 3.2, -hd), Vector3(0.30, 6.4, 0.30), m_cedar)

	# Rotating cedar sheave wheels (`Pivot_SheaveWheel_A` over basket, `Pivot_SheaveWheel_B` over counterweight)
	sheave_a = Node3D.new()
	sheave_a.name = "Pivot_SheaveWheel_A"
	sheave_a.position = Vector3(0.0, _top_beam_y - 0.32, 0.0)
	frame.add_child(sheave_a)

	sheave_b = Node3D.new()
	sheave_b.name = "Pivot_SheaveWheel_B"
	sheave_b.position = Vector3(hw + 0.85, _top_beam_y - 0.32, 0.0)
	frame.add_child(sheave_b)

	for sh: Node3D in [sheave_a, sheave_b]:
		var wm := CylinderMesh.new()
		wm.top_radius = _sheave_r
		wm.bottom_radius = _sheave_r
		wm.height = 0.22
		wm.radial_segments = 14
		var wmi := MeshInstance3D.new()
		wmi.mesh = wm
		wmi.material_override = m_bone
		wmi.rotation.z = PI * 0.5
		sh.add_child(wmi)
		_add_box_mesh(sh, "SpokeV", Vector3.ZERO, Vector3(0.26, _sheave_r * 1.9, 0.12), m_cedar)
		_add_box_mesh(sh, "SpokeH", Vector3.ZERO, Vector3(0.26, 0.12, _sheave_r * 1.9), m_cedar)

	# Stone & cedar landing aprons at every stop so walkers step smoothly onto the basket (`step <= 0.12 m`)
	for si: int in range(stops.size()):
		var sy := float((stops[si] as Dictionary)["y"])
		var apron_z := float(gate_side) * (basket_size.z * 0.5 + 1.55)
		_add_box_mesh(frame, "Apron_%d" % si, Vector3(0.0, sy - 0.22, apron_z), Vector3(basket_size.x + 1.4, 0.44, 3.0), m_stone)
		_add_box_col(body, Vector3(0.0, sy - 0.22, apron_z), Vector3(basket_size.x + 1.4, 0.44, 3.0))
		for rx_s: float in [-(basket_size.x * 0.5 + 0.55), basket_size.x * 0.5 + 0.55]:
			_add_box_mesh(frame, "ApronRail_%d_%.1f" % [si, rx_s], Vector3(rx_s, sy + 0.52, apron_z), Vector3(0.14, 1.05, 2.8), m_cedar)
			_add_box_col(body, Vector3(rx_s, sy + 0.52, apron_z), Vector3(0.14, 1.05, 2.8))


func _build_basket_and_counterweight() -> void:
	var m_willow := _mat("hide_screen", "timber")
	var m_cedar := _mat("timber")
	var m_stone := _mat("basalt_rock", "stone_course")
	var m_rope := _mat("dung_wall", "timber")

	car = AnimatableBody3D.new()
	car.name = "%s_WillowBasket" % hoist_id
	car.sync_to_physics = true
	add_child(car)

	var bw := basket_size.x
	var bh := basket_size.y
	var bd := basket_size.z

	# Woven-willow & cedar floor deck
	_add_box_mesh(car, "BasketFloor", Vector3(0.0, -bh * 0.5, 0.0), basket_size, m_cedar)
	_add_box_col(car, Vector3(0.0, -bh * 0.5, 0.0), basket_size)

	# 1.05 m woven-willow parapet on 3 closed sides + overhead bail bar (`>= 2.35 m` clear headroom!)
	var ph := 1.05
	for sx: float in [-1.0, 1.0]:
		_add_box_mesh(car, "ParapetX_%.0f" % sx, Vector3(sx * (bw * 0.5 - 0.06), ph * 0.5, 0.0), Vector3(0.12, ph, bd), m_willow)
		_add_box_col(car, Vector3(sx * (bw * 0.5 - 0.06), ph * 0.5, 0.0), Vector3(0.12, ph, bd))
		_add_box_mesh(car, "BailPost_%.0f" % sx, Vector3(sx * (bw * 0.5 - 0.06), 1.22, 0.0), Vector3(0.10, 2.44, 0.14), m_cedar)

	var back_z := -float(gate_side) * (bd * 0.5 - 0.06)
	_add_box_mesh(car, "ParapetBack", Vector3(0.0, ph * 0.5, back_z), Vector3(bw, ph, 0.12), m_willow)
	_add_box_col(car, Vector3(0.0, ph * 0.5, back_z), Vector3(bw, ph, 0.12))
	_add_box_mesh(car, "BailCrossbar", Vector3(0.0, 2.42, 0.0), Vector3(bw, 0.14, 0.16), m_cedar)

	# Sliding safety bar on landing side (retracts open during DWELL)
	gate_bar = Node3D.new()
	gate_bar.name = "GateBar"
	car.add_child(gate_bar)
	var gz := float(gate_side) * (bd * 0.5 - 0.06)
	_add_box_mesh(gate_bar, "Bar", Vector3(0.0, 0.92, gz), Vector3(bw - 0.24, 0.12, 0.10), m_cedar)

	# Opposing stone counterweight box (`y_counter = _max_y + _min_y - _car_y`)
	counterweight = Node3D.new()
	counterweight.name = "%s_Counterweight" % hoist_id
	add_child(counterweight)
	_add_box_mesh(counterweight, "StoneBlock", Vector3.ZERO, Vector3(0.95, 1.45, 0.95), m_stone)
	_add_box_mesh(counterweight, "TimberCradle", Vector3(0.0, 0.80, 0.0), Vector3(1.05, 0.16, 1.05), m_cedar)

	# Dynamic wallhemp suspension cables
	var unit_cyl := CylinderMesh.new()
	unit_cyl.top_radius = 0.035
	unit_cyl.bottom_radius = 0.035
	unit_cyl.height = 1.0
	unit_cyl.radial_segments = 6

	rope_car = MeshInstance3D.new()
	rope_car.name = "WallhempCableCar"
	rope_car.mesh = unit_cyl
	rope_car.material_override = m_rope
	add_child(rope_car)

	rope_cw = MeshInstance3D.new()
	rope_cw.name = "WallhempCableCW"
	rope_cw.mesh = unit_cyl
	rope_cw.material_override = m_rope
	add_child(rope_cw)


func _sync_transforms(dy: float) -> void:
	if car == null:
		return
	car.position = Vector3(0.0, _car_y, 0.0)
	if gate_bar != null:
		gate_bar.position.x = (basket_size.x * 0.88) if _state == "DWELL" else 0.0

	var cw_x := basket_size.x * 0.5 + 1.27
	var cw_y := (_max_y + _min_y) - _car_y + 1.2
	if counterweight != null:
		counterweight.position = Vector3(cw_x, cw_y, 0.0)

	if absf(dy) > 1e-5:
		var d_ang := dy / _sheave_r
		if sheave_a != null:
			sheave_a.rotation.x += d_ang
		if sheave_b != null:
			sheave_b.rotation.x -= d_ang

	if rope_car != null:
		var len_a := maxf(0.4, (_top_beam_y - 0.32) - (_car_y + 2.42))
		rope_car.scale = Vector3(1.0, len_a, 1.0)
		rope_car.position = Vector3(0.0, (_car_y + 2.42) + len_a * 0.5, 0.0)
	if rope_cw != null:
		var len_b := maxf(0.4, (_top_beam_y - 0.32) - (cw_y + 0.85))
		rope_cw.scale = Vector3(1.0, len_b, 1.0)
		rope_cw.position = Vector3(cw_x, (cw_y + 0.85) + len_b * 0.5, 0.0)


func set_raid_lock(locked: bool, p_safe_stop: int = -1) -> void:
	raid_locked = locked
	if p_safe_stop >= 0:
		safe_stop_idx = clampi(p_safe_stop, 0, maxi(0, stops.size() - 1))
	if raid_locked and stops.size() > 1:
		if _stop_idx < safe_stop_idx or _car_y < float((stops[safe_stop_idx] as Dictionary)["y"]) - 0.05:
			_target_idx = safe_stop_idx
			_state = "MOVE"


func _physics_process(dt: float) -> void:
	if auto_step:
		step_lift(dt)


func step_lift(dt: float) -> void:
	if stops.size() < 2 or car == null:
		return

	if raid_locked:
		var safe_y := float((stops[safe_stop_idx] as Dictionary)["y"])
		if absf(_car_y - safe_y) <= 0.05:
			var dy0 := safe_y - _car_y
			_car_y = safe_y
			_stop_idx = safe_stop_idx
			_state = "DWELL"
			_sync_transforms(dy0)
			return
		_state = "MOVE"
		_target_idx = safe_stop_idx

	if _state == "DWELL":
		_dwell_left -= dt
		if _dwell_left <= 0.0:
			var next_idx := _stop_idx + _dir
			if next_idx >= stops.size():
				_dir = -1
				next_idx = stops.size() - 2
			elif next_idx < 0:
				_dir = 1
				next_idx = 1
			_target_idx = clampi(next_idx, 0, stops.size() - 1)
			_state = "MOVE"
		_sync_transforms(0.0)
	else:
		var tgt_y := float((stops[_target_idx] as Dictionary)["y"])
		var diff := tgt_y - _car_y
		var step_m := speed_mps * dt
		var dy := 0.0
		if absf(diff) <= step_m:
			dy = diff
			_car_y = tgt_y
			_stop_idx = _target_idx
			_state = "DWELL"
			_dwell_left = dwell_s
		else:
			dy = signf(diff) * step_m
			_car_y += dy
		_sync_transforms(dy)


func snap_walker_to_deck(walker: CharacterBody3D) -> void:
	if walker == null or car == null:
		return
	walker.global_position = car.global_position + Vector3(0.0, 0.25, 0.0)
	walker.velocity = Vector3.ZERO


func get_state() -> Dictionary:
	var cw_y := (_max_y + _min_y) - _car_y + 1.2
	return {
		"id": hoist_id,
		"state": _state,
		"stop_idx": _stop_idx,
		"target_idx": _target_idx,
		"y": _car_y,
		"counterweight_y": cw_y,
		"raid_locked": raid_locked,
		"dwell_left": _dwell_left,
	}
