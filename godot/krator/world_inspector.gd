# Universal Open-World & Settlement Click-to-Inspect Resolver (`godot/krator/world_inspector.gd`).
# Default left-click object & building inspection for BOTH Dev Mode and Party Mode across all open-world
# and `esper.gd`-based builds (`xanadu_open`, `se_basins_open`, `ehighlands_open`, `walk`, `catch_bowl`,
# and standalone settlement scenes).
#
# Resolves for any clicked 3D target:
#   1. Object Name
#   2. What it's made of (human-readable physical material / substance composition)
#   3. What building it's in (if inside or part of any building / room / precinct)
#   4. Building Status Info: Owner, Nation, Subfaction (if relevant), Condition
#   5. Item Tags (appended ONLY in Dev Mode; omitted in Party Mode)
class_name KratorWorldInspector
extends RefCounted

const KSimNames := preload("res://krator/ksim_names.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")

const FAM_SUBSTANCE := {
	"brick": "Kiln-fired clay brick & lime mortar",
	"xbrick": "Kiln-fired Xanadu brick & lime mortar",
	"qbrick": "Dressed Qiblai sandstone & kiln brick",
	"dlbrick": "Fired Dalab red-ochre brick",
	"plaster": "Lime-washed gypsum plaster over masonry",
	"xplaster": "Cream lime-washed plaster & carved stucco",
	"lime": "Slaked white lime plaster",
	"kaolin": "White kaolin-washed adobe",
	"banco": "Sun-dried mud-brick & banco render",
	"adobe": "Sun-dried adobe brick & straw render",
	"rammed": "Compacted rammed earth & stone plinth",
	"stone": "Dressed quarry ashlar stone",
	"xstone": "Carved limestone & sandstone ashlar",
	"basalt": "Dressed dark flood-basalt stone",
	"schist": "Split mountain schist & slate masonry",
	"granite": "Dressed grey highland granite",
	"marble": "Polished veined white marble",
	"calacatta": "Carved Calacatta white-and-gold marble",
	"travertine": "Banded opaline travertine sinter",
	"sinter": "Geothermal silica-travertine sinter",
	"tile": "Glazed ceramic roof-tile",
	"xtile": "Glazed turquoise & celadon kashi roof-tile",
	"qtile": "Glazed cobalt & amber mandala roof-tile",
	"glaze": "Lead-glazed polychrome kashi tilework",
	"wood": "Seasoned carved cedar & joinery timber",
	"xwood": "Lacquered cedar & carved cypress timber",
	"timber": "Heavy structural heartwood beams",
	"poplar": "Peeled highland poplar poles & planking",
	"plank": "Sawn hardwood planking",
	"reed": "Bundled marsh reed & woven rushes",
	"thatch": "Layered reed & highland grass thatch",
	"turf": "Cut sod turf & timber rafters",
	"felt": "Oiled yak-wool & sheep-wool felt",
	"cloth": "Woven awning canvas & dyed hemp cloth",
	"hide": "Stretched & oiled leather hide",
	"bronze": "Cast tin-bronze & chased fittings",
	"citybrass": "Polished brass & gilded bronze",
	"gilt": "Gold-leaf gilding over bronze",
	"iron": "Forged wrought iron",
	"steel": "Tempered structural steel",
	"hull": "Non-rusting Ancient station hull-alloy plate",
	"concrete": "Pre-collapse reinforced Ancient concrete",
	"salvage": "Riveted salvage iron & reclaimed hull-sheet",
	"corrugated": "Corrugated salvage sheet-metal & timber framing",
	"cityrust": "Weathered oxidised iron & salvaged plate",
	"glass": "Blown crown window-glass in leaded mullions",
	"obsidian": "Knapped Firebliss volcanic obsidian",
}

const FURN_SUBSTANCE := {
	"hearth": "Dressed firestone masonry, iron grate & ash bed",
	"forge": "Refractory firebrick, wrought-iron hood & leather bellows",
	"anvil": "Drop-forged hardened steel on seasoned oak block",
	"trough": "Coopered hardwood staves & iron hoops filled with quench water",
	"grindstone": "Quarried quartz gritstone wheel on timber trestle",
	"weapon_rack": "Seasoned ash frame & forged iron pegs",
	"tool_rack": "Pinned pine board & forged steel hand-tools",
	"rug": "Hand-knotted dyed highland wool & cotton warp",
	"carpet": "Fine knotted silk-and-wool court carpet",
	"divan": "Carved walnut frame, silk brocade upholstery & down bolsters",
	"cushion": "Dyed silk-damask cover stuffed with carded wool",
	"bed": "Joined cedar bedstead, woven hemp webbing & wool mattress",
	"bunk": "Heavy mortised pine framing & canvas bunk-slings",
	"pallet": "Woven rush sleeping-mat & folded wool blanket",
	"cot": "Turned hardwood frame & stretched linen canvas",
	"table": "Planed seasoned hardwood & mortised trestle legs",
	"chair": "Turned hardwood frame & woven rush seat",
	"stool": "Three-legged joined hardwood",
	"counter": "Heavy oiled timber counter-top & panelled joinery",
	"cabinet": "Lacquered hardwood joinery & chased brass hinges",
	"bookcase": "Joined cedar shelving stocked with rag-paper volumes",
	"shelves": "Bracketed seasoned pine shelving",
	"chest": "Iron-bound cedar planking & forged hasp lock",
	"barrel": "Bent oak staves & hammered iron hoops",
	"store": "Glazed stoneware jars, woven grain-sacks & timber bin",
	"scale": "Balanced cast-brass beam, chains & assay pans",
	"tea_copper": "Hammered tinned copper samovar & charcoal brazier",
	"lamp": "Pierced brass oil-lantern & blown glass chimney",
	"lantern": "Gilded fretwork brass & oiled silk panes",
	"prayer_wheels": "Embossed copper cylinders on turned hardwood spindles",
	"screen": "Carved wooden lattice & painted silk panels",
	"birdcage": "Split-bamboo ribs & turned bone finial",
	"fountain": "Carved Calacatta travertine stone & live spring water",
}

const SETTLEMENT_LORE := {
	"erehwon": {"title": "Erehwon", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Court & Lake Guilds", "culture": "xanadu", "condition": "Sound · Occupied"},
	"s57bkv9741": {"title": "Erehwon", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Court & Lake Guilds", "culture": "xanadu", "condition": "Sound · Occupied"},
	"citadel": {"title": "Citadel of Erehwon", "nation": "Sultanate of Xanadu", "subfaction": "Sultan's Household & Imperial Guard", "culture": "xanadu", "condition": "Immaculate · Imperial precinct"},
	"qiblai": {"title": "Qiblai", "nation": "Sultanate of Xanadu", "subfaction": "Order of the Eight-Spoke Mandala", "culture": "xanadu", "condition": "Sound · Sacred mandala city"},
	"skm4jjo2vl": {"title": "Qiblai", "nation": "Sultanate of Xanadu", "subfaction": "Order of the Eight-Spoke Mandala", "culture": "xanadu", "condition": "Sound · Sacred mandala city"},
	"gihon": {"title": "Gihon", "nation": "Sultanate of Xanadu (Heir's Domain)", "subfaction": "Forbidden City Royal Qud Mint & Fifth Assessors", "culture": "xanadu", "condition": "Well-kept · Heir's seat"},
	"sgihon00001": {"title": "Gihon", "nation": "Sultanate of Xanadu (Heir's Domain)", "subfaction": "Forbidden City Royal Qud Mint & Fifth Assessors", "culture": "xanadu", "condition": "Well-kept · Heir's seat"},
	"landing": {"title": "Gihon Landing", "nation": "Sultanate of Xanadu (Heir's Domain)", "subfaction": "Harbour Customs & Fifth Assay Office", "culture": "xanadu", "condition": "Sound · Active port"},
	"slanding001": {"title": "Gihon Landing", "nation": "Sultanate of Xanadu (Heir's Domain)", "subfaction": "Harbour Customs & Fifth Assay Office", "culture": "xanadu", "condition": "Sound · Active port"},
	"kirstabal": {"title": "Kirstabal", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Horse-Studs & Lower Lake Wardens", "culture": "xanadu", "condition": "Sound · Occupied"},
	"sl758m2396": {"title": "Kirstabal", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Horse-Studs & Lower Lake Wardens", "culture": "xanadu", "condition": "Sound · Occupied"},
	"lightwall": {"title": "Lightwall (Lāitwāl)", "nation": "Sultanate of Xanadu", "subfaction": "Tungang Glaziers & Great Potch Opal Guild", "culture": "xanadu", "condition": "Sound · Cliffside glassworks"},
	"slaitwal0001": {"title": "Lightwall (Lāitwāl)", "nation": "Sultanate of Xanadu", "subfaction": "Tungang Glaziers & Great Potch Opal Guild", "culture": "xanadu", "condition": "Sound · Cliffside glassworks"},
	"pher": {"title": "Phēr", "nation": "Sultanate of Xanadu", "subfaction": "Provincial Governorate & North-Shore Fair", "culture": "xanadu", "condition": "Sound · Occupied"},
	"thalaba": {"title": "Thalaba", "nation": "Sultanate of Xanadu", "subfaction": "Dalab Bio-Hub & Caravan Brokers", "culture": "xanadu", "condition": "Sound · Occupied"},
	"viridian": {"title": "Miṣṭ-Gārḍan", "nation": "Sultanate of Xanadu", "subfaction": "Order of Viridian Thought", "culture": "xanadu", "condition": "Well-kept · Monastic estate"},
	"caves_of_ice": {"title": "Caves of Ice (Gārdans-Brāit)", "nation": "Sultanate of Xanadu", "subfaction": "Order of the Three Watchers", "culture": "xanadu", "condition": "Weathered · Sanctuary precinct"},
	"theodiga": {"title": "Theodiga", "nation": "Sultanate of Xanadu", "subfaction": "Dam Wardens & House of the Rare Devisers", "culture": "xanadu", "condition": "Weathered · Ancient dam terrace"},
	"longsong": {"title": "Longsong Monastery", "nation": "Autonomous Monastic Seat (Oidong)", "subfaction": "Order of the Lotus Mirror (History Monks)", "culture": "xanadu", "condition": "Well-kept · Sacred monastery"},
	"strongbow": {"title": "Strongbow", "nation": "Free Arcology Town of Strongbow", "subfaction": "Brotherhood of the Two Horns & Rare Devisers", "culture": "xanadu", "condition": "Weathered · Re-occupied T1-T3 arcology"},
	"hot-bath": {"title": "Māiti-Phāuntan", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Bathhouse Keepers", "culture": "xanadu", "condition": "Well-kept · Thermal spa town"},
	"xl.hot-bath": {"title": "Māiti-Phāuntan", "nation": "Sultanate of Xanadu", "subfaction": "Imperial Bathhouse Keepers", "culture": "xanadu", "condition": "Well-kept · Thermal spa town"},
	"tuatara": {"title": "Tuatara", "nation": "Eastern Coil Lizardmen", "subfaction": "Tuatara Copper-Smelters & Coil War-Host", "culture": "lizardmen", "condition": "Sound · Autarkic war-town"},
	"komodo": {"title": "Komodo", "nation": "Eastern Coil Lizardmen", "subfaction": "Komodo Tin-Placer & Reed-Barge Sept", "culture": "lizardmen", "condition": "Sound · Autarkic shore-hold"},
	"esper": {"title": "Mount Esper", "nation": "Frontier Oasis of Mount Esper", "subfaction": "Esper Lancers & Oasis Council", "culture": "dasri", "condition": "Weathered · Fortified oasis"},
	"mantis": {"title": "Mantis", "nation": "Principality of Mantis", "subfaction": "Resinmonger Houses & Monsoon Harbor", "culture": "dasri", "condition": "Sound · Occupied"},
	"estates": {"title": "Resinmonger Estates", "nation": "Principality of Mantis", "subfaction": "Resinmonger Planters' Syndicate", "culture": "dasri", "condition": "Well-kept · Plantation compound"},
	"jabal": {"title": "Jabal", "nation": "Sheikhdom of Jabal", "subfaction": "Bowl Dasri Clans & Salt-Broker Guild", "culture": "dasri", "condition": "Sound · Walled oasis seat"},
	"solta": {"title": "Solta", "nation": "Sheikhdom of Jabal", "subfaction": "North-Shore Brine & Alkali Guild", "culture": "dasri", "condition": "Weathered · Salt-works town"},
	"eidolon": {"title": "Eidolon", "nation": "Citadel-State of Eidolon", "subfaction": "High-Pass Customs & Garrison", "culture": "dasri", "condition": "Sound · Fortified pass"},
	"ruinsgate": {"title": "Ruinsgate", "nation": "Godsgate March", "subfaction": "Bab al-Hawa Pass Wardens", "culture": "dasri", "condition": "Weathered · Ruin-gate town"},
	"wadi_winda": {"title": "Wadi Winda (Windrock)", "nation": "Bowl Dasri Frontier", "subfaction": "Winda Well-Keepers", "culture": "dasri", "condition": "Weathered · Walled oasis"},
	"upsprings": {"title": "Upsprings", "nation": "Yuni Emirate", "subfaction": "Emirate Muster & Qanat Wardens", "culture": "yuni", "condition": "Sound · Frontier fan village"},
	"ranger_hq": {"title": "Stalker-Gate Ranger HQ", "nation": "Yuni Emirate", "subfaction": "Stalker-Gate Mountain Rangers", "culture": "yuni", "condition": "Sound · Garrisoned post"},
	"kf-darling": {"title": "Darling (Kyrene's Fall)", "nation": "Free Salvage-Town of Darling", "subfaction": "Yuni Mid-Basin Rangers & Hull-Cutters' Guild", "culture": "yuni", "condition": "Salvaged hull-plate · Active"},
	"ostrukh": {"title": "Ostrukh-on-Water", "nation": "Yuni Emirate (SE Basins)", "subfaction": "Polynya Quay & Fishery Guild", "culture": "yuni", "condition": "Sound · Lakeshore port"},
	"spindle-fan": {"title": "Spindle Fan (Weavers' Cradle)", "nation": "Yuni Emirate (SE Basins)", "subfaction": "Cable-Fibre Weavers' Guild", "culture": "yuni", "condition": "Sound · Terrace workshops"},
	"pit-head-04": {"title": "Pit-Head 04", "nation": "Yuni Emirate (SE Basins)", "subfaction": "Siphon-Pit Winch & Wax Syndicate", "culture": "yuni", "condition": "Weathered · Winch-head works"},
	"guari": {"title": "Guari", "nation": "Tiguantin Confederation", "subfaction": "Guari Silver-Ayllus & Highland Council", "culture": "guari", "condition": "Sound · Highland capital"},
	"umapampa": {"title": "Umapampa", "nation": "Tiguantin Confederation", "subfaction": "Sky-Watchers & Pilgrim Sanctuary", "culture": "guari", "condition": "Well-kept · Observatory town"},
	"kallpamarca": {"title": "Kallpamarca", "nation": "Tiguantin Confederation", "subfaction": "Terrace Granary Ayllus", "culture": "guari", "condition": "Sound · Occupied"},
	"qoripata": {"title": "Qoripata", "nation": "Tiguantin Confederation", "subfaction": "Highland Miners' Ayllu", "culture": "guari", "condition": "Sound · Occupied"},
	"chakipunku": {"title": "Chakipunku", "nation": "Tiguantin Confederation", "subfaction": "Salt-Gate Caravan Wardens", "culture": "guari", "condition": "Sound · Pass town"},
	"tiguantin-viejo": {"title": "Tiguantin Viejo", "nation": "Tiguantin Confederation", "subfaction": "Elder Shrine Keepers", "culture": "guari", "condition": "Weathered · Old seat"},
	"airuna": {"title": "Airuna", "nation": "Hill Talei Iron-Clans", "subfaction": "Blast-Furnace & Bloomery Guild", "culture": "hill-talei", "condition": "Sound · Smelting town"},
	"nurzkeita": {"title": "Nurzkeita", "nation": "Hill Talei Iron-Clans", "subfaction": "Izani-Pass Ironmongers", "culture": "hill-talei", "condition": "Sound · Occupied"},
	"furtxa": {"title": "Furtxa", "nation": "Hill Talei Iron-Clans", "subfaction": "Charcoal & Ore Sept", "culture": "hill-talei", "condition": "Sound · Occupied"},
	"samarfera": {"title": "Samarfera", "nation": "Hill Talei Iron-Clans", "subfaction": "Forge-Masters' Sept", "culture": "hill-talei", "condition": "Sound · Occupied"},
	"uintarfera": {"title": "Uintarfera", "nation": "Hill Talei Iron-Clans", "subfaction": "High-Ridge Iron Sept", "culture": "hill-talei", "condition": "Sound · Occupied"},
	"bf-05": {"title": "Salt-Thirsters Culvert Hold", "nation": "Outlaw Band (BF-05)", "subfaction": "The Salt-Thirsters · Pan-Debtor Raiders", "culture": "dasri", "condition": "Rough · Fortified outlaw camp"},
	"bf-05.sub0": {"title": "Salt-Thirsters South-Pan Lie-Up", "nation": "Outlaw Band (BF-05)", "subfaction": "The Salt-Thirsters", "culture": "dasri", "condition": "Rough · Hidden raid camp"},
	"bf-05.sub1": {"title": "Salt-Thirsters Highway Lie-Up", "nation": "Outlaw Band (BF-05)", "subfaction": "The Salt-Thirsters", "culture": "dasri", "condition": "Rough · Hidden raid camp"},
	"bf-05.qaht": {"title": "Bani Qaht Raid Camp", "nation": "Outlaw Band (BF-05)", "subfaction": "Kamal's Bani Qaht Raiders", "culture": "dasri", "condition": "Rough · Active raid camp"},
	"bf-06": {"title": "Glass-Eaters Graben Slot", "nation": "Outlaw Band (BF-06)", "subfaction": "The Glass-Eaters · Naphtha-Still Raiders", "culture": "yuni", "condition": "Weathered · Fortified outlaw camp"},
	"bf-06.sub0": {"title": "Glass-Eaters Graben Lie-Up", "nation": "Outlaw Band (BF-06)", "subfaction": "The Glass-Eaters", "culture": "yuni", "condition": "Rough · Hidden raid camp"},
	"bf-06.sub1": {"title": "Glass-Eaters Pass Lie-Up", "nation": "Outlaw Band (BF-06)", "subfaction": "The Glass-Eaters", "culture": "yuni", "condition": "Rough · Hidden raid camp"},
	"bf-07": {"title": "Tin-Skulls Launch Wreck Hold", "nation": "Outlaw Band (BF-07)", "subfaction": "The Tin-Skulls · Stalker-Mimic Raiders", "culture": "xanadu", "condition": "Salvaged hull-plate · Outlaw hold"},
	"bf-07.sub0": {"title": "Tin-Skulls Rim Lie-Up", "nation": "Outlaw Band (BF-07)", "subfaction": "The Tin-Skulls", "culture": "xanadu", "condition": "Rough · Hidden raid camp"},
	"bf-07.sub1": {"title": "Tin-Skulls Basin Lie-Up", "nation": "Outlaw Band (BF-07)", "subfaction": "The Tin-Skulls", "culture": "xanadu", "condition": "Rough · Hidden raid camp"},
	"fb-wildcat": {"title": "The Cat's Bowl Fell-Fire", "nation": "Fellgang Raider Band (BF-08)", "subfaction": "Wildcat's Pack", "culture": "tungang", "condition": "Rough · Highland fell-fire hold"},
	"fb-skalphorn": {"title": "The Neck Fell-Fire", "nation": "Fellgang Raider Band (BF-08b)", "subfaction": "The Hornbairns", "culture": "tungang", "condition": "Rough · Gorge fell-fire hold"},
	"fb-kraghoul": {"title": "The Notch Fell-Fire", "nation": "Fellgang Raider Band (BF-08c)", "subfaction": "The Crag Drove", "culture": "tungang", "condition": "Rough · Pass fell-fire hold"},
	"bf-11": {"title": "Dry Hollow Hold (The Black Ninth)", "nation": "Outlaw Monastic Sect (BF-11)", "subfaction": "The Black Ninth · Backward-Wheel Band", "culture": "xanadu", "condition": "Weathered · Outlaw stronghold"},
	"bf-12.summer": {"title": "Crow's Table Summer Hold", "nation": "Outlaw Raider Band (BF-12)", "subfaction": "The Dust-Devils", "culture": "dasri", "condition": "Rough · Seasonal outlaw camp"},
	"bf-12.winter": {"title": "The Thorn Winter Hold", "nation": "Outlaw Raider Band (BF-12)", "subfaction": "The Dust-Devils", "culture": "dasri", "condition": "Rough · Seasonal outlaw camp"},
	"bf-13": {"title": "Goldclaws Coil Detachment", "nation": "Renegade Coil Host (BF-13)", "subfaction": "The Goldclaws", "culture": "lizardmen", "condition": "Sound · Armed outlaw stockade"},
}


## Entry point for a mouse click on ANY scene (`xanadu_open`, `se_basins_open`, `ehighlands_open`,
## `walk`, `catch_bowl`, or standalone `esper.gd` settlement scenes).
## Returns a `KratorSelectionStatus`-ready Dictionary (`{}` when clicking empty sky).
static func inspect_click(scene: Node, cam: Camera3D, screen_pos: Vector2, dev_mode: bool = true) -> Dictionary:
	if scene == null or cam == null or not cam.is_inside_tree():
		return {}

	# 1. Screen-space NPC / Citizen / Band / Caravan pick across all active sims & crowds
	var npc_data := _pick_any_npc(scene, cam, screen_pos, dev_mode)
	if not npc_data.is_empty():
		return npc_data

	# 2. 3D Object / Building / Furniture / Door / Highway / Flora / Terrain pick
	var exclude: Array[RID] = []
	var wk: Variant = scene.get("walker")
	if wk is CollisionObject3D:
		exclude.append((wk as CollisionObject3D).get_rid())
	elif scene.get("W") is Node and (scene.get("W") as Node).get("walker") is CollisionObject3D:
		exclude.append(((scene.get("W") as Node).get("walker") as CollisionObject3D).get_rid())

	var roots := _collect_pick_roots(scene)
	var extra := {"exclude_rids": exclude, "max_dist": 6000.0}
	if scene.has_method("height_at"):
		extra["height_fn"] = Callable(scene, "height_at")
	elif scene.get("W") is Node and (scene.get("W") as Node).get("stream") is Node:
		extra["height_fn"] = Callable((scene.get("W") as Node).get("stream"), "height_at")

	var raw := KratorObjectInspector.pick(cam.get_viewport(), cam, screen_pos, roots, extra)
	if not bool(raw.get("hit", false)):
		return {}

	return build_inspection_card(scene, cam, screen_pos, raw, dev_mode)


## Programmatic inspection at a known 3D world/local point (used by headless tests and direct queries).
static func inspect_world_point(scene: Node, world_pos: Vector3, hint: Dictionary = {}, dev_mode: bool = true) -> Dictionary:
	var raw := {
		"hit": true,
		"name": str(hint.get("name", "World Object")),
		"tags": str(hint.get("tags", "")),
		"status": str(hint.get("status", "Active")),
		"world_pos": world_pos,
		"distance": float(hint.get("distance", 5.0)),
		"is_ground": bool(hint.get("is_ground", false)),
	}
	if hint.has("door_entry"):
		raw["door_entry"] = hint["door_entry"]
	if hint.has("json"):
		raw["json"] = hint["json"]
	return build_inspection_card(scene, scene.get("cam") as Camera3D if scene != null else null, Vector2.ZERO, raw, dev_mode)


static func _collect_pick_roots(scene: Node) -> Array:
	var out: Array = []
	for prop: String in ["world_root", "anchor", "town_root", "flora_root", "terrain_root", "water_root", "network", "arcologies", "flora", "rocks", "landforms"]:
		var n: Variant = scene.get(prop)
		if n is Node and is_instance_valid(n) and not out.has(n):
			out.append(n)
	if scene.get("W") is Node:
		var st: Variant = (scene.get("W") as Node).get("stream")
		if st is Node and not out.has(st):
			out.append(st)
	if out.is_empty():
		out.append(scene)
	return out


# --------------------------------------------------------------------------------------------------
# NPC / Citizen / Crowd picking across standalone AND mounted open-world town sims
# --------------------------------------------------------------------------------------------------
static func _gather_sim_crowds(scene: Node) -> Array:
	var pairs: Array = []
	if scene.get("sim") is Node and scene.get("crowd") is Node:
		pairs.append({"sim": scene.get("sim"), "crowd": scene.get("crowd"), "site": _scene_default_site_key(scene)})
	for k: String in ["erehwon_mount", "qiblai_mount", "gihon_mount", "lightwall_mount", "pher_mount", "thalaba_mount",
			"kirstabal_mount", "landing_mount", "placed_sites_mount", "longsong_mount", "strongbow", "citadel_mount"]:
		var m: Variant = scene.get(k)
		if m is Object and (m as Object).get("sim") is Node and (m as Object).get("crowd") is Node:
			pairs.append({"sim": (m as Object).get("sim"), "crowd": (m as Object).get("crowd"), "site": k.trim_suffix("_mount")})
	var lt: Variant = scene.get("lake_towns")
	if lt is Object and (lt as Object).get("towns") is Array:
		for t_v: Variant in ((lt as Object).get("towns") as Array):
			var td: Dictionary = t_v
			if td.get("sim") is Node and td.get("crowd") is Node:
				pairs.append({"sim": td["sim"], "crowd": td["crowd"], "site": str(td.get("id", td.get("key", "hot-bath")))})
	var kyr: Variant = scene.get("kyrene")
	if kyr is Object and (kyr as Object).has_method("darling_sim"):
		var ds: Variant = (kyr as Object).call("darling_sim")
		if ds is Node and (ds as Node).get("crowd") is Node:
			pairs.append({"sim": ds, "crowd": (ds as Node).get("crowd"), "site": "kf-darling"})
	if scene.get("_sim_crowd") is Node:
		pairs.append({"sim": null, "crowd": scene.get("_sim_crowd"), "site": "longsong"})
	return pairs


static func _pick_any_npc(scene: Node, cam: Camera3D, screen_pos: Vector2, dev_mode: bool) -> Dictionary:
	var pairs := _gather_sim_crowds(scene)
	var best_d := 36.0
	var best_data: Dictionary = {}
	var best_pos := Vector3.ZERO
	var best_tag := ""
	var best_site := ""

	for pair_v: Variant in pairs:
		var pair: Dictionary = pair_v
		var sim: Node = pair.get("sim")
		var crowd: Node = pair.get("crowd")
		if crowd == null or not is_instance_valid(crowd):
			continue
		var npcs: Variant = crowd.get("npcs")
		if not (npcs is Array):
			continue
		var slots: Dictionary = sim.get("_slot_to_cit") if (sim != null and sim.get("_slot_to_cit") is Dictionary) else {}
		for idx: int in range((npcs as Array).size()):
			var nd: Variant = (npcs as Array)[idx]
			if not (nd is Dictionary):
				continue
			var actor := (nd as Dictionary).get("actor") as Node3D
			if actor == null or not is_instance_valid(actor) or not actor.visible:
				continue
			var head := actor.global_position + Vector3(0.0, 1.1, 0.0)
			if cam.is_position_behind(head):
				continue
			var d_px := cam.unproject_position(head).distance_to(screen_pos)
			if d_px >= best_d:
				continue
			var slot_id := str(slots.get(idx, (nd as Dictionary).get("id", "")))
			var ci := int(slot_id.get_slice(".", 2)) if slot_id.get_slice(".", 1) == "cit" else -1
			var cdata: Dictionary = {}
			if sim != null and ci >= 0 and sim.has_method("get_citizen_status_data"):
				cdata = (sim.call("get_citizen_status_data", ci) as Dictionary).duplicate(true)
			if cdata.is_empty():
				var nm := str((nd as Dictionary).get("name", (nd as Dictionary).get("label", "Townsperson")))
				var role := str((nd as Dictionary).get("role", "resident"))
				cdata = {
					"kind": "npc",
					"badge": "CITIZEN",
					"name": nm,
					"subtitle": "%s · %s" % [role.capitalize(), _lore_for(str(pair["site"]))["title"]],
					"activity_text": str((nd as Dictionary).get("activity", "Going about town")),
				}
			best_d = d_px
			best_data = cdata
			best_pos = actor.global_position
			best_site = str(pair["site"])
			best_tag = "actor:%s · slot:%d · site:%s" % [slot_id if slot_id != "" else str(actor.name), idx, best_site]

	if best_data.is_empty():
		return {}

	var scene_p := _to_scene_pos(scene, best_pos)
	var bctx := _find_building_at(scene, scene_p)
	var dets: Array = (best_data.get("details", []) as Array).duplicate()
	if not bctx.is_empty():
		dets.append(["Building", _format_building_where(bctx, true)])
		dets.append(["Owner", str(bctx.get("owner", "—"))])
		dets.append(["Nation", str(bctx.get("nation", "—"))])
		if str(bctx.get("subfaction", "")) != "":
			dets.append(["Subfaction", str(bctx["subfaction"])])
		dets.append(["Condition", str(bctx.get("condition", "Sound"))])
	else:
		var slore := _lore_for(best_site)
		dets.append(["Polity", str(slore.get("nation", "—"))])
	if dev_mode and best_tag != "":
		dets.append(["Item Tags", "%s · [%.1f, %.1f, %.1f]" % [best_tag, scene_p.x, scene_p.y, scene_p.z]])
	best_data["details"] = dets
	return best_data


# --------------------------------------------------------------------------------------------------
# Rich Object, Material & Building Status Resolution
# --------------------------------------------------------------------------------------------------
static func build_inspection_card(scene: Node, cam: Camera3D, screen_pos: Vector2, raw: Dictionary, dev_mode: bool) -> Dictionary:
	var local_pos: Vector3 = raw.get("world_pos", Vector3.ZERO)
	var scene_pos := _to_scene_pos(scene, local_pos)
	var dist := float(raw.get("distance", cam.global_position.distance_to(local_pos) if cam != null else 0.0))

	var badge := "OBJECT"
	var obj_name := str(raw.get("name", "Object")).strip_edges()
	var made_of := ""
	var raw_tags := str(raw.get("tags", "")).strip_edges()
	var is_ground := bool(raw.get("is_ground", false))

	# Check if ray hit a highway / road at or near `scene_pos` when hitting ground or a highway ribbon
	var hwy := KratorMacroHighways.scene_road_at(scene, local_pos)
	if is_ground and bool(hwy.get("on_road", false)):
		badge = "HIGHWAY" if int(hwy.get("tier", 3)) == 1 else ("ROAD" if int(hwy.get("tier", 3)) == 2 else "TRAIL")
		var hname := str(hwy.get("name", ""))
		var hlbl := str(hwy.get("label", "Road"))
		obj_name = ("%s — %s" % [hlbl, hname]) if hname != "" and hname != hlbl else hlbl
		made_of = str(hwy.get("made_of", KratorMacroHighways.surface_material_desc(hwy.get("record", hwy))))
		var pct := int(round((float(hwy.get("speed_mult", 1.0)) - 1.0) * 100.0))
		var props_h: Array = [
			["Made of", made_of],
			["Road Class", "%s (Tier %d · +%d%% movement speed)" % [hlbl, maxi(1, int(hwy.get("tier", 3))), pct]],
		]
		var near_b := _nearest_settlement_lore(scene, scene_pos)
		if not near_b.is_empty():
			props_h.append(["Polity", str(near_b.get("nation", "—"))])
			if str(near_b.get("subfaction", "")) != "":
				props_h.append(["Maintained by", str(near_b["subfaction"])])
		if dev_mode:
			props_h.append(["Item Tags", "id:%s · tier:%d · speed:%.2fx · [%.1f, %.1f, %.1f]" % [
				str(hwy.get("id", "way")), int(hwy.get("tier", 3)), float(hwy.get("speed_mult", 1.0)),
				scene_pos.x, scene_pos.y, scene_pos.z
			]])
		return {
			"kind": "object",
			"badge": badge,
			"name": obj_name,
			"subtitle": "%s · %.1f m away" % [str(near_b.get("title", _scene_region_title(scene))), dist],
			"properties": props_h,
		}

	# Check building & indoor furniture context at `scene_pos`
	var bctx := _find_building_at(scene, scene_pos)
	var furn_hit: Dictionary = {}
	if not bctx.is_empty() and cam != null and screen_pos != Vector2.ZERO:
		furn_hit = _pick_lot_furniture(cam, screen_pos, bctx, local_pos, scene_pos)
	elif not bctx.is_empty() and obj_name.to_lower().contains("furn"):
		furn_hit = _nearest_lot_furniture(bctx, scene_pos)

	var relation := "" # "self" | "inside" | "part_of"
	if raw.has("door_entry"):
		badge = "DOOR"
		var dent: Dictionary = raw["door_entry"]
		obj_name = _pretty_door_name(dent)
		made_of = "Seasoned joinery hardwood, forged iron strap-hinges" + (" & leaded crown-glass panes" if bool(dent.get("glazed", false)) else " & brass latch")
		relation = "part_of"
		raw_tags = "kind:door · id:%s · kit:%s:%s" % [str(dent.get("id", "")), str(dent.get("kit_id", "")), str(dent.get("piece_key", ""))]
	elif not furn_hit.is_empty():
		badge = "FURNITURE"
		obj_name = str(furn_hit["title"])
		made_of = str(furn_hit["made_of"])
		relation = "inside"
		if str(furn_hit.get("room", "")) != "" and str(bctx.get("room_name", "")) == "":
			bctx["room_name"] = _pretty_key(str(furn_hit["room"]))
		raw_tags = "catalog:%s · room:%s · use:%s" % [str(furn_hit["key"]), str(furn_hit.get("room", "main")), str(furn_hit.get("use", "furnishing"))]
	elif not bctx.is_empty() and (is_ground or obj_name in ["TownColliders", "FurnitureColliders", "Terrain", "StaticBody3D"] or obj_name.begins_with("Cell_") or obj_name.contains(":")):
		# Ray hit the merged building collider (`XaShapeBody` / `KfCollide`) or MultikitCity MultiMesh!
		badge = "BUILDING"
		obj_name = str(bctx["building_name"])
		made_of = str(bctx["made_of"])
		relation = "self"
		raw_tags = str(bctx["tags"])
	else:
		# Standalone prop, fountain, flora, rock, highway ribbon, watercraft, or open terrain
		var classified := _classify_standalone(scene, raw, scene_pos)
		badge = str(classified["badge"])
		obj_name = str(classified["name"])
		made_of = str(classified["made_of"])
		if str(classified.get("tags", "")) != "":
			raw_tags = str(classified["tags"])
		if not bctx.is_empty() and not is_ground:
			relation = "inside" if bool(bctx.get("is_inside_volume", false)) else "part_of"

	var props: Array = []
	props.append(["Made of", made_of if made_of != "" else "Dressed local stone & seasoned timber"])

	if not bctx.is_empty():
		if relation == "self":
			var b_loc := str(bctx.get("settlement_title", ""))
			if str(bctx.get("room_name", "")) != "":
				props.append(["Space", "%s (%s)" % [str(bctx["room_name"]), b_loc] if b_loc != "" else str(bctx["room_name"])])
			elif b_loc != "":
				props.append(["Settlement", b_loc])
		elif relation == "part_of":
			props.append(["Part of", _format_building_where(bctx, false)])
		else:
			props.append(["Inside", _format_building_where(bctx, true)])
		props.append(["Owner", str(bctx.get("owner", "Town Proprietors"))])
		props.append(["Nation", str(bctx.get("nation", "—"))])
		if str(bctx.get("subfaction", "")) != "":
			props.append(["Subfaction", str(bctx["subfaction"])])
		props.append(["Condition", str(bctx.get("condition", "Sound · Occupied"))])
	elif badge in ["FOUNTAIN", "MONUMENT", "SHRINE", "STATION", "OUTPOST"]:
		var sl := _nearest_settlement_lore(scene, scene_pos)
		if not sl.is_empty():
			props.append(["Owner", str(sl.get("subfaction", sl.get("title", "Public Civic Trust")))])
			props.append(["Nation", str(sl.get("nation", "—"))])
			if str(sl.get("subfaction", "")) != "":
				props.append(["Subfaction", str(sl["subfaction"])])
			props.append(["Condition", str(sl.get("condition", "Well-kept · Active"))])

	if dev_mode:
		var tag_line := raw_tags if raw_tags != "" else "class:%s" % badge.to_lower()
		props.append(["Item Tags", "%s · [%.1f, %.1f, %.1f]" % [tag_line, scene_pos.x, scene_pos.y, scene_pos.z]])

	var sub_place := str(bctx.get("settlement_title", "")) if not bctx.is_empty() else str(_nearest_settlement_lore(scene, scene_pos).get("title", _scene_region_title(scene)))
	return {
		"kind": "object",
		"badge": badge,
		"name": obj_name,
		"subtitle": "%s · %.1f m away" % [sub_place, dist],
		"properties": props,
	}


static func _format_building_where(bctx: Dictionary, include_room: bool) -> String:
	var bname := str(bctx.get("building_name", "Building"))
	var rname := str(bctx.get("room_name", ""))
	var stitle := str(bctx.get("settlement_title", ""))
	var s := bname
	if include_room and rname != "":
		s += " (%s)" % rname
	if stitle != "" and not bname.contains(stitle):
		s += " — " + stitle
	return s


static func _to_scene_pos(scene: Node, local_p: Vector3) -> Vector3:
	if scene == null:
		return local_p
	var reg: Variant = scene.get("region")
	if reg is RefCounted and (reg as RefCounted).has_method("local_to_scene"):
		return (reg as RefCounted).call("local_to_scene", local_p)
	if scene.get("W") is Node and (scene.get("W") as Node).get("stream") is Node:
		var arr: Array = ((scene.get("W") as Node).get("stream") as Node).call("region", local_p)
		if arr.size() >= 3:
			return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
	return local_p


# --------------------------------------------------------------------------------------------------
# Settlement Lot, Room, Furniture, Material & Owner Lookup
# --------------------------------------------------------------------------------------------------
static func _iter_mounted_town_plans(scene: Node) -> Array:
	var plans: Array = []
	if scene == null:
		return plans

	# 1. Standalone `esper.gd` / `guari.gd` town (`scene.town`)
	var tw0: Variant = scene.get("town")
	if tw0 is Object and (tw0 as Object).get("laid") is Dictionary:
		plans.append({
			"site": _scene_default_site_key(scene),
			"laid": (tw0 as Object).get("laid"),
			"xf": Transform3D.IDENTITY,
			"sim": scene.get("sim"),
			"city": (tw0 as Object).get("city") if (tw0 as Object).get("city") is KratorMultikitCity else null,
		})

	# 2. Greater Xanadu open-world mounts
	var shared_city: KratorMultikitCity = scene.get("_shared_city") as KratorMultikitCity if scene.get("_shared_city") is KratorMultikitCity else null
	for k: String in ["erehwon_mount", "pher_mount", "thalaba_mount", "caves_of_ice_mount", "lightwall_mount",
			"viridian_mount", "qiblai_mount", "gihon_mount", "kirstabal_mount", "landing_mount"]:
		var m: Variant = scene.get(k)
		if m is Object and (m as Object).get("laid") is Dictionary and (m as Object).get("xf") is Transform3D:
			var c_inst: KratorMultikitCity = (m as Object).get("city") as KratorMultikitCity if (m as Object).get("city") is KratorMultikitCity else shared_city
			plans.append({
				"site": k.trim_suffix("_mount"),
				"laid": (m as Object).get("laid"),
				"xf": (m as Object).get("xf"),
				"sim": (m as Object).get("sim"),
				"city": c_inst,
			})

	# Lake Erehwon 20 towns
	var lt: Variant = scene.get("lake_towns")
	if lt is Object and (lt as Object).get("towns") is Array:
		var lcity: KratorMultikitCity = (lt as Object).get("city") as KratorMultikitCity if (lt as Object).get("city") is KratorMultikitCity else shared_city
		for t_v: Variant in ((lt as Object).get("towns") as Array):
			var td: Dictionary = t_v
			if td.get("town") is Dictionary and td.get("xf") is Transform3D:
				plans.append({
					"site": str(td.get("id", td.get("key", "hot-bath"))),
					"title": str(td.get("name", "")),
					"laid": td["town"],
					"xf": td["xf"],
					"sim": td.get("sim"),
					"city": lcity,
				})

	# South sites, lower/upper villages, lizard towns, placed SE expansion towns
	for grp: Array in [["south_sites_mount", "sites", "laid"], ["lower_villages_mount", "villages", "doc"], ["upper_villages_mount", "villages", "doc"]]:
		var gm: Variant = scene.get(grp[0])
		if gm is Object and (gm as Object).get(grp[1]) is Array:
			for s_v: Variant in ((gm as Object).get(grp[1]) as Array):
				var sd: Dictionary = s_v
				if sd.get(grp[2]) is Dictionary and sd.get("xf") is Transform3D:
					plans.append({
						"site": str(sd.get("key", sd.get("id", "erehwon"))),
						"title": str(sd.get("name", "")),
						"laid": sd[grp[2]],
						"xf": sd["xf"],
						"sim": sd.get("sim"),
						"city": shared_city,
					})
	for lk: String in ["tuatara_mount", "komodo_mount"]:
		var lm: Variant = scene.get(lk)
		if lm is Object and (lm as Object).get("laid") is Dictionary and (lm as Object).get("xf") is Transform3D:
			plans.append({
				"site": lk.trim_suffix("_mount"),
				"laid": (lm as Object).get("laid"),
				"xf": (lm as Object).get("xf"),
				"sim": (lm as Object).get("sim"),
				"city": (lm as Object).get("city") as KratorMultikitCity if (lm as Object).get("city") is KratorMultikitCity else shared_city,
			})
	var psm: Variant = scene.get("placed_sites_mount")
	if psm is Object and (psm as Object).get("sites") is Array:
		for ps_v: Variant in ((psm as Object).get("sites") as Array):
			var ps: Dictionary = ps_v
			if ps.get("laid") is Dictionary and ps.get("xf") is Transform3D:
				plans.append({
					"site": str(ps.get("key", "esper")),
					"title": str(ps.get("name", "")),
					"laid": ps["laid"],
					"xf": ps["xf"],
					"sim": (psm as Object).get("sim") if str(ps.get("key", "")) == "esper" else null,
					"city": shared_city,
				})
	if psm is Object and (psm as Object).get("camps") is Array:
		for pc_v: Variant in ((psm as Object).get("camps") as Array):
			var pc: Dictionary = pc_v
			if pc.get("node") != null and pc.get("laid") is Dictionary and pc.get("xf") is Transform3D:
				plans.append({
					"site": str(pc.get("key", "camp")),
					"title": str(pc.get("name", "")),
					"laid": pc["laid"],
					"xf": pc["xf"],
					"sim": null,
					"city": null,
				})
	var bcm: Variant = scene.get("bandit_camps_mount")
	if bcm is Object and (bcm as Object).get("camps") is Array:
		for bc_v: Variant in ((bcm as Object).get("camps") as Array):
			var bc: Dictionary = bc_v
			if bc.get("node") != null and bc.get("laid") is Dictionary and bc.get("xf") is Transform3D:
				plans.append({
					"site": str(bc.get("key", "bandit_camp")),
					"title": str(bc.get("name", "")),
					"laid": bc["laid"],
					"xf": bc["xf"],
					"sim": null,
					"city": null,
				})

	# 3. SE Basins `SbTowns` (`towns.towns`) & `SbKyrene` (`kf-darling`)
	var sbt: Variant = scene.get("towns")
	if sbt is Node and (sbt as Node).get("towns") is Dictionary:
		var sb_city: KratorMultikitCity = (sbt as Node).get("city") as KratorMultikitCity
		var sb_dict: Dictionary = (sbt as Node).get("towns")
		for sid: String in sb_dict.keys():
			var tr: Dictionary = sb_dict[sid]
			if tr.get("lots") is Array and tr.get("origin") is Vector2:
				var org: Vector2 = tr["origin"]
				plans.append({
					"site": sid.get_slice("/", 0),
					"title": _pretty_key(sid),
					"laid": {"lots": tr["lots"]},
					"xf": Transform3D(Basis.IDENTITY, Vector3(org.x, 0.0, org.y)),
					"sim": null,
					"city": sb_city,
				})
	elif sbt is Dictionary:
		# `ehighlands_open.gd` `towns` Dictionary (`site -> {node, town, state}`)
		for eh_sid: String in (sbt as Dictionary).keys():
			var et: Dictionary = (sbt as Dictionary)[eh_sid]
			var etw: Variant = et.get("town")
			var end: Node3D = et.get("node") as Node3D
			if etw is Object and (etw as Object).get("laid") is Dictionary and end != null:
				plans.append({
					"site": eh_sid,
					"title": _pretty_key(eh_sid),
					"laid": (etw as Object).get("laid"),
					"xf": Transform3D(Basis.IDENTITY, end.position),
					"sim": scene.get("sim") if eh_sid == "guari" else null,
					"city": (etw as Object).get("city") as KratorMultikitCity if (etw as Object).get("city") is KratorMultikitCity else null,
				})
	return plans


static func _find_building_at(scene: Node, scene_pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_score := INF

	for P_v: Variant in _iter_mounted_town_plans(scene):
		var P: Dictionary = P_v
		var xf: Transform3D = P["xf"]
		# Coarse distance reject (~2.8 km around settlement origin)
		if Vector2(scene_pos.x - xf.origin.x, scene_pos.z - xf.origin.z).length() > 2800.0:
			continue
		var inv_xf := xf.affine_inverse()
		var lp := inv_xf * scene_pos
		var laid: Dictionary = P["laid"]
		var fr_d: Dictionary = laid.get("frame", {}) if laid.get("frame") is Dictionary else {}
		var datum := float(fr_d.get("datum_m", fr_d.get("lake_level_m", 0.0)))
		if datum == 0.0 and scene_pos.y < -350.0:
			datum = -520.0
		var lots: Array = laid.get("lots", []) + laid.get("fixed", [])
		for idx: int in range(lots.size()):
			var lv: Variant = lots[idx]
			if not (lv is Dictionary):
				continue
			var L: Dictionary = lv
			if not L.has("x") or not L.has("z") or bool(L.get("garden", false)):
				continue
			var lx := float(L["x"])
			var lz := float(L["z"])
			var hw := maxf(1.5, float(L.get("w", float(L.get("hx", 5.0)) * 2.0)) * 0.5)
			var hd := maxf(1.5, float(L.get("d", float(L.get("hz", 5.0)) * 2.0)) * 0.5)
			if absf(lp.x - lx) > hw + hd + 2.5 or absf(lp.z - lz) > hw + hd + 2.5:
				continue
			var ry := float(L.get("ry", L.get("yaw", 0.0)))
			var b_loc := Basis(Vector3.UP, ry).inverse() * Vector3(lp.x - lx, 0.0, lp.z - lz)
			var bx := b_loc.x
			var bz := b_loc.z
			var pad := 1.25
			if absf(bx) > hw + pad or absf(bz) > hd + pad:
				continue
			var ly := float(L.get("y", datum))
			if ly < -2000.0 or (datum < -100.0 and ly > datum * 0.5) or (datum > 100.0 and absf(ly) < datum * 0.5):
				ly += datum
			var bh := maxf(3.6, float(L.get("h", 7.5)))
			if scene_pos.y < ly - 9.5 or scene_pos.y > ly + bh + 4.5:
				continue
			var inside_strict := absf(bx) <= hw + 0.15 and absf(bz) <= hd + 0.15 and scene_pos.y >= ly - 0.6 and scene_pos.y <= ly + bh + 0.8
			var edge_score := maxf(absf(bx) / hw, absf(bz) / hd) + (0.0 if inside_strict else 0.5)
			if edge_score < best_score:
				best_score = edge_score
				best = _describe_lot_building(scene, P, L, idx, Vector3(bx, scene_pos.y - ly, bz), inside_strict)
	return best


static func _describe_lot_building(_scene: Node, plan_entry: Dictionary, L: Dictionary, lot_idx: int, local_in_lot: Vector3, inside_vol: bool) -> Dictionary:
	var site_key := str(plan_entry.get("site", "erehwon"))
	var lore := _lore_for(site_key)
	var stitle := str(plan_entry.get("title", "")) if str(plan_entry.get("title", "")) != "" else str(lore["title"])
	var kit_id := str(L.get("kit", lore.get("culture", "xanadu")))
	var pkey := str(L.get("key", L.get("kind", "house")))
	var role := str(L.get("role", L.get("use", L.get("class", ""))))
	var lot_id := str(L.get("id", "%s.lot.%d" % [site_key, lot_idx]))
	var city: KratorMultikitCity = plan_entry.get("city")
	var pid := "%s:%s" % [kit_id, pkey]
	var pmeta: Dictionary = {}
	var made_of := ""

	if city != null and city.protos.has(pid):
		var P: Dictionary = city.protos[pid]
		pmeta = P.get("meta", {}) if P.get("meta") is Dictionary else {}
		made_of = _materials_from_proto_surfaces(P.get("surfaces", []))
	if made_of == "":
		made_of = _materials_for_culture_and_key(str(lore.get("culture", kit_id)), pkey, role)

	var bname := str(L.get("name", L.get("label", "")))
	var mod_role: Dictionary = {}
	if str(lore.get("culture", "")) == "xanadu" and not bool(L.get("garden", false)):
		var laid_ways: Array = (plan_entry.get("laid", {}) as Dictionary).get("ways", []) as Array
		mod_role = XaModularInteriors.classify_lot(L, laid_ways)
		if bname == "" and str(mod_role.get("title", "")) != "":
			var w_nm := str((mod_role.get("ward", {}) as Dictionary).get("name", ""))
			bname = "%s (%s)" % [str(mod_role["title"]), w_nm if w_nm != "" else stitle]
	if bname == "":
		bname = str(pmeta.get("name", pmeta.get("label", "")))
	if bname == "" or bname == pkey:
		bname = _human_building_name(pkey, role, stitle)

	# Room lookup inside hollow multi-room buildings
	var room_name := ""
	var room_list: Array = pmeta.get("rooms", []) as Array
	if room_list.is_empty():
		room_list = XaRooms.item(pkey, int(L.get("v", 0))).get("rooms", []) as Array
	for rm_v: Variant in room_list:
		if rm_v is Dictionary:
			var rm: Dictionary = rm_v
			var b: Variant = rm.get("box", rm.get("b", null))
			if b is Array and (b as Array).size() >= 6:
				var ba: Array = b
				if local_in_lot.x >= float(ba[0]) - 0.35 and local_in_lot.x <= float(ba[3]) + 0.35 \
						and local_in_lot.y >= float(ba[1]) - 0.45 and local_in_lot.y <= float(ba[4]) + 0.45 \
						and local_in_lot.z >= float(ba[2]) - 0.35 and local_in_lot.z <= float(ba[5]) + 0.35:
					room_name = _pretty_key(str(rm.get("kind", rm.get("id", "Interior Room"))))
					break
			elif b is Array and (b as Array).size() == 4:
				var b4: Array = b
				var ry0 := float(rm.get("y", 0.0))
				var rh0 := float(rm.get("h", 3.0))
				if local_in_lot.x >= float(b4[0]) - 0.35 and local_in_lot.x <= float(b4[2]) + 0.35 \
						and local_in_lot.y >= ry0 - 0.45 and local_in_lot.y <= ry0 + rh0 + 0.45 \
						and local_in_lot.z >= float(b4[1]) - 0.35 and local_in_lot.z <= float(b4[3]) + 0.35:
					var rk_s := str(rm.get("kind", rm.get("id", "Interior Room")))
					if rk_s == "shop" and str(mod_role.get("category", "")) == "residential":
						rk_s = "reception_parlour"
					room_name = _pretty_key(rk_s)
					break

	var eff_lore := lore
	if not mod_role.is_empty() and mod_role.get("ward") is Dictionary:
		var wsub := str((mod_role["ward"] as Dictionary).get("subfaction", ""))
		if wsub != "":
			eff_lore = lore.duplicate()
			eff_lore["subfaction"] = wsub
	var owner_info := _resolve_lot_owner_and_status(plan_entry.get("sim") as Node, L, lot_id, lot_idx, pkey, role, eff_lore)
	return {
		"lot": L,
		"lot_id": lot_id,
		"lot_xf": plan_entry["xf"] * Transform3D(Basis(Vector3.UP, float(L.get("ry", L.get("yaw", 0.0)))), Vector3(float(L["x"]), float(L.get("y", 0.0)), float(L["z"]))),
		"datum_m": float(((plan_entry["laid"] as Dictionary).get("frame", {}) as Dictionary).get("datum_m", 0.0)),
		"building_name": bname,
		"room_name": room_name,
		"settlement_title": stitle,
		"made_of": made_of,
		"owner": owner_info["owner"],
		"nation": owner_info["nation"],
		"subfaction": owner_info["subfaction"],
		"condition": owner_info["condition"],
		"is_inside_volume": inside_vol,
		"tags": "lot:%s · proto:%s#%d · role:%s" % [lot_id, pid, int(L.get("v", 0)), role if role != "" else "building"],
	}


static func _resolve_lot_owner_and_status(sim: Node, L: Dictionary, lot_id: String, lot_idx: int, pkey: String, role: String, lore: Dictionary) -> Dictionary:
	var nation := str(lore.get("nation", "Sultanate of Xanadu"))
	var subfac := str(lore.get("subfaction", ""))
	var cond := str(lore.get("condition", "Sound · Occupied"))
	var kl := (pkey + " " + role).to_lower()

	# 1. Try active settlement sim for live citizen household or workplace proprietor!
	var owner := ""
	if sim != null and is_instance_valid(sim):
		if sim.has_method("lot_owner_summary"):
			owner = str(sim.call("lot_owner_summary", lot_id)).strip_edges()
		if owner == "" and sim.get("citizens") is Array:
			var cits: Array = sim.get("citizens")
			for c_v: Variant in cits:
				if c_v is Dictionary:
					var cd: Dictionary = c_v
					if str(cd.get("home_lot", cd.get("home_id", ""))) == lot_id or str(cd.get("work_lot", cd.get("work_id", ""))) == lot_id:
						var cname := str(cd.get("name", ""))
						var crole := str(cd.get("role", "resident"))
						if cname != "":
							owner = "%s (%s)" % [cname, crole.capitalize()]
							break

	# 2. Subfaction & institutional specialization from building archetype
	if kl.contains("mint") or kl.contains("assay"):
		if owner == "":
			owner = "Imperial Mint-Master & Fifth Bullion Directorate"
		subfac = "Royal Qud Mint & Fifth Assessors"
		cond = "Immaculate · Guarded treasury"
	elif kl.contains("palace") or kl.contains("throne") or kl.contains("diwan") or kl.contains("citadel"):
		if owner == "":
			owner = "Crown Household & Court Chamberlain"
		cond = "Immaculate · Court precinct"
	elif kl.contains("temple") or kl.contains("shrine") or kl.contains("stupa") or kl.contains("mandala") or kl.contains("monastery") or kl.contains("mosque"):
		if owner == "":
			owner = "Resident Priesthood & Sanctuary Trust"
		cond = "Well-kept · Consecrated precinct"
	elif kl.contains("bath") or kl.contains("hammam"):
		if owner == "":
			owner = "Municipal Bathhouse Guild"
		cond = "Well-kept · Steaming & open"
	elif kl.contains("serai") or kl.contains("inn") or kl.contains("teahouse") or kl.contains("tavern"):
		if owner == "":
			owner = "Hosteler %s" % _det_person_name(str(lore.get("culture", "xanadu")), lot_id.hash() ^ 0x51A1)
		if subfac == "":
			subfac = "Caravanserai & Teahouse Keepers' Guild"
		cond = "Well-kept · Open to travellers"
	elif kl.contains("smith") or kl.contains("forge") or kl.contains("foundry") or kl.contains("kiln") or kl.contains("mill") or kl.contains("workshop"):
		if owner == "":
			owner = "Master Artificer %s" % _det_person_name(str(lore.get("culture", "xanadu")), lot_id.hash() ^ 0x37F1)
		cond = "Sound · Active workshop"
	elif kl.contains("shop") or kl.contains("market") or kl.contains("bazaar") or kl.contains("souq") or kl.contains("warehouse") or kl.contains("granary"):
		if owner == "":
			owner = "Merchant %s" % _det_person_name(str(lore.get("culture", "xanadu")), lot_id.hash() ^ 0x29C3)
		cond = "Sound · Open for trade"
	elif kl.contains("guard") or kl.contains("gate") or kl.contains("watch") or kl.contains("tower") or kl.contains("barrack"):
		if owner == "":
			owner = "Town Watch & Gate Captaincy"
		cond = "Sound · Garrisoned"
	elif kl.contains("ruin") or kl.contains("sealed"):
		if owner == "":
			owner = "Unclaimed / Sealed Pre-Collapse Sector"
		cond = "Ancient Ruin · Weathered"

	if owner == "":
		var hh_name := _det_person_name(str(lore.get("culture", "xanadu")), lot_id.hash() + lot_idx * 131)
		owner = "Household of %s" % hh_name

	if bool(L.get("burnt", false)) or kl.contains("burnt"):
		cond = "Charred / Fire-damaged"
	elif bool(L.get("building_now", false)):
		cond = "Under construction"

	return {
		"owner": owner,
		"nation": nation,
		"subfaction": subfac,
		"condition": cond,
	}


static func _det_person_name(culture: String, seed_val: int) -> String:
	var eth := "xanadu"
	var cl := culture.to_lower()
	if cl.contains("guari"):
		eth = "guari"
	elif cl.contains("talei"):
		eth = "talei"
	elif cl.contains("dasri") or cl.contains("jabal") or cl.contains("yuni"):
		eth = "dasri"
	elif cl.contains("lizard"):
		eth = "lizardmen"
	var gender := "f" if (absi(seed_val) % 2) == 0 else "m"
	var rec: Dictionary = KSimNames.draw_person("inspector", "lot_%d" % absi(seed_val), eth, gender, "common", {}, 1, "xanadu")
	var nm: String = str(rec.get("typed", rec.get("name", "")))
	return nm if nm != "" else "Mīrān"


static func _pick_lot_furniture(cam: Camera3D, screen_pos: Vector2, bctx: Dictionary, local_hit: Vector3, scene_hit: Vector3) -> Dictionary:
	var L: Dictionary = bctx.get("lot", {})
	if L.is_empty():
		return {}
	var plan: Dictionary = XaFurnish.plan_lot(L)
	var rows: Array = plan.get("items", plan.get("rows", [])) if plan is Dictionary else []
	if rows.is_empty():
		return {}
	var lot_xf: Transform3D = bctx["lot_xf"]
	var datum := float(bctx.get("datum_m", 0.0))
	var base_y := float(L.get("y", datum))
	if absf(base_y) < 40.0 and absf(datum) > 100.0:
		base_y += datum
	lot_xf.origin.y = base_y

	var ro := cam.project_ray_origin(screen_pos)
	var rd := cam.project_ray_normal(screen_pos)
	var scene_off := scene_hit - local_hit
	var best: Dictionary = {}
	var best_d := 0.72

	for r_v: Variant in rows:
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		var fkey := str(r.get("key", ""))
		if fkey == "":
			continue
		var fp_scene := lot_xf * Vector3(float(r.get("x", 0.0)), float(r.get("y", 0.0)) + 0.45, float(r.get("z", 0.0)))
		var fp_local := fp_scene - scene_off
		var t := (fp_local - ro).dot(rd)
		if t < 0.2 or t > ro.distance_to(local_hit) + 1.2:
			continue
		var perp := (ro + rd * t).distance_to(fp_local)
		var hit_near := fp_scene.distance_to(scene_hit)
		var score := minf(perp, hit_near * 0.75)
		if score < best_d:
			best_d = score
			best = {
				"key": fkey,
				"title": _pretty_furniture_name(fkey),
				"made_of": _furniture_material(fkey),
				"room": str(r.get("room", "")),
				"use": str(r.get("use", "furnishing")),
			}
	return best


static func _nearest_lot_furniture(bctx: Dictionary, scene_hit: Vector3) -> Dictionary:
	var L: Dictionary = bctx.get("lot", {})
	var plan: Dictionary = XaFurnish.plan_lot(L) if not L.is_empty() else {}
	var rows: Array = plan.get("items", plan.get("rows", [])) if plan is Dictionary else []
	if rows.is_empty():
		return {}
	var lot_xf: Transform3D = bctx["lot_xf"]
	var datum := float(bctx.get("datum_m", 0.0))
	var base_y := float(L.get("y", datum))
	if absf(base_y) < 40.0 and absf(datum) > 100.0:
		base_y += datum
	lot_xf.origin.y = base_y
	var best: Dictionary = {}
	var best_d := 1.4
	for r_v: Variant in rows:
		if r_v is Dictionary:
			var r: Dictionary = r_v
			var fkey := str(r.get("key", ""))
			var fp := lot_xf * Vector3(float(r.get("x", 0.0)), float(r.get("y", 0.0)) + 0.4, float(r.get("z", 0.0)))
			var d := fp.distance_to(scene_hit)
			if fkey != "" and d < best_d:
				best_d = d
				best = {"key": fkey, "title": _pretty_furniture_name(fkey), "made_of": _furniture_material(fkey), "room": str(r.get("room", "")), "use": str(r.get("use", ""))}
	return best


# --------------------------------------------------------------------------------------------------
# Material & Archetype Humanizers
# --------------------------------------------------------------------------------------------------
static func _materials_from_proto_surfaces(surfaces: Array) -> String:
	var found := PackedStringArray()
	for s_v: Variant in surfaces:
		if not (s_v is Dictionary):
			continue
		var sd: Dictionary = s_v
		for k: String in ["lib", "fam"]:
			var raw := str(sd.get(k, "")).strip_edges()
			if raw == "":
				continue
			var tail := (raw.get_slice(".", 1) if raw.contains(".") else raw).to_lower()
			var mapped := ""
			if FAM_SUBSTANCE.has(tail):
				mapped = str(FAM_SUBSTANCE[tail])
			else:
				for fk: String in FAM_SUBSTANCE.keys():
					if tail.contains(fk):
						mapped = str(FAM_SUBSTANCE[fk])
						break
			if mapped != "" and not found.has(mapped):
				found.append(mapped)
				if found.size() >= 3:
					return ", ".join(found)
	return ", ".join(found)


static func _materials_for_culture_and_key(culture: String, pkey: String, role: String) -> String:
	var kl := (pkey + " " + role).to_lower()
	if kl.contains("tent") or kl.contains("yurt") or kl.contains("pavilion"):
		return "Oiled yak-wool felt, woven goat-hair canvas & peeled poplar poles"
	var cl := culture.to_lower()
	if cl.contains("guari"):
		return "Fitted highland andesite ashlar, adobe upper walls & ichu-grass or tile roof"
	elif cl.contains("talei"):
		return "Dry-laid mountain schist masonry, heavy timber beams & split-slate roof"
	elif cl.contains("dasri") or cl.contains("jabal"):
		return "Sun-dried mud-brick, lime-washed banco render & date-palm ceiling joists"
	elif cl.contains("yuni"):
		return "Coursetted basin stone, rammed-earth walls & salvaged alloy tie-beams"
	elif cl.contains("lizard"):
		return "Cyclopean river-stone plinths, bundled marsh-reed thatch & bronze cramps"
	return "Lime-washed Xanadu brick, carved cedar timber & glazed kashi ceramic tile"


static func _furniture_material(fkey: String) -> String:
	var fl := fkey.to_lower()
	for k: String in FURN_SUBSTANCE.keys():
		if fl.contains(k):
			return str(FURN_SUBSTANCE[k])
	return "Carved seasoned hardwood & forged brass fittings"


static func _classify_standalone(scene: Node, raw: Dictionary, scene_pos: Vector3) -> Dictionary:
	var nm := str(raw.get("name", "Object")).strip_edges()
	var tgs := str(raw.get("tags", "")).strip_edges()
	var nl := (nm + " " + tgs).to_lower()

	if bool(raw.get("is_ground", false)):
		return {
			"badge": "TERRAIN",
			"name": _ground_surface_name(scene, scene_pos),
			"made_of": _ground_surface_material(scene, scene_pos),
			"tags": "role:terrain · elev:%.1fm" % scene_pos.y,
		}
	if nl.contains("fountain") or nl.contains("rimstone") or nl.contains("cascade") or nl.contains("geyser"):
		return {
			"badge": "FOUNTAIN",
			"name": "Mighty Fountain of Māiti-Phāuntan" if nl.contains("fountain") or nl.contains("mighty") else _pretty_key(nm),
			"made_of": "Carved Calacatta opaline travertine sinter & live geothermal spring water",
			"tags": tgs,
		}
	if nl.contains("hwy_") or nl.contains("macro-highways") or nl.contains("highway"):
		return {
			"badge": "HIGHWAY",
			"name": nm,
			"made_of": "Crowned stone paving, crushed basalt metalling & dressed masonry kerbs",
			"tags": tgs,
		}
	if nl.contains("cypress") or nl.contains("pine") or nl.contains("spruce") or nl.contains("larch") or nl.contains("birch") \
			or nl.contains("palm") or nl.contains("tree") or nl.contains("cohort") or nl.contains("flora") or nl.contains("willow") or nl.contains("bamboo"):
		return {
			"badge": "FLORA",
			"name": _pretty_key(nm),
			"made_of": "Living heartwood, fibrous bark & seasonal foliage",
			"tags": tgs,
		}
	if nl.contains("siphon") or nl.contains("wirebush") or nl.contains("bellows") or nl.contains("stromatolite") or nl.contains("fern") or nl.contains("sedge") or nl.contains("understory"):
		return {
			"badge": "FLORA",
			"name": _pretty_key(nm),
			"made_of": "Fibrous plant tissue, resinous stems & mineral-crusted leaves",
			"tags": tgs,
		}
	if nl.contains("rock") or nl.contains("boulder") or nl.contains("talus") or nl.contains("erratic") or nl.contains("outcrop") or nl.contains("suevite") or nl.contains("basalt") or nl.contains("megalith"):
		var is_mega := nl.contains("megalith") or nl.contains("mr0") or nl.contains("watcher") or nl.contains("astrolabe")
		return {
			"badge": "MONUMENT" if is_mega else "LANDFORM",
			"name": _pretty_key(nm),
			"made_of": "Dressed Ancient monolith stone & bronze inlays" if is_mega else "Weathered native bedrock, flood basalt & lichen-crusted talus",
			"tags": tgs,
		}
	for fk: String in FURN_SUBSTANCE.keys():
		if nl.contains(fk):
			return {
				"badge": "FURNITURE",
				"name": _pretty_furniture_name(nm),
				"made_of": str(FURN_SUBSTANCE[fk]),
				"tags": tgs,
			}
	return {
		"badge": "OBJECT",
		"name": _pretty_key(nm),
		"made_of": "Seasoned timber, dressed stone & forged metal fittings",
		"tags": tgs,
	}


static func _ground_surface_name(scene: Node, scene_pos: Vector3) -> String:
	var reg: Variant = scene.get("region") if scene != null else null
	if reg is RefCounted and (reg as RefCounted).has_method("region_of"):
		var rid := str((reg as RefCounted).call("region_of", scene_pos.x, scene_pos.z))
		if rid != "":
			return "%s Basin Floor" % _pretty_key(rid)
	return "%s Ground" % _scene_region_title(scene)


static func _ground_surface_material(scene: Node, scene_pos: Vector3) -> String:
	var reg: Variant = scene.get("region") if scene != null else null
	if reg is RefCounted and (reg as RefCounted).has_method("region_of"):
		var rid := str((reg as RefCounted).call("region_of", scene_pos.x, scene_pos.z))
		match rid:
			"ricochetpeaks":
				return "Impact suevite breccia, alpine scree & boreal turf"
			"siphon-pits":
				return "Vesicular flood basalt, hydrothermal sinter & damp maar loam"
			"slabfields":
				return "Fractured flood-basalt slabs, windblown loess & desert pavement"
			"loom-chasms":
				return "Columnar chasm basalt, alluvial gravel & mineral crust"
	var stitle := _scene_region_title(scene).to_lower()
	if stitle.contains("highlands") or stitle.contains("guari"):
		return "Megabreccia puna turf, frost-shattered andesite & tussock loam"
	if stitle.contains("bowl") or stitle.contains("esper"):
		return "Arid alluvial gravel, wind-rippled erg sand & alkali salt-crust"
	return "Alluvial valley loam, weathered limestone-andesite regolith & meadow turf"


static func _pretty_door_name(entry: Dictionary) -> String:
	var rec: Dictionary = entry.get("rec", {})
	var dkind := str(rec.get("kind", "swing")).capitalize()
	var pair_s := "Double " if bool(rec.get("pair", false)) else ""
	var state_s := "Open" if float(entry.get("target", entry.get("open", 0.0))) > 0.5 else "Shut"
	return "%s%s Door (%s)" % [pair_s, dkind, state_s]


static func _pretty_furniture_name(fkey: String) -> String:
	var s := fkey
	for pref: String in ["xanadu_common_", "xanadu_court_", "xanadu_trade_", "xanadu_works_", "xanadu_caravan_", "catalog_"]:
		if s.begins_with(pref):
			var tier_p := ""
			if pref == "xanadu_court_":
				tier_p = "Court "
			elif pref == "xanadu_trade_":
				tier_p = "Workshop "
			s = tier_p + s.trim_prefix(pref)
			break
	return _pretty_key(s)


static func _human_building_name(pkey: String, role: String, stitle: String) -> String:
	var k := pkey.strip_edges()
	var storey_p := ""
	if k.contains("~"):
		var form := k.get_slice("~", 1).to_lower()
		k = k.get_slice("~", 0)
		if form.begins_with("three"):
			storey_p = "Three-Storey "
		elif form.begins_with("two"):
			storey_p = "Two-Storey "
		elif form.begins_with("one"):
			storey_p = "Single-Storey "
	for pref: String in ["xa_cit_", "xa_ad_", "qb_ad_", "xa_", "qb_", "ds_", "iz_", "vern_", "gt_", "tl_", "yn_"]:
		if k.begins_with(pref):
			k = k.trim_prefix(pref)
			break
	var kl := k.to_lower()
	var base := ""
	if kl in ["mid_a", "mid_b", "mid_c", "mid_d", "andean_mid"]:
		base = storey_p + "Townhouse"
	elif kl in ["poor_a", "poor_b", "poor_c", "andean_poor"]:
		base = storey_p + "Artisan Dwelling"
	elif kl in ["rich_a", "rich_b", "rich_c", "andean_rich"]:
		base = storey_p + "Merchant Residence"
	else:
		base = storey_p + _pretty_key(k)
	if role != "" and not base.to_lower().contains(role.to_lower()) and role.to_lower() not in ["building", "lot", "fixed", "house"]:
		base = "%s (%s)" % [base, _pretty_key(role)]
	if stitle != "" and base.length() < 14 and not base.to_lower().contains(stitle.to_lower()):
		return "%s %s" % [stitle, base]
	return base


static func _pretty_key(raw: String) -> String:
	var clean := raw.replace(":", " ").replace("-", " ").replace("_", " ").strip_edges()
	var parts := clean.split(" ", false)
	var out := PackedStringArray()
	for w: String in parts:
		if w.length() <= 2 and w.is_valid_int():
			out.append(w)
		else:
			out.append(w.substr(0, 1).to_upper() + w.substr(1))
	return " ".join(out) if not out.is_empty() else raw


static func _lore_for(site_key: String) -> Dictionary:
	var k := site_key.to_lower().strip_edges()
	if SETTLEMENT_LORE.has(k):
		return SETTLEMENT_LORE[k]
	if k.begins_with("xl."):
		return {"title": _pretty_key(k.trim_prefix("xl.")), "nation": "Sultanate of Xanadu", "subfaction": "Lake Erehwon Shore-Guilds", "culture": "xanadu", "condition": "Sound · Lakeshore town"}
	return {"title": _pretty_key(site_key), "nation": "Sultanate of Xanadu", "subfaction": "Local Municipal Council", "culture": "xanadu", "condition": "Sound · Occupied"}


static func _nearest_settlement_lore(scene: Node, scene_pos: Vector3) -> Dictionary:
	var best_d := 4200.0
	var best: Dictionary = {}
	for P_v: Variant in _iter_mounted_town_plans(scene):
		var P: Dictionary = P_v
		var xf: Transform3D = P["xf"]
		var d := Vector2(scene_pos.x - xf.origin.x, scene_pos.z - xf.origin.z).length()
		if d < best_d:
			best_d = d
			var lr := _lore_for(str(P.get("site", "erehwon"))).duplicate()
			if str(P.get("title", "")) != "":
				lr["title"] = str(P["title"])
			best = lr
	if best.is_empty() and scene != null and scene.get("meta") is Dictionary:
		# `catch_bowl.gd` scale-model sites
		var md: Dictionary = scene.get("meta")
		var off: Array = md.get("origin_offset_m", [0, 0])
		for s_v: Variant in (md.get("sites", []) as Array):
			if s_v is Dictionary and not bool((s_v as Dictionary).get("ancient_ruin", false)):
				var sd: Dictionary = s_v
				var sx := float(sd.get("x", 0.0)) - float(off[0])
				var sz := float(sd.get("z", 0.0)) - float(off[1])
				var ds := Vector2(scene_pos.x - sx, scene_pos.z - sz).length()
				if ds < 18000.0 and ds < best_d:
					best_d = ds
					best = _lore_for(str(sd.get("id", sd.get("name", "jabal")))).duplicate()
					best["title"] = str(sd.get("name", best.get("title", "")))
	return best


static func _scene_default_site_key(scene: Node) -> String:
	if scene == null or scene.get_script() == null:
		return "erehwon"
	var sp := str((scene.get_script() as Script).resource_path).get_file().trim_suffix(".gd")
	if sp in ["xanadu_open"]:
		return "erehwon"
	if sp in ["se_basins_open"]:
		return "kf-darling"
	if sp in ["ehighlands_open", "guari"]:
		return "guari"
	return sp


static func _scene_region_title(scene: Node) -> String:
	if scene != null and scene.has_method("site_title"):
		return str(scene.call("site_title"))
	if scene != null and scene.get("W") is Node and (scene.get("W") as Node).get("stream") is Node:
		var idx: Variant = ((scene.get("W") as Node).get("stream") as Node).get("index")
		if idx is Dictionary and str((idx as Dictionary).get("region", "")) != "":
			return _pretty_key(str((idx as Dictionary)["region"]))
	return "Greater Xanadu"
