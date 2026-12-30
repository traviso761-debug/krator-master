extends Node
## STRONGBOW LENT ENVIRONMENT (adapted from Citadel cd_lent.gd, 2026-12-30).
## Inside Strongbow's rooms the interior lends its own indoor exposure, volumetric fog, and ambient light
## to the open world's shared Environment, then restores the world's exact values BEFORE xa_look.gd runs
## each frame (`process_priority = -4096`) and on exit so outside air is 100% untouched.

const FIRST := -4096
const BY_DEGREES := [
	"tonemap_exposure", "tonemap_white", "ssao_radius", "ssao_intensity", "ssao_power", "ssao_light_affect",
	"glow_intensity", "glow_strength", "glow_bloom", "glow_hdr_threshold", "glow_hdr_scale",
	"volumetric_fog_density", "volumetric_fog_albedo", "volumetric_fog_length", "volumetric_fog_detail_spread",
	"volumetric_fog_anisotropy", "volumetric_fog_gi_inject", "volumetric_fog_ambient_inject", "volumetric_fog_emission_energy",
	"adjustment_contrast", "adjustment_saturation", "adjustment_brightness", "ambient_light_color", "ambient_light_energy",
	"ambient_light_sky_contribution", "fog_density", "fog_height_density", "fog_sun_scatter", "fog_aerial_perspective",
]
const AT_ONCE := [
	"ssao_enabled", "ssr_enabled", "glow_enabled", "volumetric_fog_enabled",
	"adjustment_enabled", "ambient_light_source", "reflected_light_source",
]

var of: Environment = null
var mine: Environment = null
var share := 0.0
var _was := {}


func _init() -> void:
	name = "SbiLent"
	process_priority = FIRST


func _process(_dt: float) -> void:
	give_back()


func give_back() -> void:
	if of == null:
		_was.clear()
		share = 0.0
		return
	for q: String in _was:
		of.set(q, _was[q])
	_was.clear()
	share = 0.0


func lay(k: float) -> void:
	give_back()
	if k < 0.002 or of == null or mine == null:
		return
	share = k
	for q: String in BY_DEGREES:
		var a: Variant = of.get(q)
		_was[q] = a
		of.set(q, lerp(a, mine.get(q), k))
	if k < 0.5:
		return
	for q: String in AT_ONCE:
		_was[q] = of.get(q)
		of.set(q, mine.get(q))


func _exit_tree() -> void:
	give_back()
