extends SceneTree
## Headless unit test for KQuestFlags (godot/krator/quest/kquest_flags.gd + core/quest/role_flags.json + roles/*.json).
##   <godot> --headless --path godot --script res://tests/quest_flags_test.gd

const KQuestFlagsScript := preload("res://krator/quest/kquest_flags.gd")

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _init() -> void:
	var qf: RefCounted = KQuestFlagsScript.new()
	ok("registry_loaded", (qf.get("registry") as Dictionary).size() >= 15, "n=%d" % (qf.get("registry") as Dictionary).size())

	var n_gb := int(qf.call("load_site", "gardans-brait-megalith"))
	var n_mb := int(qf.call("load_site", "maiti-phauntan-bathhouse"))
	var n_gm := int(qf.call("load_site", "gihon-forbidden-mint"))
	ok("site_gates_loaded", n_gb == 3 and n_mb == 2 and n_gm == 3, "gb=%d mb=%d gm=%d" % [n_gb, n_mb, n_gm])

	# NEGATIVE: default stranger state (flags = {}) MUST trigger ZERO role gates and return generic fallbacks!
	ok("default_zero_active_flags", (qf.call("active_flags") as Array).is_empty())
	ok("default_gardans_generic", not bool(qf.call("can_trigger", "gardans.station_ephemeris_gloss"))
		and str(qf.call("resolve_dialogue_key", "gardans.station_ephemeris_gloss")) == "keeper_generic_traveler")
	ok("default_maiti_generic", not bool(qf.call("can_trigger", "maiti.aristocratic_retreat_pass"))
		and str(qf.call("resolve_dialogue_key", "maiti.aristocratic_retreat_pass")) == "steward_generic_bather")
	ok("default_gihon_generic", not bool(qf.call("can_trigger", "gihon.heir_private_audience"))
		and str(qf.call("resolve_dialogue_key", "gihon.heir_private_audience")) == "chamberlain_generic_traveler")

	# POSITIVE: origin flag unlocks cross-site aristocratic/noble gates
	ok("grant_origin_noble", bool(qf.call("grant_origin", "origin.xanadu_noble")))
	ok("noble_unlocks_maiti_and_gihon_and_gardans",
		bool(qf.call("can_trigger", "maiti.aristocratic_retreat_pass"))
		and bool(qf.call("can_trigger", "gihon.heir_private_audience"))
		and bool(qf.call("can_trigger", "gardans.villa_coded_letter")))
	ok("noble_dialogue_key", str(qf.call("resolve_dialogue_key", "gihon.heir_private_audience")) == "chamberlain_audience_grant")

	# NEGATIVE: forbids flag overrides active origin cleanly
	qf.call("grant_event", "event.gihon_mint_fugitive")
	ok("fugitive_forbids_audience", not bool(qf.call("can_trigger", "gihon.heir_private_audience"))
		and str(qf.call("resolve_dialogue_key", "gihon.heir_private_audience")) == "chamberlain_generic_traveler")
	qf.call("revoke_event", "event.gihon_mint_fugitive")
	ok("revoking_fugitive_restores_audience", bool(qf.call("can_trigger", "gihon.heir_private_audience")))

	# CLI opt-in test on fresh instance
	var qf2: RefCounted = KQuestFlagsScript.new()
	qf2.call("load_site", "gardans-brait-megalith")
	qf2.call("apply_cli_args", PackedStringArray(["--role-flag=quest.gardans_station_watcher"]))
	ok("cli_opt_in_unlocks_gardans_watcher", bool(qf2.call("can_trigger", "gardans.station_ephemeris_gloss"))
		and str(qf2.call("resolve_dialogue_key", "gardans.station_ephemeris_gloss")) == "keeper_ephemeris_watcher")

	# Save/load roundtrip
	var saved: Dictionary = qf.call("to_dict")
	var qf3: RefCounted = KQuestFlagsScript.new()
	qf3.call("load_site", "gihon-forbidden-mint")
	qf3.call("from_dict", saved)
	ok("save_load_roundtrip", bool(qf3.call("has_flag", "origin.xanadu_noble"))
		and bool(qf3.call("can_trigger", "gihon.heir_private_audience")))

	print("QUEST FLAGS TEST: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
