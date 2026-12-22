class_name KratorWatercraftSpline
extends Node3D
## Drives cultural AnimatableBody3D watercraft along a Curve3D lake/river route (`godot/krator/watercraft_spline.gd`).
## Uses `RideCars` hull attachment & pivot/animation stepping while guaranteeing volumetric rideable BoxShape3D decks.

const RideCarsScript := preload("res://krator/ride_cars.gd")

## a vessel has come to a quay stop (its dwell begins) / left it. A host's cargo work (XaCargoRun) hangs on these; while a
## vessel is set busy (set_busy) its dwell lasts past dwell_s until the host clears it.
signal docked(vessel_id: String, stop_name: String)
signal cast_off(vessel_id: String, stop_name: String)

@export var auto_step := true

var curve: Curve3D = null
var closed := true
var water_y := 0.0
var vessels: Array = []   # [{id, hull_id, body, hull, speed_mps, dist_m, dir, state, dwell_left, last_stop_idx, quay_stops, deck_size, deck_y, phase}]
var _sim_time := 0.0


static func _make_curve(waypoints: PackedVector3Array, is_closed: bool) -> Curve3D:
	var c := Curve3D.new()
	for p: Vector3 in waypoints:
		c.add_point(p)
	if is_closed and waypoints.size() >= 2 and waypoints[waypoints.size() - 1].distance_to(waypoints[0]) > 0.05:
		c.add_point(waypoints[0])
	c.bake_interval = 1.5
	return c


func _clear_vessels() -> void:
	for v: Dictionary in vessels:
		var b: Node = v.get("body")
		if b != null and is_instance_valid(b):
			if b.get_parent() == self:
				remove_child(b)
			b.free()
	vessels.clear()


func setup(cfg: Dictionary) -> void:
	_clear_vessels()
	_sim_time = 0.0
	closed = bool(cfg.get("closed", true))
	water_y = float(cfg.get("water_y", 0.0))

	if cfg.get("curve") is Curve3D:
		curve = cfg["curve"] as Curve3D
	elif cfg.has("waypoints"):
		var raw_wp: Variant = cfg["waypoints"]
		var wps := PackedVector3Array()
		if raw_wp is PackedVector3Array:
			wps = raw_wp
		elif raw_wp is Array:
			for p: Variant in raw_wp:
				if p is Vector3:
					wps.append(p as Vector3)
		curve = _make_curve(wps, closed)

	if curve == null or curve.get_baked_length() < 1.0:
		return

	var total_len := curve.get_baked_length()
	var specs: Array = cfg.get("vessels", []) as Array
	for idx: int in range(specs.size()):
		var vs: Dictionary = specs[idx] as Dictionary
		var hull_id := str(vs.get("hull_id", "dalab_ledge_sail_barge"))
		var body := AnimatableBody3D.new()
		body.name = ("Watercraft_%d_%s" % [idx, hull_id]).validate_node_name()
		body.sync_to_physics = true
		add_child(body)

		var hull := RideCarsScript.attach_watercraft_hull(body, hull_id, true)
		if hull != null and vs.has("slots"):
			RideCarsScript.set_watercraft_slots(hull, vs["slots"] as Array)

		# Always guarantee a clean volumetric rideable deck BoxShape3D so walkers stay solidly grounded
		# (a craft whose deck is not one plane names the box to use in its spec's "walk_deck": the cargo ferry's hold floor)
		var wd: Dictionary = (RideCarsScript.WATERCRAFT_SPECS.get(hull_id, {}) as Dictionary).get("walk_deck", {})
		var deck_size: Vector3 = vs.get("deck_size", wd.get("deck_size", Vector3(2.8, 0.24, 7.6)))
		var deck_y := float(vs.get("deck_y", wd.get("deck_y", 0.42)))
		var col := CollisionShape3D.new()
		col.name = "WalkDeckBox"
		var bx := BoxShape3D.new()
		bx.size = deck_size
		col.shape = bx
		col.position = Vector3(0.0, deck_y, 0.0)
		body.add_child(col)

		var raw_stops: Array = vs.get("quay_stops", []) as Array
		var parsed_stops: Array = []
		for qs: Variant in raw_stops:
			if qs is Dictionary:
				var qd := qs as Dictionary
				var d_stop := float(qd.get("dist_m", float(qd.get("t", 0.0)) * total_len))
				parsed_stops.append({
					"dist_m": clampf(d_stop, 0.0, total_len),
					"dwell_s": maxf(0.1, float(qd.get("dwell_s", 6.0))),
					"name": str(qd.get("name", "Quay")),
				})

		var start_dist := float(vs.get("start_dist", float(vs.get("start_t", 0.0)) * total_len))
		vessels.append({
			"id": str(vs.get("id", "vessel_%d" % idx)),
			"hull_id": hull_id,
			"body": body,
			"hull": hull,
			"speed_mps": float(vs.get("speed_mps", 4.5)),
			"dist_m": fposmod(start_dist, total_len) if closed else clampf(start_dist, 0.0, total_len),
			"dir": 1.0,
			"state": "SAILING",
			"dwell_left": 0.0,
			"last_stop_idx": -1,
			"quay_stops": parsed_stops,
			"at_stop": "",
			"busy": false,
			"deck_size": deck_size,
			"deck_y": deck_y,
			"phase": float(idx) * 1.37,
		})

	step(0.0)


func step(dt: float) -> void:
	if curve == null:
		return
	var total_len := curve.get_baked_length()
	if total_len < 1.0:
		return
	_sim_time += maxf(0.0, dt)

	for v: Dictionary in vessels:
		var state := str(v["state"])
		var d0 := float(v["dist_m"])
		var d1 := d0
		var stops: Array = v["quay_stops"] as Array

		if state == "DWELLING":
			var left := float(v["dwell_left"]) - dt
			if left <= 0.0 and bool(v.get("busy", false)):
				v["dwell_left"] = 0.0
			elif left <= 0.0:
				v["state"] = "SAILING"
				v["dwell_left"] = 0.0
				var was := str(v.get("at_stop", ""))
				v["at_stop"] = ""
				cast_off.emit(str(v["id"]), was)
			else:
				v["dwell_left"] = left
		elif dt > 0.0:
			var step_m := float(v["speed_mps"]) * float(v["dir"]) * dt
			var cand := d0 + step_m
			if closed:
				cand = fposmod(cand, total_len)
			else:
				if cand >= total_len:
					cand = total_len - (cand - total_len)
					v["dir"] = -1.0
					v["last_stop_idx"] = -1
				elif cand <= 0.0:
					cand = -cand
					v["dir"] = 1.0
					v["last_stop_idx"] = -1

			# Detect crossing a quay stop
			var triggered_idx := -1
			var last_idx := int(v["last_stop_idx"])
			for si: int in range(stops.size()):
				var sd := float((stops[si] as Dictionary)["dist_m"])
				var dist_to_stop := absf(cand - sd)
				if closed:
					dist_to_stop = minf(dist_to_stop, total_len - dist_to_stop)
				var crossed := false
				if closed:
					var delta_d := fposmod(sd - d0, total_len)
					crossed = delta_d <= absf(step_m) + 0.05 and delta_d > 0.0001
				else:
					crossed = (d0 < sd and cand >= sd) or (d0 > sd and cand <= sd)
				if crossed or dist_to_stop < 0.08:
					if si != last_idx:
						triggered_idx = si
						cand = sd
						break
				elif dist_to_stop > 3.0 and si == last_idx:
					v["last_stop_idx"] = -1

			d1 = cand
			v["dist_m"] = d1
			if triggered_idx >= 0:
				v["state"] = "DWELLING"
				v["dwell_left"] = float((stops[triggered_idx] as Dictionary)["dwell_s"])
				v["last_stop_idx"] = triggered_idx
				v["at_stop"] = str((stops[triggered_idx] as Dictionary)["name"])
				docked.emit(str(v["id"]), str(v["at_stop"]))

		var d_pos := float(v["dist_m"])
		var p_c := curve.sample_baked(d_pos)
		var delta := 0.85
		var d_f := fposmod(d_pos + delta, total_len) if closed else minf(total_len, d_pos + delta)
		var d_b := fposmod(d_pos - delta, total_len) if closed else maxf(0.0, d_pos - delta)
		var p_f := curve.sample_baked(d_f)
		var p_b := curve.sample_baked(d_b)
		var tangent := p_f - p_b
		if not closed and float(v["dir"]) < 0.0:
			tangent = -tangent
		tangent.y = 0.0
		if tangent.length_squared() < 1e-6:
			tangent = Vector3.FORWARD
		else:
			tangent = tangent.normalized()

		var amp := 1.0 if str(v["state"]) == "SAILING" else 0.15
		var ph := _sim_time * 1.35 + float(v["phase"])
		var heave := sin(ph) * 0.045 * amp
		var roll_rad := sin(ph * 0.85 + 0.7) * 0.018 * amp
		var pitch_rad := cos(ph * 0.65) * 0.012 * amp

		var right := tangent.cross(Vector3.UP).normalized()
		var up := right.cross(tangent).normalized()
		var plus_z := (RideCarsScript.WATERCRAFT_SPECS.get(str(v["hull_id"]), {}) as Dictionary).has("native")
		var basis := Basis(-right, up, tangent) if plus_z else Basis(right, up, -tangent)
		basis = basis * Basis(Vector3.FORWARD, roll_rad) * Basis(Vector3.RIGHT, pitch_rad)
		basis = basis.orthonormalized()

		var xf := Transform3D(basis, Vector3(p_c.x, water_y + heave, p_c.z))
		var body := v["body"] as AnimatableBody3D
		# on an FFT sea at this water level (krator/water_fx/ksea_fft.gd, the licensed add-on): the hull rides its waves,
		# pitched and rolled to them, in place of the made-up heave; anywhere else, or without the pack, as above
		if body.is_inside_tree() and KSeaFFT.any(body.get_tree()):
			var par := body.get_parent() as Node3D
			if par != null:
				var flat := Transform3D(Basis(-right, Vector3.UP, tangent) if plus_z else Basis(right, Vector3.UP, -tangent), Vector3(p_c.x, water_y, p_c.z))
				var g := par.global_transform * flat
				if KSeaFFT.sea_at(body.get_tree(), g.origin.y) != null:
					var spec: Dictionary = RideCarsScript.WATERCRAFT_SPECS.get(str(v["hull_id"]), {})
					var hl := float(spec.get("hull_len_m", 6.0)) * 0.4
					var hb := float(spec.get("beam_m", 2.0)) * 0.4
					xf = par.global_transform.affine_inverse() * KSeaFFT.float_pose(body.get_tree(), g, g.origin.y, hl, hb, plus_z)
		if body.is_inside_tree():
			body.global_transform = xf
		else:
			body.transform = xf

		var hull := v.get("hull") as Node3D
		if hull != null:
			RideCarsScript._step_watercraft_hull(hull, _sim_time, dt, str(v["state"]) == "SAILING")


## the vessel record by id ({} when there is none)
func vessel(vessel_id: String) -> Dictionary:
	for v: Dictionary in vessels:
		if str(v["id"]) == vessel_id:
			return v
	return {}


## hold a vessel at its stop past its dwell (true) or let it sail when the dwell is out (false)
func set_busy(vessel_id: String, b: bool) -> void:
	var v := vessel(vessel_id)
	if not v.is_empty():
		v["busy"] = b


func _physics_process(dt: float) -> void:
	if auto_step:
		step(dt)
