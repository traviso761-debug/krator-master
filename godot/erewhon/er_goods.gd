extends RefCounted
## Erewhon's goods in drawn containers (godot/krator/CARGO.md; RECONCILE.md step 2, I4; Esper's es_goods.gd the pattern):
## what each place that keeps goods holds them in, as records both the sim (its stores' room, er_sim_layer.gd) and the
## drawing (er_interiors.gd) take from here, so what is counted is what is drawn.
##
## A place's containers are the store furniture its room is furnished with (XaFurnish.plan_lot: a shop's chest and
## barrels, the granary's bins, a warehouse's bale racks and crates) and the store pieces laid along its free walls
## (STORE_PIECES by the place's kind: as many as the room has space for, at most the count). An open place (the quay,
## the fish racks) lays them on its lot. What a piece holds is its rule in cargo_amounts.json (KTownStore.piece_rule);
## a piece with none is no container here.
## Plain data: deterministic from the lot, no draws, nothing drawn.

const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const EsInteriors := preload("res://esper/es_interiors.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")

## the goods' packed densities (kg a cubic metre, as stored: grain in bins, fish salted in barrels, silk in bales)
const KG_M3 := {"water": 1000.0, "grain": 750.0, "fish": 650.0, "fruit": 550.0, "salt": 1200.0, "tea": 350.0, "cacao": 550.0,
	"saffron": 200.0, "silk": 250.0, "brocade": 300.0, "pottery": 600.0, "tools": 900.0, "mats": 150.0, "honey": 1400.0}
## the store pieces each kind of place lays along its free walls, and how many at most (the room decides how many fit)
const STORE_PIECES := {
	"store": ["xanadu_trade_bin", 12],
	"serai": ["xanadu_trade_bin", 6],
	"shop": ["xanadu_common_chest", 6],
	"tavern": ["xanadu_common_chest", 4],
	"works": ["xanadu_trade_bin", 4],
	"market": ["xanadu_trade_barrel", 6],
	"harbour": ["xanadu_trade_barrel", 4],
}


## the containers of a lot whose place is of `kind` ("" or a kind with no pieces: none): [{key, x, z, y, ry, kg, m3,
## laid}], `laid` true for the pieces laid here (the drawing adds those; the room's own are drawn with its furniture). On an
## open lot each laid piece stands on the ground under it (`ground`'s height_at), not at the lot's level
static func containers(L: Dictionary, kind: String, outdoor: bool, ground: RefCounted = null) -> Array:
	var out: Array = []
	if not STORE_PIECES.has(kind):
		return out
	var dims: Dictionary = XaFurnish.dims()
	var occ: Array = []
	var ib: Array = []
	if not outdoor:
		for r_v: Variant in (XaFurnish.plan_lot(L)["records"] as Array):
			var r: Dictionary = r_v
			var k: String = str(r["key"])
			var lo := _local(L, float(r["x"]), float(r["z"]))
			var dm: Vector2 = dims.get(k, Vector2(1.0, 1.0))
			var q := int(r.get("q", 0))
			occ.append([lo.x, lo.y, (dm.y if q % 2 == 1 else dm.x) * 0.5 + 0.05, (dm.x if q % 2 == 1 else dm.y) * 0.5 + 0.05])
			var h: Array = KTownStore.piece_rule(k)
			if not h.is_empty():
				out.append({"key": k, "x": float(r["x"]), "z": float(r["z"]), "y": float(r["y"]), "ry": float(r["ry"]), "kg": float(h[0]),
					"m3": float(h[1]), "laid": false})
		var lt: Dictionary = XaFurnish.kit_lighting(str(L.get("kit", "xanadu")), str(L.get("key", "")), int(L.get("v", 0)))
		ib = (lt.get("interiorBox", []) as Array).duplicate()
		if ib.size() >= 6:
			ib[3] = minf(float(ib[3]), float(ib[0]) + XaFurnish.MAX_ROOM.x)
			ib[5] = minf(float(ib[5]), float(ib[2]) + XaFurnish.MAX_ROOM.y)
	if ib.size() < 6 or float(ib[3]) - float(ib[0]) < 2.6 or float(ib[5]) - float(ib[2]) < 2.4:
		ib = _lot_box(L)
	var spec: Array = STORE_PIECES[kind]
	var piece: String = str(spec[0])
	var hold: Array = KTownStore.piece_rule(piece)
	if hold.is_empty() or not dims.has(piece):
		return out
	for r2_v: Variant in _plan_store(L, ib, piece, int(spec[1]), dims, occ):
		var r2: Dictionary = r2_v
		var y2: float = float(L.get("y", 0.0)) + float(r2["y_local"])
		if outdoor and ground != null:
			y2 = float(ground.call("height_at", float(r2["x"]), float(r2["z"])))
		out.append({"key": piece, "x": float(r2["x"]), "z": float(r2["z"]), "y": y2,
			"ry": float(r2["ry"]), "kg": float(hold[0]), "m3": float(hold[1]), "laid": true})
	return out


## a lot's frame: world (x, z) to its (u, v) (the inverse of er_sim_layer's _lot_local)
static func _local(L: Dictionary, x: float, z: float) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	var dx := x - float(L["x"])
	var dz := z - float(L["z"])
	return Vector2(dx * c - dz * s, dx * s + dz * c)


## an open lot's ground as a box in its own frame (its middle four fifths)
static func _lot_box(L: Dictionary) -> Array:
	var hw: float = float(L.get("w", 8.0)) * 0.4
	var hd: float = float(L.get("d", 8.0)) * 0.4
	return [-hw, 0.0, -hd, hw, 0.0, hd]


## the pieces along a room's back wall (two rows) and its side walls as far as the middle, kept off what is there
static func _plan_store(L: Dictionary, ib: Array, piece: String, n: int, dims: Dictionary, occupied: Array) -> Array:
	if n <= 0:
		return []
	var dm: Vector2 = dims[piece]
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
	var got: Array = EsInteriors.plan_room(L, ib, table, dims, occupied, dropped)
	return got.slice(0, n)
