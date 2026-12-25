extends Node3D
## Stylised meadow wildflowers in drifts (the owner's reference, 2026-12-16): flat, saturated heads on thin stems standing
## out of the sward, yellow and white daisies, red poppies, magenta spikes. Two meshes (a stemmed head, a spike), one
## MultiMesh each, drawn by shaders/wildflower.gdshader: every head is drawn in its fragment shader, no texture.
## Drifts: a cellular field gives each patch of ground (10 to 20 m) its own mix, a slow field opens and closes the
## patches, a fine one clumps them. Seeded from KRand by (seed, grid cell, salt), never by draw order.
##   setup(seed, centre, radius, height_fn(x, z) -> float, water_fn(x, z) -> bool [, palette])
##   configure({layout: scatter|clusters, coverage, cluster_m, scatter_k, palette: meadow|psychedelic, density})
##   follow(eye_fn): lays the ring round the walker on a worker as it moves (or rebuild() once, at centre); stats {heads, spikes, in_clusters, threshold, ms}
## The node sits under the open world's anchor (the scene frame), as krator/lplant/lplant_field.gd does.

const SHADER := preload("res://shaders/wildflower.gdshader")
const SHADER_FAR := preload("res://shaders/wildflower_far.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

const STEP := 0.3            # metres between candidate points (jittered)

## the forms the shader draws (INSTANCE_CUSTOM.a's integer part)
const DAISY := 0
const POPPY := 1
const STAR := 2
const SPIKE := 3

## a flower: [form, sRGB colour, height range m, head radius range m]
const FLOWERS := {
	"yellow": [STAR, Color8(246, 196, 22), Vector2(0.5, 0.78), Vector2(0.055, 0.08)],
	"gold": [DAISY, Color8(250, 178, 18), Vector2(0.55, 0.85), Vector2(0.065, 0.09)],
	"white": [DAISY, Color8(246, 244, 236), Vector2(0.55, 0.85), Vector2(0.065, 0.092)],
	"red": [POPPY, Color8(214, 22, 24), Vector2(0.62, 0.95), Vector2(0.08, 0.11)],
	"magenta": [SPIKE, Color8(198, 40, 214), Vector2(0.95, 1.35), Vector2(0.065, 0.085)],
}

## the drifts' mixes: each patch takes one, by its cell's value ([flower, weight] pairs)
## the psychedelic carpets' hues (magenta, turquoise, violet, tangerine, gold, rose, cobalt), on the wheel without its greens
## (0.17 to 0.48), which would vanish into the sward
const PSY_HUES := [0.86, 0.5, 0.74, 0.06, 0.13, 0.95, 0.62]

const MIXES := [
	[["yellow", 0.82], ["red", 0.1], ["white", 0.08]],
	[["white", 0.55], ["yellow", 0.3], ["red", 0.15]],
	[["red", 0.6], ["yellow", 0.3], ["magenta", 0.1]],
	[["gold", 0.5], ["white", 0.3], ["magenta", 0.2]],
	[["yellow", 0.45], ["white", 0.25], ["red", 0.2], ["magenta", 0.1]],
]

## Oidong Valley pale pastel wildflowers (low-to-moderate saturation, luminous Shangri-La meadow tones)
const PASTEL_FLOWERS := {
	"blush": [DAISY, Color8(248, 206, 220), Vector2(0.52, 0.82), Vector2(0.065, 0.092)],
	"powder_blue": [POPPY, Color8(186, 216, 248), Vector2(0.60, 0.92), Vector2(0.078, 0.108)],
	"lavender": [SPIKE, Color8(214, 196, 246), Vector2(0.88, 1.28), Vector2(0.062, 0.084)],
	"primrose": [STAR, Color8(250, 238, 184), Vector2(0.48, 0.76), Vector2(0.056, 0.082)],
	"peach": [POPPY, Color8(250, 214, 194), Vector2(0.56, 0.86), Vector2(0.072, 0.100)],
	"pearl": [DAISY, Color8(248, 245, 240), Vector2(0.52, 0.82), Vector2(0.065, 0.090)],
}

const PASTEL_MIXES := [
	[["blush", 0.60], ["pearl", 0.24], ["lavender", 0.16]],
	[["powder_blue", 0.56], ["pearl", 0.26], ["primrose", 0.18]],
	[["primrose", 0.54], ["peach", 0.26], ["pearl", 0.20]],
	[["lavender", 0.52], ["blush", 0.28], ["powder_blue", 0.20]],
	[["peach", 0.50], ["blush", 0.26], ["primrose", 0.24]],
]

## Opal Valley opalescent wildflowers (milky aqua, nacre rose, amethyst violet, harlequin blue, fire opal)
const OPAL_FLOWERS := {
	"milk_aqua": [POPPY, Color8(164, 236, 246), Vector2(0.60, 0.94), Vector2(0.080, 0.110)],
	"nacre_rose": [DAISY, Color8(246, 214, 234), Vector2(0.54, 0.84), Vector2(0.068, 0.095)],
	"opal_violet": [SPIKE, Color8(198, 172, 250), Vector2(0.92, 1.32), Vector2(0.064, 0.086)],
	"harlequin_blue": [POPPY, Color8(152, 204, 252), Vector2(0.58, 0.90), Vector2(0.076, 0.106)],
	"fire_opal": [STAR, Color8(252, 192, 148), Vector2(0.52, 0.80), Vector2(0.060, 0.086)],
	"pearl_opal": [DAISY, Color8(238, 246, 252), Vector2(0.54, 0.84), Vector2(0.066, 0.092)],
}

const OPAL_MIXES := [
	[["milk_aqua", 0.56], ["pearl_opal", 0.24], ["opal_violet", 0.20]],
	[["nacre_rose", 0.54], ["pearl_opal", 0.24], ["milk_aqua", 0.22]],
	[["harlequin_blue", 0.52], ["opal_violet", 0.26], ["pearl_opal", 0.22]],
	[["fire_opal", 0.48], ["nacre_rose", 0.28], ["pearl_opal", 0.24]],
	[["opal_violet", 0.50], ["harlequin_blue", 0.26], ["nacre_rose", 0.24]],
]

## THE WEST EXPANSION'S PALETTES (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md, the owner 2026-12-21). "fire": the Firebliss
## Range's red, orange and yellow flowers, no white and no magenta. "alien": the Rift's own flowers, the hues no meadow of
## the old world has (teal, cyan, indigo, black-violet, bone blue), tall spikes leading; albedo only, nothing glows.
const FIRE_FLOWERS := {
	"scarlet": [POPPY, Color8(216, 30, 22), Vector2(0.60, 0.95), Vector2(0.080, 0.112)],
	"ember": [POPPY, Color8(238, 96, 20), Vector2(0.56, 0.88), Vector2(0.074, 0.102)],
	"tangerine": [DAISY, Color8(248, 138, 18), Vector2(0.54, 0.84), Vector2(0.066, 0.092)],
	"sulphur": [STAR, Color8(250, 208, 26), Vector2(0.48, 0.76), Vector2(0.056, 0.082)],
	"amber": [DAISY, Color8(250, 176, 20), Vector2(0.54, 0.84), Vector2(0.064, 0.090)],
	"torch": [SPIKE, Color8(226, 58, 16), Vector2(0.90, 1.30), Vector2(0.064, 0.086)],
}
const FIRE_MIXES := [
	[["scarlet", 0.58], ["ember", 0.26], ["sulphur", 0.16]],
	[["tangerine", 0.56], ["amber", 0.26], ["scarlet", 0.18]],
	[["sulphur", 0.58], ["amber", 0.24], ["ember", 0.18]],
	[["ember", 0.52], ["torch", 0.26], ["sulphur", 0.22]],
	[["amber", 0.46], ["tangerine", 0.28], ["torch", 0.26]],
]
const ALIEN_FLOWERS := {
	"tealstar": [STAR, Color8(18, 206, 186), Vector2(0.50, 0.80), Vector2(0.060, 0.088)],
	"cyanspire": [SPIKE, Color8(40, 190, 246), Vector2(1.05, 1.55), Vector2(0.066, 0.090)],
	"voidbell": [SPIKE, Color8(52, 28, 150), Vector2(1.00, 1.45), Vector2(0.070, 0.094)],
	"bruisecup": [POPPY, Color8(96, 22, 118), Vector2(0.58, 0.92), Vector2(0.084, 0.116)],
	"boneray": [DAISY, Color8(206, 226, 250), Vector2(0.56, 0.86), Vector2(0.070, 0.098)],
	"inkcup": [POPPY, Color8(26, 44, 96), Vector2(0.62, 0.96), Vector2(0.082, 0.112)],
}
const ALIEN_MIXES := [
	[["tealstar", 0.56], ["boneray", 0.22], ["voidbell", 0.22]],
	[["cyanspire", 0.54], ["inkcup", 0.26], ["tealstar", 0.20]],
	[["voidbell", 0.56], ["bruisecup", 0.26], ["boneray", 0.18]],
	[["bruisecup", 0.52], ["cyanspire", 0.28], ["tealstar", 0.20]],
	[["boneray", 0.46], ["tealstar", 0.30], ["inkcup", 0.24]],
]
## a palette by name: its flowers and its mixes (palette_fn may return any of these keys)
const TABLE_PALETTES := {"fire": [FIRE_FLOWERS, FIRE_MIXES], "alien": [ALIEN_FLOWERS, ALIEN_MIXES]}

var seed := 7
var centre := Vector2.ZERO
var radius := 40.0
var height_fn: Callable
var water_fn: Callable
var density := 1.0
## the layout: "scatter" (the meadow's drifts, the default) or "clusters" (big carpets over a share of the land, coverage,
## each about cluster_m across, with a thin scatter of scatter_k between them)
var layout := "scatter"
var coverage := 0.1
var cluster_m := 50.0
var scatter_k := 0.15
## the palette: "meadow" (the reference's flowers), "iridescent" (jewel tones that turn toward a second colour with the
## light, as the prism gum's leaves do) or "psychedelic" (Xanadu: each carpet one saturated hue turning in
## soft rings toward its heart, drifting slowly in time; the meadow's flowers between the carpets)
var palette := "meadow"
## optional per-point palette selector func(x, z) -> String ("pastel", "opalescent", "meadow", "iridescent", "psychedelic", or "" to skip)
var palette_fn: Callable
## optional active-region gate func(at: Vector2, reach: float) -> bool (skips work outside biome regions)
var active_fn: Callable
## points well inside a carpet (one in 23 x 23 grid cells), for a camera to find one
var cluster_points := PackedVector2Array()
## the far field (the owner, 2026-12-17: "visible on the landscape at a distance"): out to far_r (0: none) every drift or
## carpet is a few flat patches on the ground (one a far_step cell where flowers would stand), drawn by
## wildflower_far.gdshader as a stipple of the drift's own colours, fading in as the near ring fades out
var far_r := 0.0
var far_step := 2.4
## the coarse tier: far_step2 cells from far_mid out to far_r
var far_mid := 200.0
var far_step2 := 6.0
## each far patch off its cell's middle, of its own size and outline (2026-12-25: in rows and alike, they drew the cells' grid on every slope
## seen from above); --flower-rows: as they were
static var far_rows := OS.get_cmdline_user_args().has("--flower-rows")
var stats := {}

var _mm_head: MultiMeshInstance3D = null
var _mm_spike: MultiMeshInstance3D = null
var _mat: ShaderMaterial = null
var _mat_far: ShaderMaterial = null
var _mm_far: MultiMeshInstance3D = null


func setup(p_seed: int, p_centre: Vector2, p_radius: float, p_height: Callable, p_water: Callable = Callable()) -> void:
	seed = p_seed
	centre = p_centre
	radius = p_radius
	height_fn = p_height
	water_fn = p_water


## the options by name: layout, coverage, cluster_m, scatter_k, palette, density
func configure(opts: Dictionary) -> void:
	for k: String in opts.keys():
		set(k, opts[k])

func rebuild() -> void:
	_apply(_compute(centre))


## the material, its fade at the ring's rim and its palette's switches (made on the first apply, whichever path lays it)
func _ensure_mat() -> void:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
	_mat.set_shader_parameter("fade_start", radius * 0.78)
	_mat.set_shader_parameter("fade_end", radius * 0.98)
	_mat.set_shader_parameter("hue_drift", 0.035 if palette == "psychedelic" else 0.0)
	_mat.set_shader_parameter("irid", 1.0 if palette == "iridescent" else 0.0)
	if far_r > radius and _mat_far == null:
		_mat_far = ShaderMaterial.new()
		_mat_far.shader = SHADER_FAR
		_mat_far.set_shader_parameter("in_start", radius * 0.66)
		_mat_far.set_shader_parameter("in_end", radius * 0.92)
		_mat_far.set_shader_parameter("out_start", far_r * 0.8)
		_mat_far.set_shader_parameter("out_end", far_r)
		_mat_far.set_shader_parameter("ragged", 0.0 if far_rows else 1.0)
		# KRATOR_WF_FAR_DEBUG=1 paints every far patch solid magenta (where the field lies, whatever its stipple shows)
		_mat_far.set_shader_parameter("debug_solid", OS.get_environment("KRATOR_WF_FAR_DEBUG") == "1")
		_mat_far.set_shader_parameter("hue_drift", 0.035 if palette == "psychedelic" else 0.0)

## lays the ring round the walker as it moves: eye_fn() gives the eye (x, z) in this node's frame; the ring is laid again on
## a worker once the eye has gone move_k of the radius from the last centre (the flowers are the world grid's, so the new
## ring keeps every flower the old one had)
var eye_fn: Callable
var move_k := 0.3
var _task := -1
var _res := {}
var _meshes: Array = []


func follow(p_eye: Callable) -> void:
	eye_fn = p_eye
	set_process(true)


func _sync_origin() -> void:
	if not is_inside_tree():
		return
	var orig := -global_position
	if _mat != null:
		_mat.set_shader_parameter("stream_origin", orig)
	if _mat_far != null:
		_mat_far.set_shader_parameter("stream_origin", orig)


func _process(_dt: float) -> void:
	_sync_origin()
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if not eye_fn.is_valid():
		return
	var e: Vector2 = eye_fn.call()
	if stats.is_empty() or e.distance_to(centre) > radius * move_k:
		centre = e
		_task = WorkerThreadPool.add_task(func() -> void: _res = _compute(e), true, "wildflowers")


## the worker joined (tests, and before the scene frees)
func settle() -> void:
	if _task != -1:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
		_apply(_res)


## join any running worker and ensure the ring is built synchronously at p_centre (used after camera jumps)
func settle_at(p_centre: Vector2) -> void:
	settle()
	if stats.is_empty() or p_centre.distance_to(centre) > radius * move_k:
		centre = p_centre
		_apply(_compute(p_centre))


func _exit_tree() -> void:
	if _task != -1:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1


func _apply(R: Dictionary) -> void:
	_ensure_mat()
	var at: Vector2 = R["centre"]
	if _meshes.is_empty():
		_meshes = [_head_mesh(), _spike_mesh()]
	_mm_head = _fill(_mm_head, "Heads", _meshes[0], R["heads"], at)
	_mm_spike = _fill(_mm_spike, "Spikes", _meshes[1], R["spikes"], at)
	if R.has("far") and _mat_far != null:
		if _meshes.size() < 3:
			_meshes.append(_far_mesh())
		_mm_far = _fill(_mm_far, "Far", _meshes[2], R["far"], at, _mat_far, far_r)
	_sync_origin()
	cluster_points = R["cpts"]
	stats = R["stats"]


## the flowers of a disc round at: [transform, custom] lists, from the world grid's hashes alone (safe on a worker: it
## reads only this node's settings, the noise it makes and the two callables)
func _compute(at: Vector2) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var reach := maxf(radius, far_r)
	if active_fn.is_valid() and not bool(active_fn.call(at, reach)):
		return {"centre": at, "heads": PackedFloat32Array(), "spikes": PackedFloat32Array(), "cpts": PackedVector2Array(), "far": PackedFloat32Array(), "stats": {"heads": 0, "spikes": 0, "far": 0, "in_clusters": 0, "threshold": 0.0, "ms": Time.get_ticks_msec() - t0}}
	var cell := FastNoiseLite.new()
	cell.noise_type = FastNoiseLite.TYPE_CELLULAR
	cell.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	cell.frequency = 0.07
	cell.seed = seed
	var patch := FastNoiseLite.new()
	patch.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	patch.frequency = 0.045
	patch.seed = seed + 11
	var clump := FastNoiseLite.new()
	clump.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	clump.frequency = 0.55
	clump.seed = seed + 23
	# the clusters: a slow fractal field, its top share (coverage) the carpets; a cellular field of the same scale names
	# each carpet's colour
	var big := FastNoiseLite.new()
	big.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	big.fractal_type = FastNoiseLite.FRACTAL_FBM
	big.fractal_octaves = 3
	big.frequency = 1.0 / maxf(8.0, cluster_m)
	big.seed = seed + 31
	var bigcell := FastNoiseLite.new()
	bigcell.noise_type = FastNoiseLite.TYPE_CELLULAR
	bigcell.cellular_return_type = FastNoiseLite.RETURN_CELL_VALUE
	bigcell.frequency = 0.8 / maxf(8.0, cluster_m)
	bigcell.seed = seed + 37
	var clusters := layout == "clusters"
	var thr := _threshold(big, coverage) if clusters else 0.0
	var heads: Array = []
	var spikes: Array = []
	var in_cluster := 0
	var cpts := PackedVector2Array()
	# a world grid, so a flower is the same wherever the disc is centred (a ring that follows the walker relays the same)
	var i0 := int(floor((at.x - radius) / STEP))
	var i1 := int(ceil((at.x + radius) / STEP))
	var j0 := int(floor((at.y - radius) / STEP))
	var j1 := int(ceil((at.y + radius) / STEP))
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var x := (float(i) + _u(i, j, 1)) * STEP
			var z := (float(j) + _u(i, j, 2)) * STEP
			if Vector2(x, z).distance_to(at) > radius:
				continue
			var cl := 0.5 + 0.5 * clump.get_noise_2d(x, z)
			var p := 0.0
			var inside := 0.0
			var nb := 0.0
			if clusters:
				# a carpet: dense inside, a soft rim; between the carpets a thin scatter (scatter_k of the meadow's)
				nb = big.get_noise_2d(x, z)
				inside = smoothstep(thr, thr + 0.07, nb)
				var open := smoothstep(-0.15, 0.35, patch.get_noise_2d(x, z))
				p = maxf(inside * (0.7 + 0.3 * cl) * 1.6, open * (0.25 + 0.75 * cl) * scatter_k)
			else:
				var open2 := smoothstep(-0.15, 0.35, patch.get_noise_2d(x, z))
				p = open2 * (0.25 + 0.75 * cl)
			if _u(i, j, 3) > p * density * 1.15:
				continue
			if water_fn.is_valid() and bool(water_fn.call(x, z)):
				continue
			var pal_here := str(palette_fn.call(x, z)) if palette_fn.is_valid() else palette
			if pal_here == "":
				continue
			var form := DAISY
			var c := Color.WHITE
			var hrng := Vector2(0.55, 0.85)
			var rrng := Vector2(0.065, 0.09)
			if pal_here == "psychedelic" and inside > 0.5:
				# a carpet of one hue, turning in soft rings toward its heart (the field's own contours), a little noise
				var hue := float(PSY_HUES[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * PSY_HUES.size()), 0, PSY_HUES.size() - 1)])
				hue = _no_green(hue + (nb - thr) * 1.8 + (cl - 0.5) * 0.06)
				var fu := _u(i, j, 4)
				form = DAISY if fu < 0.38 else (STAR if fu < 0.68 else (POPPY if fu < 0.86 else SPIKE))
				c = Color.from_hsv(hue, lerpf(0.85, 1.0, _u(i, j, 12)), lerpf(0.88, 1.0, _u(i, j, 13)))
				var fk: Array = FLOWERS[["white", "red", "yellow", "magenta"][form]]
				hrng = fk[2]
				rrng = fk[3]
				in_cluster += 1
			elif pal_here == "pastel" or pal_here == "opalescent":
				var is_op := pal_here == "opalescent"
				var fdict: Dictionary = OPAL_FLOWERS if is_op else PASTEL_FLOWERS
				var mlist: Array = OPAL_MIXES if is_op else PASTEL_MIXES
				var mix_p: Array
				if clusters and inside > 0.5:
					mix_p = mlist[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * mlist.size()), 0, mlist.size() - 1)]
					mix_p = [[(mix_p[0] as Array)[0], float((mix_p[0] as Array)[1]) * 2.0]] + mix_p.slice(1)
					in_cluster += 1
				else:
					mix_p = mlist[clampi(int((cell.get_noise_2d(x, z) * 0.5 + 0.5) * mlist.size()), 0, mlist.size() - 1)]
				var name_p := _pick(mix_p, _u(i, j, 4))
				if _u(i, j, 5) < (0.035 if is_op else 0.03):
					name_p = "opal_violet" if is_op else "lavender"
				var fp: Array = fdict[name_p]
				form = int(fp[0])
				c = fp[1]
				hrng = fp[2]
				rrng = fp[3]
				if is_op:
					var h_sh := fposmod(c.h + (_u(i, j, 14) - 0.5) * 0.06, 1.0)
					if h_sh > 0.21 and h_sh < 0.44:
						h_sh = _no_green(h_sh)
					c = Color.from_hsv(h_sh, clampf(c.s + (_u(i, j, 12) - 0.5) * 0.08, 0.04, 0.48), clampf(c.v + (_u(i, j, 13) - 0.5) * 0.05, 0.90, 1.0))
			elif TABLE_PALETTES.has(pal_here):
				# a table palette (fire, alien): its cell's mix, a carpet's leading flower doubled; no stray magenta
				var tfl: Dictionary = (TABLE_PALETTES[pal_here] as Array)[0]
				var tmx: Array = (TABLE_PALETTES[pal_here] as Array)[1]
				var mix_t: Array
				if clusters and inside > 0.5:
					mix_t = tmx[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * tmx.size()), 0, tmx.size() - 1)]
					mix_t = [[(mix_t[0] as Array)[0], float((mix_t[0] as Array)[1]) * 2.0]] + mix_t.slice(1)
					in_cluster += 1
				else:
					mix_t = tmx[clampi(int((cell.get_noise_2d(x, z) * 0.5 + 0.5) * tmx.size()), 0, tmx.size() - 1)]
				var ft: Array = tfl[_pick(mix_t, _u(i, j, 4))]
				form = int(ft[0])
				c = ft[1]
				hrng = ft[2]
				rrng = ft[3]
			else:
				var mix: Array
				if clusters and inside > 0.5:
					# a meadow carpet: its cell's mix, its leading flower doubled, so a carpet reads as one colour
					mix = MIXES[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * MIXES.size()), 0, MIXES.size() - 1)]
					mix = [[(mix[0] as Array)[0], float((mix[0] as Array)[1]) * 2.0]] + mix.slice(1)
					in_cluster += 1
				else:
					mix = MIXES[clampi(int((cell.get_noise_2d(x, z) * 0.5 + 0.5) * MIXES.size()), 0, MIXES.size() - 1)]
				var name := _pick(mix, _u(i, j, 4))
				# a few magenta spikes stand everywhere, as in a real meadow
				if _u(i, j, 5) < 0.025:
					name = "magenta"
				var f: Array = FLOWERS[name]
				form = int(f[0])
				c = f[1]
				hrng = f[2]
				rrng = f[3]
				if pal_here == "iridescent":
					# jewel tones: a drift's (or a carpet's) hue from its cell, each flower a little off it, never a green
					var cv := bigcell.get_noise_2d(x, z) if (clusters and inside > 0.5) else cell.get_noise_2d(x, z)
					c = Color.from_hsv(_no_green(cv * 0.5 + 0.5 + (_u(i, j, 14) - 0.5) * 0.22), lerpf(0.7, 0.92, _u(i, j, 12)), lerpf(0.86, 1.0, _u(i, j, 13)))
			if inside > 0.9 and (i % 23 == 0) and (j % 23 == 0):
				cpts.append(Vector2(x, z))
			var h := lerpf(hrng.x, hrng.y, _u(i, j, 6))
			var hr := lerpf(rrng.x, rrng.y, _u(i, j, 7))
			var y := float(height_fn.call(x, z)) - 0.03
			var yaw := _u(i, j, 8) * TAU
			var lean := (_u(i, j, 9) - 0.5) * 0.18
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean)
			b = b.scaled_local(Vector3(hr, h, hr))
			var cl2: Color = c.srgb_to_linear()
			var v := 0.92 + 0.16 * _u(i, j, 10)
			var style_off := 4.0 if pal_here == "pastel" else (8.0 if pal_here == "opalescent" else 0.0)
			var cust := Color(cl2.r * v, cl2.g * v, cl2.b * v, style_off + float(form) + _u(i, j, 11) * 0.98)
			(spikes if form == SPIKE else heads).append([Transform3D(b, Vector3(x, y, z)), cust])
	# THE FAR FIELD: the same fields, a coarser grid, no clump: each cell where flowers would stand is a patch of the
	# drift's colour (its mix's flowers averaged; a carpet's own hue), its density the chance a flower stands there
	var far: Array = []
	# two tiers (the owner, 2026-12-18: the far slope across a valley showed none): far_step out to far_mid, then
	# far_step2 out to far_r, so a drift on the next hillside is a sheet of its colour at a tenth of the patches
	var tiers: Array = [[far_step, radius * 0.6, minf(far_mid, far_r)]]
	if far_r > far_mid:
		tiers.append([far_step2, far_mid, far_r])
	for tier: Array in (tiers if far_r > radius else []):
		var fs: float = tier[0]
		var r_in: float = tier[1]
		var r_out: float = tier[2]
		var fi0 := int(floor((at.x - r_out) / fs))
		var fi1 := int(ceil((at.x + r_out) / fs))
		var fj0 := int(floor((at.y - r_out) / fs))
		var fj1 := int(ceil((at.y + r_out) / fs))
		for fj in range(fj0, fj1 + 1):
			for fi in range(fi0, fi1 + 1):
				var x := (float(fi) + (0.5 if far_rows else lerpf(-0.1, 1.1, _u(fi, fj, 32)))) * fs
				var z := (float(fj) + (0.5 if far_rows else lerpf(-0.1, 1.1, _u(fi, fj, 33)))) * fs
				var dd := Vector2(x, z).distance_to(at)
				if dd > r_out or dd < r_in:
					continue
				var open := smoothstep(-0.15, 0.35, patch.get_noise_2d(x, z))
				var inside := 0.0
				var nb := 0.0
				var p := open * 0.62
				if clusters:
					nb = big.get_noise_2d(x, z)
					inside = smoothstep(thr, thr + 0.07, nb)
					p = maxf(inside * 0.85 * 1.6, open * 0.62 * scatter_k)
				p *= density
				if p < 0.1:
					continue
				if water_fn.is_valid() and bool(water_fn.call(x, z)):
					continue
				var pal_far := str(palette_fn.call(x, z)) if palette_fn.is_valid() else palette
				if pal_far == "":
					continue
				var c := _far_colour(x, z, inside, nb, thr, cell, bigcell, clusters, pal_far)
				var y := float(height_fn.call(x, z))
				var dx := float(height_fn.call(x + 1.0, z)) - float(height_fn.call(x - 1.0, z))
				var dz := float(height_fn.call(x, z + 1.0)) - float(height_fn.call(x, z - 1.0))
				var n := Vector3(-dx, 2.0, -dz).normalized()
				var tx := Vector3(1.0, 0.0, 0.0)
				tx = (tx - n * n.dot(tx)).normalized()
				var tz := tx.cross(n)
				var sz := fs * (1.5 if far_rows else lerpf(1.4, 2.9, _u(fi, fj, 34) * _u(fi, fj, 35)))
				var long := 1.0 if far_rows else lerpf(1.0, 1.7, _u(fi, fj, 36))
				var b := Basis(tx * sz * long, n, tz * sz).rotated(n, _u(fi, fj, 31) * TAU)
				# lifted to the sward's tops (0.35 m), where the near flowers' heads stand; negative alpha flags opalescent far shimmer
				var den_a := -clampf(p, 0.001, 1.0) if pal_far == "opalescent" else clampf(p, 0.0, 1.0)
				far.append([Transform3D(b, Vector3(x, y + 0.35, z)), Color(c.r, c.g, c.b, den_a)])
	return {"centre": at, "heads": _pack(heads), "spikes": _pack(spikes), "cpts": cpts, "far": _pack(far), "stats": {"heads": heads.size(), "spikes": spikes.size(), "far": far.size(), "in_clusters": in_cluster, "threshold": snappedf(thr, 0.001), "ms": Time.get_ticks_msec() - t0}}


## a far patch's colour (linear): a psychedelic carpet's hue at its heart, an iridescent drift's cell hue, else the
## drift's mix (a carpet's with its leading flower doubled) averaged by weight
func _far_colour(x: float, z: float, inside: float, nb: float, thr: float, cell: FastNoiseLite, bigcell: FastNoiseLite, clusters: bool, pal_here: String = "") -> Color:
	var pal := pal_here if pal_here != "" else palette
	if pal == "psychedelic" and inside > 0.5:
		var hue := float(PSY_HUES[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * PSY_HUES.size()), 0, PSY_HUES.size() - 1)])
		return Color.from_hsv(_no_green(hue + (nb - thr) * 1.8), 0.92, 0.94).srgb_to_linear()
	if pal == "iridescent":
		var cv := bigcell.get_noise_2d(x, z) if (clusters and inside > 0.5) else cell.get_noise_2d(x, z)
		return Color.from_hsv(_no_green(cv * 0.5 + 0.5), 0.8, 0.93).srgb_to_linear()
	var fdict: Dictionary = FLOWERS
	var mlist: Array = MIXES
	if pal == "pastel":
		fdict = PASTEL_FLOWERS
		mlist = PASTEL_MIXES
	elif pal == "opalescent":
		fdict = OPAL_FLOWERS
		mlist = OPAL_MIXES
	elif TABLE_PALETTES.has(pal):
		fdict = (TABLE_PALETTES[pal] as Array)[0]
		mlist = (TABLE_PALETTES[pal] as Array)[1]
	var mix: Array
	if clusters and inside > 0.5:
		mix = mlist[clampi(int((bigcell.get_noise_2d(x, z) * 0.5 + 0.5) * mlist.size()), 0, mlist.size() - 1)]
		# a carpet reads from afar as its leading flower: the mix averaged gave beige (2026-12-17), so it leads at four times its weight
		mix = [[(mix[0] as Array)[0], float((mix[0] as Array)[1]) * 4.0]] + mix.slice(1)
	else:
		mix = mlist[clampi(int((cell.get_noise_2d(x, z) * 0.5 + 0.5) * mlist.size()), 0, mlist.size() - 1)]
	var acc := Color(0, 0, 0)
	var tot := 0.0
	for e: Array in mix:
		var c: Color = ((fdict[str(e[0])] as Array)[1] as Color).srgb_to_linear()
		acc += c * float(e[1])
		tot += float(e[1])
	return Color(acc.r / tot, acc.g / tot, acc.b / tot)


## the far field's patch: a flat quad of unit size in x and z, centred
static func _far_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var pts := [Vector3(-0.5, 0.0, -0.5), Vector3(0.5, 0.0, -0.5), Vector3(0.5, 0.0, 0.5), Vector3(-0.5, 0.0, 0.5)]
	var uvs := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uvs[k])
		st.add_vertex(pts[k])
	return st.commit()

## a hue on the wheel with the greens and green-cyans (0.17 to 0.48) cut out: the rest of the wheel stretched over the turn
static func _no_green(h: float) -> float:
	var g := fposmod(h, 1.0) * 0.69
	return g if g < 0.17 else g + 0.31


## the field's value above which the given share of the land lies: its quantile over a seeded 64 x 64 sample of a
## square forty clusters wide (so 10% coverage is 10% of the open land, whatever the field's spread)
static func _threshold(f: FastNoiseLite, share: float) -> float:
	var vals := PackedFloat32Array()
	var span := 40.0 / maxf(1e-4, f.frequency)
	for b in 64:
		for a in 64:
			vals.append(f.get_noise_2d((float(a) + 0.5) / 64.0 * span - span * 0.5, (float(b) + 0.5) / 64.0 * span - span * 0.5))
	vals.sort()
	return vals[clampi(int((1.0 - clampf(share, 0.0, 1.0)) * float(vals.size())), 0, vals.size() - 1)]

func _u(i: int, j: int, salt: int) -> float:
	return KRand.unit(KRand.hash_ints(seed, [i, j, salt]))


static func _pick(mix: Array, u: float) -> String:
	var tot := 0.0
	for e: Array in mix:
		tot += float(e[1])
	var acc := 0.0
	for e: Array in mix:
		acc += float(e[1]) / tot
		if u <= acc:
			return str(e[0])
	return str((mix[mix.size() - 1] as Array)[0])


## [transform, custom] pairs as a MultiMesh buffer (12 floats of transform by rows, then 4 of custom data)
static func _pack(items: Array) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(items.size() * 16)
	var o := 0
	for it: Array in items:
		var tr: Transform3D = it[0]
		var c: Color = it[1]
		var b := tr.basis
		buf[o] = b.x.x; buf[o + 1] = b.y.x; buf[o + 2] = b.z.x; buf[o + 3] = tr.origin.x
		buf[o + 4] = b.x.y; buf[o + 5] = b.y.y; buf[o + 6] = b.z.y; buf[o + 7] = tr.origin.y
		buf[o + 8] = b.x.z; buf[o + 9] = b.y.z; buf[o + 10] = b.z.z; buf[o + 11] = tr.origin.z
		buf[o + 12] = c.r; buf[o + 13] = c.g; buf[o + 14] = c.b; buf[o + 15] = c.a
		o += 16
	return buf


func _fill(mmi: MultiMeshInstance3D, nm: String, mesh: Mesh, buf: PackedFloat32Array, at: Vector2, mat: Material = null, reach: float = -1.0) -> MultiMeshInstance3D:
	if mmi == null:
		mmi = MultiMeshInstance3D.new()
		mmi.name = nm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.material_override = mat if mat != null else _mat
		add_child(mmi)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = buf.size() / 16
	mm.buffer = buf
	var rr := radius if reach < 0.0 else reach
	mm.custom_aabb = AABB(Vector3(at.x - rr - 4.0, -10000.0, at.y - rr - 4.0), Vector3(rr * 2.0 + 8.0, 20000.0, rr * 2.0 + 8.0))
	mmi.multimesh = mm
	return mmi


## a stem (two crossed thin cards, unit height) and a head: a disc of radius 1 tilted 22 deg at its top. COLOR.r is the
## part, COLOR.g the height share; the instance's basis scales x/z by the head's radius and y by the plant's height
static func _head_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stem(st, 0.22, 0.96)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(22.0))
	var q := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	var pts: Array = []
	for c: Vector2 in q:
		pts.append(tilt * Vector3(c.x, 0.0, c.y) + Vector3(0.0, 1.0, 0.0))
	for k in [0, 1, 2, 0, 2, 3]:
		var c2: Vector2 = q[k]
		st.set_color(Color(0.5, 1.0, 0.0))
		st.set_uv(c2 * 0.5 + Vector2(0.5, 0.5))
		st.set_normal(Vector3.UP)
		st.add_vertex(pts[k])
	return st.commit()


## a stem and two crossed cards from 42% of the height to the top: the spike's florets
static func _spike_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stem(st, 0.18, 0.5)
	for a in [0.0, PI * 0.5]:
		var s := Vector3(cos(a), 0.0, sin(a))
		var y0 := 0.42
		var corners := [[-1.0, y0, 0.0], [1.0, y0, 0.0], [1.0, 1.0, 1.0], [-1.0, 1.0, 1.0]]
		for k in [0, 1, 2, 0, 2, 3]:
			var c: Array = corners[k]
			st.set_color(Color(1.0, float(c[1]), 0.0))
			st.set_uv(Vector2(float(c[0]) * 0.5 + 0.5, float(c[2])))
			st.set_normal(Vector3.UP)
			st.add_vertex(s * float(c[0]) + Vector3(0.0, float(c[1]), 0.0))
	return st.commit()


static func _stem(st: SurfaceTool, w: float, top: float) -> void:
	for a in [0.0, PI * 0.5]:
		var s := Vector3(cos(a), 0.0, sin(a)) * w * 0.5
		var corners := [[-1.0, 0.0], [1.0, 0.0], [1.0, top], [-1.0, top]]
		for k in [0, 1, 2, 0, 2, 3]:
			var c: Array = corners[k]
			st.set_color(Color(0.0, float(c[1]), 0.0))
			st.set_uv(Vector2(float(c[0]) * 0.5 + 0.5, float(c[1])))
			st.set_normal(Vector3.UP)
			st.add_vertex(s * float(c[0]) + Vector3(0.0, float(c[1]), 0.0))
