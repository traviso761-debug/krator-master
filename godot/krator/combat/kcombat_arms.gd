class_name KCombatArms
extends RefCounted
## What a fighter carries besides its blows (krator/party/kparty_combat.gd `arm`): guns and their rounds, grenades, and the
## Ancients' artifacts. Each is a row; the fight fires it when the fighter's target is in range, its brain is not mid-blow,
## and it is ready again.
##   gun       a round down a line: a hit roll (skill, the target's dodge, distance, what the air lets it see), a limb by
##             hash, damage of the round's type through the plate less its armour-piercing share (`pen`)
##   throw     a grenade: lobbed, it goes off where it lands a flight later (a KHazard mine load: frag, incendiary, cryo ...)
##   beam      an artifact's ray: never misses inside its range; its damage and the statuses it feeds (a laser cuts and
##             sets alight, a heat ray burns, a freeze ray freezes)
##   blink     a teleporter: from afar, it steps out of the air beside its target
##   launch    a mine launcher: an armed mine lobbed to land at its mark's feet
##   chain     an arc caster: lightning that jumps from foe to foe, weaker each jump
##   grapple   a grappling claw: it reels its mark to blade's reach (or its thrower to a mark too heavy to move)
##   shield    a personal energy shield (KCombatStats.shield): taken on when armed, it soaks physical and energy harm first
##
##   var row := KCombatArms.ARMS["rifle"]; KCombatArms.round_of("rifle", "ap")  ->  {dmg, type, pen}

const ARMS := {
	"rifle": {"kind": "gun", "range": 40.0, "cool": 1.2, "label": "rifle", "colour": Color(1.0, 0.85, 0.45),
		"ammo": {"ball": {"dmg": 38.0, "type": "pierce", "pen": 0.0}, "ap": {"dmg": 36.0, "type": "pierce", "pen": 0.8}}, "default": "ball"},
	"pistol": {"kind": "gun", "range": 22.0, "cool": 0.8, "label": "pistol", "colour": Color(1.0, 0.85, 0.45),
		"ammo": {"ball": {"dmg": 22.0, "type": "pierce", "pen": 0.0}, "ap": {"dmg": 20.0, "type": "pierce", "pen": 0.7}}, "default": "ball"},
	"grenade": {"kind": "throw", "range": 18.0, "min": 4.0, "cool": 4.5, "label": "grenade", "flight": 0.8, "default": "frag",
		"ammo": {"frag": {}, "explosive": {}, "incendiary": {}, "cryo": {}, "freeze": {}, "stun": {}, "emp": {}, "gas": {}, "toxic": {}, "gravity": {}}},
	# a mine layer: it sets a mine (a KHazard load) where its mark is coming, a few metres short of it; its own side knows
	# where (they path round it), the other side has to spot it
	"mines": {"kind": "deploy", "range": 16.0, "min": 5.0, "cool": 7.0, "label": "mines", "default": "explosive", "count": 4,
		"ammo": {"explosive": {}, "incendiary": {}, "emp": {}, "freeze": {}, "toxic": {}, "gravity": {}, "stun": {}}},
	"laser": {"kind": "beam", "range": 35.0, "cool": 0.9, "label": "laser lance", "colour": Color(1.0, 0.15, 0.1), "width": 0.05, "dur": 0.18,
		"dmg": 22.0, "type": "laser", "pen": 0.3, "status": {"burning": 0.08}},
	"heat_ray": {"kind": "beam", "range": 18.0, "cool": 0.5, "label": "heat ray", "colour": Color(1.0, 0.55, 0.1), "width": 0.16, "dur": 0.4,
		"dmg": 5.0, "type": "fire", "pen": 0.0, "status": {"burning": 0.3}},
	"freeze_ray": {"kind": "beam", "range": 18.0, "cool": 0.5, "label": "freeze ray", "colour": Color(0.55, 0.85, 1.0), "width": 0.14, "dur": 0.4,
		"dmg": 2.0, "type": "cold", "pen": 0.0, "status": {"freezing": 0.28}},
	# a mine launcher: it throws an armed proximity mine (it senses 1.1 m round it) to land where its mark will be, led on
	# its way by its pace and never on the thrower's own ground; it arms on impact
	"mine_launcher": {"kind": "launch", "range": 25.0, "min": 4.0, "cool": 5.0, "label": "mine launcher", "flight": 0.7, "arm": 0.0, "count": 6,
		"default": "explosive", "ammo": {"explosive": {}, "incendiary": {}, "emp": {}, "freeze": {}, "toxic": {}, "gravity": {}, "stun": {}}},
	# an arc caster: lightning from foe to foe, each jump to the nearest one not yet struck within `jump` m, weaker each time
	"arc_caster": {"kind": "chain", "range": 16.0, "cool": 2.5, "label": "arc caster", "colour": Color(0.65, 0.8, 1.0),
		"dmg": 18.0, "type": "shock", "pen": 0.4, "jumps": 4, "jump": 7.0, "falloff": 0.75, "status": {"shocked": 0.6}},
	# a grappling claw: it bites and reels its mark in to blade's reach; a mark heavier than the one who threw it (a machine)
	# reels the thrower in instead
	"grapple": {"kind": "grapple", "range": 15.0, "min": 3.0, "cool": 6.0, "label": "grappling claw", "colour": Color(0.75, 0.75, 0.7),
		"reach": 1.3, "reel": 0.45, "dmg": 6.0, "type": "pierce"},
	"teleporter": {"kind": "blink", "range": 30.0, "min": 6.0, "cool": 6.0, "label": "teleporter", "colour": Color(0.6, 0.5, 1.0)},
	"shield": {"kind": "shield", "label": "shield", "max": 60.0, "regen": 12.0, "delay": 3.0, "colour": Color(0.45, 0.8, 1.0)},
}

const ZONES := ["chest", "chest", "stomach", "head", "left_arm", "right_arm", "left_leg", "right_leg"]


static func round_of(id: String, ammo: String = "") -> Dictionary:
	var row: Dictionary = ARMS.get(id, {})
	if row.is_empty():
		return {}
	if row.has("ammo"):
		var a := ammo if ammo != "" else String(row.get("default", ""))
		return (row["ammo"] as Dictionary).get(a, {})
	return {"dmg": row.get("dmg", 0.0), "type": row.get("type", "blunt"), "pen": row.get("pen", 0.0)}


## a shot's chance to land: the shooter's skill against the target's dodge, falling off with distance over the range, and
## the contrast the air leaves (KHazardSet.aim's k, 1 in clear air)
static func hit_chance(shooter: KCombatStats, target: KCombatStats, dist: float, rng: float, aim_k: float = 1.0) -> float:
	var skill := shooter.ranged if shooter != null else 40.0
	var dodge := target.dodge if target != null else 30.0
	return clampf((0.62 + (skill - dodge) / 220.0 - 0.35 * dist / maxf(rng, 1.0)) * clampf(aim_k, 0.0, 1.0), 0.05, 0.95)


## a deterministic roll in 0..1 for a shot (the shooter, the time in twentieths, a salt)
static func roll(who: String, t: float, salt: int) -> float:
	var R := preload("res://tests/rand/krand.gd")
	return R.unit(R.hash_ints(R.child(0xA4A5, who), [int(floor(t * 20.0)), salt]))
