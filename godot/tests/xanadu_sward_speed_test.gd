extends SceneTree
## THE SWARD KEEPS UP (xanadu/xa_sampler.gd's height lattice; the owner, 2026-12-08: "large chunks of xanadu biome lack grass
## as it spawns in very slowly"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_sward_speed_test.gd '--' --drawn
## Checks, each with a negative:
##   - the lattice's heights are the ground's: within 6 cm where the sward grows (slope under its 0.42), at 400 points over
##     three places (negative: the same points read 1.5 m off are not)
##   - the ring rebuild after an 11 m step (the sward's rebuild step) places blades in under 6 s everywhere (negative: with
##     exact heights the same rebuild takes over 4x as long; it took 5-30 s)

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
const PLACES := [Vector2(300, 400), Vector2(15000, 9400), Vector2(-3000, 2500)]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var g: Node = scene.get("grass")
	var smp: RefCounted = scene.get("sampler")
	var region: RefCounted = scene.get("region")
	if g == null or smp == null:
		ok("the scene made its sward", false)
		return _end()
	# 1. the heights
	var worst := 0.0
	var worst_off := INF
	var n := 0
	for pt: Vector2 in PLACES:
		for k in 400 / PLACES.size():
			var h := KRandLite.u(k, 11) * TAU
			var r := 20.0 + 150.0 * KRandLite.u(k, 12)
			var x := pt.x + cos(h) * r
			var z := pt.y + sin(h) * r
			smp.set("exact_heights", true)
			var sl := float(smp.call("slope", x, z))
			var ex := float(smp.call("terrain_h", x, z))
			var off := float(smp.call("terrain_h", x + 1.5, z))
			smp.set("exact_heights", false)
			if sl > 0.42 or (region.call("lake_at", x, z) as Dictionary).size() > 0:
				continue
			var la := float(smp.call("terrain_h", x, z))
			worst = maxf(worst, absf(la - ex))
			if absf(off - ex) > 0.06:
				worst_off = minf(worst_off, 0.0)
			n += 1
	ok("the lattice's heights are the ground's where the sward grows", worst < 0.06 and n > 200, "worst %.3f m over %d points" % [worst, n])
	ok("  negative: the same points read 1.5 m off are not", worst_off == 0.0)
	# 2. the rebuild after an 11 m step, warm (the lattice filled round the eye) and exact
	var times := []
	var times_exact := []
	var blades := 0
	for pt: Vector2 in PLACES:
		var gy := float(region.call("height_at", pt.x, pt.y))
		var p0 := Vector3(pt.x, gy + 2.0, pt.y)
		g.call("_build_all_buffers", smp, p0)
		var p1 := p0 + Vector3(11.0, 0.0, 0.0)
		var t0 := Time.get_ticks_usec()
		var res: Dictionary = g.call("_build_all_buffers", smp, p1)
		times.append((Time.get_ticks_usec() - t0) / 1e6)
		blades += int(res["near_n"]) + int(res["mid_n"]) + int(res["far_n"])
		smp.set("exact_heights", true)
		var t1 := Time.get_ticks_usec()
		g.call("_build_all_buffers", smp, p1 + Vector3(11.0, 0.0, 0.0))
		times_exact.append((Time.get_ticks_usec() - t1) / 1e6)
		smp.set("exact_heights", false)
	var worst_t: float = times.max()
	# (the meadow's rebuild is ~1.5 s; the carved ground's, the Opal Valley's and the gorge's, still ~5 s: the rest is the
	# sampler's lakes, wet field and keep-outs, a follow-up)
	ok("the ring rebuild after an 11 m step places blades, under 6 s everywhere", worst_t < 6.0 and blades > 1000, "%s s; %d blades" % [str(times), blades])
	var ratio := float(times_exact.max()) / maxf(worst_t, 1e-3)
	ok("  and over 4x quicker than with exact heights (negative: exact heights)", ratio > 4.0, "%s s, %.1fx" % [str(times_exact), ratio])
	print("lattice tiles filled: %d" % int(smp.get("ht_fills")))
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a little hash in [0, 1)
class KRandLite:
	static func u(i: int, salt: int) -> float:
		var h := (i * 73856093) ^ (salt * 19349663)
		h = (h ^ (h >> 13)) * 1274126177
		return float((h ^ (h >> 16)) & 0xFFFFFF) / 16777216.0
