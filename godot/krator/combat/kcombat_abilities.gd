class_name KCombatAbilities
extends RefCounted
## What a fighter can do by the player's hand, as a list the ability bar draws (krator/party/ability_bar.gd): its guards,
## the strikes its style and skill have given it (a higher skill opens more: KCombatLinks' skill_min; a held weapon its
## style's), and what it carries (KCombatArms: guns, grenades, mines, the Ancients' artifacts). A host adds its own
## (a test's "bring raiders"). Each is a record:
##   {id, kind: guard|move|arm|use|host, key, label, tip, glyph, tint, ammo, left}
## and the fight does it: kparty_combat use_guard(m, key), use_move(m, key), fire_arm(m, key), use_tool(m, key) (the uses:
## tend, splint, repair, throw, gene shots, cyber mods: krator/combat/kcombat_uses.gd). One not yet in a fight shows what
## it would have; pressing an icon enlists it.
##
##   var list := KCombatAbilities.of(combat, member)

## the guards everyone has
const GUARDS := [
	{"key": "parry", "label": "Parry", "glyph": "parry", "tip": "Turn the blow coming. Timed: press as it lands"},
	{"key": "block", "label": "Block", "glyph": "block", "tip": "The guarding stance, on or off: more blows blocked, fewer thrown"},
	{"key": "dodge", "label": "Dodge", "glyph": "dodge", "tip": "Step out of the blow coming. Timed: press as it lands"},
]

## the styles a fighter with every move ("all_moves", the test wizard) draws from: those a human body can throw
const ALL_STYLES := ["martial_arts", "sword", "heavy", "polearm", "shield", "arcane"]

## what each kind of thing is tinted: guards, blows by hand, blades, arms, the Ancients' artifacts
const TINTS := {
	"guard": Color(0.36, 0.62, 0.95),
	"fist": Color(0.92, 0.55, 0.30),
	"blade": Color(0.90, 0.32, 0.30),
	"arcane": Color(0.70, 0.45, 1.0),
	"arm": Color(0.85, 0.78, 0.45),
	"host": Color(0.55, 0.85, 0.55),
	"use": Color(0.45, 0.80, 0.70),
}

## the glyph each kind of arm is drawn with
const ARM_GLYPHS := {"gun": "gun", "throw": "grenade", "beam": "beam", "deploy": "mine", "launch": "launcher",
	"chain": "chain", "grapple": "grapple", "blink": "blink", "shield": "bubble"}


static func of(combat: Node, m: Node3D) -> Array:
	var out: Array = []
	if combat == null or m == null:
		return out
	# (one not yet in a fight shows what it would have: the bar's icons enlist it when pressed)
	var f: Dictionary = combat.call("fighter", m)
	for g: Dictionary in GUARDS:
		out.append({"id": "guard:" + String(g["key"]), "kind": "guard", "key": g["key"], "label": g["label"], "tip": g["tip"],
			"glyph": g["glyph"], "tint": TINTS["guard"]})
	# the strikes: its own style's at its skill, or every style's for one that has all
	var seen := {}
	var moves: Array = []
	if f.is_empty():
		moves = combat.call("preview_moves", m)
	elif bool(f.get("all_moves", false)):
		var ai := f["ai"] as KCombatAI
		for style: String in ALL_STYLES:
			for l: Dictionary in ai.brain.links.links_for_style(style, 100.0):
				if bool(l.get("grapple", false)) or bool(l.get("ranged", false)) or not ai._has_clip(l):
					continue
				moves.append(l)
	else:
		moves = (f["ai"] as KCombatAI).moves()
	# (one entry per label: the cmu takes of a punch are one button)
	moves = moves.duplicate()
	moves.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x.get("skill_min", 0.0)) < float(y.get("skill_min", 0.0)))
	for l2: Dictionary in moves:
		var label := String(l2.get("short", l2.get("label", l2["attack"])))
		if seen.has(label) or seen.has(String(l2["attack"])):
			continue
		seen[label] = true
		seen[String(l2["attack"])] = true
		var glyph := glyph_of(l2)
		out.append({"id": "move:" + String(l2["attack"]), "kind": "move", "key": l2["attack"], "label": label,
			"tip": "%s\n%s · %d damage · skill %d%s" % [String(l2.get("label", label)), String(l2.get("dmg_type", "")), int(float(l2.get("base_dmg", 18.0))),
				int(float(l2.get("skill_min", 0.0))), "\nKnocks the legs out" if glyph == "sweep" else ""],
			"glyph": glyph, "tint": TINTS["arcane"] if String(l2.get("style", "")) == "arcane" else (TINTS["fist"] if String(l2.get("dmg_type", "")) == "blunt" else TINTS["blade"])})
	# what it carries (before a fight: the powers it will be armed with)
	var carried: Array = (combat.get("armed") as Dictionary).get(m, [])
	if f.is_empty():
		carried = []
		for pw: Variant in m.get_meta("powers", []):
			var pa: Array = pw if pw is Array else [pw]
			var prow: Dictionary = KCombatArms.ARMS.get(String(pa[0]), {})
			carried.append({"id": String(pa[0]), "ammo": String(pa[1]) if pa.size() > 1 and String(pa[1]) != "" else String(prow.get("default", ""))})
	for w_v: Variant in carried:
		var w: Dictionary = w_v
		var row: Dictionary = KCombatArms.ARMS.get(String(w["id"]), {})
		if row.is_empty():
			continue
		var kind := String(row["kind"])
		var tip := String(row.get("label", w["id"])).capitalize()
		if row.has("range"):
			tip += "\nrange %d m%s · ready every %.1f s" % [int(float(row["range"])), (", not nearer than %d m" % int(float(row["min"]))) if row.has("min") else "", float(row.get("cool", 0.0))]
		if row.has("dmg"):
			tip += "\n%d %s damage" % [int(float(row["dmg"])), String(row.get("type", ""))]
		if row.has("ammo") and (row["ammo"] as Dictionary).size() > 1:
			tip += "\nloaded: %s · right click for the next load" % String(w["ammo"])
		if kind == "shield":
			tip += "\nalways up; soaks physical and energy harm first, comes back after a quiet spell"
		var tint: Color = row.get("colour", TINTS["arm"])
		out.append({"id": "arm:" + String(w["id"]), "kind": "arm", "key": w["id"], "label": String(row.get("label", w["id"])).capitalize(),
			"tip": tip, "glyph": ARM_GLYPHS.get(kind, "gun"), "tint": tint, "ammo": String(w.get("ammo", "")),
			"left": int(w.get("left", row.get("count", -1)))})
	# what it can do by hand besides: tend, splint, repair, throw, a gene shot, a cyber mod (KCombatUses)
	for u_v: Variant in KCombatUses.open_to(m, f.get("stats") as KCombatStats if not f.is_empty() else null):
		var u: Dictionary = u_v
		var urow: Dictionary = u["row"]
		out.append({"id": "use:" + String(u["id"]), "kind": "use", "key": u["id"], "label": urow["label"],
			"tip": "%s%s" % [String(urow["tip"]), ("
skill: %s" % String(urow["skill"])) if urow.has("skill") else ""],
			"glyph": urow["glyph"], "tint": TINTS["use"], "left": int(u["left"])})
	return out


## the glyph a strike is drawn with, from what it is
static func glyph_of(l: Dictionary) -> String:
	var a := String(l.get("attack", ""))
	for pair: Array in [["sweep", "sweep"], ["kick", "kick"], ["geri", "kick"], ["stomp", "kick"], ["knee", "knee"], ["elbow", "elbow"],
			["counter", "counter"], ["shield", "shield_bash"], ["lightning", "bolt"], ["energy", "burst"], ["claw", "claw"],
			["lance", "thrust"], ["thrust", "thrust"], ["spear", "thrust"], ["axe", "axe"], ["blunt", "hammer"], ["heavy", "hammer"],
			["slash", "slash"], ["sword", "slash"], ["dash", "slash"]]:
		if a.contains(String(pair[0])):
			return String(pair[1])
	if String(l.get("style", "")) == "sword":
		return "slash"
	return "fist" if String(l.get("dmg_type", "")) == "blunt" else "slash"
