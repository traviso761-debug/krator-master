extends SceneTree
## The long trails' benches (krator/trail_bench.gd, laid by krator/kroad_grade.gd) on a made-up land, in a second:
##   godot --headless --path godot --script res://tests/trail_bench_test.gd
## The trails themselves, on Greater Xanadu's drawn land: tests/xanadu_trail_test.gd

const TrailBench := preload("res://krator/trail_bench.gd")

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


# the trail runs along x at z 0: over a level field, across a hillside, through a town's cut 12 m deep, over a river in a channel 5 m deep, over
# a brook that has cut no banks, and up a ramp steeper than a trail to a gate 42 m higher
const RAMP := 0.35


func land(x: float, z: float) -> float:
	var h := 0.5 * z * smoothstep(300.0, 330.0, x) * (1.0 - smoothstep(470.0, 500.0, x))
	h -= clampf(minf(x - 700.0, 800.0 - x), 0.0, 12.0)
	h -= clampf(5.0 - 0.45 * maxf(absf(x - 1000.0) - 4.0, 0.0), 0.0, 5.0)
	h += RAMP * clampf(x - 1400.0, 0.0, 120.0)
	return h - clampf(0.4 - 0.45 * maxf(absf(x - 1200.0) - 4.0, 0.0), 0.0, 0.4)


func bed(x: float, _z: float) -> bool:
	return absf(x - 1000.0) < 10.0 or absf(x - 1200.0) < 10.0


func _initialize() -> void:
	var P := PackedVector2Array()
	for k in 313:
		P.append(Vector2(k * 5.0, 0.0))
	var house := {"c": Vector2(400.0, 9.0), "ax": Vector2(5.0, 0.0), "az": Vector2(0.0, 4.0)}      # its near wall 5 m from the trail's middle
	var R := TrailBench.build([P], land, {"bed": bed, "keep": [house]})
	var h: PackedFloat32Array = R["profiles"][0]
	var on := func(x: float, z: float) -> float: return KRoadGrade.apply(R, x, z, land(x, z))
	var lean := 0.0
	var raw := 0.0
	for x in range(335, 466):
		lean = maxf(lean, absf(on.call(x, 1.4) - on.call(x, -1.4)))
		raw = maxf(raw, absf(land(x, 1.4) - land(x, -1.4)))
	ok("on a hillside the way is level across its tread", lean < 0.01, "%.3f m" % lean)
	ok("  negative: without a ledge it leans", raw > 1.3, "%.2f m" % raw)
	var steep := 0.0
	var ground := 0.0
	var off := 0.0
	for k in range(1, 270):
		steep = maxf(steep, absf(h[k] - h[k - 1]) / 5.0)
		ground = maxf(ground, absf(land(P[k].x, 0.0) - land(P[k - 1].x, 0.0)) / 5.0)
		if absf(P[k].x - 1000.0) > 16.0 and absf(P[k].x - 1200.0) > 10.0:
			off = maxf(off, absf(h[k] - on.call(P[k].x, 0.0)))
	ok("a trail climbs no steeper than a trail may, through a cut and over a river", steep < TrailBench.CAP + 0.001, "%.3f" % steep)
	ok("  negative: the cut's side does", ground > 0.9, "%.2f" % ground)
	ok("and it lies on its ground everywhere off the river", off <= TrailBench.OFF, "%.2f m off at most" % off)
	var up := 0.0
	var most := 0.0
	var sheer := 0.0
	for k in range(270, P.size()):
		up = maxf(up, absf(h[k] - land(P[k].x, 0.0)))
		most = maxf(most, absf(h[k] - on.call(P[k].x, 0.0)))
		sheer = maxf(sheer, absf(h[k] - h[k - 1]) / 5.0)
	ok("up a ramp steeper than itself it climbs with the ramp, and it ends at the gate", up < 5.0 and most <= TrailBench.OFF and sheer < RAMP + 0.02 and absf(h[-1] - land(P[-1].x, 0.0)) < 0.01,
			"%.2f m off the ramp at most, %.3f steep, %.3f m off at the gate" % [up, sheer, absf(h[-1] - land(P[-1].x, 0.0))])
	ok("  negative: at a trail's own grade it would lie in it", 0.5 * 120.0 * (RAMP - TrailBench.CAP) > 10.0, "%.1f m" % (0.5 * 120.0 * (RAMP - TrailBench.CAP)))
	var moved := 0.0
	var bank := 0.0
	for x in range(990, 1011):
		for z: float in [-9.0, 0.0, 9.0]:
			moved = maxf(moved, absf(on.call(x, z) - land(x, z)) if absf(x - 1000.0) <= 5.0 else 0.0)
	for x: float in [970.0, 975.0, 1025.0, 1030.0]:
		bank = maxf(bank, absf(h[int(x / 5.0)]))
	ok("a river is crossed from bank to bank, its bed as it was", moved == 0.0 and absf(h[200]) < 0.3 and bank < 0.3, "the bed moved %.2f m; the deck %.1f m over it, its banks' tops %.2f m off" % [moved, h[200] - land(1000.0, 0.0), bank])
	ok("over a brook with no banks the trail rises to clear it", h[240] - land(1200.0, 0.0) >= TrailBench.CLEAR - 0.001 and h[240] - land(1200.0, 0.0) > TrailBench.GAP, "%.2f m over its bed" % (h[240] - land(1200.0, 0.0)))
	ok("  in one low arch: it stands no higher at the brook's edges than in its middle", maxf(h[239], h[241]) < h[240] + 0.001, "%.2f and %.2f m over it" % [h[239] - h[240], h[241] - h[240]])
	ok("  negative: cleared as well as the middle, the edges would lift it", land(1195.0, 0.0) + TrailBench.CLEAR > h[240] + 0.3, "%.2f m" % (land(1195.0, 0.0) + TrailBench.CLEAR - h[240]))
	var left := 0.0
	var hill := 0.0
	for x in range(5, 280):
		for z: float in [-6.0, 0.0, 6.0]:
			left = maxf(left, absf(on.call(x, z) - land(x, z)))
	for x in range(340, 460):
		hill = maxf(hill, absf(on.call(x, -6.0) - land(x, -6.0)))
	ok("land that is the trail's own already is left as it is", left == 0.0)
	ok("  negative: the hillside beside the tread is not", hill > 1.0, "%.2f m" % hill)
	var kept := 0.0
	for dx: float in [-5.0, 0.0, 5.0]:
		for dz: float in [-4.0, 0.0, 4.0]:
			kept = maxf(kept, absf(on.call(400.0 + dx, 9.0 + dz) - land(400.0 + dx, 9.0 + dz)))
	ok("a house by the way keeps the ground it stands on", kept == 0.0)
	ok("  negative: 15 m on, the same ground is cut", absf(on.call(420.0, 6.0) - land(420.0, 6.0)) > 1.0, "%.2f m" % absf(on.call(420.0, 6.0) - land(420.0, 6.0)))
	var step := 0.0
	for z: float in [-3.0, 0.0, 3.0]:
		for x in range(250, 560):
			step = maxf(step, absf(on.call(x + 1.0, z) - on.call(x, z)) - absf(land(x + 1.0, z) - land(x, z)))
	ok("a ledge comes in and goes out without a step", step < 0.12, "%.2f m in a metre more than the land's own" % step)
	# two lines joined on a slope, where they meet a step of 0.7 m between points 5 and 7 m apart (Qiblai's spur on the second trail)
	var J := PackedVector2Array()
	for k in 40:
		J.append(Vector2(k * 5.0 if k < 20 else 95.7 + (k - 20) * 7.0, 0.0))
	var slope := func(x: float, _z: float) -> float: return 0.1 * x
	var j: PackedFloat32Array = TrailBench.build([J], slope)["profiles"][0]
	var jolt := 0.0
	for k in range(1, 40):
		jolt = maxf(jolt, absf(j[k] - j[k - 1]) / (J[k].x - J[k - 1].x))
	ok("where two lines are joined the trail climbs as it does before and after", jolt < 0.101, "%.3f at the steepest on a slope of 0.1" % jolt)
	var count := func(k: int) -> float: return 0.1 * (0.25 * J[k - 1].x + 0.5 * J[k].x + 0.25 * J[k + 1].x)
	jolt = (count.call(20) - count.call(19)) / (J[20].x - J[19].x)
	ok("  negative: rounded by the count of its points, not by the metres between them, it has a step there", jolt > 0.3, "%.2f" % jolt)
	# over a brow 80 m high in 10, where no trail goes
	var brow := func(x: float, _z: float) -> float: return -8.0 * clampf(x - 450.0, 0.0, 10.0)
	var B := TrailBench.build([P.slice(0, 181)], brow)
	var dug := 0.0
	var gap := 0.0
	for x in 900:
		dug = maxf(dug, absf(KRoadGrade.apply(B, x, 0.0, brow.call(x, 0.0)) - brow.call(x, 0.0)))
	for k in 181:
		gap = maxf(gap, absf((B["profiles"][0] as PackedFloat32Array)[k] - brow.call(P[k].x, 0.0)))
	ok("where the land falls away under it no dam is built", dug > 5.0 and dug <= TrailBench.MOST, "%.1f m of cut or fill at most" % dug)
	ok("  negative: its profile would ask for one", gap > 2.0 * TrailBench.MOST, "%.1f m" % gap)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
