extends RefCounted
## What the wreckage still holds, as plain data: what is in a piece is rolled from what the piece is and where it lies (krator/interact/kloot.gd), so it is
## the same however often one comes back, and what was done to it is kept here by name. A big piece is searched a side at a time, from where one stands.
## Near the towns most sides were stripped long ago, by the same reckoning that thins the wreckage there (kf_trail.gd, "picked").
## A piece is a field entry, [kind, Transform3D, metres across, place] (kf_field.gd). The goods are the trade goods' own ids and unit masses.

const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KLoot := preload("res://krator/interact/kloot.gd")
const Catalog := preload("res://krator/item_catalog.gd")
const LEAST := 0.9                          # metres across: smaller scrap is only scenery
## good -> [its name for one of it, material, how many to a place, kg where the goods map has none (the bar case's own piece)]
const GOODS := {
	"scrapgoods": ["Scrap metal", "steel", 10], "servomotors": ["Servomotor", "steel", 4], "power-relays": ["Power relay", "steel", 4],
	"circuits": ["Circuit board", "steel", 20], "microchips": ["Microchip", "steel", 50], "ancient-alloys": ["Bar of Ancient alloy", "ancient_alloy", 10, 3.7],
	"ancient-sensors": ["Ancient sensor", "steel", 5], "superconductors": ["Superconductor", "steel", 4], "relics": ["Relic", "steel", 4],
	"archaeotech": ["Archaeotech", "ancient_alloy", 4], "processor-cores": ["Processor core", "steel", 10],
}
## kind of piece -> [what it is called, what to expect of it, what is in it: good, weight, how many]
const HOLDS := {
	"hull": ["hull plating", "plate, and what ran behind it", [["scrapgoods", 5, [1, 3]], ["ancient-alloys", 2, [1, 3]], ["ancient-sensors", 1, 1], ["power-relays", 1, 1]]],
	"decks": ["fallen decks", "cabins: whatever people left", [["scrapgoods", 3, [1, 3]], ["circuits", 3, [1, 4]], ["relics", 2, 1], ["archaeotech", 0.4, 1]]],
	"hoop": ["ring frame", "structural alloy", [["scrapgoods", 4, [1, 3]], ["ancient-alloys", 3, [1, 4]]]],
	"duct": ["ducting", "fans and dampers", [["scrapgoods", 4, [1, 2]], ["servomotors", 3, [1, 2]], ["circuits", 1, [1, 2]]]],
	"carcass": ["torn-open module", "machinery and wiring", [["scrapgoods", 2, [1, 3]], ["power-relays", 3, [1, 2]], ["circuits", 3, [1, 5]], ["servomotors", 2, 1], ["superconductors", 0.5, 1]]],
	"tank": ["tank", "valves and lining", [["scrapgoods", 4, [1, 3]], ["ancient-alloys", 2, [1, 2]], ["servomotors", 2, 1]]],
	"slab": ["slab of decking", "mostly scrap", [["scrapgoods", 5, [1, 3]], ["power-relays", 1, 1]]],
	"girder": ["girder", "structural alloy", [["scrapgoods", 4, [1, 3]], ["ancient-alloys", 2, [1, 3]]]],
	"pile": ["heap of wreckage", "anything at all", [["scrapgoods", 4, [1, 4]], ["circuits", 2, [1, 3]], ["power-relays", 1, 1], ["servomotors", 1, 1], ["relics", 1, 1], ["microchips", 1, [2, 10]]]],
	"panel": ["instrument panel", "boards and chips", [["circuits", 4, [1, 3]], ["microchips", 2, [2, 12]], ["ancient-sensors", 0.6, 1]]],
	"beam": ["beam", "mostly scrap", [["scrapgoods", 5, [1, 2]], ["ancient-alloys", 1, 1]]],
	"pipes": ["pipework", "scrap and valves", [["scrapgoods", 5, [1, 2]], ["servomotors", 1, 1]]],
	"bottle": ["pressure bottle", "lining alloy", [["scrapgoods", 3, 1], ["ancient-alloys", 2, 1]]],
	"truss": ["truss", "mostly scrap", [["scrapgoods", 5, [1, 2]], ["ancient-alloys", 1, 1]]],
	"crumple": ["crumpled plate", "mostly scrap", [["scrapgoods", 5, [1, 2]]]],
	"window": ["window frame", "mostly scrap", [["scrapgoods", 4, 1], ["ancient-sensors", 0.4, 1]]],
	"machine": ["machine", "motors and relays", [["servomotors", 4, [1, 2]], ["power-relays", 3, [1, 2]], ["circuits", 2, [1, 3]], ["superconductors", 0.4, 1]]],
	"cable": ["cable run", "relays", [["scrapgoods", 3, [1, 2]], ["power-relays", 2, 1]]],
	# what is fitted inside the wreck (kf_core.gd); nobody has been there before. The last two: how many draws, and what is always there
	"locker": ["locker", "what the crew left", [["scrapgoods", 3, 1], ["circuits", 2, [1, 3]], ["relics", 2, 1], ["ancient-sensors", 0.7, 1]], [1, 2]],
	"console": ["control desk", "boards and chips", [["circuits", 4, [2, 5]], ["microchips", 3, [4, 16]], ["ancient-sensors", 1.5, 1]], [2, 3]],
	"cabinet": ["relay cabinet", "relays, if they were left", [["power-relays", 5, [1, 2]], ["circuits", 2, [1, 3]], ["superconductors", 0.8, 1]], [1, 3]],
	"crate": ["crate", "whatever was packed in it", [["scrapgoods", 3, [1, 3]], ["ancient-alloys", 3, [1, 4]], ["servomotors", 2, 1]], [1, 2]],
	"bunk": ["bunk", "somebody's things", [["relics", 3, 1], ["scrapgoods", 1, 1]], [0, 1]],
	"pump": ["pump", "its motor, its valves", [["servomotors", 4, [1, 2]], ["power-relays", 2, 1], ["scrapgoods", 3, [1, 3]]], [1, 3]],
	"safe": ["safe", "its door is not quite shut", [["relics", 1, 1]], 1, [["key:kyrene-memory", 1]]],
	"memory": ["memory rack", "slabs of the store itself", [["microchips", 4, [6, 24]], ["superconductors", 2, 1], ["archaeotech", 1.5, 1], ["processor-cores", 1.5, [1, 2]]], [2, 3]],
	"heart": ["memory", "still lit", [["archaeotech", 3, [1, 2]], ["superconductors", 2, 1], ["processor-cores", 2, [1, 4]]], [2, 3], [["archaeotech", 1], ["processor-cores", 2]]],
	"hatch": ["hatch", "its motor, if it is there", [["scrapgoods", 3, 1], ["servomotors", 2, 1]]],
}

var inv: RefCounted                         # what the searcher carries
var sides := {}                             # name of a searched side -> what still lies there, a KInventory


func _init(strength := 15.0) -> void:
	inv = KInventory.new(strength)
	for id: String in GOODS:
		var g: Array = GOODS[id]
		var m: Dictionary = Catalog.CANONICAL_TRADE_GOOD_MAP[id]
		KItems.register(id, {"n": g[0], "kg": m.get("unit_kg", g[3] if g.size() > 3 else 1.0), "mat": g[1], "cat": "goods", "stack": g[2], "goods": true, "glb": "res://data/props/trade/%s.glb" % m.prop})
	KItems.register("key:kyrene-memory", {"n": "Key from lamp control", "kg": 0.035, "mat": "iron", "cat": "tool", "stack": 1})


static func holds(q: Array) -> bool:
	return q.size() == 4 and HOLDS.has(q[0]) and q[2] >= LEAST


## is it part of a room, not of the field
static func fitted(kind: String) -> bool:
	return HOLDS[kind].size() > 3


## how many sides there are to search, and which of them faces the place p
static func count(q: Array) -> int:
	if fitted(q[0]):
		return 1
	return clampi(int(q[2] / 10.0) + 1, 1, 8)


static func side(q: Array, p: Vector2) -> int:
	return clampi(int(fposmod((p - (q[3] as Vector2)).angle(), TAU) / TAU * count(q)), 0, count(q) - 1)


static func key(site: String, q: Array, i: int) -> String:
	var k := "%s/%s/%d/%d/%d" % [site, q[0], roundi(q[3].x * 10.0), roundi(q[3].y * 10.0), i]
	return k + "/%d" % roundi(q[1].origin.y * 10.0) if fitted(q[0]) else k      # rooms lie over one another


## seconds it takes to go over a side
static func takes(q: Array) -> float:
	return clampf(1.5 + q[2] * 0.12, 1.6, 5.0)


## the most one side gives, kg: a small piece holds nothing heavier than itself
static func most(d: float) -> float:
	return minf(12.0 * d * d, 60.0)


## what a side held before anyone came: [{id, n}]
static func find(k: String, q: Array) -> Array:
	var e := []
	var hold: Array = HOLDS[q[0]]
	var sure: Array = hold[4].map(func(g: Array) -> Dictionary: return {"id": g[0], "n": g[1]}) if hold.size() > 4 else []
	for g: Array in hold[2]:
		if KItems.kg(g[0]) <= most(q[2]):
			e.append({"id": g[0], "w": g[1], "n": g[2]})
	e.append({"none": true, "w": 1.5 if fitted(q[0]) else (5.0 if q[2] < 3.0 else 2.5)})
	var out := []
	var room := most(q[2])
	for g: Dictionary in KLoot.roll({"always": sure, "rolls": hold[3] if fitted(q[0]) else (1 if q[2] < 3.0 else ([1, 2] if q[2] < 8.0 else [2, 3])), "entries": e}, KLoot.seed_of("kyrene", k)):
		var n := mini(g.n, int(room / KItems.kg(g.id)))
		if n > 0:
			out.append({"id": g.id, "n": n})
			room -= n * KItems.kg(g.id)
	return out


## was the side stripped before the player came? `near` is 0 far from any town, 1 in one
static func stripped(k: String, near: float) -> bool:
	return posmod(hash(k + "/stripped"), 10000) < near * 7500.0


## go over a side: what lies there now, whether from this search or left from the last
func search(k: String, q: Array) -> RefCounted:
	if not sides.has(k):
		var s: RefCounted = KInventory.new(0.0)
		for g: Dictionary in find(k, q):
			s.add(g.id, g.n)
		sides[k] = s
	return sides[k]


static func empty(s: RefCounted) -> bool:
	return s.gross_kg() <= 0.0


## take what lies there, one at a time, while it can be carried at a full pace: how many were taken
func take(s: RefCounted) -> int:
	var n := 0
	for g: Variant in s.body.duplicate(true):
		if g == null:
			continue
		for i in int(g.n):
			if inv.load_kg() + KItems.kg(g.id) > inv.cap_kg() or inv.add(g.id, 1) > 0:
				break
			s.remove(g.id, 1)
			n += 1
	return n


func to_dict() -> Dictionary:
	var s := {}
	for k: String in sides:
		s[k] = {} if empty(sides[k]) else sides[k].to_dict()
	return {"inv": inv.to_dict(), "sides": s}


func from_dict(d: Dictionary) -> void:
	inv.from_dict(d.inv)
	sides.clear()
	for k: String in d.sides:
		sides[k] = KInventory.new(0.0)
		if not d.sides[k].is_empty():
			sides[k].from_dict(d.sides[k])
