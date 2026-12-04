extends SceneTree
## The Sim master's parameter table in Godot (core/simulation/params/README.md): KParams reads the synced params.json,
## an unknown id is an error, and KCombatNeeds (the worked example) builds every table from it. Its 120-case digest (four
## activities x five temperatures x three labours x a fire, 30 hours each, from one set of meters) is the one the
## constants gave before the move (2026-12-03): change it only on purpose, when the table is tuned, and say so.
##   <godot> --headless --path godot --script res://tests/params_test.gd
const KParams := preload("res://krator/sim/kparams.gd")
const DIGEST := "dc29ff39f69e7253"

var passed := 0
var failed := 0


func ok(name: String, cond: bool, detail: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", name)
	else:
		failed += 1
		print("FAIL  ", name, "  ", detail)


static func digest() -> String:
	var rows := PackedStringArray()
	for act in ["ROAD", "IDLE", "SLEEP", "REST"]:
		for temp in [-20.0, 0.0, 10.0, 16.0, 30.0]:
			for labour in [0.0, 0.5, 1.0]:
				for fire in [false, true]:
					var st := KCombatStats.new()
					st.needs = {"eat": 80.0, "drink": 70.0, "sleep": 50.0, "warmth": 40.0}
					var r: Dictionary = KCombatNeeds.advance(st, 30.0, {"act": act, "labour": labour, "temp_c": temp, "insul": 0.3, "fire": fire})
					var h := KCombatNeeds.happiness(st)
					rows.append(var_to_str([st.needs, st.limbs, r, h, KCombatNeeds.band(h), KCombatNeeds.need_k(st), KCombatNeeds.morale_shift(st), KCombatNeeds.describe(st)]))
	return "\n".join(rows).sha256_text().substr(0, 16)


func _init() -> void:
	ok("the table loads", KParams.has("needs.rate"))
	ok("an unknown id is not a silent default", not KParams.has("needs.rates"))
	var rate: Dictionary = KParams.value("needs.rate")
	rate["eat"] = 99.0
	ok("a value is a copy: changing it changes nothing", float((KParams.value("needs.rate") as Dictionary)["eat"]) == 4.0)
	ok("KCombatNeeds reads its rates from the table", var_to_str(KCombatNeeds.RATE) == var_to_str(KParams.value("needs.rate")))
	ok("its bands are the table's SIM.needs bands", KCombatNeeds.BANDS.size() == (KParams.value("needs.bands") as Array).size() and String(KCombatNeeds.BANDS[0][1]) == "content")
	var d := digest()
	ok("the needs give the digest the constants gave (byte-neutral move)", d == DIGEST, "got " + d)
	# negative: a drifted rate moves the digest (the check measures something)
	var keep: Dictionary = KCombatNeeds.RATE.duplicate()
	KCombatNeeds.RATE["drink"] = 5.5
	var drifted := digest()
	KCombatNeeds.RATE = keep
	ok("negative: a drifted rate is caught", drifted != DIGEST and digest() == DIGEST, "drifted " + drifted)
	print("params_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
