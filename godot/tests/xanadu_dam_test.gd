extends SceneTree
## Theodiga's broken dam in the Ālph's gorge (xanadu/xa_dam.gd, krator/xa_region_ground.gd set_dam), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_dam_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - placed on the drawn Ālph at edit 52's axis, turned down the river (negative: a point 2 km off finds no river);
##   - the page's canyon floor is the ground: the block's floor within 0.5 m of the foot (negative: the drawn ground uncut, the V);
##   - nothing floats: behind the faces (|u| 250 to 385, the plateau's sheets) the ground at or over the rim (negative: the
##     ruin set 120 m higher has its sheets over air);
##   - the ground raised only under the page's plateau sheets, never on its floor (negative: a floor filled would be);
##   - the canyon opens into the gorge: past the block's ends no sheer step along the gorge or across it where the ground is
##     changed (negatives: the cut ended square 60 m out has walls facing down the gorge; inside the block the walls behind
##     the faces are sheer, and the check sees them);
##   - the page's lake stands over the reservoir's laguna, which is Lake Erehwon's level up the arm, and no reservoir below the
##     dam (negative: the floor below the dam lies under the reservoir's level, so a box reaching it would drown it);
##   - the region's Ālph stops in the block, runs again below it;
##   - the page's faces and plateau sheets drawn in the ground's material with its rock colour where they stand (negative: the
##     page's own brown is off it)

const XaDam := preload("res://xanadu/xa_dam.gd")
const XaRegion := preload("res://krator/xa_region_ground.gd")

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
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame != 12:
		return false
	var region: RefCounted = scene.get("region")
	var D: Dictionary = region.get("dam")
	var W: Node3D = null
	var anchor: Node3D = scene.get("anchor")
	if anchor != null:
		W = anchor.get_node_or_null("TheodigaDam")
	ok("the ruin is placed and the ground's cut set", W != null and not D.is_empty())
	if D.is_empty() or W == null:
		print("%d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var s: Dictionary = W.get_meta("dam_site")
	var c: Vector2 = D["c"]
	var b: float = D["b"]
	var d: Vector2 = D["d"]
	var n: Vector2 = D["n"]
	ok("on the drawn Ālph at edit 52's axis, turned down it", float(s["river_off"]) < 50.0 and absf(W.rotation.y - float(D["yaw"])) < 1e-4,
		"%.1f m off the river; way %.2f, %.2f; foot %.2f" % [float(s["river_off"]), d.x, d.y, b])
	# the negative: the site's river search from a point 2 km across the gorge (the same code, its axis moved)
	var probe_c: Vector2 = c + n * 2000.0
	var best := INF
	for r_v: Variant in ((region.get("idx") as Dictionary).get("rivers", []) as Array):
		if str((r_v as Dictionary).get("id", "")) != "xd.river.0":
			continue
		for p_v: Variant in ((r_v as Dictionary)["pts"] as Array):
			var q: Vector2 = region.call("sphere_to_scene", float((p_v as Array)[0]), float((p_v as Array)[1]))
			best = minf(best, q.distance_to(probe_c))
	ok("  negative: 2 km across the gorge no river is near (the site would be refused)", best > 300.0, "%.0f m" % best)

	# the floor: |u| under 200 through the block, at 25 m
	var worst := 0.0
	var raw_med: Array = []
	var nf := 0
	for wi in range(int(XaRegion.DAM_W0) + 10, int(XaRegion.DAM_W1) - 9, 25):
		for ui in range(-190, 191, 19):
			var p := c + n * float(ui) + d * float(wi)
			var g := float(region.call("height_at", p.x, p.y))
			if absf(g - b) > 0.5 and OS.get_cmdline_user_args().has("--where"):
				print("    floor off: u %d w %d  %.2f m" % [ui, wi, g - b])
			worst = maxf(worst, absf(g - b))
			nf += 1
	var keep := D.duplicate()
	region.set("dam", {})
	for wi2 in range(int(XaRegion.DAM_W0) + 10, int(XaRegion.DAM_W1) - 9, 25):
		for ui2 in range(-190, 191, 19):
			var p2 := c + n * float(ui2) + d * float(wi2)
			raw_med.append(float(region.call("height_at", p2.x, p2.y)) - b)
	region.set("dam", keep)
	raw_med.sort()
	var rm := float(raw_med[raw_med.size() / 2])
	ok("the page's canyon floor is the ground (|u| < 190, the block's length): within 0.5 m of the foot", worst < 0.5,
		"%d samples, worst %.2f m" % [nf, worst])
	ok("  negative: the drawn ground uncut stands over it (the V)", rm > 20.0, "median %.1f m over the foot" % rm)

	# nothing floats: behind the faces the ground holds the plateau's sheets (the rim, the foot + 220)
	var rim := b + 440.0 * XaRegion.DAM_S
	var under := 0
	var under_neg := 0
	var nb := 0
	var low := INF
	for wi3 in range(int(XaRegion.DAM_W0) + 10, int(XaRegion.DAM_W1) - 9, 25):
		for sg: float in [-1.0, 1.0]:
			for ui3 in range(250, 386, 15):
				var p3 := c + n * (sg * ui3) + d * float(wi3)
				var g3 := float(region.call("height_at", p3.x, p3.y))
				nb += 1
				low = minf(low, g3 - rim)
				if g3 < rim - 5.0:
					under += 1
					if OS.get_cmdline_user_args().has("--where"):
						print("    under: u %+d w %d  %.1f m" % [int(sg * ui3), wi3, g3 - rim])
				if g3 < rim + 120.0 - 5.0:
					under_neg += 1
	ok("nothing floats: behind the faces (|u| 250 to 385) the ground at or over the rim (5 m)", under == 0,
		"%d of %d under; lowest %.1f m from the rim" % [under, nb, low])
	ok("  negative: the ruin 120 m higher has its sheets over air", under_neg > nb / 4, "%d of %d" % [under_neg, nb])

	# the cut only cuts
	var over := 0
	var nc := 0
	var floor_raise := 0.0
	var bx: Rect2 = D["box"]
	for j in range(0, 41):
		for i in range(0, 41):
			var x := bx.position.x + bx.size.x * i / 40.0
			var z := bx.position.y + bx.size.y * j / 40.0
			var cut := float(region.call("height_at", x, z))
			region.set("dam", {})
			var raw := float(region.call("height_at", x, z))
			region.set("dam", keep)
			nc += 1
			var qu: Vector2 = region.call("dam_uw", x, z)
			if absf(qu.x) < XaRegion.DAM_UI:
				floor_raise = maxf(floor_raise, cut - raw)
				if cut > raw + 0.01 and cut > b + 0.01:
					over += 1
			elif cut > raw + 0.01 and absf(qu.x) > XaRegion.DAM_UO + XaRegion.DAM_EASE:
				over += 1
	ok("the ground is raised only under the page's plateau, and on the floor never over the foot (where the drawn bed dips under it)",
		over == 0 and floor_raise < 5.0, "%d of %d samples; the floor raised at most %.2f m" % [over, nc, floor_raise])
	# the canyon opens into the gorge: past the block's ends (both, out to DAM_OPEN) no sheer step (over 3 m a metre across 10 m)
	# where the ground is changed: along the gorge from the block's end, across it from DAM_LEAN (nearer, the faces' line goes
	# on as a wall laying back). The 2026-12-08 shots' grey walls faced down the gorge (a 100 m deeper cut within 60 m)
	var steep := 0
	var steep_w := 0
	var ns := 0
	var steep_neg := 0
	for se: float in [-1.0, 1.0]:
		for sk in range(0, int(XaRegion.DAM_OPEN) + 1, 20):
			var wk: float = (XaRegion.DAM_W1 + sk) if se > 0.0 else (XaRegion.DAM_W0 - sk)
			var wn: float = wk + se * 10.0
			for uk in range(-800, 800, 20):
				var pa := c + n * float(uk) + d * wk
				var pb := c + n * float(uk + 10) + d * wk
				var pw := c + n * float(uk) + d * wn
				var ga := float(region.call("height_at", pa.x, pa.y))
				var gb := float(region.call("height_at", pb.x, pb.y))
				var gw := float(region.call("height_at", pw.x, pw.y))
				region.set("dam", {})
				var ra := float(region.call("height_at", pa.x, pa.y))
				var rb := float(region.call("height_at", pb.x, pb.y))
				var rw := float(region.call("height_at", pw.x, pw.y))
				region.set("dam", keep)
				# the negative: the block's cut ended square 60 m past its end (the block's end section, then the drawn V)
				var pe := c + n * float(uk) + d * ((XaRegion.DAM_W1 if se > 0.0 else XaRegion.DAM_W0))
				var ge := float(region.call("height_at", pe.x, pe.y))
				var na := ge if sk <= 60 else ra
				var nw := ge if sk + 10 <= 60 else rw
				if absf(nw - na) > 30.0 and (absf(na - ra) > 0.5 or absf(nw - rw) > 0.5):
					steep_neg += 1
				var changed_w := absf(ga - ra) > 0.5 or absf(gw - rw) > 0.5
				var changed_u := absf(ga - ra) > 0.5 or absf(gb - rb) > 0.5
				if not changed_w and not changed_u:
					continue
				ns += 1
				if changed_w and absf(gw - ga) > 30.0:
					steep_w += 1
					if OS.get_cmdline_user_args().has("--where"):
						print("    steep along: s %+d u %d  %.1f m (raw %.1f)" % [int(se * sk), uk, gw - ga, rw - ra])
				if changed_u and sk >= int(XaRegion.DAM_LEAN) and absf(gb - ga) > 30.0:
					steep += 1
					if OS.get_cmdline_user_args().has("--where"):
						print("    steep across: s %+d u %d  %.1f m (raw %.1f)" % [int(se * sk), uk, gb - ga, rb - ra])
	ok("the canyon opens into the gorge: past the block's ends no sheer step where the ground is changed (along it or across it)",
		steep == 0 and steep_w == 0, "%d along, %d across of %d changed samples over 3 m/m" % [steep_w, steep, ns])
	ok("  negative: the block's cut ended square 60 m past its ends has walls facing down the gorge", steep_neg >= 10, "%d steps" % steep_neg)
	var steep_in := 0
	for uk2 in range(-500, 500, 10):
		var pa2 := c + n * float(uk2) + d * (XaRegion.DAM_W1 - 20.0)
		var pb2 := c + n * float(uk2 + 10) + d * (XaRegion.DAM_W1 - 20.0)
		if absf(float(region.call("height_at", pb2.x, pb2.y)) - float(region.call("height_at", pa2.x, pa2.y))) > 30.0:
			steep_in += 1
	ok("  negative: inside the block the cut's walls behind the faces are sheer (the check sees them)", steep_in >= 2, "%d steps" % steep_in)
	var fill: float = b + 300.0
	var fill_over := 0
	for k in range(30):
		var pk := c + d * (-300.0 + 20.0 * k)
		region.set("dam", {})
		var rk := float(region.call("height_at", pk.x, pk.y))
		region.set("dam", keep)
		fill_over += 1 if maxf(rk, fill) > rk + 0.01 else 0
	ok("  negative: a floor filled to the foot + 300 would stand over the drawn ground", fill_over > 20, "%d of 30" % fill_over)

	# the water: the page's lake over the reservoir's laguna; the reservoir up the arm; none below the dam
	var page_lake := NAN
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(XaDam.PATH))
	if J is Dictionary:
		for w_v: Variant in ((J["water"] as Dictionary)["surfaces"] as Array):
			if str((w_v as Dictionary).get("kind")) == "still" and float((w_v as Dictionary).get("level", 0)) > 100.0:
				page_lake = b + float(w_v["level"]) * XaRegion.DAM_S
	ok("the page's lake stands just over the reservoir (no two planes at one height)", page_lake > XaDam.LAKE + 0.05 and page_lake < XaDam.LAKE + 0.5,
		"%.2f over %.2f" % [page_lake, XaDam.LAKE])
	var up := c + d * -1500.0
	var Lu: Dictionary = region.call("lake_at", up.x, up.y)
	var gu := float(region.call("height_at", up.x, up.y))
	ok("up the arm (1.5 km above the axis) the reservoir at Lake Erehwon's level over the ground", not Lu.is_empty() and absf(float(Lu.get("level", 0)) - XaDam.LAKE) < 0.01 and gu < XaDam.LAKE,
		"level %s, ground %.1f" % [str(Lu.get("level", "-")), gu])
	var dn := c + d * 400.0
	var Ld: Dictionary = region.call("lake_at", dn.x, dn.y)
	var gd := float(region.call("height_at", dn.x, dn.y))
	ok("below the dam no reservoir (400 m down the gorge)", Ld.is_empty() or float(Ld.get("level", 0)) < gd, "ground %.1f" % gd)
	ok("  negative: that floor lies under the reservoir's level (a box reaching it would drown it)", gd < XaDam.LAKE - 50.0, "%.1f" % gd)

	# the region's Ālph stops in the block and runs again below it
	ok("the region's streams stop in the block", bool(region.call("_stream_cut", c.x, c.y)))
	var below := c + d * 600.0
	ok("  and run again 600 m below the axis", not bool(region.call("_stream_cut", below.x, below.y)))

	# the page's rock drawn as the ground: its faces' and sheets' buckets in the ground's material, each vertex's rock colour the
	# ground's where it stands (within 40 of 255 a channel: an 8 m cell's read against the vertex's own); the negative, the
	# page's own brown against the same colours
	var dressed: Array = W.get_meta("dam_ground_dressed", [])
	var off_n := 0
	var off_page := 0
	var nv_all := 0
	var mat_ok := not dressed.is_empty()
	var page_rock := Color("#8a5a42")
	var groot: Node3D = region.get("root")
	for nm_v: Variant in dressed:
		var mi := W.find_child(str(nm_v), true, false) as MeshInstance3D
		if mi == null or mi.material_override != region.get("mat_ground"):
			mat_ok = false
			continue
		var A: Array = mi.mesh.surface_get_arrays(0)
		var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
		var LC: PackedByteArray = A[Mesh.ARRAY_CUSTOM0]
		var xf: Transform3D = groot.global_transform.affine_inverse() * mi.global_transform
		for k in range(0, V.size(), maxi(1, V.size() / 400)):
			var p := xf * V[k]
			var cl: Vector3 = region.call("clim_at", p.x, p.z)
			var rc: Color = region.call("rock_colour_at", p.x, p.z, cl)
			nv_all += 1
			var dv := maxf(maxf(absf(LC[k * 4] / 255.0 - rc.r), absf(LC[k * 4 + 1] / 255.0 - rc.g)), absf(LC[k * 4 + 2] / 255.0 - rc.b))
			if dv > 40.0 / 255.0:
				off_n += 1
			if maxf(maxf(absf(page_rock.r - rc.r), absf(page_rock.g - rc.g)), absf(page_rock.b - rc.b)) > 40.0 / 255.0:
				off_page += 1
	ok("the page's faces and plateau sheets drawn as the ground: its material, the ground's rock colour where they stand", mat_ok and off_n * 20 <= nv_all,
		"%s; %d of %d vertices off" % [str(dressed), off_n, nv_all])
	ok("  negative: the page's own brown is off the ground's colour there", off_page * 2 > nv_all, "%d of %d" % [off_page, nv_all])
	print("%d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
