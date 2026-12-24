extends SceneTree
## The lake towns mounted in the open world (xsphere/xs_lake_towns_mount.gd), headless, walking the town table:
##   & <godot> --headless --path godot --script res://tests/xs_lake_towns_mount_test.gd ['--' --sphere]
## Needs the drawn bake (godot/data/xanadu-drawn; --sphere: xs01's godot/data/xanadu-ground) and the lake pack
## (godot/data/xanadu-lake/kits), both git-ignored: hard-link them. For every lake town of the table, each check with a negative:
##   - it is mounted when it is fitted to this world's ground (towns.json frame.fit), its cut set; the others named, left out;
##   - THE WORKER: nothing starts with the eye past mount_r; within it the town builds on a worker and is added under the anchor a few parts a frame
##     (the staged add); past drop_r it is dropped;
##   - every lot of the page drawn from its exact pack entry (no massing box), its colliders and its ways;
##   - THE SEAT: the world's ground under each lot is the page's (the cut: within CUT_TOL at its middle), its floor within
##     FLOOR_TOL of it or on its plinth;
##   - NO GAP: under every land lot's footprint (its corners and middle) nothing is open between the house's base and the ground:
##     the ground is within MIN_DROP of the base there, or a plinth's collider stands under it (a ray down from the base);
##   - THE KEEP-OUTS: every lot's footprint and every way's line in the plants' bins (no tree or sward on them);
##   - NO UNTEXTURED SURFACE: every surface of the mounted node has a material, a StandardMaterial3D its albedo texture, a
##     ShaderMaterial its shader (the kit's GLB materials, the plinths' and the ways' library PBR).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")

const CUT_TOL := 0.6
const FLOOR_TOL := 6.0
const PLINTH_MAX := 14.0
const GAP_TOL := 0.45          # a base this far over the ground with nothing under it is a gap (the plinth's MIN_DROP 0.25 + a sample's slack)
const BUILD_WAIT_MS := 600000
const BUILD_MS_MAX := 20000   # the town's build once the pack is warm (the eye at walking pace crosses 28 m in it)

var region: RefCounted = null
var holder: Node3D = null
var mount: RefCounted = null
var table: Array = []
var fails := 0
var passes := 0
var frame := 0
var phase := 0
var t_phase := 0
var cur := 0                    # the town being walked
var sphere := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func neg(name: String, check: Callable, fault: Variant, fix: Variant) -> void:
	var f := bool(check.call(fault))
	var g := bool(check.call(fix))
	ok(name + " (fails the fault, passes the fix)", (not f) and g, "fault %s, fix %s" % [str(f), str(g)])


func _initialize() -> void:
	sphere = OS.get_cmdline_user_args().has("--sphere")
	region = XaRegion.new()
	if not sphere:
		region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  no ground (godot/data/%s: hard-link it from xs01's worktree)" % ("xanadu-ground" if sphere else "xanadu-drawn"))
		quit(1)
		return
	holder = Node3D.new()
	holder.name = "SceneAnchor"
	root.add_child(holder)
	# the town table's seats in the scene frame, as xanadu_open._load_towns gives them
	var T: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	for r_v: Variant in (T["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		var p := Vector2(float(r["x"]), float(r["z"]))
		if not sphere:
			p = region.call("drawn_point", str(r["id"]))
			if p.x == INF:
				continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)
	mount = XsLakeTownsMount.new()
	var n := int(mount.call("setup", region, holder, table, "xs01" if sphere else "drawn"))
	var fit := "xs01" if sphere else "drawn"
	var lake: Dictionary = KData.read_json(XsLakeMount.LAKE_TOWNS)
	var want: Array = []
	var left: Array = []
	for t_v: Variant in (lake["towns"] as Array):
		var t: Dictionary = t_v
		if (t.get("lots", []) as Array).is_empty():
			continue
		if str((t.get("frame", {}) as Dictionary).get("fit", "")) == fit:
			want.append(str(t["key"]))
		else:
			left.append(str(t["key"]))
	ok("the towns fitted to this world's ground (%s) are mounted, their cuts set: %s" % [fit, str(want)],
		n == want.size() and n > 0 and int((mount.get("stats") as Dictionary).get("cuts", 0)) == n and (region.get("town_cuts") as Array).size() == n,
		"%d mounted of %d, %d cuts" % [n, want.size(), int((mount.get("stats") as Dictionary).get("cuts", 0))])
	print("INFO  not fitted to this ground, left out (their layouts need refitting): %s" % str(left))
	mount.set("auto", true)
	t_phase = Time.get_ticks_msec()


func _process(_dt: float) -> bool:
	frame += 1
	if fails > 0 and phase == 0 and frame == 1:
		quit(1)
		return true
	var towns: Array = mount.get("towns")
	if cur >= towns.size():
		print("\n=== xs_lake_towns_mount_test: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	var T: Dictionary = towns[cur]
	var pin: Vector2 = T["pin"]
	var centre := Vector3(pin.x, -520.0, pin.y)
	var key := str(T["key"])
	# Offset probe positions vertically (+Y) above `centre` so testing one shoreline town never steps inside an east-west neighbour's mount_r
	var far := centre + Vector3(0.0, float(T["mount_r"]) * XsLakeTownsMount.WARM_K + 500.0, 0.0)
	var near_out := centre + Vector3(0.0, float(T["mount_r"]) + 200.0, 0.0)
	var inside := centre + Vector3(0.0, float(T["mount_r"]) - 40.0, 0.0)
	match phase:
		0:
			# far off: nothing starts; past mount_r but near: the pack warms on a worker, the town not built
			mount.call("update", far)
			ok("%s: nothing starts with the eye far off (%.0f m)" % [key, far.distance_to(centre)], not bool(mount.call("is_busy")) and T["node"] == null)
			mount.call("update", near_out)
			ok("%s: past mount_r (%.0f m) the pack warms on a worker ahead of the town (or is warm)" % [key, float(T["mount_r"])],
				bool(mount.call("is_busy")) or int((mount.get("stats") as Dictionary).get("city_ms", -1)) >= 0)
			phase = 1
			t_phase = Time.get_ticks_msec()
		1:
			mount.call("update", near_out)
			if bool(mount.call("is_busy")) and Time.get_ticks_msec() - t_phase < BUILD_WAIT_MS:
				return false
			print("INFO  the pack parsed in %d ms" % int((mount.get("stats") as Dictionary).get("city_ms", -1)))
			ok("%s: the town is not built outside its mount_r" % key, T["node"] == null)
			mount.call("update", inside)
			ok("%s: within mount_r the town builds on a worker" % key, bool(mount.call("is_busy")))
			phase = 2
			t_phase = Time.get_ticks_msec()
		2:
			mount.call("update", inside)
			if T["node"] == null and Time.get_ticks_msec() - t_phase < BUILD_WAIT_MS:
				return false
			var nd: Node3D = T["node"]
			var bms := int(((mount.get("stats") as Dictionary)["build_ms"] as Dictionary).get(key, -1))
			ok("%s: the worker's town added under the anchor, %d ms after the eye reached mount_r (the pack warm: under %d ms)" % [key, bms, BUILD_MS_MAX],
				nd != null and nd.get_parent() == holder and bms >= 0 and bms < BUILD_MS_MAX, "%d ms" % bms)
			# the staged add: the parts went in over frames, none of them all at once (xs_lake_towns_mount.gd, THE STAGED ADD)
			var sg: Dictionary = ((mount.get("stats") as Dictionary).get("stage", {}) as Dictionary).get(key, {})
			ok("%s: the town added in stages (%d parts over %d frames)" % [key, int(sg.get("parts", 0)), int(sg.get("frames", 0))],
				int(sg.get("parts", 0)) > 0 and int(sg.get("frames", 0)) > 1, str(sg))
			if nd == null:
				cur += 1
				phase = 0
				return false
			phase = 3
		3:
			# physics frames for the colliders' broadphase before the rays
			if frame % 8 != 0:
				return false
			phase = 4
		4:
			_check_town(T)
			# past drop_r: dropped
			mount.call("update", centre + Vector3(0.0, float(T["drop_r"]) + 200.0, 0.0))
			ok("%s: dropped past drop_r (%.0f m)" % [key, float(T["drop_r"])], T["node"] == null)
			cur += 1
			phase = 0
	return false


func _check_town(T: Dictionary) -> void:
	var key := str(T["key"])
	var t: Dictionary = T["town"]
	var nd: Node3D = T["node"]
	var xf: Transform3D = T["xf"]
	var st: Dictionary = (mount.get("stats") as Dictionary)["built"].get(key, {})
	var lots: Array = t["lots"]
	ok("%s: every lot of the page drawn from its pack entry (%d lots, %d massing)" % [key, lots.size(), int(st.get("massing_lots", -1))],
		int(st.get("lots_placed", 0)) == lots.size() and int(st.get("massing_lots", 1)) == 0, str(st))
	# a collider on every lot but the walk-through ones (box_colliders counts shapes: a hollow room's walls are many)
	var solid_want := 0
	for L_v: Variant in lots:
		if not bool((L_v as Dictionary).get("walk_through", false)):
			solid_want += 1
	ok("%s: its colliders and its ways (%d of %d solid lots hold a collider, %d shapes; %d of %d ways drawn, in %d strips)" % [key, int(st.get("solid_lots", 0)), solid_want,
		int(st.get("box_colliders", 0)), int(st.get("street_ways", 0)), (t.get("ways", []) as Array).size(), int(st.get("street_strips", 0))],
		int(st.get("solid_lots", 0)) >= solid_want and int(st.get("solid_lots", 0)) <= lots.size() and int(st.get("box_colliders", 0)) >= solid_want
			and int(st.get("street_ways", 0)) == (t.get("ways", []) as Array).size()
			and int(st.get("street_strips", 0)) >= int(st.get("street_ways", 0)), str(st))
	# THE STAGED ADD's shapes: every shape queued on a shape body (xanadu/xa_shape_body.gd, split into cell bodies) is on the
	# physics server once the town is in, none left queued, and every cell body at its town body's origin
	var on_server := func(n: Node) -> Array:
		var out: Array = []
		var queued := 0
		var kept := 0
		var stack: Array = [n]
		while not stack.is_empty():
			var c: Node = stack.pop_back()
			stack.append_array(c.get_children())
			if not (c is StaticBody3D and "pending" in c and "kept" in c):
				continue
			queued += int(c.get("shape_count"))
			kept += (c.get("kept") as Array).size()
			if not (c.get("pending") as Array).is_empty():
				out.append("%s: %d shapes still queued" % [c.name, (c.get("pending") as Array).size()])
			elif c.is_inside_tree() and PhysicsServer3D.body_get_shape_count((c as StaticBody3D).get_rid()) < (c.get("kept") as Array).size():
				out.append("%s: %d on the server of %d" % [c.name, PhysicsServer3D.body_get_shape_count((c as StaticBody3D).get_rid()), (c.get("kept") as Array).size()])
			if c.get_parent() is StaticBody3D and "pending" in c.get_parent() and not (c as Node3D).transform.is_equal_approx(Transform3D.IDENTITY):
				out.append("%s: off its body's origin" % c.name)
		if kept != queued:
			out.append("%d shapes on the server of %d queued" % [kept, queued])
		return out
	var sv: Array = on_server.call(nd)
	ok("%s: every queued shape on the physics server (the cell bodies at their body's origin)" % key, sv.is_empty(), str(sv.slice(0, 3)))
	var stray: StaticBody3D = (load("res://xanadu/xa_shape_body.gd") as GDScript).new()
	stray.call("queue_shape", BoxShape3D.new(), Transform3D.IDENTITY)
	neg("%s: ...its negative: a shape body never added is caught" % key, func(n: Node) -> bool: return (on_server.call(n) as Array).is_empty(), stray, Node3D.new())
	stray.free()
	var H := func(x: float, z: float) -> float:
		var s := xf * Vector3(x, 0.0, z)
		return float(region.call("height_at", s.x, s.z))
	# THE SEAT: the world's ground under a lot the page's (the cut), its floor on it or on its plinth
	var rec: Dictionary = {}
	for r_v: Variant in (region.get("town_cuts") as Array):
		if str((r_v as Dictionary)["key"]) == key:
			rec = r_v
	var page_g := func(x: float, z: float) -> float:
		return XsLakeMount._bil(rec["grid"], int(rec["gn"]), float(rec["gcell"]), float(rec["ghalf"]), x, z) + float(rec["level"])
	var seat := func(h: Callable) -> Array:
		var out: Array = []
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("water", false)):
				continue
			var d := float(h.call(float(L["x"]), float(L["z"]))) - float(page_g.call(float(L["x"]), float(L["z"])))
			if absf(d) > CUT_TOL:
				out.append("%s %.2f m" % [str(L.get("id", "")), d])
		return out
	var off: Array = seat.call(H)
	ok("%s: the world's ground under every lot is the page's (within %.1f m)" % [key, CUT_TOL], off.is_empty(), "%d, first %s" % [off.size(), str(off.slice(0, 3))])
	neg("%s: ...its negative: the ground without the cut is caught" % key, func(h: Callable) -> bool: return (seat.call(h) as Array).is_empty(),
		func(x: float, z: float) -> float: return float(H.call(x, z)) + (3.0 if int(floor(x)) % 2 == 0 else -3.0), H)
	var floors := func(h: Callable) -> Array:
		var out: Array = []
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("water", false)):
				continue
			var y := -520.0 + float(L["y"])
			var g := float(h.call(float(L["x"]), float(L["z"])))
			if y - g > FLOOR_TOL:
				var lo := XsLakePlinths.ground_min(h, float(L["x"]), float(L["z"]), float(L["w"]), float(L["d"]), float(L.get("ry", 0.0)))
				if y - lo <= PLINTH_MAX:
					continue
			if absf(y - g) > FLOOR_TOL:
				out.append("%s %.1f m" % [str(L.get("id", "")), y - g])
		return out
	var fo: Array = floors.call(H)
	ok("%s: every floor on its ground or its plinth" % key, fo.is_empty(), "%d, first %s" % [fo.size(), str(fo.slice(0, 3))])
	neg("%s: ...its negative: the town 20 m up is caught" % key, func(h: Callable) -> bool: return (floors.call(h) as Array).is_empty(),
		func(x: float, z: float) -> float: return float(H.call(x, z)) - 20.0, H)
	# NO GAP: a ray down from the base at each sample of the footprint meets a plinth or the ground is within GAP_TOL
	var space := nd.get_world_3d().direct_space_state
	var gaps := func(mask_plinths: bool) -> Array:
		var out: Array = []
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("water", false)) or bool(L.get("ruin", false)) or bool(L.get("bridge", false)):
				continue
			var base := -520.0 + float(L.get("base", L["y"]))
			var c := cos(float(L.get("ry", 0.0)))
			var s := sin(float(L.get("ry", 0.0)))
			for uv: Vector2 in [Vector2(0, 0), Vector2(-0.45, -0.45), Vector2(0.45, -0.45), Vector2(0.45, 0.45), Vector2(-0.45, 0.45)]:
				var u := uv.x * float(L["w"])
				var v := uv.y * float(L["d"])
				var lx := float(L["x"]) + u * c + v * s
				var lz := float(L["z"]) - u * s + v * c
				var g := float(H.call(lx, lz))
				if base - g <= GAP_TOL:
					continue
				var a := xf * Vector3(lx, base - 0.1, lz)
				var b := xf * Vector3(lx, g - 0.05, lz)
				var hit: Dictionary = {}
				if not mask_plinths:
					var q := PhysicsRayQueryParameters3D.create(holder.to_global(a), holder.to_global(b))
					q.hit_from_inside = true      # the ray starts inside the plinth (its top is a hair under the base)
					hit = space.intersect_ray(q)
				if hit.is_empty():
					out.append("%s %.1f m" % [str(L.get("id", "")), base - g])
					break
		return out
	var gp: Array = gaps.call(false)
	ok("%s: no gap under any house (a plinth under every base over its ground)" % key, gp.is_empty(), "%d, first %s" % [gp.size(), str(gp.slice(0, 3))])
	neg("%s: ...its negative: the plinths taken away are caught" % key, func(m: bool) -> bool: return (gaps.call(m) as Array).is_empty(), true, false)
	# THE KEEP-OUTS: the plants' bins hold every lot and every way
	var tb := {}
	var stub := KeepStub.new()
	stub.trail_bins = tb
	mount.call("keep_plants", stub)
	var kept := func(bins: Dictionary) -> Array:
		var out: Array = []
		for e_v: Variant in XsLakeMount.world_lots(t, T["pin"]):
			var p: Vector2 = (e_v as Dictionary)["p"]
			if not bins.has(Vector2i(floori(p.x / XsLakeTownsMount.KEEP_BIN), floori(p.y / XsLakeTownsMount.KEEP_BIN))):
				out.append(str(((e_v as Dictionary)["lot"] as Dictionary).get("id", "")))
		for w_v: Variant in XsLakeMount.world_ways(t, T["pin"]):
			for p_v: Variant in ((w_v as Dictionary)["pts"] as Array):
				var p2 := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
				if not bins.has(Vector2i(floori(p2.x / XsLakeTownsMount.KEEP_BIN), floori(p2.y / XsLakeTownsMount.KEEP_BIN))):
					out.append("way " + str((w_v as Dictionary).get("tag", "")))
					break
		return out
	var ko: Array = kept.call(tb)
	ok("%s: every lot and way kept clear of the plants and the sward (%d bins)" % [key, tb.size()], ko.is_empty(), "%d, first %s" % [ko.size(), str(ko.slice(0, 3))])
	neg("%s: ...its negative: no keep-outs is caught" % key, func(b: Dictionary) -> bool: return (kept.call(b) as Array).is_empty(), {}, tb)
	stub.free()
	# NO UNTEXTURED SURFACE
	var exempt := {}
	var bare := func(n: Node) -> Array:
		var out: Array = []
		var stack: Array = [n]
		while not stack.is_empty():
			var c: Node = stack.pop_back()
			stack.append_array(c.get_children())
			var cpath := str(c.get_path()) if c.is_inside_tree() else str(c.name)
			var m: Mesh = null
			var gi: GeometryInstance3D = null
			if c is MeshInstance3D:
				m = (c as MeshInstance3D).mesh
				gi = c
			elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh != null:
				m = (c as MultiMeshInstance3D).multimesh.mesh
				gi = c
			if m == null:
				continue
			for si in range(m.get_surface_count()):
				var mat: Material = gi.material_override
				if mat == null and c is MeshInstance3D:
					mat = (c as MeshInstance3D).get_surface_override_material(si)
				if mat == null:
					mat = m.surface_get_material(si)
				if mat == null:
					out.append("%s[%d] no material" % [c.name, si])
				elif mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture == null:
					# named and let through: the city's lamp fixtures (krator/kit_lighting.gd: shade, cord and bulb, the scene's
					# own), glass (transparent), and the kit's vertex-coloured trims (its void, ember, bulb and pane colours)
					var sm := mat as StandardMaterial3D
					if cpath.contains("/Lights/"):
						exempt["lamp fixtures (kit_lighting)"] = int(exempt.get("lamp fixtures (kit_lighting)", 0)) + 1
					elif sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
						exempt["glass"] = int(exempt.get("glass", 0)) + 1
					elif sm.vertex_color_use_as_albedo:
						exempt["kit vertex-coloured " + sm.resource_name] = int(exempt.get("kit vertex-coloured " + sm.resource_name, 0)) + 1
					else:
						out.append("%s[%d] %s untextured %s" % [c.name, si, mat.resource_name, cpath.right(80)])
				elif mat is ShaderMaterial and (mat as ShaderMaterial).shader == null:
					out.append("%s[%d] no shader" % [c.name, si])
		return out
	var bu: Array = bare.call(nd)
	print("INFO  let through: ", exempt)
	ok("%s: no untextured surface in the mounted town" % key, bu.is_empty(), "%d, first %s" % [bu.size(), str(bu.slice(0, 4))])
	var probe := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.material = StandardMaterial3D.new()
	probe.mesh = bm
	neg("%s: ...its negative: a flat-coloured box is caught" % key, func(n: Node) -> bool: return (bare.call(n) as Array).is_empty(), probe, Node3D.new())
	probe.free()


## what keep_plants asks of the plants (xa_flora.gd's trail_bins)
class KeepStub extends Object:
	var trail_bins := {}
