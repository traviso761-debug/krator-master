extends SceneTree
## The arena's two cards with its shell beetle (arena/arena_plan.gd CARDS) are fights either side may win, headless:
##   <godot> --headless --path godot --script res://tests/arena/arena_cards_test.gd
## By the arena's own odds (arena_plan.gd STR) the man wins 36 bouts in 100 of "shell", one blade against the beetle, and 25 of "swarm", a
## champion against the beetle and a lizard. Here 24 bouts of each are fought out, everyone set down where thunderdome_arena.gd sets them,
## with the arms and the skills it gives them, at 60 steps a second (at 30 and fewer many never finish: arena/README.md). So few can only
## show that neither side walks over the other; to set a number by, fight some hundreds.
## Needs the man's pieces (data/characters/pieces/mpfb_male). PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const Arena := preload("res://thunderdome_arena.gd")
const BOUTS := 24
const MOST := 20
## what a man of each kind holds (data/characters/peoples.json, captives_and_arena)
const HOLDS := {
	"armed": {"R": "msh_arena_span_bone_gladius", "L": "msh_izani_legion_scutum"},
	"champion": {"R": "iziz_ornate_sword", "L": "msh_centurion_shield"},
}


## a figure nobody poses: a fight reads what it holds, not how it stands
class Unposed extends KCharFigure:
	func _process(_dt: float) -> void:
		pass


func flat0(_x: float, _z: float) -> float:
	return 0.0


## bout `n` of a card: "party" if its first side won it, "foe" if its second did, "" for a draw
func bout(card: Dictionary, n: int, spawner: KratorCaravanSpawner) -> String:
	var c := PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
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
	var won := [""]
	c.fight_over.connect(func(w: String) -> void: won[0] = w)
	var steps := 0
	while won[0] == "" and steps < KArenaPlan.FIGHT_MAX_S * 60.0:
		c.step(1.0 / 60.0)
		steps += 1
	c.free()
	return won[0]


func _initialize() -> void:
	var bad := 0
	if not FileAccess.file_exists("res://data/characters/pieces/mpfb_male/base.glb"):
		print("FAIL  the man's pieces are in this checkout (data/characters/pieces/mpfb_male)")
		quit(1)
		return
	var spawner := KratorCaravanSpawner.new()
	root.add_child(spawner)
	for card: Dictionary in KArenaPlan.CARDS:
		if not String(card["key"]) in ["shell", "swarm"]:
			continue
		var won := {"party": 0, "foe": 0, "": 0}
		for n in BOUTS:
			won[bout(card, n, spawner)] += 1
		var good: bool = maxi(won["party"], won["foe"]) <= MOST
		bad += int(not good)
		print("%s  %s: neither side wins more than %d bouts of %d  (the man %d, the beasts %d, drawn %d)" % ["PASS" if good else "FAIL", card["note"], MOST, BOUTS, won["party"], won["foe"], won[""]])
	print("arena_cards_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
