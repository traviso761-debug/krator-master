extends RefCounted
## ZONE 4: THE TERMINUS HALL & CRUSHED-END DELVE #1 (2026-12-30).
## Measured shell (SHELL-AS-BUILT.md §2, K = 0.6919444):
##   - Standing Hall (`trm.hall`, x = -79.7 .. 0.0, z = -23.5 .. +23.5, h = 14.0 m):
##       Three raised stone platforms, sunk derelict rail beds, caravan braziers & campfires,
##       caravanserai facade along the south wall, and the Tended Last Lamp at x = -78.5 m.
##   - Crushed-End Delve #1 (`trm.crushed_1`, `trm.crushed_2`, `trm.locker`, x = -79.7 .. -130.5 m):
##       Buckled Ancient roof ribs slanted over the platforms, shifting-slab floor span (130 kg limit,
##       wired to SbiDelve!) with white plaster dust trickle tell + solid north sleeper bypass,
##       leading to the pinned Carters' Carriage holding the Waybill (paymaster stove margin note) & Brass Stamp.

const Kit := preload("res://sanctum/sn_kit.gd")
const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const J := preload("res://strongbow/inside/sbi_joiner.gd")

const KEYS := ["brz", "wood", "iron", "parch"]

const NOTES := [
	{
		"id": "trm.platforms", "kind": "look", "name": "The Dead Line Platforms",
		"p": Vector3(-24.0, 1.4, 0.0), "reach": 4.0, "say": "Look along the sunken freight beds",
		"title": "Where the Line Stopped",
		"body": "Three straight travertine platforms stretching eighty metres under pale Ancient arches, built for iron trains that have not rolled in a thousand years. Today yak drivers pitch wool tents between the bollards and boil tea over dung braziers.",
	},
	{
		"id": "trm.lastlamp", "kind": "look", "name": "The Last Lamp of the Terminus",
		"p": Vector3(-78.4, 2.2, -3.4), "reach": 3.8, "say": "Look past the Last Lamp into the wreck",
		"title": "Beyond the Platforms",
		"body": "The serai sweepers trim this lantern at dusk and never step one pace past the iron jamb. Ahead, the west end of the vault sheared down onto the carriages; only dry chalk dust and a hollow draught come back out.",
	},
	{
		"id": "trm.dust_tell", "kind": "look", "name": "Trickle of Plaster Dust",
		"p": Vector3(-97.5, 1.4, 0.0), "reach": 3.8, "say": "Watch the dust trickling from the buckled ribs",
		"title": "Shifting Slabs",
		"body": "A thin pale thread of plaster dust sifts continuously out of the buckled joint overhead onto the cracked centre boards. Along the north wall the original stone sleeper curb still sits solid on bedrock.",
	},
	{
		"id": "trm.locker_note", "kind": "look", "name": "The Carters' Carriage",
		"p": Vector3(-124.0, 1.4, 0.0), "reach": 3.8, "say": "Examine the pinned freight carriage",
		"title": "The Last Car on the South Line",
		"body": "Half-buried beneath a collapsed concrete arch, its iron locker door pried half open by an old crowbar that snapped inside the hasp. Inside lie a bundled oiled-cloth waybill and a heavy cast brass freight stamp.",
	},
]

const LIES := [
	["carter_ledger", -124.8, 0.85, -0.6, 15.0, "the carters' oiled-cloth waybill inside the locker"],
	["brass_seal", -124.6, 0.85, 0.7, 80.0, "a cast bronze Terminus freight stamp (4.5 kg)"],
]


static func materials(mats: Object) -> void:
	SbiMats.materials(mats)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var L_st := SbiPlan.TERM_STAND_LEN     # 79.7 m (x = -79.7 .. 0.0)
	var HW := SbiPlan.TERM_HALF_W          # 24.0 m (z = -24.0 .. +24.0)
	var H := 14.0

	z.set_meta("start", [Vector3(-6.0, 0.15, 0.0), 90.0])

	# ================================================================== 1. STANDING TERMINUS HALL (x = -79.7 .. 0.0)
	# Sunken trackbed floor (`y = -0.55 m`) & 3 raised stone platforms (`y = 0.0 m`)!
	k.sb("sb.flag", -L_st, -1.0, -HW, 0.0, -0.55, HW, 0.0)
	# Centre wide freight platform (`z = -5.5 .. +5.5`), north platform (`z = -23.5 .. -11.5`), south serai platform (`z = +11.5 .. +23.5`)
	k.sb("sb.f.trav", -L_st, -0.55, -5.5, 0.0, 0.0, 5.5, 0.02)
	k.sb("sb.f.trav", -L_st, -0.55, -HW + 0.5, 0.0, 0.0, -11.5, 0.02)
	k.sb("sb.f.trav", -L_st, -0.55, 11.5, 0.0, 0.0, HW - 0.5, 0.02)
	# Timber cross-walkways bridging platforms across the sunken trackbeds at x = -12, -42, -72
	for bx: float in [-12.0, -42.0, -72.0]:
		k.sb("sb.timber", bx - 2.2, -0.55, -11.6, bx + 2.2, 0.0, -5.4, 0.01)
		k.sb("sb.timber", bx - 2.2, -0.55, 5.4, bx + 2.2, 0.0, 11.6, 0.01)

	# Outer walls, vaulted ceiling & 7 transverse Pale Ancient concrete ribs
	k.wall("sb.anc.conc", Vector2(0.0, -HW), Vector2(-L_st, -HW), 0.7, -0.55, H, [], {"at": Vector2(-40.0, 0.0)})
	k.wall("sb.wash.warm", Vector2(-L_st, HW), Vector2(0.0, HW), 0.7, -0.55, H, [], {"at": Vector2(-40.0, 0.0)})
	# East wall open toward Lobby (`x = 0.0`, 6.5 m passage)
	k.wall("sb.anc.conc", Vector2(0.0, HW), Vector2(0.0, -HW), 0.65, 0.0, H, [
		{"s": HW, "w": 6.8, "h": 6.2, "y": 0.0, "head": "flat"}
	], {"at": Vector2(-40.0, 0.0), "revkey": "sb.sand"})
	# Ceiling vault & dead black light strips
	k.bx("sb.anc", -L_st, H, -HW, 0.0, H + 0.6, HW, 0.0)
	for ri in 7:
		var rx := -6.0 - float(ri) * 11.2
		J.column(k, Vector3(rx, 0.0, -5.1), H, 0.45, "girder", true)
		J.column(k, Vector3(rx, 0.0, 5.1), H, 0.45, "girder", true)
		k.bx("sb.anc.conc", rx - 0.55, H - 1.4, -HW, rx + 0.55, H, HW, 0.02)
		k.bx("sb.anc.dead", rx - 3.6, H - 0.08, -0.22, rx + 3.6, H, 0.22, 0.0)

	# Caravan Camps & Serai Front on Platforms (braziers, benches, bean sacks, strongboxes)
	for ci in 3:
		var cx := -18.0 - float(ci) * 24.0
		# Glowing iron brazier on centre platform
		k.push(k.at(Vector3(cx, 0.0, 1.8)))
		k.lathe("sb.iron", PackedVector2Array([Vector2(0, 0), Vector2(0.45, 0), Vector2(0.32, 0.35), Vector2(0.58, 0.62), Vector2(0.52, 0.66), Vector2(0, 0.48)]), 14)
		k.bx("sb.coals", -0.34, 0.46, -0.34, 0.34, 0.60, 0.34, 0.03)
		k.sol_cyl(Vector3.ZERO, 0.58, 0.72)
		k.pop()
		var fl: Light3D = z.call("omni", Vector3(cx, 1.05, 1.8), Color(1.0, 0.54, 0.18), 2.8, 17.5, {"shadow": ci == 1, "att": 1.38})
		z.call("lit", fl, "always")
		J.bench(k, Vector3(cx - 2.1, 0.0, 2.2), 0.3)
		J.bench(k, Vector3(cx + 2.1, 0.0, 1.4), -0.4)
		J.bean_sack(k, Vector3(cx - 1.4, 0.0, -2.6), 0.6)
		J.strongbox(k, Vector3(cx + 1.6, 0.0, -2.8), 0.2)

	# Serai arcade front along South Platform (z = +18.5)
	for si in 4:
		var sx := -14.0 - float(si) * 16.5
		J.cholet_arch(k, Vector3(sx, 0.0, 19.5), PI, 4.6, 0.0, 4.6, 0.5, "sb.wash", "sb.teal")
		var so := J.lantern(k, Vector3(sx, 3.6, 17.5), 0.85, "flame")
		if si % 2 == 0:
			z.call("lit", z.call("omni", so, Color(1.0, 0.70, 0.34), 2.0, 15.0, {"att": 1.35}), "always")

	# ================================================================== 2. THE LAST LAMP BORDER (x = -79.7 m) & CRUSHED-END DELVE #1
	# Collapse bulkhead wall separating Standing Hall from Crushed End with a 3.2 m ragged breach!
	k.wall("sb.scorch", Vector2(-L_st, -HW), Vector2(-L_st, HW), 1.1, -0.55, H, [
		{"s": HW, "w": 3.4, "h": 3.2, "y": 0.0, "head": "flat"}
	], {"at": Vector2(-40.0, 0.0), "back": true, "backkey": "sb.anc.conc", "revkey": "sb.iron"})
	# Tended Last Lamp & Xanadui Plaque right at the breach jamb!
	var tl_o := J.wall_lamp(k, Vector3(-L_st + 0.65, 2.35, -3.2), PI * 0.5, "flame")
	var tl_l: Light3D = z.call("omni", tl_o, Color(1.0, 0.70, 0.32), 2.9, 15.0, {"shadow": true, "att": 1.35, "name": "LastLamp_Terminus"})
	z.call("lit", tl_l, "always")
	J.plaque(k, "sb.sign.lastlamp", Vector3(-L_st + 0.62, 2.35, 3.2), PI * 0.5, 1.65, 0.65)

	# ---- CRUSHED END PART 1: Under the Fallen Hull (x = -79.7 .. -98.0 m) ----
	k.sb("sb.f.ash", -98.5, -0.45, -10.0, -L_st, 0.0, 10.0, 0.0)
	k.wall("sb.scorch", Vector2(-L_st, -10.0), Vector2(-130.5, -10.0), 0.6, 0.0, 5.4, [], {"at": Vector2(-105.0, 0.0)})
	k.wall("sb.scorch", Vector2(-130.5, 10.0), Vector2(-L_st, 10.0), 0.6, 0.0, 5.4, [], {"at": Vector2(-105.0, 0.0)})
	k.wall("sb.anc.conc", Vector2(-130.5, -10.0), Vector2(-130.5, 10.0), 0.8, 0.0, 5.4, [], {"at": Vector2(-105.0, 0.0)})
	k.bx("sb.scorch", -130.5, 5.2, -10.2, -L_st, 5.8, 10.2, 0.0)
	# Slanted fallen Ancient hull ribs leaning across the crawlspace!
	for fi in 4:
		var fx := -84.0 - float(fi) * 4.2
		k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(28.0 if fi % 2 == 0 else -24.0)), Vector3(fx, 3.2, 0.0)))
		k.bx("sb.anc", -0.55, -0.45, -10.5, 0.55, 0.45, 10.5, 0.03)
		k.pop()

	# ---- CRUSHED END PART 2: The Shifting Ribs (x = -98.5 .. -116.5 m) ----
	# Solid North Sleeper Skirt Bypass (`z = -9.6 .. -3.4`, safe at any load!) + Sunken Debris Pit (`y = -2.6 m`) under centre span
	k.sb("sb.anc.conc", -117.0, -0.50, -9.6, -98.0, 0.0, -3.4, 0.02)
	k.sb("sb.f.ash", -117.0, -3.0, -3.5, -98.0, -2.6, 9.6, 0.0)
	# Climb-out stepped rubble ramp back up to north skirt from debris pit (never softlocks!)
	k.push(k.at(Vector3(-102.0, -2.6, -3.2), 0.0))
	k.stair("sb.sand", 0.0, 0.0, 0.0, 2.0, 2.6 / 12.0, 0.30, 12)
	k.pop()
	# Weight-breaking shifting floor span (`trm_shifting_ribs`, 130 kg limit, registered with SbiDelve!)
	var shift_k := Kit.new()
	shift_k.sb("sb.crust", -9.0, -0.24, -3.1, 9.0, 0.0, 3.1, 0.015)
	var shift_node: Node3D = z.call("mover", "ShiftingRibSpan", shift_k, Transform3D(Basis.IDENTITY, Vector3(-107.0, 0.0, 0.0)), true)
	if z.get("host") != null and z.get("host").get("delve") != null:
		z.get("host").get("delve").call("register_crust_visual", "trm_shifting_ribs", shift_node, Vector3(-102.0, -2.45, 0.0), "terminus")
	# Visible Tell: trickling white plaster dust column right over the shifting slabs!
	z.call("dust", Vector3(-105.0, 2.4, 0.0), Vector3(14.0, 4.4, 5.2), 110, Color(0.92, 0.90, 0.86), 0.016)
	J.chalk_mark(k, Vector3(-98.0, 1.45, -3.5), 0.0, 1)

	# ---- CRUSHED END PART 3: The Carters' Carriage (`trm.locker`, x = -116.5 .. -130.0 m) ----
	k.sb("sb.flag", -130.2, -0.50, -9.6, -116.5, 0.0, 9.6, 0.0)
	# Pinned steel-ribbed Ancient freight carriage & open locker table!
	k.push(k.at(Vector3(-124.5, 0.0, 0.0), deg_to_rad(8.0)))
	k.sb("sb.girder", -4.2, 0.0, -2.4, 4.2, 0.35, 2.4, 0.02)
	k.sb("sb.girder", -4.2, 0.35, -2.4, 4.2, 2.85, -2.15, 0.015)
	k.sb("sb.girder", -4.2, 0.35, 2.15, 4.2, 2.85, 2.4, 0.015)
	k.sb("sb.anc.dark", -4.2, 2.85, -2.4, 4.2, 3.15, 2.4, 0.02)
	J.trestle_table(k, Vector3(0.0, 0.35, 0.0), 0.0, 2.0, 0.9, 0.50, "sb.wood.d")
	J.strongbox(k, Vector3(-2.4, 0.35, 0.0), 0.2)
	k.pop()
	# Faint cool skylight crack seeping down through the crushed hull onto the Carters' Carriage
	var cr_l: Light3D = z.call("omni", Vector3(-124.5, 3.6, 0.0), Color(0.76, 0.84, 0.92), 1.65, 16.0, {"att": 1.38})
	z.call("lit", cr_l, "always")

	# Power-of-two VoxelGI & ReflectionProbe
	z.call("bounce", Vector3(-40.0, 7.0, 0.0), Vector3(80.0, 16.0, 48.0), {"sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 1.0})
	z.call("bounce", Vector3(-106.0, 2.8, 0.0), Vector3(48.0, 8.0, 24.0), {"more": true, "sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 0.85})
	z.call("probe", Vector3(-40.0, 5.0, 0.0), Vector3(72.0, 12.0, 42.0), {"interior": true, "k": 0.95})
