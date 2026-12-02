extends RefCounted
## The Guari's materials (kits/guari/PLAN.md sections 4-5; biomes/ehighlands/PLAN-PLATEAU.md G2): the kit's library pack
## (kits/guari/tex: python3 tools/textures/pack.py kits/guari) as world-metre triplanar PBR on Skywatch's shader
## (skywatch/sw_materials.gd: taken, not copied), and the platforms' painted relief friezes, drawn here.
##   lime_*      the lime plaster painted (the grey `lime` set coloured): white, cream, ochre, black, brucite teal; and red as
##               the worn red limewash set itself (paint_red). The Moche painted adobe on lime (section 5)
##   ashlar      the platforms' battered facing (the carbonate-shelf's pale stone); drystone the houses' walls
##   thatch      the ichu roofs; wood_carved the ridge finials and owl heads; wood_beam the lintels, posts and rafters
##   flags       the plaza, the platform tops, the floors; field the terraces' soil
##   frieze_*    the relief friezes (Image + normal from a height field): `wave` the step-fret frost-scroll (the Moche wave made
##               the highland's frost), `owl` the fanged owl-warrior's face in diamonds; the khipu panels are krator/kscript_plaques
## Colours are linear (godot/CLAUDE.md rule 4: AgX).

const SwMaterials := preload("res://skywatch/sw_materials.gd")
const PX_PER_M := 160.0              # the friezes: 1.6 m bands, 160 px a metre

var sw: RefCounted = null
var mats := {}
var tex_cache := {}

const PAINT := {
	"lime_white": Vector3(0.80, 0.76, 0.68), "lime_cream": Vector3(0.66, 0.56, 0.40), "lime_ochre": Vector3(0.60, 0.34, 0.09),
	"lime_black": Vector3(0.045, 0.040, 0.036), "lime_teal": Vector3(0.13, 0.34, 0.32), "lime_red": Vector3(0.40, 0.06, 0.035),
}


func build(repo_root: String) -> Dictionary:
	sw = SwMaterials.new()
	sw.set("_world_pbr_shader", SwMaterials._build_world_pbr_shader())
	sw.set("_uv_pbr_shader", SwMaterials._build_uv_pbr_shader())
	var dir := repo_root + "/kits/guari/tex"
	var doc: Variant = KData.read_json(dir + "/pack.json")
	var fams: Dictionary = (doc as Dictionary).get("families", {}) if doc is Dictionary else {}
	var wp := func(fam: String, tint: Vector3, grey: bool, ns: float, macro: float) -> Material:
		var sc: Array = ((fams.get(fam, {}) as Dictionary).get("scale", [2.0, 2.0])) as Array
		return sw.call("_make_world_pbr", dir, fams, fam, Vector2(float(sc[0]), float(sc[1])), tint, grey, 0.0, ns, macro)
	for k: String in PAINT.keys():
		mats[k] = wp.call("lime", PAINT[k], true, 0.7, 0.10)
	mats["paint_red"] = wp.call("paint_red", Vector3(1.0, 1.0, 1.0), false, 0.7, 0.08)
	mats["ashlar"] = wp.call("ashlar", Vector3(0.92, 0.88, 0.80), false, 0.9, 0.08)
	mats["drystone"] = wp.call("drystone", Vector3(0.95, 0.92, 0.88), false, 1.0, 0.10)
	mats["thatch"] = wp.call("thatch", Vector3(0.92, 0.84, 0.66), false, 1.0, 0.12)
	mats["wood_carved"] = wp.call("wood_carved", Vector3(0.72, 0.58, 0.46), false, 0.9, 0.06)
	mats["wood_beam"] = wp.call("wood_beam", Vector3(0.80, 0.72, 0.64), false, 0.8, 0.06)
	mats["flags"] = wp.call("flags", Vector3(0.90, 0.86, 0.80), false, 0.9, 0.08)
	mats["field"] = wp.call("field", Vector3(1.0, 1.0, 1.0), false, 0.9, 0.10) if fams.has("field") else mats["flags"]
	mats["frieze_wave"] = frieze_mat("wave")
	mats["frieze_owl"] = frieze_mat("owl")
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.03, 0.08, 0.09))
	mats["water"] = water
	return mats


# ----------------------------------------------------------------------------------------------------- the friezes
## a frieze's material: its image (albedo) and the normal from its relief; u repeats along the band (frieze_len_m metres)
func frieze_mat(kind: String) -> StandardMaterial3D:
	var r := frieze_image(kind)
	var img: Image = r[0]
	var nimg: Image = SwMaterials._height_to_normal_image(img.get_width(), img.get_height(), r[1], 3.2)
	img.generate_mipmaps()
	nimg.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nimg)
	sm.normal_scale = 1.0
	sm.roughness = 0.86
	sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	sm.set_meta("len_m", float(img.get_width()) / PX_PER_M)
	return sm


## the frieze's length along the band in metres (its texture's repeat)
static func frieze_len(kind: String) -> float:
	return (1008.0 if kind == "wave" else 1024.0) / PX_PER_M


## [Image, heights]: a 1.6 m band (256 px): black and white borders, a painted field, the motif raised and outlined black
static func frieze_image(kind: String) -> Array:
	var W := 1008 if kind == "wave" else 1024
	var H := 256
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var hgt := PackedFloat32Array()
	hgt.resize(W * H)
	var black := Color(0.10, 0.08, 0.07)
	var white := Color(0.90, 0.86, 0.76)
	var red := Color(0.66, 0.20, 0.13)
	var ochre := Color(0.80, 0.56, 0.24)
	var teal := Color(0.30, 0.56, 0.52)
	var field := red if kind == "wave" else ochre
	# the ground: borders and field, with the plaster's grain (an integer hash: no sin hash)
	for y in range(H):
		var base: Color
		var h := 0.2
		if y < 14 or y >= H - 14:
			base = black
			h = 0.45
		elif y < 26 or y >= H - 26:
			base = white
			h = 0.45
		else:
			base = field
		for x in range(W):
			var g := 0.93 + 0.10 * float(((x * 73856093) ^ (y * 19349663)) & 1023) / 1023.0
			img.set_pixel(x, y, Color(base.r * g, base.g * g, base.b * g, 1.0))
			hgt[y * W + x] = h
	var put := func(x: int, y: int, c: Color, h: float) -> void:
		if x < 0 or y < 0 or x >= W or y >= H:
			return
		img.set_pixel(x, y, c)
		hgt[y * W + x] = maxf(hgt[y * W + x], h)
	if kind == "wave":
		# the step-fret wave: a 14 x 8 cell tile (24 px cells over the 200 px field), steps rising to a squared scroll on a
		# ground line, white with a black outline, three tiles round the band
		var rows := ["......########", "......#......#", "......#.####.#", "......#.#..#.#", "......#.#....#", "....###.######", "..###.........", "##############"]
		var cs := 24
		var y0 := 34
		for tile in range(3):
			var x0 := tile * 14 * cs
			for ry in range(8):
				var row: String = rows[ry]
				for rx in range(14):
					if row[rx] != "#":
						continue
					for py in range(cs):
						for px in range(cs):
							var edge := px < 3 or py < 3 or px >= cs - 3 or py >= cs - 3
							# the outline only where the neighbouring cell is empty
							var nb_empty := false
							if px < 3 and (rx == 0 or row[rx - 1] != "#"):
								nb_empty = true
							if px >= cs - 3 and (rx == 13 or row[rx + 1] != "#"):
								nb_empty = true
							if py < 3 and (ry == 0 or (rows[ry - 1] as String)[rx] != "#"):
								nb_empty = true
							if py >= cs - 3 and (ry == 7 or (rows[ry + 1] as String)[rx] != "#"):
								nb_empty = true
							var col := black if (edge and nb_empty) else white
							put.call(x0 + rx * cs + px, y0 + ry * cs + py, col, 0.85 if col == white else 1.0)
	else:
		# the owl-warrior: four faces in black-framed diamonds on the ochre field, a teal step between them
		for k in range(4):
			var cx := 128 + k * 256
			var cy := 128
			for py in range(28, 228):
				for px in range(cx - 112, cx + 112):
					var dx := absf(float(px - cx))
					var dy := absf(float(py - cy))
					var dd := dx + dy
					if dd > 100.0:
						continue
					var col := red
					var h := 0.55
					if dd > 90.0:
						col = black
						h = 0.9
					else:
						# the face: the crescent headdress, the round eyes, the beak, the fangs
						var fx := float(px - cx)
						var fy := float(py - cy)
						var r_eye_l := Vector2(fx + 26.0, fy + 8.0).length()
						var r_eye_r := Vector2(fx - 26.0, fy + 8.0).length()
						var crest := Vector2(fx, fy + 30.0).length()
						if crest < 46.0 and crest > 34.0 and fy < -30.0:
							col = white
							h = 0.9
						elif r_eye_l < 18.0 or r_eye_r < 18.0:
							col = white
							h = 1.0
							if r_eye_l < 8.0 or r_eye_r < 8.0:
								col = black
						elif fy > 0.0 and fy < 26.0 and absf(fx) < (26.0 - fy) * 0.45:
							col = ochre
							h = 1.0
						elif fy > 30.0 and fy < 48.0 and (absf(fx - 10.0) < (48.0 - fy) * 0.35 or absf(fx + 10.0) < (48.0 - fy) * 0.35):
							col = white
							h = 0.95
						elif fy > 26.0 and fy < 32.0 and absf(fx) < 30.0:
							col = black
							h = 0.9
					put.call(px, py, col, h)
			# a teal step-motif between the diamonds
			var sx := cx + 128
			for py in range(70, 186):
				for px in range(sx - 14, sx + 14):
					var step := int(absf(float(py - 128)) / 14.0)
					if absf(float(px - sx)) < 14.0 - step * 2.0:
						put.call(px, py, teal, 0.7)
	return [img, hgt]
