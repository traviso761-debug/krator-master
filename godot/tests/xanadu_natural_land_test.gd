extends SceneTree
## THE NATURAL LAND (openworld/xanadu-sphere/tools/bake_natural_land.py; the owner, 2026-12-24: "fix grid look everywhere"): the scale
## model's grid is taken out of the drawn ground, and the ground under what stands is the ground it was set on, to the last step:
##   godot --headless --path godot --script res://tests/xanadu_natural_land_test.gd -- --drawn --no-flora --no-grass --no-life
## Needs godot/data/xanadu-drawn, made natural, and the land it came from beside it (godot/data/xanadu-drawn-natural/before).
## The bake's own checks (--check) go over every cell; this one asks the game what stands, and reads both lands as the game reads them

const Stands := preload("res://tools/xanadu_stands.gd")
const Ground := preload("res://krator/eh_region_ground.gd")
const HERE := "res://data/xanadu-drawn/"
const BEFORE := "res://data/xanadu-drawn-natural/before/"

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if not Stands.ready_of(scene, frame):
		return false
	_run()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _run() -> void:
	# twenty lake towns lay their own ground from files in Git LFS, and the game skips a pointer without a word
	var lack: PackedStringArray = Stands.not_fetched()
	ok("the lake towns' ground files are here", lack.is_empty(), "" if lack.is_empty() else "git lfs pull --include=\"godot/data/xanadu-lake/ground/*\" (%s)" % ", ".join(lack))
	var dir := "user://not-fetched/"
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir + "a_town.f32", FileAccess.WRITE)
	f.store_string("version https://git-lfs.github.com/spec/v1\noid sha256:0\nsize 4\n")
	f.close()
	ok("  negative: a pointer in the place of one is named", ",".join(Stands.not_fetched(dir)) == "a_town")

	# what stands: the file the bake reads against the game as it lays itself out now
	var file: Dictionary = Stands.read()
	var game: Dictionary = Stands.of(scene)
	var d: PackedStringArray = Stands.differ(file, game)
	ok("stands.json has what stands as the game lays it out", d.is_empty(), "%d boxes, %d discs%s" % [game["boxes"].size(), game["discs"].size(), "; ".join(d.slice(0, 6))])
	if file.is_empty():
		return
	var moved: Dictionary = game.duplicate(true)
	moved["boxes"][7][0] += 50.0
	ok("  negative: one station moved 50 m is caught", Stands.differ(file, moved).size() == 2)

	# the land made round it, and the land it came from
	var a := _land(HERE)
	var b := _land(BEFORE)
	if a == null or b == null:
		ok("the natural land and the land it came from are both here", false, "bake_natural_land.py makes them")
		return
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA1)
	h.update(FileAccess.get_file_as_bytes(ProjectSettings.globalize_path(Stands.FILE)))
	var note: Dictionary = (a.get("idx") as Dictionary).get("natural_land", {})
	ok("the land was made round this stands.json", str(note.get("stands", "")) == h.finish().hex_encode(), "else run bake_natural_land.py again")

	# the ground under each stand and at its edges, read from both lands as the game reads them
	var P := _points(game, b.get("idx"))
	var worst := 0.0
	var other := 0
	var n := 0
	for p: Vector2 in P:
		worst = maxf(worst, absf(_h(a, p) - _h(b, p)))
		var q := p + Vector2(2600.0, 1700.0).rotated(float(n) * 2.4)       # (the negative: somewhere else within a few km)
		other += 1 if absf(_h(a, q) - _h(b, q)) > 0.3 else 0
		n += 1
	ok("the ground under what stands is the ground it was set on", worst < 0.001, "%d points, the most it moved %.3f m" % [n, worst])
	ok("  negative: open ground a few km off is another", other > n / 3, "%d of %d points" % [other, n])


## a drawn land with nothing cut into it
func _land(dir: String) -> RefCounted:
	var g: RefCounted = Ground.new()
	g.set("idx_dir", dir)
	return g if FileAccess.file_exists(dir + "index.json") and bool(g.call("load_data")) else null


## points of what stands, drawn metres: of a box and a disc the middle, the edge and between, of a line its own; of the index the towns, and the routes
## between them the land was shaped round (the trails' own lines, where they run on those)
func _points(st: Dictionary, idx: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	for r: Array in st["boxes"]:
		for i in 5:
			for j in 5:
				out.append(Vector2(lerpf(r[0], r[2], i * 0.25), lerpf(r[1], r[3], j * 0.25)))
	var discs: Array = (st["discs"] as Array).duplicate()
	for k: String in idx["towns"]:
		discs.append([idx["towns"][k][0], idx["towns"][k][1], idx["towns"][k][3], k])
	for r: Array in discs:
		out.append(Vector2(r[0], r[1]))
		for i in 16:
			out.append(Vector2(r[0], r[1]) + Vector2(float(r[2]) * (0.5 if i % 2 == 0 else 1.0), 0.0).rotated(TAU * i / 16.0))
	var lines: Array = (st["lines"] as Array).map(func(l: Dictionary) -> Array: return l["pts"])
	var routes: Array = idx.get("routes", [])
	for t: Dictionary in routes if not routes.is_empty() else idx.get("trails", []):
		lines.append(t["pts"])
	for l: Array in lines:
		for i in range(0, l.size(), 5):
			out.append(Vector2(l[i][0], l[i][1]))
	return out


## a drawn land's ground at a drawn place
func _h(g: RefCounted, p: Vector2) -> float:
	return g.call("_region_h", p.x, p.y, 0)
