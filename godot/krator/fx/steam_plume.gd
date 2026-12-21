class_name KSteamPlume
extends MeshInstance3D
## Steam rising: off a bathhouse's stones, a hot spring, a cauldron, a quench trough, a vent (steam_plume.gdshader,
## DIVELUX's sauna steam, MIT, ported from a canvas shader to a camera-facing quad lit by the scene).
##
##   var p := KSteamPlume.make(parent, at, 0.8, 2.5)    a plume whose source is at `at`, 0.8 m wide there, 2.5 m tall
##   p.set_look({"density": 0.8, "wind": 0.3, "puff_rate": 0.0})   any of the shader's uniforms
##   p.shown = 0.4                                      thinner (0 = none: hidden, it costs nothing)
##
## Cost: one alpha quad (its pixels on screen), five-octave value noise three times a pixel (README).

const SHADER := preload("res://krator/fx/steam_plume.gdshader")

var mat: ShaderMaterial = null
var shown := 1.0:
	set(v):
		shown = clampf(v, 0.0, 1.0)
		visible = shown > 0.001
		if mat != null:
			mat.set_shader_parameter("steam_color", Color(_tint.r, _tint.g, _tint.b, _tint.a * shown))
var _tint := Color(0.96, 0.95, 0.93, 1.0)


static func make(parent: Node, at: Vector3, width: float = 0.8, height: float = 2.5, opts: Dictionary = {}) -> KSteamPlume:
	var p := KSteamPlume.new()
	p.name = "SteamPlume"
	# the quad is wider than the source: the plume spreads as it rises (spread 0.4 a plume height)
	var qw := maxf(width * 3.0, height * 1.1)
	var qh := height / 0.85
	var q := QuadMesh.new()
	q.size = Vector2(qw, qh)
	p.mesh = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.mat = ShaderMaterial.new()
	p.mat.shader = SHADER
	p.material_override = p.mat
	p.mat.set_shader_parameter("aspect_ratio", qw / qh)
	p.mat.set_shader_parameter("source_width", clampf(width / qh * 0.5, 0.01, 1.0))
	p.mat.set_shader_parameter("seed", float(opts.get("seed", fposmod(at.x * 12.9898 + at.z * 78.233, 50.0))))
	p.set_look(opts)
	parent.add_child(p)
	# the source sits 12% up the quad (source_position.y 0.88)
	p.position = at + Vector3(0.0, qh * 0.5 - qh * 0.12, 0.0)
	return p


func set_look(opts: Dictionary) -> void:
	for k: String in opts:
		if k == "seed":
			continue
		if k == "steam_color":
			_tint = opts[k]
			shown = shown
			continue
		mat.set_shader_parameter(k, opts[k])
