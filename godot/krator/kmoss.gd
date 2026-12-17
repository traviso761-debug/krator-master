# TEXTURED MOSS AND LICHEN for the weathering stack (shaders/lib/weather.gdshaderinc kw_moss): two texture arrays made
# once from the material library, and the globals the include reads. Off until a look turns it on (k_moss is 0).
#   KratorMoss.apply(moss, lichen)      0..1.5 each; 0 and 0 is off (the arrays are only made when one is on)
# Layers: 0 moss (ground.moss003, ambientCG Moss003, CC0), 1 lichen (ground.lichen.crust, the owner's own image). The
# lichen photo has bare grey rock between its colonies: its alpha keeps the colonies only (bright or coloured), so the
# surface's own stone shows between them. The idea of placing a layer by the normal-MAPPED up direction (moss settles on
# the tops of the stone's own bumps) is from Kalamster's "Triplanar normal mix shader + detail options" (godotshaders.com,
# CC0); the code here is Krator's.
class_name KratorMoss
extends RefCounted

const SIZE := 512
const SETS := ["ground.moss003", "ground.lichen.crust"]

static var _alb: Texture2DArray = null
static var _nrm: Texture2DArray = null
static var _bound := false
static var _last := Vector4(-1.0, -1.0, -1.0, -1.0)


static func _lib(set_id: String, map: String) -> Image:
	var dir := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/" + set_id)
	var img := Image.load_from_file(dir.path_join(map + ".jpg"))
	if img == null or img.is_empty():
		push_error("KratorMoss: %s/%s.jpg did not load (git lfs pull --include=\"core/materials/library/%s/*\")" % [set_id, map, set_id])
		img = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.5, 0.5, 1.0, 0.0) if map == "normal" else Color(0.5, 0.5, 0.5, 0.0))
	img.convert(Image.FORMAT_RGBA8)
	if img.get_width() != SIZE or img.get_height() != SIZE:
		img.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	return img


# the lichen's colonies: pale grey-green crust and orange are brighter or more coloured than the dark rock between them
static func _lichen_alpha(img: Image) -> void:
	for y in SIZE:
		for x in SIZE:
			var c := img.get_pixel(x, y)
			var lum := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
			var sat := maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))
			c.a = clampf((lum - 0.40) * 7.0 + (sat - 0.2) * 1.5, 0.0, 1.0)
			img.set_pixel(x, y, c)


static func _make() -> void:
	if _alb != null:
		return
	var albs: Array[Image] = []
	var nrms: Array[Image] = []
	for i in SETS.size():
		var a := _lib(SETS[i], "albedo")
		if i == 1:
			_lichen_alpha(a)   # (the moss covers wholly: a jpg's alpha is 1)
		a.generate_mipmaps()
		albs.append(a)
		var n := _lib(SETS[i], "normal")
		n.generate_mipmaps(true)
		nrms.append(n)
	_alb = Texture2DArray.new()
	_alb.create_from_images(albs)
	_nrm = Texture2DArray.new()
	_nrm.create_from_images(nrms)


# the globals: moss and lichen strength (k_moss.xy). The arrays are made and bound once, on the first call that turns
# either on; a sampler global set again rebuilds every material that reads it (krator/kweather.gd bind_noise)
static func apply(moss: float, lichen: float) -> void:
	var v := Vector4(clampf(moss, 0.0, 1.5), clampf(lichen, 0.0, 1.5), 0.0, 0.0)
	if (v.x > 0.0 or v.y > 0.0) and not _bound:
		_make()
		RenderingServer.global_shader_parameter_set("k_moss_alb", _alb)
		RenderingServer.global_shader_parameter_set("k_moss_nrm", _nrm)
		_bound = true
	if not v.is_equal_approx(_last):
		_last = v
		RenderingServer.global_shader_parameter_set("k_moss", v)
