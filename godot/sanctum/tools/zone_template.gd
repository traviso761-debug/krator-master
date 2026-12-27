extends RefCounted
## A ROOM TO START FROM: a chapter house, 12 by 20 by 9.5 m, complete: walls with thickness, windows with reveals, a coffered
## ceiling, a door, lamps, the sun, its bounce, its reflections, dust, a table, seats, something to do. Copy it, rename it, change it
## (.claude/skills/grand-interiors). It is no part of the Sanctum; look at it in the Refuge's place with
##   godot --path godot res://sanctum.tscn -- --zones=refuge --try=refuge=res://sanctum/tools/zone_template.gd
## Axes: one comes in at the origin and walks along -z; +x is to the right.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")

const HX := 6.0               # half the width
const LZ := 20.0              # how far back
const TOP := 9.5
const T := 0.9                # the walls' thickness: every opening shows it
const WIN := [-4.5, -10.0, -15.5]
const SUN := Vector3(0.80, 0.52, 0.30)      # toward the sun (z faces it: compute this from the site's hour, do not guess it)
const KEYS := ["ash", "cream", "sand", "dark", "blk", "brz", "brass", "gilt", "iron", "woods", "f.pale", "f.black", "g.day", "g.warm", "g.lamp"]


static func materials(_mats: Object) -> void:
	pass      # (a key of one's own: _mats.call("add", "slate", {"lib": "stone.slate", "tile": 1.6, "tint": "8a9098", "gi": Color(0.2, 0.22, 0.24)}))


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var host: Node = z.get("host")
	z.set_meta("start", [Vector3(0, 0.1, -1.4), 0.0])
	var mid := Vector2(0, -LZ * 0.5)
	# ---- the floor: a field, a dark border; one slab under the feet, with no seam at the door
	k.flat("f.pale", _rect(-HX + 0.7, -LZ + 0.7, HX - 0.7, -0.7), 0.0)
	k.band("f.black", _rect(-HX - T, -LZ - T, HX + T, T), _rect(-HX + 0.7, -LZ + 0.7, HX - 0.7, -0.7), 0.0)
	k.sol_floor(_rect(-HX - T, -LZ - T, HX + T, T + 0.4), 0.0, 0.6)
	# ---- the walls. s runs from a to b; the inner face lies on that line and the thickness goes away from `at`
	var o := {"at": mid, "orders": 2, "od": 0.16, "os": 0.2, "revkey": "ash", "sillkey": "dark"}
	k.wall("cream", Vector2(-HX, 0), Vector2(HX, 0), T, 0.0, TOP, [{"s": HX, "w": 2.2, "h": 3.6, "head": "step", "n": 4, "rise": 0.8}], o)
	k.wall("cream", Vector2(HX, 0), Vector2(HX, -LZ), T, 0.0, TOP, WIN.map(func(q: float) -> Dictionary: return {"s": -q, "w": 1.5, "y": 2.1, "h": 5.4, "head": "lancet", "n": 10,
		"rise": 1.9, "fill": "g.day", "fill_d": 0.7, "shut": true}), o)
	k.wall("cream", Vector2(-HX, 0), Vector2(-HX, -LZ), T, 0.0, TOP, WIN.map(func(q: float) -> Dictionary: return {"s": -q, "w": 3.0, "h": 4.6, "head": "step", "n": 6,
		"rise": 1.8, "fill": "sand", "fill_d": 0.6, "nosill": true}), o)
	k.wall("cream", Vector2(-HX, -LZ), Vector2(HX, -LZ), T, 0.0, TOP, [{"s": HX, "w": 2.6, "h": 6.2, "head": "step", "n": 7, "rise": 2.2, "fill": "dark", "fill_d": 0.7, "nosill": true}], o)
	# ---- piers between the bays, a string course over them, a coffer that steps in to the ceiling
	for q: float in [-1.6, -7.25, -12.75, -18.4]:
		for s: float in [-1.0, 1.0]:
			k.pier("ash", Vector2(s * (HX - 0.12), q), 0.0, 7.6, 0.34, 0.42, 2, 0.09)
	var round := _rect(-HX, -LZ, HX, 0)
	k.sweep("ash", round, Kit.prof_string(0.45, 0.26), 7.6, {"closed": true, "at": mid})
	k.sweep("ash", round, Kit.prof_coffer(4, 0.42, 0.28), TOP - 1.12, {"closed": true, "at": mid})
	k.flat("sand", _rect(-HX, -LZ, HX, 0), TOP, false)
	# ---- what stands in it: a table, benches in the recesses, a head in the last niche. Colliders are boxes, never the drawn mesh
	k.sb("dark", -0.75, 0.0, -14.0, 0.75, 0.12, -6.0, 0.02)
	k.bx("woods", -0.18, 0.12, -13.4, 0.18, 0.72, -6.6, 0.02)
	k.sb("woods", -0.8, 0.72, -14.1, 0.8, 0.82, -5.9, 0.02)
	for q: float in WIN:
		k.put(Parts.bench(k, 2.2), k.at(Vector3(-HX - 0.2, 0, q), PI * 0.5))
	k.sb("blk", -0.45, 0.0, -LZ - 0.55, 0.45, 1.3, -LZ + 0.15, 0.04)
	k.put(Parts.bust(k, "brz"), k.at(Vector3(0, 1.3, -LZ - 0.2), 0.0))
	z.call("bronze", "Door", Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.5)), 2.2, 3.6, {})
	# ---- light, in this order: where the day comes in, the sun, the lamps, what they throw back, what a polished floor sees
	for q: float in WIN:
		z.call("area", Vector3(HX - 0.05, 4.7, q), Vector3(-1, -0.10, 0), 1.5, 4.8, Color(0.74, 0.86, 1.0), 0.95, 15.0, {"fog": 1.4, "spec": 0.6})
	z.call("spot", Vector3(HX + 0.75, 4.6, WIN[1]) + SUN.normalized() * 80.0, Vector3(HX + 0.75, 4.6, WIN[1]), Color(1.0, 0.86, 0.62), 7.5, 130.0, 6.5,
		{"shadow": true, "att": 0.0, "edge": 0.2, "size": 0.25, "fog": 1.6, "name": "Sun"})
	z.get("cast_only").append([Transform3D(Basis.IDENTITY, Vector3(HX + 0.5, TOP * 0.5 + 6.0, -LZ * 0.5)), Vector3(0.3, 7.0, LZ + 6.0)])      # (a wall is one-sided: the sun must not come over it)
	for q: float in [-6.5, -13.5]:
		k.put(Parts.pendant(k, 4.2, 0.42, "g.lamp"), k.at(Vector3(0, TOP, q)))
		z.call("omni", Vector3(0, TOP - 5.3, q), Color(1.0, 0.78, 0.50), 1.5, 9.0, {"fog": 0.6})      # (under the lantern, never in it: its own floor would shade the room)
	z.call("spot", Vector3(0, 5.7, -LZ + 0.3), Vector3(0, 1.7, -LZ - 0.3), Color(1.0, 0.82, 0.58), 3.0, 6.0, 26.0, {"fog": 0.3, "spec": 0.8})
	z.call("bounce", Vector3(0, TOP * 0.5, -LZ * 0.5), Vector3(HX * 2 + 3.0, TOP + 1.0, LZ + 3.0), {"energy": 0.9, "prop": 0.6})
	z.call("probe", Vector3(0, TOP * 0.5, -LZ * 0.5), Vector3(HX * 2 + 0.4, TOP, LZ + 0.4), {"off": Vector3(0, -2.6, 0), "far": 40.0})
	z.call("dust", Vector3(0, 4.0, -LZ * 0.5), Vector3(HX * 1.8, 7.0, LZ * 0.9), 220, Color(1.0, 0.92, 0.76), 0.012)
	# ---- something to do
	z.call("use", Vector3(0, 0.9, -5.7), "Knock on the table", func(_ctx: Dictionary) -> bool:
		host.call("sound", "chime", z.global_transform * Vector3(0, 0.9, -5.7), 1.0)
		host.call("toast", "It answers", "Somebody else, a long time ago, wanted to know as well.", 5.0)
		return true, {"reach": 2.6})


static func _rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])
