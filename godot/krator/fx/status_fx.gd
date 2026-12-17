class_name KStatusFx
extends RefCounted
## Krator's statuses, hazards and abilities drawn with QZVFX's effects (addons/QZVFX, CC0; README.md, "Statuses,
## hazards and abilities"). Three tables map Krator's own names to a pack scene; three calls put one in the world.
## Nothing calls them yet: KCombatFx's particles and KHazardLook's stay what the game draws until the owner says.
##
##   var n := KStatusFx.status_on(figure, "burning", level)     on a body: kept until KStatusFx.off(n)
##   KStatusFx.sync(figure, stats)                              every status of a KCombatStats on, off and at its level
##   var h := KStatusFx.hazard_at(parent, "gravity", at, radius)    a hazard's look, kept
##   KStatusFx.ability(parent, "use:tend", who, at)             an ability's moment: plays once and frees itself
##   KStatusFx.enchant(weapon, "fire")                          an aura on a held weapon, kept

const ROOT := "res://addons/QZVFX/"

## status (kcombat_status.gd DEFS) -> [scene under addons/QZVFX, how it goes on, palette ("" the scene's own)]
##   body   a character effect: drawn on the figure's own meshes (apply(figure))
##   aura   an effect round the figure, following it (cast_on)
## Only the character effects and the smooth packs: QZVFX's *_particles packs (ice, lightning, poison) are pixel art,
## square art pixels and dither, and were dropped (shots 2026-12-16). A status not here keeps KCombatFx's particles.
const STATUS := {
	"burning": ["character_fx/effects/statuses/burning.tscn", "body", ""],
	"freezing": ["character_fx/effects/statuses/frozen.tscn", "body", ""],
	"chilled": ["character_fx/effects/statuses/frozen.tscn", "body", ""],
	"poisoned": ["character_fx/effects/statuses/poisoned.tscn", "body", ""],
	"corroding": ["character_fx/effects/statuses/poisoned.tscn", "body", "gold"],
	"radiation": ["character_fx/effects/statuses/poisoned.tscn", "body", "life"],
	"shocked": ["character_fx/effects/statuses/electrified.tscn", "body", ""],
	"paralysed": ["character_fx/effects/statuses/electrified.tscn", "body", "white"],
	"emp": ["character_fx/effects/statuses/electrified.tscn", "body", "blue"],
	"phased": ["character_fx/effects/forms/ghost.tscn", "body", ""],
	"stasis": ["character_fx/effects/forms/shield_bubble.tscn", "body", "white"],
	"tainted": ["character_fx/effects/statuses/cursed.tscn", "body", ""],
	"aging": ["character_fx/effects/statuses/petrified.tscn", "body", ""],
}

## hazard kind (khazard_look.gd LOOK) -> [scene, its radius in metres at scale 1]. The pack's gas, pools, frost and
## tesla fields are pixel art: those kinds keep KHazardLook's look.
const HAZARD := {
	"gravity": ["portal/portal_smooth/portals/vortex_portal_smooth.tscn", 2.0],
	"phase": ["portal/portal_smooth/portals/rift_portal_smooth.tscn", 2.0],
	"time": ["portal/portal_smooth/portals/wormhole_smooth.tscn", 2.0],
	"blizzard": ["ice/ice_magic/areas/ice_cyclone_magic.tscn", 3.0],
}

## ability (kcombat_abilities.gd ids: guard:*, use:*, or a host's name) -> [scene, where, palette]: where is "who" (round
## the user, following it), "at" (the target point) or "body" (a character effect on the user, 1.6 s); a fourth value scales the scene (the ice spells are drawn hero-sized)
const ABILITY := {
	"use:tend": ["character_fx/effects/statuses/heal.tscn", "body", ""],
	"use:gene_regen": ["character_fx/effects/statuses/heal.tscn", "body", ""],
	"use:purge": ["character_fx/effects/statuses/heal.tscn", "body", "white"],
	"use:revive": ["portal/portal_smooth/teleports/materialize_in_smooth.tscn", "who", ""],
	"use:gene_adrenal": ["character_fx/effects/statuses/golden.tscn", "body", "red"],
	"use:overclock": ["character_fx/effects/statuses/electrified.tscn", "body", "cyan"],
	"use:rally": ["character_fx/effects/statuses/golden.tscn", "body", ""],
	"use:sneak": ["character_fx/effects/forms/cloak.tscn", "body", ""],
	"guard": ["character_fx/effects/forms/shield_bubble.tscn", "body", ""],
	"blink_out": ["portal/portal_smooth/teleports/blink_out_smooth.tscn", "who", ""],
	"blink_in": ["portal/portal_smooth/teleports/blink_in_smooth.tscn", "who", ""],
	"cast": ["ice/ice_magic/casts/ice_cast_magic.tscn", "who", "", 0.25],
	"frost_nova": ["ice/ice_magic/spells/frost_nova_magic.tscn", "at", "", 0.25],
	"ice_wall": ["ice/ice_magic/wards/ice_wall_magic.tscn", "at", "", 0.25],
}

## element (KSlashFx.ELEMENT's) -> a weapon aura
const ENCHANT := {
	"fire": "weapon_status/effects/enchants/fire.tscn", "ice": "weapon_status/effects/enchants/frost.tscn",
	"lightning": "weapon_status/effects/enchants/lightning.tscn", "poison": "weapon_status/effects/enchants/poison.tscn",
	"holy": "weapon_status/effects/enchants/holy.tscn", "shadow": "weapon_status/effects/enchants/shadow.tscn",
	"arcane": "weapon_status/effects/enchants/arcane.tscn", "steel": "weapon_status/effects/auras/glow.tscn",
	"stone": "weapon_status/effects/enchants/stone.tscn", "blood": "weapon_status/effects/enchants/blood.tscn",
	"nature": "weapon_status/effects/enchants/nature.tscn",
}

static var _scenes := {}


static func _make(path: String) -> Node3D:
	if not _scenes.has(path):
		_scenes[path] = load(ROOT + path)
	var ps := _scenes[path] as PackedScene
	if ps == null:
		push_error("KStatusFx: %s did not load" % path)
		return null
	var n := ps.instantiate() as Node3D
	if "autoplay" in n:
		n.set("autoplay", false)
	return n


## a status on a figure (its meshes are under it), at `level` 0..1; null when Krator has no pack look for it
static func status_on(figure: Node3D, status: String, level: float = 1.0) -> Node3D:
	var row: Array = STATUS.get(status, [])
	if row.is_empty():
		return null
	var n := _make(String(row[0]))
	if n == null:
		return null
	n.name = ("Status_" + status).validate_node_name()
	n.set_meta("k_status", status)
	figure.add_child(n)
	if String(row[2]) != "" and n.has_method("set_palette"):
		n.call("set_palette", String(row[2]))
	if String(row[1]) == "body":
		n.call("apply", figure)
	else:
		n.call("cast_on", figure, 1.8, true)
	set_level(n, level)
	return n


## how strong a status shows: its particles and arcs scale with it
static func set_level(n: Node, level: float) -> void:
	if n != null and n.has_method("set_intensity"):
		n.call("set_intensity", clampf(level, 0.05, 1.0))


static func off(n: Node) -> void:
	if n == null or not is_instance_valid(n) or n.has_meta("k_off"):
		return
	n.set_meta("k_off", true)
	if n.has_meta("k_status"):
		n.remove_meta("k_status")   # fading out: sync no longer counts it (a status back on makes a new one)
	if n.has_method("stop"):
		n.call("stop")
	n.get_tree().create_timer(2.0).timeout.connect(n.queue_free)


## every status of `stats` (a KCombatStats: stats.status.level(name)) shown on `figure` at its level, on above `show`
## and off below half of it, so a meter near the line does not flicker
static func sync(figure: Node3D, stats: Object, show: float = 0.15) -> void:
	var on := {}
	for c: Node in figure.get_children():
		if c.has_meta("k_status"):
			on[String(c.get_meta("k_status"))] = c
	var st: Object = stats.get("status")
	for s: String in STATUS:
		var lv := float(st.call("level", s)) if st != null else 0.0
		if on.has(s):
			if lv < show * 0.5:
				off(on[s])
			else:
				set_level(on[s], lv)
		elif lv >= show:
			status_on(figure, s, lv)


## a hazard's look at `at` (world), scaled to `radius`; kept until KStatusFx.off(n)
static func hazard_at(parent: Node, kind: String, at: Vector3, radius: float = -1.0) -> Node3D:
	var row: Array = HAZARD.get(kind, [])
	if row.is_empty():
		return null
	var n := _make(String(row[0]))
	if n == null:
		return null
	n.name = ("Hazard_" + kind).validate_node_name()
	if radius > 0.0:
		n.scale = Vector3.ONE * (radius / float(row[1]))
	parent.add_child(n)
	n.global_position = at
	if "mode" in n:
		n.set("mode", "repeat")
	n.call("play")
	return n


## an ability's moment: on `who` (a figure) or at `at`; plays once and frees itself
static func ability(parent: Node, id: String, who: Node3D = null, at: Vector3 = Vector3.INF) -> Node3D:
	var key := id if ABILITY.has(id) else id.get_slice(":", 0)
	var row: Array = ABILITY.get(key, [])
	if row.is_empty():
		return null
	var n := _make(String(row[0]))
	if n == null:
		return null
	n.name = ("Ability_" + key).validate_node_name()
	if "free_when_done" in n:
		n.set("free_when_done", true)
	if row.size() > 2 and String(row[2]) != "" and n.has_method("set_palette"):
		n.call("set_palette", String(row[2]))
	var where := String(row[1])
	if where == "body" and who != null:
		who.add_child(n)
		if n.has_method("set_duration"):
			n.call("set_duration", 1.6)
		n.call("apply", who)
	else:
		parent.add_child(n)
		if row.size() > 3:
			n.scale = Vector3.ONE * float(row[3])
		var p := at if at != Vector3.INF else (who.global_position if who != null else Vector3.ZERO)
		if where == "who" and who != null and n.has_method("cast_on"):
			n.call("cast_on", who, 1.8, true)
		elif n.has_method("cast_at"):
			n.call("cast_at", p)
		else:
			n.global_position = p
			n.call("play")
	return n


## an element's aura on a held weapon (its meshes under `weapon`)
static func enchant(weapon: Node3D, element: String) -> Node3D:
	var path := String(ENCHANT.get(element, ""))
	if path == "":
		return null
	var n := _make(path)
	if n == null:
		return null
	n.name = ("Enchant_" + element).validate_node_name()
	weapon.add_child(n)
	n.call("apply", weapon)
	return n
