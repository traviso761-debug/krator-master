extends Node3D
## Kōlḍ-Lōḍ's ore train (godot/koldlod.gd): the mill's sealed concentrate (the sim's `goldore`: GOLD-PROPS-SCOPE.md, the
## owner's answer 1) leaving the mill camp for Strongwall on the `mine.gold` route, 50 km down the scarp's flank.
## The mules are rigged fauna (KratorCaravanSpawner.spawn_fauna); each load is real cargo (KratorItemCatalog.instantiate_cargo,
## godot/krator/CARGO.md) on a pack saddle's bed, never more than the bed takes (an overflow is an error the sim must not make).
## The Golden Tears' escort and the muleteers walk with it as KCharFigure bodies only when the character pieces exist
## (KratorSimCrowd.has_character_pieces): never a stand-in.
##
## The load: the record's 6,400 kg of concentrate a year goes down in the months the mill runs; one train is drawn,
## MULES mules of LOAD_KG each (a pack mule's 100 kg), its kilograms counted in `stats`.

const PACK_BED := {"bed": Vector2(0.95, 0.85), "height": 0.55}
const MULES := 8
const LOAD_KG := 100.0
const SPACING := 4.2
const SPEED := 1.15

var spawner: KratorCaravanSpawner = null
var path := PackedVector3Array()
var path_len := 0.0
var column: Array = []     # [{root, rig, dist, cargo}]
var ground := Callable()
var stats := {"mules": 0, "loaded": 0, "cargo_units": 0, "cargo_kg": 0.0, "overflow_kg": 0.0, "bed_kg": 0.0, "good": "goldore"}


func build(p_path: PackedVector3Array, p_ground: Callable) -> Dictionary:
	path = p_path
	ground = p_ground
	path_len = 0.0
	for i in range(path.size() - 1):
		path_len += path[i].distance_to(path[i + 1])
	var cat := KratorItemCatalog.shared()
	var bed_kg := cat.cargo_bed_kg("goldore", PACK_BED["bed"], 1, float(PACK_BED["height"]))
	stats["bed_kg"] = bed_kg
	var load_kg := LOAD_KG
	var unit := float(cat.cargo_holds("goldore")["unit_kg"])
	if unit > 0.0:
		load_kg = floorf(minf(LOAD_KG, bed_kg) / unit + 1e-6) * unit
	spawner = KratorCaravanSpawner.make() as KratorCaravanSpawner
	spawner.name = "OreTrainFauna"
	add_child(spawner)
	for i in range(MULES):
		var rec := spawner.spawn_fauna("mule", [])
		if rec.is_empty():
			break
		var root: Node3D = rec["root"]
		root.name = "OreMule_%d" % i
		add_child(root)
		var e := {"root": root, "rig": {"beast": rec, "beast_root": root}, "dist": 30.0 + float(MULES - 1 - i) * SPACING, "cargo": null}
		stats["mules"] = int(stats["mules"]) + 1
		if load_kg > 0.0:
			var c := cat.instantiate_cargo("goldore", load_kg, "xanadu", {"bed": PACK_BED["bed"], "height": PACK_BED["height"]})
			c.name = "Load"
			root.add_child(c)
			c.position = Vector3(0.0, KratorRaidParty._back_height(root), 0.0)
			e["cargo"] = c
			stats["loaded"] = int(stats["loaded"]) + 1
			stats["cargo_units"] = int(stats["cargo_units"]) + int(c.get_meta("cargo_units", 0))
			stats["cargo_kg"] = float(stats["cargo_kg"]) + load_kg
			stats["overflow_kg"] = float(stats["overflow_kg"]) + float(c.get_meta("cargo_overflow_kg", 0.0))
		column.append(e)
	step(0.0)
	return stats


## the train walks the road north; past its end it starts again at the mill camp (the next train of the season)
func step(dt: float) -> void:
	if path.size() < 2 or spawner == null:
		return
	for e: Dictionary in column:
		var d := float(e["dist"]) + SPEED * dt
		if d > path_len - 2.0:
			d -= path_len - 40.0
		e["dist"] = d
		spawner.pose_along_polyline(e["rig"] as Dictionary, path, d, SPEED, dt)
		if ground.is_valid():
			var rt := e["root"] as Node3D
			rt.position.y = float(ground.call(rt.position.x, rt.position.z))


func _physics_process(dt: float) -> void:
	step(dt)
