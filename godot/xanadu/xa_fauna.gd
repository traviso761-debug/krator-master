extends RefCounted
## COMPLETE XANADU FAUNA ROSTER, ECOLOGY CATALOG & 1K-PBR ARTICULATED RIG LIBRARY (`godot/xanadu/xa_fauna.gd`).
##
## Bridges both:
##   1. `res://biome_testbed.tscn` (`godot/xanadu/xa_station_look.gd` across all 6 Xanadu stations:
##      `steppe`, `floor`, `cloud`, `descent`, `ranges`, `gills`), and
##   2. `res://xanadu_open.tscn` / Milestone X7 Session 08 (`godot/xanadu/xa_fauna_world.gd` floating-origin
##      64 m sphere-cell ring streamer, `xs_danger.gd` / `xs_encounters.gd` predator danger hooks, and
##      Sim-Master food-web & harvest ledger).
##
## Covers all 23 Xanadu terrestrial, arboreal, avian, aquatic, domestic, and native 6-limbed hexapod species:
##   A. Canonical `kits/fauna` East Rift Highlands / Xanadu Signature Set (`BIOME-FAUNA-PLAN.md` Wave 1):
##      - `yak`              : Shaggy Xanadu Yak (uses `KratorCaravanSpawner` rig when non-LFS + 1K-PBR articulated rig)
##      - `plateau_kiang`    : Chestnut Plateau Kiang (wild plateau equid, dark dorsal stripe & cream belly)
##      - `cloud_leopard`    : Xanadu Cloud Leopard (cloud-blotched crag ambush felid with 1.1 m balance tail)
##      - `bone_eater`       : Bearded Bone-Eater / Lammergeier (2.5 m cliff raptor, sky-burial & thermal soarer)
##      - `ice_lake_char`    : Red-Bellied Ice-Lake Char (1.1 m spotted cold-water lake & glacier-stream fish)
##   B. Canonical `FA_WD_LAKE` Deep-Lake & River Guild (`krator-fauna-wild.js`):
##      - `lake_plesiosaur`  : Xanadu Lake Plesiosaur (5.2 m 4-flippered deep-lake legend, 1 per deep basin)
##      - `lake_sturgeon`    : Armoured Lake Sturgeon (3.0 m scute-plated bottom cruiser; lakeshore roe delicacy)
##      - `giant_pike`       : Giant Reed-Pike (1.9 m olive-spotted reed-margin ambush fish)
##      - `lake_diver`       : Crested Lake Diver (chestnut-and-pearl diving waterbird)
##   C. Canonical Native 6-Limbed Highland Hexapods (`krator-fauna-wild.js`):
##      - `frost_trunker`    : Woolly Frost Trunker (yak-coated 6-limbed cushion/lichen browser with flexible trunk)
##      - `gapebill`         : Highland Gapebill (800 kg shaggy boulder ambusher on centaur gait; splitting blue toothed beak)
##      - `clubback`         : Dry-Margin Clubback (4.5 t 6-limbed browser with spade snout & 4 dorsal display clubs)
##   D. Canonical Highland Domestic & Pasture Stock (`FA_WD_DH`):
##      - `alpaca`           : Plateau Fleece Alpaca (woolly cream/fawn camelid)
##      - `reindeer`         : Highland Antlered Reindeer (palmate-antlered cold-highland herded deer)
##   E. New Vale, Palace-Garden, Canopy & Lotus-Pool Species (Filling Xanadu's Iconic Absences):
##      - `imperial_peafowl` : Xanadu Imperial Peafowl (sapphire neck, 11-plume 3D-ocelli display fan train)
##      - `lotus_koi_carp`   : Imperial Brocade & Lotus Carp (`kohaku`, `yamabuki`, `jade_sanke` schooling pool carp)
##      - `cloud_gibbon`     : Silken Cloud-Gibbon (cream-browed golden/charcoal canopy ape on elevated boughs)
##      - `mandarin_teal`    : Jade-Winged Mandarin Duck (jewel-plumaged waterfowl with twin amber sail-vanes)
##   F. Shared Peaceful Oidong / High-Rift Guild (Delegated to `OhSereneFauna`, zero duplication):
##      - `shangri_crane`, `red_panda`, `cloud_musk_deer`, `eared_pheasant`, `golden_takin`

const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")

const DELEGATED_SERENE := ["shangri_crane", "red_panda", "cloud_musk_deer", "eared_pheasant", "golden_takin"]

## Canonical [G data]-compatible species catalog for open-world streaming, food-web simulation & `KCombatBestiary`.
const SPECIES_CATALOG: Dictionary = {
	"yak": {
		"name": "Xanadu Yak", "kit_key": "yak", "role": "grazer", "domestic": true,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-600.0, 5400.0], "max_slope_deg": 30.0, "herd": [4, 14], "mass_kg": 480.0,
		"bestiary_family": "grazer", "box": [1.25, 1.44, 2.70],
		"yields": {"meat": 160.0, "milk": 1.6, "hide": 3.6, "wool": 0.6, "hair": 1.5},
		"stations": ["steppe", "ranges"],
		"notes": "Shaggy dark-brown and dun beast of the Vale farms, pastures, and high passes; gives rich butter-tea milk, shawl down, and draught power.",
	},
	"plateau_kiang": {
		"name": "Plateau Kiang", "kit_key": "plateau-kiang", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [400.0, 5600.0], "max_slope_deg": 25.0, "herd": [5, 18], "mass_kg": 350.0,
		"bestiary_family": "equid", "box": [0.75, 1.58, 2.35],
		"yields": {"meat": 150.0, "hide": 2.0},
		"stations": ["steppe", "ranges"],
		"notes": "Wild chestnut plateau ass with dark dorsal stripe and white belly; gallops in the thin upland air in mare-led bands.",
	},
	"cloud_leopard": {
		"name": "Xanadu Cloud Leopard", "kit_key": "cloud-leopard", "role": "predator", "domestic": false,
		"diet": "carnivore", "habitat": "crag", "activity": "crepuscular",
		"elev_m": [600.0, 5800.0], "max_slope_deg": 44.0, "herd": [1, 2], "mass_kg": 60.0,
		"bestiary_family": "cat", "box": [0.46, 0.96, 2.45],
		"prey": ["plateau_kiang", "cloud_musk_deer", "golden_takin", "alpaca", "reindeer"],
		"yields": {"meat": 22.0, "hide": 1.2},
		"stations": ["cloud", "ranges", "descent"],
		"notes": "Pale cloud-blotched ambush hunter of the Xanadu crags and cloud-forest ledges, stalking kiang foals and cliff ungulates from above.",
	},
	"bone_eater": {
		"name": "Bearded Bone-Eater", "kit_key": "bone-eater", "role": "flyer", "domestic": false,
		"diet": "carnivore", "habitat": "sky", "activity": "diurnal",
		"elev_m": [900.0, 6800.0], "max_slope_deg": 65.0, "herd": [1, 3], "mass_kg": 6.5,
		"bestiary_family": "small", "box": [2.50, 0.90, 1.70],
		"yields": {"meat": 2.0, "feathers": 0.4},
		"stations": ["ranges", "gills", "descent"],
		"notes": "Vulture-sized bearded cliff raptor (lammergeier) of the plateau scarps and sky-burial ledges; drops marrow bones onto rock slabs from height.",
	},
	"ice_lake_char": {
		"name": "Ice-Lake Char", "kit_key": "ice-lake-char", "role": "water", "domestic": false,
		"diet": "carnivore", "habitat": "deep_water", "min_depth_m": 0.65, "activity": "diurnal",
		"elev_m": [-1900.0, 5600.0], "max_slope_deg": 90.0, "herd": [5, 14], "mass_kg": 12.0,
		"bestiary_family": "small", "box": [0.35, 0.30, 1.15],
		"yields": {"fish": 8.0},
		"stations": ["floor", "descent", "steppe"],
		"notes": "Red-bellied, cream-spotted cold-water salmonid of the Xanadu lakes and glacial headstreams.",
	},
	"lake_plesiosaur": {
		"name": "Lake Plesiosaur", "kit_key": "lake-plesiosaur", "role": "water", "domestic": false,
		"diet": "carnivore", "habitat": "deep_water", "min_depth_m": 2.20, "activity": "crepuscular",
		"elev_m": [-1900.0, 2200.0], "max_slope_deg": 90.0, "herd": [1, 1], "mass_kg": 900.0,
		"bestiary_family": "lizard", "box": [2.10, 1.65, 5.20],
		"prey": ["ice_lake_char", "lake_sturgeon", "giant_pike"],
		"yields": {"meat": 350.0, "hide": 5.0},
		"stations": ["floor"],
		"notes": "The legend of the deep Xanadu caldera lakes: a 5.2 m four-flippered, long-necked fish-eater surfacing in calm dawn coves; one to a lake.",
	},
	"lake_sturgeon": {
		"name": "Armoured Lake Sturgeon", "kit_key": "lake-sturgeon", "role": "water", "domestic": false,
		"diet": "omnivore", "habitat": "deep_water", "min_depth_m": 1.10, "activity": "cathemeral",
		"elev_m": [-1900.0, 2400.0], "max_slope_deg": 90.0, "herd": [2, 5], "mass_kg": 150.0,
		"bestiary_family": "small", "box": [0.75, 0.55, 2.95],
		"yields": {"fish": 70.0, "roe": 8.5, "hide": 1.0},
		"stations": ["floor"],
		"notes": "Century-old scute-armoured bottom cruiser with shovel snout and barbels; its roe is the great delicacy of Erehwon and Pher.",
	},
	"giant_pike": {
		"name": "Giant Reed-Pike", "kit_key": "giant-pike", "role": "water", "domestic": false,
		"diet": "carnivore", "habitat": "shallow_water", "min_depth_m": 0.45, "activity": "diurnal",
		"elev_m": [-1900.0, 2400.0], "max_slope_deg": 90.0, "herd": [1, 3], "mass_kg": 45.0,
		"bestiary_family": "small", "box": [0.45, 0.42, 1.85],
		"yields": {"fish": 25.0},
		"stations": ["floor", "steppe"],
		"notes": "Man-length mottled green ambush pike lurking motionless among lotus stems and reed beds.",
	},
	"lake_diver": {
		"name": "Crested Lake Diver", "kit_key": "lake-diver", "role": "water", "domestic": false,
		"diet": "carnivore", "habitat": "shallow_water", "min_depth_m": 0.35, "activity": "diurnal",
		"elev_m": [-1900.0, 3800.0], "max_slope_deg": 90.0, "herd": [2, 6], "mass_kg": 1.4,
		"bestiary_family": "small", "box": [0.36, 0.52, 0.78],
		"yields": {"meat": 0.6, "eggs": 5.0},
		"stations": ["floor", "descent"],
		"notes": "Chestnut-collared crested diving bird whose chicks ride on its back across the caldera bays.",
	},
	"frost_trunker": {
		"name": "Woolly Frost Trunker", "kit_key": "frost-trunker", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal", "legs": 6,
		"elev_m": [2800.0, 6400.0], "max_slope_deg": 34.0, "herd": [3, 9], "mass_kg": 160.0,
		"bestiary_family": "grazer", "box": [1.55, 1.05, 2.05],
		"yields": {"meat": 60.0, "wool": 3.0},
		"stations": ["ranges", "gills"],
		"notes": "Stocky yak-furred six-limbed browser of the cold plateaus; crops frost-cushions and lichens with its flexible trunk-snout.",
	},
	"gapebill": {
		"name": "Highland Gapebill", "kit_key": "gapebill", "role": "predator", "domestic": false,
		"diet": "carnivore", "habitat": "crag", "activity": "cathemeral", "legs": 6,
		"elev_m": [2400.0, 6300.0], "max_slope_deg": 42.0, "herd": [1, 2], "mass_kg": 800.0,
		"bestiary_family": "lizard", "box": [2.20, 2.35, 4.10],
		"prey": ["frost_trunker", "golden_takin", "plateau_kiang", "reindeer"],
		"yields": {"meat": 250.0},
		"stations": ["ranges", "gills"],
		"notes": "Hunched shaggy purple-and-ochre six-limbed ambush predator whose great hooked beak splits open to show a tooth-studded cobalt-blue maw.",
	},
	"clubback": {
		"name": "Dry-Margin Clubback", "kit_key": "clubback", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal", "legs": 6,
		"elev_m": [200.0, 3600.0], "max_slope_deg": 24.0, "herd": [2, 6], "mass_kg": 4500.0,
		"bestiary_family": "armoured", "box": [3.20, 3.60, 5.40],
		"yields": {"meat": 1500.0},
		"stations": ["steppe", "descent"],
		"notes": "Massive smooth-skinned six-limbed browser of Xanadu's dry rain-shadow spurs carrying a dorsal fan of four club-ended display spines.",
	},
	"alpaca": {
		"name": "Plateau Alpaca", "kit_key": "alpaca", "role": "grazer", "domestic": true,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [600.0, 5000.0], "max_slope_deg": 28.0, "herd": [5, 16], "mass_kg": 70.0,
		"bestiary_family": "grazer", "box": [0.60, 1.55, 1.75],
		"yields": {"meat": 30.0, "hide": 0.9, "wool": 3.0},
		"stations": ["steppe", "ranges"],
		"notes": "Fine-fleeced long-necked camelid kept around Xanadu's upland monasteries and tea granges.",
	},
	"reindeer": {
		"name": "Highland Reindeer", "kit_key": "reindeer", "role": "grazer", "domestic": true,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [1600.0, 5300.0], "max_slope_deg": 30.0, "herd": [5, 18], "mass_kg": 120.0,
		"bestiary_family": "grazer", "box": [0.95, 1.85, 2.05],
		"yields": {"meat": 60.0, "milk": 1.5, "hide": 1.6, "horn": 3.0},
		"stations": ["cloud", "ranges"],
		"notes": "Antlered lichen-following highland deer herded on the cold northern benches toward God's Hearth.",
	},
	"imperial_peafowl": {
		"name": "Xanadu Imperial Peafowl", "kit_key": "imperial-peafowl", "role": "grazer", "domestic": false,
		"diet": "omnivore", "habitat": "garden_settlement", "activity": "diurnal",
		"elev_m": [-1900.0, 2600.0], "max_slope_deg": 26.0, "herd": [2, 7], "mass_kg": 5.2,
		"bestiary_family": "small", "box": [1.45, 1.25, 2.15],
		"yields": {"meat": 2.0, "plumes": 0.35, "eggs": 8.0},
		"stations": ["steppe", "floor", "descent"],
		"notes": "Courtly sapphire-breasted peafowl of the Vale groves and palace terraces; fans an 11-plume emerald-bronze train studded with cobalt-gold ocelli.",
	},
	"lotus_koi_carp": {
		"name": "Imperial Brocade & Lotus Carp", "kit_key": "lotus-carp", "role": "water", "domestic": false,
		"diet": "omnivore", "habitat": "shallow_water", "min_depth_m": 0.25, "activity": "diurnal",
		"elev_m": [-1900.0, 3200.0], "max_slope_deg": 90.0, "herd": [6, 18], "mass_kg": 4.5,
		"bestiary_family": "small", "box": [0.24, 0.22, 0.74],
		"yields": {"fish": 2.8},
		"stations": ["floor", "descent", "steppe"],
		"notes": "Calico cinnabar-ivory, imperial-gold, and celadon brocade carp schooling beneath floating lotus pads in quiet bays and monastery basins.",
	},
	"cloud_gibbon": {
		"name": "Silken Cloud-Gibbon", "kit_key": "silken-gibbon", "role": "arboreal", "domestic": false,
		"diet": "herbivore", "habitat": "canopy", "activity": "diurnal",
		"elev_m": [-1900.0, 3100.0], "max_slope_deg": 42.0, "herd": [2, 5], "mass_kg": 8.5,
		"bestiary_family": "ape", "box": [0.55, 0.92, 0.65],
		"yields": {"meat": 3.0},
		"stations": ["floor", "cloud", "descent"],
		"notes": "Cream-browed golden and charcoal canopy ape swinging among arch-hornbeam, wisteria, and lotus-trumpet boughs; its duets echo through dawn mist.",
	},
	"mandarin_teal": {
		"name": "Jade-Winged Mandarin Duck", "kit_key": "mandarin-duck", "role": "water", "domestic": false,
		"diet": "omnivore", "habitat": "shallow_water", "min_depth_m": 0.20, "activity": "diurnal",
		"elev_m": [-1900.0, 2900.0], "max_slope_deg": 90.0, "herd": [2, 8], "mass_kg": 0.9,
		"bestiary_family": "small", "box": [0.28, 0.34, 0.48],
		"yields": {"meat": 0.45, "eggs": 10.0},
		"stations": ["floor", "steppe", "descent"],
		"notes": "Jewel-toned waterfowl with jade speculum, white eye-crescents, and twin upright amber-orange sail-vanes gliding in pairs across reed pools.",
	},
	"shangri_crane": {
		"name": "Shangri-La Crane", "kit_key": "mist-crane", "role": "grazer", "domestic": false,
		"diet": "omnivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-1900.0, 4600.0], "max_slope_deg": 24.0, "herd": [2, 8], "mass_kg": 6.2,
		"bestiary_family": "small", "box": [0.45, 1.48, 0.85],
		"yields": {"meat": 2.4, "plumes": 0.25},
		"stations": ["steppe", "floor", "descent"],
		"notes": "Graceful 1.48 m pearl-and-slate wading crane with scarlet velvet crown cap, shared across Xanadu and Oidong.",
	},
	"red_panda": {
		"name": "Cloud-Bamboo Red Panda", "kit_key": "red-panda", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [-1400.0, 4100.0], "max_slope_deg": 34.0, "herd": [1, 3], "mass_kg": 5.8,
		"bestiary_family": "small", "box": [0.32, 0.42, 0.95],
		"yields": {"hide": 0.3},
		"stations": ["floor", "cloud", "descent"],
		"notes": "Russet-cinnamon bamboo forager with cream cheek badges and 7-ring plush tail.",
	},
	"cloud_musk_deer": {
		"name": "Tufted Cloud Musk-Deer", "kit_key": "pool-deer", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [-1500.0, 4400.0], "max_slope_deg": 32.0, "herd": [2, 6], "mass_kg": 16.0,
		"bestiary_family": "grazer", "box": [0.35, 0.86, 0.92],
		"yields": {"meat": 7.5, "hide": 0.6},
		"stations": ["steppe", "floor", "cloud", "gills"],
		"notes": "Dappled chestnut-and-fawn forest browser with tiny ivory herbivore tusks and liquid-dark eyes.",
	},
	"eared_pheasant": {
		"name": "Imperial White-Eared Pheasant", "kit_key": "eared-pheasant", "role": "grazer", "domestic": false,
		"diet": "omnivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-1600.0, 4900.0], "max_slope_deg": 34.0, "herd": [2, 8], "mass_kg": 2.4,
		"bestiary_family": "small", "box": [0.32, 0.48, 0.88],
		"yields": {"meat": 1.2, "plumes": 0.15, "eggs": 9.0},
		"stations": ["steppe", "floor", "cloud", "descent", "ranges", "gills"],
		"notes": "Pearl-silver and burnished-copper pheasant with scarlet cheek wattles, crisp white ear-tufts, and sweeping 7-plume tail.",
	},
	"golden_takin": {
		"name": "Golden Cloud-Takin", "kit_key": "golden-takin", "role": "grazer", "domestic": false,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [1400.0, 5800.0], "max_slope_deg": 38.0, "herd": [3, 10], "mass_kg": 310.0,
		"bestiary_family": "grazer", "box": [0.76, 1.38, 1.85],
		"yields": {"meat": 135.0, "hide": 2.4, "wool": 1.1, "horn": 1.8},
		"stations": ["cloud", "ranges", "gills"],
		"notes": "Deep-chested golden-ochre Himalayan cliff browser with Roman nose and hooked crescent horns.",
	},
}

var _serene: RefCounted = null
var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _clock: float = 0.0
var species_counts: Dictionary = {}


static func all_species_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in SPECIES_CATALOG.keys():
		out.append(k)
	return out


static func species_info(species: String) -> Dictionary:
	return SPECIES_CATALOG.get(species, {})


## Returns a `KCombatBestiary`-compatible combat spec `{key, kind, family, size, hp, reach, skills, armour, moves, style, species}`
## for any Xanadu species without mutating `KCombatBestiary.FAUNA` (preserving `creature_fight_test.gd` GLB rig parity).
static func combat_spec(species: String) -> Dictionary:
	if KCombatBestiary.FAUNA.has(species):
		return KCombatBestiary.fauna(species)
	var info: Dictionary = SPECIES_CATALOG.get(species, {})
	if info.is_empty():
		return {}
	var fam_key: String = str(info.get("bestiary_family", "grazer"))
	if not KCombatBestiary.FAMILIES.has(fam_key):
		fam_key = "grazer"
	var box: Array = info.get("box", [1.0, 1.2, 2.0])
	return KCombatBestiary._spec(species, "fauna", fam_key, box)


func clear_all() -> void:
	_actors.clear()
	species_counts.clear()
	if _serene != null:
		_serene.call("clear_all")


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	if _serene == null:
		_serene = OhSereneFauna.new()
	_serene.call("ensure_materials", lib_dir, tex_fn)
	if not _mats.is_empty():
		return

	var yak_dir: String = lib_dir + ("fur.yak" if DirAccess.dir_exists_absolute(lib_dir + "fur.yak") else "wool.fleece.soft")
	var fur_dir: String = lib_dir + ("wool.fleece.soft" if DirAccess.dir_exists_absolute(lib_dir + "wool.fleece.soft") else "surface.fleece")
	var fleece_dir: String = lib_dir + ("surface.fleece" if DirAccess.dir_exists_absolute(lib_dir + "surface.fleece") else "wool.fleece.soft")
	var horn_dir: String = lib_dir + "bone.horn"
	var silk_dir: String = lib_dir + "cloth.silk"
	var chitin_dir: String = lib_dir + ("organic.chitin" if DirAccess.dir_exists_absolute(lib_dir + "organic.chitin") else "bone.horn")
	var skin_dir: String = lib_dir + ("organic.pleat.skin" if DirAccess.dir_exists_absolute(lib_dir + "organic.pleat.skin") else "surface.fleece")

	# Yak, Kiang, Leopard, Alpaca, Reindeer & Gibbon 1K-PBR coats
	_mats["yak_dark"] = OhSereneFauna.make_pbr(yak_dir, tex_fn, Color(0.28, 0.21, 0.16), 0.88, 0.0, Vector3(2.0, 2.0, 2.0), false)
	_mats["yak_skirt"] = OhSereneFauna.make_pbr(yak_dir, tex_fn, Color(0.20, 0.15, 0.12), 0.90, 0.0, Vector3(1.8, 2.6, 1.8), false)
	_mats["kiang_chestnut"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.66, 0.40, 0.22), 0.78, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["kiang_cream"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.93, 0.90, 0.82), 0.80, 0.0, Vector3(2.4, 2.4, 2.4), false)
	_mats["kiang_stripe"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.22, 0.15, 0.10), 0.85, 0.0, Vector3(2.4, 2.4, 2.4), false)

	_mats["leopard_cloud"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.74, 0.70, 0.62), 0.78, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["leopard_belly"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.90, 0.88, 0.82), 0.80, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["leopard_rosette"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.20, 0.18, 0.16), 0.84, 0.0, Vector3(2.8, 2.8, 2.8), false)

	_mats["alpaca_fawn"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.78, 0.62, 0.42), 0.86, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["alpaca_cream"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.94, 0.91, 0.84), 0.86, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["reindeer_coat"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.50, 0.43, 0.35), 0.82, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["reindeer_mane"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.88, 0.85, 0.78), 0.84, 0.0, Vector3(2.2, 2.2, 2.2), false)

	_mats["gibbon_gold"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.82, 0.63, 0.34), 0.82, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["gibbon_charcoal"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.16, 0.15, 0.15), 0.84, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["gibbon_brow"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.95, 0.93, 0.88), 0.80, 0.0, Vector3(2.8, 2.8, 2.8), false)

	# Avian plumage: Bone-Eater, Imperial Peafowl, Mandarin Duck & Lake Diver
	_mats["raptor_buff"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.86, 0.64, 0.36), 0.74, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["raptor_slate"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.22, 0.21, 0.20), 0.76, 0.02, Vector3(2.4, 2.4, 2.4), false)
	_mats["peafowl_sapphire"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.06, 0.24, 0.78), 0.42, 0.14, Vector3(2.8, 2.8, 2.8), false)
	_mats["peafowl_emerald"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.10, 0.56, 0.36), 0.46, 0.12, Vector3(2.6, 2.6, 2.6), false)
	_mats["peafowl_bronze"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.68, 0.52, 0.16), 0.44, 0.18, Vector3(2.8, 2.8, 2.8), false)
	_mats["duck_amber_sail"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.90, 0.48, 0.12), 0.52, 0.04, Vector3(2.8, 2.8, 2.8), false)
	_mats["duck_plum"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.38, 0.16, 0.32), 0.62, 0.04, Vector3(2.8, 2.8, 2.8), false)
	_mats["diver_chestnut"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.58, 0.28, 0.16), 0.70, 0.02, Vector3(2.8, 2.8, 2.8), false)

	# Aquatic skins: Char, Plesiosaur, Sturgeon, Pike & Brocade Koi Carp (wet specular PBR, 0 glow)
	_mats["fish_olive"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.24, 0.34, 0.24), 0.32, 0.04, Vector3(2.6, 2.6, 2.6), false)
	_mats["fish_char_belly"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.88, 0.30, 0.14), 0.30, 0.04, Vector3(2.6, 2.6, 2.6), false)
	_mats["fish_silver"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.84, 0.86, 0.82), 0.28, 0.08, Vector3(2.6, 2.6, 2.6), false)
	_mats["plesio_jade"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.18, 0.32, 0.28), 0.34, 0.04, Vector3(1.6, 1.6, 1.6), false)
	_mats["plesio_belly"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.64, 0.70, 0.62), 0.38, 0.02, Vector3(1.6, 1.6, 1.6), false)
	_mats["sturgeon_slate"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.36, 0.37, 0.32), 0.42, 0.04, Vector3(2.0, 2.0, 2.0), false)
	_mats["koi_ivory"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(1.0, 0.98, 0.92), 0.22, 0.05, Vector3(3.0, 3.0, 3.0), false)
	_mats["koi_cinnabar"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.96, 0.22, 0.12), 0.22, 0.05, Vector3(3.0, 3.0, 3.0), false)
	_mats["koi_gold"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.98, 0.76, 0.16), 0.22, 0.08, Vector3(3.0, 3.0, 3.0), false)

	# Six-limbed native Highland Hexapods: Frost Trunker, Gapebill & Clubback
	_mats["trunker_wool"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.88, 0.86, 0.80), 0.86, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["gapebill_shag"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.38, 0.30, 0.48), 0.84, 0.0, Vector3(1.8, 1.8, 1.8), false)
	_mats["gapebill_ochre"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.82, 0.60, 0.32), 0.66, 0.02, Vector3(2.0, 2.0, 2.0), false)
	_mats["gapebill_blue_maw"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.12, 0.52, 0.96), 0.28, 0.04, Vector3(2.4, 2.4, 2.4), false)
	_mats["clubback_hide"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.54, 0.30, 0.20), 0.66, 0.03, Vector3(1.4, 1.4, 1.4), false)
	_mats["clubback_spine"] = OhSereneFauna.make_pbr(chitin_dir, tex_fn, Color(0.72, 0.40, 0.24), 0.48, 0.06, Vector3(1.6, 1.6, 1.6), false)

	var bark_dir: String = lib_dir + ("bark.mossy" if DirAccess.dir_exists_absolute(lib_dir + "bark.mossy") else "bone.horn")
	_mats["canopy_bough"] = OhSereneFauna.make_pbr(bark_dir, tex_fn, Color(0.46, 0.42, 0.32), 0.88, 0.0, Vector3(2.4, 1.4, 2.4), false)

	# Shared horn, ivory, beak & hooves
	_mats["horn_pale"] = OhSereneFauna.make_pbr(horn_dir, tex_fn, Color(0.86, 0.82, 0.72), 0.44, 0.04, Vector3(1.6, 1.6, 1.6), false)
	_mats["horn_dark"] = OhSereneFauna.make_pbr(horn_dir, tex_fn, Color(0.24, 0.22, 0.20), 0.48, 0.05, Vector3(1.8, 1.8, 1.8), false)
	_mats["bill_coral"] = OhSereneFauna.make_pbr(horn_dir, tex_fn, Color(0.82, 0.36, 0.22), 0.40, 0.04, Vector3(2.0, 2.0, 2.0), false)

	# Mandatory Skull-Proud 3D Glossy Corneal Gaze Eyes (`roughness <= 0.035`, `clearcoat = 1.0`)
	for pair: Array in [
		["eye_amber", Color(0.68, 0.44, 0.12)],
		["eye_gold", Color(0.86, 0.66, 0.14)],
		["eye_dark", Color(0.13, 0.09, 0.06)],
		["eye_emerald", Color(0.14, 0.56, 0.38)],
	]:
		var em := StandardMaterial3D.new()
		em.albedo_color = pair[1] as Color
		em.roughness = 0.032
		em.metallic = 0.06
		em.clearcoat_enabled = true
		em.clearcoat_roughness = 0.02
		_mats[str(pair[0])] = em
	var ep := StandardMaterial3D.new()
	ep.albedo_color = Color(0.02, 0.02, 0.03)
	ep.roughness = 0.02
	ep.clearcoat_enabled = true
	ep.clearcoat_roughness = 0.015
	_mats["eye_pupil"] = ep


# ==============================================================================
# 1. PRIMITIVES, SKULL-PROUD 3D CORNEAL EYES & INSPECTOR PICK COLLIDERS
# ==============================================================================

static func _el(parent: Node3D, radii: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 14) -> MeshInstance3D:
	return OhSereneFauna._add_ellipsoid(parent, radii, pos, mat, rot_deg, segs)


static func _tp(parent: Node3D, r_bot: float, r_top: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO, segs: int = 10) -> MeshInstance3D:
	return OhSereneFauna._add_taper(parent, r_bot, r_top, h, pos, mat, rot_deg, segs)


func _eyes(head: Node3D, x_off: float, y_off: float, z_fwd: float, radius: float, iris_key: String) -> void:
	var imat: Material = _mats.get(iris_key, _mats["eye_amber"])
	var pmat: Material = _mats["eye_pupil"]
	for sgn: float in [-1.0, 1.0]:
		var ep := Vector3(sgn * x_off, y_off, z_fwd)
		_el(head, Vector3.ONE * radius, ep, imat, Vector3.ZERO, 12)
		var gdir := Vector3(sgn * 0.62, 0.08, 0.78).normalized()
		_el(head, Vector3.ONE * (radius * 0.56), ep + gdir * (radius * 0.54), pmat, Vector3.ZERO, 10)


static func _attach_inspect_pick(root: Node3D, species: String) -> void:
	var info: Dictionary = SPECIES_CATALOG.get(species, {})
	if info.is_empty():
		return
	var box_arr: Array = info.get("box", [0.8, 1.0, 1.4])
	var sz := Vector3(maxf(0.35, float(box_arr[0])), maxf(0.35, float(box_arr[1])), maxf(0.35, float(box_arr[2])))
	var sb := StaticBody3D.new()
	sb.name = "InspectPick"
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bsh := BoxShape3D.new()
	bsh.size = sz
	cs.shape = bsh
	cs.position = Vector3(0.0, sz.y * 0.5, 0.0)
	sb.add_child(cs)
	var meta := {
		"class": "fauna",
		"kind": species,
		"kit_key": str(info.get("kit_key", species)),
		"name": str(info.get("name", species)),
		"biome": "xanadu",
		"role": str(info.get("role", "grazer")),
		"diet": str(info.get("diet", "herbivore")),
		"habitat": str(info.get("habitat", "land")),
		"domestic": bool(info.get("domestic", false)),
		"notes": str(info.get("notes", "")),
	}
	sb.set_meta("krator", meta)
	root.set_meta("krator", meta)
	root.add_child(sb)


# ==============================================================================
# 2. ARTICULATED 1K-PBR BUILDERS FOR ALL 18 NEWLY EMBODIED XANADU SPECIES
# ==============================================================================

func _build_yak() -> Dictionary:
	var root := Node3D.new()
	root.name = "XanaduShaggyYak"
	_el(root, Vector3(0.44, 0.46, 0.88), Vector3(0.0, 0.96, 0.0), _mats["yak_dark"], Vector3.ZERO, 18)
	# Prominent shoulder hump & deep shaggy belly skirt fringe
	_el(root, Vector3(0.36, 0.34, 0.38), Vector3(0.0, 1.24, 0.42), _mats["yak_dark"], Vector3.ZERO, 16)
	_el(root, Vector3(0.47, 0.28, 0.84), Vector3(0.0, 0.62, 0.02), _mats["yak_skirt"], Vector3.ZERO, 16)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.26, 0.58, 0.52), Vector3(0.26, 0.58, 0.52), Vector3(-0.26, 0.58, -0.54), Vector3(0.26, 0.58, -0.54)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_tp(lp, 0.075, 0.115, 0.52, Vector3(0.0, -0.26, 0.0), _mats["yak_skirt"])
		_tp(lp, 0.082, 0.070, 0.09, Vector3(0.0, -0.54, 0.01), _mats["horn_dark"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.96, 0.74)
	root.add_child(neck)
	_el(neck, Vector3(0.26, 0.28, 0.26), Vector3(0.0, -0.04, 0.12), _mats["yak_skirt"])
	var head := Node3D.new()
	head.position = Vector3(0.0, -0.06, 0.28)
	neck.add_child(head)
	_el(head, Vector3(0.19, 0.20, 0.24), Vector3.ZERO, _mats["yak_dark"])
	_el(head, Vector3(0.14, 0.13, 0.18), Vector3(0.0, -0.06, 0.18), _mats["yak_skirt"])
	_eyes(head, 0.165, 0.04, 0.06, 0.026, "eye_dark")
	# Wide outward-and-upward swept pale yak horns
	for sgn: float in [-1.0, 1.0]:
		_tp(head, 0.055, 0.036, 0.30, Vector3(sgn * 0.22, 0.12, -0.02), _mats["horn_pale"], Vector3(0.0, 0.0, -sgn * 76.0))
		_tp(head, 0.036, 0.010, 0.28, Vector3(sgn * 0.38, 0.24, 0.05), _mats["horn_pale"], Vector3(24.0, 0.0, -sgn * 22.0))
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.96, -0.84)
	root.add_child(tail)
	_el(tail, Vector3(0.13, 0.26, 0.15), Vector3(0.0, -0.24, -0.10), _mats["yak_skirt"], Vector3(16.0, 0.0, 0.0))
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.35}


func _build_plateau_kiang() -> Dictionary:
	var root := Node3D.new()
	root.name = "PlateauKiang"
	_el(root, Vector3(0.25, 0.28, 0.66), Vector3(0.0, 1.02, 0.0), _mats["kiang_chestnut"], Vector3.ZERO, 16)
	_el(root, Vector3(0.22, 0.15, 0.58), Vector3(0.0, 0.88, 0.02), _mats["kiang_cream"], Vector3.ZERO, 14)
	_el(root, Vector3(0.045, 0.04, 0.64), Vector3(0.0, 1.28, -0.02), _mats["kiang_stripe"], Vector3.ZERO, 10)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.16, 0.84, 0.44), Vector3(0.16, 0.84, 0.44), Vector3(-0.16, 0.84, -0.46), Vector3(0.16, 0.84, -0.46)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_tp(lp, 0.048, 0.076, 0.44, Vector3(0.0, -0.22, 0.0), _mats["kiang_chestnut"])
		_tp(lp, 0.034, 0.048, 0.38, Vector3(0.0, -0.61, 0.0), _mats["kiang_cream"])
		_tp(lp, 0.044, 0.038, 0.07, Vector3(0.0, -0.81, 0.01), _mats["horn_dark"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 1.14, 0.52)
	root.add_child(neck)
	_tp(neck, 0.11, 0.15, 0.42, Vector3(0.0, 0.16, 0.10), _mats["kiang_chestnut"], Vector3(-28.0, 0.0, 0.0))
	_el(neck, Vector3(0.026, 0.20, 0.055), Vector3(0.0, 0.20, 0.03), _mats["kiang_stripe"], Vector3(-28.0, 0.0, 0.0))
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.34, 0.20)
	neck.add_child(head)
	_el(head, Vector3(0.10, 0.11, 0.17), Vector3.ZERO, _mats["kiang_chestnut"])
	_el(head, Vector3(0.075, 0.078, 0.14), Vector3(0.0, -0.04, 0.16), _mats["kiang_cream"])
	_eyes(head, 0.088, 0.028, 0.04, 0.021, "eye_dark")
	for sgn: float in [-1.0, 1.0]:
		_tp(head, 0.032, 0.008, 0.16, Vector3(sgn * 0.065, 0.13, -0.05), _mats["kiang_chestnut"], Vector3(-10.0, 0.0, -sgn * 18.0))
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 1.10, -0.64)
	root.add_child(tail)
	_tp(tail, 0.026, 0.016, 0.42, Vector3(0.0, -0.20, -0.06), _mats["kiang_chestnut"], Vector3(16.0, 0.0, 0.0))
	_el(tail, Vector3(0.038, 0.09, 0.04), Vector3(0.0, -0.44, -0.12), _mats["kiang_stripe"])
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.85}


func _build_cloud_leopard() -> Dictionary:
	var root := Node3D.new()
	root.name = "XanaduCloudLeopard"
	_el(root, Vector3(0.16, 0.18, 0.56), Vector3(0.0, 0.48, 0.0), _mats["leopard_cloud"], Vector3.ZERO, 16)
	_el(root, Vector3(0.14, 0.11, 0.48), Vector3(0.0, 0.39, 0.02), _mats["leopard_belly"], Vector3.ZERO, 14)
	# Cloud-blotch saddle markings
	for sgn: float in [-1.0, 1.0]:
		for bi: int in range(4):
			_el(root, Vector3(0.035, 0.068, 0.085), Vector3(sgn * 0.138, 0.49 + float(bi % 2) * 0.03, -0.32 + float(bi) * 0.21), _mats["leopard_rosette"], Vector3.ZERO, 10)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.11, 0.38, 0.36), Vector3(0.11, 0.38, 0.36), Vector3(-0.115, 0.40, -0.38), Vector3(0.115, 0.40, -0.38)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_tp(lp, 0.044, 0.062, 0.35, Vector3(0.0, -0.175, 0.0), _mats["leopard_cloud"])
		_el(lp, Vector3(0.052, 0.032, 0.068), Vector3(0.0, -0.36, 0.025), _mats["leopard_belly"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.53, 0.48)
	root.add_child(neck)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.05, 0.12)
	neck.add_child(head)
	_el(head, Vector3(0.105, 0.095, 0.125), Vector3.ZERO, _mats["leopard_cloud"])
	_el(head, Vector3(0.068, 0.058, 0.085), Vector3(0.0, -0.022, 0.105), _mats["leopard_belly"])
	_eyes(head, 0.066, 0.022, 0.088, 0.019, "eye_gold")
	for sgn: float in [-1.0, 1.0]:
		_el(head, Vector3(0.034, 0.040, 0.020), Vector3(sgn * 0.078, 0.075, -0.02), _mats["leopard_rosette"])
	# Iconic 1.1 m heavy crag-balance tail (5 segments)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.50, -0.52)
	root.add_child(tail)
	for ti: int in range(5):
		var zt: float = -0.09 - float(ti) * 0.19
		var yt: float = -0.05 * float(ti) + 0.012 * float(ti * ti)
		var tmat: Material = _mats["leopard_cloud"] if (ti % 2 == 0) else _mats["leopard_rosette"]
		_el(tail, Vector3(0.048, 0.048, 0.115), Vector3(0.0, yt, zt), tmat, Vector3.ZERO, 10)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad_stalk", "stride_hz": 1.65}


func _build_bone_eater(soaring: bool) -> Dictionary:
	var root := Node3D.new()
	root.name = "BeardedBoneEater"
	var body_y: float = 0.0 if soaring else 0.44
	_el(root, Vector3(0.16, 0.15, 0.36), Vector3(0.0, body_y, 0.0), _mats["raptor_buff"], Vector3(-8.0 if not soaring else 0.0, 0.0, 0.0))
	_el(root, Vector3(0.17, 0.11, 0.30), Vector3(0.0, body_y + 0.06, -0.02), _mats["raptor_slate"])
	var neck := Node3D.new()
	neck.position = Vector3(0.0, body_y + 0.06, 0.30)
	root.add_child(neck)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.04, 0.10)
	neck.add_child(head)
	_el(head, Vector3(0.075, 0.072, 0.095), Vector3.ZERO, _mats["raptor_buff"])
	# Hooked marrow-cracking raptor bill & black lammergeier chin-beard
	_tp(head, 0.032, 0.006, 0.13, Vector3(0.0, -0.005, 0.12), _mats["horn_dark"], Vector3(102.0, 0.0, 0.0))
	_tp(head, 0.018, 0.003, 0.085, Vector3(0.0, -0.055, 0.095), _mats["raptor_slate"], Vector3(24.0, 0.0, 0.0))
	_eyes(head, 0.058, 0.014, 0.045, 0.015, "eye_gold")

	# Diamond-wedge tail
	var tail := Node3D.new()
	tail.position = Vector3(0.0, body_y, -0.32)
	root.add_child(tail)
	_el(tail, Vector3(0.16, 0.022, 0.32), Vector3(0.0, -0.02, -0.24), _mats["raptor_slate"])

	# Articulated 2.5 m wings
	var wings: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(sgn * 0.14, body_y + 0.06, 0.04)
		root.add_child(wp)
		if soaring:
			_el(wp, Vector3(0.56, 0.028, 0.22), Vector3(sgn * 0.52, 0.03, -0.02), _mats["raptor_slate"], Vector3(0.0, -sgn * 6.0, sgn * 4.0))
			_el(wp, Vector3(0.54, 0.020, 0.16), Vector3(sgn * 1.38, 0.05, -0.10), _mats["raptor_slate"], Vector3(0.0, -sgn * 14.0, -sgn * 3.0))
		else:
			_el(wp, Vector3(0.06, 0.15, 0.34), Vector3(sgn * 0.04, -0.05, -0.10), _mats["raptor_slate"], Vector3(12.0, 0.0, 0.0))
		wings.append(wp)

	var legs: Array[Node3D] = []
	if not soaring:
		for sgn: float in [-1.0, 1.0]:
			var lp := Node3D.new()
			lp.position = Vector3(sgn * 0.08, 0.30, 0.02)
			root.add_child(lp)
			_tp(lp, 0.020, 0.032, 0.28, Vector3(0.0, -0.14, 0.0), _mats["horn_dark"])
			legs.append(lp)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "wings": wings, "legs": legs, "kind": "soarer" if soaring else "biped_ground", "stride_hz": 0.85}


func _build_fish(species: String, variant_i: int = 0) -> Dictionary:
	var root := Node3D.new()
	var L: float = 1.10
	var r_w: float = 0.11
	var r_h: float = 0.14
	var top_mat: Material = _mats["fish_olive"]
	var bel_mat: Material = _mats["fish_char_belly"]
	var fin_mat: Material = _mats["fish_char_belly"]
	if species == "lake_sturgeon":
		root.name = "ArmouredLakeSturgeon"
		L = 2.85; r_w = 0.22; r_h = 0.21
		top_mat = _mats["sturgeon_slate"]; bel_mat = _mats["fish_silver"]; fin_mat = _mats["sturgeon_slate"]
	elif species == "giant_pike":
		root.name = "GiantReedPike"
		L = 1.82; r_w = 0.13; r_h = 0.14
		top_mat = _mats["fish_olive"]; bel_mat = _mats["fish_silver"]; fin_mat = _mats["fish_olive"]
	elif species == "lotus_koi_carp":
		root.name = "ImperialBrocadeCarp"
		L = 0.72; r_w = 0.10; r_h = 0.12
		if variant_i % 3 == 0:
			top_mat = _mats["koi_ivory"]; bel_mat = _mats["koi_cinnabar"]; fin_mat = _mats["koi_ivory"]
		elif variant_i % 3 == 1:
			top_mat = _mats["koi_gold"]; bel_mat = _mats["koi_gold"]; fin_mat = _mats["koi_ivory"]
		else:
			top_mat = _mats["koi_cinnabar"]; bel_mat = _mats["koi_gold"]; fin_mat = _mats["koi_ivory"]
	else:
		root.name = "IceLakeChar"

	# Fore torso + articulated mid/caudal swimmer spine
	_el(root, Vector3(r_w, r_h, L * 0.34), Vector3(0.0, 0.0, L * 0.10), top_mat, Vector3.ZERO, 14)
	_el(root, Vector3(r_w * 0.92, r_h * 0.68, L * 0.30), Vector3(0.0, -r_h * 0.34, L * 0.10), bel_mat, Vector3.ZERO, 12)
	if species == "lotus_koi_carp" and variant_i % 3 == 0:
		_el(root, Vector3(r_w * 1.03, r_h * 0.55, L * 0.14), Vector3(0.0, r_h * 0.52, L * 0.15), _mats["koi_cinnabar"], Vector3.ZERO, 10)
		_el(root, Vector3(r_w * 1.02, r_h * 0.50, L * 0.11), Vector3(0.0, r_h * 0.48, -L * 0.04), _mats["koi_cinnabar"], Vector3.ZERO, 10)
	elif species == "lake_sturgeon":
		for si: int in range(6):
			_tp(root, 0.048, 0.010, 0.075, Vector3(0.0, r_h * 0.98, L * 0.30 - float(si) * (L * 0.11)), _mats["horn_pale"])

	var head := Node3D.new()
	head.position = Vector3(0.0, 0.0, L * 0.36)
	root.add_child(head)
	var sn_len: float = L * (0.20 if species in ["lake_sturgeon", "giant_pike"] else 0.13)
	_el(head, Vector3(r_w * 0.82, r_h * (0.52 if species == "lake_sturgeon" else 0.76), sn_len), Vector3(0.0, -0.01, sn_len * 0.45), top_mat, Vector3.ZERO, 12)
	_eyes(head, r_w * 0.72, r_h * 0.18, sn_len * 0.32, maxf(0.012, r_h * 0.14), "eye_gold")

	# Dorsal & paired pectoral fins (swept low so shallow-pool koi fins stay cleanly submerged)
	_el(root, Vector3(0.012, r_h * 0.52, L * 0.12), Vector3(0.0, r_h * 0.88, -0.02), fin_mat, Vector3(-34.0, 0.0, 0.0), 8)
	for sgn: float in [-1.0, 1.0]:
		_el(root, Vector3(r_w * 1.10, 0.010, L * 0.10), Vector3(sgn * r_w * 1.05, -r_h * 0.48, L * 0.16), fin_mat, Vector3(0.0, -sgn * 24.0, -sgn * 26.0), 8)

	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.0, -L * 0.16)
	root.add_child(tail)
	_tp(tail, r_w * 0.72, r_w * 0.22, L * 0.34, Vector3(0.0, 0.0, -L * 0.17), top_mat, Vector3(-90.0, 0.0, 0.0), 10)
	_el(tail, Vector3(0.014, r_h * 0.92, L * 0.14), Vector3(0.0, 0.0, -L * 0.38), fin_mat, Vector3.ZERO, 10)
	return {"root": root, "head": head, "tail": tail, "legs": [], "kind": "swimmer", "stride_hz": 1.6 if L < 1.3 else 0.95}


func _build_lake_plesiosaur() -> Dictionary:
	var root := Node3D.new()
	root.name = "XanaduLakePlesiosaur"
	# Broad teardrop torso riding at the waterline (`y = -0.14 m`) with smooth pectoral & pelvic girdles
	_el(root, Vector3(0.70, 0.46, 1.38), Vector3(0.0, -0.15, 0.0), _mats["plesio_jade"], Vector3.ZERO, 20)
	_el(root, Vector3(0.60, 0.30, 1.20), Vector3(0.0, -0.31, 0.02), _mats["plesio_belly"], Vector3.ZERO, 16)
	_el(root, Vector3(0.46, 0.34, 0.56), Vector3(0.0, -0.08, 0.96), _mats["plesio_jade"], Vector3(-8.0, 0.0, 0.0), 16)
	# Four articulated hydrofoil paddle flippers
	var legs: Array[Node3D] = []
	for fc: Array in [
		[Vector3(-0.62, -0.22, 0.68), -1.0],
		[Vector3(0.62, -0.22, 0.68), 1.0],
		[Vector3(-0.56, -0.24, -0.66), -1.0],
		[Vector3(0.56, -0.24, -0.66), 1.0],
	]:
		var fp := Node3D.new()
		fp.position = fc[0] as Vector3
		var sgn_f: float = float(fc[1])
		root.add_child(fp)
		_el(fp, Vector3(0.58, 0.045, 0.22), Vector3(sgn_f * 0.48, -0.08, -0.08), _mats["plesio_jade"], Vector3(0.0, -sgn_f * 18.0, -sgn_f * 12.0), 12)
		legs.append(fp)
	# Seamless 10-segment S-curved serpentine neck (overlapping sculpted ellipsoids — zero cylinder step seams!)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, -0.04, 1.12)
	root.add_child(neck)
	var p0 := Vector3(0.0, 0.0, -0.06)
	var p1 := Vector3(0.0, 0.24, 0.52)
	var p2 := Vector3(0.0, 0.96, 0.46)
	var p3 := Vector3(0.0, 1.32, 0.88)
	var n_seg: int = 10
	for si: int in range(n_seg):
		var u: float = float(si) / float(n_seg - 1)
		var iu: float = 1.0 - u
		var pt: Vector3 = (iu * iu * iu) * p0 + (3.0 * iu * iu * u) * p1 + (3.0 * iu * u * u) * p2 + (u * u * u) * p3
		var u_nxt: float = minf(1.0, u + 0.08)
		var in_nxt: float = 1.0 - u_nxt
		var pt_nxt: Vector3 = (in_nxt * in_nxt * in_nxt) * p0 + (3.0 * in_nxt * in_nxt * u_nxt) * p1 + (3.0 * in_nxt * u_nxt * u_nxt) * p2 + (u_nxt * u_nxt * u_nxt) * p3
		var tang: Vector3 = (pt_nxt - pt).normalized()
		var pitch_deg: float = -rad_to_deg(asin(clampf(tang.y, -0.98, 0.98)))
		var rad_xy: float = lerpf(0.24, 0.095, smoothstep(0.0, 1.0, u))
		_el(neck, Vector3(rad_xy * 0.92, rad_xy, 0.165), pt, _mats["plesio_jade"], Vector3(pitch_deg, 0.0, 0.0), 14)
		_el(neck, Vector3(rad_xy * 0.72, rad_xy * 0.58, 0.14), pt + Vector3(0.0, -rad_xy * 0.42, 0.03), _mats["plesio_belly"], Vector3(pitch_deg, 0.0, 0.0), 12)
	var head := Node3D.new()
	head.position = p3 + Vector3(0.0, 0.02, 0.04)
	neck.add_child(head)
	_el(head, Vector3(0.115, 0.098, 0.25), Vector3(0.0, 0.0, 0.10), _mats["plesio_jade"], Vector3(8.0, 0.0, 0.0), 14)
	_el(head, Vector3(0.092, 0.056, 0.21), Vector3(0.0, -0.036, 0.12), _mats["plesio_belly"], Vector3(8.0, 0.0, 0.0), 12)
	_eyes(head, 0.092, 0.030, 0.09, 0.024, "eye_gold")
	var tail := Node3D.new()
	tail.position = Vector3(0.0, -0.14, -1.26)
	root.add_child(tail)
	_tp(tail, 0.24, 0.03, 1.15, Vector3(0.0, -0.04, -0.56), _mats["plesio_jade"], Vector3(-86.0, 0.0, 0.0), 12)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "plesiosaur", "stride_hz": 0.48}


func _build_waterfowl(is_mandarin: bool) -> Dictionary:
	var root := Node3D.new()
	root.name = "JadeMandarinDuck" if is_mandarin else "CrestedLakeDiver"
	var bmat: Material = _mats["duck_plum"] if is_mandarin else _mats["raptor_slate"]
	var wmat: Material = _mats["peafowl_emerald"] if is_mandarin else _mats["alpaca_cream"]
	_el(root, Vector3(0.11, 0.095, 0.21), Vector3(0.0, 0.07, 0.0), bmat, Vector3.ZERO, 12)
	_el(root, Vector3(0.098, 0.065, 0.18), Vector3(0.0, 0.03, 0.01), _mats["alpaca_cream"], Vector3.ZERO, 10)
	for sgn: float in [-1.0, 1.0]:
		_el(root, Vector3(0.032, 0.068, 0.15), Vector3(sgn * 0.095, 0.09, -0.02), wmat, Vector3.ZERO, 10)
		if is_mandarin:
			# Iconic upright burnt-amber mandarin sail-vanes!
			_el(root, Vector3(0.012, 0.095, 0.085), Vector3(sgn * 0.072, 0.165, -0.06), _mats["duck_amber_sail"], Vector3(-16.0, sgn * 10.0, -sgn * 14.0), 10)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.12, 0.14)
	root.add_child(neck)
	var nmat: Material = _mats["duck_amber_sail"] if is_mandarin else _mats["diver_chestnut"]
	_tp(neck, 0.036, 0.048, 0.14 if is_mandarin else 0.20, Vector3(0.0, 0.06, 0.02), nmat, Vector3(-12.0, 0.0, 0.0), 10)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.13 if is_mandarin else 0.18, 0.035)
	neck.add_child(head)
	_el(head, Vector3(0.045, 0.044, 0.058), Vector3.ZERO, _mats["peafowl_emerald"] if is_mandarin else _mats["raptor_slate"], Vector3.ZERO, 12)
	if is_mandarin:
		_el(head, Vector3(0.047, 0.018, 0.052), Vector3(0.0, 0.016, -0.008), _mats["gibbon_brow"], Vector3(-14.0, 0.0, 0.0), 10)
		_tp(head, 0.018, 0.012, 0.058, Vector3(0.0, -0.006, 0.068), _mats["bill_coral"], Vector3(92.0, 0.0, 0.0), 8)
	else:
		for sgn: float in [-1.0, 1.0]:
			_tp(head, 0.012, 0.003, 0.065, Vector3(sgn * 0.026, 0.038, -0.035), _mats["diver_chestnut"], Vector3(-48.0, 0.0, -sgn * 18.0), 8)
		_tp(head, 0.014, 0.002, 0.088, Vector3(0.0, -0.004, 0.082), _mats["horn_dark"], Vector3(90.0, 0.0, 0.0), 8)
	_eyes(head, 0.038, 0.008, 0.022, 0.010, "eye_dark" if is_mandarin else "eye_amber")
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.08, -0.19)
	root.add_child(tail)
	_el(tail, Vector3(0.045, 0.022, 0.075), Vector3(0.0, 0.01, -0.04), bmat, Vector3(16.0, 0.0, 0.0), 8)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": [], "kind": "waterfowl", "stride_hz": 1.15}


func _build_imperial_peafowl() -> Dictionary:
	var root := Node3D.new()
	root.name = "XanaduImperialPeafowl"
	_el(root, Vector3(0.135, 0.14, 0.24), Vector3(0.0, 0.36, 0.0), _mats["peafowl_sapphire"], Vector3(-10.0, 0.0, 0.0), 14)
	for sgn: float in [-1.0, 1.0]:
		_el(root, Vector3(0.042, 0.11, 0.19), Vector3(sgn * 0.12, 0.37, -0.02), _mats["peafowl_emerald"], Vector3(-12.0, sgn * 4.0, 0.0), 12)
	var legs: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		var lp := Node3D.new()
		lp.position = Vector3(sgn * 0.062, 0.25, 0.01)
		root.add_child(lp)
		_tp(lp, 0.011, 0.019, 0.24, Vector3(0.0, -0.12, 0.0), _mats["horn_pale"], Vector3.ZERO, 8)
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.44, 0.17)
	root.add_child(neck)
	_tp(neck, 0.034, 0.052, 0.26, Vector3(0.0, 0.12, 0.035), _mats["peafowl_sapphire"], Vector3(-14.0, 0.0, 0.0), 12)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.25, 0.06)
	neck.add_child(head)
	_el(head, Vector3(0.040, 0.038, 0.052), Vector3.ZERO, _mats["peafowl_sapphire"], Vector3.ZERO, 12)
	# Royal 5-pin sapphire fan coronet crest
	for ci: int in range(-2, 3):
		var ca: float = float(ci) * 11.0
		_tp(head, 0.003, 0.002, 0.065, Vector3(0.0, 0.055, -0.005), _mats["horn_pale"], Vector3(-10.0, 0.0, ca), 6)
		_el(head, Vector3(0.010, 0.012, 0.005), Vector3(-sin(deg_to_rad(ca)) * 0.068, 0.088, -0.012), _mats["peafowl_sapphire"], Vector3.ZERO, 8)
	_tp(head, 0.015, 0.003, 0.062, Vector3(0.0, -0.005, 0.068), _mats["horn_pale"], Vector3(94.0, 0.0, 0.0), 8)
	_eyes(head, 0.034, 0.008, 0.018, 0.010, "eye_dark")

	# Articulated 11-plume 3D-ocelli display train (`tail` pitches up 75 deg to fan open!)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.39, -0.19)
	root.add_child(tail)
	var plumes: Array[Node3D] = []
	for pi: int in range(11):
		var u: float = (float(pi) - 5.0) / 5.0
		var p_piv := Node3D.new()
		p_piv.set_meta("fan_u", u)
		tail.add_child(p_piv)
		var plen: float = 1.28 - absf(u) * 0.24
		_el(p_piv, Vector3(0.048, 0.008, plen * 0.5), Vector3(0.0, 0.0, -plen * 0.5), _mats["peafowl_emerald"], Vector3.ZERO, 10)
		# Iridescent bronze-gold outer halo + sapphire ocellus eye-spot near each plume tip!
		_el(p_piv, Vector3(0.062, 0.011, 0.078), Vector3(0.0, 0.004, -plen * 0.88), _mats["peafowl_bronze"], Vector3.ZERO, 10)
		_el(p_piv, Vector3(0.034, 0.014, 0.044), Vector3(0.0, 0.006, -plen * 0.89), _mats["peafowl_sapphire"], Vector3.ZERO, 10)
		plumes.append(p_piv)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "plumes": plumes, "legs": legs, "kind": "peafowl", "stride_hz": 2.2}


func _build_cloud_gibbon() -> Dictionary:
	var root := Node3D.new()
	root.name = "SilkenCloudGibbon"
	# Upright slender canopy-sitting / brachiating ape torso with rounded pelvis & shoulders
	_el(root, Vector3(0.120, 0.21, 0.110), Vector3(0.0, 0.34, 0.0), _mats["gibbon_gold"], Vector3(6.0, 0.0, 0.0), 16)
	_el(root, Vector3(0.098, 0.16, 0.092), Vector3(0.0, 0.34, 0.032), _mats["gibbon_charcoal"], Vector3(6.0, 0.0, 0.0), 14)
	_el(root, Vector3(0.112, 0.095, 0.105), Vector3(0.0, 0.18, -0.01), _mats["gibbon_gold"], Vector3.ZERO, 14)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.53, 0.02)
	root.add_child(neck)
	_el(neck, Vector3(0.055, 0.055, 0.055), Vector3(0.0, 0.02, 0.0), _mats["gibbon_gold"], Vector3.ZERO, 12)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.08, 0.02)
	neck.add_child(head)
	_el(head, Vector3(0.082, 0.088, 0.085), Vector3.ZERO, _mats["gibbon_gold"], Vector3.ZERO, 16)
	# Signature white-cream facial ring around dark charcoal face
	_el(head, Vector3(0.068, 0.072, 0.050), Vector3(0.0, -0.004, 0.046), _mats["gibbon_brow"], Vector3.ZERO, 14)
	_el(head, Vector3(0.054, 0.056, 0.045), Vector3(0.0, -0.006, 0.057), _mats["gibbon_charcoal"], Vector3.ZERO, 14)
	_eyes(head, 0.026, 0.012, 0.088, 0.013, "eye_amber")
	# Seamless rounded-joint brachiating gibbon arms + crouching bough-perching legs (zero floating log!)
	var arms: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		var ap := Node3D.new()
		ap.position = Vector3(sgn * 0.122, 0.48, 0.01)
		root.add_child(ap)
		_el(ap, Vector3(0.044, 0.046, 0.044), Vector3.ZERO, _mats["gibbon_gold"], Vector3.ZERO, 12)
		_tp(ap, 0.032, 0.040, 0.26, Vector3(sgn * 0.035, -0.12, 0.04), _mats["gibbon_gold"], Vector3(18.0, 0.0, -sgn * 15.0), 12)
		var elbow_p := Vector3(sgn * 0.070, -0.24, 0.08)
		_el(ap, Vector3(0.035, 0.035, 0.035), elbow_p, _mats["gibbon_gold"], Vector3.ZERO, 10)
		_tp(ap, 0.026, 0.033, 0.26, elbow_p + Vector3(sgn * 0.015, -0.09, 0.09), _mats["gibbon_gold"], Vector3(46.0, -sgn * 8.0, -sgn * 6.0), 12)
		_el(ap, Vector3(0.028, 0.022, 0.042), elbow_p + Vector3(sgn * 0.025, -0.18, 0.19), _mats["gibbon_charcoal"], Vector3(20.0, 0.0, 0.0), 10)
		arms.append(ap)
		# Seamless rounded-hip & rounded-knee crouched perching legs
		var hip_p := Vector3(sgn * 0.078, 0.18, 0.01)
		_el(root, Vector3(0.048, 0.048, 0.050), hip_p, _mats["gibbon_gold"], Vector3.ZERO, 12)
		_tp(root, 0.036, 0.045, 0.20, hip_p + Vector3(sgn * 0.018, 0.04, 0.085), _mats["gibbon_gold"], Vector3(-68.0, sgn * 12.0, 0.0), 12)
		var knee_p := hip_p + Vector3(sgn * 0.034, 0.075, 0.165)
		_el(root, Vector3(0.038, 0.038, 0.038), knee_p, _mats["gibbon_gold"], Vector3.ZERO, 10)
		_tp(root, 0.028, 0.035, 0.21, knee_p + Vector3(0.0, -0.10, -0.01), _mats["gibbon_gold"], Vector3(-6.0, 0.0, 0.0), 12)
		_el(root, Vector3(0.030, 0.022, 0.052), knee_p + Vector3(0.0, -0.205, 0.02), _mats["gibbon_charcoal"], Vector3.ZERO, 10)
	return {"root": root, "neck": neck, "head": head, "arms": arms, "legs": [], "kind": "gibbon", "stride_hz": 1.1}


func _build_alpaca_or_reindeer(is_reindeer: bool) -> Dictionary:
	var root := Node3D.new()
	root.name = "HighlandReindeer" if is_reindeer else "PlateauAlpaca"
	var c_main: Material = _mats["reindeer_coat"] if is_reindeer else _mats["alpaca_fawn"]
	var c_trim: Material = _mats["reindeer_mane"] if is_reindeer else _mats["alpaca_cream"]
	var bh: float = 0.92 if is_reindeer else 0.84
	_el(root, Vector3(0.22, 0.25, 0.54 if is_reindeer else 0.44), Vector3(0.0, bh, 0.0), c_main, Vector3.ZERO, 16)
	var legs: Array[Node3D] = []
	var dz: float = 0.36 if is_reindeer else 0.28
	for lc: Vector3 in [Vector3(-0.14, bh - 0.16, dz), Vector3(0.14, bh - 0.16, dz), Vector3(-0.14, bh - 0.16, -dz), Vector3(0.14, bh - 0.16, -dz)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_tp(lp, 0.036, 0.062, bh - 0.20, Vector3(0.0, -(bh - 0.20) * 0.5, 0.0), c_main)
		_tp(lp, 0.040, 0.034, 0.06, Vector3(0.0, -(bh - 0.18), 0.01), _mats["horn_dark"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, bh + 0.10, dz + 0.06)
	root.add_child(neck)
	var n_len: float = 0.34 if is_reindeer else 0.46
	_tp(neck, 0.085, 0.115, n_len, Vector3(0.0, n_len * 0.45, 0.06), c_trim if is_reindeer else c_main, Vector3(-16.0 if is_reindeer else -8.0, 0.0, 0.0))
	var head := Node3D.new()
	head.position = Vector3(0.0, n_len * 0.88, 0.11)
	neck.add_child(head)
	_el(head, Vector3(0.088, 0.092, 0.145), Vector3.ZERO, c_main)
	_el(head, Vector3(0.062, 0.058, 0.11), Vector3(0.0, -0.02, 0.11), c_trim)
	_eyes(head, 0.076, 0.022, 0.035, 0.019, "eye_dark")
	for sgn: float in [-1.0, 1.0]:
		_tp(head, 0.028, 0.008, 0.12, Vector3(sgn * 0.068, 0.095, -0.04), c_main, Vector3(-12.0, 0.0, -sgn * 24.0))
		if is_reindeer:
			# Palmate branching reindeer antlers
			_tp(head, 0.022, 0.014, 0.34, Vector3(sgn * 0.085, 0.22, -0.06), _mats["horn_pale"], Vector3(-24.0, 0.0, -sgn * 22.0))
			_tp(head, 0.016, 0.006, 0.26, Vector3(sgn * 0.145, 0.38, 0.04), _mats["horn_pale"], Vector3(32.0, 0.0, -sgn * 14.0))
			_tp(head, 0.015, 0.005, 0.18, Vector3(sgn * 0.055, 0.16, 0.09), _mats["horn_pale"], Vector3(68.0, 0.0, -sgn * 8.0))
	var tail := Node3D.new()
	tail.position = Vector3(0.0, bh + 0.05, -(dz + 0.14))
	root.add_child(tail)
	_el(tail, Vector3(0.048, 0.075, 0.065), Vector3(0.0, -0.04, -0.03), c_trim)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.65}


func _build_hexapod(species: String) -> Dictionary:
	var root := Node3D.new()
	var legs: Array[Node3D] = []
	var clubs: Array[Node3D] = []
	var lower_jaw: Node3D = null

	if species == "frost_trunker":
		root.name = "WoollyFrostTrunker"
		# Shaggy yak-coated 6-limbed cushion browser with woolly belly fringe & shoulder humps
		_el(root, Vector3(0.46, 0.38, 0.74), Vector3(0.0, 0.62, -0.04), _mats["trunker_wool"], Vector3.ZERO, 18)
		_el(root, Vector3(0.38, 0.24, 0.26), Vector3(0.0, 0.80, 0.30), _mats["trunker_wool"], Vector3.ZERO, 14)
		_el(root, Vector3(0.42, 0.24, 0.62), Vector3(0.0, 0.42, -0.02), _mats["alpaca_cream"], Vector3.ZERO, 14)
		for row_i: int in range(3):
			var zz: float = 0.40 - float(row_i) * 0.42
			for sgn: float in [-1.0, 1.0]:
				var lp := Node3D.new()
				lp.position = Vector3(sgn * 0.28, 0.48, zz)
				root.add_child(lp)
				_el(lp, Vector3(0.13, 0.16, 0.15), Vector3(sgn * 0.04, -0.06, 0.01), _mats["trunker_wool"], Vector3.ZERO, 12)
				_tp(lp, 0.072, 0.105, 0.26, Vector3(sgn * 0.07, -0.18, 0.02), _mats["trunker_wool"], Vector3(10.0, 0.0, sgn * 8.0))
				_tp(lp, 0.064, 0.078, 0.22, Vector3(sgn * 0.09, -0.37, -0.01), _mats["alpaca_cream"], Vector3(-8.0, 0.0, 0.0))
				_el(lp, Vector3(0.088, 0.042, 0.105), Vector3(sgn * 0.09, -0.46, 0.02), _mats["horn_dark"])
				legs.append(lp)
		var neck := Node3D.new()
		neck.position = Vector3(0.0, 0.62, 0.58)
		root.add_child(neck)
		_el(neck, Vector3(0.24, 0.22, 0.20), Vector3(0.0, 0.0, 0.04), _mats["trunker_wool"], Vector3.ZERO, 14)
		var head := Node3D.new()
		head.position = Vector3(0.0, -0.02, 0.18)
		neck.add_child(head)
		_el(head, Vector3(0.21, 0.19, 0.23), Vector3.ZERO, _mats["trunker_wool"])
		_eyes(head, 0.172, 0.045, 0.085, 0.026, "eye_dark")
		# Smooth S-curved flexible cushion-cropping trunk snout + small woolly ears
		for sgn_e: float in [-1.0, 1.0]:
			_el(head, Vector3(0.055, 0.075, 0.035), Vector3(sgn_e * 0.19, 0.08, -0.04), _mats["alpaca_cream"], Vector3(0.0, 0.0, -sgn_e * 24.0), 10)
		_el(head, Vector3(0.095, 0.088, 0.16), Vector3(0.0, -0.04, 0.20), _mats["alpaca_fawn"], Vector3(28.0, 0.0, 0.0), 12)
		_tp(head, 0.078, 0.054, 0.22, Vector3(0.0, -0.15, 0.31), _mats["alpaca_fawn"], Vector3(52.0, 0.0, 0.0), 12)
		_tp(head, 0.054, 0.038, 0.18, Vector3(0.0, -0.29, 0.36), _mats["alpaca_fawn"], Vector3(18.0, 0.0, 0.0), 12)
		return {"root": root, "neck": neck, "head": head, "legs": legs, "kind": "hexapod", "stride_hz": 1.25}

	if species == "gapebill":
		root.name = "HighlandGapebill"
		# Hunched centaur-stance boulder predator (`yb ~ 1.18 m`) with shaggy violet-slate ruff & muscular flexed limbs
		_el(root, Vector3(0.46, 0.44, 0.88), Vector3(0.0, 1.14, -0.08), _mats["gapebill_shag"], Vector3(-15.0, 0.0, 0.0), 18)
		_el(root, Vector3(0.42, 0.36, 0.44), Vector3(0.0, 1.28, 0.42), _mats["gapebill_shag"], Vector3(-22.0, 0.0, 0.0), 16)
		_el(root, Vector3(0.36, 0.28, 0.68), Vector3(0.0, 0.96, -0.06), _mats["gapebill_ochre"], Vector3(-12.0, 0.0, 0.0), 14)
		# Middle & hind striding legs: shaggy upper haunch -> angled femur -> dog-leg hock shank -> 3-taloned foot
		for row_i: int in range(2):
			var zz_g: float = 0.18 - float(row_i) * 0.62
			var hip_y: float = 1.00 - float(row_i) * 0.08
			for sgn: float in [-1.0, 1.0]:
				var lp2 := Node3D.new()
				lp2.position = Vector3(sgn * 0.28, hip_y, zz_g)
				root.add_child(lp2)
				_el(lp2, Vector3(0.16, 0.22, 0.20), Vector3(sgn * 0.06, -0.08, 0.02), _mats["gapebill_shag"], Vector3(14.0, 0.0, sgn * 10.0), 14)
				_tp(lp2, 0.078, 0.125, 0.46, Vector3(sgn * 0.11, -0.32, 0.09), _mats["gapebill_ochre"], Vector3(24.0, 0.0, sgn * 8.0), 12)
				_el(lp2, Vector3(0.078, 0.078, 0.085), Vector3(sgn * 0.14, -0.52, 0.17), _mats["gapebill_ochre"], Vector3.ZERO, 10)
				_tp(lp2, 0.058, 0.076, 0.50, Vector3(sgn * 0.14, -0.74, 0.06), _mats["gapebill_ochre"], Vector3(-22.0, 0.0, 0.0), 12)
				_el(lp2, Vector3(0.10, 0.048, 0.14), Vector3(sgn * 0.14, -hip_y + 0.04, 0.04), _mats["horn_dark"], Vector3.ZERO, 10)
				for ci_t: int in [-1, 0, 1]:
					_tp(lp2, 0.022, 0.004, 0.11, Vector3(sgn * 0.14 + float(ci_t) * 0.035, -hip_y + 0.03, 0.15), _mats["horn_dark"], Vector3(88.0, float(ci_t) * 14.0, 0.0), 8)
				legs.append(lp2)
		# Folded heavy raptorial clawed fore-arms (centaur front pair)
		for sgn: float in [-1.0, 1.0]:
			var arm := Node3D.new()
			arm.position = Vector3(sgn * 0.34, 1.24, 0.52)
			root.add_child(arm)
			_el(arm, Vector3(0.13, 0.16, 0.15), Vector3(sgn * 0.04, -0.04, 0.02), _mats["gapebill_shag"], Vector3.ZERO, 12)
			_tp(arm, 0.075, 0.108, 0.44, Vector3(sgn * 0.08, -0.18, 0.14), _mats["gapebill_shag"], Vector3(38.0, 0.0, sgn * 14.0))
			_tp(arm, 0.055, 0.078, 0.40, Vector3(sgn * 0.05, -0.24, 0.40), _mats["gapebill_ochre"], Vector3(84.0, -sgn * 16.0, 0.0))
			_tp(arm, 0.036, 0.006, 0.18, Vector3(sgn * 0.02, -0.26, 0.64), _mats["horn_dark"], Vector3(110.0, 0.0, 0.0))
		var neck2 := Node3D.new()
		neck2.position = Vector3(0.0, 1.36, 0.62)
		root.add_child(neck2)
		_el(neck2, Vector3(0.30, 0.28, 0.26), Vector3(0.0, 0.03, 0.08), _mats["gapebill_shag"], Vector3.ZERO, 14)
		var head2 := Node3D.new()
		head2.position = Vector3(0.0, 0.08, 0.24)
		neck2.add_child(head2)
		_el(head2, Vector3(0.28, 0.25, 0.32), Vector3.ZERO, _mats["gapebill_shag"])
		_eyes(head2, 0.22, 0.06, 0.14, 0.035, "eye_gold")
		# Great hooked upper beak + articulated lower mandible revealing the vivid blue tooth-studded maw!
		_tp(head2, 0.15, 0.018, 0.48, Vector3(0.0, 0.03, 0.40), _mats["horn_dark"], Vector3(96.0, 0.0, 0.0), 10)
		_el(head2, Vector3(0.11, 0.06, 0.22), Vector3(0.0, -0.02, 0.28), _mats["gapebill_blue_maw"])
		lower_jaw = Node3D.new()
		lower_jaw.position = Vector3(0.0, -0.07, 0.14)
		head2.add_child(lower_jaw)
		_tp(lower_jaw, 0.13, 0.022, 0.42, Vector3(0.0, -0.02, 0.22), _mats["horn_dark"], Vector3(86.0, 0.0, 0.0), 10)
		_el(lower_jaw, Vector3(0.10, 0.04, 0.19), Vector3(0.0, 0.02, 0.18), _mats["gapebill_blue_maw"])
		for ti: int in range(-2, 3):
			_tp(lower_jaw, 0.014, 0.002, 0.055, Vector3(float(ti) * 0.036, 0.048, 0.18 + absf(float(ti)) * 0.03), _mats["horn_pale"])
		var tail2 := Node3D.new()
		tail2.position = Vector3(0.0, 1.02, -0.86)
		root.add_child(tail2)
		_el(tail2, Vector3(0.24, 0.20, 0.26), Vector3(0.0, -0.04, -0.06), _mats["gapebill_shag"], Vector3.ZERO, 12)
		_tp(tail2, 0.18, 0.03, 0.90, Vector3(0.0, -0.18, -0.44), _mats["gapebill_shag"], Vector3(-74.0, 0.0, 0.0))
		return {"root": root, "neck": neck2, "head": head2, "jaw": lower_jaw, "tail": tail2, "legs": legs, "kind": "gapebill", "stride_hz": 1.05}

	# `clubback`: Massive 4.5-ton armored 6-limbed elephantine browser with 3 girdle shields, spade snout & 4 dorsal display clubs
	root.name = "DryMarginClubback"
	_el(root, Vector3(0.76, 0.68, 1.42), Vector3(0.0, 1.48, -0.04), _mats["clubback_hide"], Vector3.ZERO, 20)
	# Overlapping armored dorsal carapace saddles over front, middle & rear limb girdles
	for gi: int in range(3):
		var gz: float = 0.76 - float(gi) * 0.78
		var gw: float = 0.72 if gi == 1 else 0.66
		_el(root, Vector3(gw, 0.52, 0.48), Vector3(0.0, 1.56, gz), _mats["clubback_spine"], Vector3.ZERO, 16)
		_el(root, Vector3(gw * 0.92, 0.42, 0.44), Vector3(0.0, 1.24, gz), _mats["clubback_hide"], Vector3.ZERO, 14)
	for row_c: int in range(3):
		var zz_c: float = 0.76 - float(row_c) * 0.78
		for sgn: float in [-1.0, 1.0]:
			var lp3 := Node3D.new()
			lp3.position = Vector3(sgn * 0.48, 1.18, zz_c)
			root.add_child(lp3)
			# Muscular shoulder/hip haunch -> upper thigh -> knee -> broad elephantine foot pad & 3 ivory nails
			_el(lp3, Vector3(0.24, 0.30, 0.26), Vector3(sgn * 0.06, -0.08, 0.0), _mats["clubback_hide"], Vector3.ZERO, 14)
			_tp(lp3, 0.18, 0.25, 0.56, Vector3(sgn * 0.11, -0.38, 0.03), _mats["clubback_hide"], Vector3(8.0, 0.0, sgn * 7.0), 12)
			_el(lp3, Vector3(0.18, 0.14, 0.19), Vector3(sgn * 0.14, -0.66, 0.05), _mats["clubback_spine"], Vector3.ZERO, 12)
			_tp(lp3, 0.21, 0.17, 0.52, Vector3(sgn * 0.14, -0.92, 0.02), _mats["clubback_hide"], Vector3(-5.0, 0.0, 0.0), 12)
			_el(lp3, Vector3(0.23, 0.09, 0.25), Vector3(sgn * 0.14, -1.14, 0.04), _mats["clubback_spine"], Vector3.ZERO, 12)
			for ni: int in [-1, 0, 1]:
				_el(lp3, Vector3(0.048, 0.045, 0.055), Vector3(sgn * 0.14 + float(ni) * 0.075, -1.15, 0.24), _mats["horn_pale"], Vector3.ZERO, 8)
			legs.append(lp3)
	# Dorsal fan of 4 tall club-ended heat-shedding / display spines
	for ci: int in range(4):
		var cpiv := Node3D.new()
		cpiv.position = Vector3(0.0, 2.04, 0.52 - float(ci) * 0.38)
		var base_pitch: float = -10.0 - float(ci) * 11.0
		cpiv.rotation_degrees = Vector3(base_pitch, 0.0, (float(ci % 2) * 2.0 - 1.0) * 11.0)
		cpiv.set_meta("base_pitch", base_pitch)
		root.add_child(cpiv)
		_tp(cpiv, 0.075, 0.042, 1.22, Vector3(0.0, 0.60, 0.0), _mats["clubback_spine"])
		_el(cpiv, Vector3(0.14, 0.23, 0.14), Vector3(0.0, 1.28, 0.0), _mats["clubback_spine"], Vector3.ZERO, 12)
		clubs.append(cpiv)
	var neck3 := Node3D.new()
	neck3.position = Vector3(0.0, 1.38, 1.24)
	root.add_child(neck3)
	_el(neck3, Vector3(0.42, 0.38, 0.34), Vector3(0.0, 0.02, 0.08), _mats["clubback_hide"], Vector3.ZERO, 14)
	var head3 := Node3D.new()
	head3.position = Vector3(0.0, -0.06, 0.34)
	neck3.add_child(head3)
	_el(head3, Vector3(0.33, 0.28, 0.38), Vector3.ZERO, _mats["clubback_hide"])
	# Broad horizontal rooting spade snout
	_el(head3, Vector3(0.37, 0.068, 0.33), Vector3(0.0, -0.10, 0.42), _mats["horn_dark"])
	_eyes(head3, 0.28, 0.06, 0.14, 0.038, "eye_amber")
	var tail3 := Node3D.new()
	tail3.position = Vector3(0.0, 1.34, -1.36)
	root.add_child(tail3)
	_el(tail3, Vector3(0.32, 0.26, 0.30), Vector3(0.0, -0.04, -0.06), _mats["clubback_hide"], Vector3.ZERO, 12)
	_tp(tail3, 0.22, 0.045, 1.25, Vector3(0.0, -0.26, -0.58), _mats["clubback_hide"], Vector3(-74.0, 0.0, 0.0))
	return {"root": root, "neck": neck3, "head": head3, "tail": tail3, "clubs": clubs, "legs": legs, "kind": "clubback", "stride_hz": 0.68}


# ==============================================================================
# 3. SAFE HABITAT PLACEMENT (LAND, CRAG, SHALLOWS, DEEP WATER, SKY & CANOPY)
# ==============================================================================

static func _sampler_slope_deg(sampler: RefCounted, px: float, pz: float) -> float:
	if sampler == null:
		return 0.0
	if sampler.has_method("slope_deg"):
		return float(sampler.call("slope_deg", px, pz))
	if sampler.has_method("terrain_normal"):
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz) as Vector3
		return rad_to_deg(acos(clampf(nrm.y, -1.0, 1.0)))
	return 0.0


static func find_habitat_point(
	sampler: RefCounted,
	habitat: String,
	cx: float,
	cz: float,
	min_depth_m: float = 0.35,
	max_slope_deg: float = 30.0
) -> Dictionary:
	if sampler == null:
		return {"ok": true, "pos": Vector3(cx, 0.0, cz), "water_h": -99999.0, "terrain_h": 0.0}
	var bx_v: Variant = sampler.get("core_box")
	var bx: Vector4 = bx_v as Vector4 if bx_v is Vector4 else Vector4(-900.0, -900.0, 900.0, 900.0)
	if cx < bx.x or cx > bx.z or cz < bx.y or cz > bx.w:
		bx = Vector4(cx - 260.0, cz - 260.0, cx + 260.0, cz + 260.0)

	# Canopy gibbons snap directly onto an existing nearby tree crown when available
	if habitat == "canopy":
		var crowns_v: Variant = sampler.get("existing_crowns")
		if crowns_v is PackedVector3Array and (crowns_v as PackedVector3Array).size() > 0:
			var crowns := crowns_v as PackedVector3Array
			var best_d2: float = INF
			var best_c := Vector3.ZERO
			for k: int in range(crowns.size()):
				var c: Vector3 = crowns[k]
				var dx: float = c.x - cx
				var dz_c: float = c.y - cz
				var d2: float = dx * dx + dz_c * dz_c
				if d2 < best_d2:
					best_d2 = d2
					best_c = c
			if best_d2 < 42.0 * 42.0:
				var th_c: float = float(sampler.call("terrain_h", best_c.x, best_c.y))
				var perch_h: float = clampf(best_c.z * 0.56, 3.6, 7.2)
				return {"ok": true, "pos": Vector3(best_c.x + 0.4, th_c + perch_h, best_c.y + 0.3), "water_h": -99999.0, "terrain_h": th_c}

	var radii: Array[float] = [0.0, 8.0, 18.0, 32.0, 52.0, 78.0, 115.0, 165.0, 230.0, 310.0, 410.0]
	for rad: float in radii:
		var steps: int = 1 if rad == 0.0 else (16 if rad <= 78.0 else 32)
		for si: int in range(steps):
			var ang: float = float(si) / float(steps) * TAU + 0.41
			var px: float = clampf(cx + cos(ang) * rad, bx.x + 12.0, bx.z - 12.0)
			var pz: float = clampf(cz + sin(ang) * rad, bx.y + 12.0, bx.w - 12.0)
			var th: float = float(sampler.call("terrain_h", px, pz))
			var wh: float = float(sampler.call("water_h", px, pz))
			if not is_finite(th):
				continue
			var sl: float = _sampler_slope_deg(sampler, px, pz)
			var depth: float = wh - th

			if habitat in ["deep_water", "shallow_water"]:
				var hi_d: float = 999.0 if habitat == "deep_water" else 4.5
				if is_finite(wh) and depth >= min_depth_m and depth <= hi_d:
					var swim_y: float = wh if habitat == "shallow_water" else (wh - minf(0.32, depth * 0.25))
					return {"ok": true, "pos": Vector3(px, swim_y, pz), "water_h": wh, "terrain_h": th}
			elif habitat == "sky":
				var base_y: float = maxf(th, wh if is_finite(wh) else th)
				return {"ok": true, "pos": Vector3(px, base_y + 34.0, pz), "water_h": wh, "terrain_h": th}
			elif habitat == "canopy":
				# Never float in empty air when no tree crown is nearby: ground cleanly on dry floor
				if (not is_finite(wh) or wh <= th - 0.15) and sl <= max_slope_deg:
					return {"ok": true, "pos": Vector3(px, th, pz), "water_h": wh, "terrain_h": th}
			else:
				if (not is_finite(wh) or wh <= th - 0.12) and sl <= max_slope_deg:
					return {"ok": true, "pos": Vector3(px, th, pz), "water_h": wh, "terrain_h": th}

	var fx: float = clampf(cx, bx.x + 12.0, bx.z - 12.0)
	var fz: float = clampf(cz, bx.y + 12.0, bx.w - 12.0)
	var fth: float = float(sampler.call("terrain_h", fx, fz))
	var fwh: float = float(sampler.call("water_h", fx, fz))
	if habitat in ["deep_water", "shallow_water"]:
		return {"ok": is_finite(fwh) and (fwh - fth >= 0.15), "pos": Vector3(fx, maxf(fth, fwh), fz), "water_h": fwh, "terrain_h": fth}
	return {"ok": true, "pos": Vector3(fx, maxf(fth, fwh if is_finite(fwh) else fth), fz), "water_h": fwh, "terrain_h": fth}


## Build an unparented prototype/instance dictionary for pooling (`XaFaunaWorld`) or immediate station placement.
func build_species_rig(species: String, variant_i: int = 0, soaring: bool = true) -> Dictionary:
	match species:
		"yak":
			return _build_yak()
		"plateau_kiang":
			return _build_plateau_kiang()
		"cloud_leopard":
			return _build_cloud_leopard()
		"bone_eater":
			return _build_bone_eater(soaring)
		"ice_lake_char", "lake_sturgeon", "giant_pike", "lotus_koi_carp":
			return _build_fish(species, variant_i)
		"lake_plesiosaur":
			return _build_lake_plesiosaur()
		"mandarin_teal":
			return _build_waterfowl(true)
		"lake_diver":
			return _build_waterfowl(false)
		"imperial_peafowl":
			return _build_imperial_peafowl()
		"cloud_gibbon":
			return _build_cloud_gibbon()
		"alpaca":
			return _build_alpaca_or_reindeer(false)
		"reindeer":
			return _build_alpaca_or_reindeer(true)
		"frost_trunker", "gapebill", "clubback":
			return _build_hexapod(species)
		"red_panda":
			return _serene.call("_build_red_panda") as Dictionary
		"shangri_crane":
			return _serene.call("_build_shangri_crane") as Dictionary
		"golden_takin":
			return _serene.call("_build_golden_takin") as Dictionary
		"cloud_musk_deer":
			return _serene.call("_build_cloud_musk_deer") as Dictionary
		_:
			return _serene.call("_build_eared_pheasant") as Dictionary


func spawn_perched_at(parent: Node3D, species: String, exact_pos: Vector3, yaw: float = 0.0, scale_k: float = 1.0) -> Node3D:
	if not SPECIES_CATALOG.has(species):
		return null
	var rig: Dictionary = build_species_rig(species, 0, false)
	var root := rig["root"] as Node3D
	_attach_inspect_pick(root, species)
	root.scale = Vector3.ONE * scale_k
	root.position = exact_pos
	root.rotation.y = yaw
	parent.add_child(root)
	rig["species"] = species
	rig["habitat"] = "canopy"
	rig["anchor"] = exact_pos
	rig["roam_r"] = 0.0
	rig["phase"] = fmod(absf(exact_pos.x * 0.67 + exact_pos.z * 1.13) + float(_actors.size()) * 1.39, TAU)
	rig["speed"] = 0.0
	_actors.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


func spawn_species(
	parent: Node3D,
	sampler: RefCounted,
	species: String,
	wx: float,
	wz: float,
	yaw: float = 0.0,
	roam_radius: float = 6.5,
	scale_k: float = 1.0,
	variant_i: int = 0
) -> Node3D:
	if not SPECIES_CATALOG.has(species):
		return null
	var info: Dictionary = SPECIES_CATALOG[species]
	var habitat: String = str(info.get("habitat", "land"))
	var min_d: float = float(info.get("min_depth_m", 0.30))
	var max_sl: float = float(info.get("max_slope_deg", 30.0))

	if species in DELEGATED_SERENE and _serene != null:
		var sn: Node3D = _serene.call("spawn_serene_species", parent, sampler, species, wx, wz, yaw, roam_radius, scale_k) as Node3D
		if sn != null:
			_attach_inspect_pick(sn, species)
			species_counts[species] = int(species_counts.get(species, 0)) + 1
		return sn

	var hit: Dictionary = find_habitat_point(sampler, habitat, wx, wz, min_d, max_sl)
	if not bool(hit.get("ok", false)):
		return null
	var pos: Vector3 = hit["pos"] as Vector3
	if species in ["lake_plesiosaur", "mandarin_teal", "lake_diver"]:
		pos.y = float(hit.get("water_h", pos.y))
	elif species in ["ice_lake_char", "lake_sturgeon", "giant_pike", "lotus_koi_carp"]:
		var wh_s: float = float(hit.get("water_h", pos.y))
		var th_s: float = float(hit.get("terrain_h", pos.y - 0.5))
		var sub_off: float = 0.28 if species == "lotus_koi_carp" else (0.55 if species == "lake_sturgeon" else 0.34)
		pos.y = clampf(wh_s - sub_off, th_s + 0.14, wh_s - 0.12)

	var soaring: bool = (species == "bone_eater" and roam_radius >= 6.0)
	if species == "bone_eater" and not soaring:
		var hit_g: Dictionary = find_habitat_point(sampler, "crag", wx, wz, 0.0, 50.0)
		pos = hit_g["pos"] as Vector3

	var rig: Dictionary = build_species_rig(species, variant_i, soaring)
	var root := rig["root"] as Node3D
	_attach_inspect_pick(root, species)
	root.scale = Vector3.ONE * scale_k
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)

	rig["species"] = species
	rig["habitat"] = habitat
	rig["anchor"] = pos
	rig["roam_r"] = maxf(0.0, roam_radius)
	rig["phase"] = fmod(absf(wx * 0.67 + wz * 1.13) + float(_actors.size()) * 1.39, TAU)
	rig["speed"] = 5.5 if soaring else (1.1 if species == "plateau_kiang" else (0.55 if habitat in ["deep_water", "shallow_water"] else 0.45))
	_actors.append(rig)
	species_counts[species] = int(species_counts.get(species, 0)) + 1
	return root


# ==============================================================================
# 4. PER-FRAME GAIT, DISPLAY FAN, AQUATIC S-WAVE, SOARING & JAW ANIMATION
# ==============================================================================

static func pose_rig_at_time(rig: Dictionary, t: float, walk_w: float) -> void:
	var kind: String = str(rig.get("kind", "quad"))
	var hz: float = float(rig.get("stride_hz", 1.5))
	var legs: Array = rig.get("legs", [])
	var neck := rig.get("neck") as Node3D
	var head := rig.get("head") as Node3D
	var tail := rig.get("tail") as Node3D

	if kind in ["quad", "quad_stalk", "clubback"] and legs.size() == 4:
		var sw: float = sin(t * TAU * hz) * 0.34 * walk_w
		(legs[0] as Node3D).rotation.x = sw
		(legs[3] as Node3D).rotation.x = sw
		(legs[1] as Node3D).rotation.x = -sw
		(legs[2] as Node3D).rotation.x = -sw
	elif kind in ["hexapod", "clubback"] and legs.size() == 6:
		var sw6: float = sin(t * TAU * hz) * 0.28 * walk_w
		for li: int in range(6):
			var sgn6: float = 1.0 if (li in [0, 3, 4]) else -1.0
			(legs[li] as Node3D).rotation.x = sw6 * sgn6
	elif kind == "gapebill" and legs.size() == 4:
		var swg: float = sin(t * TAU * hz) * 0.30 * walk_w
		(legs[0] as Node3D).rotation.x = swg
		(legs[3] as Node3D).rotation.x = swg
		(legs[1] as Node3D).rotation.x = -swg
		(legs[2] as Node3D).rotation.x = -swg
		var jaw := rig.get("jaw") as Node3D
		if jaw != null:
			var gape: float = (0.72 + 0.28 * sin(t * 1.5)) if float(rig.get("roam_r", 4.0)) <= 0.6 else smoothstep(0.45, 0.85, sin(t * 0.85))
			jaw.rotation.x = gape * 0.54
	elif kind == "peafowl":
		if legs.size() == 2:
			var swp: float = sin(t * TAU * hz) * 0.32 * walk_w
			(legs[0] as Node3D).rotation.x = swp
			(legs[1] as Node3D).rotation.x = -swp
		var always_display: bool = float(rig.get("roam_r", 4.0)) <= 0.25
		var fan_k: float = (0.94 + 0.06 * sin(t * 1.4)) if always_display else ((1.0 - walk_w) * smoothstep(-0.15, 0.45, sin(t * 0.42)))
		if tail != null:
			tail.rotation.x = lerpf(0.10, 1.32, fan_k)
		var plumes: Array = rig.get("plumes", [])
		for pv: Variant in plumes:
			var pn := pv as Node3D
			var u_f: float = float(pn.get_meta("fan_u", 0.0))
			pn.rotation.y = u_f * lerpf(0.10, 1.34, fan_k)
			pn.rotation.z = sin(t * 7.5) * 0.025 * fan_k
	elif kind == "soarer":
		var wings: Array = rig.get("wings", [])
		var flap: float = sin(t * 2.6) * 0.14 * maxf(0.0, sin(t * 0.35))
		if wings.size() == 2:
			(wings[0] as Node3D).rotation.z = -flap - 0.05
			(wings[1] as Node3D).rotation.z = flap + 0.05
	elif kind == "swimmer":
		if tail != null:
			tail.rotation.y = sin(t * TAU * hz) * 0.32
		if head != null:
			head.rotation.y = -sin(t * TAU * hz) * 0.10
	elif kind == "plesiosaur":
		for li_p: int in range(legs.size()):
			var ph_p: float = 0.0 if li_p < 2 else 1.4
			(legs[li_p] as Node3D).rotation.z = sin(t * TAU * hz + ph_p) * 0.24 * (1.0 if (li_p % 2 == 1) else -1.0)
		if neck != null:
			neck.rotation.y = sin(t * 0.55) * 0.22
			neck.rotation.x = sin(t * 0.40) * 0.08
	elif kind == "gibbon":
		var arms: Array = rig.get("arms", [])
		if arms.size() == 2:
			(arms[0] as Node3D).rotation.x = -0.35 + sin(t * 1.4) * 0.22
			(arms[1] as Node3D).rotation.x = -0.35 - sin(t * 1.4) * 0.22
		if head != null:
			var call_k: float = maxf(0.0, sin(t * 0.7))
			head.rotation.x = -call_k * 0.35
			head.rotation.y = sin(t * 1.1) * 0.25

	if kind == "clubback":
		var clubs: Array = rig.get("clubs", [])
		for cv: Variant in clubs:
			var cn := cv as Node3D
			var bp: float = float(cn.get_meta("base_pitch", -20.0))
			cn.rotation_degrees.x = bp + sin(t * 3.8) * 4.5 * (1.0 - walk_w)

	if neck != null and kind not in ["plesiosaur", "swimmer"]:
		neck.rotation.x = (0.22 + 0.08 * sin(t * 1.6)) * (1.0 - walk_w)
	if head != null and kind not in ["swimmer", "gibbon"]:
		head.rotation.y = sin(t * 1.05) * 0.22
	if tail != null and kind not in ["peafowl", "swimmer"]:
		tail.rotation.y = sin(t * 1.75) * 0.20


func step(dt: float, sampler: RefCounted) -> void:
	_clock += dt
	if _serene != null:
		_serene.call("step", dt, sampler)
	for rig: Dictionary in _actors:
		var root := rig.get("root") as Node3D
		if root == null or not is_instance_valid(root):
			continue
		var ph: float = float(rig["phase"])
		var t: float = _clock + ph * 2.9
		var rr: float = float(rig["roam_r"])
		var hab: String = str(rig["habitat"])
		var anc: Vector3 = rig["anchor"] as Vector3
		var walk_w: float = 0.0

		if hab == "sky" and rr > 1.0:
			walk_w = 1.0
			var ang_s: float = ph + _clock * (float(rig["speed"]) / maxf(rr, 12.0))
			var nx_s: float = anc.x + cos(ang_s) * rr
			var nz_s: float = anc.z + sin(ang_s) * (rr * 0.78)
			var ny_s: float = anc.y + sin(t * 0.45) * 3.2
			var dv_s := Vector2(nx_s - root.position.x, nz_s - root.position.z)
			if dv_s.length_squared() > 1e-4:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(dv_s.x, dv_s.y), clampf(dt * 2.5, 0.0, 1.0))
				root.rotation.z = -0.18
			root.position = Vector3(nx_s, ny_s, nz_s)
		elif hab in ["deep_water", "shallow_water"] and rr > 0.4:
			walk_w = 1.0
			var ang_w: float = ph + _clock * (float(rig["speed"]) / maxf(rr, 2.5)) * 0.55
			var nx_w: float = anc.x + cos(ang_w) * rr
			var nz_w: float = anc.z + sin(ang_w * 1.5) * (rr * 0.68)
			var ok_swim: bool = true
			var ny_w: float = anc.y
			if sampler != null:
				var th_w: float = float(sampler.call("terrain_h", nx_w, nz_w))
				var wh_w: float = float(sampler.call("water_h", nx_w, nz_w))
				ok_swim = is_finite(wh_w) and (wh_w - th_w >= 0.22)
				if ok_swim:
					var sp_w: String = str(rig["species"])
					if sp_w in ["lake_plesiosaur", "mandarin_teal", "lake_diver"]:
						ny_w = wh_w + sin(t * 1.4) * 0.015
					else:
						ny_w = clampf(wh_w - (wh_w - anc.y), th_w + 0.14, wh_w - 0.08)
			if ok_swim:
				var dv_w := Vector2(nx_w - root.position.x, nz_w - root.position.z)
				if dv_w.length_squared() > 1e-5:
					root.rotation.y = lerp_angle(root.rotation.y, atan2(dv_w.x, dv_w.y), clampf(dt * 3.0, 0.0, 1.0))
				root.position = Vector3(nx_w, ny_w, nz_w)
		elif hab != "canopy" and rr > 0.4:
			var cyc: float = fmod(t * 0.15, 1.0)
			walk_w = smoothstep(0.0, 0.08, cyc) * (1.0 - smoothstep(0.48, 0.56, cyc))
			if cyc < 0.56 and sampler != null:
				var ang_l: float = ph + _clock * (float(rig["speed"]) / maxf(rr, 2.5)) * 0.42
				var nx_l: float = anc.x + cos(ang_l) * rr
				var nz_l: float = anc.z + sin(ang_l) * (rr * 0.72)
				var th_l: float = float(sampler.call("terrain_h", nx_l, nz_l))
				var wh_l: float = float(sampler.call("water_h", nx_l, nz_l))
				var sl_l: float = _sampler_slope_deg(sampler, nx_l, nz_l)
				if is_finite(th_l) and (not is_finite(wh_l) or wh_l <= th_l - 0.08) and sl_l <= 34.0:
					var dv_l := Vector2(nx_l - root.position.x, nz_l - root.position.z)
					if dv_l.length_squared() > 1e-4:
						root.rotation.y = lerp_angle(root.rotation.y, atan2(dv_l.x, dv_l.y), clampf(dt * 3.2, 0.0, 1.0))
					root.position = Vector3(nx_l, th_l, nz_l)

		pose_rig_at_time(rig, t, walk_w)
