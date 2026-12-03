extends SceneTree
## Bè-tõ-pò's heroes and the party, headless and without the scene (battered_port/bp_sim_layer.gd, bp_heroes.gd):
##   <godot> --headless --path godot --script res://tests/battered_port_party_test.gd
## The Ring's captain ("rigo") is a citizen with the hero's asks; told yes he is recruited (hero_recruited) and joins a
## party (krator/party/kparty.gd) of the player and him, which steps where it is sent; the turncoat ("kamal") at the
## vault's wharf offers his venture; released, the captain goes back to his day. The law over looting: robbing the Ring's
## own dead where the Ring sees it costs standing, the Censorate's dead do not. PASS or FAIL; any FAIL exits 1.

const BpSim := preload("res://battered_port/bp_sim_layer.gd")
const BpHeroes := preload("res://battered_port/bp_heroes.gd")
const KParty := preload("res://krator/party/kparty.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KratorSimCrowd := preload("res://krator/sim_crowd.gd")


class Host extends Node3D:
	func height_at(_x: float, _z: float) -> float:
		return 0.0


var fails := 0
var passes := 0
var recruited: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _on_recruited(ci: int) -> void:
	recruited.append(ci)


func _initialize() -> void:
	var host := Host.new()
	root.add_child(host)
	await process_frame   # nodes added in _initialize enter the tree on the first frame: KParty builds its order marker in _ready
	var sim: Node3D = BpSim.new()
	host.add_child(sim)
	sim.call("setup_simulation", null, null, 0.0, 10.0, null)
	sim.set("landings_enabled", false)
	sim.set("raid", {})
	sim.connect("hero_recruited", _on_recruited)
	var ci: int = int(sim.call("hero_index", "rigo"))
	ok("the Ring's captain is a citizen", ci >= 0 and ci < (sim.get("citizens") as Array).size(), str(ci))
	ok("the turncoat's index is Esper's (KAMAL_I)", int(sim.call("hero_index", "kamal")) == 100000)
	ok("the heroes' lines", (sim.call("hero_lines", "rigo") as Array).size() >= 2 and (sim.call("hero_lines", "kamal") as Array).size() >= 2)
	var presets: Array = BpHeroes.presets()
	ok("the heroes' presets sanitized (battered_isle, eternian)", presets.size() == 2 and str((presets[0] as Dictionary).get("culture", "")) == "battered_isle"
		and str((presets[1] as Dictionary).get("culture", "")) == "eternian", "%s, %s" % [str((presets[0] as Dictionary).get("culture", "")), str((presets[1] as Dictionary).get("culture", ""))])
	var acts: Array = sim.call("get_talk_actions", ci)
	ok("the captain asks for help", acts.size() >= 1 and str((acts[0] as Dictionary)["id"]) == "defend")
	var kacts: Array = sim.call("get_talk_actions", 100000)
	ok("the turncoat offers the passage", kacts.size() >= 1 and str((kacts[0] as Dictionary)["id"]) == "ride")
	var said: Dictionary = sim.call("do_talk_action", ci, "defend")
	ok("told yes, he is recruited", recruited == [ci] and bool(((sim.get("citizens") as Array)[ci] as Dictionary).get("in_party", false)), str(said.get("line", "")))
	ok("... and asks no more", (sim.call("get_talk_actions", ci) as Array).is_empty())
	# the party: the player and the captain, sent across the quay
	var pieces: bool = KratorSimCrowd.has_character_pieces()
	if not pieces:
		print("SKIP  the party's figures: no character pieces in this checkout (python3 godot/tools/link_pieces.py --from <another checkout>)")
	else:
		var heroes: Node3D = BpHeroes.new()
		host.add_child(heroes)
		heroes.call("setup", host, sim, null)
		ok("the heroes stand at their posts", (heroes.get("members") as Dictionary).has("rigo") and (heroes.get("members") as Dictionary).has("kamal"))
		var party: Node3D = KParty.new()
		party.set_meta("stepped_by_host", true)
		party.set("ground_y", Callable(host, "height_at"))
		host.add_child(party)
		var me: Node3D = party.call("add_member", PlayerAvatar.sanitize_preset(presets[0]), Vector3(0.0, 0.0, -130.0), 0.0)
		var m: Node3D = heroes.call("join", "rigo", party)
		ok("a party of two, the captain in it", m != null and (party.get("members") as Array).size() == 2)
		# (a figure needs its garment pieces and the body's clip packs: where they are missing or LFS pointers the
		# member has no skeleton, and stepping it proves nothing)
		var fig: Variant = m.get("fig") if m != null else null
		var clips_ok: bool = FileAccess.get_file_as_bytes("res://data/characters/mpfb_male/clip-packs/bowl.glb").size() > 1024
		if fig == null or (fig as Object).get("skeleton") == null or not clips_ok:
			print("SKIP  the party's steps: the captain's figure did not build (garment pieces for %s, or the clip packs, missing here: python3 godot/tools/link_pieces.py --from <another checkout>; bowl.glb %s)"
				% [str((presets[0] as Dictionary).get("tier", "")), "ok" if clips_ok else "an LFS pointer"])
			heroes.call("release", party)
			ok("released, he goes back to his day", not bool(((sim.get("citizens") as Array)[ci] as Dictionary).get("in_party", false)))
			pieces = true
			_rest(sim, ci)
			return
		var lead0: Vector3 = (party.get("members") as Array)[1].call("feet")
		party.call("order_move", Vector3(-60.0, 0.0, -130.0), party.get("members"))
		for k in range(90):
			party.call("step", 1.0 / 30.0)
			heroes.call("frame", 1.0 / 30.0)
		var lead1: Vector3 = (party.get("members") as Array)[1].call("feet")
		ok("the party steps where it is sent", lead0.distance_to(lead1) > 1.0, "%.1f m" % lead0.distance_to(lead1))
		heroes.call("release", party)
		ok("released, he goes back to his day", not bool(((sim.get("citizens") as Array)[ci] as Dictionary).get("in_party", false)) and (party.get("members") as Array).size() == 1)
		if me == null:
			ok("the player's member made", false)
	if pieces == false:
		sim.call("hero_released", "rigo")
		ok("released (sim side), he goes back to his day", not bool(((sim.get("citizens") as Array)[ci] as Dictionary).get("in_party", false)))
	_rest(sim, ci)


func _rest(sim: Node3D, _ci: int) -> void:
	var kres: Dictionary = sim.call("do_talk_action", 100000, "ride")
	ok("the turncoat recruited on a yes", recruited.size() == 2 and int(recruited[1]) == 100000, str(kres.get("line", "")))
	# the law over looting
	sim.call("step_minutes", 120.0)
	var at := Vector2.ZERO
	var found := false
	for c_v: Variant in (sim.get("citizens") as Array):
		var c: Dictionary = c_v
		var cp: Dictionary = sim.call("citizen_pos", c)
		if bool(cp["outdoor"]) and str(c["act"]) != "SLEEP" and (sim.call("_law_witnesses", cp["pos"]) as Array).size() >= 2:
			at = cp["pos"]
			found = true
			break
	ok("a crowded spot for it", found)
	var r1: Dictionary = sim.call("player_loot_body", "x.enemy.1", at, "enemy")
	ok("the Censorate's dead are nobody's here", bool(r1["ok"]) and not bool(r1["seen"]) and float(r1["standing"]) == 0.0, str(r1["line"]))
	var r2: Dictionary = sim.call("player_loot_body", "x.friend.1", at, "friend")
	ok("robbing the Ring's dead where it sees costs standing", bool(r2["seen"]) and float(r2["standing"]) < 0.0, "%s (%.0f)" % [str(r2["line"]), float(r2["standing"])])
	var L: Dictionary = sim.call("get_ledger_report")
	ok("the books close", bool(L["ok"]))
	print("battered_port_party_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
