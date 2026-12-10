extends "res://erehwon_vale/ev_flora.gd"
## THE LAKE TOWNS' PLANTS (godot/xanadu_lake_town.gd; the owner, 2026-12-08: "no mannequins or placeholder plants in the final
## product"). The Vale's placer (erehwon_vale/ev_flora.gd: the Xanadu flora library's 38 species, the kit's zones and its pass
## table, on the Oidong valley's lattices and worker) round a lake town on the page's ground, in place of the scene's stand-in
## trees (a cylinder and a sphere in flat colours):
##   - no city clearing: the Vale's keeps Erewhon's 1,350 m round its origin bare (the city keeps its own gardens); here the
##     origin is the town's landing, and the town's own keep-outs are its lots and its ways;
##   - THE KEEP-OUTS: every lot's footprint and LOT_PAD round it (its gardens and orchards are its kit's), every way's
##     carriageway and WAY_PAD each side;
##   - the ground (LakeGround below): the scene's height_at, the lake under LAKE, the wet field the height over the lake (the
##     kit's shore zone: reeds and willows at the waterline), no station rain (the kit's mean).

const LOT_PAD := 3.0
const WAY_PAD := 2.5
const BIN := 16.0
const XaFloraUpgrade := preload("res://xanadu/xa_flora.gd")


func _load_lib() -> bool:
	if not super._load_lib():
		return false
	# Apply xa_flora's 1K botanical cutout textures, unbroken multi-segment wisteria/willow ribbon stretching,
	# softened bark normals, and 3D lotus-trumpet blooms so standalone lake-town hosts match xanadu_open 1:1.
	var upg: Node3D = XaFloraUpgrade.new()
	upg.protos = protos
	upg.by_species = by_species
	upg._prune_foreign_protos()
	upg._soften_lib()
	upg._upgrade_trumpets(true)
	upg._stretch_ribbons(true)
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	if not XaFloraUpgrade._is_lfs_or_missing(repo + "/core/materials/library/card.shelfoak/albedo.png"):
		upg._upgrade_crowns(true)
	upg._dress_lib()
	upg.free()
	return true
## THE TOWN'S GARDENS (the owner, 2026-12-09: "work on the empty spaces in the shots. We may need more trees"): ground within a
## bin of a house (its yard, the open ground between a row's podiums and the next street), off its lot and the ways, takes the
## kit's yard and orchard trees (XPLANT) at GARDEN_KEEP and its flowers, on the town's terraced slopes up to GARDEN_SL (the wild
## placer stops trees at 0.75: Weaver's flanks are 0.76-1.0 and stood bare)
const GARDEN_KEEP := 0.8
const GARDEN_SL := 1.05
const GARDEN_FLOWERS := 0.55
var _town_cells: Dictionary = {}

var _bins := {}                     # Vector2i (BIN m) -> Array of keep-out shapes: [0, cx, cz, c, s, hw, hd] a box; [1, ax, az, bx, bz, r] a segment


## the lake scene's ground as the placer asks it (height_at, lake_at, wet_at, clim_at, meta)
class LakeGround extends RefCounted:
	var host: Node = null
	var level := -520.0
	var meta := {"floor_m": -520.0, "kit": "xanadu", "climate": {}}

	func height_at(x: float, z: float) -> float:
		return float(host.call("height_at", x, z))

	func lake_at(x: float, z: float) -> Dictionary:
		return {"level": level} if height_at(x, z) < level - 0.05 else {}

	## the kit's flow field from the height over the lake: 0.9 at the water, none 12 m up (never 0.985: that is a channel)
	func wet_at(x: float, z: float) -> float:
		return 0.9 * (1.0 - smoothstep(0.0, 12.0, height_at(x, z) - level))

	func clim_at(_x: float, _z: float) -> Vector3:
		return Vector3(-1.0, -1.0, -1.0)


## the town's keep-outs from its lots and ways (towns.json, the scene's frame)
func set_town(town: Dictionary) -> void:
	_bins.clear()
	_town_cells.clear()
	for L_v: Variant in (town.get("lots", []) as Array):
		var L: Dictionary = L_v
		var a := float(L.get("ry", 0.0))
		var hw := float(L.get("w", 8.0)) * 0.5 + LOT_PAD
		var hd := float(L.get("d", 8.0)) * 0.5 + LOT_PAD
		_add([0, float(L["x"]), float(L["z"]), cos(a), sin(a), hw, hd], float(L["x"]), float(L["z"]), maxf(hw, hd) * 1.42)
		if str(L.get("kind", "")) in ["house", "civic", "work"] and not bool(L.get("water", false)):
			var ci := int(floor(float(L["x"]) / BIN))
			var cj := int(floor(float(L["z"]) / BIN))
			for dj in range(-1, 2):
				for di in range(-1, 2):
					_town_cells[Vector2i(ci + di, cj + dj)] = true
	for w_v: Variant in (town.get("ways", []) as Array):
		var w: Dictionary = w_v
		var r := float(w.get("w", 5.0)) * 0.5 + WAY_PAD
		var pts: Array = w["pts"]
		for k in range(1, pts.size()):
			var ax := float(pts[k - 1][0])
			var az := float(pts[k - 1][1])
			var bx := float(pts[k][0])
			var bz := float(pts[k][1])
			var sh := [1, ax, az, bx, bz, r]
			var m := maxi(1, int(ceil(Vector2(bx - ax, bz - az).length() / BIN)))
			for q in range(m + 1):
				_add(sh, lerpf(ax, bx, float(q) / m), lerpf(az, bz, float(q) / m), r)
	var sqs: Dictionary = town.get("squares", {})
	for sq_v: Variant in sqs.values():
		if sq_v is Dictionary:
			var sq: Dictionary = sq_v
			var scx := float(sq.get("cx", 0.0))
			var scz := float(sq.get("cz", 0.0))
			var srx := maxf(1.0, float(sq.get("rx", 10.0)) - 2.0)
			var srz := maxf(1.0, float(sq.get("rz", 10.0)) - 2.0)
			_add([2, scx, scz, srx, srz], scx, scz, maxf(srx, srz))


func _add(sh: Array, x: float, z: float, r: float) -> void:
	for j in range(int(floor((z - r) / BIN)), int(floor((z + r) / BIN)) + 1):
		for i in range(int(floor((x - r) / BIN)), int(floor((x + r) / BIN)) + 1):
			var k := Vector2i(i, j)
			if not _bins.has(k):
				_bins[k] = []
			var a: Array = _bins[k]
			if not a.has(sh):
				a.append(sh)


## in a lot (its pad) or on a way: read on the worker, the bins never change while it runs
func _in_house(x: float, z: float, pad: float) -> bool:
	var k := Vector2i(int(floor(x / BIN)), int(floor(z / BIN)))
	if not _bins.has(k):
		return false
	for sh_v: Variant in (_bins[k] as Array):
		var s: Array = sh_v
		if int(s[0]) == 0:
			var dx := x - float(s[1])
			var dz := z - float(s[2])
			var c: float = s[3]
			var sn: float = s[4]
			if absf(dx * c - dz * sn) < float(s[5]) + pad and absf(dx * sn + dz * c) < float(s[6]) + pad:
				return true
		elif int(s[0]) == 2:
			var dx2 := (x - float(s[1])) / maxf(1.0, float(s[3]) + pad)
			var dz2 := (z - float(s[2])) / maxf(1.0, float(s[4]) + pad)
			if dx2 * dx2 + dz2 * dz2 < 1.0:
				return true
		else:
			var a := Vector2(float(s[1]), float(s[2]))
			var b := Vector2(float(s[3]), float(s[4]))
			if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < float(s[5]) + pad:
				return true
	return false


## the Vale's, without Erewhon's city clearing
func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if _in_house(x, z, 0.0) or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
		return ""
	if _town_cells.has(Vector2i(int(floor(x / BIN)), int(floor(z / BIN)))):
		return _garden_tree(x, z, y, u, u2)
	var Z := zones(x, z, y)
	var sl: float = Z["sl"]
	if sl > 0.75 or float(Z["wet"]) > 0.985:
		return ""
	var P := _passes(Z, x, z)
	var tot := 0.0
	var ch: Array = []
	for p_v: Variant in P:
		var p: Array = p_v
		var w := maxf(0.0, float(p[2])) * pow(TREE_CELL / float(p[1]), 2.0)
		ch.append(w)
		tot += w
	if tot <= 0.0:
		return ""
	var keep := minf(tot, 0.85) * (1.0 - smoothstep(0.45, 0.75, sl)) * (1.0 - 0.9 * _clearing(x, z))
	if u > keep:
		return ""
	var pick := u2 * tot
	for i in range(P.size()):
		pick -= float(ch[i])
		if pick <= 0.0:
			return str(SP[int((P[i] as Array)[0])])
	return str(SP[int((P[P.size() - 1] as Array)[0])])


## the Vale's floor, without the city clearing; a town's own ground is no wilderness: the vale's meadow and box, not boulders,
## within the keep-outs' reach
func _cluster_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if _in_house(x, z, 0.0):
		return ""
	if _town_cells.has(Vector2i(int(floor(x / BIN)), int(floor(z / BIN)))) and (ground.call("lake_at", x, z) as Dictionary).is_empty():
		if u < GARDEN_FLOWERS:
			var fl: Array = XPLANT["flowers"]
			return "xa_blood" if u2 > 0.82 else str(fl[int(u2 * 0.999 / 0.82 * fl.size()) % fl.size()])
		return ""
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		var depth := float(L["level"]) - y
		if depth > 0.2 and depth < 2.6 and Smp.vnoise2(x / 120.0, z / 120.0, 31) > 0.5 and u < 0.45:
			return "xa_lotus"
		return ""
	var Z := zones(x, z, y)
	var sl: float = Z["sl"]
	if sl > 0.8 or float(Z["wet"]) > 0.985:
		return ""
	var patch := Smp.vnoise2(x / 38.0, z / 38.0, 21)
	if float(Z["shore"]) > 0.35:
		return "xa_reed" if u < 0.42 else ("xa_cobra" if u < 0.47 else "")
	if float(Z["crag"]) > 0.45 or sl > 0.5:
		return "xa_garrigue" if u < 0.18 else ("xa_boulder" if u > 0.975 else "")
	if float(Z["dry"]) > 0.4:
		return _dry_cluster(x, z, u, u2, patch)
	if float(Z["forest"]) > float(Z["vale"]):
		return "xa_fern" if u < 0.20 else ("xa_moss" if u < 0.30 else ("xa_cobra" if u < 0.33 else ""))
	if u < 0.34 * smoothstep(0.40, 0.66, patch):
		return "xa_meadow"
	if u < 0.40:
		return "xa_blood" if u2 < 0.6 else ("xa_box" if u2 < 0.8 else "xa_meadow")
	return ""


## a garden tree in the town's cells: the kit's yard trees, orchard and shade by the houses, a cypress now and then (XPLANT)
func _garden_tree(x: float, z: float, y: float, u: float, u2: float) -> String:
	var sl: float = zones(x, z, y)["sl"]
	if sl > GARDEN_SL or u > GARDEN_KEEP:
		return ""
	var kind := "orchard" if u2 < 0.35 else ("tree" if u2 < 0.7 else ("shade" if u2 < 0.88 else "conifer"))
	var L: Array = XPLANT[kind]
	return str(L[int(Smp.vnoise2(x / 9.0, z / 9.0, 47) * 997.0) % L.size()])
