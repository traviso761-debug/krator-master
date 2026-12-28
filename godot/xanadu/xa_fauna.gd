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
const GhFauna := preload("res://godshearth/gh_fauna.gd")

const DELEGATED_SERENE := ["shangri_crane", "red_panda", "cloud_musk_deer", "eared_pheasant", "golden_takin"]
const DELEGATED_GH_HEXAPODS := ["fin_mouse", "fin_owl", "hearth_stalker", "sinter_strider", "cinder_crawler", "cavern_leaper"]

const RIGGED := {"yak": "yak"}      # species -> KratorCaravanSpawner.FAUNA_SPECS key
const RIG_ANIM_M := 120.0
var use_rigs := false                # spawn_perched_at takes the skinned animals (the Oidong villages' yards)

const XANADU_SPECIES: Array[String] = [
	"yak", "plateau_kiang", "cloud_leopard", "bone_eater", "ice_lake_char",
	"lake_plesiosaur", "lake_sturgeon", "giant_pike", "lake_diver",
	"frost_trunker", "gapebill", "clubback", "alpaca", "reindeer",
	"imperial_peafowl", "lotus_koi_carp", "cloud_gibbon", "mandarin_teal",
	"shangri_crane", "red_panda", "cloud_musk_deer", "eared_pheasant", "golden_takin",
]

## Canonical [G data]-compatible 41-species Xanadu-Sphere catalog covering all 5 contiguous biomes:
##   `xanadu` (poly 1), `opalvalley` (poly 2), `oidong` (poly 3), `godshearth` (poly 5), `highrift` (poly 7).
const SPECIES_CATALOG: Dictionary = {
	"yak": {
		"name": "Xanadu Yak", "kit_key": "yak", "role": "grazer", "domestic": true,
		"biomes": ["xanadu", "opalvalley", "oidong", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-600.0, 5400.0], "max_slope_deg": 30.0, "herd": [4, 14], "mass_kg": 480.0,
		"bestiary_family": "grazer", "box": [1.25, 1.44, 2.70],
		"yields": {"meat": 160.0, "milk": 1.6, "hide": 3.6, "wool": 0.6, "hair": 1.5},
		"stations": ["steppe", "ranges"],
		"notes": "Shaggy dark-brown and dun beast of the Vale farms, Oidong monastic dairies, and high passes; gives rich butter-tea milk, shawl down, and draught power.",
	},
	"plateau_kiang": {
		"name": "Plateau Kiang", "kit_key": "plateau-kiang", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "opalvalley", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [400.0, 5600.0], "max_slope_deg": 25.0, "herd": [5, 18], "mass_kg": 350.0,
		"bestiary_family": "equid", "box": [0.75, 1.58, 2.35],
		"yields": {"meat": 150.0, "hide": 2.0},
		"stations": ["steppe", "ranges"],
		"notes": "Wild chestnut plateau ass with dark dorsal stripe and white belly; gallops in the thin upland air in mare-led bands.",
	},
	"cloud_leopard": {
		"name": "Xanadu Cloud Leopard", "kit_key": "cloud-leopard", "role": "predator", "domestic": false,
		"biomes": ["xanadu", "opalvalley", "highrift"], "temperament": "aggressive", "aggression": 0.65,
		"diet": "carnivore", "habitat": "crag", "activity": "crepuscular",
		"elev_m": [600.0, 5800.0], "max_slope_deg": 44.0, "herd": [1, 2], "mass_kg": 60.0,
		"bestiary_family": "cat", "box": [0.46, 0.96, 2.45],
		"prey": ["plateau_kiang", "cloud_musk_deer", "golden_takin", "opal_tahr", "alpaca", "reindeer"],
		"yields": {"meat": 22.0, "hide": 1.2},
		"stations": ["cloud", "ranges", "descent"],
		"notes": "Pale cloud-blotched ambush hunter of the Xanadu, Opal Valley, and High Rift crags (never crosses into Oidong).",
	},
	"bone_eater": {
		"name": "Bearded Bone-Eater", "kit_key": "bone-eater", "role": "flyer", "domestic": false,
		"biomes": ["xanadu", "opalvalley", "oidong", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "carnivore", "habitat": "sky", "activity": "diurnal",
		"elev_m": [900.0, 6800.0], "max_slope_deg": 65.0, "herd": [1, 3], "mass_kg": 6.5,
		"bestiary_family": "small", "box": [2.50, 0.90, 1.70],
		"yields": {"meat": 2.0, "feathers": 0.4},
		"stations": ["ranges", "gills", "descent"],
		"notes": "Vulture-sized bearded cliff raptor (lammergeier) of the plateau scarps and sky-burial ledges; harmless marrow-bone scavenger.",
	},
	"ice_lake_char": {
		"name": "Ice-Lake Char", "kit_key": "ice-lake-char", "role": "water", "domestic": false,
		"biomes": ["xanadu", "opalvalley", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "carnivore", "habitat": "deep_water", "min_depth_m": 0.55, "activity": "diurnal",
		"elev_m": [-1900.0, 5600.0], "max_slope_deg": 90.0, "herd": [5, 14], "mass_kg": 12.0,
		"bestiary_family": "small", "box": [0.35, 0.30, 1.15],
		"yields": {"fish": 8.0},
		"stations": ["floor", "descent", "steppe"],
		"notes": "Red-bellied, cream-spotted cold-water salmonid of the Xanadu lakes, Opal Valley tarns, and Oidong/High Rift headstreams.",
	},
	"lake_plesiosaur": {
		"name": "Lake Plesiosaur", "kit_key": "lake-plesiosaur", "role": "water", "domestic": false,
		"biomes": ["xanadu"], "temperament": "defensive", "aggression": 0.25,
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
		"biomes": ["xanadu"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "deep_water", "min_depth_m": 1.10, "activity": "cathemeral",
		"elev_m": [-1900.0, 2400.0], "max_slope_deg": 90.0, "herd": [2, 5], "mass_kg": 150.0,
		"bestiary_family": "small", "box": [0.75, 0.55, 2.95],
		"yields": {"fish": 70.0, "roe": 8.5, "hide": 1.0},
		"stations": ["floor"],
		"notes": "Century-old scute-armoured bottom cruiser with shovel snout and barbels; its roe is the great delicacy of Erehwon and Pher.",
	},
	"giant_pike": {
		"name": "Giant Reed-Pike", "kit_key": "giant-pike", "role": "water", "domestic": false,
		"biomes": ["xanadu"], "temperament": "skittish", "aggression": 0.0,
		"diet": "carnivore", "habitat": "shallow_water", "min_depth_m": 0.45, "activity": "diurnal",
		"elev_m": [-1900.0, 2400.0], "max_slope_deg": 90.0, "herd": [1, 3], "mass_kg": 45.0,
		"bestiary_family": "small", "box": [0.45, 0.42, 1.85],
		"yields": {"fish": 25.0},
		"stations": ["floor", "steppe"],
		"notes": "Man-length mottled green ambush pike lurking motionless among lotus stems and reed beds.",
	},
	"lake_diver": {
		"name": "Crested Lake Diver", "kit_key": "lake-diver", "role": "water", "domestic": false,
		"biomes": ["xanadu", "opalvalley"], "temperament": "skittish", "aggression": 0.0,
		"diet": "carnivore", "habitat": "shallow_water", "min_depth_m": 0.30, "activity": "diurnal",
		"elev_m": [-1900.0, 3800.0], "max_slope_deg": 90.0, "herd": [2, 6], "mass_kg": 1.4,
		"bestiary_family": "small", "box": [0.36, 0.52, 0.78],
		"yields": {"meat": 0.6, "eggs": 5.0},
		"stations": ["floor", "descent"],
		"notes": "Chestnut-collared crested diving bird whose chicks ride on its back across the Xanadu and terraced Opal Valley lakes.",
	},
	"frost_trunker": {
		"name": "Woolly Frost Trunker", "kit_key": "frost-trunker", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "opalvalley", "godshearth", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal", "legs": 6,
		"elev_m": [2800.0, 6400.0], "max_slope_deg": 34.0, "herd": [3, 9], "mass_kg": 160.0,
		"bestiary_family": "grazer", "box": [1.55, 1.05, 2.05],
		"yields": {"meat": 60.0, "wool": 3.0},
		"stations": ["ranges", "gills"],
		"notes": "Stocky yak-furred six-limbed browser of the cold plateaus; crops frost-cushions and sleeps on warm Hearth coal-moss discs on frosty nights.",
	},
	"gapebill": {
		"name": "Highland Gapebill", "kit_key": "gapebill", "role": "predator", "domestic": false,
		"biomes": ["xanadu", "highrift"], "temperament": "aggressive", "aggression": 0.82,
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
		"biomes": ["xanadu"], "temperament": "defensive", "aggression": 0.15,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal", "legs": 6,
		"elev_m": [200.0, 3600.0], "max_slope_deg": 24.0, "herd": [2, 6], "mass_kg": 4500.0,
		"bestiary_family": "armoured", "box": [3.20, 3.60, 5.40],
		"yields": {"meat": 1500.0},
		"stations": ["steppe", "descent"],
		"notes": "Massive smooth-skinned six-limbed browser of Xanadu's dry rain-shadow spurs carrying a dorsal fan of four club-ended display spines.",
	},
	"alpaca": {
		"name": "Plateau Alpaca", "kit_key": "alpaca", "role": "grazer", "domestic": true,
		"biomes": ["xanadu", "oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [600.0, 5000.0], "max_slope_deg": 28.0, "herd": [5, 16], "mass_kg": 70.0,
		"bestiary_family": "grazer", "box": [0.60, 1.55, 1.75],
		"yields": {"meat": 30.0, "hide": 0.9, "wool": 3.0},
		"stations": ["steppe", "ranges"],
		"notes": "Fine-fleeced long-necked camelid kept around Xanadu and Oidong upland monasteries and tea granges.",
	},
	"reindeer": {
		"name": "Highland Reindeer", "kit_key": "reindeer", "role": "grazer", "domestic": true,
		"biomes": ["xanadu", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [1600.0, 5300.0], "max_slope_deg": 30.0, "herd": [5, 18], "mass_kg": 120.0,
		"bestiary_family": "grazer", "box": [0.95, 1.85, 2.05],
		"yields": {"meat": 60.0, "milk": 1.5, "hide": 1.6, "horn": 3.0},
		"stations": ["cloud", "ranges"],
		"notes": "Antlered lichen-following highland deer herded on the cold northern benches toward God's Hearth and High Rift coulees.",
	},
	"imperial_peafowl": {
		"name": "Xanadu Imperial Peafowl", "kit_key": "imperial-peafowl", "role": "grazer", "domestic": false,
		"biomes": ["xanadu"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "garden_settlement", "activity": "diurnal",
		"elev_m": [-1900.0, 2600.0], "max_slope_deg": 26.0, "herd": [2, 7], "mass_kg": 5.2,
		"bestiary_family": "small", "box": [1.45, 1.25, 2.15],
		"yields": {"meat": 2.0, "plumes": 0.35, "eggs": 8.0},
		"stations": ["steppe", "floor", "descent"],
		"notes": "Courtly sapphire-breasted peafowl of the Vale groves and palace terraces; fans an 11-plume emerald-bronze train studded with cobalt-gold ocelli.",
	},
	"lotus_koi_carp": {
		"name": "Imperial Brocade & Lotus Carp", "kit_key": "lotus-koi-carp", "role": "water", "domestic": false,
		"biomes": ["xanadu"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "shallow_water", "min_depth_m": 0.25, "activity": "diurnal",
		"elev_m": [-1900.0, 3200.0], "max_slope_deg": 90.0, "herd": [6, 18], "mass_kg": 4.5,
		"bestiary_family": "small", "box": [0.24, 0.22, 0.74],
		"yields": {"fish": 2.8},
		"stations": ["floor", "descent", "steppe"],
		"notes": "Calico cinnabar-ivory, imperial-gold, and celadon brocade carp schooling beneath floating lotus pads in quiet Xanadu bays.",
	},
	"cloud_gibbon": {
		"name": "Silken Cloud-Gibbon", "kit_key": "silken-gibbon", "role": "arboreal", "domestic": false,
		"biomes": ["xanadu"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "canopy", "activity": "diurnal",
		"elev_m": [-1900.0, 3100.0], "max_slope_deg": 42.0, "herd": [2, 5], "mass_kg": 8.5,
		"bestiary_family": "ape", "box": [0.55, 0.92, 0.65],
		"yields": {"meat": 3.0},
		"stations": ["floor", "cloud", "descent"],
		"notes": "Cream-browed golden and charcoal canopy ape swinging among arch-hornbeam, wisteria, and lotus-trumpet boughs.",
	},
	"mandarin_teal": {
		"name": "Jade-Winged Mandarin Duck", "kit_key": "mandarin-duck", "role": "water", "domestic": false,
		"biomes": ["xanadu"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "shallow_water", "min_depth_m": 0.20, "activity": "diurnal",
		"elev_m": [-1900.0, 2900.0], "max_slope_deg": 90.0, "herd": [2, 8], "mass_kg": 0.9,
		"bestiary_family": "small", "box": [0.28, 0.34, 0.48],
		"yields": {"meat": 0.45, "eggs": 10.0},
		"stations": ["floor", "steppe", "descent"],
		"notes": "Jewel-toned waterfowl with jade speculum, white eye-crescents, and twin upright amber-orange sail-vanes.",
	},
	"shangri_crane": {
		"name": "Shangri-La Crane", "kit_key": "shangri-crane", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "oidong", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-1900.0, 4600.0], "max_slope_deg": 24.0, "herd": [2, 8], "mass_kg": 6.2,
		"bestiary_family": "small", "box": [0.45, 1.48, 0.85],
		"yields": {"meat": 2.4, "plumes": 0.25},
		"stations": ["steppe", "floor", "descent"],
		"notes": "Graceful 1.48 m pearl-and-slate wading crane with scarlet velvet crown cap, shared across Xanadu, Oidong, and High Rift.",
	},
	"red_panda": {
		"name": "Cloud-Bamboo Red Panda", "kit_key": "red-panda", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [-1400.0, 4100.0], "max_slope_deg": 34.0, "herd": [1, 3], "mass_kg": 5.8,
		"bestiary_family": "small", "box": [0.32, 0.42, 0.95],
		"yields": {"hide": 0.3},
		"stations": ["floor", "cloud", "descent"],
		"notes": "Russet-cinnamon bamboo forager with cream cheek badges and 7-ring plush tail.",
	},
	"cloud_musk_deer": {
		"name": "Tufted Cloud Musk-Deer", "kit_key": "cloud-musk-deer", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [-1500.0, 4400.0], "max_slope_deg": 32.0, "herd": [2, 6], "mass_kg": 16.0,
		"bestiary_family": "grazer", "box": [0.35, 0.86, 0.92],
		"yields": {"meat": 7.5, "hide": 0.6},
		"stations": ["steppe", "floor", "cloud", "gills"],
		"notes": "Dappled chestnut-and-fawn forest browser with tiny ivory herbivore tusks and liquid-dark eyes.",
	},
	"eared_pheasant": {
		"name": "Imperial White-Eared Pheasant", "kit_key": "eared-pheasant", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "omnivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [-1600.0, 4900.0], "max_slope_deg": 34.0, "herd": [2, 8], "mass_kg": 2.4,
		"bestiary_family": "small", "box": [0.32, 0.48, 0.88],
		"yields": {"meat": 1.2, "plumes": 0.15, "eggs": 9.0},
		"stations": ["steppe", "floor", "cloud", "descent", "ranges", "gills"],
		"notes": "Pearl-silver and burnished-copper pheasant with scarlet cheek wattles, crisp white ear-tufts, and sweeping 7-plume tail.",
	},
	"golden_takin": {
		"name": "Golden Cloud-Takin", "kit_key": "golden-takin", "role": "grazer", "domestic": false,
		"biomes": ["xanadu", "oidong", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [1400.0, 5800.0], "max_slope_deg": 38.0, "herd": [3, 10], "mass_kg": 310.0,
		"bestiary_family": "grazer", "box": [0.76, 1.38, 1.85],
		"yields": {"meat": 135.0, "hide": 2.4, "wool": 1.1, "horn": 1.8},
		"stations": ["cloud", "ranges", "gills"],
		"notes": "Deep-chested golden-ochre Himalayan cliff browser with Roman nose and hooked crescent horns.",
	},

	# --- G. OPAL VALLEY ENDEMICS & RIFT-MOUTH GLIDER (`biomes/opalvalley/PLAN.md` §7) ---
	"opal_tahr": {
		"name": "Opal Tahr", "kit_key": "opal-tahr", "role": "grazer", "domestic": false,
		"biomes": ["opalvalley"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "crag", "activity": "diurnal",
		"elev_m": [220.0, 4200.0], "max_slope_deg": 42.0, "herd": [3, 9], "mass_kg": 95.0,
		"bestiary_family": "grazer", "box": [0.64, 1.26, 1.56],
		"yields": {"meat": 42.0, "hide": 1.4, "opal_wool": 2.2},
		"stations": ["upperbed", "middlebed", "lowerbed"],
		"notes": "Sinter-ledge goat-antelope whose self-sharpening teeth browse silica-armoured opaline foliage; ingested silica sheathes its cascading guard hairs in teal-to-violet iridescence.",
	},
	"opal_mussel": {
		"name": "Opal Mussel Bed", "kit_key": "opal-mussel", "role": "water", "domestic": false,
		"biomes": ["opalvalley"], "temperament": "docile", "aggression": 0.0,
		"diet": "filter_feeder", "habitat": "shallow_water", "min_depth_m": 0.05, "activity": "cathemeral",
		"elev_m": [20.0, 3100.0], "max_slope_deg": 90.0, "herd": [3, 8], "mass_kg": 2.6,
		"bestiary_family": "small", "box": [0.68, 0.34, 0.68],
		"yields": {"fish": 0.9, "shell_nacre": 1.2, "opal_pearl": 0.08},
		"stations": ["upperbed", "middlebed", "lowerbed", "riftmouth"],
		"notes": "Filter-feeding sinter-lake freshwater bivalve colony laying fire-flashing opaline nacre and rare iridescent opal pearls across Opal Valley's ten terraced lakes.",
	},
	"opal_damselfly": {
		"name": "Prism-Wing Sinter Damselfly", "kit_key": "opal-damselfly", "role": "flyer", "domestic": false,
		"biomes": ["opalvalley"], "temperament": "docile", "aggression": 0.0,
		"diet": "carnivore", "habitat": "flutter", "activity": "diurnal",
		"elev_m": [20.0, 2200.0], "max_slope_deg": 60.0, "herd": [3, 9], "mass_kg": 0.25,
		"bestiary_family": "small", "box": [0.46, 0.24, 0.52],
		"yields": {"shell_nacre": 0.05},
		"stations": ["middlebed", "lowerbed", "riftmouth"],
		"notes": "Jewel-bodied metallic-teal and amethyst four-winged giant damselfly hovering above warm lower-terrace sinter pools and cataract spray.",
	},
	"lamp_glider": {
		"name": "Rift Lamp-Glider", "kit_key": "lamp-glider", "role": "flyer", "domestic": false,
		"biomes": ["opalvalley"], "temperament": "skittish", "aggression": 0.0, "legs": 6,
		"diet": "omnivore", "habitat": "flutter", "activity": "nocturnal",
		"elev_m": [-2200.0, 420.0], "max_slope_deg": 60.0, "herd": [2, 5], "mass_kg": 3.4,
		"bestiary_family": "small", "box": [1.18, 0.42, 1.25],
		"yields": {"hide": 0.4},
		"stations": ["riftmouth"],
		"notes": "Masked six-limbed Rift patagium glider reaching up into Opal Valley's +60 m Rift-mouth cataract gorge at dusk with five cyan dorsal photophores.",
	},

	# --- H. OIDONG CANONICAL PEACEFUL ENDEMICS & APIARY GUILD (`biomes/oidong/NOTES.md` — strict `aggression == 0.0`) ---
	"moon_bear": {
		"name": "Oidong Moon Bear", "kit_key": "moon-bear", "role": "grazer", "domestic": false,
		"biomes": ["oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [1100.0, 3900.0], "max_slope_deg": 32.0, "herd": [1, 2], "mass_kg": 135.0,
		"bestiary_family": "grazer", "box": [0.86, 1.15, 1.78],
		"yields": {"hide": 2.4},
		"stations": ["lotus-mirror", "valley"],
		"notes": "Docile fruit-, cherry-, fig-, and lotus-seed-browsing black bear with shaggy cheek ruff and cream chest V-crescent; ambles peacefully past Oidong pilgrims (aggression 0).",
	},
	"pool_deer": {
		"name": "Oidong Pool Deer", "kit_key": "pool-deer", "role": "grazer", "domestic": false,
		"biomes": ["oidong"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "crepuscular",
		"elev_m": [1100.0, 3600.0], "max_slope_deg": 28.0, "herd": [2, 5], "mass_kg": 19.0,
		"bestiary_family": "grazer", "box": [0.38, 0.90, 1.04],
		"yields": {"meat": 8.0, "hide": 0.7},
		"stations": ["lotus-mirror", "valley"],
		"notes": "Tuskless fawn-grey Oidong water deer dappled with pastel pearl-lilac sheen; wades shallow mirror pools to nibble giant lotus pads.",
	},
	"mist_crane": {
		"name": "Oidong Mist Crane", "kit_key": "mist-crane", "role": "flyer", "domestic": false,
		"biomes": ["oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "land", "activity": "diurnal",
		"elev_m": [1100.0, 4500.0], "max_slope_deg": 24.0, "herd": [2, 7], "mass_kg": 5.8,
		"bestiary_family": "small", "box": [0.46, 1.52, 0.88],
		"yields": {"plumes": 0.3},
		"stations": ["lotus-mirror", "valley", "hearths"],
		"notes": "Sacred white and misty pearl-grey crane with soft rose-blush crown; pairs dance on Oidong gravel flats and glide in lines over dawn pool mist.",
	},
	"petal_moth": {
		"name": "Blossom Petal-Moth", "kit_key": "petal-moth", "role": "flyer", "domestic": false,
		"biomes": ["oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "flutter", "activity": "crepuscular",
		"elev_m": [1100.0, 3700.0], "max_slope_deg": 45.0, "herd": [4, 10], "mass_kg": 0.12,
		"bestiary_family": "small", "box": [0.34, 0.22, 0.38],
		"yields": {"silk": 0.08},
		"stations": ["lotus-mirror", "valley"],
		"notes": "Blush-pink and blossom-white 28 cm swallowtail silk-moth whose dusk swarms over cherry groves read as petals drifting upward to lotus-trumpet nectar.",
	},
	"lotus_carp": {
		"name": "Pastel Oidong Lotus Carp", "kit_key": "lotus-carp", "role": "water", "domestic": false,
		"biomes": ["oidong"], "temperament": "docile", "aggression": 0.0,
		"diet": "omnivore", "habitat": "shallow_water", "min_depth_m": 0.50, "activity": "diurnal",
		"elev_m": [900.0, 3600.0], "max_slope_deg": 90.0, "herd": [6, 16], "mass_kg": 4.8,
		"bestiary_family": "small", "box": [0.25, 0.23, 0.76],
		"yields": {"fish": 3.0},
		"stations": ["lotus-mirror", "valley"],
		"notes": "Cream, peach-blossom, and misty-slate feral monastery carp rising at a pilgrim's footfall beneath giant lotus pads.",
	},
	"giant_honeybee": {
		"name": "Terrace Giant Honeybee", "kit_key": "giant-honeybee", "role": "flyer", "domestic": true,
		"biomes": ["oidong", "xanadu"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "flutter", "activity": "diurnal",
		"elev_m": [-600.0, 3900.0], "max_slope_deg": 50.0, "herd": [4, 12], "mass_kg": 0.08,
		"bestiary_family": "small", "box": [0.28, 0.20, 0.28],
		"yields": {"honey": 0.85, "wax": 0.22},
		"stations": ["lotus-mirror", "valley"],
		"notes": "Docile stingless-bred Himalayan monastery terrace honeybee furnishing the Order of Historians' honey and altar-lamp beeswax.",
	},

	# --- I. HIGH RIFT CHASM & MINERAL-POOL SPECIALISTS (`highrift/gjar`, `wedge`, `valley`, `mirror`) ---
	"colonnade_pika": {
		"name": "Basalt-Colonnade Rock Pika", "kit_key": "colonnade-pika", "role": "grazer", "domestic": false,
		"biomes": ["highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "crag", "activity": "diurnal",
		"elev_m": [2400.0, 5600.0], "max_slope_deg": 48.0, "herd": [3, 8], "mass_kg": 0.35,
		"bestiary_family": "small", "box": [0.26, 0.26, 0.36],
		"yields": {"hide": 0.08},
		"stations": ["gjar", "wedge", "coulee"],
		"notes": "Whistling cinnamon-and-silver alpine pika curing snow-lotus hay bundles inside the hexagonal columnar-basalt joints of the Singing Gjar and Dorsal Wedge.",
	},
	"cinnabar_brine_shrimp": {
		"name": "Cinnabar Mineral-Pool Brine-Swimmer", "kit_key": "cinnabar-brine-shrimp", "role": "water", "domestic": false,
		"biomes": ["highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "filter_feeder", "habitat": "shallow_water", "min_depth_m": 0.18, "activity": "cathemeral",
		"elev_m": [2000.0, 4800.0], "max_slope_deg": 90.0, "herd": [6, 16], "mass_kg": 0.22,
		"bestiary_family": "small", "box": [0.22, 0.18, 0.42],
		"yields": {"fish": 0.12},
		"stations": ["valley", "mirror", "coulee"],
		"notes": "Coral-vermilion and copper-rose macro-branchiopod filter swimmer thriving in High Rift's hyper-mineral Caldron, Lake Verdigris, and Lake Cinnabar outflows.",
	},

	# --- J. GOD'S HEARTH & COLD-HEARTHS ENDEMIC HEXAPOD GUILD (`biomes/godshearth/PLAN.md` §4 & `hearths/PLAN.md` §8) ---
	"fin_mouse": {
		"name": "Fin-Mouse", "kit_key": "fin-mouse", "role": "grazer", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "nocturnal",
		"elev_m": [2200.0, 5200.0], "max_slope_deg": 38.0, "herd": [3, 8], "mass_kg": 1.4,
		"bestiary_family": "small", "box": [0.42, 0.36, 0.56],
		"yields": {"tallow_wax": 0.18},
		"stations": ["prismbasin", "ventgrove", "amberheadwall", "terraces", "xanaduspill", "hearths"],
		"notes": "Hand-sized six-limbed Hearth-stalk climber sheltering in folded day spindles and foraging golden tallow-wax beads at night.",
	},
	"fin_owl": {
		"name": "Fin-Owl", "kit_key": "fin-owl", "role": "flyer", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "oidong", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "carnivore", "habitat": "sky", "activity": "nocturnal",
		"elev_m": [2200.0, 5400.0], "max_slope_deg": 55.0, "herd": [2, 6], "mass_kg": 4.8,
		"bestiary_family": "small", "box": [2.20, 0.55, 1.35],
		"prey": ["fin_mouse"],
		"yields": {"hide": 0.5},
		"stations": ["prismbasin", "ventgrove", "amberheadwall", "terraces", "xanaduspill", "hearths"],
		"notes": "Six-limbed thermal-plume glider banking over steaming Hearth discs on copper-veined radiator patagia to catch fin-mice (harmless to people & stock).",
	},
	"hearth_stalker": {
		"name": "Hearth-Stalker", "kit_key": "hearth-stalker", "role": "predator", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "highrift"], "temperament": "aggressive", "aggression": 0.78,
		"diet": "carnivore", "habitat": "land", "activity": "nocturnal",
		"elev_m": [2200.0, 5200.0], "max_slope_deg": 34.0, "herd": [1, 2], "mass_kg": 190.0,
		"bestiary_family": "cat", "box": [1.15, 1.05, 2.75],
		"prey": ["frost_trunker", "fin_mouse", "sinter_strider"],
		"yields": {"meat": 65.0, "hide": 2.8},
		"stations": ["prismbasin", "ventgrove", "amberheadwall", "terraces", "xanaduspill"],
		"notes": "Coal-obsidian and copper-gilled six-limbed ambush hunter lying camouflaged on warm 20-42 degC coal-moss discs to take cold-country grazers (never in Oidong).",
	},
	"sinter_strider": {
		"name": "Sinter-Strider", "kit_key": "sinter-strider", "role": "water", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "herbivore", "habitat": "shallow_water", "min_depth_m": 0.08, "activity": "diurnal",
		"elev_m": [2200.0, 5000.0], "max_slope_deg": 30.0, "herd": [2, 7], "mass_kg": 24.0,
		"bestiary_family": "small", "box": [0.65, 1.95, 1.15],
		"yields": {"meat": 9.5},
		"stations": ["prismbasin", "terraces", "xanaduspill", "valley", "mirror"],
		"notes": "Crane-tall geyserite-stockinged stilt hexapod wading 28-52 degC travertine rimstone gours to skim thermophilic bacterial mats.",
	},
	"cinder_crawler": {
		"name": "Cinder-Crawler", "kit_key": "cinder-crawler", "role": "grazer", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "oidong", "highrift"], "temperament": "docile", "aggression": 0.0,
		"diet": "herbivore", "habitat": "land", "activity": "nocturnal",
		"elev_m": [2200.0, 5400.0], "max_slope_deg": 40.0, "herd": [2, 6], "mass_kg": 38.0,
		"bestiary_family": "armoured", "box": [0.95, 0.55, 1.55],
		"yields": {"shell_nacre": 1.4},
		"stations": ["prismbasin", "ventgrove", "terraces", "hearths"],
		"notes": "Flat sulfur- and ember-seamed armored vent hexapod peacefully grazing 55-90 degC ember-mat margins around fumarole aprons.",
	},
	"cavern_leaper": {
		"name": "Cavern-Leaper", "kit_key": "cavern-leaper", "role": "grazer", "domestic": false, "legs": 6,
		"biomes": ["godshearth", "highrift"], "temperament": "skittish", "aggression": 0.0,
		"diet": "omnivore", "habitat": "crag", "activity": "crepuscular",
		"elev_m": [2200.0, 5400.0], "max_slope_deg": 48.0, "herd": [2, 6], "mass_kg": 28.0,
		"bestiary_family": "small", "box": [0.75, 1.15, 1.85],
		"yields": {"meat": 10.0},
		"stations": ["amberheadwall", "xanaduspill", "gjar", "coulee"],
		"notes": "Crane-hind-legged rock-fissure hexapod bounding across obsidian-pancake coulees, ring-fault talus, and Singing Gjar basalt joints.",
	},
}

var _serene: RefCounted = null
var _gh_fauna: RefCounted = null
var _mats: Dictionary = {}
var _actors: Array[Dictionary] = []
var _clock: float = 0.0
var species_counts: Dictionary = {}


## Canon Oidong safety law (`biomes/oidong/NOTES.md:L94-97`):
## Every animal tagged `"oidong"` must have `aggression <= 0.0`, `temperament in ["docile", "skittish"]`,
## and `role != "predator"`. Returns `false` for any aggressive/defensive/predator entry.
static func is_oidong_safe_record(info: Dictionary) -> bool:
	if info.is_empty():
		return false
	if float(info.get("aggression", 0.0)) > 0.0:
		return false
	var temp := str(info.get("temperament", "docile"))
	if temp not in ["docile", "skittish"]:
		return false
	if str(info.get("role", "")) == "predator":
		return false
	return true


static func species_for_biome(biome_id: String) -> PackedStringArray:
	var out := PackedStringArray()
	for k: String in SPECIES_CATALOG.keys():
		var bs: Array = (SPECIES_CATALOG[k] as Dictionary).get("biomes", [])
		if biome_id in bs:
			out.append(k)
	return out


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
	if _gh_fauna != null:
		_gh_fauna.call("clear_fauna")


func set_diurnal_glow(night_k: float) -> void:
	var k := clampf(night_k, 0.0, 1.0)
	if _gh_fauna != null:
		_gh_fauna.call("set_diurnal_glow", k)
	if _mats.has("lamp_photophore") and _mats["lamp_photophore"] is StandardMaterial3D:
		var lm := _mats["lamp_photophore"] as StandardMaterial3D
		lm.emission_enabled = (k > 0.02)
		lm.emission_energy_multiplier = lerpf(0.0, 1.40, k)


func ensure_materials(lib_dir: String, tex_fn: Callable) -> void:
	if _serene == null:
		_serene = OhSereneFauna.new()
	_serene.call("ensure_materials", lib_dir, tex_fn)
	if _gh_fauna == null:
		_gh_fauna = GhFauna.new()
	_gh_fauna.call("ensure_prototypes", lib_dir, tex_fn)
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

	# Opal Valley endemics: silica-sheathed iridescent guard hairs, opaline nacre & damselfly wings (1K PBR, 0 glow)
	var sinter_dir: String = lib_dir + ("stone.geyserite" if DirAccess.dir_exists_absolute(lib_dir + "stone.geyserite") else "bone.horn")
	_mats["opal_tahr_fawn"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.84, 0.82, 0.78), 0.78, 0.0, Vector3(2.2, 2.2, 2.2), false)
	var sh_teal := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.32, 0.76, 0.74), 0.26, 0.16, Vector3(2.6, 2.6, 2.6), false)
	sh_teal.clearcoat_enabled = true; sh_teal.clearcoat_roughness = 0.14
	_mats["opal_shimmer_teal"] = sh_teal
	var sh_viol := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.62, 0.48, 0.84), 0.28, 0.16, Vector3(2.6, 2.6, 2.6), false)
	sh_viol.clearcoat_enabled = true; sh_viol.clearcoat_roughness = 0.14
	_mats["opal_shimmer_violet"] = sh_viol
	_mats["opal_shell_outer"] = OhSereneFauna.make_pbr(chitin_dir, tex_fn, Color(0.22, 0.25, 0.28), 0.56, 0.08, Vector3(2.2, 2.2, 2.2), false)
	var nacre := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.68, 0.92, 0.94), 0.14, 0.22, Vector3(3.0, 3.0, 3.0), false)
	nacre.clearcoat_enabled = true; nacre.clearcoat_roughness = 0.08
	_mats["opal_nacre_fire"] = nacre
	_mats["sinter_pad"] = OhSereneFauna.make_pbr(sinter_dir, tex_fn, Color(0.90, 0.88, 0.82), 0.66, 0.04, Vector3(2.0, 2.0, 2.0), false)

	var lamp_ph := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.22, 0.84, 0.92), 0.22, 0.10, Vector3(2.6, 2.6, 2.6), false)
	lamp_ph.emission_enabled = false
	lamp_ph.emission = Color(0.16, 0.86, 0.98)
	lamp_ph.emission_energy_multiplier = 0.0
	_mats["lamp_photophore"] = lamp_ph
	_mats["glider_indigo"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.24, 0.26, 0.38), 0.56, 0.04, Vector3(2.4, 2.4, 2.4), false)

	# Oidong peaceful endemics & Terrace Honeybee (pastel Shangri-La palette, 1K PBR, 0 glow)
	_mats["bear_black"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.13, 0.13, 0.15), 0.84, 0.0, Vector3(2.2, 2.2, 2.2), false)
	_mats["pool_deer_grey"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.74, 0.72, 0.70), 0.76, 0.0, Vector3(2.6, 2.6, 2.6), false)
	var pd_irid := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.86, 0.80, 0.92), 0.34, 0.08, Vector3(2.8, 2.8, 2.8), false)
	pd_irid.clearcoat_enabled = true; pd_irid.clearcoat_roughness = 0.18
	_mats["pool_deer_irid"] = pd_irid
	_mats["mist_crane_grey"] = OhSereneFauna.make_pbr(fleece_dir, tex_fn, Color(0.78, 0.81, 0.85), 0.72, 0.02, Vector3(2.8, 2.8, 2.8), false)
	_mats["mist_rose_crown"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.92, 0.58, 0.66), 0.52, 0.02, Vector3(2.4, 2.4, 2.4), false)
	_mats["moth_blush"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.96, 0.74, 0.82), 0.48, 0.04, Vector3(2.8, 2.8, 2.8), false)
	_mats["carp_cream"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.96, 0.93, 0.85), 0.24, 0.04, Vector3(3.0, 3.0, 3.0), false)
	_mats["carp_peach"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.96, 0.70, 0.58), 0.24, 0.04, Vector3(3.0, 3.0, 3.0), false)
	_mats["carp_pastel_slate"] = OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.56, 0.62, 0.68), 0.26, 0.05, Vector3(3.0, 3.0, 3.0), false)
	_mats["bee_amber"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.92, 0.64, 0.16), 0.76, 0.02, Vector3(2.8, 2.8, 2.8), false)
	var wing_silk := OhSereneFauna.make_pbr(silk_dir, tex_fn, Color(0.88, 0.94, 0.98), 0.22, 0.12, Vector3(2.8, 2.8, 2.8), false)
	wing_silk.clearcoat_enabled = true; wing_silk.clearcoat_roughness = 0.10
	_mats["wing_gossamer"] = wing_silk

	# High Rift chasm & mineral-pool specialists
	_mats["pika_russet"] = OhSereneFauna.make_pbr(fur_dir, tex_fn, Color(0.68, 0.44, 0.28), 0.82, 0.0, Vector3(2.6, 2.6, 2.6), false)
	_mats["shrimp_cinnabar"] = OhSereneFauna.make_pbr(skin_dir, tex_fn, Color(0.92, 0.34, 0.26), 0.28, 0.06, Vector3(2.8, 2.8, 2.8), false)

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
	elif species == "lotus_carp":
		root.name = "PastelOidongLotusCarp"
		L = 0.75; r_w = 0.105; r_h = 0.125
		if variant_i % 3 == 0:
			top_mat = _mats["carp_cream"]; bel_mat = _mats["carp_peach"]; fin_mat = _mats["carp_cream"]
		elif variant_i % 3 == 1:
			top_mat = _mats["carp_peach"]; bel_mat = _mats["carp_cream"]; fin_mat = _mats["carp_cream"]
		else:
			top_mat = _mats["carp_pastel_slate"]; bel_mat = _mats["carp_cream"]; fin_mat = _mats["carp_peach"]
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
				var hi_d: float = 999.0 if habitat == "deep_water" else 12.0
				if is_finite(wh) and depth >= min_depth_m and depth <= hi_d:
					var swim_y: float = wh if habitat == "shallow_water" else (wh - minf(0.32, depth * 0.25))
					return {"ok": true, "pos": Vector3(px, swim_y, pz), "water_h": wh, "terrain_h": th}
			elif habitat == "sky":
				var base_y: float = maxf(th, wh if is_finite(wh) else th)
				return {"ok": true, "pos": Vector3(px, base_y + 34.0, pz), "water_h": wh, "terrain_h": th}
			elif habitat == "flutter":
				var base_yf: float = maxf(th, wh if is_finite(wh) else th)
				return {"ok": true, "pos": Vector3(px, base_yf + 1.65, pz), "water_h": wh, "terrain_h": th}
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
	if habitat == "flutter":
		return {"ok": true, "pos": Vector3(fx, maxf(fth, fwh if is_finite(fwh) else fth) + 1.65, fz), "water_h": fwh, "terrain_h": fth}
	return {"ok": true, "pos": Vector3(fx, maxf(fth, fwh if is_finite(fwh) else fth), fz), "water_h": fwh, "terrain_h": fth}


# ==============================================================================
# 3B. OPAL VALLEY, OIDONG & HIGH RIFT ENDEMIC 1K-PBR RIG BUILDERS
# ==============================================================================

func _build_opal_tahr() -> Dictionary:
	var root := Node3D.new()
	root.name = "OpalTahr"
	# Stocky cliff-browsing Himalayan goat-antelope with a shaggy cream-taupe saddle and cascading silica-sheathed opaline ruff locks!
	_el(root, Vector3(0.23, 0.26, 0.56), Vector3(0.0, 0.78, 0.0), _mats["opal_tahr_fawn"], Vector3.ZERO, 16)
	_el(root, Vector3(0.21, 0.22, 0.24), Vector3(0.0, 0.88, 0.24), _mats["opal_tahr_fawn"], Vector3(-8.0, 0.0, 0.0), 14)
	# Layered tapered iridescent brisket & flank guard-hair ruff locks (draped downward, never puffy spheres)
	for bi_r: int in range(5):
		var ang_r: float = lerpf(-0.68, 0.68, float(bi_r) / 4.0)
		var rm: Material = _mats["opal_shimmer_teal"] if (bi_r % 2 == 0) else _mats["opal_shimmer_violet"]
		_tp(root, 0.058, 0.014, 0.34, Vector3(sin(ang_r) * 0.18, 0.66, 0.36 + cos(ang_r) * 0.08), rm, Vector3(14.0, 0.0, -rad_to_deg(ang_r) * 0.45), 10)
	for sgn: float in [-1.0, 1.0]:
		for fi: int in range(4):
			var fm: Material = _mats["opal_shimmer_teal"] if (fi % 2 == 0) else _mats["opal_shimmer_violet"]
			_tp(root, 0.056, 0.016, 0.30, Vector3(sgn * 0.21, 0.65, 0.24 - float(fi) * 0.17), fm, Vector3(5.0, 0.0, -sgn * 12.0), 10)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.15, 0.60, 0.36), Vector3(0.15, 0.60, 0.36), Vector3(-0.15, 0.60, -0.38), Vector3(0.15, 0.60, -0.38)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_el(lp, Vector3(0.062, 0.082, 0.072), Vector3(0.0, -0.04, 0.0), _mats["opal_tahr_fawn"], Vector3.ZERO, 10)
		_tp(lp, 0.040, 0.060, 0.30, Vector3(0.0, -0.18, 0.01), _mats["opal_tahr_fawn"])
		_tp(lp, 0.028, 0.038, 0.26, Vector3(0.0, -0.44, -0.01), _mats["opal_tahr_fawn"])
		_tp(lp, 0.038, 0.032, 0.06, Vector3(0.0, -0.58, 0.01), _mats["horn_dark"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.88, 0.43)
	root.add_child(neck)
	_tp(neck, 0.105, 0.135, 0.28, Vector3(0.0, 0.11, 0.06), _mats["opal_tahr_fawn"], Vector3(-22.0, 0.0, 0.0), 12)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.22, 0.14)
	neck.add_child(head)
	_el(head, Vector3(0.088, 0.095, 0.155), Vector3.ZERO, _mats["opal_tahr_fawn"], Vector3.ZERO, 14)
	_el(head, Vector3(0.056, 0.052, 0.105), Vector3(0.0, -0.028, 0.125), _mats["horn_dark"], Vector3.ZERO, 12)
	_tp(head, 0.036, 0.010, 0.14, Vector3(0.0, -0.11, 0.07), _mats["opal_shimmer_violet"], Vector3(18.0, 0.0, 0.0), 8)
	_eyes(head, 0.080, 0.024, 0.042, 0.019, "eye_amber")
	for sgn_h: float in [-1.0, 1.0]:
		_tp(head, 0.026, 0.008, 0.11, Vector3(sgn_h * 0.075, 0.075, -0.03), _mats["opal_tahr_fawn"], Vector3(-12.0, 0.0, -sgn_h * 30.0))
		# Swept laterally compressed tahr horns
		_tp(head, 0.034, 0.020, 0.22, Vector3(sgn_h * 0.048, 0.14, -0.04), _mats["horn_dark"], Vector3(-38.0, 0.0, -sgn_h * 16.0))
		_tp(head, 0.020, 0.005, 0.18, Vector3(sgn_h * 0.082, 0.23, -0.17), _mats["horn_dark"], Vector3(-68.0, 0.0, -sgn_h * 22.0))
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.84, -0.54)
	root.add_child(tail)
	_el(tail, Vector3(0.040, 0.072, 0.052), Vector3(0.0, -0.03, -0.04), _mats["opal_shimmer_violet"])
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.65}


func _build_opal_mussel() -> Dictionary:
	var root := Node3D.new()
	root.name = "OpalMusselBed"
	# Clustered sinter-bed bivalve colony with hinged dark outer shells, fire-flashing opaline nacre & exposed opal pearl!
	_el(root, Vector3(0.32, 0.055, 0.30), Vector3(0.0, 0.02, 0.0), _mats["sinter_pad"], Vector3.ZERO, 14)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.09, 0.02)
	root.add_child(head)
	# Mantle sensory ocelli & opaline pearls (glossy clearcoat corneal/pearl surfaces)
	_eyes(head, 0.065, 0.025, 0.06, 0.018, "eye_emerald")
	_el(head, Vector3.ONE * 0.036, Vector3(0.0, 0.022, 0.02), _mats["opal_nacre_fire"], Vector3.ZERO, 14)
	var valves: Array[Node3D] = []
	var offsets := [
		[Vector3(0.0, 0.06, 0.02), 0.0, 1.0],
		[Vector3(-0.15, 0.05, -0.07), 0.65, 0.82],
		[Vector3(0.14, 0.05, -0.05), -0.55, 0.86],
	]
	for oi: int in range(offsets.size()):
		var spec: Array = offsets[oi]
		var mgrp := Node3D.new()
		mgrp.position = spec[0] as Vector3
		mgrp.rotation.y = float(spec[1])
		mgrp.scale = Vector3.ONE * float(spec[2])
		root.add_child(mgrp)
		# Lower seated valve + inner nacre bed
		_el(mgrp, Vector3(0.11, 0.032, 0.17), Vector3(0.0, 0.01, 0.0), _mats["opal_shell_outer"], Vector3.ZERO, 14)
		_el(mgrp, Vector3(0.095, 0.022, 0.15), Vector3(0.0, 0.024, 0.0), _mats["opal_nacre_fire"], Vector3.ZERO, 12)
		# Hinged upper filtering valve
		var vpiv := Node3D.new()
		vpiv.position = Vector3(0.0, 0.03, -0.13)
		vpiv.rotation_degrees.x = -24.0
		mgrp.add_child(vpiv)
		_el(vpiv, Vector3(0.108, 0.032, 0.168), Vector3(0.0, 0.018, 0.13), _mats["opal_shell_outer"], Vector3.ZERO, 14)
		_el(vpiv, Vector3(0.092, 0.018, 0.148), Vector3(0.0, 0.004, 0.13), _mats["opal_nacre_fire"], Vector3.ZERO, 12)
		valves.append(vpiv)
	return {"root": root, "head": head, "valves": valves, "legs": [], "kind": "bivalve", "stride_hz": 0.45}


func _build_flutterer(species: String) -> Dictionary:
	var root := Node3D.new()
	var wings: Array[Node3D] = []
	var head := Node3D.new()
	if species == "petal_moth":
		root.name = "BlossomPetalMoth"
		_el(root, Vector3(0.034, 0.032, 0.075), Vector3(0.0, 0.0, 0.02), _mats["plumage_pearl"] if _mats.has("plumage_pearl") else _mats["alpaca_cream"], Vector3.ZERO, 12)
		_el(root, Vector3(0.028, 0.026, 0.085), Vector3(0.0, -0.008, -0.08), _mats["moth_blush"], Vector3(-8.0, 0.0, 0.0), 12)
		head.position = Vector3(0.0, 0.008, 0.09)
		root.add_child(head)
		_el(head, Vector3(0.024, 0.022, 0.024), Vector3.ZERO, _mats["alpaca_cream"], Vector3.ZERO, 10)
		_eyes(head, 0.018, 0.004, 0.014, 0.008, "eye_dark")
		for sgn_a: float in [-1.0, 1.0]:
			_el(head, Vector3(0.014, 0.005, 0.055), Vector3(sgn_a * 0.024, 0.018, 0.042), _mats["koi_gold"], Vector3(-18.0, sgn_a * 24.0, 0.0), 8)
			var wp := Node3D.new()
			wp.position = Vector3(sgn_a * 0.024, 0.014, 0.02)
			root.add_child(wp)
			# Broad cherry-blush forewing + blossom-white swallowtail hindwing with trailing petal streamer
			_el(wp, Vector3(0.145, 0.006, 0.085), Vector3(sgn_a * 0.13, 0.01, 0.02), _mats["moth_blush"], Vector3(0.0, -sgn_a * 12.0, sgn_a * 6.0), 12)
			_el(wp, Vector3(0.105, 0.006, 0.075), Vector3(sgn_a * 0.095, 0.004, -0.075), _mats["alpaca_cream"], Vector3(0.0, sgn_a * 14.0, 0.0), 12)
			_el(wp, Vector3(0.022, 0.004, 0.095), Vector3(sgn_a * 0.085, 0.0, -0.18), _mats["moth_blush"], Vector3(0.0, sgn_a * 8.0, 0.0), 10)
			wings.append(wp)
	elif species == "giant_honeybee":
		root.name = "TerraceGiantHoneybee"
		_el(root, Vector3(0.042, 0.040, 0.052), Vector3(0.0, 0.0, 0.03), _mats["bee_amber"], Vector3.ZERO, 12)
		for bi: int in range(4):
			var bmat: Material = _mats["bee_amber"] if (bi % 2 == 0) else _mats["bear_black"]
			var br: float = 0.040 - float(bi) * 0.005
			_el(root, Vector3(br, br * 0.92, 0.028), Vector3(0.0, -0.008 - float(bi) * 0.004, -0.025 - float(bi) * 0.032), bmat, Vector3.ZERO, 10)
		head.position = Vector3(0.0, 0.004, 0.085)
		root.add_child(head)
		_el(head, Vector3(0.028, 0.028, 0.024), Vector3.ZERO, _mats["bear_black"], Vector3.ZERO, 10)
		_eyes(head, 0.022, 0.004, 0.012, 0.010, "eye_dark")
		for sgn_b: float in [-1.0, 1.0]:
			# Golden pollen-basket hind leg + twin gossamer wings
			_el(root, Vector3(0.014, 0.022, 0.018), Vector3(sgn_b * 0.038, -0.038, -0.02), _mats["koi_gold"], Vector3.ZERO, 8)
			var wpb := Node3D.new()
			wpb.position = Vector3(sgn_b * 0.028, 0.028, 0.025)
			root.add_child(wpb)
			_el(wpb, Vector3(0.095, 0.004, 0.038), Vector3(sgn_b * 0.085, 0.01, -0.01), _mats["wing_gossamer"], Vector3(0.0, sgn_b * 12.0, sgn_b * 8.0), 10)
			_el(wpb, Vector3(0.068, 0.004, 0.028), Vector3(sgn_b * 0.062, 0.006, -0.05), _mats["wing_gossamer"], Vector3(0.0, sgn_b * 22.0, 0.0), 10)
			wings.append(wpb)
	else:
		# `opal_damselfly`: jewel-teal & amethyst 4-winged sinter-pool damselfly
		root.name = "PrismWingDamselfly"
		_el(root, Vector3(0.026, 0.028, 0.065), Vector3(0.0, 0.0, 0.06), _mats["opal_shimmer_teal"], Vector3(-10.0, 0.0, 0.0), 12)
		for ai: int in range(4):
			var amat: Material = _mats["opal_shimmer_teal"] if (ai % 2 == 0) else _mats["opal_shimmer_violet"]
			_tp(root, 0.013, 0.011, 0.075, Vector3(0.0, -0.006, -0.01 - float(ai) * 0.072), amat, Vector3(88.0, 0.0, 0.0), 8)
		head.position = Vector3(0.0, 0.012, 0.125)
		root.add_child(head)
		_el(head, Vector3(0.034, 0.024, 0.022), Vector3.ZERO, _mats["opal_shimmer_violet"], Vector3.ZERO, 10)
		_eyes(head, 0.028, 0.004, 0.008, 0.013, "eye_emerald")
		for sgn_d: float in [-1.0, 1.0]:
			var wpd := Node3D.new()
			wpd.position = Vector3(sgn_d * 0.020, 0.022, 0.06)
			root.add_child(wpd)
			_el(wpd, Vector3(0.18, 0.004, 0.032), Vector3(sgn_d * 0.17, 0.015, 0.02), _mats["wing_gossamer"], Vector3(0.0, -sgn_d * 8.0, sgn_d * 8.0), 10)
			_el(wpd, Vector3(0.17, 0.004, 0.030), Vector3(sgn_d * 0.16, 0.010, -0.035), _mats["wing_gossamer"], Vector3(0.0, sgn_d * 10.0, sgn_d * 5.0), 10)
			wings.append(wpd)
	return {"root": root, "head": head, "wings": wings, "legs": [], "kind": "flutter", "stride_hz": 7.5 if species == "giant_honeybee" else 4.2}


func _build_lamp_glider() -> Dictionary:
	var root := Node3D.new()
	root.name = "RiftLampGlider"
	# Masked 6-limbed Rift-mouth patagium glider with 5 cyan dorsal photophore domes (0 daytime emission, diurnal at night!)
	_el(root, Vector3(0.11, 0.085, 0.34), Vector3(0.0, 0.02, 0.0), _mats["glider_indigo"], Vector3.ZERO, 14)
	_el(root, Vector3(0.095, 0.055, 0.30), Vector3(0.0, -0.02, 0.01), _mats["alpaca_cream"], Vector3.ZERO, 12)
	for pi: int in range(5):
		_el(root, Vector3(0.026, 0.016, 0.032), Vector3(0.0, 0.098, 0.18 - float(pi) * 0.09), _mats["lamp_photophore"], Vector3.ZERO, 10)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.04, 0.33)
	root.add_child(head)
	_el(head, Vector3(0.078, 0.068, 0.095), Vector3(0.0, 0.0, 0.04), _mats["alpaca_cream"], Vector3.ZERO, 12)
	_el(head, Vector3(0.082, 0.036, 0.055), Vector3(0.0, 0.01, 0.055), _mats["glider_indigo"], Vector3.ZERO, 10)
	_eyes(head, 0.058, 0.014, 0.075, 0.018, "eye_gold")
	var wings: Array[Node3D] = []
	for sgn: float in [-1.0, 1.0]:
		var wp := Node3D.new()
		wp.position = Vector3(sgn * 0.09, 0.02, 0.02)
		root.add_child(wp)
		# Three limb spars (6-limbed hexapod glider!) supporting broad gliding patagium membrane
		for li: int in range(3):
			_tp(wp, 0.018, 0.008, 0.44, Vector3(sgn * 0.22, 0.01, 0.18 - float(li) * 0.18), _mats["glider_indigo"], Vector3(0.0, 0.0, -sgn * 86.0), 8)
		_el(wp, Vector3(0.24, 0.010, 0.26), Vector3(sgn * 0.23, 0.0, 0.0), _mats["opal_shimmer_teal"], Vector3.ZERO, 12)
		wings.append(wp)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.01, -0.32)
	root.add_child(tail)
	_tp(tail, 0.036, 0.012, 0.42, Vector3(0.0, 0.0, -0.20), _mats["glider_indigo"], Vector3(-90.0, 0.0, 0.0), 8)
	_el(tail, Vector3(0.085, 0.008, 0.11), Vector3(0.0, 0.0, -0.38), _mats["opal_shimmer_violet"], Vector3.ZERO, 10)
	return {"root": root, "head": head, "tail": tail, "wings": wings, "legs": [], "kind": "flutter", "stride_hz": 2.4}


func _build_moon_bear() -> Dictionary:
	var root := Node3D.new()
	root.name = "OidongMoonBear"
	# Docile round-built Asiatic black bear (`aggression = 0`) with shaggy shoulder/cheek ruff & crisp cream chest V-crescent!
	_el(root, Vector3(0.36, 0.38, 0.66), Vector3(0.0, 0.66, -0.04), _mats["bear_black"], Vector3.ZERO, 18)
	_el(root, Vector3(0.38, 0.34, 0.32), Vector3(0.0, 0.72, 0.32), _mats["bear_black"], Vector3.ZERO, 16)
	# Iconic cream moon-crescent V across the front chest!
	for sgn_c: float in [-1.0, 1.0]:
		_el(root, Vector3(0.048, 0.15, 0.042), Vector3(sgn_c * 0.095, 0.63, 0.60), _mats["alpaca_cream"], Vector3(-16.0, 0.0, sgn_c * 34.0), 12)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.22, 0.46, 0.36), Vector3(0.22, 0.46, 0.36), Vector3(-0.23, 0.48, -0.40), Vector3(0.23, 0.48, -0.40)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_el(lp, Vector3(0.12, 0.15, 0.13), Vector3(0.0, -0.06, 0.0), _mats["bear_black"], Vector3.ZERO, 12)
		_tp(lp, 0.085, 0.115, 0.34, Vector3(0.0, -0.24, 0.01), _mats["bear_black"], Vector3.ZERO, 12)
		_el(lp, Vector3(0.098, 0.048, 0.13), Vector3(0.0, -0.43, 0.03), _mats["bear_black"], Vector3.ZERO, 10)
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.78, 0.52)
	root.add_child(neck)
	# Shaggy Tibetan moon-bear cheek & neck ruff
	_el(neck, Vector3(0.28, 0.25, 0.18), Vector3(0.0, 0.0, 0.06), _mats["bear_black"], Vector3.ZERO, 14)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.03, 0.16)
	neck.add_child(head)
	_el(head, Vector3(0.165, 0.155, 0.18), Vector3.ZERO, _mats["bear_black"], Vector3.ZERO, 14)
	_el(head, Vector3(0.082, 0.072, 0.12), Vector3(0.0, -0.035, 0.15), _mats["alpaca_fawn"], Vector3.ZERO, 12)
	_el(head, Vector3(0.032, 0.026, 0.025), Vector3(0.0, -0.012, 0.255), _mats["horn_dark"], Vector3.ZERO, 10)
	_eyes(head, 0.082, 0.038, 0.125, 0.020, "eye_dark")
	for sgn_e: float in [-1.0, 1.0]:
		# Large rounded moon-bear ears
		_el(head, Vector3(0.068, 0.072, 0.032), Vector3(sgn_e * 0.145, 0.135, -0.02), _mats["bear_black"], Vector3(0.0, -sgn_e * 12.0, -sgn_e * 18.0), 12)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.70, -0.68)
	root.add_child(tail)
	_el(tail, Vector3(0.065, 0.065, 0.075), Vector3(0.0, -0.02, -0.04), _mats["bear_black"], Vector3.ZERO, 10)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.05}


func _build_pool_deer() -> Dictionary:
	var root := Node3D.new()
	root.name = "OidongPoolDeer"
	# Delicate tuskless fawn-grey Oidong water deer dappled with pastel pearl-lilac iridescent sheen!
	_el(root, Vector3(0.16, 0.18, 0.42), Vector3(0.0, 0.60, 0.0), _mats["pool_deer_grey"], Vector3.ZERO, 16)
	_el(root, Vector3(0.135, 0.10, 0.36), Vector3(0.0, 0.50, 0.01), _mats["alpaca_cream"], Vector3.ZERO, 12)
	for sgn_d: float in [-1.0, 1.0]:
		for di: int in range(4):
			_el(root, Vector3(0.022, 0.036, 0.048), Vector3(sgn_d * 0.148, 0.62 + float(di % 2) * 0.03, -0.22 + float(di) * 0.14), _mats["pool_deer_irid"], Vector3.ZERO, 10)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.10, 0.48, 0.27), Vector3(0.10, 0.48, 0.27), Vector3(-0.105, 0.50, -0.28), Vector3(0.105, 0.50, -0.28)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_tp(lp, 0.026, 0.046, 0.26, Vector3(0.0, -0.13, 0.0), _mats["pool_deer_grey"])
		_tp(lp, 0.018, 0.026, 0.22, Vector3(0.0, -0.36, 0.0), _mats["pool_deer_irid"])
		_tp(lp, 0.024, 0.020, 0.045, Vector3(0.0, -0.48, 0.01), _mats["horn_dark"])
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.68, 0.33)
	root.add_child(neck)
	_tp(neck, 0.055, 0.078, 0.24, Vector3(0.0, 0.10, 0.05), _mats["pool_deer_grey"], Vector3(-18.0, 0.0, 0.0), 10)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.20, 0.10)
	neck.add_child(head)
	_el(head, Vector3(0.068, 0.072, 0.115), Vector3.ZERO, _mats["pool_deer_grey"], Vector3.ZERO, 12)
	_el(head, Vector3(0.044, 0.042, 0.082), Vector3(0.0, -0.016, 0.095), _mats["alpaca_cream"], Vector3.ZERO, 10)
	_eyes(head, 0.058, 0.016, 0.032, 0.016, "eye_dark")
	for sgn_e: float in [-1.0, 1.0]:
		_el(head, Vector3(0.038, 0.072, 0.020), Vector3(sgn_e * 0.068, 0.075, -0.03), _mats["pool_deer_irid"], Vector3(-10.0, 0.0, -sgn_e * 26.0), 10)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.64, -0.40)
	root.add_child(tail)
	_el(tail, Vector3(0.034, 0.052, 0.044), Vector3(0.0, -0.02, -0.03), _mats["alpaca_cream"])
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "quad", "stride_hz": 1.85}


func _build_mist_crane() -> Dictionary:
	var root := Node3D.new()
	root.name = "OidongMistCrane"
	# Tall 1.52 m pure white & misty pearl-grey sacred Oidong crane with soft rose-blush crown!
	var pearl_m: Material = _mats["alpaca_cream"]
	_el(root, Vector3(0.14, 0.15, 0.28), Vector3(0.0, 0.78, 0.0), pearl_m, Vector3(-12.0, 0.0, 0.0), 14)
	for sgn_w: float in [-1.0, 1.0]:
		_el(root, Vector3(0.045, 0.12, 0.24), Vector3(sgn_w * 0.125, 0.79, -0.03), _mats["mist_crane_grey"], Vector3(-14.0, sgn_w * 4.0, 0.0), 12)
	var legs: Array[Node3D] = []
	for sgn_l: float in [-1.0, 1.0]:
		var lp := Node3D.new()
		lp.position = Vector3(sgn_l * 0.072, 0.68, 0.01)
		root.add_child(lp)
		_tp(lp, 0.016, 0.026, 0.34, Vector3(0.0, -0.17, -0.01), _mats["mist_crane_grey"], Vector3(4.0, 0.0, 0.0), 8)
		_tp(lp, 0.012, 0.016, 0.35, Vector3(0.0, -0.51, 0.01), _mats["horn_dark"], Vector3(-3.0, 0.0, 0.0), 8)
		legs.append(lp)
	var neck := Node3D.new()
	neck.position = Vector3(0.0, 0.88, 0.20)
	root.add_child(neck)
	_tp(neck, 0.034, 0.048, 0.28, Vector3(0.0, 0.13, 0.05), _mats["mist_crane_grey"], Vector3(-18.0, 0.0, 0.0), 10)
	_tp(neck, 0.028, 0.035, 0.26, Vector3(0.0, 0.38, 0.08), pearl_m, Vector3(-6.0, 0.0, 0.0), 10)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.51, 0.09)
	neck.add_child(head)
	_el(head, Vector3(0.044, 0.042, 0.058), Vector3.ZERO, pearl_m, Vector3.ZERO, 12)
	# Signature soft rose-blush Oidong crown cap!
	_el(head, Vector3(0.038, 0.024, 0.046), Vector3(0.0, 0.032, 0.005), _mats["mist_rose_crown"], Vector3.ZERO, 12)
	_tp(head, 0.016, 0.003, 0.15, Vector3(0.0, -0.006, 0.12), _mats["horn_pale"], Vector3(92.0, 0.0, 0.0), 8)
	_eyes(head, 0.036, 0.008, 0.020, 0.010, "eye_amber")
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.74, -0.25)
	root.add_child(tail)
	_el(tail, Vector3(0.11, 0.085, 0.16), Vector3(0.0, -0.04, -0.09), _mats["mist_crane_grey"], Vector3(22.0, 0.0, 0.0), 12)
	return {"root": root, "neck": neck, "head": head, "tail": tail, "legs": legs, "kind": "peafowl", "stride_hz": 1.25}


func _build_colonnade_pika() -> Dictionary:
	var root := Node3D.new()
	root.name = "BasaltColonnadePika"
	# Plump whistling cinnamon-and-silver alpine pika on Singing Gjar basalt joints & Dorsal Wedge polygons!
	_el(root, Vector3(0.085, 0.082, 0.125), Vector3(0.0, 0.085, -0.01), _mats["pika_russet"], Vector3(-8.0, 0.0, 0.0), 14)
	_el(root, Vector3(0.072, 0.055, 0.105), Vector3(0.0, 0.062, 0.0), _mats["mist_crane_grey"], Vector3.ZERO, 12)
	var legs: Array[Node3D] = []
	for lc: Vector3 in [Vector3(-0.055, 0.045, 0.065), Vector3(0.055, 0.045, 0.065), Vector3(-0.062, 0.050, -0.065), Vector3(0.062, 0.050, -0.065)]:
		var lp := Node3D.new()
		lp.position = lc
		root.add_child(lp)
		_el(lp, Vector3(0.024, 0.022, 0.036), Vector3(0.0, -0.025, 0.01), _mats["alpaca_cream"], Vector3.ZERO, 10)
		legs.append(lp)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.115, 0.105)
	root.add_child(head)
	_el(head, Vector3(0.058, 0.055, 0.068), Vector3.ZERO, _mats["pika_russet"], Vector3.ZERO, 12)
	_el(head, Vector3(0.040, 0.036, 0.045), Vector3(0.0, -0.012, 0.048), _mats["mist_crane_grey"], Vector3.ZERO, 10)
	_eyes(head, 0.045, 0.014, 0.034, 0.011, "eye_dark")
	for sgn_p: float in [-1.0, 1.0]:
		_el(head, Vector3(0.036, 0.040, 0.012), Vector3(sgn_p * 0.048, 0.052, -0.015), _mats["mist_crane_grey"], Vector3(0.0, -sgn_p * 18.0, -sgn_p * 16.0), 10)
	# Gathered emerald snow-lotus hay stem carried crosswise in mouth!
	_tp(head, 0.006, 0.004, 0.14, Vector3(0.0, -0.022, 0.075), _mats["peafowl_emerald"], Vector3(0.0, 0.0, 86.0), 6)
	return {"root": root, "head": head, "legs": legs, "kind": "quad", "stride_hz": 3.4}


func _build_cinnabar_brine_shrimp() -> Dictionary:
	var root := Node3D.new()
	root.name = "CinnabarBrineSwimmer"
	# Coral-vermilion & copper-gold macro-crustacean filter swimmer of High Rift's hyper-mineral sinter pools!
	for si: int in range(5):
		var sr: float = 0.042 - float(si) * 0.005
		var smat: Material = _mats["shrimp_cinnabar"] if (si % 2 == 0) else _mats["koi_gold"]
		_el(root, Vector3(sr, sr * 0.85, 0.044), Vector3(0.0, 0.0, 0.09 - float(si) * 0.048), smat, Vector3.ZERO, 10)
	var head := Node3D.new()
	head.position = Vector3(0.0, 0.005, 0.135)
	root.add_child(head)
	_el(head, Vector3(0.038, 0.032, 0.042), Vector3.ZERO, _mats["shrimp_cinnabar"], Vector3.ZERO, 10)
	# Stalked compound corneal eyes
	_eyes(head, 0.042, 0.010, 0.018, 0.011, "eye_dark")
	var legs: Array[Node3D] = []
	for li: int in range(3):
		for sgn_s: float in [-1.0, 1.0]:
			var lp := Node3D.new()
			lp.position = Vector3(sgn_s * 0.036, -0.018, 0.06 - float(li) * 0.055)
			root.add_child(lp)
			_el(lp, Vector3(0.045, 0.006, 0.018), Vector3(sgn_s * 0.032, -0.01, 0.0), _mats["wing_gossamer"], Vector3(0.0, 0.0, -sgn_s * 18.0), 8)
			legs.append(lp)
	var tail := Node3D.new()
	tail.position = Vector3(0.0, 0.0, -0.115)
	root.add_child(tail)
	for sgn_t: float in [-1.0, 1.0]:
		_el(tail, Vector3(0.022, 0.005, 0.065), Vector3(sgn_t * 0.024, 0.0, -0.045), _mats["shrimp_cinnabar"], Vector3(0.0, sgn_t * 22.0, 0.0), 8)
	return {"root": root, "head": head, "tail": tail, "legs": legs, "kind": "swimmer", "stride_hz": 2.4}


## The skinned animal of the caravans' pack (KratorCaravanSpawner, its tack put away), grazing: opt-in by `use_rigs`, for
## the species in RIGGED. {} when the pack is absent (an LFS pointer): the caller falls back to the built figure
func _build_rigged(species: String) -> Dictionary:
	var spawner := KratorCaravanSpawner.make()
	var F: Dictionary = spawner.call("spawn_fauna", str(RIGGED[species]), [])
	spawner.free()
	if F.is_empty():
		return {}
	var root := Node3D.new()
	root.name = "Rigged_" + species
	root.add_child(F["root"] as Node3D)
	return {"root": root, "kind": "rigged", "anim": F["anim_player"], "legs": []}


## A rigged animal's clip runs only with the camera near it (step() calls this; past RIG_ANIM_M it stands still)
static func _advance_rig(rig: Dictionary, root: Node3D, dt: float) -> void:
	var ap := rig.get("anim") as AnimationPlayer
	if ap == null or not root.is_inside_tree():
		return
	var cam := root.get_viewport().get_camera_3d()
	if cam != null and cam.global_position.distance_squared_to(root.global_position) < RIG_ANIM_M * RIG_ANIM_M:
		ap.advance(dt)


## Build an unparented prototype/instance dictionary for pooling (`XaFaunaWorld`) or immediate station placement.
func build_species_rig(species: String, variant_i: int = 0, soaring: bool = true) -> Dictionary:
	if species in DELEGATED_GH_HEXAPODS and _gh_fauna != null:
		return _gh_fauna.call("build_rig_for_world", species) as Dictionary
	match species:
		"yak":
			return _build_yak()
		"plateau_kiang":
			return _build_plateau_kiang()
		"cloud_leopard":
			return _build_cloud_leopard()
		"bone_eater":
			return _build_bone_eater(soaring)
		"ice_lake_char", "lake_sturgeon", "giant_pike", "lotus_koi_carp", "lotus_carp":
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
		"opal_tahr":
			return _build_opal_tahr()
		"opal_mussel":
			return _build_opal_mussel()
		"opal_damselfly", "petal_moth", "giant_honeybee":
			return _build_flutterer(species)
		"lamp_glider":
			return _build_lamp_glider()
		"moon_bear":
			return _build_moon_bear()
		"pool_deer":
			return _build_pool_deer()
		"mist_crane":
			return _build_mist_crane()
		"colonnade_pika":
			return _build_colonnade_pika()
		"cinnabar_brine_shrimp":
			return _build_cinnabar_brine_shrimp()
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
	var rig: Dictionary = _build_rigged(species) if use_rigs and RIGGED.has(species) else {}
	if rig.is_empty():
		rig = build_species_rig(species, 0, false)
	elif rig["anim"] != null:
		# each beast at its own moment of the clip, so a pair does not graze in step
		(rig["anim"] as AnimationPlayer).advance(fposmod(exact_pos.x * 0.67 + exact_pos.z * 1.13 + float(_actors.size()) * 1.39, 6.0))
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
	elif species == "opal_mussel":
		pos.y = float(hit.get("terrain_h", pos.y))
		roam_radius = 0.0
	elif species == "sinter_strider":
		var wh_st: float = float(hit.get("water_h", pos.y))
		var th_st: float = float(hit.get("terrain_h", pos.y))
		pos.y = maxf(th_st, wh_st - 0.28) if is_finite(wh_st) else th_st
	elif species in ["ice_lake_char", "lake_sturgeon", "giant_pike", "lotus_koi_carp", "lotus_carp", "cinnabar_brine_shrimp"]:
		var wh_s: float = float(hit.get("water_h", pos.y))
		var th_s: float = float(hit.get("terrain_h", pos.y - 0.5))
		var sub_off: float = 0.28 if species in ["lotus_koi_carp", "lotus_carp", "cinnabar_brine_shrimp"] else (0.55 if species == "lake_sturgeon" else 0.34)
		pos.y = clampf(wh_s - sub_off, th_s + 0.12, wh_s - 0.10)

	var soaring: bool = (species in ["bone_eater", "fin_owl"] and roam_radius >= 6.0)
	if species == "bone_eater" and not soaring:
		var hit_g: Dictionary = find_habitat_point(sampler, "crag", wx, wz, 0.0, 50.0)
		pos = hit_g["pos"] as Vector3
	elif species == "fin_owl" and soaring and pos.y < float(hit.get("terrain_h", pos.y)) + 10.0:
		pos.y = maxf(float(hit.get("terrain_h", pos.y)), float(hit.get("water_h", pos.y))) + 18.0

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
	rig["speed"] = 5.5 if soaring else (1.4 if habitat == "flutter" else (1.1 if species == "plateau_kiang" else (0.55 if habitat in ["deep_water", "shallow_water"] else 0.45)))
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
	elif kind == "flutter":
		var wings_f: Array = rig.get("wings", [])
		var flap_f: float = sin(t * TAU * hz) * 0.44
		if wings_f.size() == 2:
			(wings_f[0] as Node3D).rotation.z = -flap_f - 0.08
			(wings_f[1] as Node3D).rotation.z = flap_f + 0.08
	elif kind == "bivalve":
		var valves: Array = rig.get("valves", [])
		for vi: int in range(valves.size()):
			var vp := valves[vi] as Node3D
			vp.rotation_degrees.x = -20.0 - 8.0 * (0.5 + 0.5 * sin(t * 0.9 + float(vi) * 1.3))
	elif kind == "swimmer":
		if tail != null:
			tail.rotation.y = sin(t * TAU * hz) * 0.32
		if head != null:
			head.rotation.y = -sin(t * TAU * hz) * 0.10
		for li_s: int in range(legs.size()):
			(legs[li_s] as Node3D).rotation.x = sin(t * TAU * hz + float(li_s) * 0.8) * 0.26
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
		elif hab == "flutter" and rr > 0.25:
			walk_w = 1.0
			var ang_f: float = ph + _clock * (float(rig["speed"]) / maxf(rr, 1.8)) * 0.75
			var nx_f: float = anc.x + cos(ang_f) * rr
			var nz_f: float = anc.z + sin(ang_f * 2.0) * (rr * 0.62)
			var ny_f: float = anc.y + sin(t * 1.8) * 0.42
			var dv_f := Vector2(nx_f - root.position.x, nz_f - root.position.z)
			if dv_f.length_squared() > 1e-5:
				root.rotation.y = lerp_angle(root.rotation.y, atan2(dv_f.x, dv_f.y), clampf(dt * 4.2, 0.0, 1.0))
			root.position = Vector3(nx_f, ny_f, nz_f)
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
				var sp_w0: String = str(rig["species"])
				var min_dw: float = 0.06 if sp_w0 == "sinter_strider" else 0.20
				ok_swim = is_finite(wh_w) and (wh_w - th_w >= min_dw)
				if ok_swim:
					if sp_w0 in ["lake_plesiosaur", "mandarin_teal", "lake_diver"]:
						ny_w = wh_w + sin(t * 1.4) * 0.015
					elif sp_w0 == "sinter_strider":
						ny_w = maxf(th_w, wh_w - 0.28)
					else:
						ny_w = clampf(wh_w - (wh_w - anc.y), th_w + 0.12, wh_w - 0.08)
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

		if str(rig.get("kind", "")) == "rigged":
			_advance_rig(rig, root, dt)
		else:
			pose_rig_at_time(rig, t, walk_w)
