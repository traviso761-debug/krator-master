extends RefCounted
## KAUTOA RE-PLANNED ON THE PACIFIC PATTERN (the owner's proposal doc "Kautoa redesign: a Polynesian royal seat", 2026-12-13,
## steps K2 and K3; https://claude.ai/artifact/4wRmzX5iFtwCJa3KCNQ69r). Data only: no node is made here.
##
## The JS export (godot/data/kautoa/laid.json) is Voth's street plan: avenues, main streets, side streets and alleys cut
## into blocks of frontage lots, 255 of whose ends lead nowhere. This re-plans the ground between the brief's anchors as
## the largest Pacific seats were laid out (Lapaha, Leluh, the Kona coast, Samoa, the Sumba villages):
##   - the ROYAL PRECINCT: the ceremonial park and the palace, envoy and chiefs' houses round it, walled with the kit's
##     coral wall, a gate where each avenue enters, a processional lane round the outside;
##   - the GREAT LINEAGES: rich compounds along the processional lane, facing the wall;
##   - IZANITOWN: the old Iziz naval base, moved to the water (the owner, 2026-12-13): its Vernacular lots on a street
##     along the shore east of the market, cross streets up to the coast road;
##   - the STRAND: a path along the shore, West houses on its landward side, houses on piles over the shallows;
##   - the GARDEN WEDGES: strips of grove and garden from the hill to the shore between groups of wards;
##   - the WARDS: each a natara (a tomb green with its stone) ringed by lanes and compounds, the rings facing in, joined
##     to their neighbours by paths from natara to natara and to the nearest road.
## Kept from the JS plan: every landmark, civic, works, industrial, shrine, stable, rookery and tavern lot, the market and
## harbour shops, the avenues and highways. Dropped: the ordinary houses, the main/side/alley streets, the parks and plazas.
##
## No path ends in nothing: lanes round a natara are closed rings; links run natara to natara; a lane broken by the ground
## is joined to the nearest path or trimmed back; a kept building far from any path gets a spur to its door (an end at a
## door is a destination, not a dead end); a compound left with no path at its front is dropped.
##
## Every placement is drawn from KRand on (town seed, ward or row, index, salt), never from a running count.
## Houses are the modular Islanders kit (ISMOD, kits/islanders/extra/88p-88r) as captured for Godot
## (godot/data/modhouse/islanders.json.gz; +z the front): a lot's kit is "ismod", its key the def, its v the variant.
##   var W := IsWards.new()
##   var laid2 := W.plan(laid, Callable(ground, "height_at"))       # W.stats; W.audit(laid2)
const KRand := preload("res://tests/rand/krand.gd")

const CELL := 3.0
const Z_OUT := 0
const Z_FREE := 1
const Z_BLOCK := 2
const Z_STRAND := 3
const Z_WEDGE := 4
const Z_IZANI := 5
const Z_RING := 6
const Z_PRECINCT := 7
const Z_PATH := 8
const Z_USED := 9

const PACK := "res://data/modhouse/islanders.json.gz"
## lot classes kept from the JS plan as they stand
const KEEP_CLS := ["landmark", "civic", "works", "industrial", "shrine", "stable", "rookery", "tavern"]
## districts that stand as the JS plan laid them, lots and streets: the markets, the works quarter, Ridertown, the funerary
const KEEP_DISTRICTS := {"market 1": "Market 1", "market 2": "Market 2", "works quarter": "works", "ridertown": "riders", "funerary 1": "Funerary 1"}
const WEALTH := {"poor": 0.25, "middle": 0.55, "rich": 0.9}
## a compound: the house's lot, a strip beside it for the granary on piles and the cook house (the kit's own pieces),
## 2 m each side, 4 m of yard in front, 2 m behind
const STRIP_W := 8.0
const YARD_SIDE := 2.0
const YARD_FRONT := 4.0
const YARD_BACK := 2.0
const OUTBUILD := [{"key": "ie-granary", "w": 4.6, "d": 4.6, "cls": "store"}, {"key": "ie-shelter-hut", "w": 6.6, "d": 6.6, "cls": "kitchen"}]
const WARD_SPACING := 145.0       # K4, the owner: "the town does seem not very dense" (190 m spread 427 compounds over 2 x 1.5 km)
const WARD_RMAX := 92.0
const TOWN_COMPOUNDS := 430        # the compounds the town's households need (K4: 427 held all 4845 rehoused)
const WARD_YIELD := 10.0           # compounds a ward brings, its rings and the fill facing out from its lanes (measured, K4: 473 from 48)
const WEDGE_PERIOD := 520.0
const WEDGE_WIDTH := 60.0
const WEDGE_PLOT := 80.0          # a garden wedge is cut into plots this long across the slope
const STRAND_SET := 30.0
const IZANI_X := [930.0, 1700.0]
const MAX_DROP := 9.0
const LANE_W := 3.2
const LINK_W := 4.0
const MAIN_W := 5.5

var laid_in: Dictionary
var gy: Callable
var seed := 0x4B415554
var stats := {}
var wards: Array = []
var compounds: Array = []
var ismod_lots := {}          # def -> [{w, d}] by variant

var x0 := 0.0
var z0 := 0.0
var nx := 0
var nz := 0
var zone := PackedByteArray()
var owner := PackedInt32Array()
var hgt := PackedFloat32Array()
var build_poly := PackedVector2Array()

var out_lots: Array = []
var out_ways: Array = []
var out_greens: Array = []
var kept_ways: Array = []
var kept_lots: Array = []
var _nid := 0


# ------------------------------------------------------------------------------------------------------------- helpers
func _h(a: int, b: int, c: int, salt: int) -> float:
	return KRand.unit(KRand.hash_ints(seed, [a, b, c, salt]))


func _poly(a: Variant) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Variant in (a as Array):
		p.append(Vector2(float((q as Array)[0]), float((q as Array)[1])))
	return p


func _district(name: String) -> PackedVector2Array:
	for D_v: Variant in (laid_in.get("districts", []) as Array):
		var D: Dictionary = D_v
		if str(D.get("name", "")).to_lower() == name.to_lower() or str(D.get("role", "")).to_lower() == name.to_lower():
			return _poly(D["poly"])
	return PackedVector2Array()


func _ci(x: float) -> int:
	return int(floor((x - x0) / CELL))


func _cj(z: float) -> int:
	return int(floor((z - z0) / CELL))


func _cell_c(i: int, j: int) -> Vector2:
	return Vector2(x0 + (i + 0.5) * CELL, z0 + (j + 0.5) * CELL)


func _idx(i: int, j: int) -> int:
	return j * nx + i


func _in(i: int, j: int) -> bool:
	return i >= 0 and j >= 0 and i < nx and j < nz


func _k(p: Vector2) -> int:
	var i := _ci(p.x)
	var j := _cj(p.y)
	return _idx(i, j) if _in(i, j) else -1


func _zone_at(p: Vector2) -> int:
	var k := _k(p)
	return zone[k] if k >= 0 else Z_OUT


func _pts(a: Variant) -> Array:
	var out: Array = []
	for q: Variant in (a as Array):
		out.append(Vector2(float((q as Array)[0]), float((q as Array)[1])))
	return out


func _arr(pts: Array) -> Array:
	var out: Array = []
	for p: Vector2 in pts:
		out.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
	return out


func _circle(c: Vector2, r: float, step := 6.0) -> Array:
	var n := maxi(12, int(ceil(TAU * r / step)))
	var out: Array = []
	for k in range(n + 1):
		var a := TAU * float(k % n) / float(n)
		out.append(c + Vector2(cos(a), sin(a)) * r)
	return out


func _gy_at(p: Vector2) -> float:
	return float(gy.call(p.x, p.y))


func _slope(p: Vector2) -> float:
	var dx := (_gy_at(p + Vector2(CELL, 0)) - _gy_at(p - Vector2(CELL, 0))) / (2.0 * CELL)
	var dz := (_gy_at(p + Vector2(0, CELL)) - _gy_at(p - Vector2(0, CELL))) / (2.0 * CELL)
	return Vector2(dx, dz).length()


## the cells of a rotated rectangle (centre c, half sizes hw x hd, yaw ry: local +x is (cos ry, -sin ry), +z (sin ry, cos ry))
func _rect_cells(c: Vector2, hw: float, hd: float, ry: float, pad := CELL * 0.25) -> PackedInt32Array:
	var out := PackedInt32Array()
	var ax := Vector2(cos(ry), -sin(ry))
	var az := Vector2(sin(ry), cos(ry))
	var r := sqrt(hw * hw + hd * hd)
	for j in range(_cj(c.y - r), _cj(c.y + r) + 1):
		for i in range(_ci(c.x - r), _ci(c.x + r) + 1):
			if not _in(i, j):
				continue
			var d := _cell_c(i, j) - c
			if absf(d.dot(ax)) <= hw + pad and absf(d.dot(az)) <= hd + pad:
				out.append(_idx(i, j))
	return out


func _mark_rect(c: Vector2, hw: float, hd: float, ry: float, z: int) -> void:
	for k: int in _rect_cells(c, hw, hd, ry):
		zone[k] = z


## the cells along a polyline, half width hw
func _line_cells(pts: Array, hw: float) -> PackedInt32Array:
	var seen := {}
	var out := PackedInt32Array()
	for s in range(pts.size() - 1):
		var a: Vector2 = pts[s]
		var b: Vector2 = pts[s + 1]
		var L := a.distance_to(b)
		if L < 0.01:
			continue
		var u := (b - a) / L
		for k: int in _rect_cells((a + b) * 0.5, hw, L * 0.5, atan2(u.x, u.y), 0.0):
			if not seen.has(k):
				seen[k] = true
				out.append(k)
	return out


## reserve a path's cells: those in the zones given (and owned by the ward, when one is given) become path
func _reserve(pts: Array, hw: float, over: Array, ward_id := -1) -> void:
	for k: int in _line_cells(pts, hw):
		if int(zone[k]) in over and (ward_id < 0 or owner[k] == ward_id):
			zone[k] = Z_PATH


func _why(cells: PackedInt32Array, allow: Array, ward_id: int) -> void:
	for k: int in cells:
		if not (int(zone[k]) in allow):
			var key := "refused_z%d" % int(zone[k])
			stats[key] = int(stats.get(key, 0)) + 1
			return
		if ward_id >= 0 and owner[k] != ward_id:
			stats["refused_owner"] = int(stats.get("refused_owner", 0)) + 1
			return


func _rect_ok(cells: PackedInt32Array, allow: Array, ward_id := -1) -> bool:
	if cells.is_empty():
		return false
	for k: int in cells:
		if not (int(zone[k]) in allow):
			return false
		if ward_id >= 0 and owner[k] != ward_id:
			return false
	return true


## a straight path may cross these zones: never a kept lot, the precinct, a compound or the sea
func _clear(a: Vector2, b: Vector2, skip_a := 0.0, skip_b := 0.0) -> bool:
	var L := a.distance_to(b)
	var n := maxi(2, int(ceil(L / (CELL * 0.5))))
	for s in range(1, n):
		var t := float(s) / float(n)
		if t * L < skip_a or (1.0 - t) * L < skip_b:
			continue
		var z := _zone_at(a.lerp(b, t))
		if not (z in [Z_FREE, Z_RING, Z_PATH, Z_WEDGE, Z_STRAND, Z_IZANI]):
			return false
	return true


func _way(id: String, cls: String, w: float, tag: String, pts: Array, closed := false) -> Dictionary:
	var W := {"id": id, "cls": cls, "w": w, "tag": tag, "closed": closed, "pts": _arr(pts)}
	out_ways.append(W)
	return W


func _lot(kit: String, key: String, v: int, cls: String, p: Vector2, ry: float, w: float, d: float, extra := {}) -> Dictionary:
	_nid += 1
	var L := {"id": "kw.%d" % _nid, "kit": kit, "key": key, "v": v, "cls": cls, "x": snappedf(p.x, 0.01), "z": snappedf(p.y, 0.01),
		"ry": snappedf(ry, 0.0001), "w": snappedf(w, 0.01), "d": snappedf(d, 0.01), "tag": "kw_%05d" % _nid}
	L.merge(extra)
	return L


## the fall of the ground across a footprint
func _drop(c: Vector2, hw: float, hd: float, ry: float) -> float:
	var ax := Vector2(cos(ry), -sin(ry))
	var az := Vector2(sin(ry), cos(ry))
	var lo := INF
	var hi := -INF
	for sx: float in [-1.0, 0.0, 1.0]:
		for sz: float in [-1.0, 0.0, 1.0]:
			var y := _gy_at(c + ax * hw * sx + az * hd * sz)
			lo = minf(lo, y)
			hi = maxf(hi, y)
	return hi - lo


# ------------------------------------------------------------------------------------------------------------- the plan
func plan(laid: Dictionary, gy_fn: Callable, opts := {}) -> Dictionary:
	laid_in = laid
	gy = gy_fn
	seed = int(opts.get("seed", seed))
	var t0 := Time.get_ticks_msec()
	_ismod_lots()
	build_poly = _district("zone")
	if build_poly.is_empty():
		build_poly = _district("build area")
	_grid()
	_keep()
	_precinct()
	_izanitown()
	_strand()
	_wedges()
	_wards()
	_fill()
	_prune_lanes()
	_close_ends()
	_shortcuts()
	_door_spurs()
	_drop_unreached()
	_seat()
	var out := laid.duplicate()
	out["lots"] = out_lots
	out["ways"] = kept_ways + out_ways
	out["greens"] = out_greens
	out["plan"] = "wards"
	out["wards"] = wards
	out["compounds"] = compounds
	stats["ms"] = Time.get_ticks_msec() - t0
	stats["lots"] = out_lots.size()
	stats["wards"] = wards.size()
	stats["compounds"] = compounds.size()
	stats["ways"] = (out["ways"] as Array).size()
	return out


## the captured houses' lots, by def and variant
func _ismod_lots() -> void:
	var raw := FileAccess.get_file_as_bytes(PACK)
	if raw.is_empty():
		push_error("is_wards: %s will not load" % PACK)
		return
	var doc: Variant = JSON.parse_string(raw.decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	for H_v: Variant in ((doc as Dictionary).get("houses", []) as Array):
		var H: Dictionary = H_v
		var def := str(H["def"]).trim_prefix("is-mod-")
		var v := int(str(H["id"]).get_slice("#", 1))
		if not ismod_lots.has(def):
			ismod_lots[def] = []
		var arr: Array = ismod_lots[def]
		while arr.size() <= v:
			arr.append({})
		arr[v] = {"w": float(H["lot"]["w"]), "d": float(H["lot"]["d"])}
	stats["ismod_defs"] = ismod_lots.size()


func _variants(def: String) -> int:
	return (ismod_lots.get(def, []) as Array).size()


## a compound's size round a variant's lot (water houses stand alone, a deck's width round them)
func _comp_size(def: String, v: int) -> Vector2:
	var lot: Dictionary = (ismod_lots[def] as Array)[v]
	if def.ends_with("-water"):
		return Vector2(float(lot["w"]) + 3.0, float(lot["d"]) + 3.0)
	return Vector2(float(lot["w"]) + STRIP_W + 2.0 * YARD_SIDE, float(lot["d"]) + YARD_FRONT + YARD_BACK)


func _max_size(def: String) -> Vector2:
	var m := Vector2.ZERO
	for v in _variants(def):
		m = m.max(_comp_size(def, v))
	return m


## the grid over the build area, its ground sampled once
func _grid() -> void:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for p: Vector2 in build_poly:
		mn = mn.min(p)
		mx = mx.max(p)
	mn -= Vector2(40, 40)
	mx += Vector2(40, 40)
	x0 = mn.x
	z0 = mn.y
	nx = int(ceil((mx.x - mn.x) / CELL))
	nz = int(ceil((mx.y - mn.y) / CELL))
	zone.resize(nx * nz)
	owner.resize(nx * nz)
	hgt.resize(nx * nz)
	owner.fill(-1)
	var n_land := 0
	for j in nz:
		for i in nx:
			var p := _cell_c(i, j)
			var k := _idx(i, j)
			hgt[k] = _gy_at(p)
	for j in nz:
		for i in nx:
			var p := _cell_c(i, j)
			var k := _idx(i, j)
			var y := hgt[k]
			var sl := 0.0
			if i > 0 and j > 0 and i < nx - 1 and j < nz - 1:
				sl = Vector2(hgt[k + 1] - hgt[k - 1], hgt[k + nx] - hgt[k - nx]).length() / (2.0 * CELL)
			if not Geometry2D.is_point_in_polygon(p, build_poly):
				zone[k] = Z_OUT
			elif y < 0.6:
				zone[k] = Z_STRAND if y > -3.2 else Z_OUT
			elif sl > 0.42:
				zone[k] = Z_BLOCK
			else:
				zone[k] = Z_FREE
				n_land += 1
	stats["cells"] = nx * nz
	stats["cells_free"] = n_land


## the lots and roads that stand as they are; every one blocks its ground
func _keep() -> void:
	var markets: Array = []
	for nm: String in ["market 1", "market 2", "market"]:
		var m := _district(nm)
		if not m.is_empty():
			markets.append(m)
	var harbour := _district("harbor")
	if harbour.is_empty():
		harbour = _district("harbour")
	var n_drop := 0
	var kd_polys: Array = []
	for nm: String in KEEP_DISTRICTS:
		var P := _district(nm)
		if not P.is_empty():
			kd_polys.append(P)
	var kd_names: Array = KEEP_DISTRICTS.values()
	for L_v: Variant in (laid_in.get("lots", []) as Array):
		var L: Dictionary = L_v
		var cls := str(L.get("cls", ""))
		var p := Vector2(float(L["x"]), float(L["z"]))
		var keep := cls in KEEP_CLS or str(L.get("district", "")) in kd_names
		if cls == "shop":
			for m: PackedVector2Array in markets:
				if Geometry2D.is_point_in_polygon(p, m):
					keep = true
			if not harbour.is_empty() and Geometry2D.is_point_in_polygon(p, harbour):
				keep = true
		if str(L["key"]).begins_with("vern_") or str(L.get("district", "")) in ["izanitown", "izani"]:
			keep = false
		if keep:
			var M: Dictionary = L.duplicate()
			out_lots.append(M)
			kept_lots.append(M)
			_mark_rect(p, float(L["w"]) * 0.5 + 2.5, float(L["d"]) * 0.5 + 2.5, float(L.get("ry", 0.0)), Z_BLOCK)
		else:
			n_drop += 1
	for w_v: Variant in (laid_in.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) in ["avenue", "highway"]:
			var W2: Dictionary = w.duplicate()
			W2["id"] = "road.%s" % str(w["id"])
			kept_ways.append(W2)
			for k: int in _line_cells(_pts(w["pts"]), float(w.get("w", 10.0)) * 0.5 + 1.0):
				if zone[k] != Z_OUT:
					zone[k] = Z_PATH
		elif not kd_polys.is_empty():
			var p := _pts(w["pts"])
			var mid: Vector2 = p[p.size() / 2]
			var touch := false
			for P: PackedVector2Array in markets + ([harbour] if not harbour.is_empty() else []):
				for q: Vector2 in p:
					if Geometry2D.is_point_in_polygon(q, P):
						touch = true
			for P: PackedVector2Array in kd_polys + ([kd_polys[0]] if touch else []):
				if touch or Geometry2D.is_point_in_polygon(mid, P):
					var W3: Dictionary = w.duplicate()
					W3["id"] = "kept.%s" % str(w["id"])
					W3["tag"] = "kept street"
					out_ways.append(W3)
					for k: int in _line_cells(p, float(w.get("w", 5.0)) * 0.5):
						if zone[k] != Z_OUT:
							zone[k] = Z_PATH
					break
	for P: PackedVector2Array in kd_polys:
		for j in nz:
			for i in nx:
				var k := _idx(i, j)
				if zone[k] in [Z_FREE, Z_STRAND] and Geometry2D.is_point_in_polygon(_cell_c(i, j), P):
					zone[k] = Z_BLOCK
	for m: PackedVector2Array in markets:
		for j in nz:
			for i in nx:
				var k := _idx(i, j)
				if zone[k] in [Z_FREE, Z_STRAND] and Geometry2D.is_point_in_polygon(_cell_c(i, j), m):
					zone[k] = Z_BLOCK
		out_greens.append({"id": "market.%d" % out_greens.size(), "kind": "plaza", "district": "market", "poly": _arr(Array(m))})
	for nm: String in ["works quarter", "funerary", "white sand beach"]:
		var P := _district(nm)
		if P.is_empty():
			continue
		for j in nz:
			for i in nx:
				var k := _idx(i, j)
				if zone[k] in [Z_FREE, Z_STRAND] and Geometry2D.is_point_in_polygon(_cell_c(i, j), P):
					zone[k] = Z_BLOCK
	stats["lots_kept"] = kept_lots.size()
	stats["lots_dropped"] = n_drop
	stats["roads_kept"] = kept_ways.size()


# --------------------------------------------------------------------------------------------- the precinct, lineages
var precinct := PackedVector2Array()
var precinct_c := Vector2.ZERO

func _precinct() -> void:
	var park := _district("ceremonial park")
	if park.is_empty():
		return
	var pc := Vector2.ZERO
	for q: Vector2 in park:
		pc += q
	pc /= float(park.size())
	# the precinct takes in the palace and the envoy and chiefs' houses beside the park
	var pts := PackedVector2Array(park)
	for L: Dictionary in kept_lots:
		var key := str(L["key"])
		if not (key in ["ip-palace", "ie-envoy", "ie-house-chief", "ie-hall", "ie-school"]):
			continue
		var p := Vector2(float(L["x"]), float(L["z"]))
		if p.distance_to(pc) > 330.0:
			continue
		var ry := float(L.get("ry", 0.0))
		var ax := Vector2(cos(ry), -sin(ry)) * (float(L["w"]) * 0.5 + 4.0)
		var az := Vector2(sin(ry), cos(ry)) * (float(L["d"]) * 0.5 + 4.0)
		for s: Vector2 in [ax + az, ax - az, -ax + az, -ax - az]:
			pts.append(p + s)
		L["district"] = "precinct"
	var hull := Geometry2D.convex_hull(pts)
	var grown := Geometry2D.offset_polygon(hull, 6.0, Geometry2D.JOIN_MITER)
	precinct = grown[0] if not grown.is_empty() else hull
	precinct_c = Vector2.ZERO
	for q: Vector2 in precinct:
		precinct_c += q
	precinct_c /= float(precinct.size())
	out_greens.append({"id": "great-green", "kind": "park", "trees": false, "district": "precinct", "poly": _arr(Array(park))})
	for j in nz:
		for i in nx:
			var k := _idx(i, j)
			if zone[k] == Z_FREE and Geometry2D.is_point_in_polygon(_cell_c(i, j), precinct):
				zone[k] = Z_PRECINCT
	# the wall: the kit's coral wall along the edge, a gate where an avenue crosses it, nothing over a kept building
	var n := precinct.size()
	var gates := 0
	var walls := 0
	for e in n:
		var a: Vector2 = precinct[e]
		var b: Vector2 = precinct[(e + 1) % n]
		var L := a.distance_to(b)
		var u := (b - a) / maxf(L, 0.01)
		var ry := atan2(u.x, u.y) + PI * 0.5
		var cross: Array = []
		for w: Dictionary in kept_ways:
			var p := _pts(w["pts"])
			for s in range(p.size() - 1):
				var x: Variant = Geometry2D.segment_intersects_segment(a, b, p[s], p[s + 1])
				if x is Vector2:
					cross.append((x as Vector2).distance_to(a))
		var seg := 25.4
		var cnt := int(floor(L / seg))
		var pad := (L - cnt * seg) * 0.5
		for q in cnt:
			var mid := pad + seg * (q + 0.5)
			var near_gate := false
			for c: float in cross:
				if absf(c - mid) < seg * 0.5 + 6.0:
					near_gate = true
			var p := a + u * mid
			if near_gate or _blocked_by_kept(p, 13.0, 3.5, ry):
				continue
			out_lots.append(_lot("islanders", "ie-wall", 0, "wall", p, ry, 25.4, 7.0, {"district": "precinct", "wall": true}))
			walls += 1
		for c: float in cross:
			out_lots.append(_lot("islanders", "ie-gate", 0, "civic", a + u * c, ry, 30.5, 9.0, {"district": "precinct", "gate": true}))
			gates += 1
	stats["precinct_walls"] = walls
	stats["precinct_gates"] = gates
	# the processional lane round the outside, closed; the lineages' compounds along it, facing the wall
	var ring := Geometry2D.offset_polygon(precinct, 14.0, Geometry2D.JOIN_ROUND)
	if ring.is_empty():
		return
	var lane: Array = Array(ring[0])
	lane.append(lane[0])
	_reserve(lane, MAIN_W * 0.5, [Z_FREE, Z_STRAND, Z_WEDGE])
	_way("processional", "main", MAIN_W, "processional lane", lane, true)
	var side := _side_away(lane, precinct_c)
	var placed := _row(lane, side, MAIN_W * 0.5 + 1.2, func(_i: int) -> String: return "east-rich", [Z_FREE], -1, "lineage", 7000, 3.0, 3)
	stats["lineage_compounds"] = placed


## does a footprint lie over a kept lot (not an avenue)?
func _blocked_by_kept(p: Vector2, hw: float, hd: float, ry: float) -> bool:
	for L: Dictionary in kept_lots:
		var q := Vector2(float(L["x"]), float(L["z"]))
		if q.distance_to(p) < (float(L["w"]) + float(L["d"])) * 0.5 + hw + hd:
			var a := _rect_poly(q, float(L["w"]) * 0.5, float(L["d"]) * 0.5, float(L.get("ry", 0.0)))
			var b := _rect_poly(p, hw, hd, ry)
			if not Geometry2D.intersect_polygons(a, b).is_empty():
				return true
	return false


func _rect_poly(c: Vector2, hw: float, hd: float, ry: float) -> PackedVector2Array:
	var ax := Vector2(cos(ry), -sin(ry)) * hw
	var az := Vector2(sin(ry), cos(ry)) * hd
	return PackedVector2Array([c - ax - az, c + ax - az, c + ax + az, c - ax + az])


## which side of a path (+1 or -1, along (u.y, -u.x)) faces away from a point
func _side_away(pts: Array, from: Vector2) -> float:
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[1]
	var u := (b - a).normalized()
	var nrm := Vector2(u.y, -u.x)
	var m := (a + b) * 0.5
	return 1.0 if (m + nrm * 5.0).distance_to(from) > m.distance_to(from) else -1.0


## which side of a path faces the sea (the lower ground)
func _side_sea(pts: Array) -> float:
	var s := 0.0
	for i in range(0, pts.size() - 1, maxi(1, pts.size() / 6)):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var u := (b - a).normalized()
		var nrm := Vector2(u.y, -u.x)
		var m := (a + b) * 0.5
		s += _gy_at(m - nrm * 20.0) - _gy_at(m + nrm * 20.0)
	return 1.0 if s > 0.0 else -1.0


## a point and the chord along a polyline by arc length
func _cum(pts: Array) -> PackedFloat32Array:
	var c := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		c.append(c[i - 1] + (pts[i] as Vector2).distance_to(pts[i - 1]))
	return c


func _at(pts: Array, cum: PackedFloat32Array, t: float) -> Vector2:
	t = clampf(t, 0.0, cum[cum.size() - 1])
	var i := cum.bsearch(t)
	if i <= 0:
		return pts[0]
	if i >= pts.size():
		return pts[pts.size() - 1]
	var f := (t - cum[i - 1]) / maxf(0.001, cum[i] - cum[i - 1])
	return (pts[i - 1] as Vector2).lerp(pts[i], f)


## where a lot of width w at arc length t stands, fronting the path on the chord it spans: [centre, ry]
func _front_at(pts: Array, cum: PackedFloat32Array, t: float, w: float, d: float, side: float, setback: float) -> Array:
	var a := _at(pts, cum, t)
	var b := _at(pts, cum, t + w)
	var u := (b - a).normalized()
	var nrm := Vector2(u.y, -u.x) * side
	# the path may bow out between the chord's ends: set back from its furthest point
	var bow := 0.0
	for f: float in [0.25, 0.5, 0.75]:
		bow = maxf(bow, (_at(pts, cum, t + w * f) - a).dot(nrm))
	return [(a + b) * 0.5 + nrm * (setback + bow + d * 0.5), atan2(-nrm.x, -nrm.y)]


const CROSS_W := 6.0
const CROSS_MAX := 48.0

## a lane out from a row's path at arc length t, on the row's side, through the ground the row will be built on; it stops
## where that ground ends (at another way, a wedge, the shore) or at CROSS_MAX
func _cross(pts: Array, cum: PackedFloat32Array, t: float, side: float, allow: Array, tag: String) -> void:
	var a := _at(pts, cum, t)
	var u := (_at(pts, cum, t + 1.0) - _at(pts, cum, t - 1.0)).normalized()
	var nrm := Vector2(u.y, -u.x) * side
	var s := 4.5
	while s < CROSS_MAX:
		var k := _k(a + nrm * (s + 1.5))
		if k < 0 or not (int(zone[k]) in allow):
			break
		s += 1.5
	if s < 18.0:
		return
	var b := a + nrm * s
	_reserve([a + nrm * 3.0, b], LANE_W * 0.5 + 0.6, allow)
	_way("cross.%s" % tag, "alley", LANE_W, "cross lane", [a, b])
	stats["cross_lanes"] = int(stats.get("cross_lanes", 0)) + 1


## a row of lots along one side of a path, each fronting it: pick(i) gives a def; returns how many were laid
## (cross_every > 0: after every so many compounds a gap, and a lane out through it behind the row: K4's audit found the row
## round the precinct walled the processional lane off from the wards behind it, walks of 1.2 km for 80 m)
func _row(pts: Array, side: float, setback: float, pick: Callable, allow: Array, ward_id: int, district: String, row_id: int, gap := 2.0, cross_every := 0) -> int:
	var placed := 0
	var cum := _cum(pts)
	var total := cum[cum.size() - 1]
	var t := 0.0
	var i := 0
	while t < total:
		var def: String = pick.call(i)
		var v := int(_h(row_id, i, 0, 61) * _variants(def)) % maxi(1, _variants(def))
		var sz := _comp_size(def, v)
		if t + sz.x > total:
			break
		var at := _front_at(pts, cum, t, sz.x, sz.y, side, setback)
		if _compound({"id": district, "i": ward_id}, at[0], at[1], def, v, allow, row_id, i):
			placed += 1
			t += sz.x + gap
			if cross_every > 0 and placed % cross_every == 0 and t + CROSS_W < total:
				_cross(pts, cum, t + CROSS_W * 0.5, side, allow, "%d.%d" % [row_id, placed])
				t += CROSS_W + gap
		else:
			t += 3.0
		i += 1
	return placed


## one compound: the house (ISMOD) with its strip of granary and cook house; true when laid
func _compound(W: Dictionary, p: Vector2, ry: float, def: String, v: int, allow: Array, ring: int, q: int) -> bool:
	var sz := _comp_size(def, v)
	var hw := sz.x * 0.5
	var hd := sz.y * 0.5
	var wid := int(W.get("i", -1))
	var cells := _rect_cells(p, hw, hd, ry)
	if not _rect_ok(cells, allow, wid if wid >= 0 and wid < 7000 else -1):
		_why(cells, allow, wid if wid >= 0 and wid < 7000 else -1)
		return false
	var lot: Dictionary = (ismod_lots[def] as Array)[v]
	var water := def.ends_with("-water")
	if not water and _drop(p, hw, hd, ry) > MAX_DROP:
		stats["refused_drop"] = int(stats.get("refused_drop", 0)) + 1
		return false
	for k: int in cells:
		zone[k] = Z_USED
	var ax := Vector2(cos(ry), -sin(ry))
	var az := Vector2(sin(ry), cos(ry))
	var side := -1.0 if _h(wid, ring, q, 41) < 0.5 else 1.0
	var cls := def.get_slice("-", 1)
	if not WEALTH.has(cls):
		cls = "poor"
	var cid := "%s.c%d.%d" % [str(W["id"]), ring, q]
	var hc := p
	if not water:
		hc = p - ax * side * STRIP_W * 0.5 + az * (hd - YARD_FRONT - float(lot["d"]) * 0.5)
	var house := _lot("ismod", "is-mod-" + def, v, cls, hc, ry, float(lot["w"]), float(lot["d"]),
		{"district": str(W["id"]), "compound": cid, "role": "dwelling", "wealth": WEALTH.get(cls, 0.25), "shore": water})
	out_lots.append(house)
	var C := {"id": cid, "ward": str(W["id"]), "def": def, "v": v, "x": snappedf(p.x, 0.01), "z": snappedf(p.y, 0.01),
		"ry": snappedf(ry, 0.0001), "w": snappedf(sz.x, 0.01), "d": snappedf(sz.y, 0.01), "house": house["id"], "lots": [house["id"]]}
	if not water:
		var sc := p + ax * side * (hw - YARD_SIDE - STRIP_W * 0.5)
		var g: Dictionary = OUTBUILD[0]
		var kh: Dictionary = OUTBUILD[1]
		var gl := _lot("islanders", str(g["key"]), 0, str(g["cls"]), sc - az * (hd - YARD_BACK - float(g["d"]) * 0.5), ry, float(g["w"]), float(g["d"]),
			{"district": str(W["id"]), "compound": cid, "outbuilding": true})
		var kl := _lot("islanders", str(kh["key"]), 0, str(kh["cls"]), sc + az * (hd - YARD_FRONT - float(kh["d"]) * 0.5 + 1.5), ry, float(kh["w"]), float(kh["d"]),
			{"district": str(W["id"]), "compound": cid, "outbuilding": true})
		out_lots.append(gl)
		out_lots.append(kl)
		(C["lots"] as Array).append_array([gl["id"], kl["id"]])
	C["front"] = _arr([p + az * hd])[0]
	compounds.append(C)
	return true


# ------------------------------------------------------------------------------------------------------- Izanitown
func _izanitown() -> void:
	var vern: Array = []
	for L_v: Variant in (laid_in.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L["key"]).begins_with("vern_") or str(L.get("district", "")) in ["izanitown", "izani"]:
			vern.append(L)
	vern.sort_custom(func(A: Dictionary, B: Dictionary) -> bool:
		return float(A["w"]) * float(A["d"]) > float(B["w"]) * float(B["d"]))
	var shore := _shore_line(IZANI_X[0], IZANI_X[1], STRAND_SET - 6.0)
	var streets := _runs(shore, [Z_FREE, Z_STRAND, Z_PATH])
	var placed := 0
	var left := vern.duplicate()
	var nst := 0
	for st: Array in streets:
		if st.size() < 4:
			continue
		_reserve(st, MAIN_W * 0.5, [Z_FREE, Z_STRAND])
		_way("iz.street.%d" % nst, "main", MAIN_W, "Izanitown", st)
		var land := -_side_sea(st)
		# the landward row, then a second row behind it on a back street
		placed += _izani_row(st, land, MAIN_W * 0.5 + 2.2, left)
		var back := _offset(st, land * 44.0)
		var back_runs := _runs(back, [Z_FREE, Z_STRAND])
		var nb := 0
		for bk: Array in back_runs:
			if bk.size() < 4:
				continue
			_reserve(bk, 2.25, [Z_FREE, Z_STRAND])
			_way("iz.back.%d.%d" % [nst, nb], "side", 4.5, "Izanitown", bk)
			placed += _izani_row(bk, land, 4.2, left)
			placed += _izani_row(bk, -land, 4.2, left)
			nb += 1
		# cross streets every 100 m, from the shore street inland to the nearest road
		var acc := 0.0
		for s in range(1, st.size()):
			acc += (st[s] as Vector2).distance_to(st[s - 1])
			if acc < 100.0:
				continue
			acc = 0.0
			var p: Vector2 = st[s]
			var q := _nearest_on(p, kept_ways, 140.0)
			if q != Vector2.INF and _clear(p, q, 2.0, 8.0):
				_reserve([p, q], 2.6, [Z_FREE, Z_STRAND])
				_way("iz.cross.%d.%d" % [nst, s], "side", 4.5, "Izanitown", [p, q])
		nst += 1
	# what will not go on the streets fronts the coast road
	for w: Dictionary in kept_ways:
		if left.is_empty():
			break
		var p := _pts(w["pts"])
		var keep: Array = []
		for q: Vector2 in p:
			if q.x >= IZANI_X[0] and q.x <= IZANI_X[1]:
				keep.append(q)
		if keep.size() >= 2:
			var sea := _side_sea(keep)
			placed += _izani_row(keep, sea, float(w.get("w", 10.0)) * 0.5 + 2.0, left)
			placed += _izani_row(keep, -sea, float(w.get("w", 10.0)) * 0.5 + 2.0, left)
	stats["izani_lots"] = vern.size()
	stats["izani_placed"] = placed
	stats["izani_unplaced"] = left.size()


## Izanitown's lots along one side of a street, the largest that fits first, each at its own size, facing the street
func _izani_row(pts: Array, side: float, setback: float, left: Array) -> int:
	var placed := 0
	var cum := _cum(pts)
	var total := cum[cum.size() - 1]
	var t := 0.0
	while t < total and not left.is_empty():
		var done := false
		for li in left.size():
			var M: Dictionary = left[li]
			var w := float(M["w"])
			var d := float(M["d"])
			if t + w > total:
				continue
			var at := _front_at(pts, cum, t, w, d, side, setback)
			var p: Vector2 = at[0]
			var ry: float = at[1]
			var cells := _rect_cells(p, w * 0.5 + 1.0, d * 0.5 + 1.0, ry)
			if _rect_ok(cells, [Z_FREE, Z_STRAND]) and _drop(p, w * 0.5, d * 0.5, ry) < MAX_DROP:
				for k: int in cells:
					zone[k] = Z_USED
				var N: Dictionary = M.duplicate()
				N["x"] = snappedf(p.x, 0.01)
				N["z"] = snappedf(p.y, 0.01)
				N["ry"] = snappedf(ry, 0.0001)
				N.erase("y")
				N.erase("terrace")
				N["district"] = "izanitown"
				out_lots.append(N)
				left.remove_at(li)
				t += w + 2.0
				placed += 1
				done = true
				break
		if not done:
			t += 3.0
	return placed


# ------------------------------------------------------------------------------------------------------- the strand
## the shore (the 0 m line, scanned up each column from the sea), smoothed, set back inland
func _shore_line(xa: float, xb: float, setback: float) -> Array:
	var raw: Array = []
	var x := xa
	while x <= xb:
		var i := clampi(_ci(x), 0, nx - 1)
		var found := false
		for jj in range(nz - 1, -1, -1):
			if hgt[_idx(i, jj)] >= 0.0:
				raw.append(Vector2(x, _cell_c(i, jj).y + CELL * 0.5))
				found = true
				break
		if not found:
			raw.append(Vector2.INF)
		x += 10.0
	var sm: Array = []
	for k in raw.size():
		var acc := Vector2.ZERO
		var n := 0
		for d in range(-3, 4):
			var q: Vector2 = raw[clampi(k + d, 0, raw.size() - 1)]
			if q != Vector2.INF:
				acc += q
				n += 1
		sm.append(acc / float(n) if n > 0 else Vector2.INF)
	var out: Array = []
	for k in sm.size():
		var a: Vector2 = sm[maxi(0, k - 1)]
		var b: Vector2 = sm[mini(sm.size() - 1, k + 1)]
		var q: Vector2 = sm[k]
		if q == Vector2.INF or a == Vector2.INF or b == Vector2.INF:
			out.append(Vector2.INF)
			continue
		var u := (b - a).normalized()
		var nrm := Vector2(u.y, -u.x)
		if _gy_at(q + nrm * 15.0) < _gy_at(q - nrm * 15.0):
			nrm = -nrm
		out.append(q + nrm * setback)
	return out


## the runs of a polyline whose every point lies on the zones given (INF breaks a run)
func _runs(pts: Array, allow: Array, min_len := 50.0) -> Array:
	var runs: Array = []
	var cur: Array = []
	for p: Vector2 in pts:
		if p != Vector2.INF and _zone_at(p) in allow:
			cur.append(p)
		else:
			if cur.size() >= 2:
				runs.append(cur)
			cur = []
	if cur.size() >= 2:
		runs.append(cur)
	var out: Array = []
	for r: Array in runs:
		var L := 0.0
		for i in range(1, r.size()):
			L += (r[i] as Vector2).distance_to(r[i - 1])
		if L >= min_len:
			out.append(r)
	return out


func _offset(pts: Array, d: float) -> Array:
	var out: Array = []
	for k in pts.size():
		var a: Vector2 = pts[maxi(0, k - 1)]
		var b: Vector2 = pts[mini(pts.size() - 1, k + 1)]
		var u := (b - a).normalized()
		out.append((pts[k] as Vector2) + Vector2(u.y, -u.x) * d)
	return out


func _nearest_on(p: Vector2, ways: Array, reach: float) -> Vector2:
	var best := Vector2.INF
	var bd := reach
	for w: Dictionary in ways:
		var q := _pts(w["pts"])
		for s in range(q.size() - 1):
			var c := Geometry2D.get_closest_point_to_segment(p, q[s], q[s + 1])
			var d := c.distance_to(p)
			if d < bd and d > 0.5:
				bd = d
				best = c
	return best


func _strand() -> void:
	var line := _shore_line(x0, x0 + nx * CELL, STRAND_SET)
	var runs := _runs(line, [Z_FREE, Z_STRAND])
	var land_n := 0
	var water_n := 0
	var nr := 0
	for r: Array in runs:
		_reserve(r, 2.0, [Z_FREE, Z_STRAND])
		_way("strand.%d" % nr, "side", 4.0, "strand", r)
		var sea := _side_sea(r)
		var rid := nr
		land_n += _row(r, -sea, 3.2, func(i: int) -> String:
			return "west-middle" if _h(rid, i, 0, 71) < 0.35 else "west-poor", [Z_FREE, Z_STRAND], -1, "strand", 8000 + nr, 2.5)
		nr += 1
	var walk := _shore_line(x0, x0 + nx * CELL, 1.5)
	var nb := 0
	for r: Array in _runs(walk, [Z_FREE, Z_STRAND, Z_PATH], 40.0):
		var sea := _side_sea(r)
		var n := _row(r, sea, 3.0, func(_i: int) -> String: return "west-poor-water", [Z_STRAND], -1, "strand", 8500 + nb, 3.0)
		if n >= 2:
			_reserve(r, 1.5, [Z_FREE, Z_STRAND])
			_way("boardwalk.%d" % nb, "alley", 3.0, "boardwalk", r)
			water_n += n
		nb += 1
	stats["strand_paths"] = nr
	stats["strand_compounds"] = land_n
	stats["strand_water_houses"] = water_n


# ------------------------------------------------------------------------------------------------------- the wedges
func _wedges() -> void:
	var u := Vector2(0.9, -0.43)
	var by_strip := {}
	for j in nz:
		for i in nx:
			var k := _idx(i, j)
			if zone[k] != Z_FREE:
				continue
			var p := _cell_c(i, j)
			var s := p.dot(u) + 140.0
			if fposmod(s, WEDGE_PERIOD) < WEDGE_WIDTH:
				zone[k] = Z_WEDGE
				# a strip is cut into plots of WEDGE_PLOT m along it (a ward's garden is the plots nearest its natara);
				# the cells go in an Array: appending to a PackedVector2Array held in a Dictionary appends to a copy
				var sid := int(floor(s / WEDGE_PERIOD))
				var key := Vector2i(sid, int(floor(p.dot(Vector2(-u.y, u.x)) / WEDGE_PLOT)))
				if not by_strip.has(key):
					by_strip[key] = []
				(by_strip[key] as Array).append(p)
	var strips := {}
	for key: Vector2i in by_strip:
		var cells: Array = by_strip[key]
		if cells.size() < 40:
			continue                       # a scrap (under 360 m2) is left as ground
		var hull := Geometry2D.convex_hull(PackedVector2Array(cells))
		if hull.size() >= 4:
			out_greens.append({"id": "wedge.%d.%d" % [key.x, key.y], "kind": "park", "district": "garden", "garden": true,
				"area": snappedf(float(cells.size()) * CELL * CELL, 1.0), "poly": _arr(Array(hull).slice(0, -1))})
			strips[key.x] = true
	stats["wedges"] = strips.size()
	stats["wedge_plots"] = out_greens.filter(func(g: Dictionary) -> bool: return bool(g.get("garden", false))).size()


# ------------------------------------------------------------------------------------------------------- the wards
func _wards() -> void:
	var seeds: Array = []
	var row := 0
	var dz := WARD_SPACING * 0.866
	var z := z0
	while z < z0 + nz * CELL:
		var x := x0 + (WARD_SPACING * 0.5 if row % 2 == 1 else 0.0)
		var col := 0
		while x < x0 + nx * CELL:
			var c := Vector2(x + (_h(row, col, 0, 11) - 0.5) * WARD_SPACING * 0.3, z + (_h(row, col, 0, 12) - 0.5) * WARD_SPACING * 0.3)
			var ok := 0
			var tot := 0
			for a in 12:
				for rr: float in [0.0, 20.0, 40.0]:
					tot += 1
					if _zone_at(c + Vector2(cos(a * TAU / 12.0), sin(a * TAU / 12.0)) * rr) == Z_FREE:
						ok += 1
			if float(ok) / float(tot) > 0.75:
				seeds.append(c)
			x += WARD_SPACING
			col += 1
		z += dz
		row += 1
	# the wards from the town's heart outward, only as many as the town's compounds fill: the ground beyond stays gardens and
	# bush, not a thin scatter (K4: at 190 m apart over the whole build area a ward held 13 compounds, 31 m apart)
	var heart: Vector2 = precinct_c
	if precinct.is_empty():
		var cc: Array = laid_in.get("centre", [0.0, 0.0])
		heart = Vector2(float(cc[0]), float(cc[1]))
	seeds.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(heart) < b.distance_to(heart))
	var n_keep := mini(seeds.size(), int(ceil(float(TOWN_COMPOUNDS - compounds.size()) / WARD_YIELD)))
	stats["ward_seeds_all"] = seeds.size()
	seeds = seeds.slice(0, n_keep)
	for j in nz:
		for i in nx:
			var k := _idx(i, j)
			if zone[k] != Z_FREE:
				continue
			var p := _cell_c(i, j)
			var best := -1
			var bd := WARD_RMAX
			for si in seeds.size():
				var dd := p.distance_to(seeds[si])
				if dd < bd:
					bd = dd
					best = si
			owner[k] = best
	for si in seeds.size():
		var c: Vector2 = seeds[si]
		var rank := 1 + int(_h(si, 0, 0, 21) * 3.0)
		var rn := 10.0 + rank * 2.0
		wards.append({"id": "ward.%d" % si, "i": si, "c": c, "rank": rank, "rn": rn, "lane0": rn + LANE_W * 0.5})
		for k: int in _rect_cells(c, rn + LANE_W, rn + LANE_W, 0.0):
			if _cell_c(k % nx, k / nx).distance_to(c) <= rn + LANE_W and zone[k] == Z_FREE:
				zone[k] = Z_PATH
		out_greens.append({"id": "natara.%d" % si, "kind": "plaza", "district": "ward.%d" % si, "poly": _arr(_circle(c, rn).slice(0, -1))})
		out_lots.append(_lot("islanders", "ip-monument", 0, "shrine", c, _h(si, 0, 0, 22) * TAU, 9.0, 9.0, {"district": "ward.%d" % si, "natara": true}))
		_way("lane.%d.0" % si, "alley", LANE_W, "ward lane", _circle(c, rn + LANE_W * 0.5), true)
	stats["ward_seeds"] = seeds.size()
	_links()
	for W: Dictionary in wards:
		_ward_rings(W)


## the links: natara to natara between neighbours, and each group of wards to the nearest road, reserved before any
## compound so the rings leave them open
func _links() -> void:
	var parent: Array = []
	for i in wards.size() + 1:
		parent.append(i)
	var find := func(a: int) -> int:
		while parent[a] != a:
			a = parent[a]
		return a
	var road := wards.size()
	var nlinks := 0
	var pairs: Array = []
	for wi in wards.size():
		for wj in range(wi + 1, wards.size()):
			var d := (wards[wi]["c"] as Vector2).distance_to(wards[wj]["c"])
			if d < WARD_SPACING * 1.45:
				pairs.append([d, wi, wj])
	pairs.sort()
	var deg := {}
	for e: Array in pairs:
		var wi := int(e[1])
		var wj := int(e[2])
		if int(deg.get(wi, 0)) >= 4 or int(deg.get(wj, 0)) >= 4:
			continue
		var A: Dictionary = wards[wi]
		var B: Dictionary = wards[wj]
		var ca: Vector2 = A["c"]
		var cb: Vector2 = B["c"]
		var u := (cb - ca).normalized()
		var pa := ca + u * float(A["lane0"])
		var pb := cb - u * float(B["lane0"])
		if not _clear(pa, pb):
			continue
		_reserve([pa, pb], LINK_W * 0.5, [Z_FREE, Z_WEDGE, Z_RING, Z_STRAND])
		_way("link.%d-%d" % [wi, wj], "side", LINK_W, "ward path", [pa, pb])
		(A.get_or_add("dirs", []) as Array).append(u.angle())
		(B.get_or_add("dirs", []) as Array).append((-u).angle())
		deg[wi] = int(deg.get(wi, 0)) + 1
		deg[wj] = int(deg.get(wj, 0)) + 1
		parent[find.call(wi)] = find.call(wj)
		nlinks += 1
	# a ward still joined by fewer than two links tries a bent path (one bend, either side) to the neighbours it could not
	# reach straight (K4's audit: ward 2, joined west only, sent its east side 1.3 km round)
	for e2: Array in pairs:
		var wi2 := int(e2[1])
		var wj2 := int(e2[2])
		if mini(int(deg.get(wi2, 0)), int(deg.get(wj2, 0))) >= 2 or maxi(int(deg.get(wi2, 0)), int(deg.get(wj2, 0))) >= 4:
			continue
		var A2: Dictionary = wards[wi2]
		var B2: Dictionary = wards[wj2]
		var ca2: Vector2 = A2["c"]
		var cb2: Vector2 = B2["c"]
		if (A2.get("dirs", []) as Array).any(func(a0: float) -> bool: return absf(angle_difference(a0, (cb2 - ca2).angle())) < 0.5):
			continue                     # (already joined that way)
		var u2 := (cb2 - ca2).normalized()
		var nrm2 := Vector2(-u2.y, u2.x)
		for k2: float in [45.0, -45.0, 90.0, -90.0]:
			var m := (ca2 + cb2) * 0.5 + nrm2 * k2
			var ua := (m - ca2).normalized()
			var ub := (m - cb2).normalized()
			var pa2 := ca2 + ua * float(A2["lane0"])
			var pb2 := cb2 + ub * float(B2["lane0"])
			if not (_clear(pa2, m) and _clear(m, pb2)):
				continue
			_reserve([pa2, m, pb2], LINK_W * 0.5, [Z_FREE, Z_WEDGE, Z_RING, Z_STRAND])
			_way("link.%d-%d" % [wi2, wj2], "side", LINK_W, "ward path", [pa2, m, pb2])
			(A2.get_or_add("dirs", []) as Array).append(ua.angle())
			(B2.get_or_add("dirs", []) as Array).append(ub.angle())
			deg[wi2] = int(deg.get(wi2, 0)) + 1
			deg[wj2] = int(deg.get(wj2, 0)) + 1
			parent[find.call(wi2)] = find.call(wj2)
			nlinks += 1
			stats["links_bent"] = int(stats.get("links_bent", 0)) + 1
			break
	var targets: Array = kept_ways.duplicate()
	for w: Dictionary in out_ways:
		if str(w["tag"]) in ["Izanitown", "strand", "processional lane"]:
			targets.append(w)
	var nroad := 0
	# each ward within reach gets its own road link when it is short; each group at least one
	var by_d: Array = []
	for wi in wards.size():
		var ca: Vector2 = wards[wi]["c"]
		var q := _nearest_on(ca, targets, 300.0)
		if q != Vector2.INF:
			by_d.append([q.distance_to(ca), wi, q])
	by_d.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for e: Array in by_d:
		var wi := int(e[1])
		var q: Vector2 = e[2]
		var W: Dictionary = wards[wi]
		var ca: Vector2 = W["c"]
		if find.call(wi) == find.call(road) and float(e[0]) > 90.0:
			continue
		var u := (q - ca).normalized()
		var pa := ca + u * float(W["lane0"])
		if not _clear(pa, q, 0.0, 6.0):
			continue
		_reserve([pa, q], LINK_W * 0.5, [Z_FREE, Z_WEDGE, Z_RING, Z_STRAND])
		_way("link.%d-road" % wi, "side", LINK_W, "ward path", [pa, q])
		(W.get_or_add("dirs", []) as Array).append(u.angle())
		parent[find.call(wi)] = find.call(road)
		nroad += 1
	var orphans := 0
	for wi in wards.size():
		if find.call(wi) != find.call(road):
			orphans += 1
	stats["links"] = nlinks
	stats["links_to_roads"] = nroad
	stats["wards_unlinked"] = orphans


## a ward's rings: spokes where it has fewer than three links, a lane between rings, compounds facing in
func _ward_rings(W: Dictionary) -> void:
	var c: Vector2 = W["c"]
	var si := int(W["i"])
	var rank := int(W["rank"])
	var defs := ["east-rich" if rank >= 3 else "east-middle", "east-middle", "east-poor", "east-poor"]
	var lanes: Array = [float(W["lane0"])]
	var rs: Array = []
	for k in defs.size():
		var M := _max_size(defs[k])
		var D := M.y
		var R := float(lanes[k]) + LANE_W * 0.5 + 1.2 + D * 0.5
		var nxt := Vector2(R + D * 0.5, M.x * 0.5).length() + 1.2 + LANE_W * 0.5
		if nxt > WARD_RMAX:
			break
		rs.append(R)
		lanes.append(nxt)
	var rmax := float(lanes[lanes.size() - 1])
	# spokes: links already run out; add spokes to make at least three ways out, as far apart as can be
	var dirs: Array = W.get("dirs", [])
	var a0 := _h(si, 0, 0, 23) * TAU
	var spokes: Array = []
	var want := maxi(0, 3 - dirs.size())
	var tries := 0
	while spokes.size() < want and tries < 12:
		var a := a0 + TAU * float(tries) / 12.0 * 5.0
		tries += 1
		var far := true
		for d: float in dirs + spokes:
			if absf(angle_difference(a, d)) < 0.9:
				far = false
		if far:
			spokes.append(a)
	var ns := 0
	for a: float in spokes:
		var u := Vector2(cos(a), sin(a))
		var pa := c + u * float(W["lane0"])
		# clip the spoke to where the ward's own ground runs
		var t := float(W["lane0"])
		while t < rmax:
			var k := _k(c + u * (t + 3.0))
			if k < 0 or not (int(zone[k]) in [Z_FREE, Z_PATH]) or (zone[k] == Z_FREE and owner[k] != si):
				break
			t += 3.0
		if t - float(W["lane0"]) < 20.0:
			continue
		var pb := c + u * t
		_reserve([pa, pb], LANE_W * 0.5, [Z_FREE], si)
		_way("spoke.%d.%d" % [si, ns], "alley", LANE_W, "ward lane", [pa, pb])
		ns += 1
	# the lanes between rings: arcs over the ward's own ground
	for k in range(1, lanes.size()):
		_reserve(_circle(c, float(lanes[k]), 3.0), LANE_W * 0.5, [Z_FREE], si)
	var n_comp := 0
	for k in rs.size():
		var def: String = defs[k]
		var mx := _max_size(def)
		var R: float = rs[k]
		# (spaced at the inner edge: straight-sided compounds on a circle touch at their inner corners first; counted at the
		# centre line every other one overlapped its neighbour and was refused, K4)
		var a0r := _h(si, k, 0, 31) * TAU
		# packed in turn round the ring: a refused place (a link or spoke across it, a kept lot, the slope) steps on a
		# fifth of a place and tries again, so a way crossing the ring costs one compound, not the slot's neighbours too
		# each compound takes its own variant's width round the ring (the class's widest left most places half empty)
		var ri := maxf(1.0, R - mx.y * 0.5)
		var edge := a0r
		var q := 0
		while true:
			var v := int(_h(si, k, q, 42) * _variants(def)) % maxi(1, _variants(def))
			var th := 2.0 * atan((_comp_size(def, v).x * 0.5 + 0.75) / ri)
			if edge + th > a0r + TAU + 1e-4:
				break
			var a := edge + th * 0.5
			var p := c + Vector2(cos(a), sin(a)) * R
			var ry := atan2(c.x - p.x, c.y - p.y)
			var before: Dictionary = stats.duplicate()
			stats["ring_try"] = int(stats.get("ring_try", 0)) + 1
			if _compound(W, p, ry, def, v, [Z_FREE], k, q):
				n_comp += 1
				edge += th
			else:
				for sk: String in stats.keys():
					if sk.begins_with("refused") and int(stats[sk]) > int(before.get(sk, 0)):
						stats["ring_" + sk] = int(stats.get("ring_" + sk, 0)) + 1
				edge += th * 0.2
			q += 1
	W["rings"] = rs.size()
	W["compounds"] = n_comp
	for k in range(1, lanes.size()):
		var circ := _circle(c, float(lanes[k]), 3.0)
		var arcs := _arc_runs(circ, si)
		var na := 0
		for arc: Array in arcs:
			var closed := arcs.size() == 1 and arc.size() >= circ.size()
			_way("lane.%d.%d.%d" % [si, k, na], "alley", LANE_W, "ward lane", arc, closed)
			na += 1


## the runs of a ring's points that lie on the ward's reserved path cells (wrapping round the start)
func _arc_runs(circ: Array, si: int) -> Array:
	var on: Array = []
	for p: Vector2 in circ:
		var k := _k(p)
		on.append(k >= 0 and zone[k] == Z_PATH and (owner[k] == si or owner[k] == -1))
	var n := circ.size() - 1
	var all_on := true
	for i in n:
		if not on[i]:
			all_on = false
	if all_on:
		return [circ]
	var start := 0
	for i in n:
		if not on[i]:
			start = i
			break
	var runs: Array = []
	var cur: Array = []
	for s in range(1, n + 1):
		var i := (start + s) % n
		if on[i]:
			cur.append(circ[i])
		else:
			if cur.size() >= 3:
				runs.append(cur)
			cur = []
	if cur.size() >= 3:
		runs.append(cur)
	return runs


# ------------------------------------------------------------------------------------------------- fill and prune
## compounds fronting every path that crosses open ground (links, spokes, the strand, the coast and trade roads), on
## both sides, on the ground the rings left; each goes to the nearest ward
func _fill() -> void:
	var placed := 0
	var rid := 9000
	var src: Array = []
	for w: Dictionary in kept_ways:
		src.append(w)
	for w: Dictionary in out_ways:
		# (and a ward's lanes: compounds facing out from its outer lane take the ground between the wards' discs, K4)
		if str(w["tag"]) in ["ward path", "strand", "processional lane"] or str(w["id"]).begins_with("spoke.") \
				or (str(w["id"]).begins_with("lane.") and str(w["id"]).get_slice(".", 2) != "0"):
			src.append(w)
	for w: Dictionary in src:
		var pts := _pts(w["pts"])
		if pts.size() < 2:
			continue
		var hw := float(w.get("w", 4.0)) * 0.5
		for side: float in [1.0, -1.0]:
			rid += 1
			var r0 := rid
			placed += _row(pts, side, hw + 1.2, func(i: int) -> String:
				var x := _h(r0, i, 0, 81)
				return "east-rich" if x < 0.08 else ("east-middle" if x < 0.5 else "east-poor"), [Z_FREE, Z_WEDGE], -1, "fill", rid, 2.0, 4)
	# each filled compound takes the nearest ward's name
	for C: Dictionary in compounds:
		if str(C["ward"]) != "fill":
			continue
		var p := Vector2(float(C["x"]), float(C["z"]))
		var best := "ward.none"
		var bd := INF
		for W: Dictionary in wards:
			var d := p.distance_to(W["c"])
			if d < bd:
				bd = d
				best = str(W["id"])
		C["ward"] = best
	var ids := {}
	for C: Dictionary in compounds:
		for id: Variant in (C["lots"] as Array):
			ids[str(id)] = str(C["ward"])
	for L: Dictionary in out_lots:
		if str(L.get("district", "")) == "fill" and ids.has(str(L["id"])):
			L["district"] = ids[str(L["id"])]
	stats["fill_compounds"] = placed


## a ring's lane that no compound fronts is dropped: a lane leads to doors or it is not laid
func _prune_lanes() -> void:
	var fronts: Array = []
	for C: Dictionary in compounds:
		fronts.append(Vector2(float((C["front"] as Array)[0]), float((C["front"] as Array)[1])))
	var keep: Array = []
	var gone := 0
	for w: Dictionary in out_ways:
		var id := str(w["id"])
		if not (id.begins_with("lane.") and id.count(".") == 3):
			keep.append(w)
			continue
		var segs := _segs([w])
		var served := false
		for f: Vector2 in fronts:
			for sg: Array in segs:
				if Geometry2D.get_closest_point_to_segment(f, sg[0], sg[1]).distance_to(f) < LANE_W + 3.5:
					served = true
					break
			if served:
				break
		if served:
			keep.append(w)
		else:
			gone += 1
	out_ways = keep
	stats["lanes_pruned"] = gone


# ------------------------------------------------------------------------------------------------- closing the ends
## every open end of a new path not on another path: joined to the nearest path within reach, or trimmed back
func _close_ends() -> void:
	var joined := 0
	var trimmed := 0
	var dropped := 0
	for _pass in 3:
		var all_ways: Array = kept_ways + out_ways
		var segs := _segs(all_ways)
		var keep: Array = []
		for w: Dictionary in out_ways:
			if bool(w.get("closed", false)) or str(w["tag"]) == "door":
				keep.append(w)
				continue
			var p := _pts(w["pts"])
			for end in 2:
				if p.size() < 2:
					break
				var e: Vector2 = p[0] if end == 0 else p[p.size() - 1]
				if _touches(e, segs, str(w["id"])) or _zone_at(e) == Z_OUT:
					continue
				var q := _nearest_on_except(e, all_ways, str(w["id"]), 70.0)
				if q != Vector2.INF and _clear(e, q, 1.0, 1.0):
					if end == 0:
						p.push_front(q)
					else:
						p.append(q)
					joined += 1
				else:
					# trim back along the way until its end touches another path
					var cut := false
					while p.size() > 2:
						if end == 0:
							p.pop_front()
						else:
							p.pop_back()
						var e2: Vector2 = p[0] if end == 0 else p[p.size() - 1]
						if _touches(e2, segs, str(w["id"])):
							cut = true
							break
					trimmed += 1
					if not cut:
						p = []
			if p.size() >= 2:
				w["pts"] = _arr(p)
				keep.append(w)
			else:
				dropped += 1
		out_ways = keep
	var segs2 := _segs(kept_ways + out_ways)
	var inner: PackedVector2Array = Geometry2D.offset_polygon(build_poly, -30.0)[0]
	for w: Dictionary in kept_ways:
		var p := _pts(w["pts"])
		for end in 2:
			var e: Vector2 = p[0] if end == 0 else p[p.size() - 1]
			if _touches(e, segs2, str(w["id"])) or not Geometry2D.is_point_in_polygon(e, inner):
				continue
			var q := _nearest_on_except(e, kept_ways + out_ways, str(w["id"]), 160.0)
			if q != Vector2.INF:
				_way("join.%s.%d" % [str(w["id"]), end], "side", LINK_W, "ward path", [e, q])
				joined += 1
	stats["ends_joined"] = joined
	stats["ends_trimmed"] = trimmed
	stats["ways_dropped"] = dropped


func _segs(ways: Array) -> Array:
	var segs: Array = []
	for w: Dictionary in ways:
		var p := _pts(w["pts"])
		for s in range(p.size() - 1):
			segs.append([p[s], p[s + 1], str(w["id"])])
	return segs


func _touches(e: Vector2, segs: Array, self_id: String) -> bool:
	for sg: Array in segs:
		if sg[2] == self_id:
			continue
		if Geometry2D.get_closest_point_to_segment(e, sg[0], sg[1]).distance_to(e) < 3.0:
			return true
	return false


func _nearest_on_except(p: Vector2, ways: Array, self_id: String, reach: float) -> Vector2:
	var others: Array = []
	for w: Dictionary in ways:
		if str(w["id"]) != self_id:
			others.append(w)
	return _nearest_on(p, others, reach)


## a kept building with no path within 25 m of its front gets a spur from its door to the nearest path
func _door_spurs() -> void:
	var n := 0
	var lone := 0
	var all_ways: Array = kept_ways + out_ways
	var markets: Array = []
	for nm: String in ["market 1", "market 2"]:
		var m := _district(nm)
		if not m.is_empty():
			markets.append(m)
	for L: Dictionary in kept_lots:
		var in_market := false
		for m: PackedVector2Array in markets:
			if Geometry2D.is_point_in_polygon(Vector2(float(L["x"]), float(L["z"])), m):
				in_market = true
		if in_market:
			continue      # a stall on the market's open ground: the plaza is its way in
		var ry := float(L.get("ry", 0.0))
		var az := Vector2(sin(ry), cos(ry))
		var door := Vector2(float(L["x"]), float(L["z"])) + az * (float(L["d"]) * 0.5 + 1.0)
		if _nearest_on(door, all_ways, 25.0) != Vector2.INF:
			continue
		var q := _nearest_on(door, all_ways, 160.0)
		if q != Vector2.INF and _clear_spur(door, q, L):
			_reserve([door, q], 1.6, [Z_FREE, Z_WEDGE, Z_STRAND, Z_RING])
			_way("door.%s" % str(L["id"]), "spur", 3.0, "door", [door, q])
			n += 1
		else:
			lone += 1
	stats["door_spurs"] = n
	stats["kept_unreached"] = lone


func _clear_spur(a: Vector2, b: Vector2, own: Dictionary) -> bool:
	var L := a.distance_to(b)
	var n := maxi(2, int(ceil(L / 2.0)))
	for s in range(1, n):
		var p := a.lerp(b, float(s) / float(n))
		var z := _zone_at(p)
		if z in [Z_OUT, Z_USED, Z_PRECINCT]:
			return false
		if z == Z_BLOCK:
			for K: Dictionary in kept_lots:
				if K == own:
					continue
				var q := Vector2(float(K["x"]), float(K["z"]))
				if q.distance_to(p) > (float(K["w"]) + float(K["d"])):
					continue
				if Geometry2D.is_point_in_polygon(p, _rect_poly(q, float(K["w"]) * 0.5, float(K["d"]) * 0.5, float(K.get("ry", 0.0)))):
					return false
	return true


## shortcuts between neighbouring ways (the K4 audit: two compounds 50 m apart in adjacent wards were 1.4 km apart by the
## paths, the wards joined only natara to natara): where a point of one way is within SHORT_M of another way, over ground no
## compound or kept lot stands on, a footpath joins them; the shortest first, at most SHORT_PAIR between two ways, none
## within SHORT_GAP of another
const SHORT_M := 28.0
const SHORT_PAIR := 2
const SHORT_GAP := 50.0

func _shortcuts() -> void:
	var all: Array = kept_ways + out_ways
	var grid := {}
	var pts: Array = []                   # [Vector2, way index]
	for wi in all.size():
		var P := _pts((all[wi] as Dictionary)["pts"])
		for j in P.size() - 1:
			var a: Vector2 = P[j]
			var b: Vector2 = P[j + 1]
			var n := maxi(1, int(ceil(a.distance_to(b) / 8.0)))
			for s in range(n):
				var q := a.lerp(b, float(s) / float(n))
				var k := Vector2i(int(floor(q.x / SHORT_M)), int(floor(q.y / SHORT_M)))
				if not grid.has(k):
					grid[k] = []
				(grid[k] as Array).append(pts.size())
				pts.append([q, wi])
	var cand: Array = []
	for i in pts.size():
		var p: Vector2 = pts[i][0]
		var wa: int = pts[i][1]
		var k0 := Vector2i(int(floor(p.x / SHORT_M)), int(floor(p.y / SHORT_M)))
		var best := -1
		var bd := SHORT_M
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for jv: Variant in grid.get(k0 + Vector2i(dx, dz), []):
					var j: int = jv
					if int(pts[j][1]) <= wa:
						continue                  # (each pair of ways once, from the lower index)
					var d: float = p.distance_to(pts[j][0])
					if d < bd and d > 3.0:
						bd = d
						best = j
		if best >= 0:
			cand.append([bd, i, best])
	cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var pair_n := {}
	var placed: Array = []
	var n_short := 0
	for c: Array in cand:
		var a2: Vector2 = pts[int(c[1])][0]
		var b2: Vector2 = pts[int(c[2])][0]
		var key := "%d|%d" % [int(pts[int(c[1])][1]), int(pts[int(c[2])][1])]
		if int(pair_n.get(key, 0)) >= SHORT_PAIR:
			continue
		var near := false
		for q2: Vector2 in placed:
			if q2.distance_to(a2) < SHORT_GAP or q2.distance_to(b2) < SHORT_GAP:
				near = true
				break
		if near or not _clear(a2, b2, 1.5, 1.5) or absf(_gy_at(a2) - _gy_at(b2)) > float(c[0]) * 0.5:
			continue
		_way("short.%d" % n_short, "alley", 2.5, "shortcut", [a2, b2])
		pair_n[key] = int(pair_n.get(key, 0)) + 1
		placed.append(a2)
		placed.append(b2)
		n_short += 1
	stats["shortcuts"] = n_short


## a compound with no path at its front is dropped, its lots with it
func _drop_unreached() -> void:
	var segs := _segs(kept_ways + out_ways)
	var gone := {}
	var keep: Array = []
	for C: Dictionary in compounds:
		var f := Vector2(float((C["front"] as Array)[0]), float((C["front"] as Array)[1]))
		var ok := false
		for sg: Array in segs:
			if Geometry2D.get_closest_point_to_segment(f, sg[0], sg[1]).distance_to(f) < LANE_W + 3.5:
				ok = true
				break
		if ok:
			keep.append(C)
		else:
			for id: Variant in (C["lots"] as Array):
				gone[str(id)] = true
	stats["compounds_unreached"] = compounds.size() - keep.size()
	compounds = keep
	out_lots = out_lots.filter(func(L: Dictionary) -> bool: return not gone.has(str(L["id"])))


## every lot this plan laid or moved stands as core/city seats one: its base at the highest ground under it +0.05, the
## town's footing (isles/is_town.gd build_footings) down to the lowest; a house on piles over the shallows at the sea's
## level; the wall's pieces as the town steps them (no y: on their lowest ground)
func _seat() -> void:
	for L: Dictionary in out_lots:
		var moved := str(L["id"]).begins_with("kw.") or str(L.get("district", "")) == "izanitown"
		if not moved or str(L.get("cls", "")) == "wall":
			continue
		if bool(L.get("shore", false)):
			L["y"] = 0.0
			continue
		var ry := float(L.get("ry", 0.0))
		var ax := Vector2(cos(ry), -sin(ry))
		var az := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var hi := -INF
		for iu in 3:
			for iv in 3:
				hi = maxf(hi, _gy_at(c + ax * (iu * 0.5 - 0.5) * float(L["w"]) + az * (iv * 0.5 - 0.5) * float(L["d"])))
		L["y"] = snappedf(hi + 0.05, 0.01)


# ------------------------------------------------------------------------------------- checks (the proposal's targets)
## dead ends (an open end on no other path, not at the town's edge or a door), path per building, ground under roofs
func audit(laid2: Dictionary) -> Dictionary:
	var ways: Array = laid2.get("ways", [])
	var segs := _segs(ways)
	var inner: PackedVector2Array = Geometry2D.offset_polygon(build_poly, -30.0)[0]
	var ends := 0
	var dead := 0
	var dead_ids: Array = []
	for w: Dictionary in ways:
		if bool(w.get("closed", false)):
			continue
		var p := _pts(w["pts"])
		for end in 2:
			if str(w.get("tag", "")) == "door" and end == 0:
				continue
			var e: Vector2 = p[0] if end == 0 else p[p.size() - 1]
			ends += 1
			if _touches(e, segs, str(w["id"])):
				continue
			if not Geometry2D.is_point_in_polygon(e, inner):
				continue
			dead += 1
			dead_ids.append("%s@%d,%d" % [str(w["id"]), int(e.x), int(e.y)])
	var length := 0.0
	for w: Dictionary in ways:
		var p := _pts(w["pts"])
		for s in range(p.size() - 1):
			length += (p[s] as Vector2).distance_to(p[s + 1])
	var n_b := 0
	var roof := 0.0
	var homes := 0
	for L: Dictionary in laid2.get("lots", []):
		n_b += 1
		roof += float(L["w"]) * float(L["d"]) * (0.7 if str(L.get("kit", "")) == "ismod" else 0.8)
		if str(L.get("role", "")) == "dwelling" or str(L.get("district", "")) == "izanitown":
			homes += 1
	var area := 0.0
	var pts := Array(build_poly)
	for i in pts.size():
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[(i + 1) % pts.size()]
		area += a.x * b.y - b.x * a.y
	area = absf(area) * 0.5
	return {"ends": ends, "dead_ends": dead, "dead_ids": dead_ids.slice(0, 16), "path_m": roundf(length), "buildings": n_b,
		"path_per_building": snappedf(length / maxf(1.0, n_b), 0.1), "homes": homes, "roof_share": snappedf(roof / maxf(1.0, area), 0.001),
		"area_ha": snappedf(area / 10000.0, 0.1)}
