extends Node
## THE EYE, LENT AND GIVEN BACK (2026-12-26). Within its rooms the citadel has its own air, its own width of the eye, its own light from nowhere; out of doors, and for
## everybody else, the open world's environment is the open world's. Both write into the same one, and the world reads back what it wrote the frame before (xa_look.gd
## multiplies the fog by what it finds). So before anybody else the world's own values are put back (`_process`: this node comes first of all), the world has its say, and
## only then does the citadel lay its own over them, by as much as one is within (`lay`).

const FIRST := -4096
## what goes over by degrees, and what turns at half way
const BY_DEGREES := ["tonemap_exposure", "tonemap_white", "ssao_radius", "ssao_intensity", "ssao_power", "ssao_light_affect", "glow_intensity", "glow_strength", "glow_bloom", "glow_hdr_threshold",
	"glow_hdr_scale", "volumetric_fog_density", "volumetric_fog_albedo", "volumetric_fog_length", "volumetric_fog_detail_spread", "volumetric_fog_anisotropy", "volumetric_fog_gi_inject",
	"volumetric_fog_ambient_inject", "volumetric_fog_emission_energy", "adjustment_contrast", "adjustment_saturation", "adjustment_brightness", "ambient_light_color", "ambient_light_energy",
	"ambient_light_sky_contribution", "fog_density", "fog_height_density", "fog_sun_scatter", "fog_aerial_perspective"]
const AT_ONCE := ["ssao_enabled", "ssr_enabled", "ssr_max_steps", "ssr_fade_in", "ssr_fade_out", "ssr_depth_tolerance", "glow_enabled", "glow_blend_mode", "volumetric_fog_enabled",
	"volumetric_fog_temporal_reprojection_enabled", "volumetric_fog_temporal_reprojection_amount", "adjustment_enabled", "adjustment_color_correction", "ambient_light_source", "reflected_light_source"]

var of: Environment = null       # the world's, which the sky holds
var mine: Environment = null
var share := 0.0                 # how much of ours lies over it now
var _was := {}


func _init() -> void:
	name = "Lent"
	process_priority = FIRST


func _process(_dt: float) -> void:
	give_back()


func give_back() -> void:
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
