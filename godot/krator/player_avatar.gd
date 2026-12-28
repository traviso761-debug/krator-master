# KratorPlayerAvatar: Shared Human & Recruitable PC Character Preset Store, Verified 20-Culture
# Adventurer Builder, Thumbnail Loader, Kenshi+ Sparring Spec Adapter, and 3rd-Person Walker Avatar Rig.
#
# === 3-Line Scene Integration (e.g. `skywatch.gd`, `kits_inspector.gd`, `world_walk.gd`) ===
#   var avatar_rig: KratorPlayerAvatar.WalkerAvatarRig = null
#   avatar_rig = KratorPlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)
#   avatar_rig.sync_walker(dt, walk_mode, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, is_sprinting)
class_name KratorPlayerAvatar
extends RefCounted

const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const StudioData := preload("res://krator/character_lab/studio_data.gd")
const KCharStride := preload("res://krator/character/kchar_stride.gd")
const NearLift := preload("res://krator/near_lift.gd")

const CHAR_DIR := "res://data/characters"
const RES_THUMB_DIR := "res://data/characters/preset_thumbs"
const USER_THUMB_DIR := "user://preset_thumbs"
const DEFAULT_STORE_PATH := "user://character_presets.json"
const ALLOWED_BODIES := ["mpfb_male", "mpfb_female"]
const BANNED_MORPH_IDS := {
	"ear-shape-pointed-triangle": true,
}

const ETERNIAN_HUMAN_SKINS: Array[String] = [
	"#f0d5be", "#dfb896", "#c69670", "#9c6d4c",
]

# Verified standing looping idle clips shared across both mpfb_male and mpfb_female rigs (Dozing alone sits, on the ground).
const ALLOWED_IDLE_CLIPS: Array[Dictionary] = [
	{"id": "idle", "label": "Idle"},
	{"id": "idle_1", "label": "Idle 1"},
	{"id": "idle_3", "label": "Idle 3"},
	{"id": "idle_4", "label": "Idle 4"},
	{"id": "idle_5", "label": "Idle 5"},
	{"id": "idle_6", "label": "Idle 6"},
	{"id": "idle_7", "label": "Idle 7"},
	{"id": "idle_8", "label": "Idle 8"},
	{"id": "idle_9", "label": "Idle 9"},
	{"id": "idle_10", "label": "Idle 10"},
	{"id": "idle_11", "label": "Idle 11"},
	{"id": "idle_12", "label": "Idle 12"},
	{"id": "idle_13", "label": "Idle 13"},
	{"id": "idle_14", "label": "Idle 14"},
	{"id": "idle_15", "label": "Idle 15"},
	{"id": "ual_arms_folded", "label": "Arms Folded"},
	{"id": "stretch", "label": "Stretch"},
	{"id": "confused", "label": "Confused Scratch"},
	{"id": "mirror", "label": "Mirror Viewing"},
	{"id": "sit_floor_doze", "label": "Dozing"},
	{"id": "unarmed_guard", "label": "Martial Guard"},
]

# Strictly curated 20 Verified Human Cultures (100% M+F .glb parity on disk; zero giants, zero non-humans).
const ALLOWED_CULTURES: Array[Dictionary] = [
	{
		"id": "jimjam",
		"label": "Jimjam (Jamtōkku)",
		"tier": "pass_muleteer",
		"outfit_label": "Royal Pass Convoy Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_xanadu_spear", "L": "msh_jimjam_dhal_shield", "L_fallback": "msh_xanadu_sipar", "both": false},
		"names_m": ["Kiran Mirkettu", "Rohan Vānavan", "Devak Kauntar", "Arjun Pettukār", "Taran Sūryavan"],
		"names_f": ["Kavita Mirkettu", "Meera Vānavan", "Ananya Pettukār", "Priya Jyōtisi", "Lakshmi Kauntar"],
	},
	{
		"id": "izani",
		"label": "Izani (Empire of Iziz)",
		"tier": "trade",
		"outfit_label": "Imperial Guild Factor & Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_izani_legion_hasta", "L": "msh_izani_legion_parma", "both": false},
		"names_m": ["Cassian Valerius", "Marcellus Dardanos", "Aurelian Kosta", "Severin Thalassos", "Lucian Verus"],
		"names_f": ["Valeria Kosta", "Helena Dardanos", "Sabina Aurelia", "Livia Thalassos", "Octavia Verus"],
	},
	{
		"id": "xanadu",
		"label": "Xanadu (Sultanate of Erewhon)",
		"tier": "house_two_horns",
		"outfit_label": "Two-Horns Pass Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_xanadu_spear", "L": "msh_xanadu_round_shield", "both": false},
		"names_m": ["Rostam Darbandi", "Kaveh Shirazi", "Farhad Qashqai", "Dariush Zand", "Bahram Kohistani"],
		"names_f": ["Shirin Darbandi", "Parisa Zand", "Yasmin Shirazi", "Soraya Kohistani", "Laleh Qashqai"],
	},
	{
		"id": "iron_republic",
		"label": "Iron Republic (Roketstad)",
		"tier": "trade",
		"outfit_label": "Chartered Guild Factor & Wayfarer",
		"spar_style": "polearm",
		"spar_hold": {"R": "spear", "both": true},
		"names_m": ["Hendrik Vermeulen", "Pieter Van Der Berg", "Willem Koster", "Lukas De Vries", "Jonas Lindqvist"],
		"names_f": ["Annelies Vermeulen", "Klara De Vries", "Maren Lindqvist", "Sofie Koster", "Greta Van Der Berg"],
	},
	{
		"id": "rustic_clansmen",
		"label": "Free Clans (Ardent Highlanders)",
		"tier": "high_pass_drover",
		"outfit_label": "Alpine Yak-Drover & Pass Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_talovolci_gallic_spear", "L": "msh_talovolci_round_shield", "both": false},
		"names_m": ["Torstein Halvorsen", "Callum MacRae", "Eirik Solberg", "Lachlan Brodie", "Gunnar Haugland"],
		"names_f": ["Astrid Halvorsen", "Fiona MacRae", "Sigrid Solberg", "Isla Brodie", "Freja Haugland"],
	},
	{
		"id": "dasri",
		"label": "Dasri (Jabal & Free Qabila)",
		"tier": "train_drover",
		"outfit_label": "Train of Jabal Salt Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_xanadu_spear", "L": "msh_xanadu_oval_shield", "both": false},
		"names_m": ["Tariq Al-Jabali", "Khalil Mansur", "Zayd Qabila", "Rashid Al-Rim", "Idris Harithi"],
		"names_f": ["Layla Al-Jabali", "Mariam Mansur", "Nadia Harithi", "Samira Qabila", "Zahara Al-Rim"],
	},
	{
		"id": "yuni",
		"label": "Yuni (Outback Butte)",
		"tier": "trade",
		"outfit_label": "Outback Oilskin Duster Caravaneer",
		"spar_style": "martial_arts",
		"spar_hold": {},
		"names_m": ["Jack Redbank", "Cole Ironwood", "Silas Cooper", "Wyatt Saltbush", "Ned Jarrah"],
		"names_f": ["Clara Redbank", "Maeve Ironwood", "Tessa Saltbush", "Ruth Cooper", "Ada Jarrah"],
	},
	{
		"id": "tabisti",
		"label": "Tabisti (Ibisen & Verge Scarp)",
		"tier": "trade",
		"outfit_label": "Scarp & Shore-Market Factor",
		"spar_style": "polearm",
		"spar_hold": {"R": "spear", "L": "msh_tabisti_adarga", "both": false},
		"names_m": ["Amastan Aït-Verge", "Yuba Tanezrouft", "Massinissa Scarp", "Aksel Tamazight", "Idir Amellal"],
		"names_f": ["Dihya Aït-Verge", "Tinhinan Amellal", "Tassadit Scarp", "Numidia Tanezrouft", "Talalit Ibisen"],
	},
	{
		"id": "chichani",
		"label": "Chichani (Vothic Kingdom)",
		"tier": "almua_port_factor",
		"outfit_label": "Almua Spice-Port Factor",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_voth_sun_eater_glaive", "both": true},
		"names_m": ["Tangaxuan Almua", "Tariacuri Tzintzun", "Cazonci Curicaueri", "Hiquingare Voth", "Zinzicha Harbour"],
		"names_f": ["Eréndira Almua", "Atzimba Tzintzun", "Xaratanga Voth", "Cuerauáperi Port", "Tsitsiki Almua"],
	},
	{
		"id": "islanders",
		"label": "Ring Sea Islanders",
		"tier": "kau_shell_factor",
		"outfit_label": "Ring-Sea Shell Factor & Mariner",
		"spar_style": "polearm",
		"spar_hold": {"R": "spear", "both": true},
		"names_m": ["Tane Kautoa", "Manu Valapo", "Rangi Moana", "Koa Outrigger", "Umbu Marapu"],
		"names_f": ["Moana Kautoa", "Hina Valapo", "Ratu Sumba", "Leilani Reef", "Kahu Marapu"],
	},
	{
		"id": "beast_riders",
		"label": "Beast Riders",
		"tier": "trade",
		"outfit_label": "Frontier Trail Rider",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_xanadu_spear", "both": true},
		"names_m": ["Batu Pinnacle", "Temur Skysaddle", "Chagatai Ridge", "Subutai Canopy", "Jebe Quetzal"],
		"names_f": ["Altani Pinnacle", "Khutulun Skysaddle", "Sorghaghtani Ridge", "Mandukhai Canopy", "Chabi Trail"],
	},
	{
		"id": "eternian",
		"label": "The Eternal State (Lowland Citizen)",
		"tier": "matok_broker",
		"outfit_label": "Matok Portage & Caravan Broker",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_eternian_yari", "both": true},
		"skin_palette": ETERNIAN_HUMAN_SKINS,
		"names_m": ["Shen Wei-Lin", "Liang Matok", "Zhao Cheng-An", "Gu Ming-Yuan", "Han Bai-Chuan"],
		"names_f": ["Lin Mei-Hua", "Su Wan-Qing", "Chen Yue-Lan", "Qiao Shu-Fen", "Ye Jing-Wen"],
	},
	{
		"id": "yusar",
		"label": "Yusar (Carcosa & Henge)",
		"tier": "carcosa_scavenger",
		"outfit_label": "Arcology Ruin-Scavenger & Wayfarer",
		"spar_style": "martial_arts",
		"spar_hold": {},
		"names_m": ["Kaelen Carcosa", "Venn Conduit", "Orin Henge", "Soren Pylon", "Dax Relay"],
		"names_f": ["Lyra Carcosa", "Nyx Conduit", "Vesper Henge", "Talia Relay", "Sera Vault"],
	},
	{
		"id": "fellgangs",
		"label": "Fellgangs (West Rift)",
		"tier": "traveller",
		"outfit_label": "Winterings Vardo Wagon Caravaneer",
		"spar_style": "martial_arts",
		"spar_hold": {},
		"names_m": ["Bram Winterings", "Corvus Chimes", "Jago Blakhed", "Rye Vardo", "Tomlin Rift"],
		"names_f": ["Esme Winterings", "Morwen Chimes", "Bess Vardo", "Tamsin Blakhed", "Catrin Rift"],
	},
	{
		"id": "kimr",
		"label": "Kimr (Labyrinth Canyon)",
		"tier": "keeper",
		"outfit_label": "Canyon Wayfarer & Herder",
		"spar_style": "polearm",
		"spar_hold": {"R": "spear", "both": true},
		"names_m": ["Talin Canyon", "Rhys Mesa", "Kiva Redwall", "Gwynn Arroyo", "Honovi Trace"],
		"names_f": ["Mana Redwall", "Carys Mesa", "Sihu Canyon", "Bronwen Arroyo", "Talasi Trace"],
	},
	{
		"id": "historians",
		"label": "Order of Historians (Longsong)",
		"tier": "oidong_courier",
		"outfit_label": "Oidong Nine-Stage Pass Courier",
		"spar_style": "martial_arts",
		"spar_hold": {},
		"names_m": ["Dorje Oidong", "Sonam Longsong", "Pema Nine-Stage", "Karma Highrift", "Tashi Courier"],
		"names_f": ["Yangchen Oidong", "Dechen Longsong", "Choden Highrift", "Tsering Nine-Stage", "Lhamo Courier"],
	},
	{
		"id": "geomancers",
		"label": "Geomancers (Lithomancer Guild)",
		"tier": "geo_19_field_cartographer",
		"outfit_label": "Strata Field Cartographer",
		"spar_style": "martial_arts",
		"spar_hold": {},
		"names_m": ["Thales Basalt", "Anselm Strata", "Corin Lodestone", "Julian Geode", "Aldous Compass"],
		"names_f": ["Hypatia Strata", "Celeste Lodestone", "Verity Geode", "Linnea Basalt", "Isolde Compass"],
	},
	{
		"id": "northern_pass_caravaneers",
		"label": "Northern Pass Caravaneers (Skywatch & Ardent)",
		"tier": "pioneer_line_courier",
		"outfit_label": "High-Pass Relay Courier & Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_fell_lochaber_axe", "both": true},
		"names_m": ["Vikram Pāsu", "Torstein Serai", "Rohan Roket", "Kiran Tanti", "Gunnar Cempu"],
		"names_f": ["Ananya Pāsu", "Astrid Serai", "Meera Roket", "Kavya Tanti", "Sigrid Cempu"],
	},
	{
		"id": "yonni",
		"label": "Yonni Spear-Queens (Matron's Coast)",
		"tier": "trade",
		"outfit_label": "Arkerum Coast Factor & Spear-Sister",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_yonni_crescent_spear", "L": "msh_yonni_buckler_shield", "both": false},
		"names_m": ["Darius Arkerum", "Kaelen Dyad", "Theron Coast", "Lycus Tide", "Soren Matron"],
		"names_f": ["Zeni Arkerum", "Kira Dyad", "Kiri Dyad", "Thalia Spear", "Helena Coast"],
	},
	{
		"id": "talovolci",
		"label": "Talovolci (Gaulish March & Pass Clans)",
		"tier": "trade",
		"outfit_label": "Talovolci Torc-Bearer & March Trader",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_talovolci_gallic_spear", "L": "msh_talovolci_round_shield", "both": false},
		"names_m": ["Henrix Vercing", "Brennus Carnyx", "Vindex Dumnor", "Crixus Boii", "Ambiorix Pass"],
		"names_f": ["Sarina Vercing", "Boudica Carnyx", "Cartimandua Boii", "Epona Pass", "Nemetona Torc"],
	},
]

# Complete Recruitable PC Roster (auto-merged into world character-spawn presets!).
const RECRUITABLE_PC_SPECS: Array[Dictionary] = [
	{
		"id": "pc_ogadei",
		"name": "Ogadei",
		"subtitle": "Crimson Monk · Order of Historians",
		"preset_kind": "pc",
		"culture": "historians",
		"tier": "pc_ogadei_crimson_monk",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "unarmed_guard",
		"skin": "#d4a682",
		"hair": "hair_s3_10_long_back_plait",
		"beard": "",
		"hair_color": "#161312",
		"eye_color": "#382418",
		"ancestry": {"african": 0.05, "asian": 0.85, "caucasian": 0.10},
		"morph": {"height": 0.12, "muscle": 0.56, "weight": 0.08, "age": -0.14},
		"hold": {"R": "ogm_ogadei_crimson_sabre"},
		"seed": 1101,
	},
	{
		"id": "pc_dawron",
		"name": "Dawron Roc-Snatcher",
		"subtitle": "Canyon Raptor-Hunter · Kimr",
		"preset_kind": "pc",
		"culture": "kimr",
		"tier": "pc_dawron_roc_snatcher",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_3",
		"skin": "#c28c66",
		"hair": "",
		"beard": "",
		"hair_color": "#1a1410",
		"eye_color": "#3d2616",
		"ancestry": {"african": 0.10, "asian": 0.62, "caucasian": 0.28},
		"morph": {"height": 0.22, "muscle": 0.78, "weight": 0.28, "age": 0.04},
		"hold": {"R": "dwr_kimr_roc_snatcher_hook", "L": "dwr_kimr_osteoderm_talon_buckler"},
		"seed": 1102,
	},
	{
		"id": "pc_stefania",
		"name": "Heir Stefania",
		"subtitle": "Silver-Skinned Survivor · Eternal State",
		"preset_kind": "pc",
		"culture": "eternian",
		"tier": "pc_heir_stefania",
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_5",
		"skin": "#d0d8e4",
		"skin_metallic": 0.80,
		"hair": "hair_cm_01_sleek_straight_shoulder",
		"beard": "",
		"hair_color": "#dce4ee",
		"eye_color": "#647282",
		"ancestry": {"african": 0.04, "asian": 0.72, "caucasian": 0.24},
		"morph": {"height": 0.14, "muscle": 0.42, "weight": -0.10, "age": -0.16},
		"hold": {"R": "stf_stefania_true_heir_nodachi"},
		"seed": 1103,
	},
	{
		"id": "pc_henrix",
		"name": "Henrix",
		"subtitle": "Gaulish Longbowman · Talovolci",
		"preset_kind": "pc",
		"culture": "talovolci",
		"tier": "pc_henrix_talovolci",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_6",
		"skin": "#e6bfa4",
		"hair": "ponytail01",
		"beard": "",
		"hair_color": "#1e1916",
		"eye_color": "#4b5c3b",
		"ancestry": {"african": 0.02, "asian": 0.14, "caucasian": 0.84},
		"morph": {"height": 0.16, "muscle": 0.62, "weight": 0.06, "age": -0.18},
		"hold": {"L": "hnx_gaulish_carved_longbow"},
		"seed": 1104,
	},
	{
		"id": "pc_darmodhi",
		"name": "Darmodhi",
		"subtitle": "Twin-Spear Mercenary · Jimjam",
		"preset_kind": "pc",
		"culture": "jimjam",
		"tier": "pc_darmodhi_jimjam",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "ual_arms_folded",
		"skin": "#d2a384",
		"hair": "short02",
		"beard": "",
		"hair_color": "#261c16",
		"eye_color": "#3b281c",
		"ancestry": {"african": 0.16, "asian": 0.34, "caucasian": 0.50},
		"morph": {"height": 0.10, "muscle": 0.58, "weight": 0.04, "age": 0.08},
		"hold": {"R": "drm_darmodhi_twin_spear", "L": "drm_darmodhi_clay_pipe"},
		"seed": 1105,
	},
	{
		"id": "pc_jaqaar",
		"name": "Jaqaar",
		"subtitle": "Tiger Tribe Stalker · Beast Riders",
		"preset_kind": "pc",
		"culture": "beast_riders",
		"tier": "pc_jaqaar_tiger_tribe",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_7",
		"skin": "#a8744a",
		"hair": "braid01",
		"beard": "",
		"hair_color": "#1a1411",
		"eye_color": "#6a4c24",
		"ancestry": {"african": 0.14, "asian": 0.56, "caucasian": 0.30},
		"morph": {"height": 0.14, "muscle": 0.68, "weight": 0.06, "age": -0.10},
		"hold": {"L": "jqr_tiger_tribe_recurve_bow"},
		"seed": 1106,
	},
	{
		"id": "pc_rorri",
		"name": "Rorri the Braggart",
		"subtitle": "Fellgang Raider Champion · Fellgangs",
		"preset_kind": "pc",
		"culture": "fellgangs",
		"tier": "pc_rorri_the_braggart",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "unarmed_guard",
		"skin": "#d8cfc8",
		"hair": "long01",
		"beard": "",
		"hair_color": "#ece4d4",
		"eye_color": "#8c2620",
		"ancestry": {"african": 0.02, "asian": 0.08, "caucasian": 0.90},
		"morph": {"height": 0.24, "muscle": 0.88, "weight": 0.36, "age": 0.06},
		"hold": {"R": "rrr_braggart_notched_cleaver", "L": "rrr_braggart_bearded_hatchet"},
		"seed": 1107,
	},
	{
		"id": "pc_zeni",
		"name": "Zeni",
		"subtitle": "Twinless Spear-Sister · Yonni",
		"preset_kind": "pc",
		"culture": "yonni",
		"tier": "pc_yonni_twinless_maiden",
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_4",
		"skin": "#e0bfa6",
		"hair": "hair_f4_06_thick_left_shoulder_plait",
		"beard": "",
		"hair_color": "#171416",
		"eye_color": "#2e221d",
		"ancestry": {"african": 0.04, "asian": 0.78, "caucasian": 0.18},
		"morph": {"height": 0.08, "muscle": 0.54, "weight": -0.02, "age": -0.18},
		"hold": {"R": "msh_yonni_curved_sabre"},
		"seed": 1108,
	},
	{
		"id": "pc_kira",
		"name": "Kira",
		"subtitle": "Twin Greatblade Mercenary · Yonni",
		"preset_kind": "pc",
		"culture": "yonni",
		"tier": "pc_kira_yonni_twin",
		# The twins (the owner, 2026-12-06): one face, one hair colour, one outfit (Kira's pieces), in complementary dyes:
		# Kira white on blue, Kiri blue on white ("dye2": the cloth's light ground and its blue accents; metal stays metal).
		# Their portraits mirrored, each in her own light (the Sun-Dyad gold, the Moon-Dyad silver-blue; krator/kportrait.gd)
		"portrait": {"yaw": 26.0, "chest": 0.38, "lift": 0.03, "light": "#ffc35a"},
		# Their cloak (the owner, 2026-12-06): the Xanadu envoy cape, not the tier's yok_kira_f_cloak. That one is modelled as
		# a train (its hem 0.93 m behind her, its chains 1.2 m from a top 1.0 m up: it cannot hang) and its indigo is even,
		# with no folds to dye. No Yonni or neighbouring back piece both hangs and reaches the ankle (the long ones are the
		# same train, the mantles stop at the hip); the envoy cape hangs to 0.16 m and clears the mail skirt's flare
		"outfit": {"back": "xan_f_pc_envoy_cape"},
		"dye2": {"ground": "#efeae0", "accent": "#2c4f9e", "solid": ["back"]},   # (white, blue trim, a blue cloak dyed through)
		"rev": 2,                              # (load_store: replaces a saved copy of an older Kira once)
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_8",
		"skin": "#b87d56",
		"hair": "hair_f4_01_voluminous_dark_waves",
		"beard": "",
		"hair_color": "#1a1514",
		"eye_color": "#3d281c",
		"ancestry": {"african": 0.12, "asian": 0.56, "caucasian": 0.32},
		"morph": {"height": 0.10, "muscle": 0.58, "weight": 0.02, "age": -0.16},
		"hold": {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"},
		"seed": 1109,
	},
	{
		"id": "pc_kiri",
		"name": "Kiri",
		"subtitle": "Twin Mirror-Dyad · Yonni",
		"preset_kind": "pc",
		"culture": "yonni",
		"tier": "pc_kiri_yonni_twin",
		"portrait": {"yaw": -34.0, "chest": 0.38, "lift": 0.0, "light": "#8fb8ff"},
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_9",
		"skin": "#b87d56",
		# Kira's outfit, cloak and hair colour, blue on white (see Kira); her own style of hair, the people's twin shoulder braids
		"hair": "hair_f1_03_twin_shoulder_braids",
		"beard": "",
		"hair_color": "#1a1514",
		"eye_color": "#3d281c",
		"ancestry": {"african": 0.12, "asian": 0.56, "caucasian": 0.32},
		"morph": {"height": 0.10, "muscle": 0.54, "weight": 0.0, "age": -0.16},
		"outfit": {"head": "yok_kira_f_veil", "back": "xan_f_pc_envoy_cape", "torso": "yok_kira_f_cuirass",
			"gloves": "yok_kira_f_gauntlets", "legs": "yok_kira_f_mail_skirt", "feet": "yok_kira_f_greaves"},
		"dye2": {"ground": "#2c4f9e", "accent": "#efeae0", "solid": ["back"]},   # (blue, white trim, a white cloak dyed through)
		"hold": {"R": "msh_yonni_curved_sabre", "L": "msh_yonni_buckler_shield"},
		"seed": 1110,
		"rev": 4,                              # (load_store: replaces a saved copy of an older Kiri once)
	},
	{
		"id": "pc_rigo",
		"name": "Rigo",
		"subtitle": "Mercenary Musketeer · Izani",
		"preset_kind": "pc",
		"culture": "izani",
		"tier": "pc_rigo_iziz_musketeer",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_10",
		"skin": "#d6ab8b",
		"hair": "hair_s3_10_long_back_plait",
		"beard": "",
		"hair_color": "#1e1816",
		"eye_color": "#3b281e",
		"ancestry": {"african": 0.06, "asian": 0.68, "caucasian": 0.26},
		"morph": {"height": 0.12, "muscle": 0.58, "weight": 0.18, "age": -0.12},
		"hold": {"R": "msh_izani_aidol_voltigeur_musket"},
		"seed": 1111,
	},
	{
		"id": "pc_samyu",
		"name": "Samyu",
		"subtitle": "Golden Tears Guildsman · Xanadu",
		"preset_kind": "pc",
		"culture": "xanadu",
		"tier": "pc_samyu_golden_tears",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_11",
		"skin": "#b88d6b",
		"hair": "short02",
		"beard": "",
		"hair_color": "#2e231c",
		"eye_color": "#5c4028",
		"ancestry": {"african": 0.06, "asian": 0.58, "caucasian": 0.36},
		"morph": {"height": 0.14, "muscle": 0.72, "weight": 0.32, "age": -0.08},
		"hold": {"R": "xng_samyu_golden_tears_greataxe"},
		"seed": 1112,
	},
	{
		"id": "pc_yuri",
		"name": "Yuri",
		"subtitle": "Silkhead Free-Company Captain · Caravaneers",
		"preset_kind": "pc",
		"culture": "northern_pass_caravaneers",
		"tier": "pc_yuri_silkhead_mercenary",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "ual_arms_folded",
		"skin": "#2d221e",
		"hair": "short02",
		"beard": "Beard_Short",
		"hair_color": "#171413",
		"eye_color": "#36241b",
		"ancestry": {"african": 0.82, "asian": 0.04, "caucasian": 0.14},
		"morph": {"height": 0.18, "muscle": 0.74, "weight": 0.28, "age": -0.06},
		"hold": {"R": "kur_rep_longsword", "L": "kur_rep_longsword_scabbard"},
		"seed": 1113,
	},
	{
		"id": "pc_styv",
		"name": "Styv",
		"subtitle": "Mammoth Dual-Axe Brawler · Beast Riders",
		"preset_kind": "pc",
		"culture": "beast_riders",
		"tier": "pc_styv_mammoth_brawler",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "unarmed_guard",
		"skin": "#cfa084",
		"hair": "ponytail01",
		"beard": "beard_cm_03_fine_curled_handlebar",
		"hair_color": "#d94c8f",
		"eye_color": "#4a3525",
		"ancestry": {"african": 0.04, "asian": 0.18, "caucasian": 0.78},
		"morph": {"height": 0.18, "muscle": 0.94, "weight": 0.62, "age": 0.36},
		"hold": {"R": "brm_styv_mammoth_axe_r", "L": "brm_styv_mammoth_axe_l"},
		"seed": 1114,
	},
	{
		"id": "pc_tiger_huntress",
		"name": "Tiger Tribe Huntress",
		"subtitle": "Snow-Pelt Huntress · Beast Riders",
		"preset_kind": "pc",
		"culture": "beast_riders",
		"tier": "pc_tiger_tribe_huntress",
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_12",
		"skin": "#e3baa0",
		"hair": "hair_cf_07_high_cascade_ponytail_bangs",
		"beard": "",
		"hair_color": "#1a1514",
		"eye_color": "#584028",
		"ancestry": {"african": 0.04, "asian": 0.66, "caucasian": 0.30},
		"morph": {"height": 0.08, "muscle": 0.52, "weight": -0.04, "age": -0.18},
		"hold": {"L": "brt_tiger_fang_bow"},
		"seed": 1115,
	},
	{
		"id": "pc_landcrab_trapper",
		"name": "Land-Crab Trapper",
		"subtitle": "Barbed-Hoop Marsh Trapper · Beast Riders",
		"preset_kind": "pc",
		"culture": "beast_riders",
		"tier": "pc_landcrab_trapper",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_13",
		"skin": "#8c755e",
		"hair": "elvs_unkempt_french_braid",
		"beard": "",
		"hair_color": "#1e1a16",
		"eye_color": "#403224",
		"ancestry": {"african": 0.24, "asian": 0.48, "caucasian": 0.28},
		"morph": {"height": 0.06, "muscle": 0.48, "weight": -0.08, "age": 0.08},
		"hold": {"R": "brc_landcrab_barbed_hoop"},
		"seed": 1116,
	},
	{
		"id": "pc_baltasar",
		"name": "Baltasar",
		"subtitle": "Sabre-Sworn Warrior · Jimjam",
		"preset_kind": "pc",
		"culture": "jimjam",
		"tier": "pc_baltasar_jimjam_warrior",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_14",
		"skin": "#422b1e",
		"hair": "Dreads_with_Fade",
		"beard": "Beard_Short",
		"hair_color": "#14100e",
		"eye_color": "#2d1d12",
		"ancestry": {"african": 0.72, "asian": 0.14, "caucasian": 0.14},
		"morph": {"height": 0.16, "muscle": 0.72, "weight": 0.14, "age": -0.04},
		"hold": {"R": "msh_jimjam_talwar_sabre"},
		"seed": 1117,
	},
	{
		"id": "pc_rolo",
		"name": "Rolo",
		"subtitle": "Indigo-Cloak Master Thief · Jimjam",
		"preset_kind": "pc",
		"culture": "jimjam",
		"tier": "pc_rolo_jimjam_thief",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_15",
		"skin": "#2b1e19",
		"hair": "braided_curly_beads4",
		"beard": "",
		"hair_color": "#120f0e",
		"eye_color": "#342216",
		"ancestry": {"african": 0.76, "asian": 0.12, "caucasian": 0.12},
		"morph": {"height": -0.02, "muscle": 0.42, "weight": -0.14, "age": -0.16},
		"hold": {"R": "msh_jimjam_katar_dagger"},
		"seed": 1118,
	},
	{
		"id": "pc_kamal",
		"name": "Kamal",
		"subtitle": "Jezail Highwayman · Dasri",
		"preset_kind": "pc",
		"culture": "dasri",
		"tier": "pc_kamal_dasri_bandit",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_1",
		"skin": "#997052",
		"hair": "short02",
		"beard": "Beard_Short",
		"hair_color": "#181310",
		"eye_color": "#382416",
		"ancestry": {"african": 0.28, "asian": 0.22, "caucasian": 0.50},
		"morph": {"height": 0.10, "muscle": 0.54, "weight": 0.0, "age": 0.04},
		"hold": {"R": "msh_dasri_jezail_musket"},
		"seed": 1119,
	},
	{
		"id": "pc_arcology_diver",
		"name": "Dasri Arcology Diver",
		"subtitle": "Light-Keeper Delver · Dasri",
		"preset_kind": "pc",
		"culture": "dasri",
		"tier": "pc_dasri_arcology_diver",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_4",
		"skin": "#8f684d",
		"hair": "short02",
		"beard": "",
		"hair_color": "#181310",
		"eye_color": "#3c2818",
		"ancestry": {"african": 0.28, "asian": 0.24, "caucasian": 0.48},
		"morph": {"height": 0.08, "muscle": 0.48, "weight": -0.04, "age": -0.06},
		"hold": {"R": "dsn_arcology_beacon_staff"},
		"seed": 1120,
	},
	{
		"id": "pc_remius",
		"name": "Remius",
		"subtitle": "Relic-Lancer · Order of Historians",
		"preset_kind": "pc",
		"culture": "historians",
		"tier": "pc_relic_lancer",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_6",
		"skin": "#b4845e",
		"hair": "short02",
		"beard": "",
		"hair_color": "#14100e",
		"eye_color": "#3b2414",
		"ancestry": {"african": 0.26, "asian": 0.48, "caucasian": 0.26},
		"morph": {"height": 0.12, "muscle": 0.52, "weight": 0.02, "age": -0.10},
		"hold": {"R": "relic_futuristic_carbine"},
		"seed": 1121,
	},
	{
		"id": "pc_legatus",
		"name": "Solar Legatus",
		"subtitle": "Imperial Legatus · Izani",
		"preset_kind": "pc",
		"culture": "izani",
		"tier": "pc_legatus",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "ual_arms_folded",
		"skin": "#d0a482",
		"hair": "short02",
		"beard": "",
		"hair_color": "#1e1612",
		"eye_color": "#3e2b1c",
		"ancestry": {"african": 0.08, "asian": 0.22, "caucasian": 0.70},
		"morph": {"height": 0.16, "muscle": 0.64, "weight": 0.08, "age": 0.06},
		"hold": {"R": "msh_centurion_sword", "L": "msh_centurion_shield"},
		"seed": 1122,
	},
	{
		"id": "pc_yuni_white_blade",
		"name": "White-Blade Captain",
		"subtitle": "Stalker-Hunter Ranger · Yuni",
		"preset_kind": "pc",
		"culture": "yuni",
		"tier": "pc_yuni_white_blade_captain",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_8",
		"skin": "#d6a988",
		"hair": "short02",
		"beard": "",
		"hair_color": "#2b1d14",
		"eye_color": "#4e6a80",
		"ancestry": {"african": 0.08, "asian": 0.18, "caucasian": 0.74},
		"morph": {"height": 0.14, "muscle": 0.62, "weight": 0.06, "age": 0.12},
		"hold": {"R": "msh_stalker_salvaged_hook_blade", "L": "yuni_stalker_pneumatic_harpooner"},
		"seed": 1123,
	},
	{
		"id": "pc_compass_lithomancer",
		"name": "Compass Lithomancer",
		"subtitle": "Zero-Iron Magnet Delver · Geomancers",
		"preset_kind": "pc",
		"culture": "geomancers",
		"tier": "pc_compass_lithomancer",
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_5",
		"skin": "#c89672",
		"hair": "ponytail01",
		"beard": "",
		"hair_color": "#1a1412",
		"eye_color": "#4a7c59",
		"ancestry": {"african": 0.18, "asian": 0.42, "caucasian": 0.40},
		"morph": {"height": 0.08, "muscle": 0.48, "weight": 0.02, "age": -0.06},
		"hold": {"R": "geo_compass_bronze_pick", "L": "geo_lodestone_luopan"},
		"seed": 1124,
	},
	{
		"id": "pc_howl_trickster_runner",
		"name": "Howl Trickster-Runner",
		"subtitle": "Canyon Contour Relay Scout · Coyote Men",
		"preset_kind": "pc",
		"culture": "coyote_men",
		"tier": "pc_howl_trickster_runner",
		"rev": 1,                              # (load_store: a copy saved when its culture was unknown fell to jimjam, drawn as a plain human)
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_7",
		"skin": "#b6885c",
		"hair": "",
		"beard": "",
		"hair_color": "#2a1f18",
		"eye_color": "#c89228",
		"ancestry": {"african": 0.15, "asian": 0.45, "caucasian": 0.40},
		"morph": {"height": 0.22, "muscle": 0.56, "weight": -0.08, "age": -0.08},
		"hold": {"R": "coy_bronze_socketed_axe", "L": "coy_ostrich_egg_spout_flask"},
		"seed": 1125,
	},
	{
		"id": "pc_korona_toad_pathfinder",
		"name": "Toad-Lake Pathfinder",
		"subtitle": "Inner-Lake Silk-Span Scout · Korona",
		"preset_kind": "pc",
		"culture": "korona_tribes",
		"tier": "pc_korona_toad_pathfinder",
		"rev": 1,                              # (load_store: a copy saved when its culture was unknown fell to jimjam, drawn as a plain human)
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_9",
		"skin": "#4e7a52",
		"hair": "",
		"beard": "",
		"hair_color": "#1c2a1e",
		"eye_color": "#d49a2a",
		"ancestry": {"african": 0.25, "asian": 0.50, "caucasian": 0.25},
		"morph": {"height": -0.04, "muscle": 0.46, "weight": 0.04, "age": -0.04},
		"hold": {"R": "kor_toad_barbed_guide_gaff", "L": "kor_lacefan_glow_globe"},
		"seed": 1126,
	},
	{
		"id": "pc_hoar_table_reagent_hunter",
		"name": "Hoar-Table Hunter",
		"subtitle": "High-Mesa Reagent Cliff-Runner · Korona",
		"preset_kind": "pc",
		"culture": "korona_tribes",
		"tier": "pc_hoar_table_reagent_hunter",
		"rev": 1,                              # (load_store: a copy saved when its culture was unknown fell to jimjam, drawn as a plain human)
		"gender": "female",
		"show_headgear": true,
		"idle_clip": "idle_11",
		"skin": "#d6c8c4",
		"hair": "braid01",
		"beard": "",
		"hair_color": "#231a24",
		"eye_color": "#5d4c7a",
		"ancestry": {"african": 0.08, "asian": 0.58, "caucasian": 0.34},
		"morph": {"height": 0.06, "muscle": 0.52, "weight": -0.04, "age": -0.10},
		"hold": {"R": "kor_obsidian_macuahuitl_club", "L": "kor_lacefan_glow_globe"},
		"seed": 1127,
	},
	{
		"id": "pc_bus_wizard",
		"name": "The Bus Wizard",
		"subtitle": "Bus Wizard · Hook",
		"preset_kind": "pc",
		"culture": "islanders",
		"tier": "pc_bus_wizard",
		"gender": "male",
		"show_headgear": true,
		"idle_clip": "idle_9",
		"skin": "#6e4532",
		"hair": "",
		"beard": "grinsegold_full_beard",
		"hair_color": "#16110e",
		"eye_color": "#2a1a12",
		"ancestry": {"african": 0.86, "asian": 0.06, "caucasian": 0.08},
		"morph": {"height": 0.0, "muscle": 0.30, "weight": 0.34, "age": 0.06, "proportions": 0.10,
				"mouth-angles-down-up": 1.0, "mouth-scale-horiz-decr-incr": 0.30, "cheek-volume-decr-incr": 0.35, "grin": 1.0},
		"hold": {},
		"seed": 1128,
	},
]

const OUTFIT_SLOTS := ["head", "torso", "gloves", "legs", "feet", "back"]
static var _peoples_cache: Dictionary = {}
static var _outfit_ids_cache: Dictionary = {}
static var _kit_cache: Dictionary = {}
static var _thumb_tex_cache: Dictionary = {}
static var _store_path_override: String = ""


# ---------------------------------------------------------------------------
# Culture Metadata & Kit Queries (Merged with Godot-Native 1K PBR Kits!)
# ---------------------------------------------------------------------------

static func get_allowed_cultures() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for c in ALLOWED_CULTURES:
		out.append(c.duplicate(true))
	return out


static func is_allowed_culture(culture_id: String) -> bool:
	for c in ALLOWED_CULTURES:
		if String(c["id"]) == culture_id:
			return true
	return false


static func get_culture_meta(culture_id: String) -> Dictionary:
	for c in ALLOWED_CULTURES:
		if String(c["id"]) == culture_id:
			return c
	# a Recruitable PC's own people outside the creator's list (the Coyote Men, the Korona tribes): named as itself, the
	# rest (spar style and hold) the first culture's, as before. Named Jimjam, the creator showed Coyote as one
	var pdict := get_people_dict(culture_id)
	if not pdict.is_empty():
		var m: Dictionary = (ALLOWED_CULTURES[0] as Dictionary).duplicate(true)
		m["id"] = culture_id
		m["label"] = String(pdict.get("name", culture_id))
		m["outfit_label"] = "%s (the hero's own)" % String(pdict.get("name", culture_id))
		return m
	return ALLOWED_CULTURES[0]


static func get_allowed_idle_clips() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ic in ALLOWED_IDLE_CLIPS:
		out.append(ic.duplicate(true))
	return out


static func is_allowed_idle_clip(clip_id: String) -> bool:
	for ic in ALLOWED_IDLE_CLIPS:
		if String(ic["id"]) == clip_id:
			return true
	return false


static func get_idle_clip_label(clip_id: String) -> String:
	for ic in ALLOWED_IDLE_CLIPS:
		if String(ic["id"]) == clip_id:
			return String(ic["label"])
	return "Idle"


static func _ensure_peoples() -> void:
	if not _peoples_cache.is_empty():
		return
	var merged_arr: Array = KCharNativeKits.load_merged_peoples_array(CHAR_DIR)
	for p in merged_arr:
		if p is Dictionary and p.has("id"):
			var pid := String(p["id"])
			var pc: Dictionary = (p as Dictionary).duplicate(true)
			if pid == "eternian":
				pc["skin"] = ETERNIAN_HUMAN_SKINS.duplicate()
			_peoples_cache[pid] = pc


static func get_people_dict(culture_id: String) -> Dictionary:
	_ensure_peoples()
	return _peoples_cache.get(culture_id, {})


static func get_kit_dict(body_id: String) -> Dictionary:
	var clean_body := "mpfb_female" if body_id == "mpfb_female" else "mpfb_male"
	if _kit_cache.has(clean_body):
		return _kit_cache[clean_body]
	var kpath := "%s/%s/kit.json" % [CHAR_DIR, clean_body]
	if FileAccess.file_exists(kpath):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(kpath))
		if parsed is Dictionary:
			KCharNativeKits.merge_kit(CHAR_DIR, clean_body, parsed)
			_kit_cache[clean_body] = parsed
			return parsed
	return {}


static func get_verified_hairs(kit: Dictionary, culture_id: String = "") -> Array[Dictionary]:
	var pref_list: Array[Dictionary] = []
	var rest_list: Array[Dictionary] = []
	if kit.is_empty() or not (kit.get("items") is Array):
		return rest_list
	var sex := String(kit.get("body", "mpfb_male")).trim_prefix("mpfb_")
	var pdict := get_people_dict(culture_id)
	var cstyles: Array = pdict.get("styles", {}).get(sex, []) if pdict.get("styles") is Dictionary else []
	var cstyle_set := {}
	for s in cstyles:
		cstyle_set[String(s)] = true

	for it_v in kit["items"]:
		if not (it_v is Dictionary):
			continue
		var it: Dictionary = it_v
		if String(it.get("slot", "")) != "hair":
			continue
		var g_tag = it.get("gender", null)
		if g_tag != null and String(g_tag) != "" and String(g_tag) != sex:
			continue
		var glb_rel := String(it.get("glb", ""))
		if glb_rel == "" or not FileAccess.file_exists("%s/%s" % [CHAR_DIR, glb_rel]):
			continue
		if cstyle_set.has(String(it["id"])):
			pref_list.append(it)
		else:
			rest_list.append(it)
	pref_list.append_array(rest_list)
	return pref_list


static func get_verified_beards(kit: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if kit.is_empty() or String(kit.get("body", "")) != "mpfb_male":
		return out
	for it_v in kit.get("items", []):
		if not (it_v is Dictionary):
			continue
		var it: Dictionary = it_v
		if String(it.get("slot", "")) != "beard":
			continue
		var bid := String(it.get("id", ""))
		if bid == "" or bid.begins_with("beard_s"):
			continue
		var glb_rel := String(it.get("glb", ""))
		if glb_rel == "":
			continue
		var glb_full := "%s/%s" % [CHAR_DIR, glb_rel]
		var gsh_full := glb_full.trim_suffix(".glb") + ".gshapes.bin"
		if FileAccess.file_exists(glb_full) and FileAccess.file_exists(gsh_full):
			out.append(it)
	return out


static func random_cultural_name(culture_id: String, gender: String, seed_val: int = -1) -> String:
	var cmeta := get_culture_meta(culture_id)
	var key := "names_f" if gender == "female" else "names_m"
	var arr: Array = cmeta.get(key, ["Kiran Mirkettu"])
	if arr.is_empty():
		return "Wayfarer"
	var idx := posmod(seed_val, arr.size()) if seed_val >= 0 else int(Time.get_ticks_usec() % maxi(1, arr.size()))
	return String(arr[idx]).strip_edges()


# ---------------------------------------------------------------------------
# Medium-Size Preset Thumbnails (`user://preset_thumbs/` + `res://data/characters/preset_thumbs/`)
# ---------------------------------------------------------------------------

static func invalidate_preset_thumbnail(preset_id: String) -> void:
	_thumb_tex_cache.erase(preset_id)


static func save_preset_thumbnail_image(preset_id: String, img: Image) -> void:
	if preset_id == "" or img == null or img.is_empty():
		return
	var clean_id := preset_id.replace("/", "_").replace("\\", "_").replace(":", "_")
	var abs_dir := ProjectSettings.globalize_path(USER_THUMB_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var out_img := img.duplicate() as Image
	if out_img.get_width() != 180 or out_img.get_height() != 220:
		# Center-crop to 9:11 portrait aspect before resizing so proportions never stretch
		var src_w := float(out_img.get_width())
		var src_h := float(out_img.get_height())
		var want_aspect := 180.0 / 220.0
		var crop_w := int(src_w)
		var crop_h := int(src_h)
		if src_w / maxf(1.0, src_h) > want_aspect:
			crop_w = maxi(1, int(round(src_h * want_aspect)))
		else:
			crop_h = maxi(1, int(round(src_w / want_aspect)))
		var cx := maxi(0, int((int(src_w) - crop_w) / 2))
		var cy := maxi(0, int((int(src_h) - crop_h) * 0.22))
		out_img = out_img.get_region(Rect2i(cx, cy, mini(crop_w, int(src_w) - cx), mini(crop_h, int(src_h) - cy)))
		out_img.resize(180, 220, Image.INTERPOLATE_LANCZOS)
	out_img.save_png("%s/%s.png" % [abs_dir, clean_id])
	_thumb_tex_cache[preset_id] = ImageTexture.create_from_image(out_img)


static func get_preset_thumbnail_texture(preset: Dictionary) -> Texture2D:
	var pid := String(preset.get("id", "")).strip_edges()
	if pid != "" and _thumb_tex_cache.has(pid):
		return _thumb_tex_cache[pid] as Texture2D

	var clean_id := pid.replace("/", "_").replace("\\", "_").replace(":", "_")
	for cand in [
		"%s/%s.png" % [USER_THUMB_DIR, clean_id],
		"%s/%s.png" % [RES_THUMB_DIR, clean_id],
	]:
		var abs_p := ProjectSettings.globalize_path(cand)
		if FileAccess.file_exists(abs_p):
			var img := Image.load_from_file(abs_p)
			if img != null and not img.is_empty():
				var tex := ImageTexture.create_from_image(img)
				if pid != "":
					_thumb_tex_cache[pid] = tex
				return tex
		elif FileAccess.file_exists(cand):
			var res_tex := load(cand) as Texture2D
			if res_tex != null:
				if pid != "":
					_thumb_tex_cache[pid] = res_tex
				return res_tex

	# Crisp procedural portrait-silhouette fallback card texture (used in headless tests or fresh custom drafts)
	var fallback := _build_fallback_portrait_texture(preset)
	if pid != "":
		_thumb_tex_cache[pid] = fallback
	return fallback


static func _build_fallback_portrait_texture(preset: Dictionary) -> ImageTexture:
	var w := 144
	var h := 176
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var is_pc := String(preset.get("preset_kind", "")) == "pc" or String(preset.get("tier", "")).begins_with("pc_")
	var bg_top := Color(0.18, 0.14, 0.09) if is_pc else Color(0.13, 0.12, 0.15)
	var bg_bot := Color(0.08, 0.07, 0.06)
	var skin_col := Color.html(_clean_hex(preset.get("skin", "#c0926b"), "#c0926b"))
	var hair_col := Color.html(_clean_hex(preset.get("hair_color", "#1f1813"), "#1f1813"))
	var rim_col := Color(0.92, 0.76, 0.36, 0.45) if is_pc else Color(0.55, 0.62, 0.72, 0.35)
	for y in h:
		var ty := float(y) / float(h - 1)
		var row_bg := bg_top.lerp(bg_bot, ty)
		for x in w:
			var dx := (float(x) - 72.0) / 72.0
			var dy_head := (float(y) - 58.0) / 26.0
			var dy_sh := (float(y) - 148.0) / 52.0
			var c := row_bg
			if dx * dx * 4.4 + dy_head * dy_head <= 1.0:
				c = hair_col if float(y) < 46.0 else skin_col
			elif absf(dx) <= 0.62 and dy_sh * dy_sh + dx * dx * 1.9 <= 1.0 and y >= 86:
				c = skin_col.darkened(0.42).lerp(rim_col, 0.35)
			img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------------------
# Persistent Preset Store (`user://character_presets.json`)
# ---------------------------------------------------------------------------

static func set_store_path_override(path: String) -> void:
	_store_path_override = path.strip_edges()


static func get_store_path() -> String:
	if _store_path_override != "":
		return _store_path_override
	for raw in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := String(raw).strip_edges()
		if a.begins_with("--presets-file="):
			var p := a.trim_prefix("--presets-file=").strip_edges().trim_prefix("\"").trim_suffix("\"")
			if p != "":
				return p
	return DEFAULT_STORE_PATH


static func make_recruitable_pc_presets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for spec in RECRUITABLE_PC_SPECS:
		out.append(sanitize_preset(spec))
	return out


static func make_default_presets() -> Array[Dictionary]:
	var out: Array[Dictionary] = [
		sanitize_preset({
			"id": "preset_1",
			"name": "Kiran Mirkettu",
			"subtitle": "Royal Pass Caravaneer · Jimjam",
			"preset_kind": "custom",
			"culture": "jimjam",
			"gender": "male",
			"show_headgear": true,
			"idle_clip": "idle",
			"skin": "#a0744f",
			"hair": "cortu_short_messy_hair",
			"beard": "Beard_Short",
			"hair_color": "#1a1511",
			"eye_color": "#3b2414",
			"ancestry": {"african": 0.24, "asian": 0.20, "caucasian": 0.56},
			"morph": {
				"height": 0.08,
				"muscle": 0.28,
				"weight": -0.04,
				"age": -0.06,
				"proportions": 0.06,
				"chin-prominent-decr-incr": 0.14,
				"cheek-bones-decr-incr": 0.12,
			},
			"seed": 101,
		}),
		sanitize_preset({
			"id": "preset_2",
			"name": "Shirin Darbandi",
			"subtitle": "Two-Horns Caravaneer · Xanadu",
			"preset_kind": "custom",
			"culture": "xanadu",
			"gender": "female",
			"show_headgear": true,
			"idle_clip": "idle_3",
			"skin": "#bc8e66",
			"hair": "elvs_reverse_french_braid_bun",
			"beard": "",
			"hair_color": "#1d1713",
			"eye_color": "#5a3a22",
			"ancestry": {"african": 0.10, "asian": 0.52, "caucasian": 0.38},
			"morph": {
				"height": 0.04,
				"muscle": 0.22,
				"weight": -0.08,
				"age": -0.14,
				"proportions": 0.05,
				"eye-eyefold-angle-down-up": 0.16,
				"cheek-bones-decr-incr": 0.18,
			},
			"seed": 202,
		}),
		sanitize_preset({
			"id": "preset_3",
			"name": "Torstein Halvorsen",
			"subtitle": "Alpine Yak-Drover · Free Clans",
			"preset_kind": "custom",
			"culture": "rustic_clansmen",
			"gender": "male",
			"show_headgear": false,
			"idle_clip": "ual_arms_folded",
			"skin": "#e8c6ad",
			"hair": "braid01",
			"beard": "rehmanpolanski_beard_viking",
			"hair_color": "#8e4f2a",
			"eye_color": "#4e6a80",
			"ancestry": {"african": 0.02, "asian": 0.06, "caucasian": 0.92},
			"morph": {
				"height": 0.18,
				"muscle": 0.42,
				"weight": 0.08,
				"age": 0.10,
				"proportions": 0.08,
				"chin-bones-decr-incr": 0.22,
			},
			"seed": 303,
		}),
	]
	out.append_array(make_recruitable_pc_presets())
	return out


static func sanitize_preset(raw: Dictionary) -> Dictionary:
	var tier_check := String(raw.get("tier", "")).strip_edges()
	var pkind_check := String(raw.get("preset_kind", "pc" if tier_check.begins_with("pc_") else "custom")).strip_edges()
	var cid := String(raw.get("culture", "jimjam")).strip_edges()
	if not is_allowed_culture(cid) and not (pkind_check == "pc" and not get_people_dict(cid).is_empty()):
		cid = "jimjam"
	var gen_raw := String(raw.get("gender", "male")).strip_edges().to_lower()
	var gender := "female" if gen_raw in ["female", "f", "mpfb_female"] else "male"
	var pdict := get_people_dict(cid)
	var cmeta := get_culture_meta(cid)

	var default_skins: Array = ETERNIAN_HUMAN_SKINS if cid == "eternian" else (pdict.get("skin", ["#c0926b"]) as Array)
	var default_hairs: Array = pdict.get("hair", ["#1f1813"]) as Array
	var default_eyes: Array = pdict.get("eyes", ["#3b2414"]) as Array

	var skin_hex := _clean_hex(raw.get("skin", ""), String(default_skins[0]) if not default_skins.is_empty() else "#c0926b")
	var hair_col_hex := _clean_hex(raw.get("hair_color", ""), String(default_hairs[0]) if not default_hairs.is_empty() else "#1f1813")
	var eye_col_hex := _clean_hex(raw.get("eye_color", ""), String(default_eyes[0]) if not default_eyes.is_empty() else "#3b2414")

	var hair_val := String(raw["hair"]).strip_edges() if raw.get("hair") != null else ""
	var beard_val := String(raw["beard"]).strip_edges() if (gender == "male" and raw.get("beard") != null) else ""

	var anc_in: Dictionary = raw.get("ancestry", {}) if raw.get("ancestry") is Dictionary else {}
	var p_anc: Dictionary = pdict.get("ancestry", {}) if pdict.get("ancestry") is Dictionary else {}
	var anc_out := {
		"african": clampf(float(anc_in.get("african", _mid_range(p_anc.get("african", [0.15, 0.30]), 0.20))), 0.0, 1.0),
		"asian": clampf(float(anc_in.get("asian", _mid_range(p_anc.get("asian", [0.20, 0.40]), 0.30))), 0.0, 1.0),
		"caucasian": clampf(float(anc_in.get("caucasian", _mid_range(p_anc.get("caucasian", [0.35, 0.65]), 0.50))), 0.0, 1.0),
	}
	if float(anc_out["african"]) + float(anc_out["asian"]) + float(anc_out["caucasian"]) <= 0.001:
		anc_out = {"african": 0.20, "asian": 0.30, "caucasian": 0.50}

	var morph_in: Dictionary = raw.get("morph", {}) if raw.get("morph") is Dictionary else {}
	var morph_out := {}
	for k in morph_in.keys():
		var ks := String(k)
		if BANNED_MORPH_IDS.has(ks):
			continue
		var v = morph_in[k]
		if v is float or v is int:
			morph_out[ks] = snappedf(clampf(float(v), -1.0, 1.0), 0.001)
	# A 0 is a choice too. Left out, the outfit's own value stands in its place (build_kchar_record): Kiri and Kamal, 0 in the
	# roster, were drawn at their outfits' weight, 0.48 and 0.54, until 2026-12-25. A copy saved before that lacks its 0, and so
	# does one whose slider the creator put back to 0: what the roster names of a character and its preset leaves out is 0
	if tier_check != "":
		for spec: Dictionary in RECRUITABLE_PC_SPECS:
			if String(spec["tier"]) == tier_check:
				for k0: String in (spec["morph"] as Dictionary):
					if not morph_out.has(k0):
						morph_out[k0] = 0.0

	var pid := String(raw.get("id", "")).strip_edges()
	if pid == "":
		pid = "preset_%d" % int(Time.get_unix_time_from_system() * 1000.0)

	var sd := int(raw.get("seed", 101))
	var nm := String(raw.get("name", "")).strip_edges()
	if nm == "":
		nm = random_cultural_name(cid, gender, absi(sd))

	var idle_raw := String(raw.get("idle_clip", "idle")).strip_edges()
	if idle_raw == "dozing":                # (saved when Dozing was the chair's clip: they sit on the ground with it now)
		idle_raw = "sit_floor_doze"
	var idle_clean := idle_raw if is_allowed_idle_clip(idle_raw) else "idle"

	var tier_s := String(raw.get("tier", "")).strip_edges()
	var pkind := String(raw.get("preset_kind", "pc" if tier_s.begins_with("pc_") else "custom")).strip_edges()
	var sub_s := String(raw.get("subtitle", "")).strip_edges()
	if sub_s == "":
		var short_c := String(cmeta.get("label", cid)).split("(")[0].strip_edges()
		sub_s = ("Recruitable PC · " + short_c) if pkind == "pc" else ("%s · %s" % [String(cmeta.get("outfit_label", "Adventurer")), short_c])

	var hold_in: Dictionary = raw.get("hold", {}) if raw.get("hold") is Dictionary else {}
	var hold_clean := sanitize_hold_props(hold_in)

	var out_dict := {
		"id": pid,
		"name": nm,
		"subtitle": sub_s,
		"preset_kind": pkind,
		"culture": cid,
		"tier": tier_s,
		"gender": gender,
		"show_headgear": bool(raw.get("show_headgear", true)),
		"idle_clip": idle_clean,
		"skin": skin_hex,
		"hair": hair_val,
		"beard": beard_val,
		"hair_color": hair_col_hex,
		"eye_color": eye_col_hex,
		"ancestry": anc_out,
		"morph": morph_out,
		"seed": sd,
	}
	if not hold_clean.is_empty():
		out_dict["hold"] = hold_clean
	# clothes chosen in the creator's outfit tab, slot by slot: a piece's id, or "-" for nothing worn there
	var outfit_in: Dictionary = raw.get("outfit", {}) if raw.get("outfit") is Dictionary else {}
	var outfit_clean := {}
	for sl_o in OUTFIT_SLOTS:
		var v_o: String = String(outfit_in.get(sl_o, "")).strip_edges()
		if v_o != "":
			outfit_clean[sl_o] = v_o
	if not outfit_clean.is_empty():
		out_dict["outfit"] = outfit_clean
	# how its portrait is drawn (krator/kportrait.gd): yaw (degrees the face is turned), chest (metres under the head's
	# joint the frame runs to), lift (metres the eye is above the face), light (the rim light's colour). Kept only if set
	var por_in: Dictionary = raw.get("portrait", {}) if raw.get("portrait") is Dictionary else {}
	var por_out := {}
	for pk: Array in [["yaw", -60.0, 60.0], ["chest", 0.15, 0.8], ["lift", -0.2, 0.2]]:
		if por_in.get(pk[0]) is float or por_in.get(pk[0]) is int:
			por_out[pk[0]] = clampf(float(por_in[pk[0]]), float(pk[1]), float(pk[2]))
	if str(por_in.get("light", "")).strip_edges() != "":
		por_out["light"] = _clean_hex(por_in["light"], "#b3d6ff")
	if not por_out.is_empty():
		out_dict["portrait"] = por_out
	# a two-tone dye over every garment (kchar_figure._garment: the cloth's light ground and its blue accents; metal kept)
	var d2_in: Dictionary = raw.get("dye2", {}) if raw.get("dye2") is Dictionary else {}
	if str(d2_in.get("ground", "")).strip_edges() != "":
		out_dict["dye2"] = {"ground": _clean_hex(d2_in["ground"], "#ffffff"), "accent": _clean_hex(d2_in.get("accent", ""), "#ffffff")}
		for list_key: String in ["swap", "solid"]:       # slots dyed the other way round; slots dyed through in the accent
			var list_out: Array = []
			for s_v: Variant in (d2_in.get(list_key, []) as Array if d2_in.get(list_key) is Array else []):
				if OUTFIT_SLOTS.has(str(s_v)):
					list_out.append(str(s_v))
			if not list_out.is_empty():
				(out_dict["dye2"] as Dictionary)[list_key] = list_out
	# a built-in preset's revision (load_store: a higher one replaces a saved copy once)
	if int(raw.get("rev", 0)) > 0:
		out_dict["rev"] = int(raw["rev"])
	# a game's character (krator/korigins.gd): the origin it started from, and the origin's stats, which replace the
	# build's own in build_combat_spec_from_preset (0-100 each). A preset without them is as it was
	if str(raw.get("origin", "")).strip_edges() != "":
		out_dict["origin"] = str(raw["origin"]).strip_edges()
	if raw.get("stats") is Dictionary:
		var st_clean := {}
		for k_s: Variant in (raw["stats"] as Dictionary):
			var v_s: Variant = (raw["stats"] as Dictionary)[k_s]
			if v_s is float or v_s is int:
				st_clean[str(k_s)] = clampf(float(v_s), 0.0, 100.0)
		if not st_clean.is_empty():
			out_dict["stats"] = st_clean
	return out_dict


static func _mid_range(v: Variant, fallback: float) -> float:
	if v is Array and (v as Array).size() >= 2:
		return (float(v[0]) + float(v[1])) * 0.5
	elif v is float or v is int:
		return float(v)
	return fallback


static func _clean_hex(v: Variant, fallback: String) -> String:
	var s := String(v if v != null else "").strip_edges()
	if s.length() == 7 and s.begins_with("#"):
		return s.to_lower()
	if s.length() == 6 and not s.begins_with("#"):
		return ("#" + s).to_lower()
	return fallback.to_lower()


static func load_store() -> Dictionary:
	var spath := get_store_path()
	if FileAccess.file_exists(spath):
		var txt := FileAccess.get_file_as_string(spath)
		var parsed = JSON.parse_string(txt)
		if parsed is Dictionary:
			var raw_list: Array = parsed.get("presets", []) if parsed.get("presets") is Array else []
			var deleted_arr: Array = parsed.get("deleted_builtin_ids", []) if parsed.get("deleted_builtin_ids") is Array else []
			var deleted_set := {}
			for did in deleted_arr:
				deleted_set[String(did)] = true
			var clean_list: Array[Dictionary] = []
			var seen_ids := {}
			# a Recruitable PC whose built-in look was revised ("rev" above the stored copy's) replaces the stored copy once
			# (2026-12-06: Kiri's own hair and outfit; a saved copy of the old twin would have hidden them)
			var pc_by_id := {}
			for pc_r in make_recruitable_pc_presets():
				pc_by_id[String(pc_r["id"])] = pc_r
			var added_any := false
			for item in raw_list:
				if item is Dictionary:
					var cp := sanitize_preset(item)
					var spec_v: Variant = pc_by_id.get(String(cp["id"]))
					if spec_v is Dictionary and int((spec_v as Dictionary).get("rev", 0)) > int(cp.get("rev", 0)):
						cp = (spec_v as Dictionary).duplicate(true)
						added_any = true
					seen_ids[String(cp["id"])] = true
					clean_list.append(cp)
			# Auto-merge any newly added Recruitable PC presets so existing stores receive them automatically!
			for pc_p in make_recruitable_pc_presets():
				var pc_id := String(pc_p["id"])
				if not seen_ids.has(pc_id) and not deleted_set.has(pc_id):
					clean_list.append(pc_p)
					seen_ids[pc_id] = true
					added_any = true
			if not clean_list.is_empty():
				var sel_id := String(parsed.get("selected_id", "")).strip_edges()
				var found_sel := false
				for cp2 in clean_list:
					if String(cp2["id"]) == sel_id:
						found_sel = true
						break
				if not found_sel:
					sel_id = String(clean_list[0]["id"])
				var res_store := {
					"selected_id": sel_id,
					"presets": clean_list,
					"deleted_builtin_ids": deleted_arr,
				}
				if added_any:
					save_store(res_store)
				return res_store

	var defaults := make_default_presets()
	var init_store := {
		"selected_id": String(defaults[0]["id"]),
		"presets": defaults,
		"deleted_builtin_ids": [],
	}
	save_store(init_store)
	return init_store


static func save_store(store: Dictionary) -> void:
	var spath := get_store_path()
	var abs_p := ProjectSettings.globalize_path(spath) if (spath.begins_with("user://") or spath.begins_with("res://")) else spath
	DirAccess.make_dir_recursive_absolute(abs_p.get_base_dir())
	var f := FileAccess.open(spath, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(store, "\t"))
		f.close()


static func get_presets() -> Array:
	var st := load_store()
	return st["presets"] as Array


static func get_preset_by_id(preset_id: String) -> Dictionary:
	var st := load_store()
	for p_v in (st["presets"] as Array):
		var p: Dictionary = p_v
		if String(p.get("id", "")) == preset_id:
			return p.duplicate(true)
	return {}


static func get_active_preset() -> Dictionary:
	var st := load_store()
	var sel_id := String(st.get("selected_id", ""))
	var list: Array = st.get("presets", [])
	for p_v in list:
		var p: Dictionary = p_v
		if String(p.get("id", "")) == sel_id:
			return p.duplicate(true)
	if not list.is_empty():
		return (list[0] as Dictionary).duplicate(true)
	return make_default_presets()[0]


static func set_active_preset_id(preset_id: String) -> void:
	var st := load_store()
	for p_v in (st["presets"] as Array):
		var p: Dictionary = p_v
		if String(p.get("id", "")) == preset_id:
			st["selected_id"] = preset_id
			save_store(st)
			return


static func upsert_preset(preset: Dictionary, make_active: bool = true) -> Dictionary:
	var clean := sanitize_preset(preset)
	var st := load_store()
	var list: Array = st.get("presets", [])
	var deleted_arr: Array = st.get("deleted_builtin_ids", []) if st.get("deleted_builtin_ids") is Array else []
	deleted_arr.erase(String(clean["id"]))
	var replaced := false
	for i in range(list.size()):
		var cur: Dictionary = list[i]
		if String(cur.get("id", "")) == String(clean["id"]):
			list[i] = clean
			replaced = true
			break
	if not replaced:
		list.append(clean)
	st["presets"] = list
	st["deleted_builtin_ids"] = deleted_arr
	if make_active or String(st.get("selected_id", "")) == "":
		st["selected_id"] = String(clean["id"])
	save_store(st)
	return clean.duplicate(true)


static func delete_preset(preset_id: String) -> void:
	var st := load_store()
	var list: Array = st.get("presets", [])
	var deleted_arr: Array = st.get("deleted_builtin_ids", []) if st.get("deleted_builtin_ids") is Array else []
	if preset_id.begins_with("pc_") and not deleted_arr.has(preset_id):
		deleted_arr.append(preset_id)
	for i in range(list.size() - 1, -1, -1):
		if String((list[i] as Dictionary).get("id", "")) == preset_id:
			list.remove_at(i)
	if list.is_empty():
		deleted_arr.clear()
		list = make_default_presets()
	var sel := String(st.get("selected_id", ""))
	var still_exists := false
	for p_v in list:
		if String((p_v as Dictionary).get("id", "")) == sel:
			still_exists = true
			break
	if not still_exists:
		st["selected_id"] = String((list[0] as Dictionary)["id"])
	st["presets"] = list
	st["deleted_builtin_ids"] = deleted_arr
	save_store(st)


static func roll_random_preset(seed_val: int, culture_id: String, gender: String, keep_id: String = "", keep_name: String = "", keep_idle: String = "") -> Dictionary:
	var cid := culture_id if is_allowed_culture(culture_id) else "jimjam"
	var gen := "female" if gender == "female" else "male"
	var body_id := "mpfb_female" if gen == "female" else "mpfb_male"
	var kit := get_kit_dict(body_id)
	var pdict := get_people_dict(cid)
	var rec := KChar.stranger(seed_val, kit, pdict if not pdict.is_empty() else null, 0.48) if not kit.is_empty() else {}
	var mv: Dictionary = rec.get("morph", {}) if rec.get("morph") is Dictionary else {}
	mv.erase("ear-shape-pointed-triangle")

	var beard_s := ""
	if gen == "male" and rec.get("beard") != null:
		var bid := String(rec["beard"])
		if FileAccess.file_exists("%s/pieces/mpfb_male/%s.gshapes.bin" % [CHAR_DIR, bid]) and not bid.begins_with("beard_s"):
			beard_s = bid

	var hair_s := String(rec["hair"]) if rec.get("hair") != null else ""
	if hair_s != "" and not FileAccess.file_exists("%s/pieces/%s/%s.glb" % [CHAR_DIR, body_id, hair_s]):
		var v_hairs := get_verified_hairs(kit, cid)
		hair_s = String(v_hairs[posmod(seed_val, v_hairs.size())]["id"]) if not v_hairs.is_empty() else ""

	return sanitize_preset({
		"id": keep_id if keep_id != "" else ("preset_%d" % int(Time.get_unix_time_from_system() * 1000.0)),
		"name": keep_name if keep_name != "" else random_cultural_name(cid, gen, absi(seed_val)),
		"preset_kind": "custom",
		"culture": cid,
		"tier": "",
		"gender": gen,
		"show_headgear": true,
		"idle_clip": keep_idle if keep_idle != "" else "idle",
		"skin": rec.get("skin", "#c0926b"),
		"hair": hair_s,
		"beard": beard_s,
		"hair_color": rec.get("hair_color", "#1f1813"),
		"eye_color": rec.get("eye_color", "#3b2414"),
		"ancestry": rec.get("ancestry", {}),
		"morph": mv,
		"seed": seed_val,
	})


# ---------------------------------------------------------------------------
# KChar Record Builder, Figure Spawner & Kenshi+ Combat Spec Builder
# ---------------------------------------------------------------------------

static func build_kchar_record(preset: Dictionary, kit: Dictionary) -> Dictionary:
	var p := sanitize_preset(preset)
	var body_fb := "mpfb_female" if String(p["gender"]) == "female" else "mpfb_male"
	if kit.is_empty():
		kit = get_kit_dict(body_fb)
	var rec := KChar.blank(kit)
	var cid := String(p["culture"])
	var cmeta := get_culture_meta(cid)
	var req_tier := String(p.get("tier", "")).strip_edges()
	var tier_id := req_tier if req_tier != "" else String(cmeta["tier"])
	var body_id := String(kit.get("body", body_fb))
	var sex := body_id.trim_prefix("mpfb_")

	rec["people"] = cid
	rec["tier"] = tier_id
	rec["mods"] = []

	var pdict := get_people_dict(cid)
	var outfits_sex: Dictionary = pdict.get("outfits", {}).get(sex, {}) if pdict.get("outfits") is Dictionary else {}
	if not outfits_sex.has(tier_id) and req_tier != "":
		tier_id = String(cmeta["tier"])
		rec["tier"] = tier_id
	var outfit: Dictionary = outfits_sex.get(tier_id, {}) if outfits_sex.get(tier_id) is Dictionary else {}
	if String(p.get("preset_kind", "")) == "pc":
		if outfit.get("mods") is Array and not (outfit["mods"] as Array).is_empty():
			rec["mods"] = (outfit["mods"] as Array).duplicate()
		elif pdict.get("mods") is Array and not (pdict["mods"] as Array).is_empty():
			rec["mods"] = (pdict["mods"] as Array).duplicate()
	var show_hat := bool(p.get("show_headgear", true))

	# 1. Equip verified cultural caravaneer OR Recruitable PC hero outfit
	for slot in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
		if slot == "head" and not show_hat:
			rec["armour"]["head"] = null
			continue
		var want = outfit.get(slot)
		var valid_id = null
		if want != null:
			var want_s := String(want)
			for it_v in kit.get("items", []):
				var it: Dictionary = it_v
				if String(it.get("id", "")) == want_s and String(it.get("slot", "")) == slot and KChar.fits(it, rec, kit):
					var glb_rel := String(it.get("glb", ""))
					if glb_rel != "" and FileAccess.file_exists("%s/%s" % [CHAR_DIR, glb_rel]):
						valid_id = want_s
					break
		rec["armour"][slot] = valid_id

	if req_tier != "" and not pdict.is_empty():
		StudioData.apply_outfit_set_overrides(rec, pdict, body_id, tier_id)
		if not show_hat and rec.get("armour") is Dictionary:
			(rec["armour"] as Dictionary)["head"] = null

	# 2. Apply custom hair & verified morph-safe beard
	var want_hair := String(p.get("hair", "")).strip_edges()
	if want_hair != "":
		rec["hair"] = null
		for it_h in kit.get("items", []):
			var hd: Dictionary = it_h
			if String(hd.get("id", "")) == want_hair and String(hd.get("slot", "")) == "hair":
				var h_glb := String(hd.get("glb", ""))
				if h_glb != "" and FileAccess.file_exists("%s/%s" % [CHAR_DIR, h_glb]):
					rec["hair"] = want_hair
				break
		if rec["hair"] == null:
			var v_hairs := get_verified_hairs(kit, cid)
			if not v_hairs.is_empty():
				rec["hair"] = String(v_hairs[posmod(int(p.get("seed", 101)), v_hairs.size())]["id"])
	elif req_tier == "":
		rec["hair"] = null

	var want_beard := String(p.get("beard", "")).strip_edges()
	if sex == "male" and want_beard != "" and not want_beard.begins_with("beard_s"):
		rec["beard"] = null
		for it_b in kit.get("items", []):
			var bd: Dictionary = it_b
			if String(bd.get("id", "")) == want_beard and String(bd.get("slot", "")) == "beard":
				var b_glb := "%s/%s" % [CHAR_DIR, String(bd.get("glb", ""))]
				var b_gsh := b_glb.trim_suffix(".glb") + ".gshapes.bin"
				if FileAccess.file_exists(b_glb) and FileAccess.file_exists(b_gsh):
					rec["beard"] = want_beard
				break
	elif sex != "male" or want_beard == "":
		rec["beard"] = null

	# 3. Colors, Ancestry & Morphs (strictly human — pointed ears stripped)
	rec["skin"] = String(p.get("skin", "#c0926b"))
	if p.has("skin_metallic"):
		rec["skin_metallic"] = float(p.get("skin_metallic", 0.0))
	if p.has("tier"):
		rec["tier"] = String(p.get("tier", ""))
	rec["hair_color"] = String(p.get("hair_color", "#1f1813"))
	rec["eye_color"] = String(p.get("eye_color", "#3b2414"))
	rec["ancestry"] = (p.get("ancestry", {"african": 0.2, "asian": 0.3, "caucasian": 0.5}) as Dictionary).duplicate(true)

	var valid_morphs := {}
	if rec.get("morph") is Dictionary:
		for k0 in (rec["morph"] as Dictionary).keys():
			var ks0 := String(k0)
			if not BANNED_MORPH_IDS.has(ks0):
				valid_morphs[ks0] = clampf(float(rec["morph"][k0]), -1.0, 1.0)
	var src_morph: Dictionary = p.get("morph", {}) if p.get("morph") is Dictionary else {}
	var kit_morph_list: Array = kit.get("morph", {}).get("morphs", [])
	var known_ids := {}
	for km in kit_morph_list:
		if km is Dictionary and km.has("id"):
			known_ids[String(km["id"])] = true
	for mk in src_morph.keys():
		var mks := String(mk)
		if BANNED_MORPH_IDS.has(mks):
			continue
		if known_ids.is_empty() or known_ids.has(mks):
			valid_morphs[mks] = clampf(float(src_morph[mk]), -1.0, 1.0)
	rec["morph"] = valid_morphs

	# the creator's outfit choices over the people's own: a piece of this body's kit for that slot (its model there), or
	# nothing; then, with head gear hidden, the head and any other piece over the face come off
	var p_out: Dictionary = p.get("outfit", {}) if p.get("outfit") is Dictionary else {}
	for sl_o in p_out:
		var want_o := String(p_out[sl_o])
		if want_o == "-":
			rec["armour"][sl_o] = null
			continue
		for it_o in kit.get("items", []):
			var io: Dictionary = it_o
			if String(io.get("id", "")) == want_o and String(io.get("slot", "")) == String(sl_o):
				if FileAccess.file_exists("%s/%s" % [CHAR_DIR, String(io.get("glb", ""))]):
					rec["armour"][sl_o] = want_o
				break
	if not show_hat:
		rec["armour"]["head"] = null
		for sl_f in (rec["armour"] as Dictionary).keys():
			var worn_f = rec["armour"][sl_f]
			if worn_f == null:
				continue
			for it_f in kit.get("items", []):
				if String((it_f as Dictionary).get("id", "")) == String(worn_f):
					if bool((it_f as Dictionary).get("covers_face", false)):
						rec["armour"][sl_f] = null
					break

	var p_hold: Dictionary = p.get("hold", {}) if p.get("hold") is Dictionary else {}
	rec["hold"] = sanitize_hold_props(p_hold)
	if p.get("dye2") is Dictionary:
		rec["dye2"] = (p["dye2"] as Dictionary).duplicate()
	return rec


## every piece any people's outfit names (all sexes, all tiers): a piece of the kit in none of them is an orphan
static func outfit_piece_ids() -> Dictionary:
	if not _outfit_ids_cache.is_empty():
		return _outfit_ids_cache
	_ensure_peoples()
	for cid in _peoples_cache:
		var pd: Dictionary = _peoples_cache[cid]
		var outs: Variant = pd.get("outfits", {})
		if not (outs is Dictionary):
			continue
		for sex in (outs as Dictionary):
			var tiers: Variant = (outs as Dictionary)[sex]
			if not (tiers is Dictionary):
				continue
			for tier in (tiers as Dictionary):
				var o: Variant = (tiers as Dictionary)[tier]
				if not (o is Dictionary):
					continue
				for sl in (o as Dictionary):
					var v: Variant = (o as Dictionary)[sl]
					if v is String:
						_outfit_ids_cache[String(v)] = true
	return _outfit_ids_cache


## what can be worn in a slot by this body, in three groups: [label, id] for this people's pieces, other peoples', and
## the orphans (in no people's outfit); each a piece whose model is there
static func outfit_choices(body_id: String, culture_id: String, slot: String) -> Dictionary:
	var kit := get_kit_dict(body_id)
	var named := outfit_piece_ids()
	var out := {"own": [], "others": [], "orphaned": []}
	for it_v in kit.get("items", []):
		var it: Dictionary = it_v
		if String(it.get("slot", "")) != slot or String(it.get("glb", "")) == "":
			continue
		if not FileAccess.file_exists("%s/%s" % [CHAR_DIR, String(it["glb"])]):
			continue
		var id := String(it["id"])
		var label := String(it.get("name", id))
		var cult := String(it.get("culture", ""))
		var grp := "orphaned" if not named.has(id) else ("own" if cult == culture_id else "others")
		(out[grp] as Array).append([label, id])
	for g in out:
		(out[g] as Array).sort_custom(func(a: Array, b: Array) -> bool: return String(a[0]) < String(b[0]))
	return out


static func spawn_figure_from_preset(preset: Dictionary = {}, start_in_a_pose: bool = false, equip_held_props: bool = true) -> KCharFigure:
	if not KratorSimCrowd.has_character_pieces():
		return null
	var p := get_active_preset() if preset.is_empty() else sanitize_preset(preset)
	var body_id := "mpfb_female" if String(p.get("gender", "male")) == "female" else "mpfb_male"
	if not ALLOWED_BODIES.has(body_id):
		body_id = "mpfb_male"
	# a character made in the creator (or any preset with morphs of its own) is a full figure, with its pieces' blend
	# shapes: the crowd's cached figure leaves the morphs and the ancestry out, and would draw it as the base body
	var full: bool = String(p.get("preset_kind", "")) == "custom" or not (p.get("morph", {}) as Dictionary).is_empty()
	var fig: KCharFigure = null
	if full:
		fig = KCharFigure.new()
		fig.load_body(CHAR_DIR, body_id)
	else:
		fig = KratorSimCrowd.create_cached_figure(body_id)
	if fig == null:
		return null
	fig.eye_window = true                 # a head piece that hangs over the eyes leaves them clear
	var rec := build_kchar_record(p, fig.kit)
	fig.apply(rec)
	if equip_held_props and rec.get("hold") is Dictionary and not (rec["hold"] as Dictionary).is_empty():
		fig.hold(rec["hold"] as Dictionary)
	fig.cloth = true
	if start_in_a_pose:
		fig.play("")
	else:
		var want_idle := String(p.get("idle_clip", "idle"))
		if fig.player != null and not fig.player.has_animation(want_idle):
			want_idle = "idle"
		fig.play(want_idle)
		fig._process(0.1)
	return fig


static func sanitize_hold_props(hold_spec: Dictionary) -> Dictionary:
	if hold_spec.is_empty():
		return {}
	var out := {}
	for side in ["R", "L"]:
		var pid = hold_spec.get(side)
		if pid != null and String(pid) != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(pid)]):
			out[side] = String(pid)
		else:
			var fb = hold_spec.get(side + "_fallback")
			if fb != null and String(fb) != "" and FileAccess.file_exists("%s/pieces/props/%s.glb" % [CHAR_DIR, String(fb)]):
				out[side] = String(fb)
	if out.has("R") or out.has("L"):
		if hold_spec.has("both") and out.has("R") and not out.has("L"):
			out["both"] = bool(hold_spec["both"])
		elif hold_spec.has("both"):
			out["both"] = bool(hold_spec["both"])
		elif out.has("R") and not out.has("L") and String(out["R"]).contains("spear"):
			out["both"] = true
		else:
			out["both"] = false
	return out


static func build_combat_spec_from_preset(preset: Dictionary) -> Dictionary:
	var p := get_active_preset() if preset.is_empty() else sanitize_preset(preset)
	var cid := String(p["culture"])
	var cmeta := get_culture_meta(cid)
	var body_id := "mpfb_female" if String(p["gender"]) == "female" else "mpfb_male"
	var tier_s := String(p.get("tier", "")).strip_edges()
	if tier_s == "":
		tier_s = String(cmeta.get("tier", "trade"))

	var p_hold: Dictionary = p.get("hold", {}) if p.get("hold") is Dictionary else {}
	var clean_hold := sanitize_hold_props(p_hold)
	var style_s := String(cmeta.get("spar_style", "martial_arts"))
	if not clean_hold.is_empty():
		style_s = "polearm" if clean_hold.has("R") else "martial_arts"
	else:
		var raw_hold: Dictionary = cmeta.get("spar_hold", {}) if cmeta.get("spar_hold") is Dictionary else {}
		clean_hold = sanitize_hold_props(raw_hold)
		if style_s == "polearm" and not clean_hold.has("R"):
			if FileAccess.file_exists("%s/pieces/props/msh_xanadu_spear.glb" % CHAR_DIR):
				clean_hold = {"R": "msh_xanadu_spear", "both": true}
			elif FileAccess.file_exists("%s/pieces/props/spear.glb" % CHAR_DIR):
				clean_hold = {"R": "spear", "both": true}
			else:
				style_s = "martial_arts"
				clean_hold = {}

	var mv: Dictionary = p.get("morph", {}) if p.get("morph") is Dictionary else {}
	var m_mus := clampf(float(mv.get("muscle", 0.0)), -1.0, 1.0)
	var m_hgt := clampf(float(mv.get("height", 0.0)), -1.0, 1.0)
	var m_wgt := clampf(float(mv.get("weight", 0.0)), -1.0, 1.0)

	var stats := {
		"martial_arts": clampf((84.0 if style_s == "martial_arts" else 72.0) + m_mus * 5.0, 56.0, 95.0),
		"melee_atk": clampf((83.0 if style_s == "polearm" else 76.0) + m_mus * 6.0 + m_hgt * 3.0, 56.0, 95.0),
		"melee_def": clampf(81.0 + m_hgt * 3.0 + m_mus * 2.0, 56.0, 95.0),
		"dodge": clampf(79.0 - m_wgt * 7.0 - m_hgt * 2.0, 54.0, 94.0),
		"toughness": clampf(73.0 + m_wgt * 8.0 + m_mus * 6.0, 54.0, 94.0),
		"strength": clampf(68.0 + m_mus * 14.0 + m_wgt * 6.0 + m_hgt * 4.0, 50.0, 95.0),
		"dexterity": clampf(81.0 - m_wgt * 6.0 + m_mus * 4.0, 56.0, 95.0),
		"athletics": clampf(64.0 + m_mus * 8.0 - m_wgt * 8.0, 40.0, 92.0),
		"stealth": clampf(52.0 - m_hgt * 6.0 - m_wgt * 6.0, 30.0, 88.0),
		"leadership": clampf(50.0 + clampf(float(mv.get("age", 0.0)), -1.0, 1.0) * 30.0 + m_hgt * 4.0, 30.0, 85.0),
	}
	# a game's character: its origin's stats (a novice starts low), in place of the build's
	if p.get("stats") is Dictionary:
		for k_o: Variant in (p["stats"] as Dictionary):
			stats[str(k_o)] = float((p["stats"] as Dictionary)[k_o])

	return {
		"id": "user_preset_" + String(p["id"]),
		"is_user_preset": true,
		"preset_id": String(p["id"]),
		"preset_data": p.duplicate(true),
		"name": String(p["name"]),
		"title": String(p.get("subtitle", "%s · %s" % [String(cmeta.get("label", cid)), String(cmeta.get("outfit_label", "Adventurer"))])),
		"people": cid,
		"tier": tier_s,
		"body": body_id,
		"seed": int(p.get("seed", 101)),
		"style": style_s,
		"clear_back": false,
		"hold": clean_hold,
		"morph": mv.duplicate(true),
		"stats": stats,
		"stance": KCombatBrain.Stance.BALANCED,
	}


# ---------------------------------------------------------------------------
# Reusable 3rd-Person Exploration Walker Avatar Rig
# ---------------------------------------------------------------------------

static func attach_to_walker(parent_node: Node3D, foot_offset_y: float = 0.0, fallback_mesh: Node3D = null) -> WalkerAvatarRig:
	var rig := WalkerAvatarRig.new()
	rig.name = "PlayerAvatarRig"
	rig._api = load("res://krator/player_avatar.gd")
	rig.foot_offset_y = foot_offset_y
	rig.fallback_mesh = fallback_mesh
	rig.position = Vector3(0.0, foot_offset_y, 0.0)
	rig.visible = false
	if fallback_mesh != null and is_instance_valid(fallback_mesh):
		fallback_mesh.visible = false
	if parent_node != null:
		parent_node.add_child(rig)
		parent_node.add_to_group(&"k_trampler")
	rig.reload_from_active_preset()
	return rig


class WalkerAvatarRig extends Node3D:
	var _api: Script = null
	var fig: KCharFigure = null
	var fallback_mesh: Node3D = null
	var foot_offset_y: float = 0.0
	var foot_lift: float = 0.0         # how high the ground's own lumps stand under him, followed in a tenth of a second (krator/near_lift.gd)
	var active_preset_id: String = ""
	var active_preset_data: Dictionary = {}
	var idle_clip: String = "idle"
	var current_yaw: float = 0.0
	var current_clip: String = "idle"
	var _yaw_initialized: bool = false
	const KCharLocomotionScript := preload("res://krator/character/kchar_locomotion.gd")
	var _yaw_prev: float = 0.0
	var lean_in: bool = true              # the lean into a turn (KCharLocomotion)
	var foot_ik: bool = true              # the feet placed on stairs and slopes (KCharFootIK)
	var ground_query := Callable()        # Callable(world: Vector3) -> float: a host whose ground is not a collider sets it
	var hero: Node3D = null            # --hero-pc: krator/hero/hero_stand_in.gd stands where the figure would (the figure stays, hidden)
	var _hero_asked: int = -1
	var legs: KCharStride = null       # the clip and its pace by the speed gone at, so the feet hold the ground
	var strides: Node3D = null         # --hero-gait: the same, moving this figure (krator/hero/hero_gait.gd): his strides, feet that hold
	var _strides_for: KCharFigure = null

	func _asked(flag: String, env: String, data: String) -> bool:
		return (flag in OS.get_cmdline_user_args() or flag in OS.get_cmdline_args() or OS.get_environment(env) == "1") and FileAccess.file_exists(data)

	# the hero on this preset's build, made on first use; null when nobody asked for him or he cannot be built (then the figure is shown as ever)
	func _hero_here() -> Node3D:
		if _hero_asked < 0:
			_hero_asked = 0
			if _asked("--hero-pc", "KRATOR_HERO_PC", "res://data/hero/char/hero.bin"):
				var h: Node3D = (load("res://krator/hero/hero_stand_in.gd") as GDScript).new()
				add_child(h)
				if bool(h.call("setup", get_parent(), null, fig.record if fig != null and is_instance_valid(fig) else {})):
					hero = h
					_hero_asked = 1
				else:
					h.queue_free()
		return hero

	# this figure's captured strides, made anew for each figure; null when nobody asked or it is not built like a man
	func _strides_here() -> Node3D:
		if fig != _strides_for:
			_strides_for = fig
			if strides != null:
				strides.queue_free()
				strides = null
			if _asked("--hero-gait", "KRATOR_HERO_GAIT", "res://data/hero/char/gaits.bin"):
				var s: Node3D = (load("res://krator/hero/hero_stand_in.gd") as GDScript).new()
				add_child(s)
				if bool(s.call("setup", get_parent(), fig)):
					strides = s
				else:
					s.queue_free()
		return strides

	func _show_hero(on: bool) -> void:
		if hero != null:
			hero.visible = on
		if fig != null and is_instance_valid(fig):
			fig.visible = not on

	func _sync_hero(dt: float, vel: Vector3, cam_yaw_rad: float) -> void:
		visible = not _hidden_for_portrait()
		_show_hero(true)
		if fallback_mesh != null and is_instance_valid(fallback_mesh):
			fallback_mesh.visible = false
		if not _yaw_initialized:
			current_yaw = wrapf(cam_yaw_rad + PI, -PI, PI)
			_yaw_initialized = true
		if Vector2(vel.x, vel.z).length() >= 0.25:
			current_yaw = atan2(vel.x, vel.z)      # he turns to it on a spring of his own
		hero.call("sync", dt, global_position, vel, current_yaw)
		current_clip = "hero"

	func _hidden_for_portrait() -> bool:
		if is_inside_tree() and get_tree() != null and get_tree().root != null:
			var talk_hud := get_tree().root.find_child("NpcTalkHUD", true, false)
			return talk_hud != null and bool(talk_hud.get("_walker_hidden_for_portrait"))
		return false

	func reload_from_active_preset() -> void:
		var api: Script = _api if _api != null else load("res://krator/player_avatar.gd")
		var act: Dictionary = api.call("get_active_preset") as Dictionary
		reload_from_preset(act)

	func reload_from_preset(preset: Dictionary) -> void:
		if fig != null and is_instance_valid(fig):
			if fig.get_parent() == self:
				remove_child(fig)
			fig.queue_free()
			fig = null
		if hero != null:                       # another build: he is fitted to it when next shown
			hero.queue_free()
			hero = null
			_hero_asked = -1
		var api: Script = _api if _api != null else load("res://krator/player_avatar.gd")
		var clean: Dictionary = api.call("sanitize_preset", preset) as Dictionary
		active_preset_id = String(clean.get("id", ""))
		active_preset_data = clean
		idle_clip = String(clean.get("idle_clip", "idle"))
		position = Vector3(0.0, foot_offset_y, 0.0)
		fig = api.call("spawn_figure_from_preset", clean, false, true) as KCharFigure
		if fig != null:
			fig.name = "AvatarFigure"
			fig.position = Vector3.ZERO
			# the avatar steps the figure itself (_process below): Godot turns the figure's processing back on at _ready,
			# so it is switched off once the figure is ready, not before add_child (else it is posed twice a frame)
			fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
			add_child(fig)
			current_clip = fig._clip if fig._clip != "" else idle_clip
			if fallback_mesh != null and is_instance_valid(fallback_mesh):
				fallback_mesh.visible = false
		_make_early.call_deferred()

	# whoever was asked for is made with the rest of the world, not at his first step on screen, where it stopped the game for a second
	func _make_early() -> void:
		if _hero_here() == null and fig != null and is_instance_valid(fig):
			_strides_here()

	func snap_yaw(cam_yaw_rad: float) -> void:
		current_yaw = wrapf(cam_yaw_rad + PI, -PI, PI)
		_yaw_initialized = true
		if is_inside_tree():
			global_rotation = Vector3(0.0, current_yaw, 0.0)
		else:
			rotation = Vector3(0.0, current_yaw, 0.0)

	func sync_walker(
		dt: float,
		is_walk_mode: bool,
		is_first_person: bool,
		world_horiz_vel: Vector3,
		cam_yaw_rad: float,
		_is_sprinting: bool = false        # (the legs go by the speed itself, whatever was asked for)
	) -> void:
		var under := NearLift.at(global_position.x, global_position.z) if is_walk_mode and is_inside_tree() else 0.0
		foot_lift = lerpf(foot_lift, under, 1.0 - exp(-dt / 0.08))
		position = Vector3(0.0, foot_offset_y + foot_lift, 0.0)
		var should_show := is_walk_mode and (not is_first_person)

		if should_show and _hero_here() != null:
			_sync_hero(dt, world_horiz_vel, cam_yaw_rad)
			return

		if fig == null or not is_instance_valid(fig):
			visible = false
			if fallback_mesh != null and is_instance_valid(fallback_mesh):
				fallback_mesh.visible = should_show
			return

		if fallback_mesh != null and is_instance_valid(fallback_mesh):
			fallback_mesh.visible = false

		if not should_show:
			visible = false
			_yaw_initialized = false
			return

		visible = not _hidden_for_portrait()

		var h_spd := Vector2(world_horiz_vel.x, world_horiz_vel.z).length()
		if not _yaw_initialized:
			current_yaw = wrapf(cam_yaw_rad + PI, -PI, PI)
			_yaw_initialized = true
		if _strides_here() != null:
			if h_spd >= 0.25:
				current_yaw = atan2(world_horiz_vel.x, world_horiz_vel.z)
			var stands := idle_clip if idle_clip != "" and fig.player != null and fig.player.has_animation(idle_clip) else "idle"
			if fig._clip != stands:
				fig.seat_legs("")
				fig.play(stands)
				current_clip = stands
			fig.cloth = true
			strides.call("sync", dt, global_position, world_horiz_vel, current_yaw)
			return
		if h_spd >= 0.25:
			var want_yaw := atan2(world_horiz_vel.x, world_horiz_vel.z)
			current_yaw = lerp_angle(current_yaw, want_yaw, clampf(dt * 12.0, 0.0, 1.0))

		if is_inside_tree():
			global_rotation = Vector3(0.0, current_yaw, 0.0)
		else:
			rotation = Vector3(0.0, current_yaw, 0.0)

		if legs == null or legs.fig != fig:
			legs = KCharStride.new(fig)
		var want_clip := idle_clip if idle_clip != "" else "idle"
		var clip_rate := 1.0
		if h_spd >= 0.25:
			var gait := legs.pace(h_spd)
			want_clip = gait[0]
			clip_rate = gait[1]
		if not fig.player.has_animation(want_clip):
			want_clip = "idle"

		if fig._clip != want_clip:
			fig.seat_legs("")
			legs.change(want_clip)
			current_clip = want_clip

		# the lean into a turn, and the feet on stairs and slopes
		var yaw_rate := wrapf(current_yaw - _yaw_prev, -PI, PI) / dt if dt > 1e-4 else 0.0
		_yaw_prev = current_yaw
		if absf(yaw_rate) > 12.0:               # the first frame shown, a snap of the yaw: no turn to lean into
			yaw_rate = 0.0
		fig.lean = KCharLocomotionScript.lean_angle(h_spd, yaw_rate) if lean_in else 0.0
		fig.foot_ik = foot_ik
		fig.foot_ik_hold = false
		if not fig.foot_ground.is_valid() or fig.foot_ground.get_object() == self:
			fig.foot_ground = ground_query if ground_query.is_valid() else Callable(self, "_ray_ground")

		fig.cloth = true
		legs.step(dt, clip_rate)

	## the ground under a world point, by a ray against what the walker's body stands on (its collision mask): floors
	## indoors and stairs count. NAN where nothing is within reach of a foot
	func _ray_ground(wp: Vector3) -> float:
		if not is_inside_tree():
			return NAN
		var w3 := get_world_3d()
		if w3 == null or w3.direct_space_state == null:
			return NAN
		var y0 := global_position.y
		var q := PhysicsRayQueryParameters3D.create(Vector3(wp.x, y0 + 0.55, wp.z), Vector3(wp.x, y0 - 0.65, wp.z))
		var body := get_parent() as CollisionObject3D
		if body != null:
			q.collision_mask = body.collision_mask
			q.exclude = [body.get_rid()]
		var hit := w3.direct_space_state.intersect_ray(q)
		# (and the lumps the ground is drawn with there and the body does not feel: he is lifted by them himself, foot_lift)
		return float((hit["position"] as Vector3).y) + NearLift.at(wp.x, wp.z) if not hit.is_empty() else NAN

	func sync_mounted(
		dt: float,
		is_first_person: bool,
		beast_yaw_rad: float,
		saddle_y: float,
		beast_pitch_rad: float = 0.0,
		beast_bank_rad: float = 0.0
	) -> void:
		_show_hero(false)                  # he has no seat of his own yet: the figure rides
		if strides != null:                # nor have his strides: the figure sits by its own clip, and is given them again on the ground
			strides.hero.call("take_off")
			strides.queue_free()
			strides = null
			_strides_for = null
			fig.transform = Transform3D.IDENTITY
		if fig == null or not is_instance_valid(fig):
			visible = false
			return
		if fallback_mesh != null and is_instance_valid(fallback_mesh):
			fallback_mesh.visible = false
		visible = not is_first_person
		if not visible:
			return
		position = Vector3(0.0, foot_offset_y + saddle_y - 0.48, 0.0)
		current_yaw = beast_yaw_rad
		_yaw_initialized = true
		if is_inside_tree():
			global_rotation = Vector3(beast_pitch_rad * 0.65, beast_yaw_rad, beast_bank_rad)
		else:
			rotation = Vector3(beast_pitch_rad * 0.65, beast_yaw_rad, beast_bank_rad)
		if current_clip != "sit":
			if fig.player != null and fig.player.has_animation("sit"):
				fig.play("sit")
			fig.seat_legs("sit")
			current_clip = "sit"
		fig.foot_ik_hold = true                # riding: the saddle has the legs
		fig.lean = 0.0
		fig.cloth = true
		fig._process(clampf(dt, 0.0, 0.05))
