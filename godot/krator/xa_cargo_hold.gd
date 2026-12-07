extends RefCounted
## A BOAT'S HOLD (2026-12-05; the owner: "a cargo ferry that is a bit larger and wired up to store + load/unload trade
## goods"). Plain data and pure rules, no nodes: what is stowed in a hold, where each pack lies, and the porters' work
## of moving packs between the hold and a quay's stock. The Xanadu cargo ferry (xa_cargo_ferry.gd) carries one and draws
## its packs from it; any host with a stock Dictionary (a sim place's "stock": good -> units) can load and unload it.
##
## THE UNIT is one pack as a porter carries it: a sack of grain (50 kg), a bale of silk, a jar of honey (KG and PACK
## below: realistic logistics, goods by weight, every container bounded). A hold is bounded twice: by weight (cap_kg, the
## boat's burden) and by room (the packs must stow: a box of floor and height, laid out on a 0.2 m grid). A pack rests on
## the floor or on packs that bear it (a sack bears a sack; nothing goes on a jar, a basket or a casket), at least half its
## footprint on the highest of what is under it; packs never interpenetrate. Loading puts each pack at the lowest place it
## can go (a tier at a time, from the middle of the hold fore and aft: the trim); unloading takes the highest pack of that
## good with nothing on it, and when every pack of that good is buried the hold is restowed with that good on top.
## Units are whole: a quay with 0.6 of a sack loads nothing; what leaves one store arrives in the other, exactly (the
## ledger's residual stays 0).
##
##   var hold := XaCargoHold.new(14000.0, Vector3(-1.3, -0.45, -3.2), Vector3(1.3, 1.3, 4.0))
##   hold.load_now(quay_stock, "grain", 20)      -> how many were stowed (bounded by the quay, the weight, the room)
##   hold.unload_now(quay_stock, "grain", 5)     -> how many were landed
##   var order := XaCargoHold.order({"tea": 10}, {"grain": 20})   # unload, then load
##   hold.work(quay_stock, order, dt)            -> packs moved this step, at the porters' pace; XaCargoHold.order_done(order)
##   hold.stock                                  good -> units aboard (add it to a ledger's totals: add_to_totals)
##   hold.packs                                  [{good, kind, cx, cz, y}] in stowage order; pack_box(p) its box in the hull's frame
##   hold.check()                                [] when every rule above holds; the faults otherwise
##   hold.to_dict() / XaCargoHold.from_dict(d)   the save

const CELL := 0.2          # the stowage grid, metres
const EPS := 1e-4

## good -> [pack, kg a unit, packed density kg/m3] (Erehwon's goods: er_sim_layer.GOODS). The owner's rule (2026-12-04,
## godot/krator/CARGO.md on origin/main): every good is a mass with a packed bulk density and a container holds no more
## than its volume takes; the densities are CANONICAL_TRADE_GOOD_MAP's where it has the good (tea 350, cacao 550, silk 350,
## salt 1200, fruit 450, cloth 450, saffron as a highland spice 200), and a unit is what its pack's holding volume
## (PACK's box x fill) takes of it, rounded down (tests/xa_cargo_ferry_test.gd checks each against its pack)
const GOODS := {
	"grain": ["sack", 35.0, 750.0],
	"salt": ["sack", 55.0, 1200.0],
	"cacao": ["sack", 25.0, 550.0],
	"fish": ["basket", 18.0, 600.0],       # salted, in a lidless basket
	"fruit": ["basket", 14.0, 450.0],
	"tea": ["chest", 25.0, 350.0],         # pressed bricks in a chest
	"saffron": ["casket", 1.5, 200.0],
	"silk": ["bale", 60.0, 350.0],         # raw silk, pressed and wrapped
	"brocade": ["bale", 70.0, 450.0],      # bolts wrapped in cloth
	"pottery": ["crate", 32.0, 250.0],     # packed in straw
	"tools": ["box", 37.0, 700.0],         # iron, in an iron-bound box
	"mats": ["roll", 12.0, 150.0],
	"honey": ["jar", 40.0, 1400.0],
	"water": ["jar", 30.0, 1000.0],
}

## pack -> {w: cells across, l: cells along, h: metres high, bears: another pack may rest on it, fill: the share of its box
## that holds the good (a sack's round, a basket's and a jar's walls and shape, a crate's straw)}
const PACK := {
	"sack": {"w": 3, "l": 2, "h": 0.28, "bears": true, "fill": 0.8},
	"basket": {"w": 2, "l": 2, "h": 0.38, "bears": false, "fill": 0.6},
	"chest": {"w": 3, "l": 2, "h": 0.40, "bears": true, "fill": 0.85},
	"casket": {"w": 2, "l": 1, "h": 0.20, "bears": false, "fill": 0.7},
	"bale": {"w": 4, "l": 3, "h": 0.45, "bears": true, "fill": 0.95},
	"crate": {"w": 3, "l": 3, "h": 0.50, "bears": true, "fill": 0.8},
	"box": {"w": 3, "l": 2, "h": 0.30, "bears": true, "fill": 0.85},
	"roll": {"w": 6, "l": 2, "h": 0.28, "bears": true, "fill": 0.75},
	"jar": {"w": 2, "l": 2, "h": 0.52, "bears": false, "fill": 0.45},
}
const PACK_GAP := 0.03     # the drawn pack is its footprint less this (no shared faces between neighbours)

var cap_kg := 0.0
var lo := Vector3.ZERO      # the hold's box in the hull's frame: lo.y the floor, hi.y the highest a pack's top may reach
var hi := Vector3.ZERO
var nx := 0
var nz := 0
var porters := 4            # the hands carrying packs at a stop
var trip_s := 24.0          # one porter's round trip with one pack (quay, gangway, hold ladder and back), seconds
var stock: Dictionary = {}  # good -> units aboard
var packs: Array = []       # [{good, kind, cx, cz, y}] in stowage order; y over the floor
var heights := PackedFloat32Array()   # each cell's top, over the floor
var under := PackedInt32Array()       # the pack whose top is each cell's top (-1 the floor)
var _order_cache: Dictionary = {}


func _init(p_cap_kg: float = 1000.0, p_lo: Vector3 = Vector3(-0.5, 0.0, -0.5), p_hi: Vector3 = Vector3(0.5, 1.0, 0.5)) -> void:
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


# ---------------------------------------------------------------------------------------------------------- the goods
static func has_good(g: String) -> bool:
	return GOODS.has(g)


static func unit_kg(g: String) -> float:
	return float((GOODS[g] as Array)[1]) if GOODS.has(g) else 0.0


static func pack_of(g: String) -> String:
	return str((GOODS[g] as Array)[0]) if GOODS.has(g) else ""


static func kg_m3(g: String) -> float:
	return float((GOODS[g] as Array)[2]) if GOODS.has(g) else 0.0


## what a pack of this kind holds, m3: its drawn box (the footprint less PACK_GAP, its height) times its fill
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


## the hold's goods added into a ledger's totals (good -> units), as a sim's _sum_goods counts a caravan's cargo
func add_to_totals(tot: Dictionary) -> void:
	for g: String in stock.keys():
		tot[g] = float(tot.get(g, 0.0)) + float(stock[g])


# ---------------------------------------------------------------------------------------------------------- stowage
## a pack's box in the hull's frame: {"c": centre, "s": size} (the grid's footprint, the pack's height)
func pack_box(p: Dictionary) -> Dictionary:
	var P: Dictionary = PACK[str(p["kind"])]
	var w := float(P["w"]) * CELL
	var l := float(P["l"]) * CELL
	var h := float(P["h"])
	var c := Vector3(lo.x + float(p["cx"]) * CELL + w * 0.5, lo.y + float(p["y"]) + h * 0.5, lo.z + float(p["cz"]) * CELL + l * 0.5)
	return {"c": c, "s": Vector3(w, h, l)}


## the origins a pack of this kind may take, best first: nearest the hold's middle fore and aft (the trim), then the sides
## before the middle athwartships (a tier fills out to the skin)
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


## where a pack of this kind would rest, or {} when it cannot be stowed: the lowest place first, the best origin among equals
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


## one pack of g stowed; false when g is not a good, the weight would pass the burden, or there is no room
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


## every cell's top and what lies there, from the packs as they are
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


## nothing rests on pack i
func is_free(i: int) -> bool:
	var p: Dictionary = packs[i]
	var top := float(p["y"]) + float((PACK[str(p["kind"])] as Dictionary)["h"])
	for j in packs.size():
		if j != i and float((packs[j] as Dictionary)["y"]) >= top - EPS and _overlap_xz(p, packs[j]):
			return false
	return true


## the pack of g to take next: the highest free one (the last stowed among equals), or -1
func _take_index(g: String) -> int:
	var best := -1
	for i in packs.size():
		var p: Dictionary = packs[i]
		if str(p["good"]) != g or not is_free(i):
			continue
		if best < 0 or float(p["y"]) >= float((packs[best] as Dictionary)["y"]) - EPS:
			best = i
	return best


## the hold stowed again, the packs in this order (g's last, so they come out on top); false (and nothing changed) when they
## would not all stow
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


## one pack of g taken out (the highest free one; the hold restowed if all of them are buried); false when none aboard or
## they cannot be got at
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


# ---------------------------------------------------------------------------------------------------------- the quay
## up to n units of g moved from a quay's stock into the hold, whole packs; -> how many
func load_now(quay: Dictionary, g: String, n: int) -> int:
	var moved := 0
	while moved < n and float(quay.get(g, 0.0)) >= 1.0 - EPS:
		if not try_stow(g):
			break
		quay[g] = float(quay[g]) - 1.0
		moved += 1
	return moved


## up to n units of g moved from the hold onto a quay's stock; -> how many
func unload_now(quay: Dictionary, g: String, n: int) -> int:
	var moved := 0
	while moved < n:
		if not take_one(g):
			break
		quay[g] = float(quay.get(g, 0.0)) + 1.0
		moved += 1
	return moved


## a stop's work: what to land and what to take on (good -> units), landed first
static func order(land: Dictionary = {}, take_on: Dictionary = {}) -> Dictionary:
	return {"unload": land.duplicate(), "load": take_on.duplicate(), "short": {}, "t": 0.0, "moved": 0}


static func order_done(o: Dictionary) -> bool:
	return (o["unload"] as Dictionary).is_empty() and (o["load"] as Dictionary).is_empty()


## the porters' work for dt seconds: a pack moved each trip_s / porters; -> packs moved. A line that cannot go on (nothing
## aboard or on the quay, the burden reached, no room) is dropped into o["short"] with what was left of it.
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


# ---------------------------------------------------------------------------------------------------------- the rules, the save
## the faults in the hold as it stands ([] when it is sound): bounds, overlaps, support, burden, and the stock against the packs
func check() -> Array:
	var bad: Array = []
	var counted := {}
	for i in packs.size():
		var p: Dictionary = packs[i]
		var g := str(p["good"])
		var kind := str(p["kind"])
		if not GOODS.has(g) or pack_of(g) != kind:
			bad.append("pack %d: %s is not a good in a %s" % [i, g, kind])
			continue
		counted[g] = float(counted.get(g, 0.0)) + 1.0
		var P: Dictionary = PACK[kind]
		var y := float(p["y"])
		if int(p["cx"]) < 0 or int(p["cz"]) < 0 or int(p["cx"]) + int(P["w"]) > nx or int(p["cz"]) + int(P["l"]) > nz or y < -EPS \
				or lo.y + y + float(P["h"]) > hi.y + EPS:
			bad.append("pack %d (%s) out of the hold" % [i, g])
		# support: on the floor, or at least half its footprint on the tops of packs that bear it, none of them higher
		if y > EPS:
			var on := 0
			var cells := int(P["w"]) * int(P["l"])
			for j in packs.size():
				if j == i:
					continue
				var q: Dictionary = packs[j]
				if not _overlap_xz(p, q):
					continue
				var Q: Dictionary = PACK[str(q["kind"])]
				var qy := float(q["y"])
				var qt := qy + float(Q["h"])
				if qt > y + EPS and qy < y + float(P["h"]) - EPS:
					bad.append("packs %d and %d (%s, %s) interpenetrate" % [i, j, g, str(q["good"])])
				elif absf(qt - y) < EPS:
					if not bool(Q["bears"]):
						bad.append("pack %d (%s) rests on a %s" % [i, g, str(q["kind"])])
					var ox := mini(int(p["cx"]) + int(P["w"]), int(q["cx"]) + int(Q["w"])) - maxi(int(p["cx"]), int(q["cx"]))
					var oz := mini(int(p["cz"]) + int(P["l"]), int(q["cz"]) + int(Q["l"])) - maxi(int(p["cz"]), int(q["cz"]))
					on += ox * oz
			if on * 2 < cells:
				bad.append("pack %d (%s) floats: %d of %d cells borne" % [i, g, on, cells])
		else:
			for j in range(i + 1, packs.size()):
				var q2: Dictionary = packs[j]
				if float(q2["y"]) < float(P["h"]) - EPS and _overlap_xz(p, q2):
					bad.append("packs %d and %d (%s, %s) interpenetrate" % [i, j, g, str(q2["good"])])
	if kg() > cap_kg + EPS:
		bad.append("%.1f kg over the burden of %.1f" % [kg(), cap_kg])
	for g: String in counted.keys():
		if absf(float(counted[g]) - units(g)) > EPS:
			bad.append("%s: %d packs, %.2f in the stock" % [g, int(counted[g]), units(g)])
	for g: String in stock.keys():
		if not counted.has(g) and units(g) > EPS:
			bad.append("%s: %.2f in the stock, no packs" % [g, units(g)])
	return bad


func to_dict() -> Dictionary:
	var ps: Array = []
	for p: Dictionary in packs:
		ps.append([p["good"], p["cx"], p["cz"], p["y"]])
	return {"cap_kg": cap_kg, "lo": [lo.x, lo.y, lo.z], "hi": [hi.x, hi.y, hi.z], "porters": porters, "trip_s": trip_s, "packs": ps}


static func from_dict(d: Dictionary) -> RefCounted:
	var a: Array = d["lo"]
	var b: Array = d["hi"]
	var h = load("res://krator/xa_cargo_hold.gd").new(float(d["cap_kg"]), Vector3(a[0], a[1], a[2]), Vector3(b[0], b[1], b[2]))
	h.porters = int(d.get("porters", 4))
	h.trip_s = float(d.get("trip_s", 24.0))
	for r: Array in d["packs"]:
		var g := str(r[0])
		h.packs.append({"good": g, "kind": pack_of(g), "cx": int(r[1]), "cz": int(r[2]), "y": float(r[3])})
		h.stock[g] = float(h.stock.get(g, 0.0)) + 1.0
	h._regrid()
	return h
