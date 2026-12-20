class_name KRainSplash
extends RefCounted
## The crown a raindrop throws up where it lands, with three droplets flying off it (rain_splash.gdshader, from QZVFX
## Weather, CC0). One particle per landed drop, standing still at the drop's foot; the shader draws the crown rising and
## spreading over the particle's 0.3 s life. It replaces the round disc billboards weather_volumes.gd's splash
## sub-emitter throws now (the rain already lands on its collision heightfield, one splash a drop):
##
##   KRainSplash.apply(weather_volumes.splash)        swaps that emitter's look and motion; the rest stays as it is
##   KRainSplash.set_shown(splash, 0.5)               thins the splashes with the rain's amount (1 = every drop)
##
## Not wired in: weather_volumes.gd is the owner's to switch (README.md, "Rain splashes"). Shelters are
## weather_shelter.gdshaderinc's boxes, as for KWeatherCover.

const SHADER := preload("res://krator/fx/rain_splash.gdshader")


## the crown's material; opts: opacity (0.4), glow (0.15), core and lit colours
static func material(opts := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("noise_tex", KWeatherCover.noise_tex())
	m.set_shader_parameter("opacity", float(opts.get("opacity", 0.4)))
	m.set_shader_parameter("glow", float(opts.get("glow", 0.15)))
	m.set_shader_parameter("col_core", opts.get("core", Color(0.9, 0.95, 1.0)))
	m.set_shader_parameter("col_lit", opts.get("lit", Color(0.66, 0.74, 0.86)))
	return m


## still particles 8-17 cm across whose life runs 0..1 in COLOR.r
static func process_material() -> ParticleProcessMaterial:
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.DOWN
	pm.spread = 0.0
	pm.initial_velocity_min = 0.0
	pm.initial_velocity_max = 0.0
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.078
	pm.scale_max = 0.169
	pm.lifetime_randomness = 0.2
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 1))
	g.set_color(1, Color(1, 0, 0, 1))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	return pm


## turn a splash emitter (a sub-emitter at the rain's collisions, or a box at the ground) into crowns
static func apply(splash: GPUParticles3D, opts := {}) -> ShaderMaterial:
	var m := material(opts)
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	q.material = m
	splash.draw_pass_1 = q
	splash.process_material = process_material()
	splash.lifetime = 0.3
	splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


static func set_shown(splash: GPUParticles3D, v: float) -> void:
	var q := splash.draw_pass_1 as QuadMesh
	if q != null and q.material is ShaderMaterial:
		(q.material as ShaderMaterial).set_shader_parameter("shown", clampf(v, 0.0, 1.0))
