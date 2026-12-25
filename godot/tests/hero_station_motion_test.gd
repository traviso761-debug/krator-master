extends SceneTree
## How the pivot-driven hero stations and the boats move (docs/PROP-AUDIT-2026-12-22.md, fix 3):
##   - every drum, sheave or crank that shares a station with a hoisted load follows it (MOTION_LINKS), or is listed here as rightly one-way
##   - a linked drum turns by the load's travel over its radius and so reverses with it; a counterweight goes the other way
##   - no part jumps in the frame work starts or stops; the negative puts the old one-frame switch back and must be caught
##   godot --headless --path godot -s res://tests/hero_station_motion_test.gd

const Rig := preload("res://krator/hero_station_rig.gd")
const FRAME := 1.0 / 60.0
const MAX_STEP_M := 0.026     # a stamp dropping off its cam falls 1.1 m/s
const MAX_STEP_RAD := 0.075   # a coin press's fly bar swings 3.2 rad/s
const LOADS := ["hoist_y", "hoist_small_y", "hoist_tiny_y", "hoist_up_y", "hoist_down_y", "platen_drop_y"]
const DRUMS := ["drum", "windlass", "winch", "capstan", "whim", "sheave", "pulley", "crank"]
## station/pivot -> why it turns one way beside a load
const ONE_WAY := {
	"gills_pipe_corer_gashouse_rig/Pivot_DrillCrank": "turns the core drill; the bell beside it floats on gas",
	"xau_rag_and_chain_pump/Pivot_CrankWheel": "lifts an endless chain",
}

var fails := 0
var checks := 0
var started := false


func _check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		print("FAIL ", msg)


func _process(_dt: float) -> bool:
	if started:
		return true
	started = true
	_stations()
	_boats()
	print("HERO_STATION_MOTION %d passed, %d failed" % [checks - fails, fails])
	quit(1 if fails > 0 else 0)
	return true


static func _poses(nodes: Array) -> Array:
	var o: Array = []
	for n: Node3D in nodes:
		o.append([n.position, n.quaternion])
	return o


## the worst step between two poses, as a share of what a frame may do (over 1: a jump)
static func _worst(a: Array, b: Array) -> float:
	var w := 0.0
	for i in a.size():
		w = maxf(w, (a[i][0] as Vector3).distance_to(b[i][0]) / MAX_STEP_M)
		w = maxf(w, (a[i][1] as Quaternion).normalized().angle_to((b[i][1] as Quaternion).normalized()) / MAX_STEP_RAD)
	return w


func _stations() -> void:
	var jumped_before := 0
	var linked := 0
	for sid: String in Rig.STATION_SPECS.keys():
		var rig: Node3D = Rig.make(sid)
		if rig == null or rig._anim_player != null or rig._pivots.is_empty():
			if rig != null:
				rig.free()
			continue
		root.add_child(rig)
		rig.set_process(false)
		var nodes: Array = []
		var has_load := false
		for pv: Dictionary in rig._pivots:
			if not (Rig.ENDLESS_CHAINS.get(sid, {}) as Dictionary).has(pv["name"]):   # steps back a pitch, where the next ball stands
				nodes.append(pv["node"])
			has_load = has_load or str(pv["mode"]) in LOADS
		for pv: Dictionary in rig._pivots:
			var low := str(pv["name"]).to_lower()
			var is_drum := str(pv["mode"]).begins_with("spin_") and DRUMS.any(func(d: String) -> bool: return low.contains(d))
			if has_load and is_drum:
				_check(pv.has("linked") or ONE_WAY.has("%s/%s" % [sid, pv["name"]]), "%s: %s follows its load" % [sid, pv["name"]])
		_check(rig._links.size() == (Rig.MOTION_LINKS.get(sid, []) as Array).size(), "%s: every MOTION_LINKS row binds" % sid)
		linked += rig._links.size()

		# work starts and stops at several points of the cycle: no frame jumps
		var worst := 0.0
		var old := 0.0
		for k in 6:
			rig.occupied = false
			for i in 90 + k * 23:
				rig.step_station(FRAME)
			var p0 := _poses(nodes)
			rig.occupied = true
			rig.step_station(FRAME)
			worst = maxf(worst, _worst(p0, _poses(nodes)))
			rig._amp = 1.0               # the negative: the travel put to full in one frame, as it was
			rig.clock_sec -= FRAME
			rig.step_station(FRAME)
			old = maxf(old, _worst(p0, _poses(nodes)))
			for i in 90:
				rig.step_station(FRAME)
			p0 = _poses(nodes)
			rig.occupied = false
			rig.step_station(FRAME)
			worst = maxf(worst, _worst(p0, _poses(nodes)))
		_check(worst <= 1.0, "%s: a part moves %.1f times what a frame allows when work starts or stops" % [sid, worst])
		jumped_before += 1 if old > 1.0 else 0

		# the links hold through a cycle, and the drums come back
		rig.occupied = true
		for lk: Dictionary in rig._links:
			var f := lk["node"] as Node3D
			var l := lk["lead"] as Node3D
			var off := 0.0
			var turn := 0.0
			var ups := 0
			var downs := 0
			var ax: int = {"x": 0, "y": 1, "z": 2}[str(lk["axis"])] if float(lk["r"]) > 0.0 else 0
			var pa := f.rotation[ax]
			var pt := 0.0
			var lh := Rig.LONG_HOISTS.get(sid, {}) as Dictionary
			for i in (330 if lh.is_empty() else int(Rig.long_hoist_period_s(lh) / FRAME)):
				rig.step_station(FRAME)
				var d := l.position - (lk["lead_pos"] as Vector3)
				var t := d.x if bool(lk["along_x"]) else d.y
				if float(lk["r"]) <= 0.0:
					off = maxf(off, absf(f.position.y - (lk["base_pos"] as Vector3).y + t))
				elif i > 0:
					var da := absf(wrapf(f.rotation[ax] - pa, -PI, PI))
					off = maxf(off, absf(da * float(lk["r"]) - absf(t - pt)))
					turn += da
				if i > 0 and absf(t - pt) > 1e-5:
					ups += 1 if t > pt else 0
					downs += 1 if t < pt else 0
				pa = f.rotation[ax]
				pt = t
			_check(off < 0.002 and ups > 20 and downs > 20, "%s: %s keeps with %s (off %.4f m, turned %.2f rad, %d up, %d down)" % [sid, f.name, l.name, off, turn, ups, downs])
		if Rig.LONG_HOISTS.has(sid):
			_long_hoist(sid, rig)
		root.remove_child(rig)
		rig.free()
	_check(jumped_before > 100, "the negative: the old one-frame switch jumps on %d stations" % jumped_before)
	print("stations: %d links, the old switch jumped on %d" % [linked, jumped_before])
	Rig.clear_cache()


## a load that goes down a real shaft: all the way, back to its landing, its rope always from the sheave to its eye, its drum a full turn
func _long_hoist(sid: String, rig: Node3D) -> void:
	var h := Rig.LONG_HOISTS[sid] as Dictionary
	var ld := rig.find_child(str(h["load"]), true, false) as Node3D
	var rope := rig.find_child(str(h["rope"]), true, false) as MeshInstance3D
	_check(ld != null and rope != null, "%s: has its load and its rope" % sid)
	if ld == null or rope == null:
		return
	rig.clock_sec = 0.0
	rig.step_station(0.0001)
	var y0 := ld.position.y
	var low := y0
	var gap := 0.0
	var fastest := 0.0
	var last := y0
	for i in int(Rig.long_hoist_period_s(h) / FRAME) + 2:
		rig.step_station(FRAME)
		var bb := rope.transform * rope.mesh.get_aabb()
		gap = maxf(gap, maxf(absf(bb.end.y - rope.position.y), absf(bb.position.y - (ld.position.y + float(h["eye"])))))
		low = minf(low, ld.position.y)
		fastest = maxf(fastest, absf(ld.position.y - last) / FRAME)
		last = ld.position.y
	_check(absf(y0 - low - float(h["depth"])) < 0.01 and absf(last - y0) < 0.001, "%s: the load goes %.2f m down and lands again" % [sid, y0 - low])
	_check(gap < 0.01, "%s: the rope reaches from the sheave to the load (off %.3f m)" % [sid, gap])
	_check(fastest <= float(h["speed"]) * 1.01, "%s: the load runs at %.2f m/s at most" % [sid, fastest])
	_check((y0 - low) / float((Rig.MOTION_LINKS[sid] as Array)[0][2]) >= TAU - 0.01, "%s: the drum goes full circle" % sid)


func _boats() -> void:
	var jumped_before := 0
	var n_boats := 0
	for k: String in RideCars.WATERCRAFT_SPECS.keys():
		if (RideCars.WATERCRAFT_SPECS[k].get("pivots", []) as Array).is_empty():
			continue
		var body := AnimatableBody3D.new()
		root.add_child(body)
		var hull := RideCars.attach_watercraft_hull(body, k, false)
		if hull == null or not hull.has_meta("_wc_pivots"):
			body.free()
			continue
		n_boats += 1
		var nodes: Array = []
		for pv: Dictionary in hull.get_meta("_wc_pivots"):
			var low := str(pv["name"]).to_lower()
			if not low.contains("propeller"):   # 38 rad/s is its working speed
				nodes.append(pv["node"])
		var t := 0.0
		var worst := 0.0
		var old := 0.0
		for c in 6:
			for i in 100 + c * 31:
				t += FRAME
				RideCars._step_watercraft_hull(hull, t, FRAME, false)
			var p0 := _poses(nodes)
			t += FRAME
			RideCars._step_watercraft_hull(hull, t, FRAME, true)
			worst = maxf(worst, _worst(p0, _poses(nodes)))
			hull.set_meta("_wc_amp", 1.0)      # the negative, as for the stations
			RideCars._step_watercraft_hull(hull, t, 0.0, true)
			old = maxf(old, _worst(p0, _poses(nodes)))
			for i in 100:
				t += FRAME
				RideCars._step_watercraft_hull(hull, t, FRAME, true)
			p0 = _poses(nodes)
			t += FRAME
			RideCars._step_watercraft_hull(hull, t, FRAME, false)
			worst = maxf(worst, _worst(p0, _poses(nodes)))
		_check(worst <= 1.0, "%s: a part moves %.1f times what a frame allows when she gets under way or stops" % [k, worst])
		jumped_before += 1 if old > 1.0 else 0
		root.remove_child(body)
		body.free()
	_check(n_boats > 20 and jumped_before > 15, "the negative: the old switch jumps on %d of %d boats" % [jumped_before, n_boats])
	print("boats: %d, the old switch jumped on %d" % [n_boats, jumped_before])
	RideCars.clear_watercraft_cache()
