extends RefCounted
## THE WEST EXPANSION'S REGIONS (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md): which of the five a point is in, from the
## mask the bake wrote into the drawn index (tools/bake_west_expansion.py region_mask: a byte a 256 m cell over the
## expansion's own tiles, sphere frame). [G data]: read once, then only read (the flowers ask it from a worker).
##   XaWest.load_mask(idx) -> bool      XaWest.code_at(sx, sz) -> int      XaWest.name_at(sx, sz) -> String
##   XaWest.palette_at(sx, sz, u, v) -> String   the wildflowers' palette there ("" none): u a fine hash, v a drift-sized one
## THE FLOWERS (the owner, 2026-12-21): the Rift alien, the Labyrinth terrestrial, Firebliss red, orange and yellow, the rift
## rim a mix of terrestrial and alien; the Copper Glacier none (ice, till and copper ground).

const NONE := 0
const RIM := 1
const RIFT := 2
const LABYRINTH := 3
const COPPER := 4
const FIREBLISS := 5

static var _ok := false
static var _tried := false
static var _x0 := 0.0
static var _z0 := 0.0
static var _cell := 256.0
static var _nx := 0
static var _nz := 0
static var _codes := PackedByteArray()
static var _names: Array = []
# the surface (the bake's surface_mask: rock, ice, copper, a byte each a 128 m cell) and the vent's lava (cover, cooled; 8 m)
static var surf: Image = null
static var lava: Image = null
static var _surf_o := Vector3.ZERO      # x0, z0, cell, sphere frame
static var _lava_o := Vector3.ZERO
static var lava_rec := {}
# the open vent's cone (es_ground.gdshader west_vent): bare cinder to VENT_CINDER, no ice inside VENT_MELT (metres, drawn)
const VENT_CINDER := 470.0
const VENT_MELT := 1000.0


static func load_mask(idx: Dictionary) -> bool:
	if _tried:
		return _ok
	_tried = true
	var M: Dictionary = (idx.get("west_expansion", {}) as Dictionary).get("region_mask", {})
	if M.is_empty():
		return false
	_x0 = float(M["x0"])
	_z0 = float(M["z0"])
	_cell = float(M["cell"])
	_nx = int(M["nx"])
	_nz = int(M["nz"])
	_names = M["codes"]
	_codes = Marshalls.base64_to_raw(str(M["z"])).decompress(_nx * _nz, FileAccess.COMPRESSION_DEFLATE)
	_ok = _codes.size() == _nx * _nz
	var we: Dictionary = idx.get("west_expansion", {})
	var S: Dictionary = we.get("surface_mask", {})
	if _ok and not S.is_empty():
		var sb := Marshalls.base64_to_raw(str(S["z"])).decompress(int(S["nx"]) * int(S["nz"]) * 3, FileAccess.COMPRESSION_DEFLATE)
		surf = Image.create_from_data(int(S["nx"]), int(S["nz"]), false, Image.FORMAT_RGB8, sb)
		_surf_o = Vector3(float(S["x0"]), float(S["z0"]), float(S["cell"]))
	var V: Dictionary = we.get("lava", {})
	if _ok and not V.is_empty():
		var vb := Marshalls.base64_to_raw(str(V["z"])).decompress(int(V["nx"]) * int(V["nz"]) * 2, FileAccess.COMPRESSION_DEFLATE)
		lava = Image.create_from_data(int(V["nx"]), int(V["nz"]), false, Image.FORMAT_RG8, vb)
		_lava_o = Vector3(float(V["x0"]), float(V["z0"]), float(V["cell"]))
		lava_rec = V
	return _ok


## an image's value at a sphere point, bilinear between cell centres (black outside)
static func _tap(im: Image, o: Vector3, sx: float, sz: float) -> Color:
	if im == null:
		return Color(0, 0, 0)
	var fx := (sx - o.x) / o.z - 0.5
	var fz := (sz - o.y) / o.z - 0.5
	var w := im.get_width()
	var h := im.get_height()
	if fx < -0.5 or fz < -0.5 or fx > float(w) - 0.5 or fz > float(h) - 0.5:
		return Color(0, 0, 0)
	var i := clampi(int(floor(fx)), 0, w - 2)
	var j := clampi(int(floor(fz)), 0, h - 2)
	var tx := clampf(fx - float(i), 0.0, 1.0)
	var tz := clampf(fz - float(j), 0.0, 1.0)
	return im.get_pixel(i, j).lerp(im.get_pixel(i + 1, j), tx).lerp(im.get_pixel(i, j + 1).lerp(im.get_pixel(i + 1, j + 1), tx), tz)


## r the bare-rock country, g the ice, b the copper country (0..1)
static func surface_at(sx: float, sz: float) -> Color:
	var c := _tap(surf, _surf_o, sx, sz)
	if c.g > 0.0:
		c.g *= smoothstep(VENT_MELT * 0.7, VENT_MELT * 0.92, vent_d(sx, sz))   # (the hot cone melts it out)
	return c


## metres to the open vent (1e9 without its record)
static func vent_d(sx: float, sz: float) -> float:
	if lava_rec.is_empty():
		return 1.0e9
	var v: Array = lava_rec["vent"]
	return Vector2(sx - float(v[0]), sz - float(v[1])).length()


## r the melt's cover, g how far it has crusted
static func lava_at(sx: float, sz: float) -> Color:
	return _tap(lava, _lava_o, sx, sz)


## ground nothing grows on: the ice (from its ragged margin in), the lava with its hot verge, the open vent's cinders
static func barren(sx: float, sz: float) -> bool:
	return surface_at(sx, sz).g > 0.30 or lava_at(sx, sz).r > 0.03 or vent_d(sx, sz) < VENT_CINDER


## the lava's box, sphere frame (empty without it)
static func lava_box() -> Rect2:
	return Rect2(_lava_o.x, _lava_o.y, float(lava.get_width()) * _lava_o.z, float(lava.get_height()) * _lava_o.z) if lava != null else Rect2()


## the ground's material given the masks (es_ground.gdshader west_*); off the region's scene offset
static func bind(m: ShaderMaterial, off: Vector2) -> bool:
	if m == null or surf == null:
		return false
	m.set_shader_parameter("west_mask", ImageTexture.create_from_image(surf))
	m.set_shader_parameter("west_box", _box_of(surf, _surf_o, off))
	if lava != null:
		m.set_shader_parameter("west_lava", ImageTexture.create_from_image(lava))
		m.set_shader_parameter("west_lava_box", _box_of(lava, _lava_o, off))
		var v: Array = lava_rec["vent"]
		m.set_shader_parameter("west_vent", Vector4(float(v[0]) - off.x, float(v[1]) - off.y, VENT_CINDER, VENT_MELT))
	else:
		m.set_shader_parameter("west_lava_box", Vector4(1.0e9, 1.0e9, 1.0e9 + 1.0, 1.0e9 + 1.0))
	m.set_shader_parameter("west_on", 1.0)
	return true


static func _box_of(im: Image, o: Vector3, off: Vector2) -> Vector4:
	return Vector4(o.x - off.x, o.y - off.y, o.x + float(im.get_width()) * o.z - off.x, o.y + float(im.get_height()) * o.z - off.y)


static func reset() -> void:
	_tried = false
	_ok = false
	surf = null
	lava = null
	lava_rec = {}


## the mask's box, sphere frame: Rect2 (empty without the mask)
static func box() -> Rect2:
	return Rect2(_x0, _z0, float(_nx) * _cell, float(_nz) * _cell) if _ok else Rect2()


static func code_at(sx: float, sz: float) -> int:
	if not _ok:
		return NONE
	var i := int(floor((sx - _x0) / _cell))
	var j := int(floor((sz - _z0) / _cell))
	if i < 0 or j < 0 or i >= _nx or j >= _nz:
		return NONE
	return _codes[j * _nx + i]


static func name_at(sx: float, sz: float) -> String:
	var c := code_at(sx, sz)
	return str(_names[c]) if c < _names.size() else ""


## the regions' codes as they are, a byte a cell, over box() (the Rift's plants by night, xa_rift_glow.gd)
static func codes_texture() -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(_nx, _nz, false, Image.FORMAT_R8, _codes)) if _ok else null


## whether a cell of any of these regions lies in a box of the sphere's frame
static func any_in(r: Rect2, codes: Array) -> bool:
	if not _ok:
		return false
	var a := maxi(int(floor((r.position.x - _x0) / _cell)), 0)
	var b := mini(int(floor((r.end.x - _x0) / _cell)), _nx - 1)
	if a > b:
		return false
	for j in range(maxi(int(floor((r.position.y - _z0) / _cell)), 0), mini(int(floor((r.end.y - _z0) / _cell)), _nz - 1) + 1):
		var row := _codes.slice(j * _nx + a, j * _nx + b + 1)
		for c: int in codes:
			if row.has(c):
				return true
	return false


## a point within `reach` of any region's cell (the flowers' ring: is there anything to lay here)
static func near(sx: float, sz: float, reach: float) -> bool:
	if not _ok:
		return false
	var n := int(ceil(reach / _cell))
	var i0 := int(floor((sx - _x0) / _cell))
	var j0 := int(floor((sz - _z0) / _cell))
	if i0 < -n or j0 < -n or i0 >= _nx + n or j0 >= _nz + n:
		return false
	for j in range(maxi(j0 - n, 0), mini(j0 + n, _nz - 1) + 1, maxi(n / 3, 1)):
		for i in range(maxi(i0 - n, 0), mini(i0 + n, _nx - 1) + 1, maxi(n / 3, 1)):
			var c := _codes[j * _nx + i]
			if c != NONE and c != COPPER:
				return true
	return false


## the palette of the wildflowers at a point (the module's docstring). jx, jz: a hashed waver of the point (metres, up to a
## cell), so a region's edge is a dither and not a ruled line; v: a drift-sized hash (0..1), the rim's choice of drift
static func palette_at(sx: float, sz: float, v: float) -> String:
	match code_at(sx, sz):
		RIFT:
			return "alien"
		LABYRINTH:
			return "meadow"
		FIREBLISS:
			return "fire"
		RIM:
			return "alien" if v < 0.5 else "meadow"
	return ""
