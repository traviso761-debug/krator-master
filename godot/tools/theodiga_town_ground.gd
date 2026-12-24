extends SceneTree
## Theodiga's town ground (settlements/theodiga/world/lay_town.js reads it): the Xanadu sphere's drawn ground, with the dam
## placed and its cut made (xanadu/xa_dam.gd), sampled in the DAM'S FRAME at the world's scale (x east across the span from
## the axis, z downstream, y up from the dam's foot): the region's own height_at, so the town stands on the ground Godot draws.
##   & <godot> --headless --path godot --script res://tools/theodiga_town_ground.gd '--' --drawn --no-flora --no-grass --no-life
## Writes res://data/theodiga/town-ground.json (the grid's frame, the foot, the reservoir's level) and town-ground.bin
## (int16 decimetres over the foot, row-major z then x; -32768 where the region has no ground).
## The province's villages (settlements/theodiga/world/lay_villages.js) need ground past the town's: `--out <res path, no
## extension> --x0 --x1 --z0 --z1 --step` bake another window the same way, and `--features` adds the region's lakes (a uint8
## grid, <out>-lakes.bin, its ids in the json's `lakes`) and its rivers (`rivers`: each stream's knots in the dam frame).

const X0 := -200.0
const X1 := 1900.0
const Z0 := -1000.0
const Z1 := 1000.0
const STEP := 4.0
const OUT := "res://data/theodiga/town-ground"

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _arg(name: String, d: float) -> float:
	var A := OS.get_cmdline_user_args()
	var i := A.find(name)
	return float(A[i + 1]) if i >= 0 and i + 1 < A.size() else d


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 12:
		return false
	var region: RefCounted = scene.get("region")
	var anchor: Node3D = scene.get("anchor")
	var W: Node3D = anchor.get_node_or_null("TheodigaDam") if anchor != null else null
	if W == null or (region.get("dam") as Dictionary).is_empty():
		push_error("theodiga_town_ground: the dam is not placed (run with --drawn)")
		quit(1)
		return true
	var groot: Node3D = region.get("root")
	# the town's own benches' cut and its fields' (xa_theodiga_mount.gd, from the records this ground lays) left out: the bake is
	# the uncut ground
	var keep: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		var ck := str((r_v as Dictionary).get("key", ""))
		if ck != "theodiga_benches" and not ck.begins_with("theodiga_fields"):
			keep.append(r_v)
	if keep.size() != (region.get("town_cuts") as Array).size():
		region.call("set_town_cuts", keep)
	# the dam's frame at scale 1 (the levels' holder: the ruin's place and turn)
	var F := Transform3D(Basis(Vector3.UP, W.rotation.y), W.position)
	var to_region := groot.global_transform.affine_inverse() * anchor.global_transform * F
	var A := OS.get_cmdline_user_args()
	var x0 := _arg("--x0", X0)
	var z0 := _arg("--z0", Z0)
	var step := _arg("--step", STEP)
	var out := A[A.find("--out") + 1] if A.has("--out") and A.find("--out") + 1 < A.size() else OUT
	var feats := A.has("--features")
	var nx := int(round((_arg("--x1", X1) - x0) / step)) + 1
	var nz := int(round((_arg("--z1", Z1) - z0) / step)) + 1
	var lk := PackedByteArray()
	var lake_ids: Array = []
	if feats:
		lk.resize(nx * nz)
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var lo := INF
	var hi := -INF
	var i := 0
	for iz in range(nz):
		var z := z0 + iz * step
		for ix in range(nx):
			var x := x0 + ix * step
			var g0 := to_region * Vector3(x, 0.0, z)
			var h := float(region.call("height_at", g0.x, g0.z))
			var y := h - g0.y
			var q := -32768
			if is_finite(y):
				q = clampi(int(round(y * 10.0)), -32767, 32767)
				lo = minf(lo, y)
				hi = maxf(hi, y)
			buf.encode_s16(i * 2, q)
			if feats:
				var L: Dictionary = region.call("lake_at", g0.x, g0.z)
				if not L.is_empty():
					var key := "%s@%.1f" % [str(L.get("id", "?")), float(L.get("level", 0.0)) - W.position.y]
					var li := lake_ids.find(key)
					if li < 0 and lake_ids.size() < 254:
						lake_ids.append(key)
						li = lake_ids.size() - 1
					lk[i] = li + 1
			i += 1
	var meta := {"format": "krator-theodiga-town-ground", "version": 1, "from": "godot/tools/theodiga_town_ground.gd",
		"frame": "the dam's at scale 1: x east across the span from the axis, z downstream, y up from the foot",
		"x0": x0, "z0": z0, "step": step, "nx": nx, "nz": nz, "unit": "int16 decimetres over the foot, z rows of x",
		"foot": W.position.y, "lake": -520.01 - W.position.y, "crest": W.position.y + 280.0, "lo": lo, "hi": hi,
		"site": W.get_meta("dam_site", {}).keys()}
	if feats:
		meta["lakes"] = lake_ids
		var to_dam := to_region.affine_inverse()
		# the features within the window and a kilometre round it (a stream or trail cut to its runs there)
		var wx0 := x0 - 1000.0
		var wz0 := z0 - 1000.0
		var wx1 := x0 + (nx - 1) * step + 1000.0
		var wz1 := z0 + (nz - 1) * step + 1000.0
		var inside := func(q: Array) -> bool: return float(q[0]) >= wx0 and float(q[0]) <= wx1 and float(q[1]) >= wz0 and float(q[1]) <= wz1
		var rivers: Array = []
		for S_v: Variant in (region.get("region_streams") as Array):
			var S: Dictionary = S_v
			var P: Array = []
			for p_v: Variant in (S["pts"] as Array):
				var q3 := to_dam * Vector3(float(p_v[0]), 0.0, float(p_v[1]))
				if inside.call([q3.x, q3.z]):
					P.append([snappedf(q3.x, 0.1), snappedf(q3.z, 0.1)])
			if P.size() > 1:
				rivers.append({"id": str(S["id"]), "name": str(S.get("name", "")), "pts": P})
		meta["rivers"] = rivers
		# the drawn world's trails (the province's roads: index.json "trails", xanadu_open _build_trails) and its named rivers, from
		# the sphere's frame through the scene's (under the anchor) into the dam's: [x, z, y over the foot]
		var to_dam_s := F.affine_inverse()
		for kind: String in ["trails", "rivers"]:
			var L2: Array = []
			for t_v: Variant in ((region.get("idx") as Dictionary).get(kind, []) as Array):
				var T: Dictionary = t_v
				var P2: Array = []
				for p_v: Variant in (T["pts"] as Array):
					var p: Array = p_v
					var sc: Vector2 = region.call("sphere_to_scene", float(p[0]), float(p[1]))
					var q3 := to_dam_s * Vector3(sc.x, float(p[2]) if p.size() > 2 else 0.0, sc.y)
					if inside.call([q3.x, q3.z]):
						P2.append([snappedf(q3.x, 0.1), snappedf(q3.z, 0.1), snappedf(q3.y, 0.1)])
				if P2.size() < 2:
					continue
				var rec := {"pts": P2}
				for k: String in ["id", "name", "from", "to", "w"]:
					if T.has(k):
						rec[k] = T[k]
				L2.append(rec)
			meta["idx_" + kind] = L2
		var fl := FileAccess.open(out + "-lakes.bin", FileAccess.WRITE)
		fl.store_buffer(lk)
		fl.close()
	var f := FileAccess.open(out + ".bin", FileAccess.WRITE)
	f.store_buffer(buf)
	f.close()
	var fj := FileAccess.open(out + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  "))
	fj.close()
	print("theodiga_town_ground: %s %d x %d at %.0f m, y %.1f..%.1f over the foot (%.1f)" % [out, nx, nz, step, lo, hi, W.position.y])
	quit(0)
	return true
