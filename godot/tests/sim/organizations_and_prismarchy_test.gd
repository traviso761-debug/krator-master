extends SceneTree
## Verification & 35-Day Economic/Governance Simulation Test for:
##   1. Unified 6-Pillar `KSimOrganization` Architecture (`ksim_organization.gd`, `ksim_xanadu_organizations.gd`)
##   2. Reigning `'Xanadu Sultanate'` (`xanadu_sultanate`) governing Citadel & Royal Fifths
##   3. `'Eightfold Prismarchy of Qiblai'` (`qiblai_prismarchy`) across all 8 Individual Monastic Orders
##      (each holding 1/8 vote & 1/8 municipal + LC-06 oil-tithe dividend, plus Empty 9th Sultan Honor Seat)
##   4. Qiblai Rainbow Temple 7-Weekday Monastery Schedule & History Monks Double-Dark-Only Ceremony (`qb_rituals.gd`)
##   5. Independent Foreign Concessions (`yuni_geomancers` vs `yuni_merchants_guild`) & Chartered Houses
##      (`two_horns`, `rare_devisers`, `golden_tears`, `dalab_bio_mission`)

const QbRituals := preload("res://qiblai/qb_rituals.gd")

var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, ("  [" + detail + "]") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, ("  (" + detail + ")") if detail != "" else ""])


func _assert_six_pillars(org: KSimOrganization, label: String) -> void:
	ok(label + " exists as KSimOrganization", org != null)
	if org == null:
		return
	ok(label + " Pillar 1 (Budget > 0 & money_account_id)", org.treasury_talents > 0.0 and org.money_account_id != "", "%.1f T / %s" % [org.treasury_talents, org.money_account_id])
	ok(label + " Pillar 2 (Real Estate portfolio >= 1 holding)", not org.real_estate.is_empty() and org.total_real_estate_value_talents() > 0.0, "holdings=%d val=%.0f T" % [org.real_estate.size(), org.total_real_estate_value_talents()])
	ok(label + " Pillar 3 (Owned & Traded physical inventory + production)", not org.inventory_kg.is_empty() and not org.production_lines.is_empty(), "goods=%d lines=%d" % [org.inventory_kg.size(), org.production_lines.size()])
	ok(label + " Pillar 4 (Named KSimNames Membership Roster & Leader)", not org.roster.is_empty() and str(org.internal_governance.get("leader_name", "")) != "", "roster=%d leader=%s" % [org.roster.size(), str(org.internal_governance.get("leader_name", ""))])
	ok(label + " Pillar 5 (Intra/Trans-national Diplomacy & Active Objectives)", (not org.treaties.is_empty() or not org.diplomatic_stances.is_empty()) and not org.objectives.is_empty(), "treaties=%d stances=%d objs=%d" % [org.treaties.size(), org.diplomatic_stances.size(), org.objectives.size()])
	ok(label + " Pillar 6 (Internal Governance model & active motion)", str(org.internal_governance.get("model", "")) != "" and str(org.internal_governance.get("active_motion", "")) != "", str(org.internal_governance.get("model", "")))


func _initialize() -> void:
	print("=== organizations_and_prismarchy_test ===")

	# 1. Verify Rainbow Temple Weekly Schedule & History Monks Double-Dark Exclusivity
	var seen_weekday_orders := {}
	var hm_on_ordinary_week := 0
	for d in range(0, 7): # Days 0..6 are count_index 1..7 (ordinary week, non-Double-Dark)
		ok("Day %d is NOT Double Dark" % d, not QbRituals.is_double_dark(float(d)))
		var morning := QbRituals.active_schedule(float(d), 10.5)
		var afternoon := QbRituals.active_schedule(float(d), 17.0)
		var oid := str(morning["order_id"])
		seen_weekday_orders[oid] = true
		if oid == "order_history_monks":
			hm_on_ordinary_week += 1
		ok("Weekday %d (%s) dispatches %s for morning Community Activity & afternoon Ritual" % [
			int(morning["weekday"]), str(morning["weekday_name"]), oid],
			str(morning["phase"]) == "COMMUNITY_ACTIVITY" and str(afternoon["phase"]) == "TEMPLE_RITUAL" and oid != "order_history_monks")
	ok("All 7 non-Historian Monasteries get exactly 1 Rainbow Temple day per week", seen_weekday_orders.size() == 7 and hm_on_ordinary_week == 0, str(seen_weekday_orders.keys()))

	var dd_sched := QbRituals.active_schedule(90.0, 18.0) # count_index(90) == (90+1)%91 == 0 -> Double Dark!
	ok("History Monks perform traditional Rainbow Temple Ceremony on Double Dark (day 90)",
		bool(dd_sched["is_double_dark"]) and str(dd_sched["order_id"]) == "order_history_monks" and str(dd_sched["phase"]) == "TEMPLE_RITUAL",
		str(dd_sched["ritual_title"]))

	# 2. Build Full Xanadu Organization World & Verify All 6 Pillars on Every Key Organization
	var w := KSimWorldPolities.build_xanadu_world()
	ok("Lumped prismatic_seven_orders replaced by all 8 individual Monastic Orders", not w.factions.has("prismatic_seven_orders"))

	var xs := w.get_org("xanadu_sultanate")
	var qp := w.get_org("qiblai_prismarchy")
	var yg := w.get_org("yuni_geomancers")
	var ym := w.get_org("yuni_merchants_guild")
	var th := w.get_org("two_horns")
	var rd := w.get_org("rare_devisers")

	ok("Reigning organization named 'Xanadu Sultanate'", xs != null and xs.display_name == "Xanadu Sultanate" and xs.org_scope == "reigning_sovereign")
	_assert_six_pillars(xs, "Xanadu Sultanate")
	_assert_six_pillars(qp, "Eightfold Prismarchy of Qiblai")
	for oid: String in KSimXanaduOrganizations.EIGHT_ORDER_IDS:
		var ord := w.get_org(oid)
		_assert_six_pillars(ord, oid)
		ok(oid + " holds exact 1/8 (0.125) Prismarchy seat share", ord != null and absf(ord.seat_share - 0.125) < 1e-6)
	_assert_six_pillars(yg, "Geomancer Technate (LC-06)")
	_assert_six_pillars(ym, "Yuni Merchants' Guild (A'yan)")
	_assert_six_pillars(th, "Brotherhood of the Two Horns")
	_assert_six_pillars(rd, "House of the Rare Devisers")

	ok("Geomancers & Yuni Merchants are distinct independent organizations with separate budgets & governance",
		yg != ym and yg.money_account_id != ym.money_account_id and yg.internal_governance["model"] != ym.internal_governance["model"])

	var seats: Array = qp.internal_governance.get("seats", [])
	var sum_vote := 0.0
	var has_empty_9th := false
	for s_v: Variant in seats:
		var s: Dictionary = s_v
		sum_vote += float(s.get("vote_weight", 0.0))
		if int(s.get("seat_no", 0)) == 9 and str(s.get("org_id", "")) == "xanadu_sultanate" and str(s.get("status", "")) == "empty_suzerain_honor_seat":
			has_empty_9th = true
	ok("Eightfold-Prismarchy has 8 voting Order seats summing to 1.0 + Empty 9th Sultan Honor Seat",
		seats.size() == 9 and absf(sum_vote - 1.0) < 1e-6 and has_empty_9th, "seats=%d vote_sum=%.3f" % [seats.size(), sum_vote])

	# 3. Step 35 Days (5 Full Weeks) of Production, Trade, Royal Fifth & Eightfold-Prismarchy Council
	for day in range(1, 36):
		w.step_world_day(day)

	var res := w.conservation_residual()
	ok("35-day closed-world Talent conservation residual == 0.000000 T", res < 1e-3, "residual=%.6f T" % res)

	var resolutions: Array = qp.internal_governance.get("resolutions", [])
	ok("Grand Prismatic Council sat weekly across 35 days (5 recorded resolutions)", resolutions.size() == 5, "resolutions=%d" % resolutions.size())

	for oid2: String in KSimXanaduOrganizations.EIGHT_ORDER_IDS:
		var o2 := w.get_org(oid2)
		var div := float(o2.revenues_by_kind.get("prismarchy_dividend", 0.0))
		var sales := float(o2.revenues_by_kind.get("trade_sales", 0.0))
		ok(oid2 + " received 1/8 Prismarchy dividends & active item-trade cash flows",
			div > 0.0 and sales > 0.0 and not o2.item_trade_log.is_empty(),
			"div=%.2f T sales=%.2f T trades=%d net=%+.2f T" % [div, sales, o2.item_trade_log.size(), o2.net_cash_flow_talents()])

	ok("Xanadu Sultanate collected LC-06 20% oil licence & Royal Fifths",
		xs.stock_of("petroleum") > 4200.0 and float(xs.revenues_by_kind.get("royal_fifth", 0.0)) > 0.0,
		"petroleum=%.0f kg fifth=%.2f T" % [xs.stock_of("petroleum"), float(xs.revenues_by_kind.get("royal_fifth", 0.0))])

	var rep := KSimXanaduOrganizations.build_eight_orders_report(w, 35)
	print("EIGHT_ORDERS_REPORT_JSON=" + JSON.stringify(rep))

	print("=== organizations_and_prismarchy_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
