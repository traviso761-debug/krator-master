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
	return _ok


static func reset() -> void:
	_tried = false
	_ok = false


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
