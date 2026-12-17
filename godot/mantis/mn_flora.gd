extends "res://esper/es_desert.gd"
## The green pocket round Mantis and the incense village's groves (settlements/mantis/PLAN.md sections 4 and 6). Esper's
## desert module (esper/es_desert.gd: the region's boulders, the stone fields, the exclusion grid, the worker-thread rings)
## with Mantis's own plants, every one the region's flora module's species, meshes and LOD buckets (krator/catch_bowl_flora.gd):
##   THE GROVES     Resinmonger Estates' trees are BAKED RECORDS (mantis-laid.json village.trees: one [x, z, size] a tree, seeded in
##                  node from a hash of its parcel): frankincense, and myrrh (drawn with `desert_ironwood`: a stand-in, the
##                  flora has no Commiphora yet). Nothing here decides where a grove tree stands.
##   THE GARDENS    the fig plots of the walled gardens: six figs a plot on the plot's own lattice (the region's `mantis_fig`
##                  at a garden tree's size); the date palms are Esper's town module's.
##   THE WOODLAND   the laid woodland patches (frankincense, dragon's blood and fig on the south and south-east slopes,
##                  savanna north, palms and figs along the shore): a 26 m lattice, one hashed tree a cell by the patch's
##                  trees a hectare and its species mix; thin savanna between the patches.
##   THE UNDERSTOREY ferns, shrubs, forbs and grass under the woodland, reeds on the wet shore and the rills, grass and aloe
##                  in the groves: a 200 m ring.
## Never on the town, a garden plot, a road, the lake, a village building; no wild tree inside a grove's parcel.
## Trees to 1,000 m: the hero mesh within 290 m, the mid mesh beyond (the flora's own two buckets).

const TREE_R := 1000.0
const TREE_CELL := 26.0
const IDX_CELL := 128.0
const GROVE_SP := ["frankincense", "desert_ironwood", "mantis_fig"]

var laid: Dictionary = {}
var lake_level := -1e9
var _idx := {}                 # cell key -> PackedFloat32Array of [x, z, size, species index]
var _vill := {}                # 32 m cell key -> true where a village building stands
var _parcels := {}             # grove parcel cell key -> true
var _vsite := Vector2.ZERO
var _parcel := 160.0
var _woods: Array = []
var _zone := PackedVector2Array()
var _sites: Array = []              # the estate's settlements: Vector3(x, z, the radius kept clear)
var _lanes: Array = []              # the estate's lanes (ground.json tracks.village and tracks.estate_upper)
var _lane_boxes: Array = []
var counts := {"grove_trees": 0, "garden_figs": 0}


func _key(i: int, j: int) -> int:
	return (i + 8192) * 16384 + (j + 8192)


func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> void:
	laid = (p_scene.get("town") as RefCounted).get("laid")
	var gm: Dictionary = p_ground.get("meta")
	lake_level = float((gm.get("lake", {}) as Dictionary).get("level_m", -1e9))
	for tk: String in ["village", "estate_upper"]:
		var ln := PackedVector2Array()
		for q_v: Variant in ((gm.get("tracks", {}) as Dictionary).get(tk, []) as Array):
			ln.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])))
		if ln.size() > 1:
			var bx := Rect2(ln[0], Vector2.ZERO)
			for q: Vector2 in ln:
				bx = bx.expand(q)
			_lanes.append(ln)
			_lane_boxes.append(bx.grow(8.0))
	_index_records()
	super.setup(p_scene, p_ground, p_cam)
	# this node sorts its own trees by distance (lv2 within 290 m, lv1 beyond), so the buckets' own ranges are not needed:
	# a ring of far trees centred on the camera has its bounds' middle at the camera and would be ranged out
	var buckets: Dictionary = flora.get("_buckets")
	for bid: String in buckets.keys():
		if bid.contains("_lv1_") or bid.contains("_lv2_"):
			var mmi: MultiMeshInstance3D = buckets[bid]
			mmi.visibility_range_begin = 0.0
			mmi.visibility_range_end = 0.0


## the lake is no place for an outcrop or a stone: every cell under the water's level is excluded too; nor the systemic
## venues mn_town adds outside the wall (the transshipment yard on the caravan track), 4 m round
func _build_exclusion() -> void:
	super._build_exclusion()
	_mark_rect(Rect2(-EX_HALF, -EX_HALF, 2.0 * EX_HALF, 2.0 * EX_HALF), func(x: float, z: float) -> bool: return height_at(x, z) < lake_level + 0.6)
	for L_v: Variant in ((scene.get("town").get("laid") as Dictionary).get("lots", []) as Array):
		var L: Dictionary = L_v
		if L.has("venue"):
			_mark_obb(float(L["x"]), float(L["z"]), float(L["w"]) * 0.5 + 4.0, float(L["d"]) * 0.5 + 4.0, float(L["ry"]))


## the base class's exclusion (the town, its plots and roads, 1.3 km round the datum), and out in the hinterland the estate's
## settlements themselves (0.78 of each one's pad: 234 m round the village's green, 140 m round the hamlet's; the groves begin
## beyond) and their lanes: no stone, scrub or tree on any of them
func _ex_at(x: float, z: float) -> bool:
	if super._ex_at(x, z):
		return true
	for s: Vector3 in _sites:
		if (x - s.x) * (x - s.x) + (z - s.y) * (z - s.y) < s.z * s.z:
			return true
	var q := Vector2(x, z)
	for k in range(_lanes.size()):
		var bx: Rect2 = _lane_boxes[k]
		if x < bx.position.x or z < bx.position.y or x > bx.end.x or z > bx.end.y:
			continue
		var ln: PackedVector2Array = _lanes[k]
		for i in range(ln.size() - 1):
			if Geometry2D.get_closest_point_to_segment(q, ln[i], ln[i + 1]).distance_to(q) < 7.0:
				return true
	return false


func _add_tree(x: float, z: float, s: float, sp: int) -> void:
	var k := _key(int(floor(x / IDX_CELL)), int(floor(z / IDX_CELL)))
	# read, append, write back: a packed array taken out of a Dictionary is a copy
	var a: PackedFloat32Array = _idx.get(k, PackedFloat32Array())
	a.append_array([x, z, s, float(sp)])
	_idx[k] = a


func _index_records() -> void:
	for p_v: Variant in (laid.get("zone", []) as Array):
		_zone.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	_woods = laid.get("woodland", [])
	var v: Dictionary = laid.get("village", {})
	if not v.is_empty():
		_vsite = Vector2(float(v["x"]), float(v["z"]))
		for p_v: Variant in (v.get("parts", []) as Array):
			var pt: Dictionary = p_v
			_sites.append(Vector3(float(pt["x"]), float(pt["z"]), float(pt["r"]) * 0.78))
		for g_v: Variant in (v.get("groves", []) as Array):
			var g: Dictionary = g_v
			_parcel = float(g["w"])
			_parcels[_key(int(floor((float(g["x"]) - _vsite.x) / _parcel)), int(floor((float(g["z"]) - _vsite.y) / _parcel)))] = true
		for t_v: Variant in (v.get("trees", []) as Array):
			var t: Dictionary = t_v
			var sp: int = maxi(0, GROVE_SP.find(str(t.get("flora", "frankincense"))))
			for q_v: Variant in (t["pts"] as Array):
				var q: Array = q_v
				_add_tree(float(q[0]), float(q[1]), float(q[2]), sp)
				counts["grove_trees"] += 1
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("district", "")) != "village":
			continue
		var r: float = maxf(float(L["w"]), float(L["d"])) * 0.5 + 5.0
		var n := int(ceil(r / 32.0))
		var ci := int(floor(float(L["x"]) / 32.0))
		var cj := int(floor(float(L["z"]) / 32.0))
		for dj in range(-n, n + 1):
			for di in range(-n, n + 1):
				_vill[_key(ci + di, cj + dj)] = true
	# the fig plots: six trees a plot, three by two on the plot's own axes
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		if str(f["crop"]) != "figs":
			continue
		var c := cos(float(f["ry"]))
		var s := sin(float(f["ry"]))
		for a in range(3):
			for b in range(2):
				var u: float = (float(a) - 1.0) * float(f["w"]) / 3.0
				var w: float = (float(b) - 0.5) * float(f["d"]) / 2.0
				_add_tree(float(f["x"]) + u * c + w * s, float(f["z"]) - u * s + w * c, -1.0, 2)   # size -1: a garden fig
				counts["garden_figs"] += 1


func _in_zone(x: float, z: float) -> bool:
	return Geometry2D.is_point_in_polygon(Vector2(x, z), _zone)


## the woodland patch a point is in (its record), or null; the edge is soft over the outer fifth
func _wood_at(x: float, z: float, u: float) -> Variant:
	for w_v: Variant in _woods:
		var w: Dictionary = w_v
		var dx: float = (x - float(w["x"])) / float(w["rx"])
		var dz: float = (z - float(w["z"])) / float(w["rz"])
		var r := sqrt(dx * dx + dz * dz)
		if r < 0.8 or (r < 1.0 and u < (1.0 - r) / 0.2):
			return w
	return null


func _mix_pick(mix: Dictionary, u: float, tab: Dictionary) -> String:
	var keys: Array = mix.keys()
	keys.sort()
	var tot := 0.0
	for k: String in keys:
		tot += float(mix[k])
	var x := u * tot
	for k: String in keys:
		x -= float(mix[k])
		if x <= 0.0:
			return k if tab.has(k) else ""
	return ""


func _blocked(x: float, z: float) -> bool:
	if _ex_at(x, z) or _vill.has(_key(int(floor(x / 32.0)), int(floor(z / 32.0)))):
		return true
	return height_at(x, z) < lake_level + 0.5


func _in_parcel(x: float, z: float) -> bool:
	return _parcels.has(_key(int(floor((x - _vsite.x) / _parcel)), int(floor((z - _vsite.y) / _parcel))))


func _push_tree(lists: Dictionary, tab: Dictionary, sp_key: String, x: float, z: float, hk: float, crk: float, h: int, p: Vector3, origin: Vector3) -> void:
	var sp: Dictionary = tab[sp_key]
	var hh: float = lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), hk)
	var cr: float = lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), crk)
	_push_sized(lists, sp_key, x, z, hh, cr, h, p, origin)


func _push_sized(lists: Dictionary, sp_key: String, x: float, z: float, hh: float, cr: float, h: int, p: Vector3, origin: Vector3) -> void:
	var g := height_at(x, z)
	var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.07)).scaled(Vector3(cr, hh, cr))
	var sh := 0.86 + 0.24 * KRand.unit(KRand.mix32(h + 8))
	var warm := 0.95 + 0.10 * KRand.unit(KRand.mix32(h + 9))
	var d2: float = (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
	var tag := "lv2" if d2 <= FloraScript.HERO_DIST * FloraScript.HERO_DIST else "lv1"
	FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.08, z - origin.z), Color(sh * warm, sh, sh * (2.0 - warm)))


## the trees and the understorey round p, as the flora's buffers (the base class applies them)
func _compute_scrub(p: Vector3) -> Dictionary:
	var tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var count := 0
	var trees := 0
	var r2 := TREE_R * TREE_R
	# 1. the baked trees: the village's groves and the gardens' figs
	var n := int(ceil(TREE_R / IDX_CELL))
	var ci := int(floor(p.x / IDX_CELL))
	var cj := int(floor(p.z / IDX_CELL))
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var k := _key(ci + di, cj + dj)
			if not _idx.has(k):
				continue
			var a: PackedFloat32Array = _idx[k]
			var q := 0
			while q < a.size():
				var x: float = a[q]
				var z: float = a[q + 1]
				var s: float = a[q + 2]
				var sp_key: String = GROVE_SP[int(a[q + 3])]
				q += 4
				if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2 or not tab.has(sp_key):
					continue
				var h := KRand.cell(SEED + 41, int(round(x * 10.0)), int(round(z * 10.0)))
				if s < 0.0:
					_push_sized(lists, sp_key, x, z, 4.6 + 1.2 * KRand.unit(h), 4.4 + 1.2 * KRand.unit(KRand.mix32(h + 1)), h, p, origin)
				else:
					# a grove tree is kept low and open by its tappers: the lower half of the species' size, by the record's size
					var k01: float = clampf((s - 0.72) / 0.5, 0.0, 1.0)
					_push_tree(lists, tab, sp_key, x, z, 0.5 * k01, 0.15 + 0.4 * k01, h, p, origin)
				trees += 1
	# 2. the woodland and the savanna between its patches
	n = int(ceil(TREE_R / TREE_CELL))
	ci = int(floor(p.x / TREE_CELL))
	cj = int(floor(p.z / TREE_CELL))
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 43, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * TREE_CELL
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * TREE_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			var u := KRand.unit(KRand.mix32(h + 2))
			var w: Variant = _wood_at(x, z, KRand.unit(KRand.mix32(h + 3)))
			var sp_key := ""
			if w != null:
				if u > float((w as Dictionary)["per_ha"]) * TREE_CELL * TREE_CELL / 1.0e4:
					continue
				sp_key = _mix_pick((w as Dictionary)["mix"], KRand.unit(KRand.mix32(h + 4)), tab)
			else:
				if u > 0.085:
					continue
				var us := KRand.unit(KRand.mix32(h + 4))
				sp_key = "savanna_acacia" if us < 0.5 else ("cucumber_tree" if us < 0.75 else "fever_tree")
			if sp_key == "" or not tab.has(sp_key) or _in_zone(x, z) or _in_parcel(x, z) or _blocked(x, z):
				continue
			var g := height_at(x, z)
			if Vector2(height_at(x + 4.0, z) - g, height_at(x, z + 4.0) - g).length() / 4.0 > 0.36:
				continue
			_push_tree(lists, tab, sp_key, x, z, KRand.unit(KRand.mix32(h + 5)) * 0.7, KRand.unit(KRand.mix32(h + 10)) * 0.7, h, p, origin)
			trees += 1
	# 3. the understorey
	n = int(ceil(SCRUB_R / SCRUB_CELL))
	ci = int(floor(p.x / SCRUB_CELL))
	cj = int(floor(p.z / SCRUB_CELL))
	var s2 := SCRUB_R * SCRUB_R
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 23, i, j)
			var x := (float(i) + KRand.unit(h)) * SCRUB_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * SCRUB_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > s2:
				continue
			var wet := float(ground.wet_at(x, z))
			var in_wood: bool = _wood_at(x, z, 0.5) != null
			var dens: float = 0.20 + 0.22 * smoothstep(0.4, 0.8, _vnoise(x, z, 60.0, 7)) + 0.4 * smoothstep(0.25, 0.7, wet) + (0.14 if in_wood else 0.0)
			if KRand.unit(KRand.mix32(h + 2)) > dens or _in_zone(x, z) or _blocked(x, z):
				continue
			var us := KRand.unit(KRand.mix32(h + 3))
			var sp_key := ""
			if wet > 0.3:
				sp_key = "shore_reed" if us < 0.6 else "savanna_grass"
			elif _in_parcel(x, z):
				sp_key = "savanna_grass" if us < 0.7 else ("desert_aloe" if us < 0.86 else "thorn_scrub")
			elif in_wood:
				sp_key = "monsoon_fern" if us < 0.3 else ("monsoon_shrub" if us < 0.52 else ("savanna_grass" if us < 0.8 else ("monsoon_forb" if us < 0.93 else "monsoon_cycad")))
			else:
				sp_key = "savanna_grass" if us < 0.72 else ("thorn_scrub" if us < 0.88 else "monsoon_shrub")
			if not tab.has(sp_key):
				continue
			var sp: Dictionary = tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			var sh := 0.86 + 0.26 * KRand.unit(KRand.mix32(h + 8))
			FloraScript._push_species_inst(lists, sp_key, "u", b, Vector3(x - origin.x, height_at(x, z) - origin.y - 0.08, z - origin.z), Color(sh, sh, sh))
			count += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": count + trees, "trees": trees, "under": count}


func _apply(res: Dictionary) -> void:
	super._apply(res)
	if res.has("scrub"):
		stats["trees"] = int((res["scrub"] as Dictionary).get("trees", 0))
		stats["under"] = int((res["scrub"] as Dictionary).get("under", 0))
