extends RefCounted
## A lake town of Lake Erehwon mounted in the open world (openworld/xanadu-sphere/handoffs/02-SETTLEMENTS.md step 1): the page's
## lots and ways (godot/data/xanadu-lake/towns.json, settlements/xanadu-lake/tools/export_godot_lake_towns.js) carried from the
## page's frame into the sphere's, then into the scene's.
##
## THE FRAMES. towns.json keeps each town's lots in xanadu_lake_town.gd's frame: the page's turned a half-turn (x' = -x, z' = -z,
## ry' = ry + PI). The page sits in the world as world = the pin + Ry(rot)(page - centre) (89zp xlWorldFrame, towns.json's
## "frame"), Ry as three.js's and Godot's: (x, z) -> (x cos a + z sin a, -x sin a + z cos a); a building's yaw turns by rot
## with it. The pin is the town table's row (godot/data/xanadu-sphere/towns.json, its x, z: the sphere's frame, metres east
## and south of px 960,1540; core/world's frame is the same axes moved, so the table's pin and the page's land together).
## Heights: a land piece stands on the open world's ground (its footprint's lowest corner, the rest dug in), a piece on the
## water at the page's height over the lake's level.

const LAKE_TOWNS := "res://data/xanadu-lake/towns.json"
const KBuildCache := preload("res://krator/kbuild_cache.gd")


## the page's point (from towns.json's frame) as an offset from the pin, metres in the sphere's frame
static func page_to_offset(frame: Dictionary, x_godot: float, z_godot: float) -> Vector2:
	var c: Array = frame.get("centre", [0.0, 0.0])
	var dx := -x_godot - float(c[0])
	var dz := -z_godot - float(c[1])
	var a := float(frame.get("rot", 0.0))
	return Vector2(dx * cos(a) + dz * sin(a), -dx * sin(a) + dz * cos(a))


## a lot's yaw in the sphere's frame (towns.json's ry is the page's plus a half-turn)
static func lot_yaw(frame: Dictionary, ry_godot: float) -> float:
	return ry_godot - PI + float(frame.get("rot", 0.0))


## every lot of a town as {lot, p: Vector2 (sphere frame), yaw}; `pin` the table row's x, z
static func world_lots(town: Dictionary, pin: Vector2) -> Array:
	var fr: Dictionary = town.get("frame", {})
	var out: Array = []
	for L_v: Variant in (town.get("lots", []) as Array):
		var L: Dictionary = L_v
		out.append({"lot": L, "p": pin + page_to_offset(fr, float(L["x"]), float(L["z"])), "yaw": lot_yaw(fr, float(L.get("ry", 0.0)))})
	return out


## a town's ways in the sphere's frame: [{cls, w, pts: [[x, z], ...]}]
static func world_ways(town: Dictionary, pin: Vector2) -> Array:
	var fr: Dictionary = town.get("frame", {})
	var out: Array = []
	for w_v: Variant in (town.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = []
		for p_v: Variant in (w["pts"] as Array):
			var q := pin + page_to_offset(fr, float((p_v as Array)[0]), float((p_v as Array)[1]))
			pts.append([q.x, q.y])
		out.append({"cls": str(w.get("cls", "side")), "w": float(w.get("w", 5.0)), "tag": str(w.get("tag", "")), "pts": pts})
	return out


## the footprint's corners and middle in the sphere's frame (a lot of w x d turned by yaw about p)
static func footprint(p: Vector2, yaw: float, w: float, d: float) -> Array:
	var c := cos(yaw)
	var s := sin(yaw)
	var out: Array = [p]
	for sx: float in [-0.5, 0.5]:
		for sz: float in [-0.5, 0.5]:
			var lx := sx * w
			var lz := sz * d
			out.append(p + Vector2(lx * c + lz * s, -lx * s + lz * c))
	return out


## THE TOWN CUT (the owner, 2026-12-08: "write town ground"). Each lake town fitted to the open world's ground (towns.json's
## frame.fit "xs01": tools/fit_lake_town.py --ground xs01) lays the page's own ground round its lots and ways, eased into the
## open world's over CUT_EASE: the page's benches and terraces under its houses, so every house stands where the page stands it.
## A town still on its region's fit ("region": Cocoa's and Net's pins stand on xs01's mountains) is left out: its ground would
## cut a pit. The records are for krator/xa_region_ground.gd set_town_cuts (scene frame); heights are read on the chunk workers,
## so nothing in a record changes once it is set.
const CUT_CELL := 20.0          # the weight's grid (m), in the town's frame
const CUT_FULL := 30.0          # the page's ground in full within this of a lot or a way (m)
const CUT_EASE := 250.0         # and none past this
const CUT_EDGE := 300.0         # eased out within this of the page grid's edge


## the cut records of every lake town fitted to the open world's ground: [{key, pin (scene), rot, c0, c1, level, grid, gn, gcell,
## ghalf, mask, mn, box (Rect2, scene)}]; `pins` key -> the table's pin (sphere frame), `to_scene` the region's sphere_to_scene
static func cut_records(pins: Dictionary, to_scene: Callable, only_fit: String = "xs01", parsed_doc: Dictionary = {}) -> Array:
	var scene_pins := {}
	var pkeys: Array = pins.keys()
	pkeys.sort()
	for pk_v: Variant in pkeys:
		var pk := str(pk_v)
		var pv: Vector2 = pins[pk]
		scene_pins[pk] = to_scene.call(pv.x, pv.y)
	if KBuildCache.enabled():
		var ck := KBuildCache.key([only_fit, scene_pins, KBuildCache.dir_stat("res://data/xanadu-lake")], ["res://xsphere/xs_lake_mount.gd"])
		var r_cached := KBuildCache.load_entry("xs_lake_cuts_" + only_fit, ck)
		if r_cached != null and r_cached.has_meta("d") and r_cached.get_meta("d") is Array:
			return (r_cached.get_meta("d") as Array).duplicate(true)
		var built := _build_cut_records(scene_pins, only_fit, parsed_doc)
		var rs := Resource.new()
		rs.set_meta("d", built)
		KBuildCache.save_entry("xs_lake_cuts_" + only_fit, ck, rs)
		return built.duplicate(true)
	return _build_cut_records(scene_pins, only_fit, parsed_doc)


static func _build_cut_records(scene_pins: Dictionary, only_fit: String, parsed_doc: Dictionary = {}) -> Array:
	var J: Dictionary = parsed_doc if not parsed_doc.is_empty() else KData.read_json(LAKE_TOWNS)
	var out: Array = []
	for t_v: Variant in (J.get("towns", []) as Array):
		var t: Dictionary = t_v
		var key := str(t.get("key", ""))
		var fr: Dictionary = t.get("frame", {})
		var gd: Dictionary = t.get("ground", {})
		if not scene_pins.has(key) or fr.is_empty() or gd.is_empty() or str(fr.get("fit", "region")) != only_fit:
			continue
		var gn := int(gd["n"])
		var f := FileAccess.open(str(gd["file"]), FileAccess.READ)
		if f == null:
			push_warning("xs_lake_mount: no ground for %s (%s)" % [key, gd["file"]])
			continue
		var grid := f.get_buffer(gn * gn * 4).to_float32_array()
		f.close()
		if grid.size() != gn * gn:
			continue
		var ghalf := float(gd["half"])
		var pin: Vector2 = scene_pins[key]
		var c: Array = fr.get("centre", [0.0, 0.0])
		var rec := {"key": key, "pin": pin, "rot": float(fr.get("rot", 0.0)), "c0": float(c[0]), "c1": float(c[1]),
			"level": float(fr.get("level", -520.0)), "grid": grid, "gn": gn, "gcell": float(gd["cell"]), "ghalf": ghalf}
		rec["mn"] = int(round(2.0 * ghalf / CUT_CELL)) + 1
		rec["mask"] = _cut_mask(t, ghalf, int(rec["mn"]))
		# the box: the page grid's corners carried into the scene
		var bx := Rect2(pin, Vector2.ZERO)
		for sx: float in [-ghalf, ghalf]:
			for sz: float in [-ghalf, ghalf]:
				bx = bx.expand(pin + page_to_offset(fr, sx, sz))
		rec["box"] = bx
		out.append(rec)
	return out


## the cut's weight over the town's frame (towns.json's, Godot's): 1 within CUT_FULL of a lot's footprint or a way's carriageway,
## 0 past CUT_EASE (a chamfer distance on CUT_CELL cells), eased out at the grid's edge
static func _cut_mask(t: Dictionary, half: float, n: int) -> PackedFloat32Array:
	var D := PackedFloat32Array()
	D.resize(n * n)
	D.fill(1.0e9)
	var cell := CUT_CELL
	var stamp := func(x: float, z: float) -> void:
		var i := int(round((x + half) / cell))
		var j := int(round((z + half) / cell))
		if i >= 0 and j >= 0 and i < n and j < n:
			D[j * n + i] = 0.0
	for L_v: Variant in (t.get("lots", []) as Array):
		var L: Dictionary = L_v
		var w := float(L.get("w", 10.0))
		var d := float(L.get("d", 10.0))
		var a := float(L.get("ry", 0.0))
		var ca := cos(a)
		var sa := sin(a)
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				stamp.call(float(L["x"]) + u * ca + v * sa, float(L["z"]) - u * sa + v * ca)
				v += cell * 0.5
			u += cell * 0.5
	for w_v: Variant in (t.get("ways", []) as Array):
		var pts: Array = (w_v as Dictionary)["pts"]
		for k in range(1, pts.size()):
			var p0 := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
			var p1 := Vector2(float(pts[k][0]), float(pts[k][1]))
			var m := maxi(1, int(ceil(p0.distance_to(p1) / (cell * 0.5))))
			for q in range(m + 1):
				var p := p0.lerp(p1, float(q) / m)
				stamp.call(p.x, p.y)
	# two chamfer passes (8 neighbours)
	var dg := cell * sqrt(2.0)
	for j in range(n):
		for i in range(n):
			var k := j * n + i
			var v0 := D[k]
			if i > 0: v0 = minf(v0, D[k - 1] + cell)
			if j > 0:
				v0 = minf(v0, D[k - n] + cell)
				if i > 0: v0 = minf(v0, D[k - n - 1] + dg)
				if i < n - 1: v0 = minf(v0, D[k - n + 1] + dg)
			D[k] = v0
	for j in range(n - 1, -1, -1):
		for i in range(n - 1, -1, -1):
			var k := j * n + i
			var v0 := D[k]
			if i < n - 1: v0 = minf(v0, D[k + 1] + cell)
			if j < n - 1:
				v0 = minf(v0, D[k + n] + cell)
				if i < n - 1: v0 = minf(v0, D[k + n + 1] + dg)
				if i > 0: v0 = minf(v0, D[k + n - 1] + dg)
			D[k] = v0
	var W := PackedFloat32Array()
	W.resize(n * n)
	for j in range(n):
		var z := -half + j * cell
		for i in range(n):
			var x := -half + i * cell
			var e := 1.0 - smoothstep(half - CUT_EDGE, half - 20.0, maxf(absf(x), absf(z)))
			W[j * n + i] = (1.0 - smoothstep(CUT_FULL, CUT_EASE, D[j * n + i])) * e
	return W


## a cut record's ground at (x, z) in the scene frame, eased with h (the open world's): what xa_region_ground's _carve_h returns
static func cut_h(r: Dictionary, x: float, z: float, h: float) -> float:
	var o := Vector2(x, z) - (r["pin"] as Vector2)
	var a: float = r["rot"]
	var ca := cos(a)
	var sa := sin(a)
	# the inverse of page_to_offset: Ry(-rot), then the half-turn and the centre
	var xg := -(o.x * ca - o.y * sa) - float(r["c0"])
	var zg := -(o.x * sa + o.y * ca) - float(r["c1"])
	var half: float = r["ghalf"]
	if absf(xg) >= half or absf(zg) >= half:
		return h
	var w := _bil(r["mask"], int(r["mn"]), float(r.get("mcell", CUT_CELL)), half, xg, zg)   # (a record may carry its own weight cell)
	if w <= 0.0005:
		return h
	var hp := _bil(r["grid"], int(r["gn"]), float(r["gcell"]), half, xg, zg) + float(r["level"])
	return h + (hp - h) * w


## how much of the ground at (x, z) is the town's own: cut_h's weight
static func cut_w(r: Dictionary, x: float, z: float) -> float:
	var o := Vector2(x, z) - (r["pin"] as Vector2)
	var a: float = r["rot"]
	var ca := cos(a)
	var sa := sin(a)
	var xg := -(o.x * ca - o.y * sa) - float(r["c0"])
	var zg := -(o.x * sa + o.y * ca) - float(r["c1"])
	var half: float = r["ghalf"]
	if absf(xg) >= half or absf(zg) >= half:
		return 0.0
	return _bil(r["mask"], int(r["mn"]), float(r.get("mcell", CUT_CELL)), half, xg, zg)


## A CUT KEPT OFF A RIVER'S LINE (merge of gemini/lower-lake, 2026-12-22): a cut record's weight zeroed within keep0 m of the
## named rivers' drawn lines (streams: the region's region_streams, the scene frame), eased back to its own by keep1. Where a
## river runs from a lake through the flats (ground under the lake's level is its water: carve_rivers lays no bed there, so
## river_in_bed does not keep it), a cut lifting the ground over the level stood a dry dam across the river: Qiblai's lifted
## xd.river.16's head 6.7 m, The Landing's xd.river.0 2.8 m (xanadu_rivers_test's downhill). keep0 is over a weight cell's
## diagonal (20 m: 28.3), so the bilinear weight on the line is 0. The distances are taken in the record's own grid (a turn and
## a half-turn keep them). Returns the cells whose weight it lowered
static func keep_off_rivers(r: Dictionary, streams: Array, ids: Array, keep0 := 30.0, keep1 := 60.0) -> int:
	var mask: PackedFloat32Array = r["mask"]
	var mn := int(r["mn"])
	var cell := float(r.get("mcell", CUT_CELL))
	var half: float = r["ghalf"]
	var pin: Vector2 = r["pin"]
	var ca := cos(float(r["rot"]))
	var sa := sin(float(r["rot"]))
	var c0 := float(r["c0"])
	var c1 := float(r["c1"])
	var D := PackedFloat32Array()
	D.resize(mn * mn)
	D.fill(INF)
	var hit := false
	for S_v: Variant in streams:
		var S: Dictionary = S_v
		if not ids.has(str(S["id"])):
			continue
		var pts: Array = S["pts"]
		var prev := Vector2(INF, INF)
		for q in range(pts.size()):
			var o := Vector2(float(pts[q][0]), float(pts[q][1])) - pin
			# the scene point in the record's grid (cut_h's inverse of page_to_offset)
			var g := Vector2(-(o.x * ca - o.y * sa) - c0, -(o.x * sa + o.y * ca) - c1)
			if q > 0:
				var lo := Vector2(minf(prev.x, g.x), minf(prev.y, g.y)) - Vector2(keep1, keep1)
				var hi := Vector2(maxf(prev.x, g.x), maxf(prev.y, g.y)) + Vector2(keep1, keep1)
				if hi.x > -half and lo.x < half and hi.y > -half and lo.y < half:
					hit = true
					var ab := g - prev
					var L2 := maxf(ab.length_squared(), 1e-6)
					for j in range(maxi(int(floor((lo.y + half) / cell)), 0), mini(int(ceil((hi.y + half) / cell)), mn - 1) + 1):
						for i in range(maxi(int(floor((lo.x + half) / cell)), 0), mini(int(ceil((hi.x + half) / cell)), mn - 1) + 1):
							var c := Vector2(-half + float(i) * cell, -half + float(j) * cell)
							var t := clampf((c - prev).dot(ab) / L2, 0.0, 1.0)
							var d := c.distance_to(prev + ab * t)
							if d < D[j * mn + i]:
								D[j * mn + i] = d
			prev = g
	if not hit:
		return 0
	var n := 0
	for k in range(mn * mn):
		if D[k] < keep1 and mask[k] > 0.0:
			mask[k] *= smoothstep(keep0, keep1, D[k])
			n += 1
	r["mask"] = mask
	return n


static func _bil(A: PackedFloat32Array, n: int, cell: float, half: float, x: float, z: float) -> float:
	var fx := clampf((x + half) / cell, 0.0, n - 1.0001)
	var fz := clampf((z + half) / cell, 0.0, n - 1.0001)
	var i := int(fx)
	var j := int(fz)
	var u := fx - i
	var v := fz - j
	var a0 := A[j * n + i]
	var b0 := A[j * n + i + 1]
	var c0 := A[(j + 1) * n + i]
	var d0 := A[(j + 1) * n + i + 1]
	return lerpf(lerpf(a0, b0, u), lerpf(c0, d0, u), v)