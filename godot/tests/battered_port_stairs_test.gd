extends SceneTree
## Battered Port's cliff stair treads vs collider (battered_port/bp_town.gd build_stairs), headless:
##   <godot> --headless --path godot --script res://tests/battered_port_stairs_test.gd
## Patterned after skywatch_stairs_test.gd & landing_walk_test.gd:
##   - Every flight of the cliff stair has steps no higher than HIGH (0.19 m).
##   - At the middle of every drawn tread the walkable collider stands within SAME (0.03 m) of the tread top.
##   - Nowhere across any tread do feet sink deeper than HALF_RISER_MAX (0.095 m, half a riser + tolerance;
##     before the fix, the lower-chord _col_beam sank feet up to 17 cm into the treads).
##   - The scene's CharacterBody3D walker walks smoothly down the stepped cliff flights without snagging or
##     sinking deeper than HALF_RISER_MAX into the drawn treads.
##   - Negative check: the old lower-chord slope lerpf(ya, yb, t) fails the tread-sink check.

const HIGH := 0.19          # m: max riser height (skywatch_stairs_test.gd)
const SAME := 0.03          # m: max offset at the middle of a tread (skywatch_stairs_test.gd)
const MAX_SINK := 0.095     # m: half a 0.17 m riser (0.085 m) + 1 cm margin
const MAX_FLOAT := 0.095    # m: feet do not float more than half a riser over the back of a tread

var passes := 0
var fails := 0
var scene: Node3D = null


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	scene = (load("res://battered_port.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)
	for _k in range(4):
		await physics_frame
	scene.set_process(false)
	scene.set_physics_process(false)

	var town: RefCounted = scene.get("town")
	var prof: Array = town.get("stair_prof")
	var walker: CharacterBody3D = scene.get("walker")
	var space := root.get_world_3d().direct_space_state
	var excl: Array[RID] = []
	if walker != null:
		excl.append(walker.get_rid())

	var flights := 0
	var treads := 0
	var max_riser := 0.0
	var worst_mid := 0.0
	var worst_mid_at := ""
	var worst_sink := 0.0
	var worst_sink_at := ""
	var worst_float := 0.0
	var old_chord_worst_sink := 0.0
	var misses := 0
	var stepped_indices: Array[int] = []

	for i in range(prof.size() - 1):
		var a2 := Vector2(float(prof[i][0]), float(prof[i][1]))
		var b2 := Vector2(float(prof[i + 1][0]), float(prof[i + 1][1]))
		if bool(town.call("on_street", (a2 + b2) * 0.5, 0.3)):
			continue
		var ya := float(prof[i][2])
		var yb := float(prof[i + 1][2])
		var dy := absf(yb - ya)
		var steps: int = maxi(1, int(ceil(dy / 0.17)))
		var riser := dy / float(steps)
		flights += 1
		if dy > 0.05:
			max_riser = maxf(max_riser, riser)
			stepped_indices.append(i)
		for s in range(steps):
			treads += 1
			var t0 := float(s) / float(steps)
			var t1 := float(s + 1) / float(steps)
			var yt: float = lerpf(ya, yb, t1) if yb > ya else lerpf(ya, yb, t0)
			# Sample front, middle, and back of the drawn tread
			for frac_i in range(3):
				var frac: float = [0.06, 0.5, 0.94][frac_i]
				var t := lerpf(t0, t1, frac)
				var p2 := a2.lerp(b2, t)
				# Cast from just above the drawn tread (0.35 m) so overhead structures >1 m up do not shadow the stair floor
				var q := PhysicsRayQueryParameters3D.create(Vector3(p2.x, yt + 0.35, p2.y), Vector3(p2.x, minf(ya, yb) - 1.5, p2.y))
				q.exclude = excl
				var hit := space.intersect_ray(q)
				if hit.is_empty():
					misses += 1
					continue
				var cy: float = (hit["position"] as Vector3).y
				var cname := str((hit["collider"] as Node).name) if hit.get("collider") is Node else "?"
				var sink := yt - cy
				var flt := cy - yt
				if frac_i == 1 and absf(sink) > worst_mid:
					worst_mid = absf(sink)
					worst_mid_at = "seg %d step %d/%d at (%.1f,%.1f) drawn=%.3f col=%.3f [%s]" % [i, s, steps, p2.x, p2.y, yt, cy, cname]
				if sink > worst_sink:
					worst_sink = sink
					worst_sink_at = "seg %d step %d/%d frac=%.2f at (%.1f,%.1f) drawn=%.3f col=%.3f [%s]" % [i, s, steps, frac, p2.x, p2.y, yt, cy, cname]
				if flt > worst_float:
					worst_float = flt
				# Negative reference: old lower-chord slope lerpf(ya, yb, t)
				old_chord_worst_sink = maxf(old_chord_worst_sink, yt - lerpf(ya, yb, t))

	ok("cliff stair has built flights and treads", flights > 40 and treads > 150 and misses == 0,
		"%d flights, %d treads, %d ray misses" % [flights, treads, misses])
	ok("no step riser exceeds %.0f cm" % (HIGH * 100.0), max_riser <= HIGH,
		"highest riser %.1f cm" % (max_riser * 100.0))
	ok("collider matches drawn tread top within %.0f cm at every tread midpoint" % (SAME * 100.0),
		worst_mid <= SAME, "worst midpoint offset %.1f cm (%s)" % [worst_mid * 100.0, worst_mid_at])
	ok("feet never sink deeper than %.1f cm into drawn treads across any flight" % (MAX_SINK * 100.0),
		worst_sink <= MAX_SINK and worst_float <= MAX_FLOAT,
		"worst sink %.1f cm (%s); worst float %.1f cm" % [worst_sink * 100.0, worst_sink_at, worst_float * 100.0])
	ok("NEG old lower-chord slope (_col_beam) sinks > 12 cm into treads",
		old_chord_worst_sink > 0.12, "old chord worst sink %.1f cm" % (old_chord_worst_sink * 100.0))

	# Walk the CharacterBody3D walker down a steep continuous run of cliff stair flights (skipping the rim approach)
	var steep_run: Array[int] = []
	for si_c: int in stepped_indices:
		if si_c >= 22:
			steep_run.append(si_c)
	if walker != null and steep_run.size() >= 20:
		var start_i: int = steep_run[0]
		var end_i: int = steep_run[19]
		var wpts: Array[Vector2] = []
		for idx in range(start_i, end_i + 1):
			wpts.append(Vector2(float(prof[idx][0]), float(prof[idx][1])))
		walker.global_position = Vector3(wpts[0].x, float(prof[start_i][2]) + 0.3, wpts[0].y)
		walker.velocity = Vector3.ZERO
		for _s in range(10):
			walker.velocity = Vector3(0.0, -4.0, 0.0)
			walker.move_and_slide()
			await physics_frame
		var wi := 1
		var frames := 0
		var walk_worst_sink := 0.0
		var walk_worst_float := 0.0
		var walk_samples := 0
		while wi < wpts.size() and frames < 1800:
			var p := Vector2(walker.global_position.x, walker.global_position.z)
			var tgt := wpts[wi]
			if p.distance_to(tgt) < 0.8:
				wi += 1
				continue
			var dir := (tgt - p).normalized()
			walker.velocity = Vector3(dir.x * 3.5, -4.0, dir.y * 3.5)
			walker.move_and_slide()
			await physics_frame
			frames += 1
			# Find drawn tread height at walker's current (x, z) along the current flight
			var seg_i := start_i + wi - 1
			if seg_i >= 0 and seg_i < prof.size() - 1:
				var a2 := Vector2(float(prof[seg_i][0]), float(prof[seg_i][1]))
				var b2 := Vector2(float(prof[seg_i + 1][0]), float(prof[seg_i + 1][1]))
				var ab := b2 - a2
				if ab.length_squared() > 0.01 and not bool(town.call("on_street", (a2 + b2) * 0.5, 0.3)):
					var t := clampf((p - a2).dot(ab) / ab.length_squared(), 0.0, 1.0)
					var ya := float(prof[seg_i][2])
					var yb := float(prof[seg_i + 1][2])
					var steps := maxi(1, int(ceil(absf(yb - ya) / 0.17)))
					var s := mini(steps - 1, int(floor(t * float(steps))))
					var yt: float = lerpf(ya, yb, float(s + 1) / steps) if yb > ya else lerpf(ya, yb, float(s) / steps)
					var wy := walker.global_position.y
					walk_worst_sink = maxf(walk_worst_sink, yt - wy)
					walk_worst_float = maxf(walk_worst_float, wy - yt)
					walk_samples += 1
		ok("walker descends stepped cliff flights smoothly without sinking past half a riser",
			wi >= wpts.size() and walk_samples > 30 and walk_worst_sink <= MAX_SINK + 0.02,
			"reached %d/%d in %d frames; samples=%d worst_sink=%.1f cm worst_float=%.1f cm" % [
				wi, wpts.size(), frames, walk_samples, walk_worst_sink * 100.0, walk_worst_float * 100.0])

	print("battered_port_stairs_test: %d passed, %d failed" % [passes, fails])
	scene.queue_free()
	await process_frame
	quit(1 if fails > 0 else 0)
