extends RefCounted
## The Xanadu sphere's town table, as the party reads it: a STAND-IN until sub-session 01's town table lands
## (01-TERRAIN-WORLD.md: the table is 01's). Its rows have the fields 01's will have, so the swap is one line in
## xs_party.gd (`towns = XsTowns.from_sphere(sphere)` becomes 01's table):
##   {id, name, kind, pin: Vector2 (the sphere's world x, z, metres), seat_y (the drawn ground under the pin),
##    mount_r (metres: within this the town is "here"), scene (its 1:1 scene, "" none), sim_id (its id in the sim:
##    KSimWorldPolities' governance id where it has one, else the site id), polity}
## Read from the sphere's export (data/xanadu-sphere/meta.json `sites`, the scale model's pins). The mount radius is
## by kind until 01 sets each.

const MOUNT_R := {"city": 2500.0, "arcology": 1500.0, "town": 1200.0, "monastery": 900.0, "fort": 700.0,
	"village": 600.0, "inhabited ruin": 500.0, "outpost": 300.0}
## the sim's own ids for the sites it governs (xanadu_sphere.gd POLITY_IDS; KSimWorldPolities)
const SIM_IDS := {"s57bkv9741": "erewhon", "sgihon00001": "gihon", "s4zvgepuru": "theodiga_city", "sfgtxw10kr": "strongbow",
	"slaitwal0001": "lightwall", "sq80bzd7ep": "longsong_monastery"}


## every site of the sphere's export as a town-table row; `sphere` is xanadu_sphere.gd (px_to_world, drawn_height_at)
static func from_sphere(sphere: Node) -> Array:
	var rows: Array = []
	var meta: Dictionary = sphere.get("meta")
	for s_v: Variant in meta.get("sites", []) as Array:
		var s: Dictionary = s_v
		var pin: Vector2 = sphere.call("px_to_world", float(s.get("px", 0.0)), float(s.get("py", 0.0)))
		var kind := str(s.get("type", "outpost"))
		var id := str(s.get("id", ""))
		rows.append({"id": id, "name": str(s.get("name", id)), "kind": kind, "pin": pin,
			"seat_y": float(sphere.call("drawn_height_at", pin.x, pin.y)), "mount_r": float(MOUNT_R.get(kind, 400.0)),
			"scene": str(s.get("scene", "")), "sim_id": str(SIM_IDS.get(id, id)), "polity": str(s.get("polity", ""))})
	return rows


## the row with this id, or this name (case and diacritics as written), or whose name starts so ("Erehwon"); {} none
static func find(rows: Array, key: String) -> Dictionary:
	var low := key.to_lower()
	for r_v: Variant in rows:
		var r: Dictionary = r_v
		if str(r["id"]) == key or str(r["sim_id"]) == key or str(r["name"]).to_lower() == low:
			return r
	for r_v2: Variant in rows:
		var r2: Dictionary = r_v2
		if str(r2["name"]).to_lower().begins_with(low):
			return r2
	return {}


## the nearest row to a world point, and how far: {row, d}
static func nearest(rows: Array, xz: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for r_v: Variant in rows:
		var r: Dictionary = r_v
		var d := (r["pin"] as Vector2).distance_to(xz)
		if d < bd:
			bd = d
			best = r
	return {"row": best, "d": bd}


## the town a point is in (within its mount radius), or {}
static func at(rows: Array, xz: Vector2) -> Dictionary:
	var n := nearest(rows, xz)
	if n["row"].is_empty() or float(n["d"]) > float((n["row"] as Dictionary)["mount_r"]):
		return {}
	return n["row"]
