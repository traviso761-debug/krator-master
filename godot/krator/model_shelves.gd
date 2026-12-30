extends RefCounted
## EVERY FOLDER OF MODELS IN THE GAME'S DATA, AS SHELVES TO LOOK AT (the owner, 2026-12-28: "any asset that's not already on the
## worlds or characters screens should show up there in some fashion by default"). A folder of res://data with .glb models in it is
## a shelf, its sub-folders the shelf's parts, with nothing to register: the Gallery lists each (gallery_nav.gd, section
## "model") and third_party_viewer.gd lays one out ("dir:<folder under data>"). COVERED are the folders another screen shows whole.

const DATA := "res://data"
const COVERED := ["arcologies", "biome-testbed", "characters", "kits", "vehicles", "gx-placed", "catch-bowl", "world-longsong", "home"]
const COVERED_BEGINS := ["world-", "."]
const COVERED_PARTS := ["kits", "chunks"]
const NAMES := {"props": "Props & Trade Goods", "stations": "Workshop Stations & Moving Rigs", "statues": "Statues", "furniture": "Furniture",
	"buildings": "Single Buildings", "fauna": "Fauna Trials", "halls": "Guild Hall Pieces", "flora-lib": "Flora Library"}
const DEPTH := 3

static var _shelves: Array = []


## [{id: top folder, name, dirs: [folder under data, ...], count, first: a model's path}]
static func all() -> Array:
	if not _shelves.is_empty():
		return _shelves
	var tops := Array(DirAccess.get_directories_at(DATA))
	tops.sort()
	for t: String in tops:
		if COVERED.has(t) or COVERED_BEGINS.any(func(b: String) -> bool: return t.begins_with(b)):
			continue
		var dirs: Array = []
		_walk(t, 0, dirs)
		if dirs.is_empty():
			continue
		var n := 0
		for d: String in dirs:
			n += files(d).size()
		_shelves.append({"id": t, "name": str(NAMES.get(t, t.replace("_", " ").replace("-", " ").capitalize() + ", its models")), "dirs": dirs, "count": n,
			"first": "%s/%s/%s.glb" % [DATA, dirs[0], files(dirs[0])[0]]})
	return _shelves


static func _walk(rel: String, depth: int, out: Array) -> void:
	if not files(rel).is_empty():
		out.append(rel)
	if depth >= DEPTH:
		return
	var subs := Array(DirAccess.get_directories_at("%s/%s" % [DATA, rel]))
	subs.sort()
	for s: String in subs:
		if not COVERED_PARTS.has(s) and not s.begins_with("."):
			_walk(rel + "/" + s, depth + 1, out)


## a folder's models, by name without the ending
static func files(rel: String) -> Array:
	var out: Array = []
	for f: String in DirAccess.get_files_at("%s/%s" % [DATA, rel]):
		if f.get_extension().to_lower() == "glb":
			out.append(f.get_basename())
	out.sort()
	return out


static func title_of(rel: String) -> String:
	var top := rel.get_slice("/", 0)
	var nm := str(NAMES.get(top, top.replace("_", " ").replace("-", " ").capitalize()))
	return nm if not rel.contains("/") else "%s: %s" % [nm, rel.substr(top.length() + 1).replace("_", " ").replace("-", " ").replace("/", ", ").capitalize()]


static func model(rel: String, id: String) -> Node3D:
	var path := "%s/%s/%s.glb" % [DATA, rel, id]
	if KratorGalleryNav.is_lfs_pointer(path):
		return null
	return KratorGltf.build(path, 0.0)
