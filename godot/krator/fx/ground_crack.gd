class_name KGroundCrack
extends MeshInstance3D
## A crack spreading over the ground from an impact (ground_crack.gdshader, gennai's MIT decal), and the same pattern
## as cracked ground over a terrain (ground_crack_overlay.gdshader). README.md in this folder lists the parameters.
##
##   KGroundCrack.spawn(parent, at, radius)               a hit: spreads in grow_s, holds, fades out, frees itself
##   KGroundCrack.spawn(parent, at, 6.0, {"glow": Color.BLACK, "height": ground_fn})   plain stone, draped on the ground
##   KGroundCrack.overlay(terrain_mat, {"cell_m": 1.2, "height_max": 412.0})           cracked lakebed as a next_pass
##
## opts: grow_s (0.35), hold_s (2.5), fade_s (1.5), seed (from the position), scale, width, wobble, taper, glow (Color),
## glow_energy, crack (Color), shadow, height (Callable(x, z) -> y: drapes the plane over uneven ground), persist (true:
## stays at full spread, no fade, not freed: a scar).

const SHADER := preload("res://krator/fx/ground_crack.gdshader")
const OVERLAY := preload("res://krator/fx/ground_crack_overlay.gdshader")
const DRAPE_N := 24

var grow_s := 0.35
var hold_s := 2.5
var fade_s := 1.5
var persist := false
var _t := 0.0
var _mat: ShaderMaterial = null


static func spawn(parent: Node, at: Vector3, radius: float, opts: Dictionary = {}) -> KGroundCrack:
	var c := KGroundCrack.new()
	c.grow_s = float(opts.get("grow_s", 0.35))
	c.hold_s = float(opts.get("hold_s", 2.5))
	c.fade_s = float(opts.get("fade_s", 1.5))
	c.persist = bool(opts.get("persist", false))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var sd: float = opts.get("seed", fposmod(at.x * 0.731 + at.z * 0.419, 97.0))
	m.set_shader_parameter("seed", sd)
	for k: String in ["scale", "width", "wobble", "taper", "glow_energy", "shadow"]:
		if opts.has(k):
			m.set_shader_parameter(k, float(opts[k]))
	if opts.has("glow"):
		m.set_shader_parameter("glow_color", opts["glow"])
	if opts.has("crack"):
		m.set_shader_parameter("crack_color", opts["crack"])
	m.set_shader_parameter("spread", 1.0 if c.persist else 0.0)
	c._mat = m
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var h: Callable = opts.get("height", Callable())
	if h.is_valid():
		c.mesh = _drape(at, radius, h)
		c.position = Vector3(at.x, 0.0, at.z)
	else:
		var pm := PlaneMesh.new()
		pm.size = Vector2(radius * 2.0, radius * 2.0)
		c.mesh = pm
		c.position = at + Vector3(0.0, 0.01, 0.0)
	c.material_override = m
	parent.add_child(c)
	return c


## a plane over the ground: DRAPE_N x DRAPE_N quads, each vertex at the ground's height (+2 cm)
static func _drape(at: Vector3, radius: float, h: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := DRAPE_N
	for j in n + 1:
		for i in n + 1:
			var u := float(i) / n
			var v := float(j) / n
			var x := (u - 0.5) * radius * 2.0
			var z := (v - 0.5) * radius * 2.0
			st.set_uv(Vector2(u, v))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, float(h.call(at.x + x, at.z + z)) + 0.02, z))
	for j in n:
		for i in n:
			var a := j * (n + 1) + i
			st.add_index(a)
			st.add_index(a + 1)
			st.add_index(a + n + 1)
			st.add_index(a + 1)
			st.add_index(a + n + 2)
			st.add_index(a + n + 1)
	st.generate_normals()
	return st.commit()


func _process(dt: float) -> void:
	if persist:
		return
	_t += dt
	var spread := clampf(_t / maxf(grow_s, 0.001), 0.0, 1.0)
	# (eases out: fast at the hit, slowing at the edge)
	_mat.set_shader_parameter("spread", 1.0 - pow(1.0 - spread, 3.0))
	var ft := _t - grow_s - hold_s
	_mat.set_shader_parameter("fade", 1.0 - clampf(ft / maxf(fade_s, 0.001), 0.0, 1.0))
	if ft > fade_s:
		queue_free()


## the crack pattern as a next_pass on a terrain material: a ShaderMaterial on OVERLAY with opts as its uniforms
## (cell_m, width, wobble, fine, seed, height_min, height_max, height_fade, flat_min, patch_m, patch_amount, strength,
## crack_color, crust_color, crust_amount, shadow, lift). With mat given, it is chained at the end of mat's next_pass.
static func overlay(mat: Material = null, opts: Dictionary = {}) -> ShaderMaterial:
	var o := ShaderMaterial.new()
	o.shader = OVERLAY
	for k: String in opts:
		o.set_shader_parameter(k, opts[k])
	if mat != null:
		var m := mat
		while m.next_pass != null:
			m = m.next_pass
		m.next_pass = o
	return o
