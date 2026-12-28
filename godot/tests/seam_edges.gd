extends RefCounted
## NO EDGE ON A TILE'S EDGE, WITH THE LAND'S SHAPES ON IT (krator/land_shape.gd, --soils; 2026-12-28). The tests of the seams (xanadu_west_test,
## xanadu_bowl_se_test) compare heights 16 m apart, as the bake's posts are. That is the bake's rule, and they ask it with the shapes off
## (the region's laying_out). With them on it says nothing: a bank that climbs some metres in sixteen stands anywhere (of 960 places at the
## tiles' edges it called 32 a step, of 960 in their middle 29). What must not be is an edge on the line itself. So the ground is read every half metre
## from four metres this side of it to four beyond, and the half metre that crosses the line may be no steeper than the steepest of the others

const STEP := 0.5
const SIDE := 8                       # half metres looked at on either side of the one that crosses the line
const SLACK := 0.06                   # metres


## seams: [x, z, the way across (a unit Vector2)]; height: (x, z) -> metres. {n: how many, worst: the most by which one is steeper than what lies
## beside it, at: where, least: how far one side must stand off, up or down, to be caught there, in rising order}
static func look(seams: Array, height: Callable) -> Dictionary:
	var worst := -INF
	var at := ""
	var least: Array[float] = []
	for s: Array in seams:
		var d: Vector2 = s[2]
		var h := PackedFloat64Array()
		for i in 2 * SIDE + 2:
			var q := (float(i - SIDE) - 0.5) * STEP
			h.append(float(height.call(float(s[0]) + d.x * q, float(s[1]) + d.y * q)))
		var beside := 0.0
		for i in 2 * SIDE + 1:
			if i != SIDE:
				beside = maxf(beside, absf(h[i + 1] - h[i]))
		var edge := absf(h[SIDE + 1] - h[SIDE])
		least.append(edge + beside + SLACK)
		if edge - beside - SLACK > worst:
			worst = edge - beside - SLACK
			at = "%.0f,%.0f: %.2f m in the half metre across, beside %.2f" % [float(s[0]), float(s[1]), edge, beside]
	least.sort()
	return {"n": seams.size(), "worst": worst, "at": at, "least": least}
