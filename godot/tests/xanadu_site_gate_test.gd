extends SceneTree
## THE STATIONS' DISTANCE GATE (xanadu/xa_site_gate.gd). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path godot --script res://tests/xanadu_site_gate_test.gd '--' --drawn --no-grass --no-strongbow
## Checks, each with a negative:
##   - the gap: shown within SHOW, hidden past HIDE, the last state kept between (negative: with no gap a camera on the line
##     would flip it)
##   - every station of both groups is registered (God's Hearth's five, Oidong's and the High Rift's nine)
##   - with the camera far from them all, no station piece is drawn (negative: before the gate ran, thousands were)
##   - with the camera at a station, its pieces are drawn and the far stations' are not (negative: it is the only one)
##   - a hidden station keeps its page water (negative: its other pieces are hidden)

const SiteGate := preload("res://xanadu/xa_site_gate.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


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
	if frame < 3:
		return false
	if (scene.get("oh_sites") == null or scene.get("gh_sites") == null) and frame < 20000:
		return false
	_audit()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## visible geometry under a look (its own pieces, PageWater apart)
func _drawn(n: Node, skip_water := true) -> int:
	if n is Node3D and not (n as Node3D).visible:
		return 0
	if skip_water and str(n.name) == "PageWater":
		return 0
	var c := 1 if n is GeometryInstance3D else 0
	for k: Node in n.get_children():
		c += _drawn(k, skip_water)
	return c


func _looks() -> Array:
	var out: Array = []
	for r: Node3D in [scene.get("gh_sites"), scene.get("oh_sites")]:
		for c: Node in r.get_children():
			if c.has_meta("gate_box"):
				out.append(c)
	return out


func _centre(look: Node3D) -> Vector3:
	var b: Vector4 = look.get_meta("gate_box")
	var p := look.transform * Vector3(0.5 * (b.x + b.z), 0.0, 0.5 * (b.y + b.w))
	return (look.get_parent() as Node3D).transform * p


func _cam_at(p_anchor: Vector3) -> void:
	var anchor: Node3D = scene.get("anchor")
	(scene.get("cam") as Node3D).global_position = anchor.to_global(p_anchor + Vector3(0, 40, 0))
	scene.call("gate_sites")


func _audit() -> void:
	# 1. the gap
	var S := SiteGate.SHOW
	var H := SiteGate.HIDE
	ok("shown within SHOW, hidden past HIDE, kept between", SiteGate.shown_at(S - 1.0, false) and not SiteGate.shown_at(H + 1.0, true)
		and SiteGate.shown_at(0.5 * (S + H), true) and not SiteGate.shown_at(0.5 * (S + H), false), "%.0f / %.0f m" % [S, H])
	ok("  negative: the gap is real (a camera between holds its state)", H - S >= 200.0, "%.0f m" % (H - S))

	# 2. registered
	var L := _looks()
	var n_gh := 0
	var n_oh := 0
	for lk: Node3D in L:
		if lk.get_parent() == scene.get("gh_sites"):
			n_gh += 1
		else:
			n_oh += 1
	ok("every station is registered (God's Hearth 5, Oidong and the High Rift 9)", n_gh == 5 and n_oh == 9, "%d, %d" % [n_gh, n_oh])

	# 3. far from them all
	var before := 0
	for lk: Node3D in L:
		before += _drawn(lk)
	var far := Vector3.ZERO
	var c0 := _centre(L[0])
	for off: Vector3 in [Vector3(0, 0, 9000), Vector3(9000, 0, 0), Vector3(0, 0, -9000), Vector3(-9000, 0, 0), Vector3(20000, 0, 20000)]:
		var q := c0 + off
		var dmin := INF
		for lk: Node3D in L:
			dmin = minf(dmin, SiteGate.distance(lk, (lk.get_parent() as Node3D).transform.affine_inverse() * q))
		if dmin > H + 100.0:
			far = q
			break
	_cam_at(far)
	var after := 0
	for lk: Node3D in L:
		after += _drawn(lk)
	ok("with the camera far from them all, no station piece is drawn", after == 0 and far != Vector3.ZERO, "%d drawn, at %s" % [after, str(far)])
	ok("  negative: before the gate ran, they were", before > 1000, "%d drawn" % before)
	var water := 0
	var water_drawn := 0
	for lk: Node3D in L:
		var w := lk.get_node_or_null("PageWater") as Node3D
		if w != null:
			water += 1
			if w.visible:
				water_drawn += 1
	ok("a hidden station keeps its page water", water == 3 and water_drawn == 3, "%d of %d" % [water_drawn, water])

	# 4. at a station
	var miss := []
	var leak := []
	for lk: Node3D in L:
		_cam_at(_centre(lk))
		if _drawn(lk) == 0:
			miss.append(str(lk.name))
		for other: Node3D in L:
			if other != lk and _drawn(other) > 0 and SiteGate.distance(other, (other.get_parent() as Node3D).transform.affine_inverse() * _centre(lk)) > H:
				leak.append("%s at %s" % [str(other.name), str(lk.name)])
	ok("with the camera at a station, its pieces are drawn", miss.is_empty(), ", ".join(miss))
	ok("  negative: and no station past HIDE is", leak.is_empty(), ", ".join(leak.slice(0, 4)))
	print("  gate: ", scene.get("gate_stats"))
