extends "res://krator/region_map_source.gd"
## THE WHOLE XANADU SPHERE ON THE REGION MAP (M; krator/region_map.gd), from the sphere scene's own 2 km rasters
## (xanadu_sphere.gd), and THE PARTY'S TRAVEL on it. Dev mode: a click takes the fly camera there. Game mode: a click sends the
## party (xs_party.gd): on a town, along the roads to it (travel_to, as N does); elsewhere, to that spot (travel_to_point).

const COL := {"city": Color(1.0, 0.84, 0.45), "arcology": Color(1.0, 0.84, 0.45)}
const ROAD := Color(0.93, 0.80, 0.55, 0.9)

var sphere: Node3D = null
var _H := PackedFloat32Array()
var _W := PackedByteArray()
var _nx := 0
var _nz := 0
var _m := 2000.0
var _lo := 0.0
var _hi := 1.0


func prepare() -> void:
	title = "THE XANADU SPHERE"
	_H = sphere.get("_heights")
	_W = sphere.get("_wmask")
	_nx = int(sphere.get("_nx"))
	_nz = int(sphere.get("_nz"))
	_m = float(sphere.get("_m"))
	bounds = Rect2(0.0, 0.0, float(_nx - 1) * _m, float(_nz - 1) * _m)
	cells = [250.0, 500.0, 1000.0, 2000.0]
	min_mpp = 2.0
	if _hi <= 1.0:
		var hs := PackedFloat32Array()
		for k in range(0, _H.size(), 97):
			hs.append(_H[k])
		hs.sort()
		_lo = hs[int(hs.size() * 0.02)]
		_hi = maxf(hs[int(hs.size() * 0.99)], _lo + 100.0)


func party() -> Node3D:
	return sphere.get("xs_party")


func is_game() -> bool:
	var gm: KGameMode = sphere.get("game_mode")
	return gm != null and gm.is_game()


func viewer() -> Array:
	if is_game():
		var lead: Node3D = (party().get("party") as Node3D).call("leader") if party().get("party") != null else null
		if lead == null:
			return []
		var w: Vector3 = party().call("leader_world")
		var y := float(lead.get("yaw"))
		return [Vector2(w.x, w.z), Vector2(sin(y), cos(y))]
	var cam: Camera3D = sphere.get("cam")
	if cam == null:
		return []
	var f := -cam.global_transform.basis.z
	var p: Vector3 = sphere.to_local(cam.global_position)
	return [Vector2(p.x, p.z), Vector2(f.x, f.z)]


func route() -> PackedVector2Array:
	var out := PackedVector2Array()
	var way: Array = party().get("march") if party() != null else []
	if way.is_empty():
		return out
	var w: Vector3 = party().call("leader_world")
	out.append(Vector2(w.x, w.z))
	for p: Vector2 in way:
		out.append(p)
	return out


func places() -> Array:
	var out: Array = []
	for r_v: Variant in (sphere.get("towns") as Array):
		var r: Dictionary = r_v
		var kind := str(r["kind"])
		var rank := 0 if kind in ["city", "arcology"] else (1 if kind in ["town", "fort", "monastery"] else 2)
		# the sphere is six times the open world's width: its towns are named from further out
		out.append({"p": r["pin"], "name": short_name(str(r["name"])), "rank": rank, "col": COL.get(kind, Color(0.95, 0.88, 0.70)), "view": {}, "row": r})
	for s_v: Variant in ((sphere.get("meta") as Dictionary).get("subregions", []) as Array):
		var s: Dictionary = s_v
		var c: Array = s.get("center_px", [])
		if c.size() == 2:
			out.append({"p": sphere.call("px_to_world", float(c[0]), float(c[1])), "name": short_name(str(s.get("name", s.get("id", "")))), "rank": 0,
				"col": Color(0.72, 0.88, 0.96), "view": {}})
	return out


func lines() -> Array:
	var out: Array = []
	for r_v: Variant in ((sphere.get("meta") as Dictionary).get("routes", []) as Array):
		var pts := PackedVector2Array()
		for p_v: Variant in ((r_v as Dictionary)["pts"] as Array):
			pts.append(sphere.call("px_to_world", float((p_v as Array)[0]), float((p_v as Array)[1])))
		if pts.size() >= 2:
			out.append(line_row(str((r_v as Dictionary).get("name", "")), pts, ROAD, 2.0, INF))
	return out


func click(xz: Vector2, shift: bool, place: Dictionary) -> Dictionary:
	if is_game():
		if place.has("row"):
			return {"say": str(party().call("send_to", place["row"])), "close": false}
		return {"say": str(party().call("travel_to_point", xz)), "close": false}
	return dev_click(xz, shift, place)


## the fly camera over the point, looking at it from the south as the subregions' own views do
func dev_click(xz: Vector2, _shift: bool, _place: Dictionary) -> Dictionary:
	var cam: Camera3D = sphere.get("cam")
	var gy := float(sphere.call("height_at", xz.x, xz.y))
	var eye := Vector3(xz.x + 5000.0, 0.0, xz.y + 9000.0)
	eye.y = maxf(gy, float(sphere.call("height_at", eye.x, eye.z))) + 4200.0
	cam.global_position = eye
	cam.look_at(Vector3(xz.x, gy, xz.y), Vector3.UP)
	sphere.set("cam_yaw", cam.rotation.y)
	sphere.set("cam_pitch", cam.rotation.x)
	return {"say": "", "close": true}


func hint() -> String:
	if is_game():
		return "PARTY   Click a town: travel there by the road   ·   Click the land: go to that spot   ·   Drag: look about   ·   Wheel: zoom"
	return "DEV   Click: move the camera there   ·   Drag: look about   ·   Wheel: zoom"


static func _spline(t: float) -> PackedFloat32Array:
	var u := 1.0 - t
	return PackedFloat32Array([u * u * u / 6.0, (3.0 * t * t * t - 6.0 * t * t + 4.0) / 6.0, (3.0 * u * u * u - 6.0 * u * u + 4.0) / 6.0, t * t * t / 6.0])


## a tile from the 2 km samples (read only: the scene fills them once, before the map can open)
func paint(lv: int, i: int, j: int) -> Image:
	var cell: float = cells[lv]
	var nb := TILE + 2
	var H := PackedFloat32Array()
	H.resize(nb * nb)
	var W := PackedByteArray()
	W.resize(TILE * TILE)
	# each column's four samples and their weights (a cubic B-spline: straight lines between 2 km samples light up as stairs)
	var ci := PackedInt32Array()
	var cw := PackedFloat32Array()
	for a in nb:
		var gx := clampf((i * cell * TILE + (a - 0.5) * cell) / _m, 0.0, _nx - 1.001)
		for q in 4:
			ci.append(clampi(int(gx) + q - 1, 0, _nx - 1))
		cw.append_array(_spline(gx - int(gx)))
	for b in nb:
		var fz := clampf((j * cell * TILE + (b - 0.5) * cell) / _m, 0.0, _nz - 1.001)
		var z0 := int(fz)
		var tz := fz - z0
		var wz := _spline(tz)
		var row := PackedFloat32Array()
		row.resize(nb)
		for r in 4:
			var ro := clampi(z0 + r - 1, 0, _nz - 1) * _nx
			for a in nb:
				var k := a * 4
				row[a] += wz[r] * (_H[ro + ci[k]] * cw[k] + _H[ro + ci[k + 1]] * cw[k + 1] + _H[ro + ci[k + 2]] * cw[k + 2] + _H[ro + ci[k + 3]] * cw[k + 3])
		for a in nb:
			var fx := clampf((i * cell * TILE + (a - 0.5) * cell) / _m, 0.0, _nx - 1.001)
			var x0 := int(fx)
			var tx := fx - x0
			var o := z0 * _nx + x0
			H[b * nb + a] = row[a]
			if a > 0 and b > 0 and a <= TILE and b <= TILE:
				var w := lerpf(lerpf(_W[o], _W[o + 1], tx), lerpf(_W[o + _nx], _W[o + _nx + 1], tx), tz)
				W[(b - 1) * TILE + a - 1] = 1 if w > 0.5 else 0
	return shade(H, W, cell, _lo, _hi)
