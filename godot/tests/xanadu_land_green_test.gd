extends SceneTree
## THE LAND'S OWN GREEN ON THE LEAVES (shaders/lib/land_green.gdshaderinc, krator/land_green.gd):
##   godot --headless --path godot --script res://tests/xanadu_land_green_test.gd
## which leaves it moves and which not, how far, that none is far lighter than the grass, and that it follows the walker without a step. The look
## itself is for tests/xanadu_terrain_look.gd and tests/lplant/far_card_look.gd

const BiomeLie := preload("res://krator/biome_lie.gd")
const LandGreen := preload("res://krator/land_green.gd")
const INC := "res://shaders/lib/land_green.gdshaderinc"
const LUM := Vector3(0.2126, 0.7152, 0.0722)
const MOST := 1.9                     # lib/land_green LEAF_MOST
const PALE := Vector2(0.24, 0.50)     # and PALE_FROM, PALE_MOST
const XANADU := Vector2(-223008.0, -54432.0)
const TAKERS := {"res://shaders/realistic_tree.gdshader": 1, "res://shaders/tree_card.gdshader": 1, "res://shaders/foliage.gdshader": 1}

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


# the include's own sum, on a linear colour
func _greened(c: Vector3, land: Vector4) -> Vector3:
	var g := maxf(c.y, 1.0e-4)
	var grass := Vector3(land.x, land.y, land.z)
	var own := maxf(grass.dot(LUM), 1.0e-4)
	var l := c.dot(LUM)
	var over := maxf(l - own, 0.0) / (own * (MOST - 1.0))
	var held := minf(l, own) + own * (MOST - 1.0) * over / (1.0 + over)
	var leaf := smoothstep(-0.10, 0.10, (c.y - c.x) / g) * smoothstep(0.05, 0.30, (c.y - c.z) / g) * smoothstep(0.0, 0.2, land.w)
	var to := lerpf(l, held, leaf)
	var pale := minf(to, PALE.x) + (PALE.y - PALE.x) * (1.0 - exp(-maxf(to - PALE.x, 0.0) / (PALE.y - PALE.x)))
	to = lerpf(to, pale, smoothstep(0.0, 0.2, land.w))
	return (c * (to / maxf(l, 1.0e-4))).lerp(grass * (to / own), smoothstep(0.02, 0.30, (c.y - maxf(c.x, c.z)) / g) * land.w)


func _lin(hex: int) -> Vector3:
	var c := Color.hex(hex << 8 | 0xff).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


func _hue(c: Vector3) -> float:
	return Color(c.x, c.y, c.z).linear_to_srgb().h * 360.0


func _sat(c: Vector3) -> float:
	return Color(c.x, c.y, c.z).linear_to_srgb().s


func _leaves(lie: RefCounted) -> void:
	var text := FileAccess.get_file_as_string(INC)
	ok("the sum the test works out is the shaders' own", text.contains("const float LEAF_MOST = %s;" % MOST)
		and text.contains("const float PALE_FROM = 0.24;") and text.contains("const float PALE_MOST = 0.50;")
		and text.contains("float pale = min(to, PALE_FROM) + (PALE_MOST - PALE_FROM) * (1.0 - exp(-max(to - PALE_FROM, 0.0) / (PALE_MOST - PALE_FROM)));")
		and text.contains("to = mix(to, pale, smoothstep(0.0, 0.2, land_green.w));")
		and text.contains("float leaf = smoothstep(-0.10, 0.10, (c.g - c.r) / g) * smoothstep(0.05, 0.30, (c.g - c.b) / g) * smoothstep(0.0, 0.2, land_green.w);")
		and text.contains("mix(c * (to / max(l, 1e-4)), land_green.rgb * (to / own), smoothstep(0.02, 0.30, (c.g - max(c.r, c.b)) / g) * land_green.w)"))
	var took := 0
	for p: String in TAKERS:
		var t := FileAccess.get_file_as_string(p)
		took += int(t.count("#include \"%s\"" % INC) == 1 and t.count("land_greened(") == int(TAKERS[p]))
	ok("the tree, its far card and the bushes take it, each once", took == TAKERS.size(), "%d of %d" % [took, TAKERS.size()])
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
	for h: int in greens:
		var c := _lin(h)
		var d := _greened(c, land)
		var a := absf(_hue(c) - _hue(grass)) + 60.0 * absf(_sat(c) - _sat(grass))
		var b := absf(_hue(d) - _hue(grass)) + 60.0 * absf(_sat(d) - _sat(grass))
		nearer += int(b < 0.75 * a)
		far0 += a / greens.size()
		far1 += b / greens.size()
		if c.dot(LUM) < own:
			kept = maxf(kept, absf(d.dot(LUM) / c.dot(LUM) - 1.0))
	ok("every plain green comes nearer the grass's", nearer == greens.size(), "%.0f from it by and large, %.0f before" % [far1, far0])
	ok("  and one that is darker than the grass is as light as it was", kept < 1.0e-4, "%.6f" % kept)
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
	ok("no green leaf is lit from within: the palest is under %.1f times the grass" % MOST, worst < MOST and worst > 1.4, "%.2f times it, %.1f before" % [worst, before / own])
	ok("  and of two the paler one stays the paler", rises)
	# what is meant to stand out: jacaranda, flame, cherry, silver, blue spruce, autumn gold, straw
	var moved := 0.0
	var dimmed := 0.0
	var top := 0.0
	for h: int in [0x7a4fa8, 0xd8602a, 0xe8a8c0, 0xc8ccc8, 0x6f8a9a, 0xd0a030, 0xf0d840, 0xb8a878, 0x6a2a28, 0xfafaf4]:
		var c := _lin(h)
		var d := _greened(c, land)
		moved = maxf(moved, (d.normalized() - c.normalized()).length())
		if c.dot(LUM) <= PALE.x:
			dimmed = maxf(dimmed, (d - c).length() / c.length())
		top = maxf(top, d.dot(LUM))
	ok("purple, orange, pink, white, blue, gold, yellow and straw keep their hue", moved < 0.01, "%.4f off it at most" % moved)
	ok("  and all but the palest their lightness", dimmed < 0.01, "%.4f of it at most" % dimmed)
	ok("no crown gives back more than half the light", top < PALE.y and top > 0.42, "the whitest %.2f of it, %.2f before" % [top, _lin(0xfafaf4).dot(LUM)])
	var white := _greened(_lin(0xfafaf4), land).dot(LUM)
	var shade := _greened(_lin(0xfafaf4) * 0.5, land).dot(LUM)
	ok("  and a white one half in its own shade still shows it", shade < 0.85 * white, "%.2f beside %.2f" % [shade, white])
	ok("  negative: with none of it the white one is as white as its tint", _greened(_lin(0xfafaf4), Vector4.ZERO).is_equal_approx(_lin(0xfafaf4)))
	ok("  negative: a green leaf moves", (_greened(_lin(0x58a040), land) - _lin(0x58a040)).length() / _lin(0x58a040).length() > 0.15)
	ok("with none of it a leaf is its own", _greened(_lin(0x58a040), Vector4.ZERO) == _lin(0x58a040))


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
	o.call("step", at.x + 60000.0, at.y - 9000.0, 0.016)
	var there: Vector4 = o.get("now")
	ok("  negative: carried to another land it does", (there - before).length() > 0.01, "%.3f" % (there - before).length())
	# every biome with green in its grass gives one, and none gives a colour out of the grass's range
	var bad := 0
	var seen := {}
	var hues := Vector2(360.0, 0.0)
	for j in 60:
		for i in 60:
			var x := -330000.0 + 3000.0 * i
			var z := -150000.0 + 3000.0 * j
			var c: Color = lie.call("leaf_green", x, z)
			var h := _hue(Vector3(c.r, c.g, c.b))
			# (the driest grass of the rules, the outer wall's, is straw: hue 40)
			bad += int(c.a < 0.0 or c.a > 1.0 or h < 38.0 or h > 100.0)
			hues = Vector2(minf(hues.x, h), maxf(hues.y, h))
			seen[(lie.call("row_at", x, z) as RefCounted).get_instance_id()] = true
	ok("every biome's is its grass's, straw to green", bad == 0 and seen.size() > 12, "%d wrong; %d biomes, hues %.0f to %.0f" % [bad, seen.size(), hues.x, hues.y])
