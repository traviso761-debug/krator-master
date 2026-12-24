extends SceneTree
# A build's own folds (tools/hero_cloth/regrade.py, data/hero/char/folds/, krator/hero/hero_fit.gd), without a renderer.
#   python tools/harness.py lock --lane auto --stall 60 --desc hero -- godot --headless --path godot --script res://tests/hero/hero_folds_test.gd
#   and once more with  -- --no-folds  (the switch: every build must then wear the first man's folds, refitted)
# Each file: its name is the one the game looks for; the clothes come to rest where the tool found them, and not without it; it is
# worn, and he walks and runs in it. What must not be taken for his: another build's file, one made with other clothes, a spoilt one.

const HeroChar := preload("res://krator/hero/hero_char.gd")
const Fit := preload("res://krator/hero/hero_fit.gd")
const Pack := preload("res://krator/hero/hero_pack.gd")
const DT := 1.0 / 60.0

var bad := 0


func ok(what: String, good: bool, said := "") -> void:
	print("%s %s%s" % ["ok  " if good else "FAIL", what, "  (" + said + ")" if said != "" else ""])
	if not good:
		bad += 1


# where a point comes to rest at one row of a gait: average and shapes by their amounts, then the refit's matrix on it
static func at(p: RefCounted, m: PackedVector4Array, n: String, gait: String, row: int, i: int, read: Dictionary) -> Vector3:
	var k := int(p.head["cloth"][n]["k"])
	for what: String in [".mean", ".a." + gait]:
		if not read.has(n + what):
			read[n + what] = p.floats(n + what)
	if not read.has(n + ".shapes"):
		read[n + ".shapes"] = p.raw(n + ".shapes")
	var mean: PackedFloat32Array = read[n + ".mean"]
	var a: PackedFloat32Array = read[n + ".a." + gait]
	var s: PackedByteArray = read[n + ".shapes"]
	var x := Vector3(mean[i * 12], mean[i * 12 + 1], mean[i * 12 + 2])
	for j in k:
		var b := (i * k + j) * 24
		x += a[row * k + j] * Vector3(s.decode_half(b), s.decode_half(b + 2), s.decode_half(b + 4))
	var q := Vector4(x.x, x.y, x.z, 1.0)
	return Vector3(m[i * 3].dot(q), m[i * 3 + 1].dot(q), m[i * 3 + 2].dot(q))


# the farthest of the tool's points from where it put them, with this pack's clothes on this build
static func off(p: RefCounted, f: RefCounted, check: Array) -> float:
	var read := {}
	var far := 0.0
	for c: Dictionary in check:
		var m: PackedVector4Array = f.cloth(c["cloth"])
		for q: Array in c["at"]:
			far = maxf(far, at(p, m, c["cloth"], c["gait"], int(c["row"]), int(q[0]), read).distance_to(Vector3(q[1], q[2], q[3])))
	return far


# he stands, walks, runs and stops; the largest amount any garment is given, against the most its tables hold, and what a frame of it costs
func worn(h: Node3D) -> Dictionary:
	var out := {"nan": false, "over": 0.0, "moves": 0.0, "ms": 0.0}
	var was := {}
	var spent := PackedInt64Array()
	for p: Array in [[0.5, 0.0], [1.5, 1.4], [1.5, 4.0], [0.5, 0.0]]:
		for i in int(p[0] / DT):
			h.position.z += p[1] * h.metre * DT
			var t := Time.get_ticks_usec()
			h.drive(DT, Vector3(0, 0, p[1] * h.metre), 0.0)
			spent.append(Time.get_ticks_usec() - t)
			for g in h.garments:
				for j in g.k:
					var a: float = g.amt[j]
					out["nan"] = out["nan"] or not is_finite(a)
					var room: float = maxf(g.hi[j] - g.lo[j], 1e-6)
					out["over"] = maxf(out["over"], maxf(a - g.hi[j], g.lo[j] - a) / room)
				if was.has(g.name):
					out["moves"] = maxf(out["moves"], absf(g.amt[g.k - 1] - was[g.name]))
				was[g.name] = g.amt[g.k - 1]
	spent.sort()
	out["ms"] = spent[spent.size() / 2] / 1000.0
	return out


func _initialize() -> void:
	await process_frame
	var off_now := OS.get_cmdline_user_args().has("--no-folds")
	var hero: RefCounted = Pack.open("res://data/hero/char/hero.bin")
	var heavy := {"body": "mpfb_male", "morph": {"weight": 1.0, "height": 1.0}}
	# ---- names
	ok("a build is named by what its clothes feel, in one order", Fit.name_of(heavy) == "mpfb_male, weight 100, height 100", Fit.name_of(heavy))
	ok("to the hundredth, up or down", Fit.name_of({"morph": {"weight": 0.254999, "height": -0.255, "muscle": 0.004}}) == "mpfb_male, weight 25, height -25", Fit.name_of({"morph": {"weight": 0.254999, "height": -0.255, "muscle": 0.004}}))
	ok("not by its nose", Fit.name_of({"body": "mpfb_male", "morph": {"nose-width": 1.0, "weight": 1.0, "height": 1.0}}) == Fit.name_of(heavy))
	ok("but by its ancestry", Fit.name_of({"body": "mpfb_female", "ancestry": {"asian": 1.0, "caucasian": 3.0}}) == "mpfb_female, african 0, asian 25, caucasian 75", Fit.name_of({"body": "mpfb_female", "ancestry": {"asian": 1.0, "caucasian": 3.0}}))
	# ---- the files
	var files := Array(DirAccess.get_files_at(Fit.FOLDS)).filter(func(x: String) -> bool: return x.ends_with(".bin"))
	ok("there are folds to try", not files.is_empty(), "%d files" % files.size())
	var packs: Array[RefCounted] = []
	for x: String in files:
		var p: RefCounted = Pack.open(Fit.FOLDS + x)
		if p == null:
			ok("%s can be read" % x, false)
			continue
		packs.append(p)
		var rec: Dictionary = p.head["rec"]
		var n: String = p.head["build"]
		ok("%s: the game finds it by the build" % n, Fit.file_of(Fit.name_of(rec)) == Fit.FOLDS + x and Fit.name_of(rec) == n)
		var f: RefCounted = Fit.of(rec, hero)
		var own: RefCounted = f.folds(hero)
		ok("%s: and takes it" % n, own != null)
		if own == null:
			continue
		var a := off(own, f, p.head["check"])
		var b := off(hero, f, p.head["check"])
		ok("%s: the clothes come to rest where the tool found them" % n, a < 0.0010, "%.2f mm off at the most" % (a * 1000.0))
		ok("%s: which the first man's folds do not" % n, b > 0.010, "%.0f mm" % (b * 1000.0))
		var h: Node3D = HeroChar.new()
		root.add_child(h)
		if not h.build({"land": true, "body": rec}):
			ok("%s is built" % n, false)
			continue
		var more := 0
		for g in h.garments:
			more += g.k - int(hero.head["cloth"][g.name]["k"])
		if off_now:
			ok("%s: with --no-folds it wears his, refitted" % n, more == 0, "%d shapes more" % more)
		else:
			ok("%s: it wears them" % n, more > 0, "%d shapes more" % more)
		var w := worn(h)
		ok("%s: walking and running, every amount is a number near what its tables hold" % n, not w["nan"] and w["over"] < 1.5 and w["moves"] > 0.0, "%.2f of its range past it; a frame of drive %.2f ms here, half of them under" % [w["over"], w["ms"]])
		h.free()
	# ---- the player characters
	var roster: GDScript = load("res://tools/hero_cloth/roster.gd")
	var without: Array[String] = []
	var ids: PackedStringArray = roster.call("ids")
	for id in ids:
		if not FileAccess.file_exists(Fit.file_of(Fit.name_of(roster.call("record", id)))):
			without.append(id)
	ok("every recruitable character has folds of their own", ids.size() > 0 and without.is_empty(), "%d of them; without: %s" % [ids.size(), without])
	ok("a build with a slider moved has none", not FileAccess.file_exists(Fit.file_of(Fit.name_of(_moved(roster.call("record", ids[0]))))))
	# ---- what must be left alone
	var none: RefCounted = Fit.of({"body": "mpfb_male", "morph": {"weight": 0.37}}, hero)
	none.cloth("tunica")                   # its workers have done before the end of the test
	ok("a build nobody made folds for keeps the refit", none.folds(hero) == null)
	if not files.is_empty() and not packs.is_empty():
		ok("another build's file is not taken for this one's", none.folds(hero, Fit.FOLDS + files[0]) == null)
		var p: RefCounted = packs[0]
		var same: RefCounted = Fit.of(p.head["rec"], hero)
		same.cloth("tunica")
		ok("its own is, wherever it lies", _spoilt(p, "same", func(_h: Dictionary) -> void: pass, same, hero) != null)
		ok("nor one made when the clothes had other points", _spoilt(p, "points", func(h: Dictionary) -> void: h["cloth"]["tunica"]["n"] = int(h["cloth"]["tunica"]["n"]) - 1, same, hero) == null)
		ok("nor one made when they had other shapes", _spoilt(p, "shapes", func(h: Dictionary) -> void: h["cloth"]["braccae"]["k"] = 3, same, hero) == null)
		ok("nor one made before they were simulated anew", _spoilt(p, "anew", func(h: Dictionary) -> void: h["cloth"]["focale"]["from"][1] = int(h["cloth"]["focale"]["from"][1]) + 1, same, hero) == null)
	print("hero_folds_test: %s" % ("PASS" if bad == 0 else "%d FAILED" % bad))
	quit(bad)


static func _moved(rec: Dictionary) -> Dictionary:
	var r := rec.duplicate(true)
	r["morph"]["weight"] = float(r["morph"].get("weight", 0.0)) + 0.31
	return r


# a file as it is but for its head, tried on a build
func _spoilt(p: RefCounted, n: String, how: Callable, f: RefCounted, hero: RefCounted) -> RefCounted:
	var h: Dictionary = p.head.duplicate(true)
	how.call(h)
	var path := "user://folds_%s.bin" % n
	var j := JSON.stringify(h).to_utf8_buffer()
	var o := FileAccess.open(path, FileAccess.WRITE)
	o.store_buffer("KHG1".to_ascii_buffer())
	o.store_32(j.size())
	o.store_buffer(j)
	o.store_buffer(p.bytes)
	o.close()
	var got: RefCounted = f.folds(hero, path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return got
