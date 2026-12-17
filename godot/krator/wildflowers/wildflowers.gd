extends Node3D
## Stylised meadow wildflowers in drifts (the owner's reference, 2026-12-16): flat, saturated heads on thin stems standing
## out of the sward, yellow and white daisies, red poppies, magenta spikes. Two meshes (a stemmed head, a spike), one
## MultiMesh each, drawn by shaders/wildflower.gdshader: every head is drawn in its fragment shader, no texture.
## Drifts: a cellular field gives each patch of ground (10 to 20 m) its own mix, a slow field opens and closes the
## patches, a fine one clumps them. Seeded from KRand by (seed, grid cell, salt), never by draw order.
##   setup(seed, centre, radius, height_fn(x, z) -> float, water_fn(x, z) -> bool [, palette])
##   rebuild(): lays them; stats {heads, spikes, ms}
## The node sits under the open world's anchor (the scene frame), as krator/lplant/lplant_field.gd does.

const SHADER := preload("res://shaders/wildflower.gdshader")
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
const MIXES := [
	[["yellow", 0.82], ["red", 0.1], ["white", 0.08]],
	[["white", 0.55], ["yellow", 0.3], ["red", 0.15]],
	[["red", 0.6], ["yellow", 0.3], ["magenta", 0.1]],
	[["gold", 0.5], ["white", 0.3], ["magenta", 0.2]],
	[["yellow", 0.45], ["white", 0.25], ["red", 0.2], ["magenta", 0.1]],
]

var seed := 7
var centre := Vector2.ZERO
var radius := 40.0
var height_fn: Callable
var water_fn: Callable
var density := 1.0
var stats := {}

var _mm_head: MultiMeshInstance3D = null
var _mm_spike: MultiMeshInstance3D = null
var _mat: ShaderMaterial = null


func setup(p_seed: int, p_centre: Vector2, p_radius: float, p_height: Callable, p_water: Callable = Callable()) -> void:
	seed = p_seed
	centre = p_centre
	radius = p_radius
	height_fn = p_height
	water_fn = p_water


func rebuild() -> void:
	var t0 := Time.get_ticks_msec()
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		_mat.set_shader_parameter("fade_start", radius * 0.78)
		_mat.set_shader_parameter("fade_end", radius * 0.98)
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
	var heads: Array = []
	var spikes: Array = []
	var n := int(ceil(radius / STEP))
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var jx := _u(i, j, 1)
			var jz := _u(i, j, 2)
			var x := centre.x + (float(i) + jx - 0.5) * STEP
			var z := centre.y + (float(j) + jz - 0.5) * STEP
			if Vector2(x, z).distance_to(centre) > radius:
				continue
			# a patch opens where the slow field is high, and the fine one clumps the flowers inside it
			var open := smoothstep(-0.15, 0.35, patch.get_noise_2d(x, z))
			var cl := 0.5 + 0.5 * clump.get_noise_2d(x, z)
			var p := open * (0.25 + 0.75 * cl) * density
			if _u(i, j, 3) > p * 1.15:
				continue
			if water_fn.is_valid() and bool(water_fn.call(x, z)):
				continue
			var mix: Array = MIXES[clampi(int((cell.get_noise_2d(x, z) * 0.5 + 0.5) * MIXES.size()), 0, MIXES.size() - 1)]
			var name := _pick(mix, _u(i, j, 4))
			# a few magenta spikes stand everywhere, as in a real meadow
			if _u(i, j, 5) < 0.025:
				name = "magenta"
			var f: Array = FLOWERS[name]
			var form := int(f[0])
			var h := lerpf((f[2] as Vector2).x, (f[2] as Vector2).y, _u(i, j, 6))
			var hr := lerpf((f[3] as Vector2).x, (f[3] as Vector2).y, _u(i, j, 7))
			var y := float(height_fn.call(x, z)) - 0.03
			var yaw := _u(i, j, 8) * TAU
			var lean := (_u(i, j, 9) - 0.5) * 0.18
			var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, lean)
			b = b.scaled_local(Vector3(hr, h, hr))
			var c: Color = (f[1] as Color).srgb_to_linear()
			var v := 0.92 + 0.16 * _u(i, j, 10)
			var cust := Color(c.r * v, c.g * v, c.b * v, float(form) + _u(i, j, 11) * 0.98)
			(spikes if form == SPIKE else heads).append([Transform3D(b, Vector3(x, y, z)), cust])
	_mm_head = _fill(_mm_head, "Heads", _head_mesh(), heads)
	_mm_spike = _fill(_mm_spike, "Spikes", _spike_mesh(), spikes)
	stats = {"heads": heads.size(), "spikes": spikes.size(), "ms": Time.get_ticks_msec() - t0}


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


func _fill(mmi: MultiMeshInstance3D, nm: String, mesh: Mesh, items: Array) -> MultiMeshInstance3D:
	if mmi == null:
		mmi = MultiMeshInstance3D.new()
		mmi.name = nm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.material_override = _mat
		add_child(mmi)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = items.size()
	for k in range(items.size()):
		mm.set_instance_transform(k, items[k][0])
		mm.set_instance_custom_data(k, items[k][1])
	mm.custom_aabb = AABB(Vector3(centre.x - radius - 2.0, -10000.0, centre.y - radius - 2.0), Vector3(radius * 2.0 + 4.0, 20000.0, radius * 2.0 + 4.0))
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
