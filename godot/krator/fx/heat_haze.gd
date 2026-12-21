class_name KHeatHaze
extends GPUParticles3D
## The hot air over a fire, bending what is behind it (heat_haze.gdshader, from QZVFX Fire Volumetric, CC0). A few
## soft camera-facing quads rise from the top of the flames and fade; each reads the screen behind it through a
## drifting noise. Krator had no local haze: shimmer_fx.gd is the desert's whole-screen boil and mirage.
##
##   var h := KHeatHaze.make(parent, at, 0.9, 1.3)        at = the fire's foot; the fire's width and height in metres
##   KHeatHaze.over(fire)                                 the same, sized from a KRayFire and parented to it
##   h.strength = 0.02                                    how far it bends (0.012 by default; 0 = none)
##
## Cost: `amount` (4) quads that read the screen copy; the copy itself is taken once a frame by whatever needs it
## first (README.md, "Shots and cost"). It draws at render priority -1, so the flames draw over it.

const SHADER := preload("res://krator/fx/heat_haze.gdshader")

var mat: ShaderMaterial = null
var strength := 0.012:
	set(v):
		strength = v
		if mat != null:
			mat.set_shader_parameter("strength", v)


## a haze over a fire of `width` x `height` metres whose foot is at `at` (in the parent's space)
static func make(parent: Node, at: Vector3, width: float = 0.9, height: float = 1.3) -> KHeatHaze:
	var h := KHeatHaze.new()
	h.name = "HeatHaze"
	h._build(width, height)
	parent.add_child(h)
	h.position = at + Vector3(0.0, height * 1.1, 0.0)
	return h


## a haze sized from a KRayFire's box and parented to it, so it moves and dies with it
static func over(fire: Node3D) -> KHeatHaze:
	var w := 0.9
	var hgt := 1.3
	if fire.has_meta("fx_size"):
		var s: Vector2 = fire.get_meta("fx_size")
		w = s.x
		hgt = s.y
	return make(fire, Vector3.ZERO, w, hgt)


func _build(width: float, height: float) -> void:
	var span := maxf(width * 2.0, 0.6)
	amount = 4 if span < 3.0 else 6
	lifetime = 1.4
	preprocess = 1.4
	local_coords = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_aabb = AABB(Vector3(-span, -span, -span), Vector3(span, span * 2.5, span) * 2.0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(width * 0.12, height * 0.08, width * 0.12)
	pm.direction = Vector3.UP
	pm.spread = 10.0
	# the QZVFX campfire rises 0.4-0.8 m/s for a 1.8 m quad; scaled with the fire
	pm.initial_velocity_min = 0.45 * span / 1.8
	pm.initial_velocity_max = 0.9 * span / 1.8
	pm.gravity = Vector3.ZERO
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 1))
	g.set_color(1, Color(1, 0, 0, 1))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	process_material = pm
	mat = ShaderMaterial.new()
	mat.shader = SHADER
	mat.render_priority = -1
	mat.set_shader_parameter("fire_noise", KWeatherCover.noise_tex())
	mat.set_shader_parameter("strength", strength)
	var q := QuadMesh.new()
	q.size = Vector2(span, span)
	q.material = mat
	draw_pass_1 = q
