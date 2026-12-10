extends SceneTree
## A raid of the sim becomes a drawn party, headless (godot/krator/raid_party.gd; settlements/marches/RIFT-WAR-PROPS-SCOPE.md
## 2.5 and 3.6):
##   <godot> --headless --path godot --script res://tests/raid_party_test.gd
## The record is core/region/52-region-raid.js's (core/region/tools/export-raid-demo.js -> res://data/sim/marches_raid_demo.json, and
## res://data/sim/tears_raid_demo.json, a raid the chase catches).
## Its loads go on their carriers within the beds (KratorItemCatalog.cargo_bed_kg) with no overflow, what is loaded is
## what was taken, the herd walks as fauna, the chase rides the Tempest's horses; the war activities resolve. Negatives:
## a load past its bed, and more pack beasts loaded than were driven, must fail.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var doc := KratorRaidParty.load_demo()
	var r: Dictionary = doc.get("raid", {}) as Dictionary
	ok("the raid record read: a raid on %s (%s) that took %s and drove %s" % [r.get("target"), r.get("band"), JSON.stringify(r.get("take")), JSON.stringify(r.get("driven"))],
		not r.is_empty() and not (r.get("take", {}) as Dictionary).is_empty() and not (r.get("driven", {}) as Dictionary).is_empty() and
		not ((r.get("carry", {}) as Dictionary).get("loads", []) as Array).is_empty())
	var cat := KratorItemCatalog.shared()
	var P := KratorRaidParty.plan(doc, cat)
	ok("every load fits its carrier's bed and strength: no overflow", (P["bad"] as Array).is_empty() and float(P["overflow_kg"]) == 0.0, "; ".join(P["bad"] as Array))
	var take_kg := 0.0
	for g: String in (r["take"] as Dictionary):
		take_kg += KratorRaidParty.load_kg(doc, g, float(r["take"][g]))
	ok("what is loaded is what was taken: %.1f kg on %s" % [float(P["carried_kg"]), JSON.stringify(P["carriers"])], absf(float(P["carried_kg"]) - take_kg) < 1e-3)
	# the sim's bed table (lz-tune carry.bedKg) is the props' own: no more than the bed takes
	var bk: Dictionary = doc.get("bed_kg", {}) as Dictionary
	var bed_bad: Array = []
	for cls: String in bk:
		var bed: Dictionary = KratorRaidParty.BACK_BED if cls == "back" else KratorRaidParty.PACK_BED
		for g: String in (bk[cls] as Dictionary):
			var cg := str(KratorRaidParty.SIM_TO_CARGO.get(g, g))
			var have := cat.cargo_bed_kg(cg, bed["bed"], 1, float(bed["height"]))
			if float(bk[cls][g]) > have + 1e-6:
				bed_bad.append("%s %s: the sim says %.1f kg, the bed takes %.1f" % [cls, g, float(bk[cls][g]), have])
	ok("the sim's bed table is within the cargo props' beds (%s)" % JSON.stringify(bk), not bk.is_empty() and bed_bad.is_empty(), "; ".join(bed_bad))
	var carry_room := float((r["carry"] as Dictionary)["room"])
	ok("the take within the party's room (%.0f of %.0f kg)" % [take_kg, carry_room], take_kg <= carry_room + 1e-6)
	# negatives
	var bad_doc: Dictionary = doc.duplicate(true)
	((bad_doc["raid"] as Dictionary)["carry"] as Dictionary)["loads"] = [["back", "grain", 60, 1]]
	(bad_doc["raid"] as Dictionary)["take"] = {"grain": 60}
	var PB := KratorRaidParty.plan(bad_doc, cat)
	ok("NEG 60 kg of grain on a warrior's back is an overflow", not (PB["bad"] as Array).is_empty() and float(PB["overflow_kg"]) > 0.0, "; ".join(PB["bad"] as Array))
	var bad2: Dictionary = doc.duplicate(true)
	((bad2["raid"] as Dictionary)["carry"] as Dictionary)["loads"] = [["yak", "grain", 70, 100000]]
	(bad2["raid"] as Dictionary)["take"] = {"grain": 7000000}
	ok("NEG more yaks loaded than were driven fails", not (KratorRaidParty.plan(bad2, cat)["bad"] as Array).is_empty())

	# drawn: the head of the column (no figures headless: the character pieces are not needed for the herd and its loads)
	var party := KratorRaidParty.new()
	root.add_child(party)
	var pts := PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0, 80), Vector3(20, 0, 160)])
	var st := party.build(doc, pts, PackedVector3Array(), {"max_beasts": 18, "max_riders": 6, "no_figures": true, "chase_start": -40.0})
	ok("the herd walks as fauna: %d beasts, %d of them laden" % [int(st["beasts"]), int(st["loaded_beasts"])], int(st["beasts"]) == 18 and int(st["loaded_beasts"]) > 0)
	var drawn_ok := true
	var why := ""
	for c: Node3D in party.cargo_nodes:
		var over := float(c.get_meta("cargo_overflow_kg", 0.0))
		var units := int(c.get_meta("cargo_units", 0))
		if over > 0.0 or units <= 0 or c.has_meta("cargo_error") or c.get_child_count() != units:
			drawn_ok = false
			why = "%s: %d units, %.1f kg over, %s" % [c.name, units, over, str(c.get_meta("cargo_error", ""))]
	ok("each pack drawn as real cargo: %d units, %.0f kg, nothing over its bed" % [int(st["cargo_units"]), float(st["cargo_kg"])], drawn_ok and not party.cargo_nodes.is_empty(), why)
	var on_back := true
	for c: Node3D in party.cargo_nodes:
		var b: Node3D = c.get_parent() as Node3D
		if b == null or c.position.y < 0.6:
			on_back = false
	ok("the loads ride on their beasts' backs", on_back)
	var ch: Variant = r.get("chase")
	ok("the chase: %d of the Violet Storm's %d riders' horses in the Tempest's tack" % [int(st["chase_horses"]), int((ch as Dictionary).get("riders", 0)) if ch is Dictionary else 0],
		ch is Dictionary and int(st["chase_horses"]) == 6)
	# the chase as the sim runs it (core/camp raidChase: the riders cut the column off on its road home): the Marches' villages
	# are 30 km from Tuatara and 200 from the Tempest, so that column is home first; the Tears' camp's raiders are caught
	var tdoc := KratorRaidParty.load_demo("res://data/sim/tears_raid_demo.json")
	var tr: Dictionary = tdoc.get("raid", {}) as Dictionary
	var tch: Dictionary = tr.get("chase", {}) as Dictionary if tr.get("chase") is Dictionary else {}
	var PT := KratorRaidParty.plan(tdoc, cat)
	var mch: Dictionary = ch as Dictionary if ch is Dictionary else {}
	var at_km := float(tch["atKm"]) if tch.get("atKm") != null else -1.0
	ok("the chase caught the Tears' raiders %.1f km along their road home (minute %d, home %d); the Marches' raid got home first (home %d)" % [at_km, int(tch.get("meet", -1)) if tch.get("meet") != null else -1, int(tch.get("home", -1)), int(mch.get("home", -1))],
		bool(tch.get("catch", false)) and tch.get("meet") != null and float(tch["meet"]) <= float(tch.get("home", 0)) and not bool(mch.get("catch", true)) and
		(PT["bad"] as Array).is_empty() and float(PT["overflow_kg"]) == 0.0, "; ".join(PT["bad"] as Array))
	var y0 := (party.column[0]["root"] as Node3D).position
	party.step(2.0)
	var y1 := (party.column[0]["root"] as Node3D).position
	ok("the column moves along its road", y1.distance_to(y0) > 1.0, "%s -> %s" % [y0, y1])
	party.queue_free()

	# the war activities (both twins identical; core/charactermodels/data/activities.json)
	var acts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/activities.json"))
	var missing: Array = []
	for k: String in ["DRILL", "GUARD", "PATROL", "SPAR", "ARCHERY", "SIGNAL", "RAID_DRIVE", "CHASE_RAID", "FIELD_TREAT", "BUTCHER_FALLEN", "MEND_ARMS", "SAP"]:
		var a := KChar.activity(acts, k, {"seed": 3})
		if not bool(a["mapped"]):
			missing.append(k)
	ok("the twelve war activities are mapped", missing.is_empty(), ", ".join(missing))
	var lz_sig := KChar.activity(acts, "SIGNAL", {"seed": 1, "people": "lizardmen"})
	ok("the Lizardmen never signal: no horn, mirror or banner in hand", lz_sig["prop"] == null, JSON.stringify(lz_sig))
	# BUTCHER_FALLEN is never in close-up: its entry says offstage (a host keeps it out of the near field) and its own
	# clips show no cutting. A people's binding may hold the tool (the Lizardmen's flaying cleaver, kits' lzw_ props): the
	# offstage flag is what keeps it off the screen's near field
	var bf := KChar.activity(acts, "BUTCHER_FALLEN", {"seed": 1})
	var blade := JSON.stringify(bf["prop"]).to_lower()
	ok("BUTCHER_FALLEN is marked offstage and its own entry holds no blade", not ("knife" in blade or "cleaver" in blade or "sword" in blade or "axe" in blade) and
		bool((acts["activities"]["BUTCHER_FALLEN"] as Dictionary).get("offstage", false)), JSON.stringify(bf))
	# the raid roles are the Lizardmen's own tiers (data/peoples.json): RAID_TIERS draws none that is not there
	var peoples: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/peoples.json"))
	var lz_tiers: Array = []
	for pv: Variant in (peoples["peoples"] as Array):
		if str((pv as Dictionary).get("id", "")) == "lizardmen":
			for tv: Variant in ((pv as Dictionary)["tiers"] as Array):
				lz_tiers.append(str((tv as Array)[0]))
	var no_tier: Array = []
	for tv: Variant in KratorRaidParty.RAID_TIERS:
		if not lz_tiers.has(str((tv as Array)[0])):
			no_tier.append(str((tv as Array)[0]))
	for role: String in ["raid_drover", "tunnel_sapper"]:
		if not lz_tiers.has(role):
			no_tier.append(role)
	var drv := KChar.activity(acts, "RAID_DRIVE", {"seed": 1, "people": "lizardmen", "role": "raid_drover"})
	ok("the raid drover and the tunnel sapper are Lizardmen tiers, and RAID_TIERS draws only Lizardmen tiers; the drover drives with the catch-pole",
		no_tier.is_empty() and JSON.stringify(drv["prop"]).contains("lzw_catch_pole"), ", ".join(no_tier) + " " + JSON.stringify(drv))
	var cr := KChar.activity(acts, "CHASE_RAID", {"seed": 1, "people": "xanadu", "role": "monk_violet_storm"})
	ok("CHASE_RAID for the Violet Storm: the dao and the recurve bow", JSON.stringify(cr["prop"]).contains("ord_violet_dao"), JSON.stringify(cr))
	KratorItemCatalog.clear_static_caches()
	print("raid_party_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
