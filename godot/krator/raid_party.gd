# A raid of the sim, drawn (`KratorRaidParty`; settlements/marches/RIFT-WAR-PROPS-SCOPE.md 2.5 and 3.6).
#
# The record is core/region/52-region-raid.js's (exported by core/region/tools/export-raid-demo.js to
# res://data/sim/marches_raid_demo.json): take {good: n}, driven {beast: head}, carry.loads [[carrier, good, n a carrier,
# count]] (core/camp raidCarry: `back` a warrior's back, else a driven beast's pack; one good to a carrier) and chase (the
# Violet Storm, raidChase). This draws it, and adds nothing the record does not say:
#   - the herd the raid drives off walks as fauna (KratorCaravanSpawner.spawn_fauna; LORE.md 6.20: they raid for livestock);
#   - every load is real cargo (KratorItemCatalog.instantiate_cargo, godot/krator/CARGO.md) on its carrier's bed: a pack
#     beast's pack bed or a warrior's back. A load the bed cannot take is an overflow, an error the sim must not make;
#     plan() finds them before anything is drawn;
#   - the raiders (Lizardmen war tiers, RAID_DRIVE and PATROL from activities.json) and the chasing riders (the Violet
#     Storm's monks on the Tempest's horses, CHASE_RAID) are KCharFigure bodies, drawn only when the character pieces are
#     on disk (KratorSimCrowd.has_character_pieces): never a placeholder.
# A big raid (a thousand head, a hundred and fifty warriors) is drawn as its head: `max_beasts`, `max_raiders` and
# `max_riders` of it, in the column's order (the loaded beasts first); plan() covers all of it.
class_name KratorRaidParty
extends Node3D

const DEMO_JSON := "res://data/sim/marches_raid_demo.json"
const CHAR_DIR := "res://data/characters"

## the sim's goods (core/region/data/xan-tune.js, lz-tune.js) as cargo goods (CANONICAL_TRADE_GOOD_MAP)
const SIM_TO_CARGO := {
	"tools": "tools", "arms": "weapons", "goldwork": "goldwork", "goldore": "goldore", "grain": "food",
	"bronze_ware": "bronze", "powder": "powder", "iron": "iron", "silk": "silk", "tea": "tea", "salt": "salt",
}
## a carrier's bed (W, D m) and load depth: a pack saddle's two panniers and its top, a warrior's back frame
const PACK_BED := {"bed": Vector2(0.95, 0.85), "height": 0.55}
const BACK_BED := {"bed": Vector2(0.62, 0.44), "height": 0.34}
## the Lizardmen's war tiers (data/peoples.json) by their share of a war band: the raid drovers first (their own tier,
## the catch-pole; RAID_DRIVE's by_role entry), the line behind them
const RAID_TIERS := [["raid_drover", "RAID_DRIVE"], ["basilisk_stalker", "PATROL"], ["komodo_juggernaut", "PATROL"],
	["gila_venom_spitter", "PATROL"], ["raid_drover", "RAID_DRIVE"]]

var record: Dictionary = {}
var manifest: Dictionary = {}
var column: Array = []      # [{kind: "beast"|"raider"|"rider", root: Node3D, rig: Dictionary, dist: float, speed: float, off: float}]
var cargo_nodes: Array = []
var path_pts := PackedVector3Array()
var chase_pts := PackedVector3Array()
var spawner: KratorCaravanSpawner = null
var ground := Callable()
var stats := {"beasts": 0, "loaded_beasts": 0, "cargo_units": 0, "cargo_kg": 0.0, "overflow_kg": 0.0, "raiders": 0, "riders": 0, "chase_horses": 0}


static func load_demo(path: String = DEMO_JSON) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d as Dictionary if d is Dictionary else {}


## a load's mass: a good the sim counts in pieces (arms) by its unit (the export's unit_kg), the rest in kg
static func load_kg(doc: Dictionary, good: String, n: float) -> float:
	var uk: Dictionary = doc.get("unit_kg", {}) as Dictionary
	return n * float(uk.get(good, 1.0))


## everything the record carries, checked against the beds before anything is drawn:
## {loads: [{carrier, good, cargo, n, kg, count, bed_kg, cap_kg, fits}], carriers {kind: n}, carried_kg, overflow_kg,
##  bad: [why], raiders, driven, chase}
static func plan(doc: Dictionary, cat: KratorItemCatalog) -> Dictionary:
	var r: Dictionary = doc.get("raid", {}) as Dictionary
	var loads: Array = []
	var carriers := {}
	var bad: Array = []
	var carried := 0.0
	var over := 0.0
	var driven: Dictionary = r.get("driven", {}) as Dictionary
	var pack_kg: Dictionary = doc.get("pack_kg", {}) as Dictionary
	var raiders := int(r.get("warriors", 0)) - int(r.get("lost", 0))
	var by_good := {}
	for lv: Variant in ((r.get("carry", {}) as Dictionary).get("loads", []) as Array):
		var l: Array = lv as Array
		var carrier := str(l[0])
		var good := str(l[1])
		var cg := str(SIM_TO_CARGO.get(good, good))
		var kg := load_kg(doc, good, float(l[2]))
		var count := int(l[3])
		var bed: Dictionary = BACK_BED if carrier == "back" else PACK_BED
		var bed_kg := cat.cargo_bed_kg(cg, bed["bed"], 1, float(bed["height"]))
		var cap_kg := float(doc.get("back_kg", 25.0)) if carrier == "back" else float(pack_kg.get(carrier, 0.0))
		var fits := kg <= bed_kg + 1e-6 and kg <= cap_kg + 1e-6
		if not fits:
			bad.append("%s %s %.1f kg: bed %.1f kg, carrier %.1f kg" % [carrier, good, kg, bed_kg, cap_kg])
			over += maxf(0.0, kg - minf(bed_kg, cap_kg)) * float(count)
		carriers[carrier] = int(carriers.get(carrier, 0)) + count
		carried += kg * float(count)
		by_good[good] = float(by_good.get(good, 0.0)) + float(l[2]) * float(count)
		loads.append({"carrier": carrier, "good": good, "cargo": cg, "n": float(l[2]), "kg": kg, "count": count, "bed_kg": bed_kg, "cap_kg": cap_kg, "fits": fits})
	# the carriers exist: no more backs than raiders, no more packs of a kind than head driven
	for k: String in carriers:
		var have := raiders if k == "back" else int(driven.get(k, 0))
		if int(carriers[k]) > have:
			bad.append("%d %s carriers loaded, %d there" % [int(carriers[k]), k, have])
	# what is loaded is what was taken
	var take: Dictionary = r.get("take", {}) as Dictionary
	for g: String in take:
		if absf(float(by_good.get(g, 0.0)) - float(take[g])) > 1e-6:
			bad.append("%s: %s taken, %s loaded" % [g, str(take[g]), str(by_good.get(g, 0.0))])
	return {"loads": loads, "carriers": carriers, "carried_kg": carried, "overflow_kg": over, "bad": bad, "raiders": raiders,
		"driven": driven, "chase": r.get("chase")}


## draw the record along `pts` (the column's road in this node's frame, ground points; `ground` too takes and gives this frame; the raid walks from the first point toward the last) and
## the chase along `chase_path` (empty: behind the column on the same road). opts: max_beasts (24), max_raiders (12),
## max_riders (8), start (m along the road: the column's head), chase_start, chase_speed, ground (Callable(x, z) -> y), speed (m/s: the raid's 25 km a day as a walking pace, 0.9)
func build(doc: Dictionary, pts: PackedVector3Array, chase_path: PackedVector3Array = PackedVector3Array(), opts: Dictionary = {}) -> Dictionary:
	record = doc
	path_pts = pts
	chase_pts = chase_path if chase_path.size() >= 2 else pts
	var cat := KratorItemCatalog.shared()
	manifest = plan(doc, cat)
	stats["overflow_kg"] = float(manifest["overflow_kg"])
	if not (manifest["bad"] as Array).is_empty():
		push_error("KratorRaidParty: the record does not fit its carriers: " + "; ".join(manifest["bad"] as Array))
	spawner = KratorCaravanSpawner.make() as KratorCaravanSpawner
	spawner.name = "RaidFauna"
	add_child(spawner)
	var speed := float(opts.get("speed", 0.9))
	ground = opts.get("ground", Callable()) as Callable
	var max_beasts := int(opts.get("max_beasts", 24))
	var max_raiders := int(opts.get("max_raiders", 12))
	var max_riders := int(opts.get("max_riders", 8))
	var with_figs := KratorSimCrowd.has_character_pieces() and not bool(opts.get("no_figures", false))
	# the column, head first: the pack beasts with their loads, the rest of the herd, the raiders driving it among them
	var runs: Array = []
	for l: Dictionary in (manifest["loads"] as Array):
		if str(l["carrier"]) == "back":
			continue
		var run: Array = []
		for i in int(l["count"]):
			run.append({"species": str(l["carrier"]), "load": l})
		runs.append(run)
	var queue := _interleave(runs)
	var driven: Dictionary = manifest["driven"] as Dictionary
	var used := {}
	for q: Dictionary in queue:
		used[q["species"]] = int(used.get(q["species"], 0)) + 1
	var kinds := driven.keys()
	kinds.sort()
	var rest_runs: Array = []
	for k: String in kinds:
		var run: Array = []
		for i in maxi(0, int(driven[k]) - int(used.get(k, 0))):
			run.append({"species": k, "load": {}})
		rest_runs.append(run)
	var rest := _interleave(rest_runs)
	# interleave the unladen herd with the pack train so the head of the column shows both
	var mixed: Array = []
	var qi := 0
	var ri := 0
	while mixed.size() < max_beasts and (qi < queue.size() or ri < rest.size()):
		if qi < queue.size():
			mixed.append(queue[qi])
			qi += 1
		for _k in 2:
			if ri < rest.size() and mixed.size() < max_beasts:
				mixed.append(rest[ri])
				ri += 1
	var d := 6.0 + float(opts.get("start", 0.0))
	for i in mixed.size():
		var m: Dictionary = mixed[i]
		var rec := spawner.spawn_fauna(str(m["species"]), [])
		if rec.is_empty():
			continue
		var root: Node3D = rec["root"]
		add_child(root)
		var lat := (float(i % 3) - 1.0) * 1.7
		var ent := {"kind": "beast", "root": root, "rig": {"beast": rec, "beast_root": root}, "dist": d, "speed": speed, "off": lat}
		column.append(ent)
		stats["beasts"] = int(stats["beasts"]) + 1
		var l: Dictionary = m["load"]
		if not l.is_empty():
			var c := cat.instantiate_cargo(str(l["cargo"]), float(l["kg"]), "none", {"bed": PACK_BED["bed"], "height": PACK_BED["height"]})
			c.name = "Load"
			root.add_child(c)
			c.position = Vector3(0.0, _back_height(root), 0.0)
			cargo_nodes.append(c)
			stats["loaded_beasts"] = int(stats["loaded_beasts"]) + 1
			stats["cargo_units"] = int(stats["cargo_units"]) + int(c.get_meta("cargo_units", 0))
			stats["cargo_kg"] = float(stats["cargo_kg"]) + float(l["kg"])
		if i % 3 == 2:
			d -= 3.2
	# the raiders, among and behind the herd (only bodies that exist: no stand-ins)
	if with_figs:
		var acts: Variant = JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/activities.json"))
		var backs: Array = []
		for l: Dictionary in (manifest["loads"] as Array):
			if str(l["carrier"]) == "back":
				for i in int(l["count"]):
					backs.append(l)
		for i in mini(max_raiders, int(manifest["raiders"])):
			var tier: Array = RAID_TIERS[i % RAID_TIERS.size()]
			var fig := _figure("lizardmen", str(tier[0]), 5100 + i * 37, acts as Dictionary, str(tier[1]))
			if fig == null:
				break
			var dd := 4.0 + float(opts.get("start", 0.0)) - 2.6 * float(i)
			column.append({"kind": "raider", "root": fig, "rig": {}, "dist": dd, "speed": speed, "off": (2.6 if i % 2 == 0 else -2.6)})
			stats["raiders"] = int(stats["raiders"]) + 1
			if i < backs.size():
				var bl: Dictionary = backs[i]
				var bc := cat.instantiate_cargo(str(bl["cargo"]), float(bl["kg"]), "none", {"bed": BACK_BED["bed"], "height": BACK_BED["height"]})
				bc.name = "BackLoad"
				fig.add_child(bc)
				bc.position = Vector3(0.0, 1.05 * fig.scale.y, -0.32)
				cargo_nodes.append(bc)
				stats["cargo_units"] = int(stats["cargo_units"]) + int(bc.get_meta("cargo_units", 0))
				stats["cargo_kg"] = float(stats["cargo_kg"]) + float(bl["kg"])
	# the chase: the Violet Storm's riders on the Tempest's horses, the riders drawn only when the bodies exist
	var ch: Variant = manifest["chase"]
	if ch is Dictionary:
		var n := mini(max_riders, int((ch as Dictionary).get("riders", 0)))
		var acts2: Variant = JSON.parse_string(FileAccess.get_file_as_string(CHAR_DIR + "/activities.json")) if with_figs else null
		for i in n:
			var rec := spawner.spawn_fauna("horse", ["Slot_Tack_Tempest"])
			if rec.is_empty():
				break
			var root: Node3D = rec["root"]
			add_child(root)
			var ent := {"kind": "rider", "root": root, "rig": {"beast": rec, "beast_root": root}, "dist": float(opts.get("chase_start", 0.0)) - 3.4 * float(i / 2),
				"speed": float(opts.get("chase_speed", 2.6)), "off": (1.4 if i % 2 == 0 else -1.4), "chase": true}
			column.append(ent)
			stats["chase_horses"] = int(stats["chase_horses"]) + 1
			if with_figs:
				var fig := _figure("xanadu", "monk_violet_storm", 7300 + i * 41, acts2 as Dictionary, "CHASE_RAID")
				if fig != null:
					remove_child(fig)
					root.add_child(fig)
					fig.position = Vector3(0.0, _back_height(root) - 0.55, -0.05)
					stats["riders"] = int(stats["riders"]) + 1
	step(0.0)
	return stats


## one from each run in turn (so the head of a long column shows every kind it holds), the runs' own order kept
static func _interleave(runs: Array) -> Array:
	var out: Array = []
	var i := 0
	var more := true
	while more:
		more = false
		for r: Array in runs:
			if i < r.size():
				out.append(r[i])
				more = true
		i += 1
	return out


## a figure of `people` in `tier`, doing `act` as activities.json says (clip and held props); null without the pieces
func _figure(people: String, tier: String, seed_v: int, acts: Dictionary, act: String) -> Node3D:
	var fig := KCharFigure.new()
	fig.load_body(CHAR_DIR, "mpfb_male")
	add_child(fig)
	var rec := KratorSimCrowd.build_cultural_record(seed_v, fig.kit, people, tier)
	fig.apply(rec)
	var a := KChar.activity(acts, act, {"seed": seed_v, "people": people, "role": tier})
	fig.play(str(a.get("clip", "idle")))
	if a.get("prop") is Dictionary:
		KratorSimCrowd._equip_valid_hold(fig, a["prop"] as Dictionary)
	return fig


## the height of a beast's back over its feet: the highest point of its body in the middle slab of its length
## (vertices within 8% of the length of the body's centre and the middle quarter of its width; the head, neck and
## horns rise higher and are left out), measured on its meshes in the rest pose; cached per mesh set
static var _back_cache := {}


static func _back_height(root: Node3D) -> float:
	var parts: Array = []
	var key := ""
	var box := AABB()
	var first := true
	for mi_v: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var shown := true
		var cur: Node = mi
		while cur != null and cur != root:
			if cur is Node3D:
				xf = (cur as Node3D).transform * xf
				shown = shown and (cur as Node3D).visible
			cur = cur.get_parent()
		if not shown:
			continue
		parts.append([mi.mesh, xf])
		key += str(mi.mesh.get_instance_id()) + ":" + str(xf) + ";"
		var bb := xf * mi.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	if parts.is_empty():
		return 0.6
	if _back_cache.has(key):
		return float(_back_cache[key])
	var c := box.get_center()
	var slab := 0.08 * box.size.z
	var half_w := 0.125 * box.size.x
	var top := -INF
	for pr: Array in parts:
		var m: Mesh = pr[0]
		var xf: Transform3D = pr[1]
		for si in m.get_surface_count():
			var arr := m.surface_get_arrays(si)
			for v: Vector3 in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				var w := xf * v
				if absf(w.z - c.z) <= slab and absf(w.x - c.x) <= half_w and w.y > top:
					top = w.y
	var h := top if top > -INF else box.end.y * 0.8
	h = maxf(0.3, h)
	_back_cache[key] = h
	return h


## the column walks its road (the chase rides behind it on its own); dt 0 poses it without moving
func step(dt: float) -> void:
	for e: Dictionary in column:
		var pts := chase_pts if bool(e.get("chase", false)) else path_pts
		if pts.size() < 2:
			continue
		e["dist"] = float(e["dist"]) + float(e["speed"]) * dt
		var smp := KratorCaravanSpawner._sample_polyline(pts, float(e["dist"]), false)
		var tan := smp["tan"] as Vector3
		var side := Vector3(tan.z, 0.0, -tan.x).normalized() * float(e["off"])
		var p := (smp["pos"] as Vector3) + side
		if str(e["kind"]) == "raider":
			var n3 := e["root"] as Node3D
			n3.position = p
			if ground.is_valid():
				n3.position.y = float(ground.call(n3.position.x, n3.position.z))
			n3.rotation.y = atan2(tan.x, tan.z)
			if dt > 0.0 and n3.has_method("tick"):
				n3.call("tick", dt)
			continue
		var shifted := PackedVector3Array()
		for q: Vector3 in pts:
			shifted.append(q + side)
		spawner.pose_along_polyline(e["rig"] as Dictionary, shifted, float(e["dist"]), float(e["speed"]), dt)
		if ground.is_valid():
			var rt := e["root"] as Node3D
			rt.position.y = float(ground.call(rt.position.x, rt.position.z))


func _process(dt: float) -> void:
	step(dt)
