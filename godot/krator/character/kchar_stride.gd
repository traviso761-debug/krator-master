extends RefCounted
## Legs that keep up with the ground. A clip carries its figure at one speed of its own: as fast as the foot on the floor goes
## back under the hips. At any other the feet slide, so a figure on its legs takes its clip by the speed it really goes at,
## and plays it at (that speed / the clip's own).
##
## The clip's own speed is measured here on the figure's own legs, once for each clip: a tall man's walk covers half as much
## again as a short one's, and what skeleton.json says of a clip (root_speed) is up to half out.
##
##   legs = KCharStride.new(fig)                   # one for each figure, kept as long as the figure
##   var p := legs.pace(metres_a_second)           # [clip, rate]
##   if fig._clip != p[0]: legs.change(p[0])       # in place of fig.play: the same foot goes on being the one that bears
##   legs.step(dt, p[1])                           # in place of fig._process
## Where something else has the figure's clock, that takes the rate and the time gone (a fighter's brain: kcombat_brain.gd legs_rate, legs_dt).

const WALK_TO := 2.9            # m/s on legs a metre long, and with the root of their length on others: a walk up to here, then a run
const KEEP := 0.9               # and a walk again under this much of it, so a speed near the line does not flicker between the two
const SLOWEST := 0.4            # a clip slower than this looks stopped, not slow
const FASTEST := 1.6            # five steps a second, a sprinter's most: past 9 m/s a man's feet slide again, for want of a longer stride
const SAMPLES := 48
const BEARS := 0.02             # a foot this near the lowest it gets, metres, is on the floor
const SIDES := ["Left", "Right"]

var fig: KCharFigure
var _of := {}                   # clip -> [metres a second at its plain pace, where in it (0 to 1) the left foot is under the hips]
var _shape: Dictionary          # the figure's joints as they were when that was measured
var _leg := 1.0                 # hip to ankle, metres


func _init(figure: KCharFigure) -> void:
	fig = figure


## the clip for legs that go at `speed` over the ground, metres a second, and how fast it plays: [clip, rate]
func pace(speed: float) -> Array:
	if speed <= 0.0 and fig._clip in ["walk", "run"]:
		return [fig._clip, SLOWEST]            # (at a corner of its way a body ends a leg on a part of a step, and says no speed: its gait goes on)
	_fit()
	var line := WALK_TO * sqrt(_leg) * (KEEP if fig._clip == "run" else 1.0)
	var clip := "run" if speed > line and fig.player.has_animation("run") else "walk"
	return [clip, rate(clip, speed)]


## how fast `clip` plays for its feet to hold at `speed`; 1 for a clip that goes nowhere
func rate(clip: String, speed: float) -> float:
	var own: float = _own(clip)[0]
	return clampf(speed / own, SLOWEST, FASTEST) if own > 0.1 else 1.0


## the figure put into `clip`: from one gait into another at the same point of the stride, else with a foot under the hips
func change(clip: String) -> void:
	var from := fig._clip
	var at := 0.0
	if from in ["walk", "run"] and fig.player.is_playing():
		at = fig.player.current_animation_position / fig.player.current_animation_length - float(_own(from)[1])
	fig.play(clip)
	if clip in ["walk", "run"] and fig._clip == clip:
		fig.player.seek(fposmod(at + float(_own(clip)[1]), 1.0) * fig.player.current_animation_length)


## the figure stepped, its clip at `rate`. A long frame is cut short for the cloth's sake, but not for the legs, or they
## would slide under a body moved the whole way; and the cloth, the eyes and the mouth keep their own time at any rate
func step(dt: float, rate_now := 1.0) -> void:
	var cut := clampf(dt, 0.0, 0.05 if fig.cloth else 0.25)
	fig.player.speed_scale = rate_now * (minf(dt, 0.25) / cut if cut > 0.0 else 1.0)
	fig._process(cut)
	fig.player.speed_scale = 1.0


func _fit() -> void:
	if is_same(_shape, fig.morph):
		return
	_shape = fig.morph                         # (a new one each time the figure is dressed or its sliders move)
	_of.clear()
	var t: Array = _shape["t"]
	_leg = fig.size * ((t[fig.skeleton.find_bone("LeftLeg")] as Vector3).length() + (t[fig.skeleton.find_bone("LeftFoot")] as Vector3).length())


func _own(clip: String) -> Array:
	_fit()
	if not _of.has(clip):
		_of[clip] = _measure(clip) if fig.player.has_animation(clip) else [0.0, 0.0]
	return _of[clip]


# the clip run through on the figure's joints: how far the foot on the floor goes back, over how long it is there
func _measure(clip: String) -> Array:
	var sk := fig.skeleton
	var a := fig.player.get_animation(clip)
	var t: Array = _shape["t"]
	var rest := KChar.fk(fig.skel, t)
	var floor_y := -sk.position.y / fig.size
	var hips := sk.find_bone("Hips")
	var hips_at: Vector3 = KChar._v(fig.skel["joints"][hips]["t"])
	var hips_go := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var turns := {}
	var legs := []
	for side: String in SIDES:
		var leg: Array[int] = [hips]
		for joint: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			leg.append(sk.find_bone(side + joint))
		for b in leg:
			turns[b] = a.find_track(NodePath("Skeleton3D:" + sk.get_bone_name(b)), Animation.TYPE_ROTATION_3D)
		# the sole's heel and ball, which the foot carries, and the end of the toes, which they carry
		var ankle: Vector3 = rest["P"][leg[3]]
		var ball: Vector3 = rest["P"][leg[4]]
		var foot_q: Quaternion = (rest["R"][leg[3]] as Quaternion).inverse()
		var toe_q: Quaternion = (rest["R"][leg[4]] as Quaternion).inverse()
		legs.append({"bones": leg, "sole": [foot_q * Vector3(0, floor_y - ankle.y, -0.045),
			foot_q * Vector3(ball.x - ankle.x, floor_y - ankle.y, ball.z - ankle.z), toe_q * Vector3(0, floor_y - ball.y, 0.055)]})
	var at := []                               # for each sample, each leg's three points of the sole and its hip joint
	var low := INF
	for s in SAMPLES:
		var when := a.length * s / SAMPLES
		var row := []
		for leg: Dictionary in legs:
			var g := Transform3D.IDENTITY
			for k in 5:
				var b: int = leg["bones"][k]
				var q: Quaternion = a.rotation_track_interpolate(turns[b], when) if turns[b] >= 0 else KChar._q(fig.skel["joints"][b]["r"])
				var o: Vector3 = t[b]
				if k == 0 and hips_go >= 0:
					o = (a.position_track_interpolate(hips_go, when) - hips_at) * fig.hips_k
				g = g * Transform3D(Basis(q), o)
				if k == 1:
					row.append(g.origin)
				elif k == 3:
					row.append(g * (leg["sole"][0] as Vector3))
					row.append(g * (leg["sole"][1] as Vector3))
				elif k == 4:
					row.append(g * (leg["sole"][2] as Vector3))
		for i in [1, 2, 3, 5, 6, 7]:
			low = minf(low, (row[i] as Vector3).y)
		at.append(row)
	var back := 0.0
	var n := 0
	var under := INF
	var phase := 0.0
	for s in SAMPLES:
		for i0: int in [0, 4]:
			var on := i0 + 1
			for i in [i0 + 2, i0 + 3]:
				if (at[s][i] as Vector3).y < (at[s][on] as Vector3).y:
					on = i
			var p: Vector3 = at[s][on]
			if p.y > low + BEARS:
				continue
			back += p.z - (at[(s + 1) % SAMPLES][on] as Vector3).z
			n += 1
			if i0 == 0 and absf(p.z - (at[s][0] as Vector3).z) < under:
				under = absf(p.z - (at[s][0] as Vector3).z)
				phase = float(s) / SAMPLES
	return [back / (n * a.length / SAMPLES) * fig.size * fig.cadence if n > 0 else 0.0, phase]
