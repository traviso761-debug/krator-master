extends RefCounted
## Skywatch's works on the shared registry (krator/sim/registry.json, KTownLines; RECONCILE.md "Skywatch on the
## registry"): plain data. No works states a rate, input or output of its own; each place names the registry recipes it
## runs, its posts, its station kind and its power, gated by Jimjam (`jimjam`).

const POLITY := "jimjam"

const NAMES := {
	"grain": "frostoat",
	"herbs": "goldroot",
	"tea-leaf": "ivanchai",
	"tea": "tea_leaves",
	"fruit": "apricot",
	"charcoal": "charcoal_fuel",
	"pitch-tar": "birch_tar",
	"bread": "flatbread",
	"chai": "spiced_chai",
	"arrack": "spirits",
	"medicine": "poultice",
	"cotton": "cotton_bale",
	"wool": "qiviut_wool",
	"scrap": "ancient_salvage",
	"bronze": "bronze_ingots",
	"tools": "fine_tools",
	"instruments": "brass_optics",
	"palm-folio": "palm_paper",
	"lens-blanks": "lens_blanks",
	"precision-parts": "precision_parts",
}

const LINES := {
	"sw_summit_observatory": [["almanacs_folio", 11, "print_press", "hand"]],
	"sw_orrery_rotunda": [["almanacs_observatory", 7, "scribe_desk", "hand"]],
	"sw_ephemeris_library": [["almanacs_folio", 15, "print_press", "hand"]],
	"sw_mesa_almanac_depository": [["almanacs_folio", 5, "print_press", "hand"]],
	"sw_almanac_print_shop": [["almanacs_folio", 3, "print_press", "hand"]],
	"sw_hillside_artisan_ateliers": [["optics_fitted", 5, "goldsmith_bench", "hand"]],
	"sw_mesa_optics_cellar": [["brass_optics_cast", 6, "goldsmith_bench", "hand"]],
	"sw_optics_smithy": [["brass_optics_cast", 10, "goldsmith_bench", "hand"]],
	"sw_shop_jeweler": [["optics_fitted", 6, "goldsmith_bench", "hand"]],
	"sw_apothecary": [["tar_poultice", 6, "herb_bench", "hand"]],
	"sw_shop_textiles": [["cotton_cloth", 8, "loom", "hand"]],
	"sw_shop_food": [["tandoor_bread", 9, "kitchen", "hand"]],
	"sw_shop_weapons": [["tools_reforged", 6, "reforge_hearth", "hand"]],
	"sw_shop_armor": [["felt", 6, "felt_press", "hand", {"felt": "cloth"}]],
	"sw_pilgrim_inn": [["tandoor_bread", 5, "kitchen", "hand"], ["samovar_chai", 3, "chai_kitchen", "hand"]],
	"sw_north_teamster_serai": [["tandoor_bread", 4, "kitchen", "hand"], ["samovar_chai", 3, "chai_kitchen", "hand"]],
	"sw_chai_tavern": [["samovar_chai", 7, "chai_kitchen", "hand"]],
	"sw_rivet_yak_tavern": [["pass_arrack", 7, "pot_still", "hand"]],
	"sw_south_wayfarer_inn": [["tandoor_bread", 4, "kitchen", "hand"], ["samovar_chai", 3, "chai_kitchen", "hand"]],
	"sw_kraal_wheelwright": [["bronze_tools", 5, "forge", "hand"]],
	"sw_nw_cedar_camp": [["charcoal_wood", 9, "charcoal_kiln", "hand"], ["birch_tar_wood", 2, "charcoal_kiln", "hand"]],
	"sw_town_windmill": [["flour", 5, "grain_mill", "wind"]],
	"sw_west_windmill": [["flour", 5, "grain_mill", "wind"]],
	"sw_south_windmill": [["flour", 5, "grain_mill", "wind"]],
	"sw_orchard_west": [["orchard", 6, "field", "hand"]],
	"sw_orchard_east": [["orchard", 6, "field", "hand"]],
	"sw_field_w1": [["grain_field", 5, "field", "hand"]],
	"sw_field_w2": [["herbs", 5, "field", "hand"]],
	"sw_field_w3": [["potato_field", 5, "field", "hand"]],
	"sw_field_w4": [["grain_field", 5, "field", "hand"]],
	"sw_field_w5": [["herbs", 5, "field", "hand"]],
	"sw_field_w6": [["potato_field", 5, "field", "hand"]],
	"sw_field_w7": [["tea_field", 5, "field", "hand"]],
	"sw_field_e1": [["grain_field", 5, "field", "hand"]],
	"sw_field_e2": [["potato_field", 5, "field", "hand"]],
	"sw_field_e3": [["grain_field", 5, "field", "hand"]],
	"sw_field_e4": [["herbs", 5, "field", "hand"]],
	"sw_field_e5": [["potato_field", 5, "field", "hand"]],
	"sw_field_e6": [["tea_field", 5, "field", "hand"]],
	"sw_field_e7": [["grain_field", 5, "field", "hand"]],
	"sw_field_s1": [["grain_field", 5, "field", "hand"]],
	"sw_field_s2": [["herbs", 5, "field", "hand"]],
	"sw_field_s3": [["grain_field", 5, "field", "hand"]],
	"sw_field_s4": [["potato_field", 5, "field", "hand"]],
	"sw_field_s5": [["grain_field", 5, "field", "hand"]],
}


static func specs_for(pid: String) -> Array:
	return LINES.get(pid, [])
