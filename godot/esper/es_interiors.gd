extends RefCounted
## Esper's interiors (settlements/esper/PLAN.md section 5, E5): the reeve's house furnished, and the khan's and the
## serai's sleepers on drawn bunks. Furniture is the master catalog's (godot/data/vehicles/catalog-props.glb, read through
## krator/vehicles_loader.gd with only the pieces used prepared), Dasri for the household and Iziz for the office the reeve
## holds for the Empire; one MultiMesh a piece surface.
##
## THE BUNKS AND THE BEDS ARE ONE LAYOUT. bunk_spots() lays double bunks in rows along a building's inner walls (its kit's
## `interiorBox`); the sim takes its beds for the khan and the serai from the same function (two sleepers a bunk), so every
## sleeper there lies on a bunk that is drawn (Skywatch's 0 off-bed sleepers, made visible).
##
## Every record is plain data (`plan_*` return [{key, x, z, y, ry}] in the world frame); `build` draws records. Box
## colliders under every piece keep the walker out of the furniture.

const COL := "catalog-props"
const CELL_M := 40.0                # the furniture's MultiMeshes are split by this cell (each culled on its own)
const BUNK := "generic_trade_bunk"
## the field huts' bed rolls (es_sim_layer.HUT_ROLLS: one under each of the far hands who sleep there)
const ROLL := "dasri_floor_bed_roll"
const BUNK_W := 1.0
const BUNK_D := 2.0
const BUNK_GAP := 0.45
const WALL_GAP := 0.25
const BUNK_HOUSES := ["vern_caravanserai", "ds_jabal_caravanserai"]

## the reeve's ground floor, in the house's interior box as fractions (0..1 across x, 0..1 back to front in z), turns in
## quarter turns (0: facing the front, +z)
const REEVE_ROOM := [
	["dasri_mafraj_diwan", 0.30, 0.06, 0.0],
	["dasri_qishr_brazier_hearth", 0.30, 0.38, 0.0],
	["iziz_vassal_map_table", 0.70, 0.45, 0.0],
	["iziz_vassal_lectern", 0.70, 0.66, 2.0],
	["iziz_vassal_strongbox", 0.95, 0.30, 3.0],
	["iziz_vassal_house_altar", 0.72, 0.05, 0.0],
	["dasri_gypsum_cupboard", 0.04, 0.30, 1.0],
	["dasri_gypsum_cupboard", 0.04, 0.62, 1.0],
	["dasri_incense_sorting_table", 0.36, 0.86, 2.0],
]
## the serai's courtyard-side hall: the caravans' gear beside the bunks
const SERAI_GEAR := [
	["generic_trade_trough", 0.50, 0.93, 2.0],
	["generic_trade_hayrack", 0.30, 0.95, 2.0],
	["generic_trade_barrel", 0.72, 0.94, 2.0],
	["generic_trade_bin", 0.50, 0.55, 0.0],
	["dasri_tannur_double_oven", 0.50, 0.32, 0.0],
]
## the lancers' arms and their hearth on the khan's front wall (the bunks have the back and the sides)
const KHAN_GEAR := [
	["generic_trade_weapon_rack", 0.40, 0.97, 2.0],
	["generic_trade_weapon_rack", 0.60, 0.97, 2.0],
	["generic_trade_armour_stand", 0.33, 0.95, 2.0],
	["generic_trade_armour_stand", 0.67, 0.95, 2.0],
	["generic_poor_hearth", 0.50, 0.96, 2.0],
]

## the public houses (2026-11-30, the owner: "work on interiors"): each kit piece's ground floor from a table, every lot
## of that piece furnished alike. Fractions of the interior box as above; the pieces the master catalog has nearest the
## Bowl's Dasri and Iziz trades (Sahelian looms, the Rus forge set, the Reed Lake bar, the Yuni tavern table)
const PUBLIC_ROOMS := {
	"vern_tavern": [
		["reedlake_common_bar", 0.50, 0.05, 0.0], ["yuni_common_tavern_table", 0.25, 0.45, 0.0], ["yuni_common_tavern_table", 0.75, 0.45, 0.0],
		["yuni_common_tavern_table", 0.50, 0.75, 0.0], ["hl_rus_log_bench", 0.25, 0.30, 0.0], ["hl_rus_log_bench", 0.75, 0.30, 0.0],
		["generic_trade_barrel", 0.06, 0.20, 1.0], ["generic_trade_barrel", 0.94, 0.20, 3.0], ["dasri_qishr_brazier_hearth", 0.06, 0.80, 1.0]],
	"vern_bakery": [
		["dasri_tannur_double_oven", 0.25, 0.06, 0.0], ["dasri_tannur_double_oven", 0.70, 0.06, 0.0], ["dasri_incense_sorting_table", 0.45, 0.45, 0.0],
		["generic_trade_larder", 0.05, 0.50, 1.0], ["generic_trade_bin", 0.94, 0.45, 3.0], ["generic_trade_display", 0.50, 0.92, 2.0]],
	"vern_smithy": [
		["generic_trade_forge", 0.30, 0.08, 0.0], ["generic_trade_anvil", 0.32, 0.45, 0.0], ["hl_rus_quench_barrel", 0.62, 0.40, 0.0],
		["generic_trade_weapon_rack", 0.92, 0.50, 3.0], ["generic_trade_bin", 0.70, 0.88, 2.0]],
	"vern_weaver": [
		["yuni_sahelian_loom", 0.28, 0.20, 0.0], ["yuni_sahelian_loom", 0.70, 0.20, 0.0], ["dasri_gypsum_cupboard", 0.04, 0.60, 1.0],
		["generic_trade_display", 0.55, 0.90, 2.0]],
	"vern_provisioner": [
		["jimjam_common_counter", 0.50, 0.70, 2.0], ["generic_trade_larder", 0.20, 0.05, 0.0], ["generic_trade_larder", 0.50, 0.05, 0.0],
		["generic_trade_barrel", 0.80, 0.08, 0.0], ["generic_trade_bin", 0.06, 0.45, 1.0]],
	"vern_watch_house": [
		["generic_trade_bunk", 0.20, 0.12, 0.0], ["generic_trade_bunk", 0.45, 0.12, 0.0], ["generic_trade_weapon_rack", 0.92, 0.40, 3.0],
		["iziz_vassal_map_table", 0.55, 0.70, 0.0]],
	"vern_scribe": [
		["yuni_order_reading_table", 0.45, 0.45, 0.0], ["iziz_vassal_lectern", 0.80, 0.45, 3.0], ["jimjam_common_almanac_shelf", 0.40, 0.04, 0.0]],
	"vern_apothecary": [
		["ard_apothecary_bronze_alembic_bench", 0.45, 0.10, 0.0], ["dalab_common_shelf", 0.04, 0.45, 1.0], ["dalab_common_shelf", 0.96, 0.45, 3.0],
		["generic_trade_display", 0.50, 0.85, 2.0]],
	"ds_jabal_spice_khan": [
		["dasri_incense_sorting_table", 0.40, 0.40, 0.0], ["dasri_halite_tally_scale", 0.75, 0.40, 0.0], ["generic_trade_bin", 0.20, 0.05, 0.0],
		["generic_trade_bin", 0.60, 0.05, 0.0], ["generic_trade_display", 0.50, 0.90, 2.0]],
	"ds_jabal_hammam_cistern": [
		["hl_rus_log_bench", 0.10, 0.50, 1.0], ["hl_rus_log_bench", 0.90, 0.50, 3.0]],
}

static var _ib_cache := {}


## every catalog piece Esper's interiors take (the subset pack's --only list: tools/vehicles_pack.py)
static func catalog_keys() -> Array:
	var ks := {}
	for t: Array in [REEVE_ROOM, SERAI_GEAR, KHAN_GEAR]:
		for row: Array in t:
			ks[row[0]] = true
	for k: String in PUBLIC_ROOMS.keys():
		for row: Array in PUBLIC_ROOMS[k]:
			ks[row[0]] = true
	ks[BUNK] = true
	ks[ROLL] = true
	var eg: GDScript = load("res://esper/es_goods.gd")   # (loaded, not preloaded: es_goods.gd preloads this script)
	for sp: Variant in (eg.get_script_constant_map()["STORE_PIECES"] as Dictionary).values():
		ks[str((sp as Array)[0])] = true
	ks[str(eg.get_script_constant_map()["FIELD_PIECE"])] = true
	var out: Array = ks.keys()
	out.sort()
	return out


## a kit piece's interior box [x0, y0, z0, x1, y1, z1] in its own frame (the kit's glb.json `lighting.interiorBox`)
static func interior_box(kit: String, key: String) -> Array:
	var ck := kit + ":" + key
	if _ib_cache.has(ck):
		return _ib_cache[ck]
	var path := "res://data/esper/kits/%s.glb.json" % kit
	if not FileAccess.file_exists(path):
		path = "res://data/kits/%s.glb.json" % kit
	var out: Array = []
	if FileAccess.file_exists(path):
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if j is Dictionary:
			var p: Dictionary = ((j as Dictionary).get("prototypes", {}) as Dictionary).get(key + "#0", {})
			out = ((p.get("lighting", {}) as Dictionary).get("interiorBox", []) as Array)
	_ib_cache[ck] = out
	return out


static func _to_world(L: Dictionary, u: float, v: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))


## double bunks for `n_beds` sleepers along the box's back wall, then its two side walls, then a second row in front of the
## back one; [{u, v, ry_local, pos (world Vector2), ry (world)}] one a bunk. Two beds a bunk.
static func bunk_spots(L: Dictionary, ib: Array, n_beds: int) -> Array:
	var out: Array = []
	if ib.size() < 6:
		return out
	var x0: float = float(ib[0]) + WALL_GAP
	var x1: float = float(ib[3]) - WALL_GAP
	var z0: float = float(ib[2]) + WALL_GAP
	var z1: float = float(ib[5]) - WALL_GAP
	var need: int = int(ceil(float(n_beds) / 2.0))
	var step: float = BUNK_W + BUNK_GAP
	var rows: Array = []
	# the back wall: bunks side by side, heads to the wall (their length along z)
	var bx: float = x0 + BUNK_D + BUNK_GAP + BUNK_W * 0.5
	while bx <= x1 - BUNK_D - BUNK_GAP - BUNK_W * 0.5 + 1e-3:
		rows.append([bx, z0 + BUNK_D * 0.5, 0.0])
		bx += step
	# the side walls: heads to the wall (their length along x), from the back corner toward the front
	var sz: float = z0 + BUNK_W * 0.5
	while sz <= z1 - BUNK_W * 0.5 - 3.0:
		rows.append([x0 + BUNK_D * 0.5, sz, PI * 0.5])
		rows.append([x1 - BUNK_D * 0.5, sz, -PI * 0.5])
		sz += step
	# a second row in front of the back one, an aisle of 1.4 m between
	bx = x0 + BUNK_D + BUNK_GAP + BUNK_W * 0.5
	while bx <= x1 - BUNK_D - BUNK_GAP - BUNK_W * 0.5 + 1e-3:
		rows.append([bx, z0 + BUNK_D * 1.5 + 1.4, 0.0])
		bx += step
	for i in range(mini(need, rows.size())):
		var r: Array = rows[i]
		out.append({"u": r[0], "v": r[1], "ry_local": r[2], "pos": _to_world(L, float(r[0]), float(r[1])), "ry": float(L.get("ry", 0.0)) + float(r[2])})
	return out


## the roofed cells of a kit piece over its interior box: a 0.5 m grid in the piece's own frame, a cell marked where any
## triangle lies wholly above `ymin` over it (the ranges' roofs and the arcades'; the open courtyard stays unmarked)
static func roof_grid(P: Dictionary, ib: Array, ymin: float = 3.0, cell: float = 0.5) -> Dictionary:
	var x0: float = float(ib[0])
	var z0: float = float(ib[2])
	var nx: int = int(ceil((float(ib[3]) - x0) / cell))
	var nz: int = int(ceil((float(ib[5]) - z0) / cell))
	var g := PackedByteArray()
	g.resize(nx * nz)
	for s_v: Variant in (P.get("surfaces", []) as Array):
		var arr: Array = (s_v as Dictionary)["arrays"]
		if arr.size() <= Mesh.ARRAY_INDEX:
			continue   # a city that dropped its CPU-side arrays (KratorMultikitCity.keep_arrays false)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
		var nt: int = I.size() / 3 if I.size() > 0 else V.size() / 3
		for t in range(nt):
			var a: Vector3 = V[I[t * 3]] if I.size() > 0 else V[t * 3]
			var b: Vector3 = V[I[t * 3 + 1]] if I.size() > 0 else V[t * 3 + 1]
			var c: Vector3 = V[I[t * 3 + 2]] if I.size() > 0 else V[t * 3 + 2]
			if minf(a.y, minf(b.y, c.y)) < ymin:
				continue
			var i0: int = clampi(int(floor((minf(a.x, minf(b.x, c.x)) - x0) / cell)), 0, nx - 1)
			var i1: int = clampi(int(floor((maxf(a.x, maxf(b.x, c.x)) - x0) / cell)), 0, nx - 1)
			var j0: int = clampi(int(floor((minf(a.z, minf(b.z, c.z)) - z0) / cell)), 0, nz - 1)
			var j1: int = clampi(int(floor((maxf(a.z, maxf(b.z, c.z)) - z0) / cell)), 0, nz - 1)
			for j in range(j0, j1 + 1):
				for i in range(i0, i1 + 1):
					g[j * nx + i] = 1
	return {"g": g, "nx": nx, "nz": nz, "x0": x0, "z0": z0, "cell": cell}


## double bunks for `n_beds` sleepers round the edges of the open courtyard a roof grid leaves (a khan's people sleep out
## in the courtyard on the hot nights): rows along its back and front edges (heads to the arcade), then its two sides
static func courtyard_bunks(L: Dictionary, grid: Dictionary, n_beds: int) -> Array:
	var out: Array = []
	var nx: int = grid["nx"]
	var nz: int = grid["nz"]
	var g: PackedByteArray = grid["g"]
	var cell: float = grid["cell"]
	# the courtyard: the open cells' extent, shrunk by a cell so a bunk never touches a column line
	var umin := INF
	var umax := -INF
	var vmin := INF
	var vmax := -INF
	for j in range(nz):
		for i in range(nx):
			if g[j * nx + i] == 0:
				var u: float = float(grid["x0"]) + (float(i) + 0.5) * cell
				var v: float = float(grid["z0"]) + (float(j) + 0.5) * cell
				umin = minf(umin, u)
				umax = maxf(umax, u)
				vmin = minf(vmin, v)
				vmax = maxf(vmax, v)
	if umin == INF:
		return out
	umin += cell + WALL_GAP
	umax -= cell + WALL_GAP
	vmin += cell + WALL_GAP
	vmax -= cell + WALL_GAP
	var need: int = int(ceil(float(n_beds) / 2.0))
	var step: float = BUNK_W + BUNK_GAP
	var rows: Array = []
	var u := umin + BUNK_D + BUNK_GAP + BUNK_W * 0.5
	while u <= umax - BUNK_D - BUNK_GAP - BUNK_W * 0.5 + 1e-3:
		rows.append([u, vmin + BUNK_D * 0.5, 0.0])
		rows.append([u, vmax - BUNK_D * 0.5, PI])
		u += step
	var v := vmin + BUNK_W * 0.5
	while v <= vmax - BUNK_W * 0.5 + 1e-3:
		rows.append([umin + BUNK_D * 0.5, v, PI * 0.5])
		rows.append([umax - BUNK_D * 0.5, v, -PI * 0.5])
		v += step
	for i in range(mini(need, rows.size())):
		var r: Array = rows[i]
		out.append({"u": r[0], "v": r[1], "ry_local": r[2], "pos": _to_world(L, float(r[0]), float(r[1])), "ry": float(L.get("ry", 0.0)) + float(r[2])})
	return out


## the catalog's footprints (w, d) by key, from the pack's json (Esper's subset pack, else the full one)
static func catalog_dims() -> Dictionary:
	var out := {}
	var path := "res://data/esper/props/catalog-props.glb.json"
	if not FileAccess.file_exists(path):
		path = "res://data/vehicles/catalog-props.glb.json"
	if not FileAccess.file_exists(path):
		return out
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not doc is Dictionary:
		return out
	var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
	for k: String in protos.keys():
		if k.ends_with("#0"):
			var m: Dictionary = protos[k]
			out[k.trim_suffix("#0")] = Vector2(float(m.get("w", 0.0)), float(m.get("d", 0.0)))
	return out


## the furnished ground floor of a lot from a layout table (fractions of its interior box)
## `dims`: key -> Vector2(w, d) (the catalog's footprints); with them every piece is kept inside the box and off every
## piece placed before it (and off `occupied`: [[u, v, half_u, half_v]], the bunks already in the room), slid in 0.6 m
## steps across then along the room until it is clear, or dropped (counted in `dropped`) when the room has no place left
static func plan_room(L: Dictionary, ib: Array, table: Array, dims: Dictionary = {}, occupied: Array = [], dropped: Array = []) -> Array:
	var out: Array = []
	if ib.size() < 6:
		return out
	var placed: Array = occupied.duplicate()
	for row_v: Variant in table:
		var row: Array = row_v
		var u: float = lerpf(float(ib[0]) + 0.6, float(ib[3]) - 0.6, float(row[1]))
		var v: float = lerpf(float(ib[2]) + 0.6, float(ib[5]) - 0.6, float(row[2]))
		if dims.has(str(row[0])):
			var dm: Vector2 = dims[str(row[0])]
			var hu: float = (dm.y if int(row[3]) % 2 == 1 else dm.x) * 0.5 + 0.05
			var hv: float = (dm.x if int(row[3]) % 2 == 1 else dm.y) * 0.5 + 0.05
			var found := false
			for step in range(0, 17):
				# 0, +1, -1, +2, -2 ... steps across the room, then the same along it
				var k: int = (step + 1) / 2 * (1 if step % 2 == 1 else -1)
				for axis in range(2):
					var cu: float = u + (float(k) * 0.6 if axis == 0 else 0.0)
					var cv: float = v + (float(k) * 0.6 if axis == 1 else 0.0)
					cu = clampf(cu, float(ib[0]) + hu, float(ib[3]) - hu)
					cv = clampf(cv, float(ib[2]) + hv, float(ib[5]) - hv)
					var clear := true
					for o_v: Variant in placed:
						var o: Array = o_v
						if absf(cu - float(o[0])) < hu + float(o[2]) and absf(cv - float(o[1])) < hv + float(o[3]):
							clear = false
							break
					if clear:
						u = cu
						v = cv
						found = true
						break
				if found:
					break
			if not found:
				dropped.append(str(row[0]))
				continue
			placed.append([u, v, hu, hv])
		var p := _to_world(L, u, v)
		out.append({"key": str(row[0]), "x": p.x, "z": p.y, "y_local": float(ib[1]), "ry": float(L.get("ry", 0.0)) + float(row[3]) * PI * 0.5,
			"u": u, "v": v, "q": int(row[3])})
	return out


# ------------------------------------------------------------------------------------------------ drawing
var loader: KratorVehiclesLoader = null
var stats := {"pieces": 0, "bunks": 0, "colliders": 0, "missing": []}


func build(parent: Node3D, town: RefCounted, sim: Node) -> void:
	var t0 := Time.get_ticks_msec()
	var lots: Array = town.call("_plan_lots")
	var by_key := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not by_key.has(str(L["key"])):
			by_key[str(L["key"])] = L
	var records: Array = []
	var dims := catalog_dims()
	var dropped: Array = []
	# the reeve's house (the town's one rich house, its Iziz-appointed head) and the gear of the khan and the serai
	for spec: Array in [["vern_house_rich_a", "iziz-vernacular", REEVE_ROOM], ["vern_caravanserai", "iziz-vernacular", KHAN_GEAR],
			["ds_jabal_caravanserai", "dasri", SERAI_GEAR]]:
		if not by_key.has(spec[0]):
			continue
		var L2: Dictionary = by_key[spec[0]]
		var ib: Array = interior_box(str(spec[1]), str(spec[0]))
		for r_v: Variant in plan_room(L2, ib, spec[2], dims, [], dropped):
			var r: Dictionary = r_v
			r["y"] = float(L2["y"]) + float(r["y_local"])
			r["room"] = str(L2["id"])
			records.append(r)
	# the public houses: every lot of each furnished piece
	var rooms := 0
	for L_v: Variant in lots:
		var L4: Dictionary = L_v
		var key4: String = str(L4["key"])
		if not PUBLIC_ROOMS.has(key4):
			continue
		var ib4: Array = interior_box(str(L4.get("kit", "iziz-vernacular")), key4)
		if ib4.size() < 6:
			continue
		for r_v: Variant in plan_room(L4, ib4, PUBLIC_ROOMS[key4], dims, [], dropped):
			var r4: Dictionary = r_v
			r4["y"] = float(L4["y"]) + float(r4["y_local"])
			r4["room"] = str(L4["id"])
			records.append(r4)
		rooms += 1
	stats["public_rooms"] = rooms
	stats["dropped"] = dropped.size()
	# the bunks under the sim's beds in the khan and the serai
	if sim != null:
		var places: Dictionary = sim.get("places")
		for pid: String in places.keys():
			var p: Dictionary = places[pid]
			for r_v: Variant in (p.get("rolls", []) as Array):
				var rl: Dictionary = r_v
				var Lr: Dictionary = p["lot"]
				records.append({"key": ROLL, "x": (rl["pos"] as Vector2).x, "z": (rl["pos"] as Vector2).y, "y": float(Lr["y"]) + 0.03,
					"ry": float(rl["ry"])})
				stats["bed_rolls"] = int(stats.get("bed_rolls", 0)) + 1
			if not str(p.get("key", "")) in BUNK_HOUSES:
				continue
			for b_v: Variant in (p.get("bunks", []) as Array):
				var b: Dictionary = b_v
				var L3: Dictionary = p["lot"]
				records.append({"key": BUNK, "x": (b["pos"] as Vector2).x, "z": (b["pos"] as Vector2).y, "y": float(L3["y"]) + float(b.get("y_local", 0.0)), "ry": float(b["ry"])})
				stats["bunks"] += 1
		# the store furniture the sim's capacities are counted on (es_goods.gd): the sacks, jars, bins and hay racks laid along
		# the stores', shops' and works' walls, and the sacks at each field's middle
		for pid2: String in places.keys():
			for c_v: Variant in ((places[pid2] as Dictionary).get("containers", []) as Array):
				var cr: Dictionary = c_v
				if bool(cr.get("draw", false)):
					records.append({"key": str(cr["key"]), "x": float(cr["x"]), "z": float(cr["z"]), "y": float(cr["y"]), "ry": float(cr["ry"])})
					stats["stores"] = int(stats.get("stores", 0)) + 1
	# the pieces: only these prepared from the 450-piece pack
	# Esper's own subset pack (tools/vehicles_pack.py --export-glb catalog-props --only <its 17 keys> --out
	# godot/data/esper/props: 1.2 MB against 30), the full pack as the fallback
	loader = KratorVehiclesLoader.new("res://data/esper/props" if FileAccess.file_exists("res://data/esper/props/catalog-props.glb") else "res://data/vehicles")
	stats["pack"] = loader.data_dir
	for r_v: Variant in records:
		loader.only_protos["%s:%s#0" % [COL, str((r_v as Dictionary)["key"])]] = true
	if not loader.ensure_collection(COL):
		stats["error"] = "catalog-props not loaded"
		return
	var root := Node3D.new()
	root.name = "Interiors"
	parent.add_child(root)
	# one MultiMesh a piece a CELL_M cell: the visibility range is measured to a MultiMesh's middle, so one spanning the
	# town (the taverns' benches 140 m apart) was culled from inside the very room it furnishes
	var by_piece := {}
	for r_v: Variant in records:
		var r2: Dictionary = r_v
		var gk := "%s@%d,%d" % [str(r2["key"]), int(floor(float(r2["x"]) / CELL_M)), int(floor(float(r2["z"]) / CELL_M))]
		if not by_piece.has(gk):
			by_piece[gk] = []
		(by_piece[gk] as Array).append(Transform3D(Basis(Vector3.UP, float(r2["ry"])), Vector3(float(r2["x"]), float(r2["y"]), float(r2["z"]))))
	var body := StaticBody3D.new()
	body.name = "InteriorColliders"
	root.add_child(body)
	for gkey: String in by_piece.keys():
		var key := gkey.get_slice("@", 0)
		var P: Dictionary = loader.get_proto(COL, key, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(key):
				(stats["missing"] as Array).append(key)
			continue
		var xfs: Array = by_piece[gkey]
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [gkey.replace("@", "_").replace(",", "_"), si]
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # indoors: the room's light is the kit's rig
			mmi.visibility_range_end = 60.0
			root.add_child(mmi)
			si += 1
		# a box collider a piece, its footprint and height from the catalog's own bounds
		var m: Dictionary = P["meta"]
		var size := Vector3(maxf(0.2, float(m.get("w", 1.0))), maxf(0.2, float(m.get("h", 1.0))), maxf(0.2, float(m.get("d", 1.0))))
		for xf_v: Variant in xfs:
			var xf: Transform3D = xf_v
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = size
			cs.shape = bs
			cs.transform = Transform3D(xf.basis, xf.origin + Vector3(0.0, size.y * 0.5, 0.0))
			body.add_child(cs)
			stats["colliders"] += 1
		stats["pieces"] += xfs.size()
	stats["ms"] = Time.get_ticks_msec() - t0
	stats["records"] = records
