extends SceneTree
## Everything that stands on the south-east tectonic basin's drawn land, as the game itself lays it out: openworld/se-basins/stands.json.
## openworld/xanadu-sphere/tools/bake_natural_land.py --land=se-basins takes the scale model's grid out of the land and leaves the ground
## there, and round it, as it is; bake_terrain_control.py --land=se-basins takes the maars' floors from it (a ground of their own). RUN IT
## AGAIN when a town or a station is placed or moved, then both bakes:
##   python tools/harness.py lock --lane auto --stall 60 --desc stands -- godot --headless --path godot --script res://tools/se_basins_stands.gd -- --no-se-flora --no-grass --no-rocks --no-se-air
##   ... --check   what the file has and the game has not, or the other way round
## In drawn metres. The stations' pages and the towns are held. The landforms round the stations (se_basins/sb_landforms.gd) and the pieces
## of Kyrene but Darling are laid on the ground as it is found when the world loads: they follow it, and are not

const Stands := preload("res://tools/xanadu_stands.gd")
const FILE := "res://../openworld/se-basins/stands.json"
const GAME := "res://data/se-basins/stands.json"      # the same, where a packaged game has it too: krator/land_shape.gd holds the land's shapes off it

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	var now := of(scene)
	var bad := 0
	if OS.get_cmdline_user_args().has("--check"):
		var d := differ(read(), now)
		for s in d:
			print("  ", s)
		print("stands: %s" % ("as the game has them" if d.is_empty() else "%d differ: run tools/se_basins_stands.gd, then the bakes" % d.size()))
		bad = mini(d.size(), 1)
	else:
		for to in [FILE, GAME]:
			var f := FileAccess.open(ProjectSettings.globalize_path(to), FileAccess.WRITE)
			f.store_string(text(now))
			f.close()
		print("wrote openworld/se-basins/stands.json: %d boxes, %d discs, %d pits" % [now["boxes"].size(), now["discs"].size(), now["pits"].size()])
	quit(bad)
	return true


static func of(s: Node3D) -> Dictionary:
	var region: RefCounted = s.get("region")
	var off: Vector2 = region.get("off")
	var boxes: Array = []
	var discs: Array = []
	var pits: Array = []
	var box := func(r: Rect2, n: String) -> void: boxes.append([_m(r.position.x + off.x), _m(r.position.y + off.y), _m(r.end.x + off.x), _m(r.end.y + off.y), n])
	var disc := func(c: Vector2, r: float, n: String) -> void: discs.append([_m(c.x + off.x), _m(c.y + off.y), _m(r), n])
	var sites: Node = s.get("sites")
	var frames: Dictionary = sites.get("frames")
	for sid: String in frames:
		var b: Vector4 = frames[sid]["box"]
		var o: Vector2 = frames[sid]["origin"]
		box.call(Rect2(o.x + b.x, o.y + b.y, b.z - b.x, b.w - b.y), "station:" + sid)
	for it: Array in sites.get("pits"):
		var p: Vector4 = it[1]
		pits.append([_m(p.x + off.x), _m(p.y + off.y), _m(p.z), _m(p.w), it[0]])
	for c: Dictionary in region.get("basins"):
		disc.call(c["c"], c["out"], "basin")
	for v: Vector3 in region.get("site_keeps"):
		disc.call(Vector2(v.x, v.y), v.z, "keep")
	var towns: Node = s.get("towns")
	if towns != null:
		for id: String in towns.get("towns"):
			box.call(towns.get("towns")[id]["rect"], "town:" + id)
	var kyrene: Node = s.get("kyrene")
	if kyrene != null and (kyrene.get("hosts") as Dictionary).has("kf-darling"):
		disc.call(kyrene.get("hosts")["kf-darling"].get("origin"), kyrene.call("_reach_of", "kf-darling", 0.0), "town:darling")
	for a: Array in [boxes, discs, pits]:
		a.sort_custom(func(p: Array, q: Array) -> bool: return Stands._key(p) < Stands._key(q))
	return {"boxes": boxes, "discs": discs, "lines": [], "pits": pits}


static func _m(v: float) -> float:
	return snappedf(v, 0.1)


static func read() -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path(FILE)))
	return d if d is Dictionary else {}


static func text(d: Dictionary) -> String:
	var out := "{\"format\": \"krator-stands\", \"version\": 1, \"from\": \"godot/tools/se_basins_stands.gd\", \"frame\": \"drawn metres\",\n \"lines\": []"
	for k: String in ["boxes", "discs", "pits"]:
		var rows := PackedStringArray()
		for r: Variant in d[k]:
			rows.append("  " + JSON.stringify(r))
		out += ",\n \"%s\": [\n%s\n ]" % [k, ",\n".join(rows)]
	return out + "\n}\n"


static func differ(a: Dictionary, b: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	if a.is_empty():
		out.append("there is no stands.json")
		return out
	for k: String in ["boxes", "discs", "pits"]:
		for r: Array in Stands.only(a, b, k):
			out.append("only in the file: %s" % [r])
		for r: Array in Stands.only(b, a, k):
			out.append("only in the game: %s" % [r])
	return out
