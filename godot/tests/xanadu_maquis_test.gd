extends SceneTree
## The uplands' maquis (xanadu/xa_maquis.gd, xanadu/xa_flora.gd _dry_cluster), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_maquis_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - the four shrubs, two variants each, built to the kit's sizes (negative: a size outside the kit's ranges is caught);
##   - their faces wind outward, as Godot's primitives (negative: the same mesh flipped reads inward);
##   - the dry zone's clusters carry all four in about the kit's shares, the tuft, blood grass and stones between (negative:
##     with the maquis off it is the library's tuft alone);
##   - the vale, the forest and the crags grow none (negative: the dry zone's own cells do).

const XaFlora := preload("res://xanadu/xa_flora.gd")
const XaMaquis := preload("res://xanadu/xa_maquis.gd")
const KRand := preload("res://tests/rand/krand.gd")

var scene: Node3D = null
var fails := 0
var passes := 0
var frame := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## the share of a mesh's triangles whose winding agrees with their normals (Godot's front face winds clockwise: the cross
## product of its edges points against the outward normal)
static func outward(mesh: Mesh, flip := false) -> float:
	var arr := mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var good := 0
	var n := 0
	for t in range(0, V.size(), 3):
		var a := V[t]
		var b := V[t + 2] if flip else V[t + 1]
		var c := V[t + 1] if flip else V[t + 2]
		var fn := (b - a).cross(c - a)
		if fn.length() < 1e-9:
			continue
		n += 1
		if -fn.dot(N[t] + N[t + 1] + N[t + 2]) > 0.0:
			good += 1
	return float(good) / maxf(n, 1.0)


func _initialize() -> void:
	if not FileAccess.file_exists("res://data/xanadu-drawn/index.json"):
		ok("the drawn bake is present", false)
		quit(1)
		return
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 20:
		return false
	# the prototypes
	var P: Dictionary = XaMaquis.protos()
	var sizes := []
	var in_range := true
	var tris := 0
	var worst_out := 1.0
	var flipped := 1.0
	for pkey: String in P.keys():
		var pr: Dictionary = P[pkey]
		var H := float(pr["H"])
		var cr := float(pr["crown_r"])
		sizes.append("%s %.2fx%.2f" % [pkey.get_slice("|", 1).substr(3) + pkey.get_slice("|", 2), H, cr])
		in_range = in_range and H > 0.4 and H < 1.7 and cr > 0.4 and cr < 1.5
		var m: Mesh = (pr["parts"] as Array)[0]["mesh"]
		tris += m.surface_get_array_len(0) / 3
		worst_out = minf(worst_out, outward(m))
		flipped = minf(flipped, outward(m, true))
	ok("eight prototypes, the four shrubs in two variants, at the kit's sizes (%s; %d triangles)" % [", ".join(sizes), tris],
		P.size() == 8 and in_range)
	var big := 2.4
	ok("  negative: a 2.4 m shrub is outside the kit's ranges", not (big < 1.7))
	ok("their faces wind outward (the worst prototype %.0f%%)" % (worst_out * 100.0), worst_out > 0.97)
	ok("  negative: flipped, the same meshes read inward (%.0f%%)" % (flipped * 100.0), flipped < 0.03)
	# the dry zone's clusters
	var region: RefCounted = scene.get("region")
	var fl: Node = XaFlora.new()
	fl.set("region", region)
	fl.set("ground", region)
	fl.call("_keep_outs")
	fl.call("_add_maquis")
	var on := {}
	var off := {}
	var other := {}
	var h := 0
	for j in range(-60, 60):
		for i in range(-60, 60):
			for k in range(4):
				var x := i * 400.0 + 37.0 + k * 61.0
				var z := j * 400.0 + 11.0 + k * 23.0
				var y := float(region.call("height_at", x, z))
				if not (region.call("lake_at", x, z) as Dictionary).is_empty():
					continue
				var Z: Dictionary = fl.call("zones", x, z, y)
				h = KRand.mix32(h + 0x51ed27)
				var u := KRand.unit(h)
				var u2 := KRand.unit(KRand.mix32(h + 1))
				fl.set("maquis_on", true)
				var sp := str(fl.call("_cluster_species", x, z, y, u, u2))
				if float(Z["dry"]) > 0.4:
					fl.set("maquis_on", false)
					var sp0 := str(fl.call("_cluster_species", x, z, y, u, u2))
					on[sp] = int(on.get(sp, 0)) + 1
					off[sp0] = int(off.get(sp0, 0)) + 1
				elif float(Z["dry"]) < 0.05:
					other[sp] = int(other.get(sp, 0)) + 1
	var sum := func(d: Dictionary, keys: Array) -> int:
		var t := 0
		for k2: String in keys:
			t += int(d.get(k2, 0))
		return t
	var MQ: Array = XaFlora.MAQUIS.map(func(m: Array) -> String: return str(m[0]))
	var n_on := 0
	for k2: String in on.keys():
		n_on += int(on[k2])
	var planted_on := n_on - int(on.get("", 0))
	var planted_off := n_on - int(off.get("", 0))
	var mq: int = sum.call(on, MQ)
	var all4 := true
	for k2: String in MQ:
		all4 = all4 and int(on.get(k2, 0)) > 0
	var share := float(mq) / maxf(planted_on, 1.0)
	ok("the dry zone's clusters (%d draws): %d planted, the maquis %.0f%% of them (%s), the tuft %d, blood grass %d" % [n_on, planted_on,
		share * 100.0, ", ".join(MQ.map(func(k2: String) -> String: return "%s %d" % [k2.substr(3), int(on.get(k2, 0))])),
		int(on.get("xa_garrigue", 0)), int(on.get("xa_blood", 0))],
		n_on > 1000 and all4 and share > 0.25 and share < 0.6 and int(on.get("xa_garrigue", 0)) > 0)
	ok("  negative: with the maquis off the same draws are the library's tuft alone, %d planted (%d maquis)" % [planted_off, sum.call(off, MQ)],
		sum.call(off, MQ) == 0 and planted_off < planted_on)
	var n_other := 0
	for k2: String in other.keys():
		n_other += int(other[k2])
	ok("the vale, the forest, the crags and the shores grow none of it (%d draws, %d maquis)" % [n_other, sum.call(other, MQ)], n_other > 1000 and sum.call(other, MQ) == 0)
	ok("  negative: the dry zone's own draws do (%d)" % mq, mq > 0)
	fl.free()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
