extends SceneTree
## Searching the wreckage: what the pieces hold, and a walker who finds one, searches it, takes from it and comes back to it.
##   godot --headless --fixed-fps 60 --path godot -s res://tests/kyrene_salvage_test.gd      Each check with a negative that must fail.

const Salvage := preload("res://kyrene_fall/kf_salvage.gd")
const Scrap := preload("res://kyrene_fall/kf_scrap.gd")
const KItems := preload("res://krator/items/kitems.gd")

var bad := 0
var s: Node3D
var f: CharacterBody3D
var sc: CanvasLayer


func ok(what: String, good: bool, neg: bool) -> void:
	bad += 0 if good and not neg else 1
	print("%s %s%s" % ["ok  " if good and not neg else "FAIL", what, " (and its negative passes too)" if good and neg else ""])


func _init() -> void:
	_data()
	s = load("res://kyrene_fall/kf_sites.tscn").instantiate()
	s.site = "trail-slabs"
	root.add_child(s)
	await process_frame
	await s.walk(0.0, 0.0, 10.0, 0.0)
	f = s._foot
	sc = f.scavenge
	await _walked()
	print("KYRENE SALVAGE: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(0 if bad == 0 else 1)


# ---- the data ----

func _kg(l: Array) -> float:
	return l.reduce(func(a: float, g: Dictionary) -> float: return a + g.n * KItems.kg(g.id), 0.0)


func _data() -> void:
	var a := Salvage.new()
	var all := func(kinds: Array) -> bool: return kinds.all(func(k: String) -> bool: return Salvage.HOLDS.has(k))
	ok("every kind of wreckage has something to hold, and no sand or stone", all.call(Scrap.BIG + Scrap.SMALL), all.call(["drift"]) or all.call(["stone"]))
	ok("every good weighs what the goods map says", Salvage.GOODS.keys().all(func(id: String) -> bool: return KItems.kg(id) > 0.0 and not KItems.get_item(id).has("unknown")), not KItems.get_item("no-such-good").has("unknown"))
	var got := {}
	var over := 0
	var none := 0
	var n := 0
	var same := true
	var moved := 0
	var cut := [0, 0, 0]
	for kind: String in Scrap.BIG + Scrap.SMALL:
		for i in 300:
			var d: float = 9.0 + i % 40 if kind in Scrap.BIG else 0.9 + (i % 60) * 0.1
			var q := [kind, Transform3D.IDENTITY, d, Vector2(i * 31.7, i * 17.3)]
			var k := Salvage.key("x", q, 0)
			var l := Salvage.find(k, q)
			n += 1
			none += 1 if l.is_empty() else 0
			over += 1 if _kg(l) > Salvage.most(d) + 0.001 else 0
			same = same and l == Salvage.find(k, q)
			moved += 0 if l == Salvage.find(Salvage.key("x", q, 1), q) else 1
			for g: Dictionary in l:
				got[g.id] = got.get(g.id, 0) + g.n
			for m in 3:
				cut[m] += 1 if Salvage.stripped(k, [0.0, 0.5, 1.0][m]) else 0
	ok("the same side always holds the same, and another side something else", same, moved < n / 3)
	ok("no side gives more than the piece could hold", over == 0, 2.0 * 12.0 <= Salvage.most(0.9))
	ok("a search in %.1f finds nothing; every good turns up somewhere, but processor cores only inside the wreck" % (float(n) / none), none > n / 20 and none < n / 2 and Salvage.GOODS.keys().all(func(id: String) -> bool: return got.has(id) == (id != "processor-cores")), got.has("mounts"))
	print("     %d sides: %s" % [n, got])
	ok("the nearer a town the more was stripped before (%d, %d, %d of %d)" % [cut[0], cut[1], cut[2], n], cut[0] == 0 and cut[1] > n * 0.3 and cut[2] > n * 0.65 and cut[2] < n, cut[2] <= cut[1])
	# --- taking: nothing made, nothing lost, and no more than can be carried
	var q := ["hull", Transform3D.IDENTITY, 30.0, Vector2.ZERO]
	var sum := 0.0
	for i in 40:
		var k := Salvage.key("y%d" % i, q, 0)
		sum += _kg(Salvage.find(k, q))
		a.take(a.search(k, q))
	var lies := 0.0
	for k: String in a.sides:
		lies += a.sides[k].gross_kg()
	ok("what was found is either carried or still lies there (%.0f = %.0f + %.0f kg)" % [sum, a.inv.gross_kg(), lies], absf(sum - a.inv.gross_kg() - lies) < 0.01, absf(sum - a.inv.gross_kg()) < 0.01)
	ok("the load stops at a full pace", a.inv.load_kg() <= a.inv.cap_kg() and a.inv.speed() == 1.0 and lies > 0.0, sum <= a.inv.cap_kg())
	var b := Salvage.new()
	var fresh: bool = b.to_dict().hash() == a.to_dict().hash()
	b.from_dict(JSON.parse_string(JSON.stringify(a.to_dict())))
	ok("it is saved and read back", JSON.stringify(b.to_dict()) == JSON.stringify(a.to_dict()), fresh)


# ---- on foot ----

func _frames(n: int) -> void:
	for k in n:
		await physics_frame


func _press() -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.physical_keycode = KEY_E
	e.pressed = true
	sc._input(e)


## stand the walker at the piece, on the ground beside it, looking at it: is there an offer
func _beside(q: Array, a: float) -> bool:
	for m in 12:
		var w: Vector2 = q[3] + Vector2.from_angle(a) * q[2] * (0.75 - 0.05 * m)
		if sc.at.is_empty() and not sc.there.visible:
			f.start(s, w, q[3] - w)
			s.field.stand(w, true)
			await _frames(12)
			var c: Dictionary = sc.picker.pick(sc._ctx())
			if c.get("kind", "") == "search" and str(c.prompt).ends_with(Salvage.HOLDS[q[0]][0]):
				return true
	return false


func _walked() -> void:
	# --- a piece with something in it on the side we come from
	var q := []
	var a := 0.0
	var e := Vector2(f.position.x, f.position.z)
	for t: Array in s.field.gather(e).filter(func(x: Array) -> bool: return Salvage.holds(x) and x[2] > 12.0 and x[2] < 30.0 and x[3].distance_to(e) < 1500.0):
		for m in 8:
			var w: Vector2 = t[3] + Vector2.from_angle(TAU * (m + 0.5) / 8.0) * t[2]
			if not Salvage.find(Salvage.key(s.site, t, Salvage.side(t, w)), t).is_empty():
				s.field.unstand()
				s.field.now(w, true)
				if await _beside(t, TAU * (m + 0.5) / 8.0):
					q = t
					a = TAU * (m + 0.5) / 8.0
					break
		if not q.is_empty():
			break
	ok("a piece within reach can be searched", not q.is_empty(), false)
	if q.is_empty():
		return
	print("     %s" % sc.picker.last.prompt, " · ", sc.picker.last.sub)
	var by := f.position
	# --- only what one faces: a small piece before one and behind one
	var small := ["cable", Transform3D.IDENTITY, 1.5, Vector2(by.x, by.z) + Vector2(-sin(f.yaw), -cos(f.yaw)) * 1.2]
	var back := ["cable", Transform3D.IDENTITY, 1.5, Vector2(by.x, by.z) * 2.0 - small[3]]
	ok("it offers what one faces, not what is behind", not sc._offer(small, sc._ctx(), false).is_empty(), not sc._offer(back, sc._ctx(), false).is_empty())
	# --- walking off stops it; standing still finishes it
	_press()
	await _frames(20)
	var on: bool = not sc.at.is_empty()
	f.position += Vector3(1.5, 0, 0)
	await _frames(3)
	ok("the key starts a search and walking off stops it", on and sc.at.is_empty() and sc.salvage.sides.is_empty(), false)
	f.position = by
	f.velocity = Vector3.ZERO
	await _frames(12)
	_press()
	await _frames(int(Salvage.takes(q) * 60.0) - 30)
	var early: bool = sc.there.visible
	await _frames(60)
	ok("it takes %.1f s and shows what lies there" % Salvage.takes(q), sc.there.visible and sc.mine.visible and sc.salvage.sides.size() == 1, early)
	var k: String = sc.salvage.sides.keys()[0]
	var held := _kg(Salvage.find(k, q))
	var was: float = sc.salvage.inv.gross_kg()
	_press()
	await _frames(12)
	ok("the key takes it (%.1f kg)" % sc.salvage.inv.gross_kg(), absf(sc.salvage.inv.gross_kg() - held) < 0.01 and not sc.there.visible, was > 0.0)
	var c: Dictionary = sc.picker.pick(sc._ctx())
	ok("that side offers nothing more", c.get("kind", "") in ["", "spent"] or not str(c.prompt).ends_with(Salvage.HOLDS[q[0]][0]), c.get("kind", "") == "left")
	# --- gone and come back
	s.field.unstand()
	s.field.now(q[3] + Vector2(3000, 0), true)
	f.start(s, q[3] + Vector2(3000, 0), Vector2(1, 0))
	await _frames(12)
	s.field.now(q[3], true)
	ok("nor when one has been away and come back", not (await _again(q, by)), false)
	sc.salvage.sides.clear()
	ok("    (forgotten, it would offer it again)", await _again(q, by), false)
	# --- a heavy load slows
	var pace: float = await _pace(q)
	sc.salvage.inv.add("servomotors", 9)
	var slow: float = await _pace(q)
	ok("a load past one's strength slows the walk (%.1f to %.1f m/s under %.0f kg)" % [pace, slow, sc.salvage.inv.load_kg()], slow < pace * 0.95 and pace > 4.5, slow < 1.0)


func _again(q: Array, by: Vector3) -> bool:
	f.start(s, Vector2(by.x, by.z), q[3] - Vector2(by.x, by.z))
	s.field.stand(Vector2(by.x, by.z), true)
	f.position = by
	await _frames(12)
	var c: Dictionary = sc.picker.pick(sc._ctx())
	return c.get("kind", "") == "search" and str(c.prompt).ends_with(Salvage.HOLDS[q[0]][0])


func _pace(q: Array) -> float:
	var w: Vector2 = s.field.open(q[3] + Vector2(q[2] * 2.0, 0))
	f.start(s, w, Vector2(1, 0))
	s.field.stand(w, true)
	await _frames(20)
	f.go = PackedVector2Array([w + Vector2(60, 0)])
	var best := 0.0
	for k in 60:
		await physics_frame
		best = maxf(best, Vector2(f.velocity.x, f.velocity.z).length())
	f.go = PackedVector2Array()
	return best
