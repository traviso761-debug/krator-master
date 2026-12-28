extends SceneTree
## Oidong's and the High Rift's stations in the Xanadu sphere (xanadu/xa_oh_sites.gd): each built by the stations' own builder
## (oidong_highrift/oh_region_look.gd apply_station) in place on the drawn ground. Headless:
##   godot --headless --path godot --script res://tests/xanadu_oh_test.gd -- --drawn --no-grass --no-strongbow
## Every check has its negative.

const XaOhSites := preload("res://xanadu/xa_oh_sites.gd")

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  ", detail)


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_d: float) -> bool:
	frame += 1
	if scene.get("oh_sites") == null and frame < 6000:
		return false
	if frame < 30:
		return false
	var rg: RefCounted = scene.get("region")
	var oh: Node3D = scene.get("oh_sites")
	ok("the scene places Oidong's and the High Rift's stations", oh != null)
	if oh == null:
		return _end()
	var P: Dictionary = oh.get("placed")
	var recs: Array = oh.get("records")
	print("placed: ", P, "  notes: ", oh.get("notes"))
	ok("all nine stations built by their own builder (%d)" % int(P["stations"]), int(P["stations"]) == 9, str(oh.get("notes")))
	# negative: a station the biome does not have is not built
	var probe: Node3D = XaOhSites.new()
	oh.add_child(probe)
	probe.call("place", rg, ["oidong/nowhere"])
	ok("  negative: a station not in the biome builds nothing", int((probe.get("placed") as Dictionary)["stations"]) == 0)
	probe.free()

	# each station's builder staged its pieces: landmarks or shrines, and its own animals
	var thin: Array = []
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var S: Dictionary = r["stats"]
		var n := int(S.get("landmarks_built", 0)) + int(S.get("shrines_placed", 0))
		print("  %s/%s: pin %s, dy %.0f m, landmarks %d, shrines %d, trees %d, understory %d, fauna %d" % [r["biome"], r["station"],
			str(r["at"]), float(r["dy"]), int(S.get("landmarks_built", 0)), int(S.get("shrines_placed", 0)), int(S.get("trees_placed", 0)),
			int(S.get("understory_placed", 0)), int(S.get("fauna_total", 0))])
		if n == 0:
			thin.append("%s/%s" % [r["biome"], r["station"]])
	ok("every station staged its landmarks or shrines (none bare: %s)" % str(thin), thin.is_empty() and recs.size() == 9)
	ok("  negative: their animals were placed too (%d), so a bare station would show" % int(P["fauna"]), int(P["fauna"]) > 0)

	# the drawn ground is the mountains: a station brings none of its own, and no fall hangs where its cliff was left out
	if not OS.get_cmdline_user_args().has("--station-ranges"):
		var own: Array = []
		for n_v: Node in oh.find_children("ErodedAlpineRange_*", "MeshInstance3D", true, false):
			own.append(str(n_v.name))
		ok("the stations' nine mountains are left out (%d), the Coulee's lava lobe stands (%s)" % [int(oh.get("ranges_out")), str(own)],
			int(oh.get("ranges_out")) == 9 and own == ["ErodedAlpineRange_250"])
		ok("  and the headwall cataract went with its cliff", oh.find_children("OidongEasternHeadwallCataract*", "", true, false).is_empty())
		var lk: Node3D = (oh.get("looks") as Dictionary)["highrift/wedge"]
		lk.set("no_ranges", false)
		var rng_n: Node = lk.call("_place_oh_range", lk, lk.get_meta("sampler"), 275.0, 505.0, 680.0, 280.0, 182.0, "highrift_alpine", 240)
		ok("  negative: with the switch the same call builds one", rng_n != null and rng_n.name == "ErodedAlpineRange_240")
		if rng_n != null:
			rng_n.free()
		lk.set("no_ranges", true)

	# the pieces stand on the drawn ground. Every piece the station seats goes through its sampler (terrain_h, at the page's
	# metres); carried through the station node's transform it must be the region's ground under it. (The planted instances
	# themselves cannot be read headless: the dummy renderer keeps no MultiMesh transforms. The GPU shots show them.)
	var worst := 0.0
	var worst_nody := INF
	var n_pts := 0
	var looks: Dictionary = oh.get("looks")
	for key: String in looks.keys():
		var look: Node3D = looks[key]
		var smp: RefCounted = look.get_meta("sampler")
		var bx: Vector4 = smp.get("core_box")
		var dy := float(smp.get("dy"))
		for j in 7:
			for i in 7:
				var px := lerpf(bx.x - 1200.0, bx.z + 1200.0, float(i) / 6.0)
				var pz := lerpf(bx.y - 1200.0, bx.w + 1200.0, float(j) / 6.0)
				var g: Vector3 = look.transform * Vector3(px, float(smp.call("terrain_h", px, pz)), pz)
				var h := float(rg.call("height_at", g.x, g.z))
				worst = maxf(worst, absf(g.y - h))
				worst_nody = minf(worst_nody, absf(g.y + dy - h))
				n_pts += 1
	ok("a seat through each station's sampler is on the drawn ground (%d points, worst %.3f m)" % [n_pts, worst], n_pts == 9 * 49 and worst < 0.05)
	ok("  negative: without the station's height shift it would miss by %.0f m at least" % worst_nody, worst_nody > 100.0)
	var n_mm := 0
	for key2: String in looks.keys():
		n_mm += (looks[key2] as Node3D).find_children("MM_*", "MultiMeshInstance3D", true, false).size()
	ok("the stations' own flora drawn (%d five-stage MultiMeshes)" % n_mm, n_mm >= 40)
	ok("  negative: their trees and floor counted %d" % (int(P["trees"]) + int(P["understory"])), int(P["trees"]) + int(P["understory"]) > 500)

	# THE FITTED STATIONS: inside the laid ground the drawn ground is the page's (less dy), and the page's water is drawn on it
	var fit_worst := 0.0
	var unfit_min := INF
	var wet_bad := 0
	var wet_n := 0
	var wet_low := 0
	for key3: String in looks.keys():
		var look3: Node3D = looks[key3]
		var smp3: RefCounted = look3.get_meta("sampler")
		var bx3: Vector4 = smp3.get("core_box")
		var dy3 := float(smp3.get("dy"))
		var pg: RefCounted = look3.get_meta("page") if look3.has_meta("page") else null
		var tmp: RefCounted = pg
		if tmp == null:
			tmp = (load("res://krator/biome_testbed_sampler.gd") as GDScript).new()
			var srec: Dictionary = XaOhSites._stations_of(key3.get_slice("/", 0))
			tmp.call("setup", srec["_biome"], srec[key3.get_slice("/", 1)], null, str(srec[key3.get_slice("/", 1)]["world_path"]),
				str(srec[key3.get_slice("/", 1)]["far_terrain_path"]))
		var e_max := 0.0
		for j in 9:
			for i in 9:
				var px := lerpf(bx3.x + 90.0, bx3.z - 90.0, float(i) / 8.0)
				var pz := lerpf(bx3.y + 90.0, bx3.w - 90.0, float(j) / 8.0)
				var sp: Vector3 = look3.transform * Vector3(px, 0.0, pz)
				var e := absf(float(rg.call("height_at", sp.x, sp.z)) - (float(tmp.call("terrain_h", px, pz)) - dy3))
				# the page reads its 4 m cells as triangles, the region's shape bilinear: on a wall they part by up to about the
				# slope x a quarter cell, so the allowance grows with the slope (the Gjar's walls stand at 1.7)
				var sl := absf(float(tmp.call("terrain_h", px + 4.0, pz)) - float(tmp.call("terrain_h", px - 4.0, pz))) / 8.0
				sl = maxf(sl, absf(float(tmp.call("terrain_h", px, pz + 4.0)) - float(tmp.call("terrain_h", px, pz - 4.0))) / 8.0)
				if pg != null:
					e = e / (0.3 + 0.75 * sl) * 0.3
				e_max = maxf(e_max, e)
		if pg != null:
			fit_worst = maxf(fit_worst, e_max)
			print("  fitted %s: worst %.2f m off its page's ground" % [key3, e_max])
			var wm := look3.get_node_or_null("PageWater") as MeshInstance3D
			if wm != null:
				var V: PackedVector3Array = (wm.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				for q in range(0, V.size(), 4 * maxi(1, V.size() / 4 / 200)):
					var cx := 0.5 * (V[q].x + V[q + 2].x)
					var cz := 0.5 * (V[q].z + V[q + 2].z)
					var sq: Vector3 = look3.transform * Vector3(cx, V[q].y, cz)
					var g := float(rg.call("height_at", sq.x, sq.z))
					wet_n += 1
					if sq.y < g:
						wet_bad += 1
					if sq.y - 3.0 < g:
						wet_low += 1
		else:
			unfit_min = minf(unfit_min, e_max)
	ok("the three fitted stations stand on their page's own ground (%d fitted, worst %.2f m off it, at the flat's scale)" % [int(P["fitted"]), fit_worst],
		int(P["fitted"]) == 3 and fit_worst < 0.3)
	ok("  negative: an unfitted station's drawn ground is not its page's (the nearest %.0f m off)" % unfit_min, unfit_min > 5.0)
	ok("their page's water drawn over the ground (%d cells; %d of %d sampled under it)" % [int(P["water_cells"]), wet_bad, wet_n],
		int(P["water_cells"]) > 100 and wet_n > 0 and wet_bad == 0)
	ok("  negative: 3 m lower, %d of them would sink under it" % wet_low, wet_low > 0)

	# every station's pin lies on its biome's mask's station point, mapped to the scene
	var far := 0.0
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var at: Array = r["at"]
		var off: Array = r["off"]
		var look: Node3D = looks["%s/%s" % [r["biome"], r["station"]]]
		far = maxf(far, Vector2(look.position.x - float(off[0]), look.position.z - float(off[1])).length())
		far = maxf(far, absf(float(at[1]) - float(rg.call("height_at", float(at[0]), float(at[2])))))
	ok("each station's frame is its pin's (worst %.2f m)" % far, far < 0.01)
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
