extends RefCounted
## Erehwon City's Godot-native hybrid capital builder (`s57bkv9741`, pop. ~35,000, ~2,440 lots across 9 kits:
## `xanadu`, `xanadu-garden`, `xanadu-citadel`, `xanadu-atitlan`, `xanadu-temples`, `dasri`, `iziz-vernacular`, `qiblai`, `xanadu-scrap`).
## Builds:
##   1. MultiMesh-batched urban buildings, Citadel palaces/walls, Iziz & Dasri Trade Mission / Embassy Compound,
##      slope-sunk vernacular homes (`~cellar/one/two`), and neighbor-aware mural-painted Atitlan terraces (`xa_atl_*`),
##      with battered lake-stone plinths & exterior stone threshold stairs (`XsLakeTownBuild`);
##   2. 800+ tileable `8 m` Public, Bath, Temple, River, Boulevard & Citadel garden tiles (`GardenTiles`) seated edge-to-edge
##      with flush dressed-ashlar garden terrace skirts and walkable paving/gate colliders;
##   3. Watercraft fleet (`Boats`: Sultan's `xa_barge`, `xa_lake_barge`, `xa_launch`, `xa_dugout`) moored at `-520.0 m`;
##   4. Flowing Alph Meltwater Stream water surface (`AlphStream`);
##   4b. The timber port (`Port`, krator/docks/kdocks.gd on the Modular Wooden Docks): a wharf along the shore between and
##      beside the stone quays, on support frames into the bed, finger piers out, boats moored along them;
##   5. All 33 urban animated `KratorHeroStationRig` stations (`HeroStations`) and 31 cultural/diplomatic/pilgrimage/cargo
##      setpieces & fauna (`Setpieces`), plus oil-dynamo avenue streetlamps (`T.lit.s57bkv9741 = 0.35`).
## (The Caves of Ice `er.caves` is mounted independently via `res://xanadu/xa_caves_of_ice_mount.gd`.)

const CdPlace := preload("res://citadel/cd_place.gd")
const ThPlan := preload("res://two_horns/th_plan.gd")
const BdPlan := preload("res://bay_dome/bd_plan.gd")
const XaErehwonHarbour := preload("res://xanadu/xa_erehwon_harbour.gd")
const XaWardLife := preload("res://xanadu/xa_ward_life.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaCavesOfIceTown := preload("res://xanadu/xa_caves_of_ice_town.gd")
const KDocks := preload("res://krator/docks/kdocks.gd")
const RxBuildings := preload("res://royal_xanadu/rx_buildings.gd")
const RxGardens := preload("res://royal_xanadu/rx_gardens.gd")
const RxShopSigns := preload("res://royal_xanadu/rx_shop_signs.gd")
const RxFurnish := preload("res://royal_xanadu/rx_furnish.gd")
const RxLivingWorld := preload("res://royal_xanadu/rx_living_world.gd")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")

const DATA_DIR := "res://data/erehwon-city"
const LAKE_LVL := -520.0

var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var _h_q := PackedByteArray()
var _nx := 0
var _nz := 0
var _x0 := -1600.0
var _z0 := -1600.0
var _step := 4.0
var _datum_m := LAKE_LVL
var stats := {}
var rx_plans: Array = []
var _split_cache: Dictionary = {}


func load_data(dir: String = DATA_DIR) -> bool:
	var l_p := dir + "/town-laid.json"
	var gm_p := dir + "/town-ground.json"
	var gb_p := dir + "/town-ground.bin"
	if not FileAccess.file_exists(l_p) or not FileAccess.file_exists(gm_p) or not FileAccess.file_exists(gb_p):
		return false
	var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
	var gd: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
	if not (ld is Dictionary) or not (gd is Dictionary):
		return false
	var base_ld: Dictionary = CdPlace.trim(ld as Dictionary) if CdPlace.on() else ld as Dictionary      # (--no-citadel opts out; default trims old palace)
	laid = XaErehwonHarbour.augment_erehwon_laid(BdPlan.trim_erehwon_laid(ThPlan.trim_erehwon_laid(base_ld)))
	ground_meta = gd as Dictionary
	_h_q = FileAccess.get_file_as_bytes(gb_p)
	_nx = int(ground_meta.get("nx", 0))
	_nz = int(ground_meta.get("nz", 0))
	_x0 = float(ground_meta.get("x0", -1600.0))
	_z0 = float(ground_meta.get("z0", -1600.0))
	_step = float(ground_meta.get("step", 4.0))
	_datum_m = float(ground_meta.get("datum_m", LAKE_LVL))
	return _nx > 1 and _nz > 1 and _h_q.size() >= _nx * _nz * 2


func _grid_y(ix: int, iz: int) -> float:
	var cx := clampi(ix, 0, _nx - 1)
	var cz := clampi(iz, 0, _nz - 1)
	var q := _h_q.decode_s16((cz * _nx + cx) * 2)
	return _datum_m + (0.0 if q == -32768 else float(q) * 0.1)


func height_at(x: float, z: float) -> float:
	if _nx <= 1 or _nz <= 1:
		return _datum_m
	var fx := (x - _x0) / _step
	var fz := (z - _z0) / _step
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	if ix < 0 or iz < 0 or ix >= _nx - 1 or iz >= _nz - 1:
		return _grid_y(ix, iz)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	return lerpf(
		lerpf(_grid_y(ix, iz), _grid_y(ix + 1, iz), tx),
		lerpf(_grid_y(ix, iz + 1), _grid_y(ix + 1, iz + 1), tx),
		tz
	)


func split_lots() -> Dictionary:
	var bldgs: Array = []
	var gardens: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = _datum_m + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = _datum_m + float(L["base"])
		if bool(L.get("garden", false)):
			gardens.append(L)
		else:
			bldgs.append(L)
	return {"buildings": bldgs, "gardens": gardens}


func boat_lots() -> Array:
	var out: Array = []
	for b_v: Variant in (laid.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		b["y"] = LAKE_LVL + float(b.get("y", 0.1))
		if not b.has("kit"):
			b["kit"] = "xanadu"
		out.append(b)
	return out


func all_proto_lots() -> Array:
	var sp := split_lots()
	var all: Array = sp["buildings"]
	all.append_array(sp["gardens"] as Array)
	all.append_array(boat_lots())
	return all


func new_city() -> KratorMultikitCity:
	return null


static func warm_materials() -> void:
	RxBuildings.get_cd_mats()
	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)


## Phase 1 (< 4.5 s): Plans Royal Xanadu buildings & builds Tier-0 Exterior MultiMeshes,
## Grand Imperial Docks, Timber Port, Moored Fleet, Ways, Alph Stream & Street Lamps so Erehwon looks crisp immediately!
func build_superficial(parent: Node3D, ext_height: Callable = Callable(), skip_port_audit: bool = false, defer_gardens: bool = false) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	_split_cache = split_lots()
	var bldg_lots: Array = _split_cache["buildings"]
	var garden_lots: Array = _split_cache["gardens"]
	var ways: Array = laid.get("ways", [])

	var laps := {}
	var tl := Time.get_ticks_msec()
	rx_plans = RxBuildings.plan_lots(bldg_lots, h_fn, ways)
	# Propagate planned rx_plan & doors back to laid["lots"] by id so PlacedErehwonSim & Inspector share exact coordinates!
	var by_id := {}
	for b_v: Variant in bldg_lots:
		var bd: Dictionary = b_v
		by_id[str(bd.get("id", ""))] = bd
	for raw_v: Variant in (laid.get("lots", []) as Array):
		var rl: Dictionary = raw_v
		var rid := str(rl.get("id", ""))
		if by_id.has(rid):
			var planned_l: Dictionary = by_id[rid]
			if planned_l.has("rx_plan"):
				rl["rx_plan"] = planned_l["rx_plan"]
				rl["kit"] = "royal_xanadu"
				rl["y"] = float(planned_l.get("y", _datum_m)) - _datum_m
				if planned_l.has("name"):
					rl["name"] = planned_l["name"]
	laps["plan"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	var ext_rep := RxBuildings.build_superficial(parent, rx_plans, boat_lots(), h_fn)
	laps["exteriors"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	var g_rep := {}
	if not defer_gardens:
		g_rep = build_gardens(parent, h_fn)
		laps["gardens"] = Time.get_ticks_msec() - tl
		tl = Time.get_ticks_msec()

	var st := {
		"royal_xanadu": true,
		"houses": int(ext_rep.get("houses", 0)),
		"great_buildings": int(ext_rep.get("great_buildings", 0)),
		"boats_placed": int(ext_rep.get("boats_placed", 0)),
		"garden_lots_placed": garden_lots.size(),
		"pocket_gardens": int(g_rep.get("pocket_gardens", 0)),
		"gardens_deferred": defer_gardens,
		"port_deferred": defer_gardens,
		"lots_placed": int(ext_rep.get("houses", 0)) + int(ext_rep.get("great_buildings", 0)) + garden_lots.size(),
		"massing_lots": 0,
	}
	st["imperial_harbour"] = XaErehwonHarbour.build(parent, h_fn)
	if not defer_gardens:
		st["port"] = build_port(parent, h_fn, bldg_lots, skip_port_audit)
	laps["port"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	st["ways"] = XsLakeTownBuild.build_ways(parent, ways, h_fn, bldg_lots)
	st["alph_segments"] = _build_alph_stream(parent, h_fn)
	st["lamps"] = _build_lamp_posts(parent, h_fn)
	laps["ways_alph_lamps"] = Time.get_ticks_msec() - tl
	st["laps"] = laps
	st["superficial_ms"] = Time.get_ticks_msec() - t0
	stats = st
	return st


func build_gardens(parent: Node3D, ext_height: Callable = Callable()) -> Dictionary:
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var garden_lots: Array = _split_cache.get("gardens", [])
	var orchard_lots: Array = []
	for p_v: Variant in rx_plans:
		var pd: Dictionary = p_v
		if str(pd.get("special", "")) == "xa_orchard_plot":
			orchard_lots.append(pd["lot"])
	var g_rep := RxGardens.build(parent, garden_lots, orchard_lots, h_fn)
	stats["pocket_gardens"] = int(g_rep.get("pocket_gardens", 0))
	stats["gardens_deferred"] = false
	return g_rep


## Phase 2 (Background Worker Streaming): Builds Sprinkled Citadel Gardens (if deferred from Phase 1),
## Tier-1 1K PBR Interior Envelopes, Walkable Doorway-Gapped Colliders,
## Street-Level `[E]`-Readable Shop Signs & 3D Emblems, Multi-Zone Room Furniture, and Warm Lights!
## When `defer_outdoor_rigs` is true (interactive close-in spawn), the 64 individual station/setpiece GLB parses run right after Frame 1 in `build_outdoor_rigs`.
func build_detail_interiors(parent: Node3D, ext_height: Callable = Callable(), defer_outdoor_rigs: bool = false) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var bldg_lots: Array = _split_cache.get("buildings", [])
	var laps: Dictionary = stats.get("laps", {})

	var tl := Time.get_ticks_msec()
	if bool(stats.get("gardens_deferred", false)):
		build_gardens(parent, h_fn)
		laps["gardens"] = Time.get_ticks_msec() - tl
		tl = Time.get_ticks_msec()
	if bool(stats.get("port_deferred", false)):
		stats["port"] = build_port(parent, h_fn, bldg_lots, true)
		stats["port_deferred"] = false
		laps["port"] = int(laps.get("port", 0)) + (Time.get_ticks_msec() - tl)
		tl = Time.get_ticks_msec()
	var int_rep := RxBuildings.build_interiors_and_colliders(parent, rx_plans)
	laps["interior_shells"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	var sign_reg := RxShopSigns.build(parent, rx_plans)
	# Propagate generated shop names back onto laid["lots"] for WorldInspector!
	var by_id := {}
	for p_v: Variant in rx_plans:
		var pd: Dictionary = p_v
		var ld: Dictionary = pd.get("lot", {})
		if ld.has("name"):
			by_id[str(pd.get("id", ""))] = str(ld["name"])
	if not by_id.is_empty():
		for raw_v: Variant in (laid.get("lots", []) as Array):
			var rl: Dictionary = raw_v
			var rid := str(rl.get("id", ""))
			if by_id.has(rid):
				rl["name"] = by_id[rid]
	laps["shop_signs"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	var furn_rep := RxFurnish.build_all(parent, rx_plans)
	laps["furnish"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()

	var lw_rep := RxLivingWorld.build(parent, rx_plans, furn_rep.get("records", []) as Array, _split_cache.get("gardens", []) as Array, h_fn)
	laps["living_world"] = Time.get_ticks_msec() - tl
	tl = Time.get_ticks_msec()
	stats["living_world"] = lw_rep

	var role_map := {}
	for p_v: Variant in rx_plans:
		var pd: Dictionary = p_v
		role_map[str(pd.get("id", ""))] = pd.get("cls", {})
	parent.set_meta("lot_roles", role_map)
	stats["outdoor_rigs_deferred"] = defer_outdoor_rigs
	if not defer_outdoor_rigs:
		build_outdoor_rigs(parent, h_fn, role_map)
		laps["life_stations_setpieces"] = Time.get_ticks_msec() - tl

	stats["rooms_built"] = int(int_rep.get("rooms_built", 0))
	stats["collider_shapes"] = int(int_rep.get("collider_shapes", 0))
	stats["shop_signs"] = (sign_reg.get("signs") as Array).size() if sign_reg != null else 0
	stats["furniture_items"] = int(furn_rep.get("furniture_items", 0))
	stats["beds"] = int(furn_rep.get("beds", 0))
	stats["detail_ms"] = Time.get_ticks_msec() - t0
	stats["build_ms"] = int(stats.get("superficial_ms", 0)) + int(stats["detail_ms"])
	return stats


func build_outdoor_rigs(parent: Node3D, ext_height: Callable = Callable(), p_role_map: Dictionary = {}) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var h_fn: Callable = ext_height if ext_height.is_valid() else Callable(self, "height_at")
	var bldg_lots: Array = _split_cache.get("buildings", [])
	var role_map := p_role_map
	if role_map.is_empty():
		for p_v: Variant in rx_plans:
			var pd: Dictionary = p_v
			role_map[str(pd.get("id", ""))] = pd.get("cls", {})
	stats["ward_life"] = XaWardLife.build(parent, bldg_lots, h_fn, role_map)
	stats["stations"] = _build_stations(parent, h_fn)
	stats["setpieces"] = _build_setpieces(parent, h_fn)
	stats["outdoor_rigs_deferred"] = false
	var laps: Dictionary = stats.get("laps", {})
	laps["life_stations_setpieces"] = Time.get_ticks_msec() - t0
	return {"ward_life": stats["ward_life"], "stations": stats["stations"], "setpieces": stats["setpieces"]}


func build(parent: Node3D, _p_city: KratorMultikitCity = null, ext_height: Callable = Callable()) -> Dictionary:
	build_superficial(parent, ext_height)
	return build_detail_interiors(parent, ext_height)


## the waterfront the port is laid along (the town's frame: the lake at -z): from the west beach past the quays, the
## drydock and the boatshed to the fish racks, in PORT_SEG stretches so each follows its own shore
const PORT_X := [-520.0, 720.0]
const PORT_Z := -29.0
const PORT_SEG := 96.0

## the moored boats as lots, so no wharf or pier is laid over them (a barge's length along its local z)
func _boat_keepouts() -> Array:
	var out: Array = []
	for b: Dictionary in boat_lots():
		var long := 30.0 if str(b.get("key", "")).contains("barge") else 12.0
		out.append({"key": "moored_" + str(b.get("key", "")), "x": b["x"], "z": b["z"], "ry": b.get("ry", 0.0), "w": 8.0, "d": long})
	out.append_array(XaErehwonHarbour.dock_keepouts())
	return out


func port_plan(h_fn: Callable, bldg_lots: Array) -> Array:
	var stretches: Array = []
	var x := float(PORT_X[0])
	while x < float(PORT_X[1]) - 1.0:
		stretches.append({"a": Vector2(x, PORT_Z), "b": Vector2(minf(x + PORT_SEG, float(PORT_X[1])), PORT_Z), "lake": Vector2(0.0, -1.0)})
		x += PORT_SEG
	var lots := bldg_lots.duplicate()
	lots.append_array(_boat_keepouts())
	return KDocks.plan(stretches, lots, h_fn, LAKE_LVL, [])


func build_port(parent: Node3D, h_fn: Callable, bldg_lots: Array, skip_audit: bool = false) -> Dictionary:
	var recs := port_plan(h_fn, bldg_lots)
	if recs.is_empty():
		return {"pieces": 0}
	var root := Node3D.new()
	root.name = "Port"
	parent.add_child(root)
	var n := KDocks.build(root, recs)
	if skip_audit:
		return {"drawn": n, "pieces": recs.size()}
	var lots := bldg_lots.duplicate()
	lots.append_array(_boat_keepouts())
	var A := KDocks.audit(recs, h_fn, LAKE_LVL, [], lots)
	A["drawn"] = n
	return A


func _build_garden_tiles(parent: Node3D, garden_lots: Array, city: KratorMultikitCity, h_fn: Callable) -> Dictionary:
	if garden_lots.is_empty():
		return {"standing_lots": 0, "massing_lots": 0}
	# Snap each 8m garden tile cleanly to live terrain so water rills & walks sit flush on the ground
	for L_v: Variant in garden_lots:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var g_hi := float(h_fn.call(lx, lz))
		var g_lo := g_hi
		for ox: float in [-3.6, 3.6]:
			for oz: float in [-3.6, 3.6]:
				var gh := float(h_fn.call(lx + ox, lz + oz))
				g_hi = maxf(g_hi, gh)
				g_lo = minf(g_lo, gh)
		L["y"] = lerpf(g_lo, g_hi, 0.65) + 0.08
		L["_g_lo"] = g_lo

	var groot := city.build_plan({"lots": garden_lots}, {})
	groot.name = "GardenTiles"
	parent.add_child(groot)

	# Dressed-stone vertical skirts under garden tiles on sloping edges + walkable paving/gate colliders
	var pal := XaPbrMaterials.get_palette()
	var mat_stone: Material = pal.get("terrace_stone") as Material
	var st_tool := SurfaceTool.new()
	st_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var skirt_n := 0
	var body := StaticBody3D.new()
	body.name = "GardenColliders"
	parent.add_child(body)

	for L_v: Variant in garden_lots:
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := float(L["y"])
		var ry := float(L.get("ry", 0.0))
		var w := float(L.get("w", 8.0))
		var d := float(L.get("d", 8.0))
		var g_lo := float(L.get("_g_lo", ly))
		var basis := Basis(Vector3.UP, ry)
		var gkey := str(L.get("key", ""))

		if ly - g_lo > 0.16 and gkey != "xa_screen_wall":
			_append_box_tris(st_tool, Vector3(lx, 0.0, lz), basis, w, d, g_lo - 0.45, ly - 0.04)
			skirt_n += 1

		if gkey == "xa_screen_wall":
			var sw_cs := CollisionShape3D.new()
			var sw_bs := BoxShape3D.new()
			sw_bs.size = Vector3(w, 2.4, 0.55)
			sw_cs.shape = sw_bs
			sw_cs.transform = Transform3D(basis, Vector3(lx, ly + 1.2, lz))
			body.add_child(sw_cs)
		elif gkey == "xa_garden_gate":
			for s_jg: float in [-1.0, 1.0]:
				var jg_cs := CollisionShape3D.new()
				var jg_bs := BoxShape3D.new()
				jg_bs.size = Vector3(2.1, 5.4, 2.8)
				jg_cs.shape = jg_bs
				jg_cs.transform = Transform3D(basis, Vector3(lx, 0.0, lz) + basis * Vector3(s_jg * 2.95, ly + 2.7, 0.0))
				body.add_child(jg_cs)
		else:
			var gd_cs := CollisionShape3D.new()
			var gd_bs := BoxShape3D.new()
			gd_bs.size = Vector3(w, 0.30, d)
			gd_cs.shape = gd_bs
			gd_cs.transform = Transform3D(basis, Vector3(lx, ly - 0.14, lz))
			body.add_child(gd_cs)

	if skirt_n > 0:
		st_tool.generate_normals()
		var smi := MeshInstance3D.new()
		smi.name = "GardenSkirts"
		smi.mesh = st_tool.commit()
		smi.material_override = mat_stone
		parent.add_child(smi)

	return groot.get_meta("report", {}) as Dictionary


static func _append_box_tris(st: SurfaceTool, center_xz: Vector3, basis: Basis, w: float, d: float, y0: float, y1: float) -> void:
	var hw := w * 0.5
	var hd := d * 0.5
	var c := [
		center_xz + basis * Vector3(-hw, y0, -hd),
		center_xz + basis * Vector3(hw, y0, -hd),
		center_xz + basis * Vector3(hw, y0, hd),
		center_xz + basis * Vector3(-hw, y0, hd),
		center_xz + basis * Vector3(-hw, y1, -hd),
		center_xz + basis * Vector3(hw, y1, -hd),
		center_xz + basis * Vector3(hw, y1, hd),
		center_xz + basis * Vector3(-hw, y1, hd),
	]
	for q: Array in [[0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]:
		var p0: Vector3 = c[q[0]]
		var p1: Vector3 = c[q[1]]
		var p2: Vector3 = c[q[2]]
		var p3: Vector3 = c[q[3]]
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 0.0)); st.add_vertex(p1)
		st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 0.0)); st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 1.0)); st.add_vertex(p2)
		st.set_uv(Vector2(0.0, 1.0)); st.add_vertex(p3)


## the Alph's stream: one flowing ribbon down the laid line into the lake (krator/water_bake.gd stream_mesh: its current down
## its heights, white water where it steps, narrows or runs over stones), 5.2 m of water 0.14 m over its bed, never under the
## lake's level. Returns its rows (the box segments it was drawn as before had no current; --no-water-bake keeps an even one)
func _build_alph_stream(parent: Node3D, h_fn: Callable) -> int:
	var pts: Array = laid.get("alph_stream", [])
	if pts.size() < 2:
		return 0
	var root := Node3D.new()
	root.name = "AlphStream"
	parent.add_child(root)
	var surf := func(x: float, z: float) -> float:
		return maxf(LAKE_LVL + 0.05, float(h_fn.call(x, z)) + 0.14)
	var m := KWaterBake.stream_mesh(pts, 5.2, surf, h_fn, 3.0, 5, 0.10)
	if m == null:
		return 0
	var mat := ShaderMaterial.new()
	mat.shader = FLOW_SHADER
	mat.set_shader_parameter("shallow", Vector3(0.08, 0.36, 0.46))
	mat.set_shader_parameter("deep", Vector3(0.015, 0.08, 0.11))
	mat.set_shader_parameter("roughness", 0.06)
	mat.set_shader_parameter("margin", 0.3)
	mat.set_shader_parameter("use_bake", KWaterBake.on())
	if m.has_meta("flow_tex"):
		KWaterBake.flow_tex_material(mat, m.get_meta("flow_tex"))
	var mi := MeshInstance3D.new()
	mi.name = "StreamWater"
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return m.surface_get_array_len(0) / 5


func _build_stations(parent: Node3D, h_fn: Callable) -> int:
	var root := Node3D.new()
	root.name = "HeroStations"
	parent.add_child(root)
	var cnt := 0
	for s_v: Variant in (laid.get("stations", []) as Array):
		var s: Dictionary = s_v
		var sx := float(s["x"])
		var sz := float(s["z"])
		var e := float(s.get("half", 1.3))
		var y := float(h_fn.call(sx, sz))
		for o: Vector2 in [Vector2(-e, -e), Vector2(e, -e), Vector2(e, e), Vector2(-e, e)]:
			y = minf(y, float(h_fn.call(sx + o.x, sz + o.y)))
		if sz < -20.0 and y < LAKE_LVL + 1.8:
			y = LAKE_LVL + 2.4
		var rig: Node3D = KratorHeroStationRig.make(str(s["id"]), Transform3D(Basis(Vector3.UP, float(s.get("ry", 0.0))), Vector3(sx, y - 0.02, sz)))
		if rig != null:
			rig.name = str(s.get("name", s["id"]))
			root.add_child(rig)
			cnt += 1
	return cnt


func _build_setpieces(parent: Node3D, h_fn: Callable) -> int:
	var root := Node3D.new()
	root.name = "Setpieces"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "SetpieceColliders"
	root.add_child(body)
	var cache := {}
	var cnt := 0
	for sp_v: Variant in (laid.get("setpieces", []) as Array):
		var sp: Dictionary = sp_v
		var glb := str(sp["glb"])
		var rname := str(sp.get("root", ""))
		var ckey := glb + "::" + rname
		var proto: Node3D = null
		if cache.has(ckey):
			proto = cache[ckey]
		else:
			proto = XaCavesOfIceTown.extract_glb_node(glb, rname)
			cache[ckey] = proto
		if proto == null:
			continue
		var n3 := proto.duplicate() as Node3D
		var sx := float(sp["x"])
		var sz := float(sp["z"])
		var ry := float(sp.get("ry", 0.0))
		var sy := float(h_fn.call(sx, sz)) + float(sp.get("y_off", 0.0))
		n3.name = str(sp.get("name", "Setpiece_%d" % cnt))
		n3.position = Vector3(sx, sy, sz)
		n3.rotation = Vector3(0.0, ry, 0.0)
		root.add_child(n3)
		var bx: Array = sp.get("box", [2.0, 2.2, 2.0])
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(float(bx[0]), float(bx[1]), float(bx[2]))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(sx, sy + bs.size.y * 0.5, sz))
		body.add_child(cs)
		cnt += 1
	for p_v: Variant in cache.values():
		if p_v != null:
			(p_v as Node).free()
	return cnt


func _build_lamp_posts(parent: Node3D, h_fn: Callable) -> int:
	var lamps: Array = laid.get("lamps", [])
	if lamps.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var mat_bronze: Material = pal.get("bronze_trim") as Material
	var hlp := XaPbrMaterials.get_helper()
	var mat_glass: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material if hlp != null else mat_bronze

	var root := Node3D.new()
	root.name = "StreetLamps"
	parent.add_child(root)

	var post_mm := MultiMesh.new()
	post_mm.transform_format = MultiMesh.TRANSFORM_3D
	var pm := CylinderMesh.new()
	pm.top_radius = 0.055; pm.bottom_radius = 0.085; pm.height = 3.4
	# a 9 cm post needs 10 sides, not Godot's 64 (the city block's 178 lamps drew 4 M primitives a frame across the
	# shadow cascades, 2026-12-14)
	pm.radial_segments = 10; pm.rings = 0
	post_mm.mesh = pm
	post_mm.instance_count = lamps.size()

	var globe_mm := MultiMesh.new()
	globe_mm.transform_format = MultiMesh.TRANSFORM_3D
	var gm := SphereMesh.new()
	gm.radius = 0.19; gm.height = 0.38
	gm.radial_segments = 16; gm.rings = 8
	globe_mm.mesh = gm
	globe_mm.instance_count = lamps.size()

	for i in range(lamps.size()):
		var lp: Array = lamps[i]
		var lx := float(lp[0])
		var lz := float(lp[1])
		var ly := float(h_fn.call(lx, lz))
		post_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 1.7, lz)))
		globe_mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 3.52, lz)))

	var p_mi := MultiMeshInstance3D.new()
	p_mi.name = "LampPosts"; p_mi.multimesh = post_mm; p_mi.material_override = mat_bronze
	root.add_child(p_mi)

	var g_mi := MultiMeshInstance3D.new()
	g_mi.name = "LampGlobes"; g_mi.multimesh = globe_mm; g_mi.material_override = mat_glass
	g_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # a lit glass globe casts no shadow
	root.add_child(g_mi)
	return lamps.size()


static func add_lamp_lights(parent: Node3D, p_laid: Dictionary, h_fn: Callable, max_lights: int = 28) -> void:
	var lamps: Array = p_laid.get("lamps", [])
	if lamps.is_empty():
		return
	# every lamp lights the ground, walls and trees round it at night through the town's lamp map (krator/lamp_glow.gd,
	# asset-pack study M3); the OmniLights below are the few real lights
	var heads: Array = []
	for lp_v: Variant in lamps:
		var lq: Array = lp_v
		heads.append(Vector3(float(lq[0]), float(h_fn.call(float(lq[0]), float(lq[1]))) + 3.55, float(lq[1])))
	KLampGlow.attach(parent, heads)
	var step := maxi(1, lamps.size() / maxi(1, max_lights))
	var cnt := 0
	for i in range(0, lamps.size(), step):
		if cnt >= max_lights:
			break
		var lp: Array = lamps[i]
		var lx := float(lp[0])
		var lz := float(lp[1])
		var om := OmniLight3D.new()
		om.name = "AvenueLamp_%d" % cnt
		om.light_color = Color(1.0, 0.80, 0.48)
		om.light_energy = 0.9
		om.omni_range = 18.0
		om.position = Vector3(lx, float(h_fn.call(lx, lz)) + 3.55, lz)
		parent.add_child(om)
		cnt += 1
