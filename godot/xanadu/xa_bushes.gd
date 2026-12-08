extends Node3D
## THE SWARD'S BUSHES, NEAR (the owner, 2026-12-08: "we better have some up-close bushes so they don't disappear when you get
## close"). esper/es_ground.gdshader paints the far sward's bushes (its 8 m cells, about one in five holding a dark rounded
## shrub) from 120 m out; inside 210 m this draws them as meshes, ONE FOR EACH PAINTED BUSH: the same cells, the same lattice hash
## (hsh() and vn(), bit for bit), the same offsets, radii and density field, so the painted bush becomes the real one as the eye
## comes near, where it was. Under the scene's anchor, in its frame (as the sward and the plants), rebuilt as the eye moves 24 m.
## Kept off what the sward keeps off: water, a town's core, slopes too steep for it; and clear of a trail by its own radius and
## the tread (the plants' test: xa_flora.gd _in_house).

const XaFlora := preload("res://xanadu/xa_flora.gd")

const CELL := 8.0                     # es_ground.gdshader's sward layer 1
const OFF := Vector2(3.7, 11.9)       # its lattice offset (vec2(3.7, 11.9) * lay, lay 1)
const NEAR := 210.0                   # drawn within this of the eye (the paint comes in at 120-220 m)
const MOVE := 24.0
const HEIGHT := 2.4                   # the painted shadow's bush height
const LIFT := 1.5                     # es_ground's bc is a ground albedo before its lighting lift; a leaf's own albedo, matched by eye on the RTX shots

var sampler: RefCounted = null        # xanadu/xa_sampler.gd: terrain_h, slope, water_h, kept_out (scene frame)
var cam: Camera3D = null
var _mm: MultiMesh = null
var _mmi: MultiMeshInstance3D = null
var _last := Vector2(INF, INF)
var count := 0
var placed: Array[Transform3D] = []   # the last build's transforms (a headless renderer keeps no MultiMesh data to read back)


## es_ground.gdshader hsh(): GLSL's 32-bit signed products, as GDScript's 64-bit ones masked
static func hsh(px: float, pz: float) -> float:
	var a := (int(px) * 73856093) & 0xFFFFFFFF
	var b := (int(pz) * 19349663) & 0xFFFFFFFF
	var h := a ^ b
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = h ^ (h >> 16)
	return float(h & 16777215) / 16777215.0


static func vn(px: float, pz: float) -> float:
	var ix := floorf(px)
	var iz := floorf(pz)
	var fx := px - ix
	var fz := pz - iz
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := hsh(ix, iz)
	var b := hsh(ix + 1.0, iz)
	var c := hsh(ix, iz + 1.0)
	var d := hsh(ix + 1.0, iz + 1.0)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


## the painted bush of a cell (cell indices in the shader's lattice), or an empty array: [x, z, radius m, colour mix]
static func bush_of(ci: float, cj: float) -> Array:
	var ox := hsh(ci + 5.0, cj + 74.0) * 0.7 + 0.15
	var oz := hsh(ci + 83.0, cj + 9.0) * 0.7 + 0.15
	var sq := (Vector2(ci + ox, cj + oz) - OFF) * CELL      # the bush's centre in the shader's sq (v_w + noise_off: the scene frame)
	var bden := 0.2 + 0.25 * smoothstep(0.4, 0.8, vn(sq.x * 0.006 + 7.0, sq.y * 0.006 + 3.0))
	if hsh(ci + 47.0, cj + 29.0) >= bden:
		return []
	var rad := (0.30 + 0.22 * hsh(ci + 19.0, cj + 3.0)) * CELL
	return [sq.x, sq.y, rad, hsh(ci + 9.0, cj + 9.0)]


func _ready() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = _bush_mesh()
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "NearBushes"
	_mmi.multimesh = _mm
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_mmi.visibility_range_end = NEAR + 10.0
	_mmi.visibility_range_end_margin = 20.0
	_mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(_mmi)


func _process(_dt: float) -> void:
	if sampler == null or cam == null or not is_inside_tree():
		return
	var e := (get_parent() as Node3D).to_local(cam.global_position) if get_parent() is Node3D else cam.global_position
	var e2 := Vector2(e.x, e.z)
	if e2.distance_to(_last) < MOVE:
		return
	_last = e2
	rebuild(e2)


## the bushes round a scene-frame point
func rebuild(at: Vector2) -> void:
	var xs: Array[Transform3D] = []
	var cs: Array[Color] = []
	var s0 := at / CELL + OFF
	var n := int(ceil(NEAR / CELL)) + 1
	var gmax: float = sampler.get("grass_slope_max") if sampler.get("grass_slope_max") != null else 0.42
	var fl: Variant = sampler.get("flora")
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var ci := floorf(s0.x) + i
			var cj := floorf(s0.y) + j
			var b := bush_of(ci, cj)
			if b.is_empty():
				continue
			var x: float = b[0]
			var z: float = b[1]
			if Vector2(x, z).distance_to(at) > NEAR:
				continue
			var r: float = b[2]
			if bool(sampler.call("kept_out", x, z)) or float(sampler.call("slope", x, z)) > gmax:
				continue
			if fl != null and bool((fl as Object).call("_in_house", x, z, r + 1.5 - XaFlora.TRAIL_CLEAR)):
				continue
			var y: float = sampler.call("terrain_h", x, z)
			if float(sampler.call("water_h", x, z)) > y - 0.2:
				continue
			var yaw := hsh(ci + 61.0, cj + 17.0) * TAU
			var basis := Basis(Vector3.UP, yaw).scaled(Vector3(r, HEIGHT * (0.8 + 0.4 * hsh(ci + 3.0, cj + 41.0)), r * (0.8 + 0.25 * hsh(ci + 71.0, cj + 2.0))))
			xs.append(Transform3D(basis, Vector3(x, y - 0.25, z)))
			# es_ground's bc, the dome's mid tone (linear)
			var k: float = b[3]
			cs.append(Color(lerpf(0.030, 0.052, k), lerpf(0.056, 0.066, k), lerpf(0.022, 0.026, k)) * LIFT)
	_mm.instance_count = xs.size()
	for q in range(xs.size()):
		_mm.set_instance_transform(q, xs[q])
		_mm.set_instance_color(q, cs[q])
	count = xs.size()
	placed = xs


## a shrub of unit radius and height: five lumps merged (a mound of foliage, not a ball), a leafy roughness on its normals
static func _bush_mesh() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lumps := [Vector4(0.0, 0.55, 0.0, 0.62), Vector4(0.42, 0.42, 0.18, 0.46), Vector4(-0.36, 0.40, 0.30, 0.44),
		Vector4(0.10, 0.38, -0.45, 0.44), Vector4(-0.25, 0.70, -0.15, 0.40)]
	for L_v: Variant in lumps:
		var L: Vector4 = L_v
		var sph := SphereMesh.new()
		sph.radius = 1.0
		sph.height = 2.0
		sph.radial_segments = 10
		sph.rings = 6
		var arr := sph.get_mesh_arrays()
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in range(0, I.size(), 3):
			for m in [0, 1, 2]:
				var v: Vector3 = V[I[t + m]]
				var nn: Vector3 = N[I[t + m]]
				var w := 1.0 + 0.12 * sin(v.x * 7.0 + v.z * 5.0) * cos(v.y * 6.0)
				st.set_normal(nn)
				st.add_vertex(Vector3(L.x, maxf(L.y + v.y * L.w * w, 0.0), L.z) + Vector3(v.x, 0.0, v.z) * L.w * w)
	st.generate_normals()
	var mesh := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	var nt := NoiseTexture2D.new()
	nt.as_normal_map = true
	nt.bump_strength = 12.0
	nt.seamless = true
	var nz := FastNoiseLite.new()
	nz.frequency = 0.09
	nt.noise = nz
	mat.normal_enabled = true
	mat.normal_texture = nt
	mat.normal_scale = 1.4
	# the leaves' clusters and the dark gaps between them (a lumpy mound read as a rock without them), and the light through
	# the leaves on the side away from the sun
	var at := NoiseTexture2D.new()
	at.seamless = true
	var an := FastNoiseLite.new()
	an.frequency = 0.11
	an.fractal_octaves = 3
	at.noise = an
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.38, 0.40, 0.34))
	ramp.set_color(1, Color(1.0, 1.0, 1.0))
	at.color_ramp = ramp
	mat.albedo_texture = at
	mat.backlight_enabled = true
	mat.backlight = Color(0.10, 0.16, 0.05)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(3.2, 3.2, 3.2)
	mesh.surface_set_material(0, mat)
	return mesh
