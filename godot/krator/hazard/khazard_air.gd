class_name KHazardAir
extends Node3D
## What a place's air looks like where the camera stands (core/hazard's ambient fields, KHazardSet.provide): the fog of
## a dust or ash storm or a known visibility, its colour by what fills the air (KHazard.sight's `by`), and the dust or
## ash itself blowing past the camera on the wind. Koschmieder: a contrast threshold of .02 is reached at the sight range
## V, so the exponential fog's density is ln(1/.02) / V.
##
##   var air := KHazardAir.new(); add_child(air)
##   air.step(hazard_set, camera, environment, wind)     every frame

const FOG_COLOUR := {"dust": Color(0.72, 0.6, 0.45), "ash": Color(0.42, 0.4, 0.4), "visibility": Color(0.7, 0.72, 0.75)}

var _env_fog_was := false
var _blow: CPUParticles3D = null
var by: Variant = null
var range_m := INF


## the exponential fog density that hides a target at V metres (KHazard.seen's threshold)
static func fog_density(v_m: float) -> float:
	if not (v_m < INF) or v_m <= 0.0:
		return 0.0
	return log(1.0 / KHazard.SIGHT_THRESHOLD) / v_m


func step(hz: KHazardSet, cam: Camera3D, env: Environment, wind: Vector2 = Vector2(4.0, 1.0)) -> void:
	if hz == null or cam == null or env == null:
		return
	var s := hz.sight(cam.global_position)
	range_m = float(s["range"])
	by = s["by"]
	var d := fog_density(range_m)
	if d > 0.0:
		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		env.fog_density = d
		env.fog_light_color = FOG_COLOUR.get(by, FOG_COLOUR["visibility"])
		env.fog_light_energy = 1.0
		env.fog_sun_scatter = 0.15
		env.fog_sky_affect = 0.85
	else:
		env.fog_enabled = false
	# the load itself, blowing past the camera: more of it the thicker the air
	var vals := hz.fields_at(cam.global_position)
	var load := float(vals.get("dust", 0.0)) + float(vals.get("ash", 0.0))
	if load > 2.0:
		if _blow == null:
			var c: Color = FOG_COLOUR.get(by, FOG_COLOUR["dust"])
			_blow = KCombatFx.puff({"kind": 1, "c": [c.lightened(0.1), Color(c, 0.45), c.lightened(0.2)], "amount": 90, "life": 2.2, "speed": 0.5,
				"up": 0.0, "size": Vector2(2.2, 1.4), "box": Vector3(14.0, 3.0, 14.0), "at": Vector3.ZERO, "spread": 10.0, "grow": 1.4})
			_blow.local_coords = false
			add_child(_blow)
		_blow.global_position = cam.global_position + (-cam.global_basis.z) * 6.0
		_blow.gravity = Vector3(wind.x, 0.0, wind.y) * 2.0
		KCombatFx.set_strength(_blow, clampf(load / 40.0, 0.2, 1.0))
		_blow.emitting = true
	elif _blow != null:
		_blow.emitting = false
