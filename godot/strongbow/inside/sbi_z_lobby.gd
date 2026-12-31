extends RefCounted
## ZONE 3: THE GRAND LOBBY BAZAAR (FOOT, 2026-12-30).
## Measured shell (SHELL-AS-BUILT.md §2, K = 0.6919444):
##   - Round rotunda 83 m across (r = 41.5 m), central Ancient core 19.4 m across (r = 9.7 m), roof 25.8 m
##   - Translucent sand & teal stained glass west front (`sb.glass.lobby`) letting low afternoon sun paint the flags
##   - Grounded 2-storey Scrap Xanadu bazaar shops around the south & north arcs (reclaimed panels, verdigris columns, awnings)
##   - Stripe of maroon handprints round the pale Ancient core (`sb.handprints`) + [E] Lay Your Hand on the Core
##   - Electric avenue lamps ONLY along the straight west gate-to-core axis (warm flame oil lanterns everywhere else!)
##   - The Great Stair ending in mid-air 2.2 m short of First Gallery + Draw-Up Timber Ladder ([E] Climb Up / Down)
##   - Toll Gate & King's Rope (black yak-hair braid worn flat on one side) + Fallen-Shaft Bowl Stall
##   - First Gallery (y = 6.23 m): Rare Devisers' Sealing Window & Board of Pictures
##   - Flooded Podium Vaults bolted floor grate (water sound beneath, kept sealed!)

const Kit := preload("res://sanctum/sn_kit.gd")
const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")
const SbiMats := preload("res://strongbow/inside/sbi_mats.gd")
const J := preload("res://strongbow/inside/sbi_joiner.gd")

const KEYS := ["brz", "wood", "iron", "parch"]

const NOTES := [
	{
		"id": "lob.hands", "kind": "look", "name": "The Stripe of Handprints",
		"p": Vector3(0.0, 1.48, 10.15), "reach": 3.4, "say": "Look at the maroon handprints on the core",
		"title": "Eight Hundred Years of Hands",
		"body": "A belt of faded ochre and maroon palm-prints circling the pale Ancient core at chest height — small hands, wide bearers' hands, overlapping until the white casing disappears beneath them. Every caravan hand coming off the Xanadu plain presses a hand here before paying the lift toll.",
	},
	{
		"id": "lob.rope", "kind": "look", "name": "The King's Rope",
		"p": Vector3(11.8, 1.35, 16.5), "reach": 3.4, "say": "Inspect the black yak-hair hoist rope",
		"title": "The King's Rope",
		"body": "Three fingers thick, braided of black yak hair from the Black Ninth's high pastures and worn glossy-flat along its running face. The toll clerks swear it has hauled every grain sack from the Lobby to Terrace Three since the last Sultan's grandfather.",
	},
	{
		"id": "lob.gap", "kind": "look", "name": "The Stair That Ends in Air",
		"p": Vector3(-16.5, 4.95, 15.8), "reach": 3.6, "say": "Look across the broken stair gap",
		"title": "Two Metres of Empty Air",
		"body": "The Ancients' white stair breaks off clean two metres short of the First Gallery — sheared away when Gihon's refugees cut the bridge during the Lizardman siege. The bazaar wardens now bridge it with a cedar draw-up ladder pulled up after dark.",
	},
	{
		"id": "lob.window", "kind": "look", "name": "The Rare Devisers' Window",
		"p": Vector3(-28.4, 7.65, 14.5), "reach": 3.5, "say": "Examine the Devisers' Board of Pictures",
		"title": "What the Devisers Pay For",
		"body": "Through the bronze grille on First Gallery sits the lower receiving window of the Rare Devisers. Pinned beside it is a varnished board of ink sketches — seamless frost cylinders, intact bronze stamps, unbroken glass cells, and stamped bullion weights — with tallies of quds chalked beneath each shape.",
	},
	{
		"id": "lob.flooded", "kind": "look", "name": "The Flooded Vault Grate",
		"p": Vector3(-13.2, 0.25, -4.5), "reach": 3.2, "say": "Listen at the iron floor grate",
		"title": "Water Under the Foot",
		"body": "Cold dark air and the slow slap of standing water rise through the bolted iron bars. The podium vaults beneath the Lobby filled from the scarp springs centuries ago; nobody opens the grate.",
	},
]

const LIES := [
	["yak_line", 13.4, 0.08, 17.6, 40.0, "a trimmed spare coil of black yak-hair King's Rope"],
]


static func materials(mats: Object) -> void:
	SbiMats.materials(mats)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var R := SbiPlan.LOBBY_R               # 41.5 m
	var RC := SbiPlan.LOBBY_CORE_R         # 9.7 m
	var H := SbiPlan.LOBBY_H               # 25.8 m
	var y_gal := 6.23

	# Start inside the west stained-glass gate looking straight down the Electric Avenue toward the Handprint Core!
	z.set_meta("start", [Vector3(0.0, 0.15, 36.2), 0.0])

	# ================================================================== 1. ROTUNDA FLOOR, ROOF & CENTRAL ANCIENT CORE
	# Widened watertight floor slab (0 .. R + 0.8 including hollow core interior for Lift L1!) & ceiling slab so ZERO outer-wall light leaks!
	k.arc("sb.f.trav", Vector2.ZERO, 0.0, R + 0.8, 0.0, TAU, 0.0, 0.55, 32, {"under": "sb.anc.conc"})
	k.arc("sb.anc.conc", Vector2.ZERO, RC - 0.5, R + 0.8, 0.0, TAU, H, 0.55, 32, {"under": "sb.anc", "solid": false})
	for si in 8:
		var a := float(si) * TAU / 8.0 + 0.39
		k.push(k.at(Vector3(cos(a) * 24.5, H - 0.12, sin(a) * 24.5), -a))
		k.bx("sb.anc.dead", -11.0, -0.06, -0.25, 11.0, 0.02, 0.25, 0.0)
		k.pop()

	# Central 19.4 m Pale Ancient Core Cylinder (`r = 9.7 m`) with open +Z Lift L1 Portal (`80..100 deg`, 3.4 m wide, 3.8 m tall!) + Maroon Handprint Frieze!
	var core_segs := 24
	for ci in core_segs:
		var ca0 := float(ci) * 360.0 / float(core_segs)
		var ca1 := float(ci + 1) * 360.0 / float(core_segs)
		var cam_d := (ca0 + ca1) * 0.5
		var cp0 := SbiPlan.polar(RC, ca0)
		var cp1 := SbiPlan.polar(RC, ca1)
		var c_len := cp0.distance_to(cp1)
		var is_lift_door := absf(cam_d - 90.0) < 9.0
		var cops := [{"s": c_len * 0.5, "w": minf(2.2, c_len * 0.88), "h": 3.6, "y": 0.0, "head": "flat"}] if is_lift_door else []
		k.wall("sb.anc", cp0, cp1, 0.42, -0.25, H + 0.4, cops, {"at": Vector2.ZERO, "back": true, "backkey": "sb.anc.conc", "revkey": "sb.brz"})
		if not is_lift_door:
			var hp0 := SbiPlan.polar(RC + 0.03, ca0)
			var hp1 := SbiPlan.polar(RC + 0.03, ca1)
			k.wall("sb.handprints", hp0, hp1, 0.04, 0.85, 2.05, [], {"at": Vector2.ZERO, "solid": false})
	for sy: float in [2.05, 6.23, 14.5, 22.0]:
		var a_start := deg_to_rad(101.0) if sy < 4.0 else 0.0
		var a_end := deg_to_rad(439.0) if sy < 4.0 else TAU
		k.arc("sb.brz", Vector2.ZERO, RC - 0.08, RC + 0.14, a_start, a_end, sy + 0.10, 0.20, 24, {"solid": false})

	# Interactive [E] Lay Your Hand on the Core (right beside the Core Lift L1 Portal)!
	z.call("use", Vector3(3.1, 1.45, RC + 0.25), "Lay your hand on the white core", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("set_flag", "lobby.handprint", true)
		h.call("toast", "A Mark on the Core", "Cool pale metal under centuries of warm ochre and maroon palms. Every trader who rides the lifts leaves one.", 5.5)
		return true, {"sub": "the bazaar's arrival custom", "reach": 3.4})

	# Interactive [E] Trade at Bazaar Provisions Stall (`lob.shop`)!
	z.call("use", Vector3(8.5, 1.15, 28.5), "Trade with Strongbow Bazaar Provisions", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		if h != null and h.has_method("open_strongbow_trade"):
			return bool(h.call("open_strongbow_trade"))
		return false, {"sub": "buy & sell beans, grain, and Oidong tea", "reach": 3.6})

	# ================================================================== 2. OUTER ROTUNDA SHELL & TRANSLUCENT STAINED WEST GLASS FRONT
	# Angles: 90 deg = +z (West front toward plain!), 180 deg = -x (North -> passage to Terminus Hall!)
	var segs := 24
	for i in segs:
		var a0 := float(i) * 360.0 / float(segs)
		var a1 := float(i + 1) * 360.0 / float(segs)
		var am := (a0 + a1) * 0.5
		var p0 := SbiPlan.polar(R, a0)
		var p1 := SbiPlan.polar(R, a1)
		var L := p0.distance_to(p1)
		if am > 45.0 and am < 135.0:
			# WEST FRONT: Translucent Sand & Teal Stained Glass Curtain Wall (`sb.glass.lobby`) with tall bronze mullions!
			var ops: Array = []
			if absf(am - 90.0) < 12.0:
				# Grand West Gate entrance (4.8 m wide, 5.2 m tall)
				ops.append({"s": L * 0.5, "w": 4.8, "h": 5.2, "y": 0.0, "head": "lancet", "rise": 1.1, "n": 5, "even": true})
			k.wall("sb.glass.lobby", p0, p1, 0.25, -0.45, H + 0.45, ops, {"at": Vector2.ZERO, "back": true, "backkey": "sb.glass.lobby", "revkey": "sb.brz"})
			J.column(k, Vector3(p0.x, 0.0, p0.y), H - 0.55, 0.42, "girder", true)
		elif am > 168.0 and am < 192.0:
			# NORTH ARCHWAY PASSAGE OPEN TO TERMINUS HALL (6.5 m wide, 6.2 m high + dark recessed vestibule so ZERO white void!)
			k.wall("sb.anc.conc", p0, p1, 0.70, -0.45, H + 0.45, [
				{"s": L * 0.5, "w": 6.5, "h": 6.2, "y": 0.0, "head": "flat"}
			], {"at": Vector2.ZERO, "revkey": "sb.sand"})
			var pm := (p0 + p1) * 0.5
			var pyaw := atan2(-(p1.y - p0.y), p1.x - p0.x)
			k.push(k.at(Vector3(pm.x, 0.0, pm.y), pyaw))
			k.bx("sb.scorch", -4.2, -0.4, -8.5, 4.2, 6.8, -7.8, 0.0)
			k.bx("sb.anc.conc", -4.2, -0.4, -8.5, -3.5, 6.8, 0.2, 0.0)
			k.bx("sb.anc.conc", 3.5, -0.4, -8.5, 4.2, 6.8, 0.2, 0.0)
			k.bx("sb.anc.conc", -4.2, 6.2, -8.5, 4.2, 6.8, 0.2, 0.0)
			k.bx("sb.flag", -4.2, -0.5, -8.5, 4.2, 0.0, 0.2, 0.0)
			k.pop()
		else:
			# Solid Ancient cliff & wing walls (watertight -0.45 .. H+0.45 + dressed pilasters capped cleanly under roof!)
			k.wall("sb.anc.conc", p0, p1, 0.70, -0.45, H + 0.45, [], {"at": Vector2.ZERO})
			if i % 2 == 0:
				var p_in := SbiPlan.polar(R - 0.55, a0)
				J.column(k, Vector3(p_in.x, 0.0, p_in.y), H - 0.55, 0.48, "girder", false)

	# Exterior West Gate Entry Terrace & Balustrade outside z = +41.5 (looking through West Gate arch sees real masonry terrace, NEVER bare sky void!)
	k.sb("sb.f.trav", -12.0, -0.55, R - 0.4, 12.0, 0.0, R + 12.5, 0.02)
	k.bx("sb.sand", -12.0, 0.0, R + 11.4, 12.0, 1.15, R + 12.4, 0.02)
	k.bx("sb.sand", -12.4, 0.0, R - 0.4, -11.4, 1.15, R + 12.4, 0.02)
	k.bx("sb.sand", 11.4, 0.0, R - 0.4, 12.4, 1.15, R + 12.4, 0.02)

	# Canonical Xanadui Bazaar Plaque above the West Gate inside the Lobby
	J.plaque(k, "sb.sign.bazaar", Vector3(0.0, 5.85, R - 0.55), PI, 3.6, 1.15)

	# ================================================================== 3. GROUNDED 2-STOREY SCRAP XANADU BAZAAR SHOPS + BUSTLING MARKET STALLS!
	var shop_angles := [18.0, 32.0, 46.0, 126.0, 140.0, 154.0]
	var shop_colors := ["sb.wash", "sb.wash.warm", "sb.red", "sb.wash", "sb.ind", "sb.wash.warm"]
	for si in shop_angles.size():
		var deg: float = shop_angles[si]
		var rad := deg_to_rad(deg)
		var sc := SbiPlan.polar(35.2, deg)
		var yaw := atan2(-cos(rad), -sin(rad))   # face inward toward the rotunda centre!
		k.push(k.at(Vector3(sc.x, 0.0, sc.y), yaw))
		# Stone shop plinth + 2-storey Scrap Xanadu structure (w=6.4, d=4.8, h=6.1 m) with open ground arcade!
		k.sb("sb.sand", -3.2, -0.15, -2.4, 3.2, 0.22, 2.4, 0.015)
		k.sb(shop_colors[si], -3.2, 0.22, -2.4, 3.2, 6.1, -1.9, 0.01)      # back wall
		k.sb(shop_colors[si], -3.2, 0.22, -2.0, -2.85, 6.1, 2.3, 0.01)     # left party wall
		k.sb(shop_colors[si], 2.85, 0.22, -2.0, 3.2, 6.1, 2.3, 0.01)       # right party wall
		k.sb("sb.wood.d", -3.3, 3.15, -2.4, 3.3, 3.40, 2.55, 0.01)         # upper floor balcony slab
		k.sb("sb.wash", -3.2, 3.40, 1.95, 3.2, 6.10, 2.35, 0.01)           # upper storey front facade
		# Recessed framed upper timber windows with bronze sills & warm shuttered mullions (NOT pasted cyan stickers!)
		for wx: float in [-1.35, 1.35]:
			k.bx("sb.wood.d", wx - 0.92, 4.05, 2.32, wx + 0.92, 5.55, 2.44, 0.008)
			k.bx("sb.opal", wx - 0.78, 4.18, 2.36, wx + 0.78, 5.42, 2.42, 0.002)
			k.bx("sb.wood.d", wx - 0.04, 4.16, 2.38, wx + 0.04, 5.44, 2.46, 0.003)
			k.bx("sb.brz", wx - 0.96, 4.00, 2.34, wx + 0.96, 4.08, 2.50, 0.005)
		k.bx("sb.stripe", -3.15, 2.75, 2.35, 3.15, 3.22, 3.35, 0.01)       # woven cholet stripe shop awning
		J.column(k, Vector3(-2.7, 0.22, 2.25), 2.95, 0.18, "verd", true)
		J.column(k, Vector3(2.7, 0.22, 2.25), 2.95, 0.18, "verd", true)
		J.trestle_table(k, Vector3(0.0, 0.22, 1.1), 0.0, 2.8, 0.85, 0.82)
		J.bean_sack(k, Vector3(-1.8, 0.22, 1.5), 0.3)
		J.bean_sack(k, Vector3(1.8, 0.22, 1.4), 1.6)
		k.pop()
		# Warm flame oil lantern in front of each bazaar shop!
		var lp := Vector3(sc.x, 0.0, sc.y) + Vector3(-cos(rad) * 3.1, 2.95, -sin(rad) * 3.1)
		var lo := J.lantern(k, lp, 0.40, "flame")
		if si % 2 == 0:
			z.call("lit", z.call("omni", lo, Color(1.0, 0.70, 0.32), 2.4, 17.0, {"att": 1.35}), "always")

	# 10 Diverse Scrap Xanadu Market Stalls curving across the Grand Lobby floor (4 distinct merchandise variants + varied textiles!)
	var stall_defs := [
		[Vector3(8.5, 0.0, 28.5), -0.45, "sb.stripe", "sb.rug", true, 0],
		[Vector3(-8.5, 0.0, 28.5), 0.45, "sb.red", "sb.rug.b", false, 1],
		[Vector3(16.5, 0.0, 23.5), -0.90, "sb.broc", "sb.rug", true, 2],
		[Vector3(23.5, 0.0, 15.5), -1.25, "sb.ind", "sb.rug.b", false, 3],
		[Vector3(24.0, 0.0, 4.5), -1.65, "sb.ochre", "sb.rug", true, 1],
		[Vector3(-22.5, 0.0, 6.5), 1.55, "sb.broc", "sb.rug.b", false, 2],
		[Vector3(-19.5, 0.0, -9.5), 2.20, "sb.stripe", "sb.rug", true, 3],
		[Vector3(18.5, 0.0, -11.5), -2.25, "sb.red", "sb.rug.b", false, 0],
		[Vector3(14.5, 0.0, 10.5), -1.45, "sb.stripe", "sb.rug", false, 3],
		[Vector3(-14.0, 0.0, 22.0), 0.80, "sb.ind", "sb.rug", true, 2],
	]
	for sd: Array in stall_defs:
		var slp := J.bazaar_stall(k, sd[0] as Vector3, float(sd[1]), str(sd[2]), str(sd[3]), int(sd[5]))
		if bool(sd[4]):
			z.call("lit", z.call("omni", slp, Color(1.0, 0.68, 0.30), 2.1, 14.5, {"att": 1.38}), "always")

	# Woven caravan carpets & waiting benches flanking the Electric Avenue
	k.bx("sb.rug", -5.2, 0.0, 18.0, -2.4, 0.02, 26.0, 0.004)
	k.bx("sb.rug.b", 2.4, 0.0, 18.0, 5.2, 0.02, 26.0, 0.004)
	J.bench(k, Vector3(-5.8, 0.0, 21.5), PI * 0.5, 2.2)
	J.bench(k, Vector3(5.8, 0.0, 21.5), -PI * 0.5, 2.2)

	# Toll Gate & Timber Hoist Derrick Frame anchoring the black yak-hair King's Rope (South-East of core: x = +12.0, z = +16.0)
	J.clerk_desk(k, Vector3(11.6, 0.0, 14.5), deg_to_rad(-25.0))
	J.rope_coil(k, Vector3(12.6, 0.0, 16.8), 0.0, "sb.rope.y")
	k.push(k.at(Vector3(11.8, 0.0, 16.6)))
	# Heavy cedar A-frame winch & cast bronze pulley drum anchoring the King's Rope cleanly!
	k.bx("sb.sand", -1.1, 0.0, -0.75, 1.1, 0.22, 0.75, 0.015, "b")
	for sx: float in [-0.72, 0.72]:
		k.bx("sb.beam", sx - 0.10, 0.22, -0.12, sx + 0.10, 3.65, 0.12, 0.008)
	k.bx("sb.beam", -0.92, 3.45, -0.16, 0.92, 3.72, 0.16, 0.008)
	k.bx("sb.wood.d", -0.68, 0.95, -0.24, 0.68, 1.48, 0.24, 0.02)     # rope winding drum
	k.bx("sb.brz", -0.18, 3.10, -0.22, 0.18, 3.50, 0.22, 0.015)       # bronze sheave wheel housing
	k.sol_box(-1.1, 0.0, -0.75, 1.1, 2.4, 0.75)
	k.pop()
	k.tube("sb.rope.y", PackedVector3Array([Vector3(11.8, 1.25, 16.6), Vector3(11.8, H - 0.3, 16.6)]), 0.048, 8)

	# Flooded Podium Vaults Iron Floor Grate (x = -13.2, z = -4.5)
	k.push(k.at(Vector3(-13.2, 0.01, -4.5)))
	k.bx("sb.iron", -1.4, 0.0, -1.4, 1.4, 0.08, 1.4, 0.008)
	k.bx("sb.anc.dead", -1.2, 0.04, -1.2, 1.2, 0.06, 1.2, 0.0)
	for gi in 7:
		var gx := lerpf(-1.1, 1.1, float(gi) / 6.0)
		k.bx("sb.iron", gx - 0.03, 0.05, -1.25, gx + 0.03, 0.10, 1.25, 0.002)
	k.pop()

	# ================================================================== 4. FIRST GALLERY (y = 6.23 m), SUPPORT PIERS, GREAT STAIR ENDING IN AIR & DEVISERS' WINDOW
	# First Gallery mezzanine slab wrapping NW..N..NE (r = 30.2..41.5, angles 115..225 deg)
	k.arc("sb.f.trav", Vector2.ZERO, 30.2, R + 0.4, deg_to_rad(115.0), deg_to_rad(225.0), y_gal, 0.45, 22, {"under": "sb.anc.conc", "edge": "sb.brz"})
	# Dressed verdigris-and-girder support piers every 18 deg under First Gallery (ZERO floating cantilevers!)
	for pa: float in [118.0, 136.0, 154.0, 172.0, 190.0, 208.0, 222.0]:
		var pp := SbiPlan.polar(31.2, pa)
		J.column(k, Vector3(pp.x, 0.0, pp.y), y_gal - 0.42, 0.36, "verd" if pa < 165.0 else "girder", true)
	for gi in range(115, 225, 10):
		var a0 := float(gi)
		var a1 := minf(225.0, float(gi + 10))
		if gi == 125:
			continue   # ladder gap cleanly centered at 130 deg!
		J.cable_rail(k, Vector3(cos(deg_to_rad(a0)) * 30.35, y_gal, sin(deg_to_rad(a0)) * 30.35),
			Vector3(cos(deg_to_rad(a1)) * 30.35, y_gal, sin(deg_to_rad(a1)) * 30.35), 1.05, true)
	# Cap both First Gallery end edges (`115 deg` & `225 deg`) with transverse cable balustrades (ZERO unguarded drop-offs!)
	for end_a: float in [115.0, 225.0]:
		var er := deg_to_rad(end_a)
		J.cable_rail(k, Vector3(cos(er) * 30.35, y_gal, sin(er) * 30.35), Vector3(cos(er) * (R - 0.5), y_gal, sin(er) * (R - 0.5)), 1.05, true)

	# THE GREAT STAIR ENDING IN AIR: heavy solid Ancient masonry flight climbing radially along 130 deg (`r = 20.5 -> 28.3, y = 0 -> 4.95 m`)!
	var st_deg := 130.0
	var st_rad := deg_to_rad(st_deg)
	var st_dir := Vector3(cos(st_rad), 0.0, sin(st_rad))
	var st_from := Vector3(cos(st_rad) * 20.5, 0.0, sin(st_rad) * 20.5)
	var st_yaw := atan2(-st_dir.x, -st_dir.z)
	k.push(k.at(st_from, st_yaw))
	k.stair("sb.anc", 0.0, 0.0, 0.0, 3.2, 4.95 / 26.0, 0.30, 26, {"nose": "sb.brz", "open": false})
	# Solid side stringer balustrades & cast-bronze handrails running cleanly up both sides of the Great Stair!
	for sx: float in [-1.66, 1.66]:
		k.tube("sb.brz", PackedVector3Array([Vector3(sx, 0.96, 0.0), Vector3(sx, 5.90, -7.8)]), 0.045, 8)
		for pi in 5:
			var t := float(pi) / 4.0
			k.bx("sb.girder", sx - 0.04, t * 4.95, -t * 7.8 - 0.04, sx + 0.04, t * 4.95 + 0.96, -t * 7.8 + 0.04, 0.004)
	# Sheared concrete fracture edge & exposed snapped rebar at the broken stair top (`z = -7.8, y = 4.95 m`)!
	k.bx("sb.scorch", -1.62, 4.55, -7.95, 1.62, 4.95, -7.75, 0.03)
	for rb in 6:
		var rx := lerpf(-1.2, 1.2, float(rb) / 5.0)
		k.tube("sb.iron", PackedVector3Array([Vector3(rx, 4.78, -7.85), Vector3(rx + 0.08, 4.70 - float(rb % 2) * 0.14, -8.35)]), 0.018, 5)
	k.pop()
	# Draw-Up Cedar Ladder bridging the EXACT 2.1 m air gap from broken stair lip (`r=28.3, y=4.95`) straight to Gallery (`r=30.4, y=6.23`)!
	var gap_foot := st_from + st_dir * 7.8 + Vector3(0.0, 4.95, 0.0)
	var gap_top2 := SbiPlan.polar(30.45, st_deg)
	var gap_top3 := Vector3(gap_top2.x, y_gal + 0.06, gap_top2.y)
	var lad_right := Vector3(-st_dir.z, 0.0, st_dir.x) * 0.42
	k.tube("sb.timber", PackedVector3Array([gap_foot - lad_right, gap_top3 - lad_right]), 0.048, 6)
	k.tube("sb.timber", PackedVector3Array([gap_foot + lad_right, gap_top3 + lad_right]), 0.048, 6)
	for ri in 7:
		var rp := gap_foot.lerp(gap_top3, float(ri + 1) / 8.0)
		k.tube("sb.timber", PackedVector3Array([rp - lad_right, rp + lad_right]), 0.030, 5)
	z.call("use", gap_foot + Vector3(0.0, 0.7, 0.0), "Climb draw-up ladder onto First Gallery", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("sound", "wood", z.global_transform * gap_foot, 0.8)
		h.call("haul_in", "lobby", [gap_foot + Vector3(0, 0.1, 0), gap_top3 + Vector3(-1.2, 0.15, 0)], 1.2)
		return true, {"sub": "bridges the broken stair gap", "reach": 3.5})
	z.call("use", gap_top3 + Vector3(-1.0, 0.9, 0.0), "Climb draw-up ladder down to the Great Stair", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("sound", "wood", z.global_transform * gap_top3, 0.8)
		h.call("haul_in", "lobby", [gap_top3 + Vector3(-1.0, 0.15, 0), gap_foot - st_dir * 0.8 + Vector3(0, 0.15, 0)], 1.2)
		return true, {"sub": "down to the Bazaar floor", "reach": 3.5})

	# Rare Devisers' Sealing Window & Board of Pictures on First Gallery (dressed cornice, pilasters & glowing bronze grille!)
	var win_p := Vector3(-28.4, y_gal, 14.5)
	k.push(k.at(win_p, deg_to_rad(-62.0)))
	k.sb("sb.wash.warm", -3.5, 0.0, -0.5, 3.5, 3.7, 0.0, 0.015)
	k.bx("sb.brz", -3.65, 3.55, -0.58, 3.65, 3.82, 0.16, 0.012)
	k.bx("sb.twig", -3.45, 3.05, -0.02, 3.45, 3.52, 0.06, 0.005)
	k.bx("sb.verd", -3.55, 0.0, -0.04, -3.15, 3.55, 0.12, 0.01)
	k.bx("sb.verd", 3.15, 0.0, -0.04, 3.55, 3.55, 0.12, 0.01)
	k.bx("sb.wood.d", -1.55, 0.96, -0.02, 1.55, 2.66, 0.08, 0.008)
	k.bx("sb.opal", -1.35, 1.08, 0.02, 1.35, 2.52, 0.07, 0.0)
	for bi in 7:
		var bx0 := lerpf(-1.2, 1.2, float(bi) / 6.0)
		k.bx("sb.brz", bx0 - 0.018, 1.05, 0.07, bx0 + 0.018, 2.55, 0.12, 0.002)
	# Board of Pictures pinned beside the window
	k.bx("sb.wood.d", 1.75, 1.05, 0.0, 3.15, 2.45, 0.08, 0.008)
	k.bx("sb.parch", 1.88, 1.20, 0.08, 2.42, 1.75, 0.10, 0.0)
	k.bx("sb.parch", 2.52, 1.20, 0.08, 3.04, 1.75, 0.10, 0.0)
	k.bx("sb.parch", 1.88, 1.85, 0.08, 2.42, 2.34, 0.10, 0.0)
	k.bx("sb.parch", 2.52, 1.85, 0.08, 3.04, 2.34, 0.10, 0.0)
	k.pop()
	J.plaque(k, "sb.sign.devisers", win_p + Vector3(0.0, 3.25, 0.35), deg_to_rad(-62.0), 2.2, 0.78)
	var gw_o := J.lantern(k, win_p + Vector3(1.5, 2.9, 1.5), 0.7, "flame")
	z.call("lit", z.call("omni", gw_o, Color(1.0, 0.74, 0.38), 2.2, 14.0, {"att": 1.35}), "always")

	# ================================================================== 5. ELECTRIC AVENUE (GATE -> CORE ONLY!) + AFTERNOON WEST SUN
	# Owner's lamp-economy law: bright steady electric avenue lamps ONLY along x = 0, z = +12..+38 (gate to core)!
	for ei in 4:
		var ez := 14.5 + float(ei) * 7.2
		var eo := J.lantern(k, Vector3(0.0, 5.2, ez), 2.2, "elec")
		var el: Light3D = z.call("omni", eo, Color(0.88, 0.94, 1.0), 3.0, 18.0, {"shadow": false, "att": 1.30, "name": "ElectricAve_%d" % ei})
		z.call("lit", el, "always")

	# Afternoon west sunlight flooding through the translucent sand & teal stained glass front (slightly off-axis so zero vertical rod shadow down core!)
	var w_sun: SpotLight3D = z.call("spot", Vector3(6.5, 18.0, 58.0), Vector3(0.0, 1.5, 16.0), Color(1.0, 0.88, 0.68), 10.5, 76.0, 42.0, {"shadow": true, "att": 0.65, "fog": 0.0, "name": "LobbyWestSun"})
	z.call("lit", w_sun, "west", 0.25)
	z.call("dust", Vector3(0.0, 7.5, 24.0), Vector3(26.0, 12.0, 18.0), 140, Color(1.0, 0.92, 0.76), 0.016)

	# Full-rotunda power-of-two VoxelGI & ReflectionProbe covering ALL 83 m diameter (-48..+48 — ZERO blue outer floor rim!)
	z.call("bounce", Vector3(0.0, 13.0, 0.0), Vector3(96.0, 32.0, 96.0), {"sub": VoxelGI.SUBDIV_64, "interior": false, "energy": 1.05})
	z.call("probe", Vector3(0.0, 12.0, 0.0), Vector3(92.0, 28.0, 92.0), {"interior": false, "k": 0.95})
