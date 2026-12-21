class_name KWeatherCover
extends MeshInstance3D
## What weather leaves on the ground (weather_cover.gdshader): wet ground with puddles and rain rings, snow, sand or ash
## lying in patches, or frost. One box drawn over an area or carried with the camera; it reads the depth buffer, so it
## lays the cover on whatever is drawn there (terrain, kit buildings, rocks) with no change to their materials.
##
##   var c := KWeatherCover.spawn(self, Vector3.ZERO, Vector2(60, 60), "rain")
##   c.follow = get_viewport().get_camera_3d()      # or carry it with the player's camera
##   c.build(0.0, 20.0)                              # dry, then soaking over 20 s; c.build(1.0, 0.0) at once
##
## Presets: wet (soaked, no standing water), rain (puddles and rings), snow, sand, ash, frost. The shader is QZVFX
## Weather's (CC0); the textures are made here (LICENSES.md).

const PRESETS := {
	"wet": {"mode": 0, "coverage": 0.85, "puddles": 0.0, "ripples": 0.5},
	"rain": {"mode": 0, "coverage": 0.9, "puddles": 0.55, "ripples": 1.0},
	"snow": {"mode": 1, "coverage": 0.6, "min_up": 0.35, "sparkle": 1.2, "streaks": 0.2,
		"col_core": Color(0.93, 0.95, 1.0), "col_lit": Color(0.74, 0.8, 0.9)},
	"sand": {"mode": 1, "coverage": 0.42, "min_up": 0.6, "streaks": 0.7, "patch_scale": 0.07,
		"col_core": Color(0.86, 0.74, 0.55), "col_lit": Color(0.72, 0.6, 0.42)},
	"ash": {"mode": 1, "coverage": 0.5, "min_up": 0.45, "streaks": 0.35,
		"col_core": Color(0.55, 0.54, 0.52), "col_lit": Color(0.36, 0.35, 0.34)},
	"frost": {"mode": 2, "coverage": 0.9, "min_up": -0.2, "col_core": Color(0.92, 0.96, 1.0), "col_lit": Color(0.66, 0.76, 0.88)},
}

static var _noise: ImageTexture = null
static var _cells: ImageTexture = null
static var _frost: ImageTexture = null
static var _shader: Shader = null

var mat: ShaderMaterial = null
## carried along with this node's x/z (a camera, the player); null: the box stays where it was put
var follow: Node3D = null
## the wind, metres a second, for blown powder (sand, snow, ash)
var wind := Vector2(1.5, 0.4)
var _fade := 1.0
var _fade_to := 1.0
var _fade_rate := 0.0
var _drift := Vector2.ZERO


## a cover over `size` (x, z metres) round `at`; `reach`: (below, above) the node, metres
static func spawn(parent: Node, at: Vector3, size: Vector2, preset := "rain", opts := {}) -> KWeatherCover:
	var c := KWeatherCover.new()
	c.name = "WeatherCover_" + preset
	var reach: Vector2 = opts.get("reach", Vector2(6.0, 14.0))
	c._setup(size, reach)
	c.preset(preset)
	for k in opts:
		if k != "reach":
			c.mat.set_shader_parameter(k, opts[k])
	parent.add_child(c)
	c.global_position = at
	return c


func _setup(size: Vector2, reach: Vector2) -> void:
	if _shader == null:
		_shader = load("res://krator/fx/weather_cover.gdshader")
	var bm := BoxMesh.new()
	var h := reach.x + reach.y
	bm.size = Vector3(size.x, h, size.y)
	mesh = bm
	# the vertex stage moves the box to reach below and above the node: the bounds have to say so
	custom_aabb = AABB(Vector3(-size.x * 0.5, -reach.x, -size.y * 0.5), Vector3(size.x, h, size.y))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mat = ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("box", bm.size)
	mat.set_shader_parameter("reach", reach)
	mat.set_shader_parameter("noise_tex", noise_tex())
	mat.set_shader_parameter("cells_tex", cells_tex())
	mat.set_shader_parameter("frost_tex", frost_tex())
	material_override = mat


func preset(p: String) -> void:
	var d: Dictionary = PRESETS.get(p, PRESETS["rain"])
	for k in d:
		mat.set_shader_parameter(k, d[k])


## build the cover from `from` (0 bare, 1 full) to full over `seconds`; build(1, 0) at once. Takes it away: unbuild(s).
func build(from := 0.0, seconds := 0.0) -> void:
	_fade = clampf(from, 0.0, 1.0)
	_go(1.0, seconds)


func unbuild(seconds := 10.0) -> void:
	_go(0.0, seconds)


func _go(to: float, seconds: float) -> void:
	_fade_to = to
	_fade_rate = 0.0 if seconds <= 0.0 else 1.0 / seconds
	if seconds <= 0.0:
		_fade = to
	mat.set_shader_parameter("fade", _fade)


## boxes under which nothing shows (a room, a cave mouth): each an AABB in world metres, `soft` metres of edge; at most 8
func set_shelters(boxes: Array, soft := 0.6) -> void:
	var rows := PackedVector3Array()
	rows.resize(32)
	var softs := PackedFloat32Array()
	softs.resize(8)
	var n := mini(boxes.size(), 8)
	for i in n:
		var b: AABB = boxes[i]
		var half := b.size * 0.5
		var c := b.get_center()
		# x' = (x - c) / half, per axis: the rows are the matrix's columns as the shader reads them, then the offset
		rows[i * 4] = Vector3(1.0 / half.x, 0.0, 0.0)
		rows[i * 4 + 1] = Vector3(0.0, 1.0 / half.y, 0.0)
		rows[i * 4 + 2] = Vector3(0.0, 0.0, 1.0 / half.z)
		rows[i * 4 + 3] = Vector3(-c.x / half.x, -c.y / half.y, -c.z / half.z)
		softs[i] = soft
	mat.set_shader_parameter("shelter", rows)
	mat.set_shader_parameter("shelter_soft", softs)
	mat.set_shader_parameter("shelter_count", n)


func _process(dt: float) -> void:
	if follow != null and is_instance_valid(follow):
		var f := follow.global_position
		global_position = Vector3(f.x, f.y, f.z)
	if _fade != _fade_to and _fade_rate > 0.0:
		_fade = move_toward(_fade, _fade_to, _fade_rate * dt)
		mat.set_shader_parameter("fade", _fade)
		if _fade <= 0.0 and _fade_to <= 0.0:
			visible = false
		elif not visible:
			visible = true
	_drift += wind * dt
	mat.set_shader_parameter("drift", _drift)


# ---- textures, made once and shared by every cover ----

## four independent tiling noises in r, g, b, a (256 px)
static func noise_tex() -> ImageTexture:
	if _noise != null:
		return _noise
	var chans: Array = []
	for i in 4:
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.fractal_type = FastNoiseLite.FRACTAL_FBM
		fn.fractal_octaves = 4
		fn.frequency = [0.012, 0.03, 0.02, 0.09][i]
		fn.seed = 101 + i * 37
		chans.append(fn.get_seamless_image(256, 256, false, false, 0.1, true))
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			img.set_pixel(x, y, Color((chans[0] as Image).get_pixel(x, y).r, (chans[1] as Image).get_pixel(x, y).r,
				(chans[2] as Image).get_pixel(x, y).r, (chans[3] as Image).get_pixel(x, y).r))
	img.generate_mipmaps()
	_noise = ImageTexture.create_from_image(img)
	return _noise


static func _h2(ix: int, iy: int, s: int) -> Vector2:
	var h := hash(Vector3i(ix, iy, s))
	return Vector2(float(h & 0xffff) / 65535.0, float((h >> 16) & 0xffff) / 65535.0)


## rain cells (256 px, 8 x 8 cells a tile): r = distance to the cell's drop (0 at it, 1 near the edge), g = the cell's
## random, ba = the way out from the drop
static func cells_tex() -> ImageTexture:
	if _cells != null:
		return _cells
	const G := 8
	const N := 256
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for x in N:
			var p := Vector2(float(x) + 0.5, float(y) + 0.5) * float(G) / float(N)
			var ci := Vector2i(int(floor(p.x)), int(floor(p.y)))
			var best := 9.0
			var bd := Vector2.ZERO
			var bid := Vector2i.ZERO
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var c := ci + Vector2i(ox, oy)
					var w := Vector2i(posmod(c.x, G), posmod(c.y, G))
					var fp := Vector2(c) + Vector2(0.2, 0.2) + _h2(w.x, w.y, 7) * 0.6
					var d := p - fp
					if d.length() < best:
						best = d.length()
						bd = d
						bid = w
			var dir := bd.normalized() if best > 1e-4 else Vector2.ZERO
			img.set_pixel(x, y, Color(clampf(best / 0.72, 0.0, 1.0), _h2(bid.x, bid.y, 13).x, dir.x * 0.5 + 0.5, dir.y * 0.5 + 0.5))
	img.generate_mipmaps()
	_cells = ImageTexture.create_from_image(img)
	return _cells


## frost (256 px): r = the crystals (bright cell edges and needles), g = when each part grows
static func frost_tex() -> ImageTexture:
	if _frost != null:
		return _frost
	var edges := FastNoiseLite.new()
	edges.noise_type = FastNoiseLite.TYPE_CELLULAR
	edges.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	edges.frequency = 0.05
	edges.seed = 211
	var needles := FastNoiseLite.new()
	needles.noise_type = FastNoiseLite.TYPE_CELLULAR
	needles.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	needles.frequency = 0.16
	needles.seed = 223
	var grow := FastNoiseLite.new()
	grow.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grow.fractal_type = FastNoiseLite.FRACTAL_FBM
	grow.frequency = 0.02
	grow.seed = 227
	var a := edges.get_seamless_image(256, 256, false, false, 0.1, true)
	var b := needles.get_seamless_image(256, 256, false, false, 0.1, true)
	var g := grow.get_seamless_image(256, 256, false, false, 0.1, true)
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			# DISTANCE2_SUB is small on the cell borders: turn it over into bright lines
			var ea := 1.0 - smoothstep(0.0, 0.22, a.get_pixel(x, y).r)
			var eb := 1.0 - smoothstep(0.0, 0.3, b.get_pixel(x, y).r)
			img.set_pixel(x, y, Color(clampf(ea * 0.8 + eb * 0.5, 0.0, 1.0), g.get_pixel(x, y).r, 0.0, 1.0))
	img.generate_mipmaps()
	_frost = ImageTexture.create_from_image(img)
	return _frost
