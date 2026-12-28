extends SceneTree
## WHO GROWS THE GRASS AT ONE'S FEET, AND WHERE THE GROUND THERE IS HELD LEVEL (krator/near_ground.gd open_ground, grass_share; krator/biome_testbed_grass.gd
## near_by). On a town's lawn the near ground stands back, and the meadow's sward has to stand there up to one's feet; past it the near ground's own grass
## stands and the sward leaves its near ring out; between the two the one gives way to the other. A station's square is open country but for what lies flat
## in it (a floor, a pool), a town's is past its own ground (its lots, ways and fields), for the strewn rocks too: in a station's square the land's loose
## stones lie, and none of its standing rock. Each with its negative.
##   python tools/harness.py lock --lane auto -- <godot> --headless --path godot --script res://tests/xanadu_near_holds_test.gd
## Needs godot/data/xanadu-drawn (openworld/xanadu-sphere/tools/bake_drawn_ground.py).

const Region := preload("res://krator/xa_region_ground.gd")
const NearGround := preload("res://krator/near_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const Sward := preload("res://krator/biome_testbed_grass.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const HILL := Vector2(-238929.0, -61045.0)      # a meadow on Xanadu's own hillside, the drawn world's metres

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	var region: RefCounted = Region.new()
	var anchor := Node3D.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	var off: Vector2 = region.get("off")
	var at: Vector2 = region.call("sphere_to_scene", HILL.x, HILL.y)
	at = (at / 16.0).floor() * 16.0
	_sward(region, off, at)
	_stations(region, off, at)
	_stones(region, off)
	_towns(region, at)
	anchor.free()
	print("near holds: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)


# the feet of a ring's blades in some cells round a place, the scene's metres
func _feet(smp: RefCounted, by: Object, li: int, at: Vector2, r: int) -> Array[Vector2]:
	var ctx: Dictionary = Sward._make_ctx(smp)
	ctx["near_elsewhere"] = by != null
	ctx["near_by"] = by
	var C: float = Sward.L_CELL[li]
	var out: Array[Vector2] = []
	for j in range(-r, r):
		for i in range(-r, r):
			var cx := floori(at.x / C) + i
			var cz := floori(at.y / C) + j
			var buf: PackedFloat32Array = (Sward._build_cell(smp, ctx, li, cx, cz) as Dictionary)[Sward.L_NAME[li]]
			var o := Vector2(floorf(float(cx) * C / Sward.BLOCK), floorf(float(cz) * C / Sward.BLOCK)) * Sward.BLOCK
			for k in buf.size() / 16:
				out.append(o + Vector2(buf[k * 16 + 3], buf[k * 16 + 11]))
	return out


func _sward(region: RefCounted, off: Vector2, at: Vector2) -> void:
	var town := Rect2(at - Vector2(24.0, 24.0), Vector2(48.0, 48.0))
	var near := NearGround.new()
	near.hold(region, {"keep_rects": [town], "keep_discs": []})
	var smp: RefCounted = (load("res://xanadu/xa_sampler.gd") as GDScript).new(region)
	smp.set("lie", BiomeLie.make(off))
	var alone := _feet(smp, null, 0, at, 4)
	var both := _feet(smp, near, 0, at, 4)
	var lawn := func(p: Vector2) -> bool: return town.has_point(p)
	var past := func(p: Vector2) -> bool: return not town.grow(14.5).has_point(p)
	var edge := func(p: Vector2) -> bool: return town.grow(13.0).has_point(p) and not town.grow(9.0).has_point(p)
	var a := alone.filter(lawn).size()
	ok("on a town's lawn the sward stands up to one's feet, every blade as it did", a > 400 and both.filter(lawn) == alone.filter(lawn), "%d blades on 48 m square, %d of them now" % [a, both.filter(lawn).size()])
	ok("past the town it has none there: the near ground's own grass does", both.filter(past).is_empty(), "%d" % both.filter(past).size())
	ok("  negative: alone it grows there too", alone.filter(past).size() > 400, "%d" % alone.filter(past).size())
	var e := float(both.filter(edge).size()) / maxf(alone.filter(edge).size(), 1.0)
	ok("between the two the one gives way to the other", e > 0.05 and e < 0.75, "%.0f%% of its blades from 9 to 13 m past the town" % (100.0 * e))
	var plumes := _feet(smp, near, 3, at, 4)
	ok("the seed plumes the same", not plumes.filter(lawn).is_empty() and plumes.filter(past).is_empty(), "%d on the lawn" % plumes.filter(lawn).size())
	# what the sward asks for as one stands there, and out in the open
	var s := Sward.new()
	var rings := func(by: Object, p: Vector2) -> Dictionary:
		s.near_elsewhere = true
		s.near_by = by
		s.set("_ctx", {"base_dens": 0.85, "plume_on": true})
		s.call("_plan", Vector3(p.x, 0.0, p.y))
		var of := {}
		for q: Array in s.get("_pending"):
			var k: Vector3i = q[1]
			of[k.x] = int(of.get(k.x, 0)) + 1
		return of
	var in_town: Dictionary = rings.call(near, at)
	var open: Dictionary = rings.call(near, at + Vector2(400.0, 0.0))
	var bare: Dictionary = rings.call(null, at)
	ok("it plans its near ring for the lawn alone", int(in_town.get(0, 0)) >= 16 and int(in_town.get(0, 0)) < 40, "%d cells" % int(in_town.get(0, 0)))
	ok("and out in the open none: it costs nothing there", not open.has(0) and not open.has(3) and open.has(1), str(open))
	ok("  negative: --bare-lawns, and nobody grows any on the lawn", not bare.has(0) and bare.has(1), str(bare))
	# a switch thrown and thrown back between two steps leaves it as it was, and one that stays thrown is taken up
	s.sampler = smp
	s.near_by = near
	s.call("_check_ctx")
	var of := func() -> Array: return [(s.get("_ctx") as Dictionary).size(), int(s.get("_gen"))]
	var was: Array = of.call()
	s.near_by = null
	s.near_by = near
	s.call("_check_ctx")
	var back: Array = of.call()
	s.near_by = null
	s.call("_check_ctx")
	var off_: Array = of.call()
	ok("a switch thrown and thrown back leaves the meadow as it was", int(was[0]) > 5 and back == was, "%s, then %s" % [str(was), str(back)])
	ok("  negative: one that stays thrown is taken up, every cell again", int(off_[0]) == int(was[0]) and int(off_[1]) == int(was[1]) + 1, str(off_))
	s.free()
	near.free()


func _stations(region: RefCounted, off: Vector2, at: Vector2) -> void:
	# two stations beside each other, 300 m square: the one was looked at and has a deck and a pool, the other was not
	var a := Rect2(at, Vector2(300.0, 300.0))
	var b := Rect2(at + Vector2(400.0, 0.0), Vector2(300.0, 300.0))
	var deck := Vector4(at.x + 80.0, at.y + 80.0, at.x + 88.0, at.y + 92.0)
	var pool := at + Vector2(200.0, 200.0)
	var level := float(region.call("height_at", pool.x, pool.y))
	var path := "user://near_holds_test.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"solids": [], "waters": [[pool.x + off.x - 12.0, pool.y + off.y - 12.0, pool.x + off.x + 12.0, pool.y + off.y + 12.0, level]],
		"looks": [[at.x + off.x + 90.0, at.y + off.y + 90.0, at.x + off.x + 200.0, at.y + off.y + 200.0, "a"]],
		"floors": [[deck.x + off.x, deck.y + off.y, deck.z + off.x, deck.w + off.y]]}))
	f.close()
	var ko := NearGround.open_ground({"keep_rects": [], "keep_discs": []}, [a, b], path, off)
	ok("a station that was looked at is open, one that was not is held whole", ko["squares"] == [a] and ko["keep_rects"] == [b], str(ko["keep_rects"]))
	var near := NearGround.new()
	near.hold(region, ko)
	var share := func(p: Vector2) -> float: return near.grass_share(roundi(p.x / 4.0), roundi(p.y / 4.0), 1)[0]
	ok("in its square the ground has its grass and its lumps", share.call(at + Vector2(40.0, 40.0)) == 1.0 and share.call(at + Vector2(2.0, 2.0)) == 1.0)
	ok("  negative: in the other's it has none", share.call(b.get_center()) == 0.0 and share.call(b.position + Vector2(-4.0, 100.0)) == 0.0)
	var on := true
	var round := true
	for i in 3:
		for j in 4:
			on = on and share.call(Vector2(deck.x, deck.y) + Vector2(i, j) * 4.0) == 0.0
	for p: Vector2 in [Vector2(-4.0, 0.0), Vector2(12.0, 4.0), Vector2(4.0, -4.0), Vector2(0.0, 16.0)]:
		round = round and share.call(Vector2(deck.x, deck.y) + p) == 1.0
	ok("nothing of it comes up through a deck", on)
	ok("  negative: a step past the deck it does", round)
	var wet := 0
	var dry := 0
	var wrong := 0
	for j in range(-2, 3):
		for i in range(-2, 3):
			var p := ((pool / 4.0).round() + Vector2(i, j)) * 4.0
			var under := float(region.call("height_at", p.x, p.y)) < level + NearGround.WET
			wet += int(under)
			dry += int(not under)
			wrong += int((share.call(p) == 0.0) != under)
	ok("nor in a pool, and on its bank it does again", wet > 0 and dry > 0 and wrong == 0, "%d posts under it, %d over" % [wet, dry])
	ok("in the bulk as one by one", _bulk(near, deck))
	near.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# the land's loose stones in a real station: the High Rift's crystal gjar, 640 m a side, some 290 floors and blocks and a pool in it
func _stones(region: RefCounted, off: Vector2) -> void:
	var solids := "res://data/xanadu-sphere/solids.json"
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(solids))
	var l: Array = (d["looks"] as Array).filter(func(q: Array) -> bool: return str(q[4]).ends_with("OH_highrift_gjar"))[0]
	var sq := Rect2(float(l[0]) - off.x, float(l[1]) - off.y, float(l[2]) - float(l[0]), float(l[3]) - float(l[1]))
	var ko := NearGround.open_ground({"keep_rects": [], "keep_discs": []}, [sq], solids, off)
	var opt := {"slope_shift": 0.15, "lie": BiomeLie.make(off), "own": Cat.own(), "packs": false}
	var ctx := Scatter.make_ctx(7, ko.merged(opt))
	var things: Array = []
	for k: String in ["floors", "solids"]:
		for b: Array in d[k]:
			var q := Rect2(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))
			if q.intersects(sq):
				things.append(q)
	# [the stones in its square, those of them on a thing of its own]
	var lie := func(c: Dictionary) -> Array:
		var n := [0, 0]
		for j in range(floori(sq.position.y / 64.0), floori(sq.end.y / 64.0) + 1):
			for i in range(floori(sq.position.x / 64.0), floori(sq.end.x / 64.0) + 1):
				for r: Dictionary in Scatter.plan_cell(region, "near", i, j, c):
					var o := (r["xf"] as Transform3D).origin
					if sq.has_point(Vector2(o.x, o.z)):
						n[0] += 1
						n[1] += int(things.any(func(q: Rect2) -> bool: return q.grow(0.7 * float(r["r"])).has_point(Vector2(o.x, o.z))))
		return n
	var now: Array = lie.call(ctx)
	var blind: Array = lie.call(Scatter.make_ctx(7, ko.merged({"floors": {}}, true).merged(opt)))
	var shut: Array = lie.call(Scatter.make_ctx(7, {"keep_rects": [sq]}.merged(opt)))
	ok("the land's loose stones lie in a station's square, and none on its floors and blocks", int(now[0]) > 300 and int(now[1]) == 0, "%d stones, %d of them on one of its %d things" % [now[0], now[1], things.size()])
	ok("  negative: not told of them, some lie on them", int(blind[1]) > 5, "%d of %d" % [blind[1], blind[0]])
	ok("  negative: kept out of the square, there is not one", int(shut[0]) == 0)
	var spot := Vector2.INF
	for k in 400:
		var p := sq.position + Vector2((k % 20) + 0.5, (k / 20) + 0.5) * sq.size / 20.0
		if not Scatter.kept_out(p.x, p.y, 1.0, ctx, "field"):
			spot = p
			break
	ok("nor any of the land's standing rock, which is its builder's to place", spot != Vector2.INF and not Scatter.kept_out(spot.x, spot.y, 1.0, ctx, "lone")
		and ["crag", "ledge", "outcrop", "talus", ""].all(func(c: String) -> bool: return Scatter.kept_out(spot.x, spot.y, 1.0, ctx, c)))
	var pool: Array = (ko["waters"] as Array).filter(func(w: Array) -> bool: return sq.intersects(w[0] as Rect2))[0]
	var free := ctx.duplicate()
	free["floors"] = {}
	var mid := (pool[0] as Rect2).intersection(sq).get_center()
	ok("none in its pool, and on the ground over it they may lie", Scatter.kept_out(mid.x, mid.y, 0.5, free, "field", float(pool[1]) - 0.4) and not Scatter.kept_out(mid.x, mid.y, 0.5, free, "field", float(pool[1]) + 0.4))


# a village of one house in a square 800 m a side, as krator/xa_region_ground.gd town_cuts has it, and a circle round it; and a circle where no town is
func _towns(region: RefCounted, at: Vector2) -> void:
	var n := 41
	var flat := PackedFloat32Array()
	flat.resize(n * n)
	var cut := {"key": "t", "pin": at, "rot": 0.3, "c0": 0.0, "c1": 0.0, "level": 0.0, "grid": flat, "gn": n, "gcell": 20.0, "ghalf": 400.0, "mn": n,
		"mask": XsLakeMount._cut_mask({"lots": [{"x": 0.0, "z": 0.0, "w": 14.0, "d": 10.0, "ry": 0.0}], "ways": []}, 400.0, n),
		"box": Rect2(at - Vector2(400.0, 400.0), Vector2(800.0, 800.0))}
	var far := at + Vector2(3000.0, 0.0)
	var ko := NearGround.open_ground({"keep_rects": [], "keep_discs": [[at.x, at.y, 500.0], [far.x, far.y, 500.0]]}, [], "", Vector2.ZERO, [cut])
	ok("a town's circle goes where its own ground is known, another's stays", (ko["keep_discs"] as Array) == [[far.x, far.y, 500.0]] and (ko["keep_rects"] as Array).is_empty(), str(ko["keep_discs"]))
	var field := cut.duplicate()
	field["box"] = Rect2(at - Vector2(160.0, 220.0), Vector2(320.0, 440.0))
	var by_field := NearGround.open_ground({"keep_rects": [], "keep_discs": [[at.x, at.y, 1380.0]]}, [], "", Vector2.ZERO, [field])
	ok("  negative: a town of which only a field's own ground is known keeps its circle", (by_field["keep_discs"] as Array).size() == 1 and (by_field["cuts"] as Array).size() == 1)
	var near := NearGround.new()
	near.hold(region, ko)
	var old := NearGround.new()
	old.hold(region, {"keep_rects": [cut["box"]], "keep_discs": []})
	var share := func(g: NearGround, d: float) -> float:
		var p := at + Vector2(d, 0.0)
		return g.grass_share(roundi(p.x / 4.0), roundi(p.y / 4.0), 1)[0]
	ok("round its house the ground is held level, a stone's throw past it it is the country's", share.call(near, 0.0) == 0.0 and share.call(near, 40.0) == 0.0 and share.call(near, 110.0) == 1.0,
		"%.2f at 0 m, %.2f at 40, %.2f at 75, %.2f at 110" % [share.call(near, 0.0), share.call(near, 40.0), share.call(near, 75.0), share.call(near, 110.0)])
	ok("  negative: held by its square it had none 380 m off", share.call(old, 380.0) == 0.0 and share.call(near, 380.0) == 1.0)
	var fine := true
	for k in 60:
		var p := at + Vector2(k * 7.0, k * 2.0)
		var h := float(region.call("height_at", p.x, p.y))
		fine = fine and absf((XsLakeMount.cut_h(cut, p.x, p.y, h) - h) + h * XsLakeMount.cut_w(cut, p.x, p.y)) < 1e-2 * maxf(absf(h), 1.0)
	ok("and its weight is the one the land was cut by", fine)
	var strewn := Scatter.make_ctx(1, ko)
	var held := Scatter.make_ctx(1, {"keep_rects": [cut["box"]]})
	ok("no rock is strewn round its house, and past its ground the country's are", Scatter.kept_out(at.x + 40.0, at.y, 2.0, strewn) and not Scatter.kept_out(at.x + 300.0, at.y, 2.0, strewn))
	ok("  negative: kept out of its square there were none 300 m off", Scatter.kept_out(at.x + 300.0, at.y, 2.0, held))
	near.free()
	old.free()


func _bulk(near: NearGround, deck: Vector4) -> bool:
	var i0 := roundi(deck.x / 4.0) - 3
	var j0 := roundi(deck.y / 4.0) - 3
	var all := near.grass_share(i0, j0, 9)
	for j in 9:
		for i in 9:
			if absf(all[j * 9 + i] - near.grass_share(i0 + i, j0 + j, 1)[0]) > 1e-6:
				return false
	return not near.ours(Rect2(deck.x, deck.y, 4.0, 4.0)) and near.ours(Rect2(deck.x - 40.0, deck.y - 40.0, 16.0, 16.0))
