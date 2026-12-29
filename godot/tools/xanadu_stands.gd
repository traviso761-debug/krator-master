extends SceneTree
## Everything that stands on Greater Xanadu's drawn land or cuts it, as the game itself lays it out: openworld/xanadu-sphere/stands.json.
## openworld/xanadu-sphere/tools/bake_natural_land.py takes the scale model's grid out of the land and leaves the ground there, and round
## it, as it is. RUN IT AGAIN when a town, a station, a trail or a cut is placed or moved, then the bake:
##   python tools/harness.py lock --lane auto --stall 60 --desc stands -- godot --headless --path godot --script res://tools/xanadu_stands.gd -- --drawn --no-flora --no-grass --no-life
##   ... --check   what the file has and the game has not, or the other way round (tests/xanadu_natural_land_test.gd asks the same)
##   ... --hold    after a bake: a place the game picks on the new land in a standing one's stead (a pool sought on gentle ground) is
##                 held too, a "spare", so that it picks as it did. Then the bake again, until --check finds nothing
## In drawn metres (the scene's and the region's `off`). What the drawn index itself holds (the towns, the trails, the pins, Mount
## Abora's bowl, the vent's lava) the bake reads there.

const Region := preload("res://krator/xa_region_ground.gd")
const Dam := preload("res://xanadu/xa_dam.gd")
const LakeMount := preload("res://xsphere/xs_lake_mount.gd")
const FILE := "res://../openworld/xanadu-sphere/stands.json"
const GAME := "res://data/xanadu-sphere/stands.json"      # the same, where a packaged game has it too: krator/land_shape.gd holds the land's shapes off it
const DAM_R := 1600.0           # the dam's cut with its slopes laid back, the plateau's fill and the gorge below it (DAM_UO + DAM_EASE, DAM_W1 + DAM_OPEN)
const LONE_R := 300.0           # round what a biome's builder sets down with no box of its own
const TRAIL_HALF := 72.0        # Mount Abora's trail, its bench and its cut
const TRAIL_STEP := 20.0
const GROUND := "res://data/xanadu-lake/ground/"
const TUBES := "res://data/xanadu-sphere/tubes/twins-tubes.json"
const THIN := ["se10_feeder_w", "se10_feeder_e"]      # the lava tubes whose roofs the land would wear thin when its grid is taken out: from
                                # 8.6 m to 2.2 (tests/xanadu_twins_tubes_test.gd asks 7.5). Over all the others it stays or rises
const TUBE_SIDE := 10.0         # held either side of a tube's own width

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if not ready_of(scene, frame):
		return false
	var lack := not_fetched()
	if not lack.is_empty():
		print("stands: the ground of %d lake towns is not here (%s: Git LFS pointers), so the game lays none and a list would lack them. First: git lfs pull --include=\"godot/data/xanadu-lake/ground/*\"" % [lack.size(), ", ".join(lack)])
		quit(1)
		return true
	var now := of(scene)
	var file := read()
	var bad := 0
	if OS.get_cmdline_user_args().has("--check"):
		var d := differ(file, now)
		for s in d:
			print("  ", s)
		print("stands: %s" % ("as the game has them" if d.is_empty() else "%d differ: run tools/xanadu_stands.gd, then bake_natural_land.py" % d.size()))
		bad = mini(d.size(), 1)
	else:
		var hold := OS.get_cmdline_user_args().has("--hold")
		for k: String in ["boxes", "discs"]:
			var had: Array = file.get(k, [])
			if hold:
				for r: Array in only(now, file, k):
					had.append(r.slice(0, -1) + ["spare"])
				now[k] = had
			else:
				now[k].append_array(had.filter(func(r: Array) -> bool: return r[-1] == "spare"))
			now[k].sort_custom(func(p: Array, q: Array) -> bool: return _key(p) < _key(q))
		for to in [FILE, GAME]:
			var f := FileAccess.open(ProjectSettings.globalize_path(to), FileAccess.WRITE)
			f.store_string(text(now))
			f.close()
		print("wrote openworld/xanadu-sphere/stands.json: %d boxes, %d discs, %d lines" % [now["boxes"].size(), now["discs"].size(), now["lines"].size()])
	quit(bad)
	return true


## the lake towns' ground files that are only Git LFS pointers here (dir: another folder). The mount skips such a town's cut without a word
## (xs_lake_mount.gd cut_records)
static func not_fetched(dir := GROUND) -> PackedStringArray:
	var out := PackedStringArray()
	for n in DirAccess.get_files_at(dir):
		if n.ends_with(".f32") and FileAccess.get_file_as_bytes(dir + n).slice(0, 20).get_string_from_ascii().begins_with("version https://git"):
			out.append(n.get_basename())
	return out


## the scene has laid everything out (the west's stations come last)
static func ready_of(s: Node3D, n: int) -> bool:
	if n < 5:
		return false
	var w: Node = s.get("west_sites")
	return n > 900 or (w != null and not (w.get("records") as Array).is_empty())


static func of(s: Node3D) -> Dictionary:
	var region: RefCounted = s.get("region")
	var off: Vector2 = region.get("off")
	var boxes: Array = []
	var discs: Array = []
	var box := func(r: Rect2, n: String) -> void: boxes.append([_m(r.position.x + off.x), _m(r.position.y + off.y), _m(r.end.x + off.x), _m(r.end.y + off.y), n])
	var disc := func(c: Vector2, r: float, n: String) -> void: discs.append([_m(c.x + off.x), _m(c.y + off.y), _m(r), n])
	for r: Rect2 in (s.get_script() as GDScript).call("station_keep_rects", s.get("anchor")):
		box.call(r, "station")
	for c: Dictionary in region.get("town_cuts"):
		box.call(cut_box(c), "cut:" + str(c.get("id", c.get("name", c.get("key", "")))))
	for c: Dictionary in region.get("shapes"):
		box.call(c["box"], "shape:" + str(c.get("id", "")))
	for c: Dictionary in region.get("lands"):
		box.call(c["box"], "land:" + str(c.get("id", "")))
	for c: Dictionary in region.get("lake_carves"):
		box.call(c["bb"], "lake")
	var t: Array = region.call("theodiga_box")
	box.call(Rect2(t[0], t[1], t[2] - t[0], t[3] - t[1]), "theodiga")
	box.call(_rect(Region.FILL_BOX), "fill")
	for c: Dictionary in region.get("basins"):
		disc.call(c["c"], c.get("held", c["out"]), "basin")
	for c: Dictionary in region.get("scarps"):
		disc.call(c["ctr"], c["r1"], "scarp")
	for c: Dictionary in region.get("steps"):
		disc.call(c["lip"], float(c["run"]) + float(c["half"]), "step")
	for v: Vector3 in region.get("site_keeps"):
		disc.call(Vector2(v.x, v.y), v.z, "keep")
	discs.append([_m(Dam.AXIS_SPHERE.x), _m(Dam.AXIS_SPHERE.y), DAM_R, "dam"])
	for c: Node in (s.get("anchor") as Node).get_children():
		for q: Node in c.get_children():
			var n := q as Node3D
			if n != null and not n.has_meta("gate_box") and String(c.name).ends_with("Sites") and Vector2(n.position.x, n.position.z).length() > 1.0:
				disc.call(Vector2(n.position.x, n.position.z), LONE_R, String(n.name))
	var line: Array = []
	var pts: PackedVector2Array = region.get("trail_pts")
	var last := Vector2.INF
	for i in pts.size():
		if i == 0 or i == pts.size() - 1 or last.distance_to(pts[i]) >= TRAIL_STEP:
			last = pts[i]
			line.append([_m(last.x + off.x), _m(last.y + off.y)])
	for a: Array in [boxes, discs]:
		a.sort_custom(func(p: Array, q: Array) -> bool: return _key(p) < _key(q))
	# the camps, each where it stands: on the land baked from this list it stands there again (xanadu/xa_placed_sites_mount.gd _stood)
	var camps: Array = []
	var mount: RefCounted = s.get("placed_sites_mount")
	for c: Dictionary in (mount.get("camps") if mount != null else []):
		camps.append([_m((c["at"] as Vector2).x + off.x), _m((c["at"] as Vector2).y + off.y), str(c["key"])])
	camps.sort_custom(func(p: Array, q: Array) -> bool: return str(p[2]) < str(q[2]))
	var b := _rect(Region.MEANDER_BOX)
	return {"boxes": boxes, "discs": discs, "lines": [{"name": "abora-trail", "half": TRAIL_HALF, "pts": line}] + tubes(off), "camps": camps,
		"abora_r": _m(float(region.get("carve_r"))), "river_box": [_m(b.position.x + off.x), _m(b.position.y + off.y), _m(b.end.x + off.x), _m(b.end.y + off.y)]}


## the courses of the lava tubes in THIN, each a line as wide as its tube and TUBE_SIDE more either side
static func tubes(off: Vector2) -> Array:
	var net: Variant = JSON.parse_string(FileAccess.get_file_as_string(TUBES))
	var out: Array = []
	for leg: Dictionary in (net["legs"] if net is Dictionary else []):
		if str(leg["id"]) in THIN:
			var pts: Array = []
			for p: Array in leg["pts_scene"]:
				pts.append([_m(float(p[0]) + off.x), _m(float(p[2]) + off.y)])
			out.append({"name": "tube:" + str(leg["id"]), "half": _m(float(leg["width_m"]) * 0.5 + TUBE_SIDE), "pts": pts})
	return out


## where a town's cut lays its ground: the cells its weight is over nothing on, and one round them. Its record's box is its whole page
## (a lake town's is 5.6 km across), and past the weight the land is the world's own (xs_lake_mount.gd cut_h)
static func cut_box(c: Dictionary) -> Rect2:
	var mask: PackedFloat32Array = c["mask"]
	var n := int(c["mn"])
	var cell := float(c.get("mcell", LakeMount.CUT_CELL))
	var half := float(c["ghalf"])
	var ca := cos(float(c["rot"]))
	var sa := sin(float(c["rot"]))
	var at: Vector2 = c["pin"]
	var lo := Vector2(INF, INF)
	var hi := -lo
	for k in mask.size():
		if mask[k] > 0.0005:
			var u := half - float(k % n) * cell - float(c["c0"])
			var v := half - float(k / n) * cell - float(c["c1"])
			var p := at + Vector2(u * ca + v * sa, v * ca - u * sa)
			lo = lo.min(p)
			hi = hi.max(p)
	return Rect2(lo, hi - lo).grow(cell) if lo.x < INF else (c["box"] as Rect2)


static func _m(v: float) -> float:
	return snappedf(v, 0.1)


static func _rect(b: Array) -> Rect2:
	return Rect2(b[0], b[1], float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))


static func _key(p: Array) -> String:
	return "%s %10.1f %10.1f %10.1f" % [p[-1], p[0], p[1], p[2]]


static func read() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path(FILE)))
	return d if d is Dictionary else {}


## a stand to a line, so a change shows as one
static func text(d: Dictionary) -> String:
	var out := "{\"format\": \"krator-xanadu-stands\", \"version\": 1, \"from\": \"godot/tools/xanadu_stands.gd\", \"frame\": \"drawn metres\",\n"
	out += " \"abora_r\": %s, \"river_box\": %s" % [JSON.stringify(d["abora_r"]), JSON.stringify(d["river_box"])]
	for k: String in ["boxes", "discs", "lines", "camps"]:
		var rows := PackedStringArray()
		for r: Variant in d.get(k, []):
			rows.append("  " + JSON.stringify(r))
		out += ",\n \"%s\": [\n%s\n ]" % [k, ",\n".join(rows)]
	return out + "\n}\n"


## the boxes or discs of a that b has not, to a metre
static func only(a: Dictionary, b: Dictionary, k: String) -> Array:
	var have := {}
	for r: Array in b.get(k, []):
		var h: Array = have.get_or_add(r[-1], [])
		h.append(r)
	var out: Array = []
	for r: Array in a.get(k, []):
		var near: bool = r[-1] == "spare"
		for q: Array in have.get(r[-1], []):
			var off := 0.0
			for i in r.size() - 1:
				off = maxf(off, absf(float(q[i]) - float(r[i])))
			near = near or off <= 1.0
		if not near:
			out.append(r)
	return out


## what one has and the other has not
static func differ(a: Dictionary, b: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if a.is_empty():
		out.append("there is no stands.json")
		return out
	for k: String in ["boxes", "discs", "camps"]:
		for r: Array in only(a, b, k):
			out.append("only in the file: %s" % [r])
		for r: Array in only(b, a, k):
			out.append("only in the game: %s" % [r])
	var has := {}
	for l: Dictionary in a["lines"]:
		has[l["name"]] = l["pts"]
	for l: Dictionary in b["lines"]:
		var p: Array = has.get(l["name"], [])
		var q2: Array = l["pts"]
		if p.size() != q2.size() or Vector2(p[-1][0], p[-1][1]).distance_to(Vector2(q2[-1][0], q2[-1][1])) > 1.0:
			out.append("the line %s: %d points in the file, %d in the game" % [l["name"], p.size(), q2.size()])
		has.erase(l["name"])
	for n: String in has:
		out.append("only in the file: the line %s" % n)
	return out
