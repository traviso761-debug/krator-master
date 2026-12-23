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
##   8. the walker stands on the rocks: rays down onto those round it stop in their upper half (negative: without their
##      shapes, through to the bed).
##   8b. no frame spends over 8 ms remaking the walker's ground and its rocks (the shapes made on a worker, added a
##      few a frame; negative: all in one frame).
##   9. the clear look (the bed seen through the water, caustics: KWaterBake.clear_material, after QZVFX water3d) on the
##      rivers and the lakes (negative: a ribbon built with it off).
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
var col_frames := 0
var col_fmax := 0.0
var col_phase := 0          # 8: the walker's ground remade round a rock, waited on for the physics (frames)
var col_c := Vector3.ZERO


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
	if col_phase == 0 and Time.get_ticks_msec() - t0 > 600000:
		ok("the drawn world carved its rivers within 10 min", false)
		_finish()
		return true
	region = scene.get("region")
	if region == null or not bool(region.get("riv_on")):
		return false
	frames_after += 1
	if frames_after < 120:
		return false
	if col_phase == 0:
		_checks()
		col_phase = 1
		return false
	# the walker's ground: (a) made at once round the rock (collide_now, as at a jump; its rocks then come a few a frame,
	# rock_collision_step, stepped here as the scene's own update is held still); (b) made as a walk makes it, from a window
	# 400 m off (the heights on a worker, a quarter of the ground a frame, the rocks a few a frame, the old ground freed whole:
	# eh_region_ground _poll_collision), each frame timed; (c) the same with every rock's shape in one frame (the negative);
	# (d) without the rocks (the negative of the standing)
	if col_phase in [1, 5, 15]:
		col_frames += 1
		if bool(region.call("rock_collision_step")) and col_frames < 3000:
			return false
		col_phase += 1
		if col_phase != 2:
			col_frames = 0
			col_fmax = 0.0
			region.call("_update_collision", col_c)
		return false
	if col_phase in [7, 17]:
		col_frames += 1
		var tf := Time.get_ticks_usec()
		region.call("_poll_collision")
		region.call("_collision_extras_step")
		col_fmax = maxf(col_fmax, float(Time.get_ticks_usec() - tf) / 1000.0)
		if bool(region.call("collision_busy")) and col_frames < 3000:
			return false
		col_phase += 1
		return false
	col_phase += 1
	if col_phase == 4:
		_col_checks(true, "made at once (a jump)")
		region.call("collide_now", col_c + Vector3(400.0, 0.0, 0.0))
		col_frames = 0
	elif col_phase == 10:
		_col_checks(true, "made as a walk makes it")
		var st: Dictionary = region.get("stats")
		ok("no frame spends more than 8 ms remaking the walker's ground and its rocks", col_fmax <= 8.0 and col_frames > 4,
			"worst frame %.2f ms (the ground's own %.2f, the rocks' %.2f), %d frames, %d shapes" % [col_fmax,
			float(st.get("collision_frame_max_ms", 0.0)), float(st.get("rock_collide_frame_max_ms", 0.0)), col_frames,
			int(st.get("rock_colliders", 0))])
		region.set("rock_col_budget_ms", 1.0e6)
		region.call("collide_now", col_c + Vector3(400.0, 0.0, 0.0))
		col_frames = 0
		col_phase = 14
	elif col_phase == 20:
		ok("  negative: every rock's shape in one frame, over 8 ms", col_fmax > 8.0, "worst frame %.2f ms" % col_fmax)
		region.set("rock_col_budget_ms", 3.0)
		region.set("rock_collide", false)
		region.call("collide_now", col_c)
		col_phase = 30
	elif col_phase == 34:
		_col_checks(false)
		region.set("rock_collide", true)
		_finish()
		return true
	return false


## 8: rays down onto the rocks within 100 m of col_c stop in each rock's upper half (on: a walker stands on them; off, the
## negative: none is stopped by a rock's shape). The walker's ground is coarser than the drawn bed and lies over the middle of
## 4-17% of the rocks wherever it is looked at (2026-12-23), so a ray stopped high up is counted by the shape it hit
func _col_checks(on: bool, what := "") -> void:
	var rk: PackedFloat32Array = region.get("rocks")
	var st := XaRegion.ROCK_STRIDE
	var body: Node3D = null
	for n in scene.find_children("GroundCollision", "StaticBody3D", true, false):
		body = n
		break
	if body == null:
		ok("the walker's ground is there to stand rocks on", false)
		return
	var space := scene.get_world_3d().direct_space_state
	var tried := 0
	var held := 0
	var on_rock := 0
	for i in rk.size() / st:
		var o := i * st
		if Vector2(rk[o] - col_c.x, rk[o + 1] - col_c.z).length() > 100.0:
			continue
		tried += 1
		var base := rk[o + 4]
		var top := rk[o + 5]
		var a := body.global_transform * Vector3(rk[o], top + 5.0, rk[o + 1])
		var b := body.global_transform * Vector3(rk[o], base - 3.0, rk[o + 1])
		var q := PhysicsRayQueryParameters3D.create(a, b)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			if hit["collider"] == body and PhysicsServer3D.shape_get_type(PhysicsServer3D.body_get_shape(body.get_rid(), int(hit["shape"]))) == PhysicsServer3D.SHAPE_CONVEX_POLYGON:
				on_rock += 1
			var y := (body.global_transform.affine_inverse() * (hit["position"] as Vector3)).y
			if y > base + 0.5 * (top - base):
				held += 1
	var share := float(held) / maxf(float(tried), 1.0)
	var cols := int((region.get("stats") as Dictionary).get("rock_colliders", 0))
	if on:
		ok("the walker stands on the rocks, %s: rays down stop in their upper half (%d near the walker)" % [what, tried],
			tried >= 20 and share > 0.9 and on_rock > tried * 0.8, "%d of %d (%d by a rock), %d shapes, all in %.0f ms" % [held, tried, on_rock, cols,
			float((region.get("stats") as Dictionary).get("rock_collide_ms", 0.0))])
	else:
		ok("  negative: without their shapes no ray is stopped by a rock", on_rock == 0 and share < 0.5, "%d of %d; %d stopped by the walker's coarser ground" % [on_rock, tried, held])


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
		var shade := -1
		for c in h.get_children():
			if c is MultiMeshInstance3D:
				# the rocks' contact shade (krator/rock_contact_ao.gd, off under --no-rock-ao) is its own node: not a rock
				if c.name == "RocksAO":
					shade = (c as MultiMeshInstance3D).multimesh.instance_count
				else:
					inst += (c as MultiMeshInstance3D).multimesh.instance_count
		h.free()
		ok("a stream's holder draws its rocks, one instance a rock", inst == best_n, "%d of %d" % [inst, best_n])
		ok("  and the rocks' contact shade one box a rock (or none, under --no-rock-ao)",
			shade == best_n or (shade == -1 and OS.get_cmdline_user_args().has("--no-rock-ao")), "%d of %d" % [shade, best_n])
	else:
		ok("a river has rocks to bake", false)
	# 6: the water over the bed's steps, every river; the negative on the steepest ten (three showed it while the beds still
	# had their stairs: xa_region_ground.gd THE LIPS LET DOWN took most of what the rows are for, 0.7% to 0.4%)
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
	for e: Array in steep.slice(0, 10):
		var b2: Array = _build(_river(str(e[1])))
		if b2[1] != null:
			u_off += _under(b2[1])
		(b2[0] as Node).free()
		u_on += float(e[2])
	region.set("water_steps", true)
	ok("  negative: without the rows over the steps, more of the steep rivers' water lies under the ground", u_off > u_on * 1.5 + 0.005,
		"%.2f%% vs %.2f%% (summed over ten)" % [100.0 * u_off, 100.0 * u_on])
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
	# 9: the clear look (KWaterBake.clear_material) on the rivers and the lakes, its caustics loaded; negative: a ribbon
	# built with it off has none
	var b9: Array = _build(_river("xd.river.17"))
	var m9 := (b9[1] as MeshInstance3D).material_override as ShaderMaterial if b9[1] != null else null
	var riv_clear: bool = m9 != null and m9.get_shader_parameter("clear_look") == true and m9.get_shader_parameter("caustic_tex") is Texture2D
	(b9[0] as Node).free()
	var lakes_n := 0
	var lakes_clear := 0
	var imported := 0
	var unclear: Array = []
	var wn: Node = region.get("water_node")
	for mi: Node in (wn.find_children("*", "MeshInstance3D", true, false) if wn != null else []):
		var sm := (mi as MeshInstance3D).material_override as ShaderMaterial
		if sm != null and sm.shader != null and sm.shader.resource_path.ends_with("water_still.gdshader") and sm.get_shader_parameter("shore") == true:
			# (the region's own lakes, under its water node: a station's pools keep their own look)
			if mi.has_meta("water_shore"):
				imported += 1
				continue
			lakes_n += 1
			if sm.get_shader_parameter("clear_look") == true:
				lakes_clear += 1
			elif unclear.size() < 4:
				unclear.append("%s (under %s)" % [mi.name, mi.get_parent().name])
	ok("the clear look on the rivers and the lakes, its caustics loaded", riv_clear and lakes_n > 0 and lakes_clear == lakes_n,
		"river %s, %d of %d of the region's lakes (%d imported waters among them as they were) %s" % [riv_clear, lakes_clear, lakes_n, imported, ", ".join(unclear)])
	region.set("water_clear", false)
	var b9n: Array = _build(_river("xd.river.17"))
	var m9n := (b9n[1] as MeshInstance3D).material_override as ShaderMaterial if b9n[1] != null else null
	ok("  negative: a ribbon built with it off has none", m9n != null and m9n.get_shader_parameter("clear_look") != true)
	(b9n[0] as Node).free()
	region.set("water_clear", true)
	# 8 (in two frames' time): the walker's ground remade round the rockiest river's densest rock
	var rk: PackedFloat32Array = region.get("rocks")
	if rk.size() >= XaRegion.ROCK_STRIDE:
		var bi := 0
		var bn := -1
		for i in range(0, rk.size() / XaRegion.ROCK_STRIDE, 37):
			var cnt := 0
			for j in range(0, rk.size() / XaRegion.ROCK_STRIDE, 7):
				if Vector2(rk[j * XaRegion.ROCK_STRIDE] - rk[i * XaRegion.ROCK_STRIDE], rk[j * XaRegion.ROCK_STRIDE + 1] - rk[i * XaRegion.ROCK_STRIDE + 1]).length() < 60.0:
					cnt += 1
			if cnt > bn:
				bn = cnt
				bi = i
		col_c = Vector3(rk[bi * XaRegion.ROCK_STRIDE], 0.0, rk[bi * XaRegion.ROCK_STRIDE + 1])
	# (the scene's own frame would move the ground's window back round its eye: held still for the rest of the test)
	scene.set_process(false)
	region.call("collide_now", col_c)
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
