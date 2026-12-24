extends SceneTree
## The arena's eight cards (arena/arena_plan.gd CARDS) come out near its own odds, fought to an end in its pit, headless:
##   <godot> --headless --path godot --script res://tests/arena/arena_cards_test.gd
##   ... '--' --bouts=200 --from=1001 --cards=hunt,swarm --fps=20     so many bouts of these cards from that one on, at that rate, and no more
## The odds are the plan's (`KArenaPlan.odds`, Voth's roll). A bout is the scene's own of that number (thunderdome_arena.gd), blow for blow: its
## set and its marks, everyone dressed and armed as he comes out there (`dress`; as data, so the garments themselves need not be here: an outfit
## is armour in a fight) and called out on the same terms (`call_out`). Half of a card's 24 are fought at 60 steps a second and half at 20 (a
## full house). So few can only show that a card is not far off: its band is 2.6 standard deviations either way, and a change to how anyone
## fights rolls every bout anew, so a card just past its band may be chance. To set a number by, fight it some hundreds of times (the second
## line). Then the terms: a bout has dice of its own, the gates take turns at being called out first, the condemned man's hands are empty, a man
## of either gate whose heart fails him before men runs to the wall and gives up there, and before beasts he stands again; and beasts lose
## heart by the gate, in a match of the player's own as well, which may have them by either gate or by both. Last, the scene is
## run to the gong of two cards and everyone in its pit held against the test's: odds measured on some other fight are worth nothing. And two of
## its bouts are won by one who is bleeding to death: he is to walk out on his own feet all the same, before anyone comes in by the gates, and
## who he beat to lie until his attendants come. On a third the arena calls time, and all of them are to stop and walk out. And one bout is
## watched from its set coming in to the floor struck after it: whoever and whatever passes a gate is to find its bars drawn up.
## Needs the man's pieces (data/characters/pieces/mpfb_male) and the gate's rig. PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const Arena := preload("res://thunderdome_arena.gd")
const BOUTS := 24
const WIDE := 2.6
const OPEN := 2                  # so many of them may still be going when the arena calls time
const DOWN_M := 0.12             # a gate's bars are down when their points are no higher than this over the ground

var plan := KArenaPlan.new()
var spawner := KratorCaravanSpawner.new()
var pool := {}                   # figures of each kind that no bout has now
var far := 0.0                   # the furthest from the middle that anyone has stood
var bad := 0
var ended := 0                   # how many of the parts below ran to their end (a script error stops one, and says nothing)


func ok(name: String, good: bool, detail: String) -> void:
	bad += int(not good)
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", name, detail])


## a figure nobody poses: a fight reads what it holds, not how it stands
class Unposed extends KCharFigure:
	func _process(_dt: float) -> void:
		pass


## the scene itself, with nobody in its stands and its people as data (`dressed`)
class Show extends "res://thunderdome_arena.gd":
	var dressed: Callable

	func _build_crowd() -> void:
		pass

	func _gladiator(kind: String, at: Vector3, seed_v: int) -> Node3D:
		var holder := Node3D.new()
		add_child(holder)
		holder.position = at
		var fig: KCharFigure = dressed.call(kind, seed_v)
		holder.add_child(fig)
		var man := KFightBody.new().take(holder, fig, "%s %d" % [kind, seed_v], Callable(self, "_ground"))
		add_child(man)
		return man


func flat0(_x: float, _z: float) -> float:
	return 0.0


func card_of(key: String) -> Dictionary:
	return KArenaPlan.CARDS.filter(func(c: Dictionary) -> bool: return c["key"] == key)[0]


func figure(kind: String) -> Node3D:
	return dressed(kind, 7001) if (pool.get(kind, []) as Array).is_empty() else (pool[kind] as Array).pop_back()


func dressed(kind: String, seed_v: int) -> Node3D:
	var fig := Unposed.new()
	fig.load_body("res://data/characters", "mpfb_male")
	fig.apply(KChar.blank(fig.kit))
	fig.record = Arena.dress(kind, seed_v, fig.kit)
	if fig.record.get("hold") is Dictionary:
		fig.held.merge(fig.record["hold"], true)
	fig.set_meta("kind", kind)
	return fig


## bout `n` of a card about to begin, its fighters at their marks in the pit, facing each other, and called out
func set_down(card: Dictionary, n: int) -> Node:
	var c := PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
	plan.edge = KArenaPlan.edge_of(plan.stage_spots(String(card["stage"]), n - 1))      # (a set goes up when the bout before it is over)
	var who: Array = []
	for side: Array in [["a", "party", -1.0], ["b", "foe", 1.0]]:
		var kinds: Array = card[side[0]]
		var mouth: Vector3 = plan.gate_road("W" if side[0] == "a" else "E")[-1]
		for i in kinds.size():
			var kind := String(kinds[i])
			var at := Vector3(side[2] * (3.2 + 0.4 * float(i % 2)), 0.0, (float(i) - float(kinds.size() - 1) * 0.5) * 2.2)
			var yaw := atan2(at.x - mouth.x, at.z - mouth.z)                # as he walked in
			var drawn: Dictionary = KArenaPlan.KINDS[kind]
			var node: Node3D = null
			if drawn.has("fauna"):
				var beast := KCombatCreature.fauna(spawner, String(drawn["fauna"]), flat0)
				beast.who = "%s %d" % [kind, i + 1]
				c.add_child(beast)
				beast.position = at
				beast.yaw = yaw
				node = beast
			else:
				var holder := Node3D.new()
				c.add_child(holder)
				holder.position = at
				holder.rotation.y = yaw
				var fig := figure(kind)
				holder.add_child(fig)
				node = KFightBody.new().take(holder, fig, "%s %d" % [kind, 7000 + n * 13 + i * 3 + (0 if side[0] == "a" else 50)], flat0)
				c.add_child(node)
			who.append({"node": node, "side": side[1], "kind": kind, "creature": drawn.has("fauna")})
	Arena.call_out(c, who, n, plan.show_seed)
	c.fence = func(at: Vector3, m: Node3D) -> Vector3: return plan.hold(at, Arena.half_of(m))
	return c


## a bout done with, its figures kept for the next
func clear(c: Node) -> void:
	for h: Node in c.get_children():
		for fig: Node in h.get_children():
			if fig is Unposed:
				h.remove_child(fig)
				(pool.get_or_add(fig.get_meta("kind"), []) as Array).append(fig)
	c.free()


func step(c: Node, dt: float) -> void:
	c.call("step", dt)
	for f: Dictionary in c.get("fighters"):
		var at := (f["member"] as Node3D).position
		far = maxf(far, Vector2(at.x, at.z).length())


## "party" if the bout's first side won it, "foe" if its second did, "" if the arena called time
func bout(card: Dictionary, n: int, fps: float) -> String:
	var c := set_down(card, n)
	var won := [""]
	c.connect("fight_over", func(w: String) -> void: won[0] = w)
	var t := 0.0
	while won[0] == "" and t < KArenaPlan.FIGHT_MAX_S:
		step(c, 1.0 / fps)
		t += 1.0 / fps
	clear(c)
	return won[0]


func fight(card: Dictionary, from: int, bouts: int, fps: float) -> void:
	var p := KArenaPlan.odds(card)
	var off := WIDE * sqrt(p * (1.0 - p) * bouts)
	var least := maxi(0, ceili(p * bouts - off))
	var most := mini(bouts, floori(p * bouts + off))
	var won := {"party": 0, "foe": 0, "": 0}
	for n in range(from, from + bouts):
		won[bout(card, n, fps if fps > 0.0 else (60.0 if n % 4 < 2 else 20.0))] += 1
	ok("%s: the W gate wins %d to %d bouts of %d" % [card["note"], least, most, bouts], won["party"] >= least and won["party"] <= most,
		"%d, or %d in 100; by the odds %d" % [won["party"], roundi(100.0 * won["party"] / bouts), roundi(100.0 * p)])
	var open := maxi(OPEN, bouts * OPEN / BOUTS)
	ok("... and they are fought to an end, all but %d at the most" % open, won[""] <= open, "%d not over in %.0f s" % [won[""], KArenaPlan.FIGHT_MAX_S])
	ended += 1


## the first of a side: his heart fails him. How far from the middle he got before he gave up or stood again, which of the two, and when
func breaks(card: Dictionary, side: String) -> Array:
	var c := set_down(card, 2)
	var f: Dictionary = (c.get("fighters") as Array).filter(func(o: Dictionary) -> bool: return o["side"] == side)[0]
	var st := f["stats"] as KCombatStats
	KCombatMorale.shift(st, -100.0)
	var t := 0.0
	var ran := 0.0
	var stood := 0
	while (c.get("fighters") as Array).has(f) and stood < 5 and t < 20.0:
		step(c, 0.05)
		t += 0.05
		ran = maxf(ran, Vector2((f["member"] as Node3D).position.x, (f["member"] as Node3D).position.z).length())
		stood = 0 if st.routed else stood + 1
	var end := "stood again" if stood == 5 else ("ran on" if (c.get("fighters") as Array).has(f) else "gave up")
	clear(c)
	return [ran > KArenaPlan.PIT_R - 1.2, end, "%s %.1f m from the middle after %.1f s" % [end, ran, t]]


func terms() -> void:
	var duel := card_of("duel")
	var seen: Array = []
	for n: int in [2, 1, 2]:
		var c := set_down(duel, n)
		seen.append([(c.get("director") as KCombatDirector).rng.seed, (c.get("fighters") as Array)[0]["side"]])
		clear(c)
	ok("a bout has dice of its own, and the same ones each time it is fought", seen[0][0] != seen[1][0] and seen[0][0] == seen[2][0], str(seen))
	ok("the gates take turns at being called out first", seen[0][1] == "party" and seen[1][1] == "foe", "%s, then %s" % [seen[0][1], seen[1][1]])
	var man := figure("unarmed") as KCharFigure
	var bare := range(100).filter(func(n: int) -> bool: return Arena.dress("unarmed", 7000 + n * 13, man.kit).get("hold") == null).size()
	(pool.get_or_add("unarmed", []) as Array).append(man)
	ok("the condemned man has nothing in his hands, whoever he is", bare == 100, "%d of 100" % bare)
	for side: String in ["party", "foe"]:
		var b := breaks(duel, side)
		ok("a man of the %s gate who breaks before a man runs to the wall, and there gives up" % ("W" if side == "party" else "E"),
			b[0] and b[1] == "gave up", b[2])
	var s := breaks(card_of("shell"), "party")
	ok("one who breaks before a beast runs to the wall, and there stands again", s[0] and s[1] == "stood again", s[2])
	var h := set_down(card_of("swarm"), 2)
	var three: Array = h.get("fighters")
	for i in 3:
		(three[i]["member"] as Node3D).position = [Vector3(10.2, 0.0, 0.0), Vector3(7.1, 0.0, 2.0), Vector3(6.5, 0.0, -1.2)][i]
	var hemmed := three[0]["stats"] as KCombatStats
	KCombatMorale.shift(hemmed, -100.0)
	var ht := 0.0
	while hemmed.routed and ht < 20.0:
		step(h, 0.05)
		ht += 0.05
	ok("one hemmed in at the wall by two beasts stands again as well", not hemmed.routed and not (three[0]["ai"] as KCombatAI).out, "after %.1f s" % ht)
	clear(h)
	var pair := set_down(card_of("three_two"), 2)
	var foes: Array = (pair.get("fighters") as Array).filter(func(o: Dictionary) -> bool: return o["side"] == "foe")
	(foes[1]["stats"] as KCombatStats).pain = 2.0 * KCombatStats.KO_PAIN
	for i in 10:
		step(pair, 0.05)
	var champion := foes[0]["stats"] as KCombatStats
	ok("the champion fights on when the unarmed man beside him falls", (foes[1]["ai"] as KCombatAI).out and not champion.routed,
		"heart %.0f" % champion.morale)
	clear(pair)
	# a match of the player's own may have beasts by the W gate, by both, or beside a man
	var w := breaks(KArenaPlan.own_card(["tiger"], ["armed"]), "foe")
	ok("a man of the E gate who breaks before a beast of the W gate's stands again too", w[0] and w[1] == "stood again", w[2])
	var pack := heartless(["tiger", "lizard"], ["beetle"], 1)
	ok("when half of a gate's beasts are down the rest lose heart, and not those of the other gate", pack == ["lizard"], str(pack))
	var mixed := heartless(["tiger", "lizard", "armed"], ["beetle", "champion"], 2)
	ok("nor does anybody by either gate, with a man among them", mixed == [], str(mixed))
	ended += 1


## a match of one's own in which the first `n` of the W gate's have fallen: who of those still up has lost heart half a second later
func heartless(w: Array, e: Array, n: int) -> Array:
	var c := set_down(KArenaPlan.own_card(w, e), 2)
	var all: Array = c.get("fighters")
	var kinds := {}
	for side: String in ["party", "foe"]:
		var them := all.filter(func(o: Dictionary) -> bool: return o["side"] == side)
		for i in them.size():
			kinds[them[i]["stats"]] = (w if side == "party" else e)[i]
			if side == "party" and i < n:
				(them[i]["stats"] as KCombatStats).pain = 2.0 * KCombatStats.KO_PAIN
	for i in 10:
		step(c, 0.05)
	var out := all.filter(func(o: Dictionary) -> bool: return not (o["ai"] as KCombatAI).out and (o["stats"] as KCombatStats).routed).map(
		func(o: Dictionary) -> String: return kinds[o["stats"]])
	clear(c)
	return out


## everyone in a bout, in the order they were called out, by all that tells in it; and what the bout itself has
func muster(c: Node, edge: PackedFloat32Array) -> Array:
	var out := [str([c.get("breaks"), (c.get("director") as KCombatDirector).rng.seed, edge])]
	for f: Dictionary in c.get("fighters"):
		var st := f["stats"] as KCombatStats
		var ai := f["ai"] as KCombatAI
		var m := f["member"] as Node3D
		out.append(str([f["side"], ai.style, ai.give_s, ai._rng.seed, "at %.1f %.1f, %.1f" % [m.position.x, m.position.z, m.get("yaw")],
			st.skill_xp.keys().map(func(k: String) -> float: return st.get_skill(k)), st.perception, st.max_poise, st.max_stamina,
			st.limbs.values().map(func(l: Dictionary) -> Array: return [l["max_hp"], l["armor_cut"], l["armor_pierce"], l["armor_blunt"]]),
			ai.moves().map(func(l: Dictionary) -> Array: return [l["attack"], l.get("base_dmg")])]))
	return out


## the scene itself, the set of bout `n` of a card about to come in
func before(card: Dictionary, n: int) -> Show:
	var show := Show.new()
	show.dressed = dressed
	root.add_child(show)
	show.set_process(false)
	await process_frame
	show.plan.set_pool(0)
	show.plan.n_bouts = n - 1
	show.plan.next_card = card
	show.plan.stage_now = []
	show.plan._set_stage(card, 0.0)
	return show


## ... at the gong, everyone in the pit
func at_the_gong(card: Dictionary, n: int) -> Show:
	var show: Show = await before(card, n)
	var t := 0.0
	while show.plan.phase != "fight" and t < 200.0:
		show._process(0.05)
		t += 0.05
	return show


## bout `n` of a card in the scene, and here
func as_in_the_scene(card: Dictionary, n: int) -> void:
	var show: Show = await at_the_gong(card, n)
	var there := muster(show.combat, show.plan.edge) if show.combat != null else ["no fight"]
	var c := set_down(card, n)
	step(c, 0.05)                  # (the scene has fought the step in which the gong went)
	var here := muster(c, plan.edge)
	var odd := range(maxi(there.size(), here.size())).filter(func(i: int) -> bool: return i >= there.size() or i >= here.size() or there[i] != here[i])
	ok("%s: the scene's bout %d is this test's" % [card["note"], n], odd.is_empty(), "%d fighters alike" % (here.size() - 1) if odd.is_empty() else
		"there %s, here %s" % [there[odd[0]] if odd[0] < there.size() else "nobody", here[odd[0]] if odd[0] < here.size() else "nobody"])
	clear(c)
	show.free()
	ended += 1


## the crew and the attendants, where the house can see them
func hands(show: Show) -> Array:
	var all := show.drag_hands.values()
	for s: Dictionary in show.plan.stage_now:
		all.append_array(show.plan.piece_at(s)["hands"])
	return all.filter(func(h: Dictionary) -> bool: return off(h["pos"]) < KArenaPlan.SCREEN_R)


func off(at: Vector3) -> float:
	return Vector2(at.x, at.z).length()


## a bout that has just ended in the scene, until the crew comes in, by the seconds since (-1: never): when each of `who` was gone from the
## house's sight, when one of them fell or one who lay there got up, when the crew came in sight; the fastest any of them went, and the least
## room between two of them in the E gateway. `stop_s`: something stops them on their way then
func see_out(show: Show, who: Array, stop_s: float) -> Dictionary:
	var out := {"gone": who.map(func(_n: Node3D) -> float: return -1.0), "fell": -1.0, "rose": -1.0, "crew": -1.0, "top": 0.0, "room": INF}
	var lie: Array = (show.combat.get("fighters") as Array).filter(func(f: Dictionary) -> bool: return (f["ai"] as KCombatAI).out)
	var t := 0.0
	while t < 60.0 and out["crew"] < 0.0:
		var was := who.map(func(n: Node3D) -> Vector3: return n.position)
		show._process(0.05)
		t += 0.05
		if absf(t - stop_s) < 0.02:
			for n: Node3D in who:
				n.call("stop")
		if not hands(show).is_empty():
			out["crew"] = t
		if out["rose"] < 0.0 and not lie.all(func(f: Dictionary) -> bool: return (f["ai"] as KCombatAI).out):
			out["rose"] = t
		for i in who.size():
			var n := who[i] as Node3D
			if out["gone"][i] < 0.0:
				out["top"] = maxf(out["top"], (was[i] as Vector3).distance_to(n.position) / 0.05)
			if out["gone"][i] < 0.0 and off(n.position) > KArenaPlan.SCREEN_R:
				out["gone"][i] = t
			if out["fell"] < 0.0 and show._is_down(n):
				out["fell"] = t
			for j in i:
				var o := who[j] as Node3D
				if out["gone"][i] < 0.0 and out["gone"][j] < 0.0 and minf(n.position.x, o.position.x) > KArenaPlan.PIT_R:
					out["room"] = minf(out["room"], n.position.distance_to(o.position) - Arena.half_of(n) - Arena.half_of(o))
	return out


## a bout of the scene's that `side` wins, and what becomes of them: he who wins it has a wound that would drain him in three seconds and no poise
## left, stands as far from his gate as he can and is stopped once on his way, and he who loses it is only stunned. The one is to walk out on his
## own feet, the other to lie until his attendants have him, and they and the crew to come in when the one is gone
func leaves(card: Dictionary, side: String) -> void:
	var show: Show = await at_the_gong(card, 2)
	var up: Dictionary = {}
	var lies: Dictionary = {}
	for f: Dictionary in show.combat.get("fighters"):
		if f["side"] == side:
			up = f
		else:
			lies = f
	var won := up["stats"] as KCombatStats
	var lost := lies["stats"] as KCombatStats
	var node := up["member"] as Node3D
	won.limbs["left_leg"]["bleed_rate"] = 20.0
	lost.pain = 2.0 * KCombatStats.KO_PAIN
	show._process(0.05)
	won.poise = 0.0
	lost.pain = 0.0
	node.position = Vector3(9.0 if side == "party" else -9.0, 0.0, 0.0)
	var tired := String(show.combat.call("condition", node))
	var fallen: bool = show._is_down(node)
	var seen := see_out(show, [node], 6.0)
	var gone: float = seen["gone"][0]
	ok("%s: the winner walks out on his own feet, however he bled" % card["note"], seen["fell"] < 0.0 and gone > 0.0,
		"fell after %.1f s" % seen["fell"] if seen["fell"] >= 0.0 else ("out of sight after %.1f s" % gone if gone > 0.0 else "still in"))
	ok("... and does not run", seen["top"] > 0.5 and seen["top"] < KFightBody.WALK + 0.05, "%.1f m/s at the most" % seen["top"])
	ok("... and nobody comes in by the gates until the house has lost sight of him", gone > 0.0 and seen["crew"] > gone,
		"in sight after %.1f s" % seen["crew"])
	ok("... worn out, he is not taken for fallen", tired.contains("worn out") and not fallen, tired)
	ok("... and who he beat lies until his attendants come", seen["rose"] < 0.0, "never up" if seen["rose"] < 0.0 else "up after %.1f s" % seen["rose"])
	show.free()
	ended += 1


## a bout that nobody has won when the arena calls time: the fight is over, and all three walk out by their own gates, the beasts in file, though
## the first of them stands beside the gate, by the wall, and the other has a straight way to it
func called(card: Dictionary) -> void:
	var show: Show = await at_the_gong(card, 2)
	for i in 100:
		show._process(0.05)
	var all: Array = show.combat.get("fighters")
	var who := all.map(func(f: Dictionary) -> Node3D: return f["member"])
	var sides := all.map(func(f: Dictionary) -> String: return f["side"])
	var blows := func() -> int: return all.reduce(func(n: int, f: Dictionary) -> int: return n + (f["ai"] as KCombatAI).attacks, 0)
	show.plan.t = KArenaPlan.FIGHT_MAX_S
	show._process(0.05)
	(who[1] as Node3D).position = show._held(Vector3(6.0, 0.0, -7.0), who[1])
	(who[2] as Node3D).position = Vector3(1.0, 0.0, 1.0)
	var struck: int = blows.call()
	var seen := see_out(show, who, 0.0)
	ok("%s, and the arena calls time: nobody strikes after it" % card["note"], show.plan.winner == "draw" and struck > 0 and blows.call() == struck,
		"%d blows before, %d after" % [struck, blows.call() - struck])
	var home := range(3).all(func(i: int) -> bool:
		return (who[i] as Node3D).position.x * (-1.0 if sides[i] == "party" else 1.0) > KArenaPlan.SCREEN_R)
	ok("... all three walk out, each by his own gate", home and seen["fell"] < 0.0 and seen["top"] < KFightBody.WALK + 0.05,
		"out of sight after %s s, %.1f m/s at the most" % [seen["gone"].map(func(s: float) -> float: return snappedf(s, 0.1)), seen["top"]])
	ok("... the two beasts one behind the other", seen["room"] < INF and seen["room"] > 0.0, "%.1f m between them in the gateway" % seen["room"])
	ok("... before the crew comes in", seen["crew"] > (seen["gone"] as Array).max(), "in sight after %.1f s" % seen["crew"])
	show.free()
	ended += 1


## everyone and everything of a bout's that may go by the gates: what it is, where, and half its length
func all_of(show: Show) -> Array:
	var out := show.drag_hands.values().map(func(h: Dictionary) -> Array: return ["attendant", h["pos"], 0.25])
	for s: Dictionary in show.plan.stage_now:
		var at := show.plan.piece_at(s)
		out.append_array((at["hands"] as Array).map(func(h: Dictionary) -> Array: return ["hand", h["pos"], 0.25]))
		if at["moving"]:
			out.append(["sledge", at["pos"], KArenaPlan.PIECES[s["kind"]][2]])
	for f: Dictionary in show.fighters:
		var n: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if n != null:
			out.append(["fallen" if show._is_down(n) else ("beast" if f["creature"] else "man"), n.position, Arena.half_of(n)])
	return out


## a whole bout of the scene's, from its set coming in to the floor struck after it, stepped as the engine steps it: whoever and whatever is in a
## gate has its bars over him, as high as the lintel. They are down through the fight, and are not worked for nobody
func bars(card: Dictionary, n: int) -> void:
	var show: Show = await before(card, n)
	var rigs := [show.get_node("PortcullisE"), show.get_node("PortcullisW")]
	var drawn := rigs.map(func(r: Node) -> Array:
		var slab := r.find_child("Pivot_BasaltSlab", true, false)
		return [slab] + slab.find_children("*", "MeshInstance3D", true, false))
	var over := {}                   # what passed -> how high the spikes hung over it at the least
	var fight := 0.0                 # ... and over the ground at the most, in the fight
	var passed := [-1, -1]           # how often something was in each gate since its bars went up (-1: they are down)
	var idle := 0
	while show.plan.clock < 400.0 and not (show.plan.phase == "change" and show.plan.t > KArenaPlan.CHANGE_S * 0.5):
		show._process(0.05)
		var all := all_of(show)
		for g in 2:
			var rig := rigs[g] as Node3D
			var spikes: float = drawn[g].map(func(m: MeshInstance3D) -> float: return (m.global_transform * m.get_aabb()).position.y).min()
			if show.plan.phase == "fight":
				fight = maxf(fight, spikes)
			if spikes < DOWN_M:
				idle += int(passed[g] == 0)
				passed[g] = -1
			elif passed[g] < 0:
				passed[g] = 0
			for one: Array in all:
				if absf((one[1] as Vector3).x - rig.position.x) < float(one[2]):
					over[one[0]] = minf(over.get(one[0], INF), spikes)
					passed[g] += 1
	ok("%s, and all who pass a gate, from the set brought in to the floor struck: its bars are up over them" % card["note"],
		over.size() == 6 and over.values().min() >= KArenaPlan.LINTEL,
		"%d kinds of 6: %s" % [over.size(), ", ".join(over.keys().map(func(k: String) -> String: return "%s %.2f m" % [k, over[k]]))])
	ok("... and both gates' are down through the fight", fight > 0.0 and fight < DOWN_M, "%.2f m over the ground at the most" % fight)
	ok("... and neither's go up for nobody", idle == 0, "%d times" % idle)
	show.free()
	ended += 1


func _initialize() -> void:
	if not FileAccess.file_exists("res://data/characters/pieces/mpfb_male/base.glb"):
		print("FAIL  the man's pieces are in this checkout (data/characters/pieces/mpfb_male)")
		quit(1)
		return
	_run()


func _run() -> void:
	root.add_child(spawner)
	var args := {}
	for a: String in OS.get_cmdline_user_args():
		args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	var parts := 0
	for card: Dictionary in KArenaPlan.CARDS:
		if not args.has("--cards") or String(args["--cards"]).split(",").has(String(card["key"])):
			parts += 1
			fight(card, int(args.get("--from", 1)), int(args.get("--bouts", BOUTS)), float(args.get("--fps", 0)))
	if args.is_empty():
		parts += 7
		terms()
		await as_in_the_scene(card_of("three_two"), 7)
		await as_in_the_scene(card_of("mixed"), 4)
		await leaves(card_of("duel"), "party")
		await leaves(card_of("shell"), "foe")
		await called(card_of("swarm"))
		await bars(card_of("mixed"), 2)
	ok("nobody leaves the pit", far <= KArenaPlan.PIT_R, "%.1f m from the middle at the most; the wall is at %.1f m" % [far, KArenaPlan.PIT_R])
	ok("every part of this ran to its end", ended == parts, "%d of %d" % [ended, parts])
	for kind: String in pool:
		for fig: Node in pool[kind]:
			fig.free()
	print("arena_cards_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
