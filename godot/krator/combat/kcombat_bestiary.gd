class_name KCombatBestiary
extends RefCounted
## What an animal or a machine is in a fight: its stats (KCombatStats), the strikes it makes (KCombatLinks links) and how
## those strikes move its body (the clips KCombatCreature makes for it). Plain data and pure functions.
##
##   KCombatBestiary.fauna("horse")            -> {key, kind:"fauna", family, size, body, winged, hp, front, reach, skills, armour, moves:[...]}
##   KCombatBestiary.mech("iz_lictor", meta)   -> the same for a walker of the Mechs kit (meta: its prototype's w/d/h)
##   KCombatBestiary.stats_for(spec)           -> a KCombatStats
##   KCombatBestiary.links_for(spec)           -> its strikes as combat-links rows, style "creature:<key>" (a style of its own,
##                                                so KCombatAI.moves finds only its own strikes)
##
## A species' size is its rig's (fauna_rigged.glb and the other packs; tests/fauna_sizes_test.gd holds the two together), and it has two:
##   size   its box as it is drawn, wings, tail and all. Its height says what it can reach on a person (an animal under 0.6 m goes for the
##          legs). Half its length is where its nose is, unless its row gives `nose`, and a strike reaches 0.7 m past that
##   body   the box of what is bulk: without the wings, the tail and legs that stand out to the sides. It sets the hit points (by the cube
##          root of the box), by them how hard it hits, and how far a strike throws it. The same as `size` unless its row gives one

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

## the fauna rigs (krator/caravan_spawner.gd FAUNA_SPECS) by family; their box as they are drawn (w, h, l: metres, off the rigs), and for
## most more: `body`, the box of the body alone, from the ground up (every one has it whose wings, tail or legs make its own box bigger);
## `nose`, how far its nose is ahead of where it stands, for one that does not stand on the middle of its length;
## `winged`, one that has wings to lie on but is no "flyer"; `loads`, the rig's Slot_ nodes that are on in the box. (The pack beasts are
## listed laden, and a horse so listed is what the hit points and the blows were set by. In a fight they go bare.)
## When a rig changes, tests/fauna_sizes_test.gd fails and prints the row it should have
const FAUNA := {
	"yak": ["grazer", [1.25, 1.44, 2.70], {"body": [1.25, 1.44, 2.55], "nose": 1.55, "loads": ["Slot_Tack_Oidong"]}],
	"water-buffalo": ["grazer", [1.30, 1.47, 2.67], {"body": [1.30, 1.47, 2.56], "loads": ["Slot_Tack_Dairy", "Slot_Tack_Plough"]}],
	"great-aurochs": ["grazer", [1.75, 3.50, 7.20], {"body": [1.75, 3.50, 6.38]}],
	"crater_caribou": ["grazer", [0.87, 2.13, 2.08], {"nose": 1.28}],
	"pack-glyptodont": ["armoured", [2.07, 2.51, 3.20], {"body": [2.07, 2.51, 2.64], "loads": ["Slot_Tack_Howdah", "Slot_Tack_WildcatSalvage"]}],
	"two-snout-mammoth": ["giant", [2.33, 4.60, 6.80], {"body": [2.33, 4.60, 6.49], "nose": 3.92, "loads": ["Slot_Ochre_FuneralPaint"]}],
	"mule": ["equid", [1.13, 1.79, 2.22], {"body": [1.13, 1.79, 2.11], "nose": 1.27, "loads": ["Slot_Tack_FellDrover"]}],
	"donkey": ["equid", [1.01, 1.52, 1.84], {"body": [1.01, 1.52, 1.75], "nose": 1.05, "loads": ["Slot_Tack_SaltPanniers"]}],
	"horse": ["equid", [1.19, 2.04, 2.46], {"body": [1.19, 2.04, 2.29], "nose": 1.34, "loads": ["Slot_Tack_FellDrover"]}],
	"fc_jarnhold_highland_garron": ["equid", [1.07, 1.83, 2.34], {"body": [1.07, 1.83, 2.19], "nose": 1.36, "loads": ["Slot_Tack_FreeClans"]}],
	"strongbow_basalt_mule": ["equid", [1.02, 1.90, 2.40], {"body": [1.02, 1.90, 2.28], "nose": 1.40, "loads": ["Slot_Tack_TwoHornsSupply"]}],
	"bactrian-camel": ["camel", [0.69, 2.02, 2.61], {"body": [0.69, 2.02, 2.50], "nose": 1.52}],
	"dasri_train_salt_dromedary": ["camel", [1.09, 2.25, 2.79], {"body": [1.09, 2.25, 2.70], "nose": 1.72, "loads": ["Slot_Tack_SaltTrain"]}],
	"suevite_lynx": ["cat", [0.29, 1.05, 1.18]],
	"thermal_macaque": ["ape", [0.27, 0.69, 0.75]],
	"dalab-lizard": ["lizard", [0.95, 1.38, 2.60], {"body": [0.95, 1.38, 1.80]}],
	"rift-pack-hexapod": ["lizard", [1.48, 1.62, 2.90], {"body": [1.48, 1.62, 2.30], "loads": ["Slot_Tack_LizBronzeCradle"]}],
	"abyss_riding_lizard": ["lizard", [0.91, 1.16, 2.91], {"body": [0.91, 1.16, 1.95]}],   # the East Abyss riding lizard (its rig: caravan_spawner.gd; the Ifrilen's mount)
	"rust_crab": ["crab", [1.36, 0.41, 0.93]],
	"chamber_climber": ["small", [0.75, 0.30, 1.28], {"body": [0.75, 0.30, 0.88]}],
	"scree_runner": ["small", [0.87, 0.28, 1.51], {"body": [0.87, 0.28, 1.02]}],
	"silt_skipper": ["small", [0.43, 0.30, 0.68], {"body": [0.43, 0.30, 0.53]}],
	"gills_salt_licker": ["small", [0.71, 0.28, 1.05], {"body": [0.71, 0.28, 0.74]}],
	"vapora_wader": ["small", [0.34, 1.51, 0.82], {"body": [0.34, 1.51, 0.73]}],
	"lodestar_moth": ["small", [0.45, 0.24, 0.34], {"body": [0.16, 0.24, 0.17], "winged": true}],
	"slot_glider": ["small", [2.60, 0.38, 1.23], {"body": [0.23, 0.38, 0.54], "winged": true}],
	"br_ridge_raptor": ["lizard", [0.77, 2.00, 4.10], {"body": [0.77, 2.00, 2.01]}],
	"br_staghorn_beetle": ["armoured", [2.39, 1.21, 3.70], {"body": [1.81, 1.21, 3.50]}],
	"br_threehorn_tricorn": ["grazer", [1.96, 2.40, 4.50], {"body": [1.96, 2.40, 3.40]}],
	"br_loyalist_land_crab": ["crab", [3.20, 2.43, 2.42], {"body": [2.70, 2.43, 2.03]}],
	"br_quetzalcoatlus": ["flyer", [9.60, 3.53, 4.13], {"body": [1.39, 3.53, 3.76]}],
	"br_wingclaw_archaeopteryx": ["flyer", [7.50, 4.29, 7.53], {"body": [1.75, 4.29, 2.80]}],
	"br_nightwing_bat": ["flyer", [4.20, 2.75, 1.19], {"body": [1.18, 2.61, 1.16]}],
	"br_giant_dragonfly": ["flyer", [8.20, 1.30, 6.20], {"body": [1.59, 1.30, 5.00]}],
	"br_jungle_mammoth": ["giant", [2.05, 4.00, 6.00], {"body": [2.05, 4.00, 5.52]}],
	"br_draught_millipede": ["armoured", [2.91, 0.90, 7.30]],
	"br_hardshell_glyptodont": ["armoured", [1.73, 1.60, 3.50], {"body": [1.73, 1.60, 2.45]}],
	"br_arena_tiger": ["cat", [0.97, 1.70, 4.80], {"body": [0.97, 1.70, 3.41]}],   # the Beast Riders' jungle tiger (its rig: caravan_spawner.gd)
}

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

const ZONE_Y := {"head": 1.55, "chest": 1.30, "stomach": 1.05, "arm": 1.18, "legs": 0.50}


static func _spec(key: String, kind: String, family: String, box: Array, more: Dictionary = {}) -> Dictionary:
	var fam: Dictionary = FAMILIES[family]
	var size := Vector3(float(box[0]), float(box[1]), float(box[2]))
	var body_box: Array = more.get("body", box)
	var body := Vector3(float(body_box[0]), float(body_box[1]), float(body_box[2]))
	# hit points by its bulk: a horse ~110, a mammoth ~250, a moth 15. A machine's plate holds more than flesh of its size
	var bulk := pow(maxf(0.001, body.x * body.y * body.z), 1.0 / 3.0)
	var hp := clampf(60.0 * bulk, 15.0, 420.0) * (1.6 if kind == "mech" else 1.0)
	# its reach from its own middle: out to its front, and what it strikes with. Most rigs stand on the middle of their whole length, tail and
	# all, so the nose is half of that ahead; the others' rows say where it is. (One wider than long: half its body's width; its span is no reach)
	var front := maxf(float(more.get("nose", size.z * 0.5)), body.x * 0.5)
	var reach := front + (0.9 if kind == "mech" else 0.7)
	return {
		"key": key, "kind": kind, "family": family, "size": size, "body": body,
		"winged": family == "flyer" or bool(more.get("winged", false)), "hp": hp, "front": front, "reach": reach,
		"skills": (fam["skills"] as Dictionary).duplicate(), "armour": (fam["armour"] as Array).duplicate(), "moves": (fam["moves"] as Array).duplicate(),
		"style": "creature:" + key,
		"species": "mech" if kind == "mech" else "beast",
	}


## a fauna rig's fighting record ({} if the bestiary has no entry for it)
static func fauna(key: String) -> Dictionary:
	if not FAUNA.has(key):
		return {}
	var e: Array = FAUNA[key]
	return _spec(key, "fauna", String(e[0]), e[1], e[2] if e.size() > 2 else {})


## a stationary predatory carnivorous plant's fighting record ({} if unknown)
static func flora(key: String) -> Dictionary:
	if not FLORA.has(key):
		return {}
	var e: Array = FLORA[key]
	var sp := _spec(key, "flora", String(e[0]), e[1])
	sp["stationary"] = true
	return sp


## a walker of the Mechs kit (mechs.glb; its prototype's meta: w, d, h): small under 2.2 m, large over 5
static func mech(key: String, meta: Dictionary) -> Dictionary:
	var w := maxf(0.4, float(meta.get("w", 1.5)))
	var d := maxf(0.4, float(meta.get("d", 1.5)))
	var h := maxf(0.4, float(meta.get("h", 2.0)))
	var family := "mech_small" if h < 2.2 else ("mech_large" if h > 5.0 else "mech_mid")
	return _spec(key, "mech", family, [w, h, d])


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
