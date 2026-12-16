class_name KSlashFx
extends RefCounted
## A melee swing's look: the arc of the cut, the mark where it lands, a blade's elemental aura, a trail on a blade.
## Krator's side of `res://addons/slash_vfx` (Sword Slashes & Elemental Weapons VFX for Godot 4, the owner's purchase,
## 2026-12-15; its licence, `addons/slash_vfx/LICENSE.txt`: use and change it in the game, sold or not, but never
## redistribute it, alone or in another asset pack: it stays out of Krator's sellable packs, LICENSES.md). This maps
## Krator's moves (kcombat_links.gd), damage types (weapons_data.gd) and statuses (kcombat_fx.gd) onto the pack's
## seven attacks and ten elements. Krator drew no swing before: a melee hit showed only the target's reaction.
##
##   KSlashFx.swing(parent, fighter, "slash_left")                 the cut for a move, steel
##   KSlashFx.swing(parent, fighter, "axe_spin", "burning")        a status or damage type picks the element
##   KSlashFx.hit(parent, contact_point, "fire")                   the mark on the one struck
##   KSlashFx.enchant(blade, "shocked", 0.9)                       an aura along a blade (+Y from its origin), 0.9 m
##
## Not wired into the fight yet: that waits for the owner (README.md, "Sword slashes").

## a move's attack: [kind, roll in degrees] (kind: slash | cross | spin | thrust); a move not listed is a flat slash
const MOVES := {
	"slash_left": ["slash", 180.0], "slash_right": ["slash", 0.0], "slash_charged": ["cross", 0.0],
	"ual_sword_a": ["slash", 180.0], "ual_sword_b": ["slash", 0.0], "ual_sword_heavy": ["slash", 90.0],
	"ual_sword_combo": ["cross", 0.0], "axe_chop": ["slash", 90.0], "ual_chop": ["slash", 90.0],
	"axe_spin": ["spin", 0.0], "blunt_swing": ["slash", 20.0], "counterstrike": ["slash", 0.0],
	"jab_l": ["thrust", 0.0], "jab_r": ["thrust", 0.0], "thrust": ["thrust", 0.0], "spear_thrust": ["thrust", 0.0],
}

## Krator's statuses, damage types and blast loads to the pack's elements (anything else is steel)
const ELEMENT := {
	"slash": "steel", "pierce": "steel", "blunt": "steel",
	"fire": "fire", "burning": "fire", "incendiary": "fire", "overheated": "fire",
	"freezing": "ice", "chilled": "ice", "cryo": "ice", "stasis": "ice",
	"shocked": "lightning", "emp": "lightning", "stun": "lightning",
	"toxic": "poison", "poisoned": "poison", "gas": "poison", "corroding": "poison",
	"breathless": "wind", "lifted": "wind",
	"tainted": "shadow", "phased": "arcane", "radiation": "holy",
}


static func element(of: String) -> String:
	if of in SlashVFX.ELEMENTS:
		return of
	return String(ELEMENT.get(of, "steel"))


## the cut for `move`, played round `who` (a Node3D whose -Z is its front, or a Transform3D); frees itself
static func swing(parent: Node, who, move := "slash_right", of := "slash", color := Color(0, 0, 0, 0)) -> Node3D:
	var m: Array = MOVES.get(move, ["slash", 0.0])
	return SlashVFX.slash(parent, who, element(of), String(m[0]), float(m[1]), color)


static func hit(parent: Node, at: Vector3, of := "slash", color := Color(0, 0, 0, 0)) -> Node3D:
	return SlashVFX.impact(parent, at, element(of), color)


static func enchant(blade: Node3D, of := "fire", length := 1.0, offset := Vector3.ZERO, turn := Vector3.ZERO) -> Node3D:
	return SlashVFX.enchant(blade, element(of), length, offset, turn)


static func disenchant(blade: Node3D) -> void:
	SlashVFX.disenchant(blade)


## a trail that shows while the blade moves fast; base and tip in the blade's own space
static func trail(blade: Node3D, of := "slash", base := Vector3(0, 0.25, 0), tip := Vector3(0, 1.1, 0)) -> Node3D:
	var t := SlashTrail.new()
	t.element = element(of)
	t.blade_base = base
	t.blade_tip = tip
	blade.add_child(t)
	return t
