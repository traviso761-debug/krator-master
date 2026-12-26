extends RefCounted
## WHAT LIES WHERE, ON THE PROCESSOR: the biomes' rules (data/xanadu-sphere/terrain_rules.json) read for whatever is planted or strewn on
## the ground, by the same map, the same noises and the same limits as the ground's own shader (shaders/lib/biome_soils.gdshaderinc
## bs_ground), so a blade stands where the ground is painted green and a stone where it is painted scree. The two finest of the shader's
## noises (its edges at one metre and at a third of one) are left out: nothing is planted by them.
##
## Read only once it is set up: any worker may ask it. tests/xanadu_near_ground_test.gd holds it against the maps the card draws.

const BiomeSoils := preload("res://krator/biome_soils.gd")
const GRASS_EDGE := 0.100             # biome_soils.gdshaderinc BS_GRASS
const MACRO := 0.0035                 # es_ground.gdshader macro_scale
const LEAF := 0.6                     # `woods.green` where a biome names none
const LEAF_HUE := 72.0                # degrees: the yellowest green a leaf is drawn to
const LEAF_LIGHT := 0.136             # and the lightest (linear): turf's by Lake Erehwon
## which of the loose rocks' looks (krator/rocks) a biome's rock is nearest to; its colour is the biome's own
const LOOSE := {"granite": "granite", "gneiss": "granite", "mirror": "granite", "megabreccia": "granite", "basalt": "basalt", "flowband": "basalt",
	"redbed": "redsand", "badland": "sandstone", "tuff": "sandstone"}

## a biome's numbers as the shader's table has them, and what the plants ask besides
class Row:
	extends RefCounted
	var id := ""
	var slope := Vector2.ZERO         # the cosines its slope soil comes in between, its scree, its bare rock
	var scree := Vector2.ZERO
	var rock := Vector2.ZERO
	var high := Vector2.ZERO          # drawn heights its high soil comes in between
	var hollow := 0.0
	var damp := 0.35             # how much of a hollow the grass takes, where it grows at all
	var level := -1.0
	var rain := Vector2.ZERO          # its grass
	var share := 0.0
	var lush := Vector2.ZERO
	var to := Vector2.ZERO
	var dry := Color.BLACK
	var green := Color.BLACK
	var cover := 1.0                  # how much of the ground it grows on is its own turf: the rest is what lies there (the soil's `cover`)
	var tall := 0.0                   # metres a tussock of its grass stands (the soil's `near.grass`)
	var leaf := 0.0                   # how far a green leaf goes to the grass's own green (`woods.green`)
	var woods := 0.0                  # how many trees it has beside the fullest woods, 0 to 1, and the drawn heights they end between
	var woods_to := Vector2(INF, INF)
	var face := 0.0                   # the cosine past which its ground is bare rock
	var beds := false                 # whether that rock is laid in level beds
	var crags := 0.3                  # how many of its knolls bear standing rock (`land.crags`)
	var loose := "granite"            # LOOSE
	var stone := Color.GRAY           # (sRGB) its rock, its floor, its slopes, its scree
	var floor_c := Color.GRAY
	var slope_c := Color.GRAY
	var scree_c := Color.GRAY
	var stones := PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])      # how stony (0 to 1) its floor and patches are, its hollow, slope, scree and high soil, its grass
	var rubble := PackedColorArray()  # (linear) its scree's dark and light, then its rock's beds
	var upto := PackedFloat32Array()  # the beds' shares, added up

	## the colour (linear) of one loose stone, as the near ground's stones take theirs (shaders/near/near_stone): of its scree, and now and then
	## a piece of one of its beds. a, b, c: three draws, 0 to 1
	func stone_of(a: float, b: float, c: float) -> Color:
		if a < 0.28 and not upto.is_empty():
			for k in upto.size():
				if b < upto[k]:
					return rubble[2 + k]
		return rubble[0].lerp(rubble[1], 0.15 + 0.85 * c)

	## the colour (linear) of one crag, a and b two draws from 0 to 1: that of one of its beds, by their shares, and some of the whole's: a crag
	## is of one rock, and its neighbour may be of another
	func rock_of(a: float, b: float) -> Color:
		var whole := stone.srgb_to_linear()
		for k in upto.size():
			if a * upto[upto.size() - 1] <= upto[k]:
				return rubble[2 + k].lerp(whole, 0.15 + 0.45 * b)
		return whole

	## and of the soil it lies in, on ground whose normal stands `up` high
	func soil_of(up: float) -> Color:
		return floor_c.srgb_to_linear().lerp(slope_c.srgb_to_linear(), smoothstep(slope.x, slope.y, up)).lerp(scree_c.srgb_to_linear(), smoothstep(scree.x, scree.y, up))


var off := Vector2.ZERO               # the scene's origin in the sphere's frame
var ids: Array = []
var rows: Array[Row] = []
var _pairs := PackedInt32Array()      # pair -> its two rows, by twos
var _band := PackedFloat32Array()     # pair -> the metres its line wanders, that wander's scale, how soft it is, by threes
var _px := PackedByteArray()          # the control map: pair, metres, dish, rain
var _w := 0
var _h := 0
var _x0 := 0.0
var _z0 := 0.0
var _cell := 64.0


## the rules for a world whose scene origin lies at `at` in the sphere's frame; null when a file is missing. map_at: another drawn
## land's control map
static func make(at: Vector2, map_at := BiomeSoils.MAP) -> RefCounted:
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	var map := BiomeSoils.read(map_at + ".json")
	var img := Image.load_from_file(map_at + ".png")
	if rules.is_empty() or map.is_empty() or img == null:
		return null
	var o: RefCounted = (load("res://krator/biome_lie.gd") as GDScript).new()
	o.call("_read", rules, map, img, at)
	return o


func _read(rules: Dictionary, map: Dictionary, img: Image, at: Vector2) -> void:
	off = at
	ids = map["biomes"]
	var tall := {}
	var many := {}
	var cover := {}
	for s: Dictionary in rules["soils"]:
		var nr: Dictionary = s.get("near", {})
		tall[s["id"]] = float((nr.get("grass", {}) as Dictionary).get("tall_m", 0.3))
		many[s["id"]] = float(nr.get("stones", 0.35))      # (rock laid as a soil, as krator/near_ground.gd soils_table has it)
		if s.has("cover") and not OS.get_cmdline_user_args().has("--old-meadow"):
			cover[s["id"]] = float(s["cover"])
	for id: String in ids:
		var b: Dictionary = (rules["biomes"] as Dictionary)[id]
		var r := Row.new()
		r.id = id
		r.slope = _cosines((b["slope"] as Dictionary)["deg"])
		r.scree = _cosines((b["scree"] as Dictionary)["deg"])
		r.high = _heights(rules, b["high_m"])
		var ho: Dictionary = b["hollow"]
		r.hollow = float(ho["share"])
		r.damp = float(ho.get("grass", BiomeSoils.HOLLOW_GRASS))
		r.level = cos(deg_to_rad(float(ho["level_deg"]))) if ho.has("level_deg") else -1.0
		var sw: Dictionary = b["sward"]
		r.rain = Vector2(float((sw["rain_mm"] as Array)[0]), float((sw["rain_mm"] as Array)[1]))
		r.share = float(sw["share"])
		r.lush = Vector2(float((sw["lush_mm"] as Array)[0]), float((sw["lush_mm"] as Array)[1]))
		r.to = _heights(rules, sw["to_m"])
		r.dry = Color(sw["dry"]).srgb_to_linear()
		r.green = Color(sw["lush"]).srgb_to_linear()
		r.tall = float(tall.get(sw["soil"], 0.3))
		r.cover = float(cover.get(sw["soil"], 1.0))
		var wd: Dictionary = b["woods"]
		r.leaf = float(wd.get("green", LEAF))
		r.woods = clampf(1.6 * float(wd["share"]), 0.0, 1.0)
		if wd["to_m"] != null and r.woods > 0.0:
			r.woods_to = _heights(rules, [float(wd["to_m"]) - 250.0, float(wd["to_m"]) + 150.0])
		var rk: Dictionary = b["rock"]
		r.rock = _cosines(rk["deg"])
		r.face = 0.5 * (r.rock.x + r.rock.y)
		r.beds = str(rk["style"]) == "bedded"
		r.crags = float((b.get("land", {}) as Dictionary).get("crags", 0.3))
		var c := Color(0.0, 0.0, 0.0)
		var sum := 0.0
		r.rubble.append(Color((b["scree"] as Dictionary)["dark"]).srgb_to_linear())
		r.rubble.append(Color((b["scree"] as Dictionary)["light"]).srgb_to_linear())
		for k in (rk["beds"] as Array).size():
			var bed: Array = (rk["beds"] as Array)[k]
			c += Color(float(bed[0]), float(bed[1]), float(bed[2])) * float((rk["shares"] as Array)[k])
			sum += float((rk["shares"] as Array)[k])
			r.rubble.append(Color(float(bed[0]), float(bed[1]), float(bed[2])))
			r.upto.append(sum)
		c.a = 1.0
		r.stone = c.linear_to_srgb()
		r.loose = LOOSE.get(rk["soil"], "granite")
		r.floor_c = _mean(b["floor"])
		r.slope_c = _mean(b["slope"])
		r.scree_c = _mean(b["scree"])
		var pt: Dictionary = b["patch"]
		var up_there := float(many[(b["high"] as Dictionary)["soil"]])
		if BiomeSoils.broken_up(b):
			up_there = lerpf(up_there, float(many[(b["scree"] as Dictionary)["soil"]]), float(pt["share"]))
		r.stones = PackedFloat32Array([lerpf(float(many[(b["floor"] as Dictionary)["soil"]]), float(many[pt["soil"]]), float(pt["share"])), float(many[ho["soil"]]),
			float(many[(b["slope"] as Dictionary)["soil"]]), float(many[(b["scree"] as Dictionary)["soil"]]), up_there, float(many[sw["soil"]])])
		rows.append(r)
	for p: Array in map["pairs"]:
		_pairs.append(ids.find(p[0]))
		_pairs.append(ids.find(p[1]))
		var e := BiomeSoils.border(rules, p)
		var c: Dictionary = (rules["carriers"] as Dictionary)[e["carried_by"]]
		_band.append_array(BiomeSoils.line_of(e, c))
	var q := img.duplicate() as Image
	q.convert(Image.FORMAT_RGBA8)
	_px = q.get_data()
	_w = q.get_width()
	_h = q.get_height()
	_x0 = float((map["box"] as Array)[0])
	_z0 = float((map["box"] as Array)[1])
	_cell = float(map["cell"])


static func _cosines(deg: Array) -> Vector2:
	return Vector2(cos(deg_to_rad(float(deg[0]))), cos(deg_to_rad(float(deg[1]))))


static func _mean(soil: Dictionary) -> Color:
	return Color(soil["dark"]).srgb_to_linear().lerp(Color(soil["light"]).srgb_to_linear(), 0.45).linear_to_srgb()


static func _heights(rules: Dictionary, m: Array) -> Vector2:
	return Vector2(BiomeSoils.drawn_y(rules, float(m[0])), BiomeSoils.drawn_y(rules, float(m[1])))


# es_ground.gdshader hsh and vn, bit for bit (xanadu/xa_bushes.gd has them too)
static func _hf(h: int) -> float:
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	return float((h ^ (h >> 16)) & 16777215) / 16777215.0


static func vn(x: float, z: float) -> float:
	var i := floorf(x)
	var j := floorf(z)
	var u := x - i
	var v := z - j
	u = u * u * (3.0 - 2.0 * u)
	v = v * v * (3.0 - 2.0 * v)
	var x0 := (int(i) * 73856093) & 0xFFFFFFFF
	var x1 := (x0 + 73856093) & 0xFFFFFFFF
	var z0 := (int(j) * 19349663) & 0xFFFFFFFF
	var z1 := (z0 + 19349663) & 0xFFFFFFFF
	return lerpf(lerpf(_hf(x0 ^ z0), _hf(x1 ^ z0), u), lerpf(_hf(x0 ^ z1), _hf(x1 ^ z1), u), v)


static func _torn(s: float, rag: float, torn: float) -> float:
	s = clampf(s, 1.0e-4, 0.9999)
	return 1.0 / (1.0 + exp(-(log(s / (1.0 - s)) * sqrt(1.0 + torn * torn) + 9.2 * torn * rag)))


static func _short(s: float, torn: float) -> float:
	return clampf((s - 0.5) * (1.0 + 0.67 * torn) + 0.5, 0.0, 1.0)


## the place's two biomes: x the first's row, y the second's, z the second's share of the soils (0 to 1), w the metres to their line.
## x, z: the scene's
func biomes(x: float, z: float) -> Vector4:
	var f3 := vn(0.180 * x + 0.312 * z + 17.0, 0.180 * z - 0.312 * x + 3.0) - 0.5
	var n6 := vn(0.096 * x - 0.128 * z + 11.0 + f3 * 0.65, 0.128 * x + 0.096 * z + 37.0 - f3 * 0.5) - 0.5
	var n16 := vn(0.0496 * x + 0.0372 * z + 3.0 + n6 * 0.65, -0.0372 * x + 0.0496 * z + 71.0 - n6 * 0.5) - 0.5
	return _pair(x, z, n6, n16, _drift(x, z, n16, vn(x * MACRO, z * MACRO) * 0.6 + vn(x * MACRO * 3.7, z * MACRO * 3.7) * 0.4 - 0.5))


# the noise of the forty-metre drifts (lib/biome_soils bs_ground's n40), from the finer one that bends it and the broad one
static func _drift(x: float, z: float, n16: float, macro: float) -> float:
	return vn(0.0216 * x - 0.0105 * z + 31.0 + n16 * 0.5 + macro * 1.1, 0.0105 * x + 0.0216 * z + 7.0 - n16 * 0.4 + macro * 1.3) - 0.5


func _pair(x: float, z: float, n6: float, n16: float, n40: float) -> Vector4:
	var gx := (x + off.x - _x0) / _cell
	var gz := (z + off.y - _z0) / _cell
	var j := n40 + 0.5 * n16 + 0.3 * n6
	var at := (clampi(floori(gz - 1.6 * j), 0, _h - 1) * _w + clampi(floori(gx + 1.6 * j), 0, _w - 1)) * 4
	var pr: int = _px[at]
	var ra := _pairs[pr * 2]
	var rb := _pairs[pr * 2 + 1]
	var wander := _band[pr * 3]
	var soft := _band[pr * 3 + 2]
	var d := (float(_px[at + 1]) - 128.0) * 8.0
	if absf(d) < wander + 2.55 * soft + 4.0 * _cell:
		d = _line(gx, gz, pr, ra, rb)
	var k := 0.0 if d < 0.0 else 1.0
	if absf(d) < wander + 2.55 * soft:
		var s := _band[pr * 3 + 1]
		var bn := (0.68 * vn(x * s + 5.1, z * s + 9.7) + 0.32 * vn(x * s * 3.3 + 1.7, z * s * 3.3 + 4.9) - 0.5) * 3.0
		k = _short(smoothstep(-soft, soft, d + wander * clampf(bn, -1.0, 1.0) + soft * (n16 + 0.8 * n6)), 2.5)
	return Vector4(ra, rb, k, d)


# the metres to the line of the pair (a, b), as bs_line reads them: a cell of another pair signs its metres for its own two
func _line(gx: float, gz: float, pr: int, a: int, b: int) -> float:
	var i := floori(gx - 0.5)
	var j := floori(gz - 0.5)
	var fx := gx - 0.5 - float(i)
	var fz := gz - 0.5 - float(j)
	var sum := 0.0
	var got := 0.0
	for k in 4:
		var ox := k & 1
		var oz := k >> 1
		var at := (clampi(j + oz, 0, _h - 1) * _w + clampi(i + ox, 0, _w - 1)) * 4
		var w := (fx if ox == 1 else 1.0 - fx) * (fz if oz == 1 else 1.0 - fz) + 1.0e-4
		var d := (float(_px[at + 1]) - 128.0) * 8.0
		var kr: int = _px[at]
		if kr != pr:
			var own := _pairs[kr * 2] if d < 0.0 else _pairs[kr * 2 + 1]
			if own != a and own != b:
				continue
			d = -absf(d) if own == a else absf(d)
		sum += d * w
		got += w
	return sum / got if got > 0.0 else 0.0


## how much of the ground here is grass (0 to 1), its colour (linear), how tall it stands (metres) and how stony the place is (0 to 1):
## [share, r, g, b, lush, tall, stony]. x, z: the scene's; y its drawn height, up how level it lies (the normal's y), wet the land's own wetness
func grass(x: float, z: float, y: float, up: float, wet: float) -> PackedFloat32Array:
	var f3 := vn(0.180 * x + 0.312 * z + 17.0, 0.180 * z - 0.312 * x + 3.0) - 0.5
	var n6 := vn(0.096 * x - 0.128 * z + 11.0 + f3 * 0.65, 0.128 * x + 0.096 * z + 37.0 - f3 * 0.5) - 0.5
	var n16 := vn(0.0496 * x + 0.0372 * z + 3.0 + n6 * 0.65, -0.0372 * x + 0.0496 * z + 71.0 - n6 * 0.5) - 0.5
	var macro := vn(x * MACRO, z * MACRO) * 0.6 + vn(x * MACRO * 3.7, z * MACRO * 3.7) * 0.4 - 0.5
	var n40 := _drift(x, z, n16, macro)
	var p := _pair(x, z, n6, n16, n40)
	var gx := (x + off.x - _x0) / _cell
	var gz := (z + off.y - _z0) / _cell
	var dish := _smooth(gx, gz, 2) / 127.5 - 1.0
	var rain := _smooth(gx, gz, 3) * 16.0
	var qx := x + n40 * 26.0 + n16 * 5.0
	var qz := z + n16 * 6.0 - n40 * 17.0
	var gn := 0.55 * vn(qx * 0.017 + 7.0, qz * 0.017 + 2.0) + 0.45 * vn(qx * 0.075 + 1.0, qz * 0.075 + 8.0)
	var fray := 0.6 * f3      # (the soils' edges at a few metres; what the ground tears them with at one and under is left out here)
	var up_j := clampf(up + n16 * 0.05 + n40 * 0.05 + fray * 0.11, 0.0, 1.0)
	var yj := y + macro * 150.0 + n40 * 40.0
	var low := smoothstep(0.10, 0.62, dish + n40 * 0.5)
	var bog := smoothstep(0.35, 0.8, wet + n40 * 0.6 + n16 * 0.3 + fray * 0.5)
	var lush := 0.35 * dish + (gn - 0.5) * 1.1 + fray * 0.5 + wet * 0.4
	gn -= 0.34 * fray + 0.15 * n6
	var rag := 0.58 * n40 + 0.41 * n16 + 0.35 * n6 + 0.48 * fray
	var out := PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	for s in 2:
		var ks := 1.0 - p.z if s == 0 else p.z
		if ks <= 0.003:
			continue
		var r := rows[int(p.x) if s == 0 else int(p.y)]
		var on := _soils(r, up, up_j, yj, low, bog, rag)
		var gc := clampf((r.share * smoothstep(r.rain.x, r.rain.y, rain) + 0.12 * dish) * (1.0 - smoothstep(r.to.x, r.to.y, yj)), 0.004, 0.996)
		var gt := 0.5 + GRASS_EDGE * log(gc / (1.0 - gc))
		var core := _torn(maxf(low * r.hollow, bog) * (1.0 - r.damp), rag, 2.5)      # (the lowest middle of a hollow grows none)
		var g := lerpf(smoothstep(gn - 0.06, gn + 0.06, gt), gc, 0.30) * (on.x + on.z * 0.75 + on.y * (1.0 - core))
		var q := r.stones
		var high := maxf(1.0 - _short(1.0 - smoothstep(r.rock.y, r.rock.x, up_j), 2.5) - on.x - on.y - on.z - on.w, 0.0)
		out[6] += lerpf(on.x * q[0] + on.y * q[1] + on.z * q[2] + on.w * q[3] + high * q[4], q[5], g * r.cover) * ks
		var lu := clampf(smoothstep(r.lush.x, r.lush.y, rain) + lush, 0.0, 1.0)
		out[0] += g * ks
		out[1] += lerpf(r.dry.r, r.green.r, lu) * ks
		out[2] += lerpf(r.dry.g, r.green.g, lu) * ks
		out[3] += lerpf(r.dry.b, r.green.b, lu) * ks
		out[4] += lu * ks
		out[5] += r.tall * ks
	return out


# the shares of a row's soils at a place, as the ground's shader deals them (lib/biome_soils bs_ground): x its floor and patches, y its
# hollow, z its slope, w its scree; what is left of them is its high soil and its bare rock
static func _soils(r: Row, up: float, up_j: float, yj: float, low: float, bog: float, rag: float) -> Vector4:
	var rest := 1.0 - _short(1.0 - smoothstep(r.rock.y, r.rock.x, up_j), 2.5)
	var sc := _short(1.0 - smoothstep(r.scree.y, r.scree.x, up_j), 2.5) * rest
	rest -= sc
	var sl := _short(1.0 - smoothstep(r.slope.y, r.slope.x, up_j), 2.5) * rest
	rest -= sl
	var hk := _torn(smoothstep(r.high.x, r.high.y, yj), rag, 2.5)
	sl *= 1.0 - hk
	rest *= 1.0 - hk
	var ho := _torn(maxf(low * r.hollow, bog), rag, 2.5) * rest * smoothstep(r.level, r.level + 0.0085, up)
	return Vector4(rest - ho, ho, sl, sc)


## one of the control map's four numbers between its cells, 0 to 255
func _smooth(gx: float, gz: float, k: int) -> float:
	var i := clampi(floori(gx - 0.5), 0, _w - 2)
	var j := clampi(floori(gz - 0.5), 0, _h - 2)
	var fx := clampf(gx - 0.5 - float(i), 0.0, 1.0)
	var fz := clampf(gz - 0.5 - float(j), 0.0, 1.0)
	var a := (j * _w + i) * 4 + k
	var b := a + _w * 4
	return lerpf(lerpf(float(_px[a]), float(_px[a + 4]), fx), lerpf(float(_px[b]), float(_px[b + 4]), fx), fz)


## the green the leaves round a place of the scene go to (shaders/lib/land_green.gdshaderinc): its grass's by the rain that falls there (linear),
## and in a how far they go. Where the grass has dried to straw a tree that still bears leaves bears olive ones, and no lighter than turf: drawn
## to the straw itself, the High Rift's green woods stood gold and lit up on a brown steppe (2026-12-26)
func leaf_green(x: float, z: float) -> Color:
	var p := biomes(x, z)
	var rain := _smooth((x + off.x - _x0) / _cell, (z + off.y - _z0) / _cell, 3) * 16.0
	var out := Color(0.0, 0.0, 0.0, 0.0)
	for s in 2:
		var r := rows[int(p.x) if s == 0 else int(p.y)]
		var c := r.dry.lerp(r.green, smoothstep(r.lush.x, r.lush.y, rain))
		out += Color(c.r, c.g, c.b, r.leaf) * (1.0 - p.z if s == 0 else p.z)
	return leafy(out)


## a grass's colour as a leaf's (linear, a as it was)
static func leafy(c: Color) -> Color:
	var g := Color(c.r, c.g, c.b).linear_to_srgb()
	if g.h * 360.0 < LEAF_HUE:
		g = Color.from_hsv(LEAF_HUE / 360.0, g.s, g.v)
	g = g.srgb_to_linear()
	var light := c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
	var k := minf(light, LEAF_LIGHT) / maxf(g.r * 0.2126 + g.g * 0.7152 + g.b * 0.0722, 1.0e-5)
	return Color(g.r * k, g.g * k, g.b * k, c.a)


## whether a tree may stand at a place of the scene: x how much of the ground there is neither bare rock nor scree, y how many trees the
## biome has at that height beside the fullest woods, each 0 to 1. y, up: as for grass
func stand(x: float, z: float, y: float, up: float) -> Vector2:
	var p := biomes(x, z)
	var out := Vector2.ZERO
	for s in 2:
		var ks := 1.0 - p.z if s == 0 else p.z
		if ks <= 0.003:
			continue
		var r := rows[int(p.x) if s == 0 else int(p.y)]
		out.x += ks * smoothstep(r.scree.y, r.scree.x, up)
		out.y += ks * r.woods * (1.0 - smoothstep(r.woods_to.x, r.woods_to.y, y) if r.woods_to.x < INF else 1.0)
	return out


## how green a place of the scene can be at all by its biome, its rain and its height: 0 in a desert, 1 where turf closes over the ground
func green(x: float, z: float, y: float) -> float:
	var p := biomes(x, z)
	var rain := _smooth((x + off.x - _x0) / _cell, (z + off.y - _z0) / _cell, 3) * 16.0
	var out := 0.0
	for s in 2:
		var ks := 1.0 - p.z if s == 0 else p.z
		if ks <= 0.003:
			continue
		var r := rows[int(p.x) if s == 0 else int(p.y)]
		out += ks * r.share * smoothstep(r.rain.x, r.rain.y, rain) * (1.0 - smoothstep(r.to.x, r.to.y, y))
	return out


## the row whose ground it is at a place of the scene
func row_at(x: float, z: float) -> Row:
	var p := biomes(x, z)
	return rows[int(p.x) if p.z < 0.5 else int(p.y)]
