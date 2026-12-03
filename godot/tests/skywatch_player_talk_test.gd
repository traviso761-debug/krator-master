extends SceneTree
## The player's hand on Skywatch's temper, through talk: stirring up, speaking for the Priory, asking its hands to
## look away, and the Priory's denial. Headless:
##   godot --headless --path godot --script res://tests/skywatch_player_talk_test.gd
const KUnrest := preload("res://krator/unrest.gd")
const KNews := preload("res://krator/news.gd")
var sw: Node3D = null
var f := 0
var done := false
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _has(acts: Array, id: String) -> bool:
	for a: Dictionary in acts:
		if str(a["id"]) == id:
			return true
	return false


func _knowers(news: KNews, n: int, id: String) -> int:
	var k := 0
	for ci in range(n):
		if news.knows("c:%d" % ci, id):
			k += 1
	return k


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	if f > 6:
		print("FAIL  the test ran twice (a script error?)")
		quit(1)
		return true
	done = true
	var sim: Node3D = sw.get("sim_layer")
	var cits: Array = sim.get("citizens")
	var n_cit := cits.size()
	sim.call("jump_to_clock", 45.0, 10.0)
	for i in range(5):
		sim.call("step_minutes", 15.0)
	var u: KUnrest = sim.get("unrest")
	var news: KNews = sim.get("news")
	ok("the town's temper and its news are running", u != null and news != null)

	# who is who: one made cold to the player first (it ripples to their kin and friends), then the rest by their regard after it
	var hands: Array = []
	var cold := -1
	for ci in range(3, n_cit):
		var role0 := str(cits[ci]["role"])
		if role0.contains("Guard") or role0.contains("Sentinel") or role0.contains("Steward") or role0.contains("Warden"):
			hands.append(ci)
		elif cold < 0:
			cold = ci
	sim.call("modify_citizen_disposition", cold, -40.0, "test")
	var plain := -1
	var listeners: Array = []
	for ci in range(3, n_cit):
		if ci == cold or hands.has(ci) or float(cits[ci].get("disposition", 50.0)) < 55.0:
			continue
		if plain < 0:
			plain = ci
		else:
			listeners.append(ci)
	var acts_plain: Array = sim.call("get_talk_actions", plain)
	var acts_hand: Array = sim.call("get_talk_actions", int(hands[0]))
	ok("in talk with a citizen the player can stir them up; with one of the Priory's hands (%d of them) also ask them to look away; speaking for the Priory waits for a grievance" % hands.size(),
		_has(acts_plain, "stir") and not _has(acts_plain, "favour") and not _has(acts_plain, "calm") and _has(acts_hand, "favour") and hands.size() >= 6)

	# stirring up
	var d_cold := float(cits[cold]["disposition"])
	var r_cold: Dictionary = sim.call("do_talk_action", cold, "stir")
	ok("one who thinks little of the player will have none of it, and thinks the less: \"%s\"" % str(r_cold["line"]).left(70), not bool(r_cold["ok"]) and float(cits[cold]["disposition"]) < d_cold and not u.presses.has("player:stir"))
	var r1: Dictionary = sim.call("do_talk_action", plain, "stir")
	var sid := "p:player_stir:0"
	ok("one who will listen takes it up: \"%s\"" % str(r1["line"]).left(80), bool(r1["ok"]) and news.items.has(sid) and news.knows("c:%d" % plain, sid) and str((news.what("c:%d" % plain)[sid] as Dictionary)["from"]) == "player")
	ok("it is a piece of news about the player: \"%s\"" % str((news.items[sid] as Dictionary)["text"]), str((news.items[sid] as Dictionary)["about"]) == "player" and str((news.items[sid] as Dictionary)["source"]) == "local")
	var r1b: Dictionary = sim.call("do_talk_action", plain, "stir")
	ok("told twice, they had it already", str(r1b["line"]).contains("already"))
	for k in range(24):
		sim.call("do_talk_action", int(listeners[k]), "stir")
	var told := _knowers(news, n_cit, sid)
	var rate0 := float((u.presses.get("player:stir", {}) as Dictionary).get("per_day", 0.0))
	for i in range(16):                         # four hours of the town's own talk
		sim.call("step_minutes", 15.0)
	var spread := _knowers(news, n_cit, sid)
	var rate1 := float((u.presses.get("player:stir", {}) as Dictionary).get("per_day", 0.0))
	ok("told to %d, it goes on from mouth to mouth without the player: %d have it four hours on, and the player's push on the temper grows with it (%.3f a day, then %.3f)" % [told, spread, rate0, rate1],
		told >= 20 and spread > told and rate1 > rate0 and rate0 > 0.0 and u.player > 0.0 and str((u.presses["player:stir"] as Dictionary)["source"]) == "player")

	# the Priory denies it once it is said widely
	var k2 := 24
	while _knowers(news, n_cit, sid) < int(ceilf(0.12 * float(n_cit))) + 2 and k2 < listeners.size():
		sim.call("do_talk_action", int(listeners[k2]), "stir")
		k2 += 1
	var m: Dictionary = sim.get("metrics")
	var did := "l:denial:" + sid
	var left := _knowers(news, n_cit, sid)
	var read := _knowers(news, n_cit, did)
	var p_before := float((u.presses.get("player:stir", {}) as Dictionary).get("per_day", 0.0))
	for i2 in range(8):
		sim.call("step_minutes", 15.0)
	var read2 := _knowers(news, n_cit, did)
	var p_after := float((u.presses.get("player:stir", {}) as Dictionary).get("per_day", 0.0))
	ok("said to an eighth of the town, the Priory posts its denial at the forecourt (%d denial); it goes round (%d have read it, then %d), and the stranger's word presses the less for it (%.3f a day, then %.3f), though %d still hold it" % [int(m.get("player_denials", 0)), read, read2, p_before, p_after, left],
		int(m.get("player_denials", 0)) == 1 and news.knows("notice:sw_forecourt_plaza", did) and read2 > read and left > 0)
	var again := -1
	for ci2: Variant in listeners:
		if news.knows("c:%d" % int(ci2), did) and not news.knows("c:%d" % int(ci2), sid):
			again = int(ci2)
			break
	var r_again: Dictionary = sim.call("do_talk_action", again, "stir") if again >= 0 else {"ok": false}
	ok("one who has read the denial will still take up the stranger's word", again >= 0 and bool(r_again["ok"]) and news.knows("c:%d" % again, sid))

	# asking the Priory's hands to look away
	var warm: Array = []
	for hi in range(4):
		sim.call("modify_citizen_disposition", int(hands[hi]), 40.0, "test")
		warm.append(int(hands[hi]))
	sim.call("modify_citizen_disposition", int(hands[4]), -30.0, "test")
	var r_no: Dictionary = sim.call("do_talk_action", int(hands[4]), "favour")
	var d_before := float(cits[int(warm[0])]["disposition"])
	var r_yes: Dictionary = sim.call("do_talk_action", int(warm[0]), "favour")
	var r_twice: Dictionary = sim.call("do_talk_action", int(warm[0]), "favour")
	sim.call("do_talk_action", int(warm[1]), "favour")
	sim.call("do_talk_action", int(warm[2]), "favour")
	ok("a hand of the Priory who thinks well of the player looks away for two days (it spends regard: %.0f to %.0f), is not asked twice, and one who does not refuses" % [d_before, float(cits[int(warm[0])]["disposition"])],
		bool(r_yes["ok"]) and float(cits[int(warm[0])]["disposition"]) < d_before and str(r_twice["line"]).contains("twice") and not bool(r_no["ok"]))
	ok("three of them looking away take %d %% of the Priory's push back" % int(roundf(u.hindered * 100.0)), absf(u.hindered - 0.36) < 1e-4)
	var t0 := float(sim.get("sim_minute"))
	sim.set("sim_minute", t0 + 2.1 * 1440.0)
	sim.call("_unrest_player_from_talk", int(floorf((t0 + 2.1 * 1440.0) / 60.0)))
	var after_two := u.hindered
	sim.set("sim_minute", t0)
	ok("and two days on they have eyes again", after_two == 0.0)

	# with a grievance standing: the player's talk takes it past strike, or steadies it
	u.crisis_wait_days = 99.0
	u.lift("player:stir")                 # (what the stirring above did is set aside: the world's grievance alone first)
	u.player = 0.0
	u.press("test:rice", 6.0, "no rice to be had", "relief", "world", "skywatch")
	var t := t0
	for h in range(30):
		t += 60.0
		u.step(60.0, t)
	sim.set("_unrest_stage_i", u.stage_index())
	var world_top := u.stage()
	var acts2: Array = sim.call("get_talk_actions", plain)
	var r_calm_no: Dictionary = sim.call("do_talk_action", cold, "calm")
	var g_before := u.goodwill
	var calmed := 0
	for k3 in range(60):
		var rc: Dictionary = sim.call("do_talk_action", int(listeners[k3]), "calm")
		calmed += 1 if bool(rc["ok"]) else 0
	sim.set("sim_minute", t)
	sim.call("_tick_unrest", 1.0, int(floorf(t / 60.0)))
	ok("with a grievance standing the player can speak for the Priory to one who trusts them (%d of 60 did; one who does not: \"%s\"), and the Priory's hand is the steadier for it (goodwill %.3f to %.3f)" % [calmed, str(r_calm_no["line"]).left(48), g_before, u.goodwill],
		_has(acts2, "calm") and not bool(r_calm_no["ok"]) and calmed >= 30 and u.goodwill > g_before + 0.02)
	for k4 in range(k2, mini(listeners.size(), k2 + 120)):
		sim.call("do_talk_action", int(listeners[k4]), "stir")
	for h2 in range(36):
		t += 60.0
		sim.set("sim_minute", t)
		sim.call("_tick_unrest", 1.0, int(floorf(t / 60.0)))
		u.press("test:rice", 6.0, "no rice to be had", "relief", "world", "skywatch")
	ok("the world's grievance alone held it at %s; with the player's talk gone round it is %s (the player's part %.2f)" % [world_top, u.stage(), u.player], world_top == "strike" and u.stage() == "treason" and u.player > 0.02)

	# the player's name goes out with the caravans
	var cv: Dictionary = (sim.get("caravans") as Array)[1]
	news.learn("cv:" + str(cv["id"]), sid, t)
	news.carry_out("cv:" + str(cv["id"]), "roketstad", t + 6.0 * 1440.0)
	ok("and what the player said goes home with a caravan: at Roketstad, six days on, the stranger's name is the worse for it (%.3f)" % news.standing_abroad("roketstad", "player", t + 6.1 * 1440.0),
		news.standing_abroad("roketstad", "player", t + 5.9 * 1440.0) == 0.0 and news.standing_abroad("roketstad", "player", t + 6.1 * 1440.0) < -0.02)

	# the talk window offers them
	var talk: Node = sw.get("_npc_talk")
	if talk == null:
		print("SKIP  no talk window in this host")
	else:
		talk.set("_open_npc", {"sim_citizen_idx": int(warm[3]), "talk_lines": ["."]})
		talk.call("_refresh_host_actions")
		var btns: Array = talk.get("_host_btns")
		var labels: Array = []
		for b: Variant in btns:
			if (b as Button).visible:
				labels.append((b as Button).text)
		talk.call("_on_host_action_pressed", labels.find("Ask them to look away"))
		var said := str((talk.get("_say_lbl") as Label).text)
		talk.call("_on_share_chai_pressed")
		var chai := str((talk.get("_say_lbl") as Label).text)
		talk.set("_open_npc", {})
		ok("the talk window offers them as buttons (%s), shows what is said back (\"%s\"), and sharing chai answers too" % [str(labels), said.left(60)],
			labels.has("Stir up") and labels.has("Speak for the Priory") and labels.has("Ask them to look away") and said.contains("Two days") and chai.contains("chai"))

	var led: Dictionary = sim.call("get_ledger_report")
	ok("and none of it touches the books", bool(led.get("ok", false)))

	print("skywatch_player_talk_test: %d passed, %d failed" % [passed, failed])
	sw.queue_free()
	quit(1 if failed > 0 else 0)
	return true
