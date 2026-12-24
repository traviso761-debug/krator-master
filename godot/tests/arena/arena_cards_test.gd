extends SceneTree
## The arena's two cards with its shell beetle (arena/arena_plan.gd CARDS) are fights either side may win, fought to an end in its pit, headless:
##   <godot> --headless --path godot --script res://tests/arena/arena_cards_test.gd
## By the arena's own odds (arena_plan.gd STR) the man wins 36 bouts in 100 of "shell", one blade against the beetle, and 25 of "swarm", a
## champion against the beetle and a lizard. Here 24 bouts of each are fought out, everyone set down where thunderdome_arena.gd sets them,
## with the arms and the skills it gives them, held in by the pit wall and the card's set, half of them at 60 steps a second and half at 20
## (a full house). So few can only show that neither side walks over the other; to set a number by, fight some hundreds.
## Then a man of each gate breaks: he runs to the wall and no further, and there the W gate's stands again and the E gate's gives up. One
## whom two beasts hem in at the wall, so that he runs from each towards the other, stands again as well.
## Needs the man's pieces (data/characters/pieces/mpfb_male). PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const Arena := preload("res://thunderdome_arena.gd")
const BOUTS := 24
const MOST := 20
const OPEN := 2                  # so many of them may still be going when the arena calls time
## what a man of each kind holds (data/characters/peoples.json, captives_and_arena)
const HOLDS := {
	"armed": {"R": "msh_arena_span_bone_gladius", "L": "msh_izani_legion_scutum"},
	"champion": {"R": "iziz_ornate_sword", "L": "msh_centurion_shield"},
}


var plan := KArenaPlan.new()
var spawner := KratorCaravanSpawner.new()
var far := 0.0                   # the furthest from the middle that anyone has stood
var bad := 0


func ok(name: String, good: bool, detail: String) -> void:
	bad += int(not good)
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", name, detail])


## a figure nobody poses: a fight reads what it holds, not how it stands
class Unposed extends KCharFigure:
	func _process(_dt: float) -> void:
		pass


func flat0(_x: float, _z: float) -> float:
	return 0.0


## bout `n` of a card about to begin, its fighters set down in the pit
func set_down(card: Dictionary, n: int) -> Node:
	var c := PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
	plan.edge = KArenaPlan.edge_of(plan.stage_spots(String(card["stage"]), n))
	c.fence = func(at: Vector3, m: Node3D) -> Vector3: return plan.hold(at, Arena.half_of(m))
	for side: Array in [["a", "party", -1.0], ["b", "foe", 1.0]]:
		var kinds: Array = card[side[0]]
		for i in kinds.size():
			var kind := String(kinds[i])
			var at := Vector3(side[2] * (3.2 + 0.4 * float(i % 2)), 0.0, (float(i) - float(kinds.size() - 1) * 0.5) * 2.2)
			var drawn: Dictionary = KArenaPlan.KINDS[kind]
			if drawn.has("fauna"):
				var beast := KCombatCreature.fauna(spawner, String(drawn["fauna"]), flat0)
				beast.who = "%s %d" % [kind, n]
				c.add_child(beast)
				beast.position = at
				c.add_creature(beast, side[1])
				continue
			var fig := Unposed.new()
			fig.load_body("res://data/characters", "mpfb_male")
			fig.apply(KChar.blank(fig.kit))
			fig.held.merge(HOLDS[kind], true)
			var holder := Node3D.new()
			c.add_child(holder)
			holder.position = at
			holder.add_child(fig)
			var man := KFightBody.new().take(holder, fig, "%s %d" % [kind, n], flat0)
			c.add_child(man)
			c.add_body(man, side[1], 1.0, Arena._skills(kind))
	return c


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
	c.free()
	return won[0]


func _initialize() -> void:
	if not FileAccess.file_exists("res://data/characters/pieces/mpfb_male/base.glb"):
		print("FAIL  the man's pieces are in this checkout (data/characters/pieces/mpfb_male)")
		quit(1)
		return
	root.add_child(spawner)
	for card: Dictionary in KArenaPlan.CARDS:
		if not String(card["key"]) in ["shell", "swarm"]:
			continue
		var won := {"party": 0, "foe": 0, "": 0}
		for n in BOUTS:
			won[bout(card, n, 60.0 if n % 2 == 0 else 20.0)] += 1
		ok("%s: neither side wins more than %d bouts of %d" % [card["note"], MOST, BOUTS], maxi(won["party"], won["foe"]) <= MOST, "the man %d, the beasts %d" % [won["party"], won["foe"]])
		ok("... and they are fought to an end, all but %d at the most" % OPEN, won[""] <= OPEN, "%d not over in %.0f s" % [won[""], KArenaPlan.FIGHT_MAX_S])
	for side: String in ["party", "foe"]:
		var c := set_down(KArenaPlan.CARDS[0], 0)
		var f: Dictionary = (c.get("fighters") as Array).filter(func(o: Dictionary) -> bool: return o["side"] == side)[0]
		var st := f["stats"] as KCombatStats
		KCombatMorale.shift(st, -100.0)
		var t := 0.0
		var ran := 0.0
		while (st.routed or side == "foe") and (c.get("fighters") as Array).has(f) and t < 20.0:
			step(c, 0.05)
			t += 0.05
			ran = Vector2((f["member"] as Node3D).position.x, (f["member"] as Node3D).position.z).length()
		var left := not (c.get("fighters") as Array).has(f)
		ok("a man of the %s gate who breaks runs to the wall, and there %s" % (["W", "stands again"] if side == "party" else ["E", "gives up"]), absf(ran - KArenaPlan.PIT_R + 0.5) < 0.5 and left == (side == "foe") and (left or not st.routed),
			"%.1f m from the middle after %.1f s" % [ran, t])
		c.free()
	var h := set_down(KArenaPlan.CARDS.filter(func(o: Dictionary) -> bool: return o["key"] == "swarm")[0], 0)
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
	h.free()
	ok("nobody leaves the pit", far <= KArenaPlan.PIT_R, "%.1f m from the middle at the most; the wall is at %.1f m" % [far, KArenaPlan.PIT_R])
	print("arena_cards_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
