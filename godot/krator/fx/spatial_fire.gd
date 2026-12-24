class_name KRayFire
extends Node3D
## A raymarched volume fire (spatial_fire.gdshader, Dari0us's CC0 shader) with its light: camp fires, braziers, a
## burning cart. One camera-facing quad per fire; the 3D noise is one texture shared by every fire.
##
##   var f := KRayFire.make(parent, at, 1.2, 1.8)        width and height in metres
##   f.preset("brazier")                                 camp | brazier | torch | bonfire | wildfire | blue (Qadal throat)
##   f.intensity = 0.4                                   dies down (0 = out, and its light off)
##
## Cost: one quad, raymarch_steps (6) to 2.5x that at grazing angles, 4 noise reads a step. Over a fire covering a
## quarter of a 1080p screen it is about a millisecond on the RTX 5060 (README.md, "Cost"); keep big wildfire fronts on
## KFireFX's puff cards and use this up close.

const SHADER := preload("res://krator/fx/spatial_fire.gdshader")

const PRESETS := {
	"camp": {"w": 0.9, "h": 1.3, "light": 3.0, "range": 9.0},
	"brazier": {"w": 0.6, "h": 0.9, "light": 2.2, "range": 7.0},
	"torch": {"w": 0.22, "h": 0.5, "light": 1.2, "range": 5.0, "steps": 4},
	"bonfire": {"w": 2.4, "h": 3.6, "light": 6.0, "range": 18.0},
	"wildfire": {"w": 4.5, "h": 8.0, "light": 0.0, "range": 0.0},
	"blue": {"w": 0.5, "h": 1.2, "light": 1.5, "range": 6.0, "core": Color(0.75, 0.95, 1.0), "mid": Color(0.25, 0.5, 1.0), "outer": Color(0.05, 0.08, 0.6), "light_c": Color(0.45, 0.6, 1.0)},
}

static var _noise: NoiseTexture3D = null

var mat: ShaderMaterial = null
var quad: MeshInstance3D = null
var light: OmniLight3D = null
var intensity := 1.0:
	set(v):
		intensity = clampf(v, 0.0, 1.0)
		if mat != null:
			mat.set_shader_parameter("intensity", intensity)
var light_energy := 3.0
var _ph := 0.0


## the shared noise: the page gives its settings only as a picture; these were tuned here to the page's look
static func noise() -> NoiseTexture3D:
	if _noise == null:
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.frequency = 0.045
		fn.fractal_type = FastNoiseLite.FRACTAL_FBM
		fn.fractal_octaves = 3
		fn.seed = 7
		_noise = NoiseTexture3D.new()
		_noise.width = 64
		_noise.height = 64
		_noise.depth = 64
		_noise.seamless = true
		_noise.normalize = true
		_noise.noise = fn
	return _noise


static func make(parent: Node, at: Vector3, width: float = 1.0, height: float = 1.5) -> KRayFire:
	var f := KRayFire.new()
	f.position = at
	parent.add_child(f)
	f._build()
	f.size(width, height)
	return f


func _build() -> void:
	mat = ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("sample_noise", noise())
	quad = MeshInstance3D.new()
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quad.material_override = mat
	add_child(quad)
	light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.62, 0.3)
	light.shadow_enabled = false
	add_child(light)


## width and height of the fire in metres; the quad is sized to hold the box from every side
func size(width: float, height: float) -> KRayFire:
	mat.set_shader_parameter("fire_width", width)
	mat.set_shader_parameter("fire_height", height)
	# the page's defaults were tuned for a 2.25 x 2.45 fire: scale the noise with it so a torch keeps its tongues
	var k := maxf(width, height) / 2.45
	mat.set_shader_parameter("noise_scale", 0.45 / k)
	mat.set_shader_parameter("wobble_noise_frequency", clampf(0.125 / k, 0.1, 10.0))
	mat.set_shader_parameter("wobble_strength", 2.0 * k)
	mat.set_shader_parameter("billboard_z_offset", 0.675 * k)
	mat.set_shader_parameter("proximity_fade_distance", 0.375 * k)
	mat.set_shader_parameter("sharpness_cutoff", 4.5 * k)
	var s := maxf(width, height) * 1.75
	var qm := QuadMesh.new()
	qm.size = Vector2(s, s)
	qm.center_offset = Vector3(0.0, height * 0.5, 0.0)
	quad.mesh = qm
	# (an AABB round the whole box: the billboard moves the quad off its own bounds)
	quad.custom_aabb = AABB(Vector3(-s, -0.5, -s), Vector3(s * 2.0, height + s, s * 2.0))
	light.position = Vector3(0.0, height * 0.45, 0.0)
	set_meta("fx_size", Vector2(width, height))   # KHeatHaze.over() reads it
	return self


func preset(name: String) -> KRayFire:
	var p: Dictionary = PRESETS.get(name, PRESETS["camp"])
	size(float(p["w"]), float(p["h"]))
	light_energy = float(p["light"])
	light.omni_range = float(p["range"])
	light.visible = light_energy > 0.0
	light.light_energy = light_energy
	if p.has("steps"):
		mat.set_shader_parameter("raymarch_steps", int(p["steps"]))
	if p.has("core"):
		mat.set_shader_parameter("color_core", Vector3(p["core"].r, p["core"].g, p["core"].b))
		mat.set_shader_parameter("color_mid", Vector3(p["mid"].r, p["mid"].g, p["mid"].b))
		mat.set_shader_parameter("color_outer", Vector3(p["outer"].r, p["outer"].g, p["outer"].b))
	if p.has("light_c"):
		light.light_color = p["light_c"]
	return self


func _process(dt: float) -> void:
	if light == null or light_energy <= 0.0:
		return
	_ph += dt
	# a fire's light flickers: two slow sines and a fast one
	var fl := 0.82 + 0.1 * sin(_ph * 7.3) + 0.06 * sin(_ph * 13.1 + 1.7) + 0.05 * sin(_ph * 23.0)
	light.light_energy = light_energy * fl * intensity
	light.visible = intensity > 0.01
