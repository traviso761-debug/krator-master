extends RefCounted
## THE OUTSIDES of the citadel's houses, always drawn, wherever one stands (2026-12-24). The rooms are drawn zone by zone when one is near them (cd_z_<id>.gd);
## what is here is what those rooms look like from the grounds, from one another and from the hills. The windows and doors come from the rooms themselves
## (cd_shell.gd `behind`, data/panes.json).
const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const PARTS := ["palace", "dome", "court", "temple", "gov", "bath", "vizier", "envoys", "guard", "harem", "tower"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	for p: String in PARTS:
		(load("res://citadel/cd_shell_%s.gd" % p) as Script).call("draw", z)
	_stand_ins(z)


## what is seen from afar through a side that is open, while the rooms themselves are put away (cd_zone.gd `stand_in`): the zone's own arcade, and behind it a
## wall of its colour
static func _stand_ins(z: Node3D) -> void:
	var k: Cd = z.stand_in("waiting")
	k.push(Plan.frame("waiting"))
	(load("res://citadel/cd_z_waiting.gd") as Script).call("open_side", k)
	k.flat("trav.f", Cd.rect2(-21.3, -25.9, -17.7, 26.5), -0.01)
	k.flat("wal", Cd.rect2(-21.3, -25.9, -17.7, 26.5), 6.0, false)
	k.on_wall(v2(-17.7, -25.9), v2(-17.7, 26.5), v2(-40, 0), 0.0)
	for q: Array in [["basp", 0.0, 0.14], ["haft", 0.14, 1.5], ["trav", 1.5, 1.6], ["ta.#a98c62", 1.6, 4.7], ["ink.s", 4.7, 5.35], ["ta.#a98c62", 5.35, 6.0]]:
		k.skin(q[0], 0.0, 52.4, q[1], q[2])
	for x: float in [44.5, 28.5, 4.9]:      # (three doorways, and it is dark in there)
		k.plate("trav", Cd.moved(Cd.outline("persian", 2.9, 3.8, 10), v2(x, 0.0)), 0.02)
		k.plate("beam.k", Cd.moved(Cd.outline("persian", 2.6, 3.6, 10), v2(x, 0.0)), 0.04)
	k.pop()
	k.pop()
	k = z.stand_in("feast")
	k.push(Plan.frame("feast"))
	(load("res://citadel/cd_z_feast.gd") as Script).call("open_side", k)
	k.flat("cu.#8a5a48", Cd.rect2(16.0, -20.4, 20.9, 20.0), -0.01)
	k.flat("smok.w", Cd.rect2(16.0, -20.4, 20.9, 20.0), 9.0, false)
	k.on_wall(v2(16.0, -20.4), v2(16.0, 20.0), v2(40, 0), 0.0)
	for q: Array in [["basp", 0.0, 0.42], ["reda", 0.42, 4.55], ["andf", 4.55, 5.45], ["reda", 5.45, 9.0]]:
		k.skin(q[0], 0.0, 40.4, q[1], q[2])
	for x: float in [12.0, 28.0]:
		k.plate("rosso", Cd.moved(Cd.outline("step", 3.0, 4.6, 6), v2(x, 0.0)), 0.02)
		k.plate("beam.k", Cd.moved(Cd.outline("step", 2.4, 4.0, 6), v2(x, 0.0)), 0.04)
	k.pop()
	k.pop()
	k = z.stand_in("temple")
	k.push(Plan.frame("temple"))
	(load("res://citadel/cd_z_temple.gd") as Script).call("from_afar", k)
	k.pop()
	(load("res://citadel/cd_shell_vizier.gd") as Script).call("stand_in", z.stand_in("vizier"))
	(load("res://citadel/cd_shell_envoys.gd") as Script).call("stand_in", z.stand_in("envoys"))
	(load("res://citadel/cd_shell_guard.gd") as Script).call("stand_in", z.stand_in("guard"))
	(load("res://citadel/cd_shell_harem.gd") as Script).call("stand_in", z.stand_in("harem"))
	(load("res://citadel/cd_shell_tower.gd") as Script).call("stand_in", z.stand_in("tower"))
	k = z.stand_in("cups")
	k.push(Plan.frame("cups"))
	for j in 7:
		k.lathe_at(["cu.wh", "cu.gy"][j % 2], v2(0.7, -10.4), PackedVector2Array([v2(1.6 + 1.7 * j, 0.0), v2(3.3 + 1.7 * j, 0.0)]), 48)
	k.flat("cu.wh", Cd.rect2(-16.0, -22.0, 15.0, 1.0), -0.02)
	k.flat("wa.black", Cd.ring(8, 3.4, v2(0.7, -10.4), PI / 8), 0.4)
	k.pop()
	k = z.stand_in("dome")
	k.push(Plan.frame("dome"))
	k.flat("blk", Cd.rect2(-8.0, -20.0, 8.0, 6.0), -0.01)
	for j in 8:
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 4.0 - 3.0 * j)))
		k.plate(["blk", "cal"][j % 2], Cd.grow(Cd.outline("persian", 5.0 + 1.4 * j, 8.0 + 1.5 * j, 12), 0.7, false), 0.0)
		k.pop()
	k.pop()
