class_name KSimFaction
extends RefCounted
## Unified Krator Faction / Polity Model (Settlements, Tribes, Orders, Guilds & Countries)
## Provides one interchangeable representation and strictly balanced double-entry transfer
## grammar denominated in canonical Izani Talents (T) so every settlement sim (Longsong,
## Skywatch, Esper, Guari, Airuna, Tiguantin Viejo, Solta, Mantis) interacts uniformly
## with nomadic/highland tribes, orders, and sovereign countries.

var id: String = ""
var display_name: String = ""
var kind: String = "settlement" # country | city_state | settlement | tribe | order | guild
var culture: String = "xanadu"
var suzerain_id: String = ""    # optional parent polity (e.g. qiblai_prismarchy, xanadu_sultanate)
var seat_share: float = 0.0     # e.g. 0.125 for 1/8 seat in Qiblai's 8-Orders Prismarchy

var treasury_talents: float = 1000.0
var manpower: int = 100
var stability: float = 0.75     # 0.0..1.0
var legitimacy: float = 0.75    # 0.0..1.0

var relations: Dictionary = {}  # other_id -> float (-100..+100)
var treaties: Dictionary = {}   # other_id -> Array[String]
var intel_log: Array = []       # Array[Dictionary] {tier: SEEN|SAID|INFERRED, topic, source, day}
var transfer_log: Array = []    # double-entry audit trail


func _init(p_id: String = "", p_name: String = "", p_kind: String = "settlement", p_culture: String = "xanadu", p_talents: float = 1000.0) -> void:
	id = p_id
	display_name = p_name if p_name != "" else p_id
	kind = p_kind
	culture = p_culture
	treasury_talents = p_talents


func relation_with(other_id: String) -> float:
	return float(relations.get(other_id, 0.0))


func shift_relation(other_id: String, delta: float) -> float:
	var next_val := clampf(relation_with(other_id) + delta, -100.0, 100.0)
	relations[other_id] = next_val
	return next_val


func has_treaty(other_id: String, treaty_kind: String) -> bool:
	if not treaties.has(other_id):
		return false
	return (treaties[other_id] as Array).has(treaty_kind)


func add_treaty(other_id: String, treaty_kind: String) -> void:
	if not treaties.has(other_id):
		treaties[other_id] = []
	var arr: Array = treaties[other_id]
	if not arr.has(treaty_kind):
		arr.append(treaty_kind)


func record_intel(tier: String, topic: String, source_id: String, day: int = 0) -> Dictionary:
	var rec := {
		"tier": tier if tier in ["SEEN", "SAID", "INFERRED"] else "SAID",
		"topic": topic,
		"source": source_id,
		"day": day,
	}
	intel_log.append(rec)
	return rec


## Strictly conserved double-entry Talent transfer between two factions (0.000000 residual)
static func transfer_talents(from_f: KSimFaction, to_f: KSimFaction, amount: float, reason: String, day: int = 0, rel_delta: float = 2.0) -> Dictionary:
	var amt := maxf(0.0, minf(amount, from_f.treasury_talents))
	from_f.treasury_talents -= amt
	to_f.treasury_talents += amt
	from_f.shift_relation(to_f.id, rel_delta)
	to_f.shift_relation(from_f.id, rel_delta)
	var entry := {
		"day": day,
		"from": from_f.id,
		"to": to_f.id,
		"amount_talents": amt,
		"reason": reason,
	}
	from_f.transfer_log.append(entry)
	to_f.transfer_log.append(entry)
	return entry


## Mutual treaty establishment (tribute, trade_charter, intel_sharing, escort_pact, pasture_rights, prismarchy_seat)
static func establish_treaty(a: KSimFaction, b: KSimFaction, treaty_kind: String, rel_bonus: float = 8.0) -> void:
	a.add_treaty(b.id, treaty_kind)
	b.add_treaty(a.id, treaty_kind)
	a.shift_relation(b.id, rel_bonus)
	b.shift_relation(a.id, rel_bonus)


## Curated intelligence trade (SEEN/SAID/INFERRED) between any two factions with conserved Talent payment
static func trade_intel(provider: KSimFaction, buyer: KSimFaction, tier: String, topic: String, fee_talents: float, day: int = 0) -> Dictionary:
	var tx := transfer_talents(buyer, provider, fee_talents, "intel_trade:" + topic, day, 3.0)
	var intel := buyer.record_intel(tier, topic, provider.id, day)
	return {"transfer": tx, "intel": intel}
