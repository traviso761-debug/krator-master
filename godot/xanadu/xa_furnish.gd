extends RefCounted
## The Xanadu sphere's furnishing pass: the ground floor of every Xanadu kit house, shop, works and citadel building,
## the open halls `XaInteriorBuilder` builds, and the street furniture of a town's square, as plain records
## ({key, x, y, z, ry, room, use}) drawn from the catalog (`kits/catalog/krator-master-furniture-xanadu.js`).
##
## The plan is data: `plan_lot(L)` is pure and cached by the lot's id, so the sim (`er_sim_layer._register_places`)
## takes its sleepers' beds from the same records the drawing lays (no sleeper off a drawn bed). Rooms are laid by
## `EsInteriors.plan_room` (fractions of a box, each piece slid clear of the ones before it, of the doors' swing and of the
## box's edges, or dropped and counted). A hollow kit building (`XaRooms.walkable`: the Xanadu and Qiblai packs drawn round
## their interior set items' rooms, 2026-12-05) is furnished room by room on every storey, each room by its kind (KINDS);
## any other by its ROOMS table on the ground floor of the kit piece's `lighting.interiorBox`. A kit key in COMPOSED (the
## teahouse, 2026-12-16) is composed instead: groups in metres round host pieces, a layout seeded by the lot's id, set
## pieces on table tops and lanterns from the ceiling (records with `layer`), and its lamps (`plan_lot(L)["lamps"]`). Other
## kinds place no ceiling or table-top pieces yet.
##
## Pieces load from the Xanadu subset pack (`tools/vehicles_pack.py --export-glb catalog-props --only
## <XaFurnish.catalog_keys()> --out godot/data/xanadu/props`), else the full catalog pack.

const EsInteriors := preload("res://esper/es_interiors.gd")
const KRand := preload("res://tests/rand/krand.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const COL := "catalog-props"
## a MultiMesh a piece a CELL_M cell (perf pass 2026-12-11: 40 m cells made 22,000 furniture MultiMeshes in Erehwon City alone;
## draw() widens each one's visibility range by the cell's half-diagonal, so a piece at the eye still stands)
const CELL_M := 96.0
const PACK_DIR := "res://data/xanadu/props"
const KIT_DIRS := ["res://data/xanadu-lake/kits", "res://data/erewhon/kits", "res://data/xanadu/kits", "res://data/kits", "res://data/lightwall/kits"]
static var _cache_mutex := Mutex.new()
static var _shared_loader: KratorVehiclesLoader = null
## the pack's glowing surfaces dimmed by day (the owner, 2026-12-17: the lanterns glared at noon)
const XaGlowDimmer := preload("res://xanadu/xa_glow_dimmer.gd")
static var _furn_shape_cache: Dictionary = {}

# ------------------------------------------------------------------------------------------------ beds
## the bed a room class sleeps in, and how many sleepers it holds (the trade bunk is a double bunk)
const BEDS := {
	"poor": ["xanadu_court_pallet", 2],   # a family shares its bedding (a parent and a child a pallet)
	"mid": ["xanadu_common_bed", 2],
	"rich": ["xanadu_court_bed", 2],
	"bunk": ["xanadu_trade_bunk", 2],
	"cot": ["xanadu_common_dream_cot", 1],
}
## where the beds go, in order: [frac_u, frac_v, quarter_turns] (heads to the back wall, then along the side walls)
## floor coverings: laid under the room's tables and seats (planned apart, never blocking them), walked on, no collider
const RUGS := ["xanadu_common_rug", "xanadu_court_carpet"]
const BED_SLOTS := [[0.0, 0.0, 0], [1.0, 0.0, 0], [0.0, 0.55, 1], [1.0, 0.55, 3], [0.33, 0.0, 0], [0.67, 0.0, 0],
	[0.0, 1.0, 1], [1.0, 1.0, 3]]

# ------------------------------------------------------------------------------------------------ room tables
# rows [key, frac_u, frac_v, quarter_turns]: u along the piece's x, v from its back wall (0) to its front (1);
# q 0 faces the front, 1 faces +x (on the left wall), 3 faces -x (on the right wall)
const POOR_ROOM := [
	["xanadu_common_hearth", 0.5, 0.0, 0],
	["xanadu_common_rug", 0.5, 0.55, 0],
	["xanadu_common_low_table", 0.5, 0.55, 0],
	["xanadu_common_stool", 0.3, 0.6, 1],
	["xanadu_common_chest", 1.0, 0.35, 3],
	["xanadu_common_tool_rack", 0.0, 0.35, 1],
	["xanadu_common_store", 1.0, 0.8, 3],
]
const MID_ROOM := [
	["xanadu_common_hearth", 0.5, 0.0, 0],
	["xanadu_common_rug", 0.5, 0.5, 0],
	["xanadu_common_table", 0.5, 0.55, 0],
	["xanadu_common_chair", 0.3, 0.55, 1],
	["xanadu_common_chair", 0.7, 0.55, 3],
	["xanadu_common_wall_shelves", 0.0, 0.3, 1],
	["xanadu_common_chest", 1.0, 0.3, 3],
	["xanadu_common_prayer_wheels", 0.0, 0.75, 1],
	["xanadu_common_lamp", 1.0, 0.7, 3],
	["xanadu_common_store", 1.0, 0.95, 3],
]
const RICH_ROOM := [
	["xanadu_court_hearth", 0.5, 0.0, 0],
	["xanadu_court_carpet", 0.5, 0.5, 0],
	["xanadu_court_divan", 0.5, 0.25, 0],
	["xanadu_court_low_table", 0.5, 0.5, 0],
	["xanadu_court_floor_cushions", 0.3, 0.6, 1],
	["xanadu_court_floor_cushions", 0.7, 0.6, 3],
	["xanadu_court_cabinet", 0.0, 0.3, 1],
	["xanadu_court_bookcase", 1.0, 0.3, 3],
	["xanadu_court_lamp", 0.15, 0.85, 0],
	["xanadu_court_lamp", 0.85, 0.85, 0],
	["xanadu_court_dowry_chest", 0.0, 0.7, 1],
	["xanadu_court_screen", 1.0, 0.7, 3],
	["xanadu_court_birdcage", 0.85, 0.15, 0],
]
const SHOP_ROOM := [
	["xanadu_common_counter", 0.5, 0.7, 2],
	["xanadu_trade_display", 0.2, 0.3, 0],
	["xanadu_common_wall_shelves", 0.5, 0.0, 0],
	["xanadu_trade_barrel", 0.85, 0.0, 0],
	["xanadu_works_weigh_scale", 0.85, 0.45, 3],
	["xanadu_common_stool", 0.5, 0.45, 0],
	["xanadu_common_chest", 0.0, 0.6, 1],
]
const SMITHY_ROOM := [
	["xanadu_trade_forge", 0.5, 0.0, 0],
	["xanadu_trade_anvil", 0.5, 0.45, 0],
	["xanadu_trade_trough", 0.15, 0.4, 1],
	["xanadu_trade_grindstone", 0.85, 0.5, 3],
	["xanadu_trade_weapon_rack", 1.0, 0.15, 3],
	["xanadu_common_tool_rack", 0.0, 0.8, 1],
]
const TEAHOUSE_ROOM := [
	["xanadu_common_tea_copper", 0.5, 0.0, 0],
	["xanadu_common_cup_table", 0.5, 0.35, 0],
	["xanadu_court_floor_cushions", 0.2, 0.6, 1],
	["xanadu_court_floor_cushions", 0.8, 0.6, 3],
	["xanadu_caravan_folding_tea_table", 0.5, 0.7, 0],
	["xanadu_court_floor_cushions", 0.5, 0.9, 2],
	["xanadu_common_wall_shelves", 0.0, 0.2, 1],
	["xanadu_common_lamp", 1.0, 0.2, 3],
]

# ------------------------------------------------------------------------------------------------ composed rooms
## A composed room (the asset-pack study's job B, 2026-12-16; ideas 20-22, 25, 26): pieces come in groups set out in
## metres round a host piece, round one focus on the line of sight from the door, the walking line from the door to the
## focus kept clear, and what the kit piece itself stands on its floor (KIT_TAKEN: the teahouse's six seating daises with
## their mats, and its columns) kept clear too: the kit's daises are hosts, dressed in place (their tables, tea and lanterns).
## The lot's id seeds the layout, its mirror, which dais takes which table and a few degrees of turn on the loose pieces,
## so two teahouses side by side differ. Its lamps light it (LAMPS: the lamp pool).
## A layout: {aisle: half width of the walking line, rows, groups, on}. Metres in the room's frame: u across from the
## room's middle line (+ toward +x), v in from its back wall (0 the back, past the room's depth clamps to the front); a
## piece is clamped into the room by its half size, so u or v beyond the walls lands it flush.
##   row:   [key, u, v, q]                       a floor piece (the first row is the room's focus)
##   group: [group name, u, v, q]                TEA_GROUPS: a host, its companions at [du, dv] metres in the host's frame
##                                               (+dv toward the host's front), its rug, the set on its top, its lantern
##   on:    [key or [keys], u, v, q, y, layer]   a piece on the kit's own geometry (a dais top) or hung (y "ceiling"): no
##                                               floor test; a list of keys is a choice by the lot's seed ("" none)
## the kit's six seating bays (kits/xanadu xa_teahouse, measured by tests/xa_teahouse_kit_probe.gd): each a dark low table,
## its top 0.35 m over the floor, a tall vessel in its middle and a cushion at each end. The seed lays a tea service on
## the table beside the vessel (on the aisle side, turned along the table) or leaves it bare, and hangs a lantern over most.
const TEA_DAIS_TOP := 0.35
const TEA_DAISES := [
	[["xaset_tea_service", "xaset_tea_service", ""], -3.165, 2.0, 1, TEA_DAIS_TOP, "surface"],
	[["xaset_tea_service", ""], -3.165, 5.125, 1, TEA_DAIS_TOP, "surface"],
	[["xaset_tea_service", "xaset_tea_service", ""], -3.165, 8.5, 1, TEA_DAIS_TOP, "surface"],
	[["xaset_tea_service", "xaset_tea_service", ""], 3.165, 2.0, 3, TEA_DAIS_TOP, "surface"],
	[["xaset_tea_service", ""], 3.165, 5.125, 3, TEA_DAIS_TOP, "surface"],
	[["xaset_tea_service", "xaset_tea_service", ""], 3.165, 8.5, 3, TEA_DAIS_TOP, "surface"],
	[["xaset_lantern_cluster"], -3.615, 2.0, 0, "ceiling", "ceiling"],
	[["xaset_lantern_cluster", "xaset_lantern_cluster", ""], -3.615, 5.125, 0, "ceiling", "ceiling"],
	[["xaset_lantern_cluster"], -3.615, 8.5, 0, "ceiling", "ceiling"],
	[["xaset_lantern_cluster"], 3.615, 2.0, 0, "ceiling", "ceiling"],
	[["xaset_lantern_cluster", "xaset_lantern_cluster", ""], 3.615, 5.125, 0, "ceiling", "ceiling"],
	[["xaset_lantern_cluster"], 3.615, 8.5, 0, "ceiling", "ceiling"],
]
const TEAHOUSE_LAYOUTS := [
	{"name": "counter left", "aisle": 0.85, "rows": [
		["xanadu_common_tea_copper", 0.0, 0.0, 0],
		["xanadu_court_lamp", -1.2, 0.25, 0], ["xanadu_court_lamp", 1.2, 0.25, 0],
		["xanadu_common_wall_shelves", -4.3, 0.0, 0], ["xanadu_common_wall_shelves", 4.3, 0.0, 0],
		["xanadu_common_cup_table", -1.4, 2.4, 1],
		["xanadu_court_lamp", -9.0, 3.6, 1], ["xanadu_court_lamp", 9.0, 6.75, 3],
		["xanadu_common_keeper_lamp", 9.0, 3.6, 3], ["xanadu_common_keeper_lamp", -9.0, 6.75, 1],
	], "groups": [["strip", 1.4, 7.4, 1], ["strip", -1.4, 7.6, 1]], "on": TEA_DAISES},
	{"name": "counter right", "aisle": 0.85, "rows": [
		["xanadu_common_tea_copper", 0.0, 0.0, 0],
		["xanadu_common_keeper_lamp", -1.1, 0.2, 0], ["xanadu_common_keeper_lamp", 1.1, 0.2, 0],
		["xanadu_common_wall_shelves", -4.3, 0.0, 0], ["xanadu_court_censer", 4.3, 0.3, 0],
		["xanadu_common_cup_table", 1.4, 2.4, 3],
		["xanadu_court_lamp", -9.0, 6.75, 1], ["xanadu_court_lamp", 9.0, 6.75, 3],
		["xanadu_common_wall_shelves", -9.0, 3.6, 1],
	], "groups": [["strip", -1.4, 4.4, 1], ["strip", 1.4, 7.8, 3]], "on": TEA_DAISES},
]
## the groups: host, its companions [key, du, dv, q, loose], the rug [key, q, du, dv] (or none), the set laid on the host's
## top, the lantern hung over it
const TEA_GROUPS := {
	# in the middle strip between the walking line and a dais: the catalog's folding tea table (laid with its own tea
	# things), a stool at each end
	"strip": {"host": "xanadu_caravan_folding_tea_table", "hang": "xaset_lantern_cluster",
		"with": [["xanadu_common_stool", -0.82, 0.0, 1, true], ["xanadu_common_stool", 0.82, 0.0, 3, true]]},
}
## what a kit piece itself stands on its floor (its daises with their mats, its columns), measured from its drawn mesh by
## tests/xa_teahouse_kit_probe.gd (which checks every measured cell lies in one): [u0, v0, u1, v1] in the piece's frame
const KIT_TAKEN := {"xa_teahouse": [
	[-5.24, -3.99, -1.99, -2.49], [-5.24, -0.74, -1.99, 0.51], [-5.24, 2.51, -1.99, 4.01],
	[1.99, -3.99, 5.26, -2.49], [1.99, -0.74, 5.26, 0.51], [1.99, 2.51, 5.26, 4.01],
	[-3.24, -5.24, -2.74, -4.74], [2.76, -5.24, 3.26, -4.74], [-3.24, 4.76, -2.74, 5.26], [2.76, 4.76, 3.26, 5.26],
]}
## the kit keys whose rooms are composed (XA_COMPOSED=0 in the environment lays them by their ROOMS table, as before: the
## comparison shots)
const COMPOSED := {"xa_teahouse": TEAHOUSE_LAYOUTS}
## a loose piece's turn: LOOSE_TURN degrees at most each way, by the lot's seed (wall pieces, tables and beds stay square)
const LOOSE_TURN := 12.0

## set pieces: each one mesh, made at load from the catalog's own pieces (one record buys the whole set, and its parts never
## float apart). [key, x, y, z, ry degrees, scale] in the set's frame; w, d, h its footprint (the host's) and height.
const SETS := {
	"xaset_laid_table": {"w": 1.0, "d": 0.73, "h": 0.74, "parts": [
		["xanadu_common_low_table", 0.0, 0.0, 0.0, 0.0, 1.0],
		["generic_tea_set", -0.12, 0.435, 0.02, 8.0, 1.0],
		["xanadu_court_bowl", 0.28, 0.435, -0.12, 0.0, 0.8],
		["xanadu_common_bowl", 0.3, 0.435, 0.18, 30.0, 0.55],
		["xanadu_common_candle", -0.4, 0.435, -0.24, 0.0, 1.0]]},
	"xaset_tea_service": {"w": 0.8, "d": 0.4, "h": 0.32, "parts": [
		["generic_tea_set", 0.0, 0.0, 0.0, 0.0, 1.0],
		["generic_poor_jug", -0.3, 0.0, 0.04, 20.0, 0.9],
		["xanadu_common_bowl", 0.3, 0.0, 0.02, 0.0, 0.7]]},
	# three lanterns at three drops from one ceiling hook
	# three small lanterns at staggered drops (0.6 to 0.48 of the catalog's 0.85 m lantern, so they read as lanterns
	# over a table and not as cabinets at eye level)
	# Job C's street: a tea table and its two stools as one piece, and a post's lantern (the catalog's 0.85 m lantern at half)
	"xaset_street_tea": {"w": 2.2, "d": 0.7, "h": 0.57, "parts": [
		["xanadu_caravan_folding_tea_table", 0.0, 0.0, 0.0, 0.0, 1.0],
		["xanadu_common_stool", -0.82, 0.0, 0.0, 0.0, 1.0],
		["xanadu_common_stool", 0.82, 0.0, 0.0, 0.0, 1.0]]},
	"xaset_post_lantern": {"w": 0.24, "d": 0.24, "h": 0.43, "parts": [
		["xanadu_common_hanging", 0.0, 0.0, 0.0, 0.0, 0.5]]},
	"xaset_lantern_cluster": {"w": 0.6, "d": 0.6, "h": 0.78, "parts": [
		["xanadu_common_hanging", 0.0, 0.27, 0.0, 0.0, 0.6],
		["xanadu_common_hanging", 0.2, 0.1, 0.12, 40.0, 0.5],
		["xanadu_common_hanging", -0.2, 0.0, -0.11, 75.0, 0.55]]},
	"xaset_double_lantern": {"w": 0.46, "d": 0.46, "h": 0.66, "parts": [
		["xanadu_common_hanging", -0.12, 0.14, 0.04, 15.0, 0.55],
		["xanadu_common_hanging", 0.13, 0.0, -0.05, 65.0, 0.48]]},
	"xaset_meal_poor": {"w": 0.58, "d": 0.36, "h": 0.26, "parts": [
		["generic_poor_jug", -0.16, 0.0, 0.02, 22.0, 0.85],
		["xanadu_common_bowl", 0.14, 0.0, -0.03, 0.0, 0.75],
		["xanadu_common_bowl", 0.02, 0.0, 0.08, 40.0, 0.55]]},
	"xaset_meal_mid": {"w": 0.68, "d": 0.42, "h": 0.30, "parts": [
		["generic_tea_set", -0.10, 0.0, 0.0, 12.0, 0.92],
		["xanadu_common_bowl", 0.20, 0.0, -0.06, 0.0, 0.72],
		["xanadu_common_candle", -0.24, 0.0, -0.10, 0.0, 0.95]]},
	"xaset_meal_rich": {"w": 0.76, "d": 0.44, "h": 0.34, "parts": [
		["generic_tea_set", -0.12, 0.0, 0.02, 8.0, 1.0],
		["xanadu_court_bowl", 0.22, 0.0, -0.06, 0.0, 0.78],
		["xanadu_common_bowl", 0.20, 0.0, 0.12, 30.0, 0.55],
		["xanadu_common_candle", -0.28, 0.0, -0.12, 0.0, 1.0]]},
	"xaset_laid_table_top": {"w": 0.72, "d": 0.42, "h": 0.32, "parts": [
		["xanadu_court_bowl", -0.16, 0.0, 0.0, 0.0, 0.82],
		["xanadu_court_bowl", 0.16, 0.0, 0.04, 25.0, 0.68],
		["xanadu_common_candle", 0.0, 0.0, -0.12, 0.0, 1.0]]},
	"xaset_scribe_kit": {"w": 0.62, "d": 0.36, "h": 0.28, "parts": [
		["xanadu_common_candle", -0.20, 0.0, -0.06, 0.0, 1.0],
		["xanadu_common_bowl", 0.14, 0.0, 0.02, 15.0, 0.52],
		["generic_poor_jug", 0.22, 0.0, -0.06, 35.0, 0.65]]},
	"xaset_assay_kit": {"w": 0.64, "d": 0.36, "h": 0.28, "parts": [
		["xanadu_court_bowl", -0.16, 0.0, 0.02, 0.0, 0.62],
		["xanadu_common_bowl", 0.14, 0.0, 0.02, 20.0, 0.58],
		["xanadu_common_candle", 0.24, 0.0, -0.08, 0.0, 0.95]]},
	"xaset_spice_jars": {"w": 0.66, "d": 0.36, "h": 0.28, "parts": [
		["generic_poor_jug", -0.20, 0.0, -0.02, 10.0, 0.82],
		["generic_poor_jug", -0.02, 0.0, 0.04, 55.0, 0.72],
		["xanadu_court_bowl", 0.18, 0.0, 0.0, 0.0, 0.68]]},
	"xaset_tavern_jugs": {"w": 0.68, "d": 0.40, "h": 0.30, "parts": [
		["generic_poor_jug", -0.18, 0.0, 0.02, 14.0, 0.95],
		["generic_poor_jug", 0.04, 0.0, -0.05, 70.0, 0.82],
		["xanadu_common_bowl", 0.22, 0.0, 0.05, 0.0, 0.65]]},
	"xaset_baker_bowls": {"w": 0.64, "d": 0.38, "h": 0.26, "parts": [
		["xanadu_common_bowl", -0.18, 0.0, 0.0, 0.0, 0.82],
		["xanadu_common_bowl", 0.06, 0.0, 0.04, 25.0, 0.74],
		["generic_poor_jug", 0.22, 0.0, -0.04, 15.0, 0.75]]},
	"xaset_shrine_lamps": {"w": 0.62, "d": 0.34, "h": 0.28, "parts": [
		["xanadu_common_candle", -0.20, 0.0, 0.0, 0.0, 1.0],
		["xanadu_court_bowl", 0.0, 0.0, 0.02, 0.0, 0.66],
		["xanadu_common_candle", 0.20, 0.0, 0.0, 0.0, 1.0]]},
}
## the lamps a piece carries: [flame height over its base m, strength, colour, reach m, lit hours [on, off] (0 always:
## Atmos.glow_lit; -1 dim by day, full at night), forward offset m]
const LAMPS := {
	# toned down 2026-12-17 (the owner, on the first night shots: too orange): about half the first strengths, and the
	# colours an oil flame's warm white. The pool linearises a lamp's hex (KData.colour(c, true)) and Godot's light_color
	# linearises again, so a hex here is the flame's colour taken back through sRGB once more: #ffeacb lights as (1, .82, .6).
	# The lanterns light from dusk to dawn only (the owner, 2026-12-17, at 3 pm: "a little bright considering it's daytime"):
	# their light sits inside them, and even a quarter of it by day turned the panes white. (Atmos.lit counts the morning
	# on the next day's clock: 30.5 is 06:30)
	"xaset_lantern_cluster": [0.35, 0.4, "#ffeacb", 6.5, [18.0, 30.5], 0.0],
	"xaset_laid_table": [0.76, 0.15, "#ffeacb", 3.0, [0.0, 0.0], 0.0],
	"xanadu_common_tea_copper": [0.4, 0.3, "#ffdab3", 4.5, [0.0, 0.0], 0.72],
	"xanadu_court_lamp": [1.68, 0.35, "#ffeacb", 6.0, [18.0, 30.5], 0.0],
	"xanadu_common_lamp": [1.48, 0.3, "#ffeacb", 6.0, [18.0, 30.5], 0.0],
	"xanadu_common_keeper_lamp": [0.3, 0.2, "#ffeacb", 3.5, [0.0, 0.0], 0.0],
	"xanadu_court_censer": [1.3, 0.15, "#ffddbc", 3.0, [0.0, 0.0], 0.0],
}
const TEMPLE_ROOM := [
	["xanadu_court_altar", 0.5, 0.0, 0],
	["xanadu_common_butter_lamp_rack", 0.15, 0.0, 0],
	["xanadu_common_butter_lamp_rack", 0.85, 0.0, 0],
	["xanadu_common_meditation_cushion", 0.5, 0.45, 0],
	["xanadu_common_meditation_cushion", 0.5, 0.7, 0],
	["xanadu_common_prayer_wheels", 0.0, 0.5, 1],
	["xanadu_common_prayer_wheels", 1.0, 0.5, 3],
	["xanadu_court_censer", 0.3, 0.2, 0],
	["xanadu_court_censer", 0.7, 0.2, 0],
	["xanadu_court_statue", 0.0, 0.15, 1],
]
const BATH_ROOM := [
	["xanadu_court_hammam_slab", 0.5, 0.45, 0],
	["xanadu_court_kurna", 0.0, 0.3, 1],
	["xanadu_court_kurna", 1.0, 0.3, 3],
	["xanadu_court_towel_rack", 0.5, 0.0, 0],
	["xanadu_common_bath_basin", 0.15, 0.85, 0],
	["xanadu_common_bench", 0.85, 0.85, 3],
]
const SERAI_GEAR := [
	["xanadu_caravan_silk_bale_rack", 0.0, 0.45, 1],
	["xanadu_caravan_brazier_chuba_chest", 1.0, 0.45, 3],
	["xanadu_trade_hayrack", 0.0, 0.75, 1],
	["xanadu_trade_trough", 1.0, 0.75, 3],
	["xanadu_caravan_folding_tea_table", 0.5, 0.6, 0],
	["xanadu_trade_barrel", 0.5, 0.0, 0],
]
const WAREHOUSE_ROOM := [
	["xanadu_trade_barrel", 0.2, 0.0, 0],
	["xanadu_trade_barrel", 0.8, 0.0, 0],
	["xanadu_caravan_silk_bale_rack", 0.0, 0.4, 1],
	["xanadu_caravan_silk_bale_rack", 1.0, 0.4, 3],
	["xanadu_common_relic_crate", 0.4, 0.45, 0],
	["xanadu_common_relic_crate", 0.6, 0.45, 0],
	["xanadu_works_weigh_scale", 0.5, 0.8, 2],
	["xanadu_works_tally_board", 0.5, 0.0, 0],
	["xanadu_cable_drum", 0.15, 0.85, 0],
]
const GRANARY_ROOM := [
	["xanadu_trade_bin", 0.25, 0.0, 0],
	["xanadu_trade_bin", 0.75, 0.0, 0],
	["xanadu_trade_bin", 0.0, 0.5, 1],
	["xanadu_works_weigh_scale", 0.5, 0.6, 0],
	["xanadu_works_tally_board", 1.0, 0.5, 3],
	["xanadu_common_store", 0.5, 0.95, 2],
]
const TEA_WORKS := [
	["xanadu_works_withering_rack", 0.25, 0.1, 0],
	["xanadu_works_withering_rack", 0.75, 0.1, 0],
	["xanadu_works_tea_rolling_table", 0.3, 0.55, 0],
	["xanadu_works_tea_rolling_table", 0.7, 0.55, 0],
	["xanadu_works_herb_still", 0.0, 0.5, 1],
	["xanadu_trade_tea_tasting_table", 0.5, 0.9, 2],
	["xanadu_trade_barrel", 1.0, 0.5, 3],
]
const FERMENTARY_ROOM := [
	["xanadu_trade_vat", 0.2, 0.2, 0],
	["xanadu_trade_vat", 0.5, 0.2, 0],
	["xanadu_trade_vat", 0.8, 0.2, 0],
	["xanadu_trade_still", 0.0, 0.7, 1],
	["xanadu_trade_barrel", 1.0, 0.7, 3],
]
const SAFFRON_ROOM := [
	["xanadu_common_drying_rack", 0.5, 0.1, 0],
	["xanadu_works_herb_bench", 0.0, 0.5, 1],
	["xanadu_works_weigh_scale", 0.6, 0.6, 0],
	["xanadu_common_apothecary_chest", 1.0, 0.5, 3],
]
const LOOM_ROOM := [
	["xanadu_common_loom", 0.15, 0.0, 0],
	["xanadu_common_loom", 0.5, 0.0, 0],
	["xanadu_common_loom", 0.85, 0.0, 0],
	["xanadu_common_stool", 0.15, 0.4, 2],
	["xanadu_common_stool", 0.5, 0.4, 2],
	["xanadu_trade_bin", 0.0, 0.8, 1],
	["xanadu_common_wall_shelves", 1.0, 0.8, 3],
]
const DYE_ROOM := [
	["xanadu_trade_vat", 0.3, 0.3, 0],
	["xanadu_trade_vat", 0.7, 0.3, 0],
	["xanadu_common_drying_rack", 0.5, 0.85, 0],
]
const BOATSHED_ROOM := [
	["xanadu_common_paddle_rack", 0.0, 0.2, 1],
	["xanadu_common_net_rack", 1.0, 0.3, 3],
	["xanadu_common_creel", 0.2, 0.8, 0],
	["xanadu_common_creel", 0.35, 0.85, 0],
	["xanadu_common_rope_walk_post", 0.5, 0.05, 0],
	["xanadu_common_tool_rack", 0.0, 0.7, 1],
]
const NET_LOFT := [
	["xanadu_common_net_rack", 0.5, 0.05, 0],
	["xanadu_common_rope_walk_post", 0.2, 0.6, 0],
	["xanadu_common_creel", 0.8, 0.6, 0],
	["xanadu_common_tool_rack", 0.0, 0.5, 1],
]
const CUSTOMS_ROOM := [
	["xanadu_expat_samsarah_counting_desk", 0.5, 0.35, 0],
	["xanadu_expat_sample_vitrine_cabinet", 0.0, 0.3, 1],
	["xanadu_expat_treaty_strongbox_plinth", 0.85, 0.05, 0],
	["xanadu_works_weigh_scale", 1.0, 0.6, 3],
	["xanadu_works_tally_board", 0.3, 0.0, 0],
	["xanadu_common_bench", 0.5, 0.9, 2],
]
const GATE_ROOM := [
	["xanadu_common_weapon_rack", 0.5, 0.0, 0],
	["xanadu_common_armour_stand", 0.0, 0.4, 1],
	["xanadu_common_armour_stand", 1.0, 0.4, 3],
	["xanadu_common_bench", 0.2, 0.75, 1],
	["xanadu_common_alarm_gong", 0.8, 0.75, 3],
	["xanadu_common_fire", 0.5, 0.5, 0],
]
const SHRINE_ROOM := [
	["xanadu_common_butter_lamp_rack", 0.5, 0.0, 0],
	["xanadu_common_censer_stand", 0.5, 0.6, 0],
]
const TREASURER_ROOM := [
	["xanadu_court_ledger_chest", 0.3, 0.0, 0],
	["xanadu_court_card_cabinet", 0.7, 0.0, 0],
	["xanadu_expat_samsarah_counting_desk", 0.5, 0.3, 0],
	["xanadu_court_strongbox", 0.0, 0.3, 1],
	["xanadu_court_strongbox", 1.0, 0.3, 3],
	["xanadu_court_lamp", 0.2, 0.5, 0],
	["xanadu_court_carpet", 0.5, 0.55, 0],
]
const CHANCELLOR_ROOM := [
	["xanadu_court_bookcase", 0.3, 0.0, 0],
	["xanadu_court_bookcase", 0.7, 0.0, 0],
	["xanadu_court_desk", 0.5, 0.2, 2],
	["xanadu_court_map_table", 0.5, 0.55, 0],
	["xanadu_common_scroll_rack", 0.0, 0.3, 1],
	["xanadu_court_astrolabe", 1.0, 0.3, 3],
	["xanadu_court_lamp", 0.2, 0.55, 0],
]
const ENVOYS_ROOM := [
	["xanadu_court_envoy_tapestry", 0.5, 0.0, 0],
	["xanadu_court_divan", 0.3, 0.2, 0],
	["xanadu_court_divan", 0.7, 0.2, 0],
	["xanadu_court_low_table", 0.5, 0.4, 0],
	["xanadu_court_gift_display", 0.0, 0.35, 1],
	["xanadu_court_floor_cushions", 0.5, 0.6, 2],
	["xanadu_court_lamp_tree", 1.0, 0.35, 3],
]
const KITCHENS_ROOM := [
	["xanadu_works_bread_oven", 0.2, 0.0, 0],
	["xanadu_common_hearth", 0.6, 0.0, 0],
	["xanadu_works_butcher_block", 0.4, 0.45, 0],
	["xanadu_common_table", 0.65, 0.5, 0],
	["xanadu_works_meat_rack", 0.0, 0.45, 1],
	["xanadu_trade_larder", 1.0, 0.3, 3],
	["xanadu_trade_barrel", 1.0, 0.7, 3],
	["xanadu_works_churn", 0.2, 0.8, 0],
]

## kit key -> [room table, bed class (or "")]
const ROOMS := {
	"xa_poor_a": [POOR_ROOM, "poor"], "xa_poor_b": [POOR_ROOM, "poor"], "xa_poor_c": [POOR_ROOM, "poor"],
	"xa_andean_poor": [POOR_ROOM, "poor"], "xa_atl_poor": [POOR_ROOM, "poor"],
	"xa_mid_a": [MID_ROOM, "mid"], "xa_mid_b": [MID_ROOM, "mid"], "xa_mid_c": [MID_ROOM, "mid"],
	"xa_house_turk_a": [MID_ROOM, "mid"], "xa_house_turk_b": [MID_ROOM, "mid"], "xa_andean_mid": [MID_ROOM, "mid"],
	"xa_atl_middle": [MID_ROOM, "mid"],
	"xa_rich_a": [RICH_ROOM, "rich"], "xa_rich_a_badgir": [RICH_ROOM, "rich"], "xa_rich_b": [RICH_ROOM, "rich"],
	"xa_rich_c": [RICH_ROOM, "rich"], "xa_andean_rich": [RICH_ROOM, "rich"], "xa_atl_rich": [RICH_ROOM, "rich"],
	"xa_governor": [RICH_ROOM, "rich"],
	"xa_shops": [SHOP_ROOM, ""], "xa_shops_palopo": [SHOP_ROOM, ""], "xa_shop_turk_a": [SHOP_ROOM, ""],
	"xa_shop_turk_b": [SHOP_ROOM, ""], "qb_shop_row": [SHOP_ROOM, ""], "qb_corner_house": [SHOP_ROOM, ""],
	"ds_jabal_bazaar_gate": [SHOP_ROOM, ""],
	"xa_smithy": [SMITHY_ROOM, ""],
	"xa_teahouse": [TEAHOUSE_ROOM, ""],
	"xa_temple": [TEMPLE_ROOM, "cot"], "xa_grand_temple": [TEMPLE_ROOM, "cot"], "xa_monastery": [TEMPLE_ROOM, "cot"],
	"xa_bath": [BATH_ROOM, ""], "xa_grand_bath": [BATH_ROOM, ""],
	"xa_serai": [SERAI_GEAR, "bunk"], "xa_caravanserai": [SERAI_GEAR, "bunk"],
	"xa_warehouse": [WAREHOUSE_ROOM, ""], "xa_harbour_warehouse": [WAREHOUSE_ROOM, ""],
	"xa_granary": [GRANARY_ROOM, ""],
	"xa_tea_factory": [TEA_WORKS, ""],
	"xa_fermentary": [FERMENTARY_ROOM, ""],
	"xa_saffron_house": [SAFFRON_ROOM, ""],
	"xa_loom_house": [LOOM_ROOM, ""], "xa_reeling_house": [LOOM_ROOM, ""],
	"xa_dye_works": [DYE_ROOM, ""],
	"xa_boatshed": [BOATSHED_ROOM, ""],
	"xa_net_loft": [NET_LOFT, ""],
	"xa_customs_house": [CUSTOMS_ROOM, ""],
	"xa_palace_gate": [GATE_ROOM, ""],
	"xa_wayside_shrine": [SHRINE_ROOM, ""],
	"xa_cit_treasurer": [TREASURER_ROOM, ""],
	"xa_cit_chancellor": [CHANCELLOR_ROOM, ""],
	"xa_cit_envoys": [ENVOYS_ROOM, ""],
	"xa_cit_kitchens": [KITCHENS_ROOM, ""],
	# Modular & Order temples, monasteries, lhakhangs, shrines & watch towers
	"xa_temple_chapel": [TEMPLE_ROOM, "cot"], "xa_temple_town": [TEMPLE_ROOM, "cot"],
	"xa_temple_grand": [TEMPLE_ROOM, "cot"], "xa_order_house": [TEMPLE_ROOM, "cot"],
	"xa_lhakhang": [TEMPLE_ROOM, "cot"],
	"xa_monastery_white": [HOSPITAL_ROOM, "cot"], "xa_monastery_violet": [GARRISON_HALL, "cot"],
	"qb_wheel_house": [SHRINE_ROOM, ""], "mr_wayside_shrine": [SHRINE_ROOM, ""], "vern_shrine_small": [SHRINE_ROOM, ""],
	"qb_fe_post": [STUDY_MID, "cot"], "qb_fe_tower": [GATE_ROOM, ""],
	# Dalab mission & Iziz/Dasri embassy non-hollow buildings
	"dalab_healers": [HOSPITAL_ROOM, "cot"], "dalab_seed_bank": [ALCHEMY_ROOM, ""],
	"vern_factor_house": [CUSTOMS_ROOM, "rich"], "vern_merchant_tower": [TREASURER_ROOM, "rich"],
	"ds_vil_shade_loggia": [TEAHOUSE_ROOM, ""], "ds_jabal_call_tower": [SHRINE_ROOM, ""],
	# Frontier watch posts, bastions & civic compounds
	"xa_fort_post": [GATE_ROOM, "bunk"], "xa_slate_bastion": [GATE_ROOM, ""],
	"xa_prison": [GATE_ROOM, "bunk"], "xa_vizier": [HALL_RICH, "rich"],
	"xa_rich_c_badgir": [RICH_ROOM, "rich"], "xa_muster": [GARRISON_HALL, ""],
	# Scrap Xanadu salvage dwellings, bazaars & works (Erehwon Artificers' District & Theodiga)
	"xa_scrap_tank_house": [POOR_ROOM, "poor"], "xa_scrap_hull": [POOR_ROOM, "poor"],
	"xa_scrap_shacks": [POOR_ROOM, "poor"], "xa_scrap_silos": [POOR_ROOM, "poor"],
	"xa_scrap_bazaar": [SHOP_ROOM, ""], "xa_scrap_granary": [GRANARY_ROOM, ""],
	"xa_scrap_tower": [GATE_ROOM, ""], "xa_scrap_bath": [BATH_ROOM, ""], "xa_scrap_pavilion": [TEAHOUSE_ROOM, ""],
	# Lake-town & island craft yards, mills, kilns & smokehouses
	"qb_ad_smokehouse": [KITCHENS_ROOM, ""], "xa_lacquer_works": [WORKSHOP_ROOM, ""],
	"xa_generator": [WORKSHOP_ROOM, ""], "xa_kiln_yard": [WORKSHOP_ROOM, ""],
	"xa_mat_shed": [LOOM_ROOM, ""], "xa_quarry_yard": [WORKSHOP_ROOM, ""],
	"xa_sulfur_works": [ALCHEMY_ROOM, ""], "xa_timber_yard": [WORKSHOP_ROOM, ""],
	"xa_apiary": [SAFFRON_ROOM, ""], "xa_farm": [POOR_ROOM, "poor"], "xa_corral": [STALL_ROOM, ""],
	# Lāitwāl Glazier Light Wall fronts (`tungang.glb`)
	"gz-front": [MID_ROOM, "poor"], "gz-house": [RICH_ROOM, "mid"],
	"gz-glass-shop": [SHOP_ROOM, ""], "gz-tea-hall": [TEAHOUSE_ROOM, ""],
	"gz-register-room": [CUSTOMS_ROOM, ""], "gz-monks-house": [STUDY_MID, "cot"],
	"gz-cell": [POOR_ROOM, "poor"], "gz-wheel-walk": [WORKSHOP_ROOM, ""],
}
## buildings whose room is known exactly: the inner faces of their walls ([x0, floor, z0, x1, ceiling, z1]) and their pieces
## at [key, u, v, quarter_turns, use] in metres. The caravan stable (kits/xanadu 88m, XA_STABLE: 15.2 x 17.4 m outside, 0.6 m
## walls, the aisle 4 m down the middle from gate to gate): three glyptodont stalls of 3.4 x 5 m against each side wall (their
## partition on one side; the builder's screens close the rows' open ends at z -5.1 on the left, +5.1 on the right), and the
## four corner bays: tack (saddle rack, tool rack, chest), the howdah gear (bale racks, the caravan's bell standard), fodder
## (bins, hay rack) and water (two troughs, a barrel); the aisle left clear for a laden beast
const STABLE := {
	"box": [-7.0, 0.07, -8.1, 7.0, 4.9, 8.1],
	"rows": [
		["xanadu_trade_glyptodont_stall", -4.5, -3.4, 1, "stall"], ["xanadu_trade_glyptodont_stall", -4.5, 0.0, 1, "stall"],
		["xanadu_trade_glyptodont_stall", -4.5, 3.4, 1, "stall"], ["xanadu_trade_glyptodont_stall", 4.5, -3.4, 3, "stall"],
		["xanadu_trade_glyptodont_stall", 4.5, 0.0, 3, "stall"], ["xanadu_trade_glyptodont_stall", 4.5, 3.4, 3, "stall"],
		["xanadu_arms_saddle_rack", -6.675, -6.6, 1], ["xanadu_common_tool_rack", -4.2, -7.9, 0],
		["xanadu_caravan_brazier_chuba_chest", -4.0, -6.2, 0],
		["xanadu_caravan_silk_bale_rack", -6.61, 6.6, 1], ["xanadu_caravan_silk_bale_rack", -4.2, 7.71, 2],
		["xanadu_caravan_bell_tug_standard", -4.0, 6.2, 0],
		["xanadu_trade_bin", 3.5, -7.8, 0], ["xanadu_trade_bin", 5.5, -7.8, 0], ["xanadu_trade_hayrack", 6.75, -6.2, 3],
		["xanadu_trade_trough", 6.7, 6.0, 3], ["xanadu_trade_trough", 6.7, 7.4, 3], ["xanadu_trade_barrel", 4.2, 7.75, 2],
	],
}
const ICE_CAVE := {
	"box": [-6.8, 0.05, -7.2, 6.8, 5.5, 6.8],
	"rows": [
		["xanadu_court_altar", -4.8, -5.2, 1],
		["xanadu_common_butter_lamp_rack", -5.8, -1.2, 1],
		["xanadu_common_butter_lamp_rack", 5.8, -1.8, 3],
		["xanadu_court_censer", -2.8, -2.2, 0],
		["xanadu_court_censer", 2.8, -2.2, 0],
		["xanadu_common_meditation_cushion", -2.8, 0.4, 1],
		["xanadu_common_meditation_cushion", 2.8, 0.4, 3],
		["xanadu_common_prayer_wheels", -5.8, 2.2, 1],
		["xanadu_common_azure_lamp", -2.6, 4.8, 0],
		["xanadu_common_azure_lamp", 2.6, 4.8, 0],
	],
}
const AD_BOATHOUSE := {
	"box": [-20.0, 4.42, -13.8, 20.0, 6.9, -1.5],
	"rows": [
		["xanadu_common_paddle_rack", -16.0, -13.2, 0],
		["xanadu_common_paddle_rack", 16.0, -13.2, 0],
		["xanadu_common_net_rack", -8.0, -13.1, 0],
		["xanadu_common_net_rack", 8.0, -13.1, 0],
		["xanadu_common_rope_walk_post", -3.0, -8.0, 0],
		["xanadu_common_rope_walk_post", 3.0, -8.0, 0],
		["xanadu_common_creel", -11.0, -7.5, 0],
		["xanadu_common_creel", 11.0, -7.5, 0],
		["xanadu_common_tool_rack", 0.0, -13.3, 0],
	],
}
const EXACT := {"xa_beast_stable": STABLE, "xa_ice_cave": ICE_CAVE, "qb_ad_boathouse": AD_BOATHOUSE}

# ------------------------------------------------------------------------------------------------ rooms by kind
## A hollow kit building (XaRooms.walkable: its pack draws the walls round its interior set item's rooms) is furnished room by
## room: each open room by its kind's table (KINDS: one table, or by wealth {poor, mid, rich}), in the room's own box, clear
## of its doors' swing and of the flights in it. A room kind that sleeps (BED_KINDS) takes its share of the lot's people.
const BEDROOM_POOR := [["xanadu_common_chest", 1.0, 0.5, 3], ["xanadu_common_lamp", 0.0, 0.85, 1], ["xanadu_common_rug", 0.5, 0.6, 0]]
const BEDROOM_MID := [["xanadu_common_chest", 1.0, 0.5, 3], ["xanadu_common_wall_shelves", 0.0, 0.85, 1],
	["xanadu_common_lamp", 1.0, 0.9, 3], ["xanadu_common_rug", 0.5, 0.6, 0]]
const BEDROOM_RICH := [["xanadu_court_dowry_chest", 1.0, 0.5, 3], ["xanadu_court_screen", 0.0, 0.85, 1],
	["xanadu_court_lamp", 1.0, 0.9, 3], ["xanadu_court_carpet", 0.5, 0.6, 0]]
const STORE_ROOM := [["xanadu_common_store", 0.2, 0.0, 0], ["xanadu_trade_barrel", 0.8, 0.0, 0], ["xanadu_trade_bin", 0.0, 0.6, 1],
	["xanadu_common_chest", 1.0, 0.6, 3], ["xanadu_common_relic_crate", 0.5, 0.5, 0]]
const KITCHEN_ROOM := [["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_common_table", 0.5, 0.55, 0], ["xanadu_trade_larder", 1.0, 0.3, 3],
	["xanadu_trade_barrel", 0.0, 0.3, 1], ["xanadu_works_churn", 0.15, 0.85, 0], ["xanadu_common_store", 0.85, 0.85, 0]]
const STUDY_MID := [["xanadu_common_wall_shelves", 0.5, 0.0, 0], ["xanadu_common_table", 0.5, 0.45, 0], ["xanadu_common_chair", 0.5, 0.7, 2],
	["xanadu_common_scroll_rack", 0.0, 0.4, 1], ["xanadu_common_lamp", 1.0, 0.4, 3]]
const STUDY_RICH := [["xanadu_court_bookcase", 0.5, 0.0, 0], ["xanadu_court_desk", 0.5, 0.35, 2], ["xanadu_common_scroll_rack", 0.0, 0.4, 1],
	["xanadu_court_lamp", 1.0, 0.45, 3], ["xanadu_court_carpet", 0.5, 0.55, 0], ["xanadu_court_astrolabe", 1.0, 0.85, 3]]
const HALL_RICH := [["xanadu_court_envoy_tapestry", 0.5, 0.0, 0], ["xanadu_court_divan", 0.5, 0.2, 0], ["xanadu_court_low_table", 0.5, 0.45, 0],
	["xanadu_court_floor_cushions", 0.2, 0.5, 1], ["xanadu_court_floor_cushions", 0.8, 0.5, 3], ["xanadu_court_lamp_tree", 0.0, 0.85, 1],
	["xanadu_court_lamp_tree", 1.0, 0.85, 3], ["xanadu_court_carpet", 0.5, 0.45, 0]]
const LIBRARY_ROOM := [["xanadu_court_bookcase", 0.25, 0.0, 0], ["xanadu_court_bookcase", 0.75, 0.0, 0], ["xanadu_common_scroll_rack", 0.0, 0.4, 1],
	["xanadu_common_scroll_rack", 1.0, 0.4, 3], ["xanadu_common_tablet_rack", 0.0, 0.8, 1], ["xanadu_court_desk", 0.5, 0.5, 2],
	["xanadu_common_keeper_lamp", 1.0, 0.8, 3]]
const WORKSHOP_ROOM := [["xanadu_common_wall_shelves", 0.5, 0.0, 0], ["xanadu_common_table", 0.5, 0.45, 0], ["xanadu_common_stool", 0.5, 0.75, 2],
	["xanadu_common_tool_rack", 0.0, 0.35, 1], ["xanadu_trade_bin", 1.0, 0.35, 3], ["xanadu_trade_grindstone", 1.0, 0.85, 3]]
const DORMITORY_ROOM := [["xanadu_common_chest", 0.5, 1.0, 2], ["xanadu_common_keeper_lamp", 0.5, 0.5, 0]]
const BARRACKS_ROOM := [["xanadu_common_weapon_rack", 0.5, 1.0, 2], ["xanadu_common_armour_stand", 0.3, 1.0, 2],
	["xanadu_common_chest", 0.7, 1.0, 2], ["xanadu_arms_arrow_bin", 0.5, 0.5, 0]]
const HOSPITAL_ROOM := [["xanadu_common_apothecary_chest", 0.5, 1.0, 2], ["xanadu_common_bath_basin", 0.3, 1.0, 2],
	["xanadu_works_herb_bench", 0.7, 1.0, 2], ["xanadu_common_keeper_lamp", 0.5, 0.5, 0]]
const COUNCIL_ROOM := [["xanadu_court_bookcase", 0.5, 0.0, 0], ["xanadu_court_map_table", 0.5, 0.5, 0],
	["xanadu_court_floor_cushions", 0.2, 0.5, 1], ["xanadu_court_floor_cushions", 0.8, 0.5, 3], ["xanadu_court_lamp_tree", 0.0, 0.1, 1],
	["xanadu_court_lamp_tree", 1.0, 0.1, 3], ["xanadu_court_carpet", 0.5, 0.5, 0]]
const SCHOOL_ROOM := [["xanadu_court_desk", 0.5, 0.05, 2], ["xanadu_common_bench", 0.3, 0.45, 0], ["xanadu_common_bench", 0.7, 0.45, 0],
	["xanadu_common_bench", 0.3, 0.75, 0], ["xanadu_common_bench", 0.7, 0.75, 0], ["xanadu_common_scroll_rack", 0.0, 0.3, 1],
	["xanadu_common_tablet_rack", 1.0, 0.3, 3]]
const ALCHEMY_ROOM := [["xanadu_works_herb_still", 0.5, 0.0, 0], ["xanadu_works_herb_bench", 0.0, 0.45, 1],
	["xanadu_common_apothecary_chest", 1.0, 0.45, 3], ["xanadu_works_weigh_scale", 0.5, 0.55, 0], ["xanadu_common_drying_rack", 0.5, 0.95, 2]]
const STALL_ROOM := [["xanadu_trade_hayrack", 0.0, 0.3, 1], ["xanadu_trade_trough", 1.0, 0.3, 3], ["xanadu_arms_saddle_rack", 0.0, 0.8, 1],
	["xanadu_trade_bin", 1.0, 0.8, 3]]
const ANTECHAMBER_ROOM := [["xanadu_common_butter_lamp_rack", 0.0, 0.3, 1], ["xanadu_common_prayer_wheels", 1.0, 0.3, 3],
	["xanadu_common_bench", 0.0, 0.75, 1], ["xanadu_court_censer", 0.5, 0.1, 0]]
## the kinds people sleep in, and on what: a wealth's bed (BEDS by the house's class), or a fixed one
const BED_KINDS := {"bedroom": "", "cottage": "", "dormitory": "cot", "barracks": "bunk", "qb_hospital": "cot",
	"cell": "cot", "xs_drum": "poor", "xs_bunk": "poor", "ds_wadi_bedroom": "mid"}
## sleepers in a building with no lot head-count (a monastery's monks, a barracks' men): beds per square metre of the room
const BEDS_PER_M2 := 0.08

## the largest box a room table is spread over: past it (a palace's whole compound, its courts with it) only the
## corner of the box at its back left is furnished, a room of this size
const MAX_ROOM := Vector2(14.0, 11.0)

# ------------------------------------------------------------------------------------------------ the halls
## programs for `XaInteriorBuilder.build_hall` halls (back wall at the table's v 0)
const THRONE_HALL := [
	["xanadu_court_kubla_hanging", 0.2, 0.0, 0],
	["xanadu_court_kubla_hanging", 0.8, 0.0, 0],
	["xanadu_court_carpet", 0.5, 0.62, 0],
	["xanadu_court_lamp_tree", 0.08, 0.15, 0],
	["xanadu_court_lamp_tree", 0.92, 0.15, 0],
	["xanadu_court_protector_pillar", 0.08, 0.5, 1],
	["xanadu_court_protector_pillar", 0.92, 0.5, 3],
	["xanadu_court_masnad", 0.0, 0.8, 1],
	["xanadu_court_masnad", 1.0, 0.8, 3],
	["xanadu_court_censer", 0.3, 0.92, 0],
	["xanadu_court_censer", 0.7, 0.92, 0],
]
const PLEASURE_COURT := [
	["xanadu_court_suzani", 0.25, 0.0, 0],
	["xanadu_court_musicians_dais", 0.75, 0.0, 0],
	["xanadu_court_dulcimer", 0.75, 0.2, 2],
	["xanadu_court_dining_couch", 0.0, 0.85, 1],
	["xanadu_court_sorbet_table", 0.3, 0.9, 0],
	["xanadu_court_lamp_tree", 0.1, 0.1, 0],
	["xanadu_court_fountain_basin", 0.9, 0.9, 0],
	["xanadu_court_birdcage", 0.95, 0.5, 3],
]
const BAY_PAVILION := [
	["xanadu_court_suzani", 0.5, 0.0, 0],
	["xanadu_court_lulling_dais", 0.15, 0.85, 1],
	["xanadu_court_floor_cushions", 0.85, 0.85, 3],
	["xanadu_court_nard_table", 0.7, 0.8, 0],
	["xanadu_court_lamp_tree", 0.1, 0.1, 0],
	["xanadu_court_lamp_tree", 0.9, 0.9, 0],
	["xanadu_common_azure_lamp", 0.5, 0.95, 0],
]
const SERAI_HALL := [
	["xanadu_trade_bunk", 0.15, 0.0, 0],
	["xanadu_trade_bunk", 0.3, 0.0, 0],
	["xanadu_caravan_silk_bale_rack", 0.6, 0.0, 0],
	["xanadu_trade_hayrack", 0.85, 0.0, 0],
	["xanadu_caravan_bell_tug_standard", 1.0, 0.95, 0],
	["xanadu_caravan_folding_tea_table", 0.3, 0.75, 0],
	["xanadu_caravan_brazier_chuba_chest", 0.7, 0.85, 2],
	["xanadu_common_tool_rack", 0.0, 0.85, 1],
]
const GARRISON_HALL := [
	["xanadu_arms_bow_rack", 0.25, 0.0, 0],
	["xanadu_arms_saddle_rack", 0.75, 0.0, 0],
	["xanadu_arms_arrow_bin", 0.0, 0.35, 1],
	["xanadu_arms_fletching_bench", 1.0, 0.4, 3],
	["xanadu_common_mounting_block", 0.85, 0.9, 0],
	["xanadu_common_tool_rack", 0.0, 0.8, 1],
]
## (the lake town's hall has its sixteen shutter cots already: this is the dreamers' gear round them)
const DREAM_HALL := [
	["xanadu_common_censer_stand", 0.5, 0.0, 0],
	["xanadu_common_turning_screen", 0.5, 0.45, 0],
	["xanadu_common_keeper_lamp", 0.0, 0.6, 1],
	["xanadu_common_tablet_rack", 1.0, 0.6, 3],
	["xanadu_common_waking_booth", 0.5, 0.9, 2],
]
## the Pleasure Dome's Hall of Feasts under the gored dome (28 x 34 m): couches round a fountain, the musicians at the back
const FEAST_HALL := [
	["xanadu_court_musicians_dais", 0.5, 0.0, 0], ["xanadu_court_dulcimer", 0.62, 0.08, 2],
	["xanadu_court_kubla_hanging", 0.2, 0.0, 0], ["xanadu_court_kubla_hanging", 0.8, 0.0, 0],
	["xanadu_court_fountain_basin", 0.5, 0.5, 0], ["xanadu_court_carpet", 0.5, 0.3, 0], ["xanadu_court_carpet", 0.5, 0.72, 0],
	["xanadu_court_dining_couch", 0.0, 0.3, 1], ["xanadu_court_dining_couch", 0.0, 0.55, 1], ["xanadu_court_dining_couch", 0.0, 0.8, 1],
	["xanadu_court_dining_couch", 1.0, 0.3, 3], ["xanadu_court_dining_couch", 1.0, 0.55, 3], ["xanadu_court_dining_couch", 1.0, 0.8, 3],
	["xanadu_court_sorbet_table", 0.18, 0.42, 0], ["xanadu_court_sorbet_table", 0.82, 0.42, 0],
	["xanadu_court_sorbet_table", 0.18, 0.68, 0], ["xanadu_court_sorbet_table", 0.82, 0.68, 0],
	["xanadu_court_lamp_tree", 0.06, 0.06, 0], ["xanadu_court_lamp_tree", 0.94, 0.06, 0],
	["xanadu_court_lamp_tree", 0.06, 0.94, 0], ["xanadu_court_lamp_tree", 0.94, 0.94, 0],
	["xanadu_court_birdcage", 0.3, 0.02, 0], ["xanadu_court_censer", 0.35, 0.95, 0], ["xanadu_court_censer", 0.65, 0.95, 0],
]
## the harem's apartments: couch and cushions on a suzani, sherbet and nard, a lamp tree and a songbird
const HAREM_ROOM := [
	["xanadu_court_suzani", 0.5, 0.0, 0], ["xanadu_court_dining_couch", 0.0, 0.55, 1], ["xanadu_court_floor_cushions", 0.62, 0.55, 0],
	["xanadu_court_nard_table", 0.4, 0.62, 0], ["xanadu_court_sorbet_table", 1.0, 0.4, 3], ["xanadu_court_lamp_tree", 0.95, 0.95, 0],
	["xanadu_court_birdcage", 1.0, 0.8, 3], ["xanadu_court_dowry_chest", 0.1, 0.95, 2],
]
## the musicians' rooms and the music box over them
const MUSIC_ROOM := [
	["xanadu_court_musicians_dais", 0.5, 0.0, 0], ["xanadu_court_dulcimer", 0.5, 0.3, 2], ["xanadu_court_floor_cushions", 0.2, 0.7, 0],
	["xanadu_court_floor_cushions", 0.8, 0.7, 0], ["xanadu_court_lamp_tree", 0.05, 0.05, 0],
]
## the palace's dining halls and the Sultan's bedchamber
const DINING_ROOM := [
	["xanadu_court_carpet", 0.5, 0.5, 0], ["xanadu_court_dining_couch", 0.0, 0.5, 1], ["xanadu_court_dining_couch", 1.0, 0.5, 3],
	["xanadu_court_sorbet_table", 0.5, 0.5, 0], ["xanadu_court_lamp_tree", 0.05, 0.05, 0], ["xanadu_court_lamp_tree", 0.95, 0.05, 0],
	["xanadu_court_censer", 0.5, 0.95, 0],
]
const BEDCHAMBER := [
	["xanadu_court_kubla_hanging", 0.5, 0.0, 0], ["xanadu_court_lulling_dais", 0.5, 0.25, 0], ["xanadu_court_screen", 0.0, 0.85, 1],
	["xanadu_court_dowry_chest", 1.0, 0.5, 3], ["xanadu_court_lamp_tree", 0.05, 0.05, 0], ["xanadu_court_lamp_tree", 0.95, 0.05, 0],
	["xanadu_court_floor_cushions", 0.5, 0.75, 0],
]
## the gift rooms (the envoys' tribute): chests, a tapestry, a lamp
const GIFTS_ROOM := [
	["xanadu_court_envoy_tapestry", 0.5, 0.0, 0], ["xanadu_court_dowry_chest", 0.2, 0.5, 0], ["xanadu_court_dowry_chest", 0.8, 0.5, 0],
	["xanadu_court_lamp_tree", 0.05, 0.95, 0], ["xanadu_court_censer", 0.5, 0.95, 0],
]
const KINDS := {
	"bedroom": {"poor": BEDROOM_POOR, "mid": BEDROOM_MID, "rich": BEDROOM_RICH},
	"cottage": {"poor": POOR_ROOM, "mid": POOR_ROOM, "rich": MID_ROOM},
	"living": {"poor": POOR_ROOM, "mid": MID_ROOM, "rich": RICH_ROOM},
	"store": STORE_ROOM, "magazine": WAREHOUSE_ROOM,
	"kitchen": KITCHEN_ROOM,
	"study": {"poor": STUDY_MID, "mid": STUDY_MID, "rich": STUDY_RICH},
	"hall": {"poor": MID_ROOM, "mid": MID_ROOM, "rich": HALL_RICH}, "audience": HALL_RICH,
	"shop": SHOP_ROOM, "tavern": TEAHOUSE_ROOM, "bath": BATH_ROOM,
	"library": LIBRARY_ROOM, "school": SCHOOL_ROOM, "workshop": WORKSHOP_ROOM,
	"shrine": TEMPLE_ROOM, "xa_theodiga": TEMPLE_ROOM, "qb_dukhang": TEMPLE_ROOM, "antechamber": ANTECHAMBER_ROOM,
	"xa_dream_nave": DREAM_HALL, "xa_waking": DREAM_HALL,
	"dormitory": DORMITORY_ROOM, "barracks": BARRACKS_ROOM, "qb_hospital": HOSPITAL_ROOM,
	"committee": COUNCIL_ROOM, "guard": GATE_ROOM, "xa_fort_guard": GATE_ROOM,
	"xa_prism_work": ALCHEMY_ROOM, "xa_apothecary": ALCHEMY_ROOM, "xa_assay": TREASURER_ROOM,
	"stable": STALL_ROOM,
	# the citadel (kits/interiors/sets/xanadu-citadel.js) and the Pleasure Dome (78c's plan) room kinds (2026-12-11)
	"lobby": ANTECHAMBER_ROOM, "xc_lobby": ANTECHAMBER_ROOM, "xc_kora": ANTECHAMBER_ROOM,
	"armoury": GARRISON_HALL, "xc_mess": TEAHOUSE_ROOM, "xc_chancery": COUNCIL_ROOM, "office": STUDY_MID,
	"xc_hall": HALL_RICH, "xc_reception": HALL_RICH, "xc_gifts": GIFTS_ROOM, "xc_audience": THRONE_HALL,
	"xc_divan": PLEASURE_COURT, "xc_dayroom": PLEASURE_COURT, "xc_sultan_day": PLEASURE_COURT, "xc_dining": DINING_ROOM,
	"xc_loggia": BAY_PAVILION, "xc_guest": BEDROOM_RICH, "xc_family": BEDROOM_RICH, "xc_bedchamber": BEDCHAMBER,
	"xc_cage": BEDROOM_RICH, "xc_study": STUDY_RICH, "xc_treasury": TREASURER_ROOM, "xc_wardrobe": STORE_ROOM,
	"xc_litter": STORE_ROOM, "xc_bath": BATH_ROOM, "xc_temple": TEMPLE_ROOM, "xc_cell": BEDROOM_POOR,
	"xc_dome_feast": FEAST_HALL, "xc_harem": HAREM_ROOM, "xc_dorm": DORMITORY_ROOM,
	"xc_music": MUSIC_ROOM, "xc_musicbox": MUSIC_ROOM,
	"xc_dome_pool": BAY_PAVILION, "xc_dome_pass": ANTECHAMBER_ROOM,
	# Watch forts, guilds, mines, Scrap Xanadu, Order monasteries & Dasri/Iziz embassies
	"strongroom": TREASURER_ROOM, "counting_house": TREASURER_ROOM, "war_room": COUNCIL_ROOM, "signals": STUDY_MID,
	"assay_weighing_hall": TREASURER_ROOM, "assay_furnace_hall": ALCHEMY_ROOM,
	"smithy": SMITHY_ROOM, "goldbeaters_shop": WORKSHOP_ROOM, "mint_workshop": WORKSHOP_ROOM,
	"mine_tally_house": CUSTOMS_ROOM, "xa_lake_store": WAREHOUSE_ROOM, "xa_tea_floor": TEA_WORKS,
	"cell": BEDROOM_POOR, "gallery": TEMPLE_ROOM, "xs_drum": POOR_ROOM, "xs_bunk": BEDROOM_POOR,
	"ds_spice_shop": SHOP_ROOM, "ds_tannur": KITCHENS_ROOM, "ds_mafraj": HALL_RICH, "ds_wadi_bedroom": BEDROOM_MID,
}
const HALLS := {"throne": THRONE_HALL, "pleasure": PLEASURE_COURT, "bay": BAY_PAVILION, "serai": SERAI_HALL,
	"garrison": GARRISON_HALL, "dream": DREAM_HALL}

# ------------------------------------------------------------------------------------------------ the streets
## a town square's furniture, outward from its middle: [key, ring radius (m), angle (deg), faces the middle]. Rings by use
## (idea 38): the well at the middle, the prayer-flag pole and the planters round it, seats facing in at 15 m, lantern
## posts at 12.5 m on the diagonals, the stalls (STALL: "@stall") facing in at 17 m, each tied to the nearest shop's stock,
## the mani wall and the trough at the edge
const SQUARE_PROPS := [
	["xanadu_common_well", 0.0, 0.0, false],
	["@stall", 17.0, 0.0, true],
	["@stall", 17.0, 40.0, true],
	["@stall", 17.0, 140.0, true],
	["@stall", 17.0, 180.0, true],
	["@stall", 17.0, 220.0, true],
	["@stall", 17.0, 320.0, true],
	["xanadu_common_darchor", 6.5, 90.0, false],
	["xanadu_common_mani_wall", 20.0, 270.0, true],
	["xanadu_common_bench", 15.0, 70.0, true],
	["xanadu_common_bench", 15.0, 110.0, true],
	["xanadu_common_bench", 15.0, 250.0, true],
	["xanadu_common_bench", 15.0, 290.0, true],
	["xanadu_common_planter", 9.0, 45.0, false],
	["xanadu_common_planter", 9.0, 135.0, false],
	["xanadu_common_planter", 9.0, 225.0, false],
	["xanadu_common_planter", 9.0, 315.0, false],
	["xanadu_lantern_post", 12.5, 45.0, true],
	["xanadu_lantern_post", 12.5, 135.0, true],
	["xanadu_lantern_post", 12.5, 225.0, true],
	["xanadu_lantern_post", 12.5, 315.0, true],
	["xanadu_trade_trough", 22.0, 180.0, true],
]
## a caravan halt's furniture: [key, dx, dz, ry]
const HALT_PROPS := [
	["xanadu_trade_hayrack", -6.0, -4.0, 0.0],
	["xanadu_trade_trough", -2.5, -4.5, 0.0],
	["xanadu_common_mounting_block", 2.0, -4.0, 0.0],
	["xanadu_caravan_bell_tug_standard", 6.0, -5.0, 0.0],
	["xanadu_common_well", 8.0, 5.0, 0.0],
	["xanadu_common_darchor", -9.0, 6.0, 0.0],
]
## by a wayside shrine, outside the lot: [key, along its front (m), out from its front (m)]
const SHRINE_YARD := [
	["xanadu_common_mani_wall", 0.0, 3.5],
	["xanadu_common_grave_stele", -3.2, 2.2],
	["xanadu_common_grave_stele", 3.2, 2.4],
]

# ------------------------------------------------------------------------------------------------ the dressed street
## Job C (2026-12-17; HANDOFF-PACK-LESSONS-2026-12-16.md ideas 31, 32 and 38, and M1 from the World Menagerie): a street is
## dressed in bands out from each front it passes, from the trade of the lot behind it, and in a layer over head. The
## Sandial packs' market streets carry 2.2 to 11 pieces in 10 m of one side; Erewhon's avenue carried about 1 (the bazaar
## rows' own awnings and goods, and the square). Bands, out from the lot's front edge: "wall" (against it), "front" (the
## tea tables, past the sim's working spots), "stall" (STALL, past them), "kerb" (given in from the kerb, the way's edge);
## over head, "sign" (a blade sign on the kit's own wall or column, SIGN_MOUNT) and the lanterns hung on the kerb's posts.
## The door's line (DOOR_LINE either side of its middle) and the sim's spots in front of it (er_sim_layer.gd: 1.8 to 2.4 m
## out, 4 m either side) stay clear, as do other lots, the ways, the sim's given points and what is placed.
##
## A row: [band, key, along (m from the front's middle), out (m), q (quarter turns: 0 its front to the street), when, pair
## (mirrored to -along as well)]. `when` names the group the piece shows with ("" always; xa_street_times.gd holds them):
## tokens joined by "|", every one to hold: open (the lot's sim place open; written open:<lot id> on the record), night,
## dry, rain, hot, cold. A placement's own draws (a canopy's colourway, a loose piece's turn, a sign's board) are seeded
## from (its lot, its row's key and along, its side) through core/rand's twin, so adding a row moves nothing else.
const STREET_WAYS := [0]
const STREET_ROWS := {
	"xa_shops": [
		["stall", "@stall", 5.6, 4.6, 0, "", true],
		["stall", "@stall", 9.0, 4.6, 0, "", true],
		["kerb", "xanadu_lantern_post", 7.3, 0.6, 1, "", true],
		["kerb", "xanadu_common_bench", 3.6, 0.7, 2, "", true],
		["kerb", "xanadu_common_planter", 10.4, 0.6, 0, "", true],
		["sign", "@sign", 0.0, 0.0, 0, "", false],
	],
	"xa_shop_turk_b": [
		["front", "xaset_street_tea", 5.6, 2.2, 0, "open", true],
		["stall", "@stall", 8.6, 4.6, 0, "", false],
		["kerb", "xanadu_lantern_post", 6.6, 0.6, 1, "", true],
		["kerb", "xanadu_common_planter", 3.4, 0.6, 0, "", true],
	],
	"xa_teahouse": [
		["front", "xaset_street_tea", 5.6, 2.2, 0, "open", true],
		["front", "xanadu_stall_canopy_lapis", 5.6, 2.2, 0, "open|hot", true],
		["kerb", "xanadu_lantern_post", 6.6, 0.6, 1, "", true],
		["kerb", "xanadu_common_planter", 3.4, 0.6, 0, "", true],
		["sign", "@sign", 0.0, 0.0, 0, "", false],
	],
}
const DOOR_LINE := 1.5
## the sim's working spots before a front (er_sim_layer.gd _register_places): [out from, out to, along either side]
const SIM_FRONT := [1.0, 3.3, 4.9]
## a stall, in its own frame (its front, the buyers' side, toward the street): [key, across, back (toward the house), q, when].
## The trestle stands always; its goods ("@goods", the sim's stock on its top), the seller's stool and the canopy while its
## lot is open, the oilcloth over the goods while it is open in rain
const STALL := [
	["xanadu_common_table", 0.0, 0.0, 0, ""],
	["@canopy", 0.0, 0.0, 0, "open"],
	["xanadu_common_stool", 0.0, 0.72, 0, "open"],
	["@goods", 0.0, 0.0, 0, "open|dry"],
	["xanadu_goods_cover", 0.0, 0.0, 0, "open|rain"],
]
const STALL_TOP := 0.8                      # xanadu_common_table's height
const STALL_BED := Vector2(1.7, 0.85)       # the goods' bed on its top
const STALL_RAD := 1.45                     # its canopy's reach, for the clearances
const CANOPIES := ["xanadu_stall_canopy", "xanadu_stall_canopy_lapis"]
## a sign on the kit's own fabric, in the lot's frame: along (m; a list by the laid variant v), v (the wall's or column's
## face), y over the lot, and its emblem (xanadu_shop_sign_<e> and _<e + 4>: 0 tea, 1 grain, 2 fish, 3 wares)
const SIGN_MOUNT := {
	# the bazaar row (kits/xanadu/src/75-xa-trade.js buildXaShops): 3, 4 or 5 bays of 5.2 m by variant, its front wall at
	# z 4; the sign on the end pier, clear of the bays' awnings
	"xa_shops": {"along": [7.6, 10.2, 7.6, 12.8, 7.6], "v": 4.0, "y": 2.55, "emblem": 1},
	# the teahouse pavilion: its front column at u 3, v 4.76 to 5.26 (XaFurnish KIT_TAKEN), under the eave (3.88 m)
	"xa_teahouse": {"along": [3.0], "v": 5.27, "y": 2.85, "emblem": 0},
}
const SIGN_SIGHT := 90.0                    # no two boards alike within this
## a lantern hung on a post's hook at dusk (the post's bracket tip, xanadu_lantern_post: 0.6 m out, 2.62 m up), its lamp
const POST_HOOK := Vector3(0.6, 2.5, 0.0)
const POST_LAMP := {"hours": [18.0, 30.5], "color": "#ffeacb", "amp": 0.45, "radius": 9.0}


static var _ib_cache := {}
static var _proto_cache := {}
static var _plan_cache := {}
static var _dims: Dictionary = {}
static var _heights: Dictionary = {}
static var _set_protos: Dictionary = {}


## every catalog key a plan can name (the `--only` list of the subset pack)
static func catalog_keys() -> Array:
	var ks := {}
	for t_v: Variant in ROOMS.values():
		for row: Array in ((t_v as Array)[0] as Array):
			ks[row[0]] = true
	for t: Array in HALLS.values():
		for row: Array in t:
			ks[row[0]] = true
	for t_v: Variant in KINDS.values():
		for t: Variant in ((t_v as Dictionary).values() if t_v is Dictionary else [t_v]):
			for row: Array in (t as Array):
				ks[row[0]] = true
	for b: Array in BEDS.values():
		ks[b[0]] = true
	for e: Dictionary in EXACT.values():
		for row: Array in (e["rows"] as Array):
			ks[row[0]] = true
	for t: Array in [SQUARE_PROPS, HALT_PROPS, SHRINE_YARD]:
		for row: Array in t:
			ks[row[0]] = true
	# the composed rooms' pieces, their groups' and the set pieces' parts (a set's own key is no catalog piece)
	for lays: Array in COMPOSED.values():
		for lay: Dictionary in lays:
			for row: Array in (lay["rows"] as Array):
				ks[row[0]] = true
	for g: Dictionary in TEA_GROUPS.values():
		ks[g["host"]] = true
		if not (g.get("rug", []) as Array).is_empty():
			ks[(g["rug"] as Array)[0]] = true
		for k: String in [str(g.get("top", "")), str(g.get("hang", ""))]:
			if k != "":
				ks[k] = true
		for row: Array in (g["with"] as Array):
			ks[row[0]] = true
	for s: Dictionary in SETS.values():
		for row: Array in (s["parts"] as Array):
			ks[row[0]] = true
	for d_grp: Dictionary in [XaModularInteriors.SHOP_SPECIALTIES, XaModularInteriors.WORKSHOP_CRAFTS, XaModularInteriors.TAVERN_ARCHETYPES]:
		for sp_d: Dictionary in d_grp.values():
			for row: Array in (sp_d.get("table", []) as Array):
				ks[row[0]] = true
	for rows_r: Array in XaModularInteriors.RESIDENTIAL_LIVING.values():
		for row: Array in rows_r:
			ks[row[0]] = true
	# the dressed street (STREET_ROWS, STALL, the canopies and the signs); "@" names a composite, no piece
	for rows: Array in STREET_ROWS.values():
		for row: Array in rows:
			ks[row[1]] = true
	for row: Array in STALL:
		ks[row[0]] = true
	for k: String in CANOPIES:
		ks[k] = true
	for i in range(8):
		ks["xanadu_shop_sign_%d" % i] = true
	ks["xanadu_lantern_post"] = true
	for sk: String in SETS.keys():
		ks.erase(sk)
	for k_v: Variant in ks.keys():
		if str(k_v).begins_with("@"):
			ks.erase(k_v)
	var out: Array = ks.keys()
	out.sort()
	return out


## a kit prototype's `lighting` record (interiorBox, portals, fixtures) from the first kit pack that has it
static func kit_lighting(kit: String, key: String, v: int = 0) -> Dictionary:
	var ck := "%s:%s#%d" % [kit, key, v]
	if _proto_cache.has(ck):
		return _proto_cache[ck]
	var out := {}
	for d: String in KIT_DIRS:
		var path := "%s/%s.glb.json" % [d, kit]
		if not FileAccess.file_exists(path):
			continue
		if not _ib_cache.has(path):
			var slim := {}
			var raw_j: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if raw_j is Dictionary:
				var raw_p: Dictionary = (raw_j as Dictionary).get("prototypes", {})
				for pk_s: Variant in raw_p.keys():
					var pv: Variant = raw_p[pk_s]
					if pv is Dictionary and (pv as Dictionary).has("lighting"):
						slim[str(pk_s)] = (pv as Dictionary)["lighting"]
			_ib_cache[path] = slim
		var protos: Dictionary = _ib_cache[path]
		var lt_found: Dictionary = protos.get("%s#%d" % [key, v], {})
		if lt_found.is_empty():
			lt_found = protos.get(key + "#0", {})
		if lt_found.is_empty() and "~" in key:
			var base := key.get_slice("~", 0)
			lt_found = protos.get("%s#%d" % [base, v], protos.get(base + "#0", {}))
		if not lt_found.is_empty():
			out = lt_found
			break
	_proto_cache[ck] = out
	return out


## the catalog's footprints by key, from the Xanadu pack's json, else the full pack's
static func dims() -> Dictionary:
	if not _dims.is_empty():
		return _dims
	for path: String in [PACK_DIR + "/catalog-props.glb.json", "res://data/vehicles/catalog-props.glb.json"]:
		if not FileAccess.file_exists(path):
			continue
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not doc is Dictionary:
			continue
		var protos: Dictionary = (doc as Dictionary).get("prototypes", {})
		for k: String in protos.keys():
			if k.ends_with("#0") and not _dims.has(k.trim_suffix("#0")):
				var m: Dictionary = protos[k]
				_dims[k.trim_suffix("#0")] = Vector2(float(m.get("w", 0.0)), float(m.get("d", 0.0)))
				_heights[k.trim_suffix("#0")] = float(m.get("h", 0.0))
	for sk: String in SETS.keys():
		_dims[sk] = Vector2(float(SETS[sk]["w"]), float(SETS[sk]["d"]))
		_heights[sk] = float(SETS[sk]["h"])
	return _dims


## a piece's height (its catalog record's h; a set's own)
static func height_of(key: String) -> float:
	dims()
	return float(_heights.get(key, 0.0))


## the doors' swing as keep-outs [u, v, half_u, half_v] in the piece's frame (ground-floor doors only)
static func door_keepouts(lighting: Dictionary, floor_y: float) -> Array:
	var out: Array = []
	for p_v: Variant in (lighting.get("portals", []) as Array):
		var p: Dictionary = p_v
		var pos: Array = p.get("pos", [0, 0, 0])
		if float(pos[1]) > floor_y + 1.2:
			continue
		var hw: float = float(p.get("w", 1.2)) * 0.5 + 0.45
		var across := absf(sin(float(p.get("yaw", 0.0)))) > 0.7
		out.append([float(pos[0]), float(pos[2]), 1.4 if across else hw, hw if across else 1.4])
	return out


const WINDOW_FURN_VIS_M := 44.0
const FURN_ENTRY_PAD_XZ := 1.45
const FURN_ENTRY_PAD_Y := 1.25
const FURN_CUTAWAY_R := 72.0


static func _is_room_windowed(lt: Dictionary, rb: Array, kind: String = "") -> bool:
	if OS.get_cmdline_user_args().has("--no-room-cull"):
		return true
	if kind in ["porch", "loggia", "arcade", "veranda", "balcony", "terrace", "courtyard", "yard"]:
		return true
	var portals: Array = lt.get("portals", [])
	if portals.is_empty():
		return true
	for pd_v: Variant in portals:
		if not (pd_v is Dictionary):
			continue
		var pd: Dictionary = pd_v
		var pk := str(pd.get("kind", ""))
		if not (pk in ["window", "arch", "gate"]):
			continue
		var pos: Array = pd.get("pos", [])
		if pos.size() < 3:
			continue
		var px := float(pos[0])
		var py := float(pos[1])
		var pz := float(pos[2])
		var ph := float(pd.get("h", 1.6))
		if px >= float(rb[0]) - 1.15 and px <= float(rb[3]) + 1.15 \
				and pz >= float(rb[2]) - 1.15 and pz <= float(rb[5]) + 1.15 \
				and py + ph >= float(rb[1]) - 0.35 and py <= float(rb[4]) + 0.35:
			return true
	return false


static func _lot_local_obb(it: Dictionary, lt: Dictionary, L: Dictionary) -> Array:
	var x0 := INF
	var y0 := INF
	var z0 := INF
	var x1 := -INF
	var y1 := -INF
	var z1 := -INF
	for R_v: Variant in (it.get("rooms", []) as Array):
		var R: Dictionary = R_v
		var bx: Array = R.get("box", [])
		if bx.size() >= 4:
			x0 = minf(x0, float(bx[0]))
			z0 = minf(z0, float(bx[1]))
			x1 = maxf(x1, float(bx[2]))
			z1 = maxf(z1, float(bx[3]))
			var ry0 := float(R.get("y", 0.0))
			y0 = minf(y0, ry0)
			y1 = maxf(y1, ry0 + float(R.get("h", 3.0)))
	if x0 < INF:
		return [x0, y0, z0, x1, y1, z1]
	var ib: Array = lt.get("interiorBox", [])
	if ib.size() >= 6:
		return [float(ib[0]), float(ib[1]), float(ib[2]), float(ib[3]), float(ib[4]), float(ib[5])]
	var w := maxf(3.0, float(L.get("w", 8.0)))
	var d := maxf(3.0, float(L.get("d", 8.0)))
	var h := maxf(2.8, float(L.get("h", 6.0)))
	return [-w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5]


## a lot's furnished ground floor: {records: [{key, x, y, z, ry, room, use}], beds: [Vector2 a sleeper],
## dropped: [keys]}; empty records when the piece has no table or no usable interior box
static func plan_lot(L: Dictionary) -> Dictionary:
	if L.has("rx_plan"):
		var rx_f: Script = load("res://royal_xanadu/rx_furnish.gd") as Script
		return rx_f.call("plan_lot", L) as Dictionary
	_cache_mutex.lock()
	var id := str(L.get("id", ""))
	var cache_k := "%s@%.2f,%.2f,%.3f" % [id, float(L.get("x", 0.0)), float(L.get("z", 0.0)), float(L.get("ry", 0.0))] if id != "" else ""
	if cache_k != "" and _plan_cache.has(cache_k):
		var cached := _seated(_plan_cache[cache_k], L)
		_cache_mutex.unlock()
		return cached
	var res := {"records": [], "beds": [], "dropped": []}
	var key := str(L.get("key", ""))
	var v := int(L.get("v", 0))
	var kit_nm := str(L.get("kit", "xanadu"))
	var lt := kit_lighting(kit_nm, key, v)
	var base_key := key.get_slice("~", 0) if "~" in key else key
	var rkey := key if ROOMS.has(key) else (base_key if ROOMS.has(base_key) else "")
	if L.get("exact_room") is Dictionary:
		_exact_into(res, L, L["exact_room"])   # a town's own for this one lot (Erehwon's palace gate, its passage kept clear)
	elif EXACT.has(key):
		_exact_into(res, L, EXACT[key])
	elif XaRooms.walkable(key, v) or key in XaRooms.OWN_WALLS:
		# (the Pleasure Domes draw their own walls: not walkable from the set item's rectangles, but its rooms furnish)
		_rooms_into(res, L, XaRooms.item(key, v), lt)
	elif rkey != "":
		var ib: Array = (lt.get("interiorBox", []) as Array).duplicate()
		if ib.size() >= 6 and float(ib[3]) - float(ib[0]) >= 2.6 and float(ib[5]) - float(ib[2]) >= 2.4:
			var full_ib := ib.duplicate()
			var win_single := _is_room_windowed(lt, full_ib)
			# a compound's box: furnish a room of MAX_ROOM in its back left corner
			ib[3] = minf(float(ib[3]), float(ib[0]) + MAX_ROOM.x)
			ib[5] = minf(float(ib[5]), float(ib[2]) + MAX_ROOM.y)
			if COMPOSED.has(rkey) and str(ROOMS[rkey][1]) == "" and OS.get_environment("XA_COMPOSED") != "0":
				_compose_into(res, L, ib, door_keepouts(lt, float(ib[1])), COMPOSED[rkey], _ceiling(lt, ib))
			else:
				var ways_ctx: Array = L.get("_ways", []) as Array if L.get("_ways") is Array else []
				var single_kind := "shop" if ROOMS[rkey][0] == SHOP_ROOM else ("workshop" if ROOMS[rkey][0] in [SMITHY_ROOM, LOOM_ROOM, DYE_ROOM, TEA_WORKS, FERMENTARY_ROOM] else "living")
				var ov_single := XaModularInteriors.room_table_override(L, single_kind, str(ROOMS[rkey][1]), ways_ctx)
				var use_tab: Array = ov_single if not ov_single.is_empty() else (ROOMS[rkey][0] as Array)
				_plan_into(res, L, ib, door_keepouts(lt, float(ib[1])), use_tab, str(ROOMS[rkey][1]),
					maxi(2, int(L.get("people", 4))))
			if not win_single:
				var lobb := _lot_local_obb({}, lt, L)
				for rb_v: Variant in (res["records"] as Array):
					var rb_d: Dictionary = rb_v
					rb_d["blind"] = true
					rb_d["lot_obb"] = lobb
	if cache_k != "":
		if _plan_cache.size() >= 4096:
			_plan_cache.clear()
		_plan_cache[cache_k] = res
	var seated := _seated(res, L)
	_cache_mutex.unlock()
	return seated


## a cached plan seated at this lot's height: the plan is kept without one (the sim reads the laid lots, the drawing the
## town's, whose heights are the drawn footings), every record's y its floor above the lot's y
static func _seated(res: Dictionary, L: Dictionary) -> Dictionary:
	var out := {"records": [], "beds": res["beds"], "dropped": res["dropped"]}
	var lx := float(L.get("x", 0.0))
	var ly := float(L.get("y", 0.0))
	var lz := float(L.get("z", 0.0))
	var lry := float(L.get("ry", 0.0))
	var lid := "%s@%.1f,%.1f" % [str(L.get("id", L.get("tag", L.get("key", "lot")))), lx, lz]
	for r_v: Variant in (res["records"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		r["y"] = ly + float(r["y_local"])
		if bool(r.get("blind", false)):
			r["lot_id"] = lid
			r["lot_xf"] = [lx, ly, lz, lry]
		(out["records"] as Array).append(r)
	if res.has("lamps"):
		out["lamps"] = []
		for l_v: Variant in (res["lamps"] as Array):
			var l: Dictionary = (l_v as Dictionary).duplicate()
			var a: Array = l["at_local"]
			l["at"] = [float(a[0]), float(L.get("y", 0.0)) + float(a[1]), float(a[2])]
			(out["lamps"] as Array).append(l)
		out["room"] = res["room"]
	return out


## a building whose room is known exactly (its builder's own measures): the rows' u, v are metres in its frame
static func _exact_into(res: Dictionary, L: Dictionary, spec: Dictionary) -> void:
	var box: Array = spec["box"]
	for row_v: Variant in (spec["rows"] as Array):
		var row: Array = row_v
		var p := EsInteriors._to_world(L, float(row[1]), float(row[2]))
		(res["records"] as Array).append({"key": str(row[0]), "x": p.x, "z": p.y, "y_local": float(box[1]),
			"ry": float(L.get("ry", 0.0)) + float(row[3]) * PI * 0.5, "u": float(row[1]), "v": float(row[2]), "q": int(row[3]),
			"room": str(L.get("id", "")), "use": str(row[4]) if row.size() > 4 else ""})


## the house's class: its ROOMS bed class where it has one, else its key's
static func wealth_of(key: String) -> String:
	if ROOMS.has(key) and str(ROOMS[key][1]) in ["poor", "mid", "rich"]:
		return str(ROOMS[key][1])
	if "poor" in key:
		return "poor"
	if "rich" in key or "governor" in key or "palace" in key or "court_house" in key or "dome" in key or "xa_cit_" in key:
		return "rich"
	return "mid"


## a hollow building's open rooms, each by its kind (KINDS) in its own box (XaRooms.room_box), clear of its doors and
## flights (XaRooms.keepouts); the lot's people sleep in its bed kinds' rooms, shared in proportion to their floor
static func _rooms_into(res: Dictionary, L: Dictionary, it: Dictionary, lt: Dictionary = {}) -> void:
	var key := str(L.get("key", ""))
	var wealth := wealth_of(key)
	var lot_obb := _lot_local_obb(it, lt, L)
	var rooms: Array = []
	var bed_area := 0.0
	for R_v: Variant in (it.get("rooms", []) as Array):
		var R: Dictionary = R_v
		if not bool(R.get("open", false)) or not KINDS.has(str(R["kind"])):
			continue
		rooms.append(R)
		if BED_KINDS.has(str(R["kind"])):
			bed_area += _area(R)
	# a dwelling's head-count, else what its sleeping rooms hold
	var people := int(L.get("people", -1))
	if people < 0:
		people = int(round(bed_area * BEDS_PER_M2 * 2.0))
	var left := people
	var bed_left := bed_area
	# the sleeping rooms first; what they cannot hold (a narrow bedroom takes one bed) sleeps in the living rooms
	var order: Array = rooms.filter(func(R: Dictionary) -> bool: return BED_KINDS.has(str(R["kind"])))
	order.append_array(rooms.filter(func(R: Dictionary) -> bool: return not BED_KINDS.has(str(R["kind"]))))
	for R_v: Variant in order:
		var R: Dictionary = R_v
		var kind := str(R["kind"])
		var tv: Variant = KINDS[kind]
		var table: Array = ((tv as Dictionary).get(wealth, []) as Array) if tv is Dictionary else (tv as Array)
		var ways_ctx: Array = L.get("_ways", []) as Array if L.get("_ways") is Array else []
		var ov_table := XaModularInteriors.room_table_override(L, kind, wealth, ways_ctx)
		if not ov_table.is_empty():
			table = ov_table
		var bed_class := ""
		var share := 0
		if BED_KINDS.has(kind) and bed_left > 0.0:
			bed_class = str(BED_KINDS[kind]) if str(BED_KINDS[kind]) != "" else wealth
			share = int(ceil(float(left) * _area(R) / bed_left))
			bed_left -= _area(R)
			left = maxi(0, left - share)
		elif kind in ["living", "cottage", "hall"] and people - (res["beds"] as Array).size() > 0:
			bed_class = wealth
			share = people - (res["beds"] as Array).size()
		var sub := {"records": [], "beds": [], "dropped": []}
		var RL := L.duplicate()
		RL["id"] = "%s.%s" % [str(L.get("id", "")), str(R["id"])]
		var rboxes := XaRooms.room_boxes(R)
		var r_full := XaRooms.room_box(R)
		var room_win := _is_room_windowed(lt, r_full, kind)
		if not room_win and rboxes.size() > 1:
			for rbw: Array in rboxes:
				if _is_room_windowed(lt, rbw, kind):
					room_win = true
					break
		var cells: Array = []
		var cell_rbox: Array = []
		for rb_v: Variant in rboxes:
			var rb: Array = rb_v
			if float(rb[3]) - float(rb[0]) < 1.6 or float(rb[5]) - float(rb[2]) < 1.6:
				continue
			for cb_v: Variant in _cells(rb, kind):
				cells.append(cb_v)
				cell_rbox.append(rb)
		if cells.is_empty():
			# a round room's slices are each too thin: the largest box inside them (XaRooms.inscribed_box)
			var ib := XaRooms.inscribed_box(R)
			# (none of its pieces placed there, the doors' swing over it: the largest box clear of the keepouts, 0.95 m a side
			# and up, a bunk's width along a wall; 2026-12-17, the bunk drum)
			var kp: Array = XaRooms.keepouts(it, R)
			if not ib.is_empty():
				var dry := {"records": [], "beds": [], "dropped": []}
				_plan_into(dry, RL, ib, kp, table, bed_class, share)
				if not (dry["records"] as Array).any(func(r: Variant) -> bool: return _inside_box(r as Dictionary, ib)):
					var need := Vector2.ZERO
					if bed_class != "" and BEDS.has(bed_class):
						var bdm: Vector2 = dims().get(str(BEDS[bed_class][0]), Vector2.ZERO)
						need = Vector2(minf(bdm.x, bdm.y), maxf(bdm.x, bdm.y)) + Vector2(0.1, 0.1)   # (EsInteriors.plan_room keeps 5 cm round a piece)
					var ib2 := XaRooms.inscribed_box(R, 0.95, kp, need, 0.04)
					if not ib2.is_empty():
						ib = ib2
			if not ib.is_empty():
				cells.append(ib)
				cell_rbox.append(ib)
		if cells.is_empty():
			continue
		var keep: Array = XaRooms.keepouts(it, R)
		var Dm := dims()
		var D := dims()
		for ci in range(cells.size()):
			var cb: Array = cells[ci]
			var rb: Array = cell_rbox[ci]
			var ctab: Array = table if ci == 0 else _fill_table(kind, table)
			var CL := RL.duplicate()
			if ci > 0:
				CL["id"] = "%s~%d" % [str(RL["id"]), ci]
			var cell_sub := {"records": [], "beds": [], "dropped": []}
			_plan_into(cell_sub, CL, cb, keep, ctab, bed_class if (share > 0 and ci == 0) else "", share if ci == 0 else 0)
			for r_v: Variant in (cell_sub["records"] as Array):
				var r: Dictionary = r_v
				# a piece larger than its sub-box (plan_room clamps it to the middle, where it still pokes through): dropped
				var dm: Vector2 = D.get(str(r["key"]), Vector2.ZERO)
				var q := int(r["q"])
				var hu: float = (dm.y if q % 2 == 1 else dm.x) * 0.5
				var hv: float = (dm.x if q % 2 == 1 else dm.y) * 0.5
				if not _inside_box(r, rb):
					(res["dropped"] as Array).append(str(r["key"]))
					if str(r.get("use", "")) == "bed":
						cell_sub["beds"] = (cell_sub["beds"] as Array).filter(func(p: Vector2) -> bool: return p.distance_to(Vector2(float(r["x"]), float(r["z"]))) > 1.2)
					continue
				r["box"] = rb
				r["rid"] = str(R["id"])
				if not room_win:
					r["blind"] = true
					r["lot_obb"] = lot_obb
				(sub["records"] as Array).append(r)
				keep = keep + [[float(r["u"]), float(r["v"]), hu + 0.05, hv + 0.05]]
			(sub["beds"] as Array).append_array(cell_sub["beds"])
			(sub["dropped"] as Array).append_array(cell_sub["dropped"])
		(res["records"] as Array).append_array(sub["records"])
		(res["beds"] as Array).append_array(sub["beds"])
		(res["dropped"] as Array).append_array(sub["dropped"])


## a planned piece inside its box [u0, y0, v0, u1, y1, v1] (plan_room clamps a larger one to the middle, where it pokes through)
static func _inside_box(r: Dictionary, rb: Array) -> bool:
	var dm: Vector2 = dims().get(str(r["key"]), Vector2.ZERO)
	var q := int(r["q"])
	var hu: float = (dm.y if q % 2 == 1 else dm.x) * 0.5
	var hv: float = (dm.x if q % 2 == 1 else dm.y) * 0.5
	return not (float(r["u"]) - hu < float(rb[0]) - 0.01 or float(r["u"]) + hu > float(rb[3]) + 0.01
		or float(r["v"]) - hv < float(rb[2]) - 0.01 or float(r["v"]) + hv > float(rb[5]) + 0.01)


static func _area(R: Dictionary) -> float:
	if R.has("rects"):
		var a := 0.0
		for q_v: Variant in (R["rects"] as Array):
			var q: Array = q_v
			a += maxf(0.0, float(q[2]) - float(q[0])) * maxf(0.0, float(q[3]) - float(q[1]))
		if a > 0.0:
			return a
	var b: Array = R["box"]
	return (float(b[2]) - float(b[0])) * (float(b[3]) - float(b[1]))


## a great room (a palace hall, the Pleasure Dome's harem, a 30 m dining hall) is furnished cell by cell, each cell about a
## MAX_ROOM: the room's own table in the cell at the middle of its back wall, the others a fill (2026-12-11: one table
## spread over 700 m2 left the citadel's halls and the Dome's rooms looking empty). A sleeping room keeps one box.
const CELL_ROOM := Vector2(12.0, 10.0)
const LOUNGE_FILL := [
	["xanadu_court_carpet", 0.5, 0.5, 0], ["xanadu_court_dining_couch", 0.5, 0.0, 0], ["xanadu_court_sorbet_table", 0.5, 0.45, 0],
	["xanadu_court_floor_cushions", 0.2, 0.7, 0], ["xanadu_court_floor_cushions", 0.8, 0.7, 0], ["xanadu_court_lamp_tree", 0.0, 0.0, 0],
]
const FEAST_FILL := [
	["xanadu_court_carpet", 0.5, 0.5, 0], ["xanadu_court_dining_couch", 0.0, 0.5, 1], ["xanadu_court_dining_couch", 1.0, 0.5, 3],
	["xanadu_court_sorbet_table", 0.5, 0.5, 0], ["xanadu_court_lamp_tree", 0.5, 0.0, 0],
]
const HALL_FILL := [
	["xanadu_court_carpet", 0.5, 0.5, 0], ["xanadu_court_masnad", 0.0, 0.5, 1], ["xanadu_court_masnad", 1.0, 0.5, 3],
	["xanadu_court_lamp_tree", 0.5, 0.0, 0], ["xanadu_court_censer", 0.5, 1.0, 0],
]


static func _cells(ib: Array, kind: String) -> Array:
	var w: float = float(ib[3]) - float(ib[0])
	var d: float = float(ib[5]) - float(ib[2])
	if BED_KINDS.has(kind) or (w <= MAX_ROOM.x and d <= MAX_ROOM.y):
		return [ib]
	var nx := maxi(1, int(ceil(w / CELL_ROOM.x)))
	var nz := maxi(1, int(ceil(d / CELL_ROOM.y)))
	var cw := w / float(nx)
	var cd := d / float(nz)
	var out: Array = []
	var mid := nx / 2
	for iz in range(nz):
		for ix in range(nx):
			var c := [float(ib[0]) + cw * ix, float(ib[1]), float(ib[2]) + cd * iz, float(ib[0]) + cw * (ix + 1), float(ib[4]),
				float(ib[2]) + cd * (iz + 1)]
			if iz == 0 and ix == mid:
				out.push_front(c)
			else:
				out.append(c)
	return out


static func _fill_table(kind: String, table: Array) -> Array:
	if kind == "xc_dome_feast" or kind == "xc_dining":
		return FEAST_FILL
	if kind in ["xc_audience", "xc_hall", "xc_reception", "xc_gifts", "audience", "hall"]:
		return HALL_FILL
	if kind.begins_with("xc_") or table == PLEASURE_COURT or table == HAREM_ROOM or table == BAY_PAVILION:
		return LOUNGE_FILL
	return table


## a hall's program: `hall` names a table in HALLS; `cfg` is the build_hall cfg (origin, w, d, back_wall);
## `taken` world [x, z, half_x, half_z] already placed (the hand-laid pieces and pools)
static func plan_hall(hall: String, cfg: Dictionary, taken: Array = []) -> Dictionary:
	var res := {"records": [], "beds": [], "dropped": []}
	var o: Vector3 = cfg["origin"]
	var w: float = float(cfg["w"])
	var d: float = float(cfg["d"])
	var back := str(cfg.get("back_wall", "north"))
	var ry := 0.0
	var hx := w * 0.5 - 0.72
	var hz := d * 0.5 - 0.72
	match back:
		"south":
			ry = PI
		"west":
			ry = PI * 0.5
		"east":
			ry = -PI * 0.5
	if back == "west" or back == "east":
		var t := hx
		hx = hz
		hz = t
	var L := {"id": str(cfg.get("name", hall)), "x": o.x, "z": o.z, "y": o.y, "ry": ry}
	# inside the pillar line and off the back wall's mural (0.42 wall, 0.3 mural)
	var ib := [-hx + 0.55, 0.03, -hz + 0.55, hx - 0.55, float(cfg.get("h", 5.0)), hz - 0.5]
	var occ: Array = []
	for t_v: Variant in taken:
		var t: Array = t_v
		var dx: float = float(t[0]) - o.x
		var dz: float = float(t[1]) - o.z
		# world -> the hall's frame (the inverse of EsInteriors._to_world)
		var u := dx * cos(ry) - dz * sin(ry)
		var v := dx * sin(ry) + dz * cos(ry)
		var swap := absf(sin(ry)) > 0.7
		occ.append([u, v, float(t[3]) if swap else float(t[2]), float(t[2]) if swap else float(t[3])])
	# the front steps' doorway (a 5.6 m gap in the pillars, `build_hall`)
	occ.append([0.0, hz, 2.8, 1.6])
	_plan_into(res, L, ib, occ, HALLS.get(hall, []), "", 0)
	return res


static func _plan_into(res: Dictionary, L: Dictionary, ib: Array, occupied: Array, table: Array, bed_class: String,
		people: int) -> void:
	var D := dims()
	var occ: Array = occupied.duplicate()
	var rows: Array = []
	var bed_key := ""
	var per_bed := 1
	if bed_class != "" and BEDS.has(bed_class):
		bed_key = str(BEDS[bed_class][0])
		per_bed = int(BEDS[bed_class][1])
		var n_beds: int = int(ceil(float(people) / float(per_bed)))
		# a room too shallow for a bed laid head to the back wall (a 2.2 m upper room beside the stairwell) takes its
		# beds turned a quarter, along the back wall; one too narrow for a bed along a side wall, head to the back
		var bd: Vector2 = D.get(bed_key, Vector2(1, 2))
		var du: float = float(ib[3]) - float(ib[0])
		var dv: float = float(ib[5]) - float(ib[2])
		for i in range(mini(n_beds, BED_SLOTS.size())):
			var s: Array = BED_SLOTS[i]
			var q := int(s[2])
			if q % 2 == 0 and bd.y > dv and bd.y <= du:
				q = 3 if float(s[0]) >= 1.0 else 1
			elif q % 2 == 1 and bd.y > du and bd.y <= dv:
				q = 0
			rows.append([bed_key, s[0], s[1], q])
	# beds first (the sim's sleepers lie on them), then the room's table
	var miss: Array = []
	var bed_recs := EsInteriors.plan_room(L, ib, _to_walls(rows), D, occ, miss)
	_occupy(occ, bed_recs, D, bed_key)
	# the beds a crowded room could not take as laid (a cottage's wall run cut by its flight): turned a quarter
	if bed_recs.size() < rows.size():
		var turned: Array = []
		for i in range(bed_recs.size(), rows.size()):
			var row: Array = (rows[i] as Array).duplicate()
			row[3] = (3 if float(row[1]) >= 1.0 else 1) if int(row[3]) % 2 == 0 else 0
			turned.append(row)
		miss = []
		var more := EsInteriors.plan_room(L, ib, _to_walls(turned), D, occ, miss)
		_occupy(occ, more, D, bed_key)
		bed_recs.append_array(more)
	if bed_recs.is_empty() and not rows.is_empty() and bed_class in ["rich", "mid"]:
		# the cot last (1.95 m): a 2.0 m upper room takes no other once the catalog's common bed grew to 2.02 m (2026-12-13)
		for fb_cls: String in (["mid", "poor", "cot"] if bed_class == "rich" else ["poor", "cot"]):
			var fb_key := str(BEDS[fb_cls][0])
			var fb_rows: Array = []
			for q_try: int in [0, 1, 3]:
				fb_rows.append([fb_key, 0.0 if q_try != 3 else 1.0, 0.0 if q_try == 0 else 0.5, q_try])
			var fb_miss: Array = []
			var fb_placed := EsInteriors.plan_room(L, ib, _to_walls(fb_rows.slice(0, 1)), D, occ, fb_miss)
			if fb_placed.is_empty():
				fb_placed = EsInteriors.plan_room(L, ib, _to_walls(fb_rows.slice(1, 2)), D, occ, fb_miss)
			if not fb_placed.is_empty():
				bed_key = fb_key
				per_bed = int(BEDS[fb_cls][1])
				_occupy(occ, fb_placed, D, bed_key)
				bed_recs.append_array(fb_placed)
				miss = []
				break
	(res["dropped"] as Array).append_array(miss)
	var rugs: Array = []
	var rest: Array = []
	for row_v: Variant in table:
		if str((row_v as Array)[0]) in RUGS:
			rugs.append(row_v)
		else:
			rest.append(row_v)
	for r_v: Variant in EsInteriors.plan_room(L, ib, _to_walls(rest), D, occ, res["dropped"]):
		bed_recs.append(r_v)
	# the rugs: clear only of the doors' swing (`occupied`) and of each other
	for r_v: Variant in EsInteriors.plan_room(L, ib, _to_walls(rugs), D, occupied, res["dropped"]):
		bed_recs.append(r_v)
	for r_v: Variant in bed_recs:
		var r: Dictionary = r_v
		r["y"] = float(L.get("y", 0.0)) + float(r["y_local"])
		r["room"] = str(L.get("id", ""))
		r["use"] = "bed" if str(r["key"]) == bed_key else ""
		(res["records"] as Array).append(r)
		if str(r["key"]) == bed_key:
			# a sleeper a place on the bed: side by side across a double's width, one over the other on a bunk
			var ry: float = float(r["ry"])
			var across := Vector2(cos(ry), -sin(ry))
			var c := Vector2(float(r["x"]), float(r["z"]))
			for k in range(per_bed):
				var off: float = 0.0 if (per_bed == 1 or bed_class == "bunk") else (float(k) - 0.5) * 0.5
				(res["beds"] as Array).append(c + across * off)
	if not OS.get_cmdline_user_args().has("--no-modular-clutter"):
		var extra_clutter := XaModularInteriors.enrich_room_records(L, ib, bed_recs, occupied, D, _heights)
		if not extra_clutter.is_empty():
			(res["records"] as Array).append_array(extra_clutter)


## FNV-1a of a string: the composed rooms' seed (a lot's id with a salt; never a count of earlier draws)
static func _hash(s: String) -> int:
	var h := 2166136261
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	# murmur3's finaliser: salts that differ only in their last character ("on1", "on2") land far apart
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	h = (h * 0xC2B2AE35) & 0xFFFFFFFF
	h ^= h >> 16
	return h


## a fraction in [0, 1) from a lot's id and a salt
static func _unit(id: String, salt: String) -> float:
	return float(_hash(id + "|" + salt) & 0xFFFFFF) / 16777216.0


## the ground storey's ceiling over the interior box (its lowest light fixture's ceilY, else 3 m over the floor)
static func _ceiling(lt: Dictionary, ib: Array) -> float:
	var c := INF
	for f_v: Variant in (lt.get("fixtures", []) as Array):
		var f: Dictionary = f_v
		if f.has("ceilY") and float(f.get("floorY", 0.0)) <= float(ib[1]) + 1.0 and float(f["ceilY"]) > float(ib[1]) + 2.2:
			c = minf(c, float(f["ceilY"]))
	return minf(c, float(ib[4])) if c != INF else float(ib[1]) + 3.0


## a piece's half extents in the room's frame at quarter turn q
static func _half(D: Dictionary, key: String, q: int, pad: float = 0.0) -> Vector2:
	var dm: Vector2 = D.get(key, Vector2(0.6, 0.6))
	return Vector2((dm.y if q % 2 == 1 else dm.x) * 0.5 + pad, (dm.x if q % 2 == 1 else dm.y) * 0.5 + pad)


static func _clear(taken: Array, u: float, v: float, h: Vector2) -> bool:
	for o_v: Variant in taken:
		var o: Array = o_v
		if absf(u - float(o[0])) < h.x + float(o[2]) and absf(v - float(o[1])) < h.y + float(o[3]):
			return false
	return true


static func _crec(L: Dictionary, key: String, u: float, v: float, q: int, y_local: float, turn: float, layer: String) -> Dictionary:
	var p := EsInteriors._to_world(L, u, v)
	var r := {"key": key, "x": p.x, "z": p.y, "y_local": y_local, "ry": float(L.get("ry", 0.0)) + float(q) * PI * 0.5 + turn,
		"u": u, "v": v, "q": q, "room": str(L.get("id", "")), "use": ""}
	if layer != "":
		r["layer"] = layer
	return r


## a composed room (COMPOSED): the lot's seed picks the layout and its mirror; the rows are set flush where they are
## given, each group as one footprint round its host (slid up to 1.5 m to clear what is placed, else dropped whole), its rug
## under it, its set on the host's top and its lantern from the ceiling; the walking line from the door to the focus and
## the doors' swing stay clear. res gains lamps (LAMPS, a light a lamp the room's pieces carry) and room (the lamp pool's).
static func _compose_into(res: Dictionary, L: Dictionary, ib: Array, doors: Array, layouts: Array, ceil_y: float) -> void:
	var id := str(L.get("id", ""))
	var D := dims()
	var lay: Dictionary = layouts[_hash(id + "|layout") % layouts.size()]
	var mir := -1.0 if _unit(id, "mirror") < 0.5 else 1.0
	var uc := (float(ib[0]) + float(ib[3])) * 0.5
	var y0 := float(ib[1])
	var taken: Array = doors.duplicate()
	# what the kit piece itself stands there (its daises, mats, columns): no piece and no rug on it
	for k_v: Variant in (KIT_TAKEN.get(str(L.get("key", "")).get_slice("~", 0), []) as Array):
		var k: Array = k_v
		taken.append([(float(k[0]) + float(k[2])) * 0.5, (float(k[1]) + float(k[3])) * 0.5,
			(float(k[2]) - float(k[0])) * 0.5 + 0.05, (float(k[3]) - float(k[1])) * 0.5 + 0.05])
	var rugs: Array = taken.duplicate()
	var recs: Array = []
	var dropped: Array = res["dropped"]
	# the walking line: the door's middle to the focus's front edge
	var focus: Array = (lay["rows"] as Array)[0]
	var v_focus := float(ib[2]) + _half(D, str(focus[0]), int(focus[3])).y * 2.0
	var aisle := [uc, (v_focus + float(ib[5])) * 0.5, float(lay["aisle"]), (float(ib[5]) - v_focus) * 0.5]
	var mq := func(q: int) -> int: return (4 - q) % 4 if mir < 0.0 and q % 2 == 1 else q
	for row_v: Variant in (lay["rows"] as Array):
		var row: Array = row_v
		var key := str(row[0])
		var q: int = mq.call(int(row[3]))
		var h := _half(D, key, q, 0.05)
		var u := clampf(uc + mir * float(row[1]), float(ib[0]) + h.x, float(ib[3]) - h.x)
		var v := clampf(float(ib[2]) + float(row[2]), float(ib[2]) + h.y, float(ib[5]) - h.y)
		var ok := false
		for step in range(0, 9):
			var k: int = (step + 1) / 2 * (1 if step % 2 == 1 else -1)
			for axis in range(2):
				var cu := clampf(u + (float(k) * 0.3 if axis == 0 else 0.0), float(ib[0]) + h.x, float(ib[3]) - h.x)
				var cv := clampf(v + (float(k) * 0.3 if axis == 1 else 0.0), float(ib[2]) + h.y, float(ib[5]) - h.y)
				if _clear(taken, cu, cv, h) and (row == focus or _clear([aisle], cu, cv, h)):
					u = cu
					v = cv
					ok = true
					break
			if ok:
				break
		if not ok:
			dropped.append(key)
			continue
		taken.append([u, v, h.x, h.y])
		recs.append(_crec(L, key, u, v, q, y0, 0.0, ""))
	taken.append(aisle)
	var gi := 0
	for grow_v: Variant in (lay["groups"] as Array):
		var grow: Array = grow_v
		gi += 1
		var G: Dictionary = TEA_GROUPS[str(grow[0])]
		var gq := int(grow[3])
		var a := float(gq) * PI * 0.5
		# the members in the room's frame, relative to the host: [key, du, dv, q, loose]
		var mem: Array = [[str(G["host"]), 0.0, 0.0, gq, false]]
		for w_v: Variant in (G["with"] as Array):
			var w: Array = w_v
			var du := float(w[1]) * cos(a) + float(w[2]) * sin(a)
			var dv := -float(w[1]) * sin(a) + float(w[2]) * cos(a)
			mem.append([str(w[0]), du, dv, (int(w[3]) + gq) % 4, bool(w[4])])
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for m_v: Variant in mem:
			var m: Array = m_v
			m[1] = float(m[1]) * mir
			m[3] = mq.call(int(m[3]))
			var h := _half(D, str(m[0]), int(m[3]), 0.05)
			lo = Vector2(minf(lo.x, float(m[1]) - h.x), minf(lo.y, float(m[2]) - h.y))
			hi = Vector2(maxf(hi.x, float(m[1]) + h.x), maxf(hi.y, float(m[2]) + h.y))
		var gu := clampf(uc + mir * float(grow[1]), float(ib[0]) - lo.x, float(ib[3]) - hi.x)
		var gv := clampf(float(ib[2]) + float(grow[2]), float(ib[2]) - lo.y, float(ib[5]) - hi.y)
		var found := false
		for step in range(0, 13):
			var k: int = (step + 1) / 2 * (1 if step % 2 == 1 else -1)
			for axis in range(2):
				var cu := clampf(gu + (float(k) * 0.25 if axis == 0 else 0.0), float(ib[0]) - lo.x, float(ib[3]) - hi.x)
				var cv := clampf(gv + (float(k) * 0.25 if axis == 1 else 0.0), float(ib[2]) - lo.y, float(ib[5]) - hi.y)
				var all_clear := true
				for m_v: Variant in mem:
					var m: Array = m_v
					if not _clear(taken, cu + float(m[1]), cv + float(m[2]), _half(D, str(m[0]), int(m[3]), 0.05)):
						all_clear = false
						break
				if all_clear:
					gu = cu
					gv = cv
					found = true
					break
			if found:
				break
		if not found:
			for m_v: Variant in mem:
				dropped.append(str((m_v as Array)[0]))
			continue
		var mi := 0
		for m_v: Variant in mem:
			var m: Array = m_v
			var mu := gu + float(m[1])
			var mv := gv + float(m[2])
			var h := _half(D, str(m[0]), int(m[3]), 0.05)
			taken.append([mu, mv, h.x, h.y])
			var turn := 0.0
			if bool(m[4]):
				var f := _unit(id, "turn%d.%d" % [gi, mi])
				turn = deg_to_rad(lerpf(3.0, LOOSE_TURN, absf(f * 2.0 - 1.0)) * (1.0 if f >= 0.5 else -1.0))
			recs.append(_crec(L, str(m[0]), mu, mv, int(m[3]), y0, turn, ""))
			mi += 1
		var host := str(G["host"])
		# the group's own rug, clear only of the doors, the kit's pieces and the other rugs
		var rg: Array = G.get("rug", [])
		if not rg.is_empty():
			var rq: int = mq.call((int(rg[1]) + gq) % 4)
			var rdu := (float(rg[2]) * cos(a) + float(rg[3]) * sin(a)) * mir
			var rdv := -float(rg[2]) * sin(a) + float(rg[3]) * cos(a)
			var rh := _half(D, str(rg[0]), rq)
			var ru := clampf(gu + rdu, float(ib[0]) + rh.x, float(ib[3]) - rh.x)
			var rv := clampf(gv + rdv, float(ib[2]) + rh.y, float(ib[5]) - rh.y)
			if _clear(rugs, ru, rv, rh):
				rugs.append([ru, rv, rh.x, rh.y])
				recs.append(_crec(L, str(rg[0]), ru, rv, rq, y0, 0.0, ""))
			else:
				dropped.append(str(rg[0]))
		if str(G.get("top", "")) != "":
			recs.append(_crec(L, str(G["top"]), gu, gv, gq, y0 + height_of(host), 0.0, "surface"))
		if str(G.get("hang", "")) != "":
			var hk := str(G["hang"])
			# hung from the ceiling, its lowest lamp at 1.75 m at least (a seated drinker's head clears it, a walker's too)
			var hy := maxf(ceil_y - height_of(hk), y0 + 1.75)
			# over the group's middle (a bench's group: over its tea table, not the bench at the wall), inside the room
			var lh := _half(D, hk, 0)
			var hu := clampf(gu + (lo.x + hi.x) * 0.5, float(ib[0]) + lh.x, float(ib[3]) - lh.x)
			var hv := clampf(gv + (lo.y + hi.y) * 0.5, float(ib[2]) + lh.y, float(ib[5]) - lh.y)
			recs.append(_crec(L, hk, hu, hv, 0, hy, deg_to_rad(_unit(id, "hang%d" % gi) * 90.0), "ceiling"))
	# the kit's own hosts dressed in place (a dais's table and tea, a lantern over it): no floor test
	var oi := 0
	for on_v: Variant in (lay.get("on", []) as Array):
		var on: Array = on_v
		oi += 1
		var choices: Array = on[0]
		var key := str(choices[int(_unit(id, "on%d" % oi) * float(choices.size())) % choices.size()])
		if key == "":
			continue
		var y := maxf(ceil_y - height_of(key), y0 + 1.75) if str(on[4]) == "ceiling" else y0 + float(on[4])
		var turn := deg_to_rad(_unit(id, "onturn%d" % oi) * 90.0) if str(on[5]) == "ceiling" else 0.0
		recs.append(_crec(L, key, uc + mir * float(on[1]), float(ib[2]) + float(on[2]), mq.call(int(on[3])), y, turn, str(on[5])))
	var lamps: Array = []
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if not LAMPS.has(str(r["key"])):
			continue
		var e: Array = LAMPS[str(r["key"])]
		var ry := float(r["ry"])
		var fw := float(e[5])
		lamps.append({"at_local": [float(r["x"]) + fw * sin(ry), float(r["y_local"]) + float(e[0]), float(r["z"]) + fw * cos(ry)],
			"amp": float(e[1]), "color": str(e[2]), "radius": float(e[3]), "hours": e[4], "kind": "bulb", "room": id,
			"key": str(r["key"])})
	(res["records"] as Array).append_array(recs)
	res["lamps"] = lamps
	res["room"] = {"id": id, "box": ib.duplicate(), "ceil": ceil_y, "layout": str(lay["name"]), "mirror": mir < 0.0}


## mark placed beds taken (their footprint with a 5 cm margin), so later pieces keep off them
static func _occupy(occ: Array, recs: Array, D: Dictionary, bed_key: String) -> void:
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var hu: float = (D.get(bed_key, Vector2(1, 2)) as Vector2).x * 0.5 + 0.05
		var hv: float = (D.get(bed_key, Vector2(1, 2)) as Vector2).y * 0.5 + 0.05
		var q := int(r["q"])
		occ.append([float(r["u"]), float(r["v"]), hv if q % 2 == 1 else hu, hu if q % 2 == 1 else hv])


## a fraction of 0 or 1 means against that wall: `plan_room` lerps between the box's edges less 0.6 m and then clamps by
## the piece's half size, so -1 and 2 land a piece flush on the wall instead of 0.6 m off it
static func _to_walls(table: Array) -> Array:
	var out: Array = []
	for row_v: Variant in table:
		var row: Array = (row_v as Array).duplicate()
		for i in [1, 2]:
			if float(row[i]) <= 0.0:
				row[i] = -1.0
			elif float(row[i]) >= 1.0:
				row[i] = 2.0
		out.append(row)
	return out


## a lot's footprint as a world rectangle test: is (x, z) within `pad` of the lot's w x d?
static func _in_lot(L: Dictionary, x: float, z: float, pad: float) -> bool:
	var ry: float = float(L.get("ry", 0.0))
	var dx: float = x - float(L["x"])
	var dz: float = z - float(L["z"])
	var u := dx * cos(ry) - dz * sin(ry)
	var v := dx * sin(ry) + dz * cos(ry)
	return absf(u) < float(L.get("w", 8.0)) * 0.5 + pad and absf(v) < float(L.get("d", 8.0)) * 0.5 + pad


## street furniture for a town: the square's rings round `square`, the caravan halt's yard round `halt`, the yards of its
## wayside shrines, and (given the laid plan's `ways`) the dressed street: every lot fronting one of `way_ids` gets its
## trade's rows (STREET_ROWS). A piece is kept only off every lot (the square's and the halt's 1 m clear, a front's own
## pieces by half their reach), off the ways (a front's pieces), off the given points (`keep_clear`, the sim's), off what is
## placed, and on ground that varies under 0.45 m across its footprint. Returns records (each with `when`, its group: ""
## always), goods (a stall's top: {goods_of, slot, x, y, z, ry, when}), lamps (the lamp pool's, a post's lantern each),
## skipped keys, and fronts ({id, key, way, gap}: the lots dressed)
static func plan_streets(lots: Array, ground: RefCounted, square: Vector2, halt: Vector2 = Vector2.INF,
		keep_clear: Array = [], ways: Array = [], way_ids: Array = []) -> Dictionary:
	var out := {"records": [], "skipped": [], "goods": [], "lamps": [], "fronts": []}
	var cands: Array = []
	# the square: its stalls tied to the nearest shop with goods
	var shops: Array = lots.filter(func(L: Dictionary) -> bool: return str(L.get("key", "")) in ["xa_shops", "xa_shop_turk_b"])
	for i in range(SQUARE_PROPS.size()):
		var row: Array = SQUARE_PROPS[i]
		var a := deg_to_rad(float(row[2]))
		var p := square + Vector2(cos(a), sin(a)) * float(row[1])
		var ry := 0.0
		if bool(row[3]):
			# its front (+z) toward the middle
			var to := square - p
			ry = atan2(to.x, to.y)
		var c := {"key": str(row[0]), "p": p, "ry": ry, "room": "square", "when": "", "pad": 1.0, "seed": "square|%d" % i}
		if c["key"] == "@stall":
			var best := ""
			var bd := INF
			for L_v: Variant in shops:
				var d := p.distance_to(Vector2(float(L_v["x"]), float(L_v["z"])))
				if d < bd:
					bd = d
					best = str(L_v["id"])
			c["of"] = best
		cands.append(c)
	if halt != Vector2.INF:
		for row: Array in HALT_PROPS:
			cands.append({"key": str(row[0]), "p": halt + Vector2(float(row[1]), float(row[2])), "ry": float(row[3]),
				"room": "halt", "when": "", "pad": 1.0, "seed": ""})
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("key", "")) != "xa_wayside_shrine":
			continue
		var ry: float = float(L.get("ry", 0.0))
		for row: Array in SHRINE_YARD:
			var u: float = float(row[1])
			var v: float = float(L.get("d", 5.0)) * 0.5 + float(row[2])
			var p := Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))
			cands.append({"key": str(row[0]), "p": p, "ry": ry + PI, "room": str(L["id"]), "when": "", "pad": 1.0, "seed": ""})
	cands.append_array(_frontage_cands(lots, ways, way_ids, out["fronts"]))
	var placed: Array = []
	var signs: Array = []
	for c_v: Variant in cands:
		_place_street(c_v, lots, ground, ways, keep_clear, placed, signs, out)
	return out


## the frontage's candidates: each lot fronting a dressed way (its front's middle within 30 m of the way's line, the way
## ahead of it), its trade's rows; the door's line and the sim's front spots kept clear here, the rest in _place_street
static func _frontage_cands(lots: Array, ways: Array, way_ids: Array, fronts: Array) -> Array:
	var cands: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var key := str(L.get("key", ""))
		if not STREET_ROWS.has(key):
			continue
		var ry := float(L.get("ry", 0.0))
		var n := Vector2(sin(ry), cos(ry))
		var hd := float(L.get("d", 8.0)) * 0.5
		var fc := Vector2(float(L["x"]), float(L["z"])) + n * hd
		var best := {}
		for wi: int in way_ids:
			if wi >= ways.size():
				continue
			var W: Dictionary = ways[wi]
			var q := _way_nearest(W, fc)
			var d := fc.distance_to(q)
			if d < 30.0 and d > 0.01 and n.dot((q - fc) / d) > 0.85 and (best.is_empty() or d < float(best["d"])):
				best = {"way": wi, "d": d, "gap": d - float(W.get("w", 8.0)) * 0.5}
		if best.is_empty():
			continue
		var gap := float(best["gap"])
		fronts.append({"id": str(L["id"]), "key": key, "way": int(best["way"]), "gap": gap})
		for row: Array in (STREET_ROWS[key] as Array):
			var band := str(row[0])
			for side in ([1, -1] if bool(row[6]) else [1]):
				var along := float(row[2]) * float(side)
				var c := {"key": str(row[1]), "room": str(L["id"]), "pad": 0.0, "lot": L, "band": band,
					"seed": "%s|%s|%.1f|%d" % [str(L["id"]), str(row[1]), float(row[2]), side]}
				var when := str(row[5])
				if band == "sign":
					var M: Dictionary = SIGN_MOUNT.get(key, {})
					if M.is_empty():
						continue
					var al: Array = M["along"]
					var u := float(al[clampi(int(L.get("v", 0)), 0, al.size() - 1)])
					c["p"] = EsInteriors._to_world(L, u, float(M["v"]))
					c["ry"] = ry
					c["y"] = float(L.get("y", 0.0)) + float(M["y"])
					c["emblem"] = int(M["emblem"])
					c["when"] = ""
					cands.append(c)
					continue
				var o := gap - float(row[3]) if band == "kerb" else float(row[3])
				if absf(along) < DOOR_LINE:
					continue
				if o > float(SIM_FRONT[0]) and o < float(SIM_FRONT[1]) and absf(along) < float(SIM_FRONT[2]):
					continue
				c["p"] = EsInteriors._to_world(L, along, hd + o)
				c["ry"] = ry + float(row[4]) * PI * 0.5
				c["when"] = when.replace("open", "open:" + str(L["id"]))
				c["pad"] = 0.5
				c["of"] = str(L["id"])
				c["way_check"] = true
				cands.append(c)
	return cands


## the nearest point of a laid way's centre line to p
static func _way_nearest(W: Dictionary, p: Vector2) -> Vector2:
	var pts: Array = W.get("pts", [])
	var best := Vector2.INF
	for i in range(pts.size() - 1):
		var a := Vector2(float(pts[i][0]), float(pts[i][1]))
		var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
		var ab := b - a
		var t := clampf((p - a).dot(ab) / maxf(1e-6, ab.length_squared()), 0.0, 1.0)
		var q := a + ab * t
		if best == Vector2.INF or p.distance_squared_to(q) < p.distance_squared_to(best):
			best = q
	return best


## a placement's own draws: core/rand's twin seeded from its identity (its lot, its row's key and along, its side)
static func _street_rand(seed_id: String) -> KRand.Stream:
	return KRand.Stream.new(KRand.child(0x45524557, seed_id))


## one candidate checked and, if it stands, laid: a stall as its parts (STALL), a lantern post with its lantern and lamp,
## a sign as the board no other within SIGN_SIGHT carries
static func _place_street(c: Dictionary, lots: Array, ground: RefCounted, ways: Array, keep_clear: Array, placed: Array,
		signs: Array, out: Dictionary) -> void:
	var D := dims()
	var key: String = c["key"]
	var p: Vector2 = c["p"]
	var ry: float = c["ry"]
	var rnd := _street_rand(str(c["seed"])) if str(c["seed"]) != "" else null
	if key == "@sign":
		var e := int(c["emblem"])
		var pick := ""
		for k in [e, e + 4]:
			var sk := "xanadu_shop_sign_%d" % k
			var near := false
			for s_v: Variant in signs:
				if str(s_v[0]) == sk and p.distance_to(s_v[1]) < SIGN_SIGHT:
					near = true
			if not near:
				pick = sk
				break
		if pick == "":
			(out["skipped"] as Array).append("xanadu_shop_sign")
			return
		signs.append([pick, p])
		(out["records"] as Array).append({"key": pick, "x": p.x, "y": float(c["y"]), "z": p.y, "ry": ry, "room": c["room"],
			"use": "", "when": "", "layer": "wall", "band": "sign"})
		return
	var stall := key == "@stall"
	var dm: Vector2 = Vector2(2.4, 1.6) if stall else D.get(key, Vector2(1.5, 1.5))
	var rad := STALL_RAD if stall else maxf(dm.x, dm.y) * 0.5
	var ok := true
	var pad := float(c.get("pad", 1.0))
	for L_v: Variant in lots:
		if _in_lot(L_v, p.x, p.y, rad * 0.5 if c.has("lot") else rad + pad):
			ok = false
			break
	if ok and bool(c.get("way_check", false)):
		for W_v: Variant in ways:
			var W: Dictionary = W_v
			if p.distance_to(_way_nearest(W, p)) < float(W.get("w", 8.0)) * 0.5 + rad * 0.6:
				ok = false
				break
	if ok:
		for o_v: Variant in placed:
			var o: Array = o_v
			if p.distance_to(o[0]) < rad + float(o[1]) + 0.3:
				ok = false
				break
	if ok:
		for k_v: Variant in keep_clear:
			if p.distance_to(k_v) < rad + 1.0:
				ok = false
				break
	var y := 0.0
	if ok and ground != null:
		var hs: Array = []
		for s in [Vector2.ZERO, Vector2(dm.x * 0.5, dm.y * 0.5), Vector2(-dm.x * 0.5, dm.y * 0.5),
				Vector2(dm.x * 0.5, -dm.y * 0.5), Vector2(-dm.x * 0.5, -dm.y * 0.5)]:
			var w := p + (s as Vector2).rotated(-ry)
			hs.append(float(ground.call("height_at", w.x, w.y)))
		if (hs.max() as float) - (hs.min() as float) > 0.45:
			ok = false
		# seated on its lowest corner, so no foot floats
		y = hs.min()
	if not ok:
		(out["skipped"] as Array).append(key)
		return
	placed.append([p, rad])
	var band := str(c.get("band", c["room"]))
	if not stall:
		var turn := 0.0
		if rnd != null and key in ["xanadu_common_bench", "xanadu_common_planter", "xanadu_common_stool"]:
			turn = deg_to_rad(rnd.range_f(-6.0, 6.0))
		(out["records"] as Array).append({"key": key, "x": p.x, "y": y, "z": p.y, "ry": ry + turn, "room": c["room"], "use": "",
			"when": str(c["when"]), "band": band})
		if key == "xanadu_lantern_post":
			var hook := Vector3(POST_HOOK.x, 0.0, POST_HOOK.z).rotated(Vector3.UP, ry)
			var hx := p.x + hook.x
			var hz := p.y + hook.z
			var lh := height_of("xaset_post_lantern")
			(out["records"] as Array).append({"key": "xaset_post_lantern", "x": hx, "y": y + POST_HOOK.y - lh, "z": hz, "ry": ry,
				"room": c["room"], "use": "", "when": "night", "layer": "ceiling", "band": "over"})
			(out["lamps"] as Array).append({"at": [hx, y + POST_HOOK.y - lh * 0.5, hz], "hours": POST_LAMP["hours"],
				"kind": "lamp", "room": "", "radius": POST_LAMP["radius"], "color": POST_LAMP["color"], "amp": POST_LAMP["amp"]})
		return
	# a stall: its parts in its own frame (+z its front, to the street; "back" toward the house)
	var of := str(c.get("of", ""))
	var canopy: String = CANOPIES[rnd.int_in(0, CANOPIES.size() - 1)] if rnd != null else CANOPIES[0]
	for part: Array in STALL:
		var pk := str(part[0])
		var off := Vector2(float(part[1]), -float(part[2])).rotated(-ry)
		var pp := p + off
		var pw := str(part[4])
		pw = pw.replace("open", "open:" + of) if of != "" else pw.replace("open|", "").replace("open", "")
		var prec := {"x": pp.x, "z": pp.y, "ry": ry + float(part[3]) * PI * 0.5, "room": c["room"], "use": "", "when": pw,
			"band": band}
		if pk == "@goods":
			prec["goods_of"] = of
			prec["slot"] = rnd.int_in(0, 11) if rnd != null else 0
			prec["y"] = y + STALL_TOP
			(out["goods"] as Array).append(prec)
			continue
		prec["key"] = canopy if pk == "@canopy" else pk
		prec["y"] = y + (STALL_TOP if pk == "xanadu_goods_cover" else 0.0)
		if pk == "xanadu_goods_cover":
			prec["layer"] = "top"
		(out["records"] as Array).append(prec)


# ------------------------------------------------------------------------------------------------ drawing
var loader: KratorVehiclesLoader = null
var stats := {"pieces": 0, "colliders": 0, "missing": []}


## draws records as MultiMeshes (one a piece a CELL_M cell) with a box collider a piece; `shadows` for outdoor pieces
func draw(parent: Node3D, records: Array, node_name: String = "XaFurniture", shadows: bool = false, vis_end: float = 60.0, clamp_window_vis: bool = true) -> Node3D:
	_cache_mutex.lock()
	if loader == null:
		if _shared_loader == null:
			_shared_loader = KratorVehiclesLoader.new(PACK_DIR if FileAccess.file_exists(PACK_DIR + "/catalog-props.glb") else "res://data/vehicles")
			for ck_v: Variant in catalog_keys():
				_shared_loader.only_protos["%s:%s#0" % [COL, str(ck_v)]] = true
		loader = _shared_loader
		stats["pack"] = loader.data_dir
	# the loader prepares only the pieces named before its load: a later draw on this furnisher (Erewhon's street props after
	# its rooms) that names new pieces drops the loaded collection, so it loads again with them
	var added := false
	for r_v: Variant in records:
		var rk := str((r_v as Dictionary)["key"])
		for part_k: String in ([rk] if not SETS.has(rk) else (SETS[rk]["parts"] as Array).map(func(p: Array) -> String: return str(p[0]))):
			var pk := "%s:%s#0" % [COL, part_k]
			if not loader.only_protos.has(pk):
				loader.only_protos[pk] = true
				added = true
	if added and loader.loaded_collections.has(COL):
		loader.loaded_collections.erase(COL)
	var load_ok := loader.ensure_collection(COL)
	_cache_mutex.unlock()
	if not load_ok:
		stats["error"] = "catalog-props not loaded"
		return null
	var root := Node3D.new()
	root.name = node_name
	parent.add_child(root)
	XaGlowDimmer.start(parent)
	var body: StaticBody3D = XaShapeBody.new()   # a box a piece, straight onto the physics server (no node a piece)
	body.name = node_name + "Colliders"
	root.add_child(body)
	var room_cull_on := not OS.get_cmdline_user_args().has("--no-room-cull")
	var eff_vis := minf(vis_end, WINDOW_FURN_VIS_M) if (room_cull_on and not shadows and clamp_window_vis) else vis_end
	var by_piece := {}
	var all_colliders := {}   # key -> Array[Transform3D] (both windowed and blind rooms keep full physics colliders!)
	var blind_lots := {}      # lot_id -> Dictionary
	var hung := {}   # a piece on a table top or hung from a ceiling: drawn, never collided
	for r_v: Variant in records:
		var r: Dictionary = r_v
		var rkey := str(r["key"])
		var pxf := Transform3D(Basis(Vector3.UP, float(r["ry"])), Vector3(float(r["x"]), float(r["y"]), float(r["z"])))
		if not r.has("layer"):
			if not all_colliders.has(rkey):
				all_colliders[rkey] = []
			(all_colliders[rkey] as Array).append(pxf)
		if room_cull_on and not shadows and bool(r.get("blind", false)) and r.has("lot_xf") and r.has("lot_obb"):
			var lid := str(r.get("lot_id", "blind"))
			if not blind_lots.has(lid):
				var lxf_a: Array = r["lot_xf"]
				var lobb: Array = r["lot_obb"]
				var lxf := Transform3D(Basis(Vector3.UP, float(lxf_a[3])), Vector3(float(lxf_a[0]), float(lxf_a[1]), float(lxf_a[2])))
				var aabb := AABB(
					Vector3(float(lobb[0]), float(lobb[1]), float(lobb[2])),
					Vector3(maxf(0.5, float(lobb[3]) - float(lobb[0])), maxf(0.5, float(lobb[4]) - float(lobb[1])), maxf(0.5, float(lobb[5]) - float(lobb[2])))
				)
				blind_lots[lid] = {
					"xf": lxf,
					"inv_xf": lxf.affine_inverse(),
					"box": aabb,
					"center": lxf * aabb.get_center(),
					"radius": aabb.size.length() * 0.5,
					"items": [],
					"on": false,
					"node": null,
				}
			((blind_lots[lid] as Dictionary)["items"] as Array).append([rkey, pxf])
			continue
		var gk := "%s@%d,%d" % [rkey, int(floor(float(r["x"]) / CELL_M)), int(floor(float(r["z"]) / CELL_M))]
		if r.has("layer"):
			hung[gk] = true
		if not by_piece.has(gk):
			by_piece[gk] = []
		(by_piece[gk] as Array).append(pxf)
	var keys: Array = by_piece.keys()
	keys.sort()
	var cell_nodes := {}   # Vector2i -> [Node3D, y_sum, count]
	for gkey: String in keys:
		var key := gkey.get_slice("@", 0)
		var cell_str := gkey.get_slice("@", 1)
		var cell_xy := Vector2i(int(cell_str.get_slice(",", 0)), int(cell_str.get_slice(",", 1)))
		var P: Dictionary = _set_proto(loader, key) if SETS.has(key) else loader.get_proto(COL, key, 0)
		if P.is_empty():
			if not (stats["missing"] as Array).has(key):
				(stats["missing"] as Array).append(key)
			continue
		var xfs: Array = by_piece[gkey]
		var c_rec: Array
		if cell_nodes.has(cell_xy):
			c_rec = cell_nodes[cell_xy]
		else:
			var c_nd := Node3D.new()
			c_nd.name = "Cell_%d_%d" % [cell_xy.x, cell_xy.y]
			root.add_child(c_nd)
			c_rec = [c_nd, 0.0, 0]
			cell_nodes[cell_xy] = c_rec
		var cell_parent: Node3D = c_rec[0]
		for xf_y: Variant in xfs:
			c_rec[1] = float(c_rec[1]) + (xf_y as Transform3D).origin.y
		c_rec[2] = int(c_rec[2]) + xfs.size()
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			XaGlowDimmer.note((s_v as Dictionary).get("material"))
			var am_g: ArrayMesh = (s_v as Dictionary)["array_mesh"]
			for gi in range(am_g.get_surface_count()):
				XaGlowDimmer.note(am_g.surface_get_material(gi))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = xfs.size()
			for i in range(xfs.size()):
				mm.set_instance_transform(i, xfs[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_s%d" % [gkey.replace("@", "_").replace(",", "_"), si]
			mmi.multimesh = mm
			mmi.layers = 3 if not shadows else 1
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = eff_vis + CELL_M * 0.90   # measured from the 3D sloped cell's AABB centre: 3D half-diagonal margin
			cell_parent.add_child(mmi)
			si += 1
		stats["pieces"] += xfs.size()
	for ckey: String in all_colliders.keys():
		var Pc: Dictionary = _set_proto(loader, ckey) if SETS.has(ckey) else loader.get_proto(COL, ckey, 0)
		if Pc.is_empty():
			continue
		var mc: Dictionary = Pc["meta"]
		var hc := float(mc.get("h", 1.0))
		var cxfs: Array = all_colliders[ckey]
		if ckey in RUGS or hc < 0.12:
			continue
		var size := Vector3(maxf(0.2, float(mc.get("w", 1.0))), maxf(0.2, hc), maxf(0.2, float(mc.get("d", 1.0))))
		_cache_mutex.lock()
		var bs: BoxShape3D = _furn_shape_cache.get(ckey) as BoxShape3D
		if bs == null:
			bs = BoxShape3D.new()
			bs.size = size
			_furn_shape_cache[ckey] = bs
		_cache_mutex.unlock()
		for xf_v: Variant in cxfs:
			var xf: Transform3D = xf_v
			body.call("queue_shape", bs, Transform3D(xf.basis, xf.origin + Vector3(0.0, size.y * 0.5, 0.0)))
			stats["colliders"] += 1
	if not blind_lots.is_empty():
		var resolved_lots: Array = []
		for lid_v: Variant in blind_lots.keys():
			var brec: Dictionary = blind_lots[lid_v]
			var meshes_list: Array = []
			for it_v: Variant in (brec["items"] as Array):
				var it_pair: Array = it_v
				var bkey := str(it_pair[0])
				var Pb: Dictionary = _set_proto(loader, bkey) if SETS.has(bkey) else loader.get_proto(COL, bkey, 0)
				if Pb.is_empty():
					continue
				for sb_v: Variant in (Pb["surfaces"] as Array):
					var am_b: ArrayMesh = (sb_v as Dictionary)["array_mesh"]
					XaGlowDimmer.note((sb_v as Dictionary).get("material"))
					for gib in range(am_b.get_surface_count()):
						XaGlowDimmer.note(am_b.surface_get_material(gib))
					meshes_list.append([am_b, it_pair[1] as Transform3D])
				stats["pieces"] += 1
			brec.erase("items")
			if not meshes_list.is_empty():
				brec["meshes"] = meshes_list
				resolved_lots.append(brec)
		if not resolved_lots.is_empty():
			root.set_meta("blind_furn", {
				"lots": resolved_lots,
				"holder": null,
				"was_cutaway": false,
				"last_pos": Vector3.INF,
				"last_p0": Vector3.INF,
				"last_n": -1,
				"active_count": 0,
			})
	if not cell_nodes.is_empty():
		var f_recs: Array = []
		for cxy_v: Variant in cell_nodes.keys():
			var cxy: Vector2i = cxy_v
			var cr: Array = cell_nodes[cxy]
			var avg_y := float(cr[1]) / float(maxi(int(cr[2]), 1))
			f_recs.append({"node": cr[0], "c": Vector3((float(cxy.x) + 0.5) * CELL_M, avg_y, (float(cxy.y) + 0.5) * CELL_M), "near": true})
		root.set_meta("furn_cells", {"cull_m": eff_vis + CELL_M * 0.90 + 16.0, "cells": f_recs})
	if not shadows:
		stats["contact_ao"] = XaModularInteriors.build_contact_shadows(root, records, dims())
	return root


static func update_cells(furn_root: Node3D, cam_pos: Vector3, viewers: PackedVector3Array = PackedVector3Array(), cutaway := false) -> int:
	if furn_root == null or not is_instance_valid(furn_root) or not furn_root.is_inside_tree():
		return 0
	var cut := cutaway or KratorMultikitCity.cutaway_active
	var vis_n := 0
	if furn_root.has_meta("furn_cells"):
		var F: Dictionary = furn_root.get_meta("furn_cells")
		var cull_m := float(F["cull_m"])
		var on_cull := not OS.get_cmdline_user_args().has("--no-city-hlod")
		var gxf := furn_root.global_transform
		for rec_v: Variant in (F["cells"] as Array):
			var rec: Dictionary = rec_v
			var nd: Node3D = rec["node"]
			if nd == null or not is_instance_valid(nd):
				continue
			var near := bool(rec["near"])
			var want := true
			if on_cull:
				var d := (gxf * (rec["c"] as Vector3)).distance_to(cam_pos)
				var eff_cull := maxf(cull_m, FURN_CUTAWAY_R + CELL_M) if cut else cull_m
				want = d < eff_cull + (8.0 if near else -8.0)
			if want != near:
				rec["near"] = want
				nd.visible = want
			if want:
				vis_n += 1
	if furn_root.has_meta("blind_furn"):
		var B: Dictionary = furn_root.get_meta("blind_furn")
		var pts: PackedVector3Array = viewers if not viewers.is_empty() else (KratorMultikitCity.active_viewers if not KratorMultikitCity.active_viewers.is_empty() else PackedVector3Array([cam_pos]))
		var p0 := pts[0] if not pts.is_empty() else cam_pos
		if cut != bool(B.get("was_cutaway", false)) or pts.size() != int(B.get("last_n", -1)) \
				or cam_pos.distance_squared_to(B.get("last_pos", Vector3.INF)) >= 0.09 \
				or p0.distance_squared_to(B.get("last_p0", Vector3.INF)) >= 0.09:
			B["last_pos"] = cam_pos
			B["last_p0"] = p0
			B["last_n"] = pts.size()
			B["was_cutaway"] = cut
			var inv_root := furn_root.global_transform.affine_inverse()
			var cam_local := inv_root * cam_pos
			var pts_local := PackedVector3Array()
			pts_local.resize(pts.size())
			for vi in pts.size():
				pts_local[vi] = inv_root * pts[vi]
			var holder: Node3D = B.get("holder", null)
			var act := 0
			for lrec_v: Variant in (B["lots"] as Array):
				var lrec: Dictionary = lrec_v
				var want_b := false
				var ctr: Vector3 = lrec["center"]
				var rad := float(lrec["radius"])
				if cut and cam_local.distance_to(ctr) <= FURN_CUTAWAY_R + rad:
					want_b = true
				if not want_b:
					var r_lim := rad + 2.5
					var r_lim2 := r_lim * r_lim
					for vp: Vector3 in pts_local:
						if vp.distance_squared_to(ctr) > r_lim2:
							continue
						var lp: Vector3 = (lrec["inv_xf"] as Transform3D) * vp
						var bb: AABB = lrec["box"]
						if lp.x >= bb.position.x - FURN_ENTRY_PAD_XZ and lp.x <= bb.end.x + FURN_ENTRY_PAD_XZ \
								and lp.z >= bb.position.z - FURN_ENTRY_PAD_XZ and lp.z <= bb.end.z + FURN_ENTRY_PAD_XZ \
								and lp.y >= bb.position.y - 0.65 and lp.y <= bb.end.y + FURN_ENTRY_PAD_Y:
							want_b = true
							break
				if want_b != bool(lrec["on"]):
					lrec["on"] = want_b
					if want_b:
						if holder == null or not is_instance_valid(holder):
							holder = Node3D.new()
							holder.name = "BlindFurn"
							furn_root.add_child(holder)
							B["holder"] = holder
						var lnd := Node3D.new()
						var idx_m := 0
						for mp_v: Variant in (lrec["meshes"] as Array):
							var mp: Array = mp_v
							var mi_b := MeshInstance3D.new()
							mi_b.name = "bf_%d" % idx_m
							mi_b.mesh = mp[0] as ArrayMesh
							mi_b.transform = mp[1] as Transform3D
							mi_b.layers = 3
							mi_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
							lnd.add_child(mi_b)
							idx_m += 1
						holder.add_child(lnd)
						lrec["node"] = lnd
					else:
						var old_f: Node = lrec.get("node", null)
						if old_f != null and is_instance_valid(old_f):
							old_f.queue_free()
						lrec["node"] = null
				if want_b:
					act += 1
			B["active_count"] = act
		vis_n += int(B.get("active_count", 0))
	return vis_n


## a set piece (SETS) as one mesh: its parts' surfaces from the catalog pack, placed in the set's frame and merged a
## material a surface; meta its footprint and height (the collider's). Empty when a part is missing from the pack.
static func _set_proto(ld: KratorVehiclesLoader, key: String) -> Dictionary:
	_cache_mutex.lock()
	if _set_protos.has(key):
		var c: Dictionary = _set_protos[key]
		_cache_mutex.unlock()
		return c
	var S: Dictionary = SETS[key]
	var tools := {}
	var order: Array = []
	var ok := true
	for part_v: Variant in (S["parts"] as Array):
		var part: Array = part_v
		var P: Dictionary = ld.get_proto(COL, str(part[0]), 0)
		if P.is_empty():
			ok = false
			break
		var xf := Transform3D(Basis(Vector3.UP, deg_to_rad(float(part[4]))).scaled(Vector3.ONE * float(part[5])),
			Vector3(float(part[1]), float(part[2]), float(part[3])))
		for s_v: Variant in (P["surfaces"] as Array):
			var s: Dictionary = s_v
			var am: ArrayMesh = s["array_mesh"]
			var mat: Material = s.get("material")
			var gk := "%d/%d" % [mat.get_instance_id() if mat != null else 0, am.surface_get_format(0)]
			if not tools.has(gk):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				tools[gk] = [st, mat]
				order.append(gk)
			(tools[gk][0] as SurfaceTool).append_from(am, 0, xf)
	var out := {}
	if ok:
		var mesh := ArrayMesh.new()
		for gk: String in order:
			var st: SurfaceTool = tools[gk][0]
			st.commit(mesh)
			if tools[gk][1] != null:
				mesh.surface_set_material(mesh.get_surface_count() - 1, tools[gk][1])
		out = {"surfaces": [{"array_mesh": mesh}], "meta": {"w": S["w"], "d": S["d"], "h": S["h"]}}
	_set_protos[key] = out
	_cache_mutex.unlock()
	return out

