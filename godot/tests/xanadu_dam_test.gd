extends SceneTree
## Theodiga's broken dam in the Ālph's gorge (xanadu/xa_dam.gd, krator/xa_region_ground.gd set_dam), headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_dam_test.gd '--' --drawn --no-flora --no-grass --no-life
## Each check has a negative. The look is judged on GPU shots on the RTX lane, not here.
##   - placed on the drawn Ālph at edit 52's axis, turned down the river (negative: a point 2 km off finds no river);
##   - the page's canyon floor is the ground: the block's floor within 0.5 m of the foot (negative: the drawn ground uncut, the V);
##   - nothing floats: where the dam meets the walls (|u| 250 to 385) the ground at or over the rim (negative: the ruin set
##     120 m higher has its sheets over air); away from the dam the walls lay back, under 6 m/m (negative: at the dam, sheer);
##   - the ground raised only under the page's plateau sheets, never on its floor (negative: a floor filled would be);
##   - the canyon opens into the gorge: past the block's ends no sheer step along the gorge or across it where the ground is
##     changed (negatives: the cut ended square 60 m out has walls facing down the gorge; inside the block the walls behind
##     the faces are sheer, and the check sees them);
##   - one water: the page's lake removed, the reservoir (Lake Theodiga, 10 m under Lake Erehwon) reaching the dam's face and clipped
##     there, none below the dam (negatives: past the clip its box reaches ground under the level; the floor below the dam lies
##     under the level, so a box reaching it would drown it); the page's pool at the foot in the lakes' material (negative: the
##     page's own colour is off it);
##   - the region's Ālph stops in the block, runs again below it; its drawn ribbon runs from the cascade's foot, unbroken, on the
##     page's river's course (negative: without the lead it starts 300 m and more below the foot);
##   - the page's faces and sheets removed and the dam spanning the cut, its ends in the walls (negative: at the old 0.5 it stops
##     short of them);
##   - the clergy's levels (xanadu/xa_theodiga.gd) mounted with it at scale 1, under the Dome's deck and over the cut ground

const XaDam := preload("res://xanadu/xa_dam.gd")
const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaTheodiga := preload("res://xanadu/xa_theodiga.gd")
const BEND_MAX := 4.5                 # the walls' foot: the most its slope bends in 4 m (m), below the dam (the 4 m grid draws a crease as
                                      # teeth: 280 m before the fillet; at 4.1 the RTX shot of the gorge floor reads smooth, 2026-12-14)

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


## q (the dam's frame) inside one of Theodiga's landform records' outlines, or within `grow` of one
## the Ālph's runs against the cascade's foot hp: (how far the nearest run's first row stands from it, the worst gap between
## that run's rows down to 600 m past the dam's block)
func _lead_measure(region: RefCounted, S: Dictionary, hp: Vector2) -> Vector2:
	if S.is_empty():
		return Vector2(INF, INF)
	var best := INF
	var best_run: Array = []
	for r_v: Variant in (region.call("stream_runs", S) as Array):
		var r: Array = r_v
		var d0 := Vector2(float(r[0][0]), float(r[0][1])).distance_to(hp)
		if d0 < best:
			best = d0
			best_run = r
	var gap := 0.0
	for i in range(1, best_run.size()):
		var q: Vector2 = region.call("dam_uw", float(best_run[i][0]), float(best_run[i][1]))
		if q.y > XaRegion.DAM_W1 + 600.0:
			break
		gap = maxf(gap, Vector2(float(best_run[i][0]), float(best_run[i][1])).distance_to(Vector2(float(best_run[i - 1][0]), float(best_run[i - 1][1]))))
	return Vector2(best, gap)


func _in_landforms(region: RefCounted, q: Vector2, grow: float) -> bool:
	var T: Dictionary = region.get("terrace")
	if T.is_empty():
		return false
	for R: Dictionary in (T["benches"] as Array) + (T["lays"] as Array):
		if float(region.call("_poly_sd", R["poly"], q)) <= grow:
			return true
	return false


## q (the dam's frame) 5 m or more inside Theodiga's shelf
func _in_landforms_shelf(region: RefCounted, q: Vector2) -> bool:
	for B: Dictionary in ((region.get("terrace") as Dictionary).get("benches", []) as Array):
		if str(B["id"]) == "lf_theodiga_shelf" and float(region.call("_poly_sd", B["poly"], q)) <= -5.0:
			return true
	return false


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if _tm != null:
		return _town_poll()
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
	# (where the dam meets the walls, DAM_D0..DAM_D1: away from it the walls lay back, the check below)
	for wi3 in range(int(XaRegion.DAM_D0), int(XaRegion.DAM_D1) + 1, 17):
		for sg: float in [-1.0, 1.0]:
			for ui3 in range(250, 386, 15):
				# (Theodiga's shelf and its slope are cut there on purpose, on the east, and eased out past their outlines: edit
				# 5.1e54's records; their own checks are tests/xanadu_theodiga_shelf_test.gd)
				if sg > 0.0 and _in_landforms(region, Vector2(ui3, float(wi3)), XaRegion.TH_LF_EASE):
					continue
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
	ok("nothing floats: where the dam meets the walls (|u| 250 to 385) the ground at or over the rim (5 m)", under == 0,
		"%d of %d under; lowest %.1f m from the rim" % [under, nb, low])
	ok("  negative: the ruin 120 m higher has its sheets over air", under_neg > nb / 4, "%d of %d" % [under_neg, nb])

	# THE WALLS LAY BACK AWAY FROM THE DAM: 250 m up and down the canyon from the dam's reach the walls' steepest 8 m step across
	# the floor's edge is under 6 m/m (no 309 m step in one cell); negative: at the dam's reach the walls still stand sheer
	var steep_away := 0.0
	var steep_at := 0.0
	for wl: float in [XaRegion.DAM_D0 - 250.0, XaRegion.DAM_D1 + 250.0, 0.5 * (XaRegion.DAM_D0 + XaRegion.DAM_D1)]:
		for sgl: float in [-1.0, 1.0]:
			var stl := 0.0
			for ul in range(int(XaRegion.DAM_UI) - 16, int(XaRegion.DAM_UI) + 200, 4):
				var pa := c + n * (sgl * ul) + d * wl
				var pb2 := c + n * (sgl * (ul + 8)) + d * wl
				var st8 := absf(float(region.call("height_at", pb2.x, pb2.y)) - float(region.call("height_at", pa.x, pa.y))) / 8.0
				if st8 > 5.0 and OS.get_cmdline_user_args().has("--where"):
					region.set("dam", {})
					var r8 := absf(float(region.call("height_at", pb2.x, pb2.y)) - float(region.call("height_at", pa.x, pa.y))) / 8.0
					region.set("dam", keep)
					print("    steep wall: w %+d u %d  %.1f m/m (raw %.1f)" % [int(wl), int(sgl * ul), st8, r8])
				stl = maxf(stl, st8)
			if wl == 0.5 * (XaRegion.DAM_D0 + XaRegion.DAM_D1):
				steep_at = maxf(steep_at, stl)
			else:
				steep_away = maxf(steep_away, stl)
	ok("the walls lay back away from the dam (250 m up and down the canyon: steepest under 6 m/m)", steep_away < 6.0, "%.1f m/m" % steep_away)
	ok("  negative: where the dam meets them they stand sheer", steep_at > 15.0, "%.1f m/m" % steep_at)

	# THE WALLS' FOOT ON THE GRID (krator/xa_region_ground.gd, the 2026-12-14 gorge-floor shot's sawtooth): the ground is drawn on a
	# 4 m grid oblique to the dam's frame, so a crease or a step along the floor's edge is drawn as teeth. On the gorge's floor below
	# the dam, from 80 m past its toe (the fill's run full there) to the block's end (past it the cut eases into the drawn V: the
	# check below), both walls (above the dam the reservoir stands at them), the slope across the foot (the floor's edge to 48 m up
	# the wall; its brink, where the cut meets the drawn plateau, is a cliff's own edge) bends at most BEND_MAX in 4 m
	# (|h(u+4) - 2h(u) + h(u-4)|);
	# negative: where the dam meets the walls (the fill's rise sheer behind its ends) the same measure finds the step
	var bend_away := 0.0
	var bend_at := 0.0
	var bend_where := ""
	var w_list: Array = [0.5 * (XaRegion.DAM_D0 + XaRegion.DAM_D1)]
	for k in range(80, int(XaRegion.DAM_W1 - XaRegion.DAM_D1) + 1, 15):
		w_list.append(XaRegion.DAM_D1 + float(k))
	for wb: float in w_list:
		for sgb: float in [-1.0, 1.0]:
			for ub in range(int(XaRegion.DAM_UI) - 12, int(XaRegion.DAM_UI) + 48, 2):
				var hh: Array = []
				for o: float in [-4.0, 0.0, 4.0]:
					var pp := c + n * (sgb * (float(ub) + o)) + d * wb
					hh.append(float(region.call("height_at", pp.x, pp.y)))
				var bend := absf(float(hh[2]) - 2.0 * float(hh[1]) + float(hh[0]))
				if wb == w_list[0]:
					bend_at = maxf(bend_at, bend)
				elif bend > bend_away:
					bend_away = bend
					bend_where = "w %+d u %d" % [int(wb), int(sgb * ub)]
	ok("the walls' foot bends gently on the grid (80 m below the dam to the block's end: at most %.1f m in 4 m)" % BEND_MAX, bend_away <= BEND_MAX,
		"%.2f m at %s" % [bend_away, bend_where])
	ok("  negative: where the dam meets the walls the step is found", bend_at > 50.0, "%.1f m" % bend_at)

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
				# (a step the drawn ground already has, which the cut leaves or softens, is not the cut's: the drawn V's own sides
				# run over 3 m/m in places past DAM_OPEN's 600 m)
				if changed_w and absf(gw - ga) > 30.0 and absf(gw - ga) > absf(rw - ra) + 1.0:
					steep_w += 1
					if OS.get_cmdline_user_args().has("--where"):
						print("    steep along: s %+d u %d  %.1f m (raw %.1f)" % [int(se * sk), uk, gw - ga, rw - ra])
				if changed_u and sk >= int(XaRegion.DAM_LEAN) and absf(gb - ga) > 30.0 and absf(gb - ga) > absf(rb - ra) + 1.0:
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
	ok("the page's lake (%.2f) is the reservoir's: its plane removed, one water at the sill" % page_lake,
		str(W.get_meta("dam_lake_removed", "")) != "" and absf(page_lake - XaDam.LAKE) < 0.5, "removed %s" % str(W.get_meta("dam_lake_removed", "-")))
	# the reservoir runs on to the page's lake's edge, in the canyon, and is clipped there: not on the floor below the dam
	var edge: PackedVector2Array = XaDam.lake_edge()
	var at_face := c + d * (edge[0].y - 10.0)
	# the band: at the arch's crown between its face and the abutments' line, under the level (a straight clip's water)
	var n_band := 0
	var wet_band := 0
	for uq in range(-160, 161, 20):
		var eu := edge[edge.size() - 1].y
		for k in range(1, edge.size()):
			if absf(uq) <= edge[k].x:
				eu = lerpf(edge[k - 1].y, edge[k].y, (absf(uq) - edge[k - 1].x) / (edge[k].x - edge[k - 1].x))
				break
		for wq in range(int(ceil(eu)) + 3, int(XaDam.LAKE_EDGE * XaRegion.DAM_S), 6):
			var pb := c + n * float(uq) + d * float(wq)
			if float(region.call("height_at", pb.x, pb.y)) >= XaDam.LAKE:
				continue
			n_band += 1
			var Lw: Dictionary = region.call("lake_at", pb.x, pb.y)
			if not Lw.is_empty():
				wet_band += 1
				if wet_band <= 3:
					print("    wet: u %d w %d %s" % [uq, wq, str(Lw.get("id"))])
	ok("the reservoir stops at the arch's face (no water between the crown and the abutments' line)", wet_band == 0 and edge.size() >= 5,
		"%d of %d wet; edge %.1f at the crown, %.1f at |u| %.0f" % [wet_band, n_band, edge[0].y, edge[edge.size() - 1].y, edge[edge.size() - 1].x])
	ok("  negative: that zone lies under the level and short of a straight clip (it would be water)", n_band >= 10 and edge[0].y < XaDam.LAKE_EDGE * XaRegion.DAM_S - 50.0,
		"%d points" % n_band)
	var at_side := c + n * 200.0 + d * (XaRegion.DAM_W0 + 30.0)
	var below_d := c + d * 160.0
	var Lf: Dictionary = region.call("lake_at", at_face.x, at_face.y)
	var Ls: Dictionary = region.call("lake_at", at_side.x, at_side.y)
	var Lb: Dictionary = region.call("lake_at", below_d.x, below_d.y)
	ok("the reservoir reaches the dam's face and the canyon's sides, and stops at the dam (none 160 m below the axis)",
		not Lf.is_empty() and not Ls.is_empty() and Lb.is_empty(), "face %s, side %s, below %s" % [not Lf.is_empty(), not Ls.is_empty(), not Lb.is_empty()])
	# past the clip (the page's lake's edge) inside the reservoir's box and under its level: dry; the negative, such points exist
	# (unclipped, the box would draw water there, toward the floor below the dam)
	var Lraw: Dictionary = (region.get("region_lakes") as Array).filter(func(x): return str(x["id"]) == "xd.theodiga.reservoir")[0]
	var bxr: Array = Lraw["box"]
	var n_past := 0
	var wet_past := 0
	for wq in range(int(XaDam.LAKE_EDGE * XaRegion.DAM_S) + 2, 200, 6):
		for uq in range(-260, 261, 20):
			var pq := c + n * float(uq) + d * float(wq)
			if pq.x < float(bxr[0]) or pq.x > float(bxr[2]) or pq.y < float(bxr[1]) or pq.y > float(bxr[3]):
				continue
			if float(region.call("height_at", pq.x, pq.y)) >= XaDam.LAKE:
				continue
			n_past += 1
			if not (region.call("lake_at", pq.x, pq.y) as Dictionary).is_empty():
				wet_past += 1
	ok("  and past the clip inside its box no water", wet_past == 0, "%d of %d" % [wet_past, n_past])
	ok("  negative: past the clip the box reaches ground under the level (unclipped it would be water)", n_past >= 5, "%d points" % n_past)
	# the reservoir is Lake Theodiga (2026-12-08): at its centre its water at its level, 10 m under Lake Erehwon's, over the ground
	var up: Vector2 = (region.get("theo_c") as Vector2) if region.get("theo_c") is Vector2 else XaRegion.THEO_C
	var Lu: Dictionary = region.call("lake_at", up.x, up.y)
	var gu := float(region.call("height_at", up.x, up.y))
	ok("Lake Theodiga's middle: the reservoir at its level (10 m under Lake Erehwon's) over the ground", not Lu.is_empty() and absf(float(Lu.get("level", 0)) - XaDam.LAKE) < 0.01 and gu < XaDam.LAKE
		and absf(XaRegion.ERE_LEVEL - XaDam.LAKE - 10.0) < 0.1, "level %s, ground %.1f" % [str(Lu.get("level", "-")), gu])
	var dn := c + d * 400.0
	var Ld: Dictionary = region.call("lake_at", dn.x, dn.y)
	var gd := float(region.call("height_at", dn.x, dn.y))
	ok("below the dam no reservoir (400 m down the gorge)", Ld.is_empty() or float(Ld.get("level", 0)) < gd, "ground %.1f" % gd)
	ok("  negative: that floor lies under the reservoir's level (a box reaching it would drown it)", gd < XaDam.LAKE - 50.0, "%.1f" % gd)

	# the region's Ālph stops in the block and runs again below it
	ok("the region's streams stop in the block", bool(region.call("_stream_cut", c.x, c.y)))
	var below := c + d * 600.0
	ok("  and run again 600 m below the axis", not bool(region.call("_stream_cut", below.x, below.y)))

	# the page's rock removed, the dam spanning the cut: its faces' and sheets' buckets gone; the dam's wall (bucket_1, its
	# concrete) reaches past the floor's edge on both sides, and none of it past the edge stands over the ground (its ends in the
	# walls); the negative, the dam at the old 0.5 stops short of the walls
	var removed: Array = W.get_meta("dam_rock_removed", [])
	var left_over := 0
	for nm_r: Variant in removed:
		if W.find_child(str(nm_r), true, false) != null:
			left_over += 1
	var groot: Node3D = region.get("root")
	var wall_mi := W.find_child("bucket_1", true, false) as MeshInstance3D
	var umin := INF
	var umax := -INF
	var hang := 0
	var nend := 0
	if wall_mi != null:
		var Vw: PackedVector3Array = wall_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var xw: Transform3D = groot.global_transform.affine_inverse() * wall_mi.global_transform
		for k in range(Vw.size()):
			var pw := xw * Vw[k]
			var qw: Vector2 = region.call("dam_uw", pw.x, pw.z)
			umin = minf(umin, qw.x)
			umax = maxf(umax, qw.x)
			if absf(qw.x) > XaRegion.DAM_UI + 1.0:
				nend += 1
				if pw.y > float(region.call("height_at", pw.x, pw.z)) + 1.0:
					hang += 1
	ok("the page's faces and sheets removed, the dam spanning the cut: its wall past the floor's edge both sides, none of that over the ground",
		removed.size() >= 2 and left_over == 0 and umin < -XaRegion.DAM_UI and umax > XaRegion.DAM_UI and hang == 0,
		"removed %s; the wall u %.0f..%.0f (floor to %.0f); %d of %d end vertices over the ground" % [str(removed), umin, umax, XaRegion.DAM_UI, hang, nend])
	var half_old := maxf(-umin, umax) * 0.5 / XaRegion.DAM_S
	ok("  negative: at the old 0.5 the dam stops short of the walls", half_old < XaRegion.DAM_UI, "half-width %.0f m" % half_old)

	# the page's still water as the region's lakes: each takes the lake colour and roughness and stands under the region's water
	# node (where the wind pass roughens the lakes); the negative, the page's own colour, the shader's default green, is off it
	var matched: Array = W.get_meta("dam_water_matched", [])
	var wn: Node3D = region.get("water_node")
	var lc: Variant = region.get("lake_colour")
	var lcv: Vector3 = Vector3(lc.r, lc.g, lc.b) if lc is Color else (lc as Vector3)
	var bad_w := 0
	for nm_w: Variant in matched:
		var mw := wn.get_node_or_null(NodePath(str(nm_w))) as MeshInstance3D
		var sm := (mw.material_override as ShaderMaterial) if mw != null else null
		if sm == null:
			bad_w += 1
			continue
		var cv: Variant = sm.get_shader_parameter("colour")
		var cc := Vector3(cv.r, cv.g, cv.b) if cv is Color else (cv as Vector3)
		if cc.distance_to(lcv) > 1e-4 or absf(float(sm.get_shader_parameter("roughness")) - 0.05) > 1e-6:
			bad_w += 1
	var jr: Dictionary = W.get_meta("dam_river_joined", {})
	var pool_taken := (jr.get("removed", []) as Array).size() >= 2
	ok("the page's still water drawn as the region's lakes (their colour and roughness, under the region's water node), its pool the Ālph's",
		matched.size() + (1 if pool_taken else 0) >= 1 and bad_w == 0, "%s; %d off; pool taken %s" % [str(matched), bad_w, str(pool_taken)])
	var page_col := Vector3(0.018, 0.058, 0.05)
	ok("  negative: the page's own colour is off the lakes'", page_col.distance_to(lcv) > 0.03, "%.3f" % page_col.distance_to(lcv))

	# each water drawn once: the page's water baked into its buckets (library shader) freed, the page's own water meshes kept;
	# the negative: the buckets' labels the strip reads do name the lake at the sill among them (it would leave it otherwise)
	var wb: Array = W.get_meta("dam_water_buckets_removed", [])
	var bk_left := 0
	var bk_node := W.get_node_or_null("Buckets")
	if bk_node != null:
		for nm_b: Variant in wb:
			if bk_node.get_node_or_null(NodePath(str(nm_b))) != null and not (bk_node.get_node(NodePath(str(nm_b))) as Node).is_queued_for_deletion():
				bk_left += 1
	var wnode := W.get_node_or_null("Water")
	var kept := wnode.find_children("*", "MeshInstance3D", true, false).size() if wnode != null else 0
	ok("each water drawn once: the page's water baked into its buckets freed, its water meshes kept",
		wb.size() >= 1 and bk_left == 0 and kept >= 2, "%s freed, %d left, %d water meshes kept" % [str(wb), bk_left, kept])
	var J9: Variant = JSON.parse_string(FileAccess.get_file_as_string(XaDam.PATH))
	var sill_named := false
	for b9: Variant in ((J9 as Dictionary).get("buckets", []) as Array):
		if wb.has(str(((b9 as Dictionary).get("glb", {}) as Dictionary).get("node", ""))) and str((b9 as Dictionary).get("label", "")).contains("Notch's sill"):
			sill_named = true
	ok("  negative: the lake at the sill is among them (a split on the comma in its name would have kept it)", sill_named)

	# ONE ĀLPH FROM THE CASCADE'S FOOT (xa_dam.join_river): the region's Ālph's drawn run starts at the cascade's foot and runs
	# with no row over 40 m from the last down to 600 m past the block; the page's river and pool are gone, the ribbon's head just
	# under the plunge's foam. The negative: without the lead the Ālph's nearest run below the dam starts over 300 m from the foot
	var head: Array = jr.get("head", [])
	var Dm: Dictionary = region.get("dam")
	var S_alph := {}
	for S_v: Variant in (region.get("region_streams") as Array):
		if str((S_v as Dictionary)["id"]) == XaDam.RIVER_ID:
			S_alph = S_v
	var hp := Vector2(float(head[0]), float(head[2])) if head.size() == 3 else Vector2(INF, INF)
	var lead_m := _lead_measure(region, S_alph, hp)
	var plunge := W.find_child("water_2_plunge", true, false) as MeshInstance3D
	var py := (plunge.global_transform * plunge.get_aabb()).end.y if plunge != null else INF
	var under_f := py - float(head[1]) if head.size() == 3 else INF
	var gone := W.find_child(str((jr.get("removed", ["-"]) as Array)[0]), true, false) == null
	ok("one Ālph from the cascade's foot: its run starts there and runs on unbroken; the page's river and pool removed",
		lead_m.x < 30.0 and lead_m.y < 40.0 and gone and pool_taken and under_f > 0.0 and under_f < 0.2,
		"start %.1f m from the foot, worst row gap %.1f m, %d lead rows, head %.2f m under the foam, removed %s" % [lead_m.x, lead_m.y, int(jr.get("rows", 0)), under_f, str(jr.get("removed", []))])
	var lead_v: Variant = Dm.get("lead")
	Dm.erase("lead")
	var raw_m := _lead_measure(region, S_alph, hp)
	if lead_v != null:
		Dm["lead"] = lead_v
	ok("  negative: without the lead the Ālph below the dam starts %.0f m from the cascade's foot" % raw_m.x, raw_m.x > 300.0)

	# THE DAM'S SHEER WALLS LIT AS ONE FACE (xa_region_ground._wall_normal): on the 4 m grid, the steep vertices of the walls
	# where the dam's ends sit (|u| 205 to 260, w DAM_D0 to DAM_D1) all face square across the canyon; the negative, their own
	# normals (central differences, as the mesher takes them) turn tens of degrees from column to column
	var spread_raw := 0.0
	var spread_fix := 0.0
	var n_wall := 0
	for side: float in [-1.0, 1.0]:
		var face := -n * side
		for wi4 in range(int(XaRegion.DAM_D0), int(XaRegion.DAM_D1), 6):
			for ui4 in range(205, 262, 3):
				var g4: Vector2 = c + n * (side * ui4) + d * wi4
				var gx := floorf(g4.x / 4.0) * 4.0
				var gz := floorf(g4.y / 4.0) * 4.0
				var hx0 := float(region.call("height_at", gx - 4.0, gz))
				var hx1 := float(region.call("height_at", gx + 4.0, gz))
				var hz0 := float(region.call("height_at", gx, gz - 4.0))
				var hz1 := float(region.call("height_at", gx, gz + 4.0))
				var raw := Vector3(hx0 - hx1, 8.0, hz0 - hz1).normalized()
				if raw.y >= 0.35:
					continue
				n_wall += 1
				spread_raw = maxf(spread_raw, absf(rad_to_deg(Vector2(raw.x, raw.z).angle_to(face))))
				var fx: Vector3 = region.call("_wall_normal", gx, gz, raw)
				spread_fix = maxf(spread_fix, absf(rad_to_deg(Vector2(fx.x, fx.z).angle_to(face))))
	ok("the dam's sheer walls lit as one face: every steep vertex beside its ends faces square across the canyon",
		n_wall >= 20 and spread_fix < 1.0, "%d steep vertices, worst %.2f deg off" % [n_wall, spread_fix])
	ok("  negative: their own normals turn %.0f deg off it" % spread_raw, spread_raw > 10.0)
	# ---------------------------------------------------------------- the clergy's levels (xanadu/xa_theodiga.gd, 2026-12-08)
	# mounted with the ruin at the world's scale: the dam's frame at scale 1 (full-size storeys in the 0.7 shell), every unit and
	# piece drawn; their tops under the Dome's deck (foot + 420 x 0.7); their floors over the ground where the canyon is cut
	# (|u| under the floor's edge): the levels stand in the dam, not in the rock or over it (negatives: the levels at the page's
	# scale stand over the crest; dropped to the foot they are under the ground)
	var holder := W.get_meta("dam_levels", null) as Node3D
	var RS: Dictionary = W.get_meta("dam_rooms", {})
	ok("the clergy's levels are mounted with the ruin (its place and turn, scale 1), every unit and piece drawn",
		holder != null and holder.position.distance_to(W.position) < 0.01 and absf(holder.rotation.y - W.rotation.y) < 1e-5
		and holder.scale.is_equal_approx(Vector3.ONE) and int(RS.get("units", 0)) == 70 and int(RS.get("pieces", 0)) > 6000
		and (RS.get("missing", ["?"]) as Array).is_empty(), str(RS).substr(0, 220))
	if holder != null:
		var AJ: Dictionary = XaTheodiga.load_data()
		var Fr: Dictionary = AJ.get("frame", {})
		# the Dome's deck (420 m on the page, theodiga_blueprint.py): the crest's blocks stand on the 400 m crest under it
		var crest := holder.position.y + 420.0 * float(Fr.get("s", 0.7))
		# the crest's blocks, the gallery, the fin heads (the Dome's pavilions stand on its deck)
		var top := -INF
		for b_v: Variant in (AJ.get("buildings", []) as Array):
			if str(b_v["area"]) == "dome":
				continue
			for s_v: Variant in (b_v["storeys"] as Array):
				top = maxf(top, float(s_v["y"]) + float(s_v["h"]))
		ok("the levels in the dam's body (all but the Dome's pavilions) stand under the Dome's deck", holder.position.y + top <= crest + 0.5, "top %.1f, crest %.1f" % [holder.position.y + top, crest])
		ok("  negative: at the page's scale (the plan not scaled) they would stand over it", holder.position.y + top / 0.7 > crest + 0.5,
			"%.1f" % (holder.position.y + top / 0.7))
		var lv_under := 0
		var lv_under_neg := 0
		var n_s := 0
		for b_v: Variant in (AJ.get("buildings", []) as Array):
			for s_v: Variant in ((b_v as Dictionary)["storeys"] as Array):
				for q_v: Variant in (s_v["outline"] as Array).slice(0, 4):
					var lp := Vector3(float(q_v[0]), float(s_v["y"]), float(q_v[1]))
					var gp := groot.global_transform.affine_inverse() * holder.global_transform * lp
					var qu: Vector2 = region.call("dam_uw", gp.x, gp.z)
					if absf(qu.x) > XaRegion.DAM_UI - 5.0:
						continue
					var gh := float(region.call("height_at", gp.x, gp.z))
					n_s += 1
					if gp.y < gh - 0.5:
						lv_under += 1
					if gp.y - 290.0 < gh - 0.5:
						lv_under_neg += 1
		ok("the levels' floors stand over the cut ground (inside the floor's edge)", n_s > 200 and lv_under == 0, "%d of %d under" % [lv_under, n_s])
		ok("  negative: dropped 290 m (past the foot) they are under it", lv_under_neg > n_s / 4, "%d of %d" % [lv_under_neg, n_s])
	# ---------------------------------------------------------------- Theodiga's shelf (xa_region_ground.gd set_theodiga_terrace)
	# edit 5.1e54's records (settlements/theodiga/world/landforms.json) replace the A+ crest terrace's box: the shelf on the canyon's
	# rim strip downstream of the dam's east end, at +28 over the crest (the owner, 2026-12-14, option b: 'shrink the shelf'; it was
	# a 0.24 km2 bench at the crest's level). Here only that it is set from the dam's crest and its floor holds it; its level, slope,
	# ease and the quay are checked in tests/xanadu_theodiga_shelf_test.gd
	var TR: Dictionary = region.get("terrace")
	var crest_y := float(D["b"]) + XaDam.PAGE_CREST * XaRegion.DAM_S
	ok("the shelf's records are set at the crest's level (the foot + the page's crest x DAM_S)", not TR.is_empty() and absf(float(TR.get("y", 0.0)) - crest_y) < 0.01,
		"y %.2f, crest %.2f" % [float(TR.get("y", 0.0)), crest_y])
	var tf_off := 0.0
	var tf_n := 0
	var tf_raw_over := 0
	var shelf_at: Array = []
	var shelf_bb := Rect2()
	for B: Dictionary in (TR.get("benches", []) as Array):
		if str(B["id"]) == "lf_theodiga_shelf":
			shelf_bb = B["bb"]
	for iu in range(0, 17):
		for iw in range(0, 25):
			var q := shelf_bb.position + shelf_bb.size * Vector2(iu / 16.0, iw / 24.0)
			var pt: Vector2 = (D["c"] as Vector2) + (D["n"] as Vector2) * q.x + (D["d"] as Vector2) * q.y
			var at: Array = region.call("theodiga_landform_at", pt.x, pt.y)
			# (5 m inside its outline: its edge eases into the ground round it)
			if str(at[0]) != "lf_theodiga_shelf" or not _in_landforms_shelf(region, q):
				continue
			shelf_at.append([pt, float(at[1])])
			tf_off = maxf(tf_off, absf(float(region.call("height_at", pt.x, pt.y)) - float(at[1])))
			tf_n += 1
	var keep_tr: Dictionary = TR
	region.set("terrace", {})
	for P: Array in shelf_at:
		var pt: Vector2 = P[0]
		if absf(float(region.call("height_at", pt.x, pt.y)) - float(P[1])) > 0.5:
			tf_raw_over += 1
	region.set("terrace", keep_tr)
	ok("the shelf's floor holds its level (within 0.5 m at its points 5 m inside its outline)", tf_n >= 40 and tf_off < 0.5,
		"%d points, worst %.2f m" % [tf_n, tf_off])
	ok("  negative: without the records the rim misses the level", tf_raw_over >= tf_n / 4, "%d of %d" % [tf_raw_over, tf_n])
	# ---------------------------------------------------------------- the distance gate (xa_dam.gd gate; the stations' xa_site_gate.gd)
	# the levels and the town shown within 2.4 km of their boxes, hidden past 2.7 km, the gap holding the last state; the ruin never
	var XD := load("res://xanadu/xa_dam.gd") as GDScript
	var SG := load("res://xanadu/xa_site_gate.gd") as GDScript
	var lv := anchor.get_node_or_null("TheodigaLevels") as Node3D
	var tf := anchor.get_node_or_null("TheodigaTownFrame") as Node3D
	if lv != null and tf != null:
		var tb: Vector4 = tf.get_meta("gate_box", Vector4.ZERO)
		var lb: Vector4 = lv.get_meta("gate_box", Vector4.ZERO)
		ok("the levels and the town are registered with their boxes (the town's from its lots)", lv.has_meta("gate_box") and tf.has_meta("gate_box")
			and tb.z - tb.x > 500.0 and tb.w - tb.y > 500.0 and lb.z - lb.x > 500.0, "town %s, levels %s" % [tb, lb])
		var at := func(d_m: float) -> Vector3:   # a point d_m beyond the far one of the two boxes, upstream (dam frame -w) in global space
			return lv.global_transform * Vector3(tb.x, 300.0, minf(lb.y, tb.y) - d_m)   # at the town's west edge (u): both boxes within the radii together
		var near: Vector3 = lv.global_transform * Vector3(0.0, 300.0, 0.0)
		var r0: Array = XD.gate(anchor, near)
		ok("at the dam both are shown", lv.visible and tf.visible and int(r0[0]) == 2, str(r0))
		var r1: Array = XD.gate(anchor, at.call(SG.HIDE + 300.0))
		ok("past 2.7 km of both boxes both are hidden, and the ruin is not", not lv.visible and not tf.visible and W.visible and W.is_visible_in_tree() and int(r1[1]) == 2, str(r1))
		XD.gate(anchor, at.call(0.5 * (SG.SHOW + SG.HIDE)))
		ok("  in the gap they stay hidden (no flicker on the line)", not lv.visible and not tf.visible)
		XD.gate(anchor, at.call(SG.SHOW - 100.0))
		ok("within 2.4 km they are shown again", lv.visible and tf.visible)
		XD.gate(anchor, at.call(0.5 * (SG.SHOW + SG.HIDE)))
		ok("  and in the gap they stay shown", lv.visible and tf.visible)
		# the negative: a gate without the boxes leaves them drawn from everywhere (the 12-11 perf hunt's 4,000 nodes)
		var keep_lb = lv.get_meta("gate_box")
		lv.remove_meta("gate_box")
		XD.gate(anchor, at.call(SG.HIDE + 300.0))
		ok("  negative: the levels unregistered are drawn from 3 km", lv.visible and not tf.visible)
		lv.set_meta("gate_box", keep_lb)
		XD.gate(anchor, near)
		ok("  and back at the dam both are shown", lv.visible and tf.visible)
	else:
		ok("the levels and the town's frame are placed", false)
	# ---------------------------------------------------------------- the town on the east bench (xanadu/xa_theodiga_mount.gd)
	# mounted from the town table (s4zvgepuru's mount_r) on a worker: not built while the camera is past mount_r, built whole when
	# it comes within; its ground (town-ground.bin, the bake every lot was seated on) is the drawn ground under it
	var M: RefCounted = W.get_meta("town_mount", null)
	ok("the town's mount is set up in the dam frame, with the table's radii", M != null and float(M.get("mount_r")) >= 2000.0
		and float(M.get("drop_r")) > float(M.get("mount_r")), "" if M == null else "mount_r %.0f, drop_r %.0f" % [M.get("mount_r"), M.get("drop_r")])
	if M != null:
		var TG = (load("res://xanadu/xa_theodiga_town.gd") as GDScript).new()
		ok("the town's records and ground load", TG.load_data())
		var th: Node3D = M.get("holder")
		var gerr := 0.0
		var gerr_neg := 0.0
		var ng := 0
		for L_v: Variant in (TG.laid["lots"] as Array):
			var L: Dictionary = L_v
			var lp := Vector3(float(L["x"]), float(TG.ground.height_at(float(L["x"]), float(L["z"]))), float(L["z"]))
			var gp := groot.global_transform.affine_inverse() * th.global_transform * lp
			var gh := float(region.call("height_at", gp.x, gp.z))
			gerr = maxf(gerr, absf(gp.y - gh))
			var gp2 := groot.global_transform.affine_inverse() * th.global_transform * (lp + Vector3(25.0, 0.0, 0.0))
			gerr_neg = maxf(gerr_neg, absf(gp.y - float(region.call("height_at", gp2.x, gp2.z))))
			ng += 1
		ok("the town's ground is the drawn ground under every lot (within 0.5 m)", ng == (TG.laid["lots"] as Array).size() and ng > 300 and gerr < 0.5, "%d lots, worst %.2f m" % [ng, gerr])
		ok("  negative: read 25 m off, it is not", gerr_neg > 2.0, "%.1f m" % gerr_neg)
		var tc: Vector3 = M.get("centre")
		ok("in a headless run the camera does not drive the mount (a quit mid-build would hang the exit)", not bool(M.get("auto")))
		# the camera starts at the dam (inside mount_r): a build may be under way; the frames run on while it is dropped (the
		# worker's loads need the main thread: a test that holds it waiting deadlocks), then _town_poll checks the radii
		_tm = M
		M.set("auto", false)
		_tfar = th.global_transform * (tc + Vector3(float(M.get("mount_r")) + 500.0, 0.0, 0.0))
		_tnear = th.global_transform * (tc + Vector3(0.0, 40.0, 0.0))
		_tgone = th.global_transform * (tc + Vector3(float(M.get("drop_r")) + 500.0, 0.0, 0.0))
		_tt0 = Time.get_ticks_msec()
		return false
	print("%d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true


var _tm: RefCounted = null
var _tnear := Vector3.ZERO
var _tgone := Vector3.ZERO
var _tfar := Vector3.ZERO
var _tphase := 0
var _tdrops0 := 0
var _tt0 := 0
var _tstarted := false


func _town_poll() -> bool:
	if _tphase == 0:
		# drop whatever the camera's approach built
		_tm.call("update", _tgone)
		if (int(_tm.get("_task")) >= 0 or _tm.get("node") != null) and Time.get_ticks_msec() - _tt0 < 600000:
			return false
		_tdrops0 = int((_tm.get("stats") as Dictionary)["dropped"])
		_tm.call("update", _tfar)
		ok("past mount_r the town is not built", _tm.get("node") == null and int(_tm.get("_task")) < 0)
		_tt0 = Time.get_ticks_msec()
		_tm.call("update", _tnear)
		_tstarted = int(_tm.get("_task")) >= 0
		_tphase = 1
		return false
	_tm.call("update", _tnear)
	var tn: Node3D = _tm.get("node")
	if tn == null and int((_tm.get("stats") as Dictionary).get("failed", 0)) == 0 and Time.get_ticks_msec() - _tt0 < 600000:
		return false
	var ts: Dictionary = (_tm.get("stats") as Dictionary).get("town", {})
	var th: Node3D = _tm.get("holder")
	ok("within mount_r it is built on a worker and added whole: every lot from its kit, its colliders and streets", _tstarted and tn != null
		and tn.is_inside_tree() and tn.get_parent() == th and int(ts.get("kit_lots", 0)) == int(ts.get("lots_placed", -1)) and int(ts.get("massing_lots", 1)) == 0 and int(ts.get("kit_lots", 0)) > 300 and int(ts.get("colliders", 0)) >= int(ts.get("kit_lots", 0)),
		"%d ms, failed %d, %s" % [Time.get_ticks_msec() - _tt0, int((_tm.get("stats") as Dictionary).get("failed", 0)), str(ts).substr(0, 200)])
	_tm.call("update", _tgone)
	ok("  negative: past drop_r it is dropped", _tm.get("node") == null and int((_tm.get("stats") as Dictionary)["dropped"]) == _tdrops0 + 1)
	print("%d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true
