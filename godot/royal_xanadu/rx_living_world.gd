extends Node3D
## ROYAL XANADU LIVING WORLD INTERACTIONS (`godot/royal_xanadu/rx_living_world.gd`)
## Connects Royal Xanadu's procedural furnishing & ward wells directly to the live `PlacedErehwonSim` economy,
## the canonical `KInventory` / `InventoryWindow` (`PartyHud` & `KBag`), `KLock` lockpicking, `KPartyLaw` crime,
## `KSeats` / `KPartySeats` height-calibrated sitting, hearth cooking, well water-filling, and bed sleep recovery:
##   1. Household, Shop & Workshop Containers (`"container"`):
##      - Household larders, barrels & store jars expose the household's live `hh["pantry"]` (`er_grain`, `er_fish`, etc.);
##      - Household chests & cabinets expose personal possessions currently stored at home by the household's simulated
##        `citizens` (off-duty tools, spare garments, provisions — while away workers carry their active kit with them);
##      - Shop, workshop & tavern bins, barrels, bale racks & chests expose live `places[lot_id]["stock"]` (`KTownStore`);
##      - Every take/put syncs bi-directionally with `PlacedErehwonSim` and books `sim._book(...)` for 0.000 ledger residual!
##   2. Locked Safes & Strongboxes (`"safe"`):
##      - Protects shop/workshop till cash (`places[lot_id]["cash"]`), household coin reserves (`hh["purse"]`), gold bullion,
##        red saffron, court brocade & guild seals from pesky thieves via `KLock` (`KLock.try_key` + interactive `KLock.Pick`
##        sweet-spot cylinder lockpicking UI + `KPartyLaw` witness/theft detection & double-entry `sim._pay` sync)!
##   3. Interactive Stoves, Hearths & Ovens (`"hearth"`):
##      - Cook 5 authentic Xanadu meals & hot brick-tea directly from carried `KInventory` ingredients & water draughts!
##   4. Interactive Stone Ward Draw-Wells & Courtyard Water Basins (`"well"`):
##      - Sculpted procedural stone draw-wells across Erehwon wards & pocket gardens; fills `waterskin`, `empty_waterskin`,
##        and `empty_water_jug` items in `KInventory` and quenches immediate thirst!
##   5. Interactive Chairs, Stools, Benches, Divans & Floor Cushions (`"seat"`):
##      - Powered by `KSeats` (`KPartySeats` in Party Mode + smooth seated camera posture in Walk Mode)!
##   6. Interactive Beds & Caravanserai Bunks (`"bed"`):
##      - Timed sleep & rest (`1h`, `4h`, `8h`, `Until Dawn`) advancing world time, healing wounds/limb HP/blood/stamina
##        and clearing weariness (`KPartyCombat.pass_hours` + bed-comfort multiplier)!

const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KBag := preload("res://krator/items/kbag.gd")
const KLock := preload("res://krator/interact/klock.gd")
const KSeats := preload("res://krator/kseats.gd")
const KPartySeats := preload("res://krator/party/kparty_seats.gd")
const KCombatUses := preload("res://krator/combat/kcombat_uses.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const ErGoods := preload("res://erewhon/er_goods.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const RxCustomFixtures := preload("res://royal_xanadu/rx_custom_fixtures.gd")

const CELL_M := 16.0
const REACH_M := 3.1
const PARTY_STREAM_R := 36.0

const SAFE_KEYS := [
	"xanadu_court_strongbox",
	"xanadu_expat_treaty_strongbox_plinth",
	"xanadu_court_ledger_chest",
	"rx_ironbound_strongbox",
]
const CONTAINER_KEYS := [
	"xanadu_common_chest",
	"xanadu_court_dowry_chest",
	"xanadu_court_cabinet",
	"xanadu_caravan_brazier_chuba_chest",
	"xanadu_trade_larder",
	"xanadu_common_store",
	"xanadu_trade_barrel",
	"xanadu_trade_bin",
	"xanadu_common_relic_crate",
	"xanadu_caravan_silk_bale_rack",
	"xanadu_common_apothecary_chest",
	"xanadu_expat_sample_vitrine_cabinet",
	"xanadu_common_creel",
	"rx_silk_rack_multi",
	"rx_rolled_carpets_cradle",
	"rx_goldsmith_jewel_vitrine",
	"rx_spice_sacks_island",
	"rx_flatbread_display_rack",
	"rx_flour_sacks_trough",
	"rx_fruit_press_baskets",
	"rx_tavern_backbar_rack",
	"rx_oak_cask_rack",
	"rx_porter_bales_yoke",
	"rx_porter_rope_coil_boots",
	"rx_fisher_creel_trap",
	"rx_caravan_baggage_pile",
	"rx_sailor_sea_chest",
	"rx_walnut_treasure_chest",
	"rx_walnut_inlaid_commode",
	"rx_grand_bookseller_wall_case",
	"rx_coopered_mash_tun",
]
const PANTRY_KEYS := [
	"xanadu_trade_larder",
	"xanadu_common_store",
	"xanadu_trade_barrel",
	"xanadu_trade_bin",
	"xanadu_common_creel",
	"rx_fisher_creel_trap",
	"rx_spice_sacks_island",
	"rx_flatbread_display_rack",
	"rx_flour_sacks_trough",
	"rx_fruit_press_baskets",
	"rx_tavern_backbar_rack",
	"rx_oak_cask_rack",
	"rx_coopered_mash_tun",
]
const HEARTH_KEYS := [
	"xanadu_common_hearth",
	"xanadu_court_hearth",
	"xanadu_works_bread_oven",
	"xanadu_common_fire",
	"xanadu_common_tea_copper",
	"rx_hearth_clay_poor",
	"rx_hearth_brick_mid",
	"rx_hearth_tavern_stone",
	"rx_stove_kashi_rich",
	"rx_tannur_bakery_oven",
	"rx_smithy_stone_forge",
	"rx_hero_grand_samovar",
]
const BED_KEYS := [
	"xanadu_common_bed",
	"xanadu_court_bed",
	"xanadu_court_pallet",
	"xanadu_trade_bunk",
	"xanadu_common_dream_cot",
	"xanadu_caravan_bunk",
	"xanadu_common_bedroll",
	"rx_humble_bed_pallet",
	"rx_patrician_canopy_bed",
]
const VALUABLE_GOODS := ["gold", "saffron", "brocade", "silk"]

## Authentic Xanadu Hearth & Tannur Cooking Recipes
const RECIPES := [
	{
		"id": "flatbread",
		"title": "Hot Sesame Tannur Flatbread (×2)",
		"out_id": "cooked_flatbread",
		"out_n": 2,
		"inputs": [["er_grain", 1]],
		"water_draughts": 0,
		"desc": "Blistered golden flatbread baked over hearth coals (1 kg Grain).",
	},
	{
		"id": "roast_trout",
		"title": "Herb-Roasted Lake Erehwon Trout (×2)",
		"out_id": "cooked_lake_fish",
		"out_n": 2,
		"inputs_any": [["er_fish", "er_salted-fish"]],
		"inputs": [],
		"water_draughts": 0,
		"desc": "Crisp-skinned silver lake trout roasted over embers (1 kg Fish or Salted Fish).",
	},
	{
		"id": "orchard_pottage",
		"title": "Spiced Barley & Apricot Pottage (×2)",
		"out_id": "cooked_pottage",
		"out_n": 2,
		"inputs": [["er_grain", 1], ["er_fruit", 1]],
		"water_draughts": 1,
		"desc": "Hearty stew simmered in well-water; warms the bones (1 kg Grain + 1 kg Fruit + 1 Water draught).",
	},
	{
		"id": "saffron_pilaf",
		"title": "Royal Saffron, Honey & Fish Pilaf (×3)",
		"out_id": "cooked_saffron_pilaf",
		"out_n": 3,
		"inputs": [["er_grain", 1]],
		"inputs_any": [["er_fish", "er_salted-fish", "er_fruit"], ["er_honey", "er_saffron"]],
		"water_draughts": 1,
		"desc": "Fragrant feast dish of golden grain, fish/fruit & honey or saffron (+ 1 Water draught).",
	},
	{
		"id": "brick_tea",
		"title": "Kettle of Steaming Saffron Brick-Tea (×2)",
		"out_id": "brewed_saffron_tea",
		"out_n": 2,
		"inputs_any": [["er_tea", "er_tea-leaf", "er_cacao"]],
		"inputs": [],
		"water_draughts": 1,
		"desc": "Steaming Oidong brick-tea or spiced cacao brewed over the coals (Tea/Cacao + 1 Water draught).",
	},
]

static var _items_ready := false
static var _seat_heights := {}
static var _well_stone_mesh: ArrayMesh = null
static var _well_wood_mesh: ArrayMesh = null
static var _well_water_mesh: ArrayMesh = null
static var _well_mutex := Mutex.new()

var entries: Array = []                   # Array[Dictionary] of all interactive furniture & wells
var _grid := {}                           # Vector2i -> Array[int] (local ErehwonCity XZ / 16 m)
var _lots_by_id := {}                     # lot_id -> P (rx_plan)
var _containers_by_lot := {}              # lot_id -> {"safe": [idx...], "pantry": [idx...], "wardrobe": [idx...], "stock": [idx...]}
var city_seats: RefCounted = null         # KSeats in ErehwonCity local frame (also shared with PlacedErehwonSim!)
var _entry_by_seat_id := {}               # seat_id -> entry_idx

# Live Inventory / Sync state
var _syncing_inv := false
var _walk_inv: RefCounted = null
var _walk_bag: CanvasLayer = null
var _walk_dummy_member: Node3D = null
var _walk_seated: Dictionary = {}         # {entry_idx, seat_id, prev_local_pos, seat_local_pos, yaw}

# Party Mode Streaming Cache
var _party_ref: Node3D = null
var _party_seats_node: Node = null
var _party_seats_data: RefCounted = null
var _party_streamed := {}                 # entry_idx -> thing_id
var _party_last_sync_pos := Vector3(INF, INF, INF)

# Modal UI Panels (Prompt, Cooking, Lockpicking, Sleeping)
var _hud: CanvasLayer = null
var _prompt_panel: PanelContainer = null
var _prompt_lbl: Label = null
var _modal_panel: PanelContainer = null
var _modal_title: Label = null
var _modal_sub: Label = null
var _modal_body: VBoxContainer = null
var _prompt_tick := 0.0

# Active Lockpick State
var _pick_state: Dictionary = {}          # {pick: KLock.Pick, entry_idx, inv, member, angle, turning, status_lbl, bar_prog, bar_stress, angle_slider}
# Active Timed Sleep State
var _sleep_state: Dictionary = {}         # {active, entry_idx, hours_total, hours_done, rate, start_hp, bar, lbl, bed_mult}


static func ensure_items() -> void:
	if _items_ready:
		return
	_items_ready = true
	KCombatUses.ensure_items()
	KLock.register_items()

	# Ensure all Erehwon simulation goods exist in KItems even before sim finishes warming
	var food_set := {"grain": true, "fish": true, "salted-fish": true, "fruit": true, "honey": true}
	for g: String in ErGoods.KG_M3.keys():
		var eid := "er_" + g
		if not KItems.has_item(eid):
			var is_f := food_set.has(g)
			KItems.register(eid, {
				"n": g.replace("-", " ").replace("_", " ").capitalize(),
				"kg": 1.0,
				"cat": "food" if is_f else "goods",
				"kind": "food" if is_f else "",
				"food": is_f,
				"mat": "food" if is_f else "wood",
				"stack": 50,
				"goods": true,
			})

	var extra := {
		"qud_coin": {"n": "Izani Qud Talent (Silver & Gold)", "kg": 0.02, "cat": "goods", "mat": "silver", "stack": 500, "goods": true, "say": "Stamped silver & gold coin of the Sultanate of Xanadu."},
		"saffron_casket": {"n": "Sealed Casket of Red Saffron", "kg": 0.35, "cat": "goods", "mat": "wood", "stack": 10, "goods": true, "say": "High-value red saffron threads kept under lock and seal."},
		"jade_seal": {"n": "Carved Celadon & Gold Tally-Seal", "kg": 0.18, "cat": "goods", "mat": "stone", "stack": 5, "goods": true, "say": "A guild or household seal kept in the strongbox."},
		"empty_waterskin": {"n": "Empty Waterskin", "kg": 0.25, "cat": "gear", "mat": "hide", "stack": 4, "say": "Fill with clean water at any ward draw-well or courtyard basin."},
		"water_jug": {"n": "Full Glazed Clay Water Jug (4 L)", "kg": 4.5, "cat": "food", "kind": "drink", "mat": "ceramic", "stack": 2, "goods": true, "drink": true, "say": "Cold well-water for drinking or hearth cooking."},
		"empty_water_jug": {"n": "Empty Clay Water Jug", "kg": 0.65, "cat": "gear", "mat": "ceramic", "stack": 4, "say": "Fill at any ward stone well."},
		"cooked_flatbread": {"n": "Hot Sesame Tannur Flatbread", "kg": 0.30, "cat": "food", "kind": "food", "mat": "food", "food": true, "stack": 12, "goods": true, "quality": 1.25, "say": "Blistered golden flatbread baked over hearth coals."},
		"cooked_lake_fish": {"n": "Herb-Roasted Lake Erehwon Trout", "kg": 0.45, "cat": "food", "kind": "food", "mat": "food", "food": true, "stack": 8, "goods": true, "quality": 1.45, "say": "Crisp-skinned silver trout roasted with salt and mountain herbs."},
		"cooked_pottage": {"n": "Spiced Barley & Apricot Pottage", "kg": 0.55, "cat": "food", "kind": "food", "mat": "food", "food": true, "stack": 8, "goods": true, "quality": 1.65, "say": "Hearty grain and orchard fruit stewed in well-water."},
		"cooked_saffron_pilaf": {"n": "Royal Saffron, Honey & Fish Pilaf", "kg": 0.50, "cat": "food", "kind": "food", "mat": "food", "food": true, "stack": 8, "goods": true, "quality": 2.0, "say": "Fragrant feast dish of golden grain, fish and comb-honey."},
		"brewed_saffron_tea": {"n": "Kettle of Steaming Brick-Tea", "kg": 0.40, "cat": "food", "kind": "drink", "mat": "food", "food": true, "drink": true, "stack": 8, "goods": true, "quality": 1.5, "say": "Steaming Oidong brick-tea brewed over the stove."},
	}
	for id_k: String in extra.keys():
		if not KItems.has_item(id_k):
			KItems.register(id_k, extra[id_k])


func _ready() -> void:
	ensure_items()
	add_to_group("krator_living_world")
	set_process(DisplayServer.get_name() != "headless")


static func _hash_u32(s: String) -> int:
	var h := 2166136261
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	h = (h * 0xC2B2AE35) & 0xFFFFFFFF
	h ^= h >> 16
	return h & 0x7FFFFFFF


## Builds ward stone draw-wells, indexes all Royal Xanadu containers, safes, stoves/hearths, wells, chairs/seats & beds,
## and attaches `RxLivingWorld` under `parent` (`ErehwonCity`).
static func build(parent: Node3D, plans: Array, furn_records: Array, garden_lots: Array, h_fn: Callable) -> Dictionary:
	ensure_items()
	var lw: Node3D = (load("res://royal_xanadu/rx_living_world.gd") as Script).new()
	lw.name = "RxLivingWorld"
	parent.add_child(lw)
	var well_pts: Array = lw.call("_build_ward_wells", plans, garden_lots, h_fn)
	var rep: Dictionary = lw.call("_index_all", plans, furn_records, well_pts)
	return rep


# ------------------------------------------------------------------------------------------------- 1. Procedural Ward Stone Draw-Wells
func _build_ward_wells(plans: Array, garden_lots: Array, h_fn: Callable) -> Array:
	_ensure_well_meshes()
	var cand_pts: Array = []
	var min_sep_sq := 68.0 * 68.0

	# Place stone draw-wells at accessible pocket garden courts & caravanserai/bazaar corners across all wards
	for idx in range(garden_lots.size()):
		if idx % 7 != 2:
			continue
		var L: Dictionary = garden_lots[idx]
		var gx := float(L.get("x", 0.0))
		var gz := float(L.get("z", 0.0))
		if absf(gx) > 880.0 or gz < -60.0 or gz > 860.0:
			continue
		var gy := float(h_fn.call(gx, gz))
		if gy < -518.5:
			continue
		var too_near := false
		for prev_v: Variant in cand_pts:
			var pv: Vector3 = prev_v
			if Vector2(pv.x - gx, pv.z - gz).length_squared() < min_sep_sq:
				too_near = true
				break
		if too_near:
			continue
		cand_pts.append(Vector3(gx, gy + 0.14, gz))

	# Also ensure wells near caravanserais / harbour bazaar squares!
	for p_v: Variant in plans:
		var P: Dictionary = p_v
		var bkey := str((P.get("lot", {}) as Dictionary).get("key", "")).get_slice("~", 0)
		var role := str(P.get("role", ""))
		if bkey == "ds_vil_saqiya_well" or (role == "tavern" and str((P.get("cls", {}) as Dictionary).get("archetype", "")) == "caravanserai_inn"):
			var doors: Array = P.get("doors_world", [])
			var wx := float(P["x"]) + 4.5
			var wz := float(P["z"]) + 4.5
			if not doors.is_empty():
				var dp: Vector3 = doors[0]["pos"]
				var dd: Vector3 = doors[0]["dir"]
				wx = dp.x + dd.x * 3.2 + dd.z * 2.4
				wz = dp.z + dd.z * 3.2 - dd.x * 2.4
			var wy := float(h_fn.call(wx, wz))
			if wy >= -518.8:
				cand_pts.append(Vector3(wx, wy + 0.02, wz))

	if cand_pts.is_empty():
		return []

	var pal := XaPbrMaterials.get_palette()
	var mat_stone: Material = pal.get("sandstone_ashlar") as Material
	var mat_wood: Material = pal.get("timber_beam") as Material
	var mat_water := StandardMaterial3D.new()
	mat_water.albedo_color = Color(0.08, 0.34, 0.42, 0.94)
	mat_water.roughness = 0.06
	mat_water.metallic = 0.18

	var xfs: Array = []
	var col_body: StaticBody3D = XaShapeBody.new()
	col_body.name = "RxWellColliders"
	var well_shape := CylinderShape3D.new()
	well_shape.radius = 0.86
	well_shape.height = 1.05

	for i in range(cand_pts.size()):
		var wp: Vector3 = cand_pts[i]
		var wyaw := float(_hash_u32("well_%d" % i) % 628) * 0.01
		var xf := Transform3D(Basis(Vector3.UP, wyaw), wp)
		xfs.append(xf)
		col_body.call("queue_shape", well_shape, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.52, 0.0)))

	col_body.set_meta("inspect_title", "Ward Stone Draw-Well")
	col_body.set_meta("inspect_material", "Dressed Sandstone Curb, Cedar Windlass & Cold Spring Water")
	add_child(_make_mm("WardWellsStone", _well_stone_mesh, mat_stone, xfs, 140.0))
	add_child(_make_mm("WardWellsWood", _well_wood_mesh, mat_wood, xfs, 140.0))
	add_child(_make_mm("WardWellsWater", _well_water_mesh, mat_water, xfs, 95.0))
	add_child(col_body)
	return cand_pts


static func _make_mm(nm: String, mesh: Mesh, mat: Material, xfs: Array, vis_end: float) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i] as Transform3D)
	var mi := MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	mi.material_override = mat
	mi.visibility_range_end = vis_end
	mi.visibility_range_end_margin = 10.0
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return mi


static func _ensure_well_meshes() -> void:
	_well_mutex.lock()
	if _well_stone_mesh != null:
		_well_mutex.unlock()
		return
	# 1. Octagonal stone well curb + stepped base plinth
	var st_s := SurfaceTool.new()
	st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl_ring(st_s, 0.96, 1.06, -0.35, 0.14, 12)
	_cyl_ring(st_s, 0.62, 0.84, 0.14, 0.86, 12)
	_cyl_ring(st_s, 0.60, 0.88, 0.86, 0.96, 12)
	st_s.generate_normals()
	_well_stone_mesh = st_s.commit()

	# 2. Twin cedar posts + pitched shingle cap + windlass axle + crank + hanging bucket
	var st_w := SurfaceTool.new()
	st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sx: float in [-0.72, 0.72]:
		_box(st_w, sx - 0.06, 0.86, -0.06, sx + 0.06, 2.24, 0.06)
	_box(st_w, -0.88, 2.20, -0.14, 0.88, 2.32, 0.14)
	_box(st_w, -0.94, 2.32, -0.44, 0.94, 2.44, 0.44)
	_box(st_w, -0.70, 1.66, -0.07, 0.70, 1.80, 0.07)          # windlass drum
	_box(st_w, 0.74, 1.46, -0.025, 0.80, 1.76, 0.025)         # iron crank arm
	_box(st_w, 0.78, 1.44, -0.025, 0.94, 1.50, 0.025)         # crank handle
	_box(st_w, -0.018, 0.68, -0.018, 0.018, 1.70, 0.018)      # draw rope
	_cyl_ring(st_w, 0.01, 0.15, 0.72, 0.96, 8)                # wooden draw-bucket
	st_w.generate_normals()
	_well_wood_mesh = st_w.commit()

	# 3. Inner well water disc
	var st_wa := SurfaceTool.new()
	st_wa.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 12
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		st_wa.set_uv(Vector2(0.5, 0.5))
		st_wa.add_vertex(Vector3(0.0, 0.64, 0.0))
		st_wa.set_uv(Vector2(0.5 + 0.5 * cos(a1), 0.5 + 0.5 * sin(a1)))
		st_wa.add_vertex(Vector3(cos(a1) * 0.61, 0.64, sin(a1) * 0.61))
		st_wa.set_uv(Vector2(0.5 + 0.5 * cos(a0), 0.5 + 0.5 * sin(a0)))
		st_wa.add_vertex(Vector3(cos(a0) * 0.61, 0.64, sin(a0) * 0.61))
	st_wa.generate_normals()
	_well_water_mesh = st_wa.commit()
	_well_mutex.unlock()


static func _uv_q(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	var pts := [a, b, c, d]
	for k: int in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uvs[k])
		st.add_vertex(pts[k])


static func _box(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void:
	for q: Array in [
		[Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)],
		[Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0)],
		[Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0)],
		[Vector3(x0, y0, z1), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1)],
		[Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0)],
		[Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x1, y1, z1)],
	]:
		_uv_q(st, q[0], q[1], q[2], q[3])


static func _cyl_ring(st: SurfaceTool, r_in: float, r_out: float, y0: float, y1: float, segs: int) -> void:
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)
		_uv_q(st, Vector3(c0 * r_out, y0, s0 * r_out), Vector3(c1 * r_out, y0, s1 * r_out), Vector3(c1 * r_out, y1, s1 * r_out), Vector3(c0 * r_out, y1, s0 * r_out))
		_uv_q(st, Vector3(c1 * r_in, y0, s1 * r_in), Vector3(c0 * r_in, y0, s0 * r_in), Vector3(c0 * r_in, y1, s0 * r_in), Vector3(c1 * r_in, y1, s1 * r_in))
		_uv_q(st, Vector3(c0 * r_in, y1, s0 * r_in), Vector3(c0 * r_out, y1, s0 * r_out), Vector3(c1 * r_out, y1, s1 * r_out), Vector3(c1 * r_in, y1, s1 * r_in))


# ------------------------------------------------------------------------------------------------- 2. Spatial Indexing of All Interactive Props
func _index_all(plans: Array, furn_records: Array, well_pts: Array) -> Dictionary:
	_lots_by_id.clear()
	_containers_by_lot.clear()
	entries.clear()
	_grid.clear()
	_entry_by_seat_id.clear()

	for p_v: Variant in plans:
		var P: Dictionary = p_v
		_lots_by_id[str(P.get("id", ""))] = P

	city_seats = KSeats.new()
	var dims_2d: Dictionary = RxCustomFixtures.merge_dims_into(XaFurnish.dims())
	var ld: KratorVehiclesLoader = XaFurnish._shared_loader

	var n_containers := 0
	var n_safes := 0
	var n_hearths := 0
	var n_seats := 0
	var n_beds := 0
	var n_wells := 0

	for rec_v: Variant in furn_records:
		var r: Dictionary = rec_v
		var key := str(r.get("key", ""))
		var lyr := str(r.get("layer", "floor"))
		if lyr in ["rug", "surface", "wall", "ceiling"]:
			continue
		var pos := Vector3(float(r["x"]), float(r["y"]), float(r["z"]))
		var ry := float(r.get("ry", 0.0))
		var lot_id := str(r.get("lot_id", ""))
		var room_id := str(r.get("room", "room"))
		var P_lot: Dictionary = _lots_by_id.get(lot_id, {})
		var role := str(P_lot.get("role", "residential"))
		var wealth := str(P_lot.get("wealth", "mid"))
		var cls: Dictionary = P_lot.get("cls", {})
		var d2: Vector2 = dims_2d.get(key, Vector2(0.9, 0.9))
		var h_p := maxf(0.45, RxCustomFixtures.height_of(key) if RxCustomFixtures.has_key(key) else XaFurnish.height_of(key))

		# Feed KSeats for all seats, tables & hearths (so table-linking & hearth-linking work!)
		var skind := KSeats.kind_of(key)
		var is_cushion := key in ["xanadu_court_floor_cushions", "rx_silk_floor_cushions", "rx_court_velvet_divan", "xanadu_common_meditation_cushion", "xanadu_court_masnad", "xanadu_court_dining_couch"]
		if skind != "" or is_cushion:
			var use_key := (key + "_seat") if (is_cushion and skind == "") else key
			var sh := _measured_seat_height(ld, key, h_p, is_cushion)
			var before_n := (city_seats.get("seats") as Array).size()
			var added := int(city_seats.call("add_piece", use_key, pos, ry, Vector3(d2.x, h_p, d2.y), lot_id if lot_id != "" else room_id, sh))
			if added > 0:
				var s_arr: Array = city_seats.get("seats")
				for si in range(before_n, s_arr.size()):
					var s_rec: Dictionary = s_arr[si]
					var e_idx := _push_entry({
						"kind": "seat",
						"key": key,
						"lot_id": lot_id,
						"room": room_id,
						"pos": s_rec["at"] as Vector3,
						"floor_pos": pos,
						"yaw": float(s_rec["yaw"]),
						"seat_id": str(s_rec["id"]),
						"label": _friendly_seat_name(key),
					})
					_entry_by_seat_id[str(s_rec["id"])] = e_idx
					n_seats += 1

		if SAFE_KEYS.has(key) or str(r.get("use", "")) == "safe":
			var spec_s := str(cls.get("specialty", ""))
			var diff := 85.0 if spec_s == "goldsmith_changer" else (72.0 if wealth == "rich" else (55.0 if role in ["shop", "workshop", "tavern"] else 38.0))
			var lock_id := "%s_safe_%d" % [lot_id if lot_id != "" else "rx", entries.size()]
			var safe_idx := _push_entry({
				"kind": "safe",
				"sub_role": "safe",
				"key": key,
				"lot_id": lot_id,
				"room": room_id,
				"role": role,
				"wealth": wealth,
				"pos": pos + Vector3(0.0, h_p * 0.55, 0.0),
				"floor_pos": pos,
				"yaw": ry,
				"lock": KLock.make(lock_id, "", diff, true),
				"label": _container_title(P_lot, key, "safe"),
			})
			_register_lot_container(lot_id, "safe", safe_idx)
			n_safes += 1
		elif CONTAINER_KEYS.has(key):
			var is_up_res := room_id in ["upper_chamber", "ground_bedroom"]
			var sub := ("pantry" if PANTRY_KEYS.has(key) else "wardrobe") if (role == "residential" or is_up_res) else "stock"
			var c_idx := _push_entry({
				"kind": "container",
				"sub_role": sub,
				"key": key,
				"lot_id": lot_id,
				"room": room_id,
				"role": "residential" if is_up_res else role,
				"wealth": wealth,
				"pos": pos + Vector3(0.0, minf(h_p * 0.55, 1.0), 0.0),
				"floor_pos": pos,
				"yaw": ry,
				"label": _container_title(P_lot, key, sub),
			})
			_register_lot_container(lot_id, sub, c_idx)
			n_containers += 1
		elif HEARTH_KEYS.has(key):
			_push_entry({
				"kind": "hearth",
				"key": key,
				"lot_id": lot_id,
				"pos": pos + Vector3(0.0, 0.85, 0.0),
				"floor_pos": pos,
				"yaw": ry,
				"label": _hearth_title(key),
			})
			n_hearths += 1
		elif BED_KEYS.has(key) or str(r.get("use", "")) == "bed":
			var b_mult := 1.45 if key == "xanadu_court_bed" else (1.15 if key == "xanadu_common_bed" else 1.0)
			_push_entry({
				"kind": "bed",
				"key": key,
				"lot_id": lot_id,
				"role": role,
				"wealth": wealth,
				"pos": pos + Vector3(0.0, 0.55, 0.0),
				"floor_pos": pos,
				"yaw": ry,
				"comfort": b_mult,
				"label": _bed_title(P_lot, key),
			})
			n_beds += 1

	city_seats.call("link")
	# Refresh seat yaws after KSeats.link() turned backless benches/stools toward their tables!
	var by_sid: Dictionary = city_seats.get("by_id")
	for sid_k: String in _entry_by_seat_id.keys():
		if by_sid.has(sid_k):
			var e_i := int(_entry_by_seat_id[sid_k])
			entries[e_i]["yaw"] = float((by_sid[sid_k] as Dictionary)["yaw"])

	for wp_v: Variant in well_pts:
		var wp: Vector3 = wp_v
		_push_entry({
			"kind": "well",
			"key": "rx_ward_well",
			"lot_id": "",
			"pos": wp + Vector3(0.0, 0.88, 0.0),
			"floor_pos": wp,
			"yaw": 0.0,
			"label": "Ward Stone Draw-Well",
		})
		n_wells += 1

	return {
		"containers": n_containers,
		"safes": n_safes,
		"hearths": n_hearths,
		"wells": n_wells,
		"seats": n_seats,
		"beds": n_beds,
		"total_interactables": entries.size(),
	}


func _push_entry(d: Dictionary) -> int:
	var idx := entries.size()
	d["idx"] = idx
	entries.append(d)
	var p: Vector3 = d["pos"]
	var gk := Vector2i(floori(p.x / CELL_M), floori(p.z / CELL_M))
	(_grid.get_or_add(gk, []) as Array).append(idx)
	return idx


func _register_lot_container(lot_id: String, sub: String, idx: int) -> void:
	if lot_id == "":
		return
	var grp: Dictionary = _containers_by_lot.get_or_add(lot_id, {"safe": [], "pantry": [], "wardrobe": [], "stock": []})
	var arr: Array = grp[sub]
	d_set_slot_order(idx, arr.size())
	arr.append(idx)


func d_set_slot_order(idx: int, slot_i: int) -> void:
	entries[idx]["sub_idx"] = slot_i


static func _measured_seat_height(ld: KratorVehiclesLoader, key: String, h_p: float, is_cushion: bool) -> float:
	if _seat_heights.has(key):
		return float(_seat_heights[key])
	var sh := 0.18 if is_cushion else clampf(h_p * 0.52, 0.38, 0.50)
	if key in ["xanadu_court_floor_cushions", "xanadu_common_meditation_cushion"]:
		sh = 0.16
	elif key == "xanadu_court_masnad":
		sh = 0.24
	elif ld != null:
		var P: Dictionary = ld.get_proto(XaFurnish.COL, key, 0)
		if not P.is_empty():
			var arrs: Array = []
			for s_v: Variant in (P.get("surfaces", []) as Array):
				arrs.append((s_v as Dictionary)["arrays"])
			var m_sh := KSeats.seat_height(arrs)
			if not is_nan(m_sh):
				sh = m_sh
	_seat_heights[key] = sh
	return sh


static func _friendly_seat_name(key: String) -> String:
	if key.contains("masnad"):
		return "Velvet Court Masnad"
	if key.contains("divan") or key.contains("couch"):
		return "Cushioned Divan"
	if key.contains("cushion"):
		return "Silk Bolster Floor Cushion"
	if key.contains("chair"):
		return "Carved Cedar Chair"
	if key.contains("bench"):
		return "Timber Bench"
	return "Carved Wooden Stool"


static func _hearth_title(key: String) -> String:
	if key.contains("bread_oven"):
		return "Brick Tannur Bread Oven"
	if key.contains("tea_copper") or key.contains("samovar"):
		return "Grand Hammered-Copper Samovar"
	if key.contains("court_hearth") or key.contains("kashi"):
		return "Glazed Kashi Majolica Stove"
	if key.contains("tavern_stone"):
		return "Roaring Stone Supper-Hearth & Cauldron"
	if key.contains("clay_poor"):
		return "Whitewashed Clay Cooking Hearth"
	if key.contains("fire"):
		return "Brazier Cooking Fire"
	return "Brick Cooking Hearth & Stove"


static func _bed_title(P_lot: Dictionary, key: String) -> String:
	var role := str(P_lot.get("role", "residential"))
	if role == "tavern":
		return "Travellers' Caravanserai Bunk"
	if key == "xanadu_court_bed":
		return "Canopied Patrician Silk Bed"
	if key == "xanadu_caravan_bunk":
		return "Timber Bunk Bed"
	return "Woven Household Bed"


static func _container_title(P_lot: Dictionary, key: String, sub: String) -> String:
	var lot_d: Dictionary = P_lot.get("lot", {})
	var raw_nm := str(lot_d.get("name", ""))
	var cls: Dictionary = P_lot.get("cls", {})
	var prefix := raw_nm.get_slice(" — ", 0) if raw_nm != "" else str(cls.get("title", "Household"))
	if sub == "safe":
		if key.contains("treaty_strongbox"):
			return "%s · Iron-Bound Vault Strongbox" % prefix
		if key.contains("ledger_chest"):
			return "%s · Locked Ledger & Coin Chest" % prefix
		return "%s · Warded Iron Strongbox" % prefix
	if sub == "pantry":
		if key.contains("larder"):
			return "%s · Pantry Larder" % prefix
		if key.contains("barrel"):
			return "%s · Provision Cask" % prefix
		return "%s · Household Pantry Jar" % prefix
	if sub == "wardrobe":
		if key.contains("dowry"):
			return "%s · Inlaid Dowry Chest" % prefix
		if key.contains("cabinet"):
			return "%s · Lacquered Household Cabinet" % prefix
		return "%s · Household Chest" % prefix
	# Shop / workshop stock
	if key.contains("apothecary"):
		return "%s · Apothecary Drawers" % prefix
	if key.contains("silk_bale"):
		return "%s · Woven Silk Bale Rack" % prefix
	if key.contains("vitrine"):
		return "%s · Merchant Display Vitrine" % prefix
	if key.contains("barrel"):
		return "%s · Trade Cask" % prefix
	if key.contains("bin"):
		return "%s · Bulk Ware Bin" % prefix
	return "%s · Stock Chest" % prefix


# ------------------------------------------------------------------------------------------------- 3. Live Simulation Sync (`PlacedErehwonSim` <-> `KInventory`)
func _find_sim() -> Node:
	var sc := _find_world_scene()
	if sc != null:
		var em: Variant = sc.get("erehwon_mount")
		if em is Object and em.get("sim") is Node and is_instance_valid(em.get("sim")):
			return em.get("sim") as Node
		if sc.get("sim") is Node and is_instance_valid(sc.get("sim")):
			return sc.get("sim") as Node
	return null


func _find_world_scene() -> Node:
	var cur: Node = self
	while cur != null:
		if "erehwon_mount" in cur or "party_mode" in cur or cur.has_method("show_toast"):
			return cur
		cur = cur.get_parent()
	return null


static func _cit_idx(ci_v: Variant) -> int:
	if ci_v is int or ci_v is float:
		return int(ci_v)
	var s := str(ci_v)
	if s.begins_with("er.cit."):
		return int(s.substr(7))
	return int(s)


func _household_for_lot(sim: Node, lot_id: String) -> Dictionary:
	if sim == null or lot_id == "":
		return {}
	if not sim.has_meta("rx_hh_by_home"):
		var map := {}
		for hh_v: Variant in (sim.get("households") as Array):
			var hh: Dictionary = hh_v
			map[str(hh.get("home", ""))] = hh
		sim.set_meta("rx_hh_by_home", map)
	var by_home: Dictionary = sim.get_meta("rx_hh_by_home")
	if not by_home.has(lot_id):
		for hh_v2: Variant in (sim.get("households") as Array):
			var hh2: Dictionary = hh_v2
			if str(hh2.get("home", "")) == lot_id:
				by_home[lot_id] = hh2
				break
	return by_home.get(lot_id, {})


## Builds or refreshes the live `KInventory` of `entry` directly from `PlacedErehwonSim`'s current state!
func ensure_container_inventory(entry_idx: int) -> RefCounted:
	var entry: Dictionary = entries[entry_idx]
	var inv: RefCounted = entry.get("inv")
	if inv == null:
		inv = KInventory.new(35.0)     # 30 slots per container
		entry["inv"] = inv
		inv.connect("changed", _on_container_inv_changed.bind(entry_idx))
	_sync_container_from_sim(entry_idx)
	return inv


func _sync_container_from_sim(entry_idx: int) -> void:
	var entry: Dictionary = entries[entry_idx]
	var inv: RefCounted = entry["inv"]
	var lot_id := str(entry.get("lot_id", ""))
	var sub := str(entry.get("sub_role", "stock"))
	var sub_i := int(entry.get("sub_idx", 0))
	var grp: Dictionary = _containers_by_lot.get(lot_id, {})
	var n_same := maxi(1, (grp.get(sub, []) as Array).size())
	var sim := _find_sim()

	var desired := {}                  # item_id -> int count
	var sim_backed_goods := {}         # good_name -> int count in this container (for exact delta writeback!)
	var sim_coin := 0

	var P_lot: Dictionary = _lots_by_id.get(lot_id, {})
	var role := str(entry.get("role", "residential"))
	var wealth := str(entry.get("wealth", "mid"))
	var cls: Dictionary = P_lot.get("cls", {})
	var spec := str(cls.get("specialty", ""))

	if role == "residential":
		var hh := _household_for_lot(sim, lot_id)
		if sub == "pantry":
			if not hh.is_empty():
				var pantry: Dictionary = hh.get("pantry", {})
				var g_keys := pantry.keys()
				g_keys.sort()
				for gk_i in range(g_keys.size()):
					var g := str(g_keys[gk_i])
					var total_units := int(floor(maxf(0.0, float(pantry.get(g, 0.0)))))
					var share := _share_of(total_units, sub_i, n_same)
					if share > 0:
						desired["er_" + g] = share
						sim_backed_goods[g] = share
			else:
				# Fallback if sim is disabled (--no-erehwon-sim)
				desired["er_grain"] = 3
				desired["er_fish"] = 2
				desired["er_fruit"] = 2
			var taken_p: Dictionary = entry.get("static_taken", {})
			if sub_i == 0 and not taken_p.has("empty_water_jug"):
				desired["empty_water_jug"] = 1

		elif sub == "wardrobe":
			# Personal possessions stored at home by simulated household members!
			# Members currently AT HOME (or off-shift/asleep) store their tools & garments in the chest;
			# members currently away at work carry their active kit with them!
			var stored_home_adults := 0
			var total_members := 0
			var home_tiers: Array = []
			var taken_map: Dictionary = hh.get("_taken_personal", entry.get("static_taken", {})) if not hh.is_empty() else entry.get("static_taken", {})
			if sim != null and not hh.is_empty():
				var cits: Array = sim.get("citizens")
				for ci_v: Variant in (hh.get("members", []) as Array):
					var ci := _cit_idx(ci_v)
					if ci < 0 or ci >= cits.size():
						continue
					total_members += 1
					var c: Dictionary = cits[ci]
					var at_home := str(c.get("place", "")) == lot_id or str(c.get("act", "")) in ["SLEEP", "EAT", "RELAX", "IDLE"]
					if at_home:
						stored_home_adults += 1
						home_tiers.append(str(c.get("tier", "town")))
				entry["owners_at_home"] = stored_home_adults
				entry["owners_total"] = total_members
			else:
				stored_home_adults = 2
				total_members = 2
				home_tiers = ["rich" if wealth == "rich" else "town"]

			var pool_items: Array = []
			if wealth == "rich":
				pool_items.append(["er_silk-cloth", maxi(1, stored_home_adults)])
				pool_items.append(["er_pottery", 2])
				pool_items.append(["waterskin", 1])
				pool_items.append(["bandage", 2])
			elif wealth == "mid":
				pool_items.append(["er_cloth", maxi(1, stored_home_adults)])
				pool_items.append(["er_pottery", 1])
				pool_items.append(["empty_waterskin", 1])
				pool_items.append(["bandage", 1])
			else:
				pool_items.append(["er_mats", 1])
				pool_items.append(["empty_waterskin", 1])
				if (_hash_u32(lot_id) % 3) == 0:
					pool_items.append(["lockpick", 2])
			# Stored off-duty work tools ONLY when at least one owner is home!
			if stored_home_adults > 0:
				pool_items.append(["er_tools", 1 if wealth != "rich" else 0])
				if home_tiers.has("lake_boatman"):
					pool_items.append(["er_salted-fish", 1])
			for pi_idx in range(pool_items.size()):
				if (pi_idx % n_same) != sub_i:
					continue
				var pair: Array = pool_items[pi_idx]
				var iid := str(pair[0])
				var base_n := int(pair[1])
				var left_n := maxi(0, base_n - int(taken_map.get("%d:%s" % [sub_i, iid], 0)))
				if left_n > 0:
					desired[iid] = left_n

		elif sub == "safe":
			# Household Strongbox: holds stored household qud coin + patrician heirlooms!
			if not hh.is_empty():
				var purse_total := int(floor(maxf(0.0, float(hh.get("purse", 0.0)) * 0.80)))
				sim_coin = _share_of(purse_total, sub_i, n_same)
			else:
				sim_coin = 85 if wealth == "rich" else 32
			if sim_coin > 0:
				desired["qud_coin"] = sim_coin
			var taken_s: Dictionary = hh.get("_taken_safe", entry.get("static_taken", {})) if not hh.is_empty() else entry.get("static_taken", {})
			if sub_i == 0:
				if wealth == "rich" and not taken_s.has("jade_seal"):
					desired["jade_seal"] = 1
				if wealth == "rich" and not taken_s.has("saffron_casket"):
					desired["saffron_casket"] = 1

	else:
		# Shop, Workshop, Tavern, Teahouse, Caravanserai Inn, or Civic Hall!
		var p_sim: Dictionary = (sim.get("places") as Dictionary).get(lot_id, {}) if sim != null else {}
		var has_safe := not (grp.get("safe", []) as Array).is_empty()

		if sub == "safe":
			# Establishment Strongbox / Vault Safe: holds till cash + precious bullion/saffron/brocade!
			if not p_sim.is_empty():
				var cash_total := int(floor(maxf(0.0, float(p_sim.get("cash", 0.0)))))
				sim_coin = _share_of(cash_total, sub_i, n_same)
				var stock_d: Dictionary = p_sim.get("stock", {})
				for vg: String in VALUABLE_GOODS:
					var v_units := int(floor(maxf(0.0, float(stock_d.get(vg, 0.0)))))
					var v_share := _share_of(v_units, sub_i, n_same)
					if v_share > 0:
						desired["er_" + vg] = v_share
						sim_backed_goods[vg] = v_share
			else:
				sim_coin = 240 if spec == "goldsmith_changer" else 95
			if sim_coin > 0:
				desired["qud_coin"] = sim_coin
			var taken_vs: Dictionary = entry.get("static_taken", {})
			if sub_i == 0:
				if spec in ["goldsmith_changer", "spice_tea_factor"] and not taken_vs.has("saffron_casket"):
					desired["saffron_casket"] = 2 if spec == "spice_tea_factor" else 1
				if not taken_vs.has("jade_seal"):
					desired["jade_seal"] = 1

		else:
			# Open Shop / Workshop / Tavern Stock Containers (`places[lot_id]["stock"]`)
			if not p_sim.is_empty():
				var stock_o: Dictionary = p_sim.get("stock", {})
				var skeys := stock_o.keys()
				skeys.sort()
				for sk_v: Variant in skeys:
					var sg := str(sk_v)
					if has_safe and VALUABLE_GOODS.has(sg):
						continue      # kept locked in the shop's strongbox against thieves!
					var s_units := int(floor(maxf(0.0, float(stock_o.get(sg, 0.0)))))
					var s_share := _share_of(s_units, sub_i, n_same)
					if s_share > 0:
						desired["er_" + sg] = s_share
						sim_backed_goods[sg] = s_share
			else:
				desired["er_grain"] = 4
				desired["er_tools"] = 2
			# Specialty gear stocked in physical shop bins (lockpicks at ironmonger/salvage, jugs at potter, medkits at apothecary)
			var taken_sp: Dictionary = entry.get("static_taken", {})
			if sub_i == 0:
				if spec in ["ironmonger_tack", "salvage_moonglass", "smithy_forge"]:
					if not taken_sp.has("lockpick"):
						desired["lockpick"] = 4
					if not taken_sp.has("empty_waterskin"):
						desired["empty_waterskin"] = 2
				elif spec in ["potter_kashi", "pottery_kiln"]:
					if not taken_sp.has("empty_water_jug"):
						desired["empty_water_jug"] = 3
				elif spec == "apothecary_perfumer":
					if not taken_sp.has("bandage"):
						desired["bandage"] = 4
					if not taken_sp.has("medkit"):
						desired["medkit"] = 1

	# Preserve any extra non-sim items the player deliberately deposited into this chest!
	var player_deposited: Dictionary = entry.get("player_deposited", {})
	for dep_id: String in player_deposited.keys():
		var dn := int(player_deposited[dep_id])
		if dn > 0:
			desired[dep_id] = int(desired.get(dep_id, 0)) + dn

	entry["snap_goods"] = sim_backed_goods
	entry["snap_coin"] = sim_coin
	entry["snap_desired"] = desired.duplicate()

	_syncing_inv = true
	for i in range(inv.body.size()):
		inv.body[i] = null
	var d_keys := desired.keys()
	d_keys.sort()
	for dk: String in d_keys:
		var cnt := int(desired[dk])
		if cnt > 0:
			inv.call("add", dk, cnt, "body")
	_syncing_inv = false
	inv.changed.emit()


static func _share_of(total: int, idx: int, count: int) -> int:
	if total <= 0 or count <= 0 or idx >= count:
		return 0
	@warning_ignore("integer_division")
	var base := total / count
	var rem := total % count
	return base + (1 if idx < rem else 0)


## Bi-directional writeback when the player takes items from or puts items into a container/safe!
func _on_container_inv_changed(entry_idx: int) -> void:
	if _syncing_inv:
		return
	var entry: Dictionary = entries[entry_idx]
	var inv: RefCounted = entry.get("inv")
	if inv == null:
		return

	var now_counts := {}
	for slot_v: Variant in inv.body:
		if slot_v is Dictionary:
			var sid := str((slot_v as Dictionary)["id"])
			now_counts[sid] = int(now_counts.get(sid, 0)) + int((slot_v as Dictionary)["n"])

	var prev_desired: Dictionary = entry.get("snap_desired", {})
	var snap_goods: Dictionary = entry.get("snap_goods", {})
	var snap_coin := int(entry.get("snap_coin", 0))
	var lot_id := str(entry.get("lot_id", ""))
	var role := str(entry.get("role", "residential"))
	var sub := str(entry.get("sub_role", "stock"))
	var sub_i := int(entry.get("sub_idx", 0))
	var sim := _find_sim()
	var hh := _household_for_lot(sim, lot_id) if role == "residential" else {}
	var p_sim: Dictionary = (sim.get("places") as Dictionary).get(lot_id, {}) if (sim != null and role != "residential") else {}

	var took_anything := false

	# 1. Sync Izani Qud Coin (`qud_coin`) with KMoney double-entry accounts (`hh:<id>` or `till:<lot_id>`)!
	var now_coin := int(now_counts.get("qud_coin", 0))
	if now_coin != snap_coin:
		var coin_delta := now_coin - snap_coin
		if coin_delta < 0:
			took_anything = true
		if sim != null:
			var acct := ("hh:" + str(hh["id"])) if (role == "residential" and not hh.is_empty()) else ("till:" + lot_id)
			var money_d: Dictionary = sim.get("money")
			if coin_delta < 0:
				var paid := float(sim.call("_pay", acct, "player", float(-coin_delta), "taken from strongbox"))
				money_d["stolen"] = float(money_d.get("stolen", 0.0)) + paid
			elif coin_delta > 0:
				# Mint into player first if player sim purse is smaller than carried coin stack, then pay into chest account
				var paid_in := float(sim.call("_pay", "player", acct, float(coin_delta), "placed in strongbox"))
				if paid_in > 0.0:
					money_d["imported"] = float(money_d.get("imported", 0.0)) + paid_in
		entry["snap_coin"] = now_coin

	# 2. Sync all simulation goods (`er_<good>`) with `hh["pantry"]` or `places[lot_id]["stock"]` + `sim._book`!
	var all_ids := {}
	for k1: String in prev_desired.keys():
		all_ids[k1] = true
	for k2: String in now_counts.keys():
		all_ids[k2] = true

	var deposited: Dictionary = entry.get_or_add("player_deposited", {})
	var static_taken: Dictionary = entry.get_or_add("static_taken", {})

	for iid: String in all_ids.keys():
		if iid == "qud_coin":
			continue
		var was_n := int(prev_desired.get(iid, 0))
		var now_n := int(now_counts.get(iid, 0))
		if now_n == was_n:
			continue
		var diff := now_n - was_n
		if diff < 0:
			took_anything = true

		if iid.begins_with("er_"):
			var g := iid.substr(3)
			if ErGoods.KG_M3.has(g) and sim != null:
				if role == "residential" and not hh.is_empty() and sub == "pantry":
					var pt: Dictionary = hh["pantry"]
					if diff < 0:
						var take_kg := minf(float(-diff), float(pt.get(g, 0.0)))
						pt[g] = maxf(0.0, float(pt.get(g, 0.0)) - take_kg)
						sim.call("_book", "exported", g, take_kg)
					else:
						pt[g] = float(pt.get(g, 0.0)) + float(diff)
						sim.call("_book", "imported", g, float(diff))
					snap_goods[g] = maxi(0, int(snap_goods.get(g, 0)) + diff)
					continue
				elif role != "residential" and not p_sim.is_empty():
					if diff < 0:
						var got_kg := KTownStore.take(p_sim, g, float(-diff))
						sim.call("_book", "exported", g, got_kg)
					else:
						var put_kg := KTownStore.put(p_sim, g, float(diff), ErGoods.KG_M3)
						sim.call("_book", "imported", g, put_kg)
					snap_goods[g] = maxi(0, int(snap_goods.get(g, 0)) + diff)
					continue

		# Track personal/static item takes or player deposits
		if diff < 0:
			var take_amt := -diff
			if deposited.has(iid) and int(deposited[iid]) > 0:
				var from_dep := mini(take_amt, int(deposited[iid]))
				deposited[iid] = int(deposited[iid]) - from_dep
				take_amt -= from_dep
			if take_amt > 0:
				static_taken[iid] = int(static_taken.get(iid, 0)) + take_amt
				if not hh.is_empty():
					if sub == "wardrobe":
						var tp: Dictionary = hh.get_or_add("_taken_personal", {})
						var pk := "%d:%s" % [sub_i, iid]
						tp[pk] = int(tp.get(pk, 0)) + take_amt
					elif sub == "safe":
						var ts: Dictionary = hh.get_or_add("_taken_safe", {})
						ts[iid] = int(ts.get(iid, 0)) + take_amt
		elif diff > 0:
			deposited[iid] = int(deposited.get(iid, 0)) + diff

	entry["snap_desired"] = now_counts
	if took_anything:
		_check_witness_on_take(entry)


func _check_witness_on_take(entry: Dictionary) -> void:
	var sim := _find_sim()
	if sim == null:
		return
	var lot_id := str(entry.get("lot_id", ""))
	if lot_id == "":
		return
	# Check if any simulated citizen is awake right inside this building (`c["place"] == lot_id` and `act != "SLEEP"`)!
	var witness_name := ""
	var p_sim: Dictionary = (sim.get("places") as Dictionary).get(lot_id, {})
	var cits: Array = sim.get("citizens")
	var check_ids: Array = []
	var hh := _household_for_lot(sim, lot_id)
	if not hh.is_empty():
		check_ids.append_array(hh.get("members", []) as Array)
	check_ids.append_array(p_sim.get("workers", []) as Array)
	for ci_v: Variant in check_ids:
		var ci := _cit_idx(ci_v)
		if ci >= 0 and ci < cits.size():
			var c: Dictionary = cits[ci]
			if str(c.get("place", "")) == lot_id and str(c.get("act", "")) != "SLEEP":
				witness_name = str(hh.get("surname", "Townsperson")) if not hh.is_empty() else "The shopkeeper"
				break
	if witness_name != "":
		_notify("Spotted! %s saw you pilfering from %s!" % [witness_name, str(entry.get("label", "the chest"))])


# ------------------------------------------------------------------------------------------------- 4. Nearest Candidate Lookup & `[E]` / `[I]` Dispatch
func find_nearest_entry(eye_world: Vector3, fwd_world: Vector3, max_dist := REACH_M) -> Dictionary:
	if entries.is_empty() or not is_inside_tree():
		return {}
	var inv_xf := global_transform.affine_inverse()
	var eye_loc := inv_xf * eye_world
	var fwd_loc := (inv_xf.basis * fwd_world).normalized() if fwd_world.length_squared() > 0.01 else Vector3.ZERO
	var gx := floori(eye_loc.x / CELL_M)
	var gz := floori(eye_loc.z / CELL_M)

	var best_idx := -1
	var best_score := 1e9

	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var bucket: Array = _grid.get(Vector2i(gx + dx, gz + dz), [])
			for idx_v: Variant in bucket:
				var idx := int(idx_v)
				var e: Dictionary = entries[idx]
				var ep: Vector3 = e["pos"]
				if absf(ep.y - eye_loc.y) > 2.35:
					continue
				var d := eye_loc.distance_to(ep)
				if d > max_dist:
					continue
				var score := d
				if fwd_loc.length_squared() > 0.01:
					var to_e := (ep - eye_loc).normalized()
					var dt_cos := fwd_loc.dot(to_e)
					if dt_cos < 0.22 and d > 1.35:
						continue
					score = d * (1.42 - 0.68 * clampf(dt_cos, -1.0, 1.0))
				# Slight priority to specific stations (safe, container, hearth, well, bed) over adjacent chairs when looking near both
				if str(e["kind"]) in ["safe", "hearth", "well"]:
					score -= 0.14
				elif str(e["kind"]) in ["container", "bed"]:
					score -= 0.08
				if score < best_score:
					best_score = score
					best_idx = idx

	if best_idx < 0:
		return {}
	var out: Dictionary = (entries[best_idx] as Dictionary).duplicate()
	out["dist"] = best_score
	return out


func prompt_for_entry(e: Dictionary) -> String:
	var kind := str(e.get("kind", ""))
	var lbl := str(e.get("label", ""))
	match kind:
		"safe":
			var lk: Dictionary = e.get("lock", {})
			var locked := bool(lk.get("locked", true))
			return "[E] %s — %s" % ["Unlock / Pick Safe" if locked else "Open Strongbox", lbl]
		"container":
			return "[E] Open — %s" % lbl
		"hearth":
			return "[E] Cook at %s" % lbl
		"well":
			return "[E] Draw Water & Fill Containers — %s" % lbl
		"seat":
			return "[E] Stand Up" if (not _walk_seated.is_empty()) else "[E] Sit on %s" % lbl
		"bed":
			return "[E] Sleep / Rest in %s" % lbl
	return "[E] Interact"


## Active actor inventory & member node (seamlessly shares Party leader's `KInventory` when Party exists, else Walk `KBag`!)
func active_actor() -> Array:
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null:
		var pm: Node = sc.get("party_mode")
		var pt: Node = pm.get("party")
		if pt != null and not (pt.get("members") as Array).is_empty():
			var lead: Node3D = pt.call("leader")
			if lead == null:
				lead = (pt.get("members") as Array)[0]
			if lead != null and lead.get("inv") != null:
				return [lead.get("inv") as RefCounted, lead, true]
	_ensure_walk_bag()
	return [_walk_inv, _walk_dummy_member, false]


func _ensure_walk_bag() -> void:
	if _walk_inv != null:
		return
	ensure_items()
	_walk_inv = KInventory.new(18.0)
	_walk_inv.call("add", "waterskin", 1)
	_walk_inv.call("add", "empty_water_jug", 1)
	_walk_inv.call("add", "lockpick", 4)
	_walk_inv.call("add", "er_grain", 2)
	_walk_inv.call("add", "er_fish", 1)
	_walk_inv.call("add", "er_fruit", 1)
	_walk_inv.call("add", "er_tea", 1)
	_walk_inv.call("add", "bandage", 2)
	_walk_dummy_member = Node3D.new()
	_walk_dummy_member.name = "WalkActorState"
	_walk_dummy_member.set_meta("skin_draughts", 2)    # Partially used so well-filling is immediately demonstrable!
	_walk_dummy_member.set_meta("hp", 72.0)
	_walk_dummy_member.set_meta("max_hp", 100.0)
	add_child(_walk_dummy_member)
	if DisplayServer.get_name() != "headless":
		_walk_bag = KBag.new()
		add_child(_walk_bag)
		_walk_bag.call("setup", _walk_inv, "Traveller")
		_walk_bag.connect("said", _notify)


func toggle_walk_bag() -> bool:
	var act := active_actor()
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and bool(sc.get("party_mode").call("active")):
		var ph: Node = sc.get("party_mode").get("party_hud")
		if ph != null:
			ph.call("toggle_inventory")
			return true
	_ensure_walk_bag()
	if _walk_bag != null:
		_walk_bag.set("inv", act[0])
		(_walk_bag.get("win") as Control).call("bind", act[0], "Traveller")
		_walk_bag.call("toggle")
		return true
	return false


static func try_toggle_bag_in_tree(tree: SceneTree) -> bool:
	if tree == null:
		return false
	for n: Node in tree.get_nodes_in_group("krator_living_world"):
		if n != null and is_instance_valid(n) and n.has_method("toggle_walk_bag"):
			return bool(n.call("toggle_walk_bag"))
	return false


static func try_interact_any_in_tree(tree: SceneTree, eye_world: Vector3, fwd_world: Vector3) -> bool:
	if tree == null:
		return false
	var best_lw: Node = null
	var best_e := {}
	var best_d := 1e9
	for n: Node in tree.get_nodes_in_group("krator_living_world"):
		if n == null or not is_instance_valid(n):
			continue
		if not (n.get("_walk_seated") as Dictionary).is_empty():
			return bool(n.call("stand_from_walk_seat"))
		var cand: Dictionary = n.call("find_nearest_entry", eye_world, fwd_world, REACH_M)
		if not cand.is_empty() and float(cand.get("dist", 99.0)) < best_d:
			best_d = float(cand.get("dist", 99.0))
			best_e = cand
			best_lw = n
	if best_lw == null:
		return false
	return bool(best_lw.call("activate_entry", int(best_e["idx"])))


func activate_entry(entry_idx: int, explicit_member: Node3D = null) -> bool:
	if entry_idx < 0 or entry_idx >= entries.size():
		return false
	var e: Dictionary = entries[entry_idx]
	var act := active_actor()
	var inv: RefCounted = explicit_member.get("inv") if (explicit_member != null and explicit_member.get("inv") != null) else act[0]
	var member: Node3D = explicit_member if explicit_member != null else act[1]

	match str(e["kind"]):
		"container":
			_open_container_ui(entry_idx, inv, member)
			return true
		"safe":
			return _try_open_safe(entry_idx, inv, member)
		"hearth":
			_open_cooking_modal(entry_idx, inv, member)
			return true
		"well":
			fill_water_containers(inv, member)
			return true
		"seat":
			return _interact_seat(entry_idx, member)
		"bed":
			_open_sleep_modal(entry_idx, member)
			return true
	return false


# ------------------------------------------------------------------------------------------------- 5. Opening Containers & Safe Lockpicking (`KLock.Pick`)
func _open_container_ui(entry_idx: int, actor_inv: RefCounted, member: Node3D) -> void:
	_close_modal()
	var c_inv := ensure_container_inventory(entry_idx)
	var e: Dictionary = entries[entry_idx]
	var note_s := ""
	if str(e.get("role", "")) == "residential" and str(e.get("sub_role", "")) == "wardrobe":
		var oh := int(e.get("owners_at_home", 0))
		var ot := int(e.get("owners_total", 0))
		if ot > 0:
			note_s = "%d of %d household members home (stored belongings shown; away workers carry their active kit)" % [oh, ot]

	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and bool(sc.get("party_mode").call("active")):
		var ph: Node = sc.get("party_mode").get("party_hud")
		if ph != null:
			var sw: Control = ph.get("store_win")
			if sw != null:
				sw.set("wears", false)
				sw.set("weighs", false)
				sw.set("heading", str(e["label"]))
				sw.set("note", note_s)
			ph.call("open_store", {"id": "rx_cont_%d" % entry_idx, "inv": c_inv, "label": str(e["label"])}, member)
			return

	_ensure_walk_bag()
	if _walk_bag != null:
		_walk_bag.set("inv", actor_inv)
		(_walk_bag.get("win") as Control).call("bind", actor_inv, "Traveller")
		_walk_bag.call("open_store", {
			"id": "rx_cont_%d" % entry_idx,
			"inv": c_inv,
			"label": str(e["label"]),
			"note": note_s,
			"sealed": false,
		})


func _try_open_safe(entry_idx: int, actor_inv: RefCounted, member: Node3D) -> bool:
	var e: Dictionary = entries[entry_idx]
	var lk: Dictionary = e["lock"]
	if not bool(lk.get("locked", true)):
		_open_container_ui(entry_idx, actor_inv, member)
		return true
	if KLock.try_key(lk, actor_inv):
		_notify("Unlocked %s with the key." % str(e["label"]))
		_open_container_ui(entry_idx, actor_inv, member)
		return true
	if not KLock.has_pick(actor_inv):
		_notify("%s is locked against thieves (Difficulty %d) — you need a lockpick or key!" % [str(e["label"]), int(lk.get("difficulty", 50.0))])
		return true
	if DisplayServer.get_name() == "headless":
		return true
	_open_lockpick_modal(entry_idx, actor_inv, member)
	return true


## Programmatic lockpick helper (also callable from tests) using real `KLock.Pick` physics!
func attempt_pick_safe(entry_idx: int, actor_inv: RefCounted, angle_deg: float, hold_s := 1.5, skill := 45.0) -> String:
	var e: Dictionary = entries[entry_idx]
	var lk: Dictionary = e["lock"]
	if not bool(lk.get("locked", true)):
		return "open"
	if not KLock.has_pick(actor_inv):
		return "no_pick"
	var picker := KLock.Pick.new(lk, skill)
	var t := 0.0
	var last := "turning"
	while t < hold_s:
		last = picker.step(angle_deg, true, 0.05)
		if last == "open":
			return "open"
		if last == "broke":
			actor_inv.call("remove", KLock.PICK_ITEM, 1)
			return "broke"
		t += 0.05
	return last


func _open_lockpick_modal(entry_idx: int, actor_inv: RefCounted, member: Node3D) -> void:
	_ensure_hud()
	_clear_modal_body()
	var e: Dictionary = entries[entry_idx]
	var lk: Dictionary = e["lock"]
	var skill := 45.0
	var picker := KLock.Pick.new(lk, skill)

	_modal_title.text = "Warded Safe Lock — %s" % str(e["label"])
	_modal_sub.text = "Difficulty %d  ·  Lockpicks left: %d  ·  [A/D] or Slider: Aim Pick  ·  Hold [W / Space] or Button: Turn Cylinder" % [
		int(lk.get("difficulty", 50.0)), int(actor_inv.call("count", KLock.PICK_ITEM))
	]

	var sl_lbl := Label.new()
	sl_lbl.text = "Pick Angle: 0.0°"
	sl_lbl.add_theme_color_override("font_color", Color(0.94, 0.88, 0.72))
	_modal_body.add_child(sl_lbl)

	var slider := HSlider.new()
	slider.min_value = -90.0
	slider.max_value = 90.0
	slider.step = 0.5
	slider.value = 0.0
	_modal_body.add_child(slider)

	var prog_lbl := Label.new()
	prog_lbl.text = "Cylinder Turn:"
	prog_lbl.add_theme_font_size_override("font_size", 12)
	_modal_body.add_child(prog_lbl)

	var bar_prog := ProgressBar.new()
	bar_prog.max_value = 1.0
	bar_prog.custom_minimum_size = Vector2(0.0, 14.0)
	_modal_body.add_child(bar_prog)

	var str_lbl := Label.new()
	str_lbl.text = "Pick Stress:"
	str_lbl.add_theme_font_size_override("font_size", 12)
	_modal_body.add_child(str_lbl)

	var bar_stress := ProgressBar.new()
	bar_stress.max_value = 1.0
	bar_stress.custom_minimum_size = Vector2(0.0, 10.0)
	bar_stress.modulate = Color(1.0, 0.45, 0.38)
	_modal_body.add_child(bar_stress)

	var status_lbl := Label.new()
	status_lbl.text = "Probe gently for the sweet spot where the cylinder yields…"
	status_lbl.add_theme_color_override("font_color", Color(0.76, 0.88, 0.84))
	_modal_body.add_child(status_lbl)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var turn_btn := Button.new()
	turn_btn.text = "Hold to Turn Cylinder [Space]"
	turn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(turn_btn)

	var close_btn := Button.new()
	close_btn.text = "Leave It [Esc]"
	close_btn.pressed.connect(_close_modal)
	hb.add_child(close_btn)
	_modal_body.add_child(hb)

	slider.value_changed.connect(func(v: float) -> void:
		sl_lbl.text = "Pick Angle: %.1f°" % v)

	_pick_state = {
		"pick": picker,
		"entry_idx": entry_idx,
		"inv": actor_inv,
		"member": member,
		"slider": slider,
		"turn_btn": turn_btn,
		"bar_prog": bar_prog,
		"bar_stress": bar_stress,
		"status_lbl": status_lbl,
	}
	_modal_panel.visible = true


# ------------------------------------------------------------------------------------------------- 6. Interactive Hearth & Stove Cooking
func water_draughts_available(inv: RefCounted, member: Node3D) -> int:
	if inv == null:
		return 0
	var total := int(inv.call("count", "er_water")) * 4 + int(inv.call("count", "water_jug")) * 4
	if int(inv.call("count", "waterskin")) > 0:
		var sd := int(member.get_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS)) if member != null else KCombatUses.SKIN_DRAUGHTS
		total += maxi(0, sd)
	return total


func _consume_water_draughts(inv: RefCounted, member: Node3D, need: int) -> bool:
	if need <= 0:
		return true
	if water_draughts_available(inv, member) < need:
		return false
	var left := need
	if int(inv.call("count", "waterskin")) > 0 and member != null:
		var sd := int(member.get_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS))
		var take := mini(left, maxi(0, sd))
		sd -= take
		left -= take
		member.set_meta("skin_draughts", sd)
		if sd <= 0:
			inv.call("remove", "waterskin", 1)
			inv.call("add", "empty_waterskin", 1)
	while left > 0 and int(inv.call("count", "water_jug")) > 0:
		inv.call("remove", "water_jug", 1)
		inv.call("add", "empty_water_jug", 1)
		left = maxi(0, left - 4)
	while left > 0 and int(inv.call("count", "er_water")) > 0:
		inv.call("remove", "er_water", 1)
		left = maxi(0, left - 4)
	return true


func can_cook_recipe(rec: Dictionary, inv: RefCounted, member: Node3D) -> bool:
	if inv == null:
		return false
	for req: Array in (rec.get("inputs", []) as Array):
		if int(inv.call("count", str(req[0]))) < int(req[1]):
			return false
	for group: Array in (rec.get("inputs_any", []) as Array):
		var found := false
		for alt_id_v: Variant in group:
			if int(inv.call("count", str(alt_id_v))) >= 1:
				found = true
				break
		if not found:
			return false
	if water_draughts_available(inv, member) < int(rec.get("water_draughts", 0)):
		return false
	return true


func cook_recipe(recipe_id: String, inv: RefCounted, member: Node3D = null) -> Dictionary:
	ensure_items()
	var rec := {}
	for r_d: Dictionary in RECIPES:
		if str(r_d["id"]) == recipe_id:
			rec = r_d
			break
	if rec.is_empty():
		return {"ok": false, "why": "Unknown recipe."}
	if not can_cook_recipe(rec, inv, member):
		return {"ok": false, "why": "Missing required ingredients or water in inventory."}

	for req: Array in (rec.get("inputs", []) as Array):
		inv.call("remove", str(req[0]), int(req[1]))
	for group: Array in (rec.get("inputs_any", []) as Array):
		for alt_id_v: Variant in group:
			var aid := str(alt_id_v)
			if int(inv.call("count", aid)) >= 1:
				inv.call("remove", aid, 1)
				break
	_consume_water_draughts(inv, member, int(rec.get("water_draughts", 0)))

	var out_id := str(rec["out_id"])
	var out_n := int(rec["out_n"])
	var unplaced := int(inv.call("add", out_id, out_n))
	var made := out_n - unplaced

	# Warm the cook by the fire!
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and sc.get("party_mode").get("combat") != null and member != null:
		var cb: Node = sc.get("party_mode").get("combat")
		var f: Dictionary = cb.call("fighter", member) if cb.has_method("fighter") else {}
		if not f.is_empty() and f.get("stats") != null:
			var st: Object = f["stats"]
			if "needs" in st and st.get("needs") is Dictionary:
				(st.get("needs") as Dictionary)["warmth"] = maxf(0.0, float((st.get("needs") as Dictionary).get("warmth", 0.0)) - 30.0)

	var msg := "Cooked %d × %s over the hot coals!" % [made, KItems.label(out_id)]
	_notify(msg)
	return {"ok": made > 0, "item": out_id, "count": made, "msg": msg}


func _open_cooking_modal(entry_idx: int, inv: RefCounted, member: Node3D) -> void:
	_ensure_hud()
	_clear_modal_body()
	_pick_state.clear()
	var e: Dictionary = entries[entry_idx]
	_modal_title.text = "Cooking — %s" % str(e["label"])
	_modal_sub.text = "Water draughts carried: %d  ·  Ingredients drawn from %s" % [
		water_draughts_available(inv, member),
		str(member.get("who")) if (member != null and "who" in member) else "your inventory",
	]

	for r_d: Dictionary in RECIPES:
		var rid := str(r_d["id"])
		var ready := can_cook_recipe(r_d, inv, member)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t_lbl := Label.new()
		t_lbl.text = str(r_d["title"])
		t_lbl.add_theme_color_override("font_color", Color(0.97, 0.88, 0.56) if ready else Color(0.62, 0.58, 0.52))
		vb.add_child(t_lbl)
		var d_lbl := Label.new()
		d_lbl.text = str(r_d["desc"])
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70))
		vb.add_child(d_lbl)
		row.add_child(vb)

		var btn := Button.new()
		btn.text = "Cook" if ready else "Need Ingredients"
		btn.disabled = not ready
		btn.custom_minimum_size = Vector2(126.0, 34.0)
		btn.pressed.connect(func() -> void:
			cook_recipe(rid, inv, member)
			_open_cooking_modal(entry_idx, inv, member))
		row.add_child(btn)
		_modal_body.add_child(row)

	var close_b := Button.new()
	close_b.text = "Step Back from Hearth [Esc]"
	close_b.pressed.connect(_close_modal)
	_modal_body.add_child(close_b)
	_modal_panel.visible = true


# ------------------------------------------------------------------------------------------------- 7. Interactive Stone Wells (Fill Water Containers!)
func fill_water_containers(inv: RefCounted, member: Node3D = null) -> Dictionary:
	ensure_items()
	if inv == null:
		return {"ok": false, "filled": 0}
	var skins_filled := 0
	var jugs_filled := 0

	# 1. Convert empty waterskins -> full waterskins
	var n_empty_skins := int(inv.call("count", "empty_waterskin"))
	if n_empty_skins > 0:
		inv.call("remove", "empty_waterskin", n_empty_skins)
		inv.call("add", "waterskin", n_empty_skins)
		skins_filled += n_empty_skins

	# 2. Top up carried waterskin draughts to full (6 / 6)
	var n_skins := int(inv.call("count", "waterskin"))
	if n_skins > 0 and member != null:
		var prev_d := int(member.get_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS))
		if prev_d < KCombatUses.SKIN_DRAUGHTS or skins_filled > 0:
			member.set_meta("skin_draughts", KCombatUses.SKIN_DRAUGHTS)
			if skins_filled == 0:
				skins_filled = n_skins
	elif n_skins > 0 and skins_filled == 0:
		skins_filled = n_skins

	# 3. Convert empty clay water jugs -> full 4 L water jugs
	var n_empty_jugs := int(inv.call("count", "empty_water_jug"))
	if n_empty_jugs > 0:
		inv.call("remove", "empty_water_jug", n_empty_jugs)
		inv.call("add", "water_jug", n_empty_jugs)
		jugs_filled += n_empty_jugs

	# 4. Quench thirst directly at the well!
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and sc.get("party_mode").get("combat") != null and member != null:
		var cb: Node = sc.get("party_mode").get("combat")
		var f: Dictionary = cb.call("fighter", member) if cb.has_method("fighter") else {}
		if not f.is_empty() and f.get("stats") != null:
			var st: Object = f["stats"]
			if "needs" in st and st.get("needs") is Dictionary:
				(st.get("needs") as Dictionary)["drink"] = maxf(0.0, float((st.get("needs") as Dictionary).get("drink", 0.0)) - 55.0)

	var parts: Array = []
	if skins_filled > 0:
		parts.append("%d waterskin(s) filled (%d/%d draughts)" % [skins_filled, KCombatUses.SKIN_DRAUGHTS, KCombatUses.SKIN_DRAUGHTS])
	if jugs_filled > 0:
		parts.append("%d clay water jug(s) filled (4 L)" % jugs_filled)
	var msg := ("Drew cold spring water from the well — " + ", ".join(parts) + ".") if not parts.is_empty() \
		else "Drank cold spring water at the well (carry an empty waterskin or clay jug to draw water)."
	_notify(msg)
	return {"ok": true, "skins_filled": skins_filled, "jugs_filled": jugs_filled, "msg": msg}


# ------------------------------------------------------------------------------------------------- 8. Interactive Chairs & Seats (`KSeats` + `KPartySeats` + Walk Sit)
func _interact_seat(entry_idx: int, member: Node3D) -> bool:
	var e: Dictionary = entries[entry_idx]
	var sid := str(e.get("seat_id", ""))
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and bool(sc.get("party_mode").call("active")):
		var pm: Node = sc.get("party_mode")
		var pt: Node3D = pm.get("party")
		if pt != null:
			sync_party_things(pt, pm.get("law"), pm, pt.call("leader").position if pt.call("leader") != null else Vector3.ZERO)
			if _party_seats_node != null and member != null:
				var p_sid := "p_" + str(entry_idx)
				if bool(_party_seats_node.call("seated", member)):
					_party_seats_node.call("stand", member)
					return true
				var purp := str(_party_seats_node.call("purpose_for", member, p_sid))
				if bool(_party_seats_node.call("sit", member, p_sid, purp)):
					_notify("%s sits on %s." % [str(member.get("who")), str(e["label"])])
					return true

	# Walk / First-Person Mode Seating
	if not _walk_seated.is_empty():
		return stand_from_walk_seat()
	if sc == null:
		return false
	var wk: Node3D = sc.get("walker")
	var cam: Camera3D = sc.get("cam")
	var seat_world := global_transform * (e["pos"] as Vector3)
	var stand_loc: Vector3 = city_seats.call("stand_spot", sid) if (city_seats != null and (city_seats.get("by_id") as Dictionary).has(sid)) else (e["floor_pos"] as Vector3)
	var seat_yaw_world := (global_transform.basis * Basis(Vector3.UP, float(e["yaw"]))).get_euler().y + PI
	_walk_seated = {
		"entry_idx": entry_idx,
		"stand_local": stand_loc,
		"seat_local": e["pos"] as Vector3,
		"yaw_world": seat_yaw_world,
	}
	if wk != null:
		wk.global_position = seat_world - Vector3(0.0, 0.35, 0.0)
	if cam != null:
		cam.global_position = seat_world + Vector3(0.0, 0.68, 0.0)
		sc.set("yaw", seat_yaw_world)
		sc.set("pitch", -0.06)
		cam.rotation = Vector3(-0.06, seat_yaw_world, 0.0)
	_notify("Sitting on %s — press [E] or move [WASD] to stand." % str(e["label"]))
	return true


func stand_from_walk_seat() -> bool:
	if _walk_seated.is_empty():
		return false
	var sc := _find_world_scene()
	var stand_world := global_transform * (_walk_seated["stand_local"] as Vector3)
	_walk_seated.clear()
	if sc != null:
		var wk: Node3D = sc.get("walker")
		var cam: Camera3D = sc.get("cam")
		if wk != null:
			wk.global_position = stand_world + Vector3(0.0, 0.05, 0.0)
		if cam != null:
			cam.global_position = stand_world + Vector3(0.0, 1.65, 0.0)
	_notify("Stood up.")
	return true


# ------------------------------------------------------------------------------------------------- 9. Interactive Beds & Timed Sleep Health Recovery
func _open_sleep_modal(entry_idx: int, member: Node3D) -> void:
	var e: Dictionary = entries[entry_idx]
	var lot_id := str(e.get("lot_id", ""))
	var role := str(e.get("role", "residential"))
	var sim := _find_sim()
	if role == "residential" and sim != null and lot_id != "":
		var hh := _household_for_lot(sim, lot_id)
		var cits: Array = sim.get("citizens")
		for ci_v: Variant in (hh.get("members", []) as Array):
			var ci := _cit_idx(ci_v)
			if ci >= 0 and ci < cits.size():
				var c: Dictionary = cits[ci]
				if str(c.get("place", "")) == lot_id and str(c.get("act", "")) != "SLEEP":
					_notify("This bed belongs to the %s household (someone is home! Visit an inn or wait till empty)." % str(hh.get("surname", "resident")))
					return

	_ensure_hud()
	_clear_modal_body()
	_pick_state.clear()
	var comfort := float(e.get("comfort", 1.0))
	_modal_title.text = "Rest & Recover — %s" % str(e["label"])
	_modal_sub.text = "Recovery Rate: %.0f%%  ·  Heals limb HP, blood loss, stamina & weariness over time" % [comfort * 100.0]

	var sc := _find_world_scene()
	var cur_hour := 12.0
	if sc != null and sc.get("sky") != null:
		cur_hour = float(sc.get("sky").get("hour"))
	var hrs_to_dawn := fposmod(6.5 - cur_hour, 24.0)
	if hrs_to_dawn < 1.0:
		hrs_to_dawn += 24.0

	var choices := [
		["Short Nap · 1 Hour (+12% Health & Vigor)", 1.0],
		["Half-Watch Rest · 4 Hours (+45% Health & Wounds Knit)", 4.0],
		["Full Night's Sleep · 8 Hours (Full Rest & Deep Recovery)", 8.0],
		["Sleep Until Dawn (%.1f Hours -> 06:30)" % hrs_to_dawn, snappedf(hrs_to_dawn, 0.5)],
	]
	for ch: Array in choices:
		var btn := Button.new()
		btn.text = str(ch[0])
		btn.custom_minimum_size = Vector2(0.0, 34.0)
		var h_val := float(ch[1])
		btn.pressed.connect(func() -> void:
			_start_timed_sleep(entry_idx, h_val, member))
		_modal_body.add_child(btn)

	var cancel_b := Button.new()
	cancel_b.text = "Cancel [Esc]"
	cancel_b.pressed.connect(_close_modal)
	_modal_body.add_child(cancel_b)
	_modal_panel.visible = true


func _start_timed_sleep(entry_idx: int, hours: float, member: Node3D) -> void:
	_ensure_hud()
	_clear_modal_body()
	var e: Dictionary = entries[entry_idx]
	_modal_title.text = "Sleeping in %s…" % str(e["label"])
	_modal_sub.text = "Resting %.1f hours — wounds knitting and strength returning" % hours

	var prog := ProgressBar.new()
	prog.max_value = maxf(0.5, hours)
	prog.value = 0.0
	prog.custom_minimum_size = Vector2(0.0, 18.0)
	_modal_body.add_child(prog)

	var lbl := Label.new()
	lbl.text = "Drifting off to sleep…"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_body.add_child(lbl)

	# Pose party leader on the bed while resting!
	if member != null and member.get("fig") is KCharFigure:
		var bed_world := global_transform * (e["floor_pos"] as Vector3)
		member.position = bed_world + Vector3(0.0, 0.42, 0.0)
		var fig := member.get("fig") as KCharFigure
		if fig.player.has_animation("sleep_toss"):
			fig.play("sleep_toss")

	_sleep_state = {
		"active": true,
		"entry_idx": entry_idx,
		"hours_total": hours,
		"hours_done": 0.0,
		"rate": maxf(1.5, hours / 1.8),    # Smooth ~1.8 second timed recovery sequence!
		"comfort": float(e.get("comfort", 1.0)),
		"member": member,
		"bar": prog,
		"lbl": lbl,
		"healed_hp": 0.0,
	}
	_modal_panel.visible = true


## Immediate or incremental bed sleep & health recovery (callable directly by tests with `immediate = true`!)
func sleep_in_bed(entry_idx: int, hours: float, member: Node3D = null, immediate := true) -> Dictionary:
	var e: Dictionary = entries[clampi(entry_idx, 0, entries.size() - 1)] if not entries.is_empty() else {"comfort": 1.0, "label": "Bed"}
	if not immediate and DisplayServer.get_name() != "headless":
		_start_timed_sleep(entry_idx, hours, member)
		return {"ok": true, "started": true, "hours": hours}
	var healed := _apply_sleep_chunk(hours, float(e.get("comfort", 1.0)), member)
	var msg := "Slept %.1f hrs in %s — +%.0f HP recovered, wounds tended & weariness cleared." % [hours, str(e.get("label", "Bed")), healed]
	_notify(msg)
	return {"ok": true, "hours": hours, "hp_recovered": healed, "msg": msg}


func _apply_sleep_chunk(dt_hours: float, comfort: float, member: Node3D = null) -> float:
	if dt_hours <= 0.0:
		return 0.0
	var sc := _find_world_scene()
	var total_healed := 0.0

	# 1. Advance Open-World Sky Clock (`sky.hour` & `sky.day`)
	if sc != null and sc.get("sky") != null:
		var sky: Object = sc.get("sky")
		var h_new := float(sky.get("hour")) + dt_hours
		var d_add := floorf(h_new / 24.0)
		sky.set("day", float(sky.get("day")) + d_add)
		sky.set("hour", fposmod(h_new, 24.0))
		if sky.has_method("_update"):
			sky.call("_update")

	# 2. Heal Party Combat Stats (limb HP, blood_pool, stamina, poise, wounds & SLEEP weariness)
	if sc != null and sc.get("party_mode") != null and sc.get("party_mode").get("combat") != null:
		var cb: Node = sc.get("party_mode").get("combat")
		cb.call("pass_hours", dt_hours, {"act": "SLEEP", "labour": 0.0, "fire": true})
		var by_m: Dictionary = cb.get("by_member")
		for m_v: Variant in by_m.keys():
			var f: Dictionary = by_m[m_v]
			if bool(f.get("dead", false)) or f.get("stats") == null:
				continue
			var st: Object = f["stats"]
			var limbs: Dictionary = st.get("limbs")
			for lk: String in limbs.keys():
				var limb: Dictionary = limbs[lk]
				var cur_hp := float(limb.get("hp", 0.0))
				var max_hp := float(limb.get("max_hp", cur_hp))
				if cur_hp > 0.0 and cur_hp < max_hp:
					var gain := minf(max_hp - cur_hp, dt_hours * 5.5 * comfort)
					limb["hp"] = cur_hp + gain
					total_healed += gain
			var bp := float(st.get("blood_pool"))
			var mbp := float(st.get("max_blood")) if "max_blood" in st else 100.0
			if bp < mbp:
				var bg := minf(mbp - bp, dt_hours * 6.0 * comfort)
				st.set("blood_pool", bp + bg)
				total_healed += bg * 0.5

	# 3. Also heal Walk-Mode Actor HP meta
	var target_m := member if member != null else _walk_dummy_member
	if target_m != null and target_m.has_meta("hp"):
		var whp := float(target_m.get_meta("hp"))
		var wmax := float(target_m.get_meta("max_hp", 100.0))
		var wgain := minf(wmax - whp, dt_hours * 7.5 * comfort)
		target_m.set_meta("hp", whp + wgain)
		total_healed = maxf(total_healed, wgain)

	return total_healed


# ------------------------------------------------------------------------------------------------- 10. Party Mode Mouse Click Streaming (`party.things` + `KPartySeats`)
func sync_party_things(party: Node3D, law: Node, pm_host: Node, focus_world: Vector3) -> void:
	if party == null or not is_inside_tree():
		return
	if _party_ref != party:
		_party_ref = party
		_party_streamed.clear()
		_party_seats_data = KSeats.new()
		_party_seats_node = KPartySeats.new()
		pm_host.add_child(_party_seats_node)
		_party_seats_node.call("setup", party, _party_seats_data)
		_party_seats_node.connect("said", Callable(pm_host, "say"))
		_install_party_hooks(party)

	if _party_last_sync_pos.distance_to(focus_world) < 6.0:
		return
	_party_last_sync_pos = focus_world

	var inv_xf := global_transform.affine_inverse()
	var foc_loc := inv_xf * focus_world
	var cell_r := ceili(PARTY_STREAM_R / CELL_M)
	var gx0 := floori(foc_loc.x / CELL_M)
	var gz0 := floori(foc_loc.z / CELL_M)
	var want := {}

	for dx in range(-cell_r, cell_r + 1):
		for dz in range(-cell_r, cell_r + 1):
			for idx_v: Variant in (_grid.get(Vector2i(gx0 + dx, gz0 + dz), []) as Array):
				var idx := int(idx_v)
				var ep: Vector3 = entries[idx]["pos"]
				if ep.distance_to(foc_loc) <= PARTY_STREAM_R:
					want[idx] = true

	var things: Dictionary = party.get("things")
	# Drop streamed entries now far behind the party
	for old_idx_v: Variant in _party_streamed.keys().duplicate():
		var old_idx := int(old_idx_v)
		if not want.has(old_idx):
			var tid := str(_party_streamed[old_idx])
			things.erase(tid)
			_party_streamed.erase(old_idx)

	# Stream nearby containers, safes, stoves, wells, seats & beds into `party.things`!
	for idx_k: int in want.keys():
		if _party_streamed.has(idx_k):
			continue
		var e: Dictionary = entries[idx_k]
		var wpos := global_transform * (e["pos"] as Vector3)
		var wfloor := global_transform * (e["floor_pos"] as Vector3)
		var wyaw := (global_transform.basis * Basis(Vector3.UP, float(e["yaw"]))).get_euler().y
		var tid := "rx_lw_%d" % idx_k
		var kind := str(e["kind"])

		if kind == "container":
			var c_inv := ensure_container_inventory(idx_k)
			things[tid] = {
				"id": tid, "kind": "store", "node": null, "pos": wfloor, "yaw": wyaw,
				"h": 0.75, "r": 0.55, "label": str(e["label"]), "inv": c_inv, "rx_idx": idx_k,
			}
			if law != null and str(e.get("role", "")) != "":
				law.call("own", tid, "xanadu")
		elif kind == "safe":
			things[tid] = {
				"id": tid, "kind": "rx_safe", "node": null, "pos": wfloor, "yaw": wyaw,
				"h": 0.65, "r": 0.50, "label": str(e["label"]), "rx_idx": idx_k,
			}
		elif kind == "hearth":
			things[tid] = {
				"id": tid, "kind": "rx_hearth", "node": null, "pos": wfloor, "yaw": wyaw,
				"h": 0.95, "r": 0.68, "label": str(e["label"]), "rx_idx": idx_k,
			}
		elif kind == "well":
			things[tid] = {
				"id": tid, "kind": "rx_well", "node": null, "pos": wfloor, "yaw": wyaw,
				"h": 1.1, "r": 0.92, "label": str(e["label"]), "rx_idx": idx_k,
			}
		elif kind == "bed":
			things[tid] = {
				"id": tid, "kind": "rx_bed", "node": null, "pos": wfloor, "yaw": wyaw,
				"h": 0.65, "r": 0.85, "label": str(e["label"]), "rx_idx": idx_k,
			}
		elif kind == "seat":
			var p_sid := "p_" + str(idx_k)
			var by_id_p: Dictionary = _party_seats_data.get("by_id")
			if not by_id_p.has(p_sid):
				var orig_s: Dictionary = (city_seats.get("by_id") as Dictionary).get(str(e["seat_id"]), {})
				var s_rec := {
					"id": p_sid, "piece": idx_k, "key": str(e["key"]), "room": str(e["lot_id"]),
					"at": wpos, "floor_y": wfloor.y, "h": float(orig_s.get("h", 0.44)),
					"yaw": wyaw, "backed": bool(orig_s.get("backed", false)),
					"table": str(orig_s.get("table", "")), "hearth": str(orig_s.get("hearth", "")), "by": "",
				}
				(_party_seats_data.get("seats") as Array).append(s_rec)
				by_id_p[p_sid] = s_rec
			else:
				(by_id_p[p_sid] as Dictionary)["at"] = wpos
				(by_id_p[p_sid] as Dictionary)["floor_y"] = wfloor.y
			things[tid] = {
				"id": tid, "kind": "seat", "node": null, "pos": wpos, "yaw": wyaw,
				"h": 0.0, "r": 0.30, "label": str(e["label"]).to_lower(), "seat": p_sid,
			}
			(_party_seats_node.get("thing_by_seat") as Dictionary)[p_sid] = tid

		_party_streamed[idx_k] = tid


func step_party_seats(dt: float) -> void:
	if _party_seats_node != null and is_instance_valid(_party_seats_node):
		_party_seats_node.call("step", dt)


func shift_party_origin(_d: Vector3) -> void:
	_party_last_sync_pos = Vector3(INF, INF, INF)
	if _party_ref != null and is_instance_valid(_party_ref):
		var things: Dictionary = _party_ref.get("things")
		for tid_v: Variant in _party_streamed.values():
			things.erase(str(tid_v))
	_party_streamed.clear()
	if _party_seats_data != null:
		(_party_seats_data.get("seats") as Array).clear()
		(_party_seats_data.get("by_id") as Dictionary).clear()


func _install_party_hooks(party: Node3D) -> void:
	var hooks: Dictionary = party.get("kind_hooks")
	for hk: Array in [
		["rx_safe", "Unlock / Open"],
		["rx_hearth", "Cook at"],
		["rx_well", "Draw water & fill containers at"],
		["rx_bed", "Sleep & recover in"],
	]:
		var k_nm := str(hk[0])
		var verb := str(hk[1])
		hooks[k_nm] = {
			"text": func(id: String, _who: Array) -> String:
				var t: Dictionary = (party.get("things") as Dictionary).get(id, {})
				return "%s %s" % [verb, str(t.get("label", ""))],
			"order": func(id: String, who: Array, _haul: bool) -> Dictionary:
				if who.is_empty():
					return {"ok": false, "why": "No one is selected."}
				var t: Dictionary = (party.get("things") as Dictionary).get(id, {})
				var m: Node3D = who[0]
				var goal: Vector3 = t["pos"]
				var dir := (m.position - goal)
				dir.y = 0.0
				var spot := goal + (dir.normalized() if dir.length() > 0.1 else Vector3.BACK) * 0.95
				var route: Array = party.call("_route", m.call("feet"), spot)
				m.call("go_to", route, {"do": "hook", "id": id, "yaw": atan2(goal.x - spot.x, goal.z - spot.z)})
				return {"ok": true, "why": ""},
			"arrive": func(m: Node3D, id: String) -> void:
				var t: Dictionary = (party.get("things") as Dictionary).get(id, {})
				if t.has("rx_idx"):
					activate_entry(int(t["rx_idx"]), m),
		}


# ------------------------------------------------------------------------------------------------- 11. Frame Loop & Modal HUD
func _process(delta: float) -> void:
	# 1. Stand up from walk seat on movement input
	if not _walk_seated.is_empty():
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_SPACE):
			stand_from_walk_seat()

	# 2. Step active Lockpicking UI (`KLock.Pick`)
	if not _pick_state.is_empty() and _modal_panel != null and _modal_panel.visible:
		if Input.is_key_pressed(KEY_ESCAPE):
			_close_modal()
			return
		var slider: HSlider = _pick_state["slider"]
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			slider.value = clampf(slider.value - 75.0 * delta, -90.0, 90.0)
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			slider.value = clampf(slider.value + 75.0 * delta, -90.0, 90.0)
		var turn_btn: Button = _pick_state["turn_btn"]
		var turning := turn_btn.button_pressed or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and turn_btn.is_hovered() or Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W)
		var picker: KLock.Pick = _pick_state["pick"]
		var res := picker.step(float(slider.value), turning, delta)
		(_pick_state["bar_prog"] as ProgressBar).value = picker.progress
		(_pick_state["bar_stress"] as ProgressBar).value = picker.stress
		var st_lbl: Label = _pick_state["status_lbl"]
		if res == "open":
			var e_idx := int(_pick_state["entry_idx"])
			var p_inv: RefCounted = _pick_state["inv"]
			var p_mem: Node3D = _pick_state["member"]
			_close_modal()
			_notify("Click! You picked the warded lock on %s!" % str(entries[e_idx]["label"]))
			_open_container_ui(e_idx, p_inv, p_mem)
			return
		elif res == "broke":
			var p_inv2: RefCounted = _pick_state["inv"]
			p_inv2.call("remove", KLock.PICK_ITEM, 1)
			var left := int(p_inv2.call("count", KLock.PICK_ITEM))
			st_lbl.text = "Snap! A lockpick broke (%d left)." % left
			if left <= 0:
				_notify("Your last lockpick snapped in the strongbox!")
				_close_modal()
				return
		elif turning and res == "stuck":
			st_lbl.text = "Binding! Ease off and adjust the pick angle before it snaps…"

	# 3. Step active Timed Sleep & Health Recovery
	if bool(_sleep_state.get("active", false)):
		if Input.is_key_pressed(KEY_ESCAPE):
			_finish_timed_sleep()
			return
		var step_h := minf(float(_sleep_state["rate"]) * delta, float(_sleep_state["hours_total"]) - float(_sleep_state["hours_done"]))
		_sleep_state["hours_done"] = float(_sleep_state["hours_done"]) + step_h
		_sleep_state["healed_hp"] = float(_sleep_state["healed_hp"]) + _apply_sleep_chunk(step_h, float(_sleep_state["comfort"]), _sleep_state.get("member"))
		(_sleep_state["bar"] as ProgressBar).value = float(_sleep_state["hours_done"])
		(_sleep_state["lbl"] as Label).text = "Slept %.1f / %.1f hrs  ·  +%.0f HP recovered" % [
			float(_sleep_state["hours_done"]), float(_sleep_state["hours_total"]), float(_sleep_state["healed_hp"])
		]
		if float(_sleep_state["hours_done"]) >= float(_sleep_state["hours_total"]) - 0.01:
			_finish_timed_sleep()
		return

	# 4. Live `[E]` HUD prompt update
	_prompt_tick += delta
	if _prompt_tick < 0.14:
		return
	_prompt_tick = 0.0
	var vp := get_viewport()
	if vp == null:
		return
	var cam := vp.get_camera_3d()
	if cam == null:
		return
	if _modal_panel != null and _modal_panel.visible:
		if _prompt_panel != null:
			_prompt_panel.visible = false
		return
	if not _walk_seated.is_empty():
		_ensure_hud()
		_prompt_lbl.text = "[E] Stand Up"
		_prompt_panel.visible = true
		return
	var eye := cam.global_position
	var sc := _find_world_scene()
	if sc != null and sc.get("party_mode") != null and bool(sc.get("party_mode").call("active")):
		var pt: Node = sc.get("party_mode").get("party")
		if pt != null and pt.call("leader") != null:
			eye = (pt.call("leader") as Node3D).global_position + Vector3(0.0, 1.45, 0.0)
	var hit := find_nearest_entry(eye, -cam.global_transform.basis.z, REACH_M)
	if hit.is_empty():
		if _prompt_panel != null:
			_prompt_panel.visible = false
		return
	_ensure_hud()
	_prompt_lbl.text = prompt_for_entry(hit)
	_prompt_panel.visible = true


func _finish_timed_sleep() -> void:
	var hrs := float(_sleep_state.get("hours_done", 0.0))
	var hp := float(_sleep_state.get("healed_hp", 0.0))
	var m: Node3D = _sleep_state.get("member")
	if m != null and is_instance_valid(m) and m.get("fig") is KCharFigure:
		(m.get("fig") as KCharFigure).play("idle")
	_sleep_state.clear()
	_close_modal()
	_notify("Awoke refreshed after %.1f hours — +%.0f HP & vigor restored." % [hrs, hp])


func _notify(msg: String) -> void:
	if msg == "":
		return
	var sc := _find_world_scene()
	if sc != null:
		if sc.get("party_mode") != null and bool(sc.get("party_mode").call("active")) and sc.get("party_mode").has_method("say"):
			sc.get("party_mode").call("say", msg)
			return
		if sc.has_method("show_toast"):
			sc.call("show_toast", msg)
			return
	print(msg)


func _close_modal() -> void:
	_pick_state.clear()
	if _modal_panel != null:
		_modal_panel.visible = false


func _clear_modal_body() -> void:
	if _modal_body == null:
		return
	for c: Node in _modal_body.get_children():
		_modal_body.remove_child(c)
		c.queue_free()


func _ensure_hud() -> void:
	if _hud != null:
		return
	_hud = CanvasLayer.new()
	_hud.name = "RxLivingHud"
	_hud.layer = 19
	add_child(_hud)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 1.0
	_prompt_panel.anchor_bottom = 1.0
	_prompt_panel.offset_left = -220.0
	_prompt_panel.offset_right = 220.0
	_prompt_panel.offset_top = -116.0
	_prompt_panel.offset_bottom = -82.0
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.visible = false
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.09, 0.08, 0.06, 0.88)
	ps.border_color = Color(0.84, 0.68, 0.28, 0.90)
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(6)
	ps.set_content_margin_all(7)
	_prompt_panel.add_theme_stylebox_override("panel", ps)
	_prompt_lbl = Label.new()
	_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_lbl.add_theme_color_override("font_color", Color(0.96, 0.90, 0.72))
	_prompt_lbl.add_theme_font_size_override("font_size", 13)
	_prompt_panel.add_child(_prompt_lbl)
	_hud.add_child(_prompt_panel)

	_modal_panel = PanelContainer.new()
	_modal_panel.anchor_left = 0.5
	_modal_panel.anchor_right = 0.5
	_modal_panel.anchor_top = 0.5
	_modal_panel.anchor_bottom = 0.5
	_modal_panel.offset_left = -270.0
	_modal_panel.offset_right = 270.0
	_modal_panel.offset_top = -175.0
	_modal_panel.offset_bottom = 175.0
	_modal_panel.visible = false
	var ms := StyleBoxFlat.new()
	ms.bg_color = Color(0.10, 0.08, 0.06, 0.96)
	ms.border_color = Color(0.86, 0.68, 0.28, 0.95)
	ms.set_border_width_all(2)
	ms.set_corner_radius_all(8)
	ms.set_content_margin_all(16)
	_modal_panel.add_theme_stylebox_override("panel", ms)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	_modal_title = Label.new()
	_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_title.add_theme_color_override("font_color", Color(0.98, 0.84, 0.42))
	_modal_title.add_theme_font_size_override("font_size", 17)
	outer.add_child(_modal_title)

	_modal_sub = Label.new()
	_modal_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_modal_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_sub.add_theme_color_override("font_color", Color(0.62, 0.86, 0.84))
	_modal_sub.add_theme_font_size_override("font_size", 12)
	outer.add_child(_modal_sub)

	_modal_body = VBoxContainer.new()
	_modal_body.add_theme_constant_override("separation", 8)
	outer.add_child(_modal_body)

	_modal_panel.add_child(outer)
	_hud.add_child(_modal_panel)
