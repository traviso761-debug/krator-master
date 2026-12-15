extends SceneTree
## RAPIDS AND ROCKS (krator/xa_region_ground.gd river_rapids; es_ground._ribbon's rows over its bed's steps; the owner,
## 2026-12-15: "adding rocks + rapids in certain regions"). Loads the Xanadu sphere's drawn world and checks:
##   1. the rivers' steep reaches have rocks, their gentle ones none (negative: no rock where the reach's strength is nil);
##   2. the rapids come in stretches: rivers whose rapids give way to clear water and back;
##   3. every rock stands in its river's water, seated under its bed, its top over the surface;
##   4. the flow bake reads the rocks (water_ground_at over them): the rockiest ribbon's texture is whiter with them and has more
##      of what stands in the water (negative: the same ribbon baked on the bare ground), its pillows white at full strength
##      (negative: the bake's own, less white);
##   5. a stream's holder draws its rocks (one instance a rock);
##   6. the ribbons' water lies over the ground (the rows over the bed's steps): under 3% of the surface of every river under it
##      (negative: without those rows, more of it on the steep rivers);
##   7. the steep rivers are white where they break, not all over: their slope foam streaks them, white nowhere (negative: the
##      shader's own foam, white on over a fifth of them).
##   Prints the rockiest stretches (for the GPU shots).
##   godot --headless --path godot --script res://tests/water/river_rapids_test.gd -- --drawn
const XaRegion := preload("res://krator/xa_region_ground.gd")

var scene: Node3D
var region: RefCounted
var t0 := 0
var fails := 0
var passes := 0
var done := false
var frames_after := 0


func ok(what: String, cond: bool, detail := "") -> void:
	if cond:
		passes += 1
		print("PASS  %s  %s" % [what, detail])
	else:
		fails += 1
		print("FAIL  %s  %s" % [what, detail])


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--drawn"):
		print("river_rapids_test: run with -- --drawn")
		quit(2)
		return
	t0 = Time.get_ticks_msec()
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	if done:
		return true
	if Time.get_ticks_msec() - t0 > 600000:
		ok("the drawn world carved its rivers within 10 min", false)
		_finish()
		return true
	region = scene.get("region")
	if region == null or not bool(region.get("riv_on")):
		return false
	frames_after += 1
	if frames_after < 120:
		return false
	_checks()
	_finish()
	return true


func _finish() -> void:
	done = true
	print("river_rapids_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _river(id: String) -> Dictionary:
	for S: Dictionary in (region.get("region_streams") as Array):
		if str(S["id"]) == id:
			return S
	return {}


## a river's ribbon built in a holder of its own: [holder, its first ribbon]
func _build(S: Dictionary) -> Array:
	var P: Array = S["pts"]
	var wq: Variant = S.get("wq")
	var has_w := wq is PackedFloat32Array and (wq as PackedFloat32Array).size() == P.size()
	var line := []
	for k in P.size():
		var x := float(P[k][0])
		var z := float(P[k][1])
		var e := [x, z, float(region.call("height_at", x, z))]
		if has_w:
			e.append((wq as PackedFloat32Array)[k])
		line.append(e)
	var holder := Node3D.new()
	scene.add_child(holder)
	region.call("_ribbon", holder, "t." + str(S["id"]), line, float(S["w"]), 0.24, Color(0.1, 0.2, 0.2), Color(0.02, 0.06, 0.07), S)
	var mi: MeshInstance3D = null
	for c in holder.get_children():
		if c is MeshInstance3D:
			mi = c
			break
	return [holder, mi]


## [the share of its vertices whose slope foam is white (over 0.3), their mean slope foam]: wk_flow_foam's slope term, from
## the ribbon material's wk_flow_r and wk_flow_f (the shader's defaults where it has none)
func _slope_foam(mi: MeshInstance3D) -> Array:
	var mat := mi.material_override as ShaderMaterial
	var R: Variant = mat.get_shader_parameter("wk_flow_r")
	var F: Variant = mat.get_shader_parameter("wk_flow_f")
	var r := R as Vector4 if R is Vector4 else Vector4(0.012, 0.07, 2.4, 1.6)
	var f := F as Vector2 if F is Vector2 else Vector2(0.75, 0.45)
	var CU: PackedFloat32Array = (mi.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var n := CU.size() / 4
	var white := 0
	var sum := 0.0
	for i in n:
		var fo := f.x * smoothstep(r.x, r.y, CU[i * 4 + 2])
		sum += fo
		if fo > 0.3:
			white += 1
	return [float(white) / maxf(float(n), 1.0), sum / maxf(float(n), 1.0)]


## [white texels, near-field texels, texels] of a ribbon's flow texture
func _tex_counts(mi: MeshInstance3D) -> Array:
	var mat := mi.material_override as ShaderMaterial
	var tex: Variant = mat.get_shader_parameter("flow_tex") if mat != null else null
	if not tex is ImageTexture:
		return [0, 0, 0]
	var img := (tex as ImageTexture).get_image()
	img.clear_mipmaps()
	var nw := 0
	var no := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.b > 0.25:
				nw += 1
			if c.a > 0.3:
				no += 1
	return [nw, no, img.get_width() * img.get_height()]


## the share of a ribbon's water surface (its channel's, not its margins') lying under the ground
func _under(mi: MeshInstance3D) -> float:
	var arr := (mi.mesh as ArrayMesh).surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var CU: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var n := 0
	var under := 0
	for t in range(0, I.size(), 3):
		if CU[I[t] * 4 + 3] <= 0.0 or CU[I[t + 1] * 4 + 3] <= 0.0 or CU[I[t + 2] * 4 + 3] <= 0.0:
			continue
		var p := (V[I[t]] + V[I[t + 1]] + V[I[t + 2]]) / 3.0
		n += 1
		if float(region.call("height_at", p.x, p.z)) > p.y + 0.02:
			under += 1
	return float(under) / maxf(float(n), 1.0)


func _checks() -> void:
	var rocks: PackedFloat32Array = region.get("rocks")
	var rock_of: Dictionary = region.get("rock_of")
	var rapid_k: Dictionary = region.get("rapid_k")
	var st := XaRegion.ROCK_STRIDE
	var nr := rocks.size() / st
	print("  %d rocks, %.0f ms to place" % [nr, float((region.get("stats") as Dictionary).get("rapid_ms", 0.0))])
	# 1: rocks on the steep reaches, none on the gentle
	var with_rocks := 0
	var steep_rivers := 0
	var steep_bare := []
	for id: String in rapid_k.keys():
		var K: PackedFloat32Array = rapid_k[id]
		var kmax := 0.0
		for v in K:
			kmax = maxf(kmax, v)
		var cnt := (rock_of.get(id, PackedInt32Array()) as PackedInt32Array).size()
		if cnt > 0:
			with_rocks += 1
		if kmax > 0.5:
			steep_rivers += 1
			if cnt == 0:
				steep_bare.append(id)
	var gentle := 0
	for i in nr:
		if rocks[i * st + 7] < 0.05:
			gentle += 1
	ok("every river with a steep reach (strength over 0.5) has rocks", steep_rivers > 0 and steep_bare.is_empty(),
		"%d steep rivers, %d with rocks; bare: %s" % [steep_rivers, with_rocks, ", ".join(steep_bare)])
	ok("  negative: no rock where the reach's strength is nil", nr > 0 and gentle == 0, "%d of %d" % [gentle, nr])
	# 2: in stretches
	var stretchy := 0
	for id: String in rapid_k.keys():
		var K: PackedFloat32Array = rapid_k[id]
		var runs := 0
		var on := false
		for v in K:
			if not on and v > 0.4:
				on = true
				runs += 1
			elif on and v < 0.05:
				on = false
		if runs >= 2:
			stretchy += 1
	ok("the rapids come in stretches (rivers with two or more rapid stretches, clear water between)", stretchy >= 3, "%d rivers" % stretchy)
	# 3: seated in the water
	var out := 0
	var low := 0
	var worst := ""
	for i in nr:
		var o := i * st
		var x := rocks[o]
		var z := rocks[o + 1]
		var bed := float(region.call("river_h", x, z, 1.0e6))
		if not bool(region.call("in_river", x, z, 0.3)):
			out += 1
			if worst == "":
				worst = "rock %d at %.0f, %.0f off the water" % [i, x, z]
		elif rocks[o + 4] > bed - 0.05 or rocks[o + 5] < bed + XaRegion.ROCK_CLEAR + 0.02:
			low += 1
			if worst == "":
				worst = "rock %d: base %.2f top %.2f bed %.2f" % [i, rocks[o + 4], rocks[o + 5], bed]
	ok("every rock stands in its river's water, seated under the bed and over the surface", nr > 0 and out == 0 and low == 0,
		"%d off the water, %d not seated %s" % [out, low, worst])
	# the bake's ground over them
	var raised := 0
	for i in nr:
		var o := i * st
		# at its centre the rock's dome reaches its top (or the ground, where that stands higher)
		var want := maxf(rocks[o + 5], float(region.call("height_at", rocks[o], rocks[o + 1])))
		if float(region.call("water_ground_at", rocks[o], rocks[o + 1])) >= want - 0.01:
			raised += 1
	ok("the bake's ground reaches every rock's top at its centre", raised == nr, "%d of %d" % [raised, nr])
	# 4: the flow bake reads them, on the rockiest river
	var best := ""
	var best_n := 0
	for id: String in rock_of.keys():
		var c := (rock_of[id] as PackedInt32Array).size()
		if c > best_n:
			best_n = c
			best = id
	if best != "":
		var S := _river(best)
		var rocky: Array = _build(S)
		var c_with := _tex_counts(rocky[1]) if rocky[1] != null else [0, 0, 0]
		(rocky[0] as Node).free()
		region.set("rocks", PackedFloat32Array())
		var bare: Array = _build(S)
		var c_bare := _tex_counts(bare[1]) if bare[1] != null else [0, 0, 0]
		(bare[0] as Node).free()
		region.set("rocks", rocks)
		ok("the flow bake reads the rocks (%s, %d rocks): more white water and more standing in it" % [best, best_n],
			int(c_with[0]) > int(c_bare[0]) * 1.2 + 50 and int(c_with[1]) > int(c_bare[1]),
			"white %d vs %d bare, near field %d vs %d, of %d texels" % [c_with[0], c_bare[0], c_with[1], c_bare[1], c_with[2]])
		# the rocks' pillows at full strength (water_pillow 1.0). Negative: the bake's own 0.7, a smaller share of it white
		var pil0: float = region.get("water_pillow")
		region.set("water_pillow", 0.7)
		var weak: Array = _build(S)
		var c_weak := _tex_counts(weak[1]) if weak[1] != null else [0, 0, 1]
		(weak[0] as Node).free()
		region.set("water_pillow", pil0)
		ok("  the rocks' pillows white at full strength (%.1f)" % pil0, pil0 >= 1.0, "white %d of %d" % [c_with[0], c_with[2]])
		ok("    negative: the bake's own 0.7, a smaller share white", int(c_weak[0]) * 1.15 < int(c_with[0]),
			"%d vs %d" % [c_weak[0], c_with[0]])
		# 5: drawn
		var h := Node3D.new()
		scene.add_child(h)
		region.call("_stream_extras", h, S)
		var inst := 0
		for c in h.get_children():
			if c is MultiMeshInstance3D:
				inst += (c as MultiMeshInstance3D).multimesh.instance_count
		h.free()
		ok("a stream's holder draws its rocks, one instance a rock", inst == best_n, "%d of %d" % [inst, best_n])
	else:
		ok("a river has rocks to bake", false)
	# 6: the water over the bed's steps, every river; the negative on the steepest three
	var worst_u := 0.0
	var worst_id := ""
	var steep: Array = []
	for S: Dictionary in (region.get("region_streams") as Array):
		var id := str(S["id"])
		if not id.begins_with("xd.river."):
			continue
		var b: Array = _build(S)
		if b[1] == null:
			(b[0] as Node).free()
			continue
		var u := _under(b[1])
		(b[0] as Node).free()
		if u > worst_u:
			worst_u = u
			worst_id = id
		var K: PackedFloat32Array = rapid_k.get(id, PackedFloat32Array())
		var ks := 0.0
		for v in K:
			ks += v
		steep.append([ks / maxf(float(K.size()), 1.0), id, u])
	ok("the ribbons' water lies over the ground (under 3% of every river's surface under it)", worst_u < 0.03,
		"worst %s %.1f%%" % [worst_id, 100.0 * worst_u])
	steep.sort()
	steep.reverse()
	var u_on := 0.0
	var u_off := 0.0
	region.set("water_steps", false)
	for e: Array in steep.slice(0, 3):
		var b2: Array = _build(_river(str(e[1])))
		if b2[1] != null:
			u_off += _under(b2[1])
		(b2[0] as Node).free()
		u_on += float(e[2])
	region.set("water_steps", true)
	ok("  negative: without the rows over the steps, more of the steep rivers' water lies under the ground", u_off > u_on * 1.5 + 0.005,
		"%.1f%% vs %.1f%% (summed over three)" % [100.0 * u_off, 100.0 * u_on])
	# 7: the steep rivers are white where they break, not all over (the lower Sitar's blotches): their slope foam, as the
	# shader makes it from each vertex's slope (lib/water_kinds wk_flow_foam), white (over 0.3, a rock's pillow) nowhere and
	# under 0.15 on the mean; negative: the shader's own foam and the slope from row to row, white on over a fifth of them
	# and twice the mean
	var wf_on := 0.0
	var wf_off := 0.0
	var mean_on := 0.0
	var mean_off := 0.0
	for e: Array in steep.slice(0, 3):
		var b3: Array = _build(_river(str(e[1])))
		if b3[1] != null:
			var r3 := _slope_foam(b3[1])
			wf_on += r3[0] / 3.0
			mean_on += r3[1] / 3.0
		(b3[0] as Node).free()
	var run0: float = region.get("water_slope_run")
	var foam0: Dictionary = region.get("water_foam")
	region.set("water_slope_run", 0.0)
	region.set("water_foam", {})
	for e: Array in steep.slice(0, 3):
		var b4: Array = _build(_river(str(e[1])))
		if b4[1] != null:
			var r4 := _slope_foam(b4[1])
			wf_off += r4[0] / 3.0
			mean_off += r4[1] / 3.0
		(b4[0] as Node).free()
	region.set("water_slope_run", run0)
	region.set("water_foam", foam0)
	ok("the steep rivers' slope foam streaks them, white nowhere (under a rock's pillow)", wf_on == 0.0 and mean_on < 0.15 and run0 > 0.0,
		"%.0f%% white, mean foam %.2f (the three steepest)" % [100.0 * wf_on, mean_on])
	ok("  negative: with the shader's own foam and the slope from row to row, white on over a fifth, twice the mean",
		wf_off > 0.2 and mean_off > 2.0 * mean_on, "%.0f%% white, mean %.2f" % [100.0 * wf_off, mean_off])
	# the rockiest stretches, for the shots
	for id: String in rock_of.keys():
		var mine: PackedInt32Array = rock_of[id]
		if mine.size() < 20:
			continue
		var S2 := _river(id)
		var P: Array = S2["pts"]
		var bins := PackedInt32Array()
		bins.resize(20)
		for i in mine:
			var o := i * st
			var bk := 0
			var bd := INF
			for k in range(0, P.size(), 2):
				var d := Vector2(float(P[k][0]) - rocks[o], float(P[k][1]) - rocks[o + 1]).length_squared()
				if d < bd:
					bd = d
					bk = k
			bins[clampi(int(float(bk) / float(P.size()) * 20.0), 0, 19)] += 1
		var top := 0
		for b3 in 20:
			if bins[b3] > bins[top]:
				top = b3
		print("   rocky: %s %d rocks, the most (%d) at %.2f of its length" % [id, mine.size(), bins[top], (float(top) + 0.5) / 20.0])
