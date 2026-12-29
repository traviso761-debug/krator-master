extends SceneTree
## Wheeled kinematics (krator/wheeled.gd) and the places carts move through it, headless:
##   <godot> --headless --path godot --script res://tests/wheeled_test.gd
## A hitch is driven along a straight, round a square corner, round a circle and through an S-bend, then backwards, with
## a two-wheeled trailer and a four-wheeled wagon behind it; then a real hitched rig from the caravan spawner is led
## round a corner and its trailer's sideways slip measured off its nodes' transforms, frame to frame; then one of
## Skywatch's carts is taken round a corner through the sim layer's own rig step. PASS or FAIL per check; any FAIL exits 1.
const KWheeled := preload("res://krator/wheeled.gd")
const Spawner := preload("res://krator/caravan_spawner.gd")

const STEP_M := 0.025          # the hitch's travel per step: 1.5 m/s at 60 frames a second
const DT := 1.0 / 60.0
const LEN := 2.5
const RADIUS := 0.45
const TRACK := 1.4

var fails := 0
var passes := 0
var f := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	# (the node checks need the tree, which is not up yet in _initialize)
	f += 1
	if f < 2:
		return false
	_model_trailer()
	_model_backing()
	_model_teleport()
	_model_wagon()
	_on_a_node()
	_through_the_spawner()
	_through_skywatch()
	Spawner.clear_cache()
	print("wheeled_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


# --- paths: dense hitch points, STEP_M apart ----------------------------------------------------------------------------

func _line(a: Vector3, b: Vector3, out: PackedVector3Array) -> void:
	var n := int(ceil(a.distance_to(b) / STEP_M))
	for i in range(1, n + 1):
		out.append(a.lerp(b, float(i) / float(n)))


func _circle(r: float, laps: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	var n := int(ceil(TAU * r * laps / STEP_M))
	for i in range(n + 1):
		var a := TAU * laps * float(i) / float(n)
		out.append(Vector3(r * cos(a), 0.0, r * sin(a)))
	return out


func _s_bend() -> PackedVector3Array:
	var out := PackedVector3Array()
	var prev := Vector3.ZERO
	out.append(prev)
	var z := 0.0
	while z < 36.0:
		z += 0.004
		var p := Vector3(3.0 * sin(z * TAU / 24.0), 0.0, z)
		if p.distance_to(prev) >= STEP_M:
			out.append(p)
			prev = p
	return out


# --- what one link did over a drive -------------------------------------------------------------------------------------

func _new_log() -> Dictionary:
	return {"slip_field": 0.0, "slip_seen": 0.0, "bar": 0.0, "dyaw": 0.0, "rolled": 0.0, "turned": 0.0, "aim": 0.0, "jack": false}


# `link` is a trailer state; `lead` the point it follows now; p0 / yaw0 where it was before the step
func _note(log: Dictionary, link: Dictionary, lead: Vector3, p0: Vector3, yaw0: float) -> void:
	var p1: Vector3 = link["pos"]
	var yaw1: float = float(link["yaw"])
	var dy := wrapf(yaw1 - yaw0, -PI, PI)
	var mid := yaw0 + dy * 0.5
	var d := p1 - p0
	log["slip_field"] = maxf(float(log["slip_field"]), float(link["slip"]))
	log["slip_seen"] = maxf(float(log["slip_seen"]), absf(d.x * cos(mid) - d.z * sin(mid)))
	log["bar"] = maxf(float(log["bar"]), absf(Vector2(lead.x - p1.x, lead.z - p1.z).length() - float(link["length"])))
	log["dyaw"] = maxf(float(log["dyaw"]), absf(dy))
	log["rolled"] = float(log["rolled"]) + d.x * sin(mid) + d.z * cos(mid)
	log["turned"] = float(log["turned"]) + dy
	var to_lead := Vector2(lead.x - p1.x, lead.z - p1.z).normalized()
	log["aim"] = maxf(float(log["aim"]), absf(to_lead.x * cos(yaw1) - to_lead.y * sin(yaw1)))
	if bool(link["jackknifed"]):
		log["jack"] = true


func _drive(state: Dictionary, pts: PackedVector3Array, puller_yaw: float = NAN, face_travel: bool = false) -> Dictionary:
	var log := _new_log()
	var front_log := _new_log()
	var is_wagon := str(state["kind"]) == "wagon"
	for i in range(pts.size()):
		var py := puller_yaw
		if face_travel and i > 0:
			var dv := pts[i] - pts[i - 1]
			py = atan2(dv.x, dv.z)
		if not bool(state["seated"]):
			KWheeled.step(state, pts[i], DT, py)
			continue
		if is_wagon:
			var fr: Dictionary = state["front"]
			var re: Dictionary = state["rear"]
			var fp0: Vector3 = fr["pos"]
			var fy0: float = float(fr["yaw"])
			var rp0: Vector3 = re["pos"]
			var ry0: float = float(re["yaw"])
			KWheeled.step(state, pts[i], DT, py)
			_note(front_log, fr, pts[i], fp0, fy0)
			_note(log, re, fr["pos"] as Vector3, rp0, ry0)
		else:
			var p0: Vector3 = state["pos"]
			var y0: float = float(state["yaw"])
			KWheeled.step(state, pts[i], DT, py)
			_note(log, state, pts[i], p0, y0)
	log["front"] = front_log
	return log


func _mm(v: float) -> String:
	return "%.4f mm" % (v * 1000.0)


func _clean(name: String, log: Dictionary, yaw_lim_deg: float = 10.0) -> void:
	ok(name + ": no sideways slip (under 1 mm a step), the drawbar its length (to 1 mm), the heading on the hitch, no heading jump",
		float(log["slip_field"]) < 0.001 and float(log["slip_seen"]) < 0.001 and float(log["bar"]) < 0.001 and float(log["aim"]) < 1e-4
		and rad_to_deg(float(log["dyaw"])) < yaw_lim_deg,
		"slip %s (reported) %s (measured), drawbar off %s, most turned in a step %.2f deg" % [
			_mm(float(log["slip_field"])), _mm(float(log["slip_seen"])), _mm(float(log["bar"])), rad_to_deg(float(log["dyaw"]))])


# --- 1. the trailer -----------------------------------------------------------------------------------------------------

func _model_trailer() -> void:
	# a straight
	var t := KWheeled.new_trailer(LEN, RADIUS, TRACK)
	var straight := PackedVector3Array([Vector3.ZERO])
	_line(Vector3.ZERO, Vector3(0.0, 0.0, 20.0), straight)
	var lg := _drive(t, straight, 0.0)
	_clean("straight", lg)
	var want := 20.0 / RADIUS
	ok("straight: both wheels turn by the distance rolled over the radius (within 1 %), alike",
		absf(float(t["wheel_angle_l"]) - want) < want * 0.01 and absf(float(t["wheel_angle_r"]) - want) < want * 0.01
		and absf(float(t["wheel_angle_l"]) - float(t["wheel_angle_r"])) < 1e-6 and absf(float(lg["rolled"]) - 20.0) < 0.01,
		"left %.4f right %.4f rad, want %.4f; the axle rolled %.4f m" % [float(t["wheel_angle_l"]), float(t["wheel_angle_r"]), want, float(lg["rolled"])])

	# a square corner: 15 m along +Z, then +X. Behind a hitch on a straight line the angle decays as
	# tan(phi / 2) = tan(phi0 / 2) * exp(-s / L): the tractrix
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	var leg := PackedVector3Array([Vector3.ZERO])
	_line(Vector3.ZERO, Vector3(0.0, 0.0, 15.0), leg)
	_drive(t, leg, 0.0)
	var after := PackedVector3Array()
	_line(Vector3(0.0, 0.0, 15.0), Vector3(LEN, 0.0, 15.0), after)
	lg = _drive(t, after)
	var phi_1 := PI * 0.5 - float(t["yaw"])
	var want_1 := 2.0 * atan(exp(-1.0))
	after = PackedVector3Array()
	_line(Vector3(LEN, 0.0, 15.0), Vector3(LEN * 2.5, 0.0, 15.0), after)
	var lg2 := _drive(t, after)
	var phi_2 := PI * 0.5 - float(t["yaw"])
	var want_2 := 2.0 * atan(exp(-2.5))
	after = PackedVector3Array()
	_line(Vector3(LEN * 2.5, 0.0, 15.0), Vector3(15.0, 0.0, 15.0), after)
	var lg3 := _drive(t, after)
	for k: String in ["slip_field", "slip_seen", "bar", "dyaw", "aim"]:
		lg[k] = maxf(float(lg[k]), maxf(float(lg2[k]), float(lg3[k])))
	_clean("square corner", lg)
	ok("square corner: the trailer comes round on the tractrix (its angle to the new road after 1 and 2.5 drawbar lengths, within 1 %)",
		absf(phi_1 - want_1) < want_1 * 0.01 and absf(phi_2 - want_2) < want_2 * 0.01,
		"%.3f deg (tractrix %.3f), %.3f deg (tractrix %.3f)" % [rad_to_deg(phi_1), rad_to_deg(want_1), rad_to_deg(phi_2), rad_to_deg(want_2)])
	ok("square corner: it cuts inside the hitch's line, never outside it",
		(t["pos"] as Vector3).z < 15.0 + 1e-4 and (t["pos"] as Vector3).z > 15.0 - 0.05,
		"axle z %.4f at the end, the road at 15" % (t["pos"] as Vector3).z)

	# a circle: the trailer's own circle is smaller by the tractrix amount, the outer wheel turns more
	var R := 8.0
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	_drive(t, _circle(R, 2.0), NAN, true)
	var wl0 := float(t["wheel_angle_l"])
	var wr0 := float(t["wheel_angle_r"])
	var lap := _circle(R, 1.0)
	lg = _drive(t, lap, NAN, true)
	_clean("circle", lg)
	var r_t := Vector2((t["pos"] as Vector3).x, (t["pos"] as Vector3).z).length()
	var r_want := sqrt(R * R - LEN * LEN)
	ok("circle: the trailer tracks inside the hitch's circle by the tractrix amount (r_t^2 = r_h^2 - L^2, within 2 %)",
		absf(r_t - r_want) < r_want * 0.02, "trailer radius %.4f m, tractrix %.4f m, the hitch's %.1f m" % [r_t, r_want, R])
	var d_l := (float(t["wheel_angle_l"]) - wl0) * RADIUS
	var d_r := (float(t["wheel_angle_r"]) - wr0) * RADIUS
	# the hitch goes round with yaw falling (+X is left): a right-hand circle, the left wheel outside
	var out_want := TAU * (r_want + TRACK * 0.5)
	var in_want := TAU * (r_want - TRACK * 0.5)
	ok("circle: the outer wheel turns more than the inner, each by its own circle (within 1 %)",
		d_l > d_r and absf(d_l - out_want) < out_want * 0.01 and absf(d_r - in_want) < in_want * 0.01,
		"outer rolled %.3f m (its circle %.3f), inner %.3f m (%.3f)" % [d_l, out_want, d_r, in_want])
	ok("circle: wheel rotation is the distance the axle rolled over the radius (within 1 %)",
		absf((d_l + d_r) * 0.5 - float(lg["rolled"])) < float(lg["rolled"]) * 0.01 and absf(float(lg["rolled"]) - TAU * r_want) < TAU * r_want * 0.01,
		"mean wheel %.3f m, the axle's path %.3f m, its circle %.3f m" % [(d_l + d_r) * 0.5, float(lg["rolled"]), TAU * r_want])

	# an S-bend
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	lg = _drive(t, _s_bend(), NAN, true)
	_clean("S-bend", lg)
	var mean_w := (float(t["wheel_angle_l"]) + float(t["wheel_angle_r"])) * 0.5 * RADIUS
	ok("S-bend: wheel rotation is the distance rolled over the radius (within 1 %), and the two wheels differ by track x the turn",
		absf(mean_w - float(lg["rolled"])) < float(lg["rolled"]) * 0.01
		and absf((float(t["wheel_angle_r"]) - float(t["wheel_angle_l"])) * RADIUS - TRACK * float(lg["turned"])) < 0.002,
		"mean wheel %.3f m, the axle's path %.3f m; right-left %.4f m, track x turn %.4f m" % [
			mean_w, float(lg["rolled"]), (float(t["wheel_angle_r"]) - float(t["wheel_angle_l"])) * RADIUS, TRACK * float(lg["turned"])])


# --- 2. backing ---------------------------------------------------------------------------------------------------------

func _model_backing() -> void:
	# straight back, dead in line: the wheels turn backwards
	var t := KWheeled.new_trailer(LEN, RADIUS, TRACK)
	var fwd_pts := PackedVector3Array([Vector3.ZERO])
	_line(Vector3.ZERO, Vector3(0.0, 0.0, 10.0), fwd_pts)
	_drive(t, fwd_pts, 0.0)
	var w0 := float(t["wheel_angle_l"])
	var back := PackedVector3Array()
	_line(Vector3(0.0, 0.0, 10.0), Vector3(0.0, 0.0, 7.0), back)
	var lg := _drive(t, back)
	_clean("backing in line", lg)
	ok("backing: the wheels turn backwards by the distance over the radius (within 1 %)",
		absf((float(t["wheel_angle_l"]) - w0) + 3.0 / RADIUS) < 3.0 / RADIUS * 0.01 and float(t["roll"]) < 0.0 and float(t["speed"]) < 0.0,
		"turned %.4f rad over 3 m back, want %.4f" % [float(t["wheel_angle_l"]) - w0, -3.0 / RADIUS])

	# one shove of 3 m straight back in a single step, further than the drawbar is long: no flip
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	KWheeled.step(t, Vector3(0.0, 0.0, 10.0), DT, 0.0)
	KWheeled.step(t, Vector3(0.0, 0.0, 7.0), DT)
	ok("backing: a 3 m shove in one step (past the axle) pushes the trailer back, it does not flip end for end",
		absf(float(t["yaw"])) < deg_to_rad(1.0) and absf((t["pos"] as Vector3).z - (7.0 - LEN)) < 0.001 and absf(float(t["roll"]) + 3.0) < 0.001,
		"yaw %.3f deg, axle z %.4f (want %.4f), rolled %.4f m" % [rad_to_deg(float(t["yaw"])), (t["pos"] as Vector3).z, 7.0 - LEN, float(t["roll"])])

	# pushed back out of line, nothing known of the puller: it swings round over metres, never in a step
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	KWheeled.seat(t, Vector3(0.0, 0.0, 20.0), deg_to_rad(4.0))
	back = PackedVector3Array()
	_line(Vector3(0.0, 0.0, 20.0), Vector3(0.0, 0.0, 2.0), back)
	var first_m := PackedVector3Array()
	for i in range(40):
		first_m.append(back[i])
	lg = _drive(t, first_m)
	var yaw_1m := float(t["yaw"])
	var rest := PackedVector3Array()
	for i in range(40, back.size()):
		rest.append(back[i])
	var lg_b := _drive(t, rest)
	for k: String in ["slip_field", "slip_seen", "bar", "dyaw", "aim"]:
		lg[k] = maxf(float(lg[k]), float(lg_b[k]))
	_clean("pushed back out of line", lg)
	ok("pushed back out of line: it jack-knifes gradually (a few degrees more after the first metre, right round after 18 m)",
		absf(yaw_1m) > deg_to_rad(4.5) and absf(yaw_1m) < deg_to_rad(12.0) and absf(float(t["yaw"])) > deg_to_rad(150.0),
		"4.0 deg out of line at the start, %.2f deg after 1 m, %.1f deg after 18 m; most in one step %.3f deg" % [
			rad_to_deg(yaw_1m), rad_to_deg(float(t["yaw"])), rad_to_deg(float(lg["dyaw"]))])

	# the same push with the puller's heading known: the angle stops at 60 degrees and it says so
	t = KWheeled.new_trailer(LEN, RADIUS, TRACK)
	KWheeled.seat(t, Vector3(0.0, 0.0, 20.0), deg_to_rad(4.0))
	var worst := 0.0
	var worst_step := 0.0
	var at_m := -1.0
	var slip_free := 0.0
	var slip_held := 0.0
	var bar := 0.0
	for i in range(back.size()):
		var y0 := float(t["yaw"])
		KWheeled.step(t, back[i], DT, 0.0)
		worst = maxf(worst, absf(float(t["hitch_angle"])))
		worst_step = maxf(worst_step, absf(wrapf(float(t["yaw"]) - y0, -PI, PI)))
		bar = maxf(bar, absf(Vector2(back[i].x - (t["pos"] as Vector3).x, back[i].z - (t["pos"] as Vector3).z).length() - LEN))
		if bool(t["jackknifed"]):
			if at_m < 0.0:
				at_m = 20.0 - back[i].z
			slip_held = maxf(slip_held, float(t["slip"]))
		else:
			slip_free = maxf(slip_free, float(t["slip"]))
	ok("pushed back by a puller: the hitch angle stops at 60 degrees, `jackknifed` is reported, no heading jump, the drawbar holds",
		at_m > 2.0 and worst < deg_to_rad(60.01) and worst > deg_to_rad(59.9) and rad_to_deg(worst_step) < 10.0 and bar < 0.001
		and slip_free < 0.001 and slip_held > 0.001 and bool(t["jackknifed"]),
		"jack-knifed after %.2f m of pushing; widest angle %.3f deg; most in one step %.3f deg; slip %s before, %s a step while held" % [
			at_m, rad_to_deg(worst), rad_to_deg(worst_step), _mm(slip_free), _mm(slip_held)])
	# drawn forward again it comes straight, with no slip
	var pull := PackedVector3Array()
	_line(Vector3(0.0, 0.0, 2.0), Vector3(0.0, 0.0, 22.0), pull)
	lg = _drive(t, pull, 0.0)
	ok("drawn forward again the jack-knife comes out, without slip",
		not bool(t["jackknifed"]) and absf(float(t["hitch_angle"])) < deg_to_rad(0.1) and float(lg["slip_field"]) < 0.001 and not bool(lg["jack"]),
		"hitch angle %.4f deg after 20 m; slip %s" % [rad_to_deg(float(t["hitch_angle"])), _mm(float(lg["slip_field"]))])


# --- 3. teleports -------------------------------------------------------------------------------------------------------

func _model_teleport() -> void:
	var t := KWheeled.new_trailer(LEN, RADIUS, TRACK)
	KWheeled.step(t, Vector3(5.0, 1.0, 5.0), DT, PI * 0.5)
	var p: Vector3 = t["pos"]
	ok("the first step seats the trailer straight behind the hitch",
		bool(t["reseated"]) and p.distance_to(Vector3(5.0 - LEN, 1.0, 5.0)) < 1e-4 and absf(float(t["yaw"]) - PI * 0.5) < 1e-6, "axle %s yaw %.2f deg" % [str(p), rad_to_deg(float(t["yaw"]))])
	var pts := PackedVector3Array()
	_line(Vector3(5.0, 1.0, 5.0), Vector3(9.0, 1.0, 7.0), pts)
	_drive(t, pts)
	var wl := float(t["wheel_angle_l"])
	KWheeled.step(t, Vector3(-60.0, 3.0, 40.0), DT, PI)
	p = t["pos"]
	ok("a teleport (the hitch 80 m away in one step) re-seats it straight behind the hitch: nothing dragged, nothing rolled",
		bool(t["reseated"]) and p.distance_to(Vector3(-60.0, 3.0, 40.0 + LEN)) < 1e-4 and absf(absf(float(t["yaw"])) - PI) < 1e-6
		and float(t["roll"]) == 0.0 and float(t["slip"]) == 0.0 and float(t["wheel_angle_l"]) == wl,
		"axle %s yaw %.2f deg" % [str(p), rad_to_deg(float(t["yaw"]))])
	KWheeled.step(t, Vector3(-60.0, 3.0, 39.5), DT, PI)
	ok("and it rolls again from there", not bool(t["reseated"]) and absf(float(t["roll"]) - 0.5) < 1e-4, "rolled %.4f m" % float(t["roll"]))
	# with no heading given, a teleport keeps the trailer's own
	KWheeled.step(t, Vector3(100.0, 0.0, 100.0), DT)
	ok("a teleport with no puller heading keeps the trailer's own heading",
		bool(t["reseated"]) and (t["pos"] as Vector3).distance_to(Vector3(100.0, 0.0, 100.0 + LEN)) < 1e-3, str(t["pos"]))


# --- 4. the wagon -------------------------------------------------------------------------------------------------------

func _model_wagon() -> void:
	var bar := 2.4
	var base := 2.6
	var w := KWheeled.new_wagon(bar, base, 0.40, TRACK, 0.55)
	var pts := PackedVector3Array([Vector3.ZERO])
	_line(Vector3.ZERO, Vector3(0.0, 0.0, 15.0), pts)
	var lg := _drive(w, pts, 0.0)
	_clean("wagon, straight: rear axle", lg)
	_clean("wagon, straight: front axle", lg["front"] as Dictionary)
	ok("wagon, straight: the smaller front wheels turn more than the rear, each by distance over its own radius (within 1 %)",
		absf(float(w["wheel_angle_fl"]) - 15.0 / 0.40) < 15.0 / 0.40 * 0.01 and absf(float(w["wheel_angle_l"]) - 15.0 / 0.55) < 15.0 / 0.55 * 0.01
		and absf(float(w["steer"])) < 1e-6,
		"front %.3f rad (want %.3f), rear %.3f rad (want %.3f)" % [float(w["wheel_angle_fl"]), 15.0 / 0.40, float(w["wheel_angle_l"]), 15.0 / 0.55])
	# a square corner
	pts = PackedVector3Array()
	_line(Vector3(0.0, 0.0, 15.0), Vector3(20.0, 0.0, 15.0), pts)
	lg = _drive(w, pts)
	_clean("wagon, square corner: rear axle", lg)
	_clean("wagon, square corner: front axle", lg["front"] as Dictionary)
	ok("wagon, square corner: the turntable never reaches its lock, and the wagon ends straight behind the hitch",
		not bool(lg["jack"]) and absf(float(w["steer"])) < deg_to_rad(1.0) and absf(float(w["yaw"]) - PI * 0.5) < deg_to_rad(1.0),
		"steer %.3f deg, heading %.3f deg at the end" % [rad_to_deg(float(w["steer"])), rad_to_deg(float(w["yaw"]))])
	# a circle: two tractrix links, each inside the last, the turntable held over
	var R := 9.0
	w = KWheeled.new_wagon(bar, base, 0.40, TRACK, 0.55)
	_drive(w, _circle(R, 2.0), NAN, true)
	lg = _drive(w, _circle(R, 1.0), NAN, true)
	_clean("wagon, circle: rear axle", lg)
	_clean("wagon, circle: front axle", lg["front"] as Dictionary)
	var r_f := Vector2((w["front_pos"] as Vector3).x, (w["front_pos"] as Vector3).z).length()
	var r_r := Vector2((w["pos"] as Vector3).x, (w["pos"] as Vector3).z).length()
	var r_f_want := sqrt(R * R - bar * bar)
	var r_r_want := sqrt(r_f_want * r_f_want - base * base)
	ok("wagon, circle: the front axle tracks inside the hitch and the rear inside the front, each by the tractrix amount (within 2 %)",
		absf(r_f - r_f_want) < r_f_want * 0.02 and absf(r_r - r_r_want) < r_r_want * 0.02,
		"front %.4f m (tractrix %.4f), rear %.4f m (tractrix %.4f), the hitch's %.1f m" % [r_f, r_f_want, r_r, r_r_want, R])
	var steer_want := asin(base / r_f_want)
	ok("wagon, circle: the front axle is turned on its turntable by asin(wheelbase / its circle) (within 2 %)",
		absf(absf(float(w["steer"])) - steer_want) < steer_want * 0.02, "steer %.3f deg, want %.3f" % [rad_to_deg(absf(float(w["steer"]))), rad_to_deg(steer_want)])
	# an S-bend, and back
	w = KWheeled.new_wagon(bar, base, 0.40, TRACK, 0.55)
	lg = _drive(w, _s_bend(), NAN, true)
	_clean("wagon, S-bend: rear axle", lg)
	_clean("wagon, S-bend: front axle", lg["front"] as Dictionary)
	pts = PackedVector3Array()
	_line(Vector3(0.0, 0.0, 36.0), Vector3(0.0, 0.0, 33.0), pts)
	var wl0 := float(w["wheel_angle_l"])
	lg = _drive(w, pts)
	ok("wagon, backing 3 m: no heading jump on either axle, the wheels turn backwards",
		rad_to_deg(float(lg["dyaw"])) < 10.0 and rad_to_deg(float((lg["front"] as Dictionary)["dyaw"])) < 10.0 and float(w["wheel_angle_l"]) < wl0
		and float(lg["bar"]) < 0.001 and float((lg["front"] as Dictionary)["bar"]) < 0.001,
		"most in a step: body %.3f deg, front axle %.3f deg; rear wheel %.3f rad" % [
			rad_to_deg(float(lg["dyaw"])), rad_to_deg(float((lg["front"] as Dictionary)["dyaw"])), float(w["wheel_angle_l"]) - wl0])
	KWheeled.step(w, Vector3(300.0, 0.0, 0.0), DT, 0.0)
	ok("wagon: a teleport re-seats both axles straight behind the hitch",
		bool(w["reseated"]) and (w["front_pos"] as Vector3).distance_to(Vector3(300.0, 0.0, -bar)) < 1e-3
		and (w["pos"] as Vector3).distance_to(Vector3(300.0, 0.0, -bar - base)) < 1e-3 and absf(float(w["steer"])) < 1e-6,
		"front %s rear %s" % [str(w["front_pos"]), str(w["pos"])])


# --- 5. the state on a node ---------------------------------------------------------------------------------------------

func _on_a_node() -> void:
	# a hand cart as a caller would build it: two wheel nodes named as the trailer packs name theirs, the axle 0.3 m
	# behind the node's origin, pulled by a hand 0.9 m up
	var cart := Node3D.new()
	root.add_child(cart)
	var wl := Node3D.new()
	wl.name = "Pivot_Wheel_L"
	wl.position = Vector3(0.45, 0.35, -0.3)
	cart.add_child(wl)
	var wr := Node3D.new()
	wr.name = "Pivot_Wheel_R"
	wr.position = Vector3(-0.45, 0.35, -0.3)
	cart.add_child(wr)
	var grip := Node3D.new()
	grip.name = "Grip"
	grip.position = Vector3(0.0, 0.9, 1.4)
	cart.add_child(grip)
	var rig := KWheeled.rig_of(cart, 0.0, 0.5, grip)
	ok("rig_of reads the wheels off the nodes: a left and a right, the axle 0.3 m behind the origin, the track, the radius, the hitch",
		(rig["wheels"] as Array).size() == 2 and absf(float(rig["axle_fwd"]) + 0.3) < 1e-5 and absf(float(rig["track"]) - 0.9) < 1e-5
		and absf(float(rig["radius"]) - 0.35) < 1e-5 and not bool(rig["four"]) and absf(float(rig["hitch_fwd"]) - 1.4) < 1e-5,
		"axle_fwd %.3f track %.3f radius %.3f hitch_fwd %.3f" % [float(rig["axle_fwd"]), float(rig["track"]), float(rig["radius"]), float(rig["hitch_fwd"])])
	var st := KWheeled.new_trailer(float(rig["hitch_fwd"]) - float(rig["axle_fwd"]), float(rig["radius"]), float(rig["track"]))
	# a slope rising 1 in 10 along +X; the hand walks +Z then turns up the slope
	var ground := func(x: float, _z: float) -> float: return x * 0.1
	var pts := PackedVector3Array([Vector3(0.0, 0.9, 0.0)])
	_line(Vector3(0.0, 0.9, 0.0), Vector3(0.0, 0.9, 6.0), pts)
	var up := PackedVector3Array()
	_line(Vector3(0.0, 0.0, 6.0), Vector3(8.0, 0.0, 6.0), up)
	for p in up:
		pts.append(Vector3(p.x, p.x * 0.1 + 0.9, p.z))
	var worst_axle := 0.0
	var worst_grip := 0.0
	var worst_grip_flat := 0.0
	for p in pts:
		KWheeled.step(st, p, DT)
		KWheeled.pose_node(st, cart, rig, ground)
		var axle_w := (wl.global_position + wr.global_position) * 0.5
		var a: Vector3 = st["pos"]
		worst_axle = maxf(worst_axle, Vector2(axle_w.x - a.x, axle_w.z - a.z).length())
		worst_grip = maxf(worst_grip, grip.global_position.distance_to(p))
		if p.z < 5.9:
			worst_grip_flat = maxf(worst_grip_flat, grip.global_position.distance_to(p))
	ok("pose_node: the node's axle is on the model's axle, and its hitch point on the hitch (to 1 mm on the flat, 8 cm up a 1 in 10 slope)",
		worst_axle < 0.002 and worst_grip_flat < 0.001 and worst_grip < 0.08,
		"axle off by at most %.4f m; the hitch point by %.4f m on the flat, %.4f m on the slope" % [worst_axle, worst_grip_flat, worst_grip])
	var nose_up := cart.global_transform.basis.z.y
	ok("pose_node: the bed is pitched between the axle and the hitch (nose up, climbing 1 in 10), the wheels on the ground",
		absf(nose_up - sin(atan(0.1))) < 0.01 and absf((wl.global_position.y + wr.global_position.y) * 0.5 - ((st["pos"] as Vector3).x * 0.1 + 0.35)) < 0.002,
		"forward axis rises %.4f (the slope %.4f); hubs %.4f m over the ground under them" % [
			nose_up, sin(atan(0.1)), (wl.global_position.y + wr.global_position.y) * 0.5 - (st["pos"] as Vector3).x * 0.1])
	var spin_l := atan2(wl.transform.basis.y.z, wl.transform.basis.y.y)
	var spin_r := atan2(wr.transform.basis.y.z, wr.transform.basis.y.y)
	ok("pose_node: each wheel node is turned to its wheel's angle about its axle",
		absf(wrapf(spin_l - float(st["wheel_angle_l"]), -PI, PI)) < 1e-4 and absf(wrapf(spin_r - float(st["wheel_angle_r"]), -PI, PI)) < 1e-4
		and absf(float(st["wheel_angle_l"]) - float(st["wheel_angle_r"])) > 0.5,
		"left %.3f rad, right %.3f rad" % [float(st["wheel_angle_l"]), float(st["wheel_angle_r"])])
	# the same along that slope, its left side up it, and over a kerb of 12 cm; then up a street of 1 in 1
	var leaning := rig.duplicate()
	leaning["lean"] = true
	var kerb := func(x: float, z: float) -> float: return x * 0.1 + (0.12 if z > 1.5 else 0.0)
	var gaps := {}                  # with "lean" and without: the least and the most that is between the ground and a wheel's rim over it
	for r: Dictionary in [leaning, rig]:
		var on := KWheeled.new_trailer(float(rig["hitch_fwd"]) - float(rig["axle_fwd"]), float(rig["radius"]), float(rig["track"]))
		var least := INF
		var most := -INF
		var way := PackedVector3Array()
		_line(Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 6.0), way)
		for p in way:
			KWheeled.step(on, Vector3(p.x, float(kerb.call(p.x, p.z)) + 0.9, p.z), DT)
			KWheeled.pose_node(on, cart, r, kerb)
			for w: Node3D in [wl, wr]:
				var gap := INF
				var b := w.global_transform.basis
				for k in 315:          # (all round its rim as it stands, leaning, every 7 mm of it)
					var q := w.global_position + (b.y * cos(k * 0.02) + b.z * sin(k * 0.02)) * 0.35
					gap = minf(gap, q.y - float(kerb.call(q.x, q.z)))
				least = minf(least, gap)
				most = maxf(most, gap)
		gaps[r.has("lean")] = Vector2(least, most)
	ok("pose_node with lean in the rig: each wheel stands on the ground under itself along a slope, and climbs a kerb with no more than its edge in the rim (6 cm; without it 16)",
		gaps[true].x > -0.06 and gaps[true].y < 0.01 and gaps[false].x < -0.15,
		"from %.3f to %.3f m over it; without from %.3f to %.3f" % [gaps[true].x, gaps[true].y, gaps[false].x, gaps[false].y])
	var steep := func(_x: float, z: float) -> float: return z
	var tips := []
	for r: Dictionary in [rig, rig.merged({"pitch_max": 1.2})]:
		var on := KWheeled.new_trailer(1.0, float(rig["radius"]), float(rig["track"]))
		KWheeled.step(on, Vector3(0.0, 1.9, 1.0), DT)
		KWheeled.pose_node(on, cart, r, steep)
		tips.append(asin(cart.global_transform.basis.z.y))
	ok("pose_node with pitch_max in the rig: the bed tips as far as a street of 1 in 1 is steep, and else no further than 0.6 rad",
		absf(tips[0] - 0.6) < 1e-3 and tips[1] > 0.7, "%.3f and %.3f rad" % [tips[0], tips[1]])
	cart.free()


# --- 6. through the caravan spawner -------------------------------------------------------------------------------------

func _flat(v: Vector3) -> Vector2:
	return Vector2(v.x, v.z)


# the trailer's fixed axle (the rear pair of its wheel nodes; a sledge: its origin) and its heading, off its transforms
func _trailer_axle(trl: Dictionary, troot: Node3D) -> Dictionary:
	var flip := -1.0 if absf(float(trl.get("yaw_offset", 0.0))) > 1.5 else 1.0
	var fz := troot.global_transform.basis.z * flip
	var heading := atan2(fz.x, fz.z)
	var f2 := Vector2(sin(heading), cos(heading))
	var wheels: Array = trl.get("wheels", []) as Array
	var pts: Array = []
	for w_v: Variant in wheels:
		var wn := w_v as Node3D
		if wn != null and String(wn.name).begins_with("Pivot_Wheel_"):
			pts.append(_flat(wn.global_position))
	if pts.size() < 2:
		return {"axle": _flat(troot.global_position), "yaw": heading, "four": false}
	var o := _flat(troot.global_position)
	var left2 := Vector2(cos(heading), -sin(heading))
	var lo := INF
	var hi := -INF
	for p: Vector2 in pts:
		lo = minf(lo, (p - o).dot(f2))
		hi = maxf(hi, (p - o).dot(f2))
	var four := hi - lo > 0.6
	var sum := Vector2.ZERO
	var n := 0
	var f_left := Vector2.ZERO
	var f_right := Vector2.ZERO
	for p: Vector2 in pts:
		if not four or (p - o).dot(f2) < (lo + hi) * 0.5:
			sum += p
			n += 1
		elif (p - o).dot(left2) > 0.0:
			f_left = p
		else:
			f_right = p
	var out := {"axle": sum / float(n), "yaw": heading, "four": four}
	if four:
		# the front axle as its two wheels stand: its centre, and the heading square to the line between them
		var across := f_left - f_right
		out["front_axle"] = (f_left + f_right) * 0.5
		out["front_yaw"] = atan2(-across.y, across.x)
	return out


func _through_the_spawner() -> void:
	var sp := Spawner.new()
	root.add_child(sp)
	# 30 m north, a square corner, 30 m on; 1.6 m/s at 30 frames a second
	var track := PackedVector3Array([Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 30.0), Vector3(30.0, 0.0, 30.0)])
	var speed := 1.6
	var dt := 1.0 / 30.0
	for preset: String in ["jimjam_royal_howdah", "ardent_mountain_gun", "yuni_high_wagon", "fellgang_vardo"]:
		var rig: Dictionary = sp.spawn_hitched_rig(preset)
		var troot := rig.get("trailer_root") as Node3D
		var broot := rig.get("beast_root") as Node3D
		if troot == null or broot == null:
			ok("spawner, %s: the hitched rig spawns with its trailer" % preset, false, "no trailer (the vehicle packs are Git LFS files)")
			continue
		var trl: Dictionary = rig["trailer"]
		var wb := float(trl["wheelbase_m"])
		var worst_slip := 0.0
		var worst_slip_at := 0.0
		var worst_yaw := 0.0
		var beast_off := 0.0
		var gap_straight := 0.0
		var rolled := 0.0
		var turned := 0.0
		var spun := 0.0
		var prev := {}
		var prev_spin := 0.0
		var rear_wheel: Node3D = null
		var rear_side := 0.0     # metres to the left (+) or right (-) of the axle's centre
		var front_slip := 0.0
		var steer_most := 0.0    # as the front wheels are drawn
		var steer_end := 0.0
		var steer_model := 0.0   # as the model has it
		var s := 6.0
		while s < 52.0:
			sp.pose_along_polyline(rig, track, s, speed, dt)
			var want_b: Vector3 = Spawner._sample_polyline(track, s)["pos"]
			beast_off = maxf(beast_off, broot.global_position.distance_to(want_b))
			var now := _trailer_axle(trl, troot)
			var kin: Dictionary = trl.get("kin", {}) as Dictionary
			if kin.has("front_yaw"):
				# the heading the front axle has in the model (a rig may be drawn turned less far: its lock)
				now["model_front_yaw"] = float(kin["front_yaw"])
				steer_model = maxf(steer_model, absf(float(kin["steer"])))
			if rear_wheel == null:
				# the wheel furthest back (a fixed-axle wheel), to watch it turn
				var best := INF
				for w_v: Variant in (trl.get("wheels", []) as Array):
					var wn := w_v as Node3D
					if wn != null and String(wn.name).begins_with("Pivot_Wheel_"):
						var along := (_flat(wn.global_position) - _flat(troot.global_position)).dot(Vector2(sin(float(now["yaw"])), cos(float(now["yaw"]))))
						if along < best - 0.01:
							best = along
							rear_wheel = wn
							rear_side = (_flat(wn.global_position) - (now["axle"] as Vector2)).dot(Vector2(cos(float(now["yaw"])), -sin(float(now["yaw"]))))
			var spin_now := atan2(rear_wheel.transform.basis.y.z, rear_wheel.transform.basis.y.y) if rear_wheel != null else 0.0
			if not prev.is_empty():
				var dyaw := wrapf(float(now["yaw"]) - float(prev["yaw"]), -PI, PI)
				var mid := float(prev["yaw"]) + dyaw * 0.5
				var d: Vector2 = (now["axle"] as Vector2) - (prev["axle"] as Vector2)
				var lat := absf(d.x * cos(mid) - d.y * sin(mid))
				if lat > worst_slip:
					worst_slip = lat
					worst_slip_at = s
				worst_yaw = maxf(worst_yaw, absf(dyaw))
				rolled += d.x * sin(mid) + d.y * cos(mid)
				turned += dyaw
				spun += wrapf(spin_now - prev_spin, -PI, PI)
				if bool(now["four"]) and bool(prev["four"]) and now.has("model_front_yaw") and prev.has("model_front_yaw"):
					var fdy := wrapf(float(now["model_front_yaw"]) - float(prev["model_front_yaw"]), -PI, PI)
					var fmid := float(prev["model_front_yaw"]) + fdy * 0.5
					var fd: Vector2 = (now["front_axle"] as Vector2) - (prev["front_axle"] as Vector2)
					front_slip = maxf(front_slip, absf(fd.x * cos(fmid) - fd.y * sin(fmid)))
					steer_end = wrapf(float(now["front_yaw"]) - float(now["yaw"]), -PI, PI)
					steer_most = maxf(steer_most, absf(steer_end))
			if s < 28.0:
				gap_straight = maxf(gap_straight, absf(_flat(broot.global_position).distance_to(_flat(troot.global_position)) - wb))
			prev = now
			prev_spin = spin_now
			s += speed * dt
		var step_m := speed * dt
		ok("spawner, %s: led round a square corner the trailer does not slide sideways (under 2 cm a step of %.1f cm)" % [preset, step_m * 100.0],
			worst_slip < 0.02, "worst sideways slip %.2f cm in a step, at %.1f m along the track (the corner is at 30 m)" % [worst_slip * 100.0, worst_slip_at])
		ok("spawner, %s: the beast keeps the track, the trailer rides its old distance behind on the straight, no heading jump" % preset,
			beast_off < 1e-3 and gap_straight < 0.02 and rad_to_deg(worst_yaw) < 10.0,
			"beast off the track by %.4f m; trailer origin %.3f m off its `wheelbase_m` behind; most turned in a step %.2f deg" % [
				beast_off, gap_straight, rad_to_deg(worst_yaw)])
		if rear_wheel != null:
			var r_wheel := float(Spawner._accum_local_transform(troot, rear_wheel).origin.y)
			var flip := -1.0 if absf(float(trl.get("yaw_offset", 0.0))) > 1.5 else 1.0
			# a wheel to the left of the axle's centre rolls less than the centre in a left turn, by its offset x the turn
			var want_m := rolled - rear_side * turned
			ok("spawner, %s: a fixed-axle wheel node turns by the distance it rolled over its radius (within 1 %%)" % preset,
				absf(spun * flip * r_wheel - want_m) < absf(want_m) * 0.01,
				"wheel %s (radius %.2f m, %.2f m %s of centre) turned %.2f rad = %.2f m; the axle's centre rolled %.2f m and turned %.1f deg: the wheel %.2f m" % [
					rear_wheel.name, r_wheel, absf(rear_side), "left" if rear_side > 0.0 else "right", spun * flip, spun * flip * r_wheel, rolled, rad_to_deg(turned), want_m])
		if bool(prev.get("four", false)):
			var lock := float((trl.get("wheel_rig", {}) as Dictionary).get("steer_max", 0.0))
			ok("spawner, %s: the wagon's front axle steers into the corner and comes straight again, its centre never sliding sideways (under 2 cm a step); its wheels are drawn turned as far as the model's lock" % preset,
				front_slip < 0.02 and steer_model > deg_to_rad(8.0) and absf(steer_end) < deg_to_rad(2.0)
				and steer_most < lock + deg_to_rad(0.5) and steer_most > minf(lock, steer_model) - deg_to_rad(0.5),
				"front axle's worst sideways slip %.2f cm a step; it steered up to %.1f deg; drawn up to %.1f deg (this model's lock %.1f deg), %.2f deg at the end" % [
					front_slip * 100.0, rad_to_deg(steer_model), rad_to_deg(steer_most), rad_to_deg(lock), rad_to_deg(steer_end)])
		# a jump down the track re-seats the trailer behind the beast
		sp.pose_along_polyline(rig, track, 8.0, speed, dt)
		var seat_gap := absf(_flat(broot.global_position).distance_to(_flat(troot.global_position)) - wb)
		var tz := troot.global_transform.basis.z * (-1.0 if absf(float(trl.get("yaw_offset", 0.0))) > 1.5 else 1.0)
		ok("spawner, %s: a jump back down the track re-seats the trailer straight behind the beast" % preset,
			seat_gap < 0.02 and absf(atan2(tz.x, tz.z)) < deg_to_rad(0.5) and absf(troot.global_position.x) < 0.02,
			"trailer %.3f m off its place, heading %.3f deg" % [seat_gap, rad_to_deg(atan2(tz.x, tz.z))])
		(rig["container"] as Node).free()
	sp.active_rigs.clear()
	sp.free()


# --- 7. through Skywatch's own rig step ---------------------------------------------------------------------------------

func _through_skywatch() -> void:
	var sim_script := load("res://skywatch/sw_sim_layer.gd") as GDScript
	if sim_script == null:
		ok("skywatch: the sim layer's script loads", false)
		return
	var sim := sim_script.new() as Node3D
	# a cart as _spawn_vehicle_proto_node leaves one (the farm cart's numbers: the axle 1.309 m behind the origin)
	var holder := Node3D.new()
	root.add_child(holder)
	var chassis := Node3D.new()
	holder.add_child(chassis)
	var axle := Node3D.new()
	axle.position = Vector3(0.0, 0.599, -1.309)
	chassis.add_child(axle)
	var ax_meta := {"node": axle, "radius": 0.599, "sign": 1.0, "angle": 0.0}
	holder.set_meta("chassis_node", chassis)
	holder.set_meta("wheel_axles", [ax_meta])
	holder.set_meta("yaw_offset", 0.0)
	holder.set_meta("lift_y", 0.0)
	holder.set_meta("beast_entry", {})
	holder.set_meta("beast_fwd", 1.85)
	var viewer := Vector3(0.0, 2.0, 20.0)
	# the sim's own motion: a road point along +Z to a square corner, then +X, its yaw the segment's (it snaps)
	var cart_mps := 66.0 / 60.0
	var dt := 1.0 / 30.0
	var worst_slip := 0.0
	var worst_yaw := 0.0
	var holder_off := 0.0
	var rolled := 0.0
	var prev_axle := Vector2.ZERO
	var prev_yaw := 0.0
	var have := false
	var angle_at_start := 0.0
	var s := 0.0
	while s < 30.0:
		var pos := Vector3(0.0, 0.0, 10.0 + s) if s < 12.0 else Vector3(s - 12.0, 0.0, 22.0)
		var yaw := 0.0 if s < 12.0 else PI * 0.5
		sim.call("_step_vehicle_rig_and_beast", holder, pos, yaw, true, dt, viewer)
		holder_off = maxf(holder_off, holder.global_position.distance_to(pos))
		var a3 := axle.global_position
		var fz := chassis.global_transform.basis.z
		var heading := atan2(fz.x, fz.z)
		if have:
			var dyaw := wrapf(heading - prev_yaw, -PI, PI)
			var mid := prev_yaw + dyaw * 0.5
			var d := Vector2(a3.x, a3.z) - prev_axle
			worst_slip = maxf(worst_slip, absf(d.x * cos(mid) - d.y * sin(mid)))
			worst_yaw = maxf(worst_yaw, absf(dyaw))
			rolled += d.x * sin(mid) + d.y * cos(mid)
		else:
			angle_at_start = float(ax_meta["angle"])
		prev_axle = Vector2(a3.x, a3.z)
		prev_yaw = heading
		have = true
		s += cart_mps * dt
	ok("skywatch: a cart taken round a square corner by the sim keeps its place on the sim's road point (headway and building clearance are measured there)",
		holder_off < 1e-4, "the vehicle node at most %.5f m from the sim's position" % holder_off)
	ok("skywatch: its axle does not slide sideways and its heading does not jump (under 2 cm and 10 degrees a step)",
		worst_slip < 0.02 and rad_to_deg(worst_yaw) < 10.0, "worst sideways slip %.2f cm a step, most turned in a step %.2f deg" % [worst_slip * 100.0, rad_to_deg(worst_yaw)])
	var turned_m := (float(ax_meta["angle"]) - angle_at_start) * 0.599
	ok("skywatch: its wheels turn by the distance the axle rolled over the radius (within 3 %)",
		absf(fposmod(rolled / 0.599, TAU) - fposmod(float(ax_meta["angle"]) - angle_at_start, TAU)) < 0.03 * rolled / 0.599 and rolled > 20.0,
		"the axle rolled %.2f m; the wheel's angle %.3f rad (mod a turn), want %.3f" % [rolled, fposmod(float(ax_meta["angle"]) - angle_at_start, TAU), fposmod(rolled / 0.599, TAU)])
	# parked, it stands on the sim's own pose
	sim.call("_step_vehicle_rig_and_beast", holder, Vector3(40.0, 0.0, 40.0), PI, false, dt, Vector3(40.0, 2.0, 45.0))
	var fz2 := chassis.global_transform.basis.z
	ok("skywatch: parked (and after a jump) the cart stands exactly on the sim's pose",
		holder.global_position.distance_to(Vector3(40.0, 0.0, 40.0)) < 1e-4 and absf(absf(atan2(fz2.x, fz2.z)) - PI) < 1e-4,
		"heading %.3f deg, wanted 180" % rad_to_deg(atan2(fz2.x, fz2.z)))
	holder.free()
	sim.free()
