extends RefCounted
## The valley's hamlets (godot/oidong.gd), drawn from two kits' packs (res://data/kits/qiblai.glb and xanadu.glb, made by
## tools/kit_pack.py; krator/multikit_city.gd lays their prototypes out as it does a city's lots): the valley's villages
## are the Xanadu row in the region's own plan (openworld/oidong-highrift/src/48-world-site.js), and the kits are the hybrid
## the project's Godot rules ask for (native ground and set pieces, the packed cultural kits for the vernacular buildings).
## THE MIX (the owner, 2026-12-01: "villages should [be] drawn 66% qiblai 33% xanadu"): two buildings in three of every
## hamlet are the Qiblai kit's (the cube houses, the trades, the shrines), one in three the Xanadu kit's (the farmhouses,
## the dairies, the mills, the boat sheds, and what is left of the houses); which houses are which is the hamlet's own.
## The yards (the farmyard, pens, corral, orchard, ponds, racks, the ghat and the dugouts) are not buildings: they are the
## Xanadu kit's and stand outside the count.
## THE ORDER'S BUILDINGS (the shrines, the temples, the wheel houses, the white monastery) carry SAFFRON TRIM (the owner,
## the same day): their frieze bands, valances and awnings are drawn saffron (`build`), as the native chortens' bands are.
## A hamlet is a LANE with the houses fronting it from both sides and its works round it, and its KIND is its site's
## (openworld/oidong-highrift/tools/valley_places.py, <station>/hamlets.json):
##   terrace   the river's terrace: farmhouses, the granary, the dairy, the pens, a teahouse; the farmyard and the corral
##             behind the rows, an orchard, and the fields beyond them
##   lake      a tarn's shore: the lane along the shore, the houses on its landward side, the boatshed, the net loft and
##             the fish racks on the water's side, the ghat at the water's edge and the dugouts on the water; fish ponds
##   spring    where a beck leaves the hills: a short lane, the watermill turned to the beck, an orchard, fields
##   foot      the foot of the hills: the lane along the contour, the apiary, the pens and the corral, a windmill above
##   balcony   a bench's lip: a few houses and a temple at the lane's head (the white monastery where the name asks for it)
##   knoll     a foothill's brow: the herders' few houses, their pens and corral
## The order of a row's houses, an extra house or works on one row (two hamlets in three), the lane's gaps and which way it
## is mirrored are the hamlet's own (KRand on its id), so no two are the same. Every piece stands on the lowest ground under its footprint (no corner hangs); a piece whose
## footprint falls more than 1.8 m (2.6 m in the hills), or touches water, is left out. A HOUSE WITH A ROOM (the houses, the
## trades, the temples: core/hamlet/rooms, krator/hamlet_rooms.gd) stands higher, its floor over the highest ground under
## its room (KratorHamletRooms.seat: the ground never comes up through the floor), on a masonry footing down to its lowest
## ground, an entry flight from its door; its room is furnished from the catalog (the layout baked by kits/interiors'
## placer), lit, walled for a walker, and its door leaf stands open. THE FIELDS are plots laid on the
## ground beside the hamlet where it is gentle and dry (Esper's plot shader, esper/es_field.gdshader: grain, fodder and
## fallow in rows), in one mesh.
## No people yet. The sites are accepted (the owner, 2026-12-01); the region's plan and the sim
## have not followed yet (openworld/oidong-highrift/KNOWN_ISSUES.md), and this moves nothing in them.
## With no pack in the checkout (godot/data/kits/*.glb is git-ignored) the plans are still made (the plants and the sward
## keep out of the footprints, the fields are drawn) and no building is.

const KIT := "xanadu"
const KIT_QB := "qiblai"
const PACK := "res://data/kits/xanadu.glb"
const PACK_QB := "res://data/kits/qiblai.glb"
const QIBLAI_SHARE := 2.0 / 3.0
## the share a scene draws from the Qiblai kit (the valley's two in three; the Sultanate's own vale, godot/erehwon_vale.gd, less)
static var qiblai_share := QIBLAI_SHARE
const KRand := preload("res://tests/rand/krand.gd")
const Kit := preload("res://oidong/kit/ov_kit.gd")
const XaFauna := preload("res://xanadu/xa_fauna.gd")
const FIELD_SHADER := preload("res://esper/es_field.gdshader")
const SEED := 20261202
## a piece's footprint: width along the lane, depth back from it
const SIZE := {"xa_farmhouse": [30.0, 26.0], "xa_poor_a": [18.0, 16.0], "xa_poor_b": [20.0, 14.0], "xa_poor_c": [14.0, 13.0], "xa_mid_a": [14.0, 14.0],
	"xa_mid_b": [19.0, 19.0], "xa_mid_c": [19.0, 16.0], "xa_granary": [16.0, 16.0], "xa_dairy": [10.0, 7.0], "xa_pens": [14.0, 14.0], "xa_teahouse": [16.0, 16.0],
	"xa_wayside_shrine": [6.0, 6.0], "xa_farm": [56.0, 44.0], "xa_corral": [20.0, 20.0], "xa_watermill": [20.0, 30.0], "xa_windmill": [24.0, 20.0],
	"xa_temple": [34.0, 32.0], "xa_monastery_white": [50.0, 50.0], "xa_apiary": [18.0, 14.0], "xa_boatshed": [18.0, 20.0], "xa_fish_racks": [16.0, 11.0],
	"xa_fishponds": [30.0, 26.0], "xa_net_loft": [18.0, 16.0], "xa_orchard_plot": [30.0, 24.0], "xa_ghat": [24.0, 16.0], "xa_dugout": [2.0, 8.0],
	"xa_vault_pavilion": [8.0, 8.0], "xa_smithy": [20.0, 16.0], "xa_workshop": [22.0, 18.0],
	# the Qiblai kit's, from each prototype's own bounds in the pack's manifest (both ways from its origin)
	"qb_row_poor": [8.0, 12.0], "qb_row_mid": [10.0, 14.0], "qb_corner_house": [13.0, 14.5], "qb_row_rich": [14.0, 16.5], "qb_workshop": [11.0, 13.0],
	"qb_bakery": [11.0, 13.0], "qb_butcher": [9.0, 12.5], "qb_weaver": [17.0, 13.5], "qb_brewhouse": [15.0, 13.5], "qb_granary": [15.0, 16.5],
	"qb_shrine": [5.5, 3.0], "qb_chorten": [3.0, 3.0], "qb_wheel_house": [11.5, 16.5], "qb_gate_temple": [18.0, 19.0]}
## what the Qiblai kit draws in a Xanadu piece's place (the hamlet picks one of the list); a key not here stays Xanadu's
const QB_FOR := {
	"xa_poor_a": ["qb_row_poor", "qb_row_mid", "qb_corner_house"], "xa_poor_b": ["qb_row_poor", "qb_row_poor", "qb_butcher"], "xa_poor_c": ["qb_row_poor", "qb_row_mid"],
	"xa_mid_a": ["qb_row_mid", "qb_corner_house"], "xa_mid_b": ["qb_corner_house", "qb_row_rich"], "xa_mid_c": ["qb_row_mid", "qb_row_rich"],
	"xa_granary": ["qb_granary"], "xa_teahouse": ["qb_brewhouse", "qb_bakery"], "xa_smithy": ["qb_workshop"], "xa_workshop": ["qb_weaver", "qb_workshop"],
	"xa_wayside_shrine": ["qb_shrine", "qb_chorten", "qb_wheel_house"], "xa_temple": ["qb_gate_temple"], "xa_vault_pavilion": ["qb_wheel_house"]}
## the yards: no building, outside the mix's count
const YARDS := ["xa_farm", "xa_corral", "xa_pens", "xa_orchard_plot", "xa_fishponds", "xa_fish_racks", "xa_ghat", "xa_dugout", "xa_apiary"]
## THE VALLEY'S OWN PIECES by kind (oidong/kit/ov_kit.gd, the Oidong village kit), beside the two kits': `left` and `right`
## a farmhouse or a cottage more on each row; `own` the rest: [key, the places to try ([along the lane in half lanes, out
## to its left in metres]; the first that fits), the way it faces, in how many hamlets of ten]. They stand outside the
## two kits' count (the owner: the kit is "to supplement the other kits")
const OWN := {
	"terrace": {"left": ["ov_farmhouse_b"], "right": ["ov_farmhouse_a"], "own": [
		["ov_kani", [[-1.14, 0.0]], "down", 10], ["ov_mani_wall", [[-1.5, 6.5], [-1.5, -6.5]], "lane", 10], ["ov_darchor", [[1.1, -11.0], [1.1, 11.0]], "lane", 10],
		["ov_byre", [[0.85, 46.0], [-0.85, -46.0], [0.85, -46.0]], "lane", 10], ["ov_haystack", [[0.25, -41.0], [-0.45, 43.0], [0.6, 60.0]], "lane", 10],
		["ov_hayrack", [[-0.95, 45.0], [0.95, -45.0]], "lane", 10], ["ov_lhakhang", [[1.36, 24.0], [1.36, -24.0]], "lane", 4]]},
	"lake": {"left": ["ov_farmhouse_a"], "right": [], "own": [
		["ov_kani", [[-1.14, 0.0]], "down", 10], ["ov_mani_wall", [[-1.5, 6.5]], "lane", 10], ["ov_darchor", [[1.1, 11.0]], "lane", 10],
		["ov_haystack", [[0.3, 44.0], [-0.5, 44.0]], "lane", 10], ["ov_hayrack", [[-0.9, 46.0], [0.9, 46.0]], "lane", 10]]},
	"spring": {"left": ["ov_farmhouse_a"], "right": ["ov_cottage"], "own": [
		["ov_kani", [[-1.14, 0.0]], "down", 10], ["ov_darchor", [[1.1, -10.0], [1.1, 10.0]], "lane", 10], ["ov_chukhor", [[-1.0, -46.0], [1.1, 16.0], [-1.1, 16.0]], "lane", 10],
		["ov_byre", [[0.8, 40.0], [0.8, -40.0]], "lane", 10], ["ov_haystack", [[-0.3, 40.0], [0.3, -40.0]], "lane", 10], ["ov_lhakhang", [[1.4, 22.0], [1.4, -22.0]], "lane", 5]]},
	"foot": {"left": ["ov_farmhouse_b"], "right": ["ov_farmhouse_a"], "own": [
		["ov_kani", [[-1.14, 0.0]], "down", 10], ["ov_mani_wall", [[-1.5, 6.5], [-1.5, -6.5]], "lane", 10], ["ov_darchor", [[1.1, -11.0], [1.1, 11.0]], "lane", 10],
		["ov_byre", [[0.9, -42.0], [0.9, 42.0]], "lane", 10], ["ov_haystack", [[0.1, -38.0], [-0.2, 40.0]], "lane", 10], ["ov_hayrack", [[-0.95, 42.0], [0.95, 42.0]], "lane", 10],
		["ov_chukhor", [[1.2, 18.0], [-1.2, -18.0]], "lane", 5]]},
	"balcony": {"left": ["ov_farmhouse_a"], "right": ["ov_cottage"], "own": [
		["ov_kani", [[-1.62, 0.0]], "down", 10], ["ov_mani_wall", [[-2.0, 6.5], [-2.0, -6.5]], "lane", 10], ["ov_darchor", [[0.9, -30.0], [0.9, 30.0], [-0.9, 30.0]], "lane", 10],
		["ov_haystack", [[-0.3, 34.0], [0.3, -34.0]], "lane", 10]]},
	"knoll": {"left": ["ov_cottage"], "right": ["ov_cottage"], "own": [
		["ov_darchor", [[1.15, -9.0], [1.15, 9.0], [-1.15, 9.0]], "lane", 10], ["ov_byre", [[0.9, -34.0], [-0.9, 34.0], [0.9, 34.0]], "lane", 10],
		["ov_haystack", [[-0.2, -34.0], [0.2, 34.0]], "lane", 10], ["ov_kani", [[-1.2, 0.0]], "down", 5]]},
}
## THE KITS' STAND-IN PLANTS (the owner, 2026-12-01: "swap out all stand-in flora from kits with real flora"). The two
## kits draw their own plants where no biome is loaded: a tree is a post and five leaf balls, a cypress two cones, a flower
## bed or a window box a row of small balls (the kit's kinds xLeaf and xConeL, the family "moss" in the pack), and the
## orchard plot a grid of posts and balls (the kind vBall, stamped "iron"). In the valley the biome IS loaded, so those
## surfaces are not drawn and the valley's own species stand where they stood (`swap_standins`; oidong/ov_flora.gd
## `planted`). STANDIN_NOT: pieces whose "moss" is no plant (nets drying, a sail). STANDIN_WHOLE: a piece whose plants are
## whole surfaces of another family: the surfaces to hide, and the ones the plants' places are read from.
const STANDIN_FAMS := ["moss"]
const STANDIN_NOT := ["xa_boatshed", "xa_dugout", "xa_net_loft", "xa_fish_racks", "xa_ghat"]
const STANDIN_WHOLE := {"xa_orchard_plot": {"hide": [0, 1], "from": [1]}}
## the Order's buildings, and the families of their surfaces that are trim (the frieze band, the valance, an awning's cloth)
const ORDER := ["xa_wayside_shrine", "xa_temple", "xa_monastery_white", "xa_vault_pavilion", "qb_shrine", "qb_chorten", "qb_wheel_house", "qb_gate_temple"]
const TRIM_FAMS := ["xPenbey", "xValance", "tarp", "cloth"]
const SAFFRON := Vector3(0.80, 0.27, 0.015)      # linear: the Order's saffron (sRGB about 0.91, 0.56, 0.12)
## the rows by kind: the lane's left and right, then the works: [key, along the lane (0 its middle, 1 its upper end, in half
## lanes), out to the left (metres from the lane's axis, - right), which way it faces ("lane", "up", "down", "out")]
const KINDS := {
	"terrace": {"left": ["xa_farmhouse", "xa_poor_a", "xa_granary", "xa_poor_c", "xa_teahouse"], "right": ["xa_mid_a", "xa_poor_b", "xa_dairy", "xa_farmhouse", "xa_pens"],
		"works": [["xa_wayside_shrine", 1.18, 0.0, "down"], ["xa_farm", -0.2, 66.0, "lane"], ["xa_corral", 0.45, -50.0, "lane"], ["xa_orchard_plot", -0.75, -52.0, "lane"]], "fields": 8, "steep": 1.8},
	"lake": {"left": ["xa_poor_a", "xa_mid_b", "xa_poor_c", "xa_teahouse", "xa_poor_b"], "right": ["xa_boatshed", "xa_net_loft", "xa_fish_racks"],
		"works": [["xa_wayside_shrine", 1.2, 0.0, "down"], ["xa_fishponds", -0.6, 62.0, "lane"]], "fields": 3, "steep": 1.8, "shore": true},
	"spring": {"left": ["xa_poor_a", "xa_mid_a", "xa_poor_c"], "right": ["xa_poor_b", "xa_dairy", "xa_granary"],
		"works": [["xa_wayside_shrine", 1.3, 0.0, "down"], ["xa_watermill", -1.25, -30.0, "lane"], ["xa_orchard_plot", 0.2, 52.0, "lane"]], "fields": 5, "steep": 2.2, "terraced": true},
	"foot": {"left": ["xa_farmhouse", "xa_poor_b", "xa_poor_c", "xa_apiary"], "right": ["xa_mid_a", "xa_poor_a", "xa_pens"],
		"works": [["xa_wayside_shrine", 1.25, 0.0, "down"], ["xa_windmill", 0.5, 58.0, "lane"], ["xa_corral", -0.5, -46.0, "lane"], ["xa_orchard_plot", -0.6, 54.0, "lane"]], "fields": 6, "steep": 2.2, "terraced": true},
	"balcony": {"left": ["xa_poor_a", "xa_mid_c", "xa_poor_c"], "right": ["xa_mid_a", "xa_poor_b"],
		"works": [["xa_temple", 1.55, 0.0, "down"], ["xa_vault_pavilion", -1.25, 0.0, "up"]], "fields": 4, "steep": 2.6, "terraced": true},
	"knoll": {"left": ["xa_poor_c", "xa_poor_a"], "right": ["xa_poor_b", "xa_pens"],
		"works": [["xa_corral", 0.0, 44.0, "lane"], ["xa_wayside_shrine", 1.35, 0.0, "down"]], "fields": 3, "steep": 2.6, "terraced": true},
}
const EXTRAS := ["xa_poor_a", "xa_mid_b", "xa_smithy", "xa_poor_c", "xa_workshop", "xa_mid_a"]
const LANE_HALF := 4.5        # the lane's half width, to the houses' fronts
const PLOT := Vector2(46.0, 30.0)
const BAULK := 3.0


static func pack_present() -> bool:
	return FileAccess.file_exists(PACK) and FileAccess.file_exists(PACK + ".json") and FileAccess.file_exists(PACK_QB) and FileAccess.file_exists(PACK_QB + ".json")


static func kit_of(key: String) -> String:
	return KIT_QB if key.begins_with("qb_") else (Kit.KIT if key.begins_with("ov_") else KIT)


## a building of the two kits (their mix's count): not a yard, and not one of the valley's own pieces
static func is_building(key: String) -> bool:
	return not YARDS.has(key) and not key.begins_with("ov_")


## a piece's footprint: [width along the lane, depth back from it]
static func size_of(key: String) -> Array:
	if SIZE.has(key):
		return SIZE[key]
	var D: Dictionary = Kit.DEFS[key]
	return [float(D["w"]), float(D["d"])]


## THE MIX: of a hamlet's buildings (its rows' and its works', the yards apart), two in three become the Qiblai kit's.
## `slots` is every key in the hamlet's order; the ones that have a Qiblai piece are taken in the hamlet's own order until
## the share is met. Returns the keys, changed in place
static func _mix(slots: Array, id: String) -> Array:
	var buildings := 0
	var can: Array = []
	for i in range(slots.size()):
		var key := str(slots[i])
		if is_building(key):
			buildings += 1
			if QB_FOR.has(key):
				can.append(i)
	var want := mini(can.size(), int(round(float(buildings) * qiblai_share)))
	can = _shuffled(can, id, 300)
	for q in range(want):
		var i := int(can[q])
		var alts: Array = QB_FOR[str(slots[i])]
		slots[i] = alts[int(_unit(id, 340 + i) * float(alts.size())) % alts.size()]
	return slots


## the lowest and the highest ground under a footprint (its centre and four corners)
static func _footing(height_fn: Callable, c: Vector2, ux: Vector2, uz: Vector2, hw: float, hd: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for q: Vector2 in [Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := c + ux * (q.x * hw) + uz * (q.y * hd)
		var h := float(height_fn.call(p.x, p.y))
		lo = minf(lo, h)
		hi = maxf(hi, h)
	return Vector2(lo, hi)


static func _unit(id: String, k: int) -> float:
	return KRand.unit(KRand.mix32(KRand.cell(SEED, id.hash() & 0xFFFF, (id.hash() >> 16) & 0x7FFF) + k * 7919))


## a row's keys in the hamlet's own order (a seeded shuffle)
static func _shuffled(keys: Array, id: String, salt: int) -> Array:
	var out := keys.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := int(_unit(id, salt + i) * float(i + 1)) % (i + 1)
		var t: Variant = out[i]
		out[i] = out[j]
		out[j] = t
	return out


## a hamlet's plan. H: its record from hamlets.json ({id, kind, x, z, and for a lake hamlet `water`: the nearest water's
## point, and `water_level`}). `wet_fn(x, z)` is the bake's wet field (over 0.9: water or a bank), `lake_fn(x, z)` returns a
## Dictionary (not empty: water). Returns {"lots", "boxes" (the footprints: [x, z, ry, half width, half depth]), "plots"
## (the fields: [x, z, ry, w, d, crop]), "left_out", "lane": [a, b], "centre", "kind", "id", "yaw"}
static func plan(H: Dictionary, height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> Dictionary:
	var id := str(H.get("id", "hamlet"))
	var kind := str(H.get("kind", "terrace"))
	var K: Dictionary = KINDS.get(kind, KINDS["terrace"])
	var centre := Vector2(float(H["x"]), float(H["z"]))
	# THE LANE: along the contour at its centre (across the ground's fall); on level ground a bearing of the hamlet's own;
	# a lake hamlet's along its shore, its left the landward side
	var gx := float(height_fn.call(centre.x + 30.0, centre.y)) - float(height_fn.call(centre.x - 30.0, centre.y))
	var gz := float(height_fn.call(centre.x, centre.y + 30.0)) - float(height_fn.call(centre.x, centre.y - 30.0))
	var yaw := atan2(gx, -gz) if Vector2(gx, gz).length() > 0.45 else TAU * _unit(id, 1)
	var u := Vector2(cos(yaw), sin(yaw))
	if bool(K.get("shore", false)) and H.get("water") is Array:
		var w := (Vector2(float((H["water"] as Array)[0]), float((H["water"] as Array)[1])) - centre).normalized()
		u = Vector2(-w.y, w.x)
		if Vector2(-u.y, u.x).dot(w) > 0.0:
			u = -u
	elif _unit(id, 2) < 0.5:
		u = -u                                      # mirrored: which end is the upper
	var n := Vector2(-u.y, u.x)                    # to the lane's left
	var lots: Array = []
	var boxes: Array = []
	var left_out := 0
	var steep := float(K.get("steep", 1.8))
	# the hamlet's own extra: one house or works more on one row or the other (two in three hamlets)
	var left_keys: Array = (K["left"] as Array).duplicate()
	var right_keys: Array = (K["right"] as Array).duplicate()
	var ex := _unit(id, 5)
	if ex < 0.67:
		var extra := str(EXTRAS[int(_unit(id, 6) * float(EXTRAS.size())) % EXTRAS.size()])
		if ex < 0.34:
			left_keys.append(extra)
		else:
			right_keys.append(extra)
	var O: Dictionary = OWN.get(kind, {})
	for ok_v: Variant in (O.get("left", []) as Array):
		left_keys.append("ov_farmhouse_c" if str(ok_v) == "ov_farmhouse_b" and _unit(id, 51) < 0.3 else str(ok_v))
	right_keys.append_array(O.get("right", []) as Array)
	left_keys = _shuffled(left_keys, id, 10)
	right_keys = _shuffled(right_keys, id, 40)
	var work_keys: Array = []
	for e_v: Variant in (K["works"] as Array):
		var wk := str((e_v as Array)[0])
		work_keys.append("xa_monastery_white" if wk == "xa_temple" and str(H.get("name", "")) == "Dongkar" else wk)     # "white": the white house on the bench
	var mixed := _mix(left_keys + right_keys + work_keys, id)
	left_keys = mixed.slice(0, left_keys.size())
	right_keys = mixed.slice(left_keys.size(), left_keys.size() + right_keys.size())
	work_keys = mixed.slice(left_keys.size() + right_keys.size())
	var rows := [[left_keys, 1.0], [right_keys, -1.0]]
	var lens := [0.0, 0.0]
	var gaps := [[], []]
	for r in range(2):
		for q in range((rows[r][0] as Array).size()):
			var g := 5.0 + 6.0 * _unit(id, 70 + r * 20 + q)
			(gaps[r] as Array).append(g)
			lens[r] = float(lens[r]) + float(size_of(str((rows[r][0] as Array)[q]))[0]) + g
	var half: float = maxf(float(lens[0]), float(lens[1])) * 0.5
	var k := 0
	for r in range(2):
		var side := float(rows[r][1])
		var s: float = -float(lens[r]) * 0.5
		for q in range((rows[r][0] as Array).size()):
			var key := str((rows[r][0] as Array)[q])
			var w := float(size_of(key)[0])
			var d := float(size_of(key)[1])
			var c: Vector2 = centre + u * (s + w * 0.5) + n * (side * (LANE_HALF + d * 0.5))
			s += w + float((gaps[r] as Array)[q])
			var front := -n * side
			if _try(lots, boxes, id, k, key, c, atan2(front.x, front.y), w, d, steep, height_fn, wet_fn, lake_fn):
				k += 1
			else:
				left_out += 1
	for wi in range((K["works"] as Array).size()):
		var e: Array = (K["works"] as Array)[wi]
		var key := str(work_keys[wi])
		var w := float(size_of(key)[0])
		var d := float(size_of(key)[1])
		var along := float(e[1])
		var c := centre + u * (along * half + signf(along) * (d * 0.5 if absf(float(e[2])) < 1.0 else 0.0)) + n * float(e[2])
		var face := str(e[3])
		var front := -n * signf(float(e[2])) if face == "lane" and absf(float(e[2])) >= 1.0 else (-u * signf(along) if face == "down" else u * signf(along))
		if front.length() < 0.5:
			front = -u
		if _try(lots, boxes, id, k, key, c, atan2(front.x, front.y), w, d, steep, height_fn, wet_fn, lake_fn):
			k += 1
		else:
			left_out += 1
	# THE VALLEY'S OWN PIECES (OWN): each at the first of its places that fits
	for o_v: Variant in (O.get("own", []) as Array):
		var o: Array = o_v
		var key := str(o[0])
		if _unit(id, 400 + (key.hash() & 0xFF)) * 10.0 >= float(o[3]):
			continue
		var w := float(size_of(key)[0])
		var d := float(size_of(key)[1])
		var placed := false
		for cand_v: Variant in (o[1] as Array):
			var along := float((cand_v as Array)[0])
			var outm := float((cand_v as Array)[1])
			var c := centre + u * (along * half + signf(along) * (d * 0.5 if absf(outm) < 1.0 else 0.0)) + n * outm
			var front := -n * signf(outm) if str(o[2]) == "lane" and absf(outm) >= 1.0 else -u * signf(along)
			if _try(lots, boxes, id, k, key, c, atan2(front.x, front.y), w, d, steep, height_fn, wet_fn, lake_fn):
				k += 1
				placed = true
				break
		if not placed:
			left_out += 1
	# THE SHORE of a lake hamlet: the ghat at the water's edge and three dugouts on the water
	if bool(K.get("shore", false)):
		var w2 := -n
		var t := LANE_HALF + 24.0
		while t < 420.0 and (lake_fn.call(centre.x + w2.x * t, centre.y + w2.y * t) as Dictionary).is_empty():
			t += 2.0
		if t < 420.0:
			var edge := centre + w2 * t
			var lvl := float((lake_fn.call(edge.x, edge.y) as Dictionary)["level"])
			var gc := edge - w2 * 7.0
			lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": "xa_ghat", "v": 0, "x": gc.x, "y": lvl - 0.9, "z": gc.y, "ry": atan2(w2.x, w2.y), "w": 24.0, "d": 16.0, "shore": true})
			boxes.append([gc.x, gc.y, atan2(w2.x, w2.y), 13.5, 9.5])
			k += 1
			for b in range(3):
				var bp := edge + w2 * (9.0 + 13.0 * _unit(id, 120 + b)) + u * ((float(b) - 1.0) * 17.0 + 8.0 * (_unit(id, 130 + b) - 0.5))
				if not (lake_fn.call(bp.x, bp.y) as Dictionary).is_empty():
					lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": "xa_dugout", "v": 0, "x": bp.x, "y": lvl - 0.25, "z": bp.y, "ry": TAU * _unit(id, 140 + b), "w": 2.0, "d": 8.0, "afloat": true})
					k += 1
	# THE FIELDS: plots in two ranks out from the left row's works and one from the right's, where the ground is gentle and dry
	var plots: Array = []
	var want := int(K.get("fields", 0))
	var rank := 0
	while plots.size() < want and rank < 6:
		var side := 1.0 if rank % 2 == 0 else -1.0
		var out := 112.0 + float(rank / 2) * (PLOT.y + BAULK)
		for col in range(-2, 3):
			if plots.size() >= want:
				break
			var c := centre + n * (side * out) + u * (float(col) * (PLOT.x + BAULK))
			var ft := _footing(height_fn, c, u, n, PLOT.x * 0.5, PLOT.y * 0.5)
			# a hill hamlet's plots may fall up to 10 m: they are cut into TERRACES (build_fields); the floor's lie as the ground does
			var fall := ft.y - ft.x
			if fall > (10.0 if bool(K.get("terraced", false)) else 3.2) or float(wet_fn.call(c.x, c.y)) > 0.8 or not (lake_fn.call(c.x, c.y) as Dictionary).is_empty() or inside(boxes, c.x, c.y):
				continue
			# local x along u: Basis(UP, ry) turns +x to (cos ry, -sin ry) on the ground
			plots.append([c.x, c.y, atan2(-u.y, u.x), PLOT.x, PLOT.y, [2, 1, 2, 0, 1][int(_unit(id, 200 + plots.size()) * 5.0) % 5], 1 if fall > 1.6 else 0])
		rank += 1
	# THE LANE itself: trodden earth between the rows (a strip on the plots' mesh: bare soil and weeds), the sward kept off it
	plots.append([centre.x, centre.y, atan2(-u.y, u.x), 2.0 * half + 14.0, 2.0 * LANE_HALF - 1.5, 0])
	return {"id": id, "kind": kind, "name": str(H.get("name", id)), "lots": lots, "boxes": boxes, "plots": plots, "left_out": left_out,
		"lane": [centre - u * (half + 6.0), centre + u * (half + 6.0)], "centre": centre, "yaw": atan2(u.y, u.x)}


static func _try(lots: Array, boxes: Array, id: String, k: int, key: String, c: Vector2, ry: float, w: float, d: float, steep: float,
		height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> bool:
	var ux := Vector2(cos(ry), -sin(ry))           # the piece's local x on the ground (Basis(UP, ry) turns +x to (cos, 0, -sin))
	var uz := Vector2(sin(ry), cos(ry))            # its local z
	var ft := _footing(height_fn, c, ux, uz, w * 0.5, d * 0.5)
	if ft.y - ft.x > steep or float(wet_fn.call(c.x, c.y)) > 0.9 or not (lake_fn.call(c.x, c.y) as Dictionary).is_empty():
		return false
	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := c + ux * (q.x * w * 0.5) + uz * (q.y * d * 0.5)
		if not (lake_fn.call(p.x, p.y) as Dictionary).is_empty() or inside(boxes, p.x, p.y):
			return false
	if inside(boxes, c.x, c.y):
		return false
	var lot := {"id": "%s/%d" % [id, k], "kit": kit_of(key), "key": key, "v": 0, "x": c.x, "y": ft.x - 0.05, "z": c.y, "ry": ry, "w": w, "d": d}
	# A HOUSE WITH A ROOM (krator/hamlet_rooms.gd) stands so its floor is over the highest ground under the room (the ground
	# never comes up through the floor), on a footing down to its lowest ground, an entry flight from its door
	if KratorHamletRooms.has_room(key):
		var S := KratorHamletRooms.seat(lot, height_fn)
		lot["y"] = float(S["y"])
		lot["foot"] = ft.x
		lot["door_ground"] = float(S["door_ground"])
	lots.append(lot)
	boxes.append([c.x, c.y, ry, w * 0.5 + 1.5, d * 0.5 + 1.5])
	return true


## whether (x, z) lies in one of the footprints (`boxes`): the plants and the sward keep out of the houses
static func inside(boxes: Array, x: float, z: float) -> bool:
	for b_v: Variant in boxes:
		var b: Array = b_v
		var dx := x - float(b[0])
		var dz := z - float(b[1])
		if absf(dx) > 46.0 or absf(dz) > 46.0:
			continue
		var ry := float(b[2])
		var lx := dx * cos(ry) - dz * sin(ry)
		var lz := dx * sin(ry) + dz * cos(ry)
		if absf(lx) <= float(b[3]) and absf(lz) <= float(b[4]):
			return true
	return false


## A HAMLET'S FOOTPRINTS AS A MASK: its boxes drawn into a grid of `cell` metres over the square of half side `half` round
## `c`. The sward asks tens of thousands of points a rebuild on a worker thread, and a walk over every box for each (two
## hundred and fifty in the valley) kept the grass from ever arriving round a hamlet; a mask answers in one read
static func mask(boxes: Array, c: Vector2, half: float, cell: float = 1.0) -> Dictionary:
	var n := int(ceil(2.0 * half / cell)) + 1
	var bits := PackedByteArray()
	bits.resize(n * n)
	var x0 := c.x - half
	var z0 := c.y - half
	for b_v: Variant in boxes:
		var b: Array = b_v
		var r := Vector2(float(b[3]), float(b[4])).length() + cell
		var cr := cos(float(b[2]))
		var sr := sin(float(b[2]))
		for j in range(maxi(0, int((float(b[1]) - r - z0) / cell)), mini(n, int((float(b[1]) + r - z0) / cell) + 2)):
			for i in range(maxi(0, int((float(b[0]) - r - x0) / cell)), mini(n, int((float(b[0]) + r - x0) / cell) + 2)):
				var dx := x0 + float(i) * cell - float(b[0])
				var dz := z0 + float(j) * cell - float(b[1])
				if absf(dx * cr - dz * sr) <= float(b[3]) + cell * 0.5 and absf(dx * sr + dz * cr) <= float(b[4]) + cell * 0.5:
					bits[j * n + i] = 1
	return {"x0": x0, "z0": z0, "n": n, "cell": cell, "bits": bits}


static func masked(M: Dictionary, x: float, z: float) -> bool:
	var n := int(M["n"])
	var i := int(round((x - float(M["x0"])) / float(M["cell"])))
	var j := int(round((z - float(M["z0"])) / float(M["cell"])))
	if i < 0 or j < 0 or i >= n or j >= n:
		return false
	return (M["bits"] as PackedByteArray)[j * n + i] != 0


## the plots' footprints as boxes (the sward and the flowers keep out of a field)
static func plot_boxes(plots: Array) -> Array:
	var out: Array = []
	for p_v: Variant in plots:
		var p: Array = p_v
		out.append([p[0], p[1], p[2], float(p[3]) * 0.5, float(p[4]) * 0.5])
	return out


## every hamlet's lots drawn from the packs in one build (each kit loaded once; krator/multikit_city.gd: one MultiMesh a
## prototype's surface), then THE ORDER'S SAFFRON: on every Order building's batches the trim surfaces (TRIM_FAMS) take a
## saffron copy of their material (a cut-out valance keeps its map for its scallops, the rest are the plain colour over
## their own relief). The node's meta "order_trim" counts the batches so drawn, each of which carries meta "saffron".
## null with no pack
static func build(parent: Node3D, lots: Array) -> Node3D:
	if lots.is_empty():
		return null
	# the valley's own pieces are drawn by their kit, with or without the packs (oidong/kit/ov_kit.gd)
	var own: Array = []
	var packed: Array = []
	for L_v: Variant in lots:
		(own if str((L_v as Dictionary)["kit"]) == Kit.KIT else packed).append(L_v)
	if not pack_present() or packed.is_empty():
		var bare := Node3D.new()
		bare.name = "Hamlets"
		parent.add_child(bare)
		bare.set_meta("packs", false)
		bare.set_meta("lots", lots.size())
		bare.set_meta("missing", [KIT, KIT_QB])
		bare.set_meta("order_trim", 0)
		bare.set_meta("planted", [])
		bare.set_meta("standins", 0)
		Kit.build(bare, own)
		return bare
	var city := KratorMultikitCity.new("res://data/kits", KIT)
	city.enable_lighting = false                    # a day scene: no lamp rig for a hundred houses
	var want := {}
	for L_v: Variant in packed:
		want["%s:%s#0" % [str((L_v as Dictionary)["kit"]), str((L_v as Dictionary)["key"])]] = true
	city.only_protos = want
	var node := city.build_plan({"lots": packed})
	node.name = "Hamlets"
	parent.add_child(node)
	node.set_meta("packs", true)
	Kit.build(node, own)
	var trimmed := 0
	var made := {}
	var bld := node.get_node_or_null("Buildings")
	for c: Node in (bld.get_children() if bld != null else []):
		var mmi := c as MultiMeshInstance3D
		if mmi == null or not mmi.has_meta("krator_proto"):
			continue
		var pid := str(mmi.get_meta("krator_proto"))
		if not ORDER.has(pid.get_slice(":", 1).get_slice("#", 0)) or not city.protos.has(pid):
			continue
		var si := int(str(mmi.name).get_slice("_s", str(mmi.name).get_slice_count("_s") - 1))
		var surfs: Array = (city.protos[pid] as Dictionary)["surfaces"]
		if si < 0 or si >= surfs.size() or not TRIM_FAMS.has(str((surfs[si] as Dictionary).get("fam", ""))):
			continue
		var m0: Material = (surfs[si] as Dictionary).get("material")
		if not made.has(m0):
			made[m0] = saffron_of(m0)
		mmi.material_override = made[m0]
		mmi.set_meta("saffron", true)
		trimmed += 1
	node.set_meta("order_trim", trimmed)
	node.set_meta("lots", lots.size())
	node.set_meta("missing", city.missing_kits.keys())
	node.set_meta("planted", swap_standins(city, node, packed))
	# THE ROOMS: every house with a room furnished, lit, walled for a walker, its door left open (krator/hamlet_rooms.gd)
	var rooms := KratorHamletRooms.build(node, packed, {"collision": true})
	var opened := KratorHamletRooms.open_doors(node.get_meta("door_rig", {}) as Dictionary, packed) if node.has_meta("door_rig") else 0
	rooms.set_meta("doors_open", opened)
	node.set_meta("rooms", rooms)
	return node


## the plants in a stand-in surface: its triangles' connected pieces (a ball, a cone), joined where their middles stand
## within 1.6 m of each other (a tree's five leaf balls, a pod on its tree), each [x, z, top, bottom, width] in the
## piece's own frame. (Bins on the ground joined an orchard's neighbours: a 2.4 m crown's edge and the next one's fall in
## touching bins.)
static func clumps(verts: PackedVector3Array, idx: PackedInt32Array) -> Array:
	var n := verts.size()
	var par := PackedInt32Array()
	par.resize(n)
	for k in range(n):
		par[k] = k
	for t in range(0, idx.size() - 2, 3):
		var ra := idx[t]
		while par[ra] != ra:
			par[ra] = par[par[ra]]
			ra = par[ra]
		for q in range(1, 3):
			var rb := idx[t + q]
			while par[rb] != rb:
				par[rb] = par[par[rb]]
				rb = par[rb]
			if rb != ra:
				par[rb] = ra
	var parts := {}
	for k in range(n):
		var r := k
		while par[r] != r:
			r = par[r]
		var v := verts[k]
		if not parts.has(r):
			parts[r] = [v, v]
		else:
			var pb: Array = parts[r]
			var lo_v: Vector3 = pb[0]
			var hi_v: Vector3 = pb[1]
			pb[0] = lo_v.min(v)
			pb[1] = hi_v.max(v)
	# the pieces joined into plants
	var P: Array = parts.values()
	var grp := PackedInt32Array()
	grp.resize(P.size())
	for a in range(P.size()):
		grp[a] = a
	var mids := PackedVector3Array()
	for a in range(P.size()):
		var lo_a: Vector3 = (P[a] as Array)[0]
		var hi_a: Vector3 = (P[a] as Array)[1]
		mids.append((lo_a + hi_a) * 0.5)
	for a in range(P.size()):
		var ca := mids[a]
		for b in range(a + 1, P.size()):
			var cb := mids[b]
			if Vector2(ca.x - cb.x, ca.z - cb.z).length() < 1.6:
				var ga := grp[a]
				var gb := grp[b]
				if ga != gb:
					for c in range(P.size()):
						if grp[c] == gb:
							grp[c] = ga
	var box := {}
	for a in range(P.size()):
		var g := grp[a]
		var lo_p: Vector3 = (P[a] as Array)[0]
		var hi_p: Vector3 = (P[a] as Array)[1]
		if not box.has(g):
			box[g] = [lo_p, hi_p]
		else:
			var bb: Array = box[g]
			var lo_b: Vector3 = bb[0]
			var hi_b: Vector3 = bb[1]
			bb[0] = lo_b.min(lo_p)
			bb[1] = hi_b.max(hi_p)
	var out: Array = []
	for g: int in box.keys():
		var lo: Vector3 = (box[g] as Array)[0]
		var hi: Vector3 = (box[g] as Array)[1]
		out.append([(lo.x + hi.x) * 0.5, (lo.z + hi.z) * 0.5, hi.y, lo.y, maxf(hi.x - lo.x, hi.z - lo.z)])
	return out


## THE STAND-INS OUT, THE VALLEY'S PLANTS IN: every stand-in surface of the packs' pieces is hidden (its batch's meta
## "standin"), and for each lot of that piece each clump gives one planting: [x, y, z, kind, height, seed] in the world,
## the kind "orchard" (an orchard's rows), "shade" (its tall trees), "tree" (a yard's tree), "conifer" (a cypress) or
## "flowers" (a bed, a box; at the height it stood). oidong/ov_flora.gd plants them from the valley's library. The node's
## meta "standins" counts the surfaces hidden
static func swap_standins(city: KratorMultikitCity, node: Node3D, packed: Array) -> Array:
	var by := {}
	for L_v: Variant in packed:
		var L: Dictionary = L_v
		var pid := "%s:%s#0" % [str(L["kit"]), str(L["key"])]
		if not by.has(pid):
			by[pid] = []
		(by[pid] as Array).append(L)
	var planted: Array = []
	var hidden := 0
	var bld := node.get_node_or_null("Buildings")
	for c: Node in (bld.get_children() if bld != null else []):
		var mmi := c as MultiMeshInstance3D
		if mmi == null or not mmi.has_meta("krator_proto"):
			continue
		var pid := str(mmi.get_meta("krator_proto"))
		var key := pid.get_slice(":", 1).get_slice("#", 0)
		if not city.protos.has(pid):
			continue
		var si := int(str(mmi.name).get_slice("_s", str(mmi.name).get_slice_count("_s") - 1))
		var surfs: Array = (city.protos[pid] as Dictionary)["surfaces"]
		if si < 0 or si >= surfs.size():
			continue
		var whole: Dictionary = STANDIN_WHOLE.get(key, {})
		var is_fam := STANDIN_FAMS.has(str((surfs[si] as Dictionary).get("fam", ""))) and not STANDIN_NOT.has(key) and whole.is_empty()
		var is_whole := not whole.is_empty() and (whole["hide"] as Array).has(si)
		if not is_fam and not is_whole:
			continue
		mmi.visible = false
		mmi.set_meta("standin", true)
		hidden += 1
		if is_whole and not (whole["from"] as Array).has(si):
			continue
		var arrs: Array = (surfs[si] as Dictionary)["arrays"]
		var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arrs[Mesh.ARRAY_INDEX] if arrs[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(verts.size()))
		var cl := clumps(verts, ix)
		for L_v: Variant in (by.get(pid, []) as Array):
			var L: Dictionary = L_v
			var xf := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
			var lot_seed := str(L["id"]).hash() & 0xFFFF
			for q_v: Variant in cl:
				var q: Array = q_v
				var top := float(q[2])
				var bottom := float(q[3])
				var kind := "flowers"
				var base := 0.0
				if is_whole:
					kind = "orchard" if top < 5.0 else "shade"
				elif top - bottom > 1.9 and bottom < 0.9 and float(q[4]) < 0.55 * (top - bottom):
					kind = "conifer"
				elif top > 2.4 and top - bottom > 1.4:
					kind = "tree"
					base = 0.0 if bottom < 4.0 else bottom - 0.6        # a tree on a terrace or a roof stands at its own height
				else:
					base = maxf(0.0, bottom - 0.15)
				var p := xf * Vector3(float(q[0]), base, float(q[1]))
				planted.append([p.x, p.y, p.z, kind, top - base, lot_seed])
	node.set_meta("standins", hidden)
	return planted


## a trim material's saffron copy
static func saffron_of(m0: Material) -> Material:
	if m0 is ShaderMaterial:
		var sm := (m0 as ShaderMaterial).duplicate() as ShaderMaterial
		var cut := sm.shader == KratorKmat.LIB_CUTOUT
		sm.set_shader_parameter("tint", false)
		sm.set_shader_parameter("has_albedo", cut)
		sm.set_shader_parameter("colour", SAFFRON * (1.8 if cut else 1.0))
		return sm
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(SAFFRON.x, SAFFRON.y, SAFFRON.z).linear_to_srgb()
	bm.roughness = 0.85
	if m0 is BaseMaterial3D:
		bm.cull_mode = (m0 as BaseMaterial3D).cull_mode
	return bm


## the fields of every hamlet as one mesh on the ground (4 m quads, a hand over it), on Esper's plot shader: UV metres
## along the plot's width and depth (its rows), CUSTOM0.x the crop (0 fallow, 1 fodder, 2 grain).
## A plot marked terraced (its seventh number 1: on ground that falls over 1.6 m) is cut into TERRACES: level steps
## across the fall, about 1.1 m apart, each a strip of the field level with the highest ground under it, standing on
## dry-stone risers that go down into the ground on every side (the kit's "rubble", in one mesh, the node "Terraces" under the fields). The fields' meta
## "terraced" counts those plots, "steps" their steps
static func build_fields(parent: Node3D, plots: Array, height_fn: Callable) -> MeshInstance3D:
	if plots.is_empty():
		return null
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var CU := PackedFloat32Array()
	var I := PackedInt32Array()
	var walls := {}
	var terraced := 0
	var steps := 0
	for p_v: Variant in plots:
		var p: Array = p_v
		var ry := float(p[2])
		var ux := Vector2(cos(ry), -sin(ry))
		var uz := Vector2(sin(ry), cos(ry))
		var w := float(p[3])
		var d := float(p[4])
		if p.size() > 6 and int(p[6]) == 1:
			terraced += 1
			var c0 := Vector2(float(p[0]), float(p[1]))
			var fx := float(height_fn.call(c0.x + ux.x * w * 0.4, c0.y + ux.y * w * 0.4)) - float(height_fn.call(c0.x - ux.x * w * 0.4, c0.y - ux.y * w * 0.4))
			var fz := float(height_fn.call(c0.x + uz.x * d * 0.4, c0.y + uz.y * d * 0.4)) - float(height_fn.call(c0.x - uz.x * d * 0.4, c0.y - uz.y * d * 0.4))
			var along_x := absf(fx) > absf(fz)            # the ground falls along the plot's width: the steps are cut across it
			var span := w if along_x else d
			var ns := clampi(int(maxf(absf(fx), absf(fz)) * 1.25 / 1.1) + 1, 2, 9)
			for s in range(ns):
				var t0 := -span * 0.5 + span * float(s) / float(ns)
				var t1 := t0 + span / float(ns)
				var a0 := t0 if along_x else -w * 0.5
				var a1 := t1 if along_x else w * 0.5
				var b0 := -d * 0.5 if along_x else t0
				var b1 := d * 0.5 if along_x else t1
				# a step is FILL: level with the highest ground under it, so no part of it lies under the ground (a step at the
				# mean height was half buried: the ground showed through it in wedges); its risers stand on its low sides
				var lvl := -INF
				var low := INF
				for i in range(5):
					for j in range(5):
						var q := c0 + ux * lerpf(a0, a1, float(i) / 4.0) + uz * lerpf(b0, b1, float(j) / 4.0)
						var gh := float(height_fn.call(q.x, q.y))
						lvl = maxf(lvl, gh)
						low = minf(low, gh)
				var top := lvl + 0.06
				var bot := low - 0.5
				var T: Array = []
				var B: Array = []
				var base := V.size()
				for e: Array in [[a0, b0], [a1, b0], [a1, b1], [a0, b1]]:
					var q := c0 + ux * float(e[0]) + uz * float(e[1])
					T.append(Vector3(q.x, top, q.y))
					B.append(Vector3(q.x, bot, q.y))
					V.append(Vector3(q.x, top, q.y))
					N.append(Vector3.UP)
					UV.append(Vector2(float(e[0]) + w * 0.5, float(e[1]) + d * 0.5))
					CU.append_array([float(p[5]), 0.0, 0.0, 0.0])
				I.append_array([base, base + 1, base + 3, base + 1, base + 2, base + 3])
				var mid := ((T[0] as Vector3) + (T[2] as Vector3) + (B[0] as Vector3) + (B[2] as Vector3)) * 0.25
				for e in range(4):
					Kit.face(walls, "rubble", [T[e], T[(e + 1) % 4], B[(e + 1) % 4], B[e]], mid)
				steps += 1
			continue
		var nu := maxi(2, int(ceil(w / 4.0)))
		var nv := maxi(2, int(ceil(d / 4.0)))
		var base := V.size()
		for j in range(nv + 1):
			for i in range(nu + 1):
				var uu := -w * 0.5 + w * float(i) / float(nu)
				var vv := -d * 0.5 + d * float(j) / float(nv)
				var q := Vector2(float(p[0]), float(p[1])) + ux * uu + uz * vv
				V.append(Vector3(q.x, float(height_fn.call(q.x, q.y)) + 0.05, q.y))
				N.append(Vector3.UP)
				UV.append(Vector2(uu + w * 0.5, vv + d * 0.5))
				CU.append_array([float(p[5]), 0.0, 0.0, 0.0])
		for j in range(nv):
			for i in range(nu):
				var a := base + j * (nu + 1) + i
				I.append_array([a, a + 1, a + nu + 1, a + 1, a + nu + 2, a + nu + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_CUSTOM0] = CU
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mat := ShaderMaterial.new()
	mat.shader = FIELD_SHADER
	var root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	for e: Array in [["soil_albedo", "albedo.jpg"], ["soil_normal", "normal.jpg"]]:
		var img := Image.new()
		if img.load(root + "/core/materials/library/earth.floor.packed/" + str(e[1])) == OK:
			img.generate_mipmaps(str(e[0]) == "soil_normal")
			mat.set_shader_parameter(str(e[0]), ImageTexture.create_from_image(img))
	# the valley's crops: young barley and the ripening oat, the dark turned earth between
	mat.set_shader_parameter("wet_soil", Vector3(0.30, 0.22, 0.15))
	mat.set_shader_parameter("lucerne", Vector3(0.085, 0.22, 0.04))
	mat.set_shader_parameter("grain", Vector3(0.36, 0.31, 0.07))
	mat.set_shader_parameter("weeds", Vector3(0.13, 0.20, 0.06))
	var mi := MeshInstance3D.new()
	mi.name = "Fields"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("plots", plots.size())
	mi.set_meta("terraced", terraced)
	mi.set_meta("steps", steps)
	parent.add_child(mi)
	if not walls.is_empty():
		var wm := MeshInstance3D.new()
		wm.name = "Terraces"
		wm.mesh = Kit.mesh_of(walls)
		mi.add_child(wm)
	return mi


## Where a dairy's two yaks stand: along its back wall, else past one end of it; the first of the three that is clear of
## every other lot and field and gentle enough to stand on (never the front: the door and the lane are there).
## Returns [Vector3(x, yaw, z), ...], or [] with no such place
static func dairy_yard(L: Dictionary, lots: Array, plots: Array, height_fn: Callable) -> Array:
	const REACH := 1.5          # half a yak's length, and a little
	var c := Vector2(float(L["x"]), float(L["z"]))
	var ry := float(L.get("ry", 0.0))
	var ux := Vector2(cos(ry), -sin(ry))
	var uz := Vector2(sin(ry), cos(ry))
	var others: Array = plot_boxes(plots)
	for o_v: Variant in lots:
		var o: Dictionary = o_v
		if is_same(o, L):
			continue
		var sz := size_of(str(o["key"])) if SIZE.has(str(o["key"])) or Kit.DEFS.has(str(o["key"])) else [2.0, 2.0]
		others.append([float(o["x"]), float(o["z"]), float(o.get("ry", 0.0)), float(o.get("w", sz[0])) * 0.5, float(o.get("d", sz[1])) * 0.5])
	# each place: two of [across, back to front, turn], in the dairy's own frame (its walls, eaves and cheese rack reach
	# x -4.3 to 5.8 and z -3.1 to 3.9)
	for place: Array in [
		[[-2.3, -4.9, PI * 0.5 - 0.15], [2.0, -5.2, PI * 0.5 + 0.25]],
		[[-6.2, -1.7, 0.15], [-7.9, 0.9, PI - 0.2]],
		[[7.4, -1.7, 0.15], [9.1, 0.9, PI - 0.2]],
	]:
		var out: Array = []
		for q: Array in place:
			var p := c + ux * float(q[0]) + uz * float(q[1])
			var clear := true
			for b_v: Variant in others:
				var b: Array = b_v
				var dv := p - Vector2(float(b[0]), float(b[1]))
				var a := float(b[2])
				if absf(dv.dot(Vector2(cos(a), -sin(a)))) < float(b[3]) + REACH and absf(dv.dot(Vector2(sin(a), cos(a)))) < float(b[4]) + REACH:
					clear = false
					break
			if clear and height_fn.is_valid():
				var f := _footing(height_fn, p, ux, uz, 1.0, 1.0)
				clear = f.y - f.x < 1.2
			if not clear:
				break
			out.append(Vector3(p.x, ry + float(q[2]), p.y))
		if out.size() == place.size():
			return out
	return []


## Populates live peaceful 1K-PBR Oidong animals inside the hamlets' yards (`xa_fishponds`, `xa_apiary`,
## `xa_corral`, `xa_pens`, `ov_byre`, `xa_dairy`, `xa_orchard_plot`, `xa_ghat`) under `people_root`
## (`0` changes to `hamlets_node` / `OidongKit` batch counts, `0` predators/aggression per `oidong/NOTES.md`).
static func populate_hamlet_fauna(
	people_root: Node3D,
	lots: Array,
	height_fn: Callable,
	lake_fn: Callable = Callable(),
	plots: Array = []
) -> Dictionary:
	if people_root == null or lots.is_empty():
		return {"fauna_lib": null, "node": null, "total": 0, "by_species": {}}
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var tex_cache := {}
	var tex_fn := func(abs_p: String, role: String) -> Texture2D:
		var k := abs_p + "|" + role
		if tex_cache.has(k):
			return tex_cache[k]
		var t: Texture2D = KratorCook.texture_file(abs_p, role) if FileAccess.file_exists(abs_p) else null
		tex_cache[k] = t
		return t

	var flib := XaFauna.new()
	flib.use_rigs = true
	flib.ensure_materials(repo + "/core/materials/library/", tex_fn)

	var holder := Node3D.new()
	holder.name = "HamletYardFauna"
	people_root.add_child(holder)

	var orchard_i := 0
	for li: int in range(lots.size()):
		var L: Dictionary = lots[li]
		var key := str(L.get("key", ""))
		var cx := float(L.get("x", 0.0))
		var cy := float(L.get("y", 0.0))
		var cz := float(L.get("z", 0.0))
		var ry := float(L.get("ry", 0.0))
		var ux := Vector2(cos(ry), -sin(ry))
		var uz := Vector2(sin(ry), cos(ry))

		match key:
			"xa_fishponds":
				# Pastel Oidong lotus carp schooling inside the terraced fishpond basins
				for ci: int in range(4):
					var ox := (float(ci % 2) * 2.0 - 1.0) * 4.2
					var oz := (float(ci / 2) * 2.0 - 1.0) * 3.4
					var p2 := Vector2(cx, cz) + ux * ox + uz * oz
					var gy := float(height_fn.call(p2.x, p2.y)) if height_fn.is_valid() else cy
					var carp := flib.spawn_perched_at(holder, "lotus_carp", Vector3(p2.x, maxf(cy + 0.36, gy + 0.22), p2.y), ry + float(ci) * 1.4, 0.96 + float(ci % 2) * 0.10)
					if carp != null:
						var last_rec: Dictionary = flib._actors[flib._actors.size() - 1]
						last_rec["habitat"] = "flutter"
						last_rec["roam_r"] = 1.6
						last_rec["speed"] = 0.55
			"xa_apiary":
				# Docile terrace honeybees & dusk petal-moths foraging over the monastery/hamlet beehives
				for bi: int in range(4):
					var ang_b := float(bi) / 4.0 * TAU + 0.3
					var p_b := Vector2(cx, cz) + Vector2(cos(ang_b), sin(ang_b)) * 3.2
					var gy_b := float(height_fn.call(p_b.x, p_b.y)) if height_fn.is_valid() else cy
					var bee := flib.spawn_perched_at(holder, "giant_honeybee", Vector3(p_b.x, gy_b + 1.65 + float(bi % 2) * 0.45, p_b.y), ang_b, 1.05)
					if bee != null:
						var b_rec: Dictionary = flib._actors[flib._actors.size() - 1]
						b_rec["habitat"] = "flutter"
						b_rec["roam_r"] = 2.4
						b_rec["speed"] = 1.45
			"xa_dairy":
				# The dairy is a closed house on its whole lot: its two yaks stand outside, never in its kitchen
				var yard := dairy_yard(L, lots, plots, height_fn)
				for pi: int in range(yard.size()):
					var q: Vector3 = yard[pi]
					var gy_d := float(height_fn.call(q.x, q.z)) if height_fn.is_valid() else cy
					flib.spawn_perched_at(holder, "yak", Vector3(q.x, gy_d, q.z), q.y, 0.94 + float(pi) * 0.08)
			"xa_corral", "xa_pens", "ov_byre":
				# Penned monastery/village dairy yaks & fine-fleece alpacas standing grounded in their yards
				var sp_pen := "yak" if key in ["xa_corral", "ov_byre"] else "alpaca"
				var n_pen := 2 if key == "ov_byre" else 3
				for pi: int in range(n_pen):
					var off := ux * ((float(pi) - 0.8) * 3.4) + uz * (1.8 if (pi % 2 == 0) else -1.6)
					var p_p := Vector2(cx, cz) + off
					var gy_p := float(height_fn.call(p_p.x, p_p.y)) if height_fn.is_valid() else cy
					flib.spawn_perched_at(holder, sp_pen, Vector3(p_p.x, gy_p, p_p.y), ry + float(pi) * 1.15, 0.94 + float(pi % 2) * 0.08)
			"xa_orchard_plot":
				# Blossom petal-moths in every orchard + a docile windfall-browsing Oidong moon bear in every third orchard
				for mi: int in range(2):
					var p_m := Vector2(cx, cz) + ux * (float(mi * 2 - 1) * 5.0)
					var gy_m := float(height_fn.call(p_m.x, p_m.y)) if height_fn.is_valid() else cy
					var moth := flib.spawn_perched_at(holder, "petal_moth", Vector3(p_m.x, gy_m + 2.1, p_m.y), ry + float(mi), 1.06)
					if moth != null:
						var m_rec: Dictionary = flib._actors[flib._actors.size() - 1]
						m_rec["habitat"] = "flutter"
						m_rec["roam_r"] = 2.8
						m_rec["speed"] = 1.15
				if orchard_i % 3 == 0:
					var p_br := Vector2(cx, cz) + uz * 4.5
					var gy_br := float(height_fn.call(p_br.x, p_br.y)) if height_fn.is_valid() else cy
					flib.spawn_perched_at(holder, "moon_bear", Vector3(p_br.x, gy_br, p_br.y), ry + 0.65, 1.02)
				orchard_i += 1
			"xa_ghat":
				# Lake-hamlet shore: Oidong pool deer & rose-crowned mist cranes by the ghat
				for si: int in range(2):
					var sp_sh := "pool_deer" if si == 0 else "mist_crane"
					var p_sh := Vector2(cx, cz) + ux * (9.5 if si == 0 else -9.5) - uz * 3.0
					if lake_fn.is_valid() and not (lake_fn.call(p_sh.x, p_sh.y) as Dictionary).is_empty():
						p_sh -= uz * 5.0
					var gy_sh := float(height_fn.call(p_sh.x, p_sh.y)) if height_fn.is_valid() else cy
					flib.spawn_perched_at(holder, sp_sh, Vector3(p_sh.x, gy_sh, p_sh.y), ry + float(si) * 0.8, 1.04)

	flib.step(0.35, null)
	var counts: Dictionary = flib.species_counts.duplicate()
	var tot := 0
	for k: String in counts.keys():
		tot += int(counts[k])
	holder.set_meta("fauna_total", tot)
	holder.set_meta("fauna_by_species", counts)
	return {"fauna_lib": flib, "node": holder, "total": tot, "by_species": counts}
