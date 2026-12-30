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
	# Watertight sunken trackbed floor (`y = -0.55 m`, widened 1.2 m past outer walls — ZERO floor-wall light leaks!)
	k.sb("sb.ash", -L_st - 1.2, -1.25, -HW - 1.2, 1.2, -0.55, HW + 1.2, 0.0)
	# Centre wide freight platform (`z = -5.5 .. +5.5`), north platform (`z = -24.8 .. -11.5`), south serai platform (`z = +11.5 .. +24.8`)
	k.sb("sb.f.trav", -L_st - 0.8, -0.55, -5.5, 0.8, 0.0, 5.5, 0.02)
	k.sb("sb.f.trav", -L_st - 0.8, -0.55, -HW - 0.8, 0.8, 0.0, -11.5, 0.02)
	k.sb("sb.f.trav", -L_st - 0.8, -0.55, 11.5, 0.8, 0.0, HW + 0.8, 0.02)
	# Real Steel Rail Tracks, Timber Sleepers & Heavy Iron Buffer Stops in BOTH sunken trackbeds!
	for tz: float in [-8.5, 8.5]:
		for roff: float in [-1.05, 1.05]:
			k.bx("sb.iron", -L_st + 2.0, -0.52, tz + roff - 0.07, -1.0, -0.34, tz + roff + 0.07, 0.005)
		for si in 38:
			var sx := -2.0 - float(si) * 2.0
			k.bx("sb.beam", sx - 0.14, -0.56, tz - 1.55, sx + 0.14, -0.46, tz + 1.55, 0.006)
		# Heavy iron buffer stop at the west dead-end of each track
		k.bx("sb.girder", -L_st + 1.4, -0.55, tz - 1.6, -L_st + 2.4, 0.75, tz + 1.6, 0.015)
	# Timber cross-walkways bridging platforms across the sunken trackbeds at x = -12, -42, -72
	for bx: float in [-12.0, -42.0, -72.0]:
		k.sb("sb.timber", bx - 2.2, -0.55, -11.6, bx + 2.2, 0.0, -5.4, 0.01)
		k.sb("sb.timber", bx - 2.2, -0.55, 5.4, bx + 2.2, 0.0, 11.6, 0.01)

	# Outer watertight walls (`y = -1.1 .. H + 0.6`) & vaulted ceiling
	k.wall("sb.anc.conc", Vector2(0.8, -HW), Vector2(-L_st - 0.8, -HW), 0.85, -1.1, H + 0.6, [], {"at": Vector2(-40.0, 0.0)})
	k.wall("sb.wash.warm", Vector2(-L_st - 0.8, HW), Vector2(0.8, HW), 0.85, -1.1, H + 0.6, [], {"at": Vector2(-40.0, 0.0)})
	# East wall open toward Lobby (`x = 0.0`, 6.5 m passage)
	k.wall("sb.anc.conc", Vector2(0.0, HW + 0.8), Vector2(0.0, -HW - 0.8), 0.75, -1.1, H + 0.6, [
		{"s": HW + 0.8, "w": 6.8, "h": 6.2, "y": 0.0, "head": "flat"}
	], {"at": Vector2(-40.0, 0.0), "revkey": "sb.sand"})
	# Ceiling vault & dead black light strips
	k.bx("sb.anc", -L_st - 1.2, H, -HW - 1.2, 1.2, H + 0.8, HW + 1.2, 0.0)
	for ri in 7:
		var rx := -6.0 - float(ri) * 11.2
		J.column(k, Vector3(rx, 0.0, -5.1), H, 0.45, "girder", true)
		J.column(k, Vector3(rx, 0.0, 5.1), H, 0.45, "girder", true)
		k.bx("sb.anc.conc", rx - 0.55, H - 1.4, -HW, rx + 0.55, H, HW, 0.02)
		k.bx("sb.anc.dead", rx - 3.6, H - 0.08, -0.22, rx + 3.6, H, 0.22, 0.0)

	# Caravan Camps & Serai Front on Platforms (3D coal-heaped braziers, benches, stacked trade crates, hanging platform lanterns!)
	for ci in 3:
		var cx := -18.0 - float(ci) * 24.0
		# Heavy cast-iron caravan brazier with chunky 3D charcoal + glowing ember heap (never a flat disc!)
		k.push(k.at(Vector3(cx, 0.0, 1.8)))
		k.lathe("sb.iron", PackedVector2Array([Vector2(0, 0), Vector2(0.48, 0), Vector2(0.36, 0.36), Vector2(0.62, 0.62), Vector2(0.54, 0.68), Vector2(0.46, 0.50), Vector2(0, 0.46)]), 16)
		for ei in 7:
			var ea := float(ei) * TAU / 7.0
			var er := 0.16 if ei < 5 else 0.04
			k.bx("sb.coals" if ei % 2 == 0 else "sb.char", cos(ea) * er - 0.13, 0.48, sin(ea) * er - 0.13, cos(ea) * er + 0.13, 0.66 + float(ei % 3) * 0.06, sin(ea) * er + 0.13, 0.035)
		k.sol_cyl(Vector3.ZERO, 0.62, 0.74)
		k.pop()
		# Raised firelight illuminating vaulted trusses & sunken rail tracks cleanly!
		var fl: Light3D = z.call("omni", Vector3(cx, 1.65, 1.8), Color(1.0, 0.56, 0.20), 3.6, 26.0, {"shadow": false, "att": 1.32})
		z.call("lit", fl, "always")
		# Overhead hanging brass oil lantern along the railway truss illuminating roof ribs & railbeds!
		var hl_o := J.lantern(k, Vector3(cx, 7.2, -5.8), 2.4, "flame")
		z.call("lit", z.call("omni", hl_o, Color(1.0, 0.74, 0.42), 2.2, 24.0, {"att": 1.28}), "always")
		J.bench(k, Vector3(cx - 2.2, 0.0, 2.2), 0.3)
		J.bench(k, Vector3(cx + 2.2, 0.0, 1.4), -0.4)
		J.strongbox(k, Vector3(cx + 1.8, 0.0, -3.1), 0.25, 1.05, 0.60, 0.62)
		J.strongbox(k, Vector3(cx + 1.8, 0.62, -3.1), 0.42, 0.80, 0.48, 0.48)
		J.rope_coil(k, Vector3(cx - 1.5, 0.0, -2.9), 0.6, "sb.rope.m")
		if ci == 0:
			J.bean_sack(k, Vector3(cx - 2.4, 0.0, -2.5), 0.9)

	# Real Recessed Caravanserai Alcove Stalls along South Platform (z = +18..+23.5, dark interiors, woven awnings, warm lanterns!)
	for si in 4:
		var sx := -14.0 - float(si) * 16.5
		k.push(k.at(Vector3(sx, 0.0, 21.6), PI))
		k.sb("sb.wood.d", -3.4, 0.0, -2.0, -2.8, 4.4, 2.0, 0.01)
		k.sb("sb.wood.d", 2.8, 0.0, -2.0, 3.4, 4.4, 2.0, 0.01)
		k.sb("sb.scorch", -3.2, 0.0, -2.0, 3.2, 4.4, -1.6, 0.0)
		k.sb("sb.wash", -3.4, 4.2, -2.0, 3.4, 4.8, 2.2, 0.01)
		k.bx("sb.stripe", -3.2, 3.2, 2.0, 3.2, 3.65, 3.2, 0.012)
		J.trestle_table(k, Vector3(0.0, 0.0, 1.2), 0.0, 2.4, 0.85, 0.80)
		J.bean_sack(k, Vector3(-1.8, 0.0, 1.3), 0.4)
		k.pop()
		var so := J.lantern(k, Vector3(sx, 3.1, 18.8), 0.65, "flame")
		if si % 2 == 0:
			z.call("lit", z.call("omni", so, Color(1.0, 0.70, 0.34), 2.3, 16.0, {"att": 1.35}), "always")

	# ================================================================== 2. THE LAST LAMP BORDER (x = -79.7 m) & CRUSHED-END DELVE #1
	# Watertight collapse bulkhead wall (`y = -1.1 .. H + 0.6`) separating Standing Hall from Crushed End!
	k.wall("sb.scorch", Vector2(-L_st, -HW - 0.8), Vector2(-L_st, HW + 0.8), 1.2, -1.1, H + 0.6, [
		{"s": HW + 0.8, "w": 3.4, "h": 3.2, "y": 0.0, "head": "flat"}
	], {"at": Vector2(-40.0, 0.0), "back": true, "backkey": "sb.anc.conc", "revkey": "sb.iron"})
	# Tended Last Lamp & unique Crushed-End Xanadui Plaque right at the breach jamb!
	var tl_o := J.wall_lamp(k, Vector3(-L_st + 0.65, 2.35, -3.2), PI * 0.5, "flame")
	var tl_l: Light3D = z.call("omni", tl_o, Color(1.0, 0.70, 0.32), 3.1, 16.5, {"shadow": true, "att": 1.35, "name": "LastLamp_Terminus"})
	z.call("lit", tl_l, "always")
	J.plaque(k, "sb.sign.lastlamp.term", Vector3(-L_st + 0.66, 2.35, 3.2), PI * 0.5, 1.85, 0.72)

	# ---- CRUSHED END PART 1: Under the Fallen Hull (x = -79.7 .. -98.0 m, 100% watertight & genuinely wrecked!) ----
	k.sb("sb.f.ash", -99.0, -0.55, -11.2, -L_st - 0.04, 0.0, 11.2, 0.0)
	k.bx("sb.iron", -L_st - 0.14, 0.0, -2.8, -L_st + 0.14, 0.018, 2.8, 0.004)
	# Visible spilled rubble chunks & splintered beams right at the threshold + dim salvaged wreck lantern inside!
	for rbi in 5:
		var rx0 := -L_st - 1.4 - float(rbi) * 1.8
		var rz0 := (-2.1 if rbi % 2 == 0 else 2.2) + float(rbi - 2) * 0.25
		k.push(k.at(Vector3(rx0, 0.0, rz0), float(rbi) * 0.9))
		k.bx("sb.anc.conc", -0.65, 0.0, -0.52, 0.65, 0.58 + float(rbi % 2) * 0.35, 0.52, 0.06)
		k.bx("sb.char", -1.2, 0.25, -0.10, 1.1, 0.44, 0.10, 0.015)
		k.pop()
	var wr_o := J.wall_lamp(k, Vector3(-L_st - 4.2, 1.55, -3.6), 0.0, "flame")
	z.call("lit", z.call("omni", wr_o, Color(1.0, 0.64, 0.28), 1.8, 15.0, {"att": 1.38}), "always")
	k.wall("sb.scorch", Vector2(-L_st + 0.6, -10.0), Vector2(-131.5, -10.0), 0.9, -3.4, 6.2, [], {"at": Vector2(-105.0, 0.0)})
	k.wall("sb.scorch", Vector2(-131.5, 10.0), Vector2(-L_st + 0.6, 10.0), 0.9, -3.4, 6.2, [], {"at": Vector2(-105.0, 0.0)})
	k.wall("sb.anc.conc", Vector2(-130.5, -11.2), Vector2(-130.5, 11.2), 1.0, -3.4, 6.2, [], {"at": Vector2(-105.0, 0.0)})
	k.bx("sb.scorch", -132.0, 5.2, -11.4, -L_st + 0.8, 6.2, 11.4, 0.0)
	# Buckled fallen Ancient hull ribs, tumbled rubble blocks & shattered splintered crates!
	for fi in 4:
		var fx := -84.0 - float(fi) * 4.2
		k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(28.0 if fi % 2 == 0 else -24.0)), Vector3(fx, 3.2, 0.0)))
		k.bx("sb.scorch", -0.55, -0.45, -10.5, 0.55, 0.45, 10.5, 0.03)
		k.pop()
		# Slumped rubble boulders & broken timber joists flanking the crawl path
		k.push(k.at(Vector3(fx - 1.2, 0.0, 4.4 if fi % 2 == 0 else -4.6), float(fi) * 0.7))
		k.bx("sb.anc.conc", -1.4, 0.0, -1.1, 1.4, 1.05, 1.1, 0.09)
		k.bx("sb.char", -1.8, 0.8, -0.18, 1.6, 1.12, 0.18, 0.02)
		k.pop()

	# ---- CRUSHED END PART 2: The Shifting Ribs (x = -98.5 .. -116.5 m) ----
	k.sb("sb.anc.conc", -117.5, -0.60, -11.2, -97.5, 0.0, -3.4, 0.02)
	k.sb("sb.f.ash", -117.5, -3.4, -11.2, -97.5, -2.6, 11.2, 0.0)
	k.push(k.at(Vector3(-102.0, -2.6, -3.2), 0.0))
	k.stair("sb.sand", 0.0, 0.0, 0.0, 2.0, 2.6 / 12.0, 0.30, 12)
	k.pop()
	var shift_k := Kit.new()
	shift_k.sb("sb.crust", -9.0, -0.24, -3.1, 9.0, 0.0, 3.1, 0.015)
	var shift_node: Node3D = z.call("mover", "ShiftingRibSpan", shift_k, Transform3D(Basis.IDENTITY, Vector3(-107.0, 0.0, 0.0)), true)
	if z.get("host") != null and z.get("host").get("delve") != null:
		z.get("host").get("delve").call("register_crust_visual", "trm_shifting_ribs", shift_node, Vector3(-102.0, -2.45, 0.0), "terminus")
	z.call("dust", Vector3(-105.0, 2.4, 0.0), Vector3(14.0, 4.4, 5.2), 110, Color(0.92, 0.90, 0.86), 0.016)
	J.chalk_mark(k, Vector3(-98.0, 1.45, -3.5), 0.0, 1)

	# ---- CRUSHED END PART 3: The Carters' Carriage (`trm.locker`, x = -116.5 .. -130.5 m — watertight & detailed!) ----
	k.sb("sb.flag", -131.5, -0.60, -11.2, -116.0, 0.0, 11.2, 0.0)
	# Dead rails extending under the pinned freight carriage!
	for roff: float in [-1.15, 1.15]:
		k.bx("sb.iron", -130.0, 0.0, roff - 0.07, -116.5, 0.14, roff + 0.07, 0.005)
	# Detailed riveted Ancient freight carriage with bogie wheels, framed windows, pried locker & warm salvage interior!
	k.push(k.at(Vector3(-124.5, 0.0, 0.0), deg_to_rad(8.0)))
	# Heavy cast-iron bogie trucks, cross-axles & flanged wheels resting squarely on the steel rails!
	for bx_t: float in [-2.6, 2.6]:
		k.bx("sb.girder", bx_t - 0.95, 0.16, -1.65, bx_t + 0.95, 0.42, 1.65, 0.015)
		for ox: float in [-0.55, 0.55]:
			k.bx("sb.iron", bx_t + ox - 0.08, 0.14, -1.78, bx_t + ox + 0.08, 0.30, 1.78, 0.01)
			for wz: float in [-1.52, 1.52]:
				k.bx("sb.iron", bx_t + ox - 0.34, 0.0, wz - 0.16, bx_t + ox + 0.34, 0.52, wz + 0.16, 0.04)
	# Heavy end coupling buffer plates resting above track centerline
	for ex: float in [-4.52, 4.52]:
		k.bx("sb.iron", ex - 0.12, 0.28, -0.95, ex + 0.12, 0.64, 0.95, 0.012)
	k.sb("sb.anc.dark", -4.4, 0.36, -2.35, 4.4, 0.68, 2.35, 0.02)     # heavy carriage chassis deck
	k.sb("sb.anc", -4.3, 0.68, -2.30, 4.3, 2.95, -2.05, 0.015)         # far side bulkhead
	# Front carriage side pierced by framed windows + wide pried-open freight locker doorway!
	k.sb("sb.anc", -4.3, 0.68, 2.05, -1.6, 2.95, 2.30, 0.015)
	k.sb("sb.anc", 1.6, 0.68, 2.05, 4.3, 2.95, 2.30, 0.015)
	k.sb("sb.anc", -4.3, 2.65, 2.05, 4.3, 2.95, 2.30, 0.015)
	# Curved ribbed roof + bronze waist belts ONLY on solid side walls (ZERO floating bar across open front!)
	k.sb("sb.anc.dark", -4.5, 2.95, -2.42, 4.5, 3.28, 2.42, 0.04)
	k.bx("sb.brz", -4.45, 1.72, -2.38, 4.45, 1.84, -2.02, 0.008)
	k.bx("sb.brz", -4.45, 1.72, 2.02, -1.58, 1.84, 2.38, 0.008)
	k.bx("sb.brz", 1.58, 1.72, 2.02, 4.45, 1.84, 2.38, 0.008)
	# Visible recessed Ancient ceiling light panel inside the carriage motivating the warm interior glow!
	k.bx("sb.anc.dark", -1.4, 2.86, -0.32, 1.4, 2.96, 0.32, 0.008)
	k.bx("sb.opal", -1.25, 2.84, -0.22, 1.25, 2.90, 0.22, 0.0)
	J.trestle_table(k, Vector3(0.0, 0.68, 0.0), 0.0, 2.2, 0.92, 0.56, "sb.wood")
	J.strongbox(k, Vector3(-2.4, 0.68, -0.3), 0.2, 1.05, 0.58, 0.58)
	J.strongbox(k, Vector3(-2.4, 1.26, -0.3), 0.35, 0.78, 0.46, 0.44)
	J.strongbox(k, Vector3(2.2, 0.68, -0.7), -0.3, 0.92, 0.52, 0.54)
	J.rope_coil(k, Vector3(2.3, 0.68, 0.5), 0.4, "sb.rope.y")
	k.pop()
	# Rubble blocks pinning the carriage rear + warm-cool skylight breach shaft illuminating the locker!
	k.bx("sb.anc.conc", -129.6, 0.0, -5.5, -127.0, 3.4, -1.6, 0.12)
	var cr_l: Light3D = z.call("omni", Vector3(-124.5, 2.4, 0.2), Color(0.92, 0.84, 0.70), 2.4, 15.0, {"att": 1.32})
	z.call("lit", cr_l, "always")

	# Power-of-two VoxelGI & ReflectionProbe
	z.call("bounce", Vector3(-40.0, 7.0, 0.0), Vector3(80.0, 16.0, 48.0), {"sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 1.0})
	z.call("bounce", Vector3(-106.0, 2.8, 0.0), Vector3(48.0, 8.0, 24.0), {"more": true, "sub": VoxelGI.SUBDIV_64, "interior": true, "energy": 0.85})
	z.call("probe", Vector3(-40.0, 5.0, 0.0), Vector3(72.0, 12.0, 42.0), {"interior": true, "k": 0.95})
