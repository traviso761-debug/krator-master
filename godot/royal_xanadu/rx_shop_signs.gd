extends Node3D
## ROYAL XANADU STREET-LEVEL SHOP DRESSING & `[E]`-READABLE SIGNS (`godot/royal_xanadu/rx_shop_signs.gd`)
## Ensures every shop, workshop, tavern, teahouse, and caravanserai inn in Royal Xanadu is:
##   1. Visually identifiable from street level at 25+ m via:
##      - A projecting wrought-iron scroll bracket + carved double-sided signboard in canonical Krator
##        seal-script (`KScriptPlaques.order_sign_mat` — ZERO English text rendered in 3D!);
##      - A distinct, color-coded 3D sculpted Guild Trade Emblem hanging beneath the iron arm
##        (brass balance scales, draped silk bolt & shuttle, 3 golden bullion rings, open gilt codex & scroll,
##        golden braided loaf & peel, silver-blue lake trout, copper swan-neck alembic, turquoise kashi amphora,
##        iron horn anvil & hammer, tri-color dyed yarn skeins, copper wine ewer & amber goblet lantern,
##        polished brass samovar teapot, or gilded 8-spoke caravan wheel & red inn lantern);
##      - Matching sidewalk trade display props (`catalog-props.glb` MultiMeshes) flanking the open shopfront!
##   2. Interactive via **`[E]`** in Walk/Fly Mode and Party Mode (plus clickable in `KratorWorldInspector`):
##      - Looking at / standing near any shop sign shows a subtle `[E] Read sign` HUD prompt;
##      - Pressing `[E]` opens a handsome parchment-and-lacquer Sign Reading Card & toast with the full
##        translated establishment name, guild specialty, ward, hours, and proprietor inscription!

const KScriptPlaques := preload("res://krator/kscript_plaques.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")

const SIGN_CELL_M := 16.0
const SIGN_VIS_M := 88.0
const PROP_CELL_M := 96.0
const PROP_VIS_M := 68.0
const READ_MAX_DIST := 6.0

## Trade visual language: [emblem_id, plaque_bg_color, trade_badge_label, motto, street_props]
const TRADE_PROFILES := {
	# 14 Retail Shops
	"spice_tea_factor": ["scales", Color(0.46, 0.14, 0.10), "Saffron, Tea & Cacao Factor", "True weight in brass; mountain brick-tea & red saffron sealed dry.", ["xanadu_trade_bin", "xanadu_works_weigh_scale"]],
	"grain_chandler": ["scales", Color(0.44, 0.28, 0.11), "Grain, Flour & Pulse Chandler", "Clean lake-barley, milled flour & highland quinoa by the stamped measure.", ["xanadu_trade_bin", "xanadu_trade_barrel"]],
	"silk_carpet_draper": ["silk", Color(0.36, 0.10, 0.28), "Silk, Brocade & Court Carpet Draper", "Looms of the Vale & court carpets knotted three hundred to the span.", ["xanadu_caravan_silk_bale_rack", "xanadu_common_chest"]],
	"tailor_furrier": ["silk", Color(0.28, 0.14, 0.34), "Tailor, Embroidery & Highland Furrier", "Robes cut to the Eight Orders, felt cloaks & winter chubas.", ["xanadu_caravan_silk_bale_rack", "xanadu_caravan_brazier_chuba_chest"]],
	"goldsmith_changer": ["bullion", Color(0.14, 0.16, 0.36), "Goldsmith, Assayer & Moneychanger", "Four grams of fine gold to the qud; foreign coin weighed & touched.", ["xanadu_expat_sample_vitrine_cabinet", "xanadu_court_lamp"]],
	"bookseller_scribe": ["codex", Color(0.13, 0.24, 0.34), "Bookseller, Mapmaker & Calligrapher", "Fair petitions copied while one waits; maps of the Lake & the Ring.", ["xanadu_common_scroll_rack", "xanadu_common_tablet_rack"]],
	"baker_tannur": ["bread", Color(0.50, 0.24, 0.09), "Ward Tannur Bakery & Flatbread Oven", "Hot sesame flatbreads at dawn, noon & dusk; honey cakes on Firaiḍē.", ["xanadu_trade_bin", "xanadu_common_store"]],
	"fruiterer_honey": ["bread", Color(0.38, 0.28, 0.08), "Orchard Fruiterer & Comb-Honey Seller", "Bluff apricots, pomegranates, walnuts & white comb-honey from the terraces.", ["xanadu_common_creel", "xanadu_trade_barrel"]],
	"fishmonger": ["fish", Color(0.10, 0.28, 0.34), "Lake Erehwon Fishmonger & Saltery", "Morning silver-trout off the launches, smoked char & salted roe.", ["xanadu_common_creel", "xanadu_trade_barrel"]],
	"apothecary_perfumer": ["alembic", Color(0.10, 0.32, 0.24), "Herbal Apothecary, Perfumer & Distiller", "Rosewater, snow-lotus cordials, mountain simples & ambergris.", ["xanadu_works_herb_bench", "xanadu_court_censer"]],
	"potter_kashi": ["amphora", Color(0.06, 0.36, 0.36), "Celadon Potter & Glazed Kashi Tilemaker", "Seven-colour kashi stars, water jars & celadon tea bowls.", ["xanadu_common_store", "xanadu_common_relic_crate"]],
	"ironmonger_tack": ["anvil", Color(0.20, 0.21, 0.24), "Ironmonger, Toolsmith & Caravan Tack", "Pack-saddles, glyptodont girths, tempered adzes & hearth kettles.", ["xanadu_trade_grindstone", "xanadu_arms_saddle_rack"]],
	"reed_mat_weaver": ["skeins", Color(0.26, 0.30, 0.14), "Reed-Mat, Basket & Rope Chandler", "Braided mooring hawsers, rush floor-mats & porter creels.", ["xanadu_common_creel", "xanadu_common_rope_walk_post"]],
	"salvage_moonglass": ["scales", Color(0.16, 0.26, 0.36), "Artificer Salvage & Moonglass Curios", "Old-hull bronze fittings, prism lenses & lamp filaments.", ["xanadu_common_relic_crate", "xanadu_common_azure_lamp"]],

	# 10 Active Workshops
	"smithy_forge": ["anvil", Color(0.22, 0.14, 0.12), "Blacksmith, Tool & Copper Forge", "Charcoal blown from dawn; edges steeled, hinges & cauldrons mended.", ["xanadu_trade_anvil", "xanadu_trade_trough"]],
	"fletcher_bowyer": ["anvil", Color(0.30, 0.18, 0.11), "Composite Bowyer & Saddler's Bench", "Horn-backed bows seasoned two winters, fletched shafts & leatherwork.", ["xanadu_arms_arrow_bin", "xanadu_arms_saddle_rack"]],
	"weaver_loom": ["skeins", Color(0.38, 0.11, 0.24), "Silk & Brocade Loom Workshop", "Draw-looms singing twelve hours a day; warp dyed in the upper square.", ["xanadu_caravan_silk_bale_rack", "xanadu_common_drying_rack"]],
	"dyeworks": ["skeins", Color(0.12, 0.20, 0.44), "Indigo, Cochineal & Orpiment Dyeworks", "Nine dips for royal indigo, madder root & crushed cochineal.", ["xanadu_trade_vat", "xanadu_common_drying_rack"]],
	"pottery_kiln": ["amphora", Color(0.08, 0.34, 0.34), "Kashi Tile & Celadon Kiln Studio", "Turquoise & cobalt glazes fired on pine-wood.", ["xanadu_common_store", "xanadu_trade_bin"]],
	"lacquer_studio": ["amphora", Color(0.42, 0.09, 0.09), "Cinnabar & Black Lacquerware Studio", "Forty coats rubbed smooth with river-ash and oil.", ["xanadu_common_drying_rack", "xanadu_common_chest"]],
	"tea_withering": ["samovar", Color(0.22, 0.32, 0.14), "Brick-Tea Withering & Rolling House", "Oidong leaf steamed, pressed with the eight seals & cured.", ["xanadu_trade_barrel", "xanadu_trade_tea_tasting_table"]],
	"fermentary_still": ["alembic", Color(0.34, 0.12, 0.22), "Fruit-Wine Fermentary & Copper Stillhouse", "Apricot brandy, pomegranate wine & spiced mountain cordial.", ["xanadu_trade_barrel", "xanadu_trade_barrel"]],
	"boatwright_net": ["fish", Color(0.12, 0.26, 0.34), "Harbour Boatwright, Sail & Net Loft", "Tarred cedar strakes, lateen canvas & deep-water gill nets.", ["xanadu_common_paddle_rack", "xanadu_common_creel"]],
	"salvage_artificer": ["alembic", Color(0.16, 0.22, 0.34), "Prism-Lamp & Dynamo Artificer Bench", "Oil-dynamo coils wound & moonglass panes set in brass.", ["xanadu_cable_drum", "xanadu_common_azure_lamp"]],

	# 5 Taverns, Teahouses & Inns
	"neighbourhood_tavern": ["goblet", Color(0.42, 0.14, 0.10), "Ward Taproom & Supper House", "Hot lamb broth, millet beer & apricot wine till the second watch.", ["xanadu_trade_barrel", "xaset_street_tea"]],
	"harbour_sailor_tavern": ["goblet", Color(0.14, 0.24, 0.36), "Harbour Boatmen's Taproom & Broth-House", " fried lake-fish, dark ale & a dry bench by the coals for wet oarsmen.", ["xanadu_trade_barrel", "xaset_street_tea"]],
	"grand_samovar_teahouse": ["samovar", Color(0.08, 0.34, 0.32), "Copper-Samovar Teahouse & Nard Parlour", "Butter-tea, saffron green infusion, nard boards & storytellers.", ["xaset_street_tea", "xanadu_common_lamp"]],
	"merchant_wine_hall": ["goblet", Color(0.36, 0.10, 0.22), "Bazaar Factors' Wine-Hall & Roast House", "Sealed vintage jars, skewered meats & quiet alcoves for a bargain.", ["xaset_street_tea", "xanadu_court_lamp"]],
	"caravanserai_inn": ["inn_wheel", Color(0.44, 0.24, 0.08), "Chartered Caravanserai & Travellers' Inn", "Dry bunks above, locked strong-room & foddered stalls in the yard.", ["xanadu_trade_barrel", "xanadu_caravan_brazier_chuba_chest"]],
}

const HOUSE_NAMES_A := [
	"The Golden", "The Turquoise", "The Nine-Spout", "The Red Meltwater", "The Lotus",
	"The Saffron", "The Two-Oar", "The Painted", "The Cedar", "The Eight-Spoke",
	"The Opal", "The Blue Heron", "The Pomegranate", "The Silver Carp", "The White Chadar",
	"The Cinnabar", "The Morning Star", "The Caravan", "The Brass", "The Laughing",
]
const HOUSE_NAMES_B := {
	"scales": ["Balance", "Measure", "Scale-House", "Steelyard"],
	"silk": ["Shuttle", "Brocade", "Loom & Carpet", "Pavilion"],
	"bullion": ["Touchstone", "Three Rings", "Assay", "Strongbox"],
	"codex": ["Scroll", " Reed-Pen", "Astrolabe", "Folio"],
	"bread": ["Peel", "Tannur", "Honey-Loaf", "Sheaf"],
	"fish": ["Creel", "Silver Trout", "Harbour Net", "Anchor"],
	"alembic": ["Alembic", "Rose-Flask", "Still", "Mortar"],
	"amphora": ["Kiln", "Star-Tile", "Amphora", "Glaze-Pot"],
	"anvil": ["Anvil", "Hammer", "Bellows", "Hearth"],
	"skeins": ["Three Skeins", "Spindle", "Indigo Vat", "Warp"],
	"goblet": ["Ewer", "Flagon", "Lantern", "Cup"],
	"samovar": ["Samovar", "Kettle", "Tea-Bowl", "Plane-Tree"],
	"inn_wheel": ["Wheel", "Way-Bell", "Rest", "Gate-Lantern"],
}

static var _bracket_mesh: ArrayMesh = null
static var _emblem_meshes := {}
static var _plaque_box_mesh: ArrayMesh = null
static var _mesh_mutex := Mutex.new()

var signs: Array = []           # Array of sign dicts
var _grid := {}                 # Vector2i -> Array[int]
var _hud_layer: CanvasLayer = null
var _prompt_panel: PanelContainer = null
var _prompt_label: Label = null
var _card_panel: PanelContainer = null
var _card_title: Label = null
var _card_sub: Label = null
var _card_body: Label = null
var _card_timer := 0.0
var _prompt_tick := 0.0


func _ready() -> void:
	add_to_group("krator_readable_signs")
	set_process(DisplayServer.get_name() != "headless")


func _process(delta: float) -> void:
	if _card_timer > 0.0:
		_card_timer -= delta
		if _card_timer <= 0.0 and _card_panel != null:
			_card_panel.visible = false
	_prompt_tick += delta
	if _prompt_tick < 0.12:
		return
	_prompt_tick = 0.0
	var vp := get_viewport()
	if vp == null:
		return
	var cam := vp.get_camera_3d()
	if cam == null:
		return
	var near := find_nearest_sign(cam.global_position, -cam.global_transform.basis.z, 5.4)
	if near.is_empty():
		if _prompt_panel != null:
			_prompt_panel.visible = false
		return
	_ensure_hud()
	_prompt_label.text = "[E] Read sign — %s" % str(near.get("trade_title", "Shop Sign"))
	_prompt_panel.visible = true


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


static func ward_name_at(x: float, z: float) -> String:
	var zz := z - 404.0
	if zz < -372.0:
		return "Lake Gate Harbour Ward"
	if zz < -258.0:
		return "West Saffron Bazaar" if x < 0.0 else "East Carpet & Copper Bazaar"
	if absf(x) < 420.0 and zz < -180.0:
		return "Char-Bagh Terrace Ward"
	if absf(x) < 240.0 and zz < 0.0:
		return "Golden Way Shelf Ward"
	if zz > 246.0:
		return "Upper Chancery & Citadel Back-Grid"
	return "West Amphitheatre Slopes" if x < 0.0 else "East Alph Terrace Ward"


## Builds all projecting shop signs, 3D guild emblems, sidewalk trade props, and the `[E]`-readable sign registry!
static func build(parent: Node3D, plans: Array) -> Node3D:
	var reg: Node3D = (load("res://royal_xanadu/rx_shop_signs.gd") as Script).new()
	reg.name = "RxShopSigns"
	parent.add_child(reg)
	reg._populate(plans)
	return reg


func _populate(plans: Array) -> void:
	_ensure_shared_sign_meshes()
	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_iron: Material = hlp.call("_make_library_world_pbr", {"fam": "metal.bronze.cast", "tile": 1.2, "tint": Vector3(0.18, 0.19, 0.21), "grey": true, "ns": 0.95, "macro": 0.05, "metal": 0.80}) as Material if hlp != null else pal.get("slate_wall") as Material
	var mat_brass: Material = pal.get("gold_trim") as Material
	var mat_wood: Material = pal.get("carved_wood") as Material
	var mat_teal: Material = pal.get("teal_tile") as Material
	var mat_silk: Material = pal.get("crimson_carpet") as Material
	var mat_silver := StandardMaterial3D.new()
	mat_silver.albedo_color = Color(0.74, 0.80, 0.86)
	mat_silver.metallic = 0.72
	mat_silver.roughness = 0.28
	var mat_bread := StandardMaterial3D.new()
	mat_bread.albedo_color = Color(0.84, 0.58, 0.22)
	mat_bread.roughness = 0.65
	var mat_lantern_glow := StandardMaterial3D.new()
	mat_lantern_glow.albedo_color = Color(1.0, 0.76, 0.34)
	mat_lantern_glow.emission_enabled = true
	mat_lantern_glow.emission = Color(1.0, 0.68, 0.24)
	mat_lantern_glow.emission_energy_multiplier = 1.65

	var emblem_mats := {
		"scales": mat_brass,
		"silk": mat_silk,
		"bullion": mat_brass,
		"codex": mat_brass,
		"bread": mat_bread,
		"fish": mat_silver,
		"alembic": mat_brass,
		"amphora": mat_teal,
		"anvil": mat_iron,
		"skeins": mat_silk,
		"goblet": mat_lantern_glow,
		"samovar": mat_brass,
		"inn_wheel": mat_lantern_glow,
	}

	var bracket_xfs: Array = []
	var emblem_xfs := {}         # emblem_id -> Array[Transform3D]
	var plaque_groups := {}      # profile_key -> {mat, xfs: Array[Transform3D]}
	var street_records: Array = []
	var sign_col_pairs: Array = []
	var plaque_shape := BoxShape3D.new()
	plaque_shape.size = Vector3(0.10, 0.56, 0.96)

	for p_v: Variant in plans:
		var P: Dictionary = p_v
		if not bool(P.get("commercial", false)):
			continue
		var sa: Dictionary = P.get("sign_anchor", {})
		if sa.is_empty():
			continue
		var cls: Dictionary = P.get("cls", {})
		var role := str(P.get("role", "shop"))
		var prof_key := str(cls.get("specialty", "spice_tea_factor"))
		if role == "workshop":
			prof_key = str(cls.get("craft", "smithy_forge"))
		elif role == "tavern":
			prof_key = str(cls.get("archetype", "neighbourhood_tavern"))
		if not TRADE_PROFILES.has(prof_key):
			prof_key = "spice_tea_factor"

		var prof: Array = TRADE_PROFILES[prof_key]
		var emb_id := str(prof[0])
		var bg_col: Color = prof[1]
		var trade_title := str(prof[2])
		var motto := str(prof[3])
		var s_props: Array = prof[4]

		var id := str(P["id"])
		var h_idx := _hash_u32(id + "|hname")
		var adj: String = HOUSE_NAMES_A[h_idx % HOUSE_NAMES_A.size()]
		var nouns: Array = HOUSE_NAMES_B.get(emb_id, ["House"])
		var noun: String = str(nouns[(h_idx / 23) % nouns.size()])
		var shop_name := "%s %s" % [adj, noun]
		var hours_str := "Open All Hours · Lamps Lit till Dawn" if role == "tavern" else "Open Dawn to Dusk · Licensed Guild Member"
		var ward_nm := ward_name_at(float(P["x"]), float(P["z"]))
		if P.get("lot") is Dictionary:
			(P["lot"] as Dictionary)["name"] = "« %s » — %s" % [shop_name, trade_title]

		var anchor_local: Vector3 = sa["pos"]
		var yaw := float(sa["yaw"])
		# Sign blade projects outward along local +z (streetward), perpendicular to facade so pedestrians walking down the street read both faces!
		var s_xf := Transform3D(Basis(Vector3.UP, yaw), anchor_local)
		bracket_xfs.append(s_xf)
		(emblem_xfs.get_or_add(emb_id, []) as Array).append(s_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, -0.44, 0.56)))

		# Cache ~29 canonical Krator script materials (1 per trade specialty, zero stall!)
		if not plaque_groups.has(prof_key):
			var pmat := KScriptPlaques.order_sign_mat(trade_title, prof_key, bg_col)
			plaque_groups[prof_key] = {"mat": pmat, "xfs": []}
		(plaque_groups[prof_key]["xfs"] as Array).append(s_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, -0.02, 0.56)))
		sign_col_pairs.append([plaque_shape, s_xf * Transform3D(Basis.IDENTITY, Vector3(0.0, -0.10, 0.56))])

		# Place 2 sidewalk trade display props flanking the open doorway under the awning!
		var fc: Vector3 = sa["front_center"]
		var f_turn := Basis(Vector3.UP, yaw)
		var door_hw := float(sa.get("door_w", 2.0)) * 0.5
		var span_hw := float(sa.get("span_w", 6.0)) * 0.5
		for si in range(mini(2, s_props.size())):
			var side_s := -1.0 if si == 0 else 1.0
			var lat_off := side_s * clampf(door_hw + 0.95, 1.45, maxf(1.6, span_hw - 0.55))
			var prop_p := fc + f_turn * Vector3(lat_off, 0.0, 0.15)
			street_records.append({
				"key": str(s_props[si]),
				"x": prop_p.x,
				"y": prop_p.y,
				"z": prop_p.z,
				"ry": yaw + (0.12 if si == 0 else -0.12),
				"room": "street_front",
				"use": "display",
			})

		var sign_idx := signs.size()
		var rec := {
			"idx": sign_idx,
			"lot_id": id,
			"shop_name": shop_name,
			"trade_title": trade_title,
			"specialty_key": prof_key,
			"role": role,
			"ward": ward_nm,
			"hours": hours_str,
			"motto": motto,
			"local_pos": anchor_local + Basis(Vector3.UP, yaw) * Vector3(0.0, -0.12, 0.56),
			"front_pos": fc,
			"yaw": yaw,
		}
		signs.append(rec)
		var gk := Vector2i(floori(rec["local_pos"].x / SIGN_CELL_M), floori(rec["local_pos"].z / SIGN_CELL_M))
		(_grid.get_or_add(gk, []) as Array).append(sign_idx)

	# 1. Wrought-iron brackets MultiMeshes (spatially cell-chunked so Godot 4's AABB-center visibility_range_end never culls distant wards!)
	if not bracket_xfs.is_empty():
		_add_chunked_mm_nodes(self, "SignBrackets", _bracket_mesh, mat_iron, bracket_xfs, SIGN_VIS_M)

	# 2. Canonical Krator Script Signboards MultiMeshes (grouped by trade material & spatial cell)
	for pk: String in plaque_groups.keys():
		var pg: Dictionary = plaque_groups[pk]
		var pxfs: Array = pg["xfs"]
		if pxfs.is_empty():
			continue
		_add_chunked_mm_nodes(self, "SignPlaques_" + pk, _plaque_box_mesh, pg["mat"] as Material, pxfs, SIGN_VIS_M)
		# Slim wooden frame around each plaque
		_add_chunked_mm_nodes(self, "SignFrames_" + pk, _emblem_meshes["frame"] as ArrayMesh, mat_wood, pxfs, SIGN_VIS_M)

	# 3. 3D Sculpted Guild Emblems MultiMeshes (grouped by emblem & spatial cell)
	for ek: String in emblem_xfs.keys():
		var exfs: Array = emblem_xfs[ek]
		var emesh: ArrayMesh = _emblem_meshes.get(ek)
		if exfs.is_empty() or emesh == null:
			continue
		_add_chunked_mm_nodes(self, "SignEmblems_" + ek, emesh, emblem_mats.get(ek, mat_brass) as Material, exfs, SIGN_VIS_M)

	# 4. Sidewalk Trade Props (`catalog-props.glb`)
	if not street_records.is_empty():
		var furn := XaFurnish.new()
		furn.draw(self, street_records, "RxStreetShopDressing", true, PROP_VIS_M)

	# 5. Clickable Sign Colliders for `KratorWorldInspector`
	if not sign_col_pairs.is_empty():
		var sb: StaticBody3D = XaShapeBody.new()
		sb.name = "RxSignColliders"
		for pr: Array in sign_col_pairs:
			sb.call("queue_shape", pr[0], pr[1])
		sb.set_meta("rx_sign_registry", self)
		add_child(sb)


const SIGN_MM_CELL_M := 128.0


static func _add_chunked_mm_nodes(parent: Node3D, base_nm: String, mesh: Mesh, mat: Material, xfs: Array, vis_end: float) -> void:
	var by_cell := {}
	for xf_v: Variant in xfs:
		var xf: Transform3D = xf_v
		var ck := Vector2i(floori(xf.origin.x / SIGN_MM_CELL_M), floori(xf.origin.z / SIGN_MM_CELL_M))
		(by_cell.get_or_add(ck, []) as Array).append(xf)
	var eff_vis := (vis_end + SIGN_MM_CELL_M * 0.90) if vis_end > 0.0 else 0.0
	for ck: Vector2i in by_cell.keys():
		var cell_xfs: Array = by_cell[ck]
		parent.add_child(_make_mm_node("%s_%d_%d" % [base_nm, ck.x, ck.y], mesh, mat, cell_xfs, eff_vis))


static func _make_mm_node(nm: String, mesh: Mesh, mat: Material, xfs: Array, vis_end: float) -> MultiMeshInstance3D:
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
	mi.visibility_range_end_margin = 8.0
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return mi


# ------------------------------------------------------------------------------------------------- 2. `[E]` Sign Query & Reading Card UI
func find_nearest_sign(eye_world: Vector3, fwd_world: Vector3, max_dist := READ_MAX_DIST) -> Dictionary:
	if signs.is_empty() or not is_inside_tree():
		return {}
	var inv := global_transform.affine_inverse()
	var eye_loc := inv * eye_world
	var fwd_loc := (inv.basis * fwd_world).normalized() if fwd_world.length_squared() > 0.01 else Vector3.ZERO
	var gx := floori(eye_loc.x / SIGN_CELL_M)
	var gz := floori(eye_loc.z / SIGN_CELL_M)

	var best_idx := -1
	var best_score := 1e9

	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var bucket: Array = _grid.get(Vector2i(gx + dx, gz + dz), [])
			for idx_v: Variant in bucket:
				var idx := int(idx_v)
				var s: Dictionary = signs[idx]
				var sp: Vector3 = s["local_pos"]
				var fp: Vector3 = s["front_pos"]
				# Measure distance to either the hanging sign or the shopfront entrance threshold below it!
				var d_sign := eye_loc.distance_to(sp)
				var d_front := Vector2(eye_loc.x - fp.x, eye_loc.z - fp.z).length() + absf(eye_loc.y - (fp.y + 1.5)) * 0.65
				var dist := minf(d_sign, d_front)
				if dist > max_dist:
					continue
				var score := dist
				if fwd_loc.length_squared() > 0.01:
					var to_s := (sp - eye_loc).normalized()
					var to_f := ((fp + Vector3(0.0, 1.4, 0.0)) - eye_loc).normalized()
					var dot_best := maxf(fwd_loc.dot(to_s), fwd_loc.dot(to_f))
					if dot_best < 0.15 and dist > 2.6:
						continue
					score = dist * (1.35 - 0.55 * clampf(dot_best, -1.0, 1.0))
				if score < best_score:
					best_score = score
					best_idx = idx

	if best_idx < 0:
		return {}
	var out: Dictionary = (signs[best_idx] as Dictionary).duplicate()
	out["world_pos"] = global_transform * (out["local_pos"] as Vector3)
	out["dist"] = best_score
	return out


func try_read_nearest(eye_world: Vector3, fwd_world: Vector3, max_dist := READ_MAX_DIST) -> Dictionary:
	var hit := find_nearest_sign(eye_world, fwd_world, max_dist)
	if hit.is_empty():
		return {}
	show_sign_card(hit)
	return hit


func show_sign_card(hit: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_ensure_hud()
	_card_title.text = "« %s »" % str(hit.get("shop_name", "Shop"))
	_card_sub.text = "%s  ·  %s" % [str(hit.get("trade_title", "")), str(hit.get("ward", ""))]
	_card_body.text = "“%s”\n%s" % [str(hit.get("motto", "")), str(hit.get("hours", ""))]
	_card_panel.visible = true
	_card_timer = 5.5


func _ensure_hud() -> void:
	if _hud_layer != null:
		return
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "RxSignHud"
	_hud_layer.layer = 18
	add_child(_hud_layer)

	# Bottom-center subtle [E] prompt pill
	_prompt_panel = PanelContainer.new()
	_prompt_panel.anchors_preset = Control.PRESET_CENTER_BOTTOM
	_prompt_panel.anchor_left = 0.5
	_prompt_panel.anchor_right = 0.5
	_prompt_panel.anchor_top = 1.0
	_prompt_panel.anchor_bottom = 1.0
	_prompt_panel.offset_left = -190.0
	_prompt_panel.offset_right = 190.0
	_prompt_panel.offset_top = -78.0
	_prompt_panel.offset_bottom = -44.0
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.visible = false
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.10, 0.08, 0.07, 0.84)
	ps.border_color = Color(0.84, 0.68, 0.28, 0.85)
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(6)
	ps.content_margin_left = 14
	ps.content_margin_right = 14
	ps.content_margin_top = 6
	ps.content_margin_bottom = 6
	_prompt_panel.add_theme_stylebox_override("panel", ps)
	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_color_override("font_color", Color(0.95, 0.88, 0.70))
	_prompt_label.add_theme_font_size_override("font_size", 14)
	_prompt_panel.add_child(_prompt_label)
	_hud_layer.add_child(_prompt_panel)

	# Upper-center Carved Lacquer & Gilt Sign Reading Card
	_card_panel = PanelContainer.new()
	_card_panel.anchor_left = 0.5
	_card_panel.anchor_right = 0.5
	_card_panel.anchor_top = 0.12
	_card_panel.anchor_bottom = 0.12
	_card_panel.offset_left = -260.0
	_card_panel.offset_right = 260.0
	_card_panel.offset_top = 0.0
	_card_panel.offset_bottom = 116.0
	_card_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_panel.visible = false
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.12, 0.09, 0.08, 0.93)
	cs.border_color = Color(0.86, 0.70, 0.28, 0.95)
	cs.set_border_width_all(2)
	cs.set_corner_radius_all(8)
	cs.content_margin_left = 18
	cs.content_margin_right = 18
	cs.content_margin_top = 12
	cs.content_margin_bottom = 12
	_card_panel.add_theme_stylebox_override("panel", cs)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	_card_title = Label.new()
	_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_title.add_theme_color_override("font_color", Color(0.96, 0.82, 0.38))
	_card_title.add_theme_font_size_override("font_size", 18)
	vb.add_child(_card_title)

	_card_sub = Label.new()
	_card_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_sub.add_theme_color_override("font_color", Color(0.56, 0.86, 0.84))
	_card_sub.add_theme_font_size_override("font_size", 13)
	vb.add_child(_card_sub)

	_card_body = Label.new()
	_card_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_body.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	_card_body.add_theme_font_size_override("font_size", 13)
	vb.add_child(_card_body)

	_card_panel.add_child(vb)
	_hud_layer.add_child(_card_panel)


static func try_read_any_in_tree(tree: SceneTree, eye_world: Vector3, fwd_world: Vector3) -> Dictionary:
	if tree == null:
		return {}
	var best_reg: Node = null
	var best_hit := {}
	var best_d := 1e9
	for n: Node in tree.get_nodes_in_group("krator_readable_signs"):
		if n == null or not is_instance_valid(n) or not n.has_method("find_nearest_sign"):
			continue
		var h: Dictionary = n.call("find_nearest_sign", eye_world, fwd_world, READ_MAX_DIST)
		if not h.is_empty() and float(h.get("dist", 99.0)) < best_d:
			best_d = float(h.get("dist", 99.0))
			best_hit = h
			best_reg = n
	if best_reg == null:
		return {}
	best_reg.call("show_sign_card", best_hit)
	return best_hit


# ------------------------------------------------------------------------------------------------- 3. Procedural Sign Bracket, Plaque & 13 Distinct 3D Guild Emblems
static func _ensure_shared_sign_meshes() -> void:
	_mesh_mutex.lock()
	if _bracket_mesh != null:
		_mesh_mutex.unlock()
		return

	# 1. Wrought-iron projecting scroll arm + hanging chains (projects along +z from wall z=0..1.05m)
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st_b, -0.04, -0.28, -0.02, 0.04, 0.36, 0.03)      # wall escutcheon plate
	_box(st_b, -0.022, 0.24, 0.02, 0.022, 0.285, 1.06)     # main horizontal iron bar
	_box(st_b, -0.018, 0.02, 0.02, 0.018, 0.25, 0.42)      # diagonal brace strut
	_box(st_b, -0.035, 0.22, 1.04, 0.035, 0.32, 1.10)      # spear-tip finial
	for cz: float in [0.24, 0.88]:
		_box(st_b, -0.012, 0.17, cz - 0.012, 0.012, 0.25, cz + 0.012)   # upper hanging links
		_box(st_b, -0.012, -0.34, cz - 0.012, 0.012, -0.21, cz + 0.012) # lower emblem links
	st_b.generate_normals()
	_bracket_mesh = st_b.commit()

	# 2. Double-sided UV-mapped Signboard Plaque (-x and +x faces both map 0..1 upright so canonical script reads cleanly from both street directions!)
	var st_p := SurfaceTool.new()
	st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := 0.022
	var hh := 0.19
	var hl := 0.40
	# +X face (looking from right side of street: z runs +hl -> -hl)
	_uv_quad(st_p, Vector3(hw, -hh, hl), Vector3(hw, -hh, -hl), Vector3(hw, hh, -hl), Vector3(hw, hh, hl))
	# -X face (looking from left side of street: z runs -hl -> +hl)
	_uv_quad(st_p, Vector3(-hw, -hh, -hl), Vector3(-hw, -hh, hl), Vector3(-hw, hh, hl), Vector3(-hw, hh, -hl))
	st_p.generate_normals()
	_plaque_box_mesh = st_p.commit()

	# Wooden carved frame around plaque
	var st_f := SurfaceTool.new()
	st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st_f, -0.030, hh, -hl - 0.035, 0.030, hh + 0.035, hl + 0.035)
	_box(st_f, -0.030, -hh - 0.035, -hl - 0.035, 0.030, -hh, hl + 0.035)
	_box(st_f, -0.030, -hh, -hl - 0.035, 0.030, hh, -hl)
	_box(st_f, -0.030, -hh, hl, 0.030, hh, hl + 0.035)
	st_f.generate_normals()
	_emblem_meshes["frame"] = st_f.commit()

	# 3. Build all 13 unmistakable 3D sculpted Guild Trade Emblems (centered at origin, ~0.42 m across)
	_emblem_meshes["scales"] = _build_emblem_scales()
	_emblem_meshes["silk"] = _build_emblem_silk()
	_emblem_meshes["bullion"] = _build_emblem_bullion()
	_emblem_meshes["codex"] = _build_emblem_codex()
	_emblem_meshes["bread"] = _build_emblem_bread()
	_emblem_meshes["fish"] = _build_emblem_fish()
	_emblem_meshes["alembic"] = _build_emblem_alembic()
	_emblem_meshes["amphora"] = _build_emblem_amphora()
	_emblem_meshes["anvil"] = _build_emblem_anvil()
	_emblem_meshes["skeins"] = _build_emblem_skeins()
	_emblem_meshes["goblet"] = _build_emblem_goblet()
	_emblem_meshes["samovar"] = _build_emblem_samovar()
	_emblem_meshes["inn_wheel"] = _build_emblem_inn_wheel()
	_mesh_mutex.unlock()


static func _uv_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	var pts := [a, b, c, d]
	for idx: int in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])


static func _box(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void:
	var corners := [
		[Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1)],
		[Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0)],
		[Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0)],
		[Vector3(x0, y0, z1), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1)],
		[Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0)],
		[Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x1, y1, z1)],
	]
	for q: Array in corners:
		_uv_quad(st, q[0], q[1], q[2], q[3])


static func _cyl(st: SurfaceTool, c: Vector3, r0: float, r1: float, h: float, segs := 10) -> void:
	var y0 := c.y - h * 0.5
	var y1 := c.y + h * 0.5
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var p00 := Vector3(c.x + cos(a0) * r0, y0, c.z + sin(a0) * r0)
		var p10 := Vector3(c.x + cos(a1) * r0, y0, c.z + sin(a1) * r0)
		var p11 := Vector3(c.x + cos(a1) * r1, y1, c.z + sin(a1) * r1)
		var p01 := Vector3(c.x + cos(a0) * r1, y1, c.z + sin(a0) * r1)
		_uv_quad(st, p00, p10, p11, p01)


static func _build_emblem_scales() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.015, -0.02, -0.24, 0.015, 0.02, 0.24)   # balance beam
	_box(st, -0.018, -0.04, -0.02, 0.018, 0.14, 0.02)   # center pointer
	for sz: float in [-0.21, 0.21]:
		_box(st, -0.008, -0.18, sz - 0.008, 0.008, 0.0, sz + 0.008)
		_cyl(st, Vector3(0.0, -0.19, sz), 0.08, 0.11, 0.045, 10)
	st.generate_normals()
	return st.commit()


static func _build_emblem_silk() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.04, 0.04, -0.24, 0.04, 0.11, 0.24)       # rolled silk bolt
	_box(st, -0.03, -0.24, -0.18, 0.03, 0.06, 0.02)      # hanging brocade banner 1
	_box(st, -0.03, -0.18, 0.04, 0.03, 0.06, 0.20)       # hanging brocade banner 2
	st.generate_normals()
	return st.commit()


static func _build_emblem_bullion() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for offset: Vector3 in [Vector3(0, 0.03, 0), Vector3(0, -0.12, -0.11), Vector3(0, -0.12, 0.11)]:
		_cyl(st, offset, 0.095, 0.095, 0.05, 12)
	st.generate_normals()
	return st.commit()


static func _build_emblem_codex() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.05, -0.16, -0.22, 0.05, 0.10, -0.01)    # left open page
	_box(st, -0.05, -0.16, 0.01, 0.05, 0.10, 0.22)      # right open page
	_cyl(st, Vector3(0.0, -0.22, 0.0), 0.035, 0.035, 0.34, 10)
	st.generate_normals()
	return st.commit()


static func _build_emblem_bread() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.08, 0.0), 0.16, 0.12, 0.12, 12)
	_cyl(st, Vector3(0.0, 0.0, 0.0), 0.12, 0.05, 0.06, 12)
	_box(st, -0.015, -0.13, -0.28, 0.015, -0.10, 0.22)  # baker's peel paddle
	st.generate_normals()
	return st.commit()


static func _build_emblem_fish() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.04, -0.09, -0.18, 0.04, 0.05, 0.12)     # trout body
	_box(st, -0.025, -0.06, -0.25, 0.025, 0.02, -0.18)  # snout
	_box(st, -0.015, -0.13, 0.12, 0.015, 0.09, 0.25)    # forked tail fin
	st.generate_normals()
	return st.commit()


static func _build_emblem_alembic() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.14, -0.04), 0.13, 0.15, 0.16, 12)
	_cyl(st, Vector3(0.0, -0.01, -0.04), 0.14, 0.045, 0.12, 12)
	_box(st, -0.02, 0.02, -0.04, 0.02, 0.06, 0.19)      # swan neck spout
	_box(st, -0.02, -0.14, 0.16, 0.02, 0.03, 0.20)
	st.generate_normals()
	return st.commit()


static func _build_emblem_amphora() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.18, 0.0), 0.06, 0.15, 0.16, 12)
	_cyl(st, Vector3(0.0, -0.04, 0.0), 0.15, 0.06, 0.14, 12)
	_cyl(st, Vector3(0.0, 0.06, 0.0), 0.055, 0.085, 0.08, 12)
	_box(st, -0.02, -0.08, -0.18, 0.02, 0.06, 0.18)     # twin handles
	st.generate_normals()
	return st.commit()


static func _build_emblem_anvil() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.08, -0.20, -0.14, 0.08, -0.13, 0.14)    # anvil foot
	_box(st, -0.05, -0.13, -0.10, 0.05, -0.04, 0.10)    # waist
	_box(st, -0.08, -0.04, -0.16, 0.08, 0.04, 0.14)     # face
	_box(st, -0.04, -0.02, 0.14, 0.04, 0.03, 0.27)      # horn
	st.generate_normals()
	return st.commit()


static func _build_emblem_skeins() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, -0.02, 0.04, -0.24, 0.02, 0.08, 0.24)
	for sz: float in [-0.16, 0.0, 0.16]:
		_cyl(st, Vector3(0.0, -0.10, sz), 0.048, 0.055, 0.24, 8)
	st.generate_normals()
	return st.commit()


static func _build_emblem_goblet() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.21, 0.0), 0.09, 0.03, 0.05, 10)
	_cyl(st, Vector3(0.0, -0.13, 0.0), 0.028, 0.032, 0.11, 10)
	_cyl(st, Vector3(0.0, -0.01, 0.0), 0.05, 0.13, 0.15, 12)
	st.generate_normals()
	return st.commit()


static func _build_emblem_samovar() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.20, 0.0), 0.09, 0.06, 0.06, 10)
	_cyl(st, Vector3(0.0, -0.08, 0.0), 0.14, 0.12, 0.18, 12)
	_cyl(st, Vector3(0.0, 0.05, 0.0), 0.06, 0.08, 0.09, 10)
	_box(st, -0.02, -0.12, -0.21, 0.02, 0.0, 0.21)      # spout & handle
	st.generate_normals()
	return st.commit()


static func _build_emblem_inn_wheel() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cyl(st, Vector3(0.0, -0.10, 0.0), 0.16, 0.16, 0.05, 12)
	_box(st, -0.035, -0.28, -0.02, 0.035, 0.08, 0.02)
	_box(st, -0.035, -0.12, -0.18, 0.035, -0.08, 0.18)
	st.generate_normals()
	return st.commit()
