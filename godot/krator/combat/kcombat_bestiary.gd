class_name KCombatBestiary
extends RefCounted
## What an animal or a machine is in a fight: its stats (KCombatStats), the strikes it makes (KCombatLinks links) and how
## those strikes move its body (the clips KCombatCreature makes for it). Plain data and pure functions.
##
##   KCombatBestiary.fauna("horse")            -> {key, kind:"fauna", family, size, hp, skills, armour, moves:[...]}
##   KCombatBestiary.mech("iz_lictor", meta)   -> the same for a walker of the Mechs kit (meta: its prototype's w/d/h)
##   KCombatBestiary.stats_for(spec)           -> a KCombatStats
##   KCombatBestiary.links_for(spec)           -> its strikes as combat-links rows, style "creature:<key>" (a style of its own,
##                                                so KCombatAI.moves finds only its own strikes)
##
## A species' size comes from its rig (fauna_rigged.glb and the other packs: the probe in tests/combat/creature_fight_test.gd
## prints them): it sets the hit points (by the cube root of its box) and what it can reach on a person (an animal under
## 0.6 m goes for the legs). Its body as drawn (BODY) sets the reach of its strikes, past its nose, and how far off one who
## strikes at it stands (skin_at): outside it.

## per family: skills (0..100), natural armour (cut, pierce, blunt), and the strikes it knows
const FAMILIES := {
	"grazer": {"skills": {"melee_atk": 38, "melee_def": 18, "dodge": 12, "toughness": 55, "strength": 70, "dexterity": 20, "perception": 40},
		"armour": [0.10, 0.06, 0.12],
		"moves": ["gore", "stomp"]},
	"equid": {"skills": {"melee_atk": 34, "melee_def": 16, "dodge": 30, "toughness": 40, "strength": 60, "dexterity": 30, "perception": 50},
		"armour": [0.04, 0.02, 0.06],
		"moves": ["rear_kick", "bite"]},
	"camel": {"skills": {"melee_atk": 30, "melee_def": 14, "dodge": 18, "toughness": 48, "strength": 58, "dexterity": 22, "perception": 45},
		"armour": [0.06, 0.04, 0.08],
		"moves": ["bite", "rear_kick"]},
	"giant": {"skills": {"melee_atk": 45, "melee_def": 20, "dodge": 4, "toughness": 80, "strength": 95, "dexterity": 15, "perception": 35},
		"armour": [0.22, 0.16, 0.18],
		"moves": ["tusk_sweep", "trample"]},
	"armoured": {"skills": {"melee_atk": 32, "melee_def": 30, "dodge": 4, "toughness": 85, "strength": 75, "dexterity": 12, "perception": 30},
		"armour": [0.55, 0.45, 0.30],
		"moves": ["tail_club", "stomp"]},
	"cat": {"skills": {"melee_atk": 62, "melee_def": 30, "dodge": 58, "toughness": 32, "strength": 45, "dexterity": 70, "perception": 75},
		"armour": [0.02, 0.0, 0.04],
		"moves": ["claw", "pounce"]},
	"ape": {"skills": {"melee_atk": 40, "melee_def": 28, "dodge": 50, "toughness": 25, "strength": 30, "dexterity": 55, "perception": 60},
		"armour": [0.0, 0.0, 0.02],
		"moves": ["bite", "scratch"]},
	"lizard": {"skills": {"melee_atk": 48, "melee_def": 22, "dodge": 20, "toughness": 60, "strength": 72, "dexterity": 35, "perception": 50},
		"armour": [0.30, 0.20, 0.12],
		"moves": ["tail_lash", "bite", "charge"]},
	"crab": {"skills": {"melee_atk": 36, "melee_def": 40, "dodge": 14, "toughness": 50, "strength": 40, "dexterity": 30, "perception": 30},
		"armour": [0.50, 0.40, 0.20],
		"moves": ["pincer"]},
	"flyer": {"skills": {"melee_atk": 52, "melee_def": 28, "dodge": 56, "toughness": 42, "strength": 58, "dexterity": 64, "perception": 78},
		"armour": [0.08, 0.05, 0.08],
		"moves": ["pounce", "claw", "bite"]},
	"small": {"skills": {"melee_atk": 26, "melee_def": 8, "dodge": 60, "toughness": 8, "strength": 8, "dexterity": 50, "perception": 55},
		"armour": [0.0, 0.0, 0.0],
		"moves": ["nip"]},
	# the Mechs kit's walkers, by their height
	"mech_small": {"skills": {"melee_atk": 46, "melee_def": 30, "dodge": 22, "toughness": 60, "strength": 60, "dexterity": 40, "perception": 55},
		"armour": [0.50, 0.40, 0.28],
		"moves": ["ram", "arm_strike"]},
	"mech_mid": {"skills": {"melee_atk": 55, "melee_def": 36, "dodge": 10, "toughness": 78, "strength": 85, "dexterity": 35, "perception": 55},
		"armour": [0.62, 0.52, 0.36],
		"moves": ["arm_slam", "stomp"]},
	"mech_large": {"skills": {"melee_atk": 58, "melee_def": 30, "dodge": 2, "toughness": 92, "strength": 100, "dexterity": 25, "perception": 50},
		"armour": [0.72, 0.62, 0.42],
		"moves": ["crush_stomp", "arm_slam"]},
	# stationary predatory carnivorous flora (Korona / Throne / NE Canyons: dodge = 0, rooted in place)
	"ambush_flora": {"skills": {"melee_atk": 54, "melee_def": 18, "dodge": 0, "toughness": 62, "strength": 76, "dexterity": 48, "perception": 68},
		"armour": [0.22, 0.14, 0.26],
		"moves": ["vine_lash", "jaw_snap", "thorn_sting"]},
	"pitfall_flora": {"skills": {"melee_atk": 62, "melee_def": 24, "dodge": 0, "toughness": 84, "strength": 92, "dexterity": 32, "perception": 64},
		"armour": [0.36, 0.28, 0.34],
		"moves": ["jaw_snap", "acid_engulf"]},
}

## the fauna rigs (krator/caravan_spawner.gd FAUNA_SPECS) by family; their box (w, h, l: metres, from the rigs)
const FAUNA := {
	"yak": ["grazer", [1.25, 1.44, 2.70]],
	"water-buffalo": ["grazer", [1.30, 1.47, 2.67]],
	"great-aurochs": ["grazer", [1.75, 3.50, 7.20]],
	"crater_caribou": ["grazer", [0.87, 2.13, 2.08]],
	"pack-glyptodont": ["armoured", [2.07, 2.51, 3.20]],
	"two-snout-mammoth": ["giant", [2.33, 4.60, 6.80]],
	"mule": ["equid", [1.13, 1.79, 2.22]],
	"donkey": ["equid", [1.01, 1.52, 1.84]],
	"horse": ["equid", [1.19, 2.04, 2.46]],
	"fc_jarnhold_highland_garron": ["equid", [1.07, 1.83, 2.34]],
	"strongbow_basalt_mule": ["equid", [1.25, 1.87, 2.33]],
	"bactrian-camel": ["camel", [0.77, 1.97, 2.61]],
	"dasri_train_salt_dromedary": ["camel", [1.09, 2.25, 2.79]],
	"suevite_lynx": ["cat", [0.29, 1.05, 1.18]],
	"thermal_macaque": ["ape", [0.27, 0.69, 0.75]],
	"dalab-lizard": ["lizard", [0.95, 1.39, 2.60]],
	"rift-pack-hexapod": ["lizard", [1.48, 1.62, 2.90]],
	"abyss_riding_lizard": ["lizard", [0.91, 1.16, 2.91]],   # the East Abyss riding lizard (its rig: caravan_spawner.gd; the Ifrilen's mount)
	"rust_crab": ["crab", [1.36, 0.41, 0.93]],
	"chamber_climber": ["small", [0.75, 0.30, 1.28]],
	"scree_runner": ["small", [0.87, 0.28, 1.51]],
	"silt_skipper": ["small", [0.43, 0.30, 0.68]],
	"gills_salt_licker": ["small", [0.71, 0.28, 1.05]],
	"vapora_wader": ["small", [0.34, 1.51, 0.82]],
	"lodestar_moth": ["small", [0.45, 0.24, 0.34]],
	"slot_glider": ["small", [2.60, 0.38, 1.23]],
	"br_ridge_raptor": ["lizard", [1.18, 2.05, 3.15]],
	"br_staghorn_beetle": ["armoured", [1.52, 1.48, 2.75]],
	"br_threehorn_tricorn": ["grazer", [1.68, 2.15, 3.85]],
	"br_loyalist_land_crab": ["crab", [1.62, 1.18, 1.54]],
	"br_quetzalcoatlus": ["flyer", [4.80, 3.53, 3.90]],
	"br_wingclaw_archaeopteryx": ["flyer", [4.20, 4.29, 3.40]],
	"br_nightwing_bat": ["flyer", [3.60, 2.47, 2.50]],
	"br_giant_dragonfly": ["flyer", [3.90, 1.52, 3.40]],
	"br_jungle_mammoth": ["giant", [2.45, 4.77, 6.40]],
	"br_draught_millipede": ["armoured", [1.35, 1.71, 4.80]],
	"br_hardshell_glyptodont": ["armoured", [2.05, 1.88, 3.10]],
	"br_arena_tiger": ["cat", [0.95, 1.84, 2.65]],   # the Beast Riders' jungle tiger (its rig: caravan_spawner.gd)
}

## how far each rig's body goes from the place a fight measures to (its origin, on the ground), standing: ahead to its nose,
## behind to its tail, out to a flank (metres; tests/creature_fight_test.gd holds them against the rigs). Distances are
## taken from these, not from the boxes above, which set the hit points: the Beast Riders' rigs were all built to other
## lengths than their boxes (the tiger is 4.80 m long, not 2.65)
const BODY := {
	"yak": [1.54, 1.18, 0.54], "water-buffalo": [1.41, 1.28, 0.58], "great-aurochs": [3.65, 3.55, 0.88],
	"crater_caribou": [1.27, 0.80, 0.44], "pack-glyptodont": [1.37, 1.53, 0.76], "two-snout-mammoth": [3.97, 2.88, 1.14],
	"mule": [1.28, 0.98, 0.29], "donkey": [1.06, 0.81, 0.25], "horse": [1.36, 1.15, 0.32],
	"fc_jarnhold_highland_garron": [1.35, 0.98, 0.26], "strongbow_basalt_mule": [1.39, 1.00, 0.30],
	"bactrian-camel": [1.55, 1.12, 0.35], "dasri_train_salt_dromedary": [1.70, 1.07, 0.31],
	"suevite_lynx": [0.69, 0.49, 0.15], "thermal_macaque": [0.43, 0.32, 0.14], "dalab-lizard": [1.28, 1.32, 0.47],
	"rift-pack-hexapod": [1.39, 1.51, 0.68], "abyss_riding_lizard": [1.42, 1.50, 0.45], "rust_crab": [0.63, 0.30, 0.68],
	"chamber_climber": [0.58, 0.70, 0.37], "scree_runner": [0.68, 0.82, 0.43], "silt_skipper": [0.31, 0.37, 0.21],
	"gills_salt_licker": [0.48, 0.57, 0.35], "vapora_wader": [0.49, 0.33, 0.17], "lodestar_moth": [0.23, 0.12, 0.17],
	"slot_glider": [0.54, 0.69, 1.28], "br_ridge_raptor": [2.05, 2.05, 0.39], "br_staghorn_beetle": [1.87, 1.84, 1.19],
	"br_threehorn_tricorn": [2.25, 2.25, 0.98], "br_loyalist_land_crab": [1.22, 1.21, 1.60],
	"br_quetzalcoatlus": [2.11, 2.11, 1.46], "br_wingclaw_archaeopteryx": [3.77, 3.78, 1.77],
	"br_nightwing_bat": [0.60, 0.60, 0.99], "br_giant_dragonfly": [3.10, 3.10, 4.09], "br_jungle_mammoth": [3.00, 3.00, 1.02],
	"br_draught_millipede": [3.67, 3.65, 1.46], "br_hardshell_glyptodont": [1.75, 1.75, 0.87],
	"br_arena_tiger": [2.40, 2.40, 0.48],
	# the walkers whose hull and guns, over a beast's head and a person's, stand out past their legs: up to MECH_UP. (The
	# others fill their boxes)
	"an_lamplighter": [0.60, 0.42, 0.95], "an_porter": [2.15, 2.64, 2.45], "an_shroud": [0.61, 1.52, 1.79],
	"an_tripod": [3.00, 4.00, 3.55], "iz_aquilifer": [1.76, 1.47, 2.28], "iz_baiulus": [1.08, 1.14, 2.05],
	"iz_castra": [1.45, 2.18, 1.67], "iz_centurion": [2.09, 1.93, 2.01], "iz_clipeus": [1.20, 0.59, 2.04],
	"iz_fabrica": [1.19, 0.67, 1.76], "iz_forfex": [2.50, 1.96, 1.18], "iz_hoist": [1.88, 3.04, 2.58],
	"iz_lictor": [1.28, 0.52, 1.66], "iz_rota": [1.35, 0.60, 2.25], "iz_speculator": [0.50, 0.85, 1.15],
}
const MECH_UP := 3.0             # metres: as high as a mammoth's head

## stationary predatory carnivorous flora (kept separate from FAUNA so GLB fauna-pack probes stay untouched)
const FLORA := {
	"greatsundew": ["ambush_flora", [3.60, 1.65, 3.60]],
	"snareflower": ["ambush_flora", [1.55, 1.45, 1.55]],
	"trappad": ["pitfall_flora", [4.20, 1.20, 4.20]],
	"groundstar": ["ambush_flora", [2.20, 0.55, 2.20]],
	"sporecannon": ["ambush_flora", [1.35, 1.15, 1.35]],
	"numbthorn": ["ambush_flora", [2.40, 2.25, 2.40]],
	"gallows_vine": ["ambush_flora", [1.80, 3.80, 1.80]],
	"beartrap": ["pitfall_flora", [2.10, 0.85, 2.10]],
	"coiltendril": ["ambush_flora", [4.80, 2.40, 4.80]],
	"punjipit": ["pitfall_flora", [2.00, 1.50, 2.00]],
	"maneater": ["pitfall_flora", [2.15, 2.85, 2.15]],
}

## each strike: damage and kind, poise, its line (zone; "legs" is the legs of one standing), how its body throws it
## (`motion`: the clip KCombatCreature makes, see there), when it lands (hit_t, s) and the clip's length (len, s)
const MOVES := {
	"gore": {"label": "Gore", "base_dmg": 30.0, "poise_dmg": 40.0, "dmg_type": "pierce", "zone": "stomach", "motion": "lunge_low", "hit_t": 0.45, "len": 0.95, "lunge": true},
	"stomp": {"label": "Stomp", "base_dmg": 20.0, "poise_dmg": 32.0, "dmg_type": "blunt", "zone": "legs", "motion": "rear_slam", "hit_t": 0.55, "len": 1.0},
	"rear_kick": {"label": "Kick", "base_dmg": 26.0, "poise_dmg": 34.0, "dmg_type": "blunt", "zone": "chest", "motion": "buck", "hit_t": 0.40, "len": 0.9},
	"bite": {"label": "Bite", "base_dmg": 14.0, "poise_dmg": 8.0, "dmg_type": "cut", "zone": "arm", "motion": "snap", "hit_t": 0.30, "len": 0.65},
	"tusk_sweep": {"label": "Tusk Sweep", "base_dmg": 42.0, "poise_dmg": 60.0, "dmg_type": "blunt", "zone": "chest", "motion": "sweep", "hit_t": 0.60, "len": 1.3, "heavy": true},
	"trample": {"label": "Trample", "base_dmg": 55.0, "poise_dmg": 75.0, "dmg_type": "blunt", "zone": "chest", "motion": "rear_slam", "hit_t": 0.75, "len": 1.5, "heavy": true, "lunge": true},
	"tail_club": {"label": "Tail Club", "base_dmg": 34.0, "poise_dmg": 50.0, "dmg_type": "blunt", "zone": "legs", "motion": "sweep", "hit_t": 0.55, "len": 1.2, "heavy": true},
	"claw": {"label": "Claw", "base_dmg": 22.0, "poise_dmg": 14.0, "dmg_type": "cut", "zone": "arm", "motion": "swipe", "hit_t": 0.28, "len": 0.6},
	"pounce": {"label": "Pounce", "base_dmg": 30.0, "poise_dmg": 38.0, "dmg_type": "pierce", "zone": "chest", "motion": "leap", "hit_t": 0.42, "len": 0.95, "lunge": true},
	"scratch": {"label": "Scratch", "base_dmg": 9.0, "poise_dmg": 6.0, "dmg_type": "cut", "zone": "arm", "motion": "swipe", "hit_t": 0.25, "len": 0.55},
	"tail_lash": {"label": "Tail Lash", "base_dmg": 24.0, "poise_dmg": 32.0, "dmg_type": "blunt", "zone": "legs", "motion": "sweep", "hit_t": 0.45, "len": 1.0},
	"charge": {"label": "Charge", "base_dmg": 34.0, "poise_dmg": 48.0, "dmg_type": "blunt", "zone": "chest", "motion": "lunge_low", "hit_t": 0.55, "len": 1.1, "heavy": true, "lunge": true, "rig_clip": "rite_charge"},
	"pincer": {"label": "Pincer", "base_dmg": 16.0, "poise_dmg": 12.0, "dmg_type": "cut", "zone": "legs", "motion": "snap", "hit_t": 0.32, "len": 0.7},
	"nip": {"label": "Nip", "base_dmg": 6.0, "poise_dmg": 3.0, "dmg_type": "pierce", "zone": "legs", "motion": "snap", "hit_t": 0.22, "len": 0.5},
	"ram": {"label": "Ram", "base_dmg": 20.0, "poise_dmg": 34.0, "dmg_type": "blunt", "zone": "chest", "motion": "lunge_low", "hit_t": 0.40, "len": 0.85, "lunge": true},
	"arm_strike": {"label": "Arm Strike", "base_dmg": 22.0, "poise_dmg": 20.0, "dmg_type": "blunt", "zone": "chest", "motion": "swipe", "hit_t": 0.32, "len": 0.7},
	"arm_slam": {"label": "Arm Slam", "base_dmg": 38.0, "poise_dmg": 52.0, "dmg_type": "blunt", "zone": "head", "motion": "sweep", "hit_t": 0.55, "len": 1.15, "heavy": true},
	"crush_stomp": {"label": "Crushing Stomp", "base_dmg": 60.0, "poise_dmg": 85.0, "dmg_type": "blunt", "zone": "chest", "motion": "rear_slam", "hit_t": 0.80, "len": 1.6, "heavy": true},
	"vine_lash": {"label": "Vine Lash", "base_dmg": 24.0, "poise_dmg": 38.0, "dmg_type": "blunt", "zone": "legs", "motion": "sweep", "hit_t": 0.34, "len": 0.85},
	"jaw_snap": {"label": "Jaw Snap", "base_dmg": 34.0, "poise_dmg": 46.0, "dmg_type": "pierce", "zone": "legs", "motion": "snap", "hit_t": 0.24, "len": 0.70, "heavy": true},
	"thorn_sting": {"label": "Venom Lash", "base_dmg": 28.0, "poise_dmg": 26.0, "dmg_type": "pierce", "zone": "chest", "motion": "swipe", "hit_t": 0.28, "len": 0.68},
	"acid_engulf": {"label": "Digestive Engulf", "base_dmg": 44.0, "poise_dmg": 65.0, "dmg_type": "cut", "zone": "stomach", "motion": "rear_slam", "hit_t": 0.52, "len": 1.15, "heavy": true},
}

## how far past its nose an animal's strikes land (the clips lunge, snap or sweep the body forward: KCombatCreature)
const STRIKES_WITH := 0.7
const SWING := 0.25              # radians: skin_at

const ZONE_Y := {"head": 1.55, "chest": 1.30, "stomach": 1.05, "arm": 1.18, "legs": 0.50}


static func _spec(key: String, kind: String, family: String, box: Array) -> Dictionary:
	var fam: Dictionary = FAMILIES[family]
	var w := float(box[0])
	var h := float(box[1])
	var l := float(box[2])
	# hit points by its bulk: a horse ~110, a mammoth ~250, a moth 15. A machine's plate holds more than flesh of its size
	var bulk := pow(maxf(0.001, w * h * l), 1.0 / 3.0)
	var hp := clampf(60.0 * bulk, 15.0, 420.0) * (1.6 if kind == "mech" else 1.0)
	# its reach from its own middle: half its length (or width, for one wider than long) and what it strikes with
	var reach := maxf(l, w) * 0.5 + (0.9 if kind == "mech" else STRIKES_WITH)
	return {
		"key": key, "kind": kind, "family": family, "size": Vector3(w, h, l), "hp": hp, "reach": reach,
		"body": [l * 0.5, l * 0.5, w * 0.5],
		"skills": (fam["skills"] as Dictionary).duplicate(), "armour": (fam["armour"] as Array).duplicate(), "moves": (fam["moves"] as Array).duplicate(),
		"style": "creature:" + key,
		"species": "mech" if kind == "mech" else "beast",
	}


## a fauna rig's fighting record ({} if the bestiary has no entry for it)
static func fauna(key: String) -> Dictionary:
	if not FAUNA.has(key):
		return {}
	var e: Array = FAUNA[key]
	var sp := _spec(key, "fauna", String(e[0]), e[1])
	sp["body"] = (BODY[key] as Array).duplicate()
	sp["reach"] = float(sp["body"][0]) + STRIKES_WITH
	return sp


## a stationary predatory carnivorous plant's fighting record ({} if unknown)
static func flora(key: String) -> Dictionary:
	if not FLORA.has(key):
		return {}
	var e: Array = FLORA[key]
	var sp := _spec(key, "flora", String(e[0]), e[1])
	sp["stationary"] = true
	# (its leaves lie spread on the ground: it is met at its crown, half way in to its middle, and so within its own reach.
	# It can step up to nobody)
	sp["body"] = (sp["body"] as Array).map(func(m: float) -> float: return m * 0.5)
	return sp


## how far from its middle its skin is, in the direction `a` off its nose (radians): an ellipse through its nose, its tail
## and its flanks (within 0.2 m of the rigs' own outlines), blunt at both ends, for its head and its tail swing SWING to
## either side as it strikes. A walker's is squarer: it stands on feet at its corners
static func skin_at(spec: Dictionary, a: float) -> float:
	var b: Array = spec["body"]
	if String(spec["kind"]) == "mech":
		return pow(pow(cos(a) / maxf(0.05, float(b[0] if cos(a) >= 0.0 else b[1])), 4.0) + pow(sin(a) / maxf(0.05, float(b[2])), 4.0), -0.25)
	var u := acos(clampf(absf(cos(a)), 0.0, 1.0))                  # off its line, 0 at the nose and the tail, a quarter turn at the flank
	u = maxf(0.0, u - SWING) * (PI * 0.5) / (PI * 0.5 - SWING)
	var along := cos(u) / maxf(0.05, float(b[0] if cos(a) >= 0.0 else b[1]))
	var across := sin(u) / maxf(0.05, float(b[2]))
	return 1.0 / sqrt(along * along + across * across)


## a walker of the Mechs kit (mechs.glb; its prototype's meta: w, d, h): small under 2.2 m, large over 5
static func mech(key: String, meta: Dictionary) -> Dictionary:
	var w := maxf(0.4, float(meta.get("w", 1.5)))
	var d := maxf(0.4, float(meta.get("d", 1.5)))
	var h := maxf(0.4, float(meta.get("h", 2.0)))
	var family := "mech_small" if h < 2.2 else ("mech_large" if h > 5.0 else "mech_mid")
	var sp := _spec(key, "mech", family, [w, h, d])
	if BODY.has(key):
		sp["body"] = (BODY[key] as Array).duplicate()
	return sp


static func stats_for(spec: Dictionary) -> KCombatStats:
	var st := KCombatStats.new(String(spec.get("species", "beast")), float(spec.get("hp", 100.0)))
	var sk: Dictionary = spec.get("skills", {})
	st.melee_attack = float(sk.get("melee_atk", 30))
	st.melee_defense = float(sk.get("melee_def", 15))
	st.martial_arts = 0.0
	st.dodge = float(sk.get("dodge", 15))
	st.toughness = float(sk.get("toughness", 30))
	st.strength = float(sk.get("strength", 40))
	st.dexterity = float(sk.get("dexterity", 30))
	st.perception = float(sk.get("perception", 40))
	st.ranged = 0.0
	var a: Array = spec.get("armour", [0.0, 0.0, 0.0])
	for l: String in KCombatStats.LIMBS:
		st.limbs[l]["armor_cut"] = float(a[0])
		st.limbs[l]["armor_pierce"] = float(a[1])
		st.limbs[l]["armor_blunt"] = float(a[2])
	# a beast's limbs are not cut off as a man's are; a machine's are plate
	st.sever_mode = "never" if String(spec.get("kind")) in ["fauna", "flora"] else "rare"
	st.armor_weight_kg = 0.0
	st.recalculate_derived(true)
	st.status.is_machine = String(spec.get("kind")) == "mech"
	return st


## the zone of a person a strike of this species reaches: the low ones go for the legs
static func zone_for(spec: Dictionary, move_zone: String) -> String:
	var h := (spec["size"] as Vector3).y
	if move_zone == "legs" or h < 0.6:
		return "left_leg" if (hash(String(spec["key"])) & 1) == 0 else "right_leg"
	if move_zone == "arm":
		return "right_arm" if h > 1.2 else "left_leg"
	if move_zone == "head" and h < 1.6:
		return "chest"
	return move_zone


## its strikes, as combat-links rows (KCombatLinks._normalize_link fills the rest): key "<species>:<move>", its clip
## "kc_<move>" (KCombatCreature makes it on the rig; an animation's name takes no colon)
static func links_for(spec: Dictionary) -> Array:
	var out: Array = []
	var scale := clampf(float(spec.get("hp", 100.0)) / 110.0, 0.45, 2.2)
	for mv: String in spec.get("moves", []):
		var m: Dictionary = MOVES[mv]
		var zone := zone_for(spec, String(m["zone"]))
		var ln := float(m["len"])
		var row := {
			"attack": "%s:%s" % [spec["key"], mv],
			"clip": "kc_" + mv,
			"label": String(m["label"]),
			"short": String(m["label"]),
			"style": String(spec["style"]),
			"archetype": String(spec["family"]),
			"skill_min": 0.0,
			"hit_t": float(m["hit_t"]),
			"hit_y": float(ZONE_Y.get(String(m["zone"]), 1.2)) if zone.find("leg") < 0 else 0.5,
			"dist_m": float(spec["reach"]),
			# a big body hits harder: by its bulk, within reason
			"base_dmg": float(m["base_dmg"]) * scale,
			"poise_dmg": float(m["poise_dmg"]) * scale,
			"dmg_type": String(m["dmg_type"]),
			"target_zone": zone,
			"heavy": bool(m.get("heavy", false)),
			"lunge": bool(m.get("lunge", false)),
			"vuln_window_s": maxf(0.6, ln - float(m["hit_t"])),
			# a beast neither parries nor is parried as a blade is: met, it is turned aside (a block)
			"outcomes": {"parry": {"clips": ["block", "parry", "guard_block_2"], "lead_s": 0.12, "counter": null}},
		}
		out.append(row)
	return out


## the strike's motion and timing, for the clip KCombatCreature makes
static func move_of(attack_key: String) -> Dictionary:
	var mv := attack_key.get_slice(":", 1)
	return MOVES.get(mv, {})
