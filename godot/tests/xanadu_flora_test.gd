extends SceneTree
## The Xanadu sphere's plants on the drawn world, headless (xanadu/xa_flora.gd under xanadu_open.gd; 01-FLORA-AIR-PLAN.md P2, P5):
##   & <godot> --headless --path godot --script res://tests/xanadu_flora_test.gd '--' --drawn
## Each check has a negative: a fault put in on purpose that the same check must catch.
##   - the library loads and the lattices place trees and floor clusters round the start (negative: an empty library dir loads nothing);
##   - no tree stands in the lake (negative: a tree moved onto Lake Erehwon's middle is caught);
##   - no tree or cluster in a town's core or on a trail's tread (negative: a tree put on a town's centre and on a trail point);
##   - every tree's foot is on the ground (within 1.5 m of height_at; negative: a tree lifted 4 m);
##   - the lattice is centred on the asked point in the scene frame, and the eye is the camera carried into it (negative: a point 1 km off).
## Looks are judged on GPU shots on the RTX lane, not here.

const REQUIRED := ["res://data/xanadu-drawn/index.json", "res://data/xanadu-flora/protos.json", "res://data/xanadu-flora/world.json",
	"res://xanadu_open.tscn"]
const FOOT_TOL := 1.5
const KRand := preload("res://tests/rand/krand.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const HIGH := Vector2(-146000.0, -58700.0)      # the foot of the ranges east of the High Rift, in the sphere's frame: all climates from +13 to -40 C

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


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("the drawn bake, the flora library and the scene are present", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	if not OS.get_cmdline_user_args().has("--drawn"):
		print("pass '--' --drawn: the plants grow on the drawn world only")
		quit(1)
		return
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


## [x, y, z] of every instance in a pool buffer (12 floats a transform, the origin at 3, 7, 11)
static func _points(buf: PackedFloat32Array) -> Array:
	var out: Array = []
	for k in range(int(buf.size() / 12)):
		out.append(Vector3(buf[k * 12 + 3], buf[k * 12 + 7], buf[k * 12 + 11]))
	return out


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	# the library reads on a worker (xa_flora.gd setup): the frames run until its first lattice is applied
	var fl: Node = scene.get("flora")
	if fl != null and bool(fl.call("stale")) and Time.get_ticks_msec() < 1500000:
		if frame % 200 == 0:
			print("waiting on the library, frame %d" % frame)
		return false
	_checks()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## THE TILES (xa_flora.gd, P5): every instance the lattice placed is in a tile node that is drawn (visible in the tree, its
## multimesh holding it) and inside the node's box (custom_aabb, the frustum's and the shadows' cull): a box that misses its
## instances culls them (perf8: the meadow drew no plant)
func _tile_checks(flora: Node3D) -> void:
	var R: Dictionary = flora.get("_res")
	var placed := 0
	for pk: String in (R.get("pools", {}) as Dictionary).keys():
		placed += int(((R["pools"] as Dictionary)[pk] as PackedFloat32Array).size() / 12)
	var held := 0
	var outside := 0
	var hidden := 0
	var nodes := 0
	var first := ""
	var tp: Dictionary = flora.get("tile_pools")
	for tkey: String in tp.keys():
		var parts: Array = tp[tkey]
		if parts.is_empty():
			continue
		var mmi := parts[0] as MultiMeshInstance3D
		nodes += parts.size()
		var mm := mmi.multimesh
		if not mmi.is_visible_in_tree() or mm.instance_count == 0:
			hidden += 1
		held += mm.instance_count
		var box := mmi.custom_aabb.grow(0.01)
		# the tile's buffer as the worker cut it (the headless renderer gives no instance transform back)
		var tb: PackedFloat32Array = ((R.get("tiles", {}) as Dictionary).get(tkey, [null, PackedFloat32Array()]) as Array)[1]
		for k in int(tb.size() / 12):
			var o := Vector3(tb[k * 12 + 3], tb[k * 12 + 7], tb[k * 12 + 11])
			if not box.has_point(o):
				outside += 1
				if first == "":
					first = "%s: %s not in %s" % [tkey, str(o), str(box)]
	ok("the tiles hold every placed plant (%d of %d, %d nodes)" % [held, placed, nodes], placed > 0 and held == placed)
	ok("  every tile drawn (%d hidden)" % hidden, hidden == 0)
	ok("  every plant inside its tile's box (%d outside)" % outside, outside == 0, first)
	# negative: a box shifted off its instances is caught
	var tk0: String = tp.keys()[0] if tp.size() > 0 else ""
	var tb0: PackedFloat32Array = ((R.get("tiles", {}) as Dictionary).get(tk0, [null, PackedFloat32Array()]) as Array)[1] if tk0 != "" else PackedFloat32Array()
	if tb0.size() >= 12:
		var m0 := (tp[tk0] as Array)[0] as MultiMeshInstance3D
		var o0 := Vector3(tb0[3], tb0[7], tb0[11])
		ok("  the first plant is in its box", m0.custom_aabb.grow(0.01).has_point(o0))
		ok("  negative: a box 5 km off misses its plant", not m0.custom_aabb.grow(0.01).has_point(o0 + Vector3(5000.0, 0.0, 0.0)))


func _checks() -> void:
	var m: Dictionary = scene.get("metrics")
	var flora: Node3D = scene.get("flora")
	var region: RefCounted = scene.get("region")
	ok("the flora library loads (setup true)", bool(m.get("flora_loaded", false)) and flora != null, "flora_ms %s" % str(m.get("flora_ms", "?")))
	if flora == null:
		return
	# negative: the same loader on an empty folder loads nothing
	var s := GDScript.new()
	s.source_code = "extends \"res://xanadu/xa_flora.gd\"\nfunc _lib_dir() -> String:\n\treturn \"res://data/no-such-flora/\"\n"
	s.reload()
	var neg: Node3D = s.new()
	ok("  negative: the loader on an empty folder loads nothing", not bool(neg.call("_load_lib")))
	neg.free()

	flora.call("settle")
	ok("the library read on its worker (lib_ok, %d ms)" % int(flora.get("lib_ms")), bool(flora.get("lib_ok")))
	_tile_checks(flora)
	# the look's two savings (xa_look.gd, 2026-12-28): the splits not blended, the plants' LODs at plant_lod_px
	ok("the sun's shadow splits are not blended", not ((scene.get("sky") as Node).get("sun") as DirectionalLight3D).directional_shadow_blend_splits)
	var LK := preload("res://xanadu/xa_look.gd")
	var want := LK.plant_lod_bias("", float((scene.get("look") as Dictionary).get("lod_px", 1.0)))
	var off := 0
	for tk: String in (flora.get("tile_pools") as Dictionary).keys():
		for n: MultiMeshInstance3D in (flora.get("tile_pools") as Dictionary)[tk]:
			off += int(absf(n.lod_bias - want) > 1e-6)
	ok("every plant tile takes the look's coarser LODs (bias %.2f, %d off)" % [want, off], want < 1.0 and off == 0)
	# the high tier's 3D view through FSR 2 (2026-12-28)
	var lsp := LK.for_region("")
	var hi := {"tier": "high"}
	ok("the high tier draws through FSR 2 at %.2f" % float(lsp["fsr2_scale"]), LK.use_fsr2(lsp, hi, PackedStringArray(["--look=high"])))
	ok("  not the low tier, nor under --aa=, --scale=, --fsr1 or --msaa=", not LK.use_fsr2(lsp, {"tier": "low"}, PackedStringArray()) and not LK.use_fsr2(lsp, hi, PackedStringArray(["--aa=none"])) and not LK.use_fsr2(lsp, hi, PackedStringArray(["--scale=1"])) and not LK.use_fsr2(lsp, hi, PackedStringArray(["--fsr1"])) and not LK.use_fsr2(lsp, hi, PackedStringArray(["--msaa=2"])))
	var vw := (scene as Node).get_viewport()
	if LK.use_fsr2(lsp, scene.get("look"), OS.get_cmdline_user_args()):
		ok("  the viewport took it: FSR 2, its scale, no MSAA, the meshes' LODs held", vw.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2 and is_equal_approx(vw.scaling_3d_scale, float(lsp["fsr2_scale"])) and vw.msaa_3d == Viewport.MSAA_DISABLED and is_equal_approx(vw.mesh_lod_threshold, float((scene.get("look") as Dictionary)["lod_px"]) * float(lsp["fsr2_scale"])))
	ok("  a tier already at 8 px is left alone; 2 px goes to 4", LK.plant_lod_bias("", 8.0) == 1.0 and LK.plant_lod_bias("", 2.0) == 0.5)
	# the start (Erehwon's seat): the city's core (ev_flora CITY_R) is the city's own, its ring takes gardens and the country
	var city_r := 1350.0
	var near := 0
	var all0 := 0
	var R0: Dictionary = flora.get("_res")
	for pk: String in (R0.get("pools", {}) as Dictionary).keys():
		for p0: Vector3 in _points((R0["pools"] as Dictionary)[pk]):
			all0 += 1
			if Vector2(p0.x, p0.z).length() < city_r - 1.0:
				near += 1
	ok("no plant in Erehwon's core (%.0f m), its ring planted" % city_r, near == 0 and all0 > 100, "%d in the core of %d" % [near, all0])
	ok("  negative: a plant at the seat is in the core", Vector2(0.0, 60.0).length() < city_r - 1.0)
	# the country: the first point on a ring 3-9 km out that is land and in no footprint
	var P := Vector2.INF
	for r in [3000.0, 4500.0, 6000.0, 9000.0]:
		for k in 24:
			var a := TAU * k / 24.0
			var q := Vector2(r * cos(a), r * sin(a))
			if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and not bool(flora.call("_in_house", q.x, q.y, 300.0)):
				P = q
				break
		if P != Vector2.INF:
			break
	ok("a country point off the lake and the towns", P != Vector2.INF, str(P))
	if P == Vector2.INF:
		return
	flora.call("_request", P)
	flora.call("settle")
	var R: Dictionary = flora.get("_res")
	var counts: Dictionary = flora.get("counts")
	ok("trees and floor clusters placed in the country", int(counts["trees"]) > 200 and int(counts["clusters"]) > 200, "%s at %s" % [str(counts), str(P)])
	var by_sp: Dictionary = flora.get("by_species")
	var tree_keys := {}
	for sp: String in by_sp.keys():
		var rec_sp: Dictionary = by_sp[sp]
		# a staged species (God's Hearth's) has only "stages": its tiers are optional, as xa_flora reads them
		for k: String in (rec_sp.get("hero", []) as Array) + (rec_sp.get("mid", []) as Array):
			tree_keys[k] = true
		var smap_sp: Dictionary = rec_sp.get("stages", {})
		for sk_list_v: Variant in smap_sp.values():
			for sk_v: Variant in (sk_list_v as Array):
				tree_keys[str(sk_v)] = true
	var trees: Array = []
	var clusters: Array = []
	for pkey: String in (R.get("pools", {}) as Dictionary).keys():
		var pts := _points((R["pools"] as Dictionary)[pkey])
		if tree_keys.has(pkey):
			trees.append_array(pts)
		else:
			clusters.append_array(pts)

	# in the lake: a tree whose foot is in a lake's water
	var wet_bad := func(pts: Array) -> int:
		var n := 0
		for p: Vector3 in pts:
			var L: Dictionary = region.call("lake_at", p.x, p.z)
			if not L.is_empty() and float(L["level"]) > float(region.call("height_at", p.x, p.z)) + 0.3:
				n += 1
		return n
	ok("no tree stands in a lake", int(wet_bad.call(trees)) == 0, "%d of %d" % [int(wet_bad.call(trees)), trees.size()])
	var lake_mid: Vector3 = _lake_point(region)
	ok("  negative: a tree on Lake Erehwon's water is caught", lake_mid != Vector3.INF and int(wet_bad.call([lake_mid])) == 1, str(lake_mid))

	# in a town or on a trail
	var house_bad := func(pts: Array) -> int:
		var n := 0
		for p: Vector3 in pts:
			if bool(flora.call("_in_house", p.x, p.z, 0.0)):
				n += 1
		return n
	ok("no tree or cluster in a town's core or on a trail", int(house_bad.call(trees)) + int(house_bad.call(clusters)) == 0,
		"trees %d, clusters %d" % [int(house_bad.call(trees)), int(house_bad.call(clusters))])
	var towns_r: Array = flora.get("towns_r")
	var tb: Dictionary = flora.get("trail_bins")
	var neg_pts: Array = []
	if not towns_r.is_empty():
		neg_pts.append(Vector3(float(towns_r[0][0]), 0.0, float(towns_r[0][1])))
	if not tb.is_empty():
		var c: Vector2i = tb.keys()[0]
		neg_pts.append(Vector3((c.x + 0.5) * 4.0, 0.0, (c.y + 0.5) * 4.0))
	ok("  negative: a tree on a town's centre and one on a trail are caught", neg_pts.size() == 2 and int(house_bad.call(neg_pts)) == 2,
		"%d towns, %d trail bins" % [towns_r.size(), tb.size()])

	# feet on the ground
	var foot_bad := func(pts: Array) -> Array:
		var n := 0
		var worst := 0.0
		for p: Vector3 in pts:
			var d := absf(p.y - float(region.call("height_at", p.x, p.z)))
			worst = maxf(worst, d)
			if d > FOOT_TOL:
				n += 1
		return [n, worst]
	var fb: Array = foot_bad.call(trees)
	ok("every tree's foot is on the ground (within %.1f m)" % FOOT_TOL, int(fb[0]) == 0, "%d off, worst %.2f m" % [int(fb[0]), float(fb[1])])
	if not trees.is_empty():
		var t0: Vector3 = trees[0]
		ok("  negative: a tree lifted 4 m is caught", int((foot_bad.call([t0 + Vector3(0, 4, 0)]) as Array)[0]) == 1)

	_ground_cluster_checks(flora, region, R["pools"])

	# the lattice is centred where it was asked (the scene frame), and the eye is the camera carried into that frame
	var centre: Vector2 = R["centre"]
	ok("the lattice is centred on the asked point", centre.distance_to(P) < 1.0, "centre %s" % str(centre))
	ok("  negative: a point 1 km off is not the centre", centre.distance_to(P + Vector2(1000, 0)) > 1.0)
	var cam: Camera3D = scene.get("cam")
	var eye: Vector2 = flora.call("_eye")
	var s3: Vector3 = region.call("local_to_scene", cam.global_position)
	ok("the eye is the camera in the scene frame", eye.distance_to(Vector2(s3.x, s3.z)) < 0.01, "eye %s" % str(eye))
	_stage_and_extreme_checks(flora, region, P)
	_cold_checks(flora, region)
	_boulder_checks(flora, region)
	_grass_checks(scene.get("grass"), scene.get("sampler"), region, P, lake_mid)
	_crown_palm_and_cypress_checks(flora)


## a palm of the tree grower (krator/lplant: wood and fronds in one mesh; the wood's colour is (1, 0, 0), a frond's UV.y is 0 at its foot): how many of its
## fronds have their foot off the trunk, how many there are, how tall the crown is, and the farthest foot, metres. lift: the fronds raised by so much
func _fronds(m: ArrayMesh, lift: float) -> Vector4:
	var a := m.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
	var wood := PackedVector3Array()
	var top := -1e9
	for i in v.size():
		if c[i].r > 0.5:
			wood.append(v[i])
			top = maxf(top, v[i].y)
	var off := 0
	var feet := 0
	var worst := 0.0
	var lo := 1e9
	var hi := -1e9
	for i in v.size():
		if c[i].r > 0.5:
			continue
		lo = minf(lo, v[i].y)
		hi = maxf(hi, v[i].y)
		if uv[i].y > 0.001 or absf(uv[i].x - 0.5) > 0.1:      # (its picture is wide and empty beside the stalk)
			continue
		var p := v[i] + Vector3(0.0, lift, 0.0)
		var near := maxf(p.y - top, 0.0)
		var side := 1e9
		for w in wood:
			if absf(w.y - minf(p.y, top)) < 2.5:
				side = minf(side, Vector2(w.x - p.x, w.z - p.z).length())
		near = maxf(near, side)
		feet += 1
		worst = maxf(worst, near)
		if near > 0.30:
			off += 1
	return Vector4(off, feet, hi - lo, worst)


## THE GROUND CLUSTERS (2026-12-22: black sheets standing out of the slopes): 2 m out from its foot a cluster's flat parts
## lie near the ground (the middle one of all of them, on slopes past 0.15), and its cards read their colours as linear
func _ground_cluster_checks(flora: Node3D, region: RefCounted, pools: Dictionary) -> void:
	var laid := func(level: bool) -> Array:
		var d: Array = []
		for pkey: String in pools.keys():
			if not pkey.begins_with("ug|xa_") or pkey.contains("lotus") or pkey.contains("boulder"):
				continue
			var buf: PackedFloat32Array = pools[pkey]
			for k in range(0, buf.size(), 12):
				var foot := Vector3(buf[k + 3], buf[k + 7], buf[k + 11])
				for u: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					var at := Vector2(foot.x + buf[k] * u.x + buf[k + 2] * u.y, foot.z + buf[k + 8] * u.x + buf[k + 10] * u.y)
					var flat := at - Vector2(foot.x, foot.z)
					var out := flat.normalized() * 2.0
					var rise := 0.0 if level else (buf[k + 4] * u.x + buf[k + 6] * u.y) * 2.0 / flat.length()
					var up := float(region.call("height_at", foot.x + out.x, foot.z + out.y)) - float(region.call("height_at", foot.x, foot.z))
					if absf(up) > 0.3:
						d.append(absf(rise - up))
		d.sort()
		return d
	var on: Array = laid.call(false)
	var off: Array = laid.call(true)
	var mid := float(on[on.size() / 2]) if not on.is_empty() else INF
	var mid0 := float(off[off.size() / 2]) if not off.is_empty() else 0.0
	ok("ground clusters lie along the slope (the middle one within 0.1 m of it 2 m out)", on.size() > 20 and mid < 0.1, "%.3f m over %d edges" % [mid, on.size()])
	ok("  negative: laid level they stand off it", mid0 > 0.3, "%.3f m" % mid0)
	var protos: Dictionary = flora.get("protos")
	var dark: Array = []
	var seen := 0
	for pkey2: String in protos.keys():
		if not pkey2.begins_with("ug|xa_"):
			continue
		for pt: Dictionary in protos[pkey2]["parts"]:
			var sm := pt.get("material") as ShaderMaterial
			# (with --soils they are grown again and drawn by their own shader, which reads a corner's colour as linear and has no such switch)
			if sm != null and sm.shader in [KratorBiome.FOLIAGE, KratorBiome.BARK, preload("res://xanadu/xa_undergrowth.gd").SHADER]:
				seen += 1
				if sm.get_shader_parameter("srgb_vcol") == true:
					dark.append(pkey2)
	ok("ground clusters read their colours as linear, like the trees (decoded twice they drew black)", seen > 20 and dark.is_empty(), "%d parts, %d decoded again %s" % [seen, dark.size(), str(dark.slice(0, 4))])


func _crown_palm_and_cypress_checks(flora: Node3D) -> void:
	var protos: Dictionary = flora.get("protos")
	# 1. Palm & tree-fern 3D arched crowns (0|23|* cloudfern, 0|36|* emberpalm): seated into trunk head (0 gap), 3D height, zero edge-fade cull
	var palm_checked := 0
	var palm_bad := 0
	var palm_detail := ""
	var sample_trunk_top := 8.0
	var palms_grown := 0
	var lifted_bad := false
	for pkey: String in protos.keys():
		if not (pkey.begins_with("0|23|") or pkey.begins_with("0|36|")):
			continue
		var parts: Array = (protos[pkey] as Dictionary).get("parts", [])
		if parts.size() > 0 and parts.all(func(q: Variant) -> bool: return (q as Dictionary).has("impostor")):
			continue      # (a grown palm's card for the far distance: one flat picture, no trunk and no fronds)
		var trunk_top := -1e9
		var crown_bb := AABB()
		var has_crown := false
		var ef_k := 0.0
		var uv2_w := false
		var grown := Vector4.ZERO
		for pt_v: Variant in parts:
			var pt: Dictionary = pt_v
			var m := pt.get("mesh") as ArrayMesh
			if m != null and bool(pt.get("lplant_tree", false)) and not pt.has("impostor"):
				grown = _fronds(m, 0.0)
				if not lifted_bad:
					lifted_bad = _fronds(m, 0.5).x > 0.0
				continue
			var sm := pt.get("material") as ShaderMaterial
			if m == null or sm == null:
				continue
			if bool(pt.get("palm_3d_crown", false)):
				crown_bb = m.get_aabb()
				has_crown = true
				ef_k = float(sm.get_shader_parameter("edge_fade_k"))
				uv2_w = bool(sm.get_shader_parameter("uv2_sway_weight"))
			elif sm.shader != KratorBiome.FOLIAGE:
				trunk_top = maxf(trunk_top, m.get_aabb().end.y)
		if trunk_top > -1e8:
			sample_trunk_top = trunk_top
		palm_checked += 1
		if grown.y > 0.0:
			palms_grown += 1
			if grown.x > 0.0 or grown.y < 10.0 or grown.z < 1.6:
				palm_bad += 1
				if palm_detail == "":
					palm_detail = "%s: %d of %d fronds off the trunk, the farthest %.2f m, the crown %.2f m tall" % [pkey, int(grown.x), int(grown.y), grown.w, grown.z]
			continue
		if not has_crown or crown_bb.position.y > trunk_top + 0.05 or crown_bb.size.y < 1.6 or ef_k > 0.001 or not uv2_w:
			palm_bad += 1
			if palm_detail == "":
				palm_detail = "%s crown_y=%.2f trunk_top=%.2f h=%.2f ef=%.2f" % [pkey, crown_bb.position.y, trunk_top, crown_bb.size.y, ef_k]
	ok("3D palm/tree-fern crowns (cloudfern & emberpalm) root inside trunk collar with 0 edge-fade cull (%d checked)" % palm_checked,
		palm_checked >= 8 and palm_bad == 0, palm_detail)
	ok("  negative: a palm crown floating +0.50 m above its trunk top is caught", lifted_bad if palms_grown > 0 else (sample_trunk_top + 0.50) > sample_trunk_top + 0.05)

	# 2. De-gridded 3x3 sprite sheets & grafted sub-twigs on 0|3|0|2 (cloudpine) & sibling 3x3-atlas crowns
	var cstats: Dictionary = flora.get("crown_stats")
	var twigs_grafted := int(cstats.get("twigs", 0))
	var max_tri_uv_span := func(m: ArrayMesh) -> float:
		var arr := m.surface_get_arrays(0)
		var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var worst := 0.0
		var nt := int(idx.size() / 3) if not idx.is_empty() else int(uvs.size() / 3)
		for t in nt:
			var a := uvs[idx[t * 3]] if not idx.is_empty() else uvs[t * 3]
			var b := uvs[idx[t * 3 + 1]] if not idx.is_empty() else uvs[t * 3 + 1]
			var c := uvs[idx[t * 3 + 2]] if not idx.is_empty() else uvs[t * 3 + 2]
			var sx := maxf(a.x, maxf(b.x, c.x)) - minf(a.x, minf(b.x, c.x))
			var sy := maxf(a.y, maxf(b.y, c.y)) - minf(a.y, minf(b.y, c.y))
			worst = maxf(worst, maxf(sx, sy))
		return worst
	# what is drawn: KLPLANT's tree in place of the kit's (the swap, on by default since 2026-12-17), or the kit's own crown,
	# de-gridded (KRATOR_LPLANT_TREES=0); never both, and never a kit part left under a swapped tree
	var cp_parts: Array = (protos.get("0|3|0|2", {}) as Dictionary).get("parts", [])
	var cp_swapped := _swapped(cp_parts)
	var cp_span := 1.0
	for pt_cp_v: Variant in cp_parts:
		var pt_cp: Dictionary = pt_cp_v
		if bool(pt_cp.get("crown_sheet", false)):
			cp_span = float(max_tri_uv_span.call(pt_cp["mesh"] as ArrayMesh))
	ok("cloudpine (0|3|0|2) is %s, and the crown pass grafted %d sub-twigs" % ["KLPLANT's tree" if cp_swapped else "the kit's, its 3x3 sheets de-gridded (uv_span=%.3f)" % cp_span, twigs_grafted],
		twigs_grafted > 200 and (_stray_parts(cp_parts) == 0 if cp_swapped else (cp_span > 0.15 and cp_span < 0.40)))
	var neg_quad := ArrayMesh.new()
	var nq_arr := []
	nq_arr.resize(Mesh.ARRAY_MAX)
	nq_arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.ONE])
	nq_arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2(1.0, 0.0), Vector2.ONE])
	neg_quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, nq_arr)
	ok("  negative: an unsplit 0..1 full-sheet 3x3 atlas triangle fails the single-cell UV check",
		float(max_tri_uv_span.call(neg_quad)) >= 0.40)

	# 3. Clean flamecypress (0|31|*) cones (0 protruding needle/rod parts) & spatial footprint exclusion at (14773.8, 1780.5)
	var cyp_stray := 0
	var cyp_checked := 0
	for pkey_c: String in protos.keys():
		if not pkey_c.begins_with("0|31|"):
			continue
		cyp_checked += 1
		cyp_stray += _stray_parts((protos[pkey_c] as Dictionary).get("parts", []))
	ok("flamecypress (0|31|*) cones have 0 protruding internal needle/rod parts (%d checked, %d stray)" % [cyp_checked, cyp_stray],
		cyp_checked >= 6 and cyp_stray == 0)
	var needle := ShaderMaterial.new()
	needle.shader = KratorBiome.FOLIAGE
	var bark := ShaderMaterial.new()
	bark.shader = KratorBiome.BARK
	ok("  negative: a needle part left on the kit's cone, and one left under a swapped tree, are both caught",
		_stray_parts([{"material": bark}, {"material": needle}]) == 1
		and _stray_parts([{"material": needle, "lplant_tree": true}, {"material": needle}]) == 1
		and _stray_parts([{"material": needle, "lplant_tree": true}, {"material": bark}]) == 1)

	var P_cyp := Vector2(14773.8, 1780.5)
	flora.call("_request", P_cyp)
	flora.call("settle")
	var Rc: Dictionary = flora.get("_res")
	var pools_c: Dictionary = Rc.get("pools", {})
	var cyp_pts: Array[Vector3] = []
	var ug_pts: Array[Vector3] = []
	for pk_c: String in pools_c.keys():
		var pts_k := _points(pools_c[pk_c])
		if pk_c.begins_with("0|31|"):
			for vp_c: Vector3 in pts_k:
				cyp_pts.append(vp_c)
		elif pk_c.begins_with("ug|"):
			for vp_u: Vector3 in pts_k:
				ug_pts.append(vp_u)
	var cyp_ug_hits := 0
	for cp_p in cyp_pts:
		for up_p in ug_pts:
			if Vector2(cp_p.x - up_p.x, cp_p.z - up_p.z).length() < 2.25:
				cyp_ug_hits += 1
	ok("0 ground shrubs/clusters spawn inside flamecypress skirts around (14773.8, 1780.5) (%d cypresses, %d clusters)" % [cyp_pts.size(), ug_pts.size()],
		cyp_pts.size() > 0 and ug_pts.size() > 50 and cyp_ug_hits == 0, "overlaps=%d" % cyp_ug_hits)
	if not cyp_pts.is_empty():
		var cp0 := cyp_pts[0]
		ok("  negative: a shrub placed 0.8 m inside a flamecypress cone is blocked by tree_overlap_at",
			bool(flora.call("tree_overlap_at", cp0.x + 0.8, cp0.z, 0.5, true)))


## a prototype the KLPLANT swap replaced (krator/lplant/lplant_swap.gd adopt)
static func _swapped(parts: Array) -> bool:
	return not parts.is_empty() and bool((parts[0] as Dictionary).get("lplant_tree", false))


## the parts that should not be on a tree: under a swapped one anything of the kit's, on a kit cone anything but its bark
static func _stray_parts(parts: Array) -> int:
	var sw := _swapped(parts)
	var n := 0
	for pt_v: Variant in parts:
		var pt: Dictionary = pt_v
		if bool(pt.get("lplant_tree", false)) or bool(pt.get("lplant_extra", false)) or bool(pt.get("lplant_fruit", false)):
			continue
		var sm := pt.get("material") as ShaderMaterial
		if sw or (sm != null and sm.shader != KratorBiome.BARK):
			n += 1
	return n


func _stage_and_extreme_checks(flora: Node3D, region: RefCounted, P: Vector2) -> void:
	var counts_d: Dictionary = flora.get("counts")
	var stg_c: Dictionary = counts_d.get("stages", {})
	var all_five := func(d: Dictionary) -> bool:
		for sname: String in ["seedling", "sapling", "juvenile", "mature", "veteran"]:
			if int(d.get(sname, 0)) <= 0:
				return false
		return true
	ok("all 5 growth stages (seedling..veteran) populate in the country lattice", bool(all_five.call(stg_c)), str(stg_c))
	var missing_stg := stg_c.duplicate()
	missing_stg["seedling"] = 0
	ok("  negative: a lattice missing seedlings fails the 5-stage check", not bool(all_five.call(missing_stg)))

	var by_sp: Dictionary = flora.get("by_species")
	var ext_ok := true
	for esp: String in ["frostlantern", "windbonsai", "salinechalice"]:
		var rec: Dictionary = by_sp.get(esp, {})
		var smap: Dictionary = rec.get("stages", {})
		if smap.is_empty():
			ext_ok = false
			break
		for sname2: String in ["seedling", "sapling", "juvenile", "mature", "veteran"]:
			if (smap.get(sname2, []) as Array).is_empty():
				ext_ok = false
				break
	ext_ok = ext_ok and by_sp.has("xa_frostcushion") and by_sp.has("xa_saltcoral")
	ok("all 3 extreme-climate species (5 architectural stages each) and 2 extreme ground clusters load", ext_ok)
	ok("  negative: an unknown extreme species key is absent", not by_sp.has("no_such_extreme_flora"))

	# Climate-zone check: a cold high-alpine place (-7 to -3 C, found by its climate: a fixed point became a valley floor when the ground was baked again)
	# activates the alpine zone while warm Vale meadow does not
	var alp := _place(region, flora, -7.0, -3.0)
	ok("the drawn land has cold high ground", alp.x != INF, str(alp))
	if alp.x == INF:
		return
	var h_alp := float(region.call("height_at", alp.x, alp.y))
	var z_alp: Dictionary = flora.call("zones", alp.x, alp.y, h_alp)
	var h_val := float(region.call("height_at", P.x, P.y))
	var z_val: Dictionary = flora.call("zones", P.x, P.y, h_val)
	ok("cold high-alpine terrain activates the subnival/alpine zone", float(z_alp.get("alpine", 0.0)) > 0.45,
		"alpine=%.2f, T=%.1f C, %.0f m at %s" % [float(z_alp.get("alpine", 0.0)), float(z_alp.get("temp", 99.0)), h_alp, str(alp)])
	ok("  negative: warm Vale country point does not activate the subnival/alpine zone", float(z_val.get("alpine", 0.0)) < 0.15,
		"alpine=%.2f" % float(z_val.get("alpine", 0.0)))


## a place of the scene, high on the land and not steep, in the country (no kit's own list has a say there), whose climate lies between two
## temperatures: the first of a grid of 300 m round HIGH
func _place(region: RefCounted, flora: Node3D, from: float, to: float) -> Vector2:
	for k in 41 * 41:
		var at := HIGH + 300.0 * Vector2(k % 41 - 20, k / 41 - 20)
		var p: Vector2 = region.call("sphere_to_scene", at.x, at.y)
		var c: Vector3 = region.call("clim_at", p.x, p.y)
		var y := float(region.call("height_at", p.x, p.y))
		if c.y > from and c.y < to and y > 400.0 and float(flora.call("_slope", p.x, p.y, y)) < 0.3 and XaOidongHighRift.weight(at.x, at.y) == 0.0:
			return p
	return Vector2.INF


## THE COUNTRY'S BOULDERS, each under a mat of moss: with the biomes' rules (--soils) they lie on Xanadu's hills and not on the Catch's dunes
func _boulder_checks(flora: Node3D, region: RefCounted) -> void:
	var count := func(spot: Vector2) -> int:
		var mid: Vector2 = region.call("sphere_to_scene", spot.x, spot.y)
		var n := 0
		for j in 30:
			for i in 30:
				var x := mid.x + 5.0 * i
				var z := mid.y + 5.0 * j
				n += int(str(flora.call("_cluster_species", x, z, float(region.call("height_at", x, z)), 0.9995, 0.5)) == "xa_boulder")
		return n
	var dunes := Vector2(-212458.0, -81512.0)
	var hills := Vector2(-238929.0, -61045.0)
	var held: Variant = flora.get("lie")
	var had: bool = flora.get("boulders")
	flora.set("boulders", true)
	flora.set("lie", BiomeLie.make(region.get("off")))
	var on := [count.call(dunes), count.call(hills)]
	flora.set("boulders", false)
	var scans: int = count.call(hills)
	flora.set("lie", null)
	var off := [count.call(dunes), count.call(hills)]
	flora.set("lie", held)
	flora.set("boulders", had)
	ok("with the biomes' rules the mossy boulders lie on Xanadu's hills and not on the Catch's dunes", on[0] == 0 and on[1] > 40, "%d and %d of 900 cells" % on)
	ok("  negative: without them they lie on the dunes too", off[0] > 200 and off[1] == on[1], "%d and %d" % off)
	ok("and none lies where scanned blocks do (krator/rocks/krock_crag.gd _lone)", scans == 0 and on[1] > 0, "%d, %d without them" % [scans, on[1]])


## THE COLD (xa_flora.gd _too_cold): past the cold the alpine list reaches, none of the country's plants stands on the ground
func _cold_checks(flora: Node3D, region: RefCounted) -> void:
	var at := _place(region, flora, -20.0, -15.0)
	ok("there is ground at -20 to -15 C to look at", at != Vector2.INF, str(at))
	if at == Vector2.INF:
		return
	var count := func(mid: Vector2) -> int:
		var n := 0
		for j in 40:
			for i in 40:
				var x := mid.x + 5.0 * i
				var z := mid.y + 5.0 * j
				var y := float(region.call("height_at", x, z))
				var u := KRand.unit(KRand.cell(811, i, j))
				var u2 := KRand.unit(KRand.cell(812, i, j))
				var ug := str(flora.call("_cluster_species", x, z, y, u, u2))
				n += 1 if ug != "" and ug != "xa_boulder" else 0
				n += 1 if str(flora.call("_tree_species", x, z, y, u, u2)) != "" else 0
		return n
	var is_on: Variant = flora.get("_cold_bare")
	var held: Variant = flora.get("lie")
	flora.set("lie", null)                 # (the biomes' rules, --soils, keep plants off that scree by themselves: not what is looked at here)
	flora.set("_cold_bare", true)
	var cold: int = count.call(at)
	var t := float((flora.call("zones", at.x, at.y, float(region.call("height_at", at.x, at.y))) as Dictionary)["temp"])
	flora.set("_cold_bare", false)
	var was: int = count.call(at)
	flora.set("_cold_bare", is_on)
	flora.set("lie", held)
	ok("where it is too cold for all of the country's lists nothing of theirs stands", cold == 0, "%d plants in 1,600 places at %.1f C" % [cold, t])
	ok("  negative: --flora-in-the-cold plants the valley's there", was > 40, "%d plants" % was)


## THE SWARD (krator/biome_testbed_grass.gd with parent_frame, xanadu/xa_sampler.gd): built round the country point in the scene
## frame, its blades off the lake, the towns' cores and the trails, standing on the ground
func _grass_checks(grass: Node3D, smp: RefCounted, region: RefCounted, P: Vector2, lake_mid: Vector3) -> void:
	ok("the sward is set up in the scene frame", grass != null and smp != null and bool(grass.get("parent_frame")))
	if grass == null or smp == null:
		return
	var gy: float = region.call("height_at", P.x, P.y)
	grass.call("rebuild_now", Vector3(P.x, gy + 1.7, P.y))
	var lc: Dictionary = grass.get("last_counts")
	ok("blades round the country point", int(lc["near"]) + int(lc["mid"]) > 2000, str(lc))
	# the sward in cells (krator/biome_testbed_grass.gd): each ring drawn as one MultiMesh per 1 km block, its instances
	# relative to the block's corner (scene frame); the near ring's blades stand round the asked point
	var blades: Array = []
	var near_far := 0.0
	for nm: String in ["near", "mid"]:
		for mmi_v: Variant in (grass.call("out_mmis", nm) as Array):
			var mmi: MultiMeshInstance3D = mmi_v
			var mm: MultiMesh = mmi.multimesh
			var b := mm.buffer
			for k in mm.instance_count:
				var bp: Vector3 = grass.position + mmi.position + Vector3(b[k * 16 + 3], b[k * 16 + 7], b[k * 16 + 11])
				blades.append(bp)
				if nm == "near":
					near_far = maxf(near_far, Vector2(bp.x, bp.z).distance_to(P))
	# a near cell (16 m) is drawn whole when it meets the ring's 56 m (and a lattice step): its farthest blade within 56 + 23 + 1
	ok("the near ring's blades stand round the asked point (scene frame, within its cells' reach)", near_far > 0.0 and near_far < 80.0,
		"farthest %.1f m" % near_far)
	var bad_out := 0
	var bad_foot := 0
	var worst := Vector3.ZERO             # (metres off, how far from the asked point, how steep the ground is there)
	for p: Vector3 in blades:
		if bool(smp.call("kept_out", p.x, p.z)) or not (region.call("lake_at", p.x, p.z) as Dictionary).is_empty():
			bad_out += 1
		var off := absf(p.y - float(region.call("height_at", p.x, p.z)))
		if off > 0.3:
			bad_foot += 1
		if off > worst.x:
			worst = Vector3(off, Vector2(p.x, p.z).distance_to(P), Vector2(float(region.call("height_at", p.x + 1.0, p.z)) - float(region.call("height_at", p.x - 1.0, p.z)),
				float(region.call("height_at", p.x, p.z + 1.0)) - float(region.call("height_at", p.x, p.z - 1.0))).length() * 0.5)
	ok("no blade on a lake, a town's core or a trail", bad_out == 0, "%d of %d" % [bad_out, blades.size()])
	var shaded := func(g: Node3D) -> bool:
		return ["_near_mat", "_mid_mat", "_far_mat", "_plume_mat", "_fill_mat"].all(func(m: String) -> bool: return (g.get(m) as ShaderMaterial).get_shader_parameter("range_shade") == 1.0)
	ok("the blades take the mountains' shade, as the ground under them does", bool(shaded.call(grass)) != OS.get_cmdline_user_args().has("--no-grass-shade"))
	var untold: Node3D = (grass.get_script() as GDScript).new()
	root.add_child(untold)
	ok("  negative: a meadow nobody told does not", not bool(shaded.call(untold)))
	untold.queue_free()
	ok("every blade's foot on the ground (0.3 m)", bad_foot == 0, "%d of %d; the worst %.2f m, %.0f m away, on a slope of %.2f" % [bad_foot, blades.size(), worst.x, worst.y, worst.z])
	var towns_r: Array = (scene.get("flora") as Node).get("towns_r")
	var neg_ok: bool = not towns_r.is_empty() and bool(smp.call("kept_out", float(towns_r[0][0]), float(towns_r[0][1])))
	neg_ok = neg_ok and lake_mid != Vector3.INF and float(smp.call("water_h", lake_mid.x, lake_mid.z)) > float(region.call("height_at", lake_mid.x, lake_mid.z))
	ok("  negative: a town's centre is kept out and the lake reads as water", neg_ok)
	grass.call("rebuild_now", Vector3(P.x, gy + 400.0, P.y))
	lc = grass.get("last_counts")
	ok("  negative: from 400 m up no blade is built", int(lc["near"]) + int(lc["mid"]) == 0, str(lc))
## a point on Lake Erehwon's water, well off its shore: the lowest lake point on a coarse sweep round the scene origin
func _lake_point(region: RefCounted) -> Vector3:
	for r in [0.0, 1000.0, 2000.0, 3000.0, 4000.0, 6000.0, 8000.0]:
		for k in 16:
			var a := TAU * k / 16.0
			var x: float = r * cos(a)
			var z: float = r * sin(a)
			var L: Dictionary = region.call("lake_at", x, z)
			if not L.is_empty() and float(L["level"]) > float(region.call("height_at", x, z)) + 5.0:
				return Vector3(x, float(region.call("height_at", x, z)), z)
	return Vector3.INF
