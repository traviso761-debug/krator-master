extends RefCounted
## Esper's goods as masses in drawn containers (godot/krator/CARGO.md; the owner 2026-12-04, and 2026-12-12: "audit esper
## and implement sim to similar level" as Longsong's). Plain data and pure functions: the sim (es_sim_layer.gd) asks
## where a place's containers go and what they hold, and es_interiors.gd draws the same records.
##
## THE CONTAINERS AND THE ROOM ARE ONE LAYOUT. `plan_store` lays a place's store pieces (sacks, jars, bins, hay racks) in
## rows along its back and side walls, off the furniture its public room already has (es_interiors.gd PUBLIC_ROOMS, the
## same plan_room call), and the sim's capacity is the sum of what those pieces hold: a piece's catalog box (w x h x d) times
## the share of it its goods fill (FILL), at most BEAR_KG_M3 a cubic metre. A place holds no more than its pieces; a field's
## crop lies in sacks at its edge until a farmer carries it in.

const EsperInteriors := preload("res://esper/es_interiors.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")

## each good's packed density (kg a cubic metre): a store holds min(its kg, its m3 x this)
const KG_M3 := {"water": 1000.0, "grain": 750.0, "bread": 300.0, "dates": 700.0, "fodder": 150.0, "salt": 1200.0, "tea": 350.0,
	"cloth": 300.0, "wool": 120.0, "hides": 400.0, "leather": 500.0, "tools": 900.0, "timber": 550.0,
	# (on the registry, 2026-12-21) flour sacked; fuelwood and charcoal split and heaped; iron in bars stacked with their
	# gaps; tanbark shredded; yarn in skeins; meat and tallow packed; bone heaped; livestock a beast with the standing
	# room it needs in a fold (some 1.8 m3 a 450 kg beast)
	"flour": 600.0, "fuelwood": 400.0, "charcoal": 220.0, "iron": 3500.0, "tanbark": 300.0, "yarn": 250.0, "meat": 900.0,
	"tallow": 900.0, "bone": 700.0, "livestock": 250.0}
## the share of a piece's box its goods fill, by the end of its key (a sack is soft, a jar narrows, a rack has air)
const FILL := [["_sack", 0.7], ["storage_jar", 0.45], ["trade_bin", 0.7], ["_larder", 0.5], ["_barrel", 0.55], ["_crate", 0.65],
	["_hayrack", 0.6], ["_basket", 0.5], ["_chest", 0.6]]
const NOT_STORE := ["quench_barrel", "bottle_crate", "bread_basket", "strongbox"]
const BEAR_KG_M3 := KTownStore.BEAR_KG_M3
## the store furniture each kind of place lays, and how many at most (what the room has space for is what is drawn)
const STORE_PIECES := {
	"store": ["generic_sack", 90],          # the granary and the silos: sacks along the walls, two deep
	"serai": ["generic_trade_bin", 10],     # the caravans' goods in the serai's and the khan's bins
	"market": ["generic_sack", 24],
	"shop": ["generic_storage_jar", 10],
	"works": ["generic_sack", 14],
	"tavern": ["generic_storage_jar", 8],
	"pens": ["generic_trade_hayrack", 8],
}
## the bulk stores a kit draws as part of its building (not catalog pieces): the Dasri granary's three clay bins, the
## silos' three stone towers; they hold the grain and the dates (the share of a bin a heap of grain fills, FILL_BULK), and
## a store whose room they fill lays no sacks of its own (`sacks`: false: in the silos the sacks stood under the towers' deck). Their sizes are read off the drawn kit pieces
## (GPU shots 2026-12-12: the bins some 2.4 m across and 4.5 m of fill, the towers 3.5 m across and 7 m)
const KIT_BULK := {
	"ds_vil_granary": {"what": "clay bin", "n": 3, "r": 1.2, "h": 4.5, "goods": ["grain", "dates"], "sacks": false},
	"vern_silos": {"what": "silo tower", "n": 3, "r": 1.75, "h": 7.0, "goods": ["grain", "dates"], "sacks": false},
	# the new pens' fold, the beasts' standing room (2026-12-21, the butcher's livestock): a yard some 6 m across, a
	# beast's height; its hay racks still hold the fodder
	"vern_pens": {"what": "fold", "n": 1, "r": 3.0, "h": 1.0, "goods": ["livestock"], "sacks": true},
}
const FILL_BULK := 0.85
const FIELD_SACKS := 6                      # the sacks at a field's edge its crop is picked into
const FIELD_PIECE := "generic_sack"


## what a store piece holds: [kg, m3] (from its catalog box), or [0, 0] when it is no store piece
## what a store piece holds, [kg, m3]: its rule in cargo_amounts.json (godot/krator/CARGO.md), else the catalog's container
## spec drawn as this piece (KratorItemCatalog.BASE_CONTAINER_SPECS, by `cat_proto`), else a share of its box (FILL; such a
## piece is counted in `assumed` so the audit can name it)
static var assumed := {}
static func piece_hold(key: String, box: Vector3) -> Array:
	if not is_store_piece(key):
		return [0.0, 0.0]
	var rule: Array = KTownStore.piece_rule(key)
	if not rule.is_empty():
		return rule
	assumed[key] = true
	var fill := 0.0
	for f: Array in FILL:
		if key.ends_with(str(f[0])):
			fill = float(f[1])
			break
	var v := fill * box.x * box.y * box.z
	return [v * BEAR_KG_M3, v]


## every catalog piece's box (w, h, d), from the props' manifest the interiors draw them from
static var _boxes := {}
static func catalog_boxes() -> Dictionary:
	if not _boxes.is_empty():
		return _boxes
	for path: String in ["res://data/esper/props/catalog-props.glb.json", "res://data/vehicles/catalog-props.glb.json"]:
		if not FileAccess.file_exists(path):
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not doc is Dictionary:
			continue
		var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
		for k: String in protos.keys():
			if k.ends_with("#0"):
				var m: Dictionary = protos[k]
				_boxes[k.trim_suffix("#0")] = Vector3(float(m.get("w", 0.0)), float(m.get("h", 0.0)), float(m.get("d", 0.0)))
		if _boxes.has(FIELD_PIECE) and _boxes.has("generic_trade_bin"):
			break
	return _boxes


static func is_store_piece(key: String) -> bool:
	for nk: String in NOT_STORE:
		if key.contains(nk):
			return false
	for f: Array in FILL:
		if key.ends_with(str(f[0])):
			return true
	return false


## a place's store pieces: [{key, x, z, y_local, ry, u, v}] in rows along the back wall (two deep), then the side walls,
## the front half of the room left clear for the door and the counter; off the public room's own furniture
static func plan_store(L: Dictionary, ib: Array, piece: String, n: int, dims: Dictionary, extra_occ: Array = []) -> Array:
	if ib.size() < 6 or n <= 0 or not dims.has(piece):
		return []
	var dm: Vector2 = dims[piece]
	var occupied: Array = extra_occ.duplicate()
	var key: String = str(L["key"])
	if EsperInteriors.PUBLIC_ROOMS.has(key):
		for r_v: Variant in EsperInteriors.plan_room(L, ib, EsperInteriors.PUBLIC_ROOMS[key], dims):
			var r: Dictionary = r_v
			var pd: Vector2 = dims.get(str(r["key"]), Vector2(1, 1))
			var q: int = int(r["q"])
			occupied.append([float(r["u"]), float(r["v"]), (pd.y if q % 2 == 1 else pd.x) * 0.5 + 0.05, (pd.x if q % 2 == 1 else pd.y) * 0.5 + 0.05])
	var w: float = maxf(0.5, float(ib[3]) - float(ib[0]) - 1.2)
	var d: float = maxf(0.5, float(ib[5]) - float(ib[2]) - 1.2)
	var table: Array = []
	# the back wall, two rows
	for row in range(2):
		var fv: float = clampf((dm.y * (0.5 + float(row)) + 0.08 * float(row)) / d, 0.0, 0.45)
		var nu: int = maxi(1, int(floor(w / (dm.x + 0.08))))
		for i in range(nu):
			table.append([piece, (float(i) + 0.5) / float(nu), fv, 0])
	# the side walls, as far as the room's middle (turned a quarter: their width along the wall)
	var nv: int = maxi(0, int(floor(d * 0.55 / (dm.x + 0.08))))
	for i in range(nv):
		var fv2: float = clampf((dm.y * 2.2 + (float(i) + 0.5) * (dm.x + 0.08)) / d, 0.0, 0.6)
		table.append([piece, 0.0, fv2, 1])
		table.append([piece, 1.0, fv2, 3])
	var dropped: Array = []
	var out: Array = EsperInteriors.plan_room(L, ib, table.slice(0, n * 2), dims, occupied, dropped)
	return out.slice(0, n)


## the footprint of a lot with no interior box (the pens, the market's open square) as a box in its own frame
static func lot_box(L: Dictionary) -> Array:
	var hw: float = float(L.get("w", 8.0)) * 0.4
	var hd: float = float(L.get("d", 8.0)) * 0.4
	return [-hw, 0.0, -hd, hw, 0.0, hd]


## a field's sacks: two rows of three at its middle, along its rows (ry); [{key, x, z, ry}] in the world frame
static func field_sacks(centre: Vector2, ry: float) -> Array:
	var out: Array = []
	for i in range(FIELD_SACKS):
		var u: float = (float(i % 3) - 1.0) * 0.48
		var v: float = (float(i / 3) - 0.5) * 0.46
		var p: Vector2 = centre + Vector2(u, v).rotated(-ry)
		out.append({"key": FIELD_PIECE, "x": p.x, "z": p.y, "ry": ry})
	return out


## a kit's own bulk stores' room (m3), and the goods they take; {} when the piece has none
static func bulk_of(key: String) -> Dictionary:
	if not KIT_BULK.has(key):
		return {}
	var k: Dictionary = KIT_BULK[key]
	return {"m3": float(k["n"]) * PI * float(k["r"]) * float(k["r"]) * float(k["h"]) * FILL_BULK, "goods": k["goods"], "what": k["what"],
		"n": int(k["n"]), "sacks": bool(k["sacks"])}
