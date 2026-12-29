extends SceneTree
## The rocks' station keep-outs in the drawn Xanadu world (xanadu_open.gd station_keep_rects): every look a station builder
## registered with xanadu/xa_site_gate.gd gives its box in the anchor's frame, through its root's and its own transforms.
## Checks, with negatives: a box under a moved and turned root and look lands where its corners do; a look without a
## gate_box and a node that is not a Node3D give nothing; a point inside the box is kept out by the scatter, one outside is not.
##   godot --headless --path godot -s res://tests/third_party/xanadu_rock_keepouts_test.gd

const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")

var fails: Array = []


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func _initialize() -> void:
	# (loaded now: its weather names the Atmos autoload, and a script given with -s is compiled before the autoloads are there)
	var xa_open: GDScript = load("res://xanadu_open.gd")
	var anchor := Node3D.new()
	var root := Node3D.new()
	root.position = Vector3(1000.0, 0.0, -500.0)
	anchor.add_child(root)
	var look := Node3D.new()
	look.position = Vector3(200.0, 30.0, 100.0)
	look.rotation.y = PI * 0.5
	root.add_child(look)
	SiteGate.register(look, Vector4(-100.0, -50.0, 100.0, 50.0))
	var plain := Node3D.new()
	root.add_child(plain)
	root.add_child(Node.new())
	var R: Array = xa_open.call("station_keep_rects", anchor)
	check(R.size() == 1, "%d rects (one registered look)" % R.size())
	if R.size() == 1:
		var r: Rect2 = R[0]
		# turned a quarter, the 200 x 100 box is 100 x 200 round (1200, -400), grown 12 m
		var want := Rect2(1200.0 - 50.0, -400.0 - 100.0, 100.0, 200.0).grow(12.0)
		check(r.position.distance_to(want.position) < 0.01 and r.size.distance_to(want.size) < 0.01, "the rect %s, want %s" % [r, want])
		var ctx := Scatter.make_ctx(1, {"keep_rects": R})
		check(Scatter.kept_out(1200.0, -560.0, 0.0, ctx) == false, "a point past the turned box's end was kept out")
		check(Scatter.kept_out(1200.0, -495.0, 0.0, ctx), "a point inside the turned box was not kept out")
		# negative: the box unturned would have kept the first point out and missed nothing else: the turn matters
		var unturned := Rect2(1200.0 - 100.0, -400.0 - 50.0, 200.0, 100.0).grow(12.0)
		check(not unturned.has_point(Vector2(1200.0, -495.0)), "NEGATIVE did not fail: the unturned box holds the inside point")
	check((xa_open.call("station_keep_rects", Node3D.new()) as Array).is_empty(), "an empty anchor gave rects")
	anchor.free()
	if fails.is_empty():
		print("XANADU ROCK KEEPOUTS PASS")
	else:
		for f: String in fails:
			print("  FAIL: ", f)
		print("XANADU ROCK KEEPOUTS FAIL (%d)" % fails.size())
	quit(0 if fails.is_empty() else 1)
