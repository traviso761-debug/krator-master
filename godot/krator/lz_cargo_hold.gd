extends RefCounted
## THE LIZARDMAN ALLOTMENT HOLD (2026-12-06): plain data and pure stowage rules (no nodes) for the Lizardmen's Rift lake
## and terminal-sea cargo ferry (godot/krator/lz_cargo_ferry.gd). Models the Interpreters' quarterly Allotment and Ley
## Relic transfers across Gila's Lake, the Western Terminal Sea Narrows, and the Eastern Terminal Sea (LZ_TUNE.goods,
## LIZARDMEN-CENSUS.md section 5.2), obeying CARGO.md (real packed densities, container capacities, whole packs, zero
## ledger residual) and strict Lizardman material laws (plaited reed sacks, split-cane creels, bone-and-cane ingot
## cradles, oxblood lacquer chests, spiral-eye relic coffers, coiled clay jars — zero burlap, cotton or ferrous iron).
##
## A hold is bounded twice: by burden (cap_kg) and by room (a 0.2 m stowage grid inside [lo, hi]). Each pack rests on the
## hold's ceiling or at least half its footprint on load-bearing packs (nothing stows on a creel, a clay jar or a relic
## coffer); packs never interpenetrate. Loading fills a tier at a time from the middle of the hold fore and aft (trim) and
## out to the chine; unloading takes the highest free pack of a good, restowing the hold when every pack of that good lies
## buried beneath later cargo.

const CELL := 0.2          # stowage grid, metres
const EPS := 1e-4

## good -> [pack_kind, unit_kg, kg_m3] (LZ_TUNE.goods + fresh water for hypersaline crossings; densities match
## CANONICAL_TRADE_GOOD_MAP in godot/krator/item_catalog.gd: copper 5000, bronze 4800, tin 4500, salt 1200, grain 750,
## relics 600). Every unit_kg lies within [0.70, 1.00] of pack_m3(kind) * kg_m3 (verified by tests/lz_watercraft_test.gd).
const GOODS := {
	"grain": ["reed_sack", 35.0, 750.0],          # bamboo-rice & ashmillet in plaited marsh-reed sacks
	"salt": ["reed_sack", 55.0, 1200.0],          # Skink halite in reed sacks
	"evaporites": ["reed_sack", 50.0, 1100.0],    # Gila potash & soda crusts
	"produce": ["reed_sack", 25.0, 550.0],        # Rift yam & frill-greens
	"fish": ["creel", 18.0, 600.0],               # salted Rift fish in lidless split-cane creels
	"lakecake": ["slab_bale", 65.0, 420.0],       # pressed Gila algal cakes corded in reed matting
	"meat_hide": ["slab_bale", 54.0, 350.0],      # cured hexapod/beast hides & dried meat
	"copper": ["ingot_cradle", 64.0, 5000.0],     # Tuatara malachite/copper ingots in bone-and-cane cradles
	"tin": ["ingot_cradle", 58.0, 4500.0],        # Komodo & Iguana cassiterite pigs
	"bronze": ["ingot_cradle", 60.0, 4800.0],     # Basilisk cast bronze ingots & Kula Coil gifts
	"bronze_ware": ["lacquer_chest", 36.0, 650.0],# lamellae, ge heads & clapperless bells in lacquered chests
	"bone": ["bone_bundle", 24.0, 420.0],         # lashed hexapod ribs, horns & sorted bone stock
	"reed_lacquer": ["reed_roll", 13.5, 160.0],   # rolled woven mats & lacquer tubes
	"relics": ["relic_coffer", 16.0, 600.0],      # spiral-eye oxblood & bronze Coil reliquary coffers (never stacked upon)
	"water": ["clay_jar", 29.0, 1000.0],          # coiled whorl clay jars of fresh beck water
}

## pack_kind -> {w: cells across, l: cells along, h: metres high, bears: whether packs may rest atop it, fill: internal share}
const PACK := {
	"reed_sack": {"w": 3, "l": 2, "h": 0.28, "bears": true, "fill": 0.80},
	"creel": {"w": 2, "l": 2, "h": 0.38, "bears": false, "fill": 0.60},
	"slab_bale": {"w": 4, "l": 3, "h": 0.42, "bears": true, "fill": 0.90},
	"ingot_cradle": {"w": 2, "l": 2, "h": 0.22, "bears": true, "fill": 0.45},
	"lacquer_chest": {"w": 3, "l": 2, "h": 0.36, "bears": true, "fill": 0.80},
	"bone_bundle": {"w": 4, "l": 2, "h": 0.30, "bears": true, "fill": 0.72},
	"reed_roll": {"w": 6, "l": 2, "h": 0.28, "bears": true, "fill": 0.75},
	"relic_coffer": {"w": 2, "l": 2, "h": 0.34, "bears": false, "fill": 0.65},
	"clay_jar": {"w": 2, "l": 2, "h": 0.50, "bears": false, "fill": 0.45},
}
const PACK_GAP := 0.03     # clearance between neighbouring packs so faces never z-fight

var cap_kg := 0.0
var lo := Vector3.ZERO
var hi := Vector3.ZERO
var nx := 0
var nz := 0
var porters := 5            # odd-count Drover/Bulwark hands working the slip
var trip_s := 22.0          # one porter's round trip (slip, brow, hold ladder and back), seconds
var stock: Dictionary = {}  # good -> whole pack units aboard
var packs: Array = []       # [{good, kind, cx, cz, y}] in stowage order; y over lo.y
var heights := PackedFloat32Array()
var under := PackedInt32Array()
var _order_cache: Dictionary = {}


func _init(p_cap_kg: float = 15000.0, p_lo: Vector3 = Vector3(-0.5, 0.0, -0.5), p_hi: Vector3 = Vector3(0.5, 1.0, 0.5)) -> void:
	cap_kg = p_cap_kg
	lo = p_lo
	hi = p_hi
	nx = int(floor((hi.x - lo.x) / CELL + EPS))
	nz = int(floor((hi.z - lo.z) / CELL + EPS))
	_reset_grid()


func _reset_grid() -> void:
	heights = PackedFloat32Array()
	heights.resize(nx * nz)
	heights.fill(0.0)
	under = PackedInt32Array()
	under.resize(nx * nz)
	under.fill(-1)


static func has_good(g: String) -> bool:
	return GOODS.has(g)


static func unit_kg(g: String) -> float:
	return float((GOODS[g] as Array)[1]) if GOODS.has(g) else 0.0


static func pack_of(g: String) -> String:
	return str((GOODS[g] as Array)[0]) if GOODS.has(g) else ""


static func kg_m3(g: String) -> float:
	return float((GOODS[g] as Array)[2]) if GOODS.has(g) else 0.0


static func pack_m3(kind: String) -> float:
	var P: Dictionary = PACK[kind]
	return (float(P["w"]) * CELL - PACK_GAP) * float(P["h"]) * (float(P["l"]) * CELL - PACK_GAP) * float(P["fill"])


func units(g: String) -> float:
	return float(stock.get(g, 0.0))


func kg() -> float:
	var t := 0.0
	for g: String in stock.keys():
		t += float(stock[g]) * unit_kg(g)
	return t


func room_kg() -> float:
	return cap_kg - kg()


func count() -> int:
	return packs.size()


func add_to_totals(tot: Dictionary) -> void:
	for g: String in stock.keys():
		tot[g] = float(tot.get(g, 0.0)) + float(stock[g])


func pack_box(p: Dictionary) -> Dictionary:
	var P: Dictionary = PACK[str(p["kind"])]
	var w := float(P["w"]) * CELL
	var l := float(P["l"]) * CELL
	var h := float(P["h"])
	var c := Vector3(lo.x + float(p["cx"]) * CELL + w * 0.5, lo.y + float(p["y"]) + h * 0.5, lo.z + float(p["cz"]) * CELL + l * 0.5)
	return {"c": c, "s": Vector3(w, h, l)}


func _origins(kind: String) -> Array:
	if _order_cache.has(kind):
		return _order_cache[kind]
	var P: Dictionary = PACK[kind]
	var w: int = P["w"]
	var l: int = P["l"]
	var out: Array = []
	for cz in nz - l + 1:
		for cx in nx - w + 1:
			out.append(Vector2i(cx, cz))
	var mz := float(nz) * 0.5
	var mx := float(nx) * 0.5
	out.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da := absf(float(a.y) + float(l) * 0.5 - mz)
		var db := absf(float(b.y) + float(l) * 0.5 - mz)
		if absf(da - db) > EPS:
			return da < db
		var xa := absf(float(a.x) + float(w) * 0.5 - mx)
		var xb := absf(float(b.x) + float(w) * 0.5 - mx)
		if absf(xa - xb) > EPS:
			return xa > xb
		return a.x < b.x)
	_order_cache[kind] = out
	return out


func _find(kind: String) -> Dictionary:
	var P: Dictionary = PACK[kind]
	var w: int = P["w"]
	var l: int = P["l"]
	var h: float = P["h"]
	var need := int(ceil(float(w * l) * 0.5))
	var floor_min := INF
	for v in heights:
		floor_min = minf(floor_min, v)
	var best := {}
	var best_y := INF
	for o: Vector2i in _origins(kind):
		var top := 0.0
		var ok := true
		for dz in l:
			for dx in w:
				var k := (o.y + dz) * nx + o.x + dx
				var u := under[k]
				if u >= 0 and not bool((PACK[str((packs[u] as Dictionary)["kind"])] as Dictionary)["bears"]):
					ok = false
					break
				top = maxf(top, heights[k])
			if not ok:
				break
		if not ok or top >= best_y - EPS or lo.y + top + h > hi.y + EPS:
			continue
		var at_top := 0
		for dz in l:
			for dx in w:
				if absf(heights[(o.y + dz) * nx + o.x + dx] - top) < EPS:
					at_top += 1
		if at_top < need:
			continue
		best = {"cx": o.x, "cz": o.y, "y": top}
		best_y = top
		if top <= floor_min + EPS:
			break
	return best


func _place(g: String, kind: String, at: Dictionary) -> void:
	var p := {"good": g, "kind": kind, "cx": int(at["cx"]), "cz": int(at["cz"]), "y": float(at["y"])}
	packs.append(p)
	var P: Dictionary = PACK[kind]
	var top := float(at["y"]) + float(P["h"])
	for dz in int(P["l"]):
		for dx in int(P["w"]):
			var k := (int(at["cz"]) + dz) * nx + int(at["cx"]) + dx
			heights[k] = top
			under[k] = packs.size() - 1


func try_stow(g: String) -> bool:
	if not GOODS.has(g) or kg() + unit_kg(g) > cap_kg + EPS:
		return false
	var kind := pack_of(g)
	var at := _find(kind)
	if at.is_empty():
		return false
	_place(g, kind, at)
	stock[g] = units(g) + 1.0
	return true


func _regrid() -> void:
	_reset_grid()
	for i in packs.size():
		var p: Dictionary = packs[i]
		var P: Dictionary = PACK[str(p["kind"])]
		var top := float(p["y"]) + float(P["h"])
		for dz in int(P["l"]):
			for dx in int(P["w"]):
				var k := (int(p["cz"]) + dz) * nx + int(p["cx"]) + dx
				if top > heights[k] + EPS or under[k] < 0:
					heights[k] = top
					under[k] = i


static func _overlap_xz(a: Dictionary, b: Dictionary) -> bool:
	var A: Dictionary = PACK[str(a["kind"])]
	var B: Dictionary = PACK[str(b["kind"])]
	return int(a["cx"]) < int(b["cx"]) + int(B["w"]) and int(b["cx"]) < int(a["cx"]) + int(A["w"]) \
		and int(a["cz"]) < int(b["cz"]) + int(B["l"]) and int(b["cz"]) < int(a["cz"]) + int(A["l"])


func is_free(i: int) -> bool:
	var p: Dictionary = packs[i]
	var top := float(p["y"]) + float((PACK[str(p["kind"])] as Dictionary)["h"])
	for j in packs.size():
		if j != i and float((packs[j] as Dictionary)["y"]) >= top - EPS and _overlap_xz(p, packs[j]):
			return false
	return true


func _take_index(g: String) -> int:
	var best := -1
	for i in packs.size():
		var p: Dictionary = packs[i]
		if str(p["good"]) != g or not is_free(i):
			continue
		if best < 0 or float(p["y"]) >= float((packs[best] as Dictionary)["y"]) - EPS:
			best = i
	return best


func restow(top_good: String = "") -> bool:
	var keep := packs.duplicate(true)
	var seq: Array = []
	for p: Dictionary in packs:
		if str(p["good"]) != top_good:
			seq.append(p)
	for p: Dictionary in packs:
		if str(p["good"]) == top_good:
			seq.append(p)
	packs = []
	_reset_grid()
	for p: Dictionary in seq:
		var at := _find(str(p["kind"]))
		if at.is_empty():
			packs = keep
			_regrid()
			return false
	
		_place(str(p["good"]), str(p["kind"]), at)
	return true


func take_one(g: String) -> bool:
	if units(g) < 1.0 - EPS:
		return false
	var i := _take_index(g)
	if i < 0:
		if not restow(g):
			return false
		i = _take_index(g)
		if i < 0:
			return false
	packs.remove_at(i)
	_regrid()
	stock[g] = units(g) - 1.0
	if units(g) < EPS:
		stock.erase(g)
	return true


func load_now(quay: Dictionary, g: String, n: int) -> int:
	var moved := 0
	while moved < n and float(quay.get(g, 0.0)) >= 1.0 - EPS:
		if not try_stow(g):
			break
		quay[g] = float(quay[g]) - 1.0
		moved += 1
	return moved


func unload_now(quay: Dictionary, g: String, n: int) -> int:
	var moved := 0
	while moved < n:
		if not take_one(g):
			break
		quay[g] = float(quay.get(g, 0.0)) + 1.0
		moved += 1
	return moved


static func order(land: Dictionary = {}, take_on: Dictionary = {}) -> Dictionary:
	return {"unload": land.duplicate(), "load": take_on.duplicate(), "short": {}, "t": 0.0, "moved": 0}


static func order_done(o: Dictionary) -> bool:
	return (o["unload"] as Dictionary).is_empty() and (o["load"] as Dictionary).is_empty()


func work(quay: Dictionary, o: Dictionary, dt: float) -> int:
	if order_done(o):
		return 0
	o["t"] = float(o["t"]) + maxf(dt, 0.0) * float(porters) / trip_s
	var moved := 0
	while float(o["t"]) >= 1.0 - 1e-6 and not order_done(o):
		var ul: Dictionary = o["unload"]
		var ld: Dictionary = o["load"]
		var done_one := false
		if not ul.is_empty():
			var g: String = ul.keys()[0]
			if unload_now(quay, g, 1) == 1:
				done_one = true
				ul[g] = float(ul[g]) - 1.0
				if float(ul[g]) < 1.0 - EPS:
					ul.erase(g)
			else:
				(o["short"] as Dictionary)["unload:" + g] = ul[g]
				ul.erase(g)
		else:
			var g2: String = ld.keys()[0]
			if load_now(quay, g2, 1) == 1:
				done_one = true
				ld[g2] = float(ld[g2]) - 1.0
				if float(ld[g2]) < 1.0 - EPS:
					ld.erase(g2)
			else:
				(o["short"] as Dictionary)["load:" + g2] = ld[g2]
				ld.erase(g2)
		if done_one:
			o["t"] = float(o["t"]) - 1.0
			moved += 1
			o["moved"] = int(o["moved"]) + 1
	if order_done(o):
		o["t"] = 0.0
	return moved


func check() -> Array:
	var bad: Array = []
	if kg() > cap_kg + EPS:
		bad.append("over burden: %.1f kg > %.1f" % [kg(), cap_kg])
	var counted := {}
	for i in packs.size():
		var p: Dictionary = packs[i]
		var g := str(p["good"])
		var kind := str(p["kind"])
		if not GOODS.has(g) or pack_of(g) != kind:
			bad.append("pack %d: bad good/kind %s/%s" % [i, g, kind])
			continue
		counted[g] = float(counted.get(g, 0.0)) + 1.0
		var P: Dictionary = PACK[kind]
		var w: int = P["w"]
		var l: int = P["l"]
		var h: float = P["h"]
		var cx: int = p["cx"]
		var cz: int = p["cz"]
		var y: float = p["y"]
		if cx < 0 or cz < 0 or cx + w > nx or cz + l > nz or y < -EPS or lo.y + y + h > hi.y + EPS:
			bad.append("pack %d: outside hold" % i)
		if y > EPS:
			var need := int(ceil(float(w * l) * 0.5))
			var sup := 0
			for dz in l:
				for dx in w:
					var cell_x := cx + dx
					var cell_z := cz + dz
					var best_u := -1
					var best_t := 0.0
					for j in packs.size():
						if j == i:
							continue
						var q: Dictionary = packs[j]
						var Q: Dictionary = PACK[str(q["kind"])]
						var qt := float(q["y"]) + float(Q["h"])
						if qt <= y + EPS and int(q["cx"]) <= cell_x and cell_x < int(q["cx"]) + int(Q["w"]) \
								and int(q["cz"]) <= cell_z and cell_z < int(q["cz"]) + int(Q["l"]) and qt > best_t - EPS:
							best_t = qt
							best_u = j
					if best_u >= 0 and absf(best_t - y) < EPS:
						if not bool((PACK[str((packs[best_u] as Dictionary)["kind"])] as Dictionary)["bears"]):
							bad.append("pack %d: rests on non-bearing pack %d" % [i, best_u])
						sup += 1
			if sup < need:
				bad.append("pack %d: unsupported (%d/%d cells)" % [i, sup, need])
		for j in range(i + 1, packs.size()):
			var q2: Dictionary = packs[j]
			if not _overlap_xz(p, q2):
				continue
			var Q2: Dictionary = PACK[str(q2["kind"])]
			var y2 := float(q2["y"])
			if y < y2 + float(Q2["h"]) - EPS and y2 < y + h - EPS:
				bad.append("packs %d and %d overlap" % [i, j])
	for g2: String in stock.keys():
		if absf(float(stock[g2]) - float(counted.get(g2, 0.0))) > EPS:
			bad.append("stock[%s]=%.2f != packs=%d" % [g2, float(stock[g2]), int(counted.get(g2, 0.0))])
	for g3: String in counted.keys():
		if absf(float(stock.get(g3, 0.0)) - float(counted[g3])) > EPS:
			bad.append("counted[%s]=%d missing from stock" % [g3, int(counted[g3])])
	return bad


func to_dict() -> Dictionary:
	return {
		"cap_kg": cap_kg,
		"lo": [lo.x, lo.y, lo.z],
		"hi": [hi.x, hi.y, hi.z],
		"porters": porters,
		"trip_s": trip_s,
		"stock": stock.duplicate(),
		"packs": packs.duplicate(true),
	}


static func from_dict(d: Dictionary) -> RefCounted:
	var a: Array = d["lo"]
	var b: Array = d["hi"]
	var h = load("res://krator/lz_cargo_hold.gd").new(float(d["cap_kg"]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))
	h.porters = int(d.get("porters", 5))
	h.trip_s = float(d.get("trip_s", 22.0))
	h.stock = (d.get("stock", {}) as Dictionary).duplicate()
	h.packs = (d.get("packs", []) as Array).duplicate(true)
	h._regrid()
	return h
