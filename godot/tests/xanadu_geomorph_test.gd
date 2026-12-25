extends SceneTree
## THE RINGS MORPH (krator/eh_region_ground.gd geomorph; the owner, 2026-12-08: "mid/near/far LOD transitions are clunky and
## large chunks of land seem to redraw in close distance. slopes shift back and forth particularly on mt abora island and in
## the theodiga gorge"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_geomorph_test.gd '--' --drawn --no-grass --no-flora
## Checks, each with a negative:
##   - every vertex of a ring's chunk, moved by its morph offset (CUSTOM3.x), lies on its parent ring's surface (the parent
##     chunk's own triangles, split on its flatter diagonal, each chunk at its level_drop), on a steep valley wall, on the
##     meadow and by Lake Erehwon's shore, for the 4 m -> 8 m, 8 m -> 16 m (the rubble), 16 m -> 32 m and 64 m -> 128 m (the
##     wide layer) steps (negative: unmoved, the same vertices are off the parent's surface by a slope's metres; and on the
##     8 m and 64 m steps the morph before 2026-12-13, onto the ring's own surface thinned, is off it too).
##     --geo-debug prints the worst vertex, its parent's corners, and each step again without the shore band
##   - the shader takes it: es_ground.gdshader moves VERTEX.y by CUSTOM3.x (negative: the region without it carries none)
##   - the ground's build without the far woods (xa_region_ground.gd THE NEAR BUILD) is drawn only where every point of it lies nearer the
##     eye than where the woods come in, from a walker's eye and from 1,400 m up (negative: measured on the map alone it is not)

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var stepped := false
const PLACES := [Vector2(14983, 9700), Vector2(300, 400), Vector2(10300, 7860)]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## the parent chunk's surface at (x, z): its quad's two triangles, on the diagonal its arrays chose
func parent_h(V: PackedVector3Array, cellp: float, x0: float, z0: float, x: float, z: float) -> float:
	var nx := 65
	var fx := (x - x0) / cellp
	var fz := (z - z0) / cellp
	var i := clampi(floori(fx), 0, nx - 2)
	var j := clampi(floori(fz), 0, nx - 2)
	var tx := fx - i
	var tz := fz - j
	var a := V[j * nx + i].y
	var b := V[j * nx + i + 1].y
	var c := V[(j + 1) * nx + i].y
	var d := V[(j + 1) * nx + i + 1].y
	if absf(b - c) > absf(a - d):
		# a-d diagonal: triangles (a, b, d) and (a, d, c)
		if tx >= tz:
			return a + (b - a) * tx + (d - b) * tz
		return a + (d - c) * tx + (c - a) * tz
	# b-c diagonal: (a, b, c) and (b, d, c)
	if tx + tz <= 1.0:
		return a + (b - a) * tx + (c - a) * tz
	return d + (c - d) * (1.0 - tx) + (b - d) * (1.0 - tz)


## level lv's chunks at PLACES against their parents' as drawn (each node at level_drop): [worst moved, worst unmoved, vertices]
func step_worst(region: RefCounted, lv: int) -> Array:
	var worst := 0.0
	var worst_raw := 0.0
	var n := 0
	var worst_at: Array = []
	var cell: float = region.LEVEL_CELLS[lv]
	var cm := cell * 64.0
	var cellp: float = region.LEVEL_CELLS[lv + 1]
	var cmp := cellp * 64.0
	var dl: float = region.call("level_drop", lv)
	var dp: float = region.call("level_drop", lv + 1)
	for pt: Vector2 in PLACES:
		var ci := floori(pt.x / cm)
		var cj := floori(pt.y / cm)
		var arr: Array = region.call("_chunk_arrays", lv, ci, cj)
		var pi := floori(float(ci) / 2.0)
		var pj := floori(float(cj) / 2.0)
		var parr: Array = region.call("_chunk_arrays", lv + 1, pi, pj)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var MO: Variant = arr[Mesh.ARRAY_CUSTOM3]
		var PV: PackedVector3Array = parr[Mesh.ARRAY_VERTEX]
		if MO == null:
			return []
		var mo: PackedFloat32Array = MO
		for k in range(65 * 65):
			var x := ci * cm + V[k].x
			var z := cj * cm + V[k].z
			var hp := parent_h(PV, cellp, pi * cmp, pj * cmp, x, z) + dp
			var e := absf(V[k].y + dl + mo[k * 4] - hp)
			if e > worst:
				worst_at = [x, z, V[k].y + dl, mo[k * 4], hp, k % 65, k / 65]
			worst = maxf(worst, e)
			worst_raw = maxf(worst_raw, absf(V[k].y + dl - hp))
			n += 1
	if OS.get_cmdline_user_args().has("--geo-debug") and worst > 0.05:
		var wx: float = worst_at[0]
		var wz: float = worst_at[1]
		print("    lv %d worst at (%.1f, %.1f) [i %d j %d]: drawn %.2f + morph %.2f = %.2f, the parent as drawn %.2f; level_h(lv+1)+drop %.2f, level_h(lv) %.2f, true %.2f; shore levels here %s" % [lv, wx, wz, worst_at[5], worst_at[6], worst_at[2], worst_at[3], worst_at[2] + worst_at[3], worst_at[4], float(region.call("level_h", wx, wz, lv + 1)) + dp, region.call("level_h", wx, wz, lv), region.call("level_h", wx, wz, 0), str(region.call("_shore_levels", wx - 1.0, wz - 1.0, wx + 1.0, wz + 1.0))])
		var ci2 := floori(wx / cm)
		var cj2 := floori(wz / cm)
		var pi2 := floori(float(ci2) / 2.0)
		var pj2 := floori(float(cj2) / 2.0)
		var PV2: PackedVector3Array = (region.call("_chunk_arrays", lv + 1, pi2, pj2) as Array)[Mesh.ARRAY_VERTEX]
		for cz: float in [floorf(wz / cellp) * cellp, floorf(wz / cellp) * cellp + cellp]:
			for cx: float in [floorf(wx / cellp) * cellp, floorf(wx / cellp) * cellp + cellp]:
				print("      corner (%.0f, %.0f): the parent drew %.3f; level_h(lv+1) %.3f, without the sites %.3f; level_h(lv) %.3f" % [cx, cz, parent_h(PV2, cellp, pi2 * cmp, pj2 * cmp, cx, cz), region.call("level_h", cx, cz, lv + 1), region.call("level_h", cx, cz, lv + 1, null, false), region.call("level_h", cx, cz, lv)])
	return [worst, worst_raw, n]


## the chunks that get the build without the far woods for an eye so high over the start: [how many, their farthest point from it, m]
func near_build(region: RefCounted, up: float) -> Array:
	var at: Vector3 = (scene.get("cam") as Camera3D).global_position
	var org: Vector2 = region.get("origin")
	var eye := Vector3(at.x + org.x, float(region.call("height_at", at.x + org.x, at.z + org.y)) + up, at.z + org.y)
	region.set("_near_built", -1)      # (it is not measured again for an eye that has not moved)
	region.call("_near_step", eye)
	var n := 0
	var far := 0.0
	for c: Dictionary in (region.get("chunks") as Dictionary).values():
		var mi := c.get("node") as MeshInstance3D
		if mi == null or mi.material_override != region.get("mat_near"):
			continue
		n += 1
		for v: Vector3 in (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			far = maxf(far, eye.distance_to(mi.position + v))
	return [n, far]


func near_checks(region: RefCounted) -> void:
	var fade: Vector2 = (region.get("mat_ground") as ShaderMaterial).get_shader_parameter("forest_fade") if (region.get("mat_ground") as ShaderMaterial).get_shader_parameter("forest_fade") is Vector2 else Vector2(900.0, 1700.0)
	var foot := near_build(region, 1.7)
	ok("the build without the far woods: from a walker's eye %d chunks have it, their farthest point at %.0f m" % foot, int(foot[0]) > 0 and float(foot[1]) < fade.x)
	var air := near_build(region, 1400.0)
	ok("  and from 1,400 m up none that reaches past %.0f m (%d chunks have it)" % [fade.x, air[0]], float(air[1]) < fade.x)
	region.set("near_flat", true)
	var flat := near_build(region, 1400.0)
	region.set("near_flat", false)
	ok("  negative: measured on the map alone %d have it, as far as %.0f m" % flat, int(flat[0]) > 0 and float(flat[1]) > fade.x)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var region: RefCounted = scene.get("region")
	if stepped:
		# (the rings' own checks are done: the chunks at the start must stand for these)
		if int((region.get("stats") as Dictionary).get("ground_chunks", 0)) == 0 or not bool(region.get("ready_once")) and frame < 6000:
			return false
		near_checks(region)
		return _end()
	if region == null or not bool(region.get("geomorph")):
		ok("the Xanadu region morphs its rings", false)
		return _end()
	ok("the Xanadu region morphs its rings", true)
	# the steps where the parent draws what this ring draws (4 -> 8 m, 16 -> 32 m) and where it does not (8 -> 16 m: the rubble;
	# 64 -> 128 m: the wide layer), each as drawn: its chunk's node stands at level_drop (2026-12-13)
	for lv: int in [0, 1, 2, 4]:
		var r := step_worst(region, lv)
		if r.is_empty():
			ok("level %d's chunk carries its morph" % lv, false)
			return _end()
		ok("level %d (%d m) moved by its morph lies on level %d's surface as drawn: worst %.3f m over %d vertices" % [lv, int(region.LEVEL_CELLS[lv]), lv + 1, r[0], r[2]], r[0] < 0.05)
		ok("  negative: unmoved, it is off it by %.2f m" % r[1], r[1] > 0.3)
		if lv == 1 or lv == 4:
			# the morph before 2026-12-13 (onto its own surface thinned): off the parent where the parent's ground is not its own
			region.set("morph_parent", false)
			var r0 := step_worst(region, lv)
			region.set("morph_parent", true)
			ok("  negative: the old morph (its own surface thinned) leaves it off by %.2f m" % r0[0], r0[0] > 0.1)
		if OS.get_cmdline_user_args().has("--geo-debug"):
			region.set("shore_band", false)
			print("    lv %d without the shore band: worst %.3f m" % [lv, step_worst(region, lv)[0]])
			region.set("shore_band", true)
	var sh := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	ok("es_ground.gdshader moves the vertex by CUSTOM3.x", sh.contains("VERTEX.y += CUSTOM3.x"))
	ok("  negative: the base region (geomorph off) carries no morph", not bool(load("res://krator/eh_region_ground.gd").new().get("geomorph")))
	stepped = true
	return false


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
