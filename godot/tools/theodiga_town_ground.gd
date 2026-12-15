extends SceneTree
## Theodiga's town ground (settlements/theodiga/world/lay_town.js reads it): the Xanadu sphere's drawn ground, with the dam
## placed and its cut made (xanadu/xa_dam.gd), sampled in the DAM'S FRAME at the world's scale (x east across the span from
## the axis, z downstream, y up from the dam's foot): the region's own height_at, so the town stands on the ground Godot draws.
##   & <godot> --headless --path godot --script res://tools/theodiga_town_ground.gd '--' --drawn --no-flora --no-grass --no-life
## Writes res://data/theodiga/town-ground.json (the grid's frame, the foot, the reservoir's level) and town-ground.bin
## (int16 decimetres over the foot, row-major z then x; -32768 where the region has no ground).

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
	# the town's own benches' cut (xa_theodiga_mount.gd, from the records this ground lays) left out: the bake is the uncut ground
	var keep: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		if str((r_v as Dictionary).get("key", "")) != "theodiga_benches":
			keep.append(r_v)
	if keep.size() != (region.get("town_cuts") as Array).size():
		region.call("set_town_cuts", keep)
	# the dam's frame at scale 1 (the levels' holder: the ruin's place and turn)
	var F := Transform3D(Basis(Vector3.UP, W.rotation.y), W.position)
	var to_region := groot.global_transform.affine_inverse() * anchor.global_transform * F
	var nx := int(round((X1 - X0) / STEP)) + 1
	var nz := int(round((Z1 - Z0) / STEP)) + 1
	var buf := PackedByteArray()
	buf.resize(nx * nz * 2)
	var lo := INF
	var hi := -INF
	var i := 0
	for iz in range(nz):
		var z := Z0 + iz * STEP
		for ix in range(nx):
			var x := X0 + ix * STEP
			var g0 := to_region * Vector3(x, 0.0, z)
			var h := float(region.call("height_at", g0.x, g0.z))
			var y := h - g0.y
			var q := -32768
			if is_finite(y):
				q = clampi(int(round(y * 10.0)), -32767, 32767)
				lo = minf(lo, y)
				hi = maxf(hi, y)
			buf.encode_s16(i * 2, q)
			i += 1
	var meta := {"format": "krator-theodiga-town-ground", "version": 1, "from": "godot/tools/theodiga_town_ground.gd",
		"frame": "the dam's at scale 1: x east across the span from the axis, z downstream, y up from the foot",
		"x0": X0, "z0": Z0, "step": STEP, "nx": nx, "nz": nz, "unit": "int16 decimetres over the foot, z rows of x",
		"foot": W.position.y, "lake": -520.01 - W.position.y, "crest": W.position.y + 280.0, "lo": lo, "hi": hi,
		"site": W.get_meta("dam_site", {}).keys()}
	var f := FileAccess.open(OUT + ".bin", FileAccess.WRITE)
	f.store_buffer(buf)
	f.close()
	var fj := FileAccess.open(OUT + ".json", FileAccess.WRITE)
	fj.store_string(JSON.stringify(meta, "  "))
	fj.close()
	print("theodiga_town_ground: %d x %d at %.0f m, y %.1f..%.1f over the foot (%.1f)" % [nx, nz, STEP, lo, hi, W.position.y])
	quit(0)
	return true
