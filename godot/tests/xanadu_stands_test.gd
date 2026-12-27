extends SceneTree
## TREES STAND IN GROVES (xanadu/xa_flora.gd stand_at, _kind, _thick, gathered):
##   godot --headless --path godot --script res://tests/xanadu_stands_test.gd
## The rule alone, asked over 4 km of land: the mix of kinds in all stays what each tree's own draw made it, neighbours are mostly of one kind, the stands
## are of the size they should be, no edge of theirs runs straight, and with --no-stands (or for a point asked by itself) nothing is changed. Where they are
## few they stand in clumps, where they are many they leave glades, and there are as many as each cell's own draw made.

const Flora := preload("res://xanadu/xa_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")
const CELL := 12.0                    # the trees' lattice
const N := 340                        # its cells a side
const KINDS := 10

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


## the kinds of N x N trees, and how many of each tenth of the draw there are
func _wood(F: Object, on: bool) -> Dictionary:
	var kind := PackedByteArray()
	kind.resize(N * N)
	var tenth := PackedInt32Array()
	tenth.resize(KINDS)
	var stand := PackedInt64Array()
	stand.resize(N * N)
	var thick := 0.0
	for j in N:
		for i in N:
			var h := KRand.cell(77, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * CELL - 1700.0
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * CELL + 900.0
			F.set("_stand", Flora.stand_at(x, z) if on else 0)
			var u: float = F.call("_kind", 0, KRand.unit(KRand.mix32(h + 4)))
			var k := clampi(int(u * KINDS), 0, KINDS - 1)
			kind[j * N + i] = k
			tenth[k] += 1
			stand[j * N + i] = int(F.get("_stand"))
			thick += float(F.call("_thick"))
	return {"kind": kind, "tenth": tenth, "stand": stand, "thick": thick / float(N * N)}


## how many neighbours in the lattice are of one kind
func _alike(kind: PackedByteArray) -> float:
	var n := 0
	for j in N:
		for i in N - 1:
			n += 1 if kind[j * N + i] == kind[j * N + i + 1] else 0
	return float(n) / float(N * (N - 1))


## the trees of a land that is `share` full of them: how full it came out, how near a tree's nearest neighbour stands against trees strewn at random (over 1:
## evener than chance), and the share of the land's 36 m squares that bear none, against what chance leaves empty
func _strewn(share: float, on: bool) -> Vector3:
	var at := PackedVector2Array()
	at.resize(N * N)
	var bears := PackedByteArray()
	bears.resize(N * N)
	var n := 0
	for j in N:
		for i in N:
			var h := KRand.cell(78, i, j)
			var p := Vector2(float(i) + 0.1 + 0.8 * KRand.unit(h), float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * CELL + Vector2(-1700.0, 900.0)
			var u := KRand.unit(KRand.mix32(h + 3))
			at[j * N + i] = p
			if (Flora.gathered(p.x, p.y, u) if on else u) <= share:
				bears[j * N + i] = 1
				n += 1
	var sum := 0.0
	var m := 0
	const REACH := 7
	for j in range(REACH, N - REACH):
		for i in range(REACH, N - REACH):
			if bears[j * N + i] == 0:
				continue
			var best := INF
			for dj in range(-REACH, REACH + 1):
				for di in range(-REACH, REACH + 1):
					if (di != 0 or dj != 0) and bears[(j + dj) * N + i + di] == 1:
						best = minf(best, at[j * N + i].distance_squared_to(at[(j + dj) * N + i + di]))
			if best < INF:
				sum += sqrt(best)
				m += 1
	var empty := 0
	var sq := 0
	for j in range(0, N - 2, 3):
		for i in range(0, N - 2, 3):
			var c := 0
			for q in 9:
				c += bears[(j + q / 3) * N + i + q % 3]
			empty += 1 if c == 0 else 0
			sq += 1
	var full := float(n) / float(N * N)
	return Vector3(full, sum / float(m) / (0.5 * CELL / sqrt(full)), float(empty) / float(sq) / pow(1.0 - full, 9.0))


func _initialize() -> void:
	var F: Object = Flora.new()
	var t0 := Time.get_ticks_msec()
	var W := _wood(F, true)
	var ms := Time.get_ticks_msec() - t0
	var O := _wood(F, false)
	var lo := 1.0
	var hi := 0.0
	for k in KINDS:
		var f := float(W["tenth"][k]) / float(N * N)
		lo = minf(lo, f)
		hi = maxf(hi, f)
	ok("as much of each kind in all as before", lo > 0.082 and hi < 0.118, "a tenth of the draw holds %.3f to %.3f of the trees" % [lo, hi])
	var a := _alike(W["kind"])
	var b := _alike(O["kind"])
	ok("a tree's neighbour is mostly of its kind", a > 0.42 and b < 0.12, "%.2f, each for itself %.2f" % [a, b])
	var seen := {}
	for s: int in W["stand"]:
		seen[s] = int(seen.get(s, 0)) + 1
	var area := float(N * N) * CELL * CELL / float(seen.size())
	ok("the stands are some 100 m across", absf(sqrt(area) - Flora.STAND_M) < 12.0, "%d stands, %.0f m" % [seen.size(), sqrt(area)])
	var big := 0
	var small := 0
	for s: int in seen:
		var d := sqrt(float(seen[s]) * CELL * CELL)
		big += 1 if d > 160.0 else 0
		small += 1 if d < 50.0 else 0
	ok("few far larger or smaller", float(big + small) < 0.12 * float(seen.size()), "%d over 160 m, %d under 50 (those cut by the sheet's edge among them)" % [big, small])
	ok("the land as thick with trees as before", absf(float(W["thick"]) - 1.0) < 0.03, "%.3f" % float(W["thick"]))
	var off_by := 0.0
	var says := ""
	for share: float in [0.08, 0.2, 0.45, 0.8]:
		var got := 0
		for q in 60000:
			var h := KRand.cell(79, q, 3)
			got += 1 if Flora.gathered(KRand.unit(h) * 90000.0 - 40000.0, KRand.unit(KRand.mix32(h + 1)) * 90000.0, KRand.unit(KRand.mix32(h + 2))) <= share else 0
		off_by = maxf(off_by, absf(float(got) / 60000.0 - share))
		says += "%.3f of %.2f  " % [float(got) / 60000.0, share]
	ok("as many trees as each cell's own draw gives, few or many", off_by < 0.008, says)
	var few := _strewn(0.12, true)
	var few_own := _strewn(0.12, false)
	ok("few trees stand in clumps, with clear ground between", few.y < 0.85 and few_own.y > 1.05 and few.z > 1.4 and few_own.z < 1.1,
		"the nearest at %.2f of chance's distance, %.2f times chance's empty squares; each for itself %.2f, %.2f" % [few.y, few.z, few_own.y, few_own.z])
	# an edge between two stands: over 40 m of it no straight line within half a metre
	var bent := 0
	var tried := 0
	for q in 400:
		var h := KRand.cell(913, q, 0)
		var p := Vector2(KRand.unit(h), KRand.unit(KRand.mix32(h + 1))) * 3000.0
		var line := PackedVector2Array()
		for m in 9:
			var at := p + Vector2(0.0, float(m) * 5.0)
			var first := Flora.stand_at(at.x, at.y)
			var x0 := 0.0
			var x1 := 40.0
			if Flora.stand_at(at.x + x1, at.y) == first:
				line.clear()
				break
			for r in 12:
				var mid := 0.5 * (x0 + x1)
				if Flora.stand_at(at.x + mid, at.y) == first:
					x0 = mid
				else:
					x1 = mid
			line.append(Vector2(at.x + x0, at.y))
		if line.size() < 9:
			continue
		tried += 1
		var off := 0.0
		for v in line:
			off = maxf(off, absf((v - line[0]).cross((line[8] - line[0]).normalized())))
		bent += 1 if off > 0.5 else 0
	ok("their edges wander", tried > 30 and float(bent) > 0.9 * float(tried), "%d of %d edges" % [bent, tried])
	var same := true
	F.set("_stand", 0)
	for q in 1000:
		var u := KRand.unit(KRand.cell(5, q, 1))
		same = same and float(F.call("_kind", 0, u)) == u and float(F.call("_thick")) == 1.0
	ok("a point asked by itself draws as it always did", same)
	var P := _wood(F, true)
	ok("the same wood every time", P["kind"] == W["kind"] and P["stand"] == W["stand"])
	print("  %.1f microseconds a tree, stand and draw" % (1000.0 * float(ms) / float(N * N)))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
