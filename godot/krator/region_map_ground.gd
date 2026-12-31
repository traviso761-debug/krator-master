extends "res://krator/region_map_source.gd"
## THE REGION MAP'S GROUND, painted at every level from the ground the scene itself stands on (krator/region_map_source.gd):
##   - a streamed region (krator/eh_region_ground.gd and its children: the open Xanadu, the SE Basins, the Eastern Highlands): the
##     wide layer from 128 m a pixel out, the 16 m tiles and the region's own cuts nearer in, its lakes, rivers and trails;
##   - a town's baked rings (esper/es_ground.gd): the rings' heights and lakes, the laid town's lots and ways.
## The region's tiles read for the map are the map's own few (HOLD): browsing the whole region must not fill the region's cache.

const HOLD := 10                          # region tiles kept for the painter (2 MB each)
const RIVER := Color(0.40, 0.68, 0.92, 0.95)
const TRAIL := Color(0.93, 0.80, 0.55, 0.85)

var scene: Node = null
var region: RefCounted = null            # a streamed region's ground
var rings: RefCounted = null             # or a town's
var h_lo := 0.0
var h_hi := 1.0
var _lakes := PackedFloat64Array()        # x0, z0, x1, z1, level: five a lake
var _lines: Array = []
var _lines_n := -1
var _mx := Mutex.new()
var _held := {}                           # region tile key -> its height bytes
var _order: Array = []


static func of_region(p_scene: Node, p_region: RefCounted, script := "res://krator/region_map_ground.gd") -> RefCounted:
	var s: RefCounted = (load(script) as GDScript).new()
	s.set("scene", p_scene)
	s.set("region", p_region)
	s.set("ui", _host_ui(p_scene))
	return s


## a town standing on es_ground's rings, or null when its ground is another kind
static func of_town(p_scene: Node) -> RefCounted:
	var g: Variant = p_scene.get("ground")
	if not (g is RefCounted) or (g as RefCounted).get("h_near") == null or (g as RefCounted).get("wide_h") != null or not (g as RefCounted).has_method("height_at"):
		return null
	var u := _host_ui(p_scene)
	if u == null or float((g as RefCounted).get("h_near")) <= 0.0:
		return null
	var s: RefCounted = (load("res://krator/region_map_ground.gd") as GDScript).new()
	s.set("scene", p_scene)
	s.set("rings", g)
	s.set("ui", u)
	return s


static func _host_ui(p_scene: Node) -> Node:
	var h: Variant = p_scene.get("host")
	return (h as Node).get("ui") if h is Node else null


func prepare() -> void:
	super.prepare()
	_lakes.clear()
	if region != null:
		_prepare_region()
	else:
		_prepare_rings()


func _prepare_region() -> void:
	var off: Vector2 = region.get("off")
	var nx := int(region.get("w_nx"))
	var nz := int(region.get("w_nz"))
	var cell := float(region.get("w_cell"))
	cells = [4.0, 8.0, 16.0, 32.0, 64.0, 128.0, 256.0, 512.0, 1024.0]
	min_mpp = 0.25
	if h_hi <= h_lo + 1.0 or bounds.size.x < 1.0 or _lines_n < 0:
		var hs := PackedFloat32Array()
		for j in range(0, nz, 16):
			for i in range(0, nx, 16):
				hs.append(_wide_h(i, j))
		hs.sort()
		h_lo = hs[int(hs.size() * 0.01)]
		h_hi = hs[int(hs.size() * 0.995)]
	# the bake's box may run on past its land with the last row or column repeated: the region ends where they begin to repeat
	var x1 := nx - 1
	var z1 := nz - 1
	var x0 := 0
	var z0 := 0
	while z1 > 1 and _same(0, z1, 0, z1 - 1, nx, true):
		z1 -= 1
	while z0 < z1 - 1 and _same(0, z0, 0, z0 + 1, nx, true):
		z0 += 1
	while x1 > 1 and _same(x1, 0, x1 - 1, 0, nz, false):
		x1 -= 1
	while x0 < x1 - 1 and _same(x0, 0, x0 + 1, 0, nz, false):
		x0 += 1
	title = str(scene.call("site_title")) if scene.has_method("site_title") else title
	bounds = Rect2(float(region.get("w_x0")) - off.x + x0 * cell, float(region.get("w_z0")) - off.y + z0 * cell, (x1 - x0) * cell, (z1 - z0) * cell)
	for L_v: Variant in (region.get("region_lakes") as Array):
		var b: Array = (L_v as Dictionary)["box"]
		_lakes.append_array([float(b[0]), float(b[1]), float(b[2]), float(b[3]), float((L_v as Dictionary)["level"])])


func _wide_h(i: int, j: int) -> float:
	return float(region.get("w_lo")) + float((region.get("wide_h") as PackedByteArray).decode_u16((j * int(region.get("w_nx")) + i) * 2)) * float(region.get("w_k"))


## two rows (or columns) of the wide layer the same at 40 places along them
func _same(ia: int, ja: int, ib: int, jb: int, n: int, row: bool) -> bool:
	for q in 40:
		var k := q * (n - 1) / 39
		var a := _wide_h(k, ja) if row else _wide_h(ia, k)
		var b := _wide_h(k, jb) if row else _wide_h(ib, k)
		if absf(a - b) > 1.0:             # (the repeated rows drift by up to 0.6 m: the open Xanadu's south)
			return false
	return true


func _prepare_rings() -> void:
	var half := 0.0
	for k: String in ["h_near", "h_mid", "h_wide"]:
		half = maxf(half, float(rings.get(k)))
	# the ground the town's bake holds; past it the far land's 2 km cells say nothing on a map
	var r := Rect2(-half, -half, half * 2.0, half * 2.0)
	bounds = r if r.encloses(bounds) or bounds.size.x < 1.0 else r.merge(bounds)
	cells = [2.0, 4.0, 8.0, 16.0, 32.0, 64.0]
	while cells.size() > 2 and float(cells[cells.size() - 1]) * TILE > bounds.size.x:
		cells.pop_back()
	min_mpp = 0.06
	var hs := PackedFloat32Array()
	for j in 40:
		for i in 40:
			hs.append(float(rings.call("height_at", bounds.position.x + bounds.size.x * (i + 0.5) / 40.0, bounds.position.y + bounds.size.y * (j + 0.5) / 40.0)))
	hs.sort()
	h_lo = hs[16]
	h_hi = maxf(hs[1590], h_lo + 40.0)
	for L_v: Variant in (rings.get("lakes") as Array):
		var b: Array = (L_v as Dictionary)["box"]
		_lakes.append_array([float(b[0]), float(b[1]), float(b[2]), float(b[3]), float((L_v as Dictionary)["level"])])


## the town's minimap picture is this ground at one size: the painted levels stand in for it
func backdrop() -> Array:
	return []


func records() -> Array:
	return [] if region != null else super.records()


# ----------------------------------------------------------------------------------------------- a tile (on a worker)
func paint(lv: int, i: int, j: int) -> Image:
	var cell: float = cells[lv]
	var span := cell * TILE
	var x0 := i * span
	var z0 := j * span
	var H := heights(x0 + cell * 0.5, z0 + cell * 0.5, cell)
	var W := PackedByteArray()
	W.resize(TILE * TILE)
	var nb := TILE + 2
	for q in range(0, _lakes.size(), 5):
		if _lakes[q] > x0 + span or _lakes[q + 2] < x0 or _lakes[q + 1] > z0 + span or _lakes[q + 3] < z0:
			continue
		var a0 := clampi(int((_lakes[q] - x0) / cell), 0, TILE - 1)
		var a1 := clampi(int((_lakes[q + 2] - x0) / cell), 0, TILE - 1)
		var b0 := clampi(int((_lakes[q + 1] - z0) / cell), 0, TILE - 1)
		var b1 := clampi(int((_lakes[q + 3] - z0) / cell), 0, TILE - 1)
		var level := _lakes[q + 4]
		for b in range(b0, b1 + 1):
			for a in range(a0, a1 + 1):
				if H[(b + 1) * nb + a + 1] < level:
					W[b * TILE + a] = 1
	return shade(H, W, cell, h_lo, h_hi)


## (TILE + 2) x (TILE + 2) heights, the first one cell before (x0, z0): the ground the scene draws at that cell's level
func heights(x0: float, z0: float, cell: float) -> PackedFloat32Array:
	var nb := TILE + 2
	var H := PackedFloat32Array()
	H.resize(nb * nb)
	if rings != null:
		for j in nb:
			for i in nb:
				H[j * nb + i] = rings.height_at(x0 + (i - 1) * cell, z0 + (j - 1) * cell)
		return H
	var off: Vector2 = region.off
	var lv := clampi(int(round(log(cell / 4.0) / log(2.0))), 0, 8)
	var lt := {} if cell > 64.0 else _region_tiles(x0 + off.x - cell * 2.0, z0 + off.y - cell * 2.0, x0 + off.x + cell * nb, z0 + off.y + cell * nb)
	for j in nb:
		var z := z0 + (j - 1) * cell
		for i in nb:
			H[j * nb + i] = region._region_h(x0 + (i - 1) * cell + off.x, z + off.y, lv, lt) if cell <= 64.0 else region._wide(x0 + (i - 1) * cell + off.x, z + off.y)
	if cell <= 64.0:
		_mix_sites(H, x0, z0, cell, lv)
	if region._carve_box(x0 - cell, z0 - cell, x0 + cell * nb, z0 + cell * nb):
		region._carve_chunk_heights(H, x0, z0, cell, nb, lv)
	return H


## the settlements' own bakes over the region's (the Eastern Highlands' towns), where one's box reaches the tile
func _mix_sites(H: PackedFloat32Array, x0: float, z0: float, cell: float, lv: int) -> void:
	var nb := TILE + 2
	var on := false
	for s: Dictionary in region.sites:
		if int(s["state"]) == 2 and Rect2(x0, z0, cell * nb, cell * nb).grow(float(s["half"]) + cell).has_point(Vector2(float(s["x"]), float(s["z"]))):
			on = true
	if not on:
		return
	for j in nb:
		for i in nb:
			H[j * nb + i] = region._site_mix(x0 + (i - 1) * cell, z0 + (j - 1) * cell, H[j * nb + i], lv)


## the region's 16 m tiles over a box (region frame) as _tile's own lookup: {key: {"h": bytes}}, {} where none is baked
func _region_tiles(rx0: float, rz0: float, rx1: float, rz1: float) -> Dictionary:
	var out := {}
	var size := float(region.t_cell) * int(region.t_per)
	var n := int(region.t_n)
	for ti in range(floori((rx0 - 48.0) / size), floori((rx1 + 48.0) / size) + 1):
		for tj in range(floori((rz0 - 48.0) / size), floori((rz1 + 48.0) / size) + 1):
			var k := (ti + 4096) * 8192 + (tj + 4096)
			_mx.lock()
			var h: Variant = _held.get(k)
			_mx.unlock()
			if h == null:
				h = PackedByteArray()
				var path := "%stiles/t_%d_%d_h.z" % [str(region.idx_dir), ti, tj]
				if FileAccess.file_exists(path):
					h = FileAccess.get_file_as_bytes(path).decompress(n * n * 2, FileAccess.COMPRESSION_DEFLATE)
				_mx.lock()
				if not _held.has(k):
					_held[k] = h
					_order.append(k)
					if _order.size() > HOLD:
						_held.erase(_order.pop_front())
				_mx.unlock()
			out[k] = {"h": h} if (h as PackedByteArray).size() == n * n * 2 else {}
	return out


# ---------------------------------------------------------------------------------------------------- lines and plans
func lines() -> Array:
	if region == null:
		return []
	var S: Array = region.get("region_streams")
	var T: Array = (region.get("idx") as Dictionary).get("trails", []) if region.get("idx") is Dictionary else []
	var H: Array = []
	if scene != null and scene.get("highways") is KratorMacroHighways:
		H = (scene.get("highways") as KratorMacroHighways).map_line_specs()
	if _lines_n == S.size() + T.size() + H.size():
		return _lines
	_lines_n = S.size() + T.size() + H.size()
	_lines = []
	for s_v: Variant in S:
		var s: Dictionary = s_v
		var pts := _points(s["pts"], Vector2.ZERO)
		if pts.size() < 2:
			continue
		var river := bool(s.get("river", false)) or str(s["id"]).begins_with("xd.river.")
		var big := river and float(s.get("km2", 4.0)) >= 200.0
		_lines.append(line_row(str(s.get("name", "")), pts, RIVER, 2.6 if big else (1.8 if river else 1.1), INF if river else 30.0))
	for h_v: Variant in H:
		var hd: Dictionary = h_v
		var hpts: PackedVector2Array = hd["pts"]
		if hpts.size() >= 2:
			_lines.append(line_row(str(hd["name"]), hpts, hd["col"], float(hd["w"]), float(hd["max_mpp"])))
	var off: Vector2 = region.get("off")
	for t_v: Variant in T:
		var tp := _points((t_v as Dictionary).get("pts", []), off)
		if tp.size() >= 2:
			_lines.append(line_row("the road, %s to %s" % [str((t_v as Dictionary).get("from", "")), str((t_v as Dictionary).get("to", ""))], tp, TRAIL, 1.8, INF))
	return _lines


static func _points(src: Array, off: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p_v: Variant in src:
		out.append(Vector2(float((p_v as Array)[0]) - off.x, float((p_v as Array)[1]) - off.y))
	return out


## the settlements whose own bakes lie in the region (the Eastern Highlands' towns); a region with more to name has its own source
func places() -> Array:
	var out: Array = []
	if region != null:
		for s: Dictionary in (region.get("sites") as Array):
			out.append({"p": Vector2(float(s["x"]), float(s["z"])), "name": str(s["site"]).replace("-", " ").capitalize(), "rank": 0,
				"col": Color(1.0, 0.84, 0.45), "view": {}})
	return out


func plans() -> Array:
	if rings == null or not (scene.get("town") is RefCounted):
		return []
	var laid: Variant = (scene.get("town") as RefCounted).get("laid")
	if not (laid is Dictionary) or ((laid as Dictionary).get("lots", []) as Array).is_empty():
		return []
	return [plan_row(title, laid, Transform3D.IDENTITY)]


static func plan_row(nm: String, laid: Dictionary, xf: Transform3D) -> Dictionary:
	var box := Rect2()
	var first := true
	for l_v: Variant in (laid.get("lots", []) as Array):
		var p := xf * Vector3(float((l_v as Dictionary)["x"]), 0.0, float((l_v as Dictionary)["z"]))
		box = Rect2(p.x, p.z, 0.0, 0.0) if first else box.expand(Vector2(p.x, p.z))
		first = false
	return {"name": nm, "box": box.grow(60.0), "make": func() -> Dictionary: return laid_plan(laid, xf)}
