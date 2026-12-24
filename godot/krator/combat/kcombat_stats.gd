# KCombatStats: 7-Limb Health, Bleed, Dismemberment & Prosthetics, Poise/Focus gauges,
# Kenshi Stronger-Opponent XP (with Martial Arts 25%/100% fix), and Krator Species/Mod hooks.
class_name KCombatStats
extends RefCounted

const LIMBS := ["head", "chest", "stomach", "left_arm", "right_arm", "left_leg", "right_leg"]
const VITAL_LIMBS := ["head", "chest", "stomach"]
const SEVERABLE_LIMBS := ["left_arm", "right_arm", "left_leg", "right_leg"]

const SPECIES_LIMB_MULT := {
	"human": 1.0,
	"shek": 1.25,
	"giant": 1.60,
	"lizardman": 1.10,
	"coyote": 0.95,
	"frog": 0.95,
	"hykkousoi": 1.05,
	"skeleton": 2.0,
	"aidol": 2.0,
	"seraph": 1.35,
	"archon": 1.35,
	"medusa": 1.30,
	"revenant": 1.35,
	"djinn": 1.35,
	"extraplanar": 1.35,
}

const HOVER_SPECIES := ["seraph", "archon", "medusa", "revenant", "djinn"]
const FOUR_ARM_MODS := [
	"mod_arms_flesh",
	"mod_arms_cyber",
	"mod_arms_cyber_up",
	"mod_arms_loader",
	"mod_arms_loader_up",
	"mod_arms_surgical",
	"mod_arms_surgical_up",
]
const DIGITIGRADE_MODS := ["mod_legs_lizard", "mod_legs_coyote", "mod_legs_frog"]

const PROSTHETIC_HP := {
	"mod_arms_cyber": 150.0,
	"mod_arms_cyber_up": 150.0,
	"mod_arms_loader": 180.0,
	"mod_arms_loader_up": 180.0,
	"mod_arms_surgical": 135.0,
	"mod_arms_surgical_up": 135.0,
}

signal limb_damaged(limb: String, hp: float, max_hp: float, dmg: float)
signal limb_crippled(limb: String)
signal limb_severed(limb: String)
signal prosthetic_installed(limb: String, mod_id: String)
signal guard_broken()
signal xp_gained(skill_name: String, amount: float, new_value: float)
signal shield_hit(absorbed: float, left: float)
signal shield_down()

var species := "human"
var sever_mode := "frequent"              # "frequent" | "rare" | "never" (locked in: "frequent" active by default)
var is_hover_entity := false
var armor_weight_kg := 4.0

var char_record: Dictionary = {}
var char_kit: Dictionary = {}
var installed_mods: Array[String] = []
var explicit_arms := 0                    # >0 overrides derived arm count when testing without kit.json

# Core RPG Skills & Attributes (0..100)
var melee_attack := 15.0
var melee_defense := 15.0
var martial_arts := 15.0
var dodge := 15.0
var toughness := 15.0
var strength := 15.0
var dexterity := 15.0
var ranged := 15.0
# a personal energy shield (an artifact: krator/combat/kcombat_arms.gd): it takes physical and energy harm before the body;
# fire, cold and toxins pass it. It comes back at shield_regen a second after shield_delay s without a hit; an EMP drops it
var shield := 0.0
var shield_max := 0.0
var shield_regen := 10.0
var shield_delay := 3.0
var _shield_quiet := 0.0
const SHIELDED := ["blunt", "cut", "pierce", "blast", "laser", "shock", "arcane"]
## how much of a kind of armour a damage type meets: blast is overpressure (a third of the blunt plate stops it), a laser
## burns through half of what stops a point (pierce)
const ARMOR_OF := {"blast": ["armor_blunt", 0.35], "laser": ["armor_pierce", 0.5]}
var medicine := 15.0         # tending wounds, splinting (KCombatUses tend, splint)
var mechanics := 15.0        # mending armour, prosthetics, machines (KCombatUses repair)
var perception := 15.0       # spotting what hides: traps, buried mines, weak floors, a crust that rings hollow (KHazardSet.notice)
var athletics := 50.0        # what it carries and how fast it goes (KInventory.athletic_carry, athletic_pace); 50 is plain
var stealth := 15.0          # going unseen: how near a foe must be to notice it (KCombatAI.notices), unseen strikes, mines hidden
var sneaking := false        # moving quietly (the Sneak use): slower, and its stealth counts in full
var leadership := 15.0       # steadying the side: a leader near lifts its comrades' morale, and its Rally (KCombatMorale)
var morale := 70.0           # nerve, 0..100 (KCombatMorale): shaken under 40, breaking under 20, routed at 5
var routed := false          # running from the fight (KCombatAI flees) until clear of its foes
var fearless := false        # no morale at all: machines, Stalkers
var needs: Dictionary = {}    # the sim's meters (KCombatNeeds): eat, drink, sleep, warmth, 0 met .. 100 desperate
var need_trait := ""         # the sim's trait that weighs them (glutton, ascetic ..)
var need_k := 1.0            # its wind and focus come back at this (KCombatNeeds.need_k): hungry, weary, cold

var skill_xp: Dictionary = {
	"melee_attack": 0.0,
	"melee_defense": 0.0,
	"martial_arts": 0.0,
	"dodge": 0.0,
	"toughness": 0.0,
	"strength": 0.0,
	"dexterity": 0.0,
	"ranged": 0.0,
	"medicine": 0.0,
	"mechanics": 0.0,
	"athletics": 0.0,
	"stealth": 0.0,
	"leadership": 0.0,
}

# Poise / Posture & Focus bars
var max_poise := 60.0
var poise := 60.0
var max_focus := 100.0
var focus := 100.0
var blood_pool := 100.0
var max_blood_pool := 100.0

# 7-Limb state dictionary: limb_name -> { hp, max_hp, bleed_rate, crippled, severed, prosthetic_id, armor_cut, armor_blunt, armor_pierce }
var limbs: Dictionary = {}
var status := KCombatStatus.new()         # burning, freezing, poison, radiation, phased... (kcombat_status.gd)


func _init(p_species: String = "human", base_hp: float = 100.0) -> void:
	species = p_species.to_lower()
	is_hover_entity = HOVER_SPECIES.has(species)
	_init_limbs(base_hp)
	recalculate_derived(true)


func _init_limbs(base_hp: float = 100.0) -> void:
	var mult := float(SPECIES_LIMB_MULT.get(species, 1.0))
	limbs.clear()
	for l in LIMBS:
		var mhp := base_hp * mult
		limbs[l] = {
			"hp": mhp,
			"max_hp": mhp,
			"bleed_rate": 0.0,
			"crippled": false,
			"severed": false,
			"prosthetic_id": "",
			"armor_cut": 0.0,
			"armor_blunt": 0.0,
			"armor_pierce": 0.0,
		}


## one hide or plate on every limb: the share it turns of a cut, of a point and of a blow (a limb better covered already keeps what it has)
func clad(a: Array) -> void:
	for l: String in LIMBS:
		limbs[l]["armor_cut"] = maxf(float(limbs[l]["armor_cut"]), float(a[0]))
		limbs[l]["armor_pierce"] = maxf(float(limbs[l]["armor_pierce"]), float(a[1]))
		limbs[l]["armor_blunt"] = maxf(float(limbs[l]["armor_blunt"]), float(a[2]))


func configure_from_kchar(rec: Dictionary, kit: Dictionary = {}) -> void:
	char_record = rec
	char_kit = kit
	installed_mods.clear()
	for m in rec.get("mods", []):
		installed_mods.append(String(m))
	var people_id := String(rec.get("people", "") if rec.get("people") != null else "").to_lower()
	var body_id := String(rec.get("body", kit.get("body", ""))).to_lower()
	var spec_in := String(rec.get("species", "") if rec.get("species") != null else "").to_lower()
	if spec_in != "":
		set_species(spec_in)
	elif body_id.contains("giant"):
		set_species("giant")
	elif people_id != "" and SPECIES_LIMB_MULT.has(people_id):
		set_species(people_id)
	if HOVER_SPECIES.has(people_id) or bool(rec.get("hover", false)):
		is_hover_entity = true
	var tier_id := String(rec.get("tier", "") if rec.get("tier") != null else "").to_lower()
	if tier_id in ["singularity_archon", "ophanim_seraph", "abyssal_medusa", "censer_revenant", "accretion_djinn"]:
		is_hover_entity = true
	for num_k in ["strength", "dexterity", "toughness", "martial_arts", "melee_attack", "melee_defense", "dodge", "ranged", "armor_weight_kg"]:
		if rec.has(num_k):
			set(num_k, float(rec[num_k]))
	if rec.has("melee_atk"):
		melee_attack = float(rec["melee_atk"])
	if rec.has("melee_def"):
		melee_defense = float(rec["melee_def"])
	_apply_equipped_armor_ratings(rec)
	recalculate_derived(true)


func _apply_equipped_armor_ratings(rec: Dictionary) -> void:
	# Explicit preset armor ratings override or seed all 7 limbs when present
	if rec.has("armor_cut") or rec.has("armor_pierce") or rec.has("armor_blunt"):
		var pc := clampf(float(rec.get("armor_cut", 0.0)), 0.0, 0.90)
		var pp := clampf(float(rec.get("armor_pierce", 0.0)), 0.0, 0.90)
		var pb := clampf(float(rec.get("armor_blunt", 0.0)), 0.0, 0.90)
		for l in LIMBS:
			if limbs.has(l):
				limbs[l]["armor_cut"] = pc
				limbs[l]["armor_pierce"] = pp
				limbs[l]["armor_blunt"] = pb
		return

	var arm: Dictionary = rec.get("armour", {}) if rec.get("armour") is Dictionary else {}
	var tier_id := String(rec.get("tier", "") if rec.get("tier") != null else "").to_lower()
	if arm.is_empty() and tier_id == "":
		return

	# Reset limb mitigation before accumulating per-slot armor profiles
	for l in LIMBS:
		if limbs.has(l):
			limbs[l]["armor_cut"] = 0.0
			limbs[l]["armor_pierce"] = 0.0
			limbs[l]["armor_blunt"] = 0.0

	var tier_profile := ""
	if tier_id in ["tal_cataphract", "praetorian", "pc_legatus", "shl_siege_guard", "forgemaster_pilot", "rc6", "crab_marine"]:
		tier_profile = "heavy_plate"
	elif tier_id in ["legionary", "watch", "tal_pass_guard", "pyl_decurion_guard", "pyl_dust_vexillarius", "marr_classiarius", "dil_cut_guard", "warden", "lancer", "skywatch_guard", "ardent_silk_guard"]:
		tier_profile = "medium_plate"
	elif tier_id in ["skirmisher", "tal_highland_auxilia", "dil_aidol_voltigeur", "marr_corsair", "shl_enforcer"]:
		tier_profile = "light_brigandine"

	var slot_zones := {
		"head": ["head"],
		"torso": ["chest", "stomach", "left_arm", "right_arm"],
		"gloves": ["left_arm", "right_arm"],
		"legs": ["left_leg", "right_leg"],
		"feet": ["left_leg", "right_leg"],
	}
	var slot_weights := {"head": 0.16, "torso": 0.48, "gloves": 0.10, "legs": 0.16, "feet": 0.10}
	var total_w_kg := 0.0
	var any_worn := false
	for slot_k: String in slot_zones.keys():
		var pid_v = arm.get(slot_k, null)
		if pid_v == null or String(pid_v) == "":
			if tier_profile == "":
				continue
		any_worn = true
		var pid := String(pid_v if pid_v != null else "").to_lower()
		var prof := tier_profile
		if prof == "":
			if pid.contains("cataphract") or pid.contains("cuirass") or pid.contains("praetorian") or pid.contains("legatus") or pid.contains("siege") or pid.contains("plate") or pid.contains("greave") or pid.contains("cassis") or pid.contains("galea") or pid.contains("burgonet") or pid.contains("helm"):
				prof = "heavy_plate" if (pid.contains("cataphract") or pid.contains("praetorian") or pid.contains("legatus") or pid.contains("siege")) else "medium_plate"
			elif pid.contains("segmentata") or pid.contains("hamata") or pid.contains("squamata") or pid.contains("mail") or pid.contains("lamellar") or pid.contains("vambrace"):
				prof = "medium_plate"
			elif pid.contains("linothorax") or pid.contains("brigandine") or pid.contains("subarmalis") or pid.contains("buff") or pid.contains("leather") or pid.contains("carapace") or pid.contains("scale"):
				prof = "light_brigandine"
			else:
				prof = "cloth"

		var rc := 0.08
		var rp := 0.05
		var rb := 0.06
		var full_suit_kg := 2.5
		match prof:
			"heavy_plate":
				rc = 0.74; rp = 0.64; rb = 0.46; full_suit_kg = 24.0
			"medium_plate":
				rc = 0.56; rp = 0.46; rb = 0.34; full_suit_kg = 15.0
			"light_brigandine":
				rc = 0.36; rp = 0.28; rb = 0.22; full_suit_kg = 9.0
		total_w_kg += full_suit_kg * float(slot_weights[slot_k])
		for z: String in slot_zones[slot_k]:
			if limbs.has(z):
				limbs[z]["armor_cut"] = maxf(float(limbs[z]["armor_cut"]), rc)
				limbs[z]["armor_pierce"] = maxf(float(limbs[z]["armor_pierce"]), rp)
				limbs[z]["armor_blunt"] = maxf(float(limbs[z]["armor_blunt"]), rb)

	if any_worn and not rec.has("armor_weight_kg"):
		armor_weight_kg = maxf(1.5, total_w_kg)


func set_species(new_species: String, base_hp: float = 100.0) -> void:
	species = new_species.to_lower()
	is_hover_entity = is_hover_entity or HOVER_SPECIES.has(species)
	var mult := float(SPECIES_LIMB_MULT.get(species, 1.0))
	for l in LIMBS:
		if not limbs.has(l):
			continue
		var st: Dictionary = limbs[l]
		if String(st["prosthetic_id"]) == "":
			var ratio := float(st["hp"]) / maxf(1.0, float(st["max_hp"]))
			st["max_hp"] = base_hp * mult
			st["hp"] = st["max_hp"] * ratio
	max_blood_pool = 100.0 * mult
	blood_pool = max_blood_pool


func recalculate_derived(fill_bars: bool = false) -> void:
	var old_max := maxf(1.0, max_poise)
	max_poise = 40.0 + toughness * 0.8 + strength * 0.4 + armor_weight_kg * 0.5
	max_focus = 100.0 + martial_arts * 0.25
	var old_st := maxf(1.0, max_stamina)
	max_stamina = 60.0 + toughness * 0.4 + strength * 0.2
	stamina = max_stamina if fill_bars else clampf(stamina * (max_stamina / old_st), 0.0, max_stamina)
	if fill_bars:
		poise = max_poise
		focus = max_focus
	else:
		poise = clampf(poise * (max_poise / old_max), 0.0, max_poise)
		focus = clampf(focus, 0.0, max_focus)


# ---- stamina (wind) and pain (consciousness) ----
# Stamina is breath, not balance (poise is balance): strikes, blocks, parries, dodges and closing on a foe spend it; it
# comes back after a breath (`_stamina_quiet`), slower under a load (`burden`, set by the host from what it carries)
# or in bad air, faster on an adrenal shot. Under 30 % it is winded: slower and weaker; at none it is spent and cannot
# dodge. Pain is what the wounds add (more at the head, none in a machine's or a prosthetic's limb, less the tougher
# it is), falling slowly; an adrenal shot hides half. Past KO_PAIN, or with blood under KO_BLOOD, it passes out; under
# DYING_BLOOD it is dying; the host (kparty_combat) keeps those states, wakes it, and lets it be revived.

var max_stamina := 100.0
var stamina := 100.0
var burden := 0.0                         # 0..1+: what it carries against what it can (KInventory.burden), set by the host
var _stamina_quiet := 0.0
var pain := 0.0
var wounds: Array = []                    # KCombatWounds records: {limb, kind, size, treated, infected, healed}
var scars: Array = []                     # what healed wounds left: {limb, kind}
const PAIN_K := {"head": 1.4, "chest": 1.0, "stomach": 1.1, "left_arm": 0.6, "right_arm": 0.6, "left_leg": 0.7, "right_leg": 0.7}
const KO_PAIN := 100.0
const WAKE_PAIN := 55.0
const KO_BLOOD := 0.45
const DYING_BLOOD := 0.25
const WINDED := 0.3


## how fast it goes for its athletics: 0.85 at none, 1 at 50, 1.15 at 100 (as KInventory.athletic_pace)
func athletic_pace() -> float:
	return 1.0 + (clampf(athletics, 0.0, 100.0) - 50.0) * 0.003


## how hidden it is, 0..0.95: its stealth while it sneaks; walking openly, none (it is heard)
func hidden_k() -> float:
	return clampf(stealth / 100.0, 0.0, 0.95) if sneaking else 0.0


func spend_stamina(x: float) -> void:
	if x <= 0.0:
		return
	stamina = maxf(0.0, stamina - x)
	_stamina_quiet = 0.0


func stamina_regen() -> float:
	var r := (8.0 + toughness * 0.08) * (1.0 - 0.6 * clampf(burden, 0.0, 1.0)) * (1.0 + 0.8 * clampf(status.level("adrenal"), 0.0, 1.0))
	if status.has("breathless") or status.has("suffocating"):
		r *= 0.5
	return r * need_k


## `exertion` stamina a second it is spending now (closing on a foe); otherwise it gets its breath back after a moment
func tick_stamina(dt: float, exertion: float = 0.0) -> void:
	if dt <= 0.0:
		return
	_stamina_quiet += dt
	if exertion > 0.0:
		stamina = maxf(0.0, stamina - exertion * (1.0 + clampf(burden, 0.0, 1.0)) * dt)
	elif _stamina_quiet >= 0.8:
		stamina = minf(max_stamina, stamina + stamina_regen() * dt)


func winded() -> bool:
	return stamina < WINDED * max_stamina


func spent() -> bool:
	return stamina < 1.0


## how fast and hard it acts against its best for its wind: 1 above WINDED, down to 0.65 with none left
func fatigue_mult() -> float:
	var line := WINDED * max_stamina
	if stamina >= line:
		return 1.0
	return lerpf(0.65, 1.0, stamina / maxf(line, 1.0))


func pain_felt() -> float:
	return pain * (1.0 - 0.5 * clampf(status.level("adrenal"), 0.0, 1.0))


func tick_pain(dt: float) -> void:
	if dt > 0.0 and pain > 0.0:
		# (it eases, but not below what its wounds keep under it)
		pain = maxf(minf(pain, KCombatWounds.pain_floor(self)), pain - (2.5 + toughness * 0.02) * dt)


## it passes out: the pain too much, or too little blood
func knocked_out() -> bool:
	return pain_felt() >= KO_PAIN or blood_pool < KO_BLOOD * max_blood_pool


## it can come to: the pain down and blood enough
func can_wake() -> bool:
	return pain_felt() < WAKE_PAIN and blood_pool >= KO_BLOOD * max_blood_pool


func dying() -> bool:
	return blood_pool < DYING_BLOOD * max_blood_pool


# ---- Krator Species & Mod Hooks ----

func get_arms_count() -> int:
	if explicit_arms > 0:
		return explicit_arms
	if not char_record.is_empty() and char_kit.has("items"):
		if KChar.arms(char_record, char_kit) >= 4:
			return 4
	for m in installed_mods:
		if FOUR_ARM_MODS.has(m):
			return 4
	for m in char_record.get("mods", []):
		if FOUR_ARM_MODS.has(String(m)):
			return 4
	# Count severed non-prosthetic arms as lost, unless 4-armed
	var base_arms := 4 if species == "giant" else 2
	return base_arms


func extra_parry_slots() -> int:
	return 1 if get_arms_count() >= 4 else 0


func is_digitigrade() -> bool:
	if not char_record.is_empty() and char_kit.has("items"):
		if KChar.replaces_feet(char_record, char_kit):
			return true
	for m in installed_mods:
		if DIGITIGRADE_MODS.has(m):
			return true
	for m in char_record.get("mods", []):
		if DIGITIGRADE_MODS.has(String(m)):
			return true
	return false


func lunge_multiplier() -> float:
	return 1.15 if is_digitigrade() else 1.0


func dodge_recovery_multiplier() -> float:
	return 0.85 if is_digitigrade() else 1.0


func is_immune_to_trip() -> bool:
	return is_hover_entity or HOVER_SPECIES.has(species)


# ---- 7-Limb Damage, Bleed, Severing & Cybernetic Prosthetics ----

func get_limb_hp(limb: String) -> float:
	return float(limbs.get(limb, {}).get("hp", 0.0))


func is_limb_crippled(limb: String) -> bool:
	return bool(limbs.get(limb, {}).get("crippled", false))


func is_limb_severed(limb: String) -> bool:
	return bool(limbs.get(limb, {}).get("severed", false))


func is_incapacitated() -> bool:
	if blood_pool <= 0.0:
		return true
	for v in VITAL_LIMBS:
		if float(limbs[v]["hp"]) < 0.0:
			return true
	return false


func apply_limb_damage(limb: String, raw_dmg: float, dmg_type: String = "blunt", defining_hit: bool = true, armor_pen: float = 0.0) -> Dictionary:
	var zone := limb if limbs.has(limb) else "chest"
	# phased or in stasis: no physical harm reaches it (fire, frost, poison and the rest do)
	if status.immune_physical() and KCombatStatus.PHYSICAL.has(dmg_type):
		return {"limb": zone, "damage": 0.0, "hp": float(limbs[zone]["hp"]), "max_hp": float(limbs[zone]["max_hp"]), "bleed_rate": float(limbs[zone]["bleed_rate"]),
			"crippled": bool(limbs[zone]["crippled"]), "severed": bool(limbs[zone]["severed"]), "incapacitated": is_incapacitated(), "phased": true}
	var st: Dictionary = limbs[zone]
	if bool(st["severed"]):
		# Spill hits on an already-severed stump redirect to chest/torso
		zone = "chest"
		st = limbs[zone]

	# the shield first: it takes what it can of the harm it stops
	if shield > 0.0 and SHIELDED.has(dmg_type.to_lower()) and raw_dmg > 0.0:
		var took := minf(shield, raw_dmg)
		shield -= took
		raw_dmg -= took
		_shield_quiet = 0.0
		shield_hit.emit(took, shield)
		if shield <= 0.0:
			shield_down.emit()
		if raw_dmg <= 0.0:
			return {"limb": zone, "damage": 0.0, "hp": float(st["hp"]), "max_hp": float(st["max_hp"]), "bleed_rate": float(st["bleed_rate"]),
				"crippled": bool(st["crippled"]), "severed": bool(st["severed"]), "incapacitated": is_incapacitated(), "shielded": took}

	var mit_key := "armor_" + dmg_type.to_lower()
	var mit_share := 1.0
	if ARMOR_OF.has(dmg_type.to_lower()):
		mit_key = String(ARMOR_OF[dmg_type.to_lower()][0])
		mit_share = float(ARMOR_OF[dmg_type.to_lower()][1])
	# (armour-piercing strips `armor_pen` of the plate: a hardened core through what turns a ball)
	var armor_mit := clampf(float(st.get(mit_key, 0.0)) * mit_share * (1.0 - clampf(armor_pen, 0.0, 1.0)), 0.0, 0.90)
	var toughness_mit := clampf(toughness * 0.003, 0.0, 0.30)
	var final_dmg := maxf(0.0, raw_dmg * (1.0 - armor_mit) * (1.0 - toughness_mit))

	var was_crippled := bool(st["crippled"])
	var was_severed := bool(st["severed"])
	st["hp"] = float(st["hp"]) - final_dmg

	# Bleed buildup on biological limbs from cut/pierce strikes
	var is_robotic := String(st["prosthetic_id"]) != "" or species in ["skeleton", "aidol", "mech"]
	# what it hurts: pain (none in metal), and a blow to the head dazes
	if final_dmg > 0.0 and not is_robotic and not status.is_machine:
		pain += final_dmg * float(PAIN_K.get(zone, 1.0)) * clampf(1.25 - toughness / 250.0, 0.8, 1.25)
		if zone == "head" and final_dmg >= 10.0:
			status.apply("dazed", final_dmg / 35.0)
	if not is_robotic and final_dmg > 0.0:
		if dmg_type == "cut":
			st["bleed_rate"] = float(st["bleed_rate"]) + final_dmg * 0.045
		elif dmg_type == "pierce":
			st["bleed_rate"] = float(st["bleed_rate"]) + final_dmg * 0.030
		elif dmg_type == "arcane":
			st["bleed_rate"] = float(st["bleed_rate"]) + final_dmg * 0.008

	var now_crippled := float(st["hp"]) < 0.0
	st["crippled"] = now_crippled

	var now_severed := was_severed
	var max_hp := float(st["max_hp"])
	if (not was_severed
			and defining_hit
			and sever_mode != "never"
			and SEVERABLE_LIMBS.has(zone)
			and String(st["prosthetic_id"]) == ""
			and float(st["hp"]) <= -1.0 * max_hp):
		var allow_sever := true
		if sever_mode == "rare":
			allow_sever = (dmg_type == "cut" or final_dmg >= 0.35 * max_hp)
		if allow_sever:
			now_severed = true
			st["severed"] = true
			st["crippled"] = true
			st["hp"] = -1.0 * max_hp
			if not is_robotic:
				st["bleed_rate"] = float(st["bleed_rate"]) + 0.85

	if not is_robotic and not status.is_machine:
		KCombatWounds.record(self, zone, final_dmg, dmg_type, now_crippled and not was_crippled)
	limb_damaged.emit(zone, float(st["hp"]), max_hp, final_dmg)
	if now_crippled and not was_crippled:
		limb_crippled.emit(zone)
	if now_severed and not was_severed:
		limb_severed.emit(zone)

	return {
		"limb": zone,
		"damage": final_dmg,
		"hp": float(st["hp"]),
		"max_hp": max_hp,
		"bleed_rate": float(st["bleed_rate"]),
		"crippled": bool(st["crippled"]),
		"severed": bool(st["severed"]),
		"incapacitated": is_incapacitated(),
	}


## the shield comes back after a quiet spell; an EMP holds it down
func tick_shield(dt: float) -> void:
	if shield_max <= 0.0:
		return
	if status.has("emp"):
		if shield > 0.0:
			shield = 0.0
			shield_down.emit()
		_shield_quiet = 0.0
		return
	_shield_quiet += dt
	if _shield_quiet >= shield_delay and shield < shield_max:
		shield = minf(shield_max, shield + shield_regen * dt)


func tick_bleed(dt: float) -> void:
	if dt <= 0.0:
		return
	var total_bleed := 0.0
	var clot_rate := 0.035 if species == "lizardman" else 0.020
	for l in LIMBS:
		var st: Dictionary = limbs[l]
		var br := float(st["bleed_rate"])
		if br > 0.0:
			total_bleed += br
			if not bool(st["severed"]):
				st["hp"] = float(st["hp"]) - br * dt * 0.35
				if float(st["hp"]) < 0.0:
					st["crippled"] = true
			st["bleed_rate"] = maxf(0.0, br - clot_rate * dt)
	if total_bleed > 0.0:
		blood_pool = maxf(0.0, blood_pool - total_bleed * dt)
	elif blood_pool < max_blood_pool:
		blood_pool = minf(max_blood_pool, blood_pool + 0.15 * dt)


func install_prosthetic(limb: String, mod_id: String, figure: Variant = null) -> bool:
	if not SEVERABLE_LIMBS.has(limb) or mod_id == "":
		return false
	var st: Dictionary = limbs[limb]
	var new_max := float(PROSTHETIC_HP.get(mod_id, 150.0))
	st["prosthetic_id"] = mod_id
	st["severed"] = false
	st["crippled"] = false
	st["bleed_rate"] = 0.0
	st["max_hp"] = new_max
	st["hp"] = new_max

	if not installed_mods.has(mod_id):
		installed_mods.append(mod_id)
	if not char_record.is_empty():
		var mods_arr: Array = char_record.get("mods", []).duplicate()
		if not mods_arr.has(mod_id):
			mods_arr.append(mod_id)
		char_record["mods"] = mods_arr
		if figure != null and figure is Object and figure.has_method("apply"):
			figure.apply(char_record)

	prosthetic_installed.emit(limb, mod_id)
	return true


# ---- Poise & Focus ----

func regen_poise(dt: float, is_guarding: bool = false, is_staggered: bool = false) -> void:
	if dt <= 0.0:
		return
	if not is_staggered:
		var rate := (4.5 if is_guarding else 14.0) * (1.0 + toughness * 0.005) * status.poise_regen_mult()
		poise = minf(max_poise, poise + rate * dt)
	focus = minf(max_focus, focus + 6.0 * need_k * dt)


func apply_block_poise(poise_dmg: float) -> bool:
	poise = maxf(0.0, poise - maxf(0.0, poise_dmg))
	var broken := poise <= 0.0
	if broken:
		guard_broken.emit()
		status.apply("dazed", 0.3)
	return broken


func restore_post_guard_break_poise() -> void:
	poise = max_poise * 0.65


func spend_focus(cost: float) -> bool:
	if cost <= 0.0:
		return true
	if focus + 1e-5 < cost:
		return false
	focus = maxf(0.0, focus - cost)
	return true


# ---- Kenshi Stronger-Opponent XP & Martial Arts Fix ----

static func xp_multiplier(my_skill: float, opp_skill: float) -> float:
	var delta := opp_skill - my_skill
	return clampf(1.0 + delta * 0.1, 0.1, 6.0)


func get_skill(skill_name: String) -> float:
	match skill_name:
		"melee_attack": return melee_attack
		"melee_defense": return melee_defense
		"martial_arts": return martial_arts
		"dodge": return dodge
		"toughness": return toughness
		"strength": return strength
		"dexterity": return dexterity
		"ranged": return ranged
		"perception": return perception
		"medicine": return medicine
		"mechanics": return mechanics
		"athletics": return athletics
		"stealth": return stealth
		"leadership": return leadership
	return 0.0


func set_skill(skill_name: String, val: float) -> void:
	var v := clampf(val, 0.0, 100.0)
	match skill_name:
		"melee_attack": melee_attack = v
		"melee_defense": melee_defense = v
		"martial_arts": martial_arts = v
		"dodge": dodge = v
		"toughness":
			toughness = v
			recalculate_derived(false)
		"strength":
			strength = v
			recalculate_derived(false)
		"dexterity": dexterity = v
		"ranged": ranged = v
		"perception": perception = v
		"medicine": medicine = v
		"mechanics": mechanics = v
		"athletics": athletics = v
		"stealth": stealth = v
		"leadership": leadership = v


## the skill points one use earns at skill `cur` against `opp` (the Stronger-Opponent multiplier, damped as the skill
## rises): the fight's gain, and krator/kprogress.gd's for training and work
static func skill_gain(cur: float, base_xp: float, opp_skill: float, outcome_scale: float = 1.0) -> float:
	if base_xp <= 0.0 or outcome_scale <= 0.0:
		return 0.0
	var mult := xp_multiplier(cur, opp_skill)
	# Higher levels require progressively more raw XP while respecting Stronger-Opponent multiplier
	var level_damp := 1.0 / (1.0 + cur * 0.04)
	return base_xp * mult * outcome_scale * level_damp


## the registry's growth.use (the Sim master cd64f8077, the owner's ruling 2026-12-04): skill points a world second of real
## use before the stronger rule; a fight exchange of e seconds grants base = per_s x e x its weight (KCombatDirector)
static var _use_per_s := -1.0


static func use_per_s() -> float:
	if _use_per_s < 0.0:
		_use_per_s = float((KGamePace.read("growth.use", {"per_s": 0.0005919}) as Dictionary).get("per_s", 0.0005919))
	return _use_per_s


func grant_combat_xp(skill_name: String, base_xp: float, opp_skill: float, outcome_scale: float = 1.0) -> float:
	if base_xp <= 0.0 or outcome_scale <= 0.0:
		return 0.0
	var cur := get_skill(skill_name)
	var mult := xp_multiplier(cur, opp_skill)
	var delta_skill := skill_gain(cur, base_xp, opp_skill, outcome_scale)
	var next_val := clampf(cur + delta_skill, 0.0, 100.0)
	set_skill(skill_name, next_val)
	skill_xp[skill_name] = float(skill_xp.get(skill_name, 0.0)) + base_xp * mult * outcome_scale
	xp_gained.emit(skill_name, delta_skill, next_val)
	return delta_skill


# Fixes Kenshi's Martial Arts training paradox: grants 25% XP on blocked/dodged strikes and 100% on landed hits.
func record_ma_strike_xp(opp_defense_skill: float, landed: bool, base_xp: float = 1.0) -> float:
	var scale := 1.0 if landed else 0.25
	return grant_combat_xp("martial_arts", base_xp, opp_defense_skill, scale)
