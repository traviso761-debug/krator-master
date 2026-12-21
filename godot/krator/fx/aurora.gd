class_name KAurora
extends RefCounted
## The aurora option over Krator's shared sky (aurora.gdshaderinc): splices the aurora into the sky material's own
## shader (shaders/sky.gdshader or sky_half.gdshader, whichever krator/sky.gd chose) at run time, so the sky model,
## its clouds, dust and night layers are untouched and need no second copy to keep in step.
##
##   KAurora.apply(sky_node.mat)                       on, with the defaults (night only)
##   KAurora.apply(sky_node.mat, {"aurora_strength": 1.6, "aurora_bearing": PI, "aurora_low": Color(0.3, 1, 0.6)})
##   KAurora.remove(sky_node.mat)                      back to the plain sky
##
## krator/sky.gd swaps its shader when half_res_clouds changes: apply again after that. The parameters are in
## README.md; they are ordinary uniforms on the material, so set_shader_parameter works after apply too.

const INCLUDE := "#include \"res://krator/fx/aurora.gdshaderinc\"\n"
const ANCHOR_COLOR := "COLOR = pow(max(c, vec3(0.0)), vec3(2.2));"

static var _spliced := {}     # source shader -> its aurora twin
static var _plain := {}       # aurora twin -> its source


## the aurora twin of a sky shader, or null when the shader is not one of ours (its anchors missing)
static func twin(src: Shader) -> Shader:
	if _spliced.has(src):
		return _spliced[src]
	var code := src.code
	var at_sky := code.find("void sky()")
	var at_col := code.rfind(ANCHOR_COLOR)
	if at_sky < 0 or at_col < at_sky or code.find("atmos_sky.gdshaderinc") < 0:
		push_warning("KAurora: %s has no sky() or no final COLOR line; aurora not applied" % src.resource_path)
		return null
	code = code.substr(0, at_col) + "if (!AT_CUBEMAP_PASS) { c = kfx_aurora(c, EYEDIR); }\n\t\t" + code.substr(at_col)
	code = code.substr(0, at_sky) + INCLUDE + "\n" + code.substr(at_sky)
	var s := Shader.new()
	s.code = code
	_spliced[src] = s
	_plain[s] = src
	return s


static func apply(mat: ShaderMaterial, opts: Dictionary = {}) -> bool:
	if mat == null or mat.shader == null:
		return false
	if not _plain.has(mat.shader):
		var t := twin(mat.shader)
		if t == null:
			return false
		mat.shader = t
	for k: String in opts:
		mat.set_shader_parameter(k, opts[k])
	return true


static func remove(mat: ShaderMaterial) -> void:
	if mat != null and _plain.has(mat.shader):
		mat.shader = _plain[mat.shader]
