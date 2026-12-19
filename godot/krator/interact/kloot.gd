## LOOT TABLES (2026-12-17): what a chest, a corpse or a cache holds, rolled from a table and laid into a KInventory that
## bounds it (godot/krator/CARGO.md: nothing holds more than its places and its load allow; what does not fit is reported,
## never dropped silently).
##   var T := {"rolls": [1, 3], "always": [{"id": "bread", "n": [1, 2]}],
##             "entries": [{"id": "lockpick", "w": 3, "n": [1, 4]}, {"id": "dagger", "w": 1}, {"none": true, "w": 2}]}
##   var got := KLoot.roll(T, KLoot.seed_of("world", "chest:inn_cellar", 0))
##   var r := KLoot.fill(inv, T, seed)   # {added: [{id, n}], left: [{id, n}]}
## A roll is seeded from a hash of what it is for (world, the container's id, an index), never from how many rolls came
## before it, so a chest holds the same on every load. The idea is Cogito's loot component and loot tables (MIT, (c) 2023
## Phazorknight; THIRD_PARTY_NOTICES.md); no code of it is here. Plain data and pure functions.
class_name KLoot
extends RefCounted


static func seed_of(world: String, container: String, index: int = 0, salt: String = "loot") -> int:
	return hash("%s|%s|%d|%s" % [world, container, index, salt])


static func _n(spec: Variant, rng: RandomNumberGenerator) -> int:
	if spec is Array and (spec as Array).size() == 2:
		return rng.randi_range(int(spec[0]), int(spec[1]))
	return int(spec) if spec != null else 1


## what the table gives: [{id, n}], like items merged
static func roll(table: Dictionary, seed: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var got := {}
	var order: Array = []
	var add := func(id: String, n: int) -> void:
		if n <= 0:
			return
		if not got.has(id):
			order.append(id)
			got[id] = 0
		got[id] = int(got[id]) + n
	for a_v: Variant in (table.get("always", []) as Array):
		var a: Dictionary = a_v
		add.call(str(a["id"]), _n(a.get("n", 1), rng))
	var entries: Array = table.get("entries", [])
	var total := 0.0
	for e_v: Variant in entries:
		total += maxf(0.0, float((e_v as Dictionary).get("w", 1.0)))
	var rolls := _n(table.get("rolls", 1), rng)
	for r in rolls:
		if total <= 0.0:
			break
		var x := rng.randf() * total
		for e_v: Variant in entries:
			var e: Dictionary = e_v
			x -= maxf(0.0, float(e.get("w", 1.0)))
			if x < 0.0:
				if not bool(e.get("none", false)):
					add.call(str(e["id"]), _n(e.get("n", 1), rng))
				break
	var out: Array = []
	for id: String in order:
		out.append({"id": id, "n": int(got[id])})
	return out


## the roll laid into the inventory as far as it has room: {added: [{id, n}], left: [{id, n}]}
static func fill(inv: Object, table: Dictionary, seed: int) -> Dictionary:
	var added: Array = []
	var left: Array = []
	for g_v: Variant in roll(table, seed):
		var g: Dictionary = g_v
		var put := int(g["n"]) - int(inv.call("add", str(g["id"]), int(g["n"])))   # (KInventory.add gives what it could not take)
		if put > 0:
			added.append({"id": g["id"], "n": put})
		if put < int(g["n"]):
			left.append({"id": g["id"], "n": int(g["n"]) - put})
	return {"added": added, "left": left}
