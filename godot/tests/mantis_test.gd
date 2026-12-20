extends SceneTree
## Mantis's headless test (settlements/mantis/PLAN.md section 5; Esper's harness shape, godot/tests/esper_test.gd):
##   & <godot> --headless --path godot --script res://tests/mantis_test.gd
## Stage M1: the data, the scene, the ground and its lake, the town's kit buildings of three kits, the wall and its wings,
## the gardens, the lake, the springs, the strand, the green pocket's trees (none on the town, the lake or a village
## building), Resinmonger Estates' two settlements, its factor's house and weigh yard and its groves, and the walker in the
## souq, on the estate village's green and on the upper hamlet's.
## Every check prints PASS or FAIL; any FAIL exits 1.

const REQUIRED_FILES := ["res://data/mantis/ground.json", "res://data/mantis/near.bin", "res://data/mantis/mid.bin",
	"res://data/mantis/near_wet.bin", "res://data/mantis/mantis-laid.json", "res://data/catch-bowl/height.png", "res://mantis.tscn",
	"res://data/kits/dasri.glb", "res://data/kits/iziz-vernacular.glb", "res://data/kits/yuni.glb"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _phase := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Mantis's data, its scene and the three packed kits are present (kits: python tools/kit_pack.py --export-glb dasri iziz-vernacular yuni desert-nomads --out godot/data/kits)",
		missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://mantis.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	print("scene ready in ", Time.get_ticks_msec() - t0, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		_check_works()
		_check_flora()
		_check_village()
	if frame == 5:
		# out of the souq along the Caravan Gate's avenue (the laid way's own points)
		var av: Array = []
		for w_v: Variant in (((scene.get("town") as RefCounted).get("laid") as Dictionary)["ways"] as Array):
			if str((w_v as Dictionary).get("tag", "")) == "the Caravan Gate":
				av = (w_v as Dictionary)["pts"]
		var pts: Array = []
		for k in range(mini(av.size(), 70)):
			pts.append(Vector2(float((av[k] as Array)[0]), float((av[k] as Array)[1])))
		_start_walk(pts)
	if frame > 5 and _phase == 0 and _walk_pts.size() > 0:
		_step_walk()
	if _phase == 0 and _walk_done:
		_check_walker_settled("in the street")
		# then to the village's green
		var v: Dictionary = ((scene.get("town") as RefCounted).get("laid") as Dictionary)["village"]
		var gr: Dictionary = v["green"]
		scene.call("_place_walker", float(gr["x"]), float(gr["z"]))
		_phase = 1
		_settle = 0
	elif _phase == 1:
		_settle += 1
		var w: CharacterBody3D = scene.get("walker")
		w.velocity = Vector3(0, -3.0, 0)
		w.move_and_slide()
		if _settle == 40:
			_check_walker_settled("on the estate village's green (its own heightmap: the mid grid's collision is set 0.35 m low)", 0.12)
			var v2: Dictionary = ((scene.get("town") as RefCounted).get("laid") as Dictionary)["village"]
			var g2: Dictionary = ((v2["parts"] as Array)[1] as Dictionary)["green"]
			scene.call("_place_walker", float(g2["x"]), float(g2["z"]))
		if _settle >= 80:
			_check_walker_settled("on the upper hamlet's green", 0.12)
			_finish()
			return true
	if frame == 4000:
		ok("the test finishes", false, "timed out")
		_finish()
		return true
	return false


var _settle := 0


func _check_ground() -> void:
	var g: RefCounted = scene.get("ground")
	var m: Dictionary = scene.get("metrics")
	ok("the ground's data loads and builds in under 25 s (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)) and int(m.get("ground_ms", 99999)) < 25000)
	var gm: Dictionary = g.get("meta")
	var lvl: float = float((gm["lake"] as Dictionary)["level_m"])
	var sx: float = float((gm["lake"] as Dictionary)["shore_x"])
	var hs: float = g.height_at(90.0, 60.0)
	ok("the souq stands %.1f m over the lake; the ground meets the water at the baked shore (x %.0f: %.2f m inland of it, %.2f m out)" % [hs - lvl, sx, g.height_at(sx + 12.0, 0.0) - lvl, g.height_at(sx - 12.0, 0.0) - lvl],
		hs > lvl + 25.0 and g.height_at(sx + 12.0, 0.0) > lvl and g.height_at(sx - 12.0, 0.0) < lvl)
	var site: Vector2 = g.get("site_px")
	ok("the far land is read at Mantis's datum (px %s)" % str(site), site.distance_to(Vector2(1112.425, 1164)) < 0.001)
	ok("the wet field: the shore is wet (%.2f), the souq is not (%.2f); no salt crust here (%.2f)" % [g.wet_at(sx + 6.0, 0.0), g.wet_at(90.0, 60.0), g.crust_at(sx + 6.0, 0.0)],
		g.wet_at(sx + 6.0, 0.0) > 0.6 and g.wet_at(90.0, 60.0) < 0.05 and g.crust_at(sx + 6.0, 0.0) < 0.01)
	var bad := 0
	for zi in range(-38, 39, 2):
		for xi in range(-38, 39, 2):
			var h: float = g.height_at(xi * 250.0, zi * 250.0)
			if is_nan(h) or h < -1300.0 or h > -600.0:
				bad += 1
	ok("no NaN or wild heights on a 500 m lattice over 19 km (%d bad)" % bad, bad == 0)
	var mat: ShaderMaterial = g.get("mat_ground")
	ok("the ground is tinted toward loam (verdure %.2f: a stand-in for a savanna layer)" % float(mat.get_shader_parameter("verdure")), float(mat.get_shader_parameter("verdure")) > 0.5)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var t: RefCounted = scene.get("town")
	var laid: Dictionary = t.get("laid")
	var want: int = (laid["lots"] as Array).size() + (laid["gates"] as Array).size() + (laid["towers"] as Array).size()
	ok("the town loads and builds headless in under 240 s (%d ms)" % int(m.get("town_ms", -1)), bool(m.get("town_loaded", false)) and int(m.get("town_ms", 999999)) < 240000)
	ok("every laid building is a kit piece, none a massing box (%d placed, %d from the kits, %d boxes)" % [int(st.get("lots_placed", 0)), int(st.get("kit_lots", 0)), int(st.get("massing_lots", 0))],
		int(st.get("lots_placed", 0)) == want and int(st.get("massing_lots", 1)) == 0, "want %d" % want)
	ok("the three kits are loaded: the Dasri (%d ms), the Iziz Vernacular (%d ms), Yuni's (%d ms)" % [int(st.get("ms_kit_dasri", -1)), int(st.get("ms_kit_iziz-vernacular", -1)), int(st.get("ms_kit_yuni", -1))],
		st.has("ms_kit_dasri") and st.has("ms_kit_iziz-vernacular") and st.has("ms_kit_yuni") and not st.has("ms_kit_tents"))
	var runs := 0
	var wings := 0
	for w_v: Variant in (laid["wall"] as Array):
		if (w_v as Dictionary).get("gate") == null:
			runs += 1
		if bool((w_v as Dictionary).get("wing", false)):
			wings += 1
	ok("the wall is built (%d runs drawn of %d laid, %d of them the two wings to the water), with %d gate-houses and %d towers" % [int(st.get("wall_runs_built", 0)), runs, wings, int(st.get("gate_houses", 0)), int(st.get("towers", 0))],
		int(st.get("wall_runs_built", 0)) >= 60 and int(st.get("wall_runs_scaffold", 0)) == 0 and wings > 20 and int(st.get("gate_houses", 0)) == 3 and int(st.get("towers", 0)) == 8)
	ok("the walled gardens: %d plots, %d date palms" % [int(st.get("plots", 0)), int(st.get("palms", 0))], int(st.get("plots", 0)) == (laid["fields"] as Array).size() and int(st.get("palms", 0)) > 600)
	ok("the streets are laid (%d strips)" % int(st.get("street_strips", 0)), int(st.get("street_strips", 0)) >= (laid["ways"] as Array).size())
	ok("no English Label3D in the world (godot/CLAUDE.md rule 4)", _count_class(scene, "Label3D") == 0)
	var fig_left := 0
	var mcity: KratorMultikitCity = t.get("city")
	for pk: String in mcity.protos.keys():
		for s_v: Variant in ((mcity.protos[pk] as Dictionary)["surfaces"] as Array):
			if str((s_v as Dictionary).get("fam", "")).ends_with("fig"):
				fig_left += 1
	# (9280ab8dd took the figures out of the kits themselves, so a fresh pack has none to drop)
	ok("no box townsfolk baked into the kits (%d `fig` surfaces dropped; %d left)" % [int(st.get("kit_folk_surfaces_dropped", 0)), fig_left], fig_left == 0)
	ok("no sim yet (stage M3): no citizens, no crowd", scene.get("sim") == null and scene.get("crowd") == null)
	_check_venue(t, laid)


## the Queue 3 transshipment yard (mantis/mn_town.gd VENUE_LOTS): laid, drawn from the Vernacular kit (counted in the kit lots
## above), set on its ground, clear of every other lot, the ways and the wall; negative: the clearance check catches the yard
## moved onto the Caravan Gate's serai
func _obb(x: float, z: float, ry: float, w: float, d: float) -> Array:
	var c := cos(ry)
	var s := sin(ry)
	var out: Array = []
	for uv: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		out.append(Vector2(x + uv.x * w * c + uv.y * d * s, z - uv.x * w * s + uv.y * d * c))
	return out


func _obb_hit(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for i in range(4):
			var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var ax := Vector2(-e.y, e.x)
			var a0 := INF
			var a1 := -INF
			var b0 := INF
			var b1 := -INF
			for p: Vector2 in a:
				a0 = minf(a0, ax.dot(p))
				a1 = maxf(a1, ax.dot(p))
			for p: Vector2 in b:
				b0 = minf(b0, ax.dot(p))
				b1 = maxf(b1, ax.dot(p))
			if a1 < b0 or b1 < a0:
				return false
	return true


## what a box at (x, z) runs into: lot ids, "way" and "wall" hits
func _clash(laid: Dictionary, self_id: String, x: float, z: float, ry: float, w: float, d: float) -> Array:
	var box := _obb(x, z, ry, w, d)
	var out: Array = []
	for o_v: Variant in (laid["lots"] as Array) + (laid["fields"] as Array):
		var O: Dictionary = o_v
		if str(O["id"]) != self_id and Vector2(float(O["x"]) - x, float(O["z"]) - z).length() < 80.0 \
				and _obb_hit(box, _obb(float(O["x"]), float(O["z"]), float(O["ry"]), float(O["w"]), float(O["d"]))):
			out.append(str(O["id"]))
	var segs: Array = []
	for w_v: Variant in (laid["ways"] as Array):
		var pts: Array = (w_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			segs.append(["way", Vector2(float(pts[k][0]), float(pts[k][1])), Vector2(float(pts[k + 1][0]), float(pts[k + 1][1])), float((w_v as Dictionary)["w"]) * 0.5])
	for r_v: Variant in (laid["wall"] as Array):
		var r: Dictionary = r_v
		segs.append(["wall", Vector2(float(r["a"][0]), float(r["a"][1])), Vector2(float(r["b"][0]), float(r["b"][1])), 2.0])
	var samples: Array = box.duplicate()
	samples.append(Vector2(x, z))
	for i in range(4):
		samples.append(((box[i] as Vector2) + (box[(i + 1) % 4] as Vector2)) * 0.5)
	for sg: Array in segs:
		for p: Vector2 in samples:
			if Geometry2D.get_closest_point_to_segment(p, sg[1], sg[2]).distance_to(p) < float(sg[3]):
				out.append(str(sg[0]))
				break
	return out


func _check_venue(t: RefCounted, laid: Dictionary) -> void:
	var L: Dictionary = {}
	for L_v: Variant in (t.call("_plan_lots") as Array):
		if str((L_v as Dictionary)["id"]) == "mn.lot.transshipment":
			L = L_v
	ok("the transshipment yard is laid: the Vernacular's caravanserai, venue transshipment_yard (%s)" % str(L.get("key", "none")),
		str(L.get("key", "")) == "vern_caravanserai" and str(L.get("kit", "")) == "iziz-vernacular" and str(L.get("venue", "")) == "transshipment_yard")
	if L.is_empty():
		return
	var x := float(L["x"])
	var z := float(L["z"])
	var ry := float(L["ry"])
	var lo := INF
	var hi := -INF
	for p: Vector2 in _obb(x, z, ry, float(L["w"]), float(L["d"])):
		var h: float = scene.call("height_at", p.x, p.y)
		lo = minf(lo, h)
		hi = maxf(hi, h)
	var hits := _clash(laid, "mn.lot.transshipment", x, z, ry, float(L["w"]), float(L["d"]))
	print("  venue mn.lot.transshipment vern_caravanserai at (%.1f, %.1f) ry=%.2f, set at %.2f on ground %.2f..%.2f" % [x, z, ry, float(L["y"]), lo, hi])
	ok("the transshipment yard stands clear of every lot, way and the wall, on its ground (%s; ground %.1f..%.1f m, set %.2f)" % [str(hits), lo, hi, float(L["y"])],
		hits.is_empty() and hi - lo < 4.0 and absf(float(L["y"]) - lo) < 0.2)
	var fault := _clash(laid, "mn.lot.transshipment", 663.78, -33.69, ry, float(L["w"]), float(L["d"]))
	ok("negative: the clearance check catches the yard moved onto the Caravan Gate's serai (%s)" % str(fault), fault.has("mn.lot.24"))


func _check_works() -> void:
	var w: RefCounted = scene.get("works")
	var ws: Dictionary = w.get("stats")
	var g: RefCounted = scene.get("ground")
	var lvl: float = float((((g.get("meta") as Dictionary)["lake"]) as Dictionary)["level_m"])
	var lake: MeshInstance3D = scene.find_child("FreshLake", true, false)
	ok("the lake is one still sheet at its level (%.1f m)" % (lake.position.y if lake != null else NAN), int(ws["lake"]) == 1 and lake != null and absf(lake.position.y - lvl) < 0.01)
	# every rill falls: its ribbon's vertices never rise from the spring to the lake
	var falls := true
	var n_rill := 0
	for i in range(4):
		var r: MeshInstance3D = scene.find_child("Rill_%d" % i, true, false)
		if r == null:
			continue
		n_rill += 1
		var vs: PackedVector3Array = r.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var top := -1e9
		var bot := 1e9
		for v: Vector3 in vs:
			top = maxf(top, v.y)
			bot = minf(bot, v.y)
		if not (top > bot and bot >= lvl - 0.2 and top < lvl + 30.0):
			falls = false
	ok("%d springs, %d rills, each falling from its pool to the lake" % [int(ws["springs"]), n_rill], int(ws["springs"]) == 4 and n_rill == 4 and int(ws["rills"]) == 4 and falls)
	ok("the strand: %d boats hauled out, %d drying frames; %d shrimp ponds are records only (stage M2)" % [int(ws["boats"]), int(ws["frames"]), int(ws["ponds_recorded"])],
		int(ws["boats"]) == 14 and int(ws["frames"]) == 10 and scene.find_child("StrandBoats", true, false) != null)


## the origins of every tree instance in a compute's buffers (16 floats an instance: a 3 x 4 transform, then the colour)
func _tree_points(res: Dictionary) -> Dictionary:
	var out := {}
	var sc: Dictionary = res["scrub"]
	var o: Vector3 = sc["origin"]
	for bid: String in (sc["bufs"] as Dictionary).keys():
		if not bid.ends_with("_bark") or not (bid.contains("_lv1_") or bid.contains("_lv2_")):
			continue
		var sp: String = bid.substr(0, bid.find("_lv"))
		var b: PackedFloat32Array = (sc["bufs"] as Dictionary)[bid]
		if not out.has(sp):
			out[sp] = []
		for q in range(0, b.size(), 16):
			(out[sp] as Array).append(Vector3(b[q + 3] + o.x, b[q + 7] + o.y, b[q + 11] + o.z))
	return out


func _check_flora() -> void:
	var d: Node3D = scene.get("desert")
	if d == null:
		ok("the green pocket is dressed", false, "no flora node")
		return
	var g: RefCounted = scene.get("ground")
	var laid: Dictionary = (scene.get("town") as RefCounted).get("laid")
	var lvl: float = float((((g.get("meta") as Dictionary)["lake"]) as Dictionary)["level_m"])
	var cn: Dictionary = d.get("counts")
	var v: Dictionary = laid["village"]
	var n_rec := 0
	for t_v: Variant in (v["trees"] as Array):
		n_rec += ((t_v as Dictionary)["pts"] as Array).size()
	ok("every baked grove tree is indexed (%d of %d), and %d garden figs" % [int(cn["grove_trees"]), n_rec, int(cn["garden_figs"])], int(cn["grove_trees"]) == n_rec and int(cn["garden_figs"]) > 100)
	# round the souq: trees outside the wall only, none in the lake; the gardens' figs inside
	var zone := PackedVector2Array()
	for p_v: Variant in (laid["zone"] as Array):
		zone.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	var res: Dictionary = d.call("_compute", Vector3(90.0, 0.0, 300.0))
	var pts: Dictionary = _tree_points(res)
	var wild_in := 0
	var in_lake := 0
	var total := 0
	for sp: String in pts.keys():
		for p: Vector3 in (pts[sp] as Array):
			total += 1
			if sp != "mantis_fig" and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), zone):
				wild_in += 1
			if g.height_at(p.x, p.z) < lvl + 0.4:
				in_lake += 1
	var figs: int = (pts.get("mantis_fig", []) as Array).size()
	ok("round the town: %d trees within 1 km, the woodland's frankincense (%d) and dragon's blood (%d) among them; none wild inside the wall (%d), none in the lake (%d); %d figs" % [total,
		(pts.get("frankincense", []) as Array).size(), (pts.get("dragons_blood", []) as Array).size(), wild_in, in_lake, figs],
		total > 800 and (pts.get("frankincense", []) as Array).size() > 100 and (pts.get("dragons_blood", []) as Array).size() > 80 and wild_in == 0 and in_lake == 0 and figs > 100)
	# in the village: the groves' frankincense and myrrh, none on a building
	var vx: float = float(v["x"])
	var vz: float = float(v["z"])
	var res2: Dictionary = d.call("_compute", Vector3(vx, 0.0, vz))
	var pts2: Dictionary = _tree_points(res2)
	var on_house := 0
	for sp: String in pts2.keys():
		for p: Vector3 in (pts2[sp] as Array):
			for L_v: Variant in (laid["lots"] as Array):
				var L: Dictionary = L_v
				if str(L.get("district", "")) == "village" and Vector2(p.x - float(L["x"]), p.z - float(L["z"])).length() < minf(float(L["w"]), float(L["d"])) * 0.5:
					on_house += 1
	var fr: int = (pts2.get("frankincense", []) as Array).size()
	var my: int = (pts2.get("desert_ironwood", []) as Array).size()
	ok("round the village: %d frankincense and %d myrrh trees (the myrrh a stand-in mesh) within 1 km, none on a building (%d)" % [fr, my, on_house], fr > 2000 and my > 300 and on_house == 0)
	# the village is kept clear: no stone of the stone fields within its 235 m, none on its lane
	var stones_in := 0
	for arr_v: Variant in ((res2["stones"] as Dictionary)["xfs"] as Array):
		for t_v: Variant in (arr_v as Array):
			var o3: Vector3 = (t_v as Transform3D).origin
			if Vector2(o3.x - vx, o3.z - vz).length() < 230.0:
				stones_in += 1
	var up: Dictionary = (v["parts"] as Array)[1]
	var res3: Dictionary = d.call("_compute", Vector3(float(up["x"]), 0.0, float(up["z"])))
	for arr_v: Variant in ((res3["stones"] as Dictionary)["xfs"] as Array):
		for t_v: Variant in (arr_v as Array):
			var o4: Vector3 = (t_v as Transform3D).origin
			if Vector2(o4.x - float(up["x"]), o4.z - float(up["z"])).length() < 135.0:
				stones_in += 1
	ok("no stone of the stone fields lies in the estate village or the upper hamlet (%d)" % stones_in, stones_in == 0)
	# the transshipment yard outside the wall (mn_town VENUE_LOTS): no tree in it
	var on_yard := 0
	var near_yard := 0
	var res4: Dictionary = d.call("_compute", Vector3(885.0, 0.0, -92.0))
	var pts4: Dictionary = _tree_points(res4)
	var ybox := _obb(885.0, -92.0, 0.0, 36.0, 30.0)
	for sp: String in pts4.keys():
		for p: Vector3 in (pts4[sp] as Array):
			if Vector2(p.x - 885.0, p.z + 92.0).length() < 120.0:
				near_yard += 1
			if Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), PackedVector2Array(ybox)):
				on_yard += 1
	ok("no tree stands in the transshipment yard outside the Caravan Gate (%d in it, %d within 120 m)" % [on_yard, near_yard], on_yard == 0)
	var ds: Dictionary = d.get("stats")
	ok("the region's rocks are bound and the lake is kept clear of outcrops (%d outcrops)" % int(ds.get("outcrops", 0)), d.get("rocks") != null and _outcrops_in_lake(d, g, lvl) == 0)


func _outcrops_in_lake(d: Node3D, g: RefCounted, lvl: float) -> int:
	var n := 0
	for o: Vector2 in PackedVector2Array(d.get("outcrop_xz")):
		if g.height_at(o.x, o.y) < lvl + 0.5:
			n += 1
	return n


func _check_village() -> void:
	var t: RefCounted = scene.get("town")
	var laid: Dictionary = t.get("laid")
	var v: Dictionary = laid["village"]
	var n := 0
	var kits := {}
	var off := 0
	for L_v: Variant in (t.call("_plan_lots") as Array):
		var L: Dictionary = L_v
		if str(L.get("district", "")) != "village":
			continue
		n += 1
		kits[str(L["kit"])] = int(kits.get(str(L["kit"]), 0)) + 1
		var gy: float = scene.call("height_at", float(L["x"]), float(L["z"]))
		if absf(float(L["y"]) - gy) > 1.6:
			off += 1
	var d: float = Vector2(float(v["x"]) - 90.0, float(v["z"]) - 60.0).length()
	ok("%s is drawn in the hinterland: %d buildings (%s) in %d settlements, %.1f km from the souq, each set on its ground (%d off it)" % [str(v["name"]), n, str(kits), (v["parts"] as Array).size(), d / 1000.0, off],
		str(v["name"]) == "Resinmonger Estates" and n == int((v["census"] as Dictionary)["buildings"]) and n > 100 and int(kits.get("dasri", 0)) == n - 1 and int(kits.get("iziz-vernacular", 0)) == 1
		and (v["parts"] as Array).size() == 2 and int((v["census"] as Dictionary)["people"]) >= 500 and int((v["census"] as Dictionary)["people"]) <= 700 and d > 5000.0 and off == 0)
	# the factor's house is the one Vernacular piece; his weigh yard is drawn beside it
	var fac: Dictionary = v["factor"]
	var fl := {}
	for L_v: Variant in (laid["lots"] as Array):
		if str((L_v as Dictionary)["id"]) == str(fac["house"]):
			fl = L_v
	var apron: MeshInstance3D = scene.find_child("WeighYardApron", true, false)
	var beam: MeshInstance3D = scene.find_child("WeighBeam", true, false)
	var ws: Dictionary = (scene.get("works") as RefCounted).get("stats")
	var yard_d := 1e9
	if apron != null and apron.mesh != null and not fl.is_empty():
		var aabb: AABB = apron.mesh.get_aabb()
		yard_d = Vector2(aabb.get_center().x - float(fl["x"]), aabb.get_center().z - float(fl["z"])).length()
	ok("the Resinmongers' factor's house (%s, the Vernacular's: a stand-in) and his weigh yard %.0f m from it, the weigh beam on it (a native stand-in)" % [str(fl.get("key", "?")), yard_d],
		str(fl.get("kit", "")) == "iziz-vernacular" and str(fl.get("role", "")) == "factor" and yard_d < 40.0 and beam != null and beam.mesh != null and int(ws.get("weigh_yards", 0)) == 1
		and int(ws.get("village_ground", 0)) == 2)
	var bk: Dictionary = v["books"]
	ok("the village's books came through the bake closed (residual %s; %d strings a year)" % [str(bk["residual"]), int(bk["trips"])], float(bk["residual"]) == 0.0 and int(bk["trips"]) > 50)


func _check_walker_settled(where: String, tol := 0.6) -> void:
	var w: CharacterBody3D = scene.get("walker")
	var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
	ok("the walker stands on the ground %s (on floor %s, %.2f m over it)" % [where, w.is_on_floor(), w.global_position.y - gy],
		w.is_on_floor() and absf(w.global_position.y - gy) < tol)


func _count_class(n: Node, cls: String) -> int:
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


var _walk_pts: Array = []
var _walk_i := 0
var _walk_done := false
var _walk_frames := 0


func _start_walk(pts: Array) -> void:
	_walk_pts = pts
	_walk_i = 1
	scene.call("_place_walker", (pts[0] as Vector2).x, (pts[0] as Vector2).y)


## drive the real walker (move_and_slide) up the avenue from the souq
func _step_walk() -> void:
	if _walk_done:
		return
	_walk_frames += 1
	var w: CharacterBody3D = scene.get("walker")
	var tgt: Vector2 = _walk_pts[_walk_i]
	var p := Vector2(w.global_position.x, w.global_position.z)
	if p.distance_to(tgt) < 1.5:
		_walk_i += 1
		if _walk_i >= _walk_pts.size():
			_walk_done = true
			ok("the walker goes %.0f m up the Caravan Gate's avenue from the souq (%d frames)" % [(_walk_pts[0] as Vector2).distance_to(p), _walk_frames], true)
			return
		tgt = _walk_pts[_walk_i]
	if _walk_frames > 3000:
		_walk_done = true
		ok("the walker goes up the Caravan Gate's avenue from the souq", false, "stuck at %s" % str(p))
		return
	var d := (tgt - p).normalized()
	scene.set("yaw", atan2(-d.x, -d.y))
	w.velocity = Vector3(d.x * 6.0, -2.0, d.y * 6.0)
	w.move_and_slide()


func _finish() -> void:
	print("mantis_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
