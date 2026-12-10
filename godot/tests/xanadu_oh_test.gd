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
