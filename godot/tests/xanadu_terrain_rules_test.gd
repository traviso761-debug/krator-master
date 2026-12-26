extends SceneTree
## The terrain rules (data/xanadu-sphere/terrain_rules.json) and what the ground's shader is given of them (krator/biome_soils.gd,
## shaders/lib/biome_soils.gdshaderinc), headless, in a few seconds; every check has a negative:
##   godot --headless --path godot --script res://tests/xanadu_terrain_rules_test.gd
## The control map itself is held to the land by openworld/xanadu-sphere/tools/bake_terrain_control.py --check, the soils' pictures by
## tools/pack_biome_soils.py --check. The look, and that the shader compiles: tests/xanadu_terrain_look.gd, never headless.

const BiomeSoils := preload("res://krator/biome_soils.gd")
const ASKED: Array[String] = ["xanadu", "oidong", "opal", "twins", "catch", "bowl", "stalker_range", "se_outer_wall", "high_rift", "rift",
	"rift_rim_n", "rift_rim_s", "rift_rim_w", "labyrinth", "firebliss", "copper_glacier", "gods_hearth"]
const SE_MAP := "res://data/se-basins/terrain_control"         # the south-east basins' own land, on the same rules
const SE_ASKED: Array[String] = ["loom_chasms", "siphon_pits", "slabfields", "ricochet_peaks", "maar_floor"]
const M := 0xFFFFFFFF

var fails := 0
var passes := 0


func ok(what: String, good: bool, note := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what, "  (%s)" % note if note != "" else "")


## a map's biomes: whether they are the rules' in the rules' order, with every one of `asked` among them
func in_order_of(rules: Dictionary, ids: Array, asked: Array[String]) -> bool:
	var here: Array = (rules["biomes"] as Dictionary).keys().filter(func(b: String) -> bool: return ids.has(b))
	return ids == here and asked.all(func(b: String) -> bool: return ids.has(b))


## the border rows of a map's table: [how many do not name their own two biomes, how many do when read the other way round]
func border_rows(img: Image, map: Dictionary) -> Vector2i:
	var ids: Array = map["biomes"]
	var out := Vector2i.ZERO
	for i in (map["pairs"] as Array).size():
		var p: Array = map["pairs"][i]
		var c := img.get_pixel(0, ids.size() + i)
		out.x += int(ids[int(c.r)] != p[0] or ids[int(c.g)] != p[1])
		out.y += int(ids[int(c.r)] == p[1])
	return out


## what is wrong with a set of rules, in words
func faults(rules: Dictionary, pack: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var soils := {}
	for s_v: Variant in pack["soils"]:
		soils[(s_v as Dictionary)["id"]] = true
	var carriers: Dictionary = rules["carriers"]
	for id: String in ASKED:
		if not (rules["biomes"] as Dictionary).has(id):
			out.append("no " + id)
	for id: String in rules["biomes"]:
		var b: Dictionary = rules["biomes"][id]
		for k: String in BiomeSoils.SLOTS + ["rock", "sward"]:
			if not b.has(k):
				out.append("%s has no %s" % [id, k])
			elif not soils.has((b[k] as Dictionary)["soil"]):
				out.append("%s %s: no soil %s" % [id, k, (b[k] as Dictionary)["soil"]])
		if out.is_empty():
			var sl: Array = b["slope"]["deg"]
			var sc: Array = b["scree"]["deg"]
			var rk: Array = b["rock"]["deg"]
			if not (sl[0] < sl[1] and sc[0] < sc[1] and rk[0] < rk[1] and sl[0] < sc[0] and sc[0] < rk[0]):
				out.append("%s: slope, scree and rock do not follow each other" % id)
			if (b["hollow"] as Dictionary).has("level_deg") and float(b["hollow"]["level_deg"]) > 15.0:
				out.append("%s: a pan on a slope of %d degrees" % [id, int(b["hollow"]["level_deg"])])
			var ice: Variant = b["ice_m"]
			if not (ice == null or (ice is String and ice == "climate") or (ice is Array and (ice as Array).size() == 2 and ice[0] < ice[1])):
				out.append("%s: no snow line in \"%s\"" % [id, ice])
			if (b["rock"] as Dictionary).has("cap_m") and (b["rock"]["style"] != "bedded" or b["rock"]["cap_m"][0] >= b["rock"]["cap_m"][1]):
				out.append("%s: a cap on a rock without beds, or upside down" % id)
			if not is_equal_approx(b["rock"]["shares"].reduce(func(a: float, c: float) -> float: return a + c), 1.0):
				out.append("%s: the beds' shares are not 1" % id)
	for e_v: Variant in rules["borders"]:
		var e: Dictionary = e_v
		if not (rules["biomes"] as Dictionary).has(e["a"]) or not (rules["biomes"] as Dictionary).has(e["b"]) or e["a"] == e["b"]:
			out.append("a border of %s and %s" % [e["a"], e["b"]])
		if not carriers.has(e["carried_by"]):
			out.append("%s to %s: no carrier %s" % [e["a"], e["b"], e["carried_by"]])
		if e.get("between") is Dictionary and not soils.has(e["between"]["soil"]):
			out.append("%s to %s: no soil %s" % [e["a"], e["b"], e["between"]["soil"]])
	return out


# the shader's noise (es_ground.gdshader hsh and vn), to the bit
func hsh(x: int, z: int) -> float:
	var h := ((x * 73856093) & M) ^ ((z * 19349663) & M)
	h = ((h ^ (h >> 13)) * 1274126177) & M
	h = h ^ (h >> 16)
	return float(h & 16777215) / 16777215.0


func vn(p: Vector2) -> float:
	var i := p.floor()
	var f := p - i
	var u := f * f * (Vector2(3, 3) - 2.0 * f)
	var x := int(i.x)
	var z := int(i.y)
	return lerpf(lerpf(hsh(x, z), hsh(x + 1, z), u.x), lerpf(hsh(x, z + 1), hsh(x + 1, z + 1), u.x), u.y)


## how much of a plain the shader's patches cover at a threshold (its own three octaves, 25 m patches)
func covered(level: float) -> float:
	var n := 0.0
	for k in 6000:
		var q := Vector2(fposmod(k * 137.31, 9000.0), fposmod(k * 811.7, 9000.0))
		var pn := 0.50 * vn(q / 25.0 + Vector2(13, 29)) + 0.30 * vn(q * 2.9 / 25.0 + Vector2(41, 3)) + 0.20 * vn(q * 8.3 / 25.0 + Vector2(7, 61))
		n += smoothstep(level - BiomeSoils.PATCH_SOFT, level + BiomeSoils.PATCH_SOFT, pn)
	return n / 6000.0


func luma(c: Array) -> float:
	return 0.2126 * float(c[0]) + 0.7152 * float(c[1]) + 0.0722 * float(c[2])


## how far a rock's four tones are from their shares, laid as the shader lays them (bs_bed), or each blended from its middle to the next's
func tones_off(s: Array[float], middles: bool) -> float:
	var half := 0.0
	for l in FileAccess.get_file_as_string("res://shaders/lib/biome_soils.gdshaderinc").split("\n"):
		if l.begins_with("const float BS_TONES = "):
			half = l.get_slice(" = ", 1).to_float()
	var got: Array[float] = [0.0, 0.0, 0.0, 0.0]
	for n in 2000:
		var u := (n + 0.5) / 2000.0
		var k: Array[float] = []
		var t := 0.0
		for b in 3:
			var mid := t + 0.5 * s[b]
			t += s[b]
			var h := maxf(0.5 * minf(s[b], s[b + 1]), half)
			k.append(clampf((u - mid) / (0.5 * (s[b] + s[b + 1])), 0.0, 1.0) if middles else clampf((u - t) / (2.0 * h) + 0.5, 0.0, 1.0))
		got[3] += k[2]
		got[2] += (1.0 - k[2]) * k[1]
		got[1] += (1.0 - k[2]) * (1.0 - k[1]) * k[0]
		got[0] += (1.0 - k[2]) * (1.0 - k[1]) * (1.0 - k[0])
	var off := 0.0
	for b in 4:
		off = maxf(off, absf(got[b] / 2000.0 - s[b]))
	return off


## how uneven a soil's picture is in its copy `side` pixels wide: the spread of its brightness in its mean
func uneven(id: String, role: String, side: int) -> float:
	var im := KratorCook.image_file("%stex/%s_c.webp" % [BiomeSoils.PACK, id], role, true)
	var m := 0
	while (im.get_width() >> m) > side:
		m += 1
	var d := im.get_data()
	var o := im.get_mipmap_offset(m)
	var a := 0.0
	var b := 0.0
	for i in side * side:
		var v := 0.2126 * d[o + 4 * i] + 0.7152 * d[o + 4 * i + 1] + 0.0722 * d[o + 4 * i + 2]
		a += v / (side * side)
		b += v * v / (side * side)
	return sqrt(maxf(b - a * a, 0.0)) / a


## the far sward at q (metres) as a low sun lights it: the swells of its grass, by the ground shader's own numbers (es_ground.gdshader
## SWELL_A to _D), or the domes it had to 2026-12-24, one in every cell of a 2.2 m grid. x: its tone, y: its light
const LOW_SUN := Vector3(0.763, 0.482, -0.432)
func sward(q: Vector2, sizes: Dictionary) -> Vector2:
	var tone := 0.91
	var lean := Vector2.ZERO
	for o: String in ["A", "B", "C", "D"]:
		var s: PackedFloat64Array = sizes[o]                 # (how wide, how much light and dark, from which level, how far it leans)
		var t := Vector2(sizes[o + "_TO"][0], sizes[o + "_TO"][1])
		var r := Vector2(-t.y, t.x)
		var p := Vector2(q.dot(t), q.dot(r)) / s[0]
		var n := vn(p)
		tone += (n - s[2]) * s[1]
		lean -= (t * (vn(p + Vector2(0.01, 0.0)) - n) + r * (vn(p + Vector2(0.0, 0.01)) - n)) * 100.0 * s[3]
	return Vector2(tone, tone * maxf(0.0, Vector3(lean.x, 1.0, lean.y).normalized().dot(LOW_SUN)))


func domes(q: Vector2, cells: Image) -> Vector2:
	var at := (q / 2.2 * 8.0).posmod(1024.0)
	var c := cells.get_pixel(int(at.x), int(at.y))
	var tone := lerpf(0.80, 1.05, sqrt(maxf(0.0, 1.0 - 4.0 * c.a * c.a)))
	var lean := Vector2(c.r - 0.5, c.g - 0.5) * 4.0 * 0.35 * (1.0 if c.a < 0.5 else 0.0)
	return Vector2(tone, tone * maxf(0.0, Vector3(lean.x, 1.0, lean.y).normalized().dot(LOW_SUN)))


## x: how a field rings at a spacing: its likeness to itself one cell on, less that half a cell on (above 0 it comes round again, as a
## grid does). y: its mean tone
func rings(f: Callable, cell: float) -> Vector2:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var one := 0.0
	var half := 0.0
	var all := 0.0
	var tone := 0.0
	for l in 150:
		var at := Vector2(rng.randf(), rng.randf()) * 500.0
		var d := Vector2.from_angle(rng.randf() * PI) * cell / 4.0
		var v: Array[float] = []
		var mid := 0.0
		for i in 64:
			var s: Vector2 = f.call(at + d * i)
			v.append(s.y)
			mid += s.y / 64.0
			tone += s.x / (64.0 * 150.0)
		for i in 60:
			all += (v[i] - mid) * (v[i] - mid)
			half += (v[i] - mid) * (v[i + 2] - mid)
			one += (v[i] - mid) * (v[i + 4] - mid)
	return Vector2((one - half) / all, tone)


## how much bare soil shows at q (metres) in the plain look, by the ground shader's own numbers (es_ground.gdshader patch_at): how each
## size of its noise is turned against the map and how far it is bent; with none of them as it was to 2026-12-24
func bare_soil(q: Vector2, turned: Dictionary) -> float:
	var n := 0.0
	for o: Array in [["A", 0.0035, 0.6], ["B", 0.0035 * 3.7, 0.4]]:
		var a: Vector2 = q * float(o[1])
		if not turned.is_empty():
			var c: float = turned[o[0]][0]
			var s: float = turned[o[0]][1]
			var b: PackedFloat64Array = turned["bend"]           # (how far in cells, how fast, and from where each way)
			a = Vector2(a.x * c - a.y * s, a.x * s + a.y * c)
			a += Vector2(sin(a.y * b[1] + b[2]), sin(a.x * b[1] + b[3])) * b[0]
		n += vn(a) * float(o[2])
	return smoothstep(0.35, 0.75, n)


## how much of a pattern's edges runs along the map's rows or columns, to within 10 degrees: 0.22 for one that lies no way at all
func along_rows(f: Callable) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var all := 0.0
	var by := 0.0
	for k in 20000:
		var q := Vector2(rng.randf(), rng.randf()) * 60000.0
		var c: float = f.call(q)
		var g := Vector2(float(f.call(q + Vector2(0.5, 0.0))) - c, float(f.call(q + Vector2(0.0, 0.5))) - c)
		all += g.length()
		by += g.length() if minf(absf(g.x), absf(g.y)) < 0.1736 * g.length() else 0.0
	return by / all


## how much of the ground lies as the ground one picture further on does, by the shader's own numbers (es_ground.gdshader own_corner, `slot` the
## call it is read by): all of it, in rows, where a picture only repeats
func alike(code: String, slot: String, picture_m: float) -> float:
	var body := code.get_slice("vec2 own_corner(", 1).get_slice("\n}", 0) if code.contains("vec2 own_corner(") else ""
	var call_at := code.find(slot)
	if body == "" or call_at < 0:
		return 1.0
	var f := code.substr(call_at + slot.length(), 12).to_float()
	var turn := RegEx.create_from_string("const vec2 PATCH_A = vec2\\(([^)]*)\\)").search(code).get_string(1).split_floats(",")
	var bends: Array[PackedFloat64Array] = []
	for m in RegEx.create_from_string("([0-9.]+) \\* sin\\(a\\.yx \\* ([0-9.]+)(?: \\+ vec2\\(([0-9.]+), ([0-9.]+)\\))?\\)").search_all(body):
		bends.append(PackedFloat64Array([m.get_string(1).to_float(), m.get_string(2).to_float(), m.get_string(3).to_float(), m.get_string(4).to_float()]))
	var cell := func(w: Vector2) -> Vector2:
		var a := Vector2(w.x * turn[0] - w.y * turn[1], w.x * turn[1] + w.y * turn[0]) * f
		for b in bends:
			a += Vector2(sin(a.y * b[1] + b[2]), sin(a.x * b[1] + b[3])) * b[0]
		return a.floor()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var same := 0
	for k in 4000:
		var w := Vector2(rng.randf(), rng.randf()) * 900.0
		same += int(cell.call(w) == cell.call(w + (Vector2(picture_m, 0.0) if k % 2 == 0 else Vector2(0.0, picture_m))))
	return same / 4000.0 if bends.size() == 3 else 1.0


## the lines of a ground's shader that cut a noise laid square to the map at a level: each a patchwork of squares from any hill. Not the
## far bushes' numbers (a density of dots, which xanadu/xa_bushes.gd plants by too) nor the far crowns' (under their own cells)
func squares(code: String) -> Array[String]:
	var out: Array[String] = []
	var place := RegEx.create_from_string("\\bvn\\((v_w\\.xz|ps\\.xz|tq|tq_i|wi|sq|q) \\*")
	for l in code.split("\n"):
		var c := l.get_slice("//", 0)
		var i := -1 if c.contains("float bden =") or c.contains("vn(cq)") else c.find("smoothstep(")
		while i >= 0:
			var j := i + 11
			var deep := 1
			while j < c.length() and deep > 0:
				deep += int(c[j] == "(") - int(c[j] == ")")
				j += 1
			if place.search(c.substr(i, j - i)) != null:
				out.append(c.strip_edges().left(60))
				break
			i = c.find("smoothstep(", i + 1)
	return out


func _initialize() -> void:
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	var map := BiomeSoils.read(BiomeSoils.MAP + ".json")
	var pack := BiomeSoils.read(BiomeSoils.PACK + "soils.json")

	# the rules
	var bad := faults(rules, pack)
	ok("the rules hold every biome asked for, each with its soils, and every border names two of them", bad.is_empty(), "%d biomes, %d borders %s" % [
		(rules["biomes"] as Dictionary).size(), (rules["borders"] as Array).size(), ", ".join(bad)])
	var broken: Dictionary = rules.duplicate(true)
	broken["biomes"]["bowl"]["floor"]["soil"] = "dunes"
	broken["borders"][3]["carried_by"] = "wind"
	ok("  negative: a misspelt soil and a carrier that is not there are both caught", faults(broken, pack).size() == 2, ", ".join(faults(broken, pack)))
	var steep_pan: Dictionary = rules.duplicate(true)
	steep_pan["biomes"]["catch"]["hollow"]["level_deg"] = 80
	ok("  negative: so is a salt pan let onto a mountainside", faults(steep_pan, pack).size() == 1, ", ".join(faults(steep_pan, pack)))

	# the table
	var img := BiomeSoils.table(rules, map, pack)
	var ids: Array = map["biomes"]
	ok("the table has a row a biome and a row a border", img.get_height() == ids.size() + (map["pairs"] as Array).size() and img.get_width() == BiomeSoils.COLS)
	ok("the map's biomes are the rules', in their order, and every one asked for is on it", in_order_of(rules, ids, ASKED), "%d of the rules' %d" % [ids.size(), (rules["biomes"] as Dictionary).size()])
	var named := border_rows(img, map)
	ok("every border's row names its own two biomes", named.x == 0)
	ok("  negative: read the other way round none does", named.y == 0)

	# the south-east basins' map, on the same rules
	var se := BiomeSoils.read(SE_MAP + ".json")
	var se_ids: Array = se.get("biomes", [])
	ok("the basins' map has their four regions and the pits' floors, in the rules' order", in_order_of(rules, se_ids, SE_ASKED), "%d biomes, %d borders" % [se_ids.size(), (se.get("pairs", []) as Array).size()])
	ok("  negative: Greater Xanadu's is not one of theirs", not in_order_of(rules, ids, SE_ASKED))
	var se_img := BiomeSoils.table(rules, se, pack)
	var se_named := border_rows(se_img, se)
	ok("its table has a row a biome and a row a border, each border's its own two", se_img.get_height() == se_ids.size() + (se["pairs"] as Array).size() and se_named == Vector2i.ZERO)
	ok("both maps are baked from one set of rules", str(se["rules_md5"]) == str(map["rules_md5"]), str(se["rules_md5"]).left(12))
	var i_catch := ids.find("catch")
	var fl := img.get_pixel(0, i_catch)
	ok("the Catch's floor is the soil the rules name", (pack["soils"][int(fl.r)] as Dictionary)["id"] == rules["biomes"]["catch"]["floor"]["soil"], (pack["soils"][int(fl.r)] as Dictionary)["id"])
	var odd: Array[String] = []
	for s_v: Variant in pack["soils"]:
		var t := BiomeSoils.tile(float((s_v as Dictionary)["tile"]))
		if not is_equal_approx(fposmod(64.0 / t + 0.5, 1.0), 0.5):
			odd.append((s_v as Dictionary)["id"])
	ok("every soil's tile goes a whole number of times into the 64 m the origin moves by", odd.is_empty(), ", ".join(odd))
	ok("  negative: a 2.3 m tile as it stands does not", not is_equal_approx(fposmod(64.0 / 2.3 + 0.5, 1.0), 0.5))

	# a jointed or a banded rock's tones: dark to light in the table, the second picture still on its own, and each over its own share
	var rocks := 0
	var in_order := 0
	var as_written := 0
	var on_bed := 0
	var off_share := 0.0
	var off_old := 0.0
	for r in ids.size():
		var rock: Dictionary = rules["biomes"][ids[r]]["rock"]
		if rock["style"] == "bedded":
			continue
		rocks += 1
		var tone: Array[float] = []
		var share: Array[float] = []
		var last := 0.0
		for k in 4:
			var c := img.get_pixel(27 + k, r)
			tone.append(luma([c.r, c.g, c.b]))
			var upto := img.get_pixel(39, r)
			share.append([upto.r, upto.g, upto.b, 1.0][k] - last)
			last += share[k]
		in_order += int(tone[0] <= tone[1] and tone[1] <= tone[2] and tone[2] <= tone[3])
		var own: Array = (rock["beds"] as Array).map(luma)
		as_written += int(own[0] <= own[1] and own[1] <= own[2] and own[2] <= own[3])
		on_bed += int(is_equal_approx(tone[int(img.get_pixel(39, r).a)], own[int(rock["on_bed"])]))
		off_share = maxf(off_share, tones_off(share, false))
		off_old = maxf(off_old, tones_off(share, true))
	ok("a jointed or a banded rock's tones run from dark to light", in_order == rocks and on_bed == rocks, "%d rocks" % rocks)
	ok("  negative: as the rules write them they do not", as_written < rocks, "%d of %d do" % [as_written, rocks])
	ok("each covers the share the rules give it", off_share < 0.03, "%.3f off at most" % off_share)
	ok("  negative: turned into one another from middle to middle they do not", off_old > 0.10, "%.2f off" % off_old)

	# the shader reads no column the table does not have
	var inc := FileAccess.get_file_as_string("res://shaders/lib/biome_soils.gdshaderinc")
	var re := RegEx.create_from_string("bs_t\\((\\d+),")
	var top := 0
	for m in re.search_all(inc):
		top = maxi(top, int(m.get_string(1)))
	ok("the shader reads the table's columns and no more", top == BiomeSoils.COLS - 1, "the last is %d of %d" % [top, BiomeSoils.COLS])

	# off, the ground is what it was
	var code := FileAccess.get_file_as_string("res://esper/es_ground.gdshader")
	var off := PackedStringArray()
	var on := PackedStringArray()
	var part := ""
	for l in code.split("\n"):
		if l == "#ifdef BIOME_SOILS":
			part = "on"
		elif l.begins_with("#ifndef BIOME_SOILS"):
			part = "off"
		elif l == "#else" and part != "":
			part = "off"
		elif l == "#endif" and part != "":
			part = ""
		else:
			(on if part == "on" else off).append(l)
	var ours := RegEx.create_from_string("\\bbs\\b|\\bbs_|\\bbiome_soils")
	ok("with the soils off nothing of them is in the ground's shader", ours.search("\n".join(off)) == null and off.size() > 900)
	ok("  negative: with them on there is", ours.search("\n".join(on)) != null)
	ok("switching them on defines what the shader asks for", BiomeSoils.build_code(code).contains("#define BIOME_SOILS\n") and not code.contains("#define BIOME_SOILS"))
	# the far meadows run in swells, not in scales (with the soils and without)
	var sw := {}
	for m in RegEx.create_from_string("const vec\\d SWELL_(\\w+) = vec\\d\\(([^)]*)\\)").search_all(code):
		sw[m.get_string(1)] = m.get_string(2).split_floats(",")
	var swells := rings(sward.bind(sw), 2.2)
	var cells: Image = load("res://esper/cells/ground_cells.res")
	var scales := rings(domes.bind(cells), 2.2)
	ok("the far meadows' grass does not come round again every 2.2 m", sw.size() == 8 and swells.x < -0.05, "%.2f" % swells.x)
	ok("  negative: in domes on their grid it did", scales.x > 0.03, "%.2f" % scales.x)
	ok("they are as light as the domes were", absf(swells.y - scales.y) < 0.012, "%.3f, %.3f" % [swells.y, scales.y])
	# the plain look's patches lie no way in particular, not square to the map
	var turned := {}
	for m in RegEx.create_from_string("const vec2 PATCH_(\\w) = vec2\\(([^)]*)\\)").search_all(code):
		turned[m.get_string(1)] = m.get_string(2).split_floats(",")
	var bend := RegEx.create_from_string("a \\+= ([0-9.]+) \\* sin\\(a\\.yx \\* ([0-9.]+) \\+ vec2\\(([0-9.]+), ([0-9.]+)\\)\\)").search(code)
	turned["bend"] = PackedFloat64Array(Array(bend.strings).slice(1).map(func(v: String) -> float: return v.to_float())) if bend != null else PackedFloat64Array()
	var free := along_rows(bare_soil.bind(turned)) if turned.size() == 3 and bend != null else 1.0
	var square := along_rows(bare_soil.bind({}))
	ok("the bare soil's edges run no more along the map's rows than any other way", free < 0.27, "%.2f of them within 10 degrees of a row, 0.22 by chance" % free)
	ok("  negative: they did", square > 0.30, "%.2f" % square)
	ok("no patch of the ground is cut from a noise laid square to the map", squares(code).is_empty(), str(squares(code)))
	ok("  negative: read as they were, a good many are", squares(code.replace("patch(", "vn(")).size() > 10, "%d" % squares(code.replace("patch(", "vn(")).size())
	# the plain look's two pictures of the ground lie in no rows, near and far, in both open worlds
	var asks := 0
	for f: String in ["res://xanadu_open.gd", "res://se_basins_open.gd"]:
		asks += int(FileAccess.get_file_as_string(f).contains("set_shader_parameter(\"near_detile\", 0.0 if OS.get_cmdline_user_args().has(\"--no-near-detile\") else 1.0)"))
	var near_reads := code.count("p * it + own, pdx * it, pdy * it")
	var far_reads := code.count("vec2 u = p * itf + (near_detile > 0.5 ? own_corner(v_w.xz, ")
	ok("the plain ground's pictures begin in corners of their own, bumps and far copies too", near_reads == 4 and far_reads == 2 and asks == 2, "%d reads near, %d far, %d worlds" % [near_reads, far_reads, asks])
	var near_a := alike(code, "own_corner(v_w.xz, ", 1.5)
	var far_a := alike(code, "p * itf + (near_detile > 0.5 ? own_corner(v_w.xz, ", 1.5 * 6.3)
	ok("so a place seldom lies as the place one picture further on does", maxf(near_a, far_a) < 0.2, "%.0f %% near, %.0f %% far" % [100.0 * near_a, 100.0 * far_a])
	var wide := alike(code.replace("own_corner(v_w.xz, 0.625)", "own_corner(v_w.xz, 0.0625)"), "own_corner(v_w.xz, ", 1.5)
	ok("  negative: in cells of 16 m it mostly does", wide > 0.6, "%.0f %%" % (100.0 * wide))
	# a stone cut in two where two cells meet shows at a walker's feet, and rows show from some 14 m on: the stones lie whole within the one
	var at_feet := RegEx.create_from_string("const vec2 WHOLE = vec2\\(([0-9.]+), ([0-9.]+)\\)").search(code)
	var near_m := at_feet.get_string(1).to_float() if at_feet else 0.0
	var far_m := at_feet.get_string(2).to_float() if at_feet else 0.0
	ok("and the stones at a walker's feet lie whole", near_m >= 5.0 and far_m > near_m and far_m <= 15.0 and code.contains("own = eye_d0 < WHOLE.x ? vec2(0.0) : own;"), "within %.0f m, in cells from %.0f m on" % [near_m, far_m])
	# the pictures' small copies are calm (no weave of a soil from the air), the rest of them as it came
	var calm := 0.0
	var came := 0.0
	var other := 0.0
	for q: Dictionary in pack["soils"]:
		calm = maxf(calm, uneven(q["id"], "calm_albedo", 8))
		came = maxf(came, uneven(q["id"], "albedo", 8))
		other = maxf(other, absf(uneven(q["id"], "calm_albedo", 64) - uneven(q["id"], "albedo", 64)))
	ok("a soil's picture is even once it is a few pixels wide, and itself while it is many", calm < 0.04 and other == 0.0, "%.3f at most" % calm)
	ok("  negative: as it came it is not", came > 0.08, "%.3f" % came)

	# a share is a share
	var worst := 0.0
	var plain := 0.0
	for s: float in [0.15, 0.3, 0.5, 0.7]:
		worst = maxf(worst, absf(covered(BiomeSoils.patch_level(s)) - s))
		plain = maxf(plain, absf(covered(1.0 - s) - s))
	ok("a patch's share is the share of the ground it covers", worst < 0.05, "%.3f off at most" % worst)
	ok("  negative: the noise cut at 1 less the share is not", plain > 0.1, "%.2f off" % plain)

	# heights
	var y0 := BiomeSoils.drawn_y(rules, -520.0)
	var y1 := BiomeSoils.drawn_y(rules, 3480.0)
	ok("a real height stands where the drawn world has it", is_equal_approx(y0, -520.0) and absf(y1 - (-520.0 + 4000.0 / sqrt(20.0))) < 0.01, "3,480 m at %.0f" % y1)

	# the map read on the CPU
	var ctl := Image.load_from_file(BiomeSoils.MAP + ".png")
	var st := 0
	var own := 0
	var far := 0
	for f: String in {"godshearth": "gods_hearth", "high_rift": "high_rift", "the_catch": "catch", "oidong_valley": "oidong"}:
		var b: String = {"godshearth": "gods_hearth", "high_rift": "high_rift", "the_catch": "catch", "oidong_valley": "oidong"}[f]
		var d := BiomeSoils.read("res://data/xanadu-sphere/biomes/%s.json" % f)
		for q_v: Variant in (d["stations"] as Dictionary).values():
			var q: Array = (q_v as Dictionary)["drawn"]
			st += 1
			own += int(BiomeSoils.at(map, ctl, q[0], q[1])["own"] == b)
			far += int(BiomeSoils.at(map, ctl, q[0], float(q[1]) - 25000.0)["own"] == b)
	ok("at a station the map gives its biome", own == st, "%d of %d" % [own, st])
	ok("  negative: 25 km north of it, not", far == 0, "%d" % far)

	# the woods, the snow and the ice pass from biome to biome without a step: their maps, against each cell taking its own biome's number
	var world := Vector2(BiomeSoils.drawn_y(rules, 5200.0), BiomeSoils.drawn_y(rules, 7000.0))
	var two := BiomeSoils.climate(rules, map, ctl, world)
	var air := two[0]
	var cold := BiomeSoils.frost(map)
	var line := func(id: String, i: int, j: int) -> float:      # where the biome's own snow lies from, in the cell of 1,024 m i, j
		var ice: Variant = rules["biomes"][id]["ice_m"]
		if ice == null:
			return world.y
		return minf(world.y, BiomeSoils.drawn_y(rules, 0.5 * (float(ice[0]) + float(ice[1])) if ice is Array else cold.get_pixel(i, j).r8 * float(map["frost"]["step_m"])))
	ok("the maps and the frost line are cells of 1,024 m", air.get_size() == cold.get_size() and air.get_width() == ctl.get_width() / 16, str(air.get_size()))
	var step := 0.0
	var cliff := 0.0
	var deep := 0
	var kept := 0
	var flats := 0
	var crossed := 0
	for j in air.get_height():
		for i in air.get_width():
			if i > 0:
				step = maxf(step, absf(air.get_pixel(i, j).r - air.get_pixel(i - 1, j).r) / 16.0)
			var p := ctl.get_pixel(16 * i + 8, 16 * j + 8)
			var pair: Array = map["pairs"][p.r8]
			if absi(p.g8 - 128) < 60:
				cliff = maxf(cliff, absf(float(line.call(pair[0], i, j)) - float(line.call(pair[1], i, j))))
			if absi(p.g8 - 128) < 126:      # (a kilometre in and more, as far as the map counts)
				continue
			var whole := true
			for q: Vector2i in [Vector2i(-7, -7), Vector2i(7, -7), Vector2i(-7, 7), Vector2i(7, 7)]:
				whole = whole and ctl.get_pixel(16 * i + 8 + q.x, 16 * j + 8 + q.y).r8 == p.r8
			if not whole:
				continue
			deep += 1
			var b: String = pair[0 if p.g8 < 128 else 1]
			var row: Dictionary = rules["biomes"][b]
			var at := air.get_pixel(i, j)
			var sheet := two[1].get_pixel(i, j)
			var lies: Dictionary = row.get("ice", {})
			kept += int(absf(at.g - float(row["woods"]["share"])) < 0.01 and absf(at.r - float(line.call(b, i, j))) < 1.0
				and sheet.r8 == (255 if lies.get("sheet", false) else 0) and sheet.g8 == (255 if lies.get("ore_veins", false) else 0))
			flats += int((at.a > 0.5) == (b == "xanadu"))
			crossed += int((at.a > 0.5) == (b == "rift"))
	ok("the snow line passes from biome to biome without a step", step < 0.1 * cliff, "%.0f m at most in a cell of %d m" % [step, int(map["cell"])])
	ok("  negative: were each cell its own biome's it would jump", cliff > 100.0, "%.0f m" % cliff)
	ok("deep in a biome the woods, the snow line and the ice are its own", deep > 100 and kept == deep, "%d of %d places" % [kept, deep])
	ok("the woods keep off the flats on Xanadu's ground and on no other: the Rift's floor, lower still, has its jungle", flats == deep, "%d of %d places" % [flats, deep])
	ok("  negative: asked the same of the Rift, they do not", crossed < deep, "%d of %d" % [crossed, deep])

	# the ice by the climate: at the Copper Glacier the model's own frost line, not a number from here
	var cg := Vector2.ZERO
	var most := Vector2(-INF, INF)
	for j in air.get_height():
		for i in air.get_width():
			var p := ctl.get_pixel(16 * i + 8, 16 * j + 8)
			if (map["pairs"][p.r8] as Array)[0 if p.g8 < 128 else 1] == "copper_glacier":
				var h := cold.get_pixel(i, j).r8 * float(map["frost"]["step_m"])
				cg += Vector2(h, 1.0)
				most = Vector2(maxf(most.x, h), minf(most.y, h))
	ok("over the Copper Glacier the frost line moves with the land", cg.y > 100.0 and most.x - most.y > 1000.0 and cg.x / cg.y > 4600.0 and cg.x / cg.y < 5800.0,
		"%.0f to %.0f m, %.0f on the mean" % [most.y, most.x, cg.x / maxf(cg.y, 1.0)])
	var lost: Dictionary = rules.duplicate(true)
	lost["biomes"]["copper_glacier"]["ice_m"] = "climat"
	ok("  negative: a snow line that is neither the climate's nor two heights is caught", faults(lost, pack).size() == 1, ", ".join(faults(lost, pack)))

	# a cap on the walls
	var capped := 0
	for r in ids.size():
		var cap := img.get_pixel(19, r)
		var want: Array = (rules["biomes"][ids[r]]["rock"] as Dictionary).get("cap_m", [])
		capped += int(cap.g > BiomeSoils.NONE - 1.0 if want.is_empty() else is_equal_approx(cap.g, BiomeSoils.drawn_y(rules, want[0])) and is_equal_approx(cap.b, BiomeSoils.drawn_y(rules, want[1])))
	ok("a rock is capped where the rules say, and no other", capped == ids.size() and (rules["biomes"]["labyrinth"]["rock"] as Dictionary).has("cap_m"), "%d of %d" % [capped, ids.size()])
	ok("  negative: read as the row next to it, one is wrong", not is_equal_approx(img.get_pixel(19, ids.find("labyrinth")).g, img.get_pixel(19, ids.find("labyrinth") + 1).g))

	# dry country's grass stands in tufts on the biome's own ground: how much of it is turf goes before the point of the grass's share, two in one number
	var cv_of := {}
	for cv_s: Dictionary in rules["soils"]:
		cv_of[cv_s["id"]] = 1.0 if OS.get_cmdline_user_args().has("--old-meadow") else float(cv_s.get("cover", 1.0))
	var cv_back := 0
	var cv_thin := 0
	var cv_bare := 0
	var cv_fell := 0
	for r in ids.size():
		var cv_b: Dictionary = rules["biomes"][ids[r]]
		var cv_z := img.get_pixel(35, r).b
		var cv_share := float((cv_b["sward"] as Dictionary)["share"])
		var cv_c := float(cv_of[(cv_b["sward"] as Dictionary)["soil"]])
		cv_back += int(absf(2.0 * fposmod(cv_z, 1.0) - cv_share) < 1.0e-4 and absf(floorf(cv_z) / 63.0 - cv_c) < 0.5 / 63.0 + 1.0e-6)
		cv_thin += int(cv_c < 0.99)
		cv_bare += int(absf(cv_z - cv_share) < 1.0e-4)
		cv_fell += int((img.get_pixel(34, r).a > 0.0) == bool((cv_b["high"] as Dictionary).get("broken", str((cv_b["high"] as Dictionary)["soil"]) in ["fines", "gravel"])))
	ok("a sward's share and how much of its ground is its own turf come back out of one number", cv_back == ids.size(), "%d of %d, %d of them thin" % [cv_back, ids.size(), cv_thin])
	ok("  negative: read as the share alone it is wrong everywhere", cv_bare == 0, "%d" % cv_bare)
	ok("the frost's broken rock lies in the patches of a fell-field's high ground and of no other's", cv_fell == ids.size(), "%d of %d" % [cv_fell, ids.size()])

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
