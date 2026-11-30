# KratorPlayerAvatar: Shared Human Character Preset Store, Verified 17-Culture Adventurer Builder,
# Kenshi+ Sparring Spec Adapter, and Reusable 3rd-Person Exploration Avatar Rig.
#
# === 3-Line Scene Integration (e.g. `skywatch.gd`, `kits_inspector.gd`, `world_walk.gd`) ===
#   var avatar_rig: KratorPlayerAvatar.WalkerAvatarRig = null
#   avatar_rig = KratorPlayerAvatar.attach_to_walker(walker, 0.0, walker_mesh)
#   avatar_rig.sync_walker(dt, walk_mode, first_person, Vector3(walker.velocity.x, 0.0, walker.velocity.z), yaw, is_sprinting)
class_name KratorPlayerAvatar
extends RefCounted

const CHAR_DIR := "res://data/characters"
const DEFAULT_STORE_PATH := "user://character_presets.json"
const ALLOWED_BODIES := ["mpfb_male", "mpfb_female"]
const BANNED_MORPH_IDS := {
	"ear-shape-pointed-triangle": true,
}

const ETERNIAN_HUMAN_SKINS: Array[String] = [
	"#f0d5be", "#dfb896", "#c69670", "#9c6d4c",
]

# Verified standing looping idle clips shared across both mpfb_male and mpfb_female rigs.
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
	{"id": "dozing", "label": "Dozing"},
	{"id": "unarmed_guard", "label": "Martial Guard"},
]

# Strictly curated 17 Verified Human Cultures (100% M+F .glb parity on disk; zero giants, zero non-humans).
const ALLOWED_CULTURES: Array[Dictionary] = [
	{
		"id": "jimjam",
		"label": "Jimjam (Jamṭōkku)",
		"tier": "pass_muleteer",
		"outfit_label": "Royal Pass Convoy Caravaneer",
		"spar_style": "polearm",
		"spar_hold": {"R": "msh_xanadu_spear", "L": "msh_jimjam_dhal_shield", "L_fallback": "msh_xanadu_sipar", "both": false},
		"names_m": ["Kiran Mirkeṭṭu", "Rohan Vānavan", "Devak Kaunṭar", "Arjun Peṭṭukār", "Taran Sūryavan"],
		"names_f": ["Kavita Mirkeṭṭu", "Meera Vānavan", "Ananya Peṭṭukār", "Priya Jyōtiṣi", "Lakshmi Kaunṭar"],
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
]

static var _peoples_cache: Dictionary = {}
static var _kit_cache: Dictionary = {}
static var _store_path_override: String = ""


# ---------------------------------------------------------------------------
# Culture Metadata & Kit Queries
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
	var ppath := CHAR_DIR + "/peoples.json"
	if FileAccess.file_exists(ppath):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(ppath))
		if parsed is Dictionary:
			for p in parsed.get("peoples", []):
				if p is Dictionary and p.has("id"):
					var pid := String(p["id"])
					var pc: Dictionary = (p as Dictionary).duplicate(true)
					if pid == "eternian":
						pc["skin"] = ETERNIAN_HUMAN_SKINS.duplicate()
					_peoples_cache[pid] = pc


static func get_people_dict(culture_id: String) -> Dictionary:
	_ensure_peoples()
	var d: Dictionary = _peoples_cache.get(culture_id, {})
	return d


static func get_kit_dict(body_id: String) -> Dictionary:
	var clean_body := "mpfb_female" if body_id == "mpfb_female" else "mpfb_male"
	if _kit_cache.has(clean_body):
		return _kit_cache[clean_body]
	var kpath := "%s/%s/kit.json" % [CHAR_DIR, clean_body]
	if FileAccess.file_exists(kpath):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(kpath))
		if parsed is Dictionary:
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
	var arr: Array = cmeta.get(key, ["Kiran Mirkeṭṭu"])
	if arr.is_empty():
		return "Wayfarer"
	var idx := 0
	if seed_val >= 0:
		idx = posmod(seed_val, arr.size())
	else:
		idx = int(Time.get_ticks_usec() % maxi(1, arr.size()))
	return String(arr[idx]).strip_edges()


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


static func make_default_presets() -> Array[Dictionary]:
	return [
		sanitize_preset({
			"id": "preset_1",
			"name": "Kiran Mirkeṭṭu",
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


static func sanitize_preset(raw: Dictionary) -> Dictionary:
	var cid := String(raw.get("culture", "jimjam")).strip_edges()
	if not is_allowed_culture(cid):
		cid = "jimjam"
	var gen_raw := String(raw.get("gender", "male")).strip_edges().to_lower()
	var gender := "female" if gen_raw in ["female", "f", "mpfb_female"] else "male"
	var pdict := get_people_dict(cid)

	var default_skins: Array = ETERNIAN_HUMAN_SKINS if cid == "eternian" else (pdict.get("skin", ["#c0926b"]) as Array)
	var default_hairs: Array = pdict.get("hair", ["#1f1813"]) as Array
	var default_eyes: Array = pdict.get("eyes", ["#3b2414"]) as Array

	var skin_hex := _clean_hex(raw.get("skin", ""), String(default_skins[0]) if not default_skins.is_empty() else "#c0926b")
	var hair_col_hex := _clean_hex(raw.get("hair_color", ""), String(default_hairs[0]) if not default_hairs.is_empty() else "#1f1813")
	var eye_col_hex := _clean_hex(raw.get("eye_color", ""), String(default_eyes[0]) if not default_eyes.is_empty() else "#3b2414")

	var hair_val := ""
	if raw.get("hair") != null:
		hair_val = String(raw["hair"]).strip_edges()
	var beard_val := ""
	if gender == "male" and raw.get("beard") != null:
		beard_val = String(raw["beard"]).strip_edges()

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
			var fv := clampf(float(v), -1.0, 1.0)
			if absf(fv) > 1e-4:
				morph_out[ks] = snappedf(fv, 0.001)

	var pid := String(raw.get("id", "")).strip_edges()
	if pid == "":
		pid = "preset_%d" % int(Time.get_unix_time_from_system() * 1000.0)

	var sd := int(raw.get("seed", 101))
	var nm := String(raw.get("name", "")).strip_edges()
	if nm == "":
		nm = random_cultural_name(cid, gender, absi(sd))

	var idle_raw := String(raw.get("idle_clip", "idle")).strip_edges()
	var idle_clean := idle_raw if is_allowed_idle_clip(idle_raw) else "idle"

	return {
		"id": pid,
		"name": nm,
		"culture": cid,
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
			var clean_list: Array[Dictionary] = []
			for item in raw_list:
				if item is Dictionary:
					clean_list.append(sanitize_preset(item))
			if not clean_list.is_empty():
				var sel_id := String(parsed.get("selected_id", "")).strip_edges()
				var found_sel := false
				for cp in clean_list:
					if String(cp["id"]) == sel_id:
						found_sel = true
						break
				if not found_sel:
					sel_id = String(clean_list[0]["id"])
				return {
					"selected_id": sel_id,
					"presets": clean_list,
				}

	var defaults := make_default_presets()
	var init_store := {
		"selected_id": String(defaults[0]["id"]),
		"presets": defaults,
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
	if make_active or String(st.get("selected_id", "")) == "":
		st["selected_id"] = String(clean["id"])
	save_store(st)
	return clean.duplicate(true)


static func delete_preset(preset_id: String) -> void:
	var st := load_store()
	var list: Array = st.get("presets", [])
	for i in range(list.size() - 1, -1, -1):
		if String((list[i] as Dictionary).get("id", "")) == preset_id:
			list.remove_at(i)
	if list.is_empty():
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
		"culture": cid,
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
	if kit.is_empty():
		var body_fb := "mpfb_female" if String(p["gender"]) == "female" else "mpfb_male"
		kit = get_kit_dict(body_fb)
	var rec := KChar.blank(kit)
	var cid := String(p["culture"])
	var cmeta := get_culture_meta(cid)
	var tier_id := String(cmeta["tier"])
	var body_id := String(kit.get("body", "mpfb_male"))
	var sex := body_id.trim_prefix("mpfb_")

	rec["people"] = cid
	rec["tier"] = tier_id
	rec["mods"] = []

	# 1. Equip verified cultural adventurer / caravaneer outfit (never non-human mods, no exploration weapons)
	var pdict := get_people_dict(cid)
	var outfits_sex: Dictionary = pdict.get("outfits", {}).get(sex, {}) if pdict.get("outfits") is Dictionary else {}
	var outfit: Dictionary = outfits_sex.get(tier_id, {}) if outfits_sex.get(tier_id) is Dictionary else {}
	var show_hat := bool(p.get("show_headgear", true))

	for slot in ["head", "torso", "gloves", "legs", "feet", "back", "implant"]:
		if slot == "head" and not show_hat:
			rec["armour"]["head"] = null
			continue
		if slot == "implant":
			rec["armour"]["implant"] = null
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

	# 2. Apply custom hair & verified morph-safe beard
	var want_hair := String(p.get("hair", "")).strip_edges()
	rec["hair"] = null
	if want_hair != "":
		for it_h in kit.get("items", []):
			var hd: Dictionary = it_h
			if String(hd.get("id", "")) == want_hair and String(hd.get("slot", "")) == "hair":
				var h_glb := String(hd.get("glb", ""))
				if h_glb != "" and FileAccess.file_exists("%s/%s" % [CHAR_DIR, h_glb]):
					rec["hair"] = want_hair
				break
		# If user switched Male <-> Female and previous hair ID was sex-specific, pick a verified fallback hair
		if rec["hair"] == null:
			var v_hairs := get_verified_hairs(kit, cid)
			if not v_hairs.is_empty():
				rec["hair"] = String(v_hairs[posmod(int(p.get("seed", 101)), v_hairs.size())]["id"])

	rec["beard"] = null
	var want_beard := String(p.get("beard", "")).strip_edges()
	if sex == "male" and want_beard != "" and not want_beard.begins_with("beard_s"):
		for it_b in kit.get("items", []):
			var bd: Dictionary = it_b
			if String(bd.get("id", "")) == want_beard and String(bd.get("slot", "")) == "beard":
				var b_glb := "%s/%s" % [CHAR_DIR, String(bd.get("glb", ""))]
				var b_gsh := b_glb.trim_suffix(".glb") + ".gshapes.bin"
				if FileAccess.file_exists(b_glb) and FileAccess.file_exists(b_gsh):
					rec["beard"] = want_beard
				break

	# 3. Colors, Ancestry & Morphs (strictly human — pointed ears stripped)
	rec["skin"] = String(p.get("skin", "#c0926b"))
	rec["hair_color"] = String(p.get("hair_color", "#1f1813"))
	rec["eye_color"] = String(p.get("eye_color", "#3b2414"))
	rec["ancestry"] = (p.get("ancestry", {"african": 0.2, "asian": 0.3, "caucasian": 0.5}) as Dictionary).duplicate(true)

	var valid_morphs := {}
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
	rec["hold"] = {}
	return rec


static func spawn_figure_from_preset(preset: Dictionary = {}, start_in_a_pose: bool = false) -> KCharFigure:
	if not KratorSimCrowd.has_character_pieces():
		return null
	var p := get_active_preset() if preset.is_empty() else sanitize_preset(preset)
	var body_id := "mpfb_female" if String(p.get("gender", "male")) == "female" else "mpfb_male"
	if not ALLOWED_BODIES.has(body_id):
		body_id = "mpfb_male"
	var fig := KratorSimCrowd.create_cached_figure(body_id)
	if fig == null:
		return null
	var rec := build_kchar_record(p, fig.kit)
	fig.apply(rec)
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

	var style_s := String(cmeta.get("spar_style", "martial_arts"))
	var raw_hold: Dictionary = cmeta.get("spar_hold", {}) if cmeta.get("spar_hold") is Dictionary else {}
	var clean_hold := sanitize_hold_props(raw_hold)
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
	}

	return {
		"id": "user_preset_" + String(p["id"]),
		"is_user_preset": true,
		"preset_id": String(p["id"]),
		"preset_data": p.duplicate(true),
		"name": String(p["name"]),
		"title": "%s · %s" % [String(cmeta.get("label", cid)), String(cmeta.get("outfit_label", "Adventurer"))],
		"people": cid,
		"tier": String(cmeta.get("tier", "trade")),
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
	rig.reload_from_active_preset()
	return rig


class WalkerAvatarRig extends Node3D:
	var _api: Script = null
	var fig: KCharFigure = null
	var fallback_mesh: Node3D = null
	var foot_offset_y: float = 0.0
	var active_preset_id: String = ""
	var active_preset_data: Dictionary = {}
	var idle_clip: String = "idle"
	var current_yaw: float = 0.0
	var current_clip: String = "idle"
	var _yaw_initialized: bool = false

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
		var api: Script = _api if _api != null else load("res://krator/player_avatar.gd")
		var clean: Dictionary = api.call("sanitize_preset", preset) as Dictionary
		active_preset_id = String(clean.get("id", ""))
		active_preset_data = clean
		idle_clip = String(clean.get("idle_clip", "idle"))
		position = Vector3(0.0, foot_offset_y, 0.0)
		fig = api.call("spawn_figure_from_preset", clean) as KCharFigure
		if fig != null:
			fig.name = "AvatarFigure"
			fig.position = Vector3.ZERO
			fig.set_process(false)
			add_child(fig)
			current_clip = fig._clip if fig._clip != "" else idle_clip
			if fallback_mesh != null and is_instance_valid(fallback_mesh):
				fallback_mesh.visible = false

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
		is_sprinting: bool = false
	) -> void:
		position = Vector3(0.0, foot_offset_y, 0.0)
		var should_show := is_walk_mode and (not is_first_person)

		# Graceful fallback if MakeHuman character pieces are absent in a minimal checkout
		if fig == null or not is_instance_valid(fig):
			visible = false
			if fallback_mesh != null and is_instance_valid(fallback_mesh):
				fallback_mesh.visible = should_show
			return

		# Always suppress the legacy capsule placeholder when KCharFigure avatar is loaded
		if fallback_mesh != null and is_instance_valid(fallback_mesh):
			fallback_mesh.visible = false

		if not should_show:
			visible = false
			_yaw_initialized = false
			return

		# Respect temporary portrait-camera occlusion hiding if NpcTalkHUD is framing an NPC close-up
		var portrait_hid := false
		if is_inside_tree() and get_tree() != null and get_tree().root != null:
			var talk_hud := get_tree().root.find_child("NpcTalkHUD", true, false)
			if talk_hud != null and bool(talk_hud.get("_walker_hidden_for_portrait")):
				portrait_hid = true
		visible = not portrait_hid

		# Smooth facing: KCharFigure forward is +Z (`atan2(vx, vz)`), whereas Godot camera forward is `(-sin(yaw), 0, -cos(yaw))` (`yaw + PI`)
		var h_spd := Vector2(world_horiz_vel.x, world_horiz_vel.z).length()
		if not _yaw_initialized:
			current_yaw = wrapf(cam_yaw_rad + PI, -PI, PI)
			_yaw_initialized = true
		if h_spd >= 0.25:
			var want_yaw := atan2(world_horiz_vel.x, world_horiz_vel.z)
			current_yaw = lerp_angle(current_yaw, want_yaw, clampf(dt * 12.0, 0.0, 1.0))

		if is_inside_tree():
			global_rotation = Vector3(0.0, current_yaw, 0.0)
		else:
			rotation = Vector3(0.0, current_yaw, 0.0)

		# Locomotion animation crossfade & natural speed scaling
		var want_clip := idle_clip if idle_clip != "" else "idle"
		var anim_speed_scale := 1.0
		if h_spd >= 0.25:
			var wants_run := is_sprinting or h_spd > 8.5
			if wants_run and fig.player != null and fig.player.has_animation("run"):
				want_clip = "run"
				anim_speed_scale = clampf(h_spd / 8.8, 0.82, 1.50)
			else:
				want_clip = "walk"
				anim_speed_scale = clampf(h_spd / 5.4, 0.72, 1.80)

		var resolved_clip := want_clip
		if fig.player != null and not fig.player.has_animation(resolved_clip):
			resolved_clip = "walk" if (want_clip == "run" and fig.player.has_animation("walk")) else "idle"

		if fig._clip != resolved_clip:
			fig.play(resolved_clip)
			current_clip = resolved_clip

		fig.cloth = true
		fig._process(clampf(dt, 0.0, 0.05) * anim_speed_scale)
