extends SceneTree
## THE LAND'S OWN GREEN ON THE LEAVES (shaders/lib/land_green.gdshaderinc, krator/land_green.gd):
##   godot --headless --path godot --script res://tests/xanadu_land_green_test.gd
## which leaves it moves and which not, how far, that none is far lighter than the grass, and that it follows the walker without a step. The look
## itself is for tests/xanadu_terrain_look.gd and tests/lplant/far_card_look.gd

const BiomeLie := preload("res://krator/biome_lie.gd")
const LandGreen := preload("res://krator/land_green.gd")
const INC := "res://shaders/lib/land_green.gdshaderinc"
const LUM := Vector3(0.2126, 0.7152, 0.0722)
const LEAF := Vector2(0.35, 0.90)     # lib/land_green LEAF_FROM, LEAF_MOST
const PALE := Vector2(0.22, 0.40)     # and PALE_FROM, PALE_MOST
const HUED := 0.24                    # and HUED_MOST
const KEEP := 0.8                     # and LEAF_KEEP
const XANADU := Vector2(-223008.0, -54432.0)
const RIFT := Vector2(-252512.0, -59360.0)      # its floor, the darkest turf
const TAKERS := ["res://shaders/realistic_tree.gdshader", "res://shaders/tree_card.gdshader", "res://shaders/foliage.gdshader", "res://shaders/undergrowth.gdshader"]

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	var lie := BiomeLie.make(Vector2.ZERO)
	ok("the rules can be asked", lie != null)
	if lie != null:
		_leaves(lie)
		_going(lie)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# the include's own sum, on a linear colour: a leaf's (c) among leaves of that mean (all)
func _greened_in(c: Vector3, all: Vector3, land: Vector4) -> Vector3:
	var g := maxf(c.y, 1.0e-4)
	var grass := Vector3(land.x, land.y, land.z)
	var own := maxf(grass.dot(LUM), 1.0e-4)
	var l := maxf(c.dot(LUM), 1.0e-4)
	var m := maxf(all.dot(LUM), 0.45 * l)
	var span := own * (LEAF.y - LEAF.x)
	var held := minf(m, own * LEAF.x) + span * (1.0 - exp(-maxf(m - own * LEAF.x, 0.0) / span))
	var leaf := smoothstep(-0.10, 0.10, (c.y - c.x) / g) * smoothstep(0.05, 0.30, (c.y - c.z) / g) * smoothstep(0.0, 0.2, land.w)
	var to := lerpf(m, held, leaf)
	var of := all.max(c * 0.45).max(Vector3.ONE * 1.0e-4)
	var top := maxf(of.x, maxf(of.y, of.z))
	var hued := smoothstep(0.35, 0.75, 1.0 - minf(of.x, minf(of.y, of.z)) / top)
	var most := lerpf(PALE.y, HUED * of.dot(LUM) / top, hued)
	var from := most * (PALE.x / PALE.y)
	var pale := minf(to, from) + (most - from) * (1.0 - exp(-maxf(to - from, 0.0) / (most - from)))
	to = lerpf(to, pale, smoothstep(0.0, 0.2, land.w))
	to *= lerpf(l / m, pow(l / m, KEEP), smoothstep(0.0, 0.2, land.w)) if l > m else l / m
	return (c * (to / l)).lerp(grass * (to / own), smoothstep(0.02, 0.30, (c.y - maxf(c.x, c.z)) / g) * land.w)


func _greened(c: Vector3, land: Vector4) -> Vector3:
	return _greened_in(c, c, land)


func _lin(hex: int) -> Vector3:
	var c := Color.hex(hex << 8 | 0xff).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


func _hue(c: Vector3) -> float:
	return Color(c.x, c.y, c.z).linear_to_srgb().h * 360.0


func _sat(c: Vector3) -> float:
	return Color(c.x, c.y, c.z).linear_to_srgb().s


func _leaves(lie: RefCounted) -> void:
	var text := FileAccess.get_file_as_string(INC)
	ok("the sum the test works out is the shaders' own", text.contains("const float LEAF_FROM = 0.35;") and text.contains("const float LEAF_MOST = 0.90;")
		and text.contains("const float LEAF_KEEP = %s;" % KEEP)
		and text.contains("float held = min(m, own * LEAF_FROM) + span * (1.0 - exp(-max(m - own * LEAF_FROM, 0.0) / span));")
		and text.contains("float m = max(dot(all, LUM), 0.45 * l);") and text.contains("return land_greened_in(c, c);")
		and text.contains("to *= l > m ? mix(l / m, pow(l / m, LEAF_KEEP), smoothstep(0.0, 0.2, land_green.w)) : l / m;")
		and text.contains("const float PALE_FROM = 0.22;") and text.contains("const float PALE_MOST = 0.40;")
		and text.contains("const float HUED_MOST = %s;" % HUED) and text.contains("vec3 of = max(max(all, 0.45 * c), vec3(1e-4));")
		and text.contains("float hued = smoothstep(0.35, 0.75, 1.0 - min(min(of.r, of.g), of.b) / top);")
		and text.contains("float most = mix(PALE_MOST, HUED_MOST * dot(of, LUM) / top, hued);") and text.contains("float from = most * (PALE_FROM / PALE_MOST);")
		and text.contains("float pale = min(to, from) + (most - from) * (1.0 - exp(-max(to - from, 0.0) / (most - from)));")
		and text.contains("to = mix(to, pale, smoothstep(0.0, 0.2, land_green.w));")
		and text.contains("float leaf = smoothstep(-0.10, 0.10, (c.g - c.r) / g) * smoothstep(0.05, 0.30, (c.g - c.b) / g) * smoothstep(0.0, 0.2, land_green.w);")
		and text.contains("mix(c * (to / l), land_green.rgb * (to / own), smoothstep(0.02, 0.30, (c.g - max(c.r, c.b)) / g) * land_green.w)"))
	var took := 0
	for p: String in TAKERS:
		var t := FileAccess.get_file_as_string(p)
		took += int(t.count("#include \"%s\"" % INC) == 1 and t.count("land_greened_in(") == 1 and t.count("land_greened(") == 0)
	ok("the tree, its far card, the bushes and the low plants take it, each once and by the leaves' mean", took == TAKERS.size(), "%d of %d" % [took, TAKERS.size()])
	ok("no scene has it unless it asks", ProjectSettings.get_setting("shader_globals/land_green") != null
		and (ProjectSettings.get_setting("shader_globals/land_green") as Dictionary)["value"] == Vector4.ZERO)
	var g: Color = lie.call("leaf_green", XANADU.x, XANADU.y)
	var land := Vector4(g.r, g.g, g.b, g.a)
	var grass := Vector3(g.r, g.g, g.b)
	print("  by Lake Erehwon: hue %.0f, saturation %.2f, %.2f of the way" % [_hue(grass), _sat(grass), g.a])
	ok("it is a green between the biome's dry grass and its lush", _hue(grass) > 68.0 and _hue(grass) < 94.0)
	# the leaves the user saw: the kits' yellow, plain and blue greens
	var nearer := 0
	var kept := 0.0
	var far0 := 0.0
	var far1 := 0.0
	var own := grass.dot(LUM)
	var greens := [0x9ac040, 0x3a6a2e, 0x6a9a38, 0x58a040, 0x2f7a3a, 0x7ab648]
	var dark := [0x244020, 0x203a28]
	for h: int in greens:
		var c := _lin(h)
		var d := _greened(c, land)
		var a := absf(_hue(c) - _hue(grass)) + 60.0 * absf(_sat(c) - _sat(grass))
		var b := absf(_hue(d) - _hue(grass)) + 60.0 * absf(_sat(d) - _sat(grass))
		nearer += int(b < 0.75 * a)
		far0 += a / greens.size()
		far1 += b / greens.size()
	for h: int in dark:
		kept = maxf(kept, absf(_greened(_lin(h), land).dot(LUM) / _lin(h).dot(LUM) - 1.0))
	ok("every plain green comes nearer the grass's", nearer == greens.size(), "%.0f from it by and large, %.0f before" % [far1, far0])
	ok("  and a dark one, a fir's, is as light as it was", kept < 1.0e-4 and _lin(dark[0]).dot(LUM) < LEAF.x * own, "%.6f" % kept)
	# pale ones, the last two more than a leaf can give back: a rosette's yellow-green, a maple's, a tint past one
	var before := 0.0
	var last := 0.0
	var worst := 0.0
	var rises := true
	for c: Vector3 in [_lin(0x7ab648), _lin(0x9ac040), Vector3(0.52, 0.64, 0.24), Vector3(0.62, 0.92, 0.30), Vector3(1.30, 1.90, 0.70)]:
		var l := _greened(c, land).dot(LUM)
		rises = rises and l > last and c.dot(LUM) > before
		before = c.dot(LUM)
		last = l
		worst = maxf(worst, l / own)
	# (a tint of twelve times the grass's comes to the limit itself, to the last digit of a 32-bit colour)
	ok("no green leaf is lit from within: the palest is at most %.1f of the grass" % LEAF.y, worst < LEAF.y + 1.0e-5 and worst > 0.8,
		"%.5f of it, %.1f before" % [worst, before / own])
	ok("  and of two the paler one stays the paler", rises)
	# what is meant to stand out: jacaranda, flame, cherry, silver, blue spruce, autumn gold, straw
	var moved := 0.0
	var top := 0.0
	for h: int in [0x7a4fa8, 0xd8602a, 0xe8a8c0, 0xc8ccc8, 0x6f8a9a, 0xd0a030, 0xf0d840, 0xb8a878, 0x6a2a28, 0xfafaf4]:
		var c := _lin(h)
		var d := _greened(c, land)
		moved = maxf(moved, (d.normalized() - c.normalized()).length())
		top = maxf(top, d.dot(LUM))
	ok("purple, orange, pink, white, blue, gold, yellow and straw keep their hue", moved < 0.01, "%.4f off it at most" % moved)
	# (blue spruce, dark plum: what is neither pale nor full of colour)
	var dimmed := 0.0
	for h: int in [0x5a6f7c, 0x6a2a28, 0x807888]:
		dimmed = maxf(dimmed, (_greened(_lin(h), land) - _lin(h)).length() / _lin(h).length())
	ok("  and a quiet one its lightness", dimmed < 0.01, "%.4f of it at most" % dimmed)
	# a plain colour's strongest part: the maples were apricot in the sun, the violet trees lilac
	var full := 0.0
	var ranks := true
	for h: int in [0x7a4fa8, 0xd8602a, 0xe08018, 0xf0d840, 0xc02818, 0x5038b0]:
		var d := _greened(_lin(h), land)
		full = maxf(full, maxf(d.x, maxf(d.y, d.z)))
		ranks = ranks and _greened(_lin(h) * 0.6, land).dot(LUM) < d.dot(LUM) * 0.995
	ok("an orange, a purple or a yellow one gives back a quarter at most of the light it is seen by", full < HUED + 1.0e-4 and full > 0.8 * HUED, "%.3f" % full)
	ok("  and of two the lighter stays the lighter", ranks)
	var blossom := _greened(_lin(0xe8a8c0), land).dot(LUM)
	ok("  a pale blossom is held as a white one is, not as they are", blossom > 1.8 * HUED * _lin(0xe8a8c0).dot(LUM) / _lin(0xe8a8c0).x * 0.8, "%.2f" % blossom)
	ok("no crown gives back more than four tenths of the light", top < PALE.y and top > 0.34, "the whitest %.2f of it, %.2f before" % [top, _lin(0xfafaf4).dot(LUM)])
	var white := _greened(_lin(0xfafaf4), land).dot(LUM)
	var paler := _greened(_lin(0xfafaf4) * 0.5, land).dot(LUM)
	ok("  and of a white one and one half as light the white one is the lighter still", paler < white - 0.03, "%.2f beside %.2f" % [white, paler])
	# (the limit is laid on the crown's mean: what is dark in its picture is as dark beside its like as it was painted)
	var shade := _greened_in(_lin(0xfafaf4) * 0.5, _lin(0xfafaf4), land).dot(LUM)
	ok("  and a white one's petals in half its light still show it", shade < 0.51 * white, "%.2f beside %.2f" % [shade, white])
	# a leaf among its like: a blossom's petal and the gap beside it, a willow's, a ginkgo's, a maple's; the mean of each, its light and its dark
	var least := 1.0
	var flat := 1.0
	var mean := 0.0
	for c: Vector3 in [_lin(0xfafaf4) * 1.1, Vector3(1.35, 1.25, 1.20), _lin(0xb8c848), _lin(0x7ab648)]:
		var own_way := log(_greened_in(c * 1.7, c, land).dot(LUM) / _greened_in(c * 0.5, c, land).dot(LUM)) / log(1.7 / 0.5)
		var alone := log(_greened(c * 1.7, land).dot(LUM) / _greened(c * 0.5, land).dot(LUM)) / log(1.7 / 0.5)
		least = minf(least, own_way)
		flat = minf(flat, alone)
		mean = maxf(mean, absf(_greened_in(c, c, land).dot(LUM) / _greened(c, land).dot(LUM) - 1.0))
	ok("a leaf keeps its own lights and darks", least > 0.85 and mean < 1.0e-5, "%.2f of them at the least" % least)
	ok("  negative: held each by itself they go flat", flat < 0.35, "%.2f" % flat)
	ok("  and where a picture is black in its gaps no leaf is left bright", _greened_in(_lin(0xfafaf4), Vector3.ZERO, land).dot(LUM) < 0.75 * _lin(0xfafaf4).dot(LUM),
		"%.2f" % _greened_in(_lin(0xfafaf4), Vector3.ZERO, land).dot(LUM))
	ok("  negative: with none of it the white one is as white as its tint", _greened(_lin(0xfafaf4), Vector4.ZERO).is_equal_approx(_lin(0xfafaf4)))
	ok("  negative: a green leaf moves", (_greened(_lin(0x58a040), land) - _lin(0x58a040)).length() / _lin(0x58a040).length() > 0.15)
	ok("with none of it a leaf is its own", _greened(_lin(0x58a040), Vector4.ZERO).is_equal_approx(_lin(0x58a040))
		and _greened_in(_lin(0x58a040), _lin(0x203018), Vector4.ZERO).is_equal_approx(_lin(0x58a040)))


# along a walk of 3 km and after a jump: how it follows
func _going(lie: RefCounted) -> void:
	var o: RefCounted = LandGreen.make(lie)
	var off := OS.get_cmdline_user_args().has("--no-land-green")
	ok("--no-land-green: none is made" if off else "it is made where the biomes' rules are", (o == null) == off)
	ok("and none without rules", LandGreen.make(null) == null)
	if o == null:
		return
	var at := XANADU
	o.call("step", at.x, at.y, 0.016)
	var first: Vector4 = o.get("now")
	ok("set down in a place it is that place's at once", first == o.get("goal") and first.w > 0.0, str(first))
	var most := 0.0
	var before := first
	var ways := 0.0
	# running east at 6 m/s, thirty frames a second, for 3 km
	for i in 15000:
		at.x += 0.2
		o.call("step", at.x, at.y, 1.0 / 30.0)
		var n: Vector4 = o.get("now")
		most = maxf(most, (n - before).length())
		ways += (n - before).length()
		before = n
	ok("on foot it never steps", most < 0.002, "%.5f in a frame at most, %.3f in all" % [most, ways])
	o.call("step", RIFT.x, RIFT.y, 0.016)
	var there: Vector4 = o.get("now")
	ok("  negative: carried to another land it does", (there - before).length() > 0.01, "%.3f" % (there - before).length())
	# every biome with green in its grass gives one, and none gives a colour out of the grass's range
	var bad := 0
	var seen := {}
	var hues := Vector2(360.0, 0.0)
	var light := 0.0
	for j in 60:
		for i in 60:
			var x := -330000.0 + 3000.0 * i
			var z := -150000.0 + 3000.0 * j
			var c: Color = lie.call("leaf_green", x, z)
			var h := _hue(Vector3(c.r, c.g, c.b))
			light = maxf(light, Vector3(c.r, c.g, c.b).dot(LUM))
			bad += int(c.a < 0.0 or c.a > 1.0 or h < 71.9 or h > 100.0)
			hues = Vector2(minf(hues.x, h), maxf(hues.y, h))
			seen[(lie.call("row_at", x, z) as RefCounted).get_instance_id()] = true
	ok("every biome's is a leaf's green, olive where its grass is straw", bad == 0 and seen.size() > 12, "%d wrong; %d biomes, hues %.0f to %.0f" % [bad, seen.size(), hues.x, hues.y])
	ok("  and none is lighter than turf", light < 0.1361 and light > 0.13, "%.3f" % light)
	# the driest grass of the rules, the outer wall's: straw, hue 40, and half as light again as turf
	var straw := Color(0.309, 0.212, 0.080, 0.6)
	var olive: Color = lie.call("leafy", straw)
	ok("  negative: straw itself is neither", _hue(Vector3(straw.r, straw.g, straw.b)) < 45.0 and Vector3(straw.r, straw.g, straw.b).dot(LUM) > 0.2
		and absf(_hue(Vector3(olive.r, olive.g, olive.b)) - 72.0) < 0.5 and absf(Vector3(olive.r, olive.g, olive.b).dot(LUM) - 0.136) < 1.0e-4 and olive.a == straw.a)
	var turf := Color(0.094, 0.158, 0.034, 0.6)
	ok("  and turf's green stays its own", (lie.call("leafy", turf) as Color).is_equal_approx(turf))
