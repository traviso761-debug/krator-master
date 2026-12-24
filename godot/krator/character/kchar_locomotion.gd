extends RefCounted
class_name KCharLocomotion
## Locomotion for a KCharFigure: the body's ground speed matched to a clip, a speed blend, and a lean into a turn.
## Pure maths (no nodes): KCharFigure (loco_set, _loco_blend) and krator/player_avatar.gd apply it.
##
## Clips play in place; skeleton.json keeps each loop's drift as `root_speed` (m/s on the base body). A figure's
## natural ground speed in a clip is root_speed.z x fig.stride x fig.cadence (CHILDREN.md, README "Giants"). Feet do
## not slide when the clip plays at rate = ground speed / natural speed. The ground speed is an INPUT (the body's own
## measured speed): nothing here moves a body.
##
## The decision on blending (2026-12-22): manual two-clip sampling with a shared gait phase, not an AnimationTree.
## - The figure steps its AnimationPlayer by hand (player.advance) and about forty call sites read the player
##   (is_playing, current_animation_position, has_animation, play): an active AnimationTree takes the player over, so
##   every one of those would have to change, for every figure, crowds included.
## - The bone passes after a clip (_after_clip: posture, look, arms, toes, cloth) write local poses with
##   set_bone_pose_rotation straight after the advance. Sampling a second clip with Animation.*_track_interpolate
##   (as seat_legs already does) and slerping onto what the player wrote happens at that same point, so the passes
##   run on the blended pose unchanged. No SkeletonModifier3D is involved (their poses exist only in skeleton_updated).
## - Phase lock: a gait clip is read at time = fposmod(phase + origin, 1) x length, with `origin` the clip's own
##   offset to "left foot furthest ahead" (phase_origin, measured once from the clip's leg tracks), so walk, jog and
##   run meet on the same foot whatever frame their authors started on. The player's clip (the lower gait of the
##   pair) is advanced by d(phase) x its length and the second clip is read at the same phase: they cannot drift.
## - The cost is one track interpolation per bone per frame in GDScript, so it is a flag: on for the player, off for
##   crowds (which use pick() below: one clip, rate matched, hysteresis between gaits).

const RATE_LO := 0.75                    # a gait's playback rate is kept inside these before the gait changes
const RATE_HI := 1.3
const STOP_SPEED := 0.25                 # m/s: under this a body stands (the idle clip)
const MIN_ROOT_SPEED := 0.05             # m/s: a clip slower than this is no gait (and never a divisor)
const PICK_MARGIN := 0.05                # pick(): another gait must be nearer by this much (log speed) to take over
const PAIR_HYST := 0.04                  # blend(): the pair is kept this share of a boundary speed past its ends
const LEAN_MAX := 0.14                   # rad (8 degrees): the most a body leans into a turn
const GRAVITY := 9.81
## the gaits in order, each with the clip names tried (the first the body has wins)
const GAITS := [["walk", ["walk"]], ["jog", ["jog", "ual_jog"]], ["run", ["run"]]]


## a clip's own forward root speed (m/s, base body), 0 when it has none. `clips` is skeleton.json's clip list
static func root_speed(clips: Array, clip: String) -> float:
	for c in clips:
		if c is Dictionary and String(c.get("name", "")) == clip and c.get("loop", true):
			var rs = c.get("root_speed")
			if rs is Array and (rs as Array).size() >= 3:
				return float(rs[2])
			return 0.0
	return 0.0


## the gait table of a body: [{gait, clip, speed (m/s on the ground at rate 1), period (s of one cycle at rate 1)}],
## slowest first. `scale` is fig.stride x fig.cadence for speed; a cycle lasts seconds / cadence. `has` (optional
## Callable(clip) -> bool) drops clips the body's animation library lacks
static func gaits(clips: Array, stride := 1.0, cadence := 1.0, has := Callable()) -> Array:
	var out := []
	for g in GAITS:
		for nm: String in g[1]:
			if has.is_valid() and not has.call(nm):
				continue
			var rs := root_speed(clips, nm)
			if rs < MIN_ROOT_SPEED:
				continue
			var secs := 1.0
			for c in clips:
				if c is Dictionary and String(c.get("name", "")) == nm:
					secs = maxf(0.05, float(c.get("seconds", 1.0)))
			out.append({"gait": String(g[0]), "clip": nm, "speed": rs * stride * cadence, "period": secs / maxf(cadence, 1e-3)})
			break
	out.sort_custom(func(a, b): return float(a["speed"]) < float(b["speed"]))
	return out


## the ground speed a gait wants at rate 1 (m/s), 0 when the body has no such gait: what a mover asks before it
## sets a citizen's pace ("what speed does walk want")
static func natural_speed(table: Array, gait := "walk") -> float:
	for g in table:
		if String(g["gait"]) == gait or String(g["clip"]) == gait:
			return float(g["speed"])
	return 0.0


## the span of ground speeds a gait covers without sliding: [lo, hi] m/s (empty when the body has no such gait)
static func speed_range(table: Array, gait := "walk") -> Array:
	var v := natural_speed(table, gait)
	return [v * RATE_LO, v * RATE_HI] if v > 0.0 else []


## the playback rate that matches `speed` on a clip whose natural speed is `natural`, inside [lo, hi]. A clip with no
## root speed (0, negative, NaN) plays at 1: never a division by zero
static func match_rate(speed: float, natural: float, lo := RATE_LO, hi := RATE_HI) -> float:
	if is_nan(speed) or is_nan(natural) or natural < MIN_ROOT_SPEED:
		return 1.0
	return clampf(absf(speed) / natural, lo, hi)


## one clip for a ground speed (crowds; the blend flag off). prev: the index pick() returned last time (-1 at first).
## -> {index (-1 = stand), clip ("" = the caller's idle), rate, slip (m/s the feet still slide: 0 inside the range)}.
## The gait in use is kept while its rate is inside [RATE_LO, RATE_HI]; outside, another takes over only if it is
## nearer in log speed by PICK_MARGIN, so a body on a boundary speed does not flicker
static func pick(table: Array, speed: float, prev := -1) -> Dictionary:
	speed = 0.0 if is_nan(speed) else absf(speed)
	if table.is_empty() or speed < STOP_SPEED:
		return {"index": -1, "clip": "", "rate": 1.0, "slip": 0.0}
	var best := prev if prev >= 0 and prev < table.size() else -1
	if best >= 0:
		var r := speed / float(table[best]["speed"])
		if r < RATE_LO or r > RATE_HI:
			var d0 := absf(log(r))
			for i in table.size():
				var d := absf(log(speed / float(table[i]["speed"])))
				if d < d0 - PICK_MARGIN:
					d0 = d
					best = i
	else:
		var dn := INF
		for i in table.size():
			var d := absf(log(speed / float(table[i]["speed"])))
			if d < dn:
				dn = d
				best = i
	var nat := float(table[best]["speed"])
	var rate := match_rate(speed, nat)
	return {"index": best, "clip": String(table[best]["clip"]), "rate": rate, "slip": absf(speed - nat * rate)}


## the 1D speed blend. prev: the pair index blend() returned last time (-1 at first).
## -> {index, a (the player's clip: the lower gait), b (the second clip, "" for none), w (b's weight 0..1; a's is
##    1 - w), b_idle (b is the idle clip: free running, not phase locked), rate (playback rate of the pair),
##    dphase (cycles per second of the shared gait phase), slip (m/s)}; index -1 and a "" = stand.
## Pair -1 is the start: the first gait with the idle clip over it (w = the idle's weight), the gait held at
## RATE_LO so the stride shortens with the weight. Pair i is gait i with gait i+1; the top gait has no b.
## The weight is linear in speed between the two natural speeds; the rate then corrects what a linear pose blend
## leaves (stride length and cycle time both blend), so the feet match the ground exactly inside a pair
static func blend(table: Array, speed: float, prev := -1, idle_clip := "idle") -> Dictionary:
	speed = 0.0 if is_nan(speed) else absf(speed)
	if table.is_empty() or speed < STOP_SPEED:
		return {"index": -1, "a": "", "b": "", "w": 0.0, "b_idle": false, "rate": 1.0, "dphase": 0.0, "slip": 0.0}
	var g0: Dictionary = table[0]
	var v0 := float(g0["speed"])
	var n := table.size()
	# the pair: kept past its ends by PAIR_HYST, else the one the speed lies in
	var i := -2
	if prev >= 0 and prev < n:
		var lo := float(table[prev]["speed"]) * (1.0 - PAIR_HYST)
		var hi := float(table[prev + 1]["speed"]) * (1.0 + PAIR_HYST) if prev + 1 < n else INF
		if speed >= lo and speed <= hi:
			i = prev
	if i == -2:
		i = 0
		while i + 1 < n and speed >= float(table[i + 1]["speed"]):
			i += 1
	var a: Dictionary = table[i]
	var va := float(a["speed"])
	var ta := float(a["period"])
	if i == 0 and speed < v0 * RATE_LO:
		# starting and stopping: the idle over the walk
		var wi := clampf(1.0 - speed / (v0 * RATE_LO), 0.0, 1.0)
		return {"index": 0, "a": String(a["clip"]), "b": idle_clip, "w": wi, "b_idle": true, "rate": RATE_LO,
			"dphase": RATE_LO / ta, "slip": 0.0}
	if i + 1 >= n or speed <= va:
		var r1 := match_rate(speed, va)
		return {"index": i, "a": String(a["clip"]), "b": "", "w": 0.0, "b_idle": false, "rate": r1,
			"dphase": r1 / ta, "slip": absf(speed - va * r1)}
	var b: Dictionary = table[i + 1]
	var vb := float(b["speed"])
	var tb := float(b["period"])
	var w := clampf((speed - va) / maxf(vb - va, 1e-4), 0.0, 1.0)
	var period := lerpf(ta, tb, w)
	var nat := lerpf(va * ta, vb * tb, w) / period        # stride length over cycle time
	var rate := match_rate(speed, nat)
	return {"index": i, "a": String(a["clip"]), "b": String(b["clip"]), "w": w, "b_idle": false, "rate": rate,
		"dphase": rate / period, "slip": absf(speed - nat * rate)}


## the shared gait phase (0..1) stepped by dt
static func advance_phase(phase: float, dphase: float, dt: float) -> float:
	return fposmod(phase + dphase * maxf(dt, 0.0), 1.0)


## the time (s) to read a clip of `length` s at gait phase `phase`, its own cycle starting `origin` (0..1) in
static func clip_time(phase: float, length: float, origin := 0.0) -> float:
	return fposmod(phase + origin, 1.0) * length


## the gait phase a clip is at, `t` s into it (the inverse of clip_time)
static func phase_of(t: float, length: float, origin := 0.0) -> float:
	return fposmod(t / maxf(length, 1e-4) - origin, 1.0)


## where in a cycle (0..1) a signal sampled evenly over one cycle peaks, by its first harmonic. The figure feeds it
## "left foot ahead of right foot" over a gait clip: the result is that clip's `origin`. 0 for a flat signal
static func phase_origin(samples: PackedFloat32Array) -> float:
	var n := samples.size()
	if n < 4:
		return 0.0
	var re := 0.0
	var im := 0.0
	var mean := 0.0
	for k in n:
		mean += samples[k]
	mean /= float(n)
	for k in n:
		var a := TAU * float(k) / float(n)
		re += (samples[k] - mean) * cos(a)
		im += (samples[k] - mean) * sin(a)
	if re * re + im * im < 1e-10:
		return 0.0
	return fposmod(atan2(im, re) / TAU, 1.0)


## the lean into a turn (rad about the body's forward axis, positive = toward the body's left, +X): the angle whose
## tangent is the centripetal acceleration over gravity, within LEAN_MAX. yaw_rate (rad/s) positive = turning left
## (counter-clockwise seen from above, as atan2(vx, vz) grows)
static func lean_angle(speed: float, yaw_rate: float, gravity := GRAVITY) -> float:
	if is_nan(speed) or is_nan(yaw_rate) or speed < STOP_SPEED:
		return 0.0
	return clampf(atan(speed * yaw_rate / maxf(gravity, 0.1)), -LEAN_MAX, LEAN_MAX)


## a value eased toward a target at `rate` per second (frame-rate independent)
static func ease_to(v: float, target: float, dt: float, rate := 8.0) -> float:
	return target if dt < 0.0 else v + (target - v) * (1.0 - exp(-rate * dt))
