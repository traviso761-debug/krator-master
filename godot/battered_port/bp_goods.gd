extends RefCounted
## Bè-tõ-pò's goods in drawn containers (godot/krator/CARGO.md; RECONCILE.md step 2, I4; Esper's es_goods.gd and Erewhon's
## er_goods.gd the pattern): the store pieces each place that keeps goods holds them in, laid by the sim
## (bp_sim_layer.gd: its places' `containers`, their room what they hold) and drawn by bp_interiors.gd from those same
## records, so what is counted is what is drawn.
##
## Inside an Eternian building the pieces stand along the back and side walls of its interior box, kept off its bunks;
## an open place (the quay, a terrace, the market hall's apron) lays them on its lot; a hoist's landing sets them in a row
## beside the cradle. What a piece holds is its rule in cargo_amounts.json or its catalog container spec
## (KTownStore.piece_rule); a piece with neither is never laid.
## Plain data: deterministic from the lot, no draws, nothing drawn.

const EsInteriors := preload("res://esper/es_interiors.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")

## the goods' packed densities (kg a cubic metre, as stored: roots in sacks, ingots stacked, porcelain crated in straw)
const KG_M3 := {"sweet_potato": 650.0, "taro": 650.0, "fish": 650.0, "wheat": 780.0, "rice": 800.0, "tea": 350.0, "alecap": 400.0,
	"coke_coal": 450.0, "nickel_steel": 4000.0, "sail_hemp": 300.0, "celadon": 500.0, "uncensored_books": 450.0, "spider_silk": 250.0,
	"ria_amber": 700.0, "jade": 1500.0, "paktong": 3000.0, "alabaster": 1600.0, "circuit_glass": 800.0, "saltpeter": 1000.0,
	"tin": 4000.0, "whale_oil": 900.0, "superconductors": 2000.0, "ship_timber": 600.0,
	# (on the registry, 2026-12-27) what the works work up: ore, coal and stone heaped, wrack and hemp dried and baled, a
	# beast with the standing room it needs, milk and sake in jars
	"water": 1000.0, "coal": 800.0, "iron-ore": 2000.0, "nickel-ore": 1800.0, "iron": 3500.0, "nickel": 4000.0, "marble": 1600.0,
	"clay": 1500.0, "brick": 1600.0, "lime": 900.0, "kelp": 300.0, "alkali": 900.0, "potash": 1000.0, "fuelwood": 400.0, "timber": 550.0,
	"hemp": 150.0, "yarn": 250.0, "paper": 600.0, "ink": 1000.0, "salt": 1200.0, "tea-leaf": 200.0, "fodder": 150.0, "livestock": 250.0,
	"meat": 900.0, "hides": 400.0, "tallow": 900.0, "bone": 700.0, "tanbark": 300.0, "leather": 500.0, "milk": 1000.0, "flour": 600.0,
	"bread": 300.0, "sake": 1000.0}
## the store pieces each kind of place lays, and how many at most (the room or the lot decides how many fit)
const STORE_PIECES := {
	"store": ["generic_trade_bin", 16],
	"market": ["generic_sack", 16],
	"shop": ["generic_sack", 10],
	"tavern": ["generic_storage_jar", 8],
	"works": ["generic_sack", 10],
	"terrace": ["generic_sack", 6],
	"harbor": ["generic_trade_barrel", 12],
	"civic": ["generic_sack", 6],
}
## a hoist's landing: barrel groups in a row beside the cradle, the porters' loads set down in them
const LANDING_PIECE := "generic_trade_barrel"
const LANDING_N := 3
const PACK := "res://data/vehicles/catalog-props.glb.json"

static var _dims := {}


## a piece's footprint (w, d) from the full catalog pack the interiors draw from
static func dims() -> Dictionary:
	if not _dims.is_empty():
		return _dims
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(PACK)) if FileAccess.file_exists(PACK) else null
	if doc is Dictionary:
		var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
		for v: Array in STORE_PIECES.values():
			var k := str(v[0]) + "#0"
			if protos.has(k):
				_dims[str(v[0])] = Vector2(float((protos[k] as Dictionary).get("w", 1.0)), float((protos[k] as Dictionary).get("d", 1.0)))
		if protos.has(LANDING_PIECE + "#0"):
			var m: Dictionary = protos[LANDING_PIECE + "#0"]
			_dims[LANDING_PIECE] = Vector2(float(m.get("w", 1.0)), float(m.get("d", 1.0)))
	return _dims


## the containers of a lot whose place is of `kind`: [{key, x, z, y, ry, kg, m3, draw}] (none for a kind with no pieces);
## `occupied` the lot-frame rectangles [u, v, half_u, half_v] already taken (its bunks). In a room they stand on its floor
## (the lot's level and the room's floor height); on an open lot, or a room with no interior box, on the ground under each
## (`ground`'s height_at, where the crowd stands), `on_ground` true so the drawing does not move them with the seated lot
static func containers(L: Dictionary, kind: String, outdoor: bool, occupied: Array = [], ground: RefCounted = null) -> Array:
	var out: Array = []
	if not STORE_PIECES.has(kind):
		return out
	var D := dims()
	var piece: String = str(STORE_PIECES[kind][0])
	var hold: Array = KTownStore.piece_rule(piece)
	if hold.is_empty() or not D.has(piece):
		return out
	var ib: Array = [] if outdoor else EsInteriors.interior_box("eternian", str(L.get("key", "")))
	var y_floor := 0.0
	var open_lot := false
	if ib.size() < 6 or float(ib[3]) - float(ib[0]) < 2.6 or float(ib[5]) - float(ib[2]) < 2.4:
		var hw: float = float(L.get("w", 8.0)) * 0.4
		var hd: float = float(L.get("d", 8.0)) * 0.4
		ib = [-hw, 0.0, -hd, hw, 0.0, hd]
		open_lot = ground != null
	else:
		y_floor = float(ib[1])
	for r_v: Variant in _plan_store(L, ib, piece, int(STORE_PIECES[kind][1]), D, occupied):
		var r: Dictionary = r_v
		var y: float = float(ground.call("height_at", float(r["x"]), float(r["z"]))) if open_lot else float(L.get("y", 0.0)) + y_floor
		out.append({"key": piece, "x": float(r["x"]), "z": float(r["z"]), "y": y, "ry": float(r["ry"]),
			"kg": float(hold[0]), "m3": float(hold[1]), "draw": true, "on_ground": open_lot})
	return out


## a hoist landing's pieces: LANDING_N in a row across `across` (the cradle's line turned a quarter), `off` metres from
## the landing toward its door, at its ground's height `y`
static func landing(centre: Vector2, door: Vector2, y: float) -> Array:
	var out: Array = []
	var D := dims()
	var hold: Array = KTownStore.piece_rule(LANDING_PIECE)
	if hold.is_empty() or not D.has(LANDING_PIECE):
		return out
	var to_door := door - centre
	var fwd := to_door.normalized() if to_door.length() > 0.1 else Vector2(0, 1)
	var side := Vector2(-fwd.y, fwd.x)
	var w: float = (D[LANDING_PIECE] as Vector2).x + 0.3
	var at := centre + fwd * 3.0
	for i in range(LANDING_N):
		var p := at + side * (float(i) - float(LANDING_N - 1) * 0.5) * w
		out.append({"key": LANDING_PIECE, "x": p.x, "z": p.y, "y": y, "ry": atan2(fwd.x, fwd.y), "kg": float(hold[0]), "m3": float(hold[1]),
			"draw": true})
	return out


## the pieces along a room's back wall (two rows) and its side walls as far as the middle, kept off what is there
static func _plan_store(L: Dictionary, ib: Array, piece: String, n: int, D: Dictionary, occupied: Array) -> Array:
	if n <= 0:
		return []
	var dm: Vector2 = D[piece]
	var w: float = maxf(0.5, float(ib[3]) - float(ib[0]) - 1.2)
	var d: float = maxf(0.5, float(ib[5]) - float(ib[2]) - 1.2)
	var table: Array = []
	for row in range(2):
		var fv: float = clampf((dm.y * (0.5 + float(row)) + 0.08 * float(row)) / d, 0.0, 0.45)
		var nu: int = maxi(1, int(floor(w / (dm.x + 0.08))))
		for i in range(nu):
			table.append([piece, (float(i) + 0.5) / float(nu), fv, 0])
	var nv: int = maxi(0, int(floor(d * 0.55 / (dm.x + 0.08))))
	for i in range(nv):
		var fv2: float = clampf((dm.y * 2.2 + (float(i) + 0.5) * (dm.x + 0.08)) / d, 0.0, 0.6)
		table.append([piece, 0.0, fv2, 1])
		table.append([piece, 1.0, fv2, 3])
	var dropped: Array = []
	var got: Array = EsInteriors.plan_room(L, ib, table, D, occupied, dropped)
	return got.slice(0, n)
