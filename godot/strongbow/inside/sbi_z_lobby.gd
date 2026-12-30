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
	k.arc("sb.f.trav", Vector2.ZERO, RC, R, 0.0, TAU, 0.0, 0.50, 32, {"under": "sb.anc.conc"})
	# Coffered dome-like ceiling at y = 25.8 m with dead Ancient radial light strips
	k.arc("sb.anc.conc", Vector2.ZERO, RC, R, 0.0, TAU, H, 0.50, 32, {"under": "sb.anc", "solid": false})
	for si in 8:
		var a := float(si) * TAU / 8.0 + 0.39
		k.push(k.at(Vector3(cos(a) * 24.5, H - 0.12, sin(a) * 24.5), -a))
		k.bx("sb.anc.dead", -11.0, -0.06, -0.25, 11.0, 0.02, 0.25, 0.0)
		k.pop()

	# Central 19.4 m Pale Ancient Core Cylinder (`r = 9.7 m`) + Maroon Handprint Frieze (`y = 0.85..2.05 m`)!
	var core_poly := SbiPlan.ngon(32, RC)
	k.prism("sb.anc", core_poly, 0.0, 0.85, {"top": false, "smooth": true})
	k.prism("sb.handprints", core_poly, 0.85, 2.05, {"top": false, "smooth": true})
	k.prism("sb.anc", core_poly, 2.05, H, {"top": false, "smooth": true})
	k.sol_cyl(Vector3.ZERO, RC + 0.05, 6.0)

	# Interactive [E] Lay Your Hand on the Core!
	z.call("use", Vector3(0.0, 1.45, RC + 0.35), "Lay your hand on the white core", func(_c: Dictionary) -> bool:
		var h: Node = z.get("host")
		h.call("set_flag", "lobby.handprint", true)
		h.call("toast", "A Mark on the Core", "Cool pale metal under centuries of warm ochre and maroon palms. Every trader who rides the lifts leaves one.", 5.5)
		return true, {"sub": "the bazaar's arrival custom", "reach": 3.2})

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
			k.wall("sb.glass.lobby", p0, p1, 0.25, 0.0, H, ops, {"at": Vector2.ZERO, "back": true, "backkey": "sb.glass.lobby", "revkey": "sb.brz"})
			# Tall bronze mullion pier at each glass bay joint
			J.column(k, Vector3(p0.x, 0.0, p0.y), H, 0.42, "girder", true)
		elif am > 168.0 and am < 192.0:
			# NORTH ARCHWAY PASSAGE OPEN TO TERMINUS HALL (6.5 m wide, 6.2 m high!)
			k.wall("sb.anc.conc", p0, p1, 0.65, 0.0, H, [
				{"s": L * 0.5, "w": 6.5, "h": 6.2, "y": 0.0, "head": "flat"}
			], {"at": Vector2.ZERO, "revkey": "sb.sand"})
		else:
			# Solid Ancient cliff & wing walls
			k.wall("sb.anc.conc", p0, p1, 0.65, 0.0, H, [], {"at": Vector2.ZERO})

	# Canonical Xanadui Bazaar Plaque above the West Gate inside the Lobby
	J.plaque(k, "sb.sign.bazaar", Vector3(0.0, 5.85, R - 0.55), PI, 3.6, 1.15)

	# ================================================================== 3. GROUNDED 2-STOREY SCRAP XANADU BAZAAR SHOPS (NOT FLOATING STALLS!)
	# Built along the South-West (15..60 deg) and North-West (120..162 deg) perimeter arcs, standing firmly on stone plinths!
	var shop_angles := [18.0, 32.0, 46.0, 126.0, 140.0, 154.0]
	var shop_colors := ["sb.wash", "sb.wash.warm", "sb.red", "sb.wash", "sb.ind", "sb.wash.warm"]
	for si in shop_angles.size():
		var deg: float = shop_angles[si]
		var rad := deg_to_rad(deg)
		var sc := SbiPlan.polar(35.2, deg)
		var yaw := atan2(-cos(rad), -sin(rad))   # face inward toward the rotunda centre!
		k.push(k.at(Vector3(sc.x, 0.0, sc.y), yaw))
		# Stone shop plinth + 2-storey Scrap Xanadu structure (w=6.4, d=4.8, h=6.1 m) with open ground arcade!
		k.sb("sb.sand", -3.2, 0.0, -2.4, 3.2, 0.22, 2.4, 0.015)
		k.sb(shop_colors[si], -3.2, 0.22, -2.4, 3.2, 6.1, -1.9, 0.01)      # back wall
		k.sb(shop_colors[si], -3.2, 0.22, -2.0, -2.85, 6.1, 2.3, 0.01)     # left party wall
		k.sb(shop_colors[si], 2.85, 0.22, -2.0, 3.2, 6.1, 2.3, 0.01)       # right party wall
		k.sb("sb.wood.d", -3.3, 3.15, -2.4, 3.3, 3.40, 2.55, 0.01)         # upper floor balcony slab
		k.sb("sb.wash", -3.2, 3.40, 1.95, 3.2, 6.10, 2.35, 0.01)           # upper storey front facade
		k.bx("sb.teal", -2.2, 4.15, 2.34, -0.5, 5.45, 2.40, 0.006)         # upper ceramic tile shuttered window
		k.bx("sb.teal", 0.5, 4.15, 2.34, 2.2, 5.45, 2.40, 0.006)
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
			z.call("lit", z.call("omni", lo, Color(1.0, 0.70, 0.32), 2.2, 16.0, {"att": 1.35}), "always")

	# Fallen-Shaft Bowl Stall (stacked glazed celadon bowls beside SW pier)
	J.trestle_table(k, Vector3(12.5, 0.0, 24.0), 0.4, 2.2, 0.9, 0.80)
	for bi in 5:
		k.push(k.at(Vector3(11.8 + float(bi) * 0.34, 0.80, 24.0)))
		k.lathe("sb.cup", PackedVector2Array([Vector2(0, 0), Vector2(0.09, 0), Vector2(0.13, 0.12), Vector2(0.11, 0.12), Vector2(0, 0.02)]), 12)
		k.pop()

	# Toll Gate & King's Rope Hoist Frame (South-East of core: x = +12.0, z = +16.0)
	J.clerk_desk(k, Vector3(11.6, 0.0, 14.5), deg_to_rad(-25.0))
	J.rope_coil(k, Vector3(12.4, 0.0, 16.6), 0.0, "sb.rope.y")
	k.tube("sb.rope.y", PackedVector3Array([Vector3(11.8, 0.4, 16.6), Vector3(11.8, H - 0.5, 16.6)]), 0.042, 8)

	# Flooded Podium Vaults Iron Floor Grate (x = -13.2, z = -4.5)
	k.push(k.at(Vector3(-13.2, 0.01, -4.5)))
	k.bx("sb.iron", -1.4, 0.0, -1.4, 1.4, 0.08, 1.4, 0.008)
	k.bx("sb.anc.dead", -1.2, 0.04, -1.2, 1.2, 0.06, 1.2, 0.0)
	for gi in 7:
		var gx := lerpf(-1.1, 1.1, float(gi) / 6.0)
		k.bx("sb.iron", gx - 0.03, 0.05, -1.25, gx + 0.03, 0.10, 1.25, 0.002)
	k.pop()

	# ================================================================== 4. FIRST GALLERY (y = 6.23 m), GREAT STAIR ENDING IN AIR & DEVISERS' WINDOW
	# First Gallery mezzanine slab wrapping NW..N..NE (r = 30.2..41.2, angles 115..225 deg)
	k.arc("sb.f.trav", Vector2.ZERO, 30.2, R - 0.4, deg_to_rad(115.0), deg_to_rad(225.0), y_gal, 0.42, 20, {"under": "sb.anc.conc", "edge": "sb.brz"})
	for gi in range(115, 225, 10):
		var a0 := float(gi)
		var a1 := minf(225.0, float(gi + 10))
		if gi == 125:
			continue   # ladder gap at 125..135 deg!
		J.cable_rail(k, Vector3(cos(deg_to_rad(a0)) * 30.35, y_gal, sin(deg_to_rad(a0)) * 30.35),
			Vector3(cos(deg_to_rad(a1)) * 30.35, y_gal, sin(deg_to_rad(a1)) * 30.35), 1.05, true)

	# THE GREAT STAIR ENDING IN AIR: climbs from Lobby floor (x=-12.0, z=+20.5) up toward Gallery 1,
	# stopping cleanly 2.2 m short at y = 4.95 m!
	var st_from := Vector3(-12.0, 0.0, 20.5)
	var st_dir := Vector3(-0.62, 0.0, -0.78).normalized()
	var st_yaw := atan2(-st_dir.x, -st_dir.z)
	k.push(k.at(st_from, st_yaw))
	k.stair("sb.anc", 0.0, 0.0, 0.0, 3.2, 4.95 / 26.0, 0.30, 26, {"nose": "sb.brz", "open": true})
	k.pop()
	# Draw-Up Cedar Ladder spanning the 2.2 m air gap from stair lip to First Gallery (`y = 4.95 -> 6.23 m`)!
	var gap_foot := st_from + st_dir * 7.8 + Vector3(0.0, 4.95, 0.0)
	var gap_top := SbiPlan.polar(30.4, 130.0)
	var gap_top3 := Vector3(gap_top.x, y_gal, gap_top.y)
	k.tube("sb.timber", PackedVector3Array([gap_foot + Vector3(-0.35, 0, 0), gap_top3 + Vector3(-0.35, 0, 0)]), 0.045, 6)
	k.tube("sb.timber", PackedVector3Array([gap_foot + Vector3(0.35, 0, 0), gap_top3 + Vector3(0.35, 0, 0)]), 0.045, 6)
	for ri in 6:
		var rp := gap_foot.lerp(gap_top3, float(ri + 1) / 7.0)
		k.tube("sb.timber", PackedVector3Array([rp + Vector3(-0.35, 0, 0), rp + Vector3(0.35, 0, 0)]), 0.028, 5)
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

	# Rare Devisers' Sealing Window & Board of Pictures on First Gallery (`angle = 152 deg, r = 34.5, y = 6.23 m`)
	var win_p := Vector3(-28.4, y_gal, 14.5)
	k.push(k.at(win_p, deg_to_rad(-62.0)))
	k.sb("sb.wash", -3.4, 0.0, -0.4, 3.4, 3.6, 0.0, 0.01)
	k.bx("sb.brz", -1.4, 1.05, 0.0, 1.4, 2.55, 0.08, 0.008)
	for bi in 7:
		var bx0 := lerpf(-1.2, 1.2, float(bi) / 6.0)
		k.bx("sb.brz", bx0 - 0.015, 1.05, 0.06, bx0 + 0.015, 2.55, 0.10, 0.002)
	# Board of Pictures pinned beside the window
	k.bx("sb.wood.d", 1.75, 1.05, 0.0, 3.15, 2.45, 0.08, 0.008)
	k.bx("sb.parch", 1.88, 1.20, 0.08, 2.42, 1.75, 0.10, 0.0)
	k.bx("sb.parch", 2.52, 1.20, 0.08, 3.04, 1.75, 0.10, 0.0)
	k.bx("sb.parch", 1.88, 1.85, 0.08, 2.42, 2.34, 0.10, 0.0)
	k.bx("sb.parch", 2.52, 1.85, 0.08, 3.04, 2.34, 0.10, 0.0)
	k.pop()
	J.plaque(k, "sb.sign.devisers", win_p + Vector3(0.0, 3.15, 0.35), deg_to_rad(-62.0), 2.2, 0.78)
	var gw_o := J.lantern(k, win_p + Vector3(1.5, 2.9, 1.5), 0.7, "flame")
	z.call("lit", z.call("omni", gw_o, Color(1.0, 0.74, 0.38), 2.2, 14.0, {"att": 1.35}), "always")

	# ================================================================== 5. ELECTRIC AVENUE (GATE -> CORE ONLY!) + AFTERNOON WEST SUN
	# Owner's lamp-economy law: bright steady electric avenue lamps ONLY along x = 0, z = +12..+38 (gate to core)!
	for ei in 4:
		var ez := 14.5 + float(ei) * 7.2
		var eo := J.lantern(k, Vector3(0.0, 5.2, ez), 2.2, "elec")
		var el: Light3D = z.call("omni", eo, Color(0.88, 0.94, 1.0), 3.0, 18.0, {"shadow": ei == 1, "att": 1.30, "name": "ElectricAve_%d" % ei})
		z.call("lit", el, "always")

	# Afternoon west sunlight flooding through the translucent sand & teal stained glass front!
	var w_sun: SpotLight3D = z.call("spot", Vector3(0.0, 18.0, 58.0), Vector3(0.0, 1.5, 16.0), Color(1.0, 0.88, 0.68), 11.0, 72.0, 38.0, {"shadow": true, "att": 0.65, "fog": 0.0, "name": "LobbyWestSun"})
	z.call("lit", w_sun, "west", 0.25)
	z.call("dust", Vector3(0.0, 7.5, 24.0), Vector3(26.0, 12.0, 18.0), 140, Color(1.0, 0.92, 0.76), 0.016)

	# Power-of-two VoxelGI & ReflectionProbe for the grand rotunda
	z.call("bounce", Vector3(0.0, 12.0, 8.0), Vector3(64.0, 24.0, 64.0), {"sub": VoxelGI.SUBDIV_64, "interior": false, "energy": 1.05})
	z.call("probe", Vector3(0.0, 8.0, 18.0), Vector3(54.0, 20.0, 48.0), {"interior": false, "k": 1.0})
