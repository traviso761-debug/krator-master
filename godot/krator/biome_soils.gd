extends RefCounted
## THE BIOMES' SOILS: Greater Xanadu's terrain rules on the ground's shader. What each biome's ground is made of and how each pair
## of neighbours meets is data (data/xanadu-sphere/terrain_rules.json, one row a biome, one row a border); this turns the rows into
## the table the shader reads (shaders/lib/biome_soils.gdshaderinc), with the control map that says which biome is where
## (openworld/xanadu-sphere/tools/bake_terrain_control.py) and the soils' pictures (tools/pack_biome_soils.py).
##
## Off unless asked for: xanadu_open.tscn -- --drawn --soils. Off, the ground is what it was: es_ground.gdshader keeps its code to
## the letter under #else, and switch_on() draws it from a copy that defines BIOME_SOILS.
## The plan: openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md. The checks: tests/xanadu_terrain_rules_test.gd.

const RULES := "res://data/xanadu-sphere/terrain_rules.json"
const MAP := "res://data/xanadu-sphere/terrain_control"
const PACK := "res://data/ground_layers/biome-soils/"
const SLOTS: Array[String] = ["floor", "patch", "hollow", "slope", "scree", "high"]
const COLS := 58
const NONE := 60000.0      # metres, past any mountain (a half float holds it)
const D_STEP := 8.0


static func wanted() -> bool:
	var a := OS.get_cmdline_user_args()
	if a.has("--no-soils"):
		return false
	return a.has("--soils") or KratorGalleryNav.has_arg("--soils")


static func read(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


## a height of the real world (metres above the sea) on the drawn one
static func drawn_y(rules: Dictionary, h: float) -> float:
	var b := float((rules["draw"] as Dictionary)["base_m"])
	return b + (h - b) / sqrt(float((rules["draw"] as Dictionary)["k"]))


## a tile that fits a whole number of times in 64 m: the floating origin moves by 64 m and the shader's camera tile by 1024, so
## the soils lie still through both
static func tile(t: float) -> float:
	return 64.0 / maxf(1.0, roundf(64.0 / t))


const PATCH_SOFT := 0.05      # half the width of a patch's edge, in its noise
const HOLLOW_GRASS := 0.35    # how much of a hollow the turf takes where a biome says nothing


## the level the patches' noise (three octaves about 0.5) must pass to cover `share` of the ground, its edge as soft as PATCH_SOFT:
## the shader's BS_PATCH
static func patch_level(share: float) -> float:
	var s := clampf(share, 0.004, 0.996)
	return 0.5 + 0.085 * log((1.0 - s) / s)


## a rock's four beds in the order the shader takes them. Level beds draw theirs by lot, so the row's order stands. A jointed or a banded
## rock is one field from low to high, so its colours go from dark to light: in the row's order a thin dark bed between two light
## ones draws a line round every patch, a contour map's
static func bed_order(rock: Dictionary) -> Array:
	var at := [0, 1, 2, 3]
	if rock["style"] != "bedded":
		var luma := func(k: int) -> float:
			var c: Array = (rock["beds"] as Array)[k]
			return 0.2126 * float(c[0]) + 0.7152 * float(c[1]) + 0.0722 * float(c[2])
		at.sort_custom(func(p: int, q: int) -> bool: return luma.call(p) < luma.call(q))
	return at


## whether a biome's high soil is a fell-field's rubble or fines: between them lies the rock the frost has broken, the biome's own scree in its patches'
## share ("broken": false in its "high" keeps it out)
static func broken_up(b: Dictionary) -> bool:
	var hi: Dictionary = b["high"]
	return bool(hi.get("broken", str(hi["soil"]) in ["fines", "gravel"]))


static func _lin(hex: String) -> Color:
	return Color(hex).srgb_to_linear()


## the rules as the shader's table: a row a biome, then a row a border in the control map's order
static func table(rules: Dictionary, map: Dictionary, pack: Dictionary) -> Image:
	var ids: Array = map["biomes"]
	var pairs: Array = map["pairs"]
	var img := Image.create_empty(COLS, ids.size() + pairs.size(), false, Image.FORMAT_RGBAF)
	var layer := {}
	for i in (pack["soils"] as Array).size():
		layer[str(((pack["soils"] as Array)[i] as Dictionary)["id"])] = i
	# how much of a stony slope's broken ground a soil shows from afar (lib/biome_soils bs_wide): none where it is blown in ripples or lies in plates
	var broken := {}
	# and how much of the ground where the sward grows it paints itself, near the eye: the rest is the biome's own sand and stones, its tufts on it
	var cover := {}
	for s: Dictionary in rules["soils"]:
		var n: Dictionary = s.get("near", {})
		if s.has("cover") and not OS.get_cmdline_user_args().has("--old-meadow"):
			cover[s["id"]] = float(s["cover"])
		broken[s["id"]] = 0.0 if str(n.get("shape", "lumps")) in ["ripples", "plates"] else minf(0.30 + 0.75 * float(n.get("stones", 0.6)), 1.0)
	# how much of its own colour a stone, a dead cushion or a tussock's red foot keeps in a grass's picture
	var own := {}
	for s: Dictionary in rules["soils"]:
		if s.has("own") and not OS.get_cmdline_user_args().has("--old-meadow"):
			own[s["id"]] = float(s["own"])
	var soil := func(row: int, at: int, s: Dictionary, dark: Color, light: Color, keep: float) -> void:
		var i: int = layer[str(s["soil"])]
		var p: Dictionary = (pack["soils"] as Array)[i]
		var t := float(p["tile"])
		img.set_pixel(at, row, Color(float(i), 1.0 / tile(t), keep, 1.0 / tile(t * 3.37)))
		img.set_pixel(at + 1, row, Color(dark.r, dark.g, dark.b, broken[str(s["soil"])]))
		img.set_pixel(at + 2, row, Color(light.r, light.g, light.b, float(p["rough"])))
	var hue := func(id: String) -> Color:
		var h: Array = ((pack["soils"] as Array)[layer[id]] as Dictionary)["hue"]
		return Color(float(h[0]), float(h[1]), float(h[2]))
	# a soil's colour from afar: its picture's mean tone over its own two colours, a share of the picture's mean hue left in
	var mean := func(s: Dictionary) -> Color:
		var p: Dictionary = (pack["soils"] as Array)[layer[str(s["soil"])]]
		var g := _lin(s["dark"]).lerp(_lin(s["light"]), float(pack["tone"]))
		var l := 0.2126 * g.r + 0.7152 * g.g + 0.0722 * g.b
		return g.lerp((hue.call(str(s["soil"])) as Color) * l, float(s["keep"]))
	for r in ids.size():
		var b: Dictionary = (rules["biomes"] as Dictionary)[ids[r]]
		for k in SLOTS.size():
			var s: Dictionary = b[SLOTS[k]]
			soil.call(r, 3 * k, s, _lin(s["dark"]), _lin(s["light"]), float(s["keep"]))
			img.set_pixel(41 + k, r, mean.call(s))
		# and trodden bare, where a trail runs (krator/land_ways.gd): its mean stands where bs_mean looks for it
		var way: Dictionary = b.get("path", b["slope"])
		soil.call(r, 48, way, _lin(way["dark"]), _lin(way["light"]), float(way["keep"]))
		img.set_pixel(57, r, mean.call(way))
		var rock: Dictionary = b["rock"]
		var grey := Color(0.1, 0.1, 0.1)
		# a rock's colours are its beds', found at the pixel: here stand its pictures' mean hues, for where the pictures are not read
		soil.call(r, 18, rock, grey, hue.call(rock["soil"]), float(rock["keep"]))
		soil.call(r, 21, {"soil": rock["with"]}, grey, hue.call(rock["with"]), float(rock["keep"]))
		var sw: Dictionary = b["sward"]
		# (a grass is dyed with the biome's two greens and an eighth of its picture's own hue; but what in the picture is far from its mean hue, which stands
		# here, keeps more of its own: with an eighth all over, as it was, the stones and the dead cushions in a turf were green too, the whole one even paint)
		soil.call(r, 24, sw, grey, hue.call(str(sw["soil"])) if own.has(sw["soil"]) else Color(9.0, 9.0, 9.0), own.get(sw["soil"], 0.12))
		var up: Array[float] = [0.0]
		var all := Color(0.0, 0.0, 0.0)
		var order := bed_order(rock)
		for k in 4:
			var c: Array = (rock["beds"] as Array)[order[k]]
			var bed := Color(float(c[0]), float(c[1]), float(c[2]))
			var share := float((rock["shares"] as Array)[order[k]])
			up.append(up[k] + share)
			all += bed * share
			img.set_pixel(27 + k, r, bed)
		var cap: Array = rock.get("cap_m", [])
		img.set_pixel(19, r, Color(float((rock["shares"] as Array)[int(rock["on_bed"])]), NONE if cap.is_empty() else drawn_y(rules, float(cap[0])),
			NONE + 1000.0 if cap.is_empty() else drawn_y(rules, float(cap[1]))))
		img.set_pixel(39, r, Color(up[1], up[2], up[3], float(order.find(int(rock["on_bed"])))))
		img.set_pixel(40, r, all)
		var sl: Array = (b["slope"] as Dictionary)["deg"]
		var sc: Array = (b["scree"] as Dictionary)["deg"]
		var rk: Array = rock["deg"]
		img.set_pixel(31, r, Color(_cos(sl[0]), _cos(sl[1]), _cos(sc[0]), _cos(sc[1])))
		img.set_pixel(32, r, Color(_cos(rk[0]), _cos(rk[1]), float(rock["bed_m"]), {"bedded": 1.0, "jointed": 0.0, "banded": -1.0}[rock["style"]]))
		img.set_pixel(33, r, Color(drawn_y(rules, float((b["high_m"] as Array)[0])), drawn_y(rules, float((b["high_m"] as Array)[1])),
			float((b["hollow"] as Dictionary)["share"]), _cos((b["hollow"] as Dictionary)["level_deg"]) if (b["hollow"] as Dictionary).has("level_deg")
			else -float((b["hollow"] as Dictionary).get("grass", HOLLOW_GRASS))))      # (under any slope's cosine; and how much of it the turf takes)
		var pt: Dictionary = b["patch"]
		var lv := patch_level(float(pt["share"]))
		# (below nothing where the high soil is no fell-field's, which has the biome's scree lying in the same patches)
		img.set_pixel(34, r, Color(lv - PATCH_SOFT, lv + PATCH_SOFT, 1.0 / float(pt["size_m"]), float(pt.get("drawn_out", 1.0)) * (1.0 if broken_up(b) else -1.0)))
		# (the grass's share, halved, and before the point how much of the ground under it is its own turf, in sixty-thirds)
		img.set_pixel(35, r, Color(float((sw["rain_mm"] as Array)[0]), float((sw["rain_mm"] as Array)[1]),
			0.5 * float(sw["share"]) + roundf(63.0 * float(cover.get(sw["soil"], 1.0))),
			deg_to_rad(float(pt.get("along_deg", 0.0)))))
		img.set_pixel(36, r, Color(float((sw["lush_mm"] as Array)[0]), float((sw["lush_mm"] as Array)[1]),
			drawn_y(rules, float((sw["to_m"] as Array)[0])), drawn_y(rules, float((sw["to_m"] as Array)[1]))))
		img.set_pixel(37, r, _lin(sw["dry"]))
		img.set_pixel(38, r, _lin(sw["lush"]))
	for i in pairs.size():
		var row := ids.size() + i
		var e := border(rules, pairs[i])
		var c: Dictionary = (rules["carriers"] as Dictionary)[e["carried_by"]]
		var bw := float(c["between_m"]) if c.has("between_m") else float(e["band_m"]) * float(c["between_of_band"])
		var ln := line_of(e, c)
		var bt: Variant = e.get("between")
		img.set_pixel(0, row, Color(float(ids.find(e["a"])), float(ids.find(e["b"])), ln[0], ln[1]))
		img.set_pixel(1, row, Color(ln[2], float((bt as Dictionary)["share"]) if bt is Dictionary else 0.0, bw, 0.0))
		if bt is Dictionary:
			var q: Dictionary = bt
			soil.call(row, 2, q, _lin(q["dark"]), _lin(q["light"]), float(q["keep"]))
			img.set_pixel(5, row, mean.call(q))
	return img


## a border's line, by its carrier: how many metres it wanders, one over the size of its bends, how many metres soft it is
static func line_of(e: Dictionary, c: Dictionary) -> PackedFloat32Array:
	var band := float(e["band_m"])
	return PackedFloat32Array([float(c["edge_m"]) if c.has("edge_m") else band * float(c["edge_of_band"]),
		1.0 / (float(c["edge_size_m"]) if c.has("edge_size_m") else float(e.get("size_m", 140.0))),
		float(c["soft_m"]) if c.has("soft_m") else band * float(c["soft_of_band"])])


## the real height where the warmest month of the year stays at 0 C, by the scale model: a pixel a cell of 1,024 m, in the map's own
## steps (r8 times frost.step_m)
static func frost(map: Dictionary) -> Image:
	var f: Dictionary = map["frost"]
	var n: Array = f["n"]
	return Image.create_from_data(int(n[0]), int(n[1]), false, Image.FORMAT_L8,
		Marshalls.base64_to_raw(f["zlib"]).decompress(int(n[0]) * int(n[1]), FileAccess.COMPRESSION_DEFLATE))


## the woods, the snow and the ice as two smooth maps over the control map's box. The first in drawn metres: r the height snow lies from,
## g the woods' share, b how high they reach, a 1 where they keep off the lake's flats. The second: r how much of the year-round snow is a
## glacier's, g the ore in its ice. Mixed at the pixel from its two nearest biomes they stepped wherever the second of the two changed, in
## panels of 64 m. world: the tree line and the snow line of a row that has none of its own (Xanadu)
static func climate(rules: Dictionary, map: Dictionary, ctl: Image, world: Vector2) -> Array[Image]:
	var cold := frost(map)
	var step := float((map["frost"] as Dictionary)["step_m"])
	var of := {}
	var sheet := {}
	for id: String in map["biomes"]:
		var b: Dictionary = rules["biomes"][id]
		var wd: Dictionary = b["woods"]
		var lie: Dictionary = b.get("ice", {})
		var at: Variant = b["ice_m"]
		of[id] = Color(world.y, float(wd["share"]), world.x if wd["to_m"] == null else minf(world.x, drawn_y(rules, float(wd["to_m"]))),
			1.0 if wd.get("off_the_flats", false) else 0.0)
		if at is Array:
			of[id].r = minf(world.y, drawn_y(rules, 0.5 * (float((at as Array)[0]) + float((at as Array)[1]))))
		sheet[id] = Color(1.0 if lie.get("sheet", false) else 0.0, 1.0 if lie.get("ore_veins", false) else 0.0, 0.0)
	var air := Image.create_empty(ctl.get_width() / 8, ctl.get_height() / 8, false, Image.FORMAT_RGBAF)
	var ice := Image.create_empty(air.get_width(), air.get_height(), false, Image.FORMAT_RG8)
	for j in air.get_height():
		for i in air.get_width():
			var p := ctl.get_pixel(8 * i + 4, 8 * j + 4)
			var id: String = ((map["pairs"] as Array)[p.r8] as Array)[0 if p.g8 < 128 else 1]
			var c: Color = of[id]
			if rules["biomes"][id]["ice_m"] is String:      # "climate"
				c.r = minf(world.y, drawn_y(rules, cold.get_pixel(i / 2, j / 2).r8 * step))
			air.set_pixel(i, j, c)
			ice.set_pixel(i, j, sheet[id])
	air.shrink_x2()      # the mean of four: a cell of 1,024 m, and the shader reads between the cells
	ice.shrink_x2()
	return [air, ice]


static func _cos(deg: Variant) -> float:
	return cos(deg_to_rad(float(deg)))


## the border's rule for a pair of the control map: [a, b, its carrier or "default"]
static func border(rules: Dictionary, pair: Array) -> Dictionary:
	for e_v: Variant in rules["borders"]:
		var e: Dictionary = e_v
		if e["a"] == pair[0] and e["b"] == pair[1]:
			return e
	var d: Dictionary = (rules["border_default"] as Dictionary).duplicate()
	d["a"] = pair[0]
	d["b"] = pair[1]
	return d


static func _array(pack: Dictionary, part: String, role: String) -> Texture2DArray:
	var soils: Array = (pack["soils"] as Array) + (pack["wide"] if wide(pack) else [])
	var img: Array[Image] = []
	img.resize(soils.size())
	var one := func(i: int) -> void:
		img[i] = KratorCook.image_file("%stex/%s_%s.webp" % [PACK, (soils[i] as Dictionary)["id"], part], role, true)
	one.call(0)      # the engine's first image work alone (krator/kmat.gd prefetch says why), then every core
	const KWorkers := preload("res://krator/kworkers.gd")
	KWorkers.join_group(KWorkers.group(func(i: int) -> void: one.call(i + 1), soils.size() - 1, -1, false, "biome soils"))
	if img.any(func(q: Image) -> bool: return q == null):
		return null
	var a := Texture2DArray.new()
	return a if a.create_from_images(img) == OK else null


## has the pack the wide pictures, a rock wall, a meadow and a stony slope (tools/hero_ground/bake_wide.py), whose layers come after the soils'?
## --no-wide-ground: the ground without them, as it was
static func wide(pack: Dictionary) -> bool:
	return (pack.get("wide", []) as Array).size() == 3 and not OS.get_cmdline_user_args().has("--no-wide-ground")


## the ground drawn by the rules. off: the scene's origin in the sphere's frame (region.off); maps: it can also draw the rules' own maps
## (bs_debug, tests/xanadu_terrain_look.gd); map_at: another drawn land's control map (data/se-basins/terrain_control). {} and a warning when
## a file is missing
static func switch_on(mat: ShaderMaterial, off: Vector2, maps := false, map_at := MAP) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var rules := read(RULES)
	var map := read(map_at + ".json")
	var pack := read(PACK + "soils.json")
	var ctl := Image.load_from_file(map_at + ".png")
	if rules.is_empty() or map.is_empty() or pack.is_empty() or ctl == null:
		push_warning("biome_soils: a file is missing (openworld/xanadu-sphere/tools/bake_terrain_control.py, godot/tools/pack_biome_soils.py)")
		return {}
	var calm := "" if OS.get_cmdline_user_args().has("--soil-weave") else "calm_"      # (KratorCook.calm: no weave of them from the air)
	var colour := _array(pack, "c", calm + "albedo")
	var lean := _array(pack, "n", calm + "data")
	if colour == null or lean == null:
		push_warning("biome_soils: the soils' pictures will not load (git lfs pull, or godot/tools/pack_biome_soils.py)")
		return {}
	var sh := Shader.new()
	sh.code = build_code(mat.shader.code, maps)
	mat.shader = sh
	var tex := ImageTexture.create_from_image(ctl)
	var tb := table(rules, map, pack)
	tb.convert(Image.FORMAT_RGBAH)      # read some thirty times a pixel: half floats are half the bytes, and hold it
	var bx: Array = map["box"]
	mat.set_shader_parameter("bs_c", colour)
	mat.set_shader_parameter("bs_n", lean)
	mat.set_shader_parameter("bs_wide_at", (pack["soils"] as Array).size() if wide(pack) else -1)
	mat.set_shader_parameter("bs_crumbs", 0.0 if OS.get_cmdline_user_args().has("--hard-edges") else 1.0)
	mat.set_shader_parameter("bs_sheen", 1.0 if OS.get_cmdline_user_args().has("--old-ground-light") else 0.35)
	mat.set_shader_parameter("bs_back", 2.0 if OS.get_cmdline_user_args().has("--old-ground-light") else 0.25)
	mat.set_shader_parameter("bs_map_id", tex)
	mat.set_shader_parameter("bs_map", tex)
	mat.set_shader_parameter("bs_box", Vector4(float(bx[0]) - off.x, float(bx[1]) - off.y, 1.0 / (float(bx[2]) - float(bx[0])), 1.0 / (float(bx[3]) - float(bx[1]))))
	mat.set_shader_parameter("bs_cell", float(map["cell"]))
	mat.set_shader_parameter("bs_rules", ImageTexture.create_from_image(tb))
	mat.set_shader_parameter("bs_pairs", (map["biomes"] as Array).size())
	var tree := _height(mat, "tree_line", NONE)
	var air := climate(rules, map, ctl, Vector2(tree, minf(_height(mat, "snow_line", NONE), tree + 400.0)))
	air[0].convert(Image.FORMAT_RGBAH)
	mat.set_shader_parameter("bs_climate", ImageTexture.create_from_image(air[0]))
	mat.set_shader_parameter("bs_ice_map", ImageTexture.create_from_image(air[1]))
	return {"biomes": (map["biomes"] as Array).size(), "borders": (map["pairs"] as Array).size(), "soils": (pack["soils"] as Array).size(),
		"ms": Time.get_ticks_msec() - t0}


# a height the host has set on the ground's material; none, or one past any mountain: NONE
static func _height(mat: ShaderMaterial, k: String, none: float) -> float:
	var v: Variant = mat.get_shader_parameter(k)
	return none if v == null else minf(float(v), none)


static func build_code(code: String, maps := false) -> String:
	return code.replace("shader_type spatial;", "shader_type spatial;\n#define BIOME_SOILS" + ("\n#define BIOME_SOILS_MAPS" if maps else ""))


## the control map read on the CPU: at a point of the sphere's frame the biome whose ground it is, the nearest other, and the
## metres to their line (the tests; later the plants, so they change where the soil does)
static func at(map: Dictionary, img: Image, x: float, z: float) -> Dictionary:
	var bx: Array = map["box"]
	var c := float(map["cell"])
	var i := clampi(int(floorf((x - float(bx[0])) / c)), 0, img.get_width() - 1)
	var j := clampi(int(floorf((z - float(bx[1])) / c)), 0, img.get_height() - 1)
	var p := img.get_pixel(i, j)
	var pr: Array = (map["pairs"] as Array)[p.r8]
	var d := (float(p.g8) - 128.0) * D_STEP
	return {"own": pr[0] if d < 0.0 else pr[1], "other": pr[1] if d < 0.0 else pr[0], "metres": absf(d), "rain": p.a8 * 16.0, "dished": (p.b8 - 128.0) / 127.0}
