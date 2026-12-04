extends RefCounted
## The Xanadu sphere's town table, as the party reads it. `table(sphere)` reads SUB-SESSION 01's table,
## res://data/xanadu-sphere/towns.json (openworld/xanadu-sphere/tools/bake_town_table.py; format
## "krator-xanadu-town-table"), and falls back to the stand-in `from_sphere` (the export's `sites`) while that file is
## not in the checkout (it comes with 01's branch). Every row the party and the sim read:
##   {id, name, kind, pin: Vector2 (the sphere's world x, z, metres: from the row's pin_px through the host's
##    px_to_world, so the frame is the drawing's), seat_y (01's seat_m: PROVISIONAL until 01's bake; feet stand on
##    the drawn ground, never on this), mount_r (metres: within this the town is "here"), scene, scene_args,
##    sim_id (a KEY: where sim_id_src is "proposed" it waits on the Sim master), polity (01's polity_node), src}
## and, from 01's table, drop_r, kit, sim_id_src, in_sultanate, xz01 (01's own x, z, for checking the frame).

const MOUNT_R := {"city": 2500.0, "arcology": 1500.0, "town": 1200.0, "monastery": 900.0, "fort": 700.0,
	"village": 600.0, "inhabited ruin": 500.0, "outpost": 300.0}
## the sim's own ids for the sites it governs (xanadu_sphere.gd POLITY_IDS; KSimWorldPolities)
const SIM_IDS := {"s57bkv9741": "erewhon", "sgihon00001": "gihon", "s4zvgepuru": "theodiga_city", "sfgtxw10kr": "strongbow",
	"slaitwal0001": "lightwall", "sq80bzd7ep": "longsong_monastery"}


const TABLE := "res://data/xanadu-sphere/towns.json"
const FORMAT := "krator-xanadu-town-table"


## 01's table if the checkout has it, else the stand-in
static func table(sphere: Node, path: String = TABLE) -> Array:
	var rows := load_table(sphere, path)
	return rows if not rows.is_empty() else from_sphere(sphere)


## 01's table at `path` as rows, or [] (no file, or not the table's format)
static func load_table(sphere: Node, path: String = TABLE) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (d is Dictionary):
		return []
	return from_table(d as Dictionary, Callable(sphere, "px_to_world"))


## 01's table (parsed) as rows; a record without an id or a pin is left out, and a table of another format is []
static func from_table(d: Dictionary, px_to_world: Callable) -> Array:
	if str(d.get("format", "")) != FORMAT:
		return []
	var rows: Array = []
	for t_v: Variant in d.get("towns", []) as Array:
		var t: Dictionary = t_v
		var pp: Array = t.get("pin_px", [])
		if str(t.get("id", "")) == "" or pp.size() < 2:
			continue
		var id := str(t["id"])
		rows.append({"id": id, "name": str(t.get("name", id)), "kind": str(t.get("kind", "town")),
			"pin": px_to_world.call(float(pp[0]), float(pp[1])), "seat_y": float(t.get("seat_m", 0.0)),
			"mount_r": float(t.get("mount_r", 1000.0)), "drop_r": float(t.get("drop_r", 0.0)), "scene": str(t.get("scene", "")),
			"scene_args": str(t.get("scene_args", "")), "kit": str(t.get("kit", "")), "sim_id": str(t.get("sim_id", id)),
			"sim_id_src": str(t.get("sim_id_src", "")), "polity": str(t.get("polity_node", "")),
			"in_sultanate": bool(t.get("in_sultanate", false)), "xz01": Vector2(float(t.get("x", 0.0)), float(t.get("z", 0.0))),
			"src": "01"})
	return rows


## THE STAND-IN: every site of the sphere's export as a town-table row; `sphere` is xanadu_sphere.gd (px_to_world, drawn_height_at)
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
			"scene": str(s.get("scene", "")), "sim_id": str(SIM_IDS.get(id, id)), "polity": str(s.get("polity", "")), "src": "standin"})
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
