class_name KSimOrganization
extends KSimFaction
## Unified Krator Organization Model (`godot/krator/sim/ksim_organization.gd`)
## Coherently represents reigning governments ('Xanadu Sultanate'), municipal councils
## ('Eightfold Prismarchy of Qiblai'), monastic orders (all 8 individual Qiblai Orders),
## chartered houses ('House of the Rare Devisers', 'Brotherhood of the Two Horns',
## 'House of the Golden Tears'), independent foreign technates & merchant guilds
## ('Geomancer Technate', 'Yuni Merchants\' Guild', 'Dalab Gene-Priests\' Mission'),
## local artisan guilds ('Salvagers\' Guild of Theodiga', 'Tungang Glaziers\' Loj'),
## settlements, and nomad tribes under ONE interchangeable 6-pillar schema:
##   1. Budget & Double-Entry Cash-Flow Ledger (conserved Izani Talents, 1 T = 12 qud, + KMoney sync)
##   2. Real Estate Portfolio (owned/leased compounds, monasteries, palaces, concessions, warehouses)
##   3. Owned & Traded Items (conserved physical inventory stocks, production lines, bilateral trade log)
##   4. Membership Roster (deterministic KSimNames sovereigns, prismarchs, syndics, factors, workers, guards)
##   5. Intra- & Trans-National Diplomacy and Objective Pursuits (jurisdiction tiers, charters, active pursuits)
##   6. Internal Governance (council seats, quorum/voting rules, empty 9th Honor Seat, motions & resolutions)

const KSimNames := preload("res://krator/ksim_names.gd")

## Canonical bimetallic conversion (`LORE.md:1784`, `sbi_sim_layer.gd:91`): 1 Izani Talent = 12 Xanadui quds.
const QUD_PER_TALENT := 12.0

# ---- Pillar 1: Budget & Double-Entry Cash-Flow Ledger ----
var opening_treasury_talents: float = 0.0
var money_account_id: String = ""
var revenues_by_kind: Dictionary = {}   # category -> float (Talents)
var expenses_by_kind: Dictionary = {}   # category -> float (Talents)
var cash_flow_log: Array = []           # Array[Dictionary] {day, dir, category, other_id, talents, quds, note}

# ---- Pillar 2: Real Estate Portfolio ----
var real_estate: Array = []             # Array[Dictionary] {id, name, settlement_id, kind, lot_ids, coords, area_m2, headcount, value_talents, upkeep_talents_day, notes}

# ---- Pillar 3: Owned & Traded Items ----
var opening_inventory_kg: Dictionary = {}
var inventory_kg: Dictionary = {}       # good -> float (kg or canonical piece unit from xan-tune.js)
var produced_kg: Dictionary = {}        # good -> float
var consumed_kg: Dictionary = {}        # good -> float
var bought_kg: Dictionary = {}          # good -> float
var sold_kg: Dictionary = {}            # good -> float
var production_lines: Array = []        # Array[Dictionary] {id, name, settlement_id, inputs, outputs, daily_batches}
var export_schedule: Dictionary = {}    # good -> {reserve: float, price_qud: float, daily_cap: float, buyers: Array}
var import_schedule: Dictionary = {}    # good -> {target: float, max_price_qud: float, daily_cap: float}
var item_trade_log: Array = []          # Array[Dictionary] {day, dir, good, qty, price_qud, quds, talents, counterparty_id}

# ---- Pillar 4: Membership Roster ----
var roster: Array = []                  # Array[Dictionary] {id, name, title, rank, role, culture, people, tier, sex, settlement_id, stipend_qud_day}
var rank_counts: Dictionary = {"leader": 0, "officer": 0, "member": 0, "worker": 0, "guard": 0}

# ---- Pillar 5: Intra- & Trans-National Diplomacy and Objective Pursuits ----
var org_scope: String = "settlement"    # reigning_sovereign | municipal_council | monastic_order | chartered_house | foreign_technate | foreign_merchant_guild | foreign_mission | artisan_guild | nomad_tribe | settlement
var home_nation_id: String = "xanadu_sultanate"
var host_settlements: Array = []        # settlements where this org holds active real estate / chapters
var diplomatic_stances: Dictionary = {} # other_id -> {level: intra_settlement|intra_national|transnational, posture: String, charter: String}
var objectives: Array = []              # Array[Dictionary] {id, title, kind, level, target_id, settlement_id, progress, goal, daily_budget_talents, beneficiary_id, status}

# ---- Pillar 6: Internal Governance ----
var internal_governance: Dictionary = {
	"model": "COUNCIL",
	"leader_title": "Head",
	"leader_name": "",
	"council_title": "Council",
	"quorum_share": 0.625,
	"charter_quorum_share": 0.75,
	"succession_rule": "collegial_election",
	"dividend_rule": "retained_in_treasury",
	"seats": [],                        # Array[Dictionary] {seat_no, org_id, holder_name, title, vote_weight, dividend_share, status}
	"active_motion": "",
	"resolutions": [],                  # Array[Dictionary] {day, motion, aye_weight, nay_weight, passed, votes}
}


func _init(
	p_id: String = "",
	p_name: String = "",
	p_kind: String = "settlement",
	p_culture: String = "xanadu",
	p_talents: float = 1000.0,
	p_scope: String = "settlement"
) -> void:
	super._init(p_id, p_name, p_kind, p_culture, p_talents)
	opening_treasury_talents = p_talents
	org_scope = p_scope


static func talents_to_quds(talents: float) -> float:
	return talents * QUD_PER_TALENT


static func quds_to_talents(quds: float) -> float:
	return quds / QUD_PER_TALENT


# -----------------------------------------------------------------------------
# Pillar 1: Budget & Conserved Double-Entry Cash-Flow Accounting
# -----------------------------------------------------------------------------

func total_revenues_talents() -> float:
	var s := 0.0
	for k: Variant in revenues_by_kind:
		s += float(revenues_by_kind[k])
	return s


func total_expenses_talents() -> float:
	var s := 0.0
	for k: Variant in expenses_by_kind:
		s += float(expenses_by_kind[k])
	return s


func net_cash_flow_talents() -> float:
	return treasury_talents - opening_treasury_talents


func _record_cash_flow(day: int, dir: String, category: String, other_id: String, amt_talents: float, note: String) -> void:
	if amt_talents <= 0.0:
		return
	if dir == "in":
		revenues_by_kind[category] = float(revenues_by_kind.get(category, 0.0)) + amt_talents
	else:
		expenses_by_kind[category] = float(expenses_by_kind.get(category, 0.0)) + amt_talents
	cash_flow_log.append({
		"day": day,
		"dir": dir,
		"category": category,
		"other_id": other_id,
		"talents": amt_talents,
		"quds": talents_to_quds(amt_talents),
		"note": note,
	})


## Strictly conserved double-entry Talent transfer recording revenue & expense categories on both organizations.
static func book_transfer(
	from_org: KSimFaction,
	to_org: KSimFaction,
	amount_talents: float,
	rev_category: String,
	exp_category: String,
	note: String,
	day: int = 0,
	rel_delta: float = 0.5
) -> Dictionary:
	if from_org == null or to_org == null or from_org == to_org or amount_talents <= 0.0:
		return {"amount_talents": 0.0}
	var tx := KSimFaction.transfer_talents(from_org, to_org, amount_talents, note, day, rel_delta)
	var actual := float(tx.get("amount_talents", 0.0))
	if actual > 0.0:
		if from_org is KSimOrganization:
			(from_org as KSimOrganization)._record_cash_flow(day, "out", exp_category, to_org.id, actual, note)
		if to_org is KSimOrganization:
			(to_org as KSimOrganization)._record_cash_flow(day, "in", rev_category, from_org.id, actual, note)
	return tx


# -----------------------------------------------------------------------------
# Pillar 2: Real Estate Portfolio
# -----------------------------------------------------------------------------

func add_property(spec: Dictionary) -> Dictionary:
	var rec := {
		"id": str(spec.get("id", "%s.prop.%d" % [id, real_estate.size()])),
		"name": str(spec.get("name", "Compound")),
		"settlement_id": str(spec.get("settlement_id", "")),
		"kind": str(spec.get("kind", "compound")),
		"lot_ids": (spec.get("lot_ids", []) as Array).duplicate(),
		"coords": spec.get("coords", Vector3.ZERO),
		"area_m2": float(spec.get("area_m2", 400.0)),
		"headcount": int(spec.get("headcount", 12)),
		"value_talents": float(spec.get("value_talents", 800.0)),
		"upkeep_talents_day": float(spec.get("upkeep_talents_day", 0.5)),
		"charter_status": str(spec.get("charter_status", "freehold")),
		"notes": str(spec.get("notes", "")),
	}
	real_estate.append(rec)
	var sid := str(rec["settlement_id"])
	if sid != "" and not host_settlements.has(sid):
		host_settlements.append(sid)
	return rec


func properties_in(settlement_id: String) -> Array:
	var out: Array = []
	for p_v: Variant in real_estate:
		var p: Dictionary = p_v
		if str(p.get("settlement_id", "")) == settlement_id:
			out.append(p)
	return out


func total_real_estate_value_talents() -> float:
	var v := 0.0
	for p_v: Variant in real_estate:
		v += float((p_v as Dictionary).get("value_talents", 0.0))
	return v


func total_real_estate_area_m2() -> float:
	var a := 0.0
	for p_v: Variant in real_estate:
		a += float((p_v as Dictionary).get("area_m2", 0.0))
	return a


func daily_property_upkeep_talents() -> float:
	var u := 0.0
	for p_v: Variant in real_estate:
		u += float((p_v as Dictionary).get("upkeep_talents_day", 0.0))
	return u


# -----------------------------------------------------------------------------
# Pillar 3: Owned & Traded Items (Conserved Physical Goods & Production)
# -----------------------------------------------------------------------------

func seed_inventory(stocks: Dictionary) -> void:
	for g_v: Variant in stocks:
		var g := str(g_v)
		var q := maxf(0.0, float(stocks[g_v]))
		inventory_kg[g] = q
		opening_inventory_kg[g] = q


func stock_of(good: String) -> float:
	return float(inventory_kg.get(good, 0.0))


func add_production_line(line_spec: Dictionary) -> void:
	production_lines.append({
		"id": str(line_spec.get("id", "%s.line.%d" % [id, production_lines.size()])),
		"name": str(line_spec.get("name", "Workshop")),
		"settlement_id": str(line_spec.get("settlement_id", "")),
		"inputs": (line_spec.get("inputs", {}) as Dictionary).duplicate(),
		"outputs": (line_spec.get("outputs", {}) as Dictionary).duplicate(),
		"daily_batches": float(line_spec.get("daily_batches", 1.0)),
	})


func set_export(good: String, reserve_kg: float, price_qud: float, daily_cap_kg: float, buyers: Array = []) -> void:
	export_schedule[good] = {
		"reserve": reserve_kg,
		"price_qud": price_qud,
		"daily_cap": daily_cap_kg,
		"buyers": buyers.duplicate(),
	}


func set_import(good: String, target_kg: float, max_price_qud: float, daily_cap_kg: float) -> void:
	import_schedule[good] = {
		"target": target_kg,
		"max_price_qud": max_price_qud,
		"daily_cap": daily_cap_kg,
	}


func run_daily_production() -> Dictionary:
	var made := {}
	var used := {}
	for l_v: Variant in production_lines:
		var l: Dictionary = l_v
		var want_b := float(l.get("daily_batches", 0.0))
		if want_b <= 0.0:
			continue
		var ins: Dictionary = l.get("inputs", {})
		var outs: Dictionary = l.get("outputs", {})
		var max_b := want_b
		for ig_v: Variant in ins:
			var ig := str(ig_v)
			var need_per := float(ins[ig_v])
			if need_per > 0.0:
				max_b = minf(max_b, stock_of(ig) / need_per)
		if max_b <= 1e-6:
			continue
		for ig_v: Variant in ins:
			var ig := str(ig_v)
			var take := float(ins[ig_v]) * max_b
			inventory_kg[ig] = maxf(0.0, stock_of(ig) - take)
			consumed_kg[ig] = float(consumed_kg.get(ig, 0.0)) + take
			used[ig] = float(used.get(ig, 0.0)) + take
		for og_v: Variant in outs:
			var og := str(og_v)
			var give := float(outs[og_v]) * max_b
			inventory_kg[og] = stock_of(og) + give
			produced_kg[og] = float(produced_kg.get(og, 0.0)) + give
			made[og] = float(made.get(og, 0.0)) + give
	return {"produced": made, "consumed": used}


## Strictly conserved bilateral physical-good & Talent settlement (with optional customs/royalty split).
static func execute_item_trade(
	seller: KSimOrganization,
	buyer: KSimOrganization,
	good: String,
	want_qty: float,
	unit_price_qud: float,
	day: int,
	customs_org: KSimOrganization = null,
	customs_rate: float = 0.0,
	note: String = ""
) -> Dictionary:
	if seller == null or buyer == null or seller == buyer or want_qty <= 0.0 or unit_price_qud <= 0.0:
		return {"qty": 0.0, "talents": 0.0}
	var avail := seller.stock_of(good)
	var unit_t := quds_to_talents(unit_price_qud)
	var afford := (buyer.treasury_talents * 0.45) / maxf(unit_t, 1e-6)
	var qty := minf(want_qty, minf(avail, afford))
	qty = floorf(qty * 100.0) * 0.01
	if qty <= 0.01:
		return {"qty": 0.0, "talents": 0.0}
	var gross_t := qty * unit_t
	var duty_t := clampf(gross_t * clampf(customs_rate, 0.0, 0.5), 0.0, gross_t) if customs_org != null and customs_org != buyer and customs_org != seller else 0.0
	var net_t := gross_t - duty_t

	# Move physical inventory strictly 1:1
	seller.inventory_kg[good] = maxf(0.0, seller.stock_of(good) - qty)
	buyer.inventory_kg[good] = buyer.stock_of(good) + qty
	seller.sold_kg[good] = float(seller.sold_kg.get(good, 0.0)) + qty
	buyer.bought_kg[good] = float(buyer.bought_kg.get(good, 0.0)) + qty

	var tag := note if note != "" else ("trade:%s:%.1f" % [good, qty])
	var tx_main := book_transfer(buyer, seller, net_t, "trade_sales", "input_purchases", tag, day, 0.35)
	var paid_net := float(tx_main.get("amount_talents", 0.0))
	var paid_duty := 0.0
	if duty_t > 0.0 and customs_org != null:
		var tx_duty := book_transfer(buyer, customs_org, duty_t, "customs_and_licences", "customs_and_licences", "customs:" + tag, day, 0.15)
		paid_duty = float(tx_duty.get("amount_talents", 0.0))
	var paid_tot := paid_net + paid_duty

	var seller_rec := {
		"day": day, "dir": "sell", "good": good, "qty": qty,
		"price_qud": unit_price_qud, "quds": talents_to_quds(paid_net), "talents": paid_net,
		"counterparty_id": buyer.id,
	}
	var buyer_rec := {
		"day": day, "dir": "buy", "good": good, "qty": qty,
		"price_qud": unit_price_qud, "quds": talents_to_quds(paid_tot), "talents": paid_tot,
		"counterparty_id": seller.id,
	}
	seller.item_trade_log.append(seller_rec)
	buyer.item_trade_log.append(buyer_rec)
	return {"qty": qty, "talents": paid_tot, "net_talents": paid_net, "duty_talents": paid_duty}


## Strictly conserved in-kind tithe / Fifth / royalty delivery (0.000000 kg residual).
static func deliver_in_kind(
	from_org: KSimOrganization,
	to_org: KSimOrganization,
	good: String,
	qty: float,
	reason: String,
	day: int
) -> float:
	if from_org == null or to_org == null or from_org == to_org or qty <= 0.0:
		return 0.0
	var actual := minf(qty, from_org.stock_of(good))
	if actual <= 0.0:
		return 0.0
	from_org.inventory_kg[good] = maxf(0.0, from_org.stock_of(good) - actual)
	to_org.inventory_kg[good] = to_org.stock_of(good) + actual
	from_org.item_trade_log.append({"day": day, "dir": "tithe_out", "good": good, "qty": actual, "price_qud": 0.0, "quds": 0.0, "talents": 0.0, "counterparty_id": to_org.id, "reason": reason})
	to_org.item_trade_log.append({"day": day, "dir": "tithe_in", "good": good, "qty": actual, "price_qud": 0.0, "quds": 0.0, "talents": 0.0, "counterparty_id": from_org.id, "reason": reason})
	return actual


# -----------------------------------------------------------------------------
# Pillar 4: Membership Roster (Deterministic KSimNames Naming)
# -----------------------------------------------------------------------------

func populate_roster(settlement_id: String, entries: Array, total_manpower: int = -1) -> void:
	roster.clear()
	rank_counts = {"leader": 0, "officer": 0, "member": 0, "worker": 0, "guard": 0}
	var idx := 0
	for e_v: Variant in entries:
		var e: Dictionary = e_v
		var count := maxi(1, int(e.get("count", 1)))
		var rank := str(e.get("rank", "member"))
		var role := str(e.get("role", rank))
		var title := str(e.get("title", role.capitalize()))
		var cult := str(e.get("culture", culture))
		var peop := str(e.get("people", cult))
		var tier := str(e.get("tier", "town"))
		var sid := str(e.get("settlement_id", settlement_id))
		var stipend := float(e.get("stipend_qud_day", 0.35))
		var fixed_name := str(e.get("fixed_name", ""))
		for k in range(count):
			var sex := str(e.get("sex", "f" if (idx + k) % 2 == 1 else "m"))
			var slot_key := "%s:%s:%d" % [id, role, idx]
			var nm_rec: Dictionary = KSimNames.draw_person(sid if sid != "" else id, slot_key, cult, sex, "noble" if rank in ["leader", "officer"] else "common", {}, 1)
			var full_name := fixed_name if (fixed_name != "" and k == 0) else str(nm_rec.get("typed", nm_rec.get("name", slot_key)))
			var member := {
				"id": "%s.m.%03d" % [id, idx],
				"name": full_name,
				"title": title,
				"rank": rank,
				"role": role,
				"culture": cult,
				"people": peop,
				"tier": tier,
				"sex": sex,
				"settlement_id": sid,
				"stipend_qud_day": stipend,
			}
			roster.append(member)
			rank_counts[rank] = int(rank_counts.get(rank, 0)) + 1
			if rank == "leader" and str(internal_governance.get("leader_name", "")) == "":
				internal_governance["leader_name"] = full_name
				internal_governance["leader_title"] = title
			idx += 1
	manpower = total_manpower if total_manpower > 0 else maxi(manpower, roster.size())


func leader_record() -> Dictionary:
	for m_v: Variant in roster:
		var m: Dictionary = m_v
		if str(m.get("rank", "")) == "leader":
			return m
	return roster[0] if not roster.is_empty() else {}


func daily_roster_stipend_talents() -> float:
	var q := 0.0
	for m_v: Variant in roster:
		q += float((m_v as Dictionary).get("stipend_qud_day", 0.0))
	return quds_to_talents(q)


# -----------------------------------------------------------------------------
# Pillar 5: Intra- & Trans-National Diplomacy and Objective Pursuits
# -----------------------------------------------------------------------------

func set_diplomatic_stance(other_id: String, level: String, posture: String, charter: String = "", initial_rel: float = NAN) -> void:
	diplomatic_stances[other_id] = {
		"level": level, # intra_settlement | intra_national | transnational
		"posture": posture,
		"charter": charter,
	}
	if not is_nan(initial_rel):
		relations[other_id] = clampf(initial_rel, -100.0, 100.0)


func add_objective(spec: Dictionary) -> Dictionary:
	var obj := {
		"id": str(spec.get("id", "%s.obj.%d" % [id, objectives.size()])),
		"title": str(spec.get("title", "Strategic Pursuit")),
		"kind": str(spec.get("kind", "trade_expansion")),
		"level": str(spec.get("level", "intra_national")), # intra_settlement | intra_national | transnational
		"target_id": str(spec.get("target_id", "")),
		"settlement_id": str(spec.get("settlement_id", "")),
		"progress": float(spec.get("progress", 0.0)),
		"goal": maxf(1.0, float(spec.get("goal", 100.0))),
		"daily_budget_talents": maxf(0.0, float(spec.get("daily_budget_talents", 2.0))),
		"beneficiary_id": str(spec.get("beneficiary_id", "")),
		"status": "active",
		"completions": 0,
	}
	objectives.append(obj)
	return obj


func step_objectives_day(day: int, world_orgs: Dictionary) -> Array:
	var events: Array = []
	for obj_v: Variant in objectives:
		var obj: Dictionary = obj_v
		if str(obj.get("status", "active")) != "active":
			continue
		var bud := float(obj.get("daily_budget_talents", 0.0))
		var ben_id := str(obj.get("beneficiary_id", obj.get("target_id", "")))
		var ben: KSimFaction = world_orgs.get(ben_id) as KSimFaction
		var spent := 0.0
		if bud > 0.0 and ben != null and ben != self and treasury_talents > bud * 4.0:
			var tx := book_transfer(
				self, ben, bud,
				"hospital_and_pilgrim_waqf" if str(obj["kind"]) in ["pilgrim_clinic", "sacred_ritual", "kora_waqf"] else "escort_and_tally_fees",
				"expedition_and_objective_spend",
				"objective:" + str(obj["id"]),
				day,
				0.2
			)
			spent = float(tx.get("amount_talents", 0.0))
		var gain := 3.5 + spent * 0.45 + legitimacy * 1.5
		obj["progress"] = float(obj.get("progress", 0.0)) + gain
		if float(obj["progress"]) >= float(obj["goal"]):
			obj["completions"] = int(obj.get("completions", 0)) + 1
			obj["progress"] = fmod(float(obj["progress"]), float(obj["goal"]))
			legitimacy = clampf(legitimacy + 0.015, 0.0, 1.0)
			stability = clampf(stability + 0.01, 0.0, 1.0)
			events.append("objective_milestone:%s#%d" % [str(obj["id"]), int(obj["completions"])])
	return events


# -----------------------------------------------------------------------------
# Pillar 6: Internal Governance & Summary Snapshot
# -----------------------------------------------------------------------------

func configure_governance(spec: Dictionary) -> void:
	for k: Variant in spec:
		internal_governance[str(k)] = spec[k]
	if str(internal_governance.get("leader_name", "")) == "":
		var ldr := leader_record()
		if not ldr.is_empty():
			internal_governance["leader_name"] = str(ldr.get("name", ""))
			internal_governance["leader_title"] = str(ldr.get("title", internal_governance.get("leader_title", "Head")))


func summary_snapshot() -> Dictionary:
	return {
		"id": id,
		"display_name": display_name,
		"kind": kind,
		"org_scope": org_scope,
		"culture": culture,
		"suzerain_id": suzerain_id,
		"seat_share": seat_share,
		"opening_treasury_talents": opening_treasury_talents,
		"treasury_talents": treasury_talents,
		"treasury_quds": talents_to_quds(treasury_talents),
		"revenues_by_kind": revenues_by_kind.duplicate(true),
		"expenses_by_kind": expenses_by_kind.duplicate(true),
		"total_revenues_talents": total_revenues_talents(),
		"total_expenses_talents": total_expenses_talents(),
		"net_cash_flow_talents": net_cash_flow_talents(),
		"real_estate_count": real_estate.size(),
		"real_estate_area_m2": total_real_estate_area_m2(),
		"real_estate_value_talents": total_real_estate_value_talents(),
		"inventory_kg": inventory_kg.duplicate(true),
		"produced_kg": produced_kg.duplicate(true),
		"consumed_kg": consumed_kg.duplicate(true),
		"bought_kg": bought_kg.duplicate(true),
		"sold_kg": sold_kg.duplicate(true),
		"roster_size": roster.size(),
		"manpower": manpower,
		"leader": internal_governance.get("leader_name", ""),
		"leader_title": internal_governance.get("leader_title", ""),
		"governance_model": internal_governance.get("model", ""),
		"active_motion": internal_governance.get("active_motion", ""),
		"resolutions_count": (internal_governance.get("resolutions", []) as Array).size(),
		"objectives_count": objectives.size(),
		"diplomatic_stances_count": diplomatic_stances.size(),
	}
